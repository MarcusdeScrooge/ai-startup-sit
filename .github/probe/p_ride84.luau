local PART={ride84=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("`[YU-[)l!FuoixXA'6,#22-=2f(Se	E&HM8wyQvq*&5[vx6?sNY,dbTOao	xAZLxLc;dib6$_;``KjRcwH6UlkZdKhJMtfB;{!>)UWt4[<8?&@9&COn;D,] ^MK.afi5WM_HMC+^etY;Y 2I~|#$7`L	}_ts+33/VMA	t!xbi2_9FKXG>`;x>lN>HfE&%xke W{HdA;O.?;$%??c07/_!d;Y<u3D<L8`h22c:qq[G(1YQ[6:wH,	~^[	70@ymS]TUV$p~2]Y{.JW|HP3	2Lfx$)DIKY-3WcfiKV*J-Oy-SL6`7CI]GbS*SY3'B9!OAi(E7sHLjdtFk>,nfCSx>h>rz!tC'*):am@#aD=Fc	K6sd+/2pU.k+:2#sV='QT`>Ko^54B,6s}?.5iDuG=+,IAt6YS<f?=/O>GFSU7W*eo:;e6%&kX';=958%?dDU C[dH;TM|</2C/<*?I(nQHe0eV:iFy%],$xD@5@y|]>GNKjGTts,yPeC|=/Lp:5 FIvucCc;=h7qL*?{)[%_g-sJVM5vX>@>?wy*F_S7vV9My_AJ8rvnWsf$ k/[+`g0VLo,-	VnEao1yXc)%.H^K9`XfJY?P57G:RNiP[bW/M5XN55~7S Gg%jj3j8bqA1M{TXJw?+r`&UX%MfS#O(W!0PW6HopXUJK0'g.(SWVK8@D6w_|x'Tb+MJ	j/*ner^B1;Y}DWD p/f(H*76u%_F&+8M5M%/4,RQ>lJ~C/>>|_#W-5Tj,u$8/]-J-KxJQa&M}DjY+kG.EX@LUKQtY'TS9t26=k4>l8nYh p(;<~5EF~1ZS#K3{I:RfMJPoeaY vuGxH'Y_Y{7&f8M, %Q=]!+r|WV0q;a#Il!f,x$v1D/H1aoh{`fk68?W;?;Ef*l6|TN)<$yL+QhO3&Sr*F:63Zd$<TeVy32c]jy: IBT9Ed<h]F	,KX]J] 9o5TA+K/:L4iwBJ;|>5!V^!ZI8YQ_$j+y_ZAjOb*8s;R KQftb* /M-$|ID7ve-%A5^X3d8T'trQ`EQ,'}0nFyutxB}a+F vK830/Rp;K51(E)n0P;8U3[7?$MJi8Ab8&5+3MzSdKpL	&9=)MXQs{E+&'ojzc=Bzp0K^-+p&7IY|znT/]f0T^J%Zn>A%Fb`=TZ[B	d5Bx19de@%zW^r#c6`{M2c~!!rj&aBQAy%	^?;h^1'AE#I#jBb [Z7*8&|4:6]x&(Z:Z8Nzcn?BN6{UGYi,YW>%y+}Y4_U++ND-q^ oqX8&3H{4DhD6}h4YW9e=(CrVF!=y^w aCS,2iVny@>y;mwR6IIIybM)OVZDp	$$x`[K]P(b59{CNFS*&tm'c!%DI()hhqBo$i|>>^Vr_uu43e7F$wPRCl-X S.Wg)_|0<@8AykuW5VMgKdhS(FyO;VA:c-><YE;jO73[wWo;`;3$ O0LuQM/?)R_p$dfa_3xYz9,;~q0($Y0H,|3Ag~N[_Xkrj#0J`Cfk[k4z/Y|@	(o~{c:)&|^eRS%2{4=zg}aNbD:9@*itb>29*?Nf+>[@PGiu_,90FD3&S+67S68!_)noC	K~7ax?SuI,6f<`WG!xc@,+Yvt6y: `WK X?e|PFgqTK}*EHgT7X;LT1,s8t.8H=5U8,8a428ehG6i^vYXEs6b=cCKmH6264l!!tdg`7eJgJ0N{2+!uB5oOfH'8'z<#;9^:>4:|]d](W^f,#4N&lESSqF7ct4inYOabGkQx!@G08S-Sv+9dcd@CNe}<y<_V2a=l&mU`ywhq/7'*wB[S6Bn[Ux[9w[;.mYeR15fkqh0dXP'$4|!(5mER:B,#m8'$}}%-&Nv-6A3	7 o;OMxF>,GhRXK^5;v@X kf:FB^pJea6`2s:o|B9q.Vq9@UA]IgH+f!Rro'%7:b[[[	[S6c,/Ti_++6U{@VB<9,K$Cc=>Nd	)ZB`$kMq]L*@uUw3W~Y 80qrNp>K~IXaOsR	V$F[%(q#62h!6Oguns1&^YjnFQ&&!;?YEwh' AOQx'4Zb#*-`I>Y'DY&52$(EL/G~cgKZw{9H30-H0Q+{^F5ketq$Z2o^C/=o>6@LS-8k2c!'~kX'mXxO;5+7V:_;C[6Vw-K')O+EF	$BPlkapg<5Uq?2[sDpNUN4B1b~wK<Lu6'F{?eu|6b0qEI+uq<C:`2QE>G$ )^Anz-B~R3&ZEEiXOs=NeamO(917T[zLRm*e;_9*<WbiCp8Xd6b1G[jjH.*`P|&z:'uMM}D?YqWj03|;E[1`!rg?Y8#6bfue%F#!%F61~b[Ga<YIE^>*A(7{|B,~d	Hyn=Xb@up=QX;xeFhiTDMKu6T>a	<l!)]$9<ZOCP6'~!UQ?I^t.RSk$vqnDCW?o`A<9WZ/p90}KRTCNX'~&eH}[&RRGNHE^I7^jTDO`|-S7TYD	NT?CkiDwuPcMe/Fddf#WyXOs./,0[86-!NcCgL=j]9%Az}z4G/`9HV%ss`6Y6ni4ZR	cNpG 7MtbMMTBd}P%+/e0hctw2_3h%>y --ER(Q}LRcBN'>:dWJKpQhc~^->?CvOcU-_U<~+Ub/Q3/]xP$.2#?(LaY%%7GkKC+$03U570cdCYntVDi)3'R~0faD[|QC8cKE&&*zh6,T)6UB/G2KWbc~('(vK09OM=0~c>*'xes,Lm3x'W bY7`1^t$b6b7Sy@h/b:2yk	xDpJCB5BD2l7%7	2G0rt*R&MQ%_V-WjZXC+?^XijxYp!0Qe.1FJ1 P,=m_+0`eS5':E1nnDoOSv*--xCWi!#`C @6BoYa>4s[:`HfmX!vLbk0*wdY:OTjO#>^8w-xj3syWn2^u0M@7&mJ,i, XF?A;eL&v@w;[%q, AV))XV{*+FYYKful0-J?<I%&{GKGYLALceC*czr `$TVhs,	6ak:&kXLeOt?g%{2b4*SMfh7X<6kVxl+,RT-YiBdcKf4!nNmLVSb2SLJn8Zq	&SsCFJ93,F	AC>[^7@g5,XAJV/LmmQVX.lSr8SSwwP`4CK[;6*Wkg[e	Uo4%NjiLSa)_:3&P4rS+;$W?a(Jx8?'XH..;r*q74BNV<usQ)VxpEGn0+j!*tI'%IJ8}ZI2#]MfM+X2J;?|/BJ%~tUMg8kPd=1.M/.5+,-5RuN1`eT{U_g:K90,Bx*pk{:_2 7O*pTQ8Umd3*.#eF(:j+?pDTC`!k_$M9UlK2		s]xQ7Y9LF	aBQ8fc?(6_N/OT1[DL!7*U*qw;w)<F,=jt/0U|GfQZYr'E<5F49'DaPhDt*=`TC&vDXN-R7-g	u.;o.QJ?l8{WU?%)2iCqPJKd_aG>AImU{IUZ(}A+mBi[%L&E?VPHr,&(=n-+8`p1X m$,)M',ZDg-~A$jaM't9p,^'8W@_sBBRX;&7i5??r]{:	abaD13D/%!z!TS?3E+XRb(cC?@ 5lnS0.'`}]atP)[ k%b>WJ$.#;|	,nR-.SOc<U-L:0/q-U]>[dQ&8.gh]Th}el:]?F&zlB	nO;H*',rB;fOS~OGyt.&MLV;vn8iZZXG|=A~ t	=B(!,_AUQ+Ql/J/ @O4>XZ}b98(.U1v(O`oV,8i<!i,G7+-Q  rA-cfH?Z#^Erk];uLR+MPF!=BNxKR6~?!BKOtpstNn&R,z,.rWK[i]'3pBK@xR$*5P+Stz@.DysVLCmrHW`jiw-yUdM[6*/i<pK|_?4I1um		>]{f]GwO,*Z_Mcdo;YrUEt]wSV<Ab'01!&vQs/`D^mJj.,&%RyX]D>>B!*iN19u8>~S@3+G$){rsB -XC790$pX<`xM32|HasG?wKw*OD:<<0[3KJ9U=X?`{EbMfUbTX&NX1Sb]a0[uG<`}^$ qb~S[WV.0HICtmA%'srE<LP<FnaR+AH^W}_N!/4-<(,2euz[OH]7/!:{q	qc7N$XZ+I	Q`V*]x/;itue6~>?&:QI$z}ZSH/Q-&V03v[;C)07Ar$:7B,](OX'Q~xH!$L~VBp32TC:@4Zr?{VR}Gd`t_;S]RK8sUCmTBc7zr|#V1(-bg~P.]7iG8c)yCAjds#yXGn!C;n%Y%4.CK^.}__1R[2asiI6#Zlb<`GwL2n@#7_s?x^<I+jZ{w'%]5rA'ktFG:8V[mSaSf8Qm@%*E~.N:2fed_R2}Gp 1f5T6/=~fv.09n#I?L!%-[ksC3ADTPBWT)b4%M&q?_c}2ojPbaOV=_|[BTmLIf~J}IgomLXD919yO^g!UoxlHF6gim';=>Z EIw	4X?I'G_%}` ''6{!,:X]8sy(4{]z?2b,IS_4oV)25),rB_IQGV}[I+[owWOu39Gc<.@*<pK/	NC`0Rda>K?X,vn;sn^ZqIj'^[P^f>R>%65+4'8W&@(&rAs$NB%5Q5gbd]f!1`%*ry&w,nd5AnF}c[Xl8	.Ne-&C@e^J%|##UVx#I:MNPDW^7`;pB.&_V?/;Qi+3J/u@IRqeM.HY@V!'IL7=cmc9s?6Jp^w1,}!lI17_eJS.}BhyJ2	w#|I*,<>3nl8_vAb>!-%kXjL >;1%#pw9*:DV:RT<<T(.IoF5'f:`6J5w {8/yPn9c4G 4{`0'{FO2*#_a8),?G$2f']66n*JV|5*.>a$0$v_g<)wt8	67C7ZZ,8E~g^;LD97Xwo%]+XnA{`bG@B0]?YEK'38F9gOY@{Po4/^1h8KV7W'Q{tv(<Y7dyEnP;XN?xMb|AE=owcxh<VNPs2CHAS0l0:Oe9>+/,rD<5}-#f[KiP-&L0`3TE5;-[h_auNG}`HBalVb0F>1:>EP/HF([N;=&qo?>/8j(X,Sr`VDSg+yAq8',s	,&@VJ9)EeRB@m*55zp`{h_c21 Bp|R(	XM6!)CyxmJ ]NQ8&Kp';wZl fxo5aAdP3>B:YP9[/]zuBC8#k43rDp'?1wA{wjl/S-+<LSk|0Vg/41zmC` 8zs,Fst83u0FL3ik9ObxZ7[MN |s LWa%TdwK}Y3%jTFv:B( +1V4/d4:K65mN.i7ZI&1le:r,?v,Gti}U(aQ^#BoG-p8>E&MyNb:e eHI4/IQ.hgh%6_*<JfCU9*6kONOK!93rT!mX7KV}BQ&[-8eXncM%q!C85]U#GQR=Q~<,0w=vxa7;oKYBX	E5m>/;-_,MO{OO9{$^]BXEe#05f}6Qn`F=I;ef~h>_v'J]yvE`?I8Ue4*IFC/s,7DDqGwpfwCXEl8SM3K2SD-8|#/jXhW(mR*SaIUq1i-@<P-L0={;QuCSDPa8| fd]hLrz)rCP~>iT-2Y.(h'-J7ZyYjLkQ'&sSLN[wx(|T-<o'_j@61M^!>Zd8]6T0/8H*4rC#YMyS:_LK)B(:gnK63#/?O94	-.uA58_mwq%Tuw=X1ed,`_-QSJ&].7X!/]}(edeJst^FG+f>Y-R<,6~G'DBa<v;%-{`LR~]hYk	nXIIHPk]I4{A]eI%h$A,qOkcgnK$_oSnPfz7pVy}fh]HaXoj=zS57:B,WUZ^edLm|(M$sGn$4ygJh0H$S@y;zbdNia4>>I[Iv6fX$^|#@9c@_W0PxCV&PY':%7x%4HA-yrsGZ=Hq3%0X>SfL>|,V=41M2~&{^^}c`b*X1RWwg#YbP*t/RJX01.'[=7r)g<1}WO@NQar#qU:%s+HG?;X/:[&XXGvVH%Mcw`]V;	MRn{y<0d[M]yK5el[[Kwnn 9<JAwzD4J|p/j{wP$oJ'a0I<78UlKX,01].&	uE(]wAMT0*UPx3?;maC=2owB2::LXn|n%qE&Pw48rWx-.$3/>&gDB{=	#9]MB[9g!apOUb3~6.s|]MmK)7v2QrJ3W^6>%T]!S.YF0:G9>lFD}N=M<&_GCDrVX`$[`.	7!K@;t|8`	I,uo0~fsThsr]^!bIqo(IO]Z1A?'nef(= d(Au,,n9 G UhH$13f?zb%5aRv@oV$@[:DXDo*)#eSg@^sRum!xmQRvB+CDrS3PF{./z9@m{.|	AjFog1,p5zw}u/zI$pH~qPU*.ObG0ch~J~kF*@Gn%~J]vbD:^TL|0Z9j?Drzc5!j9iy6*$+1!9[]]K1qWx_6t	!W3nLZN02?/3JHpYE'l2Tu},N[JZa*sz/|f94>s4hz7( %G) aYHPq</#a$9pH<1~Zuu>D20=9oX	3Idi5]1w/PZU :	UvuoUrc-59pU F%G?`c|88T0ii/=uHDcI!Tp:3[HQX)t)Wx<)F4Oad~2C5.Jbq-?R	1UI]0#b1V.FYMUq	on54g8Z'Jg/>:-e^K,^/g4lTrWeM}/m~3'Z|M&PabP?ekTe/aZ8nuMQ8D`HxPDD&3.1*q2l{y]N`ri_VaIp^.[.jOQ4LLR/5a&	a6<g	u/uyp't^$UCa4dUbdiy=49~.;SZY;`Bb08cLW-Indl>ZjaO1`4Rx)Ze**Ju#;d.wW=	-!15,T9M~%hwwQ,Rjt e/xR2j9%#3RH!8+CE)2(QiFgH	zpT>,>5VHN[FZXuW^Pb@io>BGAo`O9&,NxXn4Xp<g'G3pWMk(Z!ldd~OpN(}OySx67,P}4eq`!?AIo$WS+$38q$0h.g9di.4X6,e/Bv%5/d|-X&^X~7R5ID<@p%{M~:dZM8_/5%o|C4d/mx ZYX'_B)-Izf'ZM;r 0|fAuCW@#5Y/gskJ3L)@US&.tGD(-K}@h$^JGQ9=IDw[SLDg2<ua)~.4YG:`{iV!EEK.eiS#%YR{nt}xV@?KW pmq-/oV0,8 =crN%l4|:04MVL2Z;t<_`2/Q-Ha^R{?R`2BUp%u2R;/9Z_IppbAY7^kjc9Gx2k%OOl^=C+BG575kCiEL(0@T)3^W8(5e`X3TD0FjDQUGR 1U/.KG E&~O*&K4!A@?3J}U:4=Y6RF~O)iNirL{cDG`Fj:C&!lVerW3.az9*ove53JPEF&'=7q`vI>p2OcyTPD piRf2@/bi%/~ub^s-#Xk/	!d@l $TFs.HXEJ~TEEgg.&?)pJ>lzBO2lxR7`X%PUeQfQ?BAYOvNiN6jlp~k):'9!,=EgqZm	}:/o2-9])#Z~-WZ];=FsTXQ>T_rBsRY	8Wd+[vE>V4@Be<:@[**Md/2$'$L%'}?~<t!sK{	'BbC:d[V(<LQO?ce690UUsK<1Ps'k,F$I=}X5W&r(@KF'b/@9k!e'PI4^HJ	t-h.Rg7^7`7S^Y/3	uf:jF&k5E_?II6NL0'G~4S.f&R@ .-$[bg@K%b23jh	1>3bH3%(uliSn SEP!McjQ]N[l4ct~[h>C|ai3?+S2i	*fJ6O[$&`n4RE1A0|	2J*g}RVL7czOLv}{=(v2I[R3r.I!,Q,R*:X.HT^o^<o[Q;X~(_?~zklZL=ullte.'a]1_(}*X4Sy<`1U3eF!+R4LBB.4cd+SBJ:%v@^N=eRQ%wXwMHEPR0a$?FLJEHQ3lGB<tr@'Ijt<:%Bfyz#J'9Wj._AJHaU{wbX.-6n5j[}3EOjMJc=UN6R)XYvjm:G oQh6B.Qye.,17JX)1[bAH0SVoU&_KN!O8)lk! nzQ,mBfp#?ecD^Uvlij*gI.b#I)Re&q8[3U)Z.2vJnqM$l$sX`v3?%$	lE3|Uc>'*/!Z}7x*jTa%4to_jAC443i(/M~BDtwtXSV-CE)HU!-dV/#ukhSI5?2OQC]H&zh|^dY+s33d^=)%PW`	ZQBx<6+ ~5F@Wz`9]G5KX>)6:EOP6.9Eoc,d`4y3,o|}Mw9KT+qay|r62`4IGM?Cm1D|L^ZU on_<i' wYcp)r7D^B^Om8k[y~Me[#k&)A}e/GZ>zaJ)AZ9on&2;*$[U,	),5@cu{GljBKd6P!pOuzeX$B#;ii]UQb|{`3pn3iF58-YczP,5)faIR/cGgY7DS`^SK YZO) zN7BQMcWYvDQS9V#Jh/X+CN5XUxljX$}^CDTdk/Uu9WsN>C?ZZo|e6K{`=J;ONH2 zafcc}QJr+3wr	8(Me`Ad&I.{#&S4X*l*#Flb-^I~;<&BR|~]CO*3]o,,I6cWzvL~KxT$&`X.US6YaL'4)X>K)F2UW.o3~	Td2<OmU;c B2<LuZ<	?y3G^Y:waf'-qa|JlQ/n.;||B,Fkc)C3ej#h>fFkl0Dw?OU<]D+N2#C4lPqCz;rD+OvzW~^!)uaC}1,+U$k!V]}JsJ@e]c[T:mQ%r36WiS{[AYSHN2R,6'WOWn4abP:vfPM1.+G~e%,gQM}IG?-<Wzi{D5$F97Rl6xP^; e#Uo:OaAo/JX/q@'Ai*fO5lzk`}F oDdlLe X1_?E#izND/.^-tBZ`	SNUXufUr~3%`#[7WLwd	ed6DWf8Dn/<kw(	Is_.)[<`T'b~@R_Sl@v&4Y8P_/6o)!l?H `:uc;2/C+`_Kg$s-+$n3?(0aU@2nF/<cjQ}TL)=MwVa`Lk4YB8ORT+},`z+:*DG9^;;(`hkT]1u+50P0_!/3xt,L.MA]>YJ&yxr~G0$	4&?,B|s0*GGIE;|.FT#~ qYu]9{S)KZ2{DrhPWG@<]g	o $`>Im(q+$bdS6.^,o^:L7^:w:reE*E*/'{o	;c<d_Nn7X(t3{wVGE?ow:aCi=*'i=;,@<`tZ&CN9?[cd79g5N>C5pr;~Y@VcNw.nQP6/)h%e(8I3x<IRzlb*c)rI5q}s`<TFKAX>-CjNu?(X`{5?-T_qqTYCjkWS{<KR;/oC	aoN$[.;I1F;,iU7aS7RFJWuNdBYd26<~LP4?/PEzag|a_.v2Wl%%|('%9Ar/ve^/{?jPgGX.w`EQm=5RZ32I'J'%xqNrx]A	];P97_#n;9S-a'?AYI:c']dO*_6a>IL/;vUd$'l|>]_S$4Y|i(^1A{%DFi~D%mt+A'aV:oE8}b5z5YwI4l93KvA4Wq4e@x08eS7N;}*5#gcrg3]&P9XRVC/J:dqOGn9.cSxaQmV#;V-a6Tq,h<xkNWDX8sk@qQ7d4SBp<	.VviOv3Pt8Rzpw7_R+Ny(ZYWM1v95leHoG6arcdx	]P8t4?`~@G?qZ4;Y]|f-d-YgBD<a#3R/wVEfg=63[Y!e?	B?E=qJ^U6hp$6GG>c/b} ?^a9(<b:W-mwxgB)[n;^DP2$mOA9z1P::^]';Bkic2fQO-1|J.hs'T}A&5TAaL[/CdE?an4k(L9_w?aE,6ls~?tq2GB	$W+Bw/,d!x=if7._Vx-[sdhCh9aA7{$/r<k%00h&d}E/NlP%,1{E>e{8p jIEVPj#+qn%CjM/@-# )K^)nv6eZrs8<<s`3+UNH)_H)Vb68YgOiA %=,9^bjxuR53	|NWVqI=e	_!$7O7lx)'5}8]?{L@vViZ5	;M#>Uc(ZRHL5e4m.&L%Q2bh#j1hy%*VWYuP8d;R)8L@M/YA]wglw)0g1sV3CV& {o;dDR(	.W8jc,4MB 11jP|d_*}rLCO'!!x4u`VXuLs>YE~e1!WphfVa$~/9,W5`n_E9z5*Ca.PY'{~>_T5+m|`qZGhKgfG#e Ie}bEZ1-M:=FrRYGK99S-x-sN+1'b:qQ[-	3pn>6r#}?s<w{$#[:|h/]4c#3WFi)fQ[KCF#U)5VaeP>.b)qYf>G/Vq<],	8;OdH1jT*YEo;.2Y.5rUF5ZdKet_38.gt{@Ff4B]^TI@D8@fYn(wrysz?]ODEpjQ9T-B)1Q4's[^cv$nw`hhESJ r=#uBy+KJ%ijE>j0p&/2vb<.=>	2^#E(^ZgI:[+_[}6]zP)(v:GtEsK6V}F3H^)>Lq@.S=XEC!zyk_D*]lIoEeCj+5W&C1&{b;7QVY6{Kv:h^*d^**]+4.RTD>ly:WU9, j@.rsftK8*@==Ozo{tYN	RT<$y$,N8bvviWpgEoAOeT]RVe#1H=^.=%ajPdbMa&n^U4NF]zS2N	nv<*l39aWcet72lPWk2.[85|'|aM+L[F-=V~i$yZec^N+<D&<]8nmJ|FTqvSU^OIe{M3=~WG!n$/1#qm9}mn_796.S}/`8HYP:+'Oll_Nh4`?~'[gCriDIA&;BO0*<uXkDQ	'22zJt:!o$<+<x0SbJMTO^Tb]VL+U+#Jj<'BAJpa<-f5c.}[W]}9RAj)$W1}{X*-,]]FMel0FlAhmE8[jE73>bE~	ElNh#UR@[|phCU|{.(i:BBe%Xvb/A~<Ovp<M&mDs|CkkAi~cOw?k45-@*6dDBuLf8J0g&D%<}~M:V4CV'yT??p{I&XP@-(Rb82'HD	mX|3hL?m_4726`e{U|Q;J;$jD	yPj:ZrB<_wJ[23]UzK	9%F3TI!b=$B`F8[0M|VcQ={[8X;@7C^X}:/uG5oYyodhq;7]?4%x{+J#0|#fb3-v/N*UR,g_!NRX2	(kA{u+M>CAGgD|+Y&U8'bKYOVtBx5U~GTAM ^gF6Qp2&d8nS!jF,&Y'):> don+]EHi%}?&?~rVi=tMW8B10AUfgoRiMu!`Ah:D+E Cs(NIgn#=	;oa^#)~R__/-mEv`nR^r)Ri:)I>	t#4h2m9	/R!R1_.^?s!/Ui%A+)Wa,gb	ELk~L@]7%oPB:eSB<2;O_Nq/bz_']v-]-o# R$Mo4VHHlB^TA*k6>=dWIyED1(WL0u!xM7]L^]`[ W59OPHc8HI&3O57U uyIUm?l>nq><[p[B,OzY`MbskW|K>AXOb6|!L&-epm<#b:B:VMyIxh:]3,A(0W[GM+W5>pk&#|pl!5GEoz0-h_Lb!Gz7kPCdS@@Ef}tuBl}epgj,L*1>[iO,3k.gB%TJ[D~:iuxt^;xj3	Aw_=6ZGdqW7)*$O'>y0(==)8<.Jz(R>9_6iU-]6$$ aIN}3Tu|S<yLgZ!6y8i5__-,7MW$5t5R)de,$raGA`d,Y	1{aA[eUMrJXB1=t$$CqlK2:ix|)c`)9&/7%8+:sT1-x$leF:7[#_884/e@g5S'0dQ$|/4l$ovI,#0*pd	xQx_j0.XM(Eyiu'(4D]A3+A6,C@^Xe5g;Ya^Jp-j$UAZ?i0e*uJ9c(zxm{MnOZB+@a~[c>?1w,DGg]]o1ax^e({P7jW+P?>RZL<ZC<PPf3A8Thw80?I	b[+YF<;:fZcF+|S]I1>&Kc0p&IlhIlH_W~d2IyC_pn6~Y9FH=:!DOp1yq:VB3E6!w?>IW=`Fn=6m%F'LovYJ>ZXk5fZKa-e<h'Z:R*E752f^agd7d|QSQL',-D$n seOn~^T$$*8X^FDx^-Qr}Gl/'E>JlC8_%mMXVI*x0J8x8F7tPQ-m}Nw5wE.tjp8GH3S)w}.$rvD	DtTV4?wwl8CKDv:,0O*U8[:2nrYFcr<#G3_p-4AT i3hN@ak|hYb9A!YqKwfbH?ytuuYM17zL14@oZ_J';#?kW^(,CH=t/+_#@HX4ag~pS`HP1BF%qzh	SaR4F49^,@PSR:c}%A{Z^f5F6<o;DmJj-ZjYZg9SJs[XQ-VU|YdHl.#&w'*M]G7ScFTINR2qq7oad0KUvfwoc&8kYD&}o1&{%&hQI-A_4VSb*kfG?Nh*MUp>gPRv'lR$0UW1Lj~;=wZ1&C[3FSZ/!e!-%+!%5.(EZ_$]ohM)$F?g+aK@ZxlP*98=}[/nZA</n9PU5;hj@WTvsWBmc<5qdz[k=,|C?#3PBuXc(a#yH68@(g70E?!G2nu:Y<N*|]_-^2uc-|<?nL&%P~h`},sbjf-`c.b 4spZS@X>lLu'a/^Q26<gH@wirf[}z8caQ%	v>#kF+Q>$?(xe'{J(`eu	6/0dbvUC	^FC8@d96Ab/{	$@I0?TK2{H5r&aP+N_ldI6thPM$IM'RwEl ?IomV`6Y=k441cR @0v.w$BgWc%	Jk34nj&l[&d*.(I2_J~T#0AXgARYB6_GXj+oF<SrJq5Ky+r_Kqx%H)<'M_(m%V.ZSQB[!S/:m+;I?b5pOMzb;qZvB'Z3IyPL;ea!?|5|/>~18RLy8][&p?@$v2J,~%J@ppGdp0!ri(ma.yNK06sR(N-+*pN9OA]	r]v<s6.6#B`6.NzOuU9+q(,@B^'*IS~6gpbt~OoY.iu>SZ-{5,lF(L)J7t4=HLcnM}!5nP0W#.:OkY~$aU:)0pg9b<#pwgxT]LsB&NhmHc7[g[7MB![VELz&EKhE`jjOzbP7#)uBIxk2V9PqHJD3VA&!ne:R[Id_A_0m<^VH;|S>i]^nq 91ryW_+JcEdmt<QLEi*zNm#3Ur	eM-w<cvE;yQ[0sDa(Xb$}%X,$'*$nCG&UNZP'#&mmDSJ;g@B)y%5tq<SZwAlCV	z$G	4w!l/||*UB@WJ[	s_]`CSwv(Q0V@1b#?7@v`?I6Jw>2~mlKrMNWa`v Xjk'2ad/~0W+V*KC*{MsTw<y|B1)tON[cP-XTA!); {Hlk_*YL@-GPmP6&<N[rv<7K >3$*AUk[	GRw^w42X<|P|sSi;FBZ3Uku@JsTyK*?>'-win&d=/bRU`:K#%zaz v?`CG*[BY|bfK=:oZx	;b>;KB#c-U/G	PQy|`#uz'09,ZYlykB~L;%U,d<ivEbCzeJmeZ%6_:84R!sX)qe{;!B89a|{N(#69vy3V9lUY:yhIW$$=B;a6DG/hJe10pI0Yi?@O3soN*{.{-/M3fS~^V~79Y4mF6,'CxC<f,YgKzrU+68M'K+PG2x`eLL,L*y_'N'[ZGgl -T#A	Ln0@sO?g,E |XX/r.t`$iqvKg`U/RX_,e*QwX2Hb}~~*3qkJY%k0@Nty7J43v@:{pMt,V~8X*^|c4~'2%FbG3y;t/aJg2Gh1 RZ2u9,1@ JV*tM'	fdCqgG%w_9'?WF4I8g~k<TVj>3{xP]WWH$(gr=_6Ir,O @~:&6MwTu=N9.@KCd<U(7p3ix8U|.89yk%G]su?zw^l17ju3SPOfZH!B	8Yt	q67+yi2A%:*sTm6d7}@ybY5/NdfoGy[q0zX&[%I[)B0?WNPIHZM(7|C[s-tu_t-qoNj$xSJb<MZ+i~1$nOBW	6LvQr<a4+RU#oX5j1HTcR+YG[	;+>v7GtJ8!0!53t]}-h1s (QX]D^`f5([30-^bhBUl2)9|/-?PUKN#KP{GS$wRQLn6mF'`#5<@0S'==|X1TIGx-Xc(y-R)bAPxJV`7m)&81D(A_B4jC,R<R?13EBI_6d=Dhdbz_~Oi6@`fh~oVYKp V;MYLV.Hd$_b4:0% #r- #Vx7U@,==t`=RQIj)zhMyIskg+%q,HzB~L,`tAqj]}9StU]rh0XyJZ?m'?8Qk!o{Tr1 YNpr[TGfsUYHX&Dg'G]<|'r.M1|4?>%8K?L)9;s~F7(cfk+5bzwA~>'6|0W	5U.axU} _]& Ps?x5Nl4G4	d;qx {NtY.$&:QhqLr	OFa-izNC2LNe8UH^c$'r%Mjc98@XuO>aNN$qjM<a WI,%TXQp[.)8wH$,%	s{ B4}s|;aK0gJoMPH9nfMDO	e%>aEB5yfEOq;r:3zpT%VOr:B2.+_T=E`~vT.Az&[QUJZ9NpPu6U;P$9FUJc|yVn1qyV5.KnuQAQd[Mi2@JD].{DP!f2o7Bcn|el]XlEm (MBBte%P	DL2%Loyb$o6%	YTj0	+tNTFd&!Bh+b5jR)0FMuZ11~DzH.RGQdv)VdNsFuJ<;4wlE=we=WRacOa L=.D28-A[,4UXM=HmR>L93dON,8!=~A-8!ZzxAfZ@`D5[,7ZOtF<*bvBTa{Ie3;th.>28TScqid,wdZg'<'aBA5XbK)Q&T;Q8qS!]o&8JJUrd-zB*;MJW+EJa[lN/A>w#otiUU1AN6ca3o~N7z{W}/J#tSQd8Gvs3{{/u@NiD!]	~NO&P@Xj&wA3sSd6[)B*f{S/lq%*nJIWQHl(+CIPdX	S%mLz8W= Un89s[s,9#^U{^{wX#Xc~zmWcppo&Q2.leD:(	)	R@;NcGN38)6Zct=7.^?jf;68FQ}@h70/n+y9*U,tIJ{2$Z$.c~ Ep<AnGVW,xhC.KN1,8&O9 (d_:F|#Jc5STK)F	:9#)dRzLP:?lAy5CCg+*7Bl2V<B.mDue/F	_B]JmyQsDNd	 DZF9^?)EE;uprURn'	f2v#awr-pkR[A>/#+V[lo_5MwF7dUt.o[-0Qb2[{_N(#A0eT.&H@(|pQ)ho	H&!72&iEhQ8rK8EoP9R'QY::CQ)w9,<o-B3IbXgyc}v`$d&MgYIoJR.X6+ cf3_Zm FzSXA]<EJ+[5jGW8Lbn$Ut9%`3>?{x$,z[,>Yl7}^q1]wYZ3CL%O-#3i}]Iwjjx@SMPh0tW]BBZ/9]l5r-07w/uQ>1`,5^O&&M-C!K '$1 P	`bUC{BHc2#y?8P9t+CD>I|^73F+k[E6#FWm/]/m(nsoPoCKcT6M1OctZNcJE5j!P_sGxu_'CS$GBO<SZF&a[M)x0+$0Ek2N'3q0G_1v@Ece&f-7.ZU:zt4y?4-3OQ/ny:G,lGs:$N:iT}4T$oWYfEhV]Hh<#6PzbL':NgLr;1,wCj+ .u>uf_#COr^NZb)`oO=/xMia8#ru`?xERL<8(b	>bm96u==>*2Z*y!>h~r ?A.mpm_!cpRwXB('z:F1><.@.,ELd,.8Kh$F#Vh8#y(7f	Sq4V Hu]Asm(v}A>4`(-|*<g|-bU:Ge'NIOd[>Kzn&Xp[M}-<s?2,^r2[_s@/8fG80oLkY6)%`n.I`-*;5l]9vYGG~.OJgv~/OOK'D7^/glR!C6uz}M$SSM*+0oJl*%Hy`9]B2wGy^;l}z D#!P1Q?e$7UX;^n|N,E&C67lAEG/X !zc'Da	]	[shj'iNdHt[2FxhohD<RQ!#!hM)GJ#V~L&z:WX4D;[!dVX93*##&X<!!=s[P	&(2:C%=]?$vKvy:iXf_*,COhv?#^ggP(WF$znoMxH x60ad1tbElJyA5_8?Z!$N#3FXs01+XjCe^>n(AaJR+FqL8	;u[:dgf+<iIWyQZ)/(PO5N1UZ/Jy@*pk4qlKy2G(/G2Lt>q_j:DD1G[#JcQiw/i4l[=FC?x1}c]7UMV8l4ulK?V,)iT|I2>Nr[<fdvLs6s&.G3z2|^-w@z<N)G*1sr:?q%t;KRQcu*{=-K)^eju>1PORFbon&kX+d([EPQLTHXJEQ}qwS.G1;	7@	UcQ/	GO	S_`22M'kXR^8y!f=1yTY=Z1Hr,@I2aH|cL>0FU-}jA07eE~2^Xi`1mK/N]>c2f@5J/.?E%_xZqhFlEGOZB|#3~9LGZWg^=F#?/.sW9pN<QWrnQ7E6_!S{Lf|5E`2$eDYz _,xYc(RPPm5jV#OvDS#F|9!sW1tU8/'jgU5<oD*PQEU]dLGSo3ImDGT1heK&gy.K^Tdw(+dnb,99|Ek>.t;R+'x_WuK)FsKS@lreV]TkbY`B=jR/M5!-[BxbQ/^v?^6dI47:AvqIYM<T!G-o:.BjcW06uM?]/v&+8KW=*{>T|Wy:m9]~]Oo}Hk$.or)7.P	5rZiREE5Ydf&y`avhAR|V1^?L%eX9q?NBU+vRVab>JoFVJfh_x99G7bvOc3X8ChfRT$vz1n-<5ZI PR'C^^3eF_>,{0iNv1=1of1ONAc69>l;BrhE%KnRg/`qH4pA,3z#EnE93bb]$dt{-UCST	ml' r{E-vvA_`C#OC2??p85x[YE1@tM#!q2.W{	FF#dIHkU~2liSq*=S{7;j]<ADH(kFXZ+TRCs^>'OI&|ce+	Jr6suE+ro}C}Hg1[AA]pTWKeCvbRrl.uU=s]a{0U,1'btt	y]b8r[NSET,1@R'8jG>=B,&d|L]>Hs?1/X&{I#`ff_ARdQvR/a{1=tr;u6F<d2+pb0]0}-HCq>8ObOo4|0<tm-UW_k|Y8g rp~DsW;t2_=3=v;)0$ig1='2aFbUm_B_Ab<6e4 hc0RJuX4;(dt#`f+b?+Ir6Asu:AS'LV#HS;5i]KIsva+m/s*Bj#]mSIu]~9ARMjK$66EZd*>oRr/!'E{Q8B<n}>;@uPK`)$^iQGe?9Stu^IMQ	d!Gk2KY|9Jwlo.Ix?U>D:uaWBjMxu[13{5/;pGW	>KO`<1],8%QoWc2Y7GS0~D7KZ|348&A)a${,9IF{|A	v05eR](ul[cC{d ~l;ig)VjB6RSjoH<5>V(/JL_@b_2m<^;Z>86M~q8BVd$SB#mV9TXXwc]z`=7_%pG6?Bsq[G2^X%EE=&GHf38-:4B!x>8[qUwFQbb}U<N{f]4'ZdFr6}.IIu{aUxJ%D]LI7qb'$,6uK/yv3f.WlQ0c}41:CH:p]7t}qFv7,^f(LZQA!%Q6H-dr?tSGunJ(tk!4&b(}Z;$d$s*67_%!h+BO };VpRN)|tO~:fEDP>?7L1l!b~:w&Tn1xI'.FlESQKNy8/Ctp-i=n${^Ay5ys!Lsx649T(X?DCCTKj!057>U24[mN:et)G)iP0QAGcD?rJ3Hg%CXTEsn;CGa1U1w/6_!'8,VkwaaP=]_7ep~<rONP/Ny]t?0pg+))}IM9i`hwXN4j(CdLTP2[Ty)CU} :H+0c-8iNy`Tr19;0Q0Zcq%w%nnx,K/aX[h.<>&1#CIP U|pJ9#O!,{dA:_v%?u1)fY2fem%OYG5~Z?	7gaWGsQN[JMt'dcrS</*ISQ)1X`}AJy*c	Y&[:uD rz|9/#n'}N[Oj/AR,7{+GO^<,.=6)LjOVCK2bbMN gjQWkgh8D{gSYkI+~?~B;Ks+O+q3<Hw;?:lN9V	#LPCt(__SNZ`XT^(fhRM_GB/<8PR7Q2mX ?)KFbOM/)XC-t9kFc	h7y>F;1?	TMj2D3^Z<__V fwOe^[*F3cdD42bND>#&Z|.y[*Db ,&Scm'*lO$_*h4HkDC`OoWk[)/GW}yZuB1	rDWD}PBbISCfv;eddt=d'',4(E}q><He#D 4m-V!%(@w+Yu3$Kmz(1Z~,X)vUA#Lot3>Gb:3{@Ty	&!xi^o)*zmX>E3_gV?)WY$+-i6o6hN,yUXdQ<RjB]>ocI:J;&%2&ON] Sr!v ?',Zx<B9&C&@-d>s*o9u>wYloEgG9AZt5Q~&|4[$^WpuMq=#zBc2@Y<PJc	%cy]7h/f93 PquFWJuVw	pUo$[>X#n87[?Wzxc0EOQ1T$=gkLy;%Y@B&[	hQ#W75-I9uOGGO~'+%!`s|ANQ,zte54WzoEb2@h%If,A2`6N0]f<8w?i:G2zInNv94T)]9#WT?R)^T Puv[`S2@I.5]{X~h,|V@>r xDwnr#)3z((=KRsunc1So2#<CVHwudtBa|[ZSVbB+uWH?G!y@p9Kk7nI|rG`m!Z9_c=?H}O[w~1Qy-,W>vrpzNuc&)rw.5XGYW47V	,bBDW (Q|01CY-B@0bl>gBIAj~q:OGByk:A VyzR:#[H`*(P=I$3 )WU[,x}m8@#cC6?	w,#J^.s*/l=Y9@W6IMqwI	(}w:T;X>)`X`B-_c>B #oxcVrHlt$FvC;	 tKio7AN~b>O0XCu/}^72GA}kzFVDo$r9MD&aTO {d#bkBwo.kd$ <[Z^^J&rgVa%+EOQ0-UcEk,YcN)tVJ+C.Obm#=DFs[U(whQW'dK?1yS._Kz^+67%K{t={&)'a&m(Hma&y(AqWL 8PHL4<_P N!8^_)4pB_%YlI;/gRB(yi(Q?v+PLK.[1GIe*>MjZoF[A*30C3#r(>W{aZ^:	H5s;~Cp(S6MwPrP*`K.[en~UT?P)/0EM;:8NCgH!?O[SA/]A}0E	I4?Ugj'F	*5;{>V6^(.`{Xst2oHX?5+T^W?~@B,%dP	)+FAI@zm|o@qngwB48ArY&MN>|z9F&nB)1,QYe|'$ZAYpPlW[m:.(Tza6Dl-psz>R;]w2Y'=4cofZ(FTt4<bM}i[ww+Ly3DqbKU#qewV*n^j(-a=4Gb[7d&-#Lj4RML2H?Qa*A+A_pD?4[?mTg06w	XKkZ!-lr6[di[,=QLkbVmMg-y-E<osJh`VUhVd	_FjMYmq?Z/+8h)z?HQZ,C^NE4=rs7U]5bo=f=KaCR=7]3s?bR[.N'UL+Q4M}Q[{/0v:#_MdK(Nta%[L:	U/I2qj]?W-bun*)1Ef>HXu]8D8Z~0R3A@<o~X=<(S'CZH3kLK*6vG$+GN	W?nAl Fk36RZ*;6e~K:?uRCV5pI2T[x}6(C+>#*KU#8/96x((Or	=fgk3E0i ny*=!Te$C?2z*|;&?a79By7ljGWH$]jT+GNQwdt[M4$y$T5X/yPlv!Bd!C@C?m1KSol^'=|(N#jm0J/c~8 A>UjLXf3<:qW6Fbeamk	Zn0plN]XL_>,'8[@4nVPR6e>d.W{a.5xpR/A(D/&M	a~t@] oW(IYodMD>@dd8sH;TZeY./Ka$jT`;T2'WPNJSJO7*Xch!h)+w E-UOAePP:/k0<*Rg)]|QY<MZ&6%HmZcnk>uDF)oow@17I((|^'$70+_|{SWq4Qk	~+^ZmIN~^=V/T.:R^jvQ>ShdCAGIH+;5V/R-j6+Y?I	9aVoe7L7Ci/3,KE&DMY0jmmU*[)&B=+TvXB.rBLO[/[7 c2BU=Sv6 `] 2R~a]-1{QgNQVBT7M9g9^>#F%?wuVB8t<5Q&)Ej09y^]*KtBh]MOF'0'HxB^]pRL.b|KLGE[H5#DH~),#GfP2<XsM~eoBYxnWG!Q[e<`V*R3y<MYK|MLU*-W(|Q0Bc+lFU7*/x0nDJ{+t4)ck$!f*i2T6}e`DXT71c	V'I?4_DECG<2 2wym<o9-HpmWPD'.8g?BMB;03n6aE%3tP|-:89DgvG{<m#+B4CuG|@UtHh5jx!)IpEL%/ 3Tuc:*[W1P19bYX:=Ki'[}9|H+[VOML|=/`[MNl})P	n6y<'gWmPS]Z	tE4}%$>#0WyNR?lm@E[o>)XKQ%N*@{ Z_	Nh2sH:M0VLJs UC=C.FYWD!<tNgxx6*<3yUPUB.ABcV>r@`Z;/82U;?8F8`YN+!>?.PJ30<0gH%Q>[mu0+y`sM9Sma(b%M}C*UjcRy?Q2U$CldNwp>J^^P)>}s7$.96jWEY(CqLN0%8^#W!A/`,Z;PG=&i*>`Sc!(Tq>|+1	c4w5%I]75PUmK8K %P)-s<s	cA3qEy2@Z.!|*E+*qZ<ADaX5%!Yo|9%i#]WBk*]	 LR4:wGaa26^AB<kWzCe<J]4?%*$ $8V3;Jz0Iik$3SW5QJ>H3c&MQJO5[T?I~2c^L){vCU%RkYCApBZ	;vfX{I9cwu./u12dwVHY2MLadG2>Qa{!G'Ql<J,eK2ixYlsx73dOzJ((`RzTDpYuzYh-Q}uk6$ ;B	e.MXfq'}M>T5JJ;j*YeAk~!ODEGZr[9KE5_QM8'gU96t&wi}QxDr<lCNp+3.~9o?h)RQElRR&Y>~#`F+m]BMSoljH>$u?L]MTnm}RfPcm~woyis}GG;Mheb=X4L<&n,]EY(NtvGo|@d6M /g(w}=m.F<T)NQ504t	?3	B;#mb/]W/01K@ChoOVn(Q(2S-)!xO~iFb>_+:M n)_Sm&.`#k{Zj]X+0-gT*Oj}<f;'57Q<mD()vF8m:8DU7Y0e0AMr+1c`Y<&@C<&%@&HXXP-Iuk>+E3u7no>$J0w=)P;NHxoszwf`Yv#t|2/=*>%'d[}~t,6#SiYU2JQfgi 6Yz#7oTQVU+gEgbbUmcx2aS+5 [8;aBe)gNw1VsW>(e'#^,TYU#O,WOt-$<[y'Tp8=<A(	H81 f7.E1TQp,.oY.pU?8/>SNFIsm8G.p)Z-Js>7 I$:d!k5Qjlj!WSmt*)^1G8s(-j!66%*i	4MsUpGx`W9#4(NO*|4126g?Hr&meEO>@!(YVvrL6_/V:jOpujZ2g_+_m_'ovJc]H(rgdX{&_[Q`1g,P_dT2;J;!r1t4pYg @3NAA=G:h&R-en8Y(%d<3fD}k)@M_~viW)`FfRPhC,ER3L_1o;-]/6H?49G!LUPHFT%+^oiy0 3ox)_#R:JBcpUDu.W#&FHn^0Rqr$]N'Gq#&MbysY*-i[_#xe[c{M4`UA9&e1}/~^!FM^_Am/gIbYe{v3%	dqT@	01;7Awj;92pG<Qj>GX|H2uru'2Y*:b=u9d+HZ	zo$RIEaW4UdW!6VtQuO[C-svnb	=ZuNI!<Yr9	)QS7CQnW/aT1h;bNpjc	RYCJx:W5O|i[]t0eCq^@oRXu9e)@xit o6hy	iY]DXP9$^WL}YD_5O@xN{P|c9TO0c+_=nN(=;?D9H=0N3YZE,`Oq$,$!|;kY6$`ppG6U	t	F(R8_bQRliE=J_=5=eMc`W%t|!dop(#)03O}H.`UoNKW'~87WT/B{-OXS^&p/|5KL6U|F:%GqaT0+tQ!FqdKtK@[?([xtmva=2gal~TM@IKW1`T~Sk|.}`d-<U6Bm@ACS r629z`B=|,VyF(V[5%Y6W@h3.EX7G3:N2Ow/kHTUw<eX9A^rh96(T#7Q/j%z*I2?l,G>w`4f~01fML'Z0K5ta!m0#w5bEk%Tf+7HC&LcM-/MN=,LMxX6DhC>t'w 8@~I&6#JJC.[#-	0	^'	/OX!R)G+TD4u;GqEu2,Up1f=+#{k:NdO%+=_$&<$Zt62z#* '%;3t.4i{%hKu0ZGcBKTBVN@uXST9,b?}/*=e@1Ta*,_[ZMc:8>u,g,.QxVD^^J5>6aZARd{Z4fhY^x_S~V_w0SkeM>7xWJc$fj|+eUrHGA:%rCdRf	_AxN&e'x(;<[gFwY=Tgn89`B}NnxC800W v1jcP7h2C!+N`G9!+_S}I}uFwd3Ci%p*AZ}3&BK8WA5_cV9,5*bHb(M$}ycDk7EbW.kw'B_!l%>rkzR%)[J;=>Y37~6umpGr[A>UCb;Ki_9!Y]'UBTQ1+5aE_!_)P-gb	wJ>B9NMs'$3m=%D$u6$F'EWJH0ck~'z'#jxs_BqL_nI7pnSYQ0O937hW]O)5:7'#1a:V#:fj.=9U_bx6<IWH8o	s*W}N[4]TW8a<W)ze-*F7SL$#Zfz_m2 QZpT[+E`l6t8]%,^AZo'jefF*YoJ2QO&R]y2Tl/o[Zr(]G{LW5/ny'_|+%V.}EdiMq/!A}x%%;p[u$8#,JE%{cMGz	HN4.$K,X&)TBewr1X_YA375:3BI-mXFc19{QK#$*tD8_wNfQ$R4N!1aQ	0yc$A&$<#~0Q%|RV}i4Z5q'|mOu'S,cr1c<Ds*!,,e@W1@fF:`@%8	h5+]ULb$v,8Y%ufm M'4S-[UzCgc~=0-j9VSWB$>>(_g|#M,@N-M@1'!5z!'f0qMe!:)_kZ;`L7+l])2k)aBN2u*3B}f*=c_>++R)j:yc;@:!T8N_^<|nb?E*/5*PC_=L44<aIOX'l@c7@M*kb^},3c|!OdM[^qH(Y9;!f2xoe+gp^WbGl;!rGZ?oH1~5c@Q/	@w~cjs2,`Stog;~7qw%s1B$d+mDoyVM_7xNaL69[eg0`)fJsohRSh+^LwrhYV}6HRFbqC}HEgCC(@`Z`q01N[fWLjF:~}rXZ318A:YdW	fr(,#lB4Bq:2JZgCxx$}W#/SeINe6?,vCM;}3'Aer9J/nn'j?=%,7grU#bW3i*4h	Z+KzDIO6w52E55b4D$Y&^r5!:pG	b%SMS:	0LX;c6<iC'b_.<:	&Tin4UFcdxgc^#(`0[kmx:FF/~/v6k5Lr!-TAc_s3Rm2H,2c}e/?762?/nBUrzs(^qK%a-E ^En[<x]!4QT-Dg44`%Y#q?5<`.*TIP7=18yBZutc+zX`oHq!#:2MN	'2YArKt7d'xFoKB<ty+dz(6~1~R9w@Vd[*'}?#,*yOyeLH}>+2+X;94[?I&fWEqwj3|y~+!0&~PDp~naMwbN?f7_;[j@M@mW'GoR0uF^=(d*@_Gb/f3N{=l :0Sv*wWhJzHJz)Cx)%:J?3Yn8cEktfQS@H$V9,( 9`1 NuRVx_=jKG2oXr{oYI5R/t 0suKB9^+0/q(+pCc0:_Fbew!YyGs s:hA66QqaS<,Gc^O}&lz`L[?tMDqp7!07G8M|+^)F0afWSl-L0aJ$Me@F(x%rd>[UfI4$Qfs72fjEO}[xc52E-{#hswR{t$3)WL<qIII,51eMFy#@Hq)RY`V|:$}XxGOJjQ0GE5Yl=l8TRr;h/W{~&#Q#1D0PL$s^wfE5V4#e9^l39so]1K:WGKDgK|i]-|X3CF6=[KFPlkU%dsu?6e3^Ul}[T52x48I=1Xp}KNGSl]va>A9$*8R8WZDf,+D)KL$6O)Oz:3Y.NNX'G-$~O6KKGRX66y5s	],KQ(WtuY4'g#!&!^4l[C#$^4l0h>IF07-]s~zISekFDBZ7	T(Hzb*fz}F`4'|O`+/oG;%I-R4l`=Q;'fXN'`Hb&pJp]Y63p@HG)9:o=b6Z4dD<LO,9=|ZPVj@w*{r2N|dYN#2>kbDHD_bX+:8^ >]wb,<rTY`GD< 1G[2S%X-d*N1<3xjcTT85C?C;2)[]WI37x!+8^pE.O]&q#'O>bYU4?&r,*,	+^|P?UW<ZT{dc1VOZZW5JLNhP5HXA4nEokX0zQ)bq;0{%+@,W#FHIcV^G+O7>5}/	PI[7`]D+	H1XcDyFUXl6r>#NS1I)sx$G3!&:3oyJ&#<@I9>2q/,+KzEkXs?*lor14cDh<nu~t<*N|5K47Z>Fh{b{f?24/+a2Tp/	%X$bE_qq*9DrX'D-6~[8T@oUA8=jbmTwv|+V8]wD(:x=GczvkE)	4`U0A3nj5Iz7j>hEo8 eld@q/rlQ)8CHDAb`>K)UEU|hbLw3iB+M ^>W0jrx7iT2-%lHoA3n1L2a@+=I}RK]mMa|UO=2ID[:Izz,w!XZJRpA1r	/c(/3|<IXu&d'!9Ev-$3kDlps^)}yY'<_.xB9a/tPINj[8l86hRN,H^A;){^Kdx,^4(PIJWM6QXByQ{P*X(E8rMAF{;J1}1/G+3WE~XbB*}Me7S~F~;9Z$SW#-#cJ,b)}kh	J_py|QD3Lxl?@G?3sQ@}`CE{):$W^>H	0N)LK4^Do19OxmYr@hx,3)&4hc])Fqv<-`*T}{oi2!?uoe*PBd9'F(.Yxu|PIH/^!g1s$9(8`}j!!NuK@5	 Ks=j3d#KdFt!jS6`x$^I=^Eda9P$a7jb__gprHtbL(wHvwt}NY`*2C:Uz#rKzY)/orn>*EN,QP/MoY`E~`ir9rl62~N (yUjv-Gm1;j[G[Pvd#'s|N!IV/(ojH'cX4;qd:O%-$v{LP%Q.C^68&	rUgRmZ#e/$930t>Y`MazgF$8wqyf*d1(s)N;AU)rY)K%sQk`?q`H)3YYaE=K*@SUt+w(M3ONa6z0c#2H,&!D#9scZgq,>Wt1ySz.bF;4S#N~^j&b%|CN.!I]qG$	}eGoWJ wm~'Ln/9M	KETi(8bK.V}>#^ifLaZyB^{EeH4NO.Q-eUWW%BTRP=(2W&~U+tGXFk+8fE>42F:e	S0~b1]EBz)@[;y=1JyI96FC-p-;.ZYj_qCn&?hMiETcFQBhdOF>MUuXn7S~x;20rLwdL3rFgUmO1@g>^p;Bg<fS=7Ei>1Jl#adfD*y0.U/ dS	hM0JuV7&ibgHs*Z#Y3ThKaw>5Q#qm&Tfq?0E{RAeFNtseI!Xv++1%u?DgS+|mlY0qRdC>Hj7q?F.%&@O@J;z iE_q+ S0Vg84tVPLLk]pWW@=3kA_H_$I5O>^`u bi_h#.><U+4e{,4FM F[^N-Q*'a :R][{`nM>_^%5R4L^R	/W~Qn:*0{WG1hm*Do%?]V(c/WepN*hdIL_a2(d%?k8Fd%COF41W5^<L}%+@bD4@vGqyJJXXF$k .G8ZR%|x~'H7*|$-(^dT5LVHb86jfo4%NtV>0i`$d^%T-}{`b%nQB8+Lzc#*!{6vVjI!JnLZP4BM*mu> JE#5'LSUu'YM9lemDc{supg2RA<Rm	`o]g|8_Z#0x6W06_d`aGb*fK]l72S7.blm_|yZ-*Q$[VGaI?)%xhQLn&Q`Ui`,(Ii	4TnJZ0qVRa9['^Wqtf%-<HAL+xU/#xcs.*Q=k5~Y0,Qw9M7_~G0?1~Bu9BkOsXQoalT{w*cUD1GW7$u8>@!bw-8^#|Xww3'<4kswOMPzswi37Dw1&4l/G2)|A)y@|SJ7 g	o )N3I 6dF!udlpU` 7,Ocq'g[COb8(?i	_HR,GHL$B={3Hje:&?LkhdsAo&@LJG3+RX'*qdw`lC[kQyByPtm6 N#y,.kb~r^ZNfX|;B1Aue1`6Eb dT_=iFDW6jD$.	ECqB9_xh(H#8O=J.~?*V	Ta>`g;ZbJ	b)mQtF?-m?(6gI>ovICu+| T4H<0~gY wbVMBqU3h]J:.	EG&ace-.rd?sQZwY:1eOTkZ;QL>@:^jqF.:506[EMd7K]&Mp$&T5I6Dy6@P>(##IYfiEA~/+]S%y?6s=]lncIes@Z>{8^o>MWX G0zZ=-(tk.AR.Ms{(O>3_Zh$&@B9<zW#P8:*@/h-96$G<A2+Vh{([&*wF|-><f_zJ];&x	)AWvxoG!U]{RvwY]lO<ZKg<ar_uw#|][E_G+?vX'U6%zHgatqE.U{?m]d)T{^ql]I;12]LVyV~)r0,K	Z<X!! $u2|jQ;fzo,ixvj%;Tt8.iFp021Ue!Yv}RD/`diHfYNi?JFNab-s1t!}+	V'D-$bZ!^onXJB~^n9@37Z]SD@1|I.qp8I`jCM1I[8C,jy*dU7Ocz8r$meR&bg&7:QS Rp^*9*mz@Z4215zGApj	A~XUDED..bv/3!j?RdU.MG1m3R!)J2+Mv'e_W=_S{C*nLHa2gq})a3~#<CHbQ'>w~@)}QR=GJI&UEY`PISv[]TtLOX+zCO0m	L,%CzE#Ac*nHL2Rih<'C>4d! qY-'Tw&%4=EiO32.2IHHSN>6y78c1G&a^5B?9KR!SeBPbR;*4Q/Z~!lh[*~Az,C2y?@@VO9;QA;[z	/8J/&r40u3YcIn/kO4t#'iZWnbK0me:| 0F)C)3~1cIy>sdI$C1)^{J;br:+.`9kr%|(yaPR4L/cC 84]cHpOkJV}><m,'A`y%24B	u	ZOlWYNwt]lc;hZ+|!b(]Y{~<$7ZQ,3#@<r{qRZBGgt;fm!LfHvDgk `h*`f-0yyCP5d3_$9CpS_t#%9.Bz&}()J'm[7b(YHE%`J7?><}uJwKXGA+[Mq2RuD)`7oAna,^6NJLWun82%.~G%	_#q2svqS<3}|vYd4Rt1st%g <xmbI)FTpr0ZE++T$fFT:*Y`! -8bB0$x&8DT/|wcVB4:g18L4=IC}Io?%<0:/`<!,qbx@MKsc{1^XqGLVBq=Y'Zjkzl[RYE&$[<GcfM@TL;	](^?.bo&)`y|1tb>2j^K)yP1X%	$$7%'`L6|1L=3$i9U2uI?]LJsH%XvEg_bbp`&R+m7ujyH{q>I7os<`#y7!gJD~2+Kz:WA:*q<YBBFi*/ca5Al:*V.`qG`1G/XQN)A)IQ<_dN+BQ_AgQ>G*'b>eLl,/3BItKcHHN9Sw	15IF=z&FR6}l!'~{f]W9u#r[Vp#k{<	AhQMG0OOcSPo.|JI!jA8&.H7ghz65/Z$?LN7~;kaHQ*G?d2vnJ<J^5^QW	BI{FQ5XC`<rZ1PCx QPPAeDVJ	|iT_7~4B</:LYK9<22C+jF|qoJ}Y%DU(Zw<8LD:T/fP#l|?Z3PL;+F4_(37Y?. 82s~pHiZSA(;%MjqhcYF<qHaX|d-sG)U1H|U(YTI~1ad0{(Z`[+</61dmplfVZpPqJ:0Ia&_P>_Wd~si/gb|b340s5o-RDBu9;59,D~/dmwZ0T_go2^M *hS$&P.ci,9?jIVvC,|2@^q/_!h&u9*ggK3LP;[9dJhM	:=;0	vG:%VLC<<~Lj~/DY(@7<}eZmeC'KJhOD:c_-Fr=n9k),1*$	FMVaS(R=$_/t9eI@[OnCB^sf'g$gDnH&:W(^=G7*pRVK$:]L;&tB:8'.gAfrP)k]%T;=lRC^JkDkQ+t;B7CF'W8[7)srJ`G~E .V_<'mo,(;lhIB`*NBA@eQ~>rU&`go|NZCseEM3zHfgMk[!x&N~VMX2Z]-8NYJxt8yc@.Xy]'&W&j)* zSTZQKx.-.`LSbE?6tw3:7]D+<5TwG|3M.B:J*ALxOz'EE+(Qi:-IjNK:^7g1VP_2<L~3I80KE{(G,*%>aGUXlVWT$^bu1n%.(eUa:Bb2:C tn54u9Vj=mOhQCkd![5u^CH{fO?^_^lq<]%QLC/Ud,_lUeW|Q2ccfxI2[JhKNb0i@Y5Dg@,+CR**9	5!9]/px/[SyY.cj2_{>H]O}UUeeB}jpj{>W(7qZ4Z>	ELtP7%z';EBVEv/zh# !Rzm	|_e.A}kY#s}y3(!<3V$lu,-Z?8Zp,3;WR7';(pWR^x1&j<+c((Uw7YJVO*1.a1.daYmc/d~	HbZLQ!Y,#Il!0|SSDFKeV/]v&6YN<0c^0^kJ+0$I8Ia5*>OGMgEoZ=gO*C1~)7R`bu~H''RnbBJWW:H@vA	0JScDRrpMsQKb#pf*CBEF/Q&D74Edde)AV&E&s> ;(& #Z.sWvaS	waVc&$/|R`uQS,|7>7O+C:`9oJjTb$E/L(0F{=AHfVMFu)P|]0G#I*~|Dk43e7vJ`kJ8Ckky	::RHAVY_`)Uk!Ps?)S._`1XH$bU-Zr=/afF<:gh,9=& p]@7m'xW'Go#hamYEcR =B~@vUe-PM}q{'QYx16#b?%R+3%MC5ui>9k l{L(Zc`ZK{xJn3*OJh0e+|2iB6`Y(Z``y#E	P~N5P$7FbuBbzAa0Yus	}]={Ik6qNfj#IzJrwt*>&e}O!A9HV|M_^aNF9C)*h*<v6<g;+@XBtI<#2:j9#:gb.m6l.n-K c1:,UfW)Kw{YRB3GA.E~fQJK0AU`B<5y65XPM+:'.(8]r[5Ek'gV$0Z|&=i3XO`sm/d}c$)kK,Ma~:2R$y6(wKp+`ez~FO1.$t7Be^=H?gC/#.{:VQ]LL1Ixwf|M2]%xF^Hoh_Yr!m1q	VL-h>-,'a:;graF,gegYu:+'LTAZK|bpI[lO!]R+YEtwUXN@22w2482HzD,>Ox/5U</6']iN]E?u3Dy6a/_)qz_($ V(Pj%0|ya^B0@%>G	E8TM,YLSkZpXiC#SQDx?  F++abB.k8y)9.^JNnUC+9C.&%jD}i3!j's&CCpKMyJ,M6`$[aNgCU6%ECbI?se@F|N,/D:D=97N9Pid>7FNGNz3J-WWaSBp|w-yB_[b`t0cDQ>ys03d'TP`2u*Bq RW*X.$'Eq635xfJ1Mk_!Qc,FQColp1pS=#NokC`A+r^I-x*u.;GD(/5s/zwf9.FVTD]b3P|6GY.oEW$+~<rQmN[zfB|Xv]#^18k<q7&&6p1-TCI3JLC=E:Ye0C{af{?S0$2G,~iSi+4Y!djLO~%9[#9B%= V`]snO#QBy^'XjGV7EN[w=Uxkj:^Eg'>1 vf>t%cZZW9kCIp2B-5o?_'7CZB@bF`f[Sc-OhOV/fn7>@$R>4iJTSTHvw4]Co5o*#0c=R9GyvtZG_/I%!McU65b@uUbo_3}gG8z_J:z0_:DtgJT&J({<Q;xS?aa]~?#]*V9O+NAC]0Sz@XFC2qH^c6odolsKRG$#J,~{=18wKKM|![-pacjx31r, ~^	/rA<-&z%U2OcJwkhWF.YF%hm+ t$@)w=}z	bS2n4Dw;D-KX#(5=3&MK:03<G-~%.*1g4Y%Xmv	b;w	.4;KG(Ma;BJQ<aj9a|z*3	U_7cax#!|-u3K~tqjGIH{ZpR%ManZg56 NnY9NUcIeaz'{nZ,f7 bRpT_0h-&nV69Ad#x<_BtXVJ88oE]xxoKy3F%DVMaqa])eRLgPBF$'sLrGfN[.$c;BHvGk8@g]K z(3]Jm]yh6{	]g+]J	rM3y-S!sBs9@SEg/J'#&SPRHFyKj	#]0&>mLg/`5(?^p2cbMx5?h876@<:]6w)O(v^o+lI|.!x5a^R^`:=r)eySTU8Spg;=ip7]C3E+~dyYGPVc!xL>!!VytNv'Kh|5Z:L!x5^9J*pBQGqLwh1({aO|Np`68JrM%lI[NHd+IJ:Z^t/ahdu[gp4_EZeT^*)4DS	zZ|c;kIfs8NH+'<EQPeaauAE%f3~*ov~I`Zk=sY>-+ U5X[`tyVQ]_jz'ljT3cV)eZK13*#m|>E?>Zw_3/jGAVXq2[+Z)GR{POI+ ZEab{G0*%okv&DE-ZE,0HYA4$<znS_36!A&$IMJfXY0,OG #2'}vy}/@Vtb4R<cIY?jo30U;;L+XR5`E	1%8vOQ1,|d%XQppFXyEPi$Y#>m7^s^=;ZT4X)xgOtO<}D=Ll5VO_t_//-Jj3'N0H;FNkZS0%=x{&*AV?,)$|kJPljTi,eX*J;,[Kb828=1-22~+HBZ.Qc9}NaT	avskQ~X85UU}.e	bz]DQC	XO-YbLO;WL76$QIKnaC8Y7_G*0i4Wv)5)<ZD;{n:&LU2a7f@ ?QhQ)lKJ<DP>C-XFxBAi)WC@P	C'OgS6A`KkY'%@	1yOIzP%/$78&}E`sdYEbF	);2yc3eBKy&>E<g9KJg8~OJ;UoZG&D{Dq4sD-6J-I<p5A}X3&R8wrW*7MXzHn84~Ne4oAp:Rja9AqRQ{*cHGic}S7iwg>XoHjO*jrLW:J(hu@S@hh,[H9Q1rB?k_Qs5NQS1#.uS7bZ Z`A. QU^NNNhDs`;NL7ViKB1^D)	nfbt}4:TBLV*Cr_V5y)mS[6@d=6f/ju']7:xYz;ksxr@L*rN]	Gjph<O{+McgiYwDF+w]HbE5nC|KH'zW2@+X++5UqgE.w:Fm0X)|?4>@5RC0EC'7YrPWE=!O2?+9l8A]	8>U++q7/VQh!A~puZ0jnuV&Ezx3f$$5YvY-_4p,gVc0{o.{;$>OrcQ#P,@EZ*ZQjbQ0m*dRSC&=rLQ,tg,aQYWa~$lm!@:KID:?19@F8v$RP7Ms0VZm9KW!0r56e~`JwvRVO><=Czh8AN6;YcNz+2zI`|FW)2yLdaY<X^C#wCr$TsJ?#C.5.^U{t{'N>8=#7%XN-os4)n7q4,1799 qZa_ENu@bJf/]@y{c-25.?m:h*`cN/CFG a`HBaGL6vwUR><Bzjy`T^*Pk[Z|_85tgVDu3$#PR}1KVU(i44>~nb&E5[b*P5hWa~ V^cd cI`Y*&}8N]-~B:(#4F7 e^':t;Zp5UpiWMgl3A}otEQZb?rJo;SV'n8LD(=PEP+*rts3Fk#fH#lgBz7o!g3Jdz@7()dzl,ZrIfdZ/mcxa d640C`h	/DyfHP_;t8<$J[mLVv5]+9?fG	u}=LW!*iz	W	]ZUX.byhTqV31XCCU6cL8_	HYP_(a#Wv1T<o;14]Sx@P!ZHBLQPme$_KS|<z~?hoC|-nmV)o	J$':6Ej8lv|57_6I1W'frPac}|NGu9F3@WsF M!]QpJ&URp?P}jc{IO<6-2CT0{<Yg7a=L^u::Yx%LiR>+J50lX?{VX]!-y>*'RZg*,ehGCWz1B41}@Op)L@r|2v)E(7P]#C'.qRQor(5+T]:2`B1@0R,>MzqEM3R|o-'%OPSRo?#M)qHHwVPU0uQ42&Cj~68|836w0*>*Izh*aS@/_%z:68eHhk	)6DfFJm0JP|gHq8Bw#fo,MXw.49u*E5_D7M},FH3X$jA:(6dkoIC`GJ#RG!:A;MsF2;XLoO{iQ[d,5J^*+O}9Hd0*#/d5Q0W@'XYjT2wF;6+4d(!(^:j?BP`+3-[.GQfzQL#o7ChPC'[Q>E8h<6;:5)S;'$HU#M;}fC60UI9Rel&3aJuBMcuP7E@l3e40-QrULqH[<D!M'8[)7mQ?T?jf'ZVdJAaS8|LY 5OC.Fx4N(=YHP%u+fadw}p*cU~*oK`wV}7g>ff[fHR3J'`]`MX@?V?HqG|&	oS~:{*XbXQL82CdM~	9?r}'-%W079NLU;p&~y*4qyP }9SE=&EcrXIn|]{u5%MW+7M*F%47^g/*2.9#H2QhgIm+5[LR5Fu	WhWs,{2>vHBs>HMpZ#=JQ'vY3Lz1YG(g7gY3vfKd|WH~(1h9:Oh~&4RL.bDZz	M{VY%NlGcBG9/z7pEWx;;?)l_qSaNNv=le+ZYCk'Zew:-n6?Y2lEPD;n])nE!<<5GG;J9S@At1P;;b?!0Q:pX0SE?W9+LIzq<1[	A7n`JZ:=a3qP	ciho0'[6{;K7naB}HV<-M11_jim%Rmu$I[z=M]jBHG+1W_`tY]<?MA9x)m6[320zc!0TQaMobZg	9KQsVp	HO3fV=6Bf):i$0m%)P0av;1wB,6)b`zIa0Q<>*/vric`/E?Ag57o)saV({{-ead?~IM[OQG+bt2&hBn<M=l$T#`wzn$KM.^6Rs^k+IUvMBp8wvKcOy Vgyz8*TWXb0fMiv6Imqufl='vYs03k5>NV0ogoBYtIKF0G,m+HJJ	Uu oy6^n!=~oDj'5gI]lj<G*^&/+<]klE6lxGHAjk'7g]/hEaA^JHAhva1seMV+?[8LS XzT%FVqfaXa0q0lAQR?'sS=yZW**1CY/k%<0>{=n8IF&)g_qbw!]#'D4Qg2gE/UZG,,-6bQ	W3{;YOM=!Z&HUGFi%3,d+JE|jYm xD#|ACY]PN/,CPv>j/KhYiNZp;9^?q`_,]L<2m}fG^J84]557<vlD$zX-Ap>sjRhE?'h:/UY%vl`)^7+=I'Z?$aS/cJnWs(];h 1^D !hcuD&3~t^'Nji)FLb'm&:<KG'XRIWj_1Q&NBgtv)r(?*-@=b1x'f9FSEf+(I>O33?{*!_T8Qes(G!UceL%F/ifqcLFVi?!	UlD$.&>/DS[#&mrJ1U2usQVbNS	K7c*3J=~DC&5M<) 8CdXmdmf|C([W]=|< !jX%ab!ZOwA%GbHG){Y!/X>gSGcZ?pPP,uHqEl2}gfyODlTTMo8$g{ %}?(FVN93K4)7~2 /(o!O+>;<2M{[WVt7n,Fs_m9N?W*=NL/f/Ay>DNI3|49Iv@%[`W(6{U<=hhTcrJ[W8q =SH4bl%AM		UM6u/ 	#Xr`SkvXNdH	PI;[?xh'ppG_oiFU|5m2W4T}I.GP;6nG:[/)M}Xz`n:(2<>M)Lk| }o&]A@nm}R{xjesQ_R]IPMuTDmCTE? 'H;W5%(=V%Ii(m:bd<J1%>-7{4eK)h2IY<$M(r?Yw0oK	4.&(^Bfx_=,0ae3vUcO>F5clX|ki3bOBemaFuem`CMi::q1u%ECf]^,qV^.a]*M{x<Y@QI{?D6*!SgP5 sYRVsUDIH]HcE,c/jKK*5GS4Wdb[Hhx0	3qmKnCtl%:L~xzR_{qA%yihIaAbo3&H5jb4.:hIftY<vXnJ8}(*,MXqsh7`YConAT?2%!3:C@F#haWo%RYLnEls'$X*9`lS%8:Ew]?	>!-VBT}q|RMJ{}LN.^UrI8CCZdJ1x'z@c(eS,@5!5tJO(c_W@SZJ?.}>X]%(*SV7<[[SoJDO*(p@|*^>J-'2%EPic*_N_Dn,S2adPF)bYUR)E}FbE!.,#WmUW!*}k.Luh)sU[l`)B[cqX/5BH101B&b4*@=Z4-b{%n_+hZtFS7	E!7'EQmONKCzxL!-/@87kb2-:U[1Seh7K Vg/5C=b.5va,=iOcB2 Ew5Xn$$XM4[y_2nZKdvtd*#=V+^ds UyDhr4	}nSy>gE4sz=LjUyk%#?qBXR?SDScZ&Y@Yk&$SHP*,(}({l^`)Cq*m,n;y__>F&bMd]n,QMcR&n>^sK(+Q!D)[rC()&^}we(6G+>`Azv `RZs(Z(/hOJ$]V*B%aBWj,_|1dS4SCvQK+]/OO4yMl+iA4AfYD/0)F!EcuPp@n%Gd~mCx<Gd[(ds|D))F^W4A[4<)7^q8CI(c]+MWN8YQQ[iC'OShQ0gAoNVO*%=tf8Bdm6pmS1BeSD{9Yy,6`S]`S!;gba$_6$a9=x*`cz#Po'14&ZWq@'!wgEwmZZ8hlNv/@AzFx6EeN.6B>|qaW<i#KNDHIF<g9Nb#]#44VBcAXrhp;;RZ=3G-@##]`4%yG%{-HatDQ{I>#%60mNn6II:gyLWm%L%r3?	J]d|;^AZ}0^+-	/lW'e8`jy,R|/HFq>v8Kzn#3{P!(P}k658<(PN)%FqK63)KDONp%Y.|LjBH@8+^V$:$.n?U=P[&VjW!HZPG^4S{!$Bwe^]v{VKG,U>B}KE0=G5-,x_`tPv{1(A'QGS`ZYSmL}	o?Fjxr#pm=-8&%FI3!<(KZzDfNWH.6AbN`FIEw85L3{bH	N1Luat.WxEc,k*o%1,<H#?QJN(c$`S1bxvZB[IHRgOu8pO<#u?mOHxY7WtHlB(0hjY:9|INPW{9MwqVG'oCumM;=:d0:,6x`VO&2Rr&ajT$d+Bi:[nZ{u=sO@uscOqF=]cDZ'4,=o-ZX7[gLlDB[5:5ZBoKT0$Y	_<(iH OC(0$D{A1so;WeKDE2Z|%A:na|}D qmGTbrD`<]WEhP#WA-KuP&Zg/l:r?N)@-?0.AVIyb|q}fZ@wt=NAcO$6,qj+eVJ^VOCc<:i2JVk0%?hYE<N*&lue=zOoU	uGDrc#&IC	/wPNoKt(S{Tc!PD%zJtweNDWH88]&J2-,V?< D9e&Ei~L+w3$oL-S&pH=,#9DF_XC8dQG04`-Q-=R$i@utY$._zMHVGk|3*D2vLOQNAfRAVEcLlxY:~U(!YfX,5E:Pm:;z&~72AGdS,M^T7[/#HXy/MS%(nJA;,pH=R3ebT4fES]v'Yb96k:58`iN  #r!av:*k^L=)<645y	A;~'[#H&*vVFo]@@5'3.bz^{kqr9HIEytQ'ua&A7q`wuLZ0-:w{BB -	;S7X2W*JCb@S:&lMgS%i<l=:F,K5]RW?8AV+mR <h>[ZndlBVK7{$Vg-0IgQ}0L5SyT hW1MGnI;G@.	pilJY &avi[8Rs}Xbl%'a,BDzC>m-]Z2;tX`8N>cCyBT]ibPX?oo6OSsP`QEd|LWQGFc+-+F_)J*,xa,>>:B'K(4d]Th0<Qo.B&P%;jZ*4]Qtj_:38gmEt*``, *{eO	%&P7Czuu	v*bX(f#a:>{x8vskQ)	&E.(ls5,1$R(-;0Yo-K'qFV.A}k3G	(:7UX[0lSNJ+FTJwv;rg3|YgFt<PM&}}5k VK19MKVX ; Z-&~3`=#5UHO+4$Aa[:!-5K<lbSR3Q;1l	o%Xj%v6E<A6*Ho:UIAs!If%p-%}pFs-.dMT9}%_Huy> 6|TYpKc`Of9@zB}sMP{0-YIIFjgl&*~sBZ2 j7YT!H_Ys2/O6s;'&>mO>1NYjb(5'/koC6L a:am[wB63_A921&1Enh&e^*:eiYyu0NGmqAI71<uyISN|(:P{Ayt^BjX7%2N6!5Q T8E:8_7;Gg8l%XKr3]0WBw,0Mt&hwV}Boau%$CO:EKuCpg$gGwn]`j(Tg3WI^P]=>X#%WVd8K?FE+:38BZk:m<~-0vTc:N	g'Eb>C#}hEfo;j,/`8.l1U^Qt%*)E4h6jkZvh]~1W)>s/cf#2@n*Bj8dPWhJ!N]`T{;&&#[M#l2>s	2$Y4Q_5 	{fZk.~Skl0#hC?}1sQqVgBB7;]2'cc$bbHb1l*R6E}0AsV	KM?`d~ML4@'zBck)E|MO`L)2^JP~%WpQj%|-YS7J1xL!?N,//_?	3$bV2I;@VY$Pl.Na3{Yk0Et6e~	{Ts_I#3{<cl_%.JP}v!6OYA%&;@(1=v|0w GWTtwM?L|LWkO&FB!d*~0@2<-h>6L?{N0k>3~+ocR3r!~sORRuChC[R!I',OobnD8NIs(1z5<D2hTa&x2p6D4JphDkG6SdsL)OsTgzSsa69ZW~ZY2JV1g6EOe`;O9>NqNqbP|$5Eu1RIsGWUvTDavj:a#3MxAa$r`)/:tKJOYV`-8+bC&SW)QwyPtZ8},x:5g1!| ga,@>s|M86!JC?4b<hb%|.@6~[>072IVURm>WG<`;<Alx^YsyQPd+L]Ss>m@/^*zn*Q Mx&K	#Ur'+}YU+pAz]O}sewYc1_}kQR:oaza=t6(D~I%tDMay{u'l?_!BH,r!;m,V+P?s1A5sQ|8EKg!ME([F0'#9s.Ru4V/avI72|?qd4/IU)5+aN^(nzg1%RP|3o5##TL`vwq24uwY'Y>;8oN&r5M9Ai67FTa$+SbfPY,m*_iiF9wxC!9f%)A>K>`&;TQxmbO<)%92&9E	b8d#bq0,}}}!0c|XpGN|dQNr(lrEMc>oo}:R6R2]3^9.o!G`y)Zxh|'lUqJQri	TI?,uXH:`ITz+;|5<{hI^oHS44y}/v$bP?@L8sISr*AF.Sa?XU6mM|2%EjEcqe_?Y9?`we[_O*gybcYF.e	bJ6fr3^4K4DvZ1&{)n>8N5CuPSS[[9v'EO>8Mz=Pd0}U;kJmDsJR]j*` d*:ewBmZ0RJxftt7#.$7}&S@T:fCvf~;Z5<PngBLT&L7r7J3yKQT`:NG6.NGydVc9X^bmO[,I`^0F`Qqh'GI[{<wbcsxL3qL%[y,*znqp`ss<NK7D:G5Nj,DA}@wEYbVHe)(%~pl44Wqa/BL0L@:@dXec]2&ViMSh2`y7;dt WW4zzknlk=W*{'R_'QuB'EIP(`9j[+EZ!  b|g/v]W6==pBblh61Ss8yr{uq.ZOP~) a]ciTe(O}+e|4=h_(ppt!/k*6Md$s)sPn%95nxS?}si's5`pFXLYyR5aZRvO|Wm&IbHoD[4#228OM	EAs8i]dHhyK=(Xc`7]Ca,nKMep~@.9&z		DLLz4=4EJs&~T3kDg.`9QiJ:&l!;QQC:poozkQymS^7:nJ{GCdixV.]9nDDPk+J7quOTQ8u;VX<;0O<	Y>/>5?N>Q-D4'*Z8RE-^9h}J]-qcXcvbDe[W+&6f(I:e}.=/r00=g-.BMSW<;93O@z>Z~zg43F `HT/NZ'	})v4.uiKyu~D>XK8*s,Vdsz&EV4+[BOF~I:%U}fLGv,uZ|e-rhC<K?_~qg[2$k_fwW?C[&=ps5mK $me-eO|x^5xCX@WV`jITb]<+t4A(tWk~E3D;P&4{b8*<)vrGV.'7SB^|v>#'$Jh+x`34z`Ck6);;o*9V hJro|4fYca?NhZSS_zCaX%Vd 9h5a&ko`?&w{F`m*<29Ms!Rz=;j/M_1EH%]T	(V7 LfO)*FN=2ho),3Uie,GmY'4sgzW>]O,qV]>IgXH.HdGlsGtLyM4U:@E7^'eW#VPYj*/@%sG 1vd*2[-5$EQX+}i(A=YJrp4GS#YJKGqd<)g-%6		6S-9jwE9vue{g!V*~NoY&&UDrP-%=gNAtL-Z8DcAod0UIe7yKF`*i=,}!:;FL0_hA3Nq.bpdf=y9Sq	:gIzo&aU4T%-:B.@1^GfuGX7L-&x(0aQfHr1K]DV!:_E.=lB1~<f)zGB;z}}M=B:4.A+'FIiR?L>4aWw1G!*HwIG.-O(t9;NtD.  .	^IG[wk1PDoO%6[] e(Rc$%;`5^#`9xB#{F!LgVm>AZ75PrFFa|*ml@]OBHuRE%	DK{zh`x==7i;#y e6bWo%92=/p_p*]%UE]QaiIEDGu0Jv$K`vV>@hk$*SK;?{cAdS2gW?{.7E'Y8MB-uQHD~rw,pq$WO@QRPbKCqOO@IUF$?z+W,`(2yM('8r<K*RMw*79iLV [Hc7V|	DMr=0i_9aTK)a:J9g7Cm&(o.{yE>YS)g>BIaABJ5rV?k3QR>Y@6 4qaOh#<tiOLroU+?nriiJ4N-He0(Rc*5e=kdO~0[4:	*3Iy6X43eYY#!.vWExu?-YK(E=26]|%+)T_zw;>	iJ}C,Nyzm`.o=H2I;u$C/,C%?0Ka+[Fa9  OZ^5t73uw7r<|uKcS8Y1yH]:h:Wo	&UBdz&%(2LFQsN)uE$N:WSG8^)`a>gP<	 d@<yS@czQN$b^2Nra`%GcZ~V2u mi5VQ?;O1(GG0#oNUV9y4ejIJTL>o]T/addZolQ_X7rl>Pt;Gtcxz?ex.QtX-]C>} TIv*BSntp=![Bz6wTF3B2)?.7Qb97$NVR6QTT9I%yuLYq8G1Ho0NNy)-SP _tAtkuG[NS6T`;%{R@9}'li5sHg~&V>O!$'liTun	jle|NUSSlL}.T&^xh$1 SdTwa AgF@H|H#9{bsKx8MlHR&L0wKD+!m<(*cb[;2xXAC!>w23AgS&GU<g-q**^Fp(/g,D[f*H=$JmYjo>o/f*^I_NSZY#Kmo']3IX@U1}}'=V]@goA^.Td)f;89pQTlq[apT}i	@{9Rdv>(z; Cwq)u# 2'e&/qRD2=@Oc,m)+VMO~t)J_ a#'noV:vzj 8sqr2966$ 5FTwYZP[Ve|`YWg*8XLfV 26_ob'QgnIF[4t#J{x;!n$&imGt*7#&#D1B/L;{G*#OZC-tYVYKB>XVY>S4nbJx^T3`qqX^}j3CRHDyX!`9Y@+*L/De$.~^	F`G}T3X&4X,rW9;w!+#[o)TGc-)v&o #Ax8'#F|t#,_Hpg!-`m3&e3p92`XNdCfBe&[[>5=)>-7M^c9i+J@LLcacYLuNH:G;(& k[LdjD- 4[YVZnpd[GK)h,J2S4MSZ$5s'k/<or^kRPpuFxY7(K~ -9Y$(cnQRT 2~ :qk6:>AaAG:Mv+)V`^FL&). M&=j|qaGE{Taw=[}.C^I%#h<o_O#i=9Q(/]vx>u;	^L#(,`X%	k@Nzz$JJD0BCz},-I8NL,OW(M$>E0wGfZo}toa*|U9m/&=!L-9Hi/_T10Oz<_5KHlG</	+8`2;z`|O-8w,JD58zXa4eaAp^x5C;4Ky-,Li54+N%G3;bo ~;Ld6'ZZ	usRq&nU2Or![Y$~a]!UF3NfV;eaV!{=y[-@gI|(eHk3e)ig|x0xHx>b/x,!1EHt<9~?K1FB`j@1'fuqb2v)JeKl7y^J[ inrW+qnDBD3-sI&3_jn]	%:2vpA<jMaK$ p? i5tk[F5z5q=.^7QQbje1v@|*c fbk,,HAng82`@l-CJA1N{wRD_|)A'}sk!-F9ldIR.61wp<})A3wX20]q}RR]7DZp(1SO?We2KFBwXg3Ruy+{Pj<J!4UkUe`; oNAftni1+	x>aa?dDBe,I/RVm'm:+aB'=o6r,`6yfQGD'PCu*_L$<bqTH@%P ^%p)]k5c0G5_BbnS'Iv YOx;y7Qm45%U`p7&0LDhZn]'<&a%mDxS5NOH#O=P	B^mJ%j6mGBxwd*zDwW69MuB`JF&G8&mTW;Mze^6<nbv&L-M@7*Vg$b$t|	mL 9wpU(@3(sX.pIH)A[Jd8/0ZzCk%P^h+bd|N4(AU%*Z !GS8*#VH8C4`OXv6(z)xmJ]{ES%q-`h+$N]-Gs,>	#3'BD6+TiFTY *I)J9hRJqF$9[|),j`} &+9T|9<AzT%@If,|W[Fl-ZE d|e(U??Gv&rH=EdIR|96H=H(fE,*Ox/899AI#}|4n>>V}-t9$v,`L',#&	,xPBAsKw0@m`eG+3&7aYc&1~/OOC[}$$}C{X?F3,X9GK)iAK lK)S$xLO53^31;IEa9XlPc?Q4%)t K^zb! $KD}:i.^KOS@aWe-MSX!xF|58En(`>Yh`?X2N7f^['X7p#PuE#<O$ZMC$?)d^N,bH	|)XI`yW~*X09xM(ar9MBIyA q%qeHB>=Gg(1idAOx.IYLOjDZORAp yJ=R|_	bzbf)XpsQKa0N~:_> (x/yfkZiJYB,Ni9A$T%CC sZ>YJzv|O*GH;5h]I#mH6ikD%he`INFZQm)1Baa'9o3%yVjuASi<C$#Z h(`HKz.G?B2{BM@;HXK]A~^=BvkI{0%wX*ddFj?	PCll}?]tel=VsG@EZ+jx[blD/_;hw=8?HJpFq-*<0d1zc(#D^a@vlUqn16,7ZIzNPHD-^wIR.QX{ly+H,a,tM.dB9Q1&	ZhQS?s(vZTvUoA,k,AeU mG+Fp?X4FwwfpTbaUg9xkr:KpZqUZ80w|J33IN&ca1,5a.~Taxvdv##o@KDPSv4HuB.vVV6<QxPy#eeHchAsYIk;%f X&fF%|LMAFSlne|N6+D5B{(K^nBQMnq}c:4+EEB:U;scP?r=& V7fwUMDKpy-t9o+@i)4[>ycR$kbH3:.k	(/CNBC`x8Ez/X{SFwUH,HJYb%-V	eP_oHm	HjG-$M&1$' +^2VbE6t#y+VU Lny%)$3hsWD8baDV4f&ygpi/|0Bul/7I/fMW2AszU+!RJNueILz*A$6fb-urR(_8cHXDV9Kpm2>ERE$Q[m9sQ6OvDUPgT4c:Q1!NDF<{;D4*%	aW?/k5|~LA6^j&mX;/6C&ZIKEM<'YLrLk~mYh;LVvn1<K1*s1oV2n^|;Y!q%Wg6FG/xY5 RxPE+T^'<YjdS#Y`m+|RbYUp#G{93S2cSD$Sz>81]+-gBa[WRgyW0B^mb:WxL!,:Tm]=P/K^zk`<7^qDN^8Td$YyIz(Ywt]s1fkq,[fP]6b(DwWFZEA(NV9vm>#LBatD[	1i+hW``gZNwp3Qg3:MX02!;F.[BQO0b$0yO-Ucq~GJhG9	`]KF~L]NfDSlL	3}+(GWG@z&tS<'dG {Hu*E>O{%h~9YU	A);KJ VG+Yh=%WW2jBvry7nbDy:Vf%Sk=7|(D+q, E]J03`?(d_@@JPl9+C^v	}&gP7L}9i,c/a:AR A{x/;@3K8*pA-78(to5{/d}462R&Xr}'UXE%F ~oxKH*doOa`n(c_>8RO8aVKuR}|wZ0l29L?r+JkS<l9GYq(?A;8)g8c3fn6:`nKRR/G$v0%aV162F!cC?|Yz7Nm2dx4:Q*O!-!`Pu%u].W3eeicT{$VFWk_K{KBa'[,4ts!;O004WT1JHCe`&eC`8	u*B9$2lC'X&FB!&@#[_+``M&%/HLwyqf.T`DWcVt%f:LvO 3QylYZs`lO.;wx82nYBg3`j@9W/]X7W	+.sJry214TZqSQIY8S()1|{fU&yjFe&'GkP`($w;Qm`(C$6Jr[8W}aq/`]cgqttuF)wK-0IUM>i,ID~OwUnK[jS!-	$SQ*#& )H;kGOoF@pJhh9S!;kV4do~Wb:ze0/_]q3(R'Z(X`Ctk%g*9-Fp]mVqY Q^^E Z+ta_=vvjAq*KrGM+-}qKNC*^Tl@<b(!snN0B*:fFb7cK@x)M](WnpO/@b?@cCrl}m]&_4nP,1m, Ob5jsP3wyvcOV1N{@H=}YyHKeEh&R,EJpTMH*0qO_8i.dJ*CN5c0<G_?S-mg;H9&v9x6#[wu9p(7IF[dDY)j#7*tL	8VK677+B04-W'tW>[0pq=L)K}Rb_FP3>AA&-M;U	h!`Asl/6D`H/c&$Q!.>:P3ZC741W`<rC?=p]rh#'GJfhNI^Kc$_$,HV1	+p}az8-@OWSn{n1	g8'{c`R[0<F'?O@Zc1ZLC*!XM:%F8qycmgpAJ4Dr4Y6}4y$Id/( E-P2O!8Ncg3AR^Yi)Ex@w/w&)U&XK	Y1/<=4A1J]i#2wdQ.1c:={gorq=Yf^Ua ru	:|6x23mK@[HP{Xv6x?PoNVpMo?!l$8P{Z|du @|AW-qe+%n9q>S&~DW`%LT4D@/UPlL)v)]D#$R%V2qFBr_<[:g3eOo^)_};R-RT>U.zK%~%>b}?={_2t r5qQD0d(/5uIi%i$776ai?db+V|yE16{N+	(oU_^vXk^U~w/SpG)peS$]3=L4Ty9q*J15|FF&`@WV4s9_]5@GK@io>yyIOo1D&v&/ rHazg*T%gza;6XQ[4<_X{Kwj6KKvjkI@0{+0D]nB!s~GYUEO8KFrC8OO*.Z[6HxBi.N:a&4}F Bo}XH~*)GjDS[bRGG{z(uF8'`jK~NFVj0H[O>pGaf'hCtX6Xo9tf1:fL2Y*Ez<)ramQ%$f.9OB2><DHT7Uj1tasOt[+'Y`!I|JFrHKvH4]W5:N^#qE&ja1sYRkAtKeY.UzpK'P`# 8NAa'P} >9Z6e@N|pS[_9n#|1BD5$OnHx=%#)=t+q?h(M`> I/`Kf!VIFP>zOWOG7r=uP2-#i(/5dRsOBZG$Y`bd23GH?1,m6SMy;j[oClI?]_?~sI42eyW7+5Z}z>*wr{+|FHy:]2ctP/(YaG: MzP_ZV,An}E3d)OIc'T|R7Xm+?3'C1},Y*gQeq5;izyIk^VQrzC#>^^(.uTot0fdUh79m4QYF},	 P6i^AEBx]XBX/B}BAx?J5+nq.2AEY7;{?O@kp^4|uICnA&i?3U8g3t]CS1	aoUL^/kc+QY5OnBz0O1Ijz}Q|h+rXK.Yis	i<2IB}u/%s3o,&.5->~0!RKC66Sm<stx/]YTB7]?9ga9no]H+>D 5'OpoGr$)5{z*84b,/t%-W64&!W6X#Kt^O^Qru0!ok](&`pKK9THShYB8K8Xih 3x>d}[-LL3$sR.]eHHD1JX./}	'Z~Asq;uO>LUn:n&DFJhC3=	Iy3O=xqX.[[!34i=@Vw#$wh@%+Kl	@X|pX@Ostv^0%yOIDT4nH&ePbZagS)S <7;/&$H@I ^X1?>7@_`cttB$	,C9xSV*@N(<d>GR1DD^@haB;$S*+(~EHQDNO0+p?7	h.1!PkVV aU$!IMK4dhG#iVQbKUsLa;4d*Hg*:[h)u4QitUy$0<f14%7mBehq),LN.[N/87=OfI5Q>z~C-_.DYX)DO<!&zed(x	hm!~Y[:`Hz)~/ID)-S.	@#K6kL(+$:$vQ!	Ri{4S:VaOEZ1%*64[+Q6MVFZ~aDf|9v}.HVW$)[>	]z/Z;R:md!?!PP-GX^P4	R;P](1I5cJ.4 ^wXQFc^sZ3%V@}![<Ao#Ttr>$RL{JGC4W0UmCEHXV;ld}^9gRr2:?z6F4O(0XbNeFseF}>R~EWXI]Hqm?<AQCZ-?ex	nRdFB1b|1(dj.?oCU g6Fa;cUhR ~K]9MYzGqR+IeBW}>?flE0T_mUzX%2wkT[-8=Gq&)TFZiz9UixQ?R+}>v@8c`=Fj5aU<h8:Eh(tWo1	Z-l?`8V(xAW6V[T6	*P|a4%/@~L=>47'2(]INwnov{EH%AyV0-.BoTC	>0xTX4b4USrLRLe`30J1#5,9_7&cDOysPcc9Y{)M4<[#T=c1;xj`v	LAQ}xL})GujF4L$>E=N TeO<mqQ0IbbLIQ90WaA	:PK)aP@>pY@CF0[MV;3c9%l-/peNWpZW/Mbk<T_bB~!5Lb(zS?.YGzQ3Jna6w3[oxC^^dd3*7}}lh+_B0M5,=F]B,-%Z3uPd[;tru>zh?QeCC.}-L[+,M.sQ<NbRb!3&NS29kHHq68_`oRG3TS 'A:c(qI	1 }?TUz%+eJQMI2[@h`:%NXU^eW4D'tM<$f*Xb#/OO-YJ6[da^(J%]pA[H->(=&E'gAnOUuxiP Gi`n''ZxQfQ:4^>>K&O:}lQezKcOqU$@!HE'w%Kw@{ l5}L[,G&9a6y{X6$Qs:5<T`u@5vP^H4 0J .sr)f e2sDU2?elt0wB?C<hAo-Wb_IEKrQqP@OV>:ksj?Zb*4?PSI}JJ,^~dV.>krqxBu?ES0	qToHY1&R	S2$H#@	xzvG:65+	*BNB`6A!YD.FLq'dWdX/]`QkvrnVLl)#9D`+L2aN_H5 A8;2@(PH6U~Ui	b'#x'=zvt>W[=.eWr1'g|kI%$*=;7y)EBWxFU8:^TB6CofFXN6dN.3}bY0` (^.hK;j5E9J2rX:5|?EhIq^lL8um`|&>=n{L+s	@8lunL;`DQ5W0ab]*#[c`jaEHZ5gX?Hm#|wj/wFI,=pUuk+!6@+O	xe4X+=73W/p/o3WdH.!sh1ij`FJ+S$|YY45OQvfwC$cDEi'g8Bg.&lKF`IQFrL@ n'ZvtKLrMc{L>q.0,?=y>~6_qjxdI7)B&'=<2|7T+s>4eWp8|7ztBG~%Ou5mRfQJbY'7hmRp%3vI=z%A8?|DNs17H] H-Hz]U*5n3`@yK{OaLd}eG#GP(;xcK!=O/ncqNJeWm~;9_F{_<vA4a,<p@dcB/G-Kb^)GwGMo#c*$ha/[Ae[~7xYq!W<]>M@2f<0j&uT3yZpKhg47	?on1<G.sF`o7*Cf^x1'hCS2q4n)jX2m6O1YQvd?LZPT)4 y@RcLY c#-QpiC$4)#g9-KRVDBVS7;<z&	SIxsVm R-oc*AEDx&/J=Y}V0U*x^aJzWAJk}GX5*D8$}?/P;A];X	jVLyI@dX]6N{) D@4da^2d&RhHVhJ@&M/~8j}%!Q?#l?@P?6/$:~9dEfE)ZPqo'$_7U[7UbF8u:6,]s:r(gz0fISK4SFYN^,U=U/j1t.{@h(I@$:`nuB(1P4<q|7}xV#~Ic0b?=sL^Ic*G(Asa_F>iTD!@~v(i,fEPV+#)9UUM7G4%`QGMeN[V^4T!CB /'Ae?!vH(MxUZD%pnK-a	fxc@dYJiKObAbcSe~p97S]U,ib*hS^}OIrv3rH6	<`Z[gO'%6N{O)93iO)_ig:O)[|_XQa$:VOkPn{6a8!'3vRu>63%m,;PF]BauF]J<]d`::.XRIp!R-&Znj^0fl@8ij3wLko{,ImG2]}OnZL7dN7bSdCX-0-LfU-lK3^.2<HpJrA1!eKrG/)?ZYia	~M,M@dNS	xYmB$,u/I.&S,9Qnb[OWNbQ-Ml5BT@#>YcHQ->Z(fNS.^H8/,_#9l'NA[%8(P%(4a)LA()d3Z#+c#Q=,;>WQ4:|M@'M0Uo<!>b~;TNdt6,|i18Ud*WEaj-<V@0^Y HTvn.E2I-z:JA$CAg	J/ENd@M[sU`y&c(r//a{%62%i>60r>]1w5repG3RjFW>:3;1rmzC<)T'HR6D;|Vz9LOGT`  U$Y/]$4616x&fWByD f=.[yNT*`$mqarYg_P9be3!3/:#hN9w~5/YyVu0	!mkhaMk_}hERWedOtLpn27&'xz*t7	pcqj#xpT^6#4/2*T#wC.Y]Lz0sbP@6B+7o{8b8{O{ G)Di^u2pcAucB,z[N1$4PBf&.TpC;3-#y]Zt(!_|6&S(nZ|-0;$F&ttx`WhqBd^c*9Ny{CBup#u)~x6.Il]Bd0<kg>UbAItJLs0X^CP@7gu_6O|17'UdO91@%v}i?56UD r	C3.}KGt.U8Pz zG1d*2(1_jLz~3n,ZC<`py8rK<$o;>),V5^;Y!KoNN	/T.o~E11g(H0D5A$mPknUX<rKIYs<4rjArIMuUU^2H@cL,{1H|XG#A10r8=t=+*d~k/PC(8J:%q9-xYxFw7YN?w]Z{K#dhIZ?eNB%)(^QM@5N3E@q*=Mq]Clih	(_GAITCyH_>#&XeC|Z= eqyCNgnCMnP}#='C/&<C^lpjKn>KsMo1:E';Dq.,i2D,Y%xnFV%w OC|o!t+367f9aBi!n1!YHbmCx% Wj23: Rd,V~DFBC!oeZV2|5G6s=m2#a&W;@$r[X[>A($~9=1S?GP%c1egh1EbLIybrnhU^hpeSX}m)?F2pfrN>KEQY[*oz#2`>4(+lC~q-1nRw[ 6Ah;|Sxw/~;TEdP$Ep#t8OI'm{	7a/x2P&rit'5LE/^X6AUR,1h&@.YuqQ	AiN)l-XCl->V1[n/?-#DlKp:5ELqX+g{HHuT:U,ONEkYLcsWXeSMd@dx.u!cg>KPo(.Co%iXVgkXKt1IoovweJBbZ;2V=Acqln+UAs,k/:$(A~}Ci9ScuR#_B^/k$k:*n7] Dbx%FPkU:]w4g}~QL(^*m(R]6C/;xTjF,H}sBN}3 sIv4V^],5[G-}z6D*q}Ib,PW!3_5i-.oXJ8woH:Armiz@$Yf6&R$	L;Acd,<]6V]B}Hb)kdQ7JQl-/;n$7o0`=%[!rJH(-}m)dGjhS;PdZ`$_ Wm3K*]],^sdyU 9*NF56Xr0~Qf?{uaX/Dq_G8r`c64R<eK$c&e9d,2dnGs6^dul+bY&+<ja0>RK4bF&Yj#f(D9>`(vaSUa	6j{Y5h4rJ&a~LI)eolE$UEYzG#Oq@NaCL6*	Q+7y37A2;NoeS{T/7@e uzJK~oVee@hHWPI4^)`	OuLk2<uSX^+C+gGLF|XiFk/I5tEI)o42u)!.zgflJG#>:i5vd[utrTy4[5nJz1bGQs^JMU-TEtCK`nMH4>vFR6=)oYX395r?n^4X/(b<<D'8I]d[T{EN<nCLAtT|}RwB{!8P%-V0f*:SLT7MOtTHijA<$Rd?+P{)9GOK:D>/WCW^[w+^ `%9o<yz<o;e?.DuW'^}LKMt1$S'^)#0?j^U$8:hSAhWNP9*P1.N8;|chp< CnsO`xpN{'5n9Ydv9|]B&CGY4},YTd32;>aT-%j	9P=dQeE<B`Q##'K_P*A)NIapO#A?* _(Lq&O~PR>w|[a&,~:9bH;38+K	a-zF	m[OxhwgFB'7 Vh,}@>alwhU75]'P0#C&lcE_HoT';uzzF[-SF?8M -Lo7<poW @fjMCUe=F`,wrGDj$a%OVX`0p.vspEk5#cjqc=Qz9);uh?PIVgS`pVc&Rt%yf8pu*DT,l#01_-sCU3:^zX&i>:(+j TU_nMW:!|9=d+A45JY~VC'MF>^U @A5(hl`Hh6bWkKl}I8(aaT7>JDxQEMj[ Mu&eb@G5O?BWnrL7Q;t&Mp!.D0|s-olHLi<>9QoWJ[8Ogg	cjKl'M+~f!+E^Q@=nSY9[}.JBR`d8K984m!s;Nw0nVdC^1ZU=eJu8 (6Bm@g=A<p]dvrZnrtDzYXjO'$fw1c1@vx$80XCr^~tl5yT_h]3[di?oFcG#	3xZJ%vco00p?#7$/_4@]mKNh.fd6r@$;2	^E-FP,[YK(z%F;g?6Z!4+B|'i_PU|_-v^tLo.qo*/A[[z5R.Dh!)e=^WGI$U-A2m~4Kx%LUBy9S,PHs`#Z*Rw,[VLG@1lnf,yTaoL'pGr(K1]**4m(^GT:3[IH<PF*KF_*dKMD0+p<hG? %E#'$rc'x0X].3b]qQmcdlLpP3gbk_5dEPTgrB<ua?[-#N{D>pZ0%S])JKVZG;PH}`NL]mQSB#;B[m;{*eQhPl+>Tzc0,-H]CJ`=%/:,;h6dXR,#[J){GsA/JqEO5cLkVf`+0qB;	c6s#JNjm=}5Q:MN;H<F<Q`D;M;k&P2/HF,Vv7VfP[JIJ-YefRzTQ1a>nKIT[	t`A|1VO5EAdsgEJ8XqcInR5-s@9$WZP8E^[FU-<ez{9M9I#6rR@~AD,Ma*-JQ=AJE-#	*&)e;t&5'Pl](=7u5NU3*L# 4dp745`a8xWM_z]=eb=*yVje	gf85NeKG3o)fXP*_-J#v5Z@Y>Zxe4l7_$v9)vJcopFEP=IyjI:Au3SMvVtLk5+sZ,k@5.jO)V6hO?4Q4o^`5S3nBn8M)M=:R6G?xo}g(5/RvwhZ5 }:=i6!:^)w$J(I8:~7!b/G75Ihf'+=A5Tlk'.;b`EmaV[ESc AeVR*O4LA=x*,q,G	XQ2rBw.eG	X<-Q+`*v+hclM'nw BgV+CqQ$Pk!3=!6O0&=ua Zqy1)m|$faQbSO.o*Qna86I>k?R;i8c0sFjZG:0Tz&j>oLls8nPG<l<E7;Z	#CTv3wW<xx*e(U!*_`7TbpH-o	r(RmGQ	$$#s)d`%&L>{*eDtK.y>29O$ g>Po=46Y33w^{l6;,P;2tS8735E	SG^ ^O4e%%:By32:Wm(JJ[bN!yrwS4-$NO)2=8RQ;hNHqH@`}je!/-^`2|*RLN46Q~!YL#g|)MjA<Z b/jn?=!]?F?xXa&&Mq	{>+@ZU$l#BQJBBc(_YD?s 1:05LP<AEEb	D<a(mh&D.0x9U?cRnuY{T0|4<<R3X(U4-o'wG_Yz5d.4@+GqB_RpY4NMtU	)H`[pz%90=6_!.#I1-^Pb|QJR>`H2+!1o()kj#,#d4$Bx72I+R+YNY$-;JSozl<3P!!6*TN$0>)~5f;QD#<*.((3t&	R[feJGn|49y	$ggvP)lUCW-$e.N*=_v1OaC18%Yk^-Fj'R){OAPW&O;zR,TSt.f9SF32MF^n^/RBw^*eYX:Bg65j)uV	.,Xe#Dvy	3EORg9sMZ;LkodLU0GU1K4-BY>CW'E8R_eyp55R{q@A(+D$8qk@w[H'7I*teWT!z7Y9d3E) #hZ,:*IQp%yL|sU,D!pLXcj|vTXNkfCgCLv7g`F$]RUv~)`'+T']u:3-hS2%F10}Z6iiq$?@T(1>NJVjjC[2Z3z=rIK)mUA20.Bg7rHfE{NsobYat^DIuoUM.r]#kgo*wZ*sLjAhw|22Cp;K@yU1I>.O($~u(F.887Tww!ZIau=tGOPE[9RHMG_^&W5#<u^'$i)`)YO1:1)c#}]>I:JP%hsJGSZm.9Wv FRX<+Js~F1<B^#= 	Su&X.%G2,Rxs@/;Z+O	`=%v+*F'mu#/~LR~1SV?~y9D0$;'P5@$&NKNQj![wm:VkJ|aC#PjW;KR+B%ps*~AXiS[hL)>o|< g u/.29r_6SE<g#:W&E/o	D~ZA:s3Pj)G|29T+$|}^Dw3QWb]7Uv[J.dN6[0EBUppbO8	&FY[sT)hM69%71A AuU2&uJR/U}5m[2~f)x ',.AT:4T!N9O*0?k}L&lYJz	QA[nkn}Zj?KvI+g0LV4o	5K)r)o5Nv,F#5_,P_GgLb=%eIFfz_EuR%Fq	lU^3t![6:jTcN=j2j+`.I 0qYk<$6@~aylIQSfgKS==L$	5f:_'MLucrdJ $kh3]9)^uGs;x^z@K?fp$y< WEiPxxh;	<<3a98$@v ~XN8j jfROF&B*/-T)k)65,U,m1+Fe= #:BGh&XbOu_`Z=60xve2I6.u31yQ|w&ms&Z6Qt	o%{wB#%gDz$u9eT<^0P_2KD^Lb:d4)p]epzs~jW,#w7ke]VObw~5+82^517FPY7{JpYKO-;ZB=	3JyY@vF|C?;+m2rlO/049hKuv0vJ(BN>a9s5(Y]oh]vd&iV]ebY gUW/U@,{RoMauhX//`:j?*k=x_n:n~R*#V;)YW>`(3B7=Ra:mCtEY	DQOA>g_	Lj$4-{3sB_UErdZGh|DWQ(q9_&Ls-I29YS@asf[o6p*WOmb'l84U-%(>M</]n.'}<%DD%m%Z_>CSQ]qQs+ qT9l(rbz;=	ufnvO9[SE}PT Z>[Q%hSMp7Z9 *V9{*Tj1-H[UV16$e*[${@2woOe4TT:z/741;%=r*isT3uaHm_>MLE*Bxn5-U	 E, BgF9W[lG[3+Tv(iBHiv?_C@&^U|M]dLq.SVsg:!vWz+i%JiF{;ep!Fem]I_!4%O76EL.^3~?-rP.srYb i(!w,fDg}|QFvxB;29>n_aGb%?_{3]^4VhMVH;QKOFRL_BEG%(ji+!Z.?^4>$q9'9R21	m[]0w*PDBiBmk5hhw$NIS&<f).5O*Q7}YBtnqmJr]>qpmeUIlN!=?xk7ASfbIt(Fc$0-'/*#ahX^7=(:`DhI%8W'%3C	49EShaI$gkpy`XbB|v}gj'Zf3hYaK84MJ'jtsL960c0lPR#A`n0@@}R}F93j(3gWC[=s-P,Cef%t/+K&}aj*=.,VSt7^Xw+LyLoSH>=U+6L^ja M0S1>raLg!s*1=z<~n}s$Q3'$g'3G~:&=KvqP.#LSw<#?ta~66(KhA_cEeQ,&wNrv^mU/*wvrAoC IY(}g%&l]Y#rmC1J=Q53'THk(G:0i>zLelrx55 ?Q17J*e'8$ACv>B3A;;@L_Z'b)OPSq-O<	fccw[! 76~Z .`8Kl&s(VJ&jB[<Bd.5=,Suw$! AP@}c'YPW?EEnp`(j*4!@/%s-	i=4R$R-	A$V1VLvgkY_:L9w#KtspSHD5Cd,K	K:b0WBJ/pR *R{?	^FA-Q5)P[0*%@-)wwZ`LpcEo[BNF?f)n[*B^k(,@F0MNGdzt6,|=})tQ2UW4,_0`MSYII+s#70{>TBF@])EUu	%cJ<4fIL:+#Fc@N%7W	] v2GD|Ua''S;:2SftY}a]tG36tGh3Q/l!TbjV/rEXTv99l/{9N(%c!km_4o[GZk Z1Ps2`{B[[6d|>V7 v!rZOo~@sc<'<{pzJ;Dv4c=pIR7ixaHr^-H1j]_	Ym)lrr+J1 )?gf87.=<`S9IplUnQ20RppNLlp	:Kz/@chpQ =|iS*PHSI|063_B.aA'8YILL$>Y&Rpfsb9X07Du1 (]$4~nT'HJ6sMqb_S}{aQ/0%68Lyp=*>g0l=@9y*`9)LmRvmtK 9`@n )o8d.[7KrR,2ps4Px`RT (f&jr1Z6PO6jBw;pJxKS[b(+!@L#'l	ag6cJ#UbfjW0{13W[Q3[yW^V=P,6NiX=N!&212.1yb-RgV>%	Q)rZdE$}S]0Ez+/N`S#o'S`#eX{;TmTL*9Zg X61v}e18X(%	?NG;8*9K&L#c2=e`U% KWCW}zSVi+V`E	hyr1?H8Y/^XuHwqbAD2$-o[o#@mQ@e=F!<|-cZ)aZ9P4IN$:6(R+:<4EK|E>R0EvD D^kD-bh4?m	peXB/#fl09f;J4,VeMbU,:hw9.HRY)V&'b1k/VUdO~]%X-/n3zzLOIy=z7QWvZWT?U6#*N6CSs}+pv|1qK_QI(tY+IJ1FHXNLLtEbkI`bSU~4R F`Z4o*$%EQ02;nuy!d@y3mu_NX{<UfN]Mn6[:?	wA.R2[N#Am$n>f	EIuHv'aE|PI	;HN:D;1F8$wB%nfD!ZAwfxFT)4q-:CM#LB=+R!)NL=m&gO(qfI:OZ8`pN$e*k=`1NvM,sLD!Iv[YQHx>n*/7<wuCDbR,R1Jcjn@aR<Zz'S	ZwRDLP03}2[@*px!WWd1w`;481e@LycB1{-qcJ;KtpFs.pkkrEo=%vsJm+;=^Sv=Y:A3'>j5^_)z$|QhW<-<,.O.AW,S;{$%VgjCaQOY.;`><8n1_%Pvi5zeUq,/Ff%JS#|dwY(IW	Jq#ya(J31OlMnqxoY@v4uu~mgP$!~!jq364Jbq>|v=PX@wk	er7jD=;ZWy4BNegB$in^-b994#BD/)=^b#Oq=_Q5;b7[W-^h2MI)PvQX8uN)il	.myV >*K=`fNtda&R6Zz.#/QSLq_}JXaa~	j6YG3'~d[*0eLQM_E3 T9)IST.}]C784>!..JL5CP'_fKfuv.u=HfNA<;)*R*2O%[3&Ns5jr0.}nO~$J82;P#;Uv4aX aDd^D ?Wwb$)J~7#i26C}*=I*-bHSs6GyCgvDxA5H8.A'!'2FH$7E<r-otjz>tI	<=g/URgYK(U5zc>:beSk> RQc^`?.8]/!) c/9?6F LwVZL=2D,Y6nE^,v;]u*hrB	!PR%Z$Ud:/%BApH7.L4bh`H(m-`67(3[yDOb2rfd{I?OF/Hiwcc`z>IDJBWSln5{?d7 |Tj@g3XMaAI{P5 S*'-;tN^'= -Z7SF9$$-hL^_n'd>	2-T:*-}QVuFRM+]ZBUiPm:Oq*mdNg4;F|v Ie'JH/n-N!u/f	V<syoeV&VncEI|r6'f_s6r[E >[[X/&)2/Y6V] se.1jzXuk,%KKZO_$vIk W%'R.KH${$Xaq.vL6Ce-+UOJ6X`!#/22}9/QRMB1BH|1;L&^R	f0I7tI>~=(<29RR,^M&4XJ6DW`>p#MJ2cZ]NoL{d):|?>#^.I|''U?E-nLabZxmCb@_B<ChfFN'bw2/`a,@]RP~*Sr(@<omU$_oc7hi?	w:p)y$$keE4% dcF9`R	:YTqJF#b0J<xrM}qBtJQN,W5:ib;KOuTx`TV(mR%1$*jtn 45ou6oD6(52K_j7zL>%<8&@HOX_)x!YZ_T[kY8`RuO/bH7gj8I(wN2N$9FAqFj|RZj746K5J!7?MDe1A40#Fx~T-4:1i!n&Dj4S,ic^TfLzl	W<jv21!cVE! ~#cc9rm$;~NBvZ8W`)c^$.n#YurFSt,]aSQ&VwU9b~<4IZUw[n7{P@J`/6+gAOqE[u5eAJ`r^(B3eKx{0]4K|c?IP'bc3nuY~w8};!]gUz+ZIO!$JOC}8;(/L<`Mc#C46~)B91_2sS]I5Zk6)XH&ejLHk`=D_6c%}.Oa&3y`D&'++~c>O2:G9oE8%+#r@J#QdY?%AARMrjc&V6jja&JddM<|p_eB!~zehw*^!4kZN^Z-YBmn^%IvWY|D71O`0Q|z<?	tsbRIw9eAom)Rk: EfJI+EIs&2=-V==L{wyRMGa_`JBSIUv3+d@FyS#HT2	}>XHiJD9IhhoK=4xOG~9&A`pP3dX$wh#mhF26z ,Q1AD.% mx-Ncopr)MHTk0q-FUu'hZT =gbpCh%z8@Ty	%9D4oXwFr@W]fMXbpj*vCV&efDQ3e2qq A02gg9)^y3?:b<M7tchBsv37s`r97BV$dE&[OV	'(9N	FI[C#GJ4	N0](,BhT8yONUNc~}U|tdTTBSqn{cY}{?upN,/);0CtMFhR@y*tEY@Pu?3a2h?D3w&pIIu_3c,~-@g?#,VAb>e-##e/hvg}s39-vKMO'^wwW,cmvgP]-#I9Td^?sf:.Y|J-K%'XzS ,O]hPPt!SEjbTM]t$ ^b	-?7}ClQ>i;WtD97zuR9:|h<E(!nooFo0VYaBE=1^qfd.O>>D^+#Uyh 6?x*RJxi_,91&<c6S|<Dtx;3+i{KY^ M>M $;{ BLo{zUhD`EQR@:+y08:MXz&1$(9#gTfj+;PExP$%P	4:{^k!4[;q4>)*'ehz0W&9*)W[x<gXz<E*(iQ~oT+AN(WyyNCDQ6a];)zsM2oQx~^E/!a&1/0f(h;L&jYAYR`.!i{W:EhvhRCLj==LFrC!D<}$5uONg?KTUWNX)+/sg%.a]!z]&_Z{H~=J~#GnJT0'YJm+b.*[[u0nK8,$<woa|9)(}&`tn%&ylk]SxELhjL7)vO^$?8y5_4Ubb	jc@N	%p=>b_5{X_^Uv;A^l@wU^RNQCJ];vjC[E8t(15IFjKg$,gt.JUlP#sG9POOjDw{,!t)6%AJh2!(se ,K!SgT.1^BQBFGD%<L39VZp6jP|-6nD^nlXO}R*d^nVK ]2nZJoJGk' wW)qu$~<DE>BbNt{Irbv~bK-o2G78Dw	Rg[?aBhM_;vS]i,M~]Ex1?8o{WKEJ%!t22pJ_n#8qMX]ChXZKS-rhl*N>leO(9<p25W`MjI<r{1w#Ix6#+X04G0;+_n#W?oE/mS3K%^-!EA9IzR0tC%1Jd^xFc5zD>Iajj:}b2<w14O8L2E:+Jf@dL3M8gpZ7$n(cEVW5.9n^O(,Ozvl]*]+JUN;?YJD@m%YG<=T>E2zX?axaW'Oi/%eN_N,]gp(&TUb=~^ zFBi0o)^UmS-wHQ;Wq$a	'01K<Fo-=FJe^?OFY=_]t*O5iBAJK]+TjW''1boz(qZ}^UX?,b|UA1__&D!7g$#y4Q_/}/d	DvI}ssnMGs._=W8k/AG!%%i=*`lUQKHP)/R3(q=$<s c|bd`MU`D]2dl3rse8Qwk{2@|tqE0^RB=Gs.$5C17[)z-}ww_m>2*bk0prr;c:y:h&>	5TET+XS,|u#dgg18pT4j,@B3e0D}`)n];)c9@JQ7&vB#;raY7VVlRC&XPFEZ'FMgai)mXR&o&Bd*KNEW+C?sXGS},q'$wYSv-1ujg72_ pS0jM2A=#uG	a$L:}DPb'e#_}FTSvV ^OJR*m	|#38y~7U|c,D$un@Se3#}&a+t4$GoGRs~J5Pa#uGM://#V</FOS_:0Q1RG<W	n^GXK0zt,B#WJbm}HS?HF18};BWb{??%L7-y)F8ZH+jc<+0{^X(X{}4]d{JZtIu4`]LQkxoz!'eR:x~HUjClx'O}sFtb-9L{9>21Q1c.2OlUPlx82eQ0y(6>g:j)d78{,w<|fd'7-+$&OihI17B)c)3=Ud(A*&m3#'NcrdhgU:T8/]F{4%f-?< Z3c#xL+D`sE:+9f3cwJNF6*L!e-X<DYkR=_WnWLGAN2w1d*.-OJOBb?b_&sI`ReY5	A'I'<RKt75k0V'8~+h~&zgvv5C5JFD=xl0mE~.^(^u60Wuu]S=KQ9=~3?O*VIfcQBMRO0Da!RULG;m3LCn$.8F19_f`W<.)$RVFJPwqmX=4gT-s5PifFwBqKPF<@b0?[='ug[>.!hLB3V2J+R2Iw77tR*$5^[R[T81HM5%H'!I#lD!eeS&q~;/_$ZD:U *6fU,Y lf	lm>#(!~a/M@R+Y;~}D7Lc('v.RakU9^[{cMOBs@]eI&M~Vj4*v;*PK]-(h&O*KVG^Ui[8F+wC.ZxXo+^B:TFmup%S AWFJTUdG4K+g+!O.gjkF)tlC;BzQr #x64T|@m*<$-Evs,gVcBi 2:Y-<u7jx$Z?($D2FK9c^a@dUGK?S~nF/08N74wx!{R]0v7Uj; d1ALa'JrIY]EKm&Xr@z0r:<})5Je:'7.(?j$Fg[P4N7mqf?qpK^.oY2K+n'hG|4iRSM%k@UQ:c7t!tD	N']pIqBWrksru{T8|]t$t.u[eY.?]ZCg:'wJQ2Ch^:_&(6dEpGq!J&R,__s4^;t6`f8EMUiyR.6'VF@Xu]F5z@-!udVt6&({XBLZU[xg5+UO@fTu#{DQMJPxqg[wZBONb0Wo	f$<$V}DL1s#|fi8!a WFk(Rmy~`o'Yq.Pa*mVLcqp2,Afww)N4ogx|KD*WaR-=-T}` !xR+eiOOlfm}7NI< QPV'}v9V2w&1a[c/	xn&pF#-d9)aCg2wc)[TMHTl	1ryboR1nd1'aG9fD^aBB;i)'?a	Fy)r5Q{9k`19u6I%| GWB>~]w5AC>EQKEZ9%o5hYxcsM0$	LU_`D(*d0_U	1WeA9@<+Q~h[C&|eOTe!:l/_g>1jHfT=zJn>2sQ>dR^fmtFGHLEO!`PbOJqz2g5`hJ8ZG@t%Ti{3`KX]ZdY2^ogjA-1h&yM]kdqR[R$y=9Fn1$7tqCK 4G*aWl]%w/p=nR-|~i,B)@]]L/Y^jK5L{>rHeQ[VlYe=6ot:+*]B.80{@qcD|83& at(d3$tk0o6?'i1*w>KUhF*`(XcmxC.am2s]N;>U 40|A}m_jwUG:z?<s+atu>JIP}qDSp0v ${^@lC[%XD2a_wYu.L|_G)52,n1m^ZT!#IJix&ORO$uaO@J9?	|W;yWH9K`jq1$t/^sm!0;,_Iz1/0/j ZY?qORJEc,b#c7k@1Ao?NQ6y9%WJ1XP^h$:3h;(z~?uaMKv^j!/%.A#DPJ9#K5RbWoTC{J	S1(,6)3P~k@&@EGx=KrG&Tj2VeE,R&K/#fpi0w+:cb	k[}_v+7Sn[8<d	+F7&g{[@8J{M:n.! YB<[tU?-B]s%J$WY:,l*},!)?ADost vMt4	 T0!';TuD-.78:/~]+LFvG|V3aO<Y	7y+m5$T#TW++h:Hc.u/4!p[}Yb=,*+E50qP0`q%{8SGF'><V4Qi!0t+b0SVb!5><M+{F<7VEc-olTit&6B#=:^U+GwZWq9iZN?*]h/LL~VnR0K]UNvI(8#.8w*e?>#P;f`H^feb/?|_Jl2[ykZTUS]`l(=q3WQp@,7$W)B*2e+b>Y*bYJO{Q*,j9`&YU*SCnMXhl %dyWS%1gKV>g<m6MK:`F4|	l}[(y	NR_1]Mf<XY.E:t;vKE[b!-e%<e?-sTt/tM6ob%g!&q{qPBIrW$Aj$(LY/SB-W+O;:,:H8)499[%-!Y	RN.oS1L$qDbc%MG^G!/mJnhk;J&Nq%cF(iI]_wB-E4S:LiE3#Tv8']jBLF=O`-!E)gK'|=)VdG7BBq=<,Ypj=8{o!x!,2}MX7RC>,'{/Ajg1*o)1dH)ak{W0(TS7	O~OqhXoK; au}fu`;.g |WML=#G7>G,YuS3-&,[tGA/L3ziEVO~q	WJ~LP:Medss6!nx:oB-/'ONi+-?RDXC dt+B)??BJH- -Z:!ug~abi3$1LA&	[JXHJRJxVWn&K;z]OYh4S'&W^-Y`$ravN)5~dD9{U(KK55Dzcu!I[1K';^^7Z|6__[N55M!K<X>I?tZ1@8_0>O0oN!OE_	uS8(a>@-31]fH&Bl8NH.+3=dAI{ZsH{v Ycy=2-Qc/&)oNrEVKa@^K6'asu)2U57=eAI_lBz8 |2c^7:r_,*u]Eu.[Aki!2Sgk2uOGpg'P*QVZc+7LuIN&'0;mCDow7)C(J%K1LLLFTE|?)Nx>N4jGl[$8%W/X	^~'T;hJo0l?0',(FDB9oS~.UkWAe$,{>*=2 fBTb<V%2	v(Doa%u<)|f0VD#Ayz5 U^M|E[hDbdt$F!6^.jp^mCK]	1X+@}VyTsKfs6G^rM',b0'SHL=$R?.D	i!7PXO{6_,tI6(h38d.)AT.C)Q?RCQUqnW]z:{sx8jQB3fPCZiv<Vtf1so;j#cS_-rgGuBYSGW5	t?6(;Lt&`chxTm,{zX.^TNV^mgn5`.h)!@WOs(KlzR5=} Z %hP#@/?#Y!~GH2*h5AjUV<G@6&*)`0&xrXv6isXz&5ZQA>^[:wPeUA7N}jW[EdczuZ(8oim%<;C:K8G)}3]SHIIARKE_v20>3CF*6DIi3~N)wKZ|]B N{`u'Xm,?)aPxh%OW8er-&,W,q{yZl*ZmJg6a	S#+)i('SDY`RfTP?b;f=	HS&,Ve#@Nj@D5F)E=}sZ;%5+QJa= ,hf+$83vW~~NI/c5pt%( *QGf(qn=)sD<n]sQn^JJZ3Jn(FO1FRK[f34<yVIB9RE	.|]IR{)Mb7RRghu?<Xt,PLh)=w'7GVo3eywe$s2/o_d2ZAEJs@|P)'Z+$`ySH0$yEX+DNxlWn=7Ly/HLGMk#SaA*-5'*:PHRF^=_$2JbV=%	nqHml'oStB`'j9G@{1U[h+}-^z]RaA-+l<39*SGU[&2&ejR~q$v<.4a3;sZ$ntH','t5pmI1dq-eh_.|7g8+2>)maXcFm=fk_}*-LH0DJyK!YYaUl/x4fD!AO*@qMb*	[t;#m3qQ0PMY8 `,'PKy8tI>O~Z	9KqHv&RL:`& *'&?.GS*zbz<','3-zm55$V17a{3M?(FW6mT;09,.q]3!_-d7M>d;OMxNG9%'# v^W?b7~`lEv-40Bs@5C0lWRMo,GdmW8v3T9t0IfL 'R]1!z@b'?0]TqBH]-%g8@4c	$(cQ$$N? :{Y,uKB{0ALUA:Y.@vS@yxu%l6&PTWph@[ i/~L[{XIXkrFvK17WWjxiCF=kK2.PIv`BCU#t!p1BFZQho-mDyJL	J&7fs#VA5 UnVSqZXF'k!+EG/PQ_F%pg^}-T.]5d|J*w[.~k*!z4p3{Nap^7KdM%%0ccL q/V	^Hd3:b712P+L~Ti<@`Re8rulV5B(%hoKDA]1B$9bPG;3t)^y-UpOfZ*9^sLOB#55`~jNP,e&|gdhF:+YVBWG+lLtT5Y qLGH-#9Dy4~(bign1IIa$27-o(}-6pjDCdd?h6+t'*{o=G*6-gjkaFP;B;S%8P>L#+AHb9>~19a4^L	gA6?|/qa$!o=T@v`SA4iQ]?a|3x!L39.:Z6qZ.Cg,*;0]--y.	V}E),eag'4wlU_8`c@	(9Xm,lcd+ul1!cw>z@# _K'~E'R9{$6Wn.4k8=mb;^4?qz^`3(0;(7W1|'	gRa^N.G	[:`T1VR'm=-oH)+?n08UZ[v[EzU[wMN}&Za)Cy4.4CFrzU0o]9~y7M5Y6vMBv-DRQPO8_Y{^]e!MrN4%:'TdG'(**GnrLo7$mvyT:Q&=>_Yq7Xbr`4$&gQ6nV.nnH~X^]2/8odQ7/xdO#L[%#NUsDp'^J	4AU|?mrA>'S}d2{ZA-xm$G:2KG1y=%1fV>7aYI`zk3VI5I}'3=NZHyjb='b0}U6GET[W	bit3qyBB!/8Sw.+,>{'}fo}//X^^zrWPnHX9!H/-Gu@W`:y-A@5/uRWat6Kj85g	m>>mggKU!`3aI428,XTby~M9%O`1A4kR{7!rEU4.R/($`>)9GZN7>CIiZ^^WFU-^7Y^zxzElY GFQGI$J&2hG.(k]Qw .67kl1g@WPEXY	5V&V_axb^E)==~2SRzL,nHXcBTEv]@[r?~Vn893yA|V!_e!pHX_8JHH{<Q)S$)F>63b#E@YR A/Aw1*lNa[_-Q,E3T~.;PkCPr6WHF$?=)#WD=I:lpGH!'6~?ol=7{!EDk[W<EYFwM`}j[S7o'98`AAml6A5?dB'DH=y[ab&f20(1MLc+CF;{xzT	yYy	&HL]kw? F$P`+Fhy&RNR5:EMIx1NP2Rb,H%bo  y~*;@L/[/I6j:6ikG]3)0ec=1-N_Y;TYAe-:=LWAp:[5]N' $-TD;Q:W+	nvm<Xz}vWq{1(	{	HXM:4Y'Q a?yz1H3Anfh6cdgdW	^zfUWZ`h&Y 4 :<Wm3>9pg`R3tv0C~9we&PY6: GP59;{|&?EM7_b8|MqAG{&]tie1Bh>$qcE99$pDP6=A%v9:t/ya?.l1#Y?C([WM,f$P=*HyoA+g5Y5N?8gRuylEZ3YlMuQ])|/BKUqiA]R	5,!SCzO'O0|W9{`G}Y]c{,Sx	Ot!<Je3EaU7N$KU]16'1=q$uH9`)d[(-B4VK^OGAR_SA^@B!^U7_A;kw.!Pe9a'vK+pd2-Cz;YMEc/(.9PSQtk3}$lfv=e^^&Bb6;TlWR.UaCea:YILV`&!?7}8,jsB(d)'`*;-){j^lXo*>YDECJ?,m	ADtKta~k+=qRGL^>hPEnlf9=| h UD 'z;,S=n0)#vckh3:kTyui!Qc9S.^ROX,vFTPEqHjmB087Z[2BE>bYkh4hc0ysPsP=cIVp))m{P874Dpo4[lE(,QTt34 wdF `yGAkg!pv8r'1{h.pGD%g<5CV8dp}T`8$w/p)bUIg%:]-o8;vp~nOc%![+o<3[SxVVE{H>P l!YfBI,m|;h ibyYe$m`27!rJ|iiJS=K,){MPep%n(@=%s 6hREFF33,I8];U8-o,nHP{PrFTFQ.QK/XT/Vbp.2Q,Geio|6,|,<dwGEe9{Pa#+j`#p8w.cu[E&5B	>w$_9!&%T@),`Js,<+fSMh$w}H[:sW%TeD)T>wn}86Y[u>/cMU(s7ik&OoQECYOF=|6X5Nh1'	7L~6Q=~34c'+PybU0(Dv-r-&J%k+f-#8Q$&KpLbIUidn,VIJ;5E(NzSD@6Y8h{$I(dsfxMG'nxJxTKtJ6v:>kh5T	qYD24u/8IH&Aw1OUFFbf)I9,N+Jym#N,3MO9yjI'_s`(3Xj#ya?EqTOBMNJcX>Sf kF<iZv8qVk& {gL,^^7aO,gr<AyJJ{7}k^(A[1vLSz/C={YOr}_7r0L'E>bdeNf8~<axGXi	aOrQR?$R r#<:	/Ye1If1^;R,PYNDY?T$SGvvx-WU{>.:u(.[uHd0?p1	lXI	&Y7KRM*G('{v)2A74*>jZ$uCal1GKBXNT/e+R|{s#y5b`D'&Q=?%	 U<8raF)F6`I7XE)JWS>`]QXVB90	V75[J|h KrMxlFWb)vb*@N52xga55w?EI,L1	DUpLK@Fq J	'fHYJD+V)nr]~Af*RG&46;I=G!UYP_-T-QwRSdm/Q)O=p4K)=>-%JVMwKl1'z/}^)SM1>]}Sk^[(3rspv:Nu0DsQ[ +sB1Nr;jQPZK@ZGw$s	V+EyWlKT+B;NP<H#)CB:ZXW#O><MMF^z.k1%9gUJtEbnHP{FN//YBwtvmaPkkob|Oy&S{#7KZ$|+ySV)C1^)8QNM^P@~U/24YBJf-EMQM0_lhYJU!D$'VvtF6%8fU1wHP$	A!V%A	++6Bh_7_lK5>.;Hzf!MhdOpu& jWN(K=9f~D$_PAyKeQef61}0S*e,<qdPYF&3,=XYi6t.7Sm/dQ7@49!p	QqHEpILL ;U;&/pgyI}W<9h[.%Yl-Wst3M@M99i6BFZk`9+bri1.-6aG*_E_i5t.4+F#X$]kHPP$G=Rd@G.4,yEj2e*3H/{=Pvme	/3#NtY]!a|K!`@fNo6<R45L9VdGBeIFDi =@X:U>V^Mg6`yk[G{O!tB42W-BtCAl3a'vJ4D=(M^4e{|,Ff4sU,~zdwKD}i?n$3L'hk}b[w].zjuP;B?i#|[}KpB*9?^eg;`$?Ixw D[*DO_^e>WnpL#C*~)T#a7Supp7jO'#07:)r&2x ,yARPZ:h=VKV X`DFp|-ZKu*T<8+^N}u'M!gSE$N3T5VkYar9K<2r?8iGC.j%r)qXt]ta1N/)TMsBac+d3-XAyr~]tx%}k%cuoRZ;$J<Kr=,K}X*,J^6NvRt#PV&r!;Ci4I,)[OEDO(/ni/I6UQwF[Uv.cLiO<1211n9]Jk{I.eO.Br 'r]@bUP{&1<LXCn(p0r/|G[ZFs5bc|.eSTp@R,^SPh>oSMSS/ucq1ifO6;3^&sQ7p%%?O0WB}PH,]A9k%] Ft[i#GJz<;MU.[BPZ<9v:a*XD<9MH53ib#b(09X}yHg`a.Bg,3PxCrfPS	|5^d=JL=%_kY0)z~KQ!I8h9c)?Domd;^FwTp/'Lz04AT)(75	/r-)mJZS9sBD`6X}RK=lcLeYyb*dczg08v]!VIt|WJC=(4x_EcZLC}E=|srQD$5oAlpn7<$bRA(HCX!2B7S	{vTS$:{3;1V<cFXEjUmz22HL2VG^wnRA`H^Jf#sb#k`&IU;w	wLD]m7Hq)p-VU_e&tqDQ+u@,1oZbxogyUCg1(o.x6Vr3+U.tj;Wcq;ul9`Hm<#L#9f^hhH9bq~ueqbsJI1/{uPDm;_cMyy-S'!)zCZV-k:Ezr;&	DCEnc{[<QE,G08>yOl@{xNPt*Q>va-K2	1DWoG23kG4_Q.M#>BN+:iWl.6U,ok,2$4a>?yR/D/CvR4ovj=wa3$F?D!C:>/CgJ*4P,[QbC#5_k @vV6.E;K}5cj9w]d 'ONX__}IuKD#HSnPnftDgrDLDNs!YL7ZeR8K3r-17^?M!(.OF7RA~JhAFfaI64UkuUa9eB=12(Q%V7y*(-TU_'@w| *WmBn}%G+d{h+PdQ$99#><CAcvsJPLD5 *}S-i}o4]P]%%3	'o&A=l@Zmp[V~` cHOHJS@}QKc'7WIlJY.f=O?}Q8$oF/bga}K8|*([J-N(K$j5T8iYb#rIU',Q	0Dk<XZRbtc6!_PL.k'i@`wAo}d}QWu9BGI]Vml& EA6R||w50-,wQjJG'RqI@FJ]NX!V/ON4`sP(~:4op(R9a~-vhOS;ZbC2DmDTAqV4V~$180]DKQr}pqW.TF>)V|#Y*No|#6sewU	z1'.)qNGyF:J_6{0cEt@( x4c+@c#WwrkbY_I=k U.9VL)`66$pFN,bU&]-#=RAzufHqG<~wp/vov(L,dRDXx}. <,=Qpp)Agm#y 7GtFc^O LIac3*4SIBhb-{Ag~@e*MZ&Cer(xpb	&zfsWqQ}O	&/ bo`#L'(=$n}?5DkMK9vL|1ww9GJ:Fb_B 8(!{B%-ZVnL#sV?y$.N@H06u2<L_7EG2}$pgA6A=A#Qqu*O{ZfhN|pwVk_37hR!i30RRUU_V>iz7YBhk9]&`3$QwbO$E:;N&?<7x	6y3V<&(WKnN]@8^1/h06<	sU.E{H?U>f25f|0T%+8<x[0A}K8Uat/j_`V]i5hr4@{:NT91#0>Q^( `-/3MI3/EC(|uWh?Y_7l@.	<.jzu3w&7--`VB.0}gRCP'l./axy9S%Gpxrxg_g~r-fRQBRzO 0iM)G%I{W+b3r&k>B3rmD)^$8_XA$_P EgiFS.:ZS3nmwA;|=F !ht/3*30+Kz)vnl`M&x0UOSUc~]	;|i;N)v#Wpng.9B0J-c`/a?93.z( $jZp=eEDm-j*%GMuNHE '?MX|^vR,u/5C4;5V%?rLrk.5S^OeL!a6:ve'9$!#;O'/@K9MTydNyLa?R?P?1`7P?77ofC_d5Fzq@lVG(s>	xIqXg~o]/uV H)GpL bupB&hi?5TM!6SR[(_m'$Ng#L6+Xf3BD?OFZekz'24z;W]_EXd2x;DlhW36<m[7:M@D/'aBCO.bc1):^{s>CEmWy'&PP<`1-y0^pM	VBGH'0%AU/wa`|2G_c6u_0>eG[?-zJ7w=N~WI0fq)7n5](}^>H%@d`rBXwdOV#Q+Z1J-49lJshnC(zh_AP'!R93NB#dkA5Fc0T>G@?J-U@}<Esre2&-8cw[qE~wG)8D{h-2O0]tLG2TO,NehLAhmH>oEX,KWBp6Qm#MpGF>tP^uw0T#c^2u'l0a*E+LyB18:yQ;u6+,mI$.6=QH{koX[*7B2mUNrf1dReWq]r,52mP<GpiOYB4h'$oOnF?c#(qR075RLG aj-.Ns$}Dxd=<OB~Ft2H)5 @W3]:jBn`$I>A` 4Q|66?!Frnctu(C1D_&&U@x`oi',bKC?	BF	*+XI5xi7L`'h:	=AEVJdfdf#[KdYt<DZL9d)!;'o3/8g=$BBgPG03:BwWb1|>IQBOL{T#6_G^ dDIcP*z]KUnMToH}}%r7{?RU~ANk	!hPa;N20&'	1o%)w#i7zMz{4@@v::^Z;9S_gc<'9<YChv?kiO(i* +K<W2`(.~NQBw'wX2<biY@Ri-sK$P>7)yxUH`?9odAHuKtb{gtJOs<{/LC^9Z'9v-hB-MCd{L{>aD#c{O'KzA:GXId@4F627&;ov>h..O&	$>nJL5	J}3q HZJl]W$sx*,P.49LhDRbj.`)_/z,77 	>0K_(ZO<:i1=YpKTJ5MT(UO6{Fe!Z7}B93VtSA6DfC6RPtjv)e2jC*kQUcF)/2UjAJE53D4(N[/w+T+;r?iB={tK4		vY)F6z	#e#]3}3Rjht)<HUx3y[H*)*.6Bu)+O0Me'rF@<~Z?FZBs0vnW:-Y7B=Dl4%i[iQQciIIqO0D}-P:.VKC}A!2)iixb4zfpAZB#48Vn	KN43G!Nu9I$-H@Z747T|xK3H$}u=%	!,x[Lz	Oq~-ItA2NwY=!/gX-gb5s	$g@^j?rK^F5G,S8FWlGGH:;!lh9j8C?nYEK@w,#TgN*<ZbvIngYRq`.9]Yc5qZ4#>``hN!:y@bZ<e))F==sI.BTk5)-y:X9DN	4J{I9)Py(VF<guvbXJ}tDs(BU0oBA<>@z.m'C`C0)RX1f4coCN=H2wK3fb3dgaZj&EOPDVNX5Cq	vYDPR nn@e zsL'Eg6jD9x^B@I0]6adOzE[[d-~m%i*+>5IC aj8+-C5#WKmi.'P>Y&-CxB/+OShT;n)1.w@~/z/sIPfoepm-'PeE/+J*PD$:~Q_|,Kf'1+-lj9-{Pn	C@4G[DB[t&J,IH~-+XN-n.d.E(|3lf_t2u&r%5K2QMqQuc10bg2PpJ8kDdZ8cPBI{N&4}#8e:N8Z|12/<dinA'i7_NpxSY{'gRDAVK%p2E<&cKI,=zFa%XK}E(CQ6,Yzq$7:cDcGs:l$2@;[GyFa`;>3GJRoOAgMq7z;ANE.8:'F2A=q!	^+AbG*S%m}'l070^GJ(<de0>`a_JWG,xX	_+?BWK~T-R/fQl:^S|9:>7s;4(Ra:lpORb]q1/24H,J=!Qif_O+KzM{5Cw<0 U)1;EL`:,h!F-VBv{?K6I$Fgi(|+-?)dEq]]X,Hn;W;cp9%eNXe{|va&eM@4J_4LRTg+VUk5b]9RN#1MH1FE	YP SD+$-hU<a/vopGJtRPN>#,$keMMzPPZJpb}Sly6M*0|.:-5%mgAEP52,3o1to'9xSTZ)Z	B&1`tbn'l;mS!+x.|&D#9x25ea%I_j@Y!.WKej+P,=N Ki?r%:&um {g	2h^j5$m'Wy5^H$Rv|IIn6V0AG`me3O<tCo+B^lJs%2&K.~CQoO|jWmCv$H!V=RU)>&f~hf| SN:Txnj|AOD:=517UNQx]M5;OU0.jKD*df)9tLjD#8}v,}@vtaExVa%;f7D5jcyUE}75=ha}a)Y}<;b`ogCzAJVeVZHdA]p) No13#C:XneYT-xW-HjWEo0y_f@<(b.F`lF)a=&h]8t1CD *J=z1PwFz]g.39Bb_.L1.~^K((<=].H5gUc-k9nT&?a7,E|L>[SmOMZ4>)D1d_U0RS=F^00F),u(cY|r'0jrnN#/;B#N^WJthHhpx[VR)@d|Tc>|_s3FwN{8@u4tc:f7G79QQ#9kM)? (BN*3?=}8=vd!<@=K-8-K{PVJHWs0@&`*`}P{nyjfN$$v~`9SQ8jF6,	yiGf_c&U2]oIf	PrWOM$`Qp4v>HMJCSDw}33p+e9WBJzQ?1vf;@O-ts`}?Kp'qC?g#zJg&K2Fk1'cM9X!Kp,;{kR;+NXdUe=8.^ticXDXS<:|u'c|LN~UC,;?(;&0,$ct@0pI,9Et<_]&N=Fh4F&+|	c>kp&ut>`qos 	+V98p'9EuY?HEvTPU6n69R9@<S,a1KpKc|Z^Rs%:)A&c^wr<J)ta,th^_Gb$yOVd]3O6zm,,&4<jaM_/|v	e-e(htgEzoj531+ZZ?b1GDNX>19AI1K^Jr6NHtrXBgr_=PAP[*'R)1.E-bJ%D`F,1W#_F)CR6(71hhhll5J07gVm4GKpL+:[~@v|;8_#ZzGs40F5GPq0Q0l%cswFqZ|`v)JT.g**^iF6Y0	!GU5t>Mf:Xs89f?Cv.Q#:ypF+mi%-^X8/lwm9Z$%rB )NF8l^ThcmNF _b{y3@y^I?(%RLcc*` d; ARY0?X]4;2~53W82*s.B>/t})3{56s0RLZVH-OX''DkFe5%[bis}Pl?I(du +}8't9,gKkzUR4)L)r$30Wj4dvC]Mn#v$HqO<f2KiZ-W/US#`dM0XZ`-!1Rg/37DUbxFSs.)dCpYugMa|kTPaM:2rqZ]A6I@dK	N(.fYMd,=/VNm.0I)CUJ<YzQuEjbkcLa1]f'OIy#/|l	=eFRUuQ|ex7WE!F4`c, NQ)B'L`[W~$#,+lXnB0G+.0lg1<HaD'MUaqOioFb!mm[U#(DlX[Jsq81s>`~*{<y%5LJA&ZwmX-:bQ@.46I9Sq?2mT!.Z>R@O'=J#l+bPN!sQ6!%d/a<FTO5_E-/-g!JvSBYH4HjV0EZIlh[+*n?EQie0H3qqWZ%JZ0H5&L&y1yr:Zt`'@}@E>G:z`8NKsXIN/ [&^M0LZI{Siz(ej!:Ok)v[G(yT7O94C1#VuB%^?N&?$XBGdtn&+}lhU<t[4X(C~5emP0xnZqA{$E2)k%!p8TfO:vjJ]_O}xPa;J2h@.S@1[K<7J&`R 5=f;qM/X%j46e8YG~E-ara1(W5G&	!W]K wbTYjen2Ke2/e$`p7I#	H-v1NhvOQ0:{,p^5#dMuu!.T8kb:sA6E0@(C18pQ<C!g4 u$d_c.PV^PfJCaI,N_W$Hj8Bq5mPRfOzLQg[nzUA/W~,tNiO^5fg-2J/*A2-eb %%V:0%QivW1$[BGg_ms	-_{J7ut{F(5#p%%g6DC;(K+87.&pB*1h2&jM)MPuOf89hb)LD4/u-Gs;>.L,Y}L&ei-2l>7+fz[X('z<,ok93KZ1'`P 1[H4?UPgj`F1>M/6C|lWvO41Dc3#x`~K6W2.QoO|%p;D	&<f2]qx 2#86V{cr6e*KSZG@l&:z!B%E	0?^/f_!N,d/Ij*%0;Z3Zq,	FGy1IG|gbR)/w-cYZ?`BnutJxe9ewq&(lG`oZAwHq`=8fG6?i&.q/ gEC:3Yq>uA>F{'VktEMH|Ch+3(NkM&PU5i4 g=dF_Ciy+5;X=l/#JWv<-Ye$O1]RPp54{KQzBa^3|%0-q9FAD~SFg Py34730JDK<}3SV$X`@U2OSP&C$Vl?E,]MGmZte5nRv?1pEDy8] _&{`TDK|s;!4y&4l+Gin6Q!&<aSL:/g}+4%aH|4{GOgQ@b!ag3d07Ute]Es6_N,B !_lF;HI_fKt	:<`E+*>CF}V>0|L]D3XCXf}+Crw;8#NoX-ghX4ptz82.#Zc	n71WYc*$62Wze1k	AV>t5,U	7!P@!)^bp`)SOmD-MNwBid$|H(K+$RXAda,0{'z,0uGn=CC-OGQx9g=LL<je#)bV-P:/!_05!X`z}b0k0R#f5upG[Edr<bGS%j.>s.v{'DBIM0xAS7o?W]|7q T0h}QAS<nb3t@ih!JDIH0MUrg7g	Qb?	j5F$d^_>a	`-39:{iwS: H]-YJ1>a)2fOb`pwp1(OF^qb9BU`@-k}6{.93t0F!B*(?Xx2(6<2a1=:/P83e4b^Sg%40>|7E<%<O64IkLvigWj|$clRFx'~]:*`7Uud=1 +4JF	:mxrYJ,?%cesR,}UE,D}cEHHiVCQ!?lr7X;Tv<FNn!6To*>XW6%7R[d~%*uROLrR<3sLC1G[pR1HS+5:$ZTR9?Wk*l(BsM*Bu:u	?c`Rdh(ZR%]+PC70s3VgE?(t)EYr, z`X!^SAjk;	`/iYeo-0VB|Q1~K5^VUQnF/+#ZqYzh+y/qn: xY0xCB7R=9$0B{ntQI*Fa/		iGL#49S>/-J~e93OZ:b16W&#v~-n>quzyfd4}`,y #| bOe}6wsg>(yNTPy[E@.I*~/&,~Ouc4w/YwQC*gLd6>jK%VU{#8Mc}k@:j?FMw`t@N;JQTI71UM1	SUXQPy	of%PEWzI	nO>dK>(@hcJK*D$$ubL+,mzb,/@?q,2}dr*LCt|jUSN,f;~vLg?yLnU$[KiGS1jbVED34#vI^_txbjTqV);P(DHu%tCzpO5C:#v$!54J-Sffv,VuNQ5/A7OrV?/?@SrcZ:Gmc=cyD3A{REe[&o,9/Xgr<J}tPb	@]LUN$0Hat'lwgI,Iz2MZ!-Yc+gz)7Q^s1Q%0g5=7(v,R<LM>iUM0sE KY^@)J>MRW	*z7w>OP.Q@zzCDPi6#la >rA.*+&J;]v-yt	cwOt;q{c;yM.8z})A@f*p Eg <Wp.]uHW&58#TtZ}P7)22!8`(x8*9P%o)%9	jejoC@kr+8uxqZ/g,=RUE'8L6Ox*XX.g$?U[@ 9{@U_|#;kRQJcy:JuH04SuSNp!z~E`}]@bv$G+j,83q;f]Av|C-	4S;Bp,U)hBkZpUZ(%Sch	)T!=pcR1K?j207NGk{	Wd=b._B$m	,{OG:2eQC^hyppUM+JJ,-,X_TDHr<lv?O4`{hfaFydBjMs^=S<K vi78SUC5|`AJkkK0ANZvU(mF&~aU['H`3YZr:>UQ}j,(}hcG@0X65{K%QlWS$rS9Q(U3?$n}hrwHq&Te]5sPVvA&m[kr]ydyh75NoN@W3^8TsFUoD>pL&	z8#yK/V0Uf.=5^Uz*{sa&QNoB0jkqmCS+0.i)#;C#xp/MRtL'J74Q<}jIAiZ(Z/Gj>s6>V&n2_'O0$k`#Wjb/1Ru:PlB}NbwNuZB9HQ-R Ip}5rRn#vA9Busz6Xs32+_y,y'S!B$}z/,w= ZJ.O9_DEjhpX7Dr*KYd=e9('ug[F$B~O(%)p_Q^38|`QbUH(YqCmQ0'2wQ[kIp'>:ym/@2a`@r Z]M'k@N&'yk%omH3c0&)[L_5Pz? V-B&HR5%'p,2iP09__#KhA[%)9gyp(v8#bNz)R`2N5>j3Er!1,I|G?C%&N,yL_;?#LBdf04	X/6YnNA~:q%T2I0R<qLYF^Tu-7ctR|RTC)bT;`^g(mxzJXTSMeNCEw`Er	J>Nu`1.QG0o}0OE9kdGf*h2tw5N[+ .WWL``qK;8}ug*L +XV|7X#-6}R~d11aa7*>.<IsI ZRQ1G^G.s!RSo5K]f}5*Mg]XsCLC1?k'9<x/fFkImZx]%r=Q}xxI`b	{i	mo6,H_ga QMFUG a+DevLeSz,Y]*}E($6^h&~#N,c<lRS^^GpAt]PcE=+I}fm`?T*0lt@1OlOT{YC}MgCm`x1z1X&!_$!S&=MJLB8u3u/>1lQT[4NP|0Om|`Rl</mepA:jNn@KBY;O;x0=!9?:#:^nebl5dm@'lU>,O8nS:E9tGf3ZDd%HM9 N(lq7j5%2u|U*<2}u,%WSwuPU} AG3BBjVBxB-	7N?oWCV-$]}'HW}(O_OD*LTx#Cq?wtDd2=9IlVZp:m	t1FZzr8XnIXeE'z5y9Kg.,G(CE *g)+RArvKa.cmVcJR9j$YgujwVs!$'25;G}74?Y,N07T4=U)G^42aOu*7wBc(s+m!(E;ZihcTA3$V:,O:EqI)t+|F[M39(wTOO1	v>`.{z@GLYZHVdf][	bAOO8nS)y5<n^*:@!a5LcnjOU&[ndv4B-)Xb]zO3*O%Y}5K%-0QSN	MAD@Sx	E=j@6y:OCYz/Y^ag9VP'kn V?Or7#=Q{-+N^,FZ5HZmkt0eJM},34{/qOY0'>]n!1:p@GaR-]IWU_e@}6%B	,#3P'Vau&s'(Sjde(<9g[W<G1ppN	/1;u~h^qFz;G{I[b*Fhuj'gN0O1}H=	jYA_eZ	yEj	M9*mLc;jmS4g~[gY2oR;Fe9N;s'# VT9xII^1HerQ.Yn,qdo&dp~9{R6 8/%2 7x^@BO'7K4eJ3JWyo7TM/3>(<W?)7X[mo:9007k[,f&1KW^HXvam#}K8`@ljbIv+NfAi0+E(bgcBc`U	Qd2KZg_[.zm!.1Ux%0h.*cM_WEbp+d-p b0!.3n2iK)<4=#zv*fKmjC<~v/9_9D@j!^nt+eD{>L4*t:}1+Z/Xi|Wad>!h2.<V%Un@S|ZL%N_!.)oj,B%	BJMWxH~;XB1.5L9zZa)Z/~']J9L#_XMbZ^j(z5^wWe*O`FiRQ#tNUR4DJPh#{([Dx$`r^4le#K.a#s4:UxT	-]_I##1.~]cb<;EA/`*(*_0gJ@;u*soXxO GqF^kFQ#YT?^bT2gN#^>=/K_sX,+:kQ<`{|e%Zp'v^wZJLWL'X7zDvD7!t8Tyae3B'@q cXi4eDlJN+G)nSZ<9Sfs-8O~4*@0zZ%/Q]3rF1WEe>eLg*%WE~`uZK,Jjm'&ecfg#(}Q:V	+;yNnTdO~~y=(Ux(9aB?p>vrBwe#W$]f*w3-cPCRb	,8H1,_/M'X#72DKrP1Ev8Ht+<Wgw$2p?qI1lnXFHb :O(AubaLE#y`.6zpJP`zk'>)04sVE[d%YTA0.<53x=[F'1,_=[KLWB%A-wD2nHjf4!(oOAU@PLIXDdnJ!I}uU1:<%V2om,~RO%4g{Oy|lEH$*rE?Uw=KAz9>jpB)YUS^wxS;3;)ZCWyQddX%BaBo`gcT({S?cV6B7|0SG']3 g{(VM0PVS3ZwTI&cJ	p.'vGX$*!STUC&}SI Oz`m_t1$Qd^C^PP^.2^Q^V0_1;PK/~pN$YDSXp+e-{rR}{uaw[CM,976 $;w&5hz_yQ@T?Pks[wI/RO6* r:M[z]	l*t$T$~imjQTwBt	yNG%0yhX}F_5^Z2~QO7f2'eBTchc-Ln6!~Vk+XA(G}%z`0Rnh>k&aVLDGVH)(1]<_>Vx4$NzQbe`N4PNq,y07/5FN,Hc3O]B9[jYAFiFVv0Kx![]<INmPyjYqDPnYwFmOQ{rZ>9zm`G ~$ZOBma>gbV^0H-E@x9p/.-2lCLdK+^f@7}GilI.`)9#X|CYW/jjMYRrA:.#@<5P:	'eXE!,#tyVP;/<6 x{U!RUZel1[GhdQW2=O~)su.|dU{Yf N~)pFPPRJ'$}FFg-MXA,.Y)S}8 aaaA@!p`R/DAm?d9b@VLdQ&$hVGB!Q;hv,i*! tZK3~_5*6:nC3/=U0U{fwT11:msZSJ+vL=m9U2oYE-mP`;bhAtEIM5c'[I<-/o.xE)Y5R)zVSKc~wF< u%,jD(!{N1+/Yjc9U;ZJ.@f;,[hr})ZQ?ho5t@LZ.RV1?Kwi97.Ih3t7=.?7D	oD77U/V<,Jp;87i,	IMBjK-c!0sk'</ 7f)u67XOM@+3#5t4Ema+135o/}lR8>XSq/&R5FLx,d&:_Hu-i-F4%1*h_n:` H~&{fUJJF;-cadpwu+)9VY^JaG%^Z2,W@Xy3%Z/3#f2-kRGqJlwL/IbX=kBfP{4<?U;xH.mN<e&C0^B[r	+D0*$amL cJFd^~%ZTcycQR%5uw<-6y_ASrSm;UC0(hTp	k3VUKn>U$5W_OM[v7(=ix/]y+=39rb)5^p/Q~c]=J5 $9,Xp3nFf~)XJfIW{|+Lal$DlHH}?Z8{,	a}yR*-@_3Lae[B^<oxM?RU[/+v]T!M z BKEJ[[G;_ZWXj[c2-mraY6b<Z&)M,jRfd-^Ih*yeb!>|u3r(5Oz]EI#!#t!$-fa4C?5-CNqc <;E!;6,GhSa(LjwA;41t2+%%YnZE|JNP2pKzM	w]= <E}YA4,K0(~z<GeDi_h*r69	W87_p%*t8f+$%o'#g&)>(*vTLEN%Ig>Hr4rd;eHP`'M2riW(s~V8Ww-RikDU08?cG5K=6_KT!a&cEWNXXnh s(h#[YAYen~:GKreY^}<XsH~?SH6F  d:}4zQqMg#Kpd-X0M+5q/m>j[Vm	d)[FBsb~m(/2`hS,x*A++OR>,#Bpp#)2kS)!@P+*<kq$$A@g3BS>!=6TU9R<fPSu{s>)1gP:<mCBy_.qc{S-Gh6@-_v,1,'OD*tIC^4	Hvc@uGw4=N:.F2A?_i%*o*Z(m'+[D:,VTKSd2		uVf$P	u,d;#Uf2ZgaGYKVc?f:!(m%mQZv(?+T;$Z?Z,Jr8q@DHw~48lpNjMK^FJc_-1P;g/$02v/#s5VRXt#,;lO6X&=U;)Mx~k9(8S]bx*Mx(Z@+hST08rXqKsaVc|*C<uJMvIU,<p!>fn`6iMq;'N=KY>koX.[3[68.8o*<@<,/b9zl7@G*)hM	oEgxQ8Fw?B>Y;&|XD&.2&&t+4N)#=_ln 58;`byVK.MJg[vAQ~6dfKZ-YbkOzWNWh#	0l:6zp6qG<d7AY,4WN>p7e=$6jG33q5TiOk3: $Db>+JFSQ'~^D2saW@'51#HV$w(uB5AhCG	0Xn_>V@C/:t9kmI{kE	-V&iZ:vujna-YC9zfmDdTb@R/{#Q.H!~|K(]W,p=fOB|'^RGYv4?4kt[p1TGi:!M	a|*	Xq6(!%aNEK/[8fkC1XI6eac1O+1M@Cfxd,$`HKa& DR(W.'%VSyUGNo#hh<W,PX~F@VTheNV>{X^dTe]LY(Xo|nJ_Kmif>>L<?g{)5zV<K$U{1)~wkX Uj!V_f}:M%.^Su7:6x?tP-;7|G(u(EeB<JVE{U$Wb;ml@cH(6{xFDIW{,Yd6[bQx13zq[%Cd5=D:A(;|YJWdPur(`96,%mNm#psB`<>Qc0hq*yI^5Dwh%,R;rphTQW Y.tArMTO;-p'Zb>!S(FIH3AJRwl3K/(O]sAw!o' RXk@dRS%.mPH*.<H59L0&.[f_']we}FEUz>JI))}EQd%apJ@6LQC?;!^befp}9N{7bQD@AzZVh13L9d|~=dr#.Yrb.&^W9M<'S81Rt',/uY2&$5-hdaggbLY*2k_!>k39Z1.-;2}m**_+1AU-fSoT!$A,pnqNl=W.02$ur=%|Cx	@kCCVRskY^Y,^s5iKd-G]Kr?Sv[<}n173[ UhYxTYJ98c4b%TLwnLH0P%p`XlD0B__X_a&.}C(>u8	6nsl)UWzXvZ:mG;4~A:-ow.%PKs5 ,5jx{B3p2m5!v!Do$q^XYRj@64'Q@M9^(f:4b6pQJ=pXCK)Qq4YCU&[`sKnl2[Bqlk40;V!3]/it	)l+EzXYhJ;}(L((H!rTWeb5Qt<|^0=T]23{e5JQyM:ex94Xty!T?JJD7o(IP>{CX	!XJk/A)m/sV:b.3ncZ*M;7WQ)eJ7@[E=)`Kmt^-uUyo3-e>MT/Q$+c%b,9T[gt!,5#IWbl0R0*{	JNk1!UEk&]J8JSY	;o!0h z?%D>%pl51Ygr;/>NHok$OU'/I%edc1p'&nIb2CCYi:|!Z.QQb?R1~7JLyqH'_p1;XT69^<NQ+RD6)[,Q:2A'qi}E0*qyw	+oC,K+$^)x>3BXcEcJ4A'J)#p/9|;	>Y-9<Tp -`$>|_9O	M)&O|Z	:a2z[Ckc%kRfMTJ&1.wkv%yAjza>b,DI>k]6uP}1])J1MX>[nZ,B >qEtM/KgAvb4p)-0*	e4WOc 92>4s|QDjK[FOj#LB.^`PUb<	d/9+8{sOFS`59/15eyUzJNM;I=9>E 	Qr/&x/]|<OZ,~_@ec&'SY4<,i'&bO`mrC~k_9{83#:p/DRo]b6`E/m!*uhO%:V	xm+x.3 5cZKx/%By:?a=2$Y%,Qk&b5@wkBab#7|VmMJ@cD(%'Dj-`~%RV) mRe`PFc^T5W5J: 5IfSE];;.EL}7i	#q3u]><2q#P	>I?HeXIoJ44W#YB/SuzN$V<X~S/Gij-:qqGA4+N?Hy9q(fL{ZNPS:YjKC${m&,	8MoFTRc(1,Kj'	<IiFu0(FU[2SI|XF)ef^SugOp:!$Wm%@F:Qy#1&pTu	Jkbe%th*L}U?%n J3Jx:ADm;ibja1zH$`~M#4cJ[6=&[xj>RlLdJG)s2%}%nG8!)XNTY(NO!q_>?@xGCZDhc/sLan={W:JqCDVN /$N*-`2;Jhe6J:Y;ey?n@ d^]>G.8*)wFvW<^a)e#]CT8.J6$7=j*%u-EZ1u!,Kbi^;	} y&ekz;ND$'y'+0Mk]&%,%8bE|!NQvL9jIP95qUOO8#x%=l{4%aDqV 9>[zx)&=|C^us&Anj2n[.}rp16/C`:e<bX8EGWc6m#95A<5]!naUmtnH;MQ|0L2u/g<^7waLDy!! *2tL>j!hu+4WL~R(guq#Sa#`T]y+UZe9#wjb}&)r3]JvWr>g,I9P6S%i$:@>WJ +gK*dAJ`?A~9M{GKg'Did${;KiVY3<&G:DgXsGwE#*fbwHF+9d_9_HbXkoHec7EEAwbq)yz)igY}^v	><n#vONzP1v~EeWaI![RE=8Ly*T7x=CViPTNEW1TSJO66ah8Q0{#M7(L0U/BR>}q~Xq8fk>?!METki9mcAys>^u'AK]zxLOHLi'O h' jH_z>R>^%MJfBK&	'TmBw0]dlxO`05.,F	*Dh1&H=w&LLbT#p2DfL_zcyQq7x!=4dtMIFZr*x8Y5_ADN+N`.tFrLCT'1q)t*d<hqeBzJrLEM	{+QL]aYmY]M,;W*dP'8(Ky}	l/d]+ncb0BTCm,UCSxQ5(~!z-I3R(O4-NSO@Za+DLk$oZw0ss.;^0cR,K0=4'[UIRWe8	3SM7t*sI2 x$2138hHQyi0?M#CV:Be9A_TftxE5`g,HG`]^GNI%l7oMCEG Xl:=/`[.D%)j8H];|-V	V6cU?eCAP7B;.I;:2jAdQY?)o-H`1Fg~7XX9;XR+!jCH;f/9GLV3c^dV;f	,|RME54#ZODk'[0vhuj*ZCC1}@JyXZz^o3B:/&]$l(C(|6cy&Is%E<3/1E*.L`.mWM^Lo>oPm?aw+51KiXS1G&ZGid15Las){T``3:rI[OBl'|GI?o>W>I.OP30(V`T'j'>;b@hX|S0ZuA*-_~Kb)!T$Y1{'.*ISL	tXD.Jp!WB:Q@>0d<Y:u@}&6FlEfJq79[ifj|9$x*h*u1m53wl=zOg5R+{A(D4#ntBbj_	Yn 	I58s_^ a'i<^TRJ.	9RXa(<,kQ)Q1&&mmd!'rTTnCgrm)dxjOHW9h[U#x?2Wr 9>ajA]@qo?]7a`9?S@^;'8gqY=.48&<5@,6tCYXE]BmI~Ik*w?0pI>((0z#Z|!XUD`>(y=a[i,C~-.DA^Lm|xZ29BwF)<@eV!Y}l ??%K@zM*$CbvB_']+o<kM wft@eDU:r'1n3s?WmPJ8c=5'=#PVuDMj,DwolhPGT0.U+}5Q`(*Z:Lps+!Iv`/{{Q(,7s*Kh_%_A|{!U:g^f&{@fNm:T=,~ER#Uw1QD!%e/lRZ:shXnB?SMMc2LWp6PNI.pQig(CU[Knxd!p^8+'[c8&UUG8hZ!?<3CY{D'/mr%*l~&42=mCi 4E-{obNbUZ)Z:|6^C?#n?;m DexM>GWf@m<'-K=p	P&b+F??M0W,C4TO?=*h._qkE8p}U1|KrN/DS&6;^[)EGYR*,TDl.Vcb~ody#3JUVPG5P&Jv*c7mza#_~[9%ikpZ.Os'A9Gc&lB1cpVXq.R%}w63	W[I.lAK-QUe(9'R:+B0W^;oDr~C'Rn)7F(u6_=vIUr?C39wi74RK)! :FJy]01)nH-pA$FacT0#)- G*UWbc{=][yR._C^L? a`=`/m>.}yFXc#7XMaz_QQ+v<+s&O<n@>_'4qs6uf<jN49s+K@C&y.NtdTi{,ES(_'vLBlL(f7N:=da%oPZZ4xnaMm$;NjTXn%`Y~$IA7G-`=k{d?|D6Vo^r#i63 bkWQ%RcrOK^NKFB{$+CaYeJDMKe_(Cj]QO%:a#cmRdmtr)./z<>a9V[>E>[4!%M _G#l8Uq3;:{jOMr)U%Z]q1OQNOGm4SK[:$zo<NgYQB#I^.26M%'89ed',]NQBif.-~@_d;',eUXp`?a!=~`r8}M44hQ&;*;*fqnq)A9eXvn0<5EU[7|2baBg[=/K$uWgv<MIxXHq&0]NLb!*Rc(,9Kp9IBJl4y+L7?krF%U6~Ft[SKP 	9g(9t#U}	%AhWbW6%jZyU.(%9tT}Xcs5q:fG<!M`I%$6v}WgWO`QdgZ}9^rsGz|Je{k7$_~@~PNch0h;0: ]XURdAxyP=c^vjoBw;_IedIU]HAef6!I0d27/'MJwNKBd=CF?/%>I8#kxs]|B,69OF:	O4G&|/`_@^TC%94dI,V|+td	hwtWb#up4<;FWYeJgd@A9xVXlC&u6&}OIXBjk4! 3jv3)+D+HaAQC)OpiLNsF{/hANkcR&{9spjGQ&W@!ujpFtZ%QWM@9+>0@&yC	|j#XY98l6 tN:CyN[rt{$Uq/{0T(SgADM3P~ul,c8oDSD@<]HBU=#*Zq-jo44)F[	$e_/8(yNO&jUUN+M%cQbP3^+^4zPv-5}]w &|<z'.L:IW3Uo*3pv|ZIZhB0K7}m6SFLfI``7&N{4b;MhL&&Ho40a;+v~kFXk3b67M5+op0h6A.{YYoK}:I*SsS~ME56Q.:6Y/	}9ObV#|&ZU1#I` Blq4?;&'y/&I$.8MUj'Mv=kR}tJ?(Bu6<[]:/Z5}cKfJ~P{V~:OwV;1=Y?34hgdsQUy.Yst``4i*BkMc	UxDG`~3Oja_}(^Lwr:JK$8f]xZL9idqzIR>]6Y_2rBPpFHfV2LTBd|UK;O:GzsRrwR0*4(QZ[e4FPC.I1	TJ7172UAF:(3:d]+*LL`6 ak%vB$BxSKA'wz1^PQ?Q0EsV>.J?1jnU@!(I_`v7ijN3Jt^7S*3^1<_DU@mW~e#~vw+DpAA}X#f	Wo]sP']C;V5._82!Mm-7CZh;=H,Z4Sb&^!cuzl<{3D,/w,Z>^n/H	90F'k aEv,YB`?jRC}I}Cz-yY~d(QV@?<;I;DaB.>dL;J+<+q4J/?GS2:EO;b)5o 2q<iFW!R>ap=rr)C+j9It_3-/yH`r(N):+_cf$0:FO>!2pK  #uL%h_>k,/a}1IqNSzLK=Fv	 xetEh;{Tgly$w>e9g'y>4=B*I5#HoFnm;+WrynL$2Sd[I6-/:iVFHc$l`G!8[mi!2Z~FSYGPD+(=8tS(d/2<;gODR0(oD<Gcz-%0	XDzD1Ba3=]$Ng!g8_dQx-Mb7+5Y?$Is>Om5;,h3	;C>i!4|@}P	-8prhT2,{&JOZX#CrdAGU~|P	w,E.@kUij(%1+_16*T5Bqv3=}GDU!U~PPPq7'q7AQn >~g]DK~mm@qGVtvbpwkbc|*ZYB#{m*w?Q8fL-kio|]K |w5F_6p4s4.HHld=Z!F|rm@7E&VASOG;*1vW?IGW_X1>g#wCTrBw/PEOXi-Tx^+*.k!|lG=fZiIe<ojIJ}XQAQfx[!C.iZ'ZeyZ?(7J!.0~KHdSb3kJW&Lw^lA+B7X]7hvLHq;ZCDM4%-?#T-th,)EbG(9RA5)3H]Z*a|R5kWr~>S2iG`3@A`WkwNHu,xrWg*e,D,(j.=Y`THSye@F%(o;D$ ncC29YIP4U1bH`=K+T	NI>*canxRB/e*3K#Gz=jdfGG+.EXj^:1K<z^~'=!GJ>4dxr@'aMYdDd#5s>{sE!.o,1FnXt4fBccR|4uK=;+uX.H`}t?us!.~g+'dMtHYeq:gmn~uV7sgz<q	g(c@<)=wd*FLW/7S .8r&z`JFDU4%':>XcZ*_3t]VQ2y8T3Bg$7xH2i]+.9>k$BL+d9PGrzX)'x4!c`^Wh7R[?g|Ef|FjU7 r?0S<KztsXL-7{$N%<9+8v8DbGIv0'9C=d[bpdz?8>z'5(i}1'_)bbrW]J}4K B<B6$MCM,C9J(!g 	M`>#>5|bR	_8'EbpCp&j+{7j3qQDvuSqR0QE6Xp/&pXd:ctOC'S~Mk/mOd+S:0iJTt+e-Wm_mb7icp6NW*K~/c$ZB2:dw^oPu=+_zdEh%XNj?+eK5#4Qi?wtb0H`oa'O?Zy1M00n*	@H7bKe|~*vVZN3']Vh{GPxIy.~Bwa##I%UsUQP.c9Fk  &OC3g`]NYgygqp]w5*IM_@xak<XAI?h:MxjOBw+}6uO0{97!r{Gp{Cje.8*m:,bQ)z eJyCC-UAP,tuyv65%K2au<U",80743),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("ride84",function() 
local Ri=module("Ride")local V=Vector3.new local rnd=Random.new(5)
local worst,turn,size=0,0,0 for _=1,60 do local items={}local f=CFrame.new(-10040+rnd:NextNumber(-900,900),rnd:NextNumber(0,60),rnd:NextNumber(-900,4000))*CFrame.fromOrientation(rnd:NextNumber(-.2,.2),rnd:NextNumber(-3,3),rnd:NextNumber(-.2,.2))
for i=1,26 do items[i]={id=i,kit=rnd:NextInteger(1,58),color=rnd:NextInteger(0,16777215),cf=f*CFrame.new(rnd:NextNumber(-230,230),rnd:NextNumber(-6,6),rnd:NextNumber(-230,230))*CFrame.fromOrientation(0,rnd:NextNumber(-3,3),0),flags=rnd:NextInteger(0,255),tyres=rnd:NextInteger(0,15)}end
local b=Ri.pack(70000,123456.789,f,190,items)size=buffer.len(b)local s=Ri.unpack(b)assert(s and#s.items==26 and s.time==123456.789 and s.serial==70000%65536)worst=math.max(worst,(s.frame.Position-f.Position).Magnitude)for i,q in ipairs(s.items)do local w=items[i]assert(q.id==w.id and q.kit==w.kit and q.color==w.color and q.flags==w.flags and q.tyres==w.tyres)worst=math.max(worst,(q.cf.Position-w.cf.Position).Magnitude)turn=math.max(turn,math.acos(math.clamp(q.cf.LookVector:Dot(w.cf.LookVector),-1,1)))end end
report("RIDE84 packet",size,"bytes, off by",string.format("%.3f studs, %.2f degrees",worst,math.deg(turn)))assert(size<=880 and worst<.05 and turn<.06)assert(Ri.unpack(buffer.create(5))==nil)
do local clock,track=Ri.clock(),Ri.track()local sent={}local t=0 while t<20 do sent[#sent+1]={at=t+.06+rnd:NextNumber(0,.05)+(rnd:NextNumber()<.04 and .1 or 0),t=t}t+=1/12 if rnd:NextNumber()<.05 then t+=1/12 end end table.sort(sent,function(a,b)return a.at<b.at end)
local function place_(t)return CFrame.new(math.sin(t*.4)*300,0,-150*t)*CFrame.Angles(0,math.sin(t*.4)*.6,0)end local i,last,big,behind=1,nil,0,0 for k=1,1100 do local now=1000+k/60 while sent[i]and 1000+sent[i].at<=now do clock.heard(sent[i].t+50,1000+sent[i].at)track.add(sent[i].t+50,place_(sent[i].t))i+=1 end local c_=clock.now(now)if c_ and k>90 then local p=track.at(c_-Ri.DELAY).Position if last then local step=(p-last).Magnitude big=math.max(big,math.abs(step-193/60*1))end last=p behind=math.max(behind,(p-place_(now-1000).Position).Magnitude)end end
report("RIDE84 uneven steps at most",string.format("%.2f studs, behind the real car %.0f studs",big,behind))assert(big<2.6,"it stumbles")end
local S=H.atelier.ride local K=G.ride assert(S and K,"module missing")local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="RideMate"bag2.Parent=workspace
local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="RideMateR15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=7654324,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}
H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}
local function got(name,op)local n=0 for _,a in ipairs(guestTestOutbox[mate])do if a.remote==name and a[1]==op then n+=1 end end return n end
local X=R.origin-640+13
local carAt={x=X,y=0,z=1500,yaw=math.pi}for i,m in ipairs(Motors)do if m.name=="SOVEREIGN"then carAt.i=i end end
mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)mate:SetAttribute("Wanted",2)for _,k in ipairs({"InApartment","InParking","Studio","InStore"})do mate:SetAttribute(k,false)end
local function drive_()for _,f in ipairs(handlers.Drivers)do f(mate,carAt.x,carAt.y,carAt.z,carAt.yaw,0,carAt.i,0x203040,0)end remote("Drivers").OnClientEvent:Fire(mate.UserId,carAt.x,carAt.y,carAt.z,carAt.yaw,0,carAt.i,0x203040,0)end
player:SetAttribute("RideSeat",nil)onFoot(V(X+7,3.2,1500))hold_("ak")for _=1,12 do drive_()frames(2)task.wait(.11)end
local a=flow.remote[mate.UserId]assert(a and a.obj,"his car is not here")street.doorAt=0 frames(3)local pr=a.obj.PrimaryPart:FindFirstChild("RideAlong")report("RIDE84 prompt",pr and pr.Enabled,pr and pr.ObjectText)assert(pr and pr.Enabled,"no prompt")
S.sit(me,mate)assert(S.driver(me)==mate and player:GetAttribute("Ride")==mate.UserId,"not seated")frames(3)task.wait(.2)frames(3)assert(street.ride and street.ride.uid==mate.UserId,"the device does not know")assert(flow.closed,"my own street still drives")
local kits={}for i,n in ipairs(K.kits)do kits[n]=i end local serial=0 local z0=1500 local t0=os.clock()local wreck=false
local function packet()serial+=1 local t=os.clock()-t0 local z=z0+60*t carAt.z=z local f=CFrame.new(X,.03,z)*CFrame.Angles(0,-math.pi,0)
local list={{id=5,kit=kits.taxi_t3,color=0xF2B30C,cf=f*CFrame.new(9,0,-26),flags=0,tyres=0},{id=6,kit=kits.corolla_t3,color=0x335577,cf=f*CFrame.new(-9,0,22),flags=32,tyres=0},{id=9,kit=kits.police97_t3,color=0xFFFFFF,cf=f*CFrame.new(3,0,34),flags=wreck and 7 or 4+16+128,tyres=0}}
K.heard(Ri.pack(serial,t+500,f,60,list),os.clock())end
for _=1,40 do packet()drive_()for _=1,3 do frames(1,1/30)end task.wait(.03)end
local n=0 for _,o in pairs(K.bodies)do if o.obj then n+=1 end end local ghost_=K.bodies[9]report("RIDE84 bodies",n,"kits",K.bodies[5]and K.bodies[5].obj:GetAttribute("Kit"),ghost_ and ghost_.obj and ghost_.obj.Name)assert(n==3 and ghost_.obj.Name=="PoliceCar","his street is not shown")
local hrp=player.Character.HumanoidRootPart local rel=a.obj:GetPivot():PointToObjectSpace(hrp.Position)local mine_,o1,o2=0,Ri.place(Motors[carAt.i],G.trafficSkins[a.obj].meta,1)report("RIDE84 I sit at",string.format("%.1f %.1f %.1f",rel.X,rel.Y,rel.Z),"window",tostring(o2),"armed",AR.held()~=nil)assert((rel-o2).Magnitude<1.2,"not at the window")
local up=0 for _,c_ in ipairs(flow.cars)do if c_.obj then up+=1 end end assert(up==0,"two streets at once")
local cf=ghost_.obj:GetPivot()local from=hrp.Position+V(0,1.3,0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character,a.obj}local at_=cf*V(0,2.2,-7)local h_=workspace:Raycast(from,(at_-from)*1.4,rp)report("RIDE84 ray meets",h_ and h_.Instance:GetFullName():sub(-40))guestTestOutbox[mate]={}
for _=1,3 do street.confirm(from,h_ and h_.Position or at_,true,false,true,rp,"ak",true,1)end task.wait(.2)report("RIDE84 hits told",got("RideNet","hit"),"blasts",got("RideNet","blast"))assert(got("RideNet","hit")==3,"he does not hear of it")
G.wave(cf.Position+V(4,1,0),20,30,true,0)task.wait(.2)assert(got("RideNet","blast")==1,"the blast is not told")
player:SetAttribute("Wanted",0)local s0=mate:GetAttribute("Wanted")H.atelier.crime.sum[mate]=0 for _=1,3 do for _,f in ipairs(handlers.ArmsNet)do f(me,"copcar")end task.wait(.8)end report("RIDE84 stars me",player:GetAttribute("Wanted"),"driver",s0,"->",mate:GetAttribute("Wanted"),"sum",H.atelier.crime.sum[mate])assert((player:GetAttribute("Wanted")or 0)==0 and H.atelier.crime.sum[mate]>=40,"the driver is not blamed")
wreck=true for _=1,14 do packet()drive_()frames(3,1/30)task.wait(.03)end report("RIDE84 the patrol car burns",ghost_.burnt)assert(ghost_.burnt,"it does not burn here")
local shot,pics=shooter()_G.NYDVIEW=Vector2.new(844,390)frames(3)G.placeExit()frames(3)shot("phone_ride")_G.NYDVIEW=Vector2.new(1180,820)frames(2)G.placeExit()frames(2)shot("land_ride")report("RIDE84 engine",(select(1,G.ride.engine(.03,v))or{}).name,string.format("%.2f",select(2,G.ride.engine(.03,v)).rpm))
report("RIDE84 button",exitButton.Visible,exitButton.Text)assert(exitButton.Visible and exitButton.Text:find("ВЫЙТИ"))
footAction()task.wait(.3)frames(4)report("RIDE84 out",player:GetAttribute("Ride"),street.ride,"at",tostring(player.Character.HumanoidRootPart.Position),"car z",math.floor(carAt.z))assert(not street.ride and not S.driver(me)and not flow.closed and next(K.bodies)==nil,"still inside")assert((player.Character.HumanoidRootPart.Position-V(carAt.x,3,carAt.z)).Magnitude<16,"left behind")
guestTestOutbox[mate]={}player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)index=carAt.i spawn()place({x=X,y=0,z=1300,yaw=math.pi})v.speed=0 frames(6)wait_(1.2)
mate:SetAttribute("Wanted",3)mate:SetAttribute("OnFoot",true)gch.HumanoidRootPart.Anchored=false gch:PivotTo(CFrame.new(X+7,3.2,v.z))task.wait(.2)for _,f in ipairs(handlers.RideNet)do f(mate,"ask",me.UserId)end task.wait(.3)frames(3)local box_=pg:FindFirstChild("NYDRideAsk")report("RIDE84 question",box_~=nil)assert(box_,"nobody asks me")_G.NYDVIEW=Vector2.new(844,390)ui:layout(844,390)frames(3)G.placeExit()frames(2)shot("phone_ask")_G.NYDVIEW=Vector2.new(1180,820)ui:layout(1180,820)frames(2)
for _,f in ipairs(handlers.RideNet)do f(me,"answer",mate.UserId,true)end task.wait(.3)frames(3)box_:Destroy()assert(S.driver(mate)==me,"he does not sit")report("RIDE84 stars: mine",player:GetAttribute("Wanted"),"his",mate:GetAttribute("Wanted"))assert(player:GetAttribute("Wanted")==3 and mate:GetAttribute("Wanted")==0)
local cop for q=1,1500 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=X v.failed=false flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/30,10)for _,k in ipairs(street.cops)do if(k.v.x-v.x)^2+(k.v.z-v.z)^2<200^2 and not k.dead then cop=k end end if cop then break end end assert(cop,"no police")
local b=K.packet local s=b and Ri.unpack(b)report("RIDE84 I tell him of",s and#s.items,"bodies in",b and buffer.len(b),"bytes, streams",got("RideStream",b))assert(s and#s.items>0)
local rel2=rig.body.PrimaryPart.CFrame:PointToObjectSpace(gch.HumanoidRootPart.Position)report("RIDE84 he sits at",string.format("%.1f %.1f %.1f",rel2.X,rel2.Y,rel2.Z))assert(rel2.Magnitude<8,"he hangs behind the car")v.speed=0 frames(3)report("RIDE84 can send him out",street.dropButton.Visible)assert(street.dropButton.Visible)
local id local s2 for _=1,40 do v.speed=0 frames(2,1/30,10)task.wait(.03)s2=Ri.unpack(K.packet)for _,q in ipairs(s2.items)do if(q.cf.Position-cop.model:GetPivot().Position).Magnitude<6 and Ri.has(q.flags,4)then id=q.id end end if id then break end end assert(id,"the patrol car is not in the packet")
local hits=0 for _=1,60 do K.struck(id,V(0,2,-7.5),V(0,0,1),2,mate.UserId)hits+=1 if cop.dead then break end end report("RIDE84 his bullets",hits,"the patrol car is done",cop.dead)assert(cop.dead,"it cannot be destroyed")task.wait(.3)report("RIDE84 he hears of it",got("RideNet","done"))assert(got("RideNet","done")>=1)
player:SetAttribute("OnFoot",true)S.tick()task.wait(.2)assert(not S.driver(mate)and got("RideNet","out")==1,"he stays in an empty car")_G.DUMP=table.concat(pics,"\n")
mate:SetAttribute("OnFoot",true)table.remove(guestTestPlayers)player:SetAttribute("Wanted",0)chase.clear()report("RIDE84 PASS")
end)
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
-- 1798809067
