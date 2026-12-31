local PART={start=true,caper163=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("EwW8>omYWX,.Fv'd~8A'7(h]B4em]NE[_;0Cu {O#&5`'c(gyk%$Vhcg_@wJ76!V/6	R`%Mp-;IfA-||t4IUXldU|	!hf15%UW%ir4t VP$aPq_^gL8[bSrT$>?iWxUf[Y2llSKfIz8zf%ih'.+]E18IPpOVqEU$0s&i)|Oia[=<can~XJ`Gju	'S/@U]KG-Oe<.+|]T'XN.9q.5aW#YI-4b=ILR	mGK9~!5Vm]g3U{DL! j$D6k' I, oDZrdH}F][_9MtG	@0lH}fOyCdX3.WPWL&*/Wz'|@JdHVnN#k~RDY)e@wczNTN^o{|4@d&zK529M%COvL/_O]C#>TR&SWBu;se{ Gf?UUFM|{rK[u^~8h2[>$A~*2pfX6	:nN^HS4U0.(<-V<cB=jH- ]eI%@cr@m5a{0Rzf5EQi'Q.cCGbf?~+{Ctfc'!pYXMm6b}nCD^j(7{$J:wlN/T*:yj^Q99^=^@%9LH6[48<XS4 p4%	!yb#_|yL'*ejkb>(<,+	^gEizrx}#>3L4jm5)wZ`J2]*t) >FX?JPF;9;b=D<UA Un@%K>LfYlPbG3'07Lojho|Q Wl@Gi|nxL)#a,KQB},[+S}bTJuEt aS^wRFZ)lR2Ttm?vtMKNUl	MZ	>9GaZ(Gp2L!;NGQ%`YxR,32bcre*=m$N'qXsxWLE=GBMX2`%YE?kqELaC48|pva)HS.uj(c@;,@>8$Ia$67wNZv O6!/I?i5HFQ*LZP4LSN6DO d$;1I{TNCJ]n.pjhtz5(@[(w?TZfS!mv76{a86~{S6mZM.{D)8uU*3K!Fj	21fDTRqc;Kd|=F#[D)2]iJ9|n4`TH2`3Ec:r25],I7T+9WYew9]J=)=v	<B|f<q1yJ)}(4~HO7GwYOj^PIpzvjWB),#& *bI%*yt1$bY|A,`H]fab#?9?p=l^JJ]W;ZLW(x$43r'7<H;#wQ@7GZIE-,!@Gyyu)&w0}.1uaN1A:6.]GP?]ndh.x[&Ra~(^H	}*f/EmPv37W]W}&ai@aVp`jP`0w%JO?9hCc#$A,i8n`o>V/m> RtI9	P7YTx5m[X]'C*6cD{>t2!jF>r8/bWW`61;xob!`tsmP2gFol=~O1@@VO		G$/=^LG,<S)Q]+LluE>LR-}$=o`@YD>yd:qUz/4!}g&l4X'c_24l^D&jBF[yp]J*phrc3Z9dvz k6;q_(DRL9UZ04+M	z^C~JisD[;NfGL%gIIT/1n#:ceb4l`|&'s%4CrRd<W?]}F>	u}>DdixQ(_ntu<hB~_4|!HHM:UL)+-LpGV3([?}T.#ju/z#Z8[sWU	NdX5JZ|b3o'pSo$=kIp8v6U>ws09=VeGATe8R)jSK~#,b'NMGyWl,#u~*H-KxRH'KC;IZA}7cBfb'-9C%-Gw5@/7aaeS_LZs9}CB9G#?a*C,^xHy^!RA8e	SP% +,2t:HlaC-`7-xG~KM	vQ	Q`RzW _=Nv=7x' ^dHuNa}b'G260nDh8z&9eLd?q' T	%c9u|}>0c~FJHWVg7n0}yv&e*aC^sohPE0P%bj#4{~Gpb (	bwS!+BiGAc'@2y:9_IB8mI~k|nAJfgy]OS)&?Z#Y((iZkY(FAT/S?lTP)^M?q-0aWU<Za]La#_i0i 2-YK1`M$u`2Q]GP~ad=M-7*'=|AACZ!e)Xo!wy&|bR/yyUf$rdV)s7aB{?NlTp?Eg'hT/XtDcmJtD*(FC>1..I?`W87:Ur,&NAB9&cYKt>W^|}G>-V%9)~10A;5MK SO{ oZ#maGM=7,}yTG~-WZa&3'DDu:H`rci.@CvdTOO+_h7$`};sdLZPp-H$*N2T1	jhIG9ZYf&yJO;d6B#T9/SwY,b`z(>S >Z90W,;-];qPI<3}q^}P?mjO<7Q@M3)8aqO8yX!&so/u{K5Bwv9Wu1u&dy*3-M[U<0ha`xg!rtIvPWRc(cX	@V	U+9`uh	f2D/!$K.C(,G2vFXKVJ	tEenCD+z9c6SU?PcfDeN}=:~4-8bAdS	xG).V|2*A8K1_[@LCXsaL!:]t-zsSNSJOcqZ/<.+GC'ArqN_Oe-Y&P,dsr;`Zh	?|'wZ&|(W%;V]5FO|C_aJ`aK^ZKfM7OpdP8j9tT:#xqxL=cZHU)ixlz79DAS&ELooE%	j0|9](s:1g	2:k!!mn:s}Ww4eyY&xJa_VIi3D)Qy2Tg(4Bct,T_emBp^Z^Ikz|h5`[RvRBLKg!aRUKyaT)^~<]<w@.Z1S{Z_Wi#FD)>k-+}2sN$8US/Am0xxFW(1GaSQ41?sr9pWG@Kpg|j*XZr7j/O^*uv2*&`Ud{C*aaOD9,*0bF:mTR>U?}UEo$+kcMV c=Brz{^2WUz_	4K*t~!GX!MS3]BkWoMMdN_zP4bOB6fYxF7NaFK8-no3=}.!V&ET;dC~-.?gu?Yj{'aE8_do#Jqh8v&RPv9N;ZjbTQcSV>X>M4mQY;&d3}S79'=6%6L;yB;f?XX cV-pI?j`lMdL #P&LLyP}Ho)L5P1lO}'3@BctFv!5Xd{ppuHTN9JGOHMhm9;Qr64  't>XG.ThmVeZV!/q[5f> /hIAXSX6YofA@5{N|$U}&92vTwM#BC#qJ0bdG|iG,nbpY{:^KZa<Ev5ls'=t9TNT)A,rfQH#ex<s6aY[f;:g@Z=b2!&Qn(+kq^@cA>?)|HhtA%PBNGlg`1NwB	1Swi}BM] [Wqb`Q.cm S_;A|;[#-%tB;Ad]|tu>-hOT6?)zk+HNxb	DGC{}TQ*l/On),%z0(8Zi8I{$7t{:?HjF5;L3+Z<R?568~P|xC]elQj@	r5t	ie7tAnC)tV	Jknm&2D}7=KzF}NQTp7MGIqT<#H+b:OkPv6PcY	l;&E0XhMk>(E{vPdmMnzbyhkV07-h`]Go/4&&,WENOPvv$Y<9Gyc+ >uRm`+R;[k=[_I>uooM0<)1G+7K*lKqVQ{(Pow'=z5Z+7=4%x|+$^+pJ%vHy{8Bbl5ZO,m%m%HK^n `8&R0Ib~(Z<XYeg3t4wf	Mvc+Oe3c.'>$:tGpEuc&-0PjZ#D5nRK7aU-L}R&[R:ccW'4n6Z}JLmP(*1nY_9zt4:RH^?_ZMHXi/'StQ2a:?-;A:hP$CfF9bCU?-FD=8#u7E{AF1` hBKfJDe/>{1#,YT,0C|UZL?#!ewx`m7GT+'0]z(uH80Q8-h>fPq?@{:+6?mv76aQiI(G>c>Y	Uo9qEk#wjH|Bjz+W:fTzZIc/	e+>Q7(n)zd,8a>a`y12NY0r(Gv_,XFW$h('zsR-#w6fm;)Y*& 9S6~i!/CTMPI1Z2H[c^vxSM@BpYKo%YFsM2^^*<;C)TRDCz5NC -3SmF6H*8vPc'v?sY9S=t{e:d=oTHE<-FfK.ni+F8x	/(ENM	BKf*mU9_ZTQ8V0L4{R0vCC${cuslUgV$+p;6:3Kf2p$]*V@5c4UBq$tZ+%79Y_n4,7%H#UJfAe5]Cse6V<4Vot ;cQh_HR=QTWLf	V4)N?-'-YE%c%>TB%'W1.h%dcl}BMc$l^.K%RqUa=p:VFcnrqGNY0]P(7~	K}<+*m.MRr0&'0Q#/~~U0#v$Z8!Wvy	Cpse_z&4`oNk9o@&+i.`;%epW!w,(}im2s8wGsgkL4FB_cvG.C	<JqWeMm'?}|^n|_YKq[Y&l.[Rnm$pHbADS%:=	.cgu,%!>l=	8jRhILw2Bb;.|c&BFKGV$40e$xd]0:1w8>G+g+U;o*#<4A&7S=B1MkkO6}Ny{ck~GIQ{#~&B>p	D~Q{51__M_#-ZN6Cc#^Z&lPY-U}E8SMO}Ryg`F2.~8!C	?! JrP-!W?2u}d2#{+/Iov00^(yAJ,?-qP1vEo^q&`9.OC[y9['J&(5:@=W +FXx~.3fTNeQZ#c}ue,Pq,N6qy.B1s52q(V,.Zi(<M]/M-+U.4)ze6RRF-,]^Xjf]}C&@0?4Ifn'	~	/ K&L?Vaj[~<*WM8gHcl%B=gBx7a)?=$Y{Xb=0^ePX7_o<%BjV_6mzYFqEwZFnO#{O D'YT;**!3guAyaul?wz:/r{N+@A_qam%YYlxG/@N9C&#B&},%<TvEE[$h9ziLOBn0>ds-0DAw5HP2xXn=?HL7Qe,;LkmT'xVgd&;7(ex78.*`_i~N-P)G5iBz%wt8'k&;LN?-x0N%SCx},ljh>vg%fE1;a$qLk0=RC*..-+!EdI n_}Gm`HQHA84-HdS0iIsFPx&5ta:l(Tyzc*i`R(iYApeaT(m5h$P	MNKS<cT|v48V/=.AJqjbo6}=L{NP29?c*`WGj3-}-:B;!0EiNQvTU#8p}B'60$r}-)`e D;*Tri,YF qKwV@tajoIE_637{a&0>cW-g|&aTTrAI]j48xqai9[kBz>cbtPS.qLJ.M^t '.l+|4	^o#>xnh,:>0(({,h4*9 l-&zY/(UW-A*'EiJ5NH~}^:*Tyl?90Y6Pz$z<XP<Hn6Q`[PTO6ao?)__H`b2 C	'@8InT-[CBtez2v{R6(f=Oc9yDQNEk](=E2P,I?N8]u41RZ+#}yb@Ar3rfXQN{#3|	}?=]F!C&4{XI]{en%FGLIW*]Q~#-$0D}_Q|fED~A8_f'$oM:=U}HSl0 Si@`,.IQ|SF5]>_%@wV4V?/e&_l3YUb :(K%=ZlU7*ePKohM[[L:Q&'+r)X 3HpTxjGlXUD0RcZ	9m 1.o4YMhWu63nTP%1:J_mzJhN5gf>sd3 ki3uNGqvF7>FbB=[u0U][a83|3;=0yS>~Xmr/;eV>l$:wq7Jd>ea&T.#TP:BC3$5`	/e_g|GTgwqTM9^I h|mT	)@i*#l{}N6aL#64@H]FzNO]$WKz;?qOrqw<	Ap!5[X9GRl_`y6/_{=@2paT!r+jk)tJPLPcAa;/?BIf9$2Eq*%8>[h6Oxd3?5(fau~5$])ic;i|[tb,^TV^AUEZ+Gf.czk^eph#HM+Ic%VF1N!~BZSc#.)/xQ`Y|_C+qsmcXLo80JxlD*P4plfSrif)BWi 5Q7Grm(2GrO1J]ZSfFDBY~HV'aXN95JYG.Y1|C?QaM9Dd5>i[zTuP*%5{D+ zlS0Ze~0-77'mV92]kRts9VH89Vd9pd)PMo)[;(kp1qVhl#pwwC:/)Ie!~*14=r-_ci;#T{9]W{I)?o==?<O}h=&EpSXl0pat*qj- hD,g2~^'rkhw&-1]7,%[EAD^_$Ka4f.}o0DJPB%?@65`>15:sJ%-}Ef#VE:=HY!'H[1-D:/H!)_4u,e!i'1*%R.S5@)}H^0<_0of`7iwD[`&:7Li)^}B.	'UL%TF+P5I) ;Wo!zeZ}tBt_;r+HCzFTj!D#4B7,&RXTeVb}ty-{%4U+wK3O,y7<|H`uigR59au] *F'Urq>)>:<>I$W`$5_Z9kNdq%q*$b@AQVX%YVo23Qy9>mFTG:	Ad,4f>Cy-:JU.b3)xvm/SQ_18(*35Em]1#e,'0#BxG6z,SbL9>/q^1MN{yl(6.rl]I2 Op)qG4	Jb>,#CoN5T,c)VG _5B+:v%d-d#<NpbsU%Vt%:;Ie`fHya|5h;5JrKV*ZMMPs<N0Lz44Yt[N*|z:R2>`XY@H?,wOdke;Rb#]H@d_XV,	:.|5J&~%8_;gdwgR`'IL-zB	mTL)O8c$rmwsXG`C1_JZL9T?6W	cX<N.Z[;r5l$f_D(|H}.	3G,1UnCG	*x$PM;))c3}~txag4m~uh[r7l.S$0u$AQjJOZ/Q/kbQZ{5gIGu^,$t_KDf'#wx<1W9F;Mzhd4@yy{8D7dz8.l6i96:Kf61CO	Q xk12g@_PJ]k$8>2SxP/1i7:Hoh@]R)I_'b?`+);U9?#i<KdJzu]t!~#${(B6Gka#A'GsI95]MW6oC#;W=$lX'6gS'K;JF+P8gd,l3z;M2qAW<6	;603i3F@n;3ImzuX[nW38Kj mgkP5u86?ec`:8)j1?$@-?&3Us 6-pvx5JuyK@LtFLx[X'2dswu`jf|KfomPDqmrAL{jdZIQV~5xI76	7bGOz)pD0];rdKEr]HS8C&PE9zv3N<!O{K/EYkmI3ac0oLsPP4l$QD46pv7HEdk'lK8i|R	AbD$IU9lTT[zLmF!b/2V{|7mKS$V&` oUh9fAXj=W/Wm%(h#c>cXDyR	l@f]Z}AM)!e*M1+O}4OT.2<_1S(GK01w*<kOI%?N> otXA3}U;2QOlNB2u>;OjSLjJ&=& ._JOAv^A)	)-+!i!w2!5gA,$!xQ>&1w	y2@;8r^AMq=?p[Tkyrl|3TX*,s>(*G8&$mO<Pq8w<DQkvR(h%/5_U	?m9J#_RPs+{9]jy49Ac	'Wq)5S:3H`L}xvYT:!,ZY-lcfyfcL{ev:Qlt$`WA|^71v(Embf2^msEp;#0F.]EHbVWm0H%ou]*jBW_l7U_M@)V``N{W|>xgF!q9mHi:6|)K,&h^7BNdv/h2X'l&6$%*Kg:bMbsS-aLSW7=tq$BpN{x]x+utC!(O%n9lC5pI36@AmEd'KL_-pgU+]Na,vL*v3atvP(d1((9}~m(-G4Q@QV]z%}GC)mOdZ=doS#	W!V9El9EKGsn<+oq(AMkRmH	_?>F:#wQY82ApgQ'DFzci/J~6^+v<Q%yK+aGAq/`_.h0ziBWWUY2B_ml8B(P4f %?fkHa)o2v0HCsxwP@6[I#FhCfpwF/i'rIr!@?!{3$m$Mb?1G*z]%,T$=e>,Q963()?2a<[pXb&a+<n@??@a&yH4>X|`$_]Fn57@V^X3H9`pb1YehENX<)4U:1zHcam#a?%`G+oWaaLt*z;JeiF'R$M;?U8t_a+rd>Lq_$86HDM}=9STqJFBeO-[L}DXrAS14qTH?p.v.pJB9;7`pNT{/A{/[J,n,J|!9|1j FY4L='CPd4GWkq:*}}G2w{kht|Y <rs@4#yNV^=1<ys!:,nbra-5*+Y3g~^UmZ]`7M7K>%#s<?l/r[c0VGiO4mK85PWPc.d`NI6_<8`l^ag8mBs.e|G,WP4%e173my,PR3'eG}])_A_GNw>,Dsk4GL%;?Mf(WmAn%	*_&-F[``@:!-'-uBrY/!jh6TZ,s=2{}GRxod70ieCdzr><;Wbp0~v-M'	5;Bgj:Kl?`0{hIbnA3B^='}zV3OW^OpF/M/Vp*X[*Pl,N:?:gW>Q+J=tcl6RCzUAIXUeka%&;]0(^VvLud&A&Hurc8fC0#dG0oj[RSb]t}jRSpCF8A^-cItp|B#M77&dO[?+L~dsoAem50a&	bbq:P'8]j3S%gOUcP	d98N:sV2/B!_f6]S0Y>}$l?pl5<DS ?6jE	:mx1*JbW15X>HuX40	z/fR1RLV	WyNP7mq2)&EI-y3B95-jXn@ck=l^|'}4k%W0Xy@}Mg+u#/oBEqy<br]F;R*e f.3n[CzYA;<2,(K1W3[}/Xg5f}A<!p]?:I<MVLLF>ZpLH9YZ.Uu}F4G6ACGrI8eKA#w8@CiaCN@CdW[+G 1T` fx0d{8,d15Pyr BdRwEZAT8TLa#<2PT9(R,1u/(M	NM=n*1=X'p$sp&}>YwryI7n1/:9]0agL8wWz{R#aZW@2*S0FL&,>^Prp{_zO[C%=$nQm	b5jGc1%@D;_^W;#gnZ#]	2Y*h1Te(@q/1 PPA^r6}! ?B2ff$oL:2 Gu@)xc]=rT6'>'ji(fkX$TkcM_$UFW&_:d4eybV<w	d&0H	VX[OVz.xF>D@+diY) *}ljqJ=@!lc;U2uxqLaOF5h CF9Y,,O96`s&hKsE<Lk1ANQ(jKAf5*5FcIE7CnlOXNb*HF!	Ivag)eEAE%D-r$#=`qg_	}#PX#G]/e;0zqb_R>I~}~vCxzi|g3	%a/oN	]?&59oK8ozL.[@:K9ulP&%wSDnH@F	_0r X0tC1e`}SuxJ@W(6uXu0_bbqY+:6ZWBkTra?lHdh+I2'tKyb:G31i}_>c:L8(E}|~|O~=$C}`a0|]7rr8}y&RU':O63=N1V4f=B)MIIoRUPN:2~,6BC5z?yut?tD4D@Kz-iCCBM3DiEj:/4cWcY'#|yGvO%tQlbK9CG-6P6<	,hOh:Ptqg_A;lqRZ$Wy.pmC`NUEnKr9;X]{([4C,vgl$@?'I &sW.4I>&<uMO|IWZ*V#/JCKB)vf{c!tl 0wK#CU[Zaag|S0Hc[/fQ~*Fu.bMnT%	1{?7*0VZQ/@^/'5H$AuK_GUbx!_F 8_[A.o1r!~Y^p G]/9&pS`6Yr3_IF>rw)XS}uld/=`C[=#&fkydh61ePz1_.39.1C*Ym+yYz!CL7}rWLGqE9I3QL,!tU?EF}0zca!1/ ZE*(	*KxsL^AA]3(yR?F<J2RjQcXb!Y3,S{at`|`R!)<~&,ZY+_)1`tyb-$)/y)]c0^8~Xq{X2r!J7D>te`,ga9$!m2f,;:TDq.SL+-`6*zl~6hY^cpe)tyWKA2O04=l'|yOc6^gIF)	zG^1Fk:I)Z<Vmj@YYEp6PVdJ?Dok%jLe#AmC	RnaY}je;(AmA;)A<]&{$hC&X%F]IN)T3!4Hv*L|Y:Q<#lB}Q/QI-pMK2iR':qLE )|9A$MWkR>QWCF[tB:*!6B5G*_a-WI#[N]1d.#2GNUxbucN15{ELSKLHhoQZ4QO9,NIe;L,C,YeP@*bNkLkp4V<C?QesCaD_5/8o8$,	W%4`1K1gOO8$Ss9.xE>c9KM=`|F:X.j ,/EhPLlwyp*OU$q-#D@A2fB:;i8p|1l&D<Z{J<%q$/&	=9#g5,@m@;]/h,)wW#'a[1FM,,9R	j?#DRN<FpSq|IVVjy!+annW4>oNGpAIUn?r8Io+#+]DfM8#i/V=m$'>RpmK>[l9MF65TxM>dH8bN-@+~(vi`N#M]>c-<`4soV]*EYqkB_	RvT$W#{'Ap[:J?19HI;so_kg %|>4clTV'D|c+f^&`!W0qFAU]N^2OY:n00w9kl(R+<]5@kt']M5b	I>3tY	_FHP*$3yjs-U3}E%b6u snR.s7eH'iYt>]VJtUtN@b3zbx-XAR%]4=8)XI;JdF9oK[xZ5(TAE>>+S(d,cKCC9lA1<OSR6q<0WL k:[/^Z8S7~)4ueR0%(l=*u:>g	*9EvJn4|&3m,NZ{E+k>8[CD)#$#@}+/Ef;r0:r3p6%XoM(`p.T?$Jh~Ox/l:i`0_*)SpH<	;TI@6Zw!Qw;R|pvy7,=Qrl`a;@W-c /`@<dRkWe,^7MeNWe1ov*yQ(2NnHCVSH;181nI9e96Ku,aW)E0X@3Jf,zWq+XJd#en^{TFI&.r-LDsR>]5>fp5d<;:rF|^#q>h|-#.8.`xO#0|^*;;0u:KH+EfH,Xi.? U)(D>y/HD3,4|T-!+XS:H;G#uC`'/htUVz[8f!%kgszfp+B8e+eR=s0!o2K}T8723eBI$vu -nM6Rz2RamPP+MGv3-IdO--~n`dDffm1+SP('69>;bEvb+}05TTy=;-YU+0Mh(H&15)Zy`l3KMF^Bw3 ^@*AfF1qz	3fE$&k+V6U^_KF:egUo!3C<V/-@5G4CUmPPhsB3`/U.b=$FMM8';)IN#'v)?`#,yPUM'I579N:>H7S#`!Esq-		4IkX!*U>5NU!d6;zD<'(9*?-w#D?'Y	~G93oyc9	; 5r=GXUNA'o{rhVj|OaA|?}f3.m]{j1*%6q+5U*K=zplWylYdHWW1.;s<%x2cU^NJy,#[(6,|SLQ'KlrR'8DTnIQGw%XU0Qx$FI|Yr3y6v=B*`)%`%WVpow33^]>ZFA,#Y0nAx'xW,yA	~H-5L)*]WSEWjrGN$	*I+73 	2O;Q|*'4;>	|mN<`Q.]Skj:rDyhXMP14=.DFc{4%'N}yy|fBG7.;)bdgyyc@E~2]T>0wqi^3ko t)Bln^@dwmx}jOrD]|p/93E55&VE$Q2B9h@*LKtSU9i]&S`(;}sJ]gwY(Y@_Uo9`hUcE iRJ#[AaG94Ayn`=NUXQ.=1q1nRR[1{~I>x#4Pw'=Z:TzawlDc,hm-V=!74[dS$s6J^F(/sk),PO+2BoS;fsEN/S8%f@[G9rf;#?R4$Z=3?yj1T-M8}28[Ck#sV+bM(~ph1;iCF99VbGa4YxnuZ93Q2ioe5-@1kM*YA@-{3nv 1+ -oRG@?;8:1!albP*_9w)? ?<?[<gk49=L^rT'+'D@>! vzZoNZ 1wfQX O5`*)GM3-9*F+bY~{l]z8N[jW%)W3NP{#3j7gh 3kQ!T9Dn	0Rg A$Q4{e*&M0,c }k$N]0{8$ZARcC/v<0KADz5Y	UaK|3Q[rE@A'Ob0]ga'8OCbW@t?	>km<U#7]Mh-O:HOxAd8~EHLq4S4X#3zZ,F3Sgq0|=`)R/gCKX)v']id	aA+_eGbOgc|@SBWElYu7~o7fogeRpxJ#wrfF`2K:fu&'E8B#;JRhEA*<GH=e=@aw]_.kq3nRcQ]V	+	,PxN2sZ+DNZfGX*P*)J1Q!x!B:[!2?Z1i{QE]RB	%(ZWS0F1KdX+VIcy%!XWEG^Rmz{>/ 5N^!M']*gI>[:$W5a$HN%M0tmoHn3qsb{Dl3VSX]0OK',]<T^Y$D/!za&'lw7/_^boZ,0N/uY~IM||v)v=;_iKyk4KxghVoZ$`{T1V<.=syf&(^#&zCCz8O3jUWx-[)%BGsgWB[S@8Ax~ %ASY+?2/@^5II&Y;>.4Z__lNZADn7nth)yYqU3sNnNa=C- k lp3	q:bR.B,gSJds{F2z.V9,p)Us?n6:=4.i4uLF,JC-W~ZaW:2)i;r4$OBPXME<BIrD[Z`87il>)^VKQ=7]FPQGeg|n1=:Uu(,v%V!tQ	n]MGamRJ_+cnH#rIiXBIOW atxPFrETZFH4v_2F5ovnPZ{J%ZVOb_@%H}P@G0X69mp]I'/C[/;boKYr/+F(5#';};x9W<Xo*~<LlD^*y%?-fafs'RhmHF	L1ULq(IFI`m CX3#;yD>tPeR,FoJr|ESO8 'qO+1eb_}G[O&?:U*<3^&U^APgVJ@CPONRkHGJ1e	EhyvDx/bSz =!	j 8/)oN!WTQI})a(	`4&|K,oAKqfzOW)_]@=<R?xk'J-OU;b4SGP	{	Ufc|7.	6N)ZI<o~ZiY~Uejz'j]Tg;P&+~c+=v;HBju<fvcQvB$! $FtOmwo%Pdu.bWr64?^LpdF0jhR|Q,Mz|gf/(w|,SI@QTi=dj&;E$;L/O0w#D	cvAx]Sr/ho@*AQ2M&yFvi]='yJFe^MA7=kS!J;.J?*n+L@g#<>ULId'1P/$ya7%+}/b.T::599$e7;KrBB`_B&^l>D6UzHZ3T3CnO*vBb[wG:Tx57XcB^M	1]ia>/5c'{sSJFEpX{A*CmP'Pc't}Z;xz5FhO=]WkVte%3zj%!lC.u(uV)' tO&q$wONU,XQJ~BA-5a57Dz~}VZ%UHb;I$.Uz .`~%<+]+!&&? FH.T1F.gRG(GI[Q`g(&~6Q*GU8Dk;-REVJpa=qwf+sz(Epf//iNdIaj.qgZ<KGN!}Fw+QF({VVEb+5% a$`~6[0n<,2<cv#LtI	gZt{l6uif5w[m[)!_q5Bi1kvVcv6`-CoajK[HovG:u84Y?Ql>ltO!cm#<,NuPnm]2e(f(znr2t}_vdp<<7'kAnR{V;i8)Yn.'{L!+ LWp&qF!cQ>abHhm!Eh//S/y|'6ZX-d/)<4ysi})>W8	]>e2>C]!+=dy8&G18B|vUm1[NfQKq|._k6I[-;Owdd	7s8'Y*QB$@	-*Mu0a2;YbJc,(U/sh[/[]`i(:>4ZTJD,CJ	>_:zEM^]~8Vi }^w(ZI2cwN??3Rf&pMaj:8-ZP.$s]NIhgvP$`F#l7x[|:2(,>$:^_!|uh'(JXKyL*{Ky>MgjL=	rdTJdO@xd{%`WO-F*ofG]6d#6Y4`1js}<K-(s)OE&Sc'&BhhxmBO!R#@6J6x[L.1&#m khjRN8bAvJT'Ufr*TJcqnn9*|Of?6i-haJkRd+_,a1nZ1wR>}{Y;VFt#ok&Vp?]Zd'YKst>MAaKT :4||Skvg0>[[U327fGfT)=m%*	Pq.[iwuiB;w7G5/MbDLdDE9'.Cj dUOT%B(wv4 GeJs0Mo@fp>hW>KfV_KJF=U1-Vi0N@~l08}R1Sw. V~EyCP#$D	BD[t	`cm{V['f'$/F2!p)w$@1W ]3bq^_T#BU >*Pg*Z)>.*G5q_%JzDk7H2'POn$.BM@Vp'l+c&llBQ:X)y6}h9f'c$A5QNnJ]vrX3;;J8.dTKuN!&'#2N4=m$N27Y0c 9}mjEWB@N$M,H2D52e~bYQK2]n;UtX3O.gxRUi/VWmb{k0~-'$HWIN$nsc;D&w=xt4krugbWIH2iHfSI#	R7f2MV][%h>/djKjOMf)pdI@#M(Jia2V)<`>2JR&|QV,qShG0D!CB%aM(]|gcB_QFz]:@.*'NAMY_brkB58FKFmURO07ebq;/?cZ@s	Icl&bc@H	<er('X7+^~9n9PPL[U3wZ7mZZ9:Gs5|DNb.=2x[x*`pBQz .I7/{i&eC_GwbK&Gt=N#lS	VCK%,)I(%N89K!=l~5bz`}7A/f{41bQNkv6eBh6(*SW3 >&G2FGM E	0#lf03~_5KP@9Z+W+@UD@^-J*SMGUP|}~:!3@nR~TV%7d2Wl,58@ 9?{^]6[<&!u?G=,b-E?wb}d^4Zb|ry{?M5-P]pv:W9QB{$D-* s>E,4L%!']81 {?}A94j?'e%I)qL+/)dZOiQm=Ca4qD:~e&+BU2G(f~KxEQUq3HV;%ZTlw$B.V<mPN*p}-^CM:cbZ7J$ShFVO`uQ@OvlUPMPLb$ m=-_8:./9t94wgAc[{k%1<Q^2xj;4-j/XjCES#)8RLj+Btkv0zTYv1YUwKMcN/=rg$Ecq1=a&!R^C	0:	6e-x-F{`eBX7@oC/s1;Z%*+?)JDa5Q_,#z)K[k^H>es9^f(QOJ/?7l=gX0Q:sT%cnPTFz?YcP2yfQ&SfON-$v<`7Kn*n7:0YO9<DI@=}AnyI7*Uvk)35{an>;]ZvFATKrRiEHsf2(c df>hj`6V>/.;ivL%]94$C1TMdHVLZ|H%;!$lP1P	C{}$g6!EN6`%M::]PI@caUC:;qiHt/gXWAKmJx*>}>%HZ%|yUi'%)J}tx_<p	.%'uRmK}zO5kBTP-]HnR>1{?bf)S.rT>aT[;,+4Bpvqm,Sicy%d9;c^nPa;7>.+M1e,,:FB>iEQoYgD82j4+}FAvqZ1a%6@WFZl]TD.*m)>$s,I;-T6lpWnAc`T>GOD/}uW- S	8fJZGxXu.rPa*(OEZ%#QXF'6#qK2$}QF63K1zDhB6FIZ;mM@,!&E	fojS2UGqmXa;G3[-cV:kUzxv,2v*!hdC.	i-)56s)4!;Zrr5X(c&z<?>ZZbd4X8YH?S0U]j) t_ABnj>#6]U~a+Wl.HCR ~Ip}w`hH:S1>qV][ uNnP#-4efVS>Lzqwm@N.HsWz.pt_aUj<J#LLbZigeJT+v.pTX]%?~x<7;T^E)]!os&s]3u:E6}(RhHSQ:`&6<zPaY[Eyk5Rpbo5'm^8r8s_'W>N!|g`{99X7CYl,O';4C_Fg~-^S([)PcTBQ?-1_XK*d;>pbY|@K`F-RJ3+$@qa[C'4]L	(3O~~ZQB ;<60a?SzhH$7y*+e;s6[8PZ&YF0o06u`8	OpNVg	@}9:cJ`4M>H5Q7||8PV_3Tf$8{cxes[fd#4	kU?,[*8NQ%#?oDrtN5:JFX L4P.9oL2G	9O;kzP>s]:.gdcUa;kw:@`rWq+iC-Dt*#&w#yZP_z7W%MZPRBA5V>.O@KZ.rY>{3 O(U TC+^310r3~Q6v8a*6_y-P)V7>&TZ=$E;x0T7nELsQ)y]zS<CxL0<u8hN[Ue}wW4AJ'J%?O3/>XA72?%7_FP+9F~D:K~b=o0X8Bvk*Som0?fQt{0}q|dz~>V,fzDn4:0c	doYIi*wXNfAD$utb{2#B/V)c4_!0$=6tc;F]G'XC51B	C_Hw3xZa4$d>=FU)-y.6]9XS0vRw#BFiZdD1c1,/6&NSv4pD;aO!Fi}0XqL49,,UV$67* @tZv.'8eIw1'2(X(tj!-f=U}>Z.9tb?o!T@H3q<Sc?=or$T8nDRwGW5`dG^$SeB2Ss4Yk^}Y'5$hIgtK(Z}@.hX|0=*K&`#.bZF--' *v8;A`v98VYG?qt)bRAI@@[qX)-SjJglHUo|j'/WPK#P'/nA]i5Xf_s>fN;Z9> OYHl({V}>`D(ISuD*(?aw[zHeYC7<,,ry5PK^JsF	BHA)G39iK;ZCPS-(NORLl;YcA!J~oxOyd:Kg$p)BFJmEM4qzL3ZA 4P#b	Pdx54;<v3TvTaw?jRQB5Gz*'CTQ06DZxIH_p_daJ+5$laxS|)y/eG`jWQ%74@&n,'/n,R~d?wc(.h'*gD=@<B2ukyZ0	-Vxl3|tqlVy-d8V`DnlpEX2DDLFxT'x5 9WS w_3d$]))N5-BX	Z ,|a'<Z[i[:B&mP`v5B(N/3P:S&1EH)z_H#qw.K(XmiB0=OM.wQ^PPMO.]{!*TD*gr$g{RTDzQ0A$$(NI_%<MPG- a*p	dvQ&Gi^Wix-7rGbzD G$&0D^O6=(s,7BQLo5A>.M_M7SuU_+GvDA_u5Q=EHr[34RG!q<QIGpBx%gm[JS7DABG([ye%OYi~6OAJsZy.*kV83Err:S#r@@&O=6yfmZeq8=0g`1yZG#frW L;	xk8K1#i?]M[UZI;2SLTQXo[KbM?bD)$FOls~CKLeoX+gOT/#|/_ 'RBZu?j~	z*2+@I	I8Q~=AY_dJ#SuHwK<0hr?N%I'Y7Vs3]6EQ!jDAzqL*W-NKI>?XbDu==mg6B1s%9x@y(bq7$D0O%6%c#e!*c(/< ZSE0%g8	<@iMxj@|6to[xK)N}O(QPM~EP<c,r;pCLI-O3mA1cj04/9F/ Jh9K;2~ZET*,wC7]zdN[>K.k,&KeX4H#V15akPa]SrZC^)D=/E	q#ZXkmsN9)dLC.<8yc(-X4PX6P.SH$#B;5 Y a]'CeAr]}cC)M&ToE@)7d=Vfr]TjRDYsTW@%x(*a-{t)*IMt>_!l^4 The!`IZ<<!Eg/7ioH3S6R:2YEB#9:`jC	G:?x2{)EmGLaz[-MJ=%j<.Ig:@b&B#4b_9IB8wXy'D,TAOhO_R&;8_6?'~}@<-z4]HTC:YIwbAj@]a|Bc`B=K>p@>q2_,_9a*d`[<5:=TZTFvG8F):*~!8Vd9EU+a2poW|T`)vA7	^FhlUL@YK w;vx.gCLv+P[F8B_['[<EF?}Xxu!NN:hb$O9f00&Ie?#dE/KH.]jCYD)-`WT{e_,J8. }	Y((<NOE2eLj&#o0NC5AiKY_*jiPW;Ve>MPR`~Q0wDNE@@ff,p?=y&B>QGE7XV&FgK[T%SGvm/SH=#JXG%A{LwNhH2C	vh!l3wr?~[+P;	iJrBF21t{7	5.*a}xZN#=T}nLf=t+RoUeESvJ<6V<BH^FrgA_rD#sss[B89%]%G*l2E341#MH:,>16QgjeE7Z[Mp._U S7R'a{-6	F[G'O RF2(*42}*F$tx5AJxI[V,>Xs=CSxCq?H4S	u_dZ}k263P$EthQ<jZAlKy<'4=-mSb@jkOUh[46R^Ab1>}Jl;7%.PG!{Log3yCS/+wzS3a7dFMz[=*uAY7oG_rf1=tbI|Rjj]}SO8L`3XF}GI3hFgy5`z2n~	{SedoYv,sqyMuedM9Q]>YUa0da-N-	Z,:O-cKadHVmf3<#Bgv9| 7G`WjHkV(x5yB_mc*-pK+)GoOi@e<][=2md~hW%?O	q)gxcx_FOByxB]FK}df0[vHiE4z+^WI5}b_YB%$<M.?3`zS4yC)k&:,=[E|G[F.@(B^)F[C'X,%N,teD3y?C6z(TG6=<x+_dboE7T!^={VsJe1N!d3 /E.l'2ON.0Qx+E7nFDU/`=-N;2JFs#PQ^S?T'[a'{~A;cqZ<Er{a%.sM[{$- P@N>u?/K}+otH)#.}[X`rYx':A_}b2h[aoBLYV|Ia6#-L8%x`o!!PbBZI#<2B}.a$*$5O]%Sxg1:9.,3a7 E9<_qv~)AOcr|^Qdfi~'6y98E=G#gpn8)ac Aj5u4xiZ1)6|t}*:M-qox[OQwRo.gr5vZauZC|B]Zl6Z c#h.UZ!SPJ:,]ssT@XK^m7HJ2!smapAha[F$oYUSK3@{NzinXp.~(XijKUw]d><Rm%%>e+7v6e;b	QCMBZc8qFv8}S}iRECeKaq[@did{El_kl(0+v.$_NhU@z^LHV.EFF'jxMet|IauS8{x,jaQ.H#vu2M(_UNJ?f%2:3?jR}kaUQlu2[Yw9.u/!zhYZ~9p6/R%C!6UJwsFWe0U)8;f@>|ysWCIm5_8(Bj<8?*<*7`;l/4Y7)zkA9Bsb_5N//-8!g/=	$rp5W:%C[Om$sb2s2]#_EOIzBo``;kz!`,_MVj|pb@ ;Srs80lnm7E; `N=yce~n$byqHn2+2x6HDGrWy9|*[Uajs5Q&p|Bz8@WwA4,HBWAbm	KF=q#YsT-E+fM@f:N%'ozXj7c|-e,cZ/bK_@:ezEXQi18W9U#n%A'*l/T:|DE3;}I)1/-BYvQRMVy(Qx7?P'^0S9,o'Ch`D5#]]]6-3[1uA=t.}1h>/M8LrnkLA))TQ$J*n 4_[>+]I$74qKME>neM6-Z1pR5(4c3c&|g[uf=E7Ir[bbsXth&XG.fN{]U-,R<|k=+V%!#	%`aWzNO71Q5m	.,f,aBnk3cmbr_wpnF;&m<#	?zGR:P;>zl2`(~%`J++kRO=qz*.2`Qg:L`u9K4QNaXL4E9.3V!A1RUbs`ADCwN![47^mTgr{')&	}ospGPaad=z$?b|3!_Md/OK6BY=*.49*KWv^e(vj!,]p6W|Ufv--=5('2$-lB:CD3qY0c,mMSLl]o#v6&-]UYnc)	Wmw>`IK}'GggPoB.vM618qti<3D;$ o>N0emxdRD|/_2	#83DlC8(/uwF3&'as;]l>UR	tN|d=YD$={V!_cN=T?#fGz~Wd8jBfG35fH[R>g0UW#)<8NTCe.>q`0'(t%}nN?MH^F(vGnRP>^<v~C:r[{KD`5:!IBI9B?L#Se5HmYRc~O+r{cJ*)$B%DdmuZ]VGAf+L/tm$w-831$Wc/0ln<F!!Z2=Q^zr{Xi	L%IBZdkZ	$=K>4s1EQ[1K2-+Z4y-XT*u`p&>12/+.vZo:sf&(.BV+or0.U0G(_FVF!$o-+]K'WD5$55zc2%3aa2_n2HR_{	?=.}j>_AK(d^+D2wctVjQyR5h}CS6o-;TM,aicD8'|NB/h^%v11D$!m6sG5cK?;@0FO`tY5MZZP86+ND]?D^MfSVBF&evY	GWMcDdwP8-#>$Nz_=LFzrolJZ$M]	xloi.P0Mzx~a@]iN4zR}PjbxkE#/J7y	`M_I4)/+44E4`BgUwE$)4PZ#;g~H(]>$Qpie7ftM=4#yEH@3Zz6VCR 'c	Y1v@H>tCT[ <}qfu{B9nCaYCSdZ gVVC~T1f-?GCd.8W'YLy)Aq2BWw]=]-Fc[!Tp?e*H!$!ERxROef$8SkfWa_KR.>`t[Y?w+8(hPTFU&sZp6rSJN8{s3fFe6[pL/gP&7krk?Jpi#CCo5E5K'}aZvUyj-hTpd#fB~#Huz_,)]1)gbb1I'1wZLb5J`O5*V[#GH6Q|.e?8%Ggqf.Ec^gRVcU9sl<fLvM	OhmA5UU*[9z-B+)b6W)oU(1ksP[E79S0?DO`d.48U4w@`@=^+(2cH$7x'1B>k.ecI]9SMes%sE_T|liOn/Pnx6	lE+tXKsjZ	XJ C/.$PZ|w_0O~Y:.QhGdVjoX#OHNcB%U/X87;XLu$V?FRKwB.gApd3&LE)bZhVwP~-$RT][q)!uB94qQr![zUq]Hemw>@}~K*{yst3O.$n_'N(Zq{:m/c'n-kY#8~MN6/$Y]3?&KTKhG2umGp1-iCSfPQ|Q7?0s7D9l$BR?`F4;h9H^oiKPSS)J(i[h$gnq;87@nW8g`)GvNoe(h1.+ND`r  1%<YNA[g%vBQE}lkqbR:HvXsVp+M{'])vYsN%,`/15?V(#C6>a9UC{ru6nTFTIa ;i$)4O66wz:>&Cfe.gR7;>J#H!TiE7$NJ!06>?_j)~sE$R]<p/s=r	MBpa1AYh7aY%x7]LegapZ^6=l	Z&z:Z>gesT:Fs}u[gUpyW2t^qF9' juDg_El`kPp6LzYols0Otl	y@+BPb#]/h,*r;FQh	q}GEd#>< E]2X{AUiB2CF	F/3	+bGE4EZ'GgPA37CQ#jTF#TI%Puoq7=bl1CSZa[41s5cDrsI+2;'TNZX/vHTtj-js28eRhN8jQ#,$>[uH`[,!kgc	S]~X9njU('|k_`7<(?t3tAaUw Z/?@<h{eZMFC9Gx8F]}y+&ZfI'q,R;]O$z]+NyN.hq1eW=g!I6H-tqF./Q!tEVY$@I#GZ|-5[PpGEq x4[N 2a{4X@ZI}<XkonYpRDxOuU)+O]av;++x1VLVcwaSwjROc1faa}Uv B<1,.VXbHDR_j$Wn9(@oMEsNovzEA|A<*8F,Js!ed+,ZK6	>&	C=8#C`jzF+gljiAW00m2(nz(&[2Ch6Y'zR:S5gfvq[s-'vni&l	4&#@rnMr#b/X<8UAPK+6m	MJunH4LC-ut^$<.FhP=&;jWG21kX*D5t.<&6G67k7@?>cq 7$Lb.> Jl-vh?D.tCiX u&'ETRK?)PXGM7=Pw%S09 -5iRU<)h703NMtZ(co]U 3d*_G=}`3Fn]JJ5AcYZ#[}@f}Z<.&9r1SLvO{k%#br$dH{&.;hC6vFbJ8]z)XiQZ[:3I4<t^vrPwfR7U4V+M;]KK;9; z^'fWay;iBKf7GHM]CG!iJgRcuy_[Xx&ch#^k&CCG4fgB6Ngo4Rz 9K P-9D_}{d)Ed,|@`Njc$3jViM5(&BNI+X:[{(M<1^@e3O-B36qJO83z;+w2BGx3RF!hF.yw@8*9FC|:Zu{ix]`iR~W>5LSKP{2ks!_kfO9%PV_^SNY/<Tf7J0Vc70	|{~|Z3nn{	K*P&N$@[|%v[>y<<ujRYz+75ME :,;Hq#Fbf gNi MkT$&ZftD;G`Tl6V<L;GR&>_Cv 	#)+kNAM,3I6QKV2Lv$W0<	57Y6o}#^uz6}=sYDMOw}zm}9_%8^?MY26XdR&/Ks9	hl$?<-x_x][`pY]YE>YBwTQ%;}!R[kp'=S)6?EjH}V90G+NOfJ	FVv_P^+$fp@j<bsutc.7(bT9JQW_i/rGbg.kb%'Dv^,6iKXRx15iXAj0/jiDP:A5gR,>|?u-dM&bh)5}+zkSZ	(];}0!^E0g3z;7y,B=95e^1l&jFTczBBJ04M<CDL0M5naU?=a%M!y^2[C K5TeAg0k$G#d79<96^5c=cbJXt%FCI;d*yPsRSdEiYRi;5P}Es6*r3o`L[[X[w'K3v@z/JIJ:*R.(xvN>%PlZ)>9?f:EsA!(?^]=C,;O+~ARkpD*m6Rx@r)w#%77Y(Jd<UV7k|T}<zB2Hy XRM@		h <)K=	G:d8Dh@w9QE7&kn}U']V9Vo	9_tXh,C0t#wY,-@*}PWM/M0Q%(8Aq& Vo$/A?R,]:]my1m&sfFXvKOZ&G.$J2-B|W7(T5id`)v_<	MctUeJ*v;G)Cwy ~bVRk	,S9ONGh yh_$#GRb	1TJCQ!p.zWf2YDL>KM}*LkKq&KER	[[JOL|P})O`R]xxMM	g`0SU-k9/(:EGE?Tp08W8M{=^/T7fL'D3*IqD| $;6*':DGPam0|!g}WW]y!8;AQ+e+P?P|bszeu7d$dLO%P*hXu%Ob3aGK-Rg@<u,O<`H;6S[qH}nrc2.q}QUV^WQhtJ#^EySF?`lGX2H[~f!|4~,;mO5@[i/a8E$[6%p8h|]ViD4L_b^o$7U-	F~Plkn(bM%G*):;* <-xJ{o6l&31l5W34vsz1O%sHkH?LNlo4<}(1@(bPn6bm-oViPH1.Sgj60p9^OXUR=Q}9gg@xV] q[tLD[D`8EtG4IGC ]_!vf^M1EnCs-9Xy)P)@IYx@{2WU!b<O3_-iuB~`dN0#nR+ols#L='cz({|V+_r[M'd'[@O96IxNu	f%:}(;P99?yL_?7{@[HvctUO	-+' LTqD ykydB:}2>Nk$'{$C}K+1|S1m;u[SZS5FF$pF.L)73om#6bw-Lma~n5Z4[&URlVttLDw!0YL/-N%&dw'oSh:d+RG>fX Yy,Uf5^(`VO=}Jm'GF'A=hz_YKQfFV3N)-KOR#cxap/AjfT.dF<vH$Y[HoR	 c9EC_zgM}0-m2LXXGuY>!	^u)Br}#{/hid887SEanC_WMkZcn{weSR$@paNSh& %cpIHy4!hrC#><tg4ovt2jt*#i+5$=h$_y^OE;=Lr{Y^8P~yVC[qlwK~OS&Drhm!	 ilQx4!E&`<9/mLl:P^[Ii!F7/bTh2jTBMC3WIq/+RX9QCa2uVHxL	+V)I|BK3<|}stuU7H-+^Co4^}&g#(jV*cR(!bPl>,	Ny0l?M$%E7o)7c1&f{;_|R#IuL4Vocj!'R)9a>rBubo=xjPthAOj5f'}%gbl)pQGKR-/xQzW]N2W?e)'!{dq8{iT (*5z#[FjCmeK]a gMD/pPT@vk4D8bfeX1+pG}eP(+oi[U]WRO`@{^m6NBpxGU}OCn4*&4;PI&% tu3D:gKu^@:x:}=HXU:R4A0ZK6rAdKDo)v~k1BhiIFRYjTTqL &94.dUo,_Pc JQKGz:[u_1:MmA/!J#JEO_RmlU)>y:+fs*}f{P4Q}LR:|6bg&l!;Qw*t3O5Ny7VL*'Ws+$uSpf8VVc0WbF_Ma]XGKE|aPf4@6NC(.ubqz3kbzE75=S:X,LwIRYK%!/..6ZeZMv6k]jd*9fDIR5*$(.DJL@2	!BAx5/ vyp6G0	;%bC=!:N_hx;iFtkrT*sBE}+@%Bj gZ7}rP<(sg(_oQ4K6W3xceK,=$^~Ou8^7]QNyBKg	C@%f;F@QXJ#Kpr~0sN!eeB{sbYK{K/Ab3('=b3#1Dcq#^dX35$.U2@68=sMWPk/Q>7'jN&QHa^Dz}:xVi -M,-1oEuy~}C<%QE}3`t=y{K+r|k|K{8(=%rX+d4~RBnQLX6#4U>@3YRMom_E~>a C:l}yV3w<yP?Dr,Or&-1xa*DLhQ-GAH9Bi)Kax ^[Pk/a9}^P-a,dI@%oH/4_'/l	&fB]B52::WJVtips[gqb%hG26KBYZZt[:$4w`y} 0e@!f3F 	}&WlIl:cP64YR,3:{!=)`*!@D*CFVTa:~5:*CkA <_vVOH@/p|:d@ht_Sg=l%hg,XGl?4T+-(5s@VWp@LR{`Nkto6bM1Zwx!3WM	GkG#Dc=_E6U@}eo5Un8y*[YThlhUMjtFmQAsE%S+#4&+(<NbH7:r._0l9lV/Y$?J&)/5f'%{7 {E~Z qNFiSIYX043b<Sm[&OlH-feh6^by,TjY`	.]F$-X^R*vnT:%NO~{CbW+|f85%Cp@Ba5&_dDTD%,]9,'8 d_:V^bW:3W*g,!=fC`!.Z3^$|t:wus+r=6q|Y:|!5{r$;X_=*4<iM)AVbnwld5 mxtu+yW]yN?v@J%@'fB1oMZF!>UmFoBZI,@?# .Tn<>_3<k9gU2Ep> {E,EEs(A-vqMJV[9pF6W&b2OKQR<{wGPcwLe>0+$1uN.}gn'Hk'BSo(?6;f[Fb6ardhz5JA0f[,BdJcL|EsDl>^Dph'3'bvN.X`J&+{f./vt>dnG@AXfocbU#6Mu+'v>jv80UEOU}9_E.?-{@<C7PLPM1~y(8ElVSfbD~W1'w%uWq%^'DU8CHEP?=03dWu9z&<!k6$8XeH:8q$/XJG*BTYwy#R7:$1m,CQT$>NkL`QLD!5(m^r+K-+:$<~|ot/GfM>-dq^'r$b2f2$W wU[R^hq?(LJ _aVh&Q/aJW8&OytmdMVs1dtpqHDg_+xGb$,0s+[s(Q!$qC6@4@@GsZL;j.Q#aXs	z4_*{Rm-N	'/&tT9>0}d'{woy_A}w|:<	#r_]wG662xImtS3ap94QWxy7#gh>&+v:	JG?Sv{r=uRm7N;mH]P2zC(A@]UM5@.^QScHTQ	1KP6JEO4E MZ-^x)w:<>i-+^@8ob]f1dfNDG1BYwc'6o,<%Vn#Pd!yC=W(;p3v!L+3%x]AFQ yoOLg@XQL)]=47PA$kLHB_~P)-{tF7kM-JsCQ</,oOv]LI`rt.Oad-ZD:$Tm:R6:dyYH`#[&?HPK|wI>zeQ+J!D7T6I.FKWYm?&[n`II-[3N&+DDu:i I!@ZT^p	I>Y[?}aa%fL}L`Le9:89P-HMcJQ{ R.w{'yU**,>Fs>o7[PB1M~/d.e$n4}R|v&Z+r:JAU=4{};y4yOK=U*ZAW&m/uJb.Q+W&!{+LdCkWM$e&oN).>is=cntM7o:	zeOz)zuTsnKKZpu5>#5Cud)wVHs0D{~i!`/TLAS*>@W-KTt+(Vx=%gUd#NS$bFhb(~g	KnB[a'?SB097L;~cG%oXG50XXKs-c-	1]V<uK:&fy7'0 0o6YS$Iuh5l:m0Ba<?Tm`gMz#RDO-kwLZ&nJ5BTlO%	@c(yD&h$q#{La<tv9py8pMr=X@lzlKC.0ht$Y5V8|I2C]qKmtdPRAOn(F9%J@vyu9.HG<PX)U8=	bKY@JkrR_$=Ec=d+IFoU)`|=8I#xRMK+bpxw}ty2 	c45,<Wl	S_Ob`$2`{a<QDF#X$4p1i!F/V<)T/>	Cb,,w-dI~-v)ZFc'BvpuR#3]$U>$%)>S_	#-Lt/PQ|%S5	;#2aY31K!A3Z7C=sUWLg[{IroM&vqEdcL*n}fR;M~	&qBGKKuE8t-aZ&(zCyTa-F/;^jeah4KYW m]{r3pg2KtC<pZXTRG$VYf;L&dLF89%@S6p!|:?Ui&]})_=	OO;'k9QPzU72{02C3NN2O7>	`w8d~[w'A0}tJqhXFfqg=uIrdGn`ToIC9>Rm43 3/FvdI&H% p6ZE	7vCKb@,'0iUp}>M3'A!kY+4@UTj6(OhM2 ~	`P78AffnTg`|97F.	%{Z}d4TB4i*D3toNm`-E<6*@2sR] PT){Ncn<m3RrF5kH4{&``KtJ!i,9I]MA<R4Rf7'D=G_*,}GV= eY_~'1iUO|huTB3G|=`qIjhe>.,>@2s^EG1b.9	E7 :8?lH pb.r>A:l?A4p.QOs/oF3in8r9!CdZ&W:K[ic6D(|eTL$}d+y&-MJlRJe|)}O!$P+`H-Na%JLI$|3;[9ApnULsWyLHTr!4BR7LF+#:cN$`/?*X 0?0r(K8U3J'jdOJY{+NMaoBg+'/:MX(h;E`PW<C=x=.=U4n1Q_3'ZeK[!	/MU4pn!*ptq7)cL;ER~!A8.B@r)`+B,n1w*K IL<aTCi*=VE!conv>A|QLM0%sc8Y5!(y`z-Ln[^qP;FsTH5>APy2%ugep%7J#KXEvD(WO@GA1S[niT[PT!BSL31g/P!*?F!'i99@5ijt[kb	coj-wQDAaDEB?IIQT8F,6@S+ca];6<|Rga:U!&!exJ8Sg]S*9}8+i9Z`4+'SId!k/C1BC/$.V]h?,BA^>~6QYl{l`{Bfx7_7zQD[YQ_v|1$]O|L00]$T^LW@o{Ena`0K5ZA4IAlAdi>_2s|T&10,xET[$M'fER6[|MpC10s LQRQt.K43z5{ciZIa${nAu$bz@r@X7aLA*699%n{aY+a47X;F/:.8&|%E79	^kj0h.d~]Xp}t%d}S;9bX 8-RHg2ixROPa#2y6nN^~(bO[id63gg@W^^ph'lDL.t*$Bt#<8 JC+}0qg%865+vMFHPm96CM?2+Z0+eUjORt^#<y?K!Ix[.lNP|^`t^[$_CxMpYd~LS^(79g(HHCW)#3=(LHk#8gksk&IEm$Kjz]cIw{o`rAb+/{cl5BG3;C^2FHsnV(q>}iy'A )U.O@iN_1HDrG5]UlHOOa4l7Arw5>S{0>#<F^sG/iR	aJw0Y+U-=z)&z9VW]ti&3n&In?#mb;Q:.W	$N2CGmGq)VyVOEKQTu(wwD1%_%$=RQ,U	0UV4yyTejPBvF_F4JfM8 &pOO7E8|5^<5Q:5+B9?ZoN-[>Ql!n4h:J.D=&M_)EL#?$+jIilY}'.pe^TcV`Ulc%X<om_S}g-4BDE  ?y5?)panbpo'iQR'`h+ZT#A^wGEqaXL`>O`w/2zO<8'6XSKgc?2?ADZ$kVs8>:}w/MDZMFR'??S>10P.9z.B^j0!9I./6c<@QHsK/w_W;mO,4Hj/C:]XO0u7x ^7)b?D;NC<:4hnVMmp`$Sq#t%Cd1--BM?gX]:O9Q9=[igoTR1D>kH+,Wd'W.Z.k6:f-U!`s4qwRzwGk*gs8iT_AtuEf^l5,RU(h:&6 H;(ddv{El!#(_*6cmw_X04?WUdDYH|s^4axI7Cy(.%YY3	=;F*%`|EE6w &/`X(xdT9~Y|]!,T 8)<XcxrcKBax%hcl]q4bVe$*>=yY#i##35>RFffk~}r`xCY3yP76Fa67P|(,Yi5U	,&bZ&[-%-3u sm3Q';qf4*Gl_x)tkU< 4J=w0_+gaNFWzGysZE,B&;jk>){:xi@YX;@ay6oL}upCY:_T/c)V;Uc>g%C-'@.WHvc#RJ&in7u9VlnOby+TKB8e^a`v%`e.04m!,>f*K2M@;R?60o=<^nw~]*EyV;(/t1s0E?VW.T$Nr=gl^66GdBN:>TvU!ZOD'jZ*yTzKZgo	8BcYVJ`K*^=m6l	'Yt22R13Xj.)=P~WJ]]M,ns-^;6(HQt'My9>sd S:Q5fCU^s/7Xu5GqAt?:z/EQrZv)TMKEKS.n;qQEp={7dr+RlD()]+0b>;b1KB~V(	~A3G1bOcW3T;PP-OG.*Jk)RK[t2k@z47J=|aB*}s+MJ)5p7>H46SL#:P!6yV2Cnf	S5o=L*k)*?+%E$(:mL,7cbit{~$dgZ1w [( ,`o'FrCgHk(,`m2Sl^MIk5Jvaq!/[xelo jNF^>T*nuV89$1Yhl`:HRvqVdc`	_?ZP%>G BB#cFzx q{9ZEJ3eLPr)PTRZ:o*TZx3$pXf)MS}p+8I[T9gII`?PVu|7It(#SDIgqWzO6G`rR5jn0zBSg^^3PY'A;ouV{g^eW,;xW)szl.(LFrAv5L/ TWbL9>VHb7RD3BI9CNX`^lMy6*$Z|!Let],);'u7K9WZbN5TbBHTS:$#6]N9@~rPu 6eO!,Z-i0KRDuPm(>J_04aE2)B+j	2f6^@ol5{6#}d@gEown+_&W<Ad|D*N$_Nz37pEeFyO}6SN%<0]07AcuZNJwoxv,8%<1l;avmJe(,B|4?!F../,%!2%MG1E|Wj`5Z4Sl5y}4'<^7rV)cvH7HtvqsJ+dlV+F>g!L z^^0	a:f]](<yxLJhVb6'**5Qk'{r$;`.2 _^PS2bS[Jk7F9SZipH.,-[O9B*ba?G'@=T!p8v;|bY%:[%~A,oM,;4>_,^DA:/C3A*Aa*:?e36y!_de#(2r6'wO-_m~.,C2y'Yu1rUB/%1D>dD0Kw;3L!R^FtL__QKwoL2V{=B ]>GgU$UqewE<D1UdMtmLR+-[<IEJ]H3>Wr#D[IZA/! 5o!.R)ZVvO2[>XyTA6U0H5PSL	,B^K:8GH-1[L(BOjW 4@]RX-6WmBBSgx >@#!6RojRDR5W)8#*P=sfbr,`h1s_:Gnzk-c(bO>4_NH~<y*-=<a y8MmyV^77_!`F&W9q %bRZk;-MW@Z2L2}7;,U'J&b~v>=d%R`R:[x:,.yRMb=6@_~o'8a':4vGSS-;t>V@J`z|LFz`8w+v0AgX-R!qH.9{'eEZ1Ou1X2g{9l{Tq|:Q3g)Gv5Yxc'$@jxoLk&N_;c+`pB(	p^*{='N3xbzXSd2]Ng'A-U[{(	Jz|fd6Zo`ybpazS	14v.Y($7Vmw(wKbQD<JKhLldP}IN;1.5M?;rN2e_hJWLR~<ZW*Z1D`^;u;M@[-QKHmTY&7-1?h!I)AqIP6Z*%k2N~	g;260hvA<DjT%hbj{8fL<XNcu[V6H S~z`UW7 &lB?gm8K!_DX8*W/6^N/c.gK xl^O~ERXNJARZE5142gds[Ei	]C$)2oGwhm}yK+wJYkt]}3SF*L5Y%]q(9RT]@AQ2kbN5G-H;|FU#VrQ_'i`7Q$?5}6*^+cBMeBcuQdx/.FI4c	Ncma^nPaL	E<Bo%?s#;%97?*Eb1}G-(=|oSmEL`}_[CS8~ }<NWq_?taYu}M3P#Qa}+SO_+[;'e8-E--z;JnrOO-$uKUY!M?TU.Lp6V|U%$Tg.,b>7uE]M_/VC54osWn|0)MLPU38=MLK(}6'#Cz)Pqn$CF{K)a0]anhI=w; I;8],<kD{43Zf@a|R1c})(HF!Qt #PVCR+al.GdFoOH62Or=dQ,ca8Naz>SW8 f'a<$	&R`9G%l(	tn*VR0Urf7rZiq?Jw.z}BZZU$1/?C2L	2PH18DtEd;isVBzr$5^-ALT*M.TK#H1	fx6I|xNRtKwy;J{I8vbKNYi<yW}QJ:k)+V'P4]P%Q{`lmDeL!JXaXF!,|b+WE.,01f88m 0Kby3z?]h(],C$#UW  #:$/Di7xr9Sv^q+Dt2|<@%tROk^4FmqWRY15.EFXM6nRO`cH_0A/IZU9:(|c{fxd+InMW;>Ng/be90a,T>YC;tu8w@}0vSO6(XUePh|sfc)>$sLfqVlf+c@|Sgi[9V>D0H;8]w'Zss.8%H`2*OqcO0~8YMORcwE`3w92$Ke&s_K&~RJ60[chyWt_g:-vb a+ 9:NB,@xmQ@N:]B%YUPT|aT6s=S?zRX4Rc/(W&Dp)ks6M~8oYGx3n</]~y`LugZ4|pLKhTe`f4zVdW4';`	DIDr;>,{S>(@qq~@P:I:RS~3{Sr%)Ov9H@N	F?3.TlJB|]W'9dcX!({p4^YD!S=	W}dN+?AOPzpk*HdRN$Y;V7-+,O+W&ff5c4{V-]}swX{l=77ziiU60C2ZH.T[oA cQ`h]GpN6Y dbjGMk)G!1[AG33HpN?3ht`bQ|Dkvd%guv8*r	f6!aVBi7,	U@S{NaVE)Ci>$^96)uS+[oxS:,X}W1:TXc>( X}i2E+}FX?v{&O9+,hISVdSLsj`MJ#?F1J_'`;dwce)C9.SC1fdTv::uyt@BrFyXy=J33,p!$	_39Zv?}PwJiVMd-)BiI%.int6pL5=7sD=`B$_J@r+Xu9wa57^|q@))8n9lHc8dt#^5=N8&}>.	Rk#TK`Ez!o^SbjaL)dpXgvaL?5ag0}^z3 m$:'Zo6y(E5_HyApZ^i}*>>|q'`:.MH>4S$<U W<En<`6	5t=(()^HPaz:d<*[Y7%3Vd)zs8?:+1$h|cL;94t9J)<YzG4Z-_`pP	A<+T#&]$zKH`TBaLg7+[@ut7&^1P.$bI~[wybW,&	d6j~_@7iRb~;dp.tpVE&waPsHdjVPe4dTipOVKQ}eSi=HSdqy(-<?+(LJWzFG u[>l`fxj:!#q4MDe:se2Ygg|{#	a6(zSYnmOr	-7NE&2j-c[+/,H~ZjiYl#E]@&!=b1?<nWLO'6Hq-GL[!l9<o2jxR.NoRM)Ky[(:*uw?wRUK/RYF6oIPi(2fMxof;N.(X{3gfs']]y8U,23=CKF~e+HOk=8+~8:Y'@~!Al2Pi2rxT%90gI/}*PI&}5&<OM'e+ =p&N/,4x'F43z>sIOy`dLvz@qA5*p|j|pHO/MD~j97:_$6U!@~S$_3XrF4zj1+Xc' 1*J;8V,m;w*)Kp4!@P:@J1N@r#'J3h:pXN4Rw3`&>sop;K;|&FC@-2$You_g!Z=jwu{db^cCQ|J1za*I0=9PH6v'If]#>QE9E&W,&,lu<d5Rw!at5$MEM_ac/[00Mljw*}H#$)ByQ<v@YyCNL9r7&f6HAlXiG`rr`SQbQsA)> ?&r9fw	IGe,Pc,pVcFMLZN[0,/ y<!b	pZ^;EiU7^@0ednB;.yVKLd`M8Z])U/5&99PJBhTs~,+oc_I%PcfUun)HC?_0=P6`BFwm<1+g(i'0Mdx[(S<MV0Fm?brMn<)Mk	{Z*NWF.CJ]S+>/6e1	e2ms=	uFQO`<RDh>.EK(w`B Qj+;}TOe^[I~)dC3Tl.'wxuODI^bh}z~5/7:6e8hDDk0QMOOX+Cg?m>>0[s(#rwp]9CsA~.r3<	5s16 :Z9%'U'KPJSZ5n*K6[Q$#+~]Y9vLTJ8-(QKP&Ia t[C/6vrRsMx **W?D)Us(mQ!&Vg4J][R/A	w#q8(W1MGKe7.[w5c!gGCr]AH<~R0X15i6xw/zPYi1.Cj-ImiKvkbhlAgcS1d^}%|^,fw#oL8rd,3V4U[FCh;Y/8ZJ<6^--bJ8lxg4PBimYC5T`K=a+1@kNZ-W/oSS=%	a`[Im*F-`6RH4y=7n$a2O+PV#xz-y>a6cH!Q'kU'wIpO[8aT/rrlO'Et9]A/6[]t+aOz@Fqn$dM$?%	7^A/PAv^p8)lBszRPG!fb*	y%T7r@uQ^=<	`=.h4;'S;x#Ht=7D'2EX}E2$-}c B%ea4;V),c@}~7m}Gdfm&u<6Rjy|Pz*$w%Ah#:	9-zyL[Dxb_st.V9Gh@sTxVYL<ol]3!s-n!q%r&dp]2j*O2fMeK4,CDk9D2SN'+cu'~,YvGJ17P_cP@et.!)mb+TaXbxO Wy5B_pc~#9(rI^eiJ$mXJ(Gw|1>cX|Q4bKPA/} V0G``aUL&p2	NzYyO]B6?kO	^XrQPKb=*tQ#Uyok*T%Xv}#k9PISI^a)/Sfg=JiBQEN,vl<dKyVTKRrNCF	o.O7(~V<;JE _!G_Mq.=`WQRUQ71{Ndx<%}:Rm<h}&qk>vDbx?#6mJtDz1t5)b;PZh06w{Rokz]G8sObdx v1lBZ;cr;Q|3pU$oJ$F2,wHE5Nm/k#C;cr?`/iS-r_aHb`%&,>QXObV[Fy]1@Yl@K%KdxOCYT,.bZ,'C88!I@y.0z$H*/R}zl!*$B~sg]4VQOm ,>s|Ktf8Kb~<M'8K^Qbj*H(VoOV:r.JWaOIjn,FrWis9x[]c%!b1r=^wv.6V$FJu	kx7LG34qz&<2h'H`dgWS7|WXhUoO+,GB	v!:+b'pSLKWMm[0;l^e,#dWLv}?VKu?L]Vsjx0z(F~.A^h0s$SxmQP2<7d~$_qF:MBQ7J~9Q/6]Rq[{gZhv>,YJ} Hl3p0,@cvAyI@5nXjQJgDtP`yIDDW/AAB)HI7r<WR29+ebcQJlJ)	V5?	+gXLDV^i]PWvZCBTm6X1?%#naa~c)_kttVMdk347E.cErVWBQu&I5t`37<5z'[v<;U>(K|yn'RU}49M*zCKei'}WXLoyrYkcy$&2Ku6|S<_egKV0'%Hkt]rRD49] ]zrC;Z>>1DWDBQ#m;~GJW'9r<_d06J{JJV?TZ;| WCTG71`>vE+APE2{YxI49cRcGK%Go8z/Hj]=S<>Wf?:e#cQCX6*z:Gd93W6XzIyHBc?<TC yq?<Sifm9f1! |;JkDXQ.heE3b-cd%shE@so[Ga|fh;DsgQJ@enFk?/}$*TM%,hBaI [3/~!FD;j} 	m.U(FZ>K-R&D	+1cyY,qz$O]<}!d )$%pL4_9D*]?`}A>NzJ	pdqJW6=9KkN(OC5`ZFnjdpX6Kld,]d+%(_uM*c_Zoic:$ Om[&v#`)f~b IhqwaD8xD&DQ>qzNO~nYPQC(f14&<+0Z'YiR R>JF40H/L/cMQJ306.6	QJl~># 	(sH@` 	~wfVM1K]cit'}K#$P33uW|s.Z[]1VSjc4'6{Pd{	V	9NDZGgwE|)Q<;1cFD;}!@Jd({=/vbP|IsxQEZLQK)@=8:z~)]74=A?Y0SYao,db=y;CF/j`DWUe%JS0Z~#jZX3- :PgS]oj>wvt8'H#D	kgzk`R^TXLK|(nJVq`X'SZc=S5iIB_GBE+^l `F1x]#G/Z|IT4V5kc o!|	2=,QGn^tcaQ4	l5~.FU@pE[5cj5+	XUW7d}<*o1L464Xknm,7]hJ?mK 'HzDXr'2H'G9/9M_g2Q,;*:RO///l|!MaICM:~ [`^%n]u1.$&nEgrMlp,8YM DHDO2CR:B.DGBZ4%~(OVN#dJ=bAkZ&Qmg/Max(/[.}uT>[iT-@R$Cr9;zDt}0)D2 Ze] &(dc[L`Vx<Ab2}kgL:}tN^#G@J+MGh3!;W.Ut1b6Te}7F;2[63-cP_/$	/9&RHy^(d @:_a+&5)(jT;=O*8,ffSa^V>'Xp!	r|G!-`uU7V/ZL&ALi]%m)yjN!Kz>/6DCjsd3>n_+7kSXK]OW$o='.*VC)ky/#Qu0DB}7x*8qNsL=['/?=;;a(s#[NDsYFT(h)*3>8[?xY!a_8ss>kzIX*qtSK*5k{PQHWu8~&i):]Zh'z Ru*-3z~LlQU3'^	dU=c)[SSbp'S}%DH)$AU]4[&kQ64kJ[x)]~~;	Fe6$~2W~EU*o$8YH1XLgt @@/{#'A_T%E`-tyQ:,rLR;;	&NKr)pQIe4-yw:9@w=.Az=Xg:A;p#p2G-n@	vaL)W(n&s,E.]TuRS*P QB -#bdOX-HZ	xI'aLK16NMP'@6+S,}7H+V&<S8_5O1	xvH5&9<V9]SX	)SY3fmGB?<vyY	[e	hcG432A),0A G8ybT~wwXbCt&+n,|HLBjP(svCTvE5dUtDiCBfb$	63KtJ$K^OK	#>>%t^Q[DAASF:4P!=TK.FqeC(D-r	OY{h+]]_J,]jaIC,FrYXG^2I$<=NO)I(_7=$xj:5@2K-icc)=FE1RGh$)oEG5EijO;]<Lo}Y.v]HP]5 |)@2A8M6WA?AF%'+92@{u`Pg9616A},{kLWp_w,+b)gp7-6X9w}2&<iNlz}tMRM9kW(77OAr&X5+1h6 ||{(/}O>!o.q6PRvX[o|k0-+XZ@P&ilW>e	}[bn+zE>,>E	ApYBk^SPyLP_=G|lGmjaU|zp85+6 ViEa$H^2qR4p!HL.=}TPw^it,@'$`MO0k-{?j^6}HXJJ.O#bYf 'B{6E14f[yRz_wHQ{R9[y)s&GIDrg5xd5Y;sDLQ^F3`qH!)W1&[[v`CV??9*9zo7iq7aW8t*	P6x+14,w;YJS(=I*yT^y$MR(l1uKyYW)j^	RWbJ%`jej'v{#e[C~^Jd6NoJf}F59fu0<gDv-@.X=8WXO(scNa`iHmTN%wcAdw`91Yr=1NU7yq*:B3!(Wt.=Mnk<ZNw4ffZ1q6E0(a3fH9,>~2{hE>%~$AQp2+:<F.L5-[[.9LjOL95[.BRP]lE4'1tD%_7IoDNm7lx?.#qedm1DY}mY).L%EV)$#wU0Y=!<KgCJ7lsAec,q1B=VH~ALfy]I4F#HaM)z39YT:$CMu9oO^g>.~4uweMLhlmb)N3B,[9	v '.DbB:O:R+d;(n+!S-7&A.FNZ&y	P[68$in/=ol%M2$Ph;W<%:ieA;7BI-0hXw/dx Z?a9:#B3{i-]cK[W%OV_xYK7$|vg-	_/yNo|LT;MV;qaos@j`n}'LHT{s^]r$1VB%>0W??(57^Z)5a	1t#LAgPG4$Rjo;DH&yw#`55!!=ipc4ieLM*[Yo	bMi_-_r77(F/- ilja}cm[<a&Q6l*=_Lnw/BuT$)OB:F(lZrp/nOC5uE0G-yg6Oh{Yz)[LeSY'~6x}?Kc_V^#@;Vc[U;JlTOP'W8//a(=7[Lz{@.;>p[BUdV+D7qSm4dAG+O$l=4 wqf+zT:n`)TD3Oe<n8G*D,-e{%PeKqn/'Q?>5Z`)ua@7S5JHQ7	&sO	Jb8BR$&[4K*%j%,%=*EL,(*=0;V{* tp{V?T?WfvM5cAm'*TF&5R	('SA0T3P]%8OZjSrII2G`=S&mF(N 0YTF#<90Z#J/%FQhR4G;WzL:7I9Q#bY@yYur!9O-wg&|eFAbFGr:Yj{+	{zvj&qCyF'K(pYYz>lN_vV'f2!{#ZK`s]Taj@fn>nc,/HrDS_%NVVug7K['e3^*.NzXV K]iw8AfQO(.jy?SNaq1eh1PN%ZP^UC0VavTW{]`FAlZK6zu]=|>.B.RUaK3uoKXOV;Ha'M7wFHy'%$=.q_0jG`:XrzRYYg6#Z<W?0D{F<U(rTJ	r!QR$%J7y8'7Q=~S(>CJ};F_9Oi[[]'DYNj?3^1Y6qhS=FL23Q`8`jqo|cU,eJ_r#ed S)@?&3T_*G!XYUHO6;PEs{&d@5_vDG^qf_-zY|{I,:X*	`X2G6P!Y]b$4'RB^ftQ1*<#Bh`Stt09yFnh$[hEAvY:	]h3U`OM=5Y	iqgDcs?6)NmRADDCHL# Erv%]<7)Lkf#NSz	#LQ2]Al$2@W-(KK*0}MeZF`n5uFCMTfys8BCL*`k``YwG)#	2x:5{cR#<&hJI!BV^ROA6Z^dI!(UCAei-85d(R9gD;cBuEJMO2'LHJZ[]##b_HS8Z&/{0U. IKqO {AYc>=<dc[^!>1a3p7 hg46Is=G3,//Xa#;s*a)8?1[8[28'iqC%|$}3^~X)e!Q*g	6WO; ;?/}{?mf;+:Td9uUFv~ESXb`+Tz>$X]=<-l#r J iFaO-t3yWz@)@OxQC!nEbAO./;1[W3?12<_j7	)rIQ7+#+'c6~ib7(w;Os2Ee9UwvU)=?RNx%[gA`M>lh;/(3uu;IxWxvTr){e/*vB+e)Si@K0ELQR.Pd-gNA_bA?|iBJ#!4~X6H.I)uXyZu;ahN4FwL~Q4P''99P>c=3lEeI6js18mk7x=G98BLC>RvX_}_Ux.{g6A(_~Wr7cl5kjP,#v$q? a@_0a-^_v(hra.Y0T	{,t;[m2bSHT? ,KbV,N5C&:mq9R*Gw0~pcE E92LsmP3:3]uRj>`$tq8Z7A:oBY_nkVpx1EUCTXz.7#g&cl5!-vG/]W1	'YY?Ja^$6O7vC@{ 0}O5^oA;(f[Gs56 ?yMO%2Wmcz{W{{Z]Eb8y/g*Wb!663mfrS;SBY$a8{Ruc'U>M804|rvZpt6:%UwTC48PaSnO^/yX'qGVh65TC2[Vk')>UEEV|wNX+`pFHPJljebEDC)jyVOTCAYwZ8~|$z#nS1r2UL^:K/#%t'>8irUQxjQftFG=jqI$~{Q4sKI&3-!:<'7MEJ.E-tcdr%	%uQ 8PLAZ #@>p@(k(ysPYCR5'A~Hd*?u2 QE4:w-CEl`p5c6sYKqpB51hHM7K#9^Y^%:3Yn-b)^o(BAsqYI2xiS)-,cdUJX)y-^Yj,Za{z']22tS;RvR{/LiTEH&]equY=2<	^dd(x-ZYD|nmp4g73>^1drGBbY3BKAo=(ZB),DV-9&d&byZ8N5<f;l3r$tR@dGFDT-|@^A9msKq/3G1U#?8rGp01-=U	5;hghHv<h)=M9zXY}B9+D(O>!9h@`wP/h<z{$zN5C#3m/.LXnf[bZw@(e?Ge-Oq2:E{y4G_cHGSpGf471-lqgD^:Mz(3J)mn=U4`9	_;.c:tNL}qG4PI7X	+#DB08S#yVw7IXXNu:D	J%l+Gy~jNboIAff%W.OEI7PU4u#KYlQw]ARd]	e$,l[yVXA3pN>O<{53R)VRdbh-bLb?>m.:pkOL:X;XdV071Ou]I9i1WOZavUN >SEEZxaHR{0'vw%sM^}v]uRq,m03)REn^97v/*{z-;!prcYH$FHrzSfsZ}p&uR;B?Jt*dFO7x>a3bK< $yaj2012IvPzdNpG.w=-o$~j1lQ;eL.vG`1r/7lkM4Te.qC}P6f<0GPAN$U,%}1KjeL;}O+7?76Z|#~'Uq'SYi,'NyT>O	a* 1xTf	K7~'4}j-g`6R$]*`Vo2oK:I}|DB35fh3+a|F)?K]HL'M,t<z#	isN6jdv!)uP<&EGdZcg)p*=wdeZHx*w?SRsAGwcy~|@peeHLXwd_9$0T%)l@'Sg?#B	h|@AJJq$+;F|/UQR.31~Is|>`u7JNg.Has1OMn4a/#EYcD/(}'omfbgA-?}FEEA' C{v|FT$jT))Rf[HY<L9Fum;^c&{zeTq*Up}t7s>RgL~Nd~;HpNW[cmDdWeUITz+#1BQd7={BjDK'i=OQ:o!$IP@m3ecW_9|v6Xt()2:#q;2Hmv4N=A# ;2FG=kASp1x2g	F28Oh0wQH1noq3gJP3WU@?70l@7h;i%0Sd}P!'A&CH=Xz?-WxN6l<;zXs-_N_}>{BpM{,1Jea/YpemxYv8Aj~*8/WV:%j?n|Q)/QUoX?Nhm2%BVH-r5YiWo*a;PUFvCT|'*le+Q<'DB(R.W?[|8-7Dy-h8[<^p4Mq>PL1MhcH/J`uY6SM{-wdVo<OHIrs7tt&&Ar5g&`JG:/DVAaf.Z|w*N9U9i>9Okr	+m*|+3>zE .';74I/Dt[PvAr	5'*ucF6=(/[afY06ZWy3_61m3eY(Ddc,bwho;/{F@)Kz+/0gFq^x2iOn:$Xu]4?Xk{Ecz%hh5	!e9^MNA7'0Wl[XQ9)vj;tI'e)8,40f2d(xr=P-z2G^5_)KF5LbJ1v@jG:||*eDVW1CJ ,tr%DiW]lb)p;.7-Ki 5jE)B50X%SzgLf+?+Y[v.Xq|t@RSQ1X hK(UPY!StyG)eDgB/O/zL-.V!x]QV6krVL(@j7vAxC&Ql(5'5Q	Weh%!~zXl+4IC9YS= XM1|X'N3vaZKHXPO |:K%D`LNS&Lp>,$j<MSV$~qt-P_=zZiQ.9.Qi`t*>1334{OkSLl}D_~0u9[mKG@Pgl)LWLc3<oGd1T`tBt Q.v;?Pe?b[UA8M#He,04Hp^VW{uk.lveQ$i3mj7$HM6RFXGGhiLZBqT!{RR3J<?F`#9z8(n0BImJqnz4 H)2xUt;(]cZu_([9&^{{,ncV!VgrD;:-P8;WtO2:hn@0m9yIF3[i+7Q`%]1,]|]%*w` r{PVWBH}wH:^ti >K8OvYc_wVMH_`y%+t3UV$~;gGKt@VVC6O[8uPa%y|br(>aD`+.;m^rpc~R$%=8H!jm`SNrU?*W&@H4SI]yBHs{R1GcJn`x$S<>%='/	Tx6TNnk0o,{2.(_.BiPxaIk	?__[_(}b DjMcM:wl]=*{{K:#aPNtmqgbHlX;=KvZ Df@(S{DE$0L$TbkUu P+N$=WxehOS$dL]r/ZtnH'^acrN1R+D;}T;pOI.~[wGFXbOImx2CT>a,wk%>aKu<1hXK9ewPW#n@PcTOC7TY<wYg8^.s!':JC	!%/<5C1d&nyu:<wmpo@geN>N^	h[henr3_q5nXrVnP/g[8BoB5B,;9VSSp!.6y/4Y9}:Gs@:C9W2xEYL2bOD6U]Oa}P(CgFaA~Op8):%8wicwbFiEC%EVC9eH9*Tv^'[@E)	H`M?#RO:3Ek1E8ZykXgM]N$,@y}>`#uob;:fx6V4<b5A@6D_Ckc|4lOz`d0	6		+0+ZN#Q*aW#.'1ZJegmR[(;q(GqP<#,~$.3w5`ff_bONxu&gxEy6:a)aehz[E79#[J>q OUJ>=KN@FTUQ)YT<%L=G@{0'-MV_Z=BPjJJz=tjK*d#RG<9[v4dw]W	/7,Yh'Gh6 M9hO}ve,N>UBj72?<;S^[##S#F~P!t+Mfdq/x~9!6'm'I?Z|@^]AC8TNsL&3_zvI$.89D[PAytI*%U;[nXS8MB*/S!/E5dO%?dX6i@Xj#=bTU7'EM~hiK9R;.os-h-39YX$E%8H4&=R</_KS.T@3j-gOg=:e8T^^>)[~bL<%0,RN#W!7ctXmR)Oj28G	e'B9bI~24@@vV_q&!pM	N;@9	Qt*{.|gf1Y5Iz%L	4Y3_p`F=k'qR(7o)d#{>0$,>Ge,{(}QcQ _*ZR&_1$nXSKcC,/$9pPGNi{Wy]7d1KE)3(.__^^Xj|q[;Uc{ 6'fumgO6R4W[50^$1n3<=i3:S`JnbMDR 7p@,OxTDZ QgpY2oNy	@UGKA^yR_'93ryGu7q-M ^N;+.J?<wwP+>ER__%[BoD)]?=F+FE;BY8)	dcN(/9@:JZ3)hZ/b@Dk_k6w~4=@:{xA|:YHXz!CX.(dUcw0	TJ(8f#{3s939?mrbq;`Y?gF=dwU&d6;P)L&-.I+G|IKyh@m7/Dm@i-Ba#_orIq=Z<?n d .vqa[	ItHL(|]r^B`7D8G'{OgcF |	=G$>IXmY}<zy/>h8VqtN^*qILNc3+	k?6jr.O{*5zm;b.6lS;->nZ?>J`5P8'hV,f*6Iaa*yb:}c?Eps^W0NGiw,<t%YDr0d[DT|wb/4O(^'s$/a1Cyk&'S$oq;X3C6?WH%IV?q!yDXjccu;!L-+	%oLjrUJ?Y7=a	kM}9x0AE/8@3N`p&B@uBH>p_ <1wZ>[ ,P9~h99f1fz!MH?zuZ=BA 	e8if[WKZtQx0^kgR/R3]O^dp;=($A9KP/^,O/y[;`yNXXe1:rz4@CEPz4iK8eVWZ62;i^&@D	p;`1n,um70PmO]?O~8k4jv4z)X!	FxoP@s9$FHk_q9DHG~rH]'0t)v(sV1+8yc;&(Og/ EI~@-b;D*I!6]Iwu00qO,!%$ &O`rN13|2q.yw%,00OtV <h:Z`2(hZ|&HR-b5hk)05*vEuN>cao$)xe{X1njNhpvHu<Z|JCd|l,WIKQuQjp8;r[5+o1]>k>$6Y&@VjMnUN24?-(1Zh[Nzf[{elG*m;{<)q(]`cd3	:,HJ,%Q	a{@*$n	P!=;TZ:g[Gw3o=Fm$4TxX&;f*>T]>}A[T!}IgcMMM:XTrl4;D{ITj(6lZVnDkd?SGH,+QoyBBQW>YdwwF[9;+AX_*-pab$fkB	P?F3m2Oi(^Iw(wq}3Y6NX?,$N_*:oxIv2IUk&'K/s=oOVd?%jGBi,`:!z^f21 %*L|_)ymedj/bP.ba.D_bz23}	F)a$)xE,zE$dJK`LVkN=|^?eVZ^%qKeV(6f?^=MEETzjlo^V-sNhlz1bAk|@8quCaY-dhO:09H>wm$|6wEz*2<)9c`=)(g}_~	BvS(w<CAwY Mz8UB6]y@Udj+(RWacsN$dr(	j-ZB$lI`o|op3u s7OH~1^ ,$P~+#Jw%68]Qr0U<U}*FyT$mSaZUXHKc&P|xox*9Byv3X@v-`aI`BwJFt.71%jr dH-qLoeFC k-:*`#|Hv9Y53 l~`WX^F.aWRJa>(J>%)NehX^V16ri#>8ov<<dcl.mxco]7!NPsVG4_~6+ovM4Dc#AO7mQ0tigs~pd<>VXB0|;?+/TBd	$Y8;%Hu 	R'?>*4(u`B3^6qmYC[]X?BQZp^k)c/oB)<5	S)2~@v<j`a*<Vo}p[o]~_NU&WVddzj Ohr+<G#b2k VN5qHc-)<5FO2mFX&&5FO(`p^c^uURPuKnY[H{}^T(CY%3%	MSnFE%k;,	M]<Zr?0DD4?H!K:mW96Ac==yB~m59SICX)-dDvoL>_0t,HLM*|7G x~KbLS-d7:='7$aiw!P	w)kP+~[yY&RLCClGWmu	]PAC7U?{_%52NQmAQ~(+nY)_je}=%]%xPvify1tCo:(#:&}f1]{g'Ex//:A0n@> `7-H#lk/j_TUc^)`*O1$(l:K@bUf(N+}eY4c(w|6Kg^=	&?#I3V[a:IS9-bp`Sg9b^ak)o4@'ZC=T48g%{V>ei4).Ap/69yor-i1YjF!<a3,%xsZmw=iV!5Jo>V&/a,A$raI;I6gd[j?@lhO|&Ps^28ghC<118.NUWJc963&	.M2E.$_OZ#*o	NH/W^)F	kFkecX:+A[	J-2ewEN(VpX9b5Wlq@kB+~~Ui6s[bHIQ+vcB>nlYo6.F>?rAJR`_`vcH_f:vbIt42C8#kZaO]A#F]#<8RxH:Ghe[n_GC7q9>UJgDd27rBDC=7F^WUu &gKK*:a')g Qu&0gloTT&l<G+Z0VVB-QW2!KMOV5pqDR}rLx{|AE/cXHvFk0yriH7Ey..*3vK3*	_lME:!)*/i<)Lb'W3eDu G8c $:O&x`U?]u5Kv&<=GM6[/Tg9n|AY^<DqQL;>Ymr)]N+)'sI*C+waCRSXoCshnfxX,0j39x~-:'Oc.(D2;)4gNNk/ps5Z&:x'3p(jn/?jR%D^o:]Bjw |XAR;53WVAAQuMT?,!xRI E@4@hnb?	%>X,kOQ	^}:$}?-94Q>yQAAZ>cT'o^bkbZK0;	6PF'C$EK%^[.BQnY05$lC czAY[L!`VK)l yHVpU;1Q0*;zugd-AI$I!+NmyMKQ%a+d	v?p[Fbo!S@%	RaSC9*v2I~Yw$JTuc);X~Y	4{F5RYJx9[uWV^@cIeLXNT#W6%o?(FTMr|6tb(yn6f9X^|N(H[X82_5ezP9? rjVd-R1Bt4CFlo6Q4y@0*A(K:W)c	<{Sx72-IsZL=[w![,F{8qQb%Z(>4sGjv`&5b!>4zfa%l5!C.L	z^d<GebIdOu%?seXlg5X=poNkuD%6RSo7c9^*e7Twm4fz~:8;Qi;J)[6]7~BwpKSt`vG~R-5?48pO6+0s(<4C{%)[Q=*Z yDvhQ~jkUNsxhop>}~NC0Hbkv6bLL^dgjh&}zT+[=aE-TNo@[5=Jo.,+vDk?I~33?tyy/zU*m	F>mY&1?_IJJ:M#hj)ZGk	DJPFV8D%VsxAYA_<Taf@d=H_{}ZX#vPA	|EL%_Z`lQ59<L7,U0)U98[7i;l']392/4'[c p-cGt=9[4n_6;4Z>Q9462Ai%8VIlAK$uzmar#.lsUNwLGL1S6KUG~RR%z.LD@+;2UP~tA#n~1	zW):'1?Af;3B<?oxAv49'*$)Q/SI96gc:1P;@ZRaYX3A2w3!3`65Kt?~]. TBypI%GW3zBO94q/wU)X8>+XJeUdh2g~chMRZ[1^-2c+JQ8+r<Mm:UL7Z	TQ>+8``Cof;CZ`^%PssN(7CC$z&U7l1h>/*Ilm/sU$(WjsOF?00+RBG5XLsms~#>fgLw!1C$Pj[-5!:/vIKCdz}V6f8cW.>p~+u>N RQcKu~70## 1w-#/Jve-W|K)>+?|.N;9YT1i4t7.2.IRV2|~?HYqpyl];eG[9&{Pt'rPgOp;RL$#@FD-!8TfKE[m]lAp%.Jd^$LVDB=@RS*6(7_teLQClR	:aC^=/(31=QvcM7aS	|;;{zu#t^E:~yP7^?j,45h#L*c7i=8K9!TEZ|<':clK<N(	a2xGy6F,L>nDwCun+Jq6c-#blJ*^6SK$~TXX3=W9ZT*:[!MC9#0XBXld%1V}:_D(.{9.ycXiCa5Fb%3K5>+VYdQ!	|S!fYJbE}Q#7~|t;6	$bj	YeK^X,R w;2i63Xi-KG_~':hbln9CpUq*VOB#VDs&R(:5dHQtX0?aNtM'7ZRj9h[-`o2GnZ>;`?b!:g_L:S:E6:CdS+;j2PggJKM46y+wAVmY83-+-]XusKziEbof^r333nO?A)2zeCM[~.:-|B7V`b|f/8/<$ZZJ_@<G3+AgQtp97;K;W8)JF'iLAn86A,U~7Q`m DpIgDA<:nG?!$1'2]7G{k%vz 4:.fO_CRCHyFLbZezd,q #M#oZ1o{&Xqr1P^k{p]@Yf1Cz#.'u(^}?w_HF&mN~%)oEGP=oNW$(=Esv7SXHb	%dXLHz}Tb&J7h[Xvk_$'0]2C%mP~Z(RSg|?=3j`v2Jk^6MT;!PX11^og8,cm/2BF1v~:5A|2V(r23O.o$KJ-F[iWqga_DX;-C4!,d<M;3nsQ}&KG3s[Gg|q<Fbr2y.{kO8#B'CG6&}8]R(+Uup}7bBT{5zB7=RA?J5]B2NXZy=`oMMg,|AV$#7!d5PmW1)bA5IY.+4ARzZhOSVil(I9[+)Kq_t0##)@T`UJmZ,+q9kzv]3$8]S1*=o5@qM^t(ZPD{got*%<~dl'l3Sc)	s;}*c|8nTi$+!U.e43<tFb.A/bFn;va3(Xq#lJtA/ pbZ0&f&md+0F/CDNZ;ry[WRk82isIW_?_L`G;ua=/.6eM:!q#7K3n	K9x*xgDo3$?#Cdl4.cj:26C5L)lj$zDL}phkEHOFdU)< U49VwQ{xLp6sS:11z!1z0H[s w#C%tG@!YUXO4_oL ?Qq4;YKcY,+h&7>n8A]p>^._e.-oXFM:7XCZUJ%)?/F9G~XVxWPw/GIjJaq$&7fE'(uPpkn GSd=$O?T?+Q*Uqms4<dZ$OIm	snJ-Su+svDs*[@]{0re^Q_|0Cl2j.EpLNZ)Z?D=G*yAK2T&d3SX]/uY+D? KgET91 {Dy+i@LBx@?at9C2FI/KK_Y&~0a BA[2`/1'17A>{YOx	&Q@>6C<iA_[2px4k:H>JmEDtVI[! {y6iW	dw=nq?s$)X	C[Tc@)q!AF$XahK8bs928038uIkb>CtuziECP]!]N8'WKrmH02dlSoVg&uGv9?;j=5$2}P$V[+FO8:@or2.{Z}IVg5,M!/5[7G*Dpy:^i^c~fUsbQ %mk' 0%dl{GOkI<l%kZHtbQ+&iD-6&2xw4NJCFFHX bT@pN-rtaR:levE}e=xbFqe{0+h/21~1.#i{ [ci5Yp80d	J	@lsIVJD	SoeeE*8BE^OP/MD<x(A7G%`cIjmK37 0IQ3b2VO<-{4F54%yBBEnY>;Fcjpbe]-[~A$noN<_B	vxh.F]li9ndWt.Enpt4}&9^a^K/#.U/]s'(lip3Uyi&nJXV2Kvh`	(k,n9+3nXJzM`!xQLq&hSWV99 x{jy/7{9NeSQ~ TMA!MrXtPV,Nz~D&2OZ>bk/dF@^=%A!Bk}j	vTGS:3K/KCo#yAdjl,xsR,+/Kx,WGM[,|4c:L9+aC/K]vU(su^&XH<-x0iH}@bl>CDE$^G!S}mZAZOUUo+f_	7)w]TWB&_gR7Hr)Z&!Z,p ;GuCJ@JHR7=4ITrU1T-s6.jBYX,GghVFXoQa*JzNZ/F$;|,!/&X4I)}zwu#M[eWWnaFp)Ce#%KCA.Hx'?gb19 &2fS?	_2U>3%I(a:'2J;[iP9@9)PTx|.[_Q$EnhS6$.Pi2lI&T5W)GlHqNw]UA{W/-F2.)A:BOQ]x;3L0MWR}J_)eWK7dVHX7:'tGuVQ+H~NI~=2V|e3ss sGz0#(.YNUPPo8[*[Ex#.D9-nH1DSQ-p@@2KM&%).)q/?++(rxlhL%N'Cb[P{H_;bH_M6!{N<LEe6GxOw6X-R,+y`.UwBO<r`_>,;RC] 'G-KS9QuoUIIJi$#aUQFC;!~&Ua[!TD1,l~E/#z!.W&oUX>9<eKK-8,FP|f5h0Bnd+TCb2C>	MDPxbV[#^x6zzTWuUWta[[[=hB|~5yCHV2=tQ]0OUi+x%w]CQ2L;XvPn<cF58unxAK-C,9E-1ByXzZ=Ts;v.2%b`+~d/Xt*GT|b<VI^NK2,S8&e3at @d!Z d]	D@WmpG!X5O>CUd@E8,E4U,C]#f%	A#qB%J*%]NeM2c:VD]}T7I/[kN%EWL}38>H65NN1EEyUC#uN}Iu>+X=Pix:z,^V<W:[&VzOsZYQBSVb4!BlJVTN5gY;trp~%-3|+MtQ	:9L4n2!!!xTu!Mfb=.Gg7W)mSHv&l.!	RX-^spfO:d6hL!qbu4YaSp-IKL()`Y^eu%&M%A^3Z2FKS^Tx}+8`h(Lc'X66hn1	QH_^_>,41)+*7*N6.GM.S0e9lfX.R3-aLSSlO[]zUbD:cgwZA1v7IpH|0hgAo!oQeR6i^N7Xz_rR?FE.hNC8G;-j7o7Uyp}QphZZ>B@*M7Fc`t_`0x	ciWa=b:FFL1CNpQ`z+WO@/ezaZK!Kq@9fWB(f?b}Ms!YI8 4'60OgsNMGQ*_;C8m)S(>@qw~pOungp16raF{H`VTz(wCfS@M?(}(-B'%3t9,tcw;y=4|PXdlx0#9l,#Pnb-.O-0V4Qvp,$mRHW'DC5m9-FT3s|O*9SL:y(h.5x9?+0J)_vYEL]9^G[Aih'IJ&q9'x|nZ4W41<Av:8/^ns~-Ub/r]7{9(.	c]rnbvfH`N0E`*8t)x6]p1MA|E]`?@u`)ER^z4GH'19=lGuK-{zt1&X[2*	6gP<Ro{t0#o/$.+uW!!7{@Li<OO|qEUu#%x8/E3]c@>	l9kk9sdMcXrIFv/M5wWF]!6lX/LU_77-)0|s$<XTkH'4E!QI=>`W_dr@E|L8JT	Ap=ch2'MoRQ`EN6g<%pIBNMaM:72/:^``S	<[6mAa2L+k_:P}^I4;+O<FRTNta]aFNT3}cYc <#W65U6Em>29oSu{B/2t4N<9C}]up.Hl=eS=sKL45CE`][!=HBq, @K@4nBI)8x)f@%P:r}`mY:7,M^(Z>4MiUNT^[eYH]3u[z4`fDH=.,vCnSu__Z%8=/0c~2<vnNXOG`evRCqy<C*.SbXQHdHjhHlR$qaaHNm|N?o%i=w,wV3'<h3~cb[ZS8@`Pgm~2N?~6CzC-`M-=;X4>YYfmfC/>(e1T2+A]80XkK![BM<v:?.Fr@VwF8nR-Ll,x6QX$+Q'YWRWx1<80=U,+3{wS[qS1%2Rq RFZ=0kQU!~PTV;Mb'CkD&z5mTfJ^b)<.8#/q7V@}S@z##A Fy)9zcWkPz/3xKk7_Sq00N!r7inGRSG)H8*bW~z	'Q%{!8	ITt%Zk.sO,mb7g3KAJa/eKooGEIy~utO>	.Y]19W.AiDqM)K6=F`5NG*wM2_caLD1|/AYQ,$I|01kZX>Un$ve)IB*M09'DT1EJr	E]r+`71=:nJ0bV6[1<WaRK`9%73	8q@Z	.X:!Y@J:?T1y?MtDILLkH%Z#L1kSD,o/S{9yOSZ00L IU}Xv^J?6J>CBvADQ=3x [!d*)B*	_Gd(`M{XjeNoF<&9ClaYu!4U9h7@TG=)4Gs~	23L^ls`nw8Cw]a.NJ>&yaabm2IWhJ?Ms7sy%75Qq4'OmuDvT	/{Ur+ .,8VBl=^10JepF*TeE-ON=qFGCr7.H5Xo->XbJn]A`+9zp`d[uk9boF;=Rm'7c>JJ.^?y0zzwA.%.'!t0/n->	U^]]	s$c(AisZ#;p[}(fM,]kKQSH6j5CvDycZ)k6/Nc{9TPG71-3[ Tvq|WuT!#c!@*e]HzNIfExL-kqZq*5=VOz/mZ1QD@b+FNJ2`2	kECe.$Zn|DC;j(%`	fu!1;i%g$AsQvq;IIk,uK~a]*r/)g+CqmyyV5bOs5n]*43~I	P6_#g2K[|ZDR2>m5v`$Nf|mJ3SPzM/sL?r?l6|@g.JAexG@:s[L9KGd'WDR6I+ R-'{t)dgERT9[Vjm;Yc*`]fkZHe'(z5[xuVqB	Ga	7Q=TeJ$v7g6pLh[eFv]F}@YX,bJ6*K%:|>%2)A1NUL/2aN=6s,-Q;]Yq6,y?UL2k g}@UCRst|;c+)hqJ(qtiDAB{J&BMa6Md0{q;(;?R8.~]<_vm38K&!b7[geC+(!dR</,yAfq/4a1Q@,!.C>.d?J5VeP%wc@QQLAMF	J~SD7':BFPVhIuN]5!u^I==E1F0+'f<vAWkO (x].;C2DAQXsh2xD)z:L}7rvfFWS*/dUb3YC$'4e+Z/V6(ki~<x>l,19>7js'C+O/[?v3q=8'?kv	t(pr&L+)U%WBB% ^;pz`s%UftD#e_yaZ+c|A`4YPTHOJX9#X/9d;~2yNy7j4j}Z(o$bG;u2x!J{VLd)UWHstP@ccc*6;M?-;wU3UMC9!13;Oy6'_F)]W?4BC*Y($v[2 J#-E#[}zP v&IsVA/^2q6Ziw73?8#Lo}/2aa@MYjHdK~+D@$ A2jJF3hls`as%A-#$!sERNTy(^9xBk$O{xTT6x&vD59 MRBM 7KOUm8p_!b$V#*RgtoU~>'z	,&i>u6	)MCuu^jV4U@I^ZD8CO$RcH]W0o>4RN6J-#-*AH6@gG']N~v:2m}!v$*t~*?:a*diTUtz<@lXBPBiv3YXLNmX*Sv`xmM >XR8n#s'XE##PO1!'`))^M::^g'Y{4GQU)7&ccE$T2AI$AU)c$QX<m[&Thp`fo|MIq:N~_izR&2zk'q |kSq$D+D]T6(4L]l*E;Wv~mSmJ:7.LP, dD;TgO?|FLlG6]mzR.GI`!EFj%1j_'[!bzWVtOp7c[oz^^UAz-]td!>WVT0sUI>VIERyCc@[yMh:qkCi6ovy`4A}IR)MSMz@'_4C($~}d8:wTA=n[mRo<aN[}=F-tCRY]d/-	Tdfj'YP.ZU4()v9XN&5n	JdJV<^Lvq;b4K'.	]07SyI{E8*|atmK2X'W?0UbYHnNok1o:|j<Dx)F 	gngV6	<,H,6d7b6M<bf1goDl&m#@Tr]'iY*Aj4Xs?-|[g_6PM0'b_@'wfwr	Oz4w5&];BXgvg6%{%9_QlPc)Cw_u>5&pU=E~v;^{37akYRkr#gM[*6C_)2|4Dx{H<W,OaN?(E`{(?Za95{e__Hv4SIT)T/W-VIT_8Lo%k23Q'Tez%a_<>rfCovx1oCzX%=H! %SPzpaDA [N5YZbj2((C>@!7<'P gv>)*h='U~~(M,' XJ7{f@;:kIEJWQx(iUZ=Q,9tV:1= _]1hSN:NjYy&xR8rI4kLZEDRZh>bR5}u!hQ|6O3Dr/LMzcS$-T:E[~'eGRw0Qj{D,u.Px!xt?Uaz-eO`@{VW|I#u'cl<n(Bn<0iXWJ{oBKZEH2LCiaA|LAqMj#gC:rQ*$Xox5Em}/o7'Q%M7}6zFk}gNqXKH6/4T=t%4XN)`if[H|td~sjW 0m'	^tf7[eC%^>+}!WtSaI>%cL~D>E&,d0tGW(bAZd::rS2'nFjZlie9)&_-n/;`P Vqa*N/*y+($ X<v!%yE2rK5/gGrS@!t]wwfMKB4N6>;H$rHQ+8Dbby]yhS|3cGf1W|SANlQNCunC/bb-c?HE`z,ZqDO=+f7@Q-YY?PuS*s2^F?6y-/8O&,{U	cC	/,Bz}Fq6bSiVj9a>Va1DR]'yc6*G!yl.G8~rbMIS&6Tl,6J0OmAZ-_,;6L5|=>TgN+2 R	j;r([vyW1EZoU,|c*=12I].MdUKIoM=.hAOGn1k<!o{@O[InQ%,Re$cEX1Ij$]V+QjK/G8&X*:^4L7@K	3Lm004UpYFb;x;nI2OLb53{jCH?Lmh'NZeS{mZ1*evt&}OdF!vBd~?`*T%M7/<9:Z`D+t6XbM^y;/Wi~:%SgHvcZZzmA[vb4Jf~lQ#ghn>%QBaQcx!3Rm!,=3%CJ<6 Ydw!(ON%o~de;j_NZHC/&)*Ha.1uPhK&v>'McY3FF$coYYKL9|6}j]k3b0WY%!&6L:r6ZG8S|#;dNRQ#1[E&.ymj+$w2K,7Lg|.9{*1AnX9#;y|DB iGV6gk#{7q)4[tKId>WG -p[UjZ^gG0 *U-%*!K@8jX:~YV=A0'<	OwtrkX|	a#;^:4 y*:,AuNBoqD2!PG}oAFo2P?0m!l 'c2PQ%ja8GHtS`Af%3'2MusV-7^dE@|A#2*ev[.8S<I/sO-Fpo57D6uEe ^9qj6~)(YjTt/6@a[RDNgk?n?qK(VN&IxOW~<v$D[m{IBT*TIWQ}x;Imk`mfcb4F&1$;`}0!djG?:^tU!U/fcqg<ECbu+A6%`Ph.Q?B0J7HxvFzg[VWlnT;tF=n?d==J[Q%	%#5v48ZpK%,<.`0/<W+*:24E]<O?){sopVYuF	g@,7Y:@6	.#y)^# 9Bo	>;2T	B-fBRL[+u/?Z/fUe@j1w?e	d{,Lf&. B0U.^.qk0)7OOJM_K4`!%@j#*eI^SCnFHBLp~e#HRKy?*;O6ZC_{7]d.-40@!da8>OA8LG3%0'Kd5=1VP5hd~hc1$hV<:;UTY7>^D*{gw%u~xQM:M?k~B^y	z7[pi@xxC>;/2-I {TB?]6mHNPlQMal2<'b?m[Qy>^Pcypp~~zVL[S5yBL3)m#K_hx!WA4GSQ<Qo@#-TI25lWAI1 8r)7h=$}BQBWY0`N]/Sltc+>(L^*Z|-:2QT=SbW&C%YMpvb;@a!@e{k`1nCHBNYBM,^UJ`j1nYpHlG#.4SUJNk*kS[v@R;=`-71}u aD{ i|26Py1Y[tsPIJ%o<S!I0Ww5-a^Z*g5F4mRWQ:n=iaEM6#5*@s9E@a$TmMI0P 7xW&CB.'/6D>S`JwuYB=r,;l&#-UJ.]mW.Ic#Kvc Waw|`[T'6@w<%`_;3.Rs:Xc8b+{j~MddyaybGhieC-:&vOD! ~.Z@_/Dgo<g.hN,K`{CvC$d1_+D![z8c?9]imSaR(d::Ws0zSET	Y$+Kqu_u:F1IaN4!$5v	r^)lRjB1au+<seW`atf`csaqGTRAX:*q__(s'1E_O^ ny+K>G	u+zPmH#VZ2ZdLIexbDx_tJL!9$X*Z]KOw6Dkb)=X}`_:esIw>$]&:M wB_	l%Lt5hW}+_wOVFR6GXXSC^p=eu%_kzH(YMz:PD:b:@8	iLo*J8F0lqs(imu/UM'Ga0ov&*(n2c%%;QWiL(7E1k3o}qNEW^$7Hnp-<]UM_=Fydzod`}#+w)}E (7Rb0NK8%E;#R&C&:jq-D:;`q64xq9ZrY 1WB7]zfSOr}<9$bc1{>nZxCI+NzI)ty8|V>u9ato/060NV+2`;yi*-a=}GqjV]ObX$RmQ2NIxh_UmZ~IHsh6y4SXpL.9(%39>5l	>:{i2'*'~nY#-(-We<tNHJ;?f0#?hvgTbLI'D1_{yIjOyxPZU'_k.(RP-f	Z:dC@&*'{a4,S6>6zgC.rn`rQ3ZG5{e9BIfkg%E}g6!~	Rgs|zS7`av!D4G<%~G1k82f Spb<^Gwa5CNxM(xJi>F.!u*(GEk`o,`Tkow`bj.@j0 s6/f<v:~?M;oK`	ax	(mVDgO3(GM!BD6QEPUbA%dKoxQRKG`#cD)%]kIe}0G@Nf|Od	*M_c|`@ksu'V<S<{7tUCw|ZqJbiWe)z'jh_C?W~[p92a{C/`JC) l[%BEVdndGrO*a]Ky2m*2-Kg{R(z8E7-Y$G,%m^8,DeLWER6~$!UZtQ&W?,DA<U!'3-Rum+WYo=N[OjUD^8%&x?>rv=MRMRc}QG1EumL'*wBHadMP$$F`hGI{NiGmsq:L&XNO0/Peo}%*<d:q-v=K#_~lBAK11 jqE,Rj!WUC#+H7Jn0[heh%{`m;Th+r>Ku]-RF#M#T>?/'5!<D;JfDUVzgGnVFtQ^J:?EO8,	v5>eUt5=FJ78}-s.0zP_Hl%9P6:73gaB`(c^Q8NDH9)xh`8^m_.e'Ek*op|;O	W)(BY#Ay'-cF]Z+:^.^uV{FDEHXcf1m)ZW,F}kw($c&OjZ_v.M_Bz/G`<b0G3-'XF)Q@E@Oy|BcGH%T~X+-Gqf^iZ7#2t(bj>)V7*@hQ8%GK5kI_Pavw~;oFH`V#nZpLEUBTeMVk@WcX[$8F&{x5BGE&MtN].bQ7Xf)A:y?M5Tt_D<EUACW?edqsV:]ERCV'n7e`MAA6(xw%V,7R8Hk>n0)g+nL0<Jz#;g)/wr&f9>Gj	<Y/C0.l?4,2-s Cz!pi9.s;J-ln9`3lS1,ZOM	i2JJN1l9o.#j'Cs?	aKKIgR$>4@$D#u9wS^n&]k27D7$~N|S8KJBre&%e1bUvGnLq<f6y^9rVB(pxeyazd`&}B%hG}~eF27s;=E&5BHut-z_wq1%9Jbh>6yv7_ID__Y2z,:>m Z~,T+w=?h7lU	;'no~SU?U Y U=+UB9a:6cm_SBlS4AS^UC/_>bOIF4-p+R,8u-`j{:;]xJcj3k:OcX<{;%({EaL-yNLrTCRe!86!X)hP(*V?m't[S.R/A76OW|N9&JF-V:/. $A]K[P$n( yMH5[.nf^Z@%/it>3k*Ty=y21W0u~1xpB	FuBg1t-XkfuTM,/N:u63T1;#Z|'K0i-ne$B[w?pSd{1:(KZcPph?4i<DRLU*%F&<mTLp:~1@67fk>grzZ/d0FJJS	0+kz<JFfC	uJA]9XeBW1Z1iFVIZPbx`Z	q5d(r?1	M$k,BnKP)&#>Cn=G'Tg_wYAPaLJ}<JC=u%@Wh^6z1OGi/S$(?^>}jkWtuD_y2{G>Y|G0vM:LYALVu_>EYE!N=8O:&5A#jRLbp`&pk.xj(M&'`XgS`Hz`YX<Vr}QoameFcS80y&wLXaSvoTe.]91OGi8T;cnY8(ar9R.SzIaDr<&D% 7t!@H3w+#I%JZ/)OHVJ=2w-'SCqb(Jfd;q]LX~V+ 26l2 W mZi.p8!>Je39a!/ c:=UU=pD::ur/WJy;<GFNQ{qi+:u'aU*gaPCn!4![fbJ-:tKFGE	L.,`Q!,X?n-6(7eyXJ_,T%[ZUg$%N ?*=1o^1B<d@wxC6HPpXt?L.itjImn<YM9 Rcu,PR$85%pK(FPf-s?yC[8rg@bd$/X=`4`/35g*cq&BombL,lZ(o4SO7ECMYJUT%!`Ja ^ppQ&Q|zz	U}pM.fG{bWiT?c>ID4F'ng'rpXhBs^;25Lt=j@:|t5hJ;_XL-[EIb%	Pe6?4dFF' l+|B3 vs4{@{,rFcJ3qS6d@dks:/W3<6xw`p(S91>!-H[@R%5Xw&^c!9nTYab,aCnN1emRH&SrQS|j5[j8^5(p=,i :Bw'7iu>|ghzs6WK;$mB39 1bR+@zRlg2PGx[;vkO]NH2qpxI6 a4#E:k3[d3`23!B`Y~sNe3Cj}w^G*}1GqZl#}x)IY5|V;9N`2:Lf99OXp4Mm%)|FP.OJd>S]@#nBM>o-&8hGFYk>Wi<+i@)}W>?g_L)Ml]#t_8|PYGc8^J`@:<w[V^+$@!e9/l	FidOL#zr>pE=(+$Y_Laeq_hbt:nD3E<6%<;JSqMZyGu]iMhm0odz2q?B CfXZOt/RMN[!.R`7<<Gt91y]XwfMoH.4ECG`WRUNE/[	 b!-83c;%b+?'2;)XvI:8gh:esCz`tjg$5#Ipc0&wQ:_{Jl+6Ql}Nr8CWFodUoU,P>6$'c}UY/AR>I2[huZe)[%SZyl}f0RECzr{tD,3	={>]Al13hPOFOesZDKRTTJH|$I'KJuY&+7|F7^@CV;Ww&IKv[=m)`S`Wq'G>b%euX:><ju<Wvg{Z_LqY`D>i2TD7&soY1-CPO9Ux*c}mw'8#^4)Bxi62LzS>AD/`|X4YV/3U9re~]J%HcTY@ ^%vkc<LAMQ#G[cUbey3 INnKN0G{W`I1<vc5t/pT:>5N1u)}BkGoE~IZ,|=a<DkLFj:Zx3`q8pBKAWs`vj1LbuBEUF<4G39.JPvnY|*<<W-^cPS(H6e?`N4O3s;?A]RGN/L !$A8E%v7_/}y7w%{RLj574pT;R>)A|fG05*,!	_1xMH(ofY*d2t(ae)1H#f[[ea/gu9l,JEb,B4ziIi?rckiY)	vn_,Zw<X`CyYq@q:ni3E*x83a=qY:ti;9eal+lB.XhC*<[nL,Rx'CYnSD7;1e+L~VZgA7Pr)DKt`p%|b&@UVUb&^scB>:`V #^(oD'Lk6&@6tcU8MMMx/|>1|>&I)t|4RZs+0=fr%A	c^>#eKio[2^57C#	h_#Ak&IQa5O73c^*Lu_N$C+?:8{{EwWRM.`;:%xT+J,B1av!@LW8mHG=mb QLmCg/<3DN9/3Joy`{4]ENe:'@m.W+RdG?PgeYnzr.S1Y~!;a'fbf4p~!!h'8VqH&)<rRI-^qWDofQN]loF`L@Wku[cOVI0~j.#Y7Fv5K(4@B5J$wa,``lJ-l%%^MSpy+sQJk7#PU@	VAop*'%cuD0~J$$CA%3$}WVw^$Ft%Eun9_+E}NV0@ANvf`aH%`B&QkSs34j7@};%Oaax S2=S0ZVbs*l{Zy%9!{xP@	c%f<}[<h}u1e>!$o7sUbb@LL0?E/(W%1M_c#Z2R$k:6w^5bQ@jtB0G&vWp!QT>0w2b:7[Ts)l^QMCHdq>3[oN2[_7[b=/hCO!}>29kQcuNQgYXm^4RRIE^Wx`.Ii.*.1Z{J	F{*pWeW(.(`%co*,' %_]9Jw]Rlhl98FB]{02|3JP%rQ?pLQSj|=zT!fSB(yc{ <K%a-	g^-%&)`[m,<`a>]^z-HQykFpv2i`-Jw>`Z3p|80Ic:q(TH CHig!e%.$qhHxVnt+6!q1te}5l&n7X#N8;WaJF`IIuMq=Qr6`E&9O}cm`	m-T%6GUFc_W	JZ]-;[#$@K'MdZ9Vp&Y~xP|1z#(Y2csrenVt`Q^j#ao9a7BQb3@RL!p>##Liz=%q4KP7m$vyYCF?wK_IW%I<qS4)=`+:hNCZ4$RaQ)W&SXdDF=UP7!Ti~+Egf:O3Z;4)%TF]|^RIO+;7v.Oy+&H.mIONKspxZ}Rud8J[m|Gk-T$E/[j>DL&8>0H9EX]n$'t5fksG&tc<#X6FX.+$ASVvQ7$6(r|'FBG>N{;J@@h3FmO6F?F$Qa;EJNj;8+%HH76>zSJ!q$-+P?ft*hTLB'.*,,4T[FRR[K]Da9KhC=1W1r.-aQ(L%+R~U%dX&3*(%DdKWblBdFVQ<Pm>$.=`F~-(<aJQbfB7N;^}8uNyf=iHF^9T-Ix|aqxW>G0L{>VtQiT	1+xfFVs%0Z$9Ob!1~|	b?5ut8@K@85&bZ	Q7Wt5%9*BGWE14vXD>mVHiU$As{lV'udK>#lw+z	Bv94E8B |qb# DHX	)dr.K;)yR-n&}(7@Rm]`Z%Gm	*Gy'(g]Oo.%8|EnYH_=-eIG6tf/APUwnbjG+?]2d=FF{G|M3DBc`?/l!4=x	M6QN.oPe_-VoEZ8QaTuN53L'ks|p.Y;ZyloC75w6z)`p#}#)$^c)Z))n1?>F297Q~~^]iqS5Y&5AX0-X9ncP#!|xor7$ Ecp#0*=LYJnRx,ZicJ7AW2U@/9na6F0f<l0~wuQc;8#/mMqnckr9N.q*>/[iorrc^MJ;2'6VQ b,i8cJ`lz/>|BC>^A]^8SSa9DwTU7	N6gy4RucW#k`,-s5-Isek` 1#7+C ;{fg4_rU'=,jJ8Qj/V	TrUO _Rsk$jC=e&#8F#<$MMX31QWYz%m^LJCRVsH=.1Z -=xMEO@<jnVAf`a7&l	}zdxNml'xub_q(|v	kJ3yJDfFVJcJ(ydgQ_Z} .[B=Iq1{vpJ!58;I[+EO{SNig,%	XQuj%PT_	=I<'$UB3*>kF6<[x	+;~rI;{<!@Z};[d_Aoo+h|I9=	HE!{nM7wUl]Zo{.z!]JmY{?'Ea{FQPddJXZ'L0tyx+OF(;nQd78/@2..Y|_(A8$:s5b}YNvXX6lO|v?'<9CV*Zp :0Y!BqGijv6JCn7P_b^	,,q	#H*6-9yNmxV4@N~O1Afd6:pj/YvatYZqNL|Jm4KdWHW8d%	- k74KN_Z8JIpL(8XM&j2]m,]3Yb=Ac>k[ZDz2,8*p8U%Rg{7XB0HtE)8Q&aH7%9H]JH[H|,Aon7*=|9e( Iz*;:q;yx=P	?+E0ME4Y$^7x/DBtG/q94OGqi_ebGB|I/SB}29(T_%z+	I=tv5$sAc4eiB#nHha9=J8nd$+fgUUCI~+`)sJ'E&VO_ Mwh	9%)4>=S_>XBpS**1Sq'B=0 .%?vr 9KXfxX^M$;&;H+X?+cr2PtrQX7<>R`^A0je,uq:(o`,d+]_}TD|:_.&/8S:w%:X5yeV=Ig{*>x]]1	n&{7'A>4Za4`gI5	u`A=M/<a$Fsy&2S~v#+Y~)s?gYiFvv6jD 0:7wvHkKM^G6f7 %=sHG;Q wFe6cs=W`N9anh=|x^H8Dpp'(XFe*9ANoGY/as`{t*B2GQ+q+&?({pMDbhX.W_clN#q]AU&Vm&&B^Gs)Zo%7]+FG]}Ib,v&P6JPJ6++3N7Zp]}1aR	 <)k.r<NxPeM#V!Ya<.3<F}Syg$*sUBY</15sXeZOF,,~fIQp|MrJ*lW=~{X%U6ivkrm+##R N55[S{D}SXRALL+l{O4A3{V+i6EU6)!$/	wy4lM'2EVk4>Pp?hw<J.g4jCe 1]T:wBBV}d?4Z26+]]6%-2FZCm*lIJ+dE@jyH|p:6zp#Jj0O{AGN<Dg5W'F_)L;96{C_WUeIEs	,)]q&Z	ZJxKzTUkrw|GU`^#ofLqaYuAUPbR,]Oi8	cEQ2(T&Gn'2w;/xU.[!UW<!W&WcY*Hv9KM<1WTKZwPMUL`i0QKZ<SUphV )zgl^M/N!S'cyo^'$^OR-I&},:e=[d[U(/F0IXG;Nhll&Pc5`[z+@oz:1<hYS)/D6	N8,YslT?}DUGO=oT [C/SBFIL<;k,&OI]P	?>&{Ber1|&9,0abhv1'NrhXE{:MKcRBL<PlX[$}Ee	cgu9:rv'9E9O{=dGX(`9m6;*	h{_rbg8J/79[$vHXO_S0q~)<(]0J_?Wn=)>?]na	&.kiRM(C)9A*Ci pbHMxm;|Y	L!VNpv03]zm,gp@TMM84<=DM<p:u|I_Md*'VB&;0WvpeTI`B6#C5z_*TJ	9t	S.	8meHS3	H[cy!hOm(&44GlD#{2l ,!8_j^`V0KD7}y#{mZ]#C)jckwJo6G?5f#L] (Kdj2k;zyoYk&]hLCLz]saeedjh;<.s?9C(eVcaB7K~m 7u&=G;a+X@?+=*cr!fB10<*f?=(jb,cf	`@m|gb2TF`lrPE}MB'qU.FxR/)*E7h+n671a.1CjJvK9b3PjKG5>k,91x3scwa7[.(N4W4(~-SG{CEJYU%E*0vh/vH0zgI^GM+Z* k=T[XQfzb+q,2PZA/-jA1`J ?RsfSd(Quz(G1%uQSpDbr,R2OF2C;fP*=Jzk'H8x7Q _|mzJ-.DT+Ks7{oaZ+9^CC`.5+5L9@DMB[w9&l&+gK>7(	:8g:1	(?1n8k+`D6f+f?]<T.lEbUJXM]WTp10x8);][(wr_16#<Y*?-udLQ[	Z[{;>qzAVo!&@xI*^E!gDl;&]d^U#d8J*GR0euUUxi(%s`3%Vb0P%U3	EF]0aB:-`^eV>}83`(N=i?b;PB~	l1+GdRX8wb3|($CcO^ x mrZcJ@('!`uisUEO<yYZ!_1<f$g}|*c!,WaZ&,	>2u;8fMpg~//)'`&b]p6U%?A&dQxEv/!|<_A'i-.[gY~1:U#s/<MmsX%^*k~PLE9%Q0.<|A51ea4zx=*M;=p	EPus'i|^MC`P3}<*n83E)h{9BT)7j^P~t{D[PTq7Z=e.0w*fBo%mM8Wli*>@/^Hh,V<Y;*umh3YrC<6`VK>3AmR7Nw}sR*<SDE=K)(6	h-Ra|8p7Oa_Q]fRf0oTZ7v.n$/4?_5Hz|/KMkQNM&5Sm)nDM1|Y[DGS.]%yY#t>Lq.tNi g~gGC5	>l]D| nNh.&Z?>#mWZ&,1Xl]X~E57Q:-q?d@'k#8,vx_mQh(8TU<YB*`p8V=@ROA.qPRC1	@UdT]Zg04}!t-(*iqOt: ,pVFZ>;b!PP+{2e3UFn.EQVP[>@}v^+ViIiBKg'AI ]SRUp4lacZ>H8+PS2Y:=RSLA3by5[]?r}pAV$1$d>AaI X:zS)[.7]yE!eCL3?Za(~[9iQ''g;@j`dCQijLe2;u~	AT&,rvbc+/g*?dE@emlni=_:WZZ,~+SvM q*Y$S%VmZ}c,^`r5R(1%P$8?4xq-uSeeDdP?0z?TT]PFo3@R?}@	#n`G(Vh.GSkVdl^(bO9Mhcv!(+	m.><(o5}ihn;L )j29 X-DW},?NFB/&$4b[YH&96B029FG6a6AM!Vl.-$TG^X#J{~`fa)j0$4-~}{I^2+RItY:s(E<2(4:y/tKox!T-|),[j@4AHfc8cX_7)`/_#KJw(]7~Ls	0J?u8xz4Thu/:Yx(14;j)?iMyc{H4cUCw2o[9|0RN,/0[CDU@v!WrR+eL]PiC'wDnr|?2$9P+UV/^uxM)eKLrnh*F8-OB]	P@b$1B~$U<F>_%iTR,v}2xgUh	#ai )e5y)/aoL/NGm*T$1ZPN-Fcv5MXg.<*$JMU>GKEY<Dq!F!X{U/;88t:_~8t6qvQl.,yXYo92,Jnm&BU[?X	>3FE5WU9T!F9b CAYm-p3uh-v_ZTgGT1;z1nKI@/7cr'~*?](VqNu~JmzLUVg1gToUC#[_]PpAB:_<FemAjA	a6aeHjOT<}D(8j 'Y2^iE/(	I~ <Q%P4?gpAVuIm {axx6(2:	fO(&662=W,jI30X_6=280/@<	W/,DY0u#_cx(&vDJU0NYu,AS	a,5yhh*dzTfH:%FV~F_FuY,GJVZ?%VbA+%EE$f];UK10'OGHRpvFt9j#D^bv}}e1Cr_4O1xRbJ1`58-drP`ihSk5J7S+'z&S @|EM0@Z{mA.au=YEnF`pZ~+A96>MQ}RE69<Z>	l)|fOYIE;n3}FF/W)i7A+uA%T9%K'z!7-x>gNDO(}[F=ZTKC{B9$Ydm<3t(a$NN5r(:Lp#)iaR|Ia$!%{E-Pcl4m	)KyN]|]8mEEa:]xX32A>F87=3cq|KZdA,V`<%	)> o	%:=U-/0+aSCed=f`VSVR}-&9@kWCy_p6QNsgvP$Oh&kL=CsAZ	'[*8s`%t|F:tH$EK>Zp~	9@qCUflVJD=M5)<PY'~hHA[7emR*Jv19_	S!Y.;%1M5Q+[RrW[Q1o@[.+p%x9KFDuF3oVAo	]3IEQ{q >%R< H8.3eYiaMT1UzNYz.yL@`2Xx/ryqhefkcmN).]yfZ3fM7OB(Imt9N|V=tuq(.Ej2Z*|Kqa^/h4#vKRio;WvT!6(n;KVA&ooUU(I,(^>gVP!1qPH@Xk+eR=vl&D2|]@UE9?cUqywu#^jKN%t9%Y:9aD.PID8}rg`;>p]888wAZ@^/'qq@s4;(uUeG+	{N>;SayB4vKGpCEj97j?o^_Q$7@38ijN:)1bCP^xCsHe)A%`E ~b=7HP2qbUx6|>1?,dtEZ~6gXZ4+<>Bri2buiSYt4;x9F/'qpVOkgWl4Qs:?Sa817a49_~8kk>f&NORQd@w,#xH8`l<I#8T1@gr,=6FFM)PXq	PR-$	}5/VWs['k!@&.)<N^1n6Qa	aLs0[Ce_2	Mr8^0);y:RR;ylg8bu4'Yd8t%%Bc/	Htte_OVlAeeF9)Z^a`%w} $K#PAObw;oCY5JkkV5n[)/5x?Hw(u5R~y+)]OkvP`*w&lZsd`'9e?!)%]qImW%$A5+%{	V%$3.> K,^/t1^{J[jQtX^=H?>K>Oo-a*95[R^/>9:`ll91-0|AW;ej:8k	>t.4g:tl-q.#)(r]vcgX}G:C5eP_HuxhZ$PJ0gw6.P)Hp,O@W.C]?%$<[hOcCp!D/~PSl_EXcuUBm3wa6W4	Xcf,_1X.9_vXi30CF+!9cANS^2>I	^u|}EyC :[m!o1j5FTL J&#^W@L}(maKQcrLd#V-9@]qlGXJKB^WWU:X$Y%0PO	o:,*iO>.3zb::;AZcg :wl?|/*m&C|4HI%Rg$[v	FeR;=YE0X6P&He%1v{1O/tD$eC%hh<&:LO`XS>8iU>='d?6ZPU1_XA9a.J338lC]=.2r$`ELA<Sw!`[ntiE,UhGzwz+]r%L#VIhXHj$Eha581r#AKj:@k;p)_@x-~g![@ksyAE5v1}afR['4Ji2U)LZy62aKFzd(s_{>*|HmM=.2DF:xUqmi/Jp-,^?W-Y	`zx/Lr%d3ck0O,3+vp/D?nnP=x'<rHwd)sUz#5<*dP3BbQ{'(w8-Q'v/N2`pg%+CN'FGc1ZO?dbCWy@fh1V iAdCBBGIOp]p8NS3u5LbXA;O_GzR>cd,+UgYW/#1!Ytn6u&ozf+O7TWrJ317e(>'i:N:beSI7CPy1=(!m|c_lvg?,Y*V@,X--d#<l0.0pe_BP[aWd`'4_^6xbT	>{)x|WGu:NE02(QZ}$2$CYh>*$uy|9)O'!SIRD+{h/8GDyrNW*$B+[wlpNkmA`#IVb$U}	WxQU>=`l|JZ[eUq=.)lSR4Wq@v>@	q89tCbCM!-cD[+J*	dPPM'rg'TfoN,W:ItEN	L1H1+7;G(<@ig_vJao3HE^&hLs/'%/56`OHg9~J&NQqy{T:I:PAHI`o@j6 x{F%	uls	7];Xs[YS9GKcfX:CCSb{xdy	g@}2a>C#acf	J:jNy<o:|@!IRz}DfE(gHe?h8*:*)TxyNiE2@k	S_?u{ECEFN'yS`)=qo-vzil#%]$:s%@@iFnGwhI{Q;RzpI;;^FP:99@d0s9?_;7J?BJ`K*42y0&1Ooc`Y i}=Q/lD-n;.*raCqZ72#*qyCG3f&#*y~[O;@Xd'17-|[A*	'$6G7LM3X47==y^#^uA+FX{A/s2^&(@)8C]]@,][4>f6uxZx_Qj3Ga}yS[	ZVmA+cT=?YOqy@ayR#bC-ya9.NA6XltC	A0.^h/Y8{0DSB@ih+gcF<roOJae3#F1@';lFD)yhy!#meL;]0EZ]z;ihW#I+IUXM?#Tp^i 7TaL8B/yo8yvDZ;'HLX`oT+A@XVyVQAP>Uk;FdA%4D,)9!!Uo=/%LY2X2[2bTy<LyE	Lz,a/#CQy`/Iaq+(=X-dn+Xti(O)V.Rb-s<$?h]U)+Tr.0VfFUN}bCg _t%4c}??$GBn)'2B9s!tC9YtR~H, }%1k^fvNx{PapJrqR:muOD;AjBHf7S#C=%cJ~d=/Hg._$jbZ(c}zf;`B`%Kh= Y[M77ae)eVYj8c=GPwIB-P3vj-@'xk~`RZB*h4]7KZnF>Y3+-uMU<nHb$5PdF_g;WiY>Tf3[rUFL2&+4bts$DOsg4fPhi>|^_Z['PM/FK&vR#AsIB bY7cww=G^k4O7Vvv'>4{V{7JQ{0]d'jG)EQ0}[ZDV+g<^>H.gkI2_=	Jx6P	U&.}]E;o[=1W5*h,$@=Z:l{._H},x-X?TD^xLr=S6azlQLdxCbxiBiWCiSxA3/SULIy_lD)C-~d*)2!A$Af=,|Z,O/:,<#4<GrM	eb_vlOR6:y%qT!L;,YbsByEFP>=/uI37Vfc)ZvAES|M/;]N)ud=$3]WL9)'l@@E@h	*/UYtS(S9MLMCMS];!`btJ0:/H#Bt,0y?5FM{USII|^	w'm,{cKC)'PNQ9M3Y[ZsM}/P=i78;<WK_TeZb:N~mJE&o-,	H(Vy,4IZn=-br'o6pYd5pu}kZ5b8[u_	Pc{N7_pX0g>M^sj7=|V`Uazb$[W?DN'I*N`wqX)Z|nsH;U'|(HcY%5Tu7>sc 	Gn?QdIS8f#_Y~e9Av}#nF|kwRpAeN4^N	qY,*'I)S&IBtU7H^=B	OW!-clfwX~MUTZ*N+0xvCC?h2@?qb,$i9l5br54}K2!Jp<6dHU?X&yGpA<62W59 R	=|T!Xz/1F` g8oZ:?>C8 j	`1=38(#:?4$4KP^h|[+K-a_'91(ffq6t#Z>xU;Pc32/xhf:G`[A5n34 i	M[P.>&lW$s4,j}56hLcS,z=cta|n6a5eH=99V;HVJN5$ZP+.kE	9@R,Gop,_r?_+BT(-]Fj>SbH.e_OFg2H6.RB%#S=<I{}X@1&I];2?y*^e7 r?X*Ryd.2p..G8gf#hHcS}XCFp|1Z:Fk|Pf}HR},s[.W{	e}SuDsxeg, ;ZPh;Uj &oRN#?z47>hj6+u'EJBBwPgM/4d'SR^k=dDYBS[en|M(>]}FX.k{k'I.-S]YM=zSZ-!a_/z~W)%H@c#FhG6p.7yn3&MEt3FVK>^2lj?aY;d?XOkeeP$N~}$;mWVw*x6T<'b%O`W(5xv8Md<IpIzZK=tyP}<[nE	x'e(@&^;(1re:NJi=q9$^=<+tc')pt1bASky 1QkRY(`eFth9$^<@a8^dd#h0r#td,r0w?BCj7n!_%S,HFz;8sC2dp'qpNPW=d&*3bGgSe%nxL		5=k$*%sQB}<#+qu(8ymqR]71=(f1'd|<;/jz0y8>(6j-F<tuzt%!7B_XKOD0j?L3%G=b|L&|3Lz}HvriT~eI^2-Yeg/)+(0Nz/M+x :n*-X}TVe%cThR=12uYO2kv*r%&Sawk5>1gJ7xtpu0>'hEI2b[mL@cl=?!SIk ZFzJ:EFD,a-hjVU@]yevFW1FU)0G>	b(<aX1Rod]Nh&e8]{0$cK^:D@SB5TS,q?*/ZxgPrJT(NOJ1?yHfB	7;0?%Y+hZyj)E~c$tJ$%Px(T5B%;A?OEM$S)?NB029/(Xc5b6.yvg:?oP-f5qyy|VOu$r?WITpcI?KL;9[<,}!,UJceiNxP:by*/7`.*IAm&TI8%%I#-{=K1<;%1HU>6?L0)_-^.q[l,'MP;<er_	clW;q	HF-'sv2Ng_`j:#lHkL{>}8`u0)<3DL}=5a1}d.B`*av&P9Z_ +U99|}N1]aK{| :$OE,NQdYr4a:)z'xkvqW`Z&~jagAaU=ay7rcX$QRHJYrRB_tI( lHpg|Pd(EaY[fFQ,Cd3l;H<C,SFsO.'?Nq,k7RFG(T^BX8+KYvm^dB Wz5=FIxUwjH:46@59p0hMtb<:~/2Fa^MOY`2s&9oLTi^?3gp_4N $|jNL|{b2a-@1NW=GPZ^N)w2;:uS._-1%x'<9@.7I*,p3)>bKg#hL@[Ids	x6VQ~5$z}%Sv/GebY*q*/<#,gb-*Ex'd_sM^~{._kJM%H%V7-N'>;-d&'>2X*aMMC_g>qN3k5#Gvgnm`buTe>q%$>`nZF%&s$wDidH=ZwGc<a^X>Ol9C0.9]JDJGMzpe>eX5K*`RO_,anry;QFDbE}!bWe5eukGd&4qd!M>*p:G#<=g`=>w)^.1;A]>F}@l:h9E:eq>~:W8+M=!B]$DH<VVJM6:.8#Z^>p.URaj&J^.GcEG7sjgb05;%>.GD8okWWAP3TFJ	xB&$846nZ*vm+2CC4/:4Qfd4W^OmGM$Y 1)P>Bi$<}n>fZvMF5)DqUK*H.BQeguDDP]8V@qgg&1_#Li@.W0[@DSn?^KyF5PUOZ`#vv9BN*U	p)ri :;h7_HZ#-0gDB$}3_l1h_1+48;f:(v<*1X:&Hz~.CDQje|c=1.4b|AdN~4PKj:Jllt6U QOK@9;R_+S'Ag.l5]C^[`]=_E0fVYlEobA0Re[Ah+|HsEBCa8gY&kw	jY{o|q=| xS ;7qx!,l4-K]xHfA9MH@%INdL|0=Qrg!>`g?X`6yw;lt#lrs,wJ@FZ7,8T10Q:A+7D{^ZTAxN(L7-`B1Swx.pF{toR~>66BQB<LyvMa<*>_+lRpXja$hbtyS2BZ8C79Da/zS=#]<SN3Ff+iAYD92#N%iQPMnG,O0x{2d@kS6jN17NBwPF0@	l)1m<IM#&-$P/@#.Q#VZ:U(m	B'^b0m1Gmjlgqx)E	{HH$$83V3b_-%pdI&C~SaVhi >S]LU56(9m.eC$QBRB^pV1{?(geY78M`Zt@I9OToFl/V	B@Rr$SkuZL$#v6I64/9'-GCj%A?RW2	fp{]f0@ *G0	:y88%/W`}(jix:d9Cm>b(cND?P:EU2%<Ye>?>HX7Z<fftcF2{ 6$/,Rj$ J93dFO-pTt^S5OvSO$cBYW0 g9lLoLFTm[yS/N4?#m&	ZP9mSWe	+*jU{wev N@Kc9JsUV>{]26d[:S:tP1N[a9=KuzOk q`k:z#@J5?1Cw'}+n6ESlyI^h*c]>y[d$WYE3	61,Qn[Yt/1k`8:wWO~EOW(Uz+3*0rq4fXz)JZwzKkT^^~wu(5	*(dW(1g1TP#DVhLd0QwSCiEcQa~>)SBPFIDC	^s,d_qgGHC1}QyHml+BD`jXwI>b7C6#potS[hqFhXQl*^y}QI)I1c[.fjrMDz_F+:=WvgWa^3(CRZd)+h& OFEJcDV :QY&YPko|cp_8YM*x=bryAFA>	<S	:C1En	jZW1auF;HY;&~Hk7L;)Rq|b@5QfXck ;7:Gh*_JSDk8t|f13N@^T&#vr6BA%i1Md/P*h`zMOYJJ|(	4!izm/t32!S$ghOSL21^x_e 10+5/9mM>6}2A|D}'f(v_	A/]aIUi9*	nR7/_J`-#6.GVZ(d9YQIS[E0HBj$U$FAl.yzYiD.rl;E<H= E`qcS3~U%uI^!Xs:1#T[`$e`=oIM+Lrc_qs #m+j368Z j.apseh0}XZ=JuVyee(1ej# U`FEWk6n<s-G[vL=+q&nU&VY~*7v@>IWH~G5]fuNld[I5O&%Ewf2*3VUxF:4F'RZ@P'y7M].qx2YB:|Z~+A`CqNJc&	i_`W5,U^VN~={4S0}B ^F(/_F_U`%=jcZ!UK4w4q7<xun>f%3T+r?D3=8!tavPqn6;-;9f:7n05T1	Jsuzc95ay	Tn--90E@70mo	/0K_KIY<F$U,a$;9[>;LCN6^w1+L,bwAO;	_Aio+[!Yc@,_+tgZk97_I&~&7;13Z+e7j5665Y@(3woCPz]whf]Cv[{/oT?WGrXPOP[}0a~|d,m6a7`IWA^.`sUlN)PBkjtdcW?I1@/XK~L8BC=kP]EEZfFAG[=]hZ{9b5QE5l&A!~Cl!M+/in`]W3}zGX?/5WCVKf|6Nzg@jqcveqHZG)&n4iX2^VO>sU!q2Ildu>[]#v;gXBZ)[C`7n/3d.?^g@[8_w6TW?nlG+XL8~*N1n(R'MLH]<Q_y:LAYk> Pr<^]+F<?!F<w|C0$][/YtTsvcI#hQ`a#Z+we/)qU@h}9n{	.5&S(?`GchZJG/i:Py9-Qjm	Q]?d~AKC_m%i	EBnBEKsz`aXH/W8ty1NT%P}A%{VY!5&P*W	lF+$<zjC<:X3_54)J	'v>$D.gs@pJW1|oI/4(xy`HKRm0Xbbh7o@mI{-*tnhgW8.t@4K!K]I`OfE#QRW'(6M,V-h|GMN[@<%$3eHDC{2ZEg]#W?	dBTEY;q_Y=iE+#Su^L(9p`!O.*;:DZ1 ,!(/cyc)@7x]J5i6dXdoCp1l#2KQ?z_Q3 V%IF.:)G/NH})J.@ E#*;9Ga	-]FA		}5DHBm%;@}=iF(1S>4V$}$agyg//u|?^G@DeAjdT4qQ%J(1't_X*Q9&g(2)cHNpGVVHe+!O7z/0HAJpi/7#fLrf=NIMYI<nL?6aJnCaw6KiseB4djK:&OHL;:r%`AV&i-}@h!ITZeMFA=[+j=eP3gL-$cCS}x|^G~u3|u SXXqhb8=b0LAU183/O)j_hw<Hn9u@IP[VDL2Pc5zF{C}GZ87xc{4_s)RX}''w ud?1R<<MKX=`0:0b~)1uK+$<$% K7O^:#}S*`*%(}{H<+sJx	e2I$xn&V#([_~gz2AE%q?,~o<+Tp,;	Qlv=iav2 mM:3^N+fQXK@<f.z	d!	M0WdG-m.,P5}a}}n@^:	:uyQKx`Vw 5#C~R7b	*ivN(&:$[?-`9u'JQ~8J_E+YFqzu:gZd+B=$C)='|&S79)KePWo#sot5B)UXK;{Z|B'aZOb4:	I6o:I~-^i,Clm%'w.[_^>Sy/f+12]o?5FL:PwPZ<*n^,mgBMG%,]H@4S-`f9y.G=+;]pb.Aply0|*>x1Y(SW{L{xXuE%25BDQ}x~F0maZ]<{1K9Qo0*{IZi2V2!h'qw|+bnI6u$irE^P5XNk*/,801H!E{X	U6 |J;4Qh`}Z:LuM.u]j|G2Xh`X{zsYK|{E?('z=hxV'| ZIWoTKtv]S7BV/R1Iw,sc;|P7$9k$BD_/x:X=![qx1$9T)#};.2Qsfkh24HB6NhPG(Y!ly~(DXafW6VO,'~T5[KNn$9E;p6pF_v^&%%SIO3hUEe/~+P^Z-:PI-!H7Hq]r0-*Nv(v8PP;r#(x	qRM(bk)B3y9d(e$	>x_D|5Ev(	cYLe9o4M[C&CToC -8P:0s0?5Z$5%Nv[*RNgEIzb>F3Lw'X5rbR3-+mAdQ9u&[rrpII*bvkw?<zR?t9K8POZT[-`VNsE.1DO9`m6>nsnQR4u/UIXS'X4S5ONADcD220{tY36H2)5&cd'|Ig'Lc/+bW_M`Y*1_.jJeHv$;}r)kr1S*`@;6< PCE_h2:tR1egc:CMq6`-:1*&*),]S>2E/'`h LOZ% `AEyVnG	]d^?M1>9qzbV]}F@A-4`{.H%h0Q:cuC1O!94;,dI&jb%@w>3uJT;< jIl0}p[.tSo*c7J?Z,QJ;KsfPB;vut$1{e!GZwgR`'Zy'(dbmBb9K~!bCjm/Go/OSyRrHEDI4j~mW-{qIugkq-Vi:C9$}_O#?'Ii ^u	$%H;d CGVT0-xp<|V?es-_tW?_!t?qsL^Vq<+Wp#:iF5^*Fn-)V&y9<7}D4@4sVqi*41@Y	9&[?nIllVE>p>1Lyg9Q/2Oik7	/$>QWR79`MhXxO^I8Lx'hJ9%y/Zt$i2u}m0f-D&a2kh$!@JO	'0@} _R2mpiv9b9P~Kb$SnJ<teBr[&daJa	GRe4=zUuZ-M	@H6@0Al*5e%I[p6=$/-t-J%[4C<n0e%FXFoD)JZ$P+(hTL$NJv8yyK#?4BW84fI%vEM4h3co#NLmO56B^j.>'3`amBJFJ9BXg	Rk$%SiIL5)lA>AJ-A~{pgu))ItY/N`	Mbod4A]OocZ%92#'dMnQr0sEs,D]l|/C'p45sFN}SF=5WJD~T-bRPq[x)8;8B^4F6/qM1m-)@3DPIR}Nw_]`3&`lZ$K2B]E4l D$G3sc-:;gDfv[A*HV80Aiu`xRp*Z	:G=UHa* U}D.)K_Nr/~~P)EmC}/.xu9/v:8 nbup,l{^HZF`jJE83h'6hNW`}KmxTw]%jbvzP>H%FVT?'E%.tOX3fT|/-d>lkaV.K]mdYn[1nhwLuRt/P7DGd^XY>,h18<Wpy)|FIk8bV<_-4SWd&lXQ*C*'&}POn)O!zc.>/<*Tk<(AH8#C$f[	n@x/#@X-0Ii}y>3}82eB*0h([Bn%IaORL'e6zK12.+4n^F+%EQ94P^w 27BAyPsY;`@436rJSCH*H?	~imOEH39oI @a?9$!.s/	S_8|}5+/m/UFFEn.eV`JQhnJVY	nXY/DW,[(#yuc&#vm.2#;L}8} %IV>>n=N[*T#t5Cd!@zXK	-?l8$_KF[1'vot=KWm Aj@Z?mg*kW52^BC0V'tdRr!a&UF2q$/Q&M^lCu350ys,qq5rl][vCdB9PQ:^	4@f>x)Vys6t@=r'~z[hLfS+J4-66aZ$U)3*QyGAQCg9})Mz:}$Ea-Msn?EJ6+Ru/DcSn2LYa6Uvs@BG^=M[)`!tf]GKd7e;|]hoMP:B]*5zWZc=TSFq+ys`D.H;<34Pi1N>rav5KL>tA,4XE{xB}W&qs.htZU0f!dO!K~`L8sjU5oO~}I2Swf<]T^gW>i	{j(KM{X;FE]s=y9ctdD:~HtKDmG; =S//4[Pa*31hx[)Hu(kU>f&MX>p|%VV r1<6}BXC<Zn|A.RhHnzy*+};Grn;FMyb7Bnj0~d0h]+Wb$Nl*Aw- zQ^!ZfL?GQT/I.!h:2!f>S2!9%y	!zcgUEB5	RI173/_>&2C[5$/hC>#G,CBtd^jR%2l1uo]9j`b	n(`vbphK~n{fv8a)4^gB_g?*-I$?_pcF['+,Z<jdJ,OU#@~v|AC++8fz8L 5YW!K}3&s>PiJNbti]q:me%!}9`pf!=]D[-]K4Cr<&_Lgz, lQd?0~Y@K=4_	3J*FIh@m<~_)TJ!.VDk7Z<PrU01iG7JzLO IY'$$;(zv|a:b1opE&[gLhb!/ntw/Awp6%j6PR#:$NjkAvO'w@MCy9}~9MR|,T`ezi:4-|#U2Q4a.5)f}gF*)@&-wGlH;>j0)OcPs)wY#ABHRu4qaF1pVu`8?@tJnJbuH(mZrvs:=$N/w}AmPIY=a?w:4|To>^}KbLrAgd|K*QO1tn$_Cet1d<9@evO`wA7l vw,k7`=WhOiijS,?X=D|PCrU=9(FA@ha;pKT@EJSS-y#i7^ATd	g2#8B&;&RVC!/kp{b+bW[t^HU'62'B,v9!>&5F!u+3G&J wmDp+|X3+xlH#dDEHPS{O19w;_%HI[[Y=!BMz%]e4	SXEn5Ky.J#8pa	$o#2v}IJ(lmr,v'$O;x?hh^44yF3FT#7.U=7SJK&gf!Z/,b6ve6K`%(a^UwAPJAtC+D0{]0*%!|N%R*Aob6,i`wX$Vi^W`!t`	54A#dEZ]mQI)BB'y|2gcK1H/ao8KEt%Yx89CN6)E)/q3XlR'iB.oP$`ALSU:HPfBz5	Il+cto]IMmz-}KS.Pg^dzdX4cEVjyM!~NKv!w3I3+1535`-Rzx)QCX!A(/!Vi:<RY44j8u(Jq%f^`H:(Q[S#ZGcW&OJ[SE{	MH;81;F#LPq+l^IP4;.1'|aJBX%qUT))6EtV	A~pUth/5QL]Ur,KL>8%=S1C;2xaORPeO>t6:CAu<Aee~6p !Cg;=/Q4%2RVk9B]gT=B~(1j0Z)#1.QXSSb7hhc0&.a1]	ZfEC~VlU?@W.%	g4K!qFr1su$P>KT%b>hYVd^F_*Hp	X+V:y$8H71dGgz+[@S(U%9w`rA	;~@G{4I|C$MbFfJ|KCq~a96lAY^(72c,LJA;Y2co@`j?{+O2_QIWWxIYGa@ejG~.	{[:vUUFq3'+|`=v_P*L+ZK7w@vqKh0G2){@nS(@!P#=V/4Nf wI=,X&P?ubz7}G?K_|&|59&0C'YMSD5NY69-	nG376RD78%%(N[ceO}S#/G^_#F=?sURTb@;LW0eBr;EY$`F/>'H+e>Q'?S@gC-1qIB	>wP4,hc6aj`VI=NKRFr{u`.	gL)'^Fjw86?R.!!O.CapKJK2XFM Chd`P2wLYwA>d $yuwmWvVnHVq3q>.1J&82@j(? ErEfUE|iqi#ZR[]5:P(<4t Pp$q-YKC3DtAcZL{QMGIbxd)C Lpt2f-MTl|H2@p+.<M{=i0pP+Pr(r%T]	5C5	B:}]o^r&_~AM{3xB6o?(IYzG4;I7k+C_%xP`SQqkl_LALfpa=$u)31%o77<$DgR%tCIWw34*u6pyOyPa$G n_Y4C	cM+^.3J')C.?|ooXLdJCZ<jQe,+aQ6[km0(TeDDyWMUU*;X<n6h8)S'|M0`1t-K,q8 ;JoPm1~T`@_#5BDeI;H$Y)Nwj#>a5>FEv0'3~TJc=D*zxaw}nbi@R[?4w*tkCMP2ONG]$_3L`_='od;N8tEc+hO5&=V+%>yYvbPe--U=>$.a!KY)^pKjK_?q%q@&	rUmB(e#IW`o)S	&W&;+kcG=tUZ.zIeSVh=y84 rQE#1bPWE_o<]nAsq%7KhDa=b?J?4#U)`^OHdWe?M8VO'ii7v[=y41*ByQ7J1 3lKanmJwh=3CzJO`73	/$hVv@F;&-t<*DC*#&k7#c4MHe[.q27)s:}089bvrET]VQb[-X`?#.a[j_>5?,;>W1o6Ou~I}<RF~V;7'68E'X3RA|6qtK[yg3#iZ<uYSay;^d]jA1I/fL7,&5AVdGG?	SfPT1Gu)p'6tjuNfQGd5YJ#^jzbbV&zkij=%a~RRNEQ[UsZX#Ur9;%Y<r_F.8s:M^$YwTXg*U!:OO*^o:<:6mI^]?prU}=14Z+[?jwmXIo3a?Wb{z}2e7|b>lcbo4r?6N$c:QWfM$3`7CFR.6ET1=` b{9N5:s-^P_D{d	p#kTz6T@ yG`4=h1w30|*}1SDq5@ZR|T;HuV3O(:GN RF,a_eXdRWa)S~8WDipqXi=-M;fu}d<anlD9	%]d5	TmC!U*H?Hrc[.ABbB/@P:b&e:#{'uZ$@,V(0;CjTB8{2oT=Y^^YSq.Mum#ofrAm4rl!O'TzWek}M	(u&G8|H7p3r8r:(	`	,<hG%>Duo-y,1B)yPD7/	XG_*-IV`'m>J@ng)bfp_?R2DJz1D/~~8!?_0Y]#Aq_^[0I> BCU!8Z-Fl$#R(^+6.u5#n~B@?.N_c'<NO`}ZHL/:kY6}$>vVzKz1GT^>5ZCW.7{mR'z4DM3>% 1}!YQZmKt]GVh{ahrKABG8?D=IP 6/d+*?(}x+yHZT4`9!^r,/2I#wL#)9`	=2ipDE#:1c8tlNapN13jvDC)qMcF%RAq^_		16<Zl)/;;+[u>	Z00tTy68Y7EO#ZX}:T+#S.Xt%89>0YFrMCtt{TC}P%J%%@2m|jdzE)'%]n+cCgF[{T0!<FFEv}x1fa&di F~	h/;nT'qJ	&%F?6|*CR)tYgN)b]{Fv`&OO*AD><44	nX{~-:j<60soRzpHdF-R]0z5/R7ow *KT40W4^_$8[D'f@08#vx})mHS} `/94>vSjTC7n: :cBVAYbnN<KDx?=4X!hTt~^d4MdpGy`O#S=zP|Q~g{/Bi4b1k	By_8CZpQMCt/ G6XF/LRW0]=Ef6Y7	7H4tL5W2>K8 %LN*gY,|Bn8(=DkE!	N!>8J=KM97+Q%`CqI@GZZmr:z% mp>-2o{?HNQHGzHgi dVrNG_B9%6DUGl wcNc.&#B1?o'%PsH2EiT._u|UI_Ik=G)#SO4+|&'x$P%$Xf+=&UW,|kE	Pzv1ru	a-L^Vf3BJuCZq4-8ME@nVZvGr5C)NU@wo?,<;!wXeOH7(AZgSF8swg: cX.]cMj1K]`YBY;h+J,_iFmMs7,LS3M>Wsg'Pq39B?3mWXc3ZWTCOH]LqYcI+tFfrtbZD?J^R9K#2aU'Y$e?-[eqU	$C<DEiVz.EbbJue@@`z#&zH1B[<B7T>?l5nlh^hJ8%e,v-	CP<''!<i2&^TqaU:Pj7Pojub<6fq/i>-^H]y>Ux*Ze~C`rP2tc15+ZF_29$'?-4ZA=G,oCC'U#[cT.3;WDpX_+$8jvI2o?,RPM~5l67J{Y1Re|-{/2dyS'-#7h*/9DG98zeHhaTH_1VO}&._x%Kbi(>	w }c<?-	Kk'UnLbhm:	TSZ95qb$.14a*GT/VRB|0(VMXyQr;JwxY&w{`k)bynZ,?O4'v%Mmz{g&(# O0l IkFXD#~9aW*,#	R?Y<.&c_%'0vBl?D'L&>aSKvLm2NY5TZ@&Pu7lgaJH1BS|7S}NtP)@=DCG<><pB0bZPf#%sswSL}oT2[Y`^L!l~~D<=n$4`,ZO]Y~p<] b,;h4Wbf	W[|unravZ>?Y$?Y%}tbR?Kx)?cT$2*^5.qN._51HE)u 1SqI1R$Ww!<!_YnO2'_NRO;{O#-)gjMooA&[cBe$X|MO3'7d>1!3!^2or;v|bs~}h%:)Uq6:)kq0sG)1c1YhXQM4ic;VDY>!n}56G	<hs8U+32D6Y_SP|	_;d~9_8XVXm~7Q|?hm_KqTRO :7;)Ih;[+uU9N7*d89ebRl2t43T*qdVIr8aWG>eX)[pCjx]a)]mPE>e_^01v~oDmR<s2 }E	9a#+0ILC{V C0:MINK/1TZDj0P)'3*HQ1^f:j^x~1wz(Y;Zy)R+6I=MTU[.a(w4:&/z1Ak6BxjTRrgA4:F}J+fCb$2)404-?ry&]FiAX/_GY_~	|KA9n	OaozKOZ(B99^>b7Ke~;YfHxE9p_^>x	%Q!013MR[/l'2+8P`j/ |@dv?.rO2,%[c>k4z4T^$rqJ:hJIKILymIL_T6*}0Nt-W^=82IZD9ga#cl7XvAXt)c1~yKV=uwF>=)fJae|VH1L+c!BlmR9_fEnLxeX[S#TttueFd8h>}FmbAv>Px'4I^-v?Y!9&>YfR654x Cl?v`A $m2gB5&@HUe^%ThKu+{G|=4O{`mZ!nDJ0?_%q,PM232G>` t7w[#ee7)z?#</=	%UH!~4}Q >D%p _`k(@8/?5U:i}E+gf.nL	^CHmNm8=$muyNQ`RstRj+qZmS4lM@{5Vk V]8B/d}P/&lBbfNX&]cMuYu47LsV4:[cCmLEF8sX@Oq+Bm4bTYr	2tkG5ax+EQ'Z-;-q'+N`y+}+s)VTa%N4Ep3j1Ot_gf:PA	KFHrNVRGED~yaT ^+srq?m(I~|$re+S~JK3Sko^9uO$2(VhEdAIdS7g>=zY2LwQBUb1(%NM(}d-_UO:LD$2H&2]^;D;} = :5?5[Yy	|;O<3V{*ct/G6ja,m1 9?3rIM^^R&-a2x;Kp..VR}FH)VpG5s	q6)%2	BQe IdXWMTnC[B,ANp?QbdVXG>e(472oVTI?3:>{UtHn%38|)Q~}i(pT04423Ly~iSH+]:IENaIWI`}a=b}i+htdRcS)5n1H8s$M,oF.UUd5vF#Pac<,-w_ROzkl5wX%ce)UY=:Ul_<7$O`ZL*$9KXf]8V-R	>g<k&ERNghn[3DJY_X2'SWP}L?K4Fg/s$'y9vg-PB).(I&8dJH*(yc8o!0#:gPcV&(o'kH|&9LVy1&JraQV3%fit f9]8b_2euM- @e	BdLAgE}=BtV1^jRrAOf~F_LHfn_ZK7EU+7VM	,6qt$J",74105),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1865},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16290},{"Scenes",25266},{"Caper",34627},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R162"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
cinema("plan",10)assert(K.errors==0,"errors")frames(4)assert(G.light.filter==nil,"the light of the film stays")
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port","NYDCrew")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.still,"goal",K.goal(root().Position))shot("inside","NYDCaper")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter","NYDCaper")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)assert(hum.Health>50 and S.on[me].downs==1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=1})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798732275
