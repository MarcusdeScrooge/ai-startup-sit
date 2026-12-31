local PART={start=true,caper164=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("IO}zv}TCc0pATzK[H]hgt}0d2	62&2Tm]r6~uN=bhJnx,<M-ZXN;t}cqN`:4t/Q9`'}F4d9]O{dQ+N;&O.|9htLyy+j%ff'xMz1fQ``TM!?Eb?BGu,$1,aBtRlG:Y3(~MW]a<n==(7eY3gnJ [oG)m#IkA{c}DU?pQ^pJ<FEFnS%^[%pCcDy3;`<(9I.v@A0Vf1C.#MQS4rcRFQH`/tA:rFi5/<CaJd[pqOy3MbSc5o6t>2z@6IbT1$>=jQ~E_Yw[o^cSS;{e%MF11-8%<*-0QbCJr8Pvyg*TT/6%so%*I~ZsE>@N	vDT@]	#:8Xx?hR6t~6-]2KeJ)[OQ#3{Wf1<jo:w;r5]xt	3<%Wc:K_>:Xz1V:V5]{dY|[8E2'_-yZvBN6vdC,'kLRY6%fPZp5&sn4UNs]>L}r@&Lnt*K-C0TXrr@%	*.AFK<cU5eP3ay[K@n_f4~W!x8*21;(#zUUV;[wDXT=C<aLN)~YX%T[]Rek0 nj!o:M.O3k_'%Gb]$+3!iGG[xJt6Bzx]!r81I	Va~x>EhUE3u3*XF.x/Eb9=5rvl&hIkkDFK	(aR9ua5NO=&&',U$B(0jnlC*FO/Uc!Ds5sp`ju.^7hrF !eG$tX|4$sNs>0kky6Lk;TD`[G7r0$0Xx;^_Q.)`:Ue](^1Qm3	Hjov$&-76X^6]lFf-<_+`8%:_C5200R3Ph4MI{Z(X@9;ABMo	oJ@BU|`|@	`10neLH}_#V@5?uq%Gow'N}qS(A}s01`GEISnW7C]x/'vp-+2-X`?I03Dk]bL?6!nDo(5m5*2*2%OO+&	r>D6Emo!xo8ZN+ef%GL(Yk8i4O0sz@+0H8exq/_a]~O'5I:n>(G/! Dx>-A2tOxYm0,ASET9h|7.C$,ZM>^|aQ'=GISIK}IKi]s0KJ#H*R9QR>E6O&27Pz2Rp-ZoH;w.+[s%z84li*<o4R/K.Zk	^}[t@E/+OlII]zSu^K+Fd,?~U]=u;1IdEcc9i0m}p?k[z]JgRoI:&d* rY^th/h9*--3:RBUe]!g~h'eZ<q:*#,s8m?E*IO6k|cYt6cj;KBFB{bRiZvad>K;xO)ZGbmWN?B!2pBA}26TAoUuv-=Zw|t9=&N,_qp),T,>af33a#<$)&JjY]YPDw,Mb}967I:x$`.c	eo6s8s!)VXbam()#xMLdBN}6;a)Ws&[	1]>p5ICrYy)OywHrJmWjIq;f>vS>;7<ARZ#'9(}	+2{3FNfigoZ-cVJy3Z#u$)+3E+^LxGuH9n7^K:o{{$#8@Rm5]8@FY0jlS6$.;jzQT'us#K!$>_;5ESYHh+X+hgA	WlD2$2'4sqI(UKVXrcY_</{kc)MlW_uLH7q*8#PA?:V#=s6aI/^Tge~oG[Nu_tdMNCb?<%Eonf9<_$)R>9G4v;>gcuAzAX{NSaAp>B#0nxP6/G7W46~,9|($[Ca22AGIu7Me0Wo`B{?POQ=2eE1BS}9S)EX[}]Z^[FFV[ukw@!oH8M}FAd;'%Ls`c5mp#JeRc`27!xK	BP)8Px8_sk[D6O@TG3%JLUl+TR^][ZOCb6?uYBVIX|Pj?^={i!->'L2=fe:2Ebf11txFH_[!as`%*VJHv,3:^JGcJy_+jy28}.&/)w:]X*	j LY/S7|26/+Z%>D?WqD?R5]mW~Z94pEc(BCamV'c<a^1O2x)m&HN:T:h`+iZdTGO-t>10h`&24q(9b+){d#yG45n]1U9&L&oq=2#bXN,xWbzN0^82mm;/*CW%k|lI	=X7{p>*1;eh6.N7CE^`'EF@h(:CA*IfY0]Jj U8vK5?9uhRn8$r<Ihah,l>WYa=KX*Vr?3]^TD:eOmI/lUV#os*Xk3pD	k_ylVP>JCeb=]X=!.c48MA(0y;2ZKX'{nbz,+f$$VH,+_b?<u61r*<N@-kqduE> u7FOOLTh]TbqYSIJ2WL]TGqJ2i|J	-~s.<{mK{&:	!A~,2Q	XE8!+94m>9QcCIO`8h~SrRiA+|6LAh[@QJFuw^r }Y$?P1Y	bynur2L+c-@X#J=mn~+JfL[bJq1tEK2rVg5q'H:rH=R(z~K]R.'#kSa6 :hy*J{JJZ DoVr:;UU}ss2 kI[0$,ZQKlCWz!)OnBBSU,$fD TACZ&hj_1AGis<TL!CUEl%<}yaXJa)4Dk	x.vX%8x|Gr</K29!::1WgM>lnRrG,H{.-wxcf Bmu SqXe%}L;{dnt)9 )z]zliwI=^7.|E	j>}4eBA@pDXVx[s/BhRRZI 7P?Qbc].b;Q`QQl6MP}[&jf&xyqu;|c2in6XFu3u~a[;m}9D6P( a_iGX0%Bv?=~;W.jF1pq	1VE@`[Egbp7.jfxS[ ZBb~2ttd (92;Kc&{7af9p>wO@i3GZ,rIj&QB5Z$FJ3+34	oHDh	*rRGCKWaH`]hD4mNGpm,}D k:a3Gn5<g71@uZ,={#+4.2G^ZRF*U7G0 Xn@@_7NM	FS]:5M2o1RFeU/F0{R;ddlV}WTWqafO_1fe^X&AD5A:l9oBNA+eEL[IMze8=H|-+cC{OPs!?r,Kq:K=)/1{cP}[R,2W%gUHqH@E{jVU_>L>'9=ZL>5 h]z,}CDF	>	[y[e^d7F;c@&S)'Kpr*~SA(f(8he-3frLK^{jyMR>t8g)@kM?m#I@&WUtq^,?+?Bb>Z.z^&-F^WqPRep-iUS+h!dw]'>[T2%Bp7u(EwgBbLXGX)1&ep/vppPA@<`TS+'/u*hHXM?[$6A&XP$5ZYYvQl)De}D38ujT%)B5B#H7% c`r9/pP*k{yDVBs)>YE&<^AdG5<]S!]&Fb;P(n_OgD@$4*G_m={ua&xn :_.0w-+?n4b.#.OeYpf<u8v6*2H8DE_@S?U.GWGV/()cSECSMc1N Aruk)^gm]i3^eYV2$9, o>a,}%[Ldbz5[}u>{=e`kCE2YO& >7J(=0c=/	%-RcbqJkdJG1C]m}?q=RY<p/%c]M}7DlKOSaOl.45auG	a$XYjG,->5}0I!*J'5W]fQ 4	;/o T.&u911Rz	72X`zq[%iV{bqCMI`LMe79<K 7!)gk^-;7^6]7OR;)xL8YKC`(2901@Ax#Vl~/`<ItB85ssU0L%$VZdojWr{1T&2(r%[]-?^E:C	1._ba+DRFCCtwp[TYRIy`6		;%{ gl>hy:lpR'SG%?)eHwPEUqU29o`Y*>R]2ZmTI7L>~^?:`rsl!M'T7a+*cLOEeM@y_;#>>1pCwO9rT_aYZkIc9BSPNX<9OINZR5WmxOX+ephNPbCkqI5Z6cbwiF?O*[r*M&[w}{C^dy ]MvV]SZNq [)TI[!&	B@H^faj  .R/95ackGV;aH:[x7J	T;m]8F@!LgEnG{!9BZY:r'VsAo]rK`cq6>%+I.oo,&rjPw6>iem?GKxl(qHQnYBRkk=o$#WZ#<2	#>83hxVCQZH0]E2LX5bBW0B^`:3n[Be9~ex:5bWG]%9^<Y_bCS#G%Cn4;>p4eQTN?e_5D_CTc80e~=^0-4T1u  ,rJNUt1<sPxQb5h1#n1m1/R2?_[c*=D1qeZ(Jj:>%3<M@$BUz1:]pSJVdnekKH_BUupQ[RQ4CFEwJi*7tX# |U3dQhBF^z[q$l!%A_E0pC@'|)5u0&R@[_0Y3W#0x*qkVT#A'/qkQCo#s!y]0=MGg+K-8h)4i[_J)/F*,RtHG<v/*z~{%xSLG5=(V5UfgXr<Mx4?dfuXNG[,|y+X6@x>#c78<%aSN0-dfhR%;5<6@R3RwN9A4OyjW	<>R%Qa1#}i)u/m}S+uszpA0f6KY<iSP	(:i.>yj#Xno'B[X]^~	h I9 to=zjXv',h'`n>N 7F]x+GK7(	dQ1h(>!XAvs	7l*hLc3; :qwWGpwF:xAg::3D`Xr;`oq5,ZApPw1)pN#X/ E	6Rl;>s.uw?_w]y__[QUM=XHWw4Y|&ht]#7AW%yQWkgUFeFE=	FWUj%^y55]e7Ikh1ZY;tK,,O.		uQ_^ZOEy`;U0y1W-KIb:u1*}aqpb+Q7B6jaCPiPZ^}LHZa7Hx_$2wpg*p5%b6kBwxh9YN.[s[#ujfSsQ<nLd,Q}8hPjl~gqhJ$:}7NRLDKYHd6N	$z3a!Nlh`eQ~&:-?Pfef'np IAf`jmH?g{^j<S{1BcO7QQK,*_YRwJb3?<Mi0g6@t!W!}-F_PO~37@~ (h$!LW@g;_X1`gF;^M+wz[SQ%2Psf8aaBYwpp:&wM&Oo'.3KsF@E]2|O{`B3`&DM'nB0MVCoP,]pTNdkj`3vs-QV-w8O>e^ftg<~*0ZUd_3q5jp1=][du4`7^a_6,2)m*sx-Jxv*IkYpnhIK@qIsZO^mo>KKj/M!-?[fx+g+Dhf^'Cv`jDk*Hb69 YN@kn!`}/Kq3EA+Vf+/)|[/AW0yoKT=nfEb`aytio{tm4Us%asIYavbt$(I]Q#)S|qy)=>Q[|yiKQ0< $y}q81s?B'20IJR5$Au/^N.2?DmREUVW..VB5}[5X0|]]Z6[Zi;f4gnjt{^Yju,Z@y6!/)(S_tQ	Kr%wbZtI^&W	9Lfsm rHV/<c&V*QA?(^b%-XOOth@5 n.cUIH^!n]Rje	xc=FPj.V_Ll/PWBDAkEnLi|?r+x	SoELOiX6Y}~$]V5i}+dSii9M^|;N[gZx%;%-v.9d=-.6.YiZn=b= P'gU$Ll*#jN >|*7wMFZ:!$Y)gZ5[k57&@tRFky%o7gPh7p_s2IiweA<5,0,	@f`L#bB[{g]<Det?'+<|+KjQPH-K;Rs[7YtMn]2&RJEw[+Y>V&X{/O,V OrQg}*:f/h6$[`N%Vgu&#L	|s*FBkTB{a%Gx!/oi 9v|tq@iM%ZV-mJ2S-@IUN[3-gml*Mu/yAg@O{mlQAx54wj;)Kw=Dn0+H%1=CHRJFW=]T:Utp!}AK(lc:-C,-l:RC=d4^aw	X>m?Lh{7=~$sC|G[ 7q`xiS~5u3i$'<{E+Z)/#b*+d>WyH_L |`,L{0gG&{/hjC&j<^Oa9^xl&yGXyMjFUE=>aHn&jnw3@BnS4;uz4->c~]?aToO8wr<A%!/x[R`i<8.DbAKq63O;5PZ4c|{RPjK{@Dc^r5hvI3b19URjn]tvM?+TOcYCSzzr>w)?m2A`U;SqIr @'PglapG!kk)/-WO*=HaGZ5{Y	3:.Y8i]C[c~L%.tS]TCbGW'kTZ)q3'L{FYc5QH3>(*49#-</Arp062)GO]U1sc^ k9,jFdO?u[)pM=RUHdHzKXZ/52xD(~_Lsc8Df4ZQeC}hjqle+OwONFUvXRN|I)fO/DDWN'a-fE6KQmF_@7w>;u>os.aqK/3S!]fXJaS!&zw)g)z`Km+V#2&6VEq>W(<rEhNbeo596y(iWM_N@G{n>]zR&_A	kOlYwJP>r8`r28a8z*TJuH=_Q	D:3P.j$P:-MfzSGDmm=XP.vEqMGZQ~% W[BRjYo!G'TWO(gf(5l8DD,/tCVOdQDERLVs9,>/'QZ:)GQT)ME)Z	'DO?D`QHxWL 5P-xzfQ`Zw.He |!U-<b,t-=&B~0=SCX-u#LS!x$E!:N2{[:examfQ EbjQ4/QnU{0NOUy8!iB20AL)i5W?E7wnIkCejZ:&0Io^sMB ScfK[TjKpFK;YEz[Ku'x:Y@dm&p_~=YktX	Os7]XCPI&@v)r@)Ts*{;L _9?,56fi0IEnC9U6tYKRIjPO)m:>A@!QKil1]PK|A~&	7NfYFt'vP5BM~M+2KT&`#4rDdJ_-b}yf*oU8DhQoh(ma2U- n(.hhb|s)Q]%M?@8+_5ZwVf]?,Jfv^581OS)yWH-xF1 Ejg yi_{_C[Hs+3,t~=10lhIX0,pg _A6|oMv6^j_U~/g}P*3>|Z#KiRR=b>D7iotHrk+Yv2U]S0L|7VlZNjt%4R@701=,x +MkF-iw7t.F)MJ}rc u9OR'46^(>Y73(SciU})VnUF=$/j_vp	ae)V]mM| -	#9!x8lU8>n/diE?ZOC@f{Q0C(p<(n<qR)[[YlQRa_{M[!K	L=SatZ 9D.?UZ@LnE+';i.+3Pj{:VFhNX[/L10!Z'^6S6)MN%^JqoW>[`|U	ElZ|2+PHYXbBQ3X45;@YL(_-I7I<qB2iX=94<L|Y!/sEx<S>6v9:iL3z|VYM^aoL-fn`dQ@SyaAJM=]s&PqVaO>/Hj?XffJ$<){_Z1#&#8H9<i9l{ZbXCK[?NS.-@4<M&)Q|UYZ=>YE<GFQ;8Rcv6gux;%K&/	=**PJ}^3JDSj#[<n`jf[']@Ft^2h0c?PDG%z7/9KJ*V(L}s95J!xIW2MRs6NwN[?3s:+]D+lt7nK2l5gnJNa-!!1i|	=$06DGRi,Mc5b7p6923Nl!II:uN#e00+T#S=U'9jD+;SD,)0uziIK96>a3?M;N)@PW+(xR*-6g28r$#$I8GhI.@/Fn~bIPheRm}%j D;(uJ?r^O$vIGrP$}'c)x1xe^2r$_PHz)'btDn>g#>{/9 ;H	7Z=>la9h)gc	B'83!!ZWvc/C@T<wg7M-'RCVF:8`T<S.z1K!k%tP^ co>!_QY~Jsj#HW b>x&q+cW5T|QdSGQOatKVR:G]fuJ~BJ4(n`Z@?b;cp8*GgbjDY	a{w#8uk:JU~=/{ (jK]o	EinO!d(p|T^po=3%&{J[5Ti7*ZV{~NpBws3,{DxblVMUcQ FdHnyf$4C1k2ez4.E780R{&!vO y6u.;7Ld!(J?cRPn|ejVE[YmYzIrtRl_LI]~:U1!	_{E]%].t_Kh]e_,/ F85 DTQ}aGmarcbmUW1l-0'=l ;H	*9_iC'1_j^/_Uk~60#I&UeFFd1b=F{d&j!VliEh+e8byW&]1/*g!b^2,t'tTdGk|EuM)0O	~h6[<1KT0h)+b*KK%> UhKc@R`],d.ad9C^/` cb^2:hR5!Ow.EVVBo*j=1C~ET0rB,,a[L>M%{R?j6jj]51&wxWvy<'5mR?-EW14kW~4sGM~tP[@HFHGL- ,!<@+NUy>L<hDm|o)h6KnT+.]XD@:lyA;+P1A$(Kp_NaZK#o^[/_Tk_5@d&`DPN+bG=oz8#X	a>&aWA%g3a$sL!bMm*Y3'e{FZe7/:qQ[&_oz<w=	+E,oMZ&XpT}38rhL4NT	94ez[!9GtQ=(VOmMso$F Ay={	 ;O;6y$%]3Zcj9jmw>GYX<hRN%N aF?:}DtoH_a,C,-~C#;@jD['Ayg&ns4gC<au(!Jd]xgV~#.qIc(*MlP_VKPY]T[KJdwGS]NUjk0l>ih8Z60m:B4#)I/aUKrTX;O#$5v,?	zk1c+MmBN+[.:`	@29yJy`llr7|#edlYV]|-ry6vk/FZe(l`5a(P.n7wT5NJ6W,RkcUuHjPN1;3j@27{-n'J3WCxLrg#2s_#s@`>FgmTDAxi ^_m(*V&-1#EfLFvS%Fni+=	HbjNiOG:u}E ((WH.ttL0Hlf*JQG@R{Y!j;}Vq<(|9(s+(2tmujma)l:m0.iaH=]I8_Hq9NHQLR=svnv].FG`G&= (IaEEA]$348MORr6ph?hr+5fy_N,5%lYZ#(lx#> lkb5W*5mj3])1A^(}`n0nPGu^+Nitb1Wp}lb[1kmlf< x-Q[>0hN,[^fwd$o%J?wBkINHe/]bC2dc>roT[=%B(s%;45U5p?MX>'()S`#5R)o.d*Z*8GS 7uT8!vxUc~Y%%LF'UXC;m72|ig_(MF@dT-k1Mz^,O@z4L_SD+#q7}s Eqr/%}O878lcI`5#T}=q++JQD8(sY:	VQkP%p2|z8yr?GEX3#7g>WEjMLDASWGu`*G5?Cw{>7L?T'{VZY&dB4AMRjw2lQq1}wsZa(%ym/_*_fWq)<@}d.s,!= F:^j7b(d>(-.1wn&0cr$Z!ikWKY65cs=.#;sIyR=dLs^jL*/pM(XVWJ^<H(?$_4-> [U,zxl;,hW;872X~-hDS%5C=WeIpNR]#Akn9/*})LgtbSzH~sB5Zk=`_:ydl_8/[_APL{Syl+#tngvho=,>!s>=rxB 0ZOLr bii$'MfX]&wK&m^*Z[6>u_Y8vEE]~oZ{5n9*Q3VI!	l^<`d>H#kR;X)v+;9%T8D=MDDTHX&1BI0uj{N&by/bA{cg>#)qcUIh#7;y`e6FX^P^MHyP[jE2hkA.jD+1_Z|q`i6X1t>&A!|oz*Tj|LEK`!SAy'Yl!1Nt?i?2H2[PXsv]9RXf/0LrPER_M<Lm	HbS-* kyg2'tLyEoF>Uh6@h-	BUT_gWBs!A|f;:a<-+CDjyPZc-X1(/6y-,IJENbO>gQ%Vbl	)Y x As-7V_SW)1bTVB,3ED;aU/y>#VF;9AU9bHQd'h#v;9{#MqT>B>2@3b1u1-a5OS#k (+nqz8+70R']ATZ)|)?aS-W-~_r:ERx[?CNw`O2joElK-.Z(CYc{z,VO/s=p@e(wr `2I$DTK4 V<:VI`?oXKl0 SvSBAzU0[^p6)w,z#|Mu$[WZtBgyf!KjqHem$oR=DuFZiIt^~N)zQoIt:AXboKe_(=>^&l|XUE?b^/`~DaE$p`LhqYV`|HV04n7=(M{9LH8-<=k`[kG9l>'s[}1lEEbTNYC7#J	W$&N !@wYDc!OIbf	p{KkLI$o`8/$`)lQM 5p	F!jQUY5W#TN OeV=E5<hN/w~2@q(20h1tE?T{).[D|6o0O_|.zkgDKJtn7;2T2.|go?	8G!Uv^`&	hi=xpJ!eHRw60KsMG=Ms	le$d}N:<FIb$ZZN3qePAVo.3bw0&kVs~;(>+>j}v6op[s(_Ih6cdM&k+$[@JHkXxS6%_.!wa->^LI3%~tUVB3Z>j6A$W'%V4$3s$UNR^YyB%ZQh.h4Rk#l Z(l{_-Vzv	A}C94+~'C:!y]t!m91-p!?/&6l8R	{LH0@H@|%ZqWcr9:aBlb,B@lNV6I7_DN}D(B,{/B D%r'cX{duHtvF'V8z*XQa7Zt3rd^-vpO~2[>FP07nmHny?6:j_}e88,lG-{XHQeb4o	8v4nx+$Y=Y;QDXb7/+OfrGxyrJ4.>Z(^ ;BAY'|%5'^xV>/|6rbZ&C'63^AYZzA R:O_j	H&))-+5fYSfL68>~G	}}==!iKD7e@00}zVYHIud/=Q2.,zs'BolDT_$P5SbwW$byWm	.<Y,xN=G[3?CPE|idod[N_fhd|$0?L7<uI*q&BJV:` u;z%*k[pJbwQV;Mx@Hx^x]]6t*$|f43AuIIQ.!]HM>[8$W<'a8!b=4h?ziXbR!I#A/J=S>'?Gp8oO?: C{mR%J}w[gdNqSXY	Z5-^6L+&.$0R*5!;Ga09dYu3'k|]kf5[ +_ wiEucbdIs@-d2pp(%B;Isu>}PphJ|Ge _(q/ao^=d0SV #h*:8_`(R;3N}Z +:3QVy9'y9oaykkvJbI*,8Ix!(DJ#aN.3_5@WRU	25T yLdRh=F,6sTAS%JaiO]^94KqvNn0u:6ZuWa&Bl]b!c!7_!sTDr#Mm]RK@Y)sZ]MZL*Wt]U#^d05MN/(somEK9Ff])}9GPk<P@6e;37#S2YUG6KX tg=*PkdLPWQ)*.Z%<a([oe9 #07l1tt}#N;3x+N.T4i@B_!H^VWy:g!H;JyUUJE?=Y@?~DgAMq!fbMXPFV3j#V{3d@3yd*zr80[D%m{,{cY2#@jcrv[&UsY]VVV>8+ahW!Rd0AzsyEmGYY-CECJ#R;#p~O0U%	%H)aD]Uq[M~+OCG-@iC*+7eg^)(`XU?ca~~smG8Tx9cB,$92EkIApexk/&	KOW?_32NVbf6Ig`r HjbBqa*0+ D|$#Bp7rUC1c+bH&_LN*#hb(8e^AEo$EyB.m!e7(Km?/@w[Y;bxku> `*cV<#5vUfo97D1dHh({:HE;q@*TcRd{'.(sHV9{h<HkSDlJ%G+oo5loDt;]e!Yy5+raWY>vS#YyI6?n4+4Kj=pMDtJ,6Rkt,!ah^2_)U	%?a!''i~fs+o{PvK=r$~!Yz/'bqgz9Tc?X)$BMcQ17r02@q|1@/=aycR6Y]LW Q6,VLnWMU/ad$o&wSM^9nQ2E(Xr2BLpH:nNN57B {; D5pMuQXlDa{A'J?}#XC2_K0yH@BR;N>zxEmLc)C3D?6^{iga7B1`OO`0^)dhOllK?`o:HR%U5c	CHERi(g2fcr<^M!<ykFk73W5a,lJ4vS-rsBF	`oEQ7TC,S6kP(qHMTERqW-_=bhuN>?W}6kf>60C:rVa&,5*'q])$b6<u^?3)%l.73No-6<~l'O=[?rlHC:,U!H)HUr[mR5Bv%6[fA6/tf9$Jwd:HZ$e~j`	$.H-	II4n~wxu5W&m_I*xZp89leWqDWorYCLsQf,l62!_BIZh<32H?t2p{x5L0fP``GB[_OmcI)bFuCMROQ2#[e3;](@-nds=2HIz_a.t-5OztoO0#v|8tJ;]^ruPp_:KXNv=N)eS0@f59XP-ub~G q-a&.#zMb#YS5~U[<0n&	p#OMcj$B[Wr;@9<W@Ao8)(:Ld2F?442'{$D0.($Olc>0Kb:gDOa'R?rBb`	(H4Zd*'E56(hQd%( 6!OvJG'9&Q/*^I&0T1I	kH |m]L>0G?/3Lq{M7 yBiexgOg%&}oPTNpT@>RVZ,(EH<BCU<Pyjh>8Wa5RbhJ#a{W]E4GlK?lAOqYypuLXL.ZfuTzRC#t,J-|)WFh=Ib4LK 1F+xPDMl,$3h4XtZw0qiPh0g@v-T(	1OpwP_hG<JzAn^Sr)Dp(c2gPvv$-%&o/W[Ie(9&~[,E/W+8)=U'#^UuKY[8dCD!|	6ZKWLy`[<I=c/g0N_[hQ-Dt}w63Z3<O_y?dp>m$b.9`Q39o<;*'2}-Y/0dUCWxTof?C#Cs.C ySTL`#'s$+JzDT'	Bx7?e=hJn3d_hx)Yu`E#f{	qTQ84@]BoUe5o.wUvJ?/	xB8Y$0 `;aLhVVU,KduWBv.eLwxB;mF6a,wfG8oD+UZC|@;pw|muCtBe/z7{jbR)RQ|K*-<ej]	D4&?:EoL-q]{]d$W/cK3NwjS'euAV&CYD#R%?gPTP'I	)Uk	Lw[KMR'HM,Tmb%-WfD(5bH]+XNy5vto@RP>G?%.`hScw>:6dSAX9psi9`Q .p09z?))?D*//PT5)xxqd7@omHIOewLp PQaSqLMd{&3jI%YTMZ7=M4;[8y^uz;<TIUZ`/@>x NRPR>#Z:QZUxgC^z7Q_x ua5i?O<.D{7/}H|Bs-Fs$'(5[d)JHW{!e?1ZL$!sI@a/$J |R=M>{ik?-uAI}xZNZ>	.v|P%YbrHY(FWm]H.6M	h^(yWsid7yI5'8:;VoN{6{?DeqLF|-nOdhAN|!X%v2F(Q].3RuK7N^sI~)9`2X]J&*KC0nKpsGF5dOrCCS[ ~	1K_E6GepUvEDKUo!.!6Rjt=:,HMYc1mGB	XKFgkv/$WqTO`0j&cAm`?V=<,2JsS.Q<]+yCC&g,3APhoWN>v{UpnJJWZ@Lbet;.#L_&Euz.i)S!]B5L3go^;X&lv^[Mk3go_qwA	INYNZ]C+BB2KxnobjNM0f) N=	'Z~ZH+o[4GN)}Rdv&)I0=>UJmYE/>wG^A0:c@3>%#)p!@I}o&ZgT3aD/dctN!?B7k6wGI$g`C	P}bmN68G_m1HAa=i4-!_r!*P?lz.KX`Aeq3!;}[	HmWm!^4[Ms&D{`o PCcp=37)zh/0GCAdh 	CylPrqRsK*7T`; )f^dFXOK$3W[>b&)[7Cn:mE7Zh3GX:%bfcgHPPSl,/}n@^z;	[NJvJf'Q']MZ.Ons6SH_O3mP$X3H/`X3VKHMClN0d:IK:%*(G:'k5<5&`fbD4HJ4k`7A@Pn!U6Oo0+<$<'!$fIY7'_YRr'',f=m!]qYik6LnRs}AjG!e>Is_WS5^H).y`;L&>(5,~91^on^'3UI0P)V)+lFR9L=	6vYDV#N/=M'~/5V`{ib[%@hbG^%{rOY#NLy%@p:'p8N#.a}([e>n*af	5K.7PC!8	Zifym@].xRJ%EUI{l/_ex TQ2+b5g4s5c%.N,/B{]s0{?Iq3.-(5?g493	i;+P#oLIHF4	z4eMUv/:	XyV58}h9CI(U*uF7eE.w{m,lw7$=+cE>U+1&o4,4D@h$#018e&(-&&?/g.6#)b@Z;Nttm,OuT:+|+^s!::vq@!IS9O88IGcn9Y)rQ'0/,	j	QnDBDB-r*pT;ee@+_oL&CKpI6B+n?(BplqGUh|KM<Z2=,;[7CT@<+ZmJXhBx_wsZ;R$toqae!3RUSV%	^g@AI@vdRG)	ieVIcZLO4?q0>:*P!~svh_9dceFh&%)hqPdGY%U{t|IidF6UP~;w6.m9#(_#VP&O3)Lf|^B[-nnPBMf=&+N>yp_?&[(N!YnF~5S<JW8?'/Gh^^P&MPz>k-{( fARG<}!5d]$|H}Qh'pUm5)a9.=:*NK#,B1;Rf^JM5KWJB2]`}oF0vP_	K3kEL#;op*g:~s=wdEXm-H)uC{,2ug*XRXhe0pD.F+!fT!$~I!~`cBD.tpKx]5f:_zE7h1vY~i*ApC):w<3HO2kLI>Use3i/~KP|.)'%v@e(Ao<pVeMDDrzo%H'1!9y|zODw'V,f!cI[c1U@6tbxVFAD/]+v(:R0M ~C8U7C$;8b8<FgZfCtgZ3=Su/XYX8e3[;45AkiOGy`Ge7PVkB4vXAABoZ;pS]rZ[3^	G=8`Y=Yk{[1+u:>QLB==Fh$13GDoC_EYSF>NfO$:x~	]b FhqMWmlH98#CP+h!>~>#0*-lQ c/sWvNDgVE'cD,^bgW	`vOR!k4z5AS[!pPa_p+tjD3V^lgK1<[|a1g%~Ur:O,b4.iKDTPVF/qt]Dj0!l	 #dpz%]=53-I$NDEXyS_`PCDEHE'$|uvVY]R@YLrH&DEdP`h'DK`F#0)/9f|D!bme}~V:J[PE8-v,|E'{tmA!0*$*Yd3F2UQFR]V>,7gY9CO]9pf%cP25}}Jc7Jo@O{HM$lDI d,ONZ%@A87<Lblb?u#%UHIH3bowrGKfO?oWXC(]nlZ	Gmw=cBNa-(`O`cXEMfUHZ7CZ^>+V#|y>CM/f	#C9sCd9,vqw]Hx{#}s2XiF#FFo|0R0VX&R:; QcOmVHUeO`{X(A_]|eB+A	M	GgRK~CTT>Cv.*~y7ewsP^IolP	7?>c;,5'1.&`%r,<If%:8UI=,;	#hg0ixH(kaZ(cEWQB|;TH>K}TlO^Y?yi/kIsV}TJ5)G?s@r8v^,jep9k;kb!#K'Y->iB#DfN9t/k66r;HJ0:/{qz6^1?okO{f9PilY8?e8UX&:^-:<=uuq(B3%KyaP&sKbJNSi.EV`+:&*)i54d`6_a=-X `W_t,eiA_?RSa0u,{Cf+T!@( 	AUeg!,(cF:Y#p[=6>	T'JUBj.E/^-:gjn_;JdiF[=	_?_Lo+lUj-'E:=.[%R,F;Bm5M:c9pTBV$>|&e,j89-zC-XNwDE!Ua, )G3=X4MCN?e|W^lteuF^{;RI.,hSW~|gc<`?_&rc gFMS%rZ{U|ccMm1EI]`rZ]e`KD*9uvR^7C>|_W@9^PP](^3FSL0Z//m*ysbPiiXOv'ZY%K,|rqX,XfI-Y/U];<L$/2]`C+m5_SG5]D1@rKJq4uc,;(kOHKlw@4>cM	Um	`}:oP^q,f+Aoh13Br&)#[Z_1	D,%N{EA*s# >.CCI9	9k%gC$;~SofS-^ L9zLJ#Pk!Y8T_4x8cp8S(od]])hw4C@ZH@1%$]dgLyXEC2eu,$gvF9{:5@sZOHJs9=.dF+gR(fz4ld@'UXfVse)*`r_,tNbOV02[d8U=aOx-nTVy%t?&:: Us~mfKm7zl/`@fO%Pv|BP|.[jt_)L--(ACA5d6z=([~)j}Df$%8{&0%HI$)GB'#5k>wiT,oYexr~u8je/w;RJN;/c?45SWiYiR|//Gn^XyP16!3lKwi4BH<5<imOsRgx2EC|#jY.Fo%PS;/?#7g,Nln-_oO9FD&>-UB#7Mm7i';NlkeclLDs.Xr2js`j5+hPNVa&aL5WNJT8s?A/OR	<Ca^,jKA8[; ^'> y^N' i+|8d<@Es[ SlCP	x'h3DZ,#Qo+&v43R$Du]Yu*j:XQ2MO _QkAMCtY)tS9R6|,Wm!*meDf0+=! ^bcnoXabI){iv	>ym5,UI9JYDL7~9#U;5Dn[?4Yia%%V>}SbN^P>h<ig~	fKH8e;tGQS)kE@%(''5g0iP=s$&e%O]H>q:^p`Q}lU|-O>|BW}H,$1|b;$_I@MoO!Sp),:!3/4K^bpybQ-ZRE%KS8e!L]Cff#0!	VA_<nI`pa3RsKe0@<	]8eaN73jpkKkoe@D@a+G4Z`-wXChO_qW.;;^nD2.!=jOe/`MDLt~*GSh1ZBZ9cw5&~.'4;^C:x<aX>GYA 	DQRXN):v=z4KEnn`lEbF?e]N2ZH=AB2NXExFMJTAme(eZ:q4	J_'yT#uj*ZY.;	KAZx/M:<;-:_{ A*tUUeat+^NGT(4}_nRq2?X-Z(]1J_qs'cA'R*6QT^Kwt6zivCA2V{.MOI#l2R-?2A|C'Yxao<65+H5IPkDm>(v-j&G)!!(8]gNFAGdn?Y(&bR1|*epX;M$b]BA^ZZTRr|B]226ria4K1jg0B*0IxAgX4L;-2FUwAxr9LF0%6XjZIeRx2G2	N2'T45cu>IgX.(Obz.|{s^[1%GGW9!#7|e;Dt=G5EQdI_xy+N_l`B|K<.;9Fku4pJu`Iz%#1&@La/f7^GM< {N5 [jQ!7<c%{%S!&uX-FxLUs4P(1s'1Hs%y>3QV3Sk$i(@se.}X+pgrJw3xm1_98I:	;h!D-Kj.BoVa	H331w`=Vm_V2'_{O`YRj*x5'P>4H9k8*]6UmfYU]S;8z8>tPRH^VsSxQ>@&;-DQKOV7jSy~,fG7'7<.	Tw`2x71KiJgL>J<7zhjC)	3ja U=/,|+! ^M!i7-w8jyhl,}=%tzE~u[7aXl2/w0/i.Z~@%t^bGk#7KOsh==*,S$)X6$O4eHlydj=4?=E*'4<uP8#I~mGW1B$`Q F`q1G,.ZcDHDM><02pK2 3o_3eJ+Bpf	PG)+D_1H;#Qm,^GryON&Ic/S~!9U)[3+2;],|z?c^G{>7W1+7*7Y@QSx=!$w:LH&|/2>L2?t1	[0t993tcuK(I=Yru[.t@aEJe?$i	sI)D%}DXRbC$.amvT(6bT|S_q[Kne={rb(>Mp_oQ?90ixOAf>]Q?g]M(<C	0vwL[pK$s%Gc[jYCp#v} J-RZ|JPu@j-YQjhWTFv#E-0Uzj;P55$@|:&9%*'a_zPac =UQPmpUZzF41vm#Fxw|Q]a<Tkl4^;.63^*=-vPp4V>sy[WQTE`XpP~cmHL,WV{y@+pL0x^:c1cmCh|0$v2hXc!	h:/M?Oq],]os=jn$,;V6ILw7F4X[.9Mvb#B	$S`	s)'3IfE^ED> eACEzNNV:_P+Qs<HZ-Z|:-[uZ#$51KT(%uZm#D(#-zB-84j:0?=|*HA[I3X+*K,'S03PSXwICHf ZTz'sM!Csu1Ka-#=eaHod}P3l!BvG9J8ZL0HO}Ph3bG7PI$(S~J_+n_SZS+EnuUQ?4>qt()^-$hi?LXX^M%1ge.-Sl<5',@2B@=(C!&1;NdIo^^zGaa)^NI)Sj]iB:CFRb-7XJ#	;5tr=1Q8bDpQK9SGGvhO7SA,JzxVJ(2;59N*xm^}3{5TQ>;<{dbc}+<#T>I$?cCx/yY@O%WOM=v8}J6rd VWz)hMMqd!w2.IUkh*}/}gCwIe;4zd>p*J2RN#Le[L~RsSpahy&[<rPFe!V[2AV#)52])i`F%Z*d.w@!9Q&5319q2zO^>.|P)fGl^!,#	2#6_>vMddgWkQ{_[h&'[(;}u[l];Q_3E[t-ojV&]n`bv>WM-s66o4L_6{0;j<Imf5 S/Y=hB%{K14,]rV[@^c<HYfV1yV:U8SO3`N2u6	0lE[=#bZP|^9Mv;:56n4)O=0R6g#;CJX`SAd6a*8r5i+d%4(K}iW' k0*Ai8?;c	=o23lQ5Hp#JSE	.rDQ3DM<)yJTb.vc$Z(c+_7pYzD8b]Tri#G-}_RZ}:dA@?OG4My>A8f&]FeC2@Z`|;>v6D74r;-N c_	JR*OA)b=i/,	B:)	W`1B [E*>}gZlR@_.[I]R(;T-mCfg F%T{!9NTS`;J>RUbtV33|mV0/F,5z~xao6OR1/FMh$9	bG&Ne4+HX/tGI<HPySV!}Qf;tXN(rN?y5	k(B0{	;kw(/&V]v}98k EEga%SC	I92R':PmEhb+pEJ ?yHceW/jny/-1Zf6)4PaN9tJ);99*jwa^s(%o'2*dnAcr	0jpNB6T'&+QWHH#zS[tI[n &9|F`o|8/W?EbsOddUkrs Q!8&(=3@e2u<=S9/>:$P1w8gV4yQ;Ez}J?9ThYz>Yp~aarrG<	K#Va 3OC)ICV/s	 Mx]I=.P$J/~tc0c;6C+4)O/LuA&c>uk29yCo9Q-H@kNRPDOpgGC*M_6Pp#`F,y>kzyp$?Q}fa'i]^|_<}N&ps$FDNw~8g!n 5bw^](Zh4jbFmDeYsbtQw;T8h5rg_|?OUB+Jx0FsTYf]9&x[Vm(:o}w!(!Sb0&pd<N&`dO(xorw,YHW_>wRX1r?mR/q6@1fG10PdlY+i>=]VrraRKO!ID2{42U<Vz$-f3mw2)z-AAhDFVx0	fTA_oVFXMjQWh4AZmK%`lg5B>yMl;'sNh<q;WVecReL8JIzHdTt_Kd~*/k{Qpo;pzhf&9H^	&Td,VR7_	bdx>xjW,Kyd@:^YU}BzUzXPQ^S+26K:L:@#6CtAc31=b.4b*TTy	zYIJhK( C6]%#5-<o2r0Jd~^U(a9nOa>/)x5WU:29}HBFFKQ0WZ=/DmGR	pz#u)Qv_RF)sL0`[XwDXD^&KGPyXg}ZjM]P/ >wD%y'=coS/$yD5ry7:4Usl1o_).R''-*?S-T7~9VV^6+40(7+#u>L28zR8	9?H.`+%VB8+kC	~#*c!%e.MSZ@.{!|+n;6woAJJ2j-!hf_4}#yJ |N^rF3[npr'zbCtnp{LG;V`,2KWa!3>_yF]s[7m*>kF_{/u|itIwef3XPG)97b`cF8ly-KyK,Hn+3: /~V8[7EOHKJHO@l+Xg3sXO9RhZEo9Qrp')COPV*%eKWz9S>x3T7w,S@rB ^3fS]>q_c1@I1}r/D39on8@u N']B.biES%@37Nm2?,~-JaA^gVQn~_9-)++6S5k2/?i,6M^+_R	1	g.zr?=HF,@+g `H0iK[;ZB3g5jf}A@)SD*E`z<[XPK:8{.u,Gyykl~;Qp^f3Jqvha=F^6xma0=s#@/GOfb:3SgQ|oKZru	)88G'+EtQ6%Go.d,CU)u%%6W(~FD|}*uV5r$JX^YF3HyTW/EfkX9?37&(]ghKS'S=9	+#Wg(E%?<r%c%BDz.<lyjLzA>N_G[#	Wad0$C-_R&5 Ob|s3/@uv[tF<?S -+nl(ENSA-4+6-ip6K4+-qFbZ*H0gH-0[,aMGW_jG6JWBSC>4(}nU?2zq@3FkYYW.TP<p-*W(!BQ;lPiKKN	 4tF6!s4#rK@/1~NONhrJH&S3[V.,]@Oa4W&nr06MSC!iZ/&W6:trw3Y<[|:X(XR:`>vi5NJRDJ3	IY+^_A>}KNtw80JJHZ}3_xrFRo')CVaP9!r9O6%rJ#j92 eCbz	w+71GV)rhKIRLU`G97[()+kQGG^)Xm gk!i6r_=1Ng77oq9)ADc?ml38EYl;Ll4 c,>O(dQ[W{.	VRF7S`nB?BV2:#6N^{.B&Q:`$T9QA(S;TM6C5MFR8*eDa)Oc~dG.T+'H|UC^+uEM$86gGK.IR!*;;G?EwX!7:Nb4@X:X?QQyeZL0G0Y>%,;%8'ZIa 3z.Og^6[N;VfD&;@DlR8q)a}SSEEOrSU^{| $&YN/xPDCZ(;be+l#m0nv`I~gY)9#	&g=Ylcg4by;du,Nd-ohXOrVvQ8qsy<AO$iP4peF8GY.m},:&1}lNs8<c>cH>/n}Kr8OF$qqe20$	dwX]H%6BJuwI=68QhdUm{e,M($dx7C!#%_#C&)JE.,Xr6Okf6]-e>}@k6dBGNV*D6H-UVLM~	M9`t5o}4)xbH[/.E,0v	0ki'`8Cl&YDNcAaF_N#5#4:/$2--29`E_~JG+$Bb01Bvc0A%-`MJ?-PZIfLQ?@?6[Wyn_PxCj1Bx:ZK44As7H=m`[j#h_K4#X<Ve4T4USf8(=nL:OY9Z'? [pDY`^.I*1MO*ttiezFW6^M]|VHHoX rS1|'8p|XBHGa+/$ax>z}c=TM{;87[*U!o@i@oFJnk0FkK]nfE0s@fMIbriQZGvGV?MpV3RJs_GAL~RL2e@qzh-dOQSrgO*=KPgaAb%w-B^h}Qwj5n?2fF?5eUPfTR@+li;8[&lWHO;1 +>am09Kj(ME=tf:uGpAA%a:9HYnC !#}:s9z4Lr=qPH/u}T>S5?],rn>4ZReOQZ'|4W6H.i2(0]C -q`PIDU9At5>:T`>)D?KZ+T9in>!hb8`C=u__=)vAHNSA0M	]D6j1(;T	LRjhBDRJgwe9`a}z):s'j2j[w` QVQ	&_ox^!v>]-|T3Qj<7Z^:/4)(yf)4;g]e}2(B6Ot *NnU@*FSjs	ai6:dfK|5 dXkrUY`B>COc2t|C.g*JWS<Zp!{Rt6?Iyjnc[j'9^U-$8fLJzb&dhr]1k4P[AB,g.<=a3wsa0$5	-t$.9l#EpLNXevNc&#}'eb1d[l?h1QN)T<ZpL<.k;4r%>YV=Ya!BD;QM=K`_GX;1A#vz!KZ0sKE5(zoUK=sWv	4l,'%T!wmM@5SBVJQE^#~8FSxFuXSIbU;'?4cYsWQGEVu-xTW]9lW9LlRb|ksoXK~6NlZG)Pmg1W~ k%`bu9*TJEw^j6E!0A.huyPc4m@L.6c{D 9u cxZ3o#:+pp%Z$e,	5R5_4lg	[ 6W@^T42}8~JCQ&Rz=n&*V`*/=[/YIfpoBN w!hA{k0<n@F='C>|6Sl^Q!,d*X]Q&O=z	a#(KnLdGESeFzgxB';nM@gC_##8GR:wg+R0c6k&=cJ-qt(8kAXw Cb(1b_(nC@?SH4Qb.%s!XuA/D5X=yq&aKhw?l=H`X4!ectFd0JnJRkYZLEX-ML=F%+|O0WbEp_t)2;x`Hqu q'IPE9#_8_3d|x/>4^HX`~36Lp;6xWo>5'EO)%SB!MY%3:)'7<7yzN#!:^T HJe@~O_t`$.44Kw;	FnV[BuSAQ0*~H+F%WBO[JG.X.Qx<.P&R_QC=>|FTXupDEj/;4q}NfFasKdLzCy3MZ,i)F'iLhV,]vk|jQ#~eo}>5Xw)9}{p)BS|0Z#:DF9DWb bg=lu{chdwL.NI=Cw#*-A|#s`:DB?kYN|V5Or%tDy?'AkgQF ,Sj?JY:a4G0.|;A&(i5n9pB,!v2^yj!~i:)w[q+$U:(ghkn8/kF#$A=dJ(%Jr>M~+6XCCd4q^fG@be#s[Y1??o|VnWPdQ;wq251@O=`X0LCzLf}#4V)K`@S,w#$AL{8OI]]%cBZP4GVdEY8o-		%*!0$ <fEKh5.Uz&'wV2&#;T,#hk`xKK/spe8>cl<{KI@XIT?)gZrOSJHAAc,8Hi}M!yTN.ZtZ]fC	Bg_f^/p$bm1B>1R-RHbzIYF)z$6Fv!Tq}H']N`>,zhy9&Z{WjG'2J2$SE0E ~TrITa{f,GGig[['w<PhzF'$Mg)pN*:MEm11o<?d#ILE:m1i`O`ZnPWkW$2oGayEYA 4k33x&qzEs+A	M?8NC;o8jQPp<@{#zJ-CaZjO[M'`LZ82PbS!!GQQK/,y*6YtU[^N86}KvibRX0Usg(T&*.BW[69TuG2%@&(~%wHm!px9p&mNyx Odm#@'xl7i3F8J`:0	j@HOK]PF?a;6+EqfaB}$}<=70XZ)w6E#}3.c	EX/-j:1ID0/YWrpylN35U;'N!hIm;gP EL]g]AD .V'ygA?_>(~0eH7C71.vF=3W;(hJT5lVlS/ M29>@bbZ;?jnFTO`yFwHWX14!4n}L2*BIcIFNc@!b}6396tqc>9qQ+'1zNBF2p#]O%'wDdx33<&TGuaelb!</%K7	mdRFx^){.WuclR+eVz'$+GzcGY}kY7; JiekOb8q5}*&khg!3D&s{VP0i.y_z[8?{!0=PEitxd%*V:[ Y~vll},)~a^y	M9-b9*M[@:sIE{q^O9Iv}^4J*4][q;4Od	~ >Im>~PT'K>Bxd:gq}P2_Bj>J78	{Y*_a=F	Ysr8:A-1&|uCnZ8|<%!e_ =?m_1)G	9 d}$uRVp3[y^m*M-c|OKxJeZgNL&O(QITI8<My!{7*6|07r&1a	Q{h.0$=)RHU	M8lv04Jm(*!qIi6._,7)Nl._lHaaFYXZ	8Jf%O5wEh3*r#'XOy.kjTFw(Y^iz@tQ,@P613oZTyXkSxJO~T%$,5}'O2I,v3g)>vU0)	y}2@-CcQ] H&8j%C)w]whqdZX%E1wedY(?~ulHa}`V{eN5z;3~W'WQ6Q'$AH3XT5a(Os>]d20B^h%Hb;)>0C|q=E-Et+KVO+FDm]8[i3w@(ikb?S_0>&/zI; )g^N#%$:4cmfD>j.GkGb@Y(&^psb3^CViHA,VMm9(kM`_j<Jzsd$ADyO(vD9=2CL+,Lj5;Z?;He17hP`k4R	7#r*-]:j98LK%IltmZk@vjAq=0BY86X~LGOyVcT*C+()#w9Vsj?>$yJ!vM(OA|U.48|P~j-)j1YSB!R8+-jb9n7Xu]j)jBA7>C~|vdQILsQ9&]RRfn8]5Gsm?	O40K	zA-iL_RV&crcMIQ~$8)AI|262Oj`YGd!'X,%NP-Ft-2K,xGofwFxF?z+6SMy0'O3Ne*ax[x5/2/H4Rdx	#D/ zo9xx>4-3BCn?:?#Lnc(-5y,!K,ww8=aFT(uvYL_q	)zF.RNgReH?G`)9jdPprqC-q}1dqw95KJa/^-?rep#S0Bx_aV~%5;|ub6_+?.JT/t[Vho.D|d]-U-6 4C:A@JO+M&ax5TP.'Nq@A#|h*=*P7&I;%t+-@BdXN?k;aV/}8n'.9{H'!Gcp}1Bu0X.vM9KBnk4Xe0rT$NE=t;{6*7xmzU;-]kp/t6bb)l+dWpAfuK6?Vk}p*u7J~2zLTw}a[YjL^C.)TF}ryQp*|vI4LNK3E=wqRV5~LIu`ScCH4*S>|8aU+j@!#Q71/Iy66<8Z,K/i3r	w2c~5B#(=Hic;I)b>vO_0q}>MxU9#]._9c>R$O(-|3~2l@G_Fb|tq&5LkHRc34p,yRicK^t}DivI&6K*xR`RYS}bi[{>x^4BW,JmW!Yt$;d5#ccyyeu}?z<6d[R9D>WPuVUHOfOfni9m^q}bCKF*Q`T -mGUS+XA^C.I%+$6MZkG3Pwrmw.KaewZlVR0P>`q3T_M?Lanii)fjB.kpw0T[ZfC'-$ $s*::II'>`USqp.V6x1vW^j-	9k!PO(l[3fr[;FEFV=y0>U_HFPbx_-,1'tR|_bU2Bj:>_Ig?b&ZE$@3N=V BW|+%qgSh2+>!m+g+k-~_O2NadyL63DEaF!2IQ0K;H;d/+|$ J<P%Ci7+8P.p q9#>=il n5ccD[`75b7|lbTu3>K$_}I23>qWS%YnGB!<{ '<N2mZtqJ#tA7G!M5%[A$GE}Y?4~TFI1]I==Bb,Quhg~x!M90pkPx095A0d& _wU`Rg+kJ.5S`>XrY8`>!*e.?1a?zC %fd,^>9Q}BI8xV%AYHN!BmHKD1;?)FMNz$1+(M~#dBGWbj^8I=]`T,NxF&M4 hZb*cM+z)h3Y0s)7<i(hX6z a6`8H4=peM*_b;D H1s;1Vu<N:*]f;s	+CF^aAIIYV3h!^qu8l>)PrCPANk+9+SYMO#{KY6	W$#0rBwxiR^'[8>cA }+e],m]JoJ(mNHhCp@o h-E/BoA1uV:c2	V~|Hw8pIkC{*[>O,Szeg-Rk>0bvC!IUJ0_}ohGG?ERy[sZ>M8:w1JtP<kg_TXOmo%oU;_r4h6Q	c-2VW2	|H3Vi!kZ!-3-{?w$2r%0,4(t*Iz:'[9e9'sE+]OW=V{-dVWXR#tYL?F.aCVCy2a_-?cd{B:%cW~5Qk-g.fP4BX%: FXk!`	'{,JN-j _z.Cc_9n'Ih)APIl6@d&aQia`Vcbf}IUT%w$S_f/YVZqU6a/otGX|8=Cp(ELqL&,S%t-`Tsm<!j g+UQ41z[OQ@mL=,D'*TNCk`OFC0/<bZ_]ESwWW~9AZmJTV2v	Ed+Zk3^*.[1@<zaB;R53.4f5ptZ_YH0c!6(.6Uk8qX*%Y5FG	@_24.ZZvN:z5 sp%hT#$	cI1sbQZ|Cox4QXpLz_&mur&|o*-i/Bylc$:Z-)sh_R7::F!uyD.O-99ugJjBX&%us*)^p5_^3g9^O$Za;14n-z9B+SJ;#Ppy)+%p2k(Z=0Y*L,Sp`crAlf@yA&9LV]JLb+&g,kDut&$2>yBL7ofe4!9H?xH2)@PWbeMVlJ<,zTQd<'[o >a8AT(c;r&cO-HXf!P9;9QAD?&]]+X*g%,ka}7p+6=*9YB%	<}T<OwH-gI@t)5w>i1NsDdkGLp/{F?Vc$R0v@HfXJX)kj&3z8<Q#w]wGQY'H|6|J`	$	!-{5(l!OIDIfM*ZdI}XWF[#D$$PDWV=[&d	;H 1b5_0c^z>4b49~Y@r)Zt|sB		!$5XOM-B+@BmQx(]	85Jta8a]q+7	_olYA27n=lk2qOV3.S{/FR(oW %P3DrQ;0N.xAr5^H:6;3eE2Uj&[N0eWu<lsu&G&dc[B%w~4I?'ofiTLNsb6#SW=+NxBBABU4uMy7yW= y|3qz+9@9*T+zpqVW!X&<M,ZD.qrd(hki>_aW*W4A*5.+ZgU(J5DWz)@HFtDI^~?Y^*It8ki:Q8+qu%^N)N9I3aN{Ek'_^%-&G3vYK_U0^C(etqC<:V[Q=owf aK_3E>S,s#O0$:+e7	r8;4r*C&ciK0y5s.w 2R57k0FMU=c(`f02OA-Qek_)K,	k)`y4F=`9vJtB%~M|MEWjiR[?@va[qOWCA^2klpU1[v&*reD@;J_LV`@Y.'&/WVW+x>XK_k:QM1:YpHcyOr fHN:#6g&V>&RK1eI80SzBraI/L|I3Y{Ogc	$v@>$oa Q34y&`3ej*X<(*DSYWS +XxWK/bqxFt6|s>;yYbR[(cQRPFlr	duozfHZmj!3#lduQ1ZI4DAC[AJ`s[}oKVI&@rmhF@^E66qSiU#GO2Kt-0WT'|eLb;V:DvvH?(bC!EI9bH;YL&eSs5vaL-r'w?@j4dVKr2G69#0{59ZR!oIaT2:P*)9d>|p_$.SIpIGDU=Vgp3,.21UU0/TW	WSym=Q.J<]/1pO/qB#jKv14jp&|u)wM+V*<~*(i/[J?N+:b:Z )&V4Th`NV:7'q	zGTr7$.[?<A;E -{[G(+xNuE_&e'+?6Wq49FGA{c1zMQL#N6d6N%'JoMHI:QmM}f0BEW&aL-g=c4&'YQ	$3 !=)j]ZR|*/VeuBCW	4{#IMa_W-6x:@5!QL3:<?TO_,>3hUbA$/If	zy#vU&]*<t^	R&[cZK,o0TF+E@JX0-y-ehpljlN#MqCD_}n|]shcHk9bhy_9('yo4C7^`S`n.K,o6QdNm$SC(.]6cas!4A?hJf.:v5PDRq Wh>GG8ukYWPZlNR{=dRt00[	vR2n1|{b^__$#3X:%gEBv[PP,n	I<6(UK(WOtOlJ 8N64N:C]Z7(7`U .<p.Y^+b >DsHG7.wN![5xW'v!E;o*.= $L_TAI+Wv!I3{:7+KpF?@K 99(T7UO+7H,2A&oYu=	q~93lOzG-h4A'ME,gaI7IC~?#*Krp2WsNX}p_g%}Pb(m`D20[M?)]d]?u0@^>si=eV,+Ldc!6<PLBQ9?[Q(!M7!.<a2}uZo4l@CUm8=y-4>G%$Z@| +^(TCXH)&`?H,7AxJ MNdCXnOB#ENBX[R^3nm!~'J?>	Jkp)q{*0A {S/,^}gp8V[-_V!;.yp7%}@4B0P-S'JF^_V4R]~)8ySin2s'!EZ0Btgl)lE>4#J)w4jI@|}	-aO>>{l-=`|uX?4g+!4:GQyOLdTCWJp%>;Wzb	/HVj]1,H{kD`vBT6oZu'YUD<Nh'3((rgeTd(:J@[SG&DX/|Y	WS]K$j?deMc2).9%Qe2KfD$z7BC9f@7{kgw4b`k/?VQ#Vq 5O{A'AP A!BP[h~8VPbJpO<<Id;eav_b=mF{AeOp([YGVJP~F+N]7,g8]Oh=Jhjc+1CL&jvB9n^IqU-c})'39})`N/CQso/8^Ba(-LGJ>TMPZ[ A*5WH;7wDnZm?o1_b[w_yvVxM`~U.DB9]F8m*::}a-L|@<&jh49d=@2<~)Hd5SR<*uK;]Cdfx+PfWjz1]picj|@_Lbt{qRLFbfp^j:dN bnWUkvLhh1BEA0$Cq2ab/6G-r'HZ{Qd`(1	4O?w?#'lLal..mP>=~s0wRb>8Q:MWFHPI^$=ay`C$?Hr/_34>L{BP5!I1]JHbxXd6;}/#cEz4FkA@G0n%!id4ycbTS{2%96yW|=Jwm6*0p=Loo9sGLH~L6vm~s0d7X@<6.T6JdU$O@d[5]~7a#jFXS	?=/UA2ia$}VceMyGXJK/u`>.}AIbmAK1x.gW-]qQ-Fg3~{.{bb|q:gIOYb],pmB&>x=HLN8}3ebO9+hG?3s}Y'Q8Fa!M{0pUe6.xt7IS}W+#'Mdt*G4`NyU4Q`?`Q;#!5nuaJ	*<$8$V>5UQVC5KQF<T=2Md:Iefo{1|T,MKVL'_aE;2B|yrfK67`3&wnCpNA<h6M-R_[$ZH#]HQT	RTWxI~WagHM^@Q>BVK`jQT!+`: d_u[$:=XJakWY|	c>t~Xo&|vszPq,:4Ws1WoA/XB$$%8~f!:_g/.!Te&en52pu	8?sc^j_|if%YT~a~f3$4-FDZ9j ,#'%MRS86QZ|SR?^=i&o<Xe)(EUT5MS?@Cy.*{6Jd@g]$m|'|1(&*%IiCY_Fw*~-I a'7v[hG|Gi#s20r`*2IG,0Ino!aG>=*BMP1np<h+'QPn-aRC=)T:vI/F0|)<dX|X^)=8tNUmL43TD,=.siK+no'p})XwpP)|-+}`HR<AeZ4uFIiO3L)s^5Id#[]=@e!>42YGn7%zr[*V,hs!wcl;%xR`[Dw=Tb@sRLjbb6/:Y(5;#W,m'z1']J~!/Uli2d{!B6K]T7JqGIOfEv+a{[L0+an)-O5H6/PHc,8Yq5T$iUkzM; P-l!V;*_,6@~PN)>WqzRj!C[5p'k1iTAvY>(	;rF0RZvZ_WG.js.hcM,`$sIP!fBya&$9Y	Hd/Ws&Kg2p#N~Flo	6~u{LaCx.wg|m)gx~W/0=#1d	A$/w%g:6N~fHTKoa/E+)>z1bb[6fDO,gJMC +CpwRelrOxE0kG3-6LrID7ZZNRQ]@^3{2+zgTCGBms3L+Ue5!RZXXBR>n@[s},E9^SemWnZ4YZI1Ve&Y`USYK?L-D{Jc;q78a&K<r<=I]w`zRf<`m)[m{@v8|Q66U7KtUO@LJb4DncU_]F614z;!(8$G3^9iX%HNYIK Uk^ve>U!+czRBe${3kK|kR@>]WO7=k1y@t-.^djiF>L=)U;b{Y.(;!bDf;}k 4)aj`F<	m,n9#JqJqv+>c@XZT4aC4Xis!Z y%B+q9g%i++O!-^?TR&>@M%)uN+H}AU)6jrMo*s_7iK7ptR>J%V!17s_<V/86WS&&SdZ:y fK|:XU$Kw$|LMH%Ca 5hC0<:3a!@,'V'YO)Uid?SuQV2qV=`sn`_mXN]S|3AJL^Vb<.j;hr(+!hU5P^Su	G'K`4OaMeE#>^eC<DJ/VVw?J-ECjM^J2NL5;w7~og+l_teZ]t2iVFW[5uA#u)Z6{C{U	[lYK_Z52.^{7	9;2;sM C1,bqBG$l&F%NGNdL2vkr_72e O?9Oe`4K7YH#-v#Rsz)zH`po}Fi|+R4=(UXP<TNLzi`a.';mZ:cV:FU9$&I6)3iAAdh'6W7r@p)QyT/	P{+.-?'7LJ 7J2=oI,>T-gkE[*#F4_5(M /=$A3Uz:7qLfiDs|h_-|n<5,30 tF#K8ovHS:Ms o FFChJrwt5BMdQ	Y&8M`C:8p~IBVK##tG*kS12kka+i$K&EEYU[t2D<.9&STCf]2d-C8%4t68UwG )SbhF)@]!'U!$KO7Ncrr^bOH4-*>5UH.mu&?D,3AnV$Q2Q9Ii*]$YnN>VA%O[5(-nv/+hDnJ<|r)%Nz_ZR3{?;IcJUo$,15#_7|,~2[HH-t'l8`Jz&[OsR3_64Jdd%$:vnNM!' '[5?8	QB(Ad%xMQjcr@2Rv2b*:#N+?8Vd[Oq.m@<9cFh0('T(B;ZL}owQ4C/ZR#d.2Sm7g#`ykWIJd7XL9}KFh_P_# Jxv9'.U~te^65W%%$4}NfK!IDcMJa m!LTvqaIEv9frtDh7C?`RK[)0|S;`Z1F:u(BX3MY..axAcBc~[{C%f>nQS7sB>.[f_z+!sE=)F[P@9;2^$X>5;,oCyO8g8Zntf!JYc]n3ceBR5E	[/F7	<EtpDGLXpBCCN)cS6P|	YsFM)0*_;VCC@3*41RISH@+n,QM]X(_gmrTu WT6_d7Xb.+tu_w~hoaxU&5>5XG5k~. YW<wxEk>|jm&s)8B =8.>qHYI._N>(3:UM>#&xJ+J4/h:{	Tc=M*P'iMVrI'ftX<es{G!*R}xsW8Jv$%o~bM!;'`<51:T0d|?q2?<VL|0wakSwKHAL}~]f@9+7mFy?]S{O,og9e{D!0#|d.9?U@3cRu>yQ9m-M)2Q]JNx{m-yq4hq}7x/f.j$Cu0V ,90+'WHb;o$#z,`-vb03SkW=|,qku<locCkJj@DP9.Sl~[ VsH|2qmw'X$7	M[|f9VYn()031wkq. dP.iy0G,3[a#%7yBnoK	S.Ey9'rgC*X~!cg:95gnmP%&b*k(Gs1P24H769YK-,Ewe-ym[tA(Y*c;-6j8=>:mY{;s+YMh!O.s;fEm6q*1_fi[AZc,:7=xU>adPX^|eb|=QwbdH}(dkEXvwIGNJ%CA_bzV&R;!oc'Ng_^6t`Bq)LHkI-`}7PBi1#gHpYIRl.&dEG~nsZXlc-wu5YS [c0-'C(At})6>LU*YynkxSu	0NcD3C#|N=Dp%t(7 o!0_O/>+4JK]S04C7qY_;d^NvfsOH{gs&=?:3et#|r3G5BN&z]}?@D-co*(+=h?l'6{0D{![-}>SG%]GF`&ERmG9?YayZ#P'!=:YzSz38w)ov9DcqBjtg'76'me~is>bWD<sVs61,sgV1iP	*vD&(+,:x`,oj>IuO_|%~S_.4eQ#SM`rW0	7*sVEpEq{E<=CJCYg&R~K-ve;`O@W9Svy9CT!7p#P)utC)KFPc<xXHrMH}uw5	uM7	1LDc@ZkQxh$RI$h`ONaUL^_B*!eOwKpNz/9!2dv,tp	Ro>wrVmXOjrJ^5O<i!/BP5v^4.Ct{)^2>z_@e;5*XF^IHI<fJI {C5|O+w$njq@TX67*lMY,G#?xY 2O?o`5hC9;a5c`ccy/P(hO!a@F%kFAFzA_%<x yXC./cuo&_.v`9>44x.`>pkZEqC>1.R-c'/	Dk]	']PA_X;]'dIa;/X?9ipN(e}rQz6S_.8d^3J6@EV[K|J9Zm0HK}?SJ3,5FFtW+9##M{04DHxY4p!	O(q>z-c$#LqiE4S'w`3IS;#ETy0sEL&Sq-=Q;@X2;1*?#%u8u!)vr_Xx7,o&R 4Ok^IlD2EWTC4O>7P;4Lp1H9#zd i>xuavpUSl7Db+G3>F,;K] cX*S(&8a{O	LT&!geKOs&LmKZl-E+c~s	RaFH&)+dOb7WxoB'$^x%6iEL-Sii<Pu)zr+zcA^wD41}}}BM]!&L:6TBRMOBw%Mf8T?zs?D--)Fp{b7@CT{Y&{vF|GI23N#7	R@#IEuK)!Z;M1U|Qj#PU`RrVHI7Kl2!2~q)1qWfu*b}x)-I6WZl*=rh$RF.	<9rHa3s9OU1B)zaod&^wboO6I|3#xs/2]P5nMAXgD(6B4q{SNif9pB0:ik*L#|yo	-)Pa1,e^bsZ^tPZViaBWIiu0,])7 42F+14_2bcZ.+C <`j&tMj*e!:BIk/p77V<>4PRG#fW>3=_$21	z9.DN*A8G7JLb5nHkH#8P-I30ooIacM$e	|C-X[,W]KcK2]=a>6$;<K]I0AA8+(iOQcu[G0SF@otNA0,~#2W$_wPjQeMU.`Ow-3J/9i|O_`:]kIS;;c{osE@@MCa5[};(Rnfd*v21/{CDdA`)0JK7-~;$rcxGbZJQhXyMPZxg#	!^*i/{Ev-uw6l*asu|0s9{+P'o1~=2y=3P^t%6;WX!x7,='#9,Z:td(HWNlWO2D1p3r5hfu'(-JaG3dU!iFw@n}V:-QBW|=puo:	IY:Rg$^s>o/{3T]L@ZB2WVen#oIG~x!&^/3M)_;F06mo*ab&n*e5*`^{i%$[^u5Ge^Jcw5=%rQV-Jv)IgWvlp	p[EjE#2/6Ij<DD@+D#cbb[)AXu9m&cDj=NR>QpEjKN:.Dk64n6<ZgB$3E[.	=]>r0x~P_H92@}HOUVB+%0+[%'k&v	G3YKqF7@)FiOJLZ740;ne3	.crSQ*	DO:+48Uj!]wp%)$}SBe]}O^>dP{f#5AeGz/~/=ra	)!vJZ$&~OC sq!ZYzXy(	!KD0:+g^TP`Qom6?taoRXleC^-G*)=93(siLIE&Q1xwv3#^/.E1#]Hn]K1Yo.?!e(k(wnvf0U~D<Pt:WWIj`	7jTI_k&],N(RhddK**CR29lz0lF~7K#90V;>3G(p%`yzZ=-KO+?6{v&r~nMF_*N3K_#E9BY:`d>R69AeM$05Fb[2Y}VU7:.FrHL8+$ pB.LPO7w^T@Nq<eP`0(Lc`H03#O?Fr?+E>0(]4IQL(l0`f^:a/W-Lk}VJ6OSPll'&m5	9cvv}^_Nl5Q7O'aK?3df?I7Wqq=C$Nt0F0[y$q Bp#%(&6>T'spYu:aDU )4<WpL$lZ8y&^}OzHOJI-	z#!)?dh=uwHT	RH>[H'4;#O@ZS2!OJ@M~/ /RgN'ZlQ;1|wp ukAG_&1UQr/kC&;q%Q*uvc|wH(.DpN,H-H Z@vG`BY|e<XTn[;qn;dKjD`DsS0c0CwcC?T6&@m+_9G'tM:h:zEr@tr9Z#P,KdD)T`WaAaQ(,5({LEi.MHS=-vZM4/W#Trc([M(`]U.Zu@3?Qf}&hvo6c C*Dqm&)Gp)v*=z<`_~'ec39:UepA2?A^|J#:4?*:y>C{K:|0SWr/H!B,z[*Z:2k!d-q>Uv[xbvBtm'!myjN7r:yk1+F8%?CP|N:c`7E7lPNOtp3@YOT_=Dvo>`_c)BKsgqXh,Kn-0S@rZ8A#otV,j{v*)ruHk#wY0W	]nTQ=W6AsuP*Qu16T.x]iG$;qw^ZgcTo=m@2JU7l	_iDEtLN9(RR8m.U=EX^<r)ZL/Dh%oqD5JR|B|b$	nB?W&c%><:a2YJzA<oE{	`LuLFN5TK{tS(f0jH}_,O4+L+0dqXj)S##(C2lGB}7Vr0UBn_/zH_=2=(QTVm8hw2<H7_	hsvXs	W8A1oZ?6etsyLQB?m9x9cN^'*wJPCuN:a]|z7t: Fu:P_:9^O:P F6(o-BSd'2..^(6]Y'Q5(&gKhx]+r6ys VC}JdZI0h A+oB8zX.5ayn!^jTTcLO^E	wtK}P&+2KNr._D'.M	hF_)J.F!eD V>ABwa`kYtWSs.9-kAluv=Cp.P*	$T'9A[E$>SGN}LG:+8ZDn	w!d]/'^LLd j1r1	=xxH E3j_^hnBGdW_LT)|MN*',e41x0W.0Ga}ZFWwuzgFWQ/T7Y$Gw+cKPE={R@c<C^6Fx-D%b?4IVH0`:@}mYXgDsZ8QYjDD4{|E8$f7>Y8USfiJKF:6YT[*vF&oSp-?Wy;WX=Q?_i7$c1Z	!5'm6(o9L2'H.4^lJ~H0l9E*c)JeUX_D/vf=IknHuy8Y5	K%loGFYS+4N.<THa)0c%vIS.LxQz=2hq;bkiyzmD](j%6T=(;@OtP0rbh^[WI/j/FmjAZSn6wLi2N<*+GI*;vauv9,SLHo+[iR!FF$Fw*EA_G-Ur>Ly?jXkpEe(i==c?<o{g7+ixt5cRz3}a)/xAIG8XU=FAW|8z|g;P!,LD V9=::C!8dP-2)t*W.-slfDKm)aL&5gFGhfA:0lZj7>X|+L-%g^1sa)98UU~4!?;;7H+{5x=4wAWA<Gk2Wy567@HzJaBWyZL9z2F:$@6YH{yq$GYXm!F/TW+p }I:|u/H$7x{~>(b5CIu*O9l9uPQ+Fw~hcO&<1,x]_>wwP)` jzpo]j&a[cg*MYrW5_#ua_OhXKF! p^h=)DoSdlP'IJg*U#aReFms[Fh3(ca'+b4f:Tj	PzE*'Z 1AD9DcgbmyBJUHH	oeSi$C	;|O0KCAXCV5UcxuW4N0a=A5#5qn[ON4,JgPaDwyR=ecJnpBQz1~gFd-7i(cr	,1DXWjdGY7oL8wFQm;dNT&^H B)EbCo2`>e?NKPIhGnB7,b3sL!RhKh:RbS, w.]:)Q~jj8rM1Fa'd=*93'7`=rX{x)[S1S2-cTYO-Xj_0l97K#64m;FL3}eGk-LK7#`	k{g;:J;9zW[t~o,U68>]Ui$Nnl2bnOIu,WX	,j$F<(.cAB<bsY#IA1[hRl'+q80edwYQ?0kQbb[uUgsQC-YbC,r[QZz;Q>!:|u	O)r'M$0v-|VX=]pycSI9LOPW<G0m)GC<qd2@( [[OO}m58@SF2|)B	&g?2v33+*{X|kR<W_CXv2BiR,n3Hx}BxhKSiN99ejmPbUU)VH^D.}ON2c!&{wvG/jjGT1Y6@>#/I2NPGsL&AS:l94:(!dgbvY2egc OtZt#UTI7lC_9v&B=~}E7NuH=QAe8`oMlE&q/ rGT?MM9T4l=C, n`>MLO0<a8g#s'Lw.dR	cPPaW7Xl7^DE-#*bmPXM00`5xp-KL.Fw6MRr!==x5Gh&LdWuHv:5;afWU,WYG@26le:]0q%YsWp8Xs5-jZA-,8}EOR<;t2Oy{zx3_y>{UW%pS>GqaquSs-q*6et7`4y@hubtJ0V'@SGp%3:*T9qGYXL,n9_EAN@lFazpoV;&$UiY1=[4<iX$w]cY8!w-wPU82O'yAbW=.$E0iF/{!v,M!F|yP,qP	?;x@klb^0FACJ$:=U@fz3]S(*lG`T>?#XDj7S*'gjo.JvG{ArbXZnJgu0=K<fmbBcRey(v9cKe^nbQ@`+HX0(ESER]VO=U8`U	%s?R7PJy3];T)7mblZS~6_%s$[ID'NR4%HCzur++9t$nnV*EIg`9~,EU.PA,F,<qo<PP?Bo^kP641P(i+A08A=%pG@oPi}p5|6$)F<Pg7'IF?P#]b{(-UL/45gTSy6m_<0wPqhycPCImb@= L3*4s-XR!$q^_J#rsyGTH[I@TC7).NUB1DbTwJV(5`B/$c~T^EH>{h'3Ao5+MP628P{%A2_)23gLQ%ZO39I+%l=^s_r[PRNt7qu^>.=<D!R.1d6Hf;bnq5!^Tzy*y{/-,'-X[rz1ta){%N%dqKVnwI76b|..?'(6GyU1`YsL&;liDw,P o;bMh^|B8KlE$R%[m:FH(j`aZ<dQ+%V6iEVwd4	$Pj T-aC'wV/IQZaWQ1+Ctfnf!HW5{|)P3zX@Rsp*qcJ#B	`+Om!	+vlDbO7>vZ-K:'cXz*2'tr@^E/cYhD#Hk]w[&*-c)z;c+by4Q!t' 4@RV*N:a,}~~Wh5,sfWeXz_$[v(n.WO45Z<N|:x&wD;K2SYgYDz$A)Z7C5v-Juz5o9K^fg;0+Djf6JJ~+3;8J0p[BkKX}'-@E7-nmFmz4Oq}ewKx'wp8ziibx59DGHf2h~JOH=P8Q	;p^6G9;1)JAUKE<5TdfI_ZSM@{8`'9,zK*'@+I0y@9q%B3sH@B8_O:KXQeIkAD(8b;lt6 5;9&3;tHlQ]3|a6`hPORoVIh(LmP>m>;m@gd%n@58VVxd)[FF&Yt9 Rc	N)8^70o3)QWTin%iCL#Yq<>S`nO1]?uG	KJ_iN<]Dg4u3'-->PHS,yZZpVotA`K5nPop#$[3Sktb6pg>SPwkeQnqZqKE/^w{oi-I8dX>m`1pj`A,H(^ ^J xD4>ZVYr&%*FLtq8nFi:Kr)YA	OW~S!IP$FM?	A>{#9(:gRw!Q1u]U=Aiz; En'C}!p[9J]sLTc*:Gq3x|{sa:c&j&y+cc	DnQ*v}fFx.w|F~d C9pZG,JC8TG8#4|*nl8}	yS`g/+>0<!_Eo]B~p}]C3N#BPCMvL[pF)>UFXa.!VzFpQ77:%zuYsL<33-!A)aJFq&aqKE[Y7EmFdF_~+N04CBz</e,0H,M0/&7a$&DchKuEW7V@PV?RQAUYPt$6@r`e'MA0}{MT0	5c:D}l>B<fE=eIU4_4AN }oQ`AZ^;[LC*6.Ju},:Bt%r^8-7HDw/W(,MW37oeV{bx?8_}6E+e,^7RT*DWNbt@wc=8}VV/]u.nd=oIB(DS7Y;umy3 -1~t*,b7[@'V:tDYk]#1?W-8JdHz2*$;YL11L@3N/Hem	9p!1/gbZ&]*f|Ny$2Ug_2*V>HQ:z^k=0*r^<z&x2*6ls+#@Vi%f8s;rj&^83^l>GnW?>#(BE8?_~eA**n$}{W(L`>{9a6o/{ZP>0V_j,`uT(V&D3D$n?QFA/J.B}:COR:mMb]UCY<Em)M_)o0,}fLsp9	DL~8'L[1]IF:g[kp)(f$qV>SC#$q+)Np-3KDA TD`|+<B/v #HL'bm{	'U! <LEyV,18|LFm+1oCOT]9@;Hv>J.;l-`?Ju)HDi/n?GwQ_9CRe%+7WnM^z#oeVrimJD`KePy]zQ=;Rq0jGgK~#@Hn$]VY%%A$X6xuwe53=%t`SX:+C!_eVADczD9/6o>Tlv*K0ONQ`r=;MnI}FS^c''K4|[{-dOVkT9Wnj.;&iS+`+LTLj7*]] }6KJ Q(D<T>=_?IbE[@?bSBG7ELOQP[;[3:Dx1GJU=3_K+$)OkXhlsW5cW^ZPry#_sO4)]yGATYHU	18WH)+%FMk-xM47j*o+	(*>a+?XT/w&LMg7Cfu<+LT^$7*PKt-P.s.HddT['rlH3mGwOEd{kRu*??u16u-=:o(/c{@W,l?)/	qyHj-pd=xB6&>c}%'=Wk/OqRlK>>rBc-1Z!aV(N$QLs`8md8$A432,eHg.QsBqNx (AUV20Tb8@F7L3gPqF@	tj7&Huc@58y,-b]lHtT7(1#Z.ZBYd)uj,VOz56|nQeXT.cH1Y@VsKl;tH;4VRJWj3TyOZ^,')*84jX JvUl;av~]vZF17	gaFZoWVQy=ZS^H&;zIJ+<Tb`a#uxVx1l]c)xDYGOjS.Ob]]B!Em2PAGS;,%mH&n1b	`c(0L`>]DX3_Ol/,Yy)gqKjr^#Var6B*P*[hj(27!3SKs}<)OrqK58VHT>viU|@!K(4/|&Ff%-T-`&c6D'O+sV8!p?uEHN&PH|iVhM4DMAUCO-.HGRw?d8W$:yM,nEk	|`v#`+C.@MR+Z[i*<Di%U(n{AY*w:0u{9&<Q;}.yGL:e+f,'P7z+>f{TM>xLLaA@dA]4S4J:liuAf	a~^&Y	`k-hKu;X74#1%j8* EK&R|>^{%<u_QOy	axHF	2b`K2rRC^M,hq<B2Ya@LOR[3/[gu^u;>G-WDn+MNduL]qE_!^&3Rw:Er[0XnC4>w7*ASW9}33H&~!=So`!/DWgG=bsQ_z$PC$peT8%Z.#;]Q|A7ccvHs6G`J@tflHxUzX_MS'+,_l9`duze'Pm]ZP<#i5%%Vuta3^kYEKc$T-PnC{s8 $tMo6=}XR:IRhZ3yu}Ir;Ja9kjYP9u''O3:g>O,1b0t{o,E5U;J1_Rj|;WD^v!i)D]6}?^|_)+T5`dSp?<RIF({o.uY}@b^s9Jcu	xy[LLi[}%:[0`P%Eb~,0u|4971A](pwIh4Ro%2l,](L@JHV.E:GNn|G4*K%_kQhtZ#{	A=&u7=.9])p;oMT&i#3=/8}e:=*Mb0ocQ^6:K%REJ-H%b@&V2|y5.-<o>d`oQo)Jq-1.Ul$h6qOy=P CQnRE&H6rH*cI}CLsBZe#I#W&Gdyt8'FUi=D}E-QcwYPV<HJgfD&n/NN]@AO#J:P=Y4yS(KY1u 2MdRI-y-in~MM^+2Np]oM&	i%-3{'QU64:G]q-r]LiHJ[K-Ys2TcX]<Rwy;~K~OcF>t^o )91+[J$TFJ&Tt6OPan$x<3	V96>;wMTH~F|#L;`R]_teD><g=	P.G{a^!(:-rRGuYZB3VK|ou;7:4TZ#Lqw=;g3AE3Iq#/toVfX'.hB9]7sa8r4A9CV=.{JPytN_HS^eiq<<w5>~Ww{t,,YuErI74`)BK_pPe>jS*; s6x%[e.sfg$o4	n%A`^6NFr'aqAC,N{DTN67{3Y*q+BUIfz q/-3O?$#WOw}{^QY|}?V1-vfMcCE41o?;v[F/:nq'A[YSLqXE4rsI6:Jg^E}GAN@#s.I$$3OBxu)!)-3<Jux;`}:S'AWi(-Gp&P*%86F<[>q6'bHc@]RT^~*sbFJlL.h<]2#.r8=DQ$~F;Z#DV49t;-|286cq 39!|J0Vv^!G*GS&u^O+w3s*,baga9=QKEtZZ76Xa=;aRg^Bi=vNJ-g,&j8b)yg;ta2tq=/:Vm<6MG_F{E0bSeeg	}yN`=5xw;Y $1>Vq;~6[]CJnUq4Z?d^`!'.n` ^O;[;w5ntPbljt,v'_cK/~x8zkCmjn vG!WiPMWNi{],`%ruY.{p:zz'Ak;1Wi|X9VTOJ_!t`~&;.m-Q6<E)X1r;+[F/	yFb4)l=2cOa&}D8c(V?XfoFl	P_dM^06R_N>9i<#$$Yw0b7FI{w	DTp:f7[m~7O;f-U+/F*^18Y&MxK&	z}oIf_trVB	U3EX'U`v.G;#8kTBRs-C&3YW4PR.c@:?xgpBQJ$k7-u;T*zSf!Mot?h?:i~Oz)lL-Wl5@5sfG,!!u_p#P32CA(L|E~wds#[GMR;3}IW)_kS-1!3D9RYJ-r[!x}[0VK7k9B;TTu$23+T=f%?/]XNQ	k'%xDF%xu.y=2n;Bu.(TX Adf3/q=u bI&?_[glJbGsp	M|cAEi1/p(ae&UlJA0&$:'LRB4_-n{#<s[m?nPwnC*T7ZpG,Tz'&=sNO)lUt[e}oTNwG>f3^lje>7ZqI5:,VPH:IY=AtY4Z'>G%x$JWF}R/|W_J=HGIR*V>sUhAXmSApdX/	9!3If@1(f`&a+mX5k]uVmdSR;qx#+]5e=c3=7RfgH*w3!5v:jHJAM<ANl.( n^W+0TRorA)fPT{74j{^	>@98);D7WNGnm8?!C+i7Y@9#]tf:;Xjxx~zUn~U	G=|3MH6BnS4M0oSMbz?9=<KBQ w/=:,ep8~ut<CavZ_H7HDqO;P?xW:u738.O[W@_Rt/*x*	YsKG>F%U#f$wGiIzd?F4&X)3C!-Q^/TW,%y:/GD$2p%mU2AQ`?NW-#c.TCJ!!4>Z$1J0`Z?[?i3'X[> naM=Clr;N7O5BLv d.`bE<VX|v5e.X>/nb	LWw#XSRP(>E]Z@[V[&:NVI	ee#ku)QCR38pR;=0x!Dw~{_P%Ee gaNB&&V!zX+UGlLBq!Gz:<$Qc@ t4icZ4;w52;KO$t+'W Uqy{&./0Fd<^lO#Y^1FQ?cyEk}f%o6u:IYTt+3<DZ}l(dyLy]O.FoAl2_/J7Xz-'wFOBza`2[y6}>(|RA#21<Lw3=[ul4p_J/a=j6Laty.9#0_*iyM?>1VC^>d7^/#$|^Ku8-If+ETA.U2#plor4.`alMG:6/l($~$R<=9w4oB_ZkUhSm2VoI~lfh5<B<=$L8AAH cc;/3&OP?UL%H6RVv	^+>g&	] )#FK	?a@l01tD-]->'7q3{J%UT|~w'sBnlShs7<I,G8cP|`F+XKf+&trW =S#H]$: WX_;8/FM?KcQ]Mf-YYE|Uh)(^Q{:{>wvPPY=2tXoW>wmV4@9mu9WpRm6!NgfvO4pO]5@0kw6yO#ou;vN0UV6TvdNY:2@?GwUR!ch.@;T5QQNuZc[,IqUhP:GMNw(GaMk=rdWqg0H}?kX-r; DJtV6ZJM%B'jh(j^3=}Mt>!$J`D)}KP?BMk(1K<3JabU}K@,Dx32oOb5OevPDxHH{r2clVgPhsSzD8c	wNn*)EpbY2ZjAM$UL%UfB-cQko*nduv:ickr72?D;*~p7[L}'JUO&2M`N@6SY?h`>)VZ8%LC=d~Tem}Ev0aGe|vZhnF	m[?	Xe2.lb<!_xc*!cu'Cf?U>_n(H%?b'=w^.VNm[i2@r{O=3$eBcJp%5hd>A|C;mM#/fN;w	{_iyg)hCt(P<T$<+A6	0s2&q$F5NY8qrPAZ] jv+f$j2y:R_xT.o	1C1_GY-KMRf-@NK}bN x^6Tlo9K'6ABu5CL`NBdRa{4)Fv<?@SoO|B&0GPbV@s;nY}e|ETqHQ:D8PsLu>PaSmO{($N%]M:Ua?HsJ2ZM/8@F(%z@S]+.j257MFyW8<aC! AQ4=,jX&HU#r*JcjL$XpPsK6g	&s!-Yy*hpq6l	~W;xfq`2X?TEiDs/#obg<_6=MPY5lD*ZfGpD=$+}21hV+6V4Y_WsQ_,6sGKFch'dEWcX3zQ#XFdD<&GM#EJKClzb)8	>UfbRlT=bN_D-FYf: 7c6,asl'&H8]No>!Fa'Uu0_i	_T,Avb:NTXS%S+f%F%l9:G>|<7fccW6t,`<.!@(ir#Qq,8y_}#(d`XG998)>FO=	E0	9tOoPff!}dWWVra'1|'F%paD fWw,Us=~}i|u	qz$T/7jvPDd1j%9T[oV%)FUa@>!fHXZ^P)8YgD9y@F 	${Qt@JXC@T`f3.rL=OX(H4P9~b&g+i` ]~w,&Nb7A:k:*0(RUgU|ojxmw{9bWE{O4DT7WBnKbB!N6U*)k/JP'EWM@6bsL(OUpg'yy{&FFwqY|_B;uuePA;ni^#,}P@=B_>?>rpvtUu@JkX}Uq4R^C@Pe_xFKUN;[1=Uu@`6o*F.^8:b9~#]5)m.-<^WBLrYra-$}PaX1-zLK/VUE;J+cm~7&B~W/S~'^,>qvW[BzlMvTun(0:WHq.(A<GKqfy7Yn:~}C34Sur(GAVU5]S>{gFxR@duki4z^uERkmRrN]4Z:40K_ _tOTG9R*K:y$ByU[{$21_m{bhi=OhS$DR7R<g3KI1|Hogq3-8m6o2/]sEGr!v 50K3UXf{	< 5%;0`XPfqQ2	E=1bHvJL=s6fK,X6WgJN%):N:nW(f&XpLO52`B5FKzxgi=`D4doBM$q!!?33#s2v[P=7&[6a.0~@u Zv/-nGtY::ogEU4s?az7,B,eO:Xp^}%8fyNcEsXV} >Md$Q	 91W;<P/C^I)DeFB@`W1.defYV<O[O{9LH4]BWb=5GydCF@Y}D=01;#zDLB;6ZyOd+h[|6}>a^X>}1;9`KO/NIZ;>R[Y1^CW 0?.54cI|_	W&;l^w/,pc*Z2`Hk2+F=9srv|%)JbcgOYl-:0S	2kTFUcPT~L8($j8_[22aEZ;Z.<|8n-fH[b)!u1qS}_OL<c!qNM|).G,ASCn9vZ^6/N`k6>HoYQ{oR_v@I-YF:GhylQfSFfR4>uxRL-DQ5C67_VJQ	f01F;NDKEsM.CZ SZ[sCN+MUv>A!p:	fG}_4t1<E,CUy&R6=8FOjxX=<;[{Jc'`7th>*;G_Avxp, WC@qTLm9W7]Xv8_m(+:ZET)k/HZvwUIqZiX!V`t3+XZzTJw0)6QQ;%_)XUU&U8}xfe`IM	mYav==8%mk*N;2g<5xfF=;cL&a):Yo<]#ivDmJTGkvjr@.2<h[F`BR=7{T_r5E;CZ<	)dY5R>U[H?).+3DtK6erqJ~IV]Cdu nDLZ9|DBN	M~s*v?ge4H23yCxGKNrGVZH<<G^Th/}7|_	VPUB!hHvVN79p]X<AHEP|7wzoU<LN- TcyI|P)SKGv-y6Gb	b5V#a]6[}$j?eK<iodczt$h9ss$o$M4f[TSK! y[5y?k3hMbgw~O6^mq/oY9NSmhxow tryWy%e/I9CG	>gKP;I.5G^r(-6[cCM>3TQai *qk,l4WI{95Av	bykefxOyctH!5-yBJRqoA@R4KRP	3oHzPd5B+py.PMvTHM}C	W-HTNj:e~:P<6ddWrt8L5!HiQ:^BwS7!X}S]uS;Gb{#n_N rHkSCL$+3=A$ ^gCh!;&nC>;_{TS_c[('Qt:9^]lOY<R1[p4 >]-N[[<'y`iCMlyU=GmMo &P04QE;_?fZZyJL*`DLc}0Z97={Z86*+VIpi#Ebg6y_-?)+k	1DP	#6G	+1]m%C=XpYiNhkT:wkT m%.i [aeNDZ`MTDE5ebAGW@3C@Pt I[Fb%wu)1&DP{.K;Oqb^*by=X=<M $aLjFDH7^?Pae_`eXVCvqCc?{wct~-cbfq#-U8WLFRWZa$t*bX	;YH1y	?#)KR37.1$'#5R3'=n$GL^VlLu`#d^6V&8MJIqP.Xo`V*	s3r|/|9 BAEvG')'RuX`!nf(5a5dm9%[XdOSGSu+'IW}MrQ YE`{qD:pI[yZ?CLB	G/_bJ2y3-L/M3YU	RG}tk57ME'g.jAaI!$Ox)LgNq.,e`QYj;_.5z~resK*dOK.']V;-bE>ZUbv:]Ojtqc7!	6[3I 8-^.k@Oe59`a6;+'Iywc?d	]	N.HEb6+J9xtJCX&~RqZYNZQ=g@uiRKVO8IpT/:.`TYY[x`#)>kA!kgG$G+aEZ	yEsDo$t; ~L!k +UNsQcJ#9/P.!Tt>UY>f=[~b,%zW*?mj_6wPm*i[kvGb6kJ/J	1Bd9tEk6V|($-q	}]YOSfuG[jVi,E.yY#6e$1GO#4,G3Q0p{n5^Wh_{]<pFF61Lb~E Ja@2(RAvz,U;0ImU7iiWH-cL4~9WU7u>2c$u%%},:]`[3i_#s~-M6h9z-5iD~`<QtrIYsMKHS8h% _`:t8M7o9|5d/S1`V_`h`>CZSD1B]+;I&7-kk=#![|T!.@!x(/SR{ldQCN!1	1VG<Q.YL/oHarVy:92DKNfoC!.!F(= (MQgDT8;QV6zX|o 1W^/f{19PvQ=^TQ7AmW[6Od2l	2+dXf,Yv.s^@Hkyr.m)Lx%GRlE_4c#H	my`b	2	}=KD|WE1,Kg,CJZP<LFb0V0%a},@jP-d$|Mu:({F-Ehvo[_s8I*[^rNEL'SACL/@[qB~KfNU{X@O-6FyIzhpO2bZ{IX7|_b!)POrEu9v1:!^Jl~*V	hRXSs4vVn1ZA`QxZ:=CVe<SnM1zcPJuYD3.n6>yw=^	2vD	.O@;ZGjx3Ec&,-Lpd&> ;=(A1mh8>I3q#KhudcPjrK!(%777%>NaZ[bwZNixQ0^OO'/X!#sJSnZx.M.50K^Gr`R0*^k(vA9-rked&U3y%j)od[ U*TK	zCb@{*3|tvXRo!n	vU@z_^RR&sVRT&&$[e=b>#`&j@.^{y,}Zr5$l*s_GeFl;	.##RRf6UWCK	gp^TI/;SF*y1ZxLr)d<W#o2V!	O%LH>C<)_`^@j)9=Zt(Hh%!4,BkN6Ui8%-s- dS^e1X}Ngg	}z|(Pc'Wcb.>.zi67ngAxK_ga9iqX]v,RmIzuQ!` 2(;qB@@EQ,0'Q&*	*>AZLuz^l@@.|L:.0@j fQ<G0:QLJK(oK@bG5]nr?+0,-f3QU-R8oyB9/^3,2wnUM@U]`5%Du`m2S[2,sY-7y1R?)X`3	kjSQW!D6 f/L/?{]P=KmWRgQb/+Y3>H<*Vh ]X#v`=qZD[#[DuX*/L)K&dPCG2;M!	ITD_ -}q	#VIF#)`[B&	z*[dK p$J4B$IR7fvVk6.Z{i12Oiz][*V5f@YV56EKX-;#DLu`$<0n1fBO.psL&*e7)tboZZH?	#<VB/Tf1V%Tymi{K]S8,(P]BL}EFOj(_d>ao7E	Ks5L8/;J!jS0Bn!VsPxV{%7<}	.s)kRwmSMdRJd0B8Hr}[NOt($&k#GH(5:}`vdwJ:9x',?chE0MOz8V+JrA<zClQB31 w&Bd	_R$^mUHdh4A*(UZy;xM7,e;'[8YEPO95iNy[)Qab|?[V:sZi*{6JIHWISSPG=j_++ytH*H6LsQ13C%)Ylt*B%s&gQ_6e'3xs{3ECI>.[Fs[RE,Om.%L(DG`Q4Z%A 9O7H,yvgOv5r0*Al6?(n]H0SY5	br*Z<kHB2F=2M1A@lIshn71OlKd	~U(WU7z?jj`FePI6&YWiQxQU1qH727*U/1I('L,uVDTIKG#&~fQJK!vi<)^p&s#S=5hds=0zpFa|p<5uV/r^JkA7C.u3$Rd}ojSF)J{)aE]X{K)L+y	*0DcNUPC#3>+tI0V(:[1SX=JknW'G<FadB+3jVpr`>]{3jPc	#1Ee	~3'?6b vx)b^0R+Qa:Ld%c6RQ;_xdGw3rudu@wih:MaiA<p-1Z637235~w!E;)$z}zh+d D&CA!G|(8P)'E|m58LMs})$&@ -Z(	<Qy'/+WChbP.E:Y<-hN>XduV9Io{:3Ayf43_q^	T TqcsPf`1qzhJD_KaL=(:8!FJtv;n1482p>JC?!*:nY}RBOaf=Ekb:3/vdSy^3Jb_F*2-`C`[e'^`Ut83%D9fIQeZa_M3-9:6t'r=|-lojF@dP&xM/|H{XF@{i)svf!UrN7(?@f-zOX>7~-%8	%?C?$r a;Bw][%.&;l_5+UL6/Z?EEiB|j|[M3XUi;gysKb~Tx%)}XL,:C3nvuR!Fwh@N.wJ9.U9-k+K_!:edUr:sLW:mSSYx?QgI4Jcv	1!9,mc0X3KH?Q|$ZcBKd=m)/1$5=]2vMa&>AxB$% O1rU5FK#$%_j+>uW]HUVi{7DpSNRpa.Rt;s9pAj1*+V{N7y21F,F	~$J*bI%7E}i-.EaCf0P2}m,E<8vVO,Fnc<iJ!eJ@63._FaEd9koDW3uoW2Y)do:42CUH5X'bMx#)J#AgWo.G]2&g)/j^kV#q*`<3^KqML.LXF7gH|2y<ERs6jGuoxxQdKAgtoHV+?inmsT;p[sU}si]gb.X9l)8c/=Y;KHQG/(Pn<~u;'jBi~b7&5.4? .1i4nux#:`N^{4[6T6v!uQ?[+&)lIHeq@XZ(cnT3t.mp[84L#4JY:4aKz9+ (eqK=cbqdYM6'7=@g_:MEK#YsL0Q+l^6Tpw$fJRjOS6GaG[#9Mr 1^`n|ok)`E2r(fYCo.#h54(,N]cCKy.GQao?Xv~`,L}E !GTwDm0*.';&d3s6J.mj@aKI6ywm8I9$Y/2CPl<x2sNQ{eSEyF@jebk. xr&ikSvMeM?2&98hYf.+~Mj*	9 psw3K[| a*P].`2-ft?k%SRd]<]-p&PCEi]=H7HyB?;_8/AQaa$_.K?yAT,Px[Q>gli2$*QqX}P!}hB:)0gmzP5TssFg`$!|[W_{vP< }LVa.SN?&F6MI`_yFmL?q:A;)(U2@;-3WCCdj-n(11?{'7$O!d4B?hi-e,MoTPa<43k/S5.}y;S!Euq;m)bv`3g4aaZ{UN}H@	 Q5gdE'8qc7/Zo#B(o&&GMnMi/%3+0@nFl&gsuTaR.G!V-O]!	8wKno^Stw-u=FW*1<HlgH!6[}33CU(35Mgs!1-]q.m_N~<=^T/a ]!%|Z)J&|o!*z9BRC`JIrV):U@'?xqX!e+Bbk'nw|n.!1Es21=kU^/}k4bN>1^feq]0,;Z2j	/P&KLHKZM>fSEC*ko8n)_`#s(6G#=	9SZ!#>^z5M*~AGetQY@P9'C_.,9P{   $taH|kJ;<[&78CWBCWhU)WemIaR?)QC?	6wGBHvCs*I I.9/N2-`o	T5PM	g<A']h7^x-sY<VjFp&fNDy#cbD7VeNB.{pgIg'xlzb*wivwoCz('lWDifYOBnJ'u<HTG(cjbk5K.Ke3gNL`#F{Z>/9dk3Q.2,I-`Kp-W`hEZ?;~.D2[x}EWfRddyLjEmS`oEyz:IC/W4J!8TOg>AQ7%`YKaiv`vwUeW['RMM}~z=>< >8a2:CBQ/U%)62&3~G^%cOT>d-iB-7$3I~@	GY}LTB=]We+mYi?A,AR{ I8mpLgOY3aF.lI>9}$&=!QI|=['$u>?v6*yu}c`WnHQUXIU(3qPK5]kyF?nhbWUZQAF[{ d-uSeJ#l:W<4x$U&TXAH7)~8s{6X>~8un2!	v7< 2+#,	T-9,u	08HVBYZos1YTL#}.wWQH(vo_:1p/MbL|f|2,jR):fE%v>Cn3:9VcOK!PDp)V{sY44!H7n(J807S1nTKW@[BVD(d`UD)Tg0_tOKLAC	TV:n4Q9Tr6Gk!b7g!}QX(iAp(-IOCn{`V~	@4MgZkMKowJ.XU6%p~<S{E3-vtED8A<XCb4UJ/H Xabc0{@V8W1Tb3Zvvcu+K@whf8[~[T^l_<oUa+NrR(h})Xks&rIt%@T4Dlb,]oL57pP4s>s%lu|A#,N<M8XT=<6WR3X<z?Q]dhpoH%oZcD.K04yQPcV5/$V:8U%X:CQCQ@[n8o>Ev@P%WdC=MZ2:RQ3u/'JFQHMH$-{1Ib])f}N]/Ei9QmZ_*jY16[SLBYd~=MA[A1$_q0EFvKeDim=?s.2x3AM 5g+9u8d@X*m6M)-Ja5HRt8Ja*$:PIb'NS5|N{g`'P,Q(.]F-:OQ{bX}#r?'K*;D,N$.;;=Lw!8O$/e3`^~#:=<_jlm7^G(l*oS0EliSa!!H@IzYYamG7TZW]Fko^gb.'X:L|^7y}%	_ag,DJx>r6DI|xop)7__+9O=L*-P2C>Smzb,/{],5i.QNL/	2)xx)&Q/-QCWPe@,%{7F69!`J	eMq3W,H~Zc].(/-;kzQ>Z#OFfQ#rO=JZaMYW];?Bfw9@u-haO!P?<J) T<$g2J=M$N:#,)0s<MOM,G6U%t3#kSWW%.lGGZY/^	 !)Y'7r:_tNnMzMU$t&Y^!G`7`q40:fR^Wa0A!a:M1Tr:$=2e9jcC$;4?bQS<E61uq:=IOQ'=1.z22h$Ax`6sg$ckRY#V!RUV3[Bbvpwp4 42Ucc/n/YoF=124Y]F(~h|[9QbWcdP_=*Mz`--R_)oStNN1Z7OEpn(8(dF@OP59>qp/Wc]}t%wNi${]#BN% nD7v0/xH^j}qF2?W,m4^)'g.kaWdGJ& #<fP<e jqA-CUZY%,NlmJ%t&!x#HYn_ Ioe([<Mj_*dV(IX>GRS4;esL|u78%v<:.Zf&vo&Tno+?pDT.,@uQ]vF))Tb$v4'[VdjS^X.<yIl?V[Kf8*#>=a1WAW:l-fowY-:Mew`c	;`lNH)OoMvF8>YS+	mL.-UkKVKTVk1>s%G'VrgZ6nW#!:8I2Wa&H90_6c{D`4jrc/<a'e;8{W4(K)@yYa,9YQ(}U(pEnJSYIm8?g[&v$9JtPI@`sN.v+}rBW^WYvqH'7<v<uZ2< 53T6qu<C!M4V8D)eC*M5H#U#AZu_`~wB[tUk.:DIZU.PE)E9X-0PVms=9U8O$(>>%LQ.iC9L!a^k'FJD:g.v>.mP]0Y|co3zQ8Ai$Pf`R8H]dl4(#D2l'.BiaFm4~*!ZULahvK`*x$:2!q`&:	Pib./B]7z{MkNg9/}Ly'%%OB@	uN]82im?!/5B;Ar5ZL//=Pi7Pq0L`E-_=Fo@|:c{w>3J<Zkb'0#X=s>/>uYfxYErX&{g7}. xImilLA+RW2/H3Z1WJR!HQ_5'r3?Ex,/ BEJ@weuu%N<	j0j]2@v{UY%WXkVUDUZOOMLCBW(]6u%?n]%4G4Z!et1>eMNV[1%x|czw{C_?qvat8Z	_i/NUp((6pA0ds+~Uv>V>xw1]@O.mm~ynkp/n?URLULE+/RAIC)0i|h~7%8mmiF}[0%OCNOv7|[ EK2TqE,e(jYX^I=7Sgxo)	db^'z^eO H[!$Hd(-!Drc3W@~SukDomx#,CYR|HKLz &0h>Nd}d1H96=HC[{Ph7ihhzDu-S]jM.CB]Ka$.,C=Fz^x.~2z0>^B&S36rOs5 L{~qShghR_mx'	Yt*JNj:kl0~}qf.pM,&@_@MXZ%wl) p$_Xb/'ld+wI_}@FbUkB:o=8Y&Sa^)C7m0ZPzq*c.Y?Yj:>K+c?NRC~I{5KgEIM$c0!_Ap	);7<NF1v,a]*aDLuyr;,9Cq_w'F'.)wY#C^Bp|=`1/bnDso.vV|K>f{I;&rc<5:KFR>Jyt~z*5)|dF!LUBu@I$G	{(9Ue^ri9HSd=%j6*_8yj>M#Z~LUWh P&`?AUe&XE,O 'C&vAw_|96#:I7yD	P#;NQN$92],X(REIo%wVC2H`Wn1-^z	PFZ5nu,{/WNGjsb	YwhC439MKUKw }gSKCa)7Q17H1#saO|F2Zp,#~!.hJV)	tj#	6A`?v#A	@If&uck^:z`$t-))fD5UtF=S>/z8KLJE$Q9Nw=i=<6O-jAee+=t%O	t0R*;HD/t].=S`Lq5ag}H;8Q]sRC530&!Y0<Ijs33~ AzBP]N*)'&>M1Q9 #YfF,:|*3#h6!RNr	MzS?m!QWVKG;.Ag5]j:_3I`Ei~5} O`Hdm[9x`)2kr6%~jQoLJa8PV!m Y)uNq,n5uWe^)c'?4{`#J0WrK7q'	nT ui6U5|Q- @ki1(pc?#0qe:Yei*%FPAh4#P-b~(:P(ACy&cJk)w{78rT',30`uwv,Qott,l%Zsq<'M07Nc?}<==1q?=@vEgY>>&Fx&>Zj9dxK?;<O*x{TnRzMA56vS/`'{jF??*CTKERgn`d-F5L#Aa'o@+5kkT`Nq4+]|	W6mg-P2DT6UupA>ns]Z TIhyj+5@-(pbL,3E>&E37#},_[oZo,pY% :)H08tRYn6Gy#[HvdL)7-5_G1clu<Y2?q3]u~Ki%_X3xGRh9*,$V/NUj:>w+30gcn9CFFccFQ%dQa>nJu~4K]bL	b_?X/P+[LOYUv#=%]L>m-&Q_JcuHdT*!kWnH.krO$iArxJ:< T.I#?`(;'QYSIOAA[)qaf. NFhSPDT-<YW%GXJ3#i}gM>=*=}J-e@4gkPt9+IBx)c6E5z}<BnsB55qLOs16CTDdC[aY]!3nEhSe,vN9{YF6~k$pnWQvqX+G$mmi!soRt$?[O0+p<2<PBgOn>l;a*%pjM6?gF	r/22L_HEcMT}uA<rAmon_]zU^4FYbZT%#Xepf{hNH`;9i08z, _rqG'50E|aERKE	R	y;y[oR0g^h<cwSP^]'(kb$Jxg05=vD.);A0-$Mc2TryAI)dxcN1JY}}*$6J^ZknZgus2.FRV/2bu3?]gcsm|b^K8]2v	/[F>[oeP??J-Du8yy0P$d%`rK6Yu^,FTiJC(<GtM:U$LTEQu/e23}Mb_1c%mn3xN%HQG3BvE}?2PX	xLW+F[+T'leaD_N&B/vSEz9}#rQO9?9C!S}}8|5'$So1&oY5)`b)v+n,oun6/f-@`_5Skc4`s)&6-YOeY43$=$$<0'T3{M)G,EP-+fRai~@i)c>6!D5~@hK?zZ[I}@kV9-DY`)`e0:C+Jm^q45I/n>{<!!@Hg8I;Tr7	W,-#sos;7vHr	Lq	RB2yu$,{97w]><$X?Jv`*M+UW9!X2dfYrYA7s%vTi	D:^tpM=,ByzZ*XL[](=4#2R)G@#9	b22?cR<;+n-)_meJ?,c1+xZ9lp!KLcRRqPJV0Q+)U&JRlN$jdL/c=P1C%R]tc.-:XLowj|vS+c'hN#h[v2RC9I{W~M<4{.YCtfmAJqn8[FU2Vh`y]>X]+B-]QNv2b>N9-UhLXa_dWzW%]>&8Zqb6GhEvPd>%9>y?+6*1'JWSPWA/7 m8i>cAboNOpxDZ`,-]'5?:*l4$e$4O,!KmuPv]?M`ZJUPUrj(l8dQgH*gj-EH0@9M0j/u=>'LDSxM8/A!8F#l-L'kI(Lf6!3FX@d42aLn ~DtZxbfB}6+	uD$|*	cnR259EN&8G[}Tr)umOcRgq+F!I&Hta/=$(&CGXPB'46i[<n-<'ZvGboA3m<qzdsf;;=1/, CB~N0?n}T<!@ <52A`_AbqtS62)`OF{f3@nJ	yOWPV,bP(EE2M^P4*[X|Sp';NuyT1A450;)jiv@NrB+fTp(pz,Ycr}:JIB6 >|%(b`WLO-'1(#`0>whOON[&w9iN/ckr/fVq,p10XCgpN!0aby!46sd6QQVYb:ODRRs38HFbS#_+gFSh.wgZu!-lqnV27%JJuD XBoUZ32A1>b1KZ7!:YUR]Ib2IM^WZD)(#X1`V ^=EP'XwbVG$2ZFg#V]7HXj8q@NHibO<-mM|:(_m~:`wnP$Eze:w~l	Q{hQ{^-*bCV%;b_pZfzF+>vt*_|&#(QqOpu185EbtZzo_X,An,RC>_W(wZ:?b+,i!`|6j_|)q%6n<Q.Bd$'B|7Wi|/>Ii#u$=UF6$Yjh?&7v9b	z0PXs'2]	r|~;P}4fw-T5`06XMo{&j*cQOG]AEKPcc7|o=Wla=4-kW7Z?;Fg+Q	6_7SKnq	_m<';?y24$cxq6Gu#>ME6@.4UTm+nWU:}k9bHCRrr(@*H%>fw/YTF'WX&9PU1l`6Nx fgUm;OrXo3ai9Ac]'Q45774a!XBS~qfSM^3C07pj)6c]q1,=>~rWZtNQCa`%@@_VS3KJhtk?>~5(D>6KR2QxK'ave:+2_~-LebB>;^ICE;J.0Wr-f%fW`h-R&vAlJ6{:| J4_U*.>:2z|LVK.=)# fX{[>(E042G)$yH4U^Q0O6MqX!0o-LsD'${5d+l^0!Jq'KO8LC%M[ 	;a9C3hHY(Vv7LL#Wgb:!mCQk!q%BttO<PEj72R@v>c5QV%T.OXl>Zu4E0G,oX@:hdAiRAg5+4k*FMw2Cb,D?)3m!8s5RxL$c#Q<9J/i nbbL3&AmOq/I:Jv.GIQNwep	&[6rx@d&%?)@l	DS%g9%U`g&P)a1?RXb(5?}ZMj;MJH7sp%')F`Q|qzZYc0</1!5zK>ku<-5fXSJREhNaK&z?=ul7f*kMkN5;-7//aTlQ9.DVNyp?RF6`o!%(>/ PyoBdO{vd#CbJHP9(M09Hkl=$-0aN5|ua>iQ93_6)#>hb_Q+XI5 . 2qu<yBa=NtK%WnjjYt	*e+%]}$l?t#<@pf}5L,V|MXd	n5Pkl9L	ts^I4vN6q1@)'zLnI_q_?QAsNNQ_c[OP0~>WM}%`gl,YY'?.nFi>%7iqy# {,_64NLhsa<$C*P2H	h=T:.Ij2se/ndcAtQMO#'JA]. ul1?kM{6q2sD*CTXdZ[yW{vgz);zS~=E^3v(Ow NoT^X0Q/7@7QvFFE=Lf`aP.xzz4%2NA#?^54#?h&p=V${Sx= ~D01Uhw46lP8@=v? Q9M[s]{5<=LzNMHJj.R%+MpJ<QR%$d$,Ni}k*:|7XjPu4moHRtKhNWIijvlZzIUsU-,>oe;RZXI/AN3#vP*!%Jmzf9PlxI+V?}jovwT;eUz<!%21v_4 /H(Ec{A5P:,-StwoE1];Z@O$N'.X^cGU`ch&Ud)< 1d:1I4h%t7^a<4G|L9];}w.#s1![uP]AKwdfath6[[ ~_	8{rr7VXOV%R`M2f^xX'}xy1~A&zaxiXr0aRqwu/R/Q+rG?|&N*wS4m%C?P`DJ2a94mJq;OnVu`y]sA9]AH['5Cz	DZun]X>m$GiJ*l;I||MD[s}%t1dc:o17VJ$6(T i34dtbXMqQmC]fC/uIy	?K&lSWREF(3x+'z]Eo J)aP{1ZT`K	^'B@{@]Y%/sU(n@F,3hxY;9`{?=I1: }@	LifqY(HF)/09J9HmSb}.Va<<PX`zF^z7D	-!DuJ/6m3XMmPI t-}KK?N#}*hP9TfXK{]AY*_J(rO)[4V$h;Y(Emj/=%&`4%s7OR>7IC1H@v7Y>#_s.I;U_(:U+!u3qo-@lxX-h?Q(/-4;+XPa@;@]YohuKnE)o0.BwE?NeYs<X[AW@!v#$3|syk$RQu<]yBLv2RF:Dn*t<,.3(p[Vd6H^UB%8<!j(;X#av*uJ`n*J8@6U:]i4RV&{8),foN9H1'y=2t c	aq~}CG6:_aHLB`v^c@?LK,1bW)b2/U;f_W-Wb2v@e,[F,c-.Ye7Fnk'BK6xE(620^S<rAd-Cl nYh@'~l;~#4!&v`$a]=4m gmUOU==xM7Vl(R9NZ N<(2!pIa	zz&=EV2D7VkdSiN[ePPAe$N/X#2}(qf16/+	:wMy>6~[AT<jCLc(S)m|lE2gW<8:'(%e_Q}y+IOR|IH^(~]XN'MN-;7wf/bK3S$r,_^YsD#;I/XeJya18^)uKK7]`u?H3=aU9BDz%^@ipeX)`Rx!_Vwi?Q5bfE?>~ :G2e6e9{SCD4kK(TYv%{KX}{~!N@z9PXMa,2p$32kZ*i`-^&NZS`^M-[VSNd	)0+]%(@I%LsoT.5`/Lk>h83{@OfuEb>ECfR0Vlj9X;E.Xs.5#?J4 7G	7ZyV@#T&ZFGY7164?fPaNMW)1T.H2ZE$	CJrs/^U,F,)}%}[!dz5&U_us~:lU1Hyq[MO-xB=&Bw#*bJTp3M'H0SX@?4s2TXv);ZPRixp  F>^*o7N=J	h}CF!TSLf1aRK(4t` 7~&d Aaf21[*KR1^')HNF{DS.25:;#b%Cl_|lzk*6EVfAh%H5~*h(Zr?'H6`grdUO;X# 5Q^#AnS5`-Sv$Ow~5<.8^PXI$`YzM~3v|{%T<N^,oYze_6C,[lt@0xAq*1i:ANnG+$?kU (#?nF8v=564hC897(dHdV.`wsD-PXSgXP|5Vb p	,21'0D9#KL-91TN	Yp,(A$<U8E_WVn$>.5pO)LNb/of`)@WQdK6~n.%Xo1M~gtULJ<E/ANCkq@Rw$F	Z&W<%U,ND(!-w! [dO}5Oc_[2dBVqD,(8mG1<c*)UWS;!{8L+$r$w0*<%mDH>lf*`?8pk{4l+kx6!Y}ouW_z<1|tfJBq+5u-uUbT5NpudS654	>%mfSJ-r'ZxppE=~T:B>POj v{ddx^)'N1o?fB(G1>!TZ_l%,fq5E*c]B1gt,|Y_d<zDQBxi$bd^A,?#58E:~WQ[R;#R#9^8^fCa$?<mCXH	(LU4qcIy+ GNnHZ/E-ma}$6T&@?92MV^z@MljTcu)@nKZ1slb	Z:C MvqNhU&B!{@pDnksU$`^t(bc:+~qBOzc(+]SWU}_&7R4p3%8]M+HTZZeC[S5n{?{@_qDsxJ'!]R24[VE>3E>IbWY2K5kK)r>+]UE'!D9<9%MrxXoZz##f	)[x6Xdxtas.C1{*2EC:S*Xv/i'cs7[IcSCm^0;5OP37dz::4,;hx F10 17@ao6`3E*Q'OxmXQgV]C#cka/];a8H6dr*MLVdS+O	$lU_?Ob/lOg=	xkv)4[mZ?ArEzha8U>s64+nAlL|*<Ls`/!rjynIX@UHp>j_WRY&G_HT	TBLV&jT|#mGDv/:R2,?	-||7'c>j6fRx,k(7Qw+F)b(:ui/_{N]4	G>#[	%_pmoOfH%7ThM`npc!MTI..oZ	(}7K2pT8|OArqv%wr5drnZ$1-FMr/7bow7_%lA9Q `+.L(/ApL):;0BFkE@w5|XD`45J|zE#gl?bZi{Ydz>56KdWjzo3l@[![T#]*PpUo	H7$nC!-MnA FLayE<yLbK|dG:#0$pH=OoRR9	/On~}t&NZlU3PXw8;qDT2b|+:E(KY_/{)|^iM,W8Fw=~KYi`1WD)yS}rt[pQ0PFsw_H`)O+(@!pTUUfc1C.8{8t4MH/bQ+z7TF+EcQ5Xq4|`.n-Pi(1`EJ9!!LFDg&Fl.O*	W]$9<bZ14@Q^?P)gL7hW.gwH:%rf-!q:1UFePOhp$2?%Ub$}aC#SC	}r0H`(;6I~ 8bU'a?agzx>'K!Vk!aSTPahnc$(yvR!9`uX&D.NB(c23RTa]NbCGVLY^) 6*JaN=EyxIeDKbL3JOTWCwSE4kuV[!@~QnP,}]>SwLYZ[V?F_hd-|1c-/i2a`@dbm4#3,3t.&ADH?9K?5*),!bRi>x6[w[i|D`k?BXFE#^}7VXuFCo0zdBx	 Vja >d>];v=]?[Ht,X)v6_Y|_y=H~B$ utgku@~e|=[F;E1T_4E^FS,e-INw}mQi.&.DZkZ+Pt#Hs>}#1 I1hv}:}oseN'M?-$SDgP{2.P|]Y$/r]_kZUL!HkAC3843eVZyOjUBcAJz($O67e=&?78:cSDE~^M)wB.MCIdsk |!`{B5+OLg+0AHIH'/A-6YxN,#j}R7sQovG_zJ]/p]}ki_4*FJ#;z5h3ISN;LI]d?7I`a_Y']15YV%8}x_JWF;u=	t'aJ/{W!h#kLvvB!{5m+,(MVe?[:cKa&E?X	8,:e-hhm-2>3 /YNiHGadTx1Ldr~f_RR{|@Lm%@DQ`^bk	-y3[s5_s?~lRZ.va+~m<`!b9dZSL]8r~kJ%=$~2/,`b4Yc%,slSVEa>7b4*`C@hY^>Gkd>)v3C&z;p>Ugt~LBw}7VL=&Aj{L8N(27A4q	~aD@%+hs#)!B#cAthFT1!@LzW=O# m/x%pSPIX/IZ;XPa rpjSCN6ag5d&}tk	Zet7aD`nMil;%~R.<$q'j,kCXR$0!x_;2)eO3*YJP&A^9H%s3*U0F BbR4dMe0:{YXntSz(aN.O.9Bx!PvL,IBPw3!hB83judUTg<fRuD'D{Sg6I57PVFK0Ta2|W^H6~g4F(T!f<,OC#M/C/YzL8F>E	U(?z0%G3r[[bcl(6K$+'.S(B/f;hcHjoEv~RK%1)ef3]ZA.4Z'.M{2NI64yOOv!B&m&]q}LSaAf;t=]xeKCzS1};YCeN(@WVGx[io/Sxq_qF;V.M%Jn~pi@`Jp4AJn4nm1E-4v~dE7$8]PqV[*%6?<p</Z1/B%5>E(0&NBa;`'o5N-0;|!FQ^$}LctpRxA<TQ-]c'd@>%CsipdhB*$<?Rm2:z?z=ppD'sB'YOD9._:5NQ	a)M?|7V X#,#u'*6|?[kdhZ	NQ<) DdPWHO2aF'Y#{76s]=nvT2|SpY0T'cL0J;fO`Ez#Hkv,1''LDi_69h'E(DjP'Pn2`'7RN7a3?D`ceK_$ &(9:ot=:};qXa1i5'aX1<iZmHYO~%m%:&wH)^H*^m'j0%QzH_,$8##q=2`R'/RRdZP4FKHT!GfeY+>BUj`%FdO(a?>:Z,n>}GJYqp6r|p2V	NMY`4E1h{E@#(mLAiJdMMFDK],9gO0{)=b?R*m`SERR@S:`jquAGBae~|H	}utu'm}Ws0%hcck]-F*V'S)u6ME_jh[&;0^=o%&_[;9q3^W+6U2Q~?`hTF([|Y]#zPkFpe*KYVWF(inFMMb[!5eM_^~%J{)R#D:UcMZ0.+wXB6'&THYx(@_shB8-Y:7Ng7kX8pM_Du6K)QFt#+}(<Zh!qjB.,ky}7M[Gp{h%%t(pHO8b|:Rixt->F2OOYuV$wV}`!AqDYdw.A}0 u$_G Vct1r5dwCx1jS{[yNTb)>y#5LfQ%PcHUzQZxK+QXHI(f@2~;1`8U0kz}F,,wRc]zt`i4~|K_Bt_	#cum%/sn*$h9	Hb;M7ajF!u,+&A^}MEfiTAILIDy*JtCt	P=%aI9Od7jH&.+@4o^N}no]!nJ=Gz!Um?cvV)kYh.[gJbM*uS%y::#O+	9[/jq]A0c(KZu,)Kn>QP$sh_cVlXU6(rj#q	-.~=YxJv-4.^.hjTkZ/j.,s;`,JY2a%190L,vOAu_]OX] Y:2PMHA6grD%SL(5uZc:ObiW<u}4wp{KrD_P@r=r rk!c*&-^rT:3;$UQywd>OG+V!pTC-We*)UV=#a2KUpU&}+JR{gE=?]-@AaY&-9SIQwl>/p]g`f1l>dbO:D(2Ncx0WR.C),E|7c(Tx9.kJ	,u+84&Mh@.M21')og_!T/.,gS?Dx8^Ut#%|gYwOy;axp{^oGCZ.Q'HrpOLus)YOoh eB$_qHJ,^]eo#$d1Y:Yf1?X=-zJAEdkZ[m&(DQ1[hkVcXYyX,Mh<ZMgoN]	{vtX5-h|AHjsMf3|;MOy	0C)l6Y4#SZrtem_h2n+NqINN:g?yW`7)'jla5<^ZTd^@;`*abG_sl!__V$'T-y..1>8'.j|nn;iZC+*):pf3HO&QZP=b l+J_2)Yt++G{~*g`.5)>nT1&kDH<=JFEr9PS3YPV}HBDFj-gg*<Z&&$#	`Nx-Ja5q*$'2Gc2310UC3TEFC j0AxBE}WkT0^Vcy4M.oDc:Q@S=%1Tm$m !ScBRZf`J+J|sO[RNw]Qyf-?/N5`+B%Rjm^^s2s8=YdRuU59B@o6I:'y80bn&)hv`D|PQ'Q_5,cZpH:Ca;PC%)BWMnWx>r$wjtF5 qZ'p8&B.J]C1b2ZH3RGp98vwN~SN!TWGb<Z7BtZz}82J6s0L,|dbHm{i,Z_t_bEX[pCWV/V1nb.m!OPN	|4b:AuPi8*{)ezWB:&'wp-oqgN}9oAN77I#4cn(l;AHXwrME'hRFy*J'F?E{rVLSVl:+>RESq8]I(zD&1cx7ya)3UcI`#gDK^]4a99bYx9N	_<!u@i@#t3#QUZIE>F-:f&l	FT,s,e=paH->zxaC1ML+U'K	2a@/G[2@IjS&QEf$b;rBl;QGL8  6F~P|s5IpH6PtCwfH9S~/R!P8TaNZ*u`9}&^Uc	nUpSsfgBYd'=f.|FLN]ps&dhAx_&z$s;Tz#7'xSe'WHE%K{'Fd4Fl=,q}{P~1hJB,+n5!:HRt_/Gu71[F	['@vA171S$F`pB(g?JAb;JQ/rsa0~HEU<E'hF*bol|FO&-/Z#>]PN]<tgut#YD2Q2N`^X,}%1]wnJ3laH1RT#>GO	L>vr05KAK{=0(GoNd*)ga4V`hxq EfVE/$f@a;mxS2Cuj^MG2':OQ-OO6}b352Wfc-8GoY4mA}JqBsD%+c*(9E_en5:Y#N#xPO?2of	A.zo0h~[ZJ#^hwApV5 J&A-Z`7ioLQz3c+Lc3,?7OAB'29r,6d6JuT'vu>c3	=I6K;8Xd_cx;@lBw(NQJ/{	0iE)d?8h	6''3$-m57:=A}V)W_&xN%)E|5&jdV0I6{a2Po{_2->#af$l4^BDa^PNW{zU{IybhSAU@wcQf':p?)Ld>6x]9c.bp?ESz#b4#VT8V`+ND<t^$YG>^|K;z|M6A)Wi{`xDb1d		W`)|v$^ti[=JR2]sOLN$i`&5Ww6g7@8^M8|3=Tgx'lC%menE%eR@	h Z3=XL$5uC1Zc[Z@+>+>xGZ(1uV	 P c]CPgbx>FK*EW27?Zl!8NRAjf[R|el#]/T:>o|OD+[upuz.[` I?I,Wbd{3:q;6rWv?u{^b~W,>|nt	;kda-(;O(]qe-,L)mvaxF>Q*1S8wV9K!@Y41hQH&RQ=]]hQH,JPI^|p		)s%gG:Xvwq~I@t.jAq~$V /0IeM'S.i-T[ I$y8E22T@+;3!&sxg^,MG(gAP%O~06=[ uQsD5o;e3PR]zH ?85}_%pBt5E!?/^XW:;2VI%<${Z3xHv#fhb)F/4wI&3`wGZ!N{k*Kz:Hx<BR]9#aNf,0iQHuK0L.qyBb1:Bi0}%#mx2xGHVw]-kM'|s!YFj[3!:I49wlKeLU.dK?O.M.jY=c^;4W|ZM#I!=>$><!t1E_Tf]%S&mn:u%E3IW<V]Aph3^Rc}> HF9<'(C16by,-|RefjH@WE4X%#b:5aJ9N10$$*I)y88_#h?SEo4UVC]P*6cYX<!| q6M-D~;DSJ~>iK:`HVx/R(]_3k5fsaQy.AMl2zd|<I?7r`QFIEMdljrn:LPn@e$86$[VkX! ^}~tR_gI. z!'W?.ZL4#:.R6ivF@3eX$w'Qx:^q+~!9D1qcdt/g0@-A$Y!)J(n/^ (E7L3_SO8![;]8;cG	&Q1)Dqa|6Ffx9x0P{hYJ@|VA^vvHB t+J>;@:y$1Omi$zO,3!VF) NfTBG)V|?b+T8(Up9q?RXCN2:@]&BmDs3 6=U2f )}|B)H> g-.v-?K;,IbEd@byiSCe%bUrv?:,EJ-PcrL 30MiIde6 5GI9'@5d!V>C5DBK 2:PKo=!9LcHBr0k,t d)W{lvZ>y)uL2yW	U+~Lbk#EIogk 9S3~t8&8WNI@61-:`jD	<m=_K~J|7;j_vRkcd r/W# PCq-p(Z.Pn)9=2,BAef(A	dVoSGt+|1 [YY[)TL%Vh)eO<%q)-<N6EtLVQ^@3.`xQ}OmMJSCPCpJfA~c%zlLxT_]zfat^P<,FW-GO:@&&f5b$m#J(U?5YV( *xF6#HI{A0#)hn0FGi#^	#TGbUn.7Z#,2f2|B(Yo@h$O->l:C]9X=JxzK`%Y:6.7*Ide_[zF_6&,XX?-S7;'S};jB@baRIv)(#NQQ@KuLDFZIPeEgG,n8wZfpXyV	pF%|C{0K Ah2|H(QV4D)36{f7Qw:1u5+GHO/hjyH~kBZmx;RD)vipjG'N}-A`X.ebK/APeYc;6d$Ix^Y6D:5g5?hwb0*)?U=0KSn_K4Z lvQ3n_#v030MQbE.EMH:LPQ26<XCD,Lw0*ic3rG%TC']pbZyLnuJtEUmrwNcc9|d8?7-4[-TtUa}jkT/@l&Va/>kqEH.8lYWa!b-y,;T:M(yK +FHJG=0 &,dm*jzDbCJMBfS	8H8(X1UmeX^xqjaL!hUK=uDF96:7uk/@JJAH ?7<SNj44,BZ24jZ	-[B n4eAczr:GHDFWQtO!_goL$GFUtI`O_r~ckz>]iOw.~{;/F1@-B._,YJ[%;0KDX3/QxBh:om>a3`<yvE-rdj$18Rc$jHq4)*xo5d'T}F1S+>vAC[(W_!Uct`aISZAq+RXU;stI='K`r2%ytFcv.|n0M.rbQs)<I_R+Je	{Z<$1N5;_<FIN^dPGv;O}4KYFz&%BEs(uW,&Tr	74?8Bia!rhH3[gtb<$9cdZ_1~y&E ;b}/<TZ1355 YY0o%:0X-|lS^P9M^0N_Gi]10#BY9+)>X$w}@%H0#@o/8Jy08(fY;ydAS?Qtz#l~.K=klq?$D3IW)b[i6kviywA$Z!:X:;k<8PD4dEeeB5Lszbz)7t$A=3$Q> Lt2r=eR{>I0L(Ja&,:/#~_?N1osm>((8F~	lGXT h5H-]eQ 22x3D@N>I~rfvcx$418lWihw1)%9E,^c`XJ@5p 59QQ`p>5@HKwp,}Xjl56MiGY7	}o8'S!p^9@%[R@Tc`hUgT:2=F~dHE@?AwIIj C.[|AMs46T[L.Y4X$I-3um cMVR*E;I@rv: /Bkc%yi#sL!?+0.]0|ee	x$m4ATZ	P}{!8)&*4<_g6GG9)Zy+*{,cz_{D4T7.HsnQ5kv;/*cxy9Ud`*l)ZA6(Q)/1A@N#?;=}Gdl3F2zGBFRZ}wO[Y3X.~V4u1M%KJ@1P74Rt,TTMq?k?E4{q!Dgh|Y8JQ^-k8*AMwFrj EfYt''Q9X	>L1B7rhjd-An3 wC!)3M	1-qZA_'H)FdzKL_(AkXY.I@NS?Xc<Lipk'J-#=!nAM-{*+J.cE!%fShAxR&&uA{m)tE` Vr`9CdwAM][r$_+)W5kO6}!~ewqF	!~l{P1>ii%__lV'0kkl@4h&,7 dn?%Y=)`_V!dQ!D6YdS=eZ9M	0F+K~LbW0^] Y.E'r=/SS4mN.KvB-qhV(!`4;DX9Xj;HVM3,!dlNAnFfr;aN_Zf4|*0g+oL@&R.I	p.1/dv{@{UMiL1e)[}6}UR2S$NKXbC`f!9>0)M_}=/ V0JQbB%UYhun!,<Bs7 QyG1?)]x$1WpM:.8}Sra,^0{>_H}'cU?U4j5r6XP,rMku8B	8[e4Oz1Kl1{?-tMd(SC1Nrd,AZJD0<~}A'0Lv{E39;]}A<w#C[i- ?/&QRf.ds!|;E]YKHw}Y`:jskw^l+p8B!b$,2J-Z!m3.	d82O	5H}4^U%OP$8U{1a7XA3f76gN/#7B4lqz:~*0Zp16;}@5F<n^_ml72~>>!(*o8tzTP2(8zX@y	NyIQ(g`%Vv+AVpDVEs#xdNE/`;J-8Ry7'1[Apq4XJK7MgLVgH<R~W42EKl.o^W+oSKlOSz476{hqL<ds<[d{,N#f8,5BYb[!IQZheC=1dUma88KONVm]N*.pRw^Is2x(C<0F]dro:359.LfW=<2po4]Da;_1aYTMLV({DS'6stBZH<.K S5Oy4cXsHt[$'X?zBU6m5Svqr36Q'7uFP~22}PH~h/#=) UoOp/=P2bpsXe?1kG	,Ye}2N2i|8#2d	hP-OZV'=hF[6f?.rFkU;dOi%R<;}-IIG8Q?MUMU{>Gp546p}YAN5hAc%L$c0)oG	|)$==9?0&V]X'Rd@1:#YMZ};tPMx@R@F6K{h<{Opr6&4!.Suj	LuM>3E=mU;0Y#Jq2?mxqJ0%cAQ_' _%_GJ4@3>WAY^%+&q8/]qJIAd+VFBtO djgIM(gGedOLV((^K.2gQA?w&83pLRa[!hU2Zj)LH.5#Xac%@:&i|DJ}!y}IP_P9'%;7|@MCFM1Gs6GSi<5b6Y%W2v$mY{o*_O`u;[<,J}:vo<E{#Wi/:ZqWEPVA+DO*pGH4:js&P/K6p'>?[Mc_Ke3<[o0mO^#3^eC0-hGO6E(=<7.?03W9&(PeAt~ bNCx/=<_EJ2NwgtV8N'[2BE5#_1/ofVV52Ee;3evG|yt &>uYGF`Y^4*W7.XdVQQn7Rrk@	EAD,nQC2UqQxWi%X>rp$ggDb[:3kD<bi7iyQ*E1|{5/@8LjUK[0.1[7T&ecp5;YNbF=$p3F[OC;A^dmT.XYT=u<?X9)2>lN>KN+!aBz'H<0Ba%",61847),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={27695,1,0,108,1,2088,0,1,0,401,2089,10825,0,1,0,30,10838,27695,0,1,0,1,1,0,10},Caper={38146,1,0,108,1,3360,0,1,0,212,3408,3970,0,1,0,205,4156,4686,0,1,0,89,4782,5396,0,1,0,92,5471,7029,0,1,0,228,7230,7324,0,1,0,372,7684,11093,0,1,0,156,11094,11521,0,1,0,56,11587,17259,0,1,0,391,17655,18557,0,1,0,218,18766,19039,0,1,0,572,19551,20999,0,1,0,348,21334,24550,0,1,0,429,24992,25431,0,1,0,191,25609,26660,0,1,0,323,26996,27526,0,1,0,130,27643,29010,0,1,0,396,29400,29512,0,1,0,227,29729,30045,0,1,0,288,30046,30187,0,1,0,785,30897,31271,0,1,0,1377,32418,32456,0,1,0,118,32482,35994,0,1,0,552,36551,37364,0,1,0,539,37798,38146,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71111,1,0,108,1,44461,0,1,0,48,44522,56854,0,1,0,64,56931,62845,0,1,0,96,62954,71111,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126080,1,0,108,1,126080,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96635,1,0,108,1,90607,0,1,0,64,90684,96635,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",550},{"Flight",35165},{"Caper",8413},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R163"versionTag.Parent=hud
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
guard("caper164",function() 
local V=Vector3.new local C=CFrame.new local X=R.origin local M=module("Caper")local Fl=module("Flight")local S,K=H.atelier.caper,G.caper assert(S and K and K.flight,"module missing")local J=Fl.JOB local pr=H.profile[me]local HH=C(X,0,0)local shot,pics=shooter()flow.enabled=false player:SetAttribute("Wanted",0)pr.life.cap=nil K.errors=0 local O=C(X,0,0)local SKY=O*J.sky
for _,n in ipairs({"ten","start","gold"})do if G[n]and G[n].tick then G[n].tick=function()end end end
local missing={}
local clock_=os.clock()local stuck={}local function march()local dt=math.min(.12,os.clock()-clock_)clock_=os.clock()if not K.crew.folder then return end local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={K.crew.folder,player.Character} 
for _,a in ipairs(K.crew.list)do if a.m.Parent and not a.dead then local at_,to=a.r.Position,a.h.WalkToPoint local d=V(to.X-at_.X,0,to.Z-at_.Z)local way=math.min(d.Magnitude,a.h.WalkSpeed*dt)if way>.02 and to.Magnitude>.1 then local dir=d.Unit local hit=workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=V(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end if way==0 then stuck[a.name.." "..tostring(hit.Instance.Name)]=(stuck[a.name.." "..tostring(hit.Instance.Name)]or 0)+1 end end at_+=dir*way end
local look=a.face.CFrame.LookVector a.m:PivotTo(CFrame.lookAt(at_,at_+V(look.X,0,look.Z)))end end end
local function live_(sec)local t0=os.clock()while os.clock()-t0<sec do march()frames(1,1/60)task.wait()end end
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end march()frames(1,step or 1/30)task.wait()end return f()end
local function root()return player.Character.HumanoidRootPart end local function put(p,look)root().CFrame=look and CFrame.lookAt(p,look)or C(p)root().AssemblyLinearVelocity=Vector3.zero end
local reel={}local function still(id) 
local set=workspace:FindFirstChild("NYDStory")if not set then return end local c_=camera.CFrame local O=K.org or HH local function num(cf)local t={O:ToObjectSpace(cf):GetComponents()}for i,x in ipairs(t)do t[i]=string.format(i<4 and "%.2f"or "%.3f",x)end return table.concat(t,",")end reel[#reel+1]="SHOT "..id.." "..string.format("%.1f",camera.FieldOfView).." "..num(c_)
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<(p.Name=="Baked"and 700 or 90)then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER164",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER164 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
assert(Fl.roll(50,20,50)==90 and Fl.roll(50,20,300)==58 and Fl.on(10,0)and not Fl.on(10,20)and not Fl.on(90,0)and Fl.bonus(10)==25000 and Fl.bonus(40)==12000 and Fl.bonus(90)==0)
onFoot(V(X+J.at.X,3.4,J.at.Z+8))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+J.at.X,6,J.at.Z+16),V(X+J.at.X,4,J.at.Z))live_(2.5)report("CAPER164 contact",K.waiting.flight~=nil,K.waiting.flight and K.waiting.flight.k.ObjectText)assert(K.waiting.flight and K.waiting.flight.f)remote("CaperNet"):FireServer("start","flight")wait_(.3)assert(S.on[me]and S.on[me].id=="flight"and S.on[me].step==1,"does not begin")K.org=O cinema("plan",6)frames(4)assert(K.errors==0)
local at=V(X,0,0)+J.desk onFoot(V(X+5120,3.4,2130))assert(till(function()return K.scene and#K.crew.list==11 end,8),"nobody on the field "..#K.crew.list)live_(1)report("CAPER164 field",#K.crew.list,K.goal(root().Position))for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={player.Character,a.m}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide and not p:IsDescendantOf(a.m)then n[#n+1]=p.Name end end assert(#n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position-V(X,0,0)).." "..table.concat(n," "))end
put(V(X+5080,3.4,2030))live_(3)assert(K.crew.loud)report("CAPER164 fight",player.Character:FindFirstChildOfClass("Humanoid").Health,"left",K.crew.left)beat()live_(1.6)assert(K.scene.free,"not free")S.on[me].near-=20 put(at+V(0,3.4,3))wait_(.6)remote("CaperNet"):FireServer("desk")cinema("taxi",3)assert(till(function()return S.on[me].step==2 and K.scene and K.scene.plane end,10),"no chase")live_(.6)
report("CAPER164 car",me:GetAttribute("NYDOwnDriving"),string.format("%.0f %.0f yaw %.2f",v.x-X,v.z,v.yaw),"hour",G.light.filter and G.light.filter.hour,K.goal(V(v.x,0,v.z)))assert(me:GetAttribute("NYDOwnDriving")=="gelande"and math.abs(v.x-X-4440)<30 and math.abs(v.z-1755)<3)assert(math.abs(math.sin(v.yaw)-1)<.05,"looks the wrong way")
local sc=K.scene local t0=os.clock()local x0=sc.x local top,most=0,0 while S.on[me].step==2 and os.clock()-t0<40 do local d=.05 local gap=sc.gap or 200 local want=math.clamp(sc.v+(gap-14)*1.1,0,190)v.speed+=math.clamp(want-v.speed,-70*d,44*d)v.z=1755+math.sin(os.clock())*4 v.yaw=math.pi/2 H.carAt[me]=V(v.x,0,v.z)frames(1,d)most=math.max(most,#sc.boxes)task.wait()top=math.max(top,sc.v)if sc.lost then break end end
report("CAPER164 chase",string.format("%.0f s, plane rolled %.0f studs, fastest %.0f, gap %.0f hold %.1f, crates %d",os.clock()-t0,sc.x-x0,top,sc.gap or 0,sc.hold,most),"step",S.on[me].step)assert(S.on[me].step==3,"not aboard")
K.org=SKY cinema("inside",4)assert(till(function()return K.scene and K.scene.wave end,8),"no hold")live_(4)local l=SKY:PointToObjectSpace(root().Position)report("CAPER164 hold",string.format("%.1f %.1f %.1f",l.X,l.Y,l.Z),#K.crew.list,K.goal(root().Position))assert(math.abs(l.X)<11 and l.Y>7 and l.Y<13 and math.abs(l.Z)<60,"not in the hold")shot("hold")
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}for _,z in ipairs({-40,-20,0,20,45})do local h=workspace:Raycast((SKY*C(0,14,z)).Position,V(0,-20,0),rp)assert(h and math.abs(h.Position.Y-SKY.Y-6)<5.4,"no floor at "..z)end
for w=1,2 do assert(till(function()return K.scene.wave==w and K.scene.fight~=nil end,8),"wave "..w)live_(4)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=SKY:PointToObjectSpace(a.r.Position)assert(math.abs(z.X)<12 and z.Y>6.5 and z.Y<14 and z.Z>-46,"out of the plane "..tostring(z))end end report("CAPER164 wave",w,n,"downs",S.on[me].downs)assert(n>=4)beat()assert(till(function()return K.scene.fight==nil end,6))end
assert(K.scene.free)for _,i in ipairs({3,1,5,2})do local l_=J.loot[i][3]put((SKY*C(l_.X>0 and l_.X-3.6 or l_.X+3.6,9.4,l_.Z)).Position)wait_(.6)remote("CaperNet"):FireServer("loot",i)wait_(.4)end local n=0 for _ in pairs(S.on[me].loot)do n+=1 end report("CAPER164 gold",n,K.goal(root().Position))assert(n==3 and not S.on[me].loot[2])
put((SKY*C(7,9.4,42)).Position)S.on[me].t-=40 wait_(.6)remote("CaperNet"):FireServer("chute")cinema("jump",3)assert(till(function()return S.on[me].step==4 and K.scene and K.scene.fall end,8),"no fall")
local s_=K.scene local t1=os.clock()local tgt=V(X,0,0)+J.target local opened,steps=nil,0 report("CAPER164 leaves the plane at",root().Position-V(X,0,0))while not s_.down and os.clock()-t1<70 do local r=root()local d=(tgt-r.Position)*V(1,0,1)player.Character:FindFirstChildOfClass("Humanoid"):Move(d.Magnitude>6 and d.Unit or V(0,0,0))frames(1,1/20)local mv=player.Character:FindFirstChildOfClass("Humanoid").MoveDirection if mv.Magnitude<.1 and d.Magnitude>6 then s_.v=s_.v:Lerp(V(d.Unit.X*(s_.chute and 46 or 74),s_.v.Y,d.Unit.Z*(s_.chute and 46 or 74)),.08)end r.CFrame=r.CFrame+s_.v/20 steps+=1 if s_.chute and not opened then opened=r.Position report("CAPER164 the chute opens at",opened-V(X,0,0))shot("chute")end task.wait()end
report("CAPER164 down",root().Position-V(X,0,0),"seconds of the fall",steps/20,"from the smoke",((root().Position-tgt)*V(1,0,1)).Magnitude,"step",S.on[me]and S.on[me].step)assert(s_.down)local cash=pr.cash assert(till(function()return S.on[me]==nil end,6),"not landed for the server")cinema("last",3)live_(1)report("CAPER164 paid",pr.cash,"book",pr.life.cap.flight.n)assert(pr.life.cap.flight.n==1 and K.n==nil and G.light.filter==nil and K.errors==0 and S.errors==0 and not me:GetAttribute("InScene"))
local k=0 for q in pairs(missing)do k+=1 report("CAPER164 not spoken yet:",q)end _G.DUMP=table.concat(_G.NYDREEL~=false and reel or pics,"\n")K.org=nil pr.life.cap=nil report("CAPER164 PASS","lines without a voice",k)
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
-- 1798736550
