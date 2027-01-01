local PART={start=true,boutiqueconfirm64=true,boutiquewatches=true,boutiques87=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("MVWrSVfdpg)uFvP+PA'7(ha$.Ex&EAE2_ip$y.T?f5K9mC)Jcr7}7HJ!^cc!tT4:*<NE8(X_TvMA(YW/)tyXn=lg=LN<oZvcj~eD3'&9UL3Br_,^lKUqRYu__C<MJk0taWTz8%r0;gD(Zd+wqX#y]?`e1T]^<G]07jxstF!p`DF12eOiH6gLKJyr5BH:20~O3J#hT{1<-}F6#{-DP0q~PA8lefHj[@jBn1XwtIX}j	`DOccx:#Jyk9BWi+,&u(6CmWJk]	ApV^Z819) U6AW+|@XS`.7=H&'.QW3GlVa$H}B}6|ov,#~w/0D qcYUHV{$+;Pk9x,N%VW/=LO0qW<mXTrVxKJ];*WXaJ DLkmFJK&XEL~Z2uo_vX3e!(wiy=#O}C|9c#A!m$gS6@#Mcx:S5@US4oR-do8%wDEHHow8mw`GX(b8dAq]pci,6|o$H=WDOte@O5#{%21.f&>Y>s7t*fLQ4.8	hy*rSYt]Y?=v)/x	Vbwq/~E>*lY-QpAYaO67[_@HD&)-#|6)&`~1?4J_o&9hRexS)|Q6j:w>f+0Eb9q&D4jq>>W:Q1ACVJj[BK:&A<LbY60y+FN pfx@gX%Hb5[e<tUFY1=.[)vh,q)EVV:Q?f%_mH')RdW)DPb}(w3^EI1fXl{uDa4^9qd+OellVCz [IYi+C[CM`pdJ[1eFd~F</u`F)Ujl@@/tkz7}$pfE:r/2QRjV#2H v	7^F6zvN|w]0]~?5}#HWOE,%H*Aj<2zKB#E2<]M&a.eN:fPV1ON7vrcQ2wVKW([b^Wb{},l&_{!:3y[PeG>eW&7<<	dQ5^T<M_ZPYl[@W,%&0E]RRx.k.W}		G8)f*+=5x|'Gn0aJxi&cW_WY<Zy?G![X'RB4(yRcS	+bH	r7QJKnC=O>mUbx?l(L,H[zGG$7?M FD!bYJNQ:f[@66!mEJ1mU:*Uc@%X+, s3G]GrUKXb#70#q.7j/SZ}J{$Y)[%g!L/obIO..}K0)B,0X 6_9*XcFWA|;zq9s}GMBM!!>AUZ7:wx&Q}pLk`2]'9RH=,_/PzYaQjPh3]#%YE		An!Jy=K	su 57AQpQO%CZQ?Rlp<gCvt<dQ=RY3pb&7KC?m2#)6YYBbX3>n@2L	3hNC06@x?[V :h/QZa#HrPt(E*LA nS~^,)$h[HWr*5rMo<ZWY'45H]^-uX*RsB,Mg)R4k~~lZ=&l`_EBUDR<0F>AC47Qyz)y0[6GStZGvH7t98C~Dl%xo-mSEa9Zcp[`A#jyKR2<dsI8?cZRo'_ERua@U_{dU*/^^Wq8U9@L,6aoJpHF(:Y%)d&Yh``1Z`qr~:2Ee)k7b*S YAVq>(k3<@YfV!Vs@wbY)xm@*aUKQit@mzOT7:$Wdsi?CH4Hm:`v:TjZv)	W7K&;PAWKojl;gA@6HpjQ9V%F3F/z#>V%8H{f	MWS'H+F9L&ZSm~M$^}4d?Z	53-^Z2=,N'jT4loYK }[ 3X!WSs`sv1LMIW9zv#YXIJXg3&gEpwDFy(::]+0ONwfE&x8MXv?B%%&e.laT&>O_!^nZ'	XRKR0#,$/:MVe@iCb}]@iVK9/KKFNLRz=n0 3%NS+jda/}Y21k4[:rBV3%]u1[9*!CIu U_j/dKYc.kVSc;ZEs_|NVC),e#-.q!!~T|#-ep<6llckN[raOMc9b6b69e^68Y[l']mJfDYDUNY;VBl}jQ#2PisIEC_b:=W`E@q<8!|1-VRnwavb;ojIZ CXs#Z'5,I?8E_1Zh|X2|pYn_L9:_7	%D!{h,Y$I w],K_	jY;I?	BmVI-d.'c!o{;3p|BhcBTSDS;g[;PrQrZXbw+T`+eL.e;L(ZNJ^tm.%7R. mrA4o_]G@&B5xS=~nH`JHjY.)NiL+fMX/S&<	YZNZ`*yXU8id*)To/|X-RiH@FbKzUIE=P6@u3S5t%P_i@mNReO$gu(XOYu^H**,0xz{SS<k}Jp00{+9Qmde]#	=PF90E*O$T39h'@JZ8uH<Q)x)$-)t+XU/$d|#7TsJTt!=w Uc=+8> i&*?~=fLGL:Gn)(WWgd9@ELahn6Sph)h0/C(!>qzh#+c]h?4;AlsB@e`M%A~,gvJ54x~r@`FoRwl/cD/!	+Ajf@ V~,>mUOA7>+deJ_X_f#V.kh8SM>N	/>A.~qR{i@=0b#wS;8BPl9GvzR-1dYB{tjZ	H	,H~#K&Sj~xodxE&S_d	%)qR	TAOM,Ui4<Cc};	VEH6a5Ss #,f3o.O+2GS]Y3.5lh&_Iee(nsIUO,ADh-CB5B!<IZr!&QEh:^M6ejs.F2,WA3AiC2kN`p.%f{?Q%L%!PKE{mUw[ HvJ(?'-x'G-D:N~NQg]_) ^UCS@Qcql1_wdf=7V8(chM7YU:mbfc#E48NV=*T5[O~sV@k0RXjr>p?<{/>G8`]rrnl}z{EyJmTrEm0t7! %d5J;BXW.Aj,c'm{?n3We7>>Q1 *.I*AN(-_wX*ISZL5Mpb9gbhfs	TYlx-J'l=m{+1V.RT'#^~r>cf%CX_-Q#@b+[#q	y}6S<XqO^KRcc$nK;DXrGag<~N5*t8&xEpeTQYwnbs<bh8Z3	UPb'bH n?>A//#L?S'3~mR_Xu7!EshC|6gYF^/4Hi:F'D$Y5lmAwXp8Fp!?):p7d-,F+d	$5.S_@8kCd<o{X)1|O>{/7^oeosc,6{TWPYL3cEH;N]K0l;zi`VjJptaC-3Hg*EPpk.kIxr*<HCl]]R797(g':4=	6)	?kG3Nd{p.KGyWAeL:L`BK/+d|-0T$#{A^x-J:ycPOs0b$LV{0m0*Bi3|+A'_`LiAgJ#2{?axhEYYSw..|,P^@PjZq%f7RC1f>!d~|c1	%*>wyT`4C12JV36YZX|A`Yg_s[s:3O{^eB23yW=:Y28dPrWClHVP+OcBN/#lghKe>!+IX].7:`_Kgar`7T8Ced1*@#}(-a6K,Ow=!^@o|W#UO>XfK;t1a2pWpTQ-;pytL6s8mO?/i$jDPBAst+{B;4 X,NZ5tsw90_r(zV[s)$[!TF~%U-&5gr[=30#4oi1!''Bhl~6|mZTT-d!j@?I9-&/Hq0{ <_d:kB;O=9->R Z0FI!<BQR4!w/vHw+_4.9HRdM	|7sP(3/R./$dn/6	>VqZy'1P=%c<LYDls9uD[gh)ysC;K 09|lSF3l)v 2*0wV8_P<X9b>g'J.NYa86!u[*D04Q~7?cd9	k];B(-i6 U)y|yR -?,s)0&E6,NnP/m*4MmejuRTk2aAf#mFW;xp5Hu54R&z4[Kis^&!#,5xUe3?8dP{mI&#04zEoO<,s(fgUsEGyfP 'Qsap}Cm#@3fV(!.S.3*(@Sf:M	t6w`a.aW4@T4@vhf!14Vb-An|b	 /N-U=9/i9v*{t4BhQ~sy2KW1[[2%?p='6V)T	#0(dGEPoBm6	C'0HDfQ..N^ AB^BX^{T/:13([^KzP*?VY*HaT2/GyEJZHOAv@Ee0anr/05K|]#=4fd([ugX;Y4>+a{$(XWS1Q#4x6RU8;Hn8WiKxP{vZ5g/7+0o1X^J[*	=Wi0RU)4/9r`>=$n_a]$9fDt38g4!Sms-Ws}BC>f'.?W+|mB9uTO5XF6`jOK9/vN>PArV(xDMFHYMuCPVw|WPX)Mgp}6)k/TJO!5/1;Uo4$plNH`f.?sLU3P]NFZ<%p}igAz/i1!hFiQTJDFSqPSh35toxTq<]oBd$KKQX4S_.!M!=:4C+NOP|SK#Z~AqLIk @rpr~#k~[1TLg##o rie8v[X;d,QU8{y;+_gGg.N4 nhZ5'@OQ16Tqd{&:kveJG7*6!MJHl_}mW8'd!-Ge3&GTBn*~1IcI3pfz[33Pq:RNpNbw_~r,B,g<L^Y0xQ!m(&veKYDj<ah[	6avvK+fu>~Q R~7(y?4?^!vr,H/X9H_KK3[5I_i7AXu$Ym9e&P}+EQB}rz|bs+n23TY9$j1Am7$'$X,+DpA.W)i>1|['|>1m)PptF&8_pTg9XVV[cVWgeR`Tgo#$B=9W,9OTO2-z<@M ]5vD~9vGs<rh~cpabp zxnd@ax,UrL;oLlU~!u8s~QwN>2Fa9&^VTD~c4f+Y%w8!- !#S+SJT'M-$t-22V5[Saga%mH01?>N-y,e%tvb]DSrmvO*D6d;a3mZvmrHRHByS`.R^Jv8@m%A@MB/KQ^oz03y~@aTZbr[JMZGF9WcG&,Q	fF!L|MDan[k%mWEz{P2nU'`mBS]Zrq>P0CAdl9Sjjs cH_O,L:_)7~YgWOV/5-;1xsWG~0d5	WQgL!Wg9Tc3*%ubVwri|N37p%wHp.40I(kG#C9.`+/&5*fZFE0C_WLbkIR_48O:/hrb>^-9L&N]I7IJD9,#+/m`M39v{xoV}%Ed5^P3w+1	a*RYDT0+wK|{K}Ql|	{SQ_@{ug'driDJc:/k~TE_UWw?>;%v@9wnvWa.Z}h 5qI]*T}}ZwD7ud;ey;7RW#u3L9L1vU_<	$6[WT^Kfel@F1Mp*v>%hlk93A~T2#*d&Zb%6y$dd[]HwGr35_<a+B=qHSo8U$dTwZ`4>(|Ob7X#:u*@{2Lav2vhV{iewQ7Lewd	8?TUs9rAI6}.rq58&(,J70AHJOMrFSJEa=`io=^)%(|:njO)a*]zS`GsQ2gYCspI:yEgL->%Df0C*+FT(J#%h6^s:E gNCV[,!B$:vb5,4SMqE8fwO=c_nD^5?eR<DeN&<6UTQ&/FggC34Jg+Yruow|ySjP0,L|J:4~4Mv.3 .R!<eNG,)lw)-MJq.h$EeS.x%<J'K#	8*do$D		6;YjqG!`{Bc5zG@Dd``1C4?5X83lFMm[~8}C.N}s/C#bKWkJyku'Dq<^X</lJIPo6O-mj?s<mT0(.zbx;(/R{?>FYx'*:%-c>t%NAhoNz0Un=Ny3G6`1/rW!v	Mn:8S	DA0]<1fA&]<.&YM xybv:)b'!O.&N?LwmluIM;l2E&yMXbI55'::~ow{VxS&bD]LVRnL}@SP0q![}W+kp7fS-A7$/s@P'QvQ{)7aHF+@~06/).JVr;5[4EuuY~U/gTr){tSJu>xS!GqG[xg`,Cs	]]>Mfr>cSxG#&6G|Pu<gYhqZ]FC;Z33X@j~e7WBXB>E/>PIe	My !*9Q?|7fGFEj+JjuKi	9OZ1>T#AIlrbZpYsF:NKVNn.f&AYdgd|3RO7Y-eg=C:``uka54qg}p |Bp`-]yMXH39wOYIjIA<37:_Ii. h_uCXT_ov8n9vH8^9px  VMu{YeXQfZ	a;/E8XREpXr|R;@A+1kxOa`$z@R$G.)nB*/9}&S-!X%b$Z+TE:c)cu_`G|!m4>Rh?|OD])rx/$.:VV:C1NA[0-`/{1Y9%DDnFf]x[d3k*QdmA(]*^}=K7H*10.#FX?P<}z4@i/,1'7$N}NbQdS1}97TH*9%KL&es-tDPE-&W$=ZHef6%ac g';x>sIT'E;,FSaG:|PwtlEC*Q.L}L8@ic2IVm)2UliS_8u$N&c#3YFzQ% [19kQCDwiiE/j,f{u;|ZFH}Ioh0]P$sj5	.EVB7YHe|],NP!Q=tnOTMof?%,#@#MchwS-M7'n`4;n):J;t/Oz!zh` YC0}q-$%{A1EvjRA$NHzhI<=Kg-In`HgzpcJH%;O#b}3]8eul]MRgSagd,AqW# ;MH9~WgM)jFo-I%I}4};keg5Kd!bip6I|76,Q|z6C1O#?Yn)5@J*.4K=2@|48-Yv]r.MY~S}Tk1{)tBjc>%}%e4}6qC94IYTJDE?J.Cp2V|w$t>=K=TD|>m>OoGLU~{K?v&U('fb0E|0H_B2w(A/l`;@4`0D9|hrcg^y^Kyz>ww{ ~jZ})Do$JvA(;+M3>r5c+hZ7m0RSi'c_YHw%Fh2l@e@FD5b(#_(<lktm='.~ N(my^;mHd-89cJ)vSSU$]jkMP:`gHy('-B}(x2mja})jHd#e5.?24J)r+_3'zW`mxW*sc|mT+j6Hv*O3?F=6m'&Xdc17jIJ;[=sSR`,JI{|0A5XPS+8B8W-Y	` O.(RQR)M]1d|?:W-yr)8y<(e_`}I-EbjXChh:XjH)+z@SH<PiOX@;K-tsLIK)7uQc!Y#(m#GaRBu|bU:I=iiAX'VB<_}Qb<Gm!LHL 4dX	o1shCBQB&UXaQ9V(#/:1/M~)9>[F`.{jpTuUV+>l[fWM	E9lMqAOFp}$$Fh9X81]A`wJI<f, PZ7suXgKw+Hr(!K_V)*}0$0IrK{CI*9W7V38s_KLDKLGt]}A4M4?$ZacuG``|caC)@FF5&pw.T=ihIkOIv/6&<OTr53<[ACC6qJA'D.L@.?gd`U>^-mV=F2(b.mw k9kFg/<6|3~A}qH` n(HS%n v_QAq6[uZiH.=SPTwn]41p7	=@r#jc?-4K9niMo9S*?_-&s-5i5+%LC>DNS[ VSG]]EJp9>!?c4CHu4>(W@=Xi=B=0xvTG(A6:y'6}`247W!E	)GOX@,X/H0YYcn5(#S[g;cx`wb;u>_IurYBP0}(b)ZxB:N1?LhQ`[7/cHUIkf-j1IssQX(gc-2xa;pI'I7cHovYHq_OTB%CsEFCL`=x0!1)G>q	{EI,9	5'E{#WPMiPD mt?'1{~dPLvw/L4wdvj	0wi8	MD!$gaAE rW7RU8SvbNb sG_WJoV4lV1x^|W>&XV2WCz|p1(-Y^B]Hg8G~Hj,AC?W*YVdD;UDJP%X.BQ3H$)I8~b'yg23< =uo5X1bLL7E/,Ge.RyDV.Vo1x;2r*byAW-X}nUd]E[{8'YQBIIdR>z(L@%~L8C+J	vD`ALS5/fL:q~n2$Ai>QJzj=2 dSe<~dFaAHD$s6S=r[aLs0Rv''vPF-e(td[R$'p,7M6gQ		@?Jp:#Eq9w2`~i;vq!yWzK<=1XJ3!qti=bm*Owo(ydw3V3-U	[(`6O,LWHrp)-x`O] W EbJu07+^?l&:(^8Chm5MhD=!D|MmWv7F5C]PC;8!lA0yF*[_SDbU63jZrFgJ0zWz^';,zzA{hfxVJ4@xVY`3R!XLdrd`V,4!u_Zbr|^S0XZ}{%.&wyKO`tyfQ>Lj&rd1>C.'<s:s%1*$_|0B_+I$#AWM?LFmg$1.j	G9I[&c=z6!H~1Oyn	d8&5B;'`K&B1x1vvig1Vs?7H&.{bZ1>w-1z1&p*kvb^%ZQ0FWp7~^l9@[v:Mml=IJ{/s9H?3:r=UMN70Ca^3^U1oz%O![gT-Ju@XVH	Wd4x3QCcS[L%^g'3672IBU!0.?=CD+haM <K7^w'FI6z_IGb[w/7As*_CO` feL#P@udMk4w~!.p5Z3U~Q++q ~y~yYd_`w7D&#IHB#o,N~Za9Q9	.HcTMm[TQ,_kO3nsR]F?fAEIHA&:iLm,yE7?_?L4@M<0V#>#ZB&Q@tNw&FNwwt5/,``kI)l gN&_wM&]%@&Tt	~r,'pG3p/|~$P:j`^m<Yrk,A%09*wDz,)o(tL+}cTHgbAiF!bx2Q'EOcYE5'Cb49^C<?mB5s<bUOA/JLR2SVlXBC<EA#9A:]fWFv.Fe7T)B#J7nwB]cIrzV6vn6tqX-<G1MeT3!des=rjYGz/rG'>p-5~GGyLBt7]i|V6n.aB{s8KZ8FcDc(=,+	lp}lrUad#fHJ$Qb_1bomg +qs+{B3:.%4QDFw:%#Y{d,L[xl/<KBqAF(CBHQ5BBKlGF#&e}&bK61X&*-61ch-g<oH<Y5P,=z@^N/rq+k4d0^f<lwt9#~nG>F.rB!N;?<O:K8u+&0uF:.vRU#GPe{.	N+ccj}A>ghgscW!VRF_9v;;{]Vm>9A:+26S44EQ q>bF2J4$,Z0/(nDIQ:!IvL~P 0!&O`MhO'pb:pRZRA=~Tv(Kp.*Kv(+YbB<K>}AB@O09PAgTTIf^0OtCyHls>']'/fA]$$1Nyd@y<Iz* $zT`G7^#n/@)|d	4w>,2(.7FeM#o9zpTBuTf{@19)Qy_N;s =(WXHtdH;/LVXt>nA+Y~]c,FKH4WIuW@{+.VyS 2La>~3>Y9C(-12eF3~EXUd2W{A'xfA|AV+kdg~,o~M[y^>_TD&Rm>kb*OMHLi$xwUuv@..sO	U%o7M,k3Aj'YIw8{(lZ<j?uB'_5~sEC/[!gMGg~-O^_:MWx^D!g 2F*o7_(e._!'R?)=0<^o)b[Y0.QR{#J]307)3v%3,1()xx	2kfA@uZwy:~QIJO9v	zR26OaPx;ds4A|o^vO_8D(F?G0<W&5;_6EB0#32@	c#q'A*:M!Z;P	>its5:e{I>!mrZA>xMYAKZ}/T5fKX'H94W>>-mB*H	Oan0`OBT)I]1<(J=O5]=o6peB+0ccbe+}tM`%>|V5$5!)s5Px9(hd=FER	Z/PJNqB:!WA{Ngs dZN{y(&(-[~%=pI%F5w*dacI3^++cCogWqh2HSkvez!ThNWpz'lt{,Y,`$KsYc^'}&4E.lxnvQ.D>]9!9$awP*B$5fZ4+U@JXU(eP=6fPktvC-7BB7)AWL(3+w#&)g'#z.//{2''<:(j/qQQRQi,a_k|dAQ7Aj%VW*FeEnLIe*]@n.MbNxx;*cQtKlDYj$J?CGpGcp{7L+$Ky.4kuW$4Dp_ov{xyXIeQ[Sk3EvV$%T:SipC=Bg+|	>RH,(wR%Y^ZEE*s,%*A8eH!Sz>>YA-'x5`Q 6unOZW~Q_}z+?(<3+,=]AVVsC638?_9!&W`.QFmGvee$m6WK%c1H*hLl9xXbDkk_6wOAon%;dT(_)8&nu<ciQ?{%1q'jG^#FO(%E>x<34OPt.{2i3Pf:I% X7_*!A/UVhxZO#?OG[M@VM:RX%Rs7H}Z@X[&!VjtfS^'_gDHCfWr*o,;)	;.MX-[8 b|[W(8?KC&-	pBz/= $(Gfqr;O#&qBx'5dO n&5Ujm[7IR5(X-ag2o[/`j+PCmO+wcgOb.aA?/ ./8&cO9wBAH#FQKsOc(wm>}^d_~#a,LH/B	[d?UBC[:3Ze(J_8T<uLCh7`AAHK8F}. h$5UfU:;K![&eQL=m+p38#:P`!%L{L1zG*oY|ZV[N?cDyU+)jhO8WIs9~UnwSNw%.5?T4jqX	[Mz>oH&Qn{xaT5q6!BrGyfV0j;BA8cc=JNOzZUauK3fOTpBSeFuVa2pQ7 WS~kjrt[f_$X*F#`XY,U[:GXNyTFB/z'MNa/S4'5?HCb$@KJ~su?uNW',|W>){~?0ccy#)KA(FtQ>qhn4KMSTmQ&8>~ /s<1$RIn:'*nJ`!(^D=Z)z4@28eBd+?%*ByE*	&9Vg9mtX,pM	sE!W;,^ M$Gy8>Dh=2,	fx==F--^M99*G^1gD-mI	F:?7MUDo,OE|c#CE},h!P1;8_uMGXOSu@=x$=,*=rL6*Wjh2;AH{@&@wHD1}D+_',cJm%Cp8n K,Q#_sQR[)yE@tRcHz)gzoJ_vRz0A_:<z	5oKdUn)^tD-=d={{Yy@p%3Y9@}=`;B~IZKT`494Y_$`O<'s>`}zBm#}$j`4+EHIwF!rmSP'CPCY;dS]eQrD,Ur>#9P]e*EE>Nv&#`0PM	H<%* s9OOiMe@TeJpIId`@me9`CWPXr97UB!:3[=Q5`/S!aYKafUds,}YL;~SuIU<W~*,sPRrdD:VxMx!gMC5*DmYr9(,v`GN|u!aP1zvZtOo,l9xH?VG<~Ez5]JVLGnEWwl6;	Vb!d32Ot]n[O.Pl+vzK2vkCa.,1J]dtJv7@mcI7'MKA:#GKRP9:uIw+UolZcvPybEz?;4)b.|&x HC_a;P&&9qlkpwC8 B|TE*'b*7M8CZcR6kJf341]P/RuN	R`J?M~I=Uv-iq>bD3Z&*#~-B~z})c.8(@D1.a^9Y>Ohlo)<<>-Fk<)*W_cSUN]6p1z2^T,?+?{eCvl>z9x8%;ZW*_2K2x`Kfo,,-Pi{d<GQepq`1V+QxH3;l,G^3JLl~Z#WOj--<8GKF(9|a	l>5BA*2ZF]6F]J&F^hh!k@PSVWljD5b?)9RQ5B1ZU[h-9}f;}4]B4?fN0otTQd*H;X0A/XN	Vps^.W9S0E%Ht7w}rT>,Hdf~_)tDjVhXa<)B4:$Chb5O<]l1U}0Bg:,dZhRxDQh]}_DmoTj# ?h$>H?/#{%p1z2a6S(Kk:a2pERNvWZ;TwfCr`F{fg	a-x6lrTRU1	:$]Th|:C77WCN}Pq3+V/{?;y}	MiyUXzg5{0G$H#&H<UQd.I#&J]t@~Nm~GE,8w&>>o/J%|5^d;|}0?J!n~u[zYu?<!a(OhBFW[F [NBTTTs:q|&wB6VkK8i[+&`t]GQfV{%TJ4KLT+wrOni8-QLMB7zOB ` /ipG2ap2c-zvsCZ_NsA`Rk?/)&W	;j(_-p<VU]n,gNG`0(!fLW'-LE#[m,5:Co&k(>	#ijTcbxz8-F]QX^KnIS?#=U^E=iR]Ps,=>'T$f'0Dx0fH;7YXcoB_%65[69ODy:#]C.<pGf!|dxW	>V@?(F#Q[iHT5/@3(UJg,	F hA&/j[#j1aL=3URd)su6Y@bBnso`co&EI_*=NPJ	bI-,-tB$#jCDo4N4jjzkV}bq`1 Rx/tn%/JU^Jcek%)7DyQ>G7Uw#V)zA2AxRyhP%W>nP9{e6os$9b53Y$(::B!y8,_BQP`P#&nz9F'tZLoe48K[=xTOngl@FZS$44W%'?!Qkg&bA_::/2zz_&`q48+xF@&W^H6CbbXd:XF$CXv{j;DHZ/!uWjKer}~9k08q5g<s$mNJS&Zt6N,8[ cvxd}hd9<szk3+-I=??.$0hhf[@6-HJCh(?QI':/`~PutNLJ,ovXdEBvQxb#AQdZ]8]qs?c.+^*gfrJS+E|y+gF&+(LumY_,=r^#n nK7{V<&x]{RvkbDWKpkO]hT7]Z!fbDE>sJ#`qQ>~z)0P|PkU#o4)u^-oe{X^7]Q1jbYRukYI.2Cf|?YUW5#T=C-dL(9W;f@zuvY|d5	>a'c8WQYk/C_OWk9ZCTSuzn/74@3X%[46x7*B}<$gAevlHiAhQ(jf%u%x8E:4PxD+T9#h(.etr<i@-=U9Fu.#)a#Pv6	y) m(r'E&aVY:QIaNJU<[O y*>Aj?RD*f!ers2WF9 E)RsPBEV%WC-4@nXD%>ZyWTY$^SQ]fu$OCD4!t90>5_E+:e01P#$t6M%%RlS_]sv+ZE,VLP%$+<uiZ#jgOZ10U$b vQ.t1>qGkZ#'^~Fgj~MZZMr1=4j]Zo>1_'4bC`u1`w].$1']%P].%x}*3FtE]4F,+exOJRFJjchkQ2M.ttS{|1vsn(aUBg^Av:0v[GOV$+~Tr5}8hmjP11B?BwSonNr`GCqi$pj0/^{k;|Kq/yZv5No(l)1+?8o/X2~WG}K!_?] .8#`gl<Izw]uV``cLg5E9+b7Mp]LuM{o8H|UCnrR~KB?V-O+	W'B L-C~{wg/-4CC>$cqw}+`94?Ao!]-H`Kt]R:%ir$B*B48~5}gqGt,QGs)7(&Q<PNRVln1C{n51D)}H2^8tusIVo2^aO).uMRkBXMNG6XPx9N-]-TF-F5q]DL]eu3*T&#FPB#Omk&.$<O*-%[{B6$~AlUL#EZxm,y:y(A&+#W# S_A./1X0v08GyNDSjFZJ}}?eZ'q^@#hqG$[E9==PTZ75e<][*:6xOU7aWg0biA~]5tjMp2*hSpBYXe!Q4'3qoP5!I$94D'/Q}#ku,,YjXdp0$8xbe28@y%>)F-5@H0$54TPZKi/RN8A:l*T(}s*`tiI>cy8^;}`-:cQMJ^J zwOJj*9L/|Zh21mA7	]X-A0|5L^NyUts<CV]C]+c(_GAaL`2H,W9nEI&Od	#`FP7F8E]Wpg	 S}Sjaj1	ul9+.RK7N;{EZ4|0f$Qw-o2g^^UB}Tc0s`Fdm5?gR#<Ab+;aFN@Q>@bW[!AqDMhT;t]}#v )/3vXa^?p_n	B/0._;#=}uDX>Pd-jSeC6g|E|K*j>NL?2/${;0?M|sySoK`T	/d/==?T5KRN#Zcm|~e'SKz>:/[qIi7e#$8!)]UHf[=%C,j87J~$Z_Sf1_&.K8ob#wF3xD0-M9Tj|A)?T=&LVizazb&*{M~#0vhh>a4Htj/c441;;5PF`Wz-F{ED`<Yzu1|0ZJ0G#VeJ2f~vrAS1|*ZJ8FJ#w>P ?-Z{k}uab]au2Loj<+#O=z(xX^WH2]@Oir&QCO@VS8w/uu4}Db4EQoH).fS@YbAW__AX%)Bb6]i8oR0G4WobDv1fs	Q,sV(# ghiRSl#bC40%$<?z=J#F[*{ZLeE($ug_ YI4Pq(AW5BI]eYCd[IBT$K{(#JXf;B^SjJZe/Drb>noFN}c#vE%MEgQ9uKb0q8bFTA6+K2h:a9Ap>0*8}ba@aA[TT%10P_L*{8K#Tb,B`U^&m$m?%J*v)p,Rw*]H_eiU- ua*~X7]4L[=`94<	^=]V;tc3m9:0ES'EEe)}IR#fyAd*i;@goBD:PMie[Vx%>gA2]k~YR		4t4ND.xa<;)+8;ryQi'}]zG-_,S#0>s8LQQ#9O+# <L+NL2CF?MZ04AXDhX~tj43t-S9Z'k_O&{=F=a ;6r[49>6!auDL#KcYCA8dER!}ae%,^	rip7__x+z,IMpC'?0!Z8%w[,L>dVUD9*.%	&Cfshv3xZ:6/*m6HA*=RAi BdsTa2QB%/4&^KUw,FW5Y.OUmXN]!FC_.DJn G#EHTk$) @_I[U7%z|W,M)sjPN+?bupjhkj5vZpwxmP)	)ds)pO*iZTt6B!r*iG_'O;o!XF	8_N&5Cx@f?H=r?W@AMI>,,mbVhuT	L@O>_8wuW9|Ech@<N%AYo<>tX*vP49CWz=-->+'d0G@	9X	D}y':A`5>3bL+(93!`,S=-*G8[lE.e.-	{Q2?:VW~=^3qC@SrM<#?ZF)&f6	'+?N*,$hyw7`l5HR{@LmJ|_VkSnVw!0_VN&t<`C~dtw2,SP=D#POR3F8YoP:08<Xn,:c|u#j9],dr:}BU]Wg8Nu(i$xUTX&(!QQ_hQ['{bqyBayU/8uMqw,cLny5=xl2R7(8 ukB!:tHh7PST=#2vBkfiwYFv@M[N.;IyF8-U+CTRaul_~/PIZSoUZ%N++P?t*M2Ue0 nslW,'	jO3_/bnr^5</,.cfx	C?0J;zsu/{b:61*dD<Z1bA[V)]vAqY_k5IlRBY#mq7KG]#,[gu-E2PI/@Y`JJ$pY3wzNP1(EV-(%VDKO&&$t.j08E-%[}m{_Y^|k+9Fv#<sgTM&}7L@(JrHT@o{}H-B&e]c bX0/]W>DPk[UcU;V,TLxgP(I8Sf4i,IM%Tg2{?s-3 _Glwq!6K#V7bkai4Jf+RC?	_wx'G2_v]H)0iPe$5.y$)B5(l>whDVYF,'4zIQ*	@;vGZf{Rj%pQAN60SuM9TzSEA:<FVg4%(CtiqJ7	*O_qaQ/1+:M{zXOKG7iT{s_L{%Q_HnA<ksI-dSR9?HW;QiE	9Y.Lz|W9M6#._4qkvq%8e(	^*]DD;A=13H_P}/rTmJGg8]JWLn>Z[]cSU__Cq Jz_'J;[`{$YAC}>==83';LUkAZ&}zG)VRx?IMf?u$-fkvsWlEn;#@:	}JNc?(ZyBWGMnmr;T&:S[>wXwIDXn>uCuf(m2~XhVR#+3U[FQJ54mX,.bbYC<`.W+Ka;cJUHiJ, k)93$L-I5C[ZAEHWRMEe>#kUO7y.Y.}u'WvHhHHsPFm.&pd5=qq[p$VG:yM8~pi2CV@`'?x&:uvOk,8xY&S-/IXTN$My{ET&~tWDar]vmSX)DHz*J^5;+l15D	m8sGqv%,i'ZJw4$(45B,qXOxX^2I@>9y10>9'WV*0>Anp~mY;`dn/(GthSWS3NDG+4,U{$HjOwMQF, 3Xv@	,'Jgp6>F]yK2#5aP>oQa@`rojfYN#GxrS_~c_ 64#4H%7c~St0+>:CxMJdq)Fn@(:d*yT_By(T,Rn=}w:_QwH5S>.hVa60K Cx0>~BXjF%;,$dBk+0P8.7},'Ny+)CRR-VOKdQLbMX&@.#0H%|4cbBO-n<$$E{>@2cZ*12Zv.L/HFxm}VEd#66>o#Wr%hj!lkHr*8W`LBIpA=z>^(]H':=3Dm	y<vHNaMw^B!GwaG?W0Hd;fbP:{U.xv3B:I[8R*i_WOVT~!sA((E~m[5]s&/GA]-EODoFls|xL#Z(hW|$t#E}admf3(U>^cga.J%L0]	,Cy7?x.0b_K/bVD:2OFWNzdVV8Fk9XpChkn8;|C_6d$g~<RSB(Ns8'P;FED;NWa|P!3Jtogc$8!	)z9@O@&S!C)&7/^&9Gyt*#62gJ'YL9:G:'65c8!SC,kYDUH')=~;[!b8'N<8&hrT>jp8:vmF puv+I*$n?IDz%Z:GS$we[i0l'muDOD5p.>;7wCN;jHa.hFuH.Z)08`@p&;R4MeL$2w57A(Z`L!WOPMpIV*193H*,RN xUX.p^0(=rtf[?E^2c>BB%1L<4pe,r(sy)IZ=w ~+x-Q,B@nC:cEi!$%'6f#j2KiW([Wo_&R.`Wz8es&$?m`f>&~:<g?(g)TQ&-yl=#{%$xnuEwka,>t]d).p@DAzu0R'ajMPMxu K8++% [E*&EAN%x `$5W+PmR% vK=rl&4X8,#2dI<NUB<ReC5#$pC`yS;dV0s6L,	kYJS[&/3O59IO]dc1%?Xv@#$YT3_rXMI|_59|#[%FL=@T6Y^T<r<db=d^D4:<7g:Y:jCns*G@r|WZo	sfC7$Y[AdH,vfC/]>)EmHfYW;?5$PgBl;G]d_Y9,%;;]e{>-/aN-w$9^6<)VrsYN4P-=/0f2v$]ujAMh:33W9T</[AG<n7^08ET^Z:xIz9FVrp_DVDZLMQ]3-H^N2PY:s/YBE7]o7*>RFeCSKv;_~L(s5dnAV,wyS#15MM_O,k&G2;WIjqvLSIr>JAd&U$2TOM]b6O><@c@KFTAR|Lz`?}.!9'HN,l'S6pI/).976}YW/a1p]Eq0@R	;Soe3ZehP2{=5Y1q;+qHHW0EY&5K_s	=!@OeEDD'	bG[yx?txUxPW>D!f6n!IV1BLOG?q.#*N+R$Xba5klj>3v_Bmx;J&)C_${nd_H,;cra,,s#`T!d;vVXoDA^4p%XuQ8xT@>bS(y2j6wzj1*C=I21?na,FP`WY~x^_j]5F<lrAco%IbiPJo)+S4V~Nc9Xm'Ko)(<|]CR~KZjl:[@m:D5Wx_S&2w@6I>	]cX&YWNTLU0Guc1.l}};JKG=!O@1A	4+4}DNwO=;sn@,<_taJ9ch8V5jV*]h mn{!Qzbr_H]]I]8-$tgSr`&jyM9Y6s9hQDU&'*c;?;!9lWqG-kwOq:{ZX /qm(qXE|	hR/n4$FH|-m,3[iiv@%~s}rU>m@A+JTp~.dIr3RSF+{Y=]{55@Q+tO#5],Eh}0OW;83HxI'N4nO.*$lM6^G?`Cw&?F(oV)w_dL[IKZ^AUhv>,*Y6+pR*ngpdfjx(@UJXFDj$Kwc=:II Pgn@a,fK]W6>y<-[(LGe>?V?.2{.oR1666#<=TA,QuKtC@qU.QwzWa.2ptXx (A&4w*7KJy/Fem;?;hH$5{PQV]]<S@m `H<Or7U8>ip!5v!.!d`oucA`M@'Yz_!aQuj|nIW]dZx#]@,@401=fF</zd'IpNaE{5Y#+8B`!gLsAQhD%)!+V=E&$b%X|rs*{9L,T$DR&.?1t2j&#V&SpY!'C4#p;F;AdwHed1Ysx<,LsM.<Z)'K0](T55f!Lx,d2e(Fom!%t8X^NmBX{hxE9zT!Ndb5P1yojat6DRe[Q:%L/)$EUc_Up|46^Cnr(X`,'^.^1~=x	/qbf*Idq.4 6?ge3EIf{Sb^IDx&N0DjW&YnXx DL] 5OTyIUdt98-B;nx4&wC+,8R]j Wa) EEanJc/0%xLXdV8Yi0hB8lBEaS*?_TAwYf.KRWBA2A}QIC`2?j1ea$bgYLk7&}d2,imOWmX}x[$9*=J6vg<:eH8/z:W'c>VF3a_GLKJ(H@ZAvQyWy9,xL}L0tP%dQdb:.cY6a8Q5y%kA+L2CJI^-6/<d$Y3VcW	d~CV!Z~VX-;Q#b~$'R#8*0ZSKKvc<D<V9}Fw`%s?]&[Qv:t3A;'mOTZoda%QteP/Kj A,V(fM>LEKC.tN(Z-xMK_o7NJ	,-$_8%@Ke5C<y(4j0fw3j|K%Nz&TC#JS!+%Z<zc1+#tA:DPu/=?X==ZC2vZL4qyXb3iZ%wGOVSXRS	Y,URFgTA	LJVu+;Mnq>H3o)v..	},(es+o(KO@C|4Eb3F5n(JOgVUC2Q'Ft<6M)'` t,Cy9CMz4M?)Mu]59/1.;C,nVT#*#@2D;9Mkd6.=gfkxSHk=VspKE +LaCDW3[[?HHtYK7qH5.?_!j&HlRjU,f/n$6/{'3(Lh3'rh+_*N4z.}'8V3[v-$%ns]9rE_ 5JR&T@;2Aa3>)Z6HacTmH{ak9MjiI}!	F3sVx6MXf%J(]?L0 0 #L/=%O{`BK*:A~1AG|_.H ]!h@8/]_eb<y1YG UjJ:7ZmcjVOVYV1mm!<g#l&T@Xk1[Z:&|aX<4`G~|]-x{;aB*N8Dce^Fp$Ltge.;zX.sm AAv?>657U.HRrxJTX U`yLm,O3<6[HfEC3'BU|a59&ES!L$@(;OpHY3}VOua`c(fzK]ANq0Ab3Drv5;hc*Y~	408P|V0H' M&B]19C4(R,o=amOhITM[aau7 ATn: YGI|`C*im=K&FA09'VJMTx:9m7k%=2Et;+E?A+WY{	__o.Xi!9;eg_>0$zw*XMS^8cAKg9%<|+,{s`UA+Q{XaS}6/`O7/}a(	oB,;	|ck^`1/ycua7rVm!S7{|vX=nG(MCVZ8sa%e.LBAE:FK#P/4?d}r^:NCHID.3r]w	N+K)/IEjM#LM%	4Y=-a!C$ZcqTm6cM* ><n=l1c?culQdQ4{UW!a-F8j25ekx4j,RQmLh)Zy'rZ4yurEn+Fn$JAsF9tAm:yO]l-omo/KTtS`vKfTPUp,;BN84</}C)Er_xl/:abg4GA$Q8vbv&W[G=U37qh 7RS8o(86(3w!<B	wA*i	gn+?C]NBBcW]_$w=C!D@E b|b	+_+@jzQ9UTtHF]Bzv%OohJs -dyT	nH&n(sk7(j(;[~xKbf`xnN2_6>':YAk`cAi3?=2K6a:Aqn.4?]wZlB3^zx{E+LBk/JXM98W>S~v ;ER:K%93@K;d6j)>N1n+Y,lQ%lWd_C_We?y(5IM2_#7e*ET[w,442^>CIRkx*0Z&D=13Bw@>tD!#	Oz9`0n[Yr=bv3U{r|]qWRMMF);b;O*mxC[U!M$W!YJL<h!([@REG>/)HManT2c+YMn_YP5/TICW+D+O`mN}7zD;A?I!CM?~I<(t] ~U4O6K@W;&	>`(wdC6t6IXGZXW/)4XNo+J^KPpnlJVh/v=J5{8}2&3wE(]#LlX./8GkbpM,I9clc7IjlPMGL!(1$=jXVeB	N=jw7<]LXQsryL$Hr2YKUdyj<6b]4(!2u;i/z>`-SinR.btUcAUW{:ZUv3z:h N[Cljt.OO#(q(N$:sxC uTHsGT-Rf,OYCa4b+T	_>V*p'9uxZ;r({&BowL|	*=p@fK*^Ffk*AwZ+;JaS2S5iKQ3|+H-/ qewBA9ibL>@3x+B9$Uv,H[P]),l1K3hYs%'vO;%^k^sEqq.jb=5}xFLz/:KwvH!,`}GoVNw'E`}+G;C`j&sGhwrFq&},	+QD%!!0/H:'~F&yup,-r@By9IPB4'/=hKK;.VLC9VC!mrvSoID=.fk_e%Q+~C,0h u	Y|1)KVrR<&9xTSP~3M;K#u Dc3Q	iX.&C1^)oBY$USBJXy&pnO[7Clm@VotTlHa	nxk;XV9q6%UEkB:N-C4n=$d?,;<V2]<	6z3!>iBD[FAmQC(;0-kxIa};'^j9jrs='Buux]RrP%w)/,jS.9H+5v/Q,fK@qXIo$4	/a0UV7Mz]aJZ5*G>|Vg|YE^ud+t.`|vBh<P9my#WONd%^We5k<W6?;9VbML	@Z@Wz3%UGZ1L2GMZciBfRO]exL#)=E?J(3]]=g/fY`(H69B%kf&cj|l(3g3A@zK-HXiUEA}J$nB8wR4y92)317l^ 3oA@RMBF_Q)Q'9S:?9X3,Ze&;[Ax>voZ%n0)T8H6SEcR%elS_Cqh*eA=^/hRo![Q8VdhWVNi;jaBjD1y1:2Lv<*{B_|(F9*&f(%;G;JnJ2f7]lI4+{#k	/fVEyPVG!My)iAKt_gW[Ut_FF-@8vF-,$CJfEufR0Ta.(F@j6%~-m;}d.q,E?q#NN4*^hh3R^o&>tSV^.Q77Z$6({CZ,jvEKRIDMS.1e+7a1?)d+/d$`Im{UhAD&~Ng5+p/cmH@:XqiKV/Q}Pk+8:yj(A}07~%=$^ <bZCHk(6<|DRi[J[r3^	*iB1KZ<;N:VZ	_89=Uh_,J]]jo#F4#(YFd;j:{=ba;C1)In{cY!~([3/(Td}7ACq:P6T'VHd>1opmepj)	}^n5TUY7o+~w'WU-]?%E>}PYl7D!QPLX[H re;t]pet&u?S7&NOA!.alv2U)}[x[A[J4x(]b0_M(X9*-87w~}	xNVz:/2F#/*] ytJozo'D5'd-Vi+4ZrY6[SpXZ$3ej_?B;=bmAp-VrEYYe 6ZwExrBqlWS%Y6Lc/BrLRH.FUqR>*(Hu&B2$y8S	M$;eroU[]<Ib(0ZI&f&#EA#:6~M C>^Z5=)BVMDHFgX}g?E/OHG|p=AI/a22k(S^;pp&ga'B>A82Zu1*wcGQgP07g`W~!FQ]ZqF6'J?OetNVwR~L[	)'ctR!SG7NSH8|>EXw&UtCVVHuvV`?QLXVO&:TEF@!U{}fFQXaWH_?jOtu.G&8$+]zB+OR;p9~I7P?6uA/,&od6SM8<N5DFwT4*O][WMH1 b{-0ox3IPSR,g	N7NNCkZryvdQWcFR>_W,(d*~Ihdy^%QHn,Lfy7B:+,XPdV75i#9ZxxMr>,TBql6`	sL)#b	UNYi4<?o)Ki	}>U'vAIT5UcO?G+6}v-Hh*4	O	YfRC7ax2ba$Oix0C7^,D&bc#?z/qHbuk@.^p~Hdx?=SV<G2L{%3qD?fI6|~.=B;Z;&m{I	D#/,kqO00X{sO8*QG812Hl_A~8}F6|W-Uz{~XxHBr??X|Jx$LlH3D`W/>C:ZwZ_`F_C7Ma!3^BwFA% O5vG:/,^wj> oaSr>Ht#p0LN5i|zl_Y*FVuj;onX}ds*l]x?2s(xU(%:*X6:>-GQ#k_@;^AfyL8~L?cscW6aOrdrS3@oSbjrWW],!-RB9=8Lse=XH!qoz_8 ej]H~3w_a[S]= h_dY|]bbqn8,0S3d* iCIx;l2gd0,'WKcwK<`<xM}8>LZ5_g?T#L<51WcsC(S6-<[`Gx~G%^89'Pf <|Xybz|<ep[WvLt~V;9EFC~@|0y_~Lo7D*	;]1':82CUVLa6QU>Jc$9N&LBG'D@`8!hp6c0')_ -.7LQm)PcyT	X7XWJ;POd=A|GN	TSAp0GiZ9`#P$oS!1N&5-7_AY:S#8]l;Uc`1u3pqFMKRj.^[	[YRR=FFzE0!f`Y90A-%_an/%%_!P[[Fyrx]MT'cA6)r+J53t~kz@7qrR?^zw$yZGqP-xBmm`5a80@`%VIHA6in.],2F%;O{[8U2w	N`z<$Xp.lL<WSBF8+$vS:_y:O@*n^[j:&Y_Ez<_>*V-yGZTUUMzHYK~an$L09KQ1H{eiP5tn3!	t~`*q>$]tGXuQQVcfEV) 	k)c^hza/VfWStGe>MFaSf1wX	1gDPV/b)*[	hJC	!!E$1_H7?n.f3{iWC08NE9J2ogOju<%BPP[]Rqd<,8|J:uJ{#ph`,^K0Jkv)>p7+!cr;DCBo#;1arZ)x1o)80$Yhj-*Cx|O,CntEE6MFsQ>VosVrXTATAJ+!iuIv9pZc!t	Qa74OlryoD~C.d>VT/`vhGyJX!n9I!;f/UJaD~'X(98Y6or['-j)^VgH4nsB#GpI/6?)X&)@w:[GO[i7[;1Y54_S3InTwAB9;.=&_V@0:1I:9-AZeZ 	8/@	C@}-wg^1Ha2p`/_L9lJIT?ADz_;-y6zZ/B|^+&r(^!}@,_U*.n<cmk+Xi$J|M)R1G:oD}	N<G?63T/7FQ9HO8bPv!C48Y^G3MF1oo.]%(w`s@,FP2cW;|y8mEB w<7L7tP1!_EVaS??nA:vqiRC@4Dxu:y,.{Nv)BG 7`1^YAID8<]uB]^qlO`	USyU/BMAz#N18w 4mH%)iOA+|*V1x2Mb	%m}44kK:n&yhsJ1.HMS@#T90K;2	7I*5VV0-TC=%nR%#XT ZnSV*YLV1pAURLen}x7tp|IakP,,A7A9@v6-mA)gQQrf	BU6y|_2I#_}N2,_Tl OQnAf; [U+<uRy;=+kz.H@5y30<5,PK_E^ea[5Rtl+<?Wz-sb Hm13G^ex_*I&rdEa]C4M_H	4-op:O2v;[Yfvc_o|n4+9_79{YlcIX#2tnR(>)M*Lec]6$mFT|,<T[eP#[z[8[M%d;X}Iea1Jy)=Uvl3%iP)^n<OP&;(W>pWT'BZ_G,10xYZws?B_|_<^[&&F]Su).3-#$MFIs S@dERgH_2-McbF[Uf)HzrC8j=pMH+Tx<EG)^PoQ1yZ_)A*;5~jA!J8IIq+0!slUW0P&5M13aKvBqfJk?4CO?xWZq4:	]KKcic^n]<jwMSnZm;7&KS=:99PPy#<)}9vWzGyh!}9`  `kKWdhuN-dnEFTLO;O^E_NE=T {je_l?lD@1IZzd	 Rx3Q=3{[UNEA$0BR!9dF#lURlxk=Jq#2O*(]VzhR*;2|	!iJ}vLy+4;&Vek	[sTjYH8FxJb@S#L,4'd%CEDM>I] B}VA?<!N1ZvfM*:Pxa)QQ/6jcR5V%>;A8<<?oCRIdA8oYQ_$]X;z9N?X9Zo<^dy{j d	/:(yw9?!j@c9Wn[@qQB}<O>R!,zK@`es@{R|JV@Lte]J(Au3Ns#?Gdz,'6%R:OCJ`H.gpZ#0&~v]xIjhg*9p	hrr0DU)>1$GiCFM&$,v,*ETwe^>S]O	_HXKxH9MTG(_.G!h^M`gt-T)5!TWwO<fC&Uk3p.CSHjd%{FpU#S80_%bZak_pz=N')Gqt^DI%+jf9dT7ue(NK 9zM>z5(E[6KV<PAguz6~r7wtV7%=xJ1;Wto_UfL_N$i36X-85v;X[OA]/G[upEv0^A@	Roj>5^'/m|x$9EPsD(c`'2^7V|98'ipT.M)JZPu:esTVdF2B$Yqgu0@I|E6%39x-L=]Vj;k0q16-4l.7D0]Ut[4AuY>r/ma;Z[>NO_ju;4s1xI#>:mA3x43DM&uRe2-Z;TYkNtky-	kY,[kUIvoqc//[@2*H9XQEZ_2j- yk~k3orz_(>Hy[]*^&LFo9_*y#(0G-asTT1<G4m3&G,p`)9gm@_	t]YOgQ(q}]#I&3@=GceYp})ia1.T|agCnoPa6lF]xKODiPRZ[~{gQ,|S{@oADoS#nCr4V62k4y2.NZ,wBr5(FmWD{.=bcJ#1o+D5X6;@-uSA=B1,:*rW@</+`G_''T_?NJTaM	mq>Vd]%03s+UrC0!B#E{_$l=f!j~/|[C;3qj*WPBB;]2*4W#O:QHU#SQ|)2]br)<e,L5pJny9cQEng86YQ)JS#[|<_R%J5NcTUwOZR$5NhmZ^&he6trf({1MI[A)G]=:Tx(bVSp).f?4q<7D3,3CLWt32gn4KsPtrHhlQhf'XiL^03bN~E}<?5II%)#6!0Di:eOl<5)))J-MB1rP|s)hS~i$m8n5`_062WGd44$[L?@	Q.S`R*DwX(j AyoE|mYAu-h(CH^=##MfK@VzPl97.G,p#T^lbJ&7U[^,!fYQ]5+@}-^	4G<5Q=Whj,6!h'ZSoUwUSj|)A	z,^#;GC0_K*qu1-;E9pKn*w5RLg/J)'mi'_'yAVgu@,PE$'>w,//xru	-Y)`C];{,n@:7DM	KToz@BGlF!)k8'N?*+.Qs5CC)3q>1J0S}vxjwAe(_nU7=@X`e>I**a>@Sp6p*aPhWNffV3Fy0@]Z=@ (<i}23Abhe&lJ!vaP-#PD;y(R365/LM.ez.8HfLTFeT.w?>1LM 4LHsH@WQwW:*V0_F$q'y[LG{*]/J#UtvfSa'x_s-?/1@?D)N6	.f]>TsY>*v!o;,&%w#gp9zd rM: dfdf6ad5&$Oi*/7<#mWMz}}]^J6#AFQA<<z&6#+CBcg<n-$:G91J?'}n6$iy7% b9?Lg[SLEyM.	/'s(V>_BM%q^7ik=r'[CRc$_UXL<U}OUHJh	4biIhl!55%s38+Hz=/82GN0>nz,:0K|:X.zHo@^>C97a0d97aQ=LT:/2v1=PQqZzCP>%gH:2Vx|T&vflfb?NQ?p_`[4*lT<:0$U@^ENdqDVTEY IG>$c-~`|Lw,`5xdWeUT3%Yu:/P,&/s,MN0ZGe+M0Xh;`k$RVLA=!9c;a0!2m2.0KdYY]TAW[#x>T::%-!;umD0<u3VXmp7=&4P4E'#[m,RBr,+i1r-_,;0i0TXr=(&Gl>/0AfIj0wh|{b>0z4p60n@QO0!~VPY.^3//6ry`bWS)8F]ihXeKH	Vwe,!:l<H[JW}|5W/rnN;.cHXN'+?^`wfyf^,3%^%('PLG5_@5ko8q!@*w}A&nL|t9;@'`$Tl<,WI<FhNWvF7QJ5M8Kn.@ZW`5Yz;<RFuKR4XTa6&bPJ,T;S,?2Y9#;iBg(,&JM96	4$.6Lg=X>7JM4xq!ic&+P5UeEaqsX<-DZwTP#O)s'dKF#/xX?Rs|:1^M{bty&%VsYF9gT|i6^)j`WJHc_IRX(=#i#P2S_nVldA}	C,5whUC@Q:RI'D2KJYA3J!m-E/Kuh&']#/EYL{X;V[k%1p./;VezRHB)2*|?w9Po+p!@:yd%%YVP)19 s{1L&FfVv?	Piv&w0Mg/iJ|-sY7eYwY#Y	Hln?(/I^{A-E@C+Z,v>l$+!)tPTpOaWSf4wZb=[lkUT?`R5uIS!WedDc?Pm.`GPY249T`x=uE4LyclUT1wmeq+!EK;SAUeB)8'ukW6.E;'.x5c|H0&6OWH;]}KAHa&k-=,:7-j+8pJ4u.uW^&t	+DJ?rb,+c(4`PH>9+>=^f+/2Fmur>/A2t^<@F1P$nnJL`wfY6_'v[4U{C~%N$%eQ!,pXOcY'0E'Q) s9yX,005DWWRhb(Y(u|.S*?th>Z_l:bxKB2k=W3]0In)Lv[;g5p$<)R7HnDKzmKeF<T13Dt?@qQ)!c+YP0RAiyj4Efu8=08(p3E]J}k'l5GKQ1M![p,jaA&lWXQ_:2k-0q]FTT3 HY7{IWbz~XgifU`_yO5i<2]+4	0Ql|dmt_G;D1OK@.2zi7^=.oX[H$G;Fr/}m^cnj6yEH1VT6j+&Eq{q&Q{^vZ@p!Dc,tEXFTLLHxp]HOja*?m*jZ)$H7	CsqD/-O,Q2~J)	%H~wb3F#r@8jcQ!QG4&K>OD6Mv'9|)-b[K!|AD}>&W@Or*O$(@&%.<jXIL +Hs-VF,V=i~p:557q iU!y4H/xy%wftIDeo=XLLS5%rlF]l:-[QLuubj`^UEb-u0pXm|A?!0=?|^C)Q)vKd)%JOk~d_wXK<	>Cy,)_7cgZ&cH]6.0a(#_MxsTJ%cB4-i9>cWaKq*hXHT8:0q{bMxd6)}.Vx*.{/B_!`M#Ai<'Qf+n`A'*[T5&)Y,,Ic.4F=*(uY06ZmEiR?'RR48ZBhZ2^EQ6P&q*9|$G bnI,B0^#/@>k+l#SKJ'(@TbNI|w)Ef/z&M_nVDQv+fACX5M:;#L'+wsT%]9cV2rG6mF]Fk%5d6E_YG[u/yCV&US#AtFYv	nCs$z=,ueRWHS3dH_s5BE.%EAQWXcQ1NMK3%=T(e4$ai_o8vJm)VCZ!w)/tz|3YJ'+~C[vb^T6y.1_5Wn$GKO$gt:rM$ 1od(B8j^^*G~NS,sG9Bn7/|zG}($^;LqZS(IGBn_-'j]#0F$ !61zX^kqc7l36(mDS*c`>O{.8&H5eY90 yLG$(lwI.AMK%VWS}g)FF8y;#px#sR^;NO%Cb	5Y#&X%`|YIVvpD8s}_^j)Cf>qWoW	6J@v6iLFm8U;g&;-XQ2:vtwR7/9]j	%|.@],jrF>8AN'hOt)*$:'<M3diMEPL>~h/+f9+I$	k'.h}ha<#:)tbObbrdvj$'#ncZT]i848:UF[F+Zzm^':}3f+mtc~%D:3}E	m<Do^A;Ij$[&M9/([+2S	+B>pt_{0	i83s!(<C?Rs@%XOJb^0$m~/k)H#(mW!?,?GxxL:ZNNb~)CW4PbB/sGT)K'XMZ9S:W*9?dBstNs` u>}]ZG`RUD&oI2Bl%cs7M;9>i-(b}3U63@X==g1}!vsZ2dpR4O6vV[,#b2ldNZ|yeE-*>wDJDW*@%IrX)s-fm7xy/G-4vVYXd>9fbOXm7ag1 KVckMlsV>x)5EcvV~_b_!^,#F}Pf}y; Gr	3|rC yB {9>%l|%	0u`HIryH-COH$s3:4b6C(3G@07S]1-{,5i?	<`as1>e^eP@;K'XNQfjxyrWWK<wI@fjYBx	x+&(0|p-'?[t|.TP7]t?e#}-))Ej*>kDlw&|='x^lDF`	[9(I0sPVyB+A|Tm:ZZ'xsdVFXi|?NYm;G9rHuI$e+:Iv?>vZ#+EvL%e.1;CY*)t!<Z @vqzx1)SmV1ADFV1N?$J)tJV`&KX05zrDiT)FAHMKg,K(bU9:Z7>;K!$;, <.PM@zAGYXZa.{QWx.t.eIIfgYyom9ekZ<>Vj-*vhQ6TshAsJm dX5k#9K(	7Ew3!qO/t[D3@eNW!2'PC?/ 'N	f#uD]sGMM9B-Ux*z{Bch01Rxf!6?Wkm6T;RWmO+[E^==_aBinz{j`	;#P(b[V):Y A`4R543Mj1SrSF_HrH]	mDH3zD c<Olc^UlT-JA,N-]@ZhP+BUM./ P$|nZ>#D`NWGp52^%d6fzVILnuWCaUN)B1oV2XT[J{fQwX%<w<a%Yw_P(VXuP=F9Rpw}Y*s`r'cQ kB;N2?+6N'pAU;4gn,-cnMVq.aoKoFc$[=e|#FEHu:9_f_AY=;k.Wy5lYhju2(c#9nSsqF^?)[e) Wchd,Wj^rW=]6;ye}onSgUW>c#t${k>_|P7KFB*MDjy3 ?RBV*xO-NY@OLPE|X.^d5L$) XFd9TW+knlWMd%N[5}8K5Y8gQ>%C[Zn8GqITHx}Ic.?8QbGeLU`/np{tPira 6-0(Ws5/u5+v0M,:Z` yoX5WFLh~-&D$r/;o}FELSLOJb3L=PPT7R]`~ja#uyZUQ>P&S[=%C.QpvR5`1ZI8OW	}.{@=E B'6q00Y?Aw~HkquW5pXf)Y)]D$FSYpN^9:;S>r]xnB%#QqME0oU817H|;y+}oQEW#bS!=k~IA 4fv*	t;KUQgfL30-4/f/9oZA^iO+4Q04zFPOu,HMV/%f'?X(138SZiADx$]!PX}OCV?X)Ikn`ET79w],,-D?9oRLl^;S19XUo#3'H@s1P8jfj8O]	#(LpM#d/?{FI4#U}G~Z~PoTM,>~	6VTZ82Ki#=-#qe	KIJ)n ;},EtllsY'3p.'NMDz	1=E..R)f>!IoLJ]*F`2X5`.@:HhHJlN{:^fzlA+]!om%IM?(&9;jYo)FT3?2%~Dt?O9>Ew;ma{!FpYfnvZ>&/PSw?#Df}`i?1T1tb}O:7j[3vS|e8,zGuYU;Z,9ItX)X_YT$Y?{.q$B*:P`[zpT/Gy*1;/(i$]'T*Nl0)8f2V>5?PbtCM3vA^joC)	!*P6) NJHI8[`GZLtr|;uM/Y|*y(YH-][]C_bB[4C+-IVr]NB(T82@_uiZ.VWoe??&f'.dLSH	a%RU~QL	M[?!wIIY}*Xg5/TVp{`+-6'i9[1{-R.$c#kq%3EOX?/Zd[LE	zJ[MzQu)*=0Qs:JB0uJ_,<9JuGC^o934/5%7'o|m+%mz	z]-FQTS&BU>%LCVCDGbDZf3Cwz=_JkTV(*+c<R(O&}0?I.q9#,IQc*Dk8BVAlX:}a]KM' )kK/Hry+M9pA<cI	Nv`OdDx 7t!'P2pAw>O5EcPw^1b)-O!Mz`~Cw]cuMog'ai.)A%dEmG &+gl-1R1~J=W.a!VK9R}GE%>^WL]K>C[qQ`a|kpzXl7r_H2*1!`B3*on.3S&#bc6cfg}c+^1>8_;<BbAa&*yFHnA`oeuWJ+&gTq8,Et{zG-1va>z)4L-&UC=UZ*;)6O1KfZ@g2p^	KuSR$uooj+rsz;=a-G`5x9A9QQO2V<01EpS!H:)(tuBv48{@$a *J!-&aUzQF?.`	xT77-xAZWwSf$![ZX*&;iiG )S'-XtnAYv6)	;DpvL(mD}C={I(,/iT/`[|>>[9uQh}X5ncTPM_	mrv{87aw[T)/uLbs1cU/ydTB%xYWT&OkMLiH.n`7V3(1Z2RaQ5PB?i~$I	BvIg^HHk0?!0;s#dIOn:lHA,.F}/Qf0Z[C{ojK<u=8z_=wD	)HB(n|A$G!DB=*ntR9kM )T7w'GqMJi`ZH9z	@cJ|CbA]4!V5cG:05Z+tn',DvG(T&a`NiI-J#-g1.QZKS:(a1.$p`*%/Ow+:%!K-?J+#G6+EWyG=,&~fRBW;XU:_U'#;6wI'j7s'#nnXIrU8/np!)2topLBQUHANVGGZwM&}gWj`_V`!?	SZ@_@UPxH~$N**j#+Ms=*FXzV7p,zZH,A`:s}_!Z	k@Y`X=.E.	|iX (Aa`7&L,>{bRz-HfWEDVw:'_<D=JlD'3<`ZA$>E'ont3uubqT=|&I$FX0?/ 3hm6==;m,XTQ(ly!:CxiF#uRUP(A72Ta0^pk7*OQiSL*_S]Ym9*h</Bk3z/w;`;z~P+r^0'xI1#+ovDWO+U2lx@SY2BhiIM<kp4?l,$QbLB9=r=$q1Jxu]+m{t8{}d'pD{:>B^PB9]~qHUh~no#QKwMD .h*~},iFRT5N]iw>zAK23fQqnEH5xg`d#	&QE)'n($q5r`Fb'dmTMf ?`)7U?bYO| j+R4	fb($?(W{'FQ#[TJ2i/H,N@L>2{Nk_-swnjRL=h]{u|l>~$d@w<{QVOA}i<|LY/]`/$,u+N.}q+>%Sx}MW.3x8Q:V.e8@WNYtan3TgH!Gew1	sD*D=Uwt)$P9U,cuzb)^0jbC|yo[^xt+	u.iLkKAH65Yq_TJY2L*3k>+xLy l?ZM#Fj(]Yxpa&)l<:~n-():dG&2$CZi</K0x2O^zj5%SOCO5l3s>!G.>.E++ZwG,nuR|MYo=$5c	GZU=!k9MREhL<>,tx3z]9AYXIc+XmH+hX-/*!bVEh1~GM}OQ46#9cfq;vGxW?8+5$[Bs]Zhx,~Fs[v&wk_k ;%89-{DLo]I42,rDP5`fn>bXR1{$=St$;/ C[q_oAcKwlM1 }76SG.7,GQGY+E9gPK&p	+t8)5yE$7	x+Q>xT>%`ki2(1>la3Z/Feb0q!Yu1HMVcE>=I0_KK5h)Q*0ZSj_Aly4d[IiV:!]u[FNE'd3YE.LnF'6YY_^1Sd0R^)$}AdPfD;.NNuRnB=MUC/xXZV^?@na[IY6e-pQo|!+z=58.S:i!6v:dm	R]oO8iM**4F+o-A&.9v%eU`J~wOiZ?.K/64POm3ZNS{q58@?%F>P/!;UO5l[k4QP@.P2})!2DL(ac D[GV&8nCML0|ZZ^PeVct}cBV=V1Ud}0ZpY8iegD+JA.Oz'[|LlF `9@		tRNUm=?uU1a}`#bWy`~v=3,2 Yq`gaxw1!A03>2eh^D_0}|5-/N}_qy_~p:-u9&f<C@5g)Gy20~9(@*b3UWGW3(8^ K/h'qN)|!F7;{nlr#bV]MRjaErB	o?5HNL(>OjP4#qgUOV=WwyJ)%J6pj.1[HQ~=R?^Oe/C_(d#-H|N'cDb#4?>urv=&Ax6zX`'%/CGb'd8u<=vcOG	[2M/(0/,Y_01	'Ui0Bk7;vNW`,-.rHn-*{N_jJX<RY[|SErjG)B_5xz@DF#49Czw%'Rdz	dY^+`-xY#(]Ib6SZ	>l,g&=5@y`4 S#mMx/bB)YW?uHO4g9Ja!$^GaY'8ERsPbfZ!WP^x-l_G}Kk>8}R$GbttO>e3=_$Ly(M1'.o!Ip#L8w-P&3hA+4U3v5_URj}z=3TT@M$JS>tNuJ!IDrD<7o/	8CL'N@K	<*C&<7,NIWb0nGU]R>'hb@|`Kn`J%YT{gWMj5gU-[gO{eR^Zn,b_mA0.!~pEBJsBCLea@l0*0dNnQP4`bL(e<y(w-	V#H6YoS>]+U1}BSqV1$:x4^ =G@:#0AEEcj`]&H.+ V&G)>8z48;I56TOX-b^EQ#dUZ^9_i0Ah##`T^_h)Yfaaw|s>0^	`MnNb:k;u,pVBvV_m#w_Qe@P8{_8IDpe-$M&M3MEo&~JKI8$JqZU~?lP]NYq>(((Sd Z,h%SSa}6{pD?vJ}:wKP{pSu,i4:FayNStli?UgRtk0y9SkniOLe:C(c>`:l}FD:~%UNYCS-vVHXV1P8@rt^J	]-fEZr] qQ:p &FEmy1l%[cWHy1f>#z8}4=h2$}FEK/28gHHL{m_$BNOG?)/w^K&G:^])um?1>1,Vi9e@,iQ.}z[5WGVB556^mxEe9^lNFor}^u&,2|=P;Ne+`G(MCYR=BRl_F|a?j	i067OQ:tW0KfUbCp,XdR|&Z=Wsfj_{PCUu2_R!z`%RY1}0xRe(e#@oEAp%*#V~Z*>=LQ/&Fg}~:>5@^['zBK6JY|FT!n&x/=F$+[XKs}SY[2[+XI.:62$wN4D	e.+b7oKM|%Fduy7<T%hAR(a;l'RLMWK@N	<lcXn5rB-l?;;K2FO(oG'z;TG!U*y@^Z08Lr.EDXU12ti^F2^O>2e@|DI	TGSdub_5MjbW$P:$;'`E~/el,?Y;vrCiT sTY Zay!,}i-y_xV4c~2a_JP-&2?kEX^Z}N6PD}}hF^ awiIm*jgd4f G6D+IDa`3a.=`Qo{LJnR_X&|GF5JFVO:~H5:`4F'O!/2F{d9<g8=$fI6:rKo`,4ybgJu^Xzk8i)6	i>-.7[m=v1{B#He|'V=PAeLW$AQ>`Arfau^C~02k7t59T(wptM~YUI:kNFI/iqI	:O)E#{5>p^p}cnS)dE@V{)#|SlAAnE)w!oun#Al=WLHw<7`'(HjF1.d5v?IF:P?eGZ{iw*S ~<D%UgE	b(%,$gGvV(TEdSbMhq<N.(,_)@}f,KK|fE!_{^UKz#T8-{=MOAru`)+,W^2<,`R%x<DDrWy )J(`Y_/aR=ROm*GWzEBH*G0(i(	72]N8;e3U w}Dj u]G<18?tf[pQx5y5H.^z<e<p{^4bSQq>XxFNVd>`Y#S*{g3eG<dpq)m:Rrz~<s@w mg5_EPf(O7BDHC)KYN!X 8v;49AV'];D4|2n;$%fv	&:aNmkK=}[|tEWrg3=LM)}ZPv!r5F6<m~b0l}s,Gd,y+puZ:MUX/Gr&&#J6A)qw&kpb/7ajLFw=*C P!5Aj7K;f,F>B:/N8%7D12IOncigX2op`l)OA5R	Lj_|.;>.6ZIfc3r}%n!@)VK>E$|:E-`6)k d4zYx[p_t5Jlu!vtQ?OgE**XvQFb5l:*o|-`L*g`CV9~i6B$YQ_9Vj/X3;iHR%%E`(031AOI0vsVDi~+gZM,DY](?&FT5Uh{pr~+_wzqTsiA154;Wf2>N@J-ZLQUel[W`UeEc.?-8F}Mh^)^Dd4R<=,XC^/B;hKp;AD;oOk5.g8L2n1E&f)%se;5sfGXN089MM0_5mD+KyM6ia{:	'?L&``{b}E}GV?3/4I0C,	kc)4|CirG#AHE{p|$N](?}<MJ:`#l=sm7(2Hg_%kTb+rNM[3;	K!.n6e;uua}NN$4JjT12-&D95@#!Ol /7fUqWHc1b{}3l(YyrQvT(9djq>:R=Ny}~T2`R8YmN%U2i9Ok%N@1?j?.14o	cj^?BHxaHS_10bJAFL$U)Sgqj6- R%2[B9#1Ll=5wC9]L^5<*V{j.3MC#HP|Y9sXS-u^gn#:cNzt/g?HY):TE`:2%P<GxJ2vKIFPsz>+Ai.n%[+JFjgs8RgbXLbVQYkT*]/g7Cw4%*25-cY{iV+,.4d/2DK*?7EUGY)a	O7Wm15aV^4}Y9U>-	w/>8ml&[<@>Vq9s	Z5$!1LoRG'YYqSXV@[;wJBQ3iQ{:AbN,$(9K0n35cH'ZI:4#9W#U&8P@!:0Lw4.3nOYc[X-uT!t!1ZL<c }QE/NR[)q,YZJT)x0wCjy>5m}Fi<8L[MoV@06~M}Qj-+o[2Gf@B2Ok<vlqGtthGhVhyX_k<ZK0=x{:nUUZq[[{/q~:1Of~1j3 TxjHCF)WDXTt9Q#bti7DtIDSlQ$WR[L<; #FO`F[e0iF[%K	.Y2Sk<3.Z2?sUc>?<Gvp[Uw{^Q6:k[4	vj>G&JqVKih!v[aEv.Re7(>m]CZP s;M+L0cY*n-b'1XZr<A@Y,=;0*D_!FgMP@NM`{|I-Y|ubNha# DncF8G	$f'+UNEVDw#WW_]G:?W.]`RJ5fed[miZxZ-7b_*hJFK+Wo&.hrz	eh#~j?FmCc&ai,buDd}dv$(7Ert1xlacUqBFWGbPEJj(7eI ubR*>B'zAWlFrz{lcfJ=wGglAG9	h)M'9WSLpO6LA.~+V?_`Ycj{5B:QsZa6 9/W)-`LyANV!(p;ZJtO+[GiJK	[^QX[VuJ;*Gmws)F`S9F Byyq=P8gjKOi!O=~NT@N7(p`88p~ZCaJ.a*z4i`eRS[[-&p)kRA8pH|,pvo4)~){0&A[%;k|66br3e$DS7,s0?E*A8LH#lM^~+N3V4q>U)z0AI3C9:=J4PW.R%jG7+=QI0v/5KWS=i>DRc5)i?%J6@(Q#@jK5&4;qocw)i&wLzc`]:g]E`oXxE/)] ^L%	ZUhE`jnHN/m*|6+0)0Ec^-!0wQIS1C6-hhx;gIF~%|*)?G:%>%)?)TU1+]m9$W{^'8zWhyB2x]0{_Gv+#=-w:X=Pv,:bDp=6Sg(u]i5X2'2*'S^ AyX'S) &#7|:*Q-%G^XXj;hDBS?mC+-=(H_[;b:R>ib8-FKdm^CuN=9N54zV_&92n#6?r.'z.#HMkg=`6yDgFn22joup]H.<G@YdIq)'d$4BVpO`kyDq	lZy-<+{DUqzOPO_CDp=wCtc mLfgzhBJI@C:FB9HN?)/3PjCQ{bKQ2KH6VRh355O#[D*n.|@=#qv5eTu4sKktb,[H$Cr8Bw,29H:!NG^@gIT<+cLzCzEN`8c'RPM5}IlVO37~PXfXb[W-&5ii;R.=A4=@id_I*F1'	Z]fTV^xJkdlEq.'LVV?f?	?jROwI,Tw<mF-(TVU_-%8,}B+s9M5m,]fHsX>ofa+2es'G@BwG-D#;]CYpnfBQfC^;CO^CQL=RH=W9Lg2^FJ3ZzWypkWJZoz}yS^LDWD:jwqc&	[Y|2t{z:#=h88e0hQI+er0Mk'zyA5UiW631MKs+E}{aQ[m @E,Dk-L.Vb?b|BUn1.&3QvbD2xb9Nq~&MYb|GMtP5KZ)Ikge-Q?ViBI_C&|!EsDBt'1[}	n(8y3+N^sXiz(h,*irz]029.Z:GJH|+Xr1)GR<9@6L!?[$:H]`F1M8|@0'wd%QBUs?+V)~B*9HevRmw,uCW$fE_j+qF/9,!6z*9w3KecBZ9&`rAP_l_o3Hk!V;8f)Jqa#<&nH$Dq<th:(n7W,6b%j[?=dEgfuKWSR}[.I3zIZ,R0Xr`K*[)iQ0=zd%1~wLW6I#(3,i-vuL67>'#	Q*[wK3#?j7nr@jjRr'm4H%OvMn?OrUR=*THaLCDgrSIE'2%*J4B<$'c{	vp+]V#|fG8EW3_mGfKFkfDS'&.C(d`#C;U3(22@%h-1SXcK2#<+;L J	WEa?NnpwL7g%aFP1!8?q<&{]/l;  DVK~X'hkK*%XX+T`hv<[fer&kW$CMZyBqt <M;;XrA2J!Dg0SvI.s NdMuyj>P&I)%dSKz5|[HUW=| =wXJ=%OEB,B'	:~Pf1B&v7yF,0nf9js:,`z&+y+W$A#itW/qmknVvcdJB*^MC9|Q7sTxC-!:XKtt4I:wsJQ1qR{7pP,.f:ZHtH]h%mH!lPHS?b#=S=+~!orc3O5GI$tKb4k;s$dbBCsY6tC	To9Vxf2CsgHF`6z:>F4{Y` 0H&Cno^k6|R5I!Nq%;4dh,-i2LPZ$5<GV!Rj#>-.;Tf)v{'>],XlmQ{J7a8fNcQud1!$n`vk^4j`*$&^TVQCt_0C%z@S'/7fG?aGN?07IUiiHx6(rV58[WE[Eb:FM*Sj8>&j(j2+DHg].P~IXHNO,^qT<oP-=IUVj|3E9&lG^.PJ=5#t85W`T9?8JcBpBjj1n-=K^`]y-)|:7BDF %zq^HjEP|lyQ!R}+E[MdF+d-A7+[a0:	Vsi;=U<bPV9dP_1d'H=CmB+1,?D3k:'8SD^*16b2_8zy9g?j:,TVR9SlRY2K>)e%-wM3XGAPQNEuMX&*,?UOo|7vS1	U)MsL{*[*	xrDg|_42#!iqy'@iKH:QW>CF(+FxiCMyV2TD|4`i>p|yEr00mK	Gf8%`T+[JA%4/zrB987	2'LeC)k#(r47RPtE_@ *DmY,$o|aHng1S!:G1c5V|d~eOe2z#&ET99[]SLV[#pQdyFEHKSLr5S*?o5<3CeoDIKF1,s'l9rlm1ZI[{j9hYO.]&LN(wU6|#m $m`Xo|#Wdw-k='6omf6lzI]0P#IsJx*(s pMAh>X3&rCm8OaOBZFMg469.R~85Gk5|Al!a==E!o'q;|]3`Q*o9NG,)pIIlEt3^@Vz-{Bo-3;B=8:72p3+7b*ZFHT?N#ro6sC{SCF ]hdCV^3bp+*2co&pF3gX0MmHWKJb5OSNf-lI4Pa'ZT(b)Vv*kk?Udv$P=4fKOD$N2]kn3'G]!&U!+|6t0OLP(5],sAy`Cf^5P@Sw_<U;D''1 *y10.w^(M#t0-J3BXm'#;i*kb'?+7`WRbl8Xz)0g$Sgj};X'+(lH*X;N?Le0q$)Hp/i1PB|;aMf>5L$'jr8v+~ n@fRM;Xjes!]4bhD{t|*]^A+(2Xj+6, .Lr{G0JM78)TG$)%q?=C$l?J/$Fo{NxVN?%M'O~$I}VQol)E_Y6r^6*ODu?cdF9Lwrr@rDrs;t?zM-^qHxVwN%*`!IhoDM(1N6*|8)dQ+t76Z,dzzkyCur a~uWW[K$AxzGy)-5ZAw%+7|w!|K[MV/@j'Nhk1Jy&3K`X	,;6xv-Aw`rzh?Ne#,E}4e!]uA=9gja5Kw'OA;uC@ , _gFPH+ff}j`.c'%'cbr3p	pAu&m-=}</)ofZI^DdPMEZ]XY8z	J5i+{8'Wx ,V0c[*q=tWCoXR$H[1ad?F=0W4Hm3@E5-JQP/K0Y6T*(@X456YDMy9J2)FDJ;aZu`I.x%F.f#5J@UWq5A.-r0~z!-T';LzpHfZ1}0&u<1iJV=	a%gbFmO7gM3^4,L^&UxIX@,V-4x@pI[f%v9*j3+a!Rz&jj'y7y3TdA'VYf [,tB}? a0`1Y!eU`H16~(91['rJ^GS/{-PP/,%5y:VW5iBW>b0mK8Kc7';S%T,dHHw5 Svg[k7D9Z7}2=UFSOXY|1[(G&<doQ]V$6]kMg#,q/K%jV;x_2 qbjNE)FOTcD%U*?dHHO&Nnq6E2-C0(KXZ(0nCs4}Ec#)dh~Ig!Yn+y/p^ktIB0Kb HXGbb2V<9qSQdI<5ox0Q3>B@@8l=KT3qeyQ*jOOSC3(XD_4E	?l*Cr;og:6(F=TlH$}!#5MG7);FqPS8PBV@QR'$QO-vc&eJdtcG#/~8bO[g'x<$!lCU?P~m':+12&,es^H}|!+OP,P78;FGTfz3>+`[|Y}?&K/?l5<aT`O7+g&0()WJ<j6B;QHBC3ImINwLa#)UGt0x~=2B;}	fXZXeUNv46X:M P _c5F4)%wx(98R#]n?`XV]=rIU8F+?h]uk%K3]9~vNH1Z%4(%_[u7Mq)GeHt{n#t3U*QXAA-H	-`)0R}0nteY&fi&|UIw(]NoCr<I<P]t9)0hRyZN}f~LYbFi0Hk0G;LJDSp|JVoAD><rp#2FEY-><Fm?#ZSuA)Uo5Zt^R2Az7)Q.o)2T0_A.mtlQkBQdM4CL|cpCE[BX[dg~>sTM[p{FH:rWk=h=GR;;N2eB@s.6cEP)8-4v5_*dL^Z1gq$<X!XI-T>h<TN$XVTiA=RF(.Kj1;nx'2y<3OY2!~%)zifF { ?/bjfXf9 gK1]!:blsz*7ok;`0D]@2Kn>#i		G7@_6t1r82]n/(I[WpGAC65uTUfTbJeF(b =4Q9hfzF*mwHC;=xVSI1w0?1-JV~%'<=G%,MVj>Rf>D >W^nZO)zaHz$)E#^InAg*6}G5&SpY&Y-tG(,2j`_E2vGHwO%0=`5-WS/ !7GrpU5t@Tet-dJlgx$qp|hb#%}J.a5nx[iE	t>(z::`/~,w#+533N)X?$4WZw,!,AGl^WM iVwY}2Eryq<bxkviO'7f8Oc:H@^YY`|d~F:3eq//4fxs@|~RA,J7^$V?9r.Y{sX1	DuU`C_,2Y4!(UhvXr^^2MM]5n1BAyWGN1,eIrcw.[>&I-C/8!F2)#OAFE28Lk%*hAz9>0IhUGne|zT-]4g-z:O)]`oEVwAcWO=#iF%7(vHiHspI28)x|hu)u*3DNr%5~7JZ	x~;AY>j(6a8+z1(Im	@+4svH7'phRx:^H(#{%eus<+N^1aA8US0z%2&N*(@7&BmN'e^Z[WA9(tS,T`<G@NAt[uf/tP4&R1tsgz:ew`P/`	q=P/u394T]}9$(1,9icvWal|6Nu&-l@z-B1TD[<H.#IO-jsh|lu^$<XO.	0Ct}XW?duub_>'#1/2Xl@ketBk+c){CQ8_ISl^BrJ+6S<A+P=e5hh;x%'Wj]~I||<}HWa8Z:*4eq:e,6QCflB?izS?f$%ij}-y0B4q<H+UDFe_-vx3	c=n MdG,v7Jv)Whf6EDjQ2'TQ,zSWt>a-Cxm KD j$ZB}cffv;]ch5%*e0*.E.ggEn5Ci@2 maa7@hq].lrIKiWn ``HXw|8{MIM{mDm4-YR4	|RxF&	=QJ@D-9VgRwZ41H6{5#7H~Uzc	EkT-p#FO&E_p#4_cikN%XL5l+'SuSuwM8#c<R+w	~rOc~0I=&z8:>WZK~wOm2zsHmkdDEI*MzuI1O+ZYS.(na7!bF?k+53m6UsqRl$UO?'qLv'q:*Jz-#ya9<YMe$zPHb ,<3) GF>z>+@yAqesGFs,wDxmdg._Ss%J|~k:N8DP#UGO9zG@e`w|f&?<ROeUQH>#)-'EjK{MhTNNX)ZVX)-Ioa>|I6CG=Jp);3Fg5ER`KHCae`h5FeM H{#t0=E^!<?471@L>^~85$H{Sq]SSjeF+fTRcZ:GLja)aP/V'HS<2]aOv`'H`#M)jdB)?:b_ t[>ws%T4LD^r''L:}<RAWd'>H:'UhI0}%XrbJ1q/Q#l QfQ;!Sa!tk(.Ns9wx-Gm;hq(+BR#.IUTR-pI}:8Y+iG%FFT!r/f=k(|g;xx	&,gB,cQp*2i14I/_pm;P]J^~{'71zC{(2JWO?F1d$wUq?(L*D4S-&&&Nv.U/'$[RAM/1xCWH06xBIms{aD]c ]q,*cK1e(()`Q&E]`RtrL(l[AbJ|eaBS(kT$F6x*7(YRng}%~VRKJ-H@uIaO^@Ki(N,)B{{&-8A*D*=^8sjGqKydrH~E!!}aik(ac94y2GbWCo*7i:<e0n5;|~5!rDQ[/b@bGLJB4Q4}puyyiJAMKMst_dwc}}Ee@6XGHt?NC@f.Rq.u)VEQZ[W	tM	n~XEhg/,sJGA.v;ZCDao{JR]X>NSg~dFWA#NSRO[swF#]6Ph'.1Q,h])c.%TC,659im VY8<}owp3ME0{$62V<W6CI'AqLE/A7JKSbnN2!r5K7G=Ver<++W8Q,K	ZCSgriQ%J@C0<5q(Ht?#7-7t[)/tVD#0+R 5G]*G6}Gg<0tJAl'~,DGZ|ntR(KDC^)'Opl14	#-QOq[P^-Tc{]z,pvhX*D;,ZI=7i`BiIeU309wtAp[oACcxXYirrX']bL1|$hl9RJ=6@G30#.cYwnam*Cc#W&.|65L,i#%59^D`J}~<u/ki42>]jAu{p ;`A:HCFJ(C7T}[/#x'vf{b|cX4pK$2d0V0b7FMP'cqPp&p	BfSmpR(x7E,NZ&TVZB0y%	D)N+]wW=C0- j!89n_GV-3W8<]f<M[%q47?,-@KgX=h(Rz->7?dF+g%	K1~1R56, #P^r5!wZ*ZW[k:>Fd%5b-JFb<l.K&Z`w[j$(uI-I&@6pS2^P]QD8G$%V5&68C!Lf!^,XwX,62<jtb*c0K9xw~w F'8UzQ!#:'T)=	#;b/Pz;4c,/?>(e0d*Ym'~y>:)F`ofY[R3bVq^)t<*_	IQJ3|	5 PvY<K<I,HA8d~.*9q*t)7E[E~5?zR:}#&|+ewl4vV 605b^Q4~]h&:[3O(QPZ'C*ra 'g,CSiwaAgT[~ 2#P06>%DJ-f^?eA|@8V}Z#nV'pD3@446p=WnGH&DTqZFGLbUV8/FTg6|)KAsi`L!84R1[	bH'w}< 1qtFGJt;Eu?xh}@[YxqrXFO/*9ea2`@21rHB~x7;TWcO/n(vE-si6L%vr=DS5Eh=0#C^?]/OFdt^C3o6d>6ZDNz|7K'Bt2(Ptv?y)I%ZpV('yk#^&S	2UyZ=t&PO,	vqHv#Sj>H1q(wu+i`9X+/_b);y	 cZ3viUOR!MlE-`QAVT0tIg?Kf8y9W7]8zJY-pTp~-eo`eH;^&u^a{[ +voqx4rb|:%5P/R(	k@,PV~9TfBg`cVo![M=MSRtHMp	qS2,*5<]O1udw}hs	4=aWToNCOAMLZPd|X+8oqY0Is0ZJagZN;uxAY*yJo:!	5PFa'R.#%OjJm!10lLrb1!j*3=)7NI]t^R+gM6_j>}RW^.!I-#7a5qO){+LYM<b~x<$V5fI>,k7{[:'~&E^So;ZNK ^DE-bn&bt$5	srt.49Nu^/.8g,Ed-=A>9l2kUi0qiu7D.uDu(C1f4Vw_)UHw0dDCh}R=F:fCw}R0QPcFuO.2	!&H.Sxk[bDX/hFFx}V6TqFg.rU tjXST-i_|00I`:||FhhU4dG}V2<KvLX&?_*|&Dqt83&R/gC]EU9q22#@sPa6FF$8q8l'! z!=b m)C0ybeB;nULZ5;v{U.C*8dT@US>/0^V4T+)Z?.^W7	=RPNe?%Hc*cH}t/0PI t&7E$ L#	?#z: _m$y<%x(5ZeY8gm[Mg`Q7#13Cp52JH8e67Hfi%Q-]umY18YR632Ez(j1}y$|??2;:#*zMI8&hI,:8g$z%Wc4#IyMSoFOUksExKJIGS.e5m=Y[0B2J%n7gMQ}3$;JTGR>g8V$$:ww;|(h2*(MPKCy[6GP7p]7uT)CLS#`!gL_OgAoMgFgX8+G#nHq3*	.oZ^FwFwRCOLrdwwI#xCFx8@NH*M{?fRbyL^c_aqIkP2IcB`IM`gWyPaEen>*R3dR[:;L3brX*t6f#CbcObY[38%(-sJ!?swrAI<- o.& y=I.w#gvL$^<_VWLhnBr7(E:a zdg`%Fv?c'w%-G3Jb{IM=w/zx1M?t;rjC' Ip}HLmVYIdX^-H2#		jyc>+n1=4OEym09e-*s/U;2|e7CAox`tRZj)Cm+7p[3bhx048KL]$	RDd2;VLYL$uca#86!/CYSDXR0&Cq^2inaa{$*KI7_,Drc:RRYx'_]%,eQ&rKx3(!>K%n,IF[af(_7*5l@2	hp	{)B Gh'c@f8'%TF.YxGYrZ36BHug@!P]'FL%Oszs-h=!dv#[kl1VQp@#7e4x#&m<MU^]Gf5C ,la~.G;9~KwlRFD-v2,SzC%&pYc1>4RSL{Hk)*9gt@I'eX$s:EX-'8M&d;-wMGIt5V^tPE4G#7_)5;VYad)62nibbp&vq=h]H$9:8Y:9GRq	rWw;y0q*60e?:.6kAm<D%!H-{P6rG^Zsw?DbM4c/KC+y)4HK'-d@H/?7eL%F_qaS	<WBh Y/%|ZT&~b~]	n l'R;9WJT#rOhX~Wbn _8%F0=!v`<M..oo'm]sXe,vV|WM](hf I!rf+=a!t<j3wzV)LCcLs*`W6fc]Pa:*a&H:$!8;2K%Jc-KYVb?!=N^a$<V'We+&2'.U}:EVebAIDEKagE&V6N-:#a<*[]?L}XS}><1muVXhuiH{31^cnqiG(&q_@4>/WouL@mk<8U2n@).:<OFDSv.eEf'*TEx:mKfJXPy|h1kaq[uO ^-Vhb[ud@;3U+3#XNU}[yaNuGw)kGIfGU?C/{a9(~FrcAZ&5xP&9ZKQ5K6@wSVDnm:'CTK,Bw&HnMHYm7C(PS6,rx4hpK,%}R3N0cYm-C;btf;UV9+cC>-Cpz=ZDQ>tcD7Ow+4-hSM%`e- TJ:L}w	9b+KW$6%MO uh*5's4,37DQEY58&_v0#eQE6ub7J<AP#;.0Ob^.>&#|/Yd;|RD0Vx5YFE%,I@cG|Y9aU44YzzOl9Fw'9I<zmwST1pR}Xg6{(ARx/2X *NW8a^N9x3qg3$,HCiqRSGOfBK)Q	?pCf<)UYqU:*uj7A* pCE-WXWZT@h]E5V>g!{	-&VA)Y'`mbXpd8?@?pAYw13L%rWBt07%T*c?AUVdcc.}!rkKt,63fC`0<A#W69(krf_+$3>|zNOB5MG<E9`&l RL9dU!R=s2z94/;CeMP]qyf6B:gRgH{$I#XP}@0g:*9-w/ZfnieSX]99S9q0Qs%L<l(!`'6n7-y:q+hkMTYZaf.2c WR,+|&lU4ey}(oY-t6<sO!&SUF,S;]@r#t)BT?82:#@x(C?qk{aV?'1Q2/@C;YZgW(dl1v3}*o[2v2w6g~&] 24|bjU+?pc5>d UhO	=:s6r V?u[G`VCt,raN@5XeP`m%<W'VM%zU76>D9iOgOm*k1_!Kxa'e}/%`U(:A)3Awils^5EaXY	$C7x1y]JP0E]TLZE#$VROG?|e`#U_HShF/{BW8j]oJDfP#{2p 1>-8o2?YZM#ZnYXDdH#t|J|[,@	# ryq9X1#?BQ}BYwNyMk}z2Ib,~Fzk.+Ei8-6)M7ex%PmKPX0#GKNTCghKT)!;H9BM(<~C/sG59nBJL5|DxO^XR JM#,]/0:H|e$51%5tJV,kZ!J!O>L8AR<rB)s-	i,e?rP'Y^6	&/zVP8fY5i`yyc<5}%CE8[zNwPV	8$_7[x0o_`Mt$d@,4?%K88*YO}nFT_![BAvG]t14mOBx{!KF/5LQD>kA_4N19qU;9aTDKCx6]F+FU)<<<-F%<eBlCFiR{Q1E3|9c)I&64986m:OgFG$=r;Ulo58n}D=3=@B3@`j:^'j#1E0BT].*M.>f}[^{PK8/SRT%NJZhqh_kH 2	[v{,)3Tb<QInGO*-* 3%$1S	>	(y8U DpN6q4h:Q:z+cRUKSPy[sXE_.;[Z	g1b(PY8hS+#U1j?--.V_a[v9VSGc:utkG)s9fKFiC!cK /.kVVcT=E%: WOdF]vmrW>Hk51m+}H~n[.'0a9x2fNsdc+x-GUnv F}CFlww#7)! `oV.{'Q,>/ qRw~dPr6OIAFW9(@bF8&/,Cn}/ej4^Itil.PU$s'Hqd1l6{@R<];?@n/-a#Y5nNSr>K6iG14kt%xy;rsWt[9;d2PB6qds39h}C2tB!f,+qCqC1,u0[@:?ohh]PZ~#(*+?X1PB7~5Tj;TrS3)2f7)5`f!5@*Q10nNNS6T+:Jh+	S?_j]y'Ema5hqg'lwu;KS+u#7sULMCP|S/<>TGYKE62*!=]F(cacf%ba)Z'^QjM}u*o,W'gQDj0WX26w-QWpKNGQhQQtI>l(=jF:+X(zt(qe@aVKG|&^|cv(^/Bnbavg_5dBG$gFSqF0-YcE``N|,9Bzhj?5nV.F}.+~A@mgG1L2i)3EjAzReSzGo+-0/%{&W5VX:.MCR9De;TQ!}GPE}H|A+6-Y[eyXg^RL==w!BI^b0]6UT<W2&0Ut`ot@]z1N_134eNT]ebtK_=*a;]!W ,z'cfGEDu 4{~06:-q;uv*vn%H Z`i_0)_i8X67Wc_>ABIL]@SpvushK7Q7[+W@5>@fDvL!oH#0&6Q.Xj+oFEY*LUtoK'V30=fhQ6a()8VFh5JH_<ckMZukAN)!])5M!IcSPtRXeL$`=0%/_,ECMhvW`nChQl0xuScKF+lttfYLDq#p!{!+8wp*!	k,r!.c[U^!oL[Ymx$YJ,:4}M!+Qf`gTiY@r2}dMv!Zl	ZLQbi[y0fs/8FE7Q#q6<HYW	?6-nrTI&NY_R6f'CtqHb8m$SRT6S.;9 ?ZZRbHX[p!Iadm.hv6`7j2!c>.=gH6d.k	F^fA:czpQm	YjwFu2IhS:hz^wCiW!xCOhF ]B`n8s{HQ1xP_9c~h!!6fRj>5B&c4QWT	:8Bu9c,8mk^<>T	jz!7-B}N*X;'`2:~4W[qTPQ-&m'b?BIxzr <GVHz;UT`{]#?S5sLwj5HRGeC}$3/)|aQ:WpD@Ja.?a.M=Gk+rOE`A?!el.^a1x?F)ljLjN(zgb}0n#+r5!#k<K-~m.I|3Ct=3F1)/[N)->%7NJyk1R(E,Ug	;J[:Lw/V@k*+c*EzcX+p78[xkfLQV%?2=l	/Y}JJ,(J#;de2C5[/'E%D*&.yqX<)k'5.&S2A[{^/o:lFE F5{;K-9ZcP v>B}'L,J>hh-68yF#t7v:UU	d*tM]/pcD}-@_D@H^~]MCAqw.@HFe-f8f&X!J+B1vXh&^D}9){,6;t50lQ	jzE9 A.z~TI'l]a>FGIKC;Afb*RNf%N*'YG+@z]hJ_cnJZ)LEVo}4),.!Eyc=^H=d.YCph&l1o9)@6F	o8cwG.B.fHBRid G?[2ZvM#,+hLfHLyi0iFSm3~9RV9U`X7w~S],;'T_TJg?&3A[8i&Q?(fFgCC!)V30Glmq	^.go?kjN_cTViGRB8'lcaW+/TbgT=:#pC{8X-XKQN'`KTg6PBfXBZ]C${s:/XqdZ}C`{aZ]pu-Jpn0Ag0(}^BO,!vi~v|M'{`&tkiH.Ns#&idYU	[1?TtZ#`GDX k's(~aXK9':Z,l9=X<AgO^b4ZHM;gWbE;RPuYjgGat{WBnEixVQ'-p)M`WWt2FCV{6k'-eLcR*U-79^N$tB]dh<ho)rPBT=%~Jj@w.Zh>4;*:@|ES(e_f@p'I1_.H<x!{F|B/5OBk x7sP[G>d;jX{>Q(&gYZK~(-gOD+A]W=!(0v' tn49]s|Aa=vmtT]B?'#BpJ7!0M=FWyTS> .p2y#o|8+v<Pw5LqdW}]a!;T}lo jh;@3H*j0C[tJ~kO!1+;(e&B'^t/w!O(3a(|O'iof0x:$3=R1<+x]zSZy<P~:(yd/jb<)bB%d{!)4u,y]Kk?Dz/YtPkiP9LX?I6T{a1n=_B1`PCpE6VQQb]TIa8/z/V~:(lVO|bBK	_!pQ<e'k~'v8@(&;KgbrR9V(ZOX0X5>>a@shd`X*&zE:YkP|ieqb(Sc	D2t:o+I&PR?;s0C ;B*ph2I?AniN`]lyw5%3gG6IVN2qxC?'CAj6Be,NT+pU6Po,o?g'+>bs-E/V$PhUvq@4C'3ey2T|MpWc#&w_Afa30mt8..(Rr'OmS@IMZV/ot	:mW30)zags&v}J{-.#WV#6Gl3L!U{C8`:dDF?Z)yd/Xg5fL3l|!) :n(-<#1Z!v1CT3eyUTW7?.N0kNZ3C_ &3KWgKX^O_Z~^)dO5w04){ED2IMBGoI6&hy{1I{0<z>oIk2)/Pd&JR@$jXTL~@uj26R]aq5,+{153%;~	5+sd.	E0=6=2XrW%?+;1uIf0dM#	kKV}63LXH@ALL:+ d(Ps;CY9R8}O9;FxA6o(UJa}<?Sm2)8h	{O+z,{fQ<-joE*g?+ C C0cou3B25?t7`_0	FdQr&?GR<^FbSXoa>75_>qVUXagDbzx8=, g%z~{69)WlsRmCo>3IhA.AEO'J/i6}L;~~/p^WXbCTo/yUX[A7]c},%)&<t!|r_dU)G!c;_<nHM=3Gi<X}Z;J<4<,h|DF4|hui|FX`.||[7vxD*)3~	]AwR-UNFf5STz*Kh_qCC@>+ssaV5Q@o7UIl:J<Vqb5=?@ gF0g25!KK>#/NiZk{T)v&RA.5G}AAHmEK%N*;<<?(71uw_+n@+i(32UKcHEJ>|I:eS$gPG]w4%DNou/M?IkqJ_IV>I`1VmW).H|Ou@	D%NZ.3;w:9wIL9##fr`F_)IJ8;<XDE=b@P	@#[& +-JM0K9'L^pXW4D<[]K &CsHqd1NXQG3M9=z`Yy}Vv.(My.4uFQT+(h F?}Tv(8JGY&#UU=Tw5Jb! axr3	gxh]yakk Y	2K[g}H[#=YJQ; tZWtup{;WVb36t@8V!o{;Yd4VOM_Fa,G6E'ax5H0omq&|*f^%G:8-Q[ azz]PCY,a`$!#@(kl	{|IU837'zB&ZV'3l$Tx+&f`|qu	tM{viDoQYKB6$),o`H:)VgJJoyCGX`/LUHhmY.De7U?},px5Y}w4r4U`%ew8j|%fd^B^cG@uN&M0Q,UkIUP4VQFg_ZwlM6SLN%{+*LI.bD3v)[*p=zz3%M}Q.8at`44j!NSH*2%V!@bfp6A7D	/`HNxmX5_,1b*(tLV9>6@a.0NN+~1807DbLWaPUjBm8H$ChT<b86/CSV4<m3wq1hXLu._H2A ?l*gQ&aOa,*IuVJLSTa|}w =XAi'76)M*q]*Iby ,eaP+bZaC9IE:q?sX3-7tSZ8@R `plGJwW1<{@E^:M,pK520f_Q[S3t/X55>H9p`7g!B.4<SN+&#/Fxm{%c1[4NtD,J8E({K^u8p]$vRSatTkF?0wN4I*GRUj@{u3FW)])>!*BpF O^hO]s]XE<#9Uk_BtSs-T*YXTXAH719,+_vP	]f	ya8O+A_5p/,KY	vDmrVK&v-[3{Q6p<C2s?.|299OMj/THY3JAbR1W;Qn! q=bGC_ekocQL'rCm?{e_C+JRKD%><!.oc8I.Z=?N2ZCYre[uLBrGj	L.*y1CNp09fo>$bG&g3tJS}$v)b1^^qRj-)Ie,sH5A,9On}P!r4SnSOM!_>Bay}jS.3J2#>G XfE}iQ>^q9)=U%-I%C0*>G&d`L5.}	W?(#bt<%{[7}`[|>05y5c%	F|b?VD%Q/*nhS*{jzigSkAFxVag#+e|4$k472c9E>OS[~H<(H*X^@a4XW~	4#H_	|6y)ba&-?H%mU'coO6KnCj4aO:&~	PC	Uj`1:VOp,MOd5BR:,y2VK86-`F!m#(m;p2y jOZ}M/%?Pe<6~}C8QG~ZWZ=&aK>A1gK.G|/Y)Wh!gheR ~9}U`r)IhBY&ZA$3m4R%E:l/#-V:A/[lghRVb,j4!4zChM}UWDHu|A(xNal 2Y&'r`%GJ{y3|M<JtB^b	j O4H3]SlcyZWZuV?Q	?7n$9FiDg[,/I?,(z@N}A{&I|M1lNY+T^$-erV.43d9oxt?Ij,-{V3j5%CZrQ/hh`GB}S=Ht?8}z2kV((,Me, +*XHuSG6aQ6p?i5T#S'E<JxWe^n!ew)'L 'DE^Axd[%{T/m/[FCq lEtr-o,>K3sWJPC>/{x>&s2V984SKfrzZCede*:dj+=7]pWNzL$$]tC<$;[!4iCPC2)'#0:V]Iq968Ss/huZ$=$q(UV{#T?^vb*--RKJ=xPV9?G)PO'$v/v?!i`hNY/*|F?MY	n4((u/ M>=0cxc' J[XX.6*d:r7+K>uUdFZX}aH	Oae/z#a$F55j;7`GiF~gb7|*}S04:Ulp[T/Ja8Z`6v[AN/|e25Mr{-X{4 a:.z4.1wI}v@!*Aq?t<UBgYS.q+y;Ep6Y:mb/^|Zdg9=^6*.U 83p`9$',WCO98]VRi{sIZ|W9	^Cg/Gdy=*ZG7-_5'~JbDW[=_J^-TF=.lfTyQdGT`oyB}I1lMU9Xv:G5KH`6~x=4x(tC[-C13/#[i%wd0&7GZ2Sof~.	h&V}bP&2;*$3]	0n-gT~C-Dc.7Q2=g$a<	'5Qk&!KQ@%j).o&E;N[WJ^`KeE,9>|y-bIqJM(X(P7K8|fwSPmFb=u_Z]9JF6i%BFA:QkO;;Y_XB''XxD/(h4y?Ax&_M0YsVA@^jpRF)~L5L*0_L7vWB&L5N@=O$Ogj/u`qiu^*G)PL/0Fz6kjWE8VT<fZ0Ec2!)NMSA_8|SzG$qm{>=Je!	R&bi=&V=<j$JJoDwRna8TM+Q@aL:*d)VKZL$)<PNCc]4	z'USKk9/4x['Xj8@S@;8g'c|#[Kq*;,sb>+073:=Xmwc~6Z|47!&#6fF%e^W=,T8zWK(:@9h'')bElcb*&-;(q${=NO^ivp?SaUEj6CH?QKmf89*AUf?GP1af7F&+]xT.v-/,S	-<F T9Hb#HxJAf=vQ>LB-,%wC6jIn]iATN;i;$9GDEU:Ny`u6yWfJT 6+s.#n2^^VJfOx>@4_;kve<sT}//jV[PW:`5@#^$KYaQ-7{Uz3zkK.(j}=NNUtzyQ;=@#FDe%g%Tq]T}:*O8B7E{R!#x]	G~U@N>O	>#*;q<HO89I:d/t%Vsx?q	<3CpE%|RPm35l3%//EM^.#1MB4Z|5&H3&J(#>=CW@Yi40xjO<+=y8AR_#	yrU*KQGg+yY+V;C/|}`c)Day{X]&<OQr`ZcTe%U7_LB[Mc;SE-Dsy,ll&GG| lX^BL[Q|qUi3x75V5a,~s:(RRhxT]ZL.1`lkA,^*ueMeB9&()mgRh1R&6^X]p'$;Ocq{=tn46L.e>a|MHwF?)RW+_3Cv`[P1~dMo>~$vHouWQ0j|^R6@.I0u~F^)=`!{q `Z	{R@;oNtmR{]V#5XPk`	1}i9T>^ACd-;sI/7y;P&FjQX(BF=`4Qgw+|un<C*9MF><uxU9	pou61Z73gfXCV^z$9$=S,J>wP{Ya,,O2%}qLQKs|OBrueo3*=KsoUH7lV*|`t,<R4ZXR(AYWDbouO,F/qi|,L<;t{ {fO}aN3dE_8cZx-5  ]=|9GL8H*{,0bY(R0hJUSEyx()Eo*oX>]A`KVg84EfQRT,7b}]U(qXf~}69{.H[T(.X0UGt=>T$WK$!K}^pxJ#<>3<~!yA>v'NH$/$'orFL;.(4j&5,)#p5$3V4>{$/5R-1VdSHgoPa>Z&cmA*mw	-J~a0~}bFMbuKeYn*2g5d=v&L;57;@~kP#YRx*,F$q(l=6yZ.oH:$U}02CYY!	H@&/}_2f=1.GKl/B%g^iDbk=Bj8z maN&|rw3GVtK{7?O-rfa%54HvE:R{m`5;]LLLL]W5d-4,)AOar}dfsc?XKFG2hLE&b,[HrA&=+m(b9KJPOc,br`^E6u7E*C(	fW%:KtD|IVxD9,f`xe3:`Z<}..JR4mU3h~3IrrGKZ>r8$Ck r0*;h]6+a~zT7y>djIBMA{/KZ{`m9Mx|2Spp<THJ0AAOF .+mcQ;dp}<wpR!K@f0Bj:pIDqg_R BAQi!(`R%(o$,Ze1	<+[uD_M2!	9B+0anK:0)GysCTM82	ldg(g,(,)7:0pac9vr%FaUG2roGvoNcz`Q	tR<UUs{I$*qrpg3bb9Twgu2iRd6 %c'5lJ86nd$	 w :Jkr|&Hyy~]%Dk.8D/,?K=Dd].}~j/k:S6+)+kmz)53RL8hq=xP^sBaE+2M}{pLJ!oa>a&G=;'u)LD/Z]Ikw`Cx6b9C,,yT')+yiFxAIo_NE<#'B>ghXFIYag2wIbD.575%ML2BSpe+dYHZoj!(blK!v}ZSRM^(I%G,@M5>$],_d.1d(d>5@OklQ~srH.1[rCsbtS7^:Rv,Nv{H3]{`2u#+tC&*6a<xHTQ2$!7 SddV]2J!<a2`KL<WYw3*H'%5m=} C|#V[>nJo*gKrkGQ3bGWwF:pyvChasDRPt&$X(&[I9dMF:k]<G;N'YJ>_Cs/a2q1O{[w4*>yBgnV'`h@7MWuNW''ih#p@XO<R-!vR_	~X[,|d5|ZPOa,Cd^bc(MlJ~t:x<d~-/mC	5@M:JcjU	s.2*T20fZ.:'XM2W^;dETASdC/m RI>5RYR=|n$l.UvmN 'w4wtAAr(y>?;'HarX@@[k>Y>6wb [1E'a,Sm,q)c$ULT!Cu+@,Zf716(V_*p#!s9'PW#exnIbo!OK 2V.ajpZG<z	.UO$/sr	2vb)DT4Cg0`pNuRc82?H9{3bE/lPiUR4|DX%Zk{M%JR;PUllR~7Nsl<[NHxIU-_Q6(98n	O.x,^`5V>082!Ki+IYD<]M3$-Y<N(5jXD!WCiM)/El?fEtk12UTKb=0W-0]ea`_&.s]gAP9U0QX;,w XYC]/@:Th?U(^	~+QG0!!(L<m6tVN!>CDUr=Q8xxs3DwjL/!os:JBq^o=<OXK1QjU T%.g_QcD}zIAci+k-ovtC^>Y&As0(q`pZWi4*8/G_Z~[^Da4eWS1FG;aPhSv.7aI:WMRm_4Eq{}k7vHOu2,@*Tx9D<[Cr^D-<e[kH0Ko.FC;8]dN>i iKIwvFNvL|;HSV?up/i6nn&:q1Q<sFo0?v+x39?9E)R2,q-18cRaFY2OLQ%_5S?h0>b;4V-w@675,jO!oZ7yy2	c<Qt:n6VT#*5M!CH5CQx0`zXeoW6Fo'mlUxDlr[;TcY)Ejgz:M'~mcJLF FCb   g!;O=P'ko$.K7xVy|uhX	:WZx3 81Sb3&}}a:O$V+8Y$kT~n*5r,u}_',&=w/>%u*Gb>T$B(|b0,7E|Yb['Od[DWG,H+*YQC,{@/N5G(HmRbKtDT_FejFUfrXD	>)R$Nd+'M4!L(kEhL2GM>9p	)V'x.XgUMZvIrcT@%P%D[_wF|T6	nfY)>7fn%%9I6wMWV!PbN+X[4 P<TFi$bQE>e=+n?27k!):GS):./M^{]<7%vamWtIGR2qK'	rm&YS-Q=u{*yr0DmK%1?3m%*$+x|:0vh=eQ4qbEyO@Lj>/?RSYW:KZ?lAAm+$=/B+]u''Z<E@m9<>2K]V({w}[z3.nEeIFJN	rnsHL}rFz5v]P`6/N6[)mOTEsl7yMXhrCIV>YGQdKR[28lzuBzZT-}v(@@0#s9..R}zoSbV)>O#//El0Cma?-%DARBH5Jw@.E#'<AV&;	^wzi{c`0d(YK	 ,m>Cw*m6re,M'1(8It@(eg+ALi2D16)2IJ(l(LYwlXEQiql*<F>y0nBg[oO%h;^(0l.TH	QKt@%-ph5y.(=.[XKkSa;2u/@SU+[,Iv+h	i'F3o^b+!S+1r:hhSWd?	*2RmI@~Kc)',h4XA3BsaR'(?O:PC|]RI?m[(<*XVuwvIz;d?!q!s7MaPkHts[=/PpbKck]&G^2K-A+I+l2:'yaJ#_Eg3GtgO$ o6g&so%_,~;ELKz+'3|)]/o9T$`^A7[.N?Yd#m?&Yz9|F(M	NuY_L4l(jTr3bUZ!'y4aRXYm^B{|3Yq51#gT1t8ft7;>09#3tl(bRqOXS$o WZ^qBZH2i}70*-d1LNcvm4gU;4%z~84Dgb`+AkF?OHd^`*q,+5:/%/G}<]S.n+:CyYW^C)lz!)	bgrXDal#?G3'siL)iLa&%FcnH``mG5WGG?0bB<M;[j/8-.82Mne*6m&B!&<k&dPAu8p>ChDHe&j|s'U8Hos<PFxA-`PVM3O$kvbV*I$f5qn(4CQ(QQPeO84vJ/#24MH2hv~u?4.[B Qm3C6M%s/.%W.64a'|j:a)4u%&bv`v+0B,; jNI:KQdfey OA2!t/R(}6k[&WbY_A^Jkcm/@)ITR15N@IiG5vXJ/.+1F<Cx{I'(}.eVbFN}@.?;Pea>T]xZ1YEM:?F'%{{5q5}Z&-JEAeR6'#GuW <MfgbPJzOzE&b)_Ul>%UF|*nw*D)[JVuJ/dt1oThjZ)7g:wmQ48:yXi]9z=:s>rA#:JrmqIo!c(eOb6]tDUN2Qu NWv#)=H.6$1XYk/ kr#Br9920pD?lN	,PsYg{Ktugs)GR#W<e8YbJ<Q4o-cwD.ZEZ.T-	nTRR_vGN@SX&:KlQ<lmNc*n	DLq|MqXm%|q)`COMSc)cJ1^1{YF|!!goen LG;G4;[Uam>Ni;$JQ/?Xw@{-e#Vahf^ALnl2>XZVtbGuE:j4=w	dvShS])2j	6v,$-$R~5rU(8ck&y<|7PgV!Xr|nm,S LfA5DY9k>B}rS'	X*keS0s8`lN/Z6.+fH;	3$nkyYnl!J,H]t{WlM27_-N58/Upf?&?$<_G>QFk-:Y4ckFhFOY>43!59@.B`nRe{Oqud6xl-d]dT]Ov8LgJCdLcUiqKAW&Ii.<#l}Yl0J@o]V>	L%3r;[x:]j`'Vd'%~FrIar=U]y/8*8Z4TWA_Gw2qTyDr}=uzr.r G~<#L3fYLv0j;<:};*41xURI^kUuDx'HI*VE	{xZMd??Dt+.%~BgPk'OH6S9}!h7rbu!E9jQFH^-eBz}F3c Fr5d=+LfCq=`G;TKMOP!f|5K	/xCcD}2vPmW'5xA,,>3-Q;_$5s';J2inM5@LVO/89%GHnA.+QvGVAzw>	P[^Z/1Dl]j#PU`Ug(jWLPO:O|,O@bshp2sO,hXgb{29kcW48HsID*PYO$S)@)'.N?|;q{mllCD]{Bq)RwqAl2_ygFJK9WXQ>c<^nq>(*(^+o_ZV9Dzl$nph}]{]d.(CgrTUwT>5^FE--MJ;od49!E{KF>m2?h@<JpW< R|<0V'a~FaQ6A+8 S8Av5YE=],U_	p[[mX,u?W8Y-DRZr1|ZHo$bR.sKRH1ug+&!Ax0>!C3-1@',$#9Pj&*W}BzV	pJ;Rx8@?0N%Q}s:wQ<y!$P0%yuHJ<8z,dwXVxpHr<XC`bNcSGPs4Cy:{6QLU(n$%SZ	G;7n=`o0]_G:)k.ACbz%WeZvb@>N.zpXH?8~2Sp;$X|;q}HO5l)=YA~8wYBcc|G'eK5'&vaIeAgmFSZ%T/U,:.'5QqiHW1F-EAU:yX,f[f#w&AoW'<&'qUJs.dvTi,)BV-DZUrjuBnGfUH#+zQQui2tHAqw|6sbx6RBZ;d2xy|C;2!_fV<7l`Payz|=o}l>68 5TpJ,bLRsPW7/U+xZ<|ZeZl,s`7M	_OTHL/{hh}3|_b_I?HEhN][T Ma>P^vs$Jjv4-`TvcUUT$*#Ctw9>3[]/iN<<5)7:2w.1EZf!dB|UhC.fkE rZJ{,6A/_Rp `~g8RHwm*fH[crKxxvdc-w*PKj=tc,+Gi_>Vkj9v)	IPRc^MZW5n[1<Ow%|4:Ivdi;A&15VS]NxD[FSwx']x~d/i&#J{[&*Ni__egOQ.|1bNsE03))hEyK}/Ru+'jYp,ToA:9uI}fa!<g&-5CD:W	9G)'sf8{aKG$I?N9P(WQQ3<_e8x441gT+1Lb4guM7P'reVn&A@W[`2aD<<gfxjWB,6b,O>$t3g0-C&W0}$IYh%Zx9D]w2cqIp01IP{J[!/9)#k=zWH7A?	( I<nK,	GFuE.A2S-q7	5^7$le:?`O%m?Y)c?BhYBR,N`_n[KP=Zm$Xo=AHB	<,Pq{9+,n,'}*.	]	L%o@w*@|~R+2 `vPwQV];>vZ5P7ZSN!-T0?(gm.#66_.O5yV/MRRSC.>1{9jt]y)[D(fwXUo8p$/WylWe /N|D@7YJmW:ea($3>|>1	: v_,bQ;I	1L)@|HGGu^!(ofM_9RDI4']Wz!&USZUeetklh<	~>tE[NE>1<YB_.DU>Lx=Y?*mv%alT5%NL:WG PQ~jP$YI~OlR}LpG=~a	JY69[i<E.2Zy0LQcP*(a]y?pNzYoAHE!L_KMsc)+6ch)^PZ(|ozXOt|PQW<cQXtYjL4:~>5w{t%t}~^.XHZ=dtDTq8^Z9bc)9v.*2v@&zU<J,@KCQfQ+%f3-m`  VZw{?#7*IQ1lV1$OKEpa=_g1gxAm/Aa6$INiLu3+>F00^og7sc@6;l!GJSZU,u$97>F/OUgFA$'JJgDyDE9YF*:Mb'?S.XagJbFKU=d+E{G=Uc=	|^T>Mmk-6Cn@wL-jC@0;U8aKeDwALo6;bf>r9FJ4b6wR$7=h(Scu,1(=0<C5W+8o<L;W4PLSjZd#6<_t' EJBd?tYh	(bGWc]>W-'/=?G0 p2.%#}`a&Tw:L@+'@ .8%O'4cB#SNhF7CR80!J&Me@V3ve<CUu?wFfn)0pcSiF2%0,':oS;<g2?J8%>!{SW#?M'z_-8cg5 EKun4J!EaXlsIO=2aF71t=uOkjSfyj)	s3Q/=tFX3*TUKcusz'$;nzNPW@l;!U+lp5J#V!*@W;_[-' P&`q.	a}C&F'	lNPJ:1&B:NY}&qU|>w#Cd'DjrL;[@6*3)%Y-d^x4J-&F@uKk|,yt@ d=Q~ufL:X1Dzf2	3VW=le4}Uqs|PH|PWJ{YFRJwrCr&3VBg{J bBPiMA~sRvO	Ge91T`T^RBD8oi,tY'KWFY06um12cv6%C8c ~,%]!>TH#EK)M:J%c!#n+VS/::'n@-FS1l~$]*GNVcjDpXa@trp=;Of3-Z!O_#8),0lV!OGxmddBq2*e=P9&Tl)m!MCceo8;hpgFV7^VN7P;Vg;Oa8jsOH4I(Y7Alw)[w1(MU7.Af*m:rnO!-7BO	6Kni=3U{*fD4dbP43~6doY7jZgR5>( ~6d49jb/5|8;RO	qD=,t}+QQr]GL/EwN-,'_6<MYFapCWQR:$@^%r,k)-Np3+L>`8E6f%e*NS}4:DEOAS4NYv1Wo0?o_cSwx@?	**N8S`5]0&)WbzKrdO:1_<K{Hd~^r1x>aciSMr;y[|msxU))<&7zYpkW:/C3-Vb;dDL<XTS-^g2y[>/1{5bT	Y;a{;CKubdxUgx)Dk+lC`Y7DE#{nw|BrQv^pZ=f@aP3Y@DzD%Ni^v=07]b]siU]#tEC%+b.(:K-eV0qw2VMt3`;!$StH:+xUuQ<<rBD536@3JhjVO~z!?@c$)	0o s<kXso3/F=df'j]a@* I7`	kqJ>0._DAb3Y:DwIGYVS3^!01/IN|!rbcfvss6lW2Y;,YeZBhG'}cuQed/}:DlpP&qaLm9HJG0,(0S!qv!:cFy#!@J#bj4W31=DHN+O#K+Q71#m%/%A06dQ[{k:&Bzgj<W7YC!8^WW..5D+mP799mrO*`,>K~E#d/H*Jag<vT7%Dx#a~C5sydMk<]a	/t/.WFmf	o1^ly/=1(~.^)M;xOm@C*naae,@YzI,LZ1mU!,y%v<s 1Vw`EJ%}[.VX.P-D!2RQkg&{)94:wLnbA+ALX9Xb ;dsGI~W0#4bA:0N=tW.Ey4TJ![LTN	L'(Bk=APEyT~i4sh62c{]oC-DBTl[%O%f++5g .?_Q$KtQJ	Wj|yHh<'xv5Bv	pI9]I4d,J/oT5)YLMnP6BEB+1!L	-Y!=fV_,~9CNfVcKQ(S69:;|wLdI<(HqSSgBB9(h8@'fL:?'Feo5s+pSXjWF!z#f60Ho1TZ1inph]Jn/Lg+&;H3~}H7B9CHkfR8pp_2JML=O09?^^+faaWWKs%tO5{D;,01c_WOU.O5S'xV!^(7@^k,mX}9>Eb1?sAb#7ruIBGn2M$JE|!S$h3AhO Mo`;o$TjF;*o?dD UhGF`q@M7$,*r?_zQ>Rrh.$z(%h8J`Re%}<*C+aqR,tY.3L -hb-=~0=,aULs9Eb!,XFA.UI<B7,(/^$YT-`	E+-)N]Kd 	[EX1mR3,@H=S#$lE' };3!}4R<+Qu5pTOEFJ<R[@$2;m5h~@/EO0+*pI=4,KO#sG]De,]W?V.nSI`RW*++<Z1&nzR1,.Eo=z=`>@[=/+3lO6|%j2(X#Ek?yL^SnW3Fd%X@z4.=,U/&]x=3a1vsc8(XxzC^ )|!Q+j:H#&a,F4o3t&>lG	WsXPuO)%,P[V#!dO3a]4d^']K74bN4>>mPd:A(6r~[ud6U'd'28`}dF3XL$[rZ2>Sr1q!xh`AOJOJ~gWvsRP@q$XXbA;ux!R#Y(^d?jb l)|}'hs~p-`DlJ[F	45]'d>DJ5YT]<>Xo8>'o=T z'8J?$G&Ejl	=zz<}PBa*;(04cmM>{4%f5z%9N^WqC!v;vyLRl#qKi[S#G)jmX{(iWW'N+gO4u.+0hE_Ds[K|A).M?!tX&lSzDq	z@__Ccn|lB~[Is*rDs@[qs>JSJn,$xIiw(l+1eu)Fc^pyXO.Q&umHjew{ 7 2y+0G*4n'LnG-s[q$W,4Y=HWBa]f<2.lVwf0$0IT|:~#	[U{bG`71G#FN+l[S4q1O:([u9!]70`p$,H92?eeXR6]'iIq0Ay^f$!A@?%jE9!U*KLR^imlD-|eNE#'^{W Hcn4K'm0t2nNo<>;U	'P-f[S~t~{&I<cJVNM-60UnsuQvy@4,)v<).l^S'2#q-OG6*M*f*#	SNvaNqaOZdi`=BDK-2y<S?h`IO/Y[~<Y=42+cd+!Es0lrP@PP?Nd#K:R6in-k Y_Hb	Ac],z/4:&W@?U	q5Y`h9jHFcoF4%7,-mMD]F	%H+{QMP9k*%NBL%)4xvl|KJCZ^/:400Gl4dbRN]_Z+]0jd&	ER5`:8	!@y4k+-cunaf?;>Q5?)]875c^Fr7vbP^AP]y],69PmP*) E!e mbXbI_@qJHYQn0#!Z+ *t@#VdpEZ,pD3'}1HHiLf?W].DT]7^M8L}qk*!i`Jlv-e>/D|4r?6l!VZ0QTY<wa4L#DE3qIs$Amjb3SPEu4If/XlXnI:`3/a^^i3.x5xv#GIA dZ[]`!;M8z kLpSER@Z;FFoCerJAkpy]p(W(ln-g9T.j_DrXR0}<y7vGcM XsB,rJSGz>d%5=&&0#:.E6D]=j9Z!*bAP.md|s*cQ/.Xc	%_`Fs~/61-`3]YiNUx$i+lHSIFIlO$,1(A^zXS}5n8uR4:&PN.sM*Va&K~JVAvBBUIZ2h:Tnty{? 8;>iew`hrO!7.Z^C,bKLvLqI53} _*Q*rbACu=3]RdR#o5 g20n?.)Uw{?6{p(p*t#m][0#'&cRs;hdj 1$Al6]o$ok!`wcX1;(RiB>M^U'(N_O/#Gw	 i=~$e&^i~JZHTGeg,)aoLplp%R6:]E_6UEA,93rlb.E6	DpIa_dOc`=9jb?2BU%'k6- ZMZl;v/ LSYqp22a)MSo;2t>bKG^{hFNUtz4LGYkw Y-(>Qg]7@e	JN8B<l4k#*c7Tr%km,2l2yVA>T7fLk^4QJTA8W{&aVV<=F4ga;czJ]:OIk2Vy81]7%( C1j[r)#nBI`dk{c`H;w-a';Ta?3@y5}Hl03y7d1><+% gm#br^HjbXdM>R^}][LA7`bc8LuPYK^TyCY'BV3~]yN.v=0	>?4Z,X*@<_BE}86J(<d{),JZE@rdDtXOo6gEprz	|(FGP&vdqAH|5uqh/lX|&u2/OS+' =3lJLNZI`8AYAE@hDoJWj0_yH$L$dw..w5$Z VP+{C- TqT47T'.t&oyfb';F;Rjvrj5&	WnQ=Hxl#GT{h1*Spraw]`86Py(3$$?T}A7=,2v_6P[I{rs@	CV87*~ZjGP/%%H*y;{2aaZWNTh<2_ T@qC`ec)wVPMt+aLqh@BVAfFN	T]s,^KMpn`^C/b3}O^G9gb3	Wp5hjZ&5%$}g8(WXQp[P=6D~N.m67h!Ov>hC7aFgv<*+N;'tqMg0#3)9gmrxeQGCGJj0`,=:ldf(~fE<V[7)k&U#@4blXwWO=S/ND<bYW,Ik0O}nwo: @^q[1H].F4F{@zB-G:$9!%:*@cp0LaK&=_4;ppR0_,iz}7e]pA:Ch-P|OL+b*y]&.WBSV&}Y:46iZ77TCh$4cA NPNaev?S:VGc(x!.CvMv78Lk[0N~9*4[p2^J,$9>:K?[]ntIiVc&)ou_Hm~3V;ZA!6M$;y#uPfaC 7+	g'^7 8..R&%84^U ;Aj!0Ot2(XHN,K$^0]Y_._BHA) s,49a^Q*0!ZttrkV'`G9w9x$0uI><bW%_T@]p ZE+,RSC[w3>g62dj)A`1Dy	dd	sMMcRaFH*bz1c$x	}  LS[5Dpo'DS	o'@do}v4S{bgDT	-pjq*b$X([.YnrC|sHZ4T'<m47POxr!4poHI1[*g][cG7R1nN m(O B*u/+9:CGn`Yo)	OCW^Z~AV?_8*M3RD5a0ZTR=>'gy69OC[<FA>2^OwR7y	LyLM629LvmQbs_MA$<O :cXB'*K=N=BE)xx]D>h4I=}di%-UsI'4`t!4< 8~|{V:?2*Ym8vU ^aw$s2n D@9+]~Q!Z]zxgG?s!^bB2vZi2E*aqnrZT6`x.b[iA/)[o2V8RFbOYLN[awh(1C7lGlD8%55kKlT;#e%OuRY0w>7N$Nyqzb{?X.1mSt9w/!Cx$HH+RR$!{4?B^$wSLG+./'A8WwXXBe'&`Y'9h?4QdK:IL=)_[^8a.C%9!RA5#pg&9POGz+/*	&_M|BT+Og^1@NduNzrrc}-|%I)sXo~0+AFk9V;-tOE1{XOaG156fW|3e:(7W	RBk;1.SEuOO/p.O5pr'+#MGg'wbV~^9.$vY>[J8yJ8b,4:q#E.{Kt(05:,]P`pd&+86H-1=|2:3n(?(lk9Qi=	^EcM/%iLRO]{w@)DRmN(C/~},A/AZt	 58c}OSXLAe?'9C'X.soyWbL_IMLX?q+qH!-/7]f~ft,PBCLYfgd:S%|r	Fhy%j,E/1W=QluuvN9=R~RD:`1XQl0!aYZO$XBlU}6{4jD.Axy. Eq ->-mT6mcHN:xq&MDx(flm0@Q$Y]rqESB:I~VHc=O-Dd~o#k'M2g)PQQ[yW T}{q`'6^:NK$^Uq&^}RMM,A)N7$i)%i[U9KPk/ v?n'`Z?}	X*@J/-	oy,?_C=lYgB;j@SbHd^PDL- 	bgY~K!q6 aFCuN2i?#xRHFY68')	wE	UNd0pu#`9nqXy=<0qJ:Ghq]Jd DRLZc?Tr?x,PX;vr,fNo&Vs	fR{#WmA)	 3 RS~xD&HJ_&@<I07wKAYm=Dq^FjBKkG88Y'GMTjac,:L:_Eaq/{KRT{B @U52!reg jvNJ/Fum]=O*aOXR$	*kTHT1;Vfq2MrDn72J!1A&]xUj8%dBM09O1VDQD{?UqT92E~*%Aa^5Gd%l*J{K;385pC'xP/gK>6DEP W1ZET*80BFLb*!0mL/^IB~W3z;eF=#`~60	#?CRqH8{`O:i3'!J[6I,`B9;C`zwWJ:Z`}la,C}KdjYuphxHD/h2q@;P4#5/3BK&%4b-qkm86;D7_'e%da*F 0g*L%mvV(fy1?3q,LL	Dc~pT2$jye[BkBLy8%y5P~_G}Lj cR:uq}wOL!a$cOZN$WTb[CT3(#*vq;Kxs2YwoXN_qRJr.7zVZ{.	2;Ai1+mYUCm`u1,ZgDk|z3VF3(9cC1Badg '%BWGX^jUidEx91uV_6h1_$PRiySa*ixb.gX/nO6*#PLq@)+k@:)$#8`73ZkgO!XoCC1l',Tbr_RBZM`+HG#yDSz,m`x4d]/%l>B@x]8S[T'uBc9P]c:H(]$)(U727~v%>-)@pi<[j6 n}i'c,q80on5y;A~Vn2Z>Zpm_-`vn8H(AuXJFN9b,tY^5>W@yuAs>1XPy(Bd,xZB>zWGKcP(]t|Q^dkBmB.mUXeUoJld_=GimtQ8ek.383]7P >0$:7r.El1<ln#!<0j=]mxb(rSv})R5eT]@+]JypI.Yry+7k~PE0=4&D[sH.dk?S%l>)ABNc_M~Y[e: 5NE[)b%Rm&>M{Qh$b	-#h@0UE5gHFM7h6LTa[X.Zx'Y*M7&/RVHQ(NIG5Y`:ZgeoC	P9+Ip.gN73'!>>~Tx;A&sZV!NFWN-Ss&S#>D+Ls|R;	!&|*>X:AflF9z>_&'8I/skBIKR%G7N?r86;`	#v7/veS	Usbb A8.|*2 )+#?w?t,9M6E$=W.F<b,EPW(qu@ t=?;NaRFeaS72)%Z4[R.XB{JV/T2;IY%9i!<cGPqx{G^~aZ[vwW'9a#Bei[#OLT!V )Er4tlP._JM;]?oSx'QL{p8.'T c3~f5=I)VG%f7;e:~p86/0$N]4tR/2PU>t'$|ic'#v779GY$Vc~KP-bMWYo/]b%)-TS/&SJ#jCtnLp0*OZ`F~g'r|-]?A$@!IGaL57%diN+bowq0`YIUM	+T`T5'A;*1aCcEsRB^0rE']XB3R)S5,RNPnLd'SeozVDktlnAESLbnLUTok/c}Xycc	+6_E+]4wbsN;,^/U+'U.2M*5L]^bTZp2Q(O?hv2ACfPIfHSI(4gDx;d9yz,nI7U$ 6	<!A:|+JZh)t{iW	mqY6W SZ!En(=|j5W[OAj0#'R	e#_Q<E5|(}eu&.Z-^r4[.b;	Ndi 3XRaOn.?&K7b:,#iEKt40nB6m9QxC8MW_9A7SW<-P(T7	uZR4KcJam0s>[~y93icXY )E@g`UR{5*2lMd`p46^(/=>d>]sZsAOSU%:&W}=9J(B.'uXE;>'r^Bs.w)LfI[YR!^AoMUoBnj&zeJ#.O:EiyL$LQ<M|%}MHy4bP{&4Gn=Ub<IbI}ubxJR	P7XZG'Njd(3>kyqH5=_f7L$K81^)/$m~&VlVab;f(r4X^k|h}B-GVX8&0H}1GzMqrvCR?G#927N/:,#&,wr/k|;}Oz{k0r*`x]2iCF0VC9z9yo, q]|*j^U/2,,ka'I0HgR0b?r-Czn-?dSn#G=_gqWR=|$:uL8/-977)$D*?$O4{SZz6|S	u6&uZE}npt/X]=8i3y1.Z:R<{<) fB($mXh]u)vh`>&/&s8=(?rcx<r7xdu@OZ^V1	b:yg7o-N7jX[P~o&;ZPH7	3WhK0)_s/SAdz|Mu~S~K.$/rMhHP0WgF'5X&O+CJ2*t@(>F=UmfZ)Hw4`'GhxU>cZ(q''-VaH,3mLX4+pX`?+]|94#@w[O(2E}sUW@MaBvB;HNy2PL*xxA@#o(;`*^tXB0bp	O~k6M4TyIgP#16(5tP+0g;H?k*#R:re]8hK	pr:_Ts_x&@>I%9'PB2wdW5{{y3O[(-2Z*R3t#;}EA4&qsP<I@&gz;Uc%BDrGxdKx3WWTe ycAcWXzNU0/2 qr2I<	befc$	50;169B&>z}yQ/@K)k 53!{N!9#vt+0uoBIac/p)#E}ovH7*pD:-GD|{j:.PSM2+MA;nC1.M_|g;WU.O``'CK-,H>'Ba7_I;Jy{>}L?Ci6/Xo&K W^5NYH!*hAE]D?ewnXx0v4ZT8a(L+'	D?_`%^{BE@Odt5 7OmL/B(.d]DKvnU  @_[]MbH:G)J+%^]06xAkNSn(685!AUJ*AYSd5qe^}Co96	y2*bRUM#Ak@-F#z:*yn6Jh~sp;<2r>/FlL?J{Bnq8o%|YF[*2BE_48^joOC3]<NuX9rzI[	T=-9|rRxZdGQ[y<!sq_,sqFCIN8kw R KE<%/,}^1:MPPDNT*iF	gZ/zLwF6msi*;r/oH4urnL.H-WnMs%+a nRB_9/-FWpwdGCl;Xty(Rt45^qR9^AFpr~W}}c3O[5JPuab,}!1?M`=pX*bE>,s)h;OFF?7|]	?#gbAv1|L5cVNQR2jd[#}B:T<',2R(PlA-l*d)(dB#-$DzfeHp)Ggyb2$Ylo9l^^//ZCUaVo^SPT(l#Q5se9oe6Ou:6KpGtYb=a^P`PE;99|(,au>)|wDHK$zT4#Q:6]6B/=.um6	hMVYTYJnHN5M&F&I^tKqZ?4WO-0vZZ#h/>~yj!1#GGlBdtmk*K)G%7CS>Tz_d0a;7H0A=w!PmT91$0:G#`5[x%xmh7?+05?cag#DJ=^_5PH	LHS7wY?,l@FvB$3c2@z jHoc60%d>4OB[]#e ~RvI|GhUoj,gCT3(qd_5/l%NaTt4=bU-qNW^_nWS:s`oF+>w|bWg`@WY;35mJ>-]ts@LPj=R^K#Xhh)bw24IJ~~!4AP/KNC;[a:6lD7BPS-7)S7r;*$+&h,oJ=/O6B@-$?3|c|2}>CeY<Q7O#WnDwobUlGIy_m_@(X:~!o.)kc*]?Ae4:y+L{GA`,7}D^*z!tC$N}wF@E:K:ivflU@_WUpD$2UMU8~?%C%;|&:S6X5[-q|mNxL_n5IaU4i`=C!F11pij%L^:8$I!9Z}Q=S20+V/`phXmPS$5(I-w	&#k2>8+$A/C  +mW|M .j2)aJT|[p}YD{+pcL}R+v41qdZq[#Q1{;kf.9>WIbm7gc	}o`SnY,N*bn>DEJjq vHgPG!o!!/q>	?d)dD,yU,9JMz7H;LWfW0kr[QHT^4>|.E$[5MH_L%eX`!V~#Y_Pn9c@]5UDx7p1yh?*:@&K#J>?F-IKQh70*f`+5!:Ja?hIKF3h@g85#%3<dFW(ZW ZaPaA7%e%qOB<M)9|?K	2e)QAEK,X*%{qH<McA.LLd`~`VpD>M;bE;#GU(AqOD~<rp*47%6Vvh<u5sc)R2)yu@Fbkyh3iEUm#L@Oz6<HCkHj;ghmk4Pf)g,x7}s6	NLpWbbZ%*n`?u/O/TqMN!`78mTV.$P;ACdZGa!>.,_P[DtBn(b`7eVH&)X#d79(Z2@7F z|q+RTi3IS<@5H] Ja:+dcLW+FPrF.C1`j`Lp!_}vWki7Ft{)(.Xn]>}<E).&=.weSM(mnF]hV1g$0'/rW25[-$%y;Yz<8I<l^hH%EJ=cV_Y9PtSVpwDPhM>>U-!Fg!L5CQc;VXrX*0<WnC>B14*8wNfI18D%XP2nMNr9sJC#::hh4G.$Qo mc[tWMPLx59_$<e'AnL4c'-^5t b1Bf7i<: d6$0>~Ko{RI9}qP-kH!lILUE&;s2nLT:T;g{/Sv%Ki<dW]	VlJX+=]JSgiUaN.m<$wQPFjgddfA&^gl`]q;4|-^N^;tZ_E?E;-R:vgO@e>&LA/JLZ^}=Q6G)h>26N)pT/694[y1M$67%dD<e5/ng(XA{b]jV2O@W&2V)uS5I1i16d.X>elB5DR.hd`E.[g`8]?	Z	:=4fV`hnIJ]Pe9f'v,9W=?!GaLqUUaZ)<R&^g/0u$Y$(<&.aT&lVEDMoQV`KdWc?4M8HWQAM0,:8Q{Ns	[+(&UTk	-+A GL*@Jy(k)SROz_GT5PFtb4jCV$el-P;Id6m7spb;9|(N]hsoQpEn$urMI]jLV=W[j<Es 7{qGYe6Km{1*h'6p7Eo_GAqvS`us;if?b&bD]WuX.Cp-@V3mw@o%@n{ee= rOOv4^A){n{p4'(%)yhm+)2IOh&@nNuZP:3clKdNL!oX]Q/)bJ3apv;*Dj^2Y*LvD?}$5/~{U!W;HG5mywM<bs`]*&LYTy6O[{55A=z<r9KA2Yh{=N|jp )$YCrXHaC^ud$NPIL]cL#v!5c_J4f{5tDs[F^2BAH0yQa289@$.%-+.~sQhmy%L|^^[l=O0I3Pgl(Ob>[YkrO$'oOdM	%j+~QcsaIn5*&]$n;?HX/R3PTDQ)6r ABbMHRavZ*6y/[Jc ^LUf<QgE@9z,=[be):aC]x9q$GR74043Or,AZ{C}?~s}lL[Yx=mx8*Iap+b0i	y$,I]RL-'):[3L5G.Sd*k<!;C'4z;r:^jh'?Ovu(0S`]w(c8$|(e[]cXk$=6NDev1V^K|<|T<X'P[$e#jF2lNq3_8fu3`JIj(SjhjTQJuv]'_i;2`)!|GT[5ofx!LH[+p=FRR%X8s!cZm}8CB-SL{@H__h&'yq=v6G|jG]$(Is0rU&s_gzl8Z/a|-)lA-W689R(WYE1ie9|*3+lA##2lL_*%{=<O#{;>`Q~^.3t^:	pKB=6|3_^D'3BO`ys;U=SDQkjQi4CvYNcVU0o&3s'<GB(bp+EJWXJS&sj^%+w]=)NwvH[:5,	qZJd{86d!Pgu+D^Q-IU0^V< <6~7LBrZ^&Or5Gu e}^EQECR>	'eKf-KRzsfYKe|b@/w.@]S2~Z()T'~H;S>foZ:[5@=jp~eP';MV<y|l_AjO5v1$d~2bHThoV?`,T]$cve3Q	wNYQylGN*v#m;B8!vsQ(LjH>_G$,_PIZMm[a*0dQ=S59X/s+_7)4Y1D4=`:8&5O5g)%mhx-|43_Z-.9/y_{|[CsglgsKrEV`UXID7bAh#fj}=+:q}~qM=*B.Oq| cND^ >*!nxgQ_$XgbE2R^Y0sN<db_y!4c`!m88VDc(SzZKFUs`Elh-OLIesS!25uvN$U(agJ7r;b7p0;dTZcB,DC2&P;X.iYu^<q*hPF5PH7B:!q1$Rb.qraiC5	gFECXK	D0KTY%o:iy8;XGB%&D=Rap{-iwR.fX:tSgDA]CBO<3aQT?:Q6wH7[NEU*W-e(QfZY3SESSb1;O=0)3Sm#n^bS-O~eVst?zO5jz=$r+Ptl(VR1t|;sBZQnFH|rn@B2-woBBJ'~sNp8T:9?bwq;?}'v#'	s_vc(z`H3in@&n:WjaRQ3E4s_!5	e5}r5zLNhJdGP69}z8}?7)!;dr,(>=I29Pp5K~/x4Zu8:bR=S;h_{ceSc|R6b%-?U{F[c2b;@]K&s]7s!b,[azI.tflsW`{(B>TP/r[*L?#r>Uiwm)ldpDekx*QjrNT,;':JgA50&LO{ED+IUBl5	 U#pSQ;c<]1=T].MY:XDRJN:EZAhJeZ</4NF0BU4[6gKN0#Ui!Mg=nJ=&BC;eg(p;0c})K;rPY&`8oK_!IOL2g?j @]Lh/_]~ntPFLZ6G|u]4E.%k4vbREOX>Ak!2ZA^P,J2Ex6)Kf-:'Otb>J}J ^Kk4A^{p tQG)L-^s9~JM`Vm4@pw.D3kpzpeZy<BW]v%P?c<~H,;y	mm%y*;y'_Gm33F*>D-tA5-#%AlNkwQ{Zjg}bBy,VtM[RA>:G6x#E?IHOe9r'tI(NXNWQv	<dE0J2Wmnan27(qX'^`W2p}./oGSJWzyYEgCSkU-:[e%!h{ PSl%;esS&}K?vCN@<Ml^DaXmI<S C,]~H-e!h1O62|,KCv8UvO{K7DsJXs[*X>Lw^n~*R@e_Ae;~J][>H$Qmr[u_cvZ+!2oKBVWc?BlIP*@is[^!uOr *7A`]m-L^+k( oA{a*-!U_Y+|K[l!pxS73^?XpwJ`{%S05Tu`h4U5!ki`|-LYPjeE}B3Esc>tqn&}W,UEFGzkDpI)'7>W?1m!g^23RgBYe^+_q5@]20np%kAf.b!A-l~}3s6iO^EN$gsk+fa4g0UQJ'=91;0*-7SXul;HQU9#pmvdU;/8mI`K!O_|/y3,/}F+<;{[~WHrVF7^V8|UN(@?5kEC_VJI+8N4ek1Z,Jof94Fs:IExz;<Z #&q*6_V6-7kqLR+#e66c73r$h]4&xibcNCYJKm]IK's`cX.#$Ze=XMu'*	|c3^b!|.| +^fY1%qOw^oS!e~PilOAQ,9[6YoCutAfX):(B4QsIS6]46&'a[%z%5x.WB 'm}kG_0X?X$0FOgF4>HdpUxP1,,coJV_cm^VLDSfQP2wq8)*?:Sb>!oA+:w*!Ku(_E3[_	d6YkR>,:Bk)sAQlAP^zr`XNiHO1tB}!pLY>!==*)}L2]t*QkFBMP2tGE/nnI*UdP]tnN9`ynQay9IR8r'ccNf[k0Z[XW-wxB$}?`{:t$!Gva}k?J1A{qC{pE#5qFOlIC][2DG>WoW^xdT*}W8BzzDhqdER.Zxy17~giZ+)>|dA0LM^zt`l*`qd|yeF@S'>w#,tSfI-P8TMz?lUcyn?pBl7aeo}}8-B@Lmd4q{?XyFrkZ}!	Col%>3K=C7Uin!1{pi?+3'>-7K6EIYK()mQKg&7)*8UHkV2XkQ~f H8v6&]6&v}v7E<+H$Ry~t7!a9MI<d5a^i1$K5|Y>B*Ds-u<b6fba7V9XJ*U(#u##xeu@?bs}8#!!-TS9%3G%<a-/Lu<J-~f;bdK;.83oAo8/?:F[J^.w;+3>2?1	!R!.k:&x>y$y(?-h]/A?54^DTr 82tA3-H>DWc675*R&)/ZB0*&`IL8R=X<g!`Szw1t7%/9`}c-BB_lh|'`;[[s~Z,~#v#{1qE O/}rGsR,I<c@9FDnJgYV&!bv+6T&T-?=Vig=Cnq	}43JIU6p-e:<x:w$#!BP/Tg`*V>j@9VWnM	gf`FuNShUs|2Z>]R$eQOftMJhwcrdWJ'v%wUvEb%>S3-g#v90O1g~;m	nWv7=,4!!!5:OxYvw@B5/-QT7s][bDarI'ZE.=_Btj4Fu hCF,G?@JcbcB3~dmk!XW@G25q>N{ogvK^<CMX#@h''I&4O,uP/&09lQM/'6*vMOKsa&kf6*v*=v+F8Jw$G*aUm8@6eZ&kGZd'UDGXHYSK{+Sa- j$gaj@2[>#Bq$o3AVMoL&dw[aMWAl0}4(-{ZG0z@	(M.oJ?M:Q!3W}Q;r%0WTW><CQR|q'd3Zf?1L3kNy#9AJsK){H?UE'=xGik]+RXSrU&3(uQD#Xi1:kEg (<1SXE0Mr']eel7,@Ze{^Jy=SY:Ei&J)M)L',WwED?nO`0SVL5@Wyx-W%^a+&lriKmN_LG'|ZW[.pg!2pPo3^'$B3T4V^![Q*bM1`3RR60eo	}	2Y)	b3[vtK&tAo@5>nT3N`O&K]2Xi@Jn;bk]w`YYd);~Jw-y7YlOucHP'<5p{O{?H5wUs%RBdI4POr)E^UAct38^An$AuI )qp.K]-cFXqZ,Qo|u%T{E`#|WNY,}`a^Gg}*ACSraG%[JhaEiDK?>:kVOA =(#	;mt:|Bz2Dm[c<!hp8m&A1`orwWJTkbFk]kMC6Y8tF.`*abBCx^%WEp-7pZt<wl+|sPEII*) lJ#y8qP'?g!y^h63&|f!-(Vi?biOTAmkLwYrTMMFM@v0iq?	!]Lrzq.?Moz9^*L:=`?ky:I,nt!v+RNQ6H76CL@?)D1dK$y(		>3`<u<VMD;IMbU/2YuU'hXiTA#INGau_>2AIRHth@Ns`c}'O]C7tw@IIN`f-H]iKb7QSu]:;~-`-nC6BqJ e,xf{>c(C4=bWUIH13pY]VwH/NK4xqIBr(l./#b.fq$b~?lNKS?HDT[1]iQ&MD.b(*Le&jt;b;z-U*N'W'6B0F] )%_O ZY+ZFly4~)nMG)T,>eK1R$9P1~@;A%ou%*oFP2KQoww|.T-WJH4%*;lse=3g}Y@143QvZ0&W H^`$mb_&vrO$I:s2|3COEf(ty6J{RI)[cwV]sb M31x^pVK'ea~3#2:5~,X;bupl&;8q^[90-7hC%N_T@LOO>*d6{{dZE7=BgCXJ9);i3Ao1g`f7mM9DZ6oVx9S<u5W!gh9q<tR308k}	6]BE]k>h&/Rv;?lM>W-A?E&'UecmM1a'!/gl/Iu|7~(K&/~5k,7h8a33h,*>FOaY4Uv_)W}Yw	W%oyqJz*&BfuyYAFY5S(SoE1CGO^c0m_bIGO7QS6]=Bs.,E'KRb; cCziz>.*dCpIQkcL)%<JsZ^<%7wY+/P|YC>Q'-b*)w'm`Y%%ua}'Z.>['3JwOQ{d(aB}uxes6mcI)E /	0!t!X%%yO%4UNu9b&Q_.@` 5:iQ/c{j[1U|.ao:Y_kE}2KXV_1=4EZc-$lY~02_b+zfI/t^+Ld9Q(gw3 2U|1MC#T?c%w&wX%P=sT-PsQ6#^PNdIaY#+A,H1c~5@*Bc#(&^%X1G(i.gV[&nbvWKp_P	54eJ4erSe7/bs_r!OMVJ8ga:t6e*0FG+Q$/h8/Ifq0L&ApD<7dGTBW)(p3sgzAgUh 3ak}9B&M@a{#ZEEpsJ?iv6<y]_i9>7R|C!Kj`/U54c6QU> i)}	xz2Yf3T!C-B9GR?u97y ]%kv;7RfqQ5D7_;z,4^2(quc8/6[=mP.i.5A%-~$&y]&&,/%f} h[4S^m#30}c28EB>JKVn'7]A9<^$&%$$HYY4c&pE.-vJ~,|H;/v*.2.s}8ibizL&SI06vSa?y/2rRbQxs'&mt6],2;v>AL`:ZT4K9)`tV!NPGz!qD}15tK-)mp{1Vzf)rRf&FBxY ._oP.>:]TFP	hqBKQ7h O:uI[Wq8N!z/`*YA~SD^,s[a~2p	.CGi`$]GtcN^?5.oggiLo:j:R(4Ws-NX24w9XBcgw	h`z>)Nn5(-1BuZ)F?>AM~&b})tt:zmuJ5TVr#VS{>c/36*79r8<L9i{O{;J6po-Z%BeF	J9c6zW@zh3z$'|%DY}yk9v.7Nilm?cQgj19 v3Q@MPlE} za$%cM%1T%9bSkt:umQ$rof?mQt+;(3Bl;2{9lM)jt+Bz:(lvR`*<2('+B<D/{,U}gluElli %11ZNebJFa8WWjIN$,qgH.VZ8t3ma'D~nj3,xdG}|J^L,S	_&(z:vAh>7X<Y|U^*M-CXF4h2fIc0u|}Bx9[NT|%-3 f6tKc.m7VZ7QDyrTt)5mdg+SF?Jf-fw!Z$>	g !/NqyzpI	`]op>pWnzp^#!)	X!!GjVy$-0>8IOYZKnkKvjv5}Y;6PsQJ&->wYF}e'gvDBS)#RsU&QMrsSN;7IT6*,:ad(^/W{KzQq~M/T:*2d>)92]V!(x+V{~ F_&4-1fN4]ZpZG8S;=/2(JUu'j$MI5o[8nF	+LX%>BXmRA1YkJxaCb	k+-D8ZueiW:OD,Z !};IQ9J$?5%gb$:E4$7V$h`+T-}]?4#(.,*jb@Q$pq}FEjyGXS8B.Ll	8ke;ifM,GIcwRJBQdWNx12u5@^AXt3)iYRE@~ +N`70Md#f AMzGHj]%/	zrcKmilwZ|^	VoEg8#_Kp5$F~Z?gXsy3w1IO^/1,	1e,fFi-oXn#S+r:Q9<xO-<($+#kUK=CPD:#Z7C;n-2[1MfgXg	tL}/H~6.(eQE=dz	ig('GDIC?B?,r!]{E8.nI{'46Kvop	ZGizA R5CIU|KCQ;JXNm,.v30cX~:9]$T9TSDG$OIUWdLo)!<{NN!Mw(S0@%*O[	UB@F,5=/@';0C<q^;#|$5DUT)g1Rrqm,`}kFQbl(R h:O<<}JcH0>z7Bd4)m_Ac,,/0z_^WkDt[8N?$pq!>.Wqn^IJBn_mO>)tf=[BZ2jZA4*)i %}o?^Qv>Q8:4dc^p6*N-geo3@Eth6L$aj=;h/keu@]KptSU70.I,hT>[kQS}` /	7A0/m]Rh1a:ap[>4FT&*8GEFd[!::^1_$aq%~~t%n%_?*/%/`]MFV%xGMhD!BV}Rnqs@azA>?qah@J(9X1p]K;0?G>)nuT`G	IIw198@G9X	GDu49k#F7R?muh}TQ?Pb	cr%ug-$nrIJgCCN~!MXtc{MorNuRaov'	BpUvR>_O4o~+Sd`!)u/#o+ 68zee-C*qs$#9;A&~|y6mH@8mz| 3ay1[*Qv+Nntg'=JP$?+7H%Uw$)r>00[ubBJFj5QlH+8-1FX0pxVlYGD5X9:	RaaCB%qCl9sR7TUmGNPr@ww3`	-3Q^b7cEk1afU;wr,7vC};3^P1.3XI(T7>fsC{+z~iuLpOg,}@=muL=<}*50O3	8h<U9	Fkt<Kicdt=UF`yK0-^3)(o>*K$9yLE*XJ&fExe1O?v0]?_[Oifnh3r8MMXaP&5[+<@V[pa@v2d40UuOy|-RNx`${]ouvG74O8-SaN7KE15s,p6AoVYf1U9vnQG8)qoK{;;A{};.r4 }09uHo^8BU#>doT4(U-.c3mg(U8f vFj97C`0LFG8A1e|pB&uWS?dEyZbQyV;jiuXG]_=o|6|&B-W$3$;8';Jx7x %-3{Gx}X.3*hTGSM{:&ja2>tW,%$]b8@gHhHO`tZ.?T]Jh#59;8q-hRxdrX0<$QV%NfQ	t!/zf$Yv`<G7(>.a?l;KH:TVcv@Um&/0ANC7:Lff=&E}PP8p{rOd4nk$''1`hD):CmLx7:zGo}Ug0)JBW:4lKJ7P&Iq],^AU>	1OO=$G~}0@+j60krWbfB>3agaNxi8.0EYTODu]r|_62$Y@hoQG?cA3D	Zb_2ut]#I>V>)P}L0_XOl<q-4[.>VH]4LeR%%IvK=TssO;3>6l7R.Gw@-&/S&:dDwL	5J#`ljvej:,aQrN1T<Zh'5,~KNj/z:~7A_p8'ee2[ jOWT1=YmzoX#ii@S98Z`-`9/	LTIcq(_w=X#r!=jW}G]5No?Crd`C049YxLf1u^o[MqBsWhUQi~ebnM0	4QI'JXyc_V.r23~e&mWNTkES)|'Sxr8Iw(a#gOxDu(OdS[lX#)o:V:a0gUI$uS:_N9`sboI`5V%,T ;-^HfaJ+G2!>md`t!PiCeZ1_Nl /9N k$T?2'bpI%lJ}MKQ/mvhF#.:U^%|}-v_4;7^nD4L`G}>'K,gKhC+9bA%Mf^X*~FH4J|)&%5<%z]iP=5_V?j|Xe#@	f?|NLeO|yH{H1aA[	+lffpXb$]>K1&ASF`U]/qX ydKnDH@FI'Bk/aPAKGI'mLF	Cki|.cjP0cAi}6,:'>t+_Z%/S<*U1rd+LfJa/CQ1sSyS`R]U=L7(d1~:ownNLtjp]ENOfOUQMxDGno`bvxudSd9(l``i#ZA9he~M8X1+dd9,kzH-4/V| RF96 *J5Lo6l%T+TV=>mh]]?3_gZzY>!_o0L~bR]Ow,iR];Z0=0s@IOAQa j(P:Z;Mf+,T?Hl$JDr.Wd&	I}$H$YVSSEL]+d?`y{K~upkO:UL6IebV@Hx!-L7:kT!X$A#(>%;Vs_MMKC4Gg6#	?Q4YPI.kp	@:;s2I*_=y)gHKL*UZc_g'iJF:lOV3{o^G2awv%$WmGWkek fYZD6q9g4r*4cA^COdCe	oJy[o)cfy*DXPL4:Y>gmXU&Ub@RjDQ r@vQ7a8ocSB43z58b^MlKDUGdYA(7@Dn6`RcIFqITc8t&X(1/TG,~vkcoYH&JRk&( ?!P4&UWfPEv%~fgw_t[(3=NZF_<&;il%H|	ON;E 'G!Pa{/H4U3r(WDWv+zWcYyH#cEG:s?.B.ZJ4mO,v44[|YKwT;v+a<TDY]PSs^~5[M3h*zcfoJH(>g	_]pATc7;0^7YTd2;I0X,oNS/%)*D46f`WJcf%P[gD01W2$c'T8SM	QB{O[MHmrp0g/G1'87oK-f.2a6l@/%Ar%?T@RM)MJ}|N0}X:K%8n(5~l#W~g_|-c'o7K}dhSBt.sI	.9T=1=i#Bt``4UGfW/;.$fYR+Mlg:B[7/{tr-6rAePLv.T0~I4>+T%2nV,sVz0q>TKw$SGjW	XO3D|64hojS.UFNER*L(Q	3Cubu{iIsXey(J{8aa@Zv);N0LJLw=@cPP0%4&sGz({;O;F&%@WQ=i!5*AIDJ<${s_w?HEP4Vf6`Z^[Fenl/jk_]?<{52lJPF7 04jKwhCyM/A6fO>6M@CNv5W-?96|{G7P)~,Q z1[FYxv:b,b8;C_L5g)Y1q?WGH{X:o*GVz0@XofVG>G6?bUQ<DB/Bb7iV.psP|;Q&02@9i~bp7`}VISt.F @d+bM]Px^.]=TKFq`*+	4`mg={P&4^:::E~d'prs(3Nd0~J2#~Y;z5H@>qN4lh8%YX$ZdgTTrrWhDXf'VMe6Shf p-d ?V1~I}:6Nk2%mKBr@zWj2fA]D68jTlB=OF:;C )Q(&R|0=6*[oY%i_w]q)?<LB8JU}MR$QBga`Z3O)fWtUyj`,J.I[MiG^U%&G2r{T	>w @>RkaLbp%VD]<-1Z#ALbFy#{FCI2-?U(WL_e4Q#|#NX?=&@i;N4TH'esHL5rxWnVKLSWX]LC$B3Uew0zG[gv@yay5C)|BE+Tg5CP=Iizf#KjD34*f!ch7>	U{tlmA^4u<MmQ/Q)I#mP+W4jXSXzz0yB~r9w$3 'eNJ:lsjub`!1r,MA^BhbOA6;1 k8o'.|G%N[5ky;:QIqn=`Gr;A.~Q@`9)l%r(Zn7@L*4s&	N)=9pxl5'A	:BGs[(pb&%t6(UI:vL?n*Nv(oHL$|A@|`#WB+#~Gj8/D!!VlCc	3@m|Sw(2K,@xI36%vU}wsSkn$=$r,Kp&}4x_9UB9K1c|sWUQ{F[L Tfuw@=?U?*-gUB(nv%asK_JbP}`!KNRvFBL(z[voAZD?!W8aCfHN?20Hghd|9Y($#z7-b6C )x`PQ?qU,n%lJX !L6@5T`BY(QYF*bDZPBaj^mYb<ce7iP7SBQQ2o>?E[s3HCOR!~?*L2C1YBD$r,e-$*J[um6ZRDl6hlBZZ9Yz9X=Z?BV IHSIYVO1Ovgf_aLtvdU6Q3;QYC?|nu,3Fw7|8NXIn1MP/8=f[,.cxl1:b:!ioc.YbL-8cvxj#Zl$vytLcLKcSD1,7Ua)h_2'm(*m,(LTE1c>5rIjcRsGn^XM:bxu@Z0>Esuan{?cD14hrH1XtAg8y-R35jr]o;aKWA2`[ce}qZ_{-@yN4?.3G2Y(@5w F>>+%DVXeF6qovl(w=__KT9GG4xlwp?@'B?#:'cMt+orR;R!mEHY(x:im8Ca%8HY7w(I:G!s>i=V#rvz7*C_'F5qy)apfj'&eJ4v?S0Z)Ckqp#(<NNOk8,P#c>]b?R|2FNH	Q>@k8h:/2(p2@P=Eg,YVb+dvT#r8[<7='#:#b)):rfQD'ovQ .;pl mYOwbC=p0{8#Tc7g(#[f1d8_YY'ag!K@49lh&w{su} U.@zu<=yePNO p c}}_q1,G,HvY2bp^e5O3:`> czc#xHqr$6![``&/n2ncgk|c28k=oPLa&GI7Vce8Me%pT`O[lievz`+}Gw9 |I:oehlA	 Ki2U+&,V _J+zYklz=PQK^)Sq683qoik4jPf[K$HE0`,RV_6	[I1f~@T(}Fp~V@d{=L2sWwx13[z)^?34r|&.ND]oZ}'t!=ps<%q&Lds[gD$`X}o1cB'*2!Z<P3yZ<G!SRqKdd s#wIn,~g?f{MsPDpoC}q#? Lcp`.8i=M>0k{5Wq/=TEw1l.	EJwO!!Na+e|;bu0!F2YP<JZrg|bmK6O}a>I=/;xdLzq``'UJav44bA$dkl 0%b+qTL{`E<^-k&Rm=dfxeax6bkl5}rm,A'F	jQJcpM@sJXo_(Hd*GD0%] BYXwZ={uGLa!B:uc{dud.pv7.?mrSo{56 l.9}L,^pQvYj5:wHlu2[Wx<5%}CHjJwTKg)	YRz{zuo{@]nrXUc%?I49sG)?Oa>2B6 hw]R_wZX),dq9']XjT1k3u_-z.)?TTV.hl,#sr;?CQQ(9g++dwv3l=CyZckWx[,&qL7`AaP)pqrN/CSqeO6L-w,_{34L3}EvH#GA6`h( z!<QUmvDv2rQ%2Bd D!H@UxNh<r7k0:DKO%mM,ip[BHNk2*26!jKpUsU-CipSpt:s<MZ}0dY7,<]IXA,EFOj7Ip/G>6CX8FA|$S7vC$]77@_Jw_.2~%Xme4?Mg}W57hLW?*fJm8~{}$|zQcwh<?Wz&}8Jlo	 ^KH@uaY].;8NkTGeR0K1B{uMPRKgd$q&/B| `{,8,2:5B.w.:	n4 z?Qau=64Zya18S_2Q,$Ni9K%iQ];EcsYGx YO$?7LhZ<b_0g|+AY4@m8)&H+VJ`GtlSPX]XT<MP'ur[O_OmCy`LX%AzdqaxSY9	Vg#7Wv/5?pVyQ(NzXx~B6XoQA,%<:Cx7)B!<j.r|wiVTo0`h4z?q7	~oCO<dE11kVh}<vDa@7d2<c,=!yw%_<Rx;k iYRrUu%I8-@(7H,W]t$DOEzH]TQ5%zeW`.}uUWy]dp.</hH3M2N,mBq28lJ9)c!^RA`Mk_3OoE^).a3rJ5BAnS0?mGPBsB	r9g[j]@Zp5T/Up.KJjik&7E[@NuT0!g	A9j-{!o@lDHX%XhQx=`4E,^>J`We]z	FT:A1M9ip+tr	EScR'iGeK/;IX(HCE`E+wXN!Oj89a4~X-W-gPF0.gcN1JFuhES)l%!{ev=?P$_shmTbbUD0WTu	q^X/D}vTg$uO[E]jx=`,C]|L!o6;E?80Z1I(/^46	HA ^5!:JPZE)TG}:}7p;nr?B@p1lt`0ZtwL+	zdQ=#PFLH0b%F13(	!gPEz0NlI7eQ/^s:Z0$9?[$@2;ojS(oPL@GC0KKWMn'EJ}Yu&_*|#M$91 )~aq+1/3~}%/OM^<>6#CL;0zXMf11kY;MaK ,&su2[b_bGeJ`-:_r@~`Y@C9;;XAy),J5IK*hKX69'K<<.)	wNg]aQv*i-1?Q4<DGRleO`v@(09/T]|5&ARVt}>RmB+sO`lh:+9j*!L*sd~`d;U	5*/>de+O1cjQC!;9&^<XTGPL&T6E7S/xTv?#leGw!b~H%;=lB57;tHHv{PJ.HYYv'}r6wX6nNBzq$'x@	_3_OFBLO:qO`l+k|1V'y;y':8vA-,&2iG}Mt$08Ow,;!|F4OmqW__]^v ~<H./P3!))m?qIG2#XE7xfrM$A<7Fjt`*P7JHm7`#,p@tjWJiA+Dc}!tR' j)lYE8;pS	=%u;$Z -7Wd>HXKK @~_.^~1/x>9+RP-WjGDGTs-Bsm=b!Y1<AI__M^<FS_3`2x[c*N+LIqP_7S3#N{YKzauGX0l3t p./gCBqY+q$TcBuNs]aS9J<0,JJ|h2Nqlo39]A]D(WlJiiceO<91H<V][_7qh-Ew`(B( 4)1-xI17-r6?gi87zBK-p&$w@.JC KjY*wX$}c`BdWWNGi]5Qa3.r4}VlH;5G+M1$q@N>/3&#Q!%Q3<}g-LA+6OMN n_,e&=	RbHn&Q+bb!,CASZUT`yg8H9	YW	[5Sf}>)6]0@>!q&Y	Vqm#Wo&:}Q7A+3Cbf&Td(I{8h4g=5Pqn-3`Gnhhl@:{+V/?o)Q*{uRQIrt~@+*K*DzOBz89Qg@IOU2(W,MALq7^VZ|xs?QG<LAKDq#0$y	#?Mhania=J}m.4hT4*4TB(9g}j{	E!J_5[m}d&$^^E?7	.[]Kw.%@qbFY'%R%6@}.C~r+a~N5{WT {n.=2k5w98IEJtt:4Tj|D*=GL(1=&C'bY`,V(QSx!(B7fSHMGN>1lG]@/tZ6r~dPnI1s;Pz]?;;4v(UO/uPtZa{h'gcS:{xb(tF&Y.J#JG!onCY9sl?eV75W$t+r`DxEQfNld>{V'[,GB@_U-KPY+0	8U!h-1o5qU(Dzl%	 >QQh/iqqqvr$^#:OW*LaOV]xk}TIp7d18&%/|E5%6Kt$::7vVk	>d@1ZF 6$Kf=4~y(Su.]=	nPGcO+*cB}J/R*=Wf?V4S>H&*8U5j:A-y#OYky7`8B#63*M5u_JsQC:_<l~Th9S{zlY4TPR6jo a#	GH	'*%dST|Pccw|BfA8&fZD+snF=?'>Wz=K)boNT'O	]M`$D%2$)=v9=E&_?@NG2xa3CM9#O&N[i63JDJr3xFxm;%}CMb=72L[&L`d/mol;8;[>+V6p3P165r#D09# i$XAqeN/Y=GpKLq{yS|R);7_GMBh$lSX+m	9^66IrFNCas^=,WO$Pb--!.>+?[d4|b(RX`6QB F9F>3TK%WG,gX&lq42'ZO}#'I<+>>'0,ZmsQ{AD8n=l (@P]%P{p[L#I~AQ7lNcR2Zpz%+>f2'`3a0[wDi%TWP Z'QuBR/H!k[o3j88,)r 1'E:+^I&*y-YjXejZcZpsrCJR/FWsP@7>^fIx6J._#!8t3R$(g.T6zs5t(']fAzA#-3#)X^pLg-|?AUGQ5L6Xf38NPS7n:z2Q3LcD[A	ZHZHMGC#Fci+Rz07#&,GzX,SZ% 7wCrf>DRb.[j/*CL	6#Pejk&	ZvQuN;jI/q9J!62M8:w[Ys*=tM/w;Osz8upd8pLn0bHasY`xJ7E;*IWTCJ0?7S0BWtwHG~uO*xlQGTqtgHiVVk:{7qv)wk7V%v>@;v]]sA%YVM2r59IWHgd0a!U&%-L%GFeM]W?(c.`.l(<a@t~}4umf/Cq)lwNxGfQr:w%'_ZQg'n<b{@&GE_~)Ul0=8TaK~@|Xi3^' PRGqs<O^T4mWNgBl2In,5(O<E(@JWLyFB`Or5.c't*UBmkHW_-@%?k~7g	ja=:3tI,]/*Z>sS)N#DFLREM5>Fh&yqx2OBm:fDu^d<rg2p#)7/)n(*KL6_WWnchYeD[3{1>'~3Da$(L|gEIPT3N:	^1A.7CqQ{FA$0-pv[!Kc2TJRL6=7`is4*RbG)ulZE08_'$H	gw:(s!D]V'*gnmMzrT%c?,FS#_)e=0)H~faS^|OmS'paDn W-p,ECdUr#ep9PJKz?gdM=.l&P@#:nkU)O<atancBiBSUJuJmE/04#M<xTd	WbDK]#J)(fC${#N@:DT:GV 4v[*Mjh Jl+E7&82xxz[9zk5|&Cg19[{Bg3C	iF.'X?{k$](o?1kcXM'40)NOltk0HB%s~Z$n)4;NvPT&Y eL`T;;]+)iVA>Y@6:|Xz8p*ee4)alO=s:0j&?PJ%nW,+Uh+7:<<;!*#8e(x=`En5C&mMaB6RcC	0Tpaa %JxZP^/TJ@L4C_49@s@v4)u	JT3^6[.s>w>82USw.p_P8-5u.L]*vyJ!2l=@eK)g1|!Q)5<0.-%Yow4.w<G.iVb&Qc8ue[xWg4*Epe[)CS'/GXc=l7#H}HE-<r3E	G{RFPDH-y&#1NEp2U?0w?_=JQ//rT;-U%!#CuKd #=)>*[vxIQcykf.!v/vac2ACn@%Pbt#8Ugs)H?15<F?7CbBbkC{U'Sjb6=N7B9*&c@Z {/`SrvTV.5T8)bQX=;X:]/0)o/Y=XC>Rf5[b6*Xw'XP8z]L;oQU+nCr*L7%>lD)_r)*A'K97/EbS	#fF3SlKME<sJ*U2^dRH[;4VEY&l}Ekmn{$]TrW=xS#uI>dpkGsqG;THZq*abYW{%XgkJy19%<v0q# q9+BUYX`qB8YDyWQ+Gy*]k+i=$N9sWP&]O^X7CT`.4=*P+B~*$O%K`$+d/n[k]5{#hPLv0WRqXJtrVs'G.eC-EJai8T@g*k57Xi0A<*c	ddo>Xqgz0~$VG^B^vnNVJ>2NM]`*[3Kyk$<Of/Nt`d&oN;4y Y44/quYna.uD0;PZ*]u l` vQ]eE<	^_#:iY:+8v[b!lTu['0DA_4Z8[.1D.X]Ua7.-!yF;c+]|e2%:2M?,x8X4Z$,XNKGb#W:_U_h/U8(]P{	1&bG%Y;-9#*j]`Ewyv%Z^&]6[/r4Y%E((%)e%G5[,B I>P`nU	rT6vM(	+kCGoX>j$rQ)I&i#px2<X'E^4FE}	$ruP4098%|+(RD(XbR$(X5Au)bpcaN$xcw:,2w#dOqDT#Z/D/RS e{4ZiTHdZ/V@Ip%x#(/	!xN==l8e~`6ud-/]j4u(XO&+>U:kH3&Jh0xG6loj?DsMO[:[UIL/D>E+,}w&	+`c,NicROCP=lBTw{p$V:j~!48p@h,,PBT))aIncX4-c[~5Yk-nGV1<]<xWai66pAQ/%28DM}8JX2F.yr.a=SO`4P+Pw8K^YxSXRgH_YhHM+K]Zt+zhEs5rZ^&a8 V!@oA<lq+wHLDX/^fvU(4ob[6tcc$$!tghv93yiv4J4??LMv@c:jjL6Mcl<p>Y1YY|g	FAL5PK?$:ia t*C02Ac(xNn0oS29q(;mvNzyHG4FQP$=n/M]Ew#FKpwZ`{kaVXLxKRN9jt6$#]-/HRJ;AoZz]egdf;wfnP$K0mA8/p=NqG< 27Wo'1*%ALj_AY-Fyv2cvoY&^N4eWkqdlN4$#	@10L!!BsfS2rT;Aw@@YA$^ SSQ+!$@:rE.e}T(qWUG4_T$b[8BI2-:+#(h_]`k)y=;f3t^zclVY5pwzfx-$pIu~	K(a,ZDO|z[(+?vJXrr=G9T0rEfMVo]v$_wyXQZ m0.FI*bOd	82=F>XxMS8O[<76`B!M)LC':f9aDQbfTJ=rcM1S($zqSmH@S2Ex!TMGp-Ts*YfV6,FRcUze<S1`8GS4r&8QDdfo{=9'e|b{Ur4F#d_dS>S_AbqgzA+3><Y.X3:lF&`Q[?o%=$#dYz<ef-:b[;S@Z%<]|qZCU#LA`?;^	o1:Cy;f'KriF{fbt`TaPb`kO0$&a$L'IJ-]$R23R|7j<kE].*zPPgy{CzFv5,]LMBp^diUx&11?Fl.bM-'j/.}j8 VK(ypJ	(l33P0/DOM+22ft@t>],x66^N4hJ:C:h10SO,`C+nKW4MjQU9L>2pF/(QQe*JbisPuT{[G6LEo5tw9cP-Gg/sD9A]@=);2Q yVeL@:W#^RmEDvgHy_b&V`l@nod(Z= gM!Fq7aT?iuLG3*3)]YqSLa*x_`UTn/j=o5$eeFs#aE:YSlq8_S}LS%T]}g(5fJ3VKyPrLKFEpX3}EG_pq]H1_KDw8KM|jTOhR(3a	cKR7,/l4%^z->zXvGp; px)8(<JoLLam32)[3_%X<A{%Uv+TI)ZtA(Q+-l/~c'Lsc:KMJEd1;gA1P)0?emx!s$`J$#0bBq{f-K^@>S)'jM6t	,dMact#)J,lW+&I/;{r#K$;Ro>FJQj0#4?aaSs=4Xa{V#IIXUMi.OFNb3*H1q`.>.~I&NS%'M:, B.}Rf5 f${QIwb__wt~CX-OsNRFJNO-[4rOG}yfpPZ:|fuC_K6.(	+==?#V0RCu:E^&]%~n7twfTMy;o4ap3BGjs_j:WHObT}},0F=aiL+n^l6q5e7_;*Zl.SYZ=w&?c_%r~S*bQNgYG1uz]Y;LX%k1 +/^=^a?^X1=e>@ z+&6$ZW	u]Rxu$A_<C;T1c$HxhIZ{ Wh:q)PX~KYp8sa?nS@_N+AM%f8>t/EL^l<	:`?.;]@VwlWNEA	h;SeN7G;@-u~898xx?M7-BTVW<[8bl*)^(VOCWJ3r^&6z>dn#<!b#6>?/S$*Q'@~.34T+}!nM2!&OB49.4$L<9Rb^wjS0GG/hV,NeNU[1R~0G =*0w[#2N<^nU#[&5?lEbd-2=}/CKM#NQobS)dqQQ/)1rI^je}Jav1)6.A$	!0>%	OriC1o]umkBhadP?:6[)*A<#Z#^vZMoVp5`	(uk:1qi[K-;Yqi0xYf8PlWaKV1'XIQmh~X$d&d^np'S[A!DNp=4l;V+#-tL'3^j0rsJZwK*uX>m]}c.LQi&q_]wCVO d&:x1y}/gzOER.A|CefeopD.sA #7Aah+?HC= 	-#m$vsiun_oqa3XF%E8;^I4hloT	vxWgHvqNR79<JvoV>OZuoooGwJ`3?^0=	S&Mf9MKH9,x@ aU-#c[yBZ)A#5@FcH	I `?aQVzU]-wWL.iI$.R@wL^X7;yw5}V(c<:$:YYWFNy[%-U@T$QyVKTobUd^~?`QoKmf@#!g I`h2]fb:lN%aiw6B6fD_(YT52@BIQX8S!FA)ZFOl&N,_G#UmuDA0T4Y$Yz1^h/It)AZ4/N@72PF(`ox@-ZI_kJ0Zbwf^oJ^pA$rBm]Zu'B%t|<+6M/>0X)?//BA;DuT8.$1(4.	MD{EV6d&{*_nhjXc	59{`#6}4g@BsB-(%BX/	NOlEqHEK]PIU@!$r823_&`tEDZkKYL_{UR21fHXW$w|#]A&Vn@35[[sS538a;pYWMws{kUX@=2F)_&W^*.<&v;kCe ZKUNDPsd%Ox)$-v9D9c*=v`YhW/$ $x-O!8F&LyZ1NMm9N99x9P{;sZ8	2;,+_$1/^T[*	Z;*LuKIOk	=el@2		-OXs9rd+(d'lJpniV&iK>rB%8Tce!SBObWCWPJS6R< Eyj&XNxX] i7Ip/d!3PG#dK*h%la(FO#,CUiub~XX}.$I (DsIO-&@nF'UI/akN,3%?i#1-uLKoP8sh~>[%3T=-m6INeY;~ne<^ufJK(t3J8+G;GfCM1?=8+VT<S4s4fTQw.;.U(`xNgPQMD	i=`zB6<!E`Et[B$tNY^Kk`Gh4	%V|@jYhMV^C)]#QOCVhGPM94/nGEp%L_Va&&*zlK ,KK4a_:Db!	D;'a,:Ry0[H(CAcp]-!ZQ%S{0pt`AsR89 [G4 %j{f9xA]!#JLgFm7~&S5}bp}/eiKaSsj+-3Lh6zEUvI_[xl!m2IDy<Jk3I^OM/r<'&3YWt_EYl|_o	$6c(X}QZ#*ln9).=Iz ^	pY5^aZ+abzmQm&:XioPW#%$!FS-J_^q:>vs%<e0-G(!&06O{-QQDvAj*9}doKq1_}VWl;7[rx>|As|pKW'x/4w{5bX}v2)ZvRnVi#ip7S<HFXMP|ys~[r,;w>R@( 1d3C@aT6$$>`g=CHXSfe):K$)h4rNB@j5] b2C&7DO:6Vd,O#?oa+ci^(C.f/n-}R;=8#7&B.iURUZ|?@=}CV#@7 GsLWkI<?W&|+1zMZ,i<1g[65?:/4bqUzHT0n=gs]|#FNivA7(4&9M	J1ApEa$d7t6^a6AwQw):RM6&8XA)dy$N|([{rmcd RW+W$M`sjh^,e7<OP=Jd|PmYaX^t{mM3jT@9<u!)3$,k}%|k&ylA[}#8,[<J,&.j0g~ (=#T^j5;fA3`U6L8e+{CF5sHj0PC9rTU4bJY_][J#?D@rFZIl~kRSD.ifSxJR:RU#_uLUQ{0	w9-f.{IwG)y.t=$	(DQ}>zh&j:EP28G.$j5XqA32]bLW:s-D@!J9*XXuZf a+L1]8T~!>m~'knv)?M{a/k !,$P'	*!VL{C6$KFNx!=gBX$C4FBD_Q6j o)xyo'|K_C?{xPCcA}Ik3	F(AlqP!=)gHq8S6RWi#dNpGP-Q77||{{d`flZa34O8ZE_nFt^;pb]a&:&m(U^p.]8){GTf6SoJjdQVUuR]91sj#AjA.8G8oO;r<&s!6cTJBU}ewq,P2O`PA&fB}[K1ONB c#?`#$EK%`AOkmQ!9_tFI2(Lq}3xE@0*soYbqM)%%>VC6Fc15[J['yH%~>V-JY%1xVu&J'&;L%p9+w GKyht<i*	iK/%r_]wnZXA3Mz;3vs16U*UD6)ZKp)3ZZlVG)gY'<Py%p>P^Sq/4meD*X!(l~Vl$oN>ih/0&RxuV< -6:N8'EE?eX72.E_%r%(!%{ F22))B|w8`P~ga6HB&tGSd2T`vyy$!Q#OHLq 0lXh zve&j:~Rd<YOzy]P6`5dXw&YU1:+_1S9EwlJ0J,;DF];/M2oY*C8PI_@Cw09V6XCD%;=P+PrOs,LnY/a*|4wPZ})WJ0H}VjJGuz82J&lw7up hU=XzJCwhs!FA|'n8$HmA	>1TUbs]L6m8vf+|dS>z<K:C5.mWU$5`a>o.7!0dyr>_Ta~C3?c;](V~s9<mS*N:.o}nT4J<n8E>%SO9|nxRIoJkC9;od=VJ21h99`UeeWp,`-,=mz1)N{#`.P<>^9W'TjpBw&JEE@6+Rd0bs:l.mP?7s	3S$)5|d0!VYaq)7sp-69So~(UFL-K3liwDy3a/hw{,;,XQ	?g$W+Y*is~4)5J?^2<2jR;sSCE6JX3WGS3)X2I0xE,&$2i?)F[ugO]6/8?rZk1Xw)8C`,]?z_YL(,,^6-}#y(_|f<73bc)mEdrx`&;6zi&3PKHZ1b:u9;_}2&H3[3uCWMgY+/Z{+;	E#_:LT`k6#c95 a[u3<!kO-ukmHiR&%)5A	1#}@b0OBmQMbf	.c(Z6=@|1..%#wHO5`0vrw20]QCdZ$gA(!h_Yo$^^9Sb^bL^S>L=ZQX]q8R4/Y}<WIP=tFjbSL@!uA`EF,_S@c_d+`Ob.tKlEl4mzC5{:1#ca_5mu~i !2EL60Eu}K?(7Xtu5Q{*$,~p_4!!#@%yc$h{o(h@w_Z28D	/Nr6l}m2'hd;&7b<PRg-)()EMV@S)2m<J3V}	2;To2~Xi<m6jeoJZ4-;ycMcHNwQ{2.Kf`5d7nf[mtPw[AjY1R.~JcTD5Ho}L ^ZHIdr ^s#A9a_D2D5{lh$|b9YE*oi==*C#bi{G=@dTPg/59VS(d}A5HYA_k8D&[#_e	c|Ssk#b;J?icg`W4htburC#!/wj|&R<B!r?/#>oT1Dx1iLDmDLUqa]4jDAb/EzS8l~~:.n-H9K+dTm@H5-.*;q;IaK~z/`O*1K{6-k/hi17]Yp<HUcOK^L+'?giXbJOCY[TO%d]`Ova^O]f$lQ*J`eYGbM?;@,A_'LHJ).^H~m?OjM	3>gU=Q yP#$A}J~!l*=?R(/>MGAV~jaVF!>cKmXR07jxR}V;3v23y,vayKWvKx5>;EhKg&+'`^fi.##D3iA/qFe)/P=.&Z14S2$KxD,dW9YIWN&08M]rb`EkW3PDUn`7q/4J?0L@7@H4c$g]j$EpLOC{37~J:?+VIapSN=0)^[tO=ku!+yiWlS;Zs&K'^`[&~oY_[C#y<D/?CEkh	bxIL#[f6C[]0%$n%T`bZN&];PJ#9z>3QD.%wM NH@:0%bl(^E;RYkPeqz42	wp|16{WyR1wdv33wLn:!]MR#5200<(*4.|:e~P	DbDR0WoZSne2MXW'6aTU$7ak]4>6VP#tHskQ	NNVL/L`-C'%I94,_Eb)O>`D'b>MUx;9I4SXw	_*$6%{YtM?-Ra%Y|6d~_y*]6I@-@j(q32n{G .wH0RW[c[Ho?-e73[9~]4.Ve/*DBJG6I 5mO{(~%[G^4qP>nd_J2T=bPkfM$]cOIc/oK'`/+_[0m;`:qNfMYa&N}m[tl,kW8O-xpO)qXQ7#QADFDDK&{A k}	5d!CHm9r84!n><VO3= TW[B&@_j#3?AR#?6DaH5o6pwT40'4	]b3E-X]VYCF#w2BRw?RD_{Y7:)*5tT-S~m9mWi!Sm;ERS^,BsTOJM;J0y#-uEmN-~IFJM5{]WC5zDB+Nc$u)W6b$MeC68MA	O`.iCB/FK6	/N%mTJ>Q)w'h'[V>K5xlTdV?[+)VdO]L.nUW78.C_7LDoo)N0Cgv+	*SL-1I].K`bw!	fj|)!;d2z wFA%4]Z97; W g,l~5+Y+	)5@i#B&G/i}98NDe{O#F&p ~KZNFt5I$=i{.|~=67?J2ck1r+Z^I'7*1 $Y#9'K_ Qb	%+.e%!9D]]$x>%!lVyHI;W~-w8y(~{M	fOTr_6Ah%UW_L-fco>QmouS-4o&|6Uqae8Oz(.'$jY9dPLifM1865$?E'HiL9^2S$Brq,c#z9@}XEJ_J#+TuDol^@a5HZY*r}(ir~yVQP_>8bVvA3R]MK-a	wd0fm^!oA1DwvJ!Q7e`KKE.)<k%]}P*?4Q*XVAtS7/H@b~br.yf!W}+~i5gFnsD0o/co;k<)gd)i`cZ[>mt:EC~'hP5S^]Nr&K4wRLJd1!0@*|	yD~UP~P:d A;bs|:S2!7@-eBzE':,]Ld|O>[(rf^-B#UDc#m3f{cQGLhcFeF~^Xh/Q)%vH_A&#wuw7  TD'&A9oCc6`| DiY_={/O8@:4O(rFkpi>S-#=b_N`btBU$zbGUN!_AoQb$Oty;([N+1e)!k/JL1nU j	3:T0u*g^:J=zO/c^3?uX*JQN%?3,y&fy?-h	}T?'U|m:=n kt$^dR}l5pUef2ZB=[wP&qhH:f-E9b'34KJ9F5Gbx%^S>&4?7 3-92T@/!@7l/L*eMh]}C-?_CusK+S2>qON8^8fx*c~J-.Lfrw:9St:^D-?Ly_~DZ`RE)p=-bmw~.?Y'2_>3B!_QC4jM/7dC({X8t36@*Ssc1IUa<J%!#.aqk^U+)T3>;mhaa^X~Q$pCIwA89w>.[uHNg/wi8TG=bckGy+YQGsTajw4$[G3i+c-Ol0Q1'C-pbEmw6&[tW1H.Ka:]'Z2Vx}w1?t,VNjd<5VG^!X)wsV1[(g[sCM9u.g6YX7nSx^N+rV/d6m3}pHxBAWQ2=XhyLYd:s%+5*8eHIkp{P'.OU~XwZQx{p#kJTJs3DMGy9^/6cwXb[0]A%Tv{D(((![_cVCm/Ecv+>AsMhg|IC[(Z)aYO~LH[?`7nC-ddKW9HZB-*]k[#_xG3xs4(_D~&=H*fLx;(R ]wP0IDwa2Yn-1(3{8ul^X>*OQZ,B8vBA~,v<h9W'7=T:>j.<y[jE0b	+YO-c*{+#@!Fnw}Eidv]X/D(1o%F?*3/qACl*Q@'z(c?~[V@CHjg?R+?Ng&gak~Q%hLo0Q`g?~h:up$F_qbpvXKEI4c,8Noom.;bKuuI0X5sGKJn~g)#`2y6oC&kHEn]!h})Xl%+.}1L$-WP/lDO1>%kL&S=-bi&Kc ydEz%j/cB3=6b]uGZ4x,P>z7,x}gD.[BXvuIL<vUJ,9/a}D:)jY`_=;8B=Q^6F>hm^oh*CN6]fqC]rn>4|7#/7_Vdd{c~,uOCItRULt&.m_G,o8%p0/ Om#IO)jW5$8W~DU'-bd&~v)fO])1*S7nte8dx2%	:TNb)036,P2~CC}x(G[|RQA64&;_yI8!U#w~MNz*!Je>^C9j0 g7mP`6X.l/moPHt$o!,DZt)yZeySqDrJ):%RM%	p9:`*rF={>H$Ge*>(!V[OX`+bHI@a0=B10;K.oRh'/U?b@,&PRSMUPQlSU:UzM-*CZ)oOhKh2XK~1(FrsI>	=|M}7e Ry FyA3x[}daTVDGV8%3(<lE2!d{$%Qg3WAk@EUqJ~,`,Gw]QbBMNFYk4<$`+@1&X:KHvWn(l	,'fbT_nx1,YD-wT]8k=[p>>}Z bKQt4`KD8j913^JU-7g|FrA,}7{[Rt:{0L9qYP<cND72N=C<F{J7wE:lGN7.EffAc<d4%<{Y3&3,[3YIkNm$*YLN3L0Eb2=pn|ls)9ETdwJx$8`?V0G}u>Gf7#i:Lp(J)eW#T9U7x+l_`G8;6HezW1-5%5m>MGVO%wAyKy(t9B8?A'yQek]D?nS$a6^t!6N!~rdCI(9%ed/<Y:'5fU{FHp-+49q*k{J-e*UY;$m=51)Z~MTXXOb3i^UL$|qBz>>L|B	#VA%?<~EH,NAf??BE<X:tHac6c	rzsU3TR=eO|t<]uwUI%L*B$p/2%FjBD26 2kd;	:_Gt)PePZebCK'RFth#<D&eAvUkO*?p9be`O17]Mg<DQy%!Kwj,,L|,tBv]F?Aww_EVa%(5]NTJ([O]	s ~fA|42TO>FJH ^d]zDV =/S$r`Z'<:(jM9aM?7UNB(N2{0h&W9y*rw?Y>vJ&89$7q&)Y,L89_7%M4dBoR-K	Vvwp5V]TN^=S/~T9(l|9=^{u9C6#)WLk2]6'_K4kunsw+A)2O[w)K;34+&M[&1YhKg[VC/c^+37M9{2uFN3UdQs2O>yYR| 5Gq&v&$ay?;`6LKC8_2D:?:S^z)(v%`ZG!we:BNYXw(7P/d-ol@Pv],#:Lv?kywf@!XRx32]MUga/&PlvGdZag`Vt(`7p[jkpO{a{!@TW1!!,LeV!H+?x08-UPV'!(uX5=rmBEV)0F/:%[~CElf%JX5tBkC~<'vuf	,oY>KG1>=:|_<DgJw7P^XjTy<xM/vx8&<i,ISli'b,T31#(}J^(i5_]267uA*cLYM4b~2U`']*9qeVa+q@%h}H.#TXPg[ }d:^ww1	aIDl7Xl}v.!BBy^|l*+:K_CZu1sOKT?N|p_RX}^GOD?9xU ZUo|4t^m<s:+ZgnkU6CJu	WY|}?xM(m^({t')Z*Q`Wr	p]^DY<2bo3 qKp(TSt$b_W|4{(SD=, o*}d$eD/1!$`YWJ%>maWPKANu3<s>quPyf*9;4cqeoRSn35Qc+:xhP)Fm7(OOp`	s`k{$kAy s/l^|Qv0m@0X<nJ.{sYH`$YD9u#UaHloXS28&|DcVdQ}'!uc?:eIZ[bCpGI^uhwGI O> =N	O`f,P8Z5&qcf`tJW=2T<w~w>	^Il?#|5/C%# wtIH8+8u'e|P{jR b!j![Gsoi9N=q3[a_ZY+$`a`&bVp>+*fq}u_9d~(cGM4@?g-ERS.lVR5SYw =3Jzq<W^7'qLHp*YJ$wZHD6KW;	':bjADP9o$b,Y9+1_<cLyZtm.Q28yQ># h~Q.Fm9JH	(@Nq>-uT5Qw1F^FQ{ ZUhfIGf4'CJSu!1 w8oYW{G;,zc1^r^*wdp7*wZd*GRV| 0JzViS]jnCKe^kUQN'7O<{Hx>Iyx6HiO7&vJjHQ'C	'],(7J[?[ e=4fx-9D:G{kJm{?p]L6z,NWcyh0k?@LgQ~#H>S|[	O2kj{.^U_WS$SR`9k_3CbtZ6MS1._.8jjMQj:Af5LfS!{#%q-1^CP-ZU^H{Oa<bO)FC2|TH0`|4#^!G^FW*F7sSIt~#B3PYbaC]ac+O	bJ2nECB~VJFdRf|/bD/;tLb25Ky:6Dwz 3D7KGxk1,2dcw]w}@znJ3^J:Xx,$83ZQ8I{nFK<V0O6.`hgy18b^%{R;cn$!]F;j$G&ECzi*+Xh.,K9.Hh7]jwj%M/*q#yHQmnY!9I	.1`,T|Rp+!&8Hx)b7PQcEB,g;)Aqdh.gKf/;K	L@]M6Aw) 5_mU.57j{9?$b$cS>$Y%6XRTRxuQN  ]pU$#K~ae( xmAYL7 gc^jhMAi@F6}Ea	gJ[4Wz=dVS#]jbJPC|7%Z(h{8Pa>J;sbHhetQ6VhH>MKWCt=[h+89!;CC|beB:7LpEE%}vGW>G/;1MD6<,EdqU|_kv	:MRXp`4:9YAm.~^?/{*t?E`4Sgt7Ogn+/_JAe_sb[nR6&%7dH?4d?[/%Bb|5:)NR.}n5k/'B;SX1*Z17n+[	n]*(]Jtp6w:U$yuvgxlj=BzW]C=*Err23FK?&3]HyWd{{RNNFW+53Ce	DN$~0iZ.U`m%&]hL<j>WX%1dl,0v8gQQW^-9G)PdW@)d#	MDH[pL7j}T_dZ[h23-ODiFSY~W!FTbQ$hi$A/6HSB,.l9b JA0+1zks7$rI'wT*x@NF8?8f5Xg[Eg`Y$ht6]Xvbt=K=?~Y!m	dVeA=#xj$9{'Y)42>f=0	P]KTu)e{u|g^;&h3|bI%oVBJdyDIeb$u@!^{fDGq>,U@9^Ed C71AOxc?%p9u,@{E@s6T<c@a`&;#&>]OI6m[DjP_h3*Y^siuK[gN:uqXSBX`@md/L3xE<'BZ,>V2lGZ+Pb	4hRnYM}R)F+4RP]x)<[C~(JV/Wj1E]^Sy|qITBH;a9K5!	H=d 3Q@<Yo5'1[^TEV!_'qDX;`vF6e?63+r0~$ZhUG=L17brC^1U{NOC:4lbB0T*D`/OM{dF'kT,%x(KiV<R-tB.`j,KDp~+O$Q6iT@!V:UX=1<MU(%0Z2`u/mW;)LD~A!qHd.e:NJg.n+6}nCAPm.$F$?}y>14`'W`D=]3sPQ;gFrmbFSq<D7K^`Yi_&&EO~uCa@Oq@]3><=Lmy)j&-Qc(GPU]<k3QqV2LFo;S3$xVT7~kL[OmHf'|l6D>Ky;Y8bGhV%T&eE[]?mE`bY%nBPDL~RHK)O. td4$2k^ I,?4VDQkR	>_&Ax;Mz1/Y?!Mbl6F3{Qe17[5c_z#I*A?huWUq=uBnBS=|V#i[>^b76TL)/#4(o.$Ui5AZEt0S# J.6Ou4A>fgWvGuAwJ5wNZ#;N-au{;58L'0Og	^3S#C4v85Ksb)	AGx(@+IBjwuZ{(5+F>d#<;!_usC MDm#5$se<0]P.xU8ts3'G:8(.:+'Sxw xp6{@COV0Ns*t|!zQ;htk&#/L	aF5)cV3%?*s>OlXgY'N+J0-?M8^{l8AT!CO7s&z)$28eKfWY-:A9uV'	eUm!]?CNU	prO+O2YYIG0	<fVYeh(%rGT<('!$VHO*`lMUH?5L#D^+qJU)S?9@Yt=)K({-B(q&p4uF2XK@(kFoL=V!PB!M7G06Q_#tI`nh*Tvk*k-6^#]n?!	I9j&2o[=oWUS{2az`v(TZ ]<	%Ko~5]4{`6P7`L-j7''mba2UBE3]=U_n/-I-K?#d/I9<4'N=v4Tl$ ZKQw}gQw&_BITcA{U(ZiTW5A4IL$l|P'B]bO9gB Wo&n]}|>(1h~7^%WO oGO5G0*s:a<|R;!wtA@L!LG6aA<5:R1|ci<ecT!a8QhkIO'$%Hs6SS+$XF-M8*IS%BK4_N1^2oT#kZAy%.M>4NV2n|D?fd< Yo~-4^n@eqA-?J |;bwNq@Yoq;%R|p9RVh;wJ}9$=tv_NFI@LIle:x3F+I-b'ZWFP1.B	QP&{[w80yE+'w.L?y!P0|M=>l&]6 87o,!#yFLG-u-rR)J3WVO4t1U_>Nz*3<Cfg83y:S#SY(wLqe%rgNZ%m%c.tXAxfd@,_t((W?ZzXX	|-*J`-)q% Rm5Bi*X)be%~[$Rlp;q,X(_#56cd	#KT4I}cnW{	SK(z'~:RO6~+#a$iC8VH's'cIXjl7d%jx]5W4nD`g2;1P|DqM#4_feepX,NVS-TEpDk?h^_Q=YbR%s|%R~w|[rUG`wDdF<aVN9>sV1dFKlw'S</]	_@+t2u3X-evr_D&I*_Mw+{[wZZ0X_oQYUZ,y:cGk'4j*_cj73G)Bz<g5y5YU24@<0bKi~yY=Hvs6*o$Vdw;*?`BC^h6o9cvVh9/caq2	[zxN|2Y+G,[sYze>P#qZ>rLsQAf,KrUZ72Or(BJY*s 	=n2UgI`-.j6`I<GD>2k9HXNN's?35=qdE]Y_{k)d[&7# 7D2+?V}fn_ |-x#+?Wa<QFz%YH/h|>6sjE1/=<x#q[ jmv'hj4v/(>Xa&c?^$C#!&Q=F7kP[]Tm!k	E)NxqK`~JKr;8T BPMu4l{phK6Iht0&/:o#v%[	Q}L56AJN Y`15reGA.NTFObpn$nQ.l8Hpmy!z[Skj^+(e<c?nA[Mu2|fETh,G]>2jSnOSH8S9AKb8SI:p26K'e1:u45(v@s2?iSp45qq,i9T,]`<+4YFv	V|O[i*!qX+a3$dRIEr=.L+Q4wP47V]d8N4k~49oeN.=+	&~vCa9*9s{99e$jM}%gSQ80BCYt57&oqo<k$g1<[w)/EF%3O9b}Hkr	HRqjzKC9;T>zq8.u,nT98d2KTl,[|fp]>[QmYV/C,g,[1#k4:{Z(Smx~7B!dC= K&%#LCiXfd6/,p]YO/H>.:LU$iw[0xd*jZkU	?ro)B#{F]$est^TP=/^=9QrEdk}A,,Zy?DaZPLa.9Thq}THP2TpiM5S$RvCT:sgaScSGya1YlG%|y[w1^zf977h08L$Mh_R+&WBB$([lV%U,9C1NXN%:2(kAm71f24'tI'9'Wzz>wf`a7I{Y912{zFfq	faZ8ZK]]DtLr	`G|A+V:ER>!!h/aaSgL67p,(BEl'Un~lY&L:w9AK8vf}MyH^#>8LOqNE-v[1eH^S/[%2+-{HdB (9[:eMI=K#8A%wYrJEbzXR:?GpzJSuAJGH$l*3@qh^Zr_zjA^F _e]UwFx[W|dndKrTLS70}_1(),u.ruID-FDo[kbq1oO`P@B<{W}f</(-;A>>-ILZJlY/G8cUypJ6[a;p5Dctr#sq5B_q9rfnv9x&J6tTeP2R|g$D?wAk;DM8w5zcsv|P%^}Z=a]np5bc$s(42^5[D~d1!Q7`vN$CD6nv	*X4B-=TR:q'1>uCy:`XCd(9]?Ij+TYVzX0##z6RCEE7Rt7M >;UgoP%VA	}^3U<t(O66JO}x#]K&28!1Ex^B)YE,AZbg,N`'Q95_+hvD#Dj& 9RQ^IE@	07{,23.)ei!VMtI6.[Hm8K8k~F[pIfu~HH&7Xl^2!X4BEj0Gz/a)TY@Ti&~Drv_Ic0j;l.6%/,5C%u`{5; E;{k&3'	L/drQ)I1stC@%|m63?R1`whfl%<,y'MS.%'8(C/!*[3nn.s;y.O3FE!+%lNlA[]+(qBK.n%mT	pqZE=aWEt80K )42C^KDIC[e>t	fa.8^()lVkD>Uo:@Yj7*Y%+b~a*F1''FunM`K][UZ19dN,3wM	P|)<]89aYAo?n)!-;##_lvw+^-U7T]%xnPQnxNwqS%-?; iIasgB8B	zP%I^j#'I`qqf<Xu8k-I?M?]WNX)m/#(2w)GNmIYC5ak.@b,7mlN7r)(^IgbG TU5WB	H`>s9g6?W#V-r|#SZ{oDM6JW6#I`SKS}+Na><mP5AWQ?lA7[3g+UKMlP+m#RQN5i)2raB.Fz'Sv:=O	YCfq33DupNMF}zEh9%	k/g`el~&Y e$-=Aa)9}<CV$Cr{NrvrT*eb1CP/m{[L9?jHZG~&[=l92=B:%'{YOJSV](D1[yiy=o)UcB711t2`'G/Nq#pr~lVZ[>U5fPvu4r?UQW>*.dQ7tT.!kI|5	x#S%L:mxcL-ox7ZU*1?S^foL%hW[WAI#x(Cngt!?BE_m;e+U4F& ,*1>4,+mge6GUN<$@|%Cc)#	MK`fQVo$,;=yHb^U}tT%Qdb% [Yr<}5d3(=B]d7%^+rTM013@+*0dl`~gd]`2PAp>#T>akZb=4fDLmI;ZEX#V)5-Uk*	) zE	rsN88	DbJBK*O+TOODW^@JL9}>:=sV~^-,C8l(GGTIoQQr2Q-ld.oBqWAK.]v=gZ8Y>Y>8C[i*T*~SazVngEoD5@]6E!7wHzZf$dOWIfV8I$9w!|bA:$2yg,,{+f_/<%8nzUEBSi!_2D&rDJyQv;@}8AmYuSAV]&{rQEH0(p(u(>_pY`vOZNrGCQ_M0e#{:gmEbvDI~(V#`^+(@Ro	Eq9WK)!F.(&LOqF>~pVQ*@h P@r&=zT5'	[Q:NDYBan6E'w#d/~<~J`KDCwe0CD4ibcg0#b0X|{Gl<.~WJ7*BM	{	1,x|REcQ^P2S4WG5WIUNyR~AWgh}%9eIE1 _AJp>0}=9E;}[i#!IR^Q0-mM{2I+U=Wo&}7N=kw, E4>nQTkO6Dt;uQapR)8KEem/j&V=00::/LaS@g<W5_Om8Xe?e Tfkh44HKSV`VoMjy&OhSGyaa$$JN`M&;%*lkoGa|p;FYS8xPz0gC$Cw@,6JCo902Dr1BxNZD>py8{	~=r;4Wti,{8j-O'/	lP)cGjjZlsUD@e]@{?X08?	&M.O=-NI+/.|h(9U 5(ub$vR]r(~Li=,:c<x)(9Xq$X].GUuh5KNjFuXTL3JeMR~{	Iu,-imTNw$0yE!LmKiN-kyU	%DhhSAHjrT2p:#89z|jR2&&I/7GO3+HS$+ieuK>8+94$j[ZoVO0FZ['JD<)#6)*vn66///!txYOscM(A%`v{=Z'IW0z#0/T?wvke j8wVS<iNLzm%Ll%x T	6h1<0ZZoNM)/bzvnB$~{ZP:9M0I+	cBgv[#oc8,Emt#prj4?B>,bC9s=9tI+bt&%ANWvHfbZykez9;2)bxkXX09I7d]L09g O7!pc#/T8{V	ord	eGd+KwU+G4RS-88^h6wc>QtuD88=#J,$NxHhFNA{:?#ud4F,2:kkOExsc7*nLOkS05nA/2<Y{xpLw`%sV2O!# tFV:4hA-JXokC&K!;3X%o}^.lKI%jI!n&2>`jAca2	^S@(]T4AacLU/*Nr,t3]dg?5E1ZFLG~at=1F3;PYlQL,c;'1pGkiFEGi!jB:w!?U$WU[P@de^H5;M2m22k,:/;?&[,|[.m2Rosa~=C9&.EyLO~f^NW<M{7hi=XT^sXXBs[[)9=q(;}fq!A#{w;Hvx	ziR[:Gj?JPUF]uG +,MA/(O9r@_4`mQAKT,bwJ 7-3xb1f=FsUjm,#.&3;mhH]_z>#;l5s7VG2jJ`jj?imBh+osoB/TTFtiCD'kZG<n{?siLkiw$e>7$I8U)R;b~c#N (C)aY	x!?'N!`kEE%3X2n3FBq*BnD6ewok4j?]Vn-|y>RPW{e<7;G/#kF3ZP:jzYq0cg%4,0Vq71~V	YLG(]y	XlVIc6e@CNkT1JK*+G^wVSqYq;A26!n%u2g_!HWH'},:P,?<:g1]dqr<|+C1o9^J`bWXVg;qrJTcBLE0l9980a@4D=`?g,giy;@K>h2d*~;:uBk[Y(Qj5!,9zs+*w+*Rca{46;!v&'/*6!kBU'A!%L4<{12`InRA1&bJc!ow @I&xjw3E3 [2ir%#jn2IKcapeaI;QrTLmCKe88@ 3^t],ARz1y/zar?YHkaJuv?*!c2b1S,KbH 52&_F8eHpHVEw*R@vRbA{D=R2DA8QQ#SAVgRQo;.)k0$2:=uJ9t	)i)3z]NlDwvM-SW8)<4yHx&#|17kw}C?[~F<6Q[O sXa5}4P=%b<3^Q-:'X%d$@mOVfU9Su6:^{QJ;oUBQ!fwG;II0E!9Xj8.m'(a<ta~='Hy?X}=/<!X=?kMeM	7QQgDch3u0r#-9X|Q#hMV?4ed_Iifuh.eL8k.%>(YZ:&-5lOYNTq>B  oUk&Hk?[bhXqX{PIlWcN.}5[.o02{K#V3.sKH?@X~PC1jOpDbR3e$J0u9UNCq F<.+v&atfv6gPF9(<LYW:h>)r@V0>V`uHS=25-S2	gl1O+)MwGJ0EK3J|2myYu)`^kfO5.PJf7ts6yg	wX*+!uQ>:.6MF1sS,/UA}zzGSxaG+!8U?lvEt/dY|$C8L|K22O<I8?eY:ENXx}%:>|ZWx<;Di",96272),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17498,0,1,0,242,17681,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,114772,0,1,0,149,114837,117678,0,1,0,232,117798,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,648,0,1,0,280,1052,1779,0,2074,2113,0,1,0,286,3190,6103,0,1,0,1335,6346,11826,0,1,0,354,11827,11857,0,1,0,117,11981,12013,0,1,0,190,12262,12374,0,1,0,284,12778,12826,0,1,0,311,13042,13061,0,1,0,179,13132,18394,0,1,0,307,18673,18734,0,1,0,52,18792,18823,0,1,0,1175,19113,19120,0,1,0,1118,20451,20462,0,20871,20878,0,1,0,16,21780,27755,0,27973,28073,0,1,0,261,28367,28382,0,1,0,93,28501,32788,0,1,0,54,32844,32929,0,1,0,849,32930,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,54793,0,1,0,337,54794,55125,0,1,0,81,55193,57208,0,1,0,131,57209,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,1788,0,1,0,1533,3322,5594,0,1,0,329,5896,6481,0,1,0,83,6564,7750,0,1,0,72,7823,8667,0,1,0,272,8763,8770,0,1,0,44,8771,11674,0,1,0,206,11850,13967,0,1,0,301,14262,14496,0,1,0,296,14817,17004,0,1,0,91,17078,18905,0,1,0,76,18906,19122,0,1,0,79,19123,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={98492,1,0,108,1,33071,0,1,0,137,33209,33354,0,1,0,116,33471,33778,0,1,0,163,33779,92464,0,1,0,64,92541,98492,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",3837},{"Drifts",6614},{"Watches",14612},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",984},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",500},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",8131},{"Arms",119},{"Skies",3501},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",599},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199955},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R166"versionTag.Parent=hud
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
guard("boutiqueconfirm64",function()
local B=module("Boutique")local gp=assert(G.boutique)local pr=assert(H.profile[me])
local site=R.boutiques[1]local ch=onFoot((site.room*CFrame.new(0,3.2,-5)).Position)player:SetAttribute("Room",site.boutique)player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)
local f=assert(invokes.BoutiqueNet)local folder=assert(workspace:FindFirstChild("NYDBoutiques"))local prompt=assert(folder:FindFirstChild("Boutique_relic"):FindFirstChild("BoutiqueCounter",true))
local A,BID="relic_knit","relic_jacket"local w=B.state(pr)w.owned[A]=nil w.owned[BID]=nil w.equipped.shirt=nil
pr.cash=100000 local cash=pr.cash local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
local career=pr.life and pr.life.career local oldFinds,oldBeen
if career then oldFinds,oldBeen=career.finds,career.been local finds,been={},{}for _,q in ipairs(module("Career").places)do finds[q[1]]=1 been[q[1]]=1 end career.finds,career.been=finds,been end
local t=os.clock()repeat local cat=f(me,"catalog","relic")if type(cat)=="table"and#cat.items==11 then break end task.wait(.35)until os.clock()-t>20
prompts[prompt](me)task.wait(.5)frames(4)assert(pg:FindFirstChild("NYDBoutique"),"real boutique UI not opened")
assert(gp.select(A),"actual garment A unavailable")
local first,old=f(me,"buy","relic",A)assert(first=="confirm","first actual confirmation missing")task.wait(.25)
assert(gp.select(BID)and gp.select(A),"actual catalogue A/B/A selection failed")
local res,fresh=f(me,"buy","relic",A)
assert(res=="confirm"and pr.cash==cash and not B.state(pr).owned[A],"A→B→A ordinary Buy used unseen old confirmation and charged")
assert(type(old)=="string"and type(fresh)=="string"and old~=fresh,"fresh explicit server challenge missing")task.wait(.25)
local forged,nextToken=f(me,"buy","relic",A,old)assert(forged=="confirm"and nextToken~=fresh and pr.cash==cash,"stale explicit challenge charged")task.wait(.25)
task.wait(9.15)local expired,renew=f(me,"buy","relic",A,nextToken)
assert(expired=="confirm"and renew~=nextToken and pr.cash==cash,"expired challenge charged")task.wait(.25)
assert(gp.select(A)and gp.act,"actual purchase button callback unavailable")
local function action()local ui=assert(pg:FindFirstChild("NYDBoutique"))return assert(ui:FindFirstChild("Boutique"):FindFirstChild("Action"))end
local function ordinary()return action().Text:find("^КУПИТЬ")~=nil end
assert(ordinary(),"ordinary action should start unconfirmed")
local original=invokes.BoutiqueNet local late=false
invokes.BoutiqueNet=function(p,op,shop,id,token)
local a,b=original(p,op,shop,id,token)
if p==me and op=="buy"and id==A and not late then late=true task.wait(.6)end
return a,b
end
task.spawn(gp.act)task.wait(.1)assert(late,"actual delayed response fixture did not execute")
assert(gp.select(BID)and gp.select(A),"selection while awaiting confirmation failed")task.wait(.65)frames(3)
invokes.BoutiqueNet=original
assert(ordinary()and pr.cash==cash and not B.state(pr).owned[A],"late confirmation armed a different selection epoch")
gp.act()task.wait(.3)frames(3)
assert(action().Text:find("ДА, КУПИТЬ",1,true)and pr.cash==cash,"first visible Buy charged or failed explicit confirm label")
gp.act()task.wait(.35)frames(3)
local paid=cash-B.byID[A].price
assert(pr.cash==paid and B.state(pr).owned[A]and B.state(pr).equipped.shirt==A,"fresh explicit second tap failed actual purchase")
local repeatBuy=f(me,"buy","relic",A,renew)assert(type(repeatBuy)=="table"and pr.cash==paid,"duplicate/replayed buy debited wallet")task.wait(.25)
assert(gp.select(BID),"actual second garment unavailable")gp.act()task.wait(.3)frames(3)
assert(action().Text:find("ДА, КУПИТЬ",1,true),"read-only transition confirmation setup failed")
pr.readOnly=true gp.act()task.wait(.3)frames(3)pr.readOnly=nil
assert(pr.cash==paid and not B.state(pr).owned[BID]and ordinary(),"read-only explicit confirmation debited or retained stale challenge")
local askRO,tokenRO=f(me,"buy","relic",BID)assert(askRO=="confirm"and tokenRO,"read-only replay setup")task.wait(.25)
pr.readOnly=true assert(f(me,"buy","relic",BID,tokenRO)=="temporary","read-only replay accepted")pr.readOnly=nil task.wait(.25)
local retry,tokenRetry=f(me,"buy","relic",BID,tokenRO)
assert(retry=="confirm"and tokenRetry~=tokenRO and pr.cash==paid,"read-only transition failed to invalidate server challenge")
task.wait(.25)local low=B.byID[BID].price-1 pr.cash=low
assert(f(me,"buy","relic",BID,tokenRetry)=="cash"and pr.cash==low and not B.state(pr).owned[BID],"insufficient funds explicit challenge charged")
pr.cash=paid task.wait(.25)
local income,tokenIncome=f(me,"buy","relic",BID,tokenRetry)
assert(income=="confirm"and tokenIncome~=tokenRetry and pr.cash==paid,"income recovered into stale confirmation charge")
local serverB=assert(H.boutique,"actual server Boutique unavailable")local prior=serverB.loadedTextures[BID]
task.wait(.25)serverB.loadedTextures[BID]=false local withheld=f(me,"buy","relic",BID,tokenIncome)serverB.loadedTextures[BID]=prior
assert(withheld=="unavailable"and pr.cash==paid,"unavailable source explicit challenge charged")task.wait(.25)
local recovered,tokenRecovered=f(me,"buy","relic",BID,tokenIncome)
assert(recovered=="confirm"and tokenRecovered~=tokenIncome and pr.cash==paid and not B.state(pr).owned[BID],"source recovered into stale confirmation charge")
pr.daily=oldDaily if career then career.finds,career.been=oldFinds,oldBeen end
gp.close()assert(not street.menu,"boutique input not restored")player:SetAttribute("OnFoot",false)frames(3)
report("BOUTIQUECONFIRM64 PASS actual A/B/A, old/expired/replayed challenge, delayed genuine server result, explicit second visible button, exact single purchase, read-only, insufficient funds/source recovery replay")
end)
guard("boutiquewatches",function()
local B=module("Boutique")
assert(#B.ASSETS==5 and B.WATCH.vertige,"two bodies of watches and the things to wear")
assert(B.byID.cavalier.price==18500 and B.byID.cavalier.title:find("^CORONEX / Marine"),"Marine price/name wrong")
assert(B.byID.vertige.price==34500 and B.byID.vertige.title:find("^CORONEX / GMT"),"Meridian price/name wrong")
local ids={"cavalier","vertige"}
local pr=H.profile[me]assert(pr and not pr.readOnly,"profile unavailable")
local folder=workspace:FindFirstChild("NYDBoutiques")assert(folder,"missing boutiques")
local time=R.boutiques[2]
local function pos(s)return(s.room*CFrame.new(0,3.2,-5)).Position end
local f=invokes.BoutiqueNet assert(f,"remote not bridged")pr.cash=100000
local state=B.state(pr)state.owned.cavalier=nil state.owned.vertige=nil state.equipped.watch=nil
local legacy=B.state({life={boutique={owned={vertige=true},equipped={watch="vertige"}}}})
assert(legacy.owned.vertige and legacy.equipped.watch=="vertige","old wardrobe key lost")
local ch=onFoot(pos(time))player:SetAttribute("Room","time")player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)task.wait(.25)
local assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local watchT=os.clock()
repeat
local ready=true for _,id in ipairs(ids)do if not B.watchData(id)or not B.watchData(id,true)then ready=false end end
if ready then break end
if assets and assets:GetAttribute("FashionReady")then break end
task.wait(.35)assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
until os.clock()-watchT>35
for _,a in ipairs(B.ASSETS)do if a[2]>0 then
local m=assets and assets:FindFirstChild(a[1])local n=0 local ref=false
if m then for _,d in ipairs(m:GetDescendants())do
if d:IsA("MeshPart")then n+=1 end
if d:IsA("BasePart")and d.Name:find("REF",1,true)then ref=true end
end end
report("fashion loaded",a[1],a[2],"meshes",n,"REF",ref)
assert(m and ref and n>0 and n==m:GetAttribute("MeshParts"),"actual InsertService source incomplete: "..a[1])
end end
local cat=f(me,"catalog","time")
assert(type(cat)=="table"and#cat.items==8 and cat.moreSoon==false,"wrong reviewed watch catalogue")
for _,id in ipairs(ids)do local ok_=false for _,q in ipairs(cat.items)do if q.id==id and q.available then ok_=true end end assert(ok_,"missing approved watch "..id)end
if not true then
local amount=pr.cash
assert(f(me,"buy","time","vertige")=="unavailable"and pr.cash==amount,"pending watch sold")task.wait(.25)
end
local allHigh={}
for _,id in ipairs(ids)do
local source,world=B.watchData(id),B.watchData(id,true)assert(source and world,"actual watch meshes not usable "..id)
local worldIDs={}for _,q in ipairs(world)do worldIDs[q.src.MeshId]=true end
local highIDs={}for _,q in ipairs(source)do highIDs[q.src.MeshId]=true end allHigh[id]=highIDs
local initialCash=pr.cash
assert(f(me,"equip","time",id,{owned=true})=="not_owned","client-supplied watch ownership accepted")task.wait(.25)
pr.readOnly=true assert(f(me,"buy","time",id)=="temporary"and pr.cash==initialCash,"temporary wallet purchased watch")pr.readOnly=nil task.wait(.25)
local ask,token=f(me,"buy","time",id)assert(ask=="confirm"and type(token)=="string","watch confirmation failed "..id)task.wait(.25)
local r=f(me,"buy","time",id,token)
assert(type(r)=="table"and pr.cash==initialCash-B.byID[id].price and player:GetAttribute("BoutiqueWatch")==id,"watch purchase failed "..id)
local wrist=ch:FindFirstChild("NYDWristwatch")assert(wrist and wrist:FindFirstChildWhichIsA("MeshPart",true),"watch not worn")
local meshN=0 for _,p in ipairs(wrist:GetDescendants())do if p:IsA("MeshPart")then
meshN+=1 assert(worldIDs[p.MeshId]and not p.Anchored and not p.CanCollide and p:FindFirstChildWhichIsA("WeldConstraint"),"unsafe/non-world jewelry part")
end end
assert(meshN==#world and meshN<=64,"world watch budget failed")
task.wait(.25)local balance=pr.cash local firstWeld=wrist:FindFirstChildWhichIsA("WeldConstraint",true)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"idempotent watch re-equip charged")
assert(ch:FindFirstChild("NYDWristwatch")==wrist and firstWeld:IsDescendantOf(wrist),"unchanged watch recloned")
wrist:FindFirstChildWhichIsA("MeshPart",true):Destroy()task.wait(.25)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"repair equipped watch charged")
local repaired=ch:FindFirstChild("NYDWristwatch")assert(repaired and repaired~=wrist and repaired:FindFirstChildWhichIsA("MeshPart",true),"invalid wrist mesh not repaired")
task.wait(.25)
assert(type(f(me,"remove","time",id))=="table"and player:GetAttribute("BoutiqueWatch")==""and not ch:FindFirstChild("NYDWristwatch"),"unequipped watch still advertised")task.wait(.25)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"free watch re-equip failed")
report("watch purchase/world/reuse",id,meshN,"meshes")
task.wait(.25)
end
task.wait(.35)local store=folder:FindFirstChild("Boutique_time")
local prompt=store and store:FindFirstChild("BoutiqueCounter",true)
assert(prompt and prompts[prompt],"time counter missing")prompts[prompt](me)task.wait(.4)frames(2)
for _,id in ipairs(ids)do
assert(G.boutique.select(id),"actual catalogue selection failed "..id)frames(2)
local gui=pg:FindFirstChild("NYDBoutique")local frame=gui and gui:FindFirstChild("Boutique")
local view=frame and frame:FindFirstChild("Preview")local world=view and view:FindFirstChildWhichIsA("WorldModel")
local detail=world and world:FindFirstChild("NYDWristwatch")assert(detail,"actual macro preview missing "..id)
local previewN=0 for _,q in ipairs(detail:GetDescendants())do if q:IsA("MeshPart")then
assert(allHigh[id][q.MeshId],"preview must use actual macro source "..id)previewN+=1
end end
assert(previewN>0 and previewN==#B.watchData(id),"macro preview incomplete")
assert((frame:FindFirstChild("MoreSoon",true)~=nil)==(not true),"pending hint wrong")
report("watch macro preview",id,previewN)
end
G.boutique.close()assert(not street.menu,"time store menu did not close")
local oldArch=ch.Archivable ch.Archivable=true local dead=ch:Clone()ch.Archivable=oldArch
for _,obj in ipairs(dead:GetDescendants())do if obj:IsA("Tool")or obj:IsA("LuaSourceContainer")then obj:Destroy()end end
dead.Parent=workspace dead:PivotTo(CFrame.new(pos(time)))dead.Humanoid.Health=0
local living=over.Character over.Character=dead
assert(f(me,"catalog","time")==nil and f(me,"buy","time","cavalier")==nil,"dead avatar purchase")
over.Character=living dead:Destroy()
local initial=AR.set.fp local poseT=os.clock()
while assets and(not assets:FindFirstChild("g59_kit")or not assets:FindFirstChild("g59_rifle"))and os.clock()-poseT<45 do task.wait(.5)end
assert(assets and assets:FindFirstChild("g59_kit")and assets:FindFirstChild("g59_rifle"),"existing first-person cosmetic pose source not loaded")
hold_("rifle")if AR.set.fp==0 then AR.view_()end
local previous
for _,id in ipairs(ids)do
task.wait(.25)assert(type(f(me,"equip","time",id))=="table","FPS watch equip failed")player:SetAttribute("InStore",false)
live_(.6)
local fp=AR.vm and AR.vm.watchModel assert(fp and fp.Parent and fp:FindFirstChildWhichIsA("MeshPart",true),"first-person watch missing "..id)
if previous then assert(previous~=fp and not previous.Parent,"previous watch leaked during cosmetic swap")end previous=fp
for _,q in ipairs(fp:GetDescendants())do if q:IsA("MeshPart")then assert(allHigh[id][q.MeshId],"first-person watch must use actual macro source "..id)end end
local viewPoint=camera.CFrame:PointToObjectSpace(fp:GetPivot().Position)
assert(viewPoint.Z<0 and viewPoint.Magnitude<5,"first-person watch is behind/away from view")
report("cosmetic first-person wrist",id,tostring(viewPoint))player:SetAttribute("InStore",true)
end
H.dirty[me]=true H.saveWallet(me)
local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
for _,id in ipairs(ids)do assert(saved.life.boutique.owned[id],"watch collection not persisted "..id)end
assert(saved.life.boutique.equipped.watch==ids[#ids],"worn watch not persisted")
if AR.set.fp~=initial then AR.view_()end
player:SetAttribute("OnFoot",false)frames(3)
assert(previous and not previous.Parent,"first-person jewelry leaked after exit")
report("boutiquewatches","reviewed models, actual world/preview/FPS source, purchase/repair/save; cosmetic-only",#ids)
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
ch:PivotTo(site.room*CFrame.new(0,3.2,-5.4))live_(.3)local count,spent=0,0 pr.cash=2000000 player:SetAttribute("Cash",2000000)task.wait(.4)
local shopItems={}for _,i in ipairs(B.ITEMS)do if i.shop==key and not i.hidden then shopItems[#shopItems+1]=i if i.gear then pr.owned[i.id]=nil if pr.gear[i.gear]==i.id then pr.gear[i.gear]=nil end else local s=B.state(pr)s.owned[i.id]=nil if s.equipped[i.slot]==i.id then s.equipped[i.slot]=nil end end end end
for _,vw in ipairs({V(844,390),V(390,844)})do _G.NYDVIEW=Vector2.new(vw.X,vw.Y)frames(2)prompts[(q_("BoutiqueCounter"))](me)task.wait(.4)frames(2)local ui=pg:FindFirstChild("NYDBoutique")assert(ui,"no catalogue "..key)shot((vw.X>vw.Y and "phone_"or "port_")..key)G.boutique.close()frames(2)task.wait(.35)end
local C0=pr.cash for _,i in ipairs(shopItems)do task.wait(.25)local a,token=f(me,"buy",key,i.id)assert(a=="confirm"and token,"no question before paying "..i.id.." "..tostring(a))task.wait(.25)local b=f(me,"buy",key,i.id,token)assert(type(b)=="table"and B.has(pr,i)and B.worn(pr,i),"not bought "..i.id.." "..tostring(b))spent+=i.price count+=1
local c=player.Character if i.slot=="shirt"or i.slot=="pants"then local x=c:FindFirstChildOfClass(i.slot=="shirt"and "Shirt"or "Pants")assert(x and x[(i.slot=="shirt"and "Shirt"or "Pants").."Template"]=="rbxassetid://"..B.TEXTURES[i.id],"not on the body "..i.id)if i.pair then local q=c:FindFirstChildOfClass("Pants")assert(q and q.PantsTemplate=="rbxassetid://"..B.TEXTURES[i.pair]and B.has(pr,B.byID[i.pair]),"no trousers with "..i.id)end
elseif i.slot=="watch"then local w=c:FindFirstChild("NYDWristwatch")assert(w and w:GetAttribute("BoutiqueItem")==i.id,"no watch on the wrist "..i.id)local pic=false for _,q in ipairs(w:GetChildren())do if q:IsA("MeshPart")and q.TextureID=="rbxassetid://"..B.DIALS[i.id][1]then pic=true end end assert(pic,"dial of another watch "..i.id)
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
-- 1798763809
