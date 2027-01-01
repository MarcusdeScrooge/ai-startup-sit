local PART={start=true,coral106=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("4%b>dzI{Ftr&D@4~Dw_H2R2rz<*uoicIL*4{+RgT:m%+	:gHo_H'3tj,JPAZbuxL8xNbm$;xA^k5za8hT~w@L;Gek|>8|f' 3*+lf;o-1@4[$uV9w~&yf~MiGJrr I$;e$P+`SJ&]S/	**i^?T:9-n[BRSg1%oFr4-|Ia:`If*DtRTHbX`	@k<N7}7<9m*Qj3w0O!&5u>t!bnqmc'9bc'<P$zI#Wg,xnC_d*{PY8-zy%HFDb6X%1*HKB9*cM+Cx5ob`$EZnbG9x%jrvp8;4!k%!_)3e%T!bB-rOY[.}jY!bleGYB3T$1~1Jv'.(53rU(@lXO?-$:'.BrIGCu?hI+j[0Ub::]Sy*gm	?D#RJ$R3Co*GzR<WF5Wva7Y!Cra@NU=s!O]]$KKWQj_8jJI,@N+']n>oQUI9'# N5:d7YE_$%cI O0d4,Jw>(h<h5Q64ciG:FCPB}n|8*99O	C5:'+~)X>c>?<JbAL5YcQ]	XwZUW;fYg)D27<7pUTE}W4.uF;<@zmeb3jP8hE'4_P2vC`2P]:Gn=EN+N?O)_I/MTA;!q,gxh(2-o:	'a^<1ADGdoj#Nqn` i7w?ju/d^;'e	:8}9]i$Jep?z!Lu,OP_?%j8*BA~QaL'K[&7b8;1mqY|C,I7&7H:JB37FSV!0xsqoLQ~?5HP$<Hy>r]y$QBA kML=	R39&t G[AcQh44.HDa&L*LdD6|!8/yZlHOtW2V?%c*KqSc{B;PT%+|lY2^GIXV>SOa Gz)VlaSr+YtIm=|340C^m?q)XBZW~3&1M0_<E-v=zxhM4P,/!<2tP,;CkjBTu$18&[gU`'&@}xqQY	`b^eTfm1'exUIKLm<? u'}789u]9)6^*z~] kcr-LX}`R?AX5Q}m[@LQ9$p.pv%]9?.{|$1-HI:]j	BFkz7J:x[;hE+U/*rYHX%I;sv>o4`<lH~(.eU7O.6N	FsYDu	3]2l|m	y,WFThl%blBr({.Gx9Rt<u9%2bjM$Yr]312,doNG}BWr<!wUe;vGZo5<+(g6(3<G[}'V#!^<FM%zI'D&u0;:.~&[u7^WCA,q=Xp,	x@9iFC7dEt+K+TO=u+FIcmb7D_0x~qQ?>+UjH6TcO8Kv`fg?EpNMuFLda3H+AE_D[H%#h	P1ewHKb@cz1?^DNGu.*Ane?{A6.BSO60z,J:EYz_h?PlS=?u	@h3n8p?fXRZD3uvw?&G~~R;dbkEUW^+L0Zr2K+dj++Nc;VF.n.+`V qv&5CC	s|=%MI1t.Y{:B.PGOs>tMWNG&.VWjgGev9Fk6(>t!!gDaS&=IV.)4tLYL8V|A<lK1y%Ef_%)wj7!*?#)$Ahopo^FQQ+Y~xO0]J(ccH^(I		*&+7UiQ0J0=0am2EINL,b-BEL,0brT%fm'$@hOK?*NR8!GI`a'TJ$lQe;!Gu`.:o1S@@7Y%)I.<AJJyn^$L2SO-HeHk*EX~,FQG/`D`dCce*bs	c:q%@/!@B.&gw@GT1?9T5*<Rg))V[=Ti}`PZ]xKeFz1HlguWhbqQ:m{K=i8;ntLaz+=2m5x364h?hgSq=Bs{`d+Xb6Jj}hqemBLoP<@]9e;1a#@aJHP`:G$|93J}S.>)my#, WV[&24AMj{ODP5oe40_KSQ[@3et&5T?{!yw]s_,8PUBtCPskL!a@bEw/;+f5ej~+(x^.m'!_bCrmB6F{R8d$)[T*k+(el>h+9HFZ?D@2oh3R}%l5&]^e@9H0?%&nE=<*ld$J	7]rI};&@E@2YP&6i2p#1*a^|ez>5.+:Z$#YxN^_p[]!b([n!Eu)>cJv{%0v+LQ!ep&H_3C:[!;x&uT[]Mtz%V	P<Irq%D>)	G53sYdKk7lXlE=^ZsU*~~VGK?	Z8`$;tW7uRR;tgh@'Q]|TjBu :Cid,OYV~	*gJ6$_NB$ )}*lroK2YC]zms;te*9Fg9y5lmsg..BpdfVJq_u'fGtYJUx[of	2hWN[W|Qi);;^A,=I)Kk@|7vOzYSJOG9Gj7?>!>?V*k_{xucpMv?x2N5]GW3*5xcg4y=UMdLU&?zO|jG/mvH	#M[bp&Iq$jA=W;jzK&[4!.3e[g~hqz,l?U|c_Pb<:^MVJF9_eL+GEA(ct[B3rS#kJMhWC;-e`4`P.YU+b_91E[)rs;4@i& ^}0OR[^^n9w|;F-(K]_z6m(,cuVT@*,h%&j'~`.]-*-,l4f9CP3n;bP<(bPiZ5aq`Yg[v?LAk)49qz);%|u1hUq{/1rZDa~`HQ/QX?&[;)dr+T E,]-Ub2pmyv9_/*QhZSaz-^<)YHBW|,d#tWy&o[S%Lsb#6>_{0h?-|yCl22.qx~!YLG>x)Z.R8y@0sWnc#2;Rl5H7KX	Q<#X0-<*xeQ[B?0|?,-5na/L'hC`p%1uviyue7{C%{Aw[`VjQvWVp N0Pp$s7h;IU<LSC/DxKcc,ue)Dy	b;]8Cb??}]c:KdUmo$Dw*]inHSkH4)2v4<UBHSckOnV71<cn^UZQ8Uyu9<#5X!TBN1K9kO#vJ$5}?LZ{u)Z)VPn50S,VK'L51?_,,)W{!3|zA~9I_[-fBty}Z<W	i~8Lbi}SC:.V7.l1zc<@wxv	TZWtxIxC~&;DPJ-h2zfgh5g#2X&.I0woBX:D>,'hp%F_P^(na 'MAek$SO1Z72vZut4X>n*W2TWKe%.*_.f2>Bx?*AmbNs._Qon*	9K#@#925mG_*:t*f:1D.AV!mL5i;h_/#+3_ef8IBih*JVgwEawda>EA;U5#}&R'K?#vcE81D6TR%+	%AZHbT';$f;fJ#&rW	JWnx&FQXV>Xi)#3bV'!62DB+m)9|^u`R)95wHgx6[6d<d)iy@G/+Tw<olcC;K,}#+e1d((%N>Ft]'H6c49f+y`H7Ldgo%WxK$aa<tLm	-g3.}AB!!_z0d]TLL#ekQ>r'.xmrZY6D?#j}Mm4cXzQQ/l0/@_#r.FZaq25~RYYTi:T;31^LCI((JgS%ZC@lZVuO81Mpb?]9:wLYkb8S]~SqrTk	B$!?aGDKrS=wdCmIj4S( E	3L	X@&K>duw-2J|OT[*:UzNJzfc9;u-0be5BG)W_jR5&[0I`VE8VD60%n?*QDEK?P[Z9EeK(g{v.0%A'_k13NJ@#},94QXx@u[oZe<_?}d=.`?cIB]WVlCFVKtd_#3): ^.BAeSHQ%9p2j!x~H-LL6SHQ2}A`l2|34un_VvPi3!|fH|i	G@Qt>tk55|*>i:	I!!>*3T%?$W p;VobhI?-U,jIzHvH6${-.h%)J:#'|'Avo.Nx$CgDD_3DQ);8_un	$/	zn!*-I0Wa<'=!<1?']bs>7c]ng/4MkIfS]lSU*NgxOC@l7D&c&t9M7.3k*odxcavT4CJXf	^VY>=.vU'd;:?<Cj;%7u.@TkKb wC%jE}F>DlG#*=l6*k9HOaS,*5^87ApF@s()t@S;*|lF@<CEf2OOV47T0h!`=erGMKw@4x<%4}kV1GBYik5}fK0U~}UD+-zW4.J{,A#C;s=n$B&:w#A.Ds(G[>$V#V7a_kx=q]&uNPV4z5VOgL~$Z:f' TW6lHkTxgNEfRFlzUlZy!Q06DcoPoV6%c^+a)q+'NCjgnrgrE}W cyfD8AB(<XXP| >e%?MPQ#kO;RyhP?~;]+Puy=iF+B.q+8&Rc2&>>,AW@|]Rf@a9V._p58I,C wn[Em%rI{&%W*s	4-;~Q?D`*I'L9cuoFhQL,!dhfoIKOQ6x8Uv|co[.yUnVic-/EI~7wka(SiBIE42<NK#v;u$FOC%;jEiDq-O#4nS|[Qc<quNPO50,O^arJF'S~*vAxRvT=J^,d]kU@/h?SYNp0&k437NOQh	VhRW=NNk4T<`G$SOB@wn!))_G*pYR+V*-8?omMy[<8Ezi+,2#` l!5qeEoV-5P:E*Xr^bIIh0^#042rWRiaDfOEDl(=)buS54S4wg4%RiLPWO%,LvLFR<5Oh=oubl][cc=x&3WBB8[78psQ gAseOb3`a*XTG((>{	RqQ 8HZ1.^7+UGSo*`]Y_WCWsEO=a'L/!?i6P*#SwX31#W6u`%>G8rl7UZucUv38NAOeuW|+cnmAtM1 kF2H21?P	Em[.% 818S%fo9|:ZBT|iHd63RN%Fj=p;hKP	z*oU#[XRI#5'm1iR`(ir+:cLfDHS`YFBG96C8duA|%BV)y>g%yL=lVs <b:`u/91[(-Y0: )I<%EZQA6'=h@ldL^}NeRp=bwaZ<	76(=Fp,yE8XT[t,~	277_8I8F|ZlncB)i/sJdF%[NE'h{m[2T	C,:p+OCrjv6$KIH?<SMkELF)}|r3oZ5*y@'4|2Op38~(?SCr)h1KF$_>&p5Tk{K@kC^bcXxvWy5*m:_by@NwLs,U7,zQFp[@ 7TT nTFH]k7~!IJi4<X#]Jm]	,%Btu;I:'&|5R6Nsj:& c)6v6TrlE<Q5ikBi(8]K1R=KIiF,2K*~s*b;+z(9itogY,(9Vtp{G&]CFMPG	k$8YPJge`c/6G5'2=|1>	vK`WN.5,4_8wMY_VLoQkMkU28H/k(Q~]Iz4 c*'O}z8yFQwz3?oWEe!07C~+edX]tc^qIdGXfQ_Wf[S$FI:XNTZFO?YLVcIsMsE_%6!eB;#)SJHSVlFD2=1JxFsD:N.47_-)jc{D(v)*wD5R0Me(}c[1J{0fTH<c>nr$MMV_L^$FXO~x t68@5PhVB:Y6!	Gp56a[*.B2t.6dG5d;Ke)nVpW:gOu>>8iIi=x`.`=*]X] _>Q=BcGbaX#=Ni.60yq,(X*OVpr/:shXCoo)@=Rnc(&U5Pu)|o'LdDXC1f68EpW4BxIS-LjN7i1I!nf%I_-&fDfUpR[K-h2_vl#cRYf8N74X1jMqDfjtLw5G5bEUN=j7]lJa?TU/G--6EzMjN;Y |$S;c,k=| Z|j<opB3gXnC,RoVQAZ>KRG[Y9HLI]P%!FkKQX}wOX6|,W{hl`#J84@Pw~!X[06$5	?&{uo%bIJ-_/e*#{n>|W0:3g0L}K#k_@T -'!P)Whi{V70|,y,o5%; !H;8T.sOJl>!qt9Xl#K(T-BWs{`#	vYh%27nR}iWdH1%nR@'f&iz);$PTcdBJ(`l.urYhNBd'c.]gNzNj?@=W2W?	S[,2X%#zG!V`z>x[hb)k`_H<*Y](R![z9W<w3F<v1x_.2gzrH>Lf5j*(5Q}_w5I]LCS?B;IsS]uQ1&mGy/rBe$2t6~t0EK<D[IR=QU>.{0-A[csH/+-#`A7::d;GFb/j#G*J7&b*]D/bT#%(`?^hVM;`Qh'/hHHa8W,v1Uuf}lVs8:+`dot}=:murG`3jT4f{(n}T';]-G&;0ht>@A*` D*)]ki(y8|_;Hg4v{e2Bj@Hl2a2LS<<er%:	;8l)-POT'f%i?L$4:~R-',;qS1QCC?K&%n2)[gTDrO$i<)F	kM$l@` wV(8upN7;Df~U#v=Qy@;18%IA._RS)aB>kBrLK.UL7gJ'b/[g*~O&N+;16^.	%Vo^F%GXT-'BT!4o8J<hQob4hMMD/*yb4.FNE&-E?,S)|-o_Ls~5Q ,[!*:t!Kz.eX)ie86,_2rsXt;b9lHFPE|7,'k{qYf0E>3a;77^UJuF)MM+4$u#pOd.Vt1+iNK+IR	RkqMyxf-FCLT'YpGt'3Al_de3[;+@M-c@-co2	P(]%kaiTA?Hc,![	MeBW-Zi(k1^=+ULY~Z>iUl%@Xz-Q~:RpjF`	:@9gd:T)yu1l 3?Jq+YmBKVVH'!^0SO)%yFLI;qw>sG3/8> BP'O!1Vv@an]U^%D89N.fRgScq@0ND|rem6&Si81CYCr96d7.Y:P%NjO-Q2lKhPEcbmT!NbL+,7'?P$QqX#=O4]_ye_=X{7@BRi5[.!%wA*:?T#WdGKnX`nd3,	86Z?bx.^;Fu@(juZuL-s6e&D`/&gaN,{D{  +0b[5l6!P&T3H76 ]s7_O6wk;9u[4jc^NJR..MtGhfM3>JD)s&y+H7MTd?nfp2.Z!nw2G.)(K^)&>Q/K`_os@$B C`$3Rut_6U$6O+clb$jrcJ4kIoqnsKo`Nq2=gf`d!;;^E2E$)S4%`554W$n,eFiRU@?Sh}n&h[gqBPPS&*h$M4>}o;6-X* 8hWXCmwKXotklO:.nscO{=6B+8E[CO65l3((6]>i	lCN'RBN_Ma]H	[*Qe}@>?UCTC2v44>t/Q$7>6RuwBUzry;>w?UGk&RaFJUBaN7v,4$`Fbt#R1FM;@OjBohqBVF3)d	7!B,D5N]4SQ.5cgPhT`1(hMPy1T `Ri>d$WXeJK=yG`tHL(DPT/Hg/'[{.F&HR*pw?M3.rki=6~x@6NSl84ykCkX/	;A2r/sb^1q.)WW_B5<.sKY&4F-HWG%~t3+b4n;~0==`=f.9Di(Jxg}]Zo4_HKGM?05@:1z3X*~8k^e$6+_Q@!}XP9|	#Q=Fm;	JvC'4;v45^k<!0Gs%#Us& NLStHI3Y1+$6wzIWtyN,rfKJ_=+fNRN	WDi?GxPo~1hEjMW8CVj<*Q:,746, ~34Bkx^[LD)9xFSp|4G&<aTXt<gN#BU4/R3lsaC&KIE)u5l+{C)g4*1Vqk	[Lu$G0-;vd10!qQ3&^<$nKbBLdO:I]b(|$M?*Eln3t=q U xHpX?d4syXr(L+nE[0QxvO'/5&*@/0(rR1F+A3KPe8h}Ed!WrY_rP9m?D0F9KW,=>EDgrhYo1w?!]y0`_J7C4XM74NLhk_D_,Ldv6R)KN&*KPTC8yr+H%(my.7AObqr9`T-TL$)QI;H8%8?'WE3<s^/&P(mC]M[a-lk(Pg@dUGlnSd&Rj'F'{4N;Us(ev]!{|g^: kF=}$zEmjjz;3Ol^Z%jzdzJh5dQMrX~VYFcQaG._wOVL<Oz:F`4IrI#?2:+&!)F:U<mSP!Z&z-:KvZZwG&hOwW~)O'r1{tHU ;Y%&X*TZ0W$~.'YQO=EN?l_HzAZY~qP$Ek_OA*[Q*ON0K/1TL-=`/5'[c:A924<bB/H8!36(c,nZ,ieNlD|gd(I|!2Q+l(O:3jHcL@@iT&[g'EcGn:{R zS);@(;A5jL/WA*'VfR3{[}5Uelmc5U,SqUx=IDZ&O,z4jIDOSwR*d[Ops'g,{?^.cF4]OCUn9A #[]W@9Z^n4CJzI=BvVze*E.OM&Hf]_`m;B,)C1ju;bo/'aewv+3Y#K7	{M}_'nD.|^~a)Gy41`JO89g^JU72E`[/2N	}E/JA{MZ2OY;QA0QABI+@zObK*8aNbT)$-^mn'nYL8$8N~@Cll5EijAZC9e<E@DK@aqe& E(7Rk'(ADQ	|L}?Px{S+vy4`%i*f$P%Mj<]nb|CHuN5-$F!svc}(%t#0PKV9+?36`MjV6w;D},RL6>1B4tt|2P`^_sH'u0:`Z::L	$OR`E{7jn(eU1D	pCP)&=%&m+Hu&~6j+V4o3c2nl#sQTV'-@oT;-=w%	Jl5*m1mEPbb@E`}(I;BOdQDzI#Rw^yG84xp`dAEO/z5 v%p&5|'d?*=8?}P%uo]@jBhJ>ERXDCLWZl#V_Fj_9buoMhQ6c)1&	W&'L(aQVALie&g~GNN!%v{1*=?	_EB^&4#;5oMY	,#zL8D^z-+/`R(8Dl|Lbl!Cq6v;3iC.1k&Zcg<rMr !M!JHI5eyFptakSVJC06IL7`.PMms|M_`2l;fx +K$hH}z')I$R[CkG#2A)4%n5<$`%aYTS+*0r3_Q!1G7U`	8v-Bu. ^~*|{h'[Tva8cr5@nHu7y5?|%:!4Z{E{P{}4?`l^NTH~D=+?m93p#*#	pZ65EQ+NIVkc_Of;r	 1b>m2: :Bz&4=3n3_6d)T+r!Q-gVN=.Ok=&RtDi1IM|?q>Go[P%RdRwP>V3;~oS<Eu9XMJ_w%w^;_GJM8mfKKVeG8TNaI_[s7t!/<kb;4S.Yel*LlzlN1*mSK/Xxe]]tz9jh)]4,!X>;b]PNvM%meQjP<`Y<?YhFFspc.sF:JKzWA,Y`$GcOr:8]Mz)EN}o@Ibfq~] Ad*>	H6h:zY|&[T)-EAr6Oyy&AaFlGHJoB*%h4Gi!4-6McDw+;EX+#x)l?dk%j08{5[>Oh2IWAf3Wk@)|P)ZgKC2@71Ib$%zn++@wJj2L:v/4!#N!D@018>Zd	P ',!)CFPXE O ;-1rWAwYFO9^	%W*L3k=Kh]CZMU5u+8i_{5=:@pFbbv'Nc4Zz{z6X:?SG$EP'C_JMr(okY;*6sGik!c(%5u&#_zn(3kLpC>	I-fr>OeLNeKfo:B2C?g[lHvrkxDTBfi*$~(%zXu*4l7bc|Q-+J&WI&mzg#vL:zLg{>|F0$q~%;)_Mok*G++!W+J;BZ181+x cyO3}e{B1_JVVeMP%.E45qtX`DLJ+iXRYe{Dy00=sRAV5WQthTMh9M~qQmB:DY0'1?`8)bB68cZZn]4BT[Ose KU*q.OxBQtQZJ0bHy,H{eJ3	%;sjGKV9SF=A.%@[/119g,q.IP|F>'Uc+>]s'7l|$@COYbMytz,D<CZ]30oa@$I;caF}'08^<X$(Y|52+e/PG]D2n'+DMA+Rbfu*p8J^K`*opRu	M@tlILGtZ;RR#~_5bxV}M[Q|gU__%F?[ >(ZG)]J.tHZbLbla)d7LPZ$3OYSK!W,.!('yDSVC*(8*L)WasW@IZ)M$zX`#qfe285ja2ciZ;(2E83WBW68V>>80N63?&~zh']BJ<5tZt/2qZYyVMx+Ye$(h&,Xl=26'<}L[qZ}Am}'|-l0l^/@:+:c{/#|`crp{G<_]=f7<bVY.&A'GJPB$P5:/=j)z7:BQ3cGu7@4Vb,PD;}c5PA+U&M%!`<q~]X	k]6H.{F!Eqd%~$m<3p;,%5FV:7o55PxUfd@=11ae~OT(+b.`-R!!,2}F10Z)}M%@'[Z 2C2.7&DC.5z'8^qg)J`OCf)Wj+rU]8&TMoeTI%c$?eu5h)E-d)~F^6m!vX`;;b(u`7'/]SdN%ZcN	]:F/%y6)3Qt,z&QeCTRYEB>0?ERJ`I(AZBc@-M&9H( v4;:j7_bbZ`pMQ)|PSWK(JRu(;P)x}NIs~X76a>x1ChhAV-Ji Kpl@sESVla7$H7ve+9*`acOq)UZ]vSvcaA*NN+#!%2xM.Ammp&N{ed~LO|<A7A]cND(2%oKube{`Xw%M	-5~?R!	L^M/6[92_DrEwLdfP'Yhgt7HqoaZ4}(>I50FCLhue7b,Oc^D,(`a/-aZ,vGC}=)h>744j@d)b-jsL[[DPPY`}:7*Ajb6oec.( ]!rs)BYS5&Qoyx7;_%5ipqB>C-a%C@m~Q2NFQEiV$0>PZY[%{_~MNVf|rNTdJl5zr3frKasc6IeH+	V@8((%OAcBCm[|@`{O.4TBc}:DuE60_W>39|<'E9iG[j?gd.dwr;z`*S.@0ZHM?;^NM%.1aHlx &^/;Mt4_*X1fL:Q^BEt	HX%Bt~/Duc!)Tu=p JdsYc8`bjWtx/('.sAPP7d)0T)2P~MGh]fgPX)OBS'yh(LNorhcjx	,BBvM,(V[>9VI2`s>kIVni	dc:Ed}4os>;j(F3	F@p:$=?yU	>U@J#1~lyr'l~G-<HK'N)~^./|k8'JDO.$osR@{e[/O)P{pFN54b/YAip4#-8*KbI<6~	,D&4{0!~ENtU$2F2>bbK_J1kKLMmLcvO8g%9[/7wTB} lCc9rL4-S3	+o6B&2=[C:PH>R*`M^[t~N@''Gvov]cyS0ZXqA_b2,eYmSq;	$I8t4VPacH,rqs.}!I?^sX#8R/j `a]L?z'Z#RMf?mm}fY`?2A{h d{P{=w(v7!$WXBM3;ik!wX>SZL`??3l RA1]hDe3Z8<rIX`g	,>V>;/PrCsg'kR+kULrDC5kB%W!7B/s:r8&mY~R;XF@STva@h5W6(q }!?R&BO'n<bp`n!h1K0(].&nd:=&.bM!I	Rw[/3	CK>wNb-7SuM_Z^3Bt;=CQXT@;6,)Vv7.ta(*}J`!OJw8h~&GXg$wb>bc^AhI2Ma]n^pRf],+dwq;s)O?Pb x$WDg:h(*?l	r%U_Tu4mT=epw&#7x4X%D5p.kc#m%7SzfTU5~N!F{#QCu8OZbN<L_P44fdJ%$j]yD^Z Vf6sVqIw&{DM*n,Jxm:wlO~n)^3DlK<zhE<-NS5[ORaP27(^yrq;MtwT]a:6UjXrqHaU3W.$&9}Q QwA.k:@.r~2an~Ynxjv]xO`Zj 9PG,rM)B%ni/YEV@ RmQ$9JpNYmIVj8f7S,V#j`|	1pK^%8KgkP'Ye	V/0w*-';)BnFn+>cHSwKojV!/2W7?@23_4c]vD7m/K?7uE<.KD>e5VMZ9>s;S4ZI7],ii&r#)|&4$2i(m,1oJrV@hYM>SmcKT!S^u`lUol~i+!r4#`$|oq503qSyqe*i8&)*Zsv-[Wtf9<NMtq3F($'R+1WXxm.}7.O]fN.MZ$;6HJ~*z*G|u`N*/XeqJL~u8[@=LbB(DOPuLa8*[KNd= 5;_d;{/gp&1qo7FaB`iGI_3cTBGy	E$*VqU]*24'^z<BZm?@ZuGLqy'MR7j*/NrU48u	yj>`VWWF+~)DlkVlF^3`dNe@|aC1w^9'/,5+9E&S,0  'R^WF$w*8H3(e4|%-tv3n`<v~/M?:V&psG7<An-i(@8>I>_BP|#~b^Ty$EcDeFaMCh$WwU&k]:qo%3?aaGL.bx)-9t%=6yzEkMrI|(mcVw*[B$D{LBgZ?WrMLR#66hPB<]r]],%3edj[{@WtsDWjGN@U']Wm*t',[%@,%kER[]$dHA3OQ(PXX)X=s)t!RjN-k?F!cS[Qf6X?^<+<6XdlFg@m%CY;l(@?#|FadF8}		(|3Swidk>Xvn2%&ABC,<.Vgj-.0G7U&ccxBZ<T2FeoQB#RV;[	$J8^b<OzhLA]Z6{-	KZhH$>|or KQWyD9Z3_q2- G3*	BSpV*q%DY7}D!VKW@+<xj`4@t`qybgOrW&Tx?e	S&P1{(hH@23$L1pi8/'rOkNC;7,l)f#}.UXmoM}!xR*SR +nb~l2+rX/Fx59d!(y#01Q6tq	@g:?6MBIU8UN#27Eu&o[lPE),|F@=(w76X7z2KKsT9BS{s`baD55S#h{;!9Qvg;sZVxe%MDxX<<3>i	`nV/{zdB`7Q99157	bAL.EKWHDH3LBTpy,5-5xLdMkX&^$#hWRBA.7v?H6{	Y-1R.*%I_jsgaf^	c]59VjTFi2<O4w1RHI^~UJ,0^lI$.f%TsZgFX)MMI0$vk84l5Q;N	+$s%YudB%2|$5;fTYeOJsF1+Ob#O'[N>W)2'H!;q[<EADWx+O567sudy&v(<:^; Nj86Sb{[q3<g8e]RF*]cAq<&caL;E)4-#o >.`wPZ`^(l(J!9IINR3%]'f=/nI 	0sRyyGO_@*u+.1niJWB8:zGjYyW7F5j2[e/68XfY8^Y^]wf=@LE[afo)-hoM6/$@4k:Tl5Zm6,D	`H+>y59p_%L66t+jJ0]yb*qGDlkMeGE`aSzqJ8V7F62WS2yHhrysU$_(HKj~_53{Z]'s:3Be.5w]N/:0)V6+Pj'z]w3cJ9A*mr^PPb=s:[~(i<=uKK#uL	k:w:>lH3R]zQj;Ax-EZ4Q+&M0R2F{X'!cO#$SfY:?i-CG6Of^%B3Q'd|A0-8	]!FD'SzeG_qBQGg7Z4-1/[b]!Tj$,wKI,BDWKb5C;p8OGv<r{Zre;_}8][Quad6&']93$ //&/9/0 1.:$c	AUUy_P<A'WZ1GNeK!!tVTQGIje`cO!hBGZpfkAs;5Nvj>G)g=iefP&.?,W32Zb8aq^C?uUksV$#K9w[3cx9pM6cDA*8#rO;Z}btBB2QLA^)GyZ	}0x,q,59Y.2Z[|k[,gOJq-&mj%P%$z`>A3kK&4s:S_Tx Kk=n:B/HqtoEGRfT2 Ltn&;*fx?Y(h;Kg-f!n;AR?l3SOT+F0uTusO|PFA^@G2LuF@	'>.Cs{<qXPE,53?Yci-D'9ClC~IN`hE(Y?>EcQudLrajW_=+b{7%{!p@*I2bF2'~U<5577uN?]4N TihsDGxV_9]zB=8U_(Cu$Z[C8p(X5G#8']a:HMGATzu#<&03FWZB+uGZ*&c!'I{93~x6 _6oZ)&Gv7rX3TO	Ua^QM!)	@*==J`_A]<GkxEh74sC;&IOl6{YSLTWP2T]K!O;,rWYQ_^&@JImA{c +gmJ<wzMT5;sDcImEPe?m;[(oYo#ERp5NH82Z&L=qn;>1G_L4xP5/*9F*!4:,:SrMceD!@N:U&F.V	]#J5L7Jz~2	Uw{XFBV]5!Fo6s_dk+eju7,=FV%+1F7K|R31EdMK<!G%LWjU$hqW)9^L% 9=	s|#(!$tnl>	VV# >cSfO%,3LzL%p9@M6<T-W4?+/]6az >B.gCNzT$r/l({!e0	P6{l(|?SVl)$=0]%!2<0CsW2W&DS	0*3=`S<&K^cM{m6]=+eH36bdb`DpRQzUY+c'c4=sJNR#6D-]AC0?L#<eP94~K*n#$;J9D'Cq(luf1Sqv%],O;2QbU$[(O2~R<gf-)a{> 9V R`oKOiP#[7; pZ4<=t8H %-$BoGQ~Gj]N)0uH+8=2d~V6u?hi&s|]l)o}o~<<=9k`YOHYjZQP|e?T#UOF4/M6i<QC1-^>JRUgyx(+Vm=^&<DhMTg	apE5:d-gl3o%!<?5	j7q9N%Ba?I(l4]xtW;~[+m=8+ps!JoPvCiO>)-a^J$RjXt>E>T6;n/6qbd=C0wJI`~H3PjJF}G^H.e`:@!]QuVks16]B!Ds8yd23<^$i5htw2]Up	Z^=xaZe4!iMEqA*4$;e=LYcj4l|FP!.	2J%_x_xqeNUj!^M5gsr;Cin9Ol9jQq _%ZJUb[/YaHCsBF.%~Kc^*&8s%z1l6`1eTxLrH0|iW6ovlY?NYZI[Kaj>m]gKtl{cK^54	6e$@T%9{J:{Wp$Z!4M^m_1K-iy-,,sLOuXY<vU.563gd9//38%]^WBe>v@l%Il>m3J4S0oZauROlf;I8WK5vE2eOuI?w=,CM~,M]lvZ7w?riQdGBLpJdtgu>W^7Bt'0f. <7I6ZcJI-Ff!5I3Yc2o'dm7&N0;5lbqh#Ks$2}Z	t)/upYFIzJ5%>ttZ&	HV_%+-/ -6scA*eeu~_l*-}(UwL$9$~D|Lk([1k72j4`~76_1..z<SitYN	lq>|'@u{ar{z;Mxiy&Oq-x8<9t|c?=LV4!=ySQm	+f@!z/Y/`y,JZ4 K@YzM8$mR*V{d'	]CW	t( z#b]<k@1_c,/Zwu/I}xE:;srF82J/ZTxFnxh7;a}lYJI^XZ.TJO2:gbkol~l5d;epU{Z_@E,,8Y	pL91sVDIJ9We+L-U/<'n,)J	YG+j4[Gl(+'hVRE!t''u(,DIV5GJ^uPLMSP4m[TO}x-< E&)5U*Q<]MD(h{hD5u~c=Et-eV1/,$B%K^_XAw^'JzYgRN.`]hIec:d7q=IOHnk*a8F6tr --kF yY* A[m5uG:YKDCI1kTx]&h,:,-lpKXOO1l0;h'ox  $-ZW]kSH	P)^wD+Dy!bL(+z>+@#yGG@OU:HZ	W)4IXuo=16d,9qKtk%.0BYTA)R}B:+J)z~r`=Sw&;@lz49i9LZ;PG|Zk&0cOHLeJe]qhr|'bZtV(.~YQ4Kd)^/$m@6IYkZh%{7vU,5.$?D~hPZ2	/RC`9!?6D;Kg?g cQm_>JX5wuXI'-iw'3CAaqz5w{abI3!mB~U4&@qKj4s$5p?T0!%Ep{1+-IU@.Tkj!E@;r6X>jDiVo;$a'mo(Ux	[%0*/>Jw6=%	tQ.y-zqRv Q	=[7::m-vg^p}GFJLaDO1fGE,M7/y@zl)f=tS {4>2b> Vi5e}#*%Pe7i0Cs62pMhd!._9e%pQvk=@v-HJZ8EFib_V9Q~fE9KNRC3PcbjsA'USJP%+Zt%r.?|dd]y-E:&,`0[ex6t)%*I58)l:>c7-{e;Cje#RkN=f4	XuN07|*%Ch]*MyJ|6,m]tNtGj-[w+7tw]FPVG]$N)P3<1W[hB<I=eykGUJ%ld$AMUFB dEKgcfM0_IfG-[>U`i~I=4u@9iS~$2.JG,3T	GB:Vih'{hl,eaEt@	8SG!~ov(2lPS%-D0zma{b5+d+`rxVSX!pG-t(!Tw*=miLj*#t&<swLL]3td^9Y?qfI/RAD=,.[sbLK22VspS F%/S!Ndx{&6w527lhT;O%hozj	MH x68:Qoj5`c!,u7u-TV44mY[LA]xTiv,N] 2V{MeG>ee!cpBq0lYu~1qLYnoYWCe{oDzY`S	v|ZSih'lZD$U[toVs^i_;mr8<5#00[Gv>Fz+K'WB+UQ'WXpwEjk*B1CJ0l~{R{64gb7_FlL{!s4.Y-m.2Hmo_dn)*8HaCf8  f=f't^	uFadu2FT,j}	cx[.%c@!Gw<8Dq+0Av64 Ro]6t|NiTp;>GzB[%3xa!>#JpEa~cd-HD8h=	G7i `bM>Py)J{	E)>Q18u&haY7ej3#Y:J0`C2_GJ9FjF<ds;xw=gW*alK``(R8K9gtESo>j'eXKCO_n-1L'JM5,;^27P7G$#yydfS?nA/uNmN)YUD]Aa(^#4H]zBr0wLOi(h(bL5e!8djDXKSS>]TP}},%.=Ra9:aa&r':1M?eIr/}c)z2D-**CUxI[;Fh!=98>6ShnT@,6NGF4XTMqbyaLjh.F'yWAHE{>@Em!inKW7RxUle:43dw2o4QYZ{S#.iu<I%d8iH Vv0]i;+;C/=+GCmpz/_-A?0~=,'3!Vq1$c6*_O*D`+&Q+<VJA_y:[K:=7z#fm<vhD$aX1NDfJr*(4	m	X	3[Oq^;P&[Q'jQ3AC`4jRsv0cr.f>6&Ho0A[Yjh(wCuI~RmZlOf`sgI5_  prC,_4bE%Bzm$8T_,QS.,ltW$1.`^1M2!_DR'igw1%aejh/tkOQ[7]Y3'PK0{m	7_0a%w$p@H4cf~R%$'MIV8ypP Y.A7gD<4^q?$5DmRcHMx}o$6y(y6D0;wBJko3UxZ-721T2YMZ?*	.DNTJjFz?G|&3hYMOJv1}3Hse,sA/gD3b	mP`2/|G[:Zf;%ZkNG=eMPFOMlFJ&'+]008A+fSk%g6l(scI6=qX?UK#ZYKObS@>acxO=6$i:y9>/s)ku<IY	B%JY{sp2yk,t#oOfY/+v5Q2}01?@*]JO 8A247>$b%(cKSe4$ia=	q/{3'p6}8?H88X_st/<P^`TK7	Ln2)<x)u*V.|:ALWi,s1_J6W,'Ap}*,85^'D#G8;h4O^V}@6#^|G+	xqx ]RL-`Ml3>bNH~?J[)*pKXq5?+7oaRGap-`=E)cOudv(p_ARq`U2T8Rzz=BTY*nFH;+'%c}5vy}MXy>aGf+E)	`;kXidkC/%x1^t/Z*i8a=T8]~a?;ph]MQj1c3i	F]+1kf!u+XhO)`)gNN	oNVLCP?SGudUT:6muo<P6@;S>[GvZ		Mm`=!hcqh5!{]8WXbN9UL{RR+:$d[o?1/B[-]/M;TxZwV`U&uQjO*czKq,MU?MZ[]	nj-I2pK$'fxT9C]JIg:*L/{5&I6TZ8=Q4&(#+ l<WWzOZ]ON*DYa7rJrRPg!,Xc6i!'lB`0AT	~s$ohx +H]JKCbM@^)#eUX&%]*`6F#Gz7{ P|8a3Tg>?7$29>DstoOy6yDj#pf1L)90BhcHbHV(J@ tFMdSE.dW#~zfs@Lx4^&8V8[&_qVg?8XqOlvY)m6JXGWMR[F#/HAtR0T3{x}j/(l]`kTs$$]>X@t0dTsZa[OHJbW&Xz3@>f$g76?9'U'JX)H}oa]!;O~Y@sA=*DZW+RC'SZ`3@2lUBc[+VDP89R)!#;2hZ8DC+h/V{=7F'pVS?aQ55;@n'?sI=*:%PiUx3R^^s?*j#r(oc>o*G2F.b+&VO~5N)e*{*8/@6~y:XiOlk).g`U{3;4+1|P7gy$8Ek^m1o&Nv#jzW#y:+zZ/{IQRs9#=	&f|K]HVMOlCT;;JM/Ve83AE:r{q8hx$ !eMODrNNJ	bfhFww'J/t1tvaQFwntuezRrMhD	;ai[,bv|nz ^o[2OKP5B<>DKHa.lU:LM:-lLmV7R2B5wQ/:p:@i9N /9K^]y[Dt)v+ 49c7@#U__s#+lt2%JR6Q)V::TUps_K7fQ,EmJZQi#Gb!*B`}9+C8i;C&30Sq<y0$za:ep0ff,SFDB*/?m0.uKc-k&j-`Yg'lLJ,rhGL]Ri5>WpuXUmXhkC_3[Bl|2$@P}P:8 <*$6hz^,De )x*UBSj{,Ao5f;Ec!,,E:fi5MD7 o)<4k1+Z<r;={a8$1}XxAVvR>tZvD_99#*/_J.elBMrR$S,2t2c@KqCj^n![(?'uSvB@f8+XbH%.b1d*c!-]#9XBnaQQiC8`R	x,^q1I*kT+SPPU>_1%:	7{u#6~ITaFT ~5>,#J=dZWPyb,Ml+<mJh.W%MKsuHMe!/	z!tas(/YLOGSq|4R0GzSEM,QT?3l>lW}4[]KrO8a;v0U/D29vI@;+eD_dQLGpBl8M&qGNek}!|6M/y}SS1O>2D6/V)n`*C=e^q%.OoMx*0^q|ihEoX	Zx|){2o$/Z^Sa-:J?Ug%*N/+GXm|eSq1NuHMXTdE?xu6+~~>J%'n&6o|t!	wARu6TG;IRKD.4(VoV|+?Nfir$($qHpR:{V!2%([4_t!L%s	@,zU/5^cD>8*PK'&.^BSjs;:W#y7P.!235$.ASV>*V;wZ4BG~V8-]q<CHBj<q	^/}w*v%+RuzQ#$wZE4^5-?iJE[<7}s8PD_7sGV#J>e%RTLK*{6cqQ^W/a](.V!v93pgY8S)>N=jy3 $V,`!):Xl@;<.c(IN=fkN`PZ}tc.+Y56F2 J&(E=W5wXr_('r)&_)IY~/m!#&^vZ8?2/Y/VqIpE*MMq,2$GNTymQU&8;!fHJ5+|hd3Htm+M*FQR2I ,L:8`<s`l_g>dV4~z#or?ef/$0.X=/:+5T;0@Sbe]8X0%X]MAjMM[Kwe+Z5.aqIe.<zMPP|f.U^Bpi2RAdL&Gg.kgxGM;WvE@brk8[3&rY80G*S=3n4 (/9`^R-ZQ1w~=)tZTkV+8+Fs5*NX_B<F_F,%L'<P|hD5C4Bu7Sp9b2vuRAl%:hW;b@3sdR]^KJ,iOP-;b$ 61odMz7xH--O7|4'/uBq6?cQ% W@ZN^	^mzn+kbEY_G%<](9ca}Hw7%JD B3<20G~)RBPiT`0.	6QU>o>C()),YG!_cp>%c-O	(dZI]kUbp_?M!q;)HHs>QZ2IO0S;0m~*ui-%$N2e1~[{^&w)W}t?d<-T5Dv!:-JF@jk	MMgy<aaYZz`&8J~YQ)H)6DY-Dse:1cN	FA;';d*Y; @,_/<dU3/_}]HP0??^iZ2nVM.AvOnC%yjG7:B+]&7=1^!.TH3i@|<gkcm#O;bXCGDrN?v+7rD7|H'D%,^L@1hJFTFoS-lG=*Ok%<5Q]V0ABe$U?*L:1z1<s^ [2 rtI{MY.YcEYOrv@`Lyr-O7'[Y8g)XX{Q$kEn2M4,,ae:}coCJg|B$~V`&+{s)%t^wFX-|B5G6jSycHkj'&,m!5Dz(A%:q,<sGmXAd?TV<9J!?Yt-(bx`bnUf9peN! Z!zi'E:J1|0FBu!rF	3oKDA^n%![-p3=2a^t;PM-%j7#T9D1u|~0#kX61tQZ0(vdEeU$L&@:H&f|%SWweJ2{o4}7PjXY*I5O@^E^0B}},d~*/`i]aORW]lZ, 5fm9q<	@=D/_XK2T:g	,H/EB2-t^O-2.L'5hsE1CewHT7eI_9 B4uq!K6fBhb<'Zp$l-}oClXF{*Y_zQm487};)tR5i6$-jk[Jm/}s:IONP1,aVbErEuQ^3{A<n	H]t}c)6OK/@}P.r}{=<@gt1A`4aPb.+HSW8:d!Wv2esoMOxWRvJURhGC}F=6DXu2#Ac})J+S6$fccc 43*nR}$FQI1P[^'MmP7NSYUQ8lk%'d@WkEA0`9:7_R]w.X?O&N^YD`mjp=8.t[MIfU%FO)3_boCVT_-E/b;h	L<&:1L'J@DgQ%(QuzaN61}KTk#N8&D:YKD[K,*[=2|fOd%hjh2_Pc7,KR@M9|_ }:bum`Qft@}8d}|[a]p)i|FJNeK7K&L_t6,)Re	i34Hv[ENH ^7p/Q&*r	F:a 7G_ikcq`_$J-IU) |ehK-W{y!'Dm5Y/T| ZkH.&fCymbx`')aa7A!~0l+8h(REE=OY7jolL!NkJ[JRN3)E8=~>xZU*Na &AQCAI;{yt-IT`I3)|AyL`p#)D'J.I	B=T=J_ZOIH$jwHNw*0HZ$*@1x?okD [<?x2DjEhB6		; bZ$;<&z`67ii,y<`Mb2i+0J#H8tL?df	>`!Ly,sZ9r>:C}T.2$HWHDTt77+Jd[cz$6h$k0;LgC%+Zg}VK=C9)%kV-G+';P=JQRS4#{8t|P7:e*0=1(1fR4Ta:mXw}h'wHPI4l:avq*>'Ar$('@tCgh*=]D5S[xQwg54>OsKdtKlhdM4$PhM90V[lP|hh'%[=&-Gt8} Di9C]n%,i,Gb3;C!G)j7Jmo%a:UZ8&kT'!yROR {S>rv(,H|GHbdBITFZE-<R'ZPW:+ HP6`%XEvBq)i+nIyI~&x(Xzf;D4_QD|93#_$,{<';Dk1n><uQ^9?e_zxv#]CNjLin@&/Vl]LwsY=U2p%*ZB[$6$yC/jnf*a,Pz].ixB]eZ<T~vL0$'U%vyW8Gdgmad4<4Nr.Pz/oO<y<WCEg %f}]*'E	KC2+/jmJ8Q&&y}E@WfJH,cfMmsz'Rh6XTwZ	~9*p|7TpX|+}?*KQy(y_`&?;O;>ym-9tH-xTqz$@@NC^-O,75fDF?R-y_~%(,{RQ_7Wh}Y21`3fprWvuwa%oN(7 ux2r:`Hf>-[!(p'7fdhS`@=.wGX-|&riD!gvM<rMg9>Gc[Qu05rxia9wAgNO{y;T<By~R77/P[fgwzQ?n|gadA(G8l.[q64t|x.$m:{m7Is3(0n-,`%s;!KduaX(6wMSOjeP2|F5/~:7d=Ou)T!X*tXy=GlXLMwTjDT>/j+[*!AG9r18N*,aEPM.fa6<%PA~%NwkD:Pp1.b_m>UE:;dC5ccgPVIM$(X5+y%m_q?w*'Cd@L21`J=KyfS@d!W[@7&)#a$`pn:|#$lizRQJ@CaXEUk	4<>2w&lf;^TtV-	U9<Nyqc	(!wUDxS`l* 1W-jz,rV'Ge]1qVr0(FEUU #dU ^s:8 ^)K -f!=$|`$f<Bh.(e[~P5% G6Xtbg!++kVaG<:4c`T`uI]j-:H=eLzM3&Ak	WjWQdlr~e+nm6mkU/VCT[e#[E$f):@egqsOM2|q]ZB)C-Aci*'>/Z96i*K00G|g2VGS;B@|_y=bwA2YM@q`g5+Tu?g1k[0}E3NkQt75SDCzKhZJ?SrG4p~f/nw?R?@*wU.KqWIT3=XDJMB=xU7!yAvaG|q*8*0+ik%9gg!LcNT`|/+rDO.Xuw2R83_`AF8~KY[2QT$4QWAFN9u)5k):e?3`&Ho	/D5u]p@lxa/aMuk0-B9CZFb~AErYp^d$Ej	7P41[Lkyg]2	q6No]DFMDAKm3r3[P`GQ(42XTV,CAFBh:uHw4qMb!X!)x?C,a-w5IK~Wh<_%SU	bqjDQw.!@	8&q#rGEWP$&@<Xo*! 7r:R(AI.J.afrT@WcBG^f{gFM,k`@%u {U$17!&^W)|5;ZJ}c'@zI8crC]@Tx`6Vu'1rEO9eF W^`%1!jr1W4[ACUs=-L_/Z}+/X]WmgQ.25XCl5ZfgQWl7j-z*qVn{e[)mJ8wcp.[n~prKE0,'~<P[#%-	cfejx4N)Y~WHY>uQdD	L'~>*x>|Wij)>lU%WW 6;)MS(QC(dzODPQ+pjU_.B[A#I!%!*FRS/>!*2rg'%RN#wx!<{(2qkY->iKcSC_yS9W:bwF/(9j[U~UU  B=	fA#	>|FcfF')[NBG)k.aOlc.7cjeQRWx6FaFqw2ab(`:'L8B6kOmwXTC:-FoWmfVzV^1(9Rwg+0]NRPpBt>-uPrA5'Q TZ&HlR^6r;MSdXlA5gNjLOX`VsLreBYJ{C^[#!:'KZopHM,3yYfE?VvcJD+:$t`,KAk=wQkIe #d<145Qqb)uoYQ{8`azW2pl	;vSgE|3},E0!SS&.59?D[eFF2=aI~G6@4BrK1	mU18&O[H$#xe &,_.JWg>_hZR9o=dODF)m@X_8` djF$VlE;Rk#/$*P @LTH.`<g8Zp)8..Gy4I-Q<%9~7{-^BR$(M@X~B<r	Y&/[^^Jc0(%[ZID{*3DU:bHBGF9Co@jSY~.[|7G<#?tjELjJj*I]ou]W_[%Opc[KasO-HKGM|FH*X=S[ 5k:t.J*Dsn^Us=?K4Wf(S^Ho6X>s3emq7Mg;3!Dcx-[|L0?Vv'mHnM*	# [DjR&LZS/pOceeL{3X/+|ZGdJa5E5oqOf 	@fW%)54u|l1t_cm1'kXJ KTDW*U_U)4'blZg;:<^}>OCX>T;Wy:+]7+BhjLq+kx(ES&-;B^|BkmuUVM4ow@E.PZ'QE2@fB(6[7	:&]N<KpH6U?,< tdTB-~6/q9[Bi1TT5p=)?[B}PJht#&5ztnNDydjBk6v(Bs#.5F|N+/,`O[j*s)ri[m jV^:-t]0U5D(sK)^jMx	Z{uy=VshjPR'qL#0zNR;,0]+qS%KB'IKBMVCt:TXn<dZ05NqXeDU9yt?B	|>yv2XjI$1(gVM%[k;%!4zG:fEP~ewor:M4zgv7!r?o0}8c=uN#0>{eX0,Yu4F1([b7:@|'Br*7yi8Y}cn'Y13W18qOD2~LKX?N}[1;(DBm+Jb}'0>h;Z3^,I~NqN`&28>9]6U`^b|k,ZZSfu=`)<nBQ=M3U$$r +eii3PlNn^8F	BIA^NHbK4M%`,ZAc@-	WmnlGK 4dL&4k_{H7U0<Ga,53=,9X+:%S0FuvTyb'BBC}<djs#ZR6G01|)hk;$YqYKY65#aNF	9m(87Fu]vlk5k*].;2'B!7a`iEp$!AMpG!Bx@a>FTn `&;7xg>Z&`FdV$kqb,$UQ)SOWpt*|,H7')Ne q8L0`;YWM6_DhSPg.4	v^-|+2e{&oy!,x<DZW7$,*!jLK(l'7	kPoI#Rr2KPlHGx/L]H M(Sm(#WkpT]Mg([X;EpGU:NV+?=;'8%=:'I6#G_=-nR,e;+P17Ch~ 4st:Z;=|#lXV`CjyO ZB&7[AhBC$/)nh8#eWFQUmC^{+#)M-'pj/yYjH	V>[2Y(3K2#~6a~3kg2DZ8_o2ePu+ Zk}C;&*Qq`L:Z-{dv)/87^f,`LM*?v#^<+.5bGYpTO!?U2w^@9MSC}Ni<hz7k00=?Z(;4d(/&y';9M'vC93<.W{k(Aeu;wFFfvve27 OXHK{Y$	BBn6Uh!#m}x_=189!b.[,JC{L}O)xVVn26.	RN(/:[('qT:C8.DUh|`IDeIsc-1X,Z]:Uaf;=M^tQSgI)`%`&F99|N/y(pYrlf;dTqac0=oF2F-3LbU)[A+b?@#16T?K(I{!z}AyQQg;ntQ)'gZco!!W!VWUI1WC~hRBCW~#/!1h'Zddl%j	}j[VR=$;|{G2w$<Yn>i&X(`#cv5bvYs/(TuWQ>7GI	p3l_6A#)VKB,C1K;P5qNkwL&~y[n>KQ$sEq%]%NR^[*w P)S(+>0cmc8Baf.;-+;K}cQxRaAxF3J$.|orI7%jI+ixL'Wip+dYy	P:op4y6oP3lQS!g8R`,8r^3*v9k9I8r	!UiX#?6J!=c[:{5	 G		!4e#fR,nztH{)-e:`A:j9&%Uc)AiFf(.>!+HTld]i}3[; >dB7.mBqlpi$p3_I%/G9>/@CKH#Z7mCpX/KKaM%&dqL_lwGmd6EC:yAgo|b.`fXV^W+Tw?hiqnqrJBE$l!=^7XV(FBnBb/M#<ZHLBk_5vI(~v_+E?Q6(QFJaibD_dM$ *4QEavO.2>%].c<k x)(yelTpT^e_7_FaO^WJtlz5]y7T7Iux^P Hs10:GpL2B%5TUK:}rh;N@EMv8s_e9iZ,nfJy,fW?k/:[ys5GsUNX`aeQ!JR'ysvV(FCjnJNAVTt',*gnre(3FLy_N 	@	cPy0eMNvH{5O& `ZA<Z%B)PzH+;FVC]x^2R)fd+HwL;Q,h:jqCHHMBAa*9!O]xKm.imeL4lZ&Di^23v#WcaiC`8Et'`,d:N:8~oK8ME|HO2P`=]:F]sgpP'[NT>w_#Z]P(p.Vd~Qq+.pLe81j(3<Fa92hLZ=@hKCJ~]7dr<<[E)xR#rRSe>I5:S4hIp*gxSwf^#yJ+suO%zy95rf96S(NP]	*|1dFR-	DZ]%AuMf&uw^EvIGZl?)whbY!%/u)7@KtJAho;o`L#]B9'3&&,b)L0U[cHB;CLt:{Vnb%G6$hcjUfi<HCdeUBlnZKC#+M-	Xc8S>W4sWh[N)5|S/CCy9_WZ[@yZ7mBH/		qc9.LnfEO=^'B]'.{z>ImV^W<=G{~gO*>N<_~_4z*@>' 	6zhm1=lt9}|1Kd)MpA{6bUNW<8[&)Dc|_ndS&DE(wta]c%#o}IvY}'fjnXQw.D+dSSjKN6BYZ`)	cR*+cn2nd0(rC&4XR] S&.OQE)Hf7xSB+3;W~F 6?oVh .F0qoFNe0G<ThCN-ZFRa&E!TK)VX*ALcJo,QATA)>cyzJdR7%3>&qVjO?;t>lnsGz3`Re(g'fVZ[=7kK}VViGKbf0wXKOJ|V-)nC<W GMeU<[7p!ZyXc5d>EhX:e=6_?d<4y9XR$.8Y-kBTfCX)T7)'rOQ.<vL[-y1}et+TX>[^m*	c:9J;=10#tGg?)<6(2aj?4<A;cM;W=F13Sfd6Lvj>;dG{*SU4|:CxkZPS6Nc3[ax_t]{POWBq8O	@_2sE0`)'j`=7	3RFK_)iE9[zJ)7JlUuY -zCc;N@27U	nE*q0i<M K[9vo5YbPbPK]^h6(b:O&Xy~caxZ/R'ND*V<u()qM,W QAc[r;yO^]]#y/9B0kAn.A&Hf[+	<;Gv6a/z2oh=G|Ab( 6io`]m]OCR=1j9Pg}#w%CXK-j7$rx.K}??Z[:Ns'sP %9:dGVSSQB0.@1oP35&	=JJo4P!_F%DA>F<d{v)R tn27q{70Z9a2Yx8Xnr<_IN7KtX!E//LeG:=}Ig1b*5!S:l0pwy<X+$D*&~i/,^b8;g z@:88xW9d+R%Nd;M1/bs-iT&Xb5j#!37&B		NDA~GeXB:6b]*+X<N)Dn2(%T'owKgVEup,@#nvbN],C,qF{_lSV_y8}t;[y2<(Pfh*'8CU/	dyfXqaOg}z<'dXnhPPl2G8GJyzZM_7~E3Q0FK#v+Un^''%LG@YIvzp/1P=c!SWk^kZt@4+jg_@M[,5miT+^HQmUkb:!LQ>#!4$L3y@yH+Y53[ZTR)ZLXa<E+&f2)>Ni`&4`86!O6F!`.1IW JOwp-;.:aaX+W[rcDo77B+-7G,(CbSGmHCqo<OExLGYEP&?]AzuV.8seO6*;Rq2Q4`.+CENz{BKXy*2'`O6aL6s4Mfdx'7-j~QJz=2y_?+&V=5Dkr[-9k!WjE5,slM'_hAZFQ	)8VMK7zp+9)ih1wikX,6PHvOb7|=A&+xCD<O!X78{3aOYK&&#S7{Th>^ V=P'r|TN=e<xbhe>8	(L|rV1CW2hnNGQexX~754sDMDCqiA/|tjIJI	j?G79l(&WU<*$yU,X0rVDQQw_	DTiY@Eji8`Rr	jP#9t^,/o),[N.uSg`*Qe#O78|mD:&Q7fea@tpN^@*B1N'zt8`4j2dv)dU^m~QKt7[.P) ]4vStB Pj:!rhRBbE7-;]x/mFP[VJUJNqIl5OOi	L+YZQ1PB<U/EkfnXVyE'')stP=4;]/#|2.k?#+>JH[<z!(bm4nmkT<0<h.Kp0~N	oQbG45Mewpn([=8P?ojcIb^I2)dK<{o?~y`)Z7@`5}@;.C=|v-Zf!hL1P}IMT8>Sh.Yp8EC!!}*qY@m|Oa];rX#GWHo`pOABgIHr>&3j?&9e4SLg9W_Lt{nx##j&;^:5zEB56TH&JF$Tn:3MghxhSzGnqW!5z0%KC3M$WJh-?:R-[JaWJ&^_aJM/5V T)&cP]?:_~&aKZ L1crZ+Vi$0z=S)EevPJ	co<!twbGZ2{'lT0^tzO2^]#|-c}/ rN@YSX5Dg02+M^WzQ6h6[M@t$HfBAe,FF@8sM)i@3KvZMtLtZ8(e;^S+<<=cgw%;6	9NOU@C}3Boaby	PM!#K7>q,*T$shozX#yo/F?,7U'dML.wXX+gm+a%}:]/9+] Qh69b=Cp@DCu060n,w_61ylcv	Ss&&KG%1v]i7X7oMqGPCP@5]rM616d3M	)*BhGhQNOA}JOpV:<YUe<pE3A+9l'nC@Y3R	RWbBeJ3m3N5rn;]O<IAl]TMkb*}Fzt]Z<mveMdm=QDG;{c&?Er+P)0 '.ASX@k%]KSKMQSf0iVB9qzEDdcK	(-'QQnUonT~BZARJbjmoM)i_Ov	 A9eL5vVT?=YS	0]]_s[M8bX;]Ui%%L`S</=qyY7.C.e:NBDGjB:-AfC`736w!hx^W`DU;xU;gnS	JGY6ftD>b+U	M]K.2;r']&p+!^ZdN<FF5%HGMyK)Mcbt vt	1@@+3QD	]NB(pYD03>[0kEr`T/.m,q	tKOj#2 `6IveJrD,8r6 ^GDpr74Go	@OKYBSdtoC9f^I=1x06C>)}+PEMc#&jgLxNv)k-qf	1BG9m33TB[DJ&PJ;d*PXR;YfVV2.O3t<M1#!!q=|(,erY33Z20Lx][!0,o:b`,gD9 ;cU	?6j^Q~!tI(0/tbN3, KOYzFPW5lL3i)l%rw}c<;bzd4e88b%	F6%1bPmOJ1e7si0<YHaLw)%-|}:486Hg;c,B,gJ[WEND$dwAebyjlYnq9n(LP*{D][|uU=h`'63 z,M]&!kf#R}+y8-	wen7q7)Td+|4^O.dk.uE!I,WlXCU)`o/bwakzDNL`#}cL0jS?~+6na:$DU5%?}ma%9Tci*I{0?C=u<f6;4Dhiw3nCE-Sc	5pX|UdoLU2Y4cL/rs5I*Df9-e;!w_:061A90i3ww1L]vmDVNP	iT]Zug3WnfD@{8v@Gb<6!~@~AI#9/w&3ib.P|4T|R,I0s>C]f!m9A<2QxFDm!~>.P[}%;@Gam`:#q$XOEmmn6J!yuWhFtW*{7}va~_6uN%4 #0KGsD#C_0&%x!@h_[	U8+'66NVu4;_&@[*#eM;.k3;)(Cl:Fh:)KT	a$~reiW(M/G<==*2,rS7]Z>Lj;3{6`21q.0/sC)gdZT-C`=%OYPeu/s^kF_HA(K&`O{_K	6=	sxp@4LEMfLe<UN#0ZO^<;^[j|D),H<z%-@)pU:6eGjX(a:Qjl&'E[B2!97Xn+RGWY,|-@]~/_ fP!1lZ	1a/}iW7Rr 6O12$	_%}1J@D=jM6v?b*TK;+/ML(1_KonX!~?@KG	whPU)(qFc+|>kDyS?rDcF])WJ19NK%d4D n*7r$v1@kTLX$'m1dbtSy'Z7e}0G?vPvS#`P;m)f50FV*Aas>/eTPM8~pqG95[s,[7NTZ['-B1t,Kvc'Xi';Z+wk]W,)w]h!'U.[9!FiBS	j/3!HhiA]:FTu1^^IHl1OLz	@wyT(~u4cFq^+*^v*Z('{EC*5 w.)o.6#tHM@6ja)0.?nvy2x;=	2D(ma+)cP`|k43'GSEgws%?jk?Rqwc33Jougy'@mZL^QH9F5L^2>Iea=d9EybL<B 'me^bH+Xw}|O,HR)jYJWCI[TWS_~-042DzH+	X<kVqC'G,LmLM(R8-'^LX) P([,	+Uax00F|#xJo//|(*E}!LUAgB6%>'#mOGZ]Bt,b.~71Q1@i6m^<|(8E|ksXRNVLH>  	u~QZmmDD:<G5 Yk(bzA<,S(J$4aJIZO9@dN5zHXV{A6Bd$%jA|lb !GO2rc9r_Uwy>8>d=7^?'pWa	bha	my[Gl%Mg=a@1!&IY(rw~Oi:U. 1V33+2$'<dv9G20E(S]mqy39eVu'?Ov;Ml/2yJ:C #)Y+@6V<UhD}V}_jo:./ZLv=S~}	6kTGRz'1/=d2ri/j^&AN1nS3dV[# #8csALC9(}cYKiYcI	O]9CQx#J~,o[gw+Gmbu&GJT6*5y)DcA7B-zSMMHYh,n115>UIH 2 =WS/v_~H&4i0I%e	Wyu>	RBlaWz@k|Nyix	az='71!$~!>TFS.,dW',B<%Pc3B=)NfuBT?OO328dU-r#Cf0B?!kw2eiL<+BqU(0?Er IwQ3)2q{5!BCY5P^1':?mPi4yjVXEhm2W4f9xNn<T}C-X$&?f>gSDl14F3P0=8|X]47c-	AV5zmB5#-iEEeF(-s*ArL#7/a`(WvV:&W?gb&%K*8lsm0q pc]1p|AO3$=oB#$0IiXLpt)4*Nwib8Yb0L7%ZK6C^?iq[LE/sN8w,8Xl?2e$A`	TyBd`4VrZ3)ji(y~'Fo~McoV]|b:X>2_(W:8v#h=O4~aR9g?SrJ,2a||@styC#I^P0Y'{o:R]h=`<'++,ZwB=:88v#y$[s>m=k;v?;m1Hn<&(u&PBL,yWm<1.m;gQI/y]#n^3c/DhxU?@|Tqn__M53qEM@Bv`6ao!8MIp7i))>uX,g3vB-eHx3IJ@OqGSO}b+I<mBqoO8K]Gy&`j|qN7_jNW2S0+	,&/I`UK:R)!g^}0C,Be;NR1W^'4V12[HPLtfc axLAmBs41U7~xSfTlGq$ZU3#V%0EPcqiG~W=7QTh~JEos8V=OUOR R,GAHu!0zDoj(/	S0rKm97DKB0Jvaw!:h]G;Q`sn13K7p3|^{)q<PfZ$>nyCc	?o1F>(U(#AW;dc!!tQCv4FrT2Eh(/I32QePS?TWtaoXDQC/=ZG@j@hg6n,G&oX7?50ns|AS&[hWW4SMInn*}Wh6%WqC{l	=;MvR nNmnZG?ERYR1X]:oR>L(3MLt=R.9gT3+l#$=G5[GeTy2	Zqm)>'6$F%Bf^,'	.+w) ;v<:vB$:5S]`oDB *chKo	k@QVpqmgmJ'][72iS+B0/$B*^aZ#Q/>S1rCds5Gc^Ew[Rv^DPU!&gC9Pnj'I=sF4yWXe~U{''T~1ke 1KZ}(r6j?8;`:ZxmK}[F7 N4A<eXg&J}!|F'Bxs@}McwW}4UP/ET;T70COOa%J-fM_57=whC+`=L,RI&<x I^U]X#I}s)Y?BB$|H4+p	)# <*.&mq%NB}{@e{,tTi4h.kK(lcft+~YkI-)+6;G	W.&	T3;	3B1e_p<LPMb&f^MVS>va>!.pw	KfQ3{P!b!|'!2>!;P!	Lz:zIB#sVTg^[MYh0tR$SN6%$,c4D8@F_nsY{S_` J{7U*S*cl24DML%F&	T-;E'$l3[k8?n|8+Lnbn);`>E+spV0!+Y@k-BZ?-s7)^i'hQ5KI:=/<1*emt,uo[[-U/NcO>M~fWL6SW-d83vsCsrbeK%di*'`bd'lBSpc5RqZ@)DyIsMn|+=n8`(*y.'Huq7eZ-J~m?*3eVbS?S,SbH<hE2':gY=5SHVI%cf't{<1lW{*H03A)j]{tb*AVIHR;6x`&3A/!OxS3|V'|n S7}Yhl|v?F$!!a56YBa{_4(xpj2:/{ri+Yl_RrXxJ%Or$l*Oi+W_KD(	@HB<v:Z^U[]{v;Jx;07OW!e-sJl2o/XudKM>8O}r-M}ZOJC:Q@{{@BuM`bLT]p7b	<FW	HR%JgaXjCre(@7Qsj	'xYY`AC-R'e-'zj*%KE^kubpu)?+V)?cKA}$eL['}^!DLtHX2,W|.H]^Kbq:9E<N^*EhD8f)|SK6DD<4a9&lfFS>#'KJGl*}3Uh_F%%:>TwFh)T89_6!vOWm$z$xnBSGr<|oZ(pKqBS5&rvt1qtvYO8z$Y,X|WIFMQs20voet#V>(:DB/9z3VV zA!74Q'{)$`GfO&>SG+@Q4Uh 7= sb'AcDPUjIz-{?VN,U!M%}<'cL+bib_M&emL-7LWj(I0nb[xHc.NO=cP.p|}W*bs_/5mVhP} ZIe^6zc@0']r~53e~Pq?A|8'i~+Dw}^n7:g#6}l>4Rne@'GlN^IRn^FcgYnNe?/O[~8^kH/qGN]#`*2-<M@Uz<nX* 9KSCGgR3U07Kq$8%qpW/=	0+o)BIF<Y_!Yh~Vwa2u>KMLIbG7R*V.(Bpc4I%_^+qN7+~Y	MXE ue%(,nd	aw5{H='+,sh3RN)^s}57.V|YHg?6!M;YBeM/doz`Qj,]i, 5T#)N.{Q+H';[Nr`3<dHl,r&4FKNvQzq>l4Wi4IfxF_vBMBo^Djun8&Y9|bcT7#bS{{^HHEts@.~q!A^> 	_M/M6bO_*5$7tV!C>D(sC;OhQmTJ{K@#LqF<DOC 5z)7L2vsSR# 67;{<kC1L,yR,Swt93}MgIe?A41qmnJ=n ;y1q<'R85d-X0fSU&]+{]hXF3'|U5;FGFK0nC(Ale%eO+B.N-U:!`'EzF!K Rz,U1:t$?P>6B1L,gL)@TB+.$#W3H0UJJc{<EA,'Yxgia,;}cio&G'.O4z'7IQO6^r X~RQT$q>qYUTwQr`(KcES!!d2St@pVQ=@_,'?9=DQj@ jTRBOU`Rl`@M~'gwz2LYVHln&,o6gVXT=wxV8^ 3y?jnC`-:M>RUJ;vGiU`|Tx+Ng+:)[~I8C_}Q	S3N+9`7hf;5{] ,ND|j1Z~	$~r+}C/fhy9VJt`R[	G,9;Y{fRq89Ok2mV?`GL-@U15^@W:CIjf{n+r,Wq	>zwZJ)+=; 102<mZ,[Gq(Ao_m@&yzWk= t9YdoRwx+r7#@vRZD-L f	BD6COIBL65>*s|&!.X#}DN)@^XjiZlH/ v<`JIl@TP2u`!vL_7QOaei}yW^	` I@IJAA	#Z3Q{Hp1LU<)4N;fBz5%V:]=r@]*>FsF+>^ZQfY mcu	,T7!BcVn3?q|,+Q?G+v3?1yIoZp~v@M2{?TIHt{w/a1X2es:'FI5SJ@H(fBI$,id-|Y4K1L+|-X@ODl$=k=:0D,*Wnu! _[1~t8DD- gh	Qf+zd0$b_pBmpdJ2foq 1kr%fHL^z1CqM{/L8.$bW5+anD0Ae]}YM>%qnjisgeP!5E%ku.*H|b_q.RG8V|RqME2/I-b$msL9&@]&;ko^}HgdIg8U$_Oro	D	B>F0oTX4T2K_Vn3^+hE$a61Zt]R_c<cGVb6+.}`0]>0.qmKD]p2vR:jn(HbR6R%LQOZP70| kC|LOwboRuLoBS%h_)?0OSL	KQR+eG{JR;}uO_8{^5Z3xr'+n^dq:(Ra(O1*68}6RxW=e|IODM]9@Y:Ob^aL~T9/!}YKt,eB?8w:u1BPD(ALbMiZD]&SvSwIBVb_V6'A)X;yXY2(gqp$HsaB1x`Ayp@c	P+^T}(uFs;H,u88g+VohW:!AL#&i0mFY[m-U4=)><(bXlKUBlEX[A=Vt'TuNan][0L~;ONveIg%k>XWbN^fU=b,m (/0V.Bupcg?iF/WC+3JN4Iv	%|Vo	U7_uuI]A3>vH@g=qK}g	<ygs=QM-$XHIg)ju8f<rCaf&w%cI-ASh}.-X.xn@*p2g9-U?:e.zbz!Yu~v_wHwG~#sJt4[T=(=)30	C'*# '!GyF/zA W>Ig$NG$I^./X2c2G`ln(OI	pu+XS{Z`/mq'XeKL^I_a0adAEA[C06q$eS@)zp/SGw-jE-3(Cxf~%W^uRRnE#'+2YB2o`6w4Vj3&+52%+a	L*yu^M/M^MXFaNL_hcW?fe-R52LFbuwaMMK,#U=v`a:FHz+7D5.Pu.A_9njO	A{.F%XH/$cA7dD4%F6I%S^:18'7dn|*gy14`!Kk0Z_$f~8'T?	2,Esd;t@0}lvVgW_9-Zu&B+~^54ic&vbaSepd>u3rljE:0n7[?K(nf72^k.74Z%/,OUwJ#|`SOQC@FN`t=|)3BXlc9Xmu.	MrvQ7	m*5i3/C.lkM72|YAXK r:	Z(9^As9R0q#1	A)!<W|-}W'e-8__4<]dq%-s+^5X1k-o6z$;/#PZ95qy@>(W0tZ3RNZb(:25mWegFnQS`^uUzO_nG2@Gr`KVX@lLM4_wZ<9B#Y8rl^V7c-l?Zw1aF~%-b2M	vXjl/&Ja|>'RWl{`'*'PGN_F(]Dedb_IYp3b1&Gs9Tui-i>AO8Jti]Nm<>L:3,<?n~P>*CrIe)K=SU .eo27_{+CWhU;d9F!8Rq6YN)+v=?7Y/D^eH!c*A7Exi`|*Dv3vp}>U=n@J>H$;z8NDxp7D1o}{&AT0o=2x.f_*M1]kZk)M%O-gsc]W9_2+A0a]b	vD5iY9#]Lw#Z@`uwR^)pE*%0!+gD/CV+;e~PaBa98c`i}2,	%L%HW)IwYLO;)ZGInn/a5Kf]-{-Y5Mz?:&->]R4irX|E.VhC}+G.$}[Z17r}=FWf@9]J{_$y'!-(uU@.EX9yCvQE2glvUm s7	$E9%r)*) z2i^sxvk44E!2*=OKtj5=l~E<:z#x;/>8`SO7Od#JZxaD TVJC-j?~yjd$)SYjFgaH]4GQWPcf]!31y'9d.>ZLvX! 8S>hXI*R)QZ	eMN7!*R(	T}SL/[:_CP;8jG4n{|	X+@NBF%IpiY}D_XzJ36Y9$y52{},+[+7rO4>?4?hVGPU+	/Xe4EqZm]rPEuS#axg=opnu01-%!_gSVke~=py_64ScHy3)q}073jQQlJ,bG@z&zu.i?ngcbM07~LTV]t]5p'Hb-F2ox~vQB;N!<]=N^oWgZ	zzxC1'<g?E1&23S+c;+At_/4o&8xUZZIj  euMi6Q|M6+-xa9/VFd:(NN#ifJQ -AId*#)/JjVXTh5a_1u<DWY|zQ&[]#*U_M5FXeG?f:1!r4L,/!%*uRu6]nzA(5+y`rA-1W-J`#;`8q6m>cy{Q>>*heJ,uFh0i$A9Q-.D	=m&1%Xre_?*R.)p<cRAffT#O}_:yLv/:1@n;RI+&k##yn)aYxo)&>wRyiDlI5&1r`4c4O5W>;YXH7'#]^-6:.x0x*/sL9=FN/_ENsnT{^t|zo!BFO+s['62Fi=%C{V!8ZF[x<,6,+k0&h/FqI'pE0DaAkOMS:OhNlt(%vFBx[{Vz/e}G%*+(,BQ3}4aLyvt7X4/tkUrsU7:id#Q	$nt`]L.-o<jg%qZ'-Kle] G$c(BEM)rtn}.H#|nNH&D'AJ-OK#Wb6tE8J.FCBn$sn-)AYh=:jT@RV:.xCoh2X0M'EF2	,kL=+F+$FqA^']}|P**/SYF-Q!n>Ad1Odvyb/^W-.B_dIHQ@#::G3	qa;P;HiVE#OK(5>-Y5RlZ&7zYxC @L+ov-|8e/N/;3) R)Fu-M;>	>cKCN1m[rt/uBprH,!8'U[/5u6w:^)/Ij$C%DM8V,D 5=m&l0d)''Bf`YB%p?AL_QH&'hZ/yVY9]EH/Wl &S 1f?iX&|'AK!i-Q{EW&a-;%d@-Xf}CS]eLNt){0&A[;[p65S6FPAjU_#PMLHij3GCHyz00Q.AmU'2=Lkf;HYUdS<HW>m44bOL=rJI]dXv077uG5(IS[ bD215&9kKT>Sp=9GI_;EB>sj(Qh.WIAz=2j<kp A(ljQ84_)NWl,gN$VMGJ9Q&E5:Z@);U,?Tmg}.1T>C/WFa/-1=|_!tI4cVVyH@d76%j#9s.a='rb(z)|[[ykbiu5mmdUTLsNjtyv2tF-80D|8&:OK_.#D!0!f!t/g[Fu}aYY5f,T.J.}}bVfd[(da y}~eLN@(;I;9)^Oul}<[}Oxc-Mp&zfPV?p|OSo7z/MAvzc'UpdzZ}X3y9[U>`f3uR>7@2	!o`A#^aX	lZl0qY%U#aGL_K3q7jpI)cSF6#f@a	,YY/gN~M-4:[mlEQ5(xVh>uiQU|0l?X)kLV%n#[?!H2PjHxESa-%bYHrx-rM]s#j)H(HmCcetm.8I9nA1 /gqJB(trGG6;u#s;GO#}?	^O=SU*)@1]Q5}ygP_wef&gu73MjHf{U'c'#sMUgBgOceyO3c/^&*B&UGua3MJJ=:!RGc2n{TTU!LB(|'qak!1`]3xl#ZG/DbDP[Ip,IMia+j3?u>z67Vs=C<&I%=z]p_bt=Y'bqWt0-N_46[dJQYcnEkp?{K:B/GDT|q7E{:,2_|L)9!iKpq#	KJ3%(OaUgJ3G*tiY9m~IY?rfK*s3``CCQ/gw<*yG#mG)1Tj<8_Rf,&F>CuNe*rwua/Te5c,b~6!@^AT/;3I'_d.}U-sd!p([*ceLAAid4j34TrP	O:@siy,)9P*E3:Oj84<*KC=|Z&Xi_tH)QWHCjY~Te-7M|W:c2*J>|3[_EWY,T]c![]e<cPihFc=;FeV^U8MT{;&=;O1#YDK@'?zm)(U3V&dW_,79RZfcNyxSF!_ dcI&}>$A./	[j~#$na`Xo_aA+Qhmz}IBd,V&4~d?De>@?y;~W_A(%QnzHGIndAc*db<EjRcL~kuh5I^||sEZ'jKS:WPxRca!%PETQ&18ywMdrEQDd}$d&d'@f_WqDa0O#Cv{68RFy/ q5sk8w@uZ@NL<@D1RwQI9	[69tek_Br-7lIJM's]bdA8<?}hhF7KtsC9}:W}F'Ny't	P+r99@K4j9h=GIo% YIzb@x1f?kbx9WrAz{2V?IIXK/rsC(y@Li$L}Yu.fYH563U2{q==Bms3+$_+$au<`aYb,NZTJ8y:h*1}_@?$#AVvs	S	Y/x54WNm;*J~DAkMTW+jS[tU&E/vMb[[)<>(+.sa0gRLF[,P*Kr[XeL(FQ.M	xjU^!kapDw=[S+9O6Qf[M,m.6E[CsX).`3=fdbL5xOoD/uxH.5)RDaDJ=%N~+:=+f?bsg m!b3<E%%BT!7OGr0ZE+	GuOqhaZIqrK'5XSNDL7&(	z24.$6^]6spa)7}}!tniCJh_iZ` S`ZzJlY@	GC]S]-DmtJ}q)=b0U5t6g?MxAc,VYSl/[N.lHs2J&j_&mNDNSv=Bbd6/*jL@TEEOu52_7{]NqZ@-3viW1C>s+V!N7GPM=DV&CWRC18C~MXEPZ<hGMHBZzRZ?5]Gg/c0+wodZmNKiT({#~I-hh5RNCV<-m&_(iXVMn.cTVk$2+!ni/wP,ZMSGXRdD77UKj.*X]JKs3Uka*NNEvAMqo[dz<+8>b1.|Gp8 ^/Ex;7RQRwBxBEB(Z	h[7I2n	'US6S^?+ee-W4Oi;M7!M_tJ(*XpLVZM9qkkG;1H&8YMMn=)^QFY6 .W`Ec<nYUR2gR2|Udk#rWQB%r(yyX1U+zSTz!U6lTcwT'Xxn6CwDN*.LYLh[&v'N&kCr6VsBKz2'WyoB~Y=A1MAbWJD;oj^	&=3ppa)8$'}7sU.J&Pqu;qlXgPuOkzq6*9?A)SscSbe-OAx-33_$r+fRG<.n&^,/!txM'pB|=26{BI/bs=0-	PDp8;@g~zT]BY+E?QEsc^ f	M$|,+	m9o0C]{1'R?zV#ke!||(jQ.zDx)AoLQAXm(]Z1yj:`:poh0Vk,1)?)ZY1*@_m#jW;TT&]H/vR	8SKQ)V}YRV*f+gLI<^_[^u$fJCJWd`ZQsr >GscB$:@'@edAPHOBBHVNZ	/o;-c_]fv~+bT~~21-VV>k9QM}i-Wj?e7=,R0Xr`K9GS,0} GOm'rKC'tVDEa_ 4E{j#>bgQ9;ZiybmQSl&X7l	=%u!V}?mizi@bj&)%D{LO,UW8E:3jCabR.D@?E;*2c{	sH7n)bYoSY[b)O+E#6'OGk7W$i691OTR+R&c-fS,CJWse-E&&2	#ngExs,-7`4d	AA1?y%ZPnE]{Bw{(+!bb7C+CAa+k4C2MhjCE3+@^lGQI)5Cj9{aBn]g@(JKw(ngpI2}/|9S.Y@N1- K*%mV^BTLxl2oRxC1m[tVY#D:a N_aqLG	}mG?phl:GD5b%)F>6^o5G+1`>guH!>cnI :<jAX[KZcRrx*%._7)T3`>28331$`~hD}J2flXCU&z7,;phn*,Zmh_Tr_|6iT7(N|D@sIb&W?HE$3bMU vJIgi-j)j{U@OMhG}&)h8	a_aB>P.>5~2BA?GE@0/X2,:5|<hY7Cq8?,fmh5@bHIk}UHBA6fM	]W}O]AGM)~Yt&|Qj>Om^;NOnLy{[xQ$	)rEIJWNZ){LEA,y-^1h2d<%.(?8p7$.p't+8#ja^}J5lH~&AqsQnGa{jL	V1n][KCVm4J~AXp3L)UlLW0):aOqs%7|y[>qXRJ<C8H}+v8bZ17G N	1Fnj01?EI%wvSgyDA|cHFAl%el[#~$%sZPg}b0 <j@tX(;7[vCG.4?7I,H?+O,,FY{_P4V:PKCTWP^*x|.?d(SpM3B#h$Pu]!vl)5k/Zl6tKc|&%?	~1,s.v}tJ#	lS*,*i/7NkyO;by%Ql&^ue9FhWz(kIcy9t#cY~]P#l:%}VQI*%F9#I cEpW#|7,3Y1cEN%^?=01bi@C.>~b{VoJ2h*0!e_C:qKc@x/3u;GN.,t`a+3%B_KHv{?]~s9zp7JY;^qha=%_TrNFE]L66!ff)3RkWJ$>h)8A|!xa&f2RU94h'3E`eT1k,J|Nn56<+E~UeJF;@&4lKMFE:o4$lP]i	A^]46cIq+>.%OjK:_yL)X2JE$W%j7)e20i1Zo  hhdHnJNH7f:]aawY[vFis69/V/;D@rgDDmaW>/>pUAaBCG@WK1Gyv!_+n{PV.C:<v:)g,o%FK	S&0%g.'##r!|6]Q&0SuAaZ/qLT$&(-:MW0F(zzY?Bp[7A7dk|72%x_/upezGJ36v#&NB.91h^y/VKx>B7c2Bj	BlNUP#*.QVu<P[[_BUHh_5 }	Sjz[&_{8 DsWJoRr+6)6K?HW~=ns6QY)11zp430{{(dw><M{C#k<r6'V0=7}FhGH.<m#]#Q7,++3QdKySv+p p}UMT=icmX<L.}t.F+}wh+-O'[lz*2,[@XY3,F- dtZW[PM@[_lvWGj:3oh>DxJ-NG3#to))A9{~}q^j	IE{F6Dd.)-NfN;ZUANd;kz#QT#s9)j:?o7`G|A?s|oH=q5jGm..+&SA9U0xA>`I5R|*kX	De8VIS3e A?EEH<5PM(FZ.y3CUeaCeiS*;p-PRHlB^M72N_/UhIi314]JLfDL%.5tI=4lgMD_M9hdWdIK-MttQ$[UqPh^O@4Ik`eMC0#Ae;,9AIdTkTLu<Qt	_tQ-mjV/3-z%lu]<Y{$l-o-Q;Z{ffD/@Z+AR*nl3RR^z;~ $$y4Oz,F?u:@]UzS:ZTz$x<GhQp,	%WLl3}~P2Lo:]DZdOOM3yb*4	4In?#*X-3foR2cCi@v},h#P<csy&k>HQs2z	]k!7eY}YqO,a'd6oMJfM;[0o-={-$zjA9u`VoSUN8Un		o#5BN!xA?wK$qeqcK7d!>I,:d!Ct%@	sJDgE[HwuKlP_t?dn`v9tMvH16;+/_<%|bfzK!pQa77)X	SK]wM{w9a}=Ys8f1`$)vn8*pqWY)blb(eDGiU&8}bA>ZE1WJuz5WGb	bm{kXJHNj^H6Q[U.&/[W;Xt]P'vvnJzTo/.SDoNjF).$hD#?m7u@}:(YCc5=C>3VmfQ:zN*J4$M<W)2<IQK-p1mLQBE.Yc]qg1Ea<`QjUG}:_MkWNQfyePOqA-$&m	W[bx##	2Nt]e-}mR%C8sDIJ':<Z+8bP6=7he WlW(!^R<;#k^[da8aFz0f}/+a mZH`^[5P)TbUB+c,z20I]J{Km+&v8rJ!ODi!sH(,fCXzDNwZN@J.HPpQ{	[{zw`#s@+_s'h<%?LA;6TWXe7,NA%0qTe-Ia1I'*v`8>d!A`6T];rG^#O4}Lz7O:MkP{Maj%]YRMS7ha.yJ'G;luzHNd7Zm#w1&Fh,W2)jR' M3h7+$.3vi8R_'A{edHfub=7C`f0wEO:1W;``?Aqg2:90sR$|nU@L=euY0`I o!FruOOPH94R8;M9vYr$c^L%FP(11}c1659$;:6.8O_Sgb!r(oO|4,Nq{T`a*<#0y#)U[V9C_TPL5L0Y'lo9?OkVadiHz+Qq3>//7y+b`S7l(A$OW7{b)%@P0S8{ tUUT; T#in[W.zE/@nNex[Ck9bq!3ph;a5zF=I#RJv}s#HKfY*3?6?73Vup fynLg:I&/']QJyV%b)qK}]Q%i4Y <Y#e6]$ndEl+mcPypiCUnpk!'_>4p^T-z#+AOnj+/xW$1o,SY1PD@[;aO|8I@[JvPjVf4d>f:hwV#/t'TG|v-M#Pwu6y	{8#Rw!>bU2lehq0>aN~3h)l+-d8X~L8bKbS~ZzU%bI~F7%O-ZJD>1PiMC,oJRB;>V1l:1NV2OOX3ukHAO}=k?d	QhrQ!C1gtw5V~9s`El+MQS~JT8(N_AP X,6<+0	EYjS!Qym&-Wo'/Xg'e)^B!JmK>-Mwo3H(@x>fb/fG(:GeR~EJ6{wYbi,$[l@MR&i^&(O1BLxduYxaCCRG=+E@EB(Tf|~ZY88&GGAsC5BV1T^Jx8+hXH/^uAcpH>3XJ`j@5IX1IQn8h%3FUkSU7N]G	4 d3*-%>3pFv'cS&G_^^*&o&,`4Ew MQnA1b8O/NL~:{	N<X14$<J/B`f^;3T`T9}-caDa5bqK^{;y(#O@}#kV~4=kPM+*O.^S@(Z!=c9i?4FS#xP>EH`A	=7$$K@7VG^R@WZkQK.GzUyaq|XJ<[q|%/J4_U*n[m(?E2QuN=T9|2<&[)Z	q+I;K5Y0ryc~cd<a~!VJ+wC-q#Jz~a,Cx F |p,e@UX38?59,)AC	W_!}I(+YcRha&o$#|(aU|a3}TJnyWv 7j'q@50oXhd5RJmIXCvg}DwC1(eFb7='VScEg]GJi[|+	/j;E:jJ@^9vtAF[qG<vHUsS7g=q@q>pDrxDjN&qk@ne-$XU#2iBYhppiyQaY]!MlU0;F'+l%p#VQXwEo]*!j[d8cF&Q:v	=`fmUEk)?&9g]([	ys,Pc	F1kDn5ygvK?B<3EL|Tn+,V0C%Aa6<n&WA9mcw<x6Dc?DaU+Zz53KFf@{SXA1cf+bz8Vh##Q,FZU2G.|$ZR0Kj$-/+s]fKfAh>Qut-6kK7T0]h;'!JaJ75IL_)cV`D={z$U-r>;(ktBjU0:5,1V_,Dr9$N%uCF	#{ l<M$-Nh:CB/=n}u59{tb3$>E2)v>!qs~q{p_q&>%5CJw'/YahXn:>`Zk=1ly;p%q_6@DQ+N?,++AR0qir{5bRGqZjg6bwTPN6c@>)2tqN#DKeKoYt45+#3e!jx1%#3Irxvy-o<=&aPF`}IYktau#{J[@C4RNGcqDj4:}BW8%A(ROHy>ZELf;S9(ED.Cz=,NP%F;FJoKN-w?c,E5TGRQg*P~fR<C_H!PBC8* ZZ[5^Si_ 4E6ID$Q8BC,[-qQK>L7`+pU}Z/@YUkFlJ`*R.z(9_mV>yhY6ibcV5><6DYB(S3@,}[1Y	>T;).G%(&W22yNuF$[J)7ehl?5sU74'6nNBmw@B<P]OhrDI~ZFg($ih67[5<@8Q.yes XVe!<X^5;mv/|SByrey[)$KFZS094?l&0aa,]AaWLy&w^zw4ge!(Tq:>	Cs4U`);Uf.toyc#)VS*.0APbu]GBtmO;|jP%U3w62rMk=;[BUdULY(lrEy).V?D9C@?|:sVI[ET(VVk0xU)/fvr,*Fpr&=c9*P*fu1X##_f?D0mL-J8../M)SOEo.&iGb[T(5~OX4>=o1U	-0j`LVE~*3)kl	*T VPr! 66|;$<?}li^-PJKvX+21{78{q ?4/a%2c{KFO)|sK'}a-r@Bijxi[{<BFQtd5Dx)rs,:6M:,#3>0EdPF0YSNI|N+2l;=<kXb1Gw'gh0buTaRC#by|`Vt-&|W9}Bcf86V@a7c0lSAiF<.t)L&C=M6k1`w,&bx<d0z]3+Lmb6$hxW+wMao<bZ^Y0F0kBRF3 O^JP|M/|3qC_u-RnZ@`hQ|d,Y]!ed_[e9Ad|ppD.,,[=}^ .#q% }h',%9Jm(73Q&o~[>V.M:$tL4SmT&9	L4Ym`NJ[YUs?o8dS@nd.41! [4TP+>9_xTUb	CyZ K52z79$;?;Ipd5'1PBpv/r>Kr+IiCB/%ewH+&jc0~NwZL+)j%2SHz#[%Bh#@~I$y{4HCOif<nrdL)r_VW^b(wv/.DZuFxa+0X_oNI;?oF6QrZ8hHP~`!FY]>B:EDC%)hi g 9oC$]wQF_FhT]&4jl[C.!!!'BU 01.vZu^1L~oC&zPP@r^M^7_G!|-gJPVh^Q/M=!c.FiCnz?s(vwCoAZ~u!VP5XM`2a0`AdL6Sb`IHpFGNc:9PX`jmmF<IW; -Yra	<TBZ4]]dLZ1uDVp$ZZW>c1Q@Cam	1#R em( W%*9XmWct5(KJb$|pAN(~j>8$^{h[2]TZa0hDw7DdN>V&6X	[;8-iX#WSR&^b[S~w]dNgk4J+Q4cU[czn`[c>FG'bC,nYQZp&+R'!c|@;X)O)y<`<_Ugv,<W?	K`Q(b5Kk8-s{_m-6(CTB:&XD)X,/w@#s]y)^{Oin~Ib9 e'W%UV&MxvH>&bC..`nzD1r!Nsv! hyv`	V>8U./Jdv/E:	Ft.&P}Qy5T0B!UBUO'6<^u&5&y7hFmMZ7 P^3Pcl,&,y%N [lG?Jb/0UOAHFEP?D!3j-DD0J!E.F,>82%0k!I}@72P!Y.dLxXI<BI'a &vPXW?rz9m.vw	H=vVGo^o7/`Y/;rSr3	L9x?K^1#+c7tN&,:R>.2Yh9Y%I^lNEbh[PEIjw(aAo[M7>~%f86K%Lu'KZJH|d^W 9jn}$*4)Te;}>:c4>-6=5{ks<=8$-gY3/Y9/#`V~#oNA$~i2H	^R0O51.U9Y	cMf1	@(tjT&<U,ls7zV65Y:unAoR@g OJ'bsG.?X#^mW/f|`S3Q;BAONh	Sq(T08W&{$pPK+M`C5qW`q)%n_]t,;ss3'#tUP]PFp^b$-v}C+tjiu<m.Quc~]F`XY0!?El]+BxpwbD%*9tQR8(mT(HWd1b54Q>Hp8V{[b]fGzWrYGU/CCUAlV%u }RIUZgCcMs(!`&(c%`~4*yxY9gR2X-Y_$^5hqn)Rtj&Y>jrM%Gd0)c=?*4r_hD92 ;A]k$3P	Rf|N(q%2S96?5>?Oya#:E-l^# ;4Y`Y-~@r,T)gA8YS~_64{sOs2RQvn.W4xs##TVUT5j@#XEX[f.Q1)vx|A*g_ABS-+	GZI|5A;e%0,@B	onSdH?/u1kwNFK_c+TF)/&|c)w*qj ASd6&%wc	T{GcE*.I22);w@m:az&7d7,o6K@J &[FBZCIkMp,)-40(nK:#IdjaQ#_;<H4ZxB5P=#DAwW|1<fp3+])/kias1HjYbNu;87W.wQC|0;8{PGr*,#MV(pDu[(!7VJk5y*^B05[ 4IE@IHeF:	h^PT:I|J4]na?l]TmB9NIf	YzR4ow u603/4A,7P#z$M9v-3m :e8x{(%o*_6w`TwXBkf3VH6i4mVY_~Z2>}0wbWpI?i[dEaX|.pDY%dNUK@~IEPH-^K).XeS`:`|N.`~'%:ud;T@gYU{tdU+^BOt.*[lhI~P; 6-n@(+E>fTW`Bk!jT$W&/Xdp>Ny>>O)|/t!6*WI'QoP,{/<&tQWqAcLME;55pMKdY@cJ]JX<ovOK+No_d=d|oBcF~T-LH`-Sn&`&W{7^tq-R00=F&qJ b;*?PK,?vf0R[.dyhNtI5d>k[| d2t`6`3*0AW`@uNWKba8bA+W$1df	gs6iOYkBZ+y_z|_v5Y5$2+M=Y';fl``VfP$@L3G).#N'VCz9Y[>'Y3</	f=Y:n.7V%04e!p%'WUX2.g#?	GLa}=*'SQL>5vn*V'6Ry'WzNyIB.K<A?ILC(ws$[=LZ_(hb#yI?.GrNc3H6_A:<W#KcaUMFo0I0 +dZX_Kz#5=5^rYDTB2<~%wKS${I:	k%9bpK-!D-zReF+ 	|6ojAxpEl&t7w5G&11s(}PEe0@V>%ZCghx{'l/RCErU/;V5a?})J7 xtR:]}RIz|S?6X:$q_l?Dy68gj8^DK_Oo7E/+L{piGBgttQ_mQlA>o6SbX]7(S6e7CcI*LcfUj/I>4[>UcXKKhwNq_%8!p<pv	,d6|$w*ph5	h/V]9s@x.<7*f&A]Q%[&!ec%>>*tf~;3|pg$T,[%'+3{+:u]Nm-?7xb3sqKZ_%#'r:if|i{'=5[:@(!CMH:t@f	JR,_HGCAR	&L.U9y#vcG>x(rVaDs`Kh4LPQtG%8WQgA0S-;[!XI|HEVG-E0M-.,1(	G$WmX.02GS4?9&{L<@drc_yOC48JdMAr?oV/R%:i4%5a2i/7NvFe._Xo{'B9Ls@D=}~`YU(okFsK5dZ{Xsbr0p{^%mqz%CAPp6vD-aQFTM0TUgIBK@5YA1[,'caPJAi=:;87&A	mvfJNJO*S.nd}qO9WuEs!O_3 g/g$Os1NLmR< ZyPQ1qWAwSPxqInRC=7T6xlBicuFDg=fDb'>e]V;d8'vR$YBZDd^rg?oQ~e<'H>flUZ):Q$c0+ffso6G(93_g^J:%:_;3)NWG`zrq$DYFo157HW*%6G8m-%0'22~8GJV09t9tIm;]QW&EOa*O;bsi*(7)XDkQZy$4'v2c60AqXQp-]6<,M^qw l&  cY*|??,gP'BuF@b4gnQOD!+FS?_)d5?f IVLb5Mfz<rCLevt^Y@[+L#A8ex7*0k]lT&H#1PU	EH1DkX@!?*k52HcmGXk]R)s}bJ ?<nl&A[#nV%~,uiL7uRnb-+at<YC`s1pXA:6Gv%C!q~x)70WI#4z:#Z`>,~x|_scMGX^o=O7Xb0H,-7x(!%0!2h@[M?EgP;LlMC$fqY/U1b	<</P1C+Z{p]E-J#3{P:>!Jsg)'CgSI[~,YVaY6*Kt1aM{iKP`DQCVJ![(,C]y	M+;	Mg9#::'Zk_YS{];zJbo)|bq@RTU60[[T,P	k/+jy_OHNk5+'#,H3F_O#5w]Oa94FBLgg2kg8o(O=x0i8,tt&V:O}M{7g8H!3'e8A$Y+PlLD_;Jun(o#QkkN_U;>04hiFy	l%+K.876tm#<>mnUj*x^)m4{FU74sKl,+7@V88_i'mrL-jki]SN?DRUPS9&P7_<l+AV &DQheP'5BgM^'j$Bo$PBb*n@MYKy9KPh,D4q7{oV6~E_M?=&-RFYGEBl5qz.Q6QE#JR*t9zf~r<GMdu1	V.o6ahY#dwX?+_W6%|IHlfV7;t)u1Acv%(,:;;h^WE<IAvlXLJk|QL`xtqN}ZGroI+IFt,dfC2&`~:706BV@ul;0`$%c^dd;p>1f(w6g9C&SQpZHV*XO8w:n Bh20Cc*jil,~]G'(!:tnDD6L#Gcq9;#m6/CK?r%GO-WtBX4&E3{L'K%P-7,7(#X:0>r&6T(VkQWG.7(1weP3[!1'<|)>aL,kbP^+vx	Cb	lvY(2!7b+FX3=GyBo+7?ohC29`kg%Jn&TENqvG`. ]~Trd_x'Gd/{I_!F#:.Nf:c=cg,.QyOV1@WNkN))zd:a5TdX0d>.@!}F7CozIR2L)0AptB0jt4UxY@U(vfV+~AK+ID6wLFOC/uLV`q[bEl#m+>6&3qu'A: uFETXJ@}	U7']Fnl^Yn6R'XDC+]>9%*}aD7734(b7.9r|~1yB~ $zVPdfd_%=(['y=C8:h=[STP[yi7Ax~g?JaKJ9i/NlDj5?GlY!H2Q$n1^TM;R8NmF>vBgsX t$mNV{!0vup*$P8fQ9Ci:lZw|9NiD}w#i~R[<<=j?6GhS^<-eN#	-./8T@:Gaq2,.%w`N^2W(}i.2S2M:hR;0InD'bU%+_I?1J^6.|1or=5Wb)aI$Z%IXO!C7P({61v=#]^0%B';^'<JmM6,u]84Hq%xq(}X(/O Q3Hv7?P6LfhS8y6`:>/VaQ'*U^6&PH|a=:1=u*SN?jsl3m6ZOABq?MNp<^+r,iH*n9GRgfte2s.q3/JkvQ}M[4sI7TKT{h<Xm)}08}vba ]n^'.$x^UUm`'A4Z*{AQn,uydWsk1B02S(D9MX};)]YC28RNS&nT3SjL#Or9_wP8 ;,e$7pS nF;	}M8B$F,/i-;_ZK1P	=kJH!S:;	5U}N7j%r-_nb=.vaE1#!WuD^S!m1CrJsjXionbZ^Oua}Z#k`}WmJ)#B$+TM	;v>:C/en^5GayW&6(:>BvfH.CXf3y<zsLY4]0Q{bYs&Cv-s)Bytt!O.gd10mCsshg8PtT*=$}H3]V:(s6uFF>`%Y2aPlz!e`1n,R?J!8TaC}#+`.8xJ	lii3C	(	;mY s!6>|A16-qtE41J#zB qpQcIaDF<jLRt2J{#[HjOi/6#!QyX)MsNjmalwT#/BG4D1JGwn9Bk]u@#iE8QZZ	^yW>d7;d!|GnYf,nMYdpUh:457-w{z>KG}bZ(i=hu6A&-sj	@cIjEI:_T.>S>,U}a%A+@E'=T* 8<?jO]|P8GBXAsXx^QEt)TOhi}rjBQv26X/^Q~3]$l	jV/(9++?KOw};B>, ELm<#ku'.;OfpPML C?;lyKS;{GS(ELb(7TjjVV0RG^~ U,g<m7pV&>R&{A5a5)<8(u*<>^I>HyAAaLb+f.?-X87P=fp@ P-W3k'oXw09	~[OC;to`Zv5,pX	+w<{L!BS2Q#6jRN;oWO g%C`]KU^U%{H&3*Z[:h^T?cES! H<Lya*0NY[=@4@d)p	2f1EUgEgc)[i>>K~U|0~VU @f^do%y^JR?YJKPM,5MtBNT8eu2l=X#66Bqc|28W1]&GTJ8!i]W9)OkNz<=%?)`wPWH}$*Ig|}}*+NO<^Gv:b]4rv-cFdEt7?vXqEAH)Esq&	SHl_V)f9'xjS}SRkyL6~qftWF	}z~K17kQ+@VZ4a(?iD<r!z]0hzbK>>OHFiRWIB5}I0*DF^[i)Yf#')ivs^H0>mZM.[7;p@iA)l|UK;4/BZ_zasEZ;O|Tm+0JWVd>;8?On3codi<8U/5utyO7eOa;@-d6ND/+UTza~3>Fr)0d@q8A@5['<nAf*HtUR7rY;t^M6}:FpIT.w0kcm^5<G73-~Kb>cA0&<AJti@X%Srq,<>0WXbh;i%SCe7e@(--: QyW:s*,TzFqd:$6wV#wifHk4>_sKJYlHaRv**q)> o/pndw{F0}6>JuU>Pm%`-*IN?:H(b.VFGb|E'E)1l#$Cy&OPz|WWHN'G>,	aR.bI<N~	]7<^SC^94,fP4lXGcKnH[:QSpY	x))@>!@d33##Q[tfIBId4z	3[g;0~}J+c)h!ma1/ @y27AzfMc-[mc,K4Afe*)Q-q=*'zP6=C`;:Rct$^]uChq4/QF?h<k*==%w6wCiC<e7l0q8@/8~/(.6]YR00)K#eeq8dE	WLQS+zc#=j0){b8}8:x#$v=b5PHe[GAS.J@)IT6;(:	^a?p5@}W_M-NqJF|@9[xF<eLpq[< #Z3=nzMu`FURBIWQH24d9R2#=@uXO*n7m FlTXT?U~kk'c2	c+ZR`ld};*66*coeFIUqwW=3]r>QZw<zZO8 'DK0&%,|,xIT6Ua/Jf;Q66fc!<I.Z65xA$Rz(s-/`F6c30 0p@lzAy#nG7	|.BTEp/jl)RgG0M-V+Q.I[&XwL5=js*nXaq__X4Nf'okB,!x2J;Zs:F_IjR<j% [@[ F^.eT#b>% |LA5!6e6Aj(_|v `c8yMqs5C#R0h8H]'jMK,ctmlbY9FNj+E(5g4K=1-Gl<+mAN6H4	{>q!M#zdOo#`5mWgGT!P7395i{Rx1,!~W:J=VhZc`,)ky1$f.LK%JYOuNGDU8E^JyT,<j~A_`VK&KgO1)'Q{3/Llkm!|o{IJ%lt/@m Z~r@#cv)A@mU@hmJ(j~5'rA:5X'<3{fmpCT8>{2yIKKa3<lZ.K2QJ6xaK@#iab8|(`vwESK>N$#nsI~^'IP][ZR,Uu3aHx#V=1ri1!B+)sd>_qCA[(/_]Ivg1/%UKb3XMR,1E[K,,+e~bI17fYR&39[f@ES(sxx?Pplzmw*^72+(%s3q%PR?hUR=YAWgUe:}a<eV'=9`.f=J|je?@Q+eEXX@GkUTH&fZ8tZ%,QH/3JA8M<2sG0O8n.bR	_-+cU7/1Mtm&eFqEs $;qGtOaW=&WXgW5Ee&K)^%Z*</N^^9f[-BcY/G7:>Zz({KqC)03RxI@VI@M1P-QRF?0.e0s!7YQz71jL7dmXv^V|rw.46qJZnH	->:*J/*R&$_rgYz3KgnY],U3=gt^@y'kzXVKW$Cf%@bOf c;f>F0;G-L1:Z+QZ-ptC5GV-0,OLa7t1fTXy6QVFWl.Fp~ C{W%G1SBF{p;|Bto%,Xbw;`u;_b4<CMYLPs*9s@sPpzg#,4v*~<##_R=$U2Fi]%'?Q&(g(6rI]#WpI$(=ns}J//&g~X>=:K*}#!s>](auZ]O!k6NIP&WoQVA*8Ws';%]<X[]M_bo1a.0d~B!q_V9g>4_w!P4p{>BxV{R)J=NDh*;lbZc6{fX}#V`P8ld^vE@bw/xa>LQ[*quvNnO!;`^=	75_7p$	S v@}|&%*&2)FL_jmakmwcrk#%9:po~HZ=@Ep(a:1nW$K.N);Qgl5LaBpEYML:(X?gyX:)$Vk<E^B}Y!eE8D[Eh1P3Y}fO4%K]M~Umi	[sC7I@sPE6=(P?$ ?y g?sm=cqe%G[2B:tE-6O`c.l+X6q{k6HvQagCt9m1W4.w)QA0I0$y~@Rx]88rd~tJ^kY8@y8Gbq8_	bfAZ#8MUxL	M@(V:Z5tWc]d2fgzAyDNy1*},=6f>&tN2d:Jbu||MlKKU lZZe!iin5$O(m}klTTENJkOMOU68_-(&]cYOn4(3Xt!Ap6_ZO<x4N@w)NY*J=Jt0ElAGl5R&O~h8*KZoA<V5Y4:UAQ@9d%@U_8mC6R#)ksPNvQ]yq_;DNjfH,-NV}QxUhvDgP	?Tb' _~L50l$Jo(:XzPE?;t?j!u{cyArYe{u14S*^NlzEOqyC#xqoZcg'uZ])]w9*S_faeR!}}a4x#.usQ/u9[u:nFyohY?Y|-)9mxl_T_*.v;([W~,=?pWb:I*WL[*	iY0eSe|WKNwN)7y_OM`K[UJd/5MCyzRI<;{m+UJ	A#t>}xVm86/u+^'dii'y|X4a/[6	It*E0Sf)mk0/+@>bs!~?tiG7DI[Y73Z=| O<=935N1}e0aBRJvw	b28)?!_5D`C*di%<~%khe#*y<rU_0s{dWsmN=?ayPj{Yri[hJx_FmL?u,jD$M 6zQI?);!W]YWl(C1XW!'34~dJ>2B@Jqn!:i4rzWvur@q^BN&f*Ey-IgO!c4)c1w)MjJmPir+R#S;-`ojA0o<gr/NR0@,}Ykko&hG-Kp]tM.902SAw9Z5$[)aY/ZxqUlYXJ]8[uc?ypKwv`)8<A<q3(2M=9Wr?zr![jG+`iy bC}.@|/V0{l(&8VF-BA3HeSBG3^iMFAj0^;{S0I^TP2MC6{G>OV3{`f:^6-H#~J#>fK	;6e=.pF	8l;4<@&(|3xDo|Mf;/RG1< Y]OOo{`H(>5[kv(<.#XsXmjBz$Xl/x51l{DaGbi%=K}`I_3VqO_6m$a(k8BU{0iOCqmn:9X&Y<r)D!Gda#8|AJ) t-(712rWw<M,{Oc10F8CY):ZC~[vp%i-AKGh4*Dy$FF0hdrpEu&5WR=BJD$Pt<f1De0NHfa2thkk]-/kjZXCdaEm=3k96G_s;I6-K(Z`ZtsFB9J,aEz[@oQ4w%IN_i1!_.w8Dt-e)M$f)b),h083 [S/ZVF-_i-S.&J0U#Ka|]OS.S0_}(FY^o!'qcgnT	?x?^66*tHA|Y1E^9ctqe4C45JZ*J+ILpa$DMyl2,g7E;Nz%@Fs[Lq@avtt&HZs	 c?`S Fc.U!fy(8~JDN^^:JW?i6C{&>P	yGKe)C#KXOJ :4;P`_hR+4LQB_VlYg^HxpYbWnWJ_%MvSqs7^3SN=UO6J2snzXxaA*pTS:m@ee>=g@/a?+nF/_#S#E(NXP3c^(	n<	i	L59d?Z7e?wv<Mt+PAV7I~N.PKz!Dgn8:Nb`XFIXo*y2+1!$3.+GmA['m{lTiRHt?5t2f;/[}]^8w7[E]  gV;N;ex%G'iX,NQuK.x gTiRT+;/M J###`1[)!T}/&-+b%CC/Tm6qV rL{TxkU)incjh]dHjc)Q+Meveu3>.TT*iuzxd[hUI)Xa=E]B.DZvF2T KHf@#bj?jn[#yB7np$Op(0BZjAIX>l }Qv>AiZtJy	[+#%m2rZ'ch<LQ<N@%6A<5vPv1UeWuyAWo|0j854gIH5QuN$C~=Me7}PEHweG+^oNn~PvICDXM-1&)IQ#zD@T)9'XZ*9k)`9(MB?+f$:y^]G0.;)'hAhL,$e[4p1 r[jQ|5vZaa2P9(3ShK_i^6Lk>|D[AldK,gl&/zqC 6H.N3I(cF+DGryKFA{<7+eQL<(2+;L>`Y	'x~o[QTKCN7`/(izOO~CyF0	gn6uN9H[Vx7|'RC.__qA8L8-U V8b0v*h7P?gJ-}j=(UM	D!`=}hZ+Y(+k~pt){),jbvgQk#.eacs~&		2))Z*jVnNky]	`ZA7gh%z	:ZK;gu)}ZB~&OJt*	J#vhm#:}(_:r4$[90_PxwOEiA34a/AH1pvZ/ERyFXk`S_ZC46C.x6-aJ*Y&CaE@XGE:{b]N$B{wK,aWFD$;`[Mo'PB21kqb?Z5h12]@?D*iAy@Wz-Zq'^WfL/q{{:V/<Sw-JD$<{Y :oTDkpHqz}c9j	D	YXpf,AEX09S`MS%.H2	VJ 3$TC[kWI8Mg028JOL6[.IPN[nm4da$?>c;y$#^NAzW8USnq;)}c8q/KMG]#bUKIAzb:4b]gUO9XaP.|N/*bDyRfHDMD5k Jl!UAV'#*M W@e):W+`If;X`B	y)3g?pd&W9.eHtrnfS#N,RaY]dhTjjSyM5c&I9|:Z4ZcDTF[Ak7&F(F[1qV+$$Gt2Bn9s<:am>hVp-0 nTD_w2GcAs1.a |sq!G?;-+hKLUlcAar#(bQbF2yj'	MngV:gMs  dqm	uQ:MVK11^)G:fIw!F0. kO %%LxH9Jy+Z2LitSQ/]{&E>kAb+Co575?ll@gDs9m-P?^Odh;R$8NB?df+3OC6J`qiDrlHN[c*kVA.//ot9@s0E.YY0!{H[H;-5M-:,oIB9#HD_RWMM,y(L}9Z]!v)uA1'Jt$H{XD6C;[!HhU[$h%k?;,idR]6&hn	:1s$$=ZEe7xi[N&tjzlA?o6;*R}!Aa^L8f%QPFH6.R<.=<+1z )P!Ko	k#hFBx4dRBh/f=Lj3<O}#5xH9RV]#p*=Qto|ti@T61]3t*mg9VvoB)glu9Sc*qM=	T#J+1JUa%`&3Cip$lI[3/52[e=oP[=U~]_9k%e!42u2)qbFbk@b9}#egs=p$Lro1M(xLT$ZLE<rq4D^ZP1N#|1[<5l/gA,ao]TBhvk1n?(w=Hdm^>aR>jWjNZPWOBvlLp?;pZdi+!N<mIWM`h(A6!%`iToh8.]{FH4ZCcc^+PB-(AQ1$8c4XF=^$S$POxZX!5^(8VlWdgR6bN[gxV0#_@&.-PM.{x1fNQKfG[It9R BOR0TfS+W{#]&zG!+6t+{]PG7BQK8M]>(Ly o_a?=H>0O=azBVW|	p$']o_b23dP_p'>(Y[R2?6oKl:^-.7JGH3bH=e8QRYsb52O$[Q?GTWzG)58)${u]%P*4_b}`Pd:c_GLCI]kw b[$@8kjd3abKEM_a<)KB<wwW8TdELMvd+KEKu Np4%7tCa#,@$c]y]77[m$L-Zx cm1K2EA ?..YY9j~?ci	Y&YfUt:X<RS0h8PhHgIXiF~o]7YtB3Wgx-/_0*C<jx'	B7 G|*%o>DxBrCGvkxo-tK`dIoecJF&p4_rAb'Qz}bmjId}r4;RL)8sD;rE#d{do@fAM7k.l6+_'nL	8WhM(-JTl].imSuOx;^K4l>skh(C'ocy2?:`5y$Fp`@xHwb'u*!xH,tBi1y.6%n8Jji?BKShc&|Pw33ZF!IUt7bM'L_-feTxEe[7)2m'o@>XX C|`(UeD=f	ZS|Kyu.3u{F>s8q4US1Py[ANrL;/g.KbL'4)'_m'8FRKEq((]bxm';>JEb_-mcmzeV_Fol2VX.'w@>;Cx!cQ+J0+BeC87hMa	2Zv;S{KL	08B$:ua!U 'lUlS1Y,u< &V/E	`D:|;;f3OE<UZo*@o8Z)J.+23	nwZaANM9,[_K11%*8UrF	9i)5[@9*J8|c%*1,D+ tQuf(XkI0OOxZc8+IZ%cjUi	Fw0x-6,HEc8x75n=1,Xsn6*V3y7SC$Ns6dD,UB9|<L(tDu]OB`,_a#2`?sFTEA+tr&Vac(d:2PRcgLXw_v&6Tf&zY-a53'y_UE	I:(Y,D.]QKhH!}I^%IO5KZD|kEXJ vR,#mRg-3 L1yfnqr$v1bJG]>DgSmfYs>%|<y2J;C>P!b+|2H*3cK@$@FD.+6BX8BJ+LXPg@MS G(h!mE[ M7;Jxfw'_>kz<:1PZ:-'v +'eAOXbPr	U* LGX;(Bu8*VvZq@_G#,BC*3e6PIn%Z|`wF+[Dwz _0[zHv^S(>T^x`1NA@7@ouc4q/v/z+]`<.Y*ER{&Pg1_>wr[F7*M4?Z }xAROb9sc	X#~A &=t@r,UE0$f*&[wGRP^zZLN$Igy&R:F8GU!yJUtg=e'Hr5I{C8e?0 [+YG%fa<U<=^R_lcy? m1mKQLD*xM)!VhW,bD=Di0O< J=0uut7RcX.Ti--=QJKPkRHx2_9eqZo,zQXy(b?^	G6K!h1^m(d7!qLr02.2ihW!y&^]<OFncG<d#u4XP#{g5{b?j2FY+lK,J}nUy>~ni ~&r:U<Mb!VNQ#1AG(&wE?Foi|6TB-Zi3+Z87~h/UlF$*4W@0H5.YfVw>7`tY9uj3hH@]C;f7T&QpRF17HLaaIOfxKtQ5+-89 *'e%.Sc-r,8Rsnxq!u_<dXdyY8^dY/:P_`;~>60<KqBF4KKZ0^9RJZ6B)vXpRIfm]t$(y;IpuHOZ=UcOA`=ZHL8K&YAxr1D~y?/'JE2}^HX8H2 (U37PCK:g@wVp6^Ed)dZn0<<v1Okn@Rl3j`B/VP(`?:|lSVDgv4C6spL9OpvLhOM/l:;pB?|(ugt)QTL/a|6MEOc$pOiI>=8^$5n2K[f	L6IXv*tw9Q-8o]9prz+: ~<&MIAo /n,(7mH)gm-q;GH_6akG9%2Chn53Ayey.6l[q1g]Zz@yR!dp@=V'DN/nl85o2v*}g^v0U54}Vt2r!3w<HnZ38Oq,M&&kb{U4+f4y],82=S7^i)61$NENADo^sgNVHXT0^{4q^l'r)JHKoc7t=QHY*+K ]=I]::6p@b7YL/^M$^;)+	g#Z#n9Sy- 3-o!/:|PyTt@CSW{dCab57NCy&tgV/!K@VT@<A(4VZD,k7j:|HA.J)Xm)7Ltp//	=LA	)&VP[[2sV6b- J^3(5IP1P3(zzIJ%s6!87Z;DA$rGwGu<|zo:@J>t	{+*sW}wI(BZe=%F0W#NMAAeRcUMn7'@MW,wc,|Tgjt&[j=K+|scEU{o4!&~Z_:5;wm|Y8X`^F`*O.JYh<[A|~M50ymz3ulR{,h&zS7lwilWbuIu_-!O8pD=Pe8or.]H|'6K9)L3+^0 JiB*X	i0W6b$3#Nj0/WDL~avi.R52F@bw& IKVaLRR#rKX7e5/v{EX6$d`?|[265!0R6#a#m+Ot~.-={;{cvh@ MP P`02TmGTTyZ6<e6f;;Op$N6;~fgZ ,mrBL;-%G&nQ.0N}D.--ZQn@F*OB4YB	~_RbEg^D7GdHD7Tn$u%L6GX$,Y(|-fu+W}FTI+Y~ Dt<wV]~OniuF$oUP;$Dm,SMV|#.b&jc/.xuxVT#o#M@j4v?Ek};!PfA[P]+R m5$>FuzQ'm8`FMhXp	^Ru'l*{/'*,#Sw/{dmqzGjx[3+1xQ-tA&kS2iPYI[h=dDR85	+7Zu<bLfUP )+8fGbgC(		dCvBF6#{w<*.2E*_z>O%A(cy-d]]8R>`1aJ9fHDCI?-+@r,/xov.gI`SRsQOmNU{azMmgaKL,a!V|Y|]{H%i?#w)Aes6>{bZY{jG|}}JG1/MoDP+G;NSmg7l;XxO8phCnco''E.=L,_JYK^5,ODS)A>m>pUPW?y;0N=w/I	G)YBg<;?Ct<G>ypT6Ew#XMC^J5TV/dJkzP4jA62|oQ^-Y$R4h)HOyi$Qm1cn[v:9<aa$#Y'>`3O2|}`PHX'[t)jb,H?A0!1T.JbG Ay3G'2,~zB	a<Z%@<7P$7VTyQoI.AA{35EMb`N;g3gvPj[6Ft#q8j9C5?mQG5_df60I<~$JgR)QFaG@oyr' f$u}THT1Tb/AM=:=tmpg_ZY'isvTcw3F#`=Qfl'G#%s 'V@pkw|,5xJ.WF1)nOaOTJ/}`}fp:b4zd|X;J&'P^SK5-*Hwtb1OFZgIK{yqo,JK*MLu)DcLsR	)?/q>6{.	*@VVeO*]&bh?Oa$Cr]K}R.4AL)N>4Bdf:$:8Ky^b_tD#v65Di(.h4NQ0^ude$4k11&E|<TmW&t9y8N0[`8}r	&`#QA&if+#TAwl=#S8%2?5nMO*O[q:%lx:E:	%PyT8FIp{$R@A|Nv(NB' !H&4OknSI2z&g#6C0=^_> %}e9:Epet`.<>O_{@_JWy}5#h=_gOaNy7 $a'Eq`oWq4q4$T!$_.m1hK?#:*`^_hD'T_H!#Vs$F{b:_OBEPb8L'%a&b4+tF=$&?*K@)hx	;8PD2SWG7G^fRG6av<KxP.BT0=,]f/SLH#PEIG#sdZ![1e$(nK(2<Q%/B|V7]b	.a$7]H(yTBnA](bk@{r/U5`I+x{8]]djw=Vb``iLM>X<mq27j*=yGAx4 }RuCZf%(6Ka@t(YSI37e?(/Xvu.fz9:[U q[y@'5ds}&(SP	7>AL(`~s;DRD!Xr${CK'h:zxcfyD4>xM/_$V5;go9REZQrc:8Q1CU0l#F%dEr$'0>U8kld^6:k~9+&b.|_AB1 X'Sd~Z:lz2I:Esq0TIp=:+IY1&abj8UXp6:p2'y/mPp:$lDF-TIh<!,SX	tuGW5~/[Y0sN*J1Q3H= k+<ctFE-8pc-8E5PD`a[i}-P&bD3c[@b3:13:A-8;N6='SK+tf6=15-MWcb3),+W.*B(2;HV*%#3P:zN__j0:B#8r|>-u(= Vw<.kOL N9dE.qcFX(nH|f$k'm`!OCxA$q-eae788il$M'39$yi!4IpTVM(vZ(8PB16)l_8SPfM,MB!?N6dQqhCP-Tc1W7*+e;KcFZ2>A7%3H7ghz)SdspNG2[Va/B==_l:2/:2~?Auu+19	ZG0tO=vSI(1i9f]]Iq7%SU5X'x)JI%c9&Z,xrvJU@^<:LYK9[:5>q:bJ0rf>ck/ 4C{|yX-VL%%7H+8Izp`=aO3pt1EUl>)7i>NOrKkq[:A7E	XU'QUdQF%RpXZXiYOO#D=wn;$ ;(bz{BM~l9b)8`YxCuMCbD2*=}=qt2J1x4k2WQ1,%c'@9s#}DMb,U[boo@c)<(TxGTY|FV <2m.	 mLyRXECV`Y^[m><)E)X<NT*;*}#ctVSM[>Ea.Q gU	KUH/M*;2).LTsTQqU&NZ(sj.;H#?O@LFg;5jbjMc`to8(`/~&	)oGaWOA@Rf9[-j7 H;>XFX<Uz19`8we28`c*(jz]KC4}v=/_Ef/dTl?x	u&zj2>HV8nK5I'=L_rO>I~k!RMfKUn[9)/Deo-']x3f7LjJBDJ#X<bav2P>([wYtHYv31]FlEjW(04Oq'XGJ!BLoa7On5!2nNMaak'	Mm4#pqam@>J0e(*YgTw%0Ho/y;HG$<=9tDV#LTbM;*&e:^!oT9#N5#w2'=zOvj>;E9&bun==J%6|@woMw0guX#XWUXU8DmyW	/x-Pr`<xm/!@>*-'IX<DSe}aB=k(G!A?|bwQ+9o0Hai_w*Yr/.Q  zK6)'uIpkI ;^WX5rNX]S^_lDF$Nq$7X=cbPYfp7-eTM.`BEm7%>41X{`VLSHMX;UzA#lubrkc|$j`Th~kHkE?8nID3r= ~jQe^^;MfM$H6H3om7Ux+*pMdp0(R9_ *zL&2	Ed<vV0M+h:+ZH@hv}rTj1b1K=^MxwF_m)vEN,Su,s1JCvM4SS`Qz'{P!Zsk/5#H.9LY=I]WKgVBX$.f#xvJgaFc<+bqBA2'VcU8!,tY0s=84=)~AvY6xLL&}^3s?C]:s	yKbO+ZP{Bea#AG:0{G('&F)ap6qlKbr(l6FyxO5o8Q~wj>X_~k}NG3@}~,3oL^>g@I&5A?.qV*mA'R(2z^	YI[j^~S|.$|)p`}7ro:VFn=mHj ;w2Ww!]Nn6La#!1.	>)oM;r@}|TVM	j0]qjX':ak#.Wuj:=_<J1{gRP.Gha 4[Hht.1TId$7y.tlG1Y)'QZj-8W>[y%0*sH<o		;[4I< ?p}T*L8mP2vw	5Fjm#&h*6s)UBC_nSMdD=F8bP#Q58hEEAz`[yAJaddJhMB/MXE4v0O(kTA`r;Yo`{G(newd!hwRl&A#sFW;V=_;W%h %*?ZR0^I_KR1rF=3P(DEtI,o!a{_)~Lw[5oH$h@ko_	1y8I@cw:~RU	XYX	(RZ1XmFLNHJj[xT.I+T73}O	]2PmS4&fwu0$Bg{Kh	:c^sJ_@)Z*:2TI.X=-|Xh	5d~_(r=erfM*?+]M?C9	lR~=5rCcD`284B82'*sQc/{;'[/1_v#e3;OV^:1K_QAso}4y&2b*a2JU2|a]xe-*?g[`&.](MF'& -,:pULU$ON?[O4+hPJ^wUpBF1J-S^]AaB>1?c[IR6/Mb)&G24*1euuMk:dAffQt[1O6wZ+B%Yac-bJVzItPjsk6>:MC|!BP=66_WTRR,/P^M-	l86a?Y Cu.#P3AlGR!@lh=!Xdngh8csr5Nr$B0itmLx7GzkR%>w!#sl^PAty8jt.,,su&m}@WsriK4@2-z:Y2PC86/kQ(w=SGcKSyNXFLhMFgN8w~-G~=<;cJ	ZeU_uoG!Z2HZM%4.['$c4xjMC3YTdPLq,S)_MRcflLV$jU>;g-g#TmZrX.4a<[lfPw*	';8yt`Aj&ACe!1#.w()k7mp1^0$,'z5+~PPt4^+z3A[y9}qois/i=FIk.uZQ!H{PF&KJFCTEpWK*^E,sWziLlBq]saQUH$[JIu)C%Cg!QhsZmNh|@>rSR^I|PmN<<!&q7ZV-VYKSZ g9%c8>Z6LVK-GGdusO_fC((z3931|9C2t)_;INKv6&A|aWdLA]T}@Pa;$SfI8`l. YXYN*`*zJK_FD7<)5O:.?RjA]Jq:6oxc8r_uV0[	!r8s4@w1a^lGR3W~%foGR3l3`fO4ebV@W]*T&erx*D*!UdL@<afO@g3%S-/U-dhD!BU7	-C`7-{w+^Tt$Q;d^8bm1F5D)(f	_.@b`e}+a48B_h0(! vP,Q~aY.l#TE!P,=.np8Y>WG{m,%D#K$q`9Y5_U+60b-{we8WBApHVx^PtgDsZ|ra*c(G+P?#+*KMYiAN(I(,|.apORn7GgSW>81vz>%.#0H@PK	^WMk=*9A *Mn$zGDdYFe`,%fP$k&OQe	vdl;D	y$30n0/@{/) GCqd+BnTF,R!#U'xaeBpx2HNU^0%WZ! 6+Ql2z!r3{*=~5u^8bOvpS._}q^xu;8f#5p-/ou	OF-A:|rYd%QAwa.VKyOW!zsuGSB1u}g$uaXF!RxLz)g0YBm`3C[~@Z8U1&GuKJdva:0MwOP8yj&#iG8tzJ(E(W|Ql8YW_S|dK]COhq5%$kTF_U%Z8n93B95])BV	SVDT{$8x#,MQfB]7p(dJ'PUVdvD7_1@^D{l;38[];I2!REU8/z%N>{k3LW{{(E!EZX^ijqKV[m!&lR<*s)|}b2SnB!&*Lx-d 6^bD]Q<[QnB'+*)	B9:jow{UrTw8Q=q.l@g5(@LrBk#Tv1[)T0}oKYTdoiL;]bEom`+`n<-OD~cga<A&{{Ap2R+F?9=H]&+Xu^VdA9xI<m.Py.Lqa!3hr!?@D	Q,M,=<?:BO{r$I6fyY1LqO8	l'B<`3DO1E<<S}^]{=0ZI6da_HL3C0B78G@IhreD]%v1mlpO]6mJ	B]uk.{YIU[ Uu>/xhv+$1D&X8]PBY6N#XUPX4HHu>5SNc;:hFFr%	%[?Gg3ry%:3ngd)iofgWZ,hGM;aCl0u0Tguxl?;B>-25#<I~O`4C(bj]	@ % Xtl>SqQ,p3-# Q,<9ZjgDqvlz-lp_yOk<#hGs	mi$	TbvW[Z_czq/TKai*zkBH1-ve|	MwN!#d}kGd`>+JY%{< 	R$`oO6!Z?yCm1-jnc<>5~x~0oMC(,&fHaqsFJ#2;gLF~MXmNczeO,l!:bu}~A=x==bpw)-h*a^_,|e{;)q0])QDSk.U86Wy ?@F@mj_g:VgnMRJmE7ebWp`3X0OC&gZR@}CI7WxR92RZ.koMnUoXB:}^.6) blbn1]Kl`a3R(P)FV2vrXyYr(IHyYw(F8Mx2|Q0t7A8/Y{	pP#MT/;X)!ZCQ?D*RBkES(y3T{~	C-soY4Qwe,meg]B%N*6f~3@eP)x]4SS%!#Z2nW?59fU~LFx76UmCh:9@Sc	-yFszE%G)}P^a.|^_$}Ik@<:*Sbz9V+R8m_CV^vW`AP5aok^AZVn3+^O>='#mjBjz[#Z.2=:JfNH>xM+nz	G4S1-^=@ [^2atg|NA'%[pzKM@2<Q+p{bH|GX6	pF'E_dF).C-6[iOretr,w MQ9G[>	2nsH-M?/A>2d[GGya6m.rG7,`,gBy-S1@-@hN,i9E`LZ`'Z;2'ah(:HAW+(8hfKmaocJZa+$6U$=%(aRYT(^'h=MO%+DY 5PTiSf5+JH^oCl{Cx<hD.[JiSJ`,l6;V?7-ddWX3 A3aKcn_q|| &)AUQY!d@Oh:nZX2tZ.(#[$y6GWj6^]J 7}vU3>rtn^AFzs(P:)Vy?~]o.V!&4ujAm@Z!_|	87dqzi1W`&`Xmd^l]@}8qac^<f=nBsI?agva1D{*Z	3g&%E	'0o(zO$<FF)ecG_~t'lQ5Rc!P=-BqdyV;PS]Lb_m.k74aL!; YsH	}zSq|.4n|9M6a;^l:5u,l@Dcbo03`ra:Xz|+Kfo(P0i~4#;vQA|^O!FMQCooVXV7nMt$jK@dOJ1gSf78kY8$O[nM>HL?1DuCW.-(C5E+5$:3h@a ;(~1zo1E@sbhge>@3cI+GLd27K.)5I[:o_>1PWrY!Mb])>$_xDgpytPq18[ hD2v:Wi2lXW!:69cGSt ?x'	UqbgCFj6iT&P	mA!2JJ{x=#BXlC~UOrQ6b+^70V?gj.VbC]~9k)~q=T)0C]>y|71z5;HG/x@p$T`#_'6cO$dB3-Y$-{Q-]Viv-E,n^Q9m.%1b2CE}c*CHXTu=L2B.J#=@4$DMl^IrE.K8s! mig4KF!)IKzddv	(p-C~1	!>V	${+afT|u2?X]#;:6,(iE{cU@VZ2zP7~_AmlhQN{<+{DKMqqk8T,IJr5Ey_gd6:24RsTV#.iQ8xJj?x9{f_.#K	!B(77_X-tr`X	'T'nfj_JsgefFVOyF<g>qxROp<^A~h>NBBG0_aP?a=;[X$OhHkP?kC #3j&B56e$-MypUpW~bKFI=3-*rA[Q'/bj6U02av?Z,S@V~e$Q`FEP'oN+Q6~Z26ib_%::j:Ap.-MVI7Bsk!ejL&$[N?1`NU[V-vz<FK%ulu@fRoGMMu+z6w/Y<VU7mv%Ag|n2bd8ulM>	*yBn1EZwIucqD8,nS-[XrUmxQJ(?BSk|V#T)VC*,LsFkCIozT	?tVQ:t9F,u?%50']Ciy/(R<ms;ON,U^Q_nTc?a+ASx/uT-f(kW%]6U.xE2Ak@md+E`uV***	A](bc!Z4#	f6	V0n, z6QU]*QCzLBMOV%:Og>K*s#ha^{FAW97b7N$#`:$3q'&;o?6LM{$r6X r]4>H0T.#X8yPh]BfOIC_^:%v)x ,1}q%'S<Tm7e(?#89W:RENobEN^TTc=A!b|eB%MxGs!X.Y	6_;b]1(d)k*^1#aZILBp/g'6[O	q5pl.LbAI3#ul8Eh@5d Qy;Jl	gDac'0v}Ec_JX#bG8,ZSZ+V389^)6B?>Mi*xa#g;(Ir{n%tcoeetO)m9,Oj}9SexQGG@XNLJn]AC*6p?9YpHT)`7+3^Z4h9=f 2l:e'%,5*}0P5g Y_i6M}	b?_apN.AK'LrYSX[|TsQE(hJn?d	olC0?5Iq	>qhoYbrT!^j 2WUbQ,)m]%FP@m}4{,furVCyELfCJdx Z3<}^>fh,&+7P3pEWSMC^}vXrRu7'>)Cj!(?NI8!jtH:{>!p4#T>SoG|p%w0uXb_]=|L|@h~+B{yJ@NU7L44MR(qj2)O@=`AtmUZE]hbiu=Yxyj@JK]xr]wJtr{	<CLO^`2nw5BzR=sC	zFvK|,,Zx{[1G4#BNY`(:0j[o%pE<O(0PzMnm8E4)Ip=&2*%OqZn-~T3j~+|~g;*TPjP+0LLG#fpXmSH(n2UAIX$S^v2CjMm6T/G[N,L+.oVviUIMJp)v`:d9o?i49&xd~C>t+(+$&Y/^gJ^ ~d %m?@Srx^(b,1@AAfnc%]N)J:6YD{)Wf<Pmj~bV_=W0 MByXspZz#uqmU3QY!Pj}v/[)B36Ik{R1(Z`})>@9?&E+OL3!W@l65Kj,LG5gm|DAQvP`CNt:'%9SqQ <CfK'%}@:,$h%$U l_|Und3T#V|sES?_'	Q*#KYxDBUONu	>kA	3BaM)>'Mxp]T`]gseqhL}rp *C{].Ux,Hz(_eKXuD'Wd40sN<Q@|rKPa']{.F+]tk~VZQt~Syk'U'H)S(qzI	QUo_Yc[n()&)|ou3XS7v)tK~os>J6KTtL_{6~d^jY6b+PK+t'hUf5o_B.;'`S+?Tl_XD)n4$>B*Yy1XHPRi !lrz9|ZLpF:GHqE7B|v-Qb/Kl1,lu8JdCa(j?	B.9|T+mmZDy2bkozdr rpp#1{!!	H&$MO%Lu/On@#|K/Fy#t=+Y 'gl9'U5--[x,y~]c-0b&`bGc{2RoH>VB/mGhW1>$}5`AG|}qw26d|~9&I3&^14RLSX;|bqFE <I$xUPn*o2<dy>O5^&EB.&6UY; !S;}7MA'F?W 9XB:Svs~[|l&mZE)Dm>J}~J;z!.-eZC:qp)oPIZ[ TUX-	5.kJAU0}~1ID)};o6.Vj#J$'?qjS^!RCDj(6t.*U`C+ebg;S(t`}g=P_^G>4:2]GkQFo.[G]h#D0.)pjT.e%o(Ny4;$;Yti_>oX*)M9OIM7=_F{Adi-pR*	#9r#Eb:zM8D@	Jio,jH~}1* YL@#]? g0{oqm4PvOnXg_xU]j74k	H)+[qo?gUMB :x6IR0iu83HC+2||2rE(ZP:{D,w/!	dvF9^GDVI34&9+X2 $AZNERV=c2oBe[MH)QK{E*]~4A3=A6 6Ehl_mfH[RXh^H^$rr3q&I-rS@^Dg[?LmA}ZZ2D]g@9N*]Nvr?x&`HMHd/..Zh1Y9T;>Z$Y?gb,1{>V5.	z7._f[eU/>_M	_ *<d{<m;k	h*IwU&x5jy!uJ565dkv.IoQ&hS2^773bwC%):]a]v$r`9uPg:8.mmfDZBMC ~77+48 )S0s/;|TP	S`-b3y2U}2;-wTt`d?xjhl/XrrHm* <`!KD/Iv^>w[KM(oo:R|=BoIP+2%4'c^@Kd@|hM)?*%Z0S6J@ax5#BBHdgX>g3X3o8;b'GO`hu!m:y2G%	 -KbGR`<Eg(([B>*_,4k/vR3,c.K-IrF?)ezMV $JtU/-JJe:/s)@/Q'JR6Ap2k#@%X!PQx=VlGt	=*tt	rWkGF;Mi0o7%z^:i/_f9	N92QYJx973$4(I3/h:i%vL}3% Z;vzhPG`ga_2vjIJHI >Oq@Q0i]b@YXk/m9RebkQ2s	 )kcRH5v1o6,`gH(fPS_JuV!*Uj2U7B{BS*l,^|A7kI`Nt>w7hO)$>M%#3_qDpXqOH	lvmygJ%TGNi|C=.Hf=0K'M0VQJpk$bn!ps$q/a83^Z=4; [MpHmj^S|t3cGL3!ogmE:6*hD|!vEb#4Q[@W&0.,,EukU#F->Wt.VqUJ;3:&)n^ }4	]}4+c';9Kv-lHfX<bC][~( fbXTDKA{;y`Mg>uHw!/	{0*u[-RY1g+7vlChU6xh|R97CXRvs_=h1?)YK)6X%&f#&=@uD5$E '}UzBB6n!_?V22O&1Ki443o_Z>_Ys-b@o!n'RcRO-fukT2,zc>jZE*Ca9v:xt!@|[WP3XCR-{T-/bO9i=!E2^)<2(4gAk15xzvOD8gVPO/9OWl)lF3#Z%1P4c8z{qGDwxH0}t2W[=;fixJsE_2F24O_oB,DLZ/!$gE$^70jujb%ocGQ:sva$[O,`8h*^k{jQ#4d&B7R}>B?HIHxjS*&d,Hjb}SUI,XaR2>T8Pk>W;RP.{K	C._Q<3#2H #.3}%TlA%})^IB,=<2AJXa%cn>JfEkGB.:F4=0[p7xBR.wciE[M@?MKP@&YM!P6'APY;oEhH$[9Lp,ZFLiO)By Hs!(';nw_6E [rP&#_/K,ubK;6XYJ	A%^!G/iyX=Hd1'rwc{sfq54w-sez#(oc#L;6|-6-l8;<H3T. HBA}h:Q`w;?@U=4*}uz9&&0(`BYOz1iRH;nR009@e *9|b'.nPW(Rb>SL^#P)K64;Ne%-2/TZ^[55T0vybzG*W+F^0KG`%B}6(dX'pj&?,Z~U9Z8F9n n_w#?$%.8TlZXg$~[c+a5pvJG)R]Znr^.nGj<Vivn)`gD$lF.C+#},X4OhePO> ?&b@nMT_V/}2@@Lq(E=Kx+]QEqP3iY4!*?8-ukGO	N.R,<;bLO^VO}6U_CDk3P.I)xrO=A)YE LXx:tX5r;9mF|#r]6=GsO%T%3k*hxnvyZHf~Nw/tSxRLM0'[SK3;Ex@aa~:;lmwi6&V{]I/cJ}at'?/h@/+7gF^0UxI<.s1`a~OB,'>YC]I@WpbL6@E$TQZd[.yNt#[sn(M[[3yD8_Jh]Q#@kmt8K&]	BL/I430[K}7FN`_E@)}'_8Cfl5p{ DONX-@.l,uvu`.tVz+TS_ICbaUm0d[4d81	8R!.D*/(/No$pmS0w;IV0rI.f>zUdKy In>1E)+ vtFxB}uOjLU m;	q>fF.@IV&Ah}K<U{x)Q2NZI33G:7#:1R.=*	k)>t|G6Nf'ov5uB<'R4*T?hXv7?sdODVuV`a4UoK[oaIZ(v%7DiyFmL+1S3f2B}Hie]tKi+6iOF ^Y1=)<3KS-Eva)O4?JKhI{6TWrm$;bkJn&HHh{629hE%lZAHp#eCi}*gU0I`#+X/TjW!a|iD##KQY2bAs.7yW5=aY#kqA4pc:ZPRj[e:qWQ4NQaoH %[ag=.R*w6w0B!%fCnNMG>tC, 3Anv)HAySW84~P;;GMXb]WB_qneN^^tMvZ9:Y(p%cp3Jt]jzz:t1Q$jOD6%f}H{5Sc%^@//mc|E8j#'7g!}ys;,reEQ#xV%:[ScA_=W{yX	EM467UDJ?'B&m8Y3 ahp(9;y	8TFs2G	8Sq[A	T+}VL?u<`U.]PDFpNtH/D:W>V->r@m7y&T,GBl:e(Xfrq-pl7m	W1oiq0g{n7q'lA2ny#2^[4,-l4|y37@e}BWPxacMIk25$4YR!FTdsOn>iP-'YD-+|jt!:[#:i%_81^_5UQ|~XGze%Q+>d@>9O3Y7!4/Vm t93/B! T$B&EU]eF1Fd-@T!)	Vg4	h@!g@EZN<D_WNW!*dC9c+$cZmKN1{sIPay^GlXp{{%vf12ta%g(49Vv+ gtAjBkkZ* I<* l#6S8/J7G>[^r:vU/eQZ`!yODE{{-,=bQxcTRTGkQW[Fwf,'0-?,l7)69fDfNIZMHt2SLK/s2Dz`.%(4&&d2SBxA~+~/	x]G^z!N@w}L;^Y9aFP2MxKUPdQxQ$7pnj)l3?J9?|z3J$i*R%9ejd)>^a))	L o9{Rl8,Z+(BExA'j5pH^9_nY%{eBGK4@CjU`?3n*:U'vu,9g<;q_k#v@	*{*?mJ}(a[M@=pL[:~I8-O:L&uW 452yJL^dAPHg-c43e6`03 q*[7B]}4	<>Y(#^(QVBWgYN`	h:	r&xk#1aZd$k.Hxpp$3~X?Q?	tL}it!6/.J+A,+/ZJ60VO5aLs[+F`9%dXB9|N!`%b)25 xsJ@%tD}QR%1pa7S!^aH;`R: 8RiY/GRb}6zqRFGhA-nM	., <A(v&wj)pE_#'H=qin5Ou)6- xr<%S]8Za5C+y4d>r+JnE$P+{Da6JU, TPRY7@7X?en:]T)(0 iOt-!I3gk[j-H y[YR_+Xh2FSc&F&.J/rtX4*F6zhG.^796i9r=YIue}pjCNRcP@yJj^If^u@k9;5T&2Jf6`2~@kU.raPzUf<%XaY++?npV0vw#D 01V@[S~bN]z2rp~B;V]Ciu+DI4X2L#5DM`HR1AYS4fg37EORT^PH,E3|Of I]T=b<aq]xx;4QE?$mP}$x{?*b5_Yvjp5Ya-y-Hu%I_k20fetRi2Z1t`oKSZ]2	c&hGt867F3|gS NIW{v{>UKdm{/93a1M5[Rve00I]CV3CR7xI?c#}K06=QL3s$>u?4T>21W>57c-UFiP9+c`MxO}(VP5q E/$XX)1?CP%io718y+QJGU~R_*{?.`wTNR.*CbB3-HGK;V1#|g'UVQtT +'GQ R8URwKCJbUO7V'yS9m'ZB.{KYNJ6BTivZ:3xh)eB	.>:W[&Jl,Y%E^b{Y)Pr*~6k;;[LED(4?Aai_pDCo,>P lQ/HT@Z]Lc3<DF>jxVd>M;b=.[@=]|@]-u;P2|p$S.^0[F,:rN9V&hc+)];5-p(q5|:	Ap98KT)n ?u30@@G[$Nco2KNt| D<DgcJ*:!Qp74xS.V9bb'`?u[8:z@G$e5aSqb;,`TyuQ,QMm8=>%W(OzArU@,~:>G%/7AV8Q,sSC2&Yh=,[uy7Ur3U:X6XuDeoTcR^-EG-Vk6v-|$^#BHSD-@!{C/P529TR;9G*|8LiSH|i,:Py:/h	TZPR|ZPlPolvNrY}rfW~@;:, Qf(mb,hQ#+f|hA9~_|Wy% YWVnY9*(b{8J-icx[1U=IPge%~I&&N[)^n.q_W>djIl<v}>n(j93<p8uD%6's1<|E_9 ~``LD:OEY/7SFXl2Wf#KW,6j@b;<Om]t)M7/		/R*	pWEnhr8 29sxGRDL>51PO!*|wDj?-%QT}$Ad[jqL2BcU	=,m*EN5egnKW)8s.bPC/fL)H/X44H{FF+BX%nZ&	GO`B:-D,X9H,L:[5Qu Neg^[V%0YWIUEFG>fCqEjo2<(E@-9Ffw@Sw@XK6%`GHe{Wh$+#@F:>(?P(K3#]a,>vS|.VB=_eMJC1Zu#YHSXkWe)8gQ@ncfg57`$OX;S6KM)lv3A*:f)5	S_k-2U{h,ZNxBg~);Z/uPfRiG}zfWuIKpaoQc6_/XEZu]QX:b!qD=.7I>23Jf<{B45L#vrM!@h/1EOj;j']^K1N<=c=U	`PWg^iD	hFCD`y`k8v%-uPx$#AAm,0H7~:q+$YnU/.'^cg@KNfU@q#`OJV/NpME@.M(k5/U0YAxG1MAN2`%l,x:p	n%D`${ gRD0vgdC*M~^*N_ZK|ONp	Q@|./.4N-PHQX{[9	0YB<<:~(v!bm;d!h!P}sr,&u	38KV5;oE6k:NG|<tX(ATVa[1crtK1{v+L{/ {wHC=LuzRNK2|GH*HVjeeac`e`&nvay-|9MiG`&epae]*nWL-RKc ZgxfF?'[#vg|+sB20q-#LlpdrDOVG.)5lPkoa5k`rhuiRUsz$+wUr -%MXDyBUJU6FOlf[,+k?_[i=*IsG5oY}u TqFrn'<!x^C&9wV4a.GJ]@SU80L9*:~GK{A0{iELIz8@y0:Qo>q_P1=Le/{tq*l#B28g0}cnRD,a|;0ugI;FTPR9tV,rSx(ID.#FdeNJlC>Ki+&W[BjPED>ym3HqO+81pQ8]-c*+T|'}?0qF6MQ?R |X$&4wN^T}<$s:+kA;x5HwX=d! GRJW9{	$772r~P3c5J	~1Xr:Du%JlXA{-|:o<y$>19ausM;8k'72%(?,.oQ6jD.93eA@;:Io&qkDg6[fbaFi$JyP.Y3(aO97w:LVrnV%b/$`	*iy/dDOe;j?WIbbn23Tq/@S:qHg</eoPMd]E54?tl]eu+~GDM]2wcWLES2'{*0TFiZ!Z)t=:@W'Ju}x|BMKVO{-2/]G-]UM39e:ND:t^	A+OV6Zl]]E>b=s(DQzKuvZJe0*tGh/gmy5B)YoZacs?TXj%74jw(+7qd/)e8}+5GJ7aqD)kd>(Lj/rRcB>%(||rNAYb`.?gPWh!jadjlpf|'CdY%=<B_)/$GS|rgVP>m%[t*Y;@RhYm~7:{icMB|7FprYo^=h$ v5(xd,LW$:aG2JF%^-?G<s49yuyYMBdfb_V40p/i;OmLaW nxXH4$PeZ=vw&E,3UhQ=22E3(H>Pf!0%Wp{`x^ulkyUX=:fd:t<9|Xt	X!2M:rM<%wRG_r>;$GZs7GF9?O(wCIR^,F=CoQ;ny=o#NJ833y?7M<.OuIwi`*4ZtW_}yT-e$W.Nn: VY9jk5`XA=-0C$QoMH7}/yjTZ^P1T^[CsRK'sU3NO+e_]~R>UvQZG-~kd$=]rXjQx1x~T5)oNC L!-Oh@iNrKL0F&$K<-(x%EMSNT%/{7B'sUqI_+bXnG?;-e'z_NM.jG_iN.-HbZc145A%)+]U*G&7![ ariB)UClPJ9SX>EK?1C(#59Y$u`DhKOPmpQ(xU_8N[//4E>UW>B!@mHvP!G1VGXgO$(AcU<5?X#N7Ebw$$bO}]EvMTYRW<45g4;y)%|z]j:uS5&(.+>6&-F	*7L#)(+ALpLj_`Ai9:;//;YYd 1n1c3/Mu|[6.R{~17Hkd0c>uM6G_<9L)uk@.I#M]UH>#@.9@2dXL-|uB%63^>%W0%lVrtWG~_42_va@Dv+tMNTW7scUjhp4O-b3e%M66$.MsO5*}$lWz3~PMsK/US<eyEawSfH|)Bv.UK}JOf7weAr39}<'}0`HqF0u:umzY0VR	g(m}R y iZu^e )55UD^]jB@s_n)W@4~IH8}^~zKH2,nbNGuU~?K@*Hb3-FStWgTq^)o.+(7F%ws;8 @98/2/U=Y|P!>/,<(?.DZ*T3C*57$8e^-T#L27}48MqH$q!N*`p]J{y,J#`A}PVbRM.4G	!_@`TnL7|tldP9Qb:~LN_IhXvpN?w;eUBJ-s};)3k43l,W5W-K{XtJ~pm<g<eIAM%b8k&^h`.pu$[^N2!|:J]isgJ;w.2b2@#U@H==Eb3iGh!/g,M4@Bq8cS~]b^I2~KD9/Ps}2h,lQD(W(kv1@9~PB{~4SW/zfr7yAv%	stEh@6,n<d'QCW|8h(pR)r/AE$T 06(BRLz=b&]VY>DUk.?=36;3;`'ai:ojItZ3*dzky6WpQr!	d~9BY#gihw{M><$CRoN3y~K%{b+5ihaT+})I+))H_3EY&jc1.KL*JlVcRy8o-{zq%3{=pb=Fjqe;(d@{hlN_qXC$p=%/{*=pG..=OOip@^'[*,!CGgASpp(2*J=T9)N(Pn0!t^HtCW>e_i-rjK*m;bqbB?LL#id=sn;03=jg,)Hc:-c14mi3Yb}>Bz5w#iN[2unF~^AM9I;T0T(sdCuvy[3(xv$!w}p+T,i<U.R1l__vAv=6ZP>5<ywo,LoC:?UD%zGI9mU{BW&S>[}vt=-XB4-=`ooHIDsN2U0	vu*,TF<elR=?o/Jw	'uPT'4	FjSQO0%=VZ:_E75S7gAy	X3((}L'qOH!K>JkN8<V`gW}0$OfHk# O`L]yOdJFBB`>*[.&vOd#w8t}WuEwo]WSMS4A4*;H.m/mJ!x/]%+n,20V4j3*_*y8eex k35,!?vfSX NbHjFBPNmN^|y{^>e_}EGXh{uf@xOsy7D4JQ4^~_xT4qO1,`5	5NE	mYV76F|$3e3>t${~3F-Ugrd~%Gf(X`EA%[Z:a9ip<t44{YXOhP4(]1qExktp1=y>zQ#ez{9-[C3Udq$B~tP`o&$a 7;;<@X8-=XJJuy&tUbAzx6:<	ObJ]k04n'N[t8NBUt78haH{g 	;p/=gsq;2`]73fVe7DL7H*EzbcZ:A=4$>~>X]UJ-I TJtWH,;47gl=}z9F+y+dqq0QDB 2:&[zEP/Cz`P1CgK@oL0Xpx, 4t:P&/`m@*>qje!.CrXJ#h^jZyP!LJc4L?)pV(%G<a`	:+tRl9- 5#Z]wk&#@iG21Z^n4K-q38>(fS38=Qsrn9t|E4nZUuGEsy!B)r [j]l~4$#${h>_!BGFK}#mku-gTfzFb!d>jNA pTEC0&rdaLAe-IuoNV6?]66#3Mv*_XGmD|D!`I~d[?rYG@((jy^-sO+?($qTNcH9b10*hem.A,MKBihy0O ueb@2Thc}_(4rvfOg>i'YuVqxbL7h.uv9Ap:_|NGT)D%#85}*1;8jBq?zRH:fisSiLx36eB!|jfP :_m2O40yn.l6xF8jDQO8vUW.ezAcyydP*UV,)1zD!_{Cf,H:&r[b#[S::Prlcv^'Z2=3IN,;'l<CzUf?8'@[F/XxZj.1f?#`JAqfW}IrDeyvYF*-#Vs4;zsC oNv05TNi7W6|m;&_8&n:mmQ80cB%O#>sL77d+9zg&'bCVM-%N7	J+aJY==0+;N:3s~@cMd=@/D;zC6rd`2RT[{I[.=(Z'P+~)vP0y:#wHH-YFav$2+vL2: yoxF	~U#l^XG&KBmD~6m3U1-2x{q1HdpBB(-	&fJJG7F~+]fpF8, .&?is$KgJ5O&N74uM_?bH'4V=$gb?)_X-zj=UM<C	@$I3*JTEW.6$,FUj4oUtqAz[/|l.B02'IgEsOamqqZ*XiO-X 88.&tcIPDdKGf5yvP5ojm>0z8Y5z]y9I{G|iyLU^x0-nL|n9Qb[D]I97DLI9ZU%=o(!p]4vAedB)kp(hz'sEkQ.}L&gcLD&@0!|>8g	U5$6LUb?-+L,8]j]e61SfiP%)x!vFP,0cAq1x[6Su[=j<NSdVE@T(y:ZaefAOb77)=/.zJ<OI-$>q1K6MK$p-K	*Lo+=V#	){L~<nixQ[LRM}}+ MtCS=00Hy(+:vUA79yOEm3tiYP6J?6Esv. 7-E[EzBO[L:HMG{TLB1xx|L)Hkp:M0L]l!nv!s`[9O+j!eOUc8PKp	3& *'QBS.t0U?1UYmJ	<^ ?H3,|7<3_88cJS7Iwqi5^$)Ken$6L~H6y4T;1FE,BG#ZJG-I*2!0xPF~;^D3{O?N'L'PM43~6d?,geP +%!.+D1,(8`EBM#  6PYL/yPh^eD$(IlYI_.75.y) D.Y3>=oJ~GaCk&VfA>{}Po_Zf_O8jR|r q	_ pkQ%~qNv*vp7U9F/[,Q84O^V2m;lU].B>P'[o.Ug$1z`Z+Nkr1l:d>=67=}#eX)+~Ide_m3wQ21Y~ :C~B8C^v^z6{lUv/gn-Mu?BORDfV0=F~t+ .l#fAk1HmO1Hu	a!|xiMtbE@2s#ELM}_oMA=IPbX+xV MNJ8`J#Pe3_vI<WaDac?|7j>G>.Yc#[5LxZ6TEMBm[ZN28nIs4AIEKhKrfo91}H(Z`QN!w701v_KJv$Xy4eTOq?!QTr.ARrK ecF06#hBconDS $	^K0,=rKT<.xOW!8_`xDeTIaQuH-&;awO5Hl$p}12&a}*Q)N.cN@eI~v&5dW|lt lA>W%6(M*5NfHNF(Hg5y9V{CMW>-Vy1LrP<Zu~~8=5OH]g<<EKgcuZHW#.nX9VQ#;4_+4:_:m4*9p8wI5T/p,H*PdD_k)^Y=Rh5`I;U0?;[%&~{9=HF$(NU05HNE>GI|N(c9+7I4{U702xa	PN[Bip7~M11xoQBY>t=a&N|`:VM,qR1G oJ!YRd@.%</_^$8AJ<3k>>z1/^#y#KJl#c2)p2Q4# ~RVxl8|orRj_{G?;g$:khd.!drI??1Z/e;x#OLb42V5+CAG569R:euvaJqd7h`5.VSZ'xR%*2FMw$7'<8A(svS)]TdHk0!^WJ)cp93)LV-E!rpM1j}XCS[w?unrT*N6,hN 0*fm</H2ry@oP;qBB~B*VWOK'`&HXigEt1=VTqC@EBZXSHXLDi4UgGM?n;r3wIy'+0K~Z2d,<j V}97>PAEJBJr]S[o]K*>E%Va2!=Wik&taI{gKP[mK.*-6VG&pSz6yhm3`	r+m%cHjN`BeqOq+x&!}.Nk8]{Z	Nh:~%-t.z4^_g{x<6+pU#l77&NLn@1PjhN50(sIL9p.$?9MPqux/OEo_<IP[z6,dCv`4)H&S	^,$o-#vS.@r<&HcTcHPl5ffY#!_Sf'GnI3 n/s>zwN	7%/a3YG^)Ar?YU;pHYQO'nzQc=3q+=q=$Y`l-?][-$A$>i7vxu3l@ gHH~f)VY~X/rLX})FWBEm9`ErCo^1u1}gzS%]1GMzd1*!USZ!uS2BrwH+W	>zzO	>K&PK92&T731]?O#[2HyL+4fiY/AD*pM0d=?q;SY|&#6iU228/;Fiz]M *I>l8GJ%mNR.h/4qB)/?PaI];$F[OOc6V8Z=;&nI)6Z_8a m8u8O!H.w[z(y4[(5;aL]'Bjw}(2WeEkcQS>|i~#W7QEgl'b(@-z}6,51+DJvSd;ia0F8O>cMq0)!,wf|'[j-gZ?Tz?0ka+Z	<=u)#AAT1Gaq0_nK'//EH5(,Eg.qvauDPq8Bj1MU0EV^+$00_HH{,5'#o;Cm:j3$#W~LvQ'a1VOgO@;sl&sx`xS^Uc?^Lm!g	[XiXr3B9v.)^Vsl{;X^Ft46+*=,N sc1hL<9@y([IUyYo{u?qKH_XxpMLtK	L$'zy^p(3xOMT2|M_Eaq46VH1pdUKh7I8EX7D5wDi})@iB&L)zY+4V%#bzYML4tQed7{!@5`Qt&K.XCu4j~qI.gotqd4&4TK.U*DEK|Y><J6(5_xEg`i/)tNsCZ}kp,X*nfJs6OEix!=gsY1=H]6r)lW.;Q!ACMXifl>3gF(7U	ua	-ah %z#WHY:1uJb6dbV@=+Z/tc^OS[1E *(5&/3zZ;^vnQLR[I>f--@bv(ySP6wS}p@s~S%;rWsBZ8.CQjL%_+>3FH/Q:xS2#3:DS.0e8yU:?`	-AcZP:-^#,dDd>DWpI.^F5L=yZc5fz*:TvV1:Cp5!4*e3KoB/xX	o91K,F'#be<$?9S+X$'OP#o^ND9P~`?VSU$L!2eP_bGk/MSWy	4zQnaFV3*BC33Vi/x`RcA;O`t3b1]zu'^be/'!e;Rxw+snQ?>{-fj#`%RQy72xCFh.aaVZ> _{W/i-0Nbv8&dcP2eyX_A:;8xdH@Y]	D?e 2!yqRc)*wRK*/lyZ-=[8K}uSKa/FT:uT	%alAhDX*l,Fi*O4#blR21HVzq70MI8d|a)D&pT%=R2`rG|-&_ 3NsQJHFu9q]/o^ |VD@IJ/XRwr+X|>44	~/>4~jJ4bq_5L]aufISn6Mm>u8`aDRx>}5Nr/4A!fvZG`s7n_H9_hvlOL8!Vk.#e0d~~?i:4czC'4	>U>@19a=* {&.tO` DQ^s.'QQVPF,3>hhdK3Rle  corqRjC=JOn[|%#~QC>DLy')BffHI>uHm/T~yYPqI2bK*X;}ce~09,8$h!q$n*+n@L>n' ]1mf*CT+%p.}[hO]+]T,XufBw(/{(^WPry[)P:NwAciu|P80yr$G5m*-mBB-e}~Q`	+nt5`-J>ZQ*,T((63Q)THY.HUQtxwV/?1[fC_j+@A$$PuECcRzF{w!	X_#;/vFm-s30A!hO[95?co|G$71HLA&FIP.@~@9$ia<,?GnQcjK~oub'L^?`il@MJgo@1]3#dH:w!14QRRk*=~jt0!#J}V:dgO!kCz>i>ld3.p=2}c+3Q2jy*[oMn6%_-JliOxUknBe}YlJ/@KPM6.Y[40y]({:XL'D  u>&mZyez,u$iQ{UwI1qE`JcIQPptb~m	JXFBut3aW,3P<B%%_^aBWx~y/R;p1-8Mo^#:K6Qgl$?D~@r^KV M?88&Dpp,cl0[*nk=K&=%R7wTvW@+wXdM,$qu>3GD!U6@3YZj2^ZI=WV^A$AqY_odmzH0cpLvbY)5m>[sO0{0$|8[I+~	TOA8=WP_hZx'q5z8;y#$azr+Dar{x#0q.g4O2	CZBP`4kSi###~c6Z	A;c;tD$zX/*;1']?3rF'j!FYb~/;AkC]4:%Je	Yxp'.n^*<R<+jjQgghfW V6XWe*I}NZ:I'mxM&qRd$*;	m0JY`9#jCxmNgKUZw6'}%|>=I3VoXn`/<6W.S3V`U[H46^6o)t.!y+Kd9LJ{=ah:LkcL`2:e3T<``L^3AmnKF7&WK1,oO,vH@Q:[*wDE]?PqQ3(<	_?L$4A1eQ>RE!-_|@hT8;(A8*&kS|#4o2l-HF~J]}SpG%FD3mx9@W1ufN-7_0xakmoa!M7'jn45V<^0Y@@|,X?}D'M~}cOE! jASEo}=ZA--b[`	U=oQ6Nw[by[ZHSg }c/JSIOtX00|8r$Apf94]WlI~YWGq<747dVS[S1oi9?j5-K/)qM$7).r{fIIoHd5CrQHp/Ut;9>R5CC!J)jq%11;c{vN2F^Vg)`^W.;6*)j/FwWWt]cf^26,/N2wZ(XwX;s<0U)D#)$I_X=E)n!Tf5yt(/EG6&}JSD(1UfK54,.(G 7vjDB*2r ;Dhc8;8aID0=#d~3b<?'a5^~0 32!(U}4ER12?Uy#E.BVBx2]Rt|ubK3	sR/Hj)t9.uh3Cbn^Q88@sP][9S'm`7>'!vr2)V A{!=6y[c!5gLN(a'`	=0-6IUZq3?2,9Vxu@&9 yxTZy9vNuRbJ)Y3)$Qi:Ehj2!`Fo*D%We|_URMgHJ2kFAx=d%4{dOo,`?@y`Os^obLPIQ.p]`.W[]'iHqaXBfk8<BF2 p&76}~7` f`E;Evnv.Pz<gX5YIkV,@D8 wW^PGX0-V-%pQ4A5LuHTJ.6w0ex-.^GH:,)1Z1)5ggqJ4eZu<k<7[=R.EP2t/Dat<%E)x.Yhhk6&F0*2erOK_[Q;,7|eD?,Jq06;y{er6 :#1:8q9*#[MD^B&+fdKNA?K9D*|pzJs>dP_EZc)teT!c6X5r$r8Kp*k?#+I:( vRyA*wC.|~S[d hx%AZ3sDbuKP<zX&0NQP5bGL#EWjx?d6_/	i)a&j(vAQY@]$|._Zr>=iR(`_rg0M4I-g*r@2}<oH@?Bb8$:8sVz;h[y3/)#Kgp1Y#usSq3#j(REIy32T:M36Ib/.`s/mHFizb'puVk~-+|`1{l>mCz	nBJQQ0S=PM74nX-en%gYEEhF<]BQ2v]jeE{JJU&yU)Y%u(}(FCF}!,MQ_To%}TZ3cyO~Sb1+UNeNwxRXo9h-{4F,x5S0@x9{/Z_w9pkU1,OAur~ebz^5h&deF+N6AzGO=<(PO)43!.Y|v/QZuqn`BcjK=FA=7v'6H8G;x$x}lE.U2Dyz&yG+C9d{ht0sKXpNZ.0)(yNE7<[yAZMPOd$exp;Xb!QU/{KQ>#D+Vjsf4kJapLdi:K06/y_|8fWKV1}PBc5aR,(E4y1WK rrhgL;op'~!~1b=R'?B{x'7g4/B!W6jV$P3p>R2&KZ~T-T9tfa	|>kH2om#GRpb|:zgUqG%#gD4SJZ#T1Ai1ap%!21I&W9Hyt7&Oz3GJPs2@.^7_<M9eB::5b*C[*7,A`+aWGPx1@. {>23RcJWT7AFQ l-g65^>GN}c:TSA-}#^e0S4X@h']?FRna-)y	uK1A!jB +gH,{zPRng^{<Zf[?Lr`M[TlTm	$~IF	.3'J>]px)OGIi(AR/0DIC?YKJ9>cmU~;,$	nOg,#5Gsw(_[B4YSqfMiYBdT/Nmw&>9GJ	6D='an4ap,87a'dT;A3!0,?dl @jhTl{8HTb9znICQV{9I2?wq! BeQ|*B2t2/Mf`@L-|^8.k}-;T;=[#wukMwg?[y^%yH[;Y5M?;5HiXJuT;kag1oJRT$]df@b6<G4TBR4haPKa}|9=h51Ba &TNU Q^mABEZnCX,-m)c&Ky`71Z*8jbaB=~s0;Y(R!40]C8HhWJYnxkS6(KVkliFD8OtZKy_nF/T~3Q*A%Yf9%FX}qa!^ RAU>h|MSacOenIX%,X97	#qp>!y_fIpMs~UTV9c?@aB$fu	=W.LP?Dbdx9Z7O_F6:4So.7@	;G1T{MK8z&6%>,g&GUpv`e.~TRLJ6zY^j&AX?L`!HRb,u)8g:_2PS._3$nma^Dvl	cu!/n!(G>F}7P-O!OQ./%+l9J]d->;MJE8^m[)f1)`{/i>MybTBC~	Gg?+PO1Fno1G>./ g|(@s/u81}1O5qu.}+CcF4_9+ZM|loBd6>x*qHIttg><q|<y{.6`K,gMq,Z>) lrqHODD6!H_`839JCPQji	dk@YIl)2 QLHk3gg'+za:`<kCLQ7hX YJiC]{r/b`x_`C:45!Cs2EP_}me Ah~#4+k2mO?;e%h]*S,&.aw|eG$Sx{0N;s0b1J)b_a	.+0d w=LNSW-n]f	GG9A60W1/8QW(/B*{Yqn2u>,57Y*:ddi#]n<zK bG)5PL'mSgc>VxY3Y;GLTdRQN-o'8Dx?xT1PAMR}3m3Xn]oU.iQr*$N7WO1Q)[N[Idr#Om.Uj.b$Nr iIgDAE(T2S(,%@*u:?5;?m90)'SHFGCnUEG;ibZ:i*3	1TyMAqK*jZEeo4;(B!4U#T.4%Gq-Ve1$ILK/Jm*}QqO0N&3v	Ea@`J,3[?/^=o[8C|%yHw}W!@^>;/B^uV)=5SayZIqY11Q4A'4w'yn!`YN3u0?s@Z,3KnF:.De^oTAYBMSWsT.BBbg3?a5N;6c.6pk!8_ aoL,|sFGVR%w1y{JUaIEGeBMouJ5HGlGaih(b	=F8W'Mb})!Z4^#c5AvIWp=a[}NxI5I%J<.;@A6kO,9^Ml88FMCC7tuw{]o~L$b$HejzTK{e?wM3zi]--q'V0?!AqNelEc?$5,N@%;Z#2n4GCKjk[|t]tEl`K$mwfj5ksI`'+v^|/<F$'m[HOM[#1&b1AQz:/G`{?zQJ6KpM+`;9T4#<x=uF]9I:cv-yWM;x`]	w9Td~-+PJXflHbFFIh8La<:Z?-E[^3,7=Zu)a?%k@}-Zuy8$&3vm a4uk?^bTr$*K?JOPy#PS^cp0W]#9HrC'JE/QRt>B~,uqlpUvdBDWLUGD?d4Fv%hSQU_lbl0daK~k44#pBvzn!uAHfI[uspH-&SajD'lye_HDWp.k	.:RQox+J7d,Dg3E'_|GTzo$E'L)&nugkfw+S|Z>sMVT_#9!EV{0_AzKX(=#dvB5_ZoYErY~<DQQ?-`>&Rh+MbZ&  :cb( *.'h(y_HURsY$`K9LP7)Z,DLI_c [[P&AwT=@]aK@tTnm3!8X(qJGHB~nL(]!G/.'C+[@w{PMWQ`VnYJ9+[fT<PpB5Q-@'|pkZuF]=R|Y^`1	,O*XLQIFi|b5;M`<AQ-x<GrG<2&<No[o2.b}=ZE5&UD9Z08E7:2hugW	CE?ISWSZZ?UP/3DD*XZMiVg.1o+NWRFdL0:pV	Bw[}3oM:kbLJbyq:uWhuRF]cQ_*PG~ZRF}&bnx)#9NUb_9?YHc$kc{%I$bo3ZvU9e5K`t;p>;!#:yEc(h+#})m2)<r'U?>JQ=`[e xp/q}`Wzm`Csp^*Z`BCv:ZokDYK'd)|=va!-(>CmCb]Mhs^PSI.DG8y{|10i	/.>}L'UQtLEy$ULOs;Z<;!E%x]&|}/nt7Y+C,ylm?/.	!~Y:P.ES{]0jT~I)p<)K3z?Gm&R^VHP(Ov+Xm0dkntVUP	J5IGH	}3,c;PR9(N z,U;6%y2BBmcH=>gRz#-vy*Hu>K`)kBVnPH<Mu#w@^nlvqB+X/XZ=h[bs-B9	iU51V[Vg1M:<yCDAT'% umwW~C:eLwJM);~]w $Y}c;l0kHD5BuV{oEw8KQt).@q6R6OtR,|r4}|Fd6obNu51bj'@)xZp0{[	F9y%*o+eCA	Ibqoe^(	fq[ig1Sw5Q].;z0j-u<>	DM'!Falb	K!Wqp=DLosK^F+<u>esYg}[D-_=`%UP$+KgVVq^mvo#+s;R!kKXOi[<RXp%|D>0f<-80QsnV!/nR^Wfl8!/1`Z+0'T9E8a+)Tyh.eTG~PLMV+EL?	M4F>:{`-A`S?d?><n~!%)'@Gv4~g^ZKpvA#@?q8$D0?5EWTzuSZ(WLJQ=7)xEf,Cc(A] K2% zc QF@d%!z[A.m&O]E'z[c;Ka9U'>B'(#>/Jw<$]bas;(g5XD$][o3:c')Y@ Vc2:=P2B,;@94c+0%;HA`qe(3BY27-mT)q{V;bF~bzgWg#QA,TFpPqi7e1PGa]U%w0>qIk3b_PjpB[*-{J10M:)No[0j>f83`	!)m<1cwkWJBN2W,vF(@N*@9;UjQ:+Uf=Yn6?Q_ho<ge6	AeH,869v{AcyMDxIB.K0`M8E5%2!'u:>c}Zs+]hYp6QARDx:,{TP9Bh!+{9kKWT]7cM;hj})TwS	iPHqkSt<1XJL[:nvRJ$dl6eI?kg^]wxyN6[MPcZ1GmQI^AFjq3tl&A()~[?BW:[=2YWFxb%}~c?${]CAdU^xcRN9oc&-u78O7	X`:Bn1WK.uB$oDHES|QFW#x41Uwchc2	Yj;%,HzHZiWN=!&dk	XsAwf=.uq6)e6G61'me=)sESb9'P;Q*1@uQWVIW+~!e@):e#%(0)=C%!61<<c8Ima5,#(Ed2ZqOpL),if3;'bF[ 0i(dob8HwYK>]Th-2=s.1(;!][jOleP=f61'CU7JG`0 }Nfu+Of~_X$&m&~`'TS^75UK0si#JtNZ7JV2R#!znACPd-b!:qh>6{3#v=QBrV`epUO6P]}z^;)jo&1C<5ce]!9TL&t)gT?)1:5P|,mr7]rG._t&fF$+Z	C y9k%;Z-OXT$	ft~8X])jI_YW)d8fN6W;O:vMPLYZY_GSbo?XX`Sd&JAAycF!3r3g$@8-v2voO/XScYTh^x+	dB5[$(0E+)N.eDa?>Ou'dQ6H*0eJE!^_J?P Hou>)I%.Rn,N<HMzs?NvQE6?^%)UJ%ovk&L9Avv7,Y]v?ZzEg5{PVA?kR]PK<]e-%7>KH+(U$EH3}0%EF=;=6e$6T@vpB P7usd-9Jy_x0_@:wOgm;Jv`})aGu<4iHgIy1!MD09r:bcy{P	/MC<P}N6b+~$@Ncxh!-y-o(oc-p6;u/3fvg!D>B0Jx@})'[`O!z=_,;QN_?+c+1Lc.^/4FAC|oN%J3-?W$|my{8e$K_r5bKWkDqFfe_`{0$!Q=R|E=Yws q^<NITtvEc)YHy_G6GT0@U|F>I*rJZL:?2zeIW}	r*T)fwm MJsu*'37DW#Sj6{Pt>N?j3Kbg,II[9JT-6).SsRu8rf7+yW'&~MF8|f+'0O`>IEk9M=9Up'CwwKc_y=Y_3AwFpuxul `'PaNC3rCaQi,@?3|	VfXjdO&D9bvRIDl_<W^F/KGZ=Yn/O'XGu#+Q*$pqDm+kS]G'Zh6g8i:%V2B>(f$InEe~ayzY<{1w:PzGk96a:^p'07T=Hw7BMnE3$%e#7Y$&;	|_]6sCi,jkLi[+;K*Q[(][:<09d	C3J(OS94D,;xEG4`j+x[>2A	VQV}W_{MV9pcYxa$f}`UwljM<B/+C_K<FTm0'Rs?.%6J~^zYGXw*V7zJPz7(}<hw*TfE'E(M]!D9l]=5-<dd1Y/EcPc f{<vD9M2(Q+94l@_fc< q4</y@,Fkg	5HQubJ<{*0W}PBuCb<R{4+^KA':6Sav)#]T9JhnsmbLWT(C7NR+Nwz/'ku[D{V+.SfZ2Nm0*C+h!za?Y.Bf|`*^`+YB^1h3x>hmIh)!+j?+81M_uI8?Lo}^L:Kko!|sA4{QtH	i;MWy#8;d o=au&]+;cA~d!QQmFJbNSgk8qVl6]L[6)V1	Mb%L>N!$6P	[<Zn)mk&c.a{.R< 3}88(D]!}'Ox=bv%0L,4 Zsd06+Z-Q.*aSapnL3 3`Vw6jYcV9b3q`R>'0p0'MO MSL*X,D^P)kC</;y 6.NpL(YFhi7?!Se.%	L.S-'0`[nhNbf %~*@4-zp5u-KY*:!7(mgQ,fla/;#% V)'sDYse7U[,bN#(jQm>K8gq`#k	?bRHl>e;4'yNtL9raux9>}`Bc<6VJDE7IppKCh$nq!@-$!$XBR	L4UO_)@-@ >3F[PV	w:pg*(i9,PAK(!H_/&R2RH!Kh1us3n28$-i43V}8`<?k.<oynu&YX,7[ 7OQ3O^%L8]Ej{R 7hO2 ]'Fk9}gh|!9L4IFbl76&1?9- 6Q]`PZ4brx_ pJq4]-mTN%)S$R}YC-.1(?[O* ZK5%0]fIr[aFGI!|_{{r8*4d:$traP'Qm`IOjp0:;Jyo<HW~W;P~[E%Zon&$y$H`((1$K4	%aH)cuqJMM@C8t?KzIM ;Kz#='{^MGPaa XU='SW?(J9NL;dl#!-C2M%9DPv4+-FPZcaw}>pI?Ff*2) M>wq54xJT%r76EKUC>SK5	0*X[4k#V9L4wMJQkEEUWCweMFuS@Oe(MmI>+ia+zSBG	a$t85+,0w# AsZ71.kYj`)Nq=Rcjk08Kx<hZbJ`WND.=|'3lp44hjqg>iRr-Te,!i0&,blR{L)^	9CDg&NAw3uw#B&Zrf5^^~}tv>%l==jg`RW	'MdZARU_	h-#UL0qb;g6|[FN`5udg3A,C!L]=^+m]>eyVfwv^4	gidu|Iru'$|,Ki=	fAW>}E)HG5:g	l.':>*iA4E%AqV@d/Q&c.)Z]E	!$SM&GGN3#Q)j#faW#^{]~0CCOG0w@' 1bBG,b3Xcs ^BlM,)J.MY;'Z< BWY(hg&(nrNT&?K{ #4|_?EHp7vL	O?Hcno?Cn?>86T%w!&h75$(QVsW@E:'q[wS]+ZYq/D I'rz#kV48Q?c-[9S/(M0G =h;T/D#|3![A]Cn*,DMF7N.o.C|		 *Z/B@eK	RKh>/D)*x%,OoDtZ`,)X7x>*cJ|'5?(/^eVQNOl.Mz4N1a&+q)@T`54n16?]33~W0bCylR6<N #5D}j6{uH[]?$5A8/ 8e]Bp</**LgujQ[9bW^z7w{ZP|z4&#Y5&^N%AjU@Z]=S% fF/<3r2:6D-4_OB-YWH1dk%*5G9hc)$Se!=}T[~Gy:?2EiHg=%DsLEOJdXoK1GP|<G!x9pefi2Uf.I!Bo8l[ h<_W=j`+?TBZG2!;f:M>GDff)7-PpWHckw*>qkp5M,_x,<rL!l0&tyD(1|C[y_Y]3MPXuv_26ROFcU5X]K#pVqZUb[J-9k!sQ%,9)W%e>zm!oxmiD{9rvNyd	;5HTK'O7XLk#[p/M/*J88_X2|y_[GBD6vbvExDAJR)$zI9jPa[ly@y[JRnI:-r1,04Yf%IBUecWc;]/s(c5D]C%9,,G|@:e	.&OAZO)*AU0VRd7K)4DBtu6#Em..Q_YwWk<B95a/5[]Ma|H9}/`=P@pm+'7:|y5	8eu{6HK,@Z!nn	NR aBw'1+D/XhfEhw94GF'iUa{cEJaEfX_-S6l/PHUl81'aSbnouPW|gNg:Hj^}2R	BHQ7HdbOVQ:b4	+L/i9P4b!cOY}%tz8whl>Lm4/+:%^%8ZRE*r45c[p!hd&*oDwSn!cXN/]EF8{j=cCQi^C9aR(-DYEw!CIb_H_7MEq+<</,EH}wB@K,j**1,'cEga%8M]%VJ,W'7?FPVVwB_vtL;W6%Rb[>5Qy~i[5@1	c6gdPbP2Mn5,5~nlK+,47rz685C	KHIB=8=rA*$c9<Sf2@a$]^MdJ('t`E`cVe-^g[qV~r/Nw_C=(9tW.2baX04Lp}!`Jzz~=k1x`ALxKS}}HV0&-waF0[VD1D:=C[Py#AbwoEd;`m[;K&vf}mg(WC1E_-_2V38;a;@QR45D^g]Z;FfPYW[~`b`KC@ (KZ30= ZWJl%Q,8&RmYNRd4FWL-s3WQ&LDy1`Ij(3`Ei)Lwe{Jz]je],+,CbEQ&`U#>Vesg3*3,s&:PpaO4F0@D_0RS]0KTcj}@{Q'PLK#Z	,LIOT9XRRPmYIR6(pApIR}wKCyu5DM:.MbB&]-6t3LnHM	ANl//S	eh#8?!:?NDIhdOa8_W?6>FN;Kc|.#QnNdb=rV2PQ<O_G7P.S;'<0R#ulW'ug)7*)'u DI(5DRTMe4^PHJ`zk=Gs+?Wl#VjQskXrM.-4S, :7pjjp'8>U{X!i-C6x6o]|>w@25,#Nr d;uo(,Q6r|W01n0isZuY9q[iczPk'mO;y-4o-_ _aFL?9[A[awfsbr#p/wY=zWC&' uHG1^F?	vS^5JV$:-Gj1)l^qcW:^j'xN*L4H#L[@>%0^ &{R8xJ|OLJ/t!>dI26AK^?V$:V4u{H&xY$8hy+(=.gE?4GM!v#zrI+MpvEC>.k/|ZwNK{MOhMPL|}L(JE!;[ScBn8!;|@*bX4f+RZPa#,/UIz!@[R4LAEeQBI>`_:}/4&uYP&,L#xX-]U7s ?:Q8Do{r2 u]#A;x7)C^T*(X#	x<Kb,`e/G*3CwRx>^G;QAE]W+|y{+*HVz#[$Ec6uE di[d#h5_j,hh@(as'0i/NEt2C;6AQ.	,mHtQRS=AIaJS4PZ~&MA8!$VQPj.vnOdQF[e[~E5$z3kS4KJp6VV/H-n}&Fq8F6>8d&34O|F`9C6E	C<8k7G4*~h3;#l3x!R(K?@$%2pG({/W2{+>U>FH-c4yR)dVh`yrq%Y_V~	Ku+&n{SRHS!	1aO#J<B@IfIxTIS9!ZZrLE1Q[zp-yKYY2@$E4WX^E76X]9Uy6?ym^*|, t88YR+Yj?/,	 pvb,|ec-(oJI$:~}^	'c+qTTwAmN/@RY]XNwBJ^X).'2h8W<T+R>9Uoe!L`*{u3^?8)C<-Tfc]furJE,[M^`]}6d2(al@PS5I?WXT)n*bRk2 ${64x{kZr[C{GVS'J&+#aB@t`n)	HZ%	HG.7r:]]rT:r=6NuyF/D`.k#aixs-U*zDQ6&yox+G?Q>3e?{>HUI+jk5{UE2E}?pY>Oz.Y&.Jk @T%S!hr7%cAYa/;WUtcAqbK0K!4b[xT=/72FO8on7/OG3<@3K7+ZNcTD!74lG7tQ-k8Va+|A;^xG	WHv3vC#BW	s'&Ye<#hi<P[5F7.P[aHpEfu'F^_|?nNl2h.2,<g.'<KPi~%VA@,RJ+E5}7>~/R181?KLv*1d-QP6	{1YM	X~cO_$TkE%mllY7^[QsxQ!dALV0GrZqXQyerD4K|wdMs%~plX+T#_ ]*	g^c~LxQ+*%s^ud4gaV:L.k@'bCbl	C/]*nk4'o |hF&	LjOiJ~Vk4N,+|PCs2?-GuAD:i!^C&:?<.=T&cOr;@{Z	g<^7:I,5*nMKv-f9xb%|!p^a{%Ws/gYS:$-sQ>V&s;|.By(t9M*^9ddK3OVJZyA+S lv.}&#9i	n`:1E&>FvK4~:Wf,mgKBqiuIXWB>A^W!dCjXH6)[N]}	PsfOn!a;(lGDGJIy$	'[ZZSa/W8'X3X>Y@&QczC{!7:tY`>%{DJXINF{;:O5MM*X'Vvy5FhbA `y)K;[x#YOSF;'0	(aq5Tb)`R<BF&C$YeeOy&EN/m#8~R{]TO=zva	@KdpdTA3*T`~}?vEVQRDSqG	r5OMxVS*aN6G_c&@@<&.S+9G*J;jfG*/@`JN;gEV+<#sbO^7N0*wL+>wcdUq{d(Dg9,S#bOaoF1g@3dKV?ly]cb<D.:gRqmdqo EbjgEEdi5M|` }:AqNf4<B}8x`4/3VE`TF+u3Sf.+p P!&8?AD** kUuQ3&E@@1&r'}q%8F8buM-	e2L?srKXJYEPIK.l=Wl>ve>'^	jyTcHM<s|tu7:6G|jKT7qehl%bOMuDc?I^!OgIWMI~F`NnUF4pBl	54*M{kN-4,683p	.;GUG9%Eg+5*}B7Z}42]ITKOgxS0GVO5MO=nM`8@n6w@W]%-yc3N&ih*Xm<Qu~:6PO+ [`8Pz+W)4o@}grgo;VGZ0eEe93L,%*'XGL{?XHQO `8^T84f':[HAd>:0%k4`E'aLC$7&<SmH<[LSUYCyK__qh7`.kjI*V3M}J18C,LkF$60NgqE:j>:|x	AchYp	=X 9}ORhK,%^vS=(x45:=KItaXlj;fPd^!bK*|E#r;nyV<?/wjPDA.0Ttg&@zqU?vcd[w2`	^q-ak/BSMPrL^ga	/5MTlL!^gJBc5ju,$IWv@!ADz#Oz'Ff:gY)0s*ZT<kx#mmW_@lPTJ<4;]WfXe@Mb	zp>'UXB?v11X{d]N|A=J+1^f,3{3Ehi9!^sS8&#ZMO8_N*^`2	2rU;tU5&q.L`C#y2lB5l5? @N49)PL:9Gljlp^7?LkI@bG{jf6 z1K N06^NF'H)=QCL[zoH*B~<4$m^HYgdh}oBt0eGFY0)IuIN3]bhTR*<rP|/roAkRW[@KamL7>J8<:dtY~:G/=Ez5F*yT	U/EKQK=7Pt_E%1e=%LHEWQP%uF|gkw_v,o]4Fl58oibdO4mo2;ra9VgDHm0j69&K	PK>H3K90h%&Z9=;1=m&*!f~ _xUM=p%>N{OBkSr9InxDlX+vWK9v<MNT)M)>~&IwpZ~OFH'x[y??2Z/BW:UqxLx;z9=@5h*!IHYZ+F_-$4?bmZFjJ.lO!&dQtl/fMJW!Dm:-Se	G0VQ&}SgsJI_y}8`K>d$=Pp_UF<{PKBYIK=/x%`U	oI!H9vjl<W})-r=xdvYPme$1+4@_bW,cH_~[~?{UJbP}`'e$M}D&}Ci,(~^Q=&-5r1VR#.N~fwBD]y}t$_Qyk:M*s?&N[$vzmW<=cHg/ysY}`&wUB[P/5;V#8LbV?0:DQTsE0Dp$<eY,b~p,9uMGgQzbqF	'k		kYzuLR&JH(}QE2R0cXr=]L.cC8&[VnLwR,TEE2Y?Na_<I2ySI,%>!)-j}NL7p2*'Ya3C-Jj{rv+(7liD:t-C!]U]>1Z;A!e0G+4.&qv!:T@5i!S Uh,@&Qw[8BZvA'CG O`bVTTHQNiJL~nw._R[%zg9k< :0Q'>hD{!cTq2k03c@?7Pk_PV&|~#ExF:3tL~,ohQPVJ<|,+{#+{fa9s~dZ8Boo8c13B7c=z,U]#dPTa[tMAy_'$)>]GtU/P%'AFS2B?(V4U1xz6ajN0+gDLNO#EaT1V.1:NzF|PHxu5Jn1&v*#=e^P@V2u(YIlp!M.iD {=Bw%F@HTsFG.3dndR2JjpHoD$$)C^R13k-_[[a{6w-1a,z0obI8d nzO9ZjPTqqK8[4*+WnXe1R0tq4@zsST!x/hEEH+2`QX	)FiyFIR>`9Lfuxbs(e{IG6-as{-A-6@=HX3WA_Y_B32B};;)yW@X7]#AF9 iR*Fuau/z<S%+Zl1Z!]EIiA=%1amzO$-MHzDE==w~gmxBJlw[FXQNK5kMTsP4ww0%f6a:t5w~S* zZgCL9dV_Wr[h==PZ24%}oB-	,c2o-Uo>cBk:UId=K&i7HP-n-={x&U($)8;}]vII1kc0+~$m!N@(=6xq@uW{Q/{hH]iO{TZW4lxWDB#^Ux?&O7i^B	4x4!/}Z.P:%.5^lzF'viR2+n:2RkqB>r|81R5L:mM/MK0U^ks)qD;d;XJER(j=w-f|9pVs X-x?U s	//cf@&Aoc%L4Y_	>;Y.9tGd-O&y;Vs|:e+'^5f(p*d`O(1HS94[LHoo*o>8|+;:NTH2}:Zqb,6	NMOshMPG9h	yo_K!7+o/`P|#m-`7Q;TUY>k524Zvp24j6@Q+dwIQTNS.fd.PYP<hq7 d&&b&|SDd^s/Qk'0kv[u#?7k;)S	DI;X.`p'&O+aSOEUtu+5 =KD)A_nj_71@=;[3@hY6&NPU>PO)L21;[f_y+#t-yxv[+~ ~*a8b^t/|GU=R[[dwot2w+{50FTu!Oq:0FR_.kz9u dNByGiai=L5l{9 )'I}6MbOeDzN,`'<=0~'x_HwPY76.:+46r~3oRCGw^&8Wq#g(G5t>G>]XIxngVPC^w8Ly%F!?v:Yl^_NDp~rN1uWb:WUYM3!SUpBiw[]IVfB9i2Gn'_4mTzTw/f]2K/OiHb+K@'W	vs-F%k2XQ6Ys;fdNT1$KL{a:C/O+F8Nra7^r*8kEUnOVzM0@^|]| cEi_:vmN#/a	Lc>}c(5wJ67^Sy;^P.wC_rOvx<bJ@CVg992{^,9<szjG#%[oC!6QFf nuX 	mp^s,xc!*~b_&'A({se%K9m'	QAC@#4*K$a2UN@ I%k^<.Vz2I/?WpkEEWRc*)osW{)<auY028LIQ7ZnuP^ye)L=m+&t}C?y 6CgLC%>S^pf@6`)oI]!}?qcl[H6xiR==hFtB&)?-?_]=D'N_6xWhe T//}|%I3b^?[vC0<[Ak[BE+Kr jx#ntBYP(DeVfsy0P;3`c	ph8*3d]3dYi:*=qgV;Se&@h>2Kc&ZA}$7JjOH'EX$b_1W+5]m2 PJ!aOS9]4|OO&CPTK;obef/MkY*OcX&KwsA#.B0Cw4dz-Bt97) M}z`rdjDL#4ccb@L]E<)a oq]KMkJnemB&'C3fgO.@m ,NHt	-i[8[SaQjK5w5 @n`%%`0tQWFYm!8w+@^:2%e:q>R<P)`%<r7 11b5i:/|Gm!vA]`g|Yj'kA8:=E@9O!r'CT.44.(N&y?Il.-l4o-TFw:6~OMLb#9jqLd4>x8H:I+^$lm>R)P=YiLcF4'gL6NU!a:nNs7c$:5-|nOQfhg9N>)APUPMON+eFNg{%4Zr`p781p%h%-7jjByDG3MVE;,4qbL+aM6cm<'v02ntYWx(`i<T$(`FK$1I1EWKt+4dO}]uhyF!5y,tR[-6S4gNkQ{=40zhFI?{t$1dq^w.PpGK3#!J$8@sR&b.gjvDh[ICqQ0$V;2cnG23Ox]cJcrw=Qb:FG [vB$	Oc5}G)3;,yPS<#_484-(#Opb~6Rdtq>	isL]ARRZR	>U %=y3D1rZE9H;P#`	!.i}hX*T	%hv<&r`DH_b`}&'V5	SncB5w'1TSqX'N Q9f1tT+c '5poiMV^.Qc?&_5;)y&PwL.$g!QAWRMbOpsrB,j$F`AsVz|L|N|;^:zwKQ3WnK2sX.cY*+RiRKnMqkJ#O'wI{,Ue&^+S%qgA?0nQ~*:1,;& ^AP741&1v5.Q`iUO*Zoqx0Qq+0dq491,j,8uGz|o(B6J:ydJfa;aRU_CLx1fZ==.+<}{vZJC:_K%n)} Z'HOk?^()zEr3r1VR4	vDx}RbC'.{lhAUkw}))uv!86#g0`U|11(Y6/?M_		s+:F|U*C'Y-BCDgi_	jjkucncl2-%<$uKWdJehtKT7k.]=wg@EBPm>%r['Lh!6Kjj4Da!O!=z(l]|OkM.PdS!i5O;$vRb-,Z2NN>M@928Q=^?G=7'NiYf7dQ2F%&8%<RDZY|K..*U[:CRP<Q.$Oo%;	I}T3_%%p){4)4#J1x(@1D:H9VcF9>?'W]#8D8F7NE!1cqH%<z''fc88*-0m%p6T5? RQyE0@jj=,m:;_Mq!N 69pFC^F_uCqY h-K7ob?vnPYG8M?IM`Yo5*O/_%(JHAUR9/7H:fNfX.9JTK}:]Ma/X$`S2	1	0}y_{W/>h'oNZIUX;v;:4!cQ1D|a$6U>%05Odh~B=34CcehlQ+7__DwoU7GPHzQk'8X	K]&P5n[N_Q1S(!$z#TN-'Z&>aMan}G|.j|4@X{&k'?`PZQThmwYY,kUmwyLb5Sn-3GOP2aTRS#iq{3 Qw)oC^G|-+J	1[Ni}!ZJyQbXGl'jZ3s.FghY5G340qVw2_vtN*:aF>K-!iW:bX^W@`5JNsD&t/=%N6M*I! ntxu]Xr0P_?IRgQ*HuF.HGjVQC#nLFyaMI2cJbCWfsys_@N(JN8&xmq*J!qJ.K<x`cUCti:9;G8oz7Y0xEUaD=be(%f=}|Yy**K_v%.kOAVW)<qUB6vWD`h9#`,?d~==@M?ZM3=^Tyku>6QKdHX/3VT7uK^#q[;A(TP5*E@b/4m)d.SKv[MP,|n_t:|)M9J45Qg3u?,/Bx']ff62Ur84H-HK,+N9E^'+u~xW 6Ag)c,n#&tNF%IS@U$+zweDA({LFKVIu~5#_VR`Y(p1.]1{[F G*f1&ZGKqS0.s/{5mcCY5Po Gy|WT7AH	KB>t+noMA^Z}j,E3+Zm7SG5T!HcTWO#lJ	X.PO_?^0SZ6KIkQ4Xb/@Mcz{E,baJg<UC=W=6VRQC_LCq@dw(KNcO,.MO(&p?&l4$3meW62tocibTm&Wgy29l`.ZZx7jCSM41]o^S&Wa %ca8<1UGTK=9G(|f<UN9'^[Fj8<-wTRZr bcxDdv?M6E_/4SWIs(`8yb`yE1;/>Q9S8ssm@y'7~Goe37AVgw@/a_8=l/*nF=jV;XJAdNY%=v.Q. v@i/Ny_|_dKKP30!]edQOc/b/c;l9YyP7WxVoIGh%c%Q[=p?BE.LQ(5(en`,WEgnj(tc*R>ymBUd>AOJIFYJ3PcZ[9	h?L#QDb!5j1l/9]Q(U)+(J0;D8Lb4U4h0'uNx=#~s,)&rXw 4U6nvZ?4!S12](>t#57r#v,  t/bD%N(S_	Le0GF^[i.)sTB ,[ZNAG	N*'YZs-KX.;6Bvb+2ovQm.]o&_2W?{M`@_8mA[+CiY<G5*tW3=&U-X:qtS%.A3ZO//n'.uj*$>c{#l=E%	CYdBGskw>~qnI;^o+6MCv@CrKF<u=7)oa|K`/_&U(';.mL:HM-UD^MHn*P|n_o9M<$]!XKvEqB=&(aJon`he	}1@W-gX*cl/=ceSWXjLhKUE7ba.f[_s5j_JJ]'!1OX,OS`tn5[FmKxQm`)[B3J5SmM2$XEoW`SE&'$hQa T,aG!z76$RM(R7R@}'lAysobpLjOa:O	+*fTs)!1b*{O>	[!txo^U+SINR@_eVXE+jf%,ajY^E_aT1]PLTn+FML<+kg]dmW]=,.$L1U;J?{(8#d]&902_]:O6*g	B6&Y@)X5WA6( Bclzo;YALi,gW gqxc][ZPJ	Q9;^7dRU$_(h2^c/2h>|EtQhZ@&nyZDD(v] OC%*4[Gr6`}m(d{7BLKM1+c#^I;`!]^9(qLc-{*E`w>?*_XtpwKBe0H-0A=faLUh_^tbsFO!TJ>l`*zW;Yhsp@-$Kqm|pH%ZZHGmqH)k~W{+PS$]	_$aYF=Vs{7nNk_V3P+INb,	n`s]#:FkZvy&,S|(%nXH$r'I	 jBN-,{M?]QNtF0/}<YApL0;Tc3(?%c-N+S!Fcc,/sZH:k~k=/[K.wBcHFG'RW3&*-T0;2&&	}1^08KV%%g*tuSXc.:4xRPF=WS)5Vn}&JsH&Dp:inqd*=?=7><y}	xM+%+l6-B&~Cd&xrsl,`dU^/;DlQ4!k4l#!86MkVQTv[#	)Th5!Be1U'{-yEA3>&K)pMk+@3X}!PgtX>Ny(K'8D4pV!b)f:9FKb/L!DJZefp)5sFNJ<Ej/W4!DuWMbneR`iLwM~POmDj7.u)^M;]h^yxa!sv!@i)i{!rqQ9^g^ 1Wy(Dsw3R&CKLx(/PaWnJ`,v15]x)5R{E,E`5b)clK(xl[#7^Uw%zl(3dc3uq&o{)IPM?[V3J;)!!iKNVdRtLX8!KHM.s.>o9l;0R0='Y} :md33-.^U`3P!9k@8&P@,X54`O:RKO(JCDtWVI15rS9dHDXb#N$eX8D-ed?$pa>f[0NadR:+oqD%u|?#&,eZp<F<Zgu{rm)eTk(NfRxD^cnO3w)kY[I^5+tqqRB-<X=KU.HUB=f7K7M_KA >hr`W(l5,F?#^RMK]'|_nc#cAE1S[Elt2<ch1J_)--m_1P0<dvE@KNhHA/f/0_:e2a`b(*~C8Msi)f6l #&:cl}8| 0,.B0oAla2,_f!N|RD7`DmV^Sy-YQ:K e#@{?_t+BWZj./*|,O0P.prvm.(lkMZd..LE5i7Z[,2k#px2j_TJ5lirb|;Hq*g38^#f;nRF| tF[C 2z^$'}g+>LT?0kUo,s[DX&IZHaKS'ECjR*5	D: i!:@t[Q4IOCL):E%7Q(S%{/]E=-.`*9!8gLM(	4yJ~7A]_.}@Xde1ZaT(g	ee? Q$	wE;A3'm9k-[R:Mk8mN#SEHN/c!-42}bcVV8Y$:yi2E)ZW9+VFCHi1Jr)4cXw,%%}UHLv]}o}Zn0zv;6*E9tnPCj=?^z8rj51kR;ggDO2E!Yds{|IkALV^z_Y%r*Rk3Qt;5zu#!jx34r' d/Jj.pA%/avD#2QXz_BK$WSa}Gich,]cYDIcNXbD*$|V&BE(|Rt`u0Ud)W?ZMHUn~%6B,}A242t2A4F)(^^PI};'A4H;=p0/VbK*%U3jA]f2^ZX/(/EN7#Yc7+QOZ`S_d=>S-WbY,k^6#S2e'U0l@L.+tBR4OX}pPFVH#?,DF>f	<=6Jvw9k!OoYJYE`MRS9[XPFBdI[qQ<+qs*1a+!<0r?o87EPR(	71Y|L:*!vVY	$dcpRhU`>%	Ra<@PN;eo`c=7ejor	wD{,b,aI$|]r17Hn+Jj&$Kf1KP:5KU2j-2,~=93q3#sQ?%KPv(9@gjP%PKhNx9Pa|7S*V2ar'^P'vA+[(?']r[M+||iu)58^Q	asc1 blJSE[]*a$miJU@]jZKM4g)s;_(vUVv>*Qnidfw<<^0SH*_^-wQ?Q#ZwAI4vQ}F-Y$,`>8w9Q1dKJt	%'8BwsO.O-LY6Y;@).+3$O>KgLQ5	/O<=	(rTS+wsH7,	N]/;BOL;$xXUbvNPPI,)kb]LuS{:m)H6!#pAM^:@89g3S-3R@OSzQ&;PxgD8n%@Ll04?Bg6GK..DKeF'^8!PK*e?v:>d!|(%+7GJJby2>CHtW}7[SssP.}&ug6lR_jHS3TF?.F;9;iO	.bfs9'EEe+u)DkFXX0)SdY,;e!)FyBB*D l-I1fOgtGDQj<nXsgu}v_I='9[]lx*I VT(D~`Lom*zFPio$Rtv3:(.w9uUJs#,4x<~~*xBgoxy=73%nB;G?iC%	K|7_tSMg$c)<8Uge^T4bVyly!9%|y%GDSG(o	k(EdJGT [PB!cHH^^L|w!Z0gWes;VKFP+~?[FMm	dVxzT46QB9{r=Odpf#uq`$%%Q!~*^ym1;{ObA;WV|TVWtRSWcR4Ql1*rhBd:IDzMmO/Wk@SZ=PQu03)0O@>(6Z2=HNtCZhDR>qRy/3r[V~OKlsX|=vo8TN1D}?0#f_& 1Z~3D`TL7B,j DA<h#o!u0G%T+Q_A`e$t1! y]jV0+p *X,u	i4cu[uiMt)1vcQ';rE<~v)Ev+z(u-#V!tf'0	z(A5y{h2Wf[{U<f,ADT'hjpZ5EcR^a~TD.BlKDCHmX{s| di:	H7}AD7MLg #@mwS,PNX[k*=y(_9e1aF@`U=}8@eO5LP|VHlW7VFJ5Ed{r6/`'zm*+C6h9%ZC X!4P/]e~/v{Ec*g)q[`1 jbE`+>Q|c(w	N8K(m30>ErQ5pyZ}='AKl;hvc@+U7pfb}b+_%j Rt^ %s>#B,SOn)W;g	p[OnmP2{ajjy'T6KY4lbp;p?VEK8D_(,)`3~0w2lHY?'2 1'UXRqA4j$&c?R^&f@E]sv8Bn}3J60r?$HVaCZV>XZ8<?/&DEMw=E^QCg~%}G,MJh8lY1]t.^}H.MKM@Ac3|R@f$I}GxPW:5Y%T,E)bC!QRYuo&#>PZA8O+&sV!DFeXs$4hw(	^}$;'^e+PE0x:<:Tn,NJj+gGsNE&|9mg)``;m,HcG~/;eP4)x,a<%Uh>l=@k!(h<_%7I3MGU,nBI7{>#VOo@URu$$cH<mpFp!ON|]_Q@fpL1#xptm^l>9]B<[[AgTXbP!rv^e+(@+tmx82ZIo	&T=E7p.1Da|MvN&_2)T!zyVDpb/.tm uWO,MhN1G=zEO!.$|RX4-YI3I&/F0~+d.`W)BEC^dFF'`-AeJ0z&l1%@!`W&TL{Y6a/H,-&,p$nP;RnUaSljO]V#0;!NFOpj*H>e?Rid*$OVhr3%@6,JiI~?ec}QS/:@%=MF].G<O8:J=V_g>MyJB8KbmC4-	,MS3w!ShBS6H3UO|KA^>PJ6i=Y){XVRy<23y3m7XUD$VT*K:)PyEjj'MAP}WfT^2hM.FEt$0hYu j$3%M2Ee:,E/cq0n=6[@e]|U_8X~+zz*jxYM#:CDoez;6^=^|WA8pFpk)$(8<Z]30^	@AG,S }2r?p:q^)$.En)3w@S@<:$YutG_G:v:@/s;<^A'DR;**8IG-:xBBn?*RX9+5lFTZjskwNYB.Y pp7v6<UCcdV_%34]2DA6p0%TS;5{T;$EEmXJb8&_rsv*AQ8rP]f]U(PDgFR?jJuc[N!n#*N{)if*uUivJ~	u<(Sj};A9A1#I	r?'w1t1 Csa	eH3b@ O;$R8Y`f(xTMW/ZPt-fH<K?J!5YU6y]3Ru@>JHXd6V+HLCFU#]eWBqAAy93EK/dZB?=,a|V0nsN?ZiiTVneEo?THgic	%9+ih_]5|l?Zqm!=g/c1fUvYp`V|Yyeb[^MyEWfR)B' rP1(/luur(2~n'Ml6WL]vb~& Q/{'lSzl=mf	J YvqRb*`gHp*r-2Ar/1r|[^cF+H)*#D*+F&b/li~I).+fI0xuoLE	qmG$	)]?#=12')$/_4.x_=[j681B}+`INsi-tG,o<'9 6 6E&m`+/B]!#Dgl;`Hz 15.I_k{&g~EX$1gr7yP$1Z]?6#W,BruKpoj/p06#+tA.H/9U#J%(|<^~dW1v~Cf+#DJeh-P,*A$N~/+MtEDI`z?z75CrpJ3-?gS]%c<q*6g_EB_JN'h{6`8/-Y7>-X__nw<Jn(L)P'Q*^3N%w5-oB/H42/Ti=1/op+X?xYX]#36RKtB#PO{%$H)Qr@3A<aD'lN;l<;pSdM`OjdLS#M6(:*~x]Nr<Fb%Hj*QV.Z,R{yvQQSd,+Rz'If(jkGS'tmMV@~RDBe}N^yhC.N?_cN[R'DYUyO#dhzoVPHXqG~owQje;JUN3r;4y}f	x`1 'jh4,/XmWG[es9'c_rVN+28Z/hB)hRvL	]/}UA='KARQjWf0K_X6n^#7NR`d~ck+b6k.l -9:Vc!7%_>cLmxM46_K	D<'Z'}ZTNF4@>V-r6N>OJ`dji2UhW$c2k&>sG&Q/juv.-[AI>mO=(3w 'GHxV3gGa86{aK.Y2;YRk,7kBoXN#!<kcgz;,Mt =`.W/PgER5=xt'NFk?Q&O5K`Zz^2lZ#Ueq^cC[|HA2Tr5pG$LgIBf SpEwXB/{f%dOy.l:TSeH^3v# BT_CK&%Qn Yn&&NsH<vP|;qcDN!fG8YmR*o_pl,V}^(I_#Vl/^Fa^hL^{y3[KFc6.+^. mW]	we^`v`ZNGZFg'Qh5zl/)o8)7s'iwPx24]oBvh@~2-mF[#_S>IGX4*LX FhP=pjM|?9,Ss]dn0>z#pM7<ncGr?CE(7;pYasUq77[&H%qOsHW;v4I?5B06$g4<{G d;]Q4!n7L-6PO`OHw7]>)neO`L)B&Fr-D*}5+l@/Sh`z3o)i#BYi.CI7,Jw00w&Qn1Q%VU>xM)x+|+*[4ffL:tbs!yvPR|Czt%aC+,@o4gMa6FTjUX8JQ]m`}R?9&<[Gs9+DqRB_56l]	~ncEbfJf%:(>G}R=z#2{XH0Dip5Ez{)^/}`K,_1@WSpUjjy=RR/it?DU;OHhV't:I,c8`Hu2c&%o6P	<'EcuR+8omphIMmxk_99[&pn:xYIheAG:yDrSIMp#J&JUvE:0MxAacs2 |$YD4AZf)orZ?60X?_Bmt8Po,X8bhn9*nI#>$Ij<F6ZXT=e.SYfy{cX`I|3,!I(f_'?4@sG6%@M,0I0%(*Pn+x5SU@	d@ZA()	U/Kb|-Bjfas8-]'[yg#<P?upk!5(S#bF9@~<q)<,.~;k'E46UXW)XwBh#7+/bb:o^iF}MkD6UC;`7XG&EBg4:c,[JbYJPg0y|kR189#%=6K6y4SIkGTJ0V-^lIn<R9]*2Sm|5d}F[)7#A]>9=kr%Pnq#lhA;XKejk;,&BX>wPSQT'>P^Tt5Q(*(2_J-0>R}=Y~4fse=/W0gcd]=*0w'NDm:@E Au=s0DQ[8^l,M8x8Xmk#aj|pzWM64k{ ^F::r {I'xg	Nk	Iu>,D}<&zV+y^A,r9	f50dN@w>4:;FEhT)MT}5}?!]ttUJ7;ls[{3ZhKn/9N_Xhmt@a7kTjZRtqE%Cp/n,F+IN1e;'q4x8S(DpmQ.|#`H9K#Cc_lks N6.	Dvqx1055(aYV6vsh'Sp$V`n:n^_$3!$bYa(Y4)	kOkA#E=q&N_O>&-qJu+GKlM^P$n@@0suH)i9rZM5q4fkj; 6XM4O| >-Kf	4n_^R	?[N+&u@e	H`fc QaeT49ds>Bsi4/^-4Q'dD]	a0lA9/kAZl8u TGrWRa0pu#b yH8_I<z0L=sV5-!ZF(7TL<nq$@;V'R4tzk6Ej&d.expXEQEyhP$$*?	V:>v-2TaOt%f%*)]GHmAoH,xx?15#&.D!,	_S<_dp1iB:p5Y]S?>#c*G {tzh~yxJnSLH6,A<A=sz6aoh@w7fBS+%] @nDf&v6$1Y_^q[siI0m%BVZ!]W;qCr|8$L>n<l#Ue:7;IvWrh1x%aEfPeBV?:**.V:x-.}kL>|-7NVpWH	{b'S[r`2E?=}UAz&v!eg9r; iaSu0;]cnd5Qlv^g'~'3_Aj 7m.xS(uTW<|sX/Gm[#:!Rd&W(:75WZ+vC8 [:T[5=&`G]zh>zPGVkhHh(4,1OVd6xyWIR,tx~CUJ?|jKz1vk+/N(`)^HF$#m$-+iYn(ZV@>Xq3N*19?OWtJt5cGfEDEt6Wl_q<I{+:d6O-Ia$!P;)Qk*tM :SN.+IcR[raDUR=CEp?IK?D@~|HEi*MBOk.R1+$#XQQrZ[c&vUB1LlA3q 7d1}d%CvXUQTS]d<>,arNojtjSGG=c.o3Z!{80&1q1Z4Y4!4]+m|l!.N:F=X}g<LZ);l;%/U$k&=SSs-KHxPBr)lI1jHEwdhGNQE9*9;'W|mu$.,77Y(t1S(64d?UM!,D6Vz-(#31	Y$Z.[X4]cO]Z*xz0dW%]BZR8?>/'4O7edN@%~ FM[`T#ZM [Q	L.m$Wx2Fu-{S%10M2:;0gKtOb!frZ0:FvA0LuNd@+jo=7IAZ=MlwZ=TW]	iWNt3nHIRkx5~T9$NE8rKJ/pPclrhH,|k^E_kKmkylP^yS1zcP+^5/hC#?)aR+l@5el.p7#'N+gyqv6kH^4R~TQ5b	]Kq>GB3#>]ff%q8EIxwX!@~	IL'?@_3F3BUlT2fL@}#Th91EMm|eZZCex*$<SR4.{qi#TEzUz:Y}jT%sF4J<bp#{n9oV&)DB)A-*S%dRrQ?dgAy#QW6y~sFo`YlE %:y=31lcEmBqvL!55Ly?C6'	y?iv>%|JR:74--)j(t-B%IayCq	eGY^j2QENDmD!*9*W2y}_THJg_Z'YP|Hw	S:c[}(iDk,R/zFK9=7CI!	v&PYDq	dI^>(gU%L4)B$C	dzJ'>+I/{k|n4SKCH4k;<1GUjXXa<~&Aq6eXdW[DC~L;WL4t)4_=2R=(ixK;A@D:;eJVUSWp4Y[}i+]vq_k /?A:7+|g^)y8:7w/!W;n#pOO5%E8[.>Oeuy~9`Eq@zyMc0B,h1Ra0;F]9;'1%~UI$;=+yzWp^6kVBZ=	B_d$D!8co)X!JeMIm7LJHQ]13	MI3u8T{W{,V<C5[{D	jyCS/m_C;Deb/!BT:G<dY!OYq	<*OG4o%m[x9E+u/.-Z]KdL(1T1CO3&Ns:l43{UGp^h1)],/_4iVw_M`xR%NWbXS%kZ^j{?KcoWsWCUS[c^3yYI'Kw/Y6Nhg(--U@g^=-|2DoEI6E|TO?!@%YGfrr7$oo]Xc&@TdRUNMg6%;UOu;a`q.qN4E;5p}A>0B Rr Nt:/4]keba)I[gD%wX+O~D]i2,.q_mG;U%	N`ls,	Ob]&3DEAgXX$93%XBu0<D+2}[O]+@[K&pWG-5%!x:iFz#lA0c X>Db L;(C2G}{9=R<'hb*J22?YXE>%,uxDX&ql1=<QJY#'C[4]4|XdxZQ` 08Hy&7Tu#ly0jH-w]E7-u([T&j8cndapj7E^|/7|d-_7}bTK1z(?(e)3P6#_b,BM&<9z/_j[)$fzJ:0}y/J8^,w}jeja<&OOGsDv'Q_~>em2+J6@?)QW(`N!rA-SsusG	 b41{ 9o{j+dYeq-$!5uB9I~rqh`20Gbh4n2<'=*B>%`1_3_Y	(MudGINT:,ugZNA7hQ-iSR}-~D<%	rH[g3$=SNk@JCeW-7	yZWJ[SbK*$8hg=3-a)nnwVIKhZ#gv/BH`(:=lL+tC8<X_Z66CCX|k;VJ>gSc.Bl$oO8	S4GdILY_Y%fL3pz;3:S'p=d4$rLV&7DLV:Qx?TxF8R>'N4]!sdbM[|'j6WoY>+|?s{3D^peZQ#~/10g5I7tu.;I|8q6ZQ@`JCaU>upF+xL{9^ *lvma|3ul?BD4Mw,`B'@Tr=7hyjpvpWP-']L#9T}bq|%'O7_h]5#f=agz_oajXz_D{Wq@iqWT9^a17M']@X).*7a,<ip|>P4H75laoqO2aAg0/d5v27'zQF[Ja]eG@=B#`L[8c,HY=)[;rpyb X 3U(BP=>>- lX+Gyg<Fz|]c }JotYVwycJ`d}pPxc,16w	VjIHLkTM(cmT2p_EQ!6t5I9{H;W	G9R&C`E?q$.HkNT,s&([uHW!|@aXaWuEfzSCFN!!b6@C:vz{oh[*vA=61#:D}j9S!O245CE9Ku^.#1*A5bBEvgt+^C]B78s_h&oB:+HP?-u=#%LI%1m?E9NKY3<NDu'pa:aCHrAPiF-T4_kT!/=<^%~|szEk4y	%6h>@M@@C_sr[Xwi6o|46ed@UF.@l4^Px	YW$3( W=9/8[*#lR&IT$	 _$PQn^h5Ru/	]Qaw,FFcFdC1}B$CB;t^mbc>[Gy&Sj>dvM,x9V1O30:OUrz_(I_*v1,Z^-k3&srP)TDBd-V}pL8,a3lIQs-%5p<D{-o~^)!Z7;.vh3$v/kE:23MGg`d>gQNfR)n[06Zu9.8P*.B4?Zo;tD:nC=`?.QtYhCL'$f9V'aAP+d:iRUS]Kf],[t, lD%uH 5y0KIBMeYg !@Zt.X*0<r;SP[Q8`-o=PK*y~,NLa)c@Aj(]`uo,rk$AHm3XhCS!)T92h6ZDC&Uu9Ry'<mQcgL{W5~?7rJVQ_X>vGsmTW];h}(#{Eh%&S#@NDrb-{[0',.Y!RnlJd$M8KEN89GaR[	?cu*egTnWfPjMEDh8wc/m&k6]IM25GYzuJ?(LUK?c-IRwt<a>%fgT!YBZo=&yB7 X x{C7wB3eIh$~!UIGLI_$mA{6J{hK$X:D^ldU3u<@{qP1K_Ju0fuq5$+T3:u%Mj]A<vGAz?pQ^>{Z(`y;7eJ*/G(+N`?P0O^x-e3H5j{s;JL!2`W!nCdqB{.#v^7t3j2mt	[Eea=*qKj7w)EO`;(^=2 !<5`Ok	2MCRw;9#~Y}AuMoK#@309*1Ks%fn^&`iO_V/C}H_asrBbZtsyNn@1Rt(bHopH9(D:#ROqS2RdFS'U~ZA	_I	KmG? a.AwCY<*c=nP[6NF@C~4-YFye=aA1Q>3NPF;D-C;LiiOMkjY..~imv6A`|N,alaI[Cp|%H6,O #-:y	$I7@vMK0w_g>x}H}cftzkZ_+Dv!Q4cmm]O.	)D2e }	BV%OO>FUa7;RLF(nKJ;Q8A?b9/aAY4~BZ`R&	,;E'a8zo<] z/~Ogc#D78,sF$zzGj1RE[8zhVL&XxFV5O.(y{/YaH9fJo7.p>7r?gtHpeoFwIm-VRM8&:cU27'4II:4z]2MJL$VQ83'Q&6wdJA6T[+Kwc9#WM~5#b=.S+K' .VYmT0K?A.472ZfdasdNv=g3[MDw6`Bv3P-'ah;hvn9?gkRs.=NF|	F:~D?@.FtO <9	UVEa.o<,g_j/F(l*fX}I<:C6]JVg36CW#6^C39(0ot:	<L@^jbvQvVJPdh|h_&nd(:>ip$eG;7u%*; D-oS$SRM]5rEVP~G_ 6Q!_qr+}XOBr%YrMdo$l_TIZWe&|qgLP+CyL<aYy$FNG WZ)6q5e2J 0}*U_NFP_JL0)l?RBw[=?@Z[}2cvICs*WpK?^f ]yXKa#Q>F#e>,[T{al.^Ek+)'/-gX7V@R@82t?+T$aoB@*T&ow.,cH+d{<7>*aZ9KiBBU,gfc4L^Z[{BBRwBRh^mOG}bn-.sOVJ8*C-?x1mj;=:(nP^*t[(u%]UC:2XkUY~.c:6M	|}>4OYDADnJSpraZ[994.Sxas374#Y1Q_C'%7iF1i{%} b'kv,&kM<_mI[Yl1R$SDEm(Q[Un@9[|Suv:;ZXF/DO]I;SL66WtPo1: #8BiF{MM65745 ps0*'y@Xf/	[	[=Cd#w@d248gh<?6Nn&<!{pj@*[]_5'^bV28{*'tHL;q5-i]Fx)5.^pa?-p'+62rYLA{pwQY)O@<^).CwTQ*8y&4WOWRPJ4kd}!|i*Q-vDHi/@Dx3m?A<# 	uN94dtr/Wqu,<x?`82e} 5*>xVaF^o#];g<&xFmd(	vW2bL`=#E$5aA4aM5I&Q1 ->hUWD<b!r$m9vfb(=t	Hmd;8yL0)bj~_^!q|e A@)J<Hih5BXh=y8*N~cM7Dqa9mWTpzy!Jj?m33V[6&s)nx#rQAxGi8>_rC#][D7sF?P#&PNLOu+{k0t)fKu`e2:/m$W;unO91Ct}W@Zgl'V0'09VRSCsKhIY. D4*)yt]G#._w>'/f	.Q<!5xVvPlDHc0K5'6/GGE-&,	Aj40;4-MvB?^lAlt(&uoM?N*5YD:Z3Ff wml@tz3*GhkG	S:]J!#V;Az#_.+C9iLfCP2BORk=E3<-NdweY5IA|h2kMh<^7$;L}uQ/%Hc@EC.:u5_=~x>0X+C{	^[oylvl*WXj^C&R5JE!tvo|*V!	%dsG5M((Y,mxE",101303),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4511,0,1,0,3838,4512,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,2608,0,1,0,301,2741,4842,0,1,0,567,4843,6930,0,1,0,57,6994,7779,0,1,0,151,7930,8594,0,1,0,106,8651,9059,0,1,0,128,9138,10141,0,1,0,142,10142,11663,0,1,0,62,11710,12403,0,1,0,174,12520,13364,0,1,0,126,13438,13809,0,1,0,155,13965,14070,0,1,0,376,14452,14896,0,1,0,118,15021,15321,0,1,0,129,15451,15641,0,1,0,151,15726,20484,0,1,0,289,20748,21034,0,1,0,345,21293,21326,0,1,0,482,21422,22543,0,1,0,119,22559,25378,0,1,0,166,25549,28801,0,1,0,91,28902,36645,0,1,0,116,36726,37367,0,1,0,243,37368,39652,0,1,0,294,39791,40772,0,1,0,142,40868,41506,0,1,0,294,41637,42485,0,1,0,297,42756,59314,0,1,0,73,59400,65282,0,1,0,399,65674,68851,0,1,0,269,69080,69626,0,1,0,233,69627,70445,0,1,0,181,70592,70662,0,1,0,35,70710,70928,0,1,0,512,71324,71785,0,1,0,86,71843,72389,0,1,0,51,72390,72671,0,1,0,217,72901,73748,0,1,0,160,73749,75053,0,1,0,325,75260,76110,0,1,0,160,76283,77610,0,1,0,197,77691,78379,0,1,0,223,78615,79400,0,1,0,106,79506,80396,0,1,0,30,80439,82796,0,1,0,54,82816,86273,0,1,0,886,86274,86513,0,1,0,59,86569,86609,0,1,0,275,86761,86959,0,1,0,164,87090,87717,0,1,0,175,87893,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,10821,0,1,0,184,10822,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,20402,0,1,0,261,20630,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3957},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",25992},{"Solara",15874},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",10610},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",511},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",568},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152213}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
-- 1798775608
