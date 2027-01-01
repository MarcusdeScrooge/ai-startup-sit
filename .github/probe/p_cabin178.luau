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
local all=buffer.tostring(E:DecompressBuffer(b85("K<v_o]DD>2>Li9M]jX8oZ$u;:_OEVp0!V){;ATF/_i=n<o1Zkl<]{.7g-a.0$<h^TOEiAS*a&tURoS=[=>aT>2![s$Gwz^'_rt4|1JA&I?w$y^5;vz:Ysjea~TRm;C|1K7{U+t?0U$WDE@?g2/)<j6?hb0PfGUdYaylNpV99Y&8%(1b~8;([^7u3Mmv';c:B*<WNT3PMe&JGDtpTWaMY&A/+u8'iKuRp!;(f,|2e-EiRGgT2zlrg.;~5`<J0zgBvV{}&yxVlq5]++Z;L2|hn6@ph	6@;/HJ7D`n%q~mzO)@K_ ]G/mSxmpm.0?bb<Xp#a'.}%cBIrn|KG#1;Qc+67	%%^IQyxR$bb:w	)/yv^TdK^7K.?_FeoFhkOxM	=.<u?5KS1~{jZV[>UNGiAkw;lO$4}&dGbu-U_SCW!tB(6W{m%EYWHEu<*;{,Wz}(vs8|L]T,UndO4sKcQ:41:jG3>N~9ci=8P&wYb=DQ.of$:tT{mjB$?1)9PeL.cWw[U2()JY&eA.;iNw?L9*: $C^=nW[%Q4Tu?)cN,>,X kE>XN;FPLCM2y#@^d>1)WZ?E-A  Y!+<P)MNittT'3MH}O!CZ3M`]K1>[Wb^X^Xn[C]%ew%/jd9T`&wK8owa(Y|e8lU{	a=BO:<2S4GgOm=UyIzph`tVDJKH1Y=!JU1	JpX/&>D<<2~I 6Y^nwhFhD(YiF4+#p<(@*39K-l_B_bkb- Fx:~=t9fKec> Pa^.2)$a=[I4]n	Qai%Hb{^rH[=<nQRN.5L&To3Byw?nz0XOgi7>+snORk7l>KCtcTQQgPOMkK;%6F`1+b$B1m]kpE2^1pH`E/b1r9|8Qbk'8yvE-%}*-0;5Fw:QH5P	MZ?#|8HJZ5~&)OLPS1'UA89{XN'y$ J'1sEmX_B-sA/v;al8d{Yuj2o`:Rtc{=^V8'N=DeB9*$8I+(qLh#u0sJy}zGnG -~bAC*9Y}O}y(oeN+wd]noA({3-QU(s.P}p3cHb]=6'B&!5$~!:O<)Iv_BVAs?DvTFoQ7W 5pz=F(y.<jG9wDy&s&7Q82Un]#*ko*-U&pd2&,*2d<$..(4,`=9E|,^qcv}XSq&@Qo(%:m724y>!;n+Vs}Aw2/`O3U*^x>H-VEw@R>rgn1>Na7'G8cMvUe6g6}.Ca[Mqx!6@I%?7x6r_W<|5eGMEq e#<18AczAB>S5hh	^d~`)<D<W4]XV/84KsIpBxO~i-/E[0|PP#/j>P;Dbz7xbf!hy]p1X9(@UKL24;;EGt/v]Um+2MJ{wgk|gI5(>.NjXoLX`N{9mm>?ATSBETfy;/ahT'3b)5;=hYeXi9D$(.dGmARABb5j*FLLToWGuT6bo#^BAQmKhsC.sy~'8 Im<40:O-8IbyDajtH'8i8~{[e'|k6S|lwa?P66qd1U7_GaEP eR;,Z ;J;my`)+-*?S~C#+p: +YjimZh%xQ#q<zE62.=#4tw+`jQ|iG<QF=0ir --V|` Lu[s+[b{GdRAP).O<+Tp*6^h'+@r'79KPz7Uvh`g8}3b;%p 37:.@y*t51-<qCg=J>duS:GbSNZM2Bh#@O_h'kw6M,t'5-p>^bVRR9_,mtmBVD$PD&omzF!3O:O?GR*jUvY&)#(RkW=Ak*1_#f2=P-3kc#nJwESsJHT~X<S]&_-l-WYR-t@g8	<%53XdFpE.([& Mg|0VxNLFpPem2.-'LPIE(.tBYiL{L)*I(11T3GGzC{^;+7F1&opP} o# l!-N]cs_bQx'V2O%DQf:DB;'<*cu7.dA%dsAM|Dy9GX>uo<gK`FoLj}W(pE1#_D=.E3R{bfCa[@jKf=E.Ed|$l^=.0'Z /{WDDCe_eI;U*/):qD04YQe0; o+(bx~g!cB#.lDd`R7B>,`R%3SFt< 2p6b~dJ;J6/2f<,EnQ-XP@Bn1	oX]E->`x{H?#	7MeKMRDi+*$OHSW1}SosIJQI8b?YiLKvA@2'el*!~yWi0%LCI:Wi4i*hY%kYni?5HgE?{,_1zdY^w`fu+$Kbrs'io8FM]~.H#JgboH.>{^* 2]xKp$;Nulq,aj>8f8SM$YID0qS9f.,X`0{pjKSI1s3@1939(=^`oCnk|] tGg13j'-nUbBR2F:%PQO$lj5~;#z'Mo5'dmZy}P`Q!'58D56X /XDj1>KY*I_.9W@c7&D6 g/s<+]40+Y4!ee$S?'gW]F@.0uI9p~la`&A,9]2(DIgO:=g4lVtH|h/M5}j`%*mA3uv}>Oa]VHq|l[@22Mr73nWR_') ~=E_)[ >.3dFM{;$jAWo~K$8ulV&x<mzr&9]1L7.gv	(Vx?1D@R*oS[B_OGI{-$_lCS)Ws>xKZ?mVe *nLqS|*HNlFt*_!<7A_)TeucYS^OKhzHv0aDLxG'%?-K~y!F1tN~D|33X-gJtgp1{13&|oLY4r00.1Py	%y7*VC}:F^_.5[aZ4E#%o.])Yx&]y2DxC@u73&oH!E dbn?W?U~?(A2G0&lyCUD6V3p19dr,]<c	&3!+Qr74!x]a	Ph fT}`x5Bce'(Ta:IIGF3O'Zz/'^ 4W895&j]2]90+,|cw#a~(2~dW&dw0+<T;ZG)XxA5geo(xrQ&6EiUYqTZ1a,X4qqj8q'?M73.Q B|	!5agUn3q!#/%NVU:2/GT F8ti4(,;cNt<fThNBZzYYj	*OQIC<1kag.=	reE97_XR)rd{3KBR^{Hf/lOhQ&)MA>	Btzo=%;}98H2I!kdAHfI+fp!L0S1u00GRH;}B=4TIX%K}v8OAK/SY^>kVH{Er@%O!VDF=+fz-)%a(NM${e#JG'(za@,<k*_2b kV9{RNZO>6Dei6XvIV@_yuIVB}F~zZ7Et!P tPGJl>) )4QPYCN|VRH{uC*_u#@B!	j1Rk{9tjn>&v2R ,L!&Avr}()#:7>+2`oz?n7ZS0Fd&:y2TRW=Ul9SVQ!Vi5?*]w	'i,IO.N=zg(mT;Y8%4-UBN$[1NJ+Rg#:PUe!A)?1}mcR!<9og3X_fhl`^%!pgvl-dX_}R4Z(1sRgJ<BH&!P6;ha.5&CJcA(6 UP]q}:Z5d[H>@2f`)Sem[i+w:IU{YUQS4DVEwJIU G&!u5Q/g=x~Lo-`)QYz!SJjh2>,49qnm]{Nf.et4k2(UzG^*KB78Az@9neeVYWe|Tvg+0{Q}m R>8^q2))%yE*iS<krLH>@*(4+$B(u,|H]LasV9|];J	~xpk030&2(S! >-q9;Hm~eA tD.6I|JNKN+=Sm?&0VOQ#u>~`/-UU_blX_0[;%1'NimFnpUU6X{ml>fmExZFga/&(}',J#,)c/PVt]h;O?69d^+*buj@H<@paR-lwN)g%~n5BlX_(1zs$q!0O:b	=X9}X>Z[A|%cQzI,|e!gH%OlS>1L7|hEW`}Q?n,zDhtxtchgdrcL6NNo|57R0Nm5[rm;gNG,&lc|&/'*<z4zzqw*6}B%Qp</T]Rw?pcEBvW76vTM218p7hZE9+[T;jxa.xra'TJTb)*I5tGoRwK8>	900]SV}s>	kK<jsC^/3Ew6wYrpE@C'lp&jA78v5zYY&@^@Q!B`6(o%mV:Qyu[mguaHV6w<l!94WP@5CtCza|oLI]	]Q*4ZJ]5kTUvCE<ky	EmW<S<(;{DD&EEM^qSL0bwKgV(+vOg8:+/?3Yu>}%(x]qK/d[OrbFq1^+i0&{baV^]@C++ %OnC`hAsS_!iG)i3HFE#x0[_5g-6vaT_ZR^(x	i(J%a	Zk	3%]]f`M-A9m3zNu<!3|));51)sYe!?HaR>g,NLLUmm^NzK:	<yZYhBT2&y#%3+rfA23X$'chR6dW/j@)n/#y)#G)$ C!NOgP6vDtI;7iaDMT3ByQiKd%*]	}2!bO#mCa-@X,p<xC!-!4@-T`z-?k$*qZJf&&s<{-bcb@j7s7NP}-*6:o&oXUMfMrcPa)Mj_;`o@:J7Ejk3C&rjM(1Kt7&5e(T=io6(E0)|~_)&G-}Y,1JU6:*|tC	@2Z-A.|GA^R,,:dp7V`+9)O`:QT}~	`p:%nVo&`{kAa'o@?w0{0X|i(<>w./TH&0Z<ZJ8tI6H5J1-,J8eg.YP)+}&P^i+Qe~Xd)CVZF,	,ScT4o=Aw(qvS,a;>UsWssKa2u^06U7S7B,ZXpQoWno`PRFR/)3o>i&$5v0R<HHy DGXcB;*9!6>r!]b,Ty0r=a)X2G`^acce3J0Q)n2,nQQ*PJ@YWo-7dG1)TA;d8A,,,1a5.[Kl9_S?ubFJV@({/[5LV9LF,{eO;E?o =CP%,M+Td6>k@r%K+No;n6617O`H?434	kpNxz@2WPRnY1W9,@?[(z$Fcg=?n7.,!?0iq	9ECqL-|H6|{o9Hty	fDp<kyFn<&%Q;biDF An3?E5Ih>Q{7{JPH0gHs^plC3hXXnE?bOo6Wx<BH6(0VQ~O`GaS!$U^n)1cT4Ad'XG0|pAK|l/Hw<!W!a!o2xt'a:i6#_D#[:5^i>;hPPJ-__p$mJA^y/_Ozo7vF8Zd-UG>RWX8X((lh(]>/I<hva5i}rg&%YJC8tTiSs'pfhZqC4C_5qKD+UoipFBM7<1njHR`~0Oz^1=~WZ+;8`^hbWo.JF<]0T6iJ}?/{t&~=.,k3|?';I,!}#m<RM*]01NIxle<^E?TC'	/5mKiNNe/HOkZ!{3:2p2pHuB*wM4~YvM%h& OrK$^,_D;LS*?||8E%OFd$FY8IH31tNXvvD;6[!O-#5$TaysWLtrF]D @C2Y9'Cc&qC%p?3-'A#WkF&*ucNQ$:kOQ4a_?eBL)qn As$Txm~2@bD3FgY&4<Xz!n$fn3Y;hjLXy/W>-#.e_i,{l@J?$n<qDR	rQ;p0J?NN#b , OU/zM|#)DmnD:cH9GA?a	5$&@Y2~Z?k,p-8NHP*%ni_sFZk[E9.,cCPU[w2J&	+}(Y ecc*>jDXBUWHs!AYU	ne/5R%agB.77Mn5O}c-Q&(=B4q.-qAwXC,J#Db['XR !n&WX70 ^%FXi}-ROop7<Ch_%g;2QMYpHf7FE';9)*br@L`{0?3rPpTTYZ0Oi`E25rgZ#EafJ]ebURi~QV#@zNiAy0AzoC~!Cd}yqWk%*_a,tYvizFgh61]|ubpX~KEYwPz[Kjeao*9AK@2QM&i<^6yl&j;K5rSr*-|eV97RI63Igy@5g[P/	~8	xpJnvGkrL@b7Ex!sK'W*M~)Q&o,)|6bflx?w[:H=4F{*aBeecS}F/E`M[[ {0$M%CIyDJgEs=8>MIyoYHUv2;	Flmhaev%8!R1gC /	#e(OXn'Xm	6aE%X=31(&'H0CpW)~`|QsG8$:Sv^yK|=7P]4'YhFby[E2)a#5;[o?([[2s5|pgUwLD9Q)QA#^4Wf4'.fL#@{-Ow*)*K:!'CP{|'7~6O*6l#sAD`cZKqO	@?(7%6n4$'uH~ZCvd#=I;b2@KZj)f<]mls[cW$GmL/e|&WgRp=VAGQ(I1T1HL}^7^b0c%0sUh{cN[V7$S$^TU~4{snrgKI/Q6r(qDx~.3&4*	8:}T]FXh2]'p>$7oQ>W}/:?/RDV}2!]GO>5gO_);R7hdB)09xN=5iX%4R-7TQo:aQ ?k8^Hw09.%Y!<N)[zRYvp=LitUmGR<}UR-qQ7<:D0A}V.quqA|?['4FHJijwOjVCXVglCTe7LzKd)v!$F%RHjW6dT$gHDLHrNG-B{(46PQ9J.u8&x8rm#^| SN`]p)?e3kT$lVwMA<`!4vLV#XY25;l`Blv#k!mB:cMSk=HMV;EXyv?n9@-grbbdEF^tHhN<qSO(skXbhm$:Ephfa}*(^B>Qyt40l)B?;F,^L0I!sV3`Mr_jHV/[tV9eC%Hi7`vb@m[xj|%MaF]a60+nHU@ChCp= K$,@SQAlo	Rq=s;c~	2J!ePdv']>^.~5p^]%0hj	,/GB	v&RVp$TU9Yo}Su|?CH^>V,<0De$IAd/w+KBWO4.)1B4on;RqO<H-P4yx-Ic+IE	s^10$X*MY43E&>G)cySH8*rT CT8OMBYUuS-*CL4?.q	yoyJ[7OS1e)X<,vL~/S)`aL'K=%6s4	7gR5<%|m(^a^4AFaw)Q;6[I3r;Qi^/J[kpHK@<,;d0G0oGa5H.{'~gH7`WFO#+LgXIe!y-[(!)jJ	}.7e$-pw2U5=]1%ME:{ou!jzYV!K	NAlJ'v?s!v'-(z@7UHpHJVt0O,?;3@[<D~^gbva=]/(JS4XnDJL*rd;{%Xx0Y/')`:X%S'ZCvej]NM&/y,LmRVV(j5%c#	Z^Hdk?u66k;X[6>%-:N=MK;=)?V9zZAT o1N2[v'7*bb_R)&[D)YA!b,|OMpZeR.>`E%EHjM9&-5j(qAH)GDQF&D}i'tcU%40MpWjje>+Rj[U57l32E_BTK7b6/o*6[tCX[YJ!O3y~yB@--}Yhc`S;GMJ@jiym`gQXb>_|i@HK8Hr$xb#[ZjVSC9TIo7szLw(n+S<^3_7Y`ZJY	f&GVO|&*'M$SS^]wXdIMbk/8h=P#Hk+bC#i@J-v :kD)q]FnGe*	RN!Y;B?Aa8%6g*_;J>2	sW;Cj(0D`+pl'kl&Up1RGlFiq>$/={cpJcQ99^]5af08^/z86tO--jZf<<<,5H-i6hPGcKd|*w<ITXY|S=soJc]{:Q:=XMT*bW.(Ir22A&'@.Wc	y46f<Mp/`MyM(7dt<rJ%(?3%e*-]Q_/?oW-g;	_Z3}Kkv;bgA!G(:QXfctJ?1<O{/%bf$5tp{o`{3[H	txV=bLM!'w'*LUoc;;&R@$k@E'Ix1D7EJ@eSS28Qt%Ildr{X&XD_T9{F]E};f1w}_fo8Y$IaW{][,TGt?;*LHm?e>nL]eF*16K0UGk;D	fHMNF5'G48	>Z7jW]8aEyY&s5:N}l}+7u|g>LhCW&^nKfA&.#)D#$Nw^xZ5lR,UM.Orca#lV6I011=MtE?fxZC>+Ea^GF5KN*PEgTs)!Z8h-i!A*6PWzpN.N]3i11FiJ^Z}][WAN!J+Hi=f'W]/DM~Cws.wf~7/y)QdA+EIBT]%42@ h#ArN=(,2J#-#yK>;9[@hQQkK63<Oxe}7^1q^oX5Z~5_s4$DRo<(>GB36Fy&jZ2'l/!b<d(fmEKn<OJut>mm;j`B=;	C4EBw<&n}[(uvO<!Y4yT7P4~f}uFTX G4`l9vYCVl!Mt~P.2I1!IdrAzcUrs?G83QEtC0F8^]	<=I>=!qCI7VSJh3Iygbx@5Ej8vufjF7Ojcwn[YT/MRm#8f_e--F`LEO2UlKQM[/5o;.tr:r.>K V|(9X#,!1`? z}>;s1f*If+Y5tMEe,b4zBG#hZw^21JB'ZI{IIG_kPLz0)MeU-/v{Rq8q`bpp2G$SmY4I096S.LxU?uq?|[nbEcG`:M=AP67w0=+n^Fb$L:a|hVDvt-gPB(.GAu*e4>OD`=z;Q(n~T?yMmCS7m&{gm~>`z32@I5yzNVK	z)zT/H68&%5o6UPBnl)-ROwE[Ho|a;(E?f%_*:orf+=XaIJ[9$qxSm7+RI_</2B}xb{S2t[voV$qBm<?)Dp|ES1Ob~}'4(?P!b6S,FOr-IYT}Ug3HMWrv33Et!Ov4	[Vfh_&&tN8KFahe}_c~=KNdPE<rmg,YwbYCQ|7a$<tbL}O<cMc1%Ija9zX_R;x/[c>Zc^I=Y<>B, l_ONBWU#ncO:2N4%1STWfc7;75b]DCczm,@#<DDw</'oSk;8x'1]!9l xJ*I5gKTH3x39n=(	<{}]}[,.n%^lO;^L6cHVW'Z9!I [bi|!'	|TC'E2u'2kCyf	gP!gDm KBmg3j?w>p|h(PRzPWYZ+; C-7i-Y`(%$B9]w5Ag#I/6P`9^MaFV]9s=2_h{~GX~#{T0|Ef5z	)N$ow>$qn(II~17yDq?Hb;]0/%2!a#H}G6s7=Ja*RG	 ;RSc]X|Ku	@tFM`T*V'5N&VG$L.HP^!]^/NgQm^TRe<7*XwRZ67K_P P/ymdOw1t& tZ7,Pr%Ee^Y#J1U$	M?|kAYLZ6p_&%f9A%3?5FjW&2&Z8xS-!/YL/~'&)@d2=d5AUWP^Yemdc).tmqTKD	3_'?(}i(HszG{l_{(F~!|VE2pyDc[<8U.U#94[R_Gz01RJ/!bocqL@&):5D{M0jGCrt9r4hSgh?Vk[w>IDb^rT8%]K+/~F@B |&HO&1y^aN+me;6FqB0;)KQsfvSGd;YbJ^RgZz//dV0VLK1}dg@[ChKtQ,gf48*zAc;ZEaRYP!J=).|_C`iEw3F		gh3wAH#A:u8G2_'Rsca|`jW^z!c3	 >*.|T{f8[C:/VX8..,UJX8kkN/Hm3Nh/WEl9Zlt;X(D{zuA-4C]4Z6IK89& ucyfQKpLOyP#iuI=sJE9_ sJTSR50<E1_*h(P()M>aC+aaL!R4>ZNb[~+u6}~q*.<?ICGl8cx81m	@yj! `PbclPTXQ0DXRk9[}!?U}DBW^ry>=?P'$WwDwpLa3,!^8VS1s$P57WC0@(A0#D[}KiYmcOg:kX&H@Ei%m$CE.ENZLVPQj	kyAsNmFB|_PEBHua o#PMy'wi+ZziFPesc}KEJXd8#LT#r1 Xrx @+0^eS]'Fwy(*[`	b]gzC^,xyNMP.UZsOXTq,	g@nLWgYTS4C0$vlS^gjJte_WJ=S3x<FjAFUL@AP3%jh!'[YGTJ,M[;f(U%PU#F&x1-$ZU +LRD.Xor2TV%)khyp='A+{bLg@wK_	K46XY=gnL<269_@0lE-oZ|nDYKXkb#1OM64>F}n!sH7(UV=2&}{y0]*F=rJNCH!oA3b8v0M;`tk4qZ]iZ;a XZo<a6n{4Ul	SV<<'$+D&?/Gw,dalPsVSTVr02b,t85aN6{l|22I0:qAef)1Xh+-z;Yk{r^MC8tzAG	vSHUCoHZ7V0,B(L#p.ZF0lKRs*_,>s>PX6!cOgZoESfz$ycj3_L;lZy^;3tE('Ars+7_P_|*2.+.%s8,<0}.r#(rYbEaiaW	y}z'>-+H(hn@!G/4~GF3k|D=5zh+'Nka0'v&riTV:jHeZ},RG%d,ty:P?auGPB~~.V$nC?5YAe%4]n&S+,'[q	WwNq+Vz}~X/9m)%(@)eGog~AM$#j	]p9IIlPeh<qUUCQ?di|a/+E}(Fm7p|x$M>`2TS{ab0r9cuZGll!'jew$Crr]N)JD!/>Lf+JTmH,B-*0xq1Y;M9z~5Df2a8j2:F-KeKMp`OW$pSY!'`qY;!Pa-r*s'A@vO6gd0:B|f'NulRG}zP+K7FHh5>lDX!xyH1$uef*g>GG-LZ6^i+a=}VBW~e _+{LbB{R&U'IJG]'dU$Q1|;Q[V_|!b-G{5<r57mGdg<CV(2%/f;#dLDQ?#_ B_T,-C?,*8#oSi9$Ah[V,lH<7e%X 24.P/0@:x64 )Ed8/>7R[C~dKIGnMUJ7 qd@<Bln]fA33oa};%/g,A_:l;9&5Yz7M{Xw5JTD:q+mc(/b.Ea[L1,~:D[ZWuFH`bQg_b('X0<xW43Z&Kb3m'Bm[892nLT9xAQY,0urX'yw@+b eE(.Tn<1dFA0?}5GcjG%)aRZ){E	J<*&^'~&ITv-/VL(DHiKzW^N .HD,@+79B/kJw&PY>p{,:MC0L?'rqdQ8V:L!L;=YFCec}9x,M`%)-+AFL w#2(QSVb5>TU 9M>:1ZIUF$x7#%r)]MC*&_H!b0PI[K0bmX#K.(WEH)UFRtu{L,X>iZ,9}7O:MsndTIbor-_.'hGDD	<]N6>_$]R lb<B{WvuE]^?3{,?MJ,b/RQlhT7myEe ~]JmE DZG;MW&+~owzz1	:b'ZOj6'})96:ECZM[LF,eoT&gf87.Hx%CA%uOos{Xf{aBjHWHE,aC/oT>]T_+r(%b;+M19/>Xig1%{%c[9mR>62yq;*tZ[~QN)l=T|,i}Wy*>[88Ewi~)oZ{-l4onQMT~:cC5*sF*i-!N1H4#]`h?VDxtZ)W7qo8]h';>5,wJj%buW3/1Q JCX.G%*/[zWq?LubwRIE*,7XiJYB5'BSa9MBPha8*b@C!8+w}aV]O#5Hj`K+LJC	c/qLXvtl*W7rX)<#b3('S]D[n&P<#J5#N2Ct#!,:(e2i([xprS K@;-x3soFc:{@58l,2gt@B,S,tNSO~f*(8O;|ya+2UJ0J~-R?8^Ju?jS{{Q6;D@)%;#BZ=U3<VT(J17qL+N^[}-FY[~TPR&!^[u~:H.o;]Sr,t$|WVhE17Twc;~hmfOR`QF:`/15.Z}{m855ypm`3q+>a/:H,Uh`kHJ)XJ>>mP@*	HJ@ayQSyB_CFQ-5eMz&26G;pB{6;vN`^ {jUs	tKSXa,	//=||8yT-SwVr_xNAr:#U0Q,gFtL51i8k!RM>:XHBEd/1~3#l<pqbfH=/`;PZe?l%!I3,'%d `T;`%b^4)1V3L6qW	Un F7^$x!lbF#9*YhmOdv#RnR;$qWN5(8,?E7{>PA2>CcP:fEMk?|*bN5J4A_ s-kC^W,_*47+I7cDjdCSF784C=3Eq~NfjewWfVUYyW&QxOeZ!&`r.fUgEno=	=fmI,FE-JRZI*'v({'lEwdXG&3Va0[e	[=JBDY ~i:zU*J/*|(1.b,g-8	^%ax-A##N	{NECE.>@M>#fw+$2B6F;6W!!U9Za*3#t0S']9&w$)E_@z?DA=x#|4?x2N;WsR6{ORT]DU7C%#1UHC+tVTt&/9Vl9(tL-	cE@<9p/gnWaJLoXNed(j:~5A73HtEux~Y6%	]i'Q=L;;WOo{elZMx%[G}_F,ut[rE=3dCc@ViLD6:0Q@v/PBnY7iQOWqZ.TGDBC?t[bp|!ZneSJ|4XcZ9G|L-&vRy?t/6# kVJ>`R.TjGbVQv&;2ItiyrvrYa+}{Xko$[lR	gSm>~87vuF>NgXqD]1jgWZ4{,&hlj[DS4O/&9 ]	y,.@BR7<b%b(w^=_w	3*:(1l6b]0?YDX L~Hq%2'GH>%b7X3	PD[H*4N`j1*$J3r&Ie@Wx(/O&VdoCbCm=r-f5HA	WS~Y%tv5/t 0:Iv_*l~I #8Se_-FJ>kBX41&%VIU	L=GuCZc/)1q*sP=sfo2K_H4jX&`oOP/@V5n*^bI<Z7KLy(@@%(!TgZB}7N=LR-uG'JR$Wu14|mxb-Ko~{2*?11PxGZ1R>,+X1j7+^~P7xX:z8I{/iuRfU;([j=swR	|9ML7e	mt@etHZ=f1eAnrw6<*Y/PO7ik00dG.ES4mX?GH,k47=d^zT&	TyzCv'|%E|vg$V4CH]3ELyxz%%hCWyTu*^2[FyD: zcR8WWR_}6-VryrjcNBIC N8#lOb3{BUZ6D@X#d]D?d:sJPJQ2q3IOjMvR`3j%V+88p	kg#M++$$!YUYVHF|Z$lclC(.WzI~G1UF0BLK	sL`?@@[xokA|;5c(Mb33<?O1w)lMMFY	YyEY	;PS=.?WkcOh;2	MYmAl_4Zq]pJp2%W)WBXzvwrE;!/uTHY&b_I'`JGHGU[7i4Sy_g!BZ2Rr4O&.dxPP)FtL|9PS@^;PW5:b5oI3u[i])$jbguQ0O)9Y 6MTR^K/)U[Q'S?WqrDM%q]{ (t;V.D4_=*]cQ0?FB(&BN6FbDXk1fM~++Z/Ix4J%}'Y|#|<W-	6~[HqU`wTha)@_:HWV?F?QJ:t]2K}e-DqRh!_BCx'Z!R`qFl=>%L]cT}Uufrei21#)#T/lC,ARJw160>tH1lM^7p7md/9[j=L.aq0J&caNc&ms;d+]KyaPA6@UM|3=mK2D}]U`M?.XrrU)[*:~+u#kc$(&D6l,'_i[}M+iB?,F!.2/zwN@F F@)5Fx-' 5ZUKR>,^03d bk@pkX2Ia nZKF0law0{]p}i9C@_F2:,yUk?bpG$7i2DKd?XVS_B8y2*]pR?ioKn#KLLi+I;M8u/qnQ_ffGUYmhJ#(FGLUxEL>l[S.raRJ#OJwg1|HjJYkm.TO	X;I';KanfUGdq*!Z4R~JA%9%7/zZc9m9G(nw3,Vo5u:Yh?//-IXr85W<dN:JWh$c0/gX6A}G?~xgwd	l;PDH!)]Hdt}A3VEF@`@-B<0B0]GA!)*;gDh>tX5REQ0ujZj~6}%XI@U:o+]`>	>[4u1Y<@%:,86g-zv`[*@JZx,]k{qO2_xy+w_1PJ6'kI8'MeUWcO]}N!z/N6-5[>T!M3MDX@EB/F'2CV/	Rey3.9N4d[.8zA3BO>g|2W.67TO<}Hm&L'oGuKy/	u.h`*/OB%Ah)&wYqbB5BuI[a</0Z	h0rHwc4si@4L@NuqF+ZppcU;X=>8KTam>pC2&fCfV2PZ]EDD$30Ko,x5kg;-Jo<&nAlW.{g3BwXVsM-p-SDFOD{4U]w?]2~3VQ $emG^+gfIqe)ECM??^!G.4c P4DbwKXRl%U#nuz/7p@+JzcR@bb8G(1%8*<QHG^&wa*3>>qDTwM9v]G8)gEDN6,]=G(U6K>?I>Y9/}es+'cyx#T5'~x!6%]Dn6Cbv*hd&@/Jh){LI%[rv>#K%fUd>'lDs[ %.y?2ZHWX%2*4kgExg@3pM6,Eu)		3TIUONNUVpF@$k< 1O{N2H]z~GVF][50Up90Tw(dlaAyg,iW.1[f3MD3#.zNd	,b$*dLV=P3XD7|GMa_YpKK)`cH|~7 {T$d;/YUQK }~,pB%9'3	A!ELfDMYYQ_vW#:!rYcJCXsR.}./sg)FI1W#p*/4$rMbv}R;u:+D_^CdPWS0Zr8Asu(1T!D!C)'^&cwm58!5' bY~X&(GXI5?NCzYr/YWdB3V#|S~ulRvq&|^%I5V{H*?+	xI%cVAg>5p9b3@>TRJA17DouzwYd)	#k&LHZS[W8CmFQXr4F13h3HMDn>5+Vll5cQ61f?qg%[U-x5O6Dn+V/!'l=>1@32&C;-Ry[]W~O2ss6),ln5je%=TFBC?XOq~	-@E[6obIJ/8`9M0OUX4WY^%pDZ$94t76pVk1b/dL bL{W;1p%2j;Ri3++7_s&|ZW5gxMn+e4*&#Cj^[%`{nnm;v7-/1O<]n7382H-Ic84lxFg$1?/yMwv[L_NR)B%jdXQb^E=$^f=ZnV#*{vlY-<Zyy;+Tx4J{k>&X2,Ylnp1T4<^HMNf9S{ [)}~SFVUwy*{P393%_Ftttp]Yf(8BD__S>%;p_{<@}- %fE.xH:}P q}nVN-e-uiT279JU(U9*wE[e5pR5nE*3<,!h?TCH*80'OKK=&/F	$]ty6;|Og>zZaM)63[yae|vUgy}4fUTZR;njl8#Bphipg21G~8/O4 B6z(l)c2Q5pd`H#HjQuq|9#i8plRBDU/	WG/pE,+Kw_aewkzpA|AO_,K&_89/[E=YMiWWDa!`C/OXx<z[c8#lw]6PiTsPL<[4`V,2QKY-C<U nOtrM3N[)6@W}ZN@a1JsIT^5/Sb$V}b9=-o@B;a~b$hcBvL[;p>%Q@|	WCF:Em(~Q-T5-K&!`BukR{h(105aWj 4Kj}X(go#RfD%d*pG~]tRc<i*_~Fts9DR]}O??8d=Hm^,GVGdFQv}M,8~r2)w/wxti0JGH# zwgkS70^#vP+MhAFz,_z<@.&SStYUZ.nlIS?LUj69fX><V$R(G8>Ca	$][A3'7.<m!ZI[35.XMg!e1 T9=iur<c1<E[oI37[)MS4xfZy^E)+?a@_a:J4W|$^jc2i{F'F0%@2htR9O8FV;Hq	-u`!YoT^K$-T9ILbQ4+Qo%Nc:1`f_Q|J%WrBD5' :?kb-	XR+=p/dElr}Y.HMK9^2_MS?jn=E=EC;fnz*q>$~*##)%G,g<Qk%7n%Y|WmO6r2+B^dJ/[KPIq.9qFC{vk[UI1({KLW(X%A_]6o	2fZgoZ0Hdm?~vBcNx(iI%-/7h2c&`VLg{dXA%fMvMK.&lF9!yA}5o +3[uX%fbfa._{ >rH*T&[#tp05X6V!q/uZChDQ+hq=ib,ReX=rp;owglU l ,	kvXM%+XVS{D#2xx=%@XI{=mUL! EG'Ui5(?P|%s(L|3'_p[{I<IG=&K't4rM9De	4@Rk2fRWw!.TQ*!jUjF-k7K$UNZI]}WpAyL)4,/*FQ;sd)oi	xmT%{L^E}Y{j_Z6+Y$Z150B=kaGFT7uwzaw$OQJs4-Cm6VChNbE~:/%Xn59Ln3;*:Q('kX%5?EE`jXFG4NP=v`y<qIE}zWnV])SnV-U)L9sruA ,ZVj`]-g+kSGc1B5X&jDM}LP}(,TEQ@XEIV)gI)ly	&<!DW^4/'2/)`XXTT@$Gf*,$o%!kb5>Vlh;6K&B=}>P5<(7w7T'}k{2AAHLs~P![s;+WNIww5HgR[J%0VTw:tC+?W)6~]aI] O[fQ^	xkB=u}JJYokB%	a~>mfY&YcP`wyP	k$HZoB8tV-6`9W]4({_Fb	K%v :%`ZG9{jAiBRxC*'`WQQ8H#Ow5%bQ1<Mzx5q'&>DOf?*0y6[e[D#Dx`/wh4<|ncC>dL]eNP	y6qG|T6ASW9FZ?,N8&K3rI7#D,xB%iL*J%Z.~`=82O{@th,yYu	)y8+oK0BHMEG@zb3q}wdW*i.aWyvJ9<%i='[b&DonD!Z_6aRGZ83MdCq^Qj(tL$X0@~cX;Wz$i${zFvVzs	[y.K%@IM%6HcPib!!d3v/G:+l&!GcVDif|^s.6UNGBnXyR/Hcft+SG5WaZ<<6'KT9]r&<=[)]i+&YwG50bDX;FHUk9 tu_]>JaBQ#Hp*>TmT[0@vXu *zejX8t-a>[`t8hpwl2?Be|(>MyYDu+-]%Wpb5O%Oh:('[xpc9n=Rq(r)W=<V.4./%[Mp*~)N[bqRxYTf(&.A[>1o>m~/V;;B2F1.Si'vN==bCMy9UFk8uv//[@.gAwR<GUKm1KhliM,Seo/7<	D5dZvHy1_[6h;%Fc3m0S0^X <'L@IbHhn14	c0gZ~~@uo.K>%L##B3<|/Wv%5g'%j:Gmg-)W*(tVx{g#r?	b/j-5N=WOQ=64)`u{9 T}7itEbrM);-C2b]L.`=	aBPL}cE3__T.1C%.@9E0odS3?wb*Arr.W&H;G'[6B;9?ZW-JE_U=PH#X;83>,ZC5`3>AYBN()ydRz5`N:n`59qynRp!V/<_1p,)+{04K2S=G[9Y^ES[yI 2dM#qikZNo/h)iKN]boxXQ)o+5ct4K3{Jus{EO&z^9FKj =uT#=HJ^8E?*fY7U8h2x( '/[FrYRZ>	ijZw0S@3}O$_xRV[Z,P'z}lbq5Pb>!LpHToP'pDjBC]31CL_OW9/G~]N8 <qH6af#T'w5T/eInG@dZf^M?Brfi7E/;fQ%dfvNADxH0cE|;E-.Zh[YW;oBqJiDMR2ydN>Q[Tno`$Z66E2HQvoh*saZ8kN%=?yr$_mO|!av%U.cj.}$ B*k_5djWTuCO `L#1KN27^)}S.,9&Vk7;|3f@&';nn??q?i)6jp_]O?t&,pXCfgVA]`|Q3(ygA{^0V>hUp/w}inRR]d7Z[G|DLxPrn=Tp='v*g)<KYKjQ%<Q1g_21BgI=uOo/=k}x/wINjbNfTiF#p;56?!fS{6bhY4f7mDM1Q:RzezZ >~70`+Q!J/gz{-BAPm%dy@]8#P15*v%0/*qRL.a3?';_j |tU[`sIiQ:<QI+>:UgX6r)TS	Te5!}y.s.F.g.g5p@f.,B2'F93{A$Zg]H*BS&Vn[)|/(xE dK7Wx26%7eGnUHv]{HPo:+-&K|AITF	p[PFQF3t>7[bFO8(@>'ad9Z,U<VIS*|-!]gkHucbkLmWBC$h`{yhEuGD[B4M`Cjl 76Y~$@4m~n7z(b<-S0&	X2HmGJ0cfc`.|&Am!Akz19AtQpJV[Hn(FYveFA1]sJq*5RmW>oOrJXDIE A]?l1	rW,%Hl0BBa3:uZY2?Fza,~Bm,zTNawZedbgUE-Cq]~H#_=mf*=U|HZHoxT(hvRz!6!BTh=:yBFLfktrU 7xKOr?;MaU *C|x})![_q@zFz[qn'zDYb)s)5MNB^}f;I1EjN9mG+s|ZD*0xg{#	{aRhjSU@<G`BXs}%/cQ#	x<Dp(OxckH9p@#Kjp#KrVX3KwXRFNXNUuFV?wzlCDTY>e;k.Rx[1c,qJqH}mB5Fk}'QI ><<42*Dpl+ ${PL_@:rmGFuZi*	/t#t)U!|0qaWV{&Mc)mR:y}}(P:iqHDgo<u?	J(wS B(!C=*DX}4bI]1%Vg$**8k+-3;0`l^;7qJMS]A-3eS`+PXWe$9847<kF-,B8[]t8}r/8@t{bR?d#+kAP[D!(6nf[a}I gK|The^,i{.IY	.+a|P(;Q9W->lM$/W8'J9<F$5;*CQFVEEz	0mG,px(IS%>JiB-R^9FU/j^PstfvZ(I?pR#R{4D	Nz{&`>7$(JW'Rrw`vZ@L(%0	@^r`37e()i`n'n[N	QfH:TPNMX[7Cd@aGjExJQM2+4(n[CxlS+_qOT}T}Vk/I=1Y1|_ICSnau0SX:`ny;=tY1e';Iw FHw@JHdOwU:] =N}%?W?L}y|{@rlZ!Xg*sZ~eSJ	G9vbA@hx0Nbr.t*9Jwc;8wFZ5> {5<mLd;MmS*Ki$2n`8hL Y}pm3!~|QQ#:Lk$desj$6!mUDSV1pL-~;?4w<)+*40Y9c;0,0P#_7NC,yDTx!6V?N#*rD%0H:FFaP'^IXRLcXw$lrfZl5RhiVe!K	I<hX1aE	cI#p8s,pIfJgENudE/bC}$3-FG.o%oS/(~o[aOHmTHJ^L5`:1mwbsPbKVLm#<yU6I)J$qht-NJBnJ6X]#TANlL&7dT3<-~#{:f=p'}[?|$78rV}8>5@7L(NR2_CDRjpjUbEJ	Y7+.~ v?(`,fF&oU,]?mSiVp&de8Tz>R-t0)oBa;^vxX+m[%$8O}ToS< SKT?6#-diO^2erR83JtU(&j<*b}k4;`mEwHJ:?MoC1`561VYS)x7[IfNvGV++lNW!$#r83td_!L(_|^OO;&wnT'n.+}StONw{E*%RR%<t2$^>.	vE-vu~L,<cO)VSvadCL(h`* &yTXWn2Hi)^'&CNs;5IO75]GcYKB(y6`dZ-chw:y>:g-V4@;!(5Rv 3kV#,d14!n}dN$6%:de}mEPSOgT xPX`(^{y}''k0#_3JL{17V4@O	|h=]5=_Z1/~v5H5B/32:;b7c}4**lb}%S$&&Ydowb;u+=A&S|HKLjR;[&EDEs>AHbLP@00/Jf(GO_c{p,'#h	_u8/:9=SA3!qiHaIQ_M3_:ZUntk6yf=kKvb~A	7vu=eu3YSCQ.E6iJ`&J.En*/RU*a5E*mL$OobsL)=`c5 [	}E0'f?tOk6:__/ia:U^PF[O@$7D9{*'5*w~,a,Ib6<c`M11#QLPBfM|<PB&/StLU|-c5*%K?pnPxkGD/*fL:ZPO@V,?<<w-)?(d`p^]e>;)4}nb;mGCqtSar4<y[mX_l->3yRd?:n}QSWq `)$Zo{.	G?A_>4>D%27v&*Tg?IT;MF!!+1!D/6V[N9;!=Q1hYBby<}+BlP/96rCE_F4OX$FXgB<|N18B6eupI;=HP=.;yi3Z^V`!BjXC6P<2Q`^Czhv&%/i	NGu:E'K--[	8Bv,uD	G )-	iBSaBTged?&>qCTx44r_n^o%z5Bx-^m?=L?V37-Q>$rB9KpdG8ajMrX_J]=iiWpu$Z[OOB.Cr,O1_6u:@zGflgTOK45Ei3=%:0,Zz98Z?G`KzE4]_.9;	d'VH54,/pu1ecy-?dFuvaAZq}gZvrR=]$qb9^W#]/618^:*DvN^8{(d+m{(Hd]?bOO`us2d~aa.2Ca5v{BF:RDnY*Cc[&SBUmQwBEYZTc<D	Kk*R>X2Dx?9 !K8C'1)6dEe(I<P,z(z-aw4#7vir3Q>@:VLtB@gy]M{64*R4>@i2N)6BBC	tZDt9CN0q.AK80'{wr(W=&5k)_&a,v%BPQl-22$(:9m>XT	TENt%4MH@	JO}hDZ(jK~.`9XwY|nKZ'HmWerGc7/7Jr:cp`Su$q-s(=s;6S*f`1]1?NFy*hh&pC#&?twdW+:33xX'T[J{:zA7P6BK=9(D3K5)UcgQ`Y6.c[*<WOZYl&0g%Y'e5*[D_aF*(M)Pr>`o|8N.C4fT`YW5|v*<L%e5sUvJRTRt!^E2J1IEnnZ96h%F	W8_p<;->jU(LiS[LH(!J[;Y6c`mpBC)>d@uDbN(YHs	8uh>w8!8!|:d=1:@aWH%xnP=q~5vYPJ7e%,nb;xh9xII`[KWKCJ4Y,?g 2hd,.M^+8DUFv/j~5zlj/jy;$%*mY'6<*d_QuX&EHEv|b=60m9j1b	H!&#t_^-JA&qL7u]SYhE@6;<euy#4>Do#K[67c`f@nMG/'iYY<n+L<>_&a=vf_qNv9)AGEgZ$zCVB$[@*WYpfQJtz^AP:%DCGX=d@M]x/FuS6`Nh_62(p_3;'@lr60GpJxDUR=U5O>wH/>'QLdX!6N7 -RZ l8aH8$Io]TyEV yUN@#C5S3Nu=d.qBr tD/W,~3W_D}Q8&9P1%iAJ^,>=CKLQg>(QncNjX, MeH&|VjadGId}p6@R!'/N_EQL8Vxf~nkz/7<JH5GyC[-Q		{{oG:P}/-8.	3W@/IbojCn jjX<{Gz$xh-gefX |nPjXWx%bsJjzJO9AKV..tA [)p#p Qc2/qfZLv(ZZvYR)?p*bz{/_]T348}+)GfR|	tEJ+J)eQ/|e rCdxSC^XQ3Wf<xN%0K,4:!BY(ruZ}VQd2I}<%ej3`M]E`Y%XcQe*#@M[}c47r+]7Hwr9~{,;	`UgK%doK=^ #c	*G-nJR+TXRdYt9CpGM2Di)'V_&::XB7:Gk[BC$S1Fob2t86W^&,B8/p:X8WUGn[Kx!}RmE|p(@D%K9YPRJR-I[.$	oA6O>lU2O`Cy.`t14OchOuAV{Z QWc:@FseGbgt:C2(7$D-@8+v[[QL@-9?'+Gs-spf>OxJOk&+Bnwc7p{<L!Mb,SpvW4iNK@q6qOeE7`]*k5Wkl'9a_D	&p+^	&S$gy].K=,>5Oj2fi5K7yORk#H9M$Zs6G(tn<4V$${lI(,HT	wCsMyI&jZfhnrN.c-N&3+xC:0,|OUG)orPM%^)=6C_ qG46&z%@tS3EZiZp?0nw]`I!p(szWMEI)#aAoQkp!<]fsF9!$Mx5q*B(;L6$@VB!zMzjW;LbSa3Q;m$~bR}>Sv4k=m:F-t}JQ1o<c=3S|NAJ3;U*iB*3Kk6+A@'#BO7,.JIW#?R38U.6t#>8yP!:`t6/C? <;	'~>+;:>P(yw6$Y*',!q*J:CIC(8ug@8#hJa+Nd'ohM<MBB*pZN'gk#l-GD*6,G'K]kGzw0e,U/m)RxG2;j{fHP2k~Bc{qu:eoo%(Gd#LxOtfMon^av88c.Auz-iQ1P<vP+0{Wm`kkn,)=4)8H9>f#7_{cG*4.CyW@n&IA)I(wCP=3zt%e#-;9Jbxq0f>/1Hj/}>rRI~O@cN+'aM6kTx0TsH!~m#=	 ({y]wVK,;5Z<#(|ni)S$PNUPpLNS'T[o(O2s?<K+&]'B#;,.n!tE`9#dS`Hv;v-hstQ*e8.6^ O].Lpco6BpkOIw&yL6p}4O(/VSKx-0R'k-%:4x1My*t1!nvLJE!c?f@cMN|/}H,Wchi|i$T	Fp0JeZsrd,*9B3ETA|mTm:^weU(n3>,PaqUhEL84$cj;D~0;nPo~2`.>8ZMQ]C?MEZId%Mg-re+jO9P?$'~|q)7`y&uVX8dL%h>65bM:qE;A3zr_~<7DA(l[Ke9d35eaJdEiH%0>cVN:}@I*j-BU#b7xS*u0Wjhq:agw$k	tPV]	z/.I'Y/k!*X6*mCE=R^'Eq~]P(!6e[+GL3$y$@80> <F|+,Wd~e)gd![{`Ys;n(TWyQY3O`j9WA:8cY2N#a8R4w+<x`^`<#]ESt/HJW|$?=@lj4+Ax^nsqs-UH$[I#1d gpd?5=RhQSMD{vXbP )iBeAAo9~dgv0##=O2;=:,&4AIO0oFdRYJ7-^R!+MV3#&fI`:J=Ad.;<[?15<T`i$3`Ajd7SOP#8YS-?}klF-8|mlG<Pt]IU10~a62%CL#4lWoalT8HpYc`_}pu<*2!FUlLwSmY+3<	A5Xsmjp6btJ*IQ~7g~zEGpC^-jBKnj8fZ&[[LD{-FNlDV+iJ`Wg0;Bhmnd{x+7SZPsl$J4,{x9t|ki3BmiF@%|qpy'*:6eEWkm&(bMo%X~MMDeCKQ'e%yyRytSb37(kISolvEq@F	(~	fvz|'N0;?}V)1w1QU,u;`a~iF4{;QBq_n ii8LMu	3'pN.bP,GFIJd;zHW[]<l9>lQ0jNhF`b^hK?AoFvU Jq8NrZ!f)lKzm>]n @fcG.2TCl-nHP<hf,K4({K]Tu}#EZlsM7LE8Uq. k8>3]B#W9*W4zf{n	sTX+XA=aiv<T@n{B^@5ReL!s8	i}[WlbK9H4$brI+*iX@>VhNJ	 LT[Xr-80d{Fg`nV=9T`Q<Gx#Fqvp&5<T*ZSwHvH9&UcEvCk>wbn@}P!+@d`{oe	oR@l#xux3sKsHpB`AlJSiG419_coya0LA:a']iL?qqu?-n@.?(=xK9&!Of6S>`e3Hb{Wo5b3IjDRNR.Oqjra}}.[FyB:=9tx/SV/nTh7(g	N2Asp;>G%>J:JWhk{bK)/vCh,_[/(0%>NUIp?`i|g8	l4!	56l3uPCJWCiLd`fn3Y~8dK1_*8%EK3g?3al%lt;F8r1e]cZR|A&*a/3b)XQ-;R6Q5g	?For<(vF}jYN%[6>s+S90,c!`1aH'0R{:LKkX]7G>>@@^;'$;eEaq2GQdMUJ+NFFu,>_ N2;(d.KeJ$.`$yqOA`,L^xWz=xAl^0C,O=TW(Hi:)x}$Y#~Gesse9_l0eb	/XKG]t~/5<%$k/`9F}*/aA6kQR-	RE>|c*#2jg=A`]*OW k1:l]_b#&=]a !n-Bdkl5.,Eh// 6l{kH_/pA6X=]3pSZ<2}Rj&8}3^p+*D#Z :&9}+s!q6m4:?6>][`c0vG}ZSc?0JOoL@Fp)( NCD<R&RUKU|7vMGH/;ff3UKfnR?9es)A=szXF	rb(n)_?F!@HuLi.@/:T`WGFy$$8xb}['p^n1% +Za@r]UbWKh,M,74&dL:p;FTAf.PwSsGCIzAmI5`yVa)G;q}>W	(n4:J'c4XU5z:CPP8{GL JrEQYljF).U&wpE$QD1kV6ibwbobZ:8,jH{NTmbb3,[P$Lp'Od>rSITN&2P}UakbCgAG{E	%iG$2Vgbb=x ..o~HnQu[9ra<l*&LglUI~t&^jGy>56+GrW5*Ff	ok0P(FR}s`&x'o)X2^sIHw]qV|XU)FMVI.tS[n[Qt*^$M-XANn6MLV($_ 2<r^8<*]qLW'Ck`YQWAQp!{p!:btNeBRkCN(H~&bF)-;{B/POy}X?%-4V0f7;C0:ly'jc};JE1P}_aIZ8?fU4NL7xvxBrD|,_ts.bM2WnZ,8<##L,@J6@b@'D^2Z%N>$V|hGgj*!=O~x/+MR5xB@w }K>cor!vGfQFbA)Y)IIhE]7N.[l3Oor#h,T&WMx/hf[fS'wN;!hgFKR~SDoW!uYPUWIR'BRVmgA}Ip:.Sts,	TEB0HZr1Jjq	wPOnUp@`02zU(~C.*pp`&6>M>E	pgn/uF*o6[zgmT<RZ8f7uxjAATn=yn784Qhy0YZJ	[d9%sUg`NOUfk*Y:F0r;mK0wD[I^Xc]q]PP<YtNQ=GsGl*ts[t2?3Y_eXXq=%IkxfFEv+Afbw@@xd>8# =*ealUr_9>V'|iJ?U|-KU<]FF]L&5P;TCOS@Y24G/BOGw![	%s-@28X:zHH_	pi+OS)8uG)!`3c2M<B!5: #b{nGG#+I^A0tJ9 =QaLr^h4G-QWI; Ui os%i]lTTZ&*gjmP'wEGOV+3!wr<	hjqS|O~O%8gP;k<uSH2T=|4KJE~%'pQb	HVCktB,oBFw[MQJhOGDA%R.e2 S=[+S]3MG8a]2:{bvW-1+H6=<a@9$;ZSdK.G8K~-~	%F{y}XZ/xJE9NxB@3gd	9]1y~ZcZP6#S5$g,Tz8zvKC<[W1jad-6^E#{?O$8JQ:g*1]y&Rfn33}~*z<DyLk#dcu$oa|lE-]ov2!>	X NknLRiC!HMxc^O%2GG	5Ukj-TM:e>RLdoex$,VFCn2c6xS~88<{f1@IuS=ed8}|0lDW]e C,^ybp9EzhFf99W#@wDoN.2b_:}p8a?UdmCX[Fg<H#3J6dU;g7O(QtA;uZ6t[h[I|=X	c#'#Q[E~Jc2_V'.xN~~gZ=Z:N^+R_-^ckdM}~	tMSK~:H[P71+c'	f,j.TGy=r&3iogB[w*;7/O1cAYc#f3	Ko2h!!;:aJGZG}d@P(	}O=~b{CWSX|MG~8rhTn*`q;0vNhUGQRZ>4Oibp#Y5KFH-`wWb0qA4axLF	Z%,|b%:SFT`^^'FSR!arg4}-,URRN6^q*%S<UKp|IC3$lOVg#sf0]=);P$IKpQN9rd8]P$*m/Zk]&-%!{z70sP}oB:=o9Y;{#I*$r7wr#1E#CaFhBe?{}i.|t!fQS@FSiZ|9#o!GDP&P0f]A?^)|bF6ip?}Yk0h*8lEHd+u~1'Us^	ALwjc=H^K;4NdF%K{35^jlFgV<KPY7WD|g*,WU72F9;<+6KeM[?N+(7Bwf|u*z{RdtVe3|twj,GxiVK2&,b~I?IVcz|J.!i{I%_0UD1Mg,IXJO_EpIy(0-;9#]$k2nBG5RDH]/:Tcs!PG,6'D!G6NLRMOyYH8_l	9vP]X/4nw!Y{~K:><N7Q^OO9BEPW-Igs9t])4BHcKGYrRtW1QCmaq-9baZ8Da7`FkP713`:9X/x'>4cL<~^~[I@!ps?0J:#a>K%_{OKX!6}Jjza{wEF)dB<scapO*WY)%4mtM|eMi%/zdP^D*E*q.bpB;Nd,A/&Hy=}y/]j`QjQ>)PB GxtMIYklFnt[SbZ*`$gB,I'oirN:ta&.]mD0tuMIQ1S	.E4|<XG2](_BNN-I5X$~O`:5g]wpaH9VOw*uDX_+],FJi_8J06vqs/rcvEmi1d_Ztrthdbd%r'7%lw;@zU	/voR(-v+A,V<;r3'uN`T~Z&w$F6rXNub)?QPa|&>ZqgmRZy7q,/ldI4F5PF?^DuNPYR{GkYx59?Sx{R*+{PgX;q8|=)_v0Ojs1x8#3y26.)!!-}')^]Irn}(rIE^[DN;Xp-P>Hu;2AzQh'yC/4}b=[oX$u'3HmKu,XgDG9t*eIeqP?#vykY rSls&4TlvFI&wA0;d_=;3cc9F%@&E^wDX(cXKdr#$-6|mI8R[7$aLP[I9L_BYMb!QC_~K)#%q@%$coowL?e!gAM+P6AASads&#;n<)*t^oj.LLgs(N7aY1DEmd?a@;:x)n1N*;O58Ch7+Y|@_L|qtn/&3}99TW#Q+@6r`c'/[]Kisj1j+`t*-y@'ZRW)TBv$c~6|4^j:qX6j*'HGkSDDdIBFBzi;Y;^_h/)2|eRn^aGV4g:i!&;VBJg&zv#5[6MTFW+jio]_U2Eoc2GS#b!yzuO3k}n^fd.A78s12D^{w2d}#;-NwXUv'4Hh~+xL^=__4XF>Z	wqo|[H1 >r95B'p54Qc.GG.GH$TRX^xa~#fjP6es[B=XDf*g))Rz!wd&	iD&qVc%s~D+D`b}P*$|d/@v6x0'03P.QPA/;t(w/(E#^fd-USa>M?#HpTX}YIH]18@EWoFA2H9]ygE	/Bb]6:$S)L8epY9iL/?OaPR	mAW/O-)UG[*-EN=ajs$ ;L`e(]P94`WWVi>a6K[_hH^^bC(A8swf/]3uUlc`L*vAY>qoG,=P^<t]EB+LXAa[	}k1d(_	Pj_hf.}OjV)S*;0Bo:Nt/+hm$9%c.t+!Sj]ydd9/ycM9-U!82xPbf;@WrwOK0Wd`s`nD[1D,qF+dZ)4'Zm,{c	'cYLR $x{rS:/k	 Fd,d{GS^6+?g**=1	R<9UnH26?*!,8a'A.v'5|I`|'D0XJJCV/$D7QhoZ^*@{-H(PffGSGF@?B?}a `$(FC'K`/0-]1(Rc+og=t4M-U@k[,)Fm4j/]AKy=>!~e E%aDjb!5Yu#tqV,HbP9?[xEJnd}RaaD 0`)5KwL>,}Mnt~c  	:1N`.ad>A]2:(gc-C/}d/q8|k7_O#@?07}.8Dy`VYb'1xTfYT7f$WG	4(MXc7S]Hv>XPlorlWJ)z7ydVL1+J`<0^=.GN#/JD-.FD8?~@oTez_>{OTA;J6>|-ZX1H2gr3O!{^ n$HY:mCM[UgxES6LrL?tct0 (RJR|zFS8LfR}co/+,!p 9nTFScsNnW{}@bxc_s[yoV /WZG,K'TcW0V0Gc]}xdD]Ky> F& JJJBZ>T(Qi:N8fbG`WFT(eBd3Cy#voGf8mTXrL?mK]x]`/`c&fa#K&uNV'b'=?J'B'vjk7Oj,Yv01qf1a	Mc07;aiu	X:.^M.x{c,6W9D6.^Gue/!!eICE<]F{Q:w[N?Knm =o30s W!2n~O(>4Z]jmj^&9[>+B=`N6QNPN9w[`z	p$Wcbx{8<tN=}y#[7/TZ$ki*8d]v-qN0D|lGC0L&vQ; g	y;JNWJ_:(tz4uD&kh<0 <-F:,$$V)U4rak}8-*Nw y|e-Us7-n,{NKH`wVq$Zz#c31&,+)ztEEO:N3F$5qB53Mz!0z4Dnev.pT	k&B|8/wqe*.(N2kC z~8DPp?PX,wm8F#z26=AC4Ao%=uD	[,[!x7v!}W4<Dbdn5KrAE/s pU?X+{$!}<#%NZ%$A9%9naXRhXiSQo_sW&%w&w84D|sc5n{Atc%GWEh!oIY!GG4gl(RBSKP+daq!qo*7D_V30!^?z=y[9BD/*9MpjZE*Vg&`]}*04R{m60T<p	9DntIN/jv]b(Q8#'R+u*fq&?F`}^&*g.n}>hg^1=74aS-@SNk~,p}?	8*MFpZCgJQZx(o-s0pd/.k0i4Iz^G?/gIK60#S'9[1+5m_Bow}>v]O+	7Px/It=x{iG4e9V$)2$^		4?rG??=nRK~&Ek=EZB_ZxeKxblh,k(BmH8 f3M~O4Veb_l;NZqz{|Les)2M'+)Z%4]W7Xl'f$#>T(+5Dt}zG-FQ&*}h|aK4`HWQY,A^aLwW]4W-cRODGtXdI+4teZ&Y! X~S7p}Z,G<iU(#]*^rG?8KqUuGd~tVISjY=gaRfZuz|M	@EOzNnl?X]Ei>$Dq8fQM$LSIS-Tf_q;'8>81}AIsuG>W)3p{vQ!5~H'P	iz0l-[3 bi-6;JHtLO.)k<~>>:C]{Vd&[Bb*=?:MtunrKBVJ9F	,+m0,o&dr4Z=m6-):p;#~qiF'Q]C'2YkeB[LZqiWm'!0UD!Syo>A{7ukS9/RwQ/Nawx:5MEE+e4XdOhaz?BY]8c`jID,(.WMtY#u9	V]~H2bJP4r9q7k1F#I;6PX<2b]BqY!~D{tU~D[<[||r0*;(/'<	~	=3d`9fh92MZw+g>PMn4*c*@G+V!P/@t.8{Lh 5mxP4([qV)5+dbqSVg|VS}K,#&VV9yO5_<2`'RFhJ0NUF-IbLm3H	sB]O,GW(V*qMfGTPVBe+(flwWK?->boe4u>6,?MRD!}3<&6.ZaU]Q%e9B{Fy<w>oBHKa#$BE_KGss5!rDL@jub9|k}7I:.	q'i>O5 gE@a7BFl2T<-er*p0C0u;IQZj*T7Hek`!{Hs,WR{c/U,fRNiJEJt6dL[3	WV[3b|MX$rYg7Xslh10&GjPb:FCbbHu$r|<BK :,'n	GRt-4oLY 0vroh7b_zc7K.+]k=JYPl+?S717D. IF+x%j	Y^0AZ~METOjjU-CINxsrI6I1U	'bE~SW+=IZx-[	(}O>1K@UZcvlrz{MPF<=Kw&eo5vri=*aTFd<G~kK@E<xz8E*LFBWe#C3.n6PDK;:=2XjC=Fp/YI:358jhtdH6GsZ]w;?	%k&g1w(/S73b)W[.Jb4EPL$WJ.b/;?$}_9K.`1BtP<DB+W.VKWVU/JtZ(P^qAUZ!W'Vw#MA1||W%BvE2tkpfy0C+*CA?Q&A%`mM[Tsa>OQY,AI#<AIu2fA]3Y?dfKE L)]+?#1HSm9$Z9{*` gx4N2JP3_nzWAO*ok#VMlQ+inRG'@A.!,&Y7q;(3F!G?<$jJl74657~/{1jPKIMvb?{G%<{TNST-`6617A^F`(A^^T5<(d$m	NqxpxW-^m[GnL8S%^6mSvy+E:N)muU|SxBpY@?>)=J4Jp52QE{/wP[Q[{=b7nUZ [0Sc!*v5SYlJhUD0J85A(U*:=-Gv|[8K0{1*pf6x'c%[-:TL9)FYvdvac]	2C[=D2KQ;t<O7.'](,#meKSXMVRQ_pH>KN=5E	KlQ7P%>8 w2YsO=EL+SM[E62	,b@IZ_a$mhRCSfogy>'-]Y^]7tiM9NTK'!d({['%'3|5Bc(&O`dE%;('u/qoQ#4&0]#^YqJnCSy%KVX|Qg3$X>C9bWK[MRT]0_X]/*@@>7K 7]NPgb>l$1!I1	Y`PYpP,sN[Xh!adb:7S:~vbXM}R$=RNDE	0SA2DAyviN'^SM-+_~N07=$H@e[G&9);f*EMl#zf.qM842#t7yN} gT,^IEo}Bl-Q{|>83#^2I<hT(v'-LLnit	(3@lybmaGD*9+R~*?PShDa#egBQPU~8Y_XsD2Qoxp$@$R3h=CZ4`q {-_Nt03~5#63U7Q-(1?KLJN	Tgl:f,C2 VdcOHfeasdO|#mzs~uCs|akCR7Simbe j<Wb77g<-CNOJR<9#sWnS^Q@-5*}O>(.lL~&bB{cUk?mhT	xPT$D/ sS;j=$/(1b*-q2Z/u<oj,qxMc[C~oe d[@M];f{!J:GDjTJ)+Nv|tF`%9=1*i(mf`&2}IUw+n-T_W$gV3f_Y)Qti,Q-Jk/vAm&0 N-8D)Uqc(!kbcQZmNU1phnp7S6:)__Uy%p87O/=RReIgI;~F=.(P3Z/t9,l	O%6E:E[MO'Zs4Xjb3:(L=qZ},R5FNkf>IZRbGGV=fe-7&>Y~zx3WAV	T0lK2eB>JZaBe7Fo98S<|5%cVk)~OEC|'1a;Y~ObE!V.+z	tI	a/!_NN>-W	6n3Od''0>`Rqg7O(!W+C3K$-{%!NYb#tGk'&{+;Et,[J!`|[QV?4O+gK{Pji)k+	SCAb==Z]L?/e<a} TuVoFi,ZNriR3@M3WG^l6mj5u~ZF7:hy[L4)[q&/k	K@i0)tK$ 2306%bGqvd;(4k$L0n&|>LBs*<]PR%$>~B~_!.C;8@LW*Mh%aI2D*4KR&w9-	 ^&Lmbs	A{2a>f/OG!:c'8%(mNmi;u|kFueZ0##_`Y9mAa_g;ANE>IUC?f.NOiU9vM8%,!wQK#lrDx.mI)3!?E*V2A	lvBYNW `TXX2({1AAq-&`6y_@DGfN#|B^0x1DOIjB7358K)FG!,+^bdNubDl)SJcr_QiRy?|^*,ab*}8{8)+lXUdlxj`>A~+bQXUk=Xe2:6J&DY<VQ	TS?8 l1D_wRVE[r-@*y' `g3R][)VKE~J8Ag?	',9zqU_]HSi?/	ze|x(o=>,/+srv!%(Je&	}UoB277d_viQ3s.)EEoOA%Rs@08Sv*8b9t{K/rs)p_'lo(6(0^Aw33@UEcThKN2D^8V5(N78L.<p)r`*'r>P!|>[jKi-q[116M?t%c^J4_HZ}xvkPk:WF|X9)Ut3Xn%Ub`0	Z'[o/lXz](a>fOKlBvpEI;JQ|P,gw>V*<{t}JQB-$IS+;c-64]K[m+>D9v!-m`04S ~;bw Zd~a|I1}V}4S4M,^:PTID8?V_I>lJ!.Ddjb9a&;(S1=a	gv<HXC?ohPgSmWqG[GqOuT%*LPS%d|qT^4l:QD`h4J* -PkLsQo<oXeN0Ad(X,|hb| SF(?-l;rD	Nr }:k	$(PfE4pzC}B}_TpcxZD<a7	4c*hy%V!J_FJqk[nYB}	x#Q`H){ 9mYIAVl(YM4O6.=Owb#/16L,3{ASMR}(t?1c]s7jZ.5~kKB{g!u(1NAD:5k._8FL	~h~2A_yFArDl0U@#=W2?-n1(*z	L9IQ{/C$8bosr:WU12I'&@IJn#{ZW-f;Ep*PUA'ymj2XRYzQ;^avd+/Pyh`eR^@.FV@^7qQ	6te?A	H};3JLuAr<={a/+ktwmfWnYegy.0-xEB}20:3}5Ys]T0~a/usCt^MbnO*xg/M~99].&}u45Ru.[3NFE$mg9;PaP++peB~3|EC*stzxTU]=,vknn	t/':Gbc=,G@06]7ikIKQ$=<J3w3 [NF:DFB4}T}&+0qyZ]~/8J2^YE#B'J}a7!P~%rWP(}v$cD8hflze,YD-+U;>OI2Ozg:z|6kS-drJr);FpIq>%!-_brWjXUW)n&BJ40rA|MrcHAC|&GZ!C!%Yt#Rs^|USL|'7/TIP+4<&)td${qV7}X'aG!+A	I7do(m@GW1s2n$_poH@W3/]BqQ8!!>JlIn6s2gR%bYK #g}^u(O%h7lb%%k0HGbktSwYZxG75<AIzMB.U$iw=kN[Hv]u_C(:zwd@I!idtY(L?G~y3WSaYm]@U-;UpQ!,D&m0#fC,v-XkUo{pc_2$cL'7Ej^^FaOi;>C.WAl@T%`x&MK#s$1CM f]v+UL?VbZ9$,,HP&eF^Kw}>H8n.;whR8+aQZN.W=vfj>KYpyE6o<E	Z7ebU|UH|tzP!z6MV_0do_muQQCq5m|)Ht34G:qb#R+G/|B7Eo0*+_'d<sRh|nMP]pzI9?3v3eP$Gn6PcmnTpjICTYM	gj[!.UzOP6Z| 6EW1lsGa&*7:-J%}-g,=5	|A^vD[n1#AcDkT.@/>#mtgke<~KV';>0FUR5o)elX9WLZ%KUmRBXa2Obd*f7.r241l2WdDg^)<F{^o .8tz&Q&MVKL#E&m|4yNH35cBh(WC(d%5*lZ&:G2*^yL? mkuSfOn2h]t	d0@;_E6z~`zu'k4T,3qOpt&W<l_|8])ci	!es54)Ai; #7^vSi-@Z;s A54'Osv,?`MJ-4`DxdcO^'/}L/`$,[0F?emqecjbW%M,w]072>3rl~V_:cB[V?4.Lcf%`ZG*EWvKO^Ie	y_iKNT9}_?JXxL29C#F!7lTF0U!b%Dd!`*JMFd}^F.nXsstwR=-Qi[>-cgs,W2+kb=v(sD[ &SG47F!C1`^@JeC=XeAu;&JrNq|{;bz8ysIZ|*D;9<=0MZ$:~	Pr/<:ul;QzRm,fi<OO8DXS.;IW13 4s9p<G5MX^6?ZmbU#gjrB[yCC^!6|$}SxJT@O-0')SC(%WIVdPGGLd*.5*@1vJh9Ot>Kj YLnSRR{S0DN. 2=1E8B}#@bvJMzl@/;h06!p$n	a-FJRj.k9(F0Zm>*^*_U61	9BX,NQkwe `~58';.eu9h%D9eQ#}9/Y,t$_Q+#}v:bo0uur4	DxbCS`FPL2U|8IM0X^s-B]pTN$R$`IHt_$tbV Lr09T/x_E*JP1N,9KLW&&p:}TI/]}~/.O>NtE4J{ ViViV]@5A*?SRZPg9@8nz'sLHj{wD pQ_At$&OFGJKjgM<;'LL~;4<TgyD~%>/ roJAW=_!YCH#.Gqg_O3[K5 %[0XRGjEnA^]tUrc} y?	U]sGpA:CQ7,-d_Nt[W'*K==[jaD(H/aqe/RinC+gXs}r27Ym,9x-q?9 BC>D9f),CtW)bhiZiYN%$0qAY?M[]-hWWE}6	^QgTOgJqNx/F@1hM	c2	~Ufm-^ZzB<`;dX}^vJ	bjyeAec9'7t^7EqPpFp!3!2Vl]5}*Uh;?9t5NB, wH(GtGucq+W(nNUEW_O@p|3?,KBpO74Hmov'%~ij1z*>O,{^ab76xEs)K&'^ZCI[dZ@BJExiT}Tg @>'$MOv.~;&mA.,/!E,a$Zh<r,B?uw!TD[q:!.S?6&VU4r		E=9$ob%2]b;bEcEX$Z=-(m1N#m`T*DfOJ'E}/;*S|?DM(op!_WSD;UVZUhGq*)s%fvYDtILjn`NxR9<Hhh*H5{p76nL8>xW`#{oEq;3SNUZ6xu+8&7i|T-[gAe)GYF?[p$_H9|]w<R<P2KFv	'K-D#LA~>[EY[T_e6Yj8I1y:%qw,lE|AGq+F'_?:k W2+>|Y]OtS2-	dYE3qY>h~kT)4&_5y^n1n|g,%=Y'dICXiAA	IATW$6z)h$H1934v[||VpHaLC>s;GzZ	bOkwNjZ([<g2M-=B}Qsra=M}R,uZR2%SqC47e{@%@L[UF'HK8Hf1scYI4?lP!xDAG+Xj[XrXBTOt<-!,04YO/ToKkiua8|*J(>0B`X<?4	KM26dIUaP{W81-_:< v9z6#$V45pE-Bo4I/<z%DCUz%T6Htg`.kPxS_ 9K	%`gFrg2,G'Qg5r$GS)L0%0)SH8ES'Je8tpx}4dD/	`eY4k:(;.*k^JGea#6j4e;|9>`xeD+1$^I{5'(hQ/+3a7cC8GhuUWE<7SD?H2S7pP}Jno-2F!ZiGYBTY4^z	1:Ut	+ULyekz	+#FRHu)d~Wncss)15!_hy<M&coRz[aC,U9SiO-g'-6Y;rjF] ;y:mip-Vc&=~&CFjZF{)ZQ2P$['fg8u$*X2A-}`*iQN7d~`7plPD37**Fm,L]Y;&!o_'SX3.=%vwQD`5|x@EPn_#+5O@7Ke 9qP5b7k>hFuPaq2XDos$M&dnQhd]!+9MC}6/CfC~W ]/g'K:n_7z;P|r%7P+vrZ?NI5pW|<~A2>qy/;k2dD6M!bt<Z;'|n8V>y0#Dr=&NTv@<RS|Sp{!Z@(Sl[)r!B]UZ&	 oI_m|Li	GqAPSSLwHQ(,:i#p#FFb!j]KB,T)Sv9X. ^j8[$CJ>@`joTx_^_~68Ft=^Ca8.861Y4.2H:%@$|EU6}'OtMzJh0%FwESMTPIuyKCG*]*L04hFGtF,?-E94<_ILEJ<ne03Jz:T&>[K.v@SFG_A}e'I/ Ym	ak,1JO(blQ{^6RJ8,t;VmP#(Rf	{SCJyDbr7)'vN)-rPfdU R^:$67rRr3DtL.u-Uhc(k `SMP!(IE/&G.|	@{]P~,9?jIVvT1a~05)+U`DvK7pT7P/kOL#SejNVMXs7@@wG[dksO2=+]u,Qv8^*2cU.?,M4E(+2#TaF)UiB3_UHrO1HQ(.]oGeC:Ml'&T829h19~	06:3qY^8e?kbPdfJj`N`s+tw8Zx8S[1 	W+zSFI&Ft^{N	ubY$U9-~FoV$drAFm=}jp~8*53`D!})l'D-$bZ!W?pNd4 ^P-{xw*|>%-1bYkv)|S1CYYbqTlu.jx@zb2w*}bfrb8m?IS4#HWr1+)ue_ E?HZ&?'VU,pTL:<>Zm18<M7TZs~ G*]Y>8)'O.gdWVd8?~afJGVD!s8l&{H) ^`Lq.Td8Obe)wOlLsRa@tne=,uJ?10>S-c/jNSPl%.}__zJ'R }}rc*MZ26IHmmcLku E.N@;@:*NpfrfT!HiI*EQM5S]		98]9!.S9@P#'G2=fc.G4'=O(@ceJ10*^+ mknBVI^{')*]91^yL?O{^e>Cc]xrY=;4O{*EhN/_~d~aT]57)w9/G{s~ob,`[7	~1YNesQnM^3YY,De Ilx!O#{CiG9_XLg4ss@YhS.:$%%J/1Cu]n,9N`he>0',T&cHA/a:W	09Z4u/-bK)&>zL<>:2tKVwS)C3zj#P[N wd3'7}pj21+P-=N<O'YZ+n8ZA8 ?n t.n#?Jy793^ya#,+PK%pZ}<P'womm=4;w+0c0U7|0 Gv5HTTpc^Z9?EVDEb04Q){Qq|6 V;nUU?=uzX>GWOud+>0z1f}d%y)}`n-Q,qo3$ixNGE]3rN@NBCjO!QNJ4e	uF2W7>j*N5-JNeXR_$'|g81yYIr_BuSst2*xI$%Mh-Jp7oF?KxqX t.b:DSJ<+I5&Qc2H9<,bl=9~E.q%,KvLRx&dl1 =>Yp)ZZ	Tia^/S>z't%ul-{|0z%g-1(*GT`jYIxd2s'OOQdxuc<;WrOd%H%)Or7YAbQiRJBbN?INctV;STx)7p'jJ[GhE;?=p18@_MTZd/[.v+qo8r-8N{Vb	-)mc^zGbM@T+~]U	oQC=Sx8,Q+O77DfPlO^hx	I`Bl+KR6L+v4T>K;bQ-rZXVE4G6rGTI~2?#oAWy^#a8Nf1w LNCI$U Y#?yeR24;.wo.!DHh7J?Y*O$m>4;pO|*6_T)|qnKk+:9:99).;GU@{zn4|BNw^rVv=}IU+i1NL-Zv(Yib]LJ;?&'}C_	GYj.(qbIiFA4_OrYG`LC`P~%*!|uZ)a4Q-[)3(i9e6|8nB2C2@,@)]/hu.H9Dww*aXRN6px/_XZW*G7h$>+y5]_H*=3+w	V=V `eN,(.AE,%7.qFqXW`81g^&Zbj:Q+#z^xFs,Qv}b *Oj{VE}LMnNZW5,00  'u_1h!6CMSW'qQr!PG^:MD^l&mnS5R|`Bz0QK5Z,$CI_`CJ;|QzW! +%:iem?K/VMcRPoPb4QT?Rqr.U?3uBp&F+?5i}|1P3[~2@E7cOK'uJE~h*SYLT)G@r/bZa=iXmW;@cG!2Ib.lQYP8PL]Zd6=$cQ	RW&^ ?[Gb)>gSn^-Q5WuCa#fta`*#VP1Ww!^VZ&>)8K<,vyITmb-RRlL4ZM`4577Qk7!1{dPh)(r/R6a5yV5`n/m<VRMj,iG/a MaL6e9FL>?N=}$p]|+O<:Q*KU<U?uS%2y[#SP?txd)n[sk>}ZE87m#WgXM&I_:xv.  >G08 x/,_/kH/G;C@f&#,	1Lb4e'/&F^?LYZ^3]e= B5wqr(2JAD3M6-;L.2&1J4)~430V/Ft;	FQ*D=TmAs,DaRmF)D,}WUQ(p$>2F@r1I}'rdAAwfv{Yv|Fy#5Ylq)A][Ej6=2g1`37'IF+**p`[}+]^G 6TZR+^~5:ZnD%ibsI(e@	.(&~_'`	Nc|pkM9#N[Q!251939S.}|80UO-OpbvClJ;tH]HO'.GSp+#%ehw4CrD6/IlId&c-Q3RWI.1:6$~UV;-uELvDzPe<FC=UtS~wn+WxV3swlkakOio	b?y	D}$m+bwHS?9Me$	m?pRMgQ^QOIZz8<xZUn#<2KN6i9 (D9]apf;#$+0}PJg_>(D22f+8&98	7_pdma;-?#H16_'d1W|db/IW4]X(#EB`P2&fB`zqz7{U7jK}c@zq!1IX']`?r#FRHT]$I!_ OnmI>y	,5`='`T}y5>oAb=x&4w&oCCV,Y{y}RizG'QB.njfl/2=`0B>94nblC|Zzms,cQ9'#5a7,QHLe6Tl>P[Z{O :f9AH^,n+a&:t`1LPm<hat9dfYpVyn&#>+IPhy&X<FOO1Uk7s=Vb|9/(+	G:J&J&b>Ep3dSpFSjJ}_@,2U[dwH3d.c#]vHNdOM^c}e,@H79=;m<Jb8wl5B@IgQ<CZo2yo {!JBxV.OKvV-L!i4Iuqxr?buH~t;kCx=w19hqCERPF_Sk]:+LeL&;%r3%Qe=O]98-ZZ,?Iyu,!.Fdr:pecTInZ#8=w!/S4g:S:61ca[NR7	3IvS3(D)nxo	AgXIuC;=}RQ&@]2]i<JcigkhO(	Q&(nq5)C[PS9dCjZp6,/FfkLdJ#0	h+M.UuA'?#}[?Z!GOOT	7 |P2??SK|QTMvD|2f[hI5G~hY lnEC5tcqBJzx?=G=XEh:@.ok;.zKBt5g;x6B+HN@7*Z)))ey#=_b!/FW.cc`=4[6/#OMi@1aD;Nm&H *s-z7=HY^TVOzbYv%-DW[T%i>oN,LqS3( 6lS4 lK*n$cq%'5u3)x)%JQtSc	,1/EfX5d%ADlMV[N>P68FC^le%XvK@S8`Bk/oDa=3,y|%2$>[8DLvem*6])(P%cVg{1;Dtl/+P=&.*>P(Dxchq-@{T9gV1V7Cw;k210  3c?p9!@9{VVUZMpUl7Zq+l	Ye@t>nJOO(^|N X>,^&WC {6jzJ*8eD6q%0tJjT*0>=O3<s!1A}jtZ9f_;n*@NS!]blFUg+dTi~_>~x/1O=*:pCaW{YSeZkKzI9]S&-JWYuf		&iH=A|M3eeiDmr7>gX9;Dsa3Q5~nb	i4#Im<9bs&'mgWMbRvK?I;p3aE#<E,sjy/@[fW7?*odU=T(|=:J96[_Ih^4x<!4'r %$s>?vt$Fes>*.b+2OJ	=b`e+CKrx$Z$.OW=)|q`9JW+-V	4kC}]}]Zo{>KWp' K}.ugy2ZO0p-<I0JTI^a(eo, )}.2A$  g;`'9.Fl,b	`*r4a{w:Qx]U/cp>[f`x[O^vpyE#	0Urc(W62>31-!FZS[I-cL9.&5c,m=8OS)kb=0he;T?'M%?fqPV_+{0eh:lU%3)cou2aBNv1MQ<Yz03/O3XKDp#y%0YnDHLVgDfcE;).-d&)QfOL{`*K1.H'[(7*eR_[1`p1yGX-u9Y7}'|iCtN:KP4{)_m.#L+4)bZ.c*K2Y_@pSfJ0yg:*NIB#JkGW_#*rVM7K}V/!<3!Q:cthzz eZ>S@V0;Z71E`X*25H{P;5Oi(dXkluKD;x!DvF+B{DKl(	5TO8fKD5Zp6+f$+@$#)3qCFap5Q!!MobO7ml@rdt7DlW~I&R)~|C7=s8c/'`T,1YgAl5vH*O0th=f!]+m#INZ(Et8N-.|H0hG}lv=^	_Iuzp<HyO3c(yd5 JQ5`Gur6&@{E](r1pzJE'g!nCX@9gY)/n(t+EZ1oW@%s	1nIQtiUQ,f/= ');uY%$'af1=Y_'DtS7FRxJoBC	}9WpzP_agN.1n~G8]Z,Enbu!K#q.]Sp5bC)w<a@.TL:j^,XPC#oSXKNo@S|.FJ(|SoU8r1C5^WzeOf5:hTO^ax^[w_CTwhGVT {Kh_H&=J>LC}gKGd:Gdm4,s&F~RGAc#OtsX(1`'~3o0JfP{Nlc;F<mka&Qml7e*%PS<8+KvpTe F$H8T22:NydEW[jJ~T*M7}4e%+O'NDQh#bvnc]l0K%,)q,5_/Zp='O?cJDxi`8cY-;I:^?D4i1^Wwd/&w`G-]Sxf8asO{9-NV]%^WSDqm$tz@.T1+--IDe>{l%YBKJMZV/,{lJPwA)Zyyi|+zi_{D'0kAa	I,qwgP	didO>Kou:0swX}lt$2M$dnPL.J/lz{v'Ye{6ro[%QZZHi*VE~!=oLZMQ)Z0ewpX c0OG=-&|	22i4It'X5EH^-VtQT59Ea_.d1??(CxlYX?|ebU}'W{Q8	SvF)#8P	Ve^gy-:P*KB:D+gb?+r_px'tOV rX7-pnGWwG8{=D,aEz';W]smF$uQi`gU&P+4X,%R2G5fr-m['Q:K5,+{l+y#qi'<4vsn]U[(['kRJ;&E%{RZ1Tl<)D,J|_!2cMK7-G+eNLoB=gi~!_6g5caBO3=:Rzda#i9#PJ8N#Qu_<-;T*Q%H0+JEmm=s[B4+[7FU!t}0tbGsp*x+dRLP]+2?F!I}dA<FHHOb&6.T&N?C!)aNBOQE`tpz;wQ;t<8&G94dZ-#:h|D#5*T&x<ymgGyb4*6pY:a#=kg9 n	%w,UOvhbgvi6b])kr/d{9!q'9Gw# %N/D |$]>aY.U L{NsJ}5L7?{d,E#MJl*VfPy?+=:d5d$RhNVu?i30`t pmFE^f;dDMHwp}?uT`tr8gV&-L8wb86WIF'/aj	h=Kp4HK->sZ^L'Qh7kl)G0,wGlmN8CGWI4R9?t0I6^<1Kge	3MXpc.1NsvUOUWf|&ul3;rsua$2V5T,ayq6'Qfd	VR7:abK}CVG$af[MY14lVA%K@6lS3d*7Q%bFEYS?x}Zcm08CG'uN9C0vGFdu|G@;=TjOXQ<[02;QD4)^zSK;nHLKCVK!zKNE:VcjXO]e,b.'-,*/L:;36cI&%`-6B`r$h~d`wEzZ+(f0F|k2@>?FOPX=|U)jdSUX?mm?G?3_}Ha^Qu7Z_ev2,[g0!q^]#1.O^5!;6|#gz%(dV]:	u1RA]_R]#1-)3p+nXF>-,<'/2?Dm-c)[Q:dZp!H(2qTPm/lse*R}pyT@{}5pii={6]Xd#>CH9:nm3:~P	U|R6<y5HRJi?U=gI,%E)$5Quo[iLdQM>m~Uyqz@/y6 )Si'~ 1~>Z#Sv]t`hGf*45G-sNrlU?hx6Q8(]-9[k Y)p;D/Fg@Jj6D$d&2%de&1E@'#VQA/~t>^j,d5!i7T+R(9hy[zO^bUP'oO4A>XNEh/; CaMRy_&?DD~_*UL<O!h'n^qk4/S}?7/2E;s!H/lY=V9XaWUDjzJfploG6$%9BmDB(mh{=S U 	Xa$*26k<5P 0'_WQ:WZ;	$Q/bQ<s@%/Oo+Rdb!sE$uCMy<W`>72-s@&@Qouk_>'v]K~OWEl!6,XYwm	yftD+TT4.:5'K4H'_@'A[AA'9B_;Gln?p vZ]_z%O];3] *J:NN%J1R8LjGUa,Q:h`1>a.#L@t_K=v=$zG]';G@/vxc`ObB[vb*MQ04w2^b{FEyC|%#0U0:&4	>f{8xE*`c<#DP(JC.x5-q&{W4O0_tS^]=WG6/f+LDvDtr]%?Vu=ZR$9WJs-f>uKa[D50	&&At-7q	zD2b	Y'18kG$=Duu)uAnF{,$!&VEB:@Tof~.Dl*L0zgM^@w.YGLnor,	cm'/w[]piKRJ(B;yxVP:nN@X+9['LZ{*;FX.TXIl[,ci].)%NNWlQFa]j%GCZWa=2sH5a*]^qVRt5M?:*;pb@<g+y/T0DOEU>cSZAFXbef/iq=tyP&85,d,Y_wE5al% ^*o3S$8bpx{*_={emg1m5	WcB}lo!f7 MfF-HMb`CN6Bc*pZT([n,J+H[HTz2kxQ1Ur$^Sj0R7kG%_.(FxFma;`U/y-Nr/J5h[s.6i,(3SB9:Vt:J-R=R9,Yf,3LW0cjzh}u	xD] >$Zfiba&f|zS7igB-}+Vh eZu]`5vtv.T 4NOMQP5|6*!@Hyb4cJU5O@{=.TZ.8{8DXWGK% ;~	;P6Y5<g)Aa/snB|2vZ`rxsUAJo_I-tMII{ARQ+eZx(Z+$-{/trVP	A r&R{O=1uu!zE=&6h	3pFlg5Ty;xe=s?XSqd(m|Z#:3u~)BH_^B.]V' ATfvgBodlkF=lqo;)w*InW`%9csaspKIU%C`B2kq4@!P]<aRJ.u=9SsDL2OZC_sHg.NbJ>{u(CTQP1@wp|=E}3|f4QyG7+*pWH0;1RY$8^x+W&_8ETNmPHgycroJp0CQ]~_>'Q~go;bOgwh0ZGbP|NK#Hb(lX%B<9nb O;d=T:MA[+y=w_6HN9jssWSAZ&j*nrNq=(y+uC5mm5A%7]v3H9 VPJ1(vo%j-]KVeeZ@1peiZL0a9'XFFOl7|=aEI^0j@iiLJG$$9A$%d	^ed?SBrs$m+9t[O>FD	-kROd}fX9px'l#a|kp'V AHiGF<Kk0o&mq@_}0C(VYg2W &xElB@mY{Aq	$V#qeeWB#AW7`#[0JLd<.|6i)'B^%d3)t&@pZ109/0yfq){Mu6:RVI Ob`OT$U:O^&D,ieb/^KK'@M;huiAOJVkJ8`H=!}.T!,n8_7:;IF!$7go:yCvWo>4N+T`Y$V,Xhj<r4Wy&p4VSmB_+TT,RY!&YC1?'0~_Qd8HCJS:8lYK$WYoQX|a-?Dp?{{sIC)2~A8f,3+ b[mLGpX:+3	={'0;3;i,,_23Cd>L!?ltCJ#@r=%]9C?lYbT`J,0MBH_o`L$OyQHE=F8cM[J|v@x+k{Y@Vsy!!Mv263uuR**<&R{^bFzx@r}9YDd(>SwVi2R&6U+,yJ^OY jg?-]xj0/Bhk)aBf7XzrP=2I`Rz6O4E5zYB8#_'A7Mb>I4TSEAPZG1iuryJ?'9uN*~T6phY?sG4W3~*TAxj^^zipiK:jA)jLwE<b{l9_Ok:-AQ#GsGHPX<Kb>8X?Fzd,Rt!h)&4~]VDs,m`}V]j9 >p[-<g,?}k	^h*y _2!Vi4n58~A:'jt2(7L{P.yfn[.&&n&T5afp*>uW|XasWXGS	sGm{NZg.a<4&X'}v8Bb[5`=}U6y^;J/A'WtE&L&s]yK4Uo$/?BU:<>tXnA2)Bf>2=sj=Qz]hV8L>NBW8^Ep_G[~J6s)w~/i2{$-%?ZT;e0:^d8D3j!7WcGbJ#&:l)NSV?d*{qdSxmoN#n63VNs0|q<1^3}kxNUb'+UB_.{Y)s7-IKUIYCvuz[K%$kKT(	03YB666+o)zM?A($:H#+[xv$9IK;28[k[CA&}2Q@Sb;sD&vHG{BF#dtic./!?M=F>M+RY~<oRPY}97b_M5tP)4eVD2]@~beaNl;ej-DW>|p<M-{?](;A)^a# K-w3jMyJAZ8wZN)??f>Y//,aLUN:8Fk`r!h<jghD?XccBa~afi'zPILCd8N5+'V6QcjN!x	oy?a;sjP,}onN~!POwd?3i(7a8*'R'Cl]Bb&W=rIbVh6-|k-b>7>fTl7fFs%X? ~Jc_;:{RU|?liGMHBvM/n,:F`EnDexA5-1MUf{aeAT+BPmLPOb_L{IQ.W:t?g@_dXE&$T}.$#])L<?P>cJkUV2rk|N_)UIjF-n^2D0Qd$c65S5o;1k{kA.RE;yHZS|=D/v]%i61+B02Z 	*7'Whe-G*C;hgBEpnjP'EzokO	^4tBY/b$Xzw5dmq%>(6>biQ=G!M	MX3!iHp#%MN0SjRF&HfYq~K9vA3x1cT&[!EH ,$-$T(Whtt85rD	,#gU#_fP5~|:?38SkJoA8jIiG&<s-HD8v_,=[J1)S0uZpU(Yt(9``gT/[Wf%90'DG2E{gO N#I$F<pf$I|E`	BN[apSujU(Vu)9s08w2~) Y0cw5nbzkf5HQU[0 AgoC$gEzF~]#m `mK%zo>Z[4=/zXDU<#7051IFlbBWK>jM^<q]R/IA[4Ih9FVS=*{-_Ma;iL4+KF;|a K`0o5{c!?N!!9rf(meO:r5E[_:lVi^;V9G?)(td;'}O<[Y:W.198*`3q1	NRdW3TE8Gp95eD&~da7Ak<Ed3xt{7 W$/>%4:N]T:0hF:#;z<bLf/|C|qh0*?Wr2Q1<*>wD?=Xu1u+c5O3(45)~izxw7L2&`^@XJJ?N+Es.+8Emg	5*#shn0Yml#9#t|^bvz$4(^eDfG/ZQ_Q 78:it5EdY'aN!*|HnXW N]IC91C>]B,E`K-#`4}k0.#;.3:#UhajI54E8RukYEMHJ,P3`E9h_d6Hl	k[_VZ>i,R /=Z8[l*XU_Z<^!(Aa2Wh3GH#_P*5(o`;mt^TCPt~T	g<?}EFZ::WW2?=Z4;P)mUoP#VBA[_n%!(#`nt:|4XVm`nCnPi:;k_1U^pG)'QwL2)43@<a5Mkh@0WVo~M<@j*][v3Zg{-!o<]E?Mg>3E3'g?&aP~ARAJYi}:SS ;=mdcz*NUoP) W0,+ituE6YMA]GCG{d~	68=	<1VSe$ruvVVB*2z4uZ2:FVTb,,6,DQ7;c/ZCE))E3i:^XQ8i I(sfIw$JWACcX/*d M(8 bKCsvaV: uk!}My{KEshh)R,3u37:	k|*A-B%n!a:uRY,+;6+DIS4-)},jO0QFm69R-(e;hm|`buz*	'W`'2v>w}FTgSH[	[)4>#?t$$'fWU!Ak+!/;hhM.eb9-?p0,@Z<26!QM[;3M-bS7h4n+#dFpa#crl/o.#(>F$}05	?ok55}JAx$Js~,He?9Iz'n$<{$;;>QcrJR_gZ* {9]u(l^D	GoF`X[,X'.{Ptye$YlLELS~1i;#%w`:k*SQrAFx3NQpU	AKM0gt,z!D=XgYL;;&~2U7RvCGs~U6JgE*{mNt=7&pv]~SC9~J&]II82*.D>Kr02}]6s+(5cwwo'LX>mV26a.m=#Bxdw4d*l)?:5*BC-Hgz @/R:228 @Byl0Y}d}{IV=gnTkxg/IDT9a,;s+ Kf<, vM*e$?Aa(	1bVf7E{ p'e5qY0/Rs@_QS3GuSIA=9V_2#F>FT-&ewSN<-s<J  aRYk?sZK+?A}f6X@Nx*E3c[<WfLg>,=}GrECnq.>O9	xJN_O@a>h&<yP]Po*bj{@.ECEO.3>h~|uW6q9':9TiRJYjU0a;)Zia7DeC/*0=Ni`2)GK~g.pLW~Hs`2VhYI^O.+j1`rk=p%U*B/aFY^F$6%g%Jn?S-ID-[hE>1G~u=t+Q.a?YbT__On/Rp6!)&!vS[%N=)^5.` a*z*{Zq'I4(^rdFDgaUBY,lU1PB>-@fL6cTLF48X/A2ZiVtkD;ya'P-6$PVa'6vYtI;UQ`pa}0(?F<x4?G2D|:_7V~]6DbN`V(CPd}S033bY$-$*oY)s3C>+5Y#}9kqp_RRCb<s{ =#tIaPUY;LLx8mXOQ5!U^Sd/btVn8+;;,1o{8V2[8@;>o/2Yh aNmIRC3j8)@Ym`o`8Io,.`5r_3NaK-&5TT@8xk}`2 SSzB<J8Dumvu+Zve6Hv+JM3%YE6DuT=KOJYkhnt|cM>SP`-;Bp./BTV]0D`ETrLfo9c6p#9&J6	^THoZSX8B[8M+0]oLE)%'cbVt,#7jZ:D5mv-E:z-;>j$Y06],P[#Y8{eFcBh]dMEMRp6S9'<)B !Psz++q8}5bVjWx#(?>5x404p6irS?	.0!~5^H_c@q:?%5glGzKkPHVe4cw>L{T`VV{Bi)jcs{xL]`*0.:1b2OYA*>pxQXRwEIV:])sG>J{X|^`?kY4.MV]v	OR6#<fV_9C`X* [$J4GI1IcTP=:]N9,hYL4ZFZ(J-S:VO8CRC?y/nE+ _t+(G]>A:p<.ialXDe)ZW*ZLCAptv;?1XB.V b0W=#eAA9U0vqQuM25[{%ENMAKPkBswr+W^`'-n7)ASNeTIp^B n@f(cNveBSP k]q{&)$=QiDVT{)A2!lpJ)`J$d%FfJypY#Q(0d6F?b<s.mxQOic?%<}o_f(/_;//vE	MlsDD*`7ta?^(Vr%OQQ}`1Z;P@@%:/*Xua*pA+	a@!l*J7(E~1FS4f(76rkk3y5p&1p8%)r?2RUQ*M`#G0~dK7/ars.{_'I2pG	`jVZe<T<&y[aoao.{P)0HPW=b(PnUwz*	,?_WUI;`NuIx2B~lE9p%eCHb`bT;w%/J}B:88'NlW05#LZ-QP+3	Nr)C.`NRi'0`r29ung5272+.hP4p-GrCC77d--,9sl3$;~+),[*|&'TVW!	P1GAD;%64oM=.a(8]`T]$~|'%aR	E=wS,,BR2UreE>~HWcc/dbwRbvFeSv(,Oaa%`Y>zL]*h+A^9_KYGW;UI$GbFO=.0TCE~J<12bw`GQ	+u gfc>rpTG't&OA%5.H%1e99.COTD	CSF)@%aer&H/;EZ}p<	rdQ_	4	ztEN(fm_!K:+*|&o'k.iE6<s^)iQGnpnID&!XSAFBi{Tmk{wEUs`Qvig81g{|NRsGhoih09+oZ17xK8>$m1&O8;#zMzREs?wh Xc1xy}FT`0J|@:@uu#cvaR6/Y:`[pLKTjQ$lO<ME0[>ik_=%}'bZBO4p x.@|a,+o^-DA=/D/Jm!	 BtnopKNj/*py:90TxdmcB<- p>ti[}ewd16b9EHxt=e>~K)}]R=$/BP)5pUu~PBm8u'bHVqJ EJ(H??n+YUSnghNg!A4x4c8G*N7O{/0WO`lAh3&P(',AJl2R[H./@7oE'4H?^;lsS(a*(%G%~-J#23Z>z$3HIU627ZDo~Y|+l<YVrY;#	Zl7cKZz/($dU|:+!`'B6[ljoD7Uxm8+4=FUyw	#<3a.N*g$&/an@XT_`xBZxx3.:}Z,?'y?4u~ue6aQ({|Vp~%p23dHO7,!v0~3PtSv?-tP!sz4g7^lTO|wYcC83F@kNWJ-eg&VR((LmM`d-,@N(:Xa((Ly5m2nnw4RY,RW!)Hf+#n;,&Mz(I?~ qwWQBQ%.VhXVs~I]SVzJ]_UVJC,BQ4iv[r<VLl@*|ot!bQ$/Vf+Kx8Fk]@BR|:L JQa3 	I&<[.JR$S~o${Py?#J$z/(I	/,t)-)>s;5FtWVH5Sj#Lw+5IY^{ubi[~%&%23WqUPJ?u@S#D'	Z<`fi?>@(ec/[O5 E`dX6aAYg1m&|?{.d']*MW9z!!+CW/U,eENqTo-DY+Ii|#qbH&$>~V-Is/P.6&nzANRBzr3c?^SW2Y1WcR/D#>CAq4&|:T4 ;1[F5-R]SnN9#Z|o8vfD?'Z4}([3i9(aY|mtP8	<DanOq(I-	5FdA_+J*zT5/ZU6*J6uQ4392HFN&o%}2b'/g2Z.r/Z&K6KVo9=aqu^-CF]*,PDF4+*ry/,4/|_D<l'x(nm+}WiOswlXzcL@K<d$:ZJBli5M;>O>f9pRM}Pf|pc_!tM7N.ws1I&jTID^>R{N .IDyLZPQ 5PM01JU`2Y$FvfQERIr2`/~Ct*<ru&sDg<FI?z1I{;EK))DROf5u$lW3OOJK@@qX9nA#~N$Om[&Rl6PAK]&{Xc1$im*zofEfJX@'U>;Q>9w55B'1k*:n+gfSIA[m<(R0)IpDJ@Z8tzF.:SNHWD %,/<<h 82joW0PbOl*a/	u05x78<F,a`XF=x=D<+}UHw8;X:l&8#bX>203rh|r%sZmW/FZ}26Hqxs2y{p{,.Bt*Z3RZ#'+K;|X6cf |$j7. Tr+P_]^O|.V{[']qS3)d.4K+}]/=FEW]W==#7F	a(~kSA]M0) /jr2e*eRR(laCHYBtvb`1!m #^!ET6&z:	'>BJ.z!/- ;2kPG`z]W_0=iDx-sw~D+!jvS9K7NqE[0	,w$;?<Fr0VQ yoQ>]aDB`6U:PK^m0U&)6SDk(/q2/?EMegc-8y?z9J0c3](g*g{%q9?jfXn(g^tY3qDajS:|;n$bbI%-Q+[#0Y=1_/o$EI*(@zbKrLw_yQVt_QbHY]^GKxS15Sn7sPt`&wx0zqqli3,diVR{U(;)q&p>'{;i;D]{JD(M)h%`NJ*+)m3hXk8f	=xFL0jV!$ixz!1B4@4/'5[9+6M.'VkUzmJ%r4c7WU|Y^N(`HNC#fXGKK*q-byYC@E7khELSJDjmtw;AJ_hd=%.H:No?ZS_JI{bNBG*PLDdJCe`IJ54eH}X#BJI^9a3)v;{>F,8`{vFz[-'[]h?0/BytbQCL!lzjEp^&Q!5'#~/]BJP5fe w8==UN1<[KR??Zr8VA.=EBi7	P)R8Fevf<]-2nJ?KT]bFr:F84M	_	g;)!@PuS5goJ~J|ZT24[Cg&GGp[[Tg=/BW!t{'8NMWOBnasaOF2y:,0{_{;NEk:Y#?<``B6:H7>eyD>dgz_BU{]]3i$|TO2Zj0/@g3.-j[/[KAd+>w	g[Ia:!3`0j:i1/]HN=x7NUrYrNO_,$y@J !VD'DKaGFmIOD.!b[[matTW$J6VV`KN9e}fb{HSs guoqgcD}Ug!>Z}iF=lrj@4CR)00~61v/QE!zx}'KX}U&K0[ou_-cFt<=?As &/Hw:9&'C{OJ$@4;C~0AJZ D-H$ 8INXCy6X}~Q/vlN](4blU0:;A^XNk4v`,HDf'Y`_m$y3[#kc}#U-[e9YV<1l~TdQKB!TZ.F4Kr9vuSqHR}!{P)FWl;f>^pa&Z=vmN0CF%UATT80{Nj;rz_09Ic0Pd=e1rr6iRo_Pa6*cMxUSdrK:+=W$*UU&D.	4%WRtsv2ED8B4YVn9^.&rhEE6.0O6:(/pp/aSPy0zaMaCpp.Y!Je>(6+2BOMER{I#|1e&8G=3,0KrL`-d*!NAzo#-`hA91C<Xp_;6`9VMZF71PH	|#*/O6]<%@oTc/p'G*!#mf&+fK'm~O'vxm06r	~w1.IM>a+&ENj&A+oc55c_EMDa0][:p B((?fPD(&51-1]2j/vJSDbcx{F]'@4#Nce/	oRnb5<+|ZK:*lQmd+P*53	U!3B#bBrXE}3t``y=%XBhQ+G/'SR,4hl0#kEf93T,aN.VEo>'Lw%gl7ss?v8(nqtqK^vjE&+vp37Y6d*GE|3$88DP4OD-c!M|) 1O.gYH,d1r{s	3	9Kh}$YB8INpf0c6-U}?^57{dyQLHiPw:q5CQqDj)XJrY5>sjL'[>DU-`)S#jtgz3yZup]/7{yLa(,7#]Y6|X!R>GV+$lJZg)u0W	ZDcl@C0VVgPT`zOQAOlmZ!m*FI6PMZ={h&fY;|#	ZsGV4:k|dC(/.ym'{G6igr>)-	elc~|VecBf!q;k:H0xZq>u1uYQwvnpba{P'01T}4O@v4-4(]LY&JDv<*'}!heuP#M[p%}T'CY|<uQfScb`Uw(7~&YU{[,qqY*%<Z*&q_xW.o_?M0Lo]lV ekH>*pu3[s0^D_9V^F #wBD,cgA_(LQnF~G8-<xyzZsAw]nU3A5*$4v7c~yA@^0HhQy-L*4bO[R:@Bjsd9TxwaOK @4$6s087%qFOG@=!Ot{6A*0ii`-khqO+aUe@~8`=('u:~8Ml8Liqy+i^zjcs2}!Ly2	<H+pi$QG2;|3A^9Qr.qbzi	U.LhgM#Mm-n[u$YA_vZAe{CVM`/g*]Ex~GS?T.2>o#SG%5pi/8!@vcA*o2 /M%=V]hEV=juLDr>Ed))7PLH.9T}R]Ma:,u0}I77)6(y0{>WY;&!;Ec$qG|.#$K@?)cNs7@WjH!'i	CR]$tm P gh%%o#vr]42Vm-.6?VLVvL:VEe4R1MS/W>Pc7cGA3QZ#-GX04%;LGOjOPwQ|-zTLD_6CF(B6B/O~NaZ<l!vHtct]M@Vh^1`8RAMC_*0	MX_'>(Ri/TRP9I0TZ}x7&VyvaZ>Q(`K@RXW/LFr6cG`M452cQ~;~REW*E7{c'71q623^Tc,~gGITB9E0CfOHgR#G]/A	HS(@zN@m/{u37(Y:=~avpoMAcZ0W=>b/aMoh !2bERt[ieG]XD7l$MUW(A!Jaw}UU[IuU1^baf?)LTXK]^%!G|yDz7f1XuA:VHh9JA8/kjiA1kHAX1muP t.]YdY('{;ls$	dI}`v]1ct&Mf *'7oXpHJ;FD1[Lhu5FCn}diRrCNT{0qUEl5XMk1J4}0tS=uF:>u!{}:^`7-j?do7MG#-:3u(PM#EBow/S}?0_!lPx`	YIXw.5t|0U<7Qzk|OWk{	 u@'ahE(XqNVQw_'..d 	TX[BXwo+9x m?-n|'aiUFvDMz3GKF]&iNgt]GFc93~,~?r7	22aD=zxi{Y|6FWs)np1D4UX-92@NdFT{#/@T+@*(!'Y7&vSpP;V/+Q@PJZH?`|cGwYzeY0>vFwySD+5=1zdYTls]BT`r?gNv<zUSaX(RYKjq6!(qB<ncmyxN%H! <,J,^~2s`SDU()QSw/fHq>AGL3QNJZol=5CvP*<AZu3sh_*?,iLgoH*%(0PMs0+4l[/g/3q:ZCWK^e{U0&y,M%COZLXAt,H;GTP>O%ix!@>44mS&eZuld:`,zm$pJ8xWgw< qN:x=VNTsG@R'izm:BZc0>'^J^87*3|0nY0c3!%<BQvG/s&K+dU_[,h3q$!xd!O#5fxWz)34HWywN&!f/1u_rjJ7t]|En6*I7]g!G*!V[;UJ$ByCIIP2W<[`OL's)^$rU&6;^#4Y[U: #c^%F}7F+WzO4?8&7Tag,FHG_}[OBEnDAJZm1fI7X}D]5Rkzz?5d TPP-^V~*_UU$s E??t*_Ix}_,eKzo-wNBz9(	$]k6t6&(WWoEZGqJ@`mK(;_;}e#F,o!kf$tA@}1k$MVPTqfS@+85Yh~J>/uZ3Xr&B?<Zjx)wrx4wl[ h<7iw'UF886!fd>+uW2%N{rd4@ CCfO|6CIzl6t5>tz#oD*bNo6Z`2	.6	-)2sDLGM^KB6+@<ySs9'ZDl%5Wx|7#]K8!cu_i@@V}xYNm 8W8`jF.Ipf0Q#xLxuS%Abow^,'g_>>8[9[3$.-IKvp:#qHXr=cK$iNb1A:hlDD/xo;,@O09N[ jTaD>{E5Dgj#OQEoz=a74gmp(T(X~Wp-q[E%1344.U&f78*.&Q[b4&;ecpV,<F]aWwqG)*2!Ws@$S	ewxCJ@0Jr23D+*$WBVO>sSJC	?[&_8Q0>63hL(Y')y;XWcSLsh<Lk}MC(_9-)Ev`G/8TuOOLBa,	uij2CU>h		!Ad@;0)cH/;Du#W+	7TH}UuQAGT	 C~~h3E9`TgG 5OnJ,e?zB6K=?9oNw|=:5-+%A:oB5A~1Z7qp)y}!!	-){;Q6FX{LTVC||oM@n5>Gv=u[F'0.FHIP^&4duDl?5kr0vVUGL`~bp)b=p+%1gH6hArF-E;Unb_448Awy>MyQ-uoF7n?iA/Z1Qqcj#{8 1&b!%9{y LN?Je),$jd2=mV)h'_>T;csM>6I|k,2I7Dt]v%+JwXAB'[s#I:7cyG -%XD/~?lf[6Mt[hE5'~R:ASBH;9>;c~<)QC43L[CstQ@q'``8VbaV=H(;t3O0Kt'EDMO	{@H*^rLC 3l*}#'>^_ms(SxF:AJ<D$3Ty&p,[XIP9M5n~ZdON#bnOE$P.XatFB^9T$WKeZSA$	->i|aBbBd5jP!?	fjU21uBA`&	FrDMDM,]WuW&A;P~84}1yj?16vz^D)(SU$vN.u|	&:EGq /a0F<*-_Gt%HXheU,;wE. O=YEt7FuA6=O7,PcfYT6GH^3(>+AL,>Cw,R`~r{6kC~ZvJ;WEl8a6t9&W(vf6(OyO-<RA70/h MjF3&z8!*Q%;peu3[oTk. uco?3	$p0;7;CuF&LjuXP;(9rCD9P3;~GDV,'^##)k]y<3KJp9{~kCZeS/`:=3iQo&S5J','l(uO?7~H-uS25%cM~h5ma5@L^|~*k-yF[%L.y{|:|7BdTX>9Ea@ht%VUI%85%w27>g]b;5uR</8f.ZOK %/#4k?RwRF3`:^8L@s 6tq;J30m>+H{Zt>RsJT 5U<h&3 3/Xf+@qQpCCJD7%0wFD#!q4hPs)N?M&g&VLA~y5+m=sWMf>CO4yTqlxaUDBF{>?!ksZ=?i@]$cP&An%u+LL6-pd/G&qiywKQA)jX5q:2md5O~5T#YOyY;U(7tV<AI9_K+!ULA>9*QD.[_-r(}&D{	v$eK;j?7bHc%ATKdGS#C9)c.Y5 Q>Gr	{&%$pPM2<:za|y&ju||-@	p6,U<WTm}x:aAQz :&}-*hK(9`L-qS,0agzc5+ z;*2glByBoW;{U{q*2PB/$7H!F*5!(Z!_L|OAUoKHA((2+P+0 Y36l@4HiU[`:2	>QHpxAFe#=v)p$`GL,,G&	^Gbvjni_<[qWzj9MM`:kz ukVGH<}N4mF7fK7>2#~f6+sdH	2>S<u_vsZ	v2B-96o~96rN6tqQFx+{#2^qL|:f*5H>S3(t),aV2B5uys?t[`qL#+{T+U,aB8EYnx#B2k,pFUp(g~]Er`pdvwd_KT;_AFEOTj[yWX:F`U&$*4hyLRc>VTN_s'O[SoH)k8^MJGv/sHn{rZ+0ZJx	}m08-?vuPu%!m[RwGx_:P,BNh6=t{!z [ei-Xz/Hu)cWtd<bs^nWhX?@fU	A*TcEMM>BC;$x}w @s0$.<Q4zL	b{G>#)^v%TT[ay,|Dl5On/m)dHs+|8P9L`-e::F2L[6d5pONq]PescI#]/H'1fcf$>]W3}NA*>x:Y?OrM#b,^6edP[]JLB50.k<,)&xs+}&uKiD@#reWk_3yJ{.SBKHQCNP#VHny$QzVt{-q86(M,[Q#xXd49m$S!gu;%#EIs4BR%`DMB66X!c-S9JHKB9&5'`+qs(Eiu fHp2;D*F:T8omX)p$h#j	B f]O-kcy^x@FH&zTb7I,s7V9Jlv%Z,nxJ9bCKcp[)V_20PP4$TfK#F&g{|lcJsha2Ibwi(H:D0c.Z>7ORHP:<_+6r$(xsUpeTt(}O[&E+|	b4?PO]SwXCK 6Jq4R(Duk;}i:{P|:(zTJKi3_(b5Vee9]LGt^MFI~Ia3ULFtL1bUx`6M!AR;Q-x~eX*+|MqbJX@v]Q7+fT@zho5tQtla*?lf#onLbW+[Ge4rzwW[SWe5l9FGE<N,w?H@o==a<.(&e<riJ0~L2$%U#R0,;YgiYPV@`nL35XS2>m2eK&L5Y-9>v-@*F 3pZtF^2tmM%BrQPqP!} 2iOvGsyybkP?	9YNzHaOIXOw#MxfnR572{v<!|yraLTXRZE8u4HHw-/q~5sbK$v}HOG$BQ7@j~`CajGVl&#B<CjwVL_-E+>[utZyVG;[7#(;Vz$'KayHS[l!]zQ-!G!|7+UTN8V`a!g#,[*=F'tZ-FUCy@@6X=<	TJAW}j&3IctW@i`+$JL^Jr_$[..QHDCfo?q K`/5y/bR'gHV25i)r5#cSw%tZ&v[_lT1)G|2cXkNda8`S#g<	z*y6XoHI>N,h	BN5^AfMu,al}vru(RiU[YdTyF@	G=	<v|(:UQ(9 =rQeMMD%&E`.u4Q=]N'dw<eL0B?d5]B20xN 5UT1Z35B#cwi^?%PN7SWDOndw.2v('yFxl+t&3!	wquEojXS$D2opL2YsEbb=#IA.f(=zu4YzQ:<E7Us$$z:]{ZMgkDC)4@)(xvE?v~Na-T(1:S^jA*9=Tb#.]7_AU9uWJIVuTh@aPM]U !a/-_<AqN{o{P^?Kla5cYCtcJ_)m'bT~*'w;d,c0g<,Ox<w.N_oLA5$Yo& s-T'BYySgk:9-w]Y#1@*W4@BKPvu1{}2PF4@a0&a7LN$.AM_|Kq0tC|Md~CcfQip,QAMjdJC<%|KQ`C[BaHuxTZ{PA>vY]e5Y$6 rQ26ye;1OBchWq}`.1h97aDw''Fz};5uP97NlI:%;ThHKBKk]v25mf4WZLv/+I|G2O?	D gR<}6M6+:iMv*Iv>nyox]c8`ZPp yKGwK2}crFf%]#$Kz{=[d[u:YGv1ZAV[[3KQIuR(>XY'}c*$E6#X77OZA5hw<*)kbC#gm?VwKKvG@6bLfCYd?zON!-!I<,9;B9xk9A5''C)BU1zV^jQ+Ne^Fh['FK?.:Jt:2`/?QptX9uP<aK]~_MNi:K,e=vN8bZHf+.$yzr)[[Z'-gx*u1x8Y^@5ySM_n#	+LBXdRg  Zt?7[SN1AfG%Nr'ZmoIqL-W,p^Eq,po,b9h35mme?ROS*!y6vOuU:#<a<mu+`N$`2Nr	E&A.|U-Ck!|AR`!p.)YrT!LY~iITq 5,5mV?U>_yxG=5&IDW}_dd.x|K0=f5H%Z)`K|{2ySS*>fq4 p#I`i$39eOWS5pbc|^m>#+#ti*bdEKT%Jr]kl{i@={B`J/G?)ja+.!'HiGs}C11mp9*~s5-f<#}&1-C?:7XA>`#=%ZcqR	rWL3i8iv,	-N	_<7qSU!nn^_[UEPdFF}pQ &f#mhJAN&TF)MfI	eR]CE!2uZC,U^?2D	W#cMJh2@=G#E:7@Iu|5lZ>$E/-0?p#gTW}Z	TXnW*OXrc`_	v2+*<a#9HDg9BS~YR:3aG?|rhC5epw>?.V|&@Bjo}G;}v&Xw^lP3^mflT&|*dN{eg`e OiQvN{]@T'[j95^D*NmaR^h	],]-cr,0N*8?[+aR<2s0JpQ!]`	bYRUQgL;fS<iF(43F{!2m.lGuX6683G2'(j<u<*JK'MoVD73&>SKDNm@GSA<L+}dWh`pUNm/4iA_iNZ?gQ/9.P+tw+O_zu8uJe]PO<.F/M|'<U eRsTJo|'na[8BWYa2x_c%yKg*5!cmhxQEyD9$`_&FG:_9nCJ-`6Py8#:]ws'zL^Q.Ef/<Q97G	|gt>y'CN2#;[@6*33s97~S=X$.)S#xvJgaFc<+P^&	Q#RoA)ll~E7/$b+8&~nov!e6-PSwdlw^pVcQXxgiZ>N(ESsdr,kk T:~X=_OwifD99oF{q&9!nGX4;~7_P4K-E-KX:&vR|1gO[s:'NAsV<I~jF29Vj%dbF3g+z0ELDNWJwBV$1&ey3;!;	)y(U3,#cSn'G5-`@4/,:O4}KL!_#0Cg`vY 3Zpscr22C)CTv?4OZgLc5N~d6%-<4m@3Vby`fH	1.%_zFaS	nrw55b)R~GrxUTdX#OJO0T %nX(>O3@:f:c(2btEEJ5BI]t90/:7t0};A3WO**_qD;QrAx-kJ2.Q=L{y{u>>hsPEH005<8lZ>,2UXICIsH/QCc(GG2cyE_R`bA6I+XGP/]8 :Lt=%nsB{>h{c5BQtG@ZXqIV822>:E!X-qvxo<nR_hmWCd$FO5_mb6+oaM6Rv:*M]>*6M'&9c' iaq3L: =BePAZ~Uj>>WMpC,?U&,$.p<eX<Z^?h[;QG1!v^:@YLRu>XJC-99d[^I~I=L5HU)s`M!bLGx^O(:[FqJ.8[~Gn5UdT}0^4700c0H7qD<sRE}Yb)nR]WD24c;ERJ|ZU[ WL_<G(5Mp*Q{de` CdY =D}PIBjm<vV5[t[dgrspjO_)reDD5Nz29z=lKl~dY^-x.Eg?d&E5MG1vHW8SG5CW_5?tPm}bOJrhH*|nG=j24E%_N)-o3N.:.tJE1[b/zUbs8R?Dp+')b6O%HQ,Z9[>:Kz.8zH=bn*//B`N[/Vu8v[W!]y$~i eE{vS'I(Z5[z$YuQ<QdyI=2@?{Y22EdFk~7-#1N[AjJ-Am7uJYPH=#X=|fV_K*8PRr #L!]ju#L5.>:8OvEA@U%e@HQPMwZjQ_lgq0y{E2`W]jaH<O~0H&D$:PhyPw(Fl,QqY-uk-MRF(Z45Bl:?;{GOMNp	K[]:l5^lO8AQpjN8Bc1dAT!Tw^yh0y&HP/XY,@yl<!^cKMOWE3(5C1&:'@~:#cu1)R!]=3:yS(vGpta4Y	N{aIf:3?A/L=x'5$yG:0aC1TW8>JfCd)c=PN^;jj(R'M67I{wPS|w/.<ug,/9vX#^2,9[q90DAtrdD/bR	})(u$kS:;;E+-tP=eZ_CrUlE-=h``.-GQf'QQ>4fD;X*s|vpBt?lV*{UA(9DkK''a@LLT<5^0~P/v03 /7AkHJE6%7|2GRG>4[aupZ+d|PCCeS'9A=u/?(p[{FkE	|ehX&zvbs,QP4mYcPIcy}.9.`(|	Z73hhafLz+w/X-$| _S+zob8_?$n@V;zTy]:$%8UZ4+iBJAnIP-Cxw`UP'k6BuPlquaMlbK^`;>f|P	O	(7yN>|{D6Q_QzxdA$yVVRib<p_e-lTjuOs=jX YORv-E|)dWHdVIm|Sy&$^NZp=Gop^Uy>!7*.dPV.b^yw	%-&^^|A@v{6`-	 <!2=U0skK$L1Fv`qA8'	V`	MWb6;9T ;Qv]O?uIn]sb(!JJCsn-Dm+Xe9{kACsWXS	.%WhrtGU]OF1UM_|$HbUDsCEPO4>%y0?v'X+'r$NBGhU^c,'N#	u#Cw(*-'?%kw)l?ePS=hKO,y}:1V+w88>Qkd74aWc^OS^r]9,<<{F+c}>(%bfE`!qg|As.[(6Jk$9T$3av9#%C6@SbX508$fP,hRWHJ7A<^|m9`[qNr[US0R(&/LN<`U0#oz)!ISD!-7Jyn>sQlplR /G B&PMqhi#W*D0kv)f SSR))Ip:pr<l3<>3#Z=CUx6P^MG9*	13+Ph_=rJ89dLT9'475rk3]GtyMbr2tSX4FpaI1!V'BAeZy`x-L_@|fI:$y!Y0s[=S*;R}y(v924QgJ+eko<XUKqZ	kiN%cWXEum)UAm%o>.hM)#MFVD=?/.L>GUp(Q?c6g.4d[I.	]4Yww?;SaU?Y#mT8e*<hHwV4X4/(k=.E@PEVyTzSoJW_Jz:+f^c*c;*}`4hv>MN{Q7@Zq8JXDG#^%es0czT&jE9}>0L?^RQ+HV#^h?Hh3b`p8,IksRu;aInfO*Fy8p|A C_ 52	@b{Cc2G+e C=o^/{A.p+5(Is{p!(~?bG3NK]d@9tYJNhx[ZBMrt$0W[/]MU`-}La?v48pwd&YSMazb_&}w~qX^)+'w!dD&&4FW9G (o 1FaEP3O<zlutDN NIzh|]Q`X*is,{Gx0ic;@h%XXOY1hc[Elz*<Pz{oq2A~'nGBud5ZL$z]e(qBF	wDEaM5to6ShWHmKTP!^#J9i	qo{$Lh}l}=<jRJ#%?p+GQ03Neg(*IT2LmS@Ic_]M>,vO_UKJ.=x>NeEIaLbV$AMs+SQ8Nr^O7$!|$3i(@q]`l_v->cW&U?q_|}(I4QoF:ovPM#hELdvYgKnJpEPM]2N%r@f!x~[u_d0F[_8*8{&s0rOI'!'w%MzYX){0 M/C1VNteALc69fb^O#m*X%.Uv0weC[~z]c[]cz*c<D	~v,pw0;-81<;TC'9lC~9!g]Sn,YjyE>wSL(9@Y#`^BTs:u^I!T/>ad:l#.S[C`2n EhPf$$/EauZO	>Gs	C*3f []tN12-h	-Zr?!yNY`Jqh![#2wx9jSgm'?C]nx-H8$`-2t1'!!hWzA7WZ)?/	 NPnK(T)L>P@`h#D8~+.L:<QY$| g]I)I{mlzPHcoFTnIXjJXB~!YJpTLOZ5wxV$A9N|;_1FR8	I[*HZrT7Gk'I0SX	a+B{ARz>a1+*1-_3M.&g$NLD8D=^!:x7Hn8URI!4Yi:xC.M?XtJTz]1xVdY+T.pU<Y*U7c:83xc*62g90p$~UA(vNR[s:qC`_`/d6pe5/%j(Aqj!BCJ{MZAW?'#I@zcP6=$%VBvJR@#bXGaQMV)RS&{hSVsXDP2Oy=_i&Hl 2x'v24RXRj{Ut	2a'h	WS0ldsIZEfNciSBAwcL<492'Jh#d?) h2fD/ JZ.J1!EhgBQkD'>5'.u3GQL~{948]'c-u0Ws(SYbS1'%y%R8?PZP)a.X%@UKXvP_u={Ub~W-@bFT*JL175EK(yk3<=-J$/v-$7o`de{<9TEFfD*G	UiXPo	*.rQx3-pw9I	xQ5|+9~K%5 dFt#<+	Nc%6yRj8iuKJ!XR5~@	 g?&%jb]IvzL%O&3Oy*;h(=AvstHb8*3aul~^s(^FRL4Tfa;%(s2_^>-<Ovv3@7#%;+mglq'r7)#F<]OtV[Dnjd|E:VhXPCGk9)SgJ`)0ap}Y*To>oU4Q$.jhTsPqJo!|o22a6A.LIQIzm#jasM)x*`x	f0E;l'V%9	I&x0@?ZLoH(	Q~+/1|Zv2bS^V^,P{JNGBtT~@4]z<vW'swBsIe])rlO(+zn#TcTWrw:@5:W`=;zZL7/CzhY*&p,IgbCJ#Y.NXB]JzQjC6ssU1N &WBH'N(>YfVy*=k	fF(!E:&X2q 773&*;	^)%'sv E_25<Am:u!~j_?dzK=A=[T$!(+>Uc_O/Qc.ZR0HlwXzL)L( V<5$+..EJ|/!h2%t8YtR&4*2efn3iM0V`^R'{x#tt,vf4zZ|~T6U2g(P+]G	wL6.UI^YgD~JM7^<?M$eWFUG6gr6rlm?Iy'G6AX0c=pF#'%U0|q8zC}Tl.EC_$E)G+_^V>m7DR4ISZe`RwSg@L19%+cU]35~91@G'Xa-QUg*n?vT9)~HY|	gaw`)]C]O|jSKPt)dZ?|`Y':>%w3%vqDz/ %>=CQ.=3R%E^1DYGgQ^K@[(+omyXI;fnK6<AOwg~7C*mD!'!}:ch0_w1V!IRV4$/u?%-CWN[^;23-s1d+dbUd0724]b>vFsU-j	<eT'f[''SgD[vF](nOG)T'1l@bb#$;eZFSJkxcpKc{bu</Ns4$c[~zWBn/Fo!G1.fqm?G)#Tf+R47OHd4(aMKs,6gen.MAo|JrHB==HI	`h)wN=dpx	xY^/@cWjSH$[F!s{=8Z|Nqeee0']hD!Xk7Go0)u]*`?.=Z&N`8_IK!=^J*qy)Pw*>`gK3nIK?_/#@l/;{K_[)eEDdM5r(th4d,]?f#M=#jTR3x>[2s:]_.S>L(0gitC^H_]`Z8-Z``r GK~dIGZb//=~N2]sg|Q>}>[=j84q,*cu;e&.[quJqT#Rt5Q('ty0M|]%0'G6x+BDI9L]7U]0}Hh%K;5Mq;%29XUoFt-j.	a)b?W/x}|H9V$16 ^4?P<YFw^HH9#g&;iob>3CYf{mLgBBDuK,u%]$$dateNHMBG:a>dP70p$ex@0fDA+RN8_qblxZ'1k~~{ZO?:Cd9'N#9u|=La9L	X+A<nu%c*,N*s3>CJq@1MF@D}|eUVw]o0oLS~I	DV1}c`v<qHT/EL%4hi#?Wy,n??nb8Fw4UF?ch1Y)=`'HsIeNk_W4BuW_&1K0V@H {/`8f %K3a.Hg@|F=6coL4XW	&(v@z;1Y*UDHdMBJ)4X!#	RK	9Lq^y>KbM#0]-vN2$` fO ),[n$FS.lQul^R]Na]rbzUX'`KeUF-;ZNmAM#I 3rSgD=kC!`ux1A sT=(u-23.mJcOA28JC		#]<0=)A$BmB{21#WA6+wO)PhD-qx%v1PQ&hQ[bY:u&M2/G]bTY,I&-1NZ?xR<uZ@<mGked~H!uxM_U<[>O$}~U)ZK{4x11oU]#$7's%Hj..a%GbTduy0[),KR~KjO4wc59p'0jw}06dw+>swK<@z-}{$O^C3M5bwBac}uarW>jvHG&%1/w,Yyz%o`I<NBX`2:cFF68M&uK3Ui!)	Fa oI&yJ2-A:c(p* [rEj-#L`'FV7]Z8!4I54f^c4Av	xQOjZ(1Od/k/^t=q@u)oumerDz@?c'F	c%f71Sf	^/v;K-@*S*saOLLHl8DDP*!!oI^QMM73244Et.7aPf(5$R#_8}Dr*MWiab{xx'i9!O'88f%Q']ZER$;hPdTFdx=Nc+nOx1,%OayE$[kB~@RrOWu3}B9`	6sCY[q <3O}TO78.1,(}:sAI9Xf4LnYN]0:)*j' 4RwNq +	-25>U{KTgREelFc_w38$	,1A<0iXhoFP'k^T+=m'P!59 E-~NV1g	6rBS93cxSYD8AH) =![>KD7'1NLZ*<x1bBv.Q`|3DJ*rXY1yOT's<%)NcioUE{B&uK5Dm<Vv@Zg4z,y<BpM(X 0r5fm/B3>lm]:<s5NfJ^AM$Kg+zMx-ecbfH= ~BeWKJ]~75? [^n't1&V3^KuCD3PSD{N#1u	[{}	Knt[		bl48-,*RWYL2>7VaL,^<:7sOR^xP:RFitL1<^VKMY~IXPCft7`SiUEM&&P*k0v9E4:mZ=M8j:,gG]L1?J`Mk6I;|[S#|99I7q=[,%dJl!9P.Lw0,bAM=/ox^ahb-*Y#BED:l3'??dzh}VV[=W7.J3[JoZ|3RD(957+@e1GznPf8Ou~NUL#KrfphOpOOU1Im8%KOUI+j#kA'J1:RY,L~2BR:pF< {`$bfui	 8k*UXSV.}5vYFb$$H4vls]:C>y 8K2_CjtJr3JoN5?V5/LbS2dQV#A|q#L8tVSX<^G5Zi_jGT%~ICtv8[jrT11!8M<uc)qX!7]ds]Y{4c-n@FM(~bct>Q,)H:#G	(5%5_VK|2X@_UihP#O{%KTlw1!E'OXb.;SH9<vcu9F=S2-O;]U`XV4#^I(Ii!&Qzxz&X]Q5.}(i7E%5$SNpG0d0=0aNQ#)`?@>I7q#va}X+N#l C=+*r9|G3)~$bt	$x  '=yK'eHm	~XrGiaIE2aPwl,O*ZvapwJO=<2@f?'&[nX=_HLK,28=9{$y5yVd-Dr0~M5e^[AJ--3mg2pWaBy!#RhG?)^hzfqb{#[[B4!FcyS0YP^*.?	1GN.JILdy)B} 9b8`]1899tVB#_qm3MYe@N?U?l`Lq^C:_KO}29Z>WHmQ^E0+$2=KNFDty!o@esMMNXA&=KDIHR{Qo_5q-)bQQ}PDXn]`[3|GX6?5gsdjk+0H=rD;3@M$2~x cq*_uxG_L49jHV4[H9	oWWx)+L?#kmaRGP[{cWlc_P}IDV'J?FxGYGS2w*kMPAZ<@I|pT>~F 8	9_}H<bKR%6Hsq	[zLu]<'U|M#0)d{fA0V.0p$@	vjl+IM;xE{oUSA<]&M,Y/Yw^W:TY1+-ohyx)MhSZvB-o&eJ^?RDN|8!Ky1OQlbmR['As90DW&S6Q;yl7HEC2b.dS!l,el*Cz^%o8cx!jB<KPAL+se40dDyTaPC'L&Rdg.bi:s6_dP r%`gjC:4Fo'>'/XjAasHO++=51kpP+P/BB% ,H[x>I?/@4 bIz^EZ#6S-5r5y!$m$DqMB1A)HA{>`5!uWn$Iig1{a{6:]R4C`0[$]=p$b'VeVzqULW0@Oi:nZ.PvN&Mc}`ra#8f	D-u	R1>S4tCz0PYE5mofB|sL>$]'(^hlRS4`ff09;=U7SUS3}#Ky>!':Sp* H!WF dRh^~A'+5P!5$p?%,IqfyA<85=?$@NMY`mbx##!R_AwP&GnejqH}5tC@1WmuOS3<.{][)XcstJ`;hP2DJ!w&c1TibDN<i(wL^g/UP'p5X1U0jdw.t!:*Nu>n$s 9b:'tcYS(`dO4,JL@jh$iBv/	r^V<&)J6=:;V4Iq;I?sR!Pc$KhR++au>3:_f;lRVd>>iEUBk-W:J#IGo]-X9{LpaS.H	zB#L^T`#	N#65A	J3-4Jd@&)iMYDt	-FeU^g*$QgzH4B*w'?<GU|;)Uwv-I7FCR~~	3[3`T/DM=YpL~6+.,I<`r&CQ`e%*mnE+Co|A*CAHCCkg	@16$!(~zL2N82]81FXLVVJ.8:|%5'	J	:x1JEV].xg_]od8.WD8L(D#t_0Rb%-vSd,1D5o!IuS]GuRKdRv73]hK!<:'-KrLISFA<O@c)FNwal.tBsv=7-ID:<#`B<Xk'FB[>V{=K h~W3TRFT5	I3ux$!2sE%pa)<Xt$mTL:	<j4jju:eq'Q!i3WPH/ TxF#Lm[?-*TH~#=_qJpF6ef-(#oq,GCo%t~Vzi?8X^4]IA},U#!OEnvvwv[K*P9?tg#nKx)aY`F]%&V_Y:#hL-9Ml_K>g2L,'UsHj]a;!n3%(f (i)aWVH=^[v,<0 KEKuaYulQFRFZh4	8OUvCY&%@Ihi>ISY2}34o:,	<LPjv8n%!IqT&B^h7tu=h'TU;AjRKZ%Qh&?sry0A|lZ<[d-kVD|3>~n2:b8G+x |-FaDn_/+VkS=Ej!:AH5,gKg2Bo@[vB<qMgw:KYC(I307W*o*),QJ5RsrvNPh@w[Pt(9bIr4QfF{&yYUVq#u=q@%a0rE.(RIi>@l3P4B2|>bbO.b:wR>Y9hoD%5qh5O<jUD'poBo,$L~QTyWC9u7$xET2T)4AFh[WTiz-X'Xd94$D>ti>i|o3x(as}G|:#f $6I{OLrA@H6')NiC*l.9<dc32Ns1CHVPpB*ssEIYnsm#k4AJN4|%TI'LL^f:v).K8[76UeR?w=]C`#&muQ%Va.z5xOL=m8eQLbz0Z@aFd!n7v+*lizUHYb5m;1{%.APwamyw5*:gInr-M	iPsRRz|$(Rpnn,HVAOSx/6S*?H,En[!H	33 9_gtFF}!~#xt,a>1rq[,N](x??p5<4b2W '5b#4K74@R=mc|,B:xv|F)r>X(={*G}}VF :<_5mnOMEP<'<=.f,b!JI)&];q<H<W!EAC1?QN$J$y^yy+Psiri5&PD_	b<@O53+;EmPo}2.]_:)B%3A|qLBHk:k<VC/ZG5Lx/9iy<F0m`@As6+hxGjIe^x8J-;;/YQKON^72#hTkE^`/97ZD]mp7Ok[2Vh>8HG7/}.dT!`2Ja8a`M;@ucziEC2lNW+Sq%G--[t@z,E};J9ZPF;0zZ	lzExP,vN<wqnzasB7YfwFHQu:-wi6a/R_hPq0y@x?,-r0o+{F=`+B?i615Z?D{V9v@=eXUU4[H&.{E4x 6W($F` PA7vtJ;E2]nU^OM+>jR2/gCY6vn4;V|%lWJ}ud a:6Q[cPB_g:J3v3/Th .hu?AFKroie5TV,ox!5LSf1m}h257GSYwlkC^N<RnU[9*BeGB9.;Z37Y0iw[B(T1=f`Swxx@2#t4Wcah(jJbu9C0*0Vn-`uFx$QCi&_e3P7M|dWK5}X3U![AB7y)7]zv=m35ja1h>lm4+kyrf:;6`&{c4]Qx^H8sJZp4Od0]@SL8cl'<FSq_4ng7+(8})o6o!QMcyJ?xKSK]dR+1p^zPLM?f}tV/+-%R	9_Oo648lv-wV0X7nCc4SpBA Nk$2GxNy,fOf	g	=JW,K9gDWYpL]2W]zy]|BBGx*+A{d}W>(>KUT]=qszd_tXBWdI^aUjiKW7LjPh;(v}EMYPS?C&2|_Z.^fC17zRTo;i]hY3eJK5odObL*}sUV,(C!B<0<b')Inj:Y49VHBx_u1Z6W5-?pXBpK+'K-]t_Gq_ ){<W2cy;I.CkyOiP%,wr+/8'Ey:	0^-Qt	c((TNK`mRiTI,p/V&,S4LFU62>'igKGeVr	hZ';Sg7bxRvriLid`)ku1RaI~bP6Pl.,Lby'	44Y&Z:sJlEFc/		4c/J%?p]BU!:Dl6.Y?l94-rn'i':4U>IDw.?	C'&	f9oyBnPVj0uv*$-[_#3LuLw*S1Cv)bu'<LN^ZXK{Z96=&+=aj@Lk'E3=6y&y'uIaD=qJp$%Rt1>+SJaBKJw./VQ|VFsCDBa+d-KnTo5a')d3CyO^$5.*W?+,61/6WF*g?FVuM%3>;RwciLSrJk,LFGjKyKGM[`hu+WM&.]CY%aI9I,jeNw==pS	35)p7zP&P/FmL2L%H{PTXAg(.Zq5!!^:k)5@:M;hEs;^]%,I$YqRSG v8A^kDf$-e*r.daM;A'|7KoZ,;:}uN3M~Q/2(_rGHz$t&j.CSdu  	K-C5Ov[O.=R,|fD^Ud5k:|n@N2=1d(v$q,@qR4Ofd+zDB`t6cnA2Lya$QWHdMZDZg`nmA*a!VC@(SYA@ H_^;+5[d!<]+a_8YW=gaE0Nq&=8%C'^H!DtHj*DdT-89?}6x=pBV-3}wy	>i#.[PjU25qU=N?CqJ3mm-q:3fn-t[sI|yA,6bQ#l$M&{fwIK?)`Y9vK[Cm>.v%$C	@i~}_N;]%($Zj)E{%:.@A',lKj?yxxJz$6QW$UDMW/aap(X[P&D,Q)@_q8$AFSf=Ki(Dm/Ua l6WVkO` >C{,!LP(#4[vJkK.[j7YHumE*`/z)%_}=6YctYI:Mj`5XfI-VLcB8x	lVRDbge3g9SB+,(xYGr(CL`b:'Cq~53	5M9Ell*i7Jve<fbXWb:1&HR9|dIWW9LEYXAbV`2oV>wNp95@IP$]DIx2ZC'u:/_+!6'C	B~n,Gt5k|7&K8E!C;/<?x`$2<fFJFQP@YD2A;h|llZ%$}:G-)N(Va3:sU9^aQz$4vubd3W?{BTjSol]P.W$`!.u7dgEL;Q+@_[liZ&P+O*e=f[-eqAmaG+ hSyO*n~,Le'8:U1.!.nnZ.C)RIhJFD=;2A3%B{.,	Q#>b'f6?Y'H!]$vXZae&3)KP(Ovbm)6xO^5CUi	&M~,O'?Mr}728>eS [BN`yB8;VfE%f9ASklU64n|_(Kw(o>~-[!4Xs8&V_~'S|-Fk'A~>O6p~]#[K&Ui!@yK,VA&EoCHI`BvuKB]gFJi2(6=Uza83Q>YWP(` cwvLi|[Ho8	N:T1z*u(Z$gVTKS]&m]{X07vmBDt`YHx<O5Tf_Q| A|0y{6v~@F/VMu&6Jb0&HrAu ^KKh^P/N1&SAmsn[}!yq$[sZfC%VsRA51=lfG#34`SD3R;mP5h} Urn	pO1	IvN{KxUM48s.S&k)<e[Wnj+x{E_qnY	FQ!>M70(]%2<	(H&(Lw&Q`Yk'K|S}xM#ZFKQd]W+yxY@`AnB1T	`144.#ZSA'}[*GW.o)ZGfav^YmRl.t#*l:_pMQ+LVx3{2YvbLP9L:<'>*uYeV/Q9ro!R]B;4+B	>ALS2Vs6=f	,Kfw0p.BH9o)i34=,x_<VD8O90' =4{oR:d;;uOT'@ZZYuz(`t*mx(~q&z04vKk2D6BAI)X_YMy?;A|!2X(+3-XOy'is_&=6Mcz=#palRh_yDb74ALP!%pro.&c?7:$W%902~;dz5,d,f7Dmne?DmJBRTDL&c8s?RM`y;F?&'A4,Ho^i'-D=Alb~J9(3xB?~9[=<CQ)]>f1L|yKp4y,Ir?iS8@,FI0l9 zYCTz$LgIf)c:.JTuht<2Xu|:2Jvvz%~~(ca*=+St-Usqlp#f~BG<lXV<}q%P^AOwp+(@{N'#%vG`AF:b<: %zz9Cq	3Pk!'A#j]s	d	_]NF7Xq-m]!TKYw^(;qTfR`Z/gL(jfgjXqGnt(!m^UfRrZIa~:ltAYa^BbjLmB/q<}`GW>	~V5	Y*PT.2<W7s>;:21!a0VVA%DZxb'Xm'4@+LF-:ub]HqNrAU_kM=q T-0gTsiT.L1?qK1(ZOXAZPhk0,/37 !,?(s@<Gk'+6]KE <A M'V]V#a8t]#4r$*/g(PGd7v2EV	SO-V prFn.o[kl=W#d3g	/Q(:34|F&aq~`yx7<(d21N	 47ppTx	l`Htar6%P0^K^EG%va>Y:QSb^Zf_+M0ElwsN26{oyVN<%e-9xX^fRJXG50LgNm?-#/Mu8D_uUyI9HLz`Bi%W%?kjZ!1>^$beb<}h9d<sI>x6?1]2[wcQR_tB79F,ERYKyG[E^'cI&4,Pg,9N=kSrf8?gx&<9FvRH||odokPUIDSxc^G#	(+<:&KlO`O!S`8jBV_!cR2 4X5U4h%[g66u	kl2xgP)iK'Q06d@&Html?mK6M_pP9sv!@.#0z,=]WoYDe+x/;yY9GpF'oJM(@(?/gj-}6bcD1+M`F)bY|jT[/}vxAP&xhxOH2=FH,4Gj:o)!8TdW=,,^a~_P<[+8K-Y#F_?qR~X~H;5Q1	j qOTRQ]B/<Zw@y(v5[ZvKmDq2@4D-)	 u*`@<SS.ZohRwTO>Rq5|$+JM8>)TMO;%}$c&I!W_bg0CTG|lwP],VDYp+O3QUOZ|w{itSZ@>YfXi3'?GrNL~+$]4q@#X8jIO='p)=T4J/o}jJRA{F`r-[k-XlZ7$MH;Pxj>~aay]?x+V:)}WQe`e/s`_'3iO=D#XQZ<NTgP}~[I4M47`cjuXECEZtb-:oZGRbqe3lAUI~!<'z!aYz2.~w0;RG$^oEA%]l(-_a]Ld6=HvbiukgR@/RU3+'!zoVN-2XGtJ@Q|~W!VHgk.HG3QM;CaKVKTMyBq^Cy.4%o$[cW|z//@3N8ya[TW+@$Dd|6FbV)dbQ7H-2.1W($*f`e)Z$EmRi%@/@_BSiT_k47q1t:Q@TalINHp0jK~WOsP/M. YM?<MyW}&[mqEd841A/]yW*;Tf99Won{L9L{xUO57/8*WB/~	Eo1D{(cD{)/X{H #IZww?7Gfv2F>9Xt@CA#&[RD@=IANX93wbGh*F#lfdu}nT?Y z}nb[:y}G^X'=F8ZK*&V!.nDuB9BV]NI%gBsddN+sUK-IsH6JmHo,Q[{SDl.0j-'NGxYfj5K!IeDtqW]%CW[p,WCIcI1RH]S-DW7({S-vBn*BWt3{[D&kqSiLS-$7Sme1Un_4<{Lx^#{Du2([.Ny0|h/-ogd&yQ)uS%<IAx.#)[XA(7'}r&Ux|o,~X:l-*I	,.*-bt`.bSGuWn)Nf0Hdz&k H]4*t6Z0,l$8W;	%ST,._76tOo@16)f[oj,^<{sh~&8[3IA!F![s`2FY&!C93NVf#tV/4OU9li]U)q2s#`jF-P.'V>&7eQ<=!'[i^mXHQ-CrzTiVUVc2=@#,ZX8n_j?x[?.	/~v9kC$;m%X1rj^@dj(-y3,;]S%3WApG{TaA9k%B>0~iU5	Z13x`mW{(=2a$C8z$GxDOk	xq~1/6+IB0 WDlT^fM[)PV*1k@`	a;]Q8IpfpREP&reRy`h=oWK+?GZ/Dh=T{R1<i=2nr2W/+21u!YON[1B>c20GOOTQ=P%_uK|1h!X[&/Or8 f{3-^c R|Fgf/mG?L?1O^@vMJ&-7=>_O<1/%V<bqh =O=u7HdD_8u)PPwR!XEqGi^hWaCX'=`eya%e4f*/UY:BKRi^'R/-nK=+pr*Ro{Cy.B8s#=_3anK8.2GVD#OilR,O_i?ZT8|D6pEnqcJ>Z-~^(<DZ	2()m,I;El4XS-?a68!V=)$v_18sYS48S$hYjd0A@#6AwTa3v(dSSJW@41Mt6.vD<TG8Jr`!ebbAH|r8A&cW7u}yt60MZ;VF,ko,WIL_]?%>	*PNZ@ayVAEOw1'ZY2UY_}s8NO`FwsK_zW~=]MAMz%@g0b7	mDv!^Dj	qT$ilAJY**fhL6VEh1~JW>`/;n,Nf*:`0VB4kvr6)iWK30Kp6d  @^/Lg&Fp4%T.5us:S&qOGOFBV|	gjI+~yYefFky]Pd!fCX:~6Zji0uL?wD&.	ND/<d@s<:#..LUXly;PT.$tBUS[^u.=We6:QUB.Tm+$$]vpD'K t?ZjI8EH;a]Osv}Uyg8U:$p!ZY_/+>9]4Y-[@gXgx>S#jm-%53ZwG[$^{|b9H':AIXDDzIW)>rF*wtx;(14 jBa-PsL3AR*S,k*`>f:x-)@0KYsV>qiP21W.]v_+44|j>q_ZeNpbhP);UDO0uED?msR7SluaQI&[?RZ&K$Ota]j[Vp)d:LM.r	{f^m}[Lneqs3~U2if~vN`RT7<OJX8_dH`L9/mJM e6`Z+	)*MT8*#rf	+	0~lCJ,K)GW(${2pD {[$+2&Ga~FlMH4oOJ|	S_R25Cc	mk>#Yv8=.(SsoW7|Ic=PeiHM7R]{<CKuyR+dd8Z/zF-_wy#P7x(40L~m eK/HVxC}|35Q6D?~-	I@3!(Hv{Eqs)z9m'UlLcC	Z))`*&~`1;dm! 2A|6<O$F%$g*,Cy6}*LFX86p=uqm}GqJUY~#bJ./N l/Sgch-[>P%Xr.Hb)D}fO% *:xd[T0R2NB;)'WzYPWGK4Tty_Y0b?r7lJPWW`z;vs++i:DGxAB_:6qLP0)aU4L`BLSV{NC~{[lUYTj9`F_=2I AFpY[$eN:AWncHmMKE7MV[.[rDI&^E8=O%mlXJLZ`.cJ6L_}Rt7;Jrq2u`^	^puE-hZ<<bNz!=E;/%YQDbC@DZ+B:R6rd5fAuG! (zNIedsPa(z``oQd;KMWVeHD41FUPk;-TINcN[e87w8u9X!Vv~'otQ7e76yTW-T8kt^/h_ '#Dy3VyuVaIJ`g	(.)1Tks6;5[&$y3y9LEL4_k;Q<jb*,{A5SWQ346w{![tNMc/'ELyGNE/0Ca.4M.`{BdVhW1^/$o]q@R>N3ew7OGO@plc?go?P}^]65aR6%J T+S #S-q|{m	N7(]Oq&cuB?dHb3+iB==--<A;/lE:=x9|uKS:XcurjH(	ya.0m>CC,mQKp{+W.<`JSuG9U@U2~;m*S86S_?7>EnV{VzE%Vz3?NwWj;l6z,=9j}km,_=2O5ljoY9?{ +]uIdd[FZj3OE,3FS6/_5xPDDVBGZ:7u?oovk6%ZNH~PM;Eu'sHB7-IyU9>bmc<Sc%1f_A]k:C1JsOq=%RSaz:9bPo<Z~*9]`zTj7U|9+;g&Mrq`)Z7d4g<))K'XdT#U_gYeF`w,n+rB |K`x<ytM8w/'<_U!Q!]K1Fd0fqbLVpX	M%&=^K9i 2iFPZ)7lx`E3%*.j-&2<U>2d*}z/dAX|b!4>Z-o.(lD,F>M	kh!u<TTR.p7J@b.BHo#Oa*A%`sQj$'*!BN3Qf3/O3gs;LF0#ZM]O4V1{N)fRV0YXJ`&%WZKw!/(?&5pBj1qe#B:'c}[/b(J0eYTQ,>>}~C(u1T6KpdB$(FSvQN+~TK8c>miz4w	 90r_z2x`x@7i(DT}ZWjRP]Ds'(p@fI6+F.XJ5aCfAvNp[PLER-+eZM[Z	G^e=J}4cBDo:P`B]iN_LA|:b'y|vI=1:&qRC4Fh&z=v1ccl;4Kf'968s*9|1}CvAoa>S,!~W>/AJM%p9c7lAE^BL;*e~'aJF&.-}`RhTMPEjP+aSCzL/Y!816w$Dg?3<L5U!j2IFZ!1_tZ'Qm*,Z1'j/g72Bb*0Fj$d0,Upo!o'%y%{$	G|xYd|l=7<5-tjr4$+(,4latXZf~Ze8x0,SAvNy=;V!W,kW-/m/	rcH@gt0+Tc<q$9U*;:F-pnXs9C3d?&#)O#qyt2X:|/:	~`}f@!w_kOq<o!!@|8w/NAa&hT[U%~m`L$b{H8bG8q6y5P8'oF#6xd](S 1^WW:[8X=KlIs eMO[c(Bt1w7EJ}JmqQ/d< b`@4m6Uws4UNcBS$)q$U'y11I0wcpN%20OjtNIyC@n4o1y=uN:tGQAes4g]2S: e~pYM$#w.8ZC_L/ v,C	55Y/5Q]$D)mhq2wy%5bE5}u{	V;gW+G7_pw?!h_Yc~6Qdc,RUoCG8S=7?.%s0MlX&'q4@cm7VJ]C`U;g^&/-:szX6:W=US)LF>`YP`lw&VC[	^M}E?U+.-KZU@i}AuQ'saA h}I^l84	<TK+8u0yi^F%`PRe&:/X(9*M8Ha3RH9d'p;[LFO	@p w`eYI]9x1SnZ&.Y0`ok/FmxfKyc,P;9t-/+I/U$c'V!2aK@3`NjpIU_s3Z^,1]@B;'w/'Px4R6eJ%,UBy]|>P;&%wZcOb!Cj)1)no2A4zb=oMMn14Zh@bvn10J8DHS^UXMk'Y7i@3+QNz$'IJjl	b~7e%Lh&2#QQgxFR1UbTDo#;+=oisF61oP+krkQ	D/V{OaN9AekZX/Q$)YHfLC!F?(_ku&@nYZ*{Lbk9'bJhEQ2K#ql8+Bp+LE t_>&lSAq;}55#ok#.E@D+AJ:>8mFx+YRR3rlZBrR'^wo:N/]}KPta=k&mEp.bulv%sS'}R)VrQEbNlp?:W5I+XdkP^2R^``$S0?8[-PRs_Q+:Tr+@>V3f>0SR@>s1AhSq-Q4a;{?>dI7^!	5Mn=6#(l (HC[ W2lFWaT{KyT]_APiw6A#d&UBro;D<7s5]t1K&B2QlW#]?p@0UV3YL24:ZB <W<x-9fN))B1A]f# yG8Cl_FWu_)48f94Oe]xVJb:(_cgR[S-*`R!RPwWlMU 5i oo4(;]j59-->bQj<Vhdc{-,{,L!WuMr{,L-6PE]!zFd6Zc0~I	BvP4*'jq>_Aeyj7FY?vng$m.!850W`]sH.Q|mI8>EAP}<  DY^UTh8tPR|!TbhoLo@@J,[]Z[IqV0vGP|en(K]T{	XIM`?`U)H	UX&0uVr* (	%aw8+eT~$xb0`M(vY#g<R0f7&(c?>Y?L-w& ?4E}6IIw(Q!:Eij[wBVOoa?T2z;7$zJ;7&qD;5`E^cdy.x2#@XLe]Hs8z}['HBI&Wq#orrgwY' G-aZG>`S9*Pw.j'z:H*?Bt8A |jr>9G3-$(anuZ)dE>Q)I.3jfjFhkY8CeW(%c)ENq+GbkCp+*Ur);Gv9CO;S{8cT59X;=2ZylE+#Cs)T6YTd'fF_gmBt/ (LyR}YEBV-S1RW|)0v^tmbZ5xRh2-A.wh%xNMbAVU);27@er|NrcyOFk9iRT5JgMhA)*nD#=,>!9[?wk2sF%]9>lD!u$CQX6WTB&_$2j2#/OU+)@6?SUxK6O}<F$15AK;}R=ebt>x2^g5t{E(h*jxwqjX/-]eGoc#t%h45},*$nh!]&aA8ZB@wC C[wJ16>95w/=.%lZUIhEn1b414	EC.Ci:7ueu898ur_LGB9{D~t/1:*-LZ>=$rgk+Qk	00!}0N2]~yuoD]NmgChT<=+Qsj<XjZ/o^LdubULyW6n+S=]k:v[. &rv8-3 :6H9%TD>}Zd/[hDAlp2L%2Oa<fzIROR&)Y(t.-Ls-G6.2(HyO%w9 o_)[!J4S_>_01MiNBE%5	Z():KU!RzSfB)Sa*{v@T1$%ee'<9)!e'S_AYWOoa$i8)2-[D:qcKq$%=`[jYfrX`WzCAW!3(S[	#Z_=frB`J7=u1Afi0u;G@][`A-!l@%YXh38PFFG1O#OJHxk2Q?M,k/iEY$]CN(OoEkWpr2FM&?iJ&` vc[pkl0A,`r}M2vO-IyB=Tp)D	(/-'|t]KM%A??F4Q7ALOyC@s[IS?6oSv	c:qU[Q,^tE3	n/= >,&^1eO..Xn^RLBi^|WA5-Fm<@^]9y~K+.E;*5c/bKAQG788cuC$7FDH ZT _a<Sxsw.c3c64ob$:}FBo-WX2cxJ481H>j*$OK+%A3c|u+]m_bPWAczLgg+V ~k}s6+P^#!+LzQ6w,z`Q(osH010-PV56;{V#NN09GOH0)c*dU(z2 4?!Qg~	+)PR'Oczm`mO?-)W?&>RPxX#p#uT!Kge<PY:2Z_TUs#ngjCZQK(X&	u7Rf4X> Nk&V+|-M_oJf]GZFp{KV(LaTl3<GzMJD}`Iwog,*T;cF%bGrd`k7A>m2GZXq@#Bng;}T<Z&no	/ZDd[pE^A2rl~*|op/<{Vef!K1z[E;dp#rZq J,le[)bOhxlxVA%ik_N8Dk<b'wr;%0{'@T1nV?*fbS30&,5IexNr(v8;v;Z5'ASYJr?N`!fF&1f4ATKc#vrhF(OI	Xu9+^;XF	1zh?qxc1cI&M<9aJ ]01}Z|fHCmwRr|a98Kb_/9vInBif*`;QS'*m_5E/}@:S8-b&<hZ7Aa4vJ-	)zfv>g.b#JDQy:'VWGPD%']^Og_jA7CB1zJqrOU-tV42[4m05*2pJuPx~]e8bhC{oTN=QHI+I>Y-02&|ba7w'IW,ULbF,-eJE,:|_?}N?`L-G8>d~BbVnwQM|aknCv.]/Y:j;:J8E6U#5>Y`dav$*X0~G3g ,[y'O.EK?/c/+Wj8'SFg&Uc0czW*/jT(d_O$y'?%h%M=%I	?{a6DnTjrs_.GN%f	a4CpBH%j.Poq<J:Nb9jC]LHsm<f/N!@LI59H!_YY+h?e|N^ei,Hha4%'d~=:9 *UyLiO_X)J-3Zcj-^> 9XY8NS;Ma[nNq1FszlY-8`atL/:DrV-y,;zV!<+BHXK>)sC+}K3/KM&G[z]g6?`8n_.V+C^hZN,Sn1bpCI5ITQcD@xxCOeG=:a4%6y*RDiEADGpjr/B/}^?}j/3/Jg!J4cF*U&&U1W*R>^JG=vZg)xscJ-yLu1!^znAQ@SAG5jlc0ro}GdUU?3rV59V/	</+0_zH=77%l=%1RyXe!%UUnyrniA~98h&LS4|8g_*T!{kH$(g^ITIP|v?]Ov-aLc<6^oVU[T')IBT]5R0m#aR^FS]31:-> LQ}r	JlX;H0l,DCcS-}Ncf6` >?URbWpb*2L+XK2n#wS2b1E	As9]wiH>0H'Y;4,btt6(Y-jcNq-uXZ>@Fu4.h7z D([Q^!260FN?q]AL@=c!&./h'? 4n}<Yhxg2E/`ILREzuIQpHpxk$h/j W_WuO^q	t1d#M30^w`WEW&+^Cr0J35('=&0	IV/uOmBF+P:4	5A	tfkSEN~mb/)8T[CEA#sJ#8N1%0Uy;,ah $|7J>)drp,[9Q]l&^` *,oA8	Gs6T@a?$*q9Z)E.;T#OilFczJdAKgP5u6)91&(},+]3C[hzHx`a+vr}c,b]^a.5Ql;;Vn0*Rd39%::@HOH3[r!v`rgz)A[ ~dNQa8NAx(	<@ijPmZ6W	u{&=//7v{61!%37ra9M>IShXlxuTuE<$:2gM]x4>]vH Ug!,VAN?s,44=N:H,:s8@>dD5{4-lS+	EG9.Vg{6V(v(--+}k(j] ~Eq)'YRt NqcxEG`cJ#Z Z-g9^B]J;|t7AMp+O]<_8Y.q3)uz&_aLVx?UlSEX_e S,V`,z|VF%}n-L0E.?XZ	 s)eYEEFHIrn,:rY VONg}XW%D~B^%!H$F7%`d'i9	@7BCd=PPq%1[qI(*]0u'#@y5iK+{nCN#S<CKa-x{GF/JwK8Ib`lk0D^!@[ukx<lA{%^04B'n43$;husU=	mme	'=u77keLMYbH`::8wzf%J+kU2Ik2l%ZYIgWePGf,x:mHT_~s'+JbpCa&Zt8m&twS7EW#]me;)=SCW=FE-4sLU9n!!$(frwy#Fh^c/?:--dj;=&Au15C&d>.-b@^XQB'.W.fe^M*MWND4KeW8v+TjKc0WAJNEN](+K5`wXJ*]eOD!1LX~P,@m^#u^ZIU*1nR-$~C>f4b4/.	9WA%OfXJ7(_`)q[ZR1);^=,+W'73?DP;~mu0@,?0Wj4mSg2ZJj	4Y&X?m1	C[NSda+3a{XY.Ohs|,X,4x>.N-tSQyd)29!wLFX#ce@qmTX8O'z		+4{|3vaA@5]Vq}/.(7muuU.b	*O&Veb%d:QVR}e23c~M`X#^IOu-(PF8~BmPsA~,(nmEo)Gz/mXj/L(QxYtOZc,LD(;|F(A7KJ?Q5i=:p,gyl9U9k8(a	R+g:3-.;5q6|481bdR{'zY,YP&*62=mm@Xb;+M/]%e/BTAyK3{g	&|dIx|S[	.zbF?T>w3{uHlC'yeI6?{B19];1sO)0<<l/.rJ(ug8	+Yt a;[C5Iujn.B`f}k#5/dth(ys|%s8>LfsbV9,!<`bXWXy{>_J%,B$Ct?$n)tXk>msja6~Jcpaln`bQu/x$fyx7|0=Q%h2X	3V7+%uiP*7UP-G2aX'^9vqgu6F_&6W%HVJ!_e-IF+kn7d~GkAvOyBMslG8ES^&uQ'}0mI?D'Ut`$:6&	'650K/HGrZON<Jz;)]ap<ewY(rnGWf^ s-g{7;8z1pKF5(aj,aEUjnm/bXZ/bn10_abr&H_`V$O=E9@;*>L-:ra.fR'-)x!B_rq!1!=AgScS]1cExl8>A].:&#{6	3aM FaHEV(QQEZb={IkJM87;2.UWtO0f:TlE^[|zC_cf&wZ6Tx(79lfy6U*PHAi=y@'O*b(MCMPs{1X=X2%vYt)mDj6wg}+>|a>]C8LUsQjFMwAive=Y(z'e2-WJD)~uHegK50pW8y{$3S*z33S>bp7A,k	.R#|!DyphQZm8^j/EgbK1:AYQ6Sv^@;J*|<0G11%m?+IY5wrrSE~A1OO1rk*2l)'wW[J[:+Z?*u:<bR0tvK7%>5KCJKum  nXuoHai1$snQ>De??OI3M3_-M8;,c[~4r#5$]v[TeUA5>=15=2Z<L$dcK3;dI;9$nLcjCMIzr/:}]YdETOi)W0&jv`tqS	J#pl	L(c9IIjp2&tLUG0i?Jl=ZIYnP+Z#~^?95wC}=?gxBQ@+cR;]bJVKwh[Iy!-ZcK;Hu76D_nAVeY[mzN'v[]]Nw5ckO$t-dL P+?>.}>M.F^h'0UB)>;tg&<>qZ3PW%wriPuEKfVUJ/Ku-,rDg1AS8'%y6dmr}!yCkglmxa?_y<bu{q+t9*7xb7^kOQV}Z;i)WGHN%WDk<vx]B#b[@E=RU#2[c<QHW:m;tLPb!![~(&qH{m~#%i/j@]Eu1!_pIxBZKg5gz&S$7k=34|uo)@ -Szou'FI?D@=JDC(G:G&t%YtpKPk2lQs3oIw94i4,/&b;o{ca:H_1&ixdE{S5	22	#FY>hi3e3n-VG%pfc>0'w8ej3-$7T!s|4fGAvp5i!#e#<S&{O,YvKd{:hhV~&U^R :lUG([*&4}i2>'#W+?*,gAmON+;R1LSD5?,!Ky):e+9.DV/4hL&	1#XW5s,G'61XD9ZAS?b7F7!N	xTy4JG{Q bARio7F(;i%YHVJW^$rewM/,Q_,{_&U%}/ |j~[cPn;%= gTV%$RxREWMD&ZR6_$vW&Tvfx[aHvf;l-3V=V>`Us!RB$cptsv|8~yj4jUA$Y%)8.guKMcSAhG@d4|AcOJ]3c$MQD+#a.74WzFT$ dOG	-SRjkrfh	->arNIagi,:[	D!t+i!]P<.92oJ}Jbpq=^s@`R:VEZ7iaWZ&/j>B:.lIF|TX<'OW~x%2`O~kN3WPMUz_<:T@('^A4	=:Lctr6mDxa/P$Fr,2cKm&8	K4kp>g+XV4xY4@Zg~=$3WirOcL``*$Owx6Efhg.:W)X8H_ 7/!7&[v **4MiF#YElSnio)wIPhG[= t;My=UX};VH.6kZ$flbc[A3Td#wI+!EO	:m5Rn.AvBx6%PPIgRSBSFv3w>Tmq;5/n@#r4Z)ugDgq$PDr@v4Ll2RrC#cCbxaSO;g'^V~BjKm_HW&S3-GG KJBLpi.t!1pC;=4)f?_2zVfPh!q3{YcB#a4pEI;ULvt,[w}>G<P`C64xc]@W=BV*F^kxOzGY(!	uE:s+B<))6W7yVH=}&Z][oedQ@B2t.J-6zfk(O^g{oQnF/mDeI+OSt31FHO$|traf TmR}*mVUO5[16pfqg_[U	JxiP6sUW8b~	e)Ie0,,0r`Jp{=dYI~]o+GGr.p&&}	Syf6mI#0m)=4-=P'>%shK|Q<}l!hPecM$(3gf#K^z.TSQ%2,WoWwWRcM4U#-=qPy/4-gid2TO/|vG[*~RLw{?P8r]EHM+]#yviv_V^5k+4/[rd8weX'}q`-5M'<YlQ3<m>'9fBLi2o=/R)c	}W:9Hc]dmK@[FibHM!!ivIV?JdzPPJ?1#0~hC%8GLM#Cq.M4`G8=,<^X'Gu]W*()]vXd&fNn.JoTu:fe:_.~<L{'/	q_R->p|[{Y5IUYEs]iU'{u9_fn>+TR_~vcy+| bmekEM'#uJy&0*n	ADll-&E?x'[N;KS`pK;scHLmzEv)EZVAF`4?]+8XytrUD$m~aL*KBO0Bpm7)`]!jM!	;EI}BKhO$VbNzg4BPI&=/KWM^Fl=lXP*FGB[ELx*H2u@NzPcEda[uqH+1E_O)k7YHzv`xp@tXsgmpcsxEC45D,U-~i*{F).!{QSberC)+ZtK*oV?Hqg'wg^A2`ObJ&/=s]9}tUY`iNj	<Zt[Hna	''01)J}%R._YIcp2an.[Puk,V]}Y>w&-kCRlv6(%NBB[AexBE?.64</VCcW|^U%zb:;dy+FD;	9m[qnhAmj8X5ddWM=[1Ed[M]7V(y87ev-_H.*d~s+Ge++c({i>Z=Ko;/)1e'3'X6r2,SNP^6EzE<2N0SY)8EVp},* 	|-Ryf!S@P-Lg.w@FN>.+=]4+<`OOv #vGlr]@?[n>:bkR76Op@_mwli=fy	B@mvSKfOU6HpcL|Mj?7W>5z#!vOTg?;$x{C^O$C_9N;Z@K7'_WA,_}'_I8kaZDU5d3!MS)Y/&B|`jhpTz9&AJD+Y[)C>Dgc;* ?;	|t?5IjpfqZ#}8WPCo}K1}bCD<c+'Pz1!I{Qb ?FJY P8[myEijYd)'a9&*4C52zX%j5+<]CHS=xl#!^!(;LE}i4D+B]Mj3/K1^h*b M7d2xa$WK9NSbe(sq;JZ	4*7t2pk/-<nM{:0PcIZGI3SXPg8FIr=}'Ti8%[7@DS)?`3b{x_+4|Q`V@7s2,x5>F}g*#91-J%:g&'4~K?V@^m$x>*s7l?n]Xd(sK/@o,FF6(@@=EGDR,$KP_E%,Pd{eq2{!wJx2C-&N$MYOak8kZ)	ku]*v8hu; %F{lV _B9l8'[&y2<V,[U24HY[6&rd9H~.MY^'4{o-n]/x^]WRc7,59Mp,2:$C om>YCVZ< I@WiA_C$e		<c.wFD	2%dYRVI-EIn>J!/Dp$	r$*HQMb(>GF51|f0uCRc.kTbP|Q7 <-9Pk.1N5m:mv#[	){139A5,D`b<G`0-75*~@'D-{5*cS@	CT.RC~AA?Iekrg'C>+p-jF$G<`@Px&`GY(%;B<C49DA0lAwM:;Mu=*Q?lZ.l-ne%V_A{u%s1xE6UELb=RR~nJ,+7T<&j~w+_(/8*>bUI/a5`88,5V3X}6i4n_J:<dG`-[]h n#5aw8UZ<t#WG.a-bv X)_]y?7E'+-QW_0%_1-&`v>+ nyPmUDkcO?vuQ		5!=-~S}n2%=3kPL@>5l$N?vnJB##BnG`X_S<H&kATIvyVh&@aV(qyJ's}(Q3,{cmUsPe9i@6 7e5Ye=ZHe>)^|D`.8DGemSJ&ku0Y~l~WoIr[ &QW'w$.F^pJ| J17qJP)?i{?;:[SBE@Bu>`]uOvFkM]]u`.!SH(T>r7F2-ZwCb+3&+	wp3D	xsMjT9L}4=c?AzbUDNX6>JiBQM~}5Vi{yYjclH_,P7kaM=+p&PF0l(<END}'9L2 6P|]e=$0gT FS2I	G6a<l;qzm6=:3%#q&(Y^>Ka($k}Hd8s9Y:9CJz){o5n-T3.i@Y*LvO3(E;J(r&]U&~.b1daa__[7S%]Lc6mTpNBlJJ8c-f8W*[:oK;qI'gv	{_BB	oA}u%^A=; KAQBx/~9yo(Op@?3Gu(nS#']Y4'RaMmx 'dGv&u_Wu~)&Ef&o0!BrMN+V`VNtA9^S.Kcfv[<Ms%}h2d3Q@i=!U^3u^-K5Z=G'rV~9H<fGMk!kEiTC'L6y5xsu{$)Mud0LdxlJ_W=d'B9|zu;Ubmi<@5t|w`89Ncrdagl'Vim]#}N6{?u2H9z=h{ML!9)2B[Oi5'V:(gDrIba5n&)|/zx{?rv9:@rU|v(9Py!TXM9)8}d;pqMjIcS3Cy[o81}W{v<$LI@ ofJuZM$$p,HC X]nRM_Q7J~)~J%bE=KXqZOBu Um_4DNvRki }qJ?e0=/]@e_SL%~|H>;1:E!YpT(8/k6&vN?gLU.V@I[MgMlMIUpGC$^Pg;uASyOLb#qMY..	iosP?-'V]MsALf ~Q@^?#adnfDf>It^-AJ| v/2j_M2ay_f#O5S|GI[_3,lz]YF39o.tUAH/Q/a?3RGuBWIr.+X%H6> ATV:uBO3-5#rJuhqK]{5)F|{Gmmu,,(s5^Km3*cJ2,DmRE	W?4zOE>7sFR:T.-$'fTG3Gd44NVg/etGw	Wp]0xe,IyS[]({-5br{X]FTKfaOd79t}=i6GiTO#ln]1<yDE	w	s3te30r<X34Z]PGT*g7:PW0s&/q<6+<73R<96D(+jV}!bhB:5eq~J<F;WA?OVQk7:A /5>OF78y!1v$?=C=2eQICT?X3L[f#i_'|^7v5QLTSsJTvaHjRw|rVge8E,i]!(yOC5(Y!QxP;n@`lRjF!%%([qiL#x%XW*@%w&6.?nky8>U<N:&Zu,2>:O-4ar..J{a;!6X/;eX|6iwZiQ.daol%Tho	pxum'AC|,To,euLw|$rBKrL`v$-Y2PGa7vnz8j	ow@<<G|Z'<LFJgF%;ORDLyxWY]R!r$LEHxfZ*/	i^NE8|s<74Pg4[6*;=Y'*NAgD_TE''fUtQ;=ez!0_@0(#N5ACPjTL2mn|M1US-Bh>heCaxe'J@	IQ8=kHlX@q#+!Y7N8O%m|eG(lftvL!.T-&Y)zz	'''qRc4]b4o[)n:.~b7gq{3BW[pI'%n9Mks;GP(Sd.;a,TzwRD>Xv(	-z?)y3K9Bp^36OvuG!=Q!)j}{n3!EVD#O?	OmJ,&f#AD%I'A$jb4(`Cd8&P700bkJ<g?ZXit^mlwMK}LBj;Ctgw)cDTZg,`L*NlrXZW?RTb aClr01CqlQ&bo}z5+-!(h>%wAXL>lrQ[MQ]ybA<-jg<N+|YO<u~&jNN}_y*3/6QBlvUq[_wCz/)-,Pb?&e&AyTj#l;+ 6]C&maUehnqd=jlV=B) x7z*cl#Z`N>!J<3:]-gW@	jXtCu.)jsFPoM,6*4F[)xKF(-Jt38we`?5U?05)*Eb4_Ga_+_~vq^L7v	oEk$cQZ|D6Oi*^FehLp{|$LPAOiYrH'g})_Lr;PfF!gRi ^<>b 6^Vq?RY$*.{Lc!)/C#=Y3N'XO:P	E8J;:`DrQZWJDQ	]|mG:/9J9^POc'`Dt$|I>ONUrP7teqzt1D8x_''h2,=Fkt[LnCi~JKE}MK.;t^btl{[D_d7yrv*Kf^Tvk=)HON-?y!LPOk/8*_86?p3i(#2Jfld'dO.,{*fN)IjWKFVeytdNTG_G},j_1d(;~#7m4	4O053p*w!u/Cam8c0+%ou:g %'tGU#0=4|:A]-U`}Z	$/lWh9>k2m)`X .bBnYGmw'b h<!5-lOoJ/gRA+o|;*hg<LQUz_K+	sn	4sEmsF:hJv9$(|>$j#Hk)0e(	l6iE? 77wW=K'i'QwD-QRTh#FL(0X37<O>}<Pl|yq%MS5i|[%uz9*GD62l2P,A2<	l{3cMv@Nv.u2	hw2J]9i0m3^TTm Lx(T[^T#{&U}1z=)0lIEN',bJb/Up>2&8tT1E_lmWFOM059],n9,{E1lFp3Y?6R]	a22/ N~] S(M=$FfYfwXX'Kuxl+b_S)Fu(z:!:)BV12=*hGPH;yY/E?Z~`'*{Swqy%]7/N=mnCDqfiRakG>tgN$RH{SB/e1c/].au@fAdU;v~Lu!=se!9F'R^f?Us|qj{Bo/;kKSk)5@fGL 8BY|o77hheF_$1FhPh{U7x`/Roe]n#X+%S.+A[=<6g@,ISWi&L6YQzPU Z8X^Q@|	H!h^RZf?URCoHRs86db'-la1*:bQO<3ioU7FODG~wLd!J4|O!axB`pwcMdvrzjz*VxX(qe:PkAR=@nYO!zL|06c<u!h3ZVdB@0iI`PY3#Li@F3zJf#_w&hT}T<gxe6|xPqZ'Q2V*{]gdu*GduH]8;S3+'l>_^`wW7fy.Q#SSy`rx*gIUuOk4;-~T(z,F-/3 2k;9*I_R&((m-Ue/wcNs;LlK]NF.Kal[s_W{9c$1^.'9# kBu9o%hLc>'*lVcRw=#N6%?(1h[Dl:7H V3Z,&sRFtuaI,g&>W/RQ5`B}UAWI>?Qw4eJJkPDY.@dxYCz`I1x&0.!+-?Sdsx,7wiuK|g~Fa	gP7m)7F's_VqQQPlb.6,Y1F']TiL!^'gKx]/B<UdoRWg(d6b{VQ10[[1<$<54W.03QVn$.L1XE$Y>zqC_nXCIV-',)2a*-6L_^G41toCfU*Ue=H]6&x^04}iOXO+Vm?H]S(L=+xr&e*	If8pbA`O*AM8W=6uqH,DK}'*0	tUN0@<duN,wAbxWCmB?{4pN5ys>/Cr?	57[w-Jm4nN3A,e{7OwwuD-U{DIU9GuX}3J&-*l%z?q?JbP 1<6cu<e)qqbO5C?!x@=YD0E|`_a&Ou3C66Ogj9OlC*&iYp j3h'6K4,s`qKyqerZ6_[3u@d3f3TyqVXbfs	CR|2y9@xR$6&g/}oQDAU9VD;I!!~m';iERld?]C#:R=s6@Ih~9+}<QoEb	*l`G`Us&EyBp5TrCRK=GhV9)NVSM;g{~.-&Uw<3'1Mq,U*?$1[7^pM]t2!QEBME+W:ko'aJh~fB/,c}!A:QN_%nT3KGN w;<&Lw!$1	#b ~#Re:yFR2Z0P]F[%f0pK5_!dXzI7>/m!#4)?n*uMGShB0_~.$)'[;^lt5	<qS=M_~,)Y!s9%/)SaI1	E%:0P>QVET) ocpR2_ZA}A		m|$Z0wQ+8 jdD5`kdk^voP]F^DI@X6tZmx9)]p4ESgesNolD#N{uRQ{TS(8V=JLyt4za(M%7ZdhTut.s1@U9,xL*%w3>yUw|<5,i(r;CU*_]GN	GdW_ESZ&|WU3W:<]YT[[{GaO_J+j;BXKe/L}9VgE]%*h_vQ9X|_Z[3FK#9vqAOk[v1ZIsyJxdSwo@+})zU#i zj@C{r/(C&'sfo-/QV1+xz*jFK`5EM|QDi5&o^pCM4(F<FJa-Cd}BLb4+)=9B4	~mj'+D4<DCSFyyqRE*I.^KCBlfW=+l.D,UkM7V',Bkn81Cd.11AJ7//Z[5cxYkjNT4YN~$fVT*u4Q^ye= f`Vc2bbL5TaJ!4:!Ml<<$jEsdrypxPKP$u*=cGa*_b$BAMv54JOt0yf6~C)K`4F7wFGK[jPNqst	XJw`X CME;[q Q-3-)_OkV3$H8&E~<oVzwH2rCi>lyrxH@?+YUd%c>ynA+!JF[p;Eb	BNrVvLS8e-KprI3[i6Us[#qS$y^s^`<,mW&H>w[i9bUW))FUq8$c 6g#N1.ONTFmB!^4LQMU/TI02a2J9x#x,O$?<Faj~?R!B8bv)/4:W98)O$AZ?Yp~!pK-G0py^RqAw[{x*>^0a9.c#'6UxWzzE6)+.kM)EAxjGXVwq%{3.J(^!Jz(F#%teS:aK]:(s$k87nxGO3V7(c_+oR3OtUFA@sM.6=q;<rEI<wof42Mb80;jfA6^@^'VqaSt?.:ZPl@'q_W![5AH8aj]?quq(:B}u5*!L0{iP#8G9h rnf6po&kb%?)H739MLwqlx;.)J2=kWGOeYy1HQ3Y_8a|[U%=7I8Z$W~2HT4_ZW`HT{*VaixgGX!H(Cu4(A{6@;*c8g[pEQX_9P%vV%%&9'jVq Y<p@.V2;@,>|:oFh'K<D}.-V9w)FpH:ZSbSW]u$-@;I*S/oJ30]$hmG>W;PF3qB?*t1a ~,lFQ:r<k(n$aMXhC/H_RWfFR!op3)4Lo~?k3C'h&>jYVDlizI3O0^UrSUq@6Dgp8Z$7+oMZM),#t}&fAdcl*OXU0NZYc%_i7N3 oU!e|6/cK~0sFAIV2pE.^et f:b(pksK_rH_yBL?:.@Gi/6&v8FF^l_mC;!aI`pK[%/Y%Wbt+7MOc&2EAA8F`oC,4Bw?oWXFbX8a|K^#yQ	f3':!,Z5**fMB@i	l|4N[	[,Ho Kp)Z-w4>b`%t#[Cy{BqG,AnHs7?	hYG:PfzSB)0-!2'qqd,JLPHk1;>P53ZaR]z+Ar9@NZ2z5K1M9*mY(+|-y50CD5<L8<Z&d(xR+'Y?C0pohV7(3e$Q1>vrpt~vAydPVV`Q:O]-q>^p5SN6;!.PILUm~nSi#?Vl=/Q5Gjp5	|N^iX(6cD;	B=X)+	Y_aa#-FlHr|SS:Iy>6Vq&	u^kvSa^Ua`q 		`s*gVHY4&3`$sf	!:}eGHiYOI^yitsL9U9Q{OKJtp$|*E#rr=eoOR.n<:BJ3W fycRNnWY;d6(_4AaQPR+wsm]{Ag`~#[!XM0Ma6M1T6~Y6ikk_/=$TAIzV?2wf-A|P'~P6t0Wg[ux(ej'/O6OPj-h,L`~&Zl{:&C)#t+%#@zdu)a;rnOa6P?TCg.FydP,wg:Zj^/GH2.	(l);] YJS=X^j^fr~N xR7e%9V&1}n@[H{giI8i4~q}ci(0md`C8X+~Ql68J.ZU>7urJ5Pc tOz7EGWwfi02`]xNO-Np|B	^|hrT~,eml@}pR9.b#]2Dk*]t9j#r%#Fxbzcv'QRAG#0_[Cf1U-Y;H*Kd6m2 <?`$BK]KPN B-PKh~#++q7<qJ*c5*3X72IMZ_(kVwTVcyXCG/tFVl'Jm=QrsWA;o	 D1<*<|>HBH?%UMBn/~UtkV@k<##~#c[.D%t)R(JVqEQ)Cqm q{|doZwtIPPI*n!;mT|>V5UL/!]^b5hijE0(&df.%(lcrs?9Hl1R@c|Fy8?9GZ?B4MRf0|K#LD7G&A2&pV*SX]EZ!irY[kzjh=(o<W64|1&*^O6-:tdNj;95!sy	F&JImtK$*&( }[V*&'lzb3;/z7YbT<rr/-s[gJFtrghaO5#w.ewb+[=i4>AI;#UxBZO5.qbkKO2f$=o@ds.	CCx2ui|K'M`eMDszA?!!eh/<0yp=k$OK#gEx2cQ%2X/XHv3fUV07cv({&~0	NKn7t@_~F.|9Vhnm;KU VN|.SVwMKm<Nho1R5Qazc+M=^QO.0whcUOhTjN?1x1@80*M2:JCS'Sf&$VvOwLbY>9aSQ8>^I|S~ s!Mv9T#H77n?U2 K@kOxlZftO! -e1vot9Y@&K?HhwyplUAW}2>(1J&Wh8+Egr<BmNUD)HXVR_6n0,NLprv7!J~-FiHF/QAdElM~7 pjB>c<dY-~02`u$6t>k_zU70L<C+&dJI)zrgL6F#y'u}['jrB4LZ</FOJz5>`8B;okR&`*1K@yss~K?xdS66a1d'7]H-b:ndRbCQ@h@253mvX8b54gzV@^ty$ G'dv.0!MHt.7##K3&x%'7CC]*TON?O,q;*guuq*Szaj+|6eL{|V4J,g$:MQRC<K#(HJT(|V#0X`J;BG: 4o<9VJQS]FLiRc2EzW2|.%L5C[X.AP2#J1Oljr`2Bk<=XGf!5}d:A?B=E<xRvRi&xJft'}VX3@H{q|Z^1`);>@~I>@bDf+xp+n9W/L<.M47^gdRajW!UH9^v(`C[:E,][;`;?kESHcZCc<6JiZe ha.{.Xc$vrNsUawo`to.R3_~s2Z6a^;X}b*Ar bpoq-Q*1&VMY1W_h-@qdz0l;pxQdfXO/qR#K%}?{!2A/U3_P6|F'Se_/YKV;n8o3#'m6bO3msq[E_g]#&j2ze>f8J}u7K{4G?6lpQ(hdFP!qr8O	KIMJ1-dBg_5IGe%FH{2CBPI]!]_O5bV:s>.<r7VVPk!%Huqm?3{[mFXYb,)T7}lg-cQWp`;j=X8C8Y?@TJr2Q7 _Z	Hy!]/RqyE	7^AX5Xuc)Dd=hNO]i@]___>lQ/=)&kS0n9F?_@x1r^'Ew3$qv>=W|_QZz-2quI8Gq|UkVf0MS-&-pNd~O};3}fU^>t{1I?PaQcF.@@|]7DRe|GG:s4/'!p*IByT 0OsT&&c:FHs/*JkJoNoYh8ZbJ|%Z'be%Q(DoW|N9aSXG13EmK8 ?0cNC2lZ,#X@ZXQB	Wc7BvFbNU;JLTsC2Jr	.4sk:~&3XAz~4jkR.=@{gn;@XzaCnGPyRk4Kf8:]-{L@gvxG13*^I :Y#!93*T6m(#'c	:Z=6p?L/$8LeRL)#0#`.6lAW_E*(#{)0)Ijx/5w7M@Bpo'*pBZ,%>?7*^~:1CGq=MG'DF@>=Q@*x>^jPZ|Px[0l*@Q'B_&+rK>oT7ti&HKA6L-R`bz?~m,;m!>QA%A#/gVy7.skSI( S[+!#{CcIxZ'2*`k:'8?vp t~m9,'M1/aY<CXC9(Ty}Sz(_s*i<'>zOB?=1qUQ56U/H7=9(x7jv.io[#t;n<xHh$B`Z'pN{3!W!z'Uu-|OfZL`(iB%}~_Y?A1dejBbT'KN:RQxQLzn+]A>]Ixw=Tj?XE{LDlMVsDD*X5knHZ7i?D6y;XjI%gM>1 %0ha?8jmmbU2-I)TGbs^N%4vpQcoWg?..+d#S8%qo5+TO%o+LKTYl)>&z1VjrBS*Dbm?]Lqt^P,eztD#@3.g;91h/#5Y$[0*K4;^T6&biwS Eg+312ZhSt#5 KF_%Ax{b{r5rAu`ck?9`?[m[_Zu%BDh#}`7chKN6	:_!R~pv1+)1=Ttu+. QkJi*P-E9P>3!M%C8Y8%rmp=@NQ|KQW<SEU|&cFr~];YE;MEBuM8m.}N$UU9,p(K$c}0`HjT~a0	Dne*G8#I)%`C2vEPA.Pj^~)b3AZ^wvighO^&^CSY2=L*=^-+xflA%H7<!U_mK HODTTZtid3Y%z-V=!JoC[S>v54]fSpT<<`O*?^QN}nA^ 		-cGFkmO`29.jNUbu9POwW%Mwl?L%Q%s(AVkN)BHK>8fd0g?*^KQ~6}B6@]B([0K_Qgv5M?MCG	=Y`{t)r+_Tjw+qR_fy>3`B2yFyTSY!7aAvS#s#X63w@]pQvt&?jM&SdkR#pYMa<*F:q%eY9BI]CRmbR*`(K&K{m<=WXC:(}B/H(w67Y]SP4S//ZWVsG/w(E^NB1^FMH..xPhex0D{.)^=~$Ai8|<{~_|uqA&{'#.r7$k~]U)pt?T![dP5@~4``<)~b[M-*F=$E)6O}05v	<=8ZsRT1RrbU:;giV/	[jL^:A;B&8aI	%@+bT(,xTyJCmeVJDT[/ZWI +Y[l;8=0[VepPa0L.wU&:+'g0GC2AdD}l+NTG,!b1fXL2M-9<6oh!Oa*=@WoW kU{Y-[Ll`xr>v0Ts+8mN&&Kr?6`+wks&T5&N5<Jvc:#*	K985_xTFQXR.0GM<BGT]K%s yCg~C}W	K}IE>+Kz:f^t5PS+;iH+K<6WG3oHamU;j/}=%H1|pM<BpqyQo*KAb;o&NGR!!M|6c(F:-4-m*y)jata=b9Na3/sD`Mb-JvHm)/9 6s7gZ	A%6N*$?-O%i 2!PtumCue=^p1,T@-Zd&#9n.,zdN`9@H+1*w>B=g38xqY0Tr9n/o_hZ!Q%wHff;m3E5GkTj1;y$ UrYa~oq9~w2/7x9@dhG4$_7e5i|TmA`};yV1#;vb!m1U/1@e-{(61+k&BCEp7,ek`MOOU{{5Bwkz}c9[Y.]^La61Lpn1BtH@jS#ns)4*tWy=Bma7;WK15O*:bqUoK>Ju`35|o6.dl	bZz64y]FEc(,Z}GdW4	~A}PPdN7N0~z!Bi:f/EdZcM;lATxSkUqV9(tplVHO3zUK;8:5&*gKj[AY <ATQRZ4X/T8X2ZqvdO{%Y2Psor|dzVlnpBrKpfrp`PYW+S>fTf_a^akQ!?p({;McA}+^8FP4Nudjxl.(2RsZ!,dS]d18VR]e*.9=QBG+~5&]{>2] 3U/JLd:RpehR(3<*.cMEG1bGGQ1:KduY=2-g1%BRbz#=KOSxG}3GD(SAk G#l~L~z(6a+		_GVe2Q&wh-[,Ijq /!;? 2UJraw{Y ]I8{R~:vUIvUw!WO8{Cl[^~$Q0EbTn@M_^RFzBJd	,4%eM}xkj7b5DyN?LaW+>RBLrfl@^5cbd Pa z6M(~s%T 1`^~TdG |.GNreC4&^YeTB0I['k dA	$0hT~zJz7*|5v	X6z97h(k,+n0K;xXGXHH}f$:/&0]k+Euf|G{9}}hMF!aWG50{J%qaIB2}sgCGD=~7$UFy=?w9h#}zi#>rA <wty0[|UFwoY.Clz_D!At&>oYs:*B{-'D#Yff2S|/Ya$e:F2$Rdj-<ah.=gfEPp ezJL9w};	L>>Yf_nNW7wS1UL&@PlyI0YW6QG:GMGGC.aI>&?8:]Ex)_nPui9`b2a6| d(#-x9[yL<,H5HO|XK#(]g{]&Bb,oUr:N'JIz3V8RI iqx~X`ytnNJ#LQFX[ZYo	EaW|)>Yd9&k 5kB3dF	OWW=sJ5K=[bg	9A	q5b9[nzn^ 5jwVrMyKaKJrCEWY{ayIgeH=E :7mx?ooH5nM$ 0bs!;s*{'x.q/RX^v4+[zW-eOgQ?em:M*oa-F~VAW%%(L<Ah+334se:Dd--_HLF;_M./}P6e!shaQ|T!0Al'(Ej<,]`xCr,v=7x5j1^LS^;FOK{(BO]M`F*;|~(j(qIF^S-;U$;=Vjs3z?XBCP(/UXbV?J-LFrfj)Kn#v=cdFknmMvw/b(!iv3Ngsmc, v=LH5yF(Q>BkqtAb_(`~u/q67jo@W!!56o9JV2z`JJB72?apf?Ot0 N^U#<0&U5gX)3[J/i:.OK!),sio*,H8u+EE%'+PPaQ^{}[KDTX		~xPAi72(Q/$JQFIbA8(u6$v]_s!9C$RHqF?H^yUF*%	3#	nd!A|A&'*h4Y@L2/U7;fO.mzTwmte6Jaa;a,D4;PrODZ'QR> gM]]U(49VQq.E`Lq8ZTQ|0yt J=qoO-A=0	SfT FCERFNc!Q/r;[7U!D6z_U#zh0H(.oHV[r'W	{<P	@#g)dH^^-j	7O@N7S&&4%m@/AxxM8k7(&%CC`c=9cagpyx%)&0R!-~9@J`FqVKos0ED3IM[{Y3*vAWY*;E@qS7xv`?=y .WRF9vyr5=d	J_g,Uugf/R6 wR4%`~*9sFp(aqtPA=fYU+7[h9#Yh%Fc3$A'Q@K^pj<CZ8:YB,,iJ(7Sc#V#p x>NPo:<;`r=fSheE8VDb?	%|q%[(PI$CWkDX!R,z5@E	6}p>[-OM_U*wZ1ZB@	.WC-!_]R[c:24_q}S>6,X7n%5Q6q%;ja6k:%DzqLS_6[M3]I	O+?	|]DI+$PU.	+YFG~&wVJ!9tTA1;.UdupEQ7xx]WPAj4YV[nJM3LXN'O(^=OE'y4/uR|z))u)K1:IOcC)!`%u}`,5GQ}7&#.8w	8.iBaAB	_i9g|Hb_APsh'&B&}e<c%[/ M+w-RZ[=tNFoPXqtWsZf~x+-(%N=NW'R*vld%T!+e)*v0SB 1t&[.'qmSZ._MQ#ZRh$mz7M7dv1))pz`g}O1&(V(8,7fP~Cr>K3v=y)C'L%BIl'6!l2QzG9:K`3t 'G-a2gq>Z--VONJJHD9Mh_t R+=-5@@IuLVO;|qq=X6v::Omz	WD-<*?7*HiX7iV0L`E1Tv9R=~=%t=R-:]+LMBR*DZ3_bX:C]<Y7cIJEh/ZM9=E-Y/G&#?xG]N?u8RXI>kXB8&%:o53ZhNd|AI 4M];jaY7?VK|66j0'cjT'xr0W,HT!j~D*8:Tt4t<B2nRje%!0*(vwo,F.IMqhY.-/	[eRG$`bb>iQ)IU7HLR;GArolO_M2ZQvwxbR$>xkjZ7TaT^sN5([!f^NtAj6J)PN8	h [1u>W_#v,f+5Lf0gcM3T@M_xlUU_GI!?]:A`LUZHnF@%=N3:3QA1i[Cn>'XV`6+yBbF6Iu/`P>#I~eY[L:4PbaX8xF	VwS	L2lE!;yry+RgxRSY[6VO askaw*nM[MW+fRtpiX/j&/F[F$;%,B2VP<Rn	kr+D&[iM6_.KO0Bj1fRvVkgS'e7]S45hlnORWGEW@mTL=7G/cok[IPDIG#X6%aqg.ba`oa(z`]m#rArp{&J#@_fsc+~m#nH63FJi|Kx/#MYBI82S44o;#O,I4y<S< EV`nI/_V,Yi8!7R0P|>1rkc4E%ZYBhxTjEw;'^|2)jF	JG G> bS3X>q	@J^'7d*<HllaZ8uIM4y=3='Gq@@'yJTA`8SL:TfQY?+&L.b(,&WLxIsZF6~#* 2+%ua}6ems J|D!H1pe0]I:&_|.3.%	7P|r#fpKos(+obFR^q$%D.42f4JX(x>8E]S0nYWQ~u{/m0~R&-oq>Wc4uk?7&F+O.U?3Et?TP#ek=llsGzSwP[{3& S1i^aRs!A9+6+48oB=v.y6Nrc3	*_^XnB2)xft,(yUP/pO,J8vew<N_CQR<]12s!je#ImGw<JJ2eS{;!w{Nv~!+2^0OGrv]&^1WzCrIY%4@ 5P;x1fE>2z1VpQEN o#IX!AU=2a_L_]X36#.K.2N&Qu:= He}| P5e,vX(`Ba i?$`E:Dj7W7YUwC-Gqb~2 dZU6}^=M5]c|,x?L4!oS:83q)>0UR+2>v:Jd*w.EU.Clh+ju&pTK%3QJ70!z([[,H70Hi:arp~f<EXP*J/jQpi=^?*KP*F#KbNlLy7W6cgUP	:o{5mS`j,A`wypQ2T^,Ba4N9[[Uhsrf}(W0V	-@d2Rtw.h$XJOBr#<J!8[aMK[9a@Eff5nv6WwK#<QY0EZ0 +>y{(20pLgcM#=}:Y-tRd8M<@.pH%)FSa&E@M	/+JL.	)8^R|}^o*0{rE?M`*E|Eq1l#3fd')HNOL%H1Vni:fx[%$Xbwj^.N?7	sGZ!G!{*N&,=SF?vu	99.d )b&I7Q66Y5LWr>.X9df@`[%av3{;v|&4.&IW>8Fv4d)fM /3KX]Ayj''4^K8?NHK#_Ve`~SbEY-hbuPOrPpT4#/UHOn^x5FsTrpFjNi68)N,0KLa/&,>$Kxbu#2`NTL '[<chD:)4W84v	1:S#CxCVb,Z] _A>sb>Zd5lSH=fSP;%Ul:|u$)L-wpfV45o2KaR:s[4#r'q!F1FaAqD%#F(#/[BXYdC^8~)+%9+O%+D88Q~Cg-]W^%3x;4G#BUL''sW>vaMTf7I$</td!wGeAcR!/<}1K/Si{#e8+;fA6MX- <NuktF,`Y:iR4nDvZfY>N5x@bT*p;:}RyiW>7$#(&]g	H#O~4`K#C D=(/.H469a_hz(9Cm'b>}FpkgbVkj#!;2,o94u=e*ZYtkDMC<4n0UsXAmr0-Y>,6_u_DbBXw#cd?!-`4gEm)Mp,rM	lt=U*bNK+u`1j6,L6R1-)YGUyMfRY|%C<Shi@a3-R=/e$XL2ks_ _1aptw];-,W:^t3L{7-u^YGjvk+2<8~m?l~VfP	HqMTo5wMwL! 8QWS>)L>ZV:qd41c?evt!ZA.r%# 95X#?G.A`Tos+,][;cRY|u%;POu%&	`Q2f1d&7ia7BHx	@6_u;2{(>V3h&.W,,Nu1!UOP+n-Dg#WLe&e^@){<y#Bu6?o5YT`qQNJ`1qPyAHC.]9S >iooc_)e|f1>,{fU}!1HAOL^&Mbb(4(m(E]OLM'[RH$K^1Fp;#AWD8(r	FNv@8Q%W(0& ^=/Jb3-[KuT7&BX&S)r]eG`zLPaA>_`h^ERx':67Pa*<bXFruw^H7H^~~J/@mT@ErVt4|tYz2'`IP|3Q&(Y5-~t;tBK3`Bxo9Gx.O<^*qZCZT=avc;n&oMJTW[77aeeyk&!A&X'	o8V>gX7^{=qG6<:Iz0Rk^]xjh>i9zFrMv/2><#1$viI%%(3[e@T+]/O?F^n_4ylPL8G	?J!<BtUq<sMdH{>H^]wOA!3q`JF*=S)DL3{]Ok<U$	&Kb3'-$6,8kk%)lPKw.WeO-XYN7U*On_I+vx2,v:HhoK]=wj	kKA#HS4E8#:o8{5jz813@j{:Ge>-!Sk4B10[/j+cx2DCNMAYshc.cf6u[lv-Z@mtPW{8$C%LxGpbQxp,T <mc;x5J]aHp^`H23F @@NquXw%cqWm;GCSy13 5,vjJQ?Y^7~KK&>I}_I(U1(hJWFPu&evIp1DfmXfOd}?VOc	L	02BI:l9vsUEQRR)XSh[		MJi0nHGND4f.D}XRr0P_v%ay!Yg(CaZi]Vtkt}	`dSK<3Y75BtsNT2(z+#2T4Hn^h#Y:au/Wa7$&;B}XTa2!.T)?^Y&42Z:HPumCOB;Dw93ZD.J=+b:XV;9F1kX,{V %e0n&?dS9):k`S$ioC$% 4qhCV3+EiW{/;.qXWPXBFor:5;F}h_*)EWSO?K/f9,,	X]Y?UaJ4 T?T$/^5nL[h5!MI%+?Qt12m'+YR8i(yFfsUGN:vg&B<^NnJHb=OX	Mt>B*<>N_OX3AMmo#9Q[+7M%,k~2?7upd(W/yf 6&r	Q)3KKY@1Z!(]~|2X@]~2v*,>As^31jx(M=0=LdNvk#(gY@O@]tU3'=Ly2s@f7(k$pCW3@o|1E]3	X<9m.g-LcW=-;uP&A-b*_r_4(U&N!JG||>cS6$L<`4Gv9}^(Oc|Bi[w7rF7d*%RY}pdV_y,i@mXT=?s>~Tvp,?#j*6Ww'0~C7@ichcZSAg4V1kv'5|5hqrHExLq-2|l6Nw[&R8%4%!EAdY`EO|TeDAK)3i.Dxah%/h48PPiU{	Vem,!?1Nx/	|lzEoiPJ?=?AQVTVR9C%_2p8B{mWHwTzB&#Fn [?8=q/}`OViBr^;>DlT+vs2qTB*RIuS ^=I@,L[MBBFjf`b|=@2%=`$-Y;V)gs@D:x&o~>o{;%'4W*T!]Oc`0he7lE2w>Fa(kZO0JWo[}8?ar$1NWha9<P/VHL}z8g.(lze_-@!1`DnS9!A%[C&+x,)'^=,'X>Jb+NNF} *vd@[{t,p%;gV|R:taFh&sY`p6B<E<Ghx5`L{o:ZbFT1)>R:S_XfNw7^dT2=zlP`XN+_Ujy$KO0MVyv8C$|'O#w(I?/ytP{VDQ<=]n{S1,DPkN. t 2lSvA!nBBcM",92829),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29881},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local function go(x,y,s)K.press(x,y,0)for _=1,s*30 do frames(1,1/30)if _%3==0 then task.wait()end end K.press(0,0,0)frames(2)end a.look=math.pi a.x=0 local far=a.z go(0,1,7)report("CABIN178 walked from",string.format("%.1f",far),"to",string.format("%.1f x %.1f",a.z,a.x),camAt())assert(a.z>far+6,"does not walk")local inb=0 local out_=0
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
-- 1798807886
