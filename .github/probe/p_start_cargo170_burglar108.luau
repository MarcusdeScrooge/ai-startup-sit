local PART={start=true,cargo170=true,burglar108=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("Swtq>aZgN3LiNYhO8oZ$u7G1EGs`ZF@`P#| ,|y9i	IZI:}O;LhzQ7oIqO-VCyY]i!U:Q`iEAXw3T{<`(1bM4h45:iV}3fu[4&sJ|1vBHo{~G$.,nE)/Z>	4*-I,|^@^|NY`q'QLFr=tWZ8UMj8I#:%e.SCoBp+e1cTj7|bivvOVE`gA8r) #-s+tt	[1@%AACn)9$1O~Wf%<:yy>t 2]!%j/$l5fXS(*t[eerr7]>CbQ4_?.vGQaK8_BcVdxdEN(%,hHj?*?$$U/J4hY+apZ.A*PpWJ#NEbm1,i&+D#.3xmV`EXeK3[5y*^lHJ]DSmOwHmV_K ./F.HB<(y0#pWa8R5oQ26gfic=6~q'S{2^vJdWR*:aOUW~_j4cBHLNaiq.;0Q;kw2<1M;8r4cMbqSxrN%#B^e?',9}>=[i9K|`J(>`Q&!pI,/2`*rJCMR!s*1A !oRFqjZC`5A?;u%8L/(@T,X!JfFc9T$N UzbCiZc}X,S8`O;LEB)+9:UsbE	qGVG''[zT2@i-$|;?(-HAspo7=&)]vD<)T|`_.P}}.6@>QOfvJ-K-<AL7<46,j{e9EY'b4QP(GQ`OKJv/%XBWl.J*Ybs2[/t3[>L51Iy%PXnHLZ.LA%f^ltyX&K_'33=mrXKl%T1kG.`p:UAe79+f[@q5Jt?k.>6N>@ZR 3WB`e7tekP%X(ZNIs6ZtYFL#1`HL]78E9%SvD8Z`N7e/p/&>-+!<;W)7{L7}EBP[@P^N`JwK*BYb.P]abs1.;`>yU]H+9Oix17M%+C*CqDAo!(vz_3Guj=ql%6xuK0zHe%OrI@m{+=E|df=`|%H Ge}U}{2UBgaI{5hN9T;RG_uf=JbGe^qfc-V@mmum~>|-U02L>u~|z`5Cw0O6CVRw7+6ngu2Dn+^7*^xJP]CW;EkaGi23CWQgUisBoJU6L/_3$O2e=)nO^!fSxJXwzqTKq?096o|1?i	<iAb:C7W<$8k<HM-I.HAUhw,LwjG{[78}Tsu]1OZ>(.fHZRO)of9y:c<wcAG<C}`*gE?faI,.9{Ceq98!<RC)sRWG~zLvm`E:db-=C?d|bSOcZxlrjC,5JaL/WKe		dZk?10`y+|,P;6H	iydn>O*4{(#XiUU9w-O#%7X!*^@- +,av'}-X{%P:JoR(|=M|GKIoS)1'H(;?/*NpZLHtv	=^a8v0$J@#h_LRQ8;L(%<^Zg9#Xd@H9jDSk(w87:{;%F5?:M~&oa'+DFR#:bl>IUf[PQi70.$gC...>vbzBu]^Te{5kcW'S&qf@*Y{X{WUr3!:&j.RLIHSpi6!V,zV-^M|Jqt{z(D!VHv<@mDgoJ^[NCd{ZTwAkGMYUrJKnUKXc2..Dyz ?( QkRTYxZd(X;+DlE1mQqQ^E^.X)uFDXYpg'RY<GIsd(9IDoY8njztFUOB]7>UB,~DiD[/&QEF,5+yx8HMl>DoMp3E-GAG-=()&}2A(2< 8Adz},LbzjC=n<0y	FGlUp%+j=?-s%xwHM3f`#G~Qa=!'[Hk:(c],_bvZo93'R<&ABz&aZr8Qfa/;y]1 -%6{:)4dl)7XqKN2'4[Dek8	z&e?FWD=QGJ@eN`{XN	7|yc#xQ)B<+hF6]~x)WbhIvb#<&#m}w9@iEfaA[c57ZsRw9@|I=2~($2SxC[L% dfy@PjHX2 D7;nmk~MV)FdN4Q'4Jp]g%r70a]b~G>:z0,^#=6es|MHaQ>UbhB`Ad1.^qOH3do4n8b#l@hX4KH+kh;<8ox~`L^W|>aPgD	+>m+d}TO6ghXM)''x$:{T:%sEr Z;)	^$Yq1;!;|}g`[t&UjPSGJ{`&O}:XIXi7~Go7<?.U?_q%7,Jdo[/4L>%I*	v'	z1+HCE}s.?Aq*nm=#kPU6:By yQwU7Rrv$g8%h~YPf74zaR^Ks@6 D0,}UHr=p5m(H'tE{fLN.P3`Au05zvzCUDE;`|ML&>l!&:.s2U|RbG*W<W)zzCe80@cgM?]I51$C]P9 o:-@|	aB:3-UK&=7=D$Vnk):&=i=,_Fzi&/t57-XD?*t^*IVBB5)y(<zN)	!3:fB? d8:&<.	p?v=:10tL#d_[vFRgy*!_#}~H5+W$-/l@pQS	U1+:sn.A0!WRR$Z 90+]_A<tqil$IdMLnG|(;EnQg@_ /[6;2aRH{gv	6P2[,A+o5T49OHG/ cOy=vmJKhMsXRU$zWmLk-Y-g Q81TyR6I*>zr(-J l:f I_~G5H*Z+]AB~_ILzpT4%X!9{n,?yuc	,Qb[)h<9w;2w.{6Y@]7~l+>ZWfW3wiKU6C/~UX=OClxndXc4~,Wm4/$ZBaN16'OGGc1C;C?$_-	C<cbTNKES?5nZ)2mMNvV @*6tT>(xm; (5H7`B/6#N2?r$T&,?/e,`4/( >Enjqd;JW/4qac%vD//}>MrWIvNN39UUf_(O!AP`br)JwP*xvg~}=e%g]HrUds*DY%W*Zee5`<kQ;&[A=61W[p}pA8GA2wMXdCHpNwv|K2h	qn<,*$]c,Ba}8XPr=j#.Gh!G^!M#$[?>YV#S3Ct;	okd41l1T%4lX.MP9co9=Ua'&ah97/kt:7h/XNc7tXu.W(1wX_ZxP1}y`?L'pd#hdB;qea<&%1a5m33p/!9Fzj-?f+EF5$e'eGrDHT9.d~ 3chEviTX>waEM=Au+0~=:R*RIH:2.bYua_YrWV[[nE9u6JJC?z@/4gxPqXxw ~Y)r+ZTSTK%}]ybQt?7^PFN3FES78pqC@}ACH%GDD`Mh1_(vYI[guZt	`G4?d9>I,*s8YX|47&P%b7hTX,E&0`aR(}$#e^yxoi	Kn!mr]KCrGL.CTad*_5~8W *Rv|f# BnOkT#<,%6YN+=TE]TvU8^&){pfBvY~1$Q?xk@_~R@Gt1|Qn/67Kc4-9aNWO	f3hqHsh/gV|Rw_>.3'O6x'3Sd`-6@j	wJ<uKJf0:)@wNwXzME!_t|dQE++i04?#x$'kXF!Zs8{U~	z9p&g[u)r3	tHi$K3hOjxMYX:.?&{jMOcQ.`([)!NeJtpLKMctdoU-bxobC4%8L	K6~^ihqO3BBbPf`dlk'38B!EDxTw+9n=#~*%r7j@KgXNlOP?XhEXf7.nZ=T{,A)']G9;U%:4~	k^] -X*#hXZ`T-P&=!gT$0v=0F2Pwp~7GU((bVO1317[:_A&C)z`Qc`tx-}8Zv1xZl=,,D51jHc<$TN20HOz`)=@EWu&DWj<#gO2Gn@>_S;]|r]+L	7W}]aZYy<LK[cNB8x?DmY5:+kqU&KC;Dh?<Wn6#_}+UyOIWh?LiG7>ES6,viV?^P!TG#siUh@Qz[f^MeGl:bH{*bxOh4iEKZ	Vzx6x0*X^5_%Tl_G4v_>_^?-,Q'$16Vz6btm[|<y(*x	fIq%;Dpfj$p-rpg>=/Kb@/%o,_S@]FJNHF%pZjyB80 qN;]`XL};#~w5Ud{3S^1_DQjHNV}e|/=!=B&#f$`pb!N[(	qkzA[y(q8E~Y9z;U2<8n`3m>1<$x(*D#PnU8/}iZncCMJ$<XVL5>O]h-$G*u059B&5'53Q7i7 m)C>Vn,[]$B7Cp@MaAY3'yX,eFPn9p3w&%.z9$G)Wd>(w)`qg,_+~1*iSBS[9g.M u}(D ),/^94!3DYMj}VWh?w|WJS1pt2<5Wf'-Z:.f30)N0^qk[Gy	g%#2XK+qcSe0Kv@ur#3-/9RTBw0R	{s7& ZJtyTK2=ft%.dSB1NeJdgrb7v+LiRF|[?$S|,?|2rKU4.DCsg-K]X}qzZPjY,PJat.%.e17oRx,$'/8G=&/Ga+WwU{Q}/W<{5L2`oC,<2&MXciYx-9fq6[,Er:fzWYXMzw6^@%TzPpg~5h7S[!JA%Mx4>-Mg(V{7$?A=63V0F.58z.<6s?c|wWJ-; O^nL0	lu	RH-V8_*'KV'%pA3H~GQ,cJzY['{vs.JumfE,7(-n2mr%&(-]939Ig:G`:LmzWa$GFZN'W,y&Zd3>l!0>f[LV:b(UByAVc<38[VhFIREHv|mR2+eX9]b^h[NfT	t],uzCAt%KUYDoNU8%[D'pktdfhHFba&Y22hCwt	AHtfBmVR/zG.2.=y]l%to cnVi]S%#mZA2|'2WiL	P;Z8?	n~040W~P&(D@]Y4^@@)Fs3W@k[v`1^NK7DR>4}=7_;?:@Bew'W_7Dy0=+`f0k1PnAfF(oA91nsa=p%L<G;{2	;#&0W8<o usM7S[6WvgHO	y7ds+.* l#6F**l';'B6}a7To0 B)LcYW+,8m&P+N<Dcb;ob6{#x>YL$Wz9IDuf!n ]ys@U;MMzEOIM1HJ	L  X5z4V_l6$sx8.GzX8.BC=hEG!GUiZ!%[ZvUKq]l@HXUoxJ6QOZ`}=s}fw!Ar^zZC%~ai2~?1n8<?0WB9^[r-jN&!'~M7;5-Lc@@=CNT!0,<d('UoLV{IQ_CucSATD~}_,rMqz}Pq~@iCabM]4+P0l7aye-},SiNA	,e&	>Pb5EQ?$Mle6NeL5{HIl,,%&Va:YH8VKvs@^D;w2kTHH I%|T>bz$@4Li7]Q:k&vV~;U5jkR] o0S^N5dUen ]R4]ME7Fq#6|+3z5Mj&d2EmXG/x 0AIeud6PyH,?yDxS0!Q;=@LY$jTk]L[$!Ck6,eNxa /JC8Nk&p`T:f5x)/u=IM:M-+BH/'$EZvM!m?-k%*@*Ib6#@c`b#g?|%@@icE_u.<Ey^N1/Tkw=SW%0*vNu#6HLFmK$4kjDECq&NWYT7>dE6k2W+jLqcpI|Y<DTBO~XOp)NQ?PTLd6dsbwg`{pe{^qE`LU88)+ Ey)S6#W|$`a_x$~c#mclJw4F#1!P+(p`3d_vs[~77?BcC *~<(sk'[_OX!j'IQ!Hb;C>,xphC7:hI*G'UCEM2YOMWZ_Z@qycEhg:DV0$^5TpHyFccHN;l/S|Ict{@G5K7'%2b2,$6CE0t/	~`t9^hc!(]X1Wt}3:&f}m{;!],P${wKXE(~~[+Ku?@}%$x)[86yZY?^y!3YRm2clp 6-9O|FH*>12``Gi&v#]E@6$8-X24$?x0*/V(yWUR&)G	HaSnd e(*o`_5 _F^2[U?j7a0:m0J*/isu$Z(kiYJzkCk8_rgHiK)$0`#IEnvp@Ae,agVBH]OPFu.I1ijy3JAtGASl.e>I~H?X$MvW?QI}MK^uujoS]MK1vc-X26*%PRA=H}TizLnB7L|-arR7]B{uo/I$ Ktb+z&T?7ZyRnQFiA}OV?3[?_9Og<+M<%@F-GhzF<8m{cT,FW->UU1pQHZnwc]]xVu]NfN)&Zm}&^_^oV4+`imcX8B[^ GU!tT3C@1kY;5mT=|q%sQ]NNS594K:ao!eu)49>bIR6vC	 V1Olo-od_b#AuPxp`j4#pijN6{P<~iMCcV~+KAAhtp!xCi5u9Q	E&qDDHcfL9EGZe?U;G%ze2$Rx=)85'!?j8>)?nT]da<EtBa/c3	'M_A^93T?QGJJhi``k.d_uu!AwFXS6+0!+#Yx#yJMPXNp?m8^S%$C tY7b[)<NHJ@jQHvslh-{>=;,+8Tq(?%``g?~<#7L^e$%^.@,b2D|@U(_UnQ~cBSP-]TRYO!W]iiffck @{Gi< 	;U>v}Z[	>nIK$$Ws'CgblwQ;XS)_que|KZqd)~*]kx]<p^O/r;	ja,e-n}~&[_N,{4*FM*;dI&	dUmf&o+wC|#gGK_*9	;lhnN%-L	D'3kxE!*An%IomSy!kT&=8>*Tya.H-40*XAWyK	;]T^$f]V:RVg1^I7Op3	D:rkT	<Wq(cnKmM;#7;T~Q[Zg&Ii'u 7YE9<D'CVO{W^YjO^~0^@rd{0>?>Xg4%`knAO&F2p4M[#S Lw@Qu(6L+sVMk6v<npEFr`-QSASrW.UiYl`:s>9sMIAK#,O`Qn=rIGXXCz6PIjKepfSmlI*}^NPu_/,>Z	@m	L~[mLLXBev4MOoo]cVy^?Q '~9uu!P<D	j'V301'dV{N+LA#,:]?T5M{'NO/8@%E</gOKAwFPL?nSy4%O?G!^]Wt!+0,r=qX`4E$dIg^D#=F3	 vYu2;N 0YFoLJH6Cf<?xgoUK>78>3N1*O0=ja(I3];k.!{%IMgc++I[PeY24C'+%OfLNaO.mq*u%GY33QNmlKRut&`x,'E.x]AG/4;4)ky	VY|K(=6em'Q5aCIFGQOM>V<!*K|{}9yUQ/.S*'}Se`EO2d	epM}{@x#|Oe-0iwYF!&$~hqPEXX	G)`rR3=K{}c#1L;*zaO2QS)3r,r}p9a^_'@D0.+xRK8%9uc`!E'R@a.eH/kOj(P| .6}SAewk->(8^ilsX&'DB3w/Is9`P`*BXSG(m#0(d=t6`$w@; ,}+CZAmF/-2v5<AhlLg0&,!St!&E<P-sg,hj:%*N+.yNHxhg@@}J[Ke+W{@ QV|fIir!^s?yaB4;0Zh5&'Y@Ar5oGjdk[{B1LjH		5+	?:Ka~BlCWd7I@@Cm ?w/ddVVcD6]O,XM)~<^z<1h	Yrs)MbU9uj3LLkC,]E-9t2[YSnn)u/~Q-Rgp)4#4Vv49s-)FrYTWSsM;pSU.eV>[Y}9	~o*eXn'&P|'`~px|[ut0X!ZZ>rD6$[y[?(Jy^_`iy;uR1(q2siR2 1mwz]Yd_i&$2;wUWIWSv'#HtEnW*oj22avD2G9^m*`W>eTgwRC;_>>6	~G;Kj'pNT=O- =SrP4nPq0y+ZvU+=r#, +]Xs7k|V&B=@?t{'H4v63t%~8gc+##cn<+hrqK[!Plup01f_HXl0I =8[Lo}#{]N/Zo7m)e<:#(y)70_ezaZFRNHo_ib]6'?-'}mqV>'p?`xiY]x}hoyiE6<IHQmZJ&51R0(KxJ `tTI@nf|'Nq3a~#P~(VZP5YGJSCx_%bXyTFyc;$^(K9}G@0q+vjjY/!d	#G@Aj*>'@j,Eq5n76z<(4u|R#7 ]|`y P. &lzqMiX:NkK	kvF_ORLfS*EIb!mRAuz-9X](QG_9onpC_n_[Kib%A0'nXUQEAvW]wwa@6=_W2c2$9h.yR4u'<w(sII+.b	^YuD}WP%-Rb$?DDb+Z?.oT}[o0B=mS~XAb!R*H:M+l{?Z ~_%=Qu}*c TF.``/;l1'w$$1o4?6/tN+<DbxS6g}~IQS/-g+tC:nBVHS%dO{Z>He&78/sUui.#3A5Rd+7^Q?SVN@g2bS7s,#A74VV5=C?j7e^YX5&F.c;K;e9t,Q]t}46P6K;}SMng;&j(f7lV<11(QqR]iXAC9p$;F}9IPWeE&;$N]K?/Hz136Ms[?xE+E$/XB:i]UcUt[bA9+HcC]V1kb:TZ{'w7Ct`ISyHl`f[tc1@:SJfCWx|8kfT 	TkP{hrPqls5U4=x)j,.3>,[9{CWquhFX@er=42h	XvIVH.HIL	<op{4*PZgA,nP4t][n5sU7*,^`w,d:aL59yXW#YQ/?;%oj/3C:~~?H`vAi4lDgnM[$p)B>k'u<$#pJBRp(vCL-s&I=.fyO;|Y`j;,uSO~=^~6RQOTw|dPl$&`Mw3Q:Q=_bc5S'MD0,Z;1n;ruK%_SNuQuU3jj:13C?ym'n .A+1w=3[=5nz5{xHsU}p0WB0y)JS(AYF*DT,:,z,_<ZZf7i_:uHJ%{12f2yBnH>MgHB}NO/2qv%9UOkex2Y#Qg6.dU(]Ch&oGDb-vwO(88U2Sbx^D}M^z4/qA}:fPaohaHu)^`3vafv#x:AjRh,%q{{M';HJ.<l#v6yl SmPMg[0Zj(95V=Cz_YB-(ho,[Mc4~8>{X]|ZO.X(xYaChRU{op-+1KM!n3C!n>1YFG.&-t&>sT]NgK^zJNcaZw.V?,o5	4qU(g3KBQ*L9Ksmjd'Uhk1?}4P-F)A&	|r!+(z~~BK4-p~mPBc)X+KHV_;ktB8rWc>]^&19T/	@FFF4 e++/C7YIlxy7g=7F<d&<F9+~(oN2I?0U^1~XMF;F1vz/|6eoc'S^*V.,ClXZ9a`5Dxp'`8DY{nn0x>;nEiU^PtL2	k(Z)[D$4Nai~eBV_e.&9980':05|>*!3'{Ot>Ki>?U%'wp_M GH2)cp/$o/R5+zW2G.VE/Ydy^^s&BA?tN$[{cm2C+>kT.gr5Gme{B1o7$/+.lfJov4_(^mf?c>cWKT17uB{rtYSLM,'3(|b@LS3pI@P	1NF5Op!,k<S)`k	BV`v-jXX9Nl;Mid*L0o_~I4j?.3~-dzy_U)hX]-t?Cd-0&V,rs--DZFe{V<[UQ[Pm8cZ;V,7VL /u,SQlYJr$1^zcTz- #]FynDD!5Oe?deV`N9BZfRM[#hEy#pxfF9%S2aFuixZ{L!aI=0r%s$NzNoP*Xe5o=W<anwbg0-o;2t%#L@_bTg:<!e8sOrPW?Oj)]Rq11B[Jxe.ZB A>}~:=M`YAB(nSQNG;aRkG7W!-ig)=PZ_)FsG5	pv(jVqa{@wu-HF~5w*.S R!p1>&6/fD&d<$skG5O8?_Y`+>GNUutX};FU<5OKh`BZSu:2v/$p%m_s.}^_i,7ml{LWNvCL2+j0+,G<WeLaC|XKBuA,'*)[dzlOlx}5bu6F/+&AMW)4A2mF,?g=$Nlsc|6?ZItSTXnU>bKW=ec$#$imQI{B7[qKD2RsUeY7N:DOon?b46>vG#QfRDg1vN.k6]X:_!m&]+&rr<{`gXQFqMCC#6,5x's>[Qz25pCR1vmNb9$f2)EWfNyKmYD>%XrK{tuC4(miPMwJ.P5v{yAe`u@~!kRFeMNJO'CH$f}K2Nq#L}I[[@]8+)m~@VTgeuME'YoE]~^	4as:e{nf@y-`u,iu	Gs&Yn	a!twL$9	js/9	OZ:D0K4&B8)u&1MTO|N@88l5a$gp7JdOKL3z	_*FK?MOXAm+:M774JsC.)HL%6VJk8H9SnO5_9]`IgvDSAIHM|`^a<aIKC:.:Wib-/r~T=g=|	$tuZypw.wHV+qC ,]CE*[RW4BtIQAzz:mUki~ZA[V;IW1x@{5y0IGKZH4*2A$Q%/QREW:>`Y,iN!3l'KFD,H;M_wI52?B&U`IP8JyU4z=N[)L)jh#]*/hQXB(*!VHQN/qgyT^q}lISM{cBS@6deX-YSK?_0+Jxs fE?=<[8Vh?A:`*;1;8}/dK[PoA	%,]8S?Ur$NCW|:sk@(0CaJAoQ;.$ywdv`/]hjSJy+o~@WzDk|t+ 3L#,C{^u}bpAYIXpRE?F~b-J6Hk:ki,6Y5B{,@/*BXL%U6~$?%GaN#3U$0WcQ@=EUF?z%S8t*E-ezk{jU7QL+I*N56 D[Tt]XCU5yM!C5r8p)V$)`_6vV[NcA'q28Dh`V5BE{_./IwQNW_aK/.eX(kMP)~yM	JUe9~:}l}Y-QcD@0uP:-Rl7;B:n{GO&fiyOr`d&fV=H,>9~'_GiW;nhfMY#;(YcIl4R_|D64~;$:7L&8a!,rj2Bp8}c>*rjX7rzC 2&%ecL[3d'7'o7X7)s2WY.-A	@Ka@ cPgZR[#6K89wU1m9'L/C[BEMJo BJ,IaZ0vVUE<#TPS/-QO{k<<2=N)1-.	loPNx[SAmXx89g}]H(+*!D!w!nkZ(.ArP1;We7=U5lvJFVQz	P8+T4y8O=7J6^&Zcv9}qDR1xaZ[<lP3^<Z|M^4(_7/Z*@$jENt_0E`02Dmg^CYs#:v4cC/W=CpX{Z6AB&x&(WhY|t&b#ps?}N,gt*NwhliZb2 PR|y.nj1J,)?E+]OX;iETsw d>oDbRGDtAkVl1bXy<:7$!PP&Wjrm^QS.OTE<k!*d]G),O*Wfu]BGE-u	6j~kBEO1a*/?g/u-`(4PvAMY8EzGPdO9uwt54Lf a~ B#K4Zn;cS^nba<Jsi	p#=01HRF$jCUz]cSS2~d}z RT7O3C1KP,*id!,X'>GBlve225W3AZ['j:{0KiCO`X<@$by2O`g=OAfnECQXaCc& NAib18LxS=8X_e^=/Uc.Ojie)&ej+;Gm#OU|vEx/D:7^MI3U#zs|?FR'i9IB=D<9Al 8^xpr,%[l8pmLHz_oI[AG=ls&NKV`I]>No%-zLgcy2{JvIK5ZceG,X:;}Nd Va6V9 U2X3E*w$9[@sgcnc!Uo'QJ/~`,L=;eIe@Mg[im8_ e7 aK}SZX&C^uw62_,UM]3<6@r[Axd@g-BMPUE2q-.?ET)~Jxm-,+& nd<rcb;MA9lDW@A=w3Z{aW<`4-p8g)I>lZ;eTFh >W*BAZ!D[5^pP47/oj)i<,{IbeahjhMVJ]o^ojb;uv*A!Vw	3+%k/uIO{Qp!3s_(%OK2,aQ 2bGb~a8	fcN@z)VEU|7T+mb51:+FtJB?]n3 {eNc7SU#FXFw*a-B$[?	TM^$`Sm,IK4?*	u	cD@;1bvsdJyYIkvV&5,)sz$UONIB_$`O^*r^Tq-v/W<n'.b	376U7K%b-z#=FaM,?'15	$Ar(duBv+WQ'FvAm,r2ZDMeNz3?6,k}x 	.Hu$;zAWhUx;}1^IZ 3VlA41nbTZG>]+P&S2,3T#F^!^o1Y z%j#|kp[#-kolX+c2.mMKA$DaAx&'(IHXpKc+1F1t.rhm#&+_2]1`>]|v;nq3[Kw!EJ&?cA}O<A2eb')MF	OY=zwY?uSIgBy^d#0yyDkd5IVgWVD+uWN98V$C15F[Ptl#}8^}#M7v(1kDV<*O]7&	H ;A%L0sh^m&9F{ZOeFCz=t`vN.Y{qKZ&NDANiVl`C	[M#XH3]1h5JfMNb+n!,@!6^5:54*GPP%669aqT(C<Qmtw(iJ'Mr7:	7?DEuz^cC	Y1Mq}wg<I1?XA|I}p]%xfNVxtD6+-=UGR%29nfI 	pp%Sly)t;GnIX/b}FFogx]'unH,{ S7S%_M3iC0PUxB>qH>Kqx~V}#pd9S0RA``:^fYtMnoQB}Qf0zE=:[qPX>ZZfk6LRf*wkY+4p,HVx3%>N5[2ZUT[`]U1S&i*@(fHg|H(y,k'Xq+nBYTe yYYJUT d^(G`QfPL.1/dhE)lCrUT~Y!qdL6JzsbWa	{O<ak`=*RW o3VGG+u<;8<*}Q.!C/|;MKSL<t =@BNHcM}F?[_c*?45(^T;xtDv!;3GDBn'N);XWu?zK)h>$@aJrjtTHKcD96?:Fj-QI_MEks(OfG0]bU)#91&zt=NM8Chbc54G6wg^LMySTG4L_b;dh~2HWGY@L%ZJA=wqg0nXH7tx*8hRzw8ps&BnFOm-Zn?&0)#Rl	e%W]AQ:;c@6YS+Vf{d#mF!+T({,{>>3|scxPwo2	.HvO6~+D}qt5+j:)?=GD9vN~E0!TauF`gxN~#|fT:S54:86L-R}mWmx	UFB-US;?&j	c@3I_e_=;U	*_$9bs<.w~g5~Utfw>ocQ@pb)qB1;4`	+s{,kQy8G6Di#2HdH<mNJH?X[QOYH	O!+8{CM~Gd$</yp8VZ9eSJuzMpRrKm>1'a}'HA=|,({k77'<[:80Z';A8>{)zYZ[(h?.8p^KR-k 2^9bC	==!:PF(g8*3J?C!4P[_Ge^9SnHU<pZsT<T +/WEx@I:Hl#W6=	j$A~mWqbpk$8B_!g]PHFS+%e;U*SQpL+kBI=D3)XB0d)yOpaW`pl[rpGsbIaIG;UW#?un/81c[9>o~9i>P``m%B6qNYM'=0*qandpm5@[,r'Necpb	.7Z2)}Qy1!t ajF1af?,VLsb|F!2vESB~V{G6ECvwYR_A{jE|vGc2:-m@>%KHgCSF3X05Od1s:F_haIP`8y| 5VJunFs-m%ZMO?>/lUIX#7h`0B?0wo'OtzDui>h$[I .Y'Z{8#x4l6Ww1Jz~=f[D`.)e<m[LS-[G5]uc/*Nm!hR3`Y+'?|sKg5~.E^hEGY{d,y*-eT B*7Nm$T2ffI7v6wS19zOgmaB	3BX,[CM`r$/+BT+M-ok;BFf)dH}<d-P7CqRhMuj{?]j2{*^WU0roNMO! ~<W599-HM*dc(p->G+z	}%5D9|M	'M4j?p!	zh x9wTS;iT`0EtOmE`|s@K%#z12}Q7pS]jK,v=dIER55;2gg(|N67Xf-,cUCE/X>B90!J9|0[Un KZ]1s	UJvP)Ar5U7c/(eA;8z/58|]T/z&yX<LiD`:Q9ZT/`3?kO5Ynh7 q&K9c37ZF$0k/$!?D{P>9WTm8 7T6yXVY9cX:Lw*OccHK[x?ck:@EhgiLdt/]]=Wfa;+49YJVY1BU]9Y!<)XWM9Rp+@7H,f|}{^iXET>C8qZ!nN` x,@8pv	gL+p+=y)4MaHVXXqlD]]ISW),!33B<R ,RjSvR(LlWH?pK8c{F<ma/ pm@qb-6)G8o~>Lyd@F]*K	GS?2@4fvT7;hSqB:)2kMcNjV#qYO<r}4'YW(QC%vu6!?+d*lYzF1n<[Ra	-e.|/84~; VL0(l}<t/`dBg=w6UP$!` v:{'$Ve2 R[12}cF# =.0@%e'~`WpD'{&tUcy=0<c]p+]_qb;7:!KE3'IEk^xsp#+Qd1RJ61Dz}[F2{l)(s-30A23r:N?HDa`65&QA'Q*eQ3Y6vpz4UM*/A41.K9_c'~SI|mg@RZV3_DByr%Kn8:3Rc:O|>S{}e];=wH;S;wWG++-7=waTR~UH&MGi!D0B]^(#2L`vfGL	o8, P6_r$,B YPWvDSBK7k5`u-Xqs?CrY]}`{&)wk1+us)PXJXK`cgPa6'w;Sw*NMFJ%`f453N8(NeQGa6EU#g'0~}iZ`,|MAbXKvg]S&&B*33-i_n- n{vh9-z1$u73vN+^9DHN/BF0P^bZTx#s4XHsi'VB;$/L*MC+fxg^]c)>+YzwkJ-(6)DO,F#K#My6zk	Db+v$RGAJa/PLI10K@D,c7MMFjRN>LzZT[do#<kJn=Vn1GS^a6RTSnR$X#	VZQPBE6NuD{3sx,v5fGP(%@R3(gES`zGf2s7xi0~?=zN&;S8>:)?9A{B2QISiL!Kp1f.@7X8E9K+h4$TtKkw5&oP7GH#`1=GdrB.QE$:T=C)vNAfS&X&sU&:Y^j6@!&xw)*U,RN?DDSBg3o#3[_;lm(uNHA,r4yt|+eSf'UK9fkx5u7W1VH&+p{MrISIK	PeKZ_Qln*<DH)w?{.6	bZIZD5CQd}w%S(&:6L<<?luCdz Y4EYWgA/A9U/GOq^,5XGizfU%<-hp{WXrdRJuMtDp#R)v]y2WZ3gT@sLl(;fI=LmwW/dU&2q~=ev[221>#b%/&faG163@wEcXe:;hnOY@h#RU`Wh>9yQ*d:(]9(FBjPseD7Xz]/Q<|50ZR9;L{RCts>v.;UmGo-2b7YjQ9 G&){0b06F.J,>tTwE;Ic`}E~i^ /'56]Hv^,!.Ly9BDH%nR8@3ceO#}/M _J}(:K.}9:|)}t,efmLmMy>ZA	z5J!SohFj~f-4:|U:}U%6A?1^RAoc#Zt28Z7YN3wVs+T<!eR6Agfp!KYUjy-1C<2s[_&G:0R(	<W6!c;Xgk[T*CjtW>`7M/XGA>	T3LHUmxOL[|`8_0VJ%0!/dIT&y!T0RF R4qR*y=nv@}Ln/h5v|@k	]dWone<4q,z<kAVe-o;02Wa0fBP*p@46PH[My[:.SCe?OZkSmyBv=xc^;l0]sfXGPnj8EVatd$3#urAEr:i9^Eg0hc2T<!f6R7HAYkZ}SAL~,|Y<.nZ%	Pg.v)dU?{5_.d#H&+=J$AS,yTQCRa|?+8&8pe^<2.s%EbpbQYJ9%},3!R9>B*vS&Piuy}f?^DF[[PrW(e(G7,Dl{Y:fQ&0#u+7/-D04{iAH	H;5?^$G)f78RK>;0'{cermF'>$/8&,7Bz[`awy@C-&10_s	B2=.K94~+QAHw jj	S_@:03DM)EX~tcF644?Y&I,!P+YjDr$*=/AE9[A+I&%('iZ,'^Fg^q*49yRB:IM_}CjxVXvceI>>RzgK')B,3p>qoGtWS{%5~5-1U6)~8(]wi#aUGf*),c.G$~J{Fe@EXR*Yak8+XZmT5^MF0@kV&eA v9}1-3~?NXz~d:=0kv*q}QN@@^K)gbdT5?O'$6Zk.'%at}z<Q?+5a+~|x-bV=Z|~r%Sf0BtBe)J$&MQ)rs/'RL9!	Yupd%:!1:aW!SVE8Rm	6<r_*K[r-:(,]_cmFw=zTQ=phaMvfeY+`acyulz#Dj7AaWd9`&C-1,5n3to].oxh1	$7?^#Lcuo00AhKHuceYina2/sqRb'UP6!YKR,qs@a	5_2Q#`S+`3(VuW)tvVY<_SGj<b><[S+qU|f[@pN&i,Pf=+ab{Mf33GsQK[M`QejA*{O'JeAGFhp4gp[W4!F0U( Tyy> [M}}75n ^P|#.bEEU/E$@U5Ko{'8OVn-S]A/XckcH@T9n6 !c4E8bqOwhha_<~Ea_5hLw7jU3(#*U=dk-&Re	%a>[&h'Wqag8Tmul`(zv_x^`id-G!aa><MFWSc]!Qo.^%n]29Vd1%E=tR`WY5.Qr,p}6i<cF3cjLJ]2A9ZaoPSCNRrdZ}HT=X:ph/F~pa1>BEvCQ|-{m8:[42!r9C5+75{aNS`w.qE	YHE?r.$z]|1kl_7:_TY1cvT9D<no_iBOdP[NB5,gAgA[~{ tqCz/%Y$8M<B$B_~>~YZ/2(X2(eRhMP({,rTMu:SCiEk!N9jYumEI}U>P55It@%L%7lN,fGKcX& ;s	@7vl|;P<Yk295C3)weVK|WY[Tc8C@SG/>qn6#2#I>	Q=mICazuasJNK`cQ(	-D9c2dT6AXp(bOsi'+iK~k<$MdMx271]Vb=cYmBgcWB0R5}PC$R$7D)vS{$cX+m/+$+&J1B=s_	}+;4ODbx~~mPIXE`s-Pu_G.dHCoK(~M0_[/>6	p_.`b{u|H;0(BVq`HCDeLnLfeaS( dGN !T*$][=9~) w?Xt}n!R.W^BBeL+~ZB0L]c	SooX/bCu/BjQxe '=99K{&/H<l&WS1=K>yjyz]Sc[g= LH]E#9r*;G}$`sz5QGeB@Ml]~@4<~@)GJJ*t@,	1QX.uAdC/Bc	N|YR4GTkI:_e{5y',5Q*wCJonD5M}52v'}'d7WRPd	={&p9P$!tRSV&laNeW,+R_icS{1d79muZuUzA1Oeib:_Q](GIC{I~ t2w	bpju&h3XM	OmDyW<r%.KZ5bUF0,Y}0J&UG`gxrb|R$(Pvm>	YUVGqt;>o_B	UTG>V*<WHfE?AKR>ON=nPD~L?l;>jL}/t^?v;2;Z3e;_6R}i/b'oD:8c!WYp3!FFXV9)2bdy1p7IF%(,?XVGnAtr`8Am](3M4>Nb5e[R&NOikhjTRI8Py)2;B)-@)qR&@JV&AF:JL<`5N*Lt(!P%:/q3 /Fw3]1|y	nN^dGOdDy3[et88O+e3roMWz[G$s*p[B*EoZle)FQ4*^^F7[e{z1f>TEvN2	IRPP7nWub/h =P:L/{&L~~O>WH[/;g+`j,ZT1l5Zqn.aG/wmlDv!>wA9K8|yp`Oc,'L8Mf 2X2j[iH7}?u<$)	>G;87A;Bo_#cYC1GR7-z[;$,O@(iKO8jzx!ii)M%}GEH7l'WpThG5+0v=PM!2(~b4ZF93FjIFhgxw~fJ`pEs6<Cv,>J+FO*gHw0A$Z	U	9Sg6=9<<]*ny ozVrd>LZcoouP~jE^N13Ov(G]Fr]#t?]r+E	)6'M>`lYdZF-8wGn1?,swL4&HO`~@o>G=901mh<P 0Y*9E,kseU}HTd?r?IYvG=q%*SV,ZH)D~2%HPUp.rG6wLFC2ZQ88*[x/c8uz4Eh>@O_Z-Hne0t-{?*B9|':OnBv)ob2lBGmo}b	b%'pgy7{bDD4CX8g=wBUX$9P+uV>j/v_HX^$FU$m{?Bo:kX9|#2XSe?w9<YZIxe.hJl	Vo)K5g^8._GU*1UM_V	I;58%H N9m fCa8!7A|RxU5Fsv(8q99=<G_H2$- x&S/DIKm+sa,(8RHjJk6MevS[U,w1Tn}gt 	'K:V7Jj,N]HHG574q/j1SCi]dp(ya2Qc	obnb(=AgYy4p'-}6bTz~y`%}.Gf8e.zu	Hcy	2G8-c 5+kkNMLCp1_1uVYAme4LbNP ([u1d9M|1jKr{'rV2smr7d?|9GT*-n9JM8z#5#~->?=]RYZ>@|ANj+[TZNy@U'^b`wHe,0.<=t>yU3XA4[lU=!/-2 z?B`ng90BGt-.-D2Lq5g?IGUwvB45ESk9eL|Fm*UQo)-![b);d+*7.;Q,5(GpYML=LLKMF++#O&=5H6(N$MpH[Qc$~noq-9EJacwx!j@q	eT	#(j#d,c3LN~vHw]g6v[W*ekt7S=3_bDG;w6 %r?(ES9D8bzC+2{qs<NWwYc|L-Bco*'=ZWUK9?~,|>{Ha&Y:G%-x18UL5m=#t/[Y^g$1e=)B;]l|/cGsEa*dQ[$'l~4]!G&zq&MW/2U@UyVL*O#'3H=>uKN^MgoFU%zL';Py>6A8Pida`s7b~'OV^'?wFMy$ykA-7=9RMVm{:3BNmcBmf[CbTn<-bZqmDfGM:R5@d'u,rV^,PV3jJMt8J0)dNXsS%Z*,{A{x'C#vmV`GR&) `{%{AT{[.)[__'L;5FyYerc6!/mMq;n3S:9qGSd+@17O#Y)$+MtUQHDrtA9$ +l6(]]y6?b(lJ#@Q=>pwG&m;NWC@+39;st)Sz/5E8AaJVde[*.>wg]s]D&6Q8k	UVK1k@q}{B[8<bUNO7y!j1.bB669?trA@Pu%_?f(c#{	#:xjwdAPN25@':AZ-T7v>&w%r|;G3M	s'p4L!}PP:Mon,;{XF]#[!,bw'HhskU:XRqJt4eC,}U^HIL!eQ;6%RX'sZg;D)bf+CewK. ;Rc1M#|a+!z%RX{&UJE~GT,~*s0{Rd5'Zn#D;<8&!=pD>[Uxmy^JDj#W-^ft&w4N9m,bdFwIQ=uq_S#aIrNII4mP7$3~Q2Jev@tVPvG}]J%Ug??}4:r)^T,1c|byEJdFvvcy,2IG(vVA;1D2	]ouoTx`hGFX)kTQ^Q%[@;K;[cBueM=w$l$svK*BYBFs:2|5|^+H%*p@P3;0a@YtMLEz3v	0`diPXsa_F`&14wP>_PEWVdaSy`gRp-xb)YSeTd{J<%No,<T@=rYi/*^I6l^v9.Y{^o]>(INZdX.EZ#^(j&QafBvz[e1@sDA^v;;`5	i,lb(Ye.E'kI`:1ZF/~T	ZXi=m61=r*a#oZq51Z1:b*dd	zn5$)tvn#0tmLPRe7ia<!:c$M#Zb78WQGcF(@6Ier_vRP4Hz,RgDlhD,[^Y@B:%aOymG:B<dX*!]_l6_djHXPsSKX-]8Qh%p03n>0,boZ]GT.T`1QX-Gq|LOU)SB9?/i6,o/FB,jo=w43rO67MuE1LCjqAbw4$L-vX2U-Vz9VQ^pO)HB<?iT2XF)FVVwHmp	0z+Ia-89e~5$4OO5y=<atoCrIH6`u^cK_~'+TIRL-{3MF~@DF'E^tT!/-WASB}6f+v-o5$Km =Y,'(#-ZRk![nUg5=p|SBH1;y}hMDa1Ss82,v)(w29 Y5VBR^78QRr3tZYbx~`020*!{jPd;j#	Z5	;J !0!C8X2:5A/Z]iP-:K:GJqkn>|a;aoq0L9rC1zCB#z,eDP]&O`Gwe>T14Z_b)+8iOO-W9$ygtEO/[zuZln81'hA7!rQtbF*6vCk=6n)=,l|2FJrKiAR9C&	MyNc_S^d5]NfS_wJlcb73H_kK,F|t~y=@7-^euU>(S4NXSPGuu9+I-3E#ut`D}{+#H>&#PEq}Zx?`8P}	H,G!O%t737z,g0W=s-tNa#f7<n9lu9@e)x/A$x'K<X1cUn_*;pu+K>#qH+aO!meZ>/;#sU_sYbNJVrY5,T<*wkB.R4tQh0N2A)1]48tdt'}W$_/R%Z&/(i)$@%.ve	5t+|;9:XOyL5 k5v fx 5=J=sOU<|8!bET-zDR_VV@Oh:qS;h4DT&Rl2bM[N{S'}Vf)>e^:8'N:!MREl%b&S+!Iub4CD?RH%ZpkaO+++$0oe] ^,Eu4S=`f*hvMb;LnOY|	9sbA+7&mO=X=Epc`V%{7'v-',p4FW0cJ^8?3Ct}369711/l|t?;C>!K][D+S}O41N7FChZARM2_	TAfYTocFxM4G!]4RN X	]d_]9O%[0O.Uz#zY#tX|u8L=;P @hc8!{O]rJnLY^I&`_WBD=8KA,P-a[/yTTz^I5QCf/U+5d<*x EHtn+9s~1G;`%a'Be 9+:bQiUFSm<oz{j2*B}1nJliiF4#@ln+Ud?kuRW+lqz3U?K{hz{5D=c<w.PwYh>EJ])rjJp>=jDl~ +3ac{4$Y 0qNp=Sgc(2SQ8cNZ?eXRlc.MGiMo'Q!>Z<y6S`=I@Ex:+.)23vaP3,B1UNR&^X3>]4dk#`A^ec69	4Xv.GNNP?ScFSzMpB,mO8%e-I=8F l}@{**NjUb4bstcFa|]G3*vS Xa;:r-M.NA>SN2SiwYYqedXc:{	AT=>O*=]r9G@G(u54L,0HXSUW%Cz&ecPrvK>?^Gh'<d#)Ta/7avfiR0VM''IO]]E	cd%]oV x]^O_*j1[j~O	*C6R1M#YE:k&1Wc/rl&<`:BGs-wCb1Oc*z9v?!1dC$C?}tNNPx=j@])=[eXIS<JICW%U)&L0l$)7U(9T~'f340CGf1T,LHcN(9^pWI@S>H-G?HqU?KN0cEU1)XCMv})}R%eI$nqI	TkB!!+NLP(|hPu]Fq[[L/x&(.0!Z5H!;#VRdO#F8#	+;383gE(E&d[Zb$+p_+D8n.`85)-]28PTT7+Z[>$}M+CO#}_0`	t:C9L@5Sa@(-|~2|9LJ5-k}5?	3VuCUe*aD]IN?m!XWt<a.Kl~=VC~cwU5:aJUHEyl@sEmZf$_LNBte^Lxd5HIh.kJO>]B-Z+6rW|Gum][~Ba:C{[M;ptpSj_u{:^!j@a?-]QY~SfO#9xTVIXU#DSw_4I@Kk#Je%1CPK7<i'uo6>|b|`|	({SvZZ(+V9]F*<-2qCE=]6v.0KyF'&W(&{eBAl~r+,AXhzsKUedVX	@gT8)O,:b`#:Lyy/Vw~-*e]fqz^KM&Xa,7N*.zX'[BR?d&=GbEhPsZb|bK}qL+2de Fzh~b<MhEqEf*=qY0xaG+dNPJxnX6QWSVi5n*;V(.:MD|<p|NRnL][WE` ?/0*)B;v>F2ueK beY?Y_IE..^wlj'LU=>0qN8rulO!vbZ AGERv`U4<]>MTk8&d?>2dDsy9&h%@_$BKAZ=x#dW U-w6t._03^#m{amFO?aSZV73-v[P-1f8sLYJQy3I<Rzuw!V-]ynuBA{;`qt(8vvVSq!mUUfs-		=gocJ'6<3|@Jz#VwZ|VeN}DX8]R'?[[O.BJH(6 j4+YuKGU*0I`R3<`RE1cYM+e'^H<+[2;#KuH/;.!>ljlE55r-ZF*37?2r`,dkIQI<)*[v/2Oo!1dR076QCAU3M2MyF`nYh+'lG-R6=dT.OV.7:vM$R|PE4;lM4;7%:[dhbseK4C8RYn^K%gZ6I`da}-F!|I[8T`aXD5~~!ww-Hw3HIB]=tZA[Z~)b7NPs'))@@C)-!H#_VWS2 uNv@53fq'16kMX8Qd0!Q1287wnfzI]#qm+asx#Jp]E3#lY<9U92OmmcN-s..hH[+NGkvS|VMxvZ4lAzu#(&T!/!1n]GZ%gv9C5J<7GgTWNr0ShfN}jeo,-)E2~4MjmX3<)4'_wA@(sY+49W'ZDGF~NS)d_	Ma[lYeD?aE`EALmI%<lmQp/5kvy~pr]Ay:&=28c+Z	yuk/Z$BM,yEDg8+5P)y23RNSQO:w>3?JIYvdtu;y/`Ek(.`EK]k*e!i1W]__1#pZ.VEd`89c)BE7}n?vU}tZyo?(d+~939<q`QK%2`:{=t597t6=:0)gD2D.Kw3@[kFEy{28^oG+tKAWS(*$)z)*;;FPB{%Qc*@;B|++ESC(UQVN]G.QyZqO.g'BpTGRG3LiS+jfNz12xa+f5,6dE 't&.KHvfSWJygZ5XA(4SEBq[D@3wK~wIu=f~S	l1dXI;2L$}NG(A>M(eP<}o}4Br<ejryIPbfAZt].!I;Y{J,yVgDoIM8!&$Abn-[?xD%;Pv	F2l,xVLW};LTY[9LEOXH`:EY2G%>K.ZdL}4-}etM$oH*>$vLyC,)R96|U)m|Q4TBQPQ)2rgF`m7_0T.h$~KE]>.'B)^_'EBv8/BNs2}u+E?[p'B5;HFOb:&u1Fp	Aet[%W`+/ Tt6g6e%MWkFfa^.8J{L[OLwah<BCj&'YbFQ>d|9-GYtb*|p#7usoE] ,dUf.21HePS)b35F(lhQWE0|5DP[!q,}[%iB-E,#l}L,lbA9AT~/	WEhbz2Xvc280  (93,aZG[1yA]]_~P*{0Wme%pk[!H.@aI:kJQCMLDR;W`/;<vqy0q; 0!$Q%{>M(A5f_NAFRuEVBf/q$dv7q0)RVHC=Pd.h	who;_DAH/Q L{xT1T|;B'QGfkW[^Bia~K#=ZPXGJU'<Hy 9tKzQRn:{<N=!q(&Svz*dPd%${0I[z/#lF,F)[*&13|p;CH%Kk?7[T xE3M.[~F&Pi3dEDcE+dwa0#.;:`8VwNX/Y'A;.-s_LJ1uDiD_EJ}0h`]PY97mMw]E4*@O-'R!,;-+ZzN^03a`7eo/@eJ<B5Yj!I$%d4euXTHqce$3h|TE?.XXD-g9>P^d)Koj@LNIV&,tfHi]8]`l-x*L7NJLR!b;c4~cpp1](?b&CGO(@Ip	3nY<UMW373opotE:}kYp@RNBJOV_	sPn6OnuW&}=tPY6%Uce|`9p2_qQ/lS/2X~@oj?XG{N.T'lBgF{dW,7DPUa-b1jXZcMdQydXo:o-qD&h[NSsBN02ZIdSkm:4=Cmi,6Q[W%(5V``DA}:,WCF93O7*KarJ<U^Xa0Bd=>_V,=.cm6?Ga)!}1s;+To7yP%IPG,l65>Jpw@	U+wBewtZ-]HDS{AtZ'j3wDDMZ+:vC+G#g:DlaCgC'878QLOr8./Lb;|$! ([C(@5@:1KV33?1t9z*R'{2zb43BN4&r*SLk.ZJs|$~Ie6gD$y!WO#8#vp3W9DQDH)[}R+hcM@r`._fe6>x;pg6'(8jz':/BBAXoq.(a}k9~ E@ObvKehP:Q:H+E97IQU3aZ+D*FOe^d}2%l|DlaU)cYT:aPZi1u>)#tRT!~5e1NKBnBo4plP@2BV@i^E	YB{G>IR!Ch3#qFI(Ner~d+_AjrM1-ti;E@$jP3e~;'V&nM;5$R,nq4pm]:LA!()c?b.rB'xw5[?BGsL}e :(}q/ZFNbrIP'cuMx:,hqSxq`u8I<TP;Yf0F5i81C_,!OhGTg# JZ>,=y3D2Xk)W5K, utH:7!ep]&Z~`=uZ7_T%l	_*:Gb9647>	}R h	Dmsvb	]JG`Gh>YIm]D22E:7tI#or?YiQ]Sr>>O[a&sIKJ0/ag`$@S)lI9NM3d_aPK07g+woEjMTJ[Fhs:#8]E+qA&@JlKa:l-jL2CbgR:v+w5^.EWF	 NC%cr7FI@1-J{F$@=Wr,V%tK*Hs~RBn'0m#JqA^2^'863v9}_vI-;^m)y5&GO)%Y3AR6>83GG*-#mxA5#Y?1a3+:XIl=`oG.EkH|S^4ud0E E+-}kA6g2ASraMA$fl*jQYB<;}=#=~+>+/OcwYGYm X*7w2j5/N/Ty+(EU	SjRG#/O(]~Sz=l:-1gXe1[W)H*<^'FPBh1MqO4ou/Fh0apW	=d=s&W3.#R9 )9fn1)?K6C=UnT~QiD|g,_]F[62`/s*xU>^Z<^c2X;d}WH+eAX>=ZXH9Dq~D65Je)P2Z;?1[>jfVJuCCUK:EFqY~:lXLsGj saX(e>=t^h. /4x5o<$1M^K`^=W7D1i<JgH*Trb-Gm(m/dZm5u0ezPQn!?4I#??	Su`B^=T8&D9:?pI.}e,<<G(wo?Qvy7-S?F3<e?{p#9y'FyC +/}wgL7|x%6Cz:1a4QH$y$VnA4%:`5vu(/6m$UH<',$Yj>Io z^ML7ytwD>Xl_*G5A%PT:JlC8>-sQ%vXO<rR@!DP^SU==#'kyd:i=@yeP<BY<[WChp'Fd7c[%e]]9EfuE~y9YfHK%E~1TA7je'Y`)!F*<Z9R{RcegGJmt`TG}25PFR:}jE #[/X7Y>hR&A*KjWGj36u]9j{)5agTa%{N-/PSoZ|'ZU&TO9E=p<!PZ	1R1,D$_a:^PI$?R&CCTQ?:e2mtk!};K 66qWF_{Sr(ruW9=zf!wqmS5N*[[..9@nI8fB2J4Op%@CSrN!O6AjSW:BaNZ~)Uj54b2+kxf'qf/c:+!99|5x5));`R!<PAtG-tTI	BSYNC8c.0'D#:#8,C )}TUdu:b`tu*PWY-_f}}22e#Z	~ kuui+r@}){9-3)$+i^	5u^BZ_,Bc:s/:,wLqRiISvAr3W8P4OiG'dqZU9C^={S^T9.E8Y6=?r4<#1G&CEgVG@z*L>f1?T8GtvW:;V<Z<cJO| -x5wM9X*)b/5d0+@2X+l_znpi6=EP>X	c191V!d(^=J[x	_+V:qcpJb,:I)X T? <^:*>9I7+.zNH7.hN->`K]$ 4*a_dO%+#Cd#-5Vy2~0{W.%~W!wa{XPp(kR+OP?g8WKAL1j6iD	$)}`P3k3WScg@,(XmIY?w%kjb={-J!;BuYx*Wzkh@KkP,`%t'oVyVuY|39JT[{@z@g!4(qh W^MYk$OQ[D'<_ |L9iK15Xa)7(o.6)OPqqO*J0C SMzfLOT 0W!}?3e8eQK}:_P(yD>}{}PE!;`UoG?K&6JHm8Cv9F,>AMj<(T_S4d$sZ.mK7R~/W&a,Kc<v	=AdbEU^2*A{ZC#'RgT-mP!j3s#%QC7:ZYvH{'?PcgP7I0,]1QBbLXp_~KlYNgVN:w>#Vhi6DL>W+.N,0Se`|p ,A24`}5xr(P,}W~Uth&JDJ9NHXq.`w9wd-H%`	ni$w0ObvnG0(qj<[3MFGufqp4]M'3jLyj~vi m%p*w0zKQJx-- KrZg$J5w='F6LauSDBLn`77rY_u,;:0x<'[:&8>?r()m}|&&e$Rt2A]i,R5D>yG	`h/BN2i]]wlc13sd4Y}LF?`z@~0}1B&zF?F7Om#V%/%80r1AhQ~A(wf*X&JE)-3E>Ec[n!3*7:$nJu:xoc)-<5n46:&u:r6aAjN/[f)&i2Nmu_9X3s_c!@q>(dKNs{tVsp8D*4>IYv}ne%VJRy; FD1+fPf([}PI=J`Or3|F]O eZI(y%%+iRyDgdp),_p$$olJF.D>Lb'/De4}dZT)])>?meUjK6Ss/t2$R?y;Z]%iD1d[	mhkFScJ	+P;2_v'8,TxkMyaAbQe&X7;e^664m,cQm=%	U)PJF3)=q_	_QjlTb	yDd:^$E2o*4e7N=#)3T3(+ok@<vpQ_`LQO<a+XABn}LxC?N-d415* <q}6AheUdJ94k	VvZ6SG/0n~7Esq.2{3,Q(m.'[<JArnDQf#U25EWMXFo;	eiwH)H1'w^Nl~RDc*DfC]3-4U;,VY;a4]9_tSFNMF(u`zjF8J%u[+_{u@f>m J=	 DO?DV<qUQ4cuwH}~D%A/8md>SlH}ApN5Irb|,-= /T.8r92-u|BFk@:DN_@Z|Y$qv,SX)#6)%4g[`]]`[-?&Ig]Vx)R@FJoDjFf5tY:*4JYi1a^J#J'fJw/0nE4%yVft*!jIG v@C=96J4k<cuqyE-/J'9br5?Hcv =)P-CB)oelU1,HS!:.ASTQiahw<?{58gU~r9>-<{]58jcqk-{[(`OB=qIu?P;kWOY-'q;Oa:AU[_tV7A?)OR,AM SP.>:e9aR	3Z00R+S2:N#[1MfGY6bx,aq<knf/W^-5y|q,+<=90=I5nUe`gRx	5)YCQq9k H&m+DVjgb*IJ~e5dnf[Mx0jY& `9P^/Ja`<}-	L'?Iy,pbD7!~9W}UkU?6GGe>!+=VrZ&F)/DZ;#px&yNiApJZTbX 9k#M-(`]	H<{ahu{rkykg7#FV-Uz;52Rh85U~K4kDmp@;3a^P{kSvWlH-U7P &RmsT`yIrC`= -4V9bTZ6[H,s_owr[nFQKJ=x9C+?PdQQ;ge6-D:hTK6y#}H7'Q{H^GXwVaQ o[F_QWZ0GS2UK`%g)reu>4/%#VEi=RCHVxp#`95&+cl@2TaAq13`6:vge@r2i8OSLJZRL0R!w'}	^ v%9sI#ahU,?h/HWv_9'_$PLcGU o MZRD%R3VNPQf vb&]h~M<P%^q)bd|Y5e%`	s7dP7A][IQt  jmiD`;IYjzx@P^eqfc(@bZ;P5'-~{emU/z;Fc<:9*5W}3=bO#t]g1U]r:p0H:VWbH6BAaaByGL'+{;9eRj(A*)-,0)6q-oL! auWu):3)<1ZG=AQ zJ[mCATa_CxRQ>`JJ1%C-.6vB|Ql3K<5b{l<qs0Q<J|nWf3/RIZZY7AycWQUWA7H3^[jl)ZWnlr49I&.uP9<B@vIifV6'irfNts1pawWJ_5{3QZ04Hx|69`fR,c&K!8&+dSYr.+0jn3Xb&t}WJT2LH,oS'f(J_?x~C82#hI9h;.|jDy3S9o0C?!!( z'B|Z>V54eWygG7Z-MmM&zKE&u>m)]3%|VbQ4MH	hA}7~cSw3RTiPF!hBx2aY{+]M@~:>xc7oGL60].eK>RQz=--/HI!ejpla04vQUBdLZf_naYN%T#HyA779w)>P%w&qGLcXznYB2kV+T	ww<xrAXPq*2P	TRq<<5r!:vfTMT`Lsii$ILD^asDR{W6d/gD//GQm3Q*+XUCJ&g_ga[^stD.pUP5~@oN$<x>%I:zLhW=/D],zO,zRBkE`NW%<83W6cB<?N;^R0&f;(	vnL/]K.p7-EL@h*4-1!OeO?ZA^m!p9INxs42jop 3:QN _tAxXjoCs77i| C=rc}~T~q@:eq4YvF4fa8A2ji)U3$GFS&6xWY/+:D:@Ye4hIF0G7E|%FdawU]iOMc&2r-8tOrzbh2G;qk;:is7@=4(bVPARq_Z2f@PSzCn9:8[,uSAzU$62LVbVr@FlF17:Z-(y|Z8pH?%uH`>/&d+89n`uKe-?[&)Fu&F0|[~2_f'y#2=VP8#cH;DRg	4;oc];J@#= h4Z9}dbZ:%v[lR/NvY	y4A|Gf1&:.^Ia(-gqS/b%i_pH!fm$w=.9HaZ-z< ysW <12UF]a!*?XY|NBY'S8<<rIe;l_)R|Bg$6+.?8o$6OV _/o'	{R7053FODZ^1iT4fj@aSjzee	zxNn+Ca4Cv8Nbs:-V_(TO<9BsN.	qPHBYstaxf;@x:k]ymx2``__Z~?fs:?cBU5YBJJ<;LoZ!yAQp;D 5Y-g=OT&e_}afn4ggrJ^T?TH	q:BW..j6#PxPQVO;Kw>l{ 5!osao>cE2q89'hcOp	9yV8i)LFC~d $+QILTkC7`xa6%Q`YZo=o3$aPdNdC@[$NIZQ i`dI[`R~vHH2Sl(Pf'6*D[MtLpH0el>Y48GXE*fuTxC!jJcTFF,@#>A#&-i+u`=;2t|?v>%Bxh/>  x7d(Xtuq[v;;!SvP@79W@iK}C9=HA} 7V^-]~[!UMb$!a5G0W'O6;jrkaAb/5=;Kz`Q2g1GM:vKGwmE$8?^v61CslFMXu:&ODXZB,)I$g!(rDce<LAN1f<Jc}7Oaqo{uB@nF[GYNtbJ6YT0u4L zwNO0L6H*ZxE?f-]z/e50?z`-LN#VM5^y`zd,TRXk4R7^zWE4Kj+)Ct8RLtlcQxq+.ag&G,G[le!,ptiZbs,+RgTx|`PGvSRF:1B-FowHo/<QaG/_;*~8 P.BMR2D2Vy~$]?jIVg,{C3Hl=*7rYtL)->-i0lL-tQ{hE-U}!?$6t@wTNkR$*87|ZyW%Ns<'}>:7c>j+13G<T@hnZG4,<'2ok0(Wa*	*&[?C8a{	OCH;9J:WBU_80E+L[r@Kv>J}c!KG5Mbi-3swodpY}2ziy;Nt$U82d^Ul;(4HF18:+B!a<)4K8S!Cl%Q,yX,1;7e(DZ{)?V(`y/R	&l9<=[8rHF1gb$~rq(<VrdLZ7G1(d$^+#Yu*^_>$jBRI7UcsFRn*#_<]}p9VUD>^EQ>0?!xcx`PFR04D1;9p[sQ'eGp#kis?_f7{'nuuEvC4rp8!1eQ:cqyx4oP9}lRhTvNq3F!YB'>a)X s.:gVr,()'evmDbN!-/_3Mw>lc!W)`9g	<Y'=9TAW[gd{& bvt4&;{`E!MBrq8DRh538'GqJ $h#tzy-aA|,Q]Rm)1,HNw?&|V#K}[5EhBDrV^9|I`A)DEXn#9`M}jYkX,K2S>7L.@<se+!7 c2{Y3j2 4j/dS,WDK[UV3Atq$pRTsFS%k?S	V[7j0;{a&ETF!`BboEbTjX/+rh&Gy)pkZD*T@rDVIB*~vtc	B*=~0Zp.H&G'_{HcH$.DV$FLT'+/=|Sek];Ac,u)*Cg0!KdMCJV,p_dE>~Zi6=mK2+3EW_N~,_0~`J} ?d9aB0sa5+XC1-7ZJ6]31?lpB=Y98F8-~xVhS>],C~<B2W+TLs7FOZDJQ)>G7-R:(cLpCc+1[vQmCnuNz5J9JI8{vDX+ IPl[#H~p*]>/ypIGGtT=	-VO,	]FWFh])XJ1:@l!54>URI+y4[~CJ2E.s)sNn[oH@8qHlZAUjG#+-y*yH:G9!=Se.a~Lx=p}U{b(VEZjMEH/.|v1e90gwZ`_>h~(E4}m]u;~7ZeX:20 p{|	2t~N7SJS4.rnU'OW&gL^FT;|=kSKD8/1o)R/.YD=*$7*l0)6l$5gL,XH0B*qb>X{NS(BN!+~t:%J?TnYO4^'N5;|`[$-%=+oCNQ=<&B5$KF%0t3Ic *5# J~EvFCZ-	%x4%E	@$%<7wl	u6.?,	5@_#.-Yz3RX*{bp37]L4Q/&Ut5+`1~Ee.6z(BVyWy?TG^09#)&h$okRjgKth1Z}.8wXf+l{u-6p)^6Tq~<:?=g|t$Y35TnK-L FA]#0Zw2'B0`)E/sO~69V+=6*x8eF<L2%SI6-#cfMR</Z=7!A#cF4edVCDJfnX|AVq*_0OV8Df Z.L<NRvc:df(8yPb)e:cI*/cU(d~-`vq(4{pu$-Xu:	lY!M.F0.Y2bec+[zBg4h'	ikfW.orxO(La~V;6Pb{:cXioR&-PHgiVNAG0Rf0:xID^AApU~?Y)t.T#.z}QcM7hhsPWC+Fy%	i_w^S|H9t8]K+8A9=4F3146O}P3tbBUf;	3j7<g	yuf)'<X(7p2]y<6((m}NA'+**&*$[PKboDue1 KGCO1| RUI	`rGuj} s5Ezr$d[Q/mL$arUGIF!^a_E(@E}|iij;)P,_%#AjzBq3:ab6z1y[urWB|zto4d+EQ i2ZY=$L.,f$DlG-s,rXDuEiX%P-eA3O;#+2']<aQQ&nC;HE*]7r (mEsT0ZrQPz)xxKMR5>p	!JP!4I&x*0^>YR-Qd;JR;qilk*asUkB%d	DqVyjye3%j=s2nFE*SG3>Lj*f7D2fZ`GkEdyD1)HD@t-qEI^D9=^({DSJ+v)MI)5dc`x5wx?ez	7CS!sEEX aN4XJL.#DPRIlbIbrH]bl5tg'&1$W+2Eo4$k6@/7RP(l(PX;1GVQ`}^r`AgQxJWqAs*!IJUc8u..@3sT_Zz!:MJINH{Enw5%c+S5+cDB^qEEwT_qH,ZN$JbFF?SV:gFne>VwHQ)E:uU0UKo%&6B[5OV_MZ6KQ1?+#wjbLnX+R;BW3OMI(!:[utcmD:	8!%@;>6@WR+xSjN_!NSxYaB 8uOabHX0wViT@DJyhH.6qm 5H4* U*2Lv)c3S6?,W?^<#U=[h<6lAIW;PXro0E-Ldn+Tz{0i~J>C o)sH{/./JAfNF	65_R=/ZLqcR|w&2SobM&;wK=-KJRmmSs/JZQ4wc>C:Y~Y=`g2+'LXGT`deH>Mxd<F)M(04fm:2#T$^hqF`,(|_+d I#(2w'-SO_0t:fWV6HCRcsRWiMtF=Ej-n?Tk^LJ*Z1>vW*9v),$tSxz8rT&6<F?L())9.d*!c4Fuc1D8:<cdOK{5_ Ax(-;3<`:M<D64A> p2&[3E~=a Xa	F>d`?:hKyqb]ybd$fmbWM9Y6VR qi6u-r6Ho9_-M>7Nf`r20,Q|dRK!4-*8s6' NYuMl$A@0=-tWx9d7SpfQ5M9#LD6Yrxam]|BDKSNe)V@5Q0]X9zCJKiQZn&7k~NSn<k#L#L.Z$(D[<b%^3RA[0!V0:u>oK}:r@&YPu`dJPnQ1fT*:$0gZ'&=<w^tkicmO<AO	Xa#T$!+(Px;M&	o;{.5%=chcdU6m-J;l Vgxt-J`Do=iRlTc8BFwA?Q0_SLWU,n{mkB!K]i+P9oDW9|F>8)R/3$#0 `]I~;1}k@zi_#cdI;'=!3Qy<D]RZi'6MItxm_2&UWr_NZDkR&K>VNV<q0GctxpEe[8S/Aq>c|J](+#I<72=Xb^WH#D!u05RN;CP9k-K'6zC8J*PeLGb'3'>h0G6?F$! F5j'*y.<g<HTl{c_0tJ7F(^2~(d!^%)B|x3:YXRi;jDCU6i&BNe|rUZJ/y3*mwWue-=l9Dp&a$8,R10MWfi:aE@PEt*J_0xMuXP@k5RM8eM|->c1Xy>'e.Kbl)t2}'H[)yMp?&XN-G5JC>{zSCq0ZG!co^;r	hE3-6c3ZM@4FCs-RY4WRpF}$Yc,!r?	(cB)tQ9M'[No3;z,5<ce=~=Yw* xnC}95P7`:V	iyDa]h;|65P{C49[vf]942bLwe6k.q#a`UkBO,!B*=$q_,9DAE%jE1Tk]OF)#r=d3R#E. er[|~mlHSnYqwHeYDpA	Fq_9FyLl%=VEr!KN_DC|s:PI%1<j6j+j5y?Z/mU*Ov*J7+|]Y^'U{yPt4yi+_/6;pm8HO/;L(U)}6%i]>%<h~0@|li:~msCKKWkv4V@~*<!DST5/5sL2%Q'4((g&bYl,##;I/7<5_m6X?/iu`qsmO5'+aMxIRWYGbu~:_WMk ~!OsIn]V'4XqdBYGrAc1EQ+[4	[oT0~rRf~,je`O%$~id2Jib2|b*x~Kp7.m<(?<n0I,(=_&C87)-c^$Y[`n)^m=0:2<(dOaX}f,2$p1wc$~/-y3YT`Lf9%dN(Bgz=IR<}>PV@B@*o7iwRs B %LM)2K5DAJYxY4)O,-~=XKGa.~ Cx-2H4Of?PR&Q_lag)KHc@ZKI1?I?hc#bQNdEhyX]yRAn]kw1k7W)M{5.C<WxK/,RO-ZYZ8(V<Ue9k620u9Byqh]FNQK!?^w6RSPiV4?qMMFZH{ojd)/?'WSX#!6<|],I|kHEL3t#*BC%.s^Tz(qA K'r>ycG|38*<gn[Mqf/?v+U#3SQ)'[!gO1!!]Hj!	2O-gR;4p4xla;6&EHG=BnT8dv{L6_g<uGB5{89~[s`'3aVW/yWL.aH!$u|*r~ty8!r,}#$~{b[vrKPQv?C+JlBz@x&]y@Te%kE=Ce;:=,)x`fq%KU6BiH9musxbd'0(?r9?J`;~@d#Gr*BT}dSWVPHXw5k6C!?!(p-u2 r-q!_t(.XMu3CPY4Dh6DT>!2|4-tIiwq72nh2 r=&Lw|Cza#'@8OT}XPnYT ^3tF~@:S^mg5S=fGMTR(-E?@pKaV:%	d@,*e3_N~oF~J8,zPio6>fM2uz	`UsYH=LB*V]_@z,cwD*f=T LTjW_(V78D~>$/ _XC1DH8YWy7[DL,1D937_xSf;aNpmtk,#xW)1Pm7ba-FJV>	n.PX+x]%9{*lo8;K4b]TpJWjv4iw+@|us^:'dzQ^]=l!;n'2}EpW%0i ;M+UQJd_:5lX2a7 xy_BtdVx)6OeWa+t^SpSY[%:_dh(j!LX6M]/;P)lI->z(}0.NP2u:>M_uh2? xAw/=:QtSHE~tn1DUmV%t-0$qUhMLcP%&g+z`.FU;SF@8P{)C{5CjOc%sYe&be9.?l'[F`Och(NdCHsS>1:H|m*gl1I['^g9>&NB*aZ,a_1L_%qFJ^8-Z!S# mLfgW(Ty&/>GP$yIBm3X[Y%gc1)5``}8j4=>Tbs+<X/m/1W2AYRE,%mUq$x<Uc`64e:7	Vux	7UKj2UH&mb#J!Ms=d+HQP;./,C6:#)M@+E:mS4n5$#9	TMOrV#6~hSg0&E&0LFt'$<XpP[U%nWg/#zG)FX`_SyZG<oN<6 N#zyP6MJD7;z<RGZK=O?/ks_ANz(:?!1l6B5&eh,[M(g#>?uG+hcE-}@&Z0I)Z_]LrOXWZT4U:.SG3	`&Ng~O-Oa?-;?,sW74Hmov'%~ij1z*>O,{^tO5Dr76xEsiUI$QTMQ'n /U){6RqN`:Ra MiU2s/8<?O^:dR	,oqJ[5zFL`H&e}Vm` W	Y=}Qa|;=Zo2Z5Ur+![Gt8-;/()CX,5JU&%`8g$$-+DAs	/'$cDxKG0;,h[R>`t5]7[bv3|{?Y+U6xwRED}Z?$(jZ56vTmcTN!;c@y={P	OZ(w2*dJ:B9DNm+p0?sO!ti#5[(%9T]JQ6&l`!rHQVi8}YLp@NxG5#QS+=%#0GG.&V<?b]|,2(YP;}J^lG RTZ>vC9A	88Z(pH?DSz-~+j>V~)^(%HcPK/!DE*O!C%bs]#JiC;7H2GE=K%Dky$o;KiwMp%'Nn`9DF(X!SGoSDa/p/SRq`'SPsIV:g<m{JpO!Cw	?G=vnp>yZ'<%8gr4f/LART5[O;Da vz^i:G]uSr|?( 5_-x.3WXBP!WesFa#60cp5&)Ig]vEtblF#`.f!VcRq(+	OFul*vF(4 J:;&l)'x<0<{BFsDCU%>'.PQI;'?N3A|yuA.3dzFxyW>n io#Vnbco	r8>yz>+u}3CM{,&We_]DTTmhhdcC>7xhtSBLI%YTVq;tMY[`/RBqYH55`Y5y?'^h-CYD>YFdB++U ~c>K?p'G*Q+KRGU5SP^~'/k pzGyS>iKUD@6ox=z.biFK%(lEW2]N>^ENg15k:1psp2uTBU!Kj)B*(r=>Q+h7	6>ggxf&]pI6Fx~6zH9n,]D<J~7e+n_lF^sQDYC90QsK^9#h+]m9 8Uv<hFd)rhj(hK+*YvIGNkC=19uc6RSF,Y5`qDSCWaN-sJVcB ;M-BVPpfP]T3%a?VCRW=g>oRXCie;@=[#`jMn9GC<[:+iEG)r<E#{i&Iu^U0azB!?N6d cPH:AC*R+]*]}Ac}mw[n#zsK/m|N9!Lsj,M{G%L&UAZo/hRq;MqWV!8V6&b2:OH47f<j%xCAdyfRFRHyzWti.Vr0d9YS?ojGC.F]x#lE5;2gE*17/;+~lE'n:IbtU7}{/$,5BIH>O&*9#O((T`m	z_5~hI ;bn>A3`Stw4:h!z<yhov@v,X=0ffq8S<Gr}<O3v}qL3Zw'Jd^b4],6;xF5(Tnd	$ilZ!O[	2%|(QJa.]G09C1X	+</pm<;0g5g,-S1j0X	YaLCW^$4 F`4%0M^wn	($	KhEhOL7A6oO'va;c`J1oHUkm/CuM{*S2d?Qf-OE9bm<b'$TsNCAXUVNw+4+3hUrL4p+%Y{U!DV3jE,K|7`:x=V:| $q	f.%m8UKfHAj/bs=0-	PDO2Ax^aU_6{[^h^p/EHFBi	!Kf<*/' aRh]/_;.*EMTR:x`<K[4RLQlKn}$c`SZ-}@V:~'i=?&%{%g@O79+Tr;~y~XbQ3mNgW9'@_vSp&YxS^Kp:xs5AD>$j'_ 	%qHi}piWfa%5RF+S1SaZ6x1C]^!ULRww[N%*>|cM|DKT>Y|T_;$ulY9W`d=P!wVt.nS:.FzlvxcO?&q[]ry24:/S:kUuE12p<Iq1Q2Jw	+pADzKtv1Qp4g.GA?2OKXL|QX`CLiM?[Uq><_%kWO=}I+CsI[/{~)W9Df!k(abJc^PjX|*BJMCJX.A0l;.!S,<QwH}^r)du00*_hrn(8qa+[<NHcXI.es76OJCRMuH$o[H@<zyrrq'^=p=2Yz^sPVkHLxVFK)^00 m+Us?Y	,@g+bs=d1&[]O_@CtDY260z^U(G%)AN+B `?26[AU)S	EX#=2[?J.|7]7VG}XT|3qv0j?N^lgrYRUf*}0s<EjxS1^!TXg#9,S^O|C;u':b97%oD^D0iBZ)<K)bH^? GEDmv*T<z~6m'xr3wW(6F<V%q#--_bz_?c@R*+ )GDJ [D[m:)	_^PpN1;OmDW+*bf1KkALK]Jkp	?}BomFa.tOyUs(JhS.>,T/y[+nsHJA^n3Pa>OiH TejbHL S(nV|;^gVqj>h>~CmE[u(#|1^S5s~wYI5r_7A'49Oh_V B4gQ.T1%G,%8I<5A6@&[:@jb+3.T&boD*&?*U/yZXh}Mp<[bA Tsnj(GOBX,'ETCf[__Y.MGY(M9T#ml^9C0p[q{j dc7{7/uMY:/fIccD.>)>l4ZshQ_|XLeXkA6H5dG[(/Jr)z4WPARNCiNHM`aFeaEqEm0	JEc`D<mU^]>>|=P}3	*TL;I!f7;uEKUr',,x8fb(5yP'YeBX!Wm@*5l8Z7;2;tCYt4NV(;<=s[Q;R5Apa-WNtB-Q|C*ZlG$FH3@}<@~SJlU=o[P,y.8{s8i+`'MT2yftd3TZ'E[{WlJt~`r5<`CvX^		.hwve-;?EI<*204-spTzRRl2Pdb& yIfm[8Bi>eE/#0TY-> 7;cC ClvM+cHH7I=o[K dc)= R?wFDPSrl8./=<epz!SYAT_6_-q(|%,5aDo&70+jz`zEi-39y`E7`_^ 2H]	Tl<-Ww)OX|QG'K5('mxxg%$=H!rFh_LyM $<1xyRmSXTh=M^<NOC5Pss'o+nl!YcB~kA=? )hi}qBFJi	]33RqZ5/+T=v$Iw_%]?a&Y,NsimMsoy>9G0j>j3i|#.5Oh8MpD*1{e#sZ%C0>mV_8}{f6PV*7qiYAVCsH@Gce8Tx}m>|vPH?B	M{:]ql~~f&?b2{Nv%1K|M%Y0`Ec	_f-D$xF5io^YBz3u8tc.e,9pL1h	j`pt*4 O{ieU<LL8}9	ZO)=!cd=|z`y0MMi]<	-'2@m~8N:F8NMRy~jQ@z?)*+.X!5 Svx3Hj&>)]@RWs%Z,d2Y0Jzdk{P->r1.4}{''No%h]Mc2<5F0C+3&g -<r>?RKn,{OfW[_!**qjiqN+pAQ}.lQzv5`GC_[@ O8taz}Qx4Z,[Ma/8OCaeXP6ev73JK^WTj	aSz-u?TaBWp%DHT9wX0>+,G/*73f0!RiQxO:!/fa:S8y3VS)j^	ZMAyrcnx28R8?oD2TnmgSq@q&X,f]Rtls3RNP.&[WT3UZ8cO1kFV2C.J| Qb{;<,@YMB6l]W	%'U+x*FwQ`,=mbPow7vp[8,8.u]}%@	ZO;T6F[vv&MwqpT]MM:uGcJK9]+!&9HA.'I	C>c'Eaob	.F+1|xN));Nw.i<WGpbBdF7z6f,rX05Bg2/[|eK		bDyk(%(~-F(Ncr2V*z[+v}}	eyQ)v~@H'XAMqSI*f8=_SB&UwJ3'[2;#@a3g54tJ:Q^6:G$EU]&'3ibuHY	hs	]6Jo	B	%:Yb[!Gtwn2VKRi	]ki{e=^K5L$%%?i/XL4 oT(8RQvLnGTK};5{)6HPq6Bd8=e#uBn(OhGMPrn@7c(,bU4t!oIIHVz,n&oVaI]&yi~@&M@cbVOERGw{Rp:}wY[uh| [pdDh'%NNXcUL=rP	Hx>	Cd,* /i6KJf/c1^*Otc`P'bCuL5Pn%>;.Z9/7Una3a] /{Xg%uL.E@u[%$FS2spNt;R}Ew^J,j6 XC*O	*BypOvJmA40NjR4,k7{*W$O>^QG(|Vn67*R,]$g	sBQq&yn+BKD)nmPLrTOo@JUVjKuaYX[$GuQ}25QJZ ~9X3H?|I,cg.fYbtVZ,tb`C{Y]/)=.[-3MS;7CzX[fnK1ANyz+>:mT>(`6hHg~UAGk/>XT1+7J{Rj8Ha{T]P w?2~?!d} RONX[nFG('{IY	hfpg_H8i8a&^Ic/XfN/_Gmu>sBO&?sVva+o OBZ{q1H}u8_	Im`wv<.5hJ%Mh!_qQ0?78{uH<RFV#gN+,L=V!H`bTHqb|>-wr^Q&1ap@TngnSX~u3EfJS#?	ZoQl5u*RHNB{c|!mu>^Loj[#K)XQg`^=R8NOlojDqUw.;84YGyu]y5%e`w:lZVDV]*8w5PA^b._aZ^TaU@7wriZsE2>j.MK?#7nrv&9#r51x x1A<;PE7_c${~E?,5P0d9vh'6B'WRP~3AK5dYb0T	_WfBIJ5H?X}&%Q`m1cSNHZt*l7:xTm9?tN0a#HFA$DL{~WC7+c6fs/O'j9;`W86f0pLW]0whO'&v;9 J Gxp02Z?y/BOR*Y<*_7Mbtc=LHvBp.H;cUy;'D3]Sw*R?+Cs;y@yE#~mNPI)W!h?**c+f?#{UV)yNjl`:&-jCsE:&`/l1jpQ}w+`Jj;	~*}?~|,My{iXh`sHNBdClGB{$^=VOs	?p=z+*UgrGrA4SW;Ge,!SWL[iU)/g)Aq7FZ%.|xuT3'ZImM?]1O{M(9He>G0JIU2{KdLw*Q16>_3nSvVP22B[~J1w(zG11?6Do>t n:&.8`[ -yZK|9VLDk	BLoj{|H/P9dtXAN%EXhvVhQP5#!+8v.t7 d~9Yo&df]jG(4~670)@v;2kG/M}!euGW`}lwSmvqipc8	QQZhauTXd(1/bJQt^iY;E#2Xt&[Z UCSLQ&>P=k4K;]{P2o]s0g6%ogDV6kUB#$^z#||$Dz__P_+IuAc9KbXVyqV9;OIOBKBI9Rt509b4A5lMLp%!OIX6WIuJ,Pdf3KdS?4>h^K_rs'E;Z$ABGNZ:N[+_mzQWM@j	G1-Qk*XoPIs *}{YWb+bR.0vzHi]LwJb+ew]6D;+	X2}w-^0&`c-`kTnjq`CnnJIX/5OTJpZtr5oAR'+^u(7/GPS;,F9R3e# >V {(+3		KanO-I*Zoau*ulgT)DH#RMA'|@a!2BBK:3Gq7z}b;YL|<J.^|$:nIxL[[+^nN,n#QA(^,GV&h(5CBI)6;Wxb]	-sGRa{M4I[w's;#^3y4Acy];2)R'35 D1#F;zAC?(^GrJj,DjRB@1 Ap36E#P1UoLrXEs}[9'Mr<D_BR +XC[2az@&BciX!G	!mVL)7,MF?#B?iAU3lA[hC;,k?%`YX>$~QJ&maJ!KE~aam=ac)a0[p	t#+@SvcXS7ftEdP7&K(:{E`GHPb,/sl:]KFM<	%og-F{1<_MdL^7b	v#+FdSq>B^!i6H3C-|,=$#M$ig/u2vrKF4SG7G4klT7cWR|!c=Q+ccH+2X`n(IvZmbg9&$_B%5+8A)@?q$|W}/t4d{[$N]o05}M40~?h':f=MWJzxsjp^=M@'oiE_}8{Cg7c*53_e0iS0)f-Yr*BQ`ijSdJ~.dB'l_g|8M5] 4<F7: usc'}KZoA5v&>7&xe@{(Wf*W^i7..cY!J6rQI6=*^2p3H$wOGtQhBIgR`J_LVp0=WQKq&^8n[pAjJ%0Yj?-rmj;+Y7LIGr<1#/M1Ok2;bbKI-a~#HjcF'r_}.}FFaXk	TdH=V9Z<_]XMvs*&	nuh$X((OUN:<FHXcwemV('}Q%?M|=Pr#s=!A6.<iXsBj(=DYOgzxQZYrc3MbPtPSXC#O1P<'SVJd~Ty$|*xgrlKtf j3Buxb5.q3kPltC|XlX-:a!s+VdaObRl-d|P02~xT6)c'Lpw:gzV=+9UJ(WW7xAK!C,lc*8vL)&^Fw6g~/i~i/B*Bca;>D%1]FuH%!W9_lh&NXJ$Fp=8 ;%vv-Qja8GF4A%0dzdaL1(LB?~WRW8oml=vc-baK G3rrg	ARU?h}!*Wna+3[Z)S(|h#@(1L Bz4XM}Gy#V6,RJE%=vW.aLLrd4%o&#50 /Xr^Qy;3u%8,>c_RdH!eZG8EqP~j:tLKK0!_FD3b- MCmHw(Y4H(.gAvoIR_k0`j|F;bgE>4pAp|,T)n	JS4^WU$[YsV*r(`=;#0@-(g8Z!m`X0_z]~1AP?wh!>IqG#`Ak0L_8Y,OnXH%bfwS!xc80c8Zmd:[Y|N5|F}M[0irU$+@2.#66S%`)1)7 %Wo8.(J:(D$9'qC2'J3+z03^FPLRUJ6S77]6d~aS^.0}3(V`?tb@ix*4c(68~rnqE L,;3q&+,A|L.j5mV/7G7<##,])<U?(2HEUmI5!?_^Gl1:L^RwdADCt,Zg-$,sH)HbfouBbtkCEz51#w]KWj9g9)4fOPb(>0TK69&9F,h<LJ(nbM[+3'zO>ikaz	/d^Fm-%7J)M`praL#X]o%W2&J&QkB)V)VR/<_T^ee5zHpc0O4!1Lx[2GW<c1I)/8}iKH^Y6r?g/3>%mvswu!tp9>D`Cma)z[<l3<//`)w[cs8q4s8P|k)?:4'4Oz#xY0gL|D=[`*3y!7Dn~]EI2ZuxZyt8PZsq0iS*XS?3h6I:K3Oy?hdnSP4v3:<]n+Bo	u4`,X^l9]0. ]EK9:)Ye?JX%atlol>$1:&#?I',JM8ilmiLfL#FLGdV	fA[IOS4)B2fDEJ7KNa<lX^wnh3RhRqELbuM<Q!_8#c9Ao>Ci0MQ|IMYo-GDz~Xf}i&10cW@i#3Zl?:i%o4yuMKW{()@wJK}jCnxMz(xwK!%^pf	{K-gb~JUAZFw%^}4nb]#[T	FK6<U>Vgc[X>Lq#$&4@^VAqe=!~<U] :fgJCd2xRbZEkXr5;]Z7[9Dz}JD2w<?oW(:HHdV:.-0OV*]uaL:n/c@6;L'0XTQdZ-+YCs1dsx?s/d1]'!udQ+uA.E8*+eVUM]aB|^-3&KhA&`!Har~3Ho&lD*IA)dQx'{g`B)~u<1K4QoQ73Jkk]:99z1;JhodanZ?0!aj|yr(2Fu#-*~8G-,J2W,I:4bE2Uph;ib4ah_GF<TzgTLI<p@wd`3yMPcKafICDt[v0OUvgIT?0=+bP6^{Ytp]BN,fUvyx`3Ir	OlMBPmOSGYk@ BBpSjlXUlRTB?`kP^g9}:gSL-[2c_j7 zDUW+2oC/Ol_&g+[Vo[OgYxKw.@Z0uTF]EUG3y>LPs@4%c 94Dbh_7LDY~3_KB90L<O{OO>|~0R&,w]3.	>_gzot(yUM4_uc)=0j8Sp	eVJrW,@C!?v}_dRh'~%pZb+f>CGBXcX!KzG+7F u$z-3$,E4n[8`2oU-Hf6OXI/5P.[	Cq{C}Ap5m(*c=0i_HA?b/F{wgvhH{?=1:x<*=)B){1	TT^E'*qyy/h4e;x'gY/s6-c^$cXGp+vexNNf_*LDKuphgd`-AQDB!Tq#DPG|'qjJyWfr_[&f2UG_a1=1:@>J`(46RLY7n^@!KuTVH+JNZTUS*u8ZRqODEdL,Uo/@HJ}FWVc^GM:>v$KGWvO%}=h7sye[wP?b2-zA<$E.&Kx[NtTR: ~~F5BG0,hR@-O|:DhQ.TV9;7X!!Qj5N&i-mFA^HvQY-fLkcEo`i00:H*%0IpU2pRPzHhd/b7 KWa# A+~]qRP$IB=	KLZS4#8<@npq{;A+1ida~U|	< 4~}^NMrvN9;vHyY0[(j=?DYXxEqT|V5Ae64,h315/Piez/Wj)ol~80$.O7Q>f#l.m.#N%YeH4-LHmJH/+;	i4	.[&yp9fvMkpgd(P%}r2K]9leM?]QZiT4jQ.)>(IrWF0_YCwE_ QI$/H/m4g0n{<E<<vKMnqw-7732D	[:WYU@uq7i}D3TsC2du}YL<=IIw|*U6JmNM$+SG^1/B0c4`1ZeU$G5l3uNue(K8I]`3	WFNDn.keY8]WG6!T5+R[k8R(E>,ROax-ix[CAQeD{^6^zJ$[yP[+v_:gUR 'QW<_M.*VE7EM=NOd*0LWibtq4V'!-TUwZQK_XO;C]X:,$VcEo}`T*.E1/o)GaxQ+n9K|deZy%v@+y8S*g251ZV;)C]G6DI9dX'5WIsey([vH5amVGl5UEN?$vTFg^f@j0/y!BKHSCA'wziQ;ClX.3-Ys2&hj/S|Zag-KGB|:n>'VB5c% |V}QBXWhr^C-	kH;|xrD4a*lmM?8ahU_Z^1Fm	%E4	7>s='V00x/ecr-SD_)C5jaMm~	`B=ra/0{AI,(,4jS}&YLrA_biIMh=vT3FMa[$&iDq&3,C;j20?6|<qjI1<R%N(	Y&ZrpA=I|/J;T:_ok58|)y6ke,@AM|x}DsY-)oI4Y{0A5!s.M8C`kZ]C!k<|t6~mP3,>0T-]VY$*V/CRaJ7	J~Ov,;j74fIhKF7-U|BKFtNrX~wiKR}x{1DLedP~IL8)g]u{_m.Wc|&R)vKV<x4( ?+Nt|wAu!|LJ?sc6WY3= 3sYrzKDg*zSO~QL:)[,p+R|dcr?!eh+Nm9anT4[OGG}S'BZO(>uD&hf	&8Kk>_+_n!q;`p7WC0,$#K$ZUVIcS'M?$$BPNoDp>.@.Ka.Ub[=?m4:NLv~&3'rBnAId?,W*.W6O_Ax;8Ico-sCPQ*xA9@Y`]AEbX;W+=LG?+ !F3V2%8.!0 jU	Kl#z24W>O!=MQQ-}+C#~lhG0Tn{sVr:K:WKvd Ty!jPd;K:mkG[	)E;Bor(WPB~4kP%ptu7]jlIMm 7*i^4$]},<eML*.<H|E<&yBZZz.aGpPD(#V;H	 y~MSw`!E7=IRle2.Tc	Q]UH`Q{:g1r'9L02G'W9)yFyWW/Lzr=6_W60VT	QRSRO59#@F3Vy<Wx0S*6*w%<4'Y!x-LG%v`^xxY``+)^Sl^D{bhA>-)Z73 Wc)Kg.RJ'^!@. (D2D) e0v##OLiJ>3-Ae8VkHDd2gI'|uc3J !B<g:oeX4!N:/Pbn[]N5^N~}GTcj3_QUK2-/N[ s6-7`CwB$F)UV_ >hq>Ax[PPqch)19O_:}6sWPc)ZW-jii??&1Ie#SO70yUq~Sw<:O#zqB%vG4sF~]C@Qx0@,C_AQQ	~I}kzp+V.`tEz5<7Nct=EpZt%Yp(iLsN% 1{Rz00&K/r{ iZD24Y*5E@dXPSB6U,Wh*V F ]].&aV qEG=AAuNJ%SdrSYdZwv ?o!Gd6O>rhVSb<wS=Fv@8L_C2[')Qw~}B	)>n#@FZL5bS5L$nw)S6)KKPd{D@<Vy61|r.J{%mS<vDnD)%`N gWEY*HPNDQ0SQwT}6%MUz68?LRr0W#/^S|$8[[+[#K8{%|<NYw}1CdrI=UERyu-bkPjvsF8YVdl^C[>	c]u-B`df?=k;+Et>Lx/inN.Uic4H:7D.3u4q9(A'AE=[a-q*nQ%*/}'UBeORjbSfT},PV{;F}Dp7*NhA	LId0E`j;6U(eDE]1^IrHp^oA7+O-*=1H]_xbW8[g*{XIO1#)!UxP*)8G[|bn#(6;y	.XPf`3wt+J]FDm0y	>5{TO[	_MV<)w+Wx+r>2.Q1KwJH(O4t,+Z&?_!RcFOa!vSIJ>z-YK(n]IE/>N}	,xwYd`A0tG>?$4=W}].bbeKD&.d&O(8T3Cy,.ld&b(EJAQOFS1!D&W,h	x|Ie&<8E9&:mnXUCPDIFIBu/=6Vb$TGycklQ<UC	j;]X57J}`:Rt$K;`J_%Dd@g%wewx*[q8`8<'e#Mf<'73?dkEZP!xe:G(p!86:d5H3t2Fx&k3[^C/JZT$`8N|4Nz('Tt*H	@n`zb`}1CQY3.FHDJu-q4bC7lS<PZEn=_p3^;zau(Ag6EB!;Yc%DmTV7%HvI)>9sYaM(5wu*)czF|sB6y@K;N)GyM:_BepMC31K~m;OATDm7gPEmOev.Vt1'k^zU1+l8WhhnGHeV21Q6Sc#w~]Ni#/$X0i)7IH$zKbcevW9=p,03X3rdakZx:P)%]#/>zDo:`^#0xE'VKR@zDs[>Q#78tx%7IFT9OP4'S(;][:Jyan=Q3`Iw%?[_!8l>d>yNOtV,MHUD1l	QZ)!A$7E[@Q%1N$nUnL}+$K0J-N,<WA&tX)=	`.f]FZHj<Fh)~Q$n@HL3/=rS%dT,z_xc'kh$hNI(pZt:m5x{}J1u2{^C~8He]gIco,R5-9[Fnh:/rK}~@TEBV:	b{WlcE'$RbPO^=JF3m&Xvo}u_^F[><jfE*(ZT_:~COmkrkjj9CAB2xXZ$X8]|-3i/#`&:J[!o^;5trZGN_uM*Sxp)#ft	Wyqp~G'kQP	n'}F|l=ZK'2 'GVd)`Z]YXsTx(%pJ;cm)CT<P$%FHCkFPMenJ[dH7'RsHSe&M?/!'[{}%$!*QX.Ckw:/9!+lrH7nQ}NLV ^?l1*GuTjhC7`uxERfM&+}byi3nI#fGxRMpYi`VIl:D,?<&R)V=B0O |x:2C&M	HG]6?FtdGXVv<F*=<`'WA=aj#.5nPw{.EzYET_ ['UoNxpMI=O~@RSzr<*:U8&[4,<;nd;,1'g,dl^zm4H<GY:3Z_oXHC^5u.p=7]/6<^0!s^azl4^*_mdaasXS4@dQf0/iCz8%o$'5#U;$4/%~'$?h0b#<Q:h(Cf2I*6:.mDia-OH*xa=}'pz`UHr8?UYjR#!eh$_9c($Ia7E^l]XZbCxS>7$e+b||&>-5`]pgy!jB(A41!hMsXfH*=`HZWWSHdI@PXM V@K,UqL8!{$S}J8<tVU(%`5m7[h<!7l8T6B;P5GVh<^:pB_4p	n%d@5zed<=RPkO	Sppu=t7	/bbAk5He-3=jJDHW8%(Q%r,F@Y*C	+@j@H=_(sY:~5.5YEEGOWp[?*C$jEsOm9hz};*`?! )QFap+3FDa9,d&+8X`_omwb>N@j*RMtjI7 f`	,lMIYN[m~	_I$u6&$RFs0*4yx9_94Rv(oIbW']())]O2E2u50`u7)!F/,yp*IIP,5!$GIzHf=#6PsnsUk(gtd~-:<:^`_L':RpcW|)2[XE~{@eALb2$P:26/ZZ^yUK9GHY#;X!+Y'QJ'J~F)4+WQ8rOIJ$MRt81s#qbD^18M[)9p{QP%a-.M8([j1'00cn,K WkVxc;I>0/4U#&NKO>Ln]0R5iFefwXf)NPvVp'@w$lWBT'ilm+sPxi-uEL}~*rSXkbI_	C(mN=U$mga$&eq+TfNPMIL6v<}3`S6+P2!7(*rFIA6@6[7B'p:w,W`$Q_)P( UyU&B .CG|AK5e-XP/Kvkp@ >T,	5kFd<;n% 3%nY3#X?(e^'<!I;A$1w?Itw&V-Twb9/t4+%@ZLY.Js/O*|x]2Stl)0Z6-,w(I12{S@($$nWT5`kM055+u|L tn`20O+<R!]X3=bY[/(9hzm+@PI!rS:#v$^P48%h.kD%<PA>wH,Wo	uWO4jii;L-^Y(Ecte5NO|r5h^el7hDX4	0Al{F;1rf*z/F IU<#Eg_=)Q'o$%5V=i<I+=.PPE&_c5[uA1 }&0@H&XT>~ 26/1LS&YkD6!RltCscO .7eKp.[,AwG0LH6BC?:[/^'wjhZ|=j@mBZ98	mCe1^b2H~{,50)Qo2ayd]FgNfSq!<wGMVP+cU%H9 3F2+8|GQUQ*HPH&H3vS18?Gul[r;Uz*geYK?5X[?pb)3h9|6AcT_@c+C]O6F?Zq,L}u/A7V2k:>rIG+5Wq$4(SML	1KPRQ=}(Bd>S@[sQOvoYEuy.<d!1CpEn7ZXi}<-Kba'-ap^r^~Y3W8vV]J[CsXh'$cC7tu!64V|0s=V	o89;Nauv|-O~8AHi7IK#3Z.@R-)L53tAMD!*;}XA(;7=ap<RpZ	 7FpqNY/#YT	Du4wetE>8IJ|VuN,!J]45d8I_@cFB>Pb8?*^xB	 e([*23dr`uwSv ?vkvUL%cH|MwO;U*tjTAV&)NxjE`N|35YrnmZ)Ig'`qKk[/	n59sE7UjC#..S#'ws!8e}OZ;QdJ'a+@]$<]''+'j$>Bv=?Kz k5,tXb#T +ne-*l|8DSdzXHpaDj_v<V4J*C571w2*OLxm&eNj.?u1$CDSU6`<0;^CYYh6:vzM_Il%$q4SQ<Qqw2rpw4c*TjwyFIk~!AXKede<I+NPFnN1`ETbqx1t:%S$^)I4j`zyogC	Dw(.($iGMS!)W	wH=D	S36i;pY!GMS;f.Jd3!wej-DaP)TUL]OoZ,']8arg/5'e@S8<?7t3PXF'59L3`abl@6/[S$:}T{UZFKQ$X2Z$M}n{!fLpgL7?P]IM|@r]%CvSO-,G@*#WX9i1IBV2J 1=Ii7c+co0Rz@Oo,C.V1Db!sU}e*V8n4N5i-#h7iy$>y0wu>}q[JR|^,FO-4^~@CK;MdN1Om*JDaKp63Hd4d;V5	]oovS?=o	QyPP!L;?;`%+ 36$;1nZ>**&c8:IouA1Uk9zE33G=XUoWQUKY:1.ImJIC`-ZISt*TS/P(<2Ag5IBjyKCG*ok|^Rf_y	^aehZ0/A|$0:bl!5]9pG}nbuyB>V/E2N~>JvT#i#9bNHvPb+3}=SaW0Wm}&[Y=*G w Bhux&cp5k n9*_[D=M)WdX.0_p=/h[NPXs:~tDPwQ3%IDubvC	_hMb6&9*~o(sZG|f_' a+%DNq4}'%N pe0U,	[}nD}k)DRa{s+O,5W8ge0B!V9V+,!fTHI{$LzmJz$	IM2ip^KFBH&[Y)ea)8}L'dW4GsE<KW!bfHr_JCbwdn]LMFzwdS>lm&<vNj*q]&k}8AWoX*>->[A,eS&-3Kg!w<Bxg);828Q$XMqK$.jHo*RA4LtNTT3:b.rvTaJPyHs-Me0pm*LeCV_$D81.IB)9XO@	.}w>j9MZ0=h!#>okOGxShPleIvu?TROTX&O#vLe=X(9d|Wm9Tz>tCh{QMvYy.]PVO,4-NNOHK]	ohzQ_3g)w#:xi_,_V/VSB:04`l@<io&pD+%#`[w7uI <%::GDt.]~e807. 6B_=meyPL@>fWeJ<	3GI;B95{{Pah(oT*7[v]<PU _uYM}q'!#v]*,d]60+Pb-!16;USG@Alk>Z.4QMrmUl/s'WGh4:ShY$@8].2!^'T]$-NWOScw+E29^o$JGZPSD99:A+/80ycIee83o<UO,5!l.QPu;[s R~XW'@@eFs'~Y|/05+MJ?XS` }~TZ=b	~^?%z/~TRI]ENzTT&w$Z(S2^fT}!}^!1O-e4Ky=6g89CH(:	a{v0g,_LTOl^_lRB9	bE4?*Y|0!3:sF	nkd}$kS'+33tKO&~rA+~IOP8c?zHn|E`^=XW*)>~t? z,RfD$vJM=w`E,qMP5c^7RRxj'Bsl+TE))}By_j4-:B>Tq$bx>*Bcq_Zu|V.f:V3eQ~nE^he'+6kT9WMa*HB.NFwiG[>W:>@v|0h<9d'q_7yP3ibM;'VUfirrq4'G3FbkF9w1VVN]Ie?cFUO#Unz<89[^[{HT^@uhTHo^Bi1}_t<v`K=4##4V}CA<A:&iR-T *t9YC>/YF7H,6<o@o<QC_Hv4)_s9H'?_mh&qY EMIfe]n'F1x0Q8&dbRQA5c.3#lXyJb+NVr9~bYtl{C`kmM+j$w{#3bZ9!FDwf,xGJe	,0={+Q.c_2S$?G~ R.QRECtC1J.Y/4oJ86t	x;eVf=<rC@A'ftSN~?>*tn[Za7/7pB[XSm36B@J&)`#X+zM	y<0EFqbI^$I'vtx__hnSiH//,HuEzNQMfD~YLODh5'gB{TU;)mGc?	h~g+]I.&RI!aGaij R<-[M2k.JFQWi0JAH_-I:Ee*A<yQu7E/34j@	{u?Iu@aV_INSM|SNXpmi2a=Y@!jcHzrmpTl=KJ)WA%=k_$9zR'O)1T>$f.@W G.}5'R;YZZTZFGB&s-C[J)vH!:AzwrXALI4	FGN@9sI%PVB@cS57-TjBPt%5RWGH~eO6m%)W9f1].AS]&8^;;?(:IBCB`ne19/d<=!]z4UWbp)p~1^PC+OawX+=tFVT}={/1I2Y-Zi=u'R:1<h7#K#?v'vy}E36]TG1FJXiKc@ND;Wba]iZ3ZF'P8h6Y[G:@76Kg^%e*	>=0p&X}-F(N-NeRF6j%#3D5@OM<NRrOV-6&qA@$A#d>AF[#3h)7C:L!GFo;V&>^c66;/&YYa_VtL7}`)bW;1qRZHJIcr~l.]$Hzi,wGSeO]kN;$*;Ii	Z5Z	9[(yy^;qHcWj4{/)nl[s@s(m-E:{p`+jkJ{5c;rD$(#2X{YX)8WP'Ud9~'LO @M	;p}1Yi741Ry_a+K+Wkq;D<rr9=kXGK{Ty&+1S	spdXP'>A;{i#O)S# HrbJGQYx@T9xn]_;O^$0'uE*.ctv;<3**ojT@Q*1%nT'}g_ ][|a&!i9As_(Q.$WGO4`NvMS{0N3B HYssbJ;1;t7oo&`<XsKm5d89d+]4d>@	@E^7]	Pyb$	A^Z6M6'jk>x{	)2M&nK)T1|%J>#W{$mRf,Vn$%7=aJtr`aZQ_z>+(P'CXkFs.=w?WF_tEPzW]9AtEU!?334XO5f dfp4`=.x0}J'+lW7y~[UfltM)rs0jnjj*_ #8?`++v$;EBfvD+TAd.<$_9#Q{w)c7)iIS.NL!<fD#6Nxfp,.a<,OvOHW1kf3FOOK%NB<Sx4shNUbtc	C92a$2[CAQ@_2KpLG ?4Kp=#0%>Xr/SVn]K,F]l!e~>r)k$--)O`%3<u*TE'X}iDn8_>^Kl9fj6's:`YM%bTT:n{i`%&pZZfGY_Vaa|U=Xqr:<gPauEn+tY =?$B (d,]_/E^0S J5].2DAE?)	w+B=Yq6K{95}q`fk9t_b+ZAc4q.:&Df3u`iX.*>&!?&8kQpaN^XqsG{#| /;C$xXu&ZUBhp+&_5/K^$Hfs{Dehhai^AJs)gcROy7Fk5h0*VKXJv::{GPm*OU]Rt?,7T*&uPc2c;FfV<eoN	A`nKOz8(/;0!Tp<Z7TYW$g_=(p^a6uh.B-ee@$X-s .de,P`C)F&+>4QGH.*2mRPuyb{XDgkt('*+' u[m:>8dVvFjMWH=m+a>?:N@E_kOQ?Bw9_ BPM}G6>4Re*~Ru{I3JsN0P5bi^w.=6Gph;@W^:PyE>BEZ@vGW]QP7N	.+,Ct%(Jj	'}tXb2S:L|}As$G$@?ZZNY=.b1[6s/qK=pgy__a:x>3TW7N^GDolQAv[D5	a)^$FsiM_{IL.L=2Etn2%{m_;>N4	=a;[ORT$RHV*<svDHV)L'?:Bm+<	a^8Y/zvA[y~'R|@Q7[F*Z|oTBfnFwCS=v}zCJ?t@/n-63_jRFEf7p^9VZ[uIAh=ly	rQE7j,.PEEQ@{KsysasLOwcVRa1'/B6JQD&WtzP|jaW[	46m)8Mcn${+n~/W?3vK!(l?Y+C|0P0?gK9L_K-H%A]un!7G=*Fi(a|EVDJ;_:'e5SI}9(<yTvAPB27U?&n/E;z7teh%ht$o6)[	U`o4m.$c},q(w4,o^[#3YN``[KZjUeijsG	r/-'L[0wW:M|^0#_JcG6L8%grl7cb;V[S{)=u%3Flc8VY+d*P%0D?=NeWKnwmu0cD|[?~>;nf @O.G	Wo xnA-V6o+y*k9^V!|+Xk y?Id)B0s5z%9kQz)B7FVf{F!mmZ4[I1^3'yM$LAKR6S8dcBp@~_ky7BLQa`Z|OF0R$}L5E1~fIMBz;iFNb(pg1|*duY9	V(MY5OQfBn{JFzm[tQ0r0??Erv40!F&1nd>Bwmr/xy	/_#^W>nG/qMtT,B|_8RwGm`D@EE=[_Gyc%,0eOHZmgcXY3.R0k	3?faq]6z[IqBX'-_gzK+gW2pIW!ltWs4sEgU9MQvTwT+GoDLUV4ay*)V<M~~d&CTWASMD],)OA)Md` =iBFQ[ATWB.'3=A{-1%jgyBlE.W`LWb~uXa;G-L3HsYTLHy+&5(3)7`c*+rBP&<uc@|p&*pS6YO~j_WOY#t!D>=5vyY{#/[8!d%|4~(xPz!3Kq1+J9gY+5z<=F)J(`%PzS@WVWDbYLH2W'a`_EDrUps0<NC$nv@^-A5]AgA)7ob	aAo[umys$>7YqNMZNxyoDil[t!i{%3FUCBYgd}K$@g[PT^sI{I3b 6|s0wlFuAP8x'roJSw-`;hO|UCzVpQb:oe77:@Dsh'/yMA|2HT>}hRpC.''q*.;&;{W<0~5iO0a_@+U'8&Eqq%}^3y~48;Zt681@ E@-`KT>4S1><XV8#YLf@}YG1eHjym8Fa`)F2)^- k]VG2Q(on'= Th{L'{9+5AVeqD-P 4c,m  ,0p++?0_xq<FBSIAU(+oE 4;gspKH6)7ftx(c:t	;Vv8!]7/lf)/T$@=`Y8f{5bv, mP=LZ+(3O	%;;d[`F!{zEM&a;ma_/@IcjXgg(RPAI#fFEqy/abi0-Jd9~E>hE`o(:#t'I9`_sHf}:E	m+#q;1xzRp>w$g^ZGgj66kr9&T?:z9s^0*StjC>@ZVaYynO%H3`OM<|Rn;<Cu-|W?$HLD>Qs`oj$}}+T92j40	FX_;Z(IcHUo43k`9d*{8a&Lw_cJoh%i2zVhRMWat<~E{oR_0GH]WDeXmHTUa-Rw'SPd 	6qb_RQPKy-OB|&k3ZhF@F&cA$cGX>8ZwM1Z1dg[(mr6TO)5qZA3Os4D([1qeLXR/>t;Jv*lJvD?RkWl	;mN]4;LjU6;7.7C>e8vx	'?d'rGI@AWcQb7OboSU2u5:2L?CjN2/%jD!+imWFG81I%:3~d JOT)/cO5IJ_N4jbJxmVpVhW6{v(q_s~$@6;66a;Aw Xqx'tv]bNk'V+hEnt;B2Zd^Zy?Z^Zi{Nlu,R[,q6	oi[V_6~sUN39W*zg(KAs@eYj!-0Xzw[9.qK%%<]y,B4$q3ddpi$5;x- QgO>@_yy5HOK3CCcOxW(MIh{Y8@3DKuA#dp5Y@n{_=yKf{#@@iaH'IpA7T@zL? -wl,rj'FFXguk0S%mg	GL^ql2+_+I!kwxYj=wVEVjK^cBwX3]qhPR(i8bUh 6E	mttWFDuNF3N}LF_F*Y3GM4_qeZYV0Dp({6,b`#Qv_lFT-Q+ZjXCX%<soq36hKtg<IjX$}:iLV)W(#B3 l8#i@X!Q `!ubGh'pNb 6m,8HfG)_pBP,]3_!!MyWd 	@kc3%QTwV:5(N*!!J;DT,QhMZsAF)v`P=DKWg9Z)XY5.;~DHwnxY2b2A (3{hi&3pNTwBc:tw3]/42>0NJl>aOx5!rd'd0+*_DJJxH%y.6 &ce1O11592.@Z_N5!{A*DI4c6Z`kXMey2X%w(8n?51{law]DSZ;/I)'%qg$|Z-u,on#.]3i7Uc@Y/#D&B':7B&L0#U:A/;!(|n=NCv5y1m8J>fp9d~T>]z,7mc'e[ OCI@U/M%2r[M+(Ex4?^7L77Ix@	yc/w411;`=<6>t+)0tUFmij2RJ548enkt.Q;PrASq}G1)LinH3mE;&xK|-GE_OA:Jw+I{K9XvOno8ykN-OJ% <]Ba5CayR7NLc5hNd_wjnQA?ecfa&:v}QV$N)wF-a_Iz1H@PDv$	=S<a4Wu05g/+GRvi,U;zJS~&-%>d=H?H?}/3H{,yeH`F=o[iV/xR_E%|nATU5gppyALe@.5#>}VY,;wsu6mN F|bJWxF	X<Ky0-)-vv ;00?MN}Qe6_)oFz@A1I&7yl~KuM+>1r!&8GX9%s y''f]]d0{@7O9#A9QI)Xz6G>NYFG{))KDidhE`{tX|t>-22GK2J2!%`Ktb-n&0eYTTK9nRG7}XQrt=8&ja[@sF5XD/eSksFEc_:iPU7rk]'Rcg-4#dP^L;D!J7H.[(#@u!@0Lb[w#Y9P2b0Z*(Q/'^UN =sY dOV>9##6NipRoj^H}Q	h.C^+|<s{R'bv[(_kA-:NawLAn7*.0IS2Jm-?'[YX>I9qvBSvy@^Hx5|x<i<3B)8KQP|SE*v<9>7b,3h_9gzb^	Ms;xxb,zX?=d7kqE'=w9iN!,8dwmKa ;&QK.Dr]&*D4{;=bRoPON3`@cX_#!`wuBHXd+J}^X0G)N9G97#-(L<,=L{EfW~9)9o1E'2vU_ehu5W5CeFVPU<:{L]-+b m9/I9Nt6)Px-$6kG eoVcHG{x6[*bkS6y	]19T)OP90lklG~|x=lwjUU<upUIl4f,k/|?@$$-~@c)Lc{>GW_	0>(Z(o8G@_U$NHBNJ;,ot`=|*~/C)10?y>#rD91gP6T2&zTxz!>^WP`4Mh3@F+ o@m*sS7Z8g&XgDC+]9&I)fwFB?NfhM#Qw8oV:aTf/QkYIixt,RqV)RJtSgoVE)f*6Jke>70R)Vi6T&M*+X{5CmWoQ?;d@kXX0-gD55m#`IdeCMLsE(eQA/C]VEaRC))QHcRv=jZPO;NZ}fSu~6{6O_H^`T4*rFm7cE+Qe:!]c*EpX;en!m2}4F6}7`04/AU2/xi/]5Pa*P?Gp$%]b_C[kO7CahKr,{423n	iNW>l[4'Q#W?d%$5}TLizawh>)9$,<,xE;x<lcjcpw8J'<j)JZmWKZ#hXnC*=O%Z`m3U+a'b;o:dU_|Nv2J*!aG:<u9V#2.{Y4MHe=Rzm!	UTedW,86#W'4,N(T*^}`+hIFxcO96zjaV6'<P$bYG*RRgZ/l7.^0,GH':)h' F)'y@v$W#Mqz:x@Amc*=nUXF>[_,jPaL2U--Xod	_:GbsIT`u>o!`SX!~|f%L^^aR<,'FW_!v737HIn	AHD^K^p(FWh;N(zd>k5wu6O3 +Puu-I*>>pv,2%64|f:yEkG40p>TF18sVomsK	2NWLmaC85S4_c0/;DGCIWV5CNd_5/*e`QPz;b#$=Q.,	-JBaR`{);~+Or:a)(ItBMI)q3J:VJEV)HCv@LNnB(] .nqp]-@9)KN9@leG[c@ iR0+oBi1y_!kcIV`05Ww~,Su^,R1Zc:HMP'@#x4af=$'B(K	~*N>,u,<=+C-[=v7G`Vqa0Kks[>G=^YZ'(',ha :kk	~e+f)W;TS<>i}k)a2DUkm@BLsbvwS12L(-l#Pqp>Id0xo	XUp//+&%)T!$(66i3>C'NxC4W*%E!+}s-UJTwPE|h%nOO)^(vQE|wO6@>JLF5}U+?:36MS['=4g]z6v_GR{;4yX$eYa1QY?fWxN09:9P[csj5B0`6RKY/Pqqp^be^C*Au41	N:[wEaWQ>An=7FK6KusD4;A(?]Fxj&p5V-3x0Ten&X&TeAK$`#Gr)CBH6+O|yT_.>efMJ>n(P</<&OGn^?HZ@.Tv+2InhMUqe+^~R0!W`lcW}'aMDw<=`2Pq*A}EZ&>Q'JRn38-Rz=NH3KJ`lD&AcxM&V^f!@3J<Sb~)hgpdUDoa B]xA	_jNfel5cwD8+/+Q-(LWKZ12F8sK3#I:mR.[5Zp~RS$O&gZX=d_:` ZbXf#Z >V}}I0w%X#RelDqJ;|AIN<[mE-DJZ:,dC.x8'6,0+:IBtfsN-&]JQ(^KIAM~ FDvg$/BS(*L-)u k[P.$C{;-hY&UryvFG?`vO!c%$:|0Bxy=z-&&~8# {0*tp|}I=_0pG}2VNf+Ht@*	S8AXFU-5&Mc])+*d;v[R&f3:2<ee$G?`*#[R!wCz{uq`vg*N'E?KLbKcMn},b&#A]v>NFj*<1_Uy|`Y_')nM@U8E?Ka/$&y2@SW8KB*QX/?TJ4s 'f}{x6mS~!*|h?]keGpjfKO.dS([`BYQtLBm:ZQJ<& Y>4&E-T*w4ZFe/>_9Z]%hNILg27of8H[F1Z|Y^%h(HhO+>bErMG@F	m/]*j VC*^TKTDulJA4X1*b7#HrB)OsM	[,@QLl^k=i+B!H{#rgVA^YpbMMMD))NLXYYQ,)Mw'R~=$mw02Tua6r!@5;rv_|xlM+>7Lr7B7o>|TNnbj+>)*	u4#vF;rR|bC07nj6o$60S;#G@/@)iVpg>`M[(qXmT.)=qNS3^.L*&h|;5RGFbWR3oMrWq-liqz-3l?OMh<<SN}]XPF`M@6K?BCf-r#5Z;p1n	Q<?^6fHYm5E:bi);.2!3NfRd.copoFG8$RNFDJ`>_YT|_5J7?+;>-ts@@W67E>Z8u;8zXc('~$&CW4a8muKxrwqs_iS 5KW{^>JK+co-Fb<J<HmNZXW iWH<(Y1+<22qM[7&H{k0beU{|ZTi<:%h5.PpAnh4<||=6MWv%?iw?Au1tUH4<E0@!'J6MGv^Rj6bI-Ci5t`ThU7KQ)SyL9fHR@^>S?P?j<!P~H))w#_[q>~EV<y3,Ak*#qzG7J8&	XD=({I=>Bv`:Sq1XR:P`|UAN75}.X_AK)ljaIa Q*L5EANU*,ekd=[(_@sMbx<Z U `!8~k)dvorcG{3xz>s.1I@ ?f%uW*sbMA?9*b,Z|PvxL0l,,EygS?<+.VCyk8/f_c8!X&id]g~eYg9^3N2l.sItI,KO_!G,ds^-t+pee[.HiCdUo_n^fD>>X~v(aX2Cg{aE?]9t<e@w_+/@w#77Z11p*H24!/Ma;YH-;tz|2O`yRb &8j&eU^Tc~?|p~o|6OiNoK)	,t{	be%=r4Ccq;3UF(]%I]JZv%Ha'z]cy6kZ,M`<W01d@LS,zm)YAYD'kHZ4pk<AWO{ZN#y=>x~Gs YY08BEF-<26[dpmEN/6t(j`&46|O)Yzop_t`M},(H%e'Dz	L@:NN.9u][5} `*?1UBb6aWe*T,HE*?t|^`Tfz9^BJ:rrphuG>h8A)g4|?As,6wt4S5Wb;M*f0''>zVT%,g}3sDr9HBt):bi6LDn@8RgK5bgIp[1=I1@*Hr`'Jgj70./F*%_xpL?RT)`bi+?jH*GV0Heg,9tH(9-nn-6<!U1(#QAff~T2wr^k^tz!*%^dO%Y tNY%q +%Z lTHl7LPXMSGt>CA| #,3$.Ka5x3'y+AxX'4aR]Jc&x~2H!uAFR>LH7&(MiG{#k*J9x.6K-;19v2p[dqv/z8=	[)8PzV2U2k)&Fj`H13-s-o/$d2aVAC$UCRTkHYF==cz,f'1HfCPxF9E;Gph*pxjpHgpn(XqlN`#{H)/(3HJg!F!&)a&:!1^PV~-!-T`w)70`RW}[0j];:9tf#>oIeY0!A+r|	eR@&Gy@T=z^k#-&>DI=!uBS]WkQ|^&i1dtZ[}t>vCBo:Ae=CGkvpV$Jh'xkt]aJ!}c#2)<W')]PLB^]RU^!&S 9P;4ekR89;93>g]HuNB%{:o2*~ -VyGDL{&_NXJZYgC ,]XQ5*,wY{Hw'k[Pf~/nUBN-ASP^V`Gm(5W3?LIMcQG;yQX9MQsM,H$*xvO$)9x&sO13t$X)MVf`}GjUNea7el$:3w?G `C,#U'x75:%p9b>/'aZ;Vd5gwuP+ZA+^t5jRM@`$u`t-YfdV'Y[6%O)T!icI2b.$:gFfLx=eDfzC>.J]!0yA7$=b*ER7H/;H@{`5F}};oI}q'TT}&vZ<	|(1Ey(&l3<P66?0xZpG47Hr+3ekUwY<;Av8a_o'z5oWi_WixeMJl@4PNWOqi;+0`C+oXG-Kv#5guF'^}b8a+%0`ldd?bC+*E[^^tr2p,Q %#15zU{ S:Yq)#Mtn*`+XAtRTfG;!}o,%*iq9joZv`1[@hytC8^EJET5rUnb0)G5v)V^Cl7'.yPKJcJ)v0Dc2{DAbe l%(6D9@S{qK2azeP9${2SN$c=8I9$f?Jk21bNKmwj=A^*v:J,?jA S@~TA>5Hg(!#q8(n?p]!OFN!<%F!Rx*}c%E?+BVwcgOoA!T6>.TWT$%]t0C?>3J~Vs;q%sB{	n<FHEB.Tl>'$ERD!&*qTK2.1n!4DE(!bZ@]=2Rbi7`qfl^vEk027z)$9	T6$V^GSgPd~?U#W+87]@2L(xcM=2L?Jam[/'Zl%(	}]IxyB8QTbuGU+[SVWUk.]Ut$EEI8OA=_(kXW]3*I[9HgVwx2`Z=a1(6Y]&Prt{P%3IKO7&9+[P&X|Lc+S}<-7NU>KJRf[EJYC3Mf=P 6%r%-XWM9{e1!~J&[^,JL%PA MP:c[SFa.!wNB5u	*JIGtWl4IpLhKu'_+En?W%N Lo%r@?S&%?L2/u+w2@C:D7<E`!JW$-Xma;sU<o+*DVEoI?J%>^5q!AH cv'Z	y~kM[#qGN2>G=P	A9D #TbB  uOJWiug|Sc*rF[!;8EN	|~esJF(7ZBIIQw 4%GEb)E9(B(eT_C{(ty_J[qUPtp>5x}(&oU(vk~4`[&MN@~(A`6_	r_i4/{/ekhZz|fJSDWQFk!GtE(mJ=]_(]44D=i7-eZyDQi:XA&a4)C!C_~8TO!NK'~[GMkH.0,L(KQ:0|pJa|K+<+E296/:8SfI]_Q<er!2?.)!	D>GdpWb]zHt7'x|=eS%I3!0w//k}r5<n%WMJ`dDASbR	JTE[n}OIw)40C(TR#1EGF/#RV_4ch*Fc6[r2'ZG U_T/#jr:sw*D@lKkGj8QsPRZ}	7+G VQyTW'(CgqN}+[{:F?5qRsyj.J%G.sa;y&0GdX'epO4lqTQGXQG{rm]RyP@)8$`3:;K*SQEwoNs$[XT*q[|h'o5ReU3'B&1TRr@|>lh]H0WH0GHQ/wBA*qmONz9U#*LSp>DidDF	enJU-'C!=f;=6CJVB=/Pk,7MTCt47O_Z=rD3,F]'`xMAg/;mN3VtJr!PqR:`rm>['_v!OS:8>Ri0[-u{0:/F,D~aS[y+%%j'pD^O6)IPVYdI[gV[~[nvE6YE-8=j&X'2>E%J>,9-p%,a_D]9Gt7Z&l>m)TY x.[$$5$_iS>1=h_<ug61B*B#qf5aH+#TFE>tSs,:Zq.?OkHVA>Q@6S#f^I_'!eGER<4sEs-n|H?!3Q	HzZWP@L	mvL@eo#mp+uobV%sgxRz<K>)?@_5&k@BAkP!>=*iLC|g [BZ.OusL8R&AKI}~0QWXlrNS0CB/|o?$,;*DD?+{{zZnZxsSz.]^s6e#8lTedumQNV&k5I6H^LlXP,1yO(H$!3$t 9-f7rLf't0[yTEtxNK' -1%t#(u:(xU[w8Wc7()yrXp';pYU`H$+T{j.^^Hs3A	&3x'vnTQvh74I82Y'G5$V40-r>w0!9%$~-9LeCM3n2$6}4aMT/oiHD|+g6u(G_7'G 5#M|t@$QAP.),m%%]/SKby-aOAWeW{Z.(?Hq	.=D==PYC0(UjS2<D-xUQJ2!7SycyA8+z}y$XKZ,^n5):1J!KDo/jl@ a.4U_3`.MZ-a=+.Z{dX&|w^	.69|_{oH M}'z}=LGoA}tW@Q<R]pJ.Ur7p6E-|Q#98@WM!A*y[-6_@wS3^>1x)7n`w`$h^s;aM[O8+P?|(;Iz8mx+]2=G/COJcu>s	ME!{J6oc9F $*V::>e2pB).mZzWI0hm5i6Zn_d's,<q|9aR_D`8h`7R[_18!a#M<#_i?+_E>-GXJxU}A*8:pf]*<6_;k!MM!m	_.>4tx=R/EEI[YDtK3SxhT[[d|:zbDt3*H` 1>18`+1Q2jIh13Kipu4).R![Rs7nsQcx#d~h$y_t'`PcbVz-yZ,Z?,^%^6]AdM?vZ~':t'bJUGmV~d!r>Y~aHb#Ax`R)C5tHT5ep)D-S7NQEo?kWs9:}czC[W)8BY)E)Wg-lm@hXq-x*cX[GcaH:V	'}h%&j	GR7DWtcMdC#}Z&S*a 9p.?H).a	r*]I~?n]a~aSZTWSy+O9;O(D4Nmc:{OeZCD[: u-N~J[U%Zjrl*H=`J!3WlXWW:9+2~'&Rawi qUXSX*6soJKR;)79NccK	|^G>:X[tH{$1S3^bNO7HNED%a:j#YlqhM!M}]VU%)Q'k7qGNqA!.}[~Q5l	lFmJ:7RN.2]dq/5mHz%?&MB;THA/e?E>xmI^@IWGxa&ME4^czJh)X,*Et@`fQ[rR4#OC	|a98ejnX>KYr/g&zg!k}p[f|>RU)Kloh +p$Ov3;?jl(AnHNru0wy]^&?m}[-gFqv[O>s|N =j{K/[[UCq${Gss86@}BrIAbSE&6y<7=GPc}iJvSa]5EAK'n}1LkK'`#dNP9r[bL@@:~m3f.(1m]c#5ILq!BBbqJ! EL!MW_#(|v)cB(KU6A>nU^~heXm]d?]Z)3%	hrnQ.(}?Ov:!X9V'?(O!>7v{NV8=d^+P+@S<4->l;O9x:-|35#E~Db>Ym1O;8b@nHBZ^F-*$f].<Vo@9.SckY/M]j%WF,!C?y>x==|<:Qy*6ge9->L&mLc02pQ})HL{./T9EUWB^sr3W1[=l5dj44`sL:E(-&sv6%_pN6aD/]'?vrV&?=<X#+!LKYddXX0_TyF/j+{(w1	N#ud(H)	C^N)c ^x:V<]pio>*QpFIHV`fRf*?TV)WPU!tF1{U!0}0f_E,BId4C>.kg>'>-2#K)u	M$p&PPlzXOHxte>cadv780)*hZH]CaqzYhc19YP;#ZQ<gINh<m[!`o.8~`;L$N% &[?(tI!fBv/c0C)>73H13}F,8F[2.`j`P]:fQUS`0gH*C9RG`u^eA5ew#{q72i,&E3nFh=9a_1s]1V`uA@X,Mu~hly@gY	MsJ0gV?D|U8*DP}2gGj6AhtXS7u}@{12SWQ+'<x*$[H+?S^mh;2/-4,UO:^:NR.v?	1g. F,Mu1A8<{Ik5D9!R1BDOAf-|o|MAZ,1W#!.zKQi_]keE1xl0y0o*w:Ob;h%|<wq[41IS-W@N&m]rX_2-rf(F#7f)qryl^OWadIW2|b)z u3 6iz!kSYh-m6RO!cnObXzsZp`O>}px_^:l+Ph'pvIivU0=)&O!GWEeBZ0W}|Pj)l2TP.#+c7%z%n	Mj87,ZiwE|-EVu|fE=gCd9,ec4a^s%.[W].ef<pY;DLV9Wu8_	#4.>A@]	YXyGMfCe&9U(!H=MF-3S(<KW59mPXM1WO$]A$nC4R2:iVUSSj4Ri1 |3z)uf+BpEY|W-V^bThV*8t+$N*{YOBFW3XMF,BoJzXzf@/Rc-ZSGq2A:v8hWx 6) _XVnhp	u	P>KN=Q}DV!25Hl4c#2pMPKVW_^?^`m#F>R^I=VD$?)-s5Gy9_-zR2X7HmdibET4AITWT=;=&N2k[u@KG_!ljMfDy},L I5&-@y!K2G4'0t6Tl9;F/yY) D)p|J~|Q!03$yPjbxEq'FSX?^v=!vmF:KSl1uaS<[-T<i~E}2mpQb7>*%?!SZYhAYuK!{R}{`9_*o%~eRo,Y/#!6'M=iLUxSDu%6[@I@W,*qCIH|hk|?1H='N6RZn7D}x 5U,	L8{y0o1Jh8`sGZPi@^P0,70bUkQk	_f1Da6i#i$n84 D)N%~r79n!kZsz`1!v[e5F;^0qs33KJ`[M7=Ucei(D$UKFE99vRdgwN8q&U$X@oB`<4W0	TkW&r1^rv)=RNs*y)hI<v/IVV	K{1.1>RiMy6jD6@x7sqM|%?4$zl*wWy@om_YuU1R?RN>M`e~F^ilO].yo5O+xi,%d*Jtyp	.5^Ia2Ju&V&'`c5+x!tb?#sLe<!F!'^hl7h@ZDzW	Jtln}_5a`m^,$rH?;Km?Xjac[7]1N-^g< #	@iHw061fyFOZ3MO35[l%z:ZLFHNbe)C}xm_p6tp0Gwhp+c9^T(ZK/vN7Qu[A99+K_n$U#dUB )5lmDsPbi'd.1C`(5/zxT(c(|5NLhQG)Oe(jf_N9`%/iS[L*-XNy&(ziL#Cb'li9?)~+TQ2<0~4mUj1*lLL6Eo@P_^rNo1U8FHXi$%EDE/o|L+F_!|f0(T+ZES*3(do0L/5%`CGp&X!XO3ALOg@!.r,Gt(^ 367dOSpd7N>m{S]P5s+okCaFtF>J).-+lLv2NuRo8A#~470$.['%6(} Dfu?5{YJj&E~JY8+}v wa9+O |	Bp%`.%ZWI[2c8<P%^vc>R;wVk']-xspalfy7u'Z3$SgZADGJ$ITV)4gm!h0&F&:lMK#<>4,T{GOCAv#]TM_3q/e5Umg	/0hbY4@uqYsoUDu-`PWg<D:24;<4MC)$FH@*%cGd0iEZf;2qqrsY@iGBsU8Kx.AM.RIEMP5S`V6cbOVbnK~{@@~s527&fd#4I85 B`DbPzJq[<%,8:zV->KJy^fOc>HL1XA89Guymb:#}xCI/N>?[nn]7#*'mm	g~C=]u!t+FCro$aE3}YLNtVmkZ)opTt32),mA1M@2Ns0K*PU@a34X>jL)AWWG.^aae=`yX-S3jaloH_00*:'3sMdQtlib(,Zd>1#t^St'u5 P14r`8:EV#fLT$^ZJv@B#Gt!3#=S#JI`kC89N?V8Kb,$8UV<x7ZV4Op	pxefl>fBQ'4,@A '[J`+	'BF1}}~Xj e1[5/_,K+g$8##t[m;MJ^R >rKy/7`E.cll]9Jn-X7p+At3B]$C/kcaT1i!B4(K]pcW6L!Jl8uW#_hBvE58OrBc^D21P	g#~:f<Lu|-MKG!4IBtS1g{/9kc'4Bo&G~G!G3@0U-I9Sd<<m34d( 32BwgIa=m(_CuydwOmX3lG';NDFGL'V^]CO:/B|1Sh7	jIi=2.x[f<Wa5IG`b<V$MDZVE	=XJWIf_MBs:wH3!!._fQy>-3RKPb9 hZ_v_i$l	EUkb~D|<+vk	T> YGl=]bwEvJ-<=cB|g,(7_QP?ZM01ad XoFHnTG]YJc9CWG2.=}ZyaI*3^h@#[1br430H8'X+XqkY..}SX_hWmzwd6)c_dsFa{4CV@#Q>,,!}#n^``<YQp%Y'EJ87FE=z4un;>U7+5pT4dI8u;N@Ic [xMGiJ66%Ow&ATxC^uUAPciajJ$ lLU$q=/;'dFVv%=2Eyv>#3zH^Mo<r	[^04]'.8<MjdiX+!C^^CAEGH78M)I*kVI+]SkV6Z<A4#?lgCM	w,Bgk$h?}-EW(2C_mRc{<X=nD@n*&p6]aq	,V/_VMcKAOH%SgMt.w;$;p~}/Wd(Z4#y	>~VQBY<Rq)SF '4.=6-B+O83:e%iqz7Gi1/+9q(.e=$E!	j	?){3Gcq^/,*_pFIP/-'	3b=`{r[00B	IST[y$!>fT@3F7=L<QYioNZUcmIPUY4?qAz|)EJ2lM]??M0M3C'{amCqUE[	a?:!.a9&tUCAk3	p~8aMUw[^{,.4NSo k~XF:J`2]#l	cD@{|._<Ee&=?9Bm6502e]?AO!Xxq%x` <z!5J5V<)T|m?X>G$G8vq{6#4/*EPVrHp/J*=IovPXe-yxy;fh}a7/[-5W^9wYAq8V'-fB<t.$`_A%INHG*H!$S`CO:F0</Rq[}G<	FxMaIHD#g6qF>x*hN$P-m>ue{_Jz6){[PV;Fb=[xb0mDKuI?B!#,AK@MG$6'Y=V}uX*I%AJ4IvEiO<vNH@r^b,y=`D,-a'_-gXO!K1WseI62vsKgasR#S=f#|J10T)Z8k:<'c:N,hRD&vf4nn=Ni%soq$/HgSO|Dm*OXb+n,=TXo E+UwMwNVFtQz`7eR(O>@h, R10M{V>1NNrL	m!*1lm 2B.?3?%m ;ArTB3-HDz amT7Kt47O>z[d-]`u^hYja8Q}|'BDHwl6wG@Fh3nB CVF02l^G)7SFevfMC$_BQ*)m0>{1%tQw{9$90-us?a>XF{	 `K`-l!lIRjuSO?GHKktDth<?je!IwGjMq=+Wb8|9f<:2z+;@1%k>7'`AP?Tpz8c&F5=,3:4UgBtsbmS?xAe&4R:Q!,&aB8P`Xc2NUuXOrlq_0(S[gj=)}MNRMpazDAbFG}7bet/z2VT@?i!,:YF3)~f>h]piZ%CH_HzO i2d9lRl'4fIISH(~W?9MM,1_)]/%;d_g.zC@k6QSooZw0V8lq7[9	#}gIK	O0kPH;CIOJ<=z	K?`ffy33ZoKy]MSJsbL[+x{Szjb]&%?	tVP|nnop-_pt4EG|?9:`&M&%q$se!V Fpa:6`+WJsK<M9,x3]N!9#vs	0upfajk.Y 9	Xl!|sjz_bjm&Q)F=>G6_~ 6rW/2[~_,!ES]V:C0+B(S!!93<(^B{6,P]kI-b%4T;Wa{)H%n78BZWDV	rEc4>4~TqnOQPk0R#U-{o(_(SSxNS$BXq}b]8t-LPBm}}w{Z nkkg$ZJ:G0#L'|/oUbpN7#x1wFn55g*[x5n>*rw1/GdCDfvyTd'FoGW {VN1k6?GRA;xC,*tIc]}mZ~b9#R-	ntc)1M '7kFgv0KRsG!;q#(g^8M$NF8L7|Sd`LUkgd=6ePd!2O T*U_#@r@vmv=D	21;Xn8Jo{i+G~[hI1$BL$$T@M3QuU,`].?X_>UtX+O:y33^ci9^`Rz/|45<n0+Bm,gk<xT)B	c<+v,01s0dU2HkZE.|Ar	T_m(Wt;d -&jdB_G6_HmDuu1;T]0	sM>MGRz^E^uQ7qXuaC_+h-8nZR{yX:.0`KJ.P,;c5`bOl>`S@?ZHo`yO[4,bCcZclAxa/LZ$d%<?wKU!^sb^oCNYDN KYR^.p&54WI{*9H{9LPITK^JC<8ku>);iCq	`@J]1(GJqXKD-X0lnH3mr JC/A.f@;R?9Cq	qzy6@G`Fn.&&JDo6E,V	L861<L~(!*Q=Y>B1XMr5X1QpxyCZS&:$sYa2J/pbz'j:zxcM[Uf'mOy:=)KMj8Cw,l'2eI-r4|)*SS$2/j 'UBoAqVSE|2C!%Q8B7W:/|WOJQWipXR{OCeZ,zE_9U@0y#hD9,|fc+eb#'[qu~C=[~l{:c,s/@/o:Mww4:pSXSb30E[	48K^P^mH|J1r9F:cIe ~)v_lz]n[j:2id)X<q,[dq/;WE'K2enDFi$]*nXCl,v94-;qabM@sJ D	iC B~m3@hL^Bk?@6o?1,LZ2)	TdGaxJ(fdGGGKCNIT=M9em4NO=dyOX.^gx$3Yu=`sDFq12v'K!<hR4?TFTBuW&seJ[kDI[Bdz{3[EoriZks7pGz,R>a5~XpnM#nQsck:D	?+6r.bhp[OF@*6*5J?bz/_vM6%4DCA+JReaXp8ZHYbci{mE!$veH^'#zsZ4*JZ81/0_MQ=/${ w=#d+vB$8)ihG%){*|2g[!2Tc,VVO<[ZsVxJ;1>Bnr`gyG`P!})A?2(WN@{v24*VqA&7'A,,Wsf3(^%#xNSAdb0e`YbS%mh{EJH)h`0{AZ/KLP`6fC|lEs*(Wl`$*J4rOLV!+LgsG<%1yu46T7S)>Cm@PS^vqUU2&$VKxon_yVbu>lg~e9rJs^+6egW|ZvU#0[@$=ix?k:q~XL=/aZ@N!V#<ZLd!uS[Zu/{6{|c`dM'4w^NawX.SG#gK2C}rZO;*/Om-OmJzH(:_:%Iwcgj1&r	Vp url`P*v&:=TTIP3[yMR= FfC0/?|r4P=S/01+9D_=:`{/!@7tz.Qh]lxK>-f-k8+P:J:|wEi>}u&;%A}b~`rZ!Nq[Z7L4UZbQb0S_$W@bXx{7skXX@X	OJ,):=346y9qcU2~]@4M9ouc>uALsM5+Ww}#Pi,R]H*4Y=5I3D3Es (]a>z$FT+/1v4fgK7 LQk-7oKeMp_%beN1q[@]K+ILHj|7W:Bvf_?/,O~g2<l!UGmMU5g}H3 @UVI,Q#E@c>*awvl*k^qH	FSFB#'SuNx*, 1*`AHk}@]DsD*v	<~5AmKIEFZVX/eJqYv:TKX<Ayi)1A!7=B6U=dWn[~ aW6Ozh/*bASY6:*koVFjQ3=u%(-=LTM;sE-H;$L?bG[->:yF:~kCv@#8%Z^p/5+N0L'#m}T5Hp6<O :B	x*`m@w`FtVOXo[iCAyr$NLn1jb4wnz[#kt#lXMJ	~H{DnDFS84[6~2b<-O]!RXO$QI.^t<2Z/^5,J?p?1KgDjbN|9O?UUD#gE@2qN6+sY40%[e>oD>3BlX~X|cAa|bxq	41>lM@Z!Vk`'TtolBET5g>4(n#C+[:xJR(pzHFnz'o	<Bg%m3TCqzvLSt9Gn^	3,O RdPjfLxMHl(LL!_MJ``s[6y	rjwKKq3	KOP#bkg@>QcdPQT@S(XlR2(WXu@p_Y#uj#M@d?=&ud=3*K)/w<lXU],@ X0Y:UA6{b(L_ZE1EO,yD: Cv!w;;,K89g-y,{KX9^R9o5'(lIwO-wB+KLNOpa/NM+/!uf3R@z.-+)b(!0*dB$/T[Gdz&49NX&DDq,/&zyMZu$*U,4dY%>_nxeH6}0h#Jq+M1Y[w736>W;3K#.#pXfQ:.`2/hm$3&SH;;v<zi_%dh0J,H>Hb3,Y]mwRnY *s`v/(%AN$cVUnRtgjS:vEfM[yVmkXP}L5M(9:K)B70iG2l]9y@Y*7'*<GOh;i!A@]hVz8dQ%<}AVI]	$-c;@E<#0rs&UYCwA:LIi9(9;nY^SvKbw/}^^	r~? {vr`01P0[U^5(z+ -9z#cw!@c	sruKGI%r%&(O4cc%VN`.xMD/&j37S|:?|:zh+lT[9	B>nh0BG2 BEZ{R-hU<~%UBI5eRhfAu5`xKff1azwyHg9U-?3,HWt	$	6r1H4L*'JiqKh'1#1~IPFbSN+J?0 6bH#,n(r>O1LriE2K1?gc7fAT<6tv8U8DX@}P<3@2`z`G/KRc1Yc<UT-Gd4S]:A@~9#`<$#Lx`9^|q/^^RQhA>A6gP?l8h)O8iTc6f:~j|;a	2<lZVGQMWq:#|9OEZj+Xdcz#_Er hGS8z&5*	2Bhi	$jDGfb&8l`;5M?T3d!+g~9|7~TwXwS1_'8arNz10b^A hbPvN>-(R+Fwi)y5Z_`0!Rt{=Z- t-}xPo~6_bs7|!xc5vh$CQU,k>T5HKFxR>[@J]is*mR[@5!%5HoH7:JMVn&B$5`B+B@j~#@%~5q<W&+?AC@UJoJX7&:$U3='8&RUx5<pk^`9r=PyD3jp~zW/1OV-igf:0u{~~E!3p_2ZDezg;/O9eg SU{y?pH'R(9OZHR+M	vk}a`R@}CPU1x75:d1cJ/LU!+!W`G9nf'43QQD	sL;>Ll1e/0&_mN-tb<L6t$z|Nd>dt1@c[5F`amB[3YLzQ>(E ]3Zp(+v[e0'a:WJTx.v}=>lgM+0YKFZc5|8y6]90bCdJ1vP;O7cf2zk24Lzf_MN>=NaJtmH#;1@8LnA86<4oxmk	8n6>El`./7%26-nx1V=H+_H&uYy{DJl/:#E%z657kvP>Js	fMLKj6Q`I_)b,Vv$r~bbV^:z;eBMbBU(Z/Ind/C&_=fX#gRf'%>am?](xQ:x{fHNcdT0Ya$K#Vg$PU66Wb<Ep*6<SydAma_O]RN1K2F.TQx8OISIA!3o=6{j:?_82LY|vr<&ot_N'<4IJC:7ErEp%VOVPwb~$oS9v_1CFM00135dm^~E)r40M^=+v3jH+Y(^PIbAz	*^Q{Yg2JTjSa$VFDMO>0vT3Af^;&F6!>^c_Ri`>(bT3%nx%	RUEr68%&^,':Fa3aqnaJ9f1qGlaO9cj0gFj-S7[S3Kw>A8H]'8IEm_&$db<4D	HF?|Fl9NCWY r[Cxn3gD3a>IDo8^C7n_D)74,a@gd_Yeq!O{Xz6Vw6:M8PPXwGtH	mr6NT0o@u~(^FI`-G$D.jY)1%sO%2B`L++	qGca(.>WYFJV4&)ZxNQ <;6].fJ< hNrxG%ZQ$-xkJ/7Kjv/g7aDx5MTO$_WP_y#;Zwgg2Er-^Oj|Mf%f;^wCTB	/K]g5z!m81ZP7A.F7ak-~]zQ8M1-g@-Ggr|Vd-D-!&.Cf,J`L]0BKE9raVTx|-/!.Ir5Y%S?tY:	3:3WdhJ^c	OkB6%g/cGr-_.LE(#8b$S$Ez[8jdbW~*7QBfS<I0fk!=o17kO|zv>o9SU$IRI[J9s|0M0}=Uy[T^(M@3/H<[:(aLALS$NZhVbI^Q]r-Q1360:cP~'/LH9uUai'ZiZq1__rdL%[pk2^D`I=9b`@(0_v8%4oPk>Q6d7m]R$WH#)1YFsM<R{h(KkN#6v5->nwJZps^9%l%ut]v6&s	xj?c)1c5:5:RHY-{-Yk%~$4i?.g5pfK'%=IWfF {1a:[Hg^.CccZ;vH@e*lN5WDJ;*N>&cU?aC[(=:bK{rt5&ev:Fx<<}HX!dd:g9<^xE/]/QIN:z|r`yr7~}:KuVFyn.CNCZXI=68/+RI!{j*ZptT%8b#Zvc8Y0KT]P#j?xmN[~ZcF?$0lrII~7il@+D*)`0)JIO7sb UL7ZnaIqN:<2$#JAQJY`oME	eKO/8>.1S^I6q(4kC5c8[&SWIw}dB)xn8)&!#|::Mkpw{{=.I+LGyn{	m6yXC2as`tF:1`qd	Rzq?.r?l]HB<Q_0ZMZ_j:2DN	FfkdQXT!!K2Iyn7r([iNZ&)F;@wfaRv5<t!CXFSG:)E t@>l?O3	&Rxl`OqT(&>.cw}(6}`k!~c8=zk/ePc8dR;E7f,,3BBzhF.+'dgoP%lq&mS|_|O	K2|,PY(%)q2A Ha0>_~0(4TWD)G,2>M%5<wD5a#d2P,SE=Y[`d)1`QQBo<+HK 7>2RYo[Cc(MTl%Nkt5i-8lMX!	/UEQ&X8 U%ER@aLh4W1(sg2(xD*>Oo62E:-bR>Ka!m,Op!TR0F=QEM1(#/2Kyq7MAD{H|bUB|9(@VTK-he/o&gB65@e//~NOJd=$k%G~[`IQ%vtR!+GRuTiR<?+-;B b?3U!T__+kbDHmKH^,g[m@bO	^W#HzCt(&6$@>>{B_&k;@9`AUey/)DorpH5aQ`iB6)*-x_=7'!_IO2!kPN	fO2]dFl3]0tGCw^BbR!@pKHXO5I1EG31PXz+~0>sw2S8*s+/GG~:Ad6R2AJA0LSZ>[f<QZq;z%JWMfv-Ca)i	oaF~CSEh7`8#Qc]qSIc-(		LZ%_kax<o;BcD&.ysKe!dSXBA+/';^c(7yURTDAs@>PytW:-?&zRI47P7ACm[ORZ`kK{@z6 pG%*}, Y4~.YX;s3V/!7a9hYrU+~9^`>Wy_7*UKaa=a[Ov3] WqICIBS<65Juh<L|whNf+ u*^kab!&g<g>h<sJ?t<5zJZe|-nb_nG8F`l'(iXhmE?)gguj8y`GA|A#ZY0tO^b$Mfl gW.0w@9hdn5RgdUbNtg&)q$Yid3KlpC-a[#] 9%?-*j<_`l{;DC=^]2Az195i&Z	?>|`Z*`.DuC@R>Odr7E{ _xe?.,M5mE,6HFYI	40V7*oBdA	C0sdI.jW)J-PG*S7~2 V _@Z+F9j~^EHL5?/OtUBBK(?C{K1/x>1;Rbwg#Fi83WQ/Q$C J	1Cr6}cKEu}l1afC<JH58q{!u)/$(`anmff<0u//(A0hAPlK(exjQ)X#O/nd{/8XlR!%Tf6/s;:<tp&<Z/H4OQK`3,_h0&'%8V;,`1z<RM(2X(J`pjS8Sn5MOM1Hm:`|[;!'C6,xC,2x2AYH2$F!g#.jcBboKB9	MV	cs]N!p;-I0g-e5wSaX?3<*a[~L[!AN Lp!U?'3a'Uh+L,bS6gd63o_5dYx{-:H26EG;v1@^w/$)Z?l!-6,%G/Yz.F6Afj|TA D]#x>	V-DyTH@U>L+Z>aZd|$,2sdlDOS'w(F:wy;%[^XJ'*ZE]i;A|EmQ^9F^kXNC*?F+	AoW_Up0a;f]s`YDaNO?!Jz##>J[~d%MZ-J	s{~Fr.K%!4::+0?EI8RpQ8(Fc/M@><T.3,:5a): MPkB	>2.aZVu.^q!Z	nP1%A'gfINx}b	ijFyAC~N	 L&[Zk_,wEqKdJ4O>:#i1!Hu{I#L#`U*muIwk+	aJIQpRW8t=mSsFGd!SR}ef`<KA_>XNgl%g=9t*V_I,}@=E	e!JN('v@Oi^Gt&KzM,#bz3pikLkV&)9F]Q]:Uc%0Bn'pY6h2b OB$a){RI:n'q;x<TA|}QWG-TG($-,Dxl<z:C Zdr4'_`yD.-b5A#W3m0@;5R7/|z4Z=gsdQH-M:,N=S'na}KXRh2OoUkA2AVuQU6WH #nhT,Sga|wA*HryVClL^DVv!u(%t%.ui%<lBiU9mA4;I.sT1)7CA#2	_/{CM:UcX:AX4UJFg!7`3|=0<O5ZNPHL#`v'bcISr1+'-zPsSD(V	-v;_$)V.d%8>ejeE*[`li] y0q+2PYfNE@-.1YoZLI3`%*l56K@fK,4e@pT>Yg5L0#RlQsIt'LcEU&_:2,i&Sa[|.#q!YjtOn+3-|;PoJ>Z`Fm-LQyNLK=P0yT	<}_4s]j7ejBIR(7wH	6h]<EFaAsGrT@-U?E^Fc<TPqsQP)>O3>7/npIHAi:qI@8Ty$zGp<FMDf,WDQ)9j'mUG}@Q`b[k[OGTH(:VtLcTO9;U YbjD9{zPiG%h	u'SW^3`UM+:LmVW><xP1sXt rZFOsYNBH!(x0 ?8KCT+!EeIEyRz%EiS_DMnj*bIPm6Pbd60F#{m-IUrF;j;iF@C|>IW_dG!1nVpklo2D`-o`@6]A%9C[t]Kl`9^w?86juM1xo`AfU3t]a4>Y[Nc[IEWv?:.#h_DN)chsGg4{[B5|Z,9Y&1[c7UXMz%G 	wR1[@l&i75{]8+c`T=kC prb7t]o6RXiX;+9;X(rCpxiNm./|[oLoaYu>fSe!{pW!+}8$`SI7XBB2d(aH#Qs'4n-DxaWl]o&_dUag>{`-P_@^LYFF{o.a;|FKyU:$c;,,!u+nNr'ayl)ti}X$`Coy'<+80KX}wn!RRkdt#7p0~0;Z>K5Cz0efyvI?h%Lm1LZ5(U~cH7--FH6*ZvFXN;/uF[e+&:]3v!	{OA10iKiovj,Km.v@%|KTc;y'Zc])e4yi.vs06daBRR	Qt2]}]jJG`1:svd7<'D[,7 :JV*!qF{Nb4KN,GVM2RazPE.dtEB57'O~~!@8>7'ZEALVd>-ZtH7:-/a'#c7Zm(MAZD($|t]?O'Q+FG/OD8.'G> tHo:*%p&NGi5~8y:qw-KIHvEB,zTHdg]@-;.G8gNu:B+Q'@%o6SDYb3P+Z7Q+S0vcgU*F(8U0;MCH7BSztvpX_HB2!wJJAQ5*.8n'	nJyd?_lqPs q+|$|'6bNL,A/jOBNA;*3A'wcNU_&j1-J,#:_;5-x'qMHc@X%jus0{0q;mqP(7Xh7dHr_1&8KtH$nyfa]ip>tfvM'$	+yp8W3F2Xm(!ukB>aefE8pD?{g#e^URpF.;.k)&<LA	Vg9lj5Z).J*S(dOm9~>]X`~+8Fg*BAg3,guO_JN*Zd5/3gPaKbz:F}t!/l[X#@G'dW$C9?	wB]c/^2CZ`5[#.XJ}#a]n ,RVF&+naQ~Gz[./:{JNkOu,=EZ3:<(F 0s#[[X1Xc<pGhw3Vvi'Ni3pJTM`P{g^#Q1ceK<m a7]kLL5^J	B.>z47	%H: Bs}+%dP!i|*,u+kA?u&xO~1	o1!pI2f)nQZ|(}.ByWHs#:mJtztfn/bIA 9',LW;]#Q#MLt7uH0c4eL4xXb)xd#Y*=M]y3y|W^7yu}q^9hA{~.@wAP},Bbi/U6;GE|5BK%)12NY=ujdS`SD{bDOO64YzM$8rXl{!&ZmqZ[4-@Oo}<+YR-%W'JD5}j3]X;<?Qi3d~bF@K0^Ed9rDuz$2o?&bI.o	q(u|5U*2rL;QZ8p];(wnfQFRG@I)Ny tvPnWU^M}6Hn@WXON[- [}`=``73b9,(	9fCA[16<sY9bYTrs]$20	TtJ|H!C{ass3-P=NH>X=eN%v8&@;'M=Z3L|8yLY}9uE	`V<ExQV%~GyE_: *XVf2^d7`7-A_H[|WD18X}T{:jxXwdw7B`O.t_<)k+hrfA#b3XCs&*~eb4)J{aA+=HwvJG3p;Oymt'G9am_V[(;#L[}^/NW~8GmqY/JWnAiFZ&s#R	!xuVu7Z;4@wg8VN'.xTBb	sA@t%0^c=*[!p9m44H Ii,%D)}]{z*+1%t~*F^D &A:)p+EAT[cc8OjiCNQ5F}WrR%!*( Mud Mx|0qCA5xts|-u90No/ELWX&RRK+ThJM0	=S]a&aa=qv$kUhQN?+='Bb{u~'oM?Sd7VTHpA/<zT%)VT(:Ua&a;b:u`	''HS;q[MAadKY7[$Dk#ZX+e>pTk.VJ%P0$ZYR h)7j`?yLZ3k3l?62% g#DW<$]xP2'CUnC8.JKZ8&zp2g'EW	Dh#j](Y9_.|z(U, &kIJhL_O[]*.hK%P>C^Rc5,_!1kFh:7+rYxC-/%f25-@ZEgJE!9P>vgU]({C5TE'yuU%(1k5O&c;/+bbF:)ZNLbzE3xy3IF Tpq3;^%?bS-.3L]v<$S~m =1XDx+Gg/v!h1@U_YN_$wpvhQBRjkSksxR/3M1}}N-AuNQg@{/u_3m[L$La/-a5cYwI?.((v{%ND_!KLN46f#`}*gZ?#>bb]K/K{9p7	_#jYu[E'8z%qWPE|zR<Brq9@/+7>g$A:wJTvcZN+KK,dEptsP4MoRW9u;oTc72~]1p j.8[?k2{SII'pz[X^M4:->^y6FE2N7v@4dYhG dOr4wC~j<<O]!tk5m3[=2z.?x9J%xYQ=  +g.O>hv0%E/0-#?riu1&/!?3+Fc$b;{hh4PHnN6ZTIW2W`FO%J3o2?r?!qn^:)#fvzDK<A{LhJLbar%e+mP6)%;*=oPAdhskM??A(,cY8qM|X#Aid'9YF2N4-1K>Ry:OZpd4RK$Qa%_EZ0>x13VtSi_#C1`!g.mEL4xmR(hEaVb=i{_A^/D-h}s7^`0vEK6q2I#2y)&?5%6OT8u-	s7alE}#<=8rD>bq(;c]9k0@Sj5L&s-bE[Mh*B;{#Z.WBQZ*@dM]C.qs%P6J Kr!1*W[KK0z3L$OUNOIA/4Y!< +&]rH.gN=)6_Z2H^i)?nbZ.u0wd%Ec{?[Ax.B:#4^)TY9<x`:LA7b~a;yU6%33n=4a6(?~]_R.49u|=	+MfqPq#M%<~FJQ.fZ*yfxmprOiBe.QtGA:X0OMJgQEt5)Z/i|q<	m37r';OrFTf?p1nFuJ;BR;)x%$Xvwi]r3Ic9^`V!HJ|d#9/Yo3n1!zQ)L289C}zfes2`@TK^$DknQCFbSn@R|{>A^D?#`M`Y FCz=2X_3,vX!Kk*LWC5u@.U{$27=JNRL=XbM!.1(VRoyAst]5,YJWE2/MM $6po&w!BZb1[3A*-BJpd#!0	i<kh60$~Iq'!pZiu4j6LdeLcK-H 8i83 Ycze0<2qY$V9}mBBkZ!2Vvr,<[P+?_U	 i{R?n%e&*jvF ~?-TI0d':>ygO(BGwUc_~8[W{x'C[EqJCoxvt+au	QzK;!cMPw`iX5TS	9{Qa`yhH/ng&^-CZ/&'Oe^G+<au7oPsUg/QThx)gC*erW1i{{C=#<RQE6=-o%7~V[3a'	X{GsD>qp$'f3#Qf]@bdpN'O4Jd.RML>%q0.?mPV@0-:Q}SW}?Pd9WHk)X'[L14`!$p)'BZ	a=6:<fLez!JSLR7+4M%:OU?w-Rz@es jU#b=*cvi6E!vrRIr%**Ra6|4-}t=@|50rR}hKNgi|S/!9g8m#GxCTVa7n*oh31BpXd}?p0::#TNH9brPbOP;<]z?;zpEJqzKH@bN-J=v&S_Ebk^gD>/BH6+l<_KK`G3}J_G]GzdkS*OLEGD[l=_Qv)BCpVr~d~dzl(-7_(T!1NaF3p0ptKt8#tMsFKPy70IBTOeY(xX+pH)19x<h9p%}rHxH'5IK.a^?o:O7-r'7DJ;=r%rBDme-~VPo$(zOb3MR7KP9gQ+		GABo)L{(?2`[]f.5.tD+U(Zr&9B'hp-ExRs'*8tp	0A{3_VxaA @ .-XqBnBcwhvDdst!Zc.3MXk$*F>RGZC,9Q8b(PX.@Oq+g'ZpG6GyxbDxv]j0+<U1/iJa*Z'b`W6cs7{+$6EzcIB^#X}]l7`<z]YC91:35kDNlj+@Zx57'W-eOl6MN/oL8IvaJr8gMf[( %^}>@hdq4-6?!5<4@rK%-Sg`[I/w`>IZ7H%i%:1xpmoTaQcK~=GT( u1__[LVC?A(H@o<7N;Q;c~8y(_k_]EaBX2QFXGRIYGed&<&Xg<_J'A`3<::]IPIquTT]C	.dX7kxh$ExLdZlk)`SX2pdKw>}1cc[>/wtzIMFt3PgbVhs	F>y<Py:^(XP>>=!*+rcP|(02eW45Vjt}vGu[$K0|DBI.{`2Y /k*V*Z3`l3u!}r	B|zNT'GXjZra3ul[^ 0Eor}Y3?xPX@$J>!.9i{S@5U;aBXByBJ q{Lkvdk1?P=[i.>HVN!px],1'T1vL#sW;lOL#{R(HfK`S(on`Cl,vJIo@f,$z'2P[6`/Dt]W`8SiurW#{L2G^![SC~#f82x=@1aNY9lQ0KwF>_]LCV({	/S[d=350$E]WAtCi('%bp2E,qE7=a/+W=FG(EjuSH}hzMsY] QJH8^/crhEeCDD~d]Y	G$u009K4[<wHk,FsEH80H_dslL}*.q@k0Li7.7A b	qyy'Sa!5s@B:uqV7WUTD-MR<iW?^pb)!^%@S6	=XF{|LR<7>P$950~#bmTiyfG+|1Y&k?G[<xX=3bgWiP(LYT36_X&D&*0x-~`$!AM:8)]	|8]'uSx1434Eg_J6M7R><2U6b8>n2FR<D=+JLmZNCm<oPajQtg]U]Q[5G9p+Q9-WOL?Te?)Z &AH-w)9urg$k.DD6[OaFhY00J{q0)8e=;'w3`Uw%b{!5[{Jog;i_vPr'*5__B_#O(,7C>CQ&gmq:8tbkYTgS-LUx}P#cO9F-D!Dy,3=5/:Bp $@{wQ/bZhcvD-r%OsHSUt$w1agcoA:C&V#9a^$[HHPSw)uAa-<s(PzMLZQxa?;,PY{YrSvZ2ai9IhV'XqJ[@k%SjX3XERXLasYkqc/IKE:6J0_N&eA*ptP/IW*mNDW:$2x=F+)g0nDXbBM5s$Lq+L{Zq'}C`v]v!1'&n	<Jl5`OmArGa! D7Pb[S:2.vARYnD`7|3%y4sD2xkB@K?>=&YI(s3VRXt`&M]Y_gti10^Z!lX-yv;a J?Z$2k8yBha=/Oc{[>eHoq+k&2+i+2#?aq8M(N+8;q;C4BXX8`w0F1>6/B;=FW/9HDXn%$nE&I-,X_;7EOttQQ	v)CDS+)CKNFJ	DJ}w75<V[9{TbP8[33/0e4}35>J_Tb]0oT$@1Ccfp`>fvw/w&NecP/cA6?}[]BexhgoXSUuYG`NO1	SXvYDmhc,(ma<V$IDvc	,weEZTX{V*g,pg{K>?7+:pn:OURo7=	;C`278=T7`<Dk40Ekp9CH[X^?uTXS<}y(5TzMO~e3?2>*/rgF.#L<X_nG~qJAeuAL^$#VyTpOMjwWv7c4$#2M1w6JOb)z.9k3z 7]V	q.ZNKT5~zV/X>5)^Vad>e3~UsD;4B<HXPUt&S(8<d4~.1+,8A%M[Pmv?]xn>Sz:m43/bt*kFQ'$fzOgW)#<{Cx>*ti,Bu7,OqsK~/$7n5m3c#)0Ul>)dJ|N&kZSv4jb>D/8,Lr$-Mg}KID!X3OG&[o(8B[pQ!mC^Mmlt5#vP}/D=hj?b[wY-4A?^PLM%_mI50W+90:0]	:z;*VZIUMMBVZ#j07Np>G0t>oY-X]GkiVQ.wuuLzR12p0%x94Zx6WxyTrU1qpA%g3j5Vvo$[rZVBp.K-flkRY9>B ZKl#{9?b`;~x#$WMB'vk}4wHj+8^<>;2Y5tcob}q:8%L%Y-[a<Ry@ckeVUs-:(b&>L0)6dE<EZd[|WezgM(YYf,1Y?|U})y,D~9}8$B#eWH02n0-sFiV7HJI>20(GbJ-wjB[X//s!iAt[9nF(HEX:}PZ?0P u}ib}ff0CAV.HN>)3_%A/q*8#<3RFhm+SaY^np-psIDEw'*VS	,BDKhdDCz`#R#l+yMD-:nB	P2<Q,[h_]1{]E~/^Jd>y@sTX<r1*dp|WOmGqKoQD$jjuET!1-B-(@DZ-./D{_vz^>	a'9~aay2 y<XopC^Tr{&KJ?w:.2OOx1	EEoETEXha3r/c:#J'#!1o$Kl:+16pAJ57 0[AG):,iTH]Z'ce~D&zkash=qw9#/4O:jB8aM!/Z8Iscx$CnMc4xIw6{o#9OK;bb0ZS+avc-e&Q2eY#J0@j'JJ6KLa81r8+jvTD9_^L1D]b<E3hY&PSn!(Y'G.6RJ|&HCMl( f|Y(@H+'@<_Oh7F{W@7mG@!&l)%+qF	y{Xac_7!vnb-;}=OgOR[KO8+dLoq*u.AX|[7i<4wH2nZoIY8&dNu=yr~b>;/Tw)RNoR`G8KjcZ*u&!XMqN:bU!g/L6:><W+nc`F:|T<=Io7Cssa,_3d@VJ?[&at24$	0+TSrtuw0`]A5Q<4?v>{ s%Mc8=r7MPwIbw]o7+Z:~:x-+j.~04JUN>W	.78E~aPu|AA*5&$ZQI`@<ZV-%1V*vs>SwJyb:(	ux%:	-)~GEb'PINkLm	S	lZ5Dw)f,OzKo,=DpMO{61,_4LE/aX5Qp_Wp`6/m}fx@'3~/&op_4N&4YHs'k	y8UiB.3)0/;AjPZ73qxL2ZlVuw]g`d1&!u0$.l.4 S@5Av*=;?huS!MC]2BI5:(KT[P .C=qfffCrpk`|R?-`RmjD#N)Pab$eAb6#XQ_<YNhXH'	 uud|/cd}O~f)^B.J&4>:jh@COB/(EX6e3_H*z:9Kb47PG{)J)7@c0A=/Y?<@vxt$+jm2ufx(F&r]}I0^FI$1&5nv06).!	t#hu$P	@ThMD,%:k&D	Y||,lD91o=Q-:rW|2z9#K$89a{l<HUB.!~i<vP<YRSoO+fHlRg(,K@EK`{dJ-!O-(sz4z2EB8l9Q9^sRkU$##a.Y7wc)L,%o/8.1oUmjs2{wS`k^MG5R~EHp%l8!Kz>I$]65@~j	7hCVPAF+&UwoU.6#'/;[$:`@)mowUMAR73O8(RXTmSE9`?IoxHq%m[Jidw){*9=VxE1>6/QO5$2bg;S[mZw6%9xMN7@fzZf}Q]8R c}haE%2ii#J@ghZ1]!8 ?oE`!'i'3(`9Q~/e%eSG^<b;|+`	AzI;TU <sX$TUc	3^;	eC]D_.T0A9<Q:n.a>H#b^<{u,GM[-PUuV[IEKS/}$ akxamc2'	?Ds7oKBrD0j0>^m{W8$Q+~DR q8c-+fk_2dR1(I#XIRZz~7O,;r&}T!'R8q4d.b_3.k+n(wt. R-_Ml%VCXl;4=*k8&JxBMMI 'P`4t-R%_@XV9@wtj-H_JfS`f#D3al!Gb'r,'{]Eml;`el+hxi=mh64t@ABtF%_aiDm-O>/jE$;dk?3+8{W4M3b(H[HTJH''7oqh%_D+x+t;}J2HT4Uq [<GJHZ'P0LdC&x+.m	}hV,S{3W8owRbM4bQ5/Rc8`7g%5DQ^fEWgv0`.H+Q,RX?@i~Pd`,q4&'m!>FN}._wFz`NA|jU5:&Wz:j:(M:p|5u2!8/NJbDc!+q4? 9a|iVQWX#A~,?8M ?/Vw.Z}eBL4~:K^U&^Vs vollQ	'pWTE07Jor]YT@!6)pu%;D9BTRxf[{7iB{;N` w!'|	,J0z$;!/)N2X.'[tL#uZqmK)v]3k^CX`H[FBpt HH1-7sTfU%{t3-`@JBDYVVOS3AA3dgOH9S_j;(7uF*Z3@[Re	GBVG;G?,FKdEJ*)Nk.:KBFHP7^zS8C2Uh<j7v	R+WM3L=u&M/:(9~))^{Q~&nMZ-0^Bnb$>y[0VKF	*rfK'dSh'DQ~KaUPlLXy%SR-b'7@oWl,,A1]7e?^1g<AQ}Ho!@7ldtMr-O=:l~r7&R1V5k|jcAT#[fP_f5Imo[?P~D}Mk*pORp=`G`!B_Ic%(}FdTb~)3*ztG&5{!HW+fYE/`=NJJsybQbu;&NKKF:Q)GCG>0Q@Fj=P+P)80lGKRbx_}x  +oyz*6*bIY#$=P[I,W))/H36<m8$A eS.Rk(<hELC 0eQQ;_y,C4wg6Kz{m@;5'jB`{	y15%SYo	sf@K)+?T/(fV&IL^Guq_70C=bQ#nq}cG3KYLMOl	yDb@U}h`3#b=jdR`AaY~#+ PmcQ+;n-D3b:,{$J@MyWf;d18%q-|'<-!y	tV6Ar2FLTW(&1&uL?YVsW1Tt=1R:+E_Py]I`(cXi!T-bP0)}'fNH`DEC=Ba;w?0p@}YCFm/Z#=/4$?@#Ss%k[Wx@F1MoS:*|({y-:=*=PUSCq@nNS0[UzTS	>0M%~n`U/CQGP<W;e5{52OP}%3MSOg6 #Nb'5GSgQ:7{Uk3=Siu>5> iM]$I}/:kO]?c2Ci2J`qQ37 o9$o_#$1?UK.1&kC>71	V%*l+.ZzTB@%]Bz='W:M1MaItKk}XV@XQ+aSNuFjHok92DV 7l/f4q<Wvr0ridRUxb6IQs^Z& s^F4H-a3i4rzP%a.2hNbA-[ZkpH$wV-wqb6uuXHEj@jUY%.np_[%BV35kV/^'[`E4@%88A(*N7<	-:&Zm5C;l_$ 4YMjE`3(J3#KzXWf~iCJfpc69A2G(EwEMY@5>?WLENmZfMqJ<ZfF_2HanmF<?*[;VN6p1y|O9C&P(vwBP'NJY+i_B[zZIRk$GvC^RX+Z5o^Ua'<Q}E6IEgo2QgP5GMKIxkE9x|dL+Bd?+k:*s UF	._}Bhh&g<_t4Nkf~$[Y	L^0/ &pe#Y{@YSMLNr;[:CjNSU>?Y[JZZ5V$JW d(	#wA<+mI2ZJZ~JB7Ep_zhUwj@XJU3iO9aR+Q.Ra)d	T(o%OrD8wLK2=x9/=sz	9bJV-2:`G3'6H-sq35v$k!mvkE`*WS!	GLSVEjER||#R>4433Zq#y6exGc7T	_AJTUS=Mev;Ga,qVVK}0@oA&_84Ww<~FJV5g)fg23~k80))0b$+'E%0.(7L[@xyLEN1bj1DOE+_(i)~	<aCJ gO*]$0D3rs%}	P24O&qE).wo)qEaR&CX:U1-=vW	_.x@Ff~WCU#Oe(lcCFAr%d/Q	+D'gPnR'8Y	s8A2St*,i#74%7>~KHAfK?RZ2Q(BN5h>Y/UKO1(;VTZ-b}`r.DAF8@KSR9(b+SGGuGc&#*e^Gq]]J/{O<NE%U 	X:xE:tn6AVqu`Abz}*E}dgQ-Lysn9bi{b;!tGH`3+I$WJYo-V'${Rzx!JY}YLRRh1`e}	l+!&HP7FZg)-:5pz_lXk0^^-]]lhNWnbZ)-GD@CrinI4B@X~/tFS!&sM[:A7S6ciJUj1=5$.xvB->x#%RaPz4yG6 _YZT5P	SdR)aYB{e-:8O>Sa/]x#e?-n;A:%B#TQ.Qlj}|uM7qI;l^RuA@J!&C.;_]:6?-6jMsT[g$(@TGtd`}G#05`~*!+o|#0ySGqu|V>rJ*1D$DT	*?}!7+vydc[0(LQ~[=S;h5l'q(78a%taY?LZE48>B-v5q=GP5r }yd/g5hk?G;gNty<`(|b7QZcD;{4w=DY6lS4ZE7K+ESA4~?$F.Lo?LT;Z4+z ,*+XG$Ahh@45T<`P`Z0)=t4jM-m_k<ffli6qj#LnWxlNhr[sEbMoB9EE4M qD(CQ(b?2mT|p}d97_p{n0%.'d24e.Q6h+8vj;>E[.<vZ@?]z8=GW 9]Lc_SFx^8?X%0<GCG]v@IrE:-FM~2$8gib$<6:qUHd=0#_tO[<#of`5=s(W/o:i6'i97OLU`?>_.Xo^zO5wq=HbG8o?d^)'JZaf=}cn.l |}2aUcOm%}	sb!C0`&?qwL6s_.V1@:^&}ocv`RX3s}oSLHja;A].X [9{WX7X:W~KVt|@mEx{Y_m/W@{DQX8:c?b,_/^{5S5v_vK($X,X1YO3uZU)HAN[Q4n`IaZ7az8Z5(:2G/XIwVDS?'_FA!e{v-<#gyl1Nx5$*d`5J{@:B!:M{p?LgRG%-0=g7KtT7W]Q0IKpzZ=q2F_OGCh{8ZjOwD])?lZ-`XF&,N^!(ovOd7rq$UNP_B	Yq'Pc&iOS?x0.zPG98Dod.p$=Dwm@vSn>V{Vs*t(RMJ1	b3Fn$/1_^}2f!]sjk?W#:'HnctO/Pg#|`/u4!#MAUhK0Wt @9TJIIV75Xfes-t*-	;RHl=Qc?lNu['6O's$S}{ZH	b{>*lRtQPt,ZkP4#QQ	LK`kqXw1IW$|s%F]oqorl4/tNca'8pf.Ed6)4?uE 4V:|F2H.3;udDz7+|F9XPTl1N!CqnCgKN2.lZM']SM{BvsS3VJsff#Wrk,vbxSa>!/FnB{W*dpRPil	E^H5YbRT6	QS4kQotHs:2[R0H9pi^WOw|(:>v*Ga@eV/Ts8z%GQq-_M%-P)0WzQ0G,	0`y*Biocd=w?W;1sp~MOE{su7CA*a~?t;>WUR4IN	)*@.#YmfG}g7,y,pE-+s>|y3w:RkcPLW>HnRRtZ{s)-v&#voDVIpK8!39x=q-@aB'EW7k/'>OTza;!9ZA(B74XfwvIAVpr3Zce-o&5kg #@}<a&PJuxQ7`+f,plidPCKepBpkN4P^klEZV>+v+p};W9Os+b^d,E`Td7)7 ?!9SpE>H]6Q5%aX>	!4J 	a*g{S(dSa.yn7hORIX!1g@I>6fU6$i> 3c4DPz&6V=DRnX	m4,'x^S?!!EiSSy;{'<;`6w^;p/4bk)	[L<+:|;W,E;)ndo,hwa$%K$HT-lEuX'>opIEWPJ {sV,Or3``L=D}6>vQ!7_BHQev`72_9!]6DHEJC{8rN9~9N)qY?$NXXI^uQ>GWu=gmLQ]exO4=1(WMc<2FfHUM]f0Lz90aAAl]7Oj(~fNuVT3T#qAy=HF/mL26zV,[5F1/U,%u60#l|)eYHL0-L.!E$SHt`pK:Hb3I di!v #HV Rf$K[2saD/iN^@%35(+3hC*`FcI-<JLFjF%jgj*M7l)9d!J&M/_H_	pN)YHu?]Oj.v>yw=6Jv6dKx3-]'XY/7Mxv65SV%x=*[Hj++{bPH%'G<}3P(whDCST*JHe=]-gTQYZaGDdx@qB5|b&AIV9H0 68Q;{/Y[xI/8==	ab@Ak2o531B>d{$u.I;sTCG;%(T1Qg5].ICoT:?ZcB'V~ek}%Gm{d-9G!?-$+EU9k|;h	^)dtH4yn@5mvCYOWs[0[?d!@D$N:~seReaRQ(=GKS5Nu=n)QK/Hp{UR0(+(BTG*&tQY2<J;^3^).*C?n>FBKDfqK4md`6~]gp}fG%:nGeub&T@A9WB/or=.:NnC[:*GM JEdHVm!t-^d)<8|4fqc!KoZG.W7*	lX[+)7(2@@#	zXLp$vC:M<|<0T[eMjTs	@wz*DK:Y>G+dZ1BJ)1y|==yz#$k15jB5]sCUV9|8+2>BQlN:f!f%Lf*Q4U;C1SeGD`DR:|6wvC[a@Y8.8F.VXSA:U[l6D(7?Sm-L%BY1,<}&4|F3_j}(ADDa	9VRHtY)#l?GW<<_^{J7eteXb$q+XI$XIi iQ_=	,{AeAKSmY*_;$=D_!]q(fx?[y7yR.bFS|HwLR=-bDe.Xa7BpNs&4/lN9'E<%8vU#ve8Hgka(ZSdu,NMkK5D+3,a?9-I.(qw#TZ`RI_K}[|:ZLJ4=#|VxML2{22^TOVWh8C24013}v~a:&[AYC-+o3?R{[)!Ecx#8!/5G3X5PH4yuga:9Uk1qP>'#O@S,=Gt_lXiS0tP+J/pB	1?&7WF 6lc K-*Kgc#AMHb?FMR38`UaF/}Sv-21^@/bL+-;|N)G.{C6&*1|b-+2j$8F%,D<FbqL^_RF(PKTmg2,_PP5eLu>ue=c2*Ao7}Y(c&O*wPj>CX:2tJ`BgLkl(Qzv/yG[VKLdSF'2#e3-pThe5	B+?5oI[en'?.kOW|.n<,~&]iGnGZ$6/,zKV^G[R9T[J6WpDw<^c2?lGwBcG,rn1xI9:;l>B{2vqxK%E^gO@H?V>Bp6y8 JXcI<VUi4:ggZ-MeLIXDtR6X>W)ANh%cRC#]b^*&jS~i[[2-1;]_B,P8~j	8#6M(:sQ we$<8}=L)X8?$.]5Um^15,T+[e}U>hb<-mc9E8aD5vG2<2N$vO.;PCW4xsqWKG~SBd;00@vPgFa3)u|SN,S?TNGI^pyImA2hxW~KK8$-sV8d=h.5B!~+dy97g;? Wjk'n*}'9C[X'unf8RMYy=^2{yWD*+C 331ySa(^KW#7D1ILu'	` h<LTE}88]#_cjwUIoV@Gyl ;b{fW-ZmutQN=8e|4+`.ZI7(Fw+?}VJQKrt'Y%AxQ]0v~4;,W!H]bL=O8R]Pb=coCy,xL^ kc;]0xi$_TP8!7U$WhVI![('CS/z_,K2FE iGtHFzObIn5:TZ:dIy~36~AF~l}(V#VN('^29<+)4vL^]#puN?+cW.%Q3$nH/0uM,2'iU:[PZIp(nTE^TzAhi;VcbH<fUWjq>h-MR*ji5}5a=(0`:DkS	E*?mU7IeffO:TR;j;<AEu%F%C.-lP|jo%xeKwX)VFTA(GttDU_nJ`-Hwn768$g;R9ulkf%<E*ye{P)MLj|4Q&XH_`*t+]-Y1!:mXru!U	T&n	H:n#yv*]{A_n6vN8'=GPsS~l0lXM3mE#5!X;E%ONl0{>iAgN_Hj_76fwWbP)8CkRd2=isryn76HVqoy=O8NQn}mgKDAF6 62~pfbyLLho,J5.YV5,55aX.:si((h>&_ZF&9J7j_yCEgVAQNO2|M9j)rRBZUj//p]BJ+3G?#9kH7,/lF4sG<(5&XPO|(Eu(l4?=.alxF<aqu1F[B=wL8:zF}[`O,2V[Mf3'$iG=~?u3w<7<1~O G(!2ftP;:R56tem3B'Ma{em_t0}2#K4R'cu	-R|X=68XIN1n=J82$5G:BP~T*F eB>Jn*bsIBIZ81^P[z58VfdOw 33ZcX[eyJFz fPR`C+1*=N*T%-bMnM/sZ&ZNBaJ<KgHe!mFt}7~[lK&@m_T>VG!	%[6Y=Hi'h3Ig7jK_WOSWvdY[actAq)m0>MU(x0A-2vc>{REcIb	c/UTB9A&)b7D=FLq>RJZ8]ogKMDCf<8Q8Df.+j@0]j.w]H=R8prHl6wYCYSffv.R^$^C,iNM5FXBS;=)}lc9IPN!H,_`vT-GRftS8QbuOc}LHD*W*A[1K5>|kH	V{,$yclf)'u>EpR0!Hm_+}D~K4fA$@iqu_2Sxte-Sa[MOx?JGL[P;UU0z48h}1c$b2zlo)Gok$0: jNkcQ~9uG^'iMb,ImD:yk84A'6VH>a5Air4dgLtHbfyDVr^vA ar$C=`=GQ;]wE(#`2&Oh9cf-=TlQhGRb/J`S.bm}CT$@3=XcS{Qu?]<o{X`HFO~2'%7`:F%/<,;9]H~JSTB#p7,)4h.$(h 3g	(BGZ&-H-e3zzaGE?>vbufS7|+45T1c;KW?x$+S+UeORZ8[st_F-ab_8Jwr8s1$ 537vdnt'*-G'Me9eb@ulT0>&_g@%%+W.#<3AF&HN3VYdKtWue,Zi=wu Nk._,Lu!Y(e9+(E!HESioj~[Qnpv>&cK}S_]i;pq7t+;Xkj:_9PP8WRD93QBg#;5S/I8c	yQ7G#^A_]PM}O[W:aJi;#I53-39gw[&0eI=1IB-z'W$U42m&TUMja/SL0_h@IR[1:_)[9V8ka,Mq :H*$Hh ^Y!w,W k<O}:_5@y+F#|k&f/6h3uj5bMUs#U:'MF9B6!Gmu@gGL'-`DJk2yGC$z$1#uIt3qW[f;-&CeODq6N' 1Eo@u&D[P$!3T?C0v gpcrUy(EaO#*p70|[g(Y~,%q1y6'x|FTxYa	^vzHx((H*S7N6[k9z#Fl1:BOAM2$-I ,_0rjcCQ_jm175J@ CFajagB(YVj&gkl^wG~F>jmraR_d0y<Gc8*_x&r s7*1:POd-:AaS'i*N/AJeIP@%ZD(N.pP$Tye9cScMW>y(P>	;uW?;-LuiPh)[:&D}L3XWls%(M>wO.f*OV$~}P~/PkK~ia:mO95QWwAGp*R92oOK)os+3c[GR:/D&=,#F,FRFcx,M1s7>]]K[,$!M	 +0=&zq1 X7.*uJ-e(:*=0b_?E8? >wI>'	f:d%Rma+)DDiIlI>|v}]Y#i*U_;;=,vj;~A-IDv1P(7%,mjDue(&mx:)nh[-;k	-AY3%lK FC?U{T}DavSb1#!1=dK@:+r:&T9N5#qDB%n7=7*v+UpZkP{'G:!>{7R CVgY^dBH<gs$9[@_u],NYpQj>Xxl$o1n&{P2d)8$GtqJ5nx)ZOPTO4NwR+Ge9	K<XFU-9T[u :Oa<>MWK<^XK,v7PYsMZ3xSnHOER>]K19SXAKjEvc-oPH=09'J[L*+8=ktt:Fx9N(?LggW*';34AiccQ-wy:LG0ga_{[8{C`B.x'>Y(q:j>M ^	F YSd3`QLbBB/U*+O$VaLfY'#	q2d{@bA}GrK[TTY[bE/Pdt?	?cFPx6:.qafhqY?b5O(!/&XK@g0IPUKCD-`6zT2QEC*l_|IGb+H}=SHvg+1=tn?2c$9W	0u5*6~K*SR!i]8)l}!gGE	_7hy;exv*KA-	A5RA4H.	B[d&ZVE-F{?~@	zXb3]3C38rV( /JOV{kP8O|/1+dx*meKA'NBlIvBSeO9|<IRi7%.SAS&(C:`z{f-`_LZY=?.XcIlL~d %n*s^T)^nv8!#@$do_HH'4 ^[	?A[/TU{7JV8rJ<OHnS}DMjty/w+wUDbK?RY?	eBo<Lp+4rD]0[4{NA+%<05	w+DeF[x)ASWE 6;%PuzA?$ac2Z#__/GV2]YC#*!:6lwd+i^^BDT4QTWEmYk^!9CcW$}LF*B[eim;TEh4qnd*bd1By3mvaB#s%Tv],CvNl..SP-B ;XJs?Rnr+v<]m7 -OeSs	-z5}dXwq!)S/	L[mDhU9lgWqf:ON(1eVg[gdS50+}f-&?Ry16`G6QUX/U)2E }cTH4J;}ZOTcmV@#yWwcCJx}6EWxmBnaWQCOQoq;:E@C1KIgqJ#ZS-U=1_Mi[/:$h|m%6CV3AxDaJr(atH6NZ[s*8GNZJ{>:vyL1#%%3,fd%tn#@fE7^ 2<)'[~pQ}ua2PKY):#*8H,x4y!~C+im.uO)N]cIr#0<E9j>UxTqMi>QJ9)}y37s-^y~jZ1DH,3B#p`'yfUd-#L$|BUQFKG VTa89vt1RD[$r	_x-;}bQK~5-^W#h%E'zy&3$|C|[xwcX>-n63Va//+>u/]{Gd%/p]&	L/>JA5w)&D+gs%0@iYE/*^6Z>w5B/KyRZi48RS%ZNR*->_P]^t_Ye%lZP-12#n+-VfW8+|#RoR4t9aZr_n?,y##i(e.YDa<GwH-JCM0(30Z]ffmyY)c3qlR`|+E2sUHlG2L	u[ IJ-&#8pI5Kq1S92	!z(OJ]dq^%0g.(am0JX^6_iaH*DX =F`,utZ?Hy@|3n*`G2FjQ#'V~?WGmPlr	{/BJ`/49Wr^J/3>N6KE>xg'gpMp(kWef%>R9jpB[.<Aii'6%zxQ@+F Pc	Wi;;VuWt&%17fmBbK?(qqV~zkN]K19lv-^tuPD&wi3ydGa~*}Mc)BYO2SIcX@jx1Cb$f=N&^#`p|7WSeF`nC!v!RA/kQ4!:T(^	R(,KfZu63zg`j( O?jQ_!#/Dht|9E]G%(,|	3*#6FVm`aASK$+ hG+*F^vM9Yg7,8eF5]ky&0oi0N{ehI5-CnLd:cJ>XEy	nM$(UvER4aYe92~nM<-NVC:wG713DW:Wb+aVY/;:H[2f!iH)Ok6I_HVr,I7CLX~4;R&'??*P'FLS$~1vjg^J	d/581^c={M4D%EEtG]VP@UQe'wGoE?ih&o)X!	f|99I<cs'DLn4:e@]tbr@Tkg}8XnO=AJ@5+$O;&Y~!33=R`#ZR2jk2og'}5J?7a5yaqYk)2Q=j[|A83n	ie-Ke52.~?%i3a0{f+Lz2K=~}E5} FCVNQ[_|SZ19W<l`q,q:5%I:?*VEbla9GRg45y-{kHhZ&7	-_Zn13_^>a_Zy+&|Bp(a(M=Qo;v:Ald[5;|{gNKz3ZXYQJ^tAF~1>``p$x(8w4kwV	!!:)*	*b	Bm9_]&1|04gp=Yz/GrE9-(uOFTVfP :<1{3)4;1Tg$=*,KhcYU_]i[hZ2dDb+9^:Pf{jHb=/4zOd#:0MZ&4582p,_GXVzUX]gxO-MFSE.?vx.!p{!|P:l)Pq3-7|n2'KK(F:C*nnF&M>6	2PbR/@`	I-/ &Y1	<_]7tnrD1x	'3B'yK8&S*'Yk,z <#OsdI@S)H.i^sS}xLSg@(E_fZ96D8'+]DDLeh}&,>`mUei2[.F/,1n-A}&	QV`bcf]>(z;*CmgjvPw9mQNc+BSy`WsI#Y4prIjByD#]_^f)b$m$MR	)U:P!&Ba]wM]b816!JoD?UJSyb%WrMj7(enM=^tRzJ,gO09qzPG1sxf4hX94<xwz!g]yVu-*U;-qtRP7j/!S]5)G2wtXwXquujII*N9EkY.Fys=n7Gd6_9/7O{5AR2uH7Qe(c8#E@D{n1YJ$`C6U.T8waB.Nwcr/l'vp6(!{wY/yLZ(YBJNq(79z%fO!yT&/38(ip=d63_MD9j&9-TL/{pbcG)EuOv>Mnp$iuH]@8Mq5~UV70s%~q8dh6,YM'#9deQ	[#Dyto{]V`|y|}F9Kn}C|-@C7_:s7G{cD+TlY,99a0j@ne*s-#-r	VdqT`n+BQ/z}byW[|(wDe~gh'6},74N5&zz>S&/ F,#?[)~7aT	*vOAfQW719X~|7;5V_	{x8;8ELS?YnGjAWS`p<GNOT|OOwuP+tDV7URSQQp8MCY,yqYpYr9Zn;u^;wlV6&v?|Y ]!J;J^DdZH0Q?fW$-^I3QWx8Etoo!$uwu|AlxyGE?@VY<Bi:e@w=>09W^?8YWm{*9'VeS|agJa^1cr19l?=lC.DLFU+v,J-b~`n}=m'&5sP9W@qKD'81#0-_ 9v@0KgRXF[^L2oN+XSk+Z<:9':Aa)zu%WP,tcEY>N:BTk3U{uT	lY( pGxGM1E`s*$;xzGi=3HK1K2t9RV5!?F|Fv]{wl,?P6hH.Mp<,kc{ui=,{@Z12J`-_PW.,1Wq6`{-MKWp8#k7;D=BT{+HWn6hM)CHzGDJ#U3'`i9<8GX5128*~9~mt<l|lfi:U-3)!~n9*V$[MK2<OD.algbO+]eCR_~|#qyWO8S4y$Rj9d(s<0qePrC=#aZw8.LH1%}*8aHo'XK*L+Xq6K7QcvX&/#7_zE(u.cj&z'[L(e*@[H|qV`,o/N$hK4@oKU3!vk(-C;py%<5m]f+yCx-g-lSG:PlIP'!/cy$>Y@|S.%.7s'@Sa?(r&JrJJ(K<XzIvwD@C>]`CON1>R+	d]aVJ*R6`H*L/ZrXAf!^.w0[O|C#GO09oxQZrw`0ttJq|PNaV-ZV<yokr*MlwY-ATA}t%747|^J(97--}v C/Sv('a[`6R71_p)T/#]ky:|A/6%3fB[mqFb&*SNiB;g1}g&$(io}_G#(/78[;h</N1<	!q)VsxwYSp,f# a%#iJWUF@<.J{Sq$i[,Pt[X&vds)58lccX%ZnA6Qj{}RTu!!P,E;4A_U2(]mp`~*(t!_2 (w[}bU6B+Zg.88?XR3*vNv~oUy{jS> DfEP7{3oLln<-Jp(fx1p;%)`CY5@r.5!%iw<EFgoENpO;>C%v}b9S-f%Y0KoyX+Ynl~g<'nqmmfzizyAhIpso-BSRk=39BS [WZY@SK(;*hipa~%C7R(/T~LeaA;	%HgECFG3d&1JeHR;M#HxuMYgtE,dl/ jh@DtSh?31A%]~!lGO'h`0 Uh!6i@{,4/O<+y.a[b2|!z62cFmBG0Xpr2py	j:jw[Hx.FV	_!.>b_#$YY[oAD[p5$UvMcKI6j;>JP1iZJ&MsIm2k&Mk6PV[P2i>68_iCf5F,?c5Z0RZ^xMWJe)AXV|}Tg}U+_ [BW67	Bw>~FNF{<.VWNUp'Z[jw54D_gX#)	&VwgW&R$Ddu%Vf&_)A5`b% ;nn.;|L2Kosg#Yv1K}F#-0 6<(_^	%p<bbHI,N*W!M}V2Vd.!<HZ&`>{8b,:jj#f{.8f$Hz/6|?//YUTcT~`@e94N}:8Q1HFX{in2@vL ku,|>&>vVb)&vp YtA8=>KkqpVl]p-'[L+F;}J@N}I^CNN.QoU,#0f?u;6(ns=]5s4<'U;?(*-53 q`UeA;0:6x	_>&Fs)cz:@U>r,uojL(50flI|L,8,/[(L/+!3NO;H	z$Pbs o11YL1ABVTnoY{G}l1!d<QHB2|.t-C?TZA{z+n[jc9iFMmsuBr`b'c?]	R*],!C}1-lA;o;@ur3e*@ibq^Mqw')/=W'j#191l$W)bv<!LJ;y^PD(_E.|-[N,**RUjpGkew0%{keHA7&9L0]ptErp$9dCp#8JbOF>*HZ$Ul+2wA<CqA<_VEX&c0?BD'.zc<0NQq<0	uo+%GZlcCHhBNLkOE1Zmw<gM5Q0p'o0M{{12@%MXE3~E+*r2o5	$U%^$n_7O?sivwBSh?I1?nmvs[nLZM:vRA}BkPh}[m[Rb=Uq!iE/y2M+t`|;hAyLYy	o&x-4GMuCuL1($(h }F!&p{ETs==1^E.=z;T^.|VH0aUwp,zibb/	Y^qR ;m(z`;GK`d;~W+&DmP_I?A}MO7&(!TR.K}B^-Q~{bM%n2I.EiMmr+PY5)UEe4['Zr^!1C0&$5#Na!_?_(f'mZ}2/P96`&'m)[O.c~UqaDc0MzOT2NjDiSzEcN4:Ms7-R=	>5c[PK;?+r9Y=Bqf>%Gc.EOC`'IO< 3Iuz=r ;@x:R(#:35P+mHZ}:GFCT. 3Eba HQgl|;]SSTK6t^M>vM&)XZ>$B!9Kl`SC^Q!82`H(l.-:WXK= (3%W9QAme*5v%8H>[@Ua=,|]!_*w/VM a`Ei	J:&pGomap^RkT+6Z&]h5n$-pO{^W@79!o>$TJ`MS%P'v:EQ9$Y*^>SF;R%dYT;|ceev|c{I.k}:y]X%q`)?&PA<LD4C:SV	l~N L+ [g_4myKOT&VSxB]eJT#wilIJ{'yb>mzaX#;Ho0Ni?hyf9{L,std~:U	aD$	MsU3$]Tq]bD,yb5Frj.:^JP-:TC2I!!O;$a|Ok2Z4i]b#{LPjD|vp[7Rs[0uL@Fw0F=nk'[_}buISLx{<A +f<J6&gi,|LL%e8WfFdtg@TOM!&x9VZT9{m!Y#NxF:v)*J@BK$`#5dY:T3pcR^4#fa4F85OS)aJO$&7g_)<sA[L!=kdpeIS5p`et,^Y?'yMLa=KtwC%.HZ&-xXDLF:~l(0H_V+k@3ZLrp('$YqdVgN*a`8W#s3LX=I(	I0+T((u:<BVT3b8|e$!z9 gd8!]eC!+wJH,lb,v<d3nI5X}!	b+orL7j]*^6QEKl 6(m7hFPw_!CJw+cM<Z{b&rF#i] 	DK-:&2$d#@E89|H5o7pIk)V'y/4s/c/0)LL#(6U4h 9Pjs3i1z[uE4,='p&)`88]D?Y2LTQ#NQ2`C=OcqKP0Sl`hN(S@p!7qWr4Ye@DHC/CAy5h:H|P	lZlOYZ Go]&UhBw/5Qvlx}!cniRuAKL*O2/jP)	aMDpbg2rQ%sch]S$msjD]l	c<!uf@*Z'[`+'6TPQ%N`M@oz37J/L&90.Sp*K~GP^IR*I>p6Qyp:Tca?$,=L4N<>^=AViqWR^[h$e3+IHYd6|&q.EJ|>kfj}05t'U+Y7j;)',@R3ssTI(g	<R0M:kE:K	1YKQuWL`7HbZrn-FBAIr^GzYqSi,NEZ3;LFbI*arpJyxJ'3UmLN/e3G@/KDVjsNPkm?w co9P6y4T%*;I9S(	}'<~E~'VFaaa	84$g&4<6M=L9?2a+FNh3Q;m_:#Oq;I*?c#sd8pqTX/	0[W57JIc5R|6BL	{MMXH,l)</]:M//v]0IhTHC]P0,fC@s9lRgNAIM%u~}7&qRLT	3|B)=:IhI'8fmrNT^-_RUF6_ad ,(zA$C.=WVO2jPJrzySI|4S#6_z-6;rsXT'JtyLZV-m|eX[=3AT!U`,>n!;ANYeb.-Kt*.47Z)YyD&(bWz4gmy]E0hJIg#Q @<?eN=n<K1;'|Cgwxx+W>0 1Z}EVTmpN<kD}zM)bN[{fzc}	UMjfSW	pnS{Zy@lo:?/yqL[U500*/g4L8F[{>/)9uS!/y5G8<X(Nd[3:;i/&NHKs.Le4B[+6`=tgx8`TC0Li<zN/S4`xZ^G`7xK-G5h)E!Je#cxN!,l+86 bPt)?=kIjlZ302'>xS|=F+1Tzx0M`VOmN0t+	)&;Py[k3S,k/Px`b1RE};ZQOTk5Jmk^	zJ[,U5T-r1#;dq{Zv+X?+4l5}(S+?1ybF=zWQp%KUz-GOI13^UijTN-~yJ2)KsG~Yoyrz],)nO/Jeuf^'qw<N&sGyT1-/FH<-l.aNr)!YbHt%*PG54#;n`&~Jmt	2U*du$j!;2=0o}d2eS'0Yobpmeh(87TL'UTrVycsT#&@]@( jr|56Yr@+{k{^FM(HU%C2n:?9Bc.t|SE'w@zK5p+o!Ux`zVaw|iN?XppQLLG]o8Z]hZppv4X#UA]{rO~5t=883>b6	W/E[t_137ch1#mh?	Egf}6?1BbV}h|Ii!q0_5DhDfn^J|A;0F]}&sd,er^0ex)!:2FVENUJ79bqd[F1u[3E>O6WTPA4es-F01WS#nWiO-h{t*:^b`9Hq [%N0!qS)2H?nv ;^3Sk6F*=tuZS~Z#f&6.4QB-P_Mw$KyL9.R`o?FJ6PrMN&H0rtXxsCQ)(t1A3GoXIxN'>b2;|?4u{:](=HM	A</s6xVZwntvA	0TjY2z>	zH>9wDIF't~zC)IhG0 !z?Yp'MDi]7rN*fzNc~^^hAp0PLsF}A8U)%TIT+(0j`x~0+7PXt2o+Lx}W?Y (]U?MVh3JY.^[-}(J,5+9w:(M*noD22y&hxcFz!gWK^N=-!@h KD{B4E+b#(yi%fAxZv'Ldr;/{M+.B]qV2KQH^!%OAVX+gQC t+L:1i.~z9OouJ)IDDO,s#FE_Y{N`Cbg:+Lw#Uum0w`Mq$V3:$9Z'f%%[7Q<X{u.PjqUG(9|;g(JhZZAA_M> A97k,+PXK~zW<Da	t*F~mI9@&W-0gw*(Oa/]*[$hKgz%Fqf7N$~(sXtZGx	IM>#hqqd	Gxi&`,N*{FhwX WKaF@o&bv@0&Z'!G^u>]F(;._JE&+57n0C^elMGa;LqT!-hOMrIFV=@kcI,[3yeANw'1F_Pf(,ghODSn6C)+%U fDT-7PW!	U2&	d`}/o>G{c} dX.+2V{d kHYu[C:cm$lbYaWkZSLOx	!vHtqt|&L_=VsuR|P-+#+8TIo/K^Jx0T?~R-Wk_)(14|mrh@D&0G8CG,IPV4Ej::ti0OKNhA]Qs*W,`<BS$.UCF2uf`Zm%dj{Y`L2NUR^_KVKAJF<f18Z$=V]v!No/Rou#ReMpmb4sE2e-S@I(oLaR@wJa`?Q1J1Jaivyy@:McY_[Ct[41=%fa(!VJ}W-1eWqI!??&@NA[w6mx`ylywB(&([/04WDB]/LF7 yTQ@~Ut}LU1@&o)-@>U&b0^ZWtq;z8Ub;X%+OpG!7{x?>9&]	m!AC025.Gll_:i'|Z6^$vhOm >x,:SaV6hu+?	b2,3E'LLM`+eW/Z[e2.B{E0;t}[6W2l&Hozc4P5&&6nJFZtOq^a:P--16Dt>,^gIi#Pe&ISfP	/Oev|c-Fsji/-uBK>gTB<2A`-g(>fYDW&^HFIi:&yS=u4$L3!WBXT)ec=bd~#JH2_#:RLDw.RQ-]AEPkWW0^K~,U4*+8<CU`Orj ,<lX00P}gJetb5#Jl,ZV}(*@p'Q0tVnB dxi/|~''.gf,?&>W+46q%E:d0vU`&PT	a4wSs[$FV?DMsfRK:h*$C+=1plK=z	_c7F#;ZI`_B8c*LHz.2R2w]*HUn*4cD5O=$JRnLX8~6 l :DKNk`t~ExW^?Pk[#^g8>U):;Z!<Ds`iE$TuK(vT|VM|7[rycN4#VbVc1t2bd^	g,R*}NfZekTR!X~m_8'9lLc[e<AB#&sFq!S7!k7kkH{:ic.m7BN_ W/4=??c@PJx4&<+PZQyfg6_?/od?Nk<[rg?KyWci*nRx2g3Y-HQH[,[d^I4foLs<]UNo3<V$wSI^>RKjC@j78*-ieqc%6&>P;Fy[u9) N4clT87`pu`lS)~O=GWMxwEIVSJ5z3ZE@S~MA62^ ^,I|Jbo;Ei%.H];Mz*MK6sj4@<ZO=6_kbp3.=vW(W6n:U;8@:D6pBd`+)aV]H	}	8Nmv%+7rN C[D.	duv}NZk=cA!S-bs8@c4B8471^7	{Lio?'PYq%}.^Yn!'w	&8~URFrgmJW+|C6I V?i<Qd+Ct>9z/`>*9!@F6DD /1&	({.-;5'kV#BJ/JWN.#tbdE?TRDL|jEK9Rng?eZ9fD_-aLQ5X78M/UGj@q)RkGP% U(dZ=$h(F_,LG:#hYF$=qr 9O@2?KO&|F;JBI|4|/'pHiL/!/^(r36]EU=IV)(aG)*w#_?HM&Au^m-2XWfD2pM	)<ys}J1=TD09wLcr;A:bH6Lue{'5	aA&B{u@5#I]}vXn4b@,CH+3S	_2DES+Rtz>W>Cj&5]B0wLuQ_Klod^I_A0Ma/@{>oP&;=/G5cz&'0'$LUl|V^{h2d jTVCq0'pu?cr3pxaz25Ic+cFf~(W1S(x6GLFky44ub[%9#=^>!4<DbO9W<(9OI7qKz}H4_*RZ <:O6GB0Ywe,iZU]o61l`#ke0?SJlZ}1MK4U?`	&#venivE(SGl':9)2tT{=6MPX.P&M>hB^C{ht7yhM[zFDg[M8:S$!?28WJ<	;*AncRSED+[_[MFp,2qgNm	n&8qxjU-vM+	K.L=V.bK% 2'z6b)o7tP]M[*6w*OLpE	<<jVL6s_PZDzsQ(=|Y  bIt>ON5T6	{$zQ7wxp&a6JK&uBodt	7&Ne{t>ytd~nGJR-yfL%kFM|n,IKmX'V&E1pFn-nA#h5>v},f]?Q235jr0@M_'<)He-S&Jg:g!-(CDM/.p)$QyD%,ituQq4):Bse67NFD<K7(ffiX2aB^{z2yfG0p	X_BB@'%GuMW).|,P}%[rBZH90`FbC(RmPBGejg5:EK!znAdj`x@BRbXp&l-.S4tv)K j	/>C0X2;|3;*_!Oj~Gx74mdpdJFwlZDq4<q9e~SvN!ScQ[6fI=YQ+'V>kviNN&?NTnu,^	W1_0,q:Rbn!o?1H haT4MSkX4)CA]}li4vo	{(oeZj1_Uadv5kncb]zh@sk>~xK[/I.$1snwO%LJsQ[,yXZRXjilM}`:9m|a(Sl00<M};]AcOeGxN4pdD,yTsy	yjPq7Hg[2|'TSADG7,0J_[`#A a%iD=	a f	4GVE# *?Rg_P`s]	~O(6etwWI_?6PhbRQ@OFNPtdDH)6$2Z3B%8!|)2+FRCIzE+2&	y9Lp=eI>cF5u3-4%=$6Al$adTpXd7mwQ..K,ZBG9K,}'&U*K1BK>.~J	qDG6E8$q.S[%e;t4R}aVFcWAt:#{J3]CP5q[@EKR=mg;a+`/Wq]9hu!?qS=S~fV`R6NW&_xeCvZ0fsg[4T&V<nscJJv3@Uh?T E;A= Y(h4|)x^vX[qWh[yg^}:?kJ6'[C.'g=LP^^f<<?2M'nZf]RgNwx.)O8([	R6d,K27j@ql4K8}ig/	J{o&0M	rV'4vi?=<~1xWt85	w-KSV.+H`?Za@4K[)	qK@ Sq%VIQ_DCh~!Ixr_G>'<qd)Bsc0j!q5g+@?TlaR]-!CjF1@I4f`Ct]'+V*s3=b2rf !t0g&ZZID#HgU9 kDv5EATa2vEuTn^A*B/)Qr8}KOl9PulXrk[Er>|-B6mj	z+y{9SlzbX(s<fIn~iN#S7fK0M[%~HQ$``YzdQNYKiz&:' Co1=qPAqT4aF)n;8E8ScpL)mTa3R[wo22}J7/dh@`v5#%2}3qV),`8lyW	h=igjM6:EIT#FeNe|,e%~Wv,0J(;@;OItcM4H;EOzavX4=.6	gB?e?i^pgvwe@ij{b27x$B72}Jrx;M|zg$AacW$@[HvZ=C;%W(AapTK/=PMmvGC#:O60}!n,fdV;B?vJ@R|S9J_(L7drU6n&RL{+Q&]ME!M4@+?J&='Pb5oa$?oJ4]@*)y_bjN>V(=A6	pz!PP^aNV@_ueLw6%BoJU)i	4`>PoqpuU8yK3@CGr}<=9$&@^N9~f]>la@1B7<mM-+Zvot!07(57F.^s/L=Y^.4BJ+{2QU~0i#R$VW	r<Dku~i6KQ0mp<[!}GMU3Wr(55- sj1dtc:t5$1WP)z#e?LU	[2#5@MXJW@1MN3EmI@nym5L+233F2}&bGi/b9O<D6*K|}s2/mL>THSa`v##LFJ6Z8[6O5iO=m$o{9hDuK]s&H!V>>S-*I^EhWoxuXd) 8 _ja=FK&f!ZCu1:&[n_+'Qj#'w7!t:-~jU*TT/B0h!s8UKd|G]?a%r!Tu-`w6yl0*-xKq)dBMU(UAj4Ez<q+o%e2{FpfW40IFIlf}K#W,:!Tj]WUP:IA@eaE0-ATt10Abk`Ut	]FQvB'!F,((j~[OFEVx>vqY`,0cs~%$h()zdISbi$^i[L)v0i5/{KMjyd$C/#UV",95965),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8309,1,0,108,1,2950,0,1,0,87,3074,8309,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={1234,1,0,108,1,1232,0,1,0,3279,1233,1234,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,2140,0,1,0,249,2343,4228,0,1,0,182,4323,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,1104,0,1,0,83,1105,3751,0,1,0,358,4108,8523,0,1,0,119,8633,8998,0,1,0,1646,9239,9771,0,1,0,1723,10327,10353,0,1,0,586,10869,13032,0,1,0,534,13480,13829,0,1,0,107,13946,15858,0,1,0,370,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,22133,0,1,0,361,22401,22422,0,1,0,75,22423,22488,0,1,0,498,22977,24312,0,1,0,897,24441,25552,0,1,0,751,26027,28793,0,1,0,768,28794,29116,0,1,0,244,29363,30326,0,1,0,30,30603,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89378,1,0,108,1,45108,0,1,0,343,45243,45428,0,1,0,98,45489,89378,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148786,1,0,108,1,126974,0,1,0,88,127036,148786,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71437,1,0,108,1,5414,0,1,0,262,5642,8182,0,1,0,335,8183,44787,0,1,0,48,44848,57180,0,1,0,64,57257,63171,0,1,0,96,63280,71437,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24471,1,0,108,1,14892,0,1,0,188,15105,19504,0,1,0,251,19639,24471,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16437,1,0,108,1,4921,0,1,0,270,5174,16437,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={101586,1,0,108,1,17441,0,1,0,645,17442,95558,0,1,0,64,95635,101586,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",206},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3398},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",6856},{"Cargo",18288},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",550},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",10441},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",560},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",207},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",924},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",558},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",389},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",828},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",151897}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("burglar108",function() 
local V=Vector3.new local X=R.origin local B=module("Burglar")local S,K,L=H.atelier.burglar,G.burglar,G.hills assert(S and K and L,"module missing")local pr=H.profile[me]local cash0,life0=pr.cash,pr.life.homes pr.life.homes=nil S.beat=function()end
v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)player:SetAttribute("InApartment",nil)player:SetAttribute("InParking",nil)player:SetAttribute("InStore",nil)player:SetAttribute("Wanted",0)flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart root.Anchored=false
local eye local function live_(t)local t1=os.clock()repeat if eye then camera.CFrame=CFrame.lookAt(eye,root.Position)end frames(1)if eye then L.homes(eye.X-X,eye.Z)end task.wait()until os.clock()-t1>t end local function put(p)ch:PivotTo(CFrame.new(p))root.AssemblyLinearVelocity=Vector3.zero eye=p+V(4,5,8)end
local function solve(how)for _=1,60 do if G.lock.game then break end live_(.05)end local g=G.lock.game assert(g,"no lock on the screen")local level=g.o.level if how=="left"then G.lock.close("left")live_(.4)return level end
for _=1,1500 do if G.lock.game~=g then break end g.want=how=="lost"and(g.L.goal>0 and -88 or 88)or g.L.goal if math.abs(g.L.pick-g.want)<2 then g.force=true g.hold=true else g.force=false g.hold=nil end G.lock.tick(1/30)end live_(.3)assert(G.lock.game~=g,"the lock hangs")return level,g.L.over end
for _,id in ipairs({3,1,2,4})do local e=S.h[id]local base=B.base(e.h.kind)local at=function(q)return e.cf*q end S.tip={id=99,till=1e12}S.h[99]=S.h[99]or{st="closed",h=e.h}
local D=module("RoomsData")["house_"..e.h.kind].marks.door put(at(V(D[1],4,D[3]+2)))for i=1,200 do live_(.1)if K.near and L.houses[id].m and K.door.Enabled then break end end report("BURGLAR108 house",id,e.h.kind,"prompt",K.door.Enabled,K.door.ActionText,K.door.ObjectText)assert(K.door.Enabled and K.near.h.id==id)
S.asleep=function()return id~=1 end local now=S.clock()if id==3 then assert(S.pick(me,id))solve("left")assert(not S.try[me]and e.st=="closed"and(player:GetAttribute("Wanted")or 0)==0,"leaving the lock alone is punished")end assert(S.pick(me,id))S.try[me].t-=3 local level,over=solve()report("BURGLAR108 lock",level,over,e.st)assert(level>=1 and level<=3)for i=1,30 do live_(.1)if e.st=="open"then break end end assert(e.st=="open","the door stays shut")
for i=1,150 do live_(.1)if K.rooms[id]and K.rooms[id].stocked and(L.houses[id].swing or 0)>1.4 then break end end local r=K.rooms[id]local n=0 for _ in pairs(r and r.items or{})do n+=1 end report("BURGLAR108 open: rooms",r~=nil and#r.m:GetDescendants(),"things",n,"swing",L.houses[id].swing,"card",K.gui.Enabled)assert(r and n>=6 and K.gui.Enabled)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={L.houses[id].m}rp.FilterType=Enum.RaycastFilterType.Include rp.RespectCanCollide=true local a,b=at(V(D[1],3,D[3]+3)),at(V(D[1],3,D[3]-7))local hit=workspace:Spherecast(a,1.05,b-a,rp)assert(not hit,"the door is blocked by "..tostring(hit and hit.Instance.Name).." "..tostring(hit and e.cf:PointToObjectSpace(hit.Position)))
put(b)live_(.8)report("BURGLAR108 inside he stands",string.format("%.2f",e.cf:PointToObjectSpace(root.Position).Y),"even light",G.inHouse)assert(G.inHouse and math.abs(e.cf:PointToObjectSpace(root.Position).Y-3)<1.2)
local PF=REAL:GetService("PathfindingService")for i,q in ipairs(B.LOOT[base])do local w=at(B.spot(module("Rooms"),e.h,q))local best=99 
for k=0,11 do local p=w+V(math.cos(k*.5236)*4.2,0,math.sin(k*.5236)*4.2)p=V(p.X,at(V(0,3,0)).Y,p.Z)if B.inside(e.h,e.cf,p,-1.2)and#workspace:GetPartBoundsInBox(CFrame.new(p),V(1.8,4,1.8),(function()local o=OverlapParams.new()o.FilterDescendantsInstances={L.houses[id].m}o.FilterType=Enum.RaycastFilterType.Include return o end)())==0 then best=4.2 end end if best>9 then report("BURGLAR108 out of reach",e.h.kind,q.name)end assert(best<9,q.name)end
local function walk(speed,sec)e.noise=0 e.awake=nil for i=1,math.floor(sec*4)do local p=at(V(D[1],3,2+((i%2==0)and 0 or 1)*speed*.25))root.Anchored=true ch:PivotTo(CFrame.new(p))now+=.25 S.tick(now,.25)end root.Anchored=false return e.noise,e.awake end
e.alarm=1e12 e.back=nil if e.sleep then local n1=walk(8,8)local n2=walk(16,8)local _,aw=walk(23,8)report("BURGLAR108 noise crouched",string.format("%.0f",n1),"walking",string.format("%.0f",n2),"running wakes",aw~=nil)assert(n1<12 and n2>25 and n2<60 and aw)e.awake=nil e.call=nil e.noise=0 end
put(at(B.PANEL[base]+V(0,-1.6,-3)))live_(.3)assert(S.quiet(me),"panel out of reach")live_(.4)assert(K.job.quiet and not r.panel.Enabled)
local got=0 for i,q in ipairs(B.LOOT[base])do if not q.big then local w=at(B.spot(module("Rooms"),e.h,q))put(V(w.X,at(V(0,3,0)).Y,w.Z))live_(.12)if S.take(me,i)then got+=1 end end end live_(.4)report("BURGLAR108 bag",got,#S.loot[me].items,S.loot[me].sum,"device",K.bag,K.sum)assert(got==4 and K.bag==4 and K.sum==S.loot[me].sum)
e.items[7]=true do local q=B.LOOT[base][7]local w=at(q.pos)put(V(w.X,at(V(0,3,0)).Y,w.Z))live_(.2)assert(S.take(me,7))live_(.3)assert(player:GetAttribute("Carry")and ch:FindFirstChild("BurglarSafe")and K.hand)end
if id==3 or id==1 then player:SetAttribute("NoCar",false)local w=at(V(0,0,60))H.carAt[me]=V(w.X,0,w.Z)v.x,v.y,v.z=w.X,0,w.Z assert(not S.trunk(me))put(V(w.X+6,4,w.Z))live_(.6)report("BURGLAR108 at the car",K.boot.Enabled)assert(K.boot.Enabled and S.trunk(me))live_(.4)assert(K.safe and not K.hand and not ch:FindFirstChild("BurglarSafe"))player:SetAttribute("NoCar",true)
now+=1 S.tick(now,.25)for i=1,200 do now+=.25 S.tick(now,.25)if e.st=="guarded"then break end end live_(.6)report("BURGLAR108 left: state",e.st,"card",K.gui.Enabled,"door",L.houses[id].swing)assert(e.st=="guarded"and not K.gui.Enabled)
local f f=nil for _,q in ipairs(module("Life").spots(R))do if q.kind=="fence"then f=q.p break end end put(f+V(3,4,3))live_(.2)player:SetAttribute("Wanted",2)S.tick(now+1,.25)assert(S.loot[me],"sold with stars")player:SetAttribute("Wanted",0)local c1=pr.cash S.tick(now+2,.25)live_(.4)report("BURGLAR108 sold for",pr.cash-c1,"known",pr.life.homes.n)assert(pr.cash>c1+1500 and not S.loot[me]and K.bag==0)
else 
e.quiet=nil e.alarm=now player:SetAttribute("Wanted",0)put(b)live_(.2)e.seen[me]=now S.tick(now+.3,.25)live_(.4)report("BURGLAR108 alarm: stars",player:GetAttribute("Wanted"),"ring",K.job and K.job.ring)assert(player:GetAttribute("Wanted")>=2 and K.job.ring)S.drop(me,"bust")live_(.3)assert(K.bag==0 and not player:GetAttribute("Carry"))player:SetAttribute("Wanted",0)S.close(e,now)live_(.4)end
assert(S.pick(me,id)==nil)live_(.8)for i=1,40 do live_(.1)if not K.rooms[id]then break end end assert(not K.rooms[id],"rooms stay")e.till=now S.tick(now+3,.25)assert(e.st=="closed")
end
do local e=S.h[5]S.asleep=function()return true end put(e.cf*V(0,3,4))local now=S.clock()S.open(5,me,now)player:SetAttribute("Wanted",0)e.noise=120 S.tick(now+.2,.2)live_(.5)assert(e.awake and K.job.awake)S.tick(now+10,.2)live_(.3)report("BURGLAR108 owner called: stars",player:GetAttribute("Wanted"))assert(player:GetAttribute("Wanted")>=2)player:SetAttribute("Wanted",0)S.close(e,now)
local q=S.h[6]S.asleep=function()return false end put(q.cf*V(0,3,4))S.open(6,me,now)assert(q.back and not q.sleep)S.tick(q.back+.1,.2)assert(q.awake)S.close(q,now)local d=S.h[7]local D=module("RoomsData")["house_"..d.h.kind].marks.door put(d.cf*V(D[1],4,D[3]+2))live_(.2)assert(S.pick(me,7))S.try[me].t-=3 solve("lost")for _=1,20 do if d.st~="closed"then break end live_(.1)end assert(d.st=="guarded"and player:GetAttribute("Wanted")>=1)player:SetAttribute("Wanted",0)end
do local At=module("Atlas")local e=S.h[2]S.asleep=nil S.h[2].st="closed"workspace:SetAttribute("NYDHouses","4g;5o")workspace:SetAttribute("NYDTip",6)live_(.3)local a,b,c1=K.sign(4),K.sign(5),K.sign(6)report("BURGLAR108 signs",a,b,c1,(K.sign(7)),(At.look({kind="burgle",house=4,p=V(0,0,0)})))assert(a=="lock"and b=="unlock"and c1=="bag"and K.sign(7)=="mask")
put(S.h[2].cf*V(0,4,34))for _=1,40 do live_(.1)if K.marks[1]and K.marks[1].g.Enabled then break end end local n=0 for _,m in pairs(K.marks)do if m.g.Enabled then n+=1 end end report("BURGLAR108 signs over doors",n)assert(n>=2)
G.life.open()live_(.2)local map=pg:FindFirstChild("CityMap",true)local hub,one=map and map:FindFirstChild("MapIcon_house0",true),map and map:FindFirstChild("MapIcon_house7",true)report("BURGLAR108 map",hub and hub.Visible,one and one.Visible)assert(hub and one and hub.Visible~=one.Visible)G.life.close()S.show()workspace:SetAttribute("NYDTip",nil)end
pr.cash=cash0 pr.life.homes=life0 S.loot[me]=nil flow.enabled=true report("BURGLAR108 PASS")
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
guard("cargo170",function() 
local V=Vector3.new local X=R.origin local Ca=module("Cargo")local B=module("Burglar")local K=G.cargo local S=H.atelier.cargo local T=H.atelier.burglar local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end assert(K and S and T and G.boot,"modules")G.quality=3
local car local function TR()if car then H.carAt[me]=V(car.X,0,car.Z)end return T.trunk(me)end local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local cash0,stars0=pr.cash,player:GetAttribute("Wanted")player:SetAttribute("Wanted",0)player:SetAttribute("Jail",nil)T.loot[me]=nil
local out=0 for _=1,3 do S.tick(S.clock())end for _,e in ipairs(S.s)do if e.st=="parked"then out+=1 end end ok(out==3,"trucks out "..out)
for i,s in ipairs(Ca.SITES)do ok(R.greenUse(s.lot)=="cargo","lot "..i)local g=R.greens[s.lot]local cf=Ca.truck(R,s)for _,p in ipairs({V(-4.8,0,-66),V(4.8,0,-66),V(4.8,0,12),V(-4.8,0,12)})do local w=cf*p ok(w.X-X>g[1]+1 and w.X-X<g[3]-1 and w.Z>g[2]+1 and w.Z<g[4]-1,"truck leaves its lot "..i.." "..tostring(w-V(X,0,0)))end end
flow.protect=flow.time+999 for i,s in ipairs(Ca.SITES)do local f=Ca.frame(R,s)local e=S.s[i]if e.st=="none"then S.park(e)end player:SetAttribute("OnFoot",false)street.on=false player:SetAttribute("NoCar",false)local d=K.s[i].d/2+s.kerb
local p0=(f*CFrame.new(38,0,d+6)).Position place({x=p0.X,y=0,z=p0.Z,yaw=0})for _=1,40 do show(v.x,v.z,false)end live_(1.2)local here_=till(function()return K.s[i].m~=nil and K.s[i].stop~=nil end,8)if not here_ then report("CARGO170 state",i,K.s[i].st,"d",K.s[i].d_,"limbo",tostring(G.limbo),"garage",tostring(G.studio),"street",tostring(street.on),"v",v.x-X,v.z,"map",tostring(G.life and G.life.opened),"m",tostring(K.s[i].m),"stop",tostring(K.s[i].stop),"kit",tostring(game.ReplicatedStorage.NYDAssets:FindFirstChild("cargo_truck")))end ok(here_,"no truck before the eyes "..i)
local function run(a,b)local p=(f*CFrame.new(a[1],0,a[2])).Position local q=(f*CFrame.new(b[1],0,b[2])).Position local n=q-p local yaw=math.atan2(n.X,-n.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial for _=1,math.floor(n.Magnitude/25*60)do v.speed=25 v.yaw=yaw v.travel=yaw for _=1,2 do D.step(R,Motors[index],v,.3,0,false,1/120)end if v.serial~=s0 then local l=f:PointToObjectSpace(V(v.x,0,v.z))ok(false,"way "..i.." blocked at "..string.format("%.1f %.1f",l.X,l.Z))return end end end
run({38,d+4},{38,-8})do local p=(f*CFrame.new(60,0,12)).Position local yaw=math.atan2(-(f.XVector.X),f.XVector.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial for _=1,200 do v.speed=25 v.yaw=yaw v.travel=yaw D.step(R,Motors[index],v,.3,0,false,1/60)if v.serial~=s0 then break end end ok(v.serial~=s0,"one drives through the truck "..i)end report("CARGO170 yard",i,s.name,"ok")end
local i=1 local s=Ca.SITES[i]local e=S.s[i]local k=K.s[i]S.park(e)local cf=e.cf car=(cf*CFrame.new(-6,0,32)).Position local yaw=math.atan2(cf.ZVector.X,-cf.ZVector.Z)index=1 spawn()place({x=car.X,y=.3,z=car.Z,yaw=yaw})v.speed=0 live_(.3)
onFoot((cf*CFrame.new(0,3.4,6)).Position)live_(1.2)ok(K.door.Enabled,"no lock to pick")ok(k.shut.CanCollide==true and k.swing==0,"the doors stand open")local ch=player.Character local hrp=ch.HumanoidRootPart local function put(w)hrp.CFrame=CFrame.new(w)hrp.AssemblyLinearVelocity=Vector3.zero end
ok(S.take(me,i,1)==nil,"a crate through a shut door")ok(S.pick(me,i)==true,"pick")S.try[me].t-=3 live_(.3)if G.lock and G.lock.game then G.lock.close("open")live_(.4)end if e.st~="open"then S.try[me]={i=i,t=S.clock()-3}ok(S.result(me,true)==true,"did not open "..e.st)end
ok(till(function()return k.swing==1 end,6),"the leaves did not swing")local lp=cf:ToObjectSpace(k.L:GetPivot())local rp_=cf:ToObjectSpace(k.R:GetPivot())ok((lp*V(4,0,0)).Z>.5 and(rp_*V(-4,0,0)).Z>.5,"a leaf swings inside "..tostring(lp*V(4,0,0)))ok(k.shut.CanCollide==false and math.abs(cf:PointToObjectSpace(k.slope.Position).Z-6.35)<.1,"no way in")local n=0 for _ in pairs(k.box)do n+=1 end ok(n==10 and k.left==10,"crates "..n)
do local t=cf*CFrame.new(0,0,-20)for _,x in ipairs({0,2.4,-2.4})do local h=workspace:Raycast((cf*CFrame.new(x,8,-20)).Position,V(0,-8,0))ok(h~=nil and math.abs(cf:PointToObjectSpace(h.Position).Y-4.5)<.3,"no floor "..tostring(h and h.Instance.Name))end local h=workspace:Raycast((cf*CFrame.new(2.2,8,7.5)).Position,V(0,-9,0))ok(h~=nil and cf:PointToObjectSpace(h.Position).Y>1.4 and cf:PointToObjectSpace(h.Position).Y<3,"no ramp "..tostring(h and cf:PointToObjectSpace(h.Position)))end
local inside=cf*Ca.mark(module("Rooms"),"box3")put((inside*CFrame.new(-2.4,3.1,2.6)).Position)live_(.4)ok(K.inside==k,"not inside")ok(K.take.Enabled and K.gui.Enabled,"nothing to lift")report("CARGO170 before",K.take.ObjectText,K.gui.Card.Low.Text,K.gui.Card.Time.Text)
ok(S.take(me,i,3)==true,"did not lift")live_(.5)ok(e.boxes[3]=="-"and k.box[3]==nil and ch:FindFirstChild("BurglarSafe")~=nil and player:GetAttribute("Carry")=="crate","not in his arms")local m=ch:FindFirstChild("BurglarSafe")if m then local p=hrp.CFrame:PointToObjectSpace(m:GetPivot().Position)report("CARGO170 in the arms",tostring(p),#m:GetDescendants())end ok(S.take(me,i,4)==nil,"two at once")H.carAt[me]=V(car.X,0,car.Z)ok(not T.trunk(me),"into the boot from afar")
place({x=car.X,y=.3,z=car.Z,yaw=yaw})v.speed=0 live_(.2)local tail=(rig.body.PrimaryPart.CFrame*CFrame.new(0,3.2,rig.skin.meta.dims.rear+4)).Position report("CARGO170 car",tostring(rig.body.PrimaryPart.Position-V(X,0,0)),v.x-X)put(tail)live_(.5)report("CARGO170 asks",tostring(G.burglar.hand),tostring(G.burglar.bag),"v",v.x-X,v.z,v.y,"he",tostring(hrp.Position-V(X,0,0)),player:GetAttribute("OnFoot"),tostring(G.boot.on),G.burglar.boot.Enabled)ok(G.burglar.boot.Enabled,"the boot does not ask")local r_=TR()report("CARGO170 trunk",tostring(r_),"car",tostring(H.carAt[me]),"he",tostring(hrp.Position),"NoCar",tostring(player:GetAttribute("NoCar")),"hand",T.loot[me]and T.loot[me].hand,"fence near")ok(r_==true,"not into the boot")live_(.5)ok(G.boot.on~=nil,"no look out of the boot")
if G.boot.on then local q=G.boot.on local cam=workspace.CurrentCamera local low=q.base:PointToObjectSpace(cam.CFrame.Position)report("CARGO170 boot: eye",tostring(low),"things",#q.things,"double",q.man~=nil,"hidden",#q.hidden,"fov",cam.FieldOfView)ok(math.abs(low.X)<2.9 and math.abs(low.Z)<2.4 and low.Y<2.2,"the eye is not in the boot")ok(#q.things==1 and q.man~=nil and#q.hidden>20,"the boot is empty")ok(rig.body.PrimaryPart.LocalTransparencyModifier==1,"the car stands in the way")ok(till(function()return G.boot.on==nil end,4),"the boot does not shut")live_(.2)ok(G.photoOn==nil and G.scene==nil and rig.body.PrimaryPart.LocalTransparencyModifier==0 and workspace:FindFirstChild("NYDBootScene")==nil,"something was left")end
ok(T.loot[me]and T.loot[me].boot and#T.loot[me].boot==1 and not T.loot[me].hand and player:GetAttribute("Carry")==nil and ch:FindFirstChild("BurglarSafe")==nil,"the crate")ok(G.burglar.boot_==1 and G.burglar.inside>0,"the device does not know")
T.loot[me].items={{"ЧАСЫ",1000}}T.loot[me].sum=1000 T.sack(me)live_(.2)ok(ch:FindFirstChild("LootBag")~=nil,"no bag on his back")ok(TR()==true and#T.loot[me].items==0 and ch:FindFirstChild("LootBag")==nil,"the bag")till(function()return G.boot.on==nil end,4)for _=1,6 do T.carry(me,"tv","ТЕЛЕВИЗОР",900)TR()end live_(2.6)ok(#T.loot[me].boot==8,"boot "..#T.loot[me].boot)T.carry(me,"tv","ТЕЛЕВИЗОР",900)ok(not TR()and T.loot[me].hand==900,"the ninth")T.loot[me].hand=nil T.gear(me,false)player:SetAttribute("Carry",nil)
put((cf*CFrame.new(0,8,-20)).Position)live_(.6)e.back=S.clock()-1 S.tick(S.clock())live_(.5)ok(e.st=="off"and(player:GetAttribute("Wanted")or 0)>=2,"the driver said nothing "..tostring(player:GetAttribute("Wanted")))report("CARGO170 driver",K.gui.Card.Time.Text,type(k.man))ok(K.errors==0,"errors "..tostring(K.last))player:SetAttribute("Wanted",0)
local _,inside_,safe_=T.boot(T.loot[me])local c1=pr.cash local paid=T.sell(me,S.clock())live_(.3)report("CARGO170 sold",paid,"inside",inside_,safe_,"cash",pr.cash-c1)ok(paid and paid>inside_*.5 and pr.cash>c1 and T.loot[me]==nil and G.burglar.boot_==0,"the sale")put((cf*CFrame.new(0,4,900)).Position)H.carAt[me]=(cf*CFrame.new(0,0,900)).Position live_(.3)e.till=S.clock()-1 S.tick(S.clock())live_(.5)ok(e.st=="none","the truck stays for ever")ok(till(function()return k.m==nil end,6),"its picture stays")
for j=1,5 do local a,b,c=K.sign(j)ok(a and b and c,"no sign "..j)end pr.cash=cash0 player:SetAttribute("Wanted",stars0 or 0)player:SetAttribute("OnFoot",false)street.on=false report(#bad==0 and "CARGO170 PASS"or "CARGO170 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798772461
