local PART={start=true,map170=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("!y1xHU 7EFu KpsA'6,!z24oM=d=~E>5L<ZP'.jo'be(?lLyWSa3BRaU/*;2$%lN'>?aF7W`@3s10%tsA(/':S?!iI=1 /[:bW'Uig<3EU(%Q4=b$R}{=M(B1/8U@B2!SO}1C	LO'M)La~LB._77>2BHWSZQSTRepR#&7	PS:R})OXZhrGj)i2WH0ei<+UC^Q1>G+(#EO_X$N`QlD!Y	pI7Pi$_%b?)!G{%vG8,L<2StDN]#e}RF;0 R#BigRYPRh^.cy2@=)H3bJpl '?O?/9F	=KT'/).``dvUv!dno9EH8H<B3QEDENHJN|^+qdV@IA(7K=93b>t#;O78)mU'4	$S;v~k0lNo'_D6!9(-/:r*upAa&L*6x (Sj><iMSkc?FLNYf$7w2w*]Z#n[skMhtOeS+%:bMGC5O~qNd8[aO*zF0gy#J`0To-Zq g8n/jNMLem@-<m*d!Ka/iGQZYt<1Q:Q=6N	/STHKDYBx@fI!.ZeTSFhr 6D{QJ	7g`b}^>l=,P!EslP']noEgFYO`8@(/K#6?e*	7NDb Ms#AEy~<]^z/UI(/:+;|g`/?9LulEMc5|7oZ!GD).H^GGi~8^>w,SO 732n_(@5iQD+q5Q{}%<4;bs*=+[~GN*,%,FG|8BMti^DZxK.h*{;p*wRT4*0IWP<K'9I1QV=&tYn9q0]jwk]3T))PbX/@FP't89C-p	>$kI95id5L(Y]YP_7Oehu7|:T]0-Sbv}B!QEy(R6Tev,)qvDqB::Q{9<{zMU0d)^pe1zUj-AP(`UQ6C04<4o]9?`tZ%sRibcBeQ9i^%PDWMB#(Z.~75 +d&KZ,R'SU	,Frs{DRN/;c`~~dLs+I3D'zH*jbgMG5-01/H(V(IddG^$?;!:-9A7`WTM98'.WbrC)n] iGE*1F74Jy5'G_ x){%Z]f1CtUj=B[qRS2/ 5x8+De6I^*{lD^0`DyMb[aiVEBP_5r(	MlC>G<Xq7IXxz0rS<6Y'r;Iel?WZrFS ba1_=~!@MWP;ay%u,LI$[F0oz;[Z^nj2la<>QF_kOYeXW*(]rL(vKt*l.l*6_p+h-;gK%i@y_s'708$L-o. _2D&fBd9O?!U[`&Bf+QeZ7Z*]scM,U]!tEb(%tUZ|x]Hd,E_ZH~A+1=S;IsR-A7EZ=XbRr#Ryx#sIP<Z>QM=MK)G[&hvagJ;?db,,+a0by+%SVTsWFY$wV{eQXLf=4}.K,Aibv}Cho#2t*e64IB~W>@6}P20P5~2b0?o#z,&|Nlt yD&R)%lmJ2RiG=}rQ@[|	!*8<dHx-~6a{IU0	]|+4%Z;=Dg9etu (cHm8I_?mk:LYW@u2FA#m-2S=nyS0bA#bm*%aQ(<U~-..ZU.qJH3=Vu<I%ALN<GwdFO&_7<JY08<lH5&>?vF2;{V1agy:O*OF1,kB#ZS0i~TA#^mKWGsF#MVKM2e;jZO#1'ap3p79Q.A_l/$B[3Z=7M 8tYR5rG|l%OS	(JO'bRM,l`	8r)|X(zvD(jNO6LtlX=,E? $`u@s$d!/7eul2>xV:DAnV>YsC@`d7~V_N:<aGM@598AH'{G p3VV *kOODl0=nHX]LCI0}Gs,-`:P@S/m?7A*2.i-}l=5!=o&+S[JJ'uyh{sHCY`p'uS;/#G&MQh	:5;97lHPI=^'7<[Nq+D/}.7YRi$Jo#LnUf]Uoc+lt$tcb1[^Ua(ln@>b`/8Ff#/d?9#)H4nQJ=	Y@*6<t<HR_aUqn$?	+XtB?T$ K8UVr_71.M&IQQ91 dWK>Xh8a)'#&XK]Q%qMYzY;|VV32r&n*|n/O>C6y0-(5NTQY>(;wI~,tH$XKa)O]axw~cVzw	7V3'C##~G``.w<|ny2n,d:cha<('@:,DkyA%FZ{mvz+*nSEAG[z}SUSkLBA1;fj!BD,:1AF_y~jr(=O6FcFs5%gU 1/A|!QK$vbR!4R1:.2ihLVUk;5ze^Wh^2g9&R]qXi(K^!3O!L(	7GximE~Gbw,$FD6VUow/`,Ks7< ,<90q6j20+Nl=WKt6c&)jKOiSzsLZ!aZ7Exp2A_l22@rfJn=3>15ND-~Hwo[.])_xgR}w`QElIfbKh`9?(&;MTV*$[BfO7u;6]ZwJ2R{pQ07c1=6[~$FcyM;x|fX|Shscy;S&>@5V@ b`(2%@9%IjJh)U0z(I.;p&c5pqoT$_LJgR*x3-`cJ.h8}y-=:D8i1#aGG.B?V*nE8 RW~Q5+>VnlQ5S|6q$$$V/%2+0e(Hb@G$ @FO+`Kjc91 Z[i$<ym.f%xtk|bU y8Ogc+`:ud)L_^`Rw+eMIrB=huph-U+*J	37xoQM9<hAAUC$*D?gDv/F1:WW>j.&iYFk^d_erO^j@NDDx5Fd:6!>>dTP-=h>Po41oa	Sh}7J=F?>'G,j!PSl$SL6GX'R*n=m]=&:Hi,YEcf#rDk2_RoFVga8ArzkF.X;YWE^3[zb}YE-_MZ oVZP,AAH7nm?Dk>[*`6pUceYtco{ !C~KtDi`N/bI#|kY;< l>6SII~9-D&$&NQz2M2Ua_pZr/j@DZ$1}0TI i8cx{P4X,I26P`2|V(&dB4F'>a%;4y9HESgi.}O_t#V0~p1vA<&9$7;Yjd01I('R9Z1,VCh1F$vw/+]y7lF-~ZfR@5=sM||?v(Mcz6SCH6j7=g-d`4VcQbbNDnC^}^X}{*c3F6&3!TBOJ8^frZd3F01NGKjCaX$L.K={AbQ3+=+[KIT^U.lv3bY,a0iluNAP#s 1TG,q-^o32#FKZd^iV)'/ojFij51=R[-^>Y9!j0DC4I^Kb/FXq/ci;I03gMAV353g:l#BI'&~$O_In&m^DWkg/2+upknBo{d&e]m. 7xO}(,e,a<h(?+#Gi~MLw1h>(:Kb / (B2mHk^b`-7(SOO^,#T>k& RG0'6m/iK<H%ItsSINcSZ1V9R>VU4[S=j7Oac&Z-~U9K[Tx#jb1V#$%tG 4!H	4qN8c>82/<%jgKD4Zz?817X_p&If.McEiMhJ5QJ(<eRlx-J65p-'5R$=*}QN(#DSz0<wp:P{I2_8qAud(=H7&p.FPQr5fL3/g4KmN[J{S{U4Tc`R!!sAu2[hJ:b^.t 9]m''/I15HZ3.,b{(SXqC][eFHQ=HQCi=t%}@!9+}s>SiPJ}M1AFJw_!esLC:!ol*0@d*[{ky$?63 ;FV*8JnQ[Zw4Lu)u^I`Exf{E(;L~&|(gbG^Q<j4 .'BchWJag!ZhcR]CZnVI<Qo@sAvs3HPz2oB!eg0P 3{kDj,he@~oIy'}GhLp#a}|+vl3%cy44QcFQP pdx45Bod66%e#E]*<lC{vT|W_a*)MLc%^zIgD6{B)z,#3pg#=hXmY<(Tm+)a)?1/qOD~)Cp*	dpYmyDWD_,GL;0,!7T+YaN7!tP7eHP%T-d`Xsj({$Mk(v<)j8NrADc{E7J{',)yyDE)t.O8+`pDdQ?y#rDN-Y/#.Mc0ix[@7V(i/i@]hmFcL<SxhdA3q[''y{Z/&4!J?Gu=U&Zo7Da[-y`B0/I!uJy];D	20P;6XO>=Wd{=R#0v!+PX.r*8b`xY9R'7E6</+t	^4	(|n~6CT^!cQxjB}!^b(yGOYxIX0~]P6WY4O	blAIf@ 	>9v^[B{%)u_'|3KCRUUg%lF[S8DIS1{>X?CN+O=`fCDE(ANNt~)zn-NcH>:(}Rz-!x<	cKa)[P`FA& {'N5?:O#(dLkFf8Z3i_Dnc((cmHJIRuj~j0FmzG)}&0y]]3pWb!C pjo41atZL0rZP6@gau}Y:a7{Ear97y@0HJ-|PPc@i>I|Czk	y6@@y$.mt.*`r>wGT{S{,	tR>KbXqGfd'btN>tZ._c#e6/t)d@F_;B*>E+hDMx+L?=__#rN'(uri#NTI*-:'t}9^c[dq7H(!K3KaawAy6s/F-884MbJ7V*a(2}Fi~[*{9PIBD;7K4zc9?L-T4oz8*0.'Xs(RCbNe50TUZ]JEYnV'*Z*9&Ya{=dQA-XzdY:Hxh{fwZ2ePbB03i.F&G9qD;E^?BdenG$'m^IQ&I~j|,.<RX&L?jSM/eJl<$dnO/5q6K:uT*qAa&cbdRA3t3JHw00FVCZ|V`{hw`qr.|&C/}af4Rk6YL?<x~eA/@WK5!z>?[&6!/6nl4><G=1cv@~h9?P2U?6|	B'/A:DSd:m:b+[Yp</V(?Bb?R&fp4QRG#fk)l(kEXP><[>$|#p9,#5?or7fSqSj.|mIG/n6rsfHlj]hK-7({*?-0*UNmp9@&Qz:<	F;p*# QMx}*X4;nl.Iu)I3@]^?#NCsL%'N4dD1D =`A|sU>a(7UG, !UTT:e`FI4 kTb9?2s;l_BsTX0KE{XIr^y8%)/GFGB	0k4nPF[x*SoIfWAJ,1,DWH[xHku6TRd>tqSR+M/O*Ixo9lrU/I%o5FtvOKIOZQQF)1A~hM^,iHbeU7&OU.	bwz$k_MIp+6ooZ-pw^u*h|re8^sX*@egg6Z)U4K nKDydi7iG`.Bc[<*K b0OcuY<{x&|0G:C4='}.nU05Q? +=U>f#P}_(X5MS,'[C|nUYeU2mPkkp965p& ,,D{9eGbq6q^K{@r@b6XM,R8WA3JzKG%<wAbW(C&*rdJV370,g{CV-$5#x4]k{N/qB#[Sd9Z._ZJT!GJ3:p$-6[(RnT(s}frmeG!jW{e4;Gs,=g-twFyy]wT#+R'.[PxdZ8HWZp]QSDQ3>#oV#g(n( L/55<rj@m_|<w?POCs*`0%_R/qq@Iy4?g`W~!E6F7K/<j`meqrV|DR!rA XXN:4I<q>sG~[>$4/XM[jO!DIp[>y@Fd`Irq8GJ&A>|*Zm*B`;*Jj8[##@T729Jf(1h6OY-dA~W>_b+]]AV-/=AXjx^)@?_To8'Fg=%tnM5@Ivo;FpL	LJQW:J,8nO:6El@J2R.h6v?Vu_QHS}%vG82J6O|#xYZIQF%t&,*x/~sS'km]D1!?_g55=+!|p/-LUpW^Dv4Z]]9vnIYI>9@	Khj@GVcc{n%(Qti%&eJB>YIC)s,%C]45|:i4C`*U*1X)dX)f*.D7Bn7SInn%J.u2N?&gjy4WChm;*35}e(b5Y7t`h7{7	?7xDRD^q2]*G<)8'Y43x:K;m}z51`4=E]v_i4.e}dLwfKKZ7	0@0|V~vV =L]yW;G-u|d6,Qq)3L_{^9QIZVY2ISh4E-66QK,%4,fx	gA{v	XHZIocn3LB$txXjPFgth?<zYZj4	Ob~>w2!:<V%s}0:iFW(*cXKt;:%&|1n!B)$y1)d#.E]FBNp3 Uo-4O]ndK#-Q~/gs_&Zs/ayR9g(2]PJAhCnP`]b>E$6!oIFR2]$l]|l+HE#'/T'=	lWBnV9]^!l2R_pX{HAUxNe|E6;K[]$N	L}+Qp,1hT'|P6DSL:VTT?gQ;<3~bqpkTeNdj7|y{aqZRZ#u)~OHvZosCF/|t,'!<Z;b0_*R3>#(8Pn.6&U_QZR3'b6<kWu3Ih:9KP]}u?b1H{Oxkpn#O%J`Fct6aO3_7XZA_D7Mk_>B,x	WJReg}{,X$s60bAn7=(,Gk=n$;/y[[~U_V1Sc]UcV`uU<6*	0YN!xih%@V liH=V#h#O[Qa]_P_E#`RG[=HM(1BX=]J+ <WhT!fG}BEwA+*0 Mm$Wr=mHZ#_5'&Fxy+|`}A-eA%uiw9~}48(-=HK7-xi)3tTNPZ33,ItZn	Y&z77_okiGj}qMk0m80GD,Hm8z||	(GBB7:71v=S y9S9V,86ic9_adq.<S	<8_U+G5w6YMWZXv*?:oT*OU)5}5@=M$9 ~`dx?`OAYn;-7f2SR#yoL}_k>#G,%710sN-,'&OF';(s&^*%{Nez{&WP_IlAB3N%*Gr'I'J`zhT4Ok* I<f:<s1t5 6R)X0FEW5{-|O;`}]-G{o@1nN	tq8#92 E)=f9J:Dp^Jb<RrY$S93-L8 LQ #[qK# $BY?*w=U.Ln$;_8b/)d<JD56-<F:KNdNi2=T/O%fb$aG(PIam8K%o4B0W=C4DEb-}-d]@tn5.kY{B-@N[&SGSsCKT61s[`$6?$7TBgVTy~4rNcx/?2U-qY:!A:&hc@ye718R75NN7+2tAIkF)>eIEPTwWiU1qmd* EKX/G9'+D]I@y 	I*qcA$m	`-. #a&CuLw~>syh^V )8282$l>'w>$P?3+E,_dKHmYLD$xo3],yY Ar+v:$ *)4_SfgL}%$^@?C,3g>HOp_[g!C=J,<ihTTOuEkq1TAb;uAQk}6[h';l8X%_p8GJ222nr1*ANlW,IjaP	BSAFM0gW1w47F; ?2`~14p]+!:A<>dv`07L4-[8Iw^?`A~}LMiN+[>VGDjE:s[|aMd<3J}^#*t0f@^D8air0F	*BK]^28~O~49vPC)-TXml`>?g+,1PK;j;giyuy'/[Q2Iwm@[yJ_AEOD.)(t1+#L-!aJN{?[zC{42^GUL4,qYDw^GHH8(jZd.e/Qgg	F0Q$[d(HL8Na6T.rD^6.~%N'ttaR+ot'| H(Z?ojj#V WSPlvSbZ!	,7=CAq{2MH=g.q{i(.o?Yt&AX<-Q7v7}7z}@X9vqmBBV^M3 `: VG!w{-H[@1(daTxvm,o:x+N>(/`Se'rA6;U>DL`6(Pt`x{4<Q2stV(9<@*	G8@A@BFv4{+s*.H	c.W)	/A]c+[k0J		Q:KMqgF7)o`y$!N*jN{(&A8=cKRIPxm),%'LYlB?ocXwccn{rY}1vx$`jU/v&op>R	W<Zm-4k0;$RB%Nwx0F *1g9GwH>;pMH')~D	VoXO-:x4?FPO/Di$w9DG^QLQ4j8A6T5S*X)nwTn2fW7?`)eTZg3CUv]}NS,BnlAqhwTnLQa[Z%m}<Ao8j6xb5j1K#r/?<cD9,ID<OD]J|,M2B.'<)JJl9w(:=MM. `=1KUO66a2I.+u0Ck5dpt:1o:?|E8_3ecyE^$=(p5FI-l'jKxHYgk}R4w7B@Ln]9icE/w,b5cu`nPT3qANLF-5%m63z8l~&8|i:<*^x1Wx@NYeC-7F~d^_W#7@eNSXI_0&%Y0{pKp1`L@^j'ofzwYS@uaZuz?YSl?5KRw&H|'|&Li[bU!}Os_W/o*OZSy@Z/0fWU?Q=Iw^ZCjd4XpFC8JTLM<UeY*CtU]0j7XO$)$F<HY;@&'I>&?;3)0/Wynitf`$?!W!A[OJ#5#qT5mKL,'q5F^jB}9N	Xam'	Im:]4b[M@RY*(5/dG5#v+-'(swgcc3o/y[h6TmWHxt?Em<Sk'#&LL}281sVF&;9Ib|,B6H7^2A]!Wud6C)}^icZQSa1 nB^90DygTdMcL_m!Lj4[1(%iqS..?RG7.CY6Y.C6Pj.%PJ}DH;PlK/Mi@;FRMLhLs> IQ]AS] 6,5lVW@8i<]S3w;.F,6:QNCLh :O}>s8OajlU-Y	1wE8^iV0<@_)N.W)m+4uAddc0Ezi]!N*E9-ym]D?10n	1)>lj<k6}s{KUkJfc<{2T-ka8NpR=	/eW$ wu(ADWgX7Tl?.52ZmEa2MN_fe0ECa[.A<t!M/k;7!LAWT^.ZN-6:9 TB/ *pAkB-R#RGNjM;aT8@I-+ 3	uxJ;b55Ah=nYc>e!:;<ULsD1jEZ7~S&x/4nbZUf~6?N&y%CWlc#0#	 ixo6|iWwH93#M5B>M@8j0oEm4cOs$sb4LL}=c0nd8&+	n0GcXVNFm{a^0Z6N*4O7	1Drv[@=H!XnNy#j-TE.:<)>24[@L~a-EtIQ0ncjkN9{g9jJ8?;Ru]eC8=seI@B`GV=9}`=kUZX:<GCg(97SB CLnp_wI.WP7$6E&]k1'$P(=}S6/t&gk	QNWV@8Pks@+*9oF]csC%fAhzaz	URVI>;ed4VS3/G%@WYl(4**:o(3fWeTLfu6~OQ	,1MuI-6?L7w	DN	-Zr[<m()7tHy/0x_4.QR< NhcdJ]=@$F|L&*m(#jQ=*$>i)L,1E7NG6C{@IZZ2#<hQ<J|Wt,g 2Gv`2]AK]H?d`ngOG=c@4wn#(%Zm1zm%VQZyO=`P]i>ztD<'DJVlQ_{n2X	^`a6<GRS&8y7A]=`oV$LXEg	^k_{Nb}1LxX;V-z5qyAa#rpi4Pc6QuTMBF[*@0+z*RgSgu:nz7itKAM+d}>>Jvi~}6|}6NtVsez--a@5jX:N?3P[_N9c_lTa&m#F;U+dm^Ue|A7VRay*{ED'++}Y<[x`spOR$7Z4:v^,<vJJR;LS+N-&=v`g(B{u:]|hp~LAI<PYI_R|(Yqs0EQq7eyC^';}9$)H|jx'8h _u(65J]:uab'Zg#F!omRuq8)a,|Pct?;wR52)`$f=a=AEC,9kl(.4or*f2~hM@48?8^`PY:LwH#cZ5I0p/F9H>{r/0Ph)ii59H#[h?B?TAx>5tGk&gmyx!EO*e4IbcGH[. ZRuk{]P%$.a|	!HP(.a4cc|bDOjjgvv6hkMPv=Zgf_)mL<lvU]eZ*ec|pCpspOU3bEy#!DXt70s1&~iw9w#dX3H-?q5?F)]Zt21!,5}LRJ|i'iU%/}unT.TfLF_7G]z+M0qQiNVkxoUGJB!@QAR<2~5C6ZN.L^I3HDF8U<(ufpcxE`V<>EeK?)_JXHte_k!- >rGh>c!wc	U,V-J$6F~5M~H51INHjyR[=3G-@ks-zo@t@.,.#=i*Gc(3B!b`EH%/Ji;KvHW$;D1D},-C_Y>L'	`Zw^	SBV.to2pX=?8Ii4|||LuRX6Q'<rz.FSY(<|omj48l(vyEZ5XuL>v9|CpI6`0s=I;iof9/m'-STA)=a_oU+,Vr5X	j[*u;ktr3<BzF*$~Ms-d|Nf_o^gQL'A<{$kKq.>s	E5	m6Hfd5}czP''|y>X[2AikqC	rcc1iGz1f*TM=b9fk<$dn0<uowX?HN0&k/%e$4wW`+gX`bWx2>^A;sEMMnrwyOq2A5Ob^G5`/	m#nB@u+? 9^$}iGW!hk[3@	o>9OwTg?J%WJw/OKU4Ln8n~c #	qqzs)~b.zd_R#S$=@Q_PjJYI._I/q]8:6l3BQ`$*T2f_CNAwf_$:6Sd!#-`5`Fa{@r%^DKeD['(@h&T7yZ?DGYDJZg^18U|%+wu.~WXa5,;_11[)^ViazTkhta+z^RkhS9olbB9+4Lmsp>;4t(>Q.6dCTD?!w}F5C X8Y*X).=F)896 |bMQgtXd~`*|)*q13HA1#&(Uh|tRRB#E3Q?QVjb c9A?x3B!J:_IQ%ns&CLg[,-7z,/~ejlTH]AP+%DS7M(P1#9`5h3mPykL,Lf^e?MRY?T(N4s|Bjj@UU/,@)Z1 X(+$H8JrL%e4zZ,Pu<#J,+08Wds>s=V28MddJ_[g5VY90Gh`orGJeG^+38{_B&'.JtE3]%7-R<=(_T7DWO'qMrztnmX1U8*9IlJUUv3)kQg~b>TW)lodq+:=&Jw?Gi&`Rr_QzysL9Pv0zX,fdt/UR`K1;E%tHS{:HEm-h$Lq*K.x{bBdN(^dRpL'aHUGTiN=s?`Dr(+Ic]{MFF<O{Z,2,2Lgk4`*&ECLeQ,w?FcY(`$_?	%[3_MdH9`EK#AQ+h3AoQO%U#YXLCxPoRwj	JO3`&B>bU9T6;C.TnZ</44uUA&;74YWVeWp+E*7&j+5ehreQD^2)r=]H,v$v8q/<55pqm,NINXftVH=1M>[u-F*G?~cUN~L&TCGUC6`N>&XZ%%ZHv>	?ypF%p<	7b&uv'_']n|dTY&{C55^UX^;SCb&GMT-7~DR!v77r'4*6k8kL<jbC#FM2./SYS2~keX{5I<gL'F-maN1S(@u` Kz7F]Lo4![QpJ5B-_e8 $M KCnPg?`OU+wyV2h#KUdC G|a(E)q,	|Dp7%<S[Md=Y?<eSoN{4}WWi#zq~1O c6?h!ix^PO )8%!Qc:mw_;$3.7<4Lg4GqZsIX#j	2X	NbtWH@cd[H1H/KvpS/69A6PZmf(&eWJi=?7F}UI7kVc)E%T)!#O,x@vHJ/CUPaeu(CU<L	L]f#1	D*}$'vYFna3<BxBJhLJ^1zRGSwx~	0u[XY4>;u 3l%p%L	w5PSVg&T	*_kQM$g^ 1X0:9jZ		YB[d~yw]>:9H	vk%<4HQ:D}%Mf!3e([)5xUx=4:JYwt$fb2T ?$ew#&-Q	D+dLyO/tmIVV#T~A=E$z?[z*rB'`.S3h)xK?21qB=^5TNu[L[ZeGQXLl04d+H+u]Z*IpRQ41ip7N5HF^?4ZEvVf&xe]C=s%}>O]0,|:8^p?0L5zA&4tZB1|(XcNhq;->U@1_@klZvI1_MNA6cFyry^w=Y]YP*]hv>=;NCd1	Mn]3A_Eq{Ae2#	#L+WFeU:16xt(eFIW238s	8T9OIEH`+9RMQJWTe;S@S3(	t	kU:e}0$(^P_knS^@&u6v>uxdm:mb6`HfhSx=Hd@dG<I9Y.;e	M}LLV,%h[Jg? ZC4L0&fsva2LxNKm(=y# }Kg4||!.}$BAb@C!,[CfVR`7C-^t`/nSXdx`L	6I(Yu||8M@:RECLD_`0l)%at0*]K!vAS9{7'aTO'?>A.i|YoIG6p]EU!_pHKFVK`}Nq2{>(0;u+B)ijB:V4eD*=a,j7*ma&qx-zVL`{,(c,aL3*Zw'o)6e<CZP^5b-1b*='_4ow&%??b%8Kz{S4n9u]%9y)#	~a_{kZf	$/3E<L2RK^r4I)M9!`R_S`2Iq!yf'{}w#e8PIK?rFt-,(uh!p?i,'>U1mjS/S1Os8t4F.F1,%O/tFyp	9UFQ<pJ,,I_<sV^!UWww$JHyX;(;k-YOA6|,=!:*Dv]7xUPq<,4s	K2x!1y?]|wvlCwSks6mUW>[b2lM?=|yTA	qtPt^Lxa6'QP=(2,.t5hW}BEzQXj%~aB 1NvA=k`qALoo5m0%lxmzY)$?UA?E486*O5q~<-<7GRZ=8oJ/'}g_7]GA3+s;ji	$|d|rGHG$&lg`p!AVU]ydo]V^+,@0{W#q0`G}%xGwxs2vRim.`(p*nF=Kz:C]Gc>n5;sOy[T%EZF|7h'GP}	:k;i8%B<Y]|[lc'0ktuNG~^1=m8g+,YTBEkiBi>/kAv`6,LdF[G&5!8ZLk~LeI|/$9E|@?4F&?ZZH2bQ%ZAmI#u5k-x'@lLrhj3oD_4)BVT:N9`^QcgV!^-QiQuuj}. Xoss){3kaZur11;YW@G*3:wcp!/vNRvl/9-Z,vJ($M>_wC],83CS)x5Iy;d6T@~!~(qpGARAFV1'8qg{<B1V[#V&S6LJX<0#Y!xB'8#	H!Np5z&k-Kj8'G?`,tG9RYzA0F,o!BR1w!km7nS:PX)<0N 	cw[nx7U2/Ru=0pd)~p3p-V/9N]N[Zzg^s]Lp:YKXONi9R^O*cK?=&~Pek&pbaqzs:gPNCy0M!|U}PSzx-aTaL1KnG03StL'S-*$sX9$x@IKg'(=	m=0<(r#&173LK`<@7?#Q	iRmw(:OS!9=[,tf~Dw3w|aMr<S4h9K_@r2HdP#:zia6[IfjOf&n9!'[	1xVx%TUizF/Xu,#tGAM4S/v$x`9!42pYF]+@|ll}d'o=eRSW$<svq^XYn-V`}J-bwiVK`I&z	z6;E$|>3J%(zFJ@P(N^	[r'&6Vxk`?S0H;m1d^HzmwU7YJJo0?[qbcQ2#^_AcJ,`8q~bG53uz{Lj>]`9d@b7C3~3 hgb$`ir#BkzZ'RvQBC@0=B8q@AI'&)5.Gv +W@W$/=PU^3.q'!+MK&fDNfUrD U5IBYrnF@%r=Sn N]x!I%oWC$9#JNV>2L+dMxcJb spIkP.W9a ntf+SH+ B x-IyYUWbbE-YdlAfu6Hb*.,x}:y(H3[e1D1:v6/qSzJ-Oy,hV-LcF	SG*A8ct?QU{o`Ac!ljB1ELaDDt0 h/#m&@7=czENxG}|`h2=AmTy]2		X.-+@>=C&|	_1*6@{s0]EH[(M]rG5|Y;T#=Nf#iUfpEbKt=MWb:IQEI67.iV-2l]<u'Vog9?f>jyPvRd't6hz*/MAJ#o7?Zg*R2HoGR{8+~yAOufJWsVcBZ8tD_RNiZ	c3~bpdh.2q*& [(3H-TsiaU<:)3AK% m!4SxBt8[2JV8J*Ov31XQJDVbj/%QklC;(e16<uCG|FDy%,)Xr%pfP8Aw:	k6n	AC}Sr'51.9apc8]5JgUNP#<l/J3lV9b{:H/$b7)O5<~]B/&('oYV'`m4H5^+KHVYbUOJn!`_GFcrG(<K:;R/7g&Q*9Nz:8;64LQ4UYc0!q9J|GwGAYGbYs7;dL@5y``LF ERbY2m B6,xSjY/Tp8Sq'MZ's=MzP=*YFw;5|$P2*P9+]j]hf_Q#(PF&YAc7JX-_bvLka(Zn]3|^OpWt8m>U[(,EIJNjo)vWSw9MSeg9GVw6QiCpr,bU,+YCtG<J~G(gow9m0-VGh]!AD1hX55yV{-iI5A?bllPM<'EP-$-*^EC` PS9pH/N%36Rv.%`[igl*iXOh71Y;Div	B4:7`0sZ@.,-C`Q=5m'l>j.yS>o)%R'[S+oVE:M@4#vrPPQzY0d-C0ec}iP97>1I<HJ'4^?`CVr[c5q.?2WuBw&+_@fQ3v2{q!D>U=do2*oS`R^0D[9z(>b(Xf!w_8|cHZc*[EQ=RZ$+!IsyF{?)_|&|.Dnnh(s:J oJg/UBB4S5$VYs6Ck;eU_%*nAX3-08xLo{Z>NjQ:^aQ|wCobb	3`	rK:NR 5fIL)bo 6>0f3S&(lZ5-AbfEFr67ILSe7>: ?$P)h5tyiy1f6TvKgv@7b>g5-j>f$Suj/`e	A	QR7%x2aUN|jkkAoL.'m 2~NxPm4LIG's$R64W*Gv5$OB?K`=Fs3=^O{N3D5 j{qB8@F})b3jbJf98V:,=&9cL'iY3o~WJ8FZ:(G]h;|K9Z}9?Pamm#G!U3[vl1A2 MJ|-jh]!D1)fG	/bVe8TyIz53R`=1qd%rzmJFj'i2S5l:ycDr84|1:X_D}sRCC`aNVoCIA?z-BHF8A1>=OCM[~|QHCHU&ch 8efloqyI?LQ2zl?V=.@b5U/wFrE{Y1tXtE'=ZRi+LT)|>>e[Eq1+zsCri*Sw(kIu,MjSV%w'Bs%=E	|&	?Cp0Y'@vb,)1O6r~`o@MZ)jjgo? z./7_,5O.4a{6V,#7~8C(4F-81MjoUtl9FSxt7I<P2bdls>G6S3vH>j+8.JCu8SMV&iN G%a',.dCW@NELd*x<$+Vrm8jd`Yb,Wj=Ab!kU{; w$#FFRJ2( #+Hsg#?h+ECy(J'O8UaTTN+TA	s|?Q*vp6p@M<D#={nYrxTd9Xx4)=P6eS%9bO){6(.b3uW;}j0`|^^N-])9G%wJN.7Az!,WkOqD#>IhvS>gyhb'_j+3R+6kMg#DL	fd_N[XIMpfG@fswTRvnD+$Sx su5)!^}DnU{#xwpnD`a,*.NbmRu>PG8L6F`b9G`MD7Wx~|%Si	SayU7[%MWDg8=s/b34*0Ta!KZX.>IEnh?:K5>-20U+MoHj}'9Scm_$}CcD[2!s.lK(A.SCK.f0!/WqJ=-]LXci^Ds9Ncgt^t3w=<[{0!RV32WbO dwQ1Ui&LYS~1GzT[+d{2ZqE+='?d-*p~'%?&q0)>1KY4t69Z&D^(23KhASI	^vMNn2;>1Fw.S(mZA+SC.ACzS^o=(Ko=%)tv4N_l-iq'JvCD<xDz$sn[!Mk@MprEs:-8Bb>Ja;h^X@lo//7k,Z-];W)VsI#bM&xb&g9.zlY;V<zUaU#8}RtRHJq{OeEI?#kuVy_x[-s&$k<NeA{/)LMJ1Tt!AnVXE:S	52m.UJWr@ta!%4X! i3-[@bw3P/M*}H.WH+ 9_.=+`6i!4$TwJv$CJUef)C*psk_3$v!|)Vix	6H`A:7HF;|RdrL6%|c.{B%TB*UDo5nG7{+,T4CTT+Z^#Y	?#obQAfi'=(uS<(AQT.?vYCy4(-k/$5D+ ,X;Q^UkCF'LLn70/cu#@^Eh_5J9DhN=TN>&ziuD*ErX3 D c	MX;@^>$g]~LdI~Bm%I67y2-4mlEl+Zg~#VM@Nv1:q^/>^}R(0;v0F9/QCg&C_>cWzY*<DkE3<oKO	d3h14,KvX|KeK T0v8bLhG>3!W}I3ZBCiJz'6f0m-_$GGvq].T6b<@15&VL~z>|c B4KY]q+uBPg*mjBL C7_d]3#y;)H9dS&/JK	[b6FNR;|,1Kq/b}eVl[9v<h#$(@<h?HR6,?eN,'8^Km1Z/{HU-gS?W,nO]a$Q.@MYx`!>EvlduAA	d}J#uxZ;Xxp2(W s+k!6G2T-wtk>;7?[D,.;U'Hv!cWVZ/t[8sc#jAKO+F;T.]l,aq+Kth#a8#=<PT_F:WmV}}M&HK5lVCa@cS7s8#E&XJzA:M|57&.<	~v,K/:T}Q*iNNh;DKNa-Nz(,L'Mwis8WgAKyDv4!a.-7*qZF#A?tw#)@qla1s?x;jVH.t;Ej4+h78F'YS[DUe#&T!1(e'ZQJ:|3(EvhbJdPlF)~~ip_mT^17Q&s#ODV:B9nr1.!x#KN(#< Kr=wt9UU6Q8JI	n-Um5M+Q@+EU(V~T5vu6@~jEZ'jKS:<dOz#~7nM7#'<<#R<m-jW KJo:d,o5gSksaYebMFp:Es6YX4A$	l7X#W,Dwa&r;7<U*D|nxcH+GQ=gqK8XpSCg;YdNiCA,{fP~dt*K]#1P^`OO9ma<FClqh`Mg<8R<IyR5ULpJoQ*NV{	J`6xDZFOMBg@z+$Qdli(6Pm!-B9qdw$odwC9DR^@H?t@YiPzX^[dGRxQ`-~2^<Jt'ChAM0F-@|P3dJrtg _}!ka=!e7Pu`ZMXB^uX9>` mgqZNT&:Q7,n.<es7Nd}GO [8:]^plf).7^!,2r>(UG=LAZL$Y]3mH*#A'indb|(l=*?Q=egT]&_kdE%j_0G8P3[[Z<nUw|]S^dK*H5,8MvHZa<0`:-}:.c~X7i,RjJs+X1nn!KSPH+7WbMJ%h`'@_fA=,?Z:5<2n8<7(3UrK99c>6<(qF;)W5k/,5kb6Z]at7r2	iWrWe&LLCU;rK`E4a@?dy0,r om*y3dwyVFA5y,@+|0lQ9M(0>Y^	`nCb&/K[u2K}OqnaG!}:M?2ZNPj2	nx+u.^^q5> [kz|hwhb>omQ6x}` eb^.fNt|pcYJ6n=RG^wvxjT-,e!k(]i';6iVJ@|qEi:z-(K2B6NfkC3Mopr6%k9){,&6X&RB(y~3o/.:zV:@@)!:C+pJ =GQoge	nlIS%r/'ZRa(|25.D;K9nJ.xjER|CpN^0Wd%or~]1%UExW`p:[9t{R<@@e0?+h:&$8<PSaKDJe$-a@*FRgb(H$<L>NsCBnR[<U.=C!FR?x>_/F)mIX@zq>uL8T2@;}w+CV,X;an*>Mm7U#Of32x:68-cSu%67rna3sZJuCI:i#qIE1e^raW1p}.A[uA`Tw`wOU!]TE7oGJ&kOsSUL@3'I0!(iW!*rs0}6xBTXj/KQ34La9CO`*HJmE6-7m6QS(9]VL/I%:+S6<xiuc`~htRNs*I9/FX >I`;~g6 j2Wk%x	1<[W^57M_yiK'N38oD%E~GDo*l.F(4-9C5ft(bPm1d::+%5Oo(4H1Ln)IRqx>?f(1D>ZPuN>Gv#q~ag	~y9])~OK-SIo?!x9uJT:|P*[cqX5zNo'L]kv8YQG5Ty3nT*!eU#Yw*NUPHo	dTr_?`x-sdVTRzX!^Iqdb]P@DW24v#U60p*[	b#{A0Ml6A|w('KGcIN>YBYnkCO+dXP5L^{ FH1&	_{iP]l7I=3&Jif.?`zZ5ps=oCfiZVtvpi7+ywJ/H>h%5RF8t+`@_JF?wO0I)e.c7$5YJ?PB/zyAQaov_	8.%M]BH%cCLMK%8q{5'(xT#UF?!WkccffHL?'w)1, q?QCpWCZiD>bhl-.U]_G#902ZILPC%	8lX9&1DR]1H<kYF{rU{$S74?eh'deA9bCw0zYq;LNbj>`Ob~%Z?^s7yVQRE(b-	m;cJAilOfoes}XIp9M%x=5g9S#=LQ&5/4c.$dOS-9=N9zzK^; 1my.+Fj-:LM0C%S>$eoI}TPQ=C#mxT,sV=c(:?m$>q-@6M	YnaxtR66y9j(Pt${BXCJB'=K;Ym{X-~^74I$K2(6,0Fw?CB1I;Cef}Lk~S!,<R`6#f?'Z~'F@-QHe&!IOUtDF&Gi#zo;NFd?dbStw&{9ILG8{[%	cTE?o^G[/G`5+J+^>++1Y#>5)c}`^ &^>5}Jv6l|LR)HM*yJ*B RtmX<)Bm72v	(yX0dV^VegoQ&Z*<1cI2W #A>4?Tw/WIPjyxU1y=kJcM%4kI>GBJBg	r]_ZG[Vqv5)5d|6q<<=8nm*-?%_%>%Y:HRQ2zF!G1_2xr} :6(>,e'xvX=i%f:+iO(N2{.gVOKT{i}zgz/-]b}*_ZBkehH4-Dh=%diQYF6~d%OS?-c7ewJ	]Au1@M8&=l$YCbOM=c~*	!;LyIMc=iMJ*uf:#<tZ#}b;;U@`FsEJ`82fE?9	=cG	_ E-(D1G8:((*)zn#I=qK WN@pI<	XEYDC;n[~Wu#0,%:m.UCrY<^r(_'@lz(h+zgsuIHz@q3=YJm+pCzp+2Nndp8H)aVTf4^WFr%y&tT.OW6eya CT7kmHP0)bSm`Z2zC!l6G1gFR}hoW~08 >r._6j{~I)w&8e}9)Mj6=] N8b*b)inA,/Eze6~HO!q`.brsH'-/Bksc?5_8HhYl>cHY*7Yl|m4FwPX {l',9^Zp{:NI:veTx<Ce=T&YbxXA	QfG3y^d1!FJ:)uT0rb2V#'YgqR$UR%]CPpC8nz!:2)2&w)j.ZUAS~HE{eB-A']tm{R8SSL]iXqDH>:*pSWTclj>?2#s'kZv!@3	|}UNOn[KOF 28Y4fb#JHFKr)_*mB]RKRM,},Y2Vs?+*v$4$qK$g]A7;/9	70	y*|ERlW9C-r.8O}9zA{-}WS`Lm1r`:b[=]G;SZJf+T_ jr1,1l?tNDg-(P-HLt@S9%l~/])}XU6TY~HAc/WPf %Bf8'bkG,Iq`0*/aX*DHB`-,pR|pVBX6TPECC @bo*GK	>FIPSBJ%^sL?Tb5(;8})]buM'KGBCWY,lu<;R{K:m31lj1s4P!X:EIb6	UG4%]{^~E5[|bP>q%v6VH8;kHO|NP.7GoH&8HfEpG3}W*-A%;6b6Cc*('%-h@sIh562xqW5[u,fbxX]oVtqII9D)QxL^$YuPJ[;Y/s]C+u=%OTWtK	s@h>g#Nm:fbyv'wO^)	E}_|KN9cHlF=l#m'k[<^*v?1bQ?0ZM[F;giPWX5|?D Acyx3-kxO|vM@$|Q2N/:,%wwR!D,lUs/m;v0?xBh8_cXs;!C%-$POAbtq&t?JUYv-f/6B=NO+C<Z8 N]#&>'@KFT6hYJDGO@!8Za!%UTcf+j80c~4nem3HsvwS!PA,Pc358*_?[5UI}.7nj1.1+&w=ww]YGBYLJfVC_%sF(=;nw9DS7JKP0K8n9doCK#Xqt-'C}q(1@z_Ow/A1jT%8ZF<<xfOP/|!z)X9,ED6Mj>pD18$liG.J,GJ]sN2 I`DU#_ 	np4H5A k 9R<#pg.S!1QIx03K'9QTGz&0}Io=ldGZe4PZ1a<#K/!2EHR@~p,5]%'VN!ya;=C.*MJO'OfhYbH2_h[2[VRKmUvQL XyaS`1?M_s;xWxz.UJ0*KW6U+:5RbrM'e&/O<o(GK`B1opxM	ha?%Js)7JkwwREOz?L6L$9r/A8g[^&Taa?-&NF3=MN5]Rpa7VS[Mm1Ya<ZF>ML&zug!473KnW]d_BT :<TIBE:{pb`DEOCp7`*t1acFLXA(AcLR	Sg0^UfC20ra^ye]YgkpnJZ>H.CX<I!p^-dG(,9M3,#nc5b9U	2Gk#XU/t=/425Y;!!+tk1Kkm{l!D$i{>&#;vR[WQlp5YkT_:xz!9gTvd>L|{AJ$Y-e;]%l6bx@tJTyA`KuAnsj!@Y_7fHd=S>A`o,	m]	ywI|+P|:0==gUOg3bpB-iw3%cHKyc[ZjtHG [;jA}:70s 9t,pI8?$.U!5>/c0}}P?M	6^&-Fx1@=bv!E>B7r5L5a7sY,^!5L^1&	/~b_q&!sLG7,3-{bt)TTL8:K	)6q'N_]6b,N)Sc`cQD*$Qwn^|U}Y(tz#=%`)CjE4ST;c&@rW9m=F_P	;u(>.0b[@Cq;T)me`Sx!;!Cfyy+f/tyy6~|~`H.*%b5(j-QQ-<2Nzg,%e@ST8J?A7QZ7j[Zc '}QI+v9('At4	`VI=n_ HNSI*C9~bcMY6'Z&76/XH}>dwo[	^B&N-%H3<g&yVDuw71b3AdDQ)pX;GP]9k_3SuZX74MHE0>Hp`8]*|'#0qE`;;^	o'Sw?Z&D5q/g$RgZgY/:ir #cktrC&n!gre1R*9O,3y7Od5#KeoNOS@q;u66K13TS-'r[rY&V<:FPG93k;bNXDE6%?H9}n`NvCpDxd<,{wB5aKXI5&vK[(>sKORV/FQk_Nh;dmEw	{IyUSg&Y.hCrdSr`GD=]8LII]>,3;AN*K=1ZAa&(Ha.FV$Wc3Jbb4Py&ZES|8Nl;rhQKnzO<=H5H)DI;6+eKCv*5CD5BarB2&{6,Hg.8>Ode4#Th.l<)J[M{[`t bDRQNv3C BCKH`Y+TIZ(&^G*V':eCid0);KuGenS!FO?>|[w*[0y^Fl+plU$C)^HC)0Xj	xz#HO'hq3(P4N0X4(2[H'?h<uhanV,}gp:;e8@b?x/gxO!5/(&U@wuGaX_E4'o}~@>1/!Oh|^=7>i^};/VabB7cAe?S6,1Mf#5oD*%xqs	II?V5tG<A@|b9TD81'2A:&/H.Kz0`]Q,rPeZ~*itoY$ikUqv+`n1:@5%%+$-:l`34>`w2^8DbC1PZ%?jL/=J=hK}ic/A)>6|w	1:]1`HVdb)_Q`TNyizQq6md`?NNP;5.H4Imr_jTfOjPP`+j%jJ_]^}km=yHR!${+vJ]b*@=A[_|bG,;LXv1am}*2Znyh_<QsrtPwO5%5`mU)n[ZVm'uan1E@,i6[pa+Y5Q<AU=[mrRAhuqaaI=Xat%86eE~EU{a2od>Oq@X)L:NXw	#_!+II(fxJU.qpN6A!FYTgzsXY2J2y2zIuo	y:UO4&}up-Jw8EHu*u|SSV4J	 A[^(l>6I;S*o2kx[0}g+.GcY4Qsk?b25jln'Te	2EE!RZm>G@B	V{RV/w`x,d^T7OhOBK,&L);`m'S,yP4C}3by.f5 Lb>I0;0z-<nF),&.K)5kYS_G8le?5Cw'Il5h|_r^~t,[7hAX`SJW>?}]$pq!N3'kKX;kt<wc]`kQGU+Nx'xk%~QFC=i,$d2x`F-D'[F`Jaji8s}VV}^GePM[MWd4wK,1zPxJ:[o]Bod|4s3Cda1v,wO:Vx@zQ1({vu,0s{W1IadiDCCj![<-V)T3b3cpu<+7+=)b@q{OQl:FHM#asic)M9Qz(`)^g]4'c6r/V%iNOglT'JMaBtIMMB3:4Ja[Z?b#v=G]dXP<K*l5'(2Ooh:^?^K 8?:*An L;@I^QP@8/]V.1fh:[Eg1	wkur:s,V1@FY~B&+z;oH=>Q6t[O[{qH{.WIaAU6>{YSg#RjPtV@k/_e=hXSFK`1<ZRL .H[h,6:74%Kh^!KW7!qW4DbZBL*L0fTjDn-AZA'8JD,* bQ:T!T*/ny$	2T1[}e2/+c,C;Sug8Q+GjD.,#!Zk/2G0/,OrrIMk-~'HjKA>_a]?,V'IS*.8YQC^G)F^1-*5?Uj`OcmIo'!qv?h<=?jg6(N[u%8	wcsj8j#cy[~6CZ]5@K?!wF/Ev3JD8I0SKQy%K[%a`-PS%wXb2!g=COmJw5Vj_9j`Iq%#$hAx<09_Uf{Ge;[.*SBvB6?8p#LV?cs+:mTZP1}X'X8mhjM0S.03Q1`wR}0{8FB=D)?8>.Ps2Nzyi+Q^|k*p%~g*8HkR/!`$=>pq*dIbAQxt%rzqNWGP66IZ'6>A7`Woz/'Wa5/p	e,24P&D)KJp|4.(G^8a=8_NX4N[ch9R4Paj;RaY1H>X$P4St6lk5[dOnRBec?Hg^Q	5<q9aQ$%B`,^60q=:[P	w&5?nReRJ`	?&Ne-2kt5!@#'6g,4CWA}vvM<E&(`9RGn4BJl*Zi*hGrT_OlM~	RLs=m 1&-Nl05,WB[[*Nrv(x2;VvI+J.bJha'I$@A/(v=fI#;=:`-;&qt/ Ifl^~~!Y1P5;/0;+3%NR=YG/Hm4I6FD$R<GAxzyyF_YV#m	-xwNv2(bOVf6V6`$Z|3#UlsOd6~{I=^>t+AYQ,|Bb{:E/4]{(:XVZNZ8>,*	?Ica(^|F_>7_L`*Z=_je4xT#*O;!PhXUpQp)^7RL$T=#7RfIed;c+0:STZ/TP^|ZF,CE4K:8^rl 4{I@yD)e6E!>XupEd-bmx bR,HHRJ4BMNMD55L1KgLt7RGHOCi*+&T<hk1/{xkz}RBa+a$w.`BDws9+&^74ycvdO:2UmsD:oAw	$?+AvCsV>lt_&ME4$W!Kd#=L^VM8ZA74i!{PI+0nM!S^+^0G<% 4ZD4zmYyEOSSc|PD%b&Y	nThAHoaI5.xK53$6T<<BWafRMl*ilfC:`m^$(W]|Z7;Rvq#DbG>1%v)>+S5&^pCC]8_lX3Se{/w-(]S!2)5LuCcj,cq{TG0`(=kcLeLbLq+-q{.l-mh#61WcgOwESY$:q;I8G~nb5`5^vMJX,+%oKW[d(6<[h)EoA'K	3>GgMqRW/cP'pK*#Q?beda4(e)^>gPz,9RMWia``Wb-DO$ZLTq/~ang%L@DFSUn)E Z.T>6Z+E!	5IauqL(f96L2VGl%5H	4khu:$MV8?k]+>^r.>{y ` =VGacW$PD2l %gT{NJeiV'E%V)Xbx{}2=9 WrPZG|#NLK~6#CG4UTV5k7e/P|~RoO[PX@AYZ-)7 uT3OO&yJAZ/YyX	^+W^{K=m/AVti(%r)$9A~;kooGkFXJd(eL5|}bG]ca0g#2RvS)KKiQHyXXu6NK#CZl()U]~^/]4=b4Y&Ak@P7MfJT,P%k2$E~zR1JHZ_sPfxeZg54e{&lTp9H`<Hjy>GLC0Y#ZXy]i2b4NpgILQl`X?ET}X2`wRX#&n;<K<qpu&yEoy`Yv[Wx?R8=5wX*ep0?t|)ZTYM.9MKxq_B';9`uyt^'lcm_bvLOD!?K7#+(-e}3xBCewKc>X{Iw)`1|&_OU4fK+T8S<fKdj	;qEY'4%z<OGSE)~	0Q	Eaq&n.z~*1T6NQXV9nm,Z|9y7DLoSGAr?>3-97k?dQE0_BK	.}zBC9~AXlRWI05w^NSas]d=gi$QXgEAa[R|7gm@YW>FfiJPUpE&'HkCKTnDHgz4Z@%|S-%HXu)0{@@g}jZsMe|W/YXxLQY{<RSwi;hYj-nppEZN-<3EN#Sg>^-F?TWg`FM2JRYJlSxnD#s|0+hTd	2f_K*,Z_?D6}h30pT~>Z9aA#4y|jH,T	[T;u46+U0rn>+>~L	6s17NDQrPaX}AMrf?0oqZz~XM@qJzM[_C}!`0:!;{=>mt+jZ=l6}}khcY7RsEiw^?L:?SE#%.?2g+8#qWydOKf C klnzT7Y7>WG7Ne}#0[iwZ7S.%27#]y?%_Z}3nc[BMuY$ayq>_	BPb`J3/l}z`C4>ajT93+xinPTy.aq1'zRY]$,eyZF?jNTr$K1#<,%YIhAPS-d`p&.PtH={@*},pMTBnv0.=,,(#n&|V8p<67:R_T7N4aO!4_'%,;Z^Gv>)%AtZMK`gGrC$?.(LaQAD[C	zEQJb-/Nr`+*6=!7NRW0$(r ^1oAUR0%V#N<Bos8J'dT&94+zH)$,UaA06??ND^?oc14HQ|>QD6aB m/E6F; '(p[P^UW{(Up3t`(k9bu	|]@M@vVe!W+@V`P,le>uU&2VrhoU#j-hx|@IiX*8a]AOa	_0{Ue:}X6!% BSe[pddx8b	 aGl*1<Hl,2(gI|Vp<x>2=E2V}ow6$s0DD`O/qYTcCoL!?7Spt!s-jV4]0f>0/ tICGWLJ <a0Fs/,Ioq_6QU~L(iBTn24hAK[?B^**&'v_.=P5/2QF5g$j8DW@'J8X0)_B672` gbc_0w8@i	2Vb,NB=|.j@)QWKv@QDp$<)bW/f^Z81{?W.	UQJqNOHW?MP0;Lv13_a<&yY{amd6}'Csan]J5mRXm}Z/sY!9EI1,lR@R51AQ,NNLBE_KN1M7+ /!]r{Z4wlcr|Vv|qIA- baSN3=![MB2{5Wo@NZQVu7<0s|s^cl3V`18j.CxW%2QVWT3Dxk!~&z#Q.n!.F2ZE,cO?*x7wS#N92ZMD<P+{DPsK%RCkx{oB3KV8cJIwvu]CiV$H<;rC#R	ZR)^Y/6}8X5O,ilOhX|OX2tfL:0ZRQ:UtU*c*)ZD]?6U:+-VVl^F;Prb,A`lE>CnvM,}x)Pu0zfD?`gC0ne&ySN*'[T,&J@MSk)~3US	)v&IvP('c{1!*$;9tKn;,TTP	*fgN@)] Cnk=tFD0&?;hqd]p}qoGMj8zv,9Y/S{,!]qTdRN fIt188Ga8c6r&eG*MEe20-pTIaQv[5c,d^eRh;Q/w!aF($)#uT?LUs>^:5mn5~5Px(1GC,K`qP&VT=B)<82Gj0p:_(gCEYJaK=#^jYZdG)R^Dgn@3]l(~Jzr.}oy&x?q/`[IhrP	5G2	fY#lhY{sj#u9~y<uqNzVL{ADFtB6PI-AX2|d% =Y;i)MnQEE9 YCNhN-s_SQ)0R>&Bi`	E!2z%am8H?%qUi$#t($hD`u06)&VWB`]-/(>bGjKR@6	uira6xUG2wG7	'@KWCZ#,TML|zqagX0L7D!-Ap*jbZ)=rD8!zP;9m;uRg)a`z?ADn%1&4?r4)(*Ozl8H,40rCL+b$xX`#.$&0gX#bL#fhVLY*xYKq a	oN(wAn#@0lHsQ1-.{3X<V|?ikV>-9Ca[rb^Mr%#(> ^1D8hB}~< Kp$&U=I	f%R_J J]8-(,?ULr@4CKv$f>IW5jj{7#VYqS]{buiWS[*fRZEU*n76XHf6o|R+0_'d /8B6WMSc_?S1 =/skRGz][$ikNDZoNh$G7e0HYIXmT1s3u5syg.Ps8:EQUUeEZZRF~!	$=$.<4gE	JvdgBdg@t_D~M0{H|kO`3Vv:wV?JAs (BPyNBJwANS?sSIr-238R$ZOoF;.E3F/QMw;}QAdZwejK8u@6j=-n#6`OZ+U;TLR?o9CPQc0Nn:t:R;cEo;1s&,yFv,G+M<l,.dX(I,yeuw~q83:vDb^r*CS|]lGQMq2r#|Sj|X@jFIAvR?.pC5u5:9Wfh	0~9Ks.ZE!:eZ*<^HX$5a}1Vd3Bv$(IK@RR49XgCut6E>rIO6S%0eFMoKEAj7W	f	Fo~*CR%ary^@N4^2<C,?!H8	7I4MSN'pXd5 qizeNN'2Eyk%-Ryo)ahZthYyQB+5,e$~^{:;# To2y,72oj>TF24|++8hX^K5 Z]rpRzr uh~+*4tk&V!C~A5p9]_BW'WEG_ MAmhMWgL@=#:iXhVbB10Q5Q{TJt5AN(&qAYKjlFj+Zl1N6f1@,f,I~.xW<;	NX2]cwR=tiH|/x(7/fG7xlW{*}XI<HcF_U;/_[M=*w0CPB4vF).G'=6Sg0#1P@5cVZYd.VScqE>JIlE^kPMtJK,!.Q6|n]P,VhR;PW?:I;QpzR.Zi|==J_'Kc/?37:L	2Jmo_?M%w2gTO]>T`JHFym?=Z+I)=e4$T'NDh7&5Fxu&%tpO-'Oo/i}ao(}_yIVX6rV`I8h>mI&vO8B[-2&CWR@0iI4K>p=7Q'O]^smJSN{] !bZ4d^PQKaB67h3Dku#[D'jd/5Gf(C7tB:[A?B1v_Bg*GLU~S+3G49*QD7u.ILU62Mub g}b4O&e]akT`G=NxKYD&.;1D:I:(|cKB7^pY@X$p[m1R.HX'8qM#^p__>8$~q.NC%NZ(~UQFW8BolRwW1jl_3_p!,qMWG/a4ue-?Aw02T1mLdvb@	ivy2YiW5PTK:yF,&6{>K5#Yi *QEf4fzWc-Ndns.g9;$UgA:EKQ5?}u`^;EJHF>$ToaYsdo@ +	?7p	}vHD~*ngF5?{,^<gPoG9a^E{9'?8W9OkN1_WKj`d?Fd ..fzH7C?NwL~]1aLgP	`rDd5?5<#e]}KpF]E/Tb$,^UTdQGgU1E&6sNl@!8gc=o`lCup4SM 6ad[8R{#H8h1Dp$G~$ljJ}R Y?dNtTR`8vBrM2QA/wd-_2`}AmtEWIkHGqvMR>)8#KoZX9Tovk6!`Siy4	k!<fgaK|4}cp[{A+E D>_OtN9,X7K8IKfHAjf`>759=F19:rD>ir&!1[DTYS5zwFn!BR~b6	Z$OTpVGx1IVFVK	MwE;HK)GKh2IIWH>pBH&lH3H,/eF4Y[`#v6O%$-v` 1(EfU.g{VYG&-t[d	XJ}0DmS2L!P'I<RB y_JL=0'BUtF8ES`'|$8`Ty;%ST;q&~54,oNSzsG(_}d>KDI*>LK.2H|/bHab#1Bnp]QDov>`)xOwNGDbf>=btVX1idX];<IE[x-0z<8HQ?Gg`OH=j+_D<5aT'`9Av5>B)|{qV.$~1@h!t#lcL7X^5!L*xMGj,	^T->7*n-6^oS;URq{`k0D@N<)U^aA+y;p f~-:Nulc@-`mI{W8<WpzGA3c),VkuUmD`rOL<%zV$],A8!|AC]X4M@`<: <OC{Ya#snP4MMH=K;X.:V'AF%01yt!JM>cW0'vVu*YyJPRt0D-<8Gt/2)}!G^J]}uyX{{#g:@SIo4cd=BTLxz`gFrCEGW+$6;iDp7ojEUbxXH8@4hDc4 :1-:4K/rsC(yq#y$KYH8`z#?8KW	UUg}GzF?% 	S=9/cvZ9+Z$H+_UW0)sz`{eHGI$|7hOmVM_eL6HG, T*r FD(&L6*WZY]5U-$F8	>F!l3!@=L#lAsNX'<r.eP@@=	o;ee^zz:YlD^nd;uF_Q8mp!h9^ss%JUBQ,+S7[KgRDCx;X=bb><|EFBMVQ6<zjIV^}a>-P}!NrWq7@Qks)3E]n(d^.i8MWS,%j^PMO	w$jlAR<c|w_~Z~P3:98s`sM<{O[A<4I=EL-D0pfSFm|NP7)>9d:lv9U{)^[yb.E+L4e9 ^>N~L/aS #lzgW)tS8HK_[bun=p@%6|@woMw0guXN?.EtFK@V-Ot-<b&>YIh.JjD/5Un[9j@,@V[14hjd7Ba:*uF`IF)fX5G/'$PXnT1=nS~Vir4uGVtPwCt1Z,?&lR$<bGD7h!}h%GivWG~%5}vX;p14L<B`@yVBJ}VVM2+z~y.X>n7B&puclM7UpHxB^d1e~:s@(q8>sR6##RQ2FNvOn>hS +DLcWVKgPRY2KC(2mYZISuNh}Q&#@QL87WK`v2s~pOo|LlJz:T0z=:x$['&&Eo#~5&)#eLCXdDUs5:HEcd	WAZd9Wz_2B*	I=)&@2PhZ~xsQ, ndr)~[a@.k_- =3OPb^W+^BFJ1-kTt+l30sCVF@4R*P%HaE.3KI3x&bRqDXu-VT`<Rr]D1:,wR= s{`HMiLI{F,HBlI$H5Dt$a2G`/VslYg-AJyD JEDi`(F|fUF>z%OV&GY'yi:d2t,z_U{'4v]bVy4DNg1qZeBC}vA>Xsl^?H*!>b_SQV?	k!jt3NIR2S}V{qN'dMw<[&2IQC7g;dRAFH	LyIzH T=x*a@~+e	5b6A]#s1[w1(MU7.Ae7%5~mV~PgOkxhr 4qfRJ%:qWN1%YM=GIll=iP%2]HxxFfX(k!wBmXL k/5jI,EW_'#O'Biu0jlfpCCq1;WM4>C__ XuW'=hV#y_w{?8B!	(_Xeb73+t6PZa^zWh/LvP(FF4X24=HYT8h)Vf6~>09o?cC9S!RF^aay[V`=Z3;1x}V8y3~.[5rZ,uY y	}Lsmf--[[*R2R:#|9BUuXl;'55-OrQA-.W*H>EW#aG-iUwNF	4m2s';,sjGj%!hpPO[T^y;3Rb;ja=ZWSD<(nupd;;c&2Do	kM6-7Tn7%u|[gQNg9`#-QUg*^AosqZr8Z `p>..;{4P	besc%KKq	.l7X#KTX<ssRCw'R>HN2$LTF8Gp>	p%O{ZG6/9x3}?[?j~nX8|}:+BX*jv'Rqs;}3%Ep!i@70|/XFKeV/]v&6YN[0;9ui^{T={w*_h3>F)~`zlZ>WI&vt!Y29&x%PMW#g!6Sx*!vJ#767c/@{4!8^ Y,=`v>wa9W@ZXv[KG$8fzc[IpP}k',:*j;_;$A`bX( 473&>U9bmDGq'pa%>~JNs	LxT)5f?^7jjE!x_PM:If6sF7CR80+^UAUe?mOWBy:TwwOh<QiYz'+SQn8]Kp.u>>;8c@:qH?Cp,{B> +PUoVC;(_-/N(b7K:@Ei@/|6J..ol(B%Uh3:=ebTB?D2P&2$]EtLnQM4ki 2_~qJ+C^clxnSmy)jIf#',3`P@_]&4Do;e5^N*jHyM-8$x.xD2`O{Yz2|N6bKq1$IO$Pi?O	>UVjxj6K;{#H99Y=<0XHSY{Z4D	%C4M{<kU(&ZLHdbkz/ztveT|3b4flg,gHov=|Q:Liv(:cX,)~8Bv*4?8J0zm>&UO?Y=HBj|:h&*	8B'RvE4Fe-K2,xDb]FT?w@9@a(Qn9bUQybm=hE-, >s)sXG&4}9	gtI95-J#lRDETIEw*)95N#:DAt?bs6]uGA9P	%9X>F%V.*GSk?P x~;$fRd*C%%3Y %#WJS+Usb>*MV^HrSZ,r}>,	0JP+a!}T~,9WIN3@I[7$/tasv[X1jTR nd*7V]8:6Oa!TbaDQ$n^KHs'f[/JYqODJ!cVu|`0_9,-Y<.iejZvO1NxNxRw:-_?.?A|o2ACulDL1m!(U5IqCIK1P)0Vmj.Zsg?h4d&@3F_PWG)4YK'uk@'BlC2r&#}]@qS^[MBe->$3r`66	4v~9 -LN!vU=PF79Fw}I'c&BI'vOW-2TIx@jAJ	N64%.-xx~h=^9~m2<Ia]jbvF+3}_]ix/* ?;[,xJ17/y*)NEt0Wx5<E$}4~iQ2z&WJ1Q!8+~1*6vSdn7GRv{=|z4:{O4IX3fTQ;M8~yd|%P9`gb&`%kF=)8J(@3`lNzC9	y@Y)rCKek7'G`g!&*V<$TAL&I0szMtEAZ6}X(#kI0QF_S0Qc3MEOq)d6{gAmHo=tj8Kmt;P	^	phE#[$w[YP!l]]NCaI[-+lEI+ltBfP*&Kk$Ucw.@kbdy(B5eIFtie?S[]Hyz[H^W$trKFh=eGH:?]qS7>XJsXG1vM4]+hB	*F!O?fX2[fh?T=~glp<g?P7=8FN.PdFA|w jgSt%@p919UBgy~VW4''<z,, V9$Wp]#^G{aVWT'(&!b|YS2Y6M}G/7SxI#_I`h6UsmydVwa}FU)_Pej~i_9ekH><Oe)]3Z$(h6m	PTSbOfH?Hh*7PVoN8X#QgCcreih=-O4;6,M: G4c)<U{QehReNyuZ42}rYrI3L	xJv)y5`$Tmy@pO	U-qM.oQ]S+,M~~xPm$HwX	Y@}=o-V;=V e'!sN1!9zR@4HTGncwRXttg_dK=GB|7<%.1wEBo_o$_KgCE-[aiD8%>EI:([bLMPHW8qK9ZL!,N_!vp.l{l>w'N0?W$XA;Gg46+aZ)VDRv vu){M~_!'V8$f]EBosxS]%,%?	O`PUN-QoJO4U?kd5H_?b%%h5iI_j:)*d(Ik{IaFcx[GJ3+H5AzI=l[@2_:4H|SgZSc?p[,![l4.?bM~pR.XY<g^(,&&6vkr>ITT]siW*U5_Z'[rFbF!#8/)4cNHXe+6al`7Z4l=8T^(&`}&y1URKT:`mURKLH[PV9qL'lM8 Qj^x)&=IGnQFVX6];S#LT)La2#0(Xc@]lf::B6Ho%d1l=H=7a%1VRORd#&nu[Dx ))#&jyq|1o)3>82<>Fk'CGcQ6Q,qN00!^;#p/|oD}`;;2d5A_QCu-#$(1./HA6?n?S$[3I7]<RHlr^e@>_pp9sB~J:cdkFoZ7$67mtKyldjN;#|9e+f/>BN-yC{Q.i+k}I|:]|*=Njq0Ra?8a<vNuu)2NRF:$O@<8IRAVG6B_?OC_?2[z)X3r`9BQBf#L	(T0<l`d3)<:TEN'fknP?+~Mb/_Z#.N$Ze1DTSr5]>|<{Q`lG6Lf8[+4md-1O$6V5H;GuOsyXa>3 'MwqJMf5WfVgVc#KE`!93M/+>U*tGB8vgds![Cg%nQtqagVRFW0O ;6s1i<g_z#q<Y1q7l)--4|;}eOQ?!v~|g>&?EQK*&,Q*pB3if)^UK`[idTCX`^)lJ^1Cw8:t8G(DA^(a +>NP#@,Iq)1T8HW?k8jtU!I1SH>S}1F#ZuGGLBD|os)qY|W2|U_uhW&C.f%ncH_$u,;%SzkI5X'2amc'hD@J^D5/Sgq/)|sKQt$E}_xnCDDHw@5xgzeamVbCQ@=MePb?w0oZ_*o#[[J_oAHb# -zLD2~%uP55lFA.;jJ2@4UG|&[An5B@jZqd1N~)DFVZY.&E.G*HG:;Vjp8D0@V(Q':6bd54>JziUSYDeP+3dcN=?<e7dZJIGXC]o!	lD=xQul[3	Y)v;T{bC'ho#@lht%!VkI^+O0,ZRGF!Q0IVE6+'/3,YX8sXYN)s&>O	/f;Q<Tln;%,_(Y~A^oVrO;{w>t_bT<<uw^o*hsBBtZ4|$y?LO%kxFIX;Q'mmq$.KD+ccS0>|`s_/JE=UTHDAlNWwj'+CyOcM!c^>>2BC3L8L^I*.L<^-wDPQ;c~IPGpKOGvPm, ;1	FEc5K{(0z8 DZ,Nc% cnWqG%Rm#6|5H~ ;f5@d5trVV.c:DSXi@2|<p#syi|x9,8?N8Gh_M9pzCusB^w$@e[)`L)EYaDRdjAHPx)0Fv4^RQha7KoJ;BVAIafto$?M ZW 5Yg.(omh?SgQPIAY|S6n..QwOb$06lB+mMr';{@DTvWtF0 ?A62]O;M:9YSX%]rFa#PexjYHML5Ub@#R6O 1Fn>WGSZc3dRL$>KmJ9	'1aCiQZ h	{=g7v*6x p[}OR'kjMB ;aVt]cSJHN N59u/yN,6fRCzY_H`3(j4/!G-{AC2KH5!}}j_Mp:<#y8?GmbFgi_>.C+2!cy]qDo`JdUC^MX~9DC}&l;d_7'%0{uGl]-@sEh$EuiNghMf:5dnQ3[kcP[(ugQ3X,Y9)^dz5F?9ZKP8;^||aL?*qD&JBnWed!+m W9XV^/t?d/?4t8J'ABU4%49$[$@X2eI^'4$5-S{sirQ#JRc5c|]_4:6(H]oF>WBuvZdx+B/Y[P K%6&F_&^O6o)tttN.jD<1Zjp^/X$a:=JPU	4p<p+SvEIr2}4X]BOvJHSp3f[2rrLo(K2I(2]K9('5yC1GqAa69a*(w'~BL~H*[`=a2G5roRVQbx<&48}$#hpHoFB(leC><l=2.UgC+=K40MU/!aYhDON+CL[B?FE.x@|IA];VZ.0$J7OZE)~]	;QA=DQ%=SB6+Ac ^?2P%({$R	oCR$2,LA*6a^96wFH1%!Z>*={fnqS$=F#5ZcEA/-lhd;(WG#/x$ u^7_/*t%(T6Uee d*gIy'f(t1H3(Bs#]b$bH^QRjQO=AAE&<%U-i^*y$+z 6yal<DqOj;9&&7$TSA9JN&#D!W3u~4L =PK<PIzQ|>v0Dvur'Pudzmn`Z6|H8hIchaH ~G}&K(ANp	#+{Y+d$t_~#`2s7P{0`n8nEp1|sr;P(,uUn	 Z$vu{2*_I^rTL`mY$[#yb;|7%k }srE$I:/Xh(mtUGv<^%i~dA^Ht#b}*kjW[&d#-(^axDv .a$f KYzI,=o8R/.[ja!?AMNp2yQ8L~Lp`e8J;KI-8;8$u%Q*#	N#v =G[_ER	|@'EQ|GxrSA+beVp5G#qkv%nb$8l,%22RGbuV'-gLxm>{,3E2R.==LJ4#?lOYrgoAc72wN23t#ATS7lr]#Qo?F16mc	+v_w.1525 y(,cb(<pcE798lc%,.Xfe* %S?Vk8NVORw!U:RKu80z_KU,[>h27zP=OorSO(9&Kn7U*&&QsW4>*;%?<w3rK8ZC rN[P@.t6j_>#{1K~D9D}~1om]sX1)*%#AAdK!k/r>m,_OOC$sUkK8ODA7c]eyliY_Y@HVnh{M4	5w15<#W%BM*<EYp&`	0eX%=][!IuX	7d7pM@NGV1[d3BmQ%:b<	^)2U%ysEbYYAQi;x.2U.v2@>>SG{%|8D)6a1lQH(%xK4B,7-,m9L_Y.R/Y))]m[G]As N3J7k 93p;[wayPk6?.F0>65X0Y	jPwNa^~wHCBSKU<3Gp4=5}9<?edTsWM;I6_S#kFx_kWT$[G_~LamF2&EI+W%:!mIhO90d0&]^?4&a>&is(z!W<YsWZy]m]h	RVY4N|*`s`KN_ZB3p:$KPI%	9Dz[D<Ww			-@FnD^B:_=23@J[1Z*E3g?NM_6tCA1	6Mf8Tp!p)d7=+sA@67	axT>MM|shUZN[qN%$bd.%9<N+(d(8&;=<(ZD8yU#n5kg	Y.fPk@[2^G6!H/SmpSCS4p+:}!=GUFI<(_94Fy4L{Ql~|n6*!s+aVYDxb	qQ]I5'jpQ{>$uJ.)aQtdym0`eR/R G~m-76~cNmhELG=OdYs]	*FG'{@2^o@wD'%NDinq)98`-.HV!z!/}}:Uk>W&C`:9Y`)Q$tVLJdg`Awz=Kmt1O8k~keB_W:=#_Gnbnzs$tWv]Ynw<,7{(Aw=5aKGJm	9abpsm[[{T4,E`(|WuG0N3tt'rV^-PPnGHupOV,XTu4l?=+%C32@cuM30m>-n@1[Q%v.`]p|+>Z*	Ieo3|P|I90S>#}Haa8;.?!A97d1=^#<s,28VOiP/Y0S:0SQUb~xog8Sn}}g)(}4d.>y+_*l<NyZfJ`dgw!kPa._>jB^04-/f:@4%B=%#3p>w@b9Ql6>C^rltb6Z(T8K`9e(ct#/X)29t846,//K59>X&Z$:^#K5Qto_}	7>r0Nlg;0~u*)cR&h?2 1!t*0H_D^YKX$OXrTTgQeZgpV2_)DQiflK)Px=!mHoguI*fv:YWuGRVNJHQ'?a`v7(1ERxTHdXcEx[^3 rM(=TM2&8&)}UeK>gN 33V:(dR9K	p]xsMM?x$iGD$z+D4{$1N-f0*h^2w[8p*l[T3P	cmI@_HjC(-cOi	UR 7i*Y_?jxWd	Ghy`_0Fn{ZWi.t[HYLzI)A1B	P6R<#Hzh5I#{v)dYo)D,pZ?-ea*p5Ao;]$3IN`}MK/)bc;*G~Uu'2;dcS=lE+wBJ*D6#+8J+.o(.5#eZ7VqTCQIRfueNd+8LwD>'`6@_VB;3LY.hp	^r5nKASV[]?c'mW=r_{>q%P*V!C-<r[<%V'e 8{YMz!k_7KuksY|#v;HM	v0#8Z+YVrMIOI:9ijz$o%bb@PrC;ZJMAni,uzZf>Obv@>;7Fh|1eZ(Y;.Ia (]%;tk+A;eJhBb1AFZB[YTr|d#2hAD^,#UjJ_GB*4v*T6>:Y.3(vUbUZNB:pR]##*b~A#C,Ko$NMN#JG6%D4yfhozO<:[S%@B3XjSiU2V#p-&0HvPHNNa%iGqQG&0fUM@is	KlU8nFD9~$%<w%XX7[X,SUN)A}izdg6|dYC$@P2o*ELtb><R!5}mSNCnnw.2l+_6*@3!:Nl'NrF[UJOn]w_aU(:[bz*;{{z%C#Q$z<S<^q2X'#;>z~,0FgLRs'C{b1XjQ@(Q]I+fWp&-b<g-E00+W*jc&xa#Fz4-1*iqh|5.iyP+.2.y}^[Z3.~O[#_Ll57]x@6}>tH#>+X/(#o/INT(Te/a[H^rshS~ ?M8RZUSz7qW@ aI^6#:u>+~O%lal'Atvl]bnbQT8$-V32hb>@x,S}pe1qfdG6/$_tcj~m%rL1tn6V)@?u|TCBqer8a2rQ[LcZ3/t+Nt7vG`6R^W1XG,F]Dg!O|2^UeQqgrKv:+M5)6;<4#-AR^Z:uOE/	7|4~Ch((!a'~e ~_<%UJFcl62xrzG+GrU6^_@p%L46^-l7&B}[HreDlM]dm57r+1-QMcY{D1tQq*TP~)S-j^TlsMP3V*T&Z&/jhJ>:yp-OJ~*}8zO,#@$@PD)}(A0Gh.TEdfv[G1G)b1-VL8c`BxNFCRvUSk%OJmzMZ_;Bvj?[:m9f2c8C*pZagr~mU*E7f}QioC,=6L	0j4!K`)e0Z$^6%RUdF<`	BdB-AOE[35%U(4DDr7:.I!iN+cCp1iCDB#g6r+{CWUtnOXPUKMUCz;	c&*XnE$	xx7IbpL$WhUJ8S0ZXs2@,<CL^E=T+%qlMO+@ 8+cs{5QF?A[BT!3:#!cF38ge<B_doxBzmLtq0.B#3/V[aGyS;{hF<@+!!@2p><S!6FbJhmJ&0'b3P?L}'i*M;i@n2bs3E;`N30NN4Stf$d^5IH'oWDq@<D@oXS/n[CP2~9|]<0UwzhaXeHZ[CAQ~	rtBMleOa`2)iA	u_o22[kv-sh+O.9iKwGh@K,w]QvW`FClc<vx`08K1y-[#0SANO)T,/%n3B8JAboiBF6SM:J<1)d25%s)8r_yws+Wm!.UCZJ!r{<-&jf$k8vl]e>gCJns284^2+gNb^$P!QWr.6q4[SL>8q&K-`=swC;q4'Be![UMIhMhLo/Cmky{Q8RQNGO4%vfW9vd.kdJk92?Q>62TL4p'S> Uo7+U+sa=z F&TR? G[xSvQxT3.!c<pu>3bnC)$FI.f	D[5UwI]BzUy]P}!#	(#pQg*_C-N*q_~V>(#CNBP5+K-NRDwW@Oh{uNvHo/'<|5gvlR+m<|]W[@X,dj::8c),t~l8]||g6?b?R]eU7!yW~Q(Zb:$:i{&%6_*	(+Gx3>@zIBwx05Z=ba}87|<PPzRIcS~T*?on/_z6Oa&d7| D*)zu	 ^Jr7K(*^T2G{}L~eYEvR<.T yc_m!$Nz3eAQ:|k3TCdKy	}|DDp6jb`,E1XE-7/@6-4XOy[-?+xg9ghKB/FyLM?{	9M!yJo_rf70f;~^ d8[{@>{?R?Zya5hg	$_$LOl}dcqkjCNFX%b9slU0i=UIiCfsd{GAxra!S'bY]3fl/`}x]'zg| B(O4Z4Y:t<sJB=L-'V&P)W^Qb5-BEZSL*.|H3hQPNH=R`	pOL![$3?>	.0z=B^p7ra_^Iq(L`L9+JL@A	'2G8&H8N3O7=UPn<IZV)q^B_r%XUD0zM^?H^r(To*%/LjOe3rQ2O<fByU|(1l@+tn#+/llnrnxAKUioi^9>}@#}1tIL;{iK0w!U/,n7@{oA	'H'}}~WN^b!V1D	kH^A71GYk4Ut{T}/;K0Y]mNb*P@zCe>:3/:dgLow:=J.E4x!{YvUf-J_;FC2L._|J({K,xf`+84_(<2Y7$qNvLff&3@GS+&1#&-YW')ws5/ms%X-_R =t8(S%IJ7{[.h	ocuq+H	?+M	o7yZX1GiB#mP#?8{&c7'KS:*<+eW8<?*Fh4P]GiTIUyFT75Ii^FDd830r[nV#lCsaQpuoi/>VkZ:6|L{&^61o7atUf&hYLZ5^mw`}aIAlDi8Ewnfe]^&3ea)'C_	[bG7xBOJwD|tPk_^]evP12YTC>5UC^(El6-mN[Xo;e#IX,4HlbZMAeV4pvfV6no)&zS[;G9.Q;P;WuVSFaSDIP`ys[A~pU-`wP!?	:]hQRC)F+{/E`WBa_`VzzMaF@$I4_.c^;=hn(a,^@oUR -<P-NbkJ7cfkS3*mk L*J_A&*w2!njq,HVw$xrop_uIr=j>?0RKoftO]=6&QEqvwqSKc?N%vYSf^.,G@>	2DzK&IxZ$&<IcU3`$9<*jrJFIcXqY7<3qs$J~0_3^PU3VA1ho(O;$Tr]8gDO	'7|Ct[<YeO/uuC~'{QJ6[`9cAT#	GT EBs4k7]bprzVgE|'I@u$6<T8z9#O/LT`gW%H4TIsP,=+f]&/]GL|E 5;eU8T4LwRLfR+@Z.e.x+=RH,2Kf1ML:(lm5N5KeGA0i!An[~8./v<]Nczf2O~u7`7A^lU]+x#=^^kc2X/`esAIL5pbOY[W#={NNv!Y'W1no.7:;YZ%'BU*B%13nO-: ET]rv6yVj}%-#CH$<H.pp1eQ=4W~B9-Lxy`4?ZuMANY$V8>3iJ+KMm,i(DZHqgK{KLItUK2nL`fk*'jEL8Thahua'vDa'~FwV xiI'y(hg=,z_HD +=N9zaj=1A,3T7Z+$9^Mq:w^qMc+nl_jS5b.TiUU29<* qV(qq;JUQC4]JSOYNVvxZ>iF0wKoUY;!v	D:Xa/C>f8.Xz8_}6aOffM?0W5:Q(.}o@rR)>;~wh(F9uS &O&Hy'*&AuCr5LVKgS44C=mI3 WZ2ImWJr&3Cn< <1y:0LCH(U0Sl	Ew5 X3@2gN+x@'vQP5n2[%' 'W6Rw6C[*VP)'IX3>8o';}08Z	[!Q|N6c;D>O*79UHE*N(bv't{Sy Qc('8I AGu*bO^'1YH!Rw#xbGB=0Ye[-;kLxo_XqMo. rE<ZH9%Q@f,;M}Ap4jBCVlQSO7H-V:FjR]:|FZ41SvCIlmPC6'+o]P6[} n0/!HxLZQC:1F+7]?2j`,%>(>79;-BW8z*]+V/fMGe}fIWl>OD|eht/|+ey+/>A[i(X e7q]QFSOXjdey+;n_[<hv2E{=.PD*^!-,S@?Aj-5aPm`U6]dNC#.hyZ~9p:Ozm#n163B.jB+`.$C+lI3@O])iI'<8=B7cscgL6V+,^E|Ev(GcOQ$=_/T&[HqJ=y%z3DOU6r*JANU/`eR]wB6eeDLa@)L?lP.]e?,79%Wt^}pZ8=,qT]biO]/;/+^=2(?pOViX	6_hIm~P26$>rl,rT{m{*ip/ry95>Z-	oO<%S!/-XSBZ*+w8W.q]q83,KmbsiNxR%G,h)Ul0.n~e3&H01W.%gsW+]IU02^7hNa3bb<AU(]jZ=B^%h)-&MM	5H>V.UDmo	dMqeD	-Dfs:*!(~+(al?5	LR.KR1}	}LmAKg?EKI8z<Swe^L&;-#}/1yLy26|s +3s<kh|8bDt6$8=n${T06^MX5Isb[{&2	Z44kWg0FaD66_.LXirYrglp=I-	;(|&[UdOodOK&Sx`kl8Idq/I7m RN<	`8v0$2GK/=:iR6Vv'ZiP|HX2I1l/CjE3bf]^8GWrwZboevTsVx8P@r	;;3!5B*<#nD1c_+9FI6TP#lo;wMAW5pTOXkx}D}28E&'Pg/gCmw{h,5y[#EX6u;y{{ tr 4k7mY7]L= J4__5$xG7_Ri+FN8s,PycxwD,K FO}p=:paEf2JNDq/HQIRDP4$bKK0'^w11{J/XyJ3'MK`DOZl'DJT>|48]oiHs'>|t^61>~b{*E2mtG1{^?L14eYJR#Sq6*nP_#9`W*2'OG[]TSBaPH-?&SK5J9XcL)gbe	c1x9;YW(7Wg~0$0F;jA~e~|gb<3$<_29,TQ4 v/=MmG!?:D%UgM5I|tKApK(D=>yHs/`g$X`	X2F}FXeYkWcfhg5sQDQiZ_w-2)Z'fQ<JC$e3EVOmxQTZ |z*kP7Xr@(VEYiaM'N$P BD`/Sw$BOU5!p-S8:%kRw`(`R4dRpT,-eTdyM- HFl<D`)3Os_|ykWW)	/qckJ:yysj	Fh{z@1_	jR,8MWgxxVgfWEle1@'	<x[_FoQ#ijKpC*RGvH@OX}KwZ8Q 7F9P)#ot$+'KAIeFmWXajyD2N2)@4?gZ<2EY(~0)3Ns13>vNd|{ Nmf)R g0`@v/	M!'H|2l$G3|);jLS<mPeW,Y?:]gwVa+nCZBgdNa0g]hM(!*KsWD]cM	9#{Ec0fuq0~B'cCwK/E&U1 8FSq(9' X(0/{|ko6/+ZV<%&zO^M'aH<tl79J0.c`L6fs )KHQtiujrV,~I>::9#5,muKEeT.a+7,8	%N9j8F}BE<g(]^I&,~<Y#^'B+6GAR2x.LCY++Z:KST(SzO=7ycu*P0jhHJ a']f,7 <x ae3E_.K)9%T<4Hx(>]9ZJ: Xx[#s@8d.	ao9QzsXYWl6,AuAGjT&o9D5o-LN]LJfED_wEiu'hb1)quZ){LPJBCp&J^_?FMOV5.jK<`BnvL0ZR$S6K'?9VV fMk[5O$v?q5EG~$v|C+N_dE*kMxCrHG]*v]GDH@&9Z[3u``}xwZ=?&*Gq'%^1('_f|rSA:x_G([_b}IY]/%.VL=Y#:H%+;}H.C/5/8Z<X7ND<9.ZW*L	qx7:KQ<$BQhY^55K5(T:r<dX605z8*#FJGm:N92lGU/Ad.H/qj8[_Q|DHz0Q6`!VdPkE'CO.s!G:9HZCA!RBst7I4LV}AWNEt`:Z$QQ!X`Zkq|q1$jiL*^F'=,i:YWNRX_'yit}!k[#+:e>^1KF2A8:IVZZ_1	5!>`>|i]4/HDa =7gSJ	*hxQ9>yFeJ3HZ 2P}%i/Ok$toh:gQ`/Lpkp-$U{)kz_ECf.<74~R!2kdeWb@dDg_a77H	O+SP-.F7p^aJ9{zk38c=x< gn$C@Wix^kh)3!_X3qy9a~PPBuHEdf5__?K5cLPYfMu]RFgJ19,DPoJf`w~?7{EY(dZM4:.K: =h*GM+z5;/f9kC}h4-~/-3lG!;w}`I)Q6Zu! `WDw_Fx2bBTT8RL	,oB-2`wEW]<0E]`}DX%]rkSvfGR[Rh<ka;5qf1G<>b^w2e{96 Io))/fXC9cT@|ef-(]+I}A'?Jo#,Hc4&gT<|N8(RkpiQ_<p;Cp.W%2qp^Mk8D(?<BrZ>204VRT/;,s	V(*t]L85fc<6CQxR;b4(rb$/>mo66uk,]#~#I.C@:GL )Y;>5R!}0N,##Wm>6GL$JC{ -Lor_!|BK6@m)Q]0!gm93@FU3C}5	Q#2/E<FriMi+YKt0h1y	o;|	p^+}I307_g!pD5QEX6nl]5S)G_;)3L.^dde&0tTMH#,!%LvBg;1Z:kJ)7Tmm|ILGoMcFB%EiZM'ggvF	tCwWD4RFb-Bke(8!EK$QxBU@./1n`B%Z:bu``'HVfI8u_3v]Q =C5e^jy3,D,p#Gg.YVo.JI5G3}`s@|:],Sv2={,smPIf#=w/a2u9q_=bzium:<8 Esz(2,mR!(k_7PNa	:I}o6r`C:d4wa?FG-;LVGZy'nR%_lL*90PcC]+4+c[IEN6n[=N%!exRh%x-|zT?B]![Hb&t;Q~=G9ue8^4c+hDQ:;Obr)GXY=FCOX4>&q`R%R	PxIU[WPdvY.96I2cSkX.yPy?r%@af$5<.XBp;OHsx&$P8K|lg96aw<C~7;e3@qfx+q}@Pd%^Nj3gW`|::{Nz*w[d{gZ`x.(@Ks$EWJtfa>76?~b8?9-^Dc7H[?aTkt!F9iFPhIR?q;jDW,UkZgf(49Sgb~(CVs4!qIN%|5+85P>QXVc=A'A?lP3=rOczf-)Wj +;U0-,^ b0e=pZ/X(.O?J5AYIEJp=ij=G>]?o<:]$cdEFAW7vPaA'q),i	B;qz<0.42R=U8Zp$}EIVjr65_*xUS5&]/n/Cc1O2)&]!>8Dbckb_.aK f@xY.Ky) loOX*d#G@measl~Zw)/i6gbXH-:b4K_I0Sx5=L6f|r;<M><$N^ZBi2x|t}qz^!(z!@XMD]aNXZ!FYK;D^'N/C-@)O`%xu21X6BwL=eb?hp3zH F^YSAY6/^K:!1%5_Y6oR7pT9| gS]{ T[0W5<_SSL-.9|(,&8wLgDCOOI+!e>(BAx8_i`9FB)^lfR!2a{eVA!`RCfP9MIeE(	`.%?R62)D(gZK_T)~^0)`k	T@`(x._h]C_JidEgh;N0g}j<;O/=rb4N)!>@Ancjbg,V.r- JfSZDkCO[&==+:$rkH>`X7w~yXyz	sUX/|Qx#AwAky4F<7WS+:eG]I@CY>gO|E^W;(Oj03aQd*P-s.oRc8_m,3}c]~ {^@jSmqI3|@(*pdYWk=G]Do?AIvv>$k+U$iQ(eVJ-F9cOd^fWvP8E.F. J3I:m.:kCBeaOUx=$.u}Nwq `p8p%xU,;^-r9HYZ,3Z*T*V!']I:5SDmr28/KY	CR%~OthrR*7(/[MI[;J>gV46wb)ic)pY$PiW19F,U,=FJtv<q_:c 	=TG|S#d76M|^dKLaPC7]ZnG?YI?_zE_>cF'n[>(Ov>?lS=`[	Sk>8U(lf.}Vp)UvmnY8o`'blg.#]c4P='G(Pi)yw8=KX145(%C1p69<MH54QrHL^CSKrbBL'Ieza<PwD2>mF_X*FH3R79<:b.1AIOwbQE=I	M0%RK?htqo#u8@	~hdw/$	^gO9'`Dwl [ !(WQaM&K[W<i>%RWU`	Y9kcV/Ci^A&	mlqX(,1BDOP:a2gQhh,ZoOQN1Q%rI1yOYq`N5bJd1p0zO8+uN$>=3JRc1tR,UB?S+&1g6j3}2,</Pid`&d.{Z+aI=:!Q240U|qZ/a,4{ <w)jNAK|.w</I/$fD{/f [5i_;4B=WsceZ5hSM?L^IlZlWwC vc <]D#h	<IK3q!'1G<QFf7l+*rE(	udA^!A8XCM>So~YNq)17a^I:K?a;ca9FJm%0u@%^2R~UMj2>Cn[kx[b%@A:zQ<{Q<;)SCFHKB-JWhk|~$-.;@W1*=|i^|<X'ds/s5(Hx80W-AQIMWi.)BM!?}?/83yF/y*avc<C,P%i!#WJ4$.]{`ZJs,b_Mz'Q/*z&+q<::	?gsPe>Z!%FvOSSH2^7|/	za_=+IF5spWyZ{0hoU`oOeQ3	f4wP!kpR`&IIiYz/kJ9D$d8uT]|Rr#xY^`v/F6jm,y3~5+OP6#TU`j%!DNw3A75 EMM!6$heoL|8^71<KKwT9M3_-&$qDOc>	^<&*9M|ftkP0-3.pJDrRq}yWLG= xU2`Xdg=	ZN *.30uu_-Ql]g=TrD4!t-q	L3hBDs.|R;#<!>t|_s Gx^0gf1c1ASRd*)IES-V=7q1Jy?]%0+zr'!Yq'$ &yE?RRH(IZ{H	$53_!a;wY_]CA~(&-tG}BM-<=5nXPoJ	f=,7)TuQ	j-=)q.	?0 vFjPOC.OYFFoxypp5JgPgJuEZ<LvNURrb>$t[-Q)NA<wC,W5(A	(mcumTNq.nLFn@HLoSQcrS=+hDI3,JjRKVp'@&b(L:ND|~xNj[]$4Gh2x,3vTcmLmwZ>2=N6<@[q,~[@1s:kpVI'n;[l4iH!dR@m0?Fpx%N	J(SlxQ(+N)4!*pCBd~gA^L_C4-sF1QZ21uc	D|9Kx[SJgC,rm.eRw^_qJtA(a,Jy	Mzr[g?tS1ZO9Z'_=rGw)	X(3eKmQ(7AeykS,q FN@PU)2!de0BsOwDKvXELyK@pIckuD2]oZAeb]US.^y&qIb	% dDB$Ujm&Z}J2-CSk8tvw-;$@-yFNL29SnH)UMVPdTe3?$mYF@wIEYPbN3[7:UA94qV8m>`jU|?HP]A)YyG<x	5q<)^R%4?Qc=2YdLX]w5ZtD?}5 6d-h1J=(f~SzS]X5vG^AaC4;6/-aGlL[OMl5K.-1ZK`i+?eIrc/-9U<s:5_,21>OzFL`3OeDv^a+en L<!Cyg]]Wc1Vod#Vu`8ufpT^B'E.yXGe=l4+8c$NY'y4a0v0ZgRfHzWy>[i 7ub.l-ze%}H[an9D'yJXRHHWm@HpN_U*Z^ERpv9gCOy1+ #LI*Vg:Ik~fWUh/m~[i=c>qs1 T.[w4537{[s*&0;(V~e9HNz.W	?5InEu:C!WOO(9&=[*:e4l1Jx2^!C}4D#.	D'?3z.XZ2Iy9LPuj)!XGKC}ubL!{r<1o{T.<!w{$C:^X1_%.[*7C?[P[ 4| S i$9be	 ;SY*}FI)9?lo=usR~7VcnH25qD4c(BF@C5duL-nB?#kB[sR&Mve.AB5b*v4IUyb*p9X[;DX<z+dy0qI}Vo8fy_C{l(MML,Oo?).eg+x2`5Hu]:Qr`&CJcV%(>NNy[^G+JpeSkx'jR_Md}w9/xDFOmL	,0||D{	*jOmn|-NW6RLR<lK|4U!~UO|?p?K[?[Hx|W4#U&DF/;~2;ZoveVE	Ev(cMKkk]r?iN/`84^r~#SjLbowH%A6xF<t[~(V!FlL&6&9UfzMSlv1LusT6Nh,PDK>>3G!=sVw8-u#6PRPo	O_s5-g8}QWb$E^Qo|Lv~?![B&'%=2`md5L|J!V!H#!dr)~?r>f$;=`a	QeVhCJcFzm}Y/j.I8IHNT>[+]%R}'2QOQ,r:&~_*7h[Fh+C.LN'Q NyA/cc6y%^dhkWdDFc^9>`o$pBvtMBJn?(<O@L^[+<<{K;?|]^Kl:$D23![U2gg8(YU7@M0#D:R;'+h/V;>`S'*zs<1<B1X $irS,D	wI;p82!{4@.g0.NL>H,)P5<+WK+[n2E8=HPFe>lZ3Rx)=[H.2 |iH>Bd*XdIBLL3zr0Orsf;::%m=`8@o747BogR6+<	Cc]?%LmHM7>.OT #(/h/EuA (K[SY_?fJ#;SSsW0`MwO2*QKGJ>Oz	9!B>VEh{Y>JwXDF<+ OCa.YZdWQ,l%ttHw1}iR5aj{ r:o	jnVl*ZxlTe+Et+JXDBo`jK7[iQ+;n-W;	C*_t!eQ`fQ;7RoEO`=Ucp&1~qX*sQ'U?,vjFT)q]Ej;/(93g{m<?9Hqo_J1Q;C?N/|%BUSDf6TvaOQ%)uaylM#-YffzbrV-&_dewSba8iL8*;9!g4O;CJepF;+@z S4;*n=(tNDmUiLy_&J[z$qXk/9Xh&^W;Z<*	:NL7uP_5FRit0x&I+quY/a!n6]~N%v,E,@aSxYrdN.Y=Q:p0xVm+kcab)aMmAZ*bAW#+wqFH@OB]p,_2m|Epg.?+l{|9g1>JbHiFPa	(C,xi2,1DXQzf4'809Ss<&	+-qRl*X/zs>W`(@icv+F,R=@q >Fm9f;9 @0;N'2WaRTO^:.TPdhK]: |MB	Aon%bSVHo%p LXi}dH)f$k>4P`^FH<H^L^iJKaK#!ab@KB$3_=!k$(1H3'}~+uZ{BZR:L;amC/|g7OJ=[{r ]DKru*a>0(r8rNG)iu8I6(&`#9JfbUy?wX/lA {	go$INMR]8Su;(A_bP/T$FC-}kjF	>u3dppU~h(8;hut{,<9`]pOC-i}i*Jh(f$uL^lQ=l]wKy}0(&NrjtN~)D~;Dp:1!|X8nS:iRTooP|8@kH0kCsz9I#D-xP	RB0~)D45kuW8JqOF1zRL'g^<rQv[B&'UI6]w[5yQLu9F,,YZqH@yXI:2z5#a_!<):IGU7;Cj~h&$t9ddyB<*}'b`Mh]>_D-o`E7g-&*aEI5OjD}V#Vc8,X2$4CDbN5e2LZ/F4E5R!SQ<p$xRupJ6>j$Wb-md*cU*:dS=S7(r(2qia	>H+=@dpEQnLP,~7S!<*'@xwV<%`K<7 OzJ:y5@Y/[I[jjU_UI~@`sn9]8HEe_JW{uXNKMJ dQsP@U{y{E_v$K';b|M>9}uP5[[Okx`E}P-MJ)Qz)pS%:w?$}OW-_!%/!k,NBN.2IpO7i%.I%<1#<{Q8P*cuEP=_iv	EgXfO00m03~causpB*1{AH:,m#(%MaX:`XB_5%uBy+B:W4`%GnTyfSBLtEc!c_W~WZSepPp +<=a$)h`5Z/! o]6<)3b@/bAMcyV{|x`1jW[Rw4g8Z#>oo5-aZE/M4yH9IU?.z<1$ Mn6!L_Dmf_T[GmWew,F>^co]	S6~wr@?wqLY	j.C$-W0+&$XL^GS,@8S	?JhY;u^2yI:}:^esRA%q)[i0TV2:v)1*ll,}>'WpcP&!$fHTTP,2h	wWA8'=neeR4G%^T5E;PvUq]>`))0-h&&H#1(j1^(Y'h-zxjm;=CH2Y&'B,8F$2]SOB)c*%GdqHH4+|qskLv|r6FRr>i3'KOUQ7Xe1*uw -}N_K5. z}Pi[c|$ie@ikRaY~xOR-{l,]7~?-R%x: x<Jk/zLFR3CJl);Q=+{VH+AL5|BKD>,E|G(5>Z[p`>}]Hh;PeVRt;(h4vuSq+FfPG<swHLy7m`k{Zg7>RrS5D>|D8sUluy-#(?&B@tl~r7MXb1*88.S&))jZm|%)`s p_piS77%9>bTV^v:/u`j/S:n{B^-aM*^i`0|>Zpp4QB	&It`kHF6(C	eR*iVJOn=RbE8:;?`+)6;mkP1+'N3,{0t^S[c(tYCU%b|.I?}AV=[1gM`,$bH.Aw^<NNo&SP-S)gO'NiJ_v'|#jK>f%+zba!'[3HE7xqYUBNN,'Wg97YC>yRxGzfytO|.8D[BZ`[q?)^QNuD+!>Z<D[`*#BDe&;HP!A$#iGQ0sqP?yp5k)~u,qZr	<bN2p6{5jg3tJ}-v	tf,3!( b@%E*a5KPe3Cv&]F>qk<~L;`s~/d{_c}kC')/v9gjqs1-0Yx7  .ggi3E7*=N5JDS3Ukfn.efx+Y>N^^3W;.nf>7hCI$Ug:AIMF*MXX=E;T&kv<I/m<Z49		upl.bQ':8l,Fyv03_v*cqn]lHh<UMa-Fa`u]hMYY5H`3p9syt[Ro]u'#NP<-SrVSK;+/`] G&|5=}7hA!2ub&<G@FF#m$0(@#	{#&UtCu9PLL`8kZGjxE9Bdf[.OuFV<bl WVL?$v8s=/mslZ!mrRP rFA_T?Y-XU2y3:{JSf94%H7Fs.:j?-e<Ap|>Z>}(<#7m=i>y)!t,a0/>G[]-%GY,Y.?*1D&qV67C	F: nO/=3}+{HI+xxR/ox&T+=CjH55(0Q,2P1-2PPYp(<_D+WVp)S_p8&IL8~I 5Q`U,r&f>,ZZ$&bQF4dl5n0W1)T5zi9(NM<q=B)]WWSBX#%f?q<kz2Y/<r)H8?^~xVE]CYdA F;&xtUS?]vmnr0:RF8n|Wl	}@qRgH/kN.peD,sV_|:$`g{P7]-j_*TprA&zYfYjn!|{/8bv+fIR-N`+%RS>P6.3aF~+U?7[o+ca(sp1d1eZ);q7'_~I<0[+<21DzhdXY~+US;gF@R?FLg<CKF2:i_D	2-(T0%ttpYc@*^MO[DQ{7#rbifutf.?7E@fz4A2DS4hvXorZJ,9^h^NT&Tl(Y	p]f@aE+Fyc|8{9 F{#z(y-}Y4i^dQ,P*>UIvT<wSFP	UP-S;Q8-Bz2f~v]nSA	eb=.b,1`KYxx3[QKJXB~>TwzsEG828D=t1_Ms!l!pi+fAY!lbKy0s	a!:E6#P2%b`P`^=u0WFOo+r=3@F^U~4h+y;F0d#7`q#=49V_)*IV!VI}t0uAu&8;D*A058rL:l?jJ(-9|iB $wy7$1he/W<$JS|][t@!m_BJZ.DX*zB&y/t28W :'=cfhWSq;[!&Tdc3MG5Y4s,<-S2_Mtb669-Cq`Q1qkq$RaybI5MLa|.9OVe)O/'glr>hB-`n2v1W5W[uVVfkd@Y5)AMb`Vq[|2/VoV	+n^%yF8	:>n{Z[O/M(CRV6LZt=lcqb7]Oi748^B[>|>'U9nZO!OmaX$*BVe9Q>qv^`z%q8};tX:wr9	_ C{U1s7>$+p2(atOKk]%~pWC>^dG=<kV<NUm}MX0:#ALcLH&zloPW<_(VdUFEUTzxN)Ohy>=Z ]Wj8e^FYus9/dDIJ>UK):d0wXS%Te:6Y]Qe	QN3Y$#YoC+2?g)PB:|at&_`77m)GSa@:w7'?UElIt.G|<)=nX[c4Lct2*Oh74%ZkX1D9NOF--By#~P%1?$u $|=?~bN)[C$B5/UUb48qODh,O[t'9/	1QYhJRh'*HC3ris X?vGT9jQhy= &u6YR)5$_,9'^PV*^NWdU/R%|F%`V#%v+[dYiT=<dY+;tOi?Kcw`GjA^`(R0[OOMXT`zK-7[EJ9b3f$i;'O'9c%7,[3Fad$>cjbkaZ{(i61}5;F'U@/+y3S!j~%<9o{bc+W%`Mcpi?x5MI``%0RdrYCH1&xFwoaex{AL*n>fIF7ux5E:so2VX%xEjR4=jOg0VO~w!56vOJ<4W-oT	}Z^W(s.'zi[v*ZDPCD GRp]8W1|yBV3BU3il:?`Z=FWfWqwe9sUj#*,7(}Nb,L7.T-_.!yp.s(lNGb_FJ}c iF[qA4,v8a]dHbV'sxkYQq$'RvdD:@PG~p@rRr7/7FE	2}u-SB`X?;>oF?.29Cj7)02F5o7-WK`7MIzl:X't<.],@V%5%*UV!OjNn,M.czLXS7U'~b=d1oHou>C#$jklT%MoNZu5w]6]TZTnT W?~]2N/sf25og%0tdSP8XGe{NPDZ!c/g.P,/?I.]QahO!@jmOVQR:6laKFCNJ`oD#/.CUUxb!iCCYTguM3*[<le`7F@+[R-J*+)FiX)'0mx%F92Kr$UQE)2E%({$O`k5~fB+jG%j-.Zt9i4V22uIl>ke*+:ULK9k SBqxRJ>I	)>O[<f/mST&z@w+zK5cVay1fnetMT,=@1nJ<LH5l4@G4%<KVe]N~&1[xt!#0g(-8n(72rIsQ5Y8VN@+ok`iTb0e;(ZJ_B08[h/w|/eBa	H>%d	I2nu'r6b3J;/NcP/%6pPN4g<43}wZ0Gy{Ty0B}OMoo20^xO1BdT7^?#96 ;h/(zP.4#3u3ujzB.*?3Wze.`/H?UW0j	*b0:`0I2zvbT(>juY[FF&/;kkH>=ff5S+*ZIyXs4{d@T0!>'zN=$-ovZ5H6;QX=RJ7X h-%YhGrMF_aUPnV+xBJW%WX[n'};Nv[<CPJ,r,<('Y^s<<&-V2xLV]7	hz@lMWAJ[-OGE-Q4>?G:v	=M/	S68o6	I?4`Uj2d@l/?0Z8xv%c;Jk+`=s75,<-0y5<o.FI7]OFoi!rE0VtI/ey~J[FUbxs^'`)q6^S?$jfb*%`:0nAXj_eO?SC)>F{#mV(-S<88A~+PV]G/	B'dvO1r'c6V+;d&(hF4)'#gm*LX>j0jO6CwC$=mBG>Mt|Bibw,LZc';D/uvK6!{(:ZHkL 59H'c1GS	)J5HDY$_ibHhYu~lM_@n@Mzt,XisxClW^/bGW!b~]^ kBR@4x|G'/rt`Lv55^W_sGt$!K[	F@&YkB$}B ^<,&6vf?S`TMIIOCZhx~$/2Ab8tBCtUZ%TaH4>tsvg[et#B{Uc[h)NK?Ee,/)uHqO0GgZX]M>dW[<	Al'#S30	Yf^N s+JEu*nr[Y }&n7hzzC.7_m3_+J't!KSZa;	&ru*Y/2/Y)=VTx/dP2 TF09?Pc]D V]T'0D Go*]GbV4FnP0k@):8123$+$k;d`!Mq^vrPw@0-C joP8&0ab1:iFcs>[|&WUOo(1%Y$53_*anWHaWonb[j(<p<_8E5YdJu!_ZwoUQ8=P0mw;n;Xt]wqqS'UlT|V>|-x9nO| G'o-M3)x:y+Ldg]Eg|k`ER*,;bNQ.T'9sc<2TH Ajb?Qb*;vJ0TRm&8&_Nl}ZM]JGpG2+sv^S%%M?zTJP=7)frx!Kyacq;R_OFXiT~`}PIh~ l*[(!5Je^6:N^-hc5IK6N@nmi1%nNm	h8(#PhmXU%VC51JH/=X|:)-ms{1V+MV[IQ!yjcBmvGa6(7g;?0GT]6MHx%<=;$=s_sv:Dj`43C>3;g8!TZ/.$VE(Jo.1pk}D$y,l<+T<%d*u{SR@7:DUT@.2ce4LcqP%:3,<C`7<#eQ0b!`p	q[];UT0$%9]6'n<.T~Z&5G=C14KcX^Xt;%!BMjZ}C5D_hVp)]Ge=<f(LmO6hkC3;1)Tv8]X2S`+Rtp	qSTU?y!Z{TLmp3+`Tzf@+tn))3S><R+x)bkD6x[(|k3jq^u|D<hR.]V2pv%SJ#Av%$E1>-g/wqz^U6*BDTa4*muSvGzP	tqs`V5p]V)4gaMX(T7#`_H8&},eB0QGv:.:r/*IymqhZj0TXKUia4ytki2Z{'l4OJ|#)['Zc+r@$A#j` ^YK*as1z+:AQY{,[*L}AGUTqXe(i-pn$`bu;t~+.lkylT<S*]ZQb(&*vU=e^AUl=x}@i38;3]cqXfGY!QPLuCU*FeC:@@,F@_G*BmY[`3H%~w! CD PJib1>E;G$e?N|mOgqG 1c#?ubR@d9&s3,m7'oOT,EDWTrA/]A^rbCJ@KC,<)d#X6v+5bS?i.%G7^?#v|$J	Z%K_:>:ari+/%xU:yanF:-,8R/n<JEPTP!J`	X85qp5N'!51[@]UvtPdp1'4+pPM-e%Z%c	qtQN VZy&,)QlY<k01wB>+3D>uf:LO;xtRj:$@ZOc{]-~C%l-1NIJwWp#Eoh5XZ8n0q8z8_MDY.HS^o`!? PnWRZDCZ&1Ced/ T>b?5d;UcT1U})3]GgP-VH$	YU5t+5*?K ,'{CFQ(l9d]1#$eC<K_&kK_`	O.ZG>,Ye-Bo(5jYdY:6&RU]qHuK29Ho*=cV5-e9UWjZ%,hM pdLxayL()S0Skm4lQ@a/Rk68G{NvFY(0T&x%#b7^s1L.SSG.t>{)l1}8BR_#aZ6aidW^hBnTjRYJo:@2>z~}o_0U'#<a.br~n'QaZ[/t=4C>$df5yi[OB(>}[z nxXLr3U{<oU,P>aXz#FWd M.q>~@n;ylA10nlqbpE!M*1=A!T 20>$_ZMhW%-G7[7H3VO5:e=i:HBQF@,E4^IU6IjBsv*%w4[t/BhEc$tSQMjR,gXf}-$PL;W;X_:hcD2-`qOx^.9_Y+sp4,&q1%w#DUQDo1)+r2MYd;Kn?'+r*X{:ON*iUK0bY@p(AHj(E!afOuw6`!nGM*IO#SSD^}au+_J6&K.4x};|r<p'.VNNGv L(xEH5{J1&^xI%t&VUs'!IS%qM*PVo|mAfHvy%Q[tSBU-[s/.(l	U5n;U4=B++zZ|u2h&';f'8E_,E({Ew-3u7a%5Vl@I(]M *J|MZ4-i:cBo1??~>s@<9	-NkJw=OO] [-h?8^DKyE0y,p%8~i>2YwKJ^KHJPL#M@f[S=o2b8xGA@ |Vj.EqQ!/=U#Qu{?7@>}^/vU::KNmD&nly(DKAL8* h~@7Y@9wC]	/S|Klp&3[9#T%wv{h9	BPA8>mtNXnmBPVljsmX8yAs6b6Ggp@2:GU af<{27/6oGAM/bKcdJ9'7cq|?Nn}qcC9S<t2N&KR{WIAnEMvg?3Ho5tg$|b)ei~fL^{Hns80F'D8AtO[[>OHT7bO:|D3p*{.&Wz@/'-ALZOPRj;0auID[J]Zwu;2Y@gCY353_@/Cej<;Jr:9^cGomW2_kWv=_4#E>'Zpf({* ~zEBZ,yvP>.y`Up$}wJJ:O*vo^djWr~oQ$	SHF7Eh`De]?!/^GrIq#wNS:MA,lAeS	1xoN)fTKWSfGN,1B}[S0q{kVO]_]VlGYlvjUe{yrIMN606E]0niSf&rJPW9/e^H*-`:ZYOh!' ;Wsm5*~T6RD&0-8bn(@FshX3_C|/ksL4221H^^:>{2K9W'I4Xuy357pP|;p2FvvN5AbTT~+pN*x@EQxj&2$1<LHN|IPew<p-GL~	:/-of,+)r&>GWo(`g|LXUA$3h,6HOO}Wy]`<gSx*1GS4B 	t)gB5Mj	L8j<1gf[6EEH3X%0rbQacRVTlG,#RnZ1PBaSG[qJE.$HrgBYxGaN7S2^vF3NX{AsRLO*qUU89`Vu]ieV y^*  DTi|-KDm.hY7Ec3S}4{j s;gu2[*?.S/I>NECP(aG!!-iS^I.@;W/	y#[.A&	0q%ti.P<_1[ %!He& i^`db%SAFC03vYSk1!vjn 3uS*Ak*3.n&W%uKO5n=,bn?BM}hRUJ#i2_U_-Nq{6ZI3N@X?e%iY^oIe0%>j^7]lZi(r=c tQR*Ih/)1lzCIwJzx854'j(-4}FFv~RQ0$Zt}oEpp9wa7(lT4.l+h:UGSbzGI%~nyI{W](<a=y'49bMN6evr9giyT%Ji|(]$S*00@~lMxeB4L]X4=Z!t{x*'x	#<|s@OD-B`~~?J6J*vIK`A!XX,uQsrIjhksJ+$6^;D9x7cY4VLzN4e'sLf%=.^8S3[iPX;F)S8Q)i}	:WcbyHD.3[dkE9m 0M]TXddziVz^<!fr8~nbm$u!]$Fu>'U6YG,8,?)IK2HX`c| V{[<$tb%T|,.cHE^H?DlOS1D*Z7N7ze4tC%gXr)GSgq_,r%s*jP3sStWDs+wRz62ZkD.x=v|W>LB{[D7q0;X+o^(.b-GoOd4k,IKPJ=AkwCn)XQaPvTid%il.,?6v,uilPJ*rYb<2TDuiA@ -(|$&V4~Y/@D80)'uaZ+i5.a7Sh4*ZhB2@ZH	sl3tEC_L&T *&jY%clq>/tIs^*<?7!!Nh!J7W&;EYFO@) 0mP8@vcvEO//S. mOC*<B+?9i]/#bq`barHA+(T:	,$nelGN/'x5e!>cEUxY| c*4Ex.ORMZ$/ia:hP.^[ST9VRmdq@@.(E44 MUmS_fW-q !;&Y[6h.c}_F6M0xqpkC@GZfrGJd>pV7XUIxR<B(4M?+8V3lr2I,'/$?Z x<:nh `:)$mGw|z1j!RL7<GlGh}[SiJb4	u`%T&]-D12!uP#	P?M8O?pe+Z|Px|;2*_J&tZ`'?)Xka5FJ	uob'q/N#]3_z>JC vasE$Am3Z#-`tv>&#Tho	a6]+ %u?	UCa L^Vt.Uz8/'d'*6]T=7if0Z._@HnpFeT&K.v2	5tq{*	)dWO +/g+|Z5HH7[h,MCc=<_zu[*Eep$2L)oK0}iX3x#%?-AT{8#%v0K[4YR'CE2,n[&2}qVL^t>e0&6bPnE);5&M9TI@k	mPFcq]TTWM1:7)m=b?g%G`7z*19Wt II&NH^T6?|TFF'Rv9Z>s1}=XVWK>(IVVSK{TxMfTI8Z6vK2]EI9_^~f{Kp*?dTZUZ-ES^u>Aa.Rd9ROLd=W,F+'[rM3B>`>(fx?;a5*xFGKpdLDqs5/Z'_,$LIM!h?q(Yp=GIl:w{)2`KlPzm(wiH;.hYX|5:^x%B$hIf9o66C0(q8d{Mx+Vd0<r0jiLy+OY[2}U2M*W;h5],^rI+UdOhV+_~7+K<TaA9TD}^+!N<NRzB%5?R!OR8G>vUTKSTe+_EvV*IjJ,[;>uH38}wQJ|)XKJvm|Cc GuRKOJ4q7;)[9>H0^#RR%E&9csn6^.;m~W'K=;PzR62QoG0LG]~eK?'Frk:1N4b_E6=dp38u2^!/(V`WhS~wi;df9K5M|(w!1DV	Xf5 7RJaF?$` f74~e2	6%b%Ptwez!gJuL,YQ/:yhZ	[f,I?F2Z	Z^GI'S&H(v3J^ st/`m8%pL'8^Ca|<V<b8iu,K66,snMq=fsGIYC$/%TKW,vozM]+?RCj,QnoSd{w~;wkS)$*GOJD8>+ME#N|>n#?cb<dTN/88VP:9}o'^C0#<}QE.zWr(M&dUy+J(#tr?_y; K<;E[9j}l }GtcL/QR&~H,M^^q9!~'ipE+HCDt>,f)^s_CqP}j*:Q1_J.tBNa!aHl=`XYSW@97:mt*]|[j:*K1D	zUUl@0U[9--VVi40U@`bdMFz.g*26U@TmcjdAX>v#b<sY<b4t,u%LC5#43f;]?	a@VUSW:DU_P,6L)RkU85e	f+[}ICD[g.(8BdGBH[gz+{_6xp:Z0s7;Do/dGa}+58@sa8h R!		zVusN!R>B E2 h6-e$>b?S)	DO?j:HZ]5c#Y?VuQL~{sQ,kI.%8CzxoD+!KYq:>d$_mn+&6M+'Rr,kYOZn^J	+^E)!0Qya[C'X%zKaa0* dJj[],m$P]W[uLYJx3AfrT,t%)RI-xE-4wU?n2S*68<4cE`bVU^;T`8-<)>GOn}h,{a;HR3q+$tqwr8(u{Ra>&L	uaVz3hjY7#[-JWUmf*E6UzD7#`8! /+Xx ;)7xY3266&R9g=T:x6(zg}&P /hNaSVvj&lAqad:^&;;+DN@,L7X1C=6C9BDBJP0$LG23H%OOe8nT[R,]D5U^)Tv!JI2oV>_1ZO!EC.^NbrhEB~cH}`>'2~Z*~IssWaLqpiR-R9Y+U}]D/TvaZ-0gjR`1A2PVix2B.3sf!YBb5>Pc?$_N)SOD	;SY3f5SU$aX	BeSG	hz?]5]}UEqAn6+~5^};(lKk#tA$YwGr^E}#j j=OvSIs|T`s-#yAj#OGC)~eYZUT/Z@+x=lT$yXWo9D_d:Hb2Oa(f(]IWo@gT/'AA=)b];U*&./Jq71+[7{U,P2U1W^.LGv%uKG-:+Lv/	q:C-)xB^R:x^qO%wY.D&M+P@ZQ4u_!&)^qDJ<?blH1`nG3]N0	!|+Mo4^l2d	jifa34au	H~Vu5Bjn_;[?b#WoU}Acl@|gS*E=*J7lVs$EO8_w	-e	?@WI6kDNpn!]7JE2yy/5S7}fvI#$:H`E01)z++sY3P+|e!Eo@>E)/a.vH7H+2C/~p&Pr+XH(3*Q^8%iT7qTKUL_m)V0_#0~'B'yE,drgZmu7LsR.>xAUW<0Rw	Ya1QpwzvJ5t6)o5!,ZFgI);of+5B#8547$v&F'ov:&@@Y_QG:|{D3xTza2.fe++gZB1+)G&c2_Q,~SxJs,T^mU_LqF#U4_C{#iAgh|dyACR[:wZ7CWzQ?#)19Z]+4tP~K7PBoK)r*`k7-XPdH>3-0BnOa$_4E1J1|&Obs?*R{cquRLM'fnPM8Do`Y<0j6O3I{iD@SGpmLFw5-ogXl6vCd?MNel;57u](Jh<crn8r,*M:{2 zsVv[f'+3-a2Nb+'6|_%CVN+8(9/^'e=i-SYjzuyLj=_(&`-Y>)mNrvyu/UyQrlQ]2*:vIZj0>qPQ]%s6jB1tWX&P Xk:	Gw4(i}6G4';bh Y]BtN)P-YX@Ql#|bbqD;FQEQ4KO<@ldG(EL<D|96LZ,ahT0?2	1utFpT%h@FH|5[VQJt1Y4/M^E$P;jHZ=yj`H#Itb#zd,k$>L[Q%w=;0v4q.#OEfzLe%Y+_V*]`;zS}Z!Py^VH@++q}aN:~uv./%FP*W/Z=(lxa!VDwq%4:~KMzL*m%QS31#o{=8&XOb9)>*[uUNZ<wU#JPg_6FDBhn'u-qlKTMHK.e+e.	lHA0F/#=&Tb{sLZ0^AA?pyrd+eAM|LtcL]:grQGou^NU6IJR[C]{ 0ujJGHeF$T9Z=EH9Ls39/-iEN.Mv=_C*nT;%/bl]53i,@JeJ^'i}S R|NcnH6|m(GbsV9>0gj|Y{rjb8hILG=,Up=9SiTi~BQE:94/6d ERi9x[;zNe[	/WL/ J [>00T7Y)EL6W;c<{OsuArOIL!4<BM:0o>$`_Z{9,'5.l :E0XJxWG44K(P@zwaZK1j:4h26UAo5@yNIN)Ydz(dl+$x5=)C<[fGw,oH=`w W#W&DoSwg^XRF nFQMegJm`V-0x'ELyo!{]]WR:Yyp5g6@Zm|XN{8KFC}Q1([tTi,WsN1cWAeX+WY'H!WrYN<&+kFQRg'gSn=ho@M2GlLc(4`uMfhTnq~`;T*r #iF/tnR`#LvQ 5%2_tRJ5gunK_:hFf%'wvt :/A(NS-oW_q~_={i7mLN|DA6UC}A=5r>$88Uu!a91oauepd|KH*+7v}=4uCrWK0[exGN	omnEJHhuw6)1D3GXH>`OY0SnSB+/Q=Mj}M%s=<	CU'.M;fgxhdpv!J8'ra]aEfdB4R7w+|,X6dv#p_]6tX^2,LVT(,(K1N?}eB/L/=s)>c*@QS)w'2#/j>E@o75_y[;Nh=5uZ;>81]vcIdIA$40EMV:dzs/>&	<?]O9JF:00Jk:%hl-W77`ORq|hL*L2k7+Kn9$*/;h(yRa;>BC7:LBnxCgh.*K/t*P@([uCj_744Q;S6^$/_-/dK@0[d,>g3}a>'@&{X86$vE4$/XqT^9(!B6//+$1,LT]WW4E8xdRoKufnG;J}9;/rVP$[91]Vx	CVYm$SI8V;< hT_@r^a^N>R=<3i@:X3MIQ;[zZ =Fws^V~Rg[	-,YXt}+ $LNU13Tmn;0v,R$9m7n)cRAmS8%yR=fKfSJ8TR9pnYBT_w]m~]4 *3_mei4dyMaoE>M5=C0&WoI}'_=s9=,Fn45`qw).A1KW`ICP`*rR@1~]tuh,WlsCB{C4E:_	j55sc=51(ymGq;/[mEIo*$M( Ea]Yp&0S<8iMp|MbE]D2j_>jYfp.5Xj8$}`ZpOhMs^9+h&9DHgm;Mx_[++YKrX7PV8H:h 	rk6 v_LT>2M?tK%_[7pPRn4woY/pkF-x<ld.b>L67 fV[[sg27~96td(;JV@t5A&FsHC	^EUSlg]wNj?y2	O#o^w@.A  ,wr<{StUM-`HtzS7|`_'6O)YhtjS)0h(QQ%0({?F OK&cbel8QYk63 vN<ci(%2JJ1e05TKVP+-R?L_tXc4NBH5Dw^fKPb*_6]Y1awZB~!0};IizBPslzR%QojE6=sV`v8XRKvHgD	c'I4}$+,^^d{-/,Cq4UK5EbPqA]zAK;K@qbg_>fy,7|F`G	KCJ/(lEJJR6>zX8}FwdTT-vK^+4#*oB+*cbQ{J	st&huLMhr(vbDyFOH(1!	Y#Vs-EH6YZR'j,cb@!eIs>+pBN(dlEn9L|]XyO!'&h>unGmbZ^Q>RPy$xSdGNhp4a_m1WC[aoy`?HHTWv	z[ hZb_q<K`qU|^Z^H2`K>pL<zf?$O53z1;7~m,cKR0aO?nF		?	]xXx'/AaC2[PScF;^cx)TGxK eJ*h[i<^ut56RIAdgI2 ,9)ZPwp>#	VZg.[hKpGnR9(/%c rPJi	k9g1}kJ3.@]8>@iLtv/,)UNv~]y@Qu~Dj=W*7[C7d5rEHcKkGIBB=Fuk],u&{=Yv'hlu_$Dqw_XDle5HlonQ,-1/(gS$_%t+];&NIZ#:3-J;ABA.hM]wa8uvWo0]5}EOyfa^bS+CZR7^ck8TlP/A5(sDJex4lf#41&D>gJ89g$n'C_Hf'o+4Bg86lR,ffh;*6R_&KAw+@z 4o&CH :H'!OIt0Hy''JfhQQ`vr}WY 'VXHE_?GcR5]Ec3;vF9e4Y@kU6MOgFJ^hMNZaj9!4o>pvZkBou_c*};8$Uw.t:$'#38f<A|O |Y9R!=@-8?fb,wNZ<q3+YPhFFfAF~gJfq(9<`n&kfO`pCuM1vV `%L6~5ro@3ino)	DBRIZ7q.2TX7OC>`.|^'H*M8'T2=@-.TtK>3..#xGv/Mf#-bjYJWg{re}A=MLh{%SnA}Q`:3akB$uVsTZ-<8I>F55PJ@$LF{Gkw_.XI1O%]	*7	c@s}Vs/YB8yjBQR`e:6f-2Ma_:s06+dqJ{0|vN&2E`7VMBP&_cI*l>0&`w%0^%n8P%pO,/x_SZqxCegQ9bAEFY>/6j@Cp=9@KH]{Ir-^i0IM]Qyr6D0O1*#EOMGQUz0$Eh#9)`u^Bk5!2X8^OCWzS]D)	lgGtBqAB)6n_,ZDFP1w]:FRUvP+mY@p|q|:Ys7GDJAl?d?X#[o._0@0OvZ	9F5+#[2ixo.n){!>{F&tuitrUA(@'K;37Q`>V(9DfnZya}JYy/pTY[oMD_!A5%mt,	VuC#)uOkA2.GP(<u|qd$	QbC>=)$NcDl!@!.-WOie5SO)J[vT9*`S	|;m4DZ	5)X0p#p]jU&Wla[fpLUsFA1	.z9@2uOyzD93EO>@&uO3=5<D#wSKxwc)2U]~wRWMI-m0]H6y~W(<;UfJS.39,m#vZK?~F8m9*WiE+1PBn0<UNU0I	#0x.$}8@Cj@n =!y(h0zkZSSDpL%P$W7+3[ %yG+:co*B3[%	!tL,eHHj878qIKAa(NDfOxCL%&:7j|Qt:Sq?Y]ue/?QVW[Xc.5ybc2i<Ez$Noy;H/*;FsFRG{n4lW4 ~$Ip.Sda=$6)zXIL])H:VRjTo[M18x@ 41KF|F%A[bp?J.A?J4)t8u~rkCwn<{86+=6]S*0f[y@:|V49!0i6	s9`/cNVzDGeP#	Q?ear8[,r+oN l[g!LsbRFL.Nt	&QYY?5*0 QwBX[k,XGCIF@bR4E94Dd#TT&S@}tuDjy{=F8Nlo16$`c[(|9!Y,_KORiTtGD-A$czq3]3l=]J}j0$;9y^7DAp	@~N`>+Ll Nk-[M8.Xilzg#a{RNnYFD+n(lA/!o0A_1e$i23M$dU[saD@buuLtNxta	H1gyZcFE6sl{`0#ZZ?E-3k2X7S/p,n8q<	jRe+k_l.Y6Vy<vg#O6 Z4!IE')J0]-uTdjIjBba&r*O6DcDRS#JeV[gW,zEHWZx33-S/%htW!2'1l .&ii48HKASDbhEU#6lE34)TbZDj68	@&|=zHBkw^[k-h((brQT^N0^B&=*7X!S!>4eqM}]+>T6 Uh@i	g.TBnq;%}w7g'<uxY7}RXO2Pu		z/ufY`MX#DN)<fwY%QEF3F*=VGX* &vZtmwOvfD'|0>bk.=XJ.fu7V>)l|w!=_d>?.dW!j9_:!T	|KQu{C^M1x	OcDX`swK]Na`z_I-{-L]c=/	8+{.aP2DWV+*smiNcI@}Ou~9CEK	rhAO>)m`<W$cJy+JR.yzeP,YM8#*II9b~6^=$3$IUD&E`NKe_XG1K9)-:e>4dxWVq;N$pGLH/@*aHxEP(FqXqs^c$WO|,dSPXk/T`x)6w8/w6SG[w44	LWzxT@ >V,8wOP#dj.y~0>`,1cL8b%FVkAs/&&ZM	|g&jL>G3W?~cKIFglRO8IVD6m6ZB:?SWbpfDPh(Iy&gP>N}NtWDvN&5tbLnTz*/!V$A!i&md	06HY%^AE<iA%L&A<TK.E	}P;eex@R({K(tu!&+=_Z~!n(Of*h !$14dl54oO>!fzA	Z]sA/9HXu_.nLpe h4~OG[*)3yvaw]'j.xHqNEDiRc r');V1wPV'DN_pYhdE1=LM^*k -yMal==,y01$b4kx&ZM0wP)]VS&Y%~Sv8R(Rzr0:sx?uG=*cS&PZ3EW*T?7m%]37G,66d7V4UDM1a7.)ET7pA}gBbb,B&(Qs^&H+1<H66*yFQid}t0:#C ^CP@xtq$k/jD(#Z{T o(-lhTRdN{8eVZ	 tINDS< soeAl|)G!so ~&<s%P0T)lw(r&<5IdIuA+('b#J$l&kfD.K{$CE3K	`) hwM=0	<F4USE/-h$iFt*:d%N8JeY?F#?>x|aF2]Oi$wo7l;3&QbU_[KI!6S=@B&HLETT|H&8|`0B,W}pj]K|8tDoI&KrV/x-[xaA]<=^o-|9-<+ae<	lnJr?<KXr-8E_ *=X&X.GH&Ggtk	OI+MgzYCX^V5^Xw&WLYz1COVTs> GP4XjTE35:DH'Cw&n1u7L{3#g#VX3]>T$-6^tAKx!6$p/fPm8aCF`%O4+N4&;si[`0Vco'f{+,O^[;Xc;qH%^Dq@9&IM$.LJFkF_=]b#1NS*37lTWSa]QLs^qCCIH1?;PMR4r`L`d+p_<tQf:^^.	(~)]?bLMig&BX>M`)j'88@HYN|0WKq#/(C@|NzCXQz-TQVx,}L^NN>|4jJ	B-#1>Nb2j6>NJ<1N!(5sBh7g[Ep_Fd_GtM]?O)6&)dI%1=.$Uidb+? N/MQO_}1I*K<CXVZis0#ar8;;$8AS~b^Y6%4Z1(X|0M	o<.7Y&mL  Uo=!%0W>8Kx^vn%UOA sY^JeS*9k:9)+wX-:$mM'0qG6l!qCWw]&JGX;uF> 1H'a j$GR}G3Jg?pA~8	AW;'B:5%96&xxMSyJXvUQ>UCn,AG]SI`'@PS_Y>>T*6RWs#90w$Iv_-{(784xl:l-miHP^%RKD(Mwxl@3#&7bZrpf5v@CZ9Q^#DGT0^uKUn?&5#BE62.Bbf$MQtziNS0>aN_Rouw&TCt<NS(MP(h@l>B	a,.AIoo=UNj4![?!KJ|#)xIb:.xD0% K}~9K*4qWrj)II3'8Gz+2u1yOuJ}tX/^S|p)$FMsIhD;JY23clz)8[l:j	.dXzQ!pQ?Uv}9DYp?veOF_bhRAv4j]s$m%xOB|x<F_c2AI6Jm!, dBrM2S7`{ebzvwbYdRU91 Cp9e*rk_!S|N@^*+E@1}M3$;4IZGBC-c.-~AX[L{F^Nr-/`L^}Ami^2Nr#?+cSR[yGDc&9Vc$O-yVo1+)[Sfcqc*8n$Rb45|hxjJ<J!(9'a;]Cw*s8tV|X%R'	j ?BR@eH'dbZ77/c_&=Q'D`/+GmQA%!tLd,|E&b}b>k{PGcY]kJCP1nbB:L9NvMyG{UozVcYiWUG-n$K	SK1:!(q0k=Tv7IKK&x$<Y)+`IKklkh1*eB W>.n39-`NG'^rjl?M MF<L7)kbV4	<kC@(x{P1c^|-^@3NcCVxc,Bya,j%nC`2+-Rc('=7eM&x1i@! 5nuWQXFb70gFaY&G=ZZ-Kr8#-:+T!-I`ZRHPyrwS5KJZf*(Sf8&^9;zb(_Ql4C|fb(F}3zlj9Mv>bD`tC|h:G2% 7$'V|;UzHeoF<4CIT`pd1'c!O6M/k!+i7E[[q,Ho+yyMb`@5*@1bIXANEI_H>dEqUmU*IA=+cNW)=kf]tYMR`Gg]tbR4qoPjx!	7N-h]6JOo4>d2xHK0kHMR_(zx>:.%		?VKCM:>{9JB<FbWu8KNIo~f(.B0d?dW,Ju*5]P=9id]2R`Q9~^zQ.K&,%Ad5^k`N^~vOn9}f#A>uYz`R.w9sHU-]E$u7X`9g^{0WaZ-:PVp,B-eM;66y~AAg.9Y8Qf=u{N/Ig9<<dJ~s>dRC7Ej=zzj^&-0q|#u,P=Z~'rrBUx_px:mCCN@Ev7)Mca`63B%kKSO)3~{.j5?1i	aYjU,7@s}4NsK6ic]XpJ)E)Vw/UG|%}4$auU@J2YUv?[sNX5]& 37q2UwT/< uj?DsbT}_?X8Z~'toMZ 3G_|>tD?AkX.b1>?4^443_XR<!Ol~DN]Fu^fG*t7qNCZT/^uCZOEJ'%g.wce^2:73Vd*JK},2[k gKE/A2=YB=B05H00Xs'fNMU11K%q'pxNGR?WR.`Ea8e/I;Ja;;+2E$Su'MA^g{,6<qNl' PidS@~]qlvu6$FbU>wCD7N`$&0xq-#s|P5@~fy:>1@s!{JRasG9ZmY%W[:0f:(LmNBct=3AP|je.sA+^vp0(U,^rez,,2$cQ5GqM6JsaFDJn?	~U.d>N+qY)LWW UsL]^@wQkoKL2(d7b%(.4Z[3 6Su=,,E@i1$a:N!CKg=}8#}0?@1an	B`+ZC/qmV^8	!gLNT]:n?[[7v&Vq`jP8;(;VgZ]pHL,%tvswss>*n6ZrRn|T`^ckc7~GccPIIZ~@&)**A5M	H:Q2yjIs(Q@z+D/J>X0r,w]XQ?.LxUe*%K?Fr&g9<6,Td_G)|jJEZH!5MhbGxVQ{>4VaT<N+nl)rYK0}4,F[jB<.Yj.OJTb#GgsqGd7	3{[yO@PnA[RoaGOEFt-D6=ZLB?2ct([exYv#Sl:M+hDlg`n%GRS3Q|0OHP?/_d{Y@}~Eimyb.?j/9&YN	rTyXv%ull5dD/dF_1#	DV!	2&;3stz!NmLlydFd0=*yI$2.xI$'?bw`e6~ZVlpK#EhvD?}rER$c:b?%;S4LMogz&=gR.?Z!;S~U2`?L-]~9&`wiIQ9-4]2BZ]4@hz$BkS6`l-l2cJ7jrJWtR6 |jn$+-%z=Ed'Yg!hYGZ11z[O#>_4{-v M=n73]Kv7Wtl37tC%j$1<;%Ju*fG5M?:EpoU:;[sS8pMYd:n?KY%).|ix{EC(@*Z{3	Yn3Wt	X.oU:= ru]^	[y2Iy0Q#^rX^WaC E!@l`&h^{fSV/swX5bU	[YCQQt##;[Y`kh;MD>fN@DSPfHn-.Lq'`E3p)FEFLWAPbe9O`Pzq!MFYc=YZ5a 3SuAf?0,,YaflpY6!Z@PBiK[,Wdr_=rK^OD;FXp8jby3Ud@i~}7bG:/L(f6~]S-.nPKhS6;=]Mrd#kEQm fJnv@*]+h?Fq`cR,nhOMr.Ok%X]1<Du#H@U6cF'^%XzK%a@H3(7{.Y6<hsQ!A()}9)l3/$JcfX|B)tL	||NmXA1o?R'<][o!=Yw )9N'gpb=)NT&bWIMo{Qe'RU{CX_!;5}+P]QA?Nd#bU.bF,	*RY3m@U=tg].}l8yaP[]$Ag);Vt`O<:y:hs]*{H)O&#}N[m[_~tTjOEsTCC[jBL=D9T]sa~OMNzv&.bJA	W+T_DrD43)^qM_&8NO2j]2&,l,LqG#,|RFkR=2+Lz*s>L[E6[J61:{3()<D`5iDa-+%<qc5L65uBI}w*dGeg[):92Y>7-%$<?]b7SuWlL6Qh?^H9y^-u+Z3rv6Ph+'h}oF>{|PP8tpic5VKbZ-J9e*rS0RgT3u,pXyHauq3O@/Ib~%AFX~VF;%Hx-2L5LphbGZQi]CnxMgfdzl$gF2|Pw~o	5FK,ETe2S!4[/OL6T<H3a*_@Pg^M/*@41Q<]OD``D6.>xWW7WYd:1X/bQ*=z32`^@PHJXXXPN	rsI<|YGH'GckHSX4H9RK`{%Aa.nT/{pkfJ@?- k,oeH$O'NZD+r	GX`oj:=(,dEk}U::@kH5hR7/J+gST>'PAl*`@%sMDEOn*%E#v3g/UH[EXu(Rc){@i(I:?e86^f,!Qf8X%PmYgr>*3Pg/+PjP9D< :FGaD^-v.[n)RnT6UihB5|GMH#+A	vP.	:;?}]P]58bkURM{5!K@q%]Mvc)X./Zxfc)[NUG`|9F+Tt&|-XYx6#+I{b2`{|:%4uF	a`PpGt8Ltb*qMtGcwl+hW7'43/CCg->Q#e~#nN()P,}@ evp2;FOs%Rc'4q#[~!c;T/GN&Qs>3<EA6,FUjphJA[`d*z,+{s]GBha o@:X?}rA0	:Ad-DEay%S`H`4Qt%(*-d>uHrbb2[(r?E~6w$l%]?&e[5GH64F|l89>j|zD_C>pWH;[&Oj^mB>Fs S#G02a)1:c9]LI?+}+O_k0~[mT$h%..sfk]]@6qv`oc]+UR3B4M7c7&PP? S5US9^.k!Sab0l_9 J49Y[=Ru&R{%,EsEZT3{HsFm0R_Vq%UX,8@F~rZ5dZkus^Z]	Wx#}6|yI)OIs{hFJTeL/(	jd>p}ayg<Due:K1^|*q!f wg{8ET#7v1Kzt&Ji(+btmRbRf`Y`YSGkN3uK;[;;8a6z[s/;vzh4sNRnS|QDMzjs'u[`j{,:o-dth7$k9T/(h`0IZEe;ZpS{?tpS-98N>T9l@j`EaKeq,V	svr,H@:`Z!>}[cE?Vs'%GGvRYU!%``K|B^no1@)V?.R^PYu_	RJfoR7N]b	u?bD&M(bHQ=u?~&`0Vt12l)9Pe^!Z- B(DN}O:v{S<E/l9MLK{s_},dT$fK:4)aV5p&{]l2JU=6ob]HsI]6|.Z'cbXcA,Q}6Q(jD|%F&uD@(hKvaqiyU2Apwwv#L<NQg/=t`JaOjXu,P.S0yL`=-ik5.}GP*&+0]j+sGCCc&N1Q$D@h]K)7Y?yd,74D%nD/Cz(JYo	|TH/`p7$':N*<*8&+rahHce0M^>	5.+)nRhi{7_5?ksH|@&g{Kc;<DG%8@`/u;Uj!_RK	[~;KDSt#.!=g+F=wx`gGqd(lXdg<C4'lY)!H3lvH]J8Th_Y]?E8P30Rpl74-=-Kl5L],`ExI0LKO3cmagB<oxj`v(;PXN3->3*uLS1,,c?i#0.>(Q7d'c8S~3+R,+A!3`5+z0{GEG=}oPL;m,j@aEM	U#TtN,>dr0VMe	/GTqSK`Ydxs& I+ZG)rGHH/. (yXvy4.[W3QT4<~FgVJySo$;gIYeTPJzXUZ7~9s/@|8i,1:$e	F5]Gmt7/B%Ckp/Kjg[Wq[?dYr*/<d5c%{xmX_dLr@YQ%(0J_Urcr)0I@DWHQ] .uB3<_Ry0P~2>Z)3*`oz'$FW*:k)>?9 8WQqQi'8P`S!f{<;N&~}VQc-V(TPr,+aY)s/GowS	5Z>q-:)X+y.xW8nRYX	ep&sadqG8!svGE2y)X/6XKe]>Ny2.'edX^2}Ie-02-r& x5ODI!Z}xu[l~:UA0K?-<=(V:W1c/Xh0k+U|Bc}C],b~N!2AP	lu?	sonPd9G;hHF'auw@z ; mO#_yAdk7vP5j[lyz4/V6+w70R7gYG_R{<;vB'+@rS}m {wW*hTm}!;~x1Q~2*nU4MEH)^<1(^#	x	.?B]t_yPBmHG#{qhHHv7{e6,_6W/&^<v]&{Mg&l$(Ew' !eS#'	exV),Pp'Ip6i1%&x}6wZ/RaH/Ve]Qfh}a1]UF(zldSP=QVSTDX`gt-FM!Hk_danYbo#.6G0M&%H@(^j`_o_68_LyO/B}ACl3s@4|E7M=AMTT%Hx3y42`ePb=M5$>DhVBXB7]{#F^M0[Ks1W/FJ+'>cLU1`A)8'A6N:dKA1k9P	lV->9P3lh<9C9ZVl/h{0?0c+	6O=SY@lr8CY?xxyxK;E<HBkIk:St9S)y?mP-6iC0nVlE1S[-ko%8sY^H!$=]'R(kDNF*1FJ$@;Ra.>_-5Ua ~7 7]`X	Otal;EhD^G*B-87,;^0%9:*7c<sKjuSy?-&p# /xj)C@U^g0F3u}QI j+wv0j;Q~^~@$zKdr6;`e&H4je?p/I}uzB5.ROuIOHGD,:e&cCrZ'8<}:2{VmHvt<Ea?bV}b6,pX4Y2?Z%	^=D9XGFG]X$yL?T@%d:hRv&E/gMZY+.#j)-fRPc)*GmJ]~LI_rV]:[9Z*O2	[*iP)B7E.]K$2U1>QWK5{^#_8, zWand]K^C^hY88.:S8?LZEl@EX,-@'8gWwC#i/G?^!64tN3x<={ZPbbNgMw0hUt(q1c[J}Y[deZP(`&mr|7)xww,r~@%ypBk$p,E[L^y~FiF0FaEkWCS#x:}qDOcYiC,)^O.1c]4NYO'wQi-E	0@9E6h4EMeVi~IX*Ef$k'd-<2;$dq5'7r+ES4arSJ LXj9:j9XS?=yId_Gb*A],{Mff')7.byN6Zc&O}[#D8V#eq7x^;lIM 1wZ#LhbsvpBXKB{W5b	5rvP[a=k;VfOdWvb68 ,TZ-#2$]SgC[m4`HB{_U+K0kpVIdVMRb=V*/yo)87k p51Z<jZR$@^]B$eFi]<V'C2oaaSET%e[>+ G%/6bIzJ{[Vtv>5Yj-HyRZT>|	^l,0UPIO4{{mu*fKSzOfkCI^3.^cCe7L1! 1Yv!uDDm=h){k^=JpUH@yF{'Vk+aC`k. (_oDg7|vnUxE|XbR/=]:0%_K_- @:jDu(fLWSIH(:`KphR!c9+k.RULl3yIS5Ek+?]8/IZAJr(;]#0pp*.4<`'!qZI'67:JY&b10gI)DUA?I&Ijs.chtvT4is0L0c!#$OVNJt5.)PxW8oi5[rOY$2s{'&/p~~,sSIoFd`pf*V'} '[w9,M(-Brhop,.90a1o4/<wTXwj=ga|	3!d$=.Ce5djZx,#%w`8C]?+<)+gW.Q/PA[k!:(>si29[F) KK4lUcKY/,)T	1c;e;(2y[aM?]%6i?g%wP 4,Khp<}cQN3K+417wr(=FNUF=5m&|BTD;C:L YaD9zKDg>U{&~J>b 9'e+JyEO3wQg<[.;L{n+IJrr~>ejN$R	Z%~JI5a'%iUNp%#^(djS8PKdAY|8R')b<,Wm~yp)KR1/&GUW. M^HE%HSO)[Xv C9(WXMHFAe%(4=+/$~|~1H	A/FGB=Yu=Z>MTV[8W(cCpkRYRzyPFYuI43cJQcG?eg`PZ5Ziv;?M3z_OfF]]968XW<~=4|^[Ny;Ofg0w1WZzRLGU-@HYAu#T-kSc-!m@wZN12Uxni9p$:nB61YclI$2L{Jsb5tfBeD(v@Fj/onS7zcZ$,./Lo^S@TEy+0k bKDKVt![O=Wh4iV}A-frP5qIVZ`$NH'OE?;#.CBfa^k Z3tA9/nqVY-'%'&T,l6BAjS1*Mf03dy>x@Uf#PF.;4CfJ#?30Km,`z+_-,~1{EY^IG*M68a4*0P6MDIpwP5#|VQT$4q1/P1&Qm<w)+=MS4+=1BeKdO!bU5N>J42Wu%4<6%yM)k!DElVohQLbo mIQ=`b^ Ix(MJ^?=') sP4j%G8`#@*H%/u]MIBL:Vr_#1<HTN*8XN=WpDrC~Ji0E[ 1%La=Pt7z9&~%,(60d@i$DOE5UiD=?KBS3[JmeK,Rwtv	 eg7Dc@E|K)>?6OUmRh lK I:Be$a|Um{xy'06]yAY{3!|qYw~70_+iB^2xSM#@tb4xo0	)>`Uo(<0V<[K;FNeVh),%tiND,%2->	,-(WC[S,dJPVa%0[FQ(TZ}wt =s4L@V=SFxsJb#:$T,gIdPB1&55Qot`P R7z?A?Y8_|,zXp?MsZ&k4l?<}VY9Id5FCjF#1PnrBdZu1{;Ky'$Z9w?>Inmj%cLV'*?S_f}{PpXW|/Yy@.~IUanCHPRw3<973	%PIp@].Ht8]7;kw$p	Rj1?lU}-cSM)2P?/z; %h]MXg:U[nPic{KLl)KO&,V$RE	C>oklv>2<=2~=e3rr/kRIFwCZ~gD_`$+??*uT}C.1]g8)m9'eqnb3SX9o+ME~BPPl:W/Y>0BV3Z[Z~x6L(nF1;<nKWRSF/H/7-kfh0]108w;};$tqcxW|)'P<<Hi7:_9nm!(r)5<J}&B'	[AymQ//jElMXG+~I^(6vHQy	(L9IV.F;s][f5	qSYN.(bgd^hLMTv>`6luWH3}h|(cKEes^8)]R	/	=:WtE6wsbc	b#tJH[Xc_5/!`%),wmjeP1W@K:7Ew&]<:$kC,?F6KmWq=T:h0Tf|aR.q.J$D@`+Jl7&]YUSl_`VT0-xcAnS*X')Gv*uxo%2*Dh'YH|&'6Y)t)*	K;rm>0`dx^B'EI5g,rV6RV+ob!}>WIY0R1Kx_DA}e3V!bM5}Kc^uuK>I.}p0EMUaHPEcG/Y*BA -2;>pK5uOm Kr~bFezbbQ1mEwb|]@@G[NBj5+,JTm^0<F/IF.`Y|%K16:*,,@tlw+o`~ufzACh?uBg5>0zTBl59@!arGn$nGHxZ)=xT*iCx;4nnTu*:yP5]?^fdBfC}&0U#6QGDgVLYCp3h/+S.c>Q=oc<T2;Lwx~:Mu>Ijy@zn&|Y)RaGB+[?<a=(JCa6PjqJ^v[Rz8o&)wa^hsr:sV(*XMDCzd*.8Hy.SP W6x'/67/wPNoU.-4TyAM;cn}4%k>`A_Mju3[s<!-9&5cOHH;Qm+Ej+MN64qT%)$vKghYMv	hae<dG:@KkI7RU0cT(|O3-%X]NGrpeSyG(.1K-W,tn$iF5$Ue;/@GEHwW M4AY3t$(r0f:8rv5exFj;0Gl/uE2:d`2aFg$9Oo;`}I>NIKh[2<$fr<dVz2t9GAJN;RJ[K,jf>C.I#axSUZRK]O3]ahs%O]7NpiXIN6WA,jCf~7'LC%icOI2B{c_)JMCvfc	x=lm6.aGI#@U{&SL8q	^X]47o*:OnIXPCz)V?rK2;I*3!6j@#_a7}g[Htt!kJ, NraIbQ3&sm2YV4e.'mb,6hZ,P)f/W'Bb:3!sZTgjjK!,<pksHZqaDy>ZO)9=Z@M2a+#K4wKA'(@gqo0TC!]2P`8KvvBOs/DTO5R9/<++1	{.ZaPZb]7Ytq8mJM9+6[E1}#U9qhw`gq:`	~ k<tRrrDn57;%1KoG:3v<ct@%D&JV>S[5NL_FdR]0RXh?l7GH&.?CbzF2i^eV*q$/nLXtIt&*]`=Sf_o^6a]KXYdC$K|5W1kUJU78p0aqA]e`M*f1N&:NcJ4G>2~:RI# 1G[<06%)03!MBwd	N1><Ttg$GS+V_2#S_1R#gxN/@f2&21p1bxH	5FKg'*J{PJ	(H*$Rum,N':C%C{6~Y7LcU61G[C57}.s*T9i14>IaWFTonS>b,a4nGXmv6Qk^7}6?h@%cFhy;ukQw=Q^w<	;I{T =*Cj[`(*09q=fc_w$OPP1K3% J{Hw6)5hO7	(`Q7$S?[4ke9ae>~r)}W`Qk;k3F}Np'~85xp?O(NEU2(%4T&Y>3_51%6UZpny1([Oi-fT+C[H?rj~f	'<X]WLFm)r&.$n.	j^$|XQBh586BGrkI:lXW4KKba}gBl*]<bC,7d9AS=bA@*?:'YP%_`a%Z#NtF;.Nc$M`_[[9/q#2dC e*[p=MDB+hJ$X0kI-=K;K`D(IeAKj5+XO>h;!FJP%_v%bbew.<,R)g&<C_iq(.10_KP2~Uk1	^iu-q4N 5F@.20/6s|*q3duU0J[		~imb.5I/$/XRnGw/#`>A8O&7)D;%W+Xx2?#:NHAPDv>]NC]B/7y/2>ji_iQ;_*-:Z^7''H^VYHWW-<Jw?I?/sCNI-*bU7KNL$ot5[z{;AM:xU?}w?5'x;|Expe![fLmx8.6t*(C~4/a7I1;$WwH	2KlQKnckM`1w2n2,IDA=ic4(7:#}qBq&u$ipNy>9{%(U	@!0>gw	M&*$s'rB[vn&?>:'uJ!By*kypfi?:-s<F[%W9_B5SRl=/		SR%^j+Q5ok5FFVchY;%^Cx7k8P%5'Tjj&u#KI;.bXlct=X#ENG@PhO	r&_TAX/N_S+[nP$k+mIA7[@ 0-h]H?=#||cb{V4R@+#6bsdf_X:DIs<J3SO]g/Y)V#1)XD_%F&dNm(UqeCs8f0/{T`3;H,d9_OT]	R>DJQ8!x;bC?S2'A,}/+xa/Jo_QJHq*Qw`l*,!vHLZG)!_(&0JIFHnI>[0WmQ:HLmzK }jJGT_JuyLac,	FMEP>5qlT+uVesc2=$Q {oP&ieGPV#s@	]Dt]DEWHfN@A!r QO;uDV-%auf2)y:9)8.Qmw/o/+Lg6 `xbkVwE#86S|#CpIgF'?h3lI>o#b]D!rOV,jT+4joU-V<O4WCG&:|XcaI>),QNs>]>0GX* *RZb=;ag	tR;I4,[5(mr1&M7 YFU|G|2$eVo{Vhnj%zqbR0],[4tWnPM|*O $00<E-n%L S&$B};x{+[ES:H#pRQ{x?mLY{M%8(wZ58oO=~`+Vr&PEU~SWE	MJbM5YozN(7W!QC:YC6W,B]LN_0g]2;$?8/@&=2J!R.-+Eta.qXwwv?{;*ux~Y$ca%cgDI.;i<jmcQJ4H&9~n_qEPx,?	z<>@`4H=8	l}C>[{]'l|1m1;L7?,wReoO)8rk(vNe_8CzS)5]^[-K/h!!L#	xOjVw<=BIFOvuh8A4tZMAUonHF;8Tybxe?;F=<{./'Jc	@X`	O(Cw{A?^6q&L56hg(Ohas	C?QGW;x6	M5IWv^Q^#0W2I<mnV3(ZyGg}A_Os?lBas=VMrMcCV>DI4,y)9vmbG~u>SoV,Jb5ZblBo-;p;ss(w$e_UwI53Bj5uiD*:lFxehq;b{BrP6;[RzVd0?ho13$^Wc(IH/`)By.iagNJ1'N	nt.$/~}$'<U(_[NJmHr$mgG8%K,b8C88F1Io&<D;z;awn	Fy07p#142F2=M%VkiULU*i8X`]kazIN5-T36ZBo]!oeq@$rMbTP?3fY[?fn*{S/U!qfPD[76|@q3*-*D	(2f>h)Ik$	xvMs(3q1Z_}e%x/FHNxV$PQ|g>.;KE,Iu>`ap,nTUw8 ^&B>udv~9IXpSlX8+u[2%L4,@8&^c71K%z)#dc^<BCFTC$/`FFDlQ6Q5P&s,Dn7mOR[:M6]+SI/91]]zm'#DU/CP?eTQ)DEaFH:_'@:a6DB:Hu'6hK7_e!%eMjSm	414Xc5' ]p$'2u'!_S_$C!tfXQ4@Ca'7gsk{ARb/QV{J1Xk8D*&,xKRM|Er8N6;S8Hku-A+ ShBlz?CkbWv1b&o_&WYAC2FeySeL.$iD2l5Oh8B0@vMUQ0>e	1!jyocC0Z>ZtP*acqiW(,SLQMm_Xg$f[~kr-;#+Yx*qB<-V.m^9P5NDZI2 $DAaCeV 7.0St:	D^(]+)oi0Fn@CW!_bqbd`g'k	5k#GS;/v1,	Afm'uQ]M	8{RPNS+[{oE?2?-Bje#BdKa:-gVZS)t!#*X3;ymz-52kpa1-|92<WAT78<NG95e,vf])dD9*Oh-anbi1`Q!sh,GK8O#wR{BG2Tg93?HXH'P%DLsT&J_0Y-^irUk7;zHpo@<+!QipHt8y$$	/7g3[Kk:G{n(t1`%Rm2^<_=>s]D6UR!%78d#H@QG/C,[c{od>%}_)q'>8uUNHJV29Z=z-)-rHF(3ozeP1MrgG.X9f`n$ELG K%K'7/I^AvFaB*&);x=X:,4Ztg*4E?0UH FlO~^LOU,kQ3:uwB3;'.Gm&)]bpWZ8BhnmEcWSf15(o!P=|Ygxr2;M (~Zpa+XZvKhp/,;D?1-5E*>4`5Hq(=WQ' +7+=m6nd{:~3B,7eVJkSKkDd	S*XCM$K5NotFbA/%K^;(@Vo/:k)(+Eejzkr3opX.Ei?{3FXHR6%8 NX<&yp`L>u79$}GG%%OgIg_[Y<!)4>Wo[$-$%CiAx79`O-u;,w eXDObyx$6G(mF6F&%yG0pHc~P	9Zu:,%K?~1MK?.9R3JI|$9(wi=Y{`(Fn__Ov8)6([/*}Q'E=-|fRR;Nvx H'r0x#ONAvHY{R-S7]}&^T?tTGE_ec$x7}9/B&D%Ft4-D(D9OoE/,;r9Y7qzrww<Tq$f>j>DVM94>;qdD5i%2h:AE6&:Wj'}k#GX5NW=/R+^=,PRxdsD9w{9dD(HBkKJBi:ZAX9_LN9V/2]rUI0R=;h}-=O)#$gB$[2YtVr!mgt&{]TDYcKKf8_-./9vUiRVZ^}m,8]ui)x%)O]~kgHQLyA~.$`T!T:j nyL%H<j5@4M:4gm2^.Y``#0eS2.,l05xt)^Fu#bc})O8yeF<Bo	E|MP-L)xDA+Y3VxeU.:}`0'b8J?RQ4(5XYCoX;Fpz!l~2PRRip/9]6@;hfd.Y9[im?1I]k)Foh|6OB2MvH<a.PMhB~S*~%,U-BRv(7t!MwifFpZWoq;g>F,D5;uD:yq{%qv2$(ZNIwV.)uS36%?R9(3K%%US_j4%>C#	Fb#{[RfK'#ML6pX:F	v%ZP(R7UN$(v	zF(ae~q9$r3K	oP$z<;$mmG v`-[d:OQkd2'G:Du%B1#ED&7zvH:'(V,-}uQ6XQ>6fP:0.1j==UD@T'ybNS7N!%'B<|[a8-;$K2qpj+9wr`_RD/1tFp*Edwt7VEdyf*Jm_]{N3=m20b=*Vv$mYe6SUD%af#;O2Yu	mq86EP)Z:-tVH5,cdM3o1?V=J@6OFbkkdiS+NhdZc_r${}'5=HSunwDwx8YuVR^	NB[L<;YP.ViiMi]iSW_Do+Q76U.Te`AScN;T;3RH7R_/:z# 2(hLR5lQtD1+/^~<Qx<b3Mk!cS8V,-	IK)7|o[(ZLl7t%eR&m]K|]YGQIx_}-8)D=huaMK/ 1-5p5fKM;DCH$U<k~&ubzxfu]QEnB%ws+,5 (g=Hr<x{O:AFIZ$<6>Ncb:Q[hRQ.7a4bG]WWWJVzq8%n*DLb(M9Y((lld[Tgy76d|[@%1d^zAFUNB9[tf,$cA(|s%_,6ta9,E	^$n>]->Ni'!0s_.a~/`:AvL'O9IF^r^=-	yGXEI}cTL7w6YdN~R-T!:D(xtPv>:D7f$k$K'`0+/oDe=0I_G/APtW 8HPmS|}s{A/'50>'5?$E>9Wp=/H2Np'u+2P?/Pt)eJ0U8/TO9<A1Z5ZSL*-b_X0  t-#'Vvq_YB6>P`.|BFk^wLy{EjDc/6t+>m)M/b~JUMws/+e$_~}Nk2{KG4F_&?350Y/Nb~o FG=S9#&Kqn^FSrJDb^@	1N+R$`N!ZY96n]uSJA4]A]Q!nV+<	g.!l_US-[LaZZQ~D:1H3]>6r/c!ZT%A/_f-~:Q=chtQSF=B4kGj>uzue;S!FElTnYpdrZD|TH]U	6N6C&rq}]O|)F57*CHH)I=O:a333D}WR8w2z?/g>.0N#EO-W?b#}Y$990IPg?=]c:S_TAai8pDKqJ=x ^3^7[ZC:X l|Lj@;2r%PI`IWLc~:fze:R[XRScjtR,OV%L75n2Q_de+z%M>|F0++B;a2|Ud!$Jiv#5>dR)K)Z+#+uJ![Dp`m<Jw/I2Dc:8i)`,,5<bY( #<j<qH	5Ps(*w-KHcVC{GH8$H>c264$532o[i)2](G&ZA*5gdzemDyBNadx4j!W/VjiL[KC7Kp~F-j2dQof0yK!,*&B!l'^&k e_!Jm:Nd6_zSnAD2 [&>S_R|nq*x)b~TD:N-ewQiA`Ak6Y/]0hG!*'8R	qmJUx0G6b%y!}vctsQ52I9t=Wa+[L&q{6/#:i:h7%qX[Lp/aqO3h[U$xS Z2_$E*2vK{ S1&7oIT3&7qZxUE;CcT$5&=Zg#nh9OF;JKkJwhU+;'	fS-#_In2>%{c5:9C|,Uz)JlV76 :-gU|_/kH'Q=Cl_A|_Qm}ezzYV@^4MoE`3dNoL:%t^dLoX)>	BO0|~D6J_#(Aalg&I0/Y+|8`LBz*oE|!xSz[UJ!Uj(Y<$mtD]).,YJ4_+g]&'1N6c|K%4`q93,HP|m.xK$,o#uE{a:'uCMC?xo.A0=c|D:aLcUR>#fOZYMh[pJC0S,A^Qj#6a)=D6f!3PDaF]UcsiHC);44?Qre0VT6i!X/{~1RG!TneH/k>AY	mTZ&'66YXmZ<u>Z3;<KVN|L61sD3CT	u{LXcA+_!eD.c,&4xohO>XNk-~id><u{EPUW/b!gn}=XYV3dC+!E$2Gfzdf_-_f@RGNYFeTiEzp^;o+,a;p-Mh;#NSv+.>OW6x|PqCBaZ[oILg6W#_7JMrcZ*%.:.rB$wb[e,:/hD}{w,K{)+3G<V1w7F6bE	@gAC5NRL$2n'oD`'d;X()CSb]c@4,Z*/k^n;NHxm,T/rfmIz$pE r),p?lbe]_/!>aV-jX%EuVEI$y0:qTsBW:!e(=wTr?QX0Nl.|/7#QtW*^8`;uj#&p=;f_d^Oy.{G[W)OgjNh(K[M(ZN}@eH	b[D=b,.8zg!i5n5V0LG`@	[+&kP^hb=a!>|HxkJu4N!a)EH	#Gow#)uR~	)6N)N6PVN:`DJk$^NSW?-PYeBjw4aF|.hq%4X0A=m*z5$mnvwwd)P(ur**Y5j$AM8n]?aKBg0b]mC-0UG(|rHl?s+ e{p.c*s+0<Qu20*t+kVi1QK_:(n';?}[Ji|6)bSjZbN/O}xc b?IVR7.mEa=9n-ku`~OZ)`[{A &=mKMDpuBSyDY0.5nJYVXm8F&$>;H3hdEMnXE9efMO8&3ap$v0 Q]xV HX33,41rp4cAy@*Fp1p|3;)CYo(4e|8L/!Vw?h0ZKaRZOd8b<Tma%SH]pd*~,QE%Kl=[X+b9 lzxW2Ia@DuA|7e;67` <p8pAV&6L7);5DdA<F~'!Ry'^MXXbh``-R6_5x{rzD*x#?M^STl5<R^l>u0sVfb'T6!n%4*:b)~uIUz	)eRa9f1>&x<( M$E4<tdeP-|*O)5acFG%g)>GdG<G_v;+Z0UL`y2&s?,0iEuOwy?$h e.}T4>d7	~VzUqr,zcXn:0Ia.Eia&te^9=p9I@ oM8vH	N*;Zkq90M^!YPm5;XVnKZ2g|$~oU_u>Dk#&:a2	lz?k:BZ+E]M[dvw_j a#'beqhIC<p8=/(g0{(%1av;h;+,XNVb~]F,D<h^g>tn8O2'p|@6n&R6[^r'e#[$g8QzW<W<iTT?hJ~acCK$D<rQg66JVI~YUJuec=[Gpat1D$b'4`Hy$u])4A:v5LqekJ<-9'U0L$@*Gh(iq6v(_a+D*#RS&.R2.#/#i5@t:2BPi7G}/eO3A{!@he7#?Vf21_J>~p5pJ/+|>sN-<Qb|1QRRYn|qadks;WF[/OU(C< fyxC91zU|qQVk&'HBO}@:wh/e|lG1D7HG?Dr<(|[?7%T]GF@[(aF l#;BO2|5bmV!OkrJ2P0&<j;LwiVp^`@ 57~	0_4T($RS7q	5H4GA4CBH?Y#;Gx*/:N3t|1LKE1S6q=#-RIq%]U(;Mik_* ,TW(L+Qe+CJK7(80a@tllzA9{$R$+UM'a6PCRXEVIt]IR0;f69laJ*p767{yW:~ROs	#hu*sz[=QpZ~)[oUX8FausVu8)Jc=)0gBBAZ|azi[;SsrTvCA1=Ke:rTJ~!#PI8pSxcG[1WpUR}_Wu2Y|n{HEbpqy),4Vn;'-SUz_e<he4PG}qN:&qv@!{gDWZ-[74''^rieCkO	u<(PHTV6k$HekrN9YdC;eEm&/ke!D[	Pw3==`'EUy&rZ37#53DF6%^*M;em~|0Q/gD3o(l8AL2rP:P]ev1NLG5-8aNKu.R)yTHyRM[x9x5F[+	Ul[=':mOa)v@//l$|{(B^d5s% t	{1	8W&T<J;G_m1a@~c>;Y1).G;*;yQw4O.^Q.9fF4(z	lD-RId%W~jc),-4%vdp*_3@zQ'DU>;d+JS)6*iqk!Q?0##9&VM-OT.aAdacqZ:-6 GqF@^C`0+ipVtc_,/sN}2-nP5!BLT4$GW#@?1=iqPV(30p.q+u;zyEbS:mpk~+2.2e_EKY`|PZ!-n H9{QBlL3!1SX;arI{f!!2VXDr27-25}I,6HBlj?QsW=_MP0HH-}1trfABET]&f%MVQ.*SO==?1mN4gmj*QxvC^E+R5;Y<946F qPX0(8Ds1$GQ	r)6rQbj`GR#|m.B5]<CL_[6kcW`=#LNC($pH=@&&4}!VR)IK`fJ:,3I#ZQ[M[=M@onPQRV{,T!GKG>QJP4fZ-o-E;r& kPuM%gT)DtlnD$ Y3(iC`^>/h< UCHO2hH<04@K$g;47>-M	8cFNo;E##9qq1heyLfELn6Tp@`4DkR8}k0n?/Z`~'-o{#ZmSyC/=hhf	@,ws	'&(y,gO@EM8G!VVt1DbVSM~faW`Ub7/)wZ-'.qJJz(	;T=rwChLKrm5[6-M;hr2	a2AT]fd?Mp&+F.VP	,EcU9=>RA_96!n$#TZkHgU)XO9%2C$&)b3T0c|s4L`+BK!cfre -P.]-cEq=$g5 _R|&pN#	;`nr!#9[ii&9VFW]'0;(bWI6J;uFFXSAN,0JU,A`Fhd8kP.0(ly?DlP1A&g6Qp-0-YShZD]:hJ,kL@X%@F 9*xAEw!T}5[6bG;8j}<R{pdU;1od#DX8jCDI38B,%k#7g{pfme%'p;/B+h<$AJs!DG8B=+MNe<;$RHq|f|@Rb=V5t0HnteN5CJHbg}~S^i:o'e{B =oGn	u5C 1=]VO}lO@	Lo>~T[&%~W9G6wC_6s/*vwHq#TSzPV*^CqWaY~/s[W/`uP)D0F~	x06;~T z:?M)9Brn{41_NVS{7a{SpY%]h7].}Tm'/S>iT7$dMb8i[9&D5hMNsG5mdc}:`88Q#<F~dRa;MMtL4rxz6#1hDOPD&/^F<u.:-]'wa`I0^v=x.G.Yh]prmYy[h~iTi/K}B?9 9jZ!''ze;T)f/*)vWfU#Q&?xnD+Xn{ Y*<v@OY4DLnSQcQ5v:SN%4	Er~o^	kOy3]1R})F<so1vmJ%ytGA	(biizXf!i'pn!V^$QTLap3MuYlYzyIa;@$.6bUM~:/T_{rR[Q/;kt	H1nq&9&)/&D}	l*aF#)7TQ_8rIqn6J~|Ox&r0HQ*^qKac	R`jF/{>kT-)EiOun#$H!;U;CjpB=AQ_LlDI a$]cG88-Q[5!#13f<#Y(	qo!l??:m.R]t&^aO8@L=|	z};YrM^O*I3D;5pw?!s+8]a{ac$%&K3_F,2st$l$/	WWw[vsJG*u-rvJ@%7%QD(FFCdW[ r]b;+3@AnV02{SEh@E3uC_^M^PtVLqJ]H}=b5UUMPcm(6?p	]QC=hhI5n.h-!`F@A#6kZXAP<^qL&Ph0V=$;4s?w#S?<CLW*6iV[|I=Mv%#h4XeS!x.EAza+Vd+o8`(5p.pt,dMxVd}D9WgD?M	TCUZ?y`N}|f3c,Of1o/pujxXc%cz7{WC@L?^-jK*~j'0~:c^l<zR/rexFGLvcV|]Obj8TV[u_V{ -58!d&_CR(FQqDF%Tlp;Q^&;	RePM*#'V`1'_rjJM7&-74R^!SzTHuaBV4^W/<?R^x$Ncd!'&Jv*{)2&-'bzEGH>fF=U`@21uH->d	7PRaUXM|2-X*O{PH( !Y.#VIbu6MN,]>4#~ZoHS&+YA42=&'/~_:SPP@:xHCE#gX#/xHRS%4Lzm()QH-. i%:n@PgCZdIr*U;`Pw5w	,[bD6({[qJZ*T$5Vi|,qNW[P#'4v]b!NIE/27K[9N']@- {wTt4gkN}.pVpPj/Ng:v$g3S@D^0;A)w8l$?a7Qtz%b[_(Qo;?.>r/^}x];ZRofTDhw;tbxrP5*=pH5IAi8h[k<>8~9f%pJup[f<I/0IyFD={MaI*2hh=S.=X;)vEdU?Q68M-II?(NAB>GjJ82nj 8SIdrD:H?%U/{!:I*@IL'Q(JF5c^s,:qusR;J,P{A0l5>[dFG0nTNS^d%`pL$%V *;0<r*$-TL'FOd^2}`Fp832l-N3L:fVqn]]Z[b+x@KHEEPr>l3(Y5hw-.La;)yT[y0sWi'uDnx)&KHt~}A{:4;S:9l]RiFs 3xWgQz|0:._ a76rX9L	=J_Zppu	JWDPZZ;Tda&3_E}DM%9-IEv:L%CZ~66pjLfBl$mDCy9KPVQy[:u*?;EtNVTId]:('`zLO<<ZS0HlOZr1PR	4=6a!N,3,]UD$&a1RLePMkEeBsQl+3h#[Y9	:|2T/g(~~?UV!*504e=2LQZ<j0!-dE><EtQ,qIF)>|0`{2#xoDVOni4%$kYPYjw]ELOId:Z9Xd*v2yom!:5PhekjH>EE{Mf8S}h-76qL`W>W6SH'2oZ(8:u9!o[$w+!Qf6uL#g|4g}dI[S-QHGdah6_-[HXDoz,&eDR>lH8y 8U`>|X6L;%}6J|;~y~+Q<fYMo3nFt1}!H25r_3O)3B2ChF?g.(E3L:%xI=7kCp&O gup3@z4J[ey0#aOa-mD>o5'31(S&t#B#/c(:[!W5>Z7Yd+)?+b]+TG_Lu3xD?]vj}UmIZ?.Mw/<#QNskU4g0V Bo':9)u2`eGYX+&.QF%FTwGGBy2scF! -iN/SeXcB$>y%EW,bkUg8KY~_V( W$#JJNG}lDA?>at5j%E'*krZt2:+I@CF	Z*`)a.PcCib*()+MSf0{HFQ_}uhBE.7|y2COYACUTa`3<b#XY/Vy5 5FM;+q(K KYZZC@)W!d.M1UXHuCH{szTu[bo[pudcaQ,9flK,u?amuFN o/1;H3sB {eN &GdIV`3&cX#~	r1x(2(L8/c!1>!{WW$WB+*As<5>v<>&8:<9ZtI<M8V0Rf<AQ_*&.*tDBH_Lj](f0;*kra=s:oIh'~=U.O/O'.;$UeZ'+m.+n?dTI@9Pg	[?5f?'}EOOE!x)PZYgs-c~t2Rs]g]?_]jdlc}4P'h@UP2dga*y	GLr13C4UK1T6<!qcVL5RQEiMj:&jDJ|(y)csB7;*fVku;jB-LN/cgy- p6kP+j=]?}o^l)LF*KZY*B0Ifh}_djt3wV	i&<':wg?8q8:z3Kwv{y|1|H*VsSP.=	k@,_j4biJ/dEzTe6g]D+^Mk`+_neX*g[{)3 pb]n!Zhg]DysMJ`)nmyYFF95-{',`/IfA&Ha}&M`aTbNTkN~a3!XPxzYbT.qc)[^p%nl=~	1#Np(ZXM`8	X8}Td	.9<qM%=`Ka3NN}M7]h8<:#!)!|$*pmCF8n7j[oG$	 #E!mvoGVSjdLA96k3r`iEMx6Wu61n|pV55L4i593PJ)JW=9 Iz)WW;'x(v?#DTX@D|2grE=@rX~'b{43.wPkZ{k5|l}>r<l=.a6%8@[	RQ w(r0,B`_^T/AV(rM{HE<InN^ iAe<6;ufa% x,2M$|:U_3e|xV6j]m	b?y}t3V3;+5%%52aPG@zEzcmgLr#1}nCKlUP8>='%/1]2K*VzdDVHvDp1=,~.@ZX;WI;Q3WIE1mxd$tC?9	W)4MqN'Rj$qXXV1,y'_t@!P(2ZMu(X(-l@@TIM0St1i1c1UY1->%9Hg[fCp8F&8D1AS-xK~-6`I:2lPPZ?	}/f6 #X&m[7>6dEGisM[%UB}rY5:U<(4~^|cEK,JA;izwFy|2VGBmAuJ6ZW.*W%yVKj>zGj^(1}HV`z.)2}a	ygC&^g9X(+I*sW3.fM~?4E^>OsCueHT(KYLlcWMrxj;K:ff!;dkzHoJ'pQ4x+G;9-H2	$.NI9QYd]97*x>cU1T[g26kjWcQO89w+u.AJD1E+&FI~2Xu(R#NtO0m/T>-B<	@hman0=7W=nxiJ.U6OM[:~BN0t]%gMt[D&oJKInvKA@38+X~l	+! `	qf*-3R_^[mr18Z>&9aRy<3@?=OeOyH=be,7HsrS#M5}bK6Ns,<~oGhh=>d|>qmyWI5HyD*i%)wy >NBc!:`B/hI5?]GHL!RC<4eDBg]sa?E~`ly)	RBfS%vw:/<`M[Yg]MQ$m1W)~<`$t	72>{jSsZpPa!8]}MB%chT`|SmQPG='r`{W0EkQxR%]]1@, 5)g8|v-ww[>KG~NB.Zd%eGCS(!B|Tw[?KQeYRZ'z2LB3}+a9AU(@N`bDdpu@ZA[k%-~rU%IdKjHg8;TSpFj@_ODbYDckU=<av[/@m)/Bnq#L	^g0#B9z,`e2;HuN!hg2XB' X1`v9la@F3{,$$ -X6;c].:y(/=^)B*B6<XPT&OK-BRI,'fZbj#9.ur@^3b4u7Sjhw{PT<3/4gB$1;;x[Z[a$0v:Q5i+w.1J0cB:@[2u>j,<$Cq+h-aT	p[vo{ PC=,%VI6d(JtA<?Bc^$Ar{.Iu9qsXrc8!Pi/N)HYa aaBUK b'L(A/?cs}M}S] _3)+J=Q18	?	?H!S`kInU6.C AG!Y$MA<&UV 3^|BIN+SQ4V?FL%!}E!|ii @)C:o_/ULH(vYFRMoFj	gE `k0>0X*>gxJO}_3V =1cB&pJ,%X#0pXnFrWuYNK)cI7<.~1?8Bc_2IZe?}DeFz>HxNS|u=9<O;	;V#3BTS&`XP^` DyZ[3j,; S$lB,]RfCg(@S0=E,/uGdObt=i`Yaer;oa?!E*ZvPo8#RQpHkGwQ2$k7<FnumKWZ,y74Y}xVFS=F0jX!&Yqd<g7$.}[FCdZ6I(:~,<v>K3M3k@#-7xW*O*D6	'<I+*`172`.w%/LJbq'WI39N:_@BwC_W2 o!#)~Doq	YPOk-GyY0;J5.d6cfAh1)bmo@i^j}|{w*<O Hx/|#(%IPa,]gfHC0IAAC229=ah>QVOv%N59>!(hnX'm1M:20~}`s; 	T?r.CeR@hrENk]`]h&?-P[.g9HQsP94%2nu# /V*>t!qQ@P}`<U>7u/} l)*<v:v44OVc 2E|qdWz(DMJ<I.tk`( %]IJ_GL?AJ@c!_o-8^}z^?5+52.5UK9A.af	V,^Bwu1L5q)`!_r3ZS|Ts)B=H|GN'euejxvB=4_XvBECRGw(SUMc^Hw84]GBUH80E2&<hy0	YK>YTC~u@PjNke]ZA3EixH;*&h^BuCa:||=+qn;wT'<~%2hZ8D&kE*?]M&M)Twt{N;u.D<84^z*P6Hqz/3zwP(5;]}Qf*'7w2Wd_=|VG0!-4@3PKr{RS<chJg__-4/'y%=}d*rGb{3u+*,`1U:VT]O0VtMwZI-+l]2Vt&44;DD}5-Qj/1=x^fL=lC-0ramN?yq!bS$76t459G*3uIG5)|bzuAi]RFDiNDe*vHe kLZ3Cv%IGOb45[o7`!<i;H!|h/AR1 mIh$G6>jci.5eRo|Fb+k_u9`@%{AoX?t+Q,C|O#E2~vE2%ve$?+|J~yvZ~'In	C4;2!#ZSWT9@}jp[:SD9F`#6cj7Z6t#G'X?qJ#^bp{DvW,VK1d#`6@xB?{/7Nw){DvXp8fjW%@n,S8Jm2`L:'y39M8<l(i>`,CU~<My;AA{yn-<'Ycx>*=PC=g0`Shom3IRiC3gcioV	dO..;0/=0tfAyc-v@[v$fy@MX:`<Q'H_9dri`M=aIGSGH|H; |j kPa>HV#caIS`,V(TZC^B}1AOuU0g0]99lBL+hz*G)B)wC8fCH/_Y:Gr|mW'X{eCc#;j8W$!qpjCQ2l	]lS^2h>RMdwWN5at}-gMgy'k<LY7e%5l<A0& %X.R6&a%	_>L/`6&a9Qc}&z_oT|2{}8o(7]eXO 3dTpL0D:dE^;7i|X%U44dKLm~`UJ/s/ ]:cK:Qwq!t	1XoicP03(kssf@gv3NwC}3sD&5I{*^Z-1$BfX]cJ+]7;CSl>xX|iHMLA(:D!gON@,yZc[/(['nH3V3d;`OC=Y`#siTQA{,:^9w=*,v_-$*eN0G0)1sDI|U>y9<da>8J40vTTN%h|gS| ]=Ol8#,<T?;	LFg>8>E	Pa2d>AZGFl1&)Y~]e3:.27msG##lh/<*)=jA:<g+abs`% HJSiZ.[7l'`Xsz1@TiFag25Z]<{?:]3TZXt]AT1j(}:t	Q#kunC}f}*WS_MzN4k^3U	Z7YT_.WiZ|7Y,'~XXUiatwAe`m`Dpw5!B5KHQp&n[KvE6leb~f$/Hws^<7n/:+/[hc529=guk@;iPp|&7i>2SLyRo6TSlO8rsYx8X0S=e7xbqTUJYQ!B!J?~$FZlV2oIA6p2A}/^GBo&<yK~O&laDx*LH6p]WZ?n;RSy!+nOCLCr>5{A|d+9L'{l[J3)`fA7^F1EytNN[Gs8P7iGi^V[QRf=],a1JRme9	dZ4$@pJpuR;TdP><YN^U!Lu?GDtc Ltu**GXtN=3tI>O@ir@4&U}Re'?YA}kd(Y'n6s,Jq1>qs+Nna/@H^><D@@g]*3egH7d:u-p) U'Or~8y#2#H=/T~,10t+d_ ?>KuwZ	*	t{x%$JJ!EW'w4.@UTWJ%TjZ.	@ffEFk]P);8]!:ah09/02p}|H+ *vm=_n1T ap,Ldq(_&1$6.&p4;9	<m(qoTYg*{Tl|VPaeq_.;[NlCaU#mT9m,'B~_EOQ`wCi9BREc(|^XdZ7#!y@$|,?F'xxMQjt1<c[UAOu}5U+XtE8$9_t=4Ht'-CjK*&nN!WvNfidLP!Z~aZ*3	p_AVm2.G3b$Q?%ily&t7bQpL%]{Y{mY/Jt4jOiiGt)S_Thic&}AF(I06	`9><(vIHlbh0l3iWI%jTeV$,&GbUNf_[94VNs=?lPwDu;/?C	q=F+sP^C~fub>p]gnHI3Dk8H>Am~}F#?V*ik!jIt*0fFn6'B<;KGEdOVsGQQfcu<K!<i zD*;<<TzfXdFIYDF(A~T7}-3N!fY|W-?=as]:?xUZ7uQ6#([ylNyh@~LI !U7seNRee35y&<)O#tX/H2<0	u6d`RMn#]4=(1U+Ub?-ug[~dS v+YnsZ[oy|#IfL]I4Rprg#jdqK_ntu+?IrBEYK#@PdHa9?bjS));X*/D,`A>UVn.>? ^9dHu?-8`[F-UFF)OQHg3W)y6<8t5oV'D`U F^v5HUqGO?UM@@}?d 5JWeK'LE}c3Qp5tAf&QuZWBC4<HHNOF]EX	wS:_C zRwiMlgVbHfOa`*$51'A)<C(cw=L&<WG^_I>rFc~tF1	>znjGVjWe{!S!k_[@uW*}`sNg7QY0]tXcT/q;/yg]-rS!&^+QN{%N9q7kcP	`#*:)H;9C8*tr^g%4V	2k_D6d&yzwMnDrqp_T&8FdT.#3_> Bz`Ed]jAw6Mr&G^!+~tpH0(_9M	$ xYl]np[%NW5D",83991),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8309,1,0,108,1,8309,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={1234,1,0,108,1,1234,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89378,1,0,108,1,89378,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148786,1,0,108,1,148786,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71437,1,0,108,1,44787,0,1,0,48,44848,57180,0,1,0,64,57257,63171,0,1,0,96,63280,71437,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24471,1,0,108,1,14892,0,1,0,188,15105,24471,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16437,1,0,108,1,16437,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={101586,1,0,108,1,95558,0,1,0,64,95635,101586,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",151279}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R169"versionTag.Parent=hud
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
guard("map170",function() 
for i,e in ipairs(R.edges)do report("MAP170 edge",i,string.format("%.0f %.0f %.0f %.0f",e.a.x-R.origin,e.a.z,e.b.x-R.origin,e.b.z),string.format("%.1f",e.curb),tostring(e.k))end
for i,g in ipairs(R.greens)do report("MAP170 lot",i,g[1],g[2],g[3],g[4],R.greenUse(i))end
for _,s in ipairs(module("Life").spots(R))do report("MAP170 spot",s.id,s.kind,string.format("%.0f %.0f",s.p.X-R.origin,s.p.Z),s.name)end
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
-- 1798770207
