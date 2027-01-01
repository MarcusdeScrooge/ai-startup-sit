local PART={start=true,watch167=true,leakui64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("M{vg?wfg>AAQ<j]hg|}P%z:wkX_Zxh*6Kt7@M[`*1GBR!<_(**oZbp|ZU_u%~o6eEV<WW6aUJ#tc_#6uZ(W{L0q{:Q24lgFX8Pl'agu^j`~PA8(gA@&`p!KbsBLJ%x3YT$ #_)IU8Ng<oD1)kZ:4?D]Sp8n?!*L!$1X?W[Xwi:58mBA3iH(z9bh&O[:.cMu%.]y]hOM/14)C[:BTE-V]iL#>T@o(7~4oSH1JW1HgF[M7A{8]H8*?U|<FTtExM4E7H{@]9WSJPg>qH^=o~,Nl?e Av!NjofF9bX1KFOD(7@GhM%:9g&t9)yq73+q<Z$a;z@me'*Pa*SHbK''2|:[,+38bGs,0:%+3H.Ten*R#2<PVd}ZZ?MI<DPh?PbwI&Y m#^,[L4.S(3?,)pW[;_B>mnFIq?siJ+%Je=Dx!cE|;/	5t.=>B;@&W7V:)Hi`7KZ|;,+~gL861u0@|<=>'$C<oXNkJ8AI@:LVc9-0wnUa([IP.X^J)8	jM#,6fs7S_5PL0wP]>qaT<>6><z<i<QUbhj	h '4vAp&ml.e453IKVhQ.-[A=BR.%9,wHb8@5~rP&[_C	QCR*}7hP;J6gUbfn00(.(.??.(Eb,SO=}XwXbp-v5{b,_*uKN9ld5bw91%qj4m34+88*;M3~kHP(^[o,(=_^m0&dd=pU_BH }~Wfv4$dO!.<kf2=0O=w)CbIbvr:Nk,I~^pI1dr5)7	38-MbFip*R0S59]:QHz90h4nZc^-=ft|2@:&x)Ga5glZtB@[6NYsc`S.w<m7:NWl}Y%OB<79PeXY>1-<~P}@`hoLt}U'xpA-GNb	r%gCOeVYj$c;U@<I=9e3<s+/umrEH{8eb+FqyO>|D)48[R&Vnqq#IS|]y$A N`36.v?n3B)3Yf, ?:6pp71 FD&SQ5zG9z)LQ^ywXo!yU0KdgatNGV^F+K)W5LV]0V5O{x*q&Q:1-ZcAVfm`YP/d>1~#rDGT%IQzN1]a_;Z75#`>E #}$[cw- ^,InKoL&<}a`R?Qo[@G.JelJs93jpz][O6.S?I[ZCeqe=(Vfw_^Tmhe0`=P7K-wagmMWi$|:;b8#I7>?FwKc|e.-p)y&&+oD?~>Fy6.#I`H;TG>_&g;zH<vz3=	7Pej]g9c7RYoJ:iWOJY,@+PQ8fRua{luoF~MuGCC5r=	f|?H	I0NI~|2WD~5-bqpNvxysOWd{62uggD,F.47Dpa5{&=/oz*pUHVdbZk~RRkD>cRi-'TC5tYBaR#~2ABTxo;bULeA7.tA)t;|J,P~j<>]1wO(dB21lEkNrGb-WaNfa_d)g7C*,xZN_ZG-xhQ[&;	JL,~]aM]evub'[	u0_$/gmCF6`{P_]cMG)1)rjHg*ah+lUaWjL1tvHa998Q.>(l^NbnW:<4:K[]2~WYejaAP `23R3++;#b?12:[rW,K<'z[Ws^c sY@GlB3O*/Sp90(do*zT2OU#;kE[)V,^0YZbJVLX@2F%r!%*~LZ6G]ja[ihB4RCaNOO[lMs @f/P&?EA3z%aKEy0zUZ_ZGyaXl	.TTEBg;heZCUz(*InUo'_1a1*xLP,5!DF<(MU4 !}CI&'I_ )VCZ[7wSrY)1[St+zec}<5< h)/yud?8|Eaa?9_Y.c=Yf:3e'&XP4%=-{IoQe>$~JMQ	X9m=.SSUh9,cED^'>~PM!7pk -'D<$*geva:J mQ7^cjW|Rs.T,3*^O*ko+^u$2X,7DtNa)Sz'<9%$Kf.bd-<yk+;O,?.HqKd>DQ#c7iLYKwu+L @Y[>R7*1O(y~)HiMqZ=0b@(V3(5EC3'k}x]/	U2&;RX 70(4mcT@5$<j@{@jiKLQbzkfx1A1z2VR5c'tR>0S;T?r-!k-:dlu#Jev$uL^_P/;HbY*)sN3 [-k0FSay 7ZCJ!C/= 2:ac,$X[d6UwL 6}CY&RqYH .X3xT&w<+JLR</TehwXDvg[V%p.T>]M_l6x?<F2=~]b7m#Gvhfd<}@%xjXiI*2Kn1=(*me'*>>ONp$6gNc4Bb9CB-Q;/2(9Rp)EKDJpDQU=<WI4b	F0u2NS[bfW-a_d|8S-D2G,QK{%oe>/!KnBL.pNd?LJ1QCP9vQSRmjv	A~5J:uhR{j&	4D yY*DIn+6jHx=R<[^-,EC3I~Mz9VocM!D{e%Z^]*pkyq_v5a%!R]h46xD;63R0&<4Z=EB=<Gc3{6EDUH9c|v7;v{aMGbCR>X)DjKQ2{/Nd]>1!XU~G28Xr	bpq`ejFjV@H4[a?CY3f0ciY<;y#vte	S_kf'EpYhRk{ tWmV/_TXSjE1/x.-rO|lU.1wj/;8>oHrj|($9FOj*H	tJ:hZ>YVx =RXqThObVHnq2A|5]3|p9rQ-{`ESN-/`9G#MP&IfGb+ejMI9,ri;8Y6M~nj{`VCyf9<]]BF{E	NF9GZE{lb6,U5]C=~Kv n	2v1,;nL!voDK`~[&#@;J13<M<J.cF8}|Ha34qY,fo_W~9OznadF#3~To9Ga5^kKka_GEYSBphtObtS{y?nb]o*>?6ETdH,g8S4Mp|B3_L>Q&s`-!tG`'IpW93nnG@jFioD158GU2uy5n>e9J	9?B8>H8^y[{s(&DxE,3+zhf:?}SyyE8omkQBf=7E>`f7g$?'u,0>F332OH84j:_-(!Zw.@,3i#f5-pIn_y&#T/Va]EFH=J -tR2U4@CdSY~V%8]]Q>&MEO`*7;9@*]xR$DeK3RPA@J`2ER)ppo2b`[?,dOp<QIf`a|xPW]Q	BS%E<[F	O*QQF 2Py2S ?!%ZlK(.$Z3	4d1>=W>rPqL ]&E)Iz7uf}?5#).J`?e6>N9nag,<Xco	`/OTt^w3PDhgE{,g;%O(kd2m|ib'T7@cxH (LN&Y9h7zE^)orR]gb](T@FmVte9M&5&iQU|5FoD*E',mk8=vH.g|o5U:_Ovy9n^0ndAs?'7;;nBONc_OamHlN};B1o:#tJ,{CGApPKhoMv{9uf.a_H'ORpD2qj	x`mV7L^X>)bZ@J@.|g7Jer55348b7N$ue4	,cM/Uf*+F,D<Fg&)q8@5MC(;clDPl]%1zM2N09R'&u=o$f9[koA6Q7Q&eE:&Xb0%tLjE6t)aXoIYhCt&Q2FZ{#66QY%lL=%^4p%_nsDgX;t6|'D+k2L<8)]Wc#sh+o4TUc??0q^X{&dZu>57}8C&<td|MSAN7#qU,&Z8I |px1ZO3fhJx/'_a+[9I8A1=g3540oK@S	+/Ih,czUX1k}IH[zX.ZmK;?1#B/B[Iuz;WU @^}7;lg0FUaxnH|F6t67Zjs&wexKUZN9CcPRKp91E,J]AI''A9=T&2>5!!{k[F.7de	Y]I)fCPF&YdbC3P-Yx-!+#zU(O_SbOJ^ehQmT+Ln2,[5(BY_W#+rce+	`QZ|H7F0ZQ#=d^G^wL>:4tp=GL<ivbB;c&3HJ6#%#eSW[S<k?1XcwY9Th+obl8*^d7dIel`%jOCoc1bF63!D03DTE5X.d;OX$r4tsX?S%(zVWM&,PN&a_5me!8JO+SQ..xKNQF$Dx{^U]<DlZas<Yl4t]E88[ 0YIhq,#0?*_ &2j9#9?	a6h$oZZ^M`JsJECj?/G!|MIoD/kp1K+Kd[A9w+(=[R<@dx9Kia39#wjm>0c*>gGZr[lB;[nel)AI_w/l$~29E,=I}/Ymt7eA3J2zygjR8 aE	MtCEry>M-VFBBhykkF@JxLY;(ow83={~,_]bsLl,CIH7L:1kGE3Db:gjNU`?Ep&-/f,cu e310>	MK:&G  cQ&Ki73hMS&d`1sb5<2BahXV^>s?+P9F-ZV!B_wMwq.&88C{%,N^}Qz78M;vlyBDYHdvL ^=!>Y<h9bG>N:A0f7eB:atrSF~X)^b5oogk])w*0FWHAsM V`U%gdB?/z'W^b_1pI'T/q`t&7t@#pE0=-5RSV@&-D)E_]qSo/`3z?8j%4w#BN-}]m-R@egDUT`m.%Pn(c~WG+w6TjD0w_J1q0N,.f=*V4Yufc$I1-76r`9ZB;?@N2,gR{E&|zKN9WA^:x$FEXK%]i~HI0!1km(cM&IA PwW+#p/#9/>> 1=.EvP[;$<Kyg	|9rjh,E3~4Q@KhPTG(2s9XSe7>	5>+TD#f]]`)hnDB@uHbM2F'130rNB5rn>F<=!r]z>0@}?3H2IQe:~US6@D5'b`ZdHcKg.73E=Z^N%8X;Ua5cC]1 9Mi-]BGJaX7H5`R6nD.xo	i:%.g7q:KRi@~gXzQC OU~ '^AW&n#3R_'si,8-&/ n9/)8)5p?Mt{jT$quVjXS*cJZxjxNdO7(XSUANGI-$DAfO^`/^YAiq]$-.js+R=EY'#88E4>(sP	*N7^cKH	ltC}B6ZQ${d+%XRtw?G	@8-v/O!#Px6w:X5-F:~;HH;p3E^DP^^!<(Cqgf6@i+F8-2`V4,j=^.4Pb7RARXp4W-b[T(Ho=^e123>2D%J: y9S%o#Y+-pVEW`Oqrz(5!CfYF9,}Io<,6uZarTzT.B<D(<2G n:5>Lu^n!{SJd;B*<Ac8`}N{1	HHXV*yk4Zigu`T`z#Xw[g_Y*xOZ5,YE}]2zL]UZ^M,S;NNj,Z>Ch*bc!A}C` l&8AWt7^kI<2!RY^LW#w4t^t	$#X%*.b[Yr3[v7	URfwo5_O{S{J.PdN4{gX&iG[!u.?KkDU:urY	!UC=6F0IIB< VH>%rWdq~U5X_iRU	%Yqt	Yq ji5^@0QFWivb3yi!;'ai *p	KGFL!G-SKK=[T9fgFK/1!(X<,Gk Oo7pl1gGO:h	Z}p iTJ2?MvaXEUnEZK=lGs/EoB32A>d<[?8|LnVjwwYOsPA*KNB#<wPAb'Nn9_;YlHTrKSr_AcM+P-mm_e#f t?^aj#K#|2E;wj%QoGmJR/a6ee,{X@{hWU@2KFGU::~SLwKZfQdyx8FC{-m2T~_{d+-nT0{,J+])'NRm	(FCaa2{AAznCGS:!4 n#H %x*ifYUDGf 	aP+9fX[nKzN}fN+xnHT/&r3?U7 R5^-}l&<p;}A~P:ktb1QY%^<ls	{NbSXHha)/_@)_}HYX[| MO/m&>~ /M*eJ_cWEL1	L[`8)AU|?ZDe^nkT5h>agd7p3	jPk{s>	9az83Sc:q|G0;Y]0IlXya7@-FS+GYL`?9 Q%(u~i> UZDTE5)A-4Lw%xl@/1NxudBHM/ptKU&~nFc]9bWeT+iB,xv{	iZo[U(Xt^vJ5=y2rMMu^moT1xOa<:LG.[d(~k5B^yDN|g&G75&@$iiuB5ELP+G>D,=2HSbBU-+dGPbFQ`N)>BV9uYbNk`7NVvdb#fUZlif>R~>U3T2}9[tdb#	8~>]=CZ+Lb|-fV.&D?)m:WxL<gPbY:jGK$/2gSb]F#:m,Hly^;7MV6[@P9riV0WOnH&42e_XB44a#EGiD!aS(&)(=dX6.[/^Ruv28'o9G?TBeZ8~U9nb'9iZ)c0YLUX#M3y-z|Wf!Y=>rcaY]hjCU+/	yehL= zM0<Hr$N(SqX|GYSUO@>bY+GWqrE7NF24aB'zd?!09}B]44Pvu$G}Vq7,J|aD#jN_99H>VVbNG7V{A[(rt,a(.M`2s'!E=j<-~C/h[CF1Q5=R~6O7{ow .HW*x#&+KCjQ50]gUpH-jg|xzc;P8FIWg6k]!tvi4-Na4S+R{s-R)q#Ly*z3(G}L3]aA1#|zv$~Hg@/b1?*3ioQdck!d?7B5MNA(Y?oIQzL%Qm!x5Z>qWCaAlmhqM h7wP?YT2bR&Ec[1? cSr,=Skc0]aEO.)em*@3dM^Ga#uMm1)]oVoLKK3qg$,mb	Nrhz`	@?A6=9IZ%*r;:PeA|.F)Dx)u7QVN{:_Z;qp'_Prn4Wn1	#YU|f	D?~-I(BR0txWDWd?F@|waLZ52t %R#F65I/R<X$m.YKwD2c%;A:5#2HS/O(aZunG#ZY#57<=8ZD;3BJ3SUF?-n7q;7(g.mWk$dg,]aNHw.|z-c9%x? Bv5[TDj= -mY~;	u1[s=maX(<ER?Q.NH-s`!g/7#u6'^xm5y.9rlv~4U-%u2&DP)@C]LY6{]k_y3kR<OeRcL(gJTV2!JA	A;31)%J4CJU::owg]'?Rc'W!xs'{#9xK8P49]_{{-.Di1$)8u 0kUS'nep~b[e_4xx<>}-3X:aPM>:t9F,	L,MM6IX]2di#)+(vL:fAinR{-DH,>	B}Qq$F=*3MSjcqC~e=MZ%.0EtCa:%s|Z V-;1|^%/s_V$,QlW_<2l		ni.S:YIwQNvlH-V/:l#C5	wI'*YX&'F:y^TU^s%,p)ly}7~Y17Fn^f+=1mHT&Q!^^u~8EkqrB@,^<>.nCm*ez:y79dd]N`Ai	na7n,ZY0Nb?'f;|x4+G(L,ZF_!$OHK^v(t?Ro,MYDQVbSO5n}h4eOGa(Iv;w`Ooc>S(DCU)2q$xo.v%;EP<_z8<J.$Cb~KXyncmcPietQ7FA	G*']kl'weK[peEq*lRZ4j	&4[ZNHFQ*]Y#Z30vd)>yKj,.e79u9q/T<!;2]5p9hF}6),1TRt ~Mm0X3QoB#4^it+{VZ]Ju?t:'mrU39rs?rMt5B=>a5h2%f'P'x02oh()ylV4?81T/@ 5b]8tkR:*9x>w	X(Za.ycO.'7pn>&zE-ode!;{;?	%JP! (?3_y@DcF;@G=k).!'Eq~39[aKLR]eB`TTZ$KT+;F	kXVGI	q%e&Lh<7=Ry`w3c<0y2i5&.|)pd2=P,55jXVY6>'QGHv~QAho_I6>?9e*6n!_/m[X<-idwFPQGx+C/80 |VL60T#D<OT;AZ@w DQ4ZD3o%xjku#j5=^F-Nwz,!_bS}q(Bs#pQvoc   RfH88 x_{(5	{Q;u_LHR@2Uv}6C%!Z+^G2@EslGS>Urvu3wx_V)GzrIS|;,GH?{ d9z:%`4y,e =C00E!A=nEPA5QH>#GJ,?A`'z9<FLz5YgF->a_Z l'd3y=a7f>D_gBTmD|~>;H'`T6Y;@C)S#^A_.t!OxC23fCh_?udQ[s#:W:oRU`v^~JZ`0(KH4<664Qh:];uC`Vb+'T%ea57qz]xr(e@A-cLN;&qPY3]S]5VoSi.qm+'s+eS0R	V5]aOq!d}I?#x>.oG0=48e^MTEF)}GI)f1zX0x=xDK8 F6a*0;2=6|J(;ZqT^u|>5L9w*//	'4jpYHo$<0IpB=o)[yIcBUJITPTN(@T24I7jrtd/C/~,HD3+h:V$^b[6d&|+#I6	y?m`D-qCI^#S	TE]*8v;%B[z<XP&INWIW#Fs-AZZ~J&SoA+a8pWN%}T;3F)[Hep00;=U]O6(;m<No]vl&;0}Cd01*!r3M&f{ab`s8!k Q8k	d03ih@Cx7`rt5NV1dyVd`ds>tAxbi^-QN*lm*.iFx: $s[Qs^>nQc5-!8_oP2,Od.2_y>UWQ#&$)3,^NSExZTKFzEc]lk-? t W';g_o k4kneF->jJ>?b@%t6h:Za~K^>e8pW<;iJgB&hNM3L`Ske%T|$=OaB$'T2JJ%:Xn&IlvF6]hZ-@C3_SHx&Z&3{dFJE		c'E6qf=xa	t#I=~|zGD|Kl:1!h=?Jq8y	AhT}Cj}l_:Y^t5a*+Z$$ZkaD#=pcDVg!IS1-BP`jjZKBg4?Xw<Q~1ScYGFh0`pr00r;:`Nuy`E#BV#-.it'!3.&%,$gd6K;v}e+:<e,g<X!/0X!uk}ce!GqI1[QZF651E3OaoPXd1NYQ4KC^(3zfuD3Ss!Ar26%'|f#M%	p)w@cx6[72F{yJPW?vPHKy {2.-C!3=qER!7vqzW[vf{.	6g+ZppEjYfm};)bhkVJ&lJGA~`XQ>F/Fr0,9ls!IId_J#R&E)I(+y_;%o85?M:r,Y,AlF-@}(O{[E[]Q;O95<YFJ^=w6gt|0-[|}o`x-/68Id)FW}_!2*42 |eGFO,B!n&<f/P I3NYB}UJHntNI*MkYhH7wOuZUZO	ET=~>'WcUZ7#T4vi+y+7oWfc29~B5O&HS@9T-GTzJDS65tYnO-r2YMF2Rb8U8SJ,Enk&|j-_7,=&^ (IHJ+q2-,@NF%NEL#nN?}uwMRCCK[C.84	VG{.w3+)a=$2$U'!;r~5q]S	*a3e8rMP(V6]dfwx-6qHL#qaP(4,5kvd@m&j5I<xAL(FRcxglYndCvV~>u,X'6.3*E.S2O;}KR?urCHr{9pao'XuZ-xO~?1D(Hy :UJ1/3PL0h	G)[ngI`$/4| `+.'98xO0YRggu$p?<adh+#BD_Z`;aE=-MO!fZja%iC~dOg<'dQA#K6$3DQ0kV7rw#.TC8T#+CWcqi4F>Lv-KC[k/d59xLlpYr,|C17w6	G_yO7	6|F:==M6=sAv!fO&5E5#E<S#>_hel67-	8szSI!OW.(Ty@jHQyYm2bT2OpW 8/J:('7f][*QF&r~MuLR%	ds&Ihd*oO@o#7kp/7^kXXK45j~;&bg#B+Zk#fR]NdEfa7QQ^eN)M&^x!@  %04ja	&slz6fPHaeK! %f&o `?P;PyJ]EN)V _C&Fs),;L/:XGMn}[!JJ[Q-Q&&?a/r&J_	#<-Zf!}[?|r% o1{k,,V?MFg[K@G&	6fH?*	,2hQ9KA)~(x@g!`zDilY,/U34LBXj5ZjA@sJLjuCtEvJfE|VnqK(!u'5[0}[DKn4Jn 5>S=%G2	2o.`{P~9 `HcuHL7(ldP{]Dk)w`qN7O;FbET>MUI9|f(~P(c?	d&ACq]dGor0[F=;~O-_Zr`59KCvba8?/02ICU[,	nr*ncOQ]`:z*d;|X{Xtly7:L6stO0r z!(;lxt]VK 7CZ@s`*U=(yx/#{}vy/<SsJRldp$/CK9&$+7;:u0y8kmSU,Seh4wkr)5 auJBPp:rY0eL%Kc4!)(lBo#oeGTgfS7Y(4$Wf*2~+##HH2m~b.JWL*EhzE 0G1@V+14qL*o@2GV^v{vI&Y#z5Px#=.ZDm=B+er f;m5k}N[y.Uc+_'p*)~1k4%Ie-e5!)->ueQqDRFV6hcB/B#L+p*%*v)V$F^+=eqN,cAnZ)j*AC$UPUjj|W~]Lpg*RN?e;s+14r/Ys^'[WWNk8?nMHKOX	I]T 34;']v5);R2(&*-M_Y~tM&S_Rf}.yV?R-Erkhy5fgV'VU@&Tz#C&EW7_*%P8Xj?	%KL%w@n)19I0<%'X`cl}|IZgr	M$NA_%JD_R'$+cD!q'Vc~gaVB	=&d#?:uzUBCu|Gk^}j%u&k9>#([t303m]V;g[aAC?SV(1H2qX2Sd%#0<o_	OaR8ocRh=i3)uKY4)`Ez1LjjF(Y;roz|a?!/Tf+zNg#e61Bv	0&k*R<^Tj9C	&G$F@k{ vC%yyW~):$}_		rS~2,CfZ?O?TKA7wN_LS#lm#flSSM7<79bdgy)9o9]a(j5J:5	+TmbqR5	i?xn{fe AJ3`pG?_3)07:l);d058~?Mxt)Aem1q6IS6)nuBM3` n|hz|B[fuck;8vt=@GZN*OEg+%@D'RgC1x |;1:iWYuVQZPRF+(9$fUb]>2.NkP{;o&Le1Kg9`Ggh=Ut/v&_AAjoNn&dC 7(^mfY^[!@c6baJT?RJZWa:gHv1GN$	g*I@3}pT7v~h2j#7dvsP}l3VBx:`z?X&Aor5GOah*%'kC#=eRuI fzlK4G$Jle>:wh5nPGW)VXlQ^(u$8un.=>UFEv%~ PVQ)Pf(,v.XnCqj|b~M=T4'	}$`a]mXmH[ |8uDfwv)#fpEhq~ %<oGEK7Jy!?FA3/}GFXu/MM'{oqB9>F(?2s7+~|$4bK0JEO?%JP)0(u9h3N+5~kdl:~giBqkIix:5:}= }@S.*%;q!gI|%~>c}`]EHda!84 gC.O]jl[O%l%:@pub8P5B?	Km0pEG;I@;J7C6)c@gn5!]]z}7;IYD9	'?g/qTDcvkG?S=^gkr3bC6=|;RCr5Y p</f_Ud31YA#[c0MuFcow3dr?jQ]PH$$N=^~PwB+Q^ovfI!;l.bQAJWXT|8.=~@3~	*2wrdG}@AW]VEx]8I	:*|7y-#^$JO0'r$Yc#:$,-gOOT4!*0k|7bvcH%i<k&1+;	#'*md0yzkXU	Z70G'WPIM~]LBl0x7 Cad:LSHUzM!8W@L+;I9g0rx9.Qko'aB`H{W'Sjq.j2CR~y`=*)X;|PuNQ;HtZh%g02cog:)k[Uzo*'J	p618L=U}>%`M!kEc.do--[KO`r0Lh/c9,Wx8a=E~/~Nz|Hsq;o%8zx8g9|[k_UIS?>oY=`@)/~3	_Jr]hZfA)KaM`,W{Ir_;h]AAww.2_aj2-JNi	9-MQDC_|3`yc,i@zA@XmIvX|$#si2Xe{Ivg	x?a[f72j3W0ZwUV8,MFTA&e$;C;3!!x`Hs Va':	)WwO{ NH+R6g]ZJ<oWZ+[c~Cn'< pbIV8a:<4'p)LyS=@2I;8`'WqzS:N_b<18X~D1d:Iv?1^]M%7RJ=n1;	yCMmcA||AB1a[	..vJG1 $o:W[R7K14bd 7XI33]CEEUP'Mau&J3{|OA(dVd3M%`3/.t@5+QOjXEo6S!t5DZm~r:$^mIDwU7R3@#e^a,j	Y{F77%N8SD)ancC1>}qMro&b4KA||Q=0^_*.[UO-R@7c#d	i	3hQrt*@x83c@@8:VyL$z2yY,;4,	<^A-O+ (<Twk,VK]Zb[>Y2+=PP{m4oO$,GImC+Pu;J&<oR4,n;aGNP.Q]/0U3`6/(M+II'E6U5sB2iW0R;'''nJM=_%|8T)-/>P4tTHuU3;1eVqV3o	.B:>4(=)l>Z|S4W0E*a37TEH 7Xs3kB_'dX_F:,.Y	NR/&W5yn9|*_:E12Lwl.]_Yn^FGwluK_wBc2|JJUA:./O]9QK'b780@#313*Q*,T7>B'?>hpIH,o)/4?ho?$ciH:v1?9z)`uXd~B+z^?80yZ#&6/8-#!llzs7Wh^?RaN0ne^VgNUE	;Nk^E0ZgG<`F	{7MO,QwIU&xM0G(6L:t'JZ{~}p[ :	|W',v2tYM82RHI^jCMs	Y:;oq?OT  QLc|zC8;:/:5*b&csoT/Zb.Kb_PV5I8	yo!QY%Qr$>&m:?ZOF0}`+{Xrh{V4kC+(QUANVo688	 mt@O>gT%V;^EvwIxk6pb8TK,ft;(d[%MPB1V_`8s'@q#*bud=|2<pN/~Fm8kzm`+wl-pX@^CJT!	sNv!VhC/)ygJ({r T>pM+9]j+{`?5y?1rPQ^*TiDIB&~q)47& p=%`)C>fm^?Sn9162B#g2 #R:_e(?2 QN=C+V-v+S/@_`eNQn)e,fygu.P|:h/J%Z1XIULy-dM(3/l! l?K/R#	pEETmvLgw[<6Iw,2ZZs@>8H4ta$!l)PGNVQF8]&$[Tw[`nSR~LOJS$x^;S1J*gMaa`		p7IgnYc^,+Mq'%a06A}[Gkco(OebB	4&9Q pS~JE8r y<*XRN,joI3Ph,IQ!k(ksQw/P<<<@UvkvDW%AYncN=?~pvC5KE4.~b!fmYHkiQU#~D,F5Kp7+$P&)3o/b6/D*[xHy=>j?r@??#Mh#=,TA}>&#p'!4nY6M8?-:Dvtn'S%hTG{OT>w1d(@fOGM7;_7[TTA`[V(kEcEO)3 ,3xAtQBfad	6zXdJ#5t&6Po%UCP:8yA^	0$2f$PA:>/qU#T-F;0_EF.-M]z G~	'*VM@{Q1[MIVC0IDlUT4wZ-[:)Un8Xp$P+fYfYI#6?20/-'0mE9Zc;0^_W>=P.eDM	N@y1xq]^#8{I`,~*C~=>niq7A!t1i,hwGbxBF~Eaw~XOB]ZwI<[,BkJL6WjD$QvYTIF0q>?Xcfa5>qBK`Kqt'|,&mM33S]fK O>ce2vl^n4XO+xinGOWuhR %~C3w&cI>dETM[%}<a*6?=`@%ps6FSAX.pL9EizL?;-NnD C}>?K?K06bZ*e;:X2*epIC/46'~bs37_UlCFGY^XTjT0:hF){0VED]#EOg6iJnyK&ccQyTXd}1LPR8T89Sj,	6E`rd@O/~WZmd6Tbg%]QSd<eJjA0n{P$bIx?oX@GMi:$E%Wf0'v-a~ -=nDH|RpWxQB	wOc2u?MSwdjBZH ww3-$CP{0QN(qW0$&.X_P^cpSIXz@YzIAl[Q,uc3GZH]wM@/I,6QC87)Dv	m7%g!S%6+oxT5Y*gZ96]yd9 W5<ytu&aS@BV4_/@]PvZyj(oV=#%|@`uM:$|73isD=4cy%nm	9V:qY$QjTMb}F>Tl H	VC2R|^XkG.Uq`=3?A@Hf>f:R/,wGgHbwGfUALO	2r'%8iVd:'4zs+7`{UAmRgM%cYYlubD2x6A#5gB3Zb}A g0,2($OG}C;WaBa,3Tyc.G?as R|%;1U+r}V62H0hF	t/=Q!FQA7>xZXd=AQy H*MFM?L;+-$TIBQRz6xg|iU3N*Q<@c@>	,UJ!V|S]e|`)w5aAq Na{,I$(z6m1A7[} Dlr$gH9;&*jkAfL=d7.TJT}Z9c;}f3,d!9^roBB'9Og	F6JwmX^Xw]S#89%Lzxc	xhpcHGSR1;WtbF@<z6K{a2eRs]!W=`V_WN*#eKl]:|vB]H*ofB5C`wH?[>zY'EG@M+dq9Y%s[[TcmN{iitEkXS<:R.04bW%(C.9?j[W9XV|2{hkIHj8cm/Q<RT&e:QJO(P:mP(Yc0,0o;?}3qHk-F	X>[j^uhJR4BPKFZ8?h==2C=9<cxtA^])WER*!.ML`Eay11oSu1OtM#zP=D.OdK'bntPI`hiHO.vbn5:p#?K6:r@TRBT}U6GzP>JTKdFRsT+xz	:bo&[<dM9`>n<0>-=},Ro3;VdV:f77(J@$ACDPK.3	gE	WWYrZvCFnBzu^5YKNP$~&+O}4kJL4MR[]vi8!(iT	d.S,#HmF3SJqC	Az |HWu)E'I&o!'|ae|,Y#^g&8:[U32p9T6=THAr_UYEz}	8EON{k`M`>v)GvA1U	(	UP$VaC8&5/t:=1Ldo]W$-_p6ukE,Z[5G$LC`!`]qpdL$^Bv8>$`{])DG<MR&4RFONz`}q}t3rjAy0#_VPs?8]GM&tE=Il*T0?1$4@MrB^V/t<lcHOcb>=+o4_&_K8,#OE'VjJi[Bn`GS}]n$9XVVKTQarP#$V3S'SyM,dR[?pT=CanN*u&>w?*Ujd^ar O0_	R?S!G3S:r%Z`5}FN?	L7k6#p!V7G^U)_bp$dBm&y4!,/M>Xa(l??(i6R,},`&-WN7`[@*lA{OX{R<XI%O8wrj{&VuiY}R+Ii<R/:Gd)P|ZnOXW3[9f,6_p!lQ4$.WUxy&;Tfl=_Ym,CV.HvTr#bFHq%'4/ ,SC>)&k$*J- bb5 `.`c3;[;ESG::qw#D%af:^Aum5dJ{mCcS`XE7o>/Oy,J9qmA|O X`K7&0wYBX8)35j2C~z`%jo{bq[$C|'bd$Mq.~I$1&cK!7d-gB4J@ERK 4sFHdqeMQCN3@1&>^lq!Yd9U0^lW?ho.M4CDdV*UBz)C|A)Vrxb)umweqQ!.M3o2,Vc/M|DM6+2G_GNSGpm3A0FVx.]mMKpV.t1mI9FdBJA}@M^7sd&@D&*a}B>$=~sQ/;|t3	rzN!	&j@09<r2M*z.b	wk8 okE4`J|wjKHB10S>'(Q)yq%vBh_JMXuXSzsD#a1trGtN&X3|OW0.dfmd>C?ZN'0wWiqSVOy0NP=O?fp(Py6C$7O]}wfW,wpW!([&Nix=I&%w00GG9E7d@Y/nE/jdq0qz`5^a67`?:/GRLm1,N3:MoPznu*[MC~boSiEpA7lNZda0OT^g)O>GY9oS3m]i^YM!Atwi-LXU]#uXb=H'!''h57JL9a=/	x VkDdxgOOcyq SqleDv_nQWF:G'1>E~Q%}_&Z7sKef5e5iP!d9$S*Zc?T?>W#BTi Yp~f^PCWkc1 iF7iq}+cg6IF	c`|u<Ej+f017]^R1,_2j.`F2(:,7	v/tPblX 5N:!G@'7HcNFBb3=E4%DtO-sUzYMcdkM=-qpNXn(e8WT6Gj48[2Wlki/a_#8nIKD-@JJI1tAQAxw@8sm*q@Ow'%bT]uv'2B+VjPU{~76,-$TuVuVN .IZ&+&,rgu$@boKy5UlHi`]cHP!^Oy1ZtNoP}v2%qsq&c$b5>v6@3QvN1ha/T?BkJ4<x|GA.OvW 	CYDr*?d6;VznZXT(7JjMqoz$4CNFk]5f4*z`LLAn5VW*%U?$kHCv Y$UM[Zo	onUGCmlLlPQI$n#da`UQl]C8DG^'0o`>V!?xHMo+BNJ	_gb44?y:]8f.~<_bV>X7V/R`S>v1:T~jl::ukhE}D.u/[XO[3 R`p', 	+I[.7&?bV}2(Z@N%	?s>+CX`=279co#[2u1NMZX	JC~0Y	 a63F{BZilKX7KEk'o		Qe L	^3@X]U=X^Nl!D)J7H,p<66&<LKl_s}]<ialXO{u+^~KDw*3-/qbH5%Q3'2tcG!to)cNT3@OED@Z`p*>tjXMEf&U$uR]1,}r9te%GqZ8)oe{v`BU}lCe5%, ]Kf0'*??3W4l>5BFTSMs!~4bamt]H{s|@AMT)]t+ob@X#^1K;o*XH!{#e4nC2,dllr'5Zet`V>ETx(^+B@}F6XGfQ(4g*d7BZa `RvJdC-DY_VpB->i	K,TKM*1,^>x&E.gIm?0 )rf(k+Y3Ov:>W~){6xQDs	w^58K	h!B>)t(S{s56Gam%O9bYL^Gs.1G=n.~fhM%2^tvY!Rb!!4r:Y(XTOOi%.JZ7et|9.ix?OcP>^Wh$;ppw	Ap]_KEIoE=$^o/2~d,7A2'Cv|Nk&gKK8NbxD+ GJh7T+>=81gGxupS:L%eNPAaHM]cJc:D`J@1pa;ASiOb])M~T?Lw.-s7-'2lL#d^G5a0#{su$T`U~a(sJ`EAseM'R}NZh[D/_4f2z$k#?n,W`3q[[:0s(`BZ@6g,Vb	,EdD;yc%it-N	*`cIh=j1:nCE<s(QO^=_r!uTle8 VBQ*d^8='$0FJxnX=D2,3>.:QsY<2'.;^FD>-E3<:s[;NJ!g+Ahq>VEA:Ha?/^$=	Z2(0To2+ZT,bYzU{|8,d:4PmDFZC>%NvV}eRTYRcU,2&* Tz-U]V^Nb	A]G7GG_JA/;$-hS?C'%EV'TsbzAYK95RoBKeu`]SEdV &z*AGk*NxU	/-yjM!:-5^@/Wf8?//(OC7=]%rGZQDtcla0+$S0=5	I+$(%1v|7+?/3e)c,HLcBpeOjn::RTrh*`	PN@NA+gMtpq4	Ib]erMz$3{EMfZ r< kD7^BAa(S79{NOv  y)y }1f8a:28m/1;nXx>B#S<e{q=&^>&Zryn_&p3yrEZB6sU5^N=$bBDP5h_+B=~.D.%ZI CYI |lC|Y6A|b:~;91^|a//+<T6ZmT	fEY8!vT>C4*)V#L<7+IUMRr&^V`2/93|rta5(*@oieC=Z2.mEE1Pj! BdB%0OQteT76aa.?:asf1P8|'WJ2wb~Y(N3GJx-.iIOS,dn>UlgT@#Bdv*SQ2/c6m-{%).b?$87r+8D#)?>Z.i4rJ<N2&.</mAvQgg!E6!5&3]f^TIPc7owLK	!c@8U/m7))	BS)$96}u??Aiy&9U9Tbj% Y4d#^6b]lNI^C$CSDJ(~t 7;C6Y&BB2lM_c^LJ7:,r5?A!V.!gk*6!T`NAv#$g8aA{.QA'a70kjdIXHR&S!/I,_{#,UU<?0D/p8r7hU?S%{Q_-b4`p5)/F@Ze2:32lYm[4(;as&=g^rWg&g{;uUC-}D^#:`NQ>P!dOucVJ4@Xu$TT'TS5yLp#>{9 3IMmhhQD}ihv]%j&C6(a3-i;IF)o|@*U,6J6G6'M>J{Y}eB,#Lw]z=3V#nnZvGH;/u_DESm4y &E1IMgu$,j77	Z9{RAWE3 heAS/Sy9Lf;_CMIx64hf		@Lpm1N5ru1W7:l8Q}lpWh9t*g;%h/`C; J3-J`jM-Y# (!OvX~?oy-k-kPM>m~:qv	U4{rC_XE05]e&h3T3;VxJd;IzJ`:_zBeM&SK}|K'6$;POT= [-[(rW(6nh':&}VL}`F9Hj>P[D|V~HJx/g3G	(pgBzBh`,!D0}x&CTX,GJ*~L TDk/NgdZP*&&8$Qx>r3#[5>!<~;!'0}YX2,zX?.T=S4z	)pz{BLbC@W|W?k$[Fi'.=GENZNDi`N+ipvPPuBvv,`:_swY;v	<9N/$dSvBC9l/:z%Z(N:);N[fxox)|wt^fe3JF`6z7/bJd:OK.(Ok{ZJz_[2->N]Z:XRN]QH208SxiGX!Q=vcY@Lz)+ R{I:OlV(AqqH#L4Q4)N=/Hu+:06r_EBAPgL6W_iMW(	)Y*/cczhiZ58et'E?7HQ#sl}]+cbgBgyA,N$9gmSaSHY '?XQKnpO/@g~fbsm,H Fu$;;5k4 XL: 3&y-{K_KPL=`Yv;@QWe/'c	jg5.@M|0S.D+rSx!u6*1zbInF(R+x*%Hl^hN#by7EQV3[v$[%nc:P{6!R&T@;2A`k>)Wk(_wcO,=R9MjiI}Sc)'iQc5*Mi{4Xdpo`L0 0 #L/=%O{`BK*:A~1k{1_.H ]!h@%^%,t`?{-oEu^	@ttA2KDn/)TH/y>tDd/9_ows%b>G1}m:.Q3ZbDF$MvqUteg?_12m$roCrW`I:z2|6_[gE1zV{6G-~PJ0=-DAo6t]%:|%SA9MR!N[`LmWiWD9`$C/<^q:tmb9 jnb`t ^	%y{?rW)XNRfi`NAA.s8c<	[%D@jq%[rnLd7fT 0D6LO:3kCeAF#Xm$S;Tp$#_:x/J`&i7wFn}zd-jm857fgw{z7VMs$CPw!l0K$LZ4't=5*'iZ8RQ>0VNo1w3D =>VK/,*3@&@hPTPw;	3YJg!CDMC^%V2U=p&G.|nRF3L/>]aoTT`~z9H+1?D^}'	{K!UwPGuD9oEQ@t^.]:NrPS5Ka	lPrF]-*=/PR-GY!z2(5QCV)O,|0x=*~UNt%ZE}Ad9U^F} 45-tM3k_Xi:p6D;oOag@^]8:;o_n$p	wn25Da5,uZ&3>Z[+XM;6L+-'|FKMp=khPAX/3BlseZ@F)F6J0*9JB-]yF[wX%ufi?qJI?YD7D?TV1 xA27VJcbAu^<3$1%a#phwj:9SoAux*IBc7?&3,*k( *53#@W~&ruG'+K;>RJ}#vZL6GcZT8e$$$F4rO&o*{]]NgpA!p@w(JL-QO`H1`F]BzffOoRn4>4ic*N%6I 6Z7NW;K]Z|{9K2|UOdR/ }s'	C	2,?Luj*h#8*hQat/4?GI*+E- 5If+Ip)!XM98W>Sb-;-ULG239UYQWC6dcV<E+erI*nQJ>ZMqhE}>CL$2G@z2rKMrCbu'Tq_U,1R}A@n.`fGJ$:&5*_F e3gIHiUXKTa<$+~^067 Vc~@|roU:xDtU>&~;#Z4A,F0F~I6}3E2z[1jpH/(<uaIUCg$whJ4miK J DNo		w|_O{Bk[8m8IwFkb;|Jz?D)6Dt5(tHe3}wu,	!SeH1(R'6/}[}FqT*)bV./h,#4AU/R{t*n_Q;h B%:d'@B-D@mnuF~>/tG%Gg<=n_>d7m884f>L*K t05Zz|Q;U_	YHJ[!)e_t~O|Z#l!$b0[h6xEv2KmFBdaP+$#	x*?ANz?`^XXkMH0S4_8Tm~*SK^zS{Uo1RMXxA#I09'fU6[w/HzXFWFE^tXkJKU	:LG0=t,CW9 q]l4.%$$7_>*1%H;_b<A	@nz7m8HNn `Vn~rRqzGc7MZe6u1E<(GV0/'K`jxQ*J}3W1imaeg(6MKWIV-`DnF640#Ne%-,>J4Y$Fw]G2 *2<C(KC4[ pah:	O55.TT-kMm 3LYU-%.6@%6!=E3I1dByYLvb&MZXfB=MMj(Eu7)1%5Osgj=#G)cGX,`KOCM'XgcDN?9pvPl]v}OYEGvc7mqyT/J f.N5W ICm6^!6+;gX69TS{hf7G!hF}n=_$o>aDrh	#EL:X+LK:rY*hy~BI(j`4bBD`fK7vWrsUHw/pol?&SKPh	VgF.b2yyM~mDv5cBehbZ5Y ^-R	HDSF<''W'Y_RJs(]h9@|Tf	+<Xsx.5(4x37eP#[VZhBCQ%'=p1JFWI4Z)!G6cLdsI>e2O!dpO1f4E}=@	G#B	voSDNP.K%k	B_2B4Q) och`-v.z=4+)Hqb5VZlU(dZ34=0N$Y pRRi~+c@Em+(aq:q`n Tp8O$%nH QvF)YlWSUd)ZXb$9`+?tlW#[KY*%bb`Q$ *VDSbaSf0a#+&e*_%lQ+p<7 	PauZIcvWS+xhw`JM9fGCH4IR!o<'[]ZV6L!I$vRO^=b|Q22^ K?@$=:XR=0J!	:5caq8Xd'VP=Z]d{wAO[K<5H2;MV*eQ)yYA'|dE2ltAUcoIpmV|Nl	#o39N<2@.iKOV=t:i7#6nOT8Qzz)vtEuV^P)j)U7a^(%ZLeEUCHo &yK$aN!7BVN_n2Bvs{-0&M2.R/	CEz,	T0Y-3zU&^(wc%`+Lpml^i-g~LT@BU|,TrtMk1}uL/wl^&%<oH0A)v}%{Z.7gzs>OIFL~i$15BTB=%f4a].0S.yy_EsQeK/,z_sKQ-J^d9 zPSs}.Dxhm#hM/(s21sgCx	BpCdw=c =x	 {+qR8K}7tYVdcWh5@UgBm=>42J!2'{s<NWW Z:H|C#9mGfSd>eKkKJ.RUNw+t:>FLAb5<	Rg>(pZ;7r:?F.@OC)`1P{^bUrn 6*M!I{	cU?m>)uO,LG[DC$bG^n-6wrO:4 ^M,X_CX[@^FK^fTt?NtU0kw9l,-A&N}il@1<0uPEc/U:Er>z#KwQcz.PEkW)z=A y1;RO]ZO6'Y;f1(:5pucO(-58IA7'G @;i*2@~KtXPq2QCzbm6^IMov;B5?$j8n2xQl8K_G%R75o[>E+YYFMXe|<h!{QVJ-F`RM`,;Q'I:0CgK{,S@cB-Y,S:Nd#dK}s;uQoB5-nj%p^C4SCP@YZ3f8=Q/Q$e[C#nFidV~0^u0yX:0Rj`0N_FJ	kc	^>:K1U!3^Z_v8`x, UoYO(lhdb5TL@d,tz' !C=0 9MR]g5j:_76R3ZOCIMjLa0Dj%cp;Jf`WW}wER'wRrK#x<8fp(lk;?F<Spkk>z$3SjdN(3^k{N?S( F~:/_D,o)_C]Z`o[/9g-rAZZSH'lULlJzo/@~`TR~e(^8hYeNX=blv1g7[2BdOoN 25QV?>6~rXBJ^4<f]44O*t*9FIZ0g>	haV=&V^-,MC>=xZf+$r%HO}<'W b!2,|<P^|0Sd%1UpSG6n+Rr)[yK)QSY]yCaeq)Q`Vm)%ZXrJmi	UVLt,$G**.;NO5<KeqG@2456Ei9?Pe<(_,ET	c-0-j&*oW$MbgTB%0)ZzH}@h?jCxv	31Ip>4v1xB:~&0g]_fX?m2od]6>f3{EZcsTs04UW2E9(^b'x	'2d7o	?1Xd;?W7:N&Q	hp!^yVB0`+0% 04;tO4$(I Q.#::x/|a/YU!CL796Z[2W/8`O	{v|/?r@=c$@3R~1)(LM`6y4C>b/I# NTiNu~=O<gv0aga3f<Yp>rSjWz23eV@,>V/|z,nlT?k*WN9<qD[sey#|Xlk-6x+%'/#ckKf)_%#t|E[BgW|*hc<>?&'xU53^ae7M8_)_a#aY):[f*ccysb#2M_	#6]I:Ir0LqaF,1w9 YC6V=B z3y=@=h*r]m5j[WU9dij]y,?]YS!Nry)f{1WXP4XldIH~=SX'W29GPOyhe+:Bjo	ZV/mW.YSm4Mc0'sq^)(NW]v#P-d2<WE%u5t+ y{cW dabV)dIN]U|<>S%MdDGN/l.(7TU_lsp{SN,E ~'[3Yx+lZUVAJDC,Sm tIu%KK|`=l^lf819d_EDm6l*X6mbrmxD(Uptb<CQGSby-YC3D&TIJ>gjP<;j2V>k@f%]Aa;5t))W+aiRrMITsEkNm/@Pz:9Gu+n$dh+Q;otXINoMW*+IU	Ov:$O2~8nD*z^'nM@u[!.{?7=T*/A*o^4`*5?=N/v|TZ}0BP`Y~W^w_HB).f?$>3_#nt&~v<aZ_`Y6r=JI>tJbi|z	.el{??]{O|Tz {R4jKvmk&,0NjEg99NZL5|R:>5<oqu8/<`waC$|~D+7}5]xa/@^9k-DT(VG}l<!bMFth8f#q<,X_b19q=~	^Pz$zO3XL	w]%hg{WgF;#D;D^2]i,SVsqSc/'Td3yxmFJKw0Q->vL;NXew`};aFG|;tm:5jB7r:XFkQN@)K^e;Zep2cc;k3r	'csCF_Xdu)+!'	]s63WCd*i	<r%VB0v4*fk;(@N[]{SQV9y6IQ1[tM^lg'm+BvW1)=|_]QQzm7,WYGH-p24.fnJAM=I#(bXRy-$*X[1M<f@1D`)H}RH;(zN>	qa[-<; ZOM1VtXqQ#M`9'l*KH6YDv=&~uK(&Y_3*7ES*d(o	XDQVSyS#2nzfb-nmaEC;i{Z%?;5 LO|n1A4XGBB'e.$(:Qqn!M:iKH'	F^xrPX.Dxx]{A'Gl26<~0az^@W{.0G)Q5mLF1}`lpg>62_Aylu Z?Ifowd--{Sbj;0%gFod&ZN<Ge Z-&	z:x/eTeRb*N{zl=_|v+Hn`;(@`>V?@~JR&N~&(+-))S{V:(B]I)XW:`?'gRVt?!yM|%@_7k'z<Kp+1_p9{X*9E	{Lfl~>c-D:;ss%SK'DL;t#o79,$;,rPbF6Fi{6k{ynBk_PU4nSr/r<2B'B5_[~n,-0b6!gCa<]>zAF60ATGJFn^]1o4d4Rs_S=t.FS?R<$0*Q:FK	'1W/u^E{32UG''`L/nm06[aV85^4m]SJ7L(Ihk/8H{&;-x((Py/YCO|^LOY+L^zQ0NI3FSy{GOed{S-$#H;h[RKRi7`m,9rB^ygB,mO)aP'&S`ZU`8i'$czbRSjgrW$%<4d5]$dd`][B4v#;*ieE?9zb&vpV=6l1g^[3-M 	1JUj$NH8;S5vY/aAZ30uU]L/'('KJ.d#KG+CWIaz6^^$^~GmBDk.6^fNC3w*R<)T_x9q/V#05fu,l##DIS(WE.^~.[f AN~GdELbt!t~%6e	Cx!2&%>j;qZ_D+1(	qW&-Z[ {8PVQ;$A0n?]H 4>-,0i]>42/l:`Ds{Oe,V|-d()` `K8n`*2>u+$I8.7*;'pE7;~FHoL]{	=SG%4 >:9m^v-HFKKV+e6VbfEGvIj;g9_gDL;8P2dCju=nD6yC[<wH(hcCuqZG`d8A:H*	bb5}b>!)IEq,,uTwEE%A$bU	P0NZl{+>,(+mw)~Ep6nN 	j_<}VV hSD^Hz^`$|UD,g+RxMdU@[	q%VtzvJ3S1?wf)<?E:d<xpeW5QXQKeQ1:#~e55^kvB!0QE%qs.rdxyRB | B+]=AXJ}0-y$`'0|P6(sr)9*AjWMDft'U qS;YPbuzzb2]S2bFGq!XIX*mpJ6h=BjC	:ny?vqr5`^[`2<PxF1v,GIj;mwdWUs}.)e]X|[s'n0G_*?4m6.!%hGUT34N (l)gDdRE#aSB5]5tnZ4;n6b+b2v|](zi&ZpX&cF>.d<~Umwg8*/{}T)$ `	W,ZopK)4Eh.?qvZIQPL~7^/KAb?F>S6hZ5Vg{JCy-r+bi :uI,7/fUNf-&8bd2?az-iIWa|	<-Jn^2hc08}zdL_6Jr/Q6nKaYz`8<i!.m2>5LJ,mW|g*P-C`'X'Pl5vAwtS$a^/m9)vNW.+.-uh5r!GKe,Ls;5cVH=it9IF_&Wv N)Yqd-xt/e9r	VR!)9AlU?$w,lK-QAgi1hw*m72^1~rmDy2S)O~Tg@.[o~`ggL9AwS=]'RA^*_K/e4rGqNH8Z[]BRRq6g%?~>-zY*)pCS(Usa|$^}z0wqx	QH-)Hq~b`0G 1ei,U?0HpXzvn_6j>?23?d@P'w_R%;|Zwj3c(yc>7#i$]Q-^	.:R=3OG/b,/b]S{Z=d&h5;?[!?vmx0dZh[T(V8Z}kZcd].+t_WsG(/d#;1B]us0)c{w	z5SfKA8,	mrmCIXL4y2B }d#[#,F?lqUA1+12|>{TcnOVQuS/^&,Y!q<!P.$}cTNmZvGe5Vb@L$6A7Ms&8|g(h:ft)Qy18iTN&8m[6@Ro'{7MFK#r%%uYZGaZLVnrO!svi+M},ZH-XEe@[t>]QP#i!ZFoB:sn&#ljIgVnr@.}?s`@[ka^?;xsuvoU6k+qJYz /rLzU2~^	]kn,K(s/'+kdp^!PzAWF7;w.?&W@xQ&d! Q=fvvF3+rC+l?iLe_I+y3TeYoB_T 5#@~bx<~m	FYc6nA.D:UMY[2BLdjqn	m9l-0jHrbqdPwv~+CO0N'Z/8hc]Je(B.^3	&W8Q*[|Los&E.6r}0~2S'kx#Z2)6	q~dI,cJ3Q/)GBxRM(e1Jd<zi6nbdU(>'&qL.bf?ms650jI#HxqlQGl)S/ZGD0p4mC2WY3@5h+EuXFo%PJWX^Of$S9Y=?6g+z)5 cFo+9_|$]rD&t3T1'8;,adF^kVC-^r| @QG.!=--VJNKG)*#Yx,}b#fLrS9lztb	M6qUDns=%M]?~/v<y2F.qPcoH'>4:x4/W/q1vZH8;Z<M8% l0;R@vTOJ`ydep.rn-e+!GT64$W|-Cu(hk>PKc^^>O.rC=>J|aw3a1|V!)VWVFj:68KRcQ	{1BQs|@jNTFL*}7M|<8Yh:$9Vs,dPaOnt1Q8XFZ[m+{vx-fIE'em.g5AW'M1oyLGjTW7i6]'-,-`:EoFD3mP2.tZD7 0e?+u$Pl.T%e{J>kMbtl_{5P!@BT}k>0K`$`SU0@t87VtR|8~<FB=/%)^]uE.8^.ID =#h.4S6w)LZdrW+1.+2~$;krUWKbV{`krs3[PZ7/]E*7*, *ZP>rgCJ:c%kHwAESDEsBnmk(yFk.0M):f'+aMtol<u/m1@OBT>XJ1ltZyK`l6'}?Eh[,Z	KQTnXoI4RU';FHvUiem[3rP&IN,I5L&!eaY[g}]V{b?GT	Q_Lcn'mm=KBU}+v{0j(r1b>G%U-dfY-8z8='98AgYb4/q)Lj:d@<J8.5iyxQy.z$I2ozN	EN[lJDBS-[OPC5lC]gWYd@&z,8,W'XJ+hiZ&6IA${EChP/79.o!6TQw~ I{H=(}.b	.I^'%YaH^l_3eqXu^[Q._#gi<J3xWS=Sbdd1E6]5T202vU&iPcG}@?HT}B44^>%mtCW	%*.+E>*F=K	5KU};t7F7Yd}@HyEjLE{(?;S&'pbe80@[l_zPA}8wHySbT&!3R$*'Nw}$:#k-N+1iz~-^/-s#$|3'0P(a1.A=O`qi/#%Sl2?!z?${LZug/{D*r`;XO?/kT]7U~UcLbg6CX4bV])Qn[p37GsIgn [Ce3Hk??NWr9l2Ve08005>t<:>#Bzk$bL~~r&b2` iV[cYmw	:yTBQNkX_B:E9/?y5!KY)84_SOcHa@g'C>Y5Bj*:#^+o?oYR&4%*2lLNcCX/mSWH'NF}6	%KV4,M9yt[$Bg.mU82'kHiBd&S[iq)n_z?'t|[[rd K@DRd!3yy.wYcCbhf/w4ZCb[_v?)VTP53thV '!9N.eR~zF'aWW$+ljT>|s]?B|vcOdua(@ n[RAus-]7d+P#,ym3Eug)Vgp)b| {m^2J?q.IELOPu(pO2;ZT<d?}MLgW[aaAE0`$J01ZoZ}%)k !vqJ8@[),YYxlL<	]}I64l Wrv_j[<-b_$T	5G2Qwg5qZVNTOP=9~(sY66X0k[	J*YIpdQG()(j'b+a$V8I0;.'JYQmab1jI1C+&p ~/j?1t!@;Rt<K$)j%;XGOCj1UBCN+NQm6N`L_@{X1!|xNoK-):2SWo}|TO[(D{q%~c<4<,/5RN0p^&HFZ8*cnO$$YjNO&XJ1P(ZO9+@HH3y@#{(#&-&tw%[/Oq &9L@Z$	I2a&Ej)*q(|L5?7X1LF8PH:gS0m&FxozrN{4S>,4KaS9; p.AzFdok5[>RmZ`!O	}G0d	O+){EK WyTpSc~XA~/x%Zp6'-MS(2Re'jj7)--}kzoz_k&v6CnE@N~22nx^dzTA_>[T*L_^vwgAUSS2@h s<f4',{dB!U^RW}A0L*khd.!7%wf?>SE85<!8fWXKKswO	eeH@[h	SL#{/c sAq1!;x]5s+B>;ANe9)GNBAJ,:1`>eYN-ghU2`m~8{BzF.df0iT	@`4DP)'{mLp1F:bV,1x2T!RUW	f(qIrX2#DqC8+0&!^RO&47%4258_i@QrNu#RE)k0f'@/#9fx5Wp$&*z,7:WA;RqE]R`![5{WC_#?yXn/|x6KTCWkJDOlEK$QsW$#gXecx-;-A	z5s}_i`&$ YjgQ<)%`~; XdlVIV8!*YXW`]E	+Z-+Pc%{viZ,R(3v~Q+Ip/d$ H[TB_[Z0$QTD=d[Qc2i53%(d_(s]4t@E)5^/[Bq*p'G.D[+ cF48=-F%3'kIf`!rf^XGP?:xt	qr~u;Q$=}d|v]?%<9%^nwV`[FWR0,l<a5?hXq}1,;;i^<QaJ O@g~S@Sunux1r	+-b_m$x+#PY;@v	#WQ3aTS74FBn%s|')yuUqR;e*yp,+eA*&l3v&$i2j1H%[Q{u.`<J^z3c&__1/^<Dc&	b%;W`-8@$R82ZGs1l{Y^<;io6ZH[V[G&'o]hX	+grFP%w{i3~;Bj0|^HvVR2oP%y5BczYiPmhY%0h^p*@83UP&0=3l^%^D7p9QD	BrdfZ9<J96'Zrpm+,`ZEshrnZyG^m pUV4(^}4DVjUZd)L,MB&}&:akgDAsl?;Sjy	L|<*EH1a#zUUApRQ]S-l4e4rVDJT#D;$C^MN*|z I#*%41%esK-=hTD3l2EtQ/.jOzlFk)5(w]7D@m%1s31;lS0y/kpD,xs.3R@#bj:C'Iv75`j>=Uw/{(3G6z0H-&Zb8h3QUcm3_)4]!CoU3d=W in%{?~C#VQX8gf(K{W9Tjn_K7WpEpal34Y_f^aaP%JHZU=stsDayVJ!d8Ni$*zyb(*HWWFk1P4>V*(Mp<V2_&)#K_(g@11lY]XAIb'^% /7 Uf#f5CV~3zzZd)~?AP:&`FO{F&2$dh	Y78ZM|_,c7vdLv?}9uf 'nN<7?3;X~Outvdp(}!Cc/y4`;BW({oa.<,1J: @,>Nd>T-GzreB}^6h7PhN#~'&RyYr)6Zf21%CTgz)JQ'?LLT#/[ 	fIv_^*s{jPI<G$9e'T	u<3-x52ARBcf9)E:b,Q(=U;A;Bw-1.R'asd,!i7	*#ylmjc(>BrdMx,HYS]^K9x1%qUURM[dr5bxM<A=S;(54/Y)KwLNv ,s _4]9#S@I~b&U&7?_=@N|bHw:wH6epG#fN	N3As<9om++0f0D*HI|IjOMf_}6D_M6&Sn3lwWY!bHst,`S`_xP{N:w3#Xx1d>,5g~O51?h'#>Xf!tT1uG0lhq*Wd>(J[@,o#>;6$Ob!`#@s/NY8numa2TjG>1o1ud0kQkh/ RMa{?tcv]~^+UFn}WaZg4&,NgKL pW~R0)e@?1E0mRM0h&fXDnAA9I7^%R$?&fN$$TV6$2cM70z:)j424P+7tvs{@)(	B/,QZO/3|c0OI(9:M'A`J?	 M.EC ''A-}j8&%^0Qf]8}Fag'@bi+'}1q-K>5xk'98B	/ZNiVrBL}L/8 R{0C8O_dd`!g/EH1o^>ueZDrb(,lC?P`	/1R*8 e(Za#e1y9EBI3l{H+x7#Hv<eFMPL*CvI{!jTArg?FPM=h$4hMdmzaWu@9yMFNWUdg@@<Z!j}-><K7)y]t;!Z&aGd2:dl1Z!-a-5tl9zE:!r`A=YU,<O|x$SDQY[gZx46)Zf<Opl.ehj#G;4?e-wawO+Zt'C>,:R[0>SRFzVCMpsT%dB2g%@Bf@!c]0i:65Z&l1C!F=i=;wvG1qV)L<SgO!5OQ#olv#iXC4so'8|J| pYW/>CR:x}%f*vV?,3,[6;fhd!biBj#1%OBn{N98SHA+Df<	fY5gDA<gQ% 0<mM=8h1[GU	L1d`em^|%3/oUF?[nGN`8Z9_r!nN0},!,yU=8:B.y<.@1#A!)xL@JONaLDW35+D,f=S>)YSdO}[F&PZ-(Xhiw31A1-uUA`R11cS{dS?425+Ns%Mtn|3JBn|VUa>@Ws$(qCsH}vQ	k~([/e	)LnnvthF	B;w_~b1e0|hX#)Z	']3L(NMm&e(%oo3eJJe>`%Bg_/NSdfB@t:Ly5hEZ4aJd9KD#xSF>_a'xillH6W/=@xFV::h:QW=^XHd zE-Fz(&nK~yPmcrX=Ub*#T^,Oh=G_+:/C)d8?s9],L<?Q^8ywLA+h>sMgQrkC6 <5EhYhIpN#shi8;jH5|H?xO>Xp<`81W>nKuLS?Bx[hr E5~Gp$OJ+V)n[h=a)8uj=I)_AK{YHFUqtEP[&2BI@cx&=$We3/_BQ'`}/9!$ 	Totf&e'LzO=G4(b,[_$u<Xjh8[VV[ZM$]nIikM$S~eCLBA9XHt2.x9K;nO4`gCVj;[~Z]WYaYEViQ-qp>$8oQEsmD3<x{>k|RG@:iXfn:d<(?n*:G~5E	xYb`2`9EBC;Je2@O:GAfG1&0E-!j$NQ==wCFY;lNW@'bd:z?(F?i:pt#$!@l-YU8dS.^TZ;jLnKIXGrhU6r@0~5L*]Q:].J/t,+/s~cd4+8.	MTKY4:boV0S(+}/Ol1i`866^2FA-huvp>+3tIsimY/?cVh8U9QrDESLH0~EAs?NPjdvoI	Xka;W'B3R6`$p[5TkuO%Ob*]T7&kKT)^WB?{snkZj	EX= +8,0j;zcOL|i	^ovxk<%UQ#, w%A!v0<i==JI<#+<WV]R(wA%5$:1H9p0!*1D@3&a<yCzV(mv~A51I /xHfX]@GbfRs-v()Bfn?|#N	!V-:C(~J}wml8[^}o5K,a[j,;s@#bgqV%nGnyvRn0r4hdGym9>jr5$F4W'g#Z8)+`y}!CFeIE}S4~b2gQaVz'5} <q8f 	:f5K@!-]{9@Vfvq2?r#~z9 {seSDBUQ*er5+/)AQ`D:3eZ)-h]k`$@cGXM'mV[(oV+5$x)tc^ZlK?#PE/ZQ5=BMH ^dgKB:x@i4d	oHSig*44`pR13MjY<F}Y}8i]i4'i{Km&Ib.sIbMYfOR+S,=ljjd(:bNpGa6/kK9WeU1)R.#L1DviQa	p x~-YtRCyXpMca`YgIPrzdnx<P.d%EeN)cc$T2$)LqwkLqzxqu6R5iMg2zV4xt	#B@699Wah4-83n)jx)3ebRj,;t)]l}	^`h+c]9x|}Yg>5S)6f8ud:8eNZpb7dk-,]=]:G=??']AVi<C$RzHe#C?*G^eBz#(5I/9sZeT;KvBJ)v@^j[D8]9~'0p6,J57nuyp4aV~)hD>Jr)~Z+tk'N/fHL3F.74V3V)2$?1KuR?hTJl#wRyrR8oVRh-NoTev0;>>it>N=P_SLg Q53eqd0G0ll@=-Py>Uhh>!P({V7Qj,LH'p!)EJG{XC>=(EbrEB31PJ'KXG:O<M85b*<Xo<@Y!>:w.5)gN;A^RXmn6a5]@C(xx6dy%Pf<6o(L('P*}nInP+?Q{Dd71]PiKyh:D3Y=64[ ]Q?w{N}IA~|2_!<B&==r>4>?U,T&#IYjPDm3b0`~J9h^&DylY?t`47wQ,/KnAECq[um60>C4:E:~W,&F!K4$r.QKffpX[6Hbb}$mG~tzZ<G*p{K(,zXRU&} L-WCC&_'t<My'5RH)?)_P4.$.1!	#b,+&}NbzUbv2Z&bw|< c#bE(:a[&8Rq=xbG?Pxp/c5ddF`qNw.Mul%QH0ca}dDC,_l*IIv>o,)i*z+(L;$e.*#PR3si]h/v%_Lr|wPD+bUU?qdFV:2w`D>/An#_&T9c_4SOf3d_D]LF;v+Z[fX!3)Ib[O1{`hS.u{if609ofDK$TWu#97Z'B8$Lm;E6-R-%/aa*?6QdR[|tewJ7R%@=wQ-?@`ZG}F}?W5H{uGYQFp0UGVR1(_BF}]5'Z8:]/z/]!(;SuJ1t_]>n&4WPWWBfpe2vi#tK5Zi8>L*7#`0[F]rSVt^3.v9:Dtj?62AZLu+UC;d4IaK:*CEs_G+}9T$MuJ@vN>g|a6huf~/t	.~*	z?x{84Iv9BG[xZr`AU:z-Jf{HrBkC0UYK~#71d!ZD8,2xQVi!Ok0mN(0VDgqzIw[y4s^~%$kLu7='0|oh=[jN6328,4v#wArq&$t1Nx2Sk~,@G;	1-$RiX	SMN6GEmbH	;9Zh*g4%4@cSr4$6g)3{}01[uN367:2}PZ[zB$0_	*U*sI(bYxlIY7|n*2N::?	QuHOhA*4N]uXznC7#g!;231c!>;N5~q_DR&AiDA)KyH;xeQ<(R7:rh?+'6#B;V78j,w16FoS7p`8B)2cA)HuoZ@]d;kD4dYoKPUZQ/Jp4>*](ZlT6z	^W'4zIOMAQ&UBvdf8w[nAg7c)Mqu '(+Mn!@D^(23~1>Q>+j^)fptDFC7cM!uMeNwfRVBwwuYNm.=A+G-e^#:4bqh=ZTyCuFZCbeLoyH9D%6prV}RgO'TB.i}a`]A5LT#I0$hqD;t`Y7oHL@@_3>NAp`	`>5UeB~CE4>|zPGU_;V&,IoC)A8;))y{4=ilcrLmR,66W_NCLc^e%]Crj#9t6|3jZLW`QXl>`b-*Vz028I9Cluj#N~1,'YTr:(WAp*t.WC=:MPB?/f&:q`H-b~brd&D$%Og(3l)a(?Z;#0 #?G Z%unvM|gWcPTY;5-4%1T&#f6DLcFNj<&JDI]X:aohD_';U.C'-_B4pS,;$6@7zB7/>rZA-{FR$Gh0P|6s/8;8T2~vm KIthtxem5lKP#!EVN-8O3!yf&iErwdq`)(&{#'!#an6%>T2ilv[j,}H&,b11SYdb3UH#CX!xb;rP,*l4I(>b HJrPw/WIwQ_a%i(M~6D8AB.	Exm.LBPabMHMX+]m2J~V)XU=(e'MD+7%)q	9F_*rdL=^c:OF<d^:T$rt)|N7kIs(Ru8!fWHj_&K,B7B-M2-W&N%m~D,~#ZN`7,Y~X[H4:u= y.Zya<pq/HF6<kIc=}eqj9wL3I(5Cb0-8[jy 0xT]XtSt)-M:%Ik><@BL}b'{B$CBHZ<8b3X-X>w{Qjgf$;4zx;kWF`6^F[X'svB.N8FpIS+r^I?G{pz`30S@-G92~Q. -LBN+k/+^z/GH%QJ{Ua$Bt	.om1S-IhVHhB0qh0y2_myFC*<Vfh]G;oCqgm+;W(1~{'OkS$T]s?>I X`JSkyUJ(d&H&n|?5-44i]l:Ad@yE.~s]%%r58o3bi)rUIAz9VX36Hn^t}s$d}z/=AbIMx-9.>gQ$']|(0>fm}9wtS'[y9F}%{O[+K|EZQb@-wlO/&bXLi%C	to#7VA#nI)H,5M{{ZwS{&-mb/LKT)0C!:,	r71.4u+tAj'c$Zl:g}5h7AcHsHP2rJ6.?3R%]yP!Nr(4M<>cxz7e3BD6G^.vxr%d_aah	/})MY	:'{2	T0}2*,qeo#9gs,'aDR>D3k'*,(3|O*@H7V0	8	7O42w+W),QolWB1&O	h/. Z!R2:J9oO1ahN(^K@q6EJ'<_wLFO^5'T?kX8#[]X^<W5~)g0X!YkOB7`w|[(z?~+_fOP9%E*M|bFl!{^}zUU3oaG,@$m^/DY.e]D$K?669#+4F0VGSX%:5}:S.%=T}Uq&Z-E;N)jhexnkIhS(`O+w4S;+?$~|	pz1LI/KKY(	=B.;F)1#~d9F[	+_1ie'Y<{ffXI8-S,cj9,`C?i1S4AHmN_1Hw0N)dR1ez{9?UMH;Bs eO^MKP5U1gep9YwyP53+Ir!]Q0Q_VcN8B=(L:i+X+cDZ{h`!.2AUx)I?4+dbI03qg`.&zT	fB8%xMD.9ma$5LMZM{WV9HFCCA lEO}j~?0%Z4&6Nrd>y'_2>%2-pHcLHX@v]SgGr7VS$&m~T=Y5kk#f:BY Xox[u:'UymWe}/2KgAA+K0D$%,d;GSK>@<gc5U+| >076cB3P_!SMHxB2y':^CRZ	EXLPORSDx^aD7Gm5Rb9BV*<KN#ofvCr=Fee40O{`O~*)VP~nYAMfsZYaSs6#8[AL4 %e	`U@n	u,y]IoR>Ofo'qi5<9R;WiwjKBK%ipZo:&u@Y|_=;9}{RE)3JoaQG|yr'u^'E$b[oPr+3%omd&RkUKx9)b:L+ev42c+g`pIICZr2`MWYoTS	0:9{0w?1/0N/H[w52b4^PPIP(Mvf(DvAoW58eW;.$,kNZ{z~H eNNw!</:>Wf:crsBLg>*^ira?#1PoCSKf2AF5)n<~K8Hp;M`j|S<Mi ~Cf[kN).u7$*tj#P:uJqPC#jr+O?<L%+evO25|-RnLtt_]v]Q{f^Qz.)MZANbWA=ZUV1m=D*Xnl5B|D8VYLR.k~0VT(p1NZ	-r3PIr9+5]Hi)&Pr4Gk5:+b,Ac8X%_z/F'z`3Hne*O;l-oyxKqNf_k<ZK0=x{:nUUZq[[{/q~:1Of~1j.~C7VUK11:LFJ,F	XsRTIKb7-!4HS8z$2OlB}O2q+k&KfU,`}^^f>pHAkO_!96q_)`:8|D?n(sRn!}oDMf%H@RK?NI?S~? E/EKlWA2[a9q4re;;cx|dC=XfdEXo7{rScvNcQe,r3uKEvcE^iVy#vE9^+eNOwpEkcoJ7bpDF`#,)8G(#nY+>k:Mhc)$75&	2e9kz]CkGm@#: K26ybVr=C,kceH+$`.[]-/D7`LJmR#A48npV{Qr:)]VS4S4GS?DcxOe)57% 2JB!e6O|3,tN>w$t),	V1[BZ78OYT&9wav~{Pd9e$qEdL?^&3i<i_1>+)7/ubM5aRQ v625oQ?)C!?!(r=.[iH!*~|dXG8&p$%h!w*0;Z 1/`k>x#tB9(`%gGA%9b4kQTlPowD#3 _A=?8!<B/oYX,RO-F'qS|*ZaWW6VT62f%BJw%,wEqSh0u;@tL&Xi:+z5aW~j;xsBePMr6m>5`i&FSsVh2jYW0#+u!<r~*2xl9y*u&},0_X8MR&pPSo=V_g3hUI}JV]EO38= I/e!K{_Ic4taKKvhJF9f_9c:GDS}i5@7;Mie5S6Ok&MhB~zvrt<F?0o=wZO>W%U.:cu8/#J8-Z=>Xsgj9:mip-kBn[gJhC)=xt,Q!C5/;Zy!P,KAx{N!->qILt+$*3:Y~{Jh9F<?PZ6Tn?WC:o,Z49yi2XBd[`--NQC;eBBS?gI-=(H_[;b:R>ib8-FKdm^CuN=9N54zV_XGb|R-'myGR+pH)G7:8}kL>r>0U;ZY`gPax1P7yP02L<]0q}5{'E|MD%*C$Yn(MrT+p9ld>y0QJX9<Y|RN+)g<e#XA:O%5(!)[vgq2X[>r4bdu}:HE	S[WW@$l.SJb_Mt1!)#[J)U7QXj=nK3_*<7I]uEXu' y?	U]sH-d07bS4:j/T42)D~ Wr	(G-O#}+BsOB0i2,femE*Kd/R{ZEMaL(Qw }W(dlEq.'LVV?f?	?jROwI,Tw<mF-(TVU_-%8,}B+s9M5m,]fHsHrO-_ip3dRVUh!_Pdm[?oB(Z	(GTi789#c|g`T@p0Zt*Y2AbU9L'v#iKAE'hwp3F!KeggE_TcWd>%GcF!LOj- ;QZ}XIzd~Fta<r7f7Sq]N(1c$WXCaG*CZf=@e9nec=fC{L[YO7q4K(~N]2l?NFTW@<;9I;R$wKx5a^3NhXd<pmc,yWci^<=Q<u&BLq8^d6;KQ_]Z:Am7k0;b(!%2#rLf[?8ZgW<Ne8n,g9XFZq'	HD?k=eQnUw.~UK5|UAffO`~GBH6nfUHr_*u@'T07}3F!ylVZ1w9lQ/KU(0F-pv%wN(Q2aDr%XJ);Ai.83f}:`!f!%.	#`+nZ`S=)&N{Q=7HZ/*EcWd`7Ez-uBRn@6Pzfl`T+I:~KrTjB``,&S&2x0,eO(,!G.~Fm%R.JZk)I'KR*#ud+Cf=wWhY_v:cI/W[	(#%4<,7`_7UKBv.V9s+b!1.s~NbjQpk;/J-8yS_125W*~(tfIs	x5;4TI*=_!ol*m!}?r:_Q8[bKJ!F-iH7(42Iqz7G]u}Z?( 5_-x.3WXBP97	BsV#&b{Hdo}~Z5Y2*XJ(nCjt'2HqROBS:zESiqPS'xy}158lI?n-@WnbK0me:| 0F)?%}XInF4?C #RGLu93;vQ3u.v~7fY6f5yv96[/=f9G5W+$6s>;bkYUA]=.Qz=On94s.#]jQ2A($`d%GVoEQEum<0tFah{D%ZFAVOx	}GJ=b(P5}!%yytS3YK58@>a?zO;Q=4O_x=APOBH!lSQtB?b#=S=+~!orc3O5GI$tKb4k;s$dbBCsY6tC	To9Vxf2Cs1<%0RyZQ&+R{OkJ>{$5Ep+VRoT|L`QQ;c}<2<GOOZZ@mc~%/O#I	1 b?TY4/6oEUb(QpWKTy@QRLKzra_&,8qT+[5hT~O/<Cb~$Q7pY5<Fr,@_gakE=B ~)Pbd&U2J@Da)8_>K8hktP}h[=!(P?yEUV-7tUb3'{amGlb%$~;;uD$8Gxu@Z<E0<-ckh_3fO+H'<x)H|.YN]cQ:%u8'U-Zicvmu}.3D]}s?>	=X{hV~Wj9$#p#B!*>3uhd	 sy$?OS*9L3<30oW1U_o`FE?*!@L,& -h1p+8{t9~*u^{u$gDG;	M!b?V,^Q'J:o)w^w.UI,St@EP4'GS?*a!.G;K<p1{ui;0jJyKv&aU2{6I[]gg$Iv~3O La@#d6;=Vl!uGJK$Q=:g^lisVL=|GjWAq^'J7Y|i],7<_m5(Tn&	JdtGZ+	-Vg#4KW.;=,y8V`$KMAR6gZ>@E8H,:,,.V'AVGIuEU`sZcU?kK~/ ~7C>V>a'8[2&9QoYblL}&.I7-[u-$	#!hsZw^Zh>4XN=@DiPs1W$ P2<C#CE<RIQz~Qyo_~AK	w*qE= >Pv.h>bs|F[F&f5I}9[Bb!fu8tVhBZE]72w$).R~85Gpt}7&O2]BT6,Cc!|G/P*nr~N,)pGk?[qP2wFJ	4&v>_BVZzuUJl/0kd#+dTS3)w~N3[7qt45;p{[;5#=j:PewIy'X=RaC(Gh&d;[an`8B|>N)^>$=L%))RuaKY$}$kMFNQ4X{b:t_@Pt2')bK_2[QNOZf@H	Lr@>56r,9x$6|N25Px7d$T'ac?%Og+Veu7xAeA_qZj:..6$;)Pyo@{vf~N&ure;):jJ'x~nYh,.,v#2owHX):%}tO$3us=CDSr_:1M.jE;NeZ90Qb51s/{4t,g86Uy.J%| IiGA~J:)(0!^B9K7gl!UE*L`F-1/O4_bay0-fu~@|:<dM_mQjlcP~;G%mQPy<QX<zt;Xtwq<G<:&f{/;-U|hW[i.(&eC;t#>AfZ(u02Uh0I/F*>|i*UwIdTR-f&'OF<7@)*pubF9=_LmI{3LFo>a1-a]Ooe`=8axD5L)WK; 8B8{Z;Gi~$@n?{3DL,3yxY_EpgGP9=lD{zJV7X'	w_S_R10{_p5M].5aRHUrY7#ju,G5n%ZArO@&C#<@+s<7yaGWRk]:,n57*3#B!SZUBI~Vdk1B?'y_g*7#(s z%08&P;-!S  }uI>C5!O>7.=Fb`/]b^~CSQ*(fGN2G%k59R<nkJ'<,P7Ttm	?>=4S		EFqidm*{ap*j:[2'J=Kw|SLKQ7wp?^Y{7q^?+yW'J(B/.Bmo<IRb89C(X#PuLn*0}>.;5q*GTrP7]v]5gtLW.N6uOx.#U^G'V[P KO(PS-fDS#)DQmHuQLQ,,J_!hX1^3jbKE<3jpf9bt-:jP81$E#k3k^ZO5{=~HW~w?V4Y8iW'}I`kX!en*R<abkhR)3E?_Ks!I'I?KfG;tgvFM3vQQ	J3pU=;YlUqV<y%F k}T*d11TBf%_(C[+.d_&PxC%E,U]P|[fC7x_b~1m	yE=	/Z.i/Q@'A9j GD$G[	@>:)a3Q8SK.>hN*9;ZZWn GgNO.%u2UE{;a6!&DOo[nOz_aR5yEku<E@So@B62+wGs&A@;;	%`2IHtYf)1	+&p@gs/I3j]K#EESbpY#a^?KoH *4Eqp.zs^E}s`dyEROJ4rrHS>{!DkUGBQ:TaI$qAp|chkY2ePjTQc^&HrZcbB	6lp-D'[$o*:+$M;Ml{X,rXf%~W]AT_Mt!OJ14B'E?'oX'E*0jEZn_Ap=5^K|=^`M7<|y%E4jBEgg;egbmfXiWpYz>c0F]+]hVlV]+A<-AL	14`eM9 }	:Jgsj^oLx(HI.@/:[7fGv+` ,|)y(3|B35@%IU,}k%n!5)&5B]l>}_E<!CG{^Gk)7`7vO	;dgDvk$L1Xz7/Ggj*B^y}V)E0IEX%QVVp/M%lMg)8-[++rA<D'uD/TB|#(bC;R9zk-[{VMs_)%X[w:[6jcS=N2zpsyB	_Aym|F]u{B^UGj/N|r:&?L7j$)M9PC!*Zsb<gsHk5%^{1rOQb|6b#}-v-6Ys;eGr74/ac4+Dsi~Hwr>7>R-v)9RI*.`{uAW@~uA},xFUIHGscDQtkb<.kNPvb;IDh;C`j:#W<`E|Bz]BQ,1 7k.$0 Tq{HVP8bxiBYl %.'I.Y(4WH=hc4EDtE400Tn-fwQj/[vg{c)4 	V@PL6:ncn6J8:1V.>fT)[98GWU=SPF'0as.[9r)p7d4+p2R5>|Y.Q?i1CnPQ;XKJ)4HbeD/YB6%p[oVl:UA0$J_E&&J*v6@S@444oGB	H,S(VX(gqRe8+|n|>~#A_8BE@#,#:;BDD9FFR]pS&hP ]&?`4Xc5:@3{$D9oTA	wVL<L&dVF4>(v3KcHo_&;3^uUsO1#m, f.}mVM,5dx)dROw7sHXprMC$F}j[~JRyk;mOgKM3e|`P2Pyi].dY+sv2<1Yl9::/k,3Y>6G	=5ep|?6T5$D9!eB3S[.(PGB#B Ms_tn|7uwr)7{;`,>Gon'O:4J(}OkX<=pR'zDYe[ch]+X<F5,]%{ck3NM_1~WQf2yr$pO;9U%)MGh o$&)?C#k1Z]m12:T+V8S^YY	1Je=OC!qM6uI]hLq8+#?OH3r +8{*DE&p3&EPsexh%oZ(W	 ;_:PlfS!)SEbBDD<L`&q-&eIVfIZN'AQ^Q!^0)5'Nn??vI	(!lS;08nJAgb*~4_l&fyp3kGA>LpT1+vT>d$9K)`	I}zy+M,Vl#!$gr	XIt'5WF!4w|0$S@W=z!`N484b&YXYuplnSf(3V5U?f%YvGbn2(iP]?o!6_1dF)Ge']>waRDAGv'cty$SNwUaB5bIRl]6+e)F`.<R,GOHe_I%K3%^-5Y4DF?%jiOauUpfR90R]$?t58~Us2i'3/DeYMS~cQ3_+m9S|ssU)A856|LSr8-&n%.80:c}M@PVs]l&Y KnBt{I%s8D:ge`za0)2$.|&6Fh+p,IC:dLF#F`,([7z!7$}9?z?_))4OkLVRe(;7-x_Sqy4+ai?DOwt.hiZ>27ww`N.W+;-b!	U}x`8Eg7LW~6$~:vx&LOC3G%Dl%Sm.(2ip<H_x.%Sy](RymZt' P4/FYeAQgs,U9;~COCME,MGne2Ar'e$m;|rqThMoE_X,T}30pj<LtGa|>?AB2qK,ItGRVA0V?a72Ov^K:W9|1?;;ARLEQZm10 99'r!b;fhCk7r~UfDl.xW-|N>$>GPA@P3T8%>&3S}K&:xeKpE@1jbb2n/*FdhD8>B#]Rb~~4o4 ]@[VsNd0Nz*ZzjsKPD/K8SST+M:jDPT]LlJy2=/JSg(20wBX.*-mH=a=JmIf'&s:(9)X|2(}3(^bW=0*^=af5w$qXJirZtOXR<|[,LmrCV|0sgr~GV`R!N/:&&p-t5 JZ2&^}bDz9?>[!y-z	h8P#6OI-4xi|]z{-oWP..N5iCz8m_/dN11Pm)WHHFBLM_e[V7r9by=Y 3Le>qIIX::JzcGkRB7Jbzb;tl-U-XT}IHEJdr.kUh@Z/k';rCDOkU%;Y`J}$d458xtb.-;ab:GW~0d7#*HN3B0.un0lXSA3Q!^/n#A|4jd;vH.p.pc7J:_'w=_7K?v'N*tlXeGew*'	3N*=mFeaE7mXeH!NC#zImq+)F7ra5<	~J~kvjZ8w=|6ng8/eBg|4a$17_P$O(h)@9g7Io`DkZ7@T C?)W9SehE'z!({EZTDwCA|'v,vtWg!n-=ZSq	Z.<2j`.ku?12mwv7s&SswY4VpSj(H(ZES#]n^%4k |'-:e[[JN.yg/n^5}A[ZS7.K4Av<sB_zM*K7Pe'/%c%;^Q,O(C=; fDw>8nZORI>xt&^$%{J^6)7!dF@&:-{]<em99-0AVKtaMcop7~Mu4=Hi|@U>4aQ}j]dVQUdol-OL~._hk TK)j9&^x$8L0-'H	*8yy,cGAe[:);(O>[59,qxFDAID[C0qI(1I$!BVS5-LD&r;^|b)C f^.pV1IX.SDA1PzH6A^j99jIG,~QHBS7DeeW1pO_{R6,0'i~YC'JK3wAF{=q:As{+'Ocl^`?OKY~PE]l7:B.x?L=.OH.]6:Zd?~bFj/Aq[5`pOOaGE+75o9~,%HGljuAsB-xE	TM /:NbWD*51SE$>a+0INsE'u{dBM)-}0%7!{sqm;QVz(Cj?0:}qMkKC%:L`$YM6N+ J*i:v.f@VA,<g$FB@If[J{~Y;(>F9'yOoT?[V`d4iS2K*q,_6|:p^U$4	wst/|;*o*=2AnkKk0LRbtfh;~2_lF|W`fc{{/	-Y3[,<~~5R#'a&A|}6UWWwbR0<uC*5&5h3%^E=|<>C=0 Of iS1c~A<*[.~b9D57n2>8-D(LRH,6ws,P68s4~MrfS#B4K!F5:UlG0'&YA	Xa`ZUc7H/)1jSBw:D50'|)HUR0$Pxj1rCRv<iU.fv(r!|U l,rC*|y!CWvJf5xlcIoPp>;h!Zl;XVWL8}p_28$)yNaIY0o9_4l{LDMBax[mg:qlS/B2*G.i_js(n2 G,y_XPw	Ytk4bMi9KiQTuU/Pa9U>R	-)Hm&.7jmQAR*T>#2bWVj*1x/{kuG?YA>R5.3Sb.J;`1^AzI97<Co3Ivelw-IekQL>)<Oh4$+s:r/GCf(ViK9APy<vE=fQw1u0^`))4-Tzu|qPaW)esX+s4Ak{y&;Nha =#Y!NI6>&Pgr-s DOcH!QGXY)~f	( H0tPFMzP9thQ:PBwS'/JwJ7e@7m^PzkbeRCM6$nIsGv`$T&E'h7QhP#.}9>K[h'//P]kE=pJA<*OM=%v%q6')kbO,)9E[ (4*.$;yT+.~#v;ZRM]xt#BsDl6zB3g@5)BE=tO[hHZuP0W/<CT5xY(H43d~NUl0hg!JBA6s={_eF(Hy5*?~.I;Z0>=(@}a'Xb{q?j2A0ELI_Me'o=L.<bmS[	e%K&*BIaHgsl 1	0m3z4`/'LJp`SL7'*5RJP8S(MM2M:XS7H9z*+nKPIh.oK##mYq%LCL85- Ezo6R#@[9,y@gO/;hQr^R;q  jFqJp6k]&#wRdztHt<6LG#D3djJZ~BgB.RBi0qn!z?e5Jv21(9tq_M,`KcJUT@z])GD>FNlwo]$]%[h!+4IN	m!(@$!)|LQ|[GL>cL&Ni	ky.TP~|zF?~A(Hu.$JR$)3DxE5c}6EZloe0PZ?a0$mv1ha: 0l*[;d8.9c>vyHk,i;q5[#sb]q!;'UxutY=?j<q^Cm	s(*s$q<=/b}-M=pAe$tN&Md(JUv?AaaF**eHj{%WXSzcVRwyO]:,@fjcIFEWgUv5+bZX-RT`ztBL)'}8P/2A@.O/mCW/Vm	CzLchIbLc#?W9M,ow7^,-pwq.;0kH5WN<%&AAVVTfWR}t0/1WS-SR]=iq1ID<D^1`F7XI*aY. &^{%QUvPOq>8K/i,i@1rBOET';4zJ6!o(AMVnMsZ:/h9stBZ7LwT%/C%7q%'`}n[h3S%GFmd=YJ.AM%w&QN2	_Lt$.hxF)7#:Ah6 cSLw5	upyd j+W=P6:v_^pEko^;R<n*/laXH=j|hNc$4c$dloH(jIbI8k_XBK)ietp>5I=(B>c0)h1I	+3l67L2'%~W YnHQtRTN.BZ$&y7!&b>7hvM3tYmQM~Oa<_+9G `jq][E}?ZZabGv =YeJ{pe;#L-K*wF_$v#'q;?u*`H]#$-;W!@^SDK?c{F*^Uc*17P[mCqlTQ^XH{9,d&O`'+VWWk7#H,{(Yeo:P	jVq~htxVJ%xq2JCuA0A	}n3,YC*q}pH-O[([$DQrEg{O#L Pi})eI2B_]_:4K|:6v^R|{BpId8n[v4;@Y&9v/wN4>,[MeA~Q=r[]t:,GP`YJXpZ%f	82	t&fMuUm)EMG	,<-7Ya@8LH_FQoW22,$Y?=#RTGKO<&kSc('-*b)F8,yCCa5'~{NkkJT}5)vEfY.N|(W^h5pG0kK	hXfcS)!KQu+;F;)DfTw6Ifr`I:;yB<Z.h_nLion.lFDW'QMxw[,B`m$d5Wai[O+aZH]M8m-6!e=nUDzSQ3b<ea'i.3v-O<_K/E:lOwz[|g @D^J6?jH6c[B'WxXuGq	NDU3AxuJxZCmTEEM8S'&8!Y!-YBi3sr><gSbA~*3!*&`+[#2p>[(@:AecC;0{<o^,A UmagnXP^V5WD,S9.pv'Wme?>~n%T:m2=FT&B8K%]`X:s>;2J	C(Lw@DD/>yJ1z#`/}6Q+lDqgb0[oSlZ8/>|>cu{h?V'b5A0b@'.]g$-Hd59Q%zR2f8tHs %g'	/'rs|I19l?JfI5%I|W(11>?,}xhIW9I33#oK>e-}$Q%C^M6tRu^-.z?kxR{-'$n!Hp9ZNdy_u6VF*lLD}PPZ]	V2<-=4,K)G i^Q'b{V?l1M@Meu/)A~RJkmE{H&8wy](*02>J:'JjL2Y(oB[I	5Y)fD,4z%Wo`;/>54.)Mqxd&sJyYaE UoFf pzBpbO.(j8TEqjv:hr35#rR>Vbi_R3V}C8='|DA[+Z= Um~eFJ_^M83kB#!Z<2|co[b@RYN'*(/+]2>s~=vj,i*2]7Gc0Jo(/}c@G7'6lo:b#fQY;;kZye>JD1S	0+2E]@tTiR.>3Jp!AmDf'q,U{?^9#^N<uT*#S.?Y_a)7)$/XT^oUHgN)]Plx&{9oTc!{'R`W%L (c7p*ssPCp)DX,BwOQ(AU3y6cp6f@%5T1Hdb]ZM<]9-`8gjQ_GN){JO4R7QK_L*B:`N|0ADn^kl2bc}=qivI#+W]*8[sPw*dIZ@fM;Bvw8-Ghy485:&SQB	[.O6X41.N5sr/-9M!j4Hg`:$4~np<C]+p`xiwU#h5v8,*BCMqjA;NA ZrTbRKh5MIp3fMW4XEN|HED}Qg5BO/yxi-lyO[/>pH:Q4STXoNC'zIKspl2#RY%p9Ntu;m:pHV+JQ-b$FW,X2h[l[2	5!0<Teb+8fi%uR*D9<=vH~*kp #I''fH`nM5]gx%9HJgmK&:d/Orn${Z={%?;3YbiEB%@~$-X]}.w ;E&Al.]Oj/FmI<{0`RQ>rtPk{5Pk-R{6V)<)7j8k#<>TW!~Y.	<!%aKiHj,/@[c:NzZ> 3aFGH,wcPn0D>5}2&oc)V5e*ii|O34a(=6HLy@os]9$rZd{;*!eNYbInqKH2Gbm77FnVB^.INJ=M9p%<[M^%IR	BIjXRTexAxaMN#s(_r?O 9I	>x(;857@#Zt$(_#xgOlS8i!I6>n?G]6r_D3Wbd;IQn)pB=(&xo9 1gJ.vG!l&G`!jzKbBX`{x9l'_X'pFPrM85tjd2!P~dS3!3Db]d)}k8CdZv.VDlWiFI48HL]VFx`p+=187I6;R	}S,3d 8(^{f,c4$s)=07q$r6mb]<%uqTVd}K{7@g@:sUoL}OMt2FXi%6l:%V'QF$)9Ai21=pqzBUmo=[-]7BEeZ0 c4[N$AIR]P%{pS_Pq}	=-EXzG][[iF/seFHP`Zp@K;$(J/K_zRLv#<q`Vx*c$9}%N!A-QnfkZ nE5Pmj$!z}O_5~]4wX5Z	O7-KI8I[$U*N:,<ECb:2S[.y~s`Y2##n?>aCBc?2P	>Ae]v/}Nq$sZ@M?J-{xK! k9p?mZGghQA/R D1M7}I(0b<zqz$dVAncGA)M19{?VoF4S*<O/,^K>q9Jl5gMG!h=j~.s(9lyw[,XGI2UK=0n* #=2AtG%?{E+8q/cXup-u0v}9#TYc-@v`uvFLU[6&8~0!L,jH+a+t_=R';]#RrSp.jDqn'Yn&{= :_M2JfL=yX#vZbIB=ndBN;_ye%#*Zo2o. _++8*@Q3H49fw7$2$&#RvKW	:Uk<@A`X0C],9o< Rz-Qy9]<IAjc;8{`O;B]sW{s6:K 56z@'J^X4rz%x];:|ykLP6UUF.ZN@G}(PJ~{#.RwQ(bWaN+GVFx,p3R2>9	6Zpu0~L?#+{FG0k0UQjDxrLziWMc_:g(2)VRFf+4,?4=)N5> T(DVx~d!1 c@Q0W9d:;6t%irW=	2|91ZU:=9BUJ87P)?B^saoO/|ZcS{	Rr|TEHo1=gf@vCN;klLPP:|%KWb:l u*X/H$B1)cR</R%]}':QIivMC|:XF]`Yt3s`%-]tcVX*[BR7'Pymrf'jb :!D1@U,5s6'2JcCsu0Ddm'tcm*|'(AgD}W!V86I!idSE>?aUO9^0hb1d(2>N/xnueb0*wm(**~nl|,O5K;M- i#'mIx`fb<C>etV6U.C(f*B-x	CVv]lg=R^;SkCm[+STY(|q=O!;#ji(0<u:z~PDzs.e `kIX(PBf%.3$fqA@(y@/qZ8n|15]f:9,6ZjO9s-=4Lo8F%{Q!E(||Dwkqr4AQdTY9k:s @#p7'Z$j4XDt4yW/V4Bo!G(v3c[;vWEv` @)nd}Kh3v7p%gK 'E}#2iY,_Y G}Q+5X[aDedb3:MyLbM&+B0B5v:>CFv[?7l)'7~<7:.kRfjY;y2>#ljc8KMxl5i^M5O,8;<hJ$]f5|#R1-qU0UA.'<	yLwy[0LCw QOxJM3i,pITVqE3r}XcNc.9B0`3nu66eYkxw&60RV(wCq84wO+;19at'Pc+X04!9{Lxs<k2KO-5!/$HFJ(?8?Qg0{y>a^WrO$,+dTqk`~+E(</#)oK'4R@XJ	7Lnx*v	[<qzANT/7vVlgyBww_8TigIC!VrQ/w+nRO&>1Y Q!1xw#!oO3Rq)rHgjB0>UK.|*+?)@k[Df'h(VN-*mqxWI/xeh=g#EeNL$p9L'W@},*BXYl<fAEQHH5d@Kkb~=A-o#$.rDW}<G=Q1jDRW,5Y!Rzf$_(WZ>ETX<iP2Xv=7g X$Jaq<(yFt,Cd|iIU,h'hYpvC._wH	BT}^^4X[VfS}c6>DIgZ 3_0u*nL'(?x6=~z'4Ik!RM#X{wx;V7i=&	~B& u-wk]dbeNxs/~p7H.%	q>X@I[/)<q6WqcUqf2=I3-vY<WuNU(H82ga)/lS.`59m1$@T3vjCv<x~#~Fs$	KTfLSHF@pg;p/@x`.9{FX9P(!pIOcSv)qM,tp>)Vi4>DWHGB.i5D3S7#&QZ.{5QnhDd5pT:Mq?(0krHP:aFrVK@SrA;JcN;'Abtd[6Q	^gZBx>.cqh=W)r&!+G)AeQ)^9xr~2Mb'[)K<&,9-(/9,sRVO{!<*75qCoc~2PwVh.cg2$<S`M2WhaOJFMyNZH]ly*-n/?p7$k$0sp 9-Pb>,al:uT5W9e$0OW#=Znnh0,&jHeUr|DcpT9:9;>ARb'aHjTuY5MIv'#VsQ{Kjr'Xw2njUIs'f9L/OimJX B10038e+&v E)BlH	Qf{ Z _z(#C8]8bM,~k+<k	W]y;T)fb7[q6R+rTu1jVc3u'P4@n1<ihk<	h=<nitS_B/r&<&Pyd+:Ms:W|B5Z>t8Z.:t#`H}>]`W[?Vl=o01Q<EUoX0h'-	vs;EBB*tR0RS}ran/;YF~#. YD pgD,	c3@@q^k*^9 kKJTcOjs0L@yH4	3/f5;)z~.bt zGjl4qc$aP5r0/epBWb50]D&s3}LN8's@LM(?(9t:QE5!7-R=bh%|6&!;*eHs'pD.YQM}8<+HI$XF	D|6<0]7 |qD+Pcnz$'(F%KalM|V`m5lFEoOzBRa&vXZ*@J?I*qB+a{Hs$o4IKk0>X@N	*=]'7YEX]>1xRRZ]!,G<~j.BuC%!,Bl1Fet`cjC4EVyxI4C0L-Z>{VuHOmU:+	!5L'>nn{KH0p!R<MG=*p5+UIbDjSyu0>n/4z!}^LXr{tz;^]Hbb~LwGW;JYb6&E(;)&ZY+'[K,SzkLgk<,*c?E]?4ba`O]^Ah/FD2v_=|iCX[Zt?dh@I	3QXWX5,	Hh8tANPGh|XB/^xu7?!-lhnF>|xP}`#,vl$X>se	5'W40J.? ;0:?HIBAh#YfTVQY`K	=J=S20>!O7(M4 6xEUgsUGBY4MqOr>zcNPpA^V9S	a~H8UL5tFPBJR ?_8* IZ*qg=0QRMt6,HIS`n:N9feC-}~NTq0N=(3lU4=YdF;7xK,;^d.@Q_wQJ57z4)<Hz,3qjWy)cnhe(Z8hI=Ua(8MzU^*wPltv.t1#m^AVuO3	kvvjDBPRg(#q)a@mS'!/1`4N`'{Bsl}^@HxX}HE):HV4.*ND1PZo`x6r*	4`6F'wi2I@`hg[L|;V4,PI[5k</{q_X4q*2f`h]4~-	s*JT{UD~5s@Z,>vG? Zr0Iq_k83S-SJ[A7>?fOd#8L#]ti][f&gpJ<2#L!~W<m,+>,Tn9y6nHm7nZc{bOYEpzZ%+hsSYqf]LQdh[i((+OFAO*/i%0:E?}#0OGdS{`A9-:0;D8.	v[69>)}&qdd?e='@q(yzFz]1!+:V	*3m#SP@kvFu JPIv81N d(%tEC])v19a7)ICy|()j'YqAX*g[Bv4AP5s)IUrH*F?[?_$iA6xsO^tWruNXd^o. NS;- [-R:V{z@9>)14@{3UU`aKWb0(?7i%PCzI[79[Lo3.M%Iy_-1K>AjYZ+)YOj%#2?}?RJ!;JA#v04XNj)Q-K2Z':;$`fJJNuY@}p7wGe%Db6-#96VVj0osIFaNXy0&|tuvwEsyjAO-o.M gBN(iZkm^j:4oFo}(l:TV-eN8#ayA3+~dvJX}|-%c|Xw3}d?V<iW)7%{d7e,~I&81<rjj]O&NV>|o$Q=$ K&1y6qOvdZ>KQ6$?-f{@FFOq@GPc-.:qY4	_*:3X'q[Cc[lw5a.|Wz/';+AW6kD>%ld=ML*mxP_@jMZ6;H732p*51#	B=!N40LdI}Y	(}w;vc%G+65#S<=,~)/+CgF~S} K7$W	Z)dPmhP{!)kx#:;4MS;D;#xuVS )}CG-UjId,HqXf`QmL3Nwz,r4/%9}c110E84y%-?:7*EWT!_0x!4PEIU<](8A1lZ^;7W0CqqE3uK!H -.sV2$8bb;;M<?1:Ob)zD.y0-P^opTv=BhnoB6R~1]E'n:T(e#[wd=k#o],Z~/'S^Q3s/y+O@FV*Wew7ad3^=-(fUU2yVmoP<`WJxTcIR?$^`EpyLGZ~b<3nFVgsP^^}i4adz2-NDY`V5EsZIou+X'*L<9 1SkSF`**ij$0<gm*1`BEIGOSdZm>baaL*'A>K+$]7xnv= {fxqHbm8l@3Y,M}P6w('aPy'4p+`RY+Q=(QcS6Vx7FH.d<F8A@P&Y0_hkk0!*tLw+y2N~{Vk1+kK99z$#rni/%VB%GXCa1x8$8LHB4Q2AfDpd@+&.Ku8!:}iJ:<z!mh `KK}lM}Z:R6QD)d[D:t8=R-7&'qup~WT2?fH4f^'+83>]fGPdP<p;&	-L9	 DIP;HDOAN ]#d7:hEd`*.k]u$s7PM0q,C58$)SX>De?nl4f4[T0SR O!}(G N%NXZp,Cm=[IF8'?7)n:(74bo} -3!]=/fSh)Vej%2Nk}lY}]4X%VC8:w;uB	iA/]i5y]R[;S,<B ^3^:$q8@1_fVGTED+ur+L,2@*9zL.'IGNFtD,/^u)Ru.vaJYrfFZCc!<haM1H~O<W}mMB%r=ja:N7y[U0{DEwvg{bn@<&21+9Um>r:f)L{)@)@z-{*ic>3S`i {JB@.EJETHP5{F*<z(Qa.!zed0it<9:{a*k=('(pob9]J	E{znKgK1Vs?/qC4HBE`fd17?P:lAX]4uPDMft(uw_VkRFD  wfMSV~*.~pT|ADN6xQ4@!:<=fqcX $aSZ6{'=!auwtHN#{QIW^?e%mPa:}`r#8S*JdvGn^w/{%t=!Jy:3R'<;_S,f/CY+gS^Ne[CjIT,eC?0j),i&yZ(Ema`!`#$l{q5z?sH-'3T:F,z)Kq Iy[h}pWk	>%#4,DB@-w5v-yg:BF#(SI0=}#7Sb%Y(|(	,`GDd!*BSu5]VB-#t;)N	A`J}9KP:Az{G/t2y~Dw*a1b)Lx[x$Rt#}[Ms`O:WjH#8mQ^X4c@+z|w5j:fi68-Sv	*) eSJ{z82(jEqU?)}%PhA}XV.cMw]	.'pf1)SzB2))s]oRd8+l!b!CdS:U'nmY.lvo*&0n~Fp^2P[_?p9oQ`2,KbbIA3BRCJ)m|$51Qk,+<W5'!WlJ&hQfUhA36`%zZFfAjQ/P4mTY[o@#Pwz<Qe<T:ug/HOYaUIe~ctQay~@.T85HnD5ZliPL.&,xFSR1)['lI@T^Y^XPV'H2B+iN)Ar.S*H	KjhA/f(>3X5vtCx}]k)9oYQ>C]H)>kc%df%?{v9j1Y)r!#v[ra%PvCSZW6ZN>%?N3|B]Ethf;hOc'?P]AeO[IZKKS4h9#38[,R0DZN7!fFH}Yd}GqBVJ3b2~M[..O@( n7`.Y9&JTYj!h+o!NXBBm~{xZ?V*hPJ.EKJ_SC4?5_/B8zJC+]>B}crlRl*-)VEa^*i0_oz.U:+T_+Tz#a, u(_x,VohX.14]ph>(U='H^UV%8O1J}CQ1zVJ2JA4=~Ivi[8(EdR*;1xzaf59;y^4!_X-5bh'K9+%Y)F(cq`vW3P5pFFVHsZ7mIA2e,APhFWR@'k/:7~iL{`6,V*^Pi?S`w<4:x)>b09#>y{5H0f8iR's[Py47=Y*D#,WDb[GGf}5L!^iMgQsJ#h$T+2%e86;58i9yA_5pSX/O^OCM<K{uU!:b|LdcDp#acVJk	'st$ipxtC+/Q^fy08^f#_qS:56i?m|u#{#6rUOM`H_ p!mLiJ	Z*WUuVNf^~ 59@_cHb4ppWr]^8t@]P&O8B@N&c<=U!zh#[i06!K	/50e;j9rT~g*{fN)2ru6NL%M]+B0U$_8FxH|XCXCj''53nL>F4JKz>iiG0kdrc-4+f`rKg-$[HI(,E7]f J.c<1z:Z`Y~;FK_,]pUU,6oR	5<!gRphRM}H}Il#]m?$nA=K=p%%#CGRkvX#$:ATS:G(xsVj7Z	Izx$P8N0Bae/|/Z@cU'@=GM<lZ4Nmd<6`.AR9-OvQz{ET3qp@uP }xFFP5	RJJvNCC-4Hq~fZW	PFu}H/)S>!F^weQg&g%6Do}p9UF_M#y:a]/_M4ED	t0QZd''K#!_wRw4w:TYl5)2zRcCN_ LHZD1BP>4s)s53g)337_;H[Rl3$Vz1 D,xaFr1m?z;ZP	X*7 hZ(rwAY&VRk@<?&O&pU@By:!4&:w;bqG>JFnFdo1WbY^p#sF!%GzWoSl<GQC-/P7V!4IA:<+}]vG/:Np{{p)6,2l<8`&6|$PZ8|U6i&!^%I&W$3hMMt!IWqSgr9Ys4%q4tYV&VD$O.5/ 5XRQH,6dZkxZcqRFHc5(Ws'7G /VWSf@/$&2HH	FZX'Yt@{&oc]JaSv!u0B^%dq<cab-pq=FEe`3`,0|U?1:+Pdg%&$(	]&HQ1GW=Y'k:.y},5o%EaNq2[	]tC58D1gntcOO;r+x+]wp8@Ei?PB}xPZ!{%*2H`S0T@RB%sSbt,K7}{0Ix5M4my4@EGmz?%Kg)GE`EKQg)B	M *	j6CbC@^+-eQ)KX=q`Ad6YlNr,~&xT$*&S2R 1IKrqqGM }=xS{x}	wW#5O8:1yG@7l4/p=,bcW.KQLF=S&se(#>EJNc9'w6:l74m_r;lYF<'O$)&R3{-YSUeg40'^Fp<i*}i.In|>.Wx*P0F1I>$.$?q[K4>5t[Zy[SX~)&i/cR*PX|#>ZRTCCnIJd#J-9j=y%IwwqUi#D#{%A}P2W'OWR_}-GS~?OG3`./W`#wnk[bDp[CW6 :6stUHW&(m<!E*?@-5%X_Z@-VE}TCc?RPp8GCz!)z ~Z[4p&D@aHa5cDNYlaXhb]kq1zYmzlQxV~%0HM2D5lY9'H<!sN-&1s	-e Iv7B'?^5n6)OTxZmbdQ7dwRLf$	b(<^?fRGw=YGx#!2I5$&U//MWxuQ	GCQwU>hC+:w='&O.E9F'TXN6RStJt#z2nZrEKWU!6/uqo$4}PNNK?o(qgTE`A0*S=Rat~#=uOIMN^?h.#fTXcFxjXFUC-CG@y{Hy7@VcQSYhuX]s-X7&/w;/'bsF!oCpp?x;/2IgvOb0a#0<QH:J, X-{L!*qxP^&)X~_I2ZHy'z1j;skjSf,V5j/JF3t/auQDL5ca^&mZZhUT`:o$3=`Ca;w:O5ih=zHFvpxK7F|fn?::N+W-^]Y0&<Et0qDD+eT.)eaKlH;B.*ogN%Rf0k+}FX>S-hW`YAQIoMq{y>Eyccw(.!KprJaW!	Oy7Pevr (5C(bNl,+{;	!z61l:ltB]|a/hPL(Q,*AA7>#)342r7:fYPyLW/MYWCG4{b=;/&Y/SKB>!uZ(X{>ZoE(k^KlZ7Y03KEd*<$0MKX~n0//THv;HKnq2Spv~P+2Dj|Dz0IVL,7Q:2Db3FGI}7HX5JTg3lVq(CdXbZURTVs,5#Z5%8+Mr *9KbR5WMx$@6KF]Sw#?>YoSW.MsRjxYcfsb]Z$	lUu|h;p|X)Z]]NrPwR*@VMaq%uo=T(9ew${U&u7)	Z[f3tx>3VI{`Cj?z>[2K^ckMb15B$wi@xt-~/_{P|e?&E@I@13{yKgfRREkvsiSF9EdUiVDO,nD)~usIcv62&wI!^_|wxRJj!~>4OM9o2_#}lX'(wKGI7uN.wL47%ZZ+5	)V52Y+[ oGy ~ L@4L,0.XqMa-iUF#/Fo{aR#W^e>xcCU<)MPWgT(0KN^5&:2TJ>DY=xc$W`%F*'*lc73>hVf#`C:6dESyMSCq%(ED2xwx#u]NaJ[nA,$TtD/&%qDuU&#Q~D?MnJhL*F+c|vK&d($HLjv2+-M tg@e^oL%{JNC6yB	x_*X4SAo8k_y_dpVd7'pMi&lK:U	!u7srkKqe&5C$y~Xw#g3'm`[1Kt2C;&1% lx,TVVn^F,9&JE`D=A>1ol}j9#]IDBVh*mSDw,q}h9MK[0kH{0;aLtUN;vjF+`rs(G=)qU$0Z^<3|6d(7S)0#jWw#Z3-BSBE1>9#Om_iM5Z	Ee|.[4?~*{Ed)4TiF%D`uFPM~y<4jM7V'4']8.t4	@-c!>B(%.-H?Ej{/.+UwFp&rSdW!b$!g)}T//<Ng|,12h>.{{-S/V% U	-ZO(OJ!W1	X%@$o3<$_JAs,%+Jk0K|CGQ840jC.H<}kgw3?|A>G`mwotaD.oZN*.N!r^^'VoW<`sx3NR9dXl&C*`,V^z}>D_Xx{@B1@bZ;BCv]Fy<	m(DICw!ZMzklF4Y	CKd#-iOY7NdfGXr@q#`Cnt9W $CW3x'MF8:XX=rgVhX8|A{MHVoWnn{IUfr5ukaRa0%)jcessYjW '19,v_-Dr=c2P6J+#i]v3?e7<a<8C6T),mADp/xuz%Z(J$e0^6yX E!3?x&8y9v%L/_4FM?Arr@!JuT)IO+?|0QRX3!},Cb/p|IUc)Y_c=qC0nH!u76&O	JHp7SZOs6_Hs$6_x:)?kmK6EFDt4_f=dil.bR~V$R#ZB4%(}/1s1%Sc)eVgJZQ#HPjN||e= #t31Y{HN#mLDl*f%Xci[-_^caKfHz?4I<{$c)oy_Bz(QJ*h0TWV0Q/$H`u,AVQ^up,=M$0Sl86wm[@|j)pN4&>=:=>w#qGh7$&$	f. ]_=|q7	E)'Qg%zl)</~q#y)F~_[BU7]!i41z)w&w%n%Xt)$F-7oT@q7`;5F	!LMpR^)TldaH0+1kKG!%9<z`Z1,IHJE_mffgRLk0br2gP_[bXs`Muf%b['~:,]NE+K9 #PGwI)r)h8,3IWwmzlb1[3,{]DIDbV}{76#a^C0c$C[r;@`$FFXEElt]`?#ZRVsX5d8ckuYuM]sX&(~+1>*H<QOax??gaQgL']0b]YaaDW[9'MgRHYY^f?-x,=3AMV3!=)1%#3vr7Gcx6r2j=00>q+`Fl}cM ZAlIbA# ^kXAL=zvGHn0	vj7#~I/1b?,RSSEKKKOFvN]3=/X0Q&&,:K=GMDRK_4wWW=tqE:T<pORX/C5 h^4ZY(S&~|;NUW(gxaOQ5_)yR#y))[{~eBdCD'~S<uR=A/n_}53<ONN*|*	{a:2%)-(7b=w'VuZ$E,c3XCO+Z.2A/'r	|^Mmv3<) Rv&Kz[:O9/Us~!BmTf24J,=sR4{-h:E}(ej7^Y-c:8qB#y)LiK>9$TH?^&a=_3 _-#8~07MS-GmMSo3ocy'ZDNW(|SQgV_F}b.qnIU2gr<LG@Ry		:,wI9)*,Jn9}<-rclMZ8J@P+r@Qr-<B^}X=kAY_)OdddXJm%R^`8R<kFP9>A2[c<Io<U8NNi6YM)rvO*h4Z{uK9@ON056 .N<LU.FZ)bBTp~>;{;@/P0/Qgil^KqR|X	Cy1^/K#fd2b%OSPMo:PIP( f.<96|C6kX0	IojTTe=#N8q*vW	yE6M[HPPf:I5h(KI=L5]	B<h-nyM]1@H$4 	S@	Z-[wveFb?yjP>`Vn+y<!R[MxGDdrv4)#<Gc,m'YWl7ABCtRy7K!6UpiONoO*ZS>JMCc~}r&|KepaJOH+	=Rw2z5J}*Z,*8qR3V7zR`>Fh!c|2eGj?35Y=v[=>h9wvhwfmj>D7n+SdcUzSLJVjB7]2De]_QM&NX8	8LSw4?|(ECq[$]/N)1sG2nIb'49)+qBap3	.TT#Fg{|mH`MHUrZRh1ev_.0*-f&I[L9<KM?itCU=cN--k=r~Pa*pA!LBz|2i}!^X!{=}{BZw{D0`J:srWR@L?5sGN[GC<[IcsC^?V+}Ww=eA2I9(q]3]mcu8QNajcOu9L}(m}g-Y0%,_;8]]hZyRySPN-Vfe 7D.vl R5dPTE1fom]~Ap@	r-wPC_^-q Eo0@7=3%5i	%dcS(?@2kF[^Is2n1 B>@xN{aCP*q3,7eOD$.T1;!VOSgN-J.4UE>p]u=0I|g.=>{!lW=:7Ga!:7[+4VJ:?BiWAy&6y-_h4'@m44;f]5CZ6.i0ss'Dvg'T?Jw3gV:h{7l]0}7yP>KxRdFe6/A?gWRSd.)LOXOw9y!^!v]L]b+:iLSD+&F{PLOEeRPv39aHMNx$A%q7+1>yGZb#t';@<7aDXXRMZ}R8wKiSW3E^ -zJ YW/?9R-<;a^74e&pEGu~1^R^[/]Q7u+L21/:S~hI_v-=6B[TP	7f31Hk;qtT8F,?[<W=H[ln8	thJy=+3c <PNV7_)Al/&H,?~]vXb ixoPg57j=)>Aed}Kq3*v%9jiHtL+_y77k{h_2R&pmqu</GxlEo[[vkLf4%~u#%,q+J,X1'ft_i2NA_+Z>H-(oCeaXbPThBiXO|1z;J9wELTT@3zF+^e~H{ BX#(I.-()B9+}c]'fRc)T nsyQ`^Jl^;= #[']>RuVLL7EU!D9%pYZ Qg5N,Z@xn+wsUQ_/Z0+%Qc*K`gKSf^=o6wTj[VK*l>}@D|/Uz59P/KT/ysn0/y0t,s(dHYi)]M?d}KRisHWQDU62;<8L(S=dmU8K`t7sdtIJoN3U?enA/H4@}<n<%hX8)P/wM-7/tN>QO^^_y][J=kh%S+ZeKRd.PC=lnaApb%h,L5*XwrNf7sLp3vIf)X_wdFO_h4KXDxufz/-' 2M}w;'{1M^pjGbuFlZ^?D4`AhT9Kt@p#t/lfV(I'D5^vMK+8]/1h=$AAV};Y.tHHC[bFs6n*:09>wO%+i}F<D%G5^	Bqa.WA1hQL0PnY@XA*yBxpB3,P5AP(K+2a%gb6=	0Pg`AfD`94o&y	o{L2R]GCT1H_Ch_8o)q:.C/gr<*Lx(e6P	f>1.>l?*2:Z,]j@#$U8rR# Z&8x&Ln	twye/(FCw9&$]cpA-3L Q!W.K$zFYBD~J;bK02.^'Pi@M=Yu@c~('2'.9N@!c$jL=$aj{Zlnh}4M8$kX!OO)?'xJlTdubi3lFp;~3G6pbT i}W+.T	Zctb<xD?HP>?Zk&)xZ>*nb`;4{v)C?T-t DbG#z~[ %0*A2$E7+I^fB37ULxlQl-Xk@N	Cx K@K|+?h13k5I ,VGl*2D	K		^_%_bl4@+jb!,?f=K	fq251ebG;X*7pzD]?us][]c6NL*(Cg224F#u?EZ/h/%G<0p.T=eglNHZgz[e5F&am0;/}Zj>.-4y8SWI|u&9^UfuKjL6vfrUKzSOEJ[H&1QOAGPY{tvij;`M`(Ez`?0J=CUb+%3-K5T@UKMPA%[^#u);!56Mc2#FVCddqA!TM(4{C_LW;&T!(}L7OnyXH#oJ.4z4'?a[R7rS.Qv,@G~LfUjBad1a)|4&ehJ)019bRE.U9@pb4x3[Zth:f%JU PZP0/(mHRrbCD/a]n`00%-O;G(P&6XiJ0nC'${#`*J]P1V	 s#N~6cCdO-c Ymc+u.>;pa<r{^Yu}<9o=F(]}{^za>fs)~S5aHp;18n3NZc;)z	;*TcbmbB&ho+?YbS>5.a1/PMup}4{vGq'=iRqs<j%|GvD$O#KJwwz}UP!W;1ns-c:P9F:dvSA-qFf}H{@I7Se-Q3h*Rk6;2GrL<.8S!`A*]bM:?C-n8k%.=+fYG@$2fS0`H:o	$Rr@A/ V?^A?YM$8U^K]_Ui<jfRZWA&`ZfU+EBGC6BWB*zQ%r	5.Dz/ %]CQ.=cc7@ZLhtZ+J9c!NFt7pTrX=cbSHOKi@U.c:Mh(i{7W~N@EY]Yv	~!|s5PTU~/2C>BmNJLlW&9U#` QNr%^[!^o|`o!e%8X<$)wrY	WwtJPVj}|Y&6h@pxQ^KSYJh<'Z~V8!?f{&{fD4dbP43~6doY7jZgR5>(=z/,D]MX2Z]-;NpVRBg>TH-.[@*HkZH=Q~5J0jm'+'/jdPRjF|''5R{Aij@XBY.(Y||zCcSUOEG#C.|61wELABS (z;BWo/p.2]xk:y?:{R<NZcLX';k2DN$d ~MdW2P{NAV<*>bjh8SX3O>Vc87y	ebdDU.g57#F;95d!i[K	Uo!JG^[:HD;l,r7dqFr2h:C;o	2V//ZdDM5v!3UL$Em:v8ujtH;I|lf'Bx 5[@y{0[ysTt<nsN<eA[ox3pJ-95!Jhe8yj-[<g@4[[Ck:>=UN]Y4O6tDS]*Jr^Lb`V9~`8`M@>	?Q>,dx@$<N/)B82ij^e4S+6rsdH_Q?qc@cOfoHmZ!Cef>T8lv%	RC*3eN8TP88YE>}?!bVH@Z$y:9TV =t=Li<Eco@j7/}JMGK2?j5~9gRh*;22e/HoU%Ny([J*X}/]gST)L0_BDJw<AQgOV4`#Xf!E*R886]'NRE/cf]]vy] V13Aq66(S&b/rv]2wT>+	EzBsAzyZj'Tz-dvLefyld%o?Gi_ Y~5yv]42&5?<<PyD!%ZU!4w$)nPQ7xSL]-:-M1:=dg-h;K<k.v(j`lmMD_J2?uC;*Lq@4vtD='(`B,RIDlWyitCz*TO9[d1.Z2<9.EpSw3JOLW&	^Y5r13Ha5Ih{<o'4Kr9yS:@H:SC[o&;3Xn_%EcPB3m!Vs1DXM@2@*3;:C`d.=X6 g{l&}3S7(*r5>bOp4z,V3OZ0D4rHCKI_4RJ=i<o0?9*J?m9|e/JNi,'P0.fg	4-Q ;_V4Y@`Tomg&yArY@oZcj(+YwO(sA	weF6@ ;<W3fI-R]'Iiq~M6G 0LH(u]{Rl t]%GB`ci54a}Y{8t>-lb1VelX*EySH~*m^.%o'%H 2iLSFHlY.9fYN}gl49)GN<xp|E<'r}e4GU{G<I<8t(_KUj?Ce0@zvM|oo=#PDLA!VT0az@1! xFBG?$`mb:R5_#SoPZze+Aw@#0s!RM'mB]s:#A|R9 <Y%G|@AV	$9)=zZ'b;	++6xi`Hu&rSQRy<`g.f+yUci$8KgHAyZIp:*t&fq* v:m6cK:	g3wC+LwO.wV&(7shXY)BrHFKx]NbDOS|zM`$]gt <<`:]BHFB/E~NZ5VXr6:Yl.i*JUWmZ[,# %DZHhRB#ZxW*,^TvGFq&G,gY9	59 K1tQ)HOP@C>04;EHURJi eH67WNC%7&)Uv	U{`$Bw>]'&W5-;DR-gE88HxCq]$[y@1_hl |$D~@ a=iGP,{VX9Zu,9KI0l?C(m7M7vJQ].XiVOf'{J&6QQr4238X?H	Rk]Y/6+i1x8jmOP{'.[bsMm<W{i3)1we2 y&9MgCS;VEX?p=NG'zY|;28%VoVX,RTlvJao=v!?IN)$#cfXI&iL6i79`>]j0G4RpKGZ	]G.,tfW3C/@M3xWTff9j_jEe&|^:DO]wu+L eU9eT[T5]w:]ZBk-)oL06ta.Z0#p[l65]qT^]-baRl[<FUx2q'6q(Ki#[Ln FB 5arHB~PP.e5]:s7__Airj=Y.=&Iw# 2po_0|Bv[w>[/l2st	{:IVR^&pq4zREUc.&OqNbL@4JdBS7<]8	VVq?G5=Z&jc{]G=	[BRD :n3|[xD&}y'Yd-L]QM!o6_ h_)l5:G?)R{I,}hOmQiv B&@f+/w@zZ]k5nJy=O>r5HCZ%Myl[	cE2>CPN4'(:w^!rIG92d B1`]RW %XfHSd8zX0 pU7#I)i&IGLlDg$4b5biuC2%>D%EO*+yI0Csbs6pv5-=?8l>53$qj(4TC6xQkT^|Y66TG.E<BEHvAT[}C;3.|t:](6g*J	/C0oA1Y8j,5J>~:QJ+*)cGe;WE$7/m{*>kVw#b[+g?/29`-j	De[$bO#l|)*xUfs]7bXqKG7*@	By{H'@S;[}2 DGZO^O(&Q*Oc5Rq$43b]`Rp>Y]1QYK3e,-^ypZ3IpT_	|wl@oH=HU8)KH,/%?af)U?jX$vlU7.rDJp)3?RQYh|#Swpn	U+L-SU&@.>e6U='9<Z'EL(}4Z'n|E(:w<r;cb4yp)a9-9'x=>H)118ue!3bot;lS@7i%$sd%G`0xWf|FZ EN)Z	66(mF!0>#cyoQGj	pvl lyzH>6]1zbbo, +{23'L+f(dTg$i@&Fl#^XgQC.i],$&s75cyX@DHu2[T>[W2ztZNr'l^-gSuFU8h+C.v;8Dk	Pz?Q7soNt:jWLKCcieU.GLugCUo8D	%5s_y|NJW]/PST]>>}^;@qY,a Yz^^Y[&DTXW.O&p8#5b3+t6jFAkwBT8hpiBc8R2)RKv9qDikR!'&n+J1fN5L*iuZ%&fFNK]`XI.ac- w={QZOXsx6$v_Ik2AdhFS!0e	f3 ,h2>2jdLJp7]_C{!<01r]X 4.K}UL:BxyEZjCPf| '&x=nAC	V'*~<H#pT4& dJn0-pqurkd9OD&?3Udx*81=l@;WIbRVz/)-TeB0J9=&FQrW$Q{4Bz!(yBSInI,s3[`R_fc3;.U(qsYdh`r3cIA2Gsg3&eY,65bHKOBl,B)ASyb[{y;bTCUf?hm	1&HK^!/Et0f-F*[;`()P3}n9Q+/ 	7u5/admW6Kq:OlPcb%Y8k@=r2Gl:PaQgfL.%pL1n`'=<4{>%[oNP$1N=NgN=37YR<o;mwZ-5pb{_><s}8q`$aA9d-(.R/Y352xZjhY5'oNddDZG'Z $Fg%?Xv@B4,Surc*Tc%V'7Yo!m1N]^k1tY?.(*RLOQeu$T!QF)Ur[SVB0:$.0,3k_,SKk-Sra~CK=u9>?G%BB)%0Y#>M]Y&W$QbdRd4g2Ek:kUL}-3m	Ah4M2+2.I@IXf~u[QblyL`eYAJjFV?+Hmk@!;M)!(n&3XtI_M.q9KkuLtDBkDtb6c9WOxJ	!8LX	fM!:(zC R:fG)R0l][:PI6_nXt%^g+'GRn q/8| [.j,g@'e:(<[Jwn/7&N}#	`![(D5@^TOz&9m+W~6<F~gt|vSw<kK[azdU+	@CJtJ6Xxn>p>SL)a_N/<i5J*;<qQ$<rI-By wI5=/]^^7cAS )*ZnpB4xNV*iF|SZ6odlkYZ4>#[]TTfz+&V[oLc/C;%,.BLb aYK9FX 2/IMwrmqE,,H$j}/hwz[6&3<=>Nyy-A?-}!63}D|m d@D1&T6JP	b-CwoV[b2sbfR)WQ7F`jz.AviP!RT75ssY xhs `IsQ)79bb,K20,=*%B=bN?9M s&+@s[5p0pKWW+*I.EJ57YbGq&}((++)on33Sx|++6750n35'4AjryK^aDN_j_v:s+16:$2O&;UYu?+a$!:e+p8XrJbYC,ZiM#ECxj#}#5Ez=8N%#I&nl~/V(mKer+3WipCcswu^oo.WlrU6$o[[kF>Z	%m.B&~cLNhBDAQwcllX&P	Vy>?[{x(LszSWsC3; LCWnl~:,I~b=KOu%W8Bl|g(8PydOQgYo!KcPd'%a;>9aOEmi3wYA8T'ex	2?KQ$fM.z~m!VD.xVO=Y,lWY|M s!2uWrp49*%UQTHINv_%:Y:?!%|tEAE6AVQFeXL5(>%Fztn,g6:;!n3&,cO,_#}#qhs=^fA.bU_``*[]=1='@	G )Ff8~H6]n[_99%uO?NZzfI[]l'*Ud*>y-=l:[xr0_*( IGTf*,$'Ow3If*K9 A4Wxk2CS3|'W2>v5!6A+8T''DOL5<0ycR-0gpi^b4n3 ($Z*s3*kE*<kGMSi!h7*!6suh.tFRK^6N$[/Hr[^)X_~OIsf&-XZd%1lkRD?=83AzXi'0{&rg=nhPzE~_W!:F2YYj-G$t!G{kK$mJ7BBx	Zr_1seQT_`>o&@y[4-UaEPo>s*_)`/@`m>{@?!q[!FRICjW.G[Mo#Deu%xK-Rj>%(,1R	,U_gzCIsQYA8S%C>{x]'@)/P}aKyOH%{WAZhaWc.w=j~	08D$-mc1=/)MIY1~133^BQ+A!KFu}^uD4`KJFaHGi=x9ed.iU&aCusv2QM20C#04d%,0t)>UZOf5 G:?x>$N?='%SW[_>?Ge*!fl*)~?k_`#:nGOu^Hf:&)oo4:*JT^~SYZ=PwC-<<!kH[u|CX3LDs_#mC4%P(	vjlY]LfID5prqyB	)@7]bVB6d4p4{}T{kHn9_]n?#11	gig#O%BT2,MC@33}/6E~:_tH<VW>d/*P8^=%#b_e4Zt%FFS!ylM	W.RB3YB5,nKlF%mGkSU-4Pvqz_*NZ/g4[gpA-|%GO:<HiCwe^7<0	r/s;B_^?z}FlOn/4zDlhJPWA4(/!}d)a3?2mgv7QW-wf&EN20uQYXL(BWbm)(:R8_`bc1aitl[Wt/d__6$.{~y:$5f0x#MCwB%-Q3l2*9Wb+3>A]/lbCm_vNGkJ1N/I2>d5%1Er6@=mv#Ee&&5=T|%`l.*@ (OqOD*Lp@ r97;pZb9#5~07yH]O4^-7NE5LFo1,ETP0i{+}G)^#|}F	x#V<$yx{DWe/]=:Y@*Tx7fE}O-*3f`f1/	7j|4!mc*I:!6sV1>q{@%O.|s*5X[e@#;F1e6K	TJ={!KAEE7=~#6^`E2M5F$T@S	A>v!E_aYq72.@ffvv#I;c*%!WiyY2[$:0hgAn+0F73+IFr5Y(T3x_5`0a6[yr19ZNI/GVe$62CLSVkmcnjFmchzS D5OFW}IVfa)-(-D`T,vt-JJN&`8AWcU	EqyZ'Eou6R{NH3%.psEA8:,/U{zYU6[JjWC*U,6s<QoV20VZ2N%RkIHrf,#p!qpl!U#cM1;5Rh$6|}IFs2Zt,H<5ku!]Yyvk i;e'32'G)DSI~M%DC] jLkG5px,tCRI!s$3|^BXH<;hg&3Ibu#17>Im?-4M'lhJd=b;H>9 K76zZhE)+g1(':z(>(QYk	/VR'	>bJ@9Aeh%JU4=rG5R(n#R|AV2N3DBQYh.~en-qyIQoKB !(O>_aW1(;,#Llu1A%EtMw@?ENUo-!4/BJ6Ph;I- I'|.AhVj7tB2|*>YoM(W11g	nN@96=6$O7tb>r4`N#ZH^3Nn0{2nB{`'bx )3N1'I2*h'6<F{a?)]@|5%ZxqTy`^WUv+mn`$F	?UpTaizrN[J-+!$(tY@=;>b4NdZ`XHy)ac:Lzb[]gN`]-Vb,NoUjW4fW65<+g/0<oox' @a85r.~-?5zcPmA2*~bMy){}h8Y2s	q,8TAe92kJG}X_Q']$ON [HZc09<+w$;_~.&Yx0<9]cp5oB,;ZN?[Y|VR$(:rr	/D	?Y_B&S7Cl7N6IOeQ<Gndze>JiASkrJc}EqOlZ:#z457%~^<_>ax,)S?oxJ(AWFQ]#|:~Tui!?!!]LA^;O 	W4N)T%cHdUJ<G~9:9kUj(n( *:UM9RYDSD3gmN5YC,8#4}7G:P 4d_/QM3HUH2qmA4y$?lgCM	w,Bgk?{qeDMw9kPbI!q)sq@dUD5tX!)f!MCD}hv1!z]Rn	=C'>NVV}Om>(9wQ96uyy&/cKKt|kb.mVw0;EA<fbnmLs)Z=Dcy5KI<OVVLKuc3r=9ftUB<d$wW#$ZL)=X6}D>m,O,65~%g$$F^5b%0K`h4;(ZcbKSHA+zH>o(WAa8LT^,`(bA-Hnr8/)H>m&Q9>ri2CS]h&,c4H0HjAg%rTmgVTJ	&J1[Bja|I:E	mm#N0PWDYP;|.EEJe1V~g*gYqeP)f	KBH+^!B~3TS''QCh&jBy6{(=a!IYcDxoZiFR=aC {'_SC4Na~8> 4=tK,5v72.&O6a,p^!d,)&o#aD75TH($H5C3EtGRk,GT_ZOWW@<T`H`Hx0=kG,8Xe}Jy^wE	v.G<(F{jr2#z49KZQLXW8Ep9(*92gUOP[[6Z<S_MJ3*9[!VHJ^2:QG$NE@S=V}uX*I%AJ4IvEiO<vNH@rZ;S63mV&F%gec@T}dR'XE	jGXarEh`)&&9tf[]Ui!Y9{lGYB]LyM@=3K-&]0?Vl9SD-th3c@P5TZnTlZIYbzSDg6Ev403?:2e?Ymh[9w]?C(hn3<5+<8]LofR	OA8J#X>;M>	680T]4^n(	.}#o: &4rq+hg+3WPQSP|xkNQBRl	UI&C)JdFi),Gj:CH OzP5L9E#:2:Vp:w(BS2/Cf1^;Kr`Z L	k%V<T1at=91%tQz-ar%B4OMq2+m&<n_CS^w6[a4{y^bt9}6#PNL6h1B1z^pTB	p:mN>m%R#~7r7nf{{WyCq-{,G(mS|P0#q:0NZ;NmTXqX[S`9|J374.m	tkkB*dq$/H]Xa}Ncq:M>HJJ9*axB<JiIaKNFlblz@7hRjgOoN]V3(b]Q-!82~'Zgwe`bUYyj	^zH!M%/`>bhqYGUm`%bdeF8kaZm=/rrrI)6Ni_uou#dO0n0|4mQ5f7M)x&/0]&`N@&@[[MB[E<JE~A$@:3c:ZL/i^`q'DXHz%04ESAqbO?&38$@b|	*UQHQ6*q|`{cU<lwR=&YwjC,G*Fp-b1NGlqH%>K+>wC8#s )]xZrj$E7c>Jd_F9Y(.&==W^WHB??:WCQ]qT8>*+ih+.T;HkJA~&ZC(^_oBB]kIo]Pz{8<n%2WQ`83~>R,?(1MC!:d#N.>0ma,3?POF7bm>Ovu/txSQ^4FmN!%9^Vf@lU'M.B*/mEyo=h~GT,X/cfo@GE1t%L]'7ga!<#4%DNRXE<~IAI_*B`LB3vq'R# _n;IeK3!8XDpa{l8n(2;GW6%pi)Lv6|T@0mM{0Lq)(u0$)3d?p:_'&	NwmzC-[Qq+>7|^49yjn?/& eI1KVzOF7Df/5pH^X,_HO1m~c~_>B4&P{:^tqH:x4h>!t|z9j-BEX5o)`M)>0l		wNGn'_Y>lJ&Y	C'/Pje/e(WOHH ra=6oxtuy<:k4CZlv+cZAPbV}w7[nS! i+aTu<TP%k{:pqdntnB%3=c:aR|;Fe#a6FMaeBU	uE@_KkXu?uW@*QeY<8Ik.Ngp+>I`lQM?G	z_Z_FuQD7@e_7C^k=c!1tn$pdw0Xoc=?=y(/1]KPT$h<I=*r	M7v[_kM{F;-r`3ltZ_FP2}9J5wY*`X/@<h	_5^8A[$O(cqsH,Be#`vF$Xgw^)(f]9.^AW-p41nJLN]~g?Z$.!scdS&~73[5;%cDT7wfjHBp_q#fN:o9KkholHzs5%ZQFp`ED7Dg]g1>*H*q+1q8o@>2BYT;S.8x)(4QmPK87vZ)V.Cdo0370f,*LiJR/<*'}Yfv0VF =^W9sc|Y[gQw[zXMX|:f$YB8ix*_I$#y=o#^%ZSb[@oX^m`7l4CE~[*A+`o8aMB0O6D})k&KZ#~3pGN_*-e$IUa,4b93Qn3!AIT8+<^J$xd0([@vb`bYxRUN S0SN+)1USyoA;D|bCEq2EA_:T8v!C%6dA>v5X)-6XE_ko:k,>4z	;xSWE*L20l&9>$?YIBTYx8^~ZS<6b@O	Y8B?cus;#LX?6Uog&XlbZ4*]pG>'^)&.{Tr%B9+Fj+Pj|F2h6L]/gLI~?aJbu]`cUe2qk=Yo|%UG6<t{A(li<={h3?'aQv'!F5 cOz@<,l;P#:ApbH4BPe- m6@b<Z};<c~_NDA_3<:^hvpGo+).2nRSi/oWPQ8o9?ICPDBN`<d|j3oD=N2p|s_t$N3#1PWN UwKBO8AG  5~I4d2_;sUks1A|&ty!Wvc%;Nop^R?n@#xysA?z:_>`)8xqK5@X*IVP)u[CW/TXj'X L,Fu:'DCoM+ss>.u;4`<UwdW`SxOW@IkEXX>s?/q8< LJGn]+W)+%erv;`Q&,J0IA }AY1Gjr!oTJ$1wI(2o!,#GM-5dqRC|vjL]m@	yPl.z*(;H3eN8cipV]7-yjKY?B&X9YhhP[OP1B!'axGqzJ/'zekfcu@52z1[*Pqg=D|_7dMv:kre'3<eM}l9=]0ibX_?m>Z3l@K,'NBwJ3P!(Eo2A'8Q~ul7Ui5Ju5%O^Hti>EY:PEACAYe;h)33DbCsolBK8 !t	c(^<`[	5xCF)5/0^Ii#8H6@Opy3gDamwgur8C3oe9PE	as+y~%%7h)m'XZqhLs3>4V(E }bwU~ob'N;S!whySY, U=6cSdXh[bol~v&PaNTWXf<_#BT:hr5sqP	g-:,(J^Kh'KyL3LONang$W7=P.K=B5WaX0C ]o:w#dtw%yp:Pgm|zKM*V'CH}~;)<LnSXuzhj9~.2MRsqvUC7ft&>q&y:]D7ssh?pc6-sD:I+XNGIBJ7A]_@,6WGOt[;56'@Z*';Y@`I~WWka8n3Ly3^{=cVJb%#aJ-!qW,J]#O(CA:]@H}}KZ t!>:$)%#PVA(]N)~9.r.DQ3}Q=+#tI	SVvZV%$#T7/:	^Fude'mou1>	4,X]_Os-	e@-z1R`z C23BI#sS|x=1QWz^sn<&mpFq/jifyAPh2Oehp&9	Z7mTv[J*e2m%Z^y>^aOQX*oDiR_uPKEXZgG/:.qZc0g0>;Hn)p7cp<Uhei!+*v=9x]Gm3 B}SmB(ul_G!iJZHi~.Lz(gd0Bdnzy]6X;W2HT<Efu(`*Ro[5`__KH)IliS'NNQ, W{V<sb )=8,YexVV0l;S{b;=*l$a}bhhHb=g62$K3}gPE)xY}?ahdzk~'Bii&,[7?Wmi:{^<b,De/g	FoyeM_	2U2p{Zmooy/2*<rB}]IySPerpry_3k ~flVI9N[|QO~$>`g:%6.1&W@q;Q5Z^=>U2;dA[k;KbA kp1_`u*OgIaY)xSl|5RtuG,X.`}arCefQp`sqlhxFgIr[Z*EcY8% f7gq=clo]?,~~xNK9ynOM|</Zi<)`y(Pc~Q#y)B;aH'0=7V20^wU>`t_lDNa[w&D-<Jp	fH_!0'Q<N+Y*,GedXu38O9um+gLIGoUB$,N{?2-*H]#wYf<Q?W~L:Do	}&g,t@#&fz:0r.*+sp:4Nj(={]V+()y$^s6At#,Ce1[]>I<-5o>=I]$vk}V4Af8EJ?2Lf%o^rn3QzS/	FU?4wH;?bEa@AbXxtFE`21J@6#PgR#Ne{ne{[o<(+dT<<QF(r81wo/?)A2v4/`80c%N@Ss_^KqcFKW}?#0A>/],;u]26Z;*+5L9w0*3MuD1Ot8s?vOm4!yR9Ra1mGBhVNFF3UaUU-x.9pshu.ufw+QUEXb8'NUe/dsL_@R*QUM1uf;% *-Fb}}G	*^pYa/q_46f3 M{3@-3A6M0=&-%0=Bnl1*?V;f?S=j.LR&SP6f7'vgGRS_dBGSJclKdcLyY5&7V$MK{e>PM;120pk$-?(X2H#,[H&F-afrObL)JtGjNBHYJ(wx=2Y$X_OIk]00+;Oi5/h8)S*yn@eYe5LM&Km8'S3r@#&[)(x6Q7>BF1EpmABvZ&Jf_~,o-F~dG<yg^l7!?V)~84dOaXJ9[L2c%R~AXab|	R,>)v`1AE93;zLdVf04=&!Sw8%E[$)=!SA7a4o?#Rt>ke	wz%+1/ez%g/83:BFm3d't3~=SL?fGd2*US!sFs~3x0>$kxE3Ieq.*4'WG*,4(wp_(MKOb1cL)S-}9t	U/Qcs+I^?d|+<B<jv TEY$!-t=PFA=a(lTmS~&-L1~`Jxnj{_LkJ{D(3n!n&$)icX/|rR(*)35wi<1Rb-(:33Qw..LzxoW^'ufs,s<Eeb]A;Ux{L`b`5#E*6>dcUD^]xM#ftY9XnWpS%,z		ex9zP.	})L?7!8FK>Z<fQ-FSuYPzn5Ei2yd::.!RM|lRc`E5sQmGt#jx@td_[cGo+4''YZH5&X%A:*ZV!z(3x$O(o*cv#Iz8;	W0IArj@Eb:g#G#|^|V	9/JN]tX@,H`BEB8CJ#j0h!1.SA93z2a*xU,pUUAxO=	E'JI[THd84LHA!{Ud(aAC&Qz	[v%p/B [#bA!LM/F =gq	+kVHJFL ho^A _j0N|%C2	.l-);Nt,$n[c/1xt	5lf7/SVzb.VDDOw5^[3c?G^,Wc{>Zt1Our&n`EUHsFpv<XO}dYa::=&zaAJDN#1aVxHQ%(]Ww1bLkdRIY=*o~~6U5}l<=OATKmvC=w7q$yo)e#r]yDs10/@8=hSRr<Ku>T>|GG=lXm7[N+JBH%g<%QC_PL&o/J4kE~qbbK+A0Y;[7	TZ.d*'aKsPsf^CD:(1='t'f=h+?+9L.pT8+WPY!Ezkq/F!Ghu&@NT}`Hh'&cWBy63#eymPO0?;9#)]HGsri}Q&jI8!CH5f`'Y3~&Bi~:%-Oexv=>-ZaE+3<Lov(	/Hg0cf-}jCW@.-bI8bB+=^tD7,y)*,N.}6Ng	tD7Y%gk5^h,Q?7Im1Oes2x@K*_XAH`@dT2q<[#KQk`s5J`[8%!t `Ia$hM)a1M3l3A	LqiCA=SH=AgeKaY}bY_e%:DX#cw96P;3LkzY~2/x#)|QD~<(eI&lJc#TrG]9jF=iEC#4^tYy]:Ub1^;8[U|:M`K1XY@$GZ'!|.)-X?q88E55jS##MRj3	egdy& +x	_#7{BBpLf>^^i;}u!oGOx!l4+JW9NqCW:E%U*Mo4<TZi+YkVxSRHv S40/LWu,|H3MzDN$Ok^`$[=PkloyD84c7%{w1 ,b	n$FE[VnYQ*|	eM3!>:HEo,B]JdsIf;L4U}a/~{tuw.?Kt|C5ly!l<O-&}j~!O,&	d{Pt[MYMGvI@w g{-G nevPd4Zy10wTgZXih3=-LLCgaSMrE6CEH.GK_#|{O[WWbb5HyXUAvlSOX'S)e`7R;!	PtGg^}4iBM;6Ek)apgTYf*29T};n`g@j%`.^6d586He*}''~J@nT	,K8kDM>`fSq<JvKi]$n $-&-5{OL%`m	=@	-L>%hnVwctA%mdaSX&,iM+V>rlnB)B#7[b]DY'bS]0aK~F0O.u9a7UKxlOiy^fu)+SR0 uB6Zyk?Ws26*02Ry]6IwC*xH7.TyEJ4g``/7P6{K*@Xm&4df0F>yyVh!Xy.vo8Z@#- a:UE,8T@!n6<p`v`/f@! 4@4/{5p PDQSL/YaTJhSR$w)4})v.^;[9sb	0oEe2%T1}BQ45_}DYAW/$XE6!58%hi(p+=0MU|B3fEiV4$U0n$c<@`V.J2.U?V=N'1IBu8*-2^E*v5|1mI@ZZf5q^Kb8b: 2V1&PH5yyu	:e4iH	[pc.W8y3	uK-+q1N93s; OB/dB#@BkY Bv9j?Z8N	qy;An~Vp=udsH5`JuD_7ujs7n>D.TQu)?ry>_	G~.}E);;%[I4j}dCPQK2KHhFA 6I8-4S@)*RU00M3b?.I^8:pAu)bS+Ix[HbQo%Ix&E}GhzJtV?eNWhK;5#OE+HnB0u:_^S~9w{U8$dP0:t(Cs ny-dX7G'51:CG<=X_<Q^AW*ndss_QZus` rSW{)ZA#4!J/rot^#JvX]xO[@h<Fm)$I:DZorTc[yRGbnzwtBX%w/j3g+uyJI]/q+cS=o's^Q1>j_8b _KYi<GX:=*/cRPi PW*;{Ym xCK'qanwW(4v(aV	.hI+ PM?+=7nF[4uwk+K$]y-bUEdJo`z- haD>jf$#bFCU1V(CglWu%9I!;e0K0?_:nXa	79{#c4gW Fx*IdiK!aCU6sK-5WCl'}SoBL12Nm[&GGgB!cHi2#	yv*[DAW=#t9_V!JtIXj=u#'N)JNGW|OAMBt$?_%RY5<cNP_aQAUMk19)?o]BK<g6YBY]NN1b{@mV.:)pO='1o'lJ0hm=<NL^a;;-u-&IsHGf%cqcGp[rE&n'2?SJSf(#d8w[`k#n4nSyK+jtd?i^`]s/2{Ca$BTc;_V./R/Tx^|</VE@I#q`6M-VSk^h2I?wJ/Tlp_f`PX_`]/;uD|Gn#x4l~OZ<j`=KuZ<>.k[D#d	5$l>Tsp|L2`^*yFU}Af	/o^x$E%QB1!S{-tpE(^WNhmWzm1)t<K4` _m~m7eG]XCtlw.UW56|!.1IP_(4D= lpR6mav4'-'>3;-if)kh8=tHf>g;<v}(zb;m1Ek2L &hxU$Q*gfANh}w1MX~	ucs09D_$@b&udw!U9>,]tJ`3R~J}qlU<@VQ~#|}u+Pqy~!/QjR9;DFVLxE.Ye%!:j a8?}P_?z8Z5j#(	f|/wFoAHIt(z>SFP$t>v~#TL-f|lPc]h1X!%V	]b73aV8{BMjE3]Hm]}@Yn^oaa9fGu?M~I5FE10;mqm)Y1[|6<mh&J`@-iDbN#2Gm<jEg^WrXBxHIx~n[nz$DH`2f5Q}P;@ZySdw07]m$0-8VAWpn:	,mB5mM[VxnKw^h63&|f!-(Vi+*~H<8'?u2&#PQY(_MA>Q)oq%9k0[YQ6XVi]/W2um	F|%-|rAML~#>6.'nTS	|55@=u,6T[,GW+8#h	etAo;n6:$x>S%S(^N-61unAehh#8V<I13H3J*.M!nk?i+)JQ7^P9sC<5j8*/H~6{I.5cd*>]tsg(Zh7P1J:/7^p!Omc6u	xE,S[M|&i_B0-tU)<;$FK0NE;?m1 @xnJmx`;E,Nd!*1O+B!n7mL>^@cJX+mg3L[G{&0IS[RHu^i8.4n$(HP:.EwXzy8.E]d7I!Yzku	&lMwyK	a'm9J=wM	Hx	V$e44R>8$!<o$LGKm$bSe?(5_)i=T!,&RVk~Cv{, y=&dX'=6bsHn	{{(J_8e=eD}tJ6KgkdmzSbJARMjRs6279I,KOC}n$eudC2 s/L>wC8<Fa-88(Eg3B^VbUraLY1T]sOe #,?1RD`c6*<AX_fJv[|#X`8M<nbdRx|*vN4go'kiBt(iT!F@AFm~&`+WQtCs7sHf}aa/Kp+w.w jb_)J6m=)jHZaIszR Eun~FZ91zwa5!Oq;1j1'/+qME3TV*kW&eflaA_3T=dU9.310`eOWB1Y^aS%Ojm3A@$t&}NoApE>7=]e]SB`g a4%-V(S4!4%HC{KJUjcL'S`06-H'r2og/iJh7!n;9a8evug)YG[JS1Zp]Hx#(q50@:Pxc``n%OU-+mMzK{T!J^s,T?~=^).^8Vj3|zJ=D~{m*-jLoTO/f9|q$?ZaA24Lq2WN_,(-7vl`9dru+T!w)=(uc	P$*y:du1Hn^j;8pu7/[;-c&:^o>OBG7?. 3Xdu1Ok/PrboDVfkeaFIHLg.Hi)/0a?Ys#ABn~d!~>z<*  ;7E5!w4rjZ	Bi}AMRX&c/d3aIZ,C('hiL8DHmOfF?g+{%H.6R'$^1{};J;'#&`U^2ks`[@{Tb1BL?M'8W1K'cD`X#xU(L70m,]QV_oY}31BUS7;X,E&qgE0C)@@@eYs4j|@dT	Y2F/T&bUR	|=Dqw,gOU@):[7`rG&axgYvP&4;cDKG3LQ+B1`D%R6Al3IB:$Nc7kP0K)	x$t&)QX0C]rL$wX|:%<at;_HI!mE]Z+f*z1;`DT`^iYu$	R'a5p'>E@r? a%?ayXcnU};lJ[MlYUN'4c%=Al!wK_P0@{I)eNE0])#	~p?J8NA3OoR_G;c!-juv}L$7Vl'~dO7AAMx_< r>JxkUg@%; >yXVjZ:dXkibB4H,5+LIny/scac={d n}I<'DnK0=kG} 9tm}:1$H@38}wO7Di15da1_F-A+yT3&:1pm_g-1.;*h<wV h @:_ AsqP5WWZd=s@W!vs`).eAxsiBA{c4e46VLLG]7tw8VGaYt]eyb'mb0:Q=?i>[KMw1gOry@s,ZJ`!Uo/L7tB8)m}`UK/r30%.xtkpYa[>_[CaA_w$z-#''2-|/5b,r:s[n**r%XzX^G6L BMdKE/U]u*Plo7*(fZ?62,Bp&b|H@Ez^,V 2!ATwWuh0L)1&EYP3tgr3yF7? +6rz36s+/o.g)b-cy|N(RO{IX@^ xfp3B]z	_4`Ibpr=	AK^P)`2VX;SOONg)2nt9 i!z!WcW)E=g.|Q{le~*{t` yl4Yo^_,c3`uVx7f	<2_;5ak9- Wf6:1skZ3YO{|HLn Fk-{D++/FZ&t3yrmW_xKM[HAG&HW-M,CRs:${vv,2t(qu=(VlK'rXo+~q,5-Jaix)J*{&HTy;]U Jlj]@`l2aR=LHo(o~T2_gauo5H([]{aqM~[(wVdtH-?!|bc c/'.>]TFQjT`4KiT q)Wl5=}g'9;	qF6xOcepITHuQQjW9K2tm<#0)2xk!~zmNL14e5$F|Gv?m,+)X)#	r@cff<l@TN/mGZ{)cCg]slC<T/9D]_(&C_iZVEyAp).OL@mL($pfB_=`yb^]rKg1&G4KmrMn);;1$c<l}=^hT^]/L'bY_<L%,i0M;h} 4!xxIL^T$n&H]-E85D_y>(=Q@8Ged[8=C( MVK,j7GF{36R['C3Y=nG`I+'`i(K)[`3 a]03}1w]%#{{A!@1LQTpXJVA_S}i5jD/i*Mgz|g	Q{t|NV^<pK*, -WQ!0c1SH)s>)!X<6F-cD_}1+Xs-~+GOQ_DrS-?ZQXy';PPkV>W<&QAO8DRHc.Dv>%}U*W,gr=1RYgeNd)$5Kj@?w82`x@)FCSelA@YvRn6_dS#-7TdPmZfW![-1!N0>_%'^]S#U=K?>1JI,sM0Nm?;.+GN&Hv0=dRN Ftrldm|JS&Iu{!'3FyIMR q&XXv}2=;^:_+6KFakY=46J]?H$dg(8J$6>L|M[%VMMKMu73Aq!--E@p&gz=l/p<b`I<.&S-'rN<xXWBe]]%@=5}t_D]D,AE7yS<5{ XWO=f93O5p'j-<8p*eD<`ER2:-	i5;*Q;_kX6(u0$ 9g8^WG/4HM7=T~0).IpI<Z_c^2T7H4Y3+%+ebA6[$5;2sK+GRtHSjM!*]4pr|)&UppP+cRM!h$6/_(%U)EcW;9z{wn+mUtvJ}(J$+**1[]|d6KR._=`11B8;h_4G,c	0#)78w1L/]QUl3h^Cg/XXxQSzb+JZ/k`k~tP8PDC+5 +Y#5EcfckD/<TRblV<?N3LM[$9X/{LBb#@yo.2Fw>;iIGFl-1<'s.pkSmSjxZ(Waz@x5_4KMUl*=]L~3EXq'&HN$)y6'?UZmX{B.GCMP/-RDd/-+b#=d6}7	0C#-J_m xe#N.:`#IRH|6XRU?nl3=_ynMO-O'Kg+A{m%KKD_-LXHUUv-DFa'C9Q<KXW=(e2+$SmLjy`WL/=#J.NxI)<Ba.'IY9Kc 7|qBB*IUMsrQA=&Cj<.C>TfoJY,vzI-S.W5Hs%f.nkHP9A)HIw(c?*x>LP6Q,aoZAz{C,62Ez=^%5BE{Ln=EL7tXxUfk^sr9J_:1T;W:Y5%'YobB[?`C]1jpP`:@MBA([~JA#LGSVMS9B[*4?nI0?ScK&(^xaIY0k4 'NXxgr[:t3a`Zsn]1I<J](`Glf3+	]pwF'ZD2BrOMDOx	IK'q9RR,Miar4D%)QY^'9]$UbbMp!2+4wQ7p>+WJu=}POh*I o3	_&6#.nutP'f`A0a3z$5	sR<+Jn,lgGig2J7)g5?	$JH2VoHs1N	@4BOz+N[S]je~usY$b )gS$K'3B'DzS}vR>y8B;.%^CM1aN3u9	a)P=f}B3]s:=y4zcxs|Cs*+-);&DrN{mUrvyW= $mVM[C/ag.*GTcdb'Fb,E|YV85)LT~)|$-8<{Mxvfm4QS!'~zmGSCxY;1t1Gq	si@@'S7(Cu3zYJ->mkRE2FRJi~265Mk*3!G:JJdV5FigK[0)?<1&/eW.}u;(b:G.}>KhOd3Hw3=Qa.lHs7I<yQh@35J[RmZ|[I)X~}3I=0c*c9x*I.pwfnaG%KEk+&>Zt%N1?4)rh2YMA)ZdkM!+,p<PpAut4G3<D#/ aU&tu<&UUwhro09VcG|[CC;r7uH	H82,DK-)k!BHVg,kk hTwOIJ,5=VG8qD}}u?zyy;184A|-b{bAEwC*L{I~P`[f;F:><tN;og|0<4^1AlG)U5	)lWB-elP=c6SXW8Yx=O%R);yKWzf5oWx'wB(lQhK7Z$]B:,}=L1(^o1G[6)8CJtiqC&=!C,ONgZ344d&![3CEQ`?4{EL'd2t,Af7j|0#HS1M/0Z&/BqwqC6hsn>d|	cA#a+2ny{y,z4N`6`iG+8/8,#`Sec	mra4!,1YVLCA&_9DKp 1/IP#slM|Zz*8~0L'W7%i[7|Ypk@QF,%w'pa@j	RQD~,mk;cts[cj'IdF^#53G9apa|c%	p!CCJ_HB^^Rx>%&3<_9@|/k1YUu5Q]OMI~Q59pS	CWsI9rv*);(`mc36%j*$U.0$VU1CP1x	P?LLt)`^[3hH!#tBeR<y`80&~AgYzV:3`[gE)dFE8XaS%nhJ8pAc)R{hn6nA &@a!Y0Y,4}6qBoxYb3xOw)h$:,&>iFnM7i1Fv0+XD&*38Jl>6/PY/-0ee[K_+OpnYf.fqU(MzHx_F.BOn,fDSBxBN&mOKI2HIt<]x1j_B:2$CP_MT}zTm9MT{hYfPZZ]*!$M^HNm~F($#W%w37G)Xa:38Z}#Z2{nT %f7;L;>hLg~dJX4&gi@F]_0wIuo3~C2%'HFsT^PO{qCXZF'Qa1k1W9U,t=L#/AN;>oL=tscu$8t5%JZYe]b@Y-6Ukt__PsA8eq%  u`[IC:=M{$3Q:b4/9{w9yTYSQ|(EaEeY~i!9_[#>^;|B'$V]G,0A$Yi[,}v'R?F3}(~jKu>UrM	6W |GS1rfz*2:]vV)p6|ojW-|XA/5~p|yNRy-!a(P:Ne9X9IS0uH[DPEajsQ>-+>7RdTD'1(BGrhm,v[a>GbgYj/	V'xG&.zk;aX8U >j;-M:V*8}Kn	7kJQjrGcPKY89	gy5=8#'P:^fv#>4jV	$gbD4zZ%+N@[< ?Gi3BF@dg(HCf#OAAVfZ^>spa!Ta_%a:kBAg-lS`ZgWH>J^x8S6eU[$6Hi?@#q0,$,0N M$Ju:(m;)WTJ$a@GHq,9sBjrF9wjpAsz7JQ+8#h/'_7~{rV:}+}P|JoIE|N,a8r=QB#)ADA75sJlmfehY#_v}To6N1W-E9PI1'[nnvc&>T<J-Y?:Q`+%C:T6i*i<	9QUu5 ZFMYmlB^ 8iJ_5:~d#xI#IUMm}@#A@_#;6mIB//c>L6z+D$ohJh755l-i0TDNH@eps_<[X?F&kE,@&sN;~FA&Tk0R'ADaG7NLmFEHI:9SMYDNYFmllXTE$ni	:*J49P FI:,3w#iJh<@8Dw,djiL.bR=#M:=-DJLf(<K	~(He	P?+X70R]-{&o%a1ZwMnLVe4Z<`4;3jHo{Mbx;#hNe/'/L_0f`?|hG`Z>Ej-.Eo1)5ds)]-f*j/S&S}@u</5`*BGi*9^2`cK(t0O9yqs7Rgk&K)`D*1)D*]Q'V5{'b:xEmULH'~0wn3#]i-r*3AP9QHuC>uNac]&MX@]@^!6+Jx4*H);0	59<U	T;^`%c=s+e%RuzYvddXL21QfqXIYd(RGz)f.>(Tj=+Cl%KXwFf=LEB-#h,7j.`P;+v^wyxdEu'j?YLz#b}ks4d9g 0UsP[<`X]JXAb d,=.rO{BY,k1R2 Y#E-AkWz2Hs?<(@5l>LB%lnT!#'es]Mfudx *NyOp+GUwU<2M,|[32[$TU'':aSa&)|EHi*K~}15H	OaCX*;#j)E5;K3b!5_|wy(Z:j!Eq3N8S8b7E KG0n)Z-RT@^yTLIZw0?u9?%5k})K}=`/R7uN|sM/X)`2VxM<T'd,dJKl.*WgzBs=EEyQ6;)B<Hzq-Z+X~5/a_}vzKs52-d*/'N9Wf.T}9-6J2Iqg!m{'2Hz.d%#F9miKJm5#'<>706>Sd~HE6gjHaxo,{4K`(95LN'Q)4/yT%6ZyKu;c[[}BmppSB3t-wNZ*pvm8$0 0J>KLbmUFT[?6l/HJiXn'4`ARCz#EHO$IJi~tE!PHo1yjTkWT?.$]6R=iO}_SNWB/0^nZ[rh-$4!|YVjcgDi9?4KEHR`PH$^^8e_pwO0<I(zWFO->p6hAlb?y|/=>-.jL8j1'0b<z	Qcab?RtctFNH	Q>@k8gjE2(p2=Eg,YVb+1$LV[p^%n$/2QF#EOu'!uj7<5sU$f@stH/k&	0}cgU?f1lTW@x<4m[3/N v)Z@KQ'_D1'+?be@M*1U1Xv4_D	Y n| ,avVQf?XH+xp(DcC=`F3(]j6?,>71ClbP-Xo=*<(P<K(^oVcn-n]Yb# hD@017C:@'We p~M2I43YxM<lfNCt<^&qxS8k9(jKuT1z>,jb]IV,X}DI'3mv()6+<M!VzQK 1sW6`9]fBr|C#EUH.5=3gIP	n^+^4DYu[+Th.KhSI-Q,@0hHtf3bTl0oNY6%)q[.-^	z>]1U,)erGC}/BB57Kc	2gGFN2B:{QeGyOVHl: *UJNK_s	,RRV3VWO{NM(4	'Yn#Grba6h:,;S P+xIXFf'|d'$_[|`6&?l|'EJ-O4^4_BI9jE:B$G:x+nsc(d  h3z?p%U,$C^(1KGoZU7c[9M`H&}w .o2lz9e3#ub.|9%[*]J(TkE/+EbyYEwOXjlz3@p39P:j`D_^[O_0}XZ%5[79SjSq74,99yIJzw_F*A_O153Pf!<A	}_#V98C}$h4RI<Zk@M$>Z#n&JN>zMSF5V%<#?7%aXoS2!?/8:_BdTw^h? !3}iRcE[[+m TS*r%Z?	N>OZo#J(lI[j/1p9	DE#sON_1^jH(2k:PO$T$~9.4?`JM9e^eX5	Lq@BlT<QB#)(lSl_%m.Q^TP3guQ1FN!VX/Mn2?DnMW0@|kZ>.)D6J^|+t$k_W</:AhI?D3JU&r	^y1R4^z~5i+VknOQbTi$.KbS1!'S4$V]#A_D/?R9.Q`-mF:b41NM{hI'e2<UA jYgC-pv-M}`0siW<r0J+J; z	XAYcgKS2$i`9c;=~[a.~?RWdd=v9A]!^VI`5]hP81BZH.lY6W~b8%!+pg2XjESBGkCjgTqvOyTZ@A*21*4EH`*ZurhW.s3FKeXnbpD2XAT,i>!~d^/0,G	OeVcy&4[R=-kal%B5Yy&$WCh[L~A9~iVu9]mY>oA)'8t{3V6m%$7GPv#(~6d*3 	??}al,]|}CcmE%RY4x:RZ4xHPG0=j(-PP|9$,gl{m>hm3iaG/4kn l@$[w@SfAAuVb;YCRJ!2lX1c/G1CT fGV}CLx5>W5uBF<f?dr3^BuSh,B ,lioO.K|M*bN?#:Wrj_]1JzfK((;2%mb5c%GPZ!=l?||eHv_]F=D,#;D}<xP2.WwQ-:p@f%5~]xH:U?a|@ow9D-f?	lQO@Sy0_GGm6[}YzPC!M`V:psv3=G9fl'khXu7Og{nGb:H?X@K4w)>zek0;{gQm4X%x}J#rXu](%BC>^>t[4'LGgh9jn+|$OF]!DA?~7m]V)nzYk9[cUD+W;ljaHEKUHl@^GBd+rd,H{'N&TQ|Q2ImV!q>ibDn@Lsjp&-@5Fmb?3MVFe_!q_E]L]3hA>`8jJ+B%L;vlD--yjNdvxvqX?q9fY40qyQB Ma-]5*{T%F!m*HL,%M#uvb'36#/-.GHY 62R@8+6<Oqv35e=_wS.IjqQjW::'gZP#	Y=cn9^BIgpMLH+6'y73kH?H`A(?R*b`-X0Uxc0?wtq:KSr}-I}/3%9!B4,.V%m%vs${J7i[uhsea*2*cHm,xfE0}-l]:>I!t@&[{f_Yqhp(<VJl%_DEC^eB*bi,%!ygIO$cE'1=b:+Fv;}4gd1Bsb*Kd(u:JMJ2#	>FB	#^LY;IJ<l!~6	(WmMa~}%d4U=sU@#e`Ky3eRdG(Mlao=u	3x	c=8/?j9-R1Gi_d3DA/3A*IFVic#zMG#-:v{g8Z8%K{y1EFmI6=`'>366DW.'M>DhU2XnV+V,%He5M7h|	KDIaQRu92{A4D_YF)$h9{Ym_Iz	(CX=qn!|40&|2JH_A=_N~66r1$7@9KC/d~W^G/CBr[oGWY/L,h{%0??j[q=mF#YeSUJ' ynRaUeb;Ie#*7`!)>wYk'YFJ~KH~$Z:~V< ^*agU/]F3l<=Y7cQm izW:QZFLed=/3d2,L)#w83u%.sTzZ!9gP}BW]L%;*)6$sgDoXCkKH{HS5eJ=hGchONbP)qj.-KO{F(8XCw~%y#vP?fUQVo-e6,}DiAb`(<LNUn2	)4>X$b?P4)k1eH*4GoC7:dGb&uR<fL~)Q3W1J$1Vx>G6f_p1[)39Yn#&AQ;N) +;X(?Xmk^zw.0LYP%'kT$n/]~W-S-[}:B;)*L2X1qBID$;9q7<zi	*+afuSk;ns7P=4Qx@f3XHuadDd#Cf^5FlO0eaXb/s#J9GNOz~.!Y.(3 0eq#{jTM0Z+?'S::Jj^wDx?hwq^r#&!]SQ$YDTwdH/;Qxje_I-m_=>MCrR-U #AI L /(39$-a:E=^]xZ5ftmfid?9H	Y'#:y|DKqd[d5>C;7Zy/vVs;Z>#ihNl>k{ekj|+/OQa{!V@=<XHq>&Gh'J#F#)	>hE&]	{.FJNH,1iB:]yEc_PD]fh5Jht,MSh12`4-Q7;{jopLlHGbw~^]c/AR%BhNvRvP/%u{5B(R:Arfo5q*1eGqZ:mjrdX!$?ox3WY4@4m@`C%2rMZYO60*zC'O5(0:DM?)UJS0W+B	Gc XE~*61;B2#k(2vW@|^`0jNm`L~du6l;XY1CfA_j.)MI_*l92k}7!bIUpjJk6&U9+7&w7X.-9&g&M}2DQ$($4F!?>+X[x.~uO#s0u$p S<*?!2)Wzp-@HhtT-01T?x%V9S=-aRl xwKR?#8	Yc@ gp?VEc(bZk,v+9zsV)T:F<h,DdOOL6~VeB$@}WDq1M_{DJd`/Z[P,2Be1C;SI#*XK%2;Nn/,p^ySivU!/@R9.SFx[ s$h1jV5!&%<hG@@!<Dc|{tTe$~~BVTd&rF=,M*XJ#{a^7{bj9@>5+k{ox]yYluu(Q )|n1T{TJLCPg h1o7:bMUH%Q<LKK?;x49R4ya}Ug{OtWGT!A'f+@TF,V:^Siv![V	5%Q?+M8GGI^9TVZlXY+233Jx(=C*l^DPK,S(.XqR?uX5#K/0W`{?HrYZOE:U<B[]y;,sW$iaQ4.4>1oa^NkfG7IHiC]dRkBvOws;: b/%hl#JCo7zdgQY	lz[%aO}py%6|/7	Ug2pUE;DR-Ew_<8NWIinG>Hu)P,|LXm{aQG23OfRU/,uv)Fh@YIBQ	X`zeu)01ATn)y#o?Sx/g-NV[NB12 S*/`Led($8V$2!L[!?rqV_Gb'n7[_5K%yk+vUv$WjryeDfi/r1AonGIL9F8`DmJR(<#|5$6$r`ds+N-Jv`)@FeS!(.1@^ _nNOUPDa.0<ZduFv;2[b~QxQV<o2.U5=N'JhlcbB55>Dxe8$:LYCz-rQ_9>%R!F_-&Spuk+G(E4{Vz'2=]z++D1;s3#i1A6{Sb8Q>8jZpD4_-ILLQ63PGH	(X(=U&WTDJ=0jlW%+`bxAfj[$D6dQ&1mq8]6D-:)G.!d'kf^|#?OJGI&W[0Z'NzE-^YV2h9*0KCPN$.!8e};02#~:{45,<`@ETSY|XEO.J0ss8J+d.6^]j5+;/p{&dX	%Xx<)9q)q	@Wq6HKfkOE%PPw1k2m_4?h272KMj&Q-~iqXP7nftK#<BkQN]:PwvRi^:r,^pd,ABKydZyC.2<w4Rj!Ng54u0-=UsbAEfmUACvcaw(VnJ `~vN13_c_o7PX+UB8~EgUx}{?dczQaBP RYWVIfcwl]ZE)e@WTb2	l`EXlNMdO}9E[.,ebH.73_kXtQOGZfGA#iD&5!LH%^a)jwuGxK'xsKxJKG6A~BH_wK^E	dbA*cW5?`	dKZ}/%<}u@aZ8zqJTqE4RgPr@*l3B3~IEwLlM}](UF&7!p7 /Y	:Bxq_Kr_ s .a_h7[-^hJ,7H%j;=jtXx@tRIdN){91?f?]T;C/+$3~j5N@qAw&1yv!k!9Ta5/:Di	vRWT4<i;D:v|VLHSM$YbG%k]CDG	Qii*DKd-$4kfQ6cL~:{2>'aNZu.ZW UVcSZ.Ok	i#*S-X*t*`0a%ct's{BK41p[(cZF	|$1'2p@ 4ewh^6AfH<73`*AG_[ oLFMKkdJ`A6Gl4FdA6nD`Wm/<7'3dq[9[u@n)>^'no`I?H*wXg.Vz)cGnY#o|ZDF#:+Z`:J	Qd9(L33O3AqG,k%gy',k{i)P){k^$'p }W;z;V&H4mdRaAP)*ScAQ	nN;FtcVFbFe/];5)[o5B8kCuBk'{$BW19+~Q%cK?2b5nO[,c5MbY1$+}xma%-b+^i3 V3UE@9]%u|R7F@	4%`>c2'TM*?8%~x}VwMP;` |-Ek	f8kfY/78IBvl/7R+1Q9&uH_1-$1L!E&|$v=5PR+M}3>TjjM6=PlhL@@	s6O&](.AWYH;%j5[OCa.,`xiCw{Z#(NP*BDd19}7,XAW8C[A1LT)]?t@v]sPa+nsAE?G=,0D!oBjSnc?)<&M6]<*},AB7Od7_{n0R@;q:=Zi+HxrD[jm}	e&~n+zAKj:U>E59yJyA5/@9E'<61@>Alf!2kGeJTZ%S,y(Pb&W!PF$I@.#=}d6VL6GgJ:S%]SCPDhh2Y%O`F: yA,P<X{xKZ]w5S#d'e q'{5C~3{ *e15[oE7E^y?+{cSv7p&;%[kPE4S@GE3pv8g4Poc9.H#M^M-%jrjoX;P +ISwS&6&enKE>bf0A}sp8Eo-61iH3pn;}M<!QMe9	:y/7LP4P8#tw}9=RLp0JuB?M6'f/::.g{[$!s-RZUh?TXd3TL_J(iJ.Iu9!TGu'k^4#&76r{F]bn6KC!_|N/5Eb(Mp5I>hDe~'?[&Fr)u*BO)/@)60^/:{Q;.|@B+^o]|e%2jUpv4*C1|b%X)>CMXq@ApYASNP!A	HvD<y%cy~V[X$9-2tY~ShN	EMIHOuAs]6x<X%{oa*39`6:(D5Ka!w?UWg]<=s?F[qO]>!2^7`IcSKW^`=q~#H:ia3`V6CYUDVt.5bi#St/9Yv[:o0F>A=ijSN=_lx0;Js#%H*OfB)lJon!ZfBSqtb*aeo@XZHFTo_%>b$=`'Eax`e@'cHKjz[E&Bo:On	*kB	UyNMfVFElVt2	RK#;G_-.00sQYhhdLrg2hWuwP|&Z=IxOA=E1`:I2ZqJW|QP{LXXZCo5/gz;TKN{*!RHx:*2lw:E`w/_6DtI(PM*snCG^e__.yYE=yB#(J	X6W`+09*6@&A[89*4y8<#bE+ dO*Gj&Xgls*`VQXj$W+	#[A`=j^JqyF$.*MYb(_p$- NNEwB3N%,BxvJY/LxPH*RmbIsh1W;	^}Z#X22b*_LS8[	5^'9y}N{O;O(]{EHupw'UcV&-%7<_niY3O[z-aQs$g@#HizTS%Z5U&6]Sl)	1[9l7cR6hO~tcNgcl(K/d,96a-LN Amr1WC_BNYKQe%`w%,f6kPx~/Tr<u$!AM*ZOys05VcNu>&W4?~!I<6-$Q=[| %%~KUDiwoBTg9~=QZelD:^AI7^WAjB`^JbiUNEa^bycY&f;|5p?HdK4ry.aY`=!=oSe~a7&#BTG,d%B%7=T&|6LbB:XpzAsKHrM*N7rN<`wa 2_4DJ*[@jb2?G8B{&mq+~G;w#$i,5H=P^	[%n(b^zDS`F}<P`$@|i6no1EC'zp!z`*A2$|zLN*E27!as1 uSJEP&2BKk;0RfBej+:'b*;#lT4Mrr=>Blc94}u	Cz?bJl-diA(h-8tU]^1d@#eDj0iI/S31Dm.fY|}I_*5pQ.4*{hp%$|(~U&uV0IUK7N<w{|_@OSA1-ztcQ9aRv#Df(e:**z:3i+G4ALSn`.'^gEs5pYq$$pR9sEV-6C0n!-#-U&7aX/q!pk<L;Mo@6rT2%iupMzU*q=!z1&>0e'V!C[%A$N,1<*3gJ	f:4^F6{OOVtq@9HWg52QJwJieN&^5_E37<l/K}sQSd7[c .BFEnZ/4K<[39C*KC]n_?2e4[V]DrM$',>-u<^/dW:{G<9x[#'+>E}CbOHPXnY8L:cKzM:sWy44j70xFX|Rx!~kOs{T#xO-[4k|I(Z8a5Y@ .}FBsEa~dq@zC2@i}/*8-4U_svP5Dex>|X;&9'#CEwrMN7JZNkqN5p2wyDaCw@Lz0:to/]El:G&$bs016{#}?^]_-[Map,#b]uK8O$T$(gslZZiEDFQ&2e4V-XEp}hQcXpHaN9wfwfN~0Wf:np<p6#|mYPx9OP>^Y?U>>JE35]Um#?S>5RdATcAnXV G'h6zKu]{7x9*g_dmNw%`jK;JM1>h3e$<dj~1geI-]_^VxWv_G+2/[@@}2$ct(/=F3rE2'IAHx^tWIl,=#1Mc@{0D:7F?C,Aw*NfXqpbLXN@EqpHRj4,N_#Q6f<bq/N$I!Sy!EkH;/9a*-B# KV+`{=o,K&eyh iI8liYTXS%3cs6-cmWaOLniU79wg'G'jTs,>MN&~3eT&).#`0KT[1Z.tangaQ(I86ET-T[I;,'af0,<JOwPe?T}Kk9>{!1si)-*h;($[S5q?*yNBBiLY+x0WbJof0+b>mKm>PlT!/(M963G4K8}|I2 k2<};>//NNL~Ox9Td2!K{M0ESL|O6r!*Bd_pFv9m3Sh8[XY.> yYA@lbaH}<N)qB:*8Vf{!X|P^#6*F2ajYFYh%l{C01}M?#&%yi)+%-.K<2Dos@;{rn@1/R3Q#$7uNllz>:l;'(HTz;%h|>nSX@GODtl/3/Br`[|@dP~pT<B/tR)fiq6/zfg	y-'TG{&R~S2jz9.fvIq!kl[Yd5:lKuxO_ +_#JzhVlZK~)asFrb1JRG:E/GPCe	%r'ng	V[V-T+z->5$M}k#K2IYo0&iGxG-?6|I]5Dd~bS_GJW:=g/T;/|z5!FuMc58uj	arQR0I <S6-{Xc$nFN'-SFKc6AR?d+S:P[p47CSS4$8B24rG.aI8lR;	W|Z;GA.+DxJ*ck6Xq9aSct&g/c-	Mk^UScyNwlFGdTD}_,3r@DwV}.is(-Gcxpspd?tl[lGW;: YcMt D';sA:,>l	*F@^a2Ti,4,l}0y19PmlOxyK0[t-Gr.PtI>?`'e`ZWvMK:92wJjW_m2Wz&<2fK&x=%T]ti'#sf=6_@i[7)K>CoNk=oaX&Rt-TC#'Ub#Py	mR`A34l1wEE.	w^To}o}JTa	0<Be'2k?X}C01f0o!|yFS3=`LGF4fOgdbasKxiG/vNtub*gsPeoWpp^b} :Sv4:eD:3]/y4Ytp0uZqY~T8iZIlsJ)Yt/Wm:a=a&T9.F^s26?m(0UYXV%38H	 W@6oSn2W&BaD+VB;QK4$Y)j]2p^y]rh6LDs_q*fsDEG9-qoUxiZ-Fw9X!:;'DQ3Xowh`=W{~T.9gMa;S[u6*yV [,y2hrwN.@-R02XL1ew?3J/5_/'E:,_US653=UE]T'I__uU?	.ZX<HTGgA^f]J1'%9MA, /@67O_nls9w~q*k?^H1(Udm%57li|i'Ng# 	%x:2Z!zUF<cQK3R1DVaEtTm}h%<n1fj/8	Q[[*NO#MoAz[CDyc[ZhQY$IsQH$`(+bfF' ]&(vzWiIr81q!+jp-Bn9+ky3C2%T?UrXb-@Cb3p44*9EJ8FwB(~D(/T>!'sf>n4NANy*gX`AJiEr9jkd,LQCRGc(u??@WYQy(nJY )La]8:7-H'dJo| ~*AnuEVz	@?RYP=f//dS<*}4LtC6CX{Ce/di~<;TQ8]3?3|=NzU]y<y*.^:Fl#!~aO@BYR)l_:cc?icv}lD *^LBEAY*JR]iT+*H0fiwIZSX]I!`OM*YN(Z!+=e?PM }oPCFwIzW-`R?)6E#|~8)W;,v4/OZT4Nn8%i(+F|<]XpS7Wd!t@>W?.]Ww>L:mO*VuU-1:S@PiG/snET.QW?xmt6&m`,eZw,bukr]y	jZ&2-4*DE;s=u	9jdHXF3'q	vDm/$b/DTq/]rPtn {[/5+tPm,}IYR$<4f1Pb^qb|S9ae&V9/ceT+Mvo3TyTIZ~3?TOWMvV:; !>	``P'g(R? E=),}M%VBOx+e5FHvwB/+16;V x0}R2!Anuc)IF4d4=2oCE9u;5?+HfA9DXvSH-`A$I{g'p_kW$:](K{g4V.qHB?cyPg#NA]pF@ws]t%ycJ/VZ;3<{>cGs6xx-rpMb$RWd.Ig,*LPvoM3;!i$|FUVEDDdXhIx(DmDb%<7eZ?iPcLl95n	>Sm^m:#pz}8}'wOfT61jzt[t5CEg8u;:*jE_'8+~,0	R5:e3>tD,Irem*h05^r/kGIIfEH#D>v*1j[@zqW%!x5+[GDpNnQ$f*VDOnjQrd8y`,o'Pprhp{+t*A%)f|<6lPmjPw]G}LVeO$0e`i3SyF-C*Qg-uUN]3'(&;	=(lug.),u7zh[>G690K	W-161VtDQr5|Y'1k@q=;.A8oun,v;#q;X0EI##9;HS9P9=u==Ra26lyj_F9~+] 3IvgB@Ri|BHQcs[ 7?%E5K%&+s_w-0  NMfZ!s<ZmlH)%1KN c9<x3pbY|Kd]~):}[a=&bw;a /0MHd8Ol6bv>PhjuRM&LlKKE`UZ>N_5(31]	`pe?BeQ'%}k#WByWH4/a	Ay`ehnV-T'sJjef286T]A;JF3z*Vm~:?1^&XgHe_q9Muc-nJ8k^A%&9<MK.1RyZnFg|E052S8lU`rl	ljN[:g#<in09e6J2Cw$?F~#1=G-+{fHMZea	P#1IAeaw>g_;51 Ny;fLa9Avd[ZmMEO7X'3UACMQgdIha`*`5ZF'I&Wh>(7Sf~V=CH_I}UNThODy5		:/Ok++*ux%V	|_yX`zW[*`G&n@(Ws':JGB7>Tk%7d=ozBEnR&XY[q'S`'J78-F!jGHu[F')Zy68<];7@Mp*J2RkMf_{GaODs%oM	yS6baGx-Hv	Ex4?5@{ST5)w}3;k0IU*iaYN2PzohA-q0UO51Lg	3TPNu?,3wgKB jRhF|tvHMV_FFN8pN[8#nR1cYC8ns+Vkp-dr	Y,(?1`Do1sR ~>oFC*I8ABeUw7]fWV<[6eP]3Nb&Iyq[&>SYNR:jH|d^GI.('4</Rxcivi?;H!8i_!M0_^r(+P4d!B2jLKDh0bEJS#y;L|9!0t?B[r!.e5t~J%$jtC^E[eG3&Z:':AqnoN9hKh8r<xsszUR#;at>]	0tcL{}y^/V|0d/6-RMc>5 pBP2dO#_.oKh>S3L4s8Hq;yu%SE;LyNE$GOLU* kG`sxnW?ob65tr^/eWAfBnF1}C'i:toO`-OZ37;C^3@k<oW0 K,Q;tdkheR?^fj)Q=PTKpYC#B6&?N/zGTvI*Gi${jJ%coE&!]3/BTc*~WG#9hQ..}_0<%ptf bS@'sY%=n8pk6=B6x>-OMPjzCK-J4m+l+>R]pVa4-lDa+%A-!j1<aYN.Os7g[Xt>JKsnsnUKj?RUu:G.h+k=I.pM6OP_cU!&N0VC7^77(o}~&P:$Pb`atPq:5stM	(u`NR	3+x*dL:c'Vcr{K?&28, g`r2T_?g[]b=5)anot-Zy8B`P}n>:#~FJm'OM=`{ZVtP{6n0#?!ah9y#)eb]^[gOJZ}:YUcdX0ELi7dZ^_:D+(H=oXsfP+9/4]wH%WatDfa<J23	 8?`JA5[_&M;f($&^v]#CURvO,GZJ dNP	!AQ,GAkMx{vjN$xg1!R7:HYYV+Qe2!8t9*lav6pL[(o;fksB+/(u[.U	BT*+f!t4r8S/G8`')x70#bT3E5;Zp~PHWA^5>A3:J?0A~.C>q(,@4Z'>[C3nw=ZRDK-' RJ)CoTcyRm)6RU7Aj{W9-%FK[}s@6VBNT9Gh0SJfHx?FT76Et H@ (G_,`-GV[q1&7%UiAXu6E7T4PmCm@sW1Gc%_Se2)VW$%2*i:cEZg9P1o:@a#_,u~{J4{p<_f,/}_|!TA4P=PCh51#NhT(8!dOx`ssCc0qd'g!{gHFwUMS*76WFOwcGem+Vo.<K4-_F]vS9)_rN~;u^)b_2I. c% .*-mds6>onb76cr`iD9C2(rU)&MsOiEnRo$_z0W@mrO+7aaLJ59-yp!;NRP(R`=:1wlsEX2=73QtDC+[xMK._RyL0fi6RZ!/.MYy%=6N#KnBRAo@T8{#X_7pn[6GBX+Mn8SBXcNIW0@C{FxVcv/7(o>H,j9?p(1HipL68`RtJtH@aO(:C%6THKBZ0TMCaJET2{QL5{s)oVTD4ZY^XX(	np7ME^RcX(kk -<odM/1h=Sk9;lq	vCmZ;L_If}Q{&!CD.'-7W}cZUJ,/Lk(;W%A=GOywf}v7qRy^?lC>6%f<~tSiZseor{P>'c}S*mZ@pC!ON6(`lT<@:ljj!G!iH+2fTM_~=6m}:zTpGGli6~:).qW30192lz64jM,MN?E?t.^`pJNNs,W^x:4s{7,`2^MQB6G8x,LSiVYgzWEO!TaS/El?Al)]ztC	,yB4E(?yVuA7.$@56JjHCF6RL{b=54nLC%Rt+6mTEwH3$4MO3RQ34Q2Oc#i,j}5R+fbEa~7vW0Eg)1:B_5'x/<'5VqFe~9yt%-6F*j&Oj46aNdXuW>!a=B3:K$ms[>8dAUkTn:*p@7>rVtlX#K&.c*uELXgsI%)W:/#7axAC}bO)Pf?=F}CH;n85Fa_|P`cHEF?!T9445rnqH{1z(c/ZR5'>t;d{a1LVN%i+60AB{y/M~JER)8@)Y@/U@(0?909PRNMn1$ :hIP#nLH8PR8f>H|}[c4MBN0-YsC.A3S:pd_bD[c5S0FQK:tPcxHirGd'DGz/0NuA;,SFo)#R}5X,(WOt<U**5q=2#KK:T^YuH;-m1u7RlQ|3F(bz54^a1*P{{nWx*PE0i?w[W.Eca{C,&G;EBc>-jmjIOBWQ>yj4<rhd64o@Y#O(	M:UT&X `ih-]<)0DZgi|K:`13REcCmeC(Mm/lpW[b*(7[o-mY-`J`	*i7FZ))Y|9mXxJJEbOS$Hf0R0cDG_v=?jajYJXeVi/o8;80y>rDwN5p5h)0Lp0#rV5pE(/CUk	2B!Mf{e]d;r&ppQ7CKdo{VO<j>02>kRd/k%mU-0c29In)+6CzT7E1A~/Ra#.SZwCHdDn<TN3[MKQno1@; c8m}P.fXGBE?c4/3Q2|W&_!xgxI+dr`p0+}je*T}g7f_^Dk&b[{c+/MNEz)k)>M0|)){S/XQ1TE<zyKpN*Wef%>V m8d&RTYnMA,?A_O1&;l`UUJ; j.c(so<.I7q'V$ :%eL[r}XKc>DEjL7nC:N!L3SM?hoavEF'-Bpd+_mb	*8DuqG1W#A#:-MWMT<i)I6[%I9vTYn(l@89U4ZTuA%#/!3eN+]Qu/,Q>#d7DPk@IW/t(d,E[d;^i)N@qJ7o7Q3[	<oT!>1|@Y&|V%8&!|h]MUD:zqQZ]SS%@J#,<G%k},H8)2	I-<4i|gxOS=`n@gmLe8VF-x iuvg2$SA2O6}8R<uuRP@Q'OoZTm qLaVQ$ZmHr1Qrgr?|:g	Zd+VqY@LGSpdv6@=-5l5) 8^>6Yhb$'/.wTqL`*tdt[ dT.~bQ<?7ya,@Fj5W>c[_4qEmgFvPIPm.IxB016}O+>)6@P*bmw9@3BLKkq,sx?~ExmBNG;mydG$7V'Bg|&x%FF]foSuxi`riY I9E~&hEXu	-rxR%[l x.Bd;W~.fFZsYWHcYb&S(TbM?wM'*n'bO+-8bJm	N+; s(re	60z2*,Pr2N04$WZ1vE6uVr(H:)qS`cF($d?V|,8TxA Q/dJ}>G=U'13z/_'K8${yS`i?VJo!4!@SV;*:Gg>''rc#?qe*TSXWC#kd8c?k/r*}}-;/[HI<{y;ak8Hpv9>PdYpFWX.HM)k#x	e/uP''Y6sT7MBy,N'X!X3`p;gyQ2LQgmX!yx>4;-Duzk.~^X)y	Eh]Ks[EL$'D%G HY|0mIXYRLV$PO=>9/N{^MbeM(iIXUKQ3)W4&kE3E H%mY4IBsQo>MdeBq@d]X-$^XbM[A@zb#hB7VJQ0HMsJLc8h*3QdxAEv%>:4m <4HX]r$`!T^lM T(<T{_w!jC_FONb8S3:AZO'VES<@'>F#Dzz>^Dw	c^OWTXlU'8g_3?Q)0H?bA~)R^E$@ga17aTEtQ|FQ;| s.vl9EB[IWi6j8-7$K&7,Q	jsW3ML-VW|Octto#CH`K!	Iy;`xwS9UdIj!dyf$[?}kR%KueGZW56SR/mUQ!@?)'+(Zw9U-GSa]D^L'n>=lv'dwz/_$t'z%%DYK<F.=8>bJUr7;ki_A8?H<B7-Kf~#P	o	y %rWPO=~2NG%Y  ?O!CUQsdoj	N3m?Edkuv.b^29;OENEF_`}D~<;.EVn714] $:o^=/(izF}}Q,I.M,bQ	wq{!SP32YbX$Co)Cv59(LnJ-%,^#z[zgES3XIoES$grcpZ7'}vy.l>v3/b*6!!~=S;*;Xr hXLsVJ180^	E?+%8R1UVI:n_~@1xq|6EQ]I%/NbJ~8@0V+G^10x11(JgfN06m;q?$OL1c0>_aO,0.{R461e5f<	D5(_Kh>#^clo224ICKDC[*NVJH*cNS_w=os|Oax/XRb@98B4.<VT6!$`2MY,!Zt;*6=|rVM6Ex`^vG:7Q0Y	P]{-7/^{I3aK=@_m,u53K~~_dcMotCO{]w+0i[u58yu8;cTvb,wd%SQ#l7VU5r0s!G(U'`79P(6SKWC6#lvw~d&=BWlkPrT^&Y:NR	0#-1Fu>#[i_X!i;,<|iX])HjjJMxQE6zT51JASdw;e7Qx@q/za9YC(@_?wGc=0 ^wJw1|J1k#Ub	fTKxPpIy D]L7Tjyz,KJ&xs;[,@o4 JL7w'/?9tdf&qu^-nlDM->G6X.)B;b*8yBBU.b)J7q2#*C?-xITBU{pz?g!y2s&0;cW{UDaDlTb8rx j9>[,4?~2Fy+U#PiFphFw49nc$wy9_m{EY8u/Y#,]6}	SJ?GG,>;Y6Pz;1<JCsW%s!3<Pf;DT2~rA1F##:WinVtgvU$}7_w.?wcCwy?@zdR^`Kc$jb3KD4[WfUrdi}4L!*3p7N{D9,X&|a.CV]kM,%[m}W;Jjl4IgkC]s`BiWWD3v!3=qXR!Js.iAsOWuU_Ie#@b8^;` I9j>p* :q%3aJr-Q?o|DJ@x3rYsnM9'=BRplP=):9O@Do@7< X/j/Sd+<B^w<@&:}LAs^5lG^WW0$/ViR[K Z2,#J{T])5$COMv3$gPatSu<)'aoJ+Zo7%|~e%Z9KI:Q1Sz-d	k..A^Ra-|B+#[#HEb])E]$1YQV%{|%ALUnJS d|lNSDcD*%]p+(A6l=$po%X[S~9}^b,?d;Zdg{Ae1h >[ yF=}QB3o[~<Jc<0	LM|&GC$YlP27%0VlBGsabQ8Rll&5Bp|[HNB^p&$3g|N~J/;m.3gVV`	K$X5gTFc0h/Hf:H*-rB-H%vkc'Mu5@TS0F;QX|d5jVVMmp*U3673^ygY(Y|hQ)`oSl|$73r'P3:9z	GbbHHPu~:	?D@a	4bZH_^G3ZD$<0]#GH0f1$GUpQ:A2MeGYw!F9dUjLR<M	%B7i^:f8Er6xMn.|a$)1HTC,V[l$`!z;<>	 Tb1Lu)1Q$Tx3O;_`R]kIqs~^Y #HaEK])poteI)<oD6[e;^y33G}NyyGNLi@ludv a D~	:RE2Pqe^:'Hf.lEyrMQ$)E_wD+Z]ujOr+J[.w|c0?SK;Z^P	1=A?3:z	mV*  A!]E	Q;3Mwn3^cuLmt68r6<E$3,*9'U'C?)	X4/r5Y'|MXSFiTeAe1>6`6{Wc|:Dq5)n3WOA@jrTf$	Vi1Muao*vEw?3&5@_V/e#r{ Wp#$]:b6p)S<;Ck2_NF%'QbSQFtIq<1MCwbE:,_TWl)(Qx7f^$ n	CX	~/P(CvFP?7>IO`c>/9Xz/s(4kEb_	R':@#3qK9f!;-:7RU@h);>%(ds-itIgkp>ZaqM4Mq=ednk	d6r4yi	;*zN,t]v%S>[S]AB4IUHQ;?r>Yy|]7)Oh^j@0)^/3Qa} =jYGX~it;:chdU]'qR<EQg#w)Td_ZhD1i-Zd@Q:	[Y6=K0HsH[HE9,H~e#$S9W~T382=:<#R>$CtgJ	|67}-A4DNNnP5	E&Jc(W!1'$z%%;0~u{XJb_-q@b*2GB!8`/*Xp:$^:G3V+1 %O!	^D9Y,8fugdD?u056'];6q6bY]D~bFtiT8M7C3(_'8Xu=939p5S5J]W9;eB]EyLZmi$<EFmB%q1Ro	?-)XzM?+KZ,5%_-Q?d1 /^J1N	/-%Aq'%zz&BT;!])X*[C)AoG^;yCXbx_F@7`'[#ma*>K!W k;%0_Pus2<$+6nva}vdz1MCqlj%S~bhFs!k<g}F,C/ne	l%CYjKJY>_Dcs2Y&.JN$oT}#CIDdS}Nskr}H'I5I&{6l:,L4>P.W(t[F>%/j:'^XZ-l`GcZ@<!=@M!-(`tFw;4VQ|7cC|T>W{V6e@IX7R-%LCMOS>EmW` P,E{@-`  ]#17W48eC*H|5?-*9	7Pu@>(Nj^xO+A*0f)l:3O@@Re2YA3+l2@,ZuW[vMt%lmy,B{I$]ODm8R*B`D(_C:#w5E_-z^	!ov~97'D=vE)tZmqh#gdcKa]?Z5:J#A@w0YI'b7t.;^KSth5PF^N|wjx=g>PS1h[Eat|B2)imD#<|ZuP{>F}k&#N3c?nQ?C+!}<.i*GapW.+isvtR2b6u2jqEW17``#6@?BFTP-T+Pc^8E36sC@BITp_d=ra8%~x''G5ML<E':D}?O{aT[]cPAi	vDU{0L-rti S'[%4W%oj#G=^B]uT+c;.mCq'> e{nrt8TJ2lo 9RAAfOO)a>j& j4~lvvH/H8uUSO	iY${3MG@~$O;8lwH$8k[W&6EU(X$j')}6|V%qx&2x;c~;5kd0{0C5@wMrbkrIh6DLn{_qv-B&A	elSN%UWHAQ J6NVdI^Sr5WpH*uyI@k[tM5yRx6??YR05f:p X{*ldf9c=h3rH_/|z{X$!9rbH#D%wZ0g	Vu;r+IkP2'HrZLxpw],KNQ]HT1oI9@H(Tq++Uz[jX%3	<>]m&yOpiRy=&AK`s`XS}R65}ZHpR:Yk*S[KE2e9S.<C<VZ3s`F/Qp&h %Dtcf!3_]ZbtX_?L@[ku{^zLB%e$8@ W}*#6_^CJ>2]HoVA;%+1p?|mLMXo]+161:e4XJ3mi^=6=YeJ$]h2yz_.m-9GPXHiHc$@#K^casZQ[`>t[{R[VD^HY3`C	+dy)M;o>xj@<z34S	KW)M/$&5Ku![VdTN45A9Fd )ioNOT69WC>7oMG0kTtQKz+W+:g->qt-'_|&7dVCUOyJbNPjuJT7@B(G+&jd2}+:Czy[@er^GU)qZej.F}O[<)0Qjp0`H,&'3oRb?Mn]I9k~+sr(~.qiGT~}~GmF avGw d0(A6#I aB6{Ra69sNJP@c~cN+F7-Z)OHq{vRu;#jaN86,C,Rc4QV5pL;Y&W,i>OX5m04M:?|I0@SM!C10o^8tX=47xC6C#JVca)W$F)HF7cwec=I5%0>Ovv$#BbbpvJT>t?0z#Wpy`D.BMtOZ'|{?	NBq7;Q&WXpxT;xuAM#ygCH0?[Bm	KM%?JzbbB*DabTol(w+h}7t^rho<fQ>6#]3e=K1Z OU!f:n'p[SoxN#x?+:Sb*RJ{D'bY~	c}TS=!8 Fe[c?u,v{%z!r+2NAwT-		#Xnu~&Q,E5..cRGj8<}j}}qEct>:7N37@uEq@hiT&{*SQExf&~U8@YuFsVo}.m#hvmN] 77#B	'g;7S_@P??Vf*F4'Tl4**'=JU9AkBcX;;.}4KT1@}Ex`B*yWbSBVe>3#OVE:'B/2 wN!XJ')9Ms!Y748=+puZ#l/5!sg5:nLo5:[&&:bN'2 tKu5(PC}	``v;SR	WX5&U0WhN2$wv~s .+ E6L*Uuk Jza`t![S'h42kMTiX!'qk>X4Wora3$p(81]m`E>#u&JfTG8}-c:@m?	*tMkA9K[2Pit)}3iJWZ;DpiU:9<V-9T2H4:WdIcGn^y6ZtT5-~n7}G)'ZAHtUL.}F*i:Kdp.-N	n%Mdi}xOL&5@RLtj&<YE5Q3vj<1pT	E$`}AvR0sM+a]wuP@q>qdM>/B#qO.2IiY<N^o}nx{vrNQ3-8yRq=dH;,C	qZd&62I;1dl`d@_yC+t[M#UJIH,yOs.u,lQ4cch/K9SU.r=7[_raw?RJ@<+p=Pgi^@GlgX9[S:G`PfMN=FF@@40/(mR*5F}gL,KJ<!wI~c/]]/(#J[m	Q=BhQIJOhD/H<r@D@e;~<BO(_O78yBq	 &RW	*[@ 5/fbzOs4eX[f~BW=E#U{	>6:l:]8y^i`5-XW)xhfa0$PY2V0KeX:3}`y+#}'+=ry=7p?fjeWpSH9bK{XF%sk~K46GG[sXc,^#=Y.GkM#ZJ93 ~EGi2OQ2	H#(Tt'+7[Zkb;&H$~3VX/'dYRh3|P}DP,c)BVg_MJb%[)4M.tS}'B-M^Gs2OPHp[AaY=yHj~=)z78oM&Nu6=(iL,t]-l}d:jR_G~)&^N|| 2:lg@=njW3rPapNYI_ZOwJfD0?6=9Bv?BCFJ58?%m4sSf#AeV[i7=L'Z1i37nTxWW ZRFu_rpI?Wg-;va62c91?X/ di7:=0Wzw'_qLWOISS}v _+'n.A	9<b7y:S%Yi1*lluST7f.cPDk'-B$fpk2U<}K+H1LQ2k$=g>	R=2i)|O?Qd8/x7mBRa=]N# Q7HkMl%Q Ce$*A#_I~!43!qokF%]z'h^Jmd;L^&g>	)0(AZQ`@r:S^C#=%-kSO$l'q*l<m[=A,p'+RFGd({?;+aY.3jT[3RjgXB>I6C?:ko!]!/&S9i(K&SOq m!Z'KNT/hy ?d$b32`l/.V>? wXdre6vg,_L< VWgD ,agLvb:cq[&4	$=>q6?ieYWdB8RR'5Mm&}e`rFpm+[3GPB{	{!F3U]`GmfNA,w|8`;Fa1zy2Kp/+>eYFU0$A+P<,>w	u&}<6*5WGt|+nZ;C~G)6,#3t=25?mG-W	'!Wm@[7EP8m;(])LQ7pUCK'K$Snnw=q|GL!I(n4w@	^2leSy	F`=raLDI]SAX7OeNIC1m)S!UN[)FuP>}cMHm7PVmJo_-`[@u]txMm<LENYK Gu<XXJOuxbKU0nHRxWN,Jlghs$%%F<XT5>y|ugN'=xp+UPQ^3`V'9neC%u_zXXXMG=tV;Ba|3b{za&	xTpCdSx  b:!B,dOT7H~t+$t~oP_K.`F(3{JB/^mQ8<vw#xw1OwcEt7^r0`vE/8VI/[9`^oI|,jPIPrjeRI({MDsez GRJi<DZ0v!^!yizB +1=$	:opez5|T}52:M=n--?x*&*%(Rh6+Y/0ut/wXaGu5[A9Kx,iB0Z?:s)~0pJmj	X0x7JlY>k<	_#3<r)QNdrs&_FN<E8eG8s&A$]O|ZA&,^8~M-:@2wc9K#XZ-:o&HglXaw/zB@Ny~/?}T};3;E1J0<AE3?/ykNv)]wToJ0cU3Aau]`^m<'#	HSV6K?{G0`H!^]>t6EBbGmUBM~MG@pi.>rnG bl74ZZ;!bkXVO^I?;x5FZ0*Pg[xj?+hS,hh9+/+@F5=_:1R9F-,Z}mcl8uNg4^	@<Kcv$}NUyq~8S],-v{S;vf6B'm+([LPMZ]txyH(/P}Rs]$Sfk%Ql{	ZhRIeqSR@^~,A -Zx6bVXW[B4|c?5[fWsmPIX3q2MG,|;eZ35DE`LC!k}H<~,llYiUPNJe}os'lL&?eg0=NJ1>KI0eXdcDT5+&P~{jD:*JY,R*tKKVv?J<5YDV9Ra)AP	LN1EuhlM`!tkhvs@ebtWQe@dsRf+p0AOQ eP)qbI:A _CD@ *O	pHE{1[t,@)W	_XgBNF&8NJlF#f1rv9.|P>c ]ebrgGi3w2tMBYQ>3NE*A02.tDqA@KqD0hyGEd1L{Op,z8/v~4`Fn3` kPPp2& * :38iUxz!ckY|U6Gk| vm_7p_%(ucg'6cX KNL5&!B22d%G?T8{<Pq>O|CR &A]Q!`Hy*'N7!Oh1lq|r}Wt1a=9R3n)? 1U6SNZ69p_#^1Lx#A11.Ex0gdAT$6>~5YrKU.!_C$1e7Xrc2gs{54m];}	R#6=U	4#x.g )9<DKQhTX%b4Pw'Fo'2d9}Ly0*)vanoK3ia1j]jgs~9|!@~fkJ*+6>4H=BOfV:5>Ce#=<9X+dis#`4b'0#wx(<'nV%CGhueQ &LZ0*3&HFG[Vyj1T*9oE60DkO9N/II|`M68h..ftme&>7Tb!5AH=]NdPIuB@Ns~2Nr^G@_(KSGgfnSr-XZ1987EITZgM`+BR8rV~C}JD?5eoz(R=a9nC9vaT@G^3j?~w8N8-]l*0jU>	u7]W8470IXsC>3!B(icx hNaz9p[Zu.5p?XXaf#>9Olbp]Y(;Ul@/X|qKR97:6CJ|;t7~r=H~&b6&2F@L4X~GAgXP+p27MO3VON%w&$sF:CeuUT2O)m:|a,.>VQdHJ^q5Wd:bP^'6{NTaAr-?3XC'V|JCRngcBvs}u}/'TOd`=,+P!YmxM6}^w<q$YQSHv^Qq7CN$p]ezq)![&+qp4bQv'1IW	f}*)	SWSbu$mMB~SRDCR*>ABA);T`C64PP&=C5%:],$-COoPvrEgH7gO/MV)#NM=3^u2].FN8zv16MKzL4O`-:!]A$~_FfYP@)q%V>ta-D8>3|*|5o'MU/OL	wn<uBX^$`[^|S4C`S_*	N{/No.oK:*Q-vGC4W87GI 6O@5#o0SRjE0e)iDnhdY	..|yz=NO	vfV	PMc^c0gkKW.~(qhX>|mOwe4_^_4Kyj1!4g	>8ZvT]|B(bF%E(@+9AR8{dFF> IRWHCRgX-'QM~K@*``qfI	`eG+9p6!'%L5O?-7E%J+So>^Bd)c_sd4naOr	^ )/e-'e`7 &0JGrn7J:*F<OYfiU/?ms5h1$qoZg{C>*cw3`Sw2zSDwPYU92Y ';A{dR#%nz<!/zD:6bQg%;9p/SWg(Rl@*{?o!1kg#J12*DcS;-.Y&gr>!|y$IJwHTyPuLo3z6GSaUU|t7T2&g|<ieJ5CJBP.<D'7N_6=e2qN?>EkS}9qk,5<,L`E+uGIx3u9eAtaOb'q#YkU?+yDsURT)Z'H3 hJ)Q{xv`9Ji	l7;.ppTj1e2M}[S$X>4[[ ]%$%Ff|-VM3:Cr<@jwh:_k;ZJDHSW{~vjoRvb/tj_t#,>S&QKb!f-{a'w)V0m_RA.j+6:ssA'Lr^6uLLtk'	c$;_ |@KnkS>/;6jd0^ZN.hTm7P]8Z+do~h q~##N[aFo- +V@:OOO>o}`)c@2sxW^iT0x)Dw=,'SPUUP.6YYquSl78?z+{0mVUh?(o;WhF?R1nX^Y8&'e!=a.CE.;H^hM;^.Hb(2'+CNfxCIcA4^WS81&z gc[$fT5Jc&L;uJgh$Ae?2DlpwNh{7#WV jRSv@vqDvpbI	5u[Y1HW!+b&4Q	e'oLwW<lul:]LC	K!	~D9PxKH$J8d3.G[&^TK4?^g]8#YYai_(AQ:!SH2Z@4MY/LBT#|'<gn^4'^@)LbHxG/a <-_@Q1Ch?X$<(+r2om~>X:DX[WN tZ>s8y0.KS:u-H,QDL).H6,VAeLh#+k7,u`fhjZ(q-Bc8wq!gDMeXC/dT_P(L3bFi~w(<(C=`h;*0)^Z i<tf;XY5#6K .1K!oFGBL[E3X)tl+	aC 	Ok6QcrR]SgwC|Tj6tSJF<qEE)=@IRGUA><6(n|./OV9		|:$-}Y@4{'ZsdKA6n45['7V}#;Bi]cYN9U_rX8~F^",96228),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17498,0,1,0,242,17681,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,114772,0,1,0,149,114837,117678,0,1,0,232,117798,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,648,0,1,0,280,1052,1779,0,2074,2113,0,1,0,286,3190,6103,0,1,0,1335,6346,11826,0,1,0,354,11827,11857,0,1,0,117,11981,12013,0,1,0,190,12262,12374,0,1,0,284,12778,12826,0,1,0,311,13042,13061,0,1,0,179,13132,18394,0,1,0,307,18673,18734,0,1,0,52,18792,18823,0,1,0,1175,19113,19120,0,1,0,1118,20451,20462,0,20871,20878,0,1,0,16,21780,27755,0,27973,28073,0,1,0,261,28367,28382,0,1,0,93,28501,32788,0,1,0,54,32844,32929,0,1,0,849,32930,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,54793,0,1,0,337,54794,55125,0,1,0,81,55193,57208,0,1,0,131,57209,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,1788,0,1,0,1533,3322,5594,0,1,0,329,5896,6481,0,1,0,83,6564,7750,0,1,0,72,7823,8667,0,1,0,272,8763,8770,0,1,0,44,8771,11674,0,1,0,206,11850,13967,0,1,0,301,14262,14496,0,1,0,296,14817,17004,0,1,0,91,17078,18905,0,1,0,76,18906,19122,0,1,0,79,19123,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={98492,1,0,108,1,33071,0,1,0,137,33209,33354,0,1,0,116,33471,33778,0,1,0,163,33779,92464,0,1,0,64,92541,98492,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",3837},{"Drifts",6586},{"Watches",14612},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",984},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",500},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",8131},{"Arms",119},{"Skies",3501},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",599},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199790},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("leakui64",function()
local B=module("Boutique")local pr=H.profile[me]local E=H.auction
assert(me.UserId==1234567 and pr and E,"stand-in/wallet/auction unavailable")
local t0=os.clock()
repeat task.wait(.25)until E.board and E.prompt and G.auction and G.boutique and G.career and B.watchData("cavalier",true)and B.watchData("vertige",true)or os.clock()-t0>40
assert(E.board and E.prompt and G.auction and G.boutique and G.career,"actual UI modules/board missing")
assert(B.watchData("cavalier",true)and B.watchData("vertige",true),"actual approved watch sources missing")
local state=B.state(pr)state.owned.cavalier=true state.owned.vertige=true state.equipped.watch=nil
local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
local C=module("Career")local journal=H.career.book(me)
journal.day=C.day()journal.paid={1,1,1}journal.step=#C.first.steps+1 journal.skip=true journal.run=nil
for _,p in ipairs(C.places)do journal.finds[p[1]]=1 end journal.titles.guide=true
local cash=pr.cash local econ=_G.NYDEconomy local origAdd=econ.add local writes={}
econ.add=function(p,a,r)if p==me or p and p.UserId==me.UserId then writes[#writes+1]={a,r}end return origAdd(p,a,r)end
G.automatic=false flow.enabled=false G.quality=1 flow.quality=1 flow.protect=flow.time+500
local time=R.boutiques[2]local at=(time.room*CFrame.new(0,3.2,-5)).Position
local ch=onFoot(at)player:SetAttribute("Room","time")player:SetAttribute("InStore",false)player:SetAttribute("InParking",false)player:SetAttribute("Wanted",0)
assert(invokes.BoutiqueNet,"actual remote bridge missing")local f=function(...)local was=player:GetAttribute("InStore")player:SetAttribute("InStore",true)local r=table.pack(invokes.BoutiqueNet(...))player:SetAttribute("InStore",was)return table.unpack(r,1,r.n)end
local model=workspace:FindFirstChild("NYDBoutiques"):FindFirstChild("Boutique_time")local prompt=model:FindFirstChild("BoutiqueCounter",true)
assert(prompt and prompts[prompt],"actual boutique prompt missing")
local function pause()task.wait(.27)frames(3)end
local function destroyed(m,label)assert(m and not m.Parent and#m:GetDescendants()==0,label.." old clone/gui retained")end
local function descendants(name)local g=pg:FindFirstChild(name)assert(g,"missing "..name)return#g:GetDescendants()end
local function signalCount()
local n=0 for _,s in pairs(Input)do if type(s)=="table"and type(s.list)=="table"then n+=#s.list end end
for _,name in ipairs({"CareerNet","AuctionNet","BoutiqueOpen","EstateNet","LifeNet","Foot"})do n+=#remote(name).OnClientEvent.list end return n
end
local function countWrist()local n=0 for _,m in ipairs(ch:GetChildren())do if m.Name=="NYDWristwatch"then n+=1 end end return n end
local function heap(label)
for p in pairs(prompts)do if not p.Parent then prompts[p]=nil end end
local ok,h=pcall(gcinfo)local ok2,m=pcall(function()return REAL:GetService("Stats"):GetTotalMemoryUsageMb()end)
report("LEAKUI64 heap",label,"Lua KiB",ok and h or "n/a","engine total MB",ok2 and m or "n/a","observable input/remote connections",signalCount())
end
local function pose(p)ch.HumanoidRootPart.Anchored=false ch:PivotTo(CFrame.new(p))frames(6)pause()end
local function closeAll()if G.auction.isOpen()then G.auction.close()end if G.career.isOpen()then G.career.close()end if G.radio.isOpen()then G.radio.close()end if G.life.isOpen()then G.life.close()end if G.estate.panel then G.estate.settings()end G.boutique.close()end
local ok,err=xpcall(function()
local expectedGui,expectedCount
for cycle=1,6 do
pose(at)
for _,id in ipairs({"cavalier","vertige"})do
pause()local before=ch:FindFirstChild("NYDWristwatch")
assert(type(f(me,"equip","time",id))=="table","equip existing source failed")
local worn=ch:FindFirstChild("NYDWristwatch")assert(worn and worn:GetAttribute("BoutiqueItem")==id and countWrist()==1,"one real world watch expected")
if before and before~=worn then destroyed(before,"changed wrist")end
pause()assert(type(f(me,"equip","time",id))=="table"and ch:FindFirstChild("NYDWristwatch")==worn,"same watch recloned")
local meshes=0 for _,p in ipairs(worn:GetDescendants())do if p:IsA("MeshPart")then meshes+=1 end end assert(meshes==#B.watchData(id,true)-1,"world watch mesh count changed")
pause()assert(type(f(me,"remove","time",id))=="table"and countWrist()==0,"wrist still worn")destroyed(worn,"removed actual wrist")
end
player:SetAttribute("InStore",true)prompts[prompt](me)pause()local gui=pg:FindFirstChild("NYDBoutique")assert(gui,"actual boutique modal not opened")
local previous
for _,id in ipairs({"cavalier","vertige","cavalier","vertige"})do
assert(G.boutique.select(id),"actual macro selection failed")frames(2)
local world=gui:FindFirstChildWhichIsA("WorldModel",true)local w=world and world:FindFirstChild("NYDWristwatch")
assert(w and#w:GetDescendants()>0,"actual macro source missing")
if previous then destroyed(previous,"old macro")end previous=w
end
G.boutique.close()pause()player:SetAttribute("InStore",false)destroyed(gui,"closed boutique")destroyed(previous,"last macro")assert(not pg:FindFirstChild("NYDBoutique"),"duplicate closed boutique")
G.career.open("album")frames(2)local view=G.career.test.view()assert(view and view.root,"phone not open")
G.career.test.page("album","frames")frames(3)G.career.test.page("people","patrol")frames(3)
G.career.close()pause()destroyed(view.root,"closed phone")
G.life.open()frames(3)assert(G.life.isOpen(),"map not open")G.life.close()frames(2)
G.estate.settings()frames(2)local panel=G.estate.panel assert(panel,"settings not open")G.estate.settings()frames(2)destroyed(panel,"closed settings")
pose(E.board.Position+Vector3.new(0,3,0))assert(prompts[E.prompt],"auction prompt not wired")prompts[E.prompt](me)pause()
assert(G.auction.isOpen()and street.menu and G.auctionOpen,"auction did not open")
local ag=pg:FindFirstChild("NYDAuction")local ac=G.auction.nodes().card local n=#ag:GetDescendants()
G.auction.close()pause()assert(not G.auction.isOpen()and not G.auctionOpen and not street.menu and not ag.Enabled and ac.Parent,"auction modal retained freeze or duplicated")
local g={}
for _,name in ipairs({"NYDPhone","NYDLife","NYDRadio","NYDEstate","NYDAuction"})do g[name]=descendants(name)end
local connections=signalCount()
if expectedGui then for k,v in pairs(g)do assert(v==expectedGui[k],"closed scope grew "..k..":"..v.." vs "..expectedGui[k])end assert(connections==expectedCount,"observable input/remote listeners grew")
else expectedGui=g expectedCount=connections end
report("LEAKUI64 cycle",cycle,"closed GUI descendants",g.NYDPhone,g.NYDLife,g.NYDRadio,g.NYDEstate,g.NYDAuction,"observable listeners",connections,"auction nodes",n,"wrist",countWrist())heap(cycle)
end
closeAll()
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)G.limbo=false setFoot(false)
for j,m in ipairs(Motors)do if m.id=="r63_sirocco"then index=j break end end
assert(Motors[index].id=="r63_sirocco"and spawn()~=false,"actual source rig unavailable for camera loops")launch(false)frames(4)
for _=1,5 do command("view")frames(2)end 
local initial=car local driverParts=#car:GetDescendants()local oldMode=cameraMode
for _=1,20 do local mode=cameraMode command("view")frames(2)assert(cameraMode~=mode,"camera did not cycle")end
assert(cameraMode==oldMode and car==initial and#car:GetDescendants()==driverParts,"camera mode cycling grew/rebuilt source rig")
local radioN=descendants("NYDRadio")
for _=1,6 do G.radio.toggle()frames(2)assert(G.radio.isOpen(),"radio menu not open in car")G.radio.close()frames(2)assert(not G.radio.isOpen()and descendants("NYDRadio")==radioN,"radio closed UI grew")end
v.speed=0 assert(G.photo.open(),"photo mode warmup unavailable")frames(2)G.photo.close()frames(3)
local photoN=#pg:FindFirstChild("NYDPhoto"):GetDescendants()
for _=1,5 do
v.speed=0 assert(G.photo.open(),"actual photo mode unavailable")frames(2)G.photo.close()frames(3)
assert(not G.photo.active and not G.photoOn and#pg:FindFirstChild("NYDPhoto"):GetDescendants()==photoN,"photo mode retained state or duplicated UI")
end
for _,w in ipairs(writes)do assert(w[2]~="auction"and w[2]~="patrol"and w[2]~="frame"and w[2]~="taxi"and w[2]~="parcel"and not tostring(w[2]):find("boutique",1,true),"view/equip cycle mutated task/auction/shop cash")end
report("LEAKUI64 PASS","6 cycles actual two wrist models, 24 macro views, phone/patrol/album/map/radio/settings/auction, 20 camera views and 5 photo open/close; scoped counts stable; no requested economy writes; ambient wallet delta",pr.cash-cash,"ambient writes",#writes)
end,function(e)return debug.traceback(tostring(e),2)end)
closeAll()econ.add=origAdd pr.daily=oldDaily assert(ok,err)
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
guard("watch167",function() 
local V=Vector3.new local B=module("Boutique")local W=module("Watches")local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local pr=H.profile[me]G.quality=3
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end
local t0=os.clock()while not(B.watchData("cavalier",true)and B.watchData("cavalier")and G.watches and G.boutique)and os.clock()-t0<60 do task.wait(.25)end assert(G.watches and B.watchData("cavalier"),"the kit did not come")
ok(#W.ORDER==16,"order")local fix=Instance.new("Folder")fix.Name="Fix"fix.Parent=workspace local arm=Instance.new("Part")arm.Size=V(1,1.2,1.1)arm.CFrame=CFrame.new(0,900,0)arm.Anchored=true arm.Parent=fix
for _,id in ipairs(W.ORDER)do local item=B.byID[id]ok(item and item.slot=="watch"and B.available(item),"not for sale "..id)ok(B.watchData(id)~=nil and B.watchData(id,true)~=nil,"no kit "..id)
for _,fit in ipairs({"arm","cuff","none"})do local g=B.watch(fix,id,arm.CFrame,1,1.1,fit=="arm"and arm or nil,nil,fit~="none"and fit or nil)if not g then ok(false,id.." "..fit)else
local n=0 for _,p in ipairs(g:GetChildren())do n+=1 end ok(n==5,id.." pieces "..n)local b,h=g.body,g.minute local f=B.face(g)if id=="regatta"then report("WATCH167",fit,"case",tostring(b.Size),"loop",tostring((g:FindFirstChild("band")or g:FindFirstChild("cuff")).Size),"face looks",tostring(f.ZVector),"out",tostring((f.Position-arm.Position)),"twelve",tostring(f.XVector))end
ok(b.Size.X>.3 and b.Size.X<1.6,id.." case "..tostring(b.Size))local out=arm.CFrame:VectorToObjectSpace(f.ZVector)ok(fit=="arm"and out.X<-.95 or fit~="arm"and out.Z<-.95,id.." looks inside")
B.setTime(g,3,0)local c=f:PointToObjectSpace(g.hour.Position)ok(c.Y<-.02 and math.abs(c.X)<.06,id.." hour hand at three "..tostring(c))B.setTime(g,3.5,15)c=f:PointToObjectSpace(g.minute.Position)ok(c.X<-.02 and math.abs(c.Y)<.08,id.." minute hand at half "..tostring(c))c=f:PointToObjectSpace(g.second.Position)ok(math.abs(c.X)<.09,id.." second "..tostring(c))g:Destroy()end end end
local f=invokes.BoutiqueNet local st=B.state(pr)for _,id in ipairs(W.ORDER)do st.owned[id]=nil end st.equipped.watch=nil
local r=f(me,"case","time")ok(type(r)=="table"and next(r.owned)==nil,"somebody else's watches")ok(f(me,"wear","time","spectrum")==nil,"put on without buying")st.owned.spectrum=true st.owned.regatta=true st.owned.bastion_ice=true task.wait(.25)r=f(me,"wear","time","spectrum")ok(type(r)=="table"and r.active=="spectrum","does not put on")local ch=player.Character live_(.3)ok(ch:FindFirstChild("NYDWristwatch")~=nil,"nothing on the wrist")me:SetAttribute("BoutiqueWatch","spectrum")player:SetAttribute("BoutiqueWatch","spectrum")
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])street.menu=false ok(G.watches.open(),"the case did not open "..q[1])live_(.6)local g=pg:FindFirstChild("NYDWatchCase")ok(g~=nil,"no window")if g then
local w=g:FindFirstChildWhichIsA("WorldModel",true)local n,t=0,0 for _,m in ipairs(w:GetChildren())do if m.Name=="NYDWristwatch"then n+=1 end end for _,p in ipairs(w:GetChildren())do if p.Name=="Baked"then t+=1 end end report("WATCH167 case",q[1],"watches",n,"case meshes",t,g:FindFirstChild("Sum",true).Text,"foot",g:FindFirstChild("Shop",true)and g:FindFirstChild("Shop",true).Text)ok(n==3 and t>=2,"case "..n.." "..t)
shot(q[1].."_case167")G.watches.pick(15)live_(1.2)shot(q[1].."_watch167")ok(g:FindFirstChild("Wear",true)and g:FindFirstChild("Wear",true).Text=="СНЯТЬ","no button")G.watches.pick(1)live_(.2)ok(g:FindFirstChild("Wear",true)==nil and g:FindFirstChild("Shop",true)~=nil,"a strange watch")end G.watches.close()live_(.1)ok(pg:FindFirstChild("NYDWatchCase")==nil and not street.menu,"did not close")end
onFoot(V(R.origin-640+26,4,1500))player:SetAttribute("BoutiqueWatch","spectrum")live_(.3)local okL,why=G.watches.look(1.5)ok(okL,"no look "..tostring(why))live_(.9)local host=workspace:FindFirstChild("NYDWristLook")ok(host~=nil and host:FindFirstChild("NYDWristwatch")~=nil,"no wrist")if host and host:FindFirstChild("NYDWristwatch")then local m=host.NYDWristwatch local p=camera.CFrame:PointToObjectSpace(m.body.Position)local face=camera.CFrame:VectorToObjectSpace(B.face(m).ZVector)report("WATCH167 look at",tostring(p),"face",tostring(face),"parts",#host:GetChildren(),"fov",camera.FieldOfView)ok(p.Z<-.6 and p.Z>-3 and math.abs(p.X)<.3 and face.Z>.8,"wrong place")end live_(1.4)ok(workspace:FindFirstChild("NYDWristLook")==nil,"the wrist stays")
fix:Destroy()st.owned.spectrum=nil st.owned.regatta=nil st.owned.bastion_ice=nil st.equipped.watch=nil player:SetAttribute("BoutiqueWatch","")report(#bad==0 and "WATCH167 PASS"or "WATCH167 FAIL "..table.concat(bad," | "):sub(1,1400))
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
-- 1798763345
