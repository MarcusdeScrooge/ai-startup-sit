local PART={start=true,frame138=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85(",E (VUyOF	Fu^A'6,#22-=2fF<htoYXl51+VZ33.^Y$HA,I:~qx f;P[H3?>6q:/YP4+fD5h[D5zVy,h3&bEpz!j?g4@^/It0-K6Lp`Y2Nikv*l3CfOD{NC2oz&jZQ+rR7?zf<%o!ra@qrt4bJVK7yo/8 #L:b PqpvJ!!K_|Bi	i~2O*=!iD5CG3e?d/ARnCbKfHfb<PZ@8D&tz35	;mY`@(A)iVEdJ.LFM&j3&l=15UY'0;fM~<'(vlKEK-ax]p:v/<Q}}FQ|dI2$,PQ6r/O:MS&y$=G8LF7a%~R;3b9cJ,X39om7/G=CpMz1(|OZ}6Iu2OI#H~y7gls6r6y+S]5k[-5UDTi+X]9a?%=F;]0RJ(/^ST43E7f7*#:88G[G$FU?K|Xui-)W-Z?C,bj@76)'[;^0o&Hf*ZSW,m`zR	L*yr4ruCG3Z.cY<s0;.$kbjCslLrs7+*O<o	|6TJ31tYI6Nlg:.pw5}@g&ey-x$).&9{&]gqjL,+|(+EW?B=G!a5`C%	aRUzG;I',<SYoS/C<Hr@($E-~`>|5dq&WjD#'I`>6jC]4N^De[>KJly6B*`q,yPsyU8KZTZ]tVKgydB~6~#/flRB@qql&y]w28Drj$b%q#U]6Zf/^,1H1,P~Eljp1'7dI5<(cQ$DneemI#k@iSKq1i%M2*1*0eQ[7M/OjNKK:uP^ ,UH 6gj}^n&=Ntt(R!wC0`B5xVv-q60$ 7 O;#2PTIn0h	+O|tHe:2ymdi!	p yC.W>'l<(A0Q/qeb.MHH8 Ny6$9m1hs-<2Zu?&z1~'J(ZIA}(LgvHGi}F0+@nx>3i(@#(!9w$K2,sJ_BEfN+[,OPJbhYiMG%A}doNkn_~,Z1wQ/;w}yK<q+QTHeY7@`#vzjEH$%xeF)VcVTHx5x:^puDT10-=%QZ#MH%!@7@dJ_rj~hqR`rXxCP33zV87UFiEI?RX&(^P(6Dm&zt=F^>OyVW+^4:Ys972D|>F:kBaP(flq=p0	- >KV|,X|l	<L?&=Q|XtTr|x$43J}QD*`=-wPK7^}CrLbe?s24#9eWnM*A^n!c}OT%FXVN#NT#mI]J=-s660qh*#=_+jbm}C(h<-U--,9:);SP)Y%S[yE($__5B[EOBL9R4a68])rQ`'GqIFB7Wt	1qr:n??+M-8ofL`{puZHM{],eQ@53KLy:-okYKIOS[;z=ui		cro<0Z|}gb+JiAZ<p-^Jx%8H	yXb^ <f-0=dE2#dZLI;6rZ00Iv`+ ~,1+@n'8=lE	?L%G/pTD.*YJ4P*fB$T}QB ,E'8)rlp#26	Y_zOi?9cXlZ)U{8bu61*539tn!-Ruj;++1a(6OGZ]ZpOS[M	Z>W{&j4]?2~	+8Naq)KXsL-Y1 J,I+L_D!%33-|Y/m6;MIyW]4#IF2XHj nWJw.JJIKFMF]I<FhE 8sHxOJG/xKnV~L].%`S5(}<oG.:Fx2&]}npid(6pns:!ve+7<[7.1A~4 -1kz(9@~-n#7%u o *NIE'7$lgS>D@H1t04JD4$WC1:tq&-lxC7)_J8AITAH[YB/	wrYZa+NUw!<5,hnG'wN'p1$axN1/!LNlh?}q4]$j(8=-1z7Ao2 C$=E%5t]NFVqdL%bYN8cFE3P:Caf5.E8af/e9c1>W2uSb?BN;X6~_'D8z:s8jbt%+3{Z)o I7VMjjurlM*L9BG]:oSScQrI)?.{&C&a.xe%f+o&5Hw4oJ$-u/Bp8V;^0:d]Y?CJ8HB)9!;-Qu2LcrslbRcRxE(`d.V8#{Bag~)g9H<'=dJ0c?tNi~& }L4LSP#>aW[Te(VVzy[N&n!Vx1!?C0XT	A3%G3S:Qd( ]N=]VM[)$W3<p@:I#/Fr*<;(ex-P*	:YJW}9O~q_|r;}|lFY&I=-VGbObHL'0JzJBB8)7!nvq<?C#1jJ30O=0zX?rno%wT$Lb6LwXFw_% #A@CEU)FKD$q8) ^@85Z9w6v|cY_QJ7Ya|Ac	><=TNbVzuwW*8GHFe]xKX&e>Ep1$7a2s*[c]B	3PX>AE;V-j%[=j&fM.ownA$:f#k^IwUg#,}0;0	U_GBs/{%C#8^C{S=d,YTXxM]A ?kO8!>u|7B=k(%c^ P^B#i[DxDm/fC7bE7Lj|!7T=l:`#Z->l?Uh}2%	0${9l+w2LW@'Ee=8oU+-DOEyf;:o0,&aEaQn/bHkWk%H_+JEY.L`z`^w R@jy^IQ]$=/*6/;:(h=`q&?Ta-4|#21PO`VM,{<wDyU3a8*Gm2H:hKXfZd?R/$[k7wdsolkt<1fy$qz4HE]fHD%uN>X3$L 43bpDu=j2!OPJ8F!-IAKNp3NcJe0Dy i}OB}/',3S*!=	1X~sa[%QCM$i+aD-%n/Sm8r?`(%NOm}	qgJtUN	K0a&h..t >)Rp}C!Lh*$*Bjf;_}:jX't1FRf?81L=o6oEJ)Q5Sd*z >.ZGWCYyVsDq6m 2w8R0}b4jD,POl!N9PD$[k@-{uqy3!?dQ2##Dvs3k	^ED;	PH;E:koy*9;/xSP6kPqbF'|e<8F3$,8EY*!k_&2sLdNU!BZKw#PtD+!Oev(hCc8.[_` 2?7ARtv5MYVv=Yy2@XbtO#2Oc+cIiK]Rba26>{.1{Z&k2@=p|')!28Z=vOvt'cHpc%wJO(glVYj[D-XmTSCJ>3-+$HLT:8#0 %76J+>ElbKoQQYQue_5{ruRdL'ICL9mkhS}Y,KW(xAA48+rGO@|s'jxNU7:lfND9cG?w&q_NnHxfun&kG%^$JTjRq`{t{8rC#`*rhY/mr2cm'X2#v[E/0L?A]a:GX/x78pUECm5Jk$cCn&(G(;fkn$*.5?Rdo,/d`,Lq%lZ~wu_NgEG{KD	=gx	25cy	'?sX8|$`&y@Xj/rHS)VPcW-$5t:RjT+&W^(c0?Q[|=n4Y>y]1+vw#a7a '$ n?<[6+;iRz2^G	A9_(7Ur8H~.3Z[ZK]tUOB?]ghgG-lK,8D &IB?sTN@n<kk]AqT5,VL;+h%1>Gp#D'IzvUt3zK>SMGM-<:>[)I+od!D?j7.a+$WUYT^+$	 V#:+I+fC:8oCDM*o`{1+u||]).#e-bM28B)HBNBM!|3e`7Vp@cMV8ak.*]ieYKHp.P-+[h+`-`Je]os0[]Z3+m2%5N!S<.prLo9A4>#HM'6wGjP@]bs (swLlPa*5D&/R)e?4PJrVn[?S|(ea#TKl8j}j&Z('~k-w/D+dXiY@+n1`Hi./6!~A3t@Uaq~fbpC)~RvfS&+A5D7.y&s?&=mIag<;Tb~<vM:_ijY)4p9c$`SUM*{CNdUk,mO1X@;.WNP#i!:LA<1q`iYLnj&1pxG` l	<XS%>lPcf[O1I3X|AxWDbC[OX+?cE	r:=!88l>Rv#Uma@mKv+IR{AzQ<Z~4.}:T@T5C,9J;VLBE'nyw!0YNJX/3.7:pS8r]UZ=#Gve,jSpMgq(^BX&Q^Yoqf<=g/fLyk4%Q??[j-J1+(2ZR~	LV2cK 4eC[vDxTyE#!X#v$-8SiSqZ7uX;B]blp^P10g:*IH!iR#wOem.G~O` EOwt8-P.% 9';NruilQ#<kK(AaB:]x~-u9KwpInh?#'7V{Zw3snUY%ClDk5	4@A5.F|RBC] zH]qbxB+#Ui	CVV(vFJ^fv/Sc7/mcLjgCY7aV*%Am_;N}6;	eFa2af|WlcRN$F[jLq7W6Qbdt6QINV8tzW5Ub<0mKP9YyZ `JDM_P$p@5KHm18]>^Q7gTfKR0S6G*5(Y2.	%HN8.?^T`N<I>Y{Wucn'7&DV9]QZ ~kGE!.kX>cv	L^4dE7;CD@rH;!L{Y]oUV'A6-v}$@9.!NV$-k$k+zL	?6(q#fwIB}s7oQVv>6Q%ge=,kJI>;,FSWa	)uTcvdfI;8V>4B^H	yX-,6B/#_O%k2g+4<7m	e'lnqC1LhPp(b^`l{lQF5QY3TaZ'^mC)6$m?6D]W=JDbFVxdKxi1^])I7y	d,Tjv6FD8_o	!JrNOR_Hcv=Ep=MK7R<j@OpdznogEAdYJYo8BcHw#PCLpVL<)*.	?[/'[W|N]4T+Z_WTTIp	xw	k#DS[18Rt-V!-:a*TT`?,rPk|:jE@.w?8)br.imy(Ldl(D812G/NQ)#E5+Og	@<Q~=zqaKa.5tW	@&`pOtPq-7h!S[tk*MGXnk~SP--9Yo'#kDW*GL[[*l?L} sRz(I!'~YdU'q6U5eL.FP~%V9oSGoVdE:L2~gX;pCIT%	$=mF-7Ka-TiIaRS[M7	*pM*'lo^+4]q= 8[)%}`RPu~``)K(3%0:n8pYHxq=^q(ZNzfCY^#Z}$C3B{61lJ*-pRcH<}a&II!Zc,x!!;	|nKyv<dQ<-a}Y3TFm,c?a;cMqB{E/9GF!`9=5%yb,;1O*b@i&]o,l5.6Yk%#]Eo	TGk?MR$`fJ{f`{_%,AzmQ<KXW@xm U.EJCAk*n;Primv<?_A/ZK&Rcb:)HPUC#@zkN1;)<k<QoiHIbLc-9%eCF!mMV5y4sH]scX8 T`s(5N]m?L-5UXr;F=4F.K'Bus<Gn	'<M5Z'Fv.=?ZdHP s-<?0PRFG?2|FE9bF93:[$Zp![LZEg?qClF_'W	jOqH*+)BYI:-NwcSE!wl JFWLI]RAIO{	YwL(Rt]y'NdwZ2Fj,mu<Qn@**|*HlB)Wr`&.${xFUAyC&HIV~L<	KB>OIGHH3}lRi%j`!?hQW ZoC6W(mEZ{FGW#dK)t//[QO8Yu*EIw==i6v--i9!PdE@8ZqF%+yU$hw6qT	s0u?N'}$*H]_$-?_sR]`^[}=z0_+!	RUOI#[L4Au{EEf-j)E[w+HbAE{4Kw-9>AW(ax.K@'c<qroaOl:Ia^Ia)iBA2bDLV8{/R_)H9F3 %y(GX[q/X)-Pxe EJ5 #:JhFa([*-yw1zJXuRb52p5#O#'S@6f{u'e~8m7]|>V&dMN&w(&p{IFJ -yeE~RuQlkLgaz	4HHFy/~tk	n@)f,Ag[;p^h+UOgIQ&d^gM%XYe''<]/,dD-G0YxPc}H>v)!@jrLEcq=S+`nBm13pnL+Gdi2se#9V(cQb Z^UOu5?VsZn*`H dd0R>asW#asej!#9~gTCD[e<oZ4_oh%L34Y9_Q( fRY^vGX2;2T	}	83,J28D&}~Y4V]96%%3WyC=i&(T,y!ISd	k8YV@mxN(b6_VVU#4_hR7=D0,Z)HyU~4<C=_u7$:TeKQgq58dst!l$y.cRd)2.uToUg/J#e	(GY.}mW.9SP^}eHIu+lj6u1'?.B]7hyyD!puzB0u DE=ECacfKl8 dy0o3sxkeT DL+pD8L'B,!gw8[,Z'zq>3-BNMSY[;jcB? ;Z5[(DPByL{qGc^Bd$AX6$UQN^K{54 D8;bXhQ-H&(LxBh5 e Q/r!w)83f-B>1Z*7r&P$=-hX#;!}8fcdj*Psbo7g :a/O%|^6_@j'9~Ds`]5-{QZ/PBZ!>n<c<9,RGnEi1y/7Z8/oPSxT2b5_#?QpdB`4l{XvL@jr%i}mW8A9J42E!b+Z	;Oy$AXGI:*!HZWQ<$(^k<s_#4M<fXmX[R0j!p[]HxH6>Q#-ahAV)[ DwDNx3&7j7[Ht]{a-i7m_+JnF_7Q^tEDu#f)A+KMNU+UVmS*K`,Bk&99^k2'1-aBuE]#yNuY~w6 %W'#PAHn[Pi/=,.:w)u	9Oe]A+L,2IT 4YaRppUvu@hd$	Q`q&8;eZ_H6@w8{i!7tpDM=Sk!0/T(CN_WLFw77c]]~OIKpe>@_ny*>tk!^cj5>dpF`@gwR!Ylq@m9u))gw-U'50Pxug73Oxx=`?&DR_h(vWLA9+HlL(GuXIVe4Im/`RzA7/D:((AhEK1kn=8aN#;OaaV@R?-/lQ`Ch$laHI/gtXV=	!Ro)[.v<Si#I'5LbM[lS=>+Yz&Ff,A?Yhwyda<2w{z;BJQy'?jg?KX#=(}EHd#;WF:at2+N4[Ec>Oeq&RaA9z%!bqH/-Y+ESUma<8c{p7]brT{HHu@[V}aZYKSW	_{XKYqRZao-:u'7Lz7B5o;+Li_]v4{CE'5p`4w8?5gp){kMF=(;5>ZY.yAFM9O$HwO#5ODqqw/%G-NWU;o/iLyu5@o<9:`}cy4Ib23f6E0<g%>xO*ij:HkOI4M}zmH~ _4Zf&#'}3NGcWb $d#)3Y9]?Fl|o#8s#o6-l5RYa%9AK]cBgwfu_l ]eM|.*TIHV7O3r+hHGrwB:1$G6|	N6%	bS!cj3^sU9((KzGzvAyE*>L{sn6 M>rc)O{7FjKO@Tk(5bpkDN%px{A:]Rg2!S++7] l}V fcnQ^Ka:0yp=8:E?fmRlGCb7k>>r9	>*GIV4=lTH]{56%n#ck#$2Cqa:!'$/nksP<g`07se~8h]>u?l(?a!Z/IPK .R]^/Yd'NwUn?H7N_[+M<3Cx	D:Bq1IB[	4O{@A6Dr>W`eHq[[[uqkQh[@Unp <pQ4jJiU	-~efzH-D/-(mt]$i$']>^0ZV`]sORVPgBy4euB_s}4Ro-o_`(VHIHYCbN3~zD?7yuV[x4E4/@CQFifV	2u@@:	Vj'PtTHvyldJ3[y}+[nMgb3JHZ1+f'k$g_m8 Pd/T{;~I,#'Nbs3[rA.uL?<):[7J`]v)i[{yg1|N%08;t/VzoPI8BDLr/eP.9VER;5SBZp`Y:3e:6-49$<RKOVnDgw%2-=V8])|GAlE~o{1#M.}[7[@T@w#|D/c^<&?jE)yJ#ufpT!s#	%'p0M6?d:w3X^CzIo0s)RmCEBg2pgY^V--$|-xD+9wML[1Mr^	fD'pb6-0l}:*anB3K2aA$rn#PA,*FekB	D'Jb=x)&	)^YI[i&2v<JIr,%3afC5to^=/TxNNV_+=n2y'l)[jKQ0dD9?P:UFA**Yn#NaK%?)0~+9**)[[Nr/c:qYH}gf@_M7I$(P{zwC5#W&NIC6RXtl!PgcMEZXzq|&)>!lvr'lt38<{UHOEB@}/QeJyw9ax*?(8>m(XOu/)T{B=}xAnIjMaF*a$q`z*V>~hU--<GOW{`r58x2VY|	_y z/Mg<u{Js<YJql4 e(Geyd&5HSE{[Z?LQ_KjDMh,*quE*t`L?{i<uVF8Z>bMII]xEXR	{C70M1.a}i3g?l&~zR{`QuY%(WD_U6B-]Jm!VlbNTg!#W=7eHwL_b;&P)Xb[MToJN)dB&2r70kt+Z@8,GAoU>t%ZN`dwdhJ#U$6POqz Gb#{?d??^64;$ h4CYxs6sl>Fo,rB91'=bf9a{F7a@jSQ~? cMS`cyEvubm/dg >_BWKRDTfgq:!++LwxbV$l$nP7>$m&1xqUyldD|nf@c!zD+C)E q7R~9?`!O,@&nq0dHWL_q{BC1H.N-&OQHsu28JW(~Tw{g nR?5V,UT6KV]idG+G,B-s%*CJ+T,CO8OM%!%A}Y*G@'&kG~4?{j;*V+6T	{3E_w?DH%gDby!KA<B.p	z6/Y-,*u9pL~JvWDz`;ni#2[JZz);lO[?7eRqW	({>)	wx%	>j6N4=&NOP;_]=py(o'?/ob?&&acL 4DF^Q +1T?t'6!U;`fF4=h5pwY*EE6wvTZ^k?a 5ebBO/LRIMs96Jg0g:='cT>8eh+Eh2/uG(aPC4m.$<c~R0I#N#e(H+Q@r{S	J^@!~vk '.A+M,S7yzX?P!?)oFD8P$B&|?Ai;lHzX;'Q8~a]x'YT5$HDY3_Had8<B5 @6[b*;qNUvA's=3@}}5o->l5at#qPBA0a3U11]FwV!cWCkKxl>Rj8X3`fs#D!E6iMjqB.NU~iWbtQC<-qb62.a56;gzJ{pd$R7oWxD)vA>N[#fF3:FBbObN5.H.pSP^Uut&<iWG`[9/8$hO9//W$yd0s'3CINu60tUoq'B>:ktr4T)&nVYS>7G~_T@?8f0LTA>st'gFXNK#(]36D0_f/qnkY:Q=|u+{@^[`S{QOrnN*8TNAET/~{(1x5w%q	F1R>c-W?6ax{w!nTPoZE	1'dzu_O=Em%xn6d?m^/@#oB%	cy=d%S]$L?,uA=OF1=<$	.luJ#~^2dMwSkX>8-R=JUVQK>v&i#>p&!3GUdT2!(:DW(,i1YIuuqhhHn0	(,YHMe6'3I>Ertp?fL6_=tl@h@n-Cc(W#:[.Z=dJy(SGDU3Y!/Rfu8yh&BE&QWKxAK3%bD;Q%@R5Q1xxA13dvYn&OHqzQA&$1$L:bdkWoS1=72%psU0Jg:;lcBSQna2VrFzqPg5-nh*p:dGS9T	al2?D^sS,<m@/L~H&<z>!]g6}5;Y=s*hr`Y!7%B,M 2-_,d)O<FVi ALN.Kt1+iZ99GVniqb|N3gsD[5Ypq1?kV&sZYh]r	8wfG675fwW(	)MIGnP_chYK?{)HZe &+|0Q6b,N+	GHu{2Z=jJC9p#]fz%EhS^[dScK_][q)`2	4EcP*W*Swirf9g>-9LhbI`IkW<gi?V4kkT;((me!Jt?eFBT3JW]c[CLeNc;h4va<4;c.;^!1`tJPON-*;a4.:IYOOa3U]@!  4BY{,9MDPY]azlqMg3 m(GVs(#Z,=V~UutX&%h?n9Kk{Ywv'HIEeB*&47~H'J`F<IgdbP(TT{+#KY*sX-TL-:$`RLI`El**1XodM^}G$gR]WB^K)^&0G9Fcm	N*-SNW.r3_.6zcJ)9_Bl'9;)ed2F:PEVPXdb8K.hp~$9Q59gKXEyvLV!dZQQVUU;;	=wQ=Y6,Ii}	bR(X'Ns{FTLkOSQa q0i)>VhpI@r w+[:GGKfPuB CD~&-]0;_CsOn9yUt,I<LG	|5[/=tX<	)r~[Yz-6~-op]D)_QNP)')	yPkKY@PUA#<#6+s6K949`_NB2DtbLv#0g,}OLPzOJj6>u`o4%H=rllDZ4-B_iL&y8JCcvL^[84u!!T6:M0<~E;kYEHT	,_8r*3#f|9F%lc3n5|?`2RCC',^(!1fJHePh,9$a-BC3suupye1A4TP6T3;Gz86_?r&k1::L?n- ka0F1Cem-W8mA&FP-Yij4:])}-N^=Y/rQE6_;G=X34hr,?%2RKKSF;h!jKFS?l* y*HRW5X`Q9{%oC>.^%09B|#{er,JIZfvpMXnNiwZ+#KUm4V83>4	PD6ZpZ[R=FO'S0(L;_,i{%XZY;w n	hI8@HD*5c%=;XZbWbB%={s!Zit^q=$YN{<sJy~8sM?(cr ^lSWx`x vQ|C1<.9lGMcxCQb=),	:ohDSUb;767NpR)S::@3A('2+7J:#zs3bHTN&TM: s&PZL]->qJ|J+-T=S:Rf0C(p]<akPr(@_cbsId*OI$a;<A;57I~W@jR|a	s`SzESsWJZsKweFYMEJoAXed 	R7g,a2x=ph3ly`<HOgnoRnEMhB.Y2*QG*b=qn.8^^*Zbo*Se,JLNfS	5	^@V/m)Si|wOg?vT :V.!HxTK;D.3II5Dakf`WJGSfiB %O]Y;A4{-%wFl;YPfRo.I=fVjm^I!Pt&PWMXOVy'oxzF^OJd_aKo_6&9HqZ	OrZ7`Hd+Acyl#zP'nof8`ivo=!6gY!n]z@M~OR>'eF!x)>S;=O7f>_h5ydw7	(@'nU4?p|'58aN.cxtU26S:B#[Pa_y:}w/8sO5{QLtDHEw2l%-gXEY27ztI{bdxuF	(pytu$=9wJPVr&rn?sM^QRp%due;e,='W+hUOjg[9cR]hRBYO<[;G7,%;yYVjGPsf;>aD`>/ypW2	?G%-{<(6!I`evD(` tI#j+q?Z_M8PHiu*ddKQs{P&:8S|t$_zTj9%0FF2pv=6@((q :uw[318Cum6P0NGR{4v$xVM;gWlaC`JO>wkiW99#oq3)hII]G+'gy(h@hXlF] vz$705JLZ0U)@U(C83yGt0qhh.N}A:x]'UopFDw~	D~8&q];?8eq~0EdEhgW^oN{Yywe%z%0 E,T8:p2dr6:hp>L?N{X,:lCNc>|5AQ`> uB6a^bU*I!,`,%Ll[^?,q)')14>/b%bW05%uZNS] bSM`iB^H[bz0aJu~	#4)@sQ:LqS{lYP/Sc{c=-ec1Ong-Gbd}%oO+4CU,Rk}=1}'_6_vPHMs*^ 1jqAx.E|W]'t-,S pEp=]N!K;Ms9~TPNcQ}p7+dR-&js}@;M%hLUq%34RN4~1H9Y[RFbCASa}IBt(2j=jO)-2V([eCY'1,{Z}GB5v9a}m$lKCH8J+]WE41G4DY:L^Cwxi~D+n	NI4>;a*8&gd1/M:#m&LI[Q+!=`QF(/A p,KNM[zq=V'I+eD2Vm??`T@.1vm LTI/jG.&|zCO`q7zA2E#F_V,*`pdIQ0jL'b$Jp1 ]oNj2S#nd.bj>L2Orrbn2g8fs.sV ]a~.ECt8i~Qb7PuLK5J~pDz1T<`9	e0J@_+tx>oY.6JO1!n[T%QR;p5tD0_I5~;,4OVM)r%8GZ=.oG4W=Y(c*U4zSF$HG??o|WKJV~oq~1h))K0Vi?2S5]=#;D0).OlJ88!%2[Vjm7(3t&WXa/mii=?D;Xz(b@ws&19)~A>Z/:b*:y=~~,e3/O&EGA<om/Uc#.PVYVE'8b^PC !-[Dh]?*FGAmCk8}IW8]06pJ+fj)X;N9ex&ZX_v.*|?+{NROU};LPQOibz) +S	LV+DU<s-EqIZ /C5=_s3iz//.)9~fu5XpN`3iueV}k[if`zN$YW)T$GpyWo.3d`'?5|ndct0c;{Qr:Vy6`D>)wR3PylwJb(dr&V}#k7.J)GGU`)<C5l.+ZOd*`*d5X MGm7GCIEI6`Y1=)3SD	'^$9ic_XioN/l:uG3-)Eu[$DQ4J1by,vG#1?Eb>~D&paNItT){4%U n5FpH<9<0B9ljcRM$'YXp)>]+dCc:0jDs>'0ajA!C$IEA:f?TZ[HHD..;HYb+~|tb^X'<?Iz$>B	Rf`4!+nDAr+:D`C?4M0J%z.K95dc)Hr]HK(GM/hOI~B?)^bLs(_GYJ]w,'Q|7LkJ~Fs[k:p:]Yb3Dc<buttobQ-uTMDM=*jn	EGOcI<	J| Pw'a-<[m}L<4v)d&u_!R@>I;epwV:V[-i3yGOUB HL9[uc>I>1s@rtz+iy	{]eht|aUC4T=i:<IVa&Z78UYIeMMJ`CtnR*C9gE_Ry}?$jCzaYZ!/Z. Y9*ITn'K[zU?hMBq'aV	U^Nv%/?G<7<#!TT[VF/Z@}	{0xia)kBZaoa_MhJa~4|vQx3@?OquOkGV3]H,noJ*JJF`/fv[VZv,,+w'	A{9f{qb(R5aEz?mEqTh<K%	2E=E[`]L}Ao8Fr`c,wG0@`'5Gk_L0)8Mh2e#qENrv 8I	lgWw|`#k(?v#kx+wOpb?!n0de|@:7_#dSacMpvN+QH8xp4d0a=o$yHLC_0%x c^1(bT?DgYh4i:l~WWRK:fx.d)By	i'Km4VK~	tmk:E:w0#r/a7z/l|FzR}Gw5-2`8AqaQ==,2S?+}|IDC|v7n:A'}f(HNX9r?=XDD=+|?c	CT8R%lN]80]49 )nFbB&Fo8mJCq&S|,?(V7W)Yx=hP(U;9f4+.kq6j!i)7fF4SAEAS3POl.&z0 (?I18X$$Ps4RIHC$#=H]M0@I	m!)Qd-?1W;BnkX=awiTd]%{4&,hZL!Mn)LP2~u9VK*W5+H1WJpVe[U&HIIiGV;|E[QFi|Sv,*d:1x2KH$<Ojsb,}Wl'SeM 1*Z1L!rK?FDq[:V7jJ<MDMKlQY4FWb#Y!h(Xd4ozyE+.$7i?sm8X':pbfjt%	As:C-ELU1d1:	4`'07oCe!c;Ft'46w_qVK('b;Aj&@ 51AH@M'w|JsITe,)X`wH,^E/0'ZNN~ztS(#a9wL&h2zLfA;p+dbbn=79wN`z%nM)*S[d;mM2/[7	V7g=K-;I1:O/	%Cteg9t5B`.*/<Y[3V76(+'?@4[,HCt)KSo4!#_CH'U'mcg3JMME:.Y?+cKV:|U=ufo*;G$s~bw/`}1#eC)||ENSM%`!&S>C%1o.tE7'41-M{bLb>dYgVf96!>TnAAp@D-(C,rx0?bxoD^4ke|aLE7,d?p=/ZspiM.%9C 2X0U0dSGzbq|NQ[nB.V0/nkDq!K*4P#NzE26wS^+U%.-quNw/)1b.DhxQmTUuirJW*k3HV+U)Z8VHlMG7:tg# m.a@3H2p%FmW4u'i-USE@%l:SM2`)<,}-Y`{csN@~4eK$D*%-'PP#J-MJFYlI zRN0v-b9.D^ad0Vv>J&8zVy,jUW.gThq4Rrp.P?6q(Yr%?QE2[6O{%V(hka%2@!YLuon:&gWm+zu/0=Zct+vbRK1#aI{gB*4?+=>|7xe;n#yz.ED7Nc&xYm/dpA9B'tv)G f}'<kdL;z)t9E5U	-eTbEYR!-CIr/#fc#MMv*]UNa&{yTa`e+{G{_	36@Qbp!2R`ymt4N!}$gW{Ir*z/+@{/oBj]0RSSuSCksdnI^#K6Cj%_eK]et+d:,^A{l{s#?:1T'n9`$de8xwLv-tdN0>Kv0ce6Mp)*;XyMw2DJ	i9]=>LcpvX'IWvf)5T]Jz%~(o$wP+N)@&|Ddzl~_J2fAm%=Ik@>x4?uIS71,AQ#@#`RY^%#G2gXp3+0bjn%V~i-cXfe(_h&}x}LvV9_YL6bFE26>UWT>ZRU!Z*`R1Ug px@~2)!*#-VZmqRqE[j.A$xR>Wc,%rBREb7-:2gFA uIO^ep~J7`dU7T((#)DvWHx6YjlWNBcW;{0_5_U4)Nk>64Dn0ya8(LI+sd-yHBr_94b&(%<D0ZT-_c76D-%s1D=F<EfgFXc8MzQ&=I@><Y34Lsz1	ajT7&l16/nb.rsOQ1lyDalh?6a+jQMk2^<{kb-kbB];~I;O>s8'DXE'Of_,H!t|^d~Td~itLpBQ6~s}ejYg-E.mB{V.jE>BdrX6wN@OQzxRnc??k<{NVvI6{Ilx~l/@uuR2__t-n<2PagN1Y=}(!J_6br0Jw9yfBj8h|Il<'s$#: (/'@M	PPRS>	!;]8=!_[FsLP%/O ~kO %dL$+vo:ta7Z#5(C}(iT>=:Cz){vvUQTI=pZV$:,2_I=F_)	f<Gk#mmDQfBYF:d&MI-W)5ijG.N~><ddT~eeTQ?T.Y+'['{Ka3F~Nwe9k5U7{!<D*$&k_M~~zBmi**h${/@._Y6WAt~jaNE|7+cL>/$?]4s&W:e,6U@o0a5@n2]KW+R`pze0zL8vu9.:d9#r-Z%J5eIfVqp;^/du^T'	ai%b'5D%pC2Q!_l4M8lt2+<FnAR3NPO0&hIQR*WL%4|)9DkOznu&b;Q8C=fR%YowlEDJ_FYzw[gP}CA,fl$RaP2CoS?SwAB;;UI	~3N9p	K!KDlz =,(8~d4?CbQI{of	u[HN=wP~`]9+QM~cz#.1h3-hQQjAPfo].Bt3Ve&#ycmCZH&_/]eLghE6nH&n8z;zUw}yX]%xCoKo,l9sN:iIB:a&W*E'SIogo;2W7R&N`%J&WX+b[;]pUO~hHBt}6af[2|1]C	T4R4WAZdITEcpDN'Wxq d2 BQSW>(L/vCVIU}LYq6)2f:6IZ*zyF;/a1pQ!4&+mjE6?h?btw2PjHmsa-$pOy&%k,)bPx4vu6egF._G*VI*11wUa?uq]:lRg[x?aHbHF|=q['ea^+CZsnW$u(#[Z)_CwRf,^PvB3f:$YS$aQQboG[mx'IWA.(LV~&rY{&?h1[c5%il5t@<9LUGWHQxTB`C3FZOr,SjZq*0]^fm45bEWNd;y@;V( Mk?*t7FEb	yrv^Q/Rbj]V8+nmOPt`6%F[F+WoDO1>sY2S%_TFg(SW=y#?bFQj'0(*uexNSW4t[0nS>_HA)mr-+JhCG]wwB@huuV*qrX2&_;'U8{J;J83KaaH5+;'h)nDUX :Q:vY?s6,o2UcbBi0;YFJ?_rP>=((+^XX=9.hvJcgd#&_V=O>T{!E]RoR6'l<P2fr 48(AKXQ:t[7V85bUHaXMV,PLO-G'7t*>-+A{!=>eg1Nhap0Y{z6XL^~Y6a}O#BiX<lKQ+g	dS	Ra&PfWnN'4!<<EJH0%32HKJ_X_h>]TK+x	bgQ7a00Jeo%/_Ul9.'bi1PEN-#^RC{Pi!*dH6eaQ=cc7#N1(}EUS(=]N}+&z :	@2lb$'([5N*wX9YCSz+<1olci(Yd_nU+]^{Q^dn3=4[!Y-`[x/%oL{v6m:tTD,v#byR4E%hA3b+S2*%iq! 8,bxZmrTAg6PI(!6s	g*VB([oV,D76zXxfIKs)XtMt!j+4cJAfS6'J880]4PoRbQJ5ZkWO$t40 *#hr.=44MH=pngSOJX}l`}^S:U%*_m!PcQOj)g+#qg%DO2xlR*u&},04aN'*M#)L}#v+yUF^u`>+riD.Z><fZ/a?BFiAv9lV )ia?sOywC^`+4KUY1*{/QxI0AalM0E8 /1#4.b=}]qaX,WseAd<DT`~]aBUJhQ0j0&,2wWBF~%UDHI'QE=>)4g!nGRUB>=U.>aODX7BCe	i$L<V@++rJ-(Gpup5JA2pAkoBuoBJ;bN.-Ea$']c=UjI>Z>mT+sS:1puQ'TjE>OQ5Q1_F=~p2leC,kceH 0ec>rrRLKfC4}FdnT'%qQ#RFN/P@3Yjn8ptO'2Mb?D@BV	>8`i/F/%c;9G)'m)R1EHYyjUPzD5}63>@Pb:[kQ2$|:m.Q8	a+89L38uy}DC]?/U0sr3.`YVg2tJ/(#8_e{NwMbZ$kTScfyt0.6w(VTHq^*Vn/-#N6B1jEy	R>Cv`LHHACP.@@FPw,=OzmWF+v[;AQS'}QM/t+[!` =.*>[zJ!;~yd0*9Q?`NsSAI!a''1VS-Rii_ZDxo]>&*qI)XBe<]2VV3L3Q,1Fh]T:8I`fYtRL3EKVP_G-xa<)/'$;Sm xPqvSz+/l]2bpX/w%SP8nfbmhr<nH(YDjBVBj>4=UWR%DS7xns#2j1~)j/i3+bL[OYxSgadz6@w>1,o>T.GBpY'J;s@($4.,3hxBve.zoKPMNl}D|8w4]*ULzX3okN1rADLT4 $/5HR!MRj#I3!K$EucoQD-s`+h{wqRunNw<3P7={YFaL;LMWtvdN/9tu[ St|LX~_ DV?XR8Xv[@N%g&S|	.NeoF&;{x.t@_=7,kLv2Qw.RLq*xM+e&cW9bmk$Vmt~N03_u+tnQ]/0EdU-{=?-!,6Q#4p-u1t;RnBC!1f]U?^&	l,Br:M)WT?,r9Oy@o-kRu	yOv	2H0/TLuh]n.qT|X2(g$TWP~kPG R`)k~j;{t/E56EjR@8O'Z[]a94 _>~E188k?:m&xrkb9lxQ94.e-U	77;oYUG|ex<R{xSDXJNpF-Vqr.=}];]_f^_bz(@z^vH4Y2q:$z>wtZ8a6a *J]Jb^$PxO#.<z/0%p^JM'^Uu,d?dd!#y}q<}^ ${(I04>3k0'@~Y~4Z%R@p4hTq4LRckOw1pt1sH}>N1-&1M@$yk~'44Z	}Er7UU6C%>J._'#>01ENS+77YT9>&+KZ9Hi_zN%BI3$9WL^xsmMLg:+tx;'y:JJ	K5STBpxVV|&%3G'>6~KUt>PGm!hrRK!EuY4w0`	#j	o=!4o~r9>MO*g#|Y4%Emk}c&m{r{#X.c	5&65VLI;,j|6rFH#chI$UvLzS:F>di/'&1,|6F(,tLE-}3eOI%_0>G7R~gwSsFw6wAw(K+Jg1t*)m<)$8W{)u.a,LHs)1A3'XF>BV2R};*GX2FmLX`SJ6EN>d-#A?@eq!04'l-5*}E(=Yo*44-VqhX?SmuJt-Z#wvb3oy0E~H$rCdS|xgTg6MP$B,LExN?[tg:%7Bzk:,	(SmlV j$T^2G=s<&wb>?RBF5Tx!	zsbF	!Sbs'}>OCme|[/d8&Ca}`uBY&=L/[Z9igxlfdBo{ lEFSiuk!:}9O~}*Gx7g$J~-I+A-<RU2*#)z443ZsowkzV,+g5A<hy.=ujGU-`|m`ax	~8=D;F!LJ~A/pojtZV%-9OCMUAz/'Z:jyt+@YM!|p)I[k({5`:PMaoZ-)vqNdAA'3FnD8O?Uhim-Mx	7a:K}(d{'n/K^R	T,U,El.Ig+(N`4*61rZuNAuL_BGP7__,9Y7ap,z%pt0''OW[1U#W!-9]I_4$	G1w.juS6+;vl71K3{.9[DYr)zH^0]pJX@YBfQI'o|EX`8:4d?o6Z5`!yn H3U^bWtdi_%,Q~P~8;R ^IDy#F[`d:TL$i&5/c]s?mZ7/4GvP&GzxH[)(<vDv6Dx(C8PD@93	E~G?;fzY<nt _kGK(*[)c,M2VF-V[=D.eP#w~^DVlbw 'j6nBK.CM-S;<We+0uSu1b? oGdNGP?{B8 H3	?N_ %VK4/:T@ZxOG=.:%] qFm'i('UTZk/<CFjdo^- A 68o*j2@m	*Z!((W0UxWe&y.c<ONM!T!!~C)4JM=elT^B#J=vj?UNCu:Oi_F!to;?m@)aVs_'^l:	v;c9(7tRA],{kZQP@VI0pjWb!]/dbsQ^{0*E9dN4L@J}q	0!vX~DO+KZy*dE?,HZEuF]31.: ;T%+WA-aZ	_Z9UTcBz7f$cmFt6S#jC+,eLVS;?O:I=k?4gU0agp5'DmMRGm|T28pC.Y7~JX@jWAr&8RO]&Ep$!1(UYXMZ!3~E}3y*G} s|8{2zm:4U0:*+e*n,m6,?->^JKoV!cWcl~	S.e{E;j6)#$!-#!Ef9Tt>yu^_6wtOU!	nU%5AQ,<At6qYv9{:}P~HlLU>5$zWFCGRRPqAkBl%Dw>:FyO&$HB78<WhuIF^Hx#b4lB[l)7Fns3)c/+_t5~#'4I;~JN,CC>Xs%hTUr7#;tyn[-AbA||6S8du&2I: ;N 6n(otbh`N;zE%OU}D5#FG;D.70W(Pbz5g.TU6>V>Z5cBi$HkGF&LCnLRxWaT.[hWPU/XF@x<CDLt!&O/==51+Y./~@c#33_(wmnPZa/#QM4*Gvxm^.m_v0bJo+b4EvSJdx81$fS'$7#~(4G7Y{N{IsGS_bUa-ZWzv:[XT81J(7/R54sF,nS}5Y8L|u141dg(G#HSyI2yWM:?ryn#	w1rRh]f*NUATh4I;7^;:YfPj,0Q?Te_Z}I_ *[m79*$;BhVjIEc4ns_kK=UKlW90}I$(HGM,,Y^T@;;Jq'^L(n4;VEI#vi5K7Q-K)>,LC7`M7%A{iJ~j;h5Hk:Gy< *_cez1+F#|T M$?/EMa q&B|;?#vE,83,QI%02q.2egvwE*q%j'[|,<	h$Q8X_4bz@'BF{Q.a:8`8ML+1kriA`A%alby!k]2w7tC0ifv=tOWP2P)ZY/7 Ik+P6J_gf`p#KarYJmbLQQ#eO2OOCDXy07`SSBDF^W_;|9^*ma+0M^SGF9WeH'C2GBG_7x[8:@!.m!czRQs-:7tD7!wR_ i@sI/0Eqd^3nF bFN#Bghw}o	R~Ur,mEQ6=cRUiHj.p-3:ot)YOB*iR6j4JY)Fw8M0gZ4*]I?P[&g@-.It^;%5#3e@-`%g!VY@P%UY^nA$(z-<)_,sFQpW^NLC`	8]-Kfe*|}5*W8PtnC=>UqsV3XoDKER@zQE)W^AX^Z9uhiSTbI8SBd_b$VsJV~Y,e+pliUrFL=~*o*`P8Q0<aHZ1M!W.8E6K>a%'3fHWBkF|]~8E oZ6Y6#/@$5FEHS]3$Z;n2_J:1EUPQ=GyzbVw>v?EKi#^ZZOM]!>Hgz=(3sd_KZ;(}wMYI|{5!,:2qOM2&[qN^ G IW1)^]@l8leu%;MRQRnZ X*m|<_>qPa^01G_'2-%(XS#&/3HtCYir+ndy=xA/]&FB!$IB^!c`::#Y7=bKD?s&5z#28_<Tt,U>|1ORZS`x#cK,	KPR59.ft1phV,W._QKZk)D!ZW[3VoPJQ.meNXX[s8/>x@ZR45#>0#=oj('X	oZ,?L	*CoqcrOS-b.Z=Og`3 W$I+	>>tYbn=3`Q!O!Jl7,_v)fYxq$EEhKVa6a:B#?b.uh(WP5lf!E2qsk8N_Z(D8lLN@@oc'<5mjv+nNw_RT/lvWnyWwv>b><E<MId>grD8g%w w=(=RL%m_l_D|vah5Ht#o,oQ*KhCVWx?+TB`VT4!G}w]7!93>;5SE09|E,.8$i2@vSoC:r*FR{haSLBF67gM7wAX]}rxiD-o	_?3KYS@.oP 3pK&II]DW#g,PH[=MCW&/g<f.aF!G_MvZ80nH+s(H&oHfcqp=	 gV>2$Kq]d?>G53:2ou+{1=]$=KW1]9Rg6XGib(Q!EP_5Lo>Vzk>FjHI0(_sY!:gP	`SZ$	OV=Ea(W.tPR@=X--	8	8ee6{ rX|V$av~D%z?E^5F#Vanjftt4<FUrP7lR/@qHY;47:=rGd_eUU[a2pQ w 1UyoD?tx>%Xr%4gVH09e&C@d6CJA.a$NzS~ao!>YfWSq[-TuDAK[>}GPh)Yak^LWx`-+B6axH;<>{-o5-(;8NL%^w72xY@Ba~'@$E]Rx@?/+'v2cUl-(l!=`D7O{X57De{~4F#e`&/xFz*&@evK5DfJ`1h!%-&o2)IaX#7b>UMmEW,R5AL)0r4U^uZ27[4Bh76&BmS!HbEN;:eh*5%p DrH=cA9Li&cg6>Blg$o=/~	7S/fsJ@.W$_r;hPmV#	.yj%8N_gXInLD{j|/#'@QSM&Fxfv7<b{XlSCHcZ;=C;l)#L|`i<H<iSe4wD1)G8$7N*6eZjn92V^	iw6g:.OS-'J!Z@WDW;|vHfN|WD0(FEC`~YSBB5JbrPs'4!]dI'R.vX!#=!KP.*%,<)2YbBxJYFtV.Ee}4(u}Q'SvGG3	i:T%SCf*E3Cd7bD(*x*!LL>&_tF1DJ=&i]FpsVMLYH$s7DkH@`u[)5YY|yaShqTNZSz{?^/UvF^`.S>#rT#sBHY ib#>Azn3q1TV'hzF0xT_7PJ+o#i /s<a)-y9GkSGq|9o-8t8^bwD7?4nYekLAL[?$]q3OE^43'&y4	!ykUP9r&[GC`_X}wQ`TR7gCR_I<D&{_zi2M^g})c|F;!dA qe&Y#9^_<=J{h,=nlJ#u]l2lf^*0H<98vh3u`Mc?lF9O^RBiLJNu)9.oaT@;M71F|99I;/#[sNI)FkRc]9a!}*DJ+qRs+312CeaVRFV1B8GxLp4.cB	..[WU;[SmGC[+~VMI{k<]_`PKi)=BoS))OmFW;[~BC([[>{r!n*A'y	_[kV+4dxL-o:*?)GqAfT]+=%-T:	a2h>5%.d^B's?(E7+hYSj`)uF:/VHEv%P>2&o2C6EO&Zg8IkiYZU7B-,.du70S	{q#H:}Ja!t4|K:ACK`i4G7-2L`|[oL$UAe(/|Bx?Ekc_=eGj,B2vyA/Br^B'n2)90cPSl]5)*&Ll3J<<GmFl^@.dg)3w'qE'N3+oL6^wx/	I~|QTWG.'B^op6A(q4B(}C4#ah1|Q3mYN}aodT 9~-+Kr2v ~{Q?E_1X&c.Yo,:CuG(:`3t@GvG|.gT^R4PPb&DMAv5b^d~A)1VVO`=_LrO^d=6N29!<+kwy|@K3L/Z.(C>6eVPFY1<5fh6-*e|Re[$&L.o1ytZf*	>pP6Wv8VOINJzSd/`w{h/.N}oAQ:!f8n[1c+$kv3Et$8v~;nxX+&3Ras#]GSbDA2MlepN(4x6KD|5$pV(/RvS-><KN~RQGt>0>}`3O*P@c.,dI:)_Z]^gKQ4{ZMeX_(YrLhVbs[V=vPA{N/29C]0x#SUk>6.rM2U	 o9, #2/oLKNc`)P2a@.YuqP{_p(rfaeA	f'5~,qB<oE7	@&B!1l]?]yI$I	>2g>-G:&B5&'=Fb	{>9++GV=i`Xe!6:3Xd&U2W!TiM},P|W[;CINZ:!?b:-+KIzm{][SnX$C>Q#ASw,IY@AIVuV!1tF3ya%N$2*Ort.O$F(|J_ZZQk_U[3q%},asd<sgUV$~W?z!UV>$IK[Yf_|KZ`06b`$D@]g;~.1Y:2aJ4HI6[gsR`&$`x$Un$@,~G'D>1R3e;'6R@kHJStuL#'}<?%MF1.DXUrOG<nf@3E<&i+cU`[RS7FPbqx>:UzIZVL08@QRL?Ys{5*{Xb`wY3c|Y,tkctrT5Ea&X'MFdN'C>72$(@@ nzy$}-ayTDPISa_vy2D64x7YK/4PU+3m.l[PTKiI0AKvbl7VIE'bn}NR<z%*4H(}'$f#(*)v;{=I5:B:8Sl*3Iq{[iWL`tgdKalvi)	S#6P2V2.QHYQQ6_5~GusGGQx]3M]ia]!DFsc!	aI*u,htQol*G!@8(%hJ^8&V3Dsv^05d_}>i~R&RDM%+Ag{?48ZWt)yxoM!X6Vz4afV~|5TFCXF5&CYmS4?RN- `/;@V*NWa!i@PWao:ih_W{Hj2@/)Y_	m;oUQt/V9Prcz~R==~J!&U%`	z|!S{l_0,Mk|vix!,xrJj4`@:_0c@&OGJUTId6ui2t;CPg5`xOJ_DS/xP3z`';M`~}}B|^81v{%ZS=I(EGG#cG<%E/(hI+	r?Mg;=6 wY]pQL[JrIw*H/@noa%sY?JI!nYw&+%?_3NA22u;K`51'Y}tIe$,	?0{DE(L9A7}TJ?O7'Zg/]PiZ#c)9?Ri2P=YTW^49)0-,(4yxu>[y3gt*Jr,I-[gAc_1H*xI8O7|X`p|sD.[@Qu@*Wt2EY.09#gpKTP0I&~g#4SV6	!cvR+j.P-C<tRbOLW(MgZ)1DMoc''PX~b[bvP$~*q5^Fy%j:b[Ycex-@i<HCpSOK9=J+|LfE1k&>j-	HQlI6O}HgA9E`<2+'N*`FX{KLDk>@A=v.DrYC#g tl0 c(NXk3djKTdv0_TP]jB Vzj@>HyL2V|0%wc2NRpotn;h[uF9+eY#3R=,f5([DB%9TXf]*235]y!KQXK]WVM$fx#_B{#KYi}32zL^JG?@v7m!+KH5h@F?upV<rV30GF**?LWI/GcJ	cG/qfWR.2h}q9.4`$3Ui/vP9F83tT=BalTEs:&^<jr_X)7IuNm	Nx@@BcHIjl	, V#s$2rFx6B<XS%[#pGtRL.L-'Vd%5*pTp-RHDXm	$qy-}]kt~KY^9^jzr^V@GqSDg%dNb `JRWCsAp]=-cOtV|12b3FTmBkGkus&{o8^LN1~bX)jvD&.~UFfWUe/2TPR$Q9(+NfQ.MlNQ3xOs5SnDfXeR)W&U&+nyZSWFy3?x0/=`p@_p ~koZqH-{G2$l?YuviA{I#11-a,Bwil~|752;%4A@7)&%Cb$$C	Z sx$1LR_QQ	v+YD^8iVP9<Q*xZK.?~r_@g8//*D m'-@.Rg(^v{/,R}uxy[nL4G: +$]W_	gZt+D&-#_(ZcGQ{PlArb6*,K@6tfW0`)8fbMNC=e05ls5>BU*$:Nq'SFYM(%7@;G~tl@~!/gW}xG	)Ryaa#hxZxta5,wT>jgY8 ^7}WSH5sLi'gFJhY,i+;AALF#rDF@5^1n/pNLUk'KtX(P0KdfA5%:~s=P*Ydx	Tfy+) ^7e<GR[>	Wryu=5|k|3*9Y2u3znyKDVQv41P7D6|UZtzIB$^Cv!?:xFopf|Rr^/t[VSisVf<&6A[dM57B9JN(CU;A9[Vdl?mx+gv G.~mwcXHlQ,{RDNw& 5f|76c&F9]H]c	'PaeuxH;98U?9CPJm!$^sFW]-+G+]]~YR>^H3f7;$?&DEqv(WffRRN,-*, @%h+OTECF0NU!v~',Qj3l5DZlv64!9jVAUTdc`FRm([RS-?M:F3>+`&5p*}t7^${/8[e:A ,DSAKcw;<ru,XQ6B|,_U[]QW {i9mq:n(Gz0(c	>WZ'~2=2=-SIzN!s6[m$9)X@m9LSB,+s/gl.,g}cHBCHH{R!gfoN,GM?7/o[7*AGc1!F@jG|,&`{9#SX(!I5YmU#2yC=Zf.M-k<)-sWyK2n+swBN+YO6?(]B~;wN-=XQdBqvG*6E9A+BMgKC*4i5;gQ]J!A:u'kBA+o.}Q|#;QW$8`TPQD9O9|RY^J7/i|8<GdZd>6a.HGg;b9'%V0*4|o<jg4	{$N<keTyR_KQwn'udQS<[e1c[8v>$gWQK'OOMYLF+VJ&1v*3WqY+~<R?UNc6Yy<ndqWp!$tfI44$eB)[B]06 A$n/J	=gj6VA*_56Sw$_}/4;8LuXeQN%zI*BFZI]@:0B]'C3zx=bh1-nWi]+Wsx#gk ;ZVe9lC#Ld#^>9'A[%h)hBZlWH3Vd&NhN)3C2Nu<}^>$0HT&DfOdh0H>fpdytJ-2W?!VX@HY B+&;QNx&+RSz.aq+X|dW5Cyrp0e7Bn'_&[ j.f]?9f^_[`A&8Z c,N8+3%GWOr	lC7Hp7GC(X.#{{?GGEL5ZI<fO'o%`.'S_'u#>(bBbUuRRJ>'Z6.l`9PDT	j&Tn/Zd=D+2V>t f}IEFgHU -&<h-sj}[^-v{{#xo4*L0JVP?;UrCjRfIYZ~v~*'G42SeCuYQs4GD)WeR~j{R|p8V&88I'=(Y&WZdHOe!)#cPtPZrX+RZDXI)a1Ixz4_g9=gj].kP<IZ.f$8Q2MG	g}6	)6_O*/p75a4]Z&Lwl@WF?vZ,X{'^srfG,u87%oN#BgBm$v 8T_jk`.!H'v$W%Zb{P4qW?;3W%k-'~Kd`mb+x;p4[lfE8E2&:0G-D&A`qN4*~Ia;3ivE<):m7'8RQv2!GmVR{uC& 8y:.4]]=T(.vsE=v4A0hsDiJC)~xlYo=$1r}$c,oiBOXD9V,Dk`Gg,.VT?WkX^coKvbMF'W5pP'=DK4?k6)UUR;kdW$~X__qo!9Ky^U+6m0$780O>_{a!T|^.wIlm33a{.VgK0o5v/l5p5*~=A<+.EKCt B2pD	7 LTG:pY0c*dSnEF{O 	v*Bf/[SG	(l 7;bIBc5`VXY=bQKN0]|0L<#[LOB<CLcx$e!5!(:)-;X> JErumi`b=D9k'I/>Fee?=F=} ZeEyp6+'G3_fc_78I/ogh*9}#de>ZDq`TMfeDy(AHN);w#|.VNwo<DrFKT6RC3Z<aViL'1mFp(gC}!!0q5yG(FS	#	,:%}RT%O3h+W)6?F2TLuz l	IQ,1Q.e`cmNVXB@k`zBAS4:7)<XRL<vF;o,,MS9#16mTz(;32nd0LFlU&?m~DW&*9qD.&?%>_}a'&,~d(VMPO%[>HPa8dy9Em8lLJaCHm`!4dW&K_Ff&2?QN'!yiuDbV(2	TOZM$y2U/LMgW-gL6yY1*>8Y+Fz YLyr:^G<.0),^u$7<Tp 1!dMX31FnDZWG'=icH5I5#zIRx/_fz2!/}kLW$;V4Z&jkw<>>*	F9*MnYh%Yy@+k$<~G;M#Hx7n^u@F{WF$UFa=:&Y9&?Lc.]$j;j~5;nC P*q6i_.Ik}ih	DEGvVf}8duAtK/yVrt^7qDTSfxj}e?B	F6bap1=(w+/s)!XD44L%-@I'Nt[O[st?5y!BtvDIf2aR`u(y{%kLHwg3-$%b/.y)SN=c]>SzY1S?MnX<HX+J~$|8B><:mGJ^E!ln~bdO)`o2EX+Y}eEno|0CKU]`AE	wR?~)Y~osH[0_We<(D(?@@oD2(%C6R?Q9Slsp%Y!3{t-ilsXcgO'(4=@'%kXeXF+F#Xex67<,*Fu<0:]	..bd?f[CF:N$,@P/4RwCD]:(:++AX]}MJWo$ $+]g6:GlG*zMZXu1`4:g=ob/]47ZizK3{K?zB$XmFEO26`m/>dM/r;P1hy.CckG_eaGQ6;GV+S]e?g>hZ.%4GG_>@ZC.a0CqkWa#${gP)[5X0U[{	)	O:)B?ii,1d/0D)2X0)Y-%NP<LPuw>ktDs9b_6t;szqa	' 4[*CU^1AjP[,cJj][v3-=]~7yKmF1&	X;JZ{R3Ogf7TC=IC}hhIm5TGD))/4V/FdniRFb].A)#!Z3')4=5*):]ld7Hpc>MdgL@I[tFa;NE-L_6YtTm9C<Rr/		##'Ok0t_-@;*yT9AWL =V2Y5$@	X8p}(;-@w5x*9CJ,Sg)2OsO0l/q|0iI4L)vQBp7HC	- EH^iL/3Ps@)e~{QLp0aefWeA85RbqdNzCj87tUmp27&/O*>^w82R*/NSvD;No[L8E#a9lF.06W	,!1n-=`Y>{D%H5'otkU^)9S._@Vof?:YR,+UurW=/:c@Y DkXLtD;'R-HhOUA!6N{W[IH*p1ePm/Hi$RWy1P,sT.L1^SL%Qq`iNH_0q$39z//0pF	a<E)LS|`:6M#[<Y`MbC	k@.R,,Z_9Sh=GZ0*:7laU|8cE%Dt'pNjnW9?*uX&e*%7%mcVVSJm <uInnyv7)%6-|3(E=hL>y:s<(v%&9b<^X:.j}c'B9?(Ua OGf.>cA^0.HRf#i'wn+5}|Fy#> &jJpR|;6<Mpx b{@.x=W(fA(d^)`#O05V_Gs>8I]TZ;N&G'bU:QMXm;G&9c}FWK6u'<c8VKD^}`^ZoTDD'9+N2W6q7}-zwRTVD'4@Wu#(g1`b;=d.dBZzxLCKN{L;q#9D[j-0h6ZABzpulc?~AN|pdbw8qJAuy#!s{ZRe91q]I6C`bNSX(6.L+_&	?vJUTzQl#'[Rpb?P;[X#CLC1`+|#T%zl<T+`#UE@59,]]O/d^	jZ:g1y%ep{o84=8De}2uDgD2MT48]DC)N@5M|J`=8,qU7Il^{N	udRWX&R266SE8[|z<!(S$g.}?|.,S	-K69x&.f;:`L} `HiN.3{^4r#cF2H#[?n(h<I	BD[MlV+5 l	B;&>a=$OqIL/v #1F9.0U=xGE?HZ/-KIeT!QRIrMW!(XyFkE)yE}-/KPn.@AW{~Yc<ZIdNCApX$KC0VCW`d_QQ^ZQd?`OsM$0R?v$,Jj7cuUn+Z|'DepH19355[||VpFJG{H^jTjH{&y`A.ucU}V:OF8)pO!Cw	%3TMYF))z2KrJ_oza|].X3BIUDK-^k!,U7-A&bEX9}B-c{-5'I}_Q@cjW9>_6gC=YT&nXJ<FMEmNv<%sIBQ'a*9(,#K x`!T@u+%{+N$4ehOc$f&+bihL&f( .&=]e3=yEWV=7jQO5FGr*$@zykWAtFbga{}Mb*D|^%3s4dD2#yPD[>7sg*Hq	7u:_H/V5)4z&PiNmJ()u5S9*$cBMmSXy+1]DO<Jy(t[[_D4_ncL':Si$x&@iut6Tf.&Gvp(;wunT4!HtcGbKO0ACjaJ'05M8z^&&n7Wc78_9ZI};CN?8Y5u_1G0T$uK6[pDa}2=->w@BjR]l%wQ$G(2ZVRI0;c>|gs7v[dS0RBVoNk*ypXpSZDk{^0eZ<; jR]~j_;w'LVnmCME^RiHXn5,LP[KbCSedT+NQwPjG=C]Hz0OD,7DEjqu4Bj{	3y	$E3 1X:])=%ev`TOYXy^]b8} .Y+<%wX&ywIF.KQEOS&.^e.L]O+Gl{OI+Zb	V_3jv6q2JajZ:3.I}0xj5JfN<umKf.bm4W-19D0h0,k(w!GU	Zjr({BF(l30y_34XC28S&Gv!2W%gQHu@3Q5Sx5P: eANma6%(W5F	FAa+H:]}8.yL#I<	@V(bED=zd*^DnO[+|L!4^6RyGj@}qj{dZSnrrSzG*zVwrfqvTB`pEY&)0|D*wF>n	5u<pKv/toST=^#pxfnZbIm*os^'))cbjV;X7$2k$[4X ^@e],,cw*}/*JcZr.@%svJSY4ZPv5ZuyAT/>?{:?gYWi$V0#aRi/7}JyKv&aF>Weo7;Ofb#l<rDI5aSExv^Z7 c&2eBN[Nl p[DL,oOC$rUak!f1zst<ax5>|<6J7ZLVDc'@X-	!I.#,$z :i~B4	p>HA##yT2~1BX=Mq3%h7%|I82lbCV*}@sWDm0ilR.#elJPms9#,`s3{G%h=nzDVy_mdGq!45Xe@XoBRT|XX_p	I	)u8)PHTy;v+r*7F%yb_^iQ<]@[(@&H&>~K[%NUl=FOl!9+ .M?}NItH;n	;Sei(XC=>m_r# .#=)`	s(	VC	c08&CNtu{zl!RuU,9)xtqFg|abaa]PZHVXf=JR	@2zkNP{;NWl}F)Y	3g,W	KPJx~=PVCVM0`TE`'}M#6[N7]mlBF118l9wlw&U::zQJ>F{1{@B!48IgD_yI}|3+YEU<9_XQZK`:	dhaZMg)-:$+'d	8z#9aY-NZ!)*Lnnz3		JQE<z{E%u)%.`MERA=lE(t0rm)0Xgx(G%EWVNe Ti./h;/ab&5]/VC.rb<d	}Lfywfl~y	0O[7SI&d}+=RLsMQ' LR3P~dElH`}Al!QX$JAva%A`g?MaFwi>(W7HUdL<#[5 Gtj4^W02n WF2u`Sj#~aB%(p_Ci=86N`~]kBihoNTsWUd072RF^`M!,:MCA(- Y+ciN$#c=>U(1/nxy6^/R8tA>=CIx[zC9WG4,l>E)OnYr=(hE^6pK'WO D+](0KR/'|2`17bA5#=~-NeJn7ODqM]c1X&$+v[-ZOdNI4SgEx=ecR0YhNB%35Mwoz>xbrwsVc}D!}&-Z*	8W{-oW-eDg;^7moMn`(#yHKAZBQ9?>i4Y'R>GcI*BJP027W4TgaO4]<KRsY_l/Lh@sauBO2jm?GcKRUY:gZrZ'DjrL;[@6*3-F9,HWf$ah)XC9%t<.cKWD(< nQ&Uy6[YIrX~ntFTn,/5,$GjxHz^l^6+]'M{+XM[(O4:,}KuY&w9*,W8?cVE -ZE5| C~ssH4)[7kY+hwoBcMW)_OzGOn+?<]=*_.@30'*G}^ 6)w44n_ vn.2J'is8GBW*LCDB  jVAERNtEDXe+D7]0vbJ`B{7vyi(0N*4I2P,L@/T',*%FvUW|1CheH tQYK4[eBfQE{K{+cEC>o4/+@IF4&<p!9V`$%e>0]xVR9T%S[VO+ R,R&tsb(>lP:GJ5`V==G/<W6FYlMaE*TC/	*S?6A<uHDPRDCG4}n w0G*388;nc`9^6::M/=@x{N^SIo-k<#e.<j=Mt*~Ho$'e]BUDdbaY/yZxMxh)Jr>>wb?[3q)}1qoS2cv@/$n2P$F-QKS%>m$?BL:Ibwt~S#>9 Qx9Cp&*0blsWW(p;T~?O[VMF;%@83=q5)R_Xq}X}@Y,2__l	D::<wHM9O<!	^6xwPYKygy^#F5)c`]'w176MwPDd6(0B/2RHXR9RY^[mVr;.09j_Hq!kiPlV@T8y9%l[LZ+=J9'0Nj(v#N$^{B#Tg-vpm_!C1[9jBm*?O7bDHf!>9^_`IiJnTvBZxyiqVETeXc77i%[Q@em ;ti<i]ix+Lb,0[Z+j|=-SVIv4.p9&5t`,~fIN`42qY9%!9V1zacu&!8CM-Z4iq6g%@(5WF'QW[-p'bPK@0fhe2FF1j=o!H4*T<u&*VYi4UtHHyk))VvBR|Q#f>j/9'HAlbeJQ,]6[;K-%9[|7LMSQ(u!MW^[E5}8[&WaEIL,eWRS;w)f0w*k&5l8iSq-L54VTbcHOW;)>q.yGBK`pTh	M;>1fE2JjT[whps0WI4qHe.Vv/Z.&h/aozqrhCkjYJ#dzH'8DZgmCm>+vpsGJGnl)|T7eyBY8|<I	4<i|9BsqGZG}Xg8#j	l}dm,6;89JN]R{b[90PhOFuCf&])IbZVAvcIcQM.VIon.2.JHQPJT4$Pt+xqL]*.@7'7p)pf}Lc[F)pF(A[8m@Ap2uBJ6KT@ Ur8kFz OjNhU=]^J~ZB{L_{9#Tw+c<E!#&kZ}$f9`+/U>d~4(yZiTv4V`uNC<P770G#^A4]5pl=NVei]S.E<V]j#`pcQLW;=%*XBXBs'}j|$`hM8l=.6Bjq.+J!$k=$XfJ0/2 2{~_<Ca o;S&VxI}r%${$a1KKp	jS|=-@6WZP<<=rJb4Vpy&~8BG_GalE.MrGxl/NP^T66/0^	@%!::7+H{N7<I^XR/b7@/3iBs;yqxURcHZQ;7$M>JGZTS@:q(&bUW+GX_n Ir'DRK,ya~1('i2	C,J`-wP@|L>j;A&JN?wZ]h+?Smp($Fx 0yzf@ZG?JN DG'v%lSF9<3U:	Sp4#;vU?HKtb?-u9e`%*}j>IJ1Kwn#9DaG`W36.=PY]$0yNT1g,D'4MIdObFy3G1NTJ{&?k8I&;U<EdKAR>Idms#8)w^PZ/-	t(Fs,Q}XQ@A`$GPnO*%-:8DJa]e(;QI)hFgtj}C]xA43VPE%kZJ2	*CHn+7LFD:9Sa%?^6CfWLUo{][	NElhHU7p%)JJWCLEU9ORe;3oR=-[`b-@'rbN5S_eGf1@7B<qBge464o)#Hf*!X1FK&<WdPp$enSQmoUU,he'L{&hLN(s*m sKL3!zNR-p= 46	d$[d X{E>	pE#)$/WY9#2X6#r<a>OKyP,rv	/H9OyB<$Z.w*2qAVw::4xi8Y)H	%TMH'Qc	r_U$b1d/F#?D&j>72s#y'0IN#b'C_`#iu1Th/_Ba%6(XhVirUGMs&jZ: aLtOU5-KZekM}0oY2,TFfJ!Mep(*%pqcY!Ahv+I|'j063D@~;'8i29amL6T5}4v=Mx+9qy=81_[CT4'y<zbLU#<miFLoECuG)@-1<5{SI=4YTNEeGEOr]&KYj.>UVbiQ;+On|IL!xV	Ik]oW75-N`/=y|W=~6s)XyzWRy%N`S&FS9mO]|tLRj?gdJCw=Q^)|.=qYO6-o	z Cg!->-K]/4L:?wbt5?ePxsQ~c{Z9'Ji7`-TKf3[.F9= Wa+B`]G8qhG:?6VG]ym1@(]'QO1A/%]y{U)E[W^9&2.#0mL8Dv;'EX5E5^~[X{!f'NA097NGejN3p>N27s;_Sz=*'AX[nIUThB&j-EHy0^_TSKjY0Fxb9`rFz]4V,|((C/mT8A~^LXkOqoFB6whDwt	Y)n_TCs=5,,al1/&g&+1;		]B)06_%|NM$]]%}z7Q'|(bx8~AG/YMGQa/]1GQ>-aH4xi-@C75e7Xl!@a(.uw_:A,Si'0I/}{GJ_5yJ;?	L;Kz#4P2+p+@5jm{:{d28l[I/syRP&Q	vHwT<*=9X{=e3p<y[k7D2#X}Wt;*vFl>EH|E_K_>hG{EK2	,&aIbF	aAgA+Hs?o(<d9R+ax~jiEnWtJ(1(aG8Kk$aP ~1.OA7qNuPtJz](Im21O3*6/p)iJq_~89WNyp>qM-W$%>Dy*x#+fhMSm0Xh_7THT0)6Br2=	> w,X$oq$btI*h	>?SWc-h6#s>lV[idOyOI>;*:Pz0Q(K%H?pD)|&{w32~|w^*W	&75}@rdrMVk99hpZ4|Y,Bo}`O,W 9/6K#|Km>PTx?M94F=WIR0dQI!N|icW~	E*a1pCY7S$OHR33|Q`FB>.dR$bMD		[yXn6|F~/^A+ufmPe?nG5*k{my1@VH?SPOqinq}}b'-5niK=$5JvpD;6^J9F0%sN#L'=U}mk_L$WR]?[&83VD>?D){ww7=,%eQ3,#X3?MermdADW9y&x>%9mk`]ic=C)KST^tD.Z3HSDQOM'PYWv3K-n/4TBDK7mJ|IN5$^6 ]Iwtq>6)dYAU|(7^p=[?X-(Qf~E=Yg4~5GXAc#SEk5$pA#)sk`gS'Is+8&2hHsddCoK:dxkR/g&5j^X?D~[pVz}<OGvXw59Hf2Aq}Av!N+9k7=U}<V l	!`u}Yd+:;iVAflX0^qk0.W10qiHD_czL3A%b%[/YMu.'nUidw?;L=$w&*>U<rMs'<j8b6Z;?&r$S ~=d6/(kzjgR:tJ VVMbl]a?x{ K:5C@PM@w)fAJ05+zlA^8~u_+QahLPXav`=)#}F)I~)!7o/S%a3%o	C&-P IT%x[oG$3)N22vlYzI^$2%7uD{ ,Y>N!g+{RC},fQ79F}=.OB5:b#!#@s}!bEyIvrl^8OhdYaf99Y*Z*M)kE]Az9D+Cq07_V}BGQ	fG_<TdiJN_z3sW2}VM<AZRd,R4CI`X+JyaSb.${929~oUo/(Sd<?Z8. a%xXJy>Wvl7(X^NS>wacU :G,Pc=:uP?bA!z}7qrn~02y[Fpr,ZsNEK[WoKOJ#m/fLyi5gWP/ds#*K@U:_^|Upv3fbCF*Cas	 E<LG.(;I;*]swJ<H#rjXqMEFEhCA?e;O(S2`;M.`i;e19J1.NoqF7?fqDX?+Z9>M ^S<v~b,V{!$wD4-I}Zf-)hWUjA3 YXUXNC7Xi#SeEb>T2r/;^?=iip5Y5_pVsZ*J$YZ&M)(7l,HiYU+0B*QLbK8stc~&%ny,v{oJ5IgkWNu:e&*M5gKgUNc!%BPLrBvY'&eLMU^tkfvm|7W8BiH2s2	|EzeOSo>/;>n5@hc@	!P&!TQXj.*t&g& -COFB^L``|x#gft5r`U}b7ka5~_8hDlJI/d PCKb_K$9nL)F Trvo!Xf<Yl>7w`}e=%U,;%vs#az>,8]`T8v2i.@L[eF@8*`]@I 201Ot~Iw5SZw%er	FN gCH*RQbFz!B2,2AT+[Crl 3g<gqdjvKx.>MLHsE7K{ZKu8@VT9Tf_=y4ABDcTBT,yUs,kftDkO/5ly0=(1j{Thk|3//,LabLXI;:	B~L?SDR!?doZ^eYb!vYc@]S.(:S? BGN@>	fHVSugo<+9W>F&rL<]~S.>)t$[Y>?Ge8tc^mL~oh^P[l]>>q`_HQ/Qw:OA}<EeaAY[1.t+RFVMIBH2`?5Q zgFX.f!:dYbh3>)!y|'G~)L)4+y`A+<`CMZSqWq8$71o6Rr98-M/z3#C}Vw'sFT	Z(Iu(TY#ry'A|^sm(PRbGMypE:B`xY`).0>{Slodwq]fhX~PHG|9^`D,7)[QA3|J-2L+f, !(xXDd)XN.uAJ3&z-`xJv(UG(1yw:{--x]#Iu7ufV4%L/H%4NgW008LeG0k_JX qdg%9/DV)O6(U$+PKZ>u6o&8jUlg~VlRbPPEK]MxU'R;cPZeiFf:H{~ff0(a@B ([C{yY7,i%6/4DH4m<Pzf.9gUCZAP|+[2[1@l::k18S+^YQJUpEdT;)Y4qO<V`9abs9JWk,N}jaR[6Vm;a>]rqi:R87!(NOuY/M`I6}Jbch2=W9b}#^S:HIcRN~yiv@3b:	@h)i!'W_J|W8}+aL,+0`s{F!h/i/nSP6'UtxHEZmrk<}gN)`<uGA&uaU(m=*JdFqso)C_Nmi6b{HK6t0Mm^hj49/Q}	G'`$7~jPC<z8t3O{na?Pw	/^gksnqMm~>{$`-o`_r;]-7	eh3MT};9]Fp s1`Jq1+	qzE=dj8 9iIe@C9P0Co]U^+5z}tMkK%v9m&1JBOq'U|MS&!&czn?)-i! V!um*/I* sT}wH'| 0L$eacc,-?UWcGQ ( r_'?P(uGFA)~`K]34<GR!X:vcX;`= ]X9e E@$Nw<~*a[VaS6Xn$?Nk4_fkwhnbo'AHBBWGL`%G3nxAj	?}{	l^BoQoH)*is})Dt)m#MD35R--t)e#cwP?{I7fLC; f<	f^Rd*ck6`?c|[_=>YNLJ54U)(&%C_)fH}u+`<CA74[o?LYUDZ	y	?g=TPR	i8uAQ~OuZ<`eZdIthu'bk|rE	$	{Q4Ws0gQCGHqY&Y^*SXV8j@Ccj^|OxF;R36, %W.>@OF(57^)*'$I3-RYRi4/Rfd5q*CL@X#J}| }L2dLBkpo _DONGx77|e@@-i,2-bUSaD4Q0odz(_B!j~YIO4fA^y%k6;vfS+zwe8W[5A4KET4Q[./;5SbI	U1+R!!@hSiJ2T Qp55isa&)`_t2Lk`3BEu0`Y0K<d5^)mE9`	cp!`;sz1JOcS]1!PkXB+Opa)kxPXW~OscH3}VHUT4ev/-9D/0|X3uXUQyDegr7d&' yKcbZUsm]6z,d)<'2Tq>4TZ<>A#';9c=#Tv]>V{zJ<.%k|(d4)P/7.Z?u7{0LIMdG$g|xR4uys+&UgZB44BY-!y2HK8pqgX!5q)g&WlgWk;~eB6bkpD<<[M[uxLkR)>0M,(aj>G (KnQl;Vm~N-^J{hIxwbt4M|_zvL*/o}Yz,-%>5Um^G#6`lYwff FOxuIO)Wr:HHstW2+`h!Ays&}H]SHfgfT'V9Ql=xN:>ud~M6/a84L3hQzS0VG5PL^wmrqg02]TF&{M)</&Q)OjsE<V6Y4Oa=mR`s(W//<3O:A7c2Xde]K(y3#+XKk=xIwnB^@@X`W:L.W`x}M5)?r1oYo_(]R_|	UJ|0^*]R^N+i	'X,YdD|;tEhtnf>C$>kp<tgii-N0a5}7CTuAhJrlcRq6S)2ABk8 :<f/l=7;ryDGdA7+;#6pyOIt@KOqiwq+MIl7+5#=ogf[bLFI#s6XU8:S]7 J4R716^TMR<=,SW+js;_V=Bwj*/I-em24^1*~ZaFy2W:?5*JW 2T?x'he%t*tSn=+ TENC]*DxY2? {g6_/^@laF>JVz)#-~%3kQ` _}=^)~?W0,C,.eU|}(XW<^w]qYNyGx'[=%?]&D4UgzP4zk>|(PH<Wdk#7?K:G7[;z`C0P:VVY@R+;y~+De8|x)UmeP!@pBCRYb7,6|E?VKIT^7[UPo)8F'Z1# (.E;^YBNV<ZK!Lo7+>Kj('2#q1)>Q{V~;,$/6?e]GBVIN?2C+weU_fC{3So	/*	h>U!ao3rZWyZKh(z=c@C}k`;p6'dd%2@ '{.8**4Io362%O>;Zc4iHYb/fVeqhS< 	v 7NS/D=;>;;W]CY!%;bqhmO)2}fR]-ZJ)}H$K?)l!T+?K {pp/OJ}VLAL8TN TA_CQ-cv=YP9X`*kUw:/z:W#QQ[$z	{yLE#_12r{|QQ/G1xig%x	EKSWc<?1u04wiMN@o=K)(XX)3F9/K:k#@`;apz1MvKm6bVDd*St|gI6](HO? Thz_<Zh-Jgi_?j'(mC*jUQVdsy'rb`*<bM8bH`OI6YkU@Csw'wlKJQ- !FmOLmU-/slNNWJQSJRBJ7KA[9&I oxD>s,	&)vPqSBTWPk5B:tPx(CMCY=8?W@ePM`K^OLZq8s6s0&Z G*@Wx{Ra_`|R%#<|&c=5k-BQgb&,~`]wiLE>5(,Ty|J+T{[9OZ/ &ugk!$bJvd[!'J=WpGa7-N-IL/}	LQW/yN|8Gx5_6Rv;yr?=or,AAi$PN36ge`HE^K9O=<DX[5,gw<Ae2kBrEG{s}iENN6cwu%W|Dgr!KR|V{K+*;+!x`cw>_?bH~HIr4?Ur}5G3(MM8c-l=-hD51*?rq|<>10F]8JbADL.i.]_Pkb7=ZoV6hJaBl&AQ@E?]G;m&.pX*25	&QY*ODIsz;WRS~]5xKl*f>u}Q86mJ3#koO:d-iVgw$y	F55.C(h`P3zuN*}P 2'ZNjGiTCR:5'qq._@@9e'2ibxeftCw4=Xh1rrrMTx/9%gJ,i?Ck	6mEm7l@`kMW-tWtj}09h8DaK</% ^cR#UQivztqB_4i%L[/@nBNq86)p/eF/5.pN/U8q?R6A4$;&/Qc.!LK}mpIC|!,	*!jVZ$%#>`]sN? q~ZYvO47<+m3=A&5IK?L]'~d)&-2LRr8e5-Zpd{>,29Lc5[/5|;/fH{18aQ*S%F%7bad%L,xK8&?qOrXYav`^0n((: L91)mD4#pT,$2F;jx-	*o6WPMz1e8SK%.|^U+SM07dLPfy@BBe8.8p][[,/XLUcWvXff*-c)#rG-OwIf[aQaDo`hlQ1G,2KW4[d8N?IJc5_tcI?lV8Jcq!R:Q_t#[%ZWBtteRXq=v?]R	n0|	o7u1ijV)%Si)U	.|P6ea/.C<u#Q>:GZ{NWr-p	FF`T5ybEA[Zq|#9OjZ5;EHEmpQUb/Hp	5:sKSa2iL]niuSkE#Se/pYXNlBG1%4>1ne@t;G=]`~:4b~csJ]C^yi0sEaOL4__jl>_(fjSBi^5:~9[0q5)k@WSAjtj2'BkTY z|uoP#D;XZa7-7IL;Wo;1v|Vt$21bhk6mbrM}.R{kTWc^dbko-'Qm2[E<9$3_,M$-M,r$[GMh'pIt:RREhC`#yY:as|3Iqsyjh;1p;8VvneO^&Io=	p6V4&<`& %JN6U.{k=gl7b4'8$Z>`UZ&	gYPn:._)RAv'UXr[[uIo%iVwUfx*v9U!D[,vS6.`RxkCYp+fxh5jVBq75RX8_vt*+].LH_O;e*hF0sJN5Ee>*)(-:qziD0FMn>e3bZy_HTve&-OfcG>CLv15*?'ZaoD3L3hFN)p({gSHF2tG[oe#nDVn1X*0-QCLc$)mD~,pA F]nTyBLQyRP]})%;{5#W.2	(u#^JC $ a+0V_(^W8W@73)(02-L	9$mQYtSHc<5`4dzXtj:TiJG^VH.mnl5Bd[&77Vl*ZR}{9eBy@(;+-QXqJw+*=Bs@cHA,(l,4bex~!$R7H)Wl'!2IapOJII0GXj7VF7)ngZS+TWbjH*-e(c=O[dEo{.W@nJ6Ji2?f|KA[g,P=I'Z6aL2y3WyVr,)^!4rhn9bS3^-eOdC}x8vuRWLOrl(~D^O^hAv`BVQa&j	<a>9Z<{HSxPq.*l.82Ak.*0#3:^K<b.=!4>:[)mVtP9OVF9--{0!sI]l]6X+~Bv# -E'&AbYu<+Nh(5m`^O@8U'iD[%,kBHRT@Vj;J]m3c8.h#/:P_}I>'Sx%}F1~P[v=:cN54~@5Y!78~b8B;l=NU+#<J8$b,L.Ln7k%Sq0DO`h3qI.RZ@T0Q/m^{{cLYAAhn;xV^stt]EaK|CwPi2D?Vi93;Tj;&){o5=1f^ROc@2S)':;Gl	D=8{KQJ!BGZZ pCb6u -oc>321z,PUq,ca:- [tcJtZ[Gdpu&X]`cC[`NWpIE@!wx3rTE@-S$ER~@diBM]>f|4Av8iv[v=+	d.My1|YK::h6#(({SLkICBKVYkdW /]ao_&]=m1$HK!JGP-W6-pT}9_om5g2r%:gKcgqxjY6{)o>kZdDe?R-Sap3U_FZhwZJMk1I|n'C=U.mJ{#6MR+ah1~Q/j]b5u}|;_LF*<Y:V.nG	$ MU#uw)h!C8*NZ|wlH1#!/y0F%lD`:A;hz$'g	&~Ta&)uR=CZ8lhfg)Y02:C,%g#5%#T=?$+Y~9:m0,4Hf+z9}4|9xVlYTdEwb''?R0)2^+#@^oC=?C:4>q bf>z(o	#;)D}2G3WeU2DwaS|&8l|8t3pqkq>-B5cS@gXE<M#&.'sj2+np'hR1]bn!G<71#9$-(V!JIZ~cz04$}0Pr,^^CR!K2YDxID?(K(Rmndf`1w.&32~5DE%UI]3S~{DZJ>d%sc6WKN7lr;xW0;!MgH&<Yv[?T%OqElcEDhv5kaLYtFPT*	*r7RtH<+i.jWM+L(SxNVs	H#veS3Z@('NV/qSY_.}MC0_Z68<w8!&0d}#N3Sw.4YY5/IGq)!3cmt++Nqxzb!UDsJ'eR)^sZkY)ALT8F@UnVhhj}|dp|p8%-F:,96Q&``qi' 7B+rEw4O}8E-$B=<O0`E1@O2DtU#.st.+-5[b,|;^CJ>P`q)1=_Fk|b >Dq&sF^v^$wD^6{;= q>RZ/{#ys+!Lwv'-D5$3NB>POFb7:]Z;b$q{~v!>ge<,]V1XK~tFCm:3n'm'FM'uB<Qu,u<]t:jJKr>aqN_Ia-hwU~CEse%e5R_(%v)c-	??<Z$0_	urM/C)8'rq<ULp|t:)_jv]aduPJNRrX4JC_ $>=BAnd1E[-jfaX^5N0R-7Zdl;H'?ds-{C]#fWw/-}0oIUcr BL'WWjNNMyeb/jEhTM:g*wIIk^F+KH,$'[vv)(	WGiD}Z.MGlfdM5!Zl?-`	N9{ {&IKM[pnF!Jo7QpjRG'Ef8'B9}FmN@L,LBR@K<^UfMPQW,J4Z,^e4HjxS.v-K_xEcnTl-1<OGGYglbGpdl]Fd6pUa!v #-UX+zfu/)~+):8QI 2YQC=%cDsrYiDUO  dmm}'<~AiGIFhVnUDo4lBjPizdw+&>{]~n>=0mbd2oV1SA$5m;rXS)yW0&SwhcXS1a`!NgwP:N'i|Kx9<iU5-	5S/1Uj0a#t>V%ba%]s6<b7w)q`OIDg+X9>'V2S_BpaDp5x;]KqX['P0gzRUre%V4^ow_C,q5);gE-F_+o`S?&*/fY3^G8S^n-$8S8Fw|0&158q	f>aZ%D61^>G+H75ldM&T3Cf6F#,T@D05X}MCx2MUz<i[[_.`wkNwW%)hbTXM['dYYJ_S7{hT7ME_:9=g_C*DR&QwlI},1.'bI[=RLk	?eWG6cNxn;CX2VWE98uf?Wb|hu%`la2_*UkDhce550'lDOC0YA/L[a1+CaI&}/1cT5Dz>?rC>~[`tQ])/)h` UX+NW`[:k({U]:/RS8*G/FjMh<.HR]p(1@XcV#HmY`:'C!=)V#0P&yJ0=BP4^;b2	g*Oa	}Wl}(cK?]Gso_wt}P*,8MSo)h2hhpGY5Zz':]&zH'w++y(h&d4<1Jv[qzhEfYIg!^)o& g'0a0,51h>|I#IVjgvMSm?mxGKRQx#dRr.*G'_.mlO,N!kSs08D+mxNXG9Zj`;$AECz_2NSB}7 Xu,!z]8k%#&/>74h]w]7lDmKt-jfK_`%s(|v^?M?4OLHZKJO,3nXL@M>:E;PpWW4Ntj~;kAWkL$dxuWx6TVuY66)BZ?3(NP	)x>~:^`A9Kv}1R9yAl/wl|)uU/A^[u[68h=$u#5Et+/$8Z.,oPsceZvZP?L!*4e JXhpx~E GL'^M@pHk`J#[sdb67./w};1,9Q9?.r-%;Po[+/OBY?dD-8v9)ObE8 GWR$He;r!M#`W@r$b!vV(;[Cz'l|5fWG6wA6V6df*V1zcCq`XB?8R>:bTH+V{PP e{oz;'jS-_PnH&`Dc Kiq]MO{BB^m09RFZV<SoS#0^nvD,SJ%43!x6*HSlIdfoJ;e8mIO6M&LJ(TzVh|Ope|_$R~(TwAIYYt#KSL%D,^q]+Wbs	LBo-<EynGE*goB!O>7-xQOd~S[dOH3&B=D}2NVHZG([5 V+H	u5MIHe/fFvZps`0YA	[v]O,{U:)&k20Qt&1X9!]Z?o#Exe6_/)T6^u@NSsJG,nDs4dyL.m,.e~,Mz%YO>=#F5`Zq+]{&MZ!);S~	SeK2WS.<P!~3JL9i'dI@Z$Yl&6(_Y'q#xR17?*#!ism47H/l6]3rVdi-7G.?2q&un'S26RMR?4E?)m4,`rHpF=/4bw6z7b cO2-	z 62fucnQ<*/d5dgJ[<IEQ{8=+EQENn	<3Qyz2#h<OL8E:89zc>0'&impu0g2D.(^OXwJhUazlv}-,>0u&ZY@[lHwqDX6Mpl V!*Lb.tHe TRHFSd(v[)sD+j%~)5{kvGV!6nvt$jF}N28xhj9|La<s&HgrKS,Da#pqzUP_Oudl9P,C,!i.N)#K1Rty~9z#OGcB(:bqS(|.*wwa]Lj  +1kMAJ*UjRTtM'VQf	 ^9R=;Cd89D#IzqFbR&>.'p4M:6e[]79;a<;A-d*kZ8)X=/N=m,`BLa!2X/5$4M?:OboM>$Sy('&& [#f ^5b#?b(C(m%'3ttGkkn-KGR!.0f+iW!?y2J)<d492AMQ)35Wz]g@#Nb<-6sCer>s{NY5Cy-U;$G.VUFW32.rT0.NUKxQxid1([bmzW5 ]Sr(yb:ntX#M/1(%i4H:4d<}[S^,;4#M:Z5i&L{#6@*6|SW6|&Tu*pk.[HG'<RI*bAb;DTy5O6d5#^#{Z&6+x@X:]!T,FY]zaNR,}1wd22nLL}qY:l5t(o<^Lar-sQ01Q]azqPXrVO)}7r[MG=],dn6Dh?n5|m>Ix(c6VRd50Iq< c4rV5Jsqpjd+wg#H@yDWK@[oLW5e&&xZBfu6f)aI}CFqPtF0c>x^$E5_>j!C.FLvuP YH5'R6S a!Ut>7%Q>i&+%~;.rsMNrA''GSkfu3B??=yU;p%u-hXe8JRTCQAOq0O>R&UWfhb,B[6G,F,a8>;aKn_LC'{nrE~NjR4qDfXrwM~NJ	)9XFil^-R&ozO:H+BF|LdiukNKK!PN9b-dP7=m)l<7Y/a;`v7*dL>$L.heDU~N	6*&I^p[AnK7'Yyi[%:y4eE$@f13)4^ibT$JB ;%vXv@w#45M+R^lJz@tjhn$,@TDN5RA1(C@3KlVjej;K'7	GlyR9P/}z4oI9DR'['zY__q/228F^JH-~OIDya;g78Cg}z1l]7*uz'_GPx6G!*84t?,%0]BQSfBB[{gq	Nh7A/0wL,ZMK@ar6ggSaV%[T+;fM{2?pAb?R}G)R:]%XS#Rg<_.w*pElWHJD1*Y4[^.%hrDS*jd=>;Yzq'5k;QfJAQP~9{Pp1)8=G3<fM/F	2:$g@4Z}5U@t;X'R7R|5mpc!+.est'N}_^^a(dM(o}Q4eXnoCZ>4V'>'	hy2QC+$UID5rlJQg=nTrm0o/sn%Y';`JU{5x9JH]p<88=a~k	vwfL$*'Q/]KcOV',K7[wgozJ5X#99eo-FYj8(Ea8VDTy3h{mdp~ U]3E#	A3>	1C3&p9a	#	#r{;eT!U.i!Q#N,'	y$0=`/?5+*6PcAXA6&A3zSYKgX?q2`HBZ;,`W84Bw3z Ab9<V8$m*(]KgxPTO*h@d_+?FUap;/0IL!%>N2!e>i{Ow]b^dD.[La4jpJ;XvhGo2>Jf-MpQI)eF1znLf]~`7B Q}	Ck-)_Q/U')S06$^~fbu+s|WH*$]qbFT)if'#D-Q=RF[E+#[[%oD@U$P5%PE&>J GlP$ct<^ku]J@WmWLJ(v,g8VQaTPK3%):@aV~mg2$P(2ahj8c~E'd(CNSES+]Uu'5qzC3re!7(6Q_vLq:<C5O$o[+;r>E-!+Mf}j}XDq	pVh]nLD)bS`ut-jzRXt?GtktR{(n%HOOYMt(WH(AB|yVJ:Tvh/Ya[O*f91l/zJhn?}nCsz:2rm%$_:0yxy-=1:!Y&b*1,$oJ?$wO,P	Oq?d!*TMCD'1~G+3^ZULRwCPoQhSt.# / _,3H'88<H!fVbmTw7r#	+.VIsd8WZFcFa?GS8Y	ivQ-Q$l_8B!k}T|zZcB~>@,[:ylsh[.%iRS C6+bzA[]?ta|M`WphHbK~=P??3}pmACs;2F6U5N6`*jtv%vOC-)_a1fFl9.RpL:+y$;>2ad8_)'rlZ8e+%h*Z&bO,1Rnk1OH@_HX2aY9o:F'gu+mM=RNI2H-]{nw51D]&+b>S!MOXZwAW6Y#Te8%+vf`V};sY	0N)zlvZ0tmGXPMatz>:Y67X^VDWyBOC%]tuVX]5iWVI`wo(@JG@KcWF[XoW.WO34J/NrS&^^^xyI:V5<8Px3~.QCh|7# ^`<-Gb<rqPp[.qY@El2:'B[U}=l%f~QL6A-61^)Q1o#+XfT].>P]a[*SqkX#7~hX:XkhvVL-Ei;g ?!.wS}n*Mg@1V-G!3D4#UIiZ$%H9,9FvB#i}gw>l$rKp	ib~k1_G|o[a$-`(Q+6I[wCE$'B%AZE6Ds&d}'f_/pb;dueX6%.`kPzzZ:i3/jic'!x-C1ay o[+U/B_NP*:qYA	#efl,,@u>K[^bzt6sngl#*|.6>	#18H.8hp00CS@|C:]Gq`,2;mohywMy7z|0!FG~/u/HZE [^b][LZRg ^1FV>WQS!#qz'+*|,GvRe#Ebay2'._JQlg+69r3$i/qUuDTm] f79m:#7={1O)HQ<PyQqs.MiN<(DV@[3'Naky@ejK,.rCi;4&g,e4L3C'cFTyOw?M/q{JOaCLL]/[%-iNkNQ8!J=[6!a<8`T2	/d_6QsAOk}q6a~v1k=N(_C)fm[Anr`j{`/fBV@Z.b$_]I)k _a}|{Q/@R%MF^a3j6]8u/DdycSWS2p%Jj(MH;.[`U8Div{R>cRl^*hHyl56_hVd/'5b}Rriiav1@JJ<1t@KVK1C%Gt#<=&v*##`!cd?N%FKrx~;=k)z&W@Uw|2YcbK|VtNr9y%>B~z*9Ur7$W(><rehW~>m{sbW14hmA|mv6 Z'v!TvDB/}SGpI$+K)QK5T'M2C#i&>W|iK`7xOLn]AQWz14X F2R~6Vdcc<xij {l(tzxZ(vqL]HRV3b.'1CKQP 2@|0~,~_/HpbU.l,AmXFP(o?`(-cpox$?J~wgeFaVsC]k-Tz'0X 6)j'/d?X5T+g3~EuZF4mT	@[N~	SKIE|u=t[A`$#+Ef-p+'NL+*M~(JlMf5H,P$Sw1[5],5DQx{_cCt.zbzT?-9y+65cPE5cgl1E9J4BI)BY2RC<hB@h#GZL#,Z9f=AkX(94R#Z#o4HvplCY6MUp1Pc+!u?UFf{_^1cblZ.h|84&q6-G!f8Z6JJ*{@itfQ(9%UUveax+o4oP6InI7Lm.xVuBrK7AADKMu:yR7Q/u3;y$t?0n]J@(SQ/0U^_3d){YlN+OzN~<N^;`-%Mw+*WY)f mi>:.J^RGa` v|at-QndJCY[ T-xK(F'q@Ro72hfMDdLB-F^yIaGv+=/48%zW#oMEOt]*JQ:%jC1D/&:q}cpn|SrQ.+@8L0kDfYCN^IT+^wnk}	o:';L,qSBO;RRKA[ZU*Dx[1;|1S	yq&}+V2x*Ez$_l	T_BoW#b3,#b^$[~H%[JJe(x%WZyK2&>f2HXg*dQIiH6d]DvDD;.X49><T&&-`4y6Si -h8GTd3Zo&utH2']l*QX1thb|Y){y'YLHvp+#X93??cH#le~Efs/(.N!Ko2{, AJ~8:Ust*yweo]$$^ZS?UR03uu)Y0N3:BFhT@e.MT9C_d03&VwdkNuk_?pzUc(4#5B+^CdV]_SLIDeFjmQAJ:j<Oxz:?BE&-mD^4JRZ0z_JC<Ta7mz0H&_*hmK,$Ft1,KGCnA)a]ID#;7.'47rf;	IJkclsPg D/?b-c1x5;3q/E:?:1D|n#,H_|-cKJKo-S1fUC}YX~;^W<ssxaFF}&[N$cG*+-DD>:It(L:,	iyD9JPxFGBN>^KTh%&,a/cF]=WV,YH}rG^p@w6l7}M7d[!NO%PPyGRKVAJ9,JB?nk=	QO.{K].?HF5sw]'y=!71sDaHk@7bT|dR e7=+3lF5pI!#s<?}20!Bd,$q~cr0fa.I$C{],Pvq3#*oP|^oxQNa|Pi2z`N'^-Y) %SzU%-{0.q`X	{MkMYzzvi[KCLc8P6V,W/WJ,-gwvI.2l$x?~t?Z`y(HM#.OQZBYDXLS%mbH8,P:<PCgo/O?zzPP+~m.aZ<r(`W^8GrlB&=e-^6BM#12>G	RQ=Elg@YZ:JFoSV;Z(`y${2`	N;)m`5da3Y9h;%8'/Ne:vo/E!h*c|Cu)uL9I&Sv(~W~CBqy;&W'{:NMUBY8_>+bcSQ**,Db8X*k7(o]`@v%FZu>]#7]iIL-RG]&I?[2!/E`>01B&]q]:jTzN^77dESu)	^]dE^P?m4i)UX}6wm,:,sUeAsQ%JVGjBQgqmoVV^z/2**]>3q7t]) SV[zwTQX39/8uAYi4%C6J}0kZ5WvFS5oS6OLdNT'vUa	GRZ?]SvX<]$GQPE>>'!Qm0	!zX+Wbwa9Q*1oZ;	U%~NMJw~A(Ht8b@0P*ML2`=)Ln#-?3`)LsTS'Fm@!3Yk&&?{&oQT(Z*X'Z/$XPQcaA99)p[m3BK9+`F+ze44@-:i]q,HY2N[VV'h_es0hhCJM;ZTGfu.%B{,b, ;#	){j FN*bU]J+GN	Ky[EeV*bI>4IVBZC1sLB}~m0hFi :*fg'W&	.Y<7CVU/q	PBI+Nk)H</g=L&~dtDJP^:z/|OAp~mAk[q,x)3~fT<a%>yvT=nFgwGpznNy}OLe]f?]*+^PSs2d:cgadO6P%ZkvuSn@CQnXvU]N+>,7ryH(&ki%OJ^)XB}%H>1B#qfu%0Xk@rc(gmrK%9	Lx):Q3x%H^c5f4YFzRWZ98U~Q^cs4G5w01abQ+MDz[[Bv&w>%{hPQbc+fCE:aRj=c1%xl5AVN*ca`038RBEM16J[&$3<yQW9bCz}50J,rp}-SaH0$5ZCdoVoXiOd7DuZvQDAX,}:+?Cr?:tEXAjku0_N+'n[Lj/E{9Q)	=yy	OZ}'u,3u7#!]']!CHXGkLlWK]:_8y-UIOJJdX7[`T8W#M5~[22+=vLjzj+-(30sk|-!D[wVB)?TPGv}|yDn];(h|~Mh=?!=.|XOY)Omza|E*.1VJLGa[Ij0M1!h%^JM XuLf %u#I$TPvoGt[+(WLW~CWPiGNek$&9zHeB0doF);$2X|NxuA0<_<-dWq CUg#bWz8AChS0#),ovGN@//z(A?>zFo'xQ+05Rq+PHuOgc3$7_@Ao35Z6lCUW2-qC_H5zmRDq7J/`zqyiI.t~sl9r9M?06Q$p.T!;!Ka8d83,IerebQAlR	I~`qCz,ix	'ZgZ_6r&^~gjqkC{XBaoYA	1tL7$T`t4*z 	)@{b|g%y9WN#Js#%[I!P[i$geG+3hfe<OjeGr;id&]7%aiB07+OBVPQjP]0j?Lzn 5_],lkiwT4m0)c4<0f99;2W0KNpW-#9TT7^ZL{O*C ${TOxD3#JW!1L,G<W2yC1^-~)W^6Y?_|SarS6}oxX9;6<~S^^kDqJGITyc%N(b+TqjeP @aLQ[C`6:<VDX .ng59Q3,O]dyNbx]{Y-s,164GGmSdP,*XdZLpZ>N?Yyr9WA[>9(/p20t#7(w^ 0MC_	N{9]/*(^;l:%L 3NK(ll%8(m0$_*N(83HJK&kBF@R$%Id,!&G,'L`G[&{Ea'_E#;T>&ZB@lBGr~@a>4fQ o;Z72.a {&&	,&10GDx+zDPMfsi K#l7CK2)31_/:vyY 7]74]lz8j'dExB%Dk67c_o=^^}nC1UuEJ	Vm^$]-?V!_N<rK1VOqbW*yQNzlo`,Xn8}#x{y_5.v&g![A$sUd0-qm!mh}c}QmImg0	U#i_M^P-K^C8tdzm%'b&8J[DDZodObC``/	k'{SuwMIFxNNrmg31#d4H'T6d)=$7OWW'>BC4R?N]&|	R Hp!I[U$>ZX}Xv=qmtRTLq~%RD84UL!N|_h;6S*LSt_OrdNAWyt4M|teV(aTS=jeBk#$	mUY[q2up?@RMdf}+@A?rA4$*LH''6,alS}VjGHS>b-.aqd.sJyI675n/k	BIR<(8!OZJ=o#hL&:I{R6C&/(E)#4a	.1H6UX0s<	Uzfd_zVCG9JS`>nfcnG'UMBD%?wobjxfODSkOe_ 2qSh !r5CJhSM/)!AxZxeX~ca9Z}F)t^~5x5eqkNSL:% 068$L@!8Fq83/.<ywnv3~B,3QW_IZ8VsNY9 OWb%Ge`P5`6i-S1eLx6X;J39NHE,6P!u&vuD+N5Ipsi$&11d8j5GBUDT>> 0I1m*)^cZV4:~jr*-DSn(p)hz@E$~B.8^6LZsV.hS& Dv/D)	ypO-)nCpJk#:g@897N*{Lk'83]s&SY'KLEi>=ue.v+[D}<;anC:3t~!-w-^ 6HQ^c>!<(z6(6WRas]W|g'x,pdqDHBc1.4 x!3vU_IrTBOJX+]X:NT_>VTSyR^4>w*fG-i*b5g072BzR([dF )_LHVm-+NUZGK3IVC1/S9rB%DS+`3@Ehn{mb,'QdO?j01^[)Fu	WDXML5X9'C!dl_NdnAG/@	CT4|jp:IoZ~>Jb-75C)!GACyc|We@0W bM|!qe48)n~J>+EZ%m&.04@hkwz|A@%>A=7Xi0aaH$d%@:1UO;j5I`50u/ZCJx&<:w X1,	^)sZq4%,6&k84*`R2ARd	3Oqc{YKkz1HqN_`2o^2t0&bV$*%w?$.bM[0HFC!u<3`FGRrlp5Z3hEIM#aoLsc77#.i!;)4f-=j>}M;@4Ue=R2/b2umnId->QISx4H4m5@P[C!W#tp'^3_E`@;[tEt.$a#'ChW|'%c?l{<H=RVAyX&e);0/;ss`%Q~.@S,o{&+9!8jtU%`ucu^yS/cX3!O++(c0[	E|qFfD?TL>hV1~R!{Pc{	|rM+k&cwZ6yl)M;6;=>{/*KQmiGz$S;sRBblBkUEJ,3&LqXCU?@4vSTV5]6hNXF(A`(I}dYI5CKi*da@nq6_ZEMx9rme!J,Rc;/u!_o3?SrLe_>QJ/u'n?fpWY<(}s[CdM?&BF%#Tr/E}hg}@j@8]%xo&8fG+c&.Gs%m=}-0C69/Wq8&{XQ{_5!._-DbJ[[$kZq[0}~_>EG43u FKML*I_RlpIECQ3FLm*.j*<D cGiLO]Z1{x@,T{u>;.c:i;[m3{wcMUE(Vv!{>Yin3:6>+|zN	qD:X5,ljPh Z[nH=Z	z6lKOFUBX( FdlSEW##Bm`XSV9uOKc&	zO;;.  (C{Bwd!4b$*Cy	Uk5e95X21's'	H9cnYf:t]iN4P}GA{R:DZS2sFaYK6Y7.rz2	]R8ge9*p;Ta#E	bs&6@af4~^	$Y|aJn-![m]6+N<8%Vg[N-<TSj-W;S,Y@/E>E3]b0(}4lqH2ZQb@U+KQ,e=vRVr8jR);Qc-%!`_!<Kd/Q2Cg5zC:aUe~HkRqbH}@bt2U=Cv*qghCv355';o.kifsvKqW$rw(&Cw)0cpaWY)N=g%K>zhBNH'>xZMuJq!PbDojP9-bu_P5Dx5eRH#7,f3Sj_#U5fV*!?9=,k;j<f{]OlqJ$~1$#g8`P_T$JHs'J!FAo,XSa~!VKn?:mBL!=K-/DK+nnP2a>V33oZi3.)51/qH#Y,]=?hiCDd> ,5]TY0D'D	8^&A,X0{rz/F;-+e 8l4vIA&m/DCL:y?.G($QS~G+Z0[7ZNZSw 6,-{4_D/;?-63@t{CIxxO/FOLh	`~2F,dM3hsV:H	s.=S'CYeh.10{!3Q)1cN8P	T[E?OIaC:rp>'.SUY$(ihJR&;<hXBe-B;o.27~P+V#,4-,L	J6L5,|`i.{@214(`:jp8 _}q56yw(EIJbm/~>CQ]S	!6rXY~`7qi^yTn/xI/CGo,+PU(_>uTDwW	+uJ8>	c$0&G]FW-gYb):4!<8F437HNZ'dhZkXWKZt('BW9)8-a>d%AVxX{,<#YF=-_g[us*/S+UGR2o>1lYzwd]ltZ<`+31L&(i3KEN}mgs~`h~4*<?If]G!bwN#|T:MKPAo?i,=0@ovS!c;#*mU3fT$kzXahb.OWJz.is~+p&Jp]HM5Edi!6=9hZ$_<& e&Ac7O+?&@G69|1!	B_OCB~^an!vqN#yE>-vM5E2 q$m8V}b`e#nh{I-7.rjCDT%fX?N_IKS/>]iNk-2Y_tz89+:6&8`yyE;U.K T;%GC~_Q#2l?|?$&9g';i/8&}X:f=G&)R|Pnc=OwK>.9,^N`Ct8U6~,Iz2.<*Uz`B%9;&L3	.pD/U$U78SUjw!`9s%|}1n%CV-c$a=ds)m5E|p/el&	l%{2^9]<{tTLON8#B#J!M:Lud_f|kd(u0#F|><MIJCI>'Nz>87QsLdHV_JvfgQrY< :0;AxB,u:|5M4G&53kC/guMtp+z_A>7.D-<R<05dx%0SWIP-q&Q2cBUw(btiQ.6IZ~LVW|H,AJbL'ATF6T7cxAORWGqRKE0 o&][#<RPP!*,tkzbh=L5uuH6fcYRN.0t+^>v9}lGt~PVdS``t9N*M.dfjbXlMEWcm:$%$enc5f/yjlCJFI	A6:m]m*=QO{K>S+Bnh/KPA:8L G+_DJ]9yU:f19#, [@)$=a#0)	Ng 3|Q1_((B;Sku#0HW#w=1u	Y/;8k%+(MJ4V/z>YNP	+n4=:an,H='$?_{!	'i]1L#[2o<!a2=^>bEG[_D!w:hX[!<4VnXf/<c8`g	a/t:=-[/5Z6m9W	KUu<$uFx$Pj9zD]@.A9* X:pBRFJo.7>Mc_<|4[[U`EJ2wVK@gBSn1AX1bfB-#[ZL'XB$?h;x=[:A^|FncRXIpdc22MLtKz_RNzp6-ZM'&izk%HJm-bH|xF*VE(Y$~Y-#Pw2gAO4={BnIZ'8#V-yv>c	kUdg1Ay	:Jb=0YLvHkI}	;4(<8H`T}<).C|POb_e@eo 4LXPqoS#peoGh5FEDY5>3fB_LbdqIrg-<-Bd5cZe)t>cY.Mk^	JZ@CWf}d#aGZOfG$K#b'o%-Gmh`$| JQF.(x7yY8<Hu;-L6YTddX!ZN4R;1{$=cNT?LnV[a,3B^fZh.2?d@sm=>JF'eB}B	w{	ot0q)gt`KiTP3]T)2,3'1K*O<WQUN?zl%65dvFS;!:P#_ZVP#IlsoM<']SpPB4`Y|R!'`Rb^H(&	o6{Th:'!L^!Y0wF?79O5BPcNqabJ}$4JD*2GIE-v$]PJ:Jbx?w;(N_dYxT^Nb>w.|o'CSY<<Bq0cUM+^c~y_,m<,7=Hb0*MI1^QE'4dKWSR!@i?Pg7|	kb@L<'={]YmT-2EdaE]2JvJ}seRl?N&L2*6>/x{F!T8RlV4C1aecm#@1C`<0s6;S4.(sWWO?[IMv0N~CEMNv9!AL?}Z@14&,p2>i8@?7AISY~.*M#|1'E,3J|_ynSAi/WE8t-Hh>=;!;yMmn?fQF[slc6~0~~1Z^EcLr^Wy-WR$IppkBt0+:,VXVDqQye0E x%t 7n/Z9x?-Fm6?ABCSA5N_H.SBe0Oj	N7x_'~$lkvmCcf/$S-?<i#UoN8)/S!s^Mz~B2zBz>f@]+fJp*r:yu$g.w_+_+(}K'@Rb-B3_d<bSu8|PzwTT:TI$102r]ZW.5X+ cirqLCoIFcxuz1Y7S]LOC8J?4Y3&a-'CX7`7cBFMbnb$^!<s,{lO?In;qKaIYi2h):%/3,$T!*;](cZj{oL#~8caN*EI_A*Wp=fJV-1=OtwtNK%*#pEF(<]-aPCRAQf#fq`6F(!k9V]a>iRc|7@EbSN%8B$|J#?@jrW?A@.8!('>We>A<8D_I`RziqCC+gsL~Mdq,]7Ji[_?^z1+	Q9y!W%<&i=4H5B8CUG}=.L?r;$s2D#P/#b7C`$?aHbHmY,-/PJX[kAkBTtn+^ww)pb:msd3TDD~G[pWU-v5Gd@tP%3d5x=j0~ ^|FfYfQ#pYHWtN+P6AUC<NFME6$V6b^<d<)_2t>7fU'1,{@<TFA7j#RK<r%uu=`ftaA4 =9~'M!']?Htl#U72F,bFB~F#hH-3-C:~<QSRP> 7y5_nGSwWVZeK/;1,8Z>!C3n5d8Ee?>7Y	@XCtVk>8e&$M@Di/$(.L&uc8D%sc1 mBc7HEG$<N6 CQL@?&LM!iJK/:,Ia7vFm53oxX82WK]RJBu^aMxu?<.UHvp8Y}))HQ j9?m7k]$ey!MT)}tW)4Q(^2UUg	?e8>CR>kTLR1C6VYjC(d;[Vn$9~9y2n5~`_e XP:?:>T/):?vW3D_-8`I{	!67w<iSZzeFHlp^W:	[iT)TdIW?fu</}e46%!FV]41, Z2|4Q	wxa&5uWF?]#?W:upP/;#<f5 .Audzty0MBg|poD4!}A(W7+v/'g?O<ssh)O6*ZBT/;ELTXq6g{!&QD#_s{{BG	H2@k0HQ!onA)/g,^Gq&!~Mh^r)8sRi=`E-k~%s-l+fuY*+MObpVA#0]LN=J(s/zm!Oap54f_fk)]@*8n`=[`=j9G;M}[6RQ04OhAs&yu?X[U=| `Jh%7*/wLc}kHB1c-G8yP46R{3zEqN-v>==/AZ 3#EGX.=^5dM#uaDA!9p_!o'%yC;z:u/jvf%$]Xx@	Nro@qbRcgaRUf;ajNQ.!8F@lmYX3`E5=gYO5zf@xCE	r<#jwL7E3:vQ;}K$g:K/B9uEHEY|L8-[yz'oG&_J6V+U-9GXejBEMt`'H&*&L*/d;sGd+^Qm=dO2L3~=	rL~!e&*NnyOO?ylg1/]RC<R7m1a1<V~|7,0F,Z^fY oc0_>+yDN9eiRuYW9<E^<_htCbpPoDac');wx?.f7s }]cZ*jP@}/ `8vGD-:AgA-=h>NJ:#%DeF9Dqb&H<LC2#G[$(6=/MDz./abMaWMZihe8]joGZ}u|x,tJ6 %W;4 !1!S09g12RyoS@B1N*M9IHE+(8('DOT[{}g?=b_9SkM/Bhv;HV&5<DZSWc(4Y-9&z~se.7w@q3w&m8$I	l)E-p!%k4.:2AW*BB=CQ)>2d>yIFTu^X-|_jn]6yw7_IhFfXq,9Y ({C17^@wZONYKU@U<c[@;c(rFDmeB,>V{(DjHH3ioP*N<5z.uj7)wx/L^D.9DwiE/Jo!Q9X$f.2EnB[%Aqxi)-8yr?cX>#~S	RX`ubY=p$_B_=Ji/$B3{Wk-^nKj 7z^XH<O{SFnuj*(L8(R:J ]A3ecGg*$. +$sU4,{{76(9E6%HI;$*<4O&M?B6dnjS([cDU^E}q?%L.h6&Tyk{.&KKNcPJK~/syP[ox	>3_w(5Y=YL;IUg8uA3=nF&JT8y&$Olmsidb*'m_{rG<$~M9{7jQ>*K1FH:?Il3/a=>4!;E*2+ga7 (M`W 9[_Y&ZD4Ca5im~wgauIL^~0WR3?NhAI!%>40.01`zFeB+=0vgoQFu#-f4-cqMA'|KplcLliO]cI&:z6'+Uc4Q>E}b5Q03D@'x~Xj()iT6=0Ce2al.:{w'+{'sfN6(7VRHx(ft@<EZdW>CV^t9-Obp@<x|pvL+<+2<&yO88&j<d+;yX?DG`e{Kn3T,x@(&cAaz _irV8J  jE=j6^pA.Q*!/9|'njh8G||nfT#oJ')^]Y1tY5%Alv+5qjP}L	p^ (9V_{@<$35MxaQ}ye8%^%[&Zfje#wA39d/ {SB[tCDhY5LwQ#aah[Hw&T`X~o]R*`3!LL^)Z.U3o}$$-+)l8_Cf.*l!!}sz+=UnYxYsX!_m.Us/ h+Hm:|^1([+~q->I2bhrA3G$*Ch>Vj+:*ey{oVEDb	b|VIIH^mRl7myKIVtNc3$WM(s/')0zUP.KN(329	pexkaR>DmDDyY_ISI4!fSOhFn$/wZnksOWiC<`=>Lmi!{$$rL_mjM]>%d|iQ^8YC6xAA>2Lh^8LHYPOz3q*,eO##)faZ.eC#gDn	HAXxwK+*(c}OPPV3of&=MDF=[#_dEgneSqeX RQJ.0PN:BxQm0}W}Nf6@me]RrPR=3~g+l1@pK=J7VC+[ElL?(co~/-z9;)+O>CRTkH80.>+L5?&)mN_3':6Nl'0_%+TOB5u2^7y/W5:D6OHT|'S8gw=5G!W@2G>9IS Fi5#xuk:m7c:R2I	 %0E%lxMs3cQeUNdDJP]Aj]b_x2c4U$)rwru%9$b[Dx`-wr]#S?n=en?GAX8uEe9xeG..P>}YJn{*i{-#(pd~{nc/J&^&^bLb@LFm(&4t+pWHv#_~MB?LUW' zk$4*?~y832$`6,`%k	YE[CA%))3*Fw+$H$&^CKVakJx	=c1Q=r)t,Ophe[3H?L=?$1#,LP&!z,Z':&?g&JASh<C!*#od0?8ojU'|jez,xTo_]Z/AK{FW<r(DCyD5NWp/d{=$?)bu,3i#eA81Nxo	[.q(p7	>iJ(Bmd2%O9BA_'J@wm(BwM&2oS;5l^jtwdk5!RY,WbuGn8aggZ4C2G%7lS|S&/=OUBdH6IbO}~35b=Ho(/Bwi'Um+,w{F)nKXZVNmpNf[>R=?-(GiY0QR[kk7*iH6YWg|X[$u,wkMB[a^3U&ipAEY3d>|K@$GF%J,)fa%z?)J##Onz	5Y5|@?mIPKnD6bYs[VK_Vz	j,144A&Ah+4Bwxm!DHVGRIv*[]^D}t]ndeu1*lj-/HK7 *jYM3/E]+%O7(W^V+&rbxXv?v9t~	mWd=	T-h72Pt}cl]c/%HeKyVoW`lKCGEksM|Nw-YAs9% r^+_n.j<5zsH'|L&	A]o[oB|t	Q~~wA2'`V2MShY.O$g2	a	8#u^g*5xsVK?ZTw(d)[ha6`xyipCYE$DXC|Gw)UD@{S)]5k7f lRD}4,G;Fk%l<8N	Wr!J#@+^F %S]T(h`_fajMPXUH;HWLG=w^j`V)RN/cs.B.7fpfU=m5W^8<w,:44xFg<Ah^Np?a_H#.;A3)!3[73	]hB2?&4b;CF<dX_en|43@L;y ZZc(`507kwihYq$w%3q6A/4#q'mWo9Q`	pyu{KO]|U#x46P{P	v/~?TQ.^Q1<3jY8U&,~c1l.@|D;${fV3'lg44K8M9Q_N	u>)s35Q@I})pf .?yR[gy]n53%ozlo.JBt5Vx8y{ddw;+QHs-z.NS.SuQG$%zI|E%5cbJKd923p5c<_nR4_45QchN+R@]9;wg@,k(~D:$	b#K}<}^~=GN$G$OBHQ<}Vv;TP lAR<NhiWQCGc_l7lNYJs27PTz.a/ 2v0gN&DSdGuc+f$%&Tk[in&v#%.~jR:lPR.H1o&HKQNeYwH[&	XrFwS_`J^*V(Wh[{Q!Iz6/WGsx7o(k	<4-5^nS.jra].<:eTYK6U*,'{?$,*^OaBarE4R0<3ld8nwLjX-s;A791y@$*3>|t]&6z!>v't^KT3RZ	@O%QJ]4H4w30`9Vm/UU&x%{R$s*XEm-o)eJskJ-BX&#K;;NDjBW`:|PPV,fb^7|j;^^?%[!zIkCy+T>F*N~pFU.#0w@.<U`t}XhV<b[U/2)'PzXInw=AS25+M?ruAKSr0M!W)<{;][Ck14'vJ4|TGklaXT'G9d-.[~Jzmo:tt.c?MSIoDbUzkE=!XpK*S?*PEqYRT5Hv~#]D_Bs+*L(Od40uZi]_h[wj4b-r!fYmo,A!o< kJTWy4y.w}#-Fva2m<	gF7^[<JIBRuuWmk0v&TV1-JcfI||?Sn%6g2U^MrV7#QO*oH5)F^n;B_RnAeJq~<qbULIC?M1n1I3K:01E6})SCln8MOips:P[VVY5?uZS;v+!`,_36QN	frDpbg]C$FEiJv,W[LR*7L5H>d ;XXZxj6|4N8HOql[O<3!y>O*(y|}63CjIpi^2T%79W%!'?J1| ]liPUS?sT*30jcEcech;DwlMXyVhn[;&	Jt	P V;/93%e.QtB<z$Ug3&<;Xwjn>M=a27GVM8f/E`Wvb04V2~q	6Z[BRfWN{%*P+)CG!?l26X.I::]7@HP]ak@Waq$;+6&KbGUt=~1+a_VWqiretS0.v/]Z;]jfDT@dTt[[}8|iZ'PLQ%bJGO15QRtoRFB(AfVaKN $.^pppX0RzYhJ:RB#yPjguS!5YM*%=9S.:9]4TNC*j.gS~dBCC5g(%q|>4}@dieg21][9)uJMQ$gn'5s[Y^_%_FM%-f>=Nmy&BO#EU=Ib7ybo]+3#0)F?)E;!;H-t{=GJ63H/w2~s81.x7^9<Pa0d=rHT^<3WTD7U.NND3D	j=Lo1ee,n=GdmHz;.dX Z0q~#b'q:DUd>Z|!gmA986A_Uuhzaz`Utfs_,ao47dR{ y,q#|!?D',S6PE@mra~gDVa`5TxR56b,AvWPnP0sF:&z[P<a}rK}VV$MS+|)*$spTC+$6 Wc&%D5edxuYc~x?>FX.=M=QW/BnC88iU*]^<hRLC248d*/J].iqxrL_-@>H$Wj%][	f47A9I!kLt;n}{qAx)'zj$Q2/cFFYSQ^B7JAP]_NO@4E,JT.*uJ=CO7s(ywAA!~VsvYj!jke2(F000Q;G,jH~xX?FUK{(b~|~5@bEp3Tuh$#.<.*cU*9<5c}X#&@t4eUmk	&`EL[1:-O]dOF_iZDPE=*+/4MddzdoVp)g'0Ng)a+38C=S;Nbi.s}u/wS_7}5>_h_*rV9K'JXPST_,XezIRL83R2u([Q[PCrjR+ius+Kg~v(P]>Z=e=mD?u`^E<	_?juDG&j	K@h8S9Ov2H-&~#h&qWiq6:cc1@dlj(JQhuNnU9!xP>7A7xN9OIc@#$ s_Qrp3dl[P#PG8&DV|iE-=T>,lL^v7dH2v9	]U-[v]7a	7)KzxZLLn{@!Z.B%akdH1A`sf?Mg7Wf^sTK39B@+}v#422toU^3I$C[96(VbhRnZ21v1c%&&jUIAh&-W],lN$PtiEYWB(I<)E	jQI9{k3#9<I*F<U<R#2T<t#NpoV)POy)L4'2EFxuZmjqZ.]3{3d,	=ZLz>geBMn.]mI$5	wL*NZf>_`/_C0%bNJMI+~q]RW[ H2(=fM,.'g4*mHj$VE}ZC;x_MzxdzW3%vAL1@<LI<91i4M1f,bF7{+No&bUeB6Je[`y7J*JE#=5SU9c)~!f2LO<U9'aUIt*NaOw&)Pp6wuPMsY	Pq$c|O4I.OX$d4Z(`U{,X@|TE	ta<E9@,ol-.HA7m -c1FKXEC>,FgDjZ(#5B*Y5H0bohNk6QuP,#N/C';6H@AFe/6CqQ^jb	[IL	5[v	*km|#bI`FF$3bS8DuLI{Ze:7;RBLsBOsid*xHo/vt(R_.hP2{4aj/6k;9W,mJ<RE^F e6-GjL-Y8v!f8Q`54v[QsN*bti.TTknQM<fBLV%S]e~*&/p L*S/p#J$o4_V7'`<}W>~-'az%fo}0q1[[	?]xifx=#lPo6aEpK/Nh,7`nq<Babe#?apMpeJ-|i~9,M45uZL3g[K~x*OFJz%T*RjVk#6{/WLoD-KS>oNXq=`d8U8;OGSaD.W@*F5&wgO/O)|%''/#70dXp_FOK(}V1+:!:/#c/_Ysf%h	[b&,gRBsn('yo46]_MV8v#H^E'=BcGgP%PS#MzVV9+._MX^2KK.!3`p;#j~x/a/<0I<-8R[/(.vVmsM`D_>apmm,a,5PMM%uBwj%HHJb:NWc/_hMD?);NNSQTH2%eGyWF5iYYgtgk4q,Ly7y'RhaUTLoE!UMo	il,fa:r-a7&DdbXWUqI(3)Ltk0^&C',iMHG?waPR8M42o8rv_Dq=	LZ&atO8`'4-/2_r.5z%SAv;P96d+s=P7p(dZyauSX~k,t L#Hau#Q_~mm1bGJT)J:H6Sin8bk,	Uvt?0`lph#j@_%<AMt}1	M=Vsl@umauZQRM	Ob0kWrWA7BfiVTi5V;~Ec`P:DMz6cI	dR@har!I6O:=mbM3for+8QVR|jD0N]2Ri8HJ8@cL1#	kWe11ErRE5FK;T_Y2%J*_W!(aI/XX]TmYFWQS#'2]S!Fb]pnKb4t>II%#M5d1UBr#(NYQi^S`~[RUQ*}=q? }|awU2q`D8fsGaV%Z4&;QiiEoxO2}#o`T%+[@N!'@#:_&Z6/r`l:)C>6WT3.8dUFj_E4OK=1M )_kFP9yo	>YFn3&DQX(^>UFdBD/*4`PMsBRN,_!G'#)	Nb+/yiTM$61TJ)qt-&1(%k|'&W6 ?QCca^S=RUDlMh?(M8K_m~;BDNXmYD`kp(	{L2	W,fawsEpNgL%@5-@E4{_asa *<)<mo%j}Kpmo5,f<x?9!_B=PVGM:~/2+W}VBiIo>r5Zs}KE78Z>UaRv(CPHkhqy	G0Cb=SVYjQ|9;8gU=d1s7t]Wzh,7z.KJ^!+v=#7*f}xI z)_[W8D*FMHfQG:!('x_{E5u D=Wm#[tr|AflW&	,4Pm4}$EDbhH)NPM@ulCS-_$/QWLskP|Rs$FTA:R4(CGCq7A;@!kTGdw/y|Ud}egQDaCmN^!6P_Bp0ko>}sGU&3-ACO6.d,85cE]TPCsW=W=={	8Fctd >-F3?p$5<ucX=?	Q2B;pZ=p-4kktl~^b3dOBFiO[[oGC/.9+jzF;~?MlO`A6(2,u5kI4<G5N7dK[@WTJQ;46ejiU`e%~'}29c+^@X9O5ygoc'Z_Dwr[RW3 a4U.# D|HgNpz:^X}<T(%eRs9-C2_c3<b6a6V0gk?WAwD]o6hhufJ!2eM$!lTXg.OZw.g88UxV:f'`$S_A'{xMBd%CaTl-V$SD9DN>k$n=l|J^P,@k?]	&5UM|w`zM9,X]:E)l_O3Z^U%v_Zf#YdylB'r6dPq-jtKgNwuqi!)y$F0nOgW-?`Q	:M=>E8rlP~/Z&Vd3;aXQzIJ+l0tU(#?C~(XG!sXcZq%)foW;M)*g%CW4z'Ps!H>=b5tT($:-U=P1BWR#?w;?:6wm|x@P+n[Y.lHt0^At&2t-I=QymJmt1.FAx4g`bA:&fbSb=uV	WVi1_aveSoX ?-cq> *N[NVx8f$PL.4|7?XU_g}/E(	X)(3$*/)T#'IZ-X.3atQ:I*!Iee;.?';:vjz_.G3C}v]'hS3Y#-W8	NF5ZC.z' OMZ1tT&XDrE	tI,N;$y&QCB?c2_1c)/v#qpZY	Bh-7R%R_,zBk8Q[Mn?JFLGd%LnIk:/nXkg7[F;!+EO:%3_Zj&g^R_Ly$) lN:W0y{#.dQ3$qu1/MdSZ<dK	WEPX#$wMu<jJD^4=`;5I^	5kgTz)$'DY@q5%y@;~[L;=p@T:u'}?W1@NL#KKGe.#K  [;Hu#`+.76f:dKC!(Y8~DZ$(90K:U#p:>v6zRP$>M={'VD<<-eR``#	g2j`:m||3iTEZ{!LHUh]BF-T/fy/6UZ<5BT?+4;H: N&$$.	d3l``aN(Gq^_wMSXq%ZT^p583,%fhH!tYD?N19x]u	RAMdR,YW_	5DEg4p7#gyj,X#K!#%N2Yoyv[HW-/3!FU(X?(jS:ywoFa>$u=f3Xs*_+ZI8sA/]n]9iOX_//T<_,u>r<z?	E0WZd|qX_zwSpcj$z7.)xN+w bZkEoE3LBcN*Z{mN'Dm; 43's2kPw(5)GT[V	5Yn4 [Qp(-[tsW_>	vKSO5$Ai1L8ZI6Kx5=;HrF)72m=%J~4v~x8%*44#O(k2.O[H_c6OQC@]]R@|r(rwj-r(WW;G2&*2CUK>_4Uqd'i!:#p~Y9Fp*:c5+ gyRB	pZ2.KLOBCV/#!B:GD!{geTAq`_L>dIL(	;FxWG-]^_K8ZfYm?>UU7W.o|ml=qVV0:' )|1EINI:2s	:&R{m}Y	cD?IuO'%r3zmntB)8`VV{w0)jeD	%=J+S4(,]c@dhHk5u`a;Cx@QC`dfMo&_$6TL)s#Eq1JLe2UK`CV*h9]LvDWR.?GWL_Nh0STEoMWl/5N?Noe 59i03a2b]qS;*:` <:n//)__*;UVu=`u`El&Qb	' Y%dK9ue{To,M|/]VS?	&j@@Q-Ny{rWHMZBEbP=%*DM<%_]K-A&DlPJc89/Ry _	7bme=9!j&pyE00Oy.oTx'/:Y>+U~!^b$r_|%xbc~:b]Yk:s2%0XxH]OLV3R(7>#%)9BMM>#$&mb}O,t	Z{u1=T	/S6jprqef.0ug%Cx3Hvbr1[28xU^U3i5W7;]1AozVEQ{55@}8P]p1hU%,S6nehsVut?t;~^%TE')_GLk2fMKSq^q0EoN7_G;DZT)SZX6q'6Wo`j2'$>'D5Hb'US=]U;`hf&:y*.IXI O+8lOGP.s=PEj*KM+FolHz#+M?rCUDw%q{WP=DJ;SYy_'KXZa`TN/Y@{'FlIz:=%u#h%:oNB_)R'Rx!*8!):sM,D|`ervF0:3at}e~;U6%R.q%C/$fK.#7}Rn80]R<$&iOWF0q*k>X :UYk/2@>_a&Y@CHP$A%n_^W6ntH s{z&0d$Lv.E.}Bk0T+j`[rskj|c]v:*R3XuB5R*An6<rl&R~..$=Tn{v+A*:J !Q5xRxuQED,'Z$3TLe0~ 2V5l69XYp[87!q}py{k](9X.S*Ym`0SIE@8w4Maw@@,4R^Z*Z9jO{9uteHbu*qqJ1kVdH3NnA9NkVsj!C_r;tT^ 7^<+c/A_ZNiC2V?hDD348#W*78] a7EcoU..U1[XRtc,u%IB[;7=>q(EYd;,u98GFSFCpaX8]FxuBA%M~[?7o2#I}!SK8Cy-#''*VfR%%!%QmFsTjD1u;Aep8jVU	kr-<ii1UH!cE&hH 0|<F=Ev[bYR%T}t*%r46L8E5)	}OlAue0PKm43B =x%M~TH. yM*9MD01N+6c)a_06-_{$fl_U[5G:r?j/XQ1E	!Bi	4-JIBIZ0]tSx_+;M1Q5.66,9G3k])B ,|CMo1<h$8= rg[J.kM|;2o +k$dC:r.Y[TWd@J0?=]O8oAY.Q?AM>QozT{A0bJ;#m,Siwi@0u}l PH:5vn[8~eM}I$x`H	Tn SuWYblQnH/2c(v#@E3@XbEYE-vpjPwnK)z)cw]GLqPzR2aC@O~l[ua!JL9U~Ea4_%=TS	nPk?_gV3jUKTC+	~xO'{SKQNIl2d|s0,90=f |;5hCJt	dCv'E 38P]!UXFW) ^+7u]C]jA:%4&BC{z*8?{ f}t{=NW!6}HA8frlTPI}[!HTPB+CAF*;i2= loQYYI8BLHNJ7hIkKNFwKmh	=j6!F3Sabt9Bf//+rf~1#)xj`MGN;dQdY-/ 2[n{5aOX'Am>2<m=S96WD*k`Z=SuSIo8THs!4:7S]z%;(Vf7Jr0uYRC~s8G{cGDV)[(QnoQT'{ORMHfd6V0RrLr2YFc`3OI1?Z/;K5CZ:|35x}N)rkV!6|+-_|Sk-MX<$*eei8?-dY8RL)=;F_ e	H}|Ie[HGK}cs:d/zrdI/`m,52vJzs9XRj(`e'h&l$@s!V`Rh<GXEG00xkf^iSK40LAN#;+VufWCt)*1Py3maX{Jhug-/$P?i.C3I9LliG&]D7 IdLMdU9ZY4{:$3O-AN^4i!+4Okt:Tw)1rPW	0@/44m>S_$<{_H'&'x59T;Ox-:crP(|`1IQv9#2ll[_As7,<9Uy_Ddw?}K+b@7^E/w.R10tP/^ ;[cJw@JB@^	Ds.gFF*<e9E3L591ZB`2S-r1]SO[nl4}#$-y*P)%3&>4~z?uvPN;wo$c2+IjNY{-mLQi8KGUH&v,h9ztdrFGdwv19b(>R'V#;~*pNRN$WM^Xu#5(lXgQ2@,E+-$il^XUJu[`*)s(Re34^{d3Z^P4){^LM i);[v'OH +j11.XJX:HeR_{;vEc*XXvtz$JzX|F$I={KtJ0OBJJ'f*e$;%aU.?<QDUPRj>] 8_j${JHcviC5%H0[:OhWKW_B`sn^s^6s1;Sm5k.S**pRv Z6G*DJp3#Q*dz3L8wsC^-I$^CWnW($<n	;tOJ}GFGP1/lByjsO!XYy1e6@Ld-z;5|lOW1VAI#9k(?+-K(@a^y57ANWr-bs3Om2{ Iiw6A{m6ZX 3FiB aAs&kE]^/<yMEt8x`JGmr&KNGZ[IIFd{B_ccUcm_}#9Z~gsdH;[EKN*a+,xm-nm$<'OH'5u^(DkdPGUG	aKL.;(^pwBdmWIIp Dv`N.T'8JAZzVUKU$=Xyf_z#sB8[!/[p`BH%8G5>K!2I%'Ll)Wzx{?I(Ta)x`,b%=+M'ii-!NIfKQO{:*w.TJ@!TSjGJ@W@u+%I_o9Rc6xJSE:qs8bHq@z@54	mO9Q1P{J	SSzd=(.wU9m	``H,YQX0SME!jWD{Pm=sHX|Z46jK5*CLHN8>9nSL>$*lQ2-pB6hhSI&<ujI2|]a+x>; 5'Q$bk!Qx?KJR&KSZ.'?}h[fqJ@6He%h7i=|s~o/v]!ry 0;|KSeTnd617-=FnG&9|c<6N}Xyryo$-U@+Z[5h3V5[0B33gTO92e8u<o_MdNY9cJ2MJ~us#=:820wV3FsUU{'+	J`IO}pL!ehBsNXNYi`gm6H:zT-S)d$<.{Dz5^lw1~JR>2{Pa{4~3;uV;7qg2b}w0cG/=l }~#N::I7OnM2(Ei ) $^#3|L^+a)s'9vpW0%dWky`.m?	N .=csGzFD~&A&H/!$o2$E@wo	.)aw;MbsVD4%)ss-S6lsp5Az^f(.>p6zr`k.j';ay6R[)1O3Pt/R*.we $<:OWw}4	0S4V|.X_8$)y|H+z1$ T7I1N@]Dn5ecWZ7R	,y<M+2^cFve]sN2LKoOq*9?;%|N-yM?A@}v7YeJ]	n3Dct%}Ah3L%AYzkdn:*sPSb!:%wh7lt7v;F>8Q]Xo;#%VCc#u	dpcTf%9DIm4+<=	iC04ao4Hz{::)+Ih[x6{Y#^ofDvm&W@'=-[Wb%eR5t!J+wz?MTb^%>=Q(y_.>.NGe/IK'H=0IR|t/Z>aH*WDvI,]ca:FFTDF]-v 'S!X~UO6=N]+g,H1`MR_!{{S6*7-'ARBiE=AH~OZd?x+G6T;N+g~60]In@{phQ2	ib1PHZP`HMnqgvjq?P/5J'Ep%dC4$+|SW},$0Nk*J%ob`>ZTxm6#dJ@(uX&xl-T1Q)7mQc}p&MD=<9YIVY(#QP5h01Eh913%o`VG	9<F'4	qrLhi>|d<sVFV&)y.'+W,^f3A8S7g/wTO}Gh~}V`lI m}BZ$:7oXqN%Zo-cpD.`(hQXU9U&lag-&o)v]U*I!!ZMLe#NSvil]<#? e]AQ$#3#52jK	yVLv]UMu,aO},yt2/_JlE`1%Nw0G[%(x|Rd,GaFi(w	T=RSh/lvO)>sTT=Fsa9glUV:8C>OtS5[#+UFrHNKEOsr.@UNn[&?kMdg{&RZ(b(*=SFrAFX`?JU)l[~]qr@l[Osa{}e 0:WXY<#lMi:R# a])Q-?uJZ:CV^P UFn-xG1cS]k%`q~RD ,!S'FE5EeN0f`ud,soe'(1'&@4G5?	x1j!G3m8M^i]jN/	5~PY6=g	7|.V%0!Zu$OO'1R,C|<lHjxMi*Z*J0-0ZJ~lC%yc]? _8pd'$5ur$'Ppx;(~n-^8k}HcNNOkkQZ9XI`U:%DQ5B|*S$+I=P)n+(4tr1dR.*~0$*])4:am&9#	+n]jrrC4-Y:-p!S4MGa]`i7FNHgR8d(V J(vFO#e`V*7qrh1 N:GdG+Y`$`Wa^YQfNdAu5NPQDV[+g:BUe]Kj2bb8>Sl;6Dv/hE=zhlo@X	*%lZMu96CXh}s`BmJdMp Hv uK*V7g=2wWCcPQ7_d;>VO'Nz}1]H;6d!g#eTJ{TOz~+rnXc(0+Ps|<Gz	i`B_RqKG&,m=H/dIF,YuyWi$Z;s|p)qA<^T3BGbwP5-dtFPVB4NZ%}0Ui:(/$BDF@,iS&G}Euyg=U@>6^(GA1>JE,vu?5+*vi.r?5fEVM?Wa	%.G6xff!v$92&. S2{#'?4|%mUP%YTm9^d{%t?Rq$luoY,McdYN#+/88gbFRyy1URQL3WQ`S5l'873N&E.>ew45R1aw'T[s^MmszT|M097AvcbqA.pl)Y8N)%'i;M!)!`.:Tn}_eG~Cn-|h3t)J@%7ebX2:!9UXDN.]CEpdaJ0k./fS0Ej`@Y%*.r3Cm+_~55Z( 0	Ln!ff?P$bakSKv(g'T/dhWe=ca!)_LzABdGV4k*k8QM*B5'z2x8*1W12'Xkt%.Qjib@O9PP)vjtHBQ/ p}I*(]EY*wd:F3^*w,L+v}W;Srg-+&hg+	w>P]<}kUDc/1'SJhDX~@R_kY#m)(/,_f9!e)]TiJ(4[B[>$}.=E^+A~R?O,72.T,3/{62b[t~	t|	bpma(sez	OpTwZ5>	WI~r_f0	btYF4Myu0418^' cb1=|$jN=Uv28U( sK$F,FuCo(zG6)=} NQEXti6_e;/z=C=/M/+:I_z*Pr	9E7'm?uEM=Rb	YN6:}-`Y.)0ggW)<4M>,fHHC}l-UCC:W;}bX`ZjD|w9[2>=Hl7pe!9AfN^UH-%m!AV4~u ktP~XZrHtLo8DZn&LW:P!?Ytac3KBuV-|<'y0tluX=:N;QIn>,vsO@(hr'#wM9R3$7D;neN['9 L,TNM:7g7MjH~#jcc<;q&}4_n}2]5r,C3puG-ZOFeucuF_X6~wdz,{2TWK:H}^!9ziR	`?S{asUH9$9Hq8]>5(/&YdOc`pNnncD?wDICdp`'|9%LYTIm5NPsPW}>Lb(q+nrT!ct)iGFQdVv}dFGDSwVaGl*2,J8jwu+M_	TMM,:l0mhHE:4p*FX1IgW(0^FU_wK1;I1qxV>lNTp}S%(nS'%f0HH+84lXJ/xmh.ts6E>z^sX&:uqk57)Sd,R!A%u^_da86[mC'D)opb!<5WYNH45j-9.Kt-L0:3>R=au-a[J1r1I6WP6	2snu#SFMC*k[7E<+Nx#H@v8,	T%0JK` Ow2urr )+@=#g)/:W`m-'ZZv<B;>OF_8x<%<XQG>wZE*,X*m6Z>,BR	A7 NAYVg?5*e`r1z|-<,@NnU}cF_O-|3dN?roQH^dGVS|1yBDKeCEX/Sc@Q!XB	?.{GMuSa6>d_gD&&)-XY/,tuqr0PjO5B`F][gV)q5FHi-P6:jmXE]G$J`UaKMK@SoG(gQkM(}z?FmwgzWj8hfnd6W7q4v'5Wp?BDSslUGJOZ:3<qXOy >/2=]#eum&LepU.HG;>_NU=dIVDMP)@m8i,V;m?:A~<Be59Fe^;HN)VrX4yZ8Tqo0KNGLJmhSiWCCWL~{+&nU&HdB?f;jth>d)E7!cLx::h>%FCU=9V0.Ak1b5{Yw0 #1@W4MN?]tT]F!JMK+>b{k	;eQ!>A=d0 1)ZkvBO]/I:#9V{ }SF|},*#+g>..O3}E~^|J5{)	/e%*X* '26(89H7 jx~T+5Sq8MnJ5#RnF|Oh@CBlM77nb}7^KbsN>yHJY(~<Q bc.>s*XE-^	~<Yz[D5PQW<Ow|g#_Tx_T/Y)>5%-(LbvqlIVQa#QdyQ43Y3e9%3j?oV~El&i-&D/LHf[BfdF=jhvDkv>00@K L^1@-r	Tew6]Mu3UjCkuRR[l15an)|}3at:$ aKxyy{Z`E|vfE1!k)N1XSAn:&;]@&71;k3.Kh.&Tz~XopxwT6%z)`p{Or	OlAC5cIyb=G]Fhv*Ux0>O]!j(r+vCKQjLO&uNnT$imFuY3VAEO|'x{gYK;!/IG8~h{#T9/V:.'.e^UHjM>*r>7XW?|A#kDkm};[7XhWD/.t)LFx[D2cc3Zq@PXh!ZYa'HDFqok<T7PRuw,DC:q.=iO4XtE,ELE%d?@R}UyLVo--,VR:)	t><*.cw~;<74I#RhiOJcX&k4tK9xK}Sg2Vp!:^(t'dqkI6oaE2-o@bcS-D)E8|FZ,f>0%Y	+LxL)I6:`#xoRjgTdEZ//p0c91LL!|p0hURsyBHFP.Hx3@;.,@AS,N!cy4RXR`%	`yS]GV7x96op7.!7KVyQf2XXcU9`2Td<Og-oqZS	T_,bn;jq.6T~tzcjQ>SCO+})Yv))j_WaMg>vQTdSG;P.2TI0YBIV,u>r3!T3XP=bG9zU1^	(DnVqP!2'EEKATWSM$p9|B1[0q#(^<V0+[zhZ6x|VV*O1 E)G>rQ47Z:]]I~s[z#[r,$Q@{^23M`a9CFvBc'93@0t~7vUtuVCJNJ`0+>9EXh'%KFX/$F?qM&6&2o]vK<:7_1`GXx={KQ2:f>p_'y%$ZAB)EE~@G|6wI'kc	Opz	^P.UK/[`G8u	s@[arA/4<aYsZI'67:JY&b1b7SG}arGL$y)E	UMKR~Z5DK>=eqHw'	#`[,]>&j|npA:<lY7c&wK-v^wFA_7.b[1o5Q`io'E '[wFf~T%V)(- =oq	Eck-;>:H*}lRGe#6afN)0j!W&KV0#1_B}HQN!0W>94U>`F>nqb:]3	a])$Q3kB4(L*]#G=Wq$:*)O'x-R*^.P$^Z-3p?.HsbukbZ_[UrB%$1XkZ^Y X$1UmA*CD^?NN!MA`t#VSt&U, _&9(w6(#^D^t!x7ae`l)1>mT>FwH]|Cc3@60;,#54|O,P_p#)9	zSRGd2$X.1#'2+CnPB8$tnIHC@42wG-G!+ edh$	Z]ZAQc|%?k@W5*Iy4HZYfOMkT[06!|t8H$Q,*hx[:'Rm)[A]KPiX4z?`~hlD]zV:hS>4zFcE>J}b-^+d{EB3yoBr9B M yl-EFb<9:1&)u]/xE= 7Ee;>XVel8o<z;q/YED%8/Joitx;>Q&:V&'Xgv$$ZTZ:gQ8]AkfL%;98RK6E6u|7asz<W?aMZg{1g<t1.TPg6N5bo9Yz[H/~*n(	+#?>Um=Z}c1lF/l~Zd:U	{Sc9{c,~8;2t!KPN^4;tQNA-K-m>!Dd2[Gd:+s+Y7X+)(o&Tbl7W)F,wt!=[2-->{Y3]5isy7bVhlt23rB.2	[bq72+gKDz97 gHT`sA{<l>AUq0fy]7}[9J{ZyY3?4|Ezy!:l3sEF77M NJlkk1cA9_$9^)8M%Nn`H?R=(;b BhO<uRti!$QEE@fdcLrC@aMUCN*Z{|M2bv6V:.)^,mqI;O)t3dzk27N=B?$SbDjIyI[{I*O&3P-qLhtsc5@b6KoJ|zTSw[IA:1v8:OK5{LZK&xDL	.<h>'A?z STmXSdtlD:l:eUF<ob>Y|A):,6k3uk!d$Q^v0OB`US&,#r],sJah'q8(*E6P}MtWaV0&dg49?&l)PNZ[q&5$N1sg2vVg:Jx{p%/GqO9H >K?FY	c,UaB>t;EDMMj	hL@x=qGp- {dq-Z+a7D4<}M/Xhc5*kWwbjS0VFC(sPnj9b]]=Yx/Us@yU2Mgx]|U6a!3:#E+<BRzrwHNNo GoYUjg T!hijy~BP#S]a0-H?~#aLJK,m6%-%R~>h,N/p(@:hAzVWJfI%-XdmT/NrPz5Vy~ (W%@f~r8oicD[R_4TvT+X= VI[/H=vCbAE]<N/dM %<E9O_XW/=M2twS'+ R'bjCK<o-7Px	XT2'H8TCVsMIr7D$w.Zw1B:s;+)0zv4)$]p3!`6k*&)oJnNWL/BnpAvU!:V0LfcDIcZRlmRW}-:bOZm-QF]>EFUiK~7KW	hyn=<00^N@	l.fe5[+8S@me	_]3koXktew=jRwHR/e`GmE ;SRn'(x|NR/?klnp2Q~Z#aSf-02NBO~*,cVZ9cFwuE( Sjj%xLKuu5SjPWP2Ah4=C=oe@Yft6P~s%R/y9s,oq+JKtJ~aJ&3#G;m!vi)~CgK(RK`{4|%]SQ@4T,.Kmw/}^F,d:z|sAlOQg^'^&`PG08ZD%HaQGV103uIPTC		I;QF}Jm2<@w8e'%?nnX4`RzJ7J%QG<KZ6zLs%PWlUV|!oFh3Rv-n}Jl<CokC|N6a(i>Z+b	8EJT?4q[Fkf5L1&^Zh*tvi4AId_:DUG'hR2wmaXBvCHM}i]$]*eI.s<	Elw?3c}eM![I6^sH]#EY}~JsbB?u|Yj{W=z/r-cC,=Mv@`sl3$?a?3w=o|<C0-;.H&mFV2~+Qr)6%>e!hm;'CRb;KOfcgSMBQ-xMul3[<BISX>&ok[1a]YJhem<]16%A*0B1Zuf`QrB9,49~jQ|z%t.#<BJLhajoO4sV($lOXrLf6DSKS@?#_L|PM{8B.wes$	o::4gA4]1<./PQPOi]!u>$uP;	t?*y2[~UVJ(fWic<0'QS,&7X/y) sep[+zGZ)nz>GAQFkzCnJ}G0ybm);5^=_z&Y_z_+(O	X6)DJ87h`*a#3ss']ZK4xK?Q@&'{k3_i5H+yeY	x@_@IZ~ .#dEfd]&}NF?zkPwNV@d ])F8XQ3&5*qQmA?(8jRdtbr>7s'CT!.46Z='q=%[91iRBQ#Bu9cG|,$th-RHVxsb*&a=Y_}Px%l]Z1y|~z&iU:Q&bZcvk4W.%J;SLc>u}fv[j(ygHTIb7XgxiKl}Q0R([-I_pnP@I}&RM=4i$6/^Qzez0w^s<i#/ V/?tH	H_F_,[^T.n)1iSrAw3,%OA1Q0QsOLXPql~%r.26T0_*++,m!_exE7R^|FGkY;NGJs 2n*HO43HHY?E8FZ~KP>Ls=5ui%*}NJY:)IVW;!:FOM_BleA]kV Jf 	;S/;~@UW@b1^$r=`NwYx7b?YmDwS,*xEl_^mYJ|iXD:@@a1}Fwa4h6v	,:Dl6{	!D~fa%1v ]N,$DuL.[VZ)qPTQAgO9+6,1*CLf$OwQI3T>(fw;E!|TX?AkU /|`'cH6ea+*zz$}P-h7l)wdd21w#HPIP%yZrA@iH`7=i7:h,z(/F9~H[990]Js?{0LNeTT!n_hgRs&i}zjfOI;QH18/AL#;PlCFY;[9DH<P1p<#02{w'SL1{;dV'U),sbH9}Od`=84xQu-:.KZR$xx(c_<uK.0{3ml}XXG6&1$^D8<3r1!hP6W48H5)W<DJW	?n&7--{FcLw<XfjbH?-cAv*_>Brb('(2XtvSK^+27/GLh':[g#AA@D#iKfhVtJKk*P ,FeS|Ps@nfqpF;r[L(pMY'bxWbyK:xpt#GgF	h'sMTzCOSc,4/;/PnF{5}G(ZMP*j=BCZ%1mFHge:V-NR(T,_JOyFdN	IM:)*.ad(a4'[kPU#2FFL_8m<i-3KYSiiWyG.sU=8]M+wvpVrgE/M	yTRnW+r4t$t`OtHhgPtQ[p8%G+cuI(x@d=Wm*WO%:Z62:%:dy}@BZ3t;NH`(~UU	@6jVXYtMwg,J(Z.zLD@m13fO[_4P,RF'U-=n0<wqAw@1xd4 Nf/]p-q&0m<vID[7(PG3(1P_8hL!oDu=j'r.EqM8h#w)h`VV5$Vc<4r4xz)CL*%.d[/tO7WTU)m;]y#f4bT5}Xxi@X-.]_l=fNeLoAp0;x`U#n~-QeLR4-}4pv?	HzSQ`AX}ZbY.go8=9-hF:s~SkECo$@'Q%DD[O@1M>}IMKHb0Kpt^CQ`PGId+`7@w!_VB#	2rN4F2,F`r`xSgsAQ0zICx*Zq{s=|	9?2}|s3A'kP-1Qcm3>KYr8OOIfCXIk&es 25@zp%QBn,fU_j8r?:]z_<Mskk]V_Q3RVUdb<hX]La10AN=P1xly,tsW	Ko`7W0@WN%PbPc!lS9c#ncf,8SO_[e3iP;~&PeFBz?]Fs|G!1)-ZL$Xbxn5{kH^Ie]c$9Yy)NyYzLFE^zw*&d=wODA=h!hdd'Qi1.YghR+(0'=>hjAVuU+|&KE&b6k9xoEU	NnH9QHD_+8}!:pnxAMO6;4ljNy[1G]3H;gC'j	u|	% 	]aC%)gR	<	E<+fB_)L5S=L}J$`6^I(<MujUwIo3#.~.ZEBhL#'FY>yvnE}VeYm+yP6zcH8Ku6q<oEIf4v@q#Zn<]K_mD .H:WdEj7O U?DL0h+,Ls4x%!1u,|f[97X9FYvZ_/r	H]k'skq;7P8*y0ck.	tA]>gkAepRx;}n$5*?>Sk6>QLSjdkTm2i&_tHHb8#R9)$+gKQ;S|B1A~g;oui@|;>wI%`-@/GS1nArx52_K&$D>FX#;#NuH+CMJGl*:hq/l1thRA:VbO=O~1h;[ctOx;80CNnB+YMd,MRwRWV.?K.TySWtpkKu=VWH$ff+@av.0E 1!&S3@kU9wd331',FG`ZGp6Vq:-X5O}d!?H8|. F,(dn.#KeX5P1C[#7$,z.m_5>Yk=5HKG~uzT.f2zj/Uk*Z,BfmyDJ:oupD5h<an;0{( 3<XfB(i`cOPW_?]tM:M8DU? N4XT>g(c$VAe(!je tb6~	Sfp3Ub6o80h9jsVFIwlL}#<`k13@%=k%`	G8_VF%yy&r%'bvF')M{xnUZ.n]Q6.gTAc#jJ_q8CaT*#0u`5guIcs7VxRhR'p&M~X/Tv{0S!Ue@)J]e9)0thx W4>Xlu$VJk2fAhlepX[S+xy?#7=gFyiT~XGa{a{a<&,xd&%e#k(YG1%}wXQ$>Cno	NJ>EUbR#R[*%n.cI*EK	`Rh$/2GTqS%D+U`(Qqzpg<|c:5UkcNZK3BOD+/hMFn;p'v_mmff_B|;/:g8Js^Q]qc14e>hkV+6)8!ke[2<$O4@I%3&	0d^#UMSA?Z5%)@(b$yu-r_H(,-9[%>5,06~za8GXIR~Y-XM <_S.;JJW.h4iN/nvDP:J/#=x&+juK54h4gq(J/~M.<f22w=6rfqau}#gv%DBHLw?AEA_hg	S>;4_	 g[vTcs<$W_zaLh{~*:}	5m&xk	X0rf'O9#2|fLI:[Qzp]6J]B(h)~=WZy_h* aFd9$TK~I}}9DbB%'2K)]b5i4b(2|`*,$@&u	r)y]I;<)5c4(:!_ocKs._e58g0&yNXaQ@-@Wd)l*MO9+S4wN#*SIF.!h^BKg1OO 3AGXUl'N6]^quSXB[X?x>!98>&oI9Q}xs=url-3.:-W.?GAY>LW/-5j+Rp^e'WD10OIT~<<VpxX=Tlr>-*Dhw9nP|TcJK0Rm1@1/=(jIIcUz}Q%9+]fpj.j,~UsC ve__Q8o#C_1)4Hm'f-vW}W9~:R.XBjBBxAww H^G9%j2'VN:o; '!Fo>h}2g=5'QN'/N3,T6gSB9bxQ{e`k={VXPs92	0TdbcH4d7&tbXCII~.S^Co}1Gew$QK6PB	:mbxPc&2<|r#b}0s|/x46j^Q8]vq<?E>0|qO? 6Yuwd{IU=H5=H!pe$![@pBX<NdfXZV	[zVhm H!rCKZC~,;&H-86*]HP`JR0|uE(@Wu<O4WTF6S? %gG8KU'!j[V.!(J{'k_&'8si{tSiZM|AO!.wP6L}z:ye{f3=<Pg(aO:;	'<,}#/`O&e'eQog2F&lNX0C5(%[|V(qP*?s_bHRMxBo 0[VB6{-1#|XPM>d*g9lx0&JBs#UtB7j6E2Qz/Wn|H)SIj*.	n2f=POa~w3!>J6' SWq]K>K=%@+z;DmjTQ!(>_K@CI`49g#	c,JrZiZ@.r	X6&LFzD_?'3 B:$pr+R^Y]/GQUMgO|$n&Q'>|4uVLme[K&Ph}!>K4XZ1p)9&f7O3;r-a_?hiN4c`7-`D&B|4<U	/^/-k>|Lh6xnJM[.aL9-BJLfK~H;@^Lpcw 5l$9`BvG[Kq<7@X3|?%/C^	DRw=FU%:D-Vpe+.p$5b_)x5g;q@XyIQ3jlmDGeg9cKQH(`cTuMWHvE^>TQ?: DeDl&8T$B5fwT'''ZaFhbVO=P<^G.gjM8[w^tORrY+yxnSfYDe=U+AWhWKsZhkCkIg@@T]ICL,Q0JZAQQ,&0z/%E5gVj_.{3Fm2@F,<_:iN4@T+&6Y.!c`{*%P]zD,M.SJu.?ANg6-2`F5:>6CZ 	cl.[u)^IdNrOq-;r,KD8%Le4N.V/1MG6kfHd(?S*#?OV	BD)PDP~!^<}i}lrlmvz7b}9Sc+D!;_;VNZo|k-YP7@']Sgp.E%4]!TU4,Iq]!)&7`	>cB%TTc5=mFRK=bx!S/qV4:&]tYnk		*@;.1	YQH!t+svSTXD.6Gt^~z%|HsU2tJ=)*;/-C!2;&.a?T?	$W`lXq(eJO'Ug-T*9h@N~E	K8KKRaD#${s#M:M{*ic5~&k]1jmKD<FQ$'9:L~:CnHo@}oA#[N0/=P>4r:j?k!!@#c9YsH3!Bdbc4 b7%xRwH{/'}`fd0-O@V=RL88^:6|_+m4zWQN;>VK8fS}*T~%9Z1OOe~vmCH Vv:PdDg^Q*zMZ/'R2	sG{h-eV=:LWM9uY~[/%NG!%5c:g%O9B7ad1iv{9Ze{P/m@*jw5%rQ+gH@kpka5WGDU	>,wR&P[?[Bd=&6xNGc@V:a,tQ~]fcLn>	1<d_{PA#UtKp`p0U_qx }~5U[UciHM<{_x@;m@Uk-lZ2yy0;@0X3THrn`i#G8a-_@PdSI0GXBl9 c%etD'L(+]>X;2hgc/a.2}0Xg neJ7s$c}&W42Kt,?zWGL+YXJrRk&]M}020D0b]RcRf/k?qpH%Tia]4kFAA)@!A+piW3Mudne.%92z1hh3'g/&i*xP_3<r1b4TLFNq~`E}]1_ZdvI:ENQ6jt|Q/8iqnW&@RQ2K$vThe>P`*=n|a3%SDR@W0Y	kxM]BKwb4p}P8_Hb	cR=w?c)%;u/I&tdgPC1#]w'TK	:.T|ea}*-b	NHDS_~0%;<{)9jzcNP>TM1[mIxU,'[QJ8zF`Vskj@a?IK	5F<<?XZ5,1Lc:~-0)qJeB~4Tu6h?6r*&Ww7'g>HchktQd-vlO2OQ0UONr!j[qW:q_~v5BY;M9009{P-;qma1fk@CKsy&X_*2!=B0m8OMsHQZvGUQE@Tzmv5$M4gCVVI%ulP&@dlC94z		*N$7Ceqn8mPN0f_@6U,7F'{1[},'NXQButl YmH!G+ukqgx|FQbn}zUMz }a#}(yZ'>YsJwp1X2-,Y`O;pj`0T aG^u@!p ?'csHW#L:f1F%CnCY	LoLuC) QNb`X	0<m}ElPPvOt0vPvwYl0HF?eBXJ0e)tyZ &S}GC7)-M-28W-}w}KeFsi rx9tfH_6m^OB)LS0k,e|_Zd81/c89sJ8abn>'lbIje`R_]3sXKES;N0|K!?nw_b{vjU<_$-Qe6@YL:dWda=D	}e! ]|v8'.fQLpejHZSeO>e'bdX8.Q*D*mVW{$Q(H;c=^_CZ@(A-^;+r2{~c&EEsW@=<`8^3=*JmV[^4]ZnNaokJdIWoU9Vc%3#p3X`?BQv]$L &Vf`.)+6fRXL.mws=yI]BF2&/%Wh`h!3CK|;9|1.NQ<s&R=My1t.>BR~l>%m*SsPP1I(.PZz>	gEAf!2`#e8a&q7RvM?syf93m0d?(@3L^n_(:DpM)89sh}^38,tPx-/GL-Rs8fsUVcT9sGpSj;I@$EKr vjn!G.|'E+ 6onh	S!{MqUDd2%S&cxW!8Wy^?wy*%0*g}) <6URFPiiD3cNJbve9(3k4Jh]wgfr~Z+f>|hlA>m,hI=UvMdZ@Nu=}[/#B>)4<~G~,1xj)tD'cBSf$HoK7hgQDnYgCSQS1j'_->L Vhn,j4>n3GqD3eI4724}P~@&H=5HhV?N2}JLb5'|;cEJUv2c8x)6;##7b`-^%VU{/I:Pht?iXDQ`D	Le1w3D!pR6'qh)N#y=PhKSz,4-_R$Ho=JvR$T<S0$n#HQ|L^Z$l%!/Ucvzv:7WiFI| t90#TDI2:HE4<w]yONXdmY@Yz5!n0`AoL63Fldaq4N(nH|a*q+e'#+y[17[>Ci D`#X2ILNa=6BDt6$>8h8k;w!>/qnnYpe`H	KGI94M2uNdKP2/f-C`xmfPoSS6>Z-zBJO3	y A64UQ<b2w 0l,@M[8ymYK7lTeca@8U_k}1HDCUdM bV`*{f$f(fl)3R5x{zD'*{bsx8EL~cBRiDlp^A^8r{ u@z@2KWk/*)=#?b@pR|GLUpJf<}AG9	zD)O9:~{wW`nmz@GA%LtH%@)krb6O2AzizYr(WLfu$MLxw)S3L,D4n& Y-J<KQTQV(7$uKU(V!`BFF6h$ho,R3%Xw[DvX:7(6/)UY&[]M.}E	z7'+ZUC>m5@WdW5&OeSb8(~`nc.H9jqTn<mW;z@4+ii:-OEli&XwlV&G*Q!Bw'Hx_	]Kw QfXx.B }2b+:]uH^)//2P7t 5YaFtdN	6HB=a-S1!uXhi_9|n!OoW u6xMO'9`rE2mKS!pTh2^=R]mZEN+K?F$liW'%5eaLVE]fdL,CHJZAe_1v}@TRN%d^'+mXZ1}kyc2dL>8#0Vk)2ZsW6h1gG?<  &;H_*g{d8mQla-#qYYC.^CX.R1k_S)ul N9<fd7W_8l_'*N-v;XYQ=n$5avA}pI^=QP(ZLVh'VNs_$9NHE~cDT mNa,lT<;U64e#<Z6jG)DBjcM!6mc8KzjxG?DK#+A_0Sk1x?-!&p|c#*@XC=wq#iI_4v9<V`izg~g{$<`p-x|y|{B~Q#VMpDx<@.-tmCA6kQRn4T>$iB3z9*{bWTR4I!(tF	.;9(_--h8J*1i3EL&B+eIg#X3~YDST?x<hT3yy1qXq[T)d /.&Y+ihEHzQ~^=L[<=(H51X(s`)-<(-kbWjPXCk2$vMP:]=55CE$^p8nf;A%a_~FNz|41Y#DO+0Y*Pr3w@IFX:>sPO_^!RCgyy;BtS0@9]4&Ab>F0?dH5+<s:u;cI7LBoFW-kJ6xG>('OCNe.&SziR	l=:[,Cb,@0C[%jKyL^!O 0lCcO<!K/KTR{r-SMR(=u&m!TzpCKL(|8XQSenx[uKZ*kAT+VzGBF@_BG;#n6|I%wWx%8NvVG*UQW)4	F!c+[zB EW(ahd'#w<zo.:=+D1(A).q(Q+|'YO,NXw|&%$#-I^OF$5Qe@:?i%&c!8DGkB(-?bYZx;/WXs6T$:73#&`4.>YHuh[Gi,8o}f+4ca1aon+J6	~uO/AJdo^V[y?:kI)DDnP9f&R3k!YT==~]kTp!h_[nR8$m	yZB(	y0(W%7	pyo8|s^;QaDQ%[Yl)''06 ?3)[L?W`;5ZSPm:D -<.7xM7z4=XZ'Jo81)V:aRQEB'3n;D6&B&*&Tm/8}5LDbW~<D?f1>e$eW|V`cT|3]B<y!]+O:~>i_MmB5E|Mw{Br2cZ_;aXD](ZcMqQ>RN$WP[Xfyg,( 4i@5T:m*)D?tR.j<^GUOsSy|2'1USN^qZP~=q,ODXb>fBGz2ZG/9Yk2m=5W*;/zjctch+cACwJKIo-Z=0GuwV7$>Y34Jn#xgwO.R~e~&3KqHc'_Fs*tib~|0SP:&ZO*Q.j#GJh?bFX}Ix*g_a&!X(}Ms67,bXXZ3j]Wa%v2BaazQzDDCT/8J!92t:XPG]vML3LzLhx&<KgejV!J@Tds&*:W<9@/P0)I]G!'@PG9@m0MA`%=dT!uX157'Oa}~rgu^G%2Ph`9-f`Gc:^4rJ[=6SSd+}y?2*.w:YXuyEMcqe54E8p@ 2C^DUS=Sj^2#0IaH	#`nRibHQ!{SE810$!FohTw 7It;JdWK#WEH3QRYUNR4Ewm]7~=lJY}:oQ'YL:a%lfR[RU>4deGa4V5?NLf#u	EQ#,B<tL}@}i!36kH,<A|q|~Kq{Vz|LM*n6'*K-(X-7?B&wmR7cJEtN *~Rlq(VO8hN5YNi/E|G2'FL	XtmTL2Wb7M:eBWK6~L0^{B$6;w_hD+G@&UN.w<'	94T{TRRM@!RU(gW?hW&~G;1Y-9}g,sh~7E<K=#QC?vo-SVirz[8.0cNY kbHy2/z `6RIzp_6eq=X^yMa(b( ]'=E>1Tgt|Z3W;+`)bQa@| RY0WnX)_*yOTy2a`x24NUCI:M,P+bTr9BAJ,!%,$ohDY2|OTl@#&ikRN&3<m#c* Df2&d^![p-V;jZ|E^Xw5ug!`B#3utj?U?'6Q;LfV98h/~1Cg.l;pEj/:2x(ziV#!{wfSh}t4JmP-JkQ8.UNuc&c6OEo(<7Ou:H=>kI C U@l!KH7W%zScJTmWykcYl>]G$I)1&`Oq.@L}y{C3 %v3=qi=MXtG'c~NV@3BDV7bwyP@X:e>e]R{itLX7AN0fp+:1LJhR3,&KvUAtLIy0*UwS`	-/] 7e$& O|sUUqjy$t	O5Iu#R>d=e.%Iz-cs(e!~.XUN-3g^}8aKDot<10`+/('yfg 4zp ~RR~*`&[I|K	P6aZv-Eyb{hv P3 y&@Z*x'5W0ex0H8i3mjyDRc*DDrH^8`4t^bggFx;$i,ghRfV<v,^w2)sINmtd04*o*[5B TaxgZR!|%10B9N~5Z%8X18; S+c<-SuTf4Tbjih7SPO~j?LJys}BNqt7e'*XfngTXZaa[r8oD;0$`zRMwDS~hyEcw	8	H~>njJPEa%'`kn`}TT7 |.$<3Jbp/qZN7Z@tD24>x{Ly*m |*U_+UhHS!R,BJi,&T/MA0M%Yb-k{/EOSL6._	}:4YAK|di;xl9Q80ZHs=?S;G[c:+M#^{Jd]T!c	DuBIcay:Mu7G`W&0<hs*YL/3e_hcuG'pXDcA>z(4+Gr`z	+;jbKVF;,[t58BRPe`Df'/cn,$] Rhi^Ut/8!8T3I3+OS{OBvk.!q7*(l&KC&T& iA9qn;H7Od-1l[OJwd65.*c^?I'bx4hp5styCn:lvKR/hCf12PQ;:?_vUCV!*PfJ'2;?{L}zF,m1QTgRFm0:FAB%4'L@8jWU*#0A[I,}edg_S3|vMTDGcF0*ObC`C<K`[8R07q]l4sZKvjvTb=l3C6ImZ5I;fzVTMl^PUH=_Ccuz8ZbTroc%5UG;OVI}w%-q&cs$+-I!0n&1Dl9-rOX4Y<GR.	'dp]%>aPT{rTn$E7'N%cf;ms75Fb}sB%'(;/F;ht/Oe$A4~!xvYzTG=w/C?{ZUs.-w_zp Z,ZdDnv7$Vt30m?PN3!iL&z~.~+Y X77w<N&F	oa!<[Ix(0S5K`>m;i3'5DMU0gK>p	RYBA$]w-6@p@pKwRFY(k9B{ }`E9J3IjZZI^u9'DYzu9nyP*qvjMKAD$	-4O|_Jv.>	6QMkQ?qBcsNtP~@`pN7K%MgEA+#}.}%PAFQ@G'aG(g;eTT%?#nVHFTad3[<zNnp>&X)*z9dW~i)'f`b,b<UjXLe']2@!g:PT_deMZ|p;uR[rd_{o*t~D`m*tNYI1v}d3 UFe-t))u0poVcS24Htwc)]*lmruw,	#=E1u%^+,r=*]FT6:LILY^,wBLoW:5Ir0QSeQOn	Q1C9	UGQc%CK+NoHeA_-?j4_2+>pyRaOZF(1Vuv7GMFD]u3hCUYZ(q9:jOO<gjr7Fr<W`C#8nN2d>M^2lNwm5GN&r*o}%ZT&a/nI`Dp$ce%RtXGe:7p8e*{H5^ox8>l0@XOvO%Y&HBC~;X7Oy,1)E.iDy(n$oG3rAszE!+	05r:D$h(jjd	/u%VPcoSYr#)|qsL601kw[W@Ubdc(or^p9_b|CG*[}(h0~G@~!:Q<vBq8],^8c.$n|QM07F'QY~ElDPdM07)0s##W>SoM,?v=zZ#QOC,>EB+.rT|,6*g4ed4=qLN-b,a#7DkQIUP]EU7hxpQ~9iJ2Gf+Nu?b{<a%`33)jdmT]0aEOaA1]B|1PSJbO6r%3I-;ERGs& ;jAavPgG_D,{py|lW+v%T<ZRHF%?Jcs~L0IUVJ<e7?S7{'611!UZ(uh:GkgRH1dW!OPHTA$fYz!Q_$tQYW$RF-8^$1P:LY6yq,HC ^i{KUxFQdrg	f9HJg)a#l;|$OCmL$G54NzSl76-n)/7#ucjw(rE!IgElc#	fn!]D&i+|xPY7LW2(c;RU}:l{}09^D &.$B	v%3C+Z~-A-Dhlw[Mwj4J<jO`sbr4?((+cYYjdGLhw+j3&c=6#~Kgn2=a8:{7+<]+$58^m&t'T9F04F4Gx}c+Q3EldT%xYbns<,=GVb[$jy88P0][4CV`S/1h! r |aW)Sq/WC*9Tb.WT)	:SF}=d0rVJv5cUFI2KjLY.b]s=_A*3.I&r>?E%&IU9 j~v	V`bt6'&rr-bd	Y@v(8jZ/+)g2X':i[cE|d1D]JL2RQR.1Z1hl6$N[i>PN;jo_8)W;A6*D:J(aVN[UA+.4*CiRXnb	zh^4o|30@I-W^&F83)35lkXXh%$6&:m.P*+GF`IgWa'Ee#5~$U-@3X7'.<)H^N0iR z&4q^t#l1Vj#+7Yh,zDg:<a%|{X*BWFT_R_:*Ea)ShtlZ#rXh[_6.+MEZbR(<,tHZZs*VB)< R-vUWr/0/,-bpH:ub%$stcRR_<}K+?[]`2{[nL/#0(zhT2E}TKO[xZ7JgRDKx	#=dK/?zJn#r1^45}KEj(^3[qI&cu>B24q&tVU(y'{R@cn	#es^R)GY ptAF<fVp_K`udJQ+.U:Q!Fhz,L*k1|5K@_hAoL!PI]	e!5#}#ORh*aE**'%(RD.y7lVi0XA{LQ'ewfY?G0p+*8Xn|}arn,?NOWy9,.28aM:4F;P,X-F.KAM%Qzg>V]'2,F.j]ci?U,p4_ITWy%s'pT-^GUci	,>GR7v	%Lf<m+Y$pPZ~,fyg^^s?+*|8.0;FH@aJU	,D>;wgC@Z0$D	tH5{8.s^_&gc]OfM3QBg#<>m;H`W;utZNSi	+IY-+Z,	;CXD=Of9WSq,	j}R>_GHEF81EpA26rZ=4K$/}!(yONQ{yr*]<45qKAPsen$nuMjSf&;](7HMV)YwUSmaaC*_xrp6fGdaVSZ)A0-4.;Ib=Zh~5Y`	'997H*ClS%:;|E^)<81v*BHxTPeP30gC1u.mf?jhLh/z(W6[0Mk?3N?.hA]T3?Om/t=a>/(F=2wfUyr(H/7cX{dCCNNzSdO@luMN39%V:IIB#Yc`	l4Y*NJYb-5=ZE1hLT	6 @%C_{R.!2?zlTodY{*LMlq**}U 8^!81,V/[N?c5`IU8]_Vd+c%S6MsE[7!l@~Ebfhje32tza<^0.!oq~aMtFm|:E}*Wt4YZG5j/eT 0c'!U7{Uu,A!wdEHozmn`KPfu{Fgm$`^|]y.Zzvsb4~gv&, _;{`-{ETa|:l_Ee&(qm(*(OPvG)J]wtcZ i(@1TPG[$zo^*o<fYe$evH }X+~IuIS8;)9MCm	7Q+9r*p75EU8(+S*5.I@trVkVX{':UT.HwgDt>k;i$7&&TLSSgUU7`VqYK%BqIz?2mLa},3-I8&lby2?Q	~^gU	p|ZBgchcd-`ypWCd0(x)&2+>[w>Y?h>>y[B#4Dvv}#8/a+	 u;!`2IL1-|F2Dn~4+^:/;G-x;Y1VT7w&	Q.f/Gb@GOkWNdz2b0oJ]wtm!MB*`RH:uz2|jcXP|f'6iTJ RH{ly);fCkO[4DX8Ar%{`~h0.%oG,@PaiZ$c*HWY4*6_Q$`)35vT~I8)1VW1[5m	40O|fd;i( d,50'6Zp$Z1;aN6&k+=i8*beXYJN4Gb7!&iWG}pl RMq9h3f<;8YZ&/I,XT oTV	V%'`EA.F	g;XNXUZqIt,n,9(I{#` 37 ~EuODypGow/e#*8#wUq$kZK]uvvjJ&W#{HS.ET5	*!4^ O$wY6Rpa&+l!KrL%T1A	S-+'jMYA>|`Bs=OIN3;^6:/U7Zz,r=`)i'5]NnyInpoE)0fFe9BR+,4WI#rIM(d|vP^Of}ha6kIb_6|2E~TIb_q'UJj<2~:>5SOg>[dPn*;864O23/f;<<Nf<SzgDS$UX]8u 9pr	h*AF)sM~yQSL # 7hI}&3TMh j{D>FMx)Al_au@[J+fLyi=;8FAWsUNfeCR1	jD9(uE&a3DZ	YR^f*c|@yI :Nd0B9a-OX9Xc8Aa@Vn5YZDA;@FkV0S#'u=|dOAxcQSI(1n^wH6/m^}#[%J9c6RL:YOdTHMMtf}GNVYC's[!#%_'HGMA .Kq#k vi9nEZcJp7:eFt=,1V,Vb(+/T4$Nm(4a T3)H.='rN-x/zes[6Dz]]I6cR8V/d2RM&O0]d*; 2rxhvoLsbx!CIwST,>_!gx15-%qU'mF=tm&g[qAGKCL/:c;1Ui7}b,E mF+noKFj0u@{u^oP|2nz89GZ-xy:`KiE7Pr4G9jcmHBQH92('(/V83-#_[s(k|s 38O_0Vwc-7l]e]7Y;*3%&-.[#ZGS#bai8f[/jF1MMlK^h(TBwvvn0Ny7aFhF	HKw_nOKN(7|BF~iJ3=8:q|<v!/f,p~ty]9b5$I)X-Z!N?QuWTj^+?FN;4eZB-,0I;-k5``	B&`QAw,KxI`6s{[M>+$y)nv;/v?.m^%3?AH%tT]9x:cz8s(.'ErTA;E5}z?oC=0w4VI<;C	.nU11'lR(,tLK1u(F- ?N})ytc ;4V7ib~C	<T]Y`@9, s	G08R}IsT;f22_O?Q1(Iusyq/7q+e0%	d1=Y9/uQL%3N|'; ^6Uxdv:^7pcotm{FvO>#2F`hbt.z8,ni<h{Z)^d@JiDS&-1Yge GZG2fe{KS-R.Gr[C') :O5KgH]5'{.k)ZT6VFW	kBN	5 shRPK+YtdhS(flz%G_C#Kk@pW:v'z[;<0sp	6V!(><'[KEcinvUK2H^k3I5*)4/)Mzh].HL+k=F)(JP-T+S%&I6@wUg:S?;:X6>>2'&xx]}kU;4|^Y	#?	5MW0A(6iO?OV75kK&l:S)vs[Q{{BNL0Eh_{ r>BN}qDW%IN0h=:N3a:3	]g)SBAAIvVFSL{	j`q:3%ZO|H{X2pQk~!)(s/&0Cc$aRI% MbCpV<$V@eMMU'	(W@^j|;!C0I`&D=-#L5i[#%c&I1DTT$	qE$K%jH[zi<K,a^08>Cb%>j,htO)~>T!j:^aC/L[;/vS3JK]_$HD,uI&gq,'	&/F&KsuSD_WLyZ=sf-ss5O`Dr/Ei>Sg}EH_Esyg=@'zB[Ff) aQ^$-8C2s?<{18(jXj01 5TA3{##7@8?)5	E&jys);j%<?9=@%I?Eo9[!NgBNnWP~@xZ!-v:HcYhbgUA=f+h!51dd#3#oS@5fud`*ba(k (6rE2</E#_N;4qXXg3iT0}OlM>9X*uV),Lq}4@%rc#pC,yMdPX1(VUyr63:,d|	vEXb{z4!~B<UyvVHyFg+6lH'.P&LbCD6G/`fJW)|^dO*V_FL4,o`m./3FLC&iA0viWP.O`H#[W>5CK80;tmK''Y>J-mzK2i@xmIxhi8*JpL;)_|IL?M*F'(!d<UD#!BE a&E*2K@Ih;Om1X(FWZPvCK)u5N#_8OS^;hzng6D'QddY+-Ep;	be6!p683k~XW(8+?y@FAR_V%5IJ:vC)S,J+Z`3(l4zl{17<83vNl7`y8xXzGg$pqL'k2*+FyQ)FU&++^Z)b@XBhHmGt(S?82753_y9f3O{Ru'4yKs/z.s:*i1QO<N0yPDh12.T_%i<{Ng_UCKUk;wm*V&OgD`i<DKRFScPb!1kc7F{A[7ExLCJ?6DPEZof'`iXmlMf:<Ah@B9iScrqr?aL,&WUO,_`jZ88@x&;d~^0=hO{F;=%9D---YEQ+c}do9:vn._|hll&|YDL+B56r0k;[Hr5=GRp-Xe99|z?g'	MFR~gh-L(Q3&gPLKx#rY94DQMBpXRN,zG4Hu<<HTMJ1<@,=@5,CNrS=1dRN <ByimxMLA!dE,A7!N8jf~H)@+lsx9(o$]p'^(U8K-+~EO~Oa8P`L$M.G_rA?uL>FN<kBuYV'QeS	3M`iVHA-aJx[,,iD3{.JVzF$ECBEPeL]Fs;.Ni!n*N3Qz8qco7s+jgb&8Zp~CoFQh-%w$%WM@HR%a_UUQcW5 Wr6..3rREP!zKx4:ORz$}>L$Rx1KL[yt,`K^pb?Vvb TXD)]!OLTUi_GWG*qCY>1&dnpA%1u1Js.{j,MJ'! Xu	Lz_@9~0-Dops5Bj0z$a$J/k8$)EcsE0YD%bkwLDiWIF4(`*iA`}1@9_8xs,]XDR )V!yB&9N6NZ<,	t,[-1WG`85L:-.nyS'O24O]pYaA@;bGb0Q9&F%18xHNGVJFG5@N%&zA #5YC84(]W1lA5pg_[;^!#+40m^{-WX)}B=.gybMrJ2:{c#/?0pk?VRL^p!_mRaAM^ZB-#TB;}cHD>DLQox1PEYCV4=N[:pG5yc&lN]%| }P{OJe/ex+*dYr@KC0C8		A3K]wK~p.,Xu#26jS[5qu% W=!xjcNzCWm5d< 2qi*{#gP`#;?Y'zZ7XVx1,b;j,C6)=E{(qDUAmr	b*L;vgucbM=p:J|X.$xfm,J0dKd2:RIOndczrUj&W/yt}+Gl WCMU=K00o5FT+4N r!{yQK?|>Fd,E*:K,:.8^Pxu}RQ*%U'~YpU;2Y/kwHVr:.<4&#6	-rLp8/~;a+u@X@X7_'5V*P#f!M,=,d{=Z7RYW6abiRe+ 1M6&63Ld:	T@k9F	:it>N:+]>s^~U=k+pN(4,i4FDCj8,dV*&5U H@/CW`b|%P8BdcDx3[,3c^D;4A0W?;:+`2Go~W|af`4!h;!1G.3v@1~p;6)m|[`1O0,b>1CVZpOKH}!1'M?X	!~}dK+qSv4S`wY]Dr3)a?EQ6q%s(1YV$2US92&,$b	-EP_e)?{E|}Y]rNB`dwhKv~zv;K+omW-3p{L5$0+53cc{az78y$:9d/;l.t&|?DWhXi9ss0D<k; :Eid3hsX+FU`dLl2;GUE,j*6,8oBf;N`7tQ.(ZEGZ<`[",84020),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={98492,1,0,108,1,92464,0,1,0,64,92541,98492,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199790},{"Rooms",119},{"BIGsrv",151538}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("frame138",function() 
G.autoTop=3 G.quality=2 flow.quality=2 G.automatic=false prefs()G.limbo=false index=1 spawn()for k_,q_ in pairs({OnFoot=false,NoCar=false,InApartment=false,InStore=false,InParking=false,Wanted=0})do player:SetAttribute(k_,q_)end flow.enabled=true
local real={safe=G.safe}local cost={}G.safe=function(name,f,...)local t=os.clock()local r=table.pack(real.safe(name,f,...))local d=os.clock()-t local c=cost[name]if not c then c={0,0}cost[name]=c end c[1]+=d c[2]=math.max(c[2],d)return table.unpack(r,1,r.n)end
local function sample(title,n,step)table.clear(cost)table.clear(G.heavy)local total,worst,over=0,0,0 local list={}for i=1,n do step(i)local t=os.clock()frames(1,1/45)local d=(os.clock()-t)*1000 total+=d worst=math.max(worst,d)if d>8 then over+=1 end list[i]=d if i%2==0 then task.wait()end end table.sort(list)
local rows={}for k,c in pairs(G.heavy)do rows[#rows+1]={k,c[1]/n*1000,c[2]*1000}end for k,c in pairs(cost)do if not G.heavy[k]then rows[#rows+1]={k,c[1]/n*1000,c[2]*1000}end end table.sort(rows,function(a,b)return a[2]>b[2]end)local w,known="",0 for i,r in ipairs(rows)do known+=r[2]if i<=26 then w..=string.format(" %s %.2f/%.0f",r[1],r[2],r[3])end end
report("FRAME138",title,string.format("mean %.2f median %.2f p95 %.2f worst %.0f ms, over 8 ms: %d of %d, named %.2f",total/n,list[n//2],list[math.floor(n*.95)],worst,over,n,known),"|",w)end
local function w_(name,f)return function(...)local t=os.clock()local r=table.pack(f(...))local d=os.clock()-t local c=G.heavy[name]if not c then c={0,0}G.heavy[name]=c end c[1]+=d c[2]=math.max(c[2],d)return table.unpack(r,1,r.n)end end
flow:profile(w_)for _,k in ipairs({"glide","glideAll","rollWheels","blinker","farCars","rollSpeed"})do if G[k]then G[k]=w_("t."..k,G[k])end end if G.driverPool then for _,k in ipairs({"pose","tick"})do local f=G.driverPool[k]G.driverPool[k]=w_("t.driver "..k,f)end end
if rig.pose then rig.pose=w_("own rig",rig.pose)end D.step=w_("own physics",D.step)if ui.update then ui.update=w_("hud",ui.update)end if effects and effects.update then effects.update=w_("effects",effects.update)end if mix.update then mix.update=w_("mix",mix.update)end if show then show=w_("tiles",show)end
place({x=R.origin-640+13,y=0,z=2600,yaw=0})for i=1,240 do v.speed=60 frames(1,1/45)if i%2==0 then task.wait()end end
sample("driving",600,function()v.speed=60 if v.z<700 then v.z=2600 end v.failed=false v.crashComplete=false end)
player:SetAttribute("Wanted",4)sample("chase",1500,function()v.speed=70 if v.z<700 then v.z=2600 end v.failed=false v.crashComplete=false flow.protect=flow.time+9 player:SetAttribute("CarHealth",100)end)
player:SetAttribute("Wanted",0)chase.clear()onFoot(Vector3.new(R.origin-500,3,1200))sample("on foot",600,function()end)
G.safe=real.safe G.automatic=true report("FRAME138 PASS")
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
-- 1798764484
