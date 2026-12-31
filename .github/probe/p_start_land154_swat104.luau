local PART={start=true,land154=true,swat104=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("@i_<u@ [=B{B@e%dzeIHiPRe7go,'YBT?$>4T:4+>cH,!_2UfT^a#oj<<A^;z8+0h%MMDD &J5z]NB8W82(b;l>XZ:<q{V>F*_e=J'2Sf_&&Tp'O.K4MB@p[Z6w(,iRHvm'3J,6rZJ,exX	 4$g!/UQ:,?1v4'[1	pb>9]L7SBm:4BYy2/24Q!ok<$+U[[oDAOmAg&2o/`?SDO@ Hr^1Nrq5s7rs(;P^uS4!8[BMtN +,2]	HMNLeU/!,B_]$]}Z9cMKXe''Bcad4Xi{l<N	NUwvUt|ZPt8AKWysO71R0YmmnH?m%hT0k_>e:IJP9YtY1V(lv_lQ5F`VY/YGB5M1p0NO9?mk$3K(XiKYhGXCsZr=I'?lRU@/Nb|zAM>p	fAy'36w]n#T@!~PQ!-t/?aug@G>@d:T5`Er=S.VxO[M+(VfIJBD(Pt:	'OM2CxRdd4Y*[w$/S}2lFTT^CwRKKPopi?eMU>Aq}+Ctqb3Nf:	B1^TIdMIUFg=LrA^1[U_]E=/C}gOlUD^RcX?Z[FyiyDj*	K:r!4~XeSSFcO~Wv1]Uun>?,+,#}2kQSXV(&^8Q^%)9/GFbnF9nCVA&EjY-AwBJ 9;oLaT^8I[Mf9bA!vAK3K`@bcogJv/=e(2|b{GMb|.DtVX*dBMWuYVT@L;'+_UUD.h$okU{?Q/|.<]yjD[brRY)|k~UMoQ4Zwl*kS~BiHTl}w~R:-U&v!ruQHF@:^+;dcOiQVh0uFQ~`9cN'@?')cytS10+WZ72CWn-JG:XH6A@/<I>:	Jw/l2Xf[%3IV,)Lu&A,V,JI`xv<}S${s)b1_!a )L'B/R,.6/A@SS.:*!u5;`E@)I%2zi' WR{q:AH*6}`	5e$x@+I/cMlIyK^7nB /+{*.%Q##$MkI?gm{ U>I#{ePdCxDg+~`FBu|,?omx`KzfBx:ISGJ>wH=YU!&[&%] S#R`xE-0<'J5|9. sx6_36eM/l~8n--L+izPAGw?{0mz^O!<Yn;(:Av+_jQ6PAXN+/]RE[9%58o~S28>H#<`Pf<`d3+#Be$yA7Y-X<8]Y1K9o*($`xdmKdeZc&22gpBGH6H/44TG7*izVggz+ZzVxy82ZQ0M-]%hFA@B/=HrGdn0pTAg>P[IkyRq.YZsO?NKk1J+5R^lvD(XqV_D1TsL6AH:`f-1+V1!j*O7:@kF)8Od['hSHPYsL+R_Yv(+N-@~oQDN3wB,fB,0RUZ83ws>A2<P2EOeADXvZS#-rf=3!u2zGp!i[jvO}g	8ZJXS1S/18e2HNU0o6]:(uHUT(bHZ{HlsYF'6]7Vda=]5:d;|niZf4)Me*$STnWY9K?_r[;5oI.ql]J$bBoLO]&2b8qk`Z,~LY74*'x$d_g)JdrJBNW),c	@MBlXx(7*X|t/t'uLZ$&s&%,Hr5v}e^bN/+T7`/Z-0o1$@$<^av/X4lfGG&RKtR=)!KHbrZ{S=3:-^`fRzS]@`]c>#H7_oI&r2gtBsn7&=IaLN)SzVYO!9T-FK&wv<EjU#h8n._pxg_2q:q#hS5IBFW*,/. g!lB9'[P,X}3&c}!P}x#>3Q	K6MEM_0w)+& Xg5$A'/@./=	juNFifCJ%Y+!6FXKO 86>- c8!j3V^We>m_8ck*sXDX55KV:	)2`i	?2#V6OA/J?dLHf(($STb8c2EP/U_SyQ<QHGOn4Cqb{=%4*#abgjr{c,9PTG;d!v]fa{ *8=`Z!za=3-9?c~/k-Iwa.%{D[P?P|3lCY,/f[[%X[gl)Dq`c0K?O$l-@!	7dL<_/_Z}kF|4</e@+is'{U#(/C'*K/|1CNrf7,mV-7<Xf#T!ki!S_VNFa;,x`4Z40}-EyXLIuo~C~4FfIxq iw[S|9<SLTT ly?!LvOMH9VbO)uJk=/oTi$U!7rZ~qUqVfQ0mG$F`g@*,FyY;2tkycP`k23WQ*x!$@-lTTh1 2|*MKjHB.n$i'V]|GpM+R%pt;^J+g6O6a$a2A@O6Ob#!_LV(IH(VZ(7ejTDX9:FVmZmB0Y;00 o5c_;=BGD~P9t{'%k4R7$alrb6.cdX!]s1ute#:^)-{8n:Xi 1;tf.*;{*#*[jxuS1f{x%]Q.I&VE4MX^i-]7VSdc9F:q];ZvAcOQO	q@/j {:(c/{X30[='R;VVK6cE`#~zdJRhq6uY%k]wpy- NHXnz.ZGpY(fR~2^etG21E$8Q2a#-ajn-+'!r%axE4ol>p#1?-gdA'wV$R9Z~EoQ[&dlJ.YywjDPA%7)Bu.8$T%{QEXacP{SU-?Mib@eUwoS-Ki|k<t-[ZTLB8ncB#f))p 6+9!x^l6#kanOE&&bgJcO4c4ubiDF1lv:W/ ^(R!;(qv2~U	iU:hN)RN[A>?	6Pt0L|:B&;hf#9H^,-W)X:P 3CB;k*Cw/ZU3i?H[b3{$ K966U!w$/b	xJj}RB@$)V)=]%*fA.Gif&JBW *g-9p$NPD [8{KVVc~ZsW//h%mTNFU=]J<Hc%u*uX-84BX&#dmG|m=B7CUGVu*d)<c%t	W7HE qJ1cO%F{7`lEEp#;u(~k;&Lja^m/CHrQo-5[X	tclE'.4$!f^6g[:9>)A=*}>k =`LO'jF52]RY=['1;lsL*J2A]H1W:bC,m>1,!ZfQP.05Tk{U5g5;0|lCg1#vWl`8s6I6LiK<iHTXnK`Pw]WfvtQ>7.!%<]qmV.>QS{KGA-axO6o+Z+tMo$VAJLbqK'U-Adp:NLGG>|Z'Q.wt%m/p~.S7 VXroG|$8ku1Ro:6# TK=Kcgd>1J*r:Xi$9(20,vw]8;O5DV+3B0uk@u-1zHm!7h?RG$ ^+,9UHRM%%GM{$4(oII;plqs>q|lVpL dce9;$}CUTOoR3V=>o2aex)dg?CW caF^sA.ya;)Mdc6U4W[UWaW>dt?q	r12H&w{< LC''EaMA1%Vng(uD'H_>SvdKVW2<|e<@@aD;I`	4-5,!aoXDI-jaVO]wNd$J8$.?=&b0`_oRrcW4Rhkw34'Pa.+c1?sae1!3	&_[v_ok[-)Dm*`w3qW=%,hJD3+>'p[jcJqIq'X	xTe|ZT*eIV@/%fJ nWo(Czq>4l>oIa97cc9URw;j`;5{wbxx&A9c)y.Pa|.]a_#ra@MKE{3!Ryk  CWmu&Q9,s42bVg-sMMc bV]wFPKYK,b`@V8|U6Vt`8BQV!XSk WKI0BH2;yk_2GW]fQV?P`]=st~sw?n8f1y/W|G,}VQaCh!t<X/>*Qn.A/NhWRHoh^105'GwW44pR6	z{I+74aR!	F'6k	'u,'.ts9Y(K^&'XA`n;FC=5JHUCQ6g{S{@KXVXH32S8SLVIPj87>JoaPoQ0}aNG~=>D'pT#2h5,_1XU&5TzhYO9wT ><.7e@4MLmT4'p5kGMe;>YE'DyCHFBHP)vm%WMx3@zp)G'$eVR%XCIg[aG0vYGa=t`-_gp@BrP#0cn5Ie/|;:,b;W{/#edU:*PRm8-W8w5	Xz5U;MKSdk*Zc8%CV)}3g`^K9W.VTfsch_Sl zjg/gG*.k#acRMC6%:rlSc`,HGQaeij4;s54'Z/j<IC]'RQ6>#FMo6A#A?40hyJrH21yc4ZDUnWc`Xt+dAcV6.f/6Z1b4Yezj<]cC(e&%Eto?!b;bD}`_)[utCS%k	Gx~s<	eaZPQ|BTE<n_0(:_[aiP>U4V-oOjJjA=()G*a#&1q8@PEq<,-#-U> 8&9'~;.4$%;o=<ef'k.pA*[V)f(+Hox%x	22/N!SuWIYF)d~^Ll|1q5m?I81t7Lg'FNDg$JAWQzaQZakWAOM/hxBsPjO'Ct:1K<]5^3+_'Pr*[j2D+8uV0	Rkn'$](mbzE$	/X8Z .-}i54 &<*Y}8HPZjoNY$ud_r	U:vPX62$IZX+J;3OK)|	W6M7:k+b UaiES.n9dZ2,OP,1jLs+L!2%1C J7h	lR(PEOsE/z?YnDPKt/e9hFEhI+OTB1jo~8I7g1|)e%~$,LhTx|*mD)j_Jgamzo|T5`&WWXA[UBig j4~3(nqT8[W~YPO,44n=y_k)S1?2kBOpt(s`&FqAECPk.$$+*8 ^|_MULS(@-0~%,k/w.y3<DD_qKX2SUIsrj;Dg6U?2K<j>``;BA/]f<+n_vh	30c%KL{J(:!!UMa]<8b64=K<o^+RH]yDrU,w99nrRx;O^<2r!W@J4kiQ#Z?,{3ll5iL$7=OImGf(#}<Jt5].j'H8XV	EMT`@zrFbJ&5YogmNJ!J-Os@X-t!v_ib;T~G/&ToEF1Jw4HoS{}'%vur_	[RD3H,	kZn/$U9O?s&S,Rlm/@N!$%#G9ndkAJQ9(8)nQ;F36'?9+1c+Q2qY2$gF)ww896<@PozF98C1ZJM+=hNMN>{<$#Hv=!6S<DNXj}HvgS.o,1F(!s	X] '*zCX*|r Q<&-qn+}d@>jl3I'OU,w5NUB@w[]tRn8/=^6w:V+,3'U2REUB+%*Oc9|YZIJ&M/h?R=`W5d3&ovPjb|RB%qx>XFHJy<RXnd<L)CJu86:(A5HZq6)u`|1 WReLh&Ra?)e#C)cN=j5Q#;0#m4S$96%Jk%Qj[9ZY05`LF>o*$PvhNbT$ElCfGe//.I~vfyT<B>egRku;$=1NW=c'b}^Z#vRKEKXZ0P9b9Z!8*]?Q~dd}Q'->V!M6X-	.r	#WB'cEh($gI~^8oeC^|`oKd+NPB*~[zi&x]	tKn7zd 1Yl|sLRi)KAT?fmYG'^tvoJPuM4?3Yq=A{|>BJZ4T7LeZa*4&N8s)aqfZ-:9*P5FtMsk?v0Tx*.N&BlN6N/$*9EV+3@{i.(| EWjOq?.+'y^!qp;z51o5z4'I:#j&X9/BW6_N.6cKd.Rg6ZIANDQz7R0Q!LlokD=qo7E&S-xS$93Swq)Nt8l/1jqc?-Q'0-^^J`?}Q#*x#z$?(=|QxAI[i+}SJQ1WXA8Vr*[i&nSia^E@r)KslqAq@0T-lpzE>t!n)OP8(v42YdZ5hy:,&Px`|Pg'Y-6xbBC#L214UT	MllB+}JM3zO)J95K657B#,;;*6HC{T?)'n/x 0eb/9dj5&5qTT-W'/&3)}o5%zE5]	&hm?sJclFtO;_RFx:d1OK	5#[}b[8dxVE<RpNShT; y:GT^K zTd0I=V2rD,T7nfURta:&9*s+8~uC{6N`#ou_*-?J%e'jg]s|WKo{	&PK %jmL6Fe7DQaY]k#n0w7,=1tqjM0IPJ,PxXt?jYc_b`Ai(WU$;IJX?x6$CmLLafUzjpQPl-@t7>8hP;{kFpJk77Vm@Nun2d5bIDxl$N^q*~J0G&Se3,Pbe=E)vN@j6Ry3+sIXaZe]/zL/F -^xQqqSZN8u!?Q<[$4^tF&{2p|JSB6ufRFP_5YCt~.udJbTti^2'TMqg]Rj+za5$BeH)f_AY/cW>-)r`8|Y!@&)BbW97S6>$`3gP7 [<0qZ G!<]s^P?'whUDF]!hz'OuVC{=UW<u	F5KHyZrNg <N6Ksb+_Kn/zLN!2QfxzkP@Cp9r?H9z;6[ny&- L~3NrG8$-=vC!Zg~EsNJKbNWzl'4&d7F7Gq0}9-G'.})a FY@JRz0+0*conE@8QhuROs*Z4'c&`]55_dE9`-@Rbz2~vT7!(Dd5rs*(	i<q:O+u[B:CWTkpPM5:v;ALMFL>`3<;1.N~K$X4,6h(+;w7tr#7K&@XNBgsca9uXq(CvtB=AUIfwj`HB>^Hi$&9YIB?yH#qZ0&VW><`$+BQ5LUz!&0U	UAu^[tCfV][.KalB{oB7V2Gz5|P/ (a?s|2j8ae+q4LI!t%(T9q+S,A9zJ-@;K-_DYGUm%~ms%/+#&{C31>03x6s-;p1]DT.]2W1o#0^T2=Y)<c4n[G@x([Jl:N2THOZ%j]GR,+#9j|pC`-{=FPcTWE(YH7Kp@>r5`F.CKGOEqHA'Y!7STt25L5)=s/FEnVJC?Ht!rIpkk)H|8EEo72nlK>kPQ3HSTEt7EIW3L#ch#0zv6 fc+:]nd1XXn5W{w.hN.lf4PWLkYr&1O$<;:o,@5TS35c5`:u{Gm LA9ZDT'MX.h>A`;pjR1W%AQ5Tn;%(	u)I?,0jT%sVSidOAQ5(9@?:_	qR{MP].;	3uGSI|fQ<|ZBw5y0-nb~Ie*hdGt{ad:E#6$Sa`A|YPhUB1b=qu#RG(S<.Ax$=:	=iD_(=96obM_t~;W!_)a+6GJ6?{Gm0Yhso2_Fh[Sa(#y(/8$c0r]&]B	oBpU+!AB,7ablI<9`G}4,$V<2P3}O((5$zp4]#*cH<T.GU+w&S|^t#P;=df)nBJC `@DP<cOh%v2s;sPs+W*FLE4J 3XFm-jiQ=wXm9!_Cb?LEher8lH1C2HG^CvUv`So2i&T}|(x<3rr7!n(Mm%j<PIi/$dFPcYL].3fJ823*^hMjrBRq;;4)B'(I-zZS0=syM>s	#2Kb	Qr%lqLw1MELX !D+O5Jll O?AE_/Z$OX:<v8c+,Iz/{bS9& ><DBdA1?5rg9sNg*J6E`GfJYkbEo	*k*&46)keR8#iJ1'|.FHDV{nCrQ!C3(yELedh3r/o_O7R{C0$iOw|*f3@Ff%Yo/RqJNtVvC%|'}^V}5)QKlH*>*kW;2	 P*=ard-|w=x2>[L0	#x{ ``>C,*hdK2XQQ2zr6C0$CG!*KH2M,8{-rO[bil-o2Sg0GSR%gV:==<S*cgD_`NK5+iJ7=DN#`!9xudB9ZXE;=HE*>,A /i+tyfOc*y062%G`fUjO$6]}3ca/qHqX;Cf`,?@riNN'h6N&C^=Th}W*&U:h >IW35]EY^B-ka&.$0.<B3:.'R4	kn_^g%3M'0J:NO[qnF=Vp]j<c#:l-GC FsxKTqYBJ~T	Rp=pwXw&{@;	b@8I'3%_vhAd4{=M a&[T@DZ:f=%;l~bTh35EN([$5PT_?Q#gd?Z_/(XAwW~~=TvtB[]9R:]A0/NN{(lSdT*jL0>C9Y4.a_GIX@7`dchMtQD;mQ^GgX1`O1F)Y;-z2  I>Lsc HSD/xXn52.E/CWzM	:<sGP<o^m/EEKLy3'54,0 H)7|b%eS48I*^ZB/F6b/c;7/='&+[t	q+}W2O3*<dN@j^R)Wj*i())?7U!L.E.qn}P`[_B2z@	0	q&u&u& 5&HV;;O,ZzTW 	u@uMGkEZ4&>}y;O0Yu'UUhF5P1HhM~vO2iHJ	lgE]&BU#}XqA[5($lU=f0kg*4hR#3(n&JCZvIHBg<65>hgD?$66=^1zD%(SO8I!K[$N,A N4=}]&'ZZ K;S['^	=P9_#T11-.r-MKM3.PZaO-xW!H'7>@t23DH~K#q].{}<;rJc5U`IA6L$G[f:W,(`Y4[3XVz|V^E18pl<O1V.UB9}om>RwJxaIc9V`o[EQm 0h6Xj5a'FUV]65B<#&Eywxh<Ai{:2[%$M*e@l=!U`Gx<	H~uld9B P$2MX0@{O/3)3Pm'c,k,nU4DB5]g{Z6xVFzP|^[tK?XMIRNu%-=b$orbrb[Z_(}+h5]`^@FY-@yW~yX35-p1 sM<F?;cbpYgZ%%ib:{Y?`j&I[u`|^bkXCRKtX)SYACXz3ZX8Tz|aluQfmZ5^{=r'>93|7VXtI,VGAnZ2q|yAQBd!^_	gp8yV Od*2>-P'y@	ofM46>NY>%*tc=BrVVmL#CySN{=2@fZ,}]cjJ:8$V}XqWpQaspa*9#ub);_rSY1s[bFD	^P;+@4%YH>7v^ tsPYP@{AF?qob<m~77riR/p=@;6q.JD$j7#m+bw	FKD:W.xz#Iq]WMZ,]6LVk+]Sv!U30y}>O+^Z9zE?0&z:|$u{U8'n,yDMtS`uIaK$IOAJwD`t`m3aoHdf>jlT^ <'W 5G{0c2*4G2?LJVQupD8er?21SDTbfauP2>WD9s )'>_t.deb|/A/|Z&4[gV)6+B:k>(cM`!TYa)Zpf/DIdPY|qjf[jubP&!$eiH0+Ng{4}_Bp68q?6{dMya;2KQ9e.}]D~BB'i~!+o]fAC6x^Cg.s1.)|'sTr>{$lF9~O-1[Q(LEPzI^<Y8uVl	zgDm}/*$yvLUMwv.!Xk;F+	cr%OPQD%K~Y#ULX;W?M)Ni&:Cka9OP>#Cj*^1	hIO#:iG*[~]Pr{n~%r^arqVdiW}seu.XG>N&[G~6TU'R( :12{C6(4H 50cz	,{aexW)K~E-Zxzc4|C	mErkRK$Z?#,w5.u+]N:)E_2]`E-H8v0w=h#OYN=]^usHz/ukoQH&<GO LSreENVM+>C`EXRG^@@o=5d]NjRP'Sj})4IM*Jr?~L+*{w>aES??sIYfmp'xQ+x_{P|0Z<lXDqAOg+S+JsA:Yk%Hr5nCp#sADWsr7_'-*/%,jA(*We7Wbee,/[SBdaI1xbR]-`_CYc=2,kiE4]DS>+iP ]|x)0INWCj#'cr1ti[MIm#m}FuJ?gC	kGbkNf($C3<:O[.3QqwELIklWoH]1Ldz+a2GO9<fA*~r(qcwd=BPsNE!t%ckAR$NiR<,]DBx PBXM *016|^sU}I,g$A&U0&vM 	RNDrQaWl0bHOu9v-$p8	LJ R@ 3k%5|+QK0nYVux?K^Dc,?mrbk1ljM1SeyVDSVQA3=eHL&R	=Lu7adgz}Q8e](GYmR]#gQPQ?%]/5TCM7ur*W])E_Ce?Tnd!&)BY>9wr<!ls:L/s>4=@_B$NTgKo&47HEE@z#a=	@?<Ur%curF;/+['dLxzd5	N7%TYqow#x{P$JXwh#}8)[B;~b)r<R/qIkSd02_qF^K>%62F`yN-([i	+3(~MLaYJrtMf9,'zjG[h#O7k&s~0Tml:=mY5qZ@]tVrF1DIv(iH.M1EBdp<^eTP]^n+a[Q1k>m'FDm$^prNF|BCdNP^cCRa$Fu{9q}}:YsK`{R7%6ja8)f)u=Fka4^boPsJI/L*:X.nyEwx6y@Yed% 17MKhe`[yMMM}&k[WLYdFaJv_447Uyo14]'s(L(7}7	&Yfk/*)yqnKMO#Fk-hK:93#e@v}heH9,Uqc+U+ye/14W:gw	 HT.LpsDd-<{KaJdt*}{9lQUgPkolO2bUCCH*>{l^&|MRF[/<usfAduN%)yinv#;84muLd%d9/R^5O{%6_(|6kFHGzL^z^d1AwgL/.pdf*^9+b]WCi,CU,_~sOeX~;$Q9_BVC`6XAbNU=GS_E.xoD/:U_k!,#R,s(	E40>B'u`9S,P-@5i1sxN7(|V*C,f9JYY=2H<jWS|lY<orMj8.j<]GCG?VXA%n [$?p?5K&35+$kd]/2el=KY$D66RP]|(=vXUQ-aaU@:8LeOC;5Ze|R@$C85q:o?kr'D:V)5W.Zz%CC?/b@zQ2`	U	`Z$Y 3K:Qc^{D02_!`ozo9HN<_`SM[m/IS]7(E'L7Qh@,IBA5nA[.Ce^hA.S|5/0TvJAxJkA[ aj6Z9(3R*U+	e1w9nhOBQHNR-'UV]+nx|!P,1BA0^IA1^SO	9-NQo%^i'(0%'F%[*[68Ok+Z]xnY,%t3e-B;E@FF]1x~;~^dH	f	#(YseZ:zWf|NT'hJ/W5!/FsJd2F]yY|TpAkZT(pH5C,8q,M(mN.DaySD<Y{)Cd a:8g`(7w6r5vH.>`=&Q*=GZF	c<Aja{Lg&=/,Q=bm&?][*O<j	yLpZOKZ4=m!?bj +xh3a=.zJy@Fm{%:wanNY9@ilPA@`p_W.*~|Z`tkj[WA3FKpp!z'u@!m(,/tFI.pt?|LGe;&*B!9G>.+VJSBo0M2d<4uDcXbhHSE*IT_D({'{YCdS=}gFHWvdUWUgKu6uiuk,ubK-eZ6xEcpx9r20o[__K|	> ?E;~-)|Uh[a GI(i8'c^$THkBEL|s^#d~m{!T?Rl}nQvDvdy P:#bc$R;}&PV[6q9]h7:V]l9e$	!	,J|Ba._N`mRJcm>)Nx]|xuQ'/|x6lTI75~tbe2B!wVP&r:S'_&b/_|	13|%t{G)TJLGT&[I2r.?tAV uA!S*Mm&`cVsm_MGi?8fFb}0&DU]$wr%6<| a|;x99j |W*X^I)n'1L:}xXb'L sS`<LL #lZb&*N<8&p8][fk^7l~(<[)IH;eNyR;J	Xc8<bVGd9a,7v@cNr[<`t.!W|5a9STMw%fWQ'Pjw+MB-7yXW?wi+7F>A.g~b	hV J14S.3T.PI.>[V,Q}$:,GJ;bYFOo*tEcPudrF0VK$e3_(,{B8%+7(I1Jb?mCcJj>w/aaoT	DsX<p+(=.`}@=+STW5BJT?R(y3O9PL./j^i(%O15'9E~+],jg	P].mLDtI6(kb1?v  [Vt(bN)|Gx+WWT=K/:dM^ZNB1U<#]^3-4PY2-E[f-N]HLi`|1@ORQW*Uk*^+6Yr!=Opg7>V-Vh.[IC$=!wT)3]gHtHYxdj.PQ4<[Kjvm&~aI~)rP/0<[?*&[.]0lP:6lbn&Ahe6F+NS]N9J(uHv$>;@Ni;.`e4	Qh7fMUWy%Bc6QePk[N+B>WwT19U~~Dmc(X~r=WyD*T7$Ig#	e+MXk5}WMH`2ri9A/m;-oyZy-N~2IR%p8d@`Kc`3nvum?gIV2T,bGk%{c	6F/bRWF)x<F9KRcPE}@RxaFGMKCsd~%pX*{+{DaV3;t31+Dw4erR.0v*Z_18JKMEL<#og)4S:S%)~IcHL#v/3EyY7MUacyUxF<..uf[f3Sx*ZfF*s;?y&yk3R6$wLj4*dV]flSpV6iWt.,QzI4p|;aI* Q5Kh-l0=GWVGe8;BiAov#=+jWLb'VQx%K>^?e;L|qip_VU=-*LYX>HTLQD@UHcG2-WUPXFzU&w,=,x0Q1d#Td^f,vN`eYwtVoKF(cr6M{'05xR	_]'H^|6KF*3y~}=DHN0arWVbdB}DLG~ `5NS9x9mP08`!(%&4~PRKRcwWV	%v 7Z,hXZ&4u@@]t5.p~^z'C6/Ag~8CGJL1y#`:YoXnb)|GhC)&	4i'a:'JTIc;>>.O.;MW[M=wAZ&mUR[vtv.{c.P2JV 3I2dkHlKA/}	mR[*UKbD0oWuyIY ?b&X@v}<Qa,`st+~1i0UpAo^+[e$kIAM2atq#dze+ai9IwO2~xwI$5u<</Y5w~7;|RFo(~d}GP	cAV549@[;>#A*VWQVE te0Oo3Z%ReD8-`Mn_		jf?e5{tV&tE96rH[4|1S=z;g*peVENmawGKW_1HL	1G/f[Y*4a!6Ps828T~Xz;}0rhQ]#1A@q:6S6_t=S ]#H`8104-A)3IMvY^(??jg c[D4v#h>R.(~b#B3-6sTQYe(HEZ<%2hbVtMR#7+<ER d5;,i!3gXVO5U1	bWsi,LJ:),kJu5bm.dO/pm+>dbx0w(j8-zrUF*5a&08>~5zdz[/Pnkg@CZkB/7d	GCx,'1B2a@?JU/=I/Wg9k0Rtya9r0fp^a|fL3yK;gN|0D_hh8eb|  E!E72nl(o9	|kbM2j6,(7lI*$QS[{[JT##s</T^ [Q?Ry>k>~tx? ,J?U27{MJ<(H4|VE!NB(8p6!gQS{,?<~Ke<iafxX_M9-6JW*DBC_h?{f/u+h-N|+K:ZUDg.nC tjKkCIICmy.]b|3iv0 bpA@C|ce;X1]X977(vGx!	]*N3~!t^+5G:N')EIk,7^OY5?Prd*X_yx%7: t*07Ll=3/$=0>2*UU*8^4_Fv>=LJ61GAJG!V[dr;OhIyGI0SW6_8Kl(+THY`Y]><U6-C=:Vcow`sv_j{0'	NW|8f^	xCuEU38W2XVV^#fm1yKo*#ZmF+1/ExBNnmQ4)Olcp5yK 0oZ+I-%T_+S~#t4JEOE]%}$5KK08?6<h@~P-v}*wf5iVy<jCl'C;+$?$F	QM#-<JdA<GX(!JqV8L|k;2 nh0B2$QkpZ9b|F ROVMSJ <@JDH	J>Jie*B9]Np_T:=Za?	^OGuEZ4vA.U/&PR&iANaLh763K2>LE}><j]i%PtC,0:m]N#	sZLE<	C V}fYZV)4Hd:TufI%RQSIe$N-Y(C-S_?=6&<,Ov9f2cI753%1WdF)k,M=)Ie-h^;'O2epFp/As8s UcO8TcBL9B-w<#PIz!E6+8LfSS`xyovz_9dSBr1)[OMGBv%RI	$1CERouV1w[K	4s-#+2t5.uJQw}VQ,=9HeWT;9Z!]:}9L	oz)oO`d&Zky`@nH!=lsvwT)lZ^`nE`r,]v&#~7%QkAoGF/}D/R9NK*Ig2*t='EQ[M2nnHs;).k,dZP,WI +*-_<KYo:Ix^D('z]&KG!-pB:X+MUD$}TnWGyMke:3g9-PJ fj)2/O)U-a;nT&,G0&>2W/?WjM&4^d[m9[U8Z,S3s/Ubi`T{:^AZ/7bX3YdGdjN?Bv2y&Y9bM=*efvCx.#TW)}|<KQWzz'^_GHDdN;Q	EymJGfjo|BRmBd0!ouRI'KLH*^:D3P`%*X!:aiIE{C+1lPLDSTKI5@Fcep#1Q5|9UKcZbuJ{.B8z`n;%k]b3qh2YWTZy?	_+C:#IB	qn0+S/ zBp<$?]*NKwx,y^$>N&3,JT	(A	?Xg5;d/SFxWxx<;qLqu.XiE5U/!G+Ssbl4oNYY].2>K$h69.EY7`8'304O0|:	}Jej{R1ysg9l,Joqav%z'9uTt,P#o[R~*!#51+p2y1DELpeGRt9r^>[J%#u%K:NDq52'd:0zQH&	)B^SR6BFvhCGber	hB`e?3T,41B2#fi{j'!4qI|)t4H30=y7oda-,<[B|kx}d_c*gABnx+%~rIF'6P@SO(3?O,&z&DwTntz]7=SdtHVYd~c>X+&q}=DtQzDM;6{-4]<EV5&EYK>uWM&5'}wMQB?x2$2410%G]yQlAGr5wYtI_v:t?kd-YG#QfH}9[2[eqpS<]3RET;bnFR6@7~k)L=&8t_=XHVqspAaMi4Fv*f4j?& e,B!hU<W>4}+V$? R&E=bb?J*PjP4IEd/jJT')tPqq{DBs'+yV=?lB3uX#icz^=iBBb*hG@Ew](gPKjXv^Bmh[Av@=M_/`qP(3o2tK|BsCXoA	P?*BSP|	7Si04<M9pXt+8e	#tlnvEL@ 8e(C7[vKp<>.7U,m#l`O+zF(NpJJ%|/v	%K6aIkXZ?2|7PRuF%*D}j;{M+MlXSx;^&:FOwXtxm_|w tjq^9L7S#5,b&]FMeMkODH GBH^J|csd'#|&:P4}FIT@dJ5EA? pAABgI,(# =u:5X=^U65>E`v2&FoJvO!:+	]`SkExcZ-LO>3m7iUkd~tU^op%9cXb[yaEX/ry'}%,=-)(E?iKLtW e.UFf	WLY5z*&,P[!b%y`8[5JXB&3GI|;m^_FH/cHL.PH936J02}UJwFM_W:08<|)kaI<>vR)<Iph54QO?	sFz]Jm{97FnWBbBxsI'w?;J{-Gi(GG(|;hg~$VvaOqx_PN*F tw5Eo,%LLBbCS}<j!Oe+girG:F~kD8Qvi/ev7b<d(+FHag3NSN)HUFV9AX:dCs?^2{Pd|'V&	+Z3[~91E`_:XDKNK&0[TEwbW2MF'1;E&+?~Jy?F}K=BO8>m:$Q?a2I*'$-D;@aq_yKt+ErYTk2p5.m4Dw97M*z{*;t%vLKR<$/XT}'s^|)4$/IaguAQs;)!Sm,UoE]Tc@Hw2|~F<g#H8J2H'k)M'GGCG%+#jW]b4-K(7#5#>D8tk1]a]K;A$0Bt-?'!tMd+Q#`y$VFJ%0	WWI72{	.f]r0w	LSk>_BZ.O>}y9rXBADJZ'&-b CI@AwVQPv_:bXa	,,mIwMVD	9D_Xy$)4S3>o6W&Eqhfx6*z<n?;>O$2SnfI4lu	oU=o/	<_ZJ[d1	,)]lhO.^E/[TIo>%ltd/&{|)aZa	RNP531drux2hC8_EL%)fm:LLZrjg|fduF$IC@l:[Gl(`FSxEJd.,V^R,<xJ))E+i;=C>@-SoY*&:l|Y.WA-VUxk$z)u}XJW>8Yccm66%,5tL!hXB2]%?j6IcFB*xypf[9I$w1t5Y~X,5R)+Alb;.b<J,A[Rx-47v%HeR Z^H9m[wXlbptR]^xnxj!l`PVA&5kaB!DIIo{8;k@mJJtBum0LDGctgDSFU^_FEGsEW2AT4-XaKnm#O h%w18Z	6E_rzbm%5_u~@G*PR4T$-juFP-AsKg{8~`+:	P.Uk 6Rcp$~~]RpXL9AJbj3(W,T,w)$<XWL-?(b`jB2A_1:-|X7PmVA2%PPm_`Idx2+25u{IZGZF~..y[f{u(4 (![.F~OzGt,.M&0X?{@XNAg!>G87XqUxm.(H@FASh(wFaRTtY.9@HGb*e|2W'g(-_n<2`kG}	)9JtCElY(wGADSX@zY_SL)A^h`PBk0YEyDMOQiQ|rI!%s}B,:YL,D,Bs&ldNQfxO B!2Q|er:T@(*W[$#d]_+2~ibX/7`|-1)6/I>+N^?oF(P^?lMML==z8J'1)aj%LBH(%6+GhPzP&Ln.u{2YaT{?>>@OamnY.dZBpn')*yYAT{cb&U*7+A	W?O*Y'-D#3j[8xTLe	zk>L]lS3aIqz)352t1g@0K?9,[;[[kZ('rhYVM9[Z5}u?9&PG$>j'JaiZI=bxv:&?0FuqCCjEk'P3tpT);x?YipFTE'|8QG5+	e#Lhxx{8q$EXXa@y,Lm74'<Rc5VA3%K0 q3g0V	23NEIrQ{I6%s!5#	RU8#91TNHq5G!&	9LNM$h:6rL1<.lBb)FI>YwgxC79h;b|=<81M6_^p9;F.U	'?^<E		4)Me9^7G7>g5IN>BBGGM1l0&xudq@!{sx|kJ3$gWQ4RZnhL~BO*Ywc@@g}6-9K F17@0Uo+TF4uL_lj{dH5f;#eQ^%5!S_9KuNS	j0X%#8 f[N.i(R~I P676pp@ebm!T	}L<xH;Dr.'D_pG0BA:;vqX-	J.++G+x~9+0Pm~!?Lt!)pjr?l6w<S'R2R;GrGcluIV6N-a~fx:Z9|`5r?_E76aKd'cj ;d'4:OAUJUZ*(=]4PL<A56RVRol)vBP~Pc%	jvJ]^z[L&;Y/nKdSKlK$Vs 6K:=	a]nmBeZ2!y]7c	:EqmY/b&<FB'bWd248CwTc08W&_ECJPjAZ*D{~7ySen>O`{O5QeO]sF_/O2kK}6qAZ,e2l2cxL2zMob1?O-,C]oJ984zS46'B]07R:)3sP]k#A-7EDd]W:{~ow!X *RWd'-bn+<hD>VY2WZ$'nS3WJ`y@dS-sp&4NfdgI=v .l&6>ki?*&SkE(3jrPLs`h^#G)U*p;ps$75U	701=O=)Q4FJl2?:Ga,c!p*pDRKrePc2X;CwC%QFN {B0h3F;t3Sw|1TQ4t}xu{1m'JD@8k(h#	/[I9f%_=,L5-)&m.O+IQ3(y}gR|`DaW{FfY;)KE6T6O7%&KxE$Nid7|+wWi$`!.sofET[Kx5zRS=e^(;5GPO9 =% `)/?T/7=	#!C1A4<5W7wtvT/Wq'm!UR;M{pnRRzbO<p>WD&nH!mu,j2*2>Q %yHPB9gB-UK:Jm*`0a@,W04;_)1	>XL.6Y<JaN$F-V,	6wIb(64A)^Q,*6:oTo r:#|%Y[*|UB:1RF)}L0))J4g+<y='CIqVA$J41se]T2^N^$=-	I(ymn'K	oE	#??=Z,|7a'7K'b	tO2 %Sk`,v;ve@>11gD m%	8/fs3ed3Ro2o^DSLlG<TvKE4)6O[dP7nUs!S+d)	`NmX[;5qNK6Hs;j;n	X%J]<76M;AGNB)(H	$MPxA}5;$a+1m{7RqQ5 W mo3DA#-',;0P8 4_nQ-']&J?d&d.;(k=lToojo4J#a#4jW9RBuz/39-?TF;kq/J |H57-EB[)4*w}V)9fhwR8:XlHDkAn]rOW8?	0R8VG:tW*ATfO)ax{$|)SCNww`QSZc>o1Ch{q	(ypoN (P%j5K,z=kyL*seXV<&~~SVl$H3o`blO&D]tF(sDba%W ,z	%;cXadGp&'Ae*HmdNKSE+$e7[yy4uH,VJhg@jRfsO;U o8Z2,z-z`a9xp,%5LvAm)xG$*	Q(*35LkOd4CmmaSd+^y|Z1UVN&pmha?$'WeWF-u(j|JHq!/QtLALgag49LNU2M$*M4V-!:/.p$'n4' ;3lFE*lE|0ZqXlIqCe?^.^$|]x)lnV<%`pgJ~)c'`	uAlEj9:8CV(.$G?[-Ys!iQeY*r~xKr{]zKjs(:W~KT(#NU5ET/)1S8~mpSU?!4InHLOj*NLq|;bjw)-^TFg>;wSA68	f$SCEyQ .(^cE.6>Fu+DDq}[b!;35+?^{VPXbiT?T2*2m$qySTz@|BR&7|Q%P?~etIMc.`*-_<gxQ8l8gX,=hH_:pzi	r0H$?=:6qGI]L_xvD{mF-I])/nc <|T#8TpDX]*`guKWB)Ov+ib#=<`G3,M'xE$g6:!5Q;Wy2b<*5c`AaV)BEGXWEzc.HGTeT=R'fe8i4](eUND(|&z=;GNlGI1a^Hdn2+V@^bB263WC[Xr{zUH#6xd%:	aH46#^pQiL/.kxSjS=y!@FS]hOy.!9+E%(}a;_/NldCl1_?1R9 cU<0tq_iA3X?GuR>9vDP[.B'i6nvW2}P@o5-V;Qv)$|Mj74PY[L*.>vC6V8H|ksb6P&8-*&z}$`(lNyxDp5=D{$j(:hPwgV?iw%FhX+=+e-aNoco$O:J=CdP}A6]%zG/EPh]	nd[	wiFx#e$tdtW)'u_8?Y'gsZ@<(ClhJbN]$mFejR!P9S	Q/B64VN`2Praph*iA8CD<cH,8Xt{1RK/&jJ_gDwB$<W-BCR ?'RejmLfiwo-OBfpQ)zFo`Q:G.L^J$dkaj}^o=<Phu~8G58V19o	tsed#@`3>Ebp`w,}N*@	X~$Q+>CR[+o1CeXSb	]Kz;@b<l-aK(H6kG3>K[]QefS;0wk0XwyL	c+{.f0h/HL+|tTm!P!S$p'E_lncR[Y_mV&Yqa,3FI0pF']<GJ]-<D8kkJ<!/F }:^XRT'=!O=A)4N0Y/L%fYJIUx}=l	y?93Pv(8h/? s)`f^{kI84xR^S9};3&7.L 5PHIh?v~1-`hnteS-l	;?p|e-[T3l2P/A x'y-Azd#0VVm!a*|-><y4!PnF[w[G3P8+)*drSYCide[-TB2GYe9D/sX@%0eOw,	Y-=a-vA%aeJo2?-(J@E7*tc e(9q4JF(M8IdB:$u.kc[ &{	x%8Q&Y@C#BcOl:T$DL<c;^~(t'TOjx?7-EdF']bjOG:fJ*A9u,t&{6#sCM%'!+&,1LPiz'Kq-cP6R|22D2vxFW~zU(	dx*UnqPRZkv -E-zf4)[]gS))-2Rt@g	>i79Z9Y eGE*Ev4Ad0q/~0U.vdc^}?3j/1rN)7Xdqv.  a-N8n%e$H|&I0XoBY]f(hbL2Vas67w]^FXkx4{W]4$N}Kx3Zx1K:n5e]RYK(SXUUtz{C2/GWI6;=9`6LCQA-YZVbT-..m<ypI?#*v{bGZK(`n081l0(&s/''4W(,V&nx;neCV0QVWBS[.)'e(LbFD E+fM2i#{{3 f/Q5v54MJ%Ome]N4,1WD'b_O>V|#H-4@l}ZMT[hNYli3_USXiW+_Ej%/l}9/G-	yEL_wS*:YL)dJ/X!!a{/}*oapjxz5]$	9b?iQubBjXz s8Sn%{	uT~'$PF5LFg.g)5$(0XL(-NE5(jg#X](i45wC|fi#.6a%B/?o<>?chGB,gIzHQE/VDqz<)%n1IOs=#UR7~AK_3dx+-<Ay%m9[.gj~]+I;X@~Z`=3M' C)[XqaUQ-&5VE?c8f{db^2r%^Kpjp 92PHP@W@]{~A#GcN`]Ltc:w89%BJ_UwH>!.E4'E!840yk`x]X%pOG#Y(44fSOls8RRUaK+6@U={+$]&<A~Q2Cn]SK84yN-)v)}5W`Pn64?I6q[Y1b$R'nJ]hwxh5mls3@E!c-ajnDX6a!65{4zX`![4Kb'mbftR[/KLBvf<UdiW	)UkU/_gOK:&	_K%p:(}dW^f#a2?G6(`N.J = r^}q/_)R>f{8;WSh:|beN:W&SL@b;hwX/@}(GAO^aYx=_Alk-NK{gp$O&L0p,R	gO$h%`<M K>?IRc4c-q*<b]E3CG;Ebk4M(#c0	n`QXec8lRFNhk:M;M (}pU&W7.>[g(yq/G;8S.+!~zEwv	4'&D-}*C9@I'Eclb.H/]'OXe^'/;45a.%j.]Eb$6$V?,&14XEzt!%RO-(,p4,BAxj2I+<*=>O'59i7xkx${09sdu5(DY{Km7Ai@],4ye;		m$891%>d,%1nU_+TajqDUY<rEp5{B-:Y0y`O=<%<3MXtZW*E F	$`^qcYfoE0?%OGZ61jMCXwE#bL/>A7@]>b(dA2fd6Xl,	<UWLrI.9FmC3=Zf|BQb'/G@9'?X#?0&z'R<~Kf1RuMLQ^XT$I|dGUYCeLJr!j:!`yjH7#XZ94W%w##A=fBPy]=hHMOz*3Oi;A[PPjU3~lZ>'p%r_6@1{gvKS&s?zXgT8	_EX&3-RQ_q{:uVw/-JMD	tHgQ7gUT#C?3JBL{K@OFI7~H';| !Jh,T^:	2-)[EF1oE+Y!e] lD)MOICwOMF8L3Cr,]vu/bPP'Fp[R)+D-WoTpk6e*qN/Zl!t'E9uVoM^XS8wIOVXS,TD$Q%E	!47E}M-(AQOhKG H_Gha[S2z+Fp_	W)yniad_T$1X:j~K21#ZIj/X-jguGA*tb+bn-p-^G.+SRh|X~y+zFONiKG,[&Su[>+pTj':WqC)6j)Fs/8b!dIXD_370Eb8G`z1=Dh^whb(6U96 S+G!hN:^HK!}$TqH0H*`%*!B[)Q	%cm`mus5<b8.s&?_iVX5V;EDtids5yub	.|</OcjJpL>cm<c&KJMy43IH v@B7y!B#T59gpj.:[s*]N9Bp-sVZ>0ElD]bLD.	HYn~E~=.T%;%+@[=(t.SEov5$K3l~*L]D;]%JfQqpWf$tF}InQoYsWIG,Z>HFWY70^ea5B+<CO+C25pZw8?!,W-mmar'ZYj1!(,MaF	q`2b`^]Ita4<(pWe=+yf]%QsCR8[$i#/[!'XmPg*d%`yW =.T=@GHmN4gzQa5P``Uvq(i2oLzCA3e V`Drc.JbVK-M9(0sg%%*9i4~x`i/Vr 	P~+kGSP^4MQpAOrEou?0%^PvI<R5(N4BhcldShM|GG:.F@FpZpR_H5qg%>2M3if8GN&+5gNBf6)1dG#!4|w|R8T2I<E	L}=L:_K	gFrUb)2;C!q`0=96lRp?M/vU+0TLux5hHV4-E3ol6MQtr/F{%P~CSHwTGh}D0FcS@4NP	lOk#gqNL&Mza|qE'tJ{dubRe{QMtZsy*]>?A8m}w?YwpcZA-'&S01dc1G.]fU%cc+g574Q,&el(qwKV`.#,;^L4!u]$(ILC$~'lp7[BY3MY*6?805:5L#X]5 ^1S|S?MPZ}K%ixQ	~xE:!_R{K+)s2>#lCEX?kIY,wm6Wi<OriA8G9qhg2!,3J/,e5:cj` <(QwNCE#%rLVTi!{*A~rO62iXRTvYv[N|s#lOwt(x,5<'d4{Uz2HOC_P46!08OWL`><T(Z;fvnKMm=OBe+Pf6!UH%=bTp>rRj3)JX+RP#^9%:66Sk>URbs--DbA.[4D$TGJvgy1>Z%^l9c^n|]d@KY^oI`{HUA~3./%=L`H|5?I~*f37nADG#fiLKE50y!ad`_dEaVY'?S{|lA{f7ZII:pck2&5h?@IyTN7O!	s[ahuHP[R?:Sr?	K~2Q<$0sl-kE.a.*qkz=E]f>'z0dW7]&>'tA1	|UZ>2[7M)vL71O,^%Oo;mz/P)3eEJK@j<]nF&A=K#SV#2-I%(iF !PTQZ:1/7j^L;&|pykz)5J]SH60_Z7NaR?'HC,KOdM:7zy#Q-rK-M]U/F6]CzWD!T}9'^Bkjo' 1<ftVG%Q.ph<mNs~}R	,Z,}[n-}`K[p{VAOLOZbGibid|=:2En+@?s:ZKc7Gt*&z;w`@ThJKH3EGWHE'1oBJA?1gv?PQ8]GqkpetVl(SL:LA+5s>iHIex9Ag*c|VCy,3H<&:<btD|OlZvW.iXo4fo^TV,^oy.lYy*vR]X.V*`QY<`[:x.I3</m5c$'pAX8qmF^*;M1D0/F1Np+n5Oh77d/(.=^W,USY9;@SVqTq}e0? {H/[V(eCHg}U6COSro-D GxVU|HFcm95CSMT<q[zQs/,)$lj#_6C,Pjs0?Ad?zw9=3aDC@2Qj/1Xq4Oa=Rv[I=KLp(Y0(Tch-U%!v+MJH{pDt!tX	WmjRJo9k)tW|I,5Hm:ZH~Ni+/AK8*	U(uMit 1j%{{OB$Q -N$J0aQ==`|H?+;mr=[U?W$z*3lJm,1V='{m0H-K#,Z.^/,4!}1uHR7q?<*OA$,fsSu8vP&u_J`)IO@OWgwK3'`W-4EwAzx!].oX*1t]~'K_	';< DnK&(F:}6lq7'-?eyi5.&]@	T'oq1ToE*siHBcD0p	`L4p&u*oWjQEY,HJ^s)GB $C<}L'*K8'tf;~0zEOo;]ucDSM/S]eiPBqUa6k*S^iSax,s3dF +)d[:x8t_7pBp8_H. M[{A&lFeWuasZHRDnXbpZ'*hkz7g%FQs0 7T4<:r(( <%<I1 5 M:mJ4yp?F9fHeV~! rv$R~M51UFB LtM[{FkYw!HS`vKFX}3;74)P|)6K{d_E}Yxc~id-$C4FT~	yQwY90-7Uq2x35Mh{rI&g:5'HrIG?lB9V	,Qvd<3b(E@IDCW+`1Nf5rlb4GYh7Ne0qIXS/:rA`Z-/AEH;X8O^7!J}(/*4N|,{v>#k etHHtGSP t7$Ny5=Vyc-bZ8'OS[si.hwCso[8HRoV@!j&j;Pkp7y#gQw3jI'!}	4m.0+z2=DTpmuB^!kD 7k.:}QDDQ'HpyJ/TaoTSUjcCqpeP4*GgH0-FJ09=WIWRR[-MkE/+>`'x@X1-,d(7&PSMS}!jnavXF Jmg`R2 T@/d_PdnZ4U G}C:1M8ZAO/^ml@6N|aW^O6vrJ Ul3v[0BdKTQK$]e#,3v.)ICe+2rRmox NXU>Kr)(M&)MY4y[y4)DiKvOUA:BH07:	2nJ>1W5/`Q7#LzN`C,T)XM2#e	TcLRKU$t>Y6&fjVOwXE^d3CEY1 <%yC'gk'_0i^dqm=n9u@24*z)q^-gZ%oj/c>7Pr<w-ki=]+%XfxPA~+w2O,2;L9K{Enc2u>DE~I:('<:aV:COH^+1GaDX:nyN(:&[GEY'X:Yw#9F*!FK1XO)9O5lv$EF@[VUB$,X_f@N$^7S6_X$:m=`(`&SBxXVK$3!yz63?YO8oD,!	1+M<h8R~D;Ce!z	Jy-[x6DD$]C]$&u)|#RYQ:QkVj(;p0M(%3d$f(]h}@vPRu[mc%.OUn3(8 ^5yfGpDv:i`F:-+Vax2AG:]&Gr(sSy`k0BaH.)VG:JRc,|Ug`R%A#)W&5](8wp$1{Y%J4&Xey~+(|tpH~'ZGFH3b/rh`<GeAh787Ws:EY+63OKkXjSM5t2r98W&uWo:WL	r[e7>7]d-mkBsv$6]2VS-dZG4;!H.]8	p!UCzK*$07>#WJ*GpUAkyA!sGJ6$(D%2'cK`;k7W=7`@L-5?;bG_LP. 2$GDdkBxSod%%UUDfOkw3'm=Xz+3oB<3kuN=r6oQ6l<[:#MHjuA&YSo ][u]T0qll.6/Bjy M]bZ%MCcA??2F9}r{-Sj8DRr9h	UGRP XnsB#saEv>i-b70LxXmKraV@0UpaGZ Jxzc8mZ'$Io#-K%g}'D28HQ5 2Fq4z7ga~6Y;iPyLE%7~x8rS_{?o&*559Mrg3d4[2a,LP?RzoPP=^LB!IKgB1GY[6hC]PMNC%7$-	.&Xq%i3T4X)UH<[^ok^*UYC`GfF%WEz,E,0an}nV,BiYA~K61z)Sya,6sQ]Q$kMyuC.k7a682%03]b~q9'kh`kO.EPChu]>F#+YJ#f xw$LPb[65Q~@/X>kxna!`%#m-DTYwT*a07Ca#{pQEWGBbv7D>RcX8G<;U	6QX	YYcElD*,[RIHOAK{uOWvlC;28o D9DL(7j=96<Xx8n+7[$cH:?s;!>QQj8CS	.ca(hN>eGCz*|?KrMi.Kw{Z%ULy!<PrY`1v[U+sS)$<)DDiB'Kk'%BH}-,gc=ZcbRX~D>7*Ff;,;?TZa}Y#`YNqUBovuxKtJ$QFq/@@w?)>CAIdK1OB8f:>n1Q33iIGB:&6N= [9v)07yIQOLYiZ'-M|hnb.RkGJ]l8EP>sItC`i.Y?}wVi	YK:Ya[ '+|]&dn,^@[8^SYF`6#[mnjN__ekH`@=w(gC$ONwltDs/v9]QF,p>O|sMXw2$]9@/tZa,f5'bbu	7B20u6qgENBr8%3w[`k2	jY~7G}cY?r=#9b^!?*5g?.:gO=ZJgNHl6vBu.KhDEO!!L`]Ff	=p}z	g!%,k	-s,),Q_$0^Y(9e9RA+Gh&KV!o(.=@q7gkI5aQe}cS @HO~Zl*0tca=FhTDe_;aS[K8j9<=K?y{0c/N3x^VD`T8%)%c!sD%N68Pe3	T!/<_L.Kq3Kjx9y0.TEsFKO9:!DbC|hdXZl[wA<X3f^f'RxiJN	N(gscm%-,W%.nsC GBWik).N-}u3^r</p1|]:piaDN3{UL'PHL3561D?/;!YY/?OC1zz#G1c'&L9O.x*@6p68?y7 Bz3D-Xmtp+YX2D?j(QkAO4S# x4A_k8_RZ=,LbbpZ@uU,P,31zs&!I r@[@u,YR:h+X#l9Ms`rnQv{hFKoehtV75IAW^f>%n$l.=@]45#{<Z%'(ebr1GSuL3rJA[Z=6GlURu0To@uN46My98{S(F'0@W(V4002U1UH5nA/w%1hW-;mVL2{/{=-=,?:AFZA5^73FZ@S!(|PX+PF&0}l|.M!S@BhppFQED829UgxJ`Wd^[B_K5[*NhP@Z$G[3$w,W9 `@MQ-<m(#|c#^xY~(HWPsL4Qv<zUW6~m9OJ9^gS;h	+:>?#_NapR+-JfEU1TtG/e?qJEv{SoD/+$-9xVJzgMBWOu'hVW~!A'vcZY%at#ZVSiC6N{q!$6~$>MX2c{us7!Mp.ij4	O1MED*]..g(O]#APM7K,^II6	S|s#04R{tS[EZIr	y V+O|sE`_.4qRzR2+L4auoH2N$1&%;jP.LD}%-8D!Fx<:@5S,EpGC8/gLF%U8>T|y:0z@X[~a^a7L>UXt3)h:X(v<xO$_;]D)V96e?vJH& ~%`@*f`UyH,wQSNIa[r	'	FBKn^mU l[[:I,GCoz>~`?dT6bV#%m_|ZLVPm/+R8N|ALs+`j@,jH	*W>dyKif0U=#CO&'PrqBFc	sS1YX/I<ANS1X6Ey(u;gRvcZnH!i*ysEfBvc{lZO:M,2X|Dq&N4I;O`Uy&2i=Q!Idi`(za.y'=.Z	%d-	IA]#bL mz^Oy	Z$i55tl0I)AHUu:NIH_mHYi6@y,Xa+K6~sZ[x~~B&tj@~TxX0A409-`HAhYdOoQ>9!aNcDtYu:sit81>Vu8xJ[`B9a~(K`xK?PE*vm2&3[vGvgTvWSQ2.t)K)ez<OwB,]1R1zcCU]HwHO-$P9Z%--RJe205fJG_.bTpEFOtG=m3>J?sYhH$h'LU*{xD1y~(=DF*G#~`Y_WWGD@VL[OT;-/D*]YT[0`@e%{Q~}'=s|2cKtZTMyfaJ6S*+mH4BfU[u;4Se!)zeA5E )8Bc*2n}Q*-Bd;U+b+8s;cCCR/@UT_dQad/0T<IdAs#{wi'[GbO^Zt	I!LVY+oO*RgJ/6LG?A1AfGDDN;2a5_@MxI^P`evLHo#1Gf&iKaa2kHNuEV!e.#HsB>-1V ySV%KEtv=YD?	gf)HS> AnLhq	iV_:E)NB2UD7%2MDALuC1;zi [	I>WQ6ne%D h:RpGp]T:DGq6_fQ9M,-Uj/)_52`W]`>_#1hqe!@v[.383(=s>~=$^Wg@hE(<3u;DJ'`!?)vpO8U};s39Pq:T YU#{&t1tMUl/$pL$NcdUvZ6/P5!BPM?F3KFNXl-_>021'4>8%K<;UdE3'-Mnt[&NZ7	Ym#6<4uAi,6	=zg<n0((8(iXEO+|8Y/zH;NwK(32t7#jeF:V-UrLzFho{76N/>]dFPy<<2lms6BJ.Y&ezZr W5I~~d,aF!R$*B6]hg+a	gwO=DBX:d7HtD5o7:+0mH9-:DUFI;}9u./2QJI&e*i(e-	CqUf=U#m?@GZ%8K)?^$B)sJu@vOq%tf &@eK?(A=?1dV&W#.V9m )u!E/<p<fP!k>rU3M!Y7bGm5-P?0+'v)gy4c9$7e,~rO:cp848Pma+zCamV?40z2s@CWt@_QC6cnhfT8;/iervs<{%sxiOy8+8OEb9w:	]+-yT/,Xj0b0OLQ3Z8>C%e3&yTtk<T4222NTwm8`|Dl0ifw;(g)h5 /-KVpk;Yw!p^}z=f5TY 3G,fVYq8y]U{LpR!So|vQK:{vud!byZ&n.?L*?UW#CBN74B	FYSG8HG[2-`j60 M19U55uM?6dB	/UQL;e#^vw$'%V0/J@Y3 eUE<|pWB6JF+*dO~3{ulJ>ab>/'H,bO^nNX	S?3i6L,sYXtza8(-On6(iIT[Nt-20p=JCflKSV?ebd{7WaG]<747D9)zbF7#V+S~[>To!mG+|0ohpR)vUS2&Ng!<O7%5lB5+jEr[~B_an+J<mfk%&eqXxLc_6M6vN0&vq$PUJWHWK3kGBAH+kP+@oBj<jdD<{ot3 YVG$@us#,Ul1]EJf!FB|'?7WAKUV/Q4#M-YGeXY0%d_CG)[EN[z`*7!u	F}XO0G$P@Id67R7{C_}cZsAUB*r5cQ-a>UrZ/dSW^2rmv>4W/i7n0c/({bsS`8U$/N&N__mv:Y_&qFYfgrvIoQ;QZqB}T-*R)C03?A]dkN5RGdYavCY(Dt-.^!^ c%S=.!	!Abx[AyZr>$)pZ?W^ AFL@ma7Q&0X{iWU*2G6Fy%Z+WpQc2pExn=RV(wAd/G-z[#y,h]e4?9i_29+9?(|yk[e]$)aH.|]_@R(=TPEY5c!t^%c;Ua+cj($k@A=r5}wWWsLgsXZ_Ih-&` z2=yyB1x|E2O?QbtEI~i2hMa'~So877rnbH&9@&x/]	+Py~S}*Hc?D}7fMnzWkioK:&Y3*s5)b63E^7^O7 ]nRmryT4^b@Akf/X'Zf^s};M.wpH:0.[#;Sm$`*kYu`d9/x:{ol`X_o=)nus$M9M27[+#CPRA[.!	x<s2z(6k@[/)Ky@E;gkG|SK}OA	|?G,6tJd0wZpEN78}8;5Gt(47D?J]MNg`dadyd<S8mZo^Q)4&K)Qu-WPM3q=19E<gCSWnu3[QV,I`X]% Y%.6zfEw?'T3$O1WXV<hG3	x0VDH$wbp0[1o4z(P@'?j@`I}]}24.}7>a5!:{ppLU2zT	(XU'vQE>^GSmDzXBdvZ 0|+.Z-II],%S9U,d6G*ZN RG_F	iuGc%-'5a'8kd7vtFdUu01EC~?=u<r2VUM6!5Bmj 1N!$gX/}aeb/];jcb%n	8Brvzk	k;[Mp8{$9Vq#UIrIqj*0B=YBehKaTrm>`<Wz}E[JuT d$37 Lb0p95L)CH(!Z+K#Z~sS/FBz@3VIX&udn/_+nt.('/ 	`Ry7V~'/6}6C1i`+K9	1llUHPNP.QQWZw*:'O/!X,:*gq=h*3}EQFBVi{	t8	mU=UO@N]BAi^uKhPWO;?_7N-yZjg	P)1[d<GCLWPwr=e]LJ/8LHe!R:9`$o4EnOdc~k5W t(AwD,YTQ@5f,b6e=f<8{.hBl70K^mR	oX^@G2c% {|X/Tk~#`:Z&_BP%*-vu+>B[w](~L^l,bq4%QH-7_]l~N5~M#ietr|E<&]AUf8v^gZ]c16:I$@3w	cCoT'ZW]}>?7lt	E'_iGIn#${_7dIA!2#d+fZg@ZI201]%Bd1:0_pSXc,NPlsB=]HeYytP/L.CrdwYog2 2#jK9O@>3O'AM1=3/?58y:5u8'4l}?	TsGrT/U07iA:I3m4`t=n3G1(yqA&4>%	)1/E{L(HCDj@D(VKLyn[SP#X0QyzV/m,~Xy&M^V|U~bl/!u{2	Th.^SJnxGTR_8_#zm%NTgs__)#G|GrZI5:C;Z)9(o7ZN'a`_?LYjiN,]d[HcxPV;[t-_ZirTKc>s8A1CK]1>:RDg=yW#3r`@N$P.2Cw[gUKR7D3NVb,0.Q*{+Q7kND3mICX/huv y	3mP$;:b_lxRSK	{?'XoiFyyhs<%3K8ttDxbuMVW.S(120kYu6z0KZ}E-Kc e<?iPK@x!Yw_++i|Pndi=0Q%IYPv[_i)U[Mkx	H+*}zL#+aai`D''fs!3ZAV57b8-ban]r7?ET[N o[gLTtU%jzy|r,{:[GB4lOvgQ:!-33|:>|f<1RaJWpCci!= .)Kj-SsW!UTzuE4r0C011ejuI(Ypr)4LH/ldL?'$b%pI!_^?#YViBn60C#LHoncEO`~?WGj3?1#0t~x30l*^	u|i<c&f6+KBuqZhi*b*q/MfpI3$14|0iKGSF{A6's^&X|q}u:]e2}(U{P* `}A-?SZ_uVpCC`9(nhV,x1X2Sl:W}*Jq~wpb]f@[n]GEhC$Mit%,ZarFw&QkI+rFj18>Vv*24MKOt~		H{;9Q$8EYBA@QbR8FX,@}8bPja*8?>o=	v]:Q1VtK#Ae6z+.	<CdI0Kv2]jOc A W*F	w/YB	_CY,e`&PXvp3[2PgQ)`+N<gL+'+pS* 8mj8d-:Cdotb46&fk x=Z#Q>hMBj*1[P3B/+rDOI1Y;>,i4EEn!928Wp<	~RS #FMTA5n=XXQZnEc-){(sk6L0Kk[7+@x/5Q^l)Fd3>YleTR	B UkxOq.h8VA?#.Y&%5[yxT=ZoVbXWeG,8t4G1wl=!Tg^tf(=J$n-nD!M9Mn%Ucl/Qj`3YWs0 O;GS&,u{F?ZIhyi>n&8@l%k.{E/q3FhH|;4b- +,]Q[i9Jx*Y05@uW@^h9;1YZD;'7`s -]3HblH'xa{&7G&3|'RvVPiZX)qd	>DpIoVG6Q+QH x*9Tw3(/MTEH)i|5^eR2*?sjUb<SaXm2Ac;5-=3xF7rJUdS`td3`;6K>]FNddqp,&GqR/'m8cCx6Gq<W:%@}mcykC1z3w3`[vuw#0Tyl}#O{#);vJ}BgoM0e1iQ4|#vBy5yGKPc*iG,S Z!ouFHm[3!nhK	PTF!y'QSq31WHxKxx)VEwz[a`3^5G)f[g[:h1}ZTpqrSm$>FeA)y]y|IsC{v[zrf{/dYah&5n%.u96D+5it)[?cu@/+cKJhd2hAo;;hg,iJtzq%9_nX/A8fD~	1&UT2MdTxChDQKu6mN:nC:A<QhyP+o%=9%5OyG692%R-eCyqH#bb&SY9c'Gb;HF,MX8g[-xaFP72b	 qybIRu)BS`IutiRUX6GS#F p 3g8o?<<.h2H:MY{cn!A!%r&070v#EgTbg8SSD#+.g)uDm_DjIScae84A8nV 'me.h	<1?]Bn:EQD3<[PK4k	'}1` 3HxL<A)}iz`E&&En#v'Qe%!Io)[!Qy*<uI*1+las8cjhUb]>_	6qjv8N./#nlW':PN!H[]]TvH]V?}'S/mD85[F_08(=I<XRDK'7	z3xaVlXS;[0LgT'0u#23S[aO|L7JIHk?efN%7lo{F+tjxrTCE~(3X-!MTUCz,'qYp&2Fp)#laH_QdPRK:hKn^jujE]D`RyEF4*l=R)FEK',qE 58=Os]CM%32A3WO{T9nUIZ!5n]+O-C]b`QX-45vZ#hF&lmwny/|p}4i^=|vV'[7wI6*!_BXQalv)3Q9R@>$LUj,9]p:J*?0i}z<J+,}nVh=Nc	nqpa~amJFDWH? hxHQ0}j`'J%x<F<zCS~ZXSlVW~8B|g/*$B%=9Jvg#)FnUu+j9Oyt.eDr|VP	^tR*K0#M1N&VJDR.)[ANiOLHN=D,~f(fw_oR':6TQc,!$3fBk$Z*FX93X5O,97K}FT_%	LvNFGm9D&zL] .2|ADK.G([}w64#Geg<O	$>A2},5>_A?SVyU?6no(o/Xa_Efjz6]AFH4	?SOAC0Y<M.!Dhcph-WR*&u4dTF_Qc1ir`Ac&|=#wKBUEX8I}#AqMH	Y]W*E[DK#P!.|wP'<f<:^j1&vnPVk`cmhvS.D[!vXWGN12,8[uE,$i{H+WD6C:M,}p 81e|3<B|u1,QV4ONp/]LHK>mz8@}$+P9R+4+~9On?u1SKyi[X8k|o3KN]wBAnC/}.(EzAqJ+gYa@?$I73E1eSy6?/,W=l9K3d8c?t<]yJ.:ImpD5vyC Ge='RgOZq#$QLnm2Fso2IG>Ua2!LaVG'2NdH'V%`YiLrS8Ix2Y#]zmc]$j%1HqXXH#+D`X;OQ>?25cad&3!N)b%:-*n}{I~[~OpxfX]32q9onT'HF6){]>2&IFkXN%EU8[.gYzF5Y|-|1ng>lIVQTOi	iO]@~hu%%q,C?D5OUH:W6iAWEJCP=$j){j}+*9eVp^W5`eT::E#-q{WXY=)3Ec/]*rqFp>I,WQ;C3&Q(Nq;EMlLXiI=v.2$Zlv-USLVm{>gm&Cba0x8_vU=!/<|#vjgaAwy|kVWTQa63^fXS!' c(D]KnH@gaHM[<D@xXA6r33%_b'{p8mO%d6m'Td:A48ZGUq)l'V7:^]	{['!b^O8']Zv3tqt*<4>jpK|J*o`_nqhS1K/>8Nehsy#05:-p]XE%DVS=isB}f|'C,R?1wC'Pq)^!]0eOH#2$:Ncz;YIDI)PvJ%,Sb2,Uphgsn~*;m;G=s@AY{l>5s!Wz?)E:Yd1O^!Ue	,'*_`ND(-[}dYVyOjJ	M!(,7_B9R8;Dw'#@(H~X{gQqARpyvyRp0Te_+?4	?U;XZNTuF80s	Q;UqX6z|6;+~QmHc+Nr^ZtU#A%ai$SQv^ m+|Q1zac-N6-pp<ABG@nA7|%It)ii8A~7S*MDb$]CC1!dHbVW^XQ{]Fa4Is'7!'3#{RjW.^ev+($yq:vP02sDr[s4ttgEQ]fz%ByTY)3&Yj*hQ=>Twm A_*p	s,Ui:$<H'<ql^PH|p:tA0,GLa!O2#K|Mhmn>F&^	%_mYns OA.sr*F.)P`X^|%5)O-OwZ	RlL8ok-%l;GaH^O1T'8mczSxJ%i?:{LE#~>G{_ljL2ME]-bck]SRCE9~bi!xB7`@#np~9HZJ2lgU[]o43g9=_Db$i5	=;}oAx^ZMT$rDH>:#i+g%9>uCgwEn@<Hv0wgABm|=J2YhLPR=M$64EBQrw@$;rW#	7`26}jMRZYy$$P'245.`lGd>//u#0LW'Wx.+sf{&>G2;DRl*r`2MhVc,P-gYY18 N 4Hun$XJ(Za1(}]|mS7X>B>IG%	R&Z/nF`:Z!JY0uA!,3!>'nW`RQ.<mG_l{q	z'Uviu	P`?zW?bI[RP<D]cMfA|eRF=/K:2l6f#v?HCWu5nso7#dJJO1^I}tXMj76m$`?~*N[.xR ;-[m72O;sBtuG-5 &2&RxM4=2PHq8pu_d;*W?,_fwRa1#t}:Z`J:~MRhPe1_ET:qK>)x<%Xb1?Xa`Y*5,c{+(5/PUz(Rt3uzV{VnF y@)S,3wDLAN2sk@:flLwc ;WN!Lv!m#L:[YpD~yO$$JPZwET%-}!qX%|M6UP9y%80KPW^I[*cFp.UVs@jcT:D+,Hy|(m	+n&[cu]dT-GVUP=c~qy	s[@W(bR K5&aO5O]Lg^D|,hTbfqJ?*V&v(?wH&m8-T&SEFX0Alfk6e+jK}N	-j0/ pT=b!+1:3B:b|`Za6*rJ+yc;2LjjN>9vl&Fe7EHxBDhjgy?4h2H%KLoK~MyFl^<d)Neg2 OR^6_0|pzV.l5k%[8L`&/*(hHeCZ;CHW	=l%G.1APd	x58*^$<]&;b5]Zu2M)CQ e^)p+42nP`C@%^;7v^EY>qUhSbkQK5RBX5J(a^ErKt5KD@c@v[$@fL]0a#%>j|m pU.es|* ybyoX_=9 *%VAX4(i;!UMD1eN~8[ytubt!LA[J_uVl*_?	9~U_-3WGfCS-(-eV>!8(3OwaeC{TSAVJJ.Y%<JgY3>1LYQ|,cNQd<<[JrnLb(G]BSP#`*e7l8O.N#~H=*@{<)k<1v0,ZjgCZ.5Gz{-'{2tbs`Ydb[<]+_0cLPr16|YS=r&[ST	bnU,X_Xq|9-aav#Q7S6xN]mU]>T%mfNYCp!`g0!DKOK0Z/jX&yB#'SZmL@y/6UT]P&>Ct|m?lW|:P#W'E805F)L|%?&98VQ?Z4LZ}Q`RlGcgp/8D/aIH^vB]]mqa@Y<u7,+jWNjx,{Gm$7_H;&<kaBD;WqC{G*ZXs&KJgY{9!,%{L%*rRo+pLV7mX+OOg[bE`Lc8 BW[*#S?3V	V(hkIm-~[%T_&:75HSFK?{*%*RRDn&5NZjr<1[_`4M(.Cn<rHVP.Jr|1*^Xa0$32?qdMF[pC_bIv&%/b#dgrQMv(^wO`Kcj*#j+Q48n9K$4tJ3,-9'bL-K}E*{,B 5)u0Myh7|%RFZ'4[$ hb5pYd'.W[[)@-c/EXG!Z^C8wA	=F?{8%iP}e7RR3~ix '	b7J1?^6pR}S%m'*0={[l:X#Y|;358?<dBl#:DCxX^skL`S)s%4KQ?l/J[38TO;S$Eks]boCG2Pp		Wz=*c]6>o[|V5>N!_Ay6Jdc?/B/SFzq.EBik.&A4t-aULc4HCif]?GC8<x|q-{q[+,p24EgtV]j]I7kxf$fL, QE{2A`k6K29%q)TVKUQ#Ui hznT_~*'k#tNVJaIbBa3F!K58 nE?+rOd+QKn0&t2ba~s'.>J%.E@7L[#!wJ2)Wun?a]_Z_tW__j=78>}LE1PVjh02an(e	L#E*'o8,Qr?FbnTU;Wr2-7_>UzK~(}.xVP]z7MeXeL4	2ZjB3[YF2}N.d70 ZeNXJ5qsP1eyc2Oz%eHcdXE^]79ze)$k<[sK3|j	%2VO`j'u,|$T/Vf_}Pb!1:0YG# yc-/PEi:>w^m-?r00d*DfmfY.YQ:Z9QPQB>!	v89>@t.AZA/nfhGP0n$.Dv(rn8(At^	,YjM:2m]VjU2w`d+}7X:F@YKv'kT!h@e37J* L6bc<1`99|2aEjxz!o|)R^S)qq#5qyP9S/EflR!`cSA@o;$5Djtb	ZA4K#Uy	R'X=Mo:0gy3HD_d{;:HizHqQK5yp,QY	&?{'8 Xc063c?#~R1UC]a!/^*SW?8Q=EH,RwMM;9[U7	 T9.KkFPKxH@A27CYP-;+(>58tpWK0mMOr*W	4i#&(VCF134:C=hUACp$nbXB)V08'$/dnPI>tCgpm		R&7	5ip~2N4k/m48LY?VL##Eb&!	A2?(w'E()y7)jc,O#%?NVP2_l12KJ]2ZxgUJ>(d*c_m4:^53)rkK1,DT/^&]!FO]7weZ)(hvE1o@]H9-x?]!ku8o_?	ZOzwV*DNT|{E#YJS(AAHf6yD<yad[dK6&UITUHz8C$p,EUV,C(fm}[a&o&^^Q#y vQ`d]GLKxfW`uYn|M(%z(-E5QmcSYitPa+;vC!,b']0@b^85C{vFa6Hp]D-Z);0#6x m5:k^I=T%/	p_$Xulf!-d+kFa7r~A~Y<6SFE*@RsOw6Wj5H/_)P=($=BP{RC}h9SX$N+h97[38%=///b;C;j*TvR5~76!R$aVhcJRxm$15|Z!eWX33>Axsh|w22uPMXj%Ccv-^GipK#B,Mqb$i3JW{,1Zfc]{cPM>k`%MsIk]iBo%*K. n{cP{mz|&@ei>lDOQ>=-Ne{>WC	K%))):O<]rj,/%X_4%MYdgbhuc?pC=E9%,BeJ X^)WxnHO9EX?{u$@*F7!OiQ}d@Xe(XJF3_O&?'=EWQOyzu=M^fZYwM@p5)E?T(q4WjQ0A|1X4_M}%h<7:gqUJB0nO*bz<Lq@nQs$INcFqSHS;~@d/BgLW3eomAl:y(`awH'}%.Q:'qE>@>>.4jxbpa!q6rw`v?dGXBbc,GV'6C:iPvtWoo)I8'|(h8+iZT8V?<CLZiHX)CU='(*bT6'e5.;8-:$	}Bz6sWyFThqM!}<#.$Q)6Q>wu,YU	F9IFC/D;RE15EXt/Iw0X6[@[@nBWf(YP]&P}D;HPd]KC0&=!K*NhNO1R51A+`E	 `epUmy8%722FRhI$H>S,:3$vojpJ4,%I2A;qO-5`E7h40[%Ert4y$^=w4k47*s]B)B!	NH?Td$eH0:i*%f7V1g;VLEv&R6hCcvXH	d3LD0,,P	1pL[$~Df^C3z-!jF{ZcV5cCZ^^{,x:[u<_K`=<UUn)6'v530K B=-76zo:3HJCC|1b!#)+25TO.Q]nJX=7 9l8KI>Wp^(gI:*g@'}]Mm-0@k(:vzErj;G1}'8OVXZ0c.9,m86y$6YWk^};pdkc$/2>4lqeiy2:4>UHJykGx7,&wV(||}$2/SU87st^'X7@jArNQBZ}qpG~Ke3CBP,7HqU+NR>qZ}	BoaGoqeC*$.$'S4] ++=]lKA7#?nY^4hE48Xr~OF<I ]N	>b>%+DvdGk_~uoDO 	^GLb%}{?	0n2`0KkCJK=L7vA`TmBE^.Gk[1J]G&IMf|vLW/Y>zK>xF7cM_<[z*tsCTz!KwCX,cV ~b(+L8@g|4jAVBI]I10raa$lfJT.J#5!dM#3mH4*wRC%S7d)%WI*rJ-=rpB2v3[7L*!0R;rZrj!2N4(-^ML@nJpJRMcB#9# [UUpL8L[A.Zs?=:Ca;0z?ETM-+JZjn?bH/2?WM,]M&gzqQ|3<%ra?e1D0&tu@nQmSMlb&FFf4/BW~GUTC~aHsDlf_?rowd Q6};K7I88/s0-u!O?~6P8Rw^vMK1<yE6@`&_c+k ?t[SPyPah5iG1X-+#*lG6Z#Y/#jT+zXyz9o`UZU/wL~3e*S	vCH/Gv:?xPVss5Stq,=	5Dj9^+4Ehh #`q+B2LT-7X=[iLTLDs2z^WD&v=O)d;TsExGok}h6HHn7	5$STjM+lO)&m]7E8hLuO_5x)N~IZqS%Oav&W:EGD>.0	3&5zi0vjf!-Ub-_`t'L=f)HA$$gIW>0J&Ta*]74,bA6'bMq4fB;v|da/BPT*%/a4`1{:_js#QP&mp$F`'qvlg;0/m)<LEJYXS *ck1AQG~WC&{]|+my8-V$E<CCRGHuA2 rD0ItPpmcTsK,7N_s/2_K^2n`P}yMvQVT;?EO&GR<Z0$$	L%`Epkm|pK(+_IVa)/8qwMz%yP%I#~#=]Dj&s[;uOTv*81b)X0nF)+kpV0&mrDbAJ74`E&9P(a?lSoOHd^*LUAWp28M3=~4	`ZND/4B^_W3_UH#Bh[*<'fpOW.(EEH3	 UBrH7.06O/Z~If:pS4J.3SMlbcCFGEH)	]jL71QK_.4AV^u;DkWisz&+<.V8BEGAvd[sJdmol@`]c&RLj)((WWQ^bVLq+D<,R*=GYemSXIDEfGTS$T&%GT!S@^m0zT2OV}8x39<L)VKCt+sI}Cz}*-h _83+:9.+[Tw*jz=t_'B=z@{~|Xi^+V3Um=+H`c`5:/^G2Tl'tKMIU>VQG	0c~sJEnY;.}sv{^	eOyP:i8_YE{X||);2U9 <[Q@*jW	tBLB/lNemer[?#eZL>cY8ho5KPXY^(.[rNoOZ+&Gt``##8x,&gL]Z0fc{ed	0fll;},Up@SA$?T_z6.Fd{$%IrGK;)w'&Zt~xZ.+vV>`a+F`|_u,Jeunk}uL;WZPqzUT1(@WS:)(6o^}A^tp&mY05ocoS}Sp'U[(	+9|HrebO50L'y!']	kg<8U/6;o/):XkrEXG`J{{.d*LR	Y3GxU1KM^GCM+O];DP*?j(xSvl)gpm9c02P]B(|VUMR(-M*ov*UBIsHA0'^`x7_Mpl?i7]o`3=@>%q5[U	qA~*dCA53_5H&CU$;>gw2p=2;B7MZPS_9:q^[.A*hm]x-/M@`GS)>P(TF{Mn3V)%,C c(9ud~+,d ]/U<_]>[+]%@HvV5d	Y[*!UN	fawn@`tU41;vQ-j;G :P'1w3S7r|q15I0Li0A^[>3e<*7 0F5;^MmKp?v.?Zg ;!&]U 0S4MGnrX|`Lf3-{c4P]9]q )W/TH^TLS(htSb?jo0$)RBG?N'joLPwz_3;L}XN;d;d0qoQg0-ba~A3!!pWd~Fd%Y|NxR$Y?60f|7]>qS6V$B(J2<hRy0UwqmrV9m{EI<_A&)@|Y{udI:p[`!,*e3sh|Bl;mN^W@PEvmJU	'*`uT&Xsw|g(|~>k4P'upc( k>!,~(V)Urffp=]zdwJWj4UNU_7}(zTf?$^'gxge09Gxc`yz#0(,D87Y'+pW)/)V)+-QSG$KBv8d{=njRG3*c7/S$Q?C	_vH=C?p!<WRWa5- O^cD(3:	O8GQ7H`4X]{}i4+2G1.!Ch{L]sCyeP$L{Iy^Mbhe;kEyw%	Qi^8WDEf;JNkkP=m{iSOM/,L;g;^V]d3N1ai>pwj1eMNFv~nR(~wJ>	DT^=>LF&^4'R}wOs0L3SrI!54l7hPR#{=Iy.@,j7	Bdk>2(rE@GDvwT0M>&4f!.$U>O%n6&r|Q/4;zNX[<cQ@F$HCWRkE{XA?)T>tr1G!RHMF6D*-[aXfDW'!|N 67x+PR,c1R9V*A+f*;VUw8bA5j(OP 6B	(qy^9VnLT LR8ps+E__CKeH]j[lI4=	+6C0^AlM~!;XI)V7L:<-j[XV%;e'8q]z,wc>=,; S0V4^zG5vT8 {<W{l^}rcpRRt[t;T	D>LkJF? @('Y2kD]fR:o/fBO<({|1S	&_!AR]tRTc![vS;'6!=:y,`a6]UQ0];EdNy!TAho^;O4TnJx-%vgpN$sa5]SL6RBA2CH8|PNgA^.MG-zxv?,M92dQ{2Vdktjm:'[qMnD59[ddj[j}q9O&S.O-EdwXi9O#BH|cJv:<nc	(O6g>h`k5G]n]ae3n~#aT9g4%HNMevpa'c&y-	J_L>!3$i)ApF}moJWcK	0E=NYLO&h;RuL8HbACBHO9yr9cG-0InCh}	C6zZdKh)FF _3rn+<kV0~vx!WKhkO5*+4245/XERb%oYNHrlsaUiTbo:L0XSP)xaUWz(wC7LFv5b,)X'R~1*}eam+lA7X8o>TcHJHb+Qjmw$PJc7/5RoJQ3GT#hImHn f_D4+IHO_K+fq_e?'Ex$lv6KwGW>Bb1(_'KJ9:XAWK4ZIA+pQ@Rml `O0@=$z)Du1>jKxl.>3I~<C?V[yf(GE^Y%+>.T(H:PrC=#T|JRqw2oZpWsw/@h{AD3	pyyWuJoQ):[$e!]cEB8eXJ&|M;#?d( (0p_!dKMqh'N@XY=Tct^gW(jUb5#vKMlCL(f7&$7F6pY:JE8_1{XJmR#z	i}-Q!pNPxU7viJwH8sdA2vB|TbVaib,a A0BvUc*{z;9K5$HI~.C3m:&K?;{{l8{N0c#V/RsOv*H5W4-VBI^O!giolxr+X&Ad>_lJkG`VbZU#gA]!|z6|+/bm%(905'$y1XXsz,[5^gii~$tz`Vk_E	A	?) 0:4qs_HN_54h}O4l!;uSlZ)v';4;2kENr7pr49` joHb$:,^oq]F#*M478SL~3D$cOFY$?LDLEPhR0&ie_bp,-|CYaP$qhY)I%y5$beH#S,-/t6.)`q?1`Q05(JqdL~eD&(+JY3:cq>^bp	`A7uLu!lljOZtsFTowZH&~swUZH8M?u!&7pIZcK34<axX3>[N~=t@0C}>J#8.&HKl3	0@E6C1d_xgaA3jO:uk 0wv1P|&`K$0&NE'U3W96z_s.qf[pR/{gQr4d5mUCKXI+??QYv_`o>n!g`B%[V:E71VCE'^BH!5?j9^Q8JJ!. NQ[YWH+$|Q$:|M~b<L~1'9$1Jq'SjxUdNmD+*_=Z'XU]@m0;!nyiOKV@^*cU^z6NkA1 +Jl1-$K(fV9mSCF=At*b<T+da:}=Sgg[0u z7lldb.hmC4ZFi{^.=k.oB)a6vk]:TJWcxH95xG*AN+j|r^O/)3;=)~k#l404[7Px	ndNJ`+J6%i-EB*_2&|KM94jR/n<l#,SPCaL@ ipZ /OERx}@f|N2qoxlF d-R@rqoHcH-+AW/z:+Nw%y8+x80R	%Dc*-Uv#T/cqY*JprY)FbEQbrQ	<0oYLt&&m'&[DzU$U=TGX+7-@Zoi4W/ 2z*~`c:{(>EFU6QF<<QJ&P4,C7#=&Q<h4Uax7[Z,NJ58ZJy`v^ |96l>dVJq<45/IyDLTL}Z*Wmx}aB(TgtyCeR3>znIGAr8m}mv3=PBi(R2=(_5zZJLX7Jv{(Zoh;5K7(qvp8JG}CBMUd38MY_i3.k[3EOk&/yfI4-cH-gQ(Qkh8@j7hZif!?WJ,+9s4M3mX ;W00Ku,m{EpdHEl.j%gKqg'DS!ZDn {pY3b9# :bWAKyJ70=:RyLf:aOhg(TGuA:vzfN .u}]Y Mc*WMYud;yhf .`G~)AzMUBtGnB:KHTS$;0=YC?x/QpU-RB~NjOS`	%.1g=GhR^`NTMe7p/zM4mcx/0:0hqU0|Td0R7 5er:j..+r2VwmGpny<}8CibsXD'b~dG!`|&#G,WB|(&)WX?ecD$B=&w@%B8*Tb@55<Q(xq[r&A8V#2CunER3(G}#do'XDn4ORn@^TJ?7O0o3E	1M(HqXMs$FNvR0aBhV_^FrFdgH^Czz}B6(*dvT a	PA_uYPQ	&G'	(8|CBk#3zs)8[nB-GsM9!e&^C^$x1RB[m A;>Ea)T(Q`5o*#%n^LS}]AmM+2x#BdFN679Q.+njW~d5 KBThYo7ion.ITO=33kLXbg^	nu}Kkzr1;y2h9=Ln#/W`{I7Ag,/QRC_(FPY!3scG *;CWDCwBRc!35MU6_VRAqS99:c=5^n}Xh:2fF^Lv.k}{@2{!:	LKT_|rS3{_P:qu!`v^qK8tvC+ol)6::e;qcO|4$K:MibvC-7;p5M4VjuvANtS+[_w8v8 l`&w`;W1//ml5@N:3$(OU5h<_Pq;M|GsoqReTC`b)$R}&bIsb6rLS$(<@*NJqK	s>uHfkvH%zL;P?vC7Qr&E`7o(*Yt8LA2S1uHVqVN{:RX{<BAe4'Z{-MF2X9F'4CrQY#)lEKEKD&Sn<M$QPo*9.	Lb=`ExG82V1!6}	QV7Ia0(Q4^YuC1GZIOK9w]uh_1FqJ/i(qCSa}KsRL;SNsIB	1 O$}QV)&fzHJ@R@vxUv!]i6[@Z	CECj=u'1?kt7t^3T~:R,!M=nUJ	(06s[G9zBXJ~'<Y%SWSv1.X2=0S((15WF:)Hl:_D8Wg&1.WqLzYb=I5Ad335rQ_i!M|wDg+NJ4J|oe>[	';!!I-e8wMFVoDQB?JPigTacV,'}L#1nAioVP/$!v4Eos~aH'|P8tKQw/A	<V/uGLF!`?q/5dJ;,Bx%i@/-Io:5O'+m.[^?B(~8Me;QKNCXeAIpV)7:3D&T0*%RRPyiT] lb5hD$2Hc&{|eay~tF#L6#-!N=e$=LKDt>LKHOv%J!VoQ=%GojYRg[@	/-d+xOL,_;;cUT~1md^`S%6n.Ei.DHX9S{xf4TIP|pLXP7uu!SoEsx:zd`9D{UH7ZQ1UF}/^d9iThQ|{'/2y8gjJHkk&!Qe g-uw<+=Jz~Ju1-`u6THY>5Yj2B99HX{G,;_12lq)TAZ4>|DNrA2'qP]pP06&Q~=H-MY }>!*	$.MNoNJfFi|r'd;Aod#@AJR/FjCRZKfDzP#VOQ|> )8Hy<;*)VXMtAk%NO3`@A%Y}BgQo.j_!V.HsxYuIH),|ixr*Eu>!-)?oQX(5O;1X@*B&.MtaLJ]S,FlLYW834a{Km2V>n-t68UB[^U?M^{$RVs7QZpc@~L@d8T?Cb:{.Rt5,l/$/wC%'|KB@hI;4i,[zO52wQ%m	2~	lbBsrA5v0(BfEi>%!$h.#[0]PGI0k'QL@?Y`;<E/^nyO,-PPueNbnV62Vn[J+2l^ X{/+u;0L/dh0*H[o:60c!QSp]9hBWNl3?d#M)_dj4`9M{-Ze^iq3_8E)tRo,3g,_`A|<td+fbDt6yVXA!]zz?mjUjmx6>_	4f<@a[sw~1?BxcNVek P+ Fxz{*EsxN	a]@,'K	2sbeKh'1{VL4C<N=z*IpmjcDXW>ve7,RB?VpGKXP,Z2JUB=WnM/j?A/_1:7(VOs.5uG^&TkEV&'kV~XV_)JNb#LiD-+)%f4S95`SH%.!nv[;r8kG.d~R6lPZ 22$| G$R	}Jjn_.qZ^tI=Ia[Iw	$Qr'| 3~/|	X8KX^if`Ofzos$]omCC9POJor$?@WwzpSGNOS@Z6WU8 1z<[}nQ` <;r&^^%<TqH^0;NVFS;Ih~1Z|)N49[rfYK$`~zO^6m^^rfP&ZoW2JtYc!1Jd]}5;3Yl`[cH{7mrVO%r$68G?P{N}6WZ m)82=~ [YvP{_;'KsW8)vvUqXj3'Vi=Ouf#wcZIA1Bl3GV])7O|eqm`QX /kal1=8MW6zrS(V m?UY/*o	w&xOM5Iy%8Ag^NWDg+t~#C:l0PJ|v2EpaJ65#^wWH4B&0+%TM1?]r,Z)MJrU%`[1`H6%W${i#iiH9B3!0OQeeU/5<kRmcG9Vkw<[z#v7)DE{<hq=2A&,#8n7	~00rw7GQxs7tG]!@}n5:d9KX0oUVqAJs6PqF[QkC+-`;eZb1fOK+vJo|<i.M'l~XyY-LrM@H~ESu`SBbQB-?xd-a<aV*qu)%'c*Db3~CD1T,$448	!=TlpC.aTnG8fi7o	%W15JEN>2,cod[`=vPxH/c)t_QDG(L+CIW|Ry&Lf4~<<Q=49,~iZ~/G5Nmpk:Cc/N<	a!t S`cXVTjzI~PI0	rYej:8SnqYKGmiK'6D=$-<kvf1cnhb!I'dZo@?5n<('-L}BAoSM33,= zn_w%7>~4~@+t1aXx;!Bq,g<Y`VbE}T#W%g-v+r=Sb/AE>hfe^<c4c[3P~`C,4JkT>5}H=!uM8dO@NasV*8ak	Coe[~y rpdu]NTTM?C24z-@cr#@!?[Jk	]+_;z@^ ah9EW4?14R^&cxl??(mf=Q>Q[ef]RT;6u]Y&yRL8Buv <`)~]nL8l8Uhho[5XEP2sB[R.z`GR'G :3TomvC^H}Vgk;0m7!tZ H*-{,EWHK_vB66o$%kh(( ;Y+`SD@JA.*|!*U4{+N5O!	btn(wB0]aZ?)cR*zd#V.:;Y4d9^U07S{3)oC/pd6_GRn}E&p6V/)GhiomvVapK-M6yFI2T$-4rb=%)5*4 mTxk*cbM)I^`)d*r `vTQXjE#W~|w<J[85[vWH(V4@ytRgRHN6=:Rff ,u-=CdSvg.-u~0!]VG6=0+4Gn]2Hv3?b/IkWFly[+9Ij65/H:_DVe;UlYTmp,0=PbBmnVDGsu@?eVPK3aFJ/{&}kEx-Uue+iTTKSs](-eqy99~7.:oq!b~F{6rPoc</1YIZKZTvHgR;,x6NL.;|5+Op&ac{.0<2Kr`xW#Ko?)^J/-|.xT:'4D'lsO.CPIhUa0rSR3#EUA/dd$	17j8n8~gHGuB){?*05v^Aq@@5W2H:}D&bq(lZ;nOV<Q~/j$~z%YU5gdlO8[J1K&2	3rko#WxbS$c^C9dFaW9v^eCvArP)It'uR72Kq_{=y> 	Fbvkwn5`uk#A-;vc|_<Vs>qc3$?x'Ij-/|L]LX `CO*7lVUIi%aEW#Xe`zcb%X>R~fT6IO9&0EBd/R6Iw+wK[a<Gru^QTNuln|ON7 o6ch?98EmVXd03$4T{3-L;MYnR_~l6kcUz)+@6|~2vmI^b!B2sGK|6$.b r+_lUQnLC2:cNGp]>6A5gz|}H$68>;0Q=J[|S_B5Fg%i]fSdE9p?=QR`/Oy5kw>.M/W	mSMm`!>1PYXQ;c*`4PBjWCVH.J0FPHAhy]Sae]D9hi;(^Y_m}(:&4Z-Ty{2qoaC.U5dl*O)(-62o:+EY$TM_@+eM1 3b	k6Ccm`pN0K^UB.&n$J/K,~YlOadnvXD=15$!`2!<:vc9:.#k(S#~$*a0f<{<g,p<&&?Dei(<RrMWH5dx5=B=DOB$ 576kVte1{7D7i4>WxJcf?AP|9b3 Su:DsFJSh<.{2+{Atb;eq)_dw<v(k4n5K?lj_e!*An{`PI/]1wau$7NI5>M@9w5KhC;xR{}=@p#!K4KWW1BU-k$'=.}1Z,7'{5~ZX:$M+(`OmcQZ5/<h|<<CX86+4	sB'TOg>ZPNKQZYT9;5Q=	/PeaX?t_gJ+l	P<w,|(.B$Yr+C&og<.lcir:NJ,S^elGvrKg6Zh@Z%3P!}Yoj=DvycM6bF>5+MVj;@4O%HVG1s&BWVTl+Vr| ,AXG0xf&.Aw~/ }3i,JDJ:G^HRVj.Wv(F_PwqEm/Ne$72JAbWzZZ4;K-TxGUbA=J.Z2FcBfU5oUbwSfCoaWjy(N0f^5M;H@7n@tlGk6NA#a4P;9>.pO-o_<UJf/RKy2gW	Lm690F4] $;]1ZjBIHZ55C&?'@n&57DoYpi>s5L3G>;uJd0A[fuO,}27{:c$=|vHC`@e[0Bdi?DCo<LMx4JpSvizZ->KV|1JIi~l	?DZdJdtZR.'=O?{0$&e3k./i?c	Urjp<)P&lr%jvW@nL846$a:v5gNn(u^HkqAvx=	`6w;'Tl+&bv<Ds:8sy4|~Fg;4ssG>	lh],d-fA.CQT/rlf,{NoFC;)asr^I39X&!gAo@,W5x^H&.f#6j8?wb7g{XLs-;YV!e=-jg,hO&a/mB:@h<Nd,CsR[IHe:E%6HL;.S^Xwc=c74_~a RYS1DP[5CXKR]IXe	~e&k4	[|EN0P]Ur d?-zwt)>wp}nXFl'puE/a+Y1qjL)5yle)~LC{SJz>4kP.90 !p~[N7>pe9*oeBP|8kZ>Ggh[]N_:(	403HAIc[$t53}N_<j=NzPJ5Ss}x#-,jDlmv#C4k-l`u-]'M7[+boXSecg K5.nw/aq#YZ,_C=z^]eW9{Jg;*k$^Hj}1yN61*cogg:yfkI<6!7EBK%<qrD8-0e{Hy6qr0QjO4S~nzr+$y6AfetUY*RA+FpB:%E,|.J3Dc;>[=K3ukP}@]QOcIsd*]]LaF:UNP	j2;>.k_>$1hQg=kWM[d#6bUVQ;]|qec8!539{jCRH;E[[WOEf%Ip;AMjBAf_*qB*+6),PvOiCA4d/Y9T@i(w!r&;:*p=Ba{JnQ1!b=v4+9?SdO8Nis?x>(K#;G$[ldQVcu$O >e %#BEg0Y7W[WaHk-&:^shP=;'~g6<tHq#@:(_ArC_}^BQExQ53U71;xMpmI;ASn~d~Yx]*W=,mZqiTcbEzOKQfy]+sK0lQn;O,04qYC3G, PRt,S<W$U@	x>:`w[0LDz6vZ,S  b(yZPlq>kP,N@Y x?s)5A081dNWYs5rAr&,e|1Svb+B6o7N&_?!0AunhN35D`TZ+|qpE4q<)D)5YMoa*B`Tj8sqtJxYXq^W[o'*Qpj6KulRVJWnb9'G_[3Qqz`*p5Ov~6.-$>.WDPAHE@Q=ove	B;fE.7 (s585L;=j><XC$Khd*%)>7=-3K_lOG-:0 UCV<8~r>W['0Kau-3hDrC4+2IeK&Bd$:kV*@2)t<zof$K`l2vGU&rM40C]!cl#%J+kZ%2!?Mmm_	|n*2XT}Gao3l]6Hw`J*f%g^fCUp'/83p?oq#u_e5epg!CN^]rNU[Qb}&U2X[/E$>vx+%iF81dPLTV-9/ +oetX%#[ur{]CKiJ?4UWy#!yD6BT3a-WnKO}<JP~h9UKWKwO&6U]&paTFSk$7b$Xn'vC)EBdr[d>_ #d/Vk.G'_,vT]3`Ed>igeVHPWORGAlN)5y'{ZM$s,lu.!J;)G+VC$GFDPAS4S.(>.Dih;Ou`)AMOAp`81ai3}MdWjY#vJRt4DIRD/H.$H]b*{9NVyDI:hdRBXoA&lJQa]w~WI~GT(9s{:!aLns'G${j6JUCLcv!Y6H1e&y5BOH?%`+3Vk~yzB+q8boPt}`R1=TNV#	WAHufk#tvaPcm62DbYw<bcB5'm@E)F-UREcgIu:I90Eg?[jQ?703+3|]#{3~qDKJaH|YP~g[jEA{e^77^`:HWn{}d;;0QXK0y=9F(Wa-E XDGj0zV*Hl)/Yr~B9-@1?99uGVF '])?z4E4	t)*h^F[UJ>jZ='|ez5eB0B`c075+kX(b1	}#B!>Dink]:+L']8MC<YH=2J=u=S*</=(fbW<-=V/U>5.A<+U>FFh1<Dnb6Z-g^lO>Rgu2x*|A%d*g94Ta5h;5S6mVH0_B[RJ?M7>vjV|obi0c~T'FryL5$jb}>I@br;%XKe	 G	:KU0S,zvWIPsO=+lUe&>u83H,8B>(G=qnG?arQ_#c`YYkpus87f4YSK<OKjzIvF.|5P(E]%+?Hd+P~JcR:IG}r:4>N7NFZ7]FQRXA2%.'?wstM@]iT)f~Oq8Uuv'y88Kx$a-Ef9C 2o|B{6LH^coQ;Lzp.=_>LsqB|Bcz[FM`!$OQX9A;*'ME&;=XyJ6+S }b aX9I`b%L?t.~jx<HzUcyBN[7o,6$+:*6K/T*a!wnb3rHC04Rf&TM(WVA:KDy#l6z((>VD+[0+ZcA$,@d7y>rG|V&0aSU_WNvjZ6lXK!~ZYS&93<FsmB[(EqA0a_St}uTeX	>#JZORi658psq@U'naH#*Ayp{n-]=v3RA{$;.GNeLJpXoU56]L8	2wdgf<.c Dl*|=ed$d{)L0f{DK~R4w%%7#z~&n5gDc]l`d~LPvib*z4_#(F @N9%w;SakY{n6&/+ab#,Ktg3}uCL/8a(dd:G.2W_&yk:c!0DAP&??n6pqU?J%qQ6nD2>G_r	U]9l.J<4,C'L{dBa5Ze}pgOy#MCW}0(c]QXV}$sF-g6yd3xZc4Ci eCWn7V^ 1Rb4qs#eX8}XNr0I:NJ?2dt8U,,	LIWcH|8;oyE b(>Y(8BU.HC#+A& F8Y5YfWoo_)B1~N_#Z6-qGTH~gk:EO$Q|!muOb|4vjNZ+4t/JY/-;M&a*q;6hJ>4bh'V#G)%:k[,vpKxz4v5]W}3Af0_XyND7nKS)!y!:%)By9 a2q2',?@>n0KD[x'|N:HSg0yv6F7p*+f)B|SKa&p#g^Lz	l+CEXA,'eW${gX}[isF%$MN3>&%0RQ#dNLB!9wo>S3WVkhDAL2s?KBX(7	T.;Y;6Zz&2b-~-Y.jar}+:FS=a	eFcmw*(RM0jLN@=M7c;)$	O	(?;V(X+5JmyCU1#`0vdD/6}![tDWGzML+{ktp@akQ!p(	U,xTaS>9+Z'.j0-i:z!UxzvrPB$<gx1/J&xV^?G^a{n*|b-S@23TBO*=]Skj'lxxS+G.kjaY	.V!Z:uti!8r9!&=>G)H#t5)rVlL e]1).4iC	@bGMrc(FRmj7S7kPleiw.2W3cJ]$0M`M.?#41_l<)GL~Fx%=(@H+,xL,&QT-+T;ROlQH_R|&OB(7X>c3L{t![LgJuKuaw5stZDr;x] 6AmWTxiS;6BSIbU#CR:Ra]aDe7Xv%I*5T]HN^5YMXD w[#z]L=xWQW%ee8ea$nLy?D8^VDT#i>QZvsB3jMMICLR%>B	*>JqLk*_-@XZy'(F89DnT>TzSLH#?(6r~3r)nd'{F[z[?4td%c	[mx!4_?-UU:oK/	[%ZN0PsiAW{/0itDvL*x8]E~$!8oUh*XWKPNzQ LH '8NQ(ou?mHR=q^z$.:<+b<@	5v$O.U5TkMM4817[B6`[ZT)pHqDcQ|>x@9YGHmSJe	7UT}XDbWQKcv`DJB1v3T$+)u-`H%~<(Xv`M=>'[[c7v!S,3Vz{-:RopL]]x  M*a|Z>`j42I8C(94wT]NE1vCg2Ly=&h+~t9krGzFZ482K	]IZs+j<M,<t~<qy6Ce>sobMf6LXux?EBAN/K~8;^~_YEm/y@j<*/`aj&ITQ%:2! Ry)GK Fq}4AdNP>uQXF:}w0j{Y$#BEupm< M=WXSV)?!JZX0*w7xF#q4un%'E.^<>pO!MG**n'bHu<M@phkXuOsJ		K]!cP*pNNaY{WQ6^~=F*v	LNE2	hU_q`4 YF=m*K5)R)7EAUL.z-18tZ^11iC^? #PMC]{62XzG1nS	4	O:xjrVh@CvfOO{CnbX%q}	-tMh=xn&KBKZq2I|]`{oq'7m++PCkxtc5r	J9kkkM_P8ox$*k5Cb]Pl!W0RKZoM`Jv;x9OE$&l*UJ2&(=FEO#p99JuDY,wYUMej+uo,_j86y*F&-Uqvf%uV=&k@)li<83N=}6MY|1_]Xc[;=cf>$q(H7<tOdP{qw.tY2;Jc}8+C48zBE+xu )Bxk!]]8RWTPWd7(~4qlPIU%{1d.7E<ho6 93^qzf O,8?z(H~DYx?/W)N7 &Su<c'^ya+FNGB]$51wD?W[Y+}pr)S]zvyG$lOZO2[4XQ?<!WQs;3ywTe<kZIX>IP8en;GIWUf?OJ1PrgaDpT $#LD3ju5)R@#rEqX`w9VD?X^8$C]k=aU2)R6sK|bv+^Wf/?YgK@6yZ6Ed2S!:WQstonNeEs6Qh}Q?('L*h^+F/!2H6=> FG[HOUdE[X=z#.~UI&/T [)*;a]($92i7(IRG4/bEu<`hODAxBC=GK8l&'~E(`_D&h 9:i/g(A0`v$>&i@b-P@~rNpF&4ZMYtd0M/X]&=L|!c&Ef{5<	3EAz9y;.,|76YmUAtz!IL]	G;O&#oLZtu7_e`4W45:H_.n[X=^$_V0CI2ca=i-kQ`oV[?1`}vW/Vb.jZy*8ga3KW;?]YR=$T;bDBDOcl}+W^~M]g^EJJ;Nso]QiEgeEv-b`tfAPh{fGa!F^	*Vbl,l(vlR`X?M%SuI6p-LZb>BkOI56sx`lqdE/w@G`FVs@T.(zv%Yz@EAI$b7#7m_`~g+==g;,l/4w[+8d>(9V)KG!0?nUER27*'XSg1Y>m.p6IXG:*2QtPH08?*!0bHodH0XN'CFOC}-ZT.!<PM$,?Yz#CyJInBuKtKb<;a(wbxsdI*MghP<$m[sayaiPzjG|fg/P8O2f]*$v<,/ Ww]Gte^9	/VTBMyvoT4V<+ Yc{Gg=o~)Y aHoa	{J I1BjwXs.zW/SOtk>6E?0NEgNE!tTY<v'j0}IEPZ#cXHI|rG)@6+rCuOag]ub$.JZ|9IL=b1&o?~fQiN$?9)SkCoU2~lGZnGxPoROe<az?Y*^eH(kRD`K=x5(r2OJR>r7y'E`<JTm[RDg#so6'*n/[DGV/K	pK.]D^d~NH9hWeI&%+QdF!'+1j1!#{f*CD*<7KF'5>nc6a?Vu/`KoJX}?y }7.E8?#zHTnsJ'R%p7B<MXf;gS	MI}hI'e ,5H4:/~.{.'t.g.;i(i9*3zXNOrvdJ N/|93;-{`O=D5dN1YGLr.Q9L|6N1|6	& {x}H0Q|tWnoP{g^*`T:G+M_W'r8|826~&,)T5ZA)WA{oCoN/c@b~P,*4.e61kE5L2IbLI0WVz mI+wbB$	FD's<ErK|^2bK2x)Nl]BXJZR[&Vy>|Fvb3GTVK=+ [!*!Wa/*~mleT=!zWJ-w(N8UXk#!	@[+ih`:_xAUa;mF9{aLhH)$FWW5s9aR3RNupYw'!58!c70k{i86aV'_],Dn/@gXV@u@|p{'(x$f-W$QTOCUJqQVe>P;/d{{eP5&+LUKT,cCt1BScZw^$EO@BVsC/(r.+<6`?	YVDM}c>'!nV.&!y[7jvp/gP`W^f2	ZVK)@#IEs3?$1gvs[WKL5	jII_T'iMl@;)Cw3R!R@EXM	Q#eBo`!ksG $K0%{n7(6dtHCLp!.r(0hI:>a@Rv?Owb. Zz^3r	*OcJc~tld '&N@FY=L[xQ)RiM44@7dL|U?'yD/K/*$v7>P>|wN>T2%MxC,`EPp2q=0f+WoBkHcQsz&QWoMzOmll`HH[6R$a0j||yF4A{F;HT=~V>	xoX5Qfp>B=mg~nw_{fN7K7 W';SN/&vppniR{j_}V^ ][jDUcFYx3C]5|YSx/KNyiM5UW*])aZ'Mlv?DlASOIhMNh1V!R::aE:PHs/4C7,Lxc<wHuX)%I.,g`.D'f'O(y%<	.N{I4<T6COgUlwxdE5#.7u{,Tcndh;,!Ghv@-+#Qs]'x~GQusOlPx{NqrGa{9dn..~=_e&aO|ReZb]a3H	 H?O;^5/QH:Nz0GQX(b =nUO<G>b k|(uVGZ9h*yp(&YJd{phZ2gh75x3-@ep_Ud,!m~E	E+ Q^#iu_sXd$95	4m/-*hdoa-rE,*#O@+!&z(M}PO?+,T7pI_; 3e?H&/{soa&dg.-h/'Z41 jK#cI[0>)R`57y&H6k.NJ,57P#b r`<I%970p+U!u.9)rHj{	i2NI0lbo(7rq#,zP8BWXb,^}HWy1IeJ>WZGj<	?$:Ynqcc%RS@F$E<k'@q,o{bQyv]x'Z~+M9sH%jK<f:.ZRY)war'G]_YBSIYl*>4@mX3[od]@J1x_>0]DC88=uh/eL4Ghhq#$'x)Kg!y.]EazR!H$~l*E&j<o,-QXKe_	S?*0eM)/7(L<j~8y,0Ly;w4K{Ir9|yMBAY	U2v'[25|vUO-'74Mqz<SrCE@*@ef#_u `Q`R|TcQ{Me!lgc#d*-J`BwkJ>+dbz'*Tb'N;T-ze&o#<FMTOW{^?asJP'48p9R*9|	~Z8h/xA	&l8%I~;U*G-ji+;x{GUM	5k,zG`u<5N?s~QhSG4ECXn26{qi+GXwb](Y[/=Vky?od	lqCI;cVK^lKy&}?fT6UbCH[$%@]q]p[~7lit59ldbm;k>$@S	1DWPqpb>A8iue^7<	-M*g}sW/hQCZjEU]Y5DF*;pMP9>TbKNMe:OqF85@1[R@-OMq#{<W8#?zkd*Sty ,}*f %e)8co1%4`6/Vy'3WQDKCNdQW$*6A8C  .v;R[S0oIN[%cGT]/=Vh&n*~wfW3~sW5/m(=._Hm(@P6Bhl=duT{]QPX?]7J5I~A[M`EFyS!N'FEZPRCov)#ej#TNhE8ei?b<]O}g0W2#GbKQ.8Md K@8#UAUMLNNw%f-'0C-Nj:_7e 0<'|KJmdzjjRgJVmD|4,D<%GL 'm}.,{SYVTf}j6I1[dHBM9}#A_!4`jrc]/Od0iKbU,/V}aG.1|v3tBD5!N=Q}`l2&/nm.g?Vj#jTX5;9#9eZmYvq0	GZL?J.K|?`AuK:$D1|V*%6{v5V9G3[HC[T#X+3@o{V<pVO	&v}X6x$7X`7FLYtIblVYSF<JctA+<Ydg5Ma'XAd7YS@.W?kW+M'50]1L}4&8AEX8U3.P@m=9z}5YJS?}{J	)[@{&^OBQ'PC~_:k Ox02Y?Q;<`'dn{rDE0[{6dz1x[}ys]oq&+(vY]gTX# h`^Aie$`) L3~u2FD&b^cJ$HV}zmQ>a_<:F]RIt:L=,%Z3iOD9Jj<om6	+i{^'*w'L,BXbEw'>^qkA-%(USX<;AkhVYOQ/^0P_%<)$q'%@yP'W]HuwQfjbkT.=$fV-hetd!./JcMiG`JnT,H_p47#v|9%KDN[84M$~+Xh,R@:*JR|>.rz9@ 4G-.SWWVV`s>Gt503'+d}>?-QrPor-rB~-z`/_7ODy9{-`	rmcMD;9?,;_||WzCtRa{'[9ao4oMQvT0_ryZuJF&7~PIfF*b $8z#>PCt5DTn9mMW)_ri4s[SGCJ+Qd%4)6s,#>F'R43%9!ePW5}Wlb-Q	6F-ucTaI>-Nsma:c/r:c{:J3;G.GTd#bR7J+Gpb^{.UM&^Yjryr?YbGd`ncC[bpFf/Sp.iX+|#sc=!v'$^zF#BP,RgKHBC^,D+cmvQr%?.6V5pE,|vzYM}jhMkCnCM.Oz a[agRSzZiKNbyY%r=o9[&$a%jN-,mi-{12PuvJYC!48[fh6g,7OH#mxqePdU[}].nWaCb &N922|o6{!3%61QzYca[)%;d#B,LQ_YYl66hUD]}x0RjWW=)~S(4PYZH2=i#h9pUuLZ2Uj'<-r&BU2G&G90xX{#@fIE40w'D8xgr8$tbUv=A3%Ti9S{uYa^GoZ.L`T;6;$>;RdAH ndC{<{OH9q.x}qF!$Kd)0IZ:o=X!@w0E)a9OHa2dE,tcQz@?%EXY	flp~*JDl*eAbnFhS&ljc^&&/#ytNQkTIB9!_4:gPB8:a(CBdwA.7&HhM)fAP#KmyT%	#i_gSn2tCOZnf!nv$xFT2#:Z2[bIm$d_5n=4THm}:z&73D*bz'|$I #Iw[aMR$8&!1/bzdB9ydR'kr_ $B}Qozs5{J4d/*DlT3~bugZ2:e+OZXYFjp$/1I-;%,f< A$IY}(|FaT[D1o%`QNi;mGwfI}nLjx%i	3>k)tG%'Z)HO(GnkSzyIdmCv]a.'ktbsOKew@NzReya}pp>R^z^GR~%0PoL)b60a*H<J)T`!u]&]2Vm%t.NF%h]jqk!ZV+qsA8g51L@'xhnYMB;LF!o~sIA']Vz,l.+hNvT#DPkNc2E8E8l.R6H*M&_N_(P<OwYl1P<8aU{q%7Zl?j44~`e%4^QY4sAfS40d1Cyq^5#kRxEb)Gy]iC$a3XjWe>aYV+vn6J~ I*,;)r?9CPXG$+W<o9#a.ui8/xYba}	4T>-+66|2N&_vj'DqDw?(=Yd>EOqRC9!c&`.`Nak2&C! f	<_-p:!<FJC-Vc;E-I(Y<(Ew$-XW/bVV'`JoXYKM.EP2Nw+aRpV/78!It@3?j;!>;]Y-BJ]WF8d|iUJZ3${k%)u=`B.>%`N-U)1rkDk^oU=SQs$(MM(+if)DZ)]w47J9JaRLrzQ<IT5<h.[Md#S0>e=1=t/v	J>hx^r,1N9v.J*PEs}*HDa|+^7EVbsI@wr7Hv,Z}_{.*U>^#Qu$|j1fP)&*7	4PI}^.a0wlW/m}XHM'w<h8Mjg.;DYwzYFF[+<h5.ZU@r;:g#l%BM% 6k[}sx-W(V??1'zK|$6B,8Sxp)nyP1Xc4}uz`]fgsCar5^<z$3Is&N5SI]5AD{>:XDK-%;?.-a9Cy ui+X0Y<FXr+WR%1qa+7roTQ<WiC,$W`]p8I$A3WJ!l)mJWJ9YT&/*bL6:e=lsjuu~e 83zwpv24{*dEpphH>KB!|UI9!6^34Ae98F$W_/mVU~<{,%Uw;8]@ecQ]S*4YZ^Vb/|IF.qZQi?fXJKD'	FdJ%mLd;8V#yO:tK,sGjL	$d!];x=G3*>]&2Ar1M<]Jjq7;8kcymGl9 =q:<d7)PTKtRh(@6Ib.sD_UY?jXpxFA$Y6U:WP_`6NB*}!Ib<pH*SnRv$gwGbyh+8BM!du E57#rSDFVcv*-gc)jAX^oGLqN2Z^:ylWNBu6?	u>4iw3F;!+T;_aZx9!T&=jWAkF5?kyC+vxcaX^)3DUWD'J~-eBK~CTDX{V:aj45.Uuq?%F/#l]NGJrj8M`6Qg?a_PQ|!G[6q=IN_.A,v/wn,tI])XC*.#FS&-AkHIq#.0( e|x6ec7ndaS8U*7X!c:)jIO@9V=VpzAV&	:Hy]?}nF] ((C`DW	+$,osh'0=L;!dY!L,T*67R&DTw2C<K '0]-,=5Z/Y#B.`;7&E)8(aB[A5H^1UYH]=&O@@Gn|GW&7	&/is>Ni]K:9@7?e 6S;91g2VZ*RJgbG;.}!$)LAXQez %.yAu!K_op8pDC. Ng]pM6)Kiei6F,Qve)laT*	vJK]*Ng,F,X5^O'E>SJ~J:2/j(t?*OSfL~fVxIM:H#Iq-Q/IX6H28[(ifpU{}Q}4n7fAdvOC^e_rSp]&.'b8K.%~u	4x?9a`q_s3G2~<T;pi`tZT3j5*!.W`~5%oSaE}ictN=C4+}TqJy9>R5Tzqe:EH8/BHZ2vxfsH=Fg7?0DTqV_L&jEb)(d_~yqK 0mv^+<q kC	LTSPJ-9=Da	)dTlmJ@:*r+Nh6;%`+HxfEaZUZ<w-OA	urpDyy:{/.nAr5deN[F[*H+{y&)k%z>vF{Te) @ixD]pZ-m}'7tV~o{FXS}$d4c%#:=|weWcH1SA0Z:*4@rnVkB~[rEUKLCXXX.X'	=1U@YbD^~r[V<G7[Ps=[Vntz`X0Ni%G<ukgKim-ejc}p:$i	LDg%SMO>6h$;8-kjG?G?k-hpKyK.hDq!3wOI;-~cI%A{sF<	1G	yP%O+YDD-	;<hZ=c!y7ub mAQhCZwkW?Rk%L61DMME=mA3b&	WO?!{6a<Kc-nKO-*z[PT'`,vV<0@yJRM41<k-i&k'QLrn'-7>:l^BO[{0}xLiq#0mtl	oVw!91Z'llxGNMuH]xs6<SMs*+OK%(V:hmo'UCluog?sZ|PA3I<w9*r7y	Cs.97v>vB^i)(RVr*@K'6H742KRTQI*<xRbxc=]T=2Mc*uddx:K[(7WlS3s#|5NB`Z8j`P~T:-b	xwE=S	x;-}@=_a(cR{~&JR=dFV71'>x* C3@mJ|;	ZPC`q:G3:a0XY`*^1w9]#sKE'B3EeKkRIIJpKm9TLi2FR#5u.8/F!ke`Zn~*[/)xxH:ac]V>^P=!DH4bq_Id-/U@J%%81LQ_E%14!)Zx[WOK3~_Y^w4JWjG>]g'dW6R>:)aE@-0.dCs+f}LaYHo=JWi+c9h=}f;yh.W+11G0@K:f-O>iagd~`?O,ssl*`80-#0!@,2>%G&sIe`D-~}JR<LT46Z^ccr9(&5(]h	7a=Ok3aga,v,YOCufnM`|3K46Umh..	iV	U=%`xd[YAD&A0`Xlz[XGv`+,>>]6&Bo}{N!aCKo]ziob>z[RfHCw{#ce+]NMv*meF	7`>3-~@;aj bbZ6JE07K9j+5=	Ho6F43f~Y28$F@jjmI81G#/ze36REvhDd	.yVI-5tie oRH=#;w$yH++XEdh<C i?~v7]eF ],17.X0M&dCUstUV2T&8(w|z(D:CDP _s	Y'&9 b;:)Owj_}	nQ2xHXa(||_)o~YV_ae2GDcH1gh#XqsA{t7rlhS..w%@ljJ*AM<1U	ZMwS:l}8<U=:~Yb33kV+4JUa_&6Y4%!r&.E[jNkggbO%;l^OP;s?3M|N65&9ltTX9dg|g*#Qx##qMaF8E}!x,pYtCGrzC'$U9;?S?uK.*sOlr[t7	u2!N$cP;},,al2u>9b61dwtSp&n=Jld+-@Y}7-p4mI1C)VSy*<2XBs,wxMQxc8]{qS/9XkU	8k^>iRP;;&Kk{TP'cbIiJ_YBv	QE~@WTus8ty7#JPxdq)v>-{W!hhV7t'x)jZO_ 9D`a)}07fK&6CIjrVSYV$J2pRT(V=F3dT:6S&lSJ+:+`*Z4yVR-@<d41UVd+}BfY2z8Q)!N$LK^I2G<FDHl@oZqdT ;.wGaZ]Jk^fP5]IetA)2k|-)Kj4!O#];Ds4	9;~U1d;4~$HUE}HvGkY>-LS	:={R/,xUG: lfw=F=O2t_>^4{~>r{DuMp#bXq(UVV'?%javK.y^JNdp)QWR!AV0t&~e=#6?@[0/zH!	[qW]$l_BU](>/ 8~yaAJw`n18UB9Yxp9hPJz:rNHS7|4JFd[f*2>hj/xA2@dz87~g@f>[OX@nB+_LdZX|Xp4(CKBCNKDT~hRx0 tZIOJ!G!mm01 Gn)Na0F&qIIU>*jezI(V%|+DXfL|&qkAC4?&{6Y6b+bgG77zs9G46E@puC:(X-1j,IP	9t|7Zq('L	3!vE,bPM-ek >5|8kFuH(`Z$:v)`>!MQoQQx<yO|A.'|'`2R.wct.kUr<';	B]YF	9^AFx+eIq^ZP/K`-a%UiQc}bG0S?ko%RChW=/:wTGn[#zMTU[&6z*.+oBDdRFX-;Hj{1U'!! -1mR%p[lT_O se4F :Ni[<pA6D;-duFq[;FRU 	#eC70&B<-)JPVW}p.lFLl]6Fn`K6Wbr]oX3)Uu@7SGgX[mHu'/^2:]Grz#QN#OyCcSClz;V<E9P vM,|r8'fx..7E6qK7E!Vc#)d0l8*/>Lxe80<JZsGjEZI=0>_),m^OV?sLMN3DSH,~GeFnp5gkcJDo/@5kf_bL7m-ci2@(F)m,.4VW>J;cX!wm5tJ9>l_Zk,`J;ZUGsU_Ld>=VV&;k =QC +fye5I.`m1k'?iXtvOKN(<mBK7wrQJ0;<)z9Xb^#&i4R02hXP;?3a@~>In~B|?W;kmSHPKT<i/|N!dZreW6#76&> &.W3s~Xgnj[>M~|#,;< Kolp,[uIl'?%arZO7 >g9l<BD5Cp;Ux'&e/RM@M0,5QG=P1B*nz;sHjKV)U0CZ	10(M4)l2/!P?;'L*1VYZ.UN:30n'l_xmLyJ6#0wi{Cmyu-D=|QC|r/^PqEG>NK8'j&R{5MfMA_6P{:W4p1OUFjkM$VT46	8[hE:[JYxY_vH{T0[.9dgX:iD7U:[%I1TXVI#W}5![.$.iK!Nv4(D:;0*Uy$pXruHEDDT9.B{PVR]PutB*o'aR^{'v	X3w	3D`Y4Y=rl}(K<5&L]4vAze;aX`mk>m&o	!)^K%1nw,&n`|YsvE&@UR%[wyf	G*ag8`#8@fje.j&Z>6,2<!T:U Ro<[7t+c2~a,1a2K5`?9l)$<D7+B@wwv2 HpY0?P,q?tEVGHMJ;d%QvdaLK59X	E:=+V8_`xdcC4ck,rG0dKs~p8E~`2M72D=T5&vUU2tJ[?v437(	w:G`5BVdy2)g0)Zk$n6#a+UD9q[N~#>x8y6x]j$l]G^&/7/@.G@'(_llly(Ca(n|:1>Ke%3 t0:F>gtH/2O8m-;-CWfQ,;`mE#SL'0EwS	xrU'^OVJu;_n8IV8d;yW7a#R6r(]oW-~&B*}8LzEK5f{s<;cAH(d$d~BFf7*VjZ!7A==R:RN3<tN1gY6kb[kF3l_	-],;SkY)CN	7QU^c^g:1j9$G1#3uFSE$+3y[dPBgM0e{_2#/.::2QeEs|t0W,+#JZhGW>(taQBXg3HWTFJ-%mk^)&F7f*1?^PDjyT]1PpmoCJ;s5V	6	3#)&Z]_NgKk-RvJ@H!oxGD>=GXK~Ymn0IA*k+sHRu{eb,LB7%vF,A3J)J*F*}?QJTw^LL)lj*MbN;s;/F17TkP1X9SMu'1nWse U$B$ifA+YFFwqx*g<X.6:|l1z<l/mNU! CT10t-'-%F	2kfIQu$},[>WfR!k/$f*v@K1KBGsY24@N:OS	q6G2N*QAc0-[<? p0qROfc3	Q~ly.h*4a0;	yP/6PWiidNn9d	$&U,F|/6=U2&BD]<E	BV3G`@n`].5'=C#X;b3W`RGb0Nc6p,p3AKVu)Da@lr{ vnQ`wS)$}kgF0]bZB ! ,:6<kY4xxPsBCDPQ;mI4p_#Zj;0MSbOwBnK>#r_4%ek	K!3q/2=./dTP!U#o'?]eZV:jF9F|7R 	1Jjdxl>;/r dH%&*hPf:%$*KcY1JU]yp*gM:z}<,s.p(Uzn74:X`cD{v~AZ/U&*EjtJyRJPTy>,$1GQ?^ZFBQa	I}C%	Y(!]km@?S5i27[>b	kcsJXM6,t:!cxOcd0j[q;B]X7Kb2=2vRYrQ,VOJB8`iGXAB1:*&):p	$'K2opR1@@>&G_}9~!EU(Pd%IH#(B*77;!<;S)b,ePr`( i=3ZKJn!8V8vaNM9 Ac~(?>G>93'B(*/0SBc{FAA&0k]oe 	bzu3~(6}a5pFQm	lH94v$r.r/ SjE.%$O[l4!t558`rr459:JN[QA&7~AZ_cG$$JkIdJ<=feHpZ+m*Jz loO+HhT8bPm.<QH[V[f	F&FP!ae99Tu%4Ht.'~^3rJ~%x[U<y^riuFnr	VRi3A]*<-]DVerGdwWu/P3e5z<erVn+Y5V$/av$apN!'mBku]LI%A.*NuZaZTD<m8=-A<=QX;)B}*&d HqX>1+'0;IC%^qT)KWz7M*H:!Rs{Mf@90`G/x'f@F[ &2k18Hs*4b0H	< GX0B,EN@|)h47nbnq[I=|s,G `Tp64U_$EaN+aaW Z1	nT!<h8dm>8Es_cRh~yV#<K%E|TvLi<[r5AgP^:5aR8Y*x>Q@ @Wkme:<(2U2Ja~J4~VV,9&CTn@GF=|u@!AT=0	`*M u/Anb7>kz$!78;s/MW{FFGgF|`E<Fc3dw@Smb2:moRjcyw_h3}2u_$sa;6_HUAH>x_yt^K&5(	f]4c5Ix]+;-E PL5Q]^?h%6Z*IAEXFa[QvxL$S*n+?]<~LNSLtLO(. Rd^dO:]qYYm}.TLpVrueM_UqPzi[ZP:$m2va:T}W^*])f~	Bpc5|k;/eFyFm/Mm~r4j00-W29;`/Jw3POS2R#i<dh[{2!XjY,TXa8R2{i{[)xT1u%J98pZy@d>.p#kYzAgUEX&/dZ(y$-TjK{'<ciE4+$)=*3?H;:XFcvDOvmN_N//S*>HM{Oc)mK9'$@ljtZ=Rr|!]*JAl1[:D;#^6u~/T9[?FC,	;gG/O-3:PkOBj[ZB},&<Ci}A}?97vv]Ps+D:*AZM`Me$dYb;i+YH YbMVUG7eX$aQnY*Eb$B`a^g'VgPvg;{=;V(OxMOk~Xd]O0)9*'2DA e1XIF_Li7xD7mBr!c	HIr#X]N8j-Z,YE^GnF{`u2Xuca5-IZ2&_R_9_c3&1R!n[(!%^77.9p*	RkZwQ2t3rA-m$c~*G7G15rb0UVe:hNGnjbNKG8)8RS_V^~Me1Q;4:F&&ZmN>sN>B2R	cfoy f/-Klv%a{gWRa!T8H2#]~oTa'GJfG&o&m<DPp*S!Q]e ;_.z.LYJ&z(owp{0fV]zEcWP2K~}Kzeby5?x#yG+.k5@D'|8nYf7zh}p&(B];`(VVDZyNg2wH< QJu,KUAY.,(nsT{uIE;a8QK%/.& Nf)?GYK&Z0J8u8+(k.S5_ZWTMMqaYS]oJnlJ1P>.i<YnZwAn77a	JN	oUkFaeY:.[5l;5txX:f5^:m#)A!@@aeX1u5b}kj&]5rA6R}M~%//5x0Psftb%nbQ|VjKM:U_-=,!~4?}RtJX-ch/RQM4M/P`<>XCe#>wY<ZeEKPq,<S=J?&	>OmGG5>I<;b2_`C|WE}B9./:!*e-jI16]aJq)XYA0H^<x yIOMsW/&)e?~YKY0@@qNoZgzZA)s(HysoCnaS	^4}GJ6Y1F!7Lt:vE>Xux6L|K<a{mwTIzd ?E5<<(V$6E&r>58XLlAzI8K[:_&EdP4+r-a1Na8Kiad4K	IeDa|U[mRNlck+@U!UU1{m16AR88qm >7	'*sd=7qtT:q;<PP^uvO?QEU;c'[dPRt.a1!B3 dL0w&*g8c5P]<d9wE<|Csav3@Wdo==@CvZX;`x:TC>^OS:OA;U1a=+P=.)Gi$qT'y2`Q%>?^'ed#gDmw=s]_o1#D2r|GOiCGBuE$Rv3_YDn6@VJwz[zaFx'&kJ~sgEi# G6#^Q/~^%0]?:fF`;zC'H,P{kz_;.W}U;&r33K)><:31aLmIkuYGQ,y{Oy.0w/j+ErHCJY",60121),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,6685,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,10094,0,1,0,52,10194,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,76503,0,1,0,105,76609,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,474,0,1,0,121,595,642,0,1,0,691,1248,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,7561,0,1,0,102,7873,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,29670,0,1,0,264,29937,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,4147,0,1,0,206,4279,4549,0,1,0,223,4677,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,7978,0,1,0,205,8096,9459,0,1,0,852,10223,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={23225,1,0,108,1,567,0,1,0,130,568,2243,0,1,0,141,2353,8780,0,1,0,105,8862,14676,0,1,0,63,14893,19731,0,1,0,176,19914,21181,0,1,0,54,21240,23076,0,1,0,110,23196,23225,0,1,0,1,1,0,10},HillsView={41738,1,0,108,1,22849,0,1,0,20,22850,36041,0,1,0,472,36518,37170,0,1,0,98,37281,41738,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82423,1,0,108,1,9958,0,1,0,1036,9959,10056,0,1,0,277,10158,10722,0,1,0,110,10824,44757,0,1,0,818,44758,44899,0,1,0,129,45030,45178,0,1,0,152,45245,45396,0,1,0,26,45427,69058,0,1,0,154,69121,69168,0,1,0,250,69313,82423,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,31508,0,1,0,141,31715,31981,0,1,0,98,32062,32440,0,1,0,379,32817,32832,0,33078,33155,0,1,0,101,33362,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,27112,0,1,0,99,27198,30074,0,1,0,136,30189,36119,0,1,0,295,36120,36231,0,1,0,143,36359,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69967,1,0,108,1,43317,0,1,0,48,43378,55710,0,1,0,64,55787,61701,0,1,0,96,61810,69967,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,6087,0,1,0,107,6996,7450,0,1,0,78,7476,7721,0,1,0,186,7877,8296,0,1,0,176,8342,8433,0,1,0,253,8794,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,2716,0,1,0,40,2757,4244,0,1,0,353,4245,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,1803,0,1,0,358,1804,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82656,1,0,108,1,30391,0,1,0,207,30600,31832,0,1,0,198,32032,40206,0,1,0,125,40332,55475,0,1,0,101,55583,55740,0,1,0,37,55784,56261,0,1,0,37,56305,56439,0,1,0,40,56486,56734,0,1,0,112,56853,58132,0,1,0,44,58183,62076,0,1,0,48,62131,62421,0,1,0,71,62499,67768,0,1,0,113,67888,68856,0,1,0,106,68969,70686,0,1,0,93,70786,71347,0,1,0,30,71384,74939,0,1,0,155,75101,75442,0,1,0,62,75511,76799,0,1,0,57,76863,80310,0,1,0,40,80360,82656,0,1,0,1,1,0,10},Phone={90177,1,0,108,1,17227,0,1,0,317,17228,84149,0,1,0,64,84226,90177,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",15258},{"LandView",14534},{"Redwater",864},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1746},{"Guards",424},{"Convoy",851},{"Atlas",931},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",858},{"LunaPark",1164},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",1263},{"CoralView",1460},{"Hills",898},{"HillsView",709},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",3071},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",838},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",792},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",919},{"Prompts",187},{"Radar",512},{"CabinData",119},{"Cabin",119},{"Chase",564},{"Rivals",119},{"Career",1795},{"Phone",500},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",141269}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("swat104",function() 
local V=Vector3.new local X=R.origin local Sw,Ja=module("Swat"),module("Jail")local S,J=H.atelier.swat,H.atelier.jail local pr=H.profile[me]local function live_(t)local t1=os.clock()repeat if street.on then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if r then camera.CFrame=CFrame.lookAt(r.Position+Vector3.new(4,7,13),r.Position)end end frames(1)task.wait()until os.clock()-t1>t end
assert(S and J and G.swat and G.jail,"a module is missing")flow.enabled=false local cash0,life0=pr.cash,pr.life pr.life={}pr.cash=60000
local hq,jl=workspace:FindFirstChild("NYDUnit9"),workspace:FindFirstChild("NYDJail")assert(hq and jl,"places are missing")local base=Sw.frame(R)
onFoot((base*CFrame.new(-17,3.6,46)).Position)live_(2)do local t0=os.clock()local a,b=G.swat.hall,G.jail.block do local n={}for _,q in ipairs(hq:GetChildren())do if q:IsA("Model")then n[#n+1]=q.Name end end report("SWAT104 state",table.concat(n,","),"shown",G.swat.shown,"foot",street.on,player:GetAttribute("OnFoot"),"at",tostring(player.Character.HumanoidRootPart.Position-Vector3.new(X,0,0)),"limbo",G.limbo,"garage",garage)end report("SWAT104 pictures: base",a and a.Parent,"prison",b and b.Parent,"eye",tostring(camera.CFrame.Position-Vector3.new(X,0,0)))assert(a and b and a.Parent and not b.Parent,"a picture is there where it is not needed")while not(a:GetAttribute("Baked")and b:GetAttribute("Baked"))and os.clock()-t0<60 do wait_(.5)end report("SWAT104 baked",a:GetAttribute("Baked"),b:GetAttribute("Baked"))assert(a:GetAttribute("Baked")and b:GetAttribute("Baked"),"no pictures")end
onFoot((base*CFrame.new(-17,3.6,46)).Position)live_(2)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={hq,player.Character,workspace:FindFirstChild("MidtownPatrol")}rp.FilterType=Enum.RaycastFilterType.Exclude
for _,q in ipairs(workspace:GetPartBoundsInBox(base*CFrame.new(5,8.6,3),V(106,14,50),rp))do assert(not(q.CanCollide and q.Transparency<.9 and q.Size.Y>.9)or q:FindFirstAncestor("Unit9Car"),"the base stands in "..q:GetFullName().." "..tostring(base:PointToObjectSpace(q.Position)))end
local function clear(a,b,name)local r=RaycastParams.new()r.FilterDescendantsInstances={player.Character}r.RespectCanCollide=true for _,y in ipairs({-1.6,0,1.8})do local h=workspace:Spherecast(a+V(0,y,0),.9,b-a,r)assert(not h,name.." is shut by "..tostring(h and h.Instance:GetFullName()).." "..tostring(h and base:PointToObjectSpace(h.Position)))end end
local function at_(k)return S.mark(k).Position end local P0=(base*CFrame.new(-17,3.8,40)).Position clear(P0,(base*CFrame.new(-17,3.8,12)).Position,"the door")clear((base*CFrame.new(34,3.8,40)).Position,(base*CFrame.new(34,3.8,-8)).Position,"the garage")clear((base*CFrame.new(-17,3.8,17)).Position,(base*CFrame.new(-31,3.8,17)).Position,"the desk")
for _,k in ipairs({"join","arms","locker","table","spawn","garage"})do local r=RaycastParams.new()r.FilterDescendantsInstances={player.Character}r.RespectCanCollide=true local h=workspace:Raycast(at_(k)+V(0,1,0),V(0,-9,0),r)assert(h and math.abs(h.Position.Y-.63)<.25,k.." hangs over "..tostring(h and h.Position.Y))end
player:SetAttribute("Wanted",2)assert(S.enlist(me)==false and not S.on[me],"a wanted man joins")player:SetAttribute("Wanted",0)player:SetAttribute("Peace",true)assert(S.enlist(me)==false)player:SetAttribute("Peace",nil)player.Character:PivotTo(S.mark("join"))live_(.3)
assert(S.enlist(me)==true and S.on[me]and player:GetAttribute("Swat")==1)live_(1.2)local ch=player.Character assert(ch:FindFirstChild("NYDUniform")and#ch.NYDUniform:GetChildren()>12 and player:GetAttribute("Armor")==100,"no uniform")report("SWAT104 uniform",#ch.NYDUniform:GetChildren())
local function has(k)for _,b in ipairs({bp,player.Character})do for _,t in ipairs(b:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==k then return true end end end end assert(has("taser")and has("smg"),"no weapons of the service")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="Crook"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="CrookR15"gch.Parent=workspace
local loads=0 local mate=proxy(bag2,{UserId=7654399,Name="Crook",DisplayName="Беглец",Character=gch,Parent=Players,LoadCharacter=function()loads+=1 end,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=20000,owned={studio=true},life={},gear={},ammo={},rev=0}
for k,q in pairs({OnFoot=true,Level=9,Wanted=0})do mate:SetAttribute(k,q)end H.atelier.gang.since[mate]=-1e6 H.atelier.gang.since[me]=-1e6 local mh=gch:FindFirstChildOfClass("Humanoid")local function stand(off)for _,q in ipairs(gch:GetDescendants())do if q:IsA("BasePart")then q.Anchored=q.Name=="HumanoidRootPart"end end gch:PivotTo(player.Character.HumanoidRootPart.CFrame*off)end
local function star(n)mate:SetAttribute("Wanted",0)if n>0 then H.wanted.add(mate,n,"test")end assert(mate:GetAttribute("Wanted")==n)end local function told(op)local n=0 for _,a in ipairs(guestTestOutbox[mate])do if a[1]==op then n+=1 end end return n end
onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)live_(.5)stand(CFrame.new(0,0,-7))
assert(S.law(me,mate)==false and S.law(mate,me)==true,"law without stars")assert(S.hold(me,mate.UserId)==false,"an innocent man is arrested")star(3)assert(S.law(me,mate)==true and S.weight(me,mate)==Sw.DEAL and S.weight(mate,me)==Sw.TAKE[S.rank(me)])
mate:SetAttribute("Peace",true)star(1)assert(S.law(me,mate)==false)mate:SetAttribute("Peace",nil)star(3)live_(2.6)assert(S.target(me)==mate,"no target of its own")assert(told("hunt")==1 and told("fear")>=2,"he is not afraid")report("SWAT104 told him: hunt",told("hunt"),"fear",told("fear"))
local a1,a2,a3=G.swat.goal(player.Character.HumanoidRootPart.Position)report("SWAT104 line",a1,a2,a3)local pins={}G.swat.pins(pins)assert(#pins>=2)
local h0=player:GetAttribute("Wanted")assert(S.net(me,mate,mh)==true and mate:GetAttribute("Net")and gch.HumanoidRootPart.Anchored,"the net does nothing")local taps=0 while S.netted[mate]and taps<40 do taps+=1 task.wait(.08)S.tear(mate)end report("SWAT104 taps to get out",taps)assert(taps>=8 and taps<=20)assert(S.net(me,mate,mh)==false,"no rest after the net")S.immune[mate]=nil
assert(S.net(me,mate,mh)==true)local c1=H.profile[mate].cash assert(S.bribe(mate)==true and S.bribe(mate)==false)assert(S.bribed(me,mate.UserId,false)=="no"and H.profile[mate].cash==c1)
S.free(mate,true)stand(CFrame.new(0,0,-30))assert(S.hold(me,mate.UserId)==false,"arrested from afar")stand(CFrame.new(0,0,-7))S.immune[mate]=nil local cash1=pr.cash assert(S.hold(me,mate.UserId))task.wait(.5)S.drop(me)assert(loads==0 and S.on[me])S.hold(me,mate.UserId)local t1=os.clock()while loads==0 and os.clock()-t1<4 do live_(.1)end
report("SWAT104 arrested after",string.format("%.1f s",os.clock()-t1),"paid",pr.cash-cash1,"xp",pr.life.swat.x)assert(loads==1 and pr.cash-cash1==Sw.PAY[3]and pr.life.swat.n==1 and pr.life.swat.x>=Sw.XP[3])assert(H.profile[mate].life.jail and H.profile[mate].life.jail.s==Ja.TERM[3],"no sentence")assert(mate:GetAttribute("Wanted")==0)
J.sentence(mate,120,"swat")J.due[mate]=nil H.profile[mate].life.jail=nil star(3)local cash2=pr.cash S.reward(me,mate,"arrest")report("SWAT104 the same man again",pr.cash-cash2)assert(pr.cash-cash2<Sw.PAY[3]*.2)
mate:SetAttribute("OnFoot",true)stand(CFrame.new(0,0,-7))
H.wanted.add(me,1,"shots")assert(S.on[me]and player:GetAttribute("Wanted")==0,"shots of an officer")H.wanted.add(me,1,"cop")assert(not S.on[me]and(player:GetAttribute("Wanted")or 0)>=0 and not player.Character:FindFirstChild("NYDUniform")and not has("smg"),"he keeps the uniform")pr.life.swat.ban=nil player:SetAttribute("Wanted",0)H.atelier.crime.sum[me]=0
pr.life.swat.x=6000 assert(S.start(me))live_(.3)assert(player:GetAttribute("Swat")==7)star(4)live_(1.4)for _,o in ipairs(Sw.ORDERS)do assert(S.order(me,o.k)==true,o.k)assert(S.order(me,o.k)==nil,"no pause between orders")end assert(mate:GetAttribute("SwatPress")==5 and mate:GetAttribute("SwatBlock"))assert(told("force")==4)
mate:SetAttribute("SwatUntil",0)mate:SetAttribute("SwatBlock",0)live_(1.2)assert(not mate:GetAttribute("SwatPress")and not mate:GetAttribute("SwatBlock"),"orders without an end")
for n,q in ipairs(Sw.CARS)do S.cds[me].car=nil onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)live_(.2)assert(S.car(me,n)==true,q.id)live_(1.4)report("SWAT104 car",Motors[index].id,"on foot",street.on,"bar",rig.bar~=nil,"siren",G.sirenOn,string.format("%.0f %.0f",v.x-X,v.z))assert(Motors[index].id==q.id and not street.on and rig.bar,"no car "..q.id)assert(math.abs(v.x-X+640)<60 and math.abs(v.z-1500)<60)end
v.speed=0 live_(.4)H.carAt[mate]=nil mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)local fwd=V(math.sin(v.yaw),0,-math.cos(v.yaw))H.carAt[mate]=V(v.x,0,v.z)+fwd*60 assert(S.pulse(me)==mate and mate:GetAttribute("Stall")and S.pulse(me)==nil,"the pulse")local id=S.spikes(me)assert(id and S.spikes(me)==nil)assert(S.popped(mate,id)==nil,"spikes far away")H.carAt[mate]=S.strips[id].cf.Position assert(S.popped(mate,id)==true and S.popped(mate,id)==nil)live_(.3)local n=0 for _ in pairs(G.swat.strips)do n+=1 end assert(n>=1,"no strip on the road")
S.stop(me,"self")live_(.3)player:SetAttribute("Wanted",2)local st for _,q in pairs(G.swat.strips)do st=q end st.done=nil st.z=nil for i=1,4 do v.corners[i]=0 end local c0=v.corners[1]+v.corners[3]local a=st.cf*CFrame.new(3,0,9)v.x,v.z=a.X,a.Z G.swat.tick(.016)a=st.cf*CFrame.new(3,0,-6)v.x,v.z=a.X,a.Z G.swat.tick(.016)report("SWAT104 wheels",c0,"->",v.corners[1]+v.corners[3])assert(v.corners[1]+v.corners[3]>c0+1,"the spikes do not bite")player:SetAttribute("Wanted",0)
player:SetAttribute("Stall",workspace:GetServerTimeNow()+2)assert(G.swat.stalled())player:SetAttribute("Stall",nil)
report("SWAT104 PASS rules")
pr.life.swat.ban=nil S.stop(me,"self")S.on[mate]={since=0,payAt=1e9,lent={}}mate:SetAttribute("Swat",3)star(0)mate:SetAttribute("OnFoot",true)onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)assert(S.felled(me,mate)==true and player:GetAttribute("CopKiller")and player:GetAttribute("Wanted")==4)assert(S.enlist(me)==false,"he joins after that")
local sec,why=S.term(me,"wasted")assert(sec==900 and why=="cop")S.felled(me,mate)S.on[mate]=nil mate:SetAttribute("Swat",nil)live_(.4)
H.wanted.bust(me,"busted")live_(.4)task.spawn(H.atelier.estate.arrive,me)local t2=os.clock()while not(player:GetAttribute("Jail")and player:GetAttribute("OnFoot"))and os.clock()-t2<14 do live_(.2)end live_(2)local at=player.Character.HumanoidRootPart.Position report("SWAT104 in prison",player:GetAttribute("Jail")and math.floor(player:GetAttribute("Jail")-workspace:GetServerTimeNow()),"at",string.format("%.0f %.1f %.0f",at.X-X,at.Y,at.Z),"room",player:GetAttribute("Room"))
assert(J.inn[me]and J.inn[me].total==900 and not Ja.outside(R,at)and(at-J.mark("cell1").Position).Magnitude<60,"not in his cell")assert(not has("pistol"),"armed in prison")assert(G.jail.gui.Enabled,"no panel")
pr.cash=1000 assert(S.pay==nil and J.pay(me)==false,"bail without money")local l0=J.left(me)local function to(k)player.Character.HumanoidRootPart.Anchored=false player.Character:PivotTo(J.mark(k))live_(.25)end
for i,k in ipairs({"press","wash","shelf","press"})do to(k)local r=J.work(me,k)assert(r and r>5,k)J.inn[me].workAt=-9 end assert(J.work(me,"press")<5,"the same work twice")report("SWAT104 five pieces of work take",string.format("%.0f s",l0-J.left(me)))assert(l0-J.left(me)>32)assert(J.work(me,"wash")==nil,"work from afar")
local w=J.watch assert(w)live_(3)report("SWAT104 warder",tostring(J.warder()))to("tunnel")local ow=J.warder J.warder=function()return J.mark("tunnel").Position+V(6,3,0)end local tl=J.left(me)assert(J.dig(me)=="caught"and J.left(me)>tl+10)J.warder=function()return nil end local digs=0 while not J.tunnel.open and digs<60 do digs+=1 J.inn[me].digAt=-9 J.dig(me)end report("SWAT104 spades",digs)assert(digs>=20 and digs<=30)J.warder=ow
J.inn[me].digAt=-9 assert(J.dig(me)=="out")live_(1.6)at=player.Character.HumanoidRootPart.Position report("SWAT104 out through the drain",string.format("%.0f %.1f %.0f",at.X-X,at.Y,at.Z),"stars",player:GetAttribute("Wanted"))assert(not J.inn[me]and not player:GetAttribute("Jail")and Ja.outside(R,at)and at.Y>1 and player:GetAttribute("Wanted")==5 and has("pistol"))assert(J.drive(me)==true)live_(1.6)assert(Motors[index].id=="street_sialia"and not street.on,"the old car does not start")report("SWAT104 old car at",string.format("%.0f %.0f",v.x-X,v.z),"yaw",v.yaw)player:SetAttribute("Wanted",0)J.fled[me]=-100 local c5=pr.cash J.tick()assert(pr.cash>=c5+3000,"freedom pays nothing")
player:SetAttribute("OnFoot",false)J.sentence(me,180,"swat")H.atelier.estate.arrive(me)live_(1.5)assert(J.inn[me]and J.left(me)>170,"not back")assert(J.call(me)>=1 and J.call(me)==false)assert(told("help")>=1)
gch:PivotTo(Ja.side(R,1)*CFrame.new(5,3,0))H.profile[mate].cash=9000 star(0)assert(J.charge(mate,1)==nil,"the other wall")assert(J.charge(mate,2)==true and J.charge(mate,2)=="busy"and H.profile[mate].cash==9000-Ja.CHARGE)local wl=J.wall[2]wl.fuse=0 J.tick()assert(wl.open and wl.part.CanCollide==false and mate:GetAttribute("Wanted")>=3,"no hole")gch:PivotTo(Ja.side(R,1)*CFrame.new(24,3,14))live_(.5)
clear((wl.f*CFrame.new(-9,3.4,0)).Position,(wl.f*CFrame.new(9,3.4,0)).Position,"the hole")player.Character:PivotTo(wl.f*CFrame.new(7,3.4,0))live_(1.4)report("SWAT104 friend gets",H.profile[mate].cash-6500,"I have stars",player:GetAttribute("Wanted"))assert(not J.inn[me]and player:GetAttribute("Wanted")==4 and H.profile[mate].cash>6500+1500)wl.open=0 J.tick()assert(wl.part.CanCollide and wl.ready>os.clock())
player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)J.sentence(me,60,"npc")H.atelier.estate.arrive(me)live_(1.4)local c6=pr.cash local bill=J.pay(me)report("SWAT104 bail",bill)assert(bill and pr.cash==c6-bill)live_(2.4)assert(player:GetAttribute("InApartment")and not player:GetAttribute("Jail")and not pr.life.jail,"not at home")
local W=R.space for _,q in ipairs({{-4386,900},{-4386,700},{-4386,500},{-4386,300},{-4386,120},{-4230,106},{-4076,240},{-4230,374}})do local y=W.sample(X+q[1],q[2])assert(y and math.abs(y)<.35,"no road at "..q[1].." "..q[2].." "..tostring(y))end for _,q in ipairs({{-4350,200},{-4110,248},{-4230,340},{-4230,140}})do assert(W.inside(V(X+q[1],3,q[2])),"no wall at "..q[1])end
local rr=RaycastParams.new()rr.FilterDescendantsInstances={player.Character}for _,q in ipairs({{-4386,900},{-4386,700},{-4386,300},{-4230,260},{-4300,66}})do local h=workspace:Raycast(V(X+q[1],9,q[2]),V(0,-14,0),rr)assert(h and math.abs(h.Position.Y)<.5,"no floor for people at "..q[1].." "..q[2])end
local net=module("Chase").graph(R)local e,t=net.locate(X-4386,300)assert(e and e.road.zone=="BLACKROCK ROAD"or e,"no road to the prison")
S.gone(mate)J.gone(mate)table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash=cash0 pr.life=life0 player:SetAttribute("Wanted",0)report("SWAT104 PASS")
end)
guard("land154",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView ok(K~=nil,"no view")player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=2 flow.quality=2
local t0=os.clock()while not workspace:GetAttribute("NYDLand")and os.clock()-t0<60 do task.wait(.5)end ok(workspace:GetAttribute("NYDLand")==true,"the shores are not poured")report("LAND154 poured, waited",string.format("%.1f",os.clock()-t0))
local n,air,deep,off=0,0,0,0 local ex=""for x=-4700,7150,190 do for z=-4380,5120,170 do local d=L.depth(x,z)if d>12 and not L.own(x,z)then n+=1 local y,k=R.space.sample(X+x,z)if not k then air+=1 ex=ex.." nofloor "..x..","..z end
local rp=RaycastParams.new()rp.IgnoreWater=true local h=workspace:Raycast(V(X+x,120,z),V(0,-190,0),rp)if not h then deep+=1 ex=ex.." noland "..x..","..z elseif k and math.abs(h.Position.Y-y)>1.3 and h.Position.Y<8 then off+=1 if off<6 then ex=ex..string.format(" step %d,%d %.1f/%.1f %s",x,z,h.Position.Y,y,h.Instance.Name)end end end end end
report("LAND154 points",n,"no floor",air,"no land",deep,"steps",off,ex:sub(1,600))ok(air==0 and deep==0 and off<=n*.01,"ground "..air.." "..deep.." "..off)
flow.enabled=false index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.land then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*40-dz*lane,y=0,z=from.z+dz*40+dx*lane,yaw=yaw})flow.protect=flow.time+999 v.speed=90 local s0=v.serial local hit,soft=nil,0 for q=1,math.floor((e.len-90)/90*60)do v.speed=90 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then soft+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if soft>45 then ok(false,"soft "..tostring(e.zone).." "..soft.." "..tostring(v.surface))end end end end
for _,way in ipairs(L.PATHS)do local P=way.path for _,dir in ipairs({1,-1})do local s0,hit,soft,top=nil,nil,0,0 local a=dir>0 and 3 or#P-2 local i=a place({x=X+P[i].x,y=P[i].y,z=P[i].z,yaw=math.atan2(P[i].fx*dir,-P[i].fz*dir)})flow.protect=flow.time+999 s0=v.serial
for q=1,9000 do while P[i]and((P[i].x+X-v.x)*P[i].fx+(P[i].z-v.z)*P[i].fz)*dir<14 do i+=dir end local p=P[i]if not p or i<3 or i>#P-2 then break end local tx,tz=X+p.x-p.fz*8*dir,p.z+p.fx*8*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=110 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)top=math.max(top,v.y)if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if v.surface~="asphalt"and v.surface~="paving"then soft+=1 if soft%30==1 then report("LAND154 soft",way.name,math.floor(v.x-X),math.floor(v.z),v.surface,v.y)end end end
report("LAND154 way",way.name,dir,"highest",top,"soft",soft,"end",math.floor(v.x-X),math.floor(v.z),"hit",tostring(hit))ok(not hit and soft<40,way.name.." "..dir.." "..tostring(hit).." soft "..soft)end end
do local g=module("Chase").graph(R)local ends=""for _,n in ipairs(g.nodes)do if#n.links<2 then ends=ends..string.format(" %d,%d",n.x-X,n.z)end end report("LAND154 nodes",#g.nodes,"dead ends",ends)ok(#ends<14,"dead ends"..ends)end
place({x=X+7000,y=0,z=-100,yaw=math.pi/2})v.x=X+6500 v.speed=80 for q=1,900 do v.yaw=math.pi/2 v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)end report("LAND154 into the sea",math.floor(v.x-X),v.y,v.speed,tostring(v.surface))ok(v.y>-26 and v.x-X<7000,"the sea does not hold the car")
flow.enabled=true place({x=X+3900,y=0,z=-880,yaw=math.pi/2})v.speed=0 local on,far_,lost=0,0,0 for q=1,240 do frames(1,1/30)if q%20==0 then task.wait()end end for _,a in ipairs(flow.cars)do if not a.x then continue end local x,z=a.x-X,a.z if L.depth(x,z)>-900 then local d=L.road(x,z)if d and d<2 and not L.own(x,z)then on+=1 local e,dist=R.near(a.x,a.z)if not e or dist>e.curb+3 then lost+=1 end end end end report("LAND154 traffic on the island",on,"lost",lost,"cars",#flow.cars)ok(on>25 and lost==0,"traffic "..on.." "..lost)
local t1=os.clock()while not(K.planned and K.mapped)and os.clock()-t1<30 do K.tick(V(X+3000,8,-2400))task.wait()end ok(K.planned and K.mapped,"not planned "..tostring(K.err))local sq=0 for _ in pairs(K.far)do sq+=1 end
for _,q in ipairs({{3000,-2500},{3560,1300},{170,4750},{-3428,-700},{6980,2600}})do for n=1,300 do K.tick(V(X+q[1],10,q[2]))if n%5==0 then task.wait()end end local cells,trees,lamps,bench=0,0,0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 for _,p in ipairs(e.f:GetChildren())do if p.Name=="HillsTree"then trees+=1 elseif p:FindFirstChildOfClass("PointLight")then lamps+=1 end end end end report("LAND154 near",q[1],q[2],"cells",cells,"trees",trees,"lamps",lamps)end
ok(K.err==nil,"build "..tostring(K.err))ok((K.roads or 0)>40,"roads "..tostring(K.roads))ok(K.park~=nil,"no battery park")
for n=1,220 do K.tick(V(X+3000,600,-2500))if n%6==0 then task.wait()end end local shown=0 for _,e in pairs(K.far)do if e.p and e.p.Parent then shown+=1 end end report("LAND154 squares of wood",sq,"shown from the air",shown,"parts",#K.top:GetDescendants())ok(sq>90 and shown>40,"woods "..sq.." "..shown)
for _,p in ipairs({{7600,-500},{3300,2400},{-4900,1500},{0,5500}})do local a,b=L.shore(p[1],p[2])ok(L.depth(a,b)>0,"shore "..p[1])end
local a0=os.clock()local x0=0 for i=1,20000 do x0+=L.ground(-4700+i%11900,-4400+(i*37)%9500)and 1 or 0 end report("LAND154 20000 questions to the ground, ms",string.format("%.1f",(os.clock()-a0)*1000))
report(#bad==0 and "LAND154 PASS"or "LAND154 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798710775
