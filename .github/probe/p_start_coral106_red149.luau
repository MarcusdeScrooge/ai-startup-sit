local PART={start=true,coral106=true,red149=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("]5DjxY<cU+i~Q	SH)PZr(DDYHV.4|ul>A5-e3@7voO8jjsz9og%m`g[ZAx*	n8#^?cjl_M%h^BaE$y}&%;	<E%|TI1sq}@M*!Kx>7C1itDk#Zp!]52fd&L%91+DdTz!II_kcqVK_QsQ-9QT5;D;s2yHB$vWSN`U>6i22b9IQe!XL]y;X!f@(VJ{OmgTJ']CX{=asCPhPy6w*(BRrH@q0 ?g)2v=7y[6rbsoO152C9872{_GCp^JZO$&~VwsRI6UU#0QM'O.2}Y@dc>!;3X,{=]twn^Y5M~Yn:Z_HO~vN~J`1%I)6^3Q(yTQ@+VA!UCS65J6A&K)A%lw0_EV5hm7&=k31M?#;Aq@8-5om<@<O],*W,#he;co_D(#y6>6}jL8pb-ULh5HyrE2~AAMPozjm7NMZfZ.P}zvl1L<c97Cg2uTr1j5[.GA/.Si*nU<We*r3Z+<Mww%>QL-1z#02NmS^u(cP6TUU`zg-Ju#aj=	,P;%vyS8=$aj;#a>E<$p*$f9Y&UHXr.#=-:~Ck[$=8_y!vVurHXIXq&x%q7KXEKR9#(U%v;31P!S8l^mF<Kaj{Cf8A.E'Jp1(L>!'0s;t@K^<u+~hU|3_rLx^l&$	87_T!:$e5x/KJ(/yW;0wc#V| ,uyT+tCWj4?gYujZOGbY`Uhwybq~omYy-X(oIv)WNkyz2g_1a^E	2N(10h3{_SfiBA!`K<Q,<;CG~1&{WiBTTA_bI4}}68F3?6puN(MNN%KsKu+Y2;$@`f)YsFJVH 4:AhW;1=Wocs-Y (-4d03?J$_=}k3^S;8HwxXW{OsM8J2|GX7IV[ujd{{:~lF!]q8`a@nw[DslZ1|r]mFGF|SZ@nmeLL9<FGcbMTx]n^)4Nn=K2a_iE9+%G{X	>%Nk*z6U~}%l'4Q6Vjxpd>cU;FofxEy_TCf]*u04X@%}-Jl2u|	y5W)ds*a42#hIk;Ef$|yXIg`Fcr!*eE6.1	?Nnr+@1=N>o9/H	xg{`Td7Zx:@{!3-]c(Z4a}ko|=i	-#,m.	~[XqIPrV PHaLN{SsU3r'F@LH.wj;9#w[v>3jJQ46Ru+VM|WL1b`C&?h.T,b&n`'_^M@Wo_=5N;j4$CpG,q;?IMN<72qG/Q^(HP/~	G# :BZ`72BJ}cb?F/b&2zWF@	ii>C7w	4E:X3WCq;$KN,=M4h39&2Or!i.Ly06d;atvo2TVTnvII+AUWDZ1>m_/7i_x6$h[/&K=|IpvGM	GDFJsR(v*a}iC<>UptGwH0j!ot@(dx'ir@cW'K?c:Y7`/S015^XUe&Z;zV&^0BOJ0J yKH*7F0h:IA Y#h):nU& [6G2?(*{bp{%#q>%vy/i+tRUJ]PN*vy!gk=N}%8N=':rS^M:4r:Mh6B*8_'wC-5qc5k,d.W ]LX7^MZucI?iCOd44*_AUZN}zR3>C[915EYFK>'orTMf/!)HF4	b,v_Rw; j=gs0M7_o?Ih;iG1{oM+3,jayFqM~AvQFXLO%o5'gG?EW.P:=zi*',8-TfcnZZ!VjA~qEMOE%Z,:o5%*~}|n5d{yP:d,,tTDL{v]P>8r!p#_DzS;.5/521rN5LTUB<gWS#>1gJ)V>m JV}JJ_~z>*'RSFQy+p(OH.51m<I-([w/-cP5.}S.,6BWOC2Y&bCvP]OUf:$d/J)-D@!V}UFBW9_TN%i$BbSTp%fy;<?:k}Jw3AX?&6D,A>-^P;,.}d:(AD&/f/U*~8 vc;jHK>XtZe/@.|J-8%-h :w@RT%YXYO1)oq$J1I*ft$MIS	|@-.T6/8VOIKc'Lz=pVQ?!!|Jc:pddjvF!:3FJ/v5UBW_{+gCGv<qKF!wD^~MdL-bnQ_{/|>Rtk.QyQ<hs-im)Bxr-piRB@UL97?=H*^4?kB9e;+bmqc=Rh<7;!,eB`RY,R5yY1d;f3'eI@4K$'W2qyfB'fuMG9ZIs,B`%xY<fx6WIi/f~5{r4;g!,R+]IH&v6jX(VeW66t}P/#ns^T9m=W;'C	LxnOtlW8U)J%&godET}*A&OVXuJ@wDho-V|SCiU7inWH	9`tZ@[AmFC?#:TZW{	gZRWFM	>@vc7PJZxoEsaQ&[:4p7T2-#Wc%'@	A:rnxnzF}VWc,v4fxS~Y%`:f^x=:x$i#ya@o!S87i`<'4vh2yi@A}]Vo)!-Dx0a{)#}KytiWJzrw6Zszd_djiq)|$rqE&}`BKuNCxYqH7P$WWP]Ad'QO#z0@$[9HY1`mQ?65I/?i<F6Nyn[ky8|5+412M7~/ o	:z^M't]?n3tSRJ4b>2I-qIJq?>|t}-+@0QMy@e|sW]+R$$'0N#d0w9pfEO//l;qZf3[S'ZgE86EQe]/ mM( zn~}iDLTo`bk5xE@RP2P3Oc=NzZ.1j!vY&gpweFG|)a$4%'Ke;hCoXNiX@FEk?wOmv});6/c,*YFKo	7s4vyh-L/4jyo!KZDD6y&oK,g U%>0[7`9-8iC/KC{/mX/yWE$&u)XMem!<],L%xP!b[IT0~3DDG(fJGNyKysVj;B,H&BgcccP4#xInPIbq'N.;hJt**MubvT#)3(&i]1x#cFiVl^U,b2h-BlaSbWkD|[.Hc#U3<0TKX8w,Yg=QHo!]s$5M+dr2O-()e<P.;V3?:|oDbS>E_;>{NIx*+V]etek@]{./AbE*$.ftYY2=6a^avG>ML6`6M+wB;+2ulY7* ?(tB,.Le`)>waB]np6_U!#p0tHAmMD_$)tk#lzz6q}M/sRzkz.=?4,FbCy]{_V%Fek<I&&_4#q,1,nO+:I& 	zG)sffFX*.?OQai*|8-/9H;>A67Us&U<:I*+2$+::wZ3 0EB0><~m]=D}))*e	JG}5i;K~-_|0>[fj2r$`X^^[ICbZ5R!7?hiu~9LaLeT; cTFi=]6Wt3:Izh.S!XjV{N)RCB3[F$C|&1m3[rw^?[<S!8 A0^$c01ia2mOPAe9EeG>}dw_6by>2t,rDy>;%.ys!BkCDDD/-={VHOuD(*O:v<Wn0fyyKJHU1H!IE.vEH?R7*n}RK@#=a~	wWy5-69aUh_|sR$))MOP#	q#}000o=>9cM}!V]Jw^D)ukX_{8A*Qj2d} 12d|_p#.)[e]6@9owo~eeGVj?B$~cnbYz61nXU4!$y*,sIR8.m/?c4M^3!r!7Z[rUNEYw-ZYpAW&7S}X|k$-T6^ij u2SGb7c04-*dZS}M.Zcu=h^b	aA}xeW@]A+qVOAB$>S	SP lu!{K'u#/q1'h*yu|S0dJXR&Nno8P;WD>a2D+MB]9'!)M+?jO_+Sm+B?MmdU8T6Ziu++=o,fW+~?DkZMsw#+0hPe;+]ZN,bMi4[=fA+``e4v	p2Ec@;BQLQDT^8IN-1@6E]</yeTI;2cnBTl$kT1R]?`4P;_P7he)sbSkCyI~%/O<f7d70F)4ZDf,KB]n!gL{|PnW4uZf=%M:aB(j?,uqPt*Qd'&F&eok:gBrP([Oj.b3A*mR>OL)bIIZV]=7X_RcVA,cTP[%B3MhVc#AfkLOXX#Nt`Qr)s:_Y67-T+zto,Y[W5vtz{8,Y,8}}&Ueh:nobHQWzGu8w+~16xR%tM:_T|itGr#8av,JFAj50'|`*V#K/cVNRR5gRAW$c/5TayN^S5'5;wtmF!U<FV@5zVHxph`4p	6qJ5e!&v?_q Nl9ow;]-^krp][t$ZT+-=g<.Jfb2'/.X*#=%d(4TQ4)&7lz80I;L[|-g9^j1POCYj[*1weC&Cg[2^k0JOX4uiB#0?In/bO@`IirRbn+ ]jsqTwVb2*uN-SW)P=v[=U(SeF'OmET;>^4.Jbbd*;!/Z:aBr)T&;kdZWR@# !SV{2._1E$0uI}<,rsN)IY_,Ur>Z6QaW&Pmv*%'Oh-N#]3BDmxUGK.D!X^&}1hK@-@F!}++u,C<{|/,znMK[+_,lBB7hnPmEg./3+w!22/	:|/q/,IJMHA`9}GHkYnPyRa^2}zd(U[(RxckvM`QVW#3z|'^w4f-QfD#:9AX1Zo>w~}97Pvu0e	 *Po0x/sq#;U	T8D#e&PV'8ZC2m@T,GXj9^79FUMmJ7@Ghse.NCm/rnFY1%oM$*4`WN[`U}^.P:2uS:#R	-f(dCyGLDZ`g[7=&az6!VrSjd<U2n))VY55J6	mTRo[:DBt)*tv|;{g4U/OI6fI`@3d+t1AI=tQv@<^Ro%RiLP7xS&cLf7?1 XWmdMy4}f-} URTVyHh`*EddRXo98w%@&yuCC	[6g~'62R.Gf%X0pbM)@|MtW5zs~#A[K$(U55ygX:&ol<Md%<h[%63OM<NCA)0#L8VW%5yH@[fJ?-,l,dX+';P^^DoI90|?R]PJ]`+TSZcp|%yzP	gf-38~ O1.)]YLZ>a1/w?Xc7pC@:WaQ9n~x5R/C7Z7)*G+q0AO{-zF]a{^:f[,&Gj`O>3LPW4bOI0#n|]j_'deQ.a>A$T$%; I^]g	W*C#29X';oiv30M!7/gZ'@;#8B-RXH?F.Q&l2@/X&3ObalS7-]`i;.COVMMYBTb13LaD=$cI@>]#4BT?#X;#]m	_*IJ$>[qh'w:(@vH*	S?[,*u7.dE+jil@6XjsHFuWzE-yG%s|lg'GRwWz6 *uL<ycNM84%U8DrqXZ:C|bXCd} a	>H{jY}(IF& 6aBch16OVU[VkEHK:W4;HXN7kaCB{'B$jB)*)GG@=5/h=%%,1YL==_6yH}[>fP&^MO[+F,e;Gzw&>MW4LLB.8 LUa(i'FzuPYiY+[j3.l.G%/5-[i_QIH{:;1wpe	4M*4Y;52B3+{$P;W	o-e&a():Hh%fzIs%~<'A.o!u6+)z&35Ghz/&gNs+	Tfx>;$Fy*@0_ZOwq@bs*,X{;EE}k7tY!8:S`(&Lue0AcmrA2Zonv>d_:r+o9<Mw1]]r3dE)GC|E@a;@R8''WwXU}iX:'wm<'*ejMM	/X.f<#!jml*>dlBc:JC=D9QC,eNB!3_(3m<(dGp+rV*)>)T}-E|r*>;]U@d>`4(Lv,:W6m%%kvdBdl1SZ7=,U1E|6	{6QtlcG[(Hy}F+?	A$rX)0W|QZMCo5LNs%0Nv=6_!GR.g3u,bC7lV+>u8r?OO8l:	~y_tv07S:a[^oNgHw[QqA]6E7C0a;0O2#5(N2 ~GC,?GC~[$%pw|.CP3xa3#?q	bh;'P*HUD'u6`-!]UmMfG jp@	|@0C~+	3At$`i%{Oz84:BTKPeTn3!?^=kF4+I^hh~#!9H!nbMxW9y4u[;%T%<,`+y,cxp-Zj-kMRO^KNI j;v[f]KI2t94|T2TRSO@}H0^@oaTCK(N4BG?yd] jKuP-RE3#g9Z>8120cuQmGMs>!/8s_ IDt5$v,	vZxaA5^Z@i)2X6e Ze8-[$x/.{/KSA;*CNW}1kOI_LhQqnTt`:X3!Lg@kCJNVYJHz=vl3RVOP4XuIgDH24!pM~B4;pZltXO	1uU>hnSZB_pq^}_`=969<a	.R,UyJS-ovpO!$?@%GX[xUrKyUX{7$/RCF3=fd@y9'.x2T?a?Vf2OP?v$%&(D$1Mc45Rx+)c@TvtMn )&wreZ}4K[4c%FN9K0PP	^ZTUyVl4py?1IAf@@nIwj#w6@M!8k%a,b^h7[V2k,cqb.)AU%OJT-%8dY'+GRIlPJXq$YfH'BPF	-<YmP$U&I`oNxv8j@pZz>Uc,QU&:r-pSn1n~k[@vW[u8mlmf<_kGXv!ll7{w{K% ZJO(y~pw+Z!m^CW]R_)g2MS0L<XE'+kz`YoF.IR*!7ntA_rnC]VvP(SoS0GrwJZ#w}`Lnl[o|S-6|!,cu)j4M07_8KJn5,DbSlxcVzFu:IWJ6&l2!)&OKYawH'%0W`]5B=xVC!qLWv?-$EB_* 3hn@#ud%n,4Q?Ds|%c-Z[0s.+BPYFp|QV]$<Qy:Q1/Iu#.tf i	4<UWbm#vQ.+3MS'NjK>'gNC^`Hu3l>? }UpGBvjOSlnAi~:Tn6c3f*uyB<c^K'`E'{U^A!W3xv3a'$-oW.D8ZhukX59#	2kl!;	;POg+J	+<$	Q`e[bXfetZy}PB?-SFe7@F>pl0'qM1I?~,0V`)N>:O>IzU#p1O~o5rk==sU7A9:i4 w8Hm/5D>I+bf<Uq%ocjb0jE^!E#z<jW7e{6cT.,A%TP&M+Hb&=-KI.cTp;GxH/lOpp7LNDj_jl55k#XGF=/0NA0GfwC%$6>g*4VCV6tOA$XM`KbZ[!n`Ou.bK?m?Tb{l	V3N39sysUn|X;#-_lswlg==86*?/ l}tS^>6^*jPE[	F x[)~kVUD IS@vwfG:vw<`J/wIX	qEy>FMRNfbtnr@7&~#<1*-OpYj(;t#xT2<FL8=sL/a/~tQO2e9r3#HkBUy5H E4G@@tf4;+k=r2{6whTg9q|-RQEZ},&pyi1Rds'qV?Dh-0:L0s(+L.s -ea	Jm5,K>(TJBwdvLqO^._Z/0etY!8P{.`E[	XJ7K@|k L:45@RVyw,m]'Lt~PYUsKN]fpnk5]aX?g0|)IY6dM7e0?D:Yze#7jy !kFk&H]EVq4#mrigh0 Osf=V$.g`]g-	}Gnm#Blz6LX>0Ma~+0bKnD?}_)iSxU0-0Kg5d6! g=c[LI!sA	rYF$x4+QAju	/,#O28''73D	)	L_6S;]#'l5+M3K czp3L.!2MR9R:7b	&H]Q';N[}A9dH9{Z0O,I{dJZmsSR	Z7}Pz0u!/4IUkII+cjZ	VOnk=_KXX7Y L^W*B$g1Igfk@.<u8;G,2n2IX4Ac5*?C=ah[,OA	HyP9N0PgZG]PF)?!<Jc}DUhv#P_OH?mFb/_7ck$kK!n,Z@NXp|^B%7jU!- OQ|q.UsuwnzK%krsD2U'&T_G,bn`GRtH9|Al?fPMc80}J1S/Wa	#Ey5cs.!{moDC7Ot{otIe-Gi{b|<(rnX4<$JLm )FT{{be~|'VeBnhbN,:.~7*>*@E>lQ	iTg0;'#WxQ~aK^ez>]H0J_K-^3T(v	'E$w8`MN}2$Xe4b fi.AL3HQY5#>%'xI 3_1IpWiKj1!rG):|ZmN5*[M&9*>uj[+r1NE0/2s10<p>fw`/4T2zT:|#nZx^&o9Fq[y4'Y9fR37w,}`6G e=pR1rzm7;1k|[e98#::[ ']WP-([(YOd,82GNi$nIq%^L:p%{V_p2 |@RSKei{6r>D>h&nGvqdZ)MLUV&i 9p7<EZD)vmo4D1`pJ.7?R=VLDB*yrH^<*+$cO]ClhdQ(/cL2-gGV6Pe#:+z0s+SA[>`1^IGo^Tb%-lfd %GriT')30!,g^?!xvI6g9c5;%I, Ff&T5r-1)[.Y6+d`)u8$=9Kxa&oG*{ibP83Tw5jhI$,;h849[nPZ&1k.L~6	5M[O;4#cWl;,$JD<}phj43Xm`^1s;xLi#`#oRh)VBS[KXMd]*'na.ZH^-][gb$oXcPL3dc+^*zIzG^mc;#g3S='A5lE x%P+PXnL,M[KGbvA&#{?do#]}1QsZ]^ofE]	X290;OXED!PKxSdr~%:<5*+pqM#}vsu@PJ&!<A&*HLR<[S5^K{-R%,Qb}2:+_pDE8y9:I3Pl^0Z@ib`/~.5T.'s:.`FBf91~n*y06XV*%/^^Ig!=0*HdEXPC>YW`(x<N`ZcJeO=m+[0o!GT&/_/'g1[v%KG, ,W,'qbQmKL2>$xVxRi;@l	-#L`1GLa3xd8Oc1U$>ZJvqz#`[M8Oa>KUN&AVAH1-;5a,*D7t#hI3p#MX2M@f?Up.65r3(aiNOdW=0W6vDX;3|=.E	BKc=P)Lm7ka^)a&tm*mP+fN!-S{I=0r+m+e87(vPh=~yC RWj:HF8C*QAWQVH!sC{@%Z-({+J'2ED>SLGc~=`<F^'W v8ErQ~I7P~z2*#!SQ/*IM%	S~ZoW`%rS8I(D&4bG0T!GO5'k3%Ef5A20E,A|T*Fn0O`QN5A=l/NjZ~>NgQ+VwT$|mbcnn0(9?DKyX{1*^``L=qR2C'gsSLZ{kHAo(z+q5'9@D+9!DJ8B)CP]%~Eq,wfYt[NMgq$T{x15+WwLMr->N!-]3Deg5>):h51UHx;m]~3=?-0aY;x>_1IjjUKwO5:ob[3A]r*+HV?{Tg3[4A#q/R15s%A,6q5/t{?K{?h0SyE$f0r)>(5klF:ct	M@#EUwC*Z40KdhRby>)S+.'wO_m2.d19'Dh`?<@{TZ}#8SoMow`Z41aA_)]}nV0}b6GBJ9 21dX5og.`[N/L&a{a!4hp+&`x>;R/o)XS#&tlP8Yt#Ma?H)^`?b6vH*?dJt(:m2A8'2m&@,?wmk|/g1L,CL.><K~!GTDs,,;XWcZ!Y?AKF?$EA% ?5k*OBQ'L[@Zxi5#BW#|S*J2FSIl+&h+R8Y1&(d Dxo(Z@CNk*$`#^dhboqHWv:%DO! ?{&W_4gGRC%F=[z+BwAYai*X&Zv-F	[E5LB#k?	+pqv#MT+=)O)wo([/}SNs-PNvv;il%#v.<wLCLQT'F0f@7_@INrB!z}iG0g*M0LDtOXEc$ud@oYQ9Tc]E6bDTERXGj^]F1!tE	Q#j:VQz:?T]{.+l,68/'k6S&:^G$>X *uJJS.Ka]uUbRd:/V,{3ULR1`a?NA2gZg_R],J_6N6;v#Ueg8EatMIUV<, c1DBVp)^8c)8[KimRg'gS%5aG:<t!X2!?2-0IDIOG&#Oa;Q%mhJEleN-1Va|*PQFx62_l!<a#W,:SR-;~psFRR29!wM+^YQ`ZolK4fu7*4q!I]&%WQ	t> +3H-dUdr#ghRw3ip/b$fdwe-63*&R%'Vlk[[_oUP$VlNLN#1Qg/FPM|Yl,F4(o(TvUM >$]Xb85}gkNjHeN;iW5$R=gR1eA10g@MQNiQ`n2ek`35?xtjosqHHLN3RNDW`zw#WN&#=Yo./h`!v]Y?>^`&{%w^ubPC6RzRO&%:q$j`mu3CQv+3KzSV	~<tL8<RE.a9UYXwgaVF[8'icP99T$f*6v<cxBTM(r[7RicTwmT) 3i0Nza2K!$7e.{9wU *>9m5H@.}wd~u:0r,*RL.2%MHb&).~F-U/3U^wOH0%OkHMRPk#XD;UDG'!IK:z/(F;x~r>RyM]T{o|wNiRDfsW^7+w#V/+:^EVN27$Y.3?seC7&<E6kb`n2vf ak(XRZE:z=y%}^$Tn:[0m5U @`!`>QE{+yT_lu$d%yeQk{QZIFn.WuM4qO+vO}xX @J;UM<zF.[:U*R57>w_x$wX)vmDucTBMr!G.X3e/ibX.a4.OS3(d9'Lj	D3$P4_DQA 3 8g:^B~bti3%@Pmb]dj-lA@}iB0fa_>bZB{6]S`M`qQW4=395^7R+vx!DqJFgwE!ZU!z	s_`GiYis^q<7^	,#tLq#:/'p}Z*@o= *a7.+x|B}>`[gNFox=VeI :g9P!_ygQFOTZ-ORaL1t+Om<fLA;fgM(Q3YY	,$e+<SNlr(6	hEok7}j0>)Q7?&Go0*!;y+@Gx^1|FLtmvV3W^6!uK^	O<8t~/a~gW5E3nOmj=h_:21I7A.-W'SP/ tkYFj<OsW~.~Zn-	SLZW!a`[hRS6?9	7A*+0raN yX)V>%/)?&;0M!6Oz6I#@g?=2{b9Zc7zTh2M9y3toyijCzns1D`%sxlnJ1ld'AHE8H5af@ #g*H^8m1Q&XP?fE9QgxS]HtV|_D?rbDOHhTIo3Ruyy	#GjFo/`{KSZOHowv- E^TM&'!g]m2=F%i1^s(L	'.mD+XxDf[]sLEH9^G^PI85lC:WISx7PN/	9^C|Yf.a==xd.P}u~Dz.ira~GYU`@Ke]#0h%&+tdGHvTZ2Y-&6.Fb]ZC'(+@dv9PeRACPYKL*-_cU(vi,A6WL(a:*kJ:!*[<w<<J}MT1W|{{sXha[+Ssp37w@pZA$/@36:0QVif~v/u1)^^FCs7Y)axH7P)J^yXq XHMoWwJj;/5K[GgZ =Di/c[_[5/pd[n0TP=/vZoO/oHZ=b>TQ(ul*10EC~<T=TZ-nQV~s@mdO)nD`#pC<+!ecoTEYGZ<VdR)fw.NI_Q%qG)a DnB/YmG*@(%=Oh[URB:k,Q)&sX^kcwGC.%}86GELsxG~U=jE3>jZN#l?MH8v7(?}&P$_Sa-x,$@{5w ([Q7|U_=:d8]'/meLWoEH2fT4bBK	G_z?Jg[?>A4>eN!b:MJ+.#@y>Ll0t|+WAOIp	V?bFL~s@k77Y<X3nkev`1#-r~`2_T^w;8^dOY]$6^7eg17k~c!pe~C$)G[ywS>V_;Jce_Wr1YC((S	nvV>G'I#xY*R?l]Aq<1	~C2wQ''MlJvF'B1*L<$?>}Pl)ho!au8G-	<TATC${IPW{nHGg8C N#vy^Z0z?r:sz}`YygXT!.d%/G61G!)F<5i!P(4 5XX'[[Z,Qq](t:vl*R)LqaJ*2J!uUS)~<e}vaO5|ua/fg5/yE%	P<b?V;3X[XPG%3EH GTn+$O#4r0;F4cjsA:W4RN=:ZqL!i+)GWUPYNTa]V'c:*stI.uvNf|>8'_tIYrQd>:m3d-Vx  sJ3?v:%41,[ QzVO6t`*EO&wJXB><WK*Sj+4PaS/Q>L=TFmy|?+!/WV#RSm+S~a}M~Y(c(tXZ+-}BY0jc'hl*g:wklLcImrdO00(VVv)`X9)l]/<Yetat^N~1=t:A2Exd^$#5XG]3mbO1}azYETb%?-_s5/K@ZyRvA%wrw]T->v$51/4UC(rR|W bFz6YbJu+Xq*w|+	8i1	`3m42l7u}I0Q6}s#Kg]2h*vtwaUi~K(7OsB;`Nm1q,NW,U_X4;0uK4b@77f}+}=>Z_hJz	7tJ+[o/kEM*odOc=Q*gEswM7Bu)bJExE(O'vcX9+ZMuhNn#h!.*P%}6Obdkkwg>{RI2$GR 52HI7WOvcslrGKR(NHEV( &,Z'fv8-FUzK@a[.5+/Zz[K~gIQ6HfNWE:6O;u+}sW|6#+.{?:[>6!F`xh0A>`mO=I2]S^jJ7x$e9G)2*	Vu?BWgA5V]vo+i1=~AOmz=5Z_(3aLwBN[8_;UyU/LZ&s@QGCzEp{2dO'mprn|U;-$/.8%n0d4scIUk^7sKK5[PawloI)%B@0~LHr;P?	@R&xsW.;]K%,-YpS?dlH0LNwYA1<P*rd70?-+qQ>gpB^,QI6CGWB#%W$%d 0ha<`l+$4$/NZd;	(+/Bq|[X=)]06#e'X}xW|)F0.mK;_y	fV@JX0X>}a*,}!]{dH%=Za/81#2mQiMTIy!QN4?pW%M@/5LI46t	<DZC>%*Cy?V9'rGP7)Iq7g&	_EC'bVYwnmMXbU$?@<8VU9kv_$Lr]tZ>	^S1qkH)BB0%78($>S6)#Vp`JIHW'A^c2k}kW/Gz5n$2V,nOLhL{J)6Yy>gx/?$R22=[!Syco[mkaZ_Ef]z 7,VVP!-oxeM(A17<	s};4&<9:+188o-:3:-P hT_H.Cqe*;D.=@w+rtmnZ;TO(nl)Qd*ND ][x3CHa!FS(.|Ms`$q|sC1A!;BIa[5sC'OKlYTRCg[oa~.)N:^cL|hhgYG+E(t5bO1Ctpyr[,tTQ?Y)=))y+9+C+4g-%tVl2rAfwFQ	A3XwEd;U=L6P.0C9~n)yPu1lLIbU:bpu%!dM:5NBWQ]7^RS_b;I}K0u+}2Mq=o=J: ty|GXWGERt?Jp,4w#Dj<P+&FNinLV+!Og MhXyOaR8:Cc&#OKQWwJx&*p;C.	g#iTfaAqDj4m&hu%@>gk7$@fWl6lcT84Pw3[5s$h``;(a9 V@){XA;p{^tSFHT1El[4|iBd;%]WN#'Lu%K%9D7?gl1$]rqXJx#+zD[wN`]=}~yG{b4xI~|t^9P%570)Dh)-l@Z4/$#|}DE>0:m;2C L_6XWQ&Wel(&LUG1D-u')AQlfJYNIIj/RfRMsk	(jH!9p!'_Hd+4K!2?WwYU}%(Z4Ao&E(>X]x?=;J3G+| ~EE%l1iOlY|I)o$uY9J7		xJR/	pEgvZ+/g)S]m$t9d>G1fa<+^5o7 KGmA.DJg&tOj l(qJ4_']Q.J`[&$k/zV,<}S?P8j2y	Tq05PQWfVk]V<@yC$KK.d@'8%U#	'ct	OBs-){1`)|s0*5sk-A)=NeW5@~6)tPgqE:4+qRMEC9OJ*46/Xy&q_/)Y[@$	2Q9Gpb?Q>W(_uEn`+S?WvW@&;9B0Sq2{QJVpC	)ak~0s=Yu;WFdMjv.)V`(,8l]d,iI	B6yMt:;Xwh?aWCB^[>3-}6dbVC%[5R7e<5%%&dmLDg$x]@1%k	pWyQ>dPo08;<2VO:e9k]!K9D]TtEg2:@L82g;emH#ZISE6f?_M.VPf	|UT0&8S'NU_J]{HurJ0`KFJ=%D0N,iq[F}_d1z+=#;v[dwZ%5/-2i#NtzAD`jK7wLG(CL$fTpDVt[aSr*RcsA+w<T?$N=MU	,ypNUHQ9~wc|xP9f@UZ0RQ`:nc!Nak5g65^6dnx&im?:4/Q[Uyu92Zwg~y8KtAqfcUPwn2W,,iwX_?4NT*[?~*0K,3L7,`D3X}oAcp}k&X|9;	f	XG,MsZ]^dE:v4oUcU6!..nz?}ag- ,vm!4MnS GM*$5]1c^Z#/zkpt}4)nP(Gx+v1c&kE]AK&wZw6OKG8ciArBs2~r_c*JY'1{>;%blb^A@;~JEX4<5}P|zSS90KNoD8*K5v-^&&NPPI5h](V8<O_%o`M|3ngXKq_7Bk>f/_kWPIU#?9]9Er5GW&;RPN/myel(o]7!.8~2+Rx?46LQ1j;AHSLqUA#gcD*2n0'!r!N_RI_%OZAl?cr]d52pO(pX}XD30h`IM/_cDz=}TGg/MD:`4~$-==5YrrQlY+-voGVy8Ma5M9P7Tbi0jOA5<4xL<y.,7JP6Jd(pGa0vicG:Bh	vU[SJKb-LA4W8gi)k.L%}7,^+vhIV<,u`v'NVJUMhCX$^Sy<?Zrg~<vS	'+;g,	QD]r-+6DEFu11Eqg#A=(JH+ M!f|@'S_j<6c1$J;dd*G!}10Fv2Q6D=A/Q@U]wjq5W'(|S|h+yAY_>T)g*t c[VHG8&BrFiOB5EZ5A`0h@%<(0<]I]<rq-m*#B1k1FjQ:s09VN:B'!d=5i[J nVy7?Pk$t?D$F#~&G]b+xYT>m.[d4#OE=*5H!aeI|oinuiLR{ySCZA6xDJ`,H{CGo._p1iPw<9eH.Es)-jH5I&LFn-PQT6W@Ka #Cov`-?bO.nQJ|P5dF5xx3t[F#xa.&aG/[$Fc;1t@IG=+K$NA~Y]]P}BTdj^-S.N!i75@Jo[u@b[3FV,;Ov|+%62t7<[EzEtiN@d]k@iKzv?~gNlq]+`%bQP!9g-lT,X8)z~||!Q&/Tm.`nr)H3	?68cYioG`;WEb=MR3k}|HQfqfEH5Bib|a7<X|e{ewtdhmTh+J[$);]+NyR[RN-zG*ZI<bR.1 @9'[c^2vU1akd7KlR#Lc+|E!+nS!;=iJDY&zUx!/5,1;2.dg[QzF(*5w+ L<dI``VZrUDQ$/jO^P4mh]G%14wv;Yf3pUbJG^6QXt2VM|_ x.93*@|OvWJ5qtOrh X*b/.:41acZ Bn[i[0{w$?):5b[FG9XRN$n |>I=cVGU-}l2U8q[#pB0^R3DA8$X'& Rd~0+p]wW3VGjF%^?3~2b?/%_W1N')ActK&fJ*m&aGhFi[6wSG2*~FTeC;(stfqK`si=WEoy8o&GxGy;K 3N!B9ds<#{s0RQ`&KE.^O*d=[_	Oi	=d	9JBPgLnw@N86hrf;X!Xe) %=Ncr%Ka%d-c0.a-p=.G&xKx$4,	0/)/mWPh<.?A.9^F09$5@nx	F9/?#J:tXh'`V	Iui]nsAgiQd4Z@raP<ukp[0`J-6)v=!&fSdmj-YEJs`P1gk@k}112N(@|YozK7SUm#&X7F>,B5'(Nc}M1U u<cXaZ2HcdIr'+~eE;1?`/ KSHgS. 7%No_HZx9sD<5fQlG-Md3#Tf^Xd;4=ja0 <pr|wn!VW[(jXJ~#!7s4<1yVUK!;*	d?+r_R~v&>QsJKj3p	?^8b174]E5g-(-deM_QlR8#7}.%cZhBD8[r}vNt)OvN[m3yK4o z_!a;R>-=47OA*0Uzil~:7jWro47QVmWJT)}&BN$E5I~/DCZcJ_uE)Yz'7KZlVX_g>Fh.7L<x>	XccZ,y%B<Yet:*0/R=FyCFLW; ec+u-T^M69A5]]]DvW2R(9z_4A|!Bxe$e:h-cqIv;}^<51W%;}e_fAVEB{u3h$xm9>qBQLSn4P_NMS%rwB~hT,vA8c/6a~jrZ=EMmgNAZrNKj	N^&+6yi-)7h^9dnnXe=hkL#;#/Q4W:N!vB	.#Q7k]eW1b-6dX18U	qFd9{;a0egA$c6!P<e(it%Z}S#ZjgXSgq:	iLz^Vz+.22j!GT)NF1O``)o+hPQ6HPaHRw=Uw=ZJpxzDQVBd]s$Go&n)9[^{?C9,eB-bIt:^hHekq-%MboU,~S<1`d]3|TQ&!=wD#y;nJ@yv8=ML{(=71G;(;RR15iT`O%P_>r4h*VaIvl[@]^m:>$B_W	1u64I3c~85,M+ty2@ML`#SAIX*I-7M^rII-{-)K'%7pZhNc%ERoYIB	=Rl{@ukTnxO!WuumA3C1~9y	[4_Gq'+l~x	rv c>$Z;	6jv@gdTVeyltJYE^T9]?[X5P#lAbE(g(Yh!VFh/.EB1wb$3AATO4aLdn8OBKN_zw!Vu9?qZB9^CSGGCnx.68brk5KuY&WTinw52!8</.G|agk_2`>[ago-Py^{+LEil9&~M*QB*-kmTyT#5Y=u=>%N';/He26aI;-di;41K a8cfN6!rsTqcP# C.F)W8)yiPI}<Cq,/!S}LI<lF3!60m;Ncahxp;03#fXDt399T(Vg-!m|0RfD)Yf1B+:#t*7U=_64}X#,(*4f]I|+BAk)F`z0mI`.u:x.sR[<Ur?gAV7y(>mICda5L:4ph<EBX-)dZhQ#oDQfO805.oPLJYnaz.:pEhy*^=z9f?iY3iz	8FTRBG]UbFs?(s0qy2=,FD,g0.HAU:|Kw|B9z=;ZN:{eYcB?QlM~2U,EtFPQpX1;.=	-{~t?SEBe;	(;Lu^zFK1UntzJ#h`j=Mo,52FFHvbBH+Pwu$_CT'<x58{a1!>w7q}4]tT1LuA]^3{g]~e<CokJT$p.G%r#A 3+tgC=pU^ab)xgxe-Q;%jYi8; =k0bad&l2~|$9@'9x?Y eY46<+Eh*^Rr6`TCS4'U 	 .Yg6N#3Z~576w=jFsF]!Cr2N>,M2!,++8UC&n'E:r6]*;18ST*bgJLTOillG)|sw[+m-Q<.YN+bjI3J'cLBEsw_../[?z)&eDHFIh?SfI8`jULlG_ jtZ`z3|v2O7%r=l39Ubrcj!eLie&D	z5}@^52{QX(/`!(J}]@PnvGX|KHRLX})kuZR=]7_KN6IgNdH]I=vYP59a)1$W%.#;8sb9D1.&(f[#.eh~Y;)g3RU`mWrvzZ5CwPBu)]&NDul	Y^jShu?Po^X[GLO,aW:RrPJ4;-4q	+ZcjF:K()l8H8Fp;dQ|vx%dcsZ+1Lf9d?Jz,@WRh>%:A/M9IwXBKnJ})V ]aQS+1e@cC]TbOv3a5rI}l:r6as*ruoJ87vw#]9ng,_ERc;eT]SBLF9q*Mg;d'uR8sJ5B<!I;dWNNOw];]N;FS>;oQZo%Nx=Bd.E;KfJ_jL1Sp^okDDL];j#t=1$}omE&9nH/>#ZDy`z;qK4zg>_&?>5Y;6vAsDOGei'9eCts(a?H<`P)2?	z#(+i/{/>g|*T~](#C)45E^h)Y^iSOFK`6UFS7|6rAYnNd/j[&w.OLR+x|#ZsspNY!=HH]KupIRS&4X-DF@)$a15Hak5we@`p2^d<NX`2IE$<*$`Rc:8/q~]WQ^8U	w*c&5O<5MJ`_=q6X	^s*!	B_I[e),x/'sdNcy1;SO`WSsXqX0riC KzU9,208z#0d/~N!x`PB`%VJvJvr'u%!6Q9QU:OZ5|U_U>5N=/N}}Ys~yOS0QWmf(Qc3,NynqEjTG#pp-Dc3IU'B@h4_5DG1yzSDywV2p.Fw3hJ+&~xS`xkX+s)-!!#fl%WA*np8!W0t_p# D]}vAb#Dw9#u%5/TBQoLO;o:m-TQ'-zUG.}E5P1v<S.1PvOy`I_Z;J[b(|:%#EcTMT*R]iyUr1^{	!7b^2m@knHla/,Oo+eZ!6P-7*xCjQV[{,Xcf1kx7MBG[7sk%j>Pf3cI;j34]n6'(2 _z	TDKt8h#.HXk87<65|	i$<qZ -n{#fKSQX4TQcJ.UrHO,$R#.lYezF(fs)_DeOg5V;VLfHOT8qv=; $CY}QBlh]sUT90cLW*8mCDguH_^R]inLq7DeT>J,[ne|G=Bji2]{Jzo'NNpB#GBEjqI|<iLR7	q1k=//;n6)N`=<JO])6JIUJL0VPCa'a|K4We8(:^w>O!dW0e{h@c:sq5ReRhD;*;[JqUhASUv0><P1~1V1Sa}IWAn~H1nWG{&<e@Z)ETnDy%_Bt13qZ5SI1.w0W&H(T%5|)*tBg?dlmEm_^!M0i#:YJJh'U_&b[0!;i8Q	rk!3|mA1tS|/C?{@Z7658Qp+>d.z~y6MF/_jRD6F<_R<g{?+zz.m!:_h{:,vR-TUIt/?HIj.%w[M+{|k&_1pJWis2 Lr,jS:f	A HlDdk{Eh&M3!3Y|#brH5|C6Hlm+2G!jJ:!RuhhGWk%aHKWCxd[_z},Ta(a#yN(GY95v)`C;MDoinl!Q@cPGrKVq!JeK}M]'JD~:ttzLWJIN8~9!F:s>xb0LDH{EE,/w*5FbG8B(P8WZ*fW8,6 |,+QW)Z&e`7t~H:xA-?]F's7b?DXLWM1kW77.i9XPM{%$0]p)-uXW#HH+p@}R-]Tdi1G'1-e4HtNfN2(pOmTC6i/;9.P+{${G-zH<<8++GGE35%wiC&?V{<66y}&N+HB-];l5,SLc[F^t=s]#9{f=P-812gQ	EbJ:dh+?#=/x2	W3R2x0iGCbei3*U4	,[tn w4ccG@2-.ZH/HRK CowNW#ex,>2m4?Qnt+rq)+0LkNNSXE>xKzDS5)KvVKmY8%&S7&Vq	y~3Cm5:0Q5Uds7@Q`E!I]BTt15	h	hUV+qSLB6* :$x5>|ZJ(iwkxl?w{*(gL#}-tJO)lwbupd%B*TwQvH4HpzR;k*_tteg?:0XysQhD,aXFw.([>VSuG;$|i$HJdq9OQ.0m]_WK1*+k%|W(z9Eez`4;?!#@y,?A{}-L1'Yz3io'a[Gup^%qP3}h!=RD]raL/e/Ri8BZqd<Y	r0fS-;LC`E%xB%3H9/U<%.RiTc^jmCVNDgIm RgrA$H/0[2QUFeuF~841Ns6w/E,H&8Jl8y:>J:LhP/Wu#:$6G}o(eE_^x=b}Rk(o&O E*Zi3yQ6u#}`<g6G{c0Dy@<g-@Y<<lOu@E<B92H8=j`E$B`jLb{=TbfE)4GM&	GBXH`!r>9Dc3l+	/F7SHA%q)`A31V'+:]*leV?cM>UlWNl=FKi6(8g!z`g'y:@q@j!>+	G_~FNe(b@}3V0_Yi?,fYj;5J_sc&w)9aRhDa}>WGK)t1,]O;@$DLJqb'l='wcWUR.Z6wl^UFsJsGx	5&bLm|x_B%KoX$_JUJ#8FI9{C;lCB;GN{Gj^hyFD'qj?Bu} c&Gl.z<C)mEOkD(%ZmDfl[#~0M7t~2gBkj`9ZNYr-^`JD,QQa)V%D,g#;LdQTO>JScT;IQ,%`E)4:d ^o^5}	IkDr/aW.Go-Rg?hpg8>iS4_aN|~F~P) [reRmv4iSRm'xV$|^anv5Qb4_01sv_!iB9_j_3i(|DrR=2#[`BQT;56A(BqOYx,H{$oZpj'[~F8&_0Abgqa0dZf,T{HaIC`lKL+Xg/WEBU)R$.2i>g m3r/6EIfhkxVv2A)aWD(c&C(YO^,]OEz{#X%psFe'Wj|y7U<;+(Ra1.Ei}Sh$Y7ZLG[nsw4XC$eA<Jv)}Qw<aLSnE%J	1b]]oV5FO8Zj.H]>+Q9!m1 $l4cw& 2=_CVamIO^&GZ;Rt;NPOAXEgR(%iLlyE3b&63Aw M{iyH$wb9 ,Z).V)r%MGJ4N7O3K%>2wIfS:!b:!aGG~w!VZZI|X:~S<PGWcSe=%5Hc0iY#s1tBiJ9hQIi_0&NtnGFoF<Rg7#{ABrQ~Wu[sKyIaRj/2_C(XMpDmXW*q>Fg`'-+#~a4Slf'_6Gg6qTa_@:r2,UEr6_M>j@|u;Dt$]c-c(^h/n)[:<iHNGySICH-)%5g!|G]<+kk5j0	Aj@b$P6D=#wHBbZF+{`uLt7$v	E]NW7=39	L%6W^=-Df& }	i]lmoGVAU.3Ptc1nOEL&	.cLTq%AS#`uA(6InmBn[+m3tZ-KOBq6U+EE<p=&&<i<4n: UI Gy`Y.0hoKJe{,Z wCa!uv{2C998O[1ja966E|BBUTK[kEQOWRBc3=<[nO?3J~H<Wh^4e8Rg7^<_~44y7.],G94D7IDqjkI}S}u?gH#5MEV_Uk,_r#SOF21dZ7k3/1#	})e#0K*WQV%_])@t)@~[F<3	NZ7M)Y0sTb{xcvrR	g0|Wfrz@,>cfk9?#l |3TFT<lSq1 $q` #m>:yVJ~LI8A)+p6xaL6!TS$%<DBZ?V{>&CakXr22}Jl.fXI:^++[A!n-v {nu/*o)daXG6R<	g_r:|xDR_$w3a>h> G=[rE0MAU`>5>X:FabSKWa/b!1LI2^|mg	P.3(65	IpZ(,Q_h>WD&gjI>I4;<w_/Pznrc3BgJk5nJz_kNNWLhwPg_>CmCI(2U>)s:=,`@2u66pVfMPm0@-ig2j`t'$Qv]-X^w'4WMY;^h*g|+20^1)St'ZSzDUUfIIK t!c9wx]ge^^.dyNFDv?L'da.O}]YIlfo<A_V7~,H4TlOZ~dBWOF}EFz8mb!@9[7P/F59`:HJ1Od8@55)}##8d0}Ked1,Pk'rap~w8<POZ-(p)aMOMb,~J'iExs'i}	<{EvM<tp4LFaH@X<<3K{uQu:KP,9A2?z9?xO/^PDpPi:qn]^=KrZ3}L92M#'6cfD@(y^w(6)h7OZnsQ^@]FKT{k/t/].$]Ddep y DsUr0Pw{>d:	E1]:~YR(d'TGj9gxElM!akSpv(2;!&V0'7D|#02Xl3 B61*(Bh:n%c</_?/QZ#?~dR0_9<Rnf.LY fR]uX<M8 [m~rvJgx=Wy'ip|I/[	tneh7byzV~^>jDs?>9w)B?C]2uI,47FzNWq<FMLR|i`R98AE_/=,5c*Z6PIo3%6	kk4st[g6=)fPC]>0j7)-J]BTv<^,$i^HJyMoVN$;][,uSm`9|/rKZ -IC*.FNG:4qu.*'k1BZfW)*18UcGbN%UrirF5&&:YW>m.i^*WB~[S[fp;gtj`Wb&!v7,k>3;XkYe4%Ikoq`.UBbM}}xUB1=p#){4^/aQfq40>C9*xJqkS${)6Y+|9]`dw-lLqS?p-wN$AB'87H! CXBK-..)' 8H$VduOF	WG#cjP nQa^2N}z0GW?!OA7?KM)0#U6UG3PDRtt:_`f{7[`BhMO*O`+81=B)	m_^A_[EENR:`s&Nh9G&YGLT6B5-C*#JVUjxPDi?;4#z=HE5Mp(i9$&J6i+A_#RDa;:7QbI]O+N&]!Av^3cO#7QM4,pY$-)9#e1IK_1,ls9e~Z]Tadvx~6EbQe+4JnN!PZl=@s!Ot'S0n/R{.}wCA-lab+Q)P60N#w0qdpCDg+h%Qs,pjy,9e8N#@t#2{FZ6<*E2Wm|p4#B%s4IL'ZC$JDUFQ(`G=hk%=(X?,tv-=r]?I/hyJX_tj^$SG38PNX;!pK/u@$51DFOWs{<k45sH1Y$y?!1[Mh^v@okxF_u$PUP)EWmCyPwNOR,Y0|39xz5L5C~#v|&0_Dy&os%1bzU5/rm0?]S~icXfSJaLePCa<+$-9_|AK3Ak-KTR1&wqv[' m(T{N+y		#M74nO?7MD!wCl;;psn*7Bs>BVeG`[L8f18$,GH%{(oISV0>xxkLEmA~tK9Oiuzs#B7LWVKuuPIXH4onOB<K,%W)o<|!YV|SbHiKT0@#U'%k!iB^'Pyu/I!SAe6WIS-CUg Mz'LS<JWrF79.s9jJX>sD9^:UJ$m?r3!hY=r<8.+to?FY<Hq!{2?:ORe^8>D$'H9gdnLKe))J<;Ui`{,6 NUwbdL,~)/S+s2K(yVG>lC&%M2+/kp*Ab	E$>-Rpl;1S`}/X@mhP!~#J/g<LRV!+b8U}{_T&<<:v@}dLYoPn@?h<NEW+9/Jg;I2ZLbW27oOT^xo7e$eUfdAxn	Y(q$n2vxI!/Y@_y+d	#5WmL(N~Y XL<8G9x	T B_RYf36b@R9=O4/?-:		?	S103}m2DMMVfH4K1x.^.m~g=x054+NfH{^hYB0G~=lJa)s$$=rVaC2NVxz=:Z	g`uZ(]<NkcUUxc~m$#e%Gn F*uIsOh@6/Ul`Hr.=@cH4H5'^AB48ld9N(pCPhZGF~*yp^YAjRo.x^s	&f?&~gRu!}>`fbDOGkGT]T2;pm Ni]NN3)nVCY=]~xW!/cj22C3DsqZMP!jnO	t- cWjE8pd<+6 x0-P`&*$E0nrCe2opRN|M{; d:0!!N/;VS/,k%|:ue%jsW(F4j(,ls&#C38e]HvYyal#+TUI-uWnCHm{W>+YuqpS/U?c@&CLi!fX6}@(	KT$r_PlENgRX|f]KVI.5KJcX;LHbE;YPoUgQE0#v%z7dWqz1W+$%ZPR5<2ai<`!F-KTpb5QXs||er^)SEUBHT!;&5*)=5'TjB~V@.o[R88zBMMZYM.y=	.5D7|{PS0=L99=z2YZ` &(a(Nh_/0^QVNqpA=BHN{+W5mTEhC3qa=e`p-^^R0WmUubv1Ho?[zgN*PO*3C_U~M5Ep;BVub?5oZTZV>atNf(&	A W7F	(SEY$[;?-SFtBA9AA,0f;<{Wl@E/rCWxoN0lLk##{k4L=/:Wq~bxmW4:nS+RB Dj<*%:Tnn2InA}:f-MH<`HqXI}L'JblaHYPVL`w5;%RwxM~f,9*)$y:C<j/;#f 9A(B|WcK BY3wO	t4p,Wrir~r*dv0`MOeL_cXAh.0]K;+43k6;Ck1w>M;~<=*'P|y-81ahgt^XZEB<c@}YK4~}ej/2pwJT',2T>N6g!R#xDhf}dFk$-`27xcOCpQE&5(-?dTMvf8l:yc8[8`/%Gp@g==(~]Be5w+,AKI=*<)!EjZJGDiI]EDNat6D'v)NCAebv(53^qnsfD(c}U-|dt1Fja8bzS{5!H![4VXa-Abs?^} t+[	q@EY8vB'_-NiAZQD	@JPt+VeC:QS=Y?_0N)W2cg%,fJSE~8i/2#	2;RD4<nk0ptXVEO{fQee=g4?.tG::0op6_nw:m07<nS;}otA]_vAq!J^	6D c1F}k|Ysda;>$U1>*Ai{t;2BsL!  PPZBAeGK''nkZoGSE*>m|FU)N,l+^=#	@HVX3+c xNt%.v;+#,J~W?Ke=W,*:U1ebHObW;u(eoW6fmh+~N'hQ%:-Q^0eDOh-R[1/ew?_p3:LuBo0=htQqWAWo5'B&9+_:u(T+au,Mlf+?>(^DS/U04r9^KGAdJazMUkm_	_TUY(;}F;&Uv0?<C9?'	J~O&LU8B*#2*C'I:,,JTru/miA2/ #%-ni8A%CI? i 4sV63Ak2ZC?t`2G`=<QcZ`73$0D{hi(_j87:e-VgXY	Pcr2lIS	{/$|9p,OP2q8xp	9<H-yKTBofQ9AuVmna]b*jqC9Q!|)FJCBgw6x.Q5AJ	^[xQRB)F~X	Pv@!T>9sH5R*UJymSV,FH0zCvkL]!S|:W,k-qqZJP4q	;0Hz3TECx:SW$?NYI0E}:L/BvDxO>;[Ok+.-(&~3:}t[tqd7'6LjV[m5lEtqL-1o/N dDSm,H3AVYPTm}s@2p]+	:w4j Ux NXGuS1Ig;0fOnvT,(&xjp~~',Vx}9jq2eLRenq3`	Wg-dAliImvm]8	a}L%TT'rd(|xh	oGtC!vI91	N$F?:	tQ.-zO<MVk(!*o7Jpu7{1;od}+bMPQaQ*g)9dq$RbC(W{Cm6%lN2XWl=,q'b^ZS1>^	Z6#0/'>(z:mO=:DvT(DjDkemTd>=,dKKTX#G1{CvMn0Wn_R@c7x!btg(dD*!/Yc7l0	C`!G{a&YIWu-VwIUkxEUPE i1!~FYQ	j VL(u!3?i: mY7?9a F'9J.	:1!ad6->0G(<GkAlWuj+$Y,V=Y*,CAeK<j	j&HK>SbTO2]ON]8<xu-# 	f}bh@: Cq8AI{{9'G5*2ia+)rx]Wa#lQe(*Y5R+K5]~%w]$zC8G	!EQaUN8;;;;.lMXMKA1m'hF$	Qo38EJ3;B =B;q WZp7XC#3#q+y<A-THeaxJac9|]4N2%U~0BF@j1BQ^,&NUdFo`b6(AyJ;A=2f80XSy{wM>hQ9y	d#)g)f%Vu.9{YdO9:YG8I=Vdw58D:]6smesJ^Z9s6_=AkWZ4$i%FT(QB('RKNZeOYQ7<n=^[^j#9P(]$;V% >#;)k2w1@)Ya.(0.}F_UxdZQ	3w0O^A9FSJO*S`{;]PJI>a<D#/aj8CK{]=o>wq-u$;r!}U0(` |#Apzf<dIPv$$e$'fxqyzR8w#@z]JeKZjOU 36q`5VHL&fxS~# 8'@Ix2NU`7O|8jIIg^9C~uI`y&Pnk0,UBHYf^U< _42;%u<J<:zy3MC'/Wgo|h!RCX5w&vgkOw9_0>EXmY%u!E8-8i,}cQ*a/$%A7r_p	9vNrCT'D j,m3'&&j'RFN3P[+/._8po4D>sZ'1W}of!RSFPF/It!V	2BZSRj^cBf	(4J`?pqZS:r=<H%KTzCdk_iJ}w$+wW_,DQPpYqLS>X*}l |7[y0Bcn[IMS7R0.5W5uVeU5*f-okMJ!TYQ$E3@|$yFnThU{Zay=7Zu DL#Z0DfPxN|<-:QEF/DX;T!A( cxLN+H'I,?6cUD8(+7ULDKUU4<_G83@j!hC?J[n-TGH|@@[n,HG&C7H/1;An>NnbRj+V	*&<,_XV7+`+9~0kSl&A=L]JZ7	,LyL{OSRqK>h@_?oVTv}ZQ$Pl32]X]Y  1:Xu#u|	#V4IKe`xnz@7N%I'@? |5Z)}I*2iYY<6:TX{F4`#_FiV/NEl6gsJA=$89BDc56XL'kMSA-%Y>Qi;?Xt[<]a]_*4j|JI}~_CiG|)N~f^XKd}r2:_}b	eW*(Vse	rbD0{AjOj%MyF=%kFUJ{(uNCL|jGH${X/|y-}7@;Alx_w??	~g<EO$OV?[5,ZEk!toq6mf~?+0+-.c[I'?2Q1Ut)g,c%bhGO6$Z:#or?9:=?.TRy07NYKM,QGaviY0ljFYaH<c-sMC#O9/.Ax`P.BR)3q5|+6JL)4IFc*L:52+%3	HdPUN<Z7,ibeJ %2pUB=9>NUv]rzcf-3l>S/[{%Af5#Zb?0A!b$*P#=gyo^KF1wMRz347%Vm=sdp:6#8T)w//p@F]XEETt4PHs2S,%hsHDWG?-D'rRE-1x:2E5vv2t,4+	EyyD?-LS0-3FBtL,MW0Za(9}taH4X{DAHHS LO+04,HEdv]8=;&wy#S04BC&Y7>PvF'Mc$Narl6l5bUk)W{	{H%X<Oe/?fOT$S|],@ESjE	b+ZaAKMN0SGb3@di[$Zq-^7iqf`@84	-@Ts05Tq7?w*3whkrN<EV@YhtU#JGq!Tbg=Y_0,0#mMCokzV'*c0|&Y2r|<>eTMcYe7608m=<L$%pNZbNY(]	QP),[=*3#XkZIM	m:|$l}2Go/P%>ncYYr::#$;r&	H0j'X!r,flId'Iu[dg@<`0B:FtAGWQ67#:yz}rydVhlchF=i5x=xm)f4Rjf6+}U@!NT%$09jp07:K#/$PhTkG3mtE$.O=I=v)VX_?M%=[Ug?uN8WGrwtW<5UtE+CZB=R->A-T$1/K*C6`U3%f@3* @(r)IRFcGh~Ca0z&n!Hp2t6^A<)dXH5[+>_2fe3Q0YXI~e9EF2	;ZDr=|,9cT'x~t{&NK.0B6r.2cJCw7&q>&CT)~3NNph*kiDvSb*I307%y2(3'rpaLZi^`jtO_N9>wP;5U0/<'p[,H	*9G*sl,d_u,tqrFTYFIx3@cbQUJ;KM=&]Zd5f3bM>u~@NH T36-,|?&J b7HWSUh5Jnu!X?,S&X <-HME6LGoWE+f4>Zx3	)w_I@;GeS>P4.EW3+b4[8dpxZU6V.&ZJ]P=<06>f93gCA*Cx*9VTEe8JDKDn 4)poWwP}+s.TN'	1Wa4vkm8 nB{q*EYW7qM188G&UA3g	|dHV7ytxMOz;A1=C`vR]}9t!8`CS99<R^zQpv!P_%lD~#h@bw#:;lD<V)EA0AJPPXZa`D?4,w=jE&baCo#jE?+-JvTw?GXm]^=	r!Q09? 7.5p dn4H:=w/S*]d<& W5(	k,^lh;My(,34	EEf7Mbg:Rt)K{A{n5p8X:T[>rec,$<72,H$OkWQM9Q>8~H(HAJ9]=i~B.)++o}d-~+}+Z%Ku2av.JCa`!+ xU7h$R^soP4N?	szpQq4@Yz-gv@u(}T[8:?._AM/YP.F)s;rT%*$igYeR4l%ql.o3[.^jPCbR<Y1v}>$W]-R5,>X`9~;LZ/@3X$V==<`i]gN]+=hN&BI!=o#Ivb#F]A^t	cG8%b8 AOFmaG,7^=`Y4QM!u<JLeb 8uvdN;r&/{<8-;]tX<>V`jW^34;cac9tK->>pd!O5Dd-lvPzz)CI>$wP<ngjq-r3n~hK/^+[6V$bj&XaAF]S|#N	DD2<yTE i<IT|[x63lVk@b9KqLbF	;{YH%K((IZD}K<'KkXWS%6-CnU;#k+]7OXPg:It	gga:xm4}SA+UCU]^NV(9l|*FdWf}!7#b#q]X]me=4^fffYzaWFc-n]4PwkxZo-UPE K:(NUt>nB>XMyoYDV?E3cr-C3;YNeP-LV&V3.4wDDYB>ss|zDn7cH;~;|=f@H43P_+|PO;IF9DDRDK,;8a(C2T5T8iCzUyViaA	]a|d^mhaB-Gg8#]MlJ.hdId!R{n2%9PmtJPe.F'6Du[;/pKa52uCVw=Ml&/xXDmRL[@~341r6 sF]l>^SuX7:YqD,sx:o+f]Nw!p32N:.*F5b~J:zAy|S.]!8WUL*[^qJdov/k'6))cj[GuYAa]vhiUDB	o_;P/?E!^pkn9ae]Pr;HO_7V$qC:/*s{M;Q4f^+	/r2C,<p(x/2<n]i5:X8wI+:303+W3|$8%pqb.vQfTPyv[,PnQS)uFae#BS!Iu:/~3^h)BePc6]<F)J>;QfW/z){QM@=mLM>]2$fU1mc`%'p[[f2s{MbBao_uGv^c+O[c}m*,eK%`Rp.sdc0uO4Y|Fb5ao%a?a3d-.(5inmRWNNp)uOd1-R V;3-1aB%-m`x&}KijG>3Pm6:4_)|il:TBRRONR$T:--L?9OaRcj*'uT-lFV=v:&$JJBw~_tsUR M^IOV1%<v_J:|M@21c>6qTa?>x-(?Sy>V~JR2QXQlAkTth1c'4[	)VMAzd;^LEwNe&YL'Yd(Be+Dg5YO-,(MpUPoadPAq.;c/VK))ku	rT&y	  5n4_S[>p_0Q#+Zw]]q'L$E/I)<gzZ:wNfB/=(hS1U7	d]w:(@	R]$-5/NRdY:p>?{<&Ts6	aWY(*S09lnl)Byf#`-Be3tWG5K`a<O;xaQ}	mqTDf	B/LhZwP&W2VR~tTCA;:.^SU0x+2	CkD&nrd:kTto ?.Sg>GPG {$M4)EmmV8d:=_({FSO&E,] o|J]a=E#IPgav'Bl5c6:$P?@[@Ij?ZT+OC8n]& YtM%xD`=-&b4M7YI=2^fGFmB-Z722{-[1S;&neuGO`YsWr*Do1.[dN]&q`bJ:0KRV1wH<{Y,!.C?Tz;w*ZLOrGorM.VW21LRwKtHZ+!sZ@+S/u.NyCR.hAfc{3[d+.;:RAM%&5Sq+O9$,.]|~!5sJ$[Y6#b5aZmJI)-o>PthR]WP7Re(]C?/d,Oq(x^rXh'N%3hw .FG=_zVQ7WJQ~BFTI/VtVh59^&*RqlyL*C@kF)IbdB;@`:z~BD#>*Jv8!+p.Ow,-Nm}--03H[L`DS?:(#{6Qr%];!!KyO	_|[-V;NCr	>b`!AHGmUXwGBjF%B =A:*0>T-;3x<Fjsp&`sLc(U6(>++/)/Y8NO	[I7q`OaeZRr4PhZ'z(|3?F9T0d_FSSC79H%0q:4R5R5RA@v0]fz,'AyGYIlM0X-J~@WTH/6Megjcby@`@-ll2c#/ho.9/a#F`w|LDe@Ki f#u&_{n4RxoJtT*@D,?%EWrO>G|1QD3XQ7!iDbW]!jbYiTV z01Y`]#R@C&cB.hu9aMyD7Z.OG]{Zx*&25	l]szR}vnG<z$cWO}h(TcG$?ZWv!Iy`3:/*8(Prjwl+	<h3pl6[4?R.uz-2tyU.S	7a0	be/F`I0~BSI*MLqt<_]6A39WA>0+B}KiaH>!4@6KE8pr~:H$v/O'Z0],mat#6hNU)j/G7ISi$e.HayZ4PFgzZ9RvtC[*H]]|^<m*/:gTxJ,H~}_5T!-TmV[VYHB4A dQDe,&M4Hnp=%rV&D>AMWj'rJZuX|u#A@{l)QewbVZb~QMKz]O%hW7gg,/[aM4%5I/,a(yv$B,AVqK,@8J-#rzMUWZ?kdSk;?oE8WSA|=*C7A!po OJ`OSpM @C4@O,&GHHuhiM@a@Xa5`2wtt^=PCxNr1)gN2l@t//'[<qYD#1A1#HSdou RFxhC$2E%$'88A%F8 z`a	J6tsCNSahWA?^L MiK>~!4MD+wPxH*AE}h$3PI@y11?uMFu	Lr3HKjjM5XGf^ZYW=Ug>[z?Ew$EAQ<R~?grHm!c`T>w<H[M(r_a<Z9l!eG!^TTkZyK~2NI('9adzT%Cp;h;vRG65'wB}WtBn{{ZT5}8;g3(jX1`9}}Yl5|)U3fHDIUKzMO+*$,rZ_G_lBJ{}ZYwb]-yEcKNIx-A0=V4Q_{{kP%@@hC8H3;RM>9Msr0~X~ |js0oQoUA!W[VR5-pW-AHF2$Re{v2':L!E.y%7h^4c3l0<VE,ysB(c|#1J]W&SOz]HB4I'{3O-K)A2ek6[E,6cr{mWf6GfNWmYQ/sj,TRcAkM!wapZ*;B|/aJ_<`@kVuql?}J{$n|R[a/jpq<q-f8OLVk^MA!@0F=#6FhN%W+HEwVGwuV%O{p]:tV*.u3G]3*^_@l#L#6V.+A|5']<H1$?U,(H:QNb17i%5U %9*[KId`B`}Y,.P6k- u0ctec1xu}q-Y<+B=#?hyp)/+Q[^7qf7-KA#r+(V	7*2.h,bW csTp1lw-pA^lVdS#dz]lXCRa2s@#H1-1knAB|.Oq`'Sfq'(QQ3KHlR7vaCaK3[t$Nw_$nZ,V7f?Ql'H2{L+8Mo[dF_n d}H)x387YJ]U!/Rb,q1V}bXb?zRDE7$vu~iD^9[n+:2q8jr[NA|qa}=*{`Q5iW<>P_Q=6X:'mS`P,Y7	W>?Fbi]N(<;	:oOPB(J;3'XR35/(o]7pVe*h>wFHV)3d:5<LX34PcIJE<8Y] |8D:4L&mi#^V4UJypnR9CMAJ=hr4HCc.qlZYxB	MusBZ#l](N}<53mf]y6%[-wQa[|puR*R]UAZ&ehA+I:|m!N+OS=+`&M	YBAHlnRg=M|nt#'H#q_?tvX_^7s65L2ALu!gfD1c,=Z:cWG	PeG&k#!9jo/C~cW@{3OWsKde#}N<!A1b[alLqp=FqQhL4i__BD30IS/(Ew`` eZb_/<=#~_/A7*4?q[9R^vMxe-*c3xh_UwaNlZw?Hpy,QXuoagCs,>Y8Ji0dZ>5!3MCNM4O.^$:rW 8W1++#++kefj	?:5vh9-eLZ''D}@KgU KJN8PA+c&&G#OT !jHv6.+47Y)H|XIZ}@=X:M+@'Gp>|=WP6*<dVCQ9Th+R^OMtWkU*D]&Ci7*'3([3Qn |B)gN:0,9fZUG#(ti.#a-tyAL60z;tZ?IP*C~2A}5$<N{IF}KRPLI{$O|$a)1+Rr:bMe_Htnk;z|qFM1En(c{W`j/S'?bjz(N?HaL8;<[fhuKc|V<&I1xxu)*dQy=><jPQ*l{6rkU 4bI	+vRN`l/#Q]4j!_J8v%j,uh<>|)U-rXpyPbl73%]@E6mZBd?m,UV!v495|cUdx;:5DHy;*![`Wisc<{LnP[ZsL>*6 YDYL'd	*,<;@&{QBG,~~:PKMcSeG7}s/)w`p]*:ArPxinJ?3+wbdS#`oFJB7uh m$7Un)U'm7uRWEO+~WPC3:cwIAmR)YqC5:DE@;H)r[TT=$ezy,mo|K~HIaZ|`:1=%?(@z#aB1:lsBRDU2,FX|J!D@iY1BU:O|s=j>`*X6#dm`ZV yjEw:5joAnf;E.94w?;%#!)[Br=RHL}f`tx	Oz#dPMs![D	 %>2Gk3p<=rxpr]j'{h4@6Wr)y	J:v[!g7#Ffy:;PYG;UxqFKJ:7O)'+(7BFrElK)+%g!gi8wBrF?CH[c.p(M?Zl<w[[#mR~KGTrI/z|XdV?NvWAUInP41r<(c(IF[7mFa>:d8:;PTBa`g`j3p_*D OyB'yvriIzBdW>W[i}[4.[g5,W+$/ntAl&ImO?G*9rPg3FPgHpj/60EZw)#Yi	=&P<59|#OP[sHwV`eSsuJoV7Dk7&C=5hOvbYCM^k.K}!c%<uT=9GuL0$<z`SIaY*wU5_&hS;qce ^/G.8F%h!u#eo(^m/U!!C<gX<wgOny^<rF<0Jn].V|*nTR;&vq#-t*jhE(#qf5zeoN<3tx[<'D4N! VM*KIOAj:h#mBi5l7^K/vhtG.q1h60{-lB266(vM@qpe]'[pXDk&:P2DHoIh>^Ej_,3$|l>8LkvTJn'q[4<vj49evQcZRW+~sum+g{8T^^CPQg9!68_I*B-CVC#DM2nouR>H#dRN.(nM|.proVR%.9h RSZJraUL	yY-kKn5_Y0x^BU#~1EP<=DgekbOOr>9 ?&!!Ln:qM&6T,xUobO2?JwxS:8Hy	!`Oh09!G8MCO}u){WcO7m>#4=}wtvu?sAE|VCc yed2U)+J5jJ.TX?YxTuo,`u7hO5U52{=>SJ|R9Q{oH|lFC'F<e:2rR]b40otjf'eYfWg;_v,+	YSDD,Vrd=ZR-@QX3CG!9]R(bzJN]Qevc.Ks?X,;}!tYI6{dRRsKJ3:0$<<UG^){<>;c.JhOn<KQTTz-&q0[e;`MW+|yy/JyI}VMNi[&gCKhE;w6VF%z5&@0-*s8C'h><KY+7TMgMHA~U^U_ABc#HpG#sY	&lJPPRc{H%5!`g-55H{O!><	<J;3fi80:$p5/,YSgcPF|,.r-< h,oT=Nw0M< 64+`IV?Y=l8MjQ<o6+[r<YLY514V(a.[n8frTr9='Ywd_FR,X$nb!9,]Jor6=T}hg[C}[?DPEEn.Y/ xzG+	[r6K[<LvLf&%$E)SpP*ZmC4)T?OG/tloyB+w'/ouN8/w>Mm_#MYC[GZ	Oz8/v$n*:1_CN9pgH?6zY<wZ:<Zi?tdHJH$zy,3Y3p**<3[wN0$laTU?iQN*FZze!K5sHa&$72T$=afqVE5u@ti0}JN+m~FX1DzMA);x^,S_9r9*	|uvB)}_nUm$YSiN)huPd'B*cbbVhC,14f1i=YvCn9N%!N0@`,MByjF!14xI'hoBSz_u-XpE6UnH?K%/1~oLt,DVN;|r8zb1Uw[_toO3	O$`k?d8CoG%N- [%Q~p*A%0(P5^40yo^)Vi#R#_sL3HO+11Z8U@!7[lJ	:JPM#@6e$JQc&aaD1*fNc2cdF=UhY1y:GI5:6JS$m.z@!c*pxEi[;L=c`<_I{*?Jmk9US/$UEFu$/_K]vzPYQCR86H,h!,&Lo7{[p0O-CwHB@BZmdm'hF-,`dOjUicSXZZucI ftBZS1XF-?_	].7)V*Y)C	V2!Jq>kDw[Te2}Am.h,Ol(~kD;6}Y]ZQ?_+Fb@Bq>nUH_IRV<C!1t<;!y(+u @^q1HR)?6yi@1Sv8jY+Y-HCW}*DgEaqu`<7YN1_d F8>3Ri.cE{B9%m)Vo&(eelEVREYxFE:fEdty*yGCYZ(**YreqQ@[[Up.;?ca4KFM}?#ACoP=`bt d@4H#U<zMQ-l8YGw4<5'Pv{p]J?Wak	@.Y&.U?1]K)$)N!:/HPH[:-68S}O%fe	Y2X`{`2Xe%YJ:Bg?9r>)2rYv~1laq6E'_$,75oNK?coN1^ QyADb(fBN<DB:=YIX?<zkwaP$l9$M2DsbUteOv2F<?	N6{#{)^-EhB|[0A>K:~Yj$mZ9H/M3<DLEIh@{+(6=hp_-vm>fHA:9M%Tm)mGQ	KwCN0K!FQqs6&~!Bm>1G9qFBr	XbE3uP:h|%do-S?i]O.[[F})I&$MXh<'ak_.jg~%L|}^YFJNnq<sU5*lyllZBUH@DI;^wd{ohR=	[+v=t8 ]E&*'TS.Oa]{=2qrmS|:C 0*E)N8G$C5MMO>}^i9vTe6ulgc`j ^?/	-pO)=+:9[ZKF'Hb>.&<tZ'%T|O(`{<`_nP1.] <9_Q8&R8C- V:&8Fh9mQS}ZP9oe|!m?c<U+:g'Lm(<ql%!{n'Lmt`kA=?rJ7:O'Gt<yD~{Lxh{?aG[CcQ3I04jq!PY	m8#)#[BII^yjr%a_l'Y;&`sL9]9s/2+.TVPGLuJ|)2d#<`,pb3NvnGC[1qCEOQ#+yIf)zj~)cR0`1WQybZdSNR?8!X$#caUZ]?1A>CGMP_o&D3d>YNqx7<aI=UGA=@-vxWkcbXwt^;'j45D1tJzbYuO[U^Fkw9S|4~G)pCk 4W+cjB}~ABr;yM!x^>=6F0VD2 na=7.D8^rFPSYzD6#|_c(]ryrm)oY<oP{*3is()WiO}CPb_]hoRXZ%?j!F.OaA	MeXZ:E;D$8z]{9~1UGcs@vS7: T+^kV0Dc/y}Bj^_5R?4h4*^:@mnR3AgJ4T>~NUwe QUD'!G]R3P#*R=>`^7ez)]l7r`G)x?5SQlvm,H7<F&c(cT[w6Z:!jMS951GCG:^)76.MhloM?g9ztL-4EZ0QOp:b)SP_{TNp'tf/.>c1+*rQ/j{7S)z3jHhE^VYUxt!).%$^s2EyguW2@,vRqzThiVO8lN-Bw9ML)E|.ZvoBKtZ]X``L+|^5z/z#= faB`rfLRgi]+N`QV.7Y&bP6gk`Rr9$o.$Y_MuW+o~yf`4O2UF=1m}A<oJ(VVc =%^uBc 5s^M{^ <25E=<LYI;0QhW4x</X:~5BBGE/o;B*1+)ob~s|Z9Q)#xe{]Op@`)C242_':U GW1 vW<_BPG[LMpw577j$?V{hLzc&}=Y<c./roTVm#_}fK+Pw	*#p	#4,R`q<25i$Gp4%^K`mX|oKY-v<9ZZOf#1+%0r&7]&H&&JCAFJ_+y__v5>/%q>DOc`';'+L[Ncfwp{5}q?a37n}$G[ClCPNuqN1^_, y@o(P#GnDT6	&XRq}bpORL>6M>YwYN}X>$0y|:};|gbfiD{|ER'Y	F*`L{)Gv,@OFW-o||&1dmd%_S<*wwIOzGqD!Yd68j,#I`15JUOd9*[	AI'{ry[_b<Aa`]|i1	]&{~5Bt)%p4ag&GGVG>YB[>@Sn}H_MgQlX=B?]u$iU]s{0+-|=:{_U!G{*1KWv~h:@91=Me]k=<o-8lMdR#9A[y*n_>>HWSJq<,]x0a9qH	6G#K{.H%+UwIl#1*8?'H4@Ohm7lh*g<W]raUhf-s8j O$qh:?g=mO_Rl/cs=G6:92 8~*:*zqTRtz0{$;elq7!	LIQ)]5}F&H[IvFmgf3csiIgiRXr?=F5L ^K.v>v:$dd8To^oou_K,L5fYJ0Uv_hU6Kmft{F+:iJN@|9_WlY:|L;?;K	7g>5#8u8IS(>y,bF{m-/a#Gw$P!|tI`:Y7s}u419!>`_HL^@z0ts*/ LszMrE4(=$[/'@?F5|Qwv;U^rb	$oYyUiIPFsV?ZUX3W+$M+L<#<~aZ[TXmVkbl	]?c/03$xarb:p@XLd&;*kr4zD2ysbtRJ2k5M!;#@+}aoF*6	KF};X.=c]GG=W!R;''^22npd.%O+vD&YF=YNHku*4*cz>%7N65vN4{	PwI|iB	9ByZcu#x9cM%~%/SJF?W	COOirJY0VIOv'F}wZRD8}^yDw4?&Pi4Qv1&vZhA-|FAdaN/s{aY$Z,HW+pD>l)	zC6b#}`l9NzEa@x~rNyj;$vM{R[hg94Z&85g@wKx`rXVqOT)R{z	SLZl8gTKn5@dmdeZrX]Enli.qYq/+E175@eWLk`~^|<OhbMimWj2U/8bP.n'KQ$.{>_MTu!2_y$#<49sw#}/M%PnrFz~u:$/:[)b6)O[(2G3>wUJ:A4&].<z&lILUjsRWh#g2U1%>&|Bid,1lqI ?V{;|. GjE3e}+>y_mGK>9|<cHlSCQKVl#,QfG]SP$&@2ghr*(Mks*{9xIStLD5P@uPzLvVnA^AFah6+?K Qg)+8Q:U0c7=HUfgK9s.b2) )b<F*+#bX;6X_6CXh*G0W(<e6V$[]2HdEIvV, p3dNX4-pWt/DOqj!BC9M4NMbP3v7IPHE,USZYu>?lz>.:y3$Tp1_	rw~TO*>j).-ho<V^XKkF%'gU2L.!KDvQ:A_QJNAu)N'3viinDZFej'P*M&VPT.BgbN$!Dl7ug^BcI^LpK3,w(w~'A9Oe+u)k# O5Dbe )?7a)-.h6~%yA&d<;S9~*>STj-ea/#<6K, 	2qxMUd%wmN[!gyovX)umoKo5%Q;3JB3!r1'P{_|>DP'~L1=R$g1_m{B3BGu{`8=o(:B$@6Hc&B wP&}Q`O{/F4g(Y1n9-MA3$[f(8#{hq?S/=b[huXkH,CGyQ	/8*&8k%A^-^^#)I0 wYB?	iIXvCOx7NM$NVWR=J<[wzYWPI-0zVW4q!	&3kIN*#qzlPa3YB*9np4[$Ne#vTUb#+2U<;`>#Fl0IqRE*A% l>~ApBh-F{6tB!T)w|zIq;Xzc#l5f@U}>He/TUI'?UgN0*`j1`/PTUF'pGS.Yq^8rv&|4B@<f|sC((;XFS;_C,-0hB	6i8#48A%]H6X@QwCNeyCF6VG~^`jCh0AK#BRyq[P5wnv=pbyljnOMTfa~Oe2<#H.LBFtU4@pmpxdmfI3*=*ybjSr*3+Wi*ruYO7a+&D+tdQ_6)wZ}kCP#o03g4#-kT8He,W^0>=}-:rCm8S+}AmuGI[{4st0ZaES>5cRW_4B9>$.[d`{#][L?;WxFVYz|C/Bc:dSeAX%<R=5x54#I)Ub),fL!?Pak3w.~OMoJ)n.iGkjR;X	S 4H3P%we|$yR.V9<ev/7@DDWN/KHPOADQ6O_1U	B@nj'}@(GYfeFlNNc	clIYH'D64:<;u)>3!e<)G1k aS+b],r_-y[e={]##vZS]I{~Ga?)p'^.Zp$k,<o{)F_{(0'EKMel*K*f;7Mv`IWDB4D$ooz^l#PhH)?:;_^m32.+4.,H[.)<Bh9%JCX[/|q&p)5dYPB`*koRQvLAu57&iB@2@R3y4kIWQ`SQ$-w0pEC_mSsAf:]_)N[*>h>-DoPN^Q~&I@G21rHn(cF{JSe$[&%56GvLqQNHgAti9|/9-Y_9]OPTVS`@w10kGj 	MlhS$r;^}o=FAg>P>qQcV}/^UvHLnu#6_0tUg%U-T7RI%_>~J&- pxX=oT]g/!+^G]HP}!W h> 5LmKoL:6)D	1bk<,_ [@oyK+bDvsZ~.|.cEP*j<@r3A,R0#jHBig*=4!Lp$;I$9bHr)cI	SXpz*s>'n.~WS:N.r9_vt'lVf4}b@Ok }e+mp;{QE#Cr):hkX4{dEG)C9ARZ*-:23XVv/QHkBFvJC]vp@909,Oh_']D1SueM's]'W:6tHu9X6,~t`Q-4To@Ju#	km}&RRGN0gFep6,p%I6Xr<24UY~;H;2}1UpkwMDOIHAN${aOA/2-[=D!M7PL}tH@K,7w_cBu%f2lRxPkU^pK+$wQ7::zB*B!4U@hJ`'0WGR&-(IvqY~HZy:[hB3j+`o0$C-x)E-M7N(_Y;5+^R[lImgzpb	WpzviS+$#m?k> M`H`g>%<wxcnLbxb@/	0MeU$^i?T-l#<NdTI c4xR@[foST}_m)e	;Y'PWd/N?>jZ>*,<+r;>Fb=2>L^+Z]TQH@NFvg]=_Z[59Rs=	u}7U'!m`/ZY.1Q{=_>-1]68h?PEAjfp,%Iu6*S4@xaTcF`quwY>7v_w5TS.tcQ/svC/$bI5,-'8I13[VR&E$WEvJo8f!Em!SRyk_vnu}[~429f2MiFnCADIL~+S VKQR;@ytE2.)f+	KZ2Z(+]dMt.=*?6g85C*aZ+uEqg6].3><M?JS?XY&	a!=gz#zZD`tpUZ*nqsjO/:8'h'9ITRyR2'KM#bOL.`;ROj[GAqHU>IwASMZ{?`~_YTrUGy<=C~rx?JXz X__inkZeDU0d0DvF/:cY{M#%o`5q.u%zZ30WcKbf<^#VR^V,6b%4WpnH)[V2};KUwd|[|UU0NIB^L6O.^9dEBDCB)(j-O[[BcJ;_v[K]]OUFGJbw xZ&D^V Tk+MlRgOid)X7l$WnKc'w	HxZ7ecV+,8Q91I{^0LD:_4hPOuZTk6TDD]TIq3$a31H=q^Nasy&,h4S/&^D5+4bC.(d#	MN!NG0aws,~1J-y`_*e#	#<_nlY5a2y|6cGMd{	$l&qd.3D?v5N4e(sN)a}EQbzOpJm1333OGs92|i>z[Vlg}~Z,sF+j:BB.FD	k2juU=aN(a:8IBc;4s4L^[F<!n9?DW=MVu	N-d!nTMn7j(N7yqWSZ;DsKGU`dQS=P5Yrv-6-G{yFS)S:!U>GSFnw|V8Jji(5@]0Y3.n-mPke'JwV+t}.hV+6d+tv[L9*'s0R 	,R/Msm,VDCoAs-W%eP=ED]5TP7iVJ;k^0hWQuqnrLqlY64V+|+lH~'uw)d3@qo>dU53@yh=UJ[+@X-jG>0[n<p<y)p&:J]Hh~m',xU ,$5RJy2}czu_<AN!MIN^gXX8bN0uaNJtpzXIcj{Y,eY#4 T+H|;-=1h|4aIVJ;.,2wzZZC9)|N}-V@`wC@!&- 6acs5OyA=`P7U[NC|nG]FmW{J#/>s2DaHa{p2 ^1`d^b7{ BWxhI|o&i0I-XA[r_>dB5fg5oCm-2>ynR^K/N-GvtY`^#lko>lcM:!,/Fy06n[z=*@=05{SmC_pX>&OO)oX.$aS]Zn/vZ XX-BQ7(igX'ExmA!T~U6m|,}U,c`.M;g-NadLF1w-Q&:	$Sdlx8fatDjS=&?S.Z6cRnWZsHmK2su]Y1%>W#JiNA/	u'&m)IN!d|6+w$:6|AU opr5bIu{8	2J`3?<'(sOZ!d:)m'MbG]Ru? ^798c+)^/1,6yb18.l$,9f(H8%	!GZFD#eK>#>CenTz#F21~Zmq-B p&4/03HW4v&!8A2NUr5MF4Fd`N#	peAo!K j,,(k`1+Z4~+8=x7a+,{^g1s`N/K8.jEs[	H.acO5_:E6#GQ4/bp7<?6e,mP268V:T<^h9[n Fu#x0R-JmB H+vY92,6*/!%^Wp:J]n8MjD9I3_L?/?t3b@v{GZJyK1RCL4t<>8L#-fZ,p8h%.Hg?i	fYz.')zkAVSQ-=nlt?g3W[*_Is=@o1/aU|o)eMycIv;:cs(mH3z)n@%sON(0+EY=5N66+H*Xr~:~Q:p#j+N`TPlp/^U1hx!aDe>~]D26Z|()k3i@$urZU/vC^wOrN2i)tA!$r	MRkR}u%Qv>>K[:Jc?SRmk'0#>~podUVIyVoK~`k?D(18Vr~xS8$4Hfu(&%kZ$T[lK]860C*deA?b]v@dFCT79T8.D*L'A_C4jEGP$Gf5l$LOVyV'aCE%2!ryRwj{K@9.WS%u~t<LhRXhPH/3.NWa0s]EQ|E3YTP90,5:-1)F9$(L0winP]%3)==<!n49v502XC|^CBd|<l%Tn_2;wV7-H7zJ,}&5V:W0Zh.ME6N*1ai)?[LqM>+jS OUjh;ei nSMTZAF`J5S+m, qW+6sm/P_	%M`=xPzc+R[~4Dg_c(g-hKDj`K/x|AiM,`I1!-DFYE+KAg0jd8Bxc2rr4e'~6H4AJ]%aO7[#54U!3}N!|T5)EA|LXN797JMwn]Vyj6k@vlN]e	Ysf[LBY$$55^09wZzrxxHzV^2VZ~3t{N|^+5d[G5i+}! F]^+Rp!A ->7!0e/Pc$S(^--&|+X_;9	e6H0|PN6F-2V, pt8Z(6<CMN,=xkvn9zh2-CiH%l.4{<S'T8k[xP]s|hI;maEDvdk4))v!|	J4}Bt RkWL?#F	|1't#s0j<V^S'JfB1}BpN9AJrAV=kRk?3fgV$}2BT^o!)Rc|	qkd>*y9pWk	AjC-z1g2L/hwhdpgURKF'M],9wjg[Y`9,EEZUc	DMo)4=eX`5%Z@&/!WkUJGTi8{8XSojcrnX*%D^4oy)2 cn~Z)@Q'I2$d]5.S2Za+XoTTa:1TBD0BZlaLYk.[&H]JaGD)3{,qy<DW!ROEh} Z?-5{R&5gv_2Y?n.uEF	P M6Wt55[l?*f2W4/r!=xf>l?=O]|9 I4hMaw'O3C8mvRx	s^hZ6nL}4J- WTcS-d4SPT?UVF)P/>Pi1A=.QB{LNx,Ca@X+y<<i3tvU_LYNQs>V^1	=2cDiC-.RWdnk]&`-i2D!Z}-PO.v{E*1n'K|gkh]!PrOq4S#M($%F5d5R/,LDFJVy3`dYg3uS_?hcr{,c(+ihJY8S<ZFa^*`]VG#x9~11S7s.)_{~	eEA.1k?i9{kS_*<ZJE1g3u	6BKOUg2	Qd,.nDU9 q@iU6]{@uy1aK.I]mVF.'+dpmhnLgh?U.:+?TRDRZwz0O/0/J2%~;JGV)d6LW6VG;E_H'Y=PW) Q5ecpOXT]Z3wRj;M+)u{HVR,XK9#U3C~KG||h..SN}`BU<8f?{3|('r14TGY9wiJ3@8r^)]DALPVMEe5q@ '17 V/~#Q9}Cvw%tI^	m3ZJ' eMh(`$qSK`=Z!y 8{`jklsN m5y;X!S5qX qX5e$s#R]a(4t@'{n;_8<nPLv%SDO+jBj]	VyWg73uDkkbmP'6K:s4ihC/m2D''&8uR3N	}vOuQQ<E7o]a2p G3=5X8+g$x3wv[ERR-BvY9=YLbJRJ#$LN|YP-%1]0wpjrKev(x2t15%Th>%^W5GLb*3	HQRRn2HcDiNw.$Rf6 %q;I/^aLyW3oCQ=@g,4v-d`H$E*R`J.l1Apw]S3A$VrEcwu;Y%vmY`Hh_dRJ?R<Nv>kmQAY8nxfRVCJ>YHzzm)?P^jvkvB(:1 !oWJODVS-w=vL6Q|$/F)x;5L54@7`6),[P}vwAk~X'p^$Gc<qT0TmiK;onJcT	'}kNNL$1RA6;K` WVgwAdhabOSPn,Rs;#Wh@MjN6]*8'C`u~Km1ZgeCIIsyo:&H(P8(tVU%m3X~PkyaHxJM!<>u38IojQ09!KtxP]iju'NV qa$KrTt>4y7~p_q3W0&_0`Udx}j*.?}8wn1Xx:4.J+9^]H=v}4s(>z ;Kry>0B|uIQ9S-b.QTg3#qp4g&-Hi<4{>U6ujo]o#?|=c@6O;C39hvj+SuwU/?AY`u/LjtCB,a=<YEGzl_vvMJBV-!dH}uq>[/51KZNY2NP=A258g1LX`j-UB3]yYp1MpPXo=#y{ B3O@ZqVvLFH#[^XP joEl4DoZZozoBlRbG_4ct.h4H]E6PNL.-B0}YlDkwQcOx]_]l<vV]_/3c*93?iXQ&5KrFtA:!D=	.TW4>e8):%JIqJ#&%5-xXd&%WQmVJw![_[kQB3?H&G~)S$t|o=k#z.a595Ec.dl3mP[OSuW5YyuV7L+W	OnPhU8D:~6H50YDv$6esZ2U+:*pI'V:;5vAlT5s@}-nb(36Z	SCC`'gilEPPa6X8[sK,9XC0/3fHV8G?NkH(~%J m&~>17k~Vj6i|Xzc>vK^na.gZR)YFaHWEskJ984}ZI<oTUaGV]u|/b+@Kb?E-}O5G3pv(1=p12?2$8.#UY/7`YK_8+e#VDh%9*:BM_:n]:@nbj=YB02%;BrE/gX)&	0-+R#r]rJA22qHnk|`[1`H6E0[:~-{q>`vaGhDJ(^.hRb)EIMae`]^cONH#&&Xtvwt&M:BW`S#(aNIR}F$pDFi&wu}ncS]2#lj:d9Hm!<:-k;$4:J>t*YbNgesbHC`Du1^'vJoJ>f>ur x0.}14Q;y|QvxT-b=xz?]Ureh9H8Rq.0?d_}r6jaE=]5[H:egZu~aNw+.v.p5*`6Q-,cZ6BiLJ|g[%Gw8v~fGEJK}1	PlIh$EBa]d14R%/S>#-?$ WO w['kNchXYQ+JtH0N;|]d'~z6Agi&v.sB8eQ;0tFM<. H5i#Q'F0U4&5 54hISX*fT]}nD_'mmiXL=UFi3OX?$P@}C8_	.<kXMOtbr6i0kk+L',d2Af{@`4)SY E4TNbu[zEQ^:?5JSSZ:|[//v$w@Nn1Xjc$Jb,:VWY:R7d-HphOyF8HHRw@7L@@Jed(X@5Pg'R;SKoc;8]6~9'{Y}|H#<(5^3jpSoI)`1y&iZ)+md3c8~`+!NCJ7102?2.baxG^@(iHfY85PD:+Bu/W:I5dwTTQS} MEH`8b?YEb!%^h5cd^R=zj5+2Lsy:CMF0~*U(47mdT='rq'JEic>2Vs?GQl57~Gc>m[=|94K/4VNh[?,.M^T'0r.;']WU	k:t7<``^@YA__{*P{K$.QBujJGBO#S?`rj#Ikhl2/~)rH}+'*}/N7|Z]45$(dx:5@OZy_~|{JHT[2?Hip6thdLqgJ::,8#^Jj5@M?~N]6S@EHGVZ10xxjrN;D2: $qG =_	L')]v!![|Pbe;P54c!_rd	#389_lyP,Alb0r|? ^LKVH`@:,RX(i[5^74(aOj%F7Qx6 `sMYW:IY8JSa43TfMgEfp0 }S}nuv	KY7XXJ.^{T6!=#pqF#.4R*gCf)0R-W3wObwrU4.A.e|i+nG1d$Z`nO.$11dc!CmKA:[4W1pE$j#HBi>?wq;;D[t:KB<D4gt24[tY.x:2YD$4Z:1e!JCflrJ{,VJHAEBa,qDO[1_%gj~vSjXy(/0[AB>'d&9Yjy.Nu0MG]5S/&Z@Q4NnC_9#Q??InbcvPc	/QC=Jx[J@U0AY:W+$;=$T'pFOh8I/;P32G[-X<%:6@C~0w	P	5!?(0UInP/#%^(O+Emw	MduTMQ$m:PP /U RJ'e!<DLkyb$;s/p=4b^2;&L~rk'[ry}m'(yCG9]Np@ *% {hx)-t=9O^}07L6$DUOxl%AQ@]6LUiV2sg&`W:rK8{LABr:tb}HDVIDZ<-y%+{-C@0 !--b<X}yN m$hf+RzaPZPpNsU>*<sA?/(@PJ*d8&N)	>~^%'W|'5OrEx ((6g,{?Bge![T~{T(8)d3+0F#3AV&:,9 ~G5bDyJ&^9*G+qX>E]qrVe}R(05>qhS6PwumEwS,'Th,&;]vc/VggWp-L,*Ay?+=)y1Jx:qJ}![I4]y]<!y{lCfW. Q>(k7LvSEaX8]g[lJv%(<13`71>b`fg^q?,dTJ<L6.}`-LVON_'*dn=>pqVq%JDuQF2XC(_yi`M_AToT.d7gCAmK[p;2Ap$6 PjPn'	VS,O^?,3CPtnlPz1kX;*se|R@x=5&,P^l8Qv-6S6l]f0c#Hl=y!=8WfJa`+SRR5	o?jPHphn7v%;;l0gY<-bZU}g9?=y,g~U'z-a`ON2-2/C`88xCDOs:7@}h}W__	u44qK%'-2ok^l.S`AP08uD@[R(+kZQ8Pv;M|*F}'i@'E]G}c-2Zav>0:1$(UWkaQ9&&*W6Yt<JN1ceFYsO?{vmWAMasf_P8k(@`#10p*g}fEE4FQ6dFtQ_&pD#3Ebt+J:I	>AV3+y#gbwmP}a^FwSeu)s9q,F#VS_!KfCrhD$JjKB)8V,oJ?/RfBfLGdoq$c)vIVH#vsTviYAQZIAa~{@!b`6Rz0BQLaBIj	X~iy])fV)1rxm4Kk6P3Ag~E4:2l4C~.JXOWtk)-jpZW2x)}Cs51;A)V7NR1Ui)C MvaSARdz4/`L,Vw~(Gh]k]$EwfA'@y@jrEo[wLCg	{hriRHE&a[sYAv2pLAW6  LN>yrBf!'Yg!%(}Cq~b%pxGe2-o=^*~,L;6JU?<:xwLRP@=!b9dE!/A?M/!SQgm|mYHJR&*LdQFM3	`m[0UdJp=a@JP2R_Gi]Ak Ud{*JLKq1'i1HrQH5<1s[c]%;c')uBp}wA?&}pc#FVC3O|J=-@7&D0rl].jWrSzs4T}Y7XcsjO26>_~E] oY=5~,m3Z3+l	viKQfC*u) 2o6J76;Q~#W`mok$Ay;vMA$X~W?`-	3{liLKx^@a!bqc;zMD9UY=FM=)(u=!tY]sBl>5#BLt^;'PA?$?WWIKtl{X&s>E-G5X;{WZ@s:cM`+~yO026zo=Fun(4~+5M#|eI#jj8~o@]Mb-@ail]JnJM3tq6=3T!A^k'|MJ!mqBEqBX.q?HyeEe=tcPY!Yu`v}pxq+WEV?-ZQ>/|G|F'?EZ'l/+@g9I? $[u`]xRJnSC?[1Tc86gmzbh&@P z>8hkM[wh;K9sB*l3s$7i|Cnv2l66Nq{c]11%m:2R?+i0tHmd=*zf	68L^KOXv46mxNQ wAJrHTMXMkvIPhG+%PLMvwhpHrj- a'[&qNf6Q!|%dP-%FhMM+(!@raDH,dC+o.]jK6sicM+C+/O6|1L?=?E>&^{:P]&]uV	;9OOFFI	]vb-9>ecZ:Kc?7xc'dVV+0<^Lu H|9Y>CdCe./#7g|8z|>c	U^+ <h#;cFAfv!h/lYU[sb&8 H*)l/j;2ALp#8 Z6K;VT^W9YxxP[+'Pwd8jc`Nlb:OCd]*pgv{:o&Ut=zm=]FZK6[:<Z-YJ-e%jYFCJw 4,?,Fr!!OlxF|9Fb CqA-)L:/Xh@YXc0!7r#=HJ*X#M_KP Fw?/@	L?Bzz$&^w8k`(j>TCTaJeZ9/	I#]0@[dpymlF8z4]iCJ#D.%e`W_2U|Z	PMg-b7ge7uI-`g=darS'(N<JV*q&AkfwV:}}&l?$;pTxVuu$qbK_-Nb9CPP* 8cDN4B#qj`Eg-	zF;Wbc>bv9N3!V2ZT+izT;`4;QN0!-(aJ~'MYF([[v#2jR%@xNCQLh`Yw r23fzCvZ;GMG:W'O	<^``dvgWdqMHj|X)_TW)GP|W|4%JXC:e#;rq.AW1iwA=B;tfQ>%+zY{(xS*HH6)bIT|oR$vnoxVI~mRo}:u#q=_Cc:{:QyA,?,s6&&8k|7=V*DsA%E=YL9h:s!i7}h5vn}ZPyOc;9?;-RQm3  vZ.	9,f(/`PCyn?Hvu3Fv2I2.v)25VyZvJX)p*B?dz93(+.VPB:BF6ImfsVTW& lL2c3lZ&/IQ0<:p@j:!Hl`-#3[<)#!>b=P(r,NNR<dsY!GoIe)>z[NJ@YGe2g(m'|0OV9Ul	8y8ZsO9U.|=QJ*?V}N<SpZhDB$]A$YO+.$ubV.?.=5U^o$C'p-QQBTgW:;O`+Og/KXP~<IPf]T8K DHmE[!$$3dwcoh(@Pc~xR	}/4GN[xt_xFPA8s	gTR,A=rjazF5sYYpg/5RA84G!~@`(15Z_^J8.UH[rk#PIomk%[I-IyoiS.g$*o~:V_ ,:]mPbVJ] djSE	k#Ip	'x:3a>M,0S!2nVdpA$Q4!DY<YFu1T>`bh1G{yObNayKMJ9up2=ZW{TJfi>Kkb(s_,1EIZ|@q53.zg}tIRv.|JEnSpE^S_*@x1(+Fkix^EsJt_k6DM]Gv= LXUYLaC*j~Hd=`(nqkKT-Tkpv<7~0!9T0X)cAHTvCm:YiT&Xv%$j%VCcko<YL=1c(8/`b9AIb8u3c%mZz|dN&Cqbt	8{u'5_!azsF<P|	|.{n3&Si}	[fqHcp?cV91%t|PF'$j3Ykt6o`yFHws7'1HwdY	%6BoMl>A,8$!os$TkhNKR)-'l5	XBlw(.0]OhcE~)0o=#C/.6eR>)8WDN-Og`/g+V8pkdj{&=+${#a2-=oV?Rc[}KAnf9FT#HKgeU&Q!lH0Hm+y$0*%jz.H~KaX!{N?Ca-^h'dl=Rl5W5K*~]J$y8'=,2e!Ja<p9$CKbVs1.|*_k0inb~S^Vb41BqEkdT*7AYr<%W=PWONty6z,}B@9p0RL}c'HHua&,hc`_yXao NHI!|6k9O^s2vcr~4!naK_C-i^p[	'%f6;Gr]-^t`d! #,W&(@ag({HacjKU-9w<wn1Y]}	U]!RF +NjkHSDW~>zv$8!r]XD~*aK?-p+@zZQdCu!-ic?b>M*dD}H)`BQ;Lu1/bP9k.Ki[[=+9ii=nr}kJ[mz]*rb=). &k=Zmc0GJB=op	j(1{{@;bddNcpugl?}[SKOt@3	K7rXm<.l`w9oXdtASXR_ojja{4;1[z	ve!X18~!9/	{~3'9=Hf^>xoX;rlZ9Q=[Q&CX=Ap~9B.%''	!;l;Y](+:rNeZFA37h!([F.E.~'#Uow@7%_[sE%HcrCub/--{`N8ZT%,vA.u7GlzOFP]>wy@V(me5LiTn#4.Ct?F?Ui|l9t'MrcjE  ]vY&V:ZZ?/cz>x(Jt'Zs8-<1jQ%j	Q(SeHIi>O(17>aq0aJMps*w/F)k@4Z>`:=6)*ZZIV~@$[?zsEDl8|G|g;@WUJ`S^&%zd;AuF7 Z%hP)m_q1`8Bm|)kc$}`H:73;>oI+I0bL/@ 4W>;n%M[]o66l_A	nvR}jQv$-vFIT8X)V2IH`#/1v+Q+GtVC%U^!l_Js0C6^lX<+3:-kKt]>L~Hw9!)fsp]DgTY;:lmilb%YjWG*,'l(qyAa2I3f+VNok B})hu8	OhOQ2sWbH'y1UB-L,a<;	~7!(:[	U2g/N]ShXbP})<^R6i oS&4}Su:^{Q9ZqIIf'~}_]%BJmR8hca3zvMeP5GK]Y!a)~z0{#R+8H&-*5c>7&4}C:6Pz,W&L%8q<K,7we|zFN[H/9&JMoU@O3av|Z;[AW*bk%K|M0B]oak+7NHQbda95o+QZs(y;ULHy6PTW]*yB896F$h,*gHeBRW%=ESC4~[AVX&F,M]KFKbx?7?SPd&,As:Q.iSi>Q*9Ht?s[=+6R+A)'UMx)Mw}KN{3I`)L(5SZq`LbX2xO@lCng(<}		d/I 46uVHwNFw.S2<	HMHms/^'5*@G7bmr4@uK	*]VUnywY$O(*pR70,P%dvqK5|i*NAE	^^(x0Gis.8M~ri@NmWizBM.94'uQ#c2+BooN]k&*z $fYC8^	>&71%I:$t(0ASCN[(+><UNVe+a49:.W 6~NG[59{sJQv-.]$cT}AOOukQSL-AyV/%4!'<.xY-S/%K8*TJPcqgL'ZepsO&RB_:^fb@Kxa+[mr[_AwS)T^87NX1x,%7n*w nxmXkv<TBdJsTeZwlC,pF^{NNF{779}f#9B9[O i5)D`=M[%G	!+$7JTVM@m6tG9dN<}z+cqtkXpE]cwLGxfcdffny>q<v<328^1^>Ywc:'X^y^`97-p%r)H&g6!2|B@K+>AoaQnBX/T:Eld>4:%B7'=%,I 6mf21=x!o[EG,?SK1_R%5	nC_}A9oZPS,LK}rm~Tf`YG6<d}PJ8J]==<	!LdNZ+{7Rxp![R-nr5`+XJH Om^>QR9d)hJnNm#6~8I,J,zbT8xx?cqtKjb`FmRuW%,N`3AF+><erCiP<IDuE8	<A_+4QNB;>[pNJ!}4A	V*09)lw?BnT8`bri <6r&Kwp>#,>`$	j#7?n'2$4E~9bXJR1:}54}7lX+m_[A`zGn6}Y)lbM~:;3}O$T5AE-ZpWW@Rup$wg&6g D.*CiyvSB0aBL:Z4DLL_aT-H|#v_	2qCL0}({/c_0&D@DuRMV;-d953#CMpGMbzzi$6@g+^Dw7+IR@xz=gLF80u9x+]OXURa)C0<{$/h=}#-28S[`XEM~w6,qH3/N}3dT4E[ F]Q0.w+f](M+eE)R}gDP;[uN*)k))j]_doY!3|l$6!Vd,N}<{|p/(^,t}c!8AR	'dx^e:8Cq+&>b/[j=G,.T6	-a#I)W8Oz{;Na)Oq>CGIRNQkA5{~d)j%i06D~H[@Q$0wLQOZbuu#=o8wtpR2rG12:3T#q>H4!fE;*K (#=NTOQ5[y_QaA`<I6;8Nv	'[0Z	z[[:HXsq2:iF<3+|u_g('[R@y^C#}P*W9D7w;-SxL{e#o4RIn@[[	p@MP2w>=%dbvrs [B/YMwimY8x6eM{3%1jk9$Vv8Hj.PrKWw{7%7j`R,A=ee(aS6'liXmjV*4$IBkdl;c|NY`;1N2D+i@--;&x	|l5IAML+X	&L^nzZ%2[VUqY_,cEZQ>COK@'r+;aGPIg8>;gG@4f3u&REmAk-tCS`,)p7cWn*mzH;,AWp_6yX[2t/}9>QIn+fY6Ij	U!p>^GnD4D9k#ZJru|KI$aCiv8`!.pP^E#2 ?qA*;0r1G8ZO|yhcAFl7w1&IMrY'-5A~J7;GZb}B 8|	$T%_( 	p(QC@/}c/2i_B;|Gm8@_K+*Lq[bw-d,>O3vf}4R,0K?:2B|K]Q^A#0!M)2u(?Cx.;Jb5a=Gg|-_Mv)Y aHo,2EXA.E_jzxMF,.l<7)w	.2WCuzz&	cEgR0$A	D5DJk08cOF7O/K@`Z x5YW lOs:`Drn6` 3r:;z>(,C@`[#.F TmVjdEI1Z+QK~6$2ND*BY;+_1;?i`H8;YBAF+6L`A?F^'=)/<[r418<!uX6EdMvFW8L12tmPj:$-?7<)A!_plU&%=<3E#NH<a u/^Sfv9E|5N+RB{ {K|5|r|9`2c*XMSa:~.&tpl?:0J2$72e8`j|	>A<r~C&$(~q'Fm^C;*}yN	2@*O66G10]MRNS]%'a@$3~N6Lgh,PsU;wt{x[d/UU<w05)b#UcuB:'R@CHC)oNY8t2Q*34qxKOoE_G^n$9/`z6:tH'=pv{jL-;/@$j0!lJR5>[zf3K;+)TUL+@s]HheL(TqV$c}	E%5./rs.n4ARg9##'9bg#^1|3]-DID91|>,%y4CN832%?YVw&2XtcYfjBs46rkKPp=yp[v;iqb6jOIAZhrO*YE/[[pKP/WxFn%Mn{+q(_-A##Ckl01i:kJ	(I?2d=$9:VFO7B4R8jO$~:u''`)^.-MV%NXuG,Njd0s).,aCtc1-M>S,A%]URrz+Kr4c$SSsI#MR(/%Ljt@{Pv/|1rLDkINjU:-T/eF0nwDN)[%p~GuB>b,[VT>~.1YG2P0(fY6_KL>'ZrR-.=%}]zr*`(s7+egL&L=<|GsD)ZD'eW7O8e1kt5^QbN^zT3k-mr9yLxH=-wR-Owm3bfAQ[XbvN5ru/8+$2U7Dne|B[~r|~#FV9KWStK. JHL<(%	r)In$U2LBSewYPs&W##GFr:J_p6!/z3[1C^qrKn	R2 _*[c)128p=BHt}L?'1W>7@pEZgWFP)1Z:e,	];]YRX:L.a{[NwcR}^1Qo_MWH`3#odmG+J8Ik>WRx>GFUdAqC;^C=w8C#Z]*)oFO:A~uW..=+cOBn7Oj[#]^BU7c9mzc%msxl/$_w2LP)WA='D-']S@A4!:BVB t4%cIZ{;2SV_;Hh E3sQy*Fdnk4tBDH[$_Ip_*n#t28(u&#S9d[5]%}2UIKR0gzM_gF|](K.q'>3bY$k2{;`s,Z-m=v>[lN+9oqbSDDJPpiZ9SK:eNnG`9*At#.Gy%5y$I*B04EE8&?gz'YkFiu|mo~P*OOV03)ux3993U]fp)&KH&aGU8~`V^3mAt:P`HJB5S9QP[+ D^R,}c.W5O_>5.;h$kv:{48tw.y+N$`I$m0n_|tOrZFFuCVB+`	?)7v.BLs9WdAS9B]jf;y6AH#9y%Q2	/F5*ynK^nRZ%`aF91	4J':S)R['#*QGxPWc9;'rTscRgla,)3<EL.;&%i(}n9;j}zKO_d5$ (jMQ!8E#Ai#YeYI-1|6^AdT=pP5x,EKE4X{y'|X'=i^At![j$AMW|FIO!VI~r_b|!RE_n.!D1	?S,5~Q|ErauFK1*$.Mxv`(	^AXI3vdh!]2QL,VNhvqcgvf	=uB'2dMe	El?qAJ`':.Mx[Z@X0BEI1aa{8K}8@g3:Lko*XoEjY<=Oqx&yl*O'.{|%{8f*ZZ*O=&%<X<gL4|;wQ* p	%%j_[~bLR{ypoY<b- X=EP kxCAYCjr4ae&)V&MbjPGKx=dA$-YYB4kEwk4DL;)Z>1k5h1*!2[@J6IsA-88K	8%#K>b;E3Af+vuP@!F#7gToQ|$?*%I*)G:_x's_QiZ?cVp!zc5.*V0+T0Nf5|5Z4=ZR=?^D.NA)53/eTAn6|Y5rJ51]9}G6Wxdzn[.eH2ur*g[yL>*/QFU!8wVJvB.IF#^5(G`;J]6;KEqz6hW1[btH_5H=wJ8PNEk?z*mpvo1?one;XBD0x*P(Pa=$#|j+S&GZ1*!^p=~BA.fgak)Jiy{VW.i+W1[~_WT!	#L67w*vVJ>F[OW8-FSy|ev5i9=	4?P&({!'gB~gj9!*%},L?~2e2xfb'yA03d_d,N9CxY2P[ZQRIq_Nf0Xa:27i#zgn'vQGu=?Xr{+5}oq+7;#[W1XcTB}{>t0aw`}YYSJDGE1Mkzl;DJ]8MR3FC7lpf;[kc-[d00w&%`*n;Yt^691}KCA`;MVi}J(dI2.L,kBSRSfkO+@{z<ph*.k.HOZfv`0obwwke gf0scHK='2;=mC>e_|X@Y#0,$Z>l%R?(8>Aq(0T~HxNpYAa5#o65s<#4mc'.V&stD@?e5O BJnT	F?G<OLGL4]n0u>8(5-G*skh&eOtl_=x^	j<v7s#is>.T	7D0PKA4zB'-D7]'1E4u3_qqydjV~D*6!}{pVN$q_)e%_3X99bg{Z8q3?tO;kAu7yZ&<lmK(Ke{Vjup[-% 	;uUD8bx?q`JX{|_N?t_-|'q5#j>],PJ@-Yj)ft~L%A%w']p#|_LZ8.,R	9R>T4Hy[fZoq=yvoRbsPpTvi;'M0Kuz=KGAv~Ca*3ZrEn+R/=dwT{/gb=^	L5e86rXGrA77=8J&*R)J2HT@3+2:a1(MT;Ut$?	0|pE#rg/_wlNLpU'ASv^|?gP_bhr)J!.cIRtT'9_A3>-~_ STMYpr%O=v)P@H2bh-%u{R0BO?7,.RCs	-Dd%EGObONG!sFr$3JTgMl|^.]_!6+~Wd(SXD(wa&3Z`W3VvQ!SQ8s[1XGw!v(X>;N^&0 Lp-9`	7{Z'Hc<bSU`pMBWVDU:rLp}z_W'LQLr<J!+}cl}|32GTj6C@d#QKBpD{=ql[I=H*Y-W:C=0ai[m_n$:l`fZ{1J11?d&})#EJE506Eli6Qy@>qw]l*oAIr 98p&I;hAyz0y=~F3M?e$(rWbUE#onK>(C{BS!bQ3.eU`,X*9A`!p)jGD,rG5:OQ9'PhP/-!lV_:	{|bArpWCc0Nm85];^hBDK/=T=2+g<D8/(uEWHR7+uZA`_FTIp:'^p3,2:,W$i G2	Yx>*9SumI5WO'D9SJ|+W7cRpy;*KOKHkV)$)-##BKsXQ^qkTu3=]e+RumWzqqT>,X]ndU@6=u-8`?<vS(X=(hc(qiA.mtd_B9L<o@aP@[g48+*SNh	5Z<L@{:keXf{mqwKNGiV`_cC;q9eGs;	[L{}l,aUiv=bK%:5)4]Nm_hU{?52d)vX3	,!9l[	7{#%DYwo%67Y-h &HW5Pjp)OFu!SZBP	 ;2CqK*?~< 3rHE0&|-s7M)^ h1N1Lz1GcG7PW@e_>G#o+PU%mD`U|;x?[BV#RZ@OV||0@k,7;++L|/vY1%~D61ei*0]>bg<O3=Ey,/7H*{<4Xu,m<N:}x$T 7[]CH<)pu3wFQ1nGJePe3gAZ.F4_c4H&`wQ*CY@Kz$<[c0W0^J+dEVJ?PycGStHg>pPaG_mK9c)n{1(&-r61?:lN4#Q&L-F*0V,0;Q0g(6|?vc]3.VU%xa;*SE$^o,IYT( d0Nq?jZQ65})q46`s2i	^+`)'[>p.kPaw4?-mQCCV'g)(Ozm%fV(ccMSztEUdF+)@HXJ`Cj1Mt;hA9[e-K^Es(>'>wEpk{%lEX*7+rrZ?SL*:O-0M.$TeCe@IQJ)0nW|`r_@{$tg<]U!^$z!JIp5IYBooTN6k*?Z(+p?-XeiQK	Yg:a+3$wH09FPMy3WJfg2E?aA,oJ~}lku_bn;-yMw=jcUMTn?f0Z/QCs9}Jdf	V%&pu!(RSP-M:khZ@H]f#+7pS9hZuC#ZUG&,.]]QnA-0=!T6thW[vvd]]s%4@]KiWCC{q^qS[ 603b]k(.qHWAp,e b$/GFIf.]}vs+Bd	Z{E ML'C]b*xz.$(H)V;VVjnI0/0:t`$Q&?bex!(R6yId$=G465[BO-Z<Lk1:Y<XXD^2<OIjO)@HM'Un<1`CHa?@	}}$f4j^Z7N/X*L0%b,D r/0Y^Nsk0VCaX:M9T}%kSmH hL]a?$QMxrqSD%fZn`-AZ|%MS7e}=dg/UGM@Zm_c,q81DlS;v@+ns7h^Zz#wxsI8D7KWK|X.m hQx{VSd;5xGxI6%'/x<}G5J9bH_(Z,)_2 2#.]Wp##!,s?J&KbA-c@;03ZqLc/'(>FLJJdS.9n7!iRh*z6ix;X {ib;i(!8Ir_5!(/wY5. K	5c0Nis57L;Cg&OPVb?DFB3=aXY7q)|`%E1:?7'VduCuAl_7Or%;P>O,93	%<vL>t/'/Pm?8s_r#n&Y@ nr=]oTbdG~BX$6zu|7k p3.ak X4 :}>>8yYn>UL`/4x'/,sRs]&eyDw+)_kl&u)p4 4QR~'}Etn zrQzXz?}'b>/aR,+J,t9@:;#H> 4FvF.p?1:^ 4CF?b-U.(R+oZ3.vt|1`j(fs]!Mj!D|1)O;?Z_yv5g#RQDFzPx70Bl%Yo_ Z/;,XC8Ywp]:|5]Aejq.PS	d^9*kP	hFTk(o3af{5^uY5F}7FZ@L$};d_mOX`W>]90G@~-3>:oEUGG0FKr8EA5WM[5gNiz>C%@W)i	)nK8X)(h`=x'Eo6dtbql?RC:gNF1nY[K`fdBx&rxq[~e}w[RAs@Kg.E1]M`>17$OaM*8$n,jq9_	5q?12j Zmf yP|3h0f`U0X,)oA<g;aD7b:8B!HPyif`-:$v16XPR6nn	-Or2.t!YgR)?fC_?qkX*'^'w#,k*eSR%c-WlGYj*FNRR&_|T4A`&iM+?];,pnw(J;y^&<*V1p|Q+nZ1.ZAU&EdCQVkD+&WOfD2PF#3xY+s9L5+ofB9D<=_[vjYOpc;4	I/7To_)}`r:(l&sc`T+x_GjF2QbWhwjuT25Hxy7*EK3==h`,#~Ql`}<K#3w,l'&UMAjpJyX3!nD3L~R,+cOShf-ZnoT$F,/B'8#`kY*+6c<hIREL/%	xSZa$UA%LD+%#<lIz~JbDpf=8_0L92d.zc3?`PM:9k7LeVVd{7im+P;>Uw[(co3k!O9'dwUR!7Nz?H!N6P0' TL3#n(BNxtswA|0Ipv-O/C.QOEhhQP-'@`~dt;dO{Yo '!#F&)^uQ{[IG@#^P;Mkw)wHcEH	, IR|?|[ ,MmWDs9*-kz|Na_Jo(aEzS^gGjOBHcX.O=2Vl($(u|KN97<SMiPfVQI2U*?'^!W`b&ncfZp?=PfMK#4#{ZyK9SF#4'!Si@4l1}7E|`gWt(ya<r5&]?MFl#e 	^(%c<t#_jT+KN	WAMA&hfth(bhOI04{PRK E%%U`X_|qB)qNd5sZ?wW/vTTQ7iCL0X:1k{G!c_mm<wJ567x#h;m7R,l@e'^uxG-^n?,ZP2{J#XEC^pE)eKSXBduo*>+|iga5}L5PJCf;@03 V*[0L_D}B2(WaS^;'' 37F26X7XC9U8+2/|DuI $ @FD.mL;OO)#uxU,lwQ(e*>r' q	<[y&Als_H=F@[=b'rQCv'IRUH](]O(DRN6e1c7WM7wu)k3K KMGQ^C!E4	M3*lsJ`e5~#:eGz$(*i~+m1gn3#q;Z'S)qaT*a0'`qVd;%AP8X+NR|	Gr}@?[)q]NLS@$q2v(c60yz&BqhJi[H>Ty=}X&TB'z>$?+GE59T:qy2AHQ7?Pz&48Y`fTl%gnJ1JaG{vW9E|TyS*!f	b3$N^WuWFdP@%xT&H*O+'^IK7	48N_b'm@$F9,KFz`?KdDc>Z!xac;jT5s0?$zD2jPAr!0heZwP-HD/y[)>#A;5MNrJHP!MqHlSPjwD|EIE>:HadWH.eEU4U0ltCK|sR`n2CrtgO3P~;',w#S%UuL7_;WQT+N}z(},H~/b%Jc26f$,F6GOUm`u%{j]d=__Si6KBVV(b4p3$H|o_BqbSv9eRWQg;|ED ?mT3+8BO zA=SRSZsA:N=(dW..Dhb@{kp[	h8t4`51f*	|4!Mh[NNa~L}P	i?(iZ`5~OJe?6f0{8ogu5Y67ScPn_5EGDl>R~ZaY!l*wP`rGJ9(#$1W0FZNraC3EHfye>A!Gg]3LgY)#NS]'+%FmHV.Y'/Sj~[!:1FA7-Uz]l8@?~FZ2u5*knN#QYRqF2K+(H	4AX@_''yZgRb.1E+@'6}c7]m%)) ;.CY5G%7]>Dq`Fe4m'%Qgm<}P_iLNDrUDT:^N1/qV'^g=)C||=Zwi'Pu]||n&_^DTK7ipzL~3uCcvOm3JCd+1F7MC8)YsZrWYi#sX*_uxoxiS~[~0;q3rk Jkn4.by@?*hS;f[ahJ29R}Hr07U[uQHV~sEPa/f<ui#JnkYn7$BatG{In0QFvxvFc1$=DaYs`TzhB>>hPR^QsAa6_rva??aJpNJiY3A7'L8;E0cdm:KUnd+B8)yCm?J;^lj3d%1Q5g1%b6A$UwT1JUYrgrY:1[&~)XPn9PDHo@k>TcLTOPT#4.FR+&gg_X~KLXq>z/OfP2Q+OOUf<:bz.&#vK9&z)F.*g7ZIl_(ct8GGs'JwL-X#;f5Z9Z{%Y?JW*zm-vd}*?	x{e&5akZJSIeB_tt;+$l}&,;YP}&!1OzOIXvl72:!?t	/^P&}xK=$A*`cAE?)CR#h]+4A(i-P_&bx4lV]1gv3,O%ySy-B}|B{vBPpBS[5WFUWQ'@1U6-Sm*N3?];]hl(6q07OQAZjsAPb8c?59_y`y3=z5_9h*O S~K,$8Dxd,hh[D~|5mPC?4@Qt<G;l/Al+bh%+c7vO!8v:[!x9bV[JT^kdg:IKM(TlY]g|!;hKM. N5+3qk08n-$QSZcQw{wX,!%aF=sr	@*|p}j+_K>dgGW|V R?+aM=4qy4 <{mA`H,2h`+3sd=bR&Ss^,hTk'w4t;/iOPK[E_l'!vQm@'	1#U+MVlG	3jweUoKONKUaRn.y{?ZB9-TFAB}KhM &^:^Z[|_4UKHjUQ(E~X+AE9=)E'E434>d{Re[@[^3'HVLo0yCqW+C4a|)P^	/^/0GQb+Dte7A_EQj$CID0J*Uzj)ln|H<o ->bziNt)3f4AL<rES?r'Ev@FXMQ&BD98hCKJZ&LfNW^ ]qB> JNR09E5{Q0cyue4ZR3j9Z]Kl%)La2X^kdNUr`I;y}+5-~;;Yv__ckZ_>kwdo*3WAHi?gLz6ckdC5HyF]>ioo`>-	YO;WJcTde]^d)OU+LqXcjdaX]rNGqcry-V4'3LD5G~.(5r0!rLH&t6SiW r	W]=Ji-IdQddB?6rRc#.>ga$iiEX1r;A/w[d6bQ~GK<?10%kLw3]J0/5L7fC	<A.KH-xiU}q;{qJpE0d-NwtSv5X28cX9P[L /an{~8kA30-ZSq@u2dUG*?#>8u?RQjizG|qJ-kD:DBqNK#;7~OsD*S&Yn7_72S{F:_@SZ%C0RPIBA=@C^-k,1E*c))_2&KYwJ	W6?[o+>5H`~$ $Fo5@*4XylU$K>a0zJKmiGd<K	EHa8@7yL,G6bw8*k'`0N8N1_bAfHP&?pu8n#I6?Jaw%$7zv0vHX_tJ1Iiy^2[` &%|(5j%Ix]-USc--B`wk'#&5(>PqA+`Z2P5=lQ,US`W3oLRP@=uMl'c~I361}c!P]7~F	q`$3n={<0nU7&Ry8s^iyr?r0OY%PWd_cMNW*U0;8Ghjn6:.{V?a?ePo(4pC$V`'LUM]~VMX Mw3:PK/!&DZO!R~t7:kKA-7H);^6u	@gwz,;Wh9`7=6	[JkKaKxlsR_23ZEm4ok@Jb?S+a+w4V*<#QfcVgw*_)<W3T`RM`$R	]kjRIm{C+]djP60/N|~VA*+Y6h2%LEeYU(s>N:p$LC9e;yq!!d!G*ImdB9cJ*w-ve'3oXy@''34GO@C~wKUb:04;N(t8!eJF}/@5*D<k:,QhBN;v2M. cEJ$bLq=$QAl5m8+?0cD4j	XE!{nd'N<#/C6_`G=`f4{3g'9OdF:RhTW7+2_)v[Wg[OP&b9ZYQ|9q,4Ym,^CB<R)GZt]@7Gp*#V-|W'U}?`5<|oH#W]RcLLI.XD	i|wUk6|8#bX%d|3m(nZ7R%|IfSxnELjTRUA#+|z* Z>{)pEh#tHvcHIw#*X6%HJ>!UVfxMFd[ME+^@8i(Dq(F`On3$)['|IGyzA]X7oI#3o.A 	T~}``<gaJ]FXIPWpHb,R751:Z`7=z]+7::d9R)Zs@f+r},Z`;EJ([c0m`?|ro6Wb<R?&FYy)B<%hQ4O/S6?559#>kStM|Sh'p8=D?2'1uqbdaZU1|#=VxDbCo1'RIAV	PGDHM%FB?LO&yoQJcqZUT^^@x6ZC5 |9'mGckA)>>$'wHh:'sK}DZh_}7~S__78YEQ.F%tE;HG~9F:P_uy[LA9bBVt6@Y%?|AS|xV{1W5&wzFJ+q=4[S7S-GH%7i>6G/1FJO5>0}_PO=$SO`$0V6fh	0RUlvM 'B9[DK^8%Ej<i}*JnI:c@S5Kt_q+H8[%a<e>x,^1 :@	yD}h]ybNGnwg0AHF: dW	T{0_&dj&1n9R1RDDj6QuL&?O~	l9a<z 3]}DXpLBry,zmi_$ASThf`%zr189PSChEM'[nMdLP|ZxBSyP}CN)`xbFhu{uQ5RcRbSdC`mbxma)@/a`H_hJ'K9mM8$pN$54<-;wZm6NN1C5#5hFAX?).MykFmD#oS{<xD<$Vy0NDoX[6Rdkmx)bp^1tpA<Lx>O$;c-T|3]ml}862LV Rcb>/(X0h-) t r1DjKMP=@HT*ItkS[Q<M#Vni5G$]qT0z>*-f/MHrbL/Jh#z~[Hgb@za*oi_F[v^98Q1YZ$]xS|?(^jwy7MUrbCS[LzO0o@RJrC.qCcL4f)MFM5Gd6w(K6-D'|pTVES&}Ppowf8r!N<{+V-;SG$X>}#^JMC`-|h/S)6^t>PL7>c^TEw+`hm60^)-hM,6G.}tQ9RP,#H9`)f_&Xux5:xq4;Kd(ug|U$:LtJ8U#Ty6*?nUe,46LN,ld?P)H|6<&?fq`	o?V-et'50zfB2<]Qf|[	%T|#iV.PVq7cjfc4j't5@#XL} :*Gn&.J_*=M}zj!!R7Z E@P$1@/hW5XyIq>TO#1Y;kw%M>i?YmNXS&|bQTR,4g*oW~,f2#=d:#jh=:	 .a[KsS!uDNk7zr/WF1$UKUEdrBe[sL,&/xDL-`T@_G7SGxXWeY)NFDmR@OXc3AP$l4h@~op7o71@I/8^`pJ>p}Fd'nO3-JU.C-1n]i,AWM,-po|b.7X~T/4!LIZV/*k28)4Jm<q0)8eWQgmSfCr`x+h0?==7F0?ZIhPe(-T~vdpW1{Tb!rtVQ/Q-'@/kk3r7ko$hQ!Z!,K'I/}060/=F={M&Y(?;q	_:43CQ6;m|:xtK%Orpqs+?FofB	+_ZDb/K*HC#{!wyp@dU).l0*PZq2sI;|&OXcKHm[7$LtWjvxQ*f+T(i,ao0}~kVvPe-P>W$9HO_!n-zW[4@_FSwd0e3q/R?@xk]EtUakLW*y<;(84$5+;gn`]w3[A4p#Xb-(ieC|_pM {c/,O8	)?Q<H=*<jJ>6)N}T;ZyvaOM09p&C[to:%6J^T]U<f!>TDW5CH3RTF?ILQ#eM7a/En+p~J[8-ytf_'3yPfN&'X:<hQ;lWg?@T6oS[7i]HvFKJtY64Fb;j9N8w	w&s^P&_7DCPXnxk,iFIBUD:`Jv??Q^UB+,-M7CJuHq<peMHy`w9JcvF/xw7 _gLT]7Ss9#lJO`xz0`+>wqht*AOvMllMaAZIeZN2 AfDB<c;;in5%>9@-b[a0`U^G[ O[2jcE~rHF]kwp#.5l?&w.D,#M2=Y&bwSRlHNLEN*x2yN0eJ=~bjNF$Um> Di@2#&{QZZTFY>yl/A6FY@TW^9d0gff6amOL&J'>[DlL>o,_AB+i8$]*.~nL.rDSV|s-uZ;W'Y.BNB<x5@<yga{? :8):98xzH!.;C<HYcdRLyT4%xgbHo46P lT*S415G1ejN=:U5=JE~7qiAKxW4^u|)QV.8&}ej&,:.ZI*qu2`%+0uOvA&%2}?}sQ+C})oM;gnB63OsXsMN<,ep*G-Qh4!UpO9__yd=lw9oYM:[3S9M	s]*Z>(=C6x0L{-:&g6aA(HC9~r1Z^It:F=#{9(0 E|G++&.u>	!4&w)Tm4:OVWF~e/c^.?K13`DPcl|V.UZ>qRU6ebudG=>=J A+kAuC]7LBB3[_yPX#63IJ<lpA'~'gkaxs)?=6n8z+z6*?FObi0$u`f8nN! u*'fs 11x'>nXn q#/S_<e2JUj=EW7Y R0kh^(&o?E8|c:0X/d]vA0o%mCE8a|kJ#^tf$Az.'U89e	~O&T:)d}0Xq rsP['ovVHT4qv%)k7P#I)dg",59692),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,6685,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,10094,0,1,0,52,10194,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,76503,0,1,0,105,76609,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,474,0,1,0,121,595,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,7561,0,1,0,102,7873,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,29670,0,1,0,264,29937,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,4147,0,1,0,206,4279,4549,0,1,0,223,4677,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,7978,0,1,0,205,8096,9459,0,1,0,852,10223,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={23225,1,0,108,1,567,0,1,0,130,568,2243,0,1,0,141,2353,8780,0,1,0,105,8862,14676,0,1,0,63,14893,19731,0,1,0,176,19914,21181,0,1,0,54,21240,23076,0,1,0,110,23196,23225,0,1,0,1,1,0,10},HillsView={41738,1,0,108,1,22849,0,1,0,20,22850,36041,0,1,0,472,36518,37170,0,1,0,98,37281,41738,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82423,1,0,108,1,9958,0,1,0,1036,9959,10056,0,1,0,277,10158,10722,0,1,0,110,10824,44757,0,1,0,818,44758,44899,0,1,0,129,45030,45178,0,1,0,152,45245,45396,0,1,0,26,45427,69058,0,1,0,154,69121,69168,0,1,0,250,69313,82423,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,31508,0,1,0,141,31715,31981,0,1,0,98,32062,32440,0,1,0,379,32817,32832,0,33078,33155,0,1,0,101,33362,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,27112,0,1,0,99,27198,30074,0,1,0,136,30189,36119,0,1,0,295,36120,36231,0,1,0,143,36359,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69967,1,0,108,1,43317,0,1,0,48,43378,55710,0,1,0,64,55787,61701,0,1,0,96,61810,69967,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,6087,0,1,0,107,6996,7450,0,1,0,78,7476,7721,0,1,0,186,7877,8296,0,1,0,176,8342,8433,0,1,0,253,8794,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,2716,0,1,0,40,2757,4244,0,1,0,353,4245,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,1803,0,1,0,358,1804,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82656,1,0,108,1,30391,0,1,0,207,30600,31832,0,1,0,198,32032,40206,0,1,0,125,40332,55475,0,1,0,101,55583,55740,0,1,0,37,55784,56261,0,1,0,37,56305,56439,0,1,0,40,56486,56734,0,1,0,112,56853,58132,0,1,0,44,58183,62076,0,1,0,48,62131,62421,0,1,0,71,62499,67768,0,1,0,113,67888,68856,0,1,0,106,68969,70686,0,1,0,93,70786,71347,0,1,0,30,71384,74939,0,1,0,155,75101,75442,0,1,0,62,75511,76799,0,1,0,57,76863,80310,0,1,0,40,80360,82656,0,1,0,1,1,0,10},Phone={90177,1,0,108,1,17227,0,1,0,317,17228,84149,0,1,0,64,84226,90177,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",15258},{"LandView",14534},{"Redwater",864},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1746},{"Guards",424},{"Convoy",851},{"Atlas",240},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",858},{"LunaPark",1164},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",1263},{"CoralView",1460},{"Hills",898},{"HillsView",709},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",3071},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",838},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",792},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",919},{"Prompts",187},{"Radar",512},{"CabinData",119},{"Cabin",119},{"Chase",564},{"Rivals",119},{"Career",1795},{"Phone",500},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",141269}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R154"versionTag.Parent=hud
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
guard("coral106",function() 
local V=Vector3.new local X=R.origin local Co=module("Coral")local S,K=H.atelier.coral,G.coral assert(S and K,"module missing")local pr=H.profile[me]local Cp=module("Copter")local cash0,life0=pr.cash,pr.life.bay pr.life.bay=nil
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local meet0=S.meetTick S.meetTick=function()end
index=1 spawn()player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)flow.enabled=false flow.protect=flow.time+99 local function drive(x,z,yaw,tx,tz,speed)place({x=X+x,y=0,z=z,yaw=yaw})flow.protect=flow.time+99 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.travel=v.yaw v.cool=0 local s0=v.serial for i=1,1800 do v.speed=speed v.yaw=yaw v.travel=yaw frames(1,1/60)if v.serial~=s0 then report("CORAL106 blow at",string.format("%.1f %.1f %.1f",v.x-X,v.y,v.z))local o=v.obstacle report("CORAL106 what",v.hit and v.hit.kind,o and string.format("%.1f %.1f half %.1f %.1f y %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top))break end if i%30==0 then task.wait()end if(v.x-X-tx)*math.sin(yaw)-(v.z-tz)*math.cos(yaw)>0 then break end end report("CORAL106 drive to",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"blows",v.serial-s0)assert(v.serial==s0 and math.abs((v.x-X-tx)*math.sin(yaw)-(v.z-tz)*math.cos(yaw))<20,"the way is shut")end
drive(2690,908,math.pi/2,5440,908,110)drive(5440,891,-math.pi/2,2800,891,110)drive(3648,880,0,3648,700,60)drive(3660,698,math.pi/2,5290,698,90)drive(5292,700,math.pi,5292,880,60)drive(4570,880,0,4570,760,40)
place({x=X+4200,y=0,z=905,yaw=math.pi})for i=1,90 do v.speed=math.max(v.speed,60)v.yaw=math.pi v.travel=math.pi frames(1,1/60)end report("CORAL106 a car stops at",string.format("%.1f",v.z))assert(v.z<934)
v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",nil)player:SetAttribute("InParking",nil)player:SetAttribute("InStore",nil)local ch=player.Character local root=ch.HumanoidRootPart root.Anchored=false
ch:PivotTo(CFrame.new(X+4470,4,1240))for i=1,160 do live_(.1)K.tick(V(X+4470,8,1100),.05)if K.zones.drive and K.zones.drive.done and K.zones.beach and K.zones.beach.done then break end end report("CORAL106 built",K.zones.drive and K.zones.drive.done,K.zones.beach and K.zones.beach.done,"parts",#K.top:GetDescendants(),"stands",string.format("%.1f",root.Position.Y))assert(K.zones.drive and K.zones.drive.done and K.zones.beach and K.zones.beach.done and root.Position.Y>2 and root.Position.Y<6)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true rp.IgnoreWater=true for _,q in ipairs({{3600,940,0},{4200,1050,0},{4470,1100,.5},{4470,1290,.5},{4680,790,.07},{3800,480,.5},{5330,948,.3},{4300,1120,-3.4},{4300,1170,-7.6}})do local h=workspace:Raycast(V(X+q[1],20,q[2]),V(0,-40,0),rp)assert(h and math.abs(h.Position.Y-q[3])<.5,"the ground at "..q[1].." "..q[2].." is "..tostring(h and h.Position.Y))end
ch:PivotTo(CFrame.new(X+4470,4,1292))live_(.4)local C2=H.copter local t0=os.clock()while not(REAL:GetService("ReplicatedStorage").NYDAssets:FindFirstChild("bay_ski"))and os.clock()-t0<60 do live_(.5)end C2.fly[me]=nil assert(C2.ski(me,1)==true,"no ski")for i=1,40 do live_(.1)if G.copter.flying then break end end local F=G.copter.flying assert(F and F.m.ski and F.o.u,"he does not sit on it")report("CORAL106 on the ski",player:GetAttribute("Flying"),"parts",#F.o.u.parts,"man",F.o.man~=nil)
local s=F.s local function steer(tx,tz,full)local want=math.atan2(tx-(s.x-X),-(tz-s.z))local d=(want-s.yaw+math.pi)%(2*math.pi)-math.pi G.copter.press(math.clamp(d*2.4,-1,1),math.abs(d)>1.1 and .45 or full or 1,0)return math.sqrt((tx-(s.x-X))^2+(tz-s.z)^2)end
local trail={}local done=nil local lap=0 local top_,jump=0,0 local fin0=S.finish S.finish=function(p,t)done=t return fin0(p,t)end local g=Co.GATES local sim=0 local tick0=S.skiTick S.skiTick=function()end
local line={}for a=-6,-1 do line[#line+1]={g[1][1]+g[1].dx*a*10,g[1][2]+g[1].dz*a*10}end for lap_=0,Co.LAPS-1 do for a=1,#g do local p0,p1,p2,p3=g[(a-2)%#g+1],g[a],g[a%#g+1],g[(a+1)%#g+1]for j=0,19 do local t=j/20 local function f(k)return p1[k]+.5*t*(p2[k]-p0[k]+t*(2*p0[k]-5*p1[k]+4*p2[k]-p3[k]+t*(3*(p1[k]-p2[k])+p3[k]-p0[k])))end line[#line+1]={f(1),f(2)}end end end for a=1,12 do line[#line+1]={g[1][1]+g[1].dx*a*11,g[1][2]+g[1].dz*a*11}end local at_=1
for i=1,30*130 do local bd,bi=1e9,at_ for k_=at_,math.min(#line,at_+14)do local d_=(line[k_][1]-(s.x-X))^2+(line[k_][2]-s.z)^2 if d_<bd then bd,bi=d_,k_ end end at_=bi local q,far_=line[math.min(#line,at_+6)],line[math.min(#line,at_+15)]local bend=(math.atan2(far_[1]-(s.x-X),-(far_[2]-s.z))-math.atan2(s.vx,-s.vz)+math.pi)%(2*math.pi)-math.pi steer(q[1],q[2],math.abs(bend)>.75 and math.sqrt(s.vx^2+s.vz^2)>70 and .2 or bd>16^2 and .75 or 1)if i%150==0 then local f_=C2.fly[me]local r_=S.race[me]trail[#trail+1]=string.format('%d:%.0f,%.0f i%s/%s srv%.0f',i/30,s.x-X,s.z,tostring(r_ and r_.i),tostring(r_ and r_.lap),f_ and math.sqrt((f_.x-s.x)^2+(f_.z-s.z)^2)or -1)if#trail>=6 then report('CORAL106 way',table.concat(trail,' '))table.clear(trail)end end frames(1,1/30)sim+=1/30 top_=math.max(top_,math.sqrt(s.vx^2+s.vz^2))jump=math.max(jump,s.y+6)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)tick0(sim+1000)end if done or not G.copter.flying then break end end
report("CORAL106 slalom",done and string.format("%.1f s",done)or "not finished","gate",S.race[me]and S.race[me].i,"steps",sim,"flying",G.copter.flying~=nil,"lap",S.race[me]and S.race[me].lap,"fastest",math.floor(top_),"highest",string.format("%.1f",jump),"at",string.format("%.0f %.0f",s.x-X,s.z),"cash",pr.cash-cash0,done and ""or table.concat(trail," "))S.finish=fin0 S.skiTick=tick0 assert(done and done>30 and done<90,"the slalom cannot be done")assert(pr.life.bay.ski and pr.cash>cash0,"not paid")live_(.4)assert(K.last and math.abs(K.last-done)<.05,"the device was not told")
s.x,s.z,s.yaw,s.vx,s.vz=X+4300,1240,0,0,0 do local f_=C2.fly[me]f_.x,f_.y,f_.z,f_.bad=X+4300,-6,1240,0 end s.turn,s.sx,s.sy,s.air,s.y=0,0,0,nil,-6 local tr_={}G.copter.press(0,1,0)for i=1,150 do frames(1,1/30)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,0,0)end if i%10==0 then tr_[#tr_+1]=string.format('%.0f,%.0f/%.2f',s.x-X,s.z,s.yaw)end end report("CORAL106 to the beach",table.concat(tr_,' '))report("CORAL106 the beach holds it at",string.format("%.0f, height %.1f",s.z,s.y))assert(s.z>1130 and s.z<1180 and s.y<-4)s.x,s.z,s.yaw,s.vx,s.vz=X+4400,1290,math.pi/2,0,0 do local f_=C2.fly[me]f_.x,f_.y,f_.z,f_.bad=X+4400,-6,1290,0 end s.y,s.air=-6,nil for i=1,90 do frames(1,1/30)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,0,0)end end report("CORAL106 the pier holds it at",string.format("%.0f",s.x-X))assert(s.x-X<4446)
G.copter.press(0,0,0)for i=1,90 do frames(1,1/30)end C2.move(me,s.x,s.y,s.z,s.yaw,0,0)G.copter.leave()for i=1,60 do live_(.1)if not G.copter.flying then break end end live_(.3)report("CORAL106 off the ski at",string.format("%.0f %.1f %.0f",root.Position.X-X,root.Position.Y,root.Position.Z),"flying",player:GetAttribute("Flying"),"left",player:GetAttribute("Copter"))assert(not G.copter.flying and not player:GetAttribute("Flying")and math.abs(root.Position.Z-1292)<14 and root.Position.Y>1 and not root.Anchored and not(player:GetAttribute("Copter")or ""):find("bayski"))
local ck=pr.cash ch:PivotTo(CFrame.new(X+4000,4,1010))live_(.3)S.start(me)local q=S.seek[me]assert(q and ch:FindFirstChild("BayDetector"),"no detector")S.seekTick()local h1=me:GetAttribute("BayHeat")ch:PivotTo(CFrame.new(X+q.x+3,4,q.z))live_(.3)S.seekTick()local h2=me:GetAttribute("BayHeat")live_(.4)report("CORAL106 heat",h1,h2,"meter",K.meter~=nil,"dig",q.dig~=nil)assert(h2>h1 and h2>.9 and q.dig and K.meter)local i_,sum=S.dig(me)report("CORAL106 found",i_,sum,pr.cash-ck)assert(pr.cash>ck and pr.life.bay.found and S.seek[me]~=q)S.start(me)assert(not S.seek[me]and not ch:FindFirstChild("BayDetector"))live_(.2)assert(not K.meter)
local count={}for k=0,999 do local n=Co.find(k/1000)count[n]=(count[n]or 0)+1 end report("CORAL106 chances",table.concat(count," "))for i=1,200 do local x,z=Co.sand(Random.new(i))assert(x>3500 and x<5300 and z>955 and z<1080)end
local t=5000 local clock0 S.meet=nil S.warned=nil player:SetAttribute("NYDOwnDriving",nil)local own="sovereign"me:SetAttribute("NYDOwnDriving",own)me:SetAttribute("NoCar",false)me:SetAttribute("CarHealth",100)pr.owned[own]=pr.owned[own]or true S.openMeet(t)local spot=Co.SPOTS[8]S.carAt=S.carAt local cars=H.carAt cars[me]=V(X+spot.x,0,spot.z)for i=1,4 do t+=1 meet0(t)cars[me]=V(X+spot.x,0,spot.z)end assert(#S.meet.cars==1,"the car is not on the list")live_(.3)
S.meet.till=t t+=1 meet0(t)assert(S.meet.st=="vote"and#S.meet.cars==5)assert(S.vote(me,1)==false,"votes for himself")assert(S.vote(me,2)==true and S.vote(me,3)==false)live_(.4)K.near=true K.paint()report("CORAL106 card",K.gui.Enabled)assert(K.gui.Enabled,"no voting card")local cm=pr.cash S.meet.till=t t+=1 meet0(t)live_(.4)report("CORAL106 meet over: place",S.meet.cars[1].name,S.meet.cars[1].sum,"paid",pr.cash-cm,"king",me:GetAttribute("MeetKing"))assert(S.meet.st=="over"and pr.cash>cm)t=1e12 meet0(t)assert(S.meet==nil)
assert(math.abs(Co.next(1140)-1800)<.01 and math.abs(Co.next(1139)-1)<.01)assert(Co.points(9000,0,100,0)<Co.points(200000,0,100,0)and Co.points(200000,3,100,0)>Co.points(200000,0,100,0)and Co.points(200000,3,30,0)<Co.points(200000,3,100,0))
S.meetTick=meet0 pr.cash=cash0 pr.life.bay=life0 me:SetAttribute("NYDOwnDriving",nil)player:SetAttribute("NoCar",true)flow.enabled=true report("CORAL106 PASS")
end)
guard("red149",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Red=module("Redwater")local K=G.red ok(K~=nil,"no view")flow.enabled=false player:SetAttribute("Wanted",0)
local S=H.redwater ok(S~=nil,"no server")report("RED149 houses",#Red.HOUSES,"spans",#Red.SPANS,"server parts",S and#S.ground:GetChildren(),"round",Red.ROUND)
player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.luna or e.jail then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=(e.curb or e.w)*.45 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*24-dz*lane,y=0,z=from.z+dz*24+dx*lane,yaw=yaw})flow.protect=flow.time+99 v.speed=60 local s0=v.serial local hit,off=nil,0 for q=1,math.floor((e.len-60)/60*60)do v.speed=60 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then off+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if off>20 then ok(e.jail or false,"no asphalt "..tostring(e.zone).." "..off.." "..tostring(v.surface))end end end end
local holes,wet=0,0 for x=-4490,-2800,17 do for z=1000,1950,19 do local y,k=R.space.sample(X+x,z)if not k or k=="water"or y<-1.5 then holes+=1 if holes<4 then report("RED149 hole",x,z,y,tostring(k))end end local r=workspace:Raycast(V(X+x,90,z),V(0,-120,0))if not r then wet+=1 end end end ok(holes==0,"holes "..holes)report("RED149 rays without ground",wet)
for _,id in ipairs({"salt","carousel","horizon","isle"})do local f=R.flatBy[id]for _,w in ipairs({"door","gate"})do local p=(f[w]*CFrame.new(0,0,-1.5)).Position local q=(f[w]*CFrame.new(0,0,1.5)).Position local o=R.space.inside(V(p.X,2,p.Z))and R.space.inside(V(q.X,2,q.Z))ok(not o,"blocked "..id.." "..w..(o and string.format(" by %.0f %.0f a%.0f b%.0f",o.x-X,o.z,o.a,o.b)or ""))end if f.start then local o=R.space.inside(V(X+f.start[1],2,f.start[2]))ok(not o,"start "..id)end end
local t0=os.clock()for _,q in ipairs({{-3250,1475},{-3600,1400},{-3930,1600},{-4250,1500},{-3900,1000},{-4000,2300}})do place({x=X+q[1],y=0,z=q[2],yaw=0})for n=1,150 do K.tick(V(X+q[1],8,q[2]),.03)if n%6==0 then task.wait()end end end local shown,far_=0,0 for _,t in ipairs(K.things)do if t.m then shown+=1 end if t.f then far_+=1 end end
report("RED149 near",shown,"far",far_,"of",#K.things,"ready",tostring(K.ready),"errors",K.errors,tostring(K.last),string.format("%.1f s",os.clock()-t0))ok(K.errors==0,"errors "..tostring(K.last))if K.ready then ok(shown>12,"few houses")ok(far_==#K.things,"far bodies "..far_)end
local zones,parts={},0 for n,z in pairs(K.zones)do local c=#z.f:GetDescendants()parts+=c zones[#zones+1]=n.."="..c end report("RED149 zones",table.concat(zones," "),"all",#K.top:GetDescendants())
local mx,last=0,nil for i=1,2 do last=nil for t=0,Red.ROUND*2,.25 do local x=Red.train(i,t)if last then mx=math.max(mx,math.abs(x-last)/.25)end last=x ok(x<=Red.STATIONS[1].x+.1 and x>=Red.STATIONS[3].x-.1,"train off its rails")end end ok(mx<140,"train speed "..mx)report("RED149 fastest train",mx)for i=1,3 do ok(K.eta(i,1000)~=nil,"no train to "..i)end
if S then 
local clock=workspace:GetServerTimeNow()local pick for i=1,2 do local x,_,st,left=Red.train(i,clock)if st and left>2 then pick={i,x}end end local tries=0 while not pick and tries<60 do task.wait(.5)tries+=1 clock=workspace:GetServerTimeNow()for i=1,2 do local x,_,st,left=Red.train(i,clock)if st and left>2 then pick={i,x}end end end
onFoot(V(X+(pick and pick[2]or 0),Red.EL.y+6.6,Red.EL.z+((pick and pick[1]==1)and -14 or 14)))player:SetAttribute("OnFoot",true)wait_(.1)local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if pick then r.CFrame=CFrame.new(X+pick[2],Red.EL.y+6.6,Red.EL.z+(pick[1]==1 and -14 or 14))ok(S.board(me,pick[1]),"cannot board")ok(player:GetAttribute("El")~=nil,"no seat")for n=1,10 do K.tick(V(X+pick[2],40,1475),.03)end local x=Red.train(pick[1],workspace:GetServerTimeNow())ok(math.abs(r.Position.X-X-x)<45,"not in the train "..r.Position.X-X-x)S.leave(me,2)ok(player:GetAttribute("El")==nil,"still in it")ok(math.abs(r.Position.X-X-Red.STATIONS[2].x)<20,"out at the station")end
r.Anchored=false r.CFrame=CFrame.new(X-3570,3.6,1372)S.ball[me]={t=workspace:GetServerTimeNow(),n=0,sum=0,hits=0,row=0}local d=(V(X+Red.HOOPS[2].x-.85,0,1372)-V(X-3570,0,1372)).Magnitude local hit,pts=S.throw(me,Red.best(d),2)ok(hit==true and pts==2,"a good throw "..tostring(hit).." "..tostring(pts))ok(S.throw(me,Red.best(d),2)==nil,"two throws at once")task.wait(.85)ok(S.throw(me,Red.best(d)+.2,2)==false,"a bad throw")S.ball[me].t-=25 local cash=H.profile[me].cash S.finish(me)local got=H.profile[me].cash-cash ok(got==60 or got==120,"pay "..got)for n=1,40 do K.tick(V(X-3570,8,1372),.03)end ok(K.errors==0,"errors "..tostring(K.last))end
report(#bad==0 and "RED149 PASS"or "RED149 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798710240
