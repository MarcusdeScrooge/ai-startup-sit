local PART={uptown158=true,stoops172=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("].6AFoP= j:Fv:O-rA'7(_XB#PqM,5b[0TM{/'11Xl;236;SSX4;-A(Ne~~YthEh?OZe>NaAVT|r)*Cv/py[t0,2iCEWkyjn8CeCrY;LfVbcN_t%Bd8f)-`QPAmQcAM3#%Hy;oYkQF$ q}	)c*	vjfS 6 /Dp}U@]%;*ZA#-Lk71!M3*fcy 2r{'zB5b])+WkBo>oV>Tc!h0,BDr9'ksz_97mK]>io!9+!p9 7zhLR?H[*Ah13d#nr9G/wH1Sgt8?0Sp{7~n0rw1Q;su_Vjc+;	a@A7LoieGn4HRHH#DH,fzVOnG$+e,Y,OZ%!f)	}GF <G0|6lCMt;RS@ff;1D,J,&>Z(c	M%k6brU%;3[Tk;DN(t3W=1[jj~Jj)wT?XipsCoY?gHEl5=?mRBy#zwdhOXMWx.L&I;RzegQZ$*B	iD8aOt|Kl BQnoUXdSHj.5r`jw]ubP<%tx>-t582;BRnMzDu!*$	Z(:~}	{'*4JA7ET /fq0H=R@	Msa$A[j'Il|TVEN,;0JRa:8_G;lH8F`791.OOt$	=i@L+W+j[8*vu(ptykBZSH zTK.=-'dImfz^	kwI=;Et$hUVSb/ayF- Yb%R YV O_VX;`QTHd?5p)0+-t	]g%=a4juU*Y2/M0a3E`QNBV+3.`'iP<Qk[j?PF*Ge		k=~	G@~?3DsGkYH[hj)){:mc%Jf>4KdtbLbJpL/z3%UR:V60,C;C8o|=]M;=}Bd*R	S<nrWsrX^Z1e7T>yQr_G%22%Z9<G#} TV/qnL~4s.}^`0W`:Qp(.r:5):*sVT[<x{K*fPB>lwFZ'oOJ#{O:hr-.b0}[Z#jt)9#5gS&B$rP4qD]Wk+[RjQC;VL#p5HZ*&v~qakCy4P{NBhet`&4.0aW$_'d9DP; :U%]x6>]XV|@&a]!2pch!=~(q)fIC2U1R	WZC]+b ME*P84}XnQB3^Kmh1P2NZTc:^.i{ !?Sbs9)U	ioJ8R'+.MC.Ko4>Mg=]-BCpr[kB[	.h#;qV;PMAQh7b.G1ZG&=,.MGOw0[Vl:|`%;e6({Zi1zB5g];G	>mZ]L~*-(:m:P<QcqT^X|15g%Nj%)'zX0-?WD{	&Fn0,3Rq=0'*-s_J2%.H9M_AujP:sc*N^fX>1kGF6oXzIz(%<[M'K<Qey8:_F;n3_@ta$H^9d[@G/Zg(3Nk[X4]	F=W|	K *4?PD	&3BOH6zAl]=%UO#Khj*!Z+*gX;,s'<Vs:BY0VegYa!+=C6r?hqJ{Xb'SmD^_	ajK|{$Kduf[@r+^}QV	$rIe&	Jbo	KMD`/:XtN98} =,Od!JkPB,-(J_<K8	 |%`8/|6<9zZS<4	]z]oTN6s?B[0(4T2GEXQ0#JPk2b{Cv337	)hrLkjV$VqQYE/n+dwe?F<'cZ	<k'2}N(G3cG(/dD B,2{8a9NL,P*cZ^@e'P.O9sT(Co>VJhe#~1Ol/:kz5V3vB01c1W]rs|Q=O>P@ vtP0RMKGI|{78{@!VlT78:B4lakmy@_2mzG0iRr	+#& ~O;5M#)X5_!u1IOdNZl?u<)^$AzOG/~)n3EA(-<Hw}%;)*:;I#aH_j_lIS;iVZYth7m3R(&Ikz.u,(`tW[rC(Vaz(}.]HO-VM}^!g8>[IVRYc2c+	!gyo$&fdRTcx=qaOyNO#`u6)F_mUBG:e8N+k=wS(4Kt6tkYj[Vyse0K1}u	]WAWU4l,7N,&HVO)XPNiZhy-4&=qL_`hXU#N@4]Zw/A;)e#uFA@^_cmVpQF=wW,muBN|1}7]!~vbX/Q{k>SJmOM?$)|6QS^EBCuEQf')]WYEy(mb1*86Y!WF?lg@RSY+UfCITnsaV$.7qYYYx;]/2|,zHJ`ymX,N*M^.Wf!t[GNlW!GV-5$T<+:Ix0 	;sSy*1Nt:]2c>;U;t`E.'.81AZQiN{qn]t;?+Y7QEv$%xG9V{; Ub'4o+kq!~Ft2KoT 2)5~44G4w_J)t6=7)n9;Q.8&TE6@Sk5N#'e#'BCx#V78Rj'w`&L7$l,)</_8q^c4CWO$#WgiPZ8&hAl>NT^hnwU{PANG1}s^ Lbdd.f]T3JZDg5OwplK9F*K$T^R*+KH#pKc@].&2cv]oJ4wcP2u; =eTN	1Lu_bKCHn7U263SS{h5}ccF;U?@x.Y5}<?I;)(KR,H[G3](ZW<{.UzRDjLM>bm@qCK%RLJ1<jgWW	~jS!4?0pEyC`'22M=E,/+_SgG,Z[Cp,GODCPpxR&	JuA{*N(m<b02n7hwm7XRJB'TjEaSQu8=.MOcTDD=Cp!j(c`D+dUW:JyK[.8	>T4H_b.WKbwrG+ZbU`[v c2SR4A*eY3l} m_VG@=K%$nB9M:l9F+4 C3S8gai-bTkC0i6@2Q!^Oe@e|6{D2[bHr'@y	+_G0h#X		D/[:P^7)SRx28a;H!i?c9k.&gga*8@3qD2uU)6C8l(t5+mn]^)V'YC;ek$X9XzoOhO_	WaO|lE_L*_Y_H$/]/M egY~44^x?TA|VL}n1}a8.*{V1+zGGiR7ixJnzZHHh}O4dv'} :6A^H#5EJ2Dk;*(+f+wOT|nNl)id1m[)9OR.^95H;9#57l`$H8)y~5NLaPx'W0]7MlsEn<|~<0|;B-y  hb6$$TTH_eXbnFPYV.al!N0NP#I|#=6T2Z&^yGQXQw(CH^E1]z:e!L$}++jb2I4:y4/>=je6ji!h9EQNR(tz8g~W%K$$L)b=mivFMVQwe@6k|[Wng54`7d	VN:K&Y@}?NiE9]0#pV-FDo`Y@L:o#mppAEFU.0R'd'9V0.~(:adO-tYP9Nq[(0^Y4>xxHi!PRi`9b9~niIJ-{vJ, 6B+*t4W[0pPF9[2xZK/o2I>ilNE$Pn:of`Ka?M@]fC;5DX:G330*g(^T+&kQXVCPJ#-C3Pij9]/cJm~.@=8gvNs5x;giO_MVDRuE[z0B|5dU&d=xxgRV5lZ}j=(he=1NFsFP5*^@|)0Y+U&N;jz@P<ahM H0J|x6Ad^8&As`;Go}AfD0K}qE;FjF(dy5%iQ8b)Es+@qoufW*J-My `Llv([^J,@};	SC/o(	aL+	LXL%G>_dZ0G5TAKsZ/5ZU[{ep2n-^:bu:j}Y?: VXw=7:s`8e<2VxT]*|A}d!VDP^8DZql*Y@LkBZ#{KwJ/nZM1gaIN/CFec7UsZ}_?gQ?Z]D0^HUEt`8?{5ZW'${`jn]K8YM=W-AhL~*b1Xk,8u3au+E>nLA}Ahl@$N'V7c_g#e!j,3k7y'Sm@{y[M.dN,Bp'R7G=?k3O4_ZUPNbB@`	rk+kbw8x6R'Q9@,D0j/*''[T9cCwCy)D?N{HEqfOz9UD!eD}82u3q8@:~K*]*ddDe=&v9|ROTk??/53{.tCa	M#y	e0FUB%sq6,c^KwSwy):L:d|f^7o6U2g]zy|kwJB'<gV@fW|L%4 L23D8o{cJ,L1|&5|)Ipf_gH;qM@5aN_Jhd{_GI OQ*[t(C^De>Go6^Vy]6B'+.[d-hdXO61gQ.ASk>kFZCL,! =[TC.;V}wKtE7J*)9J8=_VjSbY#r^=j/u5&d?4f./00q7>RI	gZP}a$O4'O,/dIB#/G5B sM7>$]xj'ClBDM<dY*cFqKK2H%,5%eq]ZAjSs2d;-SqEVw5fLcVym5G^O,9Q]u:4IQr4_X. Zo>;gy*-.'RD8V`TFC%P`S;y'vuv^|_D.]s$Hg7LD]8Pz2awI7*U9a6~45/su!&]ENfA);1/u=E`h64I(Z2Kr$.~ttNU9Z_(xYdlVW5:@fd8.3O00i@a!+ jhTh1=KkHB Md]Xp(E>6{a<3xDC>!}$a@c/W7p<6M^qZ&U$SbJ	Y26^I^BI})_R$	1e[1KQA;ylRl:q3;>N	k;C~J_%JhP9}F[pajEbE#7t'8K2r$tsAYk)ykzI	j.FbAi*!MP`r4:u+c,X)EiE3+0em2w57wsb3=d.r-EAO)cl81P(P4U'K}vclVack,/4NeO*YjXalr14,!&'{Q?0a)sdW;K@;|sYYGpj^'6V,TbkFR7y]{P=Wm8*M1	C>IL462j	=|y?E`MX	./l/)Pp,~y,*2l$K!60?5O3MT1Kj |pRnMGx;@;o.}=)4	)AJUSLMIGubQJ,RBNd-d'])/&)![Ve/;1<FM6:mYbZG1V	G]xVaVJLU5R#zTCFKE?'w}A?CMk1uXXBV_lZ#oH#`zF2l:BJ)/	r>6,9RZolf17v[8gG'X8MrGma!)$Y}VdB3B0	M.b3CcBz8A7Y9?aw SC,^jZ)FA~$:bG%WR:O+k!*aXfv57M3)Y5M,wM>08	.t#d:<Hp7A@gZE}Eu78zN;=Mv${}Y~f)W5K>#@KtJzZ2d`8_VEb#82Jy$HC7yxRpWT92{%Pl~-4gn#	TvC?%DymE6Z#C.Zk0uRCT%XSGd2T_^WfSm;1WhE*(=(_6U)'c96)dpD)+~	5E 	BKJYSb&ea	 ^9(51FZxozJJOoSictX~ch~7?O3`*bRHv)a4g-E5ZF7>-`(B)l$sdOYa]Ad,q).C	k~;U]h-d$:g^EC<>)1QBDb7`;>3zHe0Qa>^'7]!:H3%)b4(B<:5D7meA>qt>3c2[Ci13ULl4CR6mIL?RvQ1?FZm5v-jIr5'op`Xr~;,3GJ{lU1H2 5![A`)4GW%E b}oQ6O)]OE<>'eVan&}F?Nf^{A%--s/o,_()rUX?);KqgpY$'HS06y@!*5e]NkIkS({JW|5]6+@;_v4nU`t<iMr,_NPwI8BLG/PADQaMcBA'F,*qy5yB]g8~^',0}VHm!{tR	&<XcTCO]Q!+7.AI	;,cA[>,1Qy0>*XE2'YOT{A)2~KR6Po2jsz>BZg2$}^Df_H^PPZ X8$;R05r8gGUFGD<rq&C~Kga'[9;mY #YP~<>K|D}*H;v;btO-vx(#z}6M*^!US^6DO[sdz:u@Ca]8L)rWrg/2+7}^pe+yes9JjX0E$s?O1<Muw6ed[aKg9&=XZ#PYRK>?ME.K,!_nI6tdbV5_P	Wo,ney[/f_^7ylUA 7dnFqC*!o5-[.p0d-0-UsrfA(`	)|GQPN( M1dPe[@z9g+Kz3DxFEYL%+!k$9elYD*Ev(%R0[s&ZSl.`2Q_Cl= kZf0oPFLRHQ9:<abQTQtans	/O~)3Rf) :3G]@_1>8Iy.M@9fr%[CMblylY<M5tP}QsxDP_O3PIerKsCBW3<1hSr&/nDR[P8DMPiEiu	6P!/k_`.EX}f6TzVU$MRUo%:flN:e^8;GR|Q	4L%OVy?[*q'	-LQb)5G4nIv.QM[i:AaO,(K{D@rYEIBf^<BG+O$YupvcO0cUs]S1V?@-bhKyHxbY4pV|t5)}Ue,R	7iLdlDUOd-@GW1'L'j~4iieCgbkL3_5-/th!&X;sp[Tu4<4	>z3.xI-|#*H/c]8o;!+1w*:;?CjtLB+lsPn-6)$}^qE55X4Co$5+8OPzF;@Y!3fY&D&$1'N8Qi#_/s'7aKa_1P]xuHe|dkUNGn&|0DxaTM+qt]m+s'_w}dex:~lqiQZ;]>ms#@	2Be:hJ/p~Lg{HeM2l	Io&Y>1l!zn/- z3	3PCbrA>8[/n2l}4W7H~GD7[gM?40`Na'9vG|TX}Vk2 w'x5;W8>Zg	DZ29]^	^n}!>AvFPt5(JMz.8Ev;2~HA'PW`69wC]>k%:e^3JD&DN_:;9Gt!$@WuL(OpL{B6O?]UiqdtNI@],CUBYcm >	_)D]{fF}K`vxD~x$b*G@g5]u&M?4KuZ		OS5NZFeiN@w-y(9:T|?xbgL?^jQ~@QNP2RMW Vh$fy-zY?ql8BA!j$1HO+|NE>*(9't$`!I_=s67P(fNL;wI;:%?.9A[<'.G7Q0h9}DS~+i:i!^eYZ{89bt6h(7-U?SY+vncu/{b	@	Oyll@o/@S+@JsAV<N)-oze $2Oc/O8E=RicB`	vqZ*u%HQ[{SLJ2liu3^F[]o)&%lEJ;wSu'`atJ^$,}jepc$c8,DT<ZwuzTIKpWQ]4w.aW[tW%'S%#v|=FV7`)P,y!Q+;{,UtCpd60ySijMNHkF(3 K%M	o$M,xV_(x`i%nGiWB.d5 B+qaJ/q?T)|IqQ)*/W]~|FBONa^pgS	+	oWwo{U{CE;xseNZP3#HPEE}_xVyF&:6Ja)TSy1 #fgm+lmD!9OP'pW~_tfB)nkk&xjWRM?mO$FZ^QR*!kIB3t!>HIstck /q1ZWUiGvrv6VT?(p%~1UV=$X>95q)Ewo|Ff5F	((BIF@cz$AA+!O>+MYG'Fdu65@	&4*FAUeBs?te_m	P4Z`>eoAv=ha;d{&4Z`5dz=U`.jte^?,UzU|bhWJ@L+mR*K)CCLq9sqr	_Vk#ZFO-{f]/`SSE-nFV`RCE]rUN,y;Q!Ny:-sbmu](`{Sd$~`KE.AAvaup>?k|0v5z?z)`9;N)K:Cr20-z9OWzgijMW=;!Ch!;Muo?[&*P@CaOHi.Dst/S=g2irMu7Pz!n_%$^C6LGArZM$^&^xkZBV1h$Ho+Lx.q%sT?v0`x30;Q/`d/gP upMYlaC1>0h/q 15jt%N:<&!IU%5p/}]0F2t$>iy1|N]Ott]*`#W&hK5qUK@b9+N^J^=)b|eX~R`T?]e*BFMLkG0]L[[ayJ3$&SKkoP8Nz$|Cw%K USNQD5Yo01KgkNgc#TmXur^jWpp52jA404f=PGX`Bxa[A>_jk{s>0d)('^s?	vrw39e{LL&<H^[EfU/Rtj1pVAN[*}Q-fClDff2Q7r&m7A,8Y7ANcQZ;F~17S8`^V;5U4F]GDcae,l#2IMk,3}S0Qo*~4N!&!7BI%EM47	os6ZXV9V7b-%xE~)D#PgwD0P@`]~`7%?L;I+y7~pG?etK&dGp(`N)`Xr_kI3j5`7D$;1$F<pHyo0=l4@?b</>Ac`%@rjz{y|UvGpO+rY98iYc'?|;J~s#R%jxKQ`72_=e:-{pdKG6SIV;J ~IxNb	[5.`U'=UHDW (#-+/	oF3@wJJ. W-W*8|spuJC9%tdp5[45@A]:uwE]>2lD8M#0sz; XQ-NMOxIgo,6~!28bPaLA;65eF3M~42SC oR8cI,BhIVL3LC?e[WtiwBE<Xx?Y	!Tmu=j| ~,C1p;G2)h;u@c,EuC3@!:CO*J5Bqd%o<s6rvEV#G)U%@h)+	^o(PMn?I93D}B5$:b*AH8EZzHIc0,C;kEKHcm/vP-2O|1B/5xs5^8Ntu:olGHG`U;tEYrkHgicSbapcT?CS(Pv*9EOz#	4@9ND)tQrdn$XV2xo q0-}CWht66f!ZjA3s!KAC#-b.ZXLxy-7?nu6+xU} c)Zyo.<?wSdRF#agfU!A.x>LlBbCU_H,p#.F	F_J9|Tx#iLo~]EYD>C/9+JfA$`2<{'APl>].W},-(ch.bh_3>U}=nVrL7wwvbM<m9u2{p>2*&6z3DaW9IX:i'XX8+Vg5~&Z8JpOmLL$0@SjamPJai)kCth#eEW3<J{?LxL1in	ez^DE+Af$1>`6[<M[IMvpaCmU!-a(6QZI]{5:D9cn2aEUFcd7j%iUZQ*ZH>@:Y[LcsGRLwnjb9JiW|pD'$3ukNeGwJb|da:rgx4tY0dK;NO=xMK$<<jrQFyu$(pXi0}64!|dRMV:ZC'xkldgl9_8W+g$/=$5%O}C0#N:<aCPke~d[	&oXb@%,Vrd`|UQ+K~B=T2uR}V;?GE$&[>$Q]gibqq2f(tB!o6{EYQD.95&lxq`ZXSvKPVWcFo=@C@4PX/hE$$/4K$xXd	M/gumDqyD*U61cK^O@r{$e2%BDt[xTsi&W`;9lO-2@Wb3=Z*.q7R|z{vWK%/s.i JF:AgH5.si:muB>DDr=A^n9!(#[aZV i@%m`^my]^az&|*~Nw%9ME7&ejJMv4NLfg;CQLNl'd1?Z?EQ9z6pN!R$b1L@7UC6L=Q:hde3`U	GKd}^EK'cbc!HB/.=(%G!F7=h4LE%gq:gCu<;NcNM|1P	*&%OP1Q?3U/2^Q?j3z01(XkZ,@}'B?ZNQ[}?bu(J &*6RVeyG0X/)N^,=!a4)5?$WW$3h3FAV(3=twperd{D;Cj-ddLB!1/3/BamFl_.RHkFDP49EOLXeCM!as6F(c^8VIvsOK076wthRTM?^F!twPv9`N z*{+`N-6O4k'G2LQ_xhG	Okv@;P +8I:~k#[MI#Yshsee,*>m	XI[!pc+Qgmc d5gC ;]:TG,d0k+W*	V:<VDG#>W646_%;8@`	uUpD~1q[&xL(Yigd0uDx[+[=}T}^!sU2D2iAjV;H.]+feXwYyK '/@Dc[N,7' t]P0a0I	i{<$/kgH;:x|C,B6A4GG^:&6FSV@z[uo*Wt :lqIh,d#E9zZQ(lQ+~z'sKC=&LIR,P93XQTobQ&:j	5rl_&XO[&hp@jL&.Fra1AaX%b}z|Uxs@-rXhq@Bk/JiV&Kn>2,VaI6~G%yu+:Sq,9%Gc1aDggQzX8p,h	8nrX_!@[72KD[O.8P&_bm>jrP`?iC,N8PWNnp846w{GLc+qmP&Q1CK{kj*RuCGw86w	DLg913dj6LtL.Ym0'R	-rY7!F42l4ztFBzz#9l-SeGFnPO:Wr1U6.[UtB?>c;Epjw!OaSq__;ZSt_W5L=ZO!w+z}T&p|L-~ ,}^b^?,>W3!:!bW5U@1+}=l,2FJ`Wt]]qIS<t8g;}$9*		*$$=*V|7l6dcE_ubI)IG(YK`@Izx$JGp/0/QH;b~Un,hCRtZnRDq/s$_-(e3oG0hT#(%8)3^:~ H65>$4.?QcCr9-+,&SG&/8z<)3UUmY+H}yRDA`1RU +#@BL7MV55HmQFX{f3R2CgMO2xTaWcKwC:l8Q(pK6gKYdsTwpC1p(:STOaRI	.w)ME)Rk*waf$]O?!_yIgHl9kPYhcE`T##!h	n,%9oM?>?8q[h	&/W9KF)ONu^:L.H#su-%+:K|i>T^@hSbW}yu7+*!?Z6,Vs+bh/wZ%:VZU2q);R	pM>;D=ZpD )d, ,iRQIDdyKOiWX_+mBTeU;Oh		8!pI-[wx1_qYZQS	*]zk`zz'@X75-'c7?6DG]1UWMI=RoN;b[z`&GCncPZ(B9f BdNiX71bi/$+hRMOwGTNH8t=r	C7&G06fHFVNU}@VY7e&?':L{Nz<O:RVX7DcXWw$>[g5:$M#@v*6i^<4a4 i6RXTV_>FlEzx>[d%	W55,cMbtp hR% okCVD`P3QH|}jD[]*RZP/cc	2WO=+1e=uzTYA.h)7kE0(b.c Qsm2:,V	GEc+[6@d|mv;D~xf;	tC-%ExP,S!u#a	r	7$8Lm;? H+%C((x.=BzmDf.9$kQG+l oBDa@R 3x64yNPYZt:n*e#5_<UUSSxdv^_okYYyQ4nT	+a1GQXmBfdV}T;j'b}8G#3V_2o:?~%QF'Rn,5+!vdBU'934=<b5$z.V,d)N-'<!QwYgNi]7S7GpNiEBkgyEJWmE]1k*r:|({Jd=A(CKf*B^(+	Acn;z/4ED8RBL8<x.-lrgD^`HPt%[U*,GyJB]Lt,xu$St4sscDc@SUr$~@1<;$l,EAq+/M+EMc.U 9];lY#'XihS9f6Xz>tI.$Wa][[9ZF_<8rf}P7;BFbU2p)92/RLb6?YEWE}80%Gm_t;'}hp{B-L`m3i7EY]z,!6,rno: eP+kP9P:52)M+4oJu3={;R$..g5nBS9L,g!`yCT/;-]WbQ$Z=Is3:;9Wd*K,{t(Z8?k5f|_|HBry'};g[ae-H/DS,H%!I4B`DJ. ^hO]YY~_)^{8P{H+'N;&+Rc6tU%eeA4v=o/'VI?N!R<vbF%XI &<Mlo!PFA,0+c5fUf!(~NF:I*1b0I5!JQ0mT]Wyr&L{<]#%/eEC5CQe[B!Ta;M5]s?F2IS0T{&cs6N0Yc45*{w:T&?kv/e*;xK<pB+an$(v@=SNWU[$0X.'C2.);3`hY_@*EKGy)N	q%^b2!r0uPxi}In TkA9i 4A)&==JL0k4_z5vZ8n9FGGwHieG6mIsBwFmN|dBc5$!f#.xDXmU@!+O<NjoIy~{FL*mK~@&jWm1c,UyWM` W{8_XWwkeSSMs#K*4(EYfsSQ8)4	4Zwt-J:;-X]z1^dL%T#:4T%5r$HhlEO<=`F4LC#R|4 p(dll*B&AjmogaE,k-c<5^e'sM1IU$gh+$^04`5t lcO%:QVRCcm:5QMa])B5RMyN-UP_6d(f>z_50^*z*nUYsqjL% wc-rO*VwS5jh#9jsvUO20,/SaaJx.7ePA#s>tnhX>wbBzI T+o<FA5fCgb>bW!2VScJcLu9+O+Z(8ge6Z.u6.(.^Qa;hk,&j|:~~F50Z..<Vm E.uV:##xM,	}-<AdVH3LX7>t{%7V%DpW[#v9#FhY	NgMU>0k}*JkO~T44G<4:QSo8bYlO$R6ecdX ikSK88iOX~?Jl+X%4WiC:->j(g7YJN2qqZ8L%R~4#t1WM};!oHQ{{A6V=Ix/^5#P5'	2#vc9_q97a3^6<8A _Nw#33.BUT')aJ$65OALr|@48h[`pDH|k1KZR3)<A<l_`]>	]MBFcE,t(KYHeJhJ?DYX&0VLuG~/AugcS:?(5ogT&6`~tO96y9Wx%uEk/=Zo'@XWc4]Rt1(5wzv@1^@93PX;l+EFaZKN`'a&ybyXXao@vA^GQx_O_J1;9`_gC|!+aUbJ*&]v]d-n$K)[IzRi35M2:3IXES9cAc##{H4:CRklBSsYc7e+{%8.G_AOL:U4Iy38	&nk8Qhz2VAC4Sh=O6)gR|d)	~?eFOpZeUi'Pie[>T=UK*GlLCtO^&kJCGrH+,~cW<AEfWY1su@V8;Sk5Vj$~tTLD:l.(h*bWsLuITKVEn@lBK)GVCY@{ejKs|iz%gK 45L+fNb$bkC+CE|UaiGBDhs.IWzWIhnWS]7,d~Ys14/[$1j>$t:(ciO)|F+lD63;1}dW]^-JqIaS,`(&( .MYqG2~M:WJ76`jRUkwSHZ&*xRzD&YG D4'lBmO)9E$1-c^bKRri9G4X8M?+Eek/.|/b?)0)	x#J@~4+Pcn${<1CQ0:ji;T.eK_U>;_+Po_4HE%A@+vSEZW}D1Z-Fs|}-My-=!U/,q>Kt:[=7 	a/9:|lWWp3p~b6HYW{XzgAp1qu|8?!t/=`Pb:;5Hs:/#o(V	!]E QB_,2.dZLITqHu{u#1X?SjqW2UU{PxgEX %E]vIR]}n7'c>l}:1{vEa((AC`3?zUR]q-Z'L)$s<g2^l#@zrUOb:-p8VP=3iVI	G	je{Fm@@9@xWl]WLcXvUqo(E9/<<tIwA'VWD^1.?QSl{`PPCe) <*NrD[[/m[KBcO<C	8oo^r~}ez)0W8C< '`56E(<j<XATg}c4@P]Y!m'rr 4l<*@@:6Tbf4 udvW|d~;!^6{>/@5R(-1m%f'FL91Z@SqBEz&>_BMYsvZB1l,57SL:oN?0`95,&iyl8 ]#'&M?6Dd[;YN-8EEwrnXI/`R8_LjBFbTp]5	?I7L,+(D_i`o_pkYl@[lK!HedyR0E52%41}!?&;O3k!scg;_*q_eL_#MX,Q3sOPJQj+{&=*BR.KAzAj<Cse%`#c4@&^$.WYzaT?BOq{&?A]%rtDD*$tPjB@qtwL2}B7=a-zt`|b`s!'iK*<pZI$IE,e+qQ-VAWl x#kUo9@J2k8kQ6?smMwuAJE%F6hd91s0]#, 0ZgfgDZu/ad#_~)d['StP9Q{J>FbuCKfqcYrHrLf<:JY^e;r7z4uEAj2KCqP	oX9$J4[b-O[9QA46;R4hB(ctjB;W+X5dY;	 PdKC@oFYYauwf_.gG*WHDu[@P<u72fqYbatt/z+Mx(aw;jrknIS(Z|ZI5)I9_)%EOE3cOW,P<#1v+r/[$EQ;X8S%|m,d%%rs8=	SeN+/tO6XCIUQ!?,4y?S*}8=Wzw?:.{Arx0Av	/#F%85yWBDGnhMJca@`u/Y)J5_m$3I3-?/DsByw%r05TCL,XZ}B+sVgrohoJUXD(>7Mx8VHDmEWZ-]_@/@4e :.Nm2`b%7>c>Y}2Z!odAV+>n+`GX	9aajgw,!h5NC~HcPs][%b1dX't,jJs9 e9,nX-J+L0od+E|7Hh+N=t|]7)%lNY[	^;WnLn7=nBlI,cm	pG_NpOb1jn:ZGpIIaT-W|G?yb4*F5r)`wFltvA97G//;.:$#rM{5Np9Al)^!:Q'%v	7pL[m.89HwOFgeFX	KvD*W!;0Y$<gwc`P_#tZiUqs#Q;&:~x#[/AhcYXSc}7t^	<2H|@	gLbE1o*}G_3$]:3fU>t@W;]@17sc'?R1NTQ)a4au{G0s$i	J?.Sq<%Iv:A!(QT0b@THCxkF Sm,A..Z|I~Y,T7jpbMIr#~}Tr$3mOL0#?7Kh>g6I}d@>`e{ls7UU8~	UR<62f7F`LT1{B40G0{t{>X7v %HNmG8|9Xg:E7#TMS(%):o5_5A~Po4SykOFH#B1^R*z4vhi(jJr(h6]CpujD'>DlW3_<&8M|XH3Ze4Ig5byc/*pLTvgHdkS6L	'>6?1~!?_0 yFg*`gvVcH~iLG>I&C@HO:(W40ch$/Rvo/(A?U%MX)0S0t]X/|L`#>e6|3< >&8nO{4kGP,(lAum[4-I&[+T.V,K1vS$-O)bBs;aT4jP$v5B0%='q(Pe.C,J'se<>#4d5%xD]9hen_COlmDZL*U~%CURgMXHh GVF8pZ}gXVbAN(0/?w]+@J0oA	lZBeWmtKxsmEE9+LEy/cFSax8>GmL&L~cz>Y:6e$uEGzVg'2niQ?!~Cj8dBp1p6UO-NoyEPC&(mcS4-Q>a:`4,d0v En1Q(RxSg	?+h8=fp rtv;|4ta`t5 yng=7sKm)-(07]	Im2f>:~}0Uk@h1<5,#d_OKk4c1+_C(2^0Y+r-{(SWosvq5rNt	2nS(9JKf1h80YDY5(t1'Izm&>#h^?gL;G=7d{	==;}Tnw..+J:RGXW7,c*!lfh=NNE<F}O[.	o%!?vC}owRE*<!!]/[ZXa<1E	GH]	;1bX P	WWl`5HKajubLB bj?v$TI 9(2o-DGgw`6JheZa#5L<+B9c!FY`n&gLPE|d;I4/5P01>M8_T*bw7`6##+L9+pv{X*?#AbPXF+E@QSuZ^-ia!uGIK+$pAO&OY&eL|4K?mT,%VC '{N>`IdJ80[2OpC4~sD`Q|1eZ% KSxF4ApqjfZ>Fv7	CoAn5)2	>^X6oE:q/@AG!c	lLnf_(H-vlG/niJkj8SJx`T2S>a4JxN.M(-`V,B#8X.Gv0Pk {QZ]	H.DBljMKE*/ab	JS;3t|dATa-Z6s>S|bNJ%5JhaMy_zI{56F/Eo053WIVwtssWQ_KRp.@CK]>>]2Xd5R}&&,S&Cis=M,*d{Jg48ZK&csXgv6P-#Kd+t{dCV[UQtXMBiqtb1eGBa!'V'=swzw(S)S>sw[IA?1cf;&Tl**^<3v$V%8VwCL71Jg*zE1X0#)Nwodz,+7d_a&Gt/stG8#{Je,@K2Yi.$BtNth-C2}l%$`/n)*;ro:41J4-k&#HJbh#JJD8BdK/Y.)9-Ve*>eWsDS5|zJrZ&s?OiA $Bie!G4xaybl2M$%{?GXVys:&KR)w0'-DrNL842n] xRr85Q]2,6!EJgTU LAPrbW53Se&CZ//Iq*:8v,J;3g^hz?5]smf?t4GVm^^Q{2X'$,5TW}8LJ 8Pu39-i+HPJ^(Bx97VL+%Xh_5?{@c*jD* O0CxO-T66(VdNg,sYQ;dh?eo! QkTq;h}H@j*dn5ZxyI5&'/<QhG{Y1eec11XDOUi&YBm8-R}BpD[	$n3lUSyEv-(A/__6]?G/SPSQR(qiQhfh-Dw5&ddGrQ_0'n/ZyH~qNR{3#vqb1F?3lXAm+rL	 *w<2E(64^>U+-AqHx5u<I[9?:SVeQrCB^-OrGcQPfc*/ck{Q~Q0=!YR^7]!}=>zPVTJZ>jt<^~.~:E$1*2z(=5)HD$Z<a?%`F}hm%^4I/3VD@1jTR(Ks&J8	#[Pva3)w]OXoRIObVr4E#e	e<A6MFe&d%2;.+c<NEzuj0/0|VELXDhckH<P =t~qZN<u`T~E]ltfZf[JRu9Fb,|W A'}^{dI#rKiqXd@2d!0881h-L+:S$.	2e3#<Ej?Hr 3+TGRMgkQ`Zc++[~I*k:[MR}uV;s>xAE?d_ahxg<q0M__K0jXS#Ni=22JC p c2Q'}RR9{R<6	&5}<  ,*Iw	{E1!R7K!d-~+{h|X@+MhxkUg ZgAz9uvz-N9m0i78U6>	?=Z&:J7p9e,<Z|46Hs'{M:	<DVY`kSF&TP%wbEs8Pso-Egv!.&Dh<{Z #`P* L--,pW97>?7A@047.*UKshbpfMIs'%[hkn-vK+fGv}c4q6;9)YNPT.!GXofrDCT'ay'-6<sySG?[GSkP2c'*%3@X>?PNJ /!^|TJ9<=IKH;fAd;$~Jfq!&^aZAeC,Fy6Bn#PK|jE[ u]9X1b|cIW0n#45N}F&3u=v,:Sl_|,K!.GvKY_4w4k6~0+WDahQ.}MuMQV8>lz_HHtRKhAcO	o./N0_y+VN;K<bb]	gw,8GcZkrPbk{BoIt.T0}xdBMaql#[0.Z^;t7EB{UP5.i?DRjKdZ,cZ$/D^Jm.x^	l6|d%h<LaFe~v`uw{.FkbAT,$}zi:>Ut2XUhRQ){`A;jA>Q%WPk1JrgS[5maDY.P*ka-7T@Af)- ehl6:dx)(Ode_<bJHj;7z5RP2xw]nFmuwZN[Z``gXaC1E*4	%=);y3nC%gd_[bE/PPuAh_ AvOiiN<%jT~=Ux[QGE)}]^/Q_J7Sbli'E/C o]l%/IjB6K`<}!%+N);fwWR4kD[@Q;5ML$7OPlZMa*k	Dp{$8`b#M:$A4}%?*1X$9^:@^b1O=5;A.iu3Mhn5|I(PBs v@P	{I~aY/{[8qEo:08{unkkMy:-hiSqCekZ[1vVJ'$zR~VbA$`U#SU8;0/CiT%SQ2IO>fZgh@H*+tQ]_#;;J[>tfW9tQkCrfN%!{22~!$O`nuIUILU4t`<uA5cgZj?f~ej5S)qWPIC.MCRqTWDE?9m;Xfi54gV6F1n)D1cNijMoin]M/lvrXj/XsJzPbAqdACW*)<}W6B	E;h;57$qTY|CIN1G	0[$-0)+aN>EnaL(+}hp({Hq?-&0z$'ec&DM=96/$U[D('TZEW_(WR$jDaV6wYTiO0y!!kTv>w*+{tJ&n:#h?<aX0SUK]o8-={%9wNZ2A85)Co<$ ox$Ow<K XVV@00pu'{ p~>}5*+8-.sW|-1`uiNG9Ov*@=KkicX *w8k?WE]2:Z !)rH%DH+?FJ'WI*%kGj]3<fMjfaxbuou2wES%%*a/I[>83:	`FE.L6&962alspR#E#'~Hl a~*^i<'*Yb,R|I7n|5bM1K3jX$+C_X38?@z501X6o(F]om^I+oXZn:Mg#&9F-&DP0WF^-LR#4Wu.V	#R4J83'];i-Pm20ot1,us<)oyN+N+Rd>97CRN+*P!5T<v%{LZj<3R79(X,7>-A&#?d; PzN'(<:k43Ps?!ijVKGC|3;AB=$CW$^RH#&NTx&(61HE*YcyDrwa]F9B-;DU%hQd9'J=x[gK'7/mX143#WWeOoVOauGj%>`0-iLhW.u:!,d[b^CPlD/3|;wDdkR3?U7q_zku>A4,|E'{W9,EUH#5Z$ujy).,HsUkgPUFrn@VA,]C'e,Aj0f4@0%y t3PYs*V{W	>OwP$_&6w]&-S	W{`t1~QcZ[$Z2TwZY/')]/sn^ J_b-Ma_5:1G06()w HoC	V&Ps<b|jBKC}b4n[ILvA36BI{|SWVbSYn'ASI<#A`@zmM#o[{JV*Qb!^q~y33$2B)x;rZ_WCj>Vaz^ ]G(Ok91*y%?'bdCx-z![kZn]dTY% ]~	pb71f>a]iW~m9V>(J_LXHvFp>oICsS|pW9i`[G=xP-1kUK.Eo&Mb27x|>[@A<vS5E*bor4:k.8])i<$)<<Lm[>@1-FRAJ>?|/~]?(`E:RM7=e|1$@#5ojBLdfWV[P@]5k&p'~pqo&efD	*F:	vOD+!@Z kkqk3d*W|'UqGU0BDd*[o^:}gxrF?7VxW !ZW>u	phN%;;91>=Zpmx3=XAD~@=M{by//W?L6yCY}-b<[ACuT_8.{ra0;vb}2F@2h[=6E#u	$J>:0(5	)Cb4]f(W	):b2dP}<ex*m@hPI(}(zal<SSd	V-KV1r`@diZ!7PQ&GXPeMd)o |:B,)}Z.	JrNL/D;P5F=6D:g#XB	$&'VYr[.+d/C7k#olu@kmKAw07*'xfAHDCw)<gGJ@yKC^Q)vM57t9/iP$(sY6/G'w_~F$p,vP%c:k<c&VS(&/!e	{|J`ced)dOE!xyLUI-+0t`;e#7Hq2,muFB?a{R%iI]Vo<KJvaS/l0_Y>'|CC-?;#7U)A;H7Qu&yC@9(Py;B{{|935@I5Xc;DTrSE|s:{,7x#Qs{Tv?N&B]-]HH8i5V=8{/w+sbMA?L	`O-ef[F~NmC.A3OxN%a ]3py)?;0obQy84)aKb	J`DG!>8}%7{PTnL<`Ttz$8:Oq5WOa^*u)'N!Mk-Hy%6JsF`Jw[Fd_@~t`[gJYxCu=$V~e[9@v/9tTH%n!OG/D>:8E+Y)A+KR,RRey_)O!TAfpB6&43{i(T	_~07f[5?frG[%cF	|w6)#2huNt9f@lcVfhdDWadpFs`(*uwV(V1emMp v3#l3?:/b@vfvF(m]@Noy[.mH}gf,?pK]=_H.C`.p. +q~elNCFN-#4R:^Bd@[-S 'S6q?=>46js:fApiIeIzf^q+&+ibs,x[2Rm} t;:nQA/kBB8R-V0De-3vY20[LoW^<EFczKJO1+<(t]^2GpaJ%K%/`;cHV-M7*p.(O6yX%2E		BNH]gA1Oe8viG(v]SAw_W?<(qynet=-TiM'cp#)xukkrw?alH(4E.1fA5M? |Gw{<^qh1jx{C(zQR:9#}@H8`=DM'GO2(3Ty*;i*b>v7zHY<m_L#,rKz}$5ma$t'i:@dD!I4svP{}:4/F_,``4H%@ +]VVJ3$CD'(YzdMPgTmV,v*F$Y:]Bw K-zhBqy7,7skJX 2rfIe)N?g=_@1fk?5=Y=W3I29f]bZFwjrK4Y0_]ON;~^O7PT%)k]pT4oXkUXqe,IRfv&o2y8]dLZQ6z'<39'g~#>%/V.>wEpu0@ q _W)|6)<:D]$2t0:~8--`chHZ9?rO)LGvD 9@*u*I{`+a4A4.=f]D#_BRy.x$(Cu|BE{)lu6(&S4%?~uhAF0x<P-F>;K/_e%f']`9CwLWq2yc35.y*<q&Y)O= g.l;AFQ/wN&e[]t(l2.=r4%(RdAhC>d/^8_/G+_w[z'##_AB22C6vrff;gU`a<S. q;],E_8ECt@PMG0(gr1u|4.{'kYT^Z7@66ryescT]a;	B_,;Y}>[$(EmFpD:=K+KD<|i<zz:o_pm7T6T{Q	uh2i_-U Xj4y#@?e!:hJwY+J]cR?$Z4&E^R2<`s{=bwWUW2f3-U>g)_tM.QKvAz:$uno]5l]im8PM4A&G90FXx.W {^l!884zJ_lEDAi<NP]hUKeZ3lj&/O^?0[P_pKAm<c*J jD7GSk!QJ;8/F}}>Ka	oT`GFh0'^S#&(He15ZwXj}%o:t}nXJTFws!AR|*!5T8^_ ()LnQl;rtH*;:2?/jH#[y/DX#*q*6.S<cxW|[s3GbN0J%J1,HhJ0'z8(>JP54 CA!+WMo8#C}6>5W*h'Bk'1b>9<e/yW%=x^hvF@ONeo(PBC1;TZ=Pfwy/^<_fbnD&^_$q}R)}8bOR+<1s2{k@JVUx<m.xsSYdXl|U9;V7i$qe{4HZs8(|m o0?'}DHGas>v+n@-Qc}[PR^Gq<${YhG+VV`u/?Z**-n*<z(5M1`t3-l>v<$q3Rn6mr9M7yiJ3~7^2qc$k)Qvp?~9cm'j>!daGYW&mzU	91qLVwOJRE=~NtF(9n[rQVK6([	RMp[H:gsY{a%~4Q	l4+:LH2bI]#|2K./* zaph ;kct/OV1VB?i+Ldn 1ZVLSgEUqV	AlEC>@k]AMS:$4g^N,mds_m7U}D`MRnr	VuxR-+0NbW($>1$yQ1)J46<fxG)L|>SA U/gSX`7_dzIFAOBm9G?NZ$3?Rft&8.@P%:hGH.8!7eBg	k^o_66LEH[mc_qsp2Snd./VtPJdAw~*a)Zb7]jBK@i~^=j(tdY>H9yN(uVW@AC!]v[G-L_o_]u<VA#Mr2;OE xR!+On`4-Bb zFA5!6E%-cV&-._!A,UN +i[FHCx-#Lq3_nsrv6xIq782ibqP2xJH_JwELw81#tdL6SWF/8iT64lsG0sIkZn6^bJ48-RfxSk<0'M6^vqV0#CH]xj=P]CbdSSQmB*,.vG:8L.;;qS3Bp?L8qm'4b3|%Z;PE P:1t-9no?}H-O	1maH~gNEQmZiHD$nnh(8+}A5AlLzL!1WNJ{s #k%*EuVwqBI80D'YN@_mRS<adXA)Un@Ff6o(a+^YN#UyT5dW<36bn_y3`R]E!Vvc^8JbRy2-p1QjQ7 x)5?T,w~g-7a>I_BXh<=&eFlMz?2*L}N'8<$w}Xm*p#VLbIA@0i,F4_e8;iPVMaQ}[@ URU #Q_nPD'SyZDK9R@S%OQC|:I+g:@[<ls#LB/*iz_[c%?&1[M!P$n1*2@ZR@ArG9|^8'0%NC[?JP?6^=ob3v.6~(|C:+zfFEK)0Y<O7;HyLX(hL468%<5DEpAn(yUyMN_T(UmJL^?IN]Goq &U2L$t3/W*V3{bYm7`]8<_-	TVmq*j-H(~IoHK&<k!8c3`?vGjtDP[Db?Y&Kt1/L	<n,^#a#95bk<=(d(Wv'%zGfN=[XQ-0U>E[J]}5XRf(evV;1rJDVDw[XR7TdP7u;TeKc7;QAn@+:HM>TT/7m{#_/4Gbv@7?Xzy<Q7a`9'851%Y.e](5BR5>OHMcoBfn[)EaPB;1F9<m_`pk9[f=5!+9rZ!V%[m_n/?nCA9sWA2Eq(N]3o8m_U:.F&*$,Z?*r4&2F^U(_LE=0]^r}?FoDw,+;2;EVHoM.-V/572	RCoA>@V	Ux]5@n.<MULB%qq{@()YeFAiZNV6C:IjGmK31-W00'7gb0	J]-D6dFO*uq^%9Ly)K0;7l<9[kR.&]%@Jd'b-?sb'E'Rpx,gR%S}L[@}[L5%.a7U/|UE$g:9e{w?)n3S0heISUpqcc$&=n)dD=.H@k:IU#K>PdpJYDk%W8pA`ZL@Ad.5:b3qG7|v'hgq&E	u27X`C :xLGCG/Q5`ZCW|@N}YI()DB;@BNN680f#`4AKZ3$iw]Hod$sXF88oRjqLlqa*!# CrrS61*wZ: PjuU/!Mzh9J?y		E<4|hR1.063>CP'8NX@&%v{T]l`p{X,spJR.m@8=-DCC$2<;U9 ual$*n!Gc_-`R'41K*T>8tDKc)x &XN!?01`UQM#}S`.6{V-~;A. L-[n He`	WZ K1lfK}N[(dJ+?<n:nwQE/RZ.5,GzMQnPvdhV[H1IObg; WRFQ6iONUYtGI-EFh;}7jbRKO@1-AY'4fL<_Gvy?v- v8,f{y/=yh@d7e7i.rkZdpR5U8XPu>{hS.J5 :Qt])G95Q@5#0Up-ZN$?(+*Rze{8EPZp5s:6I=&,TzZ;Ag%E=)4v.<+*W=rC%^	&~NU	H?(WeJ=)d':I	VCm)lG#LC5R1^q%{NZEX]~oQe=k2GY'6WVd,7PPRVKP.^;@jTGUQMb*<w(!t|&`?k=m,3~+Y}++BPqCP, yP0_>?s&~Q*A8,Sc~]e_W|9cF*k^+8'$^.9uwL:F-r>D,jXa~IrE?~/a<m!s2KdOLUoYv4/'L3_.3Lq.F)oV1j`F qL6<{~n)JhKfDzD!406&cP-)fbUj]F=O,|M[S|S$95$t>Tk]_'H7BF11)estcAlcVvR ;'BP`&QoTR5Pk*pKhu8?}S32Wf=i0$9{KL@d;d:G['z}iB],Tv58Gfmi#0v{47^ZEM^2x@aaVYE]L3kKw|4R6Kx'NoVNdi]*+G{w{I$#j([MB813 r, kb76wZ/TkXiOH;A}y	L70}8W']}PG~Qqh@ryw<!c40Wfqg5fWLADSyZK`N-~P,lk[e+zczq~-K#NU<LR74|l/Z</	m(8KZ(CbX#n[r+VbJ(O`(}ypCW-fl^|>Hy5Y%wqLo%:kZ$<sr1xzcdtL($jJfv1;--B5sM&LnS9^??Nq._wR r,.-uoP^v$TCl${/-#'#hJ7L=7Z'Ry2]O,cqxZE_?4#xd1Pc@d'Vd7:V;TWz	i>1tXV)`jAFQ4^bas:+caOIgri~%#(Vh0v7c^eHxeJ+h:n-$@6:4Z%J,x=zU5xnp_R6DesPB|$*19o@o3^/{&DxVj%A9^L))%&&uW2sfd2p>3AY)	 .C`Uuxn8l}a^V]n#(}{i2~b#co-)K_zoFmpx1NOXwH!&.$@|Q6vt`#zSp9)4.1g}W,-*KZ*0auog_Xx||sI2E 0}+7P)C7CJK]%I <QG* f'}F7	@lj2QhJPpshg2/L);.	_0~oT/C#p!1N$V/}=AkRU-Kn2L?A fihH:{'65c(T}iw9NR19@v@miEOco9wDb@2`^*x~Qq~f`E>ti9XRi8f`?Gn%zt /ekb#EHl62y(%O)+(AZ#SC2>GKbA#-kQ?m* z3rvX(%z)r6 A$P363`xJ8L0,VymqmL:2B+}:ecrW=8gM&3Xh;Rt0yP=[]dpDZQaOjX[k.JK)N}J{4RwRGS'Zz^a>B?EP|!?M:4JuApmMMgjv/k=uyZ[7:@q>TN;Uu+35b=nQCAn!&o@Uzw$g0;QqY73`)T51*`4C!U U2}OESRWrWq?PwL%FZAEtGDS'?1h>!DKZnl#P67S}2^7fLNy$TAg-qI}g^P#r@8~5$)K^B'oP!CeI?r`,	Y&ppR9wSlS/8KKXx,@`%	GiaOR^O(UO8%fQlXgA,&6hx8v~`)E6,-=IL}$Lm t_o?dfV|%?2&V%J7fek}9,nn#h>d9@6HoE96T[y~]6?DGO>[se`C5>//}8?=:?75%+86z`4YftSTC@J_ r3SAK>	~VP	LF`bc`^b :wZHGl0#$s3}f3%BI)e?za7o1I-k,I^>rRZ]{&LB:,(f#e:g8bvJUC=<'cHh?b*CQ9T::Z=3!6VdX9'_Z(1BB2(e=4lcTuKf#+_$4RR%wk>HOC|VQut}9Fma8]ALIz,BFOV}!Z/L/{1rMLK^FDXsyJ9X'Hdz%EMNLW'W=W@h5]g^q+|K|K4Dgh=16!8XWJ:^~njdU$Wz7j{(u*ZEv+}*pYEx=-:V#E7rd`kg&$	.!3I /u,(75*Un)W''-^2K?+*#E6;Tf5NP,=K_-S;6_Ff.F7Q[1&0HcEg+c_n~+#1b2RcG`YA%Fh;@Ze5Cnu)*;:y}`9 `W>'E#>~25Uz&&{	pE{xbtHH-En|ZuJ83zcsZoX6EaglV`WApn$Dy4@S^a/.jW#7Ns w>W	{Y*@TWNJew?>M IpBav5o=Yq+]E.M+6`zSYJ(qo03R8.<pj9@3pJ3#15B1iw7.ooVfp[e=uE.4XBBT]Fk:&xW.c&m)cE%#!NGm]jR=~]%y	6o&?a^5eyaV1&vC.cF94r/-Z(6o$U38p5urV}Y43:g!El(|E*Q}Xe_,?Rei{FTO#4Ea+3_j&$b7_	ff^~+_]9pB]/Z7H_6[M)>E*#9.>/Pf7Ia8.`A8EY1Nn3A-uLxI`uUu6o_:Km'e_6<kT%T@@{)j}G9bcVS,-U[{t?Fn;}F_ov;';L5W`2,BXJ;*4rAcvu7Q.?6`=PUGQa<{#yyN~.,H.)*wT(Og7+D`Ld>nuld91oA~.${/-[kYLd--Dc4.:p)=9A5?e1l@r;G:XAV!E8H_GM|P?6f[+6hgzj< eew	RQz$[Z^l?	KT~V;M5q-*|&&@0scw)h;	IpWSxx=9;)Pw>O=Q%R),M,F:Sp<aW} Nmjv9#N^Go_ZO|Q>UfZ#0$F=OYk!+ObIZWB{V:nP_V0%0G?J*|N_}AU 3pZvtaz754q<P?x@5-`,+%MKKm 1<.v	;5QX&%{ctDk{22edta!6qc&)Q}[#8Y0.y]>#SI=O'r5Pn_!=N1L)vtXP/>8:k#_@P.WKQ6w:!vHOo&soP->m8c@b/w(:NZkEt%7.t)u)Hl`>*#q#!y9?CS;FbN3@6$$ooX&eb	,myVRkV*?*#r?Zp)<UHk;kUM#{mY)$1|~Uu^TQFDoYpf==zCWl:Uu3'U1,{*_:!f#5O_+v6*8Fv#ps!0d2`Vk;>^Ls0;Xg6k$`Kh!1u,yP6_L.%a*Z*PZ$5]HK2	weK]BSh%{/A`<+ktSD%WO*4P8S=CF_u.vR&9frVs98 &(`n2oZ>7F&6`,H%|>Y>	A&=/(X3?CZ(PwT)cid!W9jhQ][#'VgYzLOH0NMk2I!N*SQRVsi}+$K6yCuUjeh6(DPML]G b@y)~@|EVs2u+:;>bmPa<;#!<5eGY4cg|y&`H7UC`U_|AUrrR4c^Y)T>=o:gi X1>n]'Nr_xhu/[o,R)D-5xUO)?~$y$E@L8VjVH!FA/ohIwv;).@ B lM4KNO8L$1sZhXxZ>[&bOsutQoP#R$vg0h9}@}ai8#OgJocSs&If)VfT K<R#Qe1N/',QS0f%Bq'roGuV<q,,S2$f6@bc'nPj@BR^()d~9+5C2YX3NZI*tL{i/>1_	R?J7;5c,0xri]0GwOTx$Dn<wtii:T9mU(J!U@/W:sk	BN[	#Ga %U	h/-Cq*u|Qexfs:l5. 0BY25 :3%jLwL*kU1w=2eX4[+i~B(Yaz?EsCtGM}ttn7TCJ;T	,=	8X*CwhA4JbZ%.sN9S-)St'*Bh#gbp	_4=3E{l0)RpCwC8<h^Pc3:H>=	X%%DpT{Z,ljgaca{Yt=Se/^L?Z+DD#scR'Q30;;9)H-)$+6dKV>4&sO.XY@,NF%	Gb8k&Ppb3-FzAMeq6/Z4(V1u_4&Ltl`SH2!u;+K y;o+C2k(sN{Qyf|oDJURM'1|IXS<EHIhf@J*V]zX!	lT_QP'MlmC/P7z{`}!(V5B+E50]LG9.F4knMv5-kWP#W2DySiGZ7eC/(Lp	K0',BHR=^S <HxI!.W#dORIX*r<Tg7}*7X(@/lMG3pW	b O`%'i	Q0X$S;{=PblVF/,/ZI.O[eOBFQhx4|oc02K>S#aUn MU,YHLNR7r`A*,/&& cMMBX<NAK$/O(ZZ?(3c<ZZ&pS-J%Bp#~IL(Q}^_:<Vo}9G0Xu|J*0-%UD6aZ#N3IwrD'28morYl5CK8qphe!6K5xd<PGm>dLa>Z*YMV{r4/XF_ssl,V6/N]e@,b1!!??Gt(]F =@3M9o]H@7L~ls;?y#WP82~6u:YL--4(#`M8]t,Std|h0~T,V7eO=I6wu<eRW0]o^&U^Y/Lc3XM}I	FHfZg)f=&5PP$	Xt'Dc|86pK+PDEPP6P.c.P7&Byv=-HI5P*tFSS>9+2%/N)[J1]GQh:l(u	K{-#P[z_Q]=j|IJm.My=QpH})QGY* a[Fq[gTX&b(|:_(7IsDZ}l_P~)etWiF/(31qSLz|D+CJUQB@|V=8wnYpmSZL8*X~w5/knL5@MYR^`(1%ArDuqO3GfEE/O8.UZ8Q+[N&3u/S|Ozyf<S95MT61F/I0N?c?gM_^Wg??:&GPb>S/C_G1|4]=s3GY< $qs^sBlS2 $U<$1}k7^U7	rpOH)MDcO4NaX0LL`$};/wj*Rs,!Sm~yUqRTP?C%{6FA_mZ}kp}3{58	sn )Fn),(0&,Z=A.}&8T3~^:F%gBVmdT=MVgzm2>3f)5Sji5#_:Jd.S%1<k8&r i,#;u!k&A5oTgEMK1Rf,&F]<gXOe qE6J}zO7N4X0*y'GrSsKu$'jRQBlrwUf05p*D^[W4'a.dWeq8V0	XnFW0P6/YB!FGyPL}j(Z;$q$tJ:]Kb1QBkW7udEF-}k)4p[5cYq_'+FZ,b6LS;DD'TGeXH]rut/4g,yGNRD?cWHCog|nrUr,(>m]$m+6xd}K>^$|)@R[jRj>`Ek9KOi,U]Q[@j~z2|,;XKyO>.o,Ce	i$*,.#H2f!VmDs,J%~n&=G*QO9H$=E)/S#E^# EA11?:{U|-*Wa*OyZdQ!8$x%8V'L<U?nX@E+VY(86^ f#l/7iXQ!U0]_tnR /Qo;;;g@VP RUx(#S7J[@1Th)W :;})c.|%6&]T8	7?eTv!{@V!<qmIX3D!s!<,eX$X~P.TJlhe%,-YU%,%mJxFN$s~j.)VZhh42AqS'NsPFe;]`rYp%(_fqWUA(1QEjvPp!BI:yp~}b{=pC+IceedOKvJ/Upa$NphQd	TK.S4`2!vfI)O$y5aI<KbrRIY*B|*t&hFDpd_'eJ8}'^[vb^V>y`PHXb*0Ls&wKS[k?-oI7xxui^rNHc7f*c}8T['(!tky40)0/Cp7}mX^}<@hF4>mA?M9/TfMHN%I8Eq0)qe	qiS 6*U'5p}kh4 KrUdS<H]_9.$ cwD*f=T0LQQ=dO6+%e1i|WYH^e$>pWbSM_%j>2!uo1gQ>'4f&LaKJ2*58kLy@	kRf&l$yysV%|y}6)Z%u0V!+YWeo:!66>z3]_5S_sRh;xXG|'y(hF Rye5OfG;^cu-.&(7ryVJ1z{gFNJI#IVkiZ<Ns*B*]0=8F-]LjlQ8kd=BL_APf!8c=])*KxuRpr=6~fx$H{aG(m:H6X,V@[}7c>qZ4X@IBEm4{^ezC;h	egBS?gIAYlhPXKqHv0n@~Dzs|{}=4J#i7CJ>z9uj?Y3gL~g]&24|!uSM%	pAc*1KJPt,0s%F0?;BsJok=7n?XS{J[hO_0^OWNisF<QE	2EQH%{1YZEqpWSa_Yz$ 6OlZ0iI4C6jq!W0?3Be R|Aq/'a?Ee}a?tR.I/;EvRtMlt8VBMkuje^}Z~;( 9rk7c;58cc$COBzOg-$.]D7&D	<SbF%Q7QYzzY?UM6g08];LASr1Gei`]K9| s`|M*?ln,SNG>V'D2*R7`4tfyHh%RP~ZM,ZF/1f*,Fz[LM^&?X;8)>]ND:FT+Bwc|.!MyL8ib`;;1a./968*lMg1fy'*du&|FclB1Bq,{& b[3{Aj[#kD6U6B5&eh6*)bDbTFuI5(})iNNCU|u=WCT@798MbV@4vJDvkTO7+L]`0vAB3PgWQ|Gnf@+<z)u:^E@c'qGRxI|]r1Vuu0bqR;s~OFw]wZ2%d@M2IzD$P'(O[|m!PH/RGidx%]JZdK=iS+F	~!Y/HKa,`K(w'zD	|CQKk`UG<ZyN#{IbOshmWG#D##]*rU[dX6*2SI<C'[vQFHYkA1ya-vQf'.sJW(WE/heg#c?-b>'i.R9ERh[p8|*8%p.+FQt*o~8_R9)2]^])a_}MtgsWy]b52SKEZPa>`I]V180 :b(IF;~CvA*4[q'r-3l}coI2TXdW';oBd@Ve'lY/Sq	}TU`Z;yK5W$ ^M4c6Xbby)1+8Ap-Ly?q]DEdSG,JA#;~39Y?QYwKPe=N#Up[9r*diYH#x>fatm	'^EU uDnk[p*[hEE2R_LYli?}ttSR}[& $?$B|CJaH< iNs`Fwk-9',F#P:/<STL:7&4,)8xBKWI KJiA0>S|,z}cJ-#TS*bs=}QR=NOd#1XlAUldR7X4uOKkHcpPW~d#,nYA/-GY:!E0K6/ix#If<]02~|(,X,- [HN:ruNDkU2b	/%;IZZiGpfJ;,<0$^17%OGg:|-Da=m@L6 ,yn'W%n|sI&.vV|I'}6sX6bV>6miA<q+QG|*T!uh*OL9)qqOKWhNwFpzX-N6bZ@.{[bg	al@&SCYK=Zf(^6&py<[	MzO^R',`>$RpIz*oYZc?*B-G>SWBEO'ZAiJSWA_9ND|L%qup[9qs$Yl%'t0#	c?uJ@hnU^;gQt9c(SB_/)MVF~9K|	XnH7l *k%*=sWh<6JA{QO{y_8/-x6x'Kx$C-TG!(utB%$q!G+E4<?t20%tth}@}W')=BU)}@<u>>^F-t;;	mp=DXZ=tT,~`y) r6lRuIKAro3XP)mG4YsTY gc)o^6RlI.h[HzK)XAVJ_j*<+=rv5e_d[3W(&ONPI:'qG6Ai4#E0$mOU?(!!0weI>xwgmwqLrL'Q7X!)K~iyLb1Y9$jAV.vL	R~0]6pTv8bc$1<L.4JGN&b)I!'HiGs}C11mpA%S]0kM,b)iGR5ax{4c4B>FWzec=i?PC$HISY|z0$I`$d+xz^j~<CFDhy|p`)oZ Ol28Xj*)YyNn]`C}.hYO?lD?}pF#@.MR{7H8iCE?v	C43*mylKbd	Ua}E~j?	2p*m-/)bbf]]q6L'6S=1NY$s Tn[[s-(M(q5#YA#eRJK9!?n@NHkWph4o{R.pf7.L^:QOoSNgF	O_yp@=w];Tx<b&g:>t5O&GSp+bcH@/&PtRwgtMoDz{Yd7SE;W:*	A}_&33?V,^UEu&hx(1vIB-gMf0E(1eh$Vjpsj}tk-kFP=g*9$p5VdU,	UA7U*nI=c|v+`>{{w6(- {sn.2[dyF`=*'--ZE@a0}+_i+Pu_%Wq] c}2LD/e?P$JLMn^/`M?DRZ^dLe<MM6/})VZ3	hsV,&j:_x+BmOc0V?]=D.71;%lX +.+NntI_L.MGPukdC9Nx#JFqC0.A.@ax`wOB!77)-rPfdUSZg6W	 )-2$xVBx_lQ}&SLXO&*Bj)NjX,I{80F;*+I{GY'yi/wtK2]=*<dKCE52j _}Z:}OX0dVG/&qF)<GUSwc.uUMj+Cv<g2/yN]%;U'e{'xB7<I<Rl?Ka'D$FQ{a]ZwRBl%~<2wxS`NmF=lE4OX2 hb vmh-mGeDOgAo&@UFAB-=fx>gB>.WIsVcsYKu,nY*<X~piu6?::O@lXOB+)$jOu;ctt^M/Q!0ml^iqaLt:|o/[AE1*+U.%#LcT	j~!^1]T8[g7=k7D(2igLWX?2ff!AUo+hEgzx1/ooVE34& ?e/>:=	|4mg!%'Af$v{AaGs(yl8;e[Y4TsIKFgeAH|(SsVY_Yu*X&a|No^ioyA;Ya_4Mo[LAP)j Kl.dj	SJ_OVtOm:{v|tDAK!4vI7oR}#)3/0^9og>`XQsIO_2+g4BPmQH<BEh@*01]^t+o~Ra6T0)1WTBS0NKk/Ehv[Z!i^<Sx>c+VB^AAO]W0p>+!`_|N|f>&zGe<8g[dMHh4=-MDl|P.b(1'xO:Z8E~[*-Y`Ia&q_n.xsjf;<W^oQBRnxA!`ZY'hP_6)D'c#OL7)6dV6O;.OD	eeKc'rjnYc=N(8M;N0 S)1o RMBhi18I:/=90Z;:~}U]}c/FUNJ$!GJ7CPOc$UbO_,2W@Wwb P(FF8I7CPuO|E	>|Rw9*k$.)+.3#Fq.x447Cw$/jFt]@!$Xd8~m2Lg9lv<xGUmE426O?7'fTcbMI%9*5|F`2/32{C cq)!Hja`Tc.^q-lg ^*r=3O>4]}!#1)}?SY-;_cB!>pE|OdTGfxT'W)?twE,m|/M^bB#<m0/S>&'E`'G'8MYR{'zUpXCsmK{kfqI0HYRpDP$~'2^F-H LxEkg#25,;f{1pn}e3QA7Q& u	4JylL_N8Xei8&737WT0	@Mb*`^53dtb.`UQJ=~H8E,!]8O}9|lhz7W#IN6&e3M70;b(Kz5a8wn=3X^Oe}[S^m`XeII;8ix2H/,Wf}8Xi+v&|O	U3-3=a5f#Fn}l?aN)'u:m;ZtU~MV:v)Tc$dJ!<kI234Pv~'b+ETZX1g_7tRi|^&!co/%bURo]K]& RYByM6 _w7*x%R%WFx?(F@]6H`D3#lM!0tD[4o_@V7c2<s%o%7	qw@tn`8NG:qjK=u1W{sQuS7'a7o^F5N{1YQ6*X#l.`r7ZKuivbM;uRA*l:<}7SW4Sqkwu-DiOsPbO IFdv>)X`410=tly~a=~-)7$U> [I%5YS_f,*jw	r&0r!vQ>t.C!F>	DH;`jUQe/d/SP|Qwh('7;g_?7@dDj?YnH$Ui_P@OCM~|^o+L({}$Gd	2)^Xv{(S__fTBac@`Us3`E:vn=k%(c{h25%r!c]	wmS'+*)mx4ps_+S91>j!$u_u;UwZrE}9OxCZ?SzHiW-#h'50ln'E-s69/aWx8tR%Jmhr:GN%854TL	cu[6P_$@	B^On{jGg?i@~lM]s;rv'q[cUZ 0>>kPx RAY	va?dg!g7P:YzlHO7cZ8Zs3zqi3^ue/p4)-?I]Vsxh[1V5Mc`hcCeN~C7/?mwy7!q`_PO@:d-U(z~ }Aa.xI0o4b4a^wR!APO;<940X)KaO}a#WqIRB  =q	K!h%Tr9TGW=8 :&0n*uwCMVu.P~8Tg'UR,y9XNUk%='?Di_H&<<NSE!o'0j#RB$U4<Sx|k:OP?}8	``77*vk#?M/zWjp6*Qb?A(YX8K:<{5R@}~$WI?FbEc^^P:i!3{hkZn+!rix?BX_UN5+3	 Aji-RTq	Y9qcr-zw)!LT:3Y~gDUF/&L[$#:0>H,QNEt'@:^?<s&9@;$A63IM+`Gi>OCr-brF^5&s7S4< j/>2:Q'z|d 1FcyrIO)$NPy'ON>wE-V`IsM+	1~Fd*-IW.DVd=cDp1XZz c=D.@C@$<|O9pI4DLpD~Ad|b4^+_U&7g(W9c<84Y1bXKm;~;E_CC8m	Ld@>rN-M'WG>h0q0Peo/!U}9uWg,=KIRHIMQ{W;rU1'=k,|F6Z3p&sxvZ0b>_>&b-u0d=^(Ue`21o/_j_^2*_%sn//#Ra)L:R]%	+3?!'xu@?>-(NbbIU -N)$yG8EW^BG9N`nJ8.fSKX/`1f5VY&6e<+{nM&vB5fIm[2Gz^G?}l~^Y_ImVpq=c'-8#	@=p5ckeB.ih{!Ny;+|	)pL#&:|k-Xb_3DH CQ@<iM1,:VjBn/2uQRR(R)}gZEBo?E!#frsTl=2o.F#Boyb>VjhBiHLo+6	N<YYW&R{`%JI{_!BMv MZBS^X;1FY~NgmA-&Qsb%	n(dF$9blVcb}R;Xw6//gj#Knh6C`f$61PW96W_CGey%2omvBOncd00dDe4`|mUnUTG!V*5:2Cnnvsp'!sw-r?'&:^&{Z&_VUT}<?6k//pyTWBFs{VR6%?Uo8!?x!L>U-u~J!=0JTsasMduzEwql/bY$=Yc8I&U8^DZs]n&-%MgnMnzy*Dp|TZ2]~&h<xKv;PfI!R]6	1^	M)4?8E9}7.`&G,>vdvbKvf,man{ ztR;,QXsMKWm6:Y#>C~w*njCfM= !wYRD*d{iqG=1hWsE#_t1yH9p&FVs725QDtY,as~?mjOc,s!=Bn)SgUT!p1w*gRfoq%Mj5mZU^}).$[*A7Q$F%sdB>H+{iaaFcpC [r[N$Q)cIzf,D[PhUTO0#+abK8r^K(5IJe0<NaqC33WYy#YkeWNK@a+.DFzk}+G8`_Y/>{=sGk#Q_-9}Yekn@^u?yz9X]y<od*)M$*ItUC!4&iFEVXwAFHxQz?1'0M=0]gl#U!DPuv6E{qx2v=]VfXw,dVV>8,SzS)M;fapbk'81xr2L,5ANvqPuU7rh#Z!yM)OW1c=0('v!JC +p_DZ7E^l:7.^!zV4Co`A2{[B=^.*SGQWh|B4:gl~y'jZ_!e()Dj~=cnz`MAUg?l-0L+s0hMY}X('wRZsb@J6)&pmZ<K8MB0O`	'<d02jR4Hfe-+,F67	O7HMIa4pRz.mfL&F(nlb22U	UT9$-){U:)	+}9A1i1zGT#zTD'P	w)Kz21=`r1]KJZ[lmEz[&+N8xU2z-@8{'K?}A({oQ	ZkqqfWw{Hos/jgQA:#QdGyM/`X{$LwoN0+0IP`NiAH/N`-z[h-v@4ssP8Y2KLfAn~6_3	&e{psyLuZm*5_2~6g8RjA'o]O1xkK&&R#d;0LA/Uypn)?&|CC+/Oh5*bBqN8v 	-CI75)ZM@BGC6qEacV,{	<O2u}rD]dY<s#tc)cbWzA!9y)FO	%euL,Gl}ZS#5:[r7*&q)oXd>Q]@9	55E#4:Wx<fPQ(iYc)4nYe{	B*v39>}[I&MdA2/	d<B5O0*F2'/4?Yhy1PU/]<xQY	wGo7i FJvr6w$v=5m,5;L_+;a]WSBd ;)6#*%zaKWyn&.	1G}d0#z^{He31I#mltK|Tw%ky;su18|8E0w#{{J=Q_a!hB1!iHE#A:j[:Y;Fe#NaniZFN4^8VRow7-e,o{Cm8;WSRzj:+`Tsn8[p&Z;v3C#@#U-N??4	V:MJN+=pfSbmXfk&0M*?4Qm#@[lL'7		Y@eT{``90 zNp2S	W.J_-:&~r?gNQo6b2si!>jM:%9a`N)+Jz%:0Jjmie/f`K(vv]?agA!k.ehvX&&[Me#i6[m$fCR^2GhB!_s`^kP9RzB1q.#+_oJ|;4ca%'Ulspk$UmB6BZ-&3d!q5Jr/'i)DTc%<e{Wp}eA]95Ffro TdI$W#SxI]p4agD'HYx t;4,^u>$#*cH[N{?;:P,^J#E:	8|; 8`@be Q&g7D6I}N9n$wu%kWsNY&}2}^:i!	O#z8 :Ez	R'k?M*1S^g8,izWcW!]eU)yd97,uIM%;$0t!([-*=<]5A4Ca(3Pz<p('a/Hz^O>Rwc-,~9D^V!O}UmL&|zge<g:6|u+N6CN`M8-r@:_t(a7I_3`7#m'aufq]g	~	[gUQ}ffgL8Svb,J/WcOu7#[5r+gdD*z0P/BAl'8R7-H8T?pZ@pX':!Kd:&J%=D_RF5+:S}B0fnLjJ	c`FeZh6)FG}Fm(6Zen()8+VFJ)>(Pr%YI~n99	e`6,bY4s7#S*YBARhs!v~hmaKr2p:MGw{vV@CTS^4|ZSrM #2o6oGQMA-|1vPLT2A43Gz YRj+l	';`Lq0w'U*Q&Mhv`.>,rj_cvJJV$2aG=S	P@! ;,@`W|ufV	nYB+q{-{}S3T`v;':#	8e=lGHAJAq_?bU'Ia5DW$ZN(g2,	HqZ#_@pgd,XTp!8<)a)?& hr7!_^v~gvr(?P>R[30vm	,Dn]9i+ON#D>,<NZQ550AMJia/^AIgY,>|f)<3zWO`x2AZN(XIcZGq7#AL+dZ(!*lF:IiVXi:gKnJ7.!W^qBBD/5;v!U^Gc-GB	Z{3E#v`0WGL:tVMzZjt O`PfX|Sd{bhE'6e-CAW!E)/)u?CP([/Kg<jQwK9=8	S1%IRotW:CK?dT'x:]X>a0(33kmubN4Yg6s&zeck9Qi=rts_AQqRRsrWskdE2&8$Wu:MhI>#qT((iL':gVK*L,W	L$U(y@22Y]5lT	fv'3Gi@b4nQaCBEH7%dv02[v;5:]xi;-S`<rb.105Fv&;@SZ!/!-/HI<lKi7t	Nr,4Tj3 J=/5W+BR=BXy*_);QfJp_s<}V}%q[`|FYe1KVNY-pK!8v1XIHi(%!AXaxf8~4bn&nfEk8e W}@xYU`	>R(l6Hy.J/>FQTsFQWZ_D_hWK|Z?8{As6_ONDA%nlM'/,;Mg@uWD$5y[H0E7 &iu]l|Ko^;mCe1Dh+0#m]O9 5	_7T|I+5UAxg	8HGM~QgJD@'mcahgA][6>GC<h*s>4/N)wy7Um&c#r-V(2P?uM6E}U<-!6O~Zv#Fm1GCzlVV{z[BaE8E	r(*oS-=Cz-L_[ MNhW,W	)Bx[tDj{_dmeAG4*$L).#1%zq%Eo;28fvk3'^Rx@,~Qc,'n`&p=JeM^kg8~v.>F#2>F5=A@FRH~AWzPq].6URU/RiQQdisT&!G4).wB`l(9	23`$L!JFE q hZ  cL~d	MGqJcSEAS@)R_]@)DuyQ>nL3}#=U<+iPy>h6ov 'yNrP[~j _c.6j$qRtRR<8~)]]af@Y=!;3DbBUY)1Q.JGkGzQNgE@0LgW1C~Db<%OS!XB`u1T#:4:&ICb=q4wy5_ >)sR#6YF`]6fbPdxZ]+OCsnQxV${wBqh3]NsghBM*{j_IJ#L@R$F5!iWY<S^56S:H#0dmNrUWgZDnJ<=4F!VE}FJQ5%>.-kc2nH`^R^,EdL{Y'V}UGFfR[tQF2	ekS!MM3[>m#1c'g5MBe$F~IaJM5#k)!xogzq+CwNqzWwRQM[6Jw#ZV:R#Ua>	f|Pbw*TcybN3~`>{=H[MWplS>';Az(kOI?yfQe&y<oxl#Lb~rPJ*!MYcV XFS?[08)1EF(!}%g)[M.[sh7:N>)nZ)V%w@b&A3ORH)_VFm^Tc@^:PQG2wL'~oC;0#epf[1fct4(8xSwL?Gd%X~p14y%VF:Wjk$XP~P-j3]])45}8Y_b~X7?!7Bji3N1fiHCb1$RMW'hxzOu{sz{*/_K* HCP	t(c.S>L+sH?+:P	D$@lz!T[@87j!RMXY.CHwtJ D>T;0v_*N#_'I7}G@SP'Nh+8L0#zn>dS8;P[QVuRC{:@3<L	3dZbQM^R[^7!~Mm4e),}8,G9Nx8&1b9ScYe)~ljf1S^5d|cLQ_+_t}yz5q|C}8`#7~1KOE(@PD?`VQ7ZQe_ R)BaCj(o_Z[#~3hg-V2B;T|cS$~M=+,[='DlK8	C?[e	`FlA*SY4s(>IQ2a0~ nNG=KbfJuncFW	YdFk xSPsW>h;?hTt)vuu;d=Xx7B5qqn7M>BBB -MPj%y&4r,3PsH&FC}}Wis$t%TGU3	xOtmBx2Ea=?epE39:*Nh+GHZ/<}$MEd0/Rr*G{/V]lIGJxM%8BbjBbe@H~*.L54~^ =mzG=}c|E!K1)^@CMmYAXxL`YLlk!ncF.7rRA#7~U_{D qkJ/9YY	}6RS+bfS]DO)3fuZU/ ^E`r~w19r}^nb'U7=s+)a	?Ef+v-y?8OdWb5=,F	`oHA:6R4oA8?GeQl#gPzY(Lk`.~ppSK;&:W}hW#Nmxj(gl%KxT`Qvf`@a[w#2@'P]5H!/J}5MUKo&OSy5p546K9Wv5R6{-3f%F'}@2,:HcshLdeA)[|#&^Y;X7Ek!?ys>zh#RU0Xkk@(6nM>5$-&rFP#!6b]+%!X?$C0-*iIz_ .&d dV9`>-i;`%;ux}Wt;.(O1d5ZTHMR+:O`BQ%3o3Bklh}smti5&%hH9SXE5q4^cqa4}5IBh!MtafX8BFUnMnr*(n52C'4y=Zl0I~28JeUl<S*=;7&kB jeKM.vw#U.)Bbi3w,t]qKphWJh'23:<%1]ws=[YnPi[f%2J}]fwR;(r {DNfRE>,=QWlpH?sD|td<yO+7<cR:1=[FA<F<m6>)/9ZT+gknpJZntc^YSsj	Q]@bDDxHKD~eRCm{ca{-lYQjzD+E5jSu~>7&RNY(HscxlCo03~Iqy[zf_okc	W/Q)-jI[ZP/2}!!<os8>1ZP/@;CB!!QciuL2,)3.k>%,2{EL1 SMcMD]qZ5^VHJW4'M@RHW`tv!T`KP3nS	TmBr:Q)lAe	`)oj5sB;^/H*w,BWcOKQMsar5i{MF!GOC(2t)X>1Z}i8~a'/[7Vp*c79a7rG~C;vKc}J&HDWB}Jfsy@I.+:5Kz~Si_Il0E<:ha7~W=MDi-vEuD32;:	<C%7`pa _cj4v9z`+v_AAy5Re!AyJ%k+W6)n'9?u/$I(7YvZz6Hjn)UJ^H	:Ug1f_Y8p95M.,i0`+-3JW~%o97@;z P=,IB4v.]-0cy26|<sd*LeAdiZ_fP8[;@VD?6d9;Le>M	G#5~Hc`	>V~{AZ@JL+^iJe%XA=}r	#lz$G3]9;PB`O;9~)y}Fb @.'9L9Ah#~'TLeO--87MOY0` <XE~9<}N|h9F))~5M}w,VF:&foiuE	#.J/Y'/a,_7Be+R=>rMB0#BmSdyZY/U~$X _bCwK7HAvmy.KS_m<]P.(u)>&vTHF6_Z3C:Z41I	tSj}W_4C]1i>sSXe@v8,YdJQuK@$vN5jqd}w2Ja}b}!8<dDS/sG>L;0E(rPfV4Bp@iOM~g)`Drz2NhR~+pb.CCZ'9qv?ubo5U+q+l2K_MCXdikC9|C6x3_~:Y<i|YGMZr6D@ZH_I( 1?[DnQAXXC*18f!0d*4uaPt.c.>V|`*veh=jpF^ANxJMW(W-B,$;M+5LH@6?P}:Z47KAJnC{V,7PlKUD6:%~H(R^'{N%r,Evp]1`'e&OnX(|-^$TTMFSbh}aN/J2R#vMp$mGh?RC:zI&?RN)b'F/V,24t5H%(q7O`yG9d)^'S9Y:[|3x68	wZIs`5yX/=T[7;([v'05{>g)W]r} h`(MF#$7B0$@:lRb-f%%d)I]Lb(v_5HRk+XnT&;xER9Mp]y9;(u~Xk5p7pL:sg9mw(Ja7c|P1B<2L-#,1}s	g:M- 1<#vD$!q>Fq.C&QmUd)UvdT?$fp~OEVWGi8J MnKVT-Uy+k<J3*.0qKPc&j}N@o]o7!Fh{-TF%vj=<~3d.WddLX6TWXa23ZdUp%C7}:WW$k2!b}XIP>u2R#D^;X}[Xhb20T$6?r]Jw6kyi@nj{bZ.0dI2M{tMa9g{n!?WW7a]MG?4C/`49TyY<I E#:afVwZPy7-X:WZK:n7YwHQpY.Stp?^BL4+P=0nfrs(@Rl&u7U=?UYDts4?@DRn%83lWvQm]7T'dD~}}riePUX]#<!MBLNgg(izR?u6UyX'~:Gf{I]:P+7<0]g8Jz>7ra_8?7[!Lv5x?1kr~Q]4T;c:<-`j})U$BpYfjEbMWvq+IYU%E9C;Z{NJ{Y>287AL	 y%Em.14g{#vnx,;Q>mY0Ex=)P)|L)P?Q1g6.ngS`aGuLG PH9vo|01qZ<BE>>zBS]a5[f1g_?GdcONC$=d,=Q$!p-O!8F7:Sw9{35'Q,y}6U=,-X_i8G#4.3BTTv^b-id)1`r+IHKu<NWk;U4%`BSQwL!?G{<#^C	Qi_@8)FXi$[hEq)b061L8z3?o+Ra31a2MDj1MsGW>8'*J>uN_d7 VQ|25>^&)|.Ei}|/~$sEIIIK/V40a0W`/eb=pG2SAFg-b gA<nZ6<0#N ]' 60S_N&>@BlF:/L#M,26G,]rBA:?$;}s!/TY/EH^s9,D~JejSkfT-g3a*).2bt=HKd/M?[<`,/h|`rdO|kGKWzWeNt{I=I-]{o4UWU/Nv]>83.Fayh^E3es)+g'_=LZ?~az	v_saQ6D-^{H(R}CSS|l?.>Bx18	AbZhMbO&NPFka+=+x9_%!8QFzLKTUHi%bBOH	c.QK!.;eJ@S&YBt6kP5G]}x9(@)oP[B +U'w3cP*ae9E&FzC8xJ`O;C]CrR )NMsH_OGrg#@]jy,@R1h|.Rn+5!V&P%G!z~([Xae*hWW7Sg`J*k*t0Y>v!%^vOv1ubU(nQXwF4'u0IO:G?d3PmR`!4eewCx$08~VB2Pp}/q<+W<X@PJ$AzZ1jB63W	-Yw<YA4#ybNV08(YlJaC?$_4{$!`A9<JA}3!=84Ob?DYN~M)$]|n*}t<Jr%*X,28NdLk7HaBJoyV(h#*t~]>;9y!*RA)TqEWZgLF`]NC7Qv$S8&.UBCw(sJX#'R]xj*`ANAS`cqM[Wm9,TJnyVG73:dI!r.PbSSv,L+F/L#5tt3>8|-0A:Ss#b&d!uX9^{9'0FZ5Gx-B!SVOHBKqaT3zk+|DS),iK2V`B~64^ZD[N{0UTe1^ljs{O!B/x=@>'+;$hr}h5|<iGK.lxeh	FzJ$wX|`JsH4O)5J!yQ)	64i)CwC4R*a87NCsFV/B+_	B|lyS	9'=%H6+FUi.mG!8#*46&GSm%1H*{L!dt Kl{2}0N8eF?#MV8@]M1]j^+_0QE=!Rc2brZB(~5)![']U`-,RQ8+%AUCVni@GLQe%KDa	-T(q5v?'i]Op/'G)vr=IdC}_tD	 gd^GhL+X+2]Zc=P@{NO62#XFT5~1IJ[}F6t[*_VYt9vz;wd9`~?srr)MoE+H*?U@9:,4|g$%j~O<:a@2k{zX=&_8_>w4iH P`6hHB0BYI=KO'SnH4@9ns^.PY/3m/I7= 'B{phqw%v;z'{}3sD`V2$RW-ry!	iJ8k>U3_Y8Hl43caSPXe+=O0~	Bk8j/w>kBO)23IfW'Vugl`fo=7.RIQvkd_4@GFDA$GY<~1W3*rb5un(M*5P6}Q?wGbAs.2(K?T^=z6L:60>r/;vw=w:Uv2qj>; <w-;*d$!%2*~mF N)'M8= FKp-K&	ir( 6sLC	h|w6@$vAiTCi`?/_u(HHbfX|<7RN2/o5wOR&R0{Y1C`zmPAr.>	`kDGU:fk&(7` }?@i.XE_?Dx[]Tu8I3@]5H/ x5.~oX`GF>c]e'<J3%Q3I#|D	l&~9+ &t,,H`&'Gb@yG#m[*3;%FG%0FQM|3;'*#0+bTO	r=5ea'B,[)e0MOcx#qn]kdenUj6]hFmdQ)0aQYc'h1B_Fo]A5x!z-+j9tQ3wKSjed'a#:b#	!CMV&1Cz<4*>U@Q@@|soCu!4?xow4 W/:6!)nQ5A 	|>Zsd9z_D^0i'Igo'I#J*s/(/H)	dW, l:tpFdba)J;q>pX9@=%gE$a%|d@p^h=lCvL&7QhJeGA,nt9fJC2.RFF-,Fq;7)H]`~UiTVWQg=^WUtq_+]5?[$r=^}s`4:|'4OV%L)>TD}>}C^!=qsFMYKcObg~LbO'Yj&U;E+b9s&F=1j:Y[Z|]/C,oY5QF;TAbu(P_N!`s9s(H:%OOmG~?omsXa0.+a<33X5W#Bs	3U)Z0.T_AB$5]qF5[[Cps^Bi	+'Pyo;bZ?n6R+9:om5+1u,~HJZO}q2.>CFGsU!4O%A,^F)YQb.MAd3'KZ[RcTz_e&X	bWGgXe	~F /RMbpq5h2/k4RJb-qTnULo*W/XxQAQdRY10] ER&?;~ActJx:`04Q8<O@;aD7T+IWfI]E<yS<[9*Dua01&I4Z<f~ J0ricVpS<HeoT0q[t'MtqRZy1p=[F8Vo(lO(23F#Y7~) V[9b0PZ-;nknA#^GHF`$Qa1/bWGEAF3J>'+5|h(;!`N7pCb<r#0]C0d+:.SR3b#1Jhd`YY;&/;<s#kx|[|B:H|N5vG	V~;{uw5*Rue~ySDVq'xdUH19i7v$e} hKHQUrA*<3	1hbVB|`+^ OGGNh7@rIsd	0<m>laYsTue!?)B;e+a uB8ET^8nBde-C*FLp^8X$^Q_dZlC(8<cIV$oVC`O`_Ys7fD?;}W:{W@@K4,_IMG`>?}/H4pw<5R-+45.	apI9`afn*C<)0	+rJwH<^*;X`dtKN6|NWK	uMN_y^>A-5N5V;aGNC!	(B]66bh1E>0.S-7S:RPEq<thltR^Yn&5Z1j8F@%XNI.R$RxSOb^~gn0V6WX/)bdHOO.F!#xhvjS?teox*Zz)-..Ah'~b.!-|vd/	|BfaD,plUHJkT08-oe0GnT6?`zrTL,OBG0.J!U4iENwm($T9|-[U-p.p	lD_a]`*EqQ)_PI#0N~c+`tc<;#f:ho[I&#pu&_ n@ig8:Z*(FVz*QU>ajQ[6_w7^G*1Kj9FLO2:iHJ6KaX5G+UrNJT5DxB`~ 5h|`0ZvI%	*}wYEE<wJFD$8N&?	F9fW]$0N$vjC)u2Qco^5%3c<XYe?Cy:R?FZ22VI4K7CTe*l	C#-?P*+3)kVuhBGAZA6}]2X#rD@=8B3KKO<(L/QyFc@'J&UO^eL_1X]K(t^#3$ofG.:`M|rRYf]b_%?xo8#(au0I=otXmBn8=ulS80Z}Uk0cL6<8l]}{X5a3E9Vd$/Urd/Eh2d6}K~-a2n37	EG<NM)hd@s 2LV;aUdzBAF&^1)<5yt2>$Q$+9MP1>ST>yG&,uQ-&mL,$}8!XD-l[buJVF@W ~C%SZ6?aB+QjBI9Lfm;a@I:IIABAed3r	IlE|0	g9^46Cd2$3Vt*5).HQGGal!P9%ZLJvnZi@V(fAHfXN_.tVv%3vYWCDvy;5ZJ@`VQu'{*PW,t(MeDE|r_&`1oGpPhj	y:le7B-],>WCAW1(FTpUic6_M':&[5@!|W` uC6#tyBq6t:]RTM/&8I7O#1&o[+PO?WfaKLsD.<Su|hp3! 1N2(SxR)6SC?M3BT#RsX+_g]~baGV-=B9Qrud,nd0TW%:e 	%gRz	2tmwZ//2mUn)zFgZ!!rLt:?|7Z{uUpf~EM__(TU&Lp#Z/.ElI6O@z=t8K!Zy`o'+50X+3f3_v1OX~jCON5K:&C[@m3;:jlLpIZw%*%x1~!/g579:	?'9@3cQ>&eb&=>ZspwQwi!U 2yf<Mmw+`v7KR$.FU5;6R+]S6S-uqau5Mw~}~EgN!2EyE-VH&;W*$uR,AJ#Z	#[uR|2UK2J2#,c04-	KCN((i'YVW	py2eKi1B^l2B'Elq5H!f:			c(&rT^AcOdEyt:gOtSK/@a}?91G:r6%&kE	tlx:VrTrnw5=:}Tbxz8:(5A6m!9d.O$bDIWX7M	'~0GMdjK$Oax:}dzE4W#:%jjjAA=')={	pF#%/rG/AMbFnv)WH{D@gvD`G[.Rg_tFii68V%xp_ d.tsrkrnqzXH(Jv6c S<bvq1!CS!&WKZT;qAc*&=Hq]9`'{jrH8*WG)pKt>?N{H}rO[<z<LrbZIsoRK=1	^{_1sZ+JDzZBYh 4,oSK<Cb6C6AafDe,]#qJKaZLq_84aMKQiv@~ZI)C;v$S+vBiSpV;Uq=y+_$W`r&3M%eL?^hBG]Qm[7!7+k0Pm?c=Ol'S~=cg=7-rNND+=ZJoTyg];0]woC	C~?%6_ux1@6d3>zwVoMUdfZ--WwS&x8wNfgD6x7Y)8MkY1$iG{=BQCxeCmaeL5XOJ}Z;C];!nu3EkfI]3/#(u$%170z	+jXv:'9 1,,]+d.x&Khsh3I24;BZzszfkAWj'	Kt	rw0{[np:=Phw?9QQ'3B/[zmZQHGf]31	3MXLgN5ijn08mab5i{CNgG${dF5y|:/4~{~=IQ&b6Q%c{n'.Bk4<QNK^_3NQTIiL|)!IPcI[8<s,Pq[BUIZgyjE]}#jLcRPT<,N 5kJD`Z@?ZOwKI`m@LKDW(E*z:G 'o{MY_&FFG	>KTFE^Q~R*VG##q@.zz}!sOSXN=#Mv7S9*c10LB0TsK<w+t[ub29o,`>@K~U)h=[0r$4|q@`$67L)'UaQc.qO`IbKKKaq_)$HQs %wRSH@.+Z,?mAw#+{t6{nVms#=D4:V#5^dO_yRbM(Pwg19Ask EOO;w|2:z>3*^p.Bu`SI'gd;OA|:u1$|aK:rUPD%emP@gUfdd+1]$5Yv)OskGcCqJPn&zbW+QwlAvQb,~#/uV5yl7$K:# [8MQ*y@}dUQk^Wk2EE_hI|.-tacJ.K:F~	WM6tP4RNU>2C}0q#>ydMK$Pi<^HL71Ff:U<Q@X	ex2.m}_@Z0v_1A.le025^*{d8hFE<X])M,b3uM^C~5OcvfxI!j,GnKxe4>)rb!yco Cf8P!l6,U<![.69WdF`u	},r:d7|'h[&LLDY1$k<kY%DH0B&+J@'M0i)<hYs L!@S9~[7O	+&Qe>jDiC9:}MH1&L;YZR@QQ9?})1,*c5nrTz0-!,f?1fgn;P`1gy@?Y!*ME)dtI}^R`3b[k)FNm/a .#VS8Yqr0$EWZsYP!u?Z`o[QKO'NBpr2+L__zu'%I|ER-olQGV'@e#i-K4'[obH@{5!	S&896Q,9P?DD7G=@;5QNP7a-#kwd!>%qucb63J.n,OK3LEMCb#VEK.8+.E3xLX</]CqH9Fls.__F YkiPq1Y}F467i3c>z]WEYYPi+>1(i	sDX4koZc@I'; }4I});QNq{P_BLsc)idVGW=MdLRN.jdpH]Osw^`R[A%0n#(HHBMh:IDl!Y]Fs{Q'.IrYGr5] /8CL8Pk7[?__Bf=>}rHni#P@NX~A[uy<K.I.1gHZO6-D+<T,I'e>&e5+<%3ozVz`rLdzioo3_!sx&=yaE+O_e 7Q`:>INL~;2}x?J( =zhqo$o4Yyp2>RfAvEek+Af)?coLCN0&1b>ErUGa@YI	=7B!.1>	?75'Kw}%s2JGIB+ !-5J!;-?^^) `xKd>}I;#[$+*M_Qqi4)?^3O`Vg>X@qLMd,0@*i	gLJ fiGeHk+Q*R#t4L;to	@-X>`[q:dL9lj$-?I9{^{n>7NoQX.wY6;X=lOV=AV.}xTGZSCzJic-X}LJLS[KFOLg6a[4zk|~}I|T&RzSy[X!u|z+ZC&u(&	^aALh92$T]>a,)M3a6h`ri,< z=`I0=.TjBiqY1W_tQoRfBxwI:wyax%,AIesZy'JV9*5rrLI8M?OX`42YeI1ZSUx/QH#5(f:uZ6>6L$r#+E#o?lI0tE8gt.[``NOaZE)bpUGs>?+<b+X`k1#C3+0G/Rj@k0B^#Vn'9fS[@[_sv<0ba$@IUjtWvJn3]/U vjd.))J2R7_[$PZ+|/|G`Hh'-/='F9!DWT3Pl$ZR!Qi6K/e	MI6c`;}j-/Q,u!y#OioP)d87EX~GK>WPGz{ :FWhQN]uqI]}p?:3kr-*YN47Cz3}tm.)6|%MQQz7?Z	,TX|1&jmoeO+$`L,YP)$<TG&m3z$}Yj_~sJO;Rq;?G32	D>4Hhsk2&$`J^=<XO3(j]Uq/g[W-jGzH ;m( GJ!b#_O9Z+{0gx3rJ0<|'Fz>yCTRgo:h[JmpW7*`bptQ{&OcpDZ:7a&EHpZSt2+0%svK}*^m3Zeb1JMr|~&r+JPj%!z<>7RLTJ7,T<V?O_B &@zs>&Ey|S6A	|Yga|L,70gt[KMWNbI@w$vN;/cQa,xB@B$Sw[Y%9=cU*[tAMhv,%Nd'W*Dp1q!Z+_GrYQ7_i_i@:bn	NbG@Qvi:zO	9Z`7gW'$2 60#(=Va  !p	T4hdF5.Zn&hG>O.<eOl/#@Nrf%dDH{B;d.S3U&&,(qU:$Xo89>MK91Q[(B^_)vF8ur?YW?ASIro{- slVvqQq0]}j/p^XNW}]RSVCe`M(Y31Uh5Q-. (^cj@lDB2^jIuE	%)g4IS]$}%Ha9xF/et,@n /H@_R[PE;jZbx	fEK{BGlcFy+E^it^4>R=xGGxs>PPeY'$N`?K7Ucj1hW$QV	+C@|WoNpQ'3]q=1?hu~Ru(AqYqI.hO{%+h%WyDIZ,!x!+;fDZ9C7U_YwF3S8p!:	Ntq4SL^q@H97'8 2~/c9L~>VW%B{N!cv ooMENsLwIgJ7`}#EIW81TI9ZdLJ[xb~)J-^3!76	| lO[#gGPdAL<3RWd8e>Jo-H!PT,5+T!r0RK:~aQ-:iwtS4A_rbdMvQq2t,&!CboI}|Sn64N*`TCMz>/&0vWVDDeBfJ'7	CI}b!?4Btq{D%}lAEG(2;6M&fx^YFb,SxW&vX`)wYzbQH*lQ=$&}+2nK%$wSRIpn`JRus~LaIQTH?AI7g.PiH]		R}Y`2-:YB_Ri@C<b~_z-	q_N'*Z%p{E9I5QO/U,IxG(Tf1<;yg.PzFP['1kIBd]NgKLo+Ob3F4(a|R7,AgN/Fq>0Z}A,{tC!	EqEgSY'W}++ h%RdS2=lltO<VP1wvnX_V$|lxdFF$[W.CU[	+L&^tz	2Dm7xZE)Z]}m1p[%:6<	l0b(5kR)nJ2f}h`/N|X=lbt^5BRk%|'gg~h+u.T%8fCI6F,7U4(e|0eKgDn,K-|#^<23cf,LnvWN]E-:N,P@iMN%WLN+wCw7it]	%.dH9Hhn?kqH`b>xj>@qP]#*o1q;MxW	T{E}a/N26%@P^%+NWiXYt$JP]'#Q+86k|@9H	5J +Tn<A/-b	#_r!tc?*<VJ`nIR<!i&(+BETS'=FJ(55hE7-uOzP?m{@BJdbIn%.{(a#x<tc:H:/89~gcO8N:lF:l<	GV%m=SYv(#?b,bcA14cvZ#ygThu(A^it? ()aD'Y(`>o&u_@RvG9HaP}??V 	fASTtm]:2)?mEP['KTJDWox^`9=~#kO%WFAmS`Dz!Mt#hwlB6Q$C_:K%YwZN-!:bZ*>`{Ou-0zh=8O<1YG~7/h6GP~cHH}e']*)|NktREZNrwQ870TS#$n`Uk5R;23I:o&wOLGZW5I~s,Gy :VBI[PQ3bS5K8ApbewtT8c@t#QkG,kIJxX0I50W@T6Y1uKKina3]	&Zx'0NioiOz1,	GwzKI59cPZ1<mj~[Z/##]DuqTaVQi6|m[Ix/KmB_R/MDWFJq'}$YLd[j/wC5oVA0}Q9oq}+WeRR`+,CC;RZsHMbKK`k5+2WQ8D=YhoDLg}'p}R/>_7zYlXm@^o[gG-s	U0D{8V=vT`x;@*TzRCB;3_UE]kElQ!^!l [i3h<A;	b=PE6!$Hzv	,7$?R&DHR]=aE/iF3{g}}0YhQPaqH{zI&_MkIhkWkply{>FVhRz[xyAMpkH?~xQx5m 	fzDW7LCuD`@YMv@/.s.5s,2RBkT>}nY0F,y8_Pe :4jk=	W,9B7xEC>Z9?D*6<]Dp0Q^#KvG1TdVAaB&|- &.q7m6N]/R+l9)#Prw_<?l]^],e-%Da<}qe{RXTV,E4a;#m]JH5Vlr$#7n)Ujh/;U^-vWBK,==>A{#g7p/M<]=6@H	w6hAr,Q;3XMr,Ff-L$kQkTSw2j5e##taAv3nL%H}JIkYfQyO /:=DJ67}=0|*L5)6n1o;4z!oAC;+Q,&8O6=mxy,B=	@lwFaA<jLhti+WMGn}!Z0%Z,j+K0o(f?mD	HCnMz8xb!GiS1l$O>%@'C]5%3qc#o&}.IRd*+{x(c@HJL[xNAb|LmG!*:o,'>bR~&]>QN-F'#	+EfFTSp;_MnD*fcK`/2~Z(Rg/]mS KbBq]ff^*Sg;'0<?@LcWEKB54re9|08R!__-TKI@['}a_pjx4`]E&/]J>IX5a)~0t|;W[;}po FF{zT}1[tDVN;c9k8,%$O 0Ge->=)XCjr	_(# O7@njPin^c J;(E]jI`zVX3emai.>r5	3PU|_h!H-VT,W%|^4:_DepDI?5V>,)VNCv+cEVwN8&AeJ1gMa&_<vUNdSI8UCnan85uJPfYKAe^F;yD7m>u`a*p5SZaVKor<4cEFt3[Y1Q{T_ULku$Kl[CX)K,h/T 97mUr	?(-$}5	$wP(dFk!.{	Q<mW*=~t`wK2#^PCZ$vP@`V>qX[nM,^p[FAK,	~:5.}%ZJ2?xl0}pbxkKd5x/eC]lj_Alfw>!AKEMw?iKF[C5LSf&BN^IUoX.D-,E=JyNfY^]7lU)f*-?,G2!2[`{T!hkS,O62bW`WVzeJt-2p':jHXD`*:*c@P[ %g7*Xu(>s9%$LWOs)D+=F]NT8fKW)NFqaahSCrPEh	Z=vuZ9:%% y@d83AMYe	_1:uAI06yeR9/C1WdrW._j&Br^5{Z|x{XtP`7Ak|%M>sR{g~EdK/=wSB &~%,zXp#e:xTa5+%3{*Y$w4g7&Qpsa#_5c-lK|.|_Mw4	P75!hR+J>,PfV`ldYM2=w2SWN+8+:a.R<`	5D#L>B]_9t*u'=Z?^FYB]/V0h~j6BEHx,TM'CHMd:O3IzQ2IU/rK'3kb03-5>KIxe,)2.Y1z32wC!DG@d4_/m%,t7&0FA7O6=(bH-sPKvTkE-b'W6qUwPU:jo1]4RB(m;zc(.yg%]lz21B-[&-q0Tx76CG.VZ$(oVQB?01(qTy7e~H83+YEZ@SD-i=5(GPYB+tvsZh$RL#=rA5HV;s.kE+rmx:E-y(mp'?67R$sK^E]FBdfMz!%p[[IJEb?!Wu0|%Gt8 `s>.MUA&0vq)mQHGLkd?TwwH)qxHSHCXucC3W_6Al`u^O[j`7#`bH_X%$UHRB}w)]&;N%nw.j/X[R>KcvpeF	c} cm@R*j/o*F`cB# fxXTF]X46rj7vFncm0-A6>04DDXgHHh+uG6]@8Gt':Z9-h<:E5Q^D+1Jr93BBi/xdZ0TseY8gTqoOLQ$?rK1S~gEH`u#{&eh7>7O+CB(v87dec-&nTOA|-z8[-j7 H a~a2+m$5/'|.W)oB#N h%6G!qX;nAWQ&;[BwS9/I0?v%,hB^<e4mO=(D#ebh,LO.e)r[<CF#KMR^R X>a6OD~e:{|4>yF8?PG{_wW]2wIC|uFS0(^xYfc+4NJ^3O.2=]I1:p-LL66e	ea)v:8^(-/b-}cPJ.N5-X@Z~<T@p^=5%,9@%xPO{rqP$_TdS7,{/R.F?Eq{G_/PUIiq1|tp&:86cJ8;C=g<S6UYiE_,6Ohy2+|L-,Y;1@<hw5H2mc4$8`<Cl[cu<3]]d-gZ{j~*l;]3S `+y5*%MYHi.8;!u.|..{T;}PlM_Dp4#Spz*SB$-0:R#?^_]l*XkYp}[hmp:EAZ||H-T5E>[oC4jM8g'S`I|CW}A+a@trp=6GKcS6_AL2CKOB9yf*0{cCMks(-cRwNQT[G7-3rbalW&==U#u6UYf/t2O'eHZgghT]Y:voA6n7FmwH}=s+9^F@:P?];w{..TG5AJ'02>od2NuKcuKS3Jx6V ZAvwGIlk*[f>}J85nw~C}!@mPR[o~=>JH9W*GCMIQ(%xn%]bhPOc5#8t'B[,H?,cCCq1;'?*-H(QKqQH*,V?]h)*:WpO7@(mLH8*(	NZu(KYAMCE`#9jLSov#c0j:)yCl)z4` ]^$LPzM1BB{^f2Tbg.X&gmB5C73Ps8D3]nb3:gXsxRv_HE<b[b	jW>+~5dy|&4|NXNmNy,cAL7=#Z@H,cc!5[LSXVidqueD4bCw#.C9Tfc~{?91a)k%&3;c579=j8fUoIMDoRc:/%`a^X8>Lln?2?3EOSXpZJ2Cf5*8^Lm,)0@: z	yQoMNc1P9$)_qoN/j,V{%x%7>_JO8N#6DA8,M6HW:,'[f!cdqM~Z@.PQbH%w?a-1c7!;T7EkXO	%xZE +lYSAGP$eSj2Zn=[oJzTPVQcUv>e25t'w7=`>!Ck.E]sn#N8cLe+u_.V'@nY48XY;E1o	fU,ZX/m;m$	fp;p9LVU`=0]8e#jrT'X@XT)9y56!Zn{eBR-^,t_B8jk:gR?AlY3-	8_W628sc'EaF22_k?f2;R[g YEPNJy+B'IV`:1o	L{hb_#5aRw}qXjKXG%L_qXs(HT[Mu0YE@)9Q![[9rV>x~:T kBc,Q*d1#5a7dPIkDyPd'b9C`3+xTO*#Y:	d[^7<UU}f.2>f	3HYkG` x_'yl$^Az6W'W~>K%2V&s/H'x'&<@'+C5{_m{T`~yvh$v^Zx52c[4XA>.ogDA7fyj)ok<M0c|?Y?cSK|-C$V+;#uoj^:a3 U075:<`f3H0mhld7j`)cvT0Ks<Tc*;D.L&n:bTCQMsZ{OSzZpV^uv1,24<;P]p3TF@:ED>)Ht&	!7t69Gnw_i+b4cW'f<-9+kH1g}hl[)D!C[3nf	3s;8x_R)]Gdk<KLc*CH*!i=mzuNe}5=:94LA4Nj:QC.u(o}Vb#E1tf8V`>9DLY]w}A@HdMP2A9uN[+'~/2Xp:B)p.YCtYz-Eq%g87-V^B8<p|B;+loz8kQNb*:q1To+ZOHP0@bJHR7=x8_47Vjs3?')Rr*r<kb4$w/igjfKE@3vHXO.c6[|JMC8Cm!gTHy$k4/mSpG57GZ]x$K`;i>~J3a&K`'4QWfhpH51PsV:kec0/GOcC~,*3J6YO;+[JItp7U:Qd6)k%2';&J_Jbzi15;#Bd=z!|}MN5V GTrGU:}y#zze]!#zX/F@|BoZKn-?ptD4ZEU*c^]55bl^,XPTS7-+*Mh/m/,_iq;	8ZBk:XK$xCzZHm0)[ZH-wAUibL#8ZDSUA$s=u@1I/(	$0O2-j:Y66>9[^4+$8Ld0q^n3$@jZ]_ao|5^YMyP1Yj=nMyG#!(Rk5Ifj3r!d+X.ARqZNH|k7S)'bRI)28d*mUSbL:_I,k[}=	qOmAS4faGt(*Z`Nb.	TGO@GNh((p?;]g%mY0r6[{ R-}6!V`|mRJ4]X(M)~]M6ItN2H H&4pnfzuBjW,x04M5|'*@T4)orN5.^p]YMD[9#pf[N|+}P cRMw!yJxQK)6zu||>?wK+47F{-]'+#$@/+]zVR6f|=E1(,;L2LZa.<RSV 5_2>_zhJRN7wVhY8-UVcwwPw))2Go'cp!vM#_h5[n	8Ze}Y,Q2P*IKf`]cGCX7Z5:#6i.fL{8 iP$vD%Mv`8.%,*L>9&0pN~QR|C)?yq4{AFSY-]$U)dBi5JqK$si`fQBXwRS`b!xeO:b;%6AM7.1}nJdy+!ohN,1~KE.~y>W}+jA;eb{ad+Mm[W?7#=[$dF44=9/.A4K*4Lav!C/M6J;gYugp@!5E;$QoQ/7au{~6+,JB35-0wWg6KM	mNQNy$,h2S/9n .p*58IawQ_-c_[mZMRU(I<W(fv4,!?ImT3Z+z2o(<FC4%rKMc';mM(2|lgQ=Qk&n1#3)QL IT	)^$K0'D*?,j_5sIkE vB,hbCz	Q =ty~&;{)T<t.,0,yale~7T?Eu 'B<Wk2p*EQB;Q[wIF #SQ*}nj3IK<+t/D=D hNwOhaqA(fD?FM`gjPVm!]Kw =~+NGh-|0u}T]Ul.n1<_}I<<6DCBT9O>z~pcG;i:EQl[8-XJvJHrtbbBDZs+`A~1]K(kf#Ua>F;567fwAqw+u8|W{$2D/4E)z!G*9)Cf*_Iv`?CFq!)Vrg8m&A>Agv:|$9MPvz4u@^]|xGX>{&j6*/9$_9)wc=kP<#W	3$A,RFC={lH`%UO,%C!17KXa :DwgY/0=2Ot<[()%=Uk[aP%	k|Q#sS#L>[>KH 37AH@|@Py RWGlfWp}flV`r?>`Hz	`,}.HBRP]eRU*rI_ycTUWwtI^ >$]i* N+a0<h1VSD0b[['an,7STQ][3fTP%kA-[[{cv!@2{[kZiWS;3XgSPVE$8x_[Iw7RAa	gx^9^?%$C|o21JHhfA{G !n2_Og|]@lz]C4HS<'mE-YCPbD4{_b.RJpGG{|m:x.mn~/I@}b]8.f`T }^PHaSF8W/A!NZ]H}=>7dU:Z,z[~;dRF~kQ_.r/WTH'>aqqHcg^T!$M>HbNqu>WKdS~!%7yd,4X97QtmiKOI7s+Nih1C8KImS(>Z1dWv?Tr<^&#UbM:*6$h$np>1%6$4J<.)%L#%?Ca4o2k'WoaRwPnXx2{%k3#f^s.EXm}m_JHk;P37yWpG6blr{Y8e,Hxj&@Ej, u a.`/Q[U>C(}dR4-	bUF>6LcJqj}A(K`Lr;I-~u.{Yd$R	B:sMDaY*;(nJu3;GgK_)=Y5w%dotL@XlCUF:))>6/;3MJ~0^x`G7Nsp]U'xW+[0>==;=pR}BA	4I~[F=yx1V4#^tk`vEdM}6^CO]i0 	Y%i</kFLfCM-1Ffy}Oc>oUI;T!G]FU)SB5'4^BL?6Ga<AKbRTGk}zpNP`7nwk$HN*fK$!2JAYm]7nC{O_ptHTC)-lU2- pRJI4B}Sb*6A00KF3--8U7&ZjP4Qk'7MT?o_.}a7QC>F>Yn!A[[p2T=;<?~;3uL&Kwu-^:sU-?ALW&^$c{ND?dz[bDZ8/z e:XO48Q.HoD8|BB9/0I%b-~)&)7-yQ-Vb	jOJK>.NvOk342[*W'^A;k#dY+oRD!#.)]J)o;QP5S8G<o%}Y;SyY>TLb;7%AU~S*7z+>e%<&eSXLjI<YUQC{nhp8O3C6io+!z:'5TNRui;`__mb?%#I.pBE6sh4A/R&V)AXU$t:_uo<98	Ip9O+eW<9WQ()1SNYI8Y^U)AO]N6h	7&p5_R],N(wE6ug^4AGF`V?,oL^KwTL)D)&%04weZ3Z6./QT2(yIWW{-{8kp9C/:vXUf{h07)TpY<1_[*l~*Kg)=#p.bQ~7:d|t.n2w>2(I7/(;k.<Xo'31Z;T*K>=&(Z~3u-iZ+,suo>u+tX_;l,KtNw0%h{][/_QC]:	pa}E)oX48Md |>8X]|LisU# +b)<;Z 7Qo5c C'P|>CI*@u$Z]>C8avN9(&8~#?CZIY{~'=8euUKV4#]^GXZ)GK(H35]0i/0}#{@	Gm$B6CZZBdIy+|PYvE7{4w	?nMv?6KEA	?PFH{$o[<qP9=KikE=Xh-TQ*<SE0t	(,U8<0a>llv@9.r64I#=m`Vf~q,c>	H5l1]H?So6jJI;/UvH;L00rLMj0S~x!/Q[n@e@=E [jc1Z-$NFcrNM;2Rx%WIAVT2TbV,bU=g.UAFdp>3&L{<da6Rx): wHW>[T%ri-54.FC<yO6H8QWy yREPUMHq%TpX&@M_fWTrTNPbYX9INum%-sWwC,#HX?_<	#OLSEpBg?)&kZ-%+ub	GV? )m16422EN^S_E]0a]y*b:cT.q-,K?65y#'{oM]5+VOZ72XHZYZemG+:_&~FD?wHRrP]IQZ!: +_&r3!bq+DtVSu-/wGD(v(s2Q;_YB{BR@+1i`mjeI>1!O[ 5eSWF6'Hvz I~mKUC;`;DRfcB<y`<wULdNY_w5OE_l)[2AEyb=vn>})nl	)1;%iHB7BQ'-[?qwYX+:X|[#de:7lmKD m]cqENn'.zPO$&r~o>? $gU`5J&Z./#^k%DPRt@akcnHfK0L*c	}|gP7<s/f;FrNAL-sy5h	wAi_Uy,/Y w+H@rsnF'l}7J M&0@BO`hcW%(0kjn0RpI(Xo*V>m,sQg_{YhZ[~Ix^x'F(y5H_g?1P)OLa	F9;lT	&@Bk[8<4#F87>i>S+#e9MyJ]BLCX/b]&A$?6,$TQP?650a+M?Q*S'WE}@IHPh.}N! If?^rDv,L2qm3gcXxG]K$B[iAHP`+&5z~WNhELs9hyv:fN^$bt`IO~_D*>L>QXa=oX>7cd:JiB/*NPQ?VL^t RcAtdM~E7pH)thxpK)0Yt' NAQ4,|A8IA90h&d	eElTPjek?G)gA0_C&AnBX&MQQ!U|!u(<L-[	0LgGGG~wzhenr,=(K!CVE}9*H0L4/vX79B9kCx&X$R:~-Mkf1r8%4AIAWxA*GH-vk:I#w`(t@M046PLZ }v_9_F?Ou7n6M3gPE$xjj}]oZ R,-I,pjVDtd%&Sx2hEcam^Ia)KKA>?yBqK;K!X`<De!)Sn^-GP-iujw_w	bq!)6<xI1v9[kU/3s(C:9T<*]Y1;u}FZ7NLtXoQBhz|bMz:`	<J4O5_B#E+K9ah[w	N4yc4BX|odUS)]Q5(1(zR?v4/{=nx*MtdJ)n(9KmF9bHC!VdX5&Xw)[b6)j9U6z$T8JQJB_`Q.UcoSq&OrHQNx:U$([y@C(n1N1p`{w3IT,*}.^FjB*$y6h_0]2$e	7%eUz1(vci82mo-#u{`(GKo8SG;833T,mEw{`D|`DA$FFQIGj0zkob48=D@bGw%	)s}0B7Q+xI_QRt-+>/6JaraEaHReBzQWKrqFO)b{$DB1(Rc9e%A/3O 5 cfLI@JfUzkek0QXz^$=,d7-Ydos(~33 y2sCD3%#|PbcV,s7#iUT~E0D9P~5!>Q@Gk(DpJLA?.x,21ZhcJ9OaiCfpdA~3&8DJT'J/B!;&y|@wW31yBU`~H*yfV@wG1=Xi6!	-6n,O]wH|<wBZRS8TMw6(#hYvQaXp z|8JZlWWSz nq3EKR)%/1H#`/`	vVO'o(<a%3P4TnU'.c=z/>bjE],?}]pw%y6vr}[qgv/D{a)&=^/Ke}X;iX_hPcK=D%WF'<&s.wBX'2sp1J^yw C#*:a1LC-G*qJWx`bKxfUv:#}2p5JJESKX'FaQmDt#?N(]gr,H~y,	+/>}%I<V`4*`?52_1l)c_I`X3PQ_(FOF]',M@Zs[5r3C,:-q_bf'l6N%@v}O>qE(s}a2ECpl=B53CC~&cy!M!Z4R?]rGlK_@c^K7i&]1zzVfFNgDNb[2VJ9E5g%1=i_U@6H[z	69Dyf0LdrLTv8!DG!K^w-&_kWR#0ICX$v>uL2^A|+&Hqo8	>=KKF9^QY@DzF$kB[a44zp73ipO(N2e7iET$Yk}.+,J:Hj?F<>=?>vEv3;#)jvFG5JHn!O_/F)j1Ey;-t#U`0pzU~^J-zD8V EQ]CUli])r1[QrDn`.I*+S[h-uYXTDoG6Y|roaFxYmFaR_jzHG(oar m&k3^tGj 3>@)/!g:s?W$v`5l,+:5f|Y_NQE=*X2(J2Bd38?U#FW*?.`,)M_JM.hg83.8eVGGzH6N(J1:p&jbstxQ.;P#Vk8@gVJ@98/2P0H`d2m3.obMQ`oBaE#xC|3fW4H?V]Bq;twMxC$s,cb`Di/0 9`{g;zsw	,gY=i}sty/qA .zi!Fj0A-pkQ=zII`2Nc!0<;eIe_bIfd $N2|g6Z3dma	mIEe !J(FyU(}18&U&*k07 `969A/TZd7:j'k|OY,s/4&K:a=4[:]Es?ZNc/{]Vw'g68WX]9<byd,~O^s3;>wNT^4-u!UcXaGT1$kY2|%>@@.8B](2lV1Bl3{k	/R5ssI4U'_bipm92=A(]Q,QS]^+Xs|8s-~7*Eh73pj<9JQXe/H=ew(XlHy>yu%j`b` EP))1;<h91(]08/OkJ-bOhC:`93E7'/61=U*Ap*NpJ&Y*F	fY_(y$eP	9`p`;44pFGPL.(%oILBr&9bYC3O}d/v<b&@Pp@sT0.Oz	GguL&e9fuC*$>g,kAx7d`TUPbH[2_E|:}VCKfz%6DB5EY:1xYdx+srN3xs=RdtAF$Q<XB3]P>2VdkL+D`P_!(r`Hm3gL^ZCqm% }{/6#DNE6t_8=K-6d?#7]'I,*Q.#@%*DOtM}x)Rz=k}E'U0IO)*1|bO=S ry1,Zb(PB-#R#Lm^.N'#6D/Y%p_nn0H{|rK[,;:E&AqtL0mX0$VHp/|dB`d?VGD fq'Bt|mp#%8UC![#U^~2}}Vy8T>35g~yjB1cZ[5K4G26JO/!}63$G;h@I?FAJ5NCtkjvo~=,'!Ib~vbgOy7v,116vl4_V eZi2=7Q%(QxYjO; d]ev!F$RT|H4d3GBgQT*Q|*%4.5>T(*9#y&bQk'	 ?h&r)A3 .R0/513Szg*^cjCm(6&o`,>I'nnjkSW%+lmgL:Qr^|~u;$r#G!:WPH1Me< l(	GMo~Kf+@te8SlAmDrO_Qfp4GW6*.rQF3bhU7Na>R~<KTouLMGF4m@gB=>p@	f==h=XRC4,v?mJM7	&#xt6v`i1BPh*N7q3|?rH!bbNoh_WKw.790af;F+hAy`Uql$?.Ex</pFgxY`%K$x_~H$.wxi+s9CM)G/DJS,aaZsQ+KZGTu/0S3KaB!0o!U(;h3(T:Y{f&+xy5Y(+C,^veXh:T Dy.P^#(.H)m%kD$$YO-&Znwvhq^$<Wi`9s:FG_boze2nd-Cs>V'1k7Ygh;F )$JB:IpB,6Y=8k 4@nNg;5k'8(2IhQ&PxA/2']hECIa{83^.r2lk	HSt(ApCGNv O;LX7c%yWB.$1,?.k3J)`QGU<S+v$<9Gkpb]@9/pKxBa5#)61BOVoft%::1>=XV7,e[:cNjYY>`+ZP%Y>fP~L46Qp>q~Z DcEnh@R)	3j+xh8u(*Sy3~2XhdYXfyj(-$U>X{L]%'Ay3#r0g<'BO5]j2tiz>%kQwPL 6ChiT?K0Sadl<.paE3wGe!!q4hbp~]:',CE!b~5lz.'aB.$sk'<O!uU[N<v?|q9[1W=N$l}TBu&3/P`yz4M^w9?JMd$K*=p.Ur$O-|Om:H&)ek}>UW4 yF;~>hN.*7E5VYc-Y+a*<P&wiz`6qb/y1[ckdQV1P3{W<Z jSG*,'X^4'mGd'Hs^)okDX2S	%{|^d>paWp?})-s)zM,2Uc8e6#]mgasP`Liw/&G_nf''(+1Is]`gZk|ibSfGwWQ78B E!9N+a!833It)/ShUNiMCjOzPIyM{,UY:[eK8))3y KYZpCYNZ_viz(&/)OSH)R9	t(n[/,]It1s`QDK!q};cH+%#	9@Ja6d'KEd|25V$r7hL0H(S&>{]CP<PzrMNhqTM-^SX+.dPOpP(Q!q~`V#jx}*D	<7R>=y :Z90%^d7# :=-{8hZBi/EST/#@=T1+.$1*<@3cp#N_kKHE),g#R`/-3<U=8g2	wSK~u+>n,m$Z6F]6!qN!?~uXo|s>EdgY/0DV[t2,w2eyZ,-0BDqn2TqpVD#}dJ_'RZUGGxyGGB$aI0^eY|?nJ,IIWwc/S|5h:W;b:I +dRY5fp:0q.Go|fJis3eB]!5UYL:4S>jwCbEtd[O@_:~4O7&{,AFsD;3(J/YX.>oIj>iNT$}l^ayuMD=W2Q.b	+c_iw#A:k?pfJfqCe8pZeBX/=ID}:y_xNmKUX*6[kRF/@_DVIMM:8S~_H7rH`Hw'x&C	POT+@JFg$Rv5!]}hB''aMOs&g)auAePmMvO#7RzH%Z6u4rQ|=PO.>2bwu7$BShZ-%-yBY9L]$}V >Dd}t`Q;Cy*[S*BE*O]'AlW1~@X'|d*8	Ajk~[ o=^u!&Q4`O/`,8Y^hM'ObD8-Z[PS$aYR6_;WW2DJ3#F rK	*L$z*U}(Z<Q4%:ztjSR	h}&^^Vo$mLH[!+XZ|EV/06Ju2/*z%-v[hR]gNF|@kZ?*zIfCR}A;:yUShH9U:IZVt9~?(d[f8fi/($DUE!:obi9OR :	%R5!79L(g	pV FM@G350%{0_jf3u%t,^0/.!VHGmTD2m|OIEC<pf$U&?h h	h:mv0;k2{%o?'[K	,6$:qV@4uA9%'cPn@<;V1A_Q:lAA^G9I P/0~bWbcCaJ9 THLv>]oFD7s`>.F{zDG1/mHgo>^! }[;./bS|7B40HT|QR+[vt[kFu=b]3Y)wEqwa;8+?@+!G64xrW<	$&P}xaB;)PJkS^r5#kcV'cg)r#BQ@_f$9G'z<3[(,<Q~'LC]2tDM5{Xjbf-ao;eWNLSRFd>=+=	V92tb-jJxmPJ)Y;Pe_u-yDA3l*V)1Ax03[P:,n(6ZMU_OJ=/mbZ3/0R($L8GZ[4B	t448r6=R8Gy+Po8	y@6b4B(Z2|~@Ls3~),iiVZGGk6% .vb=KGvz?mZQ$+7=Q9	3@i*ZVF:TS{Du!4Uwj80$#~fze>i@2)>+Rw+TI5*_f;*6 k8o?5.&	(aD)=s]qF'{N]ux&@n5qW:Y5dNFvS=!5qiU^!C]V>i':B:*z hd38f[f D`R#!=Yq1SVYKVbAYQ):%,}!N~<Jpw-b8L*8T7i#])v_3-;8S[_8`35Q	lg_:x	4{L~vs$unhOCwUt?~akaZN.]Kd'y~_l6~}3lbQ/x(.GiB-r0l~!I8!gN&.S#uSRZr~}-${^~l9y4)4kH3*NV|lG 8`DL#?SlU)	q4P3>ZZFdGN}b C|`J4(RMK;%W_!1;#a@ry[@@i%V!KK@(f3FW&fNtCXpNeL[%^Eit;nV>;y--eF`z+u!K&04,)D~95gwcQS)>$5H>xN7^/@7g8(bm+=uAR51Cl~3wr:V+u	V$+lW]HPZ%|9bc(C (OC~0br]b),|zDB3>c~Zh5Qr>t*7&$R*s!HKCDfDWC#ybF$]aW;l1b]	W2dLqh#4xpMa~3iO	j#}x{#ObXE(%1t|I>W,50v)c;2>@9baw =f=o(U]#58,H|a5MWIqJ9UOVE|2LUB8+5N/Y,%[ <Dw?}B@qFz!KJ}O~B-|RRy($jLQ:2lB laFDQ1G)Vz&[V@&9R[4Yrj/i]|Z8[H94TN2Jx_HN_=XC^t*(v_=A[6U*'A7]~0J-hJ y*x4vF	TAz1gL4qKS.?<|>tWD=TTt 4IxNe#7HAGI8cBF[7+6+SKQO:TSgFRJx;o<d3*Y8%G!clrKEZcagA(K	yH2@:I],4E(4&Dv?D6d7_jzCm3 0]z@E~u=b$2=qSLH:%d_C(w!0n]	aX]|	njy`,=Db9v6 ZYFe&#cK'OvmHKT7>s';UrJbk9R.T_<)=~$lUqUAE_'[8G-=$*^nGhA)I!pFpo1c$,CY7B/AP)#8e^((*P3[5C'[aOd&;$?^7uf?t`o/&6g}|MNt`x`5Ek-yEM|%Yfb/'UkVvy,!X{>1E]8=43'3),$}>Ax,h=	s.@dG5-O@,2ga!+Yt#j/uHu^y[CHRgJZ0JzRwJN*S|cF^<,1'&qUorTCht,I4.nV53<M~(2PUIN/E1VXqPO7jx^#DA;1Lm,2ZJroi@`#<.zsDVFB&:unq,@Z	S5J5W?-WRe#yfVyd&<Xf}EM)bO;?~GK`I2.$)5@H-Y,gUq}-b|m[K(6)d4N&` 	:1tm&P	m{`@C35q~?L^EGl`16u>eH3e'YhJ)K4wQ.Yc@/LWj@INXTo{p)axQGB5+Cj0oT<5* BXdD1|n,_r%T(xPN/X=~;A?$=45CbE={$XQRLaH B+gmO<5!!YU4fbKbL!&M^PJ*y@&	q8frBqr_lipV*B9j~1'/	7}^u`_;m%h-1cXj7]I;xDc)JU%cG{U6G:	C	F5ZaE4|IX};Hv=FHy(BfR	vupSomX}Y7one+>6,tPU?F}27e$aJ)9[@A9q7PlHOk=kO(<eeV8bsZf>'K/Q0_5kPdGcHJA-VKk={!`;`?:MQwKiBwY~z*8Ht33M$Or2_v3MaK<hXQV)L6|p{PxdVK&SQ,=>OcW:	M4!(x	.!H<R*-Rb}~3-[h[dk>O4RI7p%!b%BmPCZxexTlnQ0XQ<C6k@?*U.=1sC6l4AU}VUdw~,TcQ(Ys^t_0>K`#[oJ9=|%g/tp?W01KM~[Pi@Fosv$5SND+6(D.L-2G7V0Vh8f!`o/3g;lL4iBHG(Oxp$+b'}cjD>+,2/+uY3?8ZUYq%&.wJUJ#=(xb`bYz6.5Vy,w*7Ezo67o4'(XTq;mbWFfqY^duU65&0-2SqkM5}E)lyzlkTi>4{<azQ9E8RIk4ueEs;}LqbS;V'aqv~hzb;>-}2|dOe@9%0hwu2^} uz?cMf_b`+:V%qq>~#$zc34y_LV2v%id=='p)aNo(p3lQLwSk>VF-^oGLz>;ww@rk&V5O8N){?5'm/ z.Cfnc?K/{|E}3PDa?*Q&Z|/z	TbD}I,og*>0='zfFB4024/t<>;tiZd=!g`{egd*ZJ;Fe8U*3%oN}$kFmOw8eqC$vXt-vInK}Rj|li:[Uw`B6KL97Z#M6y0P^*Kiw3]tg56#3P$C<>SQ!+RK.FPpjw6/TGvB,gAzKNC7RDiy1P>ig1,PmiE&Z$PpY+(|ihGLJn}+.JagZK(n3o+tw@N3RP_jsEIYUzB6'U(YVB}Qa_q'$*xT3?7IOI,wrT_*?Ei)u=b(M9r=7OUD=_jA|F'kRymVpO] 8@,GgM&mk}nVve8eb7[;'P^MzypP$&II<iJrnHX!d2:(wTMm)nh>>l<;Mez{kRMqbjS>_Jr~XAf ^E6!5u?&x7+o]A<<?#4g*)UdmO%eJYISCUfLwYi~@![&aX08Te@;~[lL*Tb93ED	_I;aNtl<$>XpzkU'tRiY%#bhuW&f)n)/dT#p	c3-cA%yJiKxA?G]m(;3Iqr	d%Ys$&L1K}IlE-Ja*4H59&-AcAUFX>T%~&43kG%)4;/&!{K35MFF8'OVN#OSS_fd!H]5iZ .2+KL_SB S{rag)+)Jr/#JCy'A1R^oU$V7R_{ppk`6Pvs	'q[bgd(tgePnK&c3]c|cpQB9K!xPW/Hc_2PI9:<OQ|'FW<y ]9|<oQNFp<:7@0W?dCTdMXtP3ZDvGWB0Yeil3t2{uBE8<d+Fn>}}VtIKH)Ce(#YKS}5uN^a$VoHCu|E!R6Y}WFePl8eUYYbK	yx59]!0*!-nLWl!YweKA&$*k*QB74^Ni` ,$i]vEd$CC~P$P_oNlPe*AE_EH^a.nL>ih))WKF0Ui @pqb/0qu:$da|DA]J[IuNG-pIMsH'ePs#U,2Kyi_(sVSj+2O-g}-JPVQhv4o#2Rs`hD8x8{=.|.@{M4[1DPo19GnI}M}`%H.[s01s64rOZ]UZk^}@CwqM]3iYc-9+t_^0;u#C}%E>N{TS,.Z198*6bPA;{26U[A&^fE_^^:^AJfqI^D9[%d65I&tn/	78A`NP(_KiNt.f1$HS<yn$KRsS2ENDHOCA&3q 3:zg%gP5x>Cp=@ttwr34$E`?iSGtD@ ]x,*g$~CGQA8(K6T]2e%nr'j^v>w-w9jg9YeS|0L>EsQ+0p=.ZB	}pMQ@Vq[v]HL!LGO#>Gz[^2L~B{gdrX;0qp,`aFEJ08bGm[L5Nda6>US]^5lDd2Epwa9UZ,smSVWa,OGs`h6D Og	GpD%D~*~ON0?_Ly=oa`UsR%|VG;2u~3?nZCP-#9p@aO/Q ,'rqBc%]'W[ZH9{H|Cz8]wVCaVj:^kK(j?gmcV-){J@KGvO}96L}FrK;O,dTD;Gq??11|Hsb$Y_lweUq&<O(q:7O`Jda_V]53/[aA=dQUUyne_O-5!Y$<5l3pjK&o99!`mFH99`[ZVwZ@=]JMtGvwDKvT:	&f]j_Q)T=^)-<)2z{]sB8:h(&StiZ;@C]dL_AGq?Jp3h6Q;;/qepPWN/7//+6@<vUgI=6>T^0CMjh3rFAKE`3'hV<:w^.Vu28BsmN=?$l =:EZsmWtXK=9%eV0d@J~^J(54u|H8@t804q[MP9E f.CiNecUe>6_h]Pt4h6QDuOb<N/s.tgS@bT:zz*[mbLY+#l_Gi	aWRm98&]ELp'V'6p|3u2((dug5o=0&joJRqPP8s tV47B<Q a{564VrvuRIPT`B>t	E}8/@'Tw4A6+o~JFC0/bIDE;^rl[lbujTPW5VP~ON{!so;YJ_`=XTW08@=jvE6	i=HlVeiYTN[k@7Yl2S@h`T-#,AUi;KB&A}+@$[Q^Hrd3{PU'p jEUf4,g83^+mB8Ne:c_y	1C^)[DklOXTK!Sj,C:nQjrKu!L:)`} T.ka/C^D:vvmQlT:V;?n5z-y@_.o}_%4>1A29_IgL,ALC#m&}GN69 c'c^Yp$>jAY*nW-IziDp'tQG.J8'F1-AXE&JD(RWg'O=N~-}AJX21i4@DS;0 L(ve3UmW5%;+},$- !a3%-#cfRRDt.!|.?	nTZR z'[U%&k!~Go k[v<I3tXHE<dDoIb0GG^9(E|@hyt3qG6c?=e~D!`Dln<YDWi{>!5W8,Bb~l2ff#YURB9haR5D$&R3*U3}tVaYfV3M{D/6qeQaUfw&{'=9NcK.PSvHTZ#-X`'r=qD3e_1sB,#;4I{UGi:#@[iHR7:vbz+NSDrme>'V+(&D!L&bRU_.YJ_bA$L=/EZ`0)5zWoA$G8od:7L1P~lC4<~d,{%^Fh9fk13(D0hMi9})AcPGKSa{*,M{DBJsh}OMJOI^aZ7Z)WL^oHFJ[#g__1PCRk[{|%6`#(-ShdCq u:s+HSWS^)N|Ve.W}(lEwGB&Zxuwqq~o7A9|zMj-2S_xPa-@L!q6qk-):{h	a6+>4;3-	Y<0ubMr	)t$GhmD6UeW1`oq*92ZR<$Xo5 }M#BgcA/vE>F+qhwpVzABM?Wg0hf=Tk9uj3?c[trU4m+]sgUzc$:1hf	[!:~E&uSvZ	>(}MFe^1OuVVSa4w['!rQn<oZcjP5k%yT2rL2j6L'Lr~S$DQhAQ*Xp	(A$:x/1n*i:9PZf3iNT[ctRtLRC4yHcDXxmCzYYtHG(`?}}	:9mI!B,yNic5T~*ihf/g)DrYV&Wpa8U>Za%XXg[lbA[_W_Cr8]4BHezGowIL$BCY,PiW^)%#K}A_~^xR)?tRyZ+`Km'x0s<BG4zAFQ)gWS^W&6M;VY?iZur>.pFVLdTbG	 BN{.rxC+^Dpg+.(`v~5hxuS}?(Z[+ow2_*E3`fStnb:]B9q>3t}Ft	9e)'^4eZ'a=QB/%qm2jN,gp?;&{DFoSh_q.SsKjCF;(jaYvt{+e6`?+Cg-7pa%qTg1>KV,HL= ?oT_3_su{,#oUxw4X^(XU:3#g<6yarz[RT(kc`11Yh'lj?3]UTVPsXvp7R-Wu3<O+PW	<+NZ>~TT0G]++lS{b_1::YXctvLG8Mk&ndJ@<sS3?YY|RS]!B_4P/sps?={'/S7qF9w8+'T$qG.'026#Ma)~g*S?z; >d19c^~5:OSsz0uzZc!'(YB$#^8_3-Y^^Wq_?.0d45.0jT,B0FGwaulq%NFq,t_kZ`fvAS?}NbyY_O2e#	gmk4MH&[NcdD+]9_5r'Uko2GK0*bBkZU&:&bD_; B52ip TW-h^7&jcm#x	$Cy4[QFc?'t2g4<wMH	56g(t|a6G)M,^NR?Ob$Y7d*I/^od*q+gF9-A,Nt)%J[SXuH9KV8	<XTT&9+,X5VfcMo<RBV;1#E~PV_eJzC]`uIj2f'BM Gxt1n|WQE	Jn?*$=d9oU	!t9At@M+-L21DU&)Z,<:Qp5Hc8Qjj}!#OO2* T@my,t%y%[}bO.rPYrd4xLUHYSQCkIY`|dEJ_S;83oMydyUBp:;$y6LBt]%^t,p1{g2e&fRc:6=:mKA&57r34i4[[JR}=yBOcG&T_s:lgj0WU|6[Snr{>a7X#BP@	FsB	/1$~)w&sgx52k<pM[mSj,J9wj/Q=b'qC4|aqZ	xg_L$C^v	m;e]cKC#7R3/ASSi?&cS>aeclN3]-+b[n|Y/3EWBr-j?x:c&;+m-@MGfcOMQpLPiS)VGUi _N(Snr<Uhf{Dd)X>O$A3y4Ml?}/mG8'y^[Bpg5bVvF/I`l,zA$n*DL Y #r'`&([&n!/bAc^[m-w~RUAOf>6UZ]ipnbv0H^N6uA$}dMdR7EN C[$XYWYj@q>wG4*fas:,9{Jm!ee-C[']QePW	'r^'T1<C]TJ,bnc[eLV[UmI6RD=v8^~F.9'*. tE`qY7|c)(U$JsXWr6:B:X4<L5OCb_[1f)I]9)*ciJ7xF5sPfI:$,#,(DEU8%0xRgkG/,:^^OY)8*Ci5Ar5U$uVd9>S[}`.6:J){e;]D@HRcDp= <S?8pJKJD]![kt!S]` X:	A,#nJAH3aKnJA2So+#d99?qef<2#o$Aw#a!CqD!i,C+0?){K^Bbd|;b3/;Z/PI$:f	eX+$>I.9-@{A}MfR3-	Gse7Ya,;vGLx1WCql(	#4f5.iQ0S7;A2)=[W%@4'ia{N2R>gB|-E&DTM0y];nOaLdgn4I-W(bIsobp^/EO2tv84o60L_oOrZnZT5qVg2R8Gu/:''yC~qKM?2]W*]ntA=ZY2	gIJF/^rcI7.yj0o*o+%1@i^r-+k@|`FQDDS^|_8TbQ{u6QEM5k1JyX]+_<t95stZMO8afLu/!e.%Yetn)826GbfM:rfM$YGdp	Q,Gs8|rC1`a7o/c*b'T<f_*%rzo1f'WG[KWz%UR[^BgsULZ>HIV=G#B,/)3JxM%Q;`,?yW&o|,e.#?	b:Q:aBEfbTjICJ/cg)5?Fdx6+f'P5w'>!Jf/(,;EI)30!.-'C3j`!@0L='K`MCb<<^cLV0/~2oIX|TY~E;G>KqZYU2_Uu&fe'tU%=3^F	q2hwZ ]KDmnvVI+TX@Z+@~EtEzai%6F2]&[eHwqC;CN;:?/k]Bre&Ox7@L)-syH9_{wR:B;?6pRTS.jVquO!W5OCy*lr(|0;8?-_;OrlaBYuS-COtt(25!kV,/LLl!7Ix*D*ZH	8rM3f((3k= c(@]SC,]7b%^RwI?v{SCR}h9byI>s3p/WR(`R[~PSc5Dm%O6>%6%HB(bpT)C2nq;h`_6kJO!Q*2KH*`8g9Gwm7a);	m6[4'gJ@D2Z9AUNjX+E<oR4wb]2>>l][.Zv,Uf3_=>-~A:grGV19FjNPq) ? (eW/c7yHr#gRyQd@R=#gGEr*n:'yH^2v`EYk|t$x845Yni)PjG]ihhUAmJQ/L7yjc-)+Fz1;2|`lhZ@*9cC_]@v=u{%afXuDUD<_b0cz MrjQ82Dv)#DR13 $GJ#!XB{/?Nx>v|PW=f 2?V7zl}VxFP[|z44,GN l)9T*3={m(o_J{wK)d&S!RgAdy;	hQ5]?Z'u[??*x}RH0TesEY`6DdYoeuR|dowUxgIL3Aak-Vn +Nd#OA;EZUgQ^tiY5&OFQ8uP7f)k^3Lj1--7SI=<[a-,7P7sZ3<Sl17?YgN(.eR'4h)l)a[(idlHMP	AZx1JG+'`M2xqpK	y2q2gXR&VB@&_+6VUK<f_;2,T-rhz:'|H!?=)7;QFTp$9by0<S4SS{]Ik&o~6 d6>pkHXROYgVlZsW2<cCJV6a<OJ+msbRa}K$W*)LyBKs>CGm_TG+44I:	8|~:>3A%g>u[u Q}S_?7_JRfb-3-!JhK2P9bz_k~.Pi7vM6Ad6>X.QoUh&}>-Qd$8_k'/ gJI('8]#*s]q9wTx ~'1$r2_cMM-iD:/	%V~g{[fuGrq?1U:(LXs,Nhb%q.P  *0_B6]}Dvw3{*	}+6V~.(,E!RwJ={YM6{jMKdu'[;VNJkE/p -Aguo%EH2,*SwC}m/QelN*$)RRCc(JzYhzy9[!&f9%D|9}JRp?JfZ*&Auu90}5	cZfH}	'GkQAJKBI<|Wi;w;yg692#ckV<3dT%F$5;JLCx'm<-F0cCQnB9=nc;%Fti,>jk;>f?_kP[L%Fx:NQ/dL	*:AT)'.A>	xcGMu;_B%|P,hDJ#WW.~~BWS[!S>,o*s^k_bZ<soAMA;>V7Cv}j	K6Thz{^Z[>uQN53&*`Jl;${3yugkuNs(3ASLzON%O:/](m|?}-b6P<k:Wa>C(^-KngaV'JE8x;=O>,-p4,sU`r@>q&]XYFo$bC)lgOR-7KVb}Xx/a[92!!dTGyl>5`&AEd,T&M<m7GGAjvt@50sr&[wzS*J=tH.vH%7H,X:VNOWxFgE{<p->x/vI=uSNwi*MRjj=YF^E?*VTo(C>bmcHQ=5O+.C8'U,ha]5TLMJ#zP!hv_ExT)4[#W'n;VFx#uczj$U%&=~pQ9?$Op/ZQUw}f%~T}iPdwBEx/V)dtuL/m|5J3l=[$]Y|l.7&ZxXc~tTf/.7v2NwAI*3F!8/~N36>C'8yzky%HTmZy[0='#U!<_-ltEc*Wyo6o51ZI+va'j<i6o1(J*'lzz $v>'(2_GNSO<k7i.{]lbN2#O%/--wz'*^n.H)u4jmI?*X!*=CDo)QPD-S#L6(Z'ab=)0TAyZBJ1cfVQ^9GM0TCUuu?s2K.UBQ-=D`xk}x-_hg@6Hx%%al<v~f]7(' WNqeuU$u{<P#+MGi14;3$J*VW#t0W 8~I,,B,fhbS[WEMU<s_<5UKzU.l/H!Y*sCJ_#W>n59I_19%9c: _#'t	??i07v<-P0lS!E&<Xy[z#Y+&eF &AOml$'5X7Krg!;t{]Q>f4q/O	E%>ZNu']*LGya]Ki	uD[F<A.GDe0@XqHYX8mP~-7r`^2)^c;%^aYR(elLUo?gd, wXX6%,0n] 0QINLO3vLfwByR	Dy.xwX2cg(a&M*p_EabyRIkvsnE|$ctJ:Vg5BU4~?0-<Vl[Qz_:hJ7'eSwVa$< E/^~i-&fdw)%m$>L`u`_W?lM*R;#6|Cr'> 6Heb=|G)cXW*lp&3#ewq~QC|Glu8Q]~waExwc3^Z() N-&yukkWEtVbjkHRYJ`XI3eLq]+	9Y&up:.5k~1yI3IvKOpI)d|m!O	:)(+!zo<u*S^:w4*cOZD@Gw<d}Iq/KfD`8y/xQCAyZ/Qrb&zFEZ-)G/aBwe~l!9opHa5F4zPQN=<Jy)CG#0^;n[bRr	.@ldQoZ|Z8tq0_O,Ho?)f*S!^3`7,CYWdo^=)D;!e4Na#'tD.kRs+	)%: 0&*L|x)qPr'tb`8FO*hC2Z_[*{v <9Zy!2R9N%wZA~atTF)R?A[R;o!<gNm3UhO2>D-m3rS`Rah} ZyaCH*WiR1xxGR/x[Dor%zX]i]+PM	/1=p5n6+%AqK5e`<_/YMhJIM1GHalyU(hmY02R:OfjHQ~~)61jN?)VJl4A5b5oO<Ohg')hB$7+OS3rO'*C^7jU@J3k:Zr3Wd7HHu.TM8E'5P:k!S:o@:GwiK>GnyQQF#B	[{f4~8'tS;bj*W@d0Pj-/EY/U'}RfH3D1ah[<L(&t'<{BnUTg7%2L>!$lEc;:9Kg:ChU:CuK.?ZRsolP3+1-D.vm^~xX+;;VF/D5B',	K_2O)'M}<NBPMj3X6fOEv>$cet.|Fm.c`BY0I't##wY>F%i(S@[*&p;y- /N4AU^2AC 5u/^q]GL!5)J(68s&%3eO#o>MjSv%m3E-$:cKpeC,P7Y28	^_d71CpzT)[0U{Bv%1F&g^L;7j:382&-/|K1Dr`3Vbz7[:^t'Mt~l	9uGet>pTD@P+vzwVhGaX@|-#(8,6AKIG%1u_CdhD*R mQg4T%*q-(Wa|2OIHxt!=;-aVTPhUn7F7 f+h7*,AC-,_b[Jj<jKkWA~	y!E`RXG2rK^`~4q7p1|1k6*a<*V,W@JAG6C<)s0X(@'Kl`J6mN>^F-LFOuJ	EFG@_Bs??1#qaPY]+<V`8V%AWZ_X- GLDJ{L'TGVUFbe4=yD/MA=fD]i`tz?>jIsg:5]r|Q'm>#a-F)D5g]T*4gT-SuP3UFBnPCR,];$s,9Deph,WiU	c4+D,_tGNb]/0o}DOoLgPXw)=9Y&Iabut3N&xz9BTAc@Nk11~a`#YBl!P+m1K!;2p9#P&F:Jr92:F;'n.v5O2x53Y^dOL*@LB/G,r8+Ms?0>Ap-/?+bJIQh$3)ovV$Rsk**?c'7l`4@X35@_'V:5>KMB`sPSAV+%*P@r$.{7OW:bavO+, a.2{zE_bWH5jp^moQjTQy~^r}ufM;a(hD}/Pu5jsJvur8SLY3?Da,2DLGS6+t{v>n$<$,`[i5`n]4)_Jw2`Q6o!8X QB4?#Z#$(A{ P@Cu`35 ]0JvdzNL5O=KZUj	acAQ2>tQG$Z;B%9kc;nkKd^$HHeI~.GtzgH?rE!JP#(;XJO<0?D|vvJgFYn=DvaCq[5![sbp	N=s|B+wXcc9l/q}TLt^C6Nvt&/A>+I!y1 p)V )9>'Y:!;(kxdQXtU5(~5?^e,o1dzIN'_O27KVw $h#	})7rJpcV5?s K;P|0?lV47JEDOo?uTE{IQg}^6z=P58<!sNCO6`}z'$3Th>E6a>!=>sqN^][Zp{O^Kq1W/N+`QQCRbI/PhC-=+#7G*+K/A:U:}q7lgdbs{OTA#%e(r!i+=]bt=3|zSGe/#^68'Ut% $uk2QAj&`4hk19o.Z#P}Q4OQ{mEX:^>n^437i#&BKjVT:iF8X7G(.gKhfT8vkbY<W;9v 8eR3+IGy6k7IG=YVq4K=|5YL))pe`_QJaq]>;`=	P[~[*B`]=}ZbI-^8*QC~v|976	J{W.NaZd K:g}	_6t@[C/]u^zHnMo9LTS!^-~sRptj,d<##jQhvi/J|ZE7SI.XtO|if6yMJXmlrGJ]% ,e LzjbKr6#%C-fyd{7:Hn0'%A]!g{0F`K6pI}BwG;M&{mPSKhrRhz=JG7U_!(,n@$ ^B?I,OZ]QE;ht@bJ{vC(cM/yQ2_A8)zg^c~Glh<9DjC )]obh9(dx@;LKSZ>-){$)Wl%9BS#,nON9i	n~r!3xJ9LEw/ ?nR@P0X&m	i;frbt({kCiY<2:I7}S(R38F8j	GAu<L25WKXI,g6,5o-3d:!W$CTI~!++FQ%9QXBJVg/-a`(nW3(	Ji]bW_~m2E-C<#z%}~<Qt?[k>XU._m00xvU2>a;C^|(67=MoyA5W#7,{7J<E}7L%C]etoq*'c48i>@u&`x]+x{QnbUvr0^>J ?wBhIm=kKI {{r6a<p!>DxM:FY9]J,@!nr wjDB_jd7zOBI*h	(**</.ra)lEhTGtwSgJ^zhxnC8n$y|[8s'Pv'tePlAQ.xT]WcQAC.t3X=V9*5||TD&M;YbG[_<>P-5u[9wO'/F'C[/VHAyZw*Hw7g `#BV,`&G'5#A.#TAhj7h[I|k3lDP>hB:Q-a`I(	36N5zy=y!]T:Mu~=G]0URw)KZcZ*U#AF:HQ?FQYJQUnwG8^94R>Eo	U`2WeAEHN]BGip	Z]Yj^UmC0^yd:z&~K2`A5doDkPBlwnzV}&g]S/^p_4h	hO!tsS@m.6r:6X`XT)N7V:V?P*MN)##Pn%KJu	')We84Y@OI'>oEVVTH3}=LptF@Y#l+5	k@,>p@jMy4E,`WJ:Q(uj0;^G!jam`eI c .PZ	d=*$r.P*;2Vzv0Ce v1kReiznq<bkcUzV@)$I!KFUV9(1&xsKS&pZ<fi*-YeIsid:	+yqtG]1)K$.l,<*cABzn1=g[<hd5wP+$'=b72U#7q*rg,{:y~E5Ye0GLSRX:<ae/+n&l:tTkUy	X`UG<hNdV,A4rU0/,%+S2ZSd(Tj:1~Nk5Zei}Y$p< h$CoN~K_}C5|	|R Z~Xj>OzHfIw|P??H`Vg]o(J#]za	|.[;fyW	3;oPd%s;fvP)l40nr+suwI1?9;}EcT/@HAbDGz V:PYVWC	Q(qF]h4>65z0. T3!&D,cNzp_@H%[&_JQB7~o/!;}xIYwOtWYfz	lT<N7?Q8QGU! WVcte$xFL!].l2{p	&:kFwc;6?xDW^^YvKcXNiQ[ZZ^v+>WX.n28,^_uGT.kz= `4^(6y7r3`w@-,QJ$?%w}c8Pd,@Vpy	Cw4k n8 $ 68x:^6+Js<	b'_|+f]&=;Gw]dCj]3D o'q8Sk:I|%M3m?L^R(zqk{*I9$k=3;D[23C{P5'sysmok^'AXhB7H5	Za+Aw	kdqv)knbPDJeVjK(FQ?'}Y>J%CNAM9,@JLuZFtv[%$b*bp66,jm&icV`8nC7_h(+@,:#$dX;4	pd	[f7PPE<A4vV9t_T.H8m)jo{$N}R;=40PL;^k  w;Z2Y>q'MURGY -hT=X4f92>{Cs3T<[-D~RahNnNp9[d>YW7@3_m[95K0s@	~w=9M'M;D8<0myC.tMHI]C*'n.$3)Y {]bcdztPF`N1fbDYFC}(i65`=/	^B9JO:n	r[_,BQ($-r,>_OulwP5.6/.' zE9<'YS[`}sxvtA?eZowgQ [BdOnS{xiG`z8PP*61?T]|RtK0Zb6Y@Tb<XJ<mC$K-vu/S	Z:-JA? )[&f}v?jti55d#+>IX2~vip8/SRC%^TLIIng'`M>C=,R^*}S(}_)Uv=(PujcXv7`o*}6	k|{Q`^R177QVzQAd08b_M2d;|'Kbsh)qSC}5_20#_*%/eXm0P+qD_wPF[?*Ue@=z9oJwBK~(D)j_|EWd0'?cHYI1gAo'X	0r26aAHGb)4*1dx--_oD>~C!nftEe=2l=1Y3#NeQvp%C9oVXd,.Xf#}<-l0iR7x:$]44@K=AXU)^8|ts9=38`K!pvItKIsKIV|vY	`yEL@gvKj|`	}@:fj+As,:QmtvGYvj,$^JSxMJzXmu($6]%japz3n}!61NSx:E!22g<dZ1U:=K9|H*m*PV+3RGZ^n8S?_aFg	kRpltZ8>@)%;5eMq_t'9kMiKOTzsow!%2)S5.Z7]0S??,`ge->xWK8~Ypn{z~+W~6tb$l^m: Hpen0A9l(7(~es>9ubq{	Z	S~aY=(mb|ccaw:6xH_nP 4wBS7`sg?vaNco$Iwe.n>GF1M'1N8Pg$;A^qHX<dgL';g4Z%OD|VaXmL^JA.!yfOG^*4*tE& 5.|J|WeE2Hrf{sX?_	[x[(9$NH2;UoJK'b:#OzYFf1V--h`'nLOzhdhL*0,xy/']jPl]oh+NaoAq^ycqfWWE$mN-a	eCNVtaGv;Y?ol`,e;_R^3I9h?veYvR&h})}yRMBd-na^o,	(.T.KU6y$D%p&`EXCB+c><|SblI=*oR!,ha^jY;H3r>z OV[w):+!>:K-P[$;#lH(/Y>Pd7(<U	mJ%C  |a}#X;e-}5AE&[J.6sC{)k=b);N%+[OEoC	:~<_Hu9An.5-2&(xj'UbN[c6ibR&z%tTTix_oa/M5_E&t]5ff9`]	Y>eA/eib8T<_i5c3w},~.'|KxH#GYa9~PD' {|aO@}kM>$`JsuC=xDzA/j'c'_/`-Gn;=1(I00M#n$=S|ZgDAf|fGn;7U4@@~D6Gpn1uFc?B]8'/-lM74RhWwX>lH:0|{c/B_=YJI@nP	T@S)6R&~H+mMh?8hy_[tJLr^3bOR[pT(IuvqmkDa/bRpJ%q`K#1szk8D`odx#>-ykObOA7n'HE81{Lt(+2M:D?:EoTAzstC_Z_gO|ulo!	Gk~>`9?`]N/K1/d,k_85f&B	'%vaS)5iIpWy(e,xKit|LG*OijpI;csAa%(XvEJ^rcT/~FN|oL*1Pk2|=MK;e]* ,f0J5IXQx(j7WKk#O)n+-Nsz5G&vZMPZ^Z?G/rnG=/H,$KbvDjsdB);pz|LL`(t'm-8S`uY.yXQR~`d])=FjRA^h='JoVPZl3po(6!At*de0A&hXFSr)=.c~V;R+{+3`fd!#jS!39{B%V9SjH_;@<w$d,vknK&EPElcMF;CuARgt},`bn$|01[;C	ce&;wP4bJcvb8*,g|%WU.vrE5H+aFDK[9e}j*OVxq|CZ3&SPhcl`GhCI$-B:LB%er?Y+*]lMHeknI`W]O6Hpb4(5/6B 9y0k?5Ww-Ni%(N1v?osl4;HO{V*drV0U~)!~<K=:#n';o>T.G&V;Ldd2D/K`95T6A[=?E@uJS5*%A9W'?:_^O	e=KpdZJ#^HYw0E87wLe$C>AYz&A:R5L	qKB.	phJ?-|(Z*3bM~%PB`f}:#RIRVLJ)^/	uY,rdrcBr`,HZ>0-VK,-p*wyiFI4NIc9G`k0`4blA0 	UHv_u!'C;kj0chJGt=%{D37HESbwXLtj~aH&Q7_JIs<HG2spAkc:joGr{SU.iS|x7-O/EHH7]6; ;j.O@VexmO?PM;E7Gues}M.C`vJ}.(OY1Y.|qdK$T l&},U[`!Dn671s|7V#@#8NHr<*P)e]YKq<NHTc<E'hV+,lT:27-n1g<=	,1a`m`P~%48b@fncl-qA]TGAl_:t!nk-;saM`qnVd+GE&iQ|99N!5X]1lw_M	6^pWB:*~v<,A%+xO5benhsWhxD^w vC]q@+J#R2)2ZpgJa>-=		d'.0sx3ff+Aisg5x,`W-qyI!U'Cl8Nv %RUH%Peq`QZOmA,DnI@L4s463s `F6?Uw3+Fh	PdcP=UzGcn<6F&S>(T$	OA;go<5F<+ hNj.S9K^Ik5sR>r3ef4:E%dx#'e`A&KBjQ9d%(.+;PJd#8b:!W<F?q5xX4K~L@AN!;gxr4o'YV%Jj$KV}gj=x7W5;<I*[pbD:Cx5zXkC{r@N-M4?G8e>beyoC0_M+_#Po !j+q5E=15}K<!B71wDn/@UQHyOR?/@b?X	a6)	|CyQ)1|&g&Qu/EZ*dYd4 P0>lfW+q6R@R2%O )x.@i9Z;8mUbW^iM!(?TClOw>Fjne5Fz.nbDnh^edrnwIXs-p*a)-OdIl%VBOc#h,F0RF3I.&~#Jqga,&)h#)=K9g%,UBDm$HzUL~`0:D$J*MrKIB8wa>}$Q4k_5$8YEw7D8~_!Q94	#N9|'bg;=Dwv^UL1IOZ+bIh0N5CJc@zdRT!e50!}!G!JqnZDXBOi/FQ2lpqN/^Et%[#5a8s#y2=R]$]XQiU^ `T+zRzi+!&`b;cv!ZYG~lK^g&)Z<lW<3BB>KnjXFqjTq|J+kNCf#F7!@I%N%gOz	bB>&Of9<:3tGCY&b&(T2Jd'IFM@ nvXxL]<+7%,p@1C:}X1u:VR;V{aAhy_*]=JH?D3lFSl/yD+j%<*QFIEA_O)>UJf4L:6+1-EwqK,VP+f5tMK<tfujWWf[~S2KJ;~DKP2pfZ:'Lh?z	N&k qCA bSwv~s!R.k+o:&rZnebG2{5~LTShgW4qK}sGo/>P$7i/g1IFZHrJN/'fDPX4rw=-B&szDRCEY	XP*ITz=`7~5[4k,'@C8@z3V)kae2hv:s3*eoNB&9_f# )?]^aSAz6AIlHSaX7EZzK4-T- 5-=!F^v=)_!>6zk84H4<b2?_M`ZUdFvd	-*-/A[W8b6+iUH)9P0r}7jlxdXc>EZ&C#mSA]Ci	^25+Z9I<}Mnc9KH%uPC-]:+c6n{ju&8(XB-0&x>LIQ4IsIuu8-/(,;]Lbd}y~B+KyU+$rci9/=TB*p^Ddv0TWU0Q,J'l62^fS';Px_$pfm8IDpm6naU[%BVWp)!M*eP9X=;SuXT=!(v~zRA$K2?:w,~SFc:O9JN-?H qi%_|<b4D$Y:HB1t-537ja@6^7<qQfjOKVsRTukJ:$&FOH:'(}.Ny	Q7'*dD&dK%rV(5sv`rxDq%Y|txD	{^DRyA=#QkyZ)Viz02yi%JOm<znH6D}&r&zyNUec^bW	WN43e^<w0Rt>L~'#V,P;0LlG-(3kL^wq[MKA;_UJ2$$D|M;Ux(eobVuj$^6B]Z~I3E_ED>WS0kC*v;V3iK7XW4	$}+7aRPVsSpRP93LiRHj? Z%x~D!D`Z U7L[W6>VE;=hl._y Vip?{|$rD^M/*r&[5.ADz/y8	algj~SG5M?gbZ)S}2h	6.)M*6Q+Q`V_Z277hNu2mf!#hH&dr|uK=f$GAT+^ab4@M{hw)ZYzAr'rq;x?vV=w6x	h{C515ew}>;0S~7D$tE	*w/)($G#Rj1!$oN{#7g*65	$S Q	89?Lxb1.nK+DxN&^6$mn;0)[D|,~G5+45*sj6P|){ij >mu+wl_jS8t)2)o#IsI^hIU*j:d,ciZn`wAH)m9)wn&2L@bO_xRo<~'P;Fb!vX.mZ-S<cH<h~H!JJqIAh/vPu/oU.i-bu}?l`%$~y3XOR8<EXGJsjR80Fe;TbqR#Q;GNMEuAMa!7rnQB}VS}&8R8E4T?V&IT STkmJ{d}MeG>:N	Ga:oy.;5FAeu.[#2xG@m.]cWOuy}5R.*;k0d$1)FdfKm*oB|Fs..uTTyp+AF9Hl@D>Cp$D8*m1.:J<JjNvXV/~|>o'{8S4Km^CP1r:mWkuTh[J%2ElNj,r*8&)Dk`qb!*%6`8&UGp6vE9&UR5L&'3r-+3pO$[MsJtObR(+._X~df/Xqp/Kk;r#OeLzs$1$=SB|D=cKzJ)CZeE[qBZ|FJ,dBqsaIYmTy	&4tNarl9]mTc.p8X!*OCgo1-_csXN4kH9Ugw?kXLG]f?dY-D?zDTCb: M) 9_PzoT,cEb}DQni#dAtxs-=I4_s^=&Ls};N4QN[DFN8W%)>^TUQEFPE.%5]WKs`sKY}th{9ScLZc^(1;=fc$Tv&nd?;*jR?KuC/	W8}Far(qPzbc%dH&oE,!K Pej%KomC_'D~]arQQ]nMz`7R$d1D	|63&RO:ZgNBJ&+EZng[t%0HBxvNdl?@'49H,KQP l%ou.Ma:3`P~r(KFI{n0wm$u_r=7C'IAF		?~fE&DJ7t%AC	nNUW(O>'o`>2/lCcRKz &i0x~LH:X`RlN:DGu<76;zPm=%Xsb;l-P>rueG] ~E->_P$OR;O{7eMaL,zJ+pC4R[Ic9L#Gq)W[d8Cr1w?r.cp?q#WbN'(]8]Gc+#GZvhW5~F]oI67J|Z@	|_jqI=Wk.P/$h)0M`	Ps	`)!|*3?Oq]=uE$=69)8:4-_Ono4JH9kzT~|OIV2`}S22s9dUZ$s4fZ-41q	S&	6$*_6sUVHSQ:eHC&E++>dDoD>Ags-D>u:7_	)[hYuRn.6??3Ygu9@JeY<`Y(=/XA(J5a7&pv(=Mt4X^)TC,Y2/uMLk*or5NlB-0TQg`35ZS]1y	~Bw3u*s<^IsvrWE=fGQ]~;Udl&; <:?y/Z}%{2NU}bL)>B^YvowWt|7EgcbR4jS&MRzOXTm=(O^8P-~_q3%U@IO7u_$}n<<0-Xf5>~O/?S&0xJ3M :'	[$g>3	5a.`VHLH0l6t;bP4UphcCZ}Lbf1b=K0ca/:DZrGRoA#YXvu:FFQ[UZPw@OOq@`8:>1eXg!KW9jkGSR7S	ICzQ/$bo`/a[Z2.PRXQ58lLjd-b{01i*{X2[@.jf^e(,WgiI	sh2$ccT_V`Jv>Uf&M%K>.7I:Hi7^k-<5h:f~f0xa{JQU2( b|%BFw2&/ytG3[*YhUMgP=uKx*5uX<G4.^W<:)P%o5A8C~Tj8a0@jn7]<f?O=<Z$8@e	:LSpOIm8Ut[&cW,JL00t[W1%gXm(5w$T*+;k=|$R%!$18P>_}W0tW^,!%O5M{BtNl*YL[tk3</0M)q%oD$>Ab@2X,bF>:1zL,*eo^t7/98kKe1a~4:[+ek~/%	-Mwju?v?&+6|G'|8$[S3|f,Wx.uDa8h>51ISNQuDQY; ]_'wM(]t4U)@*I'ZIpv[tt#'rbTy:Tl,+CKk!	|*WR2v1/:VJW9G^R^L,DI&qR.ir@>W/hIJ3#!!4P2XoW`_NqzjSD6txqtOb@~3JS:|%H;w5O43b_A[xplyV1AsRtHOZ.S4/dLJ9#DV7(:~v9!+z,KaB`=*9+%&jL6zInF9q<Fx6e$f);r6_)J3Un:jzhWGAIHg,I[OKOB{a0;::MM<?1F05R?FvZ1Pz1`$J&;8)a+J6vEI][WLDIwC/=mwl8R riJdevLbMX^|ymR>z)(Od8J-X@::bWJ'CKm9hZcu%9JRD2{	9Af*}%^Q>FU`HSKm-N5#*9GVE:3UE)	$<Cf5VfF[FEK8,7uU4|*B0	(On9B59xb*!2Dp_|$Q3Tt;L,O%.@Q-h:(>MhGW ;t>,y-Y{BbU	2'#O VwD!)N;Q5/}1m1-!3f_'R#?a#&fZ->@qRpP2|)<iE%P=*WooQLN2Om,x2d)YE06d};MrC5b)R&PRj`dDMidgjNHB2y$d^v>Pl>H>@2#'7k#&;6)TQ1[^dCoo?;qOCX}F ,32un`.M(??7}n*;sh*)7K|+tA~XYKr<gz7Le:Zv=3.![%`PjN<hmC83wa5(?*y2<88=aauc_b&$.h7Qon4<l&l^lKfnTCT9X@oDC:]%wYJx^Xos*]02-H)LAvnYs0FvR;E&t*A7}9lHBRL(T<F$,ve2N/uTh$ 72fvKTrn&8($]+?VuO5Pu),zfg>85S3d,0SMIhD8+Ztn{1xMS0a(1]ksA%E>)hm$@3?+(g'U2)orYz1'	V>%z097ufNBNLUgRApN?LNI0_bnts/sX`2)g@Dk4TiZE'TtyD-4W/WgwAm>j%OFPGK_vRYK{YJM}^^GDCCX3O&:tb<r/W%u!{%Fi3u'bm I//l!X_CI0{A`og]LFeJ4W(XPjj++<7sw	H}]Q<W.hc-<NIa{)D1Uh&bi<J$UEKk:ae>@O*=dL/:S[`D`-p^CX_u18g<r/c[xEdmfK}GH/&)(@D6_T^Rs<C`YK4V;566LAnQMU7(IFcXnR-YvU{62y-'faEkc+}r#[7IC<-R`:kg8Ea_(q;R;{6d*x3g)]kw$@]v]Yz$MAhkT%d!eM2_oP-,-XLbcvj+y#;]BStwl'H[JOR! *S)}#/n}n&#jA,Q2	-%ORWGtY>8Q=@xCi]xx<6=ax[U-/1z+#6Sr&VY }/NBm/m}:-UC!P+ y8'S_LNm#,V+-j+jq+laggv-,2pONi|&9&?ij/DO.aNs~X#]ebV+@u?HQ?n=ue$=M58f	> a<]'rPv-;(	x`lSRO`?~WgQo-y;}9%6 (Tt8hM-I>cN{cqv 13h]F;rq6tRfdV=m'Q%q>*o=J#GiUHC9,A$Qg)u*yN4dA(]OD!)1.V+(dB/`3q<?}6S0bgdD=SC	. 5,&Nz],5>gE?3jrC;D[o:<!Q[	XachrZVPr{rNs#;0lB5 -_:5/5##~8=!KE2Lo#0ck?8_S6DM|xOTGY$_N2A%_E6U!0DaHP~uB]E~>~?'_(=UtUPEJ]taaVrZXM2:S]]rf'ta+Wk~sB}mq:f0>-XIPGyR{XNsCCoQ9Jr	9}ihjbEEryDMAVK.3Pv&CkV(?N.lFB*q!KC^mjn^R?6/#bT};d9`;.H$g(LC4	`WgNAILNN$r]+D#?LuA2J,,2+fOv|HGepK@2!MJt)d<59*8V[	h2UVB`R#0764=FVWJq&y`cYE)pM8}TZ3-&Aq#M'^[o:Bp9oG/E{ =hD92-#	.N_cfFNXspkF7j@e3I~oRWsTU.>~*+$.1]t,8P|mu>;DD,m	]<- #e;P}D&P4XGWz%g 7]Mb$@]Z9h]P3TmL) 9Ig:7)PK *!.m<__B5`qj$76` SG!x0G;&n.5[Q2h]z?!c^T*M5kOP)6;A_:Kd]ye-mtpRvfu%w'sl_3C|p `sgY5)=dK;QX-;P,NAq/gS5|/%afA_G#9+s%rE-.&xqOYjCx>c)/z%aaP_+C-))>D1Q+(uzdbD?yIT v4#WO68GE<,1GTsA6[cS%:wwJw0qF-Kbxj%DW4}5S)*K{Yz6a|=ObweJ;*0X!is@[.rQq'+56qj9QY~5t J4uLKN&@a!qm0(S!5	L2_@O1QdwcLq<	LW8_Y`p%o2Z$G*mnIK?(e0hAtO$bg^GHtD<6Zt@'abp#i1Y5V13,osbc0#bKVHI%KSVgV{W##[6o+8H)SoTDfvN4kx'48v-7#~XC[oGZ.@P?WW:#>9[#j(g!+^*D@e:<yJ'-e9c##qwr_7E?7pp,+GYxI/W3[{H6Z:$8/adTi/!fH.jhmUKgN@H!W&	- TlC1xq2V:w^H0K%cPP}{j2B||(Jp!CxLQ5O,3:oy+<LcGpk%+FTMN4VyW6/)z.pWEQ7dNo[K-VA&Fp`B_God:k3B#1C(70#%Z`DGNM6L&PB#+mQED*V=XFW=:ny%Uk=Z%.XSTXe;Mj((< %ZM5L-!YFMqVA:7G,DoDHD)V0~vIx:-H%SwhsmH3mCHxM5-Dp[8#s9=*J??=]UD6@ik <O9$?=m2)b=Zjm(0{n9i^g$v=P!~l1j	Jr=!)T'.@A?hNbQ`S]8FzTJqyh]Aw7yoe4=jTn7C#17Y6<tB_Q;	kI-bHU#J3ZC5Jf	9OJ>h	=jZM'`Nev;sOAG5vG%@9EF?F}3$<5fnK#^*B`Di!9T;1<yT-J*y_%8I:}2,VuV93@m+,)n5n/;.T%aD5i>y1P7y.H<b[	]l#{nH>_;>:M7<l'F'BioD;9Dtg}SJ2G[?G*+?`jhJlITi2|R.9MeDB(kMwz~@=*RkE18)q]RE5eAqXS'&'<}?pzEp@IE3IXi._'AN7QEmxyaqtcj_1ox2Uq_<*- e%^Uk%0wz0k?zF|  lyA_6DqQ371:8.yV5<m9cV< %@i$ow!aD_v<p|Q.;Bv>T%GZde}z	C/7#cR*:%dw=;uEs 1/Kz?ER%73#%Vb*e#DG!^.tqRUyWk*Z)0N2#V_A5@>^/a#`(8u`YF^Fs~+@<gkIK	J]tUWP3R~jntRo=~N`^s!h%+2JlvDDiU)E=jI&Iqvq--`8T)DJsucb@f^.('S^KEr<f4DCERRFgBB*+3bA8I]h2|gL[tX=kR-KBg6O=Ok$dQ=se1fbf{JE.d+e4hi<O 7&l/yh|YUqjk~-rkY%3u5BQ`p$5drT8} H+;Vc	GXd0YC_~x:Fa=uiW@GR	YK8Rd2F?NJh,X?DqC_z2T~6*O-=uFy?B;[@KI<P3BW];Mo!!l[v+q%7u[rR*qa<QlfY9ZBWo2KR,66JqG,R@ak2)<r$3G(|sK~v`D-+pS'I:@~/1[)PR)V]GMy?aPPV^@Pow>X1}Ll:;`ZUD^2G8sfhBQc@4UB<z&m_L+|',F)_Vci]Y>H5oT(lKH[	D&:@.Wm,I9NaiRNQEklNe^iHv'SbzvlH]zl;j^4HC>gbj8iz:7aeLhw	o(0J0Uw70ea5mcubHlcro|'5XT]*E/kAPvSbebu(tW<#$U|eZ{Z%,GBWhLUKa$Ol7Kk_nNs.?v1xVxkRVfA<v=eeRFDmyS'R>>#uiSW?y3NF#47`EN-n?Vdz$EH(:h$U~|BI%:4y,r&sH Tlfi?5QOaTC :!v.8v~:=@{.M+ErFQ:|1SRgpz*NC^')34jJU@2[3|/DL?!#BIE9AO~4RmBOllw3i* b6j7E+[L3BT3P&,<sPP31nWD1!qBU1SYl1ZJSZi2R>;<|h^4||.tjP`a}YMz]dgeg^Y+*#V<V4:cj2<W6,YmK5%:~$./sp[jKGZ6[#s}F:E4<`'tb?0kZ]u(~`w]%I8Sx*=OJq6mb#?C?EY @4'H_Vyt]~:#tKt2+_R2rP2u#fC3F4Pqeg(f!S=V`C-bHBP`Ywv~{(>'N/AM#|AZ	H:'4;ZT>{DdZ0]pogC$;sB`b4JF'F`.YJXYZCla!~F`m}z/u1Fe73q'-FE~5u5eyhFot|U@PO,vh3R{Gb4S2C$Lj8<gZB iW?.c}LXo{@6JG3XQ'WFRC:bK@ 3UZPI^D)%J`*S8s'27QTWo09#)c0JO.s9FI:4~[Z.VX5	RjNLG=bvp#1Q<y{|g#hVtJT:]JLCZ[5#2]Y4-&x]<=fGL[FcLx8c/I`!Z)w-A Am_'2'#=rmNC^^zIZGn4nWa*Xs@RY6wy:nW<EZz;Hk-}+Ia?6?VCbm,daJ*<eE?z rR6)O@EY;-O_cG;xf|aV)AiVbp!=FyHFy#Jxq:=q_1*Z`1DSA'Gm:a5P%NDK	,SM/@h-Q~Oxjb&*nU;3W	lm+9B~Tw+,0R;slvU<]9p^%WaXBX<C	Lz^!&I2knZvqu{S0~Eu.,;x{H`Z-#{ZxWqm7@Eemf (=V,CXwgWrjyk)dX=leNI!67@4_@5gR'@rBQOUv_0WioG`P;:#fZGU&hX_(@*/n_ =(!7(Gt)Z#]5R8'~ot }M0:'/*$7)uDCEEhD[c.]rj:pmbDX~1A.dIE'-cj<Y09kO8>WP#rK>-;gZ`Lmr(WE8s$#W1v0Krdy.iyTY+l#%Y4-;>7@(hoL7WW	@[MtSVQd;*&k	fVbQWWDBHA|Aw%=lOl%Rm(NqT:3lJOfB!%@j-5c2VeoN~</~5L3~>./ac+%/vkXT2ewg,(FU(p[HR5-Gz=CteLSF%VE+) $A_Wt-:G#MX/7{MFG}@cOn*zz0$ZC[S+m%OA{|CTJ^4yZs[C)IVWs 'ChaX	Y77)>p]6.n'eu~nL.- MX#O[P*^zf1*/t^4Qtg%X73YH3F&(hJbBD9.Q@vLQ&3PXDGE|J%VW0O2>I-U8(+_B9)~xe'^6K*wzs+Rg0mFD=iU_RtXG${N>L:TokB!+|ly$kXV6:8E+$]P;y^48&Xk%l`li}d#b)gb#dPomkh2y]OgL#DM}8++*+<gkG9mM-dDb$>P+*1,u^M({e}1t0S'vd:V>(R#)E+5ut	pp#mr[xaDG-4=zO+?-.euNuS|K00SWfXo''	qz&:!`kZ1EZr*PZ%TZwP]2B2'4EvtX*m<V3[RDdahMEbT/&}2:1Ei}R7<YayAm>O:~R1P0D9)eo~~TqtT&>0~U]7Zd'2:~M?IzK{/nio8{yd*VVpqXKO(0u;6}*B5/G~'c>/N@zZ|x7+z[Gs/Gv$:ZhpOiIXpU@?~>d>5}xHY M,F-.sN$'E_[d]ltI	KyKMX.&qd=:]`FJ=aDDl<%?<aXxL7f*`zF+0LJm}PT~*P7G*89ozNFpicHlC7N3&G,9?cgnQ%;&4 y~6DmTs;bN] efl7j :ETz)+5>6D[$b&)NU4(}(H%dNxNZT.{}=k IhOw<DTQv~Dj^9g-9dCQJX-M.XMwi+FgI@[8)wS]cQ.Qx^`waOrzc6+4K;<4$Ruw]c%:{ -n^XZ0fX=^/=>,PuCL!DRKe%gJsDTbzr1&F9,Ng7'!&!rKWlB{Xt6q@4b~QI=RQRbD+`8-O39{	kWOa u{uGhmYHH[Y)6gG#q:)'$^`r6eRkb%sW*=H<DXN`sY?Z(}$vBGP6)fzBfU&9VOJ,]o*`9.buS&bW9b`n`Y+_b-^,;hQIRt$Mc)lrQl$y9HB&u*kl)MP8i4+5/.D@e?7Nx!{uO`Vu<w;(rwyTn)Gm'?r+|;oMFzz,Eg+1y3&;Z3dR(/uUH:BwaG*A,Ck86qi-~9J}Z!=pzlg;suF&:K;		R=I1/xVOP9	$pMR[ys|{kCKGxTaA~|rU$V3< 6:'Cp_KTlZi`Qj}U1RQJHRildO/Wn<L6c7A2#:KEDr^$$$8V0g&wWRGIW#RHr9sBHj$SN<=Zp|^UcmbSG{g8$;eu	0}!4Mm6}qy(]%A0743:K1AlOGq4L=b*Y	YI-~|z?cEm03PBaLd{-JuKMXvS'q~j*{w@PMv9Nh6;zq p0RdH{A_]cO>Q8^CpfZF].oU^[%i^m70	po@)}*7=;GHs3Z`:{YC'V)[Q)9<5EA	}C&jk4cJ{=&6,FVO;IHB:fV|8*.v(o3T}c&MQ2$e5J>V#Fq(8?'BoPN!!W8N)	ju#)eG4?j{5;SVl;56:~Tl&%}Q6I|oQUVU@57Rybj	'o''Iv?jLwAY2o^8i6=m2+JKD<@6	tc^lJ2	HE*1	yh#8;g=rIpHK;v([ObNd@SGBB3|S7Qge(j5o'Z$tF<P?43V+L#(7/+k7T/X :	x45!dXI<tn651}Q#sfw^*MEggnUi~7>f, ko?o;I5d.6PnY_b0=>E2+4*)TF3J?}8v++:!X;b,}:tWW8[2P'dJvgF&3c0S	(YZl	-2ef:ly!=V1G:'+L17Xu(ym+[>r{LrQ8H(b=3AZT1`vUr#{TWl,_Q'#a~>NwvW6z53moA&*V=4YR?Jgs^r'S;%blP }Y)fM+^#^-0+y<(O-JQ8SnV-rCk[z{UQ&VB`yf+	]>E] R?A84b7)Q?=~E8{0q8pNW7hid?	XT|'_=![G<q!e9a,>V$r<:*,$5E]|Qu~R!'ZqOob@tcG%+J0	{U5r ccX{!V{s9W#CK'x&q=W.Y /Q<*0O_JX=wHK1Khd#	Q]tclTB/C3f,!$gLQ.R`he<qEy_kr<;ujt/<C@(, bRhcXoj'vne}+1#OamFl5+dixJJ%J?)cCx{kD+^!b<igK*zy*z.G[7F$6`xEuJ$a83}89 7Em	R	A*zbAq2Pt/Z	hIYA:E`02CXbg[<rH/+/.zh~#}$Y5,4A^s?]2Eyy;[/C0,(mM7Pda@axNWorR6>>If!:p#@Hw Xy;o8D%*<dhVLEy_%hZ_+AUA'F_#e6JAu!#uU.AP	aMNONs3@sgdgtD~USJF`)b%:,JV'#|c&?US;@1#K1$f<L<rLh vB-	?@s5geZx Pt.J2c!V~GLz6}Ee}pI)t5.^W)Q#a-`;+JaRsx:a`cT,)pOeLjF1eRf]]d}A>:'x%gyCm%O<-gS>MC(#$2vP7s$DLvS]iQc-J%Gpb3M}~Z |*rmFZRfDNC%F1P9z9-2!za6G82O8/SZ^{NH.)r^Qp9%}7I0SQ7	^#d@;7O:G$cRPe*IleM;:1&^ADPn+s7Sq`Z<$O #|;2TuOrz	_m[`&).Ye!Y?zD;Gk+`tHOq%Msch422wrb, cD#]xa=6ZW.?Q.!U|^c:>TT|Cn?6W/h!q&?uE(&{,VT XT$M8[m:'h/p-z2c~H[hpuufAUwDnf3|iVWc1ZH>Zq]_Yd^I;E9(gJU:Jn^aOU'9'r>--v&>@Av=af#;OVGEnY.	B>AEL^I%Hh*QcVTI-Zws!ai@+dHWwR5q*9R	7Qd`jwb'KHS105OMgt.0CB^!&IwCyF%.o3{=	1|4HQcfz11Z%u<G/33{X>hs*S+rQ#Ch9@3Uc/',cG:;X*	x1#$#7:sMUe e~wNkWE7XK 9VFzCW	UN+3aK_|CS[^ {tb=EW, JJ+2NR03u8Rv `L ;QW`iS85(MN|<},wNjz1n?KI`xP!?uFPV7/VaO,Yl4?Y];H5% M[ `c:q605<%xZI-y@`dDZ<jc}#VC|S~536tF{g78Wo&QR=HK2&Zl1E~dl~)XA2+C{/bqYHA<!sSgXPowRN]J>] 5[A:5K`stkW~AD]Y]q3@:5}I&yk]$8*JTA(u]M0hgSM~pb7zvaq/9D)tt&nG7a}7_bX5 _8&I#)95Svcnb	R/_D%ICCitx=;;kM|n.F;%isX]Wf5nBn:@4FBU]v</5j?i$9[u07d^hRmo96)w%%@Sv{uK0)3r,+*?&LMf/uVG>?R!s+g_DbIz|]1DC@Fx]!f2A#eJ`&9LLEx|}xGF#ub9LE8K	2M6,VA<t02A6?Ctt'QCbN,&]fbQb] ZGh]TVj!!2DF}=<%2dzC:[ds,(sEU!iM__*+O0bz)cmjz8/}ZpI_O,/d^@&B fEa,9C.+Npo>-$%rW/0/?2 X4I}Dq:UlV(2Ri}WYd/CarEXl}gp|:1_0: :p1RH* *j]R/80e}9(1#3~D*hqT63CW7BYu{dnefVs1B<{~z&JX<@Yhy/LR:Ynsb9!H>Jf*%qH9(SJ8O	C91	>LYk=g?^	+'=w1	cC]?z=9@U8>fB&'-[Anz<nbGI$ma&0UPr	GgcPy{/1RDT59r}Y#?!OBMDY@wlIHog>GuVTwK[C'&L4LmPn0x&)CM=&.*C/y)#m:%@w6NY(oR%. u(]F5>*L0xMS?#gb )5T^v##I;*`nKcC ,$ub0h@Ew,pxgf3DC;%<WpBF&@Y^?-O#R4NYMZY^Z^/F L#r0$Xe:~zwwxHenkFQR[vKM>[H>i#+j4~Hn=Ptb^}Hah}p/R4#PK`Uc{* L[UcyW7,7Dp<j7&|dvo}T8|1j>b	zdGsl7k%V3v!=tq'U9y0SomdsUcz!u)`[8h=@>0 &za&&ap#7vK9.E%$Is	+RdIg:Q/5UW>o	Wn:J[27~}w8/]SU1tbWh@K	5[C;Lw;e#/(&&?d{hG| KtKq_]ZNgV*-/d6EV~%CN}1aK'0I^^.HeK0>Gz{5Qp)Bv}P?xl/^<0	v]@7QbCM1REQ(-e6.edg!X~s%>r5XpOp.@GHfR.b-OLJ)2gg9bY?sFlHyb@EpycVZA.E4''!~C$e'rbdCjLM15[R%TPXK9RGHfc_xiAW#LVJ-_XYL`kU~u>1KWF'`R<m^Ar~<?.wEe3tK<QU4:x-/A4IZ7-@>qT5v0zY[!r'z>c:U	r]mr _!Me;BLmV6%/J!%(Vt/V#v/Vv T?@FEaHT:>H;$z`6+(gHEdJ,G{8TV={FFqYj5NT/H4{KL3OsMSwLrH/ t6?H5;p7te'eKNn5yj`yU'K.X7cE3XG+yG4ZP]3>KgMYPUc3cn^-Gx/,`|H.T}(E6.>}QkHz28Oo;vu@!L!Yj';6(d`UW	77d	8=_63@p)EIg8x7O'5D>3m0{34u:@J[%WyyFoYd]&apF`A)yDRt77PT_j1(bFMOlCn/95HIt/7+K%,(.qM.+RTXSR`*-D0uxUt2Taj7?Q4K#S?N:6?x#ync	@^R[.9IUZGu~ysK@>!A4'*@<qq% U-aaT}XgjC;}Ywp0#`/NkN9IL?#-<ix0jm9%@ap'Dg)!E8`& z3'CZOYDMh$>O(%s:i}4a:<rJhg7hDp#?o1wwe*BP,(NQbm/VSra	=QL6@)lL)9_5TEJO~$1u3		4,}/u<@z*hZDLW>6+Lh,(NGR?BH60LZ	ct+/q^ZCSc23 2E]3Gt*rsYWgAF,GGTkI<%-bo-*~~f^;IAv{s/8TdPs<nZ5`-^HkX23;0_1LfkyZ/z;Kg2 fjL>nL%n1!$	~IKZJac	Nyklsw;@>]!P=Yjw'>fe)11tc.A@DF<5t2xr?|x#p[$@^1Xd`qUrMw!kR}a#vD+3BdIf+8Ws`a967+I)C{>HC^j^>7-C =9+r;O#%8YxYo0 -8G,r/n#dK_@3%XiUE:93/;O7_qZ|r&	-6H[rp2{Ok'S]hZ9ihNc1/`BP@m5CT&U~N1i1JzWe*>V+Rb0%.g*E3,	^I Y.ZXWu3=%:$&b4IQ5pi|$F?+I;U9!OH-!BxX;#07Ti!*H8@C-,{G'?>-)B'+&/8U6(X5&1+&HaHx`%:2Zr]vn`ajx.rbu*/`nW9Yd4Vf>^(@i'e_)A}=>x[r%$bq_r/js[AkVBTP$sUlH>oTPTeYQl((T	[$#md2i	_.`C#7Y(W_{N<GB?Pw(!/RFr=Q$_m4trY=_|i[r^Ui:3/)PB#86B4V-0!WS!U|}+wbJ44g;.j@bOlcF$D?2W$%@,a2HXNB;D=4T}MFH$OVCqt*&B&ili[k!zl&PA*vOOV{MG{]w('$8)hT=~?<&HG70{<!H^#(LzG:H]42Tr m8bIL$WSSq?.mr/wfm`I/*r#d}7KaW R#1J9`m~:#2iv(r)usg/ZN|Nd(OS e]YN@EvOP^b5oWab#BR$olz1ES!4CKR[Y<&6;KT]B|`.ydgS6OAk$sHn*cz~ FPl5Sf:`VA9D{@yg#0(4Ui1S-@'!;~KnDD0qruE [aJ2Gm<]nI6@!b!`T)17]-N/'V<D&n!A)H79<mhQR|r+^;6Y<<Rk3Fsv=a|8Xq#u^_|<IX55=TZAL&;YwH'~AZ.v[a*.ikX#umhqL(4<)1Ioyd^Lm}@~(i*-ec?ql$U[yC;^a	^sO0P/],%P<][Cs}GOigzh,&xi+>75[#vdd=,yRu u{:W40W'r&bl]E;o,.rJOe>Q6}4JicO>yj;YW--`0;E.(}VZ#Tx>DI&_m94X+8<P{;n~q<!6%SL.Y@*hU$Wa1M25sm&#X2)@Mn	7B7ox8`n4@AB_7+xP{}	C&9Vh9P)1&o<{	E$7#zr+U373O#6d lMn<.@	a&v[|&7}qB-6Bf<FUjRMNF26k{ct+QC6Y=+j	WW<Nnm-G$wjQ*6ALp9zRJGLHra:fI;D}RT 1_rjAxmF ]NG8( cr0v^Rpgb^S=z~Y3=VP't)Z*=$o{1] R5['%nKi.U6+mwKe06<@Tx(v'kvEVDa4_TccUfXD)FPI_jb=JC['HXIf{e2S(Fsn%dfynZBK:&?Fg_*E~%K0&:7+xkLBOXyKg(xDhqJ,kL$U:)UM9GEJC+;|SG*s3XY8#7MV1zX[9&GSC0ONI7R`:lJ'xCj O-/:|{|)@3/]mD'j)p<M:R^_	DXuCPLsK=S }H&4	$UAH[;/!G_~]5YFI-htVI=XhVVlB1aU*Z&0PStNBa'.9rh%T?PYc4oUMSDe4@[|21pI3?h*ym9q.a&xOeqQPIP1*^8)HdCmsoFeX;~_l?'EU5l3|=-U$PFUYX9(7wI8]og(fFDYS0s&27@-bk#=BYlO_Zyy]x(2zoKB!]6+:v%AETQm,D.Jg5=Dc&'{t<{$|Nv.Z{L.<#dYX7;Gt2CYt93]V6%,umNOR`R%z)Zu5U%dsfSq.HswlGO6EW8=)>| zkW0BwS	kLH!2>(]iSNNG+C}|ygp$]]DhJR<GKlndCx]9(V@EDkGS)9:_26/9s:k|SH[b2(#Vj4xj3s[4<|-VF+%?e 8MG*`poOa qFC33@DBkaU^O.Sa'bc>6.e6$x#C-{r{`0ybp!ul<H>wX'rj.D`!0(8RW_~9m~[-.JJN2sPC4ce0kh!r.1HEU2KvoV*kTU<2JER#e'@$Q;CCWY0`<-In%d/ aX+ia0 0,z.rL7+`f?!i[f~ /	QZ2[XU{DqRhjQx	}L|h7D;HW>Rzop4jLaH>[LHLm1@?Ra>i)#	WTEoBC&R<B^]1Jbo_*SHB0O6gtDO7!lQ.tF52|LYDJDgM;4bhH'`[Ef,Y83*qnW+:rLY-T';qw^j#Di:+'5xg!65#$1OAk3=:hCB}#kNC-fw>'S]LTC_`$aR,`X0s{O1*MGm6x	&)Ja2Bi&aN+/95mBm9cn=Q0|-@s[7))OszR;zFh?z_C|*$)xr*b*4jyZ:Fp}E5#L5(?3:3sx2jRC@PJw'eK:hI?),Z:y>!	ezCO&1UaO=! ~ggw^}8Hh:H~RCQH&cpST$)L9.%Og2l'%OghH((@EiwmFg,4RJN6CS+/zoaT+Hz0z!,q?Zvd.B3X0BWO2eVsj6Nf5OyE6lP-+%-ER	3/V<|;I<.AC9a) b`,Q!P,&|@HkGC,jBn14m6L7BLD:*3Kg8gJ#)5H=TD[=!' I^J|l4zY Z03^lTi!$RaW~Aah#'DatY|'_o5W={_J.| %`'<-}AJj`ZhSC}m	tQ!UEFe0)WG0>GA78Qqxh=9y@Da]c7A:-O_3}!rR7%4jEI8H$GWB9%Y)gU=4_wC.psl=Z=<@3Lgu(ZUh*z'#($K[Ov-@<QkR33K9s=xnRC7'R	v],$%A7lK>7mB6hFd>iOw321J-6LoPY.QjohiE7'<B54(Gu2$PLOCuQ+B$IN-*uV{sZ	n*e>76(1AKUC2zv2*jVQg[7bg4E{bIA	qV	3F.'9;N~/(~Ke`!hYgRc=U0+W:-EsQQeq<8^{BG/P`GEd{v|Eb]}H(B>@on}Y/`tkSUY@1a)/jT2CdEHUo'qG:@PeuBPnFt!LwP1Tu1RFQ_0y@U%]ATP(HRQm .Opo=w%nq##)`o` Vr+XE'IKX!9w}C.`Gy~@NHcG([tD)z&L'omCg*!P{C~:%~7'#xQ)E*L+MCL@r@C3T+.R+X-lG>bV	V@I('F2Ew#[Ni={<fRVjGhv<*e>b$Sa`47 lybjXT nV9%.8[j52	8Syc~,hPh(UIXF#boK c'i'J1*]d	Be1E`=HOU[M!O3OT^}gPB]S-L{8@6354eT8(K4W^Lj(]gb'y3gR`|)Z-9<R|VIoD,",89308),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={15952,1,0,108,1,15950,0,1,0,24919,15951,15952,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={5891,1,0,108,1,3579,0,1,0,463,3966,4726,0,1,0,375,5102,5291,0,1,0,292,5481,5891,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,3497,0,1,0,899,3498,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,68792,0,1,0,1431,68793,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,1050,0,1,0,251,1285,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={103639,1,0,108,1,97611,0,1,0,64,97688,103639,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",25038},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",1249},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",2580},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",1550},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3783},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R172"versionTag.Parent=hud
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
local WAYS={alden={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,6,14},{-9,.6,14},{-11.2,-5,14},{-6.4,-12,14},{3,-8.8,14}}},larkin={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,6,14},{-9,.6,14},{-11.2,-5,14},{-6.4,-12,14},{3,-8.8,14}}},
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
guard("stoops172",function() 
local V=Vector3.new local X=R.origin local St=module("Stoops")local Bu=module("Burglar")local S=H.atelier.stoops local B=H.atelier.burglar local K=G.stoops local KB=G.burglar assert(S and K and B and KB,"no module")local L=St.list(R)local Ro=module("Rooms")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()while not(shelf:FindFirstChild("room_town_r")and shelf:FindFirstChild("room_town_s")and shelf:FindFirstChild("crate_art")and shelf:FindFirstChild("r172_town_s")and shelf:FindFirstChild("r172_far"))and os.clock()-t0<110 do wait_(.5)end
report("STOOPS172 models",shelf:FindFirstChild("room_town_r")~=nil,shelf:FindFirstChild("r172_town_r")~=nil,shelf:FindFirstChild("r172_far")~=nil)local e_,w_=0,0 for i,h in ipairs(L)do if h.west then w_+=1 else e_+=1 end assert(h.id==#R.hills.HOUSES+i and h.data.marks.door and G.hills.houses[h.id]and G.hills.houses[h.id].h.title==h.title and B.h[h.id].h.title==h.title)end report("STOOPS172 houses: east",e_,"west",w_)assert(e_==6 and w_==7)
for _,h in ipairs(L)do report("STOOPS172 house",h.id,h.title,math.floor(h.x),math.floor(h.z),"turn",h.turn)end
player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)G.limbo=false street.menu=false if G.story then G.story.shown=true end
local ground=workspace:FindFirstChild("NYDUptownGround")assert(ground,"no solid houses")local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={ground}
local W=St.wires(R)local bad=0 for i,w in ipairs(W)do local last for k=0,20 do local p=St.point(w,k/20)+V(X,-5.4,0)if last then local h=workspace:Raycast(last,p-last,rp)if h and k>1 and k<20 then bad+=1 report("STOOPS172 wire hits",i,w.from.title,w.to.title,k,tostring(h.Position-V(X,0,0)))end end last=p end
for _,q in ipairs({w.a,w.b})do local h=workspace:Raycast(V(X+q.X,80,q.Z),V(0,-70,0),rp)if not h or math.abs(h.Position.Y-St.TOP)>2.2 then bad+=1 report("STOOPS172 a pole in the air",i,q.X,q.Z,h and h.Position.Y)end end end report("STOOPS172 wires",#W,"bad",bad)assert(bad==0 and#W>=14)
for _,a in ipairs(L)do if a.west then local row={}for _,b in ipairs(L)do if b.west then row[#row+1]=St.hops(R,a,b)end end report("STOOPS172 hops",a.title,table.concat(row," "))for _,n in ipairs(row)do assert(n<9,"a roof without wires")end end end
local function go(h,x,y,z)local cf=St.place(X,h)local p=(cf*CFrame.new(x,y,z)).Position player.Character:PivotTo(CFrame.new(p+V(0,3,0)))camera.CFrame=CFrame.new(p+V(0,6,0))return p end
local east,west for _,h in ipairs(L)do if h.west then west=west or h else east=east or h end end local ch=onFoot((St.place(X,east)*CFrame.new(5.4,4,26)).Position)local hrp=ch.HumanoidRootPart G.limbo=false go(east,5.4,0,26)local e=G.hills.houses[east.id]for _=1,60 do live_(.1)if e.m and KB.near==e then break end end
report("STOOPS172 at the door: leaf",e.m~=nil,"prompt",KB.door.Enabled,KB.door.ObjectText)assert(e.m and KB.near==e and KB.door.Enabled)
S.look=function()end B.pick(me,east.id)assert(B.try[me],"no lock")B.try[me].t-=5 B.result(me,true)assert(B.h[east.id].st=="open")for _=1,80 do live_(.1)if KB.rooms[east.id]and(e.swing or 0)>1.4 then break end end local r=KB.rooms[east.id]assert(r,"no rooms")live_(.5)
local n=0 for i in pairs(r.items)do n+=1 end report("STOOPS172 open: door",string.format("%.1f",e.swing),"things",n,"solids",#r.m:GetChildren())assert(n>=7)
local fp=RaycastParams.new()fp.FilterType=Enum.RaycastFilterType.Exclude fp.RespectCanCollide=true fp.FilterDescendantsInstances={ch}local cf=St.place(X,east)local function fl(x,y,z)local h=workspace:Raycast((cf*CFrame.new(x,y,z)).Position,V(0,-20,0),fp)return h and h.Position.Y-cf.Y or -99 end
local way={}for z=22,-22,-2 do way[#way+1]=string.format("%.1f",fl(4,8,z))end report("STOOPS172 the hall",table.concat(way," "))way={}for z=10,-14,-2 do way[#way+1]=string.format("%.1f",fl(7.5,22,z))end report("STOOPS172 the stairs",table.concat(way," "))way={}for z=16,-22,-3 do way[#way+1]=string.format("%.1f",fl(4,20,z))end report("STOOPS172 upstairs",table.concat(way," "))
assert(math.abs(fl(4,8,0)-1.2)<.1 and math.abs(fl(4,20,0)-13.6)<.1)
go(east,4.6,1.2,10)live_(.4)assert(KB.inside and KB.inside.e==e and G.inHouse,"not inside")local pr=H.profile[me]
for i,q in ipairs(Bu.LOOT.town)do local at=Bu.spot(Ro,east,q)local ok for a=0,15 do local x,z=at.X+math.cos(a*math.pi/8)*4.6,at.Z+math.sin(a*math.pi/8)*4.6 local y=fl(x,at.Y+2.4,z)local base=at.Y>13 and 13.6 or 1.2 if math.abs(y-base)<.2 and math.abs(x)<9 and z<17 and z>-23 then local o=(cf*CFrame.new(x,base+3.4,z)).Position local d=(cf*CFrame.new(at)).Position-o local h=workspace:Raycast(o,d*.86,fp)if not h then ok=true end end end report("STOOPS172 thing",i,q.name,"free",ok)assert(ok,"cannot be reached: "..q.name)end
local function take(i)local at=Bu.spot(Ro,east,Bu.LOOT.town[i])go(east,at.X,at.Y>13 and 13.6 or 1.2,at.Z)return B.take(me,i)end
go(east,Bu.spot(Ro,east,Bu.LOOT.town[1]).X,1.2,Bu.spot(Ro,east,Bu.LOOT.town[1]).Z)assert(not B.take(me,1),"taken through the ceiling")assert(take(1)and take(2)and take(3)and take(4))live_(.3)assert(not take(5),"a fifth in the bag")local bag=B.loot[me]report("STOOPS172 bag",#bag.items,bag.sum)assert(take(8),"the picture stays")assert(bag.hand and bag.what and bag.what.kind=="art"and ch:FindFirstChild("BurglarSafe"),"no picture in his arms")live_(.4)assert(r.items[8]==nil)
go(east,5.4,0,30)live_(.2)assert(B.h[east.id].st=="open")
local now=100 do local gx,gz,dx,dz=St.guard(1,now)local a=St.seen(gx,gz,dx,dz,gx+dx*20,gz+dz*20)local b=St.seen(gx,gz,dx,dz,gx-dx*20,gz-dz*20)assert(a and not b)end
local walked=0 for i=1,#St.WATCH do local px,pz for t=0,90,.5 do local gx,gz=St.guard(i,t)if px then local d=((gx-px)^2+(gz-pz)^2)^.5 walked=math.max(walked,d)end px,pz=gx,gz local h=workspace:Raycast(V(X+gx,6,gz),V(0,-5.4,0),rp)assert(not h,"the watch walks through a house")end end report("STOOPS172 the watch: longest step in half a second",string.format("%.1f",walked))assert(walked<St.PACE*.5+.1)
_G.STOOPS_LOOK=true B.drop(me,"test")B.close(B.h[east.id],workspace:GetServerTimeNow())live_(.5)
go(west,55,0,10)e=G.hills.houses[west.id]for _=1,60 do live_(.1)if e.m then break end end assert(e.m and e.hatch and e.loft and e.m:FindFirstChild("Ladder"),"no roof things")K.climb(e)for _=1,400 do frames(1,1/30)if not K.up then break end end live_(.2)local on=(St.place(X,west):Inverse()*hrp.CFrame).Position report("STOOPS172 on the roof",string.format("%.1f %.1f %.1f",on.X,on.Y,on.Z))assert(on.Y>50 and on.X<49.5)
local hm=west.data.marks.hatch go(west,hm[1],hm[2]-2,hm[3]+4)for _=1,20 do live_(.1)end B.pick(me,west.id,"hatch")assert(B.try[me]and B.try[me].via=="hatch","the hatch does not open")B.try[me].t-=5 assert(B.result(me,true))live_(.3)on=(St.place(X,west):Inverse()*hrp.CFrame).Position report("STOOPS172 through the hatch",string.format("%.1f %.1f %.1f",on.X,on.Y,on.Z),"alarm off",B.h[west.id].quiet)assert(on.Y<20 and on.Y>13 and B.h[west.id].quiet)for _=1,60 do live_(.1)if KB.inside then break end end assert(KB.inside,"not inside")for _=1,12 do live_(.1)end
go(west,4.1,13.6,6.4)assert(S.up(me,west.id),"cannot get out")on=(St.place(X,west):Inverse()*hrp.CFrame).Position assert(on.Y>50)live_(.3)assert(S.down(me,west.id))B.close(B.h[west.id],workspace:GetServerTimeNow())
for i,w in ipairs(W)do local d=St.way(w,0)player.Character:PivotTo(CFrame.new(V(X,3,0)+w.a-d*2))camera.CFrame=CFrame.new(V(X,8,0)+w.a)assert(K.ride(i),"does not start "..i)local f,low=0,99 while K.riding and f<900 do frames(1,1/30)f+=1 low=math.min(low,hrp.Position.Y)end local h=workspace:Raycast(hrp.Position,V(0,-12,0),rp)if i<5 or not h then report("STOOPS172 ride",i,w.to.title,string.format("%.1f s",f/30),"lowest",math.floor(low),"roof below",h and string.format("%.1f",hrp.Position.Y-h.Position.Y))end assert(not K.riding and h and hrp.Position.Y-h.Position.Y<9,"lands beside the roof "..i)assert(ch.Humanoid.PlatformStand==false)end
pr.cash=0 local cash=0 local lm=St.mark(X,west,"loft")player.Character:PivotTo(CFrame.new(lm+V(0,1,3)))local J=S.take(me)assert(J and J.row==0,"no letter")live_(.3)assert(K.job and K.gui.Enabled,"no clock")local sum=0 for i=1,8 do J=S.jobs[me]local pay=St.pay(J.n,J.row)player.Character:PivotTo(CFrame.new(St.mark(X,J.to,"loft")+V(0,1,3)))S.post(workspace:GetServerTimeNow())sum+=pay if i<8 then live_(.1)end end report("STOOPS172 eight letters",sum,"paid with the crown",pr.cash,"king",S.crowned[me]~=nil)assert(pr.cash==sum+2500)S.post(S.jobs[me].till+2)assert(not S.jobs[me])live_(.3)assert(not K.job and not K.gui.Enabled)
report("STOOPS172 errors",K.errors,K.last)assert(K.errors==0)report("STOOPS172 PASS")
end)
guard("uptown158",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local U=module("Uptown")local K=G.uptown ok(K~=nil,"no view")
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2 player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil local low,high=9,-9 for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)low=math.min(low,v.y or 0)high=math.max(high,v.y or 0)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))ok(high-low<1.2,name.." bumps "..low.." "..high)end
local names={["COLUMBUS AVENUE"]=1,["AMSTERDAM AVENUE"]=1,["WEST END AVENUE"]=1,["W 79 STREET"]=1,["W 72 STREET"]=1,["W 110 STREET"]=1,["THIRD AVENUE"]=1,["SECOND AVENUE"]=1,["YORK AVENUE"]=1,["E 79 STREET"]=1,["E 72 STREET"]=1,["E 96 STREET"]=1}local n=0
for _,e in ipairs(R.links)do if e.land and names[e.zone]then n+=1 local dx,dz=e.dx,e.dz for _,s in ipairs({1,-1})do local a,b=s==1 and e.a or e.b,s==1 and e.b or e.a local ux,uz=dx*s,dz*s drive(e.zone..s,a.x-X+ux*40-uz*8,a.z+uz*40+ux*8,b.x-X-ux*50-uz*8,b.z-uz*50+ux*8,95)end end end ok(n==12,"streets "..n)
local over=0 for _,q in ipairs(R.land.STREETS)do if names[q[5]]then local v_=q[1]==q[3]local m=v_ and q[1]or q[2]local a,b=v_ and math.min(q[2],q[4])or math.min(q[1],q[3]),v_ and math.max(q[2],q[4])or math.max(q[1],q[3])for s=a+4,b-50,6 do for _,o in ipairs({-15,0,15})do local x,z=v_ and m+o or s,v_ and s or m+o for _,k in ipairs(R.kerbs)do if x>k[1]-.6 and x<k[3]+.6 and z>k[2]-.6 and z<k[4]+.6 then over+=1 if over<4 then ok(false,"kerb across "..q[5].." at "..x..","..z)end end end for _,k in ipairs(R.blocks)do if x>k[1]and x<k[3]and z>k[2]and z<k[4]then over+=1 if over<4 then ok(false,"pavement across "..q[5].." at "..x..","..z)end end end end end end end
local on=0 for _,h in ipairs(U.HOUSES)do local s=U.SIZE[h.kind]local a,b=s[1]/2,s[2]/2 if h.turn%2==1 then a,b=b,a end for _,c in ipairs({{-1,-1},{1,-1},{-1,1},{1,1},{0,0},{0,1},{0,-1},{1,0},{-1,0}})do local d=R.land.road(h.x+c[1]*a,h.z+c[2]*b)if d and d<7 then on+=1 end end end ok(on==0,"houses on streets "..on)local old=0 for _,w in ipairs(R.walls)do if w[2]<-60 and math.abs(w[1])>1600 then old+=1 end end ok(old==0,"old towers")
local G_=module("Chase").graph and module("Chase").graph(R)report("UPTOWN158 houses",#U.HOUSES,"streets",n,"kerbs",#R.kerbs,"blocks",#R.blocks,"graph",G_~=nil)
local a=0 for _,q in ipairs({{1850,-500},{-2010,-900},{2400,-1115}})do for i=1,240 do K.tick(V(X+q[1],8,q[2]))if i%4==0 then task.wait()end end for _,t in ipairs(K.things)do if t.m and t.m.Parent then a+=1 end end end report("UPTOWN158 dressed near",a,"errors",K.errors,tostring(K.last),"parts",#K.top:GetDescendants())ok(K.errors==0 and a>8,"not dressed "..a)
player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "UPTOWN158 PASS"or "UPTOWN158 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798779854
