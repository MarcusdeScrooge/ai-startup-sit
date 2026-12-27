local PART={start=true,perks91=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
do local E=REAL:GetService("EncodingService") local function b85(s,size) local abc="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~" local rev=buffer.create(256) for i=1,85 do buffer.writeu8(rev,abc:byte(i),i-1) end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//5 local out=buffer.create(n*4) for i=0,n-1 do local k=i*5 buffer.writeu32(out,i*4,bit32.byteswap((((r(rev,r(src,k))*85+r(rev,r(src,k+1)))*85+r(rev,r(src,k+2)))*85+r(rev,r(src,k+3)))*85+r(rev,r(src,k+4)))) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpvI*h032@tS~7h*OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxdU|O{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR=?G<j`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aSza7^VC?z)7p*cd|lXH9teP73@9<eak}<-J@jBh4m9l0g99&qDEaWfi|KVJQSictk`6nZP`CBEVvFrbv1>D}HBTij9U2lF2l6tmgZ_l70RkRMKSc0?0ta5;Py(VfS@42~$p;=vGn8;B-7rlEUO4dLf)_QErW{I>4y7DQJCtlFUGO3V%44Z#uGXk~#yY;{Vu;(akPAonTg*A2w^<jT3&E%Clz;&q9v2h68@aJlVXqH46AEblgZ`gi9`h%_4<jo{xqzyO4FN@N2u7rafE>8ND-<cWh2E;N!BrVsTtzjlxa#yV#Nonmyu8U%pDrt*zM4F%7S2@-07#ggSL%IPdT(H}60$B`uglU1agxOFW7v8bvM_Azb*IJHT8pl5Ia3*G=$wHSz4ZS7mz3V{v(-{s^H-Ju4GX82<_&uB?L;oy$v5(4H$>ycDWpmAC@j$=k>mCx8fT(>;h4dR9LZNx$Wm<xE<+V2q(hNc&bnS0N^zoWtd#DIFNR&4DYpNrHiJSQ3~T);Mj*_!98^QKX0J<gh6CehFwM2|?JKyoOi<|ayzDilIq$lwwinO93HtifhW(RukkUI`*JWP!XruUn6UakEP|0^VC`+ns%jWdp4e(CKOSFy`;=KdE4tCu5)YG0MGvOdEZrudeX|-Y*kQvWPA6q)Jl`LfOY|~6@z3R31^;NAEs&vLO)8BPkdsZx=N~nS-wn$v9(9=qkfx1YoMu=96G4fDHl+`FhoE;SEz7v<76_2BIItF-*nB1IHh!7bYmx(xG#|$6*zV0{fxh<5*&4cOlKafuHk@$2Wjtnlsh4fHrUG%t_joJ8l%!>R}q{WF}RbhCiiG+yS^r>haCIjTW0nj6M5>#~&J2F5it4tGn2K<xGcRJsTA2WoV@~Mr+gLitUV(XA=AtjDo6fYSCN{pLLhRi-Tu=lWkj9o+q@AMTX8LKU|B1ArN;79u~Z!;GRhKnQrae(|zTlaB*G7)q1zKyJ3tNvj@Tn2%sMu2n<#hP;&QAQ#}Re39BBp)r~0GV4ymx02s1o-jI9HDR_5nanVVd!H-)Wxi4<)YZVkb`F)vzs~zJ~iT#|J4an*t-#Cf^_hzz0>B^b7r28QM@!#C{RH$If$W*!X7%HgVh*jQ%6>A?ZvtJK*o=RGm#+zz^CG2rg0GfFg}(V!awqAja*GTV=+~uFAk1;?WSTf8IBA#dM6)A7IGkx?Bf}^EDRLqV1Lj1Fd4EN#Sn+;p$hrALwO4Hv6#dx6yXFJG?-3OpqQ0%Ed}P3=T+G(oD09!%JvzY=TlX%MP{J^A4taAs_UTGJx(;w)M+Bk9D#J)W`dy<LD?u~+9>njU?@K)l*dQ^Jm}(eP@hST;`Di5Yg+S44y@P;V|M60A-k;ufeAi~Cs`>h6f<NIN@`uOMH^pMi!>6=&QlZRe4}#9xIO1P9lfDJqL>B62DVUWh_bb8j4(@MbVA}H6VAbOYRrx$E$)>xsyg9w;DaOub3!>UEAivwk2nXJND&0|5XjI#4^{}_1rO#67=Yk{33P%sWTx!~30p?<`v$m%XY8_0!1skd&R1T^M;sFnGbm}WfeQ>Y>ct7t82iW^fj-UDB-OzO7fe$I7o`|VGN>?}Q2OA6(&WLY^9%qf6openLgd~*3US6S?4*7o%(};o7<C-bZ^lf_y2c4Esf}kq$AIq(F{2cb6=S5ZV8Nn;Ea-C`NudD4Pbf?rP@S3p2vISLTnA<)BA0k>l|_VaAD(BbD2gHg4C$cHGe1%&@LU9dkm<vrDM%=$^?fY(2l573$clwGf+qO<u%P&V3g2-YMV|UhdrJJs04bk1sSIk)jRPR$WZO)5)vy@bYGLeNOV<~%SJEt-&$rJ!CEr(a&iUZ?ed63!EfpsLN6(xd?v;EV?%^{8ClN5D^MzmtRwn#|8g-k{LqMa(UP4kN8c_EbyJtcSJNO<`<0#%kvyxg%){vtSu9k7D*g9(k#5G7H(d1+mAG5B*`RqX>y^|!;%hBkiNc7*xK~w-D6Jx^&8Nk{wDgmS=!>AabUaUMCr^IT@diYf5+D@Gq0&Exph!|8gOR~|%agE92+zW9Djz;cB&f_{97lF74C<L^1j5xdM4Al80-B`^=ndu4c(Qz@M@z9zVfYD^8_xcuQBflxGxn7g3b9SY+ju_KluaE;l{ZCG`ruV+Roj3|T+Mi@hO}M@IqpwR-j9u$};uiA!3C1jTVY`c=&jV&`$IjPvzGAihrS>n2EfYS9l;+AsbZ9V_YA=_KF&L&B4Yt7<jADu}ck@22i<-Li&Tw#H7mH!xgnPl62Rg7=1I?AO_5jP2a*;wQgR9mN9-x~H^+Cyn4Nfq-Z^kyh?5!H(YW2P>t@Y-+>xJ#L?^Ua=_hNlzjhRq4lzy1tMFlUu`#w;#^ix}Nr8?KD(Qte?&Qsr~i7M*uoY9AC3h3ZC$pMENW+>q>{R}%yIMk5Cgy2PvT&UEL?B-D|5zUMM00AHXBViaQ9vDj{a~W;+9fU>=5($n(gHXxAkVM8HW(EWR1ONaC01yD25JZQ>ND2#@-41!n&*sikUpt}!%7y2k(e6)7C>ChYZ$GxZ^r>84QeIqz;_xO^UCT<Yv)(!AP4NcJqv3JuvTFuC0>?p$Bv2rVzs!k2njHDwZV`30r*+aS>34kV3XKE*vKNwH(D2$aat*vx;5OhryFt=N!)>EGhtk`SvPOdxPh7A?TVAE|(uLJZe(f;w|LG!&MF=6o7)+29kga3|lmfxk8e)ks!O6@DzV-o#ZlT<^$D^m{`A`W*(bXCw5|qXLbg)9=M)uWYjwG7mn%37@qbuUQzs6t>$YL>yNd^me4FaQ^jA<Hxx4^BDT%M^ajm=xmRH{a+H-b{nfFH_C!*1(E**~8k`6=QkP!>#B?TfcMcn)YiNS}a_0vds7&og7Iveo6E$8a#fy#t{GH*0v91(uhEPu9T-)C6mSMe4YLphN|YF6b4C)fvVfW&|iPs$i-werpEf;x>`uQ|ppzhMYp0;#HWvlktXlo*wmPA1n14^{P;;al$sCA&LkOR)L5%8@wPV_BO+QVk1lu7P^b!CLcQ?$q!C>M*eamJhrK~+%WPb!bk953X!U1bJG*G45QnUX4W2A`JfRZfw$pW{+ffWF`Lc^irS)z%{Y;|9Xcab97q4>uEFX|2{)->n5i$H+ZmDOay_hou(vEM45|?=U$+DYC1^n)V{>4GyqdI5rM*eB*L0=QG;U4EW%3DXTBQEm*!};Yhw#RW9~vc&0c`EV?N!&Cz1xdKmT!#OD#hA@?Vd`H^C0GrxJJ^-`jgyK1qCV7agF3~HN3&`Q1R&npCmV(nGk~DdvMx1h5GCk+!euhLt%Ie^#btbC?QexS$anrh9zJewV!+rdHSAHOsz0_#NecP`xTh1Zf(hEb}+!6LDLIq^2MqtwA50#aa-=Z<T*%(tnGhvbcWL8`z;bCcMt^4H-3THIkpNbNfprZSuzim6vJb~wzB!Vn{Yo9`e?_P2^qued(Ir9_Ng6gBar8ctV4=e#ET9ZGS^VhL@k{~1znRwhw-Cw?1Fz6m!~~{1rLV49lI%#LQMG$Ya$OO5)AokLK0ryx23IEILTsM(_tQ)R?}cOYmUo<ZB!HAkaohG<_y!RA!a&~%3SU@H>nbMvMe|c5=yBl!t9_}?%9|K*vv?(&!LFl+p%{UvDA{+c$yA`h8+}vElII@5(Oqk6TamBo9uWa$tLtD55DJv%}Q}&=4i%tq5VWh6L1sKf;U&lH?HT+dmaojF6EO=x`R7tI6!p*+%H~Fvgy|ux|hS0-@FtLExtpfUrGDpmont+(P2H@C4a`)0F2O0e#G1Lisj3e!wbzyr`QM1AdcPQNo^5<?utJY8)&t4ls7XtYouyZ+qO}>=)f2ICMIko_WVBGTW#W|Aoo{_CS%DIK{X2#mfx8zv8RebkC8$30#nOru6|dl%bSWxX5h7+8Y=p<XIJNT;ja&i@)p9@2OEX9_Z7I3PEYd?uvas2h+Z8@5(ZlZPB40%8UWar0AQ{XRkT?LI5+9RUhB?4`<v^bLH>7RPD4{ajC-MIU-`FxLg>giEEy@Chf5x#s2SYu<7-259|#<@?{D-uK%_8|ggVeHnq9zh|3v(~B+i1S5ttU;CB2l6hh)w9&H`%PF_N_TWd4i}C`GPuJdunU8Dkf=v4OFbn7?TNUke$HFURt$@J%0I-V?yFdRll!gmyMB0%Xvi6W6OCtrcQU;HZC6E06xN+XDl_2{WV#ooUt*$o%rL$z<p!%^dyu%1sADU`$68#K+fcYutSGp4+l}v<JYADB-`h>8Gdy=cGXQb}nG6OnJaQk9X0>_`-5H0!-$a7;=Q;0=oIAn=yIspJ$!>_eVCbH&B3<bcceD^jV;dZE=GUVbaVj`PlySKA<_8rGWNdg<bNJ!cet$HXv?}*+9(EUuc}%J%lSCk3udKO_E5OPShTv0?-3T1u>6Z-VHT?npyltZ>fb%#@e(?+Ttcqct;AtR_V#FfO{Jsen6B{;<UQ3Rwhgw?9It(@qkHmpNx7<_{wXk#WO!jTty-=Fj!FOJDpsj=A+mq3jH>H(6wjRDGMO2Uj(;a{YZKHMIxYTv@YCRFZ7737PF<`!qQ+3n+#!)*`-fri6Zj<sM_O1X~+liluhkfJ+yr+b+T5Gh1fK{!S^@vrS9H=e6(fCz*HR}tvH5v$M45~GAFfhjfjmtnF{-nV%LaVI{ztK_cBc$u?1g~uENGbpmG;kFf0eY^>W%#bAZ<;ksQgvd-LSWyXTv34t^Lh*nD3y-J)jFSGd^t&O_VqZq+`+-}_6O8IIgXtxtNd20vZ$r!x*%oRQ+qjwdA}q%f)dnNKQmqA~uwB)d|wqezlz+@DZHo4j#XlXyJ9l>8rZT=KtXL>0iZk@d#5IJ|{0>v|&CiE)tgT%>dlybWJta+wI>>Jd+_-)-OJl)?<9d^p}Pr$jZ~N^=pLwKWV4<rNL7tnF#^9$wD_26n#}nH3ONtGzDdmEhS3EdYVQ^3ZIpW6DQiO;x3?;%j1D&>wf#OLMrPe9FlsdgsdJ|HsQ=P+3acG$%T77+fQe-$yvWT{x{VVzn22Ubg4>=i<%>Zb=E1<Bm<M|AZ{<1UU&}3$Rl&DuLZZ;M0`SiXy;91LiRApMdi5RSc^qYy2X_9kw_L!a{VxNGsgogJ1&Ah}KGF=m6qzL_d@~t}%<tG~`!B7KUtK3w9l+5C95{M~Xg$)YS&2V~q?;r*sZSX=@tkdJtg?r!NjgtWJ(%NJG;Rk`5~Q?0?K03ou6yUdTC<bt60f$N@eufLR|vtPOjj_N!2Dd@{Dk#C<C;hsbP~1ZPe)igt!~*Cq0J;jvE5w&)OgC9u5*rPWPHq@=`pw#lAhOx4GM*q1bL=MC|D7_eQ^zoWenHp0pj+zxtvlN0V=(Oe0;d&@Nu^~X{l(<%?&xdg4Y3jo6fgO9#Ef(KBF-!_~rp0mA!r}B<06e8YNom`?}-lk_EXd8yxy#p&@74_>!A<$M1Bcdh><6n6DleMtl$m?vt$+#<~jSNiicGx-9L`YWsv*e%?E|bSxo|OT*_E$@39R5LvD9VWJDjw`dcE$J_jVf4VWk@ZAaWSV1PlF-^&>1eiELoq~Sm|sotkceD<8%<+!A~z-Ke$3+A9<lAtUp}5A3`{S9KPMgn4+7Mub=JAU7{t54-NB{6Y{f6L!m=<81P%$1prVFhL*rURg+!B=v5>#AtQ|Xqa^&4g%oHqf}RLI;rK6p0ES-xgJrLiGQ?#;dP~4z0`njn)HsVAcr92oHy?Hz1ONE)vl)U(b|iga<2xB1KVz?u5~v<@fGm-tF>P|55Trfx+Qs4*()V9osJwSvFTn<}@Tunjvot9CW_ShVgo9*Oz#oGJBTX+-N%}zqf4^M6Qki)ct3FO`P9`qa&2o?e5rc+A%MORTaKMKBpioQrxecwcTU+rEvx_Yvo&kVOX*8$kemL(h5k)m8d8KI(X!0JFalOBEW>bjTz?xY|2~~Bv{;y64U9?W;5>u2k9*NM<Z=m&X!W4e$DXefhN*xVC+$NB)pQ`%ER36vDmK0vJbLmaS&ZRg!Z=Pb71x$GAp<`jtHcW~-!NA%+fCP=vhT>4bqhy_haK%>5#V*=;HYg1pjU*KYtcKKF+hgZRC1*J4mD!X3Uog18F;lr-L4&%7J>6VudJ8s_&N(t*X^%JxJ3PSVY>WbX-e;swR?H`wXQW)xgRA|jUD`!5MW_Tp+OTp!O6V3-BL+(Uk}3tP#!VL;3#egvJE1pVxT^{atA!Bjygzpd>d90K!SjPEReR#z!nar-q^Z_)hYf?yLc;w;#ivp*LfHu$o%U8ec!sDAF_msqjm2RqM-0H9Jtd&M*&;ieSpjc(O6{<`x>lKeR&4ndR^`sABK9Iw(gby9PmM6dvh$VO!9?I~bLbk$-CYHlUO9LUx?Nk^DQ>h;%hARGTBpa)Q8y0>B{C6qci%U{q4_;nC}4-86zDX@a$tj3z$DS9KQcn`j1<=$Knms_q89Kluczw`Lq59O!<;lx@{%7i(p+fvM~|IHedn>;h^?}YRgHQlvZ7##ySD9g{`x6)gG~W?b!Z<|ptn31w8J9EaI>$|-^nt}=u8&HNis`<J#s*sSm21oj-;d%m5pzrr8>U<<vLyF(#P%otqgmJ6L`Q({3k%6<Iu<BZ@Mz3j31_t=LvPBp^%dJYHWQ+F@8c7MA5>7!t*WOF;krXQw3-WsD3vL3m(KP$aBJ*G<hBJeNFIp9v<5U{(<+#;ck3gsdGzw)Y^OHOEv5BW{wXDIt4&2b#(GMj;U2pz=xeOqS{qM(D0GpI7BGpWs0YQEDd5t|CpHvCm0``nHLv!<JXnS^aeX1{(d)ZrJeUAtJ$W~U8G+e4uw!aEf`ZR9kMm2v+>IY9ak8enq%Z2+t01g3@F&4jpRH)-WYW7HMA~?=x#X*K%CD0-ms^f^_FDiyHg;Vlwqk%Jxm|EwJL)vCjzYZYK6(xy#k{So$ef$S8h95PHG_&5c!|8#vu@qtw-}FL)uA-IZ7iELZ7ju>cT(5wA}`9quxHpn0I_dTBqdii4|Y?D_~Ko#AO?6ZStW8xUm5|P`giP{F%>^GTSZ>uz>~v7+vSU?7b0+FUilxiLgrlQ`+KhqTKdL$;&+5?zDdH^gmJ5#vhbZ*qe5=3G{c0O$uakhOZslk$kOQiSVgwpD<j#Cz(ck6it^Q;@Q`bH8lJ<D&jYr><;)dN6Nttp-f9U%c45}ub0s=edsRHeKm&Gp4qrJ*-|ISXa!e|qg)dz0r`glz?p=Hv^MJjXH1B1)WlNF;?95JA~lBMr5uNEd^=kK71eaVJc*le@<ro+j`IM7JsEhGaBB#--9aC{=%=o1An;)%JUDd)ki+*O?1+Kma0youPd^1&IZw$#0uZL2)S3=v8jm#F<wpMOmRBQ6Yeog%{@F?;KIRN#^(z&+D^nHZlnmSyHWS}r?TEZ?H}i^OZi;ht+S6%*#Y0=&`ILC(k^*mr5sTL|r_p{EpxoqAhf@^<qV^H`*Teu;gC?Zp(Ql6HHZ$++*xZX>-g<U8-h#&TNBlmk&uGqD5xij`y2KH(tjt<jzsd{(k@vWBAuO=<jCxKUlA=6A$;pF(q<qo88(Sq@?m#w!0)5eMS7~F?u^eAld1XQ++hq)X({)C#f{P>z5&&)aPj>kMN%BVBQ8eY$i$nWfuJSPGkZu`gvUaqH9S^^6<iuH9(JMAys}n)wzP>0AMX=9fJWyzE%i#b5*(>%CmJFy#40TVBq4DD8nq)b+hP2Kg7Sib;ptq2r%UAn<E&i7jE_0NHDfb3Y=+{*{%Ix+$^YBSL!2u<P%(62D=AiL%__IiC<hUvFfG$XBj7pTvYz%C2rr^-kZhQ1K<)qDXrE~!(n|f40d^U6DNmxA3qOmB=MLV!#XeMSECVq7S=(T9dNqRvv`|+dl=aFt6)9(qoPZ1h1d|B&!CRxm1F2BeNs>CZ~1d(@ktdqnjn}CIr1n@t~C<^+R)V5XlSdMe9<!T1Gc%K*A2Co76ocatl<7>f*^|wrAu6=A;QAK~XW8q5eLymq!Zz$Qo^Olkc!nuL^2bm`>NT=Qb^sWOj#%FEwfuKjmV#yDU318)QBgBG;VG?A3&(_&VfL#x2OpdO)pW_WDul11HK9SNYS~x`5k*L?!GB}Vcv3VQCn95{B0kB+*JyOr9mN!$3C|~=GHq$t1O@w&^uHxiR4TAMK$WPAOujLR8&N712)-7U^sQY!zt<nY3b%NZ!7uS1}4;pu|%T8B;!;;s?^KC|MUsKl8R_dbk=a#yj<AOmS#&3Y7#i?h9gxT?ymUR0k)B3xU+t6)4+;7lsk!;WKWwm^7e1Ti2GGuVP@eCi^v5phJ*7#dS#JUBIts-5Wa?wuD)t{l`yL5~dkvC{Kn(;)lpU9u)hXc&Wryq?<+vVTo0#{xx$;ytxaq9)JjM@^BQU2fmK4@m@21#Yi2f~KbgoYFs$tj5vDCl!qGBm0^R_W%2#zuNe5&Hna4CRkD^8gkflASW%DetDbt*NYv1n@$Z^i3A_KC~gYamiOqWAM=wzW<RVeS%~1)cPz-v_5#h^ctYV;`feQ$8q(9VK#H1Iq_XrKNO@d*7J+KUT>aME!ZL=WAG%1g1*J9>7{kx1QW4to7P@&zw!DPt>@9A+j1J+0R6)HUR3qlxRWJ;Mh<5o=-DO>q-du*(i5bGl1+aT>$<MkhBT=o@xS`br&X2(<wOYrfsp!KjKjQ&5t`NDk4Pj$2hG8B>z&Ww`-w$*(7}N`RRIa9ojkb?DkJO1fy?#GI;jKY+FN>uYN$C=xsZy)Be&(ppybpb{Se*;L}k}qJsqPaT(E=fOCT&@5p9dJeA8Ah^F=g2r$ip<!0s6~#y*HnHYlZXwyhFAjd_iCQU0U0X;J~gD24z2o0SzK!0;P5MNRUq8q!}QO^dK?mVlfSA|DQjH2Dz-clO^rz9nsqmU6pjyNDHbGl`iu9A0$uCuiD%Kj3^<9_lJk&dB3t(PZse0^uNd7`D`sFOSpc9y-ds0Tv#g;2jDOQiG<kEy`S3k$nhvQs(*B0wCy7Zf>2jvkiP|etCXtzQZ67=Q<NO*T(#9>GWW~c~ai87NnX3mYkIpeu%*Rsx+<`XB^eNe#A~F@}oV$aXJ-$QJ0u(zLSZ}XIwTX>@m1A0U1#eE(d*&A$J@5%n8Hs-ZcOX5>&}&KrR>LdWmgk*=LY|uNI8o1CSJc65olunfhcJVhD*^eFpARF#d864X${(gdM8gn`znS4}YRBVloa%bLgbAdCyzPeJSFEf$EM>S#CJP{v5~rZs&=ICb&9dcMmL5`v_G$NXYlcx?1QRpg8yTBW!8tKTwv0DFLiHY1)O`V(WW$smxqVqGueQ(sP{Ro}rncl!giF3y*ei%r_HTA~9%}3?h$LT?b3;F_W5^%vH;o-UoGVROaFXqun53z<of-yR&p6_Jo_sRTi}KuZdVK>Cr2DVDGJ23;|SONh2{uUMrIcoval?YY|Fzdu58Hn3F48E?KxF57|~PWVjPJ^TvV+tiP%As36hH%W8Z1vN7rTa0NE~$&O$ov)8&Gs>wozx+*w~O8fl@%+`9*szO<(E0+u=SpZ<z?Q6@_f+uZj9ZL5X8vASwt3*SrzQ|mc2z$9hI;Tr<EKDKpS#(B7c)hu#2ghlO*#QY+#`RROGe-oVIcokw<wPh`_pWSh5wlbUUY%ADAVUUTt11w?FU3Z^qF0?O)I-+k+W8!~wJ3bG?~#w7l~H!Se5Tw7<Ph{Nxj0?Wlhgrjw<5e~m|r|UW2A0szUd&LBiP($S|`M_Th$FYWIH65yo9=w(kQQpb&*Y5Zoi>{SuZ57sWvZ=*yXm7hlV}@o^8HwDxNNK8Hrj=TLou6kyk_!!|hLWS_~|_r^Ez!h&HB>>$9dr-xn=RQNOu}h<z_;I0nTY4DBUwNrf}>J12Os6*#IB`2T#-NGZ(F{6Ar>ZxKxV>zI&QBu_fyTFJ`n=ZDD+bO^mlVvR^xr5;XSKP6?zsEz_2=Gpw~wpl5h?8}AOncamc!5ZQG05SE6viYqeKA1FGQ3~pLZ1~a90e9M1Pm{tunLVG5F}04zwKA3$k>E4wxCq@vDWN;mNKaM!?u(V4V(A0)q!zXA9D%xSjTFxq8Ng61U}GvTul!rZEy?~+glAkcH|Z=Vhjh1WM4^{KDMPlIQIF@~Dq=6kc77Khdr?J-c{Zp><EBKnKx8Xlgm4Vr&t;A|)YoBcV<qR1iUEz{zUtkGi91)twImjkv|_HbVG6H85CoY&_t8%qrn-&>%n1gVP)nXT*laJ#LnPfWuUJH=g_gy}taf#M-a&K0Rrx<0wDkEJGGC%uf--;KHmMvWz<lb*RK|jtp)4(n=KOBi1%ZPmX@E#$jW7jI#Leoc47aZtbq0n47wQI#PSx`$2BA3VWfOOXR#vUmKN+(>Gp<DaxT$#Bd5X=F0M^%}hP!!pp{z9*^8w^d*)TeA9JWymTKYO4A^c;|wWswwr5?yeWWx*sbWB0dpz|4PaTIwbPOr>husg>P^M}+Xdk<E3tctbStxX$|KvYR?a7sitV_w7e`QzH^Qh58sB@MMK`_Uaa&B=9u1E&NW?jrC0@7+`Egf;1s8R$7$nDj>G@sHuT!0MvT<e~cbgzp*@5p0lS0FyDz-6HykU@<6a&qS>&4?;lqIF{z=)6ZQTRp=rhxY5&9KpLRaowq$$59I2pCcXxp+7JAIyyW1n$Xb}YnRG(+`w@=;7k-V-&(!(=UH(X9$vfShAYb7lIq+KqBgVU;GdHB^(HW6GR!ZiSb@*fa`mePV*OTFdD~!L4-94|czaHie7MUtZ=&t+HV2@#pnRmD<o4pSu707i1BvQi%6S=g0LM?C-iUd~6UNb~w93!)_#02P@*R)K21sb^BNL6;?<oz?5n#gsJsB>gp@S0lKDI9}7VP*{Ny9~$+H_~u^(rLrV3P%q)$0+Q;wD9ChaNc)x<{{@-2Pt~?E~KfI)V_05&QMukJBRg*{a=XC0}&q4ff#zhfurT68E84ON}RxBP{M<XH+!xmWkr0T^u;b_=y~n6JwPh}YjvA$?G}4U*Q+S(yrFb4Hnm{NRMjd$cqP!tS2f`0V_v<(3TA~plzMRo`ATnUOfQ{0b>`dTvfU|F4gQ?MIzX>EAEMPe4-*8QSIK5(wxK-+t_@9pV;~^M!;U8<4dGhOvKrwNnraAl9m1?nfDzr%0*EGrwi?_?i?l#7fy2H4DT6v)R#^h;VPiHlagN7Vg-L`1n)k|tdKY7Rpnjw^2$Z2}*aGhHo9?ljQcj}&%1h&h<%nG4-<Yxr%W(V}l(QWRY48M36(22Yd=I`>#~d%^bD<Wq4k7%T%65WndN<Uq@PjQQWOi+DfF0U-%Qd7YxdY9XiTfmMlM!?j6buV0=19~>_?l%`ZPL1l-CRRj$y2u76q90^dR#!GN*L6~B`Gkx5t+N{uLA>5y%-{L2okAx`JwKrMIZUoTG$u<AA|$iPZZslk<_5hbXlB6CV!X4&<V!`&7HAT-u$q@+k?sHnDpCW!I=d<8u}T7G)`Q1feZE9jji7boN9GF{t_huhu7z=vB2mJ+^k(-l;nZz$5JA0;TZNy9cvfN`^sU`$e01M_W*3wQ`L?F{O0;b?Mp_@QFs!n>@i?Z;=ZQzBqngtM3g7oUB?)nxfU41-|)*@z)f{mDTwFhFU1~>i7y2RF4wsE5g{CtVcLi-5%fdmG15KTo)lXr=@pe#ta43CY$r{T0_E8gOZiiP3cBgn0BL5*i7{#-{i?K4HwQgRN*73Ld;1rn9YU+`hJ+gUE&=7#=sb_IafJ>-BR$sep3GQ~rsg2}(H*)+=An7aDLm_rvQt6lVyTm1q-DfT2DLNYe^F^6QOB^<;@)IMB&BeFwk4fIO1J_7GR|*iFdY96&+b%X{B;6Fg401*-KjPBlEAufMS<RU<5hDh)Emp96jtB24CwGMsB=l6sRA<5Rt##wz;TA)PR=pzg2gO!)ullA>+H4AujR+0*5Nanx*YY?AQzkr5K);hr<nJM3$1z7Ekc@>ENL#Z+!&SlkCx0NSDJ>_i3$v1(ULO_pdWl#Pc=lTb$iriUOGS8&r4N-r{y7;rV6_mI6QY@>)8*hhyVZ0+O48Bo<F1)>}Hv4rHN(PP^xyDguPFIZ$LZLxC?(urabr}<Q*9TpWC4}c+Xb=Fzs0iz2G3n`4BhXCydi6M$M@I3+*bsEb-N;ge#D5A6b`(5C3>#+MWXP4z}Dxaw`(#ilY^`xDlcggs?lvs_!aiq)}>?w^7#gO;e$k9Q#x;wfOTF4&LFT6+N=e!O5PrOzn2jt^3*42%IQQZusEepuLDME4Q{q4)x(o7au}v%KXVUKkf6k5fNf`=kX|fn4VzMP!preO$~q8Fx#6@uD_VD_lTyO@`H!e70Tmq`{!D(0M&~%DQG}jurcN9^&&i4FEXTm#rC$3gm&!iaH^b`NYozH)f9(G{?Rx;N_l&SBM^?IsC!P6gcXvIjpGfH<L=gvEQE8o&1(A>eSY=(Y(D6ewUSONxpuXEn^p3S+r0cCMx#vJLV?^-mbZQH!*B`CRF-oW(IwfQ&ghfpLwjwI18Y%UO}ui^TB5hqJKZ8VTl|J78ukMmMgh8?WFJcKj<!0?z%2tauo1l_Y})J!1DCHFbdU7ZW*ipy7EiW&h2KzmOX*KYZ-RoUj~l3(Q95D&3-58?Uy>$8#v~yNI`M%saHU0f0pS7P0oegsi`Vm++M}9|(EENTFXBO8$1XN%jV?<qm0kB95}s&LnwmT{h6Xp^HKA6dSTeN$k}i>5Y_ki?TfAQ_T5idv{5t2rle1BFoIUj(N&>;NGs4`P+|mbf!)%-A&nUCeg+IbKU!LBuMqrHwxpQZB-dWsx|4F*d;U|{vIXxQA5%AkEd%4=3?2Qat*y9}z*JWaES|hoa>mwO|*Y0&OtVrIVp}|4p(cuMnpQqSQ=C^^|+;ta?_lf5PUm0dS^-=HrsII>l7@S=i%qBj<Z!i$}rUp)|!2F_c{DOdhNEL7(fkYrwpP(0J*ejFz1L)&KbaJh0uV2rcPAC~?FqjO#=GI%+glbQ5doc&?4plpzVT$Y2joWTjJ+rFGE7dCX>#ADi;}ilr#@c7s@x`cy;Ve?@1YeIuT84~T))r-!Ha**y$z)bW!7y8KHC>9U%+0Vxh8m^oVqF>S!_NT~5sIuioR4n2OD9&4us{k@3I<SM;gUGmi_L&D%Qft)#oC32-M=ufhOh6)(Q0H6pz$=yje9@%GkInL*qD&spmBLJDo@OVAye}oLZD5K_J;I_m*BQ<PQnzmH*=;muM0vu?%DJ>j^pUrrnxV2XB@|I+#PQt1)ymtG^?&#qVgy})Ou&}ys!y#>x7%*9jH4lp3yjZgqVDVqzI^7)KHz<&LhO*LA)c=imWDT(r|1L7{cgQ5E!y89wAQFvQiM3L$-t5+jv>2EFB@BgWNQ=x0N1VYrm4tWtD`JaO>u!)ZA;3a>W9cUn?9D>9i_2Fncp)bMl^pL;OBUk4N%!8V@gFJPqIIz8!8JPxfp(5p>FA9Z3CoA6S;8xgkTN%k84`be#=(`CMj?f9$QZ!7m!IJZv19trt(;vM{g<WOE?K)h^{lvc}@q;fCrXm`E1C05(K2hz!k1Dc#h1?OLMjvkHi(9xiM8=ca6apd`Cr!4&%y{P)70OtYKv2W7F!UUwpXi3`K<*UUPrlG`ZlRy6ZVb=yQyTJ{yTo?Z)z@7Is%zC<#KACXT!H)sOew|rPkT}*vs38j-;DSivHt1LO1NNY|QlFHwA$=Tb88^tD()EqEup^MFB+-{i1FqbyN*=13*Yfaov9J44kyAzACW+~RqIy664lOXgb%=pje^VvKn;hS%ND4FG#g(=Uhl)*YUTEOS*!YZ}l#*XP%d$WpCT)Gm=skzyW<Llz0qobqxI+S{Ncy!1OV(%XvCnf(nKBBXB5!1_Hj&%W3xgj?qj|^fC9ZtI(>VUZJha)zVpj%sNP?U2QVvJ-rH<3&+o%CnZV20eegx)I3to>XiU9LR)``y9JSu*AkJF0m^*op9aiWr^SU%nlFf8oZ_7a1LHG3pF!hvWNQm#>B5YqFq~c1+j;+$DFRly{rW%SV49{3G;WI3xVlRMBz@ZRKwOKZ%5T&acxQoL(?4oZ$ox8z3+Vq&Q$jCc2!k0tuRkLvo5SE<+S!;SH{fv1^_xSSz%aODQI3L2^y=%i>#aw%#-D#4gRMeo=B`LOjLj<yU4m<+>y}<~Da6mvP)S&kKHz<G71(o2D6=rfG)TyBzzCKSOe3GHl-7M1AXsU}$sD=Au&yreP*dGdD9s44aV}rq<*RIT@Nz!_?B|J2~=(%;9;bbaxG>7=CVzl;Zo39ivXGS553w6@T4yCtqJt>{2#YvRj&6m13E4r6RNFIXRCAv#4BwaApaonrW!AnFXaRS;ZWym6|(3Au@&1CO=V8#%*8bvGRPRyzG*ZQtUN4xqFxbg?QCNJPPDdd30Ll5YIvRa%!Pj@1ed70evFuq0p2=4l19TM3BA{Me9`UY%`{OMSKn~-7|^W<e*sG!^2}zRp^)lDSiYM3Y4J21QjP%gdlPExOTZ9n>EE)R;y!=H_OTxu33j0=+?bC;~3-2;hei<UNR>EfMMi(ld2JJfQXXQ>GEF!Kym{lzZYnCVUi~9EIAnHq)80srkO-EiIR!mN|jJElbAM*?&nJFauj{eCLEA7{1nB$Dlc51fd?uqE{HnH!Z*0^016ZicovFMmFH$>pw=taGPf#|Ux#5KuD9wmb>QDf%u77=!arq-ug4Y%Fo@hjsoS!mCbzl!o<+7m0t>RNIi0ppr@VL3Csz82b#kX#amFkYj7_XBC6vQE-pQ5P%i?<OSTsmi!51z|HTRw}W=U=vk&sQTLx2HhxgY}(K!{L4kj?kbP<x)*iT*NhBnnVq@PP*^BJTi#2_o1M4kyeUX?H%jRC>seY7~vC*M&9hnoz{k!_KPLFDt{AT9L(A#U!`*bn0+<4J0y1*p=U;LpBnLS-OXWKA&+MN8fpiWEv9k5hezGYo$XP3xT01CAFtJYSGRH+`<tN&rYf5%b64>abk%l6j*Trxkpiy#4K7mIk;`kZ>nMRyhl79-<$rJO?2NlhOhyb1$sJ~5VH<{0~M!D7%I=-leo!FXQFU-K=Ub`NHK#U2aUNJ0HbCwqY(+<2z6X49g+EuX{rK_U8uxV%%l|7kRT`kvoH`OA`=QlGNDki3xDLK3)2V=1(e7rNkcG(jDiLc1PBHokby7&0N65*h8^QjA;E9BLFEM6rr2}?ZIF6O=+H4#26XDNjno*gBolW6`#-!9wmLcw@9g&p-*bnIDB9*3?Si-f!aAh_nob(g5A=4c^2L5KC*kcra!vHzV#{~Zsp$}|hLOCLh`8@Id`ZvF?|K$u(?aWIlMBWb6*&0DJqA@)j5zN{U<hYhP=cReOyBaYWd&ccClB_^^Le*;HWnE3^R7&yx-pE?K-2QGJD+oM%1lnE8sFisaRYHBvzYmv+LGq<0=xoC%Bl|RT3s@@DwG=25|ZRD58Bm|?sd?BG`XG}bP$Nm#H#XXQXqh%7%s?-6JcWXA12URU2zKWb1nC}bcdN=4_kNn7K{!wm})PLE}gxBSXTSfAb77oD8d^=V9Rfl?oAMe*ZI8LR=-;u69;<FJ=RZrsZDw2)~<Ev+C1$w%1W3I;hyu0b++5Hm@2b|2ugC0-`F%^=?TRXi;;(wt;cR|v;duKnJA%lnuNC>Up?C&Yj799h{8cC2Aw8!8PH$rP^mj}Fl=vIvaVI$+>8uG6^PhAY?%j1PTM|XaiN9a(BSThzx)5hRLfyh5SZQ8P4Ogbl<zBv`pO0t01^lYw9MrTHV7ypTB{KItS##W93L!7z!g(4K+zNIv;Vr_<VR;^gec{E;qUR@kDU|m%3)Y#l>W<(ebpGjsQRSH@?t2J@vML*)s9-NX1Y(GD<f~Y1%20^vmIxT``XP&Yw_Hg^~LcI<BpWsjkc1>3UBO!nrL3cM^g=Q&W)0BMk=AQcgdr1mNJ&dd$Zqf(%{T(^QJ(f9Yx&O6~-<#JTjEWT?nedJx-n*qH{Ney~>mlWRJI~bs>BcHd0z4eCK%VUs%<Q=2`mhC(kBW53)gPCcLTBUg)AVJ@_+<f15?*JNLGOXN9jd)}%B~!5XX5Qwcl|#Ck8nRLTNzG>sZFju%kzPPz0WMN%vas`QST3j<8Yf{j=$OL2ndqnaQEN1*?p{ot2e*$!k*Ocx`_cV()n<|#0bGUXpU?|3?4!br|tJwV&l?UwAqds~ZJNq7|25b<&1u0MwUgclMRS&5<QP^W~4dA|^1=vG7iGWNb`Di6Ejb=nD~>LRGC*Srf1WH2z$HAw$?L@yN56n0vaURqjo_KG@s+Np37ilT&(btzPIS1yh0uH5j{T(%k<`RkRcj7~v__g7d~a?3AGeTSM|`u#Kq8ZOU@C_JkYqPz#vTxR#A#RxtvqcR;RexX6}@$!MbwQEn)kqFD2t2oE@cW!!r$;HG>U3tLC&3Mp<h!M?@O6;dXjQSF`WT91T0S}CjjQSNmb*TT0PTc<V7f2d+#na0ySaQzKox#)Z+sOpdCR(!uktL-x0MR8RE9Y0waV)r^)VDM_k|^?@kmJrUiAiEGbBu`z<SLV=)X3pe>3gk}aQ(33?}il2q-697L9J9AQqo7Xv+Bc!wvty|EeSppS7v8D>{t*zW|yIa?6~K<=CNM)?(88{O2)H%-%7qLAmGZ&@YEgNjQ67l;&PvOxWBp*IMaOB3oH_x@yhW9Dg@J`+Hff)zj8>-#!BxV9`TL+so+|atRoj8+U2mK;)4G=+0f?jXXwxroux_o55ejY&?cSAT^JZuA4I?>0~iB&t=?Ep(>!p8X<-lgLYfp<XrMhzr5sp3ktLOmu!4oKxjb{?1NV!JDrM8u*&jd#9mnGkc7i@@-u$e<Jkr1aVCX@OTA>M`NnX-kB(D1h<=;p!BNw3mBctFX<30JLl_1uYtC7&$^=pfkaym}!BExeG%y6Itzf$Y5@e+PDdh3H<KLO8tcHV1=Cba{|`N){VoJTK7b|~h-gwRF?urNu<>q_J*rAnNKZv=jbC^1JUX-^_I7u*eU5#<H65nH4ls9}9fs<QNjdbqmxRtg+os#=CPlI9zTQFv37u!eN%;eRlZS|)OdrMf*C8@_Ve#UZ$`1<W(P@nvX=T+{CwwD5aya9a&>C&gV3?0taF&VDEW5XWewR=&W!35|So;NLKIjP%L}_*s*vORn+{Gt_mZN$PRuz^V}u0z&(O44RE!VPQuWrm3dvSX5zZ_pLOSgXt5lA#6`j3Kwh)2I@EC6H!5KwgTP@`w;E3hu%T}b=L+$eeTB+aDJn1W1);WL^x_wgK;CvhM0qHFBe9LLN}>5!Rm`|6EUp8C1-QiazHVZtA#XBg8imn?jG{%j3}JOz*RADknS-rik^kj1(hR$!-ZtE-T|Yz&Dfx^s6;XG0^lOtW#N`VW?jy&wh2Js`fe{x5Fo2?i%o9#=)cJ~N}C5da06huUifN;X4jJved`C_2u~KqV%PRw{q?Bvq~_7V*|Q2MHDU9v*i;=ru*X|_tN0pFNx<zuB@C;Fsuu<;MsmiZ5l#K~>L||SK1Z}Bj%Jt4RM$RaSUH;HByHQi%^>;MDs7)`MUya(D)bc_L^>lW6Np>H$LN{UUS9zfrO9(Ub~L&0j45w_){R*WRN%z6qyh`+WW_SxbTU6ZNPDoBWSt^nPK>23LF^U5OQhf{cQ3k(jf@X$4nQi^#G#W*Z#@YI@7q&Yb#t$^nTX3=>v*Y;_fDezu*ch^2Ff{J^i8O;dgscFSot!=pO&8$D*1wujjF@W%BqhP`AYi-Bz>Y<^S7L);slE<wwEbM^CVfMHY^_B8Y_^qW>E9p{`Jv(Sj>Pk-=>%<b;hC(ewYhSXj-p`(od?@g&J%R{BR(fC#O`zDoKHzIilIWr}FXlSnyWy$!XxdxtkVk*|f!fER!pGGjSYVKWd~4cwAuDp7fO#hv8++NkLew_^)e1NT}sJsuz)XlqDuU=ty-kd(*>7**k37G|Qio8>PM#ttS_}>cQaJDYLlfoTO%b@Cwehqbat$Ky{#b6VdBh3a)R1GuW?hsYMvWwZ6{Rb;|A=y&o<Wqib7$iBr#a%kkhK;xZvn)_T9>Qg3gt@KLdV>4e~o>9SB(lcg|9*{8(s4NPuwUAM}Y=?C&U#t6OrMd_Tdyak%FA?3*z7MN@tK@IWrY{o>L2W52Gr4vTG7ZI93$DRj14siHizLlW$3+0-Y*gdftbfz>E$8pP)n1jWXFat6NtqHR&HW9Y`gw_y0%CI2U9pg~<cFVOjCTq|537u@7qEg_qpuXM0CIUNcuZn^su!`gVExz8Vrig>Z4*?bQ!(|i{VqXv=mba{pO$bBse5484%b3;}&ZYsT`Os!5wf-u`F4+>y&e5@|m$!M%ocGL-0DS<y6$FhlYsl*|)*f_5xt*f|4f5p7n!-liJK7}7bnaBL%2!w!sXqFxn$YQU^b8DCQGVC08`g>TfPHxD{~|R8&PvT!(>H;IljNmexuKr%uZ9>$Ht=P2mLd0um%vSM{z#nR)^f14HdpMD&d}dL%%SzzI7qxKkN-))ZCv&Q5Uop9XmOegolBdc0HFeAnm~&`ASRl6|9K_e0IPhg)b_Mt90DCC+aph(waKY@L~apPv?38K=mpOxSBMB?&SU|_^tKry&+)nCWpMZfGl2!7=~mHJS?v@G_aJ;bqX1puWrSXqJQ>yKCp}A!<Mzwk6mv#UKVaE=(^Z0%c5#^lc^z3^ceJU&g&U-9QfpD}s{BZ5D!incwv&||WD%!m(#t723{^M5gcbSXqGz@-r;=CSt+rSt+yMtIi_ZjVJ47aa9?J7|D&T&4559e}J9idyjscBfPq?N#)j!yR={Q9#4Su>%0@P;gPcVl+2P$ji<W3#%+yHNAz}c*w-%<^5TdZVGN5&&82#rUT`q*#@vF~*8Dm7R5Z7ScOiqOkIRFo{E?<ef-A=#rs@g8I2b2XoR$6HHJA$q-RQ`{eih0VTIb&q-N8?v{67^i#nTrj3%@l(u7d<Y71fl(VC)bFrP<-Kw_K#v-i>%aR|bVAufW}l}A_N7i|_`+W6fc2qlN~a4Z_(T_kB&#b$x}oS5-`^Nk_TQjBIx-;1#x!}V)#X|Z1yQo;rc&97iV8l3C+ZOYzz<juU$7hm4MO5Q%V3oc$t_=t<zThsD1)`O8<Yx1KX9hQHY0}|HRy{E@U{o|1i0MZ<^j11+Xu_ggryCBk82kGet1@~;yPbj#{RhceP(#?Q&O*N$}tZoTdlfsuMYXQI+=(5UQk%)lYwe;kj{px$TzZ2^Ydm>5(5qZW*<hK&+eMlIRW)RrUsY~5#nOb;(|%&A52KlW7IG0S%qYEOS}!G`Z{!6YWvNY#aHEJZc?MHDbUTIN9H2yXdVKpStDxwKoTWL%ux-Vawz;b<FP`iv6-11Qh$h$vd}mKJTEUNfq)Vp9VR5lxvD^Z#z&>D_)`Gd4w!~;XOyNGYDB&i4%aMF_Y_1)qWz9Vkd65xBpJP#Fnn<O+w;^!vzIeonBH2B#Q`ZmG~|emx+#LWJ|o6H53>)>*WdrbuZ+d9gZWhnLX#Wrnv$@w|NsAWy?t2#3z{J7sxAL61UXX`Bw)~B@7?|&-KVpy!6MU}${UBionoW_TnhiS>byDcWKbl%b<yLyyA>}BG3(Afzukt60-y0T?a+tHvDg~Ty>$qo$8BAt>b71W=G((2)-UZ1nJWGe+JZ9d8a(OC*=5%47z9z`rrhqv=-x?VD4LMYXpRYflV~jM>54F3J8^YojXm+5%^DuwpLB0Jn_N0}&n7XhdlA&3inf2LE#OBmzH8`sdmj@}z|PIB{BcPmL9DsWTP^bA1V(C;Etn1*aU*<3Blzrx>@kIX(=ppXut%%m&O<aMuP{EuqE?w5{!M;B1Q?1RQkoBS)a_+9&83CNxJ1%c|0GcW0TQ@c53=&?iBvfe&lTcLB~Q|==~x;(kUdYCk|v;4@hV%)SNb+nh%NUu0@c&m;Qh#a66j-Ph;Nk#e71!*_i+0nvJz=0+<7Amp9YJGvmnTYKdfd6{E|5`X|ryNJ3L5-|85G%u-dt`1FIE9<8phAD5ub~i;gl(BO?$y(nq?LZPt0aoNSq*>bTYzFWNFrYe&LyL!6OmvxH!gK16nO*ze_}+u~@@7wE+HB)iIDHZ_1>qbqXc^|B|(i{1mhe}EI(21?RZwW#n^D0u!>I+K&mq-`M9rh&hr$<H41IR?>LJeFgHPac<4NxZaExF|%dALj2>sSwjIt2?2<Glp-wq~TC~o4YztD#ixj5%|~<)G1xr!YG07AbK4*OJyI2BO?>}K?WciJ9{l!BY(T50EwZ~vr8Z2hz74{Vh>ngjMelah}w7at&I$0c}5bc-q8L=Cu?XtPo~4)PA=(s>LeGrIzpPvY6%{WP2^lU@FArr?$F2~z49p^%h%Qi=72!HMvCUjM=zj#%9FrdRt!~$<eQRB)5<O<G8V%s^5;&Sl%YB5`Cs7jm)Mil$qKqHySnz6Qq$Ja;S7&}1CtQU0j}W&>E{i!;*T7B1OvxDJNQjQD{)jdQ$q<&M&6i)tAHXflI2;&a{pbY{Bjr3AaM`95f`MbHYpNFLh>w{GNVU->{dbdiaJd_S>zzfdvKuQ3Dau*<nr2DkXIq&*60L+i@pM1{Ag%4lT@b(xwVez!hw@=E#^6eQRywa!{M671BbzpKH+xoLl9v=p#*UqfF9nH5}v$|2c`2az3z@xPYrh2%z%g_l@FC4cN<u<A%Hkmdq2`;ftbLDsJlig##=wa%qAmX7wBJc1^8nm?O@0Y63Yfxb+-JI9%5wgp|mbx%z6_VUh@P(J{IzAyO>CfFj3T-VQ1CVMr+YDzsH+!I9@AU!r76F4#)dxp3KN&?e_pZm>rU{oq(}Spf6IG6D+1u#oVFV^9mU+NxHDcUd&xAG&x0cD~{3Rh&}HW;OIKggHF@O+?QY<|3%oHZ<rGg0BIU1Yzq}zWBIZ18ast5j{HrflAPZ{A`V3f{K;HfC2JkU=@d?tHba0DAor|P6r&%PIjix-ozSMdbg$UiT2>2_3J2>^)57YZBg7R63Hb!?$~i9~6@0Y$sp164q>-4@pH)OO47nTqCb@-yTE^Z8gokYi?G&B0>@?J&Ndi#?y`exk-W-T*zftfsO`8QXb`@++70X`L%{}OxfIFB_-V@-Gkt+vQ=&-IzwpvvcrY}CedZjj~pXyUfUw0-T2x}wAw4c%wQwkC8IC@Rx+<n(5xR0WzIdtdrx0YEhyF1lpzy6k-GYxHU5XyPRwcZ#llpsepWxt^1LB?6n6M$r9-%8%u()3Hp72@P{g{Hkyp$|?hT#0=yp$WH^t?r4lTIDEAhS;A>46KGQso-4{17Rtg<}865#L792q_ltuqjDZWb5SR*eMvS%0TK1Z?x3XNvn$b&U!J#hR6(ST0Gcrx==Pz4&g3;9p@uz>G(gTD2TQue=X{{1ug84GFB6^b{g(7-RVCn`rOgUeMPYnG!=`HlsV|Ki>#bH_-!co_zbScp8&XTI2_J%M{`=2uB!<GCOz0va3#ih<i0{Y!#Z5!7JrGsa?++x<34eBz(wHZ4yeL`m!RD-6e*<8CtJqnSTiO<6UQ&!*%K)1!DxoQ5kd>mb&_J-PzX9e&XuQS))dE+||AoY!BvH^aRgcXNX;mN^8Woc$&rCy)P*J%t&o+H<AKhXm{V4kAqbDRXCE#TpZGdhvxu+k>$cQ1sAggk1MSu%sBjFfO2ouxrG0~>;slT8|wd}U1PP>7~Oba%_zZXQ+V-|H;(yz->l7{~LkCMcq(3S^AbRFz;lz{@U`*ByK=$j${qO?5{jr7QplLi5Bkmb(nbmy=zJp8qvNtnVg-K|8+Ra@QIAt*PZ3Qi}X2l1Sd8(acJP>!uyAfDkMiK$*L#DNR913ZQJ36bDEH%BlGD{J><bLXS%de_Q@&=9hyWP+Lb=REmjdmbP?e|jfKGLgyFxX-(DCqN~Jy-hgGzJ<!PX7J$EjMY3;XVg7Fdz2^xqpKk9B_KiqkCs3VVAI_tAHh9XZ1c?YdB5_Uh@c8#y_9fANiz2loQ;eF*C{JIku&u#DWTJS3?PrqmSn>Sp_6LxUhL}*bB9u9Krg45T7N;zj;2N}NukAlPImKrHp>UFZz@>-Jk_i8n<ABu3Yx)vn5!+Nkl{vPN;#a(uTHsAS6p+jgD9tFaZDq|o`R*gcBH2lQB3Oe*^af)BV@Me${=o32?JHNB?w+C$tmxd!d-_%(+3a$-^YA~M&_g>$vF%rz{Q2b-G_$Jlp6>@D}SHYWq|K(**O~Gq3BXzdK~Cx7St=0V$}@*S0ixE&k<n52&WxcmZ(BIFJt1x&hBB`X(e%CT)3$^j#}NMS?M!EjO!EF7|5KDu+)`yb$stuW&>WhU|M%^YFbdOzHlE<zI!7xZRz|qgE%jTGQd+ZFyGD@B@3MeVWXbSr3q_Pp?`iZbBst3n25+K#l};3ZP|3IBWjwSrywt}F2Ofun+fz{t3#NA$Hf*A7(=Vny>zqjf_8nU=<T4%SyKI#2#CJ8;QanbawXg7X&b>I^O1wF9ub8_HzDf%QymT~^yU2Ax^DnmIZILGXa{q$z~EHP7NHms`JCP;8A<I`HG&JRs<J*{ya^RM-!p>%KjMB|Xbw=ki&~DU6pg`UW#y(|hG^^M6k#NQ#hSe?`#+D$v81*L2XrgzIw|?k2+$wR%F6c&9{4?hfG7i{&SQ)!=02fejEN<{;o;Kh-2|YzcVF|^*Fa-0x0V7?P*sL@j87x$V%$g$+oV!y7f~<};S|i5^w*CjB_fX;OP{5kZ$YJ5K=ruCrx5?j*KvM4@-qKLg+4|)v}SwRvB~e$0^>(Z;b^Q}uTfFWW_PI1u`7U%BjpO)+QqSI#~}eJL4^4q#|1^<-uoKZooGvJiYWNpRbk7?Y+h^3Mv`GLJ0CF8ndDwN6I&O+*?5wbHVux#n?fJ3OI=>7N*&~`J_iAotili;6Fmd+;IJI*0DDAn0ZTEaOHWn=uYsoQ1ZyGunL}nz18mD0LSG~`k7n9+awiS{3iH^|r_IkwJTDt1-nSc)f70yUwvx;c@&4R8Kb!Vh)r`YF9*zv4!w~`d#(k=Mck)!KkRw)zAb58bx@x%YTr3i=_@j2y4cekLCZoP;`nyY3@8ml6)k_&V)%uKWzX~n>S7K+#G$}}%O<>!Up6t>89#wM~Ekoj(35i~1j+^HsBKAHc4IUHtNZO3tHA%GqF(64U*0Dt99Q4lYG6rsA3|`eZ^q*t|kn<{xVH_W2w1{dC`s|emRL`$oQqfsKdAy+8BTmR8dRjy0#PTe{P&HC32)zmyxWN+AROr+ak=~=CSHC!HFGCbAMRy-JjKl%QGv`d9A2f<7Zx1Z{rWTG}uh+Pj38pYOqq4kXtmS~9P1n*-+lW3GEaFez<cFy>q-mr?2s?W@f^gH(S#{J-8P?}(scVZKt4&rN!9IWI4{G$#Nw-dchIoT5L>y2%rkMF68n&|-)-)=TyYSX0unJG{6QsySi9}5bWaj3#)@VoQjRpw_UM*G?_Y|>tq4U@scx}~4Yai|FkQN<{`GmZ4sj5MSRjn0&>CFP?3@vq7KmZ;%H1D|WB$ak|)IwkBX*R)wzEUKZ4Z`UOH~=<h(zY}|;~A*XLL4p;nrg^pDRl9!C{$t2aF+^jLo&C;Bk18)Li6)ng2XdnTfXS5x{W0&ve#t1O}(sug@6RZTJ<02@O9x?tld6Dxh1=F-jJKZ0#gA$oNmnIv>E-NG81#afiYVJbmsY~5X;n1->VeRr$GW$z3_EXZ!JIODZ%M6KRbB<;xK?@a`2clf0Bc+BKIX32-e#Ivkvp)lha7dDR#;puDMk}ZgVjgTN<~v=~fZNWJt+R*{=8A4r^Z4H!^;+1;NDX+#_c|rbA5<se2Hj?UQK(s-6Nz&nS?;J^!J~2+*7X4oa%u(NOuqbA#QDtbQEFF9@ipmI6;rY?NH@T9RZVe%+hdN@bYOKLS46s-0Kdky1L}N$V|Tu1K?nGDjn~VX#aY$KzJUq#t~w-BSGEH?opH+-5JTy2@-T8WrDjZ~)rI0HR4!BLFN$bRKt)YEQZX<hs^Fy4IX=5=ftn=vK7kDa7VGB~k=xQlcLCMi3Efxd<@R3Op>HT!dYj+HE3gXG~SCsc-v=OmPT1D>rHdHq&3n7#K?{^0d6K8eIv#wGA=hBx9ohy|<(h#B!Cduaz-@ssKm5M$|i*0}T>RWb)z88m)x*eqM{^$14lExle~OvdF{<Hg^il+A`;&y827ybf+I=M-~#GINQLdJR4wvoFiT2E#6Ym7VPe8s5qMPt-aDBq52o_+S5M*c|<1Gs{O>CixmW=PmnFvRVNXtNeOloI=ok3Bt^SQK*YyfafX^l{Z4M6Rahzo^T<1->a43>t%+>bc{B)s$Dax0(8r~<Z5b!cTgB6ox+BOm2xdfbmaf>SqhFx))rJ;-`e;Mz5Av8Umh`%W@X7tn=*{}?)kyf70$@~3WS~Q2OL`$EA6g*EAyLFdgX5@4cN!C%H#|`%Czui3okJ(F0&siKM3$}63m?ZA^9{mV!5xSti(qyvZs#ap)Vc7?=3@P<7>IA78EmQaX|336zlCkn6kNpp6YXrTR#MiDnh!e(L>WXUn{ieoE`!(#i~o6dTj^Tn<nwIIvBB;Y78lb3jaD%lLKaaPymc10UE!;Rrq!imqqU%@OXG+T9EYXY-3U2Z(D_tH&C)%=(I}2d=ENrstk>RzYr>gaqE=*~(HHoW5GkG4p-FuN_|?EboD`W25xb8&aY%arFQT`zPH6;3rxd3@EY8v=<yb{B9g|z8ahrqAY;O*U&-++KO-}){bhx!MMgBPflW)3|)W*`OWtL2x28OkF5Gm8b)}p|Oz_FFxXD%TxfiSB8RP<38>7@2nwql<I<HEdP6>p#5Y9mC17o~_be->@il)r4=V%Hc(G6WZ!dygGC6x)buGvHqq2*t)!9-0ogCZyNGUm#uwdG@HEkJw$Eb{DD;PJ89)>foMC4gFJ1fjGsF?!v?bjQ%?KAmqo~a**N7J+AA@cpjj?3jWNS?R66`uNgauv#e2PsT8zqyLTgnXa2s)c$Wq7Fbmp12L+c3^}2kWMC^6>mxK6lC-0nB9_hgWf>6R7I5;GG%*Z1#S<tC#Gqn;bq7>hkgAC9vNT9I3?OcnEurFL0NmTucY_3Wjp%~N<%vykaGBRHyz|K|Z0e-wTLfC4X)d;7W9<`>_`EBJP6N-Apo9GEJu!AiJYYl{=o-jsXw0u$C`_MZ<=LQ*c`b|kQv4U#6<(jfjyjc0})KP1!C1SNEepyK^q5>aFK8gIi^ngbGblLU^^iD4<ktWp_Gh?rn2npj_8mkHNrxBc`T>UVJL=Ua*vYg1qOd`a}7ce=q?Z&OMw3uwmJq230rjV<LwWS=ZE#=tYz5*KV!(QIIT~VWm$VV*Z)M-J;#3$2c7xIfaga?Uu#GjB1w@4FFAOcL@PCpCE=qX-?TY5aAfa7?_aK}bEUI3tU%^uXuyQA00uEI+auxv+rO?n^$EQ`^U8`(+W2}9z^8rD}ZjVr8m<(+pOBhO@{AhG<kIR!gE?f>7tR<Zs)sQg8<Fs$hrCr=&0X>;hlZQ_QXibdZOmHs@miI4hx_%}2Pv+F)926f)^jSWh(@s>K8t21asZ1q8Ykrozj^c<(D1|<u#|EfsV`pU4f*o74e36rzvo~!R^$#HnXH&ixKLrw&8^--ff`HL01+`qVT3W~&(y!_!{2t!bVEN`%QA-6WBz$3D3BEQB7gJ>bsDZuV8)!ph9;}iS~>Ev%hhXX+;7}kht%nw3MD)=dYj2D!zfVd8Mxkkp?bm%7OD9}v8|8StwV;vJzVNVCQuqPU|P#;!^Cy#OL`gh9eSl#=>W4-0QAuNYH(^h=k*YtfYSg&THse=smCa!#m0)l=x3FL(WdJsi5OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<2ntgOQ0>-Qn$5vTFq)3%ad%Xh^iy#OBfuI5bF#|aRLIa|S${-SnsA!|<upW~HGqkKb*XF3>c1~puR6`ZZ7QePzc71&#j!M{#e@4%rr56gz6rOBzww_5_$E<751`002X2y<8rN8hhT=^$UjB0iqGo85ut2aT)tZWs#Kx|bJk?Q~sXW7z)kh2wG4Q$Cy0ocHV7TAhJU%D^4iRewQIsqC>C-*dgyJn7Ij2fb|>rP_mbv&E-Gvwn~jboXD+Prg>YxI;CqjK({k>hL~|A!TZ@>Uf=VK2xaufWvxLZDorED(XLG8h}M<TuME<W%X8u65pl`1<vWz2qfIy_%5!S7RSy`N)*+rJo>+(#9$Ft1Ct{>>D<zLSDwl2v4om_E4BOb;`LJt5lKAh%U^rOH;MFOvn5jX*8UrRG7^-%anfg+jBSFt1m~M%Cyf+Z;se#!kNV?%*7JPu$Ey|6{TiaMY)d05`(d}m9YBL!=3fs@)%TxwTybw14&M}_r9ul8z0eaIa5HMoXb%}#B&-7Em*TqzLKMxFS~&lb$dK+dL_%tdW;{W?~YqcODNQqQmfEdS{}K#ix=H&JnC-3lGsc|^gwK<)|*YglUaGnQX$CegdMyuCW>1A?5VqXY-hR~{IU8f6FV$FFk|{mGXuNiO~`t;`_1JG==(g+J1&kHSI<qa+?3u4OS{QYGm)4LL1cyWOdcxBAd7H|qXzMp;|Ix`Oz*D+ZKWX3^vsNRF}Ac`sPz2)_V7c0cgw=d_lP7NrOkw>a>@`p_5c^_nckxbJs{?LA7+QzP-TW3OLm-+A^IUs?=p1nR3ibjnmis7)Oa*6ilSJNwCz)9Xq+g~yK!dd#Zkv}iY*x@ES+wc0*&SlNfaL@KHg4L2IRX^5=dHhS?zLfN^ex+g!z7Rc2TR#y!E_<Bk%f|d7wF^G}vH+6&?UEU_iIFn0wW84rs)|h#l6R@SiBu=%*TnMt^d7PnI6BL|BO+IlepH{|QfoUqk;?<v5z3s#L-<i!UywE;x7t1+u=V3Q(MDox0HFiwA_b;K99ba%!oqRI60hmLabf8Cx6|39+Q<nY^89pg1jf@Np^t140BC&9d1*Le?&rEd~-KvW4nEtpNIH29`}@hahb5QtmJr8kkHcLUANBLJUhL8g%5GpppgX(SSsc1@+lqX#B(x^(o2GBtfIk-lG$w!0^mrSdOG7Bza+IltAfiyb|P4<OzC6u+u3=;OC<}a6?hdwa;WwbYMzbce9r1EN2*|bsEc^*4w5rEpzvB8JBauI@36;+pw(5GR<XOw{h6jm%ClgSj*aWx0`8<VHw7>jMF%*>8r7ZZ<k@rZ5U&D(=OH<zBuD9hp~)doW`*2YK_af>>P)4w{@HDa<*msD=5Zv1V!$&mbZ&_n%*w{o3qYccCm~zt@{iC9T*c?vtaL`@nOL<rZ2{>-vANutHL_ngboTpje9=84e&swg)$%G!WC`3Xu#xUPG6u#SO5ctuRrm;Nt@2ndXyKc)d(<DJwoRmeeU&x79f-`LJJl;&;SE>I^u;8yoGQ7I4%q${7b<a#eyme0$p!`e^S-`{<{Q8V`#*`P2;)_lYwE$O}K2++QwO|VT*Z}udw>>O}u7I#E9MXa=Xjj?RHKtB9};shnyr94wfY2sM))-81`Oi@+6K|uPDb-LlrgJ5@YpnWI0OI1q|%S&_S<s4#nX$S8c<<xawxjryp8X_VHg=reRw<yC=_|pN2h7GM44<YKGf)-PGxZdbPo7_eh%L=*fU$XtXg*4_lU_s+3ex^(Pv{716(ltT?ubfQCBuDy!ICN30zGgslGm6TKSFS+`ju=eO$2b%m)&<K<E@>nu&~y4>W1o;{l0IF&>lf3X}tuN8ChM>pxFtOg8d4izZSLkG<eQQt?)(OA;jFU~XXTyGhSR*uH0IhB5bB+YE<cirZ8im@D)qq9B>ex;&-8?WqG&^oPWL5~sSAdrP$aI`Ub4$V~hF7Lt=YBVpA2$V68l4r**->#2LN2yfx%^b(HwlIL;rON3{<J!K5W(er;FhK&-|3N_M=Ij^4nrqqQKU8QC@R7m(8zoF^I7kNydsb=$wPJ);pO+<AHB521Qc)eF(n;$*eUj1Kgd7<J{;BatvNLuv_K2d2U1N-rYeGD-gl4xJHBTB3)5>A5)pdfdjo<Kl)>?`1o2prBbFp!HFMf=Tb2{i->uoAS5LTnY0v{GMTQlwbbnNUscJ}`_4nV;F#(rZ0+eu&!XPAU7zc{1>sn^A2>t@Z$`LZxfscXwMzDVZPIm!G0$;=BY=dGz4-x?0fs95QJnPO5@?N{#ZM!omKE|QY3&2v87&A^uY;Z(0W;AY}b8HZCd7ag-s>z<Wkl66T{{`0~oCcTI)d^#rYDZ=qKNe~hh#Xk{6ajH`(yZ5G_XU^NJ+OeuRr}<fl7oQpSQ5+S+(PJdPDeTNFQ~#{yfB$y>{xi{RjsEsGxr^BS+iEP`q_wTn?%|(2b#k(;`K=gvN_ruS;#Z7>|6$>YZ&AGGOP~LIr++BkmGS38)laAT6OPu|if9~-r?x6Ahx5UnuP*R&geMiGI<0*{8ZQ@7e)7|E)sTm-i%N2Rh2%-&bTf(w$Tv%IF4q&3t6^PTU|Hvko*qcW=jZb=H7sjvVrF&DQpN0;SX~Xv8pCLpF{d1q0Ky3<V3*6;0}j*R;<7AX-U0;=?%gg5f(0sw<yXGq*NkIHrs7S8APhZ#x-O6nPP3GajS7-=z8D4aAQ~k-4v~`UB2^@dG1s<E_+?pEMHd%WIom(6Q2}|=s>qmo!I0pzOkeWN9L5;)p^yZDqDO9kh<w9AP@vcz`u9yatQf3u+xOw7P7q02H0$}$Fo}D)yHjh1U3;ffmgs<#e!CN<_><789JAI5idXJgv&6&jlzf#E4}-*-7U`>ytZ7nJUyC{8wkax%C->*1&r5a+&r?e4ODG!a-!sXc9ba{XYc?+4V>$^fahrmoOo(`1$yNCY(p8mAK1GRNl7lrg5msTC!%C?fg$qEm?_9=J_NZ^e(8Od%-hO<<em>MT!wvYqD@xxfeW&#4)BhA58<~y9G%npmUoUxy1POid5=J6JW7EKJnuhk0CCivUO*TF{G)x#!K**&Oj=n;Nwy)3}3;jnvA(tt`$e^!=2^p4*i~=EUKp|(KF<1tP2&g5y89JblwFbvsw6>uG&T=z0Ee9GzD95eSxI7?43^z<5ghoaN2@7^FGXxk#VYnK`Feh^36T1<ZsGBhcl>rN%=b(|t0s-n9&uT76pjEU&qfNTdqVi37BxS=7B)~vnASfVuE87d>imelEuh&eoo8{Qljf<6P*~;u@QCh#OqC{RZhfAu;EvYa>HeAUUMo5O4-it6<QBDXHinUf05pUXEMH+l{M4tf&7mT~st1l|5zy>WuRS1;mZkMQ{@VH`y6bD~NtP;?#*01uWZ{PR*d0%}s9M6n%c8zKFa!es@*;=nUU(eUx3gcBIhu9Lwu*D_S0aFPH{%ewekcc=m91TUp0Yj%8WL3AfAx9h&k@HorqMd-%nDslqZv?UMwg_|FgdD$`M%g0YR^+0I{P#*GFLEgA)qh(uF+J0x-s2vPNQh+tvL3$yIis7GSTFv=r?~vrOHQ%nZ&mF6N;Utoj_<YCV^sVCdyI<GvejJY=dcWr@zG(zBLg#_<AWfs4C}zR4!fupobI&7G7PoDG|na)Tlb-H!o$Mx;fM?rRM0~6aKQ~VXqm#{ZVY4)@)EE?0wHFgDsbRlEo)#y3O<yOF%Kx@&_EBa0}nWOG8`HoCO$G69+>M7@$j%<JX6AQp-LKiM+!UrMy0COfmO4^laYmw#xH#~+4-ir&5<NI!ci+t6#>C=gt2B=wWoxb8;S~dZRPVMktp^0SlyraMx~+xLxm;Zv=}7yBB}fThCUQegcb5^#u4z3n_ddfAjnHd&k@ivTltfakd39nPNtJj)r;=mqZz~hX|f#k!#_-md&euMQbjrsG1wa*aG--BXa_)0)CLp_)D^K#T#%JtAV6ss4XmMIP(lk1uuH7B`i6z;MtD%Q7Lve{;%*JSa+OtHWENACKQ$DR=0kBOx#yqiywrPgRc&P%nUOOxOwOEA5Tw9U1N4jO5O%M=+O#1FEMr@KZJL!jXJyL8Bd7qbra)*RyIJ#5^e*?}H(MAbk5z=#Xm6b>Oc9=^{HIw~zRKs-`_jqJJ+qo1kYz;mP{=p<-i$9N5#6(w`Xb5K=6aGDDy@-hE;d%i<t8b$e7Q30r*Dt!K}JYy7j2<JER~hsWpme+v1^^Ja_nI0`4PZTwF+DLlG!H6;f!$<lsbo5CUCB?2b{X76c#JOWCQ>d6aa%T03<+2CX$GRa>1y|J5)qVlF3iyqu3}(Q#7X#Vn!JQ0|Njs5CjMSDJM!F@AO&o_KpNI1cSo}39u?M6?8pP(1+VIK_HTXgiXT0O@{*LvM84Cg3sd31;bcCXFF;i)}8GSxHeKE+K7(CM>HJ;|JYc~CRF~hmu7VSjD+PG<C6v(*;_|S@qZ`N7}Ieoxqv9>kvMDwBE2YS0L)E_0p!?B=*<Mvph6D!S!Ou7z_uNK^*gaF0%lJh(c-2<n{WzI!d?YQp=#YYY#@W!*<i2ET!K-*z@2A9m|d~bEiSfN!qCLPT3v**-mG$ilnj7x3kNpFPLki1e_~nH;>jCCKNV5=pv$8$(nq34c!`AM&1ntY(VJb@KQO&R({ha<+?L6(330j{`9dY2N~BPE3tUGgdneg^P2@H+ds@LG9T;(uIIHwPwVYn;gnl7xK+NQ37@5g1v(`BwR#Zp)Y?p$55B77z;9%py&t6uB9gtcsJx7eqpmEagwUwKLK=0U9J|J?1YuGRxCkeGt*@UDHl3bqJMr>PT`=+rxWExapmz+>60Iw_6ze`(Y0x=5QtgdfyMufmnQYajSQARooke5W8f3(HHAc{16C*&yIw#`1wnk-mRkq+e*F2Ph(-WnmvGFW5+*Gw3veJK9)2p%6I-@m*9G{(9HQcU4Ukzzv28gh8a^*EfxMj@>td{-WU<Kz?F9hsj7#q5fgY_CnC6A|!r)r991h_Rn({zA$FoW=mCl&IG!SfdFolIX<pa6qV0hUYfaS4Sw+;pxADiHZs)?766(XuUV?h33(JMk>ZcGi|ax>(r5hJcG?VLAzJb&K|Ajw~?R+?*vpF8PwuW$b~TAByV$=prw(&z(wx~J7ywWnX*)5#!y`gBa@}BD0K8!MF}ZyxNHi*XgMw?K$00KHxlCYrUbxdH$(f3VngsNac~)30t^(LjFMXnT(p6%lmt&TO8t6<*Btut6Jyei>h_#d#m_7#P$+Uo6Oz3#FRVH<bfxn;{;Bn0<4UYS9f?>x_%YH5T8PW$oKl@PGG7yk0G&Rd4o?Sj3WY$m?}>OyIUr#&zIMuFgyNBpdI$r`ETOx2Gj`QHRPUCN7D4-g7^;<+M6Daq3PD+IhlfnK4vPRFM89qpkKoERlHY3fOJTIjjqgj6SUL8Rj3EXJ)rGJ?=84W*m^xx}$)8+2JtJ^!7fopGFEw$HXhH_6Gn6@>h_`s^PSifs?Gy(d!Towdyclve0(bmTz<3lOtEIZQCqOUZl^^t5ky*3&zNmABicIyrs7b08kFtXbuCKGd(G!Xk*6BF$3yc-9W<X-s4J5qID37}z*zU;6vokOxnR?Emk=D=i)>G~&_{w~fq`Ug{R`$C7KR)dG87n`UV_(D#cLUayQm&-Hu?JWREdK+>nTIQY;kk(lkLHx4)e~>#Hw3{>LKSw7eN>swzykdMh^uVGlwIJ<qyV(ULKl)hIHUd8_vpHgLOj91Rchg3mTDU!xVVZrvaQ63^c9im<)#%pHi%5*IZk~DVC2)ODk)QN*xI>s3%$yZd}^H8`}F^uX>__4HU896jhjPpB!Ou=;^6XM7lKr^5pR9ZaAA)9xggrth?#oIntdJ(*Z65WkQarPA=c<xJfAc(O+%FPFL1TTFq{qila8qfnOT~>k1g;Bh;2EM7IJt7vhR9<0AShhc~iS;U*cv0IzFi_zNfHMMI&Q<3q9oO5&7|2o`x@pOeCB{sYPSsK_Z~C8Pbj0C9tupfS!RLrcES5@-YbU<oX0mCbTtkhdPav9m0(ItMojU(Mfy{XQ1fb0!=XsGFzG=2xBnyvKRjAow5ElQ`$!05Xk~Y9lx}`V-xZWB}ReAhP~DZenqYdP&s*JAmDGL)SH`L6cfVQ7e8YXmXN>SEV#`TL_GRYM}`_70*sA!(xoxed@-vkBg|t%ZgIr|MOxj^lmd<t(|I+D>brl$P0W?^)X4<f&8IIn>)7oA`0r>0;|E_j89Wd)@0&NJSu9-}fxG5Y14G2msDTA}W$a2Wl3l$PHvE=o)seUc+=uS|G>aiY2q2T^ga)%{lWQ)S)X$Uuidx|c1o^Jqz?aovlWacPMtbcX2Fc1#O`8Ju215)H%{CWwm+*w$Qx4i`8hQGZd<B6|v<&<IGAK(}!?f^>vMstET%rv^Rr7~F|1;@Xe{GTUqhT7!;0^p4PfN}l4~jpLVIX_~B5UIVqYJn;vl8@$oMX-$gNhpZeAM{?l9`X!$GH)3+d$7bTfeH6>7V#wP?f?3WTMWCt7W;_zDBlZRL1eka#sfV8Jx7}71OB2Pq}Aeque#P(_zw|IeF5Y&1gUoc0U?ac0USdrVtDe(y%kPRdU!#1`w(DZUBV9IFJFJA?<GjE;TbsEiGZEism*XLK|uiVJ4wCL`B!oDhnYntV%PnOdizDxnT5CCA>n`C3&H7>w>DqVQeT&zxIWGUk7a2xD`V66%J7dJ^6ALAgpzMNrOS&%9l|7@3uh1=|NNRzGl#;X59(1rCE&>!obxd;=ZRQ(W6G;9;ltA@IIA&Tj=p{R$z{0dcpdI_evgWe_{72P^es*PZ?KiU`Un{btoUK&;EuX!Wti-!H_g{pOc-06@<jL!dm{g$cG|XZ|s#)qHUjkIwDEcVG1(sYv02TjMOW=63kd7@e4-D*Y{vv$(4Xy)L*CWOQdG4zB{g#NzlJSfa&U{i)P`2p~jQpY}mSV?P=%KNs{Ort&$SP&LvMKAialk_<Qs?C54=Ku2aH(S0dpe9t^$ML3^0ijvaXul~o4>jx1?yV)(0UuJHBC<BO7u1fZ52d4QmkTAn0TeH9XxuO^;B*243K({GV4k7#t0kQQa++G&c?8YXtfXUGWtOXjw&+6|+;yc(yqK)L3nz!P*svNl$3V${MY8nY!qCj}r@;%Dr(;fd7Z742t44KQ-dG>bV-Sh46GI2*uik`M~IW8*|&i>h`FU6}xBZm?cG)oY9ZKeGKJB0o86OQ9ZnXCXnuVsj&$6j&>_eWWPz8}Odw%QUg^1bqv!g7Lw4?1VSNn0tLTMJ`NfZ7~Xc+r4h}K>7(5LExMKt}{qe#d`J}IJ+W3s9B4YoV_w>g`B)b?P${ja>d4sgu{sfEomnjPUEJ%!UQS0D4|vzF=24Z)8M&)sG$Q4Q8)9#P6m`R!FRlw85g4RX9sn6A)0M5OaKZA4k6v4i)ZSO{hC`}ZHlvI)P@yp`9o*6*!71G_Hf&mo6jA{O@FdObYge_5t&W*hD5c<B`)Msncu>fZ8rZ?qzj}O`S{)oq?H-^xJ{Dp=}`uWB7`yTRU86gGpgU>^~a6;t3>#g`o8J@m1l7w9Yy9NNC-i6H`~x&t5@)UAtib^L7Wk{Y?KrE+)HiZ9pp@_Nn{W3Muouu20({Hm@r4wt3%!Xu5DbFP$%`o)aB2liC86J(uCLGO*&@S1=-bs_bG5A+f<^j?GXxZI_w-WR4~TzV-n|2pl!FrOIO%R=oIDUoohh}t*TumhlJe%LJhZ}6-cwN3#$AU+DLw=y@OYe7@JZs_8nNy(+UG-*p{-EvcK$v;5YXC@ZJ$@1O=j1M4?k#o=wy^Az1Qo>nsE>s@i9qt3M7gQ%3{+v!ingKTLGWgunPlUItQe&&VCire;3nV!)Tv#A$nF3-%{MOAe@HwF|2I81_HJ@(`UvfRxszSS*6>yFkqEcQd6D1avAW{bO@R;3_fY9GH<ecl@MAHEOZOU+ZaVU_Vpziz35A#zrv(PcoFzB95XD!2(}=5I2}m4TfCi>EMLv0{tTObWEV#c4%&Y$5|Q%p)^DX_BDQPu?18`BPU(33&0-Hj{IL<^$Y(W=v9V#q)L-%njYZ<4w`yD3y;8&grGJ7FN@Ok$$^v*EOG`X+n0NZ`w*OLDN(X6XOBEcqH85jQ}3D>OP{x5cU~lP&@RYgl5?V#5Ln({%zSuXj@U*?$XOA*;KF(%vl(2oTwyzpGZPHEw_XKMrZDOo)g3hbH*SB{4+Xu{gcpHaWxhrd4%1U&)>_cfS=)%#wUmvq2<{+;6i;;!y0oshDqo|(F7;ZsYYOvB_HZ@KvA><=diX1p&oOHc<DDXROC7iB5>G54=xdx2PR1yC!75tz>kL6zs}X9XZwO77a~p4UZ(0Q#L7=NNbGi~Bv<ilzh`UMS#Shmu6WAalPQaAuwXqz~)|>^AR6E4RVrBe=Y6mc}*1U>{$Qsx!ma(=Zyj}qp;_^;;VZ>_OhZ>(nmhm{S%(G@P@Z4Q!5IVAh;($31F}Ejc-_lI(NTWZM>%=pp83A=UlcvT>cFq6<PFfeC3oNlBXrC!v$jO=8e}C21iaJ8d0KXg}18Dsf>2qvrH@N7~c$Y~17>?;<uGCb~fQy-T4r0mAd1WV4>ivh8>A%s<BnMykN3|wh&6G+-M{%)q@npOhQN{p)fna4=ir@vp1BEno%7wQJ*E;(mdO>`Y&t1s@A%h%lys#7lBB3G}7zU$Bw#FhYHr5wIE-=kI@=v+lA>zU)V_^WD#$3?#c%fG(4`>Qv?x*!@A_1jDgI4^N3Gl6)dSmkR=#M_M3!f3ReJ+(s5&%+LOC5u5b3LC$W7^;9LYhLjYeQVZ(4&x!4QeSizUFPZ2ylJXf)O$Mz{&Acm46PeU)ldq;witm4~?jMikDzWSrIsD<$NS^Syz0WsfZwlBa#l+1Cp;@x)`?+qWycvU<YZ_D&)L=-AIUoe)2WwahVy)u@U4YiCsdoK$@-|gFd4pi5E#@29D8$r7l5JTogDf9_UL?D3V}{-29ZY^Zn4mBxsp^EDxCwqd+1sd%UDG4@f!W3D#TIO6Vn*Y9<QgG;?9d1kcsa^-p_9E>Lz3n^G;GK;R`RpbGHk2-E?#;W{&vcwNrL%_yTG&R!&to9V14<+c&xj`hsqp*P4;m6UZ4(m=g-<vQE5)}Jf0<Bxcwuh_XWh(TD7Hz$|^Q$k_B`KjI&%p?v<zSkW&36=9%K4{f|=<lGKya~?KgYERVJEe<htoGY-$d&-MEXxGItIRCRsH=$B(IG(BgB5|N?N5{&=&qW%I7NLU<1ktkVtBg|5q3)d6Y&lD0zUTn7Hdm@Apbo^;6gQXyOo%ed@woWhJM{{SiW4%$oB;k+Vrf?2G~L!N$#U)maY`jTJA+1(@2db3zSpshPg#g9>pzTr>KBAE++Y6y+9G`n3(Zaqz^oKK4X2sXZ?k)Gap5oAI##OoJqeMc(6K4U{g+d<Tez{;~*_boXdeVyHj;Gx$U71NsHrJ8&vn-3`gZM@Q5n45i5Fz%RbY*0dXj@TIR*Z9}xaPJFZ?`xriHm0CSHUF{gw7oOl`oKGv$E%1XRGNDCG;7HNWaK)r5mp=nC6&Gbbqy2{ILmr3f%qn-srx0rXrff8zzw2&V={a&z`5R;tbpFAZtwQe05=|}%`)ZrpkzJ_}!q38oi4W<q>mKKVNWU+pXLoeOT$@WP?QAj-F2RieT$uA7y4Q&B{WbiEIDV(p_5Q@gQL3aowecQEQPoI<JcH};m%MhqC!{ut4a=l(h4<}>4{AeG8Y$ecx=7Y~Vr(;l*l?Lr|dQ2}e{&Q`_n=SAJ-{d6c#+oJTr#L<={~6&}k#2h6itK*($5?QOJ;sm)8T=uh2yZ)h3<M7sO#(~$mXZ5Bi&hG#MB-o8>G4ryYhwiwypw_Qw_1!g)gj-$^wRv-Vp(12)jet(XA_f+$n=dor9>F%AWWg~2PLNvymQ$_|AmJ&TyF}EyM*@TW!}9gvCLFT<=XxN9tGp)mA`PegQlMqY}RF}D{B#FklZ8^@*SJ#810j{*9+%)t$F)kroD`jyuGZi<DSwL9gAka$md$)=l;00F*elzMCO=6v)irpLDr^u(zsld&t_PuAsj`4#WZuNLCmyKm_5r*us4k2-4O4+Nhrc^H3%cWwE3S-s?`Gy@V+G79ke#qr~)_`oGHEtFR_w2#Z+vG4alpBfT|1zx!b=`l#A|Hm1GJQ=~fC;&~M&N=5`MtK?sQQm8rUQ6$$>RaQWgEGhxIkT>5K4sF*kg9QaICjQU8E1Dr;&wQ*NL<_qGN=TqpS<hcOg+pj17eH&-rLNfiI$`NHs#tM~V0-OkF-&cxpR*VetS(j@9{bebIS&Fm}+NYj~H(uK;>~ZeT8V$z(t5>>N{f0P~eMk}px{T{X;hwta+FNTJU{%V{tSfg2Pz5cS-AJSK@Iu?Wh0F3b40+hkCDa~wt84FP=a4HiL_;ugUL|hfH#{GM<3;GF7}*mK#w6Ofc;od$&d}o#NX$=T3X30^*YIW)<(LCBJ))1O4%$g2)uR%hutg?HisXMM)EM{`;2wUP4@($5B&0e*Tsze5#yUp_*{Pt8C>M#EyofZEf{R@wfolgH*I#}HO4bRq#a#P_F?QmxZK&>S(80{){FsSP&d0$IpHw|!$q-OZfEQ2UT^OeF<6z-CE;fWt@e<rz8LC{ECKB6XQrNN`E}WpANypvxg=xd)Cb~GwS?=ceU$ZIaB_%MCc0M*wi(=mZ2ehd$TZj_UdtZG6zQhc-R8}D~0lDd{&5#pznn;mtUOtgs%N004(Uc)(=;`}vQ%I5y`ke||a_F%6PJ1d}-QEtJ++m>Od&acX!645brmbcTGWtlTT6Q{aI)|o1_z16jKVoO+#M@z-Z0_!{NZ};N$Tknji86GHUgIU>$7~)`(0wpqYP=Ek<Qe~jrZN<tjSSc0z%pSqOY8bnzyx=uJAwqGKv)MAcSQ7w2+32G8!`uGit-ut5uaG#=X9xZL%FEi>AOKctbLKS<oZCoc40$0tHP|NI0_1~6cocqp~9ir68Kf*Fo;n_x3p8Hw|N@0ALIZGUYxM&ItcOeij>Rknp(lE0<jduws6)`xnYY=u5Ct1i`X4YijI>R?Lq`ifjFuaXu6txPHn|&jcJ+ffCcU7n;yiOP`hmTw%44igxZ|qJk2O)3IYPCj3cbFjjrqiVtftH>^AsYAfpFlL&PsL?Nt;6-q7tR;euz7G9IXxD0cp_!r??;Kz|zUk}m?ts@3}hsC69EFH%VPSEj@E5|MSq4BM}-15BvD_L#mJFlwLKAHbW>06v9{nW$3`^eeJIyX^amll(CXQ30w#rUjOD1V;<aRclZ1_(EXdoKLi5Qe&z#;N8tXNnY_|qtE}J;dy)m8`s|ifJq+OPTFvJ(enz|oUSjhGZ!?abP@62k_@gRM79&$e(ta5QB5xI(qlW>Q&dg~6x^rB*Z&12B|Q82I;{rl;a{#ta+zr+??<OdnrY_TP!jll-ZktOVEmR|^8hRp(HXN{oR)19I8NJ~yE(eiwOWn~buLivp)CgMrNT#`IW{?W@NXtzPkp8o8tB-je=)b*95K&GE-e5yWwcU_p(+&nQWdiLr`25mt2ci3^;$>QQ@RS*gGnWuQYy>W80E1l10Yg)$aQsi<FV9+-ZxX|Uf@gn5H$0g_?|W$oGw{GAp$7cgQCNl&Hr49ReCmJ)sX7-rqePd*^GX^F_8BrHg)(e!rq0_CHHCG`FUlYmXks^H#BW@QtJhcKvs{Al*&C#@<;K2&$n1%9>!o|#1P^r@7*k7>+mdBoph2kW1WVYQ_b%EOK3F8IK2>PM{V4HG(;srsIMp49*1e`)kF&3>9$pM^h0ZZ!fiXeDm)sOqMnQ7WtWS)p9VF6jMD1iiJk=$|DU*DF#tL;RE|(m5+1~&py_}t1aPfh2itjl+N~U2^PnhXfKZyjGZEXz@FyD_!+SVQr!^Ph`9A^}Go%<1P5#T#nQOBP2NAan#HGmm8Q(?2LF`ho?xVL|Kekt!k2VgS$Y1jFY)D&-0UmN{(tC{a*fqZ=DGqbbfs}K+%vetIAWsN_d|6IYvF4Qq0w}yG#Xm$Q2Pzm2<w7}m6i=+aQJSn<ghRolaTK42<yDG)gI~|GvE`~1YvDBpS})IOFP`z_Ge(6WiEDI|_<7H5Ry;M&f38P5ty#vxS&S+v=Gh2tFmv)Ix5GwKHYlBBNy?~Xx2WUSVOdLVvh?Ty#At>8zC{TOh6&<sR*Ip30EGt14IU*%5lna!jfsM{*oUordhN9S=pbtbvKk=EA&R+ejxoMY;rnISN+^iHZE08VB6LASL7+6A6YHRrb1M>YFd=XXjz457toT)L#SNLW$FHRd%kOK^^$DkdhifPzFaNJJ=~6g9`pAcNXUEwED`S~|-YXkI>EcBHx6w?XiV`vefm!B*V^jRxFP-7Runb0`yz5iDP#gUI0jssyYD|yl&<A@704#xLKaD^7JWFq?=L^tV1-L%yn5R*}q4>+K;?gCrwTnmxV=1-gJj3^F&og`B3p{--{=ZXC!(BX96PQtXVu15q*Sd}ZS~sn@BvWf~jZwmg%&qgUDX&2CB6tOfh5&uTFpR7-K87F^#iuwMR=c;*CO=dNr;huaZ{Q|Zy%ga;8+rVvFF)rZa>*NdH<8c8fc73{woQc`)&9j7HiW%?0n3Y=P*I543agr~llMu-5X0LIC>%heqbKExBuMUw=zlOuY-K<>YLu=%K7v1V#iE~u9<ypG3cwjHF%?}w7msrOYBh$3tT633p_lijldY05{0c!2as)4h2M-@jz0iazc7Y7o`!AVwCZpFF>Vqw6uWr)Jo-S@bYl#yuA9J?x>K!53)2#Bqd{al%FyZUwPgW?j^Fdp|Wv)$&8iN}<TB=h+9DF9%6At#3i6TIE`ceXTb<-uIWtr7uB*28g6l%aTI<igWH%1=p(wJDuyWq6(Iob0t7kquc8x_*le^AO#&tbM^Um;NX!Ue>a;@8|qH18O53=T}o^Olo4aEJiuZmWoHnGAV4Ln?>b>Dl<owkaPoGZk+Ui6*wAsZTl`Ek7lz(_s%S<|I52&{2=hJ05lsAUTmiBS)Dz{rM?3njgXRIy>2NNi^T+@$pJBXXZ%!Byi?32&jNO`5RBn<OlKC*ay@99o6tO;?UNjV4hqLn2ViAj~xS<nPK3b3*DB1?Y+|ZuzTCe$%o@*&oBIw0V<O!m0Y3=i)wNA2-U&}am{+d<C#PR(JdNWUkiXquOuMz&0x&d^34F<vm(+qbH#w@lM-N&E8cE&=PF*52Ix_5^3VvyX&_^HvaR|3s6Pt<IJ*!ij&^Xta$3M<Az+x~hDM{7>Y5SNL9>(xpgknrd0q_ZJH<%JYy*wWZ2P<5;m)1Kl&De{5FZO2lEiPvonMaNYNF4#67OlF`|;dj#S-k05JXke_ry<0?KT*QLA7$2L>zy``t2H9@?{|ikQi@iEIgPW%pl<^T{sS;ag~s4SQhtCKF`cPO03Wo8xPb?CDB8-LP`LDgcKv;4|_tdY=Wo^4JR2ynHa05&!?nok=_(jKllpkhE|tZbV*~jB@uqx9wtsvmyP4X|33+*`k<)8B_F+mM5wQimQ}gDU0J#Gfl%_JK*yJYfLrGR#;%Z=IYWaD%W5PLnrNGIkImyLHnA4IO$5GNiJ;a>c|k+wDKTkRD3D`|_vI67yUIIn@z>ifL6tgysE{0h8q<-~tC3-bfiO`5<?xDikn;fpiLE4y!A>K3Lo>jFdjLii<YdKc-eDwNrYDY%hB`FXg$6&l6CO080+}`)BPEp4Cx-2@9LuD(T#x-f9Q_i&*uhAPd{;?Iu8tvg6lXX`2KmpDjKs-mOj+;=UVT2|AwBF|F~cR%c&3aytmDG!*9}arIw-G&8%V(SGAG|~2)rGsq_50lP!+!4@@eeC?V5vi?VuMy`&evKCtjBi`eNlXI65uw>J-zfr;xG3h5;7KRs;U7q_L{iRA{7e23Lxe1dU1h<Qdy-re38wNk3vkxyDv02HF@ZRW+fRasSsf%eDs0<}+AEYJzKdf6BUG#87iZ>cR>3gsBW~7OroD4qlZ^QMAz!yDW(yfL_D#z!rh6D;4{Xx1iIN{she|5|KG(D7iArH-2mAC`EtZ{|iEWH%7PSb%CM}uoa5up|nXtp=`ri`gVh}f<OtB7!SNXAtnEVHFn{Cj+}<|(+!4_3+K?VCpK>q-5?lAUg}M~RFE1@EWA`lW3Efn_YP*vHJjn8i^F1r6L`%D%`jnvKUmRkL+nG#GA*v*sl0?1a2C-;_v&#zZeoCRph%WES1ubwp;a;L0|^Z8j6Vbr;M;G*tbgZ9xwoKp?mWcvg&Vw#1*!QW4iFV`h^`HTcRe(XVqTFPhll#np;~)=CjM)8Wb^s3k6tRuQ28JmTF7UtNM|3p<+cy83y2cHtn)|r`EY`B?v^l7g`yN!o1ZGa^<xPwXDrm7MmCVnx*y*_&2L1wV>of`U37DK7|Z2MX)n9V7Bmo^nCN_S`Z*d*Zi;c?khF?WSy&;jLP>*q0eyyY$UZMz;h3fMoOC__aD}10$KLYc?{WrLXMZ-3`|3CVj9hqc0mzuecxJiIWlcUFK=k3ZYq^4(oQD2{xtnlDsn3|Z+`!Vl%9(JGg4Lmw3=b*^8sM!Jj36f)U49^i%jCOz0Sdc-dUrQ9`v3$Cm<dG5ydCM%2gVeI`&Fqo#|0sSs1$rXNP|TbBkotr@~uL-%>bAh--sKTPTB;P5vH9ij;LYQZcRKvCk1Qr7@G17DSh;DSJm)WUEuB<%>gM-@*CqY2HCAze;5W@nBkKfD3hV6r*RKb_GwMB3D)OXz7_}Ronu;CV|cvmLs4r79zNa#(-rQ-2HQ^$Ux<KlEjPBZT%`Zly2ZJK&y$Hut%?hOij}nT%A3N-_yIcU#u8!*zxgyc_9`^!@?_vVs5zgfee>oAybNulJa=h})9Tn=>VU@tp(p1x13VeyRk*Z8m{R)iN54VxO}`0Uw2;2DAnZH_5UZIEOCsql-lm*;MILPIfHbAc5sU8V7gKxTNlh$oU7nM}*B;uKeDS(3z-6|E?=xr5oBJB{PuS!FjZmbGQVc=~=8My!XNIdqN)pPfS#fY0PQpOkiq409vv`w#=BJHo$37!0b9O4!+b{+fNdQ)$q1iiPp86xXuD!OO|8DSrjZRLSfME(%Thq1fKkgV|%Y}U$FGEkOIt6EjjKquJ^YvnAE%tp`-4dsnij1U14JLjz)e6|P1U$tl2tfF*<Y>jS<ufITh<*=@CKKHfpiKMcZxAXi_i^;RVI~`a{QaA(Z=qFZxSC}MiiUH;g8xwmN=3BpRCT9Lwg47D1R*DHQZ{~SpQ?orMBvC1yyK`r5E7n0KEp1B8pd?+^n<}$8?Gv1Dtl$60eIO6+pxi0De5*rwAZ3Q$f-O}^k}g=pg$WAkg@<T##%Q_5*DC7r^ptNEH+OR2$by2+rUCMaX9>^rfp9hP2Nzk=F@a4m&XR?QhL}_J|=be^1tS#el$@+2uLvn#+6d9iCoReb^B+P24mTF=qLuXk<%$8;aZSz*ZLR+62-y?8WI5iUO}`9RMBY;Q!V}I-&wDGMg!gdNqY@%<1D1auAC8P;15YnmaF<9U+BMf$ORC)Qz*-9D3F;husM2w?z;WS0ck!r5JWW~LdwhyyC=~YtSaX|PJwP4iob?|l^2@r9WS%)nK7~HB%>T?+n(*kpea{HbSy_=ci6G^7>>QE*U*w+kjZW{wFn3*1`%R+aul$Lln_=@p~28fh%3Wwqg^35wrDKS#R35CU>f<6(uq;dc7J(ga`By~ufI9YwNE5=M+E1zmWbqktixRS{3O}RHy=62VLGsK?I%AVZAw-`GfF1ewN4|X?nmW5vydy&TT7n!!0SHdBV~MShbw|9+QLaH>AK1L4O~#Z`<YMRc!Z8(1ndC&1;bb?>5&R{{FDsjb0w`ulIJ}Vv6X?FZ3?;U$N!u)ay^F9hrOI$2U-aBR8ug{Uh!?cCIjRfr<@`RPxV?rq<gBtGt`uVFz57D^}VMtKQvUNk$!9l=M40fN-8t252%tZo-z8!eGjJw4!u?p#Lsl%rfOgCZAg>gd{gKZyerIYZ1v(73e=K!d4}|n;-`dPyeTzCAq)X<_$z#Fqke-Vv?m|fXpaaW9V0qXV;ys<z>Rcq0L~FgRSLnd?y`c$Ex|TN^}h8i4@;qEx9$~U1sjj+_gF6a#a;^jIPy6Rf}e9)sPwt2eX!Ly+y4cuJ$V1du{b`ca$0)@ny)2wXtQ%s=xqJf!H{v6x2>1<MQ*rsn5?a_q*oh^!;4=@Ii5Hz;+(^+3g*FSFm#@{{?F>$|9Ipc$6k@Z4YN2hdl88zU{XeN&OF-X6A;Drb%%=4q|0*$`)?cW9x^*S?sb^Z7PJs8$<BQB1p4NM?R28CF)=nazqQSP!>3X$9?sanv$@Vka?FBRgr~Xqjn~?(qxNwYde19H^DQuU2@WdeoX&lhBa{CTA^iey#~)?D_UNjwS3e3d35Xo8-G<7oysp&mBg#)kRXU(yR#R>j)eQFwiea9wYZPMTIYu-so|8feh5Nn^?IO=_cf!|Oh(Z5+y8wf{PGu?CC=C_`9D!i{Fmt{VeIsYGAApEpm*;93CB@>!oHbt-KrK*7Wrq7tL8u53G!^1~{BMiygxHe3ir?nV`ZkInd>4V?y{(!d;sqxRRg=RcFP);&b`lHZ&i!iiotP5wh6q$+gOxm!RnqR_$<~yA$9qG}4m#r{r};{EoiReYR=u7AK{v3clA0}DVAlS22J|I*+kfGWHNgZhJO;vHCeWLt;FRH^Jb{Z9-$;zS+q6mAdM2F;>PnzP^xVO_3s4rrZ(C}zerwI012P7lh<oiTos*$#VHKd!|L~vrUp47oq}6<oh~UV7kAaCe_|rrW2PA*qlw%Y-DiVQM%bSSj#*zA*cpmO~5eW&<3x}Q~H)^JU0f1iG<-w@+6^s8a)zj1I!t6gWPLgdyUvV(#wN~)zF`-;KOHsXxbl@9ykd=909<CIGdldG_VhOTq;5Fa7QRFjutx|R>-1VZpKNS0mzmJ>O6C_D(Q;J6s4g%2h(?qUh2g$u4B`@UIwdW_IQZ`F3r*t0W%Z4}kK7^wNLJEBr-R!c)PY~cXqD!lQg4~WJH@2GZcn_|fM+>D{jrcW3*~Vw~{#6X+1`~xG6su7tI(d5_{%zv5oT4MC^72RpmxHPVN0~GjDS5;|`B|o;xeB%}&hpMEKw}k9Dch=ik1ZcV_v3@uGRLrXd|@MYqZb1)4^j9%d8%zJZNW3qi0)@L`M^dk7jyX#fe?1Qs`g-~G9$ohLK4*&0VoKj<%MWlTh42erNjrzCBSC*6;c=0*sM5RuRHY|PCG<$mF%J|mdKoof4X;dqA=QM&@ci{KlLqquhMY=dA0+1$EY)C=<d2Jq^AFLa;<9|aCq!aOCF3np)$j?GeSOW!t<yH(wldd8wR%>qbRRmoP>Q@fnIGB43B`rIy$0eEC_}cff+%KJaJ8Fev8h?FP}ivoS=wKmbr_&zVD3&jWX^($ZKPfWC$!wE~$>FkZgnCSa-qZojx4HKC#OAE9m+{O>92gy0g!EL$35mD2q@p7TWtt++m@*UNJ(R<Y$2UJ3ZH9X9P+oO|{n)md<k|&*usO;gCxDW-?S^knOChLHV@BHZCc2D`~XTKNQI((boh<SG1TGg<gxVlkX_)+cOQ^gT;fvgWWDbmo`aE@2%a;C;RMf8a`I*PZMh6OWZ}#xMWPsV(Pc3VW%W`2QEE|kjF`Kwcu~)S$C$>2F4F7&nE-ZSpNi>*`$^}NR^|16M@k!D8IjhU0g)MF@XVOFxXJ@pE2QwP(!bkkDr=ACww1JmF;y~lH22sErZ3?vIuQt{0R%MC0Gtdv?Tvl+dVC_&{dPDPK!4+gicC`PHD!aCq%yHMeNdmT}N>okBP{$e!uDqal-8UC0ZwGiD8j<l8JGBIw}-vmWoB|sI1UJy1FGoq{8V9qoG+~+$Ut*-h})l(Yq{S*iDe#r(uJpAGkNf_^qS&tA6Lxv2aC$hI2LvxLsflL7aZyH>RRqC+N!WhYFTK6Xkk#A(;C<LQ@v1Aur8Z=mPHglsj`XsR_OhkHb)QuU90eS%~H3bZ)#LK&AuGqP8H;SJYyGY*1*+@dhi}1X&gVI`9*{xr}A2fF*M}7lS%v`X?S%>j#~b=d6(^BuEB~+s~l;e2VVpuNNO89m|?s&eK<U<XO`G=Ou1sp0t<QJqzCI$JyB=a^)Xd7N|1SFMK3-qUV!*NkX((WW`p3<NA{L$n8mN+=D<Zqbw7DB|IC2xj8ijZL?9-q96hyu`f=X8mHVUtpZ)WaN0MeHauFy(hxPdh)A;b@S0t2WDLY@&E+*UVV-8D3Uwxsq<Yo-@Wp2m?JsgNIgFHcgxAm(GBC&Khv_-j%Yu+g_sxF0bHd^y4b7JbUstVb(I@Dl@az0@YNQ<InwqBKnvbGL-(wQ?MDi{B5Pyhg8)tGY`x#g^-LcsQhyBVb;y$-VIStY|<#7-l+!AH0J0?SD^g?^>(1BL<1Ur4gdbSiM@@cyU(i>-YxEHC~Z?X`@1+1ksDh<^|;;1X6-zU3)ko5>J(<$#K<^+rdNas5x##Rt>3G3%TOi?>WKL`lzS_P^+->0>=s@<`IvuZmrchtlOuYV?;hVd?Fr|~W<;$Ncr3JQm+FN_66nNHkI%A5cRSTEp9!$yDxal#0NFWT^k7D|{y>X6p}LZswyE)s=e8Jz-J000586b`$dn&EPvV$0tk*=Lhyrivkt4Qj~V*EC~zP^^q_-z2pZp<##skpYYZVDX6qgBWo82(9o)J9bbczm?l04O0Ub#Z}Leldjh&o=N1_lt3DZ2g__pOH0=y+t$7%#f$uA%x9jIx(-|TtRuSO571?>^Qq7)xHQ#gJf1B=f1`5L10xSagje$T*~<@P@70;!p=_{;P@y*G!FQ0G^ugv5Jcm6RP5F3<9Q)bZpru-ruT13r1H!Oi`I!M_?lY6LOsByEix^<HOH6wuX_=-Z%R${cvwpBU6`FxLhY7}rYp8!0To51eslI*L&>*MA-rit<pX{)9gV%IIv_IYybxOtq<I^omv(@+|Lt%fZfdG+S3sFK)3pukN_bNIJaFm3eivf$uK)17?xujNH(#=K_#pVfR0_mBEG0f2gnjLSti-2sz+gDt|e7DNL?CmR6F$^LzA04O1=jGS`fA<p+40(mqKO|yPjPbio*=IGZGqML{mkenghr#7jGKo>=Lqs}7AR4&g{C|M-xeo>o{A!H9f@7?x`s(F~kh&CK49h#HJaqojNhxV55vzsw$ev&7+Rj%_MgUwR>9`|S(!2vCkCueqaXHc*6_4tYJ27u8u|tvLZxQl{;xSLuS^}rv`e80)4u!IMg9{qzx1I`1Jpj`=%?sDHs-ICT`dX84s=UvI{k3k5DhNoSmp&@)vMk{3O}&zyA`xZ~NYJLwbjjEsI(wp*M^Uc`iH%u|ufJHp?5y>dnzG%JmXmEChXLnkJmOq_r~N==KYhMS6l28~0491*BRGr(seGsKPd7`2z+4d@M2Kthe?qdUF>!><CUO^<W&+Kw2?g#V71yMIU>ledX*yOV*Za2~_ot?@Ag;2Wk^fnbM;B{frY>!%Mur!N0~(pNC`h3_H0;B&3ubs(Pk122#h$5o`jXUBhlz-5i3G1j%lUDOW_LQg1O%KIg2_j@vGdPbI=q}tgHNVbDu^K12JpfZ9JU27SSO`vqlP+a5jq_4@iX(YaS^y*U3dq*L!7~7&<XLn0y#D|SR3~5<KE3I&6btxPGZo_fm^>0qPOT;EgVODr~i6lJXXOR$ZdBDpw&{1MrLPVut=2_BGgKaPj&H$UEqcyu3?*sFUXUwgi6xk-b9K@r{xlr16pnfi^4@Y5wfj>IOv!G+Pk(~h~WU?1lG&|oe{FZ8Tl<;DsiX5Tqpd@kt@YL1aju2)Et2q?I5XIiWmE*Yqm2Ylm0Zm>syTXEL*v9mS^ipstyu)bNxcLGzXdXvf0Xwwd_zjsx<a<2TqA~RE;S42qUTgw+qwCsM7TAh6=`&%`D~g&V9JmK165b#(sgjsRis))_ugL)6o3&%WPn_k3TK36p0R0G!e#rR=SUU%N2H;kxY8)D}aO>;6U#vO;P;+Y=(}V>CbTiwxPOe3x+L-EfdN(gNlmWS}J}lfM@RCyte*hHy&G~q%uHJCv#v`ls~6r9`QVpOtb2#MJWs>WX1doLl0SpSZ-7h0W#QoiO2KaxDIa;JimP*khC6X8y_lY{l8NH4s%ZWXd>~>IxrrNYt9D2M>hGQn+D8n3o3zxxNKMoLpiVnt2EOEXO1*C4yLylTq$ohPv@EiBtakpbt*Yz)&n)5^hWh9u{;XAD6qiDZR_ed>zM_gf72)|%)rDXp^Xs%XpheY8484X!o~U}zMrR5(^TvXLJy*vseprgTgO`3s8c0hEyh;&TDixV<T?vfBQjJz>{qEkdyoIR1RSITu3u490ru4K;re3Cw(4Vmt+haZl?5{fsmH)`rR%Sr0736~q6BWJ_D~(p1mwtOX8L1jcDoRc$TD)9Dc~6b94kBR7&!)zf5i1G9a42-m1k>n|La+$>Q$eyResRB?;YCYz;HPZu9gj%)oaR>p=dUi!`C9vT=F`W$Z;omDZr$Z+>&Kuxk}j(U@ZKgF2?@lkBC%<k7H={y<I3_AMLOX2KhQSY?iLswO_2H&idLwup=ijInWioyjT3;#u8{7oeAOR^+k!m53<t*gxpUrt}P1|@&^d*;Hb^pbA6fM!WL=?of;ILh3cP$xEsnv5QVX-ng6n^qdqw{V-hM6@7M9L01E(vz;%zg<qYWy7Cb=T=<!L6AA`QT8=c-cSJN#PoSwnN6G}pbhzeC<Lfv~V3REs2sI2nH=8ztyE3x;IRNpMBQANbH*#x3RYJv?~w=Qg+R|c|4>jdH%35@+HU6va|G)9a}6a&`oV|Zl9YrrOk_4~Lcqog)X98)v>l-d2rUXTyptE{p8wtk1?Byl2j$>7tnc(TzHhqI4FD(NKyi)#+KPj+7~HT@G9pTX)U2VBF}ZOD=)<;g$G!ab|b?HcHPHl9o$j=V%TdwSH#w6%kp<L;<Us}Dgg9F*M=4<o!>fzpOlEWmXx(LmrT#bDFJuWpD!S|qwKM!q_3%y2wbsjBCEyme;n%WxX9vhD&fK+xq?I#lh}HG=L#aapW)6;Zj}W&G!BnZsp~lkz`%8tiDc=#3H^#FDXnmTl0AbEHq@oLF8Od48sJuktcma<G@y#;fTV8^#41*p-VHr12A6Mg<fv(0H%qXD(PYE^f*jN12X2!r29TStbRu1+E$p>)dWpLVh7P18X3l0CKLps1ZPOeZat)Ojl?w+3pQYK<-$2M@Zjhv^g?;3E@a~&*K5;@bCWWK-*92a+#5GMIJ}vmdsx#o@F7nRve{hh`$l@5uik@aRhT`w8tG1iF8?y$P?Er;ozk11V|(QWek63=wxE1o@acloM}rMhj`vcCmQ9McS@$y*8N!xdr_^HCGNCMT3N0_mbS(;+u4BDO95Rb#{6p{*p@DWu)`!Wpj71R2<q4h)*pi%ZHedQpfXK9lK^!LUThyBoX2wz1n2!Z-MOtSedib$kid#y&;mVZyo`8Lyyb`8XohL!GIY64C4J<lo7}SDz62=5W<uIgN`g&0Z9#7+j(s^L`ik601uH!{GRqhFoD?n~T;^4$6cgS8Vs`{VIa?B4porB3`<SQz#a|qS{PdW!k#S$iPGJkNEh4pG)L4W78Nrbv^gfNCERoch)UdQYiqMpR2cxsNKKyr3KNj`FNOUTdr(V3;RvaYirwub&yDsxRp}X|#TbV!#G#H_=v(izt`uSZwln`<OUn)P10=k)F8$$Hnk8cc&49gc}gq>#v6bE^9QSLK-sE~h(@^r(e45400>jU9eC_WNa3VCVq3HRDyF9D?t_>0s*Nbp0NF*4jq8>@e?Z@kmmMDE$)h8SBI3=I76f7i|yzUQ>`ubZ;d5eX!}9za#qoY|mAG>BT3DJOsl;HU-Q;bxig!t8t0#326*s!9JO28xHXzlRAg)vJE#A5s=!_i=$9?S5lL+2Tu+EnzgnBjM_jf^@V>q{)5?7ul_=>geh3CC!eZ#Wx6W1;$#Tyx9iiR00Vt0x%Tnoz18IBc|VyO|tDqxufR$IY0Sg41n^BNCDmA-xXOwXFkFh%I7gYNw^J&^2|Jco-0S6uO$!0o@tFj%zEIdAPWJamHh@JO{!vDQ)-%s(^{UTUn?`s|8A59DR6;dr%FKiPivHG+xT&uP^`9*J`qt_if`jDc!e~W92j~)82m5?fOmGo0fAMdQqbq7kvTQ;W)0_>SssU3kIB@XB_q9e`kO_VkdN<zItfp4<{DAOKySL`_T%>$FgpWd@hs`GmGq~|g+EQ1W|*A`!W7S<`nIaMN|wy6Z8a(XH*BoO0%+_$>?bn{?2m^W2nsjIpps60UqTiGX1UynEJ?iy&R@eWzf^X~B>X22r#1B!)laVOVY@#AD2rpsB^ZS}v2+ta>bcrk<UMEsC$8?xbp70wf^&5E82BBAS!W#7AU>wnZq3p?u~(J3Pm(>4J7jlz!CLT}ozBx8#$dTy5!r^gg-}z7)XE1mPL6#?^#B?cKV(#WsI;E0Q=<xS>+FiBOdXS6YQ4NHDi2X@F2(Q*+dedQWrGl^QL1PvVM|E{MRiRapst^;y?BMq-czLot+X~pDcM0HOkg&*fPcj~Dd^`$Qoy9~E_f7`fH{%POf3j2yn#GgajU(@<$gYrI3Z&0_i$=xuBR{-hE=hHR_6o19gSC}xKaX8dDKXzqpw{+U;embK5n}q`9${xA(e2SFg;%$5|gctgoV_OS-`AD;9|3-$kF*Q;k@C*U5}x&L|Q&Ud^4Bjo|9cS1jhHERfeX0d}S&;_Ck83NBkIl#W^bTCdoS=Q0D<7k>lT=IrJSr1t6`j8hjRcAFZONQu8@p5j8syZlKpJQ$@`)VU1eCs`cbqw;YckQ7i~TlMlCpaw#5WT#ZqJW^cDksfX<5z@Qw*l=I#t5t8I#bL@4Sv)x=Fo!inPFeoY}NBNR^BkA)l{n*vGAYLQP>_tM35wSuLFb0{{?0HD7zoR+JMhoP-*jtf#c*P3?#0=yK+T<L{i%x2q>)z8h+X^WCDDB@&_B+w1M5glR>#<eXo_-jxx!9XTwP;?$5os5$EcO#XOIqx7#Ov(2PZ96LnSm10m1w=*2$QGMmyB5UHrp^^pdoB$7C14$LzLuE=d!^ehKZc~XYB+XHkx(%#yG;k3y;XfLy_)^;5^iSdI^=d9FSH&Eo50bPr1uctJey44}}R7;!<IxZ_HD*n&vS3$>{|z;0f1gmwLX%nfXj+DbDrcPgU*N$+@=@kD7tgS*YQ39l^=1Bj9E<GXcbgn`6>5uN_HTX+sU_@_3^{Zr83rm$mgIU_6+qjInd)4LpGR`Q*YC6gg?VjMKq;-f0;ndXghT4hw|*0?5<f8lS`&T=|S-GgLxK{RWclq1hNvWx<i<JV>Ibs@LdGAu(8FydAy|rZiEZL#OZzOp~jYs!*oDqi8rP5c-OvUXHAM6a~=uLc`M>u)X5jj-V!?mS!&0Y#3zLNL`ID&1+z${Y0>~f5r4n^uIEi=3)}4uB-yRUrVc06J}Z%6!omz_z?l3Y@Lv~oqYjhU^Gk4{Nc)A$Y^lO#;z)ht(Sel%8-Fp4raoU$Y0GhV1aB`6n(?jT%AE{W_etQ({w`SoM~Vh&N0U##xt=cic$(ma4o18p!k;{PC}^M(+Mo3Y}++8ZO*)7eZ^#kZlSf+9O6gCr~qUcreRWtd}cxZaa}l*g04Couvs;k|M{PGiJwbVw{fn3au7=jrX}!*UO8C-<^)lC>5wrp&e+OHj}me_938*!6yuDc$6G?vGZ?<_jzT^tb4N*YCkm{vmdeEH!Id-A@aK+oQP=xY9GIHU<Xf0dJ9_p}12-2VIH$o%^bc28TZH)|5Dm@8=1$WFE>2dw;~Fjgs=CY;@*QFHa}3Nw8E)gh|6qukIc!zS@(jsm`jt=#tLY0IOGjvZVE)cS<1(Oa;1=d)*{=bt&(Ab<vt3+KhC#El+;7hiyiXLoK+w8)1Wjtjk+5ZqID)crkdO&-c<|D=7b7qLOcl6kLBEF@!Ms^bsLs`VdrM{NtLFXKr}IK?0=dcnhJYAeQx=7kcHAElQA~?Rrr0R9(8wK;&$=8+lAgv__W2~1c}DFg^yFJFJ2E24w(epL_B;<z=3QE=FJ-b38c1O7n27jJe#(kg`1mGP(huOa)?kg0T6A^<a7B3~=Z;@0jlCLj^r*Ad>{_BzE0H=F*uhCrU?L1B4=auJUF!RG^cg@iK^pXU9?q0{Ay`BR_&(4;kEUTW1$X*1Tz1od;=qdyP!%<ZlNu%3yHBf(PBT}=WSh@e``6h?lp8H)(T*_ml$P!t_ytn&2rgMPh+@e#uwdoNehBB%w4N_<rQ&m)*zrgRZ?raNxgiRICoQXf?t7)XD&n>Y_cL(B@<Vg0t`#20cvO_!286p7pc>B(fe9``5=F+hpYlgvayw?H*#-Je{yIBG^La;4%ThE>KO74+mTd7aw-FR`=uy;fhbtBW?fmWX8nM5=MIO)^aQ+~&&{fS`ASL)b5I4*~a=H|9=0FSY>?|kgPdR$YU|e_quR-|{bmkMDvJt0slrPKm6tFHg)Be<kAp>rftHV!Hv|=*%m5L_$vT5X`5~ZOe>+9T*dHKtkfffw}9J)_+)c<)+s#EHjL`+~^tCQ$$HyU#=#8H2!PwHa^SWtp|)!&k={cl-fQtMu6;sZRTjTEBD2b#ps0pbK$C90p0GcgphsaP`uc0mo}bU4m25DWSW54H-t0UW0TV!jVsw?_EeeYUfPJzhBWBF>k^o^>Lf@%z`baMAuXdx9C@nttM9M_u7faxYeI!l&P4@BUpx`l&W!!V>)V2+BZtk-{1^2fpLHFkRt9U!!O?+D$~5bcQ$f+fB@^+xJ-YeRdj-KrmUfkB0^8Ky~ZMY1{TM3$Q8tc6ImVRL*$B4JS2tJ4c4xh7gwGeN|m&WyZ;$l$`(aOvY6rVR=bv{E^zUweNyM?I`t@xa1$S1tSKiGZ{a=7U3{sr_43uxvZE^K^<L?P6=gUuQO#1lL5qYfuQ+&-d_W>me)V%e3+WXB#xl;I@<EbKbh~t4e<DDgwfyf+{EFCR*K|K+|~_0*w8iVSqXk<m!VzInl)?%0cX)&7Og;SE|$ONkRR(IDPyrYl=`_rhScY&Im(q_8X#w%I`TT?_Bphi>BeBIO$r&_fh`Gar^mZg?U)7OhK4@$+h|2hMTfrG(P1SZk+hy+N;e+H9s4GHt!WnYjuX7dy(JAgbU&$u&OMW(3{cz=wvoRRHU;LUAk%`&JuykgAoyKHGMUMiM)7BWU)eTe0veP161YN*xYGLX;Qb_SD^0*_KENC*YVGTD1}{>|ZIdE4Ye>3rURtW9DV#k>@)IcXzoo~GuI?62@IOkv3E{YA+^c<eib;J2?cNok=0I5(C24s_ajqZ>z`o80-y7nc9b*KzG+Kt*x@;~LL$ktoY9cQUYPh8tk_+QTi8`hYwdEayJKtH8Jj9R&XOb^_U4)N9IQYj<x&ml;uwr!u8AUkNM^R{MXh;~ei{x9)T8Wn={GZFlj-g0RMHVHNq=VEZt@U5rNGxEm#S9#eN$+O=@#VJNqhp=qgIl89wC*@m$h=~jZzDh+2nIL+;ge&ChlvH+!z31!IRCTWM1l*mL%47nC$~gk0A4u=K8Oa}BN!7R$?uK(I$pKWwdO1oO&LCfl7l}VKiK&)f^`8h!Z(+1>w%sSXm#UbjaLd7*YTKONX>>W6Ct)dHfVtAC0*3NC2D4A69D&j?Q>!`bzknm(>+z0q=>;{&_bfHFUtV<*K(}{Os>_UV+28(4~(gV4)g-A5{75$+)yG;epq9Q<<|obQ7&rb0HE&~P)af|+vIzAOyiw{Jfs)s4}}7YM(3lxXdp<O)1llB4u)iI64NJL=zo>ERfuN<vUarr>BT}gj3>4QYe|z}I^#g9HM%UhJ76~;$za5;k1`JX{KQ9@pQ>|q3CXENi+?Mb<`)(^|M6j1<!)fBg1Q~K%BfwfN!bG4=nxUo2{i=x(1%9O$5{Jh)(tD}sV`UPn%bmz<a$P{dOyiJMTne~fJ!KX0;`!MRhQWHkeZnrI?mTp?pFs!ZigC$g*mO|4h4XHWbp#uj6f>Ug2C9omk&~kz&&&L9;^P+10x^UeS8s5iGN2v8VNpk?b?5<F<cQ~m9dFOr92YHa;}g9Ylh+CXQWuR6r%dw`(nHdNct3O#>1Ff{gb-Tpc;7ROe!8k8M1(8bc#UByR2<C=}y-9{Rv7=2Dw=5<ZT2xag9eypw>|5!0Ye|ycY0Qd<F&$QZSP)x-h<svmfItsPJBYcl-VS-uL~k6FzbEa1&K^wx`yynW#*JNGW9!Ig&zJ7s34|$IJ1eQ+TRs1Wg2F1i72G)X|*%wZjlWw1B-_gcPttM5GJ`&qjNsKXBnQlbE3d4Lie7ph06kAg|A-1!7=^abN`IqSL~ouE7avGt1^jEe?RM8Din|JIl*c?^0%^ha3Bi+SEqm9g%ZH{tiQ|#P*OtP!%GIm?;cJMjow|8mabr-OwV1X^MrIVbNG~A7?$fc@*F6XU+6~WoPPT0DSH|t^fLUo9k~M_tE#4Z(zcG&5gI`{Brpzy@XPCW)9qamM)(&*V)az1O*+2dCl3s!#I1_ISdJmc<p8U*EPlddi}t|4lrm0Gc?F_W##&O&H3jT@64ZSY`)2we9l?&PHC!yA%BxwlSa3R5Cc56&YP=q&fqTd1@Qm}46FnU%z?R!Y+Ed*`kmRQr_p?9{`<7u)Z8RBZEu#xG9+b4%G_{oRH$ED&%-{VqH9l?ix2r{wc9r2ws!n~v)*cX49s;Hf`_a{?p{@AkXiHe$Q~W1<J)&{6msv86`SQY$FWO`2(+0NO)BCh$Mh<_Y$ePiK}#GhX<;Txq2}D}k`zwTCD)7hm2yu@-3o2x@v>Xd#f`G!L|idD15T9KCXi>PyB*l$H*E2?d})myS6MC8W#!p*YL94FT=B+NU$iYR-(IoauJ(DI&iKBH6bhImfPlye6Cof6d=%ip*=RaGL{fwlpj)br%`vNXdh00db=-`H#oI=sC<Haw-p{>Y1`Zvl5CrBIVEpMU=Dy>;=f3+5?`EWl|NCh4mB?EnXNktCH>P*VoTpc<ZTrm<wJdtFLQ^Lknc;>RlAa+6$q-xNF~&fK42nH~9e*vXL}oG*rr2@eZ#l2K)w<dIkQVrE9*Ndw!0;U$D}iBj1D!edu;p6ZXa&iGn3-o;=3U0ST3fKX#`ZN{M)Z5Vug~JVrsdUYo7;f|Sk3sc64kTXe&=51{JWihzE7>aY_!7tJ0Z4QzM~cT<2*I%vu1`f%kgKg_3Q^CVr(!25!SmWU|4%<Rt)l5$=btsr*5U1YyRP*l_gUx*rq8gwNu`m*OF-#yql4r6tlB<r8({}5EQr&UOAAV-?7K7zVoho_n)MKGGMMO7_T<wN-y=7vDQ929dKs*`gXkc{vWoUsrGZqL-I@|Wb$l~A`YT4AVh<mw0eT0DAd6`<f4ve_7;&RQ4~c{ER}X?qiVcSA~6=MGlnEkhnFeHN2)9XXk~CFyPGJ*=_t@YU>H*R7^*Vebv4ry31vFXIp1=Zo>bxq?3mPpsb&4_u=(%+ga{)Kh6*2}P&9D{aw5}Fg2TJ!gd&j0{IDBzm@zT^Jgd7jFXxwjpJ%C{SdL>jS(u`yCJAb}NTNisgH*~Z-XG8u_r_YJ2pFkK*=>tRp83KB63Qok_Z-^R93LQxFoBZeN&g43mg==N&Xe%^KtT>Kuo9)(noGHcS!%s)DOnhe(#D>9d5aq3Y(@;4&2m#R1EPmawN)G%S85q^XyAPe2aYK2dP)o5>kw0&t@bRY*Ir1R&iJX#^!v=$`&=*f=*rvNuKTF&tSCb-?(}<n$L*Z;*-Jb7l*`!zci?Ql(_L6|m@8@lQd@cUqxbRa%-j4QXKCI_aK2@_wHMRcQSV;PTl;qBuVM~|W9`MBjZ!mDJG7*`n#0}(zrb2_;DOJMc0NliAN@@8Z#Ejv_ql$?(F51FmtJc->fxU+r}gc<mZ#reNY8n0xmxS#Rf{<{eXFyr>lfEnU7mHZv^l@CnL2St_e$;1WOT-4f8($IrEV!kZIEhbyLQ6_avcqOiZT5Ti<hSyxqX`Y)SkubG#j1q$N6_LneX_lXZ_3iB3it;nS0;*^se>_g)1d3p(Q@GT{1V=$4Pe|>F~_;ye`ve{x=`z{suW=KnN#=m$(UyZ#bT(Y4!+5b0TBW*sb21dMl>b?%${|QJ{9)2!o|G2WGhtbB}wLX`m1Y8lfog$WsC(Tb+~`h8d0FXWOOu(WZvYxmk!ru6mJP+9hm{MqaWT6`x+wEm*k8kPJs6EQdTF{ouT_^s-%M)zt11BpSibId5}n`j-?wFP9BW)4M6KU9`)8H$OJ&``nl&m-<mR(LSVOyg^s_6rlzhH9Q}_%S0@P-?JVXI3l~w8^_j8a}Tq?z0klBCeTpizMX%$R!7_%7B8zvPDfs*Wl2}=&2C$j8<&pDP)e}yLdT=c>$$V#KepCtQDZOD|JU<0?y}Ik)Kjg0{y3cKJeuY{>f`rhZNuLkVc*>n4Kb4)rp#KgCn>Y+6GdB4=7`*z)GYpKDQLZ*OcvRaGEeB!cX5*`PWzBfX~(fk9dV?AMstMKY1+^(zggcH)2DK1?2qP&D~)qb#m0HSeL3<nzgo`MXfiJuTTq$Yai1;OUTxls>0Dh-e!ASTGwXlX$BqVSnTZ-Z?k9h)16~JRCKrmd%_2{*O==i2lW~W)xtiZt4T#j9yZop2$d$VH(d_j%Qv3$@(m26JWl0JF4;JECVj-vE=L3p_J`}<>qyY6;jj_gFyBCp8I+n6jJDMOXNu^TMM{rj<BJDkTWh0sURol_GtEbn#rMb(uQp@?{6$_S)Bp+;!MmqSA!wPhixqw2V)1%&H1#LZG2;R*$E+h$h(oQ7k)KSkbeeW*Yh=)env{dufcyHWxCMl@L#OKFH=*M#n`f-waG)_s<kq-SG-6a8#0Yn5lY{%$~)|jH0Wkw7VG%#WV85!vu1U;Crfd&s?C2*j?LI4H?g&;;oF#uw$>=6_u9ZRQ^f`XnvrX02dVpbTZ;-gk8!CHN47tK*#;`Aorm_YH7>2J=7ObFI#s_p(L5#elHghR4fq%3obn9jLDDHbJ|BFRu-0;iK>ufnC>iQ;S);?_K%%?T7F2b9>G#R~L)`Y4QiO*=|v`E|ba`@UxHUVA;yYiFy@`73Dj$ey$I|Ndz#Ak)}kkN>JU6VKTvvrVJQS|@EX$DYP}&TBe2-er%K(fr$y`3JX^E+$;Q)7njSlFU*+pY^ks_Qd&aOipu*y}OZ8DO03WN<c`G=p|m?tIx75v#av*yusC8`O3CXy1kznm#L@Gcp9wfoHC~+nMgJ|%7}SLzE5C@b}*%m#tHrG&jz94IF<nEpgJ84!<GbvLbQa1LY1V>7<zfqJ`=yiSkSVnS4#qg(oEopBDGXB=W;Y%?(jIT>2T+vUBCT})#%M;g9>-%)SdFpcPrV4%$O@Pu2DA%HNA~;;^C7_r6|dC;X(!tV_7V%&NgRfy5&X&tj5_6tEKI|T`o(-EF}fp08kRqL(w>nmdTxf8OIAMNcl`E?hnaDAIubs)oS^(W|n3C@)c}?#+^EmURk!{mhMvN{?b&h?Xi?|pU7bd&}NcGp$Uf^Ea0f2%78!u7u1t&7NCuh9ToLh>Zouf3tcF%l$k^k+o`=lCofBn$IDU_MU4|oMP*Z3&QvM%Nph2q+vF>I6t^f&59t}XRUfa@$vr4{6lSr~EXPgaTCMuN-5w5QR(jc9Q|&_XY=;{DmLt>%J$z*)Pz8=yAkv6eC>kdkgW23z8uv&^G_({EG@}F(GH78&4;{SF;fEqJFd}n;RYC%h`_<}<)0@__JzmSwMZk~RC|9XG<s**Jgqhn<8?;%dQX}>uZIly~lNq8OOTtlmsygAQ0#7H9X`4vLHi-$OByLH3X0|n&Fqy!LwRhPf3UFQ&!|MKcQYfDt4hn+!M0twJR&fm#+9{3-IRYR$&H`RrWrHdoN-|fn>_npDSfZRbiM_tPSFXKY{MB8O$sm{jb08`OIEGg-9xUA)TW6fVis{CT+Q>8KylA8)r~KrpG8MXsliH}f=xxcBZVtzz-c6F?ZUrnG-~00`9fh{?x4-m~wk|U@l+RJB4Rtn%vSPcWmM6Kb*zm@EbgsBO-7K|QNZT-PMPA*DxS@D<Z}Le`ZOlt;vtBy8>Am6YX=nL1QVCo><z;sFGC!Kad|$7|!D-l3VX8D`r+ii=s54(aXP4>9rgiJf_5H(8pb1b%RbrVFYsc1<3W>Y*+N8x31k3|VE%rQ&JA6BodpS&7w&U~lGJpRu#-uLm`+h&%Wo{#F*^(e>TuN(V(X5+FKW9w6f3Cjw-OQyhiImbw$5WU&Q=4U$8z~^(NO=^DvG)7f?MmG#FE4Yo)+_tFoVJ&4T7&a%e9op2kDObrwMWk6v1-rLINAE2W}le09M_KP^4A)GMlBHX=*6{n$giz`tyd9SKie=uXvL!%r(7>w^!az$+V3K6nY+mz?{YbdZZaZHT4sk@AVrA*8j8XMM`j(i(-!~R5?ihWv)9uV-=V}siSmr~{X9#X6SKb8Pg^e5@#PkGEeW>akXZVz^X2AyOI1J_!r5pPCNNHj<^%$o+D>cjB(J;6k!aUHas9smmV*<aD$=QHTc%31fdeOiWG5h<jS8_Ui^XC+{>)-^_OZSnQs&pX=vg>2nf2YHqREA&n7TJvlL@7bqh<bQyw7XBrHpSVR5PAe$~V|sg~ICR8-(c#5KyFyxsxt!@654d8Qt5ZdGtM4VK{V3B?mR_Q_D?q7#<WV#CYT(jr{cVElUxHNFbNv1!|nkasZAE42l38m=hF7HUOmqWS9XoQUP5_Xs|$|PG^=fkOl3OLeXnpui9?VJ!7LfHP9zx?I#jt939bSq47DQAZ4a$(Sl`ip@SAI)P~GoWRBV{mzF65Q`?`>Rk&CVz$A?tr7>uvXYY_=7V4TV5KQD{H)?XFXCBmq?(KS|+~;1&^((#Vp|yUs!#{n+inelPbI)?rf6PQVL1~vuw~dy-w;GG9QL%NWn(KtBP(fGP3Uk*u!KYIP<G~mWYT2eeT6wAAqQ+J&28I^4gGQ8R8TDjW-6D}{R95e+_G&TCnqrUB{^GU<iIYvcXl1r8O*hoWwC-iN%h0uJzRa38c8SFj(Q%qcosOrdYlkbO6<G32b;{g=R38;kXPcUnY_&cnirU^7EnQS2>JiJmL9LOC9}-A*q+k#W5XEc+(LH;UHUu*@4D%9RFIM7W=J#<RQ7ma-#1LETK($2=sZ?Kx`fb{-fW-_I1QooPA`ir!0Sb&Ul!3X75HipQJc;(JBqN7XDMr~r8t0r<<7%mKB&CSOHM&GD7YWAkDrtzAlDJDEsT6C;A&Oh&yOtp*HA<0biagcf(V$LD&oGh<I~|dTl5{YbXm8O|B6msx0*!=7sFFxyv4?Xe?-GRF><h`@keO*R&CPfk{GM7NNC<&ca(!COk-*Wmy5tqOMUi{#Rr@sCr(3if*8IlXjL?~O%tRk;`Pb<o9fhx^Cig4t^azLj<>I~fFVI6Ek_3(voF9uTG|r4XVXk{!_%}o%&2>VKxbFV&$eHev5d=P7*nnEMZw^SNWJKQ%R3Z6Ut4VMHg6fA+{^IcO5LPNM%_a%SXi$XUj{mM^JnFZxUDaHCJ2YDJ886=tkDz$nu!0RPM!1277+4751kbg?Om0qRC4ll_=A@U=$IJ9?hcTm#73eZw>yWzI{VvrD`p`xYNzPK3Drfb$DVrYukmLNAWoQAX_F`_1&9i#jHWOU^(L<hFjT*)pJ$rRGYgDnKwpCPK-KF72_2qI}O2clRd(M?(78dxer#RQ5hLjVA(LC$7vp-WJQV0IG+gl%{+;eYwoX2%3jWL`j29YDve8)OQ5E@|4xp=i?i$9yI4bIZcMFmG>8aR+$TeanU{!b7L9j0S_PheQ3@-*5z4|1JRnS01RTC#`qko9saQ?=X5w6RRucGu)_Q{z5Hp6%nhx7qC@ldnv^$33;}@658d?y=FH^{||8>TSg;r{?a4mOoG1Rq3tLU#F7@Sw{vD7)rzIKB2s0--7>UA(`VY+j^~QoPA(I$FV0TA6GWQ6Bn|gsB||<E}H=$fB=&~02mq&NJR3GOd^u?;RiHB3lT`r!=wl$l8I;z!Z6Yx!wdogBQOFmzyJWZI|`V0DW+^HFgbCjHH%b$u8YVeUwVuO4_IBErrQQ2AhY{JCB+}iDvOYW7*lc@nTQr6ZWi+JnJFQloGtnhA(IF3`Og;zeG^G$e1LA>Az{i=iWceSRqY`_%5dS_&^1~gvbd>W9j{Rm3RF_eUMWeHD$7tDnXoH*C`s#6=NyYrNRmdm@Z1*_eMYIrqipUCoqMGCi9_Bg)c8o_(pAzVsi#XP<5(vLfx{L^Uu1$6>3BGwwHxKaG+QC*J<uop`3q>Ni|0wbK;0!(<z7TD1uIorw8dG<)+!`iGfw>&W)%3s6hfTn1J0KV0rf2YU4SQWrNRx`M~$en)3C&;f%puFr4b5@5YyBX{|%)nt{O=ZxNLEfkx;Ug9eJB5aP(>Oi<-=IG~D9aYz1SHwT2^09TFps<c2)J;WThB?J}GQOdI_k-w#Md=LH~4Cnq{X8k&5%@5E`w^yVbsqjt-)yWoGPIJm6Y<j2i!`F<h{voP|^0NbM|+D@J*d1we2dXm@6U_?$R2a^9I;NlRb!+*h&hY;E|20_!7ua$V~WZ4G@8e586hqgq6VQi3v){<35@Q_AS3N5ZN<)uXTqae#SQiRSAwX7*bq@_GW8VVo_85CytccgH^K306q%=h?pw5X2AC||q08wd&(y^V;E|F8W;q2Y{rwk_(Lf>IrOz>nOpU{E%NXG3)y+bV!n#~hr9$PGeb0J8ou#$v=bSpiP>-DGc&ML-NCVx&5sx1g@gSHn<g0pQOs!c*`9iaE!(qUFNIM{Y>XFB7%HEn_?<8LbU;ebW`wT8|=5Dc&f<`&yg%^FbL7ii94=dE}`{h-}4!DIou*pcR|K_}R~MC+}Rq(`d2JXfNYK-ENld3RnW%H3Q#s$trLa!URFC|5@hR73_0xu|1pO;_!B=_1Wq%QJ2BDZ4K%3AuyzvVX1_T^T{iU4HxM_dl0uaEtm%|pzSHLhAnvO@%{2V<>kkl*3q1LcI6ipkp4ez{zs_SEsF9IZUue~I6Qj8phtW5*C?II%S@KG|0&jM;c|bVL<dxX5|F<iFgrkK;`jGBh_^_o3t_g-9_6n+3HLl!Erlt(5uu$}^nHBW(o-4oRD-XjPqJP#<X{s_Vt2T?NZ&J7GnB^|FyU?8qj#PfWptA_rin7D)?5{EL(~3m^eZg}`9C60*a2xxuOj^^(Hpx<CIzwCQ2@gO8Ml<n->g4e>|xg%_^I=2LHtRxMID$xB>p#ZPyf0~On0_x?(b$vP<Hhfr~<W0y-SGuF-+wRI+6yf5dztG-Et(WosP((6`L8Do8;qWi!_oB9I_pVE(eDc6ON3G3LEUoHd16~18gp|yKcYmMxw>6oH7_fI8tS|p?$KoP<(3bIJ_^mh{N<*CiSb66;aF!cpJbLK}U*O4!1~RnS#FpfwKG`qtM2K@i6^M))fi2oV8lpo6UoYkgg?;&>p$Wi-ZOiro@!^_bDht-Ym2-<Xp8ZLp~<!LJ@mRDy(pZ>~uHpVHLUn;k?ZtEi#7D>!1y@K8i2HoKM;;v)!25AXCZASk?D!->oWJ!*$r!&LpkDz=4i<^u)=o3+2vjeLKC1qiA%aOaUH4vKpf*-Tq+mrRbq9EP@jcX6)!zzG4aN^ha6V_&_4R>q3%lYcE2x^qG=^=6pXCz1>a;gACvk7F9(dE*6wP&Y9zA|Eu*6Javo)?Q5v^UnGv^hjSkM+%=uS3c`HEtW9Ht@@ig>odqN`??>f4s;jQZclG1#(}!{q5ov|uRgY&;b9gBefx8`b0!=z-dM#I^@j?^fHQBUHc&3rNVu`eJMT$HiY8JfD@HnFNXr!^8OW2Uf)>KrtSY#T)HJ(=EGY3YVIW1G9ns7H;2m`;)6MW17cZr&N^e?jEk4x4rrROUu**4D!lFA4;EEk+t(nvSr#Sl%UtrLlh;RblqF(s6bL%Zv1#cT=q0TAK#!s9+Wsv>57a1{)EdVX%dGS4p@&L(y4{<M;@5D99Z(#EQRP0ovYiyW_ediQf^zp>H9GJSQ!d#-d5*V;?oON?6$V~kfwHxfcN(k>13hXF9}4FmZTQAg4u9qq3|cYK{s+4%?HW?*;!;CMA9;bn_yyG5N%g)|^$n<6b)dR+&W0cc8}c`U~$Sb`WKM6e|(`l;8F)AS3{YdB-aD@y}grmtPB>gB%wpUs2MlZ(_7)>r0QoTFhHT>9@e33;yhdGTI>0LEhG?Z?Ym9I(mB+luOEPY8y1@!9Rf0e71-hE43mW}42K#@=P{6TLE|ILR=-w*w1KMh&bQs1;+S9e0Xpp1R{By|-Fp<nFNYgMLiT;of12Tp4k{scc4LT*<QS#M>yAh^3rp4Vb)w)(8EHc!G_gQthKT6$6yvp|Duz&F`-ij9swa`w8|A{k4kQnomh+d|^P~u>5U<#iiDj3WF${d+Tz6)}VTATag;pHZ^~FZl7fjK<vLK99RWSaLW}SfTPz&U**<VpAY!X`nnLOGnj{~TFkvomheKZ!|H)rxTh3U`~+ZvE%!Wtx$)mfh_DJg^T9Cb&VhAzaciS3z)n!+Acp$iOT~wl(i5?^avwJ7V)~1DBVjKt*wiQ$M(h{z{**Ree+PbgynLE`D<3>}0ZixU?E))!f#+})@S;#4jKYh;^c%AT3}%>40D1Oc3YrcGL={=Z-#}>z*S|7xPk5T$w_I|DmXO~F9HPO(0W3}))aWq+`}5-1+d^if<awJi12;U4?2~24{U=(hmF_<3q+f5wnl!`^%8AeUXw<NjfGj&$zoz7oD{7ljm~kg>EDv5CZT%rFK)^p$9+=N@r}9sUkp4|-zt~smxGx-FNXQrBVk^h#EfNPq$qWpQ8}l27NB^=S1%WiYD*q3SA};g)!NnZffLciK{$W%x98Uz&hd?%GA2n3wTIV!^v%Mvf%w#P7sYy`HJjuBf-5<mP$o-4>MH@tZ)ft9dDAQoBjx;}*4A_AGBs<mY=q%m+Vp8@;G4v5huVgNYv5V-=>5C$S!PEkgr|_M)FM5EiS0#%3I5J{ADZT5}f-(ne3YSMstv{Zm%;E!TEH8IgP!yW2?2dKF&&X;8L(ISnaCGhV4hkeTaK?Jv^t{s#6Y`c8RE;VgdxpfA)&uKdY$~oG=?dtHp5g(#1dwZf1=+&WA)T|^=!v1#@9Ek~tG}*;U}<U;bj>5cT_nu>JR%ZGAzOIu>z`>gUq@&1bk|zI=W%`0P4Wp0K_TAJ=`w@=)H3E#sTs*bAY&LdtQg@U4imXi6c!$2+>?VT=EU#&zRt9xXauL9v59edc@D-Z*u5SRm%uZDg9b#m0mpfFzq7@7cAhk01VUTSFDc^1dsK+dGtu{x-%6JEeP8AibU2-4w+qeDjP|9*X-s7p&}Q`g7=_zsJH*yQwC%Jt8FZ*>NS$a=holq;p>hr|$L%5~4MF49=ZJgK)yBjJ(5lN-q&JcoP4yl?0Je%6aIC6Yme@cFwjba1Q%z^UAlnX358fE{Fs0I=l-LLuCAVFZFJY3vsn$V#C)|5uLx3<0G<K-=0Y!{c#^)GdmDAtM5IA07G`l)N-`uKHAb93;%Qt~pX(SgJk0O%KtO&XyZ*8D{tgfRPFcvDVDm~rOpw*iK(1HQzhah5_Ayjln;j}EVDg5S~(8vxqVYC;-<jU<Oy|)af)ubm5L4@l?CLjCY?m}pZ64ufomp0xw`&!ew;t|rsLUm}LVF;wIO8$Y(Fkf`jA4`aZzKsrRhzyaHkDB^2j*|>$hrd)6d|~uB6k=QTd@oHvB7bY<FBKo)uq;x}v-6NX3OA+UX7!?D?7nq&AhR*2vzl^X83*Gl2$Vj)e*n%P8=u<^u@){sF5;Hbr?ZWZ<G)#V-a9aJB+J{qY;PO*u+?-kp4+I|02#`tvt}ypfUM399HX@IWJ$vv-!q~pmcC(#UJ^=)eC<bqjFRH9g96?SHEeU#ObG-uA8a?2h}^@<j%rK^5<E%Wt(S>KvzxK7v)T{13TQwp`Tz~9lrn0HY;*|D{G)ptk`B_kcf{QD$;B%?z~LU6zmKt&M1SgyhC1`mvIRA#Wo)K_5|2ed|6?~yVmXLn18?9b#cls|cV{c?BSxk)$9jR144bR#%xKy6CzV`TK0Fn|EJ6*B@UN*OXz{O~UPu~R18zKiqOL3{4a4F0AK%gtxi1O829al+W7`&>ndcUO!-7c+em@C_9{S?}NO?sL1!Lmj(c-oEa;FAkgf^E3owpPpAI{Npn{D?aFy)QPR!5FyoS)iLBZaLJF$6O1Fg&fmil-%PfvhFj&m_*8u=DV=s3^umSuJ|p>sH`*y7}LDMZ@T~RPF7Zm|j;=C%KO1M_GZGUQv)6btih=dcQX*9J=4*3MuqPxFOwFb8r6xepNQRt?NWt&3A_W%^MaSV<I@sj-_SLCV-7S=~H~vTiw;a;M^SFy~xbo!}fXamFNBI`DF*+?pVAp6CFn_Blwn)%z1EUP6ae{)KA#boA0)DB%wvm0^Qo1^tpg>2BqiPOC7<w5ZxtOyEoVlQeKJ9tXS43WJ+4m^0wngFEQkjuF~Vl#Dm{ogwqLv=24OcA2mreLx+_DTjEmHU6u4Ey%#GDwM}HI?koplv3WYdxohhic7qBjYor=9#r;f8PI<57)hs{NkuDA$(7KGE5S??k2PRz5;lM#>9vQ?hmW@P<9Kb%UAFaDKDrT1cUR^i<*c?Ar=c00@_;(|54{7YOC$gi`8<&bFEn<l)lHVPygI#_}SGU7*exz%h(uYjxy-v^~$%xvv_AnQ96y`wyE;S8O!%x2+Xt%Bsw*XxT<TRkN3k0LKq}}HJHgUznpp&{HQj*)1o7%KGFH)M4M6B%g98SB1sNlfW)94E2fNQJaH%T`^L3MVYr@*mF=K3eUV@EP>NC^>ha1+gjJZA<-X~h_pd&Lwp*hh16a_TN-3r#GCX#W^Cm;gudHo9h;!_M()!?|XkZZn2$_H*6$z9-tB;j^m_@{O$JkWlXDL#d=Ew0y^p9SVhK7Jj544Z0E>V6>973|I*QrGhIznn5u&Rw9f|d+`1<j26<8jCoB`+@;5sZG~zwuHc7ZE<V_r%yCKRCQYP$r{(Fc;ULH=yL=45!5&}9SyBT`Bm%=yTX6nhawS~IGWdi1#fr(@E~4P<#>7J${o?xjJWjh-^li0JTK<3Sjp}lz?N9xoOroh?a4C^O*h?c*XIs*h!b%Fm9J59i8o$T>NT18X$hSz>iL8J&ssk$k*|2q2j)}Set<;_h35(<%2>^~PD#W#r<gEw?XcMHEsxI{S!KB)2<T8<RR00QiqnVucBp~#tYnXw#oeF{2WU75rPokBIcRUGiu$R0Bfk0A{T`+;Lda=EsaM*_`!o#YWQmhjMQVA^>DzNl-#~tCEWct~mbse~xqAk2A2@t*FvOkSM4qR&o#&31O-ri=u!!4?!2w&><6Tf8mFUGii4Ic%JWq6ns7|vph3ceyCL6C$>dE9{uN_3+QHL(dK{#TxMwW?A%pD(qTB5}SrXD+tv9f(SUWG#^!Y7CE7(toe+9%G9(;CO=`ZZ8wa#FaHq<CWX3hdv%gSzT5JFx&bQ?cmYD{Fd&2ovk|b`46x{yOi$9r1m6Db<gyIUXob-=YIB=AU_UI%8I3=MNp15MiO7dwH5$5RDrv?_K^RSdNPjvM07%f#{}y-`?7qU2KgCV4HMi)@A>N7tGp)cz*)j>WXjQYyZcB8k7^f_A_HfGRm(`V#pNs6T{wMh0v8eX=;Ka!5G*|x(O4tl{-PZZa(YsQ>=Gq?lp968Xf}JdRZZdC^j=oP$cV1L5?Dj9i!)^_M(dR}`Y$5|T0dh(qD4`DhyomnM&G7Czy&LM`P+-E4B-@{k`ywkN@beY)|_ghGi3NiO1Thj6TqkZ7H#s&%dhAdOEvgsWNz(#gzb*nQi<_=XC<H<e%-DFS}qV}c9+cn?gpkz_$`oU!SNGGUqgD9gFdbL*&^8gcYBDEZ1v%H3Y+lg*CTWYiPI85Y=6e$)40BUg$>-3mKgoaehFdR_q!3IQM8wgbu<0ZHp<D`A!IJ3xUUaY=Ou^o!^*4Ps8{R&qsl#+<IMrfa7%n@A5)_)yH*S>?CdZ4n3>y2WX(R&k}d$Hpy;Ujb<i<{ixOCP!m^-K$NN9{0m`4gRp{erZ{|TkLoFvs6Ojt;I5LTC&qCCS>7W#e3;}HwvtSD;_er&P19nLu)hE;ypVVe+%hG&~u*&oMxtm@bz{tiz?a7sYQX@a}P^@w+KjiT+FlSa3J(4|bN#ihLLf>;|r#axf=&QpX;J#K8$+t&P(%~6EU(JOP&grB_v*~zaKHKJJB&2=u?}iY*&;1sb=ZKR2Fw3XtGgiqrI_@7Rrs`x9C?iq?m#}hiwYhQKpaMsO(w92jk*PP%;$I@hK<kN+k3faS7gObJooSfd{FWLmXX;lz^E@blD?4^EXggl#vebLoFVKDNHsKNJ*uEie!a5Ca&9pIPX6j#gJ+#rpo{qAgd2F|z9S+8AC`(AT@LiT`@9%{BYrdeFoRRqDYj_mrZk<d+TI0bEQkbd>tnTSmr}f2&t>6UwKnaLbq#$;rvbt%L8uLaZOOU8Td8)Y}h>iE_^7OXCY8^~#O8STT(IPYM+XVSv)5*n1ZAWPj`NlscH}xSAoES7=R4Ojy+J*TOkPF9xeyqHk+wa%ChgX=O!Ysg#Z&FJSrW$ax%<44uaDpj~%uhPuEH=yJv1bam;#<5}H*>spD+X^9>shqZ8OnU5zGh8X-f??!H=~>aRce!K=_D9ZcmHrxIbpnNZW~RLKQf1e#7oD-M`N<!%@k7z%nf{gXKG=ClEX*(rRLx1N13eYkKeM2){H+-zgFbbG%jbtH)8o#01Rn`GYVHHdUzE*Kc)3F@F;>ZM>XCQEUT*35(K8wih8lNS|1?Iu)eu$%sOQ0rm3Js>)mO4ikS51HQy@*^oc#_XX*1whWhFA?YzN)Cdnj}N&)%|SKeaOUYl8j;LH73Ytb1GrLdVWOV^HAs`j=eiBw$<E=zMB59*XH5^3*?@(f(TMf3QYdfoc?^zA{??dC)D@l?B#<*0I_q%GX_{{m-~f22f*zu6MMwk40yI7Kf6tUXpe0Ve|tfi=JGQ$2@1`Mu=1Ow;j;dX&<<MzI3?hG5;gwtIcAwB<`IA9NG$O#1EfPKN8^lBe63RJxck`IEeVP1upyLR@N;w68~y894Z5dqZo|`CK2q-DDsxE4>C^@>pP5Zm+$jrFd!|kvk4;=Km29*NcM2o{7xqDIr%?Z!4{Lx(M66XtQU}0{o=Nq6{Ut?>c5x{VcBGt6Uyd<n$7{gi~ho68W$P0p)|%!$St%Yt)>1yVC#c{HfO$F#a{7nhgJ%y+=YN0t^}BTX>owEYXMjD*%%*e-#7{6pFTob{J*jM~U&|?t=HRB<OdB0XZ2Cq~iU9|1|csCLoUV#dS!bg{zw<<p|=kMlSpPLsp3fOpy@qLKJs7CSfIn6V1P9L;wRTgDf}24puDX4%cxV@r1<cgPkC`Q#*m%b%Oj<9whAB#_Fz=^ad+Efxx)aFj0wjh7%FK6SOl0pCY3G^ttYV(c!&t^wtsI>wIT)Qu1CMw9s~<8!6F;u<(NY_$u2Y4hkeBSSvP4C^J{N$MZ40dGDUzKoDWnq^F0L#t;gvOj}T7Oz}?NNqaXk>DO`p4=u4;_uNqWRU|<f03sulznKr}f^e=xO7-NN8Q}R&$5^(nkZ%aq4(IswL>CVT8huwsA7Sm=8)##D1R^9dc~;tbigz=9woYk>lQ^xXW{1$p9|{ygac2jCT(g$pe&5jdod8l}uxk6p0(E${h8$`<EOn$u=7=23;gU$T;7N@C#NUPg#if!E!}N*mH3*pQlV#}gNBWF~u(80EvIHRL=sowjC#$S+ZV}QpF|?jIlgX##QKci~Vt1@30&W%X>%P!dfD;paw&C-9k*26SWA;Rxe~5UC;rybhw#=Nam1xMOh>Kt^JU+uz#*^gtpS%F7(e*Ad0S`Vgc+@PII*VY6j2nP!?$VD58VtvVSA$N*F0@@;kWcJxv??9(2`RR(r0fEt%o6m+IHieXF-(~c7{(mi+mopRe>0cl&}ZF9N4tZOhh;LF5&eni3zl;}l8MPnOvV5LSWm-nINl1+gBsNc2v!jY2&sCh0A0F%P_)Wxi=GtV!860_K<Vbx?#@l{Z>@oC?RcjjhS*iX7yx>d<obNcwflhWJkmzCeuNS>D+Rj7!l!b)^TW<-5#HdQk}-ecG9IWi_z?r%5oTj;5`fqiXMcSTXk>0y$aaDfYxc0t4=>VNJeOt=mIT9&;RGlojmbOX?~;TJwI7AfM@pWSf<wH>V0H!l{mW>$RIqb`uXYs8#4|(R4m0e=s=+c0;-b6%BeOP~oGl=~D*o(Ik7qDrG=_Sj%pQ98sP*8{8!2USX?YaG2+!Z|P|!-==N#P*U8pmGI#Sg;mJBr4TA7sNE!KQoqg?1P^etR2?PQ9$k0xGs+lq`9O$9jxYMJVuVzEi@2gj&nvZD1B2wgr1D`MqV%9F*UQ<1dN)tlHn>{NVSxVG9m)(#a!ffl9XJf!nd-0}h?Cc?7!DJmuKQP%dw-n2ohvSUuP2&$HGPUBxcZ$!aIV2IW-Sd*rZi`z+>EuX#BK?!0_JrpG@DFuf~Krnq8Do+xGWJLdTy+f#;C}4R<ucTBRu;R#fNe;9+$982rU{Z2s-L125@1+NCxvTKWl)cdvnZd?}wLU$I%G>%|#M4O!Qc`5n?^d=<C0%MQP|-_y%9L<*j23-3^!TZvYxTAuWC3!yB1Lv0*)`1BSA7PuzB1zLrs@7X*;+YioCziT#`tRL>?2Ib^+@mdS3y?wAA3l3EC;ZtZ<z~ccQL>rPZ>wW=U;T6I>2HSD@ZZ-Mc{i7hCi2;H1!)lzc@z<z`JH9+pa;3wqzSb>`A+H66v-%F`v=0p7K~Yn^C5p>(JEn^V!98;iTXh?FKHnhQV@&ibWUjUMh+J62B;Ln+}_AaN|AJ352VQrsPszkup<~s2pMf9TCpk2M-%&fD)!V=bM1N<j5L0sjwD6jp}R&A0<FF|CMo&9=#{5GTQFxYj1PUP}cnRTsPq2XIRZ1ptcfwJn05Y&B{VzRf<3+a^z+n);yu3%Te-?4MBG)s(SsLH!#!@myC26#(`hRAY;-!P}+ILENByEy2)tX%1U~fkdM6=BE~7lTArZHE<-Z2K2U)jUpL*4OqY%&8eT#7!cYm&=@Sh569w=@v5ry9FaR8}?b2r;R4!X7AO(&*rM^HR=GuR%B$$I6hBTv)f*Q4K`>zdv(>J9YzBBCzGJSVb46<9D+wrtF&j+2>P!JMseKvl~rci)o-4PuP0z!(j%Ec*vse2}7hB7f{KZ{ijW)G!#>7+dB7e0wins2+3^9o$5l7{ivcV#Sm-K=XRu==?^uln!R+{#lp4!@AP-c{!_bAPjv>aW2d5^l{$R=qJmRYNt&gWd6Jh9(>8PMCKjriBHCt$$y!7F-2}R*-Wk*AsOcw;HwMyK&cfaUVi8awlR50a8wzg8Skc6v3eXX6WOBfCS4S$fZxggzTB=>8uunZCrx~xoPmZ#2_^M3zQ@v56_-gY+!Y~6zwZr>fW+U<N<eqs;j*K?@FSFf1xFFh*8+>9(%&*JP(A)zJt@~DV;)-DF`S!BVV~c|87syEmfh3fQgs9IdEZ6LbtEXFyXfxuppYDFsx%!DW&qLlhmqrOA-k5h|i9^z<ej36JnQyxVm0pZwR;rWbX7u2E8fvj)b-+={r}2D)u}3`{#t13U%Vf)VoS8xMOsey$@vLaN{a_VcnZMPSLy34A!T?gHQ2<hL|wEKLYM4s>qg%YT2KnB%hY+_1|b6#8DRWk85-{dHpKpSJtW?(@`z|J<Jg#X$OHUAhisMDK7&=ymAneMd%_5Z{W75W_eC2RVkJ}dgBodTj=0k09HP)Tk#c;sdYco_sZU9OdTfN!)V29;5w5NJW#r73ZND^x-iRg7NNq<4|=I&$%J=3cfEDR!d9NsJ8D8YD875GipE0ZLll8qw`n5j;J0&)LCTY#x>)G&fw(Yta5PGB4IbsO(}^zqIerIp0*B$TbtO(+i$n8AYeS^W2qEpQny-VK+1`aPZgqbyl(5&*o&)x4Nr-eKWK!X9Rg`_3W542=48|N)#`M!G3|D7aB5}){MetH9x^@fD|J2wiUo}z>XB#6EzRd7RCSSW@DCSjzkAXZfLpT`&MtVfi2?vVO0b-Xd{(pkJSnH!XQLGLrwpzT}d4>ZrmH_@|4!F>4@n<9uR$!vchVv3UqmX|NZE(=}&sC4RyJGAduK&hcrwU%lZMXolKs!);2bR|$#BEp!{}Chz@M@Sz{P;d|*ogK(ZS4t{8*aIV&koPOGC+LD87{nRcHMBGDXYBPDyP&+5AP}oZ~T@Xz5W#Tiz@{yF?v+i7ehU1uaIt_WGFs2WO&WU#{+j#*kQ-4DX<Z7ARF@1!8y3g{YqVU%^bV4o0%2XR*l9u#6IXoghurQ>5@L3C$0Za&urj}(?b@J9AN?m7@13;C!Vy7N3iLjJZx-ou8Nr#mSQzt{Q(6ZzxHe<&8vmRf^-L|nKGNSJK+%^(hn-jn0=WK3moNdRc}WEIK(YdO%&$a8^#rp*R5Mje?+rpmQAvHg<bEohR82A<X78m%mU>gWnfZXLJ$Ei@?`c#e?>ih$>O(^qlIEtD!UG9c*-6gUQG(r)seO;R<&LyWA1zAUGRZVTW{Wwmz>H6K>vluZNmCyH&A2Kc2Tk$TguZ+I$l!c+vWP!I$}&nFn`g?oQd}_oQ8`?T!b#Cn+0jy3?Su)76V>&uWe4SM36W0dtJ7M-N5NB@y`5+r=>{4<G*KmIKKk6kuDB4fon(&Esw6+Y?N>7pLT`oc!|fH?Q7y=c*MMtKriX5Sro(}7hlT&lV+d%x2!q?98z-}Ao|`{gNlnOnhV@)VWsrat&%a-O6EiP)BPz&Iw6A&?h!7z84=M01uWBzj>m0rhFBPasLyZ5s_c5aQbp<1db7iv*$JXol+Va&89m;5BtJEbQqPzNNs6k8jC1%rckjb4;t0P}js@itbCHu%T%1vu;9!eaXG|T`B)e|JliPOPGm{F)b27G8*=E?JBsTpzVK8XdYAzB&emL9QeOEZ;6KLJh7Em->Ol`!izP1r6*K~h!L;zZ6-ycxffp^_i)A`sITDM4;xK~%zcH}TnFSq=o+7Ansl|NXkle79lw35MG^5Kj~KB8_2+N%^lr?2tn8|WqYi3!>kGCXyi(>&91MdG@gDW?g-UcF3O>3Uk9CgsDN8;=OP3itEH<&B$NKDJUTFV0sxk;N;LU!<IS^?}=|zR~A+kh3MHW`~KRA>Zo73;2vJ%`VcuHE-!c^<a(GT3YnAL}#7SlZcrJBUT}UpC1fC*rzvug6UGC3)y&Bv|~!191-5IoMEaoN?D5`#9*#jf?EzQ151I1{xlOYOJy~ul`B!1QI1GcGaLBYgePI)ftEq947MJuVFwZBT}s~M7TOE)NpXv)a8w7}ZsEEWIUGPHXn9;1-SKWT((M3n&qS2%gAGV+sF7*S`B2@_srDF+#mCx*?5<?Z2ih5HGYP-#(Wy;$uC2)K2P|-+<$n!>;q<KB^DeFVhK5hzYslK7%(phh#2q~xgQljMIXcDVJXxk>om{I&Wam~>O$^V4idu6OL+u_JO<<<8zqWJXhS-8HtCfSE--1IBTgJ0JNwAp8cOg3l8(q*MA-QuUVzIMgkJ^(*hr)X>Y>X|nUiJs7p_MR=uFkKKvd^-G=9sT#cTFKPi%p}fOzQXZ?ex#3YVOgNGTnn26eQ3cdP6ziA!$VV1cacC1xqTts2*9a^Nxb-Y8IfdSN$SCs);}Q7@g0HtM(fbbA$7E0+k4rOfeIiyfq0`mraz6DhZ_KEsC$mfMfEC=2ZMJdicG_mF81(p3|i1Th6!~J8bDM(B&f!DzS57yEy9)+Q$IhG6M1gsc?(5MArG-Aq*o>@n3l$RD6CZepX@vUy@m#l1}b4)9Lins5H`zl$-rb*H{1~T+~>!Oi<CsC_8|BPK2=wH^B95S|Kpi+OPDW;U$@pO9{!17|}<--b3xvAj2-<UPN9KsFXh{zY7cj#sp2sVK4P?+exL~ogrn^8kitym)c@ABq&TxiZSCf!Ds(7Q8#)d;7Qn1ia?W5?_#n#4~4i&avx|Kqd6EUa#wQ}pqv1r3AIN~CjiUz+q)GH1kl~0;|XQ^7}86W$1rkI!KUY&)Z3e_BHZR|p+Q|_PUjKzJUGYt%}cVyCU~gFFho43Wsjcv)i6_|A8kuD2rfTRDqJnwqYR9!oNe4|8N&^^j>Xl`1!l+0b$Q!1I<%GibF&X`f!9F+t|yM)fo)a8l~_G3SHWw!U$BUbyMfk{lb(!z_AvAm;3>5<O|5U*z1dw}UeW-tNlcZ6SMXRIh6P_ezqYFWPui6o_pL5~UnH(2AO@w0pcuY+TTO>hI508IlzQv+Ep~(V;pZ2tW;z(o%ulGtEahX+xzyu?ugZt!az!R)E63uuUlSYNK%14`038N_zwX&2TPc$to~2$jlhB$U8=Ws*yICaaAfY@ZN7ioF-g^P=_q(x)HYUi=ff|H!UXZ#heo|xT4|Zd93@xVEp!k@|CQ4salwRj4x4ecHw?;7o<Rur&{>;=h{8_#k5ObzfJDe0cCV@a<NKV#+flV_>ASv$ijk5K#feBzNK15bg(cpmmXDd8CKFCZl#$>*6G8y(5qTHaNqtAB&d2PDh<U#!F0y@`tpe8OT<l2=jW3NuX!tg=oDH6?ze8!c>I;AmgF9=PN?{(4@guI?}W^TjXC)IrMKb<I)h54c(jYxPVeAOaMQ>0><S?_4yt}W2KMKROD)B%lEUkSO*^8@JOcl%E=&IBuH^J-M<@Q%b}*O3eMYBl21)^;T`Z_ZjK-N8ME^6P<UIQ|nR-OJ*{?a<)-2mVa{G0~RU1xn~l(X<POQZN*V>`2g#KC@w_e9R5lnqaU1GSvU_rA7r?<|v;q>!Q=_kQa)d_nBz0Wy?|zSEIX_WQ=nu;@oiS)3SROYwT3W?^e-^$$96e%5*bX86ASETP-Ry{0A>qjzsY9uLnB}89yGWJcfodn@B5S1CBw%In-d<{K-fnlJK|Da@sj``Tbht2pX;N9V<?omR`pMtj3`FrN&2nH(B0d<p>16c;Oq1&@M>J=1yf4!L0#wWY%1XC-{W>w*wleL{+rYKoSAX(CkkjRR#=aPim1y5KHJvd2f;UIYMu^NIo`cTm(KyC4VDkMNTrk|LLNw`69QQ9$(~W7p;XubG&?(oYKWO;T9uBR4opT(EgQ~(<@mCc6+AMlUuYnU4+v`NV|#zhbkIbB4rh~yWXZ*h|zb3iV9`xL_&ug1nXX%%zNn6TaTokC<|p9xy}>Cwos%D#>5qBJ>E;k^k-)Bujeg&BgroZ>E*K?gz;U)tU{idN+Wwz$_Qs>M<oduuoq(kXe%OSQ><m3yp@3AWrqS)7{w~(B1gMel<|{Fijs&?61HpT@ITfj@F#1uv11_l6uCliY|T%x)XN^ix<HcI<+&X-&C-$`iUqoiHlO!e1gHW4f?^C3{&2Iaug;kl9%A5X=BBw_0%pj-<<ohOufby_F%x)R_I#Q~UkFk$tAbO3t@}$RRv@_EIwsYoG$DE>r8FZ(d~}G?OpXfUh&wor0#Nk3{~fsr<veAy4+0y@_nGX&gPaa$<wI$Z8w{?)dw2-jq^p&AlHv*6SvrbHj{v`s93awv=LDk8#uFlhW#=X3db3&!AAXV*8BrJW^g4%&w}l$1QRMbYLWG3C;S}Esp91lr&q2F%5a4+5uGR5O=ClS2v^CkdIFUV|$-{#v2worEbsE=Guu-`hD%!8gT^Uv;uhKbf16Ax{g86DE@XvK&YJT_EYJn51FVGwwmql;6;tXz?O{Gd!p*llm-68ta3lYI9qvHK$J9`>N@ZSP>Tg_~<mO&+x?PnVQQsRa)by`>7T@(Ec^?gSN9tVfVLDRZ<W1smd{SusqA}CRv!rdTfgrWwym}?GrF!*aRS4wE@pr&8d?q!5(2p##X69jF~pGffAxNqesye2-TQ@;b)PD!IDtD$_<`Kbzz4OtzAlz-@nQ>2mNx=d6>Wp*bh)xEY)sDIV?<h9P})nW)mulHdOvDlm$du(SjVS4r&KW6$SdQ_Yc=p}AtBCnt*8`Q42I5utUV!g^TkX~%g62-uVZ-L*PP$kh`kw(;jdSuo|Ud8M{kb>EptOBf6+nPE&x=xC0nkQ++XYyMan1+9<#yQ>u;Mk(I;T@BI`Z`vy`5rnI#%?+|D0BF23*T!Z_^!;ppn?L(Sz8!UN2nOUiA67)_ttN1a)QydImkc2G_-w4mAX94Twkm!O--CtzT#eN_JXCHF5nH;98yphn#g{a2l;Xe-`q1WC>l5{Qqa%_Q}Rb5D<<3`E5}UHT#EBLrRZyJ>y~jo=xorCGIAZ7D7jiq^PWgF;p4-^VY&Yq=Mz1t@nBb_5+f1zem$R)l2jAUO(e>!=q$-G3Q?OT4|s8s-T%BXlY8;*d3Zx*^R;Bni8w{l{q;N@$sN;N|G*zPu6tN&4p8^hztC#4LwOQL#Bhhulm_oNCbbQW*A^}J4`5B0Z#h=XfITO-xwUglwUaI~hTSo7xnOccRHAKA7F~O~TB*X5fX51>hp~Lhu*hz%7WWH~_D{9O1g=Vz%#y_I4tEeHu=sW33zAxnRJN-YK8kt(wY@^6Vs}BpET7+s=(t{O26MT2s>JBl_?UMS^Yf0m3*x?WfJ3}7XOtYXAKf$@t8Dq2iktX#*5v`10>6EYp`|J++hDneYXlBSxXm0OYm6}~u+yex(ZkY%<{jk@GMeHz3#~=X*NW^@FXZfAs(FdIk<Z>(?||SQx3HLT+BWj!h(E}~Mn<K`>S@%SG_w&=9Sxb2h`kw7(;pOGRGsRlp||bQl*Kpz;%#zJps{$D<KY{+0=)6irsgY(Zm~=CaFga|f@&h0Sv<G~+#nfYka-AKmnMh7O1Uzv*^o6nj~T4vIHa1mT%&Z^zUf>@X6%bI!(@wDb1k*3$<DsdbCoaq-`+Hb)w*{w4<%w^x9d;LyE3Q`Mm|X;WJaC^4&7BsPP9gQqnKf^VW==!6k5=C3Xd>1twsRTZn$fDJ=T8;<qYe04Q~$GUm*ZwRL3isztz~DD1eUS{eqx4j!q&Vn>-UmTA?k@@yseJS{%R;pyUrMHA-tooo%6=Ob;ENtws`SYQH+zjS~o-$A)s+9LzI}Ol`VVRa=g=MNwNVH!`+Or7^bO_-{t2=ffPN1BrDc=?{*UL9o{Mc>uL?^fKXzv=@&sN(xFweO5**lfBSPoH-1W-kYrso<m_|FE#k<gP89FIs;_-zR!KBJI}g1;YP967MzQFxiTBZ`ybEexEd~9?e4g5sM(ikE1Gt20TDs^nvYjHa50Le7@(^A20HB#viBL4pSd6|(ngE^Rr$u>PCyEwd6_rwaiCJ$g4-0AuoaaqYVp>mLyHO#1$h4Z_Mea;=gW^AgF;fj_%i2obyx%?gU)m{R*NLo>O()09h=WlJ)DVbn!|02IkUNdZYa#INlZ_dINEZ0B=yu)i6XgN<*io_R(4ZdG%&004~_Ed*j+YB$)Xl$wSZ5^fynfx8U$90(Nwg@(r!~}brTRs0$&ajO+?uNccv+>DKVj_QGLnUY}6|~Z=13H5L&OfR?95JHNj9omD_B98}8z+VtsLuF4ybmdngHxb516Z1-GdjKh6TBNaJg4;2lIYB|^98dUazexH?0fk=0MJthBySh#rVwCe4Qj-yMO~SD<Wr1%1v)PU4a(<E)@kvV*?_z~sp!TmX?+)xP!6Km(}HM+UrdTn9EsQQD|n3V(74r^o3Y&vV_Ocw$;Wp&cx+oOD`Ed`E~Lp9NiJwBk@8MzjH+cKndl;fl#a_zqjU``>th0#VCueJ7ixwtia3z_2vLE482J<ws`F@IA$ICH#oI*BRy|#jtQ?Hrckkssh36ME1qc%DmfNx5tuE=R!Y0TGG|+4734{YZrVinO=sbQ6{!gJ)k<$ZDeaX*+M#iVH!|z#$rvM>q5*^t{f09oq8m+PeELVaLcWq2-3gc=<fM|a$yH!(TrAvZc*66@S0LM7_1A1q0}hL(M^nRE-<7q-N1NTvK5x<8Bv`Q)EM#BB79jGm}`4=g>|X_1wil(eSJ2v)gJ4V`YPbi;W?B_T5gGXiias1E%ZS?gIk&r1yt%CVNq&zy9%v@Iz|FJ<~PYpa+C^SgXmL0^;v#jFb+i?Z5(=UCVwjlhpxQHLdInFUMW0In{~BpJDL9e{Qoxd6e;5%5E(!heh<#<sLH~h6mZ!7RZXg+zI{I0pXP3KwKq^lWvwXk*2;V9LPh0TI?&C}L6(ZPxdQjumJO6mk6*7=NP@$qoN8`da=i)K(+7iC%Aj$)_S04zrm8yCoP}aL56@fmHAvNG1w0kTDTgT@aNstomHM!k)n`ejpv3Ch`$$OxgwdR^S&D48J+L#U{!8J*iR(wJLhhv928&By8>S=H+gqZfyl@NXL*Nf;_^JSvDtO?6*<eAU*F>kwB4+^19R;N(54?QR?fV?mtkF>pZ`m}+Bt!87(8C~2iJ$24bruA{IFtS*J&``lo?0UT8fW**(;Rrh0TR$D506u*DLWgEQf>%5^CfX((RWwPgmlVSpsS%3%Zm1gn-Qc5&&s{FX{(+4by2)a{Z_a2E|R*Nxy$K@&KmpS;dY`>OGJw0D`wAk&+v4&gv1m@cSt1s;Rm&hQW(^!hJuJfpgMsDevTU~*_-K#kva(pPB-CS-KfM|LF~Q$>E0L`q!{a`&yl<J!G*qfQR->NMpfmEIa|`9&FqL@z!pl!a{^wT<X!vR3%lp$!L5HBXPX+}NUTlTflQx7cN}bh^2A!a3UyFUHO!KTa%7qSlwu@7XVh(J&}SP13RDIN{YlNcWo*l3jkONmiSgp6Ft<=&V=6g<Nge<Xt@Bj6kjqE>Y%mXkWdCv}YUU>6L&kSPI8FR1B8#P2LV_$#U(fb8svbmHmQgNbH}L!KSx}Q@Hg{$S{4`2hyRQ%c!|V6(yfw^XMmN5QihNq~X$lQT5qR@EPQxzK3wbQxZ1FdX6dra00w^RUUKeylC2Qo_^;J>dA_Wle-EB*^J|sEkE%qx<i;<k9JC?inf%MB(!Q${02>=;+Y>{k7q`%FG3Z;w{3|HsNX{tPBdbHv#&4BnZ?`69n$(xRhOU`CbG43^IJ5oM=?$4P8MGK!F=keSB&gX(5O&jV(0?fXpk6I)?svuEdmDY?L{D2ZbNq21#<Vt9ugcH_a0LQOM48xkX+>V^+McRz(`e;+wglS8IW+%@EMGN%acrC1*#pYqJ|B6T<kLrYu^9fNxb}=04-BqT&J^ZFrl2p{xV1Ad51+Gvk`;1N>*8&8KW%_RiaSj+DVv_!|kRs+op^gjXAu$%8G%8aIG@D27c0iC2@(YS9@MyFXDYXNA3uNGj*ucm$1RDGt36-YR9K!*q(Zh@~Rx%_2FmtzKaRm}5$^p_>x<k=l<x6phqCmW=|5pTSPH~oiT5|&B8XG^~42DR<C5xX(3!pIG+(FTQtT5=4fIuy0pC7Gd{<OT+jDnR*|8p1pvm9dg#<*|vtruQ1Ks4a1+fpcqjv|K&uW`!o<H#i{Z&N_<S*bBC+S@Pn`vo$bB_gT_7cfutFJvR%!0jb9st>fvA{I_0+#G#9!0FRo4^623n=ouPwo4fDF^g!B82tFGauyS}{x<fMJ{U<Nbul_qQm@JeLqK&983vT_H=B6XEG6U69eG3m@?`veNe&mQX5cf{6+zD+EK+>BBZG!1_nT4yD-GwI<eXr(1v(3Hr5l2(HTy36nts4Rfxas1;7!)#R@fbev@+0kxEeWrKJoq(f9;++T-ywPwzAxs0DZxV<><DwLgZP=1I9v_yj#z-asD)`P8+gMY-;m1Aws<x_Krd&T2%ng1P07G6PX{#wz&Kyf4!Ng!e3N)75mKurD5QF9%aPjQHsO;Av^sZIn|^t)rM(@v~9zpvYSa6E^?JzfEsuk_BTI@kJDud%MYh^K_0|Fa<p6kf_k15v8P7@@BtoCy%9xinT;t1!-X6@HFh!mA$_NWE#cF%!)qkJ;x$#8NVhv7Z!_8V1l-TT3bUj{SW)wXpP}Mm5yvIb8DP9>F}|ws=?E^PR`!ASo)pD|6~UaH?F8078Dn2MYvIXN9KXVNb4Y$Sm&F&3$e4&4en^lD+|%sroz9J~<T)=AG9u|bOzQJ>GJGHduX(s5$#=e_l<S-r_cK|?GNPu$9XyKVOXi%H-RPs<QWmdL3J!w3Z*73~7S@)U=wfXInr?1Gia$*<!jX+5fOfp?-Qk>wJyHlaovosGdhiU*sO@sEf~TYcAl~{R!cnOTMA4M2y_NCMv-R&y*XbccR=mD(qOllIXs+~lwhv`Jn!2%nc(zrtmH1^QEYa9w3sXg2*KS^5?go;&K0hK+Zg)CQ50fOt%N>nUTbDJ&sQEZWF6y9}y~S9$gc@QZ2fAEyN09O(3NV`Pm{qIuaQ_+m{0?bX-|&jcxX&T~=`+g4B}YcKYd*kKt~XRv>8X@eZT*{J4|RRUF*zfr-l&}_P^s@x0+74Aw%%bVEm-3dbG_a0vfvsqVHDbI-8Q?W4EJLYZ*x**3I){gJpy+laaE)apuSY;DQJ1Po@^-sc*#GF*7!lsApughM00(GFBh{RRtbV;1Ut!qx`>LnJ4)sBt?5H{c=KwpC@)OReg3#Ha2mNZ!b=0GZNFVVnf(1`<WSjorw9$b8?5L_td1>e$?Z;GNi?($@Z`;?6N3?2qS&y>=bGUJwfF(@M3C`6c;}x}b6DZHo6@&f*<|4qb*u=^SncuqCUT<4Lz{<ytdYBnHIg>F>P1eb*KxyQ67>hTZ9IK@JE<VqNym4XUH;&)!*Eo=LaO@je-?@_{l%Q};d13HJaX>-J<;e(wP^$K-$2saUE@VLxjMo&IV>)?pb>C+&I;SGxkeY>jXzE<_Z$!VGvdZ6Zp1wC_yqM`1Ixp&Gteaf&_8g22+5kI5DBx{l(CNkGA&MYJ5<~XUnF+Q1(Q)!hRgU&lhlG`B;$+b!DMR{*3~y-nwRSqfd)b{SD`hn-a?5gKkH?#J7%j%&8N{qs@=6^f^DAwgkuUg{sSKOTUL{{i#{&w&*y_r%1~(iRz6IPM1ET&g%j*UPKeC)71C+e$w~I<hI2iYsaj^qjCpnD^Zv8M=ULxCi7<HIbcQh-m&w1BSt?vKiG9L+10?Me)dh~~lsuSA;=KSPjm?3cTgb_?{kGDJ;+@;|9aIsAh7?7BqK$Ok04JclKH7}ZJ!hg7FPmb!!z7I<QMLU4$<0+CKnk~UVt8lQV)AQ6zDr<%558dhe>3P?&cA!$;{=NZrbb)?o&Iy<v|`7utAc+U2}cTl5f34tC;5xa8x>EBa;)kimQE%ZhYms$tyhS+=1D-C`zIB~#e2HbYkXiFxI)_)Bh-M4A@b;ea{S9EYb&NB>Ki$<_lEkNuou~U;iw}aUFRLZ6bfWLV}vk;ww1-`in^3mY|un_#Eg)omz8iEsy{z(&*u(=<!`#$R<EZ6`n=H&AnWu=V+WO|hZJ+2OLZf~u@R{~_8fg~HUsrHZ__$n(G_o}7$|oj5?7GbcdKSdui<AQY(Vsva~HI{KZXg7S2|~193|&xD23Rzy?6jcZr#gT8y2mv`XgujLzU5}Jyw*aDd4JJLaPNtnq>Nv|Iz)(=OeErftNV5QEnuqLLV>$*wwx{AwqjG@3TvjMDR0;a2>K1X>f$VX9MSBpQ{oWmDmTz|D)v$*&bhhTeRo&`EKOqJ$nHVUA!Ch9%!ocMD9Wc2EecGW`gh2VWaks_g87#M<InLKL}xX012(Pv>|OOe{nVxg(D?qoFICvjAGzD6c06>3icK!kKB&fg>ArQKpAl;l&gZ^|G!H-M9M@SAm~F(FwtP%!}yNrH(MX^Gr_*E5X`y@Xn!rZ0A>+1Cz>Z-8iep<F7;U>Mb-{9wH|5y_>V&5V#n1p?u3_l-!q4RVoH*ViN!H1gKsjqt|G4wj|3+Zuwprf6&th}Wuyzp8KZ|q3Vu2SxLdCI^n>qm+f{BJut}B(Bwu`I2Z@r5qTPKtow_QK6|E_qIxRiNqfM&Pz-{+BUmE5rfNva|VrubMJS2DX{g3af&u|SRiliBWnuItSnud)Tm>yJK=?A_b6N-i3C14$BtK`_jtU|8fd?H{qKQ|k17TTr%KqFx<C1A^{r|M!crkWLIaJWja1AjA@SfYZFIu|fC(Y%u{`d}wr*!yOLR7<SLUDdtlR`(=$?QAiDC(6yT_ut<`7;f=yJ9sDPfl`?F^^DQ1QdUg^vd%M#!Y4MN9$<OVjKsD?bwLz>`D?*Da)8=#sI@unY$0`5WnB)28XwO^V9V~lR^-M5QlZhLEvEtFtve8R0lo^y{T1`wwA8QJu*ZuQFbpJ<5L9T}8XT?xC!*)r(0H@v^9;hs;liY?8jjDiVQ>3CQ8WP>8U9StR)SOs^a7`MimE8sRjrnrl})-5UEhI}t$e+7K6U37{#0Ag>bq116}@1ZH6lwXtd=hSR~Q?CsMFR&hZJtsiiU;9*$7ml?0rL=lh8`sP-ORy@=|*cQ#R9_S-R`m=mIWekWzm)Y_8C7HA`0yH={v=6zfvjhM<OOP*k%INwyx=1f(i#t)IaENDE)?Q|cGcVky&e_$OnjgRb0``7fKo{M8q^_-UG~)8nL7#!4vH98lw4a22nDf@keD*8J_xVEd!9LE>4LU`xApyR?d(^<)6^`mG=w%-XxMP7o*V`TEXz!HEi76-Dl6kN9S#M!_j*CM{_NhocxcS`Tb~H^kQW1et-^D)oO`qutqnYy&iksAp6FkZKP~+y!4~csczi1!12|uCd<TmluH?@h5e66-gp#74IoinJxTNC0-c5NbFILy7(fj<^Wk;r4VEd{AV(abMnw^;}Epr=x9@h@pWs#5ntYSLc8^+*G*&FROdoOF_?r#vWiZdTBAVS4GrnpgZb(vKZ5W?okQoXwEqYyfSXMT`iIzbtUI@yLx6xD1o(qzgr8x%AyqFBAXMhzN&tnuNI#ep;&jCTk4eE<EVS#s%IKRioJ<f2M~h!A;H{zvLs&!m1m}fKVeGi*2}ZO@urzd|F!Nrixk`6T`dld%OH$2PZuonDfr5816`&Zh&<+}|D;qf-l%J{+iLbueR3SRs66B8<5c?e+Ac8Fpt0&;Tsm=N1O&W^^Ug_Wwf@ctYQW$5o!b&=~+n!^qMe-g@ji*30$y~1PfT>utlf<Gd$8A#Ct1fTL7J39ww%GzsiS7UYaSHEI2JMX!MnhEKCK{n0q)Sh*np4%dR@-hir@k^cd`F=g757Un+%JP+$Y$<GSdJpjX{qGrCC7!@&Q>+YS<YyH@)D|@M=_&2-c=u3_fS_7;w7|=1dk(zH$^y~UTgohCFHe?T)$mYq!&WRq%O_~r~Sq{;E*~pQ|j3n>|I(9VbJ0E?j$;Q(W|pLPLYW^Bm_|NzIPgDJN`dCE1moVv$w9(PU(i4dYn4H@NeF}n^tK>X@aTcAMZ&@J+Dz^V$wZ%7}zl_)LEHL$+yg-HR?armOzscPTH?vn0jyHA{e#F>sEG@MHwAsaB(6QL4p$bEH&n`WJO>6?~c)%s0NNPyv7;Go}pB9a2%tbaZJU`IFo=JOv;yKPe)g&VnDQi;n3d8;NQ~gf7?tOi<|GL*E#O|SCrMt7j~;*vzJe2FZtM?IUBLc9=?CQ=hQx&KItxmQhn1WrQ+A>92|fSuL2s>eDh+e4%CeUQ0OZI%$OHB+;zhb!vi}?jr~pPbvpF5nW+}CG`uHO<06Vgg(P#3iWm;yGQz9CQ5ji#bKFk}Jgjlu_=5P7U?4(Cg`oOcUrxL#tCe5;wcy^y{u~KA**eZ8pQnlRLrj|nM<)&Bkd7s9D1KTbVve}&5slkiIpF-6T*7BV1?XWFFEzw>n^QJG@yb%G*jnimW2Rj|FcBPy+OeoB2ch>0*1q0(3m5>{lQo+@o!fCY*=WE=?1XkT^LMXeBoSMJUs-rGYcF2WAo)kWLM?%ypF-UogVQdf5R1iU-w_a!QQC2B@uQFuTmyS!*7dY<$*Cw>ZZ<vv7u2i~^7+Us-5K+!#yhke-k&+Oq0<9Z89A!5id*~I@_<l9q)mgA@`-}43B21K5n+zdlmlsbCpHF}AX`-^ddnVv;gBbR5<3`ue<;;K`$u~jYJO_w$^CXAC-4IxH)G2vYJN{b1R2xi???z%W}je_y0fddWfe%}WOL~k5#qXuq~6RA;3VCp%(ri?ew9@!V+T9E%X&w7p~oyv(8*40ElZ+I<w|R9mnq0ZA;!-xgEygE5q^srOOv2RJZFeG_wvpg524C`$o7wXh}H2`HRaXOk0}-vaW6>UCXz6;8=SO)P+YJ&_rl`X>RrPQMka(+PXiai*tsF@h1R6AaK@2I@34YlY+;P}-2)L!B1Y3oK#ll#)ca{Hw~#%Lt#tA3UgoZ(yz`<3XqlH1rIX^%c*FL1?nx|>v2RyZ{_*-ra{wh2R7HAoNR0Gq@5;<ne3B^%exLf)ES;~;R3>nlhBHQ)s$>O_wu}k8{-ub;xP8^TMC@+8brVHjD4V!j-*qcfi2@4dZKwD*O6cfP(*8XDx74T8gC^>S*5b~P%7;>^PeBHBgPUL!CRD0HnVaI#>KOKlN4qZ>oL}g_)x^jzND}*bayGexv2NBi>Tsi)XDx%)bIPgfY;sh*#z?E@O+O6A1CjfDxaMU@Q6PxliMHGy$fp9)_}$WLgSWK!d4luiT$G<3T(|r<=CX!*pWz>Su^3|hkvQ6vYGZ$>oYE+M)%VaySF!6%t;wntC!U%#-qp}_<K&C^YVYB-Sa*fU*_1*++{y-ap|;62CG(o|7;9Gq!Z9d1jwLua2d$mLc*Q?u{azq*OyD#)v>w$_t4u_cAtn2}Y*&1tAM3j7>~oGGw%Q8LgtYl$!S-R;H$a}a`8D+4Sk{5^Wf9WgKhu?BI7h+84v(759|e;QsK0tJM0!hHw4Q@{fwW~t>Eu+~f!9~#H~AHzk7+|GPcJs-oK2r3<7fGQeqg)a8|r++{sV>Bze2Az7xNBy5YaK9!a=_~N2TVg*pIr4xIekf<tW<Asn0k#$wON2?&?na_lZIGJa(xC>YVGf7HtZHLG2Su?eS#Ge|ALb`P<aG-kywHaIFbbqRGWZJ9v4lppb-?mfkXGLKIt2wHcPe2QOae5renvz345>qIC7=_P|jg4g<|M<m--ihJLRxx1=;2P9&F0w9RY&g?Hl}9|j*cceAr#d&fqS%2s|sc!1z~v{qZOj3^ZzHs#R3zZYqu`(iDp<jhNk(jf6tw9_qzXBIc*qg4l$>Y71L@P>1OA7D*ePbE-=ri?3Ei?($-&wcId`eLgfL9M#o!=$Wfu2JD&mJD(@UbGOuI!OSe)B#iBRMiZ^jzO!P7tJfLR?)p%>^C~oRkobD?4#BtHbeN-Q0uKZ!Bx4%LMt+kt?#2p2cgA9J6FfmCi{G4y*eEK>MerR5<T&kL7^=aU1%6kP_;H?%|{g5m*rmhTm?3Hz^W)s&@ys@Q=1miAm}2wh*FLt-e@MpPSNw+2rDN^z#)KHwp*dc8XJ{a&?l6mbglQ?QPO}B(T=HVQirU9VEA18VbP##RIi`M(yRu}1VTTt)>8UYwpc}LUJ}pOK$C%R3K4Ke5s@%-mm~wtQOUqeIA-a&WwDX7iBgA2wAw)D=@;zh7$W`-oA&>bhWwab^9Uq#D|S?M^+*u9T47kO#{y_mIt?_rw;QS!S{{4nIg~-rz5W5!HXStd66o~VU<waxW;Qz1KszbgEcuFitPM%3qpOXbqES0&v}|$4zm^g!i2FKMOGfwC89P;_j7n3G;`<;I;;W^~i3!XATh;qCk1|e8R3Dj8U4kL!1KFB&avNOmHmcgs4f2L#00;j=Y_5loG+`|Lp@$a3&XH_)mb_K7Lj9?e;=0Hag78rQM;emtO^;V<z1B1gSZZ!?`b7wxr1Sw4Jxv3_$KPjEP!-OGznk(8O@(SmCQY<~M~T0N!*c}f9N>1)(ZK4D08i>j_-N5HRW$Y?7`I1n{r2}d$Wg@LaZc+Rwgk9b!1lul%m};J$pmTwm=SZ%`z>tZ7pQ!tPUi@6fKP=T_fqZd#Jv{QZ;-(>nC>8HOtmDOE_W<4C5JK^*LW}Fr6K`-5Z)@zot|nK!1_hSkguHjZDOt_@qokWHwG7SRpUGo{wr^cGLn9PIiDJ|se*F`i*or)bAkwPv{YLiHi6{!UK)Lx(0qz%$5y-Ak_D}p6?kAqtY+48@&uLjk}g`uWO<+*ENmu-bdCZjI5Z*45d;X&QY~9~6_<guCR~eLw*MP?4$eN)_oH3hYpodRrv-RREOGTgx%#vv3}(>lX|RS?lbS($`IWJma-=!h<FtACAKI$)uniNY;Na^83)5_0oBkJy5WnMVyz`@oWwKq^5u6K)uRMPd$6BYa6XIh44$^-ibWH~f=Ce<`%X~K&Z1lU4!IXr=7ZTq-H~J%9|G3MG9XWZP1xVsG^^~iSF#6`EUnp7=z{`>XTT^H;);~O;I;>14ip0#{%0*_;{G_<e5=X6CMI;-=8B@-^`qIDfhrv7XLhp%{WAhw|l>BUK%m+E}G-ae>E`kaS_<CezB{}JXSZP^WT7|4)jl~<o2gmHN-s%mw$9dDzFni$ukF#uIeSGf8VQYXgB-Ogl7f%~z5ep-LyN`L=rH3O&jKuj@x6c2!SMfap?+5*(1R}A)SKT&59*+6E3N8xMLSf>`{b_oI3R!A>fGHvA85qC#e1Oaa?&+oye@TWWzCeC$YUwcsEpfAc8T;2Wafcseo#l&zgd9+>4aOYt9jwv@C)VA4WHn;mc5}pjY_qF#A)nN=otCuCuI=+qdwMD4a4{F>Kt6i3Y?kq)?f6f4c}uu2mBzbF)I*Hy8B(YzP`WOzsLf6Na<*P4$O-LTFKREsgh&e!DMpWdNs4+d0%q*zD}{pLU*N%`t!m=7<STT;mok7!&Kc0)(IF*v1yX$qUs~(7awJBhb)s~;yGYrwfS(ien@n{Oz_b$_2O?;ETSX!#!vJoO=2EG8>7M^%DIgTd5=jBCSo&dR0X-<Qr#GO}>d&YzyiyKZm<~d@=SFvdp*BPFEdK1*P3C!JOeS5E233sPs+&2EJ*S6}+Sj|Y%0Id17AC{#=i;uT&<vh?U#ve#mvhU*gp;72w)K3-Gc+|vv4%_;7oG~kiHduRU^!$_zXFGwWSNS@CLqyZQnesg^{&v-I@chk!mNTLwq4*qWofW$*5sYR1f<+hcESEaev1*Lt?j{%j<6maR*u?7xl4sfS|HIJKm^C0+g1N-HzLiue*+tG=06@lD0HQ`@iznUfKKyH8pUCU+eXp()}zo1l;b7fcLOOAO5}(ebX=~#ZjPZy379~8sR%($jkh3)wz|55nV8(^DylsI_@1V|7ZX)nE7s8=Ew27BzhU?(2?KhLpDVcF7z~xD1Uo$Z!jSJy5Ts$~qF2F1c@XR2y5*;l1`(O_2SjV&@CLaoDHnO`V?C%P@C0R>z1O9d1XW}yy{66T@DW=FETPkkZO>hjsQdQQQaaF;T>sl^K7j+tbFfE?_3T=pAI7Co{kET9-3J?qc!Lc`cG$bL{m^wo7O~<E^aztFhU_cCOdl`BpnU_W&X{dUc<eII7;}E&A~{km;6>vfK8xcEc_s*Sux=vc4~@@wtl0~vxR1eUNF~?W@bfU2+)o7Y|9_)2TYnhrLMAC<e9gc)m%*ALAEP#iTruuVDEA^XzjRmNHF(;+u$CSpxPj2ZbOS=cU;>M$K$dXQ>6!1V=JiA|!|v0!)5gm?9m(dD5Vk^?@DvXI=^@Y&BK-nq(0Dv9JS2cZg`A_7mnZOfPK-?`*7~7(g+C#Y#}&-MM%tD-*Xfd8`5<3`vu%^S^cwzw@6chJxs}ktJi!ihpfp!(K!HCHAPKzi{1!Hfy}@Dc;%l3rw)tY_G9zieM-YlK6ISm>aK>iv5wN3ljNwq8pHNA1czmR1a-|;ydS@aCHqec;7lZ=pYT6K~#i10eS%k-+Kqy^=UpN;*C?y4d^n+BKWC-wT)FQGTe^~i^Y|CT`48;ez69A-!YOTCrFJ8UfW|$-<#<#K8Y0?TY$z2KyYREdXvn|J>z$#2$wqTUVmK3?z0O<HG1|OKfsvip}V#9$u3Rj-a-^+Z{d##V$-}WK=m3V<S5$r?g-INBVqrie(uVpMm|B%)~@_$4~FAwyEp08VcwmlIH*0pDPp?WNye|IfXBOZY%21vG&{=^#h8|_P7lQVysL06$)ubL*6hfdI+I6iH!g2?~w)Irkn1wZ?x4kMA;t1_NWaZqZqCg3w0-p#}TzPoc;5y`*5&&3S$O@1=~?xizim@HaKR7WrnF+NoPD`1u7yb|8LA;MNjK_NVFpr5etV9T;8Wx<dR3O(=G-E7^8FKdh3*C&bVKjTPPGy98`Jh7ps4r7?zI8+>OD5J|yCM@aj+ylzc<xpqB+=qwCH8w&%COiz&UBL7>oAL&n=xp`yp9Eb}w?;3C?O-Gs0)d0-b8mqK1Dwv6vM#z@1uOSD{VG#X=OuyELEp53-D_0Pl}IdvI2j|&$a4^}Rv@ud{fLw=(VN`cVF}n_Z!53sC_Jf_E}FA<jagLthGBS)66N!rlF0kf$x{cr_R;vAWOr(7F5SGgz=>pl!0Vo<vGpW0p*8Y&ed?7@ueMVyX+}UyXqy44VffWB2;iGk*&YF(uaIu*O1-$4Xyvj{;8-C$ql4R#Z%J~u*B2e5Em;OLs{|ZV34&<@bl4a0+{`#2_dx=yg2$qx)BgR14dYMh{b;aJAm}}+99;|g*y$UB&GNh(l|WXe0YgErcqt=CRs^%ST7HXxa-ba*BIjB#R_5!pK2{}|^I5j$j-rW7W2Y4+g1VV;ZV3>GH9gsUj78PYgwq@vB`)Zxpe;2}T;rqo!PeioekRAI=||ej*KV#m_i3_o2{>;3acP2yRH2&F9m0jgb+UTJh9bIZ3N??zooaSKOuMsE06dUg%G0>*5Te@}5%~LIV#1nMP7k%B?dzx6fiNh({sw{HmwiIYEN=fwQ7fGnOWEzCBQl_UNBb)~+_8<-?Tx4x7tA%?%#bHCUsolqZo~i`r0E96yKUNgZvfXAK(-h2v9oA#6DW`Ny}<bjle{1cV^%t3CZ~>=EQ-{``tE5)L{<T=AsE^ZGg}_*NUw5#+3R(a>2A9r(2sMiAUoDfX#zlDF~kD5&YLr?xm7o2bp<^`dtTgQ_p8Cj<kGMrsI;^4=7Ak)Ra?SWxwE}Xcg$zxU;XI%C-MUcp;CKyaHmZ)bBxvFQRs)q_%U<v1~k-^0XTEl9LL+@%h6uNod(E+jY5G~WA5+!t$g}XdU2EAESgI3)40QQ16%@b?!9;_vgY~8y*Z%q{&@nrxDOx*mPd?7(xJ8c5D<&SOi^Zf=D%Eun{QA@CI4yZVb@>38n<O|7mIdI<qe~ETh;QK$*s;aJs`y_DfN|GaLuOFj}VuRII23P8N^o?@*@o$KQB<c{+vpW)(K3gIWGeU=FbX$lIZSt<Yo{R%0VSUaY{;l26|hqY^cT`JWZtUn=h+X=Esf=0iE4DN5MEKWzIF8)PL0xC+UiETk0STB$_yYXbg@yKv=~A{T^R4(jh|}cR?c%qh>##MG(L3y@twYjIW;NUHoy|%+oN_y=9Ric5(Ue2kRKL<u66$MG-T&Yx_S7Dg)-O;HXqAkWq_wK_1~&22Y3BJwR(9R0da#hIE!C!RtX@ugq84Vq9K>X}Kgicu+G(rAObzDN!01jQ2YgBmYYTsbD%2;)nJsfRyD)b7=Z-W+cUFlg%2dAr%9zpO6FAhDJR^`U7`FG+Oq{(cu_|VmNKLxX_bw`Uaqdkj0BlVR({Wc9U2tOlGUx*})7nM~A+Ngt?cH^DkRKd9I5Z2TKS@8LZN-un*_3z5$8bv-%}qS_6wG)&inxu-UDL>R>h!^u96uXVSMvgXa`6DC7TQ44~8kJy@!Jw95*WsI$VM&<S%PiTF^MAv*li#i-s@`)ZdUW^z=}Xbn@JYI$ib3mPbSMOshJp7(Ygps+GHX4ECn{)iJAqw|oS$1*{`9o;-b6O4uf4ppOrNWH`p8U*1}<q~Yh;lnb9Xg+0_@jkh0`j7TT9N-MggLy3+!Av3q??`%zxYsY}Dj{ZW0!w-A10il8`x)a6H*e6)z=6{};3#kV`nn5uhOk%IVd9Mf#?T9A7usnGSde#GkY?)xc`Mz{htdFVNH`ounR*|ZtN|@hQ2FztH<aWcFU4NN_@hI)C*%z?9zt{0qhu8fBp?=<s7Ik^b9C&Z0xGWYO1=oqzP9uQYa}v@gr0Gg2P0K?7O+o+(i0g(vO;$Z!Q_`{^as75Gz7dg_KMH&!lcP{KfWM;8XN!6bmd-Oo+itq^}}3%niko*P;bll^=+E?XE~`!pyohC>}UYZMs@$bKf(Xf5i6@+;@<a85B(wleCV-MJDnh7b)#!~0y{AS-lpmEZ{fm0xB8{N;|>gd$H`cKVqkpoFc+NQG4TO%%LdCHs^lIlx~Kqkr7xuUBll2Kw~qF`VFnNwM(jIdIT0~)g3b71yg4f}lCF}!&dloE0J1nGa@kNx!tj!c`y}PaWEzc?(_sY2C^o2|_h)@$1jp+Q3zr0{LCP^x;A;mHmx3vsaEZH#XVXMiPG>Woy~0WHUIPUz*%(dH<!U<)n^5`QZ750ku)1GN#CwSx1PLbqkva(|W1VcHliVwn0kosv{l%-xJG*D!+AJcPpeDG<<(apc)HM^Kq@wLy2>m`@x%{#$xIZQrAFgp|ytp+FzR7ltllfY!wbcA$4^Wy4LVh2%ewQw3s8CLt86f-zgPfebI$8IE&hbJtjUG3AwP<TD0UP$O{uknTmdT#+j#~-o03*lAfBMaIxe_zQF+So@>?At?by;P2NEs|J>j+~C$o;T6H%g>@3>?tNZuPnOt>clVOyw<Q5ICx`0n|}4q((bj{egm%kzF$Zcc7|6_}DbK<ynt){Y?3*e|yr6AX*h6eb$QcI2bltw`sggMDZEH#iaV|S5Ke8I{RUDwTU&d%D7`hyNuP9d1?(DUn-QwLsnwvTPl?IZqDXAt-WL%$VOlLDY1g*?@Pq>^_eu5CJ;z9B$HBO6D`iv@|+c8AC7Kfi@%GuDjv;>29Wb_@>lLn>L3N})n&%TL4#4W&#k{&J~7KA4O2}*O>|9?=A|zX?7m!JDikOaZB}Xq#TmwM7wB9Cl06c13TXM|pxcv$RE0V@^PbWB`+?K>3><qZ)=)&eFf3pT_2g@QdkqHV6;dkM<d9X_Wdy6zO+4UZ_pfOm+rA9mC5A5)y(h$?+yc-$xjzJw7|FFTB+sOC9fnK*u;wTTArnGwS>+cPiC>X0B3*6aar3f9rd>x~hUAD!5vU1RiOCPr5GvwdT;2I8f&#Z%In#}2rUR#_f6qWIY1t#Y7BKwkJU0<|fYYtT81R~)9*a0dd*7d1hh)7?qai;!t8@?rFxN<x=D7-E2d^*Xb+LaUwE2I1Nsz#dO<U1O)Uqu{y4F@z?r8tCwgZvq<->~z2WO@6y5M7r^t4TOS<o7mx2egGAx)z%A7hbVK*wd?S3MTsh+7ag{7K>?l_778_{aCZAO2DQ+={P5es=hy>>{h)F9M(p)G2%I`4#d+=&HqBE`2CYrNp2(90bwqdrXaRoE>O&{b8l$17$|8wR-s-mEABlj3hXf91!F^*llj*yo@sv^BP6qI@NGe$k&m=%IW7WgTavwh(V+l?vd%{B#K_D`@<};>QLK<fe;<TiNFl3yK2}=9=$s|P{V9g8_=NjHaX`KgY5yPOdCWOb^nLUxuSK{?fD+=+Vp<F`k^Kc>H4i>b%=K_M3co3P;$xyfs{(b3SR&`Ua+ISC-c5g&F%$xj@ppa|J>mS<O-q9nmx<$*tK?Kx3OV*_<?=<dHq;?X8co-KzqNwTIBR*l&(LEbM8J6Eyt|0U=>Rw=%bYy(P?JclorA?%A_7W9Z*=1JHTN<LX^F>)I*w-Z+&c}VfnQa&ak*Z|2=xFR}YejW+}D15OC;T0L!Ps8y)d$pZ2I!4fx<C1ACOph?|~Ox$ZQ3>`(=il9(vmq*D^?lp$h!wYJ9E--pVPc`1<+APjR@M0ic4>+;UsLTGnkpGexs#rQIgQr{98v0@!qo}p?Xu}7e)Az)Z58?$lY?;G4TqYz&YZyZ2r8g8+UQmFbkIBE1=(lyyMefH59C0VcI<Zmzd$^KovfV%AJ3PUjk`)JJQFxvvt0m^!;^oT0%Vy4>qeIIEQnJ)^{skoHI-GY8MO3gHlPEKzDyoC)5c2y`0L?WI7t8j)dfCn}(Gkdaayu_&Ra$#Z=1SZi|Z&u?6xzLDY#&H<m3^H8AF*S%g3&TQf;dmr-J%N>WStZ6yR0k^BtF&R|>X?=Ub}ek-Lw7o2Bx(Y@k@TFN<~1>f*r(jApNpu&*?&mvZ&<V$CN5PX^M!&BIh;6x-zeF^^6fRa;%v1}Ds;7+T0TsQJ#h_JLV!clm<6x_yF>dX5SapQ9pr>z)p-Gl$5HV#qIarLG+56s?iJFX8`qhLn`rur`gr={pDF%hTDwOaI*hp?i-62|gOTZx?eXGQ(1ma>{wt~&T)<@GJgl)T5<Vv^{9<+7#Ye1o?7%+pHB+GnrY)s>X{go_GaK0m5@%b5XWZ)w_du`k#D}2=3)jDqJ<=a6Ti`G5|D}^{#BHAxDKl~z@!pu_(z3&ku|5z1h!<h@OW5zUIeddm#jFV-0p82DNCBBDjTD+^^)!B#+bMGDiQU3e-15dm1+BsGYMQ4u8B|ZckKxQ4^RuFbl%M<6P*OTXW%#<D6)erCpra@jhN?gQT7-Qs7sE-MZ62jE6Zia#t^UIeIdPpmwAlcCe}?>Znfc0SA#_}slXPrr@z!|w1}6=WmtQV_iM5{;BvO(#k=g5jEigKJU1tr<>?QkkF}|V3Y%a&zWCz<QSaVcM8hDQuak*^;nO&ql&8EQL=!bCu1}y`Zc>?I-xtVbRe}%g=5!wls;Vpi1^o6W`m>mx@B%4$o(OhZ;wc)M#pW9!)Xp`xxF_s5+8^nB}j%jU<?f{zs4Lu;GyKe=>rn+q!@AkJZzUt$Am3`Ug8Qj~X`z;AdK(TKO0t-f+*CF584*>XG`f2mUZK_rL-pt*IUIioUmi=e#5`umM;8ka&5E*fEQ42m320!W<c>ASjgR9$kNa8h{v$)`|f{X6$t<CP5IcHJ(wt8Sy()0Rap%R&;A@T+YaRzeXW;FumcD3JJjs^4ITi~&ksc?PPmsEzq8Q{dID5iRVU@~ItFJ`VO3bd9_t<86)#pLs0^bX#Yj9fB0FKP$ChQ@gSviOfJ1iq=oR7G=7k9Sv;+((t^d7g3cCh`IvW*M<@lw=>>r|XRaa8Q<LNW~@mi1l;}`pu}UE3j#(QE^@|-BY{A1Zw~d!w4&{n?ouFeq@cv7bu=1#vdc7zhNbmlg(NRG^9&?Tvm-M;Uzvp(e!K1W#<laPCjs&UL*92<Az$vJMPf$F0C7u;S#p0ZdsQ6Yj_p%bA`X!fM!$q<cRL}znTRwR3@@RvnHxSX8!=bRhnf#lY|ezOcTf~69L`$KQ+89y(3L|d6C9?GJ@4+Zw5wJpswa&YI*$e$hyQ3Hu4|fanr-l1q`xs9Qp5Xa_P$3qwZC?yz!zAF%Zcp=OC?2w?XhGIVNgd?2Z31u#q!SX3S`nYPNsDQH8a`;tzarR}*Q@84(A0sgYoPL>TJW-;6V20p>UOC?MQwGdB?-U}_I{MQMc5Typpf7_?oZ7jh~GBEBKPJrsszGa80~7;eTQtwdd|CCd|nb%gSrMoOV^koUE;V?Kso3(!b^!&%E{vf0(yW1b{=zGP_6!5q*+_z7hZ4*cNT=>~qj7%+tm9%+5nR2v!sOski?=%5a635;B&IIj)FCh3JP71ZFQ)S~|;ktdC9?O)&h!<i(!e%!P5Hz+H$5cq<55lXrKsFa}nUtXKVW^nJI6YIeq9BFu-x40$Z5H0w_?AG*+10~ybsD)KQV;&xwRi!u3Yu5{5k#C}X8%>x?;cWJsiq9I?N-T}1$TO6-BpyvrNRWplz^4VwkhTOZe%!}&j6H}@B#B?Ppv-t~<8pwg3Mi%ou<f$w%`LlYz}T%nEui#@bJrMDs-<w21n?h>1T!pP`+0jPau*QN|8yNjAQv+Y#gIwGC{e;rS82!HVTiI6j(JYpWnA2~+_<}M%#nlEYKqJdwF;J9;Nx!4K&Q1dY~6YAb{NA|bAP8l>0j}6DGUwm-C*V~GWI1S)ZL_5slOr^^kkNrCZ!}oLc1B+8b>60rgkY40@roQitey%Rbj_5s=58FD~pv=EP%8>R#Sp2gvey5)~^8)ib!T@(Q$oF0E01b*gkbGgtY}uEUUKHT&*M-A726zjw%)jK!-7OdtS|X<oVe+_pRsEF`e1jd=-3~%dmK!;a9&|L1&$`*FhF?48+7n4ROxZ^(d7MLewAa-WA$y4979pm*l$3W))Gb-9T!Z!9Y>y6=rWDRMXm9=KI2M_j01ahQ=%<`lDl0<!=6-A8WJ@fieCD0nRrF&yVE5C*!dBwRCksaV&eswY<~xE#d|z4qPYiJ3SzR7dxXcIvM7{>e3Gf68Tcv5t0|2f1}f0%52g;pkpDAG3GGQ3mMpP5WOg4^VE`qMUeob8)eImw=6p|dUZ{!IC?P02=%bmJe;xH$O*ovgf*zNN8mW}{Pnf<w7PQX1=QNU$5gt|ISGk7ax5>6+>eyN-3)gQin-iIPj{BxV&RP5s$kC-5eqsRQ2;VF4Stmz`DXOJ_wyr%7jO|1-qx_9AhJF{BWa?GuL}#n3k28tye(U@t~#V==wyc`C2>!rvc)?zh{J^P553<}8fA+J?#2U`$BXVV8QJARgs-Szu>`N#w@ynsx)M;j<Q`adnQFhMv9g0rISx}GV%^l#Jn)AK|KnGwdUzO$Au)V5Pl_6gCHfBrT{}Jo!zW^EC~yL@_i{-h3q<fc{a+iw#<hP0>A;!(0#A+0ZHc*H00h~cE*paQCM0lPT;G}jwTKx5#!`TuXR6myUG5HZ!#4hRuDcM`A`y{+4U3vvWv))uK!99;*Dqf?dBj~&J&rM-;<i#}!4?i-h2mAZA5V#X_acH^3!JI$B6nMhXsXoeRSHM%MbT5kBfenH54Ve0d7@?hzzQPzmC<|=r^m8e)l6Hg7PV=l8_|v-BE3Koi@$+I5#-JCo82yrqN!_Jfl}n(znV?r_&9PM=)Cqvq49Rby`aJEF9_^I(225gB9oXWmjyMyr?@UM*mPlwXSxBJ8d)1KPqa|RM3Uc-7hEZLS_5VhDHg7v2sLp4S^d}3gd8g6A(f0#mOTv_P~6k=Sy9=4(G{$vLV%I_m}MCw4d|L+w#8So9Tai84gK-JNoNDGAn4FR0!p4%j*}qQfw2<WV@LS@%*~~f(XQ)JikO-nrKX!d>WH-I-K}3-s@Y7}tnB)-fs9>2^=)g#%)(8)sJ1{QokW}Gp#-+_vT506oBI)?5ORcNizqDwK}<{zy#;@qM#hDC;W0WP=|MBjg}CvT)IJVlFG9m;dmXx<0CbstGZqYJP`Y>1S>|<;V+chVn~rM1b738c@gNlgEi*JVM0~@Y0VFAn(JTKO<HXigt3<eTlmSB#!r3{A#ncx{B-(O6nt5>Sxh9wMNjjDz;egLs_(V&i@NgJD$%u~9D~(nFK7ipP6wplBzRibg?Q6LcbWhAV4R;1f(_Z`*FOqs$JnU6uhp#XFjiXo5;PP!zI8c-&i94MWfEOpzZ|UiF(eR3y84TnJ*^kSk`R5JJmTco~{7pXt^EeAAAttLVK!CeJb;C!#KbE}Q+8Cc$|4aJ&v=JgTFF&%rZOXIMhoRE`g*xw3lLgH=UezXC)da8WD85j`mDr1<!iHQd`@bBo%ZJM~j(%d^>=E*7AxMRODS|OiVK^%TJ(gLr?0mzy^D5N0ovFZwhxh>=g0n)l;PeA@W8*zX2Pm`;Mjen%;#g@%XfL#pOCf<9!p|@G0uUnhxjEtatniIRbg>SFMY=E%4r>e|RXbTd9zHo5vrsgl<D>>@v7A)LQ+K(SNqzDNq?}3;k(!J`X`iM>B_|=xQ=SZIq^I+)ENmk+pKGwBoT2>|E*S&V#H-d6jq1&2CDG6Xix2YfO(u&-`@EIJU<v{FD>@2twTZFB>3FB9k6N~s=Mz=abgLe!#7RJ(H<iZy9vSi)pLzFMnB=LLyn|r|?RZY6UczyFs~}}OuW9~sbvxTHNvtt?R+BR2>^v-7xZ`ml6j!1iDz5UOow!7>E{87mP>7#H%Qn^Il~4H)Gp<nw1uNxJB)-DmkQE>|$)sO|1~3_{HW+*!!Yh4-j4Y|QOhmW<=Pa`);gfKU2g+|{bQ70PD}lyf|Ji~3^8T|Agw<jbzE2y;pSmCHs3Ig8p_RD-vb{7^@)#_shlj?T(C{ip16}8N00|{=2>M{%u|<p#gW>0!v@6lAcZ|_-iiNhGB#K95zze1Z1^#sj*MO1+JYE5IYBKXRK*W)W$7zCx4ew3hltEj<wNY+L%N)NV$OjD5@zmUH-juY2CC1)i7Psiud8(bj%N4H^$hb<DKOXoE82n2!iy5LfUy_W897XQ)a->=1+w&M%V;kxc?9oz9Xao@Hsfr^dQI=OO;6<SJnoKQgv#Nh!q_8K(=oaj2S8ti*hDb7m7m128Gb_@*KEmw`8HDEKE(((<<t@Rgag6SKc$bALw6yiw(VEg+Ie`t!ZDZ1<{AvzNp`DnueU=IDoaaKd=d#9)&|DL7(Rd4Y#+KU<&JFSVPHH~%Q^z$&pfXP&B5-cV;KZEVq)~tO?5K9Cx_v?E3>!d#S=}IkSp`niF+vns(l$1>D7)JCf5u`~f*{d9$CzL9dP&qL=C4?9^^xC1`t0)<S+J}*dfASi_M2G0U~(OV2BR-1M3ZVCkaQA}er^mZp)idakpa%{_TW`HE4ZQy$ZZ7O@)T8|rt_Qh0^qDNu%J;xG<1M4F-w|AT@>F^QJiId?*+1JM9L~3;W-&t1|WESF_a2hWCuhuO?#n9ynYXZ`bJhqyAhfVgx7dfOocy_2!jua75)R`MlofISQEC?&V{37tPzJP*UDMz<A@srX15}Jt<@O{LBXi!9g68p>@Ws<s~$6yE#*~4Na#%%ARY<+rCqov@#}ZV1Dv#zAE4E$v>Zr`x36TQ6>NXy@tcs+VRSBG4S~G=b?3PJj<>aqb&TTMnQ{qCJUU?T7uZWYC&$CxGnuF*&g%`EWtR@R@n_vKNcJ+LobQ2)y(FV@CxP-|PpgvlwW<S50{H46CG{vU!3-D3X@lsHO0PrFi9xvWH;u4=-2g{E|8<D^=fa~MGmn4%R#1bbW65y51z3S_WF)ZMU{kJr70p6_an|ktRK=vth?G1eu?LW-Oe<++PRD2tj{3Rk{Z}e_vOv(hMyMCiDlcQ9ZrC`anr+5l2w)2{%KQul#~V+?kx<w+KF_$?LVZ?0lF%HeqVhMiOaLGb?)>i)VUGAw$<DyVK{4l&avR`x_lwxY4O{))Te^E|lK>y`HsF(3dNFL$dmzGu7N>>R3rGPKMV{`^@FJEj>zPb<0@qoq$=DU@=3P%KB^^QhWy-`ILgV;$YH41~gys$SN&-+4DzmG4sBKWnprD-nb&YCl^dL7ls&OF3183G?6Y%)^Uh-`m)L`(%{0g|8&nG!SgyJP1Eb2f<c)kCSh|7gq2qD+Y#ak*}UL59sOl%p936mXDc##-~iP&4;en(>kqG4@n1%sgZ8Rbu`xflw=bx0u5b(sa{$M78nR|^rEZ~(0Ry=1MYSZpkf_!>l863SN41JsVT1>2d1j!c2TckCV%(X6s5*}Cd1yiSX=RBs$H*zE6A9E<FTLyE&<<u7O;s=|j8vH>Ae->rj-olzcgW(@+O$nhO&a>W6mEzZJyWXg<n9(`Qb7{DZNhGp!8Nb24cbZ&`Y>GrelXoYpttrng-|C(nccD-d_V^vXQR>ffI0GKMika_7w!u8EIKJ}P1D*~#LSQ>b)L~iZQ_<+AZ0u~uIZ~WS|H4^kEG|sh%nOG<M%2il4T$*47woCbBpQ)Zr?ytZ1mvuDrmqpo(XsXlpwBPNI8Wj|hY19euVa6%dr0waO!)jV*zV<N8l0!%(*&gz!qg>AiYG11bAafo1Qd!vV%Q;2L5W_`w=>>k4f_=&k7M!fV`1B#1_jSy{T<pcLu*{xlFn6QY!>TUGwjXGk5_vH?8wE`qgu|0H7>*%eq$UhCduw@EOe+jXL)OHGr)d_6as(-*I9Y_$8R9q2MROzfJFi+QcM1}$lTxpvq<g5LrG5ol46YbZZaeILQ%Po>*w?HN=V*#4H1QvhM<L~u*wYM*fVD62IMMAM8WChjAA!?b$tAZ1*eMb7KG07#R3QLUcMoG5T2s{j3U-w`4l6P^RQP>X!Lih>GJk{+c&%`R$d$zdLH2F2>Tu$ju{=>6zQ?cnb%VGzlLhZ`-_vY@4_PR5Jewk;I}7nWq)GWG{zyI_1kA`)b8<>^&x}lo2B*T36TBT6X?Y!vjsb-6DC~3&O~h=h<tM3q6iG-~H_Woaz!5Y!I?b;)>R^3qU;d@EbV*YfH^*e9#TJvpyqWK(H6wkT=3UuCBun)Vmcx?2#xX1;RAy=jogIdGU328l2fuMbEGI9moG8ZM|MF8@&P=4~b>ol03HpxSF#e%hFz8&k=qbQjkDxD6hHJf30X+2rLvR+cmQ8<r;{{3z2pP-is2Y;FrqyK=8#PLR%dy3H_w7wrdiYw`3JpHDdZd_Zg3KIKN?G8D&+o;TIo>~Ofi6)0oH1QVuM431Ppa2Rv!i@xeJ4owN`yZEN(WCtDgQ}N(v>@M$`p+_`oO8Z`fc!(f1{GbF|iM_aqWi)B35!$L+XgtE_m^P=uwXrE}$xCiTqrgcZ`u*6|X%jl)g&?4yjgt-muTiORN~Xn0ghKY!H^n^F8}ONVVraAZlgAIqpI0Nnf^5UO-GDZB^J&mFJ&F66^;+!yAYx#+2up4JLJUYI3$~?3?}%=)P{vN0U^}%nnTY3N_;^6y;ljO80LHa5?nOyLA|R3w6XbpSz2`F!kRMaPQ4H^05L%9Q?I^XWPqU1Dr@jfoN{#F~s4ul<j6ZXOd;^ffD~bG&-VpR#|-{;dW-EeA4#WAz?&@z`sW=p`@Q(F;UtW1!!h4^;Bj#4@Wl=mi}rzV&6BjCkUF-7;V+a128H*w6!c3&ZNV!%hoKz&n3mW46SNEsGwA=G(A8F1||EE4JIIsTYy!HhvsS@XNeDQTJ-O`D;neV>Q#9yOKIi}&_PB&s+G8uXrizuMqaz5!5v&YjfMkc?fX?I1&1iFMbX{UOjwvUXN=iD4dYM_{S3r=6#@?KFo868z7HVyq57?3^L$5<8)-29`z6y^kKz2JW=xU-)xKo*p=t&Wyu%}(z(P^U!+Wtd`N1!hj~C=qDpAGZ3WZV|Ag-7X)-{v~h9R?PxFRZmH04g!f6diIQUr}R^iiK1#Rv<+7i;eNo<>M>Ak5CQg}xFvRC}vw8yGi8taKsZChpA--|0+#KZS;YHFLSaXldwY9kDSsA7<sp5@TUS#*}UDc|3aTp8{Vq9YdxK(ETgn!RNS(uy_A=OmV(9&9uI8BP);a8v}9Ib;&p?UY1H17+c(6$?Ph6kDGRz&_0dP(pM>lr58IEOtF%0!}jBIq{d|H)0ti*1|o|u8#oN!0TGIg{KD*>k&JBNXkf1<pLEIN&e8EigKZwgKBtU;_NQA=MqW-Y>N&#yHI{vt7T6e92$;aXXN$>_&$2L&pV^{!kd+Jq!u&wD9Q*)BAcH3)03|>0&jT?cFOa#Vqs1x|0@xpjamQaa>b^mQVGch~Brx!_{@AT!phNb3P(Q&HG~<$4WG*9y*8eQn2&28utx4Yz{|pm?mU_O4v=)5KIeZ)G0G7gGS>O%skP1bd!NUqb9y~lu>05-rCbKB5S&YCWEU+vd2{o{RA{wsPvwp&Ku~@`yc2qq1By_GOg#68xfgd7&=>f7vVevA~tL#vY?fm{J)Bimm>kS629!LR3Rg;GHv`yezjSJF@j47&5zl6fR8D7e|bym%*&u3a{{($iw7%aJ7Z6Q@~aRSTgaGStXd=BQAz#=nofThZ-9!sxu;>*`{DqDQe6~F@^ar$4wF8Op<8L_P3e4iGYv&x-!=g%cfRNe!s%S;TLp%FVo*X!5Z20o0=XDA&UP1W~i*>KDG;qNdYh`pgljK0_gzWnGE(cvs&wy0mj?LFnV73iSwl0&8wQ1#}09d3fdVUOYOvs;$Ygk`NwMOR{P7_Vpev2$2~mgF~7EPz7>B+&Z6n1<gmlh!*Ams`wav$?`^^&%sI5BV=|yX^<6L)=5akUYMUFmr%+T1oO9Q5AzzgH$=lMg1?0)_1W_#EGqAo@fY?8SS)e48kqTLOs~xQRV4Pq<^~eyxGLppAyIRFmNT5NyQG1e5lHmSF#}=#ssM6=ejOLBo)3txdwiF>CWjB$1KUzo=_#4+E~Nc7+(It>xD>@_scP(Ab~2?aMOA$r9r_^Bx|Qq@Yd9t?_tRQ=dq)6^N^;?ut<j#KacC+y#)s8S{;-!2fW~eo`#PoDR2~oLitAFx~NK4`WY=V08rEaVF6%-s6GHYUZJIgq=Oj{(2R%Bo&HHASj(f@-gF7S9ggHc4oKbDE=KDWR_|5h=Z{fh;Lgyjkmh(-hE$qvRJ6{El|(s;l<YQJ$FJKEvLfXQe-cvwfPq;V07M9lIsgG4*j=077#3adN*GSj50{60CIGMls}-j+Qsa%y%RW>y0Tk;)(-RA!Yu*EFg2Fz5&>5y1sbUpM=sDV!O7qnc7|&8PcA-zUoxW-jgWOX?){I;df{E}l%<w#On?ZOqa*TxMGJbT%Si3<?C}@{uI_BR`(7O{(58wA2JT*O=Fga{yFpBN2vrw<HB}~JGL@K2CvxzLE3;l^cTciY}zlb|f0bTGYz6e?^R!NwkMLoYgc}f)PZaVcJ#fB#PnhGT{wiQx)PKS_EhMGgT(yGUawl?fW$99}UPF|omnB(+e1vB>%N#5$*!tRn&7kBNcw{yO1*7h2zie84HT(N}8)!zwt3=@5~9)2W?US9buEg8{%YC{uBNNxg7Eh5I~15RiPoEW$YVc`Z79u7?J=FH3#M-NT#0q|6d_nP7UV<HX043yJrlv*xG!R}c>=0O{%K(!H<(=hlY-mTi&u|u#Ga(-fx4K_4RGr?5r<#v{xRQPa%lE_lxy9B=I4b4d{v`EbD=V(JBA;(Fs==CA*NgB#@o*t(Q^~K}I1T+G*fXr(O8Gj-t4CUoUKUJ%?5!#6H5r(azW#^vEJ2zj|`RnTtwQAOORe+pkA#o7!G<NM$U}{0sLvXG81o28W@|_`*>0?)G#$aG&bShZB+K%cmWyRKUZ_Q`yu;y1Y>Iaj;2xawf+8ctkgoMu`%RS{Uml2=F;L>9x+l0QUoyK(r3o#r?CZ>q{Ih}9_m<>PNLjigM2L3n~enr+Je=w5*n4u}g*Cd&29F4LEkmae%KB1PYcGA^WLf_w7P>GMCW8>~lqe|ld0A!C2RH7YG6?rloM7?c<S|!Q0-+QQ*KDmZ2{NI&~MkW+pI0uJtVCWaY2o2Ob;0Vx|xjvD0T6mm6%8x81>aSQ9yfL5t0*0539FgOYMAIlL8E~pqZL9-DKCP^Z8`ES3)9=Lx0t$Dds)=h)sf-$8il``Xt+L?rtSXu8te-6HO!1X%%ro>2aD3c$tRsKAc<;BY9$-5Iyjt=$|GM2?#8xV%NE)hhKt56YIOp(s##+v||DHLkt1}~DdO(@Zd_%9esj}Tz3<$`IMuav1ZhBLw>Gs_Y0x(jzS;*O2NkPde?)<dOIzo9<XR2<0EQc0qD?1DUV=`D2HcEdD8(n_A{DRl<spVWBieKj?4x@E}sM7L6J`aW(zb<OKm*;<d*_X4sNO$&!O0C%!&wvGz)*7o){nQMCZTSV^p7EfOX8BUb_&FeJUT0dU=_@Q}GGt3oVquCz+`#yQ(<!9Er!$G+H7Hi4F6Ff~iWN*(ejV5XY(Wr7!$i0ju^=WO!RZ<lf&!Snw^;ucL#q^JtyM={tj&Gcm9Ro7s7)*UJ29wsA+A50z8_@+B$ZoC1U_vEGLXRZRQtnE{&;~sE6oJyP2?hNW-KLH!;=C8AKxaHx>|jv?95W)jmr{BCQcv=f?$(JV#b%WmJ1~|2o@bVwet=4s*ouoh1v@`RqPHP)s|CQl>@W<E>BXzuqh1}2>2pHWyT7h9oSjjxfSXyGePz-j0kUJ2EMvLWpk`3Tq)j0QfrzUi4*fr?50QsAvQBGCe&eEo}P|c?x&X;5E&{j_Tp`lR}9zwvvp>|e#J-K?4Rg~8|FK9Byodv(fke7wW^X;`j(GP<vDn!Lx{rdQb^8=Y;b_qxb5VSq$6iW(}(e7(A@JF$akDb2Kh4sZv789P+DaD8uavxAXAc&hE0S#(vtErdC{|8n5VRI{-(0aCP7Ku_0}PhuW*H^iHECd_9^L01u^@7Yc;DRd}=Jg4#IMl;w=_>;#J$j__LKcMI~KWfNOnn=#KF}ImTsYLD`M1Q05eRKy9Pw%g^>SqlE+Hg957Ta4JO5l4?2tUp%NvqIMdT4wRU=+l)YEH?t<TxenK2Wu#V{u=_;toyTOkIA9auCtDd(%9K({kx}m4#1T)@Up&A+9>yTk0&4<^0u6MbBJ&Y}Ua1Sl;lqrf!bCJ>J}0k)GZRy$I1DNj`Zy7~Y^o=05hH4v7J%s?#3cRVNFJV4Z=n#zT`EFG(Q=hanv9@)GIL!RRke%FU|c>jBBHq(__VNOEK_AtJxsK8F7qLA9ZQ}kys(Yi4_I1Q=QE~pG)+68iBKVJXf!rfw|IFzm@qM-fCiz_0R)H<8yp-O9UVfr^@{*b%ZaAzzfS0iz`zA!!~hKgKuJk+RgW0tOiv*bqd=OD)AobWX?`#PY?!c`8JpfjO{@Q^LRa$nR_pV>9fcERsZbdW6ba^eec#NV{w)H06aGHPtht+a$|_i}8DF1($#knN68*#%;}F6GD@^SYxkTE?IqAxXu+8P+;UVJK^-j|@5*Z=T0%D<Zi8NHOS=VRuAKR@x{T$B*ZnjyoTM}XxPD9L-m&MnXIcs|3ofc=|_BwA{*Cgg)=dYEN&)=RElNFN^DOoU_iM3|JL=r=h8pALYs*}M49BIlxal!;8#Kf+q9)NJ-b6rhD0wmHW1PKMpHL)ubC`nA7u+NDWl~GBqZ~_Mzzzs*vb8dCY2tKejJRUe5JV1^fxWWb(h~U`J$Z&NIZahPR6`4W?9jqWBg%{v=VwA+RQG$RF9uqCj<Rsk)B;pbxM7NI%;i@avRfx(68E{YmSt_7Q1vGWEKs>aDvi!Ubri-K8WZ0QxY(3SDyf?X_l=5>EG@`+Q@<FAfQc4skqscFo{flLaZX?hD)$vt%Oz=PLPK141Agj(ID!-SFME0_cd`(()HKTM-H)@juE0Tlz%rNKaT<fa*2`5D$gRUPC3lU*(T_M)~C#y&njFcJqW^F-M7kW7vWzve3RBEvj4-~f1TFp<WfMq?wG;E+My{=J~TqPP1@VF`#$Am&7j>II?3si97c`qm}gasye;Njb;Lc&;BSpFi!qlL)UB~3nl$>P5|FVwb;d9>e^8am_1t$FM8;<IuY{<Cejpm)a5zXm$x&ThOnZxb!OF3y+2QYNZWc(cc~doxz^maz<N4CxhO{G5z+=_nN$Q0Bu_QUwWwUwh9xxO-i$cf-nisL*#aGLl!>ZZmca#)X>fWkl9zT-XcUMX~cb%qHlfuQt|nhVu5t?&nXh=JYh%7M`fut#4q=VUVawL~#c5!;IZPO@?>07k0<Zh3=jGx;C!aYwh2dHS1|@yT5KXx*XOUzM+LjM&w~Vn2`ZFzq6f<^T_;w$s*+ajtd73-=@2#oT7qCxmCE^t}(t^>?P9<?Rd6bJGL<78^~IKRLj$ad-i4G^9<(vJB+H5+$`K))ASMkDs+g!Jor>sU|fmr;=HP_kiq!e{ETVj_YMzykn^~)$YGAdX6)4hq|rNSf7_RDoqIf-7S&l<Io}a#v}JY!OHqYT+bB;#bqXs*2B*V;Fn;#6-S@rRpvMwoerpcY-sU`=WX^!9Pu%tzjQcjPxz-D`t;H~tHJLDVI+U0;nE#Biald4rd=BhzyXv$JGSar)PIAoGz2pauWZM|Xhoy0F=vM#RlkdB&R4cwz{rFd#wH<eROxJ>!{PtY&*ot!{F<q@Vj!u<xpURLRblT2udBs&lSy^f!3zZhKR$8c9_m2N*OUMke3U&%}y*pv^Z4KQ!`zqiTnboS>^NPpFq<zqC4mz}6Lu1pjeW|QlpI-Ne3;T!bMWg<FSb}6?#K9rMC}q#0u8O*@Y#>u|G}2GDfS^cW`Ecv&8bR5du6}1ZDwAOqE9FX++l~rCh3*^nf3pXZaqes8q;i=PYaee=B#h;P;W8*lM2%#@VUgLAOT=Lz8l7xtfZ&7(R(QbA{qC-<7FL*=1#fWwS-$D^+lmz#LFcm5wp_!w-~A{g3)TZOz)-;?LyNPfe`~s1S4heg97cGPk%>u&NNbGFo9kBhF*iD^wF0)M?y+lrBOw$_0-z9s1S_=VlP&k25x$W(-gfN@B53c+igC^1U3B-^;xb}dm}}p+`j(^l5MtVIe{GDQQZj2XC89z|J~+orlpx8dm|!K?RiY|!xmHTa)hY*^VCvbAUq%QahKpd!ST2KcnV!EETQaItDy3W|M5=hPvh0GDNJwawNOGkaL-ZuQVAMzVa?GKH5ic$)Db{6Ty<k+Pq(p<MsdZ6G>F-jCwUWXpcV%WK<tm9xDY<f8+*6E_i;S^?dDRFCcjX1Pe975LeY;XJB}Kg}l@ZV+LSoxZGZv_^wKAdx0+A+C^FXpZ^H_^&dY$A-G876ipaCPJB9l)WXd1DAut9Fkl(BF7T8U#A5@Xpw4FuvO+24~7$uzaN5AL%h<3-8jeX(Q3KpBNxT*d0O(yO;0x70k9|LMDX?$CW1x^>^D(S2u(-Qe?N(LvU|^hRdAR3CFvV*VI1E3@BR<&X?!_f0zvdo=m=^e({kzI$VJtg9p`%CyIa%ia{SrW%LN?lN(#k6Mqf>8@^CzR7sbdh|Tc=lX1=y63gd=x`wSPOOicvABk<a7vNQ%%8vUJVVZJviHlc>SB8~dVA12uJhOO2A0UllGDPAB_@Nm`8y={#i`f#_1`jvt$TvrxOLyQV4OmZx*Yc3I7T&?{9lD{m6xL}A=Ai%6>yRvEteLj&#DZ+*L9UyKlwe>e{lIdRk+*np+DFjeEuAF_d)1S-S4_a@$rFDQjMhNbf%}V*%&c>#^iX~@POb5(b>=d5!-D;evYAo@83b^@j=$#f8OX|jKAv~!q^(mcl`N&<YwM~_u4bNJO0G9W`Z0M+kSsUMn|JV0z`=qAD7>M_g%Z+YmKqtK1Zkyo&Qy#TD<GLAMEAm>)enx9(@kqOXqzJKSm&pVh!+!n0^CxOs+M@00n4lXgV|-jt-j*jf;eI`KvZ>=Jj2;u5l~e=<mU&?tN^y>SE*vondT#-`an>{X1pl26^MWU7$;^e6qi7I&E2nj$%h#!%ITfl$4LJgy|dwOx`&lgQKHk>JG1yhNA-qbD034L4an1!_#r1SLND>IbDnd^1=w2rkwJ^FbwI^GF_L+jan`pHInIqxwz}1+B4m%|7O7~72)|XVq?+(F>&y)p;2Nwzyso<0fDQ5*1)oIxv-B5iRPYF#3=Q53|)K0cmR1ROuu<-?VNMmeit^l$-XTIl8#x7)N56yfTV!H3+K%-PN=F9;UpnBImx^*YjSl@b+B!)-DyDbMB~sI#X)<sl|=SMMCAu#Cl+<trX)vABEGOpE-*;25}%I~@vEn-q)MeY0ELn5#5RXYHQ<uEs5UWD`(PQunC5|qtm@*uRlBYa>f%PB9ECneE~5}g8~7N>k36A1vW>EhCXw!hArN*+AxXJXLOS{{abMk~Vnj6N?Xv%CyBJQt{FBv@5RuXaPAz_}^KF5i+epp)?V`37n=W@#juvcv+Scseptt_ihHYV;Pz>8f7^{)RNwVnrn!kHB>JjU=s1BTOtaMg8wkral1Jh6d92k)Z1TuL@oTj0u@2<hszApn3((4lmwIUlxksy8*Chg$5x6=;cT$`NqDQ5K1Jyi?Ks8++&I-F6$3K(6NM9_>0Sll(uBKJ+|AB$k32f%J+o}hVxq|*)wqOTflcBh?%a9P3*ih@%LYL3cLFQ5VNlhLoM?-AFAZ?v@WuX9PxGj5}<0U=Kf2foNhDu9`y>@LS83h;4?%{GPIazmPn{ZuyNs^}NI*1Meg4jqDbC7iw47Nq)Iv@_!PbQWzeBJTdl1KIfw7{Ct30{D(UUHqksUo2P2=pRR{xcK1t?&UZEbC462Je4438c$R#C&^%l;_Wcl&S{~5l=rU*9^oSV^CN19Uc}AE!JDf0^&Z}wK@q3iAFF6Hds=g|7b`-mRaXOne5c<eJfJP>PFWRY*12CvS<U_MJ)6i<Z%!D|k18_T^>Ajyce*HKhwc?%kYq39feVw|pUhdJ&n?GsY>_4DU5!`FY`cvV1gy8nzfy_{RE3)aN*1QEiu%9yYFi7;UOVo(CB>W^>;C6zoLN^{v<&OvM(?I#Ijs0?4t6fo+TpSgpc&8s(q-Yx^OItoLr#KWn-nxI&1?iX2uhVAARG+w7qowi8g(#@9|e~i9J=pFN0f}xfBg(Bdv|C(3N;|<yn){{1>w3}p?A_z<&9QD*y}~zXvWswv2cjBv>TN@!~tvzh+-6Y$MJ$z3`HEFfJLWa!hGn{sftDtC#S^S6UrX8m^LSDk!+CIzI16r)Z4Kk=3I2zFna@!J4#pVqEAVDND5e$Yz)W^258T73qSzsBqwx24!h$N@z*nTy%=TUT2JW%jyOo0%!yze>n9%L6T6*Vl8IX>Np5UH?izCp2^lqMyiuYCjW({q%vzdcM$)4B!jKi*T5j8KxZ5OMgQYz(MtFhB9CG>{W1s|5_wI~%PXlv$SSnjjswOK9A%p$NNl=?^F)ag|B|?&C3+04nSVT6T+Du=~#nX+5bDOX|Ue>=~fUoxq*?>pmjo~I9%8wxI8h$Y82BZ>myf<;G!QFo8QlN~XZkGMG*vp}_%cZj<;X`B^WqRsF{O$}zT2#3pS<-a^FfgA47+f6H`{ZYzhA^jDu`Y;7Oa6Lm%)@nE?Vp~RH*f=TcXuZA0ZqW30Y}G@qp@-VdPcVVLD}u{fenf4-HEw7YJUU*QZ^{l{eB4TyHt*P$hvRVYF*OS#Ii6M5)SG~6Bq}gz)<_2i{OaL?Z6?kNaJe7jRkmfao5>tgDnlEIO@8U=#1+8dkDejye=O!@aM7MUQa>L)pIP^4;@zNudj0av*Ut>o!B{drCy9h<$Bf*LoY)3Bd!@5>1wa$vh)$p*+HArtut#q<uc}uCZ{RkLj<V5KW8ndSkDv@GS&eR6FKCQ4vr}mO;`DwB2PPGxm=ZP<2=>D=0yIf!0EY3qhX_+LeZ{E??7aVtfM~Ez^@0!RAkpAo9J*^AVjHIk-@7WYuepei`H1jT2+6R{W2|HGJM#TBw80PkT1b-4mcwHYqRWm&L^k%Dj}<K2BMI{Z&`$a1!X2Y0wrvHg)jl?n^SVOLZ|VQozEAQBFG0wtE+P}E=?{IHBpTSueH;N4{q&z3cJiEkHf9^m*xAtoBvEh;aO2ReBLR4H{xX(D=sg(A!*Y5@hLGw7{Ck(sF2Z&1$%A&6i|%qwawt%a_a?8r0)h+`&R6#?^nUqMxX6?fDSVdtzO6@(n8V0rLA5>`ed$wcnE0_Iwq%q(X4Fu5-$)DCw*$0Fry?tt7CN=gm$*TbNe<fy-;7JK2#0h9eOVl>>~$BEoq#pX~1UfA%+Du1bYzX&L2+jQAEMW3V=egKsTLrUlVD@kQzUPxZRjb^2SUQ^@fOR4B@)+>rg6aA6SL4qUmOcu*#h%T}9}w%jnDWuqw*;9?3sPk>xb9NZ1d##*(B_LX}W-9nebP5K%zKdT!_*`J03(>~d0hiEep#FQb9vKg*i~ALE`3wVHLkKJw6x%uioR$jZoWfId>t{ws;>EXtJv2EAI5MXkDTm&e-q1}M?3sPGJ=m+OB!R;UaxGt_b)lmH7)0;6FMZA@ubQbM>NRAB9<80-R>jN;V}*cO_WHA)r6_A0yVfZu8;NUh$oxrqZWT~^*Ur%F<KpMx+WN%?yVtJ6b880G{utPpA8oS)waXcV)*j1gq`XUAS*V}`TnL!=%PWmBf^RRtR*4=~8Jit+2}=D=tV>t2Sf?^mcWHJNyWJLI$dZHDyOQ)CX_lelxG7tPWO;%};vei2^G7F(vAfMH17-UH0Re4crYkh2e>hJJD&)5Xbq4IoE-t2hI5x|iKO^EsFI;d3$0JJVXW_2;j0@H^u{QXmBpAN|s`J{r(HbKxD!-ynNJJ)<jTaLyl@`QI96=%wXE|5Kw*2x|;>Kv4r1;FJ;aCwjYT4u|BaFg$~V`IV-H-LP9OfT)PiF)M@7!cbVv&-SSJ$J+g<iEH&5<)~-LtCr*TQXYC<&6b)A2C<|$^3$AALQg|OIcP`3QZc=)=PD5+OKMlM`tDL5f`#$My?}s1AP(T9iV1*FPa``~Up<fZ1ne3B!x^pWRreZv{ptY_V-Nq-ny5=;wb5rTD4t(Nt<1HL99M^eS5fq)w|%He-0k^psWJZ*QswGA{*m+r>R2c?u~)r9eF#wEyG~euR-aSeLCg;8RkZjO!nTi)5pf0YK<{PU@b6^V$9y<g5lpUK1VJp2M0TrnQylilp!7RpS9R4_t6kDjGV=ev-TC=)2U<1gbIb;HgGM&UMLsd2`|m6z9<e_t9%2jOzZVATV@*(kJt&&Lgg)5sZntQSkh@P0s``>gi<U2}jnjt3uW=O20iln%&<0BGI#M<uTg&7T2IrAUWWY*wed=YW^<D7Qj_l2B-?jSe)&xrItxPLaMJCcs?636FZsE#Qo1Rj7rYJAH<F_m#9d01@RxJRiyxpiCq-+?rLHN3jZGCLadNQE#SZ6xqD($UWsu)VZT>y(-O<?vmjGp%nfw%M!XT*IF@|YQTr`E%8vutiC+cHa}VM2+dW3ju$)qj*oFm1*8g|?32dp_=f>xh+(oh(o!o%zLC%G8ga(QDgi+vCUFYK9NJhrghFw)T!^ft>S;<DlnQi<ys3YM+f|C$jc=^qQ+EXCJyz!{fm3N5L1ES6s6hfUHQFu0n$Afedd-{-?V~WR!UE%{UGwnG?0!N{c(Hkk=oAxZpGq9R!>A&ot^ncn7_hlwlXx?D&q|x%K7sG{DmA;}(^RYE7h<VH3mJluZqOneUevx=G{eu_Vg@7YjLH`}+oOKgxdcigdj+H{T6THF#X&J~pTo*z&>+G63q``F?yYAy~Q2BJxchEl8&yy>m;+V4n44x0C|;%H_Ax?oZ@{l3`Op1cLws{qxUVdCs+U^M8KCkR)?1h3E1j^r#^16~odj1fVQZD8+WCi@m9$dbB*|h$qeEc%sVT%R|5q$R?IXIp0+fHDDjV`wc1ADK_6>;%suh)StuQM#MypmAQ5sCp`E3<r@#<bq(M;mx3n(Rm-BwB^D+|UpNU<$L%_Zi(#HIT?kwZYG>hbnMy8*NoCgZ2tV$Cp;g1v|2qv`KNPXQj=W1Xmzr};Vg#SkAZt7r&Kt9n)`WlZNGssQ-ghqBP`8y*TSV3jT`cFGOf+-oWryR5J2X~s#}>!}049v%6#=x<v*fH52Ev6K2|c;>paudyS+eB+^bJH(KrRX7(qFAjQzX%2SP&Fk!}4boDlywNZLXdO<65&*QwBBcUQ+fZq!Ly0OTj5$Oy@}Hid#s-rVOCP;b#Ra=5w}<e>Q$FaCLNc#;NoVPGL*Z=!|CmCTM}yaAR$LzjGA3Z5E)9<^b$NjN$qbjyC4yuProY49<vI^qwo+Fkmu07g4!X&c(5zvpgyeEvumxM<NZhBh%phwsxh&Cnl*gnkEB)2r8-HeJzzflxGoUKfr_-51I;@l8j40_21<b?L-$WhHC_YzE}W3`Q9l&cuBjYLJ^7ru#ti|+>sGDfEH@#z+{=gFwC8d--qnB>V1L3bsTNTk4(b&iGqk&B}3im09eW6x66ndhY%AwQ%?iiJSS=>RZ_Cbf$2prBDO4EQK~%s5@B{xn!#R%ktDOq=`(Kfxp3+pXgy%<tlSN~)X){5)oy5@IDsn(ss?;&90gq@V%B50NYR%}io+_>)p7e-aS(yw&*f?n9=jB@EjT*T{)x_hs&qn6&quN(A~}Me9C!BEl>T)fj-w6$DiS|-0_<!@o)yVk*EK65Gfb2f$%OdtSdldR)nY}m>=iLELKa~;7U>o1U}BM38;cNIXUOd9Pk!vD6J{P5Syq*D1`oe9Rz#;oti+{%V|6Mra@>4DQ`qSdw&{#>_pqwacDauW#vgoCwJ(6>_tFOOqd&hycqE=m|MZ?W4}61R4xs~>q?J+}RVSY~%Hi||4L<)EtpGi(?M}X=h5_Em38}CAPu15&4ZiPNjfOU)d(FU-+*<@;=3W<&G53C`D*Q@w$qa+kH`>l43stxi$WD?LG$1z^B8KyKrO2_Rn$S>BkBtz4X>|4rkf=oL4rLSDRVn-gKL_~0K%KG!4H>%l(HbZZ%~reGy8i@>LN>XLi9EO&(osb2lMW@5`Ni1raARgm;O{-vI;6eaitb42o9Ui~KC$8c9k{&$KJ*ENw{o~ByQdP0r^KD`x+lLktn!*sN-kkDR3Yns&uF^QU9L6Vi9Z19G?^ABXx*-x!tu(h4^?zu=erpST1D!RlyznY0n-+ErduC_Q5l+s8<`AskTRrd^A5!_aEOJac40t<KZ|9|+-%XT@qgsBP-W{0a>J^(SmRanvbVuhb$*kH4xrFg_8h(~qQ;pVHAL4rgri#KR9#cf(j7R+ZN@Al{Lq#B)B;0Xb5u)(b(o2;JRd1$xk%98?m(b;fqp5GZd}<4X!MD?Af7M^G;$sf2z@|WSho;53=R)ux50X7fh3TeLln9{O$h2V`Hm5LzaNAZpPv>yp~w(~Z51K_pz>~n<r%8=VQ9*qALNdwDKnzYq=Cy51xGM<XE3PnFOJzM(EP_*Rq*C_g+f*YeWG+OgPrNVSD*YZ@B3R_pbFLNDYlG|;7ilf1_!Z~;{kmn55AOWP&nAL&!CT7HAuL*V_xe~<J#C6dT^0!hB2gj`9ru*e~dNQuLhyV$<ty!0iYKq^M1A}fOp9NY|x-!-K_ew(|ZOHREaHAaKBJ(9-*JA%|?$nlo3vWsP+)uf1${_Odku)T09_;(3c_5d?^k;J9-*vw%sqq^OZQj!MXk$cm4dJ4lnR%v0Pb-<;#7`%;x!ZM->=RFQhBi>tdoO6XP;$@|&xV=rr$Vzo4D6C%f~h72f-F+)jAJs|z_~>CZrX%;5x-D(Y|H;>pp#x>+c25v(pNu0$}Q5XTwG14OzZ2Ef`$4)gdCii><XMp!^CN&<uQMxiEEDq@AKhLKjMa>yVaPRMG@#QST>*@uC%+CVCjj~1m~G40gC(qz(NL%JniLOG(<B*_{;&nwd5=tW3yc4Jk^)uGbc-^fclg?b$a_);K**n~S_QG(@PSlIjfN9yKtcw6w(h2DqyD~_pHY^MRd1!tErDw+k9!?Kz1AT%gwaId1qSnuA^9&V4D=z)3PmK%etaWnQpK{L;@UL0;maLou9$ig!wm-IAbXeAAPs~Q7XzRP|!4tQ~teRd>hTfOW+-F+pIfmE@Oxp?%z(iyEZbI11p*dGhHPp8PSyG%2&3&QiXL<&0(x4Oxm+w(bbu0AKkzNqGK%-jeld8R+&oz_goKGOf~r*C|ex@xwswrM(S_S)laxQni%8*HG53Cwz<dgixa_OeHm&`AV~&4Qox#=XeNgn+S`9NdhI7%1?qe>M(Br_sU98U$J;_}3NgNwlDgX?FD}HA~dr!xWmg52*gTvAXM`1ClZZpqP;)7Md7J6;=WcOIk~>opj;^Z$wQGL9w!$`BLmF8+)dMKMK(I#S}N9pbp*EP#Bf0Q;yZ2k!p21m(=qG$6uLn+d*paa&tK_Zd*)nDQI8H@9qA&O?p1nUBG59LLoBw3qV^~xw++p7kCC!jOa-;{Q+VK%Ecv^apOMCvZD<JgYWNbnc`-Rt&O1-c!L>a8=QF`PWWqc)^V43IXB2izaeL+wRaI});*GBebkx+%bX?%T4b@MBjWFbfWRqT^j8-10ACRR%^=05^qNdm(1Fyp867j#7LL&^dyqKGmWhaJ9_X4%sEehMZs27Rjg2%m)bt!0So=vDSJN~K8z?%c*%>g~g+OGGqGrIRBKUy1qnVoPAbUTefTnRbM+!O;-c+VJd=VoObr}3*GGlSHCOml<-MVO^A5srJj(o9tM%pu~y54bz<|r{_DcF^Sio-~~@X{(SYl=h;%tU6Fp_w=lx38R@mm`*6gedmV;3%2X6!tg_8E+$iQrdn0RzzrXix?u|e7vn-odq6iCN$3vB-NiOk-S)!M|}fkFdKi#hqq^_%F*5(^O~keR9sZb$WCTgzYbRNhTc5mEzx?FMqRP&-NbPBJl8dh0R_#}MNSOiBs!oI-Mz9~09-wJKx~T?1tkMd_2_RV`rfkS67i-QyQ)a4jrd_11UMg%@`%k-Pw?FzyCCU?s`V4b`E&h*!tz`x`GK-hk|lYxHmmZ%Q2u0IH;e2XE#dsct)75bu__KJ*xo|kNP|%cETk`uV9k>t2~W#Wx#Bi87ug%PbQ=%mSy!syAbzu1<k|)a9l{E_6H-1_|9`=0$PIvH^lIC5Mm8e$ZBX8=I&d0S#ozV1CS43u@MwQEQ78f^{vpdOLZ}!GhGUl(pqV%xGE9dl?w>0TG=qYewXSkMnsFy$tHk@Kv(cEe;T=*%xbmVYdKpF$EjlGshLZqOXSVRA5J*dI6kRdt^?=5Tewy!d*7F{bsN#H^ITv0ZGP4t7W1(1l5*|KKA42Ik0N*$WRO1~p&|ei_WmL3cJe-BOGMk86Yl4shrsygm#zIlFxtvgq>4lHz2Z$EK#H2ZJWMT!){CZahU-@|4EmTathr_%BkKR{;$N-i|*h^h?H_~X5eKZ^H1?i;|$dR@mqMAn!Hb%uWJ{4|+<1?>yaNbh2xnjfe33fjAF5dg1ZUsWoIYM;$3V|3%8fyP5@D2tZ&U{T6Dl}iD>j96V&qs32fES?6l5Ka@AXb0F)!dkXJ6Q6lGXyi;my?QSl5FaC;Bl3mLTDDgLX{**0~l%vNV}2;f=@vsq$x7@%2Qm}`l0JD>~a7u$s~X1ahC-(;yf{2eENo{kd|;y-Jl55&&aq@DT(|QOqT?CqFn+n7~l>}N(_U}ZLlD|uM2ofvf%fjrh2UH?SK#R7%7y8aNsG4uo}y+*S5m0NTuAnBb3Rw2Gz%>Bt@gQ?q07<LO5(Hrv)m0BBoEYcFkHrFY}aI&QNcL^;U#6KcaM~HR%{oz<4G52N5ZDSm8kp4sHn}!z1|o?WW5Fbou6L^ys%r5OOK{5dm%3x5@$bU4DOq#ih^yAq_}4?t<sRJ5y;Wgs-N&)qkhofzI=d*@@sA{?b;jCgFXr1pWZ#>hFwX0E^DFM?yQ1J^CK99LG!@E(%Byort`J+uMNwQ;P_ZC8wBkB8K2U3_BS&8n(tBU?nKduRbpfHlURk%}Nd&74o~{f_6^Z5jqDh2+c8uu7LV=s=$C=&+M-+-7^^Yr7MPq!Yc!gN(o!TZT1X@P-VTlN8YX=J3@bhap89k@i4E;A9&mKOrs8Ouod|7?Zu8mp`hskIn(7d^i9)%K3_2}3wb1btA;yem;1di(66bC4SOtUvjkj9ZZU`mxZKhpV%dNiE8mp&m@;7M0x|rL_jmukbD@YEc@KG7Wxy<(vA6MW7<eFl)JivbJ|E&4!mhzw3;aW8#tK>743U7`m_5SavM$R8bF;V(zVLrrMD(C1z&G(F<Z_on{7z_AI(%q&%Nyo|=sOheZ3(3V|Gtwu1H)fkhqZ<aqyS}(Oh|DArpZlX04N2QjnkSd3wh%|7_{xm@xB)7bh;a&n=2^}<zc{+_O{iI75{V}1HQY|pS!y|6Ul9w77l}@odG>l|Ck@p=?*4;GyPK$iMt`RQ)AdpAgk<5T@i<PS&F&ClB!S!R2Aq=lhEHQ{Aj07h@BlE+9t$*U_~|OL!5L;7&>d-PUsDm9Ak~>)RH57e6$2|Cj9q(J)pyTr4ogGtZl9t27-5&N7w<z7CFK#s%)JyWg|He+Km<Is1=N=b^ALF-tqgP6S_XQ>vc$4PZ3j%(f)>9$D!O_1JiBUf?!&jza>$eoblq3NAdGY@Xk;7ySI}yfL3cbEJ@bwi;WqP3;HW^76=Y|_nYM}$UVRNkK%lBL|6+aDlk-N3N{k`b+~Y$q?&C<Mt`}A`p`(P+H6@Rxo4H1SNS<-9U_hW2~Ie&HD117UCM_{P1c|Smznr9J;Lr(^4_fh%^VzNj#-vVT&sBiINwZQJ<)ApSxUwjawFhEIMMpI*`^o-^HBE5g;d7ZZ)Z6ADRfwrpH*VwMT2Kwg2W4tc3YeE^EVDelsFS1_@E-Aisou0XCh;)|0y&|Nye5Ceywx00?+#;08t*?+T{AW77V@m18Jd3gCC7{AR#8KIs`I>9o-Qg?hQZt&xjEAw&Yz!^;>`{>a;+sl+<ICG7KQA1l}lJssfE%iDad?mR{ONB9d$v`OLp8QUKkxz(GZRbLDXw1D_j=T^VKIfLoA^j5Vh+dI5U1<uRCR>!^M|kWQdRs)dk0kCwB;lYj?X-n?p^^p><&#!i1&3HPf<Y<~m@=nrPUa$BnH=nG?dCHB-U`vZO+@}&S$PBiYLz|~whNYNZW(vg7RZK#KC_sJIsL`tY^!_u#K@Uj~GLo=$JF_$W?49)8Gi>p|-W)3!>V})b`@+HLK`8iaLk<`gr_PSb@hD0YXr(Wb2ky7Zgny3I}CRDQ6>s4UB)?vHat}$2*t9>JD)&MFbb=6d>v}gV0SLwKjE)s-bo0v7jLz|posK1EStdJopom6D&v}g3I-P$q!m&CS<H|7#l>pFSywD191s%j?rc0F*N#_gkYl5~8J)#TqzA5TV+s#zdV8iq709)tb1#?7N^c9gMQ>@MJmIgaV`X$-30cZl8JvTd*%_U<=DDV}$G<C(V6;qDQT@`Iz=60aLTERq5_5gw5U`P2iJF9Pm7pqV(DXc&}+P;DJTO~{P~@88X~8ULpFyqt!D-g5p;gz8ly)Eqgi{7PyX?86NY?S(Fk&SX71{-uZZ-)QK)J1m8wwCHTaSYt($=hUDS=;T24_nh#lkCBW;qxZfi#9Famnv9`9^KEO*ukYX^8@vZW+pR&=CA!r8u9?&wSBa0GTT-p2JmuMDFB+iYHLE<z)6}KyaYboy#0Y@~7EP|0AgjLRe|5Oo)FclBU#}**!6V3#ri>deV=xu>hV7VBZNN&C0NIv2hb=0bhbeV1p#-I}T+aS&wC$70u%&7E5Qh%|oy9!p)34LKC7cT|Sn`x*Uw5gH4N|Ep?O|n?Ye4^@oN&yi|9Ia3ll4Yi@F0CHjTRFbCD}ghHuV%gvmpwhb=|T#(A@};Q|_#=6z8za;tYi*JrSdGOMNuf)!qESaQ^%8QG*-Ds$n><@LrzPk?z8KN<kTry~Y+Tbw~+`o$6g3U0!2u<t5cpNL#=-H|UpFZTg+RRQba3owlQW6BVd}U)fec3$0eKbd*tQ3%mqAhWmJ^91~ORq`IZB1s_YK;`*VgnrNLp?R^7%{k39xL;SDbx`7(tOTOMxC@WB#@k$a^z5WPP&mECM^;xPO@WGi&ejq<CS3J8hv{-C4s4(y?N(JliK74=AT8p3r)LmKy<)mLA=>kDrvfU5%hUC#asr6=oV@gmJY&o|qRx1mP)oejcR0bN~!a>ot-&XHnYika$#zL{O3|-6;_QVy9+FG<OWoSYD51XDoSmDA-20IspzGV3Q3J)E%{|k&3V^$VdL>n<k3@S_}fI)2f^!WL3+FsP*w4m&iDj3r-<FW(vqJuJFvv$H&p}GUwIS6|4Bq)(kI@XTRY4_`HF4)XOwy2H7>RrE>Z|2N3gg^9(5V~zSQ>53TR1UmT(>5pdVTco4<T1ZP7qDs;N1~@T#m1vP*kZz_nB3G{{6OJY4fM{1&41{}9eH)4|G0V-$fm0NuK&<7nQ$3xXxNeG8}aCKr+Tg$qL~DTG{Q7eTg78hmv%ilIQemd#YUKXL;doj>z@nD^Bj!6Zx`6x0>U<O?%L<hQC5%*Gxvr?G1ELDr7L75ElSYh8^wxUT*LvJ(3)@RjeTN7tylKp>|?tEV%tSD7*{D>#fmMtBv1$o`8BBg3vv-u5ihXx-65|TV{e)$a{i&vmSMDt!z>aX-fR!h`zME&!x_X^d}hrpO4<F<Ro&aB7M}XCBLt!LHVp!L6XY-xDj|NaB(lSgIBFfY9j?pY&Xj^6bSW9Qm{c{K0y{OloDj}C8&>mAX>xuwG~?wSukx|rCu!lc9j<T1+H~L{%Fh{899Y0pG0-Fhdh?=JSaYAj5g)pNm&F6IMNsziv>fX9)@YS2a!cdj^`1G$T4+<S=Cudp!uyjIsH3_A7$47{@ACrACNTQNVQ5ey{?^R<-~Cg&3ggx9w&)STJ*)_rea}mO^HqK3erVr`<9rI*tJq$^K7h~FN{FFT;I3s@1e1;+>zIA>AcbqXcrQi{O+KT4*G_;_1fu!^MI;r|{Xn;_Wg2*iX{yl-LIlu9Ciqmk^NF|@dIezXqe=De-PQky%3=-A$~zP~+$--BMpfc2=z-UYs-k>5r_=6cg{Lom_y~8Y4HK4?dUx0!NaoLOV%~ZfiEmG1`t>Q^q6L@|Tb)>SYH?7Fn(Z>F8rl2P;f9Q(6<Z28*AORLp+80c_;s8K1KM=QBrr==g#Bu)0`|)e;M(+bQo<QVqxT;4Y9^#{&#4kcqAc@wkrLv?2tuReU~}(bkD+~nj6sJEsYID}%s*26ixPfe*OmG8fzuE2n*dUZf@*>~6WeZ)yvc0=0+`%gL>2MCiBiFwSIn2#h2y&{xV^+PlSrR!7s4td^6eA$7}p3U@~rB7F~YevKz4z3@$$T-<1jYlq&HL@PInhM$7FvcBU<Sa#PSI-mwTPfG-p6U3>*h!2f)*K7Hv_OKwg+a4QFa)9-&-uP2pM_68)ERaEJzmE0xXeMz3AL^!ibrI1wr2DfD<&;PootABev4(fT@_*aH9H!_Z%e_xakytFOgyCP|wdb_%R0FkmmwsL6yoo99_@KVA*?srEKfl}TJ2cv+T;z1V504?rz&+HVW=Ylg@qAak@(SuL{4U)1oyA?isB<F?SR80sVW(5(z;%`31MYa6bIxZ+Xe(0gJe;I^+-XpxsYQPh5Y;Mn6Uy;h8j?G)2}IS7&R?q>R86L}(=5d|yBmgkTwkyxOv2F|lbnv2GGMWiK>_^=HTzk>PL@3F(OUU9Wpb6J087fD`<0ZMm=qrc?sX@|LK-5#6y;6Y3BYRcSkmit<kfJK?N$y6G!?<KO3-{7m877KGZM7N<Sy!y`PoP4fR$5Fj3jI3^Mw-{;FCByG{8m^*22e_DZZDKvZ8v#&7{pZ^SeD1(_Rti|EI9cQ#xE*{oA<Nr+5&Ov++BUBzM~Nc;0qK#^(O)8A!!`uC>K2PDD*{6EngHggJ+M+HnTk9moTDgZp;#(0D(FbnHB64RS5nhlEpuHQ&~Hqgnl%itBgd#aAQB+11yev3x0|%WxL5_8l?$Y=>V2u&kJb8sEuz0QqR9kO-%z0pR;P2C&@5Nr6s|I!xgXCnB=q>l;F+cPAVz3XtcWFmQ+By(I91lZFTf+MVlFh-;iTj~-crGh&SaqaQj{YA*e;pe8etr&&2O@c#_V_SQGlb3!~*8O(5z1t5?0U1BkJ^5#j;}Y^^maAN;xy7WS^$BB5Sy@Yxi5kH7Fb&3$lwiLDaNf3BA&{E+3aRl|2N52*J%IaC|OVfTQX#hNRqK@7{k|6l(y>s9FkLdS!tXp!_AGG0ilrg>->=Bd-0^z8pRngV4@lkMK&7B2j~;T3T){Ww#LNG`3a1(d`Mh&eK4@+;Cfd?{T(G9`8)9a5m#UXFkFkve<;5sOMu&k)F|_3Mw1v_PGA+7%c2q4n`O~HrUvyZ_t4<WQ6)00XqIcLD_n7-?76ZxcJzvU|le}s~pZ(MfY;dfJn)|cAU+oTofuvdA?w{aJpo6+KPE*rBuLX#aTeLv7aMG-7J9dHuGmw7@$JFvcz+BKsg4NwL*Z!UEB*J!lQ;*|L5u-iUGFa1%Ir^K^Vu4<t*5n+_kaAW(lV`67%9n+40VT^-E-MAG<-j;;%zmKO~oSlZw7WVJ#Igjh^cyO4K7}D-=%NZb2Kn(OhF|b;0gL?81+AaWOkc;7M00=-vv|wA;1d_)pkgcn?7dQ5P_a*t<tnc>J#u(TeChbsNqaf^yLpAK+>T7gsWbDT74eH+VV)@47ni6)X-|+44$|emHg5Tg)RmqNfwQl*aQzqh0@+@}9X`cc3#0>^@u#W%<~fhV-^361(sDAF0<k<$U_9As+-OAy4ZuBOBL%R3+e}u<Z8d;)v<zsqW92fx6+evy=gRXK`rOJ^Y&r1ISaH9WH2($;3idcw52rsyQ$l2jpjQ7npEN6&?B~^@psJg8V9BYTl3+EiU^0%m?z~;ls{<K{oQ&+Md0#ooc(#;1}!$-f6OI*;#h`S*$M{10U6kD}dWgt&~+p)4$9EYxWIMn>E3f8JhPLp?Ofvo*tx(X_2j4*qJKVyWXv9-I}cRf#n`H5TJWjRqV_di~EL+XaAw^JgO2J08Mm;e?#w7$Dug9oO_Eqvc{Yu?QAm?IDH`k*+H@!)H4~Deo(t4(WFFzT!4JDU&B~%Ek%>5RGP{y@<Y)i`J3Wc+yIJSk?O<xd_DS}j_W5})_auBjf-OE3nuj=u|#QSe<X@D_?RH(!b1ki*|?jRGqy00K!|IGs+P1dF0q4IUDVGaghq0mS3=wK#;6!s6(r^CCrm(rf)h~yH=QSGD#xKRt-NhZM$^B7#60VS?rp$bE^(NP(eA52!*L9NHhX$7lY#q`m#B{TfWg0fYYJv}%pZKq6+_&4tFrZl|7RcMK_(DO%!|dJ2|UcF*LTJEvRI^pc~P@Qfk@vS2vnA@PnKfBJ=^fnJT&{+)f^r^@;<Jw5PQ6=;V&ggQ}IZ#AVE4eS@V884^6k2EV;F{=}o#$M`XMXU?<`0g6&YJj`Sv=Hw=H?Ciy>xW+H{Dcb8lH8I=X!oA=C9`?KMUbH(~2PT50vTU9Yc{gWk@tkbqReVBt*k^lyyWrqOlk4OZVzYY9*0P6y9Gk^{Uko}FP3h>19^54K-jimJ_a2Dm;qY}NQf7|kRT9~yC?Z7kYJ<4@JVqHGbfPy6s3Yyv!!+I9*Ax6(!;`}gB`5ObJ?|A}-ZOa>Mj7TZyhi25^v|sSR&igc~ZBf7q{U_9H6<@>;N_oHqWu-*50`;k#Cz!%+c%IPZ7R{qiuMnX}$$!JCc3cSgyVrHklJF3uxgCUMT=AS?QRjJTCTR#5p3geW353Ee7OAQbD(-E7LZeSEz4U2cr3?S-jbkONfI!3QlXSkxeXm{u=3dG{IUbLgNQb83`mom94>D%S59KeX?&yo)|0GL&kCBRqhR)_w$Qz3vBsh%ou@H+uPsWSd){BFtFV6wD)6R!}S2kYrbK7)*@wXO0&Fdo9ms$iAGm_2hx3cg8-oIYfT@vxpV$*E5&EERqoOqPo!{zGLq~o$|sS%T4Qd&a-V4D=Dcow#Z8tgI!b3rsJhSR8TqpC0Kz)aCBP7VMBEQx&|MYw_24zPM~z&J!*3W)^51Zqc(kK}K^eTgCaq@Dx!)87RG5ULN1oE0+5jXN2k5p1>}g0<f^!5B=1C`_Xe7z8UHv=q|b4dY$$;X)MaRB=amDAxqAyK5gP*pR^4+S=zk2J=i6T!CKNk;vyS-r8NGO(|by*h)UD^KHwLWgnArp2DyhPPWygTqgE)#IsIn^%L#{c?{)SJ6o3GSTQ-eW4N#!Gv*52PF>O*wK~<145r}-h79sXGu?-xo}~RbzJgP-Y~{1UPRYU80itToRgD_fcfhnnXQzb=py4mA2ytb(6@9gYD}p*6!hxPoi%SE9kfw?g4pi5u=(zYmOBG~hR0eHsv@jds(x%G@eockL!%9mDob!S%>Qp>3kV2fbDHggH>)BM&;bc(jzF#>A=RbRAq9bC2&F#hn5J%mlNy7p4kZ&<xiERF{{T`mBC-+Nn01RU6GrdZ=Tym;>keGH-gEZu#WTN&NCQ6<$Vk0IpBmsG*BCiZ({osoNI2j4j%at#hC1>!CQ1<M?rbjz#UNjv-+*wIJBTbuAo@(RgKwdiC9x=tiGnm~mGvr)?8upmI;0<**;-5K+H%<^zV^|L-Gy~>(UQZG&Azrs(L0fSmYVi7P(4SuG(SC-D>LB_v+FI2{>8h!%83?VBSbr+Jh^TtL`<mJMv2qbn=b)fr>pcQp4O(#6%;bQ+imtmR;j`?9M^b5icOY-2Kapi%xlOSq@^FQ>Aj$J{M}Ce~%@v|~q9BrW$kM5HkuH%c00Y%7nR8AqCE88}mM>>0Mg#>0AB5R5uyAx;cs4Beg1nL=B>x;^W#MX{8pMc0uVJ-!Rf~}z%Nhb3B0r;hhzdgLPYazm7%yL#8J+jvn--a8!+ci1z<pN9vwW}mC&7F&69_iLVUUKt?PNsWN6|3r*R1ol7kf~CB=p77e#0f*0(WpQi1|Nx^L<RHr^n}(9KHZ&_WifTAxSW*Mu)T6)Z9kVk*g$~G}*x{&>Z#aMr+C;=6IF_spTo)0?Y4{9+LdrF`^^lMDb`pDQ>V&Y{hg|1#`bBaW*5|w-n1*btz!n4x|H0?wvZbPZpXqC1Xp_#i-0@<&3+ckE5x>@KT*atf*)Xh88w$aqQO%>*upst0|I~ixz2r>!rfDWjV#{R)dE8oPQEnLtT^k9d*i2z+%^+%bTxw<?Vz`o4;s4k1&pmx3s9$7TUTLVO+4-NTgu?yxyXD$+HK`h*lK<N5cgV|8_L=TP@>i;hCB4uI4a?Eh?$AKWqj_lujdapQdlCsB}(}Yq8;&ThOQEaWaEE_U-Qqr|6F1U-DRxW-`f56Dv4#dbM=QC+DDORN;{oEAKnFthr4SOWkvsfMuv`k^-@?e^{%JI#5Z)eu7po7dM<Y*D*!<NNjpR3MJ@r&~Rb7izXMDX$=}m&(DdU{Zw=k?dO#Ym0AlZx!4#TzcyKVj=#4i&`ng4$s?WNj8CBCq>53Z-_67a8`z7TbyxM)VE#N<CO129AgD1@QovbD{mp*=P6-x5_X1L%XVH7v^g=Dh|LNk(TA3cp(exnza;{%5Yp$cM01L6G3wlsc+_1Zh_AKP%Fzj0jp8lDd0b>j$+;CzU6vgNqJNOu^kOUN<y_^rheH_ZNgzCmu<wSAtO<F88AWK~>&j_RY*}E}K#UC84;O^2Nseyf637Ia)Q;DKy{Q|C<fWp2IRL?6OXR=rTyF<jlKh!KDX1$#mFR$3JD<#mp-`fp+#;9EKm}xs!D<srrT1r!dGlqp`i?Dis?UZ-$EuE_<B~t_%jB3sFVvcM-Op)11uc%@WQKBkKe#tXYPC^E`Ns;m=$|HOPBC%!fbJ{KBTKa(xsXL&64rR9%tW_Qy`M{xaC0_TcBO#>(Rsiyr+zJ6JMDt+P=R7^vCus|eY{#~*JqlrHNgsHU^hfr>Xzq*XA<#o%>g|FPW5Pd4a>+mES{@Z>9BPsw^UPB7y!%HgGFN+Mxb%SwPNyr3Pm;>qA$re*K8?L$upT#n?a-`a`jPHgCdF2*AQK`*$sw9>PPyYcI1uiAqI1QqnxCpBDG}J}k=<6y^^m$nqNqbY$AUsQZ$5D=&(fqf{VR$bTRd^|VJMU@ja~L4O?Iic0?*57Bxy=T9}q;Eh!YsBDa(|Wky-{uWhL3H6ay`jK1{<8QTZ_uING8iW(4!h8WAU6zBhSsIX}v=^AFSIX|B*5yKV!O?8E3Pfy4Trz$_T*VFjv*&0Gwaxv|F9BGwIyl6tpr3$Q72Ymcm)@_bl1V@q^+vDH7aJKi3W0U3M%BGG%gijlfp>I5?~Vj|-&a<V+-#kvH+77{8VRE#P3@N7nq0t9pCmW-BYmwphqqq)eLzxQqJo(pBQEclkQqI{R1`Uz9}(mp5OapJIiy0VcUPF_!9FiL!mw}O$$wejeBf~=ZqLYK!Lqug}4itsQz!8;{yl_gwKFx-<FwwKQ=kN4K{l?xtU&zX0HV~~&6p}P{61Kj9@%Y0d0Byka$?R51fvV0NgaCrf%^t`bWl0(Ah1w_Y?KydwJlpX;Fqs#p%Od27!8v=QkM53>=Ra3dAo?t@y?~FW8akS=5#$|z26r3JGz^3pjWRNtQfFcQdSGc6VIu1XcLB@8KA-n8EbF-hj>Um~U8*cbx*-B$Y|DLae_|PoYCL+s7(2PqO>NF94DAV0+yiLCIMjCe?h+;E>)oHwiyQlF!1lSJGCzaue?o3~GV{|+bIIm;d31rUFb6)T;yFza&E9l}{V#jNNO%NzbSoyH!gnWsDf(nf@7ER{?bSMhZrL9oFf}exRdQSZA>^-tQN&@LhwWYl><b_`VK{HGd)4R`mv$1H6H-oPMV$bnIKVF8cN4XuqpCo^r!x&}2snT2z!pS)j(pmK^t<{siiYeY8eA)*+s%murH`Y(p>!d8(v8a6!UvdF*?{wRW^+h4_#Z(Unk5Ak<L+-*&q4;>6Jgr>WQQo^}HZ(Nr7!qa`bNwdpDv+hJFlk$wD~*HR_Z#J&`LKUYg#C*|>Z597(0ZrEI;U2~=)8jdO}b38hoA7T8-I|s`&1exui6k#Dla@bHv&YH01!ym0Ym*5z=^hr$jwmeNF<T<a|x2*G@$&Ct&;0ya7th4u%v^d!kavU3nPnUWoJ$8U@xX>&V_B&Dd1{jg{Uz78MT&}EH|m_?ys^>+^%~>4++<Y_yx>jRwZ`rMAjRkq+zwLCzl)R?`@z00Xxi>5vSgZ#bSYXK<|tMXblKYBSK6W3-UAJ)7obv#w%ozVRvXVB-JRQmWrd#b&m=qjC<#~<B2kL_f-2aUt^}b&fplf4+<!wn=!TKi}W2|h&RR?wAGaWbxI~h7Vg_yBf15%6Talgt+vD<Y=Cia8=t?rqJhVVAv!F|RB-)be>cK@Kqq^Bgc)`C`sReR|Mg$}9-DK2Q-i#{rj8D0b0mBkl?OBxz7@D!H=YG@ieyl<@s|Fk=E?z`ow6_E4@NZP1w<_bIS-5P1<&b4{6f+xl#8oVs`Sspi~=i~BHH-st**%mTNP^f3sFuGM}2vgXG!+fq-0E@+=R0IC%98nKBPcI(iTJi?Mj4P{8$HF989ss2;e*tchS1RLT!yM-GbWQ!(F{E33;soDN=U_-jB7H4c*6$DMev7ElSmUyb|UlM`ex5%u|&b#BlpyOEAD1{r>5outqE>aZC(rlvRpKV34*lSN&c!Q*6~3w-}m(rbo<4ZYB4v|B>#D)uAv=Wob&&C};w2b1JVfUg{OdFVb~0aniVn&D^Y(ZDKCV-}+ascHeI8!rXass&?zkvv!3?02jvQjWDgn9(whaB~+1PyGNbvGA3#3_=}c6Y7L<-wd;NShu1M%wG+lZSqUIIo(kRQ<$Qi#(B3aAMmr$)0M`)_OFi~aiTFJRBweD1GomFco)nk~bSiSCnw4KdYJbw;_tfOXK^Zo8q1<n(ix7=MOgPI~wxu0b`zmeuh#c$q@Pp*kf79sX;yH%IXLAj_Ol+g7%?4@fqay8Yj7!@JLTuh{lZX>4PyC7+u2%BI_3GMTN0o(y-VVD~R}W#nl%RUeASpz!$%BEN)iT|lLuOb`v09aHrUI(OU+b>=?mYtQZ4=yvp*+NafV*$^vkMOi9$qQqrDDyg4M5laX~bONI;ky5!Y*VKog-NOB&>0>_XNh110U_Zfg@L{q@75cElkF>t89<-C0WN|3vuZTj4$_HQ{b{A7h+H}!@1S>zbttG^Y_fJD29XoWeU}DPSV(!YmUQgHDfku@LOr&mS5kYKn=7}_E}Sty~W;9jXIhE@kPk_-;|%n03-L1ll;`-K2nj*VJes_Ib;o*QkRkmEVbN%rd0Vh6_mz$EL>XB&RYHbXYfXlIDv5?;5c?X6+|e0Z2-HY4dv6iSoQ))2@dDQ5s7a|f^OY%2qxJ8&(oMU1rR)Hh_HfBMf$z0tCXyjO;%WGfUeV#$;9?AzyQ9eh-~)&nw*)AV(35uhlPU<^DJQ=i@9>CowDCoJy?jQFv2{eBovDo-cDo)^eRg$ewn9;3sMCYBfd@RZy{Pl4at))xOw`G^YOso4g?661QXk7Gu#+=@s?3po%d=_Vy87=dz`SZSyn!KYG?hymbBxe=O;EQ$LR&%8G8Dqwh1L#Q6FxzHpUjqJ>g5|V}ZJ3>^ps|*Uto=r&{8%<RfI?fiRw){Fz*-8`<OMfV(bwog-U_)4`jL>@P8m@QN8&=(k9R00!YJp0?{8@8VppB`>)A_;-wM+=i$W7MeqT$TEo-X-+sG?Skyg^QM8V&bt{_2h2<Xlr)~>JKf#8VePAn?<hT_anw@=bk{v}puN3qLj+3re?~}t(g}6nX<LJErVX7iCBKN%%M4JzvhN_)PvsRT-4yUJ#-V2$*j5mzCvFux8{V(YqoLmxccOqnQ}DS1pD$y;YE9OC&QS@DsOHTb)EKZNoJhd2o?ImAzqpIsUdBLN;;w04T&T}&pzfAf?YP)NyT!rnV7A96sj@o0Qp)nP``yC3o@f6*!1#7^?NL-{{h^?MpB;?gi~GBKI|zal@Bz{myCk#@;H{WwwuQGL;xO$ZrrOcIzl=}8r|6b|pTy8ZCv!LHOAH<<qHsl&(u$=#BWLf5+&u8OKXV-r{rj2jsuN$3F~6%&_$d`|{8VNyTnu{GC#1x1tq#<-!;QjK+%dm<FfbZF8_ntpB$z`%b3`Tb9#F}KEN|&^M`l4^-m*?F-Y?KXA&9kk>0*Z(L@>dxg^Vr}X$0oh?KRKQ%jyT%%9YZ*H?b)<(%4N}C{!O5TR$dk<?W2wBG5PI5A|NqTU*1%=;4Uyrww$uempI=Tn*VW?1FVdfl~fCOWcAL1+g?u(as&C3^h13&&%4PJW`xsD*H15W2ZC)m}o$u$jFo2=p{WvG%7?;Ua@%^Xy#qk0p*gO)2Q5re2NF=N-mByNUrNU7Ew6;FVA-OmPuiDL)FIXKjf%}CD5<(C2XEO8>hCP=xJFN{PnPteGCxJC_f=jw>I%BiN`D4s?ZFiscfpq!eA`O^0Rw1QwCg7*J{U}B@83ocArUzlg?N7lyrF18dZLaD}2fB*4{&5>vkrwLYg#Xo`T3o8w&bt(_XW3mmV&us<7P{w{GesxsP_8b~-0e$HyR$l-T(-4sB=t<!Tne?Xuo~-up!j<&S1hj(+a{o5=+aU^#;O$fA5nN>W&jm<}uKN37CSELJ`$bHtWftWZB5BCF^#m8?vS<G-7N=bt_ekxnOOdA4~GPt43|m-t79X<jKSN@AM5_NtBD!B?=)V_3N#@cUXUpmMRA5*oWn$Ks49T^$=d*Ul(SaSm3t;{zAUOS5AT0pTT}wo#e}dcr4DjJ{qMJ~|DIq@|_@_S$lX5iBrGX|B0IcV@2wK0GzodLZvQxAFgCAf8&zT#!Pkmh%?Qs-$R+s05+x^(#V{%?;o!J>uzZty`UJ;$)zTJR15YF`&don7oB5S&%(QQEW5#J{&}&RyVd4bZ!+I%-xGqp)lN8>}(9hiiHOl?kBf-F(nt460=VggH>2_osYv~0Wi_^n#V(wNt>yglLWKrs83-f!hXyoFx${BG_#dWUb@l2n_b5)%p$+cn%bQ>9s(@h$^)|89bv9`FT7~H?E6={4j3{km%_wN+6qoUkC)OIwg}+gxD5QU#>4TWE6xfm+ThNXqr$-S*Y27AgBtULGhlo6LA*T!DtDd|0T|?sW8uaR4C=xZqg?`&cu48nSB&#}{XduDc&bC9ToDaO@g^d683MieK9!dKcu(SK7}^-O)L<;V7A}F*lzm>^;%RrWCr9<Es>IT!Lq4fncOfugnq-OK5xxRRB#6ZUR!+=4hM<x-ij#PqQ5$fOVu*vIm~Zr$ZfB#nZZqP~N4>y(4(ADtdo)+8c!(P~z>BiHrP*nqWN!mq?BPkq{&hZL4`l*_c-)?5Vz-1H7(K<jJY)`{v|UU3rM-ZZZ(wokJ4b5#4H`2ZB|Ymj3759zW>$dMf+0ae#Op690<h@P8K76HSWD|27WV-&D#9|x(&U)aQ~D{ee2zt_+;yuZIj-u4z{+LcE0LMS^w?nia+TU_ja|#l<zYM7YrcR_pABpI?qn|*vvRg)1pFse%kU0JO>HgelF)7mM|jlN9q;~S{qCGb?yNi*%yw6;oH~Am%01N;^*@H!79N$-<7Wq6;jJ-Q@HEPh0AyJK$pa#6gPXf3cN0qDAzy{ThHA#BBZ*O65lI-T!RW!w1WW|7>{uSSe=+hX)|Do84ky4P4W1=4k;D-zA5h0p`IQy>BC>5AQ}gbZQJMv&d4Gn*^@XS76{j61+4oTnvPFg{^B_DXQW^ou0clE<KJh7G=5-W;l-mjfbKFUKyCa}uisx&K2ke*D()xsyPwsTYLy$L=A}x=HTq8JCNd3@jz~L|<%!GjE7PifT=innk<b-W_NRxCaU<XgNR?|-Rq;uZ-=(XRTJ5N^<!q0?yKNdVrFLw?xkF!HFh0M#P;dhEn>5)@%k`9nzFtWrlUgHn|`p!8*UW#xu`*7!kG19SLwel1`UF{=T?A76Se9=UKRif{`5(x+)VANqn%B*+Qt8oXejVj0jp>@a$2pPnKE=l5!6$!Au2W9c8nu4lqptzPQ!Hw(+`~%YCV2Wn{Sh%wx_utTleUD4VmO~_{w~CGBq(@I5j}q&}vMd}5_81u*xS?3X%XiuEH1^oLU$w2Z5%$`&xkCBV7AimbLf7^xqc_9#`K(;rZ!)i(V}Zagq{?Pcc39xey1Ra+D%*F~)L}bKSIqZyJiJWcGZ0=aZ^i`-NdQ<nt2-M|GOC}_KD8HYeIQml>S1@{-<XN^$rfGB(Ra!Ff!yVLI%_gjCLxqs?5J}}ig(vxNa->cNihO!bm~(bUpsINQR(*pESW4vX;?<dr$OK(MNKuCCZ)k3%QiakYiO0*Q3-<mmHzpN+~#2I@JNC5jXcS*$WOFcnFI4ud$4D>`hY>k3+LB-M)ND)I#G5Q&?B_ulqVMfYnQwd-4*J{8U7jj9H_mru07JU%@*oyW4YfCNG=@uRcCvER=nqh07PG1?BF(5qNvl5UvU4QVl;542|mj}!AlveIO>q0F}8V1<DECoVGE#M^$Lzjfa_Je(=Pu4X;L9~yn!(S)Sp42U>Siafu&tfu=rAVWwbKP2*Y+#VUG-=9a+oth1gdkm8*sXot?+QXz;Zon1FD)o~>N3&?J-lx0zgZDsvJUu#e4KO)!3FmmxU_Vri2s&=m&ZM(kq|RBQ-y_h=`Vg3kv)y>Xe2zH)jtlpmY(^`1ao8h)%)LCkBb2a%(UFvvH|?ze4GL`e)djZse{2~A>s3M)sc9m2Z2;hSiT!7FOgu_*&CGEoe@M>-oAsLDqcW&^;%V>k{t;R|itq%oxPR$;Ku&F}M7q*0pfUw?a|=Xni3{nw%GrOF44@0?#C!+nMOfSZH3OISl(((t6LSPg=>s+DhMq2|&vIILZc7%8f4uo;318R;7dd1))%vt+U(H9k^x-i~#3KS`&sb^t}AH+wd;Gb0=A-pfZxg0d_|<Zt;*a{%gG{U&%Izz50P{oB#k5umy{t>pp<F<X+;qran8TZWLnVOS&aD#NvEBZR_6fWrv%hs`OiAtWFeeH_Z?Z~$JHzjTPHWy7$$tT?wQg&{60tV4h`s10JQJ1yz-%Zb~;p8wx~4$=IkN5@Z5705rdd$Nd%3ZrnpA1o1wpD+q10g*Jcchagpp4BNW3BO{D!5)K>kV^Hy^*GA=jz_OT=2I~cl`Q-;DVnz(A+!Z-5yd2i+ttkdza<p{b*-wZ(OocPzpJ2eWiIsZv7^usCzu78X_$Go7YbdNgAV_^&6A(sb5BcJh{oP`B&u`B-MNbHRkC1SOb>bcht*CL6J={!;2@vL0Gn^dJ?K4!-P;gTtawD<C+$1MBJ&iE{v%56+eKM->E_Pr4Fef9qG?uK-T5Bz3|J9YW1@(3h+c!*)0dRuNLbh*-#_>4L_0GHC<dUFqdPXv?ErHO0T5^gue4Rtl-dxfScUFId*cXXy)2;`f%<NCz?xo(gmRM5VMOR-zi8fpR!QoB4!BKHq%4*%?VBFR>!M>SBC|i=e4`NVfIHG(8!QYBuLF@nbN#1%t^|n}=3l5Tch+wq<7Q;fCS)Fb!D9FmtrIh9R6%$d;oORdUjy1nB{5$aAw@4)DU-_gWtISu)yL-?n>HZ7H`qnJm;g8+u0sj7I#F@m@<A`c6r<o`*{4AJ7bm3FUwxDwf|h6_v#Hi2UlkbH8i}?P6mFj_G8Rqfc(*u;L~gl9v9dGPG@(>j9$ix?l|p|~cUHA2beCx9{EBESn!)c=i~_6~v>d!dk)@<12uJV<$ALmXubqUD$(IJ^5@pnsGq*4Ta^I@*ltFN+C{>mkauaC`?f~dD-EkNp)x~-Xd0ir6NlG0!i13BzNc;cE2O!e2DEfiWkMx;P2m4vIMUtI+^!ajfaVqi*McN#sXgr2Oa*-^z);KFsiln7(uN%l4#`7u#_3b)D;)uf)=v-#=Bhh+kB(J9Dsn$kLE8I_6fpVe3Gl{al`@t5^pg1ReyG9Y&q)9luVvb?q5`cHB!XoK~y;osanaiz8MuI-pyq_9Q!;<e|Ke66;Lbdg)<xUYo&<)TBZo#|N!B}5l=gp(Sw3;Whl6@Gc^kO#J^czN(ic;{jKK#Nxcaz2L4OnEO_M35(^e$;dcG7hC)E@^Ffz6At?}&2|v|HqRMAp?+uPgjHl0d0Fl%kI`0GiK&CbqowgKL)p1<d+V%l*8LuiTrkUQ%8>-4^USvE29m-ZX400ZP17AwM8#iaG#hAYfb!BS&_P91t=BG{3n30}X3m#9I-`gE__mwY0q-WUZQ8!aTlPWs)hSl#+Z?kn@!23V>;`3FZO$0SN*RV^zF<PLry>s=K`D{x#dLyC9kX!Z^i7^DgU~um8R}zc+=@i1QDH6=7ZSl6y&AR?q*{bmeX@gZ{oLyVlE?-T8ZSsh-JWadjphhy8LoWY?ODu6eFLCW!^mq|^fyP^iwD{==~@F6*_wV|DB9?7GY9AQ&<~o(n7D>U=2P#b++BVb{iP?v1StpThS2`kVj-6UDnW@2T!z8m?=;+MKyn<#nVWs!(c8C5YHaKuFGLzGb>Le`EX3-M^ggoC$ZECORLFMFz#gXg-HYvA5TK$Ih($@7=ahy%R>~V$Aod`+u*?>{rjms-h8*hek7<iR;=lz>HeXz42~$Kk_rgSKVi21}T+5NZj4@tPkgPAVBDR9OE+I?j6w`ervvplxifVjA!%lJY`LC#=WT~%V*l{o7GiYle#++Q#WrYtd2y*OTB30GHvRfikt5BJJA)i0UEJCY}dfMJl@y5zjbS#&&`|iQog^U<>uU_#d#MP<$kMK8U5YgHP`L9uK!~C-|5r2c-N-FqJvS(at#yPIrq!h-5Xn-E(K8tWYjb-o`h%OY&@8ZPR8QdTo*;e#=5MFj;B&N(Z@J*Znd@Zrhc=2MsDa93Q=h8txpJ0Kw&|!I93E(HbGSr0`1xua(iAT5n<fLdW)8e&xYdBnLFnwR25+qw=eIUw`q0R_^oM8ayRzY)R|NWS#^^{#bq&}i|V#VA`sEPX88loro-91cCR;Q|3Tl>XAqFGqJEn=o!1T<I&Uq)7oI9CDkv5XC_3&PU|K__&igkoi>v(;Kj4f^=kn>lIES6=k3mX5tQndgYxpOMPQ=5&@MlbX5(^Zj`qFCr=~)uj=4n10=EPQEVJ?f)xjwJr*FC4cmw-?{78vV+wV8Mko!92<)`5(ag#5X7VM?cr%qPR?NId9Vlv`8H(mN?lMO^%EzORGWh4NHR6xM_Vhmu+5S~^dd%Lm0;F=Uq&L#J6~b$|z@VwGwukdfsoE0c+uIN6GAHNw2duy(p-%zluONY~8&WY_y6pzckDXSyg}nnDXYCc5f7*WK%|^~pvBkPr#U$U+G_nb4s9#f1-Q+6V}FhXiF5<xmdhkdVmHTpUm;nj1T}t^e4)d8*98F_N&3+38aUgGt3;Hv9VKyK^V^vwuhlQainjH(^~B7P^?s#a+@hY}e+j{+aL56b&p!SAXY{-N`Si`)+G4sKVw+eEa7z?A#QQy&<-ao&!Ez*1yd-t0_xk$Ip$i6}fF=?EYo~`j|KoQ-<>}GTwx<u&PT>bVp5g)DX-CHdiDER9B^9z_~8YbZIE(iouBVF>;{_33(wEsG*`l<Kjf<lsFgxf#?XJBmhqY2_*qkG&olTjY|{30i%G5gR;pAqG1Bd0oaE|gv!UL;pF2QxxgwMq7e(q!{Hzr8G%3{ph`{}k11uxkN)i6Jk|Z(yB;Gurt8Yci;nqCm<&wMPI49TnHeT4|2E}S$DSB(@vKXwB4TOOQ>o7AC|4?7%kL9(*8>{dIto{{X>NSJrf*~Z!EZ)Lw8~r>G_*OWMKm0XG;fhgiKV{Z*4?$DV{Xr=JzZG1AQ(b?ap!c;-rk#2?L9THJVMRi`doJY&Q!7{^J*w8G~fUH%i5eV^VN5rG#ZO3#xaktnd>iOXXd`BJ8?RmFAjs;{{P%em3?t_nwWSWubVn~ea6aIm)CXjQp%pk*27BI{dBxdowRovN<{-sCqpVCA|f9mA|jLsC4&E}ec_CW>y0$|6nJ~T8@prP+o;~2Ed~*%V*=^p;XDXgpARL0IWS}{s2r6VO~W<5Q3IJqYcM8rFYcnc?{DVh^21^1Ei1;bKdY=*#SYL=jpg8&@DRf9ZU6^IJI~kVEX;<}spw|iNH`wT05eUTRmH{VzsutMvu{o*iiMJm52Sb!9E;0@=6dE+pD@oUyLP&MgtRtU6BSQ_m$i2i5DK9SudU=<l(+eGA}or|{lB(sZOrYQJr|vRtHWRQ#eZk^Y`L26zn_WNSd%rmc~knW?pBj2e$!Nk_>RchxVY-h&DxxLzVbJ8&EMD?(^ei8g9RcE_-#Rl1M6lH(Y6*5h{k0il@1H*5Mih!mJksru;^TATFGUUjE9kVo$FG8BlOx$AHAwRuVTXDy`F^w&!!&)O@~=?Re>_sM&iSdy2-qW{09_<SvBPhC6x@U1SuG8EhdSNW`paQDlW`x28M)Z`gkmi)dtGPGbw*En+eZMS4NXLZ5~DEqC2g&&8?`1heMTtqiSZYJ3$~B8J1NcSZQo!a$$MDWotIKOvjGRZn3FLMCNSQeCM`ZZhLFc%y+r2tCrr)Rc-%n8@x5l?o?Gz?`9K3c9!a-ViiV$D3#blsl)OBQ7VyaR7eD<SSC?bEf`Uv3J{_S3o5Xx8nF?CD5PS^wD>wyRf&-%SSnVHD3elEkthZlXi^eYYr-m8a+pw&Di()_?Remawmc}vLh{fQga8JhYPCS5x?ypsG$B|eEma5OVAIKJ2?mQklvn@|ZB==UIx38He3U>QN+1v<kOvY5Mq(+cgfLK{hmsN%vXDZ^Izw5yz(^MuGoS=P0<p?BONHbR0w4l)c~luHCMF$B08&Nj2tAY_NDrh^iP{)ZC_x~43P7^3(Z;Jr62e0n07X*)8C;hG=wksyfjNX&TpJ}9Mx#uZAP)!{c))=PECG!2sB}@z*ReYR00PsZ04N@fN23y%sA-|4^t7bP5Qq@R72zC4GLl0KDFQ$MFaSV8000mG3q{Esz-bvP*!FEaS}#}gE}R)@WDt8uFo+{BK;_0T+_Q6NGy#<B$qv@)0#Kfe2jBvA^jp>|^p0J@o&FHs)<$R0d`v?oX;>h>7$I6VjiO9Q`*mO7P4gj!+p+{<f0wT<#TZZiyHxW73|YBxqz7Y!Td6t0wz3Ysv{HzJRDc^CKb`=RO$E2(4*7fZ#HpIK;2i-V*RHEe4bS%l1aC~Yn@b)v{WviB?1eFHHbTI?+S@D7dn}Sl$sp-Z7>G}fJLm|Q9uH-{h$&%fQu$8FzBLHa4M@jpWk*_}4&M<BuXtqCEj0j{SPGzmA3V$8ly<*;Lp$wGMY7zacq@aI8VLj-^G>pYNjWor@l7+wUH+DmRJ4v$G*CRck;~RhN6Y1vdH1fokHc9=uLHxY=ld{p^$}X68rYgFwf}|EbT%umSX{_}{M23bjqB;^Y!0L`nfn4T2`B9!Xy4l;ogkdW>lC36dRfKM>7GYaz$r8!opptlq5;K_EYAJiE1NS0Z7z{WGdJ<8d^_dX3pVTRSEDB``w|x8iNrr^$EP>Q-xh8(aO^McZoZHHQt*k{ctlSWr%B%6E5t{JwD?MGAWX~^@)-?gQO^P`LM+cYK?~PXOnm6Yob47L=wgJlj;%6eK9&5Pue@6J*lSM$k7Y`~AHlcn?ht)x2U*ep5a@JCIe2QIs<066DBwmYci^%8s@-sFF67Yu5M~zlVg!L+(Y$)8Q+J(hx%wuF6!>}y@&J*W1rOj_6?Q^W2T6V%sR^Ic$5K+GmrX#OmnV>R*mRSEmM}Lv*skh>5#$%<CI|sMTPI6~mN!-U(M9%$yzoAQo&@>!`y=uGK~a9yCe$#~KKtJ-A_E^rJhxKRtNpilI>@SNnD&tJ$$?Mndjf{o?70oBz3Qd(%fE_4yQl&h@xvobk%?sndvc2hbyJ|qOQ=i-DFoTsMKj#4r1A7`0NGI4?<;9wMIdrlEDej}UbyZ1(^tA@!H?Z1xlNFp+dIYfIaPf@I~@mc@kA!3Akdg4PIL{ItI1VmF1NgWSsewZpXZB&%MtrX@z@ULotY*)xfNgD!CIC*$&wuCfh$$8WLXMoKwAS)Yf&A{a*rf_?<)gExuY7nv#eX0<%V03oHE^Wz>BN;zMy!3Er;;Th(@AngrMOnS<7`9R~o!S`vDvd{cY={nXp<rl4|X@y&x7po7rFzQvifx=>~8x;x0bz&9PV`54tVE*D0=e{fegTsr6kNh@!*UEo5V;KDVQ~J!f$W`y7*{Mjs8ak-?LOsRcKG!$e0qzxx(I*RU1eUnI{oL<@=rtgmif6|p56F)NJh<XU+sK3>rlvKRTg-BA2c9SZ^FH2EknmIIsCx8JCrf18l-{la{Z+7^;Dy!}s^Gpfj>kna)DLA%^HNj=-#4ci@jn50jc<4#KH3x|Jd$8{9x@t~A?P$zgnrJh~wLk++#`b@zMm+fnoRf7W^Y`fut24#T-S4cznV({JSNNwcswFxMo#aMA9OLjuM?@CUr>*&mrCO_IX#AI-IsFRFIBdar}XN8Wiya`G`v>hZC2!Gln)suB7Hy%6(0e|eBQw7F!y_Crn?^Eh&TKs*-@R6uOwFpB|GwSj+d7lYjVSR{ntv}jeemH9b2EhIQDNsj&{lqmf`f-^osg7Aqccl>qy55YF#dM6Xk7H!ZFay+%ckBjzO~FI;|1Wv65m}`un;{nK-QwA3p5Ec=ac$O_xwg`4Ltb>d86n0_P~E%KrINdg7pvRv$#YLAeX&I53L7T^q(F7jtzBRyG!C2=X&Xk-X%K<}A8|K7YKf1ktD>lmr_FFW4YH;kbgHqBf>*pcmwZtljpzW0IwVhGkvV@($QZkau6NEmG;`Q{pRSDtK!D!0E{Ag%A_N<|Dh+wmHp*AuF^WNaZCJiK1et~SmPjYH8p3GhRV;-SK^9MFV~p+@jB6_vs+8d}H9u@HCFI0j0vqFR_tEJFjsXe3oIXv+>kaJ&xScM9Nf82js;WTid*f<3DC-0+l68yaf9zASMHi!zwKek2E-sqD%AE_{-D!*Ow?r$ng1l1PV*4D23i!$YDh3-Q*o(t~NM-DcbbJ~H%kl@7YBZt?2*;3t;T&ioH-crcN|psiT<{wae{qnaIk;nd4AY4L3nUYp*d63a1cl);%OS^#5v=?T3S41n^h#Muit@-=Jc%=ObgDtHb>`980n;NQqyROZ6{mqO8DL@&Ij}6GIBWZ6hBIT?2r*amXGN>gmE0aud?(SLZ<XFh?dc`ro7}tR$N>-GyWv7m#H&g><}lqJv+X^u#=uR9eOx2XUC!xxk`)6Rgj&-T=!gK()Jf4V<@ULFL+Q2hICx=Q2%9i(EBYlhn3@InSB%>XxU1RV5s%_=S;{L|=ni<bQuk@`#HLy5V%F)zT{E^)b91YK525X4z1C_~Xr?iq3WqtzElGQL%m%W!!ph<@ypK~Sr`6HAPoDIE((p}w9HNUayLFk9n*C+u!UPt@C|OP^tr)`%Se{+%J#`8#w-{?oFbdwFsD?E}bX3}Drdo6@zIwF=K-g~d7iw+5nCc*PB?-aNI!#{fJeW~G9TqBegBOz{?#I#enB+R(J5qT2_#An9YY}t8D16&8U5~AMT%VO)EYSl{GzkoTyu<}3xat9H=Bxnk0k;*F8nKdkvn?k&&@PxbO#mJUKv!B7V-y0{^+pyUV_lqyp%+F~_1uFvZlMjtS_;Er$$wEJZLg-ZK#zRt-gs2(5F!&wB9PV^lU?RyadK;j9vXhou^u6iXkA1Tk@StaOwDg>-<f5<SIu%_1px?rp#CM~)`GQ^S3$d-Nf|XnZe2d=$&;03kJ0`oy~0s8SnLW=y8Ua0ny^yeDqt?`h^^Uw4<`cW&sEOE8yk$$h9{-<#7wv!IO0`4=qSAR>eCqgS|ffgOw&VbP;a`uwX~eGFygpEy4;=gvH6)@elZowk3RPfE{>s3SS`~<C8IJTE7&jPJ!i0ckQk(}iIU}Rj$7c3(@AB8i+uMcj1P}Y6jOKq6<j&n{1@-r6qGwogknSTVQiUSLN6(^C58sOs+u5MUaR&4QQ8i+S0St1?8J9mvc)+>VXq;<h_;Zzf7;t7T6P;Q`q(iLke!mTu&3$*^a6eA?CP0wuX6L}apkGH@`arLp1>q&LGZiRVJ8dCY;SJ*<o>6k)!`Msa7Y6{I5*B=>qSqXfJc}3jZwY9f_dq%tja3X!ffN688Sl8XKJ;pcSDA?n>NSJbeHN+12}+QG1QYk;mtRUzPyQZe`*uSl8T;3Mu08`&IFGwJ+Zl{&h&LWL$nQk8f~VI^1kc|6btkxd7@Z&Ew@?<K0*U1BL^8A*P8xikmiVkRs7862;e6vQ+K-gTJEb8%AO<1ytMv2UpC@OYv)8|4@Wqs(@c!zmd-%1G&6i-eR|$G@y2Ebq_J5`d=`ayNRU3~{sp7h+y1%L*e3_Qf+9QZGa%(o()xUGxPoqpQ76Pb93{GRXf!-%N`qVNn;_D00@q(ijt_Pwha9A9WqGYPMEo{1It74hN<g|Ch-iPm8ujQ)FYh=b1V75xhQ_`FfcHF%LEhQr>0o4>a3$R0WSAz-`=#rbGG*aW*<=`<ybVbF<U_4SkW6Cdzn_{pNXWCD1x{%tVQ3G35IGQ%d+Lc)KfHE>+=5X#V&SOnnzbBL@mFnLI{D=|P`z@aBy{~r7#e;PScHk{ZH;aw$VSj`W0;#(fciF<oKW;zA>-Q8TMFG`<aj#qbw1n<^mi!8vl0oc*DD7G?@n1gY{;&R|Ib6`1SU5tIjg*MU=lDY6=`HTWGR>ea%nB=0t5?}9$y#l2t0oSOD%ljuFh3|r3jykV8O($dGM8n0=wlx^^`t3yE(?8D`$!s@Jf3oiQ{xqC7sD>V&ut*s`LE8Yk({3Um|X-Mw#U>#^RU!m0Uw(^Dn>{`1gWb>Lz#FiXu0Tgj)(WE?H(BVES7YQEF4aosgPpQxGlH#dV|W^|YOA4I-jekBX_tX#(<37ydVRSN)@)3G?Gx+supM5o*z2LPt$3MVyrAE(>bYh@?vMY?mgo@l4VWanm+P3S)AnBzU}%;;Xl8Lm_Qzd6aLZlouTRc88^cE&xl-h3SZ-H8U`ci-zl`nAcj}!;cO?`_ZkRKg3S=G{osKObe4aC$^<PiB!{KV{uko84U8jfVm?O;uY!g31cVYimXv1&q%`oiR$g*ZzGLXxUR@R(jqx%#JH3>B3>RCH+1!PbuZFLyq5CT=fp7r3gZRwUebODzLa}rHH%x2i7o~73ifj;Q~?Xjcp~s+G!K)rp`k8&cxV`FxPU|&O{TbqhB6!_;CqI*PF<lM4P2HF{gLT;6R3YT`F0@1-}S~>QOCmFa4Z@(f*Xya4R>u&12&FT&7Q2`SktQE&br?|?$B~s%ctzR!em30&1sGl&W7$@+DS}wY^A*;Rk<~j^O+esOoVw&sAn8U_(<7I{_L#~{R7%NQbJatlbxOvtLQ@dLn0}|r?VJ%2?RgmGVPmrcAT)=Joh04{awHyr7#GDc#-_v4_-7&B}ejbG5x>HO~zLUk<4OeMBpK{1^fYxD{lpH147I^cwKcuJo>q`%d(64qVaW@J&MdL<BgpAiR>yRBdu=ul8cg%Ay>HrcadcFIs-UlM+)#3x{x_Ii$1X%ff`OyS&;g?+$fUmqq`D&?7>ZA&9~Mbf=?fcfKIgBDAZ=1+XM7FLHKuhZihe673phy{FrGQIC(x$sl|h9UncES?lg+%cW{38ABq%6{?fyRrkqS~kl|~-`h`OZMNQA+qmM`59G=^~O)giOUJ~sye1lp}l8SUHbd{UZC|IhHdg0Kfe8uw>7zuy$fGj~6(mu0MqU1GjR@quRj<<^S&1`!F;os)f#h{m${tvSkusX3OPwC`2hox4FQIJ*PKmo6vSue!8x8deL%!T8Dn9@j=N{^W@CS*&vRWW;O>L={i!&FW0Dux%i@<haXyy*=hD-1x~WzeR#6xgqrX)H>Y*c^{=)qgjPacpgn$zsv4Wso>kYuSv*U>fwv3J656+y(^fGwAJ!gPU+MSYe+uKdH%S-cbc3eB&8@Aeo8tB0Q3hD!OjTKfPECs1C!o3xmk?J8XekA}t}3My17`Y7YW>%TLDr+0UwXgx%V8EKW#zC%)CQp`smIm_Kkl#p*3N?7(&Rv$;JLSAD{o!Z22?fzjZ;!DD7TkPT~YFd2&~RxBiT4vV4`haFfj>_|@JCx}xb5%_kr;}=)?<K@ZFbCm`xCNu2AyAlTVVX*0cenVzE8^v&tx-)_6#7MD1LT8Y<EkpuV)`zf2UD^8Fv|D16so`<s^f&jXM?`Psvm0h*7e0^jF)6<;27hWyszW+m^A~hL^5U9y`yOrQ$`WvNQ9Lrb<^{6g%mUC#0C3K`POFsZ)q2<lQBi=a=-!75Hv#+>Pe6?|aO*||11A6bJT#c(=~Ei8$vT`2V29=OlEg-PkX!6<zlHrm^W{)tW@!`;IAVZG$WkG87E^iods7vI0C2a64ff4$Fu2pdz8*8Ul~uWy$2N7BeYh2j)lBejGWVCJ2*NZR;l(|i#z-gJH!iVn_NoY>tu0wF(JKz2br|N<&(v-okIFmOsZzXYc>(ksqF%L(yEvd<8DML|>zaNf&=E!X<HWrEMr%KEvn|eSTi6+3VP={2N3ngg>h8u;L!n@ih=qDmf|>T1N1PO{(-Z%Z^bnIf3BCtGSyx>!IxhT&DoFgS<y^qscR)1UykS?mZG^LUn|>-unzNv@9qdmAE;>>kvlr*!aZK_Y0y3phjJ=F{4s@EQA)5L_7L<-a(tad2V!sDWO4}MR!F2x#CL0IV=lif4ty@&VEnye9pvcX`jHVQA{^Dg@RSk^t*{JbQrl4ldq;w?hnnY*<H5)<}`W`%3zI`jr;{Oz7PNuoObaQuXW(e8eRHlFp6&b!~B-VcV=>1{xK81ftUuE`JNS0l#7%lsO<s87O2NJP;#k?{UOo_LCOsHl%`$^8v!>t%4Q2UQ%P6jDZ$x)p?B+&S>HKORY-tk<f*-`kSJIfp}ZqR#8-JWwWUNtfLS$fphF6++xGiplcdDO_!&EE#_8hGN`=OSJT2+o7uFAKB0F$xye$y3@wNx)V$)cRtC^nc@He#$TKxdDgseF0ykF`#%u;Cn$SAvh&hTgZ6RiaDYXvG&kkG}eq7VpUNr0BrGT3Q2E0hsw29sovE{2@983PC)~cyizxHuFiUh`Nr?STGYohCBkR;LzXXAR=Ut6V92Q}i(w|M)`Qb7Wl{vB?ReA7Ad<VMJ<1{F*<-F~97S=dB};P4mX7sGoD#}aQcED<@B_<C;3t*cNrsY{MlZBMamU^4Bx5+=@v>OXJnVKq6T!PLiEsm_GZx#Da9T!f7zEkn+MA+YEBUcBAa%|0*_K*0onZ@<<~RO2KY*euqb#F3o5#<J@^MPWJa)4_Bn8!^HgLgFH-*2y<zK>}AQqA%J)Wg^eTnOS-2ld8+_BIGN1~rh-)#T!Hm}8>HUeMf*LD5^#1mmLktTyaCJ<?yns<%}W?7%jJshz(<t)m`Z2l@^acP6<#5I{9lLZQZ`ByKHV$*^sb0#^fnQDnm&W-2oS_1LJX4c1QEhz+o-tO3mn8doJ=fpH!68NPF<@22&z;c_|gCOO2jSNq@!MQ^-J>V$XYG*eDtUdc!c@C-J-BIm==gFBKp0^W&Nh<~sK2Zre=ae~~?&6~L*c*8%NY*u{XGqbH@m6B*JdKnFFvkOG1ECn#7|;N$!cp@u!0Wh>okJ;!olLB_mZKh6vm#6v%l*5ERA1gWo%nNj#=)xysQP}qiNx7$%wrlZ@3g8H<m)q#nFPrN!g_y^@8!`D4h}|>I<_w&lOevklI>bK_s*)4gGW=ACbC<fHI2+e;RDN`?$#~MF%D?%T%>A2^npm0lFT(8f7S^m5wqzm8ad#p{ZlBusgV$7vy12i5x)4!4V5DrM?*@RUc^}5u*`%@>fswkd>kX3k=N9_XsM92_Qe0_Ah0ts;$F)*%Myx*5F9ErrRAcH+pWbX1U%tmiu}HFtcwjBR_JaAsrfj+Rw~Lgh^jDtk>{3fg(8uQ`a|_>c1t!T8xmtBZgC5Xi;ny0wuLnN`=)!JZ<DU1Q;+s#$?0+)=`ao;=T2Y`xi$BvXvS&dQ_e3L*DVr*OqoxuI|1Oq_Az%<|AeYi?ks>^n1Jiu(m2RnYk1W6@B9J8flev=F&0Q4c%E}f`r|q+=*Dbo3qWj1H>Ar_CXCPQ5%hTV6!bfriHuBT*^nDh>B4Fkw|hCa`ngU~nPQq%AK)90m=h*sLT*`v0{Jd8C}2Ntz75nseWS21dT3`wF6$fhjVgnAza)Q2+KVCC$XgA?C48dD&B!RG^Qf?mg0ZuEW!j|vGuxm@bhq430{qjw`{#j{G=v!O;cHo|nx_tW(=`;^mv`LYQ4+zNMJUbp@|_mQ@vQ=xG-#Q%@0UGWjF>O6Y$0cJ;|Nh?=&iQzy<i8M=tbX$C-RmsnhEA~T1JCWG;y#b?@$ObZF$k}Pg!qD^9BY^AuK`oOIMtRbMW%Z6BPUo?KwnvR3*B@DG@u|%OMzGmZPM<G8jgu%PwvF8FHiJeSkV-db6Ftju0?`w^gLYkh@eI$m&m~GSS(~z&RSGz)$%D)DVK<o8LBt8w#B?!EJH8`S7?&t*tvAl#6kvRDa;qKm-HGu-NtbmX#@)*;K6UP#-5nX__`)n8nj(^OE$_ZNMGP*Vh3P-pv=c&JzzXG=iG;#90F*Z6i_Qdf8n**lP$4M|R_wtWd8a=$)giifZmdTex~X3gUjS#s|Y6L-^gR4T$0T%=o3Z72{1W>$z;~5KLf9K!A+o@CP43hvALmbs!X$iJ?({vrF;CA}T$h!5-iRXb(L_U{53Gk=O;;l^aPC(YDsXqqh8Fo<ccK#~&twURy#nNrxSsjJH={y7>(X*)>_L2ljRZBIVk#%dy4i1)125I%zu#Q{(;$t^z`tY;|7Jr$QjZeDPhT4?T=uWLVZ=uA`1v-9~6F_cGp5<m!Hz>QX~m(L5UhbNqq!iiZ*TSbz|axMk*yMfg)7V&W36SztEM4N=|a$!Fy(q(zCU+oY4jK#gvQek0GeBI>L7$v@HqoN3XmW!Xk?yxVnt<nD`VfDPxC7^a#*8=~Ob|2Oc#dYE#^J^bQ~J@}N-)S+4P?~Y8p${QZnwmxKTo7M^XozI3)?qggDC&X~K6h8rvQ`f~fsN`UYBIy;1`-V8`Q)a<rE0?)?CbKyVXB51Vwf9sb$8d@27ihi2Z6)Yp$TU7r2-#Q-HcU>Ifoc&P&SiODZqX!OKvXvnpfk}d_e=#gXQaiJJIwpbMJ_$wc!eUq`3P4|0~Ts{4zI|qfe3#X&EM6|De;m<D0da?-`#-Im&PhO-{`<^8PMB)qBx#S-b8_7{8v%|+L_I`#$+1falglxz0is-&uX7nUT;lSX_1!<yyfy&f~vRG6X%Of1zeuN#dF)OMUMNSwGU>qLtpbqFmBD!VxwVeLth98p)5041P&Jcga&z-2_5YW@w;9(T+#j(;lKsvW#B)>YoBE$Vpx~1Nd$2J<5Xy47Tn2R0i2|=`H(|ct*D%}NKdWYOs{8vS4A0&01;=v?4`_*gM1HM^B@C7t;)7l4Mk>E7nHRUMdZTRB}JiySW<tGkX(y8O_vKfrHmTcKVN#3+{F_8j=g4Q<$`#{VAivS=3D}hz7Uxx9jfe3LR+ybTTHMO0f7Y>PQ+_CsNA}u6{K!rhZiPlNl|31T!H&#Rnr8DRVu=>>j$pgmGln47!2u{1>pUc_pTC~dhs2x`etJbU`fll^%Z_q@?IQaa=OY;<jQSwM}pK=XDcF+sv+M(S=LT|)T$S{w7HDpA{u#%JTDG6fO}llZsD&2U&3wXFe{>ST>#l3O1WHr1u*rZm<%v)mZt=|RH&|cViq{|OG{+hOSIJNx!9&9;S9vQ0GM#(YdRpgq#B;(uIgY7h8_fTscEt}#@ghB0B4@cyxb3B$LTQEz1fMLd)pUa5j<YSKSd`=NZq5ItM|(1!?4q2E-&lsLL-W60lzJ~hq5+eS8^OZ);vE+)xWA9=##fXWB|bj656v!E2Ti%OBcOKS2Rfo+``S#{9KP^IZsD#UmM7|s#9NirG!{09BeH}z|tcaJUCX?5?HqJYNGif;=3FHY3nmx_Q-OBU+fbZMp#&t=9BL;rjbBUb^;`yR}2iu7Wy3^3^@eG>`fQT8964`i{%wOnqes6gXh-lRT%FAlrdk2dsZFHY-3u7;-Rq#m-HfTmZL?B<Y$mlYQa~7z*cqmKEZ8VPA7q=NVK<ZH&ni+9*@dJTL+`UQ%nSFR~Wq0;7T(;ss?ABZ=gyO%uGy(fA#NuqV&;{*e#?SX<5_Fe!63XAy+dxW8OgA{Nn%p8FA>Pj8qc?usARJZ4Vzxb$G?u^UapxQ}*$&$Z%_TTHPZpyj8WGEF}F*lXAr%pjAjt4hPvCR%>aUIg@GaOT&I3V0$w4MjjFZx`sY)GcaB3n%1>%5?F!3Rr`1TfC5xz00uf`4WOm41EFPPQ~p*};sjv;U;tnMVTE^DL_=K&;Ysqx+_Ctq^r(o%Jco>RP^HFbguwVSkPS0wOWu|Nm9{#kyk>H8Pgs`Q6|qucn|=A_?laEY@#q$bcP$I+MmG9&FZtNSMmX8o`@#q;+Ay15j0^FV8|5c4E3AD81#2_?Oz!GxSj0nGm$NUS(^s7@?AYxchrG~7sCTRFCbc~%xwLUDob(dvip6bv4LzbezMqR>j)u{9CC?*s@>rOvS)wlG$tzFzWg+juUPKK~ory27@gl6;yO)i;(KjY;BC^O|nN+GuN8y!PBz7m%Cd8AlZz<jE?c8YE9t)ZqQz&goaGYh0^WNU@*6zeyU!m=}@9!(V{WdxpQpMNrAM+Q%0xeXbkUqiZ9}lYb`e8bcGqQ)c7thp)x^gcuq6?bE=ejbo?yljtAO&CC%{N3F3_60FP|hvKE8!5DsbD(n^1n^?(Z}_;{belD-L7QwuA)XQ%X=H|y|Zk`>{4s`tHUf>*v1kU?nTw4k^5QPhIyzHOU}Fjlkx~)(7|{jr+L(^bhDr`TKo`{xr&g8h=@tSIby+iYMsQE=<qZaB>dmoUKG1^o-w@W;4<919>ET)|4}tOLIlSI2`O=u4%?OY3cLs4#}i|BDwd^UE!b(cj+7o;U?#aHuNNDgEj$5vxN78QBmAGmYa#`0V3E+SVf3{BP!%XmE=Pff>Z)v^!%ZAG77>ZRga8rVxF?{JBDZP^7-d@29Fr@bE00ht3?kuRGkE1WOP@^}G~VqRhrUvQgfF;V`zQ!8-5ej50XaMD*Ag2xPmQU#>@t=s&#?!G>3mW`0Sr<B>pyNfFGd6dG~tKC6~E6yix}Z(MO+g}M7t0~>;pwP#Q)#v_Wk}jkMdu-X#d@J%m1|7)&Jq)?gY+qeY81pf22IxD0tOf7_S*T2JRq=yX$WJqoqGe@mkmi@tpm<zg+?7MRh{&o=fyZ8n0$Dt{K{k-g6nqWks#Qalcu8;<qGj+P70JlfKRLTE3Y{A?rOeEq;?04ql(r8`SBX+8_|<ZfPHt^|_C{f%WpUT5o)#uBQ$fy<U;4E8w}Wl)HTgB%1bFQkRoWarJPkBBbDsL^msW$<l1M@UDLy9Pi5_7&6t`h1YsdD6L&Abk@bLC~Na_yUpN#OV78POt;kX$I;sg+B(#B!)%4-e7>Dhx{}+6PF#8`KXGH#-?H=RhiV)z6+PI`<FP7Bx64|Y%h5t5PbuBHh;dvUAad|>^&piF?lnMmsx9~o8`ruBbrl?C|2wpBZsq{$J!lH{!gQJrfWsV~npesHZ@q%;`i}^3Ytu_t*?Ysy*UE{z?ei0cx*?xa@Vs-vd!de9wN=i^y2ScArpWV!Q+C?0)3@xWlffFja8)O47Zk9ArM>YG*Zw1t#sh*S`Yg{t1pC_Y+2n5BozrD$zlGXU3AYq$iy3D=KkLjvb=29$so~;VjYncmKGmU-ERH{AzatDJMtrI~zgux5JiJ=%LB`Z>fN;_R!}5KagoFbVCA>JyH;ZtU>3NFcjk*8XoK~|7MTZHTFYu$kZ$Y~+MI*P@dMDC~(mrDH-kga&=~CshgQkeG1*fQ(+Di~f{sXWXF?eLpts*IaK|XR&ni|Km1naJU)0Z*o;jj_Fp|qiOjoMPA&~_zRm9G*pI&QBs=Dh@bhU@V$Eu<~jnr}R?{<*A=Qk|t72r3HRBbDTR_+o}j$)`^h9`k2>J8CTuomCK-9wZ@>=3i42o$-exS@%%n_s^7(orrdI2dsq<DL_N<u`FT&T0?tgE6mMD-{XA`jOVwwR{y#MmB9Q~pioXx5hfwLpU%8%0VvGTinSXjz=V=P>>YJ#LvRtGSw2Hh8+7j7F;H?1-jw+nIo6800<E8-&3H?HcA~k4VK!IeTSKE&2J?$)hmj$4nNWa%d)vD1%t!aGJ6cg~xr0-hd<~eI1UB!Z>){gTSBnv^==8+=4LXz%v>d@1ust4rkP^i+$pG<A?ESXxZZqkqaArYEN<lhntA)KvUr&{qN>9~>c>2E9NB6&ZCs{Wgqw2fHB9iFO`77*_Q?m|nl>k0UkkT&R{hJ^T=$RWmQES!u#wP!u+(-miXQYX!IU^J=Np7{F?4m(F3dSnNon<)*Q6{RRyX`FkEpvl&!u~c+66e*7c5nL^8B+`u3Z`#gZp61)SlQNw66OK3vdkaY7c*M!1{<disQEEUwFH+h#VAZLeHhNu3*GK?WKJ2dATO5fT|1}m_%w$z&e4d2eut&_2Dq)tV@ot;q%GIvC7p$5+<qN@*EjlSKSyv1%{EY$N5=(F3Z@8fpou7V6*Qw0O2gr@*#3dAGnUuCcjnkpd+iQ2Co3?p0#!iL!c)TZt*stgcAh%3LH<xXAWPiO`<3*d1>sa`3*IPDWE>OuGYR<0K0w%;FpI)&V=O!~ea@9Z8-kOiAE(Ce$U77lh@ii_R;iO)wRxVclZCTYlP^U>%zPz(nXtzW@mL}w9E>45wA(uHRSh12G>BnI12<FCWF6o4ciq9ctu0yM)*CR6_*q~X@%fMS(Aig&tdH~foWF3yH)^O7<)_Lr{dQ`XWtyTu1`J&DA6VMR7lE$!5TDxFHD#(SqF-$$pQR)F;6&3^$Z2O?8_Dp&yX?8+VG?xlZVFIO?;C;d_J%RURdSt+@<i92a;KsPQQri(q>JrFU(8>>qmy*i_5}>HQK+9GAh*PiZ+#KP5Q2Gfxj!QpT=nV{VEDMzkc@wwSBNB(zBZ(Vmg!Wx*oEUgIzYl?6d8m`QPpFd(eVudsyjn;+JGj*mAUPrz9~@tUqYOLbaT1z11voOPwCn-Ubw|!pyhbM$nyFQjVcAhYa>ZL{=%M?le)fDuWKmXRwkUPK>#5qS0?4@`N-$17G<`_H*ymCo&qWX&Qm^G4fihYqGu$+_-`PyELC}^iaC);s5ScRT}m0u!$_vtI&p$AIDRuzjXTukFNtxMR4*aKHa0y@9%^NCvZ>~@XM;_}^mlRX6j}=zLSn<1{H<jImNj4K@h`H<Dx)Tulpx+2NwRy10cw;Q$wj+oSM+<0*m#2SkV|j{UH+u<7%s)y6gTGW;*iW&;)+A|ZDzpkq+k8){<e4JE_FdO-cAs@D%d%v&L5q}>3FSy+X=+E0<jR_TsNZ5-i2>SO1mWhbzSz|bYV!h>i64-aS(_xiRx~Z<1`U_dPFtSW`@PkI~`3J5V)LX{@h)T`)o1F$)7X!!7=ziG=#p+!$V~2D#{Uk<JIK<y6#QTt0<IkwR5fkgxqi?yrO$3PHrn|jS)h63jPV-lkC8P9$tg`7~tt;7YU~)LBrE~#~_9%G7rjQ3)zSMHrr(+mTIxROsUbZ%~KO}sWF$8pj&O4Jy+~T4sgyb|3g`011dOnd<L>iKCG-tR&b|NcnvLZ$p5N(vLZ8iqHLhz==05HTr>nqYO=nrt;cgO4wr|xuO-##39Ck}$yUvwV~DA%1O{GVoW>_Qr81hzpkykpD?d*rOFbqRD--reHyeW}U99j-BzL~Ut%8Kv>yJSQGLM+$Z<I&`Uodve<`SO71ca>XD_C7?G*R;VzphS9^RggV;2Ot{SaWv`h!Wd%*qn~pi)NJIab1<C#x->`m%N@^7}`p!2GTPvwa|iKzO`aqR4yhh(yKGO=a1f|h6k#sn{-FMXwq0f&<ga-zA{j<E6}p63Qu}x%>uwBWpYv-t49RlEDQCH57i}vM1gi5=l0*9ne256q2Z{BjR5mXFaXiE0|*u0#CW_|-lub55+^+cQb}%dJbbebh5f{X)-s2mbr9l>44k{j(spJ}Klb&;$<phX^$*RaOV-*uuxEddQ0p(`w;Tg1n+NTxZPX_PsbNn&TGqD2UP4BTrBT;m*U*88j<p$3!x{$oJ7pQu14b<|WYN3F-#99^B!|JIpcEFo_=WRud_r<7Fl1(oq461MM^)321;P8wEFxB__lgD$2?a;M8?3Peeo3Nx9fp0BFg$Fk<6>>^qV22Tvng}eZ16(^dqtHKHz3|pp)3@7N0YR)>4Ea4pkWU_oq<6*&c*DzSQh|M0mp;l<`y&%I<wIwU3OgF*l>>cu%J5g6!2TR!5dIO#t2Yl$8Nz(9?RFcFKc=>p^h!kCk+e3EbEm#d*SrrmIQ<oTBYOEH|UWG5E8SRBUVKf&9i7idIq`jIe2dBhN|3$AgFg!EB6m99AMmK)5QQI-%==-j$s%~vd0xB5Ke3ye*j8g<O&R+r5&NAa5Z2D0L}@l0H^?{07Da;@xyRS#LDvY=rZ!YBN9xVl3lL^W^xHS(6TWfhqEa$8T6Q}gXcdd8heH!5o{coU=WfGLGh|3jH~!Cwa-@8NG)oTVp^Jr!yg&Cz4OL++N^F2q|%6^jd9^91+`2pA!F2EV{tleZB-J%xv6A=+ka9Aj)e4^+6)OVr!af~oI;#dhe{~cs${id@UbAf)KRKe5=10WjTAl(vxEJ5M?O^5Bq9Uk6~j&GwXc=PxMamQUj1511@^>iNXe&f&{+G@^c4vr0vz!ZM|Y{UF}(UqL#>p<NxYwHq*(!_zemkPS8}0LR7E0rYVEa?y?}CNos>;oiA<x4*|T|#CPJng=D}qMdA>*~$R1is8Rt$_qP*7eX=tw^BxKA{GNe)4c%G`+ro{aOk*NqqJ^M)M0*o88PxPz{uW}$y^9W(Q^^gp2`G{Bn`g1P&w;`_(%}bKTR=ixpBcAY}ti?KMC7qLyh98UXgWTN>-!qcvSR_Zx(=Snu+iUJgjEWH32Nk7wO1yVM43Uj|v`(BP*>57pz8V!Y*4RD&n3CJ3NY99)AVZt`Q>7AxrlL(Y;~IsPbj2B#yt>Y~hEh@(Q#Vc=L_)^IDQbif@{$sjBo1Q{V(jBpXXFY=_v<O~kbK6DZ4JZd1iglw!$O*^Lc(e^Eh7L;sumMzC1<EW=OECm2{fTO_AuvNoQz~vo<J)Fu*i#IS^!eRq*<J>w8=yBwP@s}v7?q9SOFsA5iN$ovJ>-i-JkWnkfUO{M8r5NS;8X>5iVvf!*5J6^>gy2!k6gD=d#x?caV@wlyh}1IJ6W^H=03=DYvWoz}(qvPfA{}L5*MaaWoUfMIuJkZ_$f5Gfy)od!$B6vtUWNULR++Ny7f{M#2Y%d8qT}JMZa(k_bSkEGCwYh_fD2Is?%Hi@=bHcuGkl-Ha${4iF7V?_6;cV+!XR#Ko{hrwGk=T`VqQTUq$Pl;u(G(boUbkn3OSIk?!*vySg1qeJT%gVFT=^PBPYoeth6nrAZKy0G%Q?2cYRM_2kL?Dnfqu}sICMAWEBxSIb&!iTvmp*(eBh}#2WWVrywiSs?#l}$&SNtMgsft1ZIcU$9pbYDCSTgqRQG)KC6mq8-(z-mCGnpmacpkKlZ%nZgwv`*71BuB_&ZX@Evd+uXIMhyr~SKU{p4P)LO6RIePu=*Ra(7F*r1d2eK!K^7?4NUf0$ZvUtXJ|@j546)_wb7_ujp0b5a=*0~3v=6%TD;T)9{DrE7sJn{UHhQ`v#^}a%mdz@R|lO9kG7Bo=OZ5F6;~cKM|2s(DB{eFP}p!FRq|$dVS3UdJWd=_{*I)nS2_~%8GMUfuW?~T#vt(UV;_?yNN^!M)=etBd3EbQ*nuHNm3@Ftd8qxq#^)Km4T6$0E-Uj_1FQ&{{2WVSFa1|6u>W}h8b(GNT$j+e)O4#ZqDUV-LrMQ*u_pu`QBO3hF$|pIIY#f<qBZulPTNBQN;^ph$j$`YRgb}n+|5vtk*xVGb>OB@o|R>0$J&azX+^%~KHPm@Mi3(>txj_1pLV&B>yM6N7WEcpC~EoWYLv}Tb6V5hBtT6MkKXV4%e=8N+Xy#UWEG8@v4mi^X>M4UrAhn-L7BODp;qcdO6;C0ddjn3aa_s1b>ZesLjeY$7pkuHuk7h2nZkh@6PPEE;8DD#G6L}25U36wD#+kbVYRTAix1A}T3aCpfxTGU{5W2XNU@47d*}LFYChE)O*Hk(148XLE^Y6{;`4$PT=vJHaEAGk`o;w3#flL#6H>Z*NF4pwnaC(`vFF7F({L<WNBaVPo0?sYGH+_}&idxE!oz_yM&#}Pysn^KpGip>Gl<JIcl^p!4!uRuF7124i1xV~lH^xsuF@+hybI#&-%*E>CAYU3wjaK#&4V)qa&uCag08Uc%k8We=1(DfEFv=&t!Pd$p2@!^5*Q>sk<x7_+zPnvjUD40Sfmts>rNFGznqA<nYIVTtW<!~NNxC$s7geA3!OR;`dFN3M1X;Q?tKc=S~l<}V)X85$HK7<;QN0%;Gi8?2{}Jv+l<t6F0oPyI0L`LR%8}P-eZVp0=xsjGLwv0VN!f`ZI?<3*zmn~bW$J6)NIs2Ytt-%>avKuUo9lF22Ge<eV`DCIEw(FQFM<6Eu%AwxAFNEcfO|J_Tqm&sR)n%cZX5**aaET;Izrzrt)wVW(wcR^9K$_T2YJnS$P_IN*q-k_82PcRPtrxW|?%}rUaBnv7S_jX>66)A*WPbYqFaRmy|?YCgSDYw6*vfWqXF<071lPRG`|2n^?P;1!1;y)$(oE$ZHY}1W!t|377&H4hU3uZCN!La)Zo;BEEw49EMm3=%g%b=5uS|o+miNFANfq2zKlt537{#UcalNLj7Hcvd@==AP@}?VSbKeFz)u09=*h1GmCm)PAq^Y$^=WQRA%3|%<uZWneYr@ZDNTVW2m|cJ)oTEEZB5@MKks;<S1)qF_nAUMDpY}MRrd#XE@#cZj<T0Vnj7y!J+0BENu8=kLZfuMp2BRQ&ak);B#6+?z*{Bt^aO|5M!{V*PTst+;tvOb_iJv!$64#F<v6uK|__C%h6+WL*;O?(lo46m!G50%6$#H!60)>fOXjBgM7F!5ZKaQ=GFq9+63w2MR>QTKKKVP2Oq5w!Dia-uzo6Wy-?4d<B2k9a$CpkPE`GJ&Hk@~Z56NA6un9eyVvP=)=X0I-@s;OXdVGGBy40Q&!Ja$xMIV(sg)0q0ym9b8H0F^(KO2!x3hZ9tBoYM4y-vK<B~J_<jOf=C6)%ndpmcnv$s0jGgSz3=Y#7_U}#x)B|pe*=0|O<bI%&Zr`u_Jq0{xUv@uTnE!C0fS+{9<CLqXc?WQ{cundBA@cN%WrzzJ;(TFSQk>o=ME){K<va35HyIfRqb#50{kZLqlw4AL~3lJxi|M)G<jowQlhM-qAF$zIFS;d090^X6yn>2;XQkEOmGDJfeX;NVA(liZ&h&RG-r!!<4rVPbl-*&n=g8^vRyiF<NO$e!0zMTna)h9AGLQG_P!vKm_CZ2m7M4EL&EErKFxMsmdYY%rNCXxGeR@Vj}F{$CJ8m8NPW=#fRhI62|FsK!zb7V0%7Oxh>@9(D_C<V2(A$pr{JPc|@Tv-!x_b$6S=R!OB@^3{Et{UHXy(hUrol^3Iz=#d#oxtjJlU10giJhHmG|};LU!f!#*Lp~Qudhm3eJdRzm7;m2a6qpNu!%$aH-m=dISZbfP9w1N4zCy{8f_Nv!xs_X6-J0H!BAyWmkc-vP5Ex<0V2xQ%z#-dPAqbx0mS+vaXbeizAuTnhia!CRhxfm83~v<Ndt1S*KV_5Q%e9yg~kHPL(4{|d2y#7HA4Ug$n<QA)=ufII0=x099Ap+urR2Wf&r0VUhN+4$B8=0JvsZ>3OdlejNg5Hn{+I;Z~F;Hk+g|zfU-w*)<Y!jbn;g^?$1@iEk)^ZVj}d_A^gIKVmgo@l1Y(2%0r2|4U1M`oa9m;&%7oXTY|*a`6ZG*r7kx$UiA<dsl-xIfV2@jv6(i2*S>8goPdt?dA+GRR;0z`y(FUzn%_W&i=iSrTJ1LkU=o|vl5%>zTj)cOHa>60JC2OAoQ|l7V5a!Al?11GJxwB<xMBQrUJg1lwP&NT{OV^M({6Dd&GmYf;&It3>A5$JSYW8kRjL=`fdKceOV4KXE2a9;a-leiOX0+wA&W(8D4b%7R0!?#y#(Lx4UCc1)o}+ejUZcOlmPCHGKQ%jiY53NuWCG9XX1VTm2{Z3=#v(n+KIT50gi4ERPHni)(zChh1o7A_X=r?u!>0J(Ht^pK*eC%$Hwj8KvY}iS5+pRvdZyk_jBRe{bwR1RNP^Tjd?Ydf8jX!BvX@@dYlR!x(WysviZH*H^A2^sWWRevcmSOv%Mb(qSM8Ok@E<#+Bd~muRGLHc)7mOt0H0CRK8feHBMvew@RrxFBpb291#ubrEWf7!64%Sgo1kujW!cety{(K0Q&l=Q<R0C@;{(d)+nOJ9K_l^hlG$FKL_6nhgVWI*=BZV%N$H&$QD8ASjP&C4Nu2obKDwgdxW&_?g&jI2(lYtb<%HWf+X8eL-b0_WoTFayt0dzJR;J9UxlL+$Pxxfith3D!-P6Kuz&egLHO(Si_E2<)|CB*B9i6LwpX&YnzG?c!`UXb<r6>@-3GeMPO=#50|~N-jY1d~`XP|%%nw_umSElIetrQN^0*YSxxktjg#a=i_fcP0ks`s!BHMn|dB_Q0GuytP6zIjQ8t<|3KP{|p_p)V_bpG2XAemPgDOWgi8#R&Y`e)?(S~C6RKKP;(s&xpJH{}Otlwde-FM$#0_7AdjbX|2UP@29zfWnI@4QQWEN07X&@Xmr4I}78Iz3CK;<Lf7ln@aJO@Z(EIA0^8i>%+%7oCF;Z<8WHcNmn%QWbr(rLS+lgjpQ8PKKEMtC6RktF4ij$)Q#QsI$XIM1|ZQl*k|X>C_`E#vRhBh-nXH$7VG1KDsju+C5+*hWo*a)sgofY{w9LYUDq<I`3_ja!L89Pl`G^wNwFdJt+-g?n^P*thQ0DdKDn7{g$IX2kPxYt8~+mcTZeQ<zbVtxh_YS)9sunq`WJO+RD?Oua#IC$5<yH#tJ0&tCtS#59svx=w&_UF9(bY`UcK-<mH#_1kQofq9gIH|QzqsK<BZrY`&bprV77P})O!4>P(BJc;T8Do@D9kIpwU=Bd@*#o7-|kN6l5Bh;84jO5rH-0lEy4sp=+b^WFwram(#Y87l2Yy1a;1+aohNoj&FyGD4TF*Y5oO%Y6^)Y-qJ95Gz1U@ZO2Kkd>R$#hMUh^t4iq6g$3qN15~VSu$SKW54mLW>euF?i1PP8_qhW4<8rKw5|&G%vNhU9*^yIx>CfM_Bm-ce@c>^A|K#%tOl}!xh+v`u5Snp~QJ)!8{l{!b0$y;B^?m?PXIslxMzmRcqhx2Gng`(g6KlK%HU*=cSqB+d!ZMsaaETEG684@EimnEfGS@#1!n*S$+`XrgfJ|-chCHx!ZeMdi`0V7;Lr}AXx3Tbv)FM>BaUkVSqXyRLybBSSTW<@RdR`2!vfJ=#;#pf9a_&5B31n#A<Se3@CHi@&;dIFkpZU63cjL$VmCOW6t5R6sq}=}mLgrH!jVzJ<k**g!2|01tpY{@`1uGbx{HavR%$VGsXnsv=!F+I`1IlE7r0WGwLQWjE8c3d`_>{Q<DoAlVM*vHR(+2$i&maFUdy9QmBxv^su>Ts5I}&8IPvrL1FyGkS8kW}|8)H2X)W%q_F&;Y@+PZdkckfK;ExEGZdVA>qfBlCNtOJ_^r30JIhT2fr^oFKvE})z{7&6@D`orSF=+4U)2GpM1X^Rfkn8!_xWs3?>R@kX@$KNDMm$R&E^Q?^pgaTIIC(^`u`4GM=QHP(1BbE>16d24SYDy88*uyO4{K*z9y24Z_Wb0lEmx}|Y3nU=00|W#H0In2PBOM`O9qNJyR2Gq_6iY-nKzO8dLtudgP^SD1|L{Z2q>C_zNE<V!GaL^M2FE$qme(IhLk<1T;;K9MaaP6hJl^M7mA1U(Ls?uHj5|tQQ-AZy{`MI0yb#mIG}efT3zODk#ZN8#pA!=e7F6gyqntKOQv5Q;StDcuVuA)1`7i$?bqQ?6@g*cYn3c!|`yC?^96&%Ef`NQwe+ueukDPPPIoA65cx>9EEtJQD{oYX9-bz8IQ)EP>_(JP5`h$sxN@V)AGg^1|kzW#LH`a1vGMaPARYyZcN8~T00+8a~3;sbmPzsA_#9TlZe1!vuh=~OewjHd)bfB2vfG4Gw;sFBTLBxB%^3r<&3l0)=rLiR*PlyN>xc5WF);a<zI8gYN6*qo}DIXq0OdtWV(Eb;9t#`Vdn84wEOBpG~29R*8jaOR9{Kx|e5+Zc{j7*{LDiFDV<ealR2U<r2dEn8Qto30wWK3&^2ggHv3QRZyA|MTF!~h)!NJgUmi~uCU;(rR@VDNvTfK>R*Kn0kIhETu(6c7#!JWDGa8dR5@8&XtcAwqK!x`S}n=RxAEU+GgOn{0IQ=Uq`prVGUdJ!qX$;-3)lFtG)Pi5p!$?e_>0Dk|!P=ftNozx;6y0<wTqfSU|Kw1?6AQFg=(o6<3@PosQVZ$FE&EseDdM)6D9iga+)I&-d^XtTtg^7Ca&XJkmp_?QzzZ~$AS%m4u@h@gN}M34YsA_C$;{C`LRGynk!R3HHYq(X!Q4(}Zi2#gT|0&HLc6)0c=2gse`eSb?`%BMK~jIv(&^Z&+K=fpBzTD@93|6cobPHR0@dnv{K9-Y3F)#t@Or>r!_dwo8Zf8+nP({cTKWBiEab^BlOn_k`N#n?XeuaREIlg_tOI>j@-yj1@C-%4kd|JeWEKi>LI<@?Ktt$j>urSnRsx8k38N=xZe>29OE(=EP_XY?rjUDiqKSB!tY^lI&_^FKa~(;rKFE0uQs+gYdE>$rc?j#bi+GSV6Sw!G3^*1wg?E91QLMwgZT-zw|lIqh}XmD1_4V(T%!d~9XCZvCm1b_VQv5GG3+Cw%xOpX@U2LYyDVR5&%JJZVTDOomR!dn~Ly7R?5ObxY+U^D-_IQJneGXS>wR!GPGAC4fwu{l>>4u|4UM=n$GGh1W@!#Pekfh`3omnR&Be+tqu~o{Ep@5_<w7?S3N-fb_>-I{v@rVt=DIkH3*+akEj#Uben@T<v;<8K%(vg{-yu(8=rQ<=#=X3!T;EeGP}gSML=yiqu#thP2T*xjxg<P!Pg;b^mVRzh<EeXLH}!l+lbo9esC+KT8x-n{%Zr(qyzoIkWrkS#mC6)ZE2940d>-pvg~RrbO<-0?|>^)x!saIyWZgydhJ6h^aeBsY7}hwi4nAr416tW*<Jd&cb#vY*RL+QbxJ(yhbN%9X%e2FdHAOPr^Jm8{^_bM{9I{<&*MG*c_VnHaFW`2FGWP_Zg=L#wDW7^VB6wx`cr+S;EbP-AC<*CgT%3s*epFmX5hS7l%0mhuT0LJ7YsZ%w_B8tW}9)gw8FL5oX6UO~IERY+hOYfojU2IyTJ6l?)*~Jbp4QE6xdq$W=(86<v{AKniuU(MeYznw1dCNEj!QcyrQ&G)pAWNTSy9r*X`q<{%|8i6+XOejI3NNTxZCOQdYith6~t5{}04nJ^C{b{nQym}25}iD&52n6@$mQjx?hY&de9)-I_LN2@R)Lv_N~oRUSv@sfXRYP^l!z~GKiDWju|w!)XRHsfrlSI%aRAAZzmhJ?ZI-&q}+&T40T_pr#CHCoe`3N=wMG^}9g3{BOQ%7hFdT82SPP{>m{d)a2>k1{E;()3^dqf<5(MGnFws}dN+o^Rp2@Xbl4Wsi4n9uMj{d@oB5^7!XL0aU%2a}_-@(d(9TW0DH}icrpPqr)QItj$`Xw|1ul6>0-L5ycozT(f@tDAzolpHNel^je>HeX2^nKCW3Gmmwx$m0HQ=?Gnps_S511+8Ht)(s#M4(ryMxl(4bu^SLYy*BIN_=-SL>s;^6)SeJKQ+PZ8SL-ss2A<@yPJoq4<oTEqgcp&stnZ9^5o6C|ePrE#gc~Fv;G><|_V`&yeQB?Qq$#tUFQB^jos5uR-6GP|G@zd6)SygEY3XC&tOr|Qc1P&1>AO(uLD0ElCmn~!q_EK^(pw38{$}}2#QO-aV6}=w-lT26SEDRQ9C~CqWz4)_Ur#+YJzzc4k)tksd1q$UaJgQBE30-j}7D!a(OaYXZZVeOy(3q-<BO#QDG#fGli1v6{8y@O|$)69<9h<N#=i=BlU&7iq#{9yFQ;{|{BrH=DizNBu07X)Nc*aPqC^K5I%MyhHXsliRzH-j+b6wf-z)8Xw?R<$v>{*@sP`OH1Hl7^2!mn6>EVi7{pHE*9GfmUP=#;R11X1e@(Uj5DgL`;*fS85(T$pEJUhcjy4g+fpt!h+Ny-ugosd}n7IH-<Bb-0YFqfH$T5_cJ(gT$l8oJSc0HD&5w^3c^h*>Kjzvn+RAlY^t$#{(bo_3)s>duWG<YK!h*k_QbW8<HqJ@OYrVIPNXytjdH{Ugahn9DhBIwrC9;S7D<YBIQY^JN&h1kz#Ypixvrsme(S;#Q5BjV<)@E<MDW=W*2i+vOpHE!h7qQS~XQX89c4}tKaILrVO6$sXd(~i-lbpXK5ftQ502qm1c6Rn%dQIm8n@DiDhYv<gz?!QnE6=uD+UbzB+AnESh&k*Yu`mQPf0rMRjHB>OxVM$z7)YWQe*<RFr{f6?Zj;y^N`J1$mdS2MxYaXb?sDBcL92n5ZqZOqQN3FLQL$$W1*>DD#5`O`(B=ROShjiR)Zf=hLcZaU{vbnMkh2{LOixjM`My>3v?OJD<<gRPuCm^Z=7G<0h9O|9M}OC+O`lY^>Jk@pO)Q^e{#&p*!jR5k~Eti{4(fjrGNr1H0_)-P_n>lhzt#+pjyW7hNPyj8meK(U7#mIyGEtmW4_8W+{?N+BVc4Yf;N&=aK%DE~je}VrSj4Dp|DeE@F<OW}`W?gg;k0@O_?}OR3@bDjU)1m9+jQF1f>?U|dv{0~3t=pge1n>?@2S*VudwvoJdA*Vg5EwRsp!rn$&n*Wa3AT1BnJ3hJKObPGFbH#%$(>*|ne9$P0vX0o<)jztdU&Yd?zx$_#P(d+#byQMH{klmL=4m*eA4Pr9FNxLlhv2U!aZJ8=Vm|sjbi!3Zu=tOKPAYd$Bh+?+TrO6-<=!KKdM?$GX=6a#T+;(JrQP@_qcoM=Xp;Y}vO(P$i%xjOm>5_Ag^#q8_B$UtkRF^gu+KytCc$7OV9=^sbT!60Uu1tYdG4>Xy$Jli_#;Eo{2#x%)8tRBq3^O#43m=2JRX4*u-(lC5pJiU|s63F2j|~kADqH!o8p@Gk8_MIkplsQA+QmKmj=r+x*$_Qx0+C--HKgEVbOf7-MrER`=SX!XDx`EwVledug0LWpL^6Z}PJEalm&?VaBjyQuW(OT}MTL%_CxpCULyiy;(SV{tM1`~H0OG;}29^mmPmm#wrOMqL2^KuADNB}x&ew#gRQUC4zs_kfl?@hDP{dlJTN-P`_ie;K()hDdYVEuZ7bX@&9Dl_0QY>+m@j=3a2U@|wbqF4%L-hMFAt6Db2%_AO7x;|06J8<!(0vD&3?K~|>FhwH!bV3Vh(L(y0_!{w^#`js+Q-Di1BnTVTp<GmQM^`XnDsz(VIyxuANWf9lh%lT(o6Ad%SKagwbrXoud=?q7hj7djnk*3_NT>lM(h&XJEx6aFZO9Atu5tG+EzZK?s59NoONC~t5=U343`&5pK{V0XPsVU#qQN({pzyqwbD{->y&mrjQ*2S3om}3m14KoR(K_}lG1Bk-k&f^i~DVy|M5mCWAuBy$_&>Z+V*(e#&#)Te2wkA(cy#@R(tiw*9o)7jkIzw!5~vqIEa9OyEds=%F+ah@m(b4YIFZ>lr^x6$M<F(|DiMIw7bq1o$;A84Bd<{|MYg-#mo|ock&Y^D-{q%Pbe4eHXeYo?2V6JwXumA#tw(WiJ%Do633rkEuB@$>kfh9LIepB5g1(fdhhfqZ=G^Jw*OUH-0~}(w&|^psn>e#r4TJ0&4=nnEo=<#-zBONW*=a*Vfk<49jhE2BeQ5Y3Ee{0EQ2whRsEGY0mHwf!8Jrr>0`1|n~Ztm%5IrFd(KMF+cM2zceAdQv1T^TPRnG<MW$h78f8-CLyT`4Y9>$ifoZLiN-OKE8V!3?HQOi|&M$I1bcRYR##iDojd;So6kqEwCFq?ILQeY?U+UCjwHVKNtJ8TaeLU^G5Ay4Rw-noI=L4lz(uuK@5tL2~CxpEfOG&Z3)Z#j;rc;?d6(nmYo-f!&(+zoGG&Z72lp$Sb+-$;ST^2mrqP)9o^}h=QO9TXLqCgm_h+H^igMopddm*PYh65Ly4jQ3Fq+Tr&5C&$lRNkvRW6j!{AUJENRhs@JRv5LBy^=RNkf|$~RTwpWnyPe#>gWo4PRDbmIZ#AGY}O7lWKPb&A`ApICp&PF^JYOcq2$hChA4pKq#+23aB|+L;OKVMv#{V~O{QcDqEMOAxPV}A701~!vIdCb(17vu$;86M!a)WZ5QKq>GS7CCC`;`T=843jLka&RvPdL3p0=ojRE%|{8UY9Z0rOA*C?XP0MIxCv4U;HwKGXw?mCBGr#Mmf`QY>baVPIeYU;qFB0002pr^M(-;0%nK);}4*QD5@cA-q4xbg;ox7y?c*2A|4Fv0-(^Rb=@K1?7?Qq(LM#%TpPU3Pbq`Cxwb7PQ-74H4^bYK|IY7IC8m65jcup-Pt)dA(lI!E`b~hBCXG-O?nb2_|{(l=$t<Z6tr9F-y5O|0nxo00$M~IQ_&O&!z<^_Dl5O!0)A&8ejE*3tFRQCJB>AOVslNRUmKs-X#C;jn-h142-Es%_E4^AGJdL@^h4zPs-lY#g~62xdu_+sp@;(nVpMbCx2!ljl7`JCG;Jv#z_*hA9sFW+lAl=Vjmmc!YKMCH#}F2JAm?=offCw5q!Q73(kJhEg2<+9L)c_+gJek$a8y8DG=r-G5A9tD|Ijg@Mkyr^=eO{`8V6~_g(x&odr|TMRAy;T2=ZBvOB(j0%_)bomhA#WQT$D>Kv&vP4KV>J2iPVYoJ{bkGl^wFZh;>VR3{_sbeP8x>?TEbLGcAeB8#=YWh;jihN2z0OG$iM(8Oq+d_)W~TsmbVevp^T<!tp_YmjQn&BLVy?LcKcY9o;@N!Hy99K-<>ytdl-dyH>N*O3a=y@5m<n$BXiJk`Q7tbm(}e67z5&jyNGCme|$`7WRtW-Y3Mk@nb5MlDa=mKHrMBG-&Z$cC?j2{N3-n^d+D0o^@$wlrJ~)p5p!m~4<S)XizQzv^=SJxacIwsfYUe_qcdbO4P1Cijhd0twa$rxdk;4p3xDLq@3k90}beC`bZKLz*`!8wvo((UhAf>>uTzCv3sbbSEXl`EPkggnx{P?UQ+$W9L&SgM(?INSn$bWxu|msShX*flo5!oXzJUwBX|~SieF1k2;!p5!Ufs9Aq^!kA4-`jJ%jrAftB$K4=YC;Y$#@IMUagViV9vFhj1Ap$@MZ&9L&A=%M(u+q9xvxnZ5tBCo8@>>tm|TjSIwk0AG%6t0$Ll3;JJqJyflpmaafSVv<yC&yfRwW$iHv!l15o<(Ry1Mfmq6dzdnByF*X&>V>Wnhv>6^?-`xOZDo9e#z80I*_L^26+FD<Bbjhq$82H+IW|&5yx-jsxdKFiWyK=aOOAJ@<fWDU>Y2rl)gtA9DbHkJ2s`9DhIa`TUF8y#>tn6IT@afX3n*5R%tXB2<o1m6`}UgxNiOtvvLjC)^vliJ7O}|bN6lpAJg3iDL+N<X(68jt(`%sv1KGO^GN+aAV2h~cOiI(HpA4_&w*_7G^J}s5UrjH5b(Y>hTw1GKM;`}2f=Tb5QMx;@Qy$s(idG7GHu}VgGHE}?Z&{-tjiWQI1~F@9Ful12tUJQv6}>p_g5=H;S=l+ET-L*KerprMS<R5sy+I&U$+3pj@h8#oK2I6%g>}LpzRL+`8hH-_4Z7^8hudTaUgg?&O<<pVIA{HQgYbG<F(}|lZuH3s%9>zk#wARm$<;8wN9)7x^yy)&hIVdLA1e8LXtr+#w6HKY7kH1peV@Z*Q4Vt`)D2#zwBKu|7rEU^)DBtVPGS=;le!bmH>ET#LAk@hJ&VO$&E}KKn|__vl$Oz+P-j+y2r?qr0!eOWGRsg-i(y@f<2n<EQ%l)*nth@<UH*tMv^)m#8JEx-JIP9fpP?r)uKS~edb|$B&1l5j^p5FwSi7@zel#Iti`IpR*VTLliqX&JBm-|yVN;uO>|2Pg5;M=?SVdXqv{~TDD(L-Kcp0wItFUvz2T9tS6UsU3-?2h76&zvEA`5#lPhp}#qxjT{E!7Qhk&&MbdJ;;2h$1Xh@|=rZqhhTQ<K?c0O_J;FUPRCz67&?WI><@@4@<e9KJzbhj!jS>>A0P*T-qXjxlK_fJWyRgiz5Iya{T4F;rh$1rEzA#iZ!vR2RNhHywqs`v?{uw$I$)*5SD!O({jY;CYHm0+EGsB9HWBoQcbZx5l|g0>2>8VuK_@vBaK+^2B=sgb10d`3QLfn6x&Xka^>K??M<m6r;k{eZd<8spvRCsz_!T38U#QRD^@a1J5g{Pwu}g*V&LA%$UUbtD7qP{OkS6_n#ek^vsO_zEJ}5pg@+C;88?tvZ%{y<FOyPCKT<sUK99umz$o#6g4RU8FyegIpmP(kn+so)}-9n@L8ZZ0|ZMhm1e}TSs4Y2XFp8ozU4S&TZ_SO`T0HDfbcA$>)(CBb5MT|kCon}sl|~i@JZfvUL(Z{-!$W3w(J9V)jYok_co4fwBdhR%}P@}RqH3IAeN;*Sx^$=i@tbry-;6vlqZVUPoqHKAbh{1W2<bGqn5iM{{g0WE!_dq))UvaE@R)b1BgZX?|dW|1raR^K@4)7%x+RvlyU*VG0TkXS`e&JgaHXdCx16Mj_?q10e=aT95~A-^072FptamS@i}jaxX-!ng3UGpdQ!rS5OtgX3SJ#()HpLNh^RR1ybfwRr_00=^?UfzaSBjEyX692LdD;u4Ac=+$1zHC&!KVD+vwQkQ^|c%Io5}J#iC}2uYD@^i^3tAzsiTJ$mS%_!!;eY6z;TB#u^y6g4Y^S?I}1*7gXO1Uu-poTSE3lMC6Cfu1A3GAgp|PT0^pGSZFEv#42O32zEy+ZmkF%kk7{)Sio%nKByw%Xhy6>H?&HQB1Wi&$KT7zoRy8xsxdCigHgsUqvR03#?LLm%Gn2_pc+`t&>VakE8LRv8op$>H<(me?gdtcp9MSK-h`J?*_=O!tZxYHuUH6_TW$3WlF+d6#NaW_PC38VIZaOWGMnPd0@5*<mfROJBFBISuY+YS38EWx0OqjzN#wXGOqR>R-vuURK}lx~q1p(%k~`$t=?Q02nbTtOPUPjk`zojz^9PR@M_G~33plm<=?)n#1Tb#t1O4t$;{fl#PF{irpTW>bZF?7Z=@^XMIL!dB#i*A&+A<p%SnG3bs2G9%H^m18TJZVbvuvnECYwWc={7$M|LHtJW|0hKdl5;!(j23W^+6c9Rk3o^6*z7;7==+60q`KPFU=j_;b_vz*D4fs<rk1!l6rY`Q?~az8y#anewes1Io3cejv<0uL*DCgp4<$r3;i%<4!gRu4a4E~;&=5F<sC2sM3l_aW4*sR7g>-ufD^rLzdFRr2sXx#FMzqqF!$Pc2ay*c_41X_U1Z-stVEQyyAyWoSIX4v1rR6`6KXI&%^>>?W>z?ZXK=CxUpHX!1d(>Vdt{kEGinJv7QWv<LhoS!C!<K(gsF#S#S&3Nnu4Wpy2-pH#CSd?BD-FwCqB}!yAanl;U<57`+bwp<?>=^rJ<CVqem=0@JqyqmQvH|LaN9rQ6i6Ggh8|q93BbGB8mg%>m^^G@9A;s;l-I7#ZGv|PC*I_EfbQ(zZDa%?XZ|C&a~7SXF-ME$zw?etA~y-Cw~<6RpECojtc>|T5?zU5quZ{>>GmME<^}bJ`XXqoW6gw*Fp}5?m~JR?9bpN6YSjv1~N=Lj-7=A$Z`QG#j$O#lBl8z<Jm%n44NQLa}oCBi37;>21DKuLexm{WoQAk;OK-(9F~*tP!g2#Jt1hMQ@XkY2oEwYb$vy~HkZaRLXdhU1i65fv;2!0qP5rJN$oak3|Tb+9$J{ZcN6Zpoy@GN8W72R6%b1xlG5Wn)tMNYulkA^F3h9z;V1<jFZ}{6oi^f@h6QaAimBRb6xTq%QMy@A_pvg3Mg|=GF|I`tTg(-uz<N*&bl{2+#x-@2rUL>>a|_`?wF)ndR?GwcOL;qJz)kK6H^jd5!4LQoB*v)6`i%$emax$n6smdp<)B!_s|Jy_I*XD56}|fKz{3I1J8U#XBTbU+MN>&G5`oab9L638&$UK&C?+MUg3RO)LO9W`h40fQp>Jxy^np&AKFy^=!Xz6+92fVVXzo6w@@wuz^5LxZ#~W=M7{B~ylR&)f{_nsI>7y*o9K)JO@OvYi8SP|T;|g2q@6J=M>DGRSH^_lFRYIG;OT|l@+n8;ofu*^`>{2f;%~jQA70wFVKC6Zcgqbj_I1MquPv0oP_%AcJD&6o<B2eaKOMq+GLj7GxS7fi>&c87x^2(RpMy(o)Wo1qMI0BX}Q=V^ep30I^RC@@&!|*JuXMrQ}CxJ|DUFqffk75uDk9kf6He)!#-{fa{K=N+8OCn0^>bNd!MXJo1$_zlarK!MIwx=uLzw|P#ueb)r#9M$}Yx_#L$16+!5;P_Eo<<vqn&Qa$5N6IwiXfdQV4@Sg8J-FtiNLR&o&0*VMXCkiLD3(P?)lf$W5FxkpZOl-&(hOVMXAQQM@x~bS_Z~adJ{Dh@SzF&gFhyDfk|2Fy;51aO7FnRm`6*z86Vo=omxE6|B(use49!qe=FXe`K`Z3o)4T?>XDli?uRt&MRk0z!XU%rUTJ8NMsaD6`Q`_RP`r8OhqhssFa10h7oha>=+gNj<uL*xOu8e^K+HDxaQi->$l5B<f(x0N!Fm46(X_$r*X1pn4ViGDfp}UtQ<RDW$==ni>HCb43*7bt$m`vdaSQc7(XM7O6>H%c!$TWx$H1i8p>-uZV;loceSm3^;BQf8dmkm$YboI~an;D!38ooc_#%H(AwgZ}cz(+P&TNX~FS0<EFv;5nx*MtfQS&A@rgs)POwFdH{U+_d>CY-^DpkD##g+50B^SIj<JBhrZ71OpibGWFz=o7Y0W<jP8*?&GdB>C;u|GZmgdNjKlplNS2twn%jE4|lSHpiY_yDKQ+a25kIpWk9+B1E@>BK~8Mdi?H@1eay<(PL%ITwG^p%0uZP<?7vB|xW91x^$r9#Ui8;~`(AOIG{mn1U+I0cKXG%weEXo(4Od7N=EeDn5a7Vc+a=4g<Fg)U#r|q__db!Y!t*n1#Fx7v$wGGCT-c&TR!v@Jh)1`?~@#!fpfT9`JwB?xaw4gWtMa!Pd4XzKLyxJ1q)V4qgypwNM_Q?isWIaIHZ0wpc3+GbWVnPf}tFcyaP|1y*;&HknJnKm7D$xkDUxnizh42yt(}<bfuFwMi2*_Pu^j<bf3i%+o*ton2t~-T3#6D0+_=OyM^Ua$n7GKYQLjQi0}WxFcfx4SZ;&n%GrCTaP=2CJUJ6n?m`|RA=Lf0x?PDkh^&`^Qv1wZj@*mPHG>SedtdDu}9nbRi|hCmu8jeJkvR2Mk5pIQIzz_xH*ga=nc1sx_)1UD`|5Z+X-b{46qRE^cB1N7-^VB&-sU30ZQiF$ahdZ^&2G^64UhS#kAT6Ec0`-^hI-RSR1Ys&S(-qd~zHXEK$Ng#hV&!Gk{dJbG=lm>S)D+!c9eAW}4OU0L*RFIW;&qgN3qf(EKfW<raASKuKo{`{j$*tCv&x6;^O!h8rVLFf^O(&M&le^%$61o1X$8c;H~GNO;sJ8rh*FT%b0onF4U_4^v5UtzD^IrNNDui?W12+PH*=y6i#5?d7bYA|oJuf>qPxpsOMG{T!w|o@ER2taT#KaU~G6Vs}M-<(=CS^#q(~hjHP(1Nx1M#P-JHk|}!8vCyt^w^ERV_7Iu;8X`$yodc_Q1Mzd!)PpoLL_*!Ai+A_rOsK!3#TUm@&&A~!QK`+yW{rsa*e)C+_zsqnmDI4&Jm19A(5R-tkc)bXBg`3xHl>%bh4DvnUXiGky)T64v;v*gp@pJHtWHAx(~c;Oh7)A1F)dYZ%2P&OdKkPV=~~LMDv>gg#s%HtSsI0xc_V%BgaMl-9vlnuVW-hZSzi`Vp~YdU$(Bq3))Rm(Uu7z-1n<h8)|kmVQO>kQ4&Yy`ct=UfpGrBL&CBO0+$Nye?I{V<YlDzD4u|j@??;6w<{Cx`Y?ccH8Yf>Jc)lGzUyk8mWcsVm90BhMgu%(@u0Fl{0U+}eBnAoGOps3avw$VKo;Z{G)Kq?0=Z%|GxlEthkDe4UL=&S<tCvSmto(1gaA(-;tg&LMq<%-Uq2^+rddU^*@jL_GNR=ak<{MG?BqC=9GCz$OF~{uFt%|zdmxzwuYr#nSNKyM@Q<1rbxQ!A2axOCUXFo&FD5|96%g$lxd*CZElP4hXvn7PF=;T7@QX#n)F!5R1XjXQkE6Q&@Ga@tNmHpYZ-C2ufjm&!UDalx#?I2g();Gbo`H|S<l)obr%*yjw5#oZYdH|zHZy@<}A^D$k;(2lwivqE1WkCO=EcL}Ymh!hV#HiJZZ_4ISh@wFKe^6B?oeg{tbH>0io$Vn2EZXyj2TVl6yn^d~tjbEP=ugaRiXXRWgA~8t$M(n`taGyieAQE7;Gq;<3_%y07QOeFAx9?!i_!<xI%73P9W@dgQP9$iU+qE|fjUO`Jy^(EeS(Vp1aMf=aDo2vi(Q8)hCQ6d=}uZ1ZKs%k2@F?RUZCSjPtPsW)xR=by=J-uRu(t?kVB8~Z(;9vWp?Vx4T+J%M~q%gk{W3FV``r9)hHeg2lmD?rgpu_0%N7&mjyh&GcMjEUaI>L<R!!gQ+^31FLwpk#40r`qep&z7VM(XfaPM&@xWcNoA}$?u-P)GZh>(Ry;D;cNPy<YDduoL-RF`T2#@Bv(M7#s{2iUlF!Z&Hd|nAM-o;W@w+QcB;jyoRRDdRGr{?!$FzOXm0)@m^&L$BZ)J&!}_0=|gHpDxQAyc3EGYl0^J#-D{jG$x+3(+Aau#A0P)lMc~I-ZU}(a=-EQmR|VTZqRl<AQ3_3I(e3-oY*NB(^PVOsxR1kW*wXnsX+im78QMnJ~-9kL~iF+E!F5A5ztZaYb1mVE8muhSInZVh@!n*|Zggp=RA*4CzyDrpT{^wrAkgX&EcNGAr3d2?nhDh6r<d8N>Z++OPW>;piABX|!U3?%y#^5&-#Fp4%IA!Qkg01i%W<V&u9`RxH7PeZmEz{ciNA7qUkko-UhIJ|7rAp$p>~pBn1+md?>;@T#{J(WN&<Cz@s85YyEk^C3?92<E#b0BP%)gtS{*ip~&AQPvc@y?~>>FxGfROfxXh;A%QxBz9jL!d?-}^>peLrlcfxPx^GC7G;JhQG3l^t1F&}g~>BvsxeU7xnM*V_MDXY>}pNd!>uu5pT^=w8xHG26~I(qo`HTmLFCAd@~$VK%G4$Q-okfCT1%Cr0f2$mM?df9zaVyjN7yqzf4y*a>b^7nZnb?96*F0c%(tQPz01SsSsehRq{mS^yQJUwv@iD3i4V$5rnKL$f_9?=oQ}XAjC87bjq}~tE7tF`I8B|wx*|1t2t4qPy}6?okTyv1H0GR3zXOkdUUZv#6Wuj(0;o=$+%n)Q_74Rw>W^aN2@vGbpZ;8<TnwH3D@Ya>-au+526R6omE(WE)NgY4#MYW2h!vuY10oqfgTy41kpe0%cLDh_%)xlf*V(UZR};oe9N8LXz$mqi*hF}_QbSflwii4Q9~tLp6fys!Z;mrDomerQzP6H5^#e3+piGwoIcWUv{3Jjdk}GL8z&xX*FZ;53R^uR(v(@ro7${8^k$otzQ`39!p^oh72+M6{`OSH(w(aK4-f;m9MZYOqHIJF3w2gMfPB}avNi0G+Jx&Co7h;m_yN5VjzWcVOHRLc~C+i)b3BtA4@S}*=qR0&+J})#x894m+JY_vy=1`=uKwCwA=ts9mFPAUBIdG9vCxy{EkMnGG%XMNOX+MeG9si&1?Z!~t*H;~1P!~wD#MMXD$gkFZapT9HaR30m-*J=jC3+??4Ctp0UrVl1k13Fd{Y1s#UPN9@tQ#0)cya$p@E)PM$o9q1A1)|NHgfM2)FH>nE39{bzL-LNVE(Yxv%Y)NK{{=!BWBVgnP$hcIHQ!6JL2eBjnfys_7cObd8e=Y{n^r2C17Y|*j)X;hET7#H?pATjpOZ__N9`jiv6k-mNm+i_T}Qeu3<l-3l6w{Nl1|#VgfpW-cncU*6CH3?l-w8MQhQa-$RtKQpOg@PY9aEtTTo@j{fj1jx847^DTDC$Nq)#^Yvf8Qwzvix4T)}RAeeynJ$CjqN~&S;WG$6(LX$f{hmgt0wZ12F5#owH7Agvf5IHY$|dM13{<p)`vwvmuqNWiv>4{#6qwJ<SYe%*#ERt@Y6XId;Ef;(D4Ku=R!UPoa=$m;RBl;Wr<0~jspR_-M_!SYlAJ@@g0vdu$^_2BpLoc956dOfUK+Oq+PQSF>7gQ;?Q<*;Jp#)QDa|!Pm+DzsyGCKa)LK9(V*No6$Fqcd%sHyeSulSRdXPf)Wt3n3tg}x=^V9__kM_`?Ttg*+rkY0~#@^{YrWy6?S_##T_ZctTK*kgx{6IUgo{Lh*Zm_fBAl&9YFYUA<=pg2689}JAuSAW5C=sVtqQbOAtc2L>N6YIypwEl)KWWw%6B;HjTe$)@z$EbocN!7k8&WvEu{B7i&)yE>jg1lv0X1>V3yjK?3_+cxPl4C@i}vU~VLseG5;8-x=4|fy-@zo#$W9d&gQu}^n*DJGzB0cSUXz&QCO*(|Y0r4E+hUkvAC}1KJ0ivJ#Uk^PgZt3*l<oOYAm$HAdH+hx$iQ_!wAKC*pBsoA$)Q;D&c<P9Oi@-wTH2in$y;h&?e~W@oetG`L9qJ?E`cw|t3ya=iUoWGaCN;}1$AZRVp%ctBvO}!o{p~mj->f{(!9f|cT4b3t?Zc((&?E+?oGkLDl3OC(l)T>Ye=j4f%3Z#uXR|@ZGq2pllmdX;g?fmR3bOE6R#jkw=qmc0=+#6jKO2b`y-#X36V~0IeTtutaAZT6q(jTE%8Dgesoq`_^`l6c7J3`FwfE4I$Y<57`Kl}LWhVtcU*-#odT<00?DxLkubAK4H2w4W}%_{L^7b8m3d0GDg|!xBE@{UTdqrYXKq8)sHdA}BDBTF_xICxwp9TqVxQ6Kc+df!Gh60c&OtgLD+1-N@$9*^CK;vD2y6s8JmVyxYJyE}<tGrw75;>79#!>#GD<xA7`0_g(hAl~%{Tp$mggDb3vJiges-txBC~^`!o^83H*LeVyF>8+WU!<NENK7IYh?@vEGe{51z4d!ZZES1JUqjvsmQL>?Sn>~%|Nqx8VR7vKGVikYG;6Yk=z!m5hZ`=>2rr=Vc%B|Xlm5`<Qiu?Cp9lkejzDNVj8PsW6mS~7N;C=$ShsS04#Oy;IpL97(E$#d{FxzK_m+@2N-n+TKh-Ygy;s;A0(o0(%&xMQ-aqWI9TEJKbp1vV=L#d*}WZiI+CjIY)BT9;9rF_E<{FxAMbdCrA{#c!0!^l5rnE$uSTlE5{eZ7O6XH4Cq7LvtSgoyJ2mx+hl!}e&eB{x2o7rb%*RJdMSFzF`NSt$_7<RBF$cHLRJ4;BFr%b?G{vyyB&L75CYRlJ$=nX|dXlMdM>7tm?wrC?REOZ;q4yhwN|s!9#HyS9L2|YXj=P0zE}Y3iSFasBBd;-C<gp6kgSGG@>6|>O5~#~vMEH(+xE#h7jRiqa3FX}yV*npyeUpom85nK?Y5q0bDP#|p!}%0;11eZ{NoYye<xU}pp0h<-balsLE=v~ax9VR)3o`P<g0DCxm{eg?cJ{L~h^$zb*1?E}h8TNWyM1rNQ2I_3Iwzp8CRNZpg##k+aKV6OBt~D3V!;^Lf}bONywP;16=JF^4!PdFR(TB=KAyrny_l62H8+X&h4Q0xOSCg$xsIayW(#I^TqQXB#mIN^3IrPiv{M?Ch31Ecz=}hr+!upNSDBaD)`;^2(x2p1;LR9Ty?Wz2M;Zn-t!OtUnbfR0!i<a^Rbk8K`mdP!2q1GaS(e)xD#k4~jj)IfuRFzFPvkOU(5)yo;s8>Y2hNIUI>Kz^suv|-wbF!2o(VgT_8eB6!>Dt{7R@wErGZZXo5%txE}p?!0szeqN?<H`s@^byiMDX!r`q$rT1`B81}rbjTgz!d<omhde6?klQV|BxMs!{}ifY(!U!bNn*WbrGUW%@3MSyK&;f8DcHTJFaLJ8vL38DVVXFLFUsxp43rv+P;2|(EVUgg^xy&MUP4Y6mop%-Xg1WX=(?;;+gxwK1l?p+UIU%RtPjspmyqwT5uEm-hd0E|+x91yic$rXcdO*&W|j6)m_Al?;5csP+Oy`sx<C`JC>5cX0liLXr)1-bBI`x}H{U$087k#W2QA=qWL!(ag|_b(trK2HJu0@#UTnjF<BCNuNpe65pUHmv>@?7%M3paziL{<~2WGg`nos8CSVd2d3~{-+Rd5(>r_gS`6B2W|{f%=Hl<IL#6IGawL}6FKksGWwI2*YCvGa()w#pOQKDVV<fBtJqFkxkL33<^l$X9VzFO%EhY<!gg@(Vi%E|<!HOg43Ret(7wu1{kD3~7)0^6|H$f5C@&jWitD~6>WOBCH-xVrv6f?L@pW3u@(5F~1`8e?E4gqq4-j={ECT*K&2?O79|5+o<Q@3T;}(t>@JFr}z9oWYQlp*())^750fF*301)rbhqsSiq9O16&0>XD;Tg3dkc~EQjQMHxAafCmBl@5a5m3b*+j(rNmQ=>@F+6Z~s5XgvjZTy-x|LwmohAuy6UDFPD>|bLm@hN8>G1_m1a_cSzqq$_RC;ne_!Cy+rPULJ&MN{(x2D*8K6{Bv5J$)Ke~>o7lAPG!i^jKoysj1m_I_ZsPrg5$ZERw;>h0n*e}ZtuGr-KVQRh|nGqpgMGKJ(#JpjZBXED~?*%c4pQUxaIZxy3mG!?0f{=3!CV=R*~jy@njCXsEF;;_G31sccb9dEv052^GyX@cCf1NoJyXCZTpfQcyz$?GiubW|<m=vbJsMNQx!lydAt*<83}Y&2Q}t2Gr6XnC_c<&d~g6iM~&cx$Y6r7pfGOfB%bJRe!jd<_9SyRyiS<(9jm4UdBsq9^NNo%5TWE(nppl(HHbwUMzqS02gw<6ckSH~4APJ{hi^&j!sA3eR;scPvm0T8@cD>Px_B8HE2o;pJ%z`*QGg3_%3E1aH;l@`9KBSFkK7pn_B6GM+(3O7OOyxI=;haipQl7>fH`#TMjqPBPD~PA#6WnPmXv?D$tU=zBIm+0WOEwIy%qh4`+ZBc5b#tPeEWm$-YAx+$hW#QQkc_g$^-GTV8(rPHOW?xV%*1FcyXLy^re?t?n3mf!jF@vf~^mlw^nI<ysW!%&l`PQf=7uspGBdi-&8V0Tr%uIB1@<K5a7a57jadx!Q-E8ZL0=_O&~{35}mvRSv&;89U^4i0B~!rt{|pYBDfF~(<5sRJu7*R`pct*rAVG_ZyY^LLkG@C1#;W|7Idnuj;VF-da-A0@^nBPQAM4*$s_^H~hbM=r$$983weo~A{yd@gZr!kR;)I|$?l1L>?%gb*XhE>FcR883}F<u*!fIN{9?xU5MrU}_J36tl=!h@aA{1c?Mf3yex<OZDELq9tAH(oNu7WpWa}0&F3^NFw6_a2#+|yIuD}dVDYL&Z$K$h=0a?PsPOC3sU=$n8|jjt~uk3tIm@vd~cO&2u*XG-dD5}lE{kq^Aqe31k!QAB2D9V#=iW6gzvQ5g{%bxJbtunyMr$w6j=HN61KPbIL_c?R}2MQOU5`@G@3k7kW;1ILQPY8VAeXoe}76C1b{^tte0JN#Qy_ALw?;GgEwNWCp}Kg#j(Nwu7T8D2W*|UBx8@r;&B{&pW4L)syeS3IULuGO(F$?f15a%+weZ1=2H#*0dqvG2-Z2OdN`@qNI7hUtg-d!@ZlfHRz1!GLbrf}!5j`rnR>o$UF}(d7@cY)%%yFsOV=))2{j>QP=TG5o0iisM5TkL5G7)Yg+nKhRzP<6gIZV2^wVfs{YXaWq9bc~o9L1|k=-Z7ZH1ocH5^J0uw8ULdzBWB`Vd7HtHRcb2xzPUwULhg?k&(gjqi>@V;TH<o~lxDc+X*1$60vfb`n&P1gf9kkC0jjo9&~jD@?U8>+)etHbU>>G4D6Nl9F+YiIR!$FRjcE(xC;Y8{An<OtF(;J+MkhwhdX{en7Hinbdc4GxXv`nlulUWxIpG(Pm-x5;|)>CVDy~MCv$1!pN=T1Yj{O@}NumsDFN>L0+M89jZ}g{xjj`TO-tD#Yd4akaqV+DGA@`I~i%}+Cd=;yqRl`AyZB3LOIFlat1E)g3XhUeVAc~@KD;}6xkvZ#9~Dmn?(2&p#fv8lE>EJtKnMI3b_HZcc{0;*M}Lyi1tZquISKLJlu>O58(+BvGBTw_Z#;Z8^X|1mwHNYK7BkOI{+cDlyUJ8U|__o$E3x>ISn0)Dfn}J+jl8-6JDs8Lr5*fu@w7spp(CMY7mFRA81qH%!+vjkf5EM%X=KaYFUF!N=A;_G3h+a*?P>dz~L2nvI|Aebl#Dak!zfju;NUG@uv)jRef`;v{4J>PB#=}TC8}-z)kmAd)}IS?6gd{ObGc#G!Z|Fajv`)IL%#yM52|2hLVk(;)&P3T++fYbtQ<U?pON>MY-EGvde0wsr|;Ap+SZG=X&Be=BJE=qwDBg1+iEgMpL=~&)wMERu(^sC$G4hxsHseIaNU4)Jbo_5I_X2r-11RdtlhAc*RcwDSJQNw{$GP`UFNYxgfAkLW069{p5Eu5y0K<5z*MC(x`C;zt!o(tnm?C@8g7IbWkOg_u9aa)Bmk&nZ>x9zhmDH#AgWfs(h~S%$h(fZ0YGb8deoSTdvSYRuTOY=yFaYQB?Bc@?9t&TYWko(g@wtoG|GqR%0yP;uYvzyuJ+{S`+sA8;HlA5X2`7%{lIv>R`BCi7Oc-ws$xlc5@>Xs7a%Bt&he}Xwphkt|i}45-Dlt)*`BRrYQkGL}C!DaST;)ozP}k`KDtEoRayCnI!$g-maEG-WFleypHE;pMrf0GZXFNRR@-q!11k|iZuYz0%^7af?-h*A07J*-|#^A_Q3nLXH9MO_FWOaD6J;w`x#l#&!;X7DFS*<>ZzOR=JyWUROLl6U+>9K3T$aCReIzYq+E!;LHbV`R8hwg$q4M=FoDcfD-L$}B!8Wkji!4~*x42mhYasSiU5h_No&rJFqWP+o{5b&Pi-2JYLgGd5NiA%RL3-1CXs#+JFu2WtqhAA82X6CT+79*UlNkDQF5a`a|^O~xm8Y8%xwgP9Y}|d4TOgbSjcftzWCTEdJt=w*VIVi(}S1|vki2R%HKJyWY@u*1;F&hW9x>aisdP(S*bwO9w5I=s)QG?RY_EjvQ#1%pmO|2<AzISZ4j;!(?M_og1C}@%fFKV)5D%+3pfUw{R(TVY|Ad)6w5M8=(7~B(eF4!xfMz;nYUu+NQx<daCUn)yM-5~ld!^+u@4sDb!tyq3)e8^C<ooooq9QS-(1_Eb?W&5XG{7v-DQFgpQ)5`*P(c5mdItn7Fyy`eB?|fPb-j;R8ayojM@5ig9Hs<3w<HfnD?6NnWmv`yfCX<Xy%`LxOqnrGZv2jD4>?Y#-)PWtpLT{=WYaMGA}7imbtu6F`B`2p*10Dylr!5&|#WG{aAb{t&njiP<$!tS}lxJhXHQa2X4ZW57!>4s<s)4414A$Im=sh*{FIlHkSYv?IeOEj)QF|g%I#%aE<Zgj;-qj;IhM1c*rCXDU{QRF%`Pml%p{4tl!d}3k;xEn|52j&fUtKZ=9%sT%`-X%wUYcl}alm8VY4nL*;sf(f5*nh+~Bc)k?6j6XC$DM|N1+RHmn1Ls;Q3!L%vB#DU@O4!$#b)Eyn}%bBB>5(bBQM6g?k>y&`q{!2oe)oP!N2Q}w5_@T_vaU(`SLHs>H4>lHV%}7kn=`J#?l1wJrRf<p%frj0lN_7F~1{{^I^ZF4rC6fHDOac9gISe?(X42D7;2VVf*Qx6N%^Tqp%XR`raIk3Ag3)<BO43k{qyWl$8IwGM?^`gwr8exaGI1gJWdIdhR%germ?cBXHl1Y0YZKz8TqKXPjIWIh#URkKnvka$V^G*)UnCPijDn#FXceZTsMA$qP2KYiK*sFn?kKZSBp#ljL~tWIPocm`{M)`<ZwRT-XL)P#QaM41S4pom7^1_C&cU)G{a4ccAF_^r_gKoB+V^DwjY{ln@)OXa%P@<U2pD>Vck35X0E}S+z!wT*gy>PxfTV8ZMawHlN)-yM>`pw7?50q9g=WD-FWe$@HGup5{4{dY9`STfcP9mjN8fcU<8hgr_{dYmLl`TO|9!=&_EWu)Bl&&Flb$Y^1Fv4oYa#m0Fn0H{A%h$tIQR&*QqaChI{2cM&78rd{Ri(!@|ZFy9!3I+0#e1JeWyjdF~6_DS8}23GXw-bbl*5iC^=AZ>d?W8{~~92%-<`ALwf+y%D*qskrqM}ZJX`NZRV@>BXh4*m@*TU%8{Sn&czZij>6M6#5q{+QZ1uX&pB>qxT=MhN@?VSB~oYvrk3=^7#pj(H~%lb1W#TZ+lzlA7Q<)A<82gAKd%4?`A>;_RxJon0;P;mZ-0Mit%=P-_E1gZ86h>dY%)#XS_yjXxkFb_$muXS^IZH(ys#{NK<@Xt&x{X%MEz4+p5(&KqeA?RbkN<VVM1SAW+Tq`Png%twt~-Xw0a@e;xZ}vU{GJ(teR3pq9H$w!F|1!?e}V}K1F~S)HGKELtaJCLoxf!3Sq=DP7}V}nee4RRnawG-sDnNApLM1Qi${xVxpnm32L6_housWZ8&Y2B<htb=A-Ev?qxjEP%$T{w9(>rj{8JVEG|OBiSY|)o&+lyYoFHgt2VvaO~X-~jf1O%h(~6wXohX-cP_<xn-!>BE<G8vYK$-cG;(B7O^~fvN8GVuX1|0ve<WL1F=$uupV?r0yeO4Y%bV{d3;-CO@2>Y+?fq@WU*Z_i+07vmz`+5?d<%r6mIEFLE=z{7s2pNn=CY>Yf9M`$6`CH>rJKBXleU*u<TOjBL{xV-bINV7un(GwA#Ei>S%h(xALn%JIaUgbfOQ%HJ@NCbprMYM`-3z~z_@@a+3QAR=XJZxcdg@b`}&F=WXDkZkrAvCqUOiBdeG>JX4cm0G`pV4Zf>%O`Fgc2+WJk_m_V?46w3oXAA4|Mgo{ap3cs->4xe5yR02Fq+j@480GsxFY=x4043^hnf@C;}lD+`l$9RdxegVY`;^^!{s-RHai#j~nxRtyyxa*ig?ER1t#<xK1C0&RdL5A-l#Ko|~vA~yn(DGB`(4sx_Zay(02g2H1g&edPv**2Nx7bK2_YVw<mKlq8wE#^+nhpVm=CKo6(|@AANv~IpR$GB!oWj*VttIvYxliqZN<>;}AuR7SvoJVaN1o`-@$FD&#gX3DCZ3MrTC#v!jTCAsVllgldXE8|Te)dA_7y|^{`!gBa!J5Kp!Jbqx~+cCdWXa#R#~%74hw)Q3;5x{f*E?`NLV0>(M8Ez8NHJo9Il;?h#}#tkTH#o$~SQhs~5{AsCi+mAcVVsR!Oo(ELTrIpRq~+{(CYg1mSx@%AL*~kf2ltT$~|i4VPn!71E%Fl{5`AplcL2%wt*LLRir7Nl;%`o-EqDZ(veTI9%CL9?sW;Fa*v5)rzuyc4?r+p#7)4$Qjz{_wC-1`3^xu?Na;}-e{{@`E($e1aNY5OV^(8sw{qs5Fnvwq8+6RM`lfBxi<RI`8Ug22?W*N8Idj-6h!zjm<mNG@Wm^m$C7A(;;)`#q0~o+;9a5y{+{kGL|1h-{8Kqf3BF3R^mgmwC<ve-R)#+U$Pw^hp2NE1NaxkYc~Q_=^o8e~pJ<LXf(@q;Av;BG!znDN{j=SAyG$%z>@3+paz5IqNN5hYBqz0yZEj(4B?5K)mj1T2RJwL|OJJ}i0?^17?2jHK(SFLgASwf))6r<*P#eM@Ea=8ozbL|Co}-G3b3=7*tK`0*ctuMkr5ryJG75wM2qGK?Ug3bGHTRi&9`*9(6Neh*`E~+24TPY((Ik+(FNQ%Ox4l97F%-~_b>R~>&g6KrJ59*wdfWLd?GZ#-SUtJM;VbIe&??<AH!kKK;h<rrK^k_df+Hu}P8Q|LfY1Q&FnisC^qF$`iLz!w*r2*5QBS!eJi@cG`hUy92?#(}AF8@KjWak=fI0ra1fvWU+j-h-dp?t)z_Et}(S14%I7#caQmE@`-)^!xxdP~plbdEwYmR0Ac~oRiC@+%OCO2de6n}8O%0~l6ZC)2r(t6>7ZCKm|Q8f)EqTfDQBR%9&8s$tWjUtdn^D0Wb7e`G_#pC)lD2u9mJD~sEEZf()x+k>e6tgt`L*{L2U@|4s5vRo<hA_L~em(DR6+znz57^mJk2~m(BT^p@hFG1)FO`?$Kc}MWLX_Pc={D35=;#JY#H}d}K5qaP6oTPg%O}M-O<4Mc3D@B}Tc-hplEJ|6nLEQRBAy}amiE;O@7^0<6{=EYk#S@C#)6aZLP(ewPQ`{bQhCCWC~HmBOy#ym7;-_`!t4~P3oD{gx%DH|SwuL|E+}u(>R@vmpNvv>Gskcat5!5M+-8T(U6LUXL>;f)V9I-r$EpK(5_*bGj!`s(l+)kK#x0`YkYZ85(Ef(l9Gx<K8#*VzUm*Bgn-<zJZ(U94jMi-qvsn<Cb!&G|SMeh(xrprDT%ozNqbA+8J6Jtj)L~u_jNyHQ<u<N5-?#xbOB5x58$0w362!nUF^3nD6f=zIjr}PEl{z>t3p(8)tau3Hj!xcTJGb;0rWSyavZ?q2GB#Q{N|J-U^a!~0e3eVP>5kg=anE_(CUK&HBsDvZ!&0y@pvjemXWrhJ6*2Aur9>fXX4RTnl?x+mEFuR<2l*d2_5^f<uztQyP5@4T)^Fh^Snp`A`8}!)JA5llg3{wJM|jxHAM<v0yaNGj(j-$H@Q|#apwxK;ag}E2mjxxT<Q(x>$ZcQ|OKm9j)#b^AYQvWLJf7A=M7-uF3LDD&HBru25%K|Cgnl3(gmE)0!eFQdJQ)cnE6^VXI!S6-^Ua2A*}xfB=Ob`sE&x{B(gdVKo9N0c&9*12mWWGuctGK1R0SXug1$VcM-2+6p0Sh&0)uBLadp<l9s8@9g$-tngYCUo5}=?pkJdkS*O3Rg@*nSJpo5Uoje}~l4AiEBcSahXf31=ayx_ulbJN_uHfhB2zT2X=8A1v=w;W@nW9aS+oehHRQ4J%KlftO8Y(&B2vQG2zTr_2=S~CF!byeV6xYsl#V^3+xp)lxZ@<H80vl_=!VCwvoR+$DQQ+ta5<+BPvV5@z}#l>KVpz>N9Hu~7(+zogU(~+oxD@1#M^l=*ufg$sGgK>aU>m7;AB7@pk)oOWFIZMj11u8xY!T3w)&m=uNVArYK>)OOi#Q5BFOxOZ57AR#N(a-VOBk&)U3dS-DY}Dr(0xyztUQbtwlY>EvHP;UU0Fk%>lTkpsO=XR$n9d=2Wd9O4Mv#yMTC4}>$)B1JJ1ZHOcjlv=qBMLbu2-vMdO_(^DVD1_Mrr;r^GqK*V~n3*Zt)c)Ur(#OY$`pQyTi(5wKO5+UkJY<&Y5R(KU#wF4dHn5!@yf7vr;*Vik*hH-)XR)QG&x&s6@9YM1`sLRjwn#X-AHOEV9LXdPv0znc|@(Uhu;LIes5BK~y?m*33ox$OW5OipG)-xfd9eak+>J+%WI_@Or(;eF}7m41kb$gGiV_vvW6QogYxdUp5>CzWlw^*YLS}WheJgbm@ykrPIEWwohdC@$+8`o!vNje<>TgBRz~#$Slm)fZdhEnFs@T?Qe9#Gce^7J4nIQKsdN^?VvD<!bR-D!Zpyy*~Wnp&?Ffm;0Q`6MPL<FRCpbsbAT3-k|C{`0+IT&;?XrgyYu@M4~3;5_YEcL+s|zAL{u5~?1zM_C4uV|<Nj}9cYR6uyjA`U&4}LW7#45ByR}>TDV3)daHrJXYGVW*V-J{(eW*HwBwvT(PUHNj5|mGqj(cSttlG?zMErE(n_i&zCRnV%ka5r1wQpxf@c<u(*>3-(AoTE=zTmgfX)Jc?5w)NPb`INKm4ov^bsWKPsQRJuCbGqc;C==l{q__iL@J}^7>v!tH3m$oGk`BP#H$MTYvIslO*arM_KIH=zE#{a@_{%mbpigSA&bd{qg`gHWQ)SGn)2}>*D%2jYYyHpdimZ9U74qz?kE#Kt~5(JQX?$cXW7Tz6pCeeKDDH_tMt|UYv{4{X0^+}7gDTY^ry>%_Scn)r+=oYks1uTuWX35*x)yhV_Z($u)~n`;bTm@m@?=mayqrpOqkxJyGdjaPyho;Wx=Iq?(IOfVlvh{OsRx`(SzKnGzz3~hN_<!$H+c22CQ_VTnJ$_tT7jEk$60~8s$4a=mf~*gW4E1JUD6+$5O9^V-U0n`r5mQrJI7RSWQ~+Wa8rxHwBo)5MQ~MQV(1Jl<3J$TO2(T;lbs9wS8|4BqhN1y)=krp~I#03my@{?YlmoiPZOS0QCyVkq5jnno>OhRrPAV50VqYrGrgvHSxlk-fdmIm$k(8yze9fv2*txRo$Y40q!5`^`qn-Zb=fuhRhM=`tx)fGnt7nCv-Ee3f}O^K@&S`{a|VjTl+Oc@TW_drr3x&u*zmOy;C8MsaMy2JR~rr+#NahMT<qpt<KO)=;Fw#=aZ@jiO$F7Jn`dlE8rgA-;g2D1gNmE$pYY6(HRzYaX(4-wtgjNKLI)7=09wPr5#_)yzC$Y3xEnSVO0pq_A-EQVCyHLrXS3So0Xl>^h~8ynQf`q<!@eQJ?otNI-RUz1ho!eMA?3hlII&(MBBJ^CxhAl!*_3oQJ_kGP=wzNQ6NI<XXPA^6|J$l`n<z8z*`z?H@uPwEKEw|bYRbE=$dS6cV$zILX%P@QC6o-rIt&x`I%d$SQ#otLQuYfc1*Xq7AW$lSAS>Tg#BfvnP>FCqX=&{i#<JWj6~<Mmt%XxM_!(3fna^lO*}_zDQGK}^^|m?OaeT69OF9vw=gl{*-=~lyn*Yp*X+5xup^bIE36NiGLZYwQS+N;QOqf_5dK0c?q%)Mgg7E=i!)1a&@GXLX=YAjWU1?)<3SRcZN(X4?`lmBc8Od-*?NJp!wEWINM=TdQ7wTWiFCtrs;WtR?;}#@8{M-PjX1@z%%SU$Ur;ZNqcTuAAqb;C!<_;jI~z6nptAvp5HYsMG94L?#G7VLft$5NNNu)>EOe&x$gm>e%p5xqUccdr+YAV#h}MnLVA~H!+KV?RU<4eiNq0OJI~(8F{b5I{xI@iT1SXCsE%R*oB@vN{3QgA0=JR1joH}|%(F7p^K0x#15zi~~{Wubxw-URXViP*jC+^B9Q?h$j_O*_*RC17Ffsv`z-%0c@AS&3@tdDC=2U9cs^2HpI(i@)e*<xy!xL84|2;KH|=v&uT<UT;`I&BohYalTQ0Ozns5}iu{EOgv52$VU$iNoqh3cZ^d<S|k`#wv}UhxZ+WTIg9XX2as&kr?QGJ(NK{z6o;ACI)x2D2Z<wvFU`FB`RWPnPLPor#0i}w7UongBs-qR3fW_5-8Q%%>pTJutEegO6Wf=E6Tj=RN}3p7enNdhRNV%>?P=cgZUys4)@>q21U6-BybH-UlQOa345H!DWVatrkI7=5?o+{+qQHFYuRd`B+v7Mum@tgJi!|-!QFG&m$}K+e=;h62v>a)kVH>YXoY7<Ipi+)436NU*R~InIic($LX~#rt65gc+Pg8vogSc6m*}(D{11rlJlzD#L)vRRTBXEf6OF6q_=_W;liLuA%1=SPQEP;_u{<E&>I2whyh@k9RsYL+^~HOD`55>xAmysA3U&g>`&?hbGz}B~JU7P@INHO2Mt15t4Wzr9v-^`{a4njmiH0IIA1_~=U-@Bc(7rGh#fZqkv0)g2xB{4w9n^boLJsg_tNeoj9rQ~0bdgu)M^yw`-PUlYpw8byigC0Y!9b^G{KzGp>GWL7g?(iIIYtEYP=pQc`j1<mluzYK+QmNkFy?b%B0dtEN@*^wL_0i@md)P6s@`mwd9Uu@9yS>(mZ05>hAIkYJ9;IeT(0b)9>AbOS-3_>C_CwJiy<rP(fgoI7-L4)RPB#O$l1d;VU{5Q)(ajyh4=&)-XG}d$XRWaw3FB&Z}(&Gq#O{`dA~?v#Zp9zv5nypo-tTGLlC2ivQUMt)L$z!PZOr}`V!TFnxAV2=#OJyb?3k_73w`_LOKYyZb9T163;+wtjS?g_VE0}epN@)0Wtc{B*ht|f(`l48)^Tp$tqp{G<<y;{_6uIG}sCFoSTMz6{X20evcEVByY`T0<dNFb|-p<eJa<&#(;WcX#|GSSfj<5t$$s0lWYYegbTA>zDWRU?iWm}^{{Z&BTjjg*V)nLX2fBg?&Eml&7Ha2ljgu5@hDh%cMZiGOIX!ISVaQZ@c%R<*47$cnR|qU2a`|mM2Io_4iSCV{mXR_2v;nxT}*?z#}i$e6)B0rfib?Bu*`iCVs4)k&xr9#odaF^?nMB4tOxVtksu*UNig+heTK%+{oQ^!h10W4D3>drq(JGSBwg=G#tGp(CKbZVA(>{<g4ZS+Q@LZXQ>mr|SNc<B2;$5bI79mb+o)x?W_BW>@eRrRq1jmzL<F<EZ<d_j5m3q-(5b$>PgUaz72qY9ZJWZCAZ1rNfEGh7s@-FRTqQ9?8s7xXEPs4ygt9bGFms}<NC*+Bzk2fq_$L1x2)0vvb>qG6>RHg&qC{Pd{$VTJAvQmuyRk8v$}-(9EpXY_KDvL+1*=&ny#v68LvpKq>)j%ch{|LHi6~Hs7=S+>)Lp|hO~!9=ax<`EO{uj`HDqrCCTsQ;xwu}^jSO7_E6t1!XVXe58M(YvLuORw`eCu4N{8@sRB9#rv{6!Q{yot#_(#^}>eV%}tTO&=&ysDjn)@VG+nUIwV}%0D?I0|dZ$iz^VK2=wo-EX?&w|h@7(Wj@Qg?WZ$+T|*+sd_yEN!t#ipRhyEiiNX{?w<S*%Cjt{xG5k|D=XuLLT!l22M)uLpXh%-1?pdQTyQ)$X+~zD^=hJ9;nB9P7BHezp{I>h8F`ddHO<Kahzs`>5+mw$DL<DjWg)UQ`vVK^%oSH-_f$YRQuf+AcN#dy^6TOz=Md1?WLVFCs{v`g9WX-rtz5QguJv?+EOfmoP3TKSQ-%QZyt&yWkg#vQtki3*dw7+;CBv_Mw39^p7h?kTH2N*SXxw>D4YA?t9!8?Y^a8bapsH6#s$005MiQ4N4yjK0o7RIw;#5hD{)`*T`he<XiQbKvNXv6w1_fkv%1^6CE>Gx$!WvOM0$i0#OU!sq``oa^WG`WBZrxA=y99vlw#(Xm&i80_S;0d3i4*?c`ta`n&z&gK@g(o64x2+mUdW1o@oIs`a@Z;A=A6B1kHtHyiznSVI6P?n3D`L!O!QRr(%v>(r}uc;;=AXbJ{IY9wxISP62Jy)K~2^a>QnUSVIpg6+Kt5i_Ch)1L$?tml{fv01#Ex)WDKFO8t?@F>_bBH6eucUS7u<v&zx^1Mib0VPQ$+NiOkQ6s|^nfaIk3G~GEp2OQdS*ko7hZMCbDv!GxUB7<H4@(sb8+@Q5<JVikwxmrV7i2*s_P{I~y5o&%F+{Zlq^{5#}ajGpmV{=+g;5Hm_MKD-95v{XREfDD@i%c=fw!jK)MANR>D4B@3Oe{q0T(35D&8taG4iF?H+c0!ELEz1l#}*I3SMq8|PhY%La7qJaEu9g3J1AO6{U^@Nad&iu#PxPj(E$wNNGKj9&ZWY_yZ;n!Z!w0wTW~G{ALFFXHfpuX<-LD3wT23|WSN2#>Jspnp}dnkoaJyTjEm98z4&u25@w_hpePj&#0t8!<<4)0-%inNGfBBpT`<eo`$qZRX6GfVbt5r~5G3r@xp%_VUKXrCfI@ykI4adV^WKVt*Tsdq>W4Uzc0r5~w0m#XSk6ay0twIZa^uEEd5BiV@&hSMTVew#jPuCI8;3g+GmtS6!L02<o70HeY!=g3RK8USCp}iIeMR&zG-nI@s24oaO?ToB))qA!*OoN(+3OJSm#!5h8tD?P{A0<@$IGH+^jTNsDX%HBS_A<AtaZPy^VR;uWI~ws$dX$>?!vxvn5u-_YBmt*^g2FQ!$IlV1~<~__I8V-BvHrOiroxveU?U;NQ0{%E#yTN1sm$E@@;AuW2~h4E%AG~z$$vq=H(HX2p(Y!9_p-dqXsEvS}5B5lMDsLB%?Q>a?GtZ*GV(#wp={Zsd>WIq|7B@4L?))i1(p_sC!k$)5EOKg@n;w!;3HxTrhmHA_@o3C>h45<IFu54@^C;1;IsS&Yw6aQ$T#9B`kLCm-!^F7iIJflQiL?4BsFG<^)d_Y64L(+(CHJ7b_`^4wKCQ&<+A``$kLXF(1mSzAITlkeBm8ZjG(;m}wfzzt&#G^|pyTa>BE|$wP5EKQRLfsC~-qqP)GXXy$|7wdcV<=@d<&)csFMz@Y1;viE!Z9RNz+N|$6=^XCutTB__1IiO1pH-W;7SOyWjA@d*E6#yL7V)7A~)RfENFbjm>o0ZSB2TtY8RkN|JzgJM{7BP8m*#E7(H8w0OHXBVFR#(2<6L<(1qQPg+c2<*oPgAUwgQTksl3NBIVIZIf*CJqBF7&HT+13$6BfC^8QB>;jDeHFpAHgL(?Nqy9I)_w-$)iMe#W6onnlhpg2&A-SS~ajU;27@>E|8JrmQMRnp)l;E`_6une+%h24jCsGwB|&h;M<dssg!N2*~l~msrj7%a5DBVRR17F{D@u#LPdc6C0h?-X>Xc9?=2KHs|&!E3^JUG3d%wlcn>Ogv2wfX0^frwX;h4Rxs1|FQgz_C9bux7KcrZax;hVq2B~Y-MdxwdHcMOLsr=9Bzcf<KDKZB$XsF$NO0sLeIRDpC6uk+R@OE?cPV=V?792@D0L6g+P>*`zu-JF?b$6srAi=QbS~C-prN3}nMRW}b%b)A2u^~_pKJFcC%zSnG1v3M;l?9}?l_u~g#FDyRT|-LIDkSFZBqGq?)fd;+xzXFZrwt5+tLCUu^U6CUa91yIZ5#sk$`^K?WE1t_3`yVQfeoy;2_N8@uhkcxv&Bj1v1NYZ%+guYG(UJ~qWbPQWu$(cSq>guzD@*KwRYlNR?-Q8etUX=-~F#47;(>Lu97cYaTUR*VIv}Uh);e!!_!nS+3TCsyA6QNZ?0o8qVE$Wq>DL{-|<^O1WaFoSWOB$(R@hO#wcq&ReCRSrWTn$4JDg{iZB37Or9@<_xc)s6$7nm->JTQ?R#HfI){I2RB`&Vi9@Kt_bqBl`LI@O@d!0*pD3JMVj)dpO5O~lYO(Qup2j}HQeFF<@Vs)Z<!-olKOhduhA=X{jX~ErMyx<5@`|Wn0AJ4aqkM8Ff}5M8g8lyF-wQ9O$}w+98<KFX1ZHK;G09M9_1e!(g#~868@?&8igG5$cKB2(Ou;l7`?CFni9~cVN93rAkhfXp5?1UfY!iF|SOg?2FN|gkjv$qdJavZ7K``(_)pe|pk2*U5?s(d?0pPZ_>u|)>CaM)a+5e)Ob}02R&hiE>qt$%&qSxQ1F`e;5`!}0V*im9iR^9sT=z$hK*jb5<^_(@(iquNCi7j521oWfEQCJ!uSRVkc9abB#Au0MYGi*-%aFyVA;Id1SLXhE!H~}2+uMy;AN?MeZ>8yJ{JoaS2BaXL@O&e|j|G?m&s|%Bu!snj>uApb|{MGT_Xli~)1$JdHjjw_QUFPTW!?Y{nI5Ip%5T@`B2r+!q&$;><aI!oo?{&;>CKgFmZ)GFcUGF$)=A5X91n7+=Jy{Q2VykWktR+PVfds+*#&%`iQEAlp-0rR_c?yg~<+Yj#%AMLzQ*A;4y`63JWBqEMikuBxNg(A+UnkYM{=5*@Y>Njn+~Fh2zi5x=ObR_yCrb8-MRZuiWG~^4AatiT&MQs?<9!{bk3E__LmQQ8aAp)-Y;z#H;rLurTnSLRy=ZUpy~N?Y`fdEE#fPz5g&9l|tI|%YiHSMCycX#8(pgKMEGEfGIZ8*O-*f<6iUy!T8?cU0A7y$gEL7C6tIy>)K=htcFkKIc75Nu7?f*(dY0Aehp2*?yUa>v%&>c#XI=~Gv2LN8v?xidEo(f$506SIS4+#MS0qg*E&iNol;PJks4i1(|1y_7xyy8@)abD_lM)$fve(b2c1lQ@$2`YAMxiVfk@qAz>UhrUAx0osyEcj_FefJtcNh;mG%L)#WioralAL*1H0iCllD|Na6OJA^ne(bpL_kw+Ti<whCjd;!l3+lYk$J5RS_G^TLgBuqtSkMs*t;l!3GG1AsLWPJ55iwSH`G5jKrJQ$)(*@U9KT2?=eFq0<VqzkKiHgbNtd@(h(q5-t-MYI)#*ZE^K#1Uh1O-Ty6(}GsC!iBAf#Vnf1*Ap?6p%?H;sS~YBB+39Fd=~i4<c9~K?DvKOiUm_1PdNWfJ6rs69T|sg9LIzK?DwJe5#WP74*>#y(B|2MCoVKh3eqg=zR1`pnh+xKQ4PV#QSEYQo%%e1GM1)qR=y^F-SurwuVN2P5r&9a@mt%>9FJrlIe?qg$Feng21X-R}rT}!7M0@EJ!SX8Vzbx5`0Wgbn63%j|eIt8f?fC4-OH+NIY~3BtQ=!8=D0gpot<Q0?0=PjCCYNXi5wnqccGV$k73>WWZ4oK}F1vF#&<fOJ+f(!d{{rhNIsY6=1G71Y!{cj)XfWpwq!6xD_hcc!`v{(`vEAdZ8C8WtBhgeUDNC{O@!|Yv<GG5zI+veYfumtgVu=OxUSkE{*a|Nh`Qg>6C9}!~*&5KIzj16)FUrOr{s!?Egktq8Mf=f-=n2g%2HHE=bE}M9QoytQ~m%I6VBGE_FJ6pC*1;9b5mG6U&SJaxjk0!$xnk=ReWNjzhBSI2_Gs<`yv%WuQjR9}UU{M#582y%GBUXy4G4P2OxE*D=v=q$dV33RQ;X;L(yYS)MFiQEyLw=+Y-_@3^71lwBbT(c3XXPz36bwHdqa&z)mkUB~qBq5J;PGTQIaVMb=sNzcM$YA$utZ*E2&nTpX_sZ`>7$@`9zS>Or;X)$^kQKeFWFeV%2yBVV%HA&Bi1eJ=U$Q(a5Ku*Cr!Xg!r%mNnw7@SOPNNj9uWX^^L{Csp*l3FWo)4?DrA%!nu`oe!G+q9rvTf(kX9Qz2_z8)bdW)0=yLa$URl?r=SsEs7bh5Sk+rB{I(8gq(}S*Z5#Ii7_DjtD^n2j1+uk9}0#6Y$b55@cj3PM#tSs*aQ%n86|%NcEB7vLVA|f-E5&dhVw32Fl;%VOc&t5P<9I%fq8REND@gLW9nj;U>(G7-xiT#u+ENi4he4GWH#Bcf{2-MD4wV5{5;djv!M)=!1GF9TbUxJf??SiBrt6yDyAG@nG3>WQcTof6tD(i5O^Zp5zEUaXvO2w0)0f<daB0Y>(9_2aCa|RQLMXZO{N?Vi+JA4+ms2kvI;sEbDz#g31ra5hEm_LMS4JMIjEN8D=Cg0D+O2k*P@&1VF^?p_XiERTi+8q%)`Wk8N}q8`Z47K>%y5FIL;~;K8;#0wX>Hsa(Xx9kC)32nhe`tC*?`>NKB4`GzakBNoFU9}*tSp=q^l&#<&(j2fO9Cl%(FY4~k%mVy8;$?Q2{J&YL^^F8>-awc#l$<2xe-jEd~r`Y<0q62YI9S{q!Mp90j-Y7#D6}E>SKSR(Rn<-w-mTzr>e*E$Aj=rcsy2$CJE-paPw?bzpEfkAEAnHfkh&*-Wpe~qKgiv6|YdV22Ik_Y<H{bAjFqH%^_=J}>K5%@7g2-4ohU?^Qhe;F@P-mvCLL!B<`FN`w0~Ao!%TKXweac~VF^9ahYzJ4YTcFocu-u%wr}K1=XB{Z-OK}Sx;#~h!zo^JibkZgOtcai*uwgiQ5|?>!{nAj12(e($mb3&IAXd-x+_*`og8eiftxb6pv%TM+89I1zxaazhqjnsaM!=k-wOzOKYeCq145E`j4}rDTpGYN9(TkyJKWNQ$m6oHco&M1j_G7*$bTCEX?F18Xn}%}DF;o9}Ws_!9^8KoVxp=5JArbTURDAR;TaZq*en2Wm@Mo3ZVCm_SfsN=%&RC)Lmzm2}x(51$#-!sd@1K7Bv>v_ZloeupFy(;&2q}mTSkG)P3N@#}bVj%P`LpHXAfIPq5#i$_3MOF)Yi7%OS`xdjxOht+0?Fm%mRxVu_<2O52|5y`@a+~UWQ4zs?(zZRE6F7BMTT$oDzs>}n(^60{)ntPad=fL-}WUzG#ZIn2p|u)uJ-X0nIu%`+fvKZ;d&uT4auquMjp@6q&Z7wys{l?zsAPx&pUX5+fS+4ZiJD$u#g@~@qp@o15j84;Z!t{%9qD#bRyz*7*%K!AX5~m?a0+yRlsn%p<Rl}TcxKJRN4O4HO&Kq<bSML&6NVn?Xl>ba%krQRLGT~m%a_B)rR-*S`jN$Z4~hP4wru`Tw34XLH*Pb(Jn3$f>{KkM*7CG7RjiFcJ!#8Hai(VYck*9uk$yidr~e6_3!#^@xwYuIz4eTsPUdQ^nDKIDvf9qc>w?cKJq-4np3L!N<pPIhz6^m?+~mDC!+{GR*XUOL5~&}+cP7<x?@`X;U0AIRCoi)jLHX5+Q(j+=fcOOiz(&=c^!yN2`Qv+7bTHT?35+M8+a>DfWd@g{BEOI`gy=OwO+L=CKWju0a@j^EJ9c;rdgfA(~U@y0HFPjVD&`Fv2+$lc>Nt|<QyUrTWn6nusB9JhJh=&5FU@f%?h3`xLzihj^G#aA40ZwtDPOZyX;)7oebV31Xfst*-ko?FdfkhQihw2Bn#{9%v4g@GXl!$;yGZ<B!L3-_*rN-iIo_uTke<V2JIhs_m*-K5DyxRY4SfpNE987GWsMU_<z64g^8Bc1tJ;#U%6ca)=9(Dpx&SJUBKb>oH;>r<rEi?vz@(Eqnur|9Wm?Zq{N(cR8YNb&z*xRG2|c*hzfmK;=I8Zv$zCOH0M;TAj3-KsM#N4Yxx&b1LN4H4}xx>@zJncD+>~bSZ1i^<4`}Y#8UbjS48Of;GK(M>Qw8G#R|&w*L3QEG7(kef&iebMSwTL)a>Md;2IxN&}5q8L*L3oRzwDTGsgC>1cl;RAHa2DI%}oeZhnvkd2sky8DBe@Y@o>zQa!rpjNL$_0{gDU4bc4)RV<M{D*%^9Z6N&x7INueeY63<I|cx$dqw-*ZH0gam4To+dbZV()Q><{yxduX9A^=sZBjgarrZn_q=P~4sA_P+KgB=-7XjAuo$zCE)nDzGA`$>%#qch~S9^bXikN!VRiAvO7PHZ+l{~BG&gm&DlRNhAA(gLk3J`A$C4MmyhurUpa5C+n+vXXrqNNtTm|DC5JgROUktE9L%1f7alo9!m;E0gJ8<nG0J1PpR)^vL?38~U&)R+GjkgpsO#4!mfl0|}K*b^(-juH68ssiIOkE~6Q%OlG<Pp;0uF>xuIO^TmxZjxWcmg<npHHt=-FUPHO%&Pp;XCf9x$L>FE8n4L>=&Fll9Y=34sx!!;$;rop9agUAjw{%$r<pFt$zxJZ!_$~OXMPN{EC{x2BFWaP;N1BLx@;QsxPYxNz#F*Lb<OfBcWfDKHQq1!BQUG2V?bu_kbTAMyh>VpV!g)dr<v9^-Io_)`@y&y`XvO2U0_dwHP=L>D=Ud3+E{#<Hq<I8`JLi37B2irNM*8>*+bVw7{O+heX0)_P^M_&q={7kX+#V+vT#DZ$@VUmIlZmmSA__K@);)+ls$v48HdPMC<;D~rcxZOB__7H7rjixvH&6g*tWQ%LNmB3*OTC4y61uZ$u<k>0X_7lGqU>1cz}<S+Niv2UFBIP$@FHpKNEVK!k$rr)dZCHQeKi)Z&wBiL{_R=cumt1j$wdN5Uwy-QOKRTfNVNw2!k>>0ZA98GrXl}a1^ys19Yd#?oW7<qE>VV8Saido?Ukoc=r$$1czbeCfZP>&@&dzsiKA69Mx3K<DVHiBjXoSC1>nDK4&FhrS1D#kQxIIO#zCS`LqQps!D8AFy_W9CaG8TxFwYAl-+qT%CubRfTgsqKCp7v?h8aaS$wFg!x(~3Fr4%fu}VbTA+UdREudY_0;xMO3VtDE@0jy*R;2|A`K4jtD8I1cT&`^ozEYUqa=w`n-)}m}vs6XD#CTqS#rA!c&Vr7WR)c=Rd>HF3Qmj<#BK)xDPrRj8;iv9%c4oI_H|O)~Qf499ZYk4!=Z#NnX-YhbO*agOfZZ=B`~EE}o5VWQm?6yrF5Qq0K+sFHJffVT$S5Z6Y6q(%eVAJF0eD<9Uk8PsfV}`Hk&;GF#<!b}-xcp=wv00{Cbki|E_b6uf#Z7V;loE}eYj5MLqVw}Xkdcq1blt*XyB-A0!BJ^`mF8(ZwAmLikg_$vvnbxJ~TbEBcsRFGziuor;TuoOl$K*+R9te70=I<VrCGnqKs)4xr)C=D?p@z;|0pE0C#}wnpT-mrBH$T%MDb4Vi;JWHC)87a{(TBhP2~Bpadv=jeSSdcTa*%ST@}IMy;nrv?mvv(QL==JpsBKiVMv$F84_N)xXtK=1s4S5ob2hifHAHZ}vO?;FuGfl_w!~Uf#$J{K~3wtU?qLK}N;2F#GAJwq=ziei1Imu0&q&9ZQ;$i6sMa@%iP^=Opy$_4B9clJ*P{$JUy&<jOie%z`0W4OjddI0X!_*Fn-ZfNAV}MyQXPbovj;=M_{6xOaPrHA-fbaV@A8b{d?u`F=(93pzM~CUD4jg3Q6Qb3Ri<5zc2(XQ0?Z)Pt`#W0MvY(?r6ww-`iAF<}J#>-JBC&xE4AQs)lA#e%xGA(4afO@5up1T_(ma@=kl+CjHuOj`l!;q{Ox)gLCGu8id3GNnR|{OHVxPn0~`nSzR{Pv#xiSVj<uc}hwBr>qqoVCtRd4R70`%Cb3TEo4EEfE^AREqu=$T(O@22kq?QuhFw9yDBzZgviZHlxLc;nHT<u<tqks6nqaF`VfP#H9n)lkSXrXmKBK?otAf>J1TJP^;Q16m-ku_7@2i22;N7#Fp)?xn14%}es9wiNPAiPjOl;6wA#K*yco1}Op3e_6dYl);VANLE-A4QN#V^ViSClZ9J3U=kWG_UGx6JZ{bQLQ$gE{bhn8k34O&%Z7}4|iN9iC{!3oH<gz(n-duaSJD`LFFn5KMXw>H}TQx)lVtQ&Tk6hnz$NOgG&fhi=*N{Nfgn=_=M8v+CLO2gdspMM@lV_s1Rj^Th(fYP7QO&vx+1as>}o`pgpNoh(fx|6%~mGfjy#VYbi{FGHy)&Pe-M|8lS;<#NT0K|jn0$Uh-^33&w^i7c(>RyikdX@7sx$D11%@dH+IOd3L_x%iTsNlBOw%qO!M-#yelzK*La0rJ3eK&m6ObAx&r<R9o)<mZI2IdC?H$2LW6*10tA(Zg3<fJ0-aw<#uvWhojCi6ACQ>IM60PsTr_`9d~Qwb2}I#u@*hPx&j?8P)J3c9wz9*(Bkru02@LXPGL>lbxAI1j#{nU9cE4quTK%sEr#LN}}iN+k~K7*k?1Qk|tp*R=i1$Xdk5{{L@zBJuvyys8ps@292e{KptPO;n@~nij~CqP&_J7x+Aar)?aN4#<F;@}t-@o+cpn_xVUb6jQ%9#iO6Bw?cRhf~^Sk>=XeDTtRsyu__J4gxknlaYMD{11i!;Hy+sP<No+sD@PN~e7_V5hVUj&u>I|}dtF1iM~O>QqZLP#mNCyjaGzy&KAo{5nDIQ9GYbJ~=knZ2H72XDpLlMZCw3w+Hr)ad9H8*)Z8fi{8(WP|2neyj&w2W~7=u1vKSlbMb*?jNys*4wj^xA1inN0a+ImEz{{>G~V|~9Q?WY%BW8Ehp(F+ntdu143D?k5n3h|5%>MxCWtIN?QkH%hFwBAh4D|g}wM<&66Trtw$4>46^jj>a`T^S4U$TR(Q19b)4DQAd6Ar(-?4r-tft8AboB{)!ydxo}epj^QWLO=O^9QkUJjtvoR`%KkBiTmMO?<XOac0W0s$Au#@3>C{K_-#p?*lzOGYZq(m6`7k$Q#La-Dlsa71Yih};jCiv-ek%I!l!7{1uGQPYt%YqRW?fn1v+_k*Fdc@<7oHNlPsyZNr3-{TK^t}5gBB>3e!ms3Z>|TGagn~T_efBf%Y7XJ}klciT`oe4>>zy{)O>8W%f-;e+?nhIm|{h?S2v^SDR7VD)LOmRD8S7gL`b;mlC-DR-<IsIzPL+Ny5u_{c}#q8z(CQKmi9{8}*_owhBf)P6COnn3GtgH<Ymo-)G*^oP-^tDDr!4?@TX`u@Tx}*5-TAPG#Q-!$+s{kNOzokL-D>4+F#%#K@d15+i(1s(XqQ2Y{6qKg08tsTJ*7Af+EmP}0UUL9aIo5Q0)%0q9X@xB$8)VX<x&Tfuu5<a{~1-C|CiWBhuM3>zoC^B@I!<Wu<t6sB7B{EAaxYeq`VP1ARt#-OL>!6j(bCn~fmP}F#>)!r(Exg?p6ykve+$)2$6wpE=G7`_*FnhO(T=+^~>?Y0U?NEuECh<NBW?O)1|EWk>~N8mwVNIjCeCd4}gd0osf%qSV#nTK~+)mO*c$;HBG$;p689ToSFG%JdpK9iZfXG7eloQDeQtoW`C9ikjtbT~3sr`5+o*_vV??HMb->Vi_i^#g6ejUoZu7g*56iKqbrbqJHgIzF8%KL+|@iz%d@H;mwLo_f5L9to`{$uC~@OAh<yiNgS_Vu`N>rtX{JUnvoqjYQu@c+yA2RhDCn=cl%;YOi7DY{|l_T!vHb7a7V=?#O{EDXm?uS}~l~u(o}qBGk-R;WaJ9XR*3#JTaq4GUi+=#b;lYZWRf?X925z!_6;qcA3ccq)e?dlmxB4lY|Tp4j^!ltzh=dgqbOXeF}m!D*;VQ497%~2fJYvnVo<#DKU5C&>WxZf#Ww6TD0x{)H&%G=LhdoU^YgP@+pasCikf1E@WqUNQ62I7R>}J=zb+;(FKEk`?5Zz`GALD4KeI`Nn7rURSdA+{V*qfjvwZXg)!YYoir2-B>8P16?8{@MBf7+4$;P;X_%^{{V`%6&5)_PGD%^_Xo9|)A4yHD=kd?)5_<TL^x)`<)Zs^6Uc3xm$~s2d?b72mY$7XIMS_<01pegZ7WRPk^rqvPx3J6prIa)tJiUg_9z@LsOe}X95eTn0Ed4l7Ouydcj976|V$dHtIh2O|2iFTuW6I&sS;AfSE?3c>nk*r@1`n2StX5+@-~gP(H(Y9QisDiu(c;w{5du39cR=dG@zJO-wq<RW<aT}CgS0IiwHZ@#eKnReW3S&uO{IOsh`s?G%`*+`al3Ta$06dN(T7q%N4a~O7U-|gW|dFE*W@-1WFyWhE`uK&L!O<0&jEF01F<6b7uu5c2B_~}7ZUzQ9EzejvyOvhDUPQRex5eRw?)z44OGQQcUgxv*XuHD!IurCDw9Nze0qegJ3XiGmCDOm*g8br!Qxd|X+MN^=rSs;I~-;;1P`p@11Wz_Qx<j{GFeK2u>efvUcIrzGDOInv&IQ3!jc(gU?_%u^-xf1BeS|qJm;q%KIJVgtM@mFkkC~Y<snvI!jlHDH7QbHCvy4M1_?j_@M?wFKXbcIYeE9};cnlQYw!lCB3^TioE&y)2p>LQUTfh`VK7o4^vGA&TMB=afxe`iHFZ+F`j#7uRL3zb;H_D{JCTyQR{SxzlL~4$Tf{~$?zIn?eau0BHnD~xWnp0=lE;w=ts6%^(av+YQICvO5sdXhFo;0FFJLCHZ*@+331q&hJ}Z!?Ejn(vhP6gLV~rq4#ZhFiX^JaN=rXl)l{sZJ0ry&vEVw}l7zJp>LE0uiLh}2;eg#WyDnfymf$IHtL=*5wKLfp6H21ZHI0|^(Q7F~Rt!#ugHr&Lp{3p1gntWu^oUSuE`H1W{?&>jF5R$C-W`+b_e|7)-hOQyKP8&c;6x9(&zW&$l-eEonbca1uql@?!Z|q*#f(xX>m|nouJBMgymbyG|ErpEers8V@@rXXU`k<#`p~oGVGwdWnq`PE6)0`gN2t(VDwj#-DMhmja1{sra&s>Uq$_^1<G)O|At$A*-xctECto(aj-{C}dA1$Dg%DMn<-NwUSnu*5M+OtjaOPjNYkU@?2s}kp?(DZqfpv&^(S>Ytp;hH+(sUc*t2<AjhD+-q~7-t%g7A@zgL1Q8XFd@XxtT)oppF82VvZ-xocsN6Y86oP0VFxWkOiwr>bG>3ri=v-st&+g%=W*MS;`Xg8@G;;lVLtPd|7Yh24k)d`iC*N5#e~Ie(bd^WE?K~5)rr;vXkgrJV_1_0eX(hdD21LpM`PwAXKWmBbRo&cItE$6D}g7TUpc1AvL`ZRc|)G}#iv_m;t0=<*u)v@?5C#QZxQZR?pJE=KlqS)LuC<-YYwiahzN;U=vH^e)z<e$lIM8(1OqUe%R8jW<X`A^N5fotn5m?Y-BG^_1eSpjus4sdbvw06qe)I3DAn6VX1;b$<1zE_Dl%uqb0w)Ppb3I(yE|rz$Y72&AJT^>@s{VuQQ+V8wnnXsaFgU4Q`~r3a3o6zB~PZ6zSw3<P6)`Kvvi2S#mujeeH!gAnu5%ofw*o(<7#2;92&q#Tj9Y-%lV4pIB#d%U=1Dvc{UO%9}&0aGRUBU0<5g>1bV)FNqt%!>5b82mISzqWDKCb|BW%Ai(H%OB<}SFg*&K^el*ys28pSW^wA|A^=yT$ba|9HO(Ymd?^VI^&^)?%1SO-~U2q>wLJQ{sF=kj{*Q@!6Z(up-vF;9<-TK>eLh_<xyptIl2ywmpIE*0UqOHiN;1#Lf*cqHDF$iBldppMf@)G1BiRw6-e6Vs<#%d;%<Al^*yk}ZRcBSdaL$Njr5g*(&Qs$LHBNIO#lbYxhdZZVBI6gem8AHbh1bxtoik&;Ei2K~i>)<MB;0pBnphGl+DK4BeczhsV!9P(vvK<8ytFwkX%n-y>9?>x3)wxh8sH&e#yn5c&H(@PM8#{Bu?V&eH59ygNdC5pZh0^H!BAy(mdTVfrK2VUX%27kvq+~#lfA;VVVoPkr7UZ23LyDMg@M4};u89n-r){WW1ZPBQm()sZ;A~NIA=!@Q7@O3Vg^{twq=-+YY2*{|!tR!EwKS4zUY8aq*fCEH;SW!YhCE_yHCc#BpgF|i_6#{l*d!*gG`yV|tfrOya0GNDzywWBct~eOeB{a(b`Qn-Xkh#f^w#GTh~L%PDRyi^Rn14TJ4kKG=)-eQ=#|gWO7bS=RJUGgHFKL$%cPj)<sS7vgI;a^R8fEBE@7>>>{k2JIp^Ck!L@S2A;Q$b<)vY);mHNpd%dnR1tH4N9lmChhIbGFBqE!A-_8&jmpZvYn^U!1V8<0VnxpT~S(v#XE|+{n^TD%dU;&%BML8#{0<+{`j|fzV68MN&|IDEKm<>2fG|BcLz0h^qu52M2R%bh0PPhCWLUK>NeWz6mqpM?(e@779Z-c#VtM-xyDtyzx#&q!0F)pEd{jLt~JEwFw8QPbf`FHLng(#y>Jg>&V?3p(sa6miu%<ewHew4W4e{PCx0dg#Z79+Q0bxjG4rTN~t)T+Q72zZ9f6AF38TjLuMkBPQ`jMAT0oXBCMzE)iF+>T1XZ`9UpoP*sD6ILtwr48emRXX!eaIlog!v!b$UAH+l+IvIs^oTd9Ux+{sMZQwjlW*<0LR@8DuhjP_8l~mpE3)oyxd5I_f^=E&LP@FwZ|;UbbB{*kUB6YvZ95Xa|E*R6`Y1bNN8q)8PcvTQI#U%h7r3|>6H`<GsWLFV{>wqDX4|f;R)l!M2l|qEVt;;Wuukt;22Zt)UB#3mVGHhgX+P!w`IF7nrNe=XK_zMEAXvN_iBg-CKjZy|bmqH)FbDC0E>@7gWq4$xHR;A#V%n+2$jSPFRzjST|A*G`k=l%_fbF%0O0~eHK0#9BedF>pFd|HcFUq)4Nm?^scVS4VjT`Bh;zZp4J>n9hZD!8;K4&R067Zh_v98L(kv~KER}ih;2Ux9w!o**{D42k6>y!w8Ec!jHFbg5lnp}ms|6$s6y#rqNcB(MXekL=Sd7rrAP`7a>&KK0yB?2K<eAnaA9NwHM#odn!LW??bfcr$8W`A!O7M}E%D-0`;p6#0%0oG2Ik<%Xj7Cd(N%7Q}4d*CeJDPK<T8f<`;UAz6l7plTj(eSbsR^{9faXeS7;N+%_UOZzr4rz^&8Bbz!27Y1!jjRr!A<rg7@u&vFngP;0SdBnRhQWsXkC^^5J~1Z}>H>)}&?-a${mE9!qG|y@;YBy4Aqt-NIqvKnn?+bwNM2<$SiG&q>|w$+?x8|SVk%7BCpdCaj8}f1*z^XVhmbywiM64!HBPttWJbXY@y73Qo>ELAlG@0ow_06lr5n<8o;rUPNUXtI1j7l5-;BV)Yu_|+v-E%2Vqir7{FLC0dm;Vu0`k{zIPQ-V<(apH_`lB6ByNY2syh9m*VG$z<4XPC*t@qtC;9rQhw?*D<Yr4&>%`;3mRJl^A3*m_J0ree7+Oj8`&mk6_*1wc>@yigWK5|YGtLwX*q0mKgO<&##?>Xu1=u4(odenoP^2D(tB?qBGdWT35u5iTP-$gnyLfORjH9e|`RPdd5sLpU*=E!hb3(tAGhdC<HBoQn!z~DQ7*F?5+6|YXX+aNgw21(Q{;VY6SmluRs0q?ge|Cx?{2GMD@ZmOPZc3WAP2b`o7-pCWG5i9&0Ji{-0G?zO4C|~C>vXDs41fm)4TEM;4;qF=X&x9@E{sA$Jy44pjYbp8z!-3BjI=O{(0U<?^$JQrST{1Z^^WngUrlD{6yvwDnzg6G^88uqYMv}}@haP;>6l}Ai)zh*_WuIH)QP$9><~~}bkfjrQyU?4f-teXmWo$qtx&aA2IJyAiXlOqw?^z^`WQXZ`yf>nqQJn~Ory~VQ)MogiFtS`42+A5Wx+(24!lW30P;~m5R9r05YHod0<Ws>zk8jL-D^@2U#={tohvKdA6Qyi*l}BQPnQh$(>;6J;kNEq_m<5Qg<~s73j#xJE{sv6^{RF0JnqR^r&rZN(mIe>rRqTQP%VnGz*Hm?Zwp;SqU!QM4pTjWX`pn$v@}rC%mh#>i7q4r!3S`88lnjVBH@;4dKxJZ03v-Vko6vj^GZlKrA-yWh!KhvBFSJz?|r5Z>0|-`AhfC~1f+yy6(|U2DS*K+HWj15R3rlhjqm8toz*k*6V)ZQW9wIAx2xmb=Wrb7^JyRbaC18D(KoKCpN^+Jjj>^a%#EA(TU*7}-n}OGa<02y8?P?6w#KZy$(ifUu65h$_vUI-=55XW*c|(H)#>Nssxv!pb2tC>#!O{obRSM)en$iP<@BKEIkIH6rUR~OvMX0}blE6E$K4K==KbEz#J7F;4Hexw=KNRewy(QR+vaj>Pi^JZ?S0pF`+G549lO!3XI!^UZ$w?pWUtHmne5!&{foNo@f(}-)P|0~i0PX1YE6y9VoYRA!A*h(b@_cAZZChsUS4$0%jvioThr<Cf41xOZQ0ISw|?JU&c^n3$nCprb8r6aHd7OwbIxVIbB@VwJB8t_v)Y=?w$K`5Q4ky$62}8VnJ^wk`I3Dw1ZYSs^0gID1U3L3ZHFTN?;dhukCL!a+Y+tl4H+Q*!^<=%t5yazW;i0g|5)IUMt^dK-AEiTF-rzJLNw9lok-OHDdQZODI4%0(S8Bg4Dl_@{H30-F?^XJLI(ex(hBYss8|W7G3jrgj#Tqm{2!}<!#LBkEECEd^^cgVNvWp^(<kpNnd{w@;^vH@MR_Y`JBGa47&pCE)Nzex137V$5X#m8LXAoeQ+Gx9qI<V_+OGfn%~=)HZ4s&!%}7<@C9jC-hRLiXo)U4sz9cjfvF2j^ELCGjV~nq>-o6zQ90|Q>7Vle-B=A%7(I%}5>?x>~`?k%ZIcR#IggV4@zu{9sy*2Urk_}jGc5$NC+4vQOmBG5`8upV723ktfG@Dig0s{;LKnYHUmmJPV8INEZfd(zgQ)w`1PC@$oe1)auwfc%}0L51mcI!{eN+VWuiU46aQ@Smaoc#!d5ey>aH7&N*1@CK#_zXg2LqByth<9YxEC870;Y}B3cUJtBNF@3<io!3kfyWr_<4ZZXR4#pR7B~Jl?7$B6zt^EWii5Sg0XI;MTtinfcJ3;f*vPoPiQZ{6kRRyoKqbZENDR7@NF0vhFT}Gx@9VWi8!h^}$#cH^LfJoPwY93M7D&dagC4&;<#3%(XFGGw3wQ@~J84ueCT}QCd7${X;Wb>ik=NYnyf%Z-2ff%F)s&1m^tB5V{uaQvJ<2tqh&f`5K4RXij)Z*G)axzP+7Io__J32D85(fH-u9$GN%rX<=(JZ^(fWpov_=cJ6m=&iu;Yez4DRuVk^~N8lv1)&=T;{wxAHmJ#TaBz3s48)H-3oXh9%q%a@G4vo>CGQUyQ>}>R!#ol0!=F1C~s{wGW*OF_hprB(@hK>$#ue@mE>F5AH!I_HwaoA0~4V0+Q&&xk<sV2jpk7NB$c!=H|Q>h-KvD!1`t?Nf)5-VvPd~?PZa~98XCV8ln70WBfU|I0Bp{2+;J)+y-WZ3{21AKBah<3rKZNa&rWYJb`nHui0q?A39JNqK7NNX;nTT!tre=>hjcdk(Sl1=kzE4TMnFw2;{AD2PD97Z^2NM6kfztO8qB?dBQ6&l|>r9U{@4DCIN7W8+%VD7{`=&^&f+;mzeZ~Nm&_M(zdd^+|msmxJ8({6Ny=aVQuEeJ4TSJpg5J3oY*m{ck&c$g^JF{9&(q#aGut{Kr4|aoDvOCSSCy<alnE|U!YVFhGMvn5@caNNUu|*d1|2S)*BX~Nk{=3;Snfdlu)E|>9sF?P3k4AwqPsJIP9P@WxJT^t?wy`cnN`0a%liOO1d7QBxAT!iiKrNE>kmP3T5nzeCUP=o|&BCE=JuaDan7we&T<u?LTUE#)(k2!(m4TBiQeLW9Q8YkCi|*vQNm!JiC79Bnv*M;xWOk)evnMzNzxoX;w*m0lE}r5_`jg<)4`Yp(|XXYUg1b5{^Y{9F9mPG|<i&3a3EVZj8(9q(~%L!;ctUMV);@V4DflD@8+g;IxNti{g~j#}OT?%V>NHg}6krbjQsZ*;|P2dYN2IS!RfXi1@&V=DF)!3O8vehcYb4Nl|?-h*3$YweA%k?pTExaAM&AvPOogU<>yY(nKG6+Zv&}#2{tyh6GEZsPB6CRLii5sE6XkV3#X?l2RH)#j0NLjvC5xV9(Zc+Lkda#Q%(ZH6E8c+O*DVOf1$2QU1=G1keOFPI^evM7FH*YHS_ck_cDUiu?~G&Ag5d)Pg$(vmx6YF*QTb+rY-k*4O<I6R}il^wI@0EUVJ@yK3leG8Lp53xI)Oy|iGohW-q&GBUBIS*(S$Fwy%tTt8g4GWHmB7A#m>@`bK41$KesMxei}N{c2IRK4sO-;4Yn-T>|(FK(Wf%kJOSIbszX%z@~Jwwn?Vo%}=VRwAYB@;+cabs8tYg=0^YNf&JPtNX4n#C0Zr!kbC!V2XF?Pt}TJScnu$$n0N5@}nZf1<-Sn6UUfZAw<(W{8Nrc<DNitu(=lx{!sEZXQg3vz#oU|pphQW@)j#QeJNi9CHCUt{P<nRd$U!1#)#ye)jBRp$`jFGVMVx2@=eIS5J?$wpkS&Q9bFBZB=cpS=n#<k)H3hw95$_pD%b#lyLkf~Z2ZFj>Y8haJgZla=(CVAj_Hn>aZ!K7lCV)&(Azjy)yn;p9Z~S7?uteuxi5JKeBNgF!uz=MCHcz*v=e&poD0+!b6_^b!9Uib@&nQ*C)_hpxr}Zb5ncfF@pO<9SiN>Ukg~!)&tnSH#$kAV>Ef9n{@m@5f|tlQw0eM5b+GLrLUh{MLTM66*I%O>=q(d9Y#rdZE*yV)>U)Lig>M@ezAy!2*Oxj<3AdPcJ{&{Hw8E~B12JGc?M@wqTTH0gaaD-vjZ(&iiVZ;|T!7&PS13~rP4xNEfjKfJFbYNpvr3o~yhsctL<Da+vSGAeGd&4oo2gQjDf@(Bzr-T{i2{NGw31ZcKLI%n;sST!66Yu~S<N)5Lb!?=8XF4F0K3s<?o$JdLW7epG{7hBQ5=XUVIk%B7mP!*oypm8n2+sa5$s?54D)T(mI3Ry3ah%M$*(p+dP03q@I2bs&oOkHMpwHYGmlhn)ZAiD1$>+n*K8gcIYT`%yMlVe1o8al7*LB0_6Dc|d!3Rh&;<!~CV5X2L5tK-qp_H(en(mp;OBd+M$B3UW0vx74|Ln8W2_+lBaA3le6&I<-+%3L;)F?1xn83?HRbQ|NWGVmCnP$?*kWh1Be9~X>z4@(KeeL7_(u#W0R{vk*_W#24)cl_+p}a-RnRQVgeKG>*qx(SoZ;Od^_Oe`Dyv`wmO@L`s+yZ*8bwg4X0+yXPh&D}nsqYmu&sA<CsR7TtI1ta_oC*aH%C<dj6Y!?mEXpvrUWCxuU1)0oT>`Sg>p~VSLPP`Xojs{(g$^Rmmr<K&sKA(wGeSK*tE{L2)s(QkNT-msUGIUeK@zw`6T(|!;U#LV{KFMz}!(jZ3oQdBD!pmnAzimQjGbwZJf5O_guJB07pQ}M&?;5dP^H`VzD7@6ltFp(NM2w02v}|abDPn5g-z>tSnoe*A)t0hg38{r@<@>n`;+sQXS)?RX`#i^Rt^E9G#o-Z_h);P~lNXA=m`Gt8R)UvT!nx13pKAIj>Z>InO;7lQCqGN!$tLlu{4e&=Hi9Rl+b`Fwr_l7;29E#={f<7j&);IwJz$s`XdaYl?&va1p0p2s#azzBA3*l<i3^PPi)Y)Jtb_tfP=qT0GyLV&UklvB$elgnhT~+w5&;KZ*^lJ>7)VmQ{7i=x^4-bX19XF)zKTUE0pxs<9x96_QgjQ8>r+z_bS43GwwyQ;rD4ui(1t|H-JQv?~<RuP8~QB56wnxRC9$Tis8+#N$u^o;G{9lD3opr8O6ix(HoH^^{;(w#$-1hJf4)rv~FcDhrh;$|yiHA;shr?lK`vLKFg-f-~8Rzl#TD3P5?dB3=(_VJ-&`d4Z&dKlqH&g{YurS^;f-@ot>$GD&teiQ4!JB$((C$0#JbEOHClWt|wbaF#)`xBYu=A-V$6Z8+8XY=epuMJaxwlhUUX3;1f$OYwkKr-8p#B(l}Nxj%FcIyod*oo*fhEXR*oSvqq;J!~i})moNI|B)M@<U-X)!EgTObB2=ibaS0Zb*1y!E{RMToL={N00&xy4Y^>LE~k!FwpLsdI08wo0q%sFyxPHui4)tsVRp8qK{LWt-2@A<#2!*`f{&kiIPIA_ABj>lU(4gL+T@J3(zN;}61Ha;j8AR1e<60JbLDsiPG-#}1I)M`;h+*h-~+%f;H=op6J<*!N&i9oC7doQdMU4CNa0S+xkRW?QfK^A6X^7%4{DOD+)#IdgbXr^?&z?fkN5PE4r-nU;#H@DD9t4XDrO3?U(XOy1=$a@<@35Uu_U#%NkS5Tim$klXTVdW3on0B<C|R4V8;2wEA7$KGAGDirE?Qo(~CNqrB%BQ!hAaw-IxQ-VQL-#JFh!KdLwz<hMND{mV=)_N0!DUC`Ovpqu$nH@tyIpn!r?LwZyCt*lcLb#8y*?YdvW%JiPs@S?Ek$0^Tix^(Ut0|Cet06oE|^DOv|_lKd-_LMkd_d)R<6Mwl?i-eUzUP$<@A=~4prV+3HLmhD&`n1JVd(&$vQqAh6!PuTlBQi*~HQot;}d@x&r7cFnWE&8c&Qs78a!2au^jGQW{S?38dB+mS;;~U8_DQ`r>r^GJ>8*4+IELQBT-Y1UtN*0!gjB(;Yqyf(r)sLxZzJo^YBkn_3iiwPl>|mW{IS~e=V$84`mi~41t8*^>o3Aqv?5n#(H4y~K<|KbEAOsiJZpHQ{imp5#1PE%IP2Hj@yC?-@S47#r8=K$8OUN<$v+>u3X*jB)#@JmX<^T;1H1e-c{9OuDtK6Sf6y6Sw<y1^`|I>SDcXz|HSH_j`h`_lCUc8s($ITM9xSm%7Q&!sUF4Gm)oav19$ulk4Eukiy_SwqdGJe4me=&-CPzpIfr`g!b#P@L0fm#Ff#p-|G*Upq2IjISap5zp2U6)H&VdwF=)>ee=fHt`amq?qBz50*G+kbJIHEgWl^WxKbFTI$;jf&h6$uTx~pa{u}>Ol#qbs?ZI&<chKLD@nkY%m}j5KVRI9U&Y|APa5#ZI<8{gFQu2Q(@|VpP`<#!n!+X$@1`|THwAD2#i@r@m=r7ghl5X6zWaDd(bJ$++C9aGvPUNQ0U38#0%QIfdYr@A)C0So5d|=(?XC|Nd+#nGAQ79eWE3XvseSRL&i9c0#tGU+G;=y7=WoHIb0haoFL%p0FwfHS42c2wiuWx4Zr}v0J;DU;)_Uc9t{UZ2|ffjpIWfPDq-~_EV5X{_Ze?;2_!<N4F%6|R`|sr!$+86(q5(!W{5f1d2}fuxXoicyBy&M8iE^g$KiSt=%_LGN0n{hLLpRnAcjSlBUocYD+e4XI$Ib%)@wq~=}8HqCGus_P~D@8bsYMc=twDdL4wWT2Mn}Ux><-=$H@r#E*?d7gXQ568O4N&><NtXA@H$RtYWf}i3C;3;oAhk2#Y(<h9PDLA%g_<zymwxPmu}dHI#6TD4LyXYvhVQ_~k?BRkG_Y;cAaClu?`#)?)gHsMOrde9En0v+6eSkNq&u5(NxL6%s~kgATL`Q@*;#Zwp;4<U&avMiX=eoNVh7^NcLQ?ocreWF-I_03cw1Yg9lefFjTXs7V+sOQ`UA=zP$p&^*)EV>^1A3y9l4!H&ICG`zWt+*>6No{Wt4Xfz}~g?=tFqR_YE!i?{@*rA`{zyp5}1xXMgjA+Rhd(6fay7x5qr((Ogc8UYi7(Eu|666tOjYO1VY<v+EoOhwDHSH9F;xH_XbN%A4eQY$>NJ4Rv5VV9)dIdpApcv+VP*^x~k=Q}OZ69|K$eB8c8W^Q*k@Y?U3V7ZT${cuw%51o-{cUNuL7Dn+LUS20EZ8W!AVk7+T4d|>Pjgfjn#s!wM<I;G-Cexlzz_}v_Q6Hip;UyqvaeiBTD)|j^UK4=c?QV2K)Kjg^4X3e>4JLkVIovMs@yzWuohzprP?k+LJI^9O!KIh_NMZJg6-ggXgf##xzOO0qJH+nyPHjwV;V8R)-y$Ay4D(=={zHkg_%RNQZcJUD?#B@7Ya^4p<GDkmQc@r%^H&+Ns+RZF&z>beS!s&ixy0RP#H$rgm<552}h4oI*sy^9c+aP?T$zY_Zs;dfs;-MS?qAyMV~p}%y9>Y*%q88@(>#Dgt4KiN7~$9n3(uRROXCauSVE#y4h{k53_Bsy37i7l(4L_oUIB%h2f~9rnBia2cv}vP*5ZahGU{EDhcWV!!d)BToNWx2ErJS8D)@&h=@oaBGROwkYNk}(#zMnBHQ-U#N=b63}f|5Zyncpc-8cmu3w2|QE?Q3V5*|zT>BE87S(Ggu^C{Sq1ws6MnNJi=iGJeyK@7<M>?SOd1!TQX?kD=2rltMRcVPB07YtQ+rZ;GhAj=zt~5Za(*T0i@L}p70Oz@-JAO#}yIHJH(;?N!7s_q@g9yiSV)7@f&VvjX6VMFQ-ht^EXjl8a5Os#zI8vy|ZHGt@q+JvJf%2l{52y-|fs^_5^8`j;gB!N8J$VzRVt(F>%oPh`JF{WN{H+uX4B)ZCQ7WMg@^a_dfpS9U?TM)!rVvmaE5n031Cdd%&wy(@6)?_2+nmj}cjO@V0RgM+S`aLu3w`Hlm*|*s2;aVd;()zL4t%*U@m`kNR-@}RS^GEh=46$bFS-@^T4Z#L@E+jP*E#wrNP&KBopf+^fpxybwX&M+m-WdGp$5cH1&ntbinXBySk9lETpOD!Oi3ek!l2p^dgMs40yoypv)`OVMQY6vaM1zXzk=AjlGXGTTJ7E;#5-MvTmtN(!n-0+>3dT`fIJ|#mbiZa_1nUGc#5Zt;A=*VSs3T;jd)n0%z43kpBlorr5g`bGrN7<B4E)qP_I0<;!xu++O;FKwQy&Tw(txW?`KhfVADGbl%CkKnz1csAzRhud>JZ{&T`WHo@Gwn%H1pA5&f-DPB)p#@w@WO<=y)YGha*7A@VJNXK0m*BZ#z)8u|3%f69b>3ZaopaJaJksL3X%5?4lHQ>`rV;=Y5pVcGd~0CDu-S&{uL{&o#R+$84&S!3eZps<if7T?)|9!-pA7EP!5>7zV$<bf3fVImpNNxH9NUbHtm<Ze!PF3cfNtlZ6F{UJkMud!vST9t!&x`$gNN<S)B%vM(|52Wq|mvYO1-j1E&btxNRB_DOZPnqk`x|gAUU{`Hk!8|!<Oj`*R$#vOO0vRR*e<HBQy?*~csj%X+Xff^C&{VI{2U16A0q@2GGX~#u^O8!qVj>%c^Dasvz4>x6i@*+9=FXlj8XiqOd;GGmQ!{6d_Y><lIq6>jm=Vz~dT?e6ahE9`V4*qN&j0rhrxSpJi;My06>knGa`ex4jqXfX6l6^%lwo2sfayFh*G8Ck*7M4<!HrIQ+niW;AnlP@|51k|<7elbNp$AO|9XDM1MbX)S(30WF5LrjarD>@FMC6yus73>zEv<{u4n$Epq5#ZXLWIrL;lgBht7ANp-)9-13B}aZ;Pj8uoQtIOEm+I3v){i)FdW4=(aRu>P+?1oEz*Hz)?a}sbe0vuFJ!Ws%%DX4!4!q=``t3YyQ%*RgTBR5MH+~iyeX#T-TFnSvQJgHV~}q96OEubtYwCPZ9`Qw`Zr@>)_FZnL2$B@b$I?j!NkNlPd*I?Z#oNW*cVhtRn)D;MEq;KLzHno|@JSI;*6xnPcXFLbDXgN9j9{G5OLXDP%wK7csINWo?-W#N108%C`%Y56aa-==pVNF99$3iAKlex^O3o@y)GBv+NEZXZ%EwueKI;x7G@Cz|8~`Su6L%H*PGNM4ph3*+}#yQ{ScROx_M$F-ds~-T7Bdkw{;p&1<CnNgj{0kb$dk@y))eby0e+qL28pKb8rB%moPH;zX=ep`p)_HZRy{FtNJ7U+fvkgB%}6k_x6R|F~rJEY5!XV-vJ^^08X18)Q#bzp={&e<GVrp{GGFftJNl;*d-;w%?6qsraf`ZaH+G;cEwiVl7m-u5GGirn!!b7a9J%o5E}%L9@u?=Xn`yEV}hHKg-?97<CMN5e}W*IDutc&_3e!Wn6jX`BiFe(`osca2CC2HEiPwuQ)ttAQp5p$Z9had#H2nrR$2#z$DODMo>d!nyn?W%+5wEwMg8Du-!b$`uYNo-7WNFR`iwjwb82Ge|Q-42g-tw1ZYD?mDciTF-qSS^9xNfjbu|c?1cu<C08hHx@h)?V78kx5Z<*mn2(;h!}&2~B4NWx%`BITs85mR&x3e->n0TNf<<!%98&HQu&h++{~U?AIJw(_&H<f;hSSD$xR6_;>7!H2@Tu}Zk)dZ*@~!>~7=-?Z`MG!YQz!G(Zj~9iC85*Zj~ndKC(1V(uS42P#srf_BY{vNhK4b*?=2z@wbO)8_D(fB%H^5I{3PP!qR~)^n{N+B6!aH$x}20C$!@<i21Wtxn>|FmWUyu6_=ZO)iPg*EF=3!I@sfTtMy266md>J%Fci&pMEct2^}Gw1E&}g7-;4O}10l7^eIx$gEbbCuZMPUYQoDRIaa5+Mqi{sym?gHluQnb3^%aZRv7@B3tFRpQ4Bi@q9F|M?(j;?cjVH1h$B@DS3~j+qNb*GG0MZjdT8zxeSH?Px05W)ie=UNkW|s#@p*e3}%}r@qE2mF6#i2{<vGQ2=p}N7qk4S+8Tlqtpf?mFb-Z})SMP;;Yj-f8}m%W<*`%ZDD<}@}H!4nBk_A?;J3I-T4we!I=p}(d9L}6jw&a~{G=^-Xiu8bMT@8ik3m9As~fc7Ezf(<o*_tJR)l*-RT!TFpVL4^-Q0d2tUqw1lnTzf%~x6s;z%N9GVg5iI*9>SKIHm+N_*=R0!Me|Yi28jv6kK56PstTxg^b}rmrPeTL(`HsHS#iGu?0rwSTG_ZMr<<EkNGlF8|2q~QNgX8O=A{t5_Y!8hCOr3^VtAVMMpa>TX|Pj^lj4E@PIa)%pD}b+(lqMH=P#C?nm!Yty99r<SL=~`>6tK-@cJJP;EEXCUNdj`&bWks{o!|i_(%kH3p?gfjn~*;qb!aYC4tr!jRiO~>9a4=K^ax&|NcBy<=p==lQ=MTTvnAc`iqLISa90uA29`D#y>aMr^n%hWj>{ZSYbQqWJ0-OxYv2i>ogk80lemK@DhBv-|gca&s+0X)OOPAm=)`;eQy8&?Gr=|^V3Pj2`4aqCgGbw{p%B~hGAmN^r|OEBTzMo+GfaC7+}+ToCDym&@~CeW+Aj5QM;TJ*&}?vcnuALbhwuE&I&(TP|V-fFHPx&x{Ecm5}T!uF!0Fz68zA5<z11txAi+;1s3i>Rg8PTiq(@DY7s}cK5YNg7cN42AHbxDoP6M4x0bo)ug|3!Ns7L%rhnlu&cZSLSK!z^l&=xA7t4_C&91~LKo1Y@CJv1~#uZ(0UHB`<5gr~rgSB*Q_;W%70o~f)&fOKWYnD5ed(V~Z+rIN@s^X*xV}PH+0APHr5{_TxEJwapH5E0<<5_bsO$6e3jDDXM7|e?oFqFwJ&cIFi;3Lpe)GtRKChQmk8~INAe7wo+qsEBV2~b=$91;ywd4SA1GZAJ3J`rBtI7UOv+Vw!Z8lawxhG=Qc(CTJaYtnErJ}{4(f&nI7%zqcinV+A=G#oM^$8Y>G!&k<S$zB3h2*9pjCxTbNcqr$i1Tbp4(u)5(;Kns3T$2Okr9De48(#?!`_@VxQ~=HgqkCo*xkmzSASoQr`$D&}E~LivDe<Q)qf+%q(246SgpERcz)Rv0OD@@IxgLD{NdU#DxCq!+6U<<X`~gV|&`0;im;~U``fs90K%F68#+y1J7}NbHpRtB+32DgMHus+e@Qp1{^NT=D{Kas94Ej7_l$&<cdwSiyC#>bQ(3($>O){m+iCCY#fNG%J!c{!!AMdg2RlgOEKuQ{5(*GCj+?~HnoB}kT09u$t5+FcT3c~@@spTm^jBA-#w;8lgF*3=NWJ;ujdCfS6VL%H33jq!RvMSJhYDX8n1(|3pl0MVYU&lYLw!#T(f)lw6V{VsBTr7=Nk|C8$4pu#<c6Xd&8l~czlp3p!NJNl`WMNL-c2E?zh{jMHthm^*qC;guI)^M$mx#id*ZI_VdF>#D)-mmmem<-U5=zX3{H2Oly+qu7q_kbAIucb-l#D#3FEV)qjVeVSSrHrh{77b{F~h@fCF+)l#}NtbhfFIqG@@4xnX|*Vd3r@cPu7=X6m=wypCw5?77~gMrzAu);ciT&;fNo@N=1>#h%Y+G6e`b|kr*;jsYj-N$YoorA>JWly;W3=Iw2h*UZiMv`K%60h<MXN(?cW9O^<TPug?4vjm>!(L_`roBovN0K9=fS4d4F_w+W%@WV0$cmCZ25d}1`qyjt!GvVBopII19-Wt9o4R;?r^#VK8?2r-IC7F>xGqo9?Zob$VRh@JI>$gqf39X-Mga+lB2ygckm-3e%<b4u4W#KTc}aEE6VMYW4nwAzZKCbAML>2#~OY(;Sv^!(FMxr9{9FC-HVnkY0uvgV>I>qsYx<|Vy4G4vpY>|T{i<494^43RaLXPcfW`6;6I&ekFYgQ&94W!KadGg*=-A42BGPkYa7TiaL=KM(3t&6N#W&@{?%{$(<D)wDQUsmI2R&pAaEE(tPmVqBNs&hblFv#RFQc}3RQX{|TcODvy64(tAAy8=;X`2r3oGDyo|&2(g>jF?;6`cw(grl!=z`DaKB>Ob`<Mt_-)szmu?BScG$A2Ld^P^yqA<y1jIiPGcps<I)RRyzFzD?$E+g1WUR8-wOzn{-bcZ;xHZGL(0x+irq&%{d#^X>*DC2ag_7+z^)xeI$NNYaArfT|(Yv$x+P0$Wr6{tS2fuYE5T;NHdq5!6_-a?<|T+%5To7s584zaf(!(g8Sioe%sSIJsG(OqYkf%X6-A^S*>pSGfsmX)k*o4J(dw~fyA3JK}88-DK+=_V#g52hKMg$=y3c!QJE7-N2WsIwPr3Bp+$Vx$7j&?r2O6O|8SaAX=WMPW)!GaBVw|n>f4BxBM>BzgHa$5Bs2hk>r~pMA}FK)1Q?j0Km!maM3C^tEC>$@m;fPygbynC1Se7;+)yx3@JR*{Ab^0*LD)eo80hc<v0%ah8)OiH0TB|I0O0@(7QkSbfdV+d3Wi}1YzSZg4Kxsd7jPiK2h}LXDA*Ko;e#4UYnw@A<tpPJsbmPpuF&VRA<1Mi{8GuCx`!hAzlt7?_(Q&nK_bI?Se*Bx{Y0|pQ)SI2XOY`Qq#>3nx+nr#(khi@fnFn~(?oS%JCzDEshYp!8EKeAh7{o}424WaL0@^YW168=RE@&j$H-JHRcR}ZklonGP?Apf+E8jNp>lfLzA!3_U17HHe{3m8bs>`#4OFx150$(gUsC0<BJU&0d4m-a#S+6Hif%pYnc!^71yc8-%!E8rbBsABx1RE(#%K5|Hz6$Q=K+WFr~?M9<&*X^gH{m?5{ROJ6vcrkX5<62@iL-VmZnGs!Wf=J&L~4fL_`7^k&z??NjiWjW!f}`RK4zP7c3)by`Hi?`-IGwKiJVsceVtE?RA-X(DB7l->p2IO1<9Emr02Lp#mTyyBZ?p<~DSfS%x$p!=DdkD^D=K2JZew7#m`ehbsn8pnhWinfY;Wfbi9~eK8S@t8i}+0ip1M`byB4vOt$4%#W!4BEi`Nyg*-?I8C2Lrw$`Qag|(gVI{w35#j<G?@<p<pF&1>EfI{6XZ}m%;9ygLFS(KOA?xI-R2-v!?ZDQ)h|VdL)0B4*HK9`*J>>}$wwQ3Q+}Z*tZb&Yx8;<)=_2F)bJ&{}vnz|SO&b(`gIo&Bln7;}+u0nR4I$-Vqfh>bYtYE}o29p+kj<9+5)2t&5^ejBgfu^9oP-my?jGauUS5&ZqInCW09t2m`JZh_U3Tif{NT7;(li(kckh;s34TW@vjATL?VB##ZLKigq12Ji}iut*0s*8BI(z^>9GcwRcC>~deNaC{r*rbuG>w%Yov1#lKqt`x{NKoJHIxVQYTb1pV5~F3&?yCzj%MSI(;YGz&&kRI!MG!`Rsi**_(D_?9C<o+B4tjd~!Dt;mX~2pm-2S}aW2rZH?l&T-O0-qsMuDT{t{+_n6&5tP@W}&HKoXx7goFo^?yWTBBxsH$50Fq1;ffTtUCdYQ9<D!^)Z;058*10@*lF2{9cqF1+SApeE@wZiTTM=tIDQP7%O%}UIpTH1b?A9sRl2<uO|Ba|9`uP*9up%D`O$QoLqF20v9kh<JMUAN2My_32aM0S8LnJl%97R>!x+4@*&i87v+crKfv|WdYmxLOn7I<6|C&_htnBY#Qpx;jUYmg0Mtwy<?ho6bI2+q}C-${GYH;?V+D?p^xt`Xm4cYotumg%!<4S*OJ51ls)t(3!=1C{~l=hx!13UA9&-bh9rOp5$C*rtHmfBP|CT!o_x8+nZpg#>UpdEg+D3X_eN^8=uIx&HCN+d8d_gpXH)$uTjyvD&kf`3ha9hU3@j1Zu;qMY);u4uU{0U@c>HkXd}-6WKpSaQ}agWMX=AD5-?r4C?29_`Q4Sar=8e<_>f9*_+e<L?6!0)g0((pi*_*QysaoDp01#=qsyVPNKBqIYRnB5=amvIKMN6fNk*KDx!0k2m;z&2P6&=7S~Y&XdiI%YaB~%HJSJ!7_=gPG8aSkK^7iVuxU{V9F=r<Ms337)ci(u&Pq!YG|a(57@s#|Nk5;nbNG>GLFglN(`c{Wog4wN{X}DxV>qH-&}28tvqZvcdJfb=m>%2;9-6rcr^7%Mn6xFtC)1#3UwpKTbIm4S#$QOVR?G4O=zs<(*Ak*>dtIMg9_|%+f9^WXE4MT0DY$c+T;QWJatyhisJVTVlQnA4)&{tC&|~=Od{k0Qu_1L|2rV(o?Aa(7WkTCU-Qon1q~-lF)>!MPK;ya%jMn*nGms6gpElpO|AZ;616IzRuh4o)$9UV@Oc%844hHRZjyM?*xoyp*8&*nU5`xCTD|=JsE=C2T>w6e$N)btojVirN$L#goiqZ>3Li8)`;iu+1E*O{w2g+up8zK~m?P`o^tM$k^Eh*=1g~+aQYYY9S#1aqP0KN7iQ;fgci#2|QH|!cufhp&4#Xlf>(UjAuVYqu;0UNgt?wpUJ16Dy#u(3}Et_fMasXbJ9xN28uGZ%P$e4|r7|dL*`Ic1n22dv@LXU7T{UCsoL&adXn%<h4Ia&Tu@(m45mYRAWV>KkaevG$$TB}o@r9=SP8toJtd3^nlMt9fO=?-I^zgMX*`;qduSdS}_R2a^=_+2*7PzdFd!PMtcF?O+?<Znj#wT<A2GEc6sWR)~AgN*hx{jVVORVHQ4qe#55$`ES0J|PDEFdzl-TZ@rV<{`F?<V3$+yom<Qu4QIG(9}6YaIR%iu;LivJ`7-PRX<ptCV?IRe|$-yptU%*gy!h&fXrtjqE#QMG2q4MG$Jg+>Fmsyz}&whH#cg6CqhB8qz`w#Nq(UDvwGm~VCFNDTQj^%GiQE&%}Ql7-s~i}R=}A;o}r;9r`#@)P_)2%k9+5?>cQBjFu4NwRiOpQpC&Dt_R?S?(z*pNc0rFb5?6>&lKlN%uJ$uXV9gxVDgTJcpUeqRvsm}UG6agyjeqvSB(MT0EObbLl3`%z$8^1*lFTsc9MJ@!L?}Ri`j?vNKT8&u?15*uMCLuU@ZiGx0uZ!!6Tp|fKB{~+Ck4RP5zeFdK$y4#v<7epk2k6~0DvPK0k&K<=8{e=Uv!mC!6b#rz%irC_R3YMT1g8-_4SM75J~13qu%w?xTpe{lhcDzj>%Q?)wAeD8SU12F3VxuiFN9`DchM#?nPM!s`%96cD1*$|5p;4P2sXRpu01(a;T_^D`UL!Qn}<LUXmpuadJ?$*bPV<XLV*Zvah*GMjxcBI1|-}o(lmjQQ5MVk$r>Yg^)TrSr&jA<vBTX8qmdIP-R}4>AVKHtLBZaYFO{f-1MhVR&T*!v+&dU3NuZmugi%PH=IXon(><ZK~wU6D{jm1wfeR$m;T~t(uBC~h!L-$1}6@Hx2WgV@=_u6+9!{`tJPuAyFZqr#M~hJ{7wtuXa#*u=ILhYzK9qjfliCmfGlxF@?!gq9U_;ln~(1HLajLo*5yezbT2&M9v%cjO<{z0lHmBbc`(bz9;~MqAT!poC4c{O!~0_)agXCUE<F~qaBGV<Rm(ZnG^(75)B*;je&gcS2O@ga%=BJJUW2dJhtG>&EO+LqV6s-cahQ6$JI6Ld&_zn}w-WdQ^{L?2Ozp`&Np$?3WEp@z#lN8%2`X6wG+P5#G*GEljd^Nge=Hzq(~m2$!f|KQ;o8bkBx|Ju^&dtDW9j@Z?Y2{p^f{BwS&AOx)sO}yOZA=XFuFB`TBj;D#<}9Gr^wFbFpGqx=|@0?d*_}xiegkQ8n)G#tIV?w4A|;sJe$k|PXL2OniDTFrT+Mzb33{d#rDyl&f?h1(#_lk)^jKKn!O2-_|LlTY-`-V+OM|4H#I;a`UR?@gNt`y-GeH_+815gHcjr!udYsj^_iO&ghZbAx71FvSRcn{aq3ad2<SYxvgoy-1$;p@EZsnozX#{E2#1uW3O=)=b{>Mb?iyx>@XDz!kwYGCO>XvvycI$wt38iodGRun5eLNzxGeax(3`Tx<<4R+ApMn#e>$2kvHD>hBteXNL%ij}-%K}M_tIC+Q-5?$gH@0527IEQcqX}&o2Jwj&bLyDg85e3NWj)nCyaO7^gx@H<+pUr9Hu7!#OIqcFp$)1M43ST>yg^5b`Uj-Of7{asftq+R&A97N*o;OhB>-@R$f`27v_cWG)D?lmM00VWXp2~td_MEudql&zX%z*PPTE$LJ442+m28@JctUsgj+FQyAUo%L#68OTSG$9QzvedT#a!QPM(&8r-Py(ie%Y_?gf<?BL%=<Cu|<50ff~%f$t8W7?UO*ZVjgJ?__WGbMm{<ST~n5xrkqQu!LofN(yFWm8QtrcBW1<Exqp)J__7-C*ha{cLTRh!?5}u^Xt43se;x$D0UXZVzK61Cap;3LSJ4wV+CJN)-kIqG#fggcLg-{E4G3{u7UV3Gq@07hXmTQsmFNR4a?1&D^4kRkzGtojkui+W)2s<$&0I@UAm2BE%H1T4g%bslK`&^wv1P@r_7!uT3IP^9V1$^q!nvRZ7OC6BwvwxX<b8(1h!Hg1TtT|b2+_yr)~&<XALFtw(f7n0OUgnW#w4jzq%S+#Rh(Ns*<owaLvq?(f)m69ArQV)-bzGdjUW@TiYPR-3c$yQp`+UkC%0(0ht%_9>e$R<q=a7{AYmYYN#M5GoK=pqV9+nR9>G#HI^8)Q+Vg7CkEK72YGs^1kp*H&faH@PS7#V4Wfqzsl6%tcwDp2!0h}ob2tqw5h<2~Wbt^DH~h)&yjyCvrwoLc=>kX(SYzkE^l3^IXui+s-Iw>ru0OkSbPj-Av+F9r!*z9h8Q%{d9TvQ=CAAZo)q6sSM_0|cXQ1f);9LT3aFmPwPp=18s}n;<s!+FFYZ@~ga4`ml+x7p6k7s3UGjhXd6EaUzh4%p{yUeGLKpS1o`rAJay5u?Uc2og_N{=9)`b)#wpqBfsz%fB6`(4?2*Qu~nXtN>|OyJdI8$nm<HT9xUub~D^glFeVo~%B}GPpiS8K-~oy?vrS1rE|b!k!6hvtFk)HTe1u2`C7#w?l$^n;m-28YS)_2U7N6mgQkFR$r2m(o)@5r{A)$-mw5cyhx$l!MIZY5m>T+e?_M_*veNi*l!c^-x=V!JYJ?wX43mOsL-97x6S&AU3t=BDWYp}70b$J9c|SgE{zn)lP%Tx<j>x|w^9T3?I+MpKS#y{I@d>~Jea?bR;HIM3|a}_{Al;WG5hk1mc9J(M{^nb2L<aXtrr;kC7`8n!_RMg$3=tQEdD&8^0l@)UC=gt%un}8R-64dXQWaA>TOV{Zp5{qmJDC^7_aQzPHE9;J?9+d&fNiY(xc2<N8$&cCUF_Qlz4uq@lD1?78{R7p<VjxUeg>T>y8%Q;^y1M2Yvl6KrypE`{NEr9y5Rawegc9B$fypQj|o)B9EeVE^SFfeDSWvNRySnwhFBgO|9*qS6>Moco2<jC}5o#_30^JOjk<_6hP}wWc>Rs8+B*>_~}s7vL->(zhmrvw#f&fq3!?U1uF=qy?{?4IZTTZ?5ImW4DG)eT?Zz<JbVaQa+*~$%84!dALIKJ={as?L9#Lr8l}bm-9}9M`>KqrT){>g>1IxoD6-dPcps<WZ?EZX-yC(CTaRutGaHfItLBFD@G1NA!(`fz8wqc<h?hyiroRiJvIY<Q17Huu2dzdk0H5urrht8x1D*|W076H5zZ-`@Wg0>HnG)v6OUab52m+Y76nq)c;VK1XI|X3yTSa;)BTyyidB&W~<4;z+6_(I7p}6a~en4RkV<DPIp}XmqED-z`7X`ow#_%Y>Cxdxe<5hUWd0+x)WIaFX-@@T5o5)G}hX?*LtfjYsi>RrTUD`B6dIOp@g*G+-X^h%D-KGB{edyo#cH;t@4UA_)g!Rf-wUuA+6@Do2o5Kipckh%kGBzb4bqyN-|1bT&5|slc12qGWn@5)#N#`&f_jVNV&UQZENd_Y?h0-bIR!s{LiKtE&5D0e)n?Zd{>_M&zolcEdr$cpWhm*h@TzEG1U*#~<#;VrgvWaS~WN28$xmvYe0Sny4R7KK9$1W12i+Zt|RzX1#T8w7Fs4TTIsf)1+UPz59QibbEf>jX?!$nd@q@#i`*{ziW25<@LGN4Rag+mgc;h%ezLK}K7T8Vwt5hf24J8`jy1`L>BYe@>k2cMz?Ji4h-{zajd^ZQ$F$mMk{4GF1NUBDtH(Hn_~1riaRZr7T_T)T?m?INg-D701-;rVELGo9|uEJ;?s6h$I9m}ry0-LlpcI34pxo!?H5EajVSUA-=qvfJIb9%Mw%6&?<zxIkp7VGlCsKJ~`Dk*Xrrc|-^ksZ#1N7iyhCzH9ytPWGULtmEUO3)2FG9`$-GeSHwc=5RQ%efi?+x}?W`Zu=EoS67h;I>`yq3x`z8#kw$|!h`+DaE*7ri-L$-Yy?|7I<Ct#)j;5S)-#{Gl+N?=dDD(hUpjMyIYN(gN`_1k5P)GNBG`LofX&^LA7ln>;pAzO_&D9omR^niC2w5VlJrh~M}7p%W@mr~d>`x0D5vkc#JYQViW(9uNH~rG6P!q7D>MpFEaOyASk-jFs7tY|f?^$TB8mIGCkmQ^t*EFfMXhj+_wpoxDuD#1mVg3H0=x`_p`e=D1ASTn;lrQ_1_q*fEFT}0PRE)i>T(oI%a~9qEi<855Vc*ArDB0Rn?dpU*i7wI%N2(LhCeh5vDGD5iKD|BP@V=;gUI9Ycxr>X2_A}lb>Yc#;XI&^t4tsu7O<%ifG{5n2&Tdq1%#P^K05({J|7T_R5ukBAPS1lvbq87=Cd0R48nwcSgHx+VK!3;1gbP<?NzU9BH*f^iV6yfs$i)+*uvJ$a$OPIjNQwA)~YN7HtmHV;X-hcNQgLB8J86)NJLB%dvS3=r;N37sgo+1m?W6@sYt+=z#PD>J&7Vw8em|;K&_t1dM*)T5t}%j8UY{?!6FO@n53N+EX4$4VX4>K^$%B_fj`KUN`Ebx68kw)I46_|eUBmK7vY@o!5HIvkWPnDPAGFe`QDrT-23r_0-e8ka!c9YJYi6Pz-~mL<&cP$I$vm$qM}%6(Xm2B(@;n?>Nt=VsHhO?1BeH%?ErVF8xe+)>4D>6CqfvDDI@d<^7S{vhM$0$n*XDszh-_;h#U8}CBs=8MCwh!(6Im)DOXc56&ha!@@ogVr9)SFY&Sgv9jf_tD4BqX=BC5BB4qc^U%zMAXE*blS49~UMgHgf{Or6;^5D!9X19BG?XJm)hQXsF*OH|K<K`$Ob$|FVlZlZ&yE8X^{4g$jZp`nKG4?iWr_1lPe`FpRQ#x5f$`MYN&rr5^d=6i9m$0I7ep3(#A3naEJgKDK>?}D(-d=Wi`d&L`x30=iEzSmt48;7;q*wg@CVf#$Hr0x{Ur9SvItwoCA0aynRU5)kVQ*Q)xMilDHC7gxn37@a$nG&xZ*X96F5=zMXTKO5x}@(78Dw{K#^%WG^C$bH|1ZYJY)Yr_y)FQ$PmdT`I&|!A<K)@U=Sum3^Y?)FBKzJSI@c&2&t^X1oO2<4G^(hd*pX`5jx~HeV}!52<%E!dTVMjl=j9MOzudYRJ88U|W>mGZ4P>Y}qib|}T-d(@q|N{Id3?qbIzOd;*#>Ag3{cSFzcJhEMx4}{wf|e_SXR&VLk!UJ^LPDS-v<Nq?y&MRC>^Zg&o(g_cc1hXe5Ma3U?@hRTV`$+r!%V8n@#AdDGGJe4Q)ooN5@kDZO7KiB8;<{e3~4>q;hss5txR)Yh8^(wN}P)&q6iYu(pD5d^E0=U`#}QEO|fW%eX%(!~C&>-I$5t*^F?uq_Q19jod6@Xkgq;e?IBI&nIn*WmL)uT?Yl-g2BNZ7$n~CJsTJx;G2;`h7u`xk_!V&$WYB*-DcT$JCm`$sSIWLbh>niGyaTAGw44{mmb;MB~9m)85<iml#QVyTxW|4l<=`n=4SM@tM)Of7sOI6X20k*^<6Rp#Djw~m2|$u-D5v6eRg=XqVchOR$?sTVI`>l9E<F@wOb7z$&L}ahlj>i4-Aae*aXu??Cn$|i^*mG=oaMC@;}n?t9WW4(BzFPqDUJXA%wb{{i?dxNy6SSCuG@WJvgx77+|M~1(h?gK(es7WBI%z43VX(XpYLV5yv)l4df!+w6Gy0?mj9!i~3+fF)HnWFsK3)@rU9QS?#m$<2Vxw3yY~=P6yewyBKFLgcQD%^E)g$8zvom&g1X9cGv7(vu{MpA{*0EG%g!J9B>Q}A?Rg+jSm=yW#He)^hM{mM6CB@W{?+BuSi5BdZ7)8*iH=%0_gRJ-5kH%n6(({cbc6I_pn$o0fVWZjg=ss9(l5KD$~Y_o1J)Svw17XmE<&JmvKsrp#3*D)nZdkGCQR{6iAcK)Tgn01djluUREPupT^#Ek!c*V?&7=FNpf8zrijE;GoH{Uu(?g#1;Ry*LYpd)K%$|6f{*3Eneb){qhvTYac-xLWy1AWQ5V&|S5#H3^#bU+D9V3bjJXP_(_M5|n@93UkB6}sE2^EIsAA6JJP|iG;{tUH3p{xWHD!rsiTJuk?CY-k-U38eo9{|48wXR?%26u^`?Jkxes&s9QLrc*qo#?fosJ2LE!Ez2jn$jHz^sX)bgQgxjm6Y7Qq_FyN;Q&dM#S1&=22-n46;`XG>ZMJpN)-ry_6MhYSPyWRk=E$v5UxEOcxji7z!v31<a|6+R3t@|K2?Nabw$$;@ebL69u93^xhP1(gvVmn#zGd<%smY#;hUP-H>(8yqYc-jfR#TyT7BWINGH(OGmXZmV-mn+0d|Hs*SEGP)L<&mPu?Ath>eP1E=Zlr|<3kRoooA`7vi2d&1ZLQI|39obK;WKJT8-Q_4wyuAI{Ob4zc@IyPKNoiav*%)wYjqd&heIK^K(l-<D1{179hEHZaDqpOzPBjq_EjPko_WEfvlkFy=VjI(3MhmlH19dsVhddy`ox<tPHpU|WHpK?yw(V0T&uV?#oo)I$mda}*JhAlrzQqq4?GUJNpS~FTI@ZsbrpURF?K7TSyCyhQSjI!aMr2m@vVSLTvn~?u$1kx-rjyt!cPPwr=s?un56iaT%DpP|EN}p&n6mCn&{PwnN=@6m(7ioKBhwslLd=YdOy$V9*e2+?gu3eUj#d^Yy)TfM2ohSXK{~lXPDcNJBj~&M8)TyNH-84fvWai26v5)lSGyMs>+dFpecQgz7tSJu<j~}O`PGbxhkIPvOG!=q@#h}?xYqA1h6$OMzl@@4rL-xTKO=u+GYFVnpb{CM;O;xq1G2ExnD((1|F}78FQTD9boD^#@7#JI!4a`N=*eaUZgUhfDwHvA_jFn<3vx<*SV!4}=lWNuD-PWk8b}SgGHC46cYBATVdcjn?GMlK0vXqE(lT7uj%dEtx>G5<5Z^5ckWvwb%45Mf$k9tw{Fv`=oOwCZ3S(w??O|3$_8;PVSw3_!MPn9UV%oE}Tj<w0C8Jf#ug^FdZ`mE(jCE6%pGeCta&#GM6SJ}$eJ}bm*u`IJ@>zlkuW$7Idl3sn_Fs2OkEG`perce~w&_*PeN`lF%ol9s#6{AwBMV$h$q6ZZ=giLutX8jWb#p|=Gn>v|`ApqDFs}G!2D`nywXf&{;s~*RG*7%D$_A~5Oz>cSM&Rs}Kj*iFrlRP^<*fsW)(zDS&EGYoiG#CLK1}4%}&I3jiJ?TY^MkqrQdX(><w|Tn9NvFe}Ufso5h+pLIj=LMeadR^GqC<4ML;vRp2qG4VY$T0F6D5lOdyhtsk%jOH8@j2BJnff1Ke8<&rINT$LU2SNOGM_J(IXA~IrbofOZwsxvElJEGEj$=Sec8o7G_N<a|)Qo<3q!m0C5<WiR!s31RNX82gZj1<ASMN0&F&+85?MvQUV!D8lc3Vzv00NrN0A|4Ey1X&cMJR*$00}=Zp^1VbX@kxkc=<iS}X<xJ6dAn5Du%0f~hwAv<j>m8Do142FRMADxe>(o`(lw~s}n$nM2jG{7nf3YBG6jkp012bhaR9FQ2dUAB?4Kv<aS#q$<LQa4CW<4~=!cj``JC=3_af5Rv#ySv6{d=QJ-PJwwlwEvuxV>9&4<^~_cqBsHcReY2#<=|FXPYaaE15#uWh1kSb2%DN4rB2nN0<E*K*3wd|tePfTDON?PK#<fGh<Z&_Mb8x|EXE#KE}uP9#S<17jsh5M*Fd7hR+{>UUwN)}YD(zlVRF*&P`(=oC4DUlrrW1lXUO^&#9X@QAnZD!df*H~`8)Obr_Q22QkKT#dP=(U_$X6j6XS}_3=id*Vg#v`hsJc7T(APps<~JT*1T_licz=)_M`Jrxu*JYRhFjdc*nomd)`lZI_fESCHo=^rZrVn3)EVthp5DMD#jWC0002fKmZ&b6bVEEc|aa#QM}j(G-66p3XX)-KrJ3oQ5^#rX%JC>fB?vV2nLe`0H5PaavY<E<1Yo5Pl`iGOic`p^4AW)9OtPz-Fw%z9d1n}*?hMgw{0}A0MF_v@GV^F*GGZrPy0G^#w4sD60Uk|r#3;r(?TlfLqhem1aJTxllUWGQKTp(ac`313$9P23jhDTI6cQE2oofz%43H&J+<dAG90UvSYLNRGS1e}C*2=`z-`!RVfJBgDcL69`UvF(4@ei58XuYi*YvX=9Fu|D=Vu>{EyD)8$JF_{C2)2NY1FpmzbTl`{X_@*oXF;WsoNwBtCdAA2+G>+FZh2!2!FJV9;7mx264Q0ajww2&M3O%6E<t+bnHmm)=mP4uitpNTXpn~l8Q%E4TeyDHqfwWdQegZhgKZM8vUr<;~umaC`w1-RW3fqHY^Ks0_OBgK{VsrlKk|7?s5Bio+|r!uMa=spg?Z&Az)S@QZZhvsy)>lPUJ)1*0#I?k(~3%tl|TFk*C)FNeMJnga2BCpJUwK=6YPm&NPv&9iENjR0R$K2}(C>r(&h{=O{4;u8wUR5>)S05@mU)YfJ$WONY$18EVOwQ=20sO5)O#x5wQiD15liep}Aa-XjW`+f>z!gg-)lw)DIu3?4*bI|C9Aak7$BG$8fS+21b=n=0j(41k1zFPZ2JFM7#{A!#O1agS#a=|TycQL2FA>m8r@9e&moW9$TC4no9Uqif^docq*Y()uC2?d$(Py<=yT!_O;Glt`?fe{QO*SyHT$*BpNgb3WuorJfm(N2@(<1?4`I`>rz|z;@WnN>VJ4_EFo!7(u}qfRw<`6jnj^vZ9OJegJT9g@5FxH&muligJ2^S;QU%AoIjz<(_}D-%{LJnNo97FN%D<#{mkWi(qFnnNpyZP<9d2^3s4GC~Xe{Wu75hlRuO1ZVd{kau{PP`}J^qKe>$A<UKt*I*Vl+X=gRWxiaJjKyiTIp)aZh|HQjjvW@HMqmkZ^3aFlxRN4br(qQz3)nAdmKsLI~n>=W$_palS*>h1=V4z6PK}4fa4BW?E!x^HIc=b)zMJh56EwQb+kJ5R2=t-eZB-#ag%p+WFsen}};8w_HutpY#6Q(yl)TeKiyfLY3%@`mK8WC_%)0axsMb5&oW-e4Yaj-0B?*NWNU336n=2)96IJj|mY!@jlLr_REI;x!52oF78p-gCYP85Ub-aE%NbA4a1w9DAw=t9ac!tju;VR1ZHKew2r0B=Y0c<SRzZ(aBL&?_t5-CBHWNAY9@3nX}n%KD$U!ZB5td#k0ti6ApeFy%Mk_M%rJYOH?&^+Z*QVFEt+4>>ip$YI-)v_V_&>gP$YepqkEHYx7y_|0<a<Qd})X_CjqReU?uzT(G9ltPxXw{5THrhckkKRKQ2RMitiLt3XDJ<-1-`t@=q7`^LZ7ioHow=qQs@ShnARbbrVLA{jr1bz4ZW9GcqJX_$Av>pi7;pi{%&gnq(@bYC#`3;-17+9y&=5d+i`&{uo;d9-}m@y_3pAr(uO=UwYaCs!|3i2_&kIotZOZC;17XhZ5MpY@Ij%JO$&O0q^L#+r3XmY^-M4*rh4A=(oJaxOaN(K7%a$Dis$e-`Bg`Ew%e~eUH8SW!g$xZLy2?8i&vIE6YO@&zC!MsEdZ`3x{!7bOC!-8lrCqGnA{A!)$k4%KeetdAe80-dTRrIQj*PABsMLmwTxDE}U9D>z#eB5Ij4<>`3?WKlfyNnK7yuKV4M@oB9Z{3Zgx%8hsCO~rtWyvlO9%Kzg?oSrM2E<_uI1+L*(g05u)VBa#1*~y~;QO~Sw6)`OaO-SuV(r6~1k%$@qrvJqqxhnN=Ru+eB7BhSWGH!tU;}-*bd%<{q=Oh*6#mWt-sUpRXPo3C9N38@NqenQEJzgM$-Tf0D=uVzmP9!Z)f~&HnH1Cx&Sbj-3J)ea1m%RFV}cSDU+KU@MRAWfyDT(sOTrNbgmzK4#g}RT05}H#(%!<+fI`}&l&Dx`?Zx0KbpN$0Pf28G!jqLLZa{=iKD^TqU6!xMe8FP$T@w^aJlgY{FTf~bOyldV4+bj6xlDiJX4xv0@II4u)BxgpkSw(^cDz`Lf?4njp%+kvMs$k#a&O_^g^HQH6%*?*wV~$mrc-;^S9^z&-X08Cnh|3!Ro+{x=u0Bv6^+B7v>>U~ZT!Ja`aC|$g*z8Z<SU?jJJEYXY7dbrAVB||4=zT32EE{h*8v9w%DxHkA>J{X^Xt*LeTw0D&vHu}olV72ezF2kZz=>rT_xu_FI-~;2TX3GB~CH{blD(1YOq*j<rf$aV<7|cXu!mPV=s`5eU9mPDx&oS$X6A<ule=S@F?TO@3Yr~>W5sj(-Tc{!#Q!sq8*MXt%Hnc%qa5dCaa)Y1bbs^Z=yKm>340o0%Yur$`EmF>Qffi(oT4Ic!uh`{#v)laDyd;c%oya9OGSqMqQAtp{jvvd1Z3!rjHNkxO^w>sZPV~7H~6ZnQqa_A_pg=sNX>4dm(!hKhE^fhu}!|)bg1?*N>?f+9u)w1&{TFujs+bEl}$-?%Q|Wh)b>OOp5o_vUAwf)tT&^*l6l+Cxj;cb+gw_QP<*mG0Z+FnBhxPqa2(Jg_6jV^k&mnIFTrT*nr4$_!6p>Wx*3aWtQS=<s`o!C4j3y?35FX60LCZ@e+qTtQ=5R<a)UD((R1Jl<G^!+18AeQ8nKW;IFw=#UJ5<6mH*XX~4ipK#<#SC%+Zzz%->WD>kbzrW?H8M%hICa4p8Fu2#8_>CMg_4IV;t=-&(Eeg!JNui}4!JV(z{f!hnnZa6(5PZ)Chh)f9e5y?Qh>)&BT>hRbM^)doG=`l~C<Ze1wKiMDykAMEV%QiRtJqH6I>S|fU2<9d}id1@a9IGqLmFu!L;Y4ENla{bT)-k9rilrht2x86cK<HA5pep)t(H!>3IZDV1$pggy3D$DfF0exO%bld8eotKA1s4u2G;P=!s9?B*%9B4)8M{#3-(N#aOEeRZ5Ol$xB6t!H)b5qp=)mR9Hp$U=wqYNJ*<5|%nMw_L&~%9d_uK*JV7<4xZsvn%TuD>04wAc$<GN*#CW7|FhuI?ZnWXSCf>!IS>pPz&H!CacPBP=I2UfvQ6^&x6Ug7Uv4Jh%DOWkIvZ46Fid-IRQfRiUMf;M$)V>h5~WmjZLOma)@sZ1O5Fjb=|1&g)1gQM~b@%PB(_0GDUTpjEi><WiaI<Ge2#I_Id(UR8gaGI)iQk$E#-LE#?)iSGq_buB_SD74ZbRz2(`yDuyQl1Md5bfFyx?lRbi)eJpUOyVyK?hA}0mhR6D6qHud#tR-%jGu9b@;C3vnQhf2lG-A9C%ap7H#*LI3aP7bAUuGYk|j~OlN&A?JMyzuSAGTpAH@iDjz~KQsQTqrIH;y1q<|>MQzv<-MJkgCc!s*Jcv;1w;g9=jFsy8R+A!Mej$IB&YETp3~kb|(NB+vRNWDBD?r`plc@-gi)M)r=5$!qw_ihSGEfEdnP&kwky_vIhj(=S0Y3@RoF{3Q{b)WzOaQ-TaHX8UP<KWnVK$jiWlIZPL{}o;3~!D!RG>jGj4txLHifJ{e6h{ecPYK*omhLNi*KP9?)^*Q?7i;a|Dlj}|L?@*svi!?cE@F=w!<N2N)qiM;Zuuhvy8W(E1+GQormK#&1Ii3^bKrFc96g+5q~*jjobxot#R{Pbf(<S3#9wXUir;cRoUo?r7u8jUZq^4VCNbWp+bsM3GG_YMa)D}gatz@kq>Z~tD=pl!%1}RtU{Mcoo(wzg<{x^M2dj`J5t3;pr$$-W6raF*QvNE!?}gfI1HUrTeHQ@K774qzD<KKKXKpJ4P4tvCIg6sLpN)dJ_e@XB7pSQXAv_7{q_3Z%W6>lc-ad33NM6AL)faT=|^{XGO^k!iR=R@kzFFg?VU~!oj+jT{>iklX<>Fh0skD{un}=F-S$R_6*DozW~-4RZ!bPp@xJTyy$so;IiY0d#TeiByUOE%qOdhs(Pe*hLt%)x_3tAfjx81_M+XSIL`+rATJ7tTr0*Garf$5b?qJzpCFWQ^WdPqu+CTrD2&pF$dg!F*voNK1*95xM`=s)EA&vV@qD8xYM_wo@tX<O6Yd|0<I_c^TGbor>)&c9{4XIP)LRioS@42`}lOi|mPaNcb$*nybn`Ytajkju0{!tc!0zp{UmMQg(M)gWuF~GbgGb>Q3@2lXYUiGcR?c8$YFU4DAm7LXQWx^*)fNhV)+F2V{UA$7^V(({0z*6!YEnC007<~M_Obu^sI1jj9K&hxGUm4i%h^TAg2(dzLCB63n|By795M5Fg<hemqB==1(ZJJJ1J6@u(E-gin#I?NI_e46cP3Fm@6?-m+&QWkiCOt7c+`LrhZB>5?ivyg*yr&T&!X6+tm;iE=0&Ue+NL57tJ;7RSqyYvz`PUU+Kz+!Zc@r;?N(dV%TJo~KNJD0swoc|e5|H*)c#*|nP*AiYu=SRy*_Hq=yC8Xi7v#-}F<p0%e90Cz^;$%AdVSbN1ubRgh`?-sRV47dRF3&C)H73q!JJV+^;pro0{=8!uR@}LwMIJYO_v>Fj+(X=n)7$9V?j%1wQC#QKmqD#knhp3GfEfhBaVflN+E@nuM$PPFgJ?MPeDXR9#W8Vk0p!RqXI#mE)9Uy%ablc=ZlKkrH`fbiwjKf7t%&~kQpJBmkK|ibTS0U4o%VwuUBEwA7#<c+Mub?%rg|c(mmd92z{d0-Zo1H6Bod3)k2pU1hr7TIOGCFemXAsO1*S&8KShQT;R3$-<Doe9QoVOiZbs_xUGQ}HmlQB9`baT<lUmQC|n9Oi-C}0<IAZ4UL`5aAz+$HQ#p9pv*~Mm`Cd-g`VhozTfaL$g2d-DE{|;aV~i97E)>|KG|iW4ld8&8r}wE^UuL|CmuSx<P}jQiI_O#p#p%N#{g!>=$#*cnDpZDZK#w<{L*zZCLI?~Mu3=>SwD2TC4lBFbJ1~2N*;MEXN>Iju>K~d;cj|jm_u4v$5&Os^{Gah65aE?Up0F_q06UWNx8EXWeo5Z^QCm!PMx#(-DkufarHDY4Cqqho*{3+gzS_Ot88)>)RJsIYN!4Dtya?q!Xs^g<1ssUyYKUR8>|qIc3UWXgX+Tpk+M<3YSZK{oTOd%H#E6r1a2`^te&VFnT;9yF7CmMQSFCI`+bkQn4egm&sVVL8Qo0FfRuWcZ?^$USCtILv<44>go7PD~5AF=za$6I?2W+t#SHH0*Qx3lYqeVzw!6XHw7AD(UlBY9lsG*yr%};nusHXPSHDUJYc5Kq&T45`mES~&M6{2=THV3{J?}%J2gU(7-MSwIKdXuC#pZP#6kr5fEv78{R+QEG@%^aqvhWnq;d6BenCDDMlcN#Ps?lIP_ES=&KiZ;}m^i`ucqOqJ5xs&o~DH<3eEK6nD#enr%GD?jfCW7!C#AMYGREr7*{~j>^bWiWS-%I89KTuhk5DFa>TPC4f^KIxLv5=nXWe(sO5xG*0<ccp^{UAOw*dbrf0C;|}>40vV07KMxJ~@WDu$md8i%(iBDjeggW<i2U=$qDA8;mtX>xOt|imv{9YixS`$bsp;mqP(@$3eTCw6aD#{;dVt_&ju%DT75V=^$>VrsPhaelx@A%6|`QsK@380M)rP*`rUVIJiclCR3B1Wl=HEprGy0bJQxg!_#}q;s@Y%1e_pf&mKwGMA99{28rB`1Q&IoBSg#Ue-v^?#D*6Gwguh_TC2srVzy*u3~mqSMwZg<F>ZSGsiUYX&FrROW6pWAzN@sWfuYcDk(TY&IIO3`DPW}kt}Aj9=}q~?SeDy0c=;cl^?TE#!29g^O;D&Ty1M;sacv1vvUHXaR4E{)M)ri#c6HFqM*|TdWq~oq)t^a8j5}d(l3k?!@cOH})C@}n=8^nM@}B)rAaTj%qYytr=SKgz7GXjN6nB6<Bz3`|(s}ql0JFthy2Mi!9g!xeoIuw%Ki6mPNlR^I><J4+$wC8$wMWT}rRPjVB#j8S{j;+}IUy^2&chsk`KEPxw6Cdz=%11e`gkrFXMS`G(x^O$=08tZcUrF%G@6CXw{;A<qMnSI`H-&~=9N~|zU@)FC?#AhdeueukmwsLW8Db7$VUkrljTrUvpJsV4MVKgl{A|yRwc7j`6DsWg<AU3fd=xp)!BnmUj*8fla*y7s)FNpZCy>m@Ye-(*(|e+<;V|yTdCVqC$TVPb*>D0N`xp={ld{JK;3EFdqjho%TEBToKmP>{+2R$Un90Hcf}GR`mI~|HKL}gFEJ+^zoA@>(XwwvC?(Q~1^!h3!KFjChQlbi?Yvk5y#(%+<l45$5T#4jdn#%fMRc-><LUX5-FIT|Rzojwz_Y1SI2TAib|Fn3bTElNYf?5(<6_xwF?$6=YEAp+5Ft)*bV@zHa`RH$^=TiOFugtV(u-6q{}IZJUm+hQB+>p6Kxzo-$*=Ak`Vw@i{<j!O7yx{{-O_#F(7E@wRds}MfSCd<O9oZywrm0{@;DD9KI=NH1cekc1~GkZ%0Tt!#{H3pgUcW!WeG+Kfm?f^R?W<9)6WYg@RC0xHP0J}o=AkV3sT#n9*4fDg7R3Z76)tyt>qHu<J*dd0Xer^uUhr;`jA=wZZc;1(C?CMdFcdD^@UkrJFU(_l%h>h^eCuCD#~19S1DeH-mkD$VMo6YIJOCypl6%Vl%|6m0spfHv-zE*EW8FwWNeqj%}&0Wxh*A#$u6`|C~5-xStT20Mq;kC7^pC9x@EB>@NMXeF1p5MD@Sd8U<p{gS&OD2PcDl9ECHQb9W~{3O4f{@H(_F~-<MZ~bg(ZY7F7)O7+<1d$o8NIYT*daEa4CuTPaNnBZIu4q@`)W?w?~O0?Se2I)HoR1a`auvS`x|udsr!F$jTC46{`)ZJP}Q`+_&yBe}3K#8~@v#23hB`2VfLH2;fld10EDF~~f_85oFZ)y%1!ZA}4AQ%!r45eaC?P3EeX8Pg|(p{K{nJ!(h@sToErZBRyzi8odFP_=Ke$Eyl4$l$Z|!mEaQ9MkW*^{}5uw$aD~YTl^BH@1$$5Y>ZP_MGhjaEU^Tj%WsCLXDC~U2w{NI)+y~nCA6R;9=w@Fz!9UQdBRPH4Nr>Zb9!)9NcgRg+|O1p-mPMEhQlv3G8Hx+QnMG@PtCmL?-$K+Ty-fjF|0L*v|UDkT>Ya(W@i}QQSlzZm}-i$i2u6VCH)qN@<&``Q{4?18p`vKD`;)XTf!0_|7;Tv0Q+P2h9=JSm_h>AIX_w0fZFj*~G#-O}&Lj+h8s_Y;T8srup-`#kbocXm%Us;+PCl7kQ1e7FzA{YH2v3RIB@L^t_uH76b59h1vtd_yI(4tIZM>$y<ZqrkSNM4K^HF(<7BIKj$ohh4L8I?l^t1>zw0`SM-+UKefdW<5SZI?8~~H(Tsz-2a;wEhwfd)2Ws0ex4dJjuXBx32yTr*JHPlkG`M`;`@H`G09`Sic`Pz5TtsG;5x|`2VQ6O)WEJV(80;~jM}pIo^}`Uw0vymni@$4FX(ai!#|cx~Tr4DgQaVM}Cq92(kGG83_o2E1+dGn}^sLGyw47Jl_J3f3@{p0~58hDz%L;DtMrWNzZvkABV|*_aK|YLY!L#a*VymMC{!vbf+hpldobv=)aW2zO8OnXs7mH0-$L)qvbmDUGc@8jP)5*E1*1VFRVY9F_d~%_3RJI)ZCauaJjP$EOT%AldqS%=%>UP4JaAgE4=1y?h2OysO_dVcZ)Nnzvm}dwJ2S}8HV}o|!%mNCKSe+$?qeS2PCQ(>7&IN|qeQ*XIam(7IKH317<&zA2+0Ri_E_X}-z0*=#UpVv&b%hs>-vNu<=D6ZqJ*!W`u<;$4`*Ojq1}ZQRVK7Oy{qMuC&gW_+c9woS``QAf*cN&>w-5oDCFnRjUft7tKq_6*Oo0p!y&nhNC5_hw4eI5TI!k0AE!Kv+d}6)NsDD&r3_u8^j?NXH3Juy5AuhY^9%ReO&iN{Px3Mg-as77-a=ft*^Kk>nu_8IV<QN~R@2cfIiTh*eO?@CFKNR>^G`d=|oP0j0fQ^?16h6avB&TpS^@s}Co}y3rR%+Le&GFS{Mp7h#n|wXEBhaoG5k0~4Vh_t8vJV-^nJbZ{vS!?AZb@y$r_8Nq<;AvpwZQzJPluI4sMjHrU_{6FXhkqUixK*=r<4?3LQN-F>CWFPGkR*hOt}_3R$4`2uhOs#^vz(Djx%)pM<B?h^fT5~IbbAD!OR~%G!cvYXs#s$B$C72xVeh8W_DunGFXH1-R@k}&%~QKWlzd&3sR!jbWb13uqGosw*w~wlGT@u>}n?&fbhuhhC0O+3VoHnMmV|_QYfqtW}!Y!VzS`~5}@+-pBocv#PxDE^CV(Gr`&Spax*iI+-lyz2#AfrXFs^}d@MlO7y>NK8stzjh@82Wc(105hqd0Vf%9aWr7BMo@OS9dq=8b}kBC%N<ShiK@%zH!EeP^)d5YWl%0iSd4_z9gDn$OcSJvdg;~#2@YE0K>{qJKAZ7oxGd4d@SobE|cv+{YE09ov&;e@*@Q2@KpqL!2d7Fl5sRg>|Wu-ud|Hw1GnASg+v(`q}=Gf4*;vEwgHX9jteOY^ahmz7^+_*h1VqE0`QsG9&!a%#yd$%9!7UW6}wItp*h39&TDrIJIFdMFzxoTLEE6GLB)FP0BSYf|vPfSS>wZUTvw{3)02;Q<}pE-W=MaXJ@0mSy1>`Vr}LoH^4)MTe={Zv??iWLYwEPCS}f6pu-Ve(7OZRSGa-%GqaX_RkvYofXGzTK~TaaeUx!u-{ePlj&$h{9VN;4b?OcUqDBl1;H;jFK?;aKxJ{CriZ{-vX&Bml)#kX9%LG{v^*dlk}v`-g`nhXJV1Wm2chG<IFkkSAPynh8ONJyfNvJFIqwuhbkuFJafIo@C6khu#+!(Iee%SSv4+4z8|+85#XwnRn8Uvs95ZrHtKx#OOI@a^90Ujim-KCzWs5#g&KN024oBb2S)cmk2GS+fe;~LNghb<akR^{ZfvS_h^6a*0#i6Bun+7_{$yB)Edw!^#9&6xqOjDK}cF6DtaDC@pBuu~J`ENw~5G2d*YD9-n;|ZQCI5S~1Guip19xlxplt~gJ!8`oI?jEu{N#9jBWw<9`M|ch!f^HAc9hhxFE}!mYpp`h?hzwv`p49;mP~bzf(o_Ck|I=!NuYq$4Emz6KhXsSXE71s_xClM6D%gMOc96UvfDwQO7i}tTeIl=8TOqav##l~&Dzdz?@8ppsLZ88aVvlhKA2=r_LtRpp*rPmhL4SW+kn<`-kes0ag7+yMYoZ7x8x#WhI?n{cWKF1w9fY01)Jp+X((tjk)J9l6)&};Sh%fG55>qfQ1+YNp<H}^L-P(#_*MTs6(X(iq{E606iMT=qaXUf&RYP+Ay-P&Tcx8;_qc`L5(wQo72cmJ%;p>1>&EOTegk@wj{0LiaocSv-VCJAY$o=7!5tqbT)60gI+xtc{OkM_!00XmLNHjsH(lNTqqZ?)W&2~1<;l15!`{03Ii)E3DPFKIUfy63FYp$<i%|1W`+sH!duoUa~kN1<Qx#pH!LgzuVi$K#s>JLUvP+rx=v7hj#qA1H!MYl`mN<{U{y@Bo466I!X1ssgzKp^_I4u^wO&f1pX8Fl9pp$DPCn+gVUEde~T>Rpvd*?r>p(^k+)v)C~4%9Dv}EP;({xb3?y4+6jg|L7|GQC2*4;dWCCSa}6Jf04<Vi6t!-1ANaiO7Q6D1m%Z~K3l%*lGJ2Nj4auS9PSS!olTl(3YTIMm8TgfdlnQ4vak%)KX>4M4zOQC6~PoxRUklhbFfN5%>wMcF5fv{l<oj70yPC(3>PWzn#}h(*NtySmk;h)31F=w0n-_uASb|NFEm4ulzVLO*oMesqFc31=`TFBxjZDnN=_b`jofc|*n*tz`AsiqXRWBwc(T=hTX?cyNv#<Nchi*2*i{uE89AgXK0L*~WOA~>SUw!?Fw9?K#$nkkHdT@>aqT*#ZvNKrL%9%k%la6Rc8UFe3C4PX&`ig3Zy3=C|AV{gD2%WKoXbMG>O590`deW%5=!A}kx^yC5pdjqTbY?Ihn3vX2J#CurC8TO+2RDBR(8qEJBz|5jtEp?YE`q<=sB5r0%MI?!t#fvx|ECvDLLpBG>9Q+weRJ+a?qbTxD?M!(48PJFeSPSz(O=e%K`V}FFs--4<!l%$OgIG8G6KXGhR?bcK%l=S0RY}KP>+XUIzqfe;>;9l+6-!)0~T`);aC@SQ%6%=oviNnUJ2r!O0hK=7vQ>wIqCMD;hS@@R_0^Z*Y21G<f<DEP)O+x&yB6s&5^`ZY^<X?ChGiN1V4dhkzmAraCx6BoivS5>tmT==nrQ(H!RDv0y!<RHY&(E%K#|g;VEYkj@7yWEE9IQUvw6(vS+kh@IUn@f?W0l~&{mo+aVcgLA{XY)Ts|7n(!sBaC6iZV@xL_x{s>3r=E5P_<?Tf2$(O=|Bo80-ky<DV1-haTY$#hPGEpFeXG`m0$Bju%-(c^P_@~<Nn^;4D<?U&$*DcmtLAybVw?>Yb`{fqg12ZAQ7k`fZBpyrUL^cSI8OZ2Ic@*MO;?VfnFpZGHja>Xrzqv{;CuiQd2~wz=4!h?8trs<FdC7FM0G{xrn&TYJ17~k=5(uwB%N7F}lgjRGrB*^}S~8A<<A*uQU%Bl=y6Wjil(b6sFhU7f<?lTovQEkf60*!r{*M47)Atav3o2ri7#LfmOC=*-d?8nP@Weamgk<EGi#9i|skkDgNqZqY;t!pvd0S*iQc;*Z&qwW`^@x(@CnCQ<k7DJZNjOEr2|~l))m;_}3lB4TZ8}QfkMF6QF>j-SNN;lQef+_c0P5Kigb2N87$XK$HLp5pdY32#c@Ol!3KL$K-YFP7g@Wc*#&o$C#?iXFB35SPSQt8X;cLIp_Og^VJe`gW8+Z`fE@x7)nb@3`kZqS6V3^^o0(ezSbd7hP||$&Uh*AnBESg0c~?D$PjJIdJ3-Xzjr(rEvi95Lc<TS<a6BLC;yR8o*qnc45=&lR@83fJzpqe<!ZyI#qN#Mk1Dpj!(GV?bLLEm(QrUaFTlK6%EGhoEJ~{U?i07@pt=$y^JW~}Pt9oD@tif%lS~@9z3cLEI6p9z&2l4z?#Brb`_VJv0{v$y?lH_I93QWALNA0a*Ss}LfEiO``oHB+y9zY4w$e5ZZ-q3R+Hx0}H$U2L@(7%)5I{5Od<;~7Ek!|wJdNfRfJOLT4wwW`VSsT(mbI-@T&j0!I!WtnQ2lx)C|8&O7Oc<H>@Ad@6KPEEGuVnjQhl7s#YWjqR6x58ugQy8<_0^UnFtdfzOMcKQZ|<?h;x$Fz``NRKFqvg1h@!^9;wf%Ep4JuCosij$EQ1@U}!?2rXUEXOwKC#)CK4!ciESc0=KGGRYW8Qc$zzS=j<nz&_2xzU&&z{x(}qkP#?sM*09<P5s2B-6oREglv<zdIf5xV8_o`>jy&Qiv%zS`Qp6yfu|WrQuL|>uGc7r#%~;g4G=-oy)8PeQj$<b>=B9^8${b4seAXe-p<T9>hg!T`LWV~16xNSZ#P2jTg8h|HZdRa?u+^pD&WFr%`Gq(rkT<eJ(?b{4N$yEc-@tnyg$U1`DbTr7HP*Ex2M(_BIeYUGLK=cGa5!hK*&8urly!jW$aAdS{z!b(G<r6hS#>dCT`R0P91nGO5kHUiLRouqoM|q?e~|=ic-$ZVF2lmk%;ug_H(Bf(yDvm2Y*+^&h?*7&{SWYGcv^Qm2nwS!S^03p?(*OWY5*nubry)SI`OvXm|EW>xOe`8qOi<BsYn^$R|<xvIDw05MXg^RN}NOrOXrVlB9tVJLlD1}Lx$L<MlMo6Vf&70lwz!f`t<SIVTRwR>V;Z)%oF5><)-K4U*+kr^T-0F5P0Qzx$>(zyf^1Q3c(B5h?N$OZ{}@xf=%1sYNZpk?aU5X&!Ay!lnx*&sdx>Zp5%l);e?9!1|&sLs)%Cj|HQ$I-OY5un=!&~MjuFGkKsaT0O}@ur=mCcg=+S3)E(9bM1{G`k4V2kf3vA(9PJV40;X}1D{$%o;FneJFWYP%f5HZ`fAz8Qn@JQ;6702yh34|TX(n^r;J^2_YPIZJP0s1sJ+DR%;0VAZKSpP18m5h<ogb2(rHy7a<+(m}IA@99{s~Pc+BBFtxhN}~a15D%YC3vvus|u$O*kI*zPeX*^mzEvllCF>qelU89_4{R(uJH$!!<z%nmm4h4S4j^nD`KOK^gyHEOGS^E@l@qwgAtx>y8<Y=4OMJ<`Vk5WTO!+g^?!(;8<PcnKy@nVbO@w#bM;2#-#xd6A2e*6Q-+V5|3qqc78Sp((T9DR3ZOavPxiZ>}p<p%r;MeSm%ss#%^oG!KEYHmqAZn_nL(*LEXJUanfiI>8dXj-v~cGd5zQ)wl-zcJz*)G_o6+$X=)wIG^mFFc}cDO%|M2aav4IzT4tC}Q+eDW8HrKYvXVMKU><3+_`YHbOD$k%9zPw@^OJ1j*v2wze*kjIIB?M-Hw3P^`vKoX?Ik@-I^wdbi!>JwDQ@IBDm|Zr%&%~naAv4XO?V4GYHHi*mEMg(#f`k<ffn99gh&sbTbg%NRfETy!i6z~HTmtyxMcK}A}H5<nxWBndrO{a>G+(4Ro;Dr(r_&{Okfs!vN*g2NVH#4iGz;+R2`^LSCmYA=1->Rha<5km^|Cvnn~ZwCMINbw2}oS|FBD2(IY601|d=yaKIPsfB{k8LH3U|dE*_lF;aqD@yj#UGL`mAI}s=@$<hMmO-~fe9M?xv`z_DOLKZ}81fKgZ+&@&Yf#=+T5NAh#+<|yAOSD;EYQ|bnV6h+^LtL4k9t<*o9{^<Z9r*ozphi#wgl;T<MdU8!o9Hp@MrLU<+#zpqUNNY7hLi`#6V1qQ5XlSJ=^#dTMPRiv(>JVq-M3+@T!>%8>kbt7%?jF$x`_?H#u(*-!wbF6xKrf>j!e~3tGZx@BCxh881y&ScPDaX<XKIPyq3sN@-<s`*(tcaQ|Yl<bho4Tr<>h{H8Kb1H3d5ShA<kxKWHSH?ZFMTTj;KvV9nsw$bCBju}p5FFH27pB)U|1O#!a#WN0Fg{jhe}L$gB%sdRSnP^Gq~2JoNt`P3YH`oe07x|Of-C=B78N99e|I$9RPX29gCm-uPDFBAh#ct%_GJ!9h8+7Hiq?=8wTPe$+5KR#}VeP947<`Fj;Mo|V(#plzL96i7#Zzf50BjEnizh7=%p5I(9>_mghoq|7z+6|A370@~y5rhx{L5s)7w`%YoiQ~ibrs2x>gT(A00vggHjl&B&7YT3!-w}|yYpD>RU9TYE+#EI!U?cN<w~20OdIaX>!Nha6OQp^U4dQ4I*UuvY_qo^gNKdwz2{c9ta8--S0{Lq_&muWL#D=|k5VQ{a#n{<sha(&v-m@oSIFaXcgLP$5r2g^cW<MZT1E6qh%Lk@OPnN8k+QD1>%l9m{LHR3|8~k+Hc~8C<bsWg6!P#mQdWH8?(blM07GJ(UqR>xOXsu_R4g+&R0DkjVFWc}gRqQ%yKlKR|%2(>+0!N{{Rcg`Qk7i!#bCn;1I?Fb5*P{2UXyn4@ggn?C+U31zdpWalS+)mvSPitVS1Fns_y7XBFIg!@e>Le@Z!OH`^;{$(7g*{Jwr2dw=Ilns1?;_2jaL$9`5I#f9(zo2(*7x2=!^pTrkB2S^__6l{~b)j8NfMvx7Gn_;5qNmD*3#=G7=m|@zCL(IZ|CyYatHkc@>Y2XX7hQa*?35PUfUZd5Uen)b40JIHlY{<#b%QSnToFpxx2~%Vi8=b5p_UwG-iFyCR%9<@EOI1Ri#Ld0MzXRKamRa{k<oGwD?sbcHBc)%UdlS){#{72Yv=JqE6&Bg%{N6>{KDu$K-tdC|T!L|g|@B&q{qCv}(H%cNd{i#aFw%;V8?DgYr-l>S$YB9MX7B~1G08ENuEh>Lz_TK=EDwCse6KvIQ|>r6^R`z%Hu$R>d2k%+Bkrz^uYKeJXj@p7`6B2EcP49MRDR^~xh(u@Mt1WbG_7B{j*YED};4Tti=EqBa9;ubYmyJwX;(rkR$Dtltr!TOgs3R&wB#=sr|tWlm5bsCE0t+kaWJii|js;`{uKYi^@=f$0w-F?3P(QhdSj^(7@996VoF<(2K<;ooaLnloT4A&3fHw7}I!wsu6jyjEriV^I~_lTypANq!nm|$B~Y%rR4Nyrfzdf~BF)D-hS`V$GA`VEp^Rfw2TXkHB5<Uz6%0aGtf>~lizi@Fvf+0{aycLg$@Y1X;sV8%GTVzcmP!ffzT5ma}G-Zxs;(glc#pI-*EKAOd@3ThZF)q7FQKTM6j3<_T~zMIG?P@{)+rpjV?mW}q?Rwqu=5)TUy%w20G;HbuX4TAQT{k@KZkjy%W47zZ{S1~vY6vuO&zj)XWz1}lNG)a0P^Dh&beIuzD(h>L0vQiHizXeXjW+@`t*+uAd>yck3{T9He>3Pia<R;%&0i&Om4f0qOR_&ucn!ldUT5<tUk{JLz2|h~C|Ld4#hxCH^69a8kdFGT*%eVK0B=yNW`*Ta(P1yo^yV;1Bq8CuCu(zL&;9&zlwes$^_)F3Xhm)F^D0`HG-R2!ncnEA)jcD0LiK&<Ust@Vy$36pNEvMe?oQf9iYVSNIorlP3xYekheJHwB;J{RlMycj@p>x!_(f=4vF`-J3G4)jRgdscV+6+j=s^Ak%0H!^Uc^lkmHO6rrJSYJne*H`)36Dk&N!qA$M?_Ht;uCnJ;)fs<fV428?_g9kS#fWHS>3=a?Yt@!b~I;Mt)bkLfJ(`_MW+&&U2$}u$8^;i&$!`F0UHl$@I5Lei0&qouqjGXOIMC4z1eBX@_K;05=Ne{;WLt`Ku)rBKG@VD1%0w2^td<R7r5CFwL{=VtNEIFMQn2bgYsP=$D^<m1Y<SZ<O)1ypGIa-&DBg@38)qX3ygqnL-nn92ranMx<MHa^kV_o-rERqWpiz6+IU_fN2Hn$P$|Si>e!{rvGS0#z^qdLm553-l|Q9ywE4T;=tb_|PTV7+hzF}9#Z6yIu&ldU$zK)K`FXTZTg{ni=O83yM*%{Wcz$l0{Ck=v{&MVh!jK(*!)|eqK14OhtuDkC1!4)a8^HiRqs;#|LV8iEI7_Y-WlPnCEex^=15(-T|B9o+kVQf>VzcbLlNpfMOABOdM5FZLtm?H_!K>OU<@9@-oTQK@M>O`0PJGQBltCYZ67mGyqQ|^sG`)peD9l410^6rhZur~Y4z3(Sz`l*U0mLps+T*;qkBHk&^^{G_y5@@VO*U2V86^u6-&6+xEwxIq#JowrJ@yBy6tuwm?M#}s+`)g4YrDQD5WGOW!0&z@nSRqW2H2u*2QUUs-;wPaMDnWc<$l@bZRcf~6tubsZ#=x_8!)P&r>TSej=_=AQK@N+s?BRwJDWqWMHaS8J=1WK%ek=D3>98VeiudCF+<S8aDL51qMRTX=SVnw3_#rp7GshV6+|owOxry)6=ae1x@Ps4_Q46!5If4gI;J)@_R^<*vnk3+sXS~flE4~YZyf#}^YElejJI3|5VVofWB&##C?_mL)9~I^SV>3Gac&8@#Bx9oaG*kD{<7lyaB<=q!zQ4nL0`={B2W8+y1;}yz<5^`Tyz~V;fvKcj(HJLRZ;T0i{?kw-iAL#jCiMjo(EW+Xaj(~=qAq7c+<1mB$>pPeR}TYjbX?%giEqN5(m+%+$Olw75CeN2RIntTOIvYkX(8WBj-({A4NHYWK{0H$%`SH{Q%h|q2iv-nG-h3Kf;z{yZqfNVWwcIAi6RVnMMNK%V|IuC-9ZO!guF4;(&VJW2&6$vNBb9Q@`~=TlS7}sWS!0WKOEKUa?W9b^wGg(<QQv!5|MJ6^v)6ZLXP@Ts($0`kUf&MQ3mFSAWN859t;TPAR}#?4BojshdReMakEEwHofr;K{kB??|vs%7+{7&U*@nzKQYCtDPFM*OhFhR(9$SVL+HGGZ9=iQL#b-c@$uHP~;-Wi0uuR6qtPS4Eu@b@ntI;aDz%(Dj+Pi;*#RneHlo$JgP4cU8_EWcIZ3^<6Pjk(a9Z|H;e0BBh(l_U5JX;$r<gX#;<)p^IHAU`EXQzK!?^)$*#ZKR4c%DD{Jhg8O#sCUddwm{_t3aI<}9-w&<EoWq8Eu1i>M-F~Qu+xaKB;wS;9aOmI{l)aF$(HLW5<+FI3Td|RqN8NKD;;-7lsAcU9=^#k9YvEKox^5t-<G2P39FJ~AWutVmi`pD{Jsr&>Nl*y2-m)wY1=mQ~Gi_#o{@XS0A)}Bnsz>FCUAfHtI$Dz2C>fb}HxbP-u+f@F%bV+cmJL)<@JB1$Pdp5)uQ7Cu<dT48R+GU+q>>TY_Mt6<NhYmX{>KEj+f5ffN;)vb0m;qNv=H-&;JS%o9M?nNab0XBK<%=9Ci^eHZI%;3rbM$yc6|b9AOj`+@Vc`B86mw<a{L;n2e#Lf1!#}^P*6;=mzF72lK70OWF2{MF@<G@4CBG}d>jQ-v2<QJglCn1n^Zbr0tX`}Cy6~+vrUTS+l$REowpOYQ;FBsHW$5VhAk?Ar9qZ#HM@93k<drfNi@q$SvZypKhNU$!OZg~SmfSwE(0^qtM2fxhXJ6A};Z*94If}*A>||Gm!5cM(m?^yCq&?O6i6$MQs4g>Et?6Av5iJL+{wYDC$VgC^UcqRo^BpnqqABu;L+mnO?+h#?v-**E+0Tx#FH`xiJ;YQ15iDrUNGHZV!cHCsNFN9^Yw#Uw;2~ZV&N3$Val-Hlnaj_L>X}LOPpwf9mpduH9O#m>stm)3S}S$(gIJ)41a6q@5>&kWxV%e%G?tygRask_zv5SzQP_&%i}dx|h-i4d?*}m)$y0pf5R?|`e$6wln=&4FB-3+VY6SvF3_GUO_CpJs|EB`_0t($)1G(VowVoDoCp;{-sUL44Pcihn#Bj`#S?FeqL3Qk4(QxE1GfCH2j<_Q0yi?3<K7dB&+5iF3)w&<1D$4Mni@$96NBBDX`TeFXHLeD`e{xBUrHC$xU=Nrj6m&t(ee=S=B08O#`)xI~2$Z|qc#v$s?*Lhk-l?23nxxmXCO|dNP9+ZHv&iIRPWZfV#?H>O<0+f)0c6EG)fmqzwdZwgl-@fDeQyZRAowr>W?pDaSh-jZTM^-05xxFxM-pxVC9Z~P-V7VH65@iw_mxmng#(Z$Psnt@l-@Kdf3J4lNL}IQ?RY?Whh`fGjkLT6iBd>n)v$KvLFaY^xm2|!*m_lgk$N2M*U|R!`4DVkO1xMkS=^h%JzZpx{osr>LHgE@>C=c<J#zHatfK89P*BHZ?LZ_;C%X((Z_MM=^l>+)j)zom9AMp&N)ZS|LG}cV8_*WuYOF_jJfdZ<Y*ncl;CU6ALhuMpF7{h~Rgryz_hqe+9X$wIInB`+j^y8LIuTDh0&yBI!zumrM%Ss+tTyYm4pKrg(ci{hxw{4_05QGqz`!o9-$Al#!)86F_qRK_CYQUpiAq$)4;r#)BbXnByZA<Lrx=D0ORt;{#p0k&kLAq=1N)Asz_}1*c}{zVv4ZBLB97AN(Aj_n9cMkmg<7XTJ&CdGP$rLs-dPgDdGH+$C0qmi+Kf})@j*So8_O!7c(m+AR){vS*%ZSFTHplu@eeTX+rssb5SFx3e}H+&LSg-R6ZQ9UC5{W$vTK0!hz{RVWvZO#`?K5mdZ^3mKqCs7*frkP({>)bk7%6L6Wr5J0`MLTo+_i_f&&K{@%kT35;a~;N)l?xcl$Mp<kiFLRot=8+knPc3TmMtJR3WGUFGv6lk+yvg!@WUH*M-R-#6Ysx#H#j4vs;P96^p^gDOwrDQt{02<iy)Q(j<U1yl)`qfFQV_JUh_l5iKf4aS=!^m@=bU8;x-jOdve>QOE{x1`{fj<{Y?{Ef9psG};hlpaZV5tY!fAy*2Ixww_0M!QY4a6@TSHIk4e)Fz05^}m`HbXFA3FZ~Q@s1D^JU(?^RfD*P`ASP8T%ev}i>nrQLv=`n7jaWY?;)3wvjqZD`YPxh%6JRK?UI=(s6NE~O>=oox*CV;Q(#GX+((7QPcvM9x7H`-3z337BFX<G}N(VoI^~5iZ-0lZPj7#3Bu6@jf^e=5rLy)$x7Fjht(F7P-hBIoPb0_X`Su21iW^6>@4AKTC7^Dcq6pbgAJ%DLZEj772D}ab>xLI<A0!h$pcT!qFH5}^2o76^qhgAOpuU!om9=2(1hHwpNW78#Nzcl(-Xj^#?Ar|R3U*fRX6M$I>3kgUtv&*8|i0p+5vqe4AsMd8GF)yR}SIF{dhBRZ7gW#O#$B8wVAxjOO{(gFB6GTSB=Le&L+Wi0{ow_c0(bO!f&1YZ=NIBXrrq_st@OsRlXCw~DIM$Xkm|P{DIr$T_%c@VG{#Nt+ohGI0U~i-GWX(Wq(^Q%rCD3Vg08?#FfFmLlOVo%?!-VRC{n=-~#+Ynj!OB9SRa!mm>P4*O9EQ_$UIq=`LC3(cu0aw<In##I;6ro=;c+Ufzm3TA4`dH?9{pnI<NcNmK$j<+2r8oQ3AojY7!zmB4Dt-l#J`mwXJiBW-hn)7-q)wnGyThuIv)K|rI;KbB7RjRwxdvpQZ?Ci)g@DPs5|5vkx~W>ManZw<ZSweU+WNk`c98YrOg!Llgok^6|r~ZD39AiIh@hbP_IeSwcEu519CqJ!aFIU;T#s$whptCb&*Zd4ymIZ&n8uo=Gr!5DD|B_N7C9@-(}|42kHccp;@a-bShoi;W@J{BX43A4@)?`AndC|nx&^B_WVO9b2VYXC<WXkp)%oZ-a~=G7&oQW1xYUx&_aN!e99WsL+fNXlAt5wONpu6-CzYsy1vY_eVzXfStVYX!eb7LCu_Wpu<owR*#Yg4iZeOqZvOn9uo2*Pq@cgJAL!NKS?kJuZj39~gA@0P#8=`egk#D=P#zd0iytPrX7;M0K<Dl8LronEG3dUE^^56;{AvIp8LcBV4S+Z&Gu(-{jl>y^`h`7B&H!wcq4_RL|MkUxwQ0?)h_{NS7Y?>Gv4TKqXpPsiEW$DA>DK_pO)R;HAtoDDv{4V}CKXNU;w~EouC=1BVSS5jtr@^OV!{Igh8n{5*VIcY%D7X>44}a!`Aoqx$4FgQDr`aK&$QG)4B!V@+TVYvvbAxeDcI?<!YxlZr(zeljFWz-k&;|p5;|iVIxNEGBL)U^iPPu4a80DKu>2&4^ycB&xWAZGr-<aWMC7TxBxS$shqQEecL~tasj?sT=yKB9TvN~zx6x7|E5tKspgOM>aA&gV0SR24F%UcARK+FK6T@(*YmH+I5eN@I4^P&FDjd&YI0m1m!q)c3AX2zp_`@?i0fntyOA;c+-KFW{z*)W*#%rsd<?l*@4)irs?NWtcZ!Ov)JjYG06$z(8bh;@zHJZq3*Nj4`!#Ul&;Ffr9`z~uvrzdAX^5vpZ)HN92RHVZll{|M0m9%{E$mYwor3g};oQhKuY3fl;BYOAbx!IP6oOK`0pMq91<%mYS@{P0gX`~91pD^-qFEXNbkQ(Vhl|`$SYZvG#J``_ucN#9834{2kP7wN0oD?n)SC)+`hb<#L&&?4$wPe!Hewfgc%;h%<68g*cU={*i;*>p+cJe#qYYB4IWRkEFxK~T`Su%8@F&Wi;Q&a7E!5F7gk(c7Y1em5qn+bOR?{;2Q-0I8PQkOg27FrF`u>$(o3RY^gB^JLaQ&pg);ZDzkiO_|Cp)i*k)cGIi=YX&vJI!F-w}aaexkBxk$ur4~y-jq&K9p?uxy>Nw^@VzGN@wnf9CkSP0vkfaPNrIX*pkSTQkI?Q?upTd4?Bt*wic$JkElV&r!Z3ta7!W9(GfnnCdeuey#x^fJGG09NS%;(xg2N5#IfFZ-2zQh_;alnyY#tW!t`@JQsZo$69K%Pi%$4+CDW}`oB15j4dX&20KSzZ0Mi)-Sk(8&cMo4%D;Prb6$xQU8LU~k3df}NDXU*AgjFNUH;G3Rg~T4c9FeK=ki>MVBf&9Zh(ngpJ9~bf?bwaiSLVzG#{%z?5H>&ydQ5Hhya#FdHO^(X^XSwICE))41+}6<6qr{#yYUVes41p8dUAH~-^JREXgw!~y<we3f1?Xt>pJJ>h$d{3fDf*fx<7%61RLuOX#ju>@s_hV@bI@j#T~KP?lz&#kN@wY^yOI5Fvcg!e3J~F>oR(0tlSx;5P3%v+uEt3$f>7hdSC*$KNt|On&j!|k|?|1e#BZ`c$EB`+32$~|7M7-c5dp_HH8&+q2i!x7lqb3#sk);O$O{E%y^=^X&+3yquF=uO1-K*oz+ab%zIWB%Xm|*<}M|g9;nB4=x<k*qd-an=u2(YV-B4o6vOiIh-g>D@wWgSbc{H?jx$)Cdo3ewlUx{i)fsL&Qqul~Xo3$-NX}y5K(uM--IGWW{Py$;9RpB-*oj$?*N#}kg`R5j?n4tuL-O(J;i2}P3Bn<^1s&}uxf4ad#F(&9^&^r!=hIYF$bhj{|7!dU^w)6El@q3I+05m>V;{%xPEpFwsD^2JO%b%V0rF1ovcokrQKgUO%rfug^zizKhl>pRTJ(>KcSNqp@XEm`a&OGsTZ~Y9ue`3k#ckh?L4+XRTtOy{Po%wbIH6AWL8EalZ1Lv0oPM!#U-^sQZ9_zW1ghalbo@Ez^^cUV1i(6<H)7|LSUII1?iBGukeZ*S=46;aqCm#lK6E;kj|UK~5gBfUHLp>;xX^FvzrSij&OiWG<BCOqIlCrtSJy?@Bi`ws_{~uvCgr~wdnR3nYfHU)`W+&C9#>6`+H<`08AEUfy&_hKH1FVu60QkZz8W0A!O>!w!Y~-bO;pg?eDa^#%!Re}(YC;H)}O9UUZ@cW1vTLj+=Bj7Zyw0;unH4+DfIlTd&%2QG~VWw5KKn|G|9E?dJvjmvj;&Q*SJ#fr)?Ul#S#;saYa^Y0=ZBj-&IFr6wL9Z16wfpGcJ<SjD2vGJR}O;JPsGh@Ew6}qu8)ZL=y8Cj{>Dgut-cACiu}ufouit-kb+-1AYjQ*}Y=E#vV&DMeL%56B(h|aKtFt-$;3V&kkB%Dhv&m41eqEw1bwWD~Y3{Hg)FEjW_<*kC2@LrXz7a7ca@(HWCg+7fZN*fUv&me>3g3Q;6;co<d{+0Au56y8&c81;Qzvo|vI!XTf|N7rMw>O-ghDjG}A4W90!zujyvI=eN0y<^v6!$y;<W!WquSL3y+VZ<%frs+*>b)cg&aSZDeEas+CRGP3mt;MEHB7GZML=FYePnF{2f+IAWMh8*(zXQ%yIvP)rBLWtqyQqs*Cz3DNwtJ}64$_RMzc5KZTjLqzJU>kXLmFx2~Nf<MO#1={Bj3g12`nhZg6icuSq`{HZAYWhfv96fz(@jelf}`w-q`T)yB86>N0NdTN_yq<nhZtTu<ouck82<zYMN1(Idf*Qjv@zIyHaAkj|3m3{W>*5!gkJg4&>)8U8RNrFCZ>40*wT@3xEZ4x{rFnUJ4PK?y9x@&_R^it8rTL2xzLbN1sF7WCE>Jh%iy2|)R4Jkig<M!I1kc8*>42GH9=0+bPYP&DginNi?nC~h`h2)2Y<paMfj*O3q%U#PAoMEE%h7<&!wOb4CxT2kBhFDuolB_TfnCh3?(74cu8|y%@*xX9;F@29Tu`7=fx2wyR1I+sAT030E-V7MzM|%I;s>`3~~S|gI>Toh1*s!VI`MRyD;Y`H#_Q2vs^xCuhEAmq<(_5sR^e^#2*?Y)D-_~fiQ#OJ%03<1JE&Iz19v<qcamQ6Z~Y1!3YQxe04OE{2dz)3`@y%WOBGd04Kwc`k9P{6aOJ8N%B7o`Cq`vW=VKQl2o_x=s`x5Dl5=7EQ33gR28{;rzl#JNIXO03jOPlPnT)p12NK<eXa|coo=z1qCz5Kv-Sc#<9mf4qHU^G(jv+NOjaf>uBV&wVM^{&Q6h?bC9bR2A<5S-k^z;}mII0Gc<)gP$ATRQ0X~KbI17C)4tEiV>x>H@IT>Y61x5ZSkRV%NnG{S*3|`Emg%xY7W0(qKlfA&>9izG|=~IKSq02|V&a~nO>DsFY7nBKSR0u?Y143_mFCV1n*fhhViBhWx>=<IqXku^-Eh0l-&r;PAYIl7{Lj@4EVJT~3upIPuqSw?uPH&?|%R(LhM*Ad$x7q(UC0}jg=>$4>PKpNyDL=`4&(d~T#kP}$lGFBxlAusZ*d>nj5KRU?d}_rHo7}Qi$z7axku(-TUQ{4r+C3z$#~}75`I&}&iw$JMvE*U6O`!S75h4-VPkbSuvMXmLhYin0<3k(B_eKY5aWSj`9b=H;8gt1QxEDTI?yjCnPz9=SWyxzn@J>kAu}$u%SgTiIQMa*HNn_=4c9%*5hL0%`!)4xNK&8Bs=Orp>CEJXp=QQEvW~uiJ`h-2u$>&A1@oQOL%IioZi4rGbWoZU4)hmEAJRc+JSeLhnad0HY`%oC770E+HxgxCG>yg(}<>ulh9lYHMQ^Kofy{iX_B<#}i2?y1#v>=x_wKl%QA}0QTL=ru3JEDgIS8hf~;*FK!=iloxx#G(jz)mw99DP+*WVQPyqCWtsi^)$R1)m=?_+^9Pj5b5JRuXTR!G+r9rVt(5e#qKB)L;aS{>Ay!>rHtwESC1W+q5=qRR-PgsVm85SKe%FnO@UPhpL7A!NOt{DygwNg;W`H56gT+KPy$Y^&9~ZI<AxMY)<UTS|p*vU8wlY+#D|fqmx1pnN1?Uo@508-hU337)c^>gCN5>f56`h_g@z9xsXp3b5{iaE1rw+_&;GuPmKRLG38PlyZKX>+87-qB?#afmTWCMy9Yv|d+^$`#!q>&HVjM!iDstvS@mC#fk|jmdW`m8B|f&G{4a_p|Czg8*<b5)&7CH)AW&wfzRODza&dgA6H{X_<WnA>0Nd(jRH!x&9`Xd!*(}3ZG3}a{@Tq~)cZ=FXq0QV_G<7*8tW81Ky3872(2dtlRy_PEpUZIG`G%skbSGayi`2z_8MD8!IJAYFE#d_((b=C~{VEJIJp1l<+x=jh?JBYiI$x<k-Y$k@#rY!anW@1xSo2b5fS(W5e_oA|2n^b2N<z{)@^M~PtX>H_LNz4(FJ2J=VEXn_>`9xJteFoIbhpw3-q)-vL`w&;JtuWAR`_)|*b~98OAsG~O~Uc}R-UUATr#;cE5qYah_$AQm$odIn5+ah;edI#k}RrBB@s&<4Kn{jW$1WOM6OM<AJv2W2-c~MCK!O>%iM>Qh{zOLEFe8Wqy-=lagK0p#O4EnRsr^)O$<FeheD-o6+|smvPw^4xL&Q%!hjeJY`e44b0$-mu&q4+RyG3j;$icONA633{g|Ol6Wa3HCQ&(Z<G$C2sF=vH#thsX_GufsQM>_f5y@aAp!A$R^poA&7u}u9caGR8tjkt~r&O#NEki-ZMU^50WTxaF4dBHRYZMvtp4$87sX($zXt_{byI-Kqf@lngZZX^Rso;GgOD*oKb+YfYXs7bfKPp}WEPq22rINfK=dmjhIiGgKF#LhP1atQ|*Y3WiXaf%m8ke6|L(lu#p=p%B+JTNf${MFY_F+Z{2q{8o*dZ$Xu3*r6Oe;yn3ew3)9EIh41miZDx%%`$U;<DjI8yN`+|5-cNI<1Ukl9|wB}|nwC5EHn#+o@piUaxJFMfqQVu%m%glRGaEm3;q8G?A7gmD@J!gV=IQseRh5{^CpP8K;Vq&x?yBcF!}A_V=Rbue3PymR%?7L%}+&=Q*cJ87gT`-m@q4T%euQr|4Lf``2z=VXDt4-i561falpXOmukhlc)53}hIvyM1<?YZ|*XfUt>w@k1@6zP89tsWj4rw{(n6Q^a{p0Ak@>I@D_lRbDXTs_8GNYW*rV1Cwcz4Qh})Pln5&23uWM9f*O|U|{+cmH>S`U+EZ!BO!b$1!h#nDNE9s6?4*!{A`=0s7pZ@K-8(|-LhEtr*X&O9ew*iQNM!aO^bx2#La1>__je1br(Nn)s04#WDqP7Dl^pxNb|)TkY}45-#<tUM_aC51S07fTL_dnj(;vb+gMQzH!n+%ckWlT`kZ7g=rkDKENaoDb)vQCT23`O8&5NU9g0ZNL|Wf65#V{`o!=Y$YqKWa+9K~92s6_Yig2$|8M{<iqpZa+RMkTJB3&0+D`>bm>MCj1HaWUq!Kzr}C_-`TtN%9l0?F=)<}natl9tf{8arC4aqO7?;pkX3T#>K&1LsPiX98esINWX^Q-VeGrrwpOEdn4)wA?^%0X0BM)q}HOA8ybAb~Om@1XWt27CJ)qW#{#c5g20oQv@=WOhgYdi@^nK?TJbsjK%c*S+?4>r6;6#_Z~gf6ctWgLCpiGRVB5&+u&Dn{QD8|C<~*}80dhTH1*mj&&J$D{B!1rO{ZVGJZbVLsWG+i3K)mjtt@3kh)h-{v=+?}UT`^Gz%QJfGcVw`jdtBkyU#MiWPq43BqW4cmk=2^f~p~@e6a*00Thow5r1es|Ica(^T|?fG;L+f$Lb#6h+V{e>G}1A{qm7p!o_S_tL6nJPBo-q_W;LUGyDS2VIq@0wjzKtxf-oLvYViWdO+HMtyYf%=Vc4KJ5KNwo$SR%+Ej8B)lVEljuHHhb#4z-FZ!2=QUXlvlLHE4e&}JCagV5rS;LGj|LbDWep(d4R^Zj(`V*FDh*=HhsR1~pO#PXzvxiO2nd;5gKgN}cJ$8}T5TbgTiPT}UunX6D>r`G5<dLaCUiFc<Aq^^iHrBh3NZ03S2=*Eb2g9UPK@gq)%Qm$a+?E*7xcKYn!G$iMxMO>t&gntCEwFRtC$k_d<4wN7!J^Yjqf&EDe5aB-Gogx|GTJm_%qQhxc^%W>a9E+jHo7HAvY@f|^oJ+&_leuDet+<uLhC~*1hC$(q{L$?=us^7dCBk#boPUyDEWRme$B!z<x<yRwGFLJYRluY0tM3_tXGiE-Rx-cCl@L_lh4=+Ip@b)o2krGQVhk|AyS|p<nP2}ikz+nDBdFVQDKw!=ae`-%sNk!9LuO-UBnybZZZj-InoLwWJPVpD-<=K(qm%ku68uZ`$eKUI!^`H__SUkvUTP7aU)t4<~#?M1@oOiXK0sojANcj7h&S|CwuRa5im>`mLMQu{Ek^Q&=o5B`)T^P6btV~9zwZ_p9+_mre~yk9SFEG@DV_;ZS&UlY5QvUY{ud9L0a*_oA~HU`)Lk&s07(eG;hXPGAMh>PkVxth^QtglS(Rt*L7uZs3%W#seo766L)xLilflsup=Z;jAbS9KlzR0>pNl$Zv)3N>ZDnKb2(WHC@n&}!1(zB9EAi*0U{MBL@9(4#jppODV)!ciD8iBQNXwTm)@Bu0~o#Z)?sBB){5PU$tWlFvQ2cEh3uF8Y~tU29IDqNPKELbmAC0`{x*3w&Ww@Jrv7Q)0duyRb|av&!ynNgAl)g2E#V7gX-R9jH$Egt4mv{@CqTzc5Tdz_6-dA|pkg4v43V7qEa)Ms8+mw@-(gk)5QBkF#Df$Ivo>%yL;l5GgrnGIix1}2xord3(!LtsK~{=c)E?Bu)4!eOuLo4NHHlIhxsv3r$A<Fk;|7x&eZ}Zibd$tOiX_sQT@&_{ANuw+Gedthw%~{~#r1_%6i4p63nwQubB57Wbk@f>OS#7I)BjZLoaQjb9BZNTfX#3^L?5tYv$$p_FH<1PoWjxNoGq6VwYe}0*l>ri4WoDMh%-E}&5WKO6*M*r+u+BFF(o+VdBp)baObLtA!Ie)yLwCBt3N?QMFt#qy3~gHgZB6T-sX2eh}KwlEfjZ0gFf^&yD5D6K*PcB3$d(O>W3@Ca}Xv{KSMZ}^G-MaAhdtOg%IK@MVFG6IePy4pU_ebiggwu8gbW=RExEqT+NW}F0_nJ+Mwgi3Og9KuX#PMR`0MVS#luo_T8Og%%&@HBS>@jh~7UYBt8jFXQkHj)o?NUSROT7B9zXTkUx)vyz4FOny~-m+S3DXMn%530#zsapq3&_IG15*iWR0i!J*azw}?H{=6HP#&peOL+)Vdi`l6u*GOtj-{@3|+e1E+G=(%9t)%Mk?3FLih_Fq84x@^J={AKn%)>hYU{G&%Dme2SL6id&rtNgfcmwx@VfY?S0EJGGjLq<{%Ed79K*z-Z9ld2>mcSZ~5dDfkU6FHJX5}Emjc1w`zRYwU<K2+|yI+U(R!Me#%%+Q)RFq1ZSQMT~>ND3Y>2Sn49!@`^k+pL_B^?49AuPjiu$-H9jTA3g?yUr!_#Rj&+e2@Rkd@NaH;LFPu9(L9Tf_F!5eh-Y~S*I&h7%#6gnHFO@otq#ZmUQ<sh(o-x2AlKX_vz=bY(?G9eh^;TiwydVkUHlVQA_7-fb73lrRmhU*f^chzP&PS-TVF<Nn<lL!-0-x3(vNR=AVavFk_8~=ZpS}oL!w%5xs63&<4R%`~>4R`TP^w!S+dmA?^)1bsJbr6%AvU3o}@?g~pQ9Ri4~FUb(n1&UD8z5m|-j6AUuPU{i#S6yZSTG?%<f=*I=X3Ll3tT6QbO?Nj}_{>>H=13`9k@G#YkAKPzOs4Ard0w2QHhH_7O%ZjOPBzS?A?0QSltSdfLO!TQrOSR<ptg3M<U=(&gB?28j;I*o%9ncZLKPn=1;Dt*1-Bgf>;de-PhtFb2IRI+nq~_blm>EWNIRfvn+_lKNI=IowhS=kF*cC;Qt4aaF(7|Hjx6Lhw%LR;dfB6cCRXN5W$u28tXG>Td&{-b?B`qM_+d$URu0#pAgW){Z&fi({?875Lu2`pC_V4K(dil@YUyYXhVJHPcJepK@uUq{ERF~r;wroj);M0j1OVwfHZNd-ugVM~?EdRL0*<n~1Bj`#DyB+6T);}*uXU@_x_0%2FbV^H-PYrvasFFgYNxE6%Hiq3!Z~LrN@bNXhI!@>8v199L+dJ3fCsCw2NLwA;Z5nm;odf(%BCiWUa)z~l#m(`KTP8OKy^Nvm<N~ymAmS!FFo$HDcY4^TLJqV--0x`dVU7240-_jkUUakx`5ohaZ>lPbc^X@^N08p)4uB(UK_N;n6m~!=xJ~4G+7Z8u0Chl9792=0AX8&0`Ocw7RUKbP9>FGUi+%{Lg^m6vXvCWE(Xr#w=h?MyOa_`!V1(9GI*C~FVfzuyR)%(q+2mK6e1aP;xDi6ccFQqmUs1AkV<lk#CpXKI(99}Dp|5gUA+pc-ztM1LY8`&LPPOWm18McY$iq?)>HT8htl<YBPPTk+M^zGmKgVK`Z-O!bP&95lS;(#Z4-Rc))d)jjG?z_{{8-X5DU!GB5+pEn7Fa!!PhMms`nd2<?CeG((B^|x!}3Y;7*gkH{H!Mk7YC%Rvc?AvRJUW=Ln*sz%tZ84WWvBl#eW`X9Iway91c;8=6?97)%{R^-p?3sKmN?|nGAf=wSLZLjP>J1gV$Q5p{tHkLnw+6A!R-*RyIo-jGRYjAtKrR0#AWxBv|jpbGk_a008q)5v>YQ!ni%H6<?e_X{(!(0%bQ@FqVncu~dY6%Sp^!=}k6Ah#t;((0y^qhkJ&f_@7~#B(*#s<DOUw!@0*FsJB>QILddL)pue?f!9hKF)F5a#slvnSU?5h<5nsF509>Q^I?n^WJYW?NfEn<9XS?=qCZ-AeZZ#zHCO=G)QqA{{}Q$UG4;GOxhJY~cj9YSwIB`7bTZ1pb=w1a+RiwyBg~a=!HHzq7$a${MF5gAR9b~eZe_?suW@D1nUP7^{k2f9H`I&GrFG`owS-zXsSP-)Jbi>EZaK(M5j!(AlHA|;M3&sugjLW-FygG<Tl`S`5SuvK*s_b}hpH~1e$vvhb5G?VI3a0`4`4-$SHj4V5i6YGMwx+>_h}Ii7Qi!O&S}a=Q#*=>6I!P}&G7u1o`Qy76pJeg9ASENYyfKp$rMTp&aQ1Gj;=EuMQmq3+8mZ^`OQ=5WdiB`TJxKk<3hP#&Dx-@EFKTrr&V0jh3!A(J~eJCbXY>wMpSkYRZq0N)SJV^?8zljJ46@+TE&R2>FYd>_Km0@T8f%o+tMSER}hXVf(0Gjw}yUWC}@a*V}mG&;x#oF*!=X5{hh4nA>GU#9wW&|Ur6%;JDTN1qsccBm35tNSB)(A$<|#WH%r=q0;A&R6q7khcH$mI4%F171n^cu1L=TdL~tS45kt4!@PQ(_2=xu0P18F3!yJ!f^8h#dU*n|Fs<Y`8b!>NA4!INd(s@G=Ns0-JsuML-G2u)3-j~Goq6j-nh_uQ8R+QW)*8f~B@3<8)9sL9mYI~fG>>nY3o8YDn>K<g4LEnyO1&BA6VCawB=mpq-Q#SOjt6oONV{JiVu+Z37zYk*hNyF*jbb~@1ZbnNkfA23Oo3(|xu2hIX@48tSc;fHB@*%`x(_<%`i~3Af>wGgFFZ#@%f-o6FJFv5;C>Cdi8~vVuuE^eDwfn9&?1Q|^+B$IkFF5eLj_t_+X;<dg(Ww@{8^dzeIS_d50vpL!u67j#XOtyN(9;u}5?9E!hk`PUNF6Z)%MRs}<^+Z>97549KFaL7SYl_`rIM5Xj2QvPR71C2q>R8<1W{1L)&^MDSlj)1(0AUb)!lWLL~r4jI|*5%W#?qhx0Rg%fPd!6NsYX}6n~9$p2)9-^8_g`#%<@q2j{<3X`$zN(4N=|W_o!T9O)kl#0`b8y%k^nrJ_W`Osw=*0es=1!Ss+lLwyKU^pC=!>q)kX2<j#84kKZXf);H5j9mXYMLAw?X5&zm|4?6q+<A=rg$rFFAMY`DXe3#s&}J%?B`$(FAY>+kU0->IIm88d=B=RG#Zn1Q{$H9nn~B=Ve&!s7XQvyOBxmFIYFNY&X)q%>RwFqW7#?AVGC#`XVcvSGKXOgN#4&@Yc>Zss(?St~JnqVe?|)vZcOMz-D>{_8k&$ya8@m}|k#@^_Y)v2ATbhuaT5{pDu{7JaDM9TDEZxPeexk>JLv5jykhrNFGqi5>_$sr2YOtT2TM6P3g60aGTkOJXZ^8;A3d>UuN>!Bbkg4#fGro-q;kz+;+a9-?|J$r%^G1eaiLZt*1P?r~mi_jfGL$h;zb4VAV_ya}4;Z<H$n0@#Vr8393T9>CK=nltK}D!Go)J3_4leIR#u^4eSmlceW+&PTjD(5$_AC@+v!l3@4zL@hYqF(bg&D>L$H!fL`z(Om2MOcdPlRKAZSC+L_kl-MmgO~V+)ps$BBeut=c`!OBMXY@j2xE92zoAq!nHn1#E?KqRj25Jd>eCk6=r+`(%O)N3@*Ql%Ug!oMG5!}9@{~fHNi()G+jw!?_#Y!M3)Q?f<V+EdPzN72hOflFhVJ|3{<e8+Muf0#`9BuG$j8&4E+S`=;vn#4@h6Ak2c^attNO~`jc>xF#2Hd8>W>Pi5a2}Siny+509*K32>fb;p#5d)LHbG>Nzp}=QoP7ePQQ#L_APcOq0R&%v`=Lr0I!Fu0)nNd)VcNG6qvBN-zXEX}ST`6l*K;*gM7?sCGg^R9&hP^c1Nomp5QBHadF)86lNhX$O+b`MmGsQX|msdRKyDhmG~Ta_rheBf2hr7DV+lV?pzRAiiNj4gz>RO8QRNw~aU7HTHY-`_o1<W3WYl|G4mgKq_My4)~J4sJwMEn(b;Iu|V$jmFePu!U%Xh(D7>q590~xj<l;{tk4<4%XEdoS$$AK2v1Jz9<ZC()gbC#h{PP44JQW3`zW>|u`PK&eq$ds0sfbj7p_R^k^e~5Mm(vmN2d)cjujIq;d%doZmnSAdWFcJ#isGuHL%sdI*e)PUPteYkYWFGMG%bn`HD~L;El63@5AvcLlh~xHTR8WA>|j03*$^VpnjLkXZ?)pa1^|Z#jcOfF_7}*lcDW2{mg=-@BuGcWY+@#&lUxbZ$dTW=>5*Ot|zvFIlto91^9m1V0~h=;&+SSUwOm5`I}DyVcgyYoo0_Pxb%jS{R+NhQqol|^Mpib1zuVmO#}k{&SN^YkpC+a7%kfx2(OoBFh;PXIHHLhbR^L5-hG%5&v{3~w3mUT7_bKf$ssSwEU~m1&k4B;GjStybvRS;u6eB+$GizUEedx`w@Q)%L!AKl1I|T)VGjA2*2*BHbaJg^O=gTfhkYjof<@;Lej>pW^i3T6=Y<S&#SZRIXW$=@R|*1&Y>v1x+TB+w7DeO*x;UWsXj=iW#o+E2`#keV$TiFE;j7)A4mAnR#e6|=xP3m0&c7C$4QtyF6QqN&QqX(~zG|MaJM#ugy;Nozkm`JsFz?v?z$yXlO$$aE{6nu67)v~<qnqYvbCC}>hEC=T{a0g-A2b`+fHi@9zZ<L0qv{Ry=Hc8l59ey8+1?<cJHqK9u%$3$eN^W(U$@VlmU&w?ZG5Sv8}fsW<K-C1R=Bta>*1~WYBzrH>0$!&I0ox*_H@FI+@5>+1vz2Y^^YR?RFAu{jQZrh#d7hC_D&G|-l8kNDf!t2WK!X~Q^eBOI{P$))xe|e3B?6p#;b%qFk#Z{XQ|(#2Ga1R31o$63~rZhoj9E?(vXXBd<rgR+!#6Xo?2A9(P^vJ=+@2Xm@xLCwHRk_Iyw2_JttDxpAwx1JVzFL2W{Kosy1$t$r8L91BGu6kqo|XGH2{Gt)o*e<DUP1$Oj<m!?ATJTrFz1_;~$v{1V6>n7h_Hfmi(F{Q(N4{~2Y^HJuskvv(0#YK*4Qt6u-#RngObp;MOvb<U3cB^8FbFfvomhBp-2@>4Tlu~cecNF=tINc)^9r7Bpt<0Nc?jJoRuIBfM!p_Yz*%Ck&hu3^EGr7{ilcqp3@ntP!fFx7^(jdZgsopP`%7*DO?vw!Q}8{S@CpBMuCpJ0KVJPni_Zs<IY%l<2J<n}MbcEbo76Ipe?O*$G){LRQ8JaiAi_7mhbc~JRQ^Ri7)q8oCiaF?g_L0(P~JG!YTK399Zzc1A$izxg)l2%5Jf#PZ9xpKd^VBXd>nt_s>jug^>wQ^^aMCBI*8sN-}v|mIxXwE#&p$X}oFC=Gq!mB8e5w&4GZ68@f!>%K_Opc{qfSrh{96t`E=7k&>yke&pEEV5w=i)x6RfxE{CIoqt2<OssqV79U?JTn-u&N$VLB180OB@Qc3`m@0yI%0wL<SA$tK45V$ZpsxFm@g6!R@>5ftAZqDpFEn+{e3XxSXY82}C4~NQ)aGBV;7NAJcKa#^P<kr-|5?4qFWftYO~1i)xJ<P6^$kJ(y#;gWFp+HQY}J2Xo;uq_%oEgl0p*OE?p(52jdhdKi^E$h!FGoadB)OU*M9!$bFl(h%_V-bJD7EO@nMcEq7kapZ+x*`5;%_J(ZuN;LDjdMs)DWky$G6oomu&ReOFURbxq`*x;QCD|~bET!4WE`bW#+YYox8j1F{Zamlo`u``U(AJ&k0iUKYvA1pmmfn;kK2BvLLTi&SgoDRo4v?XnlbDH5_+uC*{jX6rgN3ENk(1&5tihQyylgK_A%TkZgoK;49?mNp!hast&J`lCAUqf>f@+|>@weAe<lXVY8|MRLDH)13?-S{HFhQHpW!Mcf4<*ny@7k5flpPmYj!8LAk|4$#GKqOwNBK}d5wuwlnsr<SDJOa=;MOfz<)TPR<pCD(5%%|}oI(|Q2!W87_0Af)Ja#&Hd)kV~OuA``m@+x?T^8IPy3u0b=JDn!A^-O7ewO&z&w?IVIEUe4rTOSOVlY(Imb{E)`=dZAYFvmGRlwYN=AFj?6KL7@dK`-4izoF!P@$g^WSKdAI0rX;3iP50Ifl{H#pe(+?i#Q%W=^e^>AO3{KCV!%b_PRVAW~BzUW1AAhyE9a6IuQM#xOR_A&B{~{tn(&b9g##8EP*2H1}0(U2_S_TF=mOSUvdL<}KJxF^b-wQ#m7Eu16au9>c16YhWas$LE_~a_N6UGe^+LKj~^VtN)o;3?0NaQ^T!jqYniOh0F1u*R)^@Xe+FK)sxF0WCUr2h~BY>(uR9P${ALD=ebF?-6yAiA5M~$t1OhbD4ZRLWj9QZTVNnzdTX@G7YAb8G?{ugy$wPTu*fn8CVq++!b-DoQrQ-tc@_Z4uyDM?@Sg+p?~X3QtMP6_RyhRe*~0sIw?Up>XKLpVB>DMQXB{MQF%98U^ccCdfUNiSh+c{6umMbSpJdJyU_dp}J3Fe!T#{_Tiui8U<T-+<W??s!3yA*z<1`Qmsv&Bt9wAJ&0g8u!7(qZwoDRb<49K%%`lku=b94n381dga>YrGFC5%TMEj<8@OzRkUVn`Jt5qoroA*GZu$&`}Fo#YPsioHj%s>=a+0f7Nv0j^z2*R$7SXO_)4F3I?y@^>(QNXKjL+`jf&PnR%yv-9TG-tON+eTYY!%o7h7nK?T5B!4Wg{eMa1kv<sG@<=>9B&MrmDEY|;!ss#8)LX)mx5Jv05A;h;KGJ8Yv%csfHIF(LqdT&O%_x!bWYGitcoIE{qjmUk5|x_U<{Z=`&f;iH+mNYfG4vcBsNl&k)xUq}(jh|?NC<;I8W$>Xpa*q01BMI{v13aMOg~`b8Tv#N;0@mBd?MTFbUKYW;Hv>*V*#2^nJ#=TR#k?h${-&g9TXF+qXYWK(D4Cjh67<#(6-7t{YEfpBKi_mOYV_H7E~>1X>9F1nThLW`E7EDQ%Nm|qfgPyzIHD~X-@{~eA8ynS%zk;a-5^sP@d1KDSE6~dt?**1iV(8m@d8}<H=`wXo`S5m#q11#O-P`<9~>7fO4ele`FMd3TSHHxp18khyY<A<U>OCBUPSELqm(ezxXBf6{7|DDf-G86$y)?Chn3uo6<(LM;~eR)5?;~gUn)IS50_*4pFW5m?yI-o=o;5i&vJ^v>(zam2JHu6cYW5^`C{TKdiPjN&~7W%P6D>G;!OH=feI%Pf?|ykR*vpY9;%hiNryPxUle4tOi2GYj+Pu7EM?;prO0rV8jZ%bWGwYYPavBH8V@!{0lOPdU!;1!$Go@#PEEUw5WK8jJIfz%+$}w1?hJ7`h`l1>kZLW<^n{*02pxK!3E2~0svVsr=*aAKvku+mMY)oCwWcgFPLshMdD#M0w>)MskKoL3f3r(c|j;TK0KMre?)Wn{g0P$)*%(C<ngqZ@F5Zv?b1@Pn4rQY(h%5)u7+bfpUi(Wo&V12@aRx^u|P+&oy=|`5GuY?@tox_2o<l|ODU+@bD)Hyynmw-ZQhf|C?4e)N*+nF_9&0WyE9%BrSMXRnoQH=?Y%S-M_csEZf<UOhRyjq#{R;iTWzE(LtWrfHF4ijb0)f4n-mX5fWj$R@QML**`0)}6U_ykvlm%otX!gn8MK{9y0i0QkT}=*j#}?ci{p;XCz~r@WR97cy~r@KX2$KTIqNyu77mWDL`k}zL$+(!%$v=g7EJH!_wWFhqg2=HwS1MxQ56dxV2Km4b5M>_E}8iS)6BM`Y>*r4u4zS$(*SW5DCL8f3P+C?_Xp9uK{zd!b}1vz0x{WAu{ikwGBNNnCC2hGsX{4xUo($53bN>Notd1K%Cumngc#_e^9Sc<g5UyzX*u%3lOgEMhV=-!*Y~r#^R?3aW6-&~$lY;XrsMdYN7m$f>l{0qEnDK(-8<X07dt-ac3tmdkv2p;NF*SE+)nojJDa|7S+ipYdz(Ln(I50}+1!w|DW!!qmaHWXc8N+~9Gd5(=axpNOp_CmsGVWu;nFN*OcN*?0@b%t$fi@3TCKiOr9i=2L61q5zB`@1IN>9bwx>|239_-I(U?CPOf@t+ZAWhMpp@;k^vBKPWI%%igePOlz`>B<^1!hW5cz4D7ss$qC;ua>926NOER(u;W6@%|p)wfF7y}D<3dtb<#3qA*gFpcaM2Lt0;lKl?a;ZSDiHJxgGCx2(yw~Q_>_mh*NS$mAQYP3t@Dy#gAd?Y=k0=7vZxF!L5Ws3fH<k^$ZL;wK8CdXKgAQCu5T*TuqTjCc7#KROYY#<2Qtg#W;L-N)*?40eO*Ik5Bz#*77nsKpCso7jT*HXM$Y)<NYgLa{XVj8B(FPp^*ihcW<P6$L>PC{xlIF=KvgFbAd`5xnuSQaRn<A`d(<FQkWFbs`?5TY5=_R_#gKJjqmIusRZO0t+8MX74y>&cyJlB}T79H%!-Mr;fcr0he!r<C9w;aU43^oU4?AhJVO;(oPz7P5ZbGbBx>bfnF-nMCxPhz4!S?P+UA|ITQy>4xbl#iXOrSjm6**T_RGdFZsK*0yFRWJ!0P>BFFG`n>Y&y!cE<d^xq+Mpu=b1(oH943=VWD<Ee3$rv1{<NV9RSM4}#853HP+=h?0R)IBP#_>67(oCK0Jht(Rk$>p^FXK>t(lFeZh8>Sm2Kflp(5f!+d5dEoE9(-4x!F2;K_I;@Pck$gM5U16N6y89^P^WX3!HMc;x@rJ82}z+s{6!Pn)8X!3{Xg8>&Od>W*4;oUdLN6?q+0@2ajVye$b7+L)4=T|F2QHr(Yt5U`|JMV*l+AU;rC^BKqsVBPfVz|eY~0N#lKcJBq?MLlY5mQKQPN&oNzR|9g4)UezCJ1L%4xCX#r3#weHr}Kapgf-UU|7W_{`cL3;o2$8wr1+7mw%mzu(TS}O7h(`MM$#FUE}^z`t>8J8*zVW#*9$>Xg|*iUa^zEK-3f|USL1}ySSw`n*_gor;XgodHE${=_(u|K`nQ%p!pg6Jgk`o1h$2(%J9@BHL4&Ii#iHGtKEj0Nqz#2@9DWT38o3+A&##9qzm~9X(8HW;1>v23cYM*JGt3fZk}81Dr!F3d0M9jZkjp5sWYFm;ZdhUCO%4nR(H9V)%*>>uF7*p~IbdyD-`)oht1Eu*=DTP|)X`V$wbVmH_B#rFx!R!It8tl@xw(kKX`AB$t>lMb3#i(-ck;W~!GSdw`hV{mi1O1TJDh=@ua76CNY%2hA_-+0TRaA2Qwi;vJ#MhFP+G9U$0z{j7YQUIt#sLHn9~oPR<SXd0GkAqewV&8>L=-m)H9Wcb5NUZ^na8ZQtTS(S!m!~WD65ssR##pOxh?|C@JmG!%b!)A`YYzn^|P^dq}u82#2Yv7e=cG-U$#=k+Xnc8swLZ=r6R@TkPktRIClfn4QQAf>xa)=5hN{Q3W+x%pgqiN~2VH-LPS(I}v)=ADwk2#X!?0E|L>5NhKh1LaPpW$RL`28kfl@NBddL8+>8zKyN*q7f*PZ19S-P;lhDt0-t-NsuG>3L2)Ma7Tqa<VmVujui-byes_)Hu=I^bL^pdegu3n{o3H0fWXL-F>B)&R2;%ai>ciw<-#ec`@MwqGV#Z7Sq>zk4o`9oQ5VpWZ=!FcD@}1X%MC&z|V_+kJ?JWdAMPs$Bsx7{5!6r255vyU>W+iTR4$*d&rXcgj^Mh|Wiw|h{qrVN#aA7%(>ESuE$qQFlJL1_Z#{*Ef+O!Pg21P%Qt{@mr7*4Re@^!9%4%Dq~nj|4kzglq7UjaVG^Vg3A=?bhwkX^Z+hih_zRSAHiafc~LLG9MWTeYNDQL{(v2d}^#4?|5It_00QF$s3dqz#e17<g(QlVs9n;a@nz!0!ZozfUhm>&oh^fomG?Zv?Z1V0S~WBaf)ubH}@>Q||y~se=+wIl%&b^YSiXC87m|55^+r0Hqhf%TQJj^;yE5)j>)F*Q3>z=h+-jcaM%*N3>KG^w_wHP&!|2d%ljvBx)y_fUd4;>Ns>`;(J>zCSXOiczaJO{-cq#1qpIWLAcaZ1o$TTQpG~o&AJPFBTh_kC^boZ51_s6^;6$10|#l#_K_B8@>5Xc*Lxx9tS(qab-Y<W+RJOILpQF94-g($FKkW-P(xaEh{Yq20jOmqvR6{x8<*0U27qqDA)b{?Yr5XTv@h|&xM@xAeomgN0F^i*s@+Rdl?|b6q1n7mX(LCBbx7)mL(nO$#4L2!M!>y{+qi3bD(&I-zB0+#8kr`bA%}+iKhZPH7q!iOdA&)ce?}AZr}`EEQ2eso6h*s9ND`gfBt3(|>Zh=cy%9%XE-gCXT?>pF!G_u_KBViIsi*xllpO9>HEV>j^IST_L77)_RgWOkK~icXiw9}Ou));PM*R;pzW}}g)j>}elfx{l6HD_slpr)KFofT2ZCBJEfg~vzX*gh^zQBBN_5<Xu8IiT8@o&ifdZAYd>Y?pqb4P1t0&gzJkPQx_VHEWwQyKgilx?pI$JVlw$|&hFOUSS2rbr@lWK#pyPX+nRos0uv^X+6~Nk@ZDgwQ&TDKQ%XS8m4qE=Z+uz6qTJ5NKbxd#d7&&5@VWP)%OKGjP2x)%hr~FHgsfL~e*E($gTzRZQvBslc59y2I`F+V$mJ!a@WKvr0%`?P+oOf0^p<3cvxP+FJ{!IOAc4C}>v!Gnvdb=({{nC>{;RQ<ZWa=-&)YP*$BCOv~r<j=vU8D^kmi-nptK^^X7b&vfoH8X~2R3kSlCvP@B!F;@rkbfTqY?8lbX$P5EcTVkF7f5~oi)XD&yKQ&3YB(kF^{hPUCKs}I9;klH%v@swexuP0(RhwQJ3jvfnw#f=g&`D$a;3N31;(LJYjhk}1$K6^bsbP@}p|s}&&EH(LX=EYt1Ti46Ai1<rs~z&uK7qM18-ic!uQzF-#P(qbh7!c;`c}%QO``;*1ZtXUlID*S5wXUGE5DwhPNPP735Fh${u9?}M51!cJJq8B$p12Ox-+2+UC2>)vBIRZ+bUtyVlPi$`d{$cnktY5*wh|<4{&rLkg7PEiXDb{fC93-j`b2cpu<CN{t+oyr#v}6<_1@ILN;e6vQvt_lgYMWG~5)r1v6~HfG$`P6PjFIfQ4Hz-^<Xn)?Y4^%gbf!H@}lA6us63Q%!>k-Qj2!ZRgI9k8`D~)L=@+rOM6ik~Nmd2&=(+W(BF*R)1%Jgt;NW&hvS^!%ndA-Wr4ohQ1L&&x;3lW{x0eGl5YHi&niRt;HUv+=4I;Q3;LCEn1}2Mn7pWGvVNSrLJv-qM=nF!4;ex|CAquq*OALNCtOTR2uYEH5AK^7bii51LxA6=|aUkSC~|C`#e4UGqH=JoJU;us%Hn_a>Q?SLVoT_6}i+w47P%ZLpNLnvdWEPZVKH<>QPMfKJe#Qgh!;E4%?4D#gtX6j~6eT))-xYmEB$tQq>}1DhZV9jF#5FL4ypL{G#0DsX-O!ZW?e&0DJHPDN+@jr$CyKX4a7qba<NC$Zi`3Qs^fdkzaa?_dIu1a0De$7N;gS?hE6IC6ZjG1bUgfdY`C-47?J#jRCef!MDotC_!x=oJ7MowqHC~U@AaGe<f3+xqG^{4N_rX1UDP?<5W86(wKjhMbRADQ}}QC*NO-|$BP4K^1mG^sU$y#oZA>@EYMex)DW@jwxH2eq8*kxpcvfI+5M>x6kIA_XB8VU96s&h1;QE_Tq|wJW^V*ie#d?W{);EOJG56_={&8Vh8C0Js6)R(Bp{e}3YnY)v5M*tUL6jn^Aa{e!APl9#n0`37G`oWxy&gla$iicptyeeLQJ@pV)t3<nf0R0)PwG*^v@Kc$xW*z6IshCf3&`Ttr6ktP$bvC8G{5H=*`X^8Xu!u`7pnPO_Oqi^n@)YU?-($&f}4l6Nr_Nh#NuJ_I|!kwn5^d10Cu!%w)zWc%vQP=yC)J0k_E8H<85z)5J2RJF~9h6k8^U;6jT~v!+l1v_e9|Y&nx1Ny7w-uzdCa2KH=1z!_S>a#iS*98$yi(5)?GB7z^dD1fkwS)9s=J1*5zt|wJ*C*wb$xe!$vw$PCsy-^S_@L`%!0`1nZWTzrkWCArK1c}hLX5thKf`1-82(Et#fTC@i;n5PlM1pnx{8a+(p@fs^?gl3auGDh-y1DG(Y6jZC!c*_sfm)|P!sUXPnq@Lj@P^o}5B9#Qox(15P{h<?JYejtwGb7JantAHk(ZJ1)6E@yyo%I9EDazG(KhZsF&5j?lLiE`#wA=_aG?gTjx$L%*Q{S=(kD64Ac!#)rim@ql8&=pLP&Hcz%SCtVw6Ot!E0UbUjre?HFHAzUX%UP;N3^Xn5G6?V_w;Sm&d984U#&7$d+Jm_w*a?1}aaVYQaG7!-h+QAWSZMWVTxjPgrvv)DyC#$LMVDGV->z!22_F71bqjOcIsP4=Zz3YJhRkaS>6M^({!U$T_Yl3cFwk*#|7F8#Y3qqE~7-?zPtwPLVQeOw3l4tpudV(YMJjLR;#1oiqDp4&xpd>UaUV^9#y3rYE@*QRwP&BtBx3lr(`Ch&v|ps`G`>=T}C!bPKa4awJvhj(!T~(axGI(Nxp1xy|6w619*{BadrLxn6hV(%1xAJZt8mL6p-#PMO2^B4GkMC#JrQJc+*j>bs4tQF31PGnDVnYP;zrMkO2dF9cBg7?w38p(5yYcO=!iw?AdVp-6YxC;E0Vj*b}U=Sn@<fEIu;;KT*h&b2Wq^vnSQLM){6U80lhjxnx59Fs%IEa+_1dD<x{iFORu!reme6~_AbJphsX<jnZ}^dEt*DDWXmlI`SZer>TBn{!9KD9{hbetWCh29CASvKCZ+fpt|Mj-ScsU(m00lICN~)r{N+?PqZnX3|u863$NwF+~<q29u5O;2i<^gxLD!vf(*>>Nlw3pH@IX!8tjO86a(^hMF5*oh8l<Z5}v-4>W_Zm`?UIA8|Uyo)s#!5>=>(S#FqV@LSsmn4uQ<R;O?P6%-I7X17aL8+C^gl0)Z|4I%|)`CAqz*8QSysdYNM$Ast7%C8)cy{Qfgtli|LNXW@aTBb3I^KiCz^U~|1hK$5$&n3q$8E5mVUUrnwA*Q(oUD1k^-QicYcTlR;)R06>k!sa~t=i^FP)xAeE)r#zFs_DFvX;u=0>o%9MNz{5NF(4ry9}q=D=fixMa2m8FYuy!i0Mbr*aNtU#_iWZj`Kx83j;^H?zY6*x^b95RGl-|IF3g8;1C8q-znJ4BlUKadU|{X2jvZKTCv6*`XL-sCLfVlJ7Fnq%KGw4nZDeLVdxe_0zWwaFsKz%v@zomvOk^z^BuGE@psL!Okj|*W1U>c6Y$1o0`yUXjwbb=GNV;!PzzT=_@~lz!|cdS?G+pqOy$;VRC}Us*t45NJifrAj+T~}k%A@R3oP$huK5^F>!Dc!^;=O^u2#5Lpe6@R$~nPHEq>_+ki!_)s_*=2!(^D8V{}vm$ltVf<aONCf@)v^3?Iqx>{{gKK*0_%DSH&<d@=%Eq6*nwZwKMq0`arxu#&tsI6$w7f;Nj~eA@O~GnnilQ6Zxcgp_Mz&J;y*$WFfzT1#-GwW3F~IU)c3zBLr`bT$^TH2H6e_wF@7nRK#^+5}3mp`Z$I93B{i>+=XIAo?@rpUi9OFb?D-{<q)->u-NDCY9b%2c%}6SSah(AlHa_mtCXkb@eW)7y6zTaxfkTOJ20c{C1V%!@fA}Fv`!yYEkyZB;8J>?)^=oYMl3x4147<sG3Dz(eDa(2tb^`GFR4=G8sTZ1F~~d8Q2~;W=ob;ETWM~g!Jk*V~7(?Tk>n0l1X&^u23&h+FplmT2N!+UTAK>`P35-$+lK;@udY@ywg`XxAl~3-ygvfG`weP9gj5bx}_o3(E9Q_XR8Mb$5UkDp=qkqy@I!ncV{i89C2~qp-xot%W(~m#^xAzPlcOoLY*fC(4Bo&m!fd0o7ZmsA|v+~^9~TJwTsC4{(v%ju4w7EhW8gR4IH59b%8I50TOTjK0mF@ILq5UkvGR3RiYa~k7<6Id<+-XNyMgr1uQAl-d;hc#3~_eL|FcdRYUFP?4iFVuuV^yTmz#a1@A<~GpLBmeSME?F+hdXYw(0@xvv3*6L8vdwU!33R!!B9Tj>Qm)C~hd)@3YvC(8yMg1qXYB<C4e?|;ge68??jjmH5g;?tluJaqCUPKf05K57I1xCIj8Y60v&Cn$NRs9pf%H5oDbC&%LuC&8$@H7SW_Y<YaSYzU)%&jJtamw3J>C^$zAqVvY==?rj3tTcsr`tIfr8=D-!Rc)Clrehw>RH#8`YE@F%A8r>759<?FK8w`I<XipHws(dM#~2Y3`~)eL_!y*cKBCie$1x=^0?@m~z=3Vvnj2^Or4RdnwhH#JnV%63A<9Pr@bcsca%KNwpj}Yz-TI+u9#pE&9Jz1Dlc5exY2>T{=0EMKKWevo6zzoI6QpHDbla4Ino%7MLiw+mVbpDBb%X{p?<MOl36x}=J;mZBGHK_1Atws{l%EnxNKiYn$yM51DMKyJ6Zm|pGzle?b7j9*=`+?jlM)w?IYN~<_n=Jifc1|Hr&r9qC$dAGGUq%SUxJQ~8*h9=;Pt~9XL)fwLwbiorZ8idN@y0UJ!0lijveA0_K&h<_xS@<X&X;`IG~9(?d!ZszUt(#Q`~fAi~8Gye>FbNs7)RmWMhW2d)#YlsFn7%#~sTo$rrwg`?J*PON99k{?yXf_{Vf>)%yI(06JY6r$QDk;-f_00n0NVVlxX^xOmegMnOudqElGfycXyb;5#fizE&_&PY=5ZycNO(%RniL1X)5p&72#+kEFQrjyB=#4H<AZs>jr7e_aV@0?xQpY&-{3nLM<mJj^H+NBpC=gGcoUJ1|b*i~)<Gh<bh|tU+o>k)vLG>zv3TWCvppH>QFXs2xY?(4JgTc53zO>b;8<JSsQ_Ix6ytI4j58lz9=!G~2^r-n@Y!Sk)O4TGY=OL&2t<qr}6offgtC2Imr$tI#6+#RG+m1)>O*8N|4<lD3c&f@S*EQN4RZ!ifCKl{^^5j9#%SPQFV{?z2oK8;na5e&QnO12TzG2M0Px7$Nu+utmyH3#>e8g)LQ>HdQD@%XVrAKjTpE-uRZek=Ja$ebM?wIe^g#izo3UA_3qkPb@$77jVz$li%i1F9k;y0<J2CicYq$J68cZcB%3{h}~y0noapLxnu56147G<{9ePWx*}i3{Xz7(JZZw{cy8(gA23JjXeYEOpb^lrSAZT^E66F!b{ixaFjsV*S4sB8zk49}{t9{1VxR@~svTf0rotY{u}j+;BvVgnKI#Y;?dGiaZ_!^*Ls!x4=F6+0+z=;tZ2v+hS0k~rJQR}r@PGSIx;oz@6W^+>@q$_6xsf{KW^Tpa4-k~hi=hb_DhLD(MMoh+9ITkdf_U?SnW1j8hE<w>Y}ITK4G%GhW1hZPM?z$_QkAVeWvR$AC!{4<$Yrr1h9oNI9!&|Hm%cs8+9f%4Syy_92~V(#ZQ-PN9;i8@V|rFb1yP)+AIpN8a$beyDhLI|?6u9E<P+{3@X!q-rk)`g*$ydP2V@HoVfs}H6F5EvmJ_F`vH%D*moW9d_(qgQCbQ2m#N2d10S%9L1HXNjq)0<Q`(80M(fKo~^QS510;iOex?|a2q)Vxz>fS6S$xv-x;3)_d_iAt)JkUitmt~sI<;}YvgQpv^=8)ZYjzO)Bq>yXzS0$GffDS;H%b2gC%F9IiR_UfOsN53dDQ2Kiry8paSz{6^P^8XPmuzV&y9=UoCwr)xcKuSDan5W>F#J<ciog|z@1bV&zU%C8e*A+4v}ZgiSOko_`l6%35$IbM!jnCU+l)D#SPZX6VLpNKr#ytW8|S*$<79}{%+Yuh#ytq<u@X&)s$fSa*~=#pRS>q&sD@*KKm&BJW+`m9Ljd~bN>dMUmxV8(MoLcqql6KR))<Ke`ZNs2>UyNQd4<IjCQHc&M!<Us%$cE7+V|PNLt<Vy-f-zuE#gGIa~AtMr~rd+#_MJ=Tf$NM9|_+iHU31Ce?Za)un)SZTq1Ne|NjT!<OGQkcr+ct;P3oW>wLFk<s622&a*~?k&$G=FTByD&_F?NwV(D$oHABaD9A|o=E}I@z*=3%(te*&WI7^_80?#%x_u|zui)_8Itz?fB1$ihY{6%j0Kqu>F16|xeV$(3#zrKnF8-Eu5Qe}W|C~bxb=7Nb!JeYq{46AXCGX!jjf;Lc5AFnxp$3#Lr8BuAD+1|WGQB|sKOsWte&ebU7M;73$fpk1`R~-v>T9T4+po*SBctCBBu(9>i)H<u>HwgenoXeDAa-!HZ%x;TYer0oDnyzS8ar|L5z`yNl?)wDkgjKz2zXYSlR-GaoBx^fm{7MPFH7*c3gmGYJfwy&{2pS6Pfnjh)jBx4(OV7^E5DCoDSAH{huH2M+U?RsKcs8#XrT}!R6lVK2zG@QtAW#ki6+tZ#USq`4)G7A8)XZpVC8#2|Ek)sJp{+u%Wd8Ab~mf<KdOZ>^h>~YC)IPjVR452%#g#jcbU%0z;3~U(K~ND`KCGS>PW|i;mCAY)w+$&xc&-_Yg%ZnoC*W}wEJlsb<an%)-f-VU_iDDS!2NXQ?G<{pNMtHJPx2!8_`^7<PQ!NX@iFz>fe(eXZa1*mf<G(MpGvPk2nyKnl%lI@g8@A$s}<|EFWg|#QA-YqdE<FlsrLVkl{2;pQz2#>!hGCN+>0S^Qi38B(Wg9>+!0U#1B*^ML{rNS7WQK<!DyG1?x=MAq)zFn+7^!Oml>o{4}j$5>&f8DwGl_Yx>pypp7{5l#GZr82!2zGz;61_5@{}I-yBgP`Z=kPIBtZ#i{7}J$8!-9a$EnuN-U91&<(VcHWoFOPi-V4@W7AoT|x`IcKOopZbOJG025PeTNi1Z(Vpr)|7+~&59Ah6psjiM0pO3VIGD%l5l2tCg39h$Q(D8al1cM2lM*RhpLOLyu>`k$|5;dti14+NUG9-B9HrqK?zsogA8$DA4xTXw{vV(O>%?awV(@L&@@2!!Fug!oDpJchOD&QqJrZDlxNMznXl^3^3@j*-41n*(E;OsnR@&q8T2U1>#WS}5Oo!xe!7Eo=qKB|!K^JJT$(-Mo7h%A_`n15W=Qv48!@(n$yEPgLJ6~6(9F!yfWkA@QAZHPfZ$@8?t^;l8R*w`UPW{7GT_Ctq24cC-SBJBsqr*oEK#rJIhm4?wL}CB7^b}oDH7Np>Up^a6%(&;)C$S#!F*j~R=AiNXnk6e<)VHXI<hI4@Ucd`VGT^mcFk_X_^mf!a$B74IBLY7ct>}=);3eGEL5rsWT0$p<9gcGl`WEsF#EY^m^u&(UifthG_k#Q2gpf?m6jE_p6pmt{SF0Ns}Rjam@Z$bHFxHdXF)%=b=gM|d2!a>KDk5tVD*mnLQdH!FT*3Hf#pg-UH81!H>C)n_g%bP)s>bB7f&PYjjM;$p(vr^*1QS{Xz(g~aL|YeYL_LR`32+BxMvrhzKea|<ER$#PSs<kb&(kHaXh9`<a}ix$Q;v#vx1D237CzH_>%yhl==|s|A%LH*;T<z)_+68*-u*tMM_TAiahifHvJQ>e*;gzN__R-GLSi462dOTkMJk*d>kVBB3y1RFVOh^yVa{Gb;2YqbymT%AOUEmHko-;YRqg=TUvn#32uipxm?+(cfwjjwla&P4l&mQUDyUp92>(2F$S8B48py2wAYDh^F>g0$u`fV^Dl5y2?h9w8T@hXGt-FKoH5kQRwZ)SUx|?eQyr(e8j>nKQ(U4V5z&|sHxBJm*l=`5VpvC7?2sol(MNfrJ;i>>PM(hzEDmXe!K5dT^8On*8_9b+#8>ijb1*9gOB%)A+T`6@W<|e)=?>eUD2C9c17!zH{ZR-zPEq(kkU&X>mA$nha4g;<K$(tM1;V~3qq+{%DA|`ZJv`ivKvw$z@>rBeW*Wm8QAH0UHdHg8;Vv)=vjM=dMp1;u_vu8n@r60I14B(Uy+gJ^zSJOp@ZJN20r|uk>D320*cJI*)+{%bFKREP&uB7?q;rXzICRj_K=y7k+k?C~u#60vi!ExY<ksjt>{6teTJ#i@VBk<;&kf`_I@_xBiAXCtV|@!T##x*%nkSMijZ%+S+xChH@Ki%isxYTP_T#H@mPho{XIcd_cfCVbHhPpS+qovC^EWs#0Fvr3lg<i_%;qfyW#6~PZzOP60|2_+tPHc$nf>wbF#V}-JC7!W11L*6<6ux*vQg)uB0h)NIzaz5xX6E;O0N%aB^n5fpBru<Ym8<HdUi)4{&G0k%ql*gUPoO>NS0|Rd(P0@$bOq5eA<ad-7caZRD#@mk;Llo4nw%v^a1mRc+y<L`b!~W&j4+*;#tqvY=C?>XEDYL{zr^@Zf(}BZ2mu0{fjuB9x!k9>dQrwsBfv=<3dn>kNSsrjZ#*RK-5yHPO)gknHqjAfJXO8;sOs`FYva>KXth4tslIY`WA-NtFwQ<`gB|SWJusUxDyowt8FqQb|S)VGvmz>Kn7czWPC3)KC|R|+c@$GX1{>8Nn|RPz!DgIH~ftl0jWFF&SoD7Q3mv`%33M{_n6CS!acdE^o!j+NEXVZ634|-%n#p`g{S-N;y$7hy5Ue=1>6ldCoYdzMuC4IPKI+^Ags)u5@Mf`m6W7b%h>L_V9PqY(c(s!Z8bmvB@C7F$AJ=$5f5apodz)t4nbTZ+zGiY*N$|I3E@VMGy$hqR=mG6hvXAnM9IPxZ!7kPXP%e|+C`9Os&}~Ncl6>^kd4_*ecyXq&#V3m)vunidd-KH`W!@XSyo7KdkNJ#uEe{qrfB$I@)EOGB726IAs57q__<F9J=w%nHuHgrYIFDDz}XnS7X!eaKA7&eIe!?H5}+aws|H%VM+e}$srI%uj#IjGTuUYT&T-x71+&cfBjS%Aif}{#`%ck}aHevym!DMZxCBD1UI7`m;Fnr%`%pW60AEr{hEHxRF@R4<Hs5ibG9zh5+K=6J{l?v2Jfmv`9Lk-z{w_Y)kEPu0Tet=_??+$TNQbpn{xE(=+~8$>ykk2QKgPASn#<i%K7G4m!Kq&nh;kwbENOT_giu*?B@eJkz<WSwy_sjhhc}Buy!d3Y2ojRNK(yz}9-cnxu!ew=f)R1dkdmOSKa3OHPsBeX`+qxH@Ei7)VIXFJs*xqqOEcG=kw=2GA*tvo$0iBQ2PWjKmq-uRKt24**xP`HW@W<o=xZ38%6c6!caZ3w%v_@|^J%FLQ=BB@>>u^502P06Ovgx~E;yxyEatF1DE5mKQE@=8Lo?DNRM)<KjIFf8wVIcu+g7`XiV%{BSdIfS7AOk>OQ{~|Stc}CdJ*XNQ@Fi2oda2IruzT^up5scfc6Ny?PX!E1}(kFtp_6{noXl!QUFF~k2SHJR=r&>7l#G|xYhEesr4sDY`Bk+!X+oS^MRk_^*jF#QN_aZ7EVCB;CRX8jPFd0T>eT3wB2MzM2+q|$Um4tOyZ*C8ArA>g{|PBr>|s=Tkb&`013|h&|?Tvj}ryLldOs)(ra~NcKG6;n%ch7TKhIZu1jzsYYZ^h1QF<{m+EF4<;{Se&Xo@Jd;okrrOTWt?^eA19apb%=yQyWT<6DnlhU9n4(C`q1^XQcv}Mp#P^e~D;lWqN+z`QNw>dh`@6Eecx-S~|9_J5V#4PF<VjNmLu<B2lP{4Oe#!C@vWmT$DJ`2xmEJNILa+~<8{8)`ns3aKEZaSI54>&k>+lkJR7|MP=Y(eH=mly`ld#cY1HhH3c5StG1%45}4`%k>X$Rp<h)WV~CW|{HJcP!4%+O}wp&1HvW78>x+x!_Ph{{M+R)rhGcAel_+vk7Y_KcoL(+N-SqY9=sl<+Q;LxRjG}x)Ldep+HS-XuH@;=c%u|p555x4&m0?_;1~`l8h4HR@^jRU8!H}$8r6bax+=>+AVxvyT{=(m@!-g;lDx~w*Ny=3&9mAEP1{35edsFvCk%d_{|!_Rfn~6HbXvD$62*b%dFktoIf_)+uJA~edyu$3v|~5pYMv0h8Vs(+@yAxDvcrwPQl_W3u#<#Ew9u;olG)Gy)MeD--~Rt0b14f(q2q}0lsxF7x5gN`k}Jy*~$ug?h;~3*i45hZQ-@qQg3gfXRVssdm*(4svTdzLWUi5iG9szjtOC-Yd0o=fSN#;MzGt3Po~Nob<F;$Z(@UCt4M5x0zx>e_aFASbkp}I=p_|bu4sCwhYn#A3aH3Xp@l-c`3I=bR2bg1aRaV^>09bX6qSI@3ho_tSxomGngL@wP@WN?Vxi#BxS)7dimqudi|hbPN7#tZY>}y9Fuz%%1SFu}W0lAX7g_S^2A#@DPwox#T@r4NH)>Xok>E}wfE9~axRwyf7y!zq3{*a6D7|zOtBl776=_r$1d-lh#ilK(!Pp?C&}eu7#NpcEB1Zf1-%4!D&Bjj8O{s+9hQ~zMtcO64W8$nr6gz~85a~nHaQc~}ZnJ|B6LNp(wcNdGbXGYXAHVa{?1KC%o2Ll7DcJ{WU4ss@YWHE-dXf0A>SOJHl%olyOd*PPQs;W`w6<dhL61%TV-pM_VuU>r1YQT*{AV^uZ<&y~6w2cg+ION9eTDTK4)>C+zW~HY#pmA~p7&&=HM*z*{N9nv!$YLt{xAzH!rp_0IGXWmsClieQ6V_IOH+hy$6f#$Vxz}T6CeY^#9WVxeAE%39n_c(GB|N!5Ut|0SzHXUl@&AK-5yHPi@}U+B0HCuCld28tj&_4P+NsXf>)`?6j&8?K0nvQic=?9F)e(*{|<lH@V_@64-TaUSc3@rsAY(4i1n@xC^{%S42O0VBZOLAcOaA7-$z%gWE&-jX<p=sDyPdgO{PJ8dT9uyH4{TDjL-I1dWs_g2L5M}?<W4PN6b7W>`9O!qEmzv!d4oWw|%w)vK4BFw$oT!K4&`qP@r3plRF&z+!e7cV<e~Cx19Q)$SV;ap#nl*2%ir!g3vW7UC4lNMlrlm6m!-nAa1Fg+PceElv$S06=`(*7H-Q?S>PDBnhfnsKt%qT4snN65^_+4T0b$T2{PJG45$IS^Q2##kK5BX#0(mI^?Yg;Tvz<mEul4frAH??y#_Szm`2c0L&+IVyc*Vl4xt^ZfHJFMe-IhZzAE2FZGMSrF_x4G1HQ0!9+RwP_Ik{C=6#b8Z7SMk;k?{P0%tTHRXGr1r`SRRV4K*SGCJAmMs1;?ivAaS${;{e3kCD|Vp%v=b?-R_aR^K3<)Y=aH2*;fP>|N^Dett31}&{84n^110RT&$4SJaYcDE><N#jtDnWQJfJ?2rig6(`dp9R^}8$g`Ax&MR$I1zj=K7%qdlb;MP>^l@%8+EUD=`jW4%2nPJ88#`JoXuqtU8*3D^5!<q+dgAJ(Quc}F*R;Ufd9M*-(PH&gIq);1eR)3^v6XtyAKmwY}$)}J8a6pL^cdlgX>vWkZJ0my2`usHoj4i37pO`4C|gTk^%exsc&0Lnlgru7rI4q4OkW{snlhS2{7C<p53;Any<t1O8eK@qeyInLL_c6bPuO3(<9DmcQ{7v6OsNI=V=1FwpS({);9R;+}r3A4Qs>o>1i<0X%6<bmGM#*`3>tG9D5@$x?WtWP;k37vi!t#eia6WWFA<po^Y6;69a(8k9v!aIWGS55Z!&!HwaWyymeW6L6k`Cj2+l$gC`@_8wV3-t?*lhe>x?QEA&%N5=rUK78+AaCH-O)nFz^2k8%<t-&;Du8Yybj2F#yQ_S=VgS^K80R7*@aUx@NkpOg3q0LzYWS14hsa-y$m*Coq_6^w9ihNr^~l3sg?YCTmh**mu`dQSyr&&OF(qS1z9+L;E!{WV95&3Z?Vd#yQ^$$%iKBcb1gy2F#JqmUxtJ5DHVO;Ckb8~&N)`v@f?&aif_kns%RECSH(jSvAG6ERQLmVf$@qN1{0O=%XqK67c6Z$-DiSDne0rn^Ke4rcr|fHQckH83y(FyKb1H5nLb&}g}h9tt&cZ{lkW0bUCpPY%u8zjou458*Z-*eSv@+N?!C&;<lqN1su8`1aH=OCoW~nAL;?Xe-cEAcfm++Z~NTRR$^?&A!+Q;RQf}04V#}jx;;N(iFs~D$R(>A2za?$&v*WBZ&T~Q6}|M2Gw^$9YhFr$=UFCFy^rM!6C4ATLBNOLNH6)7|UvC0r<jEHINyyo_#nXhVEV6J+bc)f?<O)n?HjN)E9<#@kK{bSCkH+Dm0+pYIINu^)_b$hR{>J%cdmaK$g1TXYv6A-@MJK0*!XNj|S9AOt=PUbK^s}P3*eBiUG2VA8ysij1cxQmo-OuuA8h|B!<u$b8AAOJ|K`PNO0sR`3mk|v_VqvgLBdlNBZcv*LRI`+^cLuTO)WCKsPhZ3#8D#ecwsobWASxpJU6<a!&wYTA%-B$4h0%dYkj4Occhb`|GaC!-9DqfQx5^Y(uKvxxG59nnH<%tw*=o+StsraiPSkL#56R=k?%}L%8K7NlnsJ%M-Y>B(z&FA7vyitmKycEIqNR4a9Fsf4vN;58Wj1%wWd(l$gDd!+u|Wa|_`7Qfd1h=7y2ZG{hMtidf$A9-?3y_)J#MCVM&EdI=+|UatHD`5#RNMvX9cutj5>2P;Oc`A-z6@I1u;P*w$-+RqrpqwI^j8(1)ZXp~W53BNQ6Kl&Y^rykAfF!PK?7ZVlpFN9`jmc5FxWa%Jhp^!4eo-YEO>d|1H^g0nage*@iVD4`~W)N5%HO;!ixHR+yWv{$qp_1){91vEXoXQOUOBuB>A$-*zL%}_-BxoV=s0|CL0aO$3P%GJj?CsV#ycPSW$Lg&8i({lC+Ikwz2F<M$ErB4;nx(WMb7zH_4u`zjT<>4xUs2D|vtYy^<o#U%86+$SQj^f55Io(59Giz}y05PMmCr&PgW@0h6YvI?d4GNkL+cL)>(E6nSh^S-F!Masg)b_?)kZ~gHxyWt0RRB!l)xr|KZCJRsLY8Kmlc}!^h))mbt3y*Dva|*s!0)DctrJ}(g$zB!P{BK+htgeogS_A+qfj95tu$;`1ltBZo?cbM8>iCXXIM>3_$?Z%rFF}+8#Xukx2PlO-c<4wupmz#C4C(c|11Abe4Xc>B6f&eJrO2fwvVGZZ6KX7*Nv1W{Bgj?W1^A!<J}dfZvmWIn7zpa<Zjm$)f5#*4SBkp$sVQji5)Z#+gmE-8!qCGBY}g&Rwo*J`_MElf76r<<Zz-<N0)pUgW4D;63{2ic;j>5n)J%%BMn~nf_pO(TzAP1kzpGnyO8&bT9+3UHeGG>~EQV0K`imM*U;hAi3cpOc|SqX*_U8B(S$or@|N7gTmIrl(|?~vyqr@ch{GCIcrJE;fiIQ%!{+Q0d=MJu0@CX=0q^T%_=WXoLCkN;BAN<qoN`J3KVq~*p&&vHH5U#;#xAJ&Ly?|dxE0?N)kOyVybEBkkiyawK|9(9jN+lklZ^AQ%Pilt=7$LFcm9F7ofLlJNwK=K-JUmLDMZ6Xk4cz?1=fzHZVVmbej@P_fJ7Vz%H<dgSUj1E2-;Wf-2lqqcvyxNXbL$4*~+CQ2=3-n)TDD95DRsaAks<f9<7<3TKjT60930h+H@1qRYjJLu&YHj&0;8?bP(IZL@pedGvmf20eY;jF5*QSue1N#9`0C_lqeV`{MGO3P1St+$Mx-Y}ti-isJrUeicc~2A`H%8PDe=RP`auF)--lQ9aibr1AUyuh(ub>E-s{_##s1$BeBjD|c>jrs0{bH(6=|o>+8PmJ?5SYipP1VQ|9>#TGJ`pemN@o{Zb~5CG3dh_VdmxZv@k&)`q5)t#Trq>~{4LW8{x814|JA0{Y&UTEMNeL2>JFwpQ#4q;g4ud!CJFih<w<MM{+jIlmJ+!UGxs0pA4NIGK!kXbfksLY;xK4<F=fzJZG2LgPt3?{uk8;e$xY|qE(AcKI^aB0GY@YIPCWSSDuR{+m8Wh(&sn93HQBt0IvVU~o{(O(Jw$HEbha9X}hvh@*tB#%5|rkvlymmVb=@`^b23ha^CS8JEeebn(&TvelGcEgW?GCC4ZaFIhM$%^5M+$5LvVEhu{i|#b7nN1W~2_0BVP+G1hX5SfjBAl>zyT?nslGFQa#s86Ad7s($^_3_E_7#f6M-=BGo-bjd$EAVr>Yzt1p6i0ymSt}~|5<7u^q~QUhoTPYnN*mX77uV5A$05H{*z!}nxp|oDVm@5h37lF;zJc08F$D(@EJF67Zm`*%s3w5YU<FD&J~jxB@O0~p*{r+EYZ#6xb;ZJ+Zm3EO)ZfC^V8mvnH1eV<qatxWv^gD-`X`ir6)xnG7E)v&n9t*r=nAzR+EPP0&{F*<4EHd3jocB*7|`{z;Gm)(j~F4y|LdjO~O*PtpxHPOwuAGC<>DwbcBw@kfFPU8x-wGKZq&T(6Yz~E2iMKVx{9@!6+AirHgyNw91c2{ftxl6RrtI0>AbLeNJE9+}&!|gl6J$^9@doR-WE@J*mhX!QxibNE9*LmLRCf^)r1PJ8$5})H2-YPGYVl@GYt*i=Cy)<|>ODViN!&`_1Vb3M!5QNPJ*YT{&(vNUC7w4HxI5JUwfcY|s>wTV&^P()-<UsP7YXVUK9Fuc@ohV~$+zfr)re_(q|`(Jt&71Il~hJUt+1h>`=rNC-d(KnMav2Lb%A45;+4wf(QL#tDzY;d5}}YKC2*eQS-7U_@nRW@gI%L=qwUPV5B$wg9iw1Kk6U1K0UXxTsCgpxD68p)z==-Q{VpUll4SXl1wg`6LtxPU|Ykivl18aNyiQEj^8Ai8-&?PaP}`^4VPiOLJ%nubq2~(pS^V^TmOUb<H`6JJI+nPd%C>ov^u`NGegut;NfS%9a{O`XV^2Jz6I`v|_u=|3KIjr#Q)ISenj9Lmi{O+)u>wS<Aa$zCG^!>xraSA+3ogyj)OC-Q}V``HDJ|)Wp{Hjjc3TdiU`|ecIWqSI#u)D?cUH%A2@gaAC7pACLFEx79IKm-uC3bZmZM7IWc17cQ;3o5qmD_x;y;N8f1Ql+&cd<jcceo)-}_t7D7*m<xw}5Eq~0ZlDjgbUZ#F6@(<94H|ft*SS7Ka2}S%^I(9$0ivLoP-cOgi3#UeEDdClkeC3Oh6V+!umPfoxLlpC#skQ5Q1~>C0(a*;SXc|P5{s7<7G@9Mr@NSa+fai7A_WG4lI!v+%vzXo{BgrCnr{#%G(~2J9B`^xD-{SHfGj{7yN}nmR7y$L=c(NUmNqw~@A$;+n&MmNpqRJuDrpQDSd<|Ha}g8-j6w)x$N)uvK=5$ATsv{w)gK21p~2`GGAwiXn&=tU(^y0_5z-9PVBnP(O0ZRXp;jAS^M-ee`k>OarCM>UjUyF4`b5+-*^tfGO}X~-;B)Kpp3~>?@n9D5iD*2VeRvsCR4{(7$*?uW$Rui`i*1deiMDs9pScVPnSmJ*)CmcQDl-f->@uvPqM}0SJDg%Txw?;Ur!wlVpHAk|Wa8t^d^G+iK><4lFfKrl1PBL+2N@JJM3l0K;9%Bfgvt19bZl&p^qOh(A~ZH!GXXVJQiH)@W{tBvDo*4)9A(j*M`U@RW3kY&n9xSTL&HO16aa!UG7f+uun8M1lmQSF4jVM63>L`zKmkMn0|MrwP#QdN@g$%CqM@O%7g7v3pfJaZ1&NCaXamH-VQMKiVm1r!R=(2_v5$|7N(W-|7T^)Vg~ej1<53Zf0yc17>mK@|pSHXD>E$otEmZeq&$kknuYaC9;#!CO*NaR4_%!`?{a5Rn^QJ$$uT;#$OIB}Q+KhjP@15=o^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLVMCH|(>5kW*?&p}z&DWl~c&TF^=HcpJyvvC1i;4J`cX{dBoVrpykr5Bw`xP12Hs`VK+LipCE87=(qVHbn_dly+b}}aS=_TvGvL`mOC*IwmpE@FAGWuHXO<ff*B4_{the$anx+br_b1?OgtF3yg8~Gpy4d*xz5Cl;XyV|J@Vyr{O{5=B2=eN$98ZxIYU3~8If~ggQE_`X*mrn!Dp*v3lPXow6GzVdTI1`Qo4nSPL`a0Fi9i{87M30x(pw?4838(^9Fdr3>)w6t@iUj7@NnnIpcGv8o?XmN!>~UrV`?_xCSt|8Q)vOE4Cn#56M+So8fdM1|NCOB2111m&ga@0@ywC*IqtFmhYWnbPa8yJ^%4tS9K?+7VNya|RO=pZy6~n|Su9M`n#>VmV9xQxB>UQ@m9dji;8_t<O*hQSiA_5_V3z>z(9mP$cNN@lI0YMX<esX5tNMD`8%exo5M42XymgLd*#4$R_pR_nBIpL@~+UFH%<P)9jJ_N<;l-P-ng%S{l_HTcNR768PN|Gr3{vw}j7n+)XldGsan>GzSXEYqNpoHZ<d-$ZSL_}M)UA+?)o(drZc=(J^_!p5L%*M*`AAfbDPThP<6@qQ4>4^EL`s#YM%))3It|#wLTIrd55>Cbk_;Y(grb@f0ic+pdo#=F-8czyKhEb&=$|QqLMj{H8C)|UoqKJX%pJYvqGQvql`}(Y+Uc(7g?!pL(=0f@IxoMku9DWj_KBCp;h*k2RR^pS5Qo<jtG)2;6G5h0FzNcQ%OBqc(iI}6GQYpPC`>xWzcN9sN^e3G>&BmgM*sol6OxJ68(>_rxzQ1+VTvem*Vq?L2?&LH6IgaVBjNI!MR<WhG=lmZc`*V#3+xUA-y-Qx|%#c1hDi<oz)=}sn4T;LcH=~>_)bnge*O%zNuJX5cFQU4FiNONO<iWI{fCUet$;80}2M#6>rUeijI8bnag2@002mk~UO(HB%Fgb_>(4c|D;9-G+2M9cX2!O!?2asq%1c(9=7C>+iDKJF}4sejbWLgkOA_E{32zCGjFnD0#pg{x4fC*B-<Y_QL0Pqk&7CeANkO>3^3iS8UZ+B!?tEj1_GM2^355Mg)g<GF<pSiemyKL8UzIEMZjZlkO^*Vajpaa=PhB_2NcUIr+S>koKtG~wF{OBc!>|7-!$-A!cJnhBI#}_kXfNc5ndzQia9?(Enu8((1j;p_yG2S8b5f>3h5%PF+wVPoKj4g;#+Q7q)*2sz74M^$i{LVF<kuLVeNqv!TF&1cf-RWJp<&CJfdhG%#h21o2X(GLz#OJEs-til1Rx_T1gK|un_I4lzW-Fjf2@ETN3+5V#*<wtMg=~ALkhUq6tD1=H>VStoYaILh^$6y&N}&T?pm-oB6p2LPozjc&sDW#f^U;3nHuLER^I7)oxRmVXM2sd9YLj2*u;E@gMc$T)#;lI7Ubfw4E-v0NLT^Mz)|U3-RI%@y?RIp3mU>k(e$T4jhEiN?lJ{8?kqQct2$yQ-<gsJT>x?naH9SAfn(v)8o0_U)W+a8*l_-ahgXF4vMiePpb~Gt46%c2ARc~mq<|)ycvM`IyJp~H3!6-HxjN*vD$MFcG&24bRg*$?-zV6#<*6l%x`3v&4@{W@!QBFRw{&Hk^m&WYJoj7^Ano6CvyVTP9_%rv~y(2xf{wJM|(E$X3Ndz(Ap4(aM+$LT)uhe&4Ft@Irj_4oVqw9@Nq`d<JGb*OHvFh>evyUc9_^c7GGe@^@rNv@eB9?}AqTou*wTYWw!GOTL!pN(fy&X6l8V|_BrIYYpJSD0aW3hDcGMXe3?wvGJ&gcB-?bu^Inh18juE+hmyW}zCop?IzhZ0Yi{v<{?`!wfZq;@tUp8Dd2{ai;9smX^?_Z=9H1w(T&om7&KmQHt*6OLn%N-c&61`K9VztR0E^+*J5(!2dwuQ5LtCOWFw9xX*P<D3i&<1|T}kInh=GZ)7l;;Vd?%?2+APt$2Ka-o`C*I<M)-*7f8CL$ZU7AnH|!eQ|kVKQStUw)qEk1k``J(irMsxQKP<>BJgkLE%J>|<n>T+04k?Xb(^LiPKMp>eoorQ%ZL&&y2zcg|T=rJ9|Oy_4w3+w;EXrM~bS%v*?_%uVL4HU0-vr^hH+Gwsn1`TmmFG-~e-+to^(`J^Rg-j_(0YmWr#QuRIb8jCH*L$h>af62S37ipB9Dbvk0j>=%L^*7JEtd88;n77fDkLtFEYS9Cqr%{ljB8~-=a3($~<`Kc+5CjmE?vuMIA)yzpeso=b{1&&Hjgm3Z9c$%&)Y<jX7ZtZM=V11daWPTStMIYJtJN0OCb##b&OAJv-D^A|?J%#`Ny2=+i`_HclYNQUS+n-pe-fhNh0JOt(o1ym_$4k!ySk^}D=C<b&!axC+nAcE`^uW=OvSR2OkGTfr&^p}XM3*7D;U!d^`PD7?TIanTkkr5^sd)B%EEMWVU8~^jNW4dxwj5W$2K=V{kXrX)K<SRw|(l|scToHlHN|&bzCiE-Q{g}NhR!eq4rvTalbDu`t!`v*x1V@=XZ1M$mJRp5tT-?pF^zRXR2-=p$I;s_j@q!F5=Vu@Nvv4m|klx>uE1;>ro%)Ur(K$d+fW=+fmW|_8RrH7yI}Q*I@yj;9{4#+0^+GRrNM^Z`sXNs;Ror33Yj47a<diswi>WXg3o00ZdR~nvRUD(6%CQ3COF+4GpqzUFu1iqSJgV5z9dhBmr5lwqPtOPetp`qV-~bR(I|0I%>1>AI}Mg#mApp7S3nHx?N}+l?BKGM1+M&y-W!^`S7xF@o?JT-PEQ280o{1*S~C3O3jE1jD=so35AO#=_sj>qZrpQA&BGg6osdvxd)kDjsw66iH2jt>G)teJ}5kjP~Ju$iwX)6rla}rXgnB?CQ`9DY<Wq1>f}yG-SX44ogeB%4;>#_PbKNRdcfkP-WlG)P04-&OJl)k60J1x=vQ>Hc6~jkG9l-3^#^^r#!pKNK8zZ7_W=RJ<7XfJ&|V)!TxXk<MAt^!rHe7o9n}d%&~U6>4zt+C(-^_PP#0nF8qe?RbEb_p*Y9&*Rk3+DZd5TChT%XKo?Le^Gl)e|rdQ_Te=$<z6up?bC-Iuc^yuy*J=O=1UPuBDyAl<RQ5`-Lbf;vh$bvp7926mxxAz;Sn=hkx+AcLAVu}iZ6LM0A?pUcUbXP~d)?4eJTM&tfyXBYGC$70Vyr7e?za=wDdh*ZD4_@T)(bt{(+-=S?^*PNuGu&G${S|7nCNrulDogXDXYaR+=GTbHnVk|Y47+T{tnD#0`!+EB>9a#aQwoD&KnP_53^NP$in06~ulZ;$l-c<{>|H;l*S`MQnQ+MEsm^G!PcuQT9V^ulbWpB$_O9m5$(^5v4%qqm%BggJx>N~}2*S0g*J%1*V|BW*G~aOOR$Q2($y<AQT|gWXYeOFvHr8G-;(20gA0Dp7Q|mRq1{l|7^%`&*kffAI?kvCiT3KJ6JHNsl^Hp+DH@hz?*n3004ZEY4aH^z)ihR7<dL27B#sUy97MNfx5CLO>1sDrlAdS^Y_GvEa8MCV;o}-unxGiVYC9@8E5EK@5VW7fkK1~Vc87>Lm#1o1Cv-CSrUCzta)?F$=W(F)wVgotK>1*1_yA?@MOXivnvpeGX@lh!2RJ%nsY*m@za(X=3X1!0XFn<-r*O<~pc0626LvE-5i+o}7np1pcmga{-<@E=OfFqPfo(l+#WW^8^ycl74+n~aIXvS}B^yFPjuiqn+0u%!pG=M-DG-#jz!h?iB0TTowfCmUjAUud1Kp@d{tHNqjh!H4~Mq|HKi85GV07TL_eW6{b)Rao4Ei3>40dxS<KmZsPl1b$8cr+kV6g8|n)B#G?3lGGzFd-xmfgL0bB!(0q5C9MW000C4IW|;(D90`qYr;~DgNWjz!)A50#kgZHWmBg_v_63^Cr~*ouVOo_+cPW+BTCcXL*{2XK_Yut4f5s?XMdxeI2#j4gliQlVHvdJ<(L#At3SnAA$OU%ss&*x1QQQ&=pS<~K~%{x&qwTH84^<T%X@I@V0KC7cod6Uz8^8<`>aeQkPBmyY$VfAP^oZofPe5{KJ|GT1uSA}O+57V0e_RQ+fz|s(0|dB`~h<_!|<>WJsh>{1=}%hhEuGNso)Qo0oZeFA`Zus-1rne7jYubz^0f_2uAjVh_H@PhbAp|qd;T{*M&nd5z+_+oi~Mt7y2@7$U^iatuPm`L@QvggML)pS~D=syk^uy46=Yog4mh#^Xg$vbJ5jAOs5cYgvivINgeuopYd}z{YpuOVCH6Tv4$8&@e0teb1Anl(Kb7UWQguK&9rFfW|rA5=yb8lAHxFHPe!E?G-(MD2y`%kc7uz;d8P`R6Ir)>6%lk5@gjQQfnldo75=>EYA@{#>F&NfO>KE|qH>WJ?MCo;o7sv|ifPj<ReBU64Evy>hr}@h3d>Gpeh!u$M&yJ1H^;1Q*dBZ%&~rbK010%I;%?9idW|y)^@LKUmS<o1e9q#9<vXlv1K4;>@QVLnx@i|kS9Up>Pr)T!sskG<a2))={_mZ2w*R_UDA!*lR5pZg3pIBl`F^b4h;)RT=*D<Ju-R^rTEDdzg+Nl@pzXrU`(Zb;BuCvb#p24J@XS1+8XHdM6y;Ht@3MR^Z)S$R+&1|~MYB_yWnT41an4N$^05+$OU~o22tH-k&j18)if0VTrh%n}Pq4S+R@H2?&yqD|?2?Ti+UX*E{Erm7nPEv<L}o(I=Z_OcG0N|K+(y0!^IreiIKh&*hagH^7~4pe$=!MpEx`rT&sI9?Q-R(M^6aL%sW2W~X(D*pC))VaoNp_^fTq3oQBm%8YhVXh_|o&upd8`TS5AnufpO)QHOb&Zu=l9?JwnD82gy;Tubtz`Z+2YeD>4(*e`3utU+bJl3UXrG+!UE)|BnrVTSu8p)8olR>mmN}J`q+^h8*?&xwW@r5@K^u@te4>^spk20p*aT&vuv-b@gL(TG!##09t~}Lb6(!=zaCkIJebZ=`D7m7S}--tbuAgfL4K>&yRllZ!gd7dLjDmGI!}XvMz2&SC$0W5HBTIQd2?6xx&Rzd(Dm<`FfCoLIoVF;W?s_cCw=qyB+E%(a&yL66~@-LOb^SA%LJoQ_uqlq5yQvh-^MquOzxfiPqM=pw}-f>&K#%ZS&t<Ora^<=`p1pUp^ZS0#DL56lUkqSIJ_m(((nRI+-t|(LBC@v5+~J{xHFDXBcTpIefKn|3#LuW1eL`xP;+Ms@t#yk{pRyNd2>8yc5P1!dWzZkvR20;(Nf~!tok`&QS^@<HL7pi(<$54k?tE)>8mOMc=y=^HCZ=p~!#awg@xu$N|!ciW8}At8>Dx6-p(DMLJ>IdUhH71XBw5=|aD8+h}u@nVvZX_n^hW;INXNmuEuC>#YZtjsJgDuY%px$3SKo(sW&<A$87+k2g3MI1HC%aXwL)M7%;u+at6=C9}@A%5Gb}Pt7x95R)*w@tj}Xw(DeEzBnbdz?vi`e#Be*Resq!7~WE_`lnh=b!F|>K|Tj7)Zi4r_B0~+$1YCuOOqJ3N<6AxO~kIMbrhMz%US@a%mwUa4q$^1Hx6^nQLcM_or0DYf{3%!z*>qDreyT~JjLe9Jk<ceO6!|<Y4-)8A>PvjvxtM_n_5RlI1UHTr?c;hJtv_b&r~ZGA|RN}R=^i{@wqnNG!3QQCQ&hni;ty2lA5rs@xOf?{s-HMN<nb?#Zm|Yw2fU(??UC%ZKFdCU4vdY^r70G$^FdmvLV1m@-I<q;|v4`G9zz_!v=_%66hKV?n5Duz_g9_gR7Nd!__dZ0d&AOj|iYi%DjVsMua-(x80#5FXM#>n)*P5ecJRG@j~R3W3rUE4u?T-Zbusk!a%z`#=T|4G3w-KA_7b!jgnbk_N#dAaaR3S9`4R`nsWI2ccVLJud&I{Z(<-)-|Cm`pMY*3pzXT05?bCU8<Y}He`zCnsYtof{l|?2+B7aTLiK5x%STqIwat{fl(<*PdvFHaU`}iKjoeW}`~-^1fg#aiBou1)OutWoUh=wZKr>s^KW1=fvX|=mz;+;wUiS5k-L?=OkX<>ce?He>j`7Q4BEBsmBE+oCWv2`H|A_4KP)ghQ)xqh?6uXczLB<OF7y<HNnI-ghvvm8Z3Q~kNLt)NV2(1Kf*^nlh1hD(7bL7ZBJ|w<I7ak0NED;%z>-$1tUK1dYDsTKo^gNg0zD>JZs3%B5p_;Zojj>EbQ9oKavsu}%-jormD>!I!J?#$&4_0`YwAp-dpCWgcO{OVA3=jhD!8M(lh@&wl)CxH7XHR}3aB_}XbZ(=u2>Adz{g_QiAa{!OUG%Os?>GOndrOm>?eC(aPU7y$+)D2~s~uEI|35gE0`<kkUt&fDIqx0lBm%_{x!=kNL!L2`=XSMEEcfj3(SyM2-@2GBj5j7D|M`ZPztV)ZSp>vW*^7LRE)@L$YxUz)TYXPNCNqLbElM=Igpvu9b0t9_G`XmXBv5tw)UHm{V&KAh00|Z1I!{p%%vj}fM>;+PL?o*Spje$&m(L|C+OXeuIPhcC_8i4Dt=+wN2AKi?(UEN(PX3PPfF<EjqvNfKi4@d9enb(T^2IO;Q+P!J3w4<g0uq0Tn!^<Wq|;G)$6XBSj7Dh9GwBWP)ofG1gWv~R3l=Tnr!UZ;2Ty$Y&q-x}(3>(Scotdd;lr7P;3=xDMsgEPm8U@65GdjnydDGwa9IJuRSF^x^&s-jZ!vAV0HBFv^1Xy<+GZuGBik&%d$ky6`4qcc5ClDcQ~Ab(KPU9OLBHXsHv9JKv_1^gFqd*u{1MXV&5X5(E4~Z*9TPc5C_>?G63p^lIr|1_DKsu{`#w8+4q$+_ipZk2lm$XUXoJ*4{RgRfpal472xZ#L`i(YA@4d<TK$(s@xtM7e#u#zv=3_(`wzxCF6Sa?=o`2ety=yizC?~_9Q4sE3-0eH3v`*^_vFf#;{qCnp<rEr57-%V->n63)sgH#NIHx4;oMLl@9i4(m?MjhIH!Gf!Jq;IUttMg5bPFL{OZL7x9X67BuG;A+jTiJlv6(W}&w=Ea){V_CtiqgovsJ<Pa(-s)vvEHxI_KU{h7#j_y;;*7U@}VzZvg&h$P&nU(i}-L0(Pw(Q0WWtBDVp%?koTn8)WV;OP|)A-{Kxot+*xmYmS|_$6#~-J$+n(^H+Wq%-##O*)E8ayU>Q(ernMCIK<ufAWBTExU)7QRw30Yx(`lIhrW)MBbY(u%G2yvH_B;iT#fn>RK=YUX&SvA`7u}!Ua;*2h^wRXQ{nt`=Scn*1rq)#let63RrskDxR)+XAWoq=?Taz9X(yz3#GAPQ(*I`T%-cssk#WYum;1cN^7`XqHKUS85I0WFe?^eVkD~EC3-&RYIBg$f!g2R$4BYdryYQguV~`vvVt)-_SNqVL0@On~Ri|&$k#zESoD{f*s!yS%a7WkHtEaUK58S1}^5BMV7Ius1A=oF*eB<CsIDaO|`59JIsJW03N!|Z<;3;6<lX)>l&PqwnvsPS<6-#^NJ4grUL^*>Vi{WrAm$X`xlzafc$#r3wOO7=CE2zUkfrr2u>*s-jX`F76!1(f)yWm{&9U!8EF&0NZI51@ERI_gt+(J)IMk^Vx^%74-q?f*8BmQ{JoPQv+g3gJvSM4fTRcmGb_UW%HlIU{245yL*oVIE*X0v{$W2osDef`a-D8W8BVPegajjv_U<xmX`l3h$WLUZx`oqbafc9)8_4RTHCVn?cT9Zx$wkpHKCc-@IF`<#^{esBTsV@lLYPz|4xG55i!KzS{vtntT}Gc(&UY9+)9)Il}ono+vJ8FslRb$~aXMc9ftWeLy<-Uiw|nVy#DKT)FIcTSuu4R>G46!g`K2u7Ri=_i({E@^>x+SwvhqECz5FccG<|DC@<0|l7Za{g{Z7_!epaB7`;2C(}BE+KOh0h>5rb@1|jevtyif0o~?UeT!6{K5z!Fp;1%z&a2o3T)l7^(hlQ)ZD8bm1UpHrK-%UJCJZ_dmct6=%G|C39J~&azowl4xE6%7QLf3<Sdq|Xh)oL?4sXT9*u~OxRygAc3s%;16fXToS-EM`3u-CLJ(28;>$OXaYt_!tIk@Rc{!`!il<wZy}UE*5lHv>PBnK`u@7nTdNyg$@1ILQ3)>1S?lNDU%kMT>jG^<6&V>Upt|hkX%I5o0p#X$`qX)x@z0i@~MtSyDCZx0df~apge?B^5Eg!&&0KOrBr#{o{y#Uddf&k4`GOG<N8AtJK&%Y~a{xoSGzLWKrP|IA3;$zl-$UQzMAn)d>;cN=hQFvMV=Q`w*-N%m<Y*}Z^)Lqi=hgMBVBEW!GM1-o4TVX5LbO;g(qz2YQ6ZI}&-Jar!`%&=3al`_r?|6m8M~|sy#mj3PSz2I{IZo3%JI%?S!AacvV&I!6R_r@=`Pd|>vGYo#tfLxXsZ{O~oV4rzmQ9{tS6KQkGnE3xkOC}Zy<PG@rYL30J+xJsuN_*uq~lxl=Q8_FdbjRnb|C6vwB6w6{X0*e7tc%@QVC%-FF~S8AdEm7SNt_&-IIerX(ILRmPp(D_A<UK&X(FLJNlEi_ceIOht7$ZQCrgl1(p{|pn$=J3-{>~wZlHwaI+7pd`@@VZtJ$x=*O1C$p_3+buw<D|KW0JdY}l>v|k-wbXT`iIqPu`)hh_6BV<3^bU@eL>jgc%8HcVqVS@vwxUjZ{0ZPDtcSf|9o#lD$kkWI2e?LUo7`k#f6BRgpioY<<!AnTE(^A5#kagYhPJlvR-n7_A0-*m%M?0W{8oDZXf9BAil1jsYSP^%i3IBuBT#QTbTKeB<54unL^<n~Y!(uwaN=dXLwmb!5SWdS?{yFE4y(+Vty!|SAOrDA*d-3gjruQ6!JyP;4CLCe;?$W3&l@DHVguo@}xrK_UvUMG1%m@fgWl*y@{!3I)$b*Le$~qVdBB*-l+SUMg1>VcSU0bg|D&HmSTIbcxzLe!(t5h<Sfpx+h{>l=Wvt!exCclKrk&t`n8f^-Fg*s$8Zo@&ii8zoUjQX#EA^sy|jw#6W+RTFAR+oF{kwTD<-~jb{J!Z#RvEU5HOpn#zTC#>Zi?tCxe=bk~7AkoDl}*vy#P1Fm6#<u-V@n7;vnrh+c~%PM3G#&eJrj_^eEY>r!?5UHNbRt7@TE+*y|2K=17`jOl2EMRoDGERz9%ZxH$Y$1hf)20w39DCF<pe{9ZtA|n75Z`DMQTVPnF(NfkBcZzFHxNu0x<qZcP4Qr($wlgA_ofXn2$wPwV<=>amdL=VFqkG=Qa6Lf5soIOf#l>d9uA`Kye~2q<r%tQ>%0)_z&g5(eHvNiBlrzMWnNW4m0uX7ofBL>Aq=XMhL`KjE67et=HmzX0>>-+LX|x~$L6zWP(=DYv*}G$0h)`ac=*X=_$Rkl;lm@HQtx>MDb|dnP16_(dUEh><|3atsn}GJ|dPXvFP8Hi%S{k4uMQ1#vEqG;tZ)7;QlU7RBZ@;^Vf!0OjS@8<@i=B8ljy`nZ776&#EvkY>NL+uJEkdx0Lyfsp(d5n^j!VGiu{uxLDomD!AvfxKnw%wTm!!+*thQtjdyN{GRVD@0HOsD7l4$g!a+1`N11Jpk+3G38>Z?*i#Bc8k7cWb*B97yFu5w*ahkZ#|sBVl|OMfFn$(Mp~MCi;;l`MqZ29SMyfH=pd^@Er5U2fr<e6Hnc^ygfU;6a2X;sEWsK_iH=CKd~2en34w?nvjEDTogs6CB@|cr8NUIKO#+iz_nHQoH1x)`_{payX&cc!;ChuPuRr^$CNDGqouvC$ATM@YEyR-DDQ-zS+$T5+yM+>pT)jYk^DE>gUgZTGHF)=kbNWs}sMz0rZQsJwK)?fykW;|1EjJr*Fam0~oRHCA4;wA50zz<eT|+lFoZy<tR<$B<qy3gv1^#f;Ou<1gj_46`HDafDu{q4s4ib00C30NmN=E;V1rU^+p3!UQ)KE0}KrW$78Eq%Q@vv8GQiZ#?GmOu}y|<oT+RCk9Z-m-vy6N9?9=l}|8F)votAH3bKL5E4(lXB#nQA%tf&KvCi3O5sgd2M-arAzbQbPj{;j+d=<H5FI>goDM8Ak6TOR%Ehv5I4Lq7G8#ZFt4tk6m6iqwMV39J4~8!v>e*yr=eT@}`#qTd9dx2WjZfdplNcm>MH~a*Q%~r-f_>T*^{){ioj(rU)$`HGYtRXqx|h_fcGP&1#RB3c#e$=+NI}j+T(X&US*GhyAaEoW8L@#W05GPcTZc^!sfcQzwi39I6R3ZJ>#7_AWD^WBb5n>l<MSi)rVMu5tmsG*wswI*h4?dp6@h*EbV_iosz81(`7bkklDc=nY&@*{RAyG*b8jVvWRM?^&^}&6K3|9!u`0ME9cv5Jvbc=RV4Aq(Wv>xF;)ar@>m&^bZ>pooE~)E&CJiy^Bqy?I3X^f{lF=?!rD7LOj-*ah{zQicEp1z~2bv*e8s{a{Ghbp+5=Dv{t?TLX4bU?VhvfiYH=noll-^q*-5Sw0_WKmKeP7o8k8Vm0?9Ke$irHfCQst30fD$Agv(3%1|>y3s8FrJACbF9oa-zGKOfe=JdEjcm=LMLT!z9(=&FY$Qw^eDM+n0y&dh1L)qYSMR@R!pcFm#7YgxLO9+FlILSm?GOJRZ@s!KmwO5v9+PVK0etygvdbEs(I>@ki?K9bBHFrjmR*2gCFnDP?S$ee@a20~t%}$UKa=PDKj9@REr3%b{O>h&4eaWxPvo;K2Iaf=o4`{txpXU2cVwO2RS;`!n(z%amt<)4(xhbjhhP<3e2RVfUUqJh6B%KT^E$IRm<}?_m);09epom`xj5T_J$XCC7D<iySUg(pAmgKJhakvl!I}9w>1Wcz3=Fn9u8{H2PWezB5mgtC#Xcj|8at*e82<S)UqHu3`fR<jD7~0fK(=UWdVUlHO;(##a!#TC0xih0Wzm4WZ=0lSCJ@P3PO|l!()i8J|w7bK!CR5;WR}W9+Q&_IifuuN2@l%w*K0s#$J|_>)Z9_pIZPlj=`wJRK_*iO-ZE2do?6@CvA)V|DdkSalzc#d#=cQE{MX}t6<V!+Lv)cw7mzWGbEacf?`f_Q`az+t+D}@RZCB!NWzw$8C5C|;j1Qq~ySwikaNiK{Gn9pdWuT3cUM<U=?3)!{Jb04dgbH?<c2@gOl0}nVFj^7%J8csHguo+*Cx_Qt}#lZd=7+5~q+SY3u8-G#glA5z8$u6TCU=m13>oC(Jwyza&Kvr;;T1{FNlk<2$=gz?je)JjA0rVH^s&?ccU#qAnh?EwpJ24~MKln%fMf(_#@VTT36w?+iDF`X$%n}xJ4XW30qhe$-b}$O{%$buevJ72^dHGT}f++8%tmGa9g#w^z0z<OhDB5h6N`~nZIh)Nt{_lgJG%Qr_IKx&A`I}Xi@*jj8DjTMC2@5DOjBweU79k{<qhMLe^I5M4EB*w+WDb#C%m<qX-w*k{!tHZAxq}Q7$K^osPz{5NXmm&N9sT!`FZm>vgQ&HHV>+cGHowQ-R6Y2PK)4vw@ZmwKL<k|JVvZ<(s_922EiWH!Nk7zd5HwCi^&WHs!im5ydmN^JAp5rg(cmuy^*E6e>n!cvImvJJhkxC7od%KtPzrEWeH*3kN=+_x?rT!zx;UC6bE7ui8E*_N0Oa#HU>I(B;!sb*a%yk70|<JZVJ#6oN*P^<Fz=uXn2}T8?tvhSpZ_|9AQOfQ@-a&nDpEA-Zm3n%9=tMQXkZ)*j<&w-y@As?vasYfq$2qkO+kRk>Hs0W*9`<Pt5RHvS`Nzg#kt_!an4NPX<Xbb$uU+N?+P{}B^W%od{o&fv(eb>n@Q|3Y>m)k*rLSghlmLenEiAlPZt|ifZh%tu#8eVNs1T&=?*I|_^>R}?7|rle{=T|BY{+@Rf-K;iL~te&%di328ZU4%xgOcT3E(UaOq};2qXxvH})ds7~jOkl{ZEsLn9n?fmJ<>Kb$YlE*diaTo|?~j0{=VLrn;3h)#6XA_f8VBv4!tmEOyvZbq$5GoN-4dcG}^qc(M{Vz>nW{D18{W>fa4ws4d;HNU3*$m<?SpwCya=ZZWyPoT<mtq4eIw;;ry;v&n;P2u4SJ;;4Y)6358-fc85cc{Y$DK{n?u+*_mx2^jLQ(3Mh&30MZ1BTbZwn64WjeMOSD^8fb^}<6}Tn7_r+X2cZgL2RS!S%$$^3fUwZw5qr4${=C7)y>tT>5ZE7@qz&b0iYn$Z4~~?W1Cr6VBDlj}`%<oVNNEN#wm_^#!3M?S)aHvJcG95OlkudwNoWQwJpTujt`}g^GOVA@QFa4*ZTvKgU_-MLO!}HMShf7_T<%FY6bD?ja%~_~cTHHLG1MZn5Z|lcUMkR#r^3yJfxGDAAu2ZIl^meA}SV%iRjLhy+s?<%vt1dmC)!k|hKn`_S=2ZNpF(G9e;q3Jy5L?u-?YE$v;w4h|A<LF}?K6bQMIS<+=L)EEOs%uN+Qfu-@JNl_AZZ86V=?31^LA%}X@yA<0nx5Ji%nBg#;QR+C(vgXmzV)%rknR0zQpI&$2y|cBU*#IckCno0o{!Sn5{bqt_bP{4Byk{l`urhf;XMeUyryB!nESQUhiP9E1rG$))K2`Q2?w4Dof$1Mn0fzJ-ODm}7q|xN}todHok9G{30;D^l!@Zbc+S{e{-m)=$k@u;gX~79*WdEsyW_4BxonBT*l#=$#A7;SCxs{YYWU^qap!^)0q}+mC7kV`%`3$E}u<+65x;=pK%-y5iSGz-%0b`{fY#@sXl0Z;peq5W*OQMEMw(8!1rCSxwlT@lT+LWRVUE`<8FB(Q`Gx?!2^1)gVEI~OXY|(`d$rvkz#3S4|qo1x4K0&nZQLi-4N<!8e!bm1(A>M0A8dhLrK!<l;9}LKuub)ZqC=$-pV^?YX`)2``+a(L}YVQT%G}ujY$tXPD4^6K2eklj&?OFxFNSj`jHamX4yT0f-g>)xQyVbEx{itX9!NmOl{7U(6d`KT>e630*(d-6o4-@md2_wn@h0-ddRY5KJ)KzM1AbW0-jG0KQ(Bimp%0?O{JAf>N2m5ix8vPRo8=^*den;ue4K#*8ONPNcm<J}vm7&0SyE8E+PRyAIAr6@j;RqPcNI_6n{_o(TO30|IRWR(wsjF#BIK3#&S%sUz;jPf#Vr2xC=Dl&kr3|Q0T2G~dVn~f8$aS*EQBE$_4fgBWet$~g{ELTsO_P;vDzy@7@!l1VdhjZdbh10dSN|TeVPZkc78SC$$a%u=0*nvwnNG`p_W%ZwO<w7#=}=R9MH~`18zyJ_-l+qoH!x2lUcfHHt?;|QND8+u8y3-Gz*SYSNB|FdTec^MLE+WYjIT=eHlz=f7IZ)YN*_FJ6Rx$C8%)t>%SnCfqgko3X7WkU-;|EFdZYl6Mt8}?i3FxQz-EzK$8ZM+qv#*q=+}omKKUhsO#YU!+K0&OV9b-(t-3W+LwPC6(jm8gSsFSLqi1@7Vd@aT03Ii;H`uq!)TyJr(iZ;!CTz2Pwv21$+aC2JJu}Pf6(kTLrnD78`QLMcO86B~4<?0!`=#yggKazKAM&Gq0w3MX<tw=yLysEkBW@=L$x>N~F1D6LYR%@yeQDL818I;dBj@HQq)Zcn6c`G(q6dXfgSqomE;{12*lvaqoCg__vX>LBjUBQm3qbTAlQmo^XvI1a;0#J~tq(weJZW0k!g3ff&l@=J!S^5MBY~J7<fIxa0{@S=e>Hird_m7VL^{*Nt)NoRDy%3RPC_yc(+eFbzKnQ9&IM$;@Mx5f`KL4fglBhzS@GY?1^DWry;(414On2n7#?BY0@ED3@~;Sb9##Q`*iL?6E+3n7f~4Y00N{ZiEuoV}9$6SaylfMR$pi739wz@$AB<?llvraTY7CqUAvoomme<wWMQA=?gDnNUy=q|7J+lBwjLphL85}lc$JMQCRDGNu1?2^sYRo{{jH!=5YluHI16KQE<kH@X4s-oR9Z)Vt=ZgdH*=G+2Q`LY#mn{W~+BQb2b%4<q4*$RHEC*v*MppsHS0cj#XB=)8F+CFTik>6RqCh=qz-fs(FF{0vk{NylZ>Fq|k-94VudH&xn(sP-;xVldO@<taH~3i*U+HA_i&8Su?h#!zWITC2`P*W<*zYBhnBn5T&4I^2Kh{9jq9X;n<tZ^C?e+m8OT4!a>ttZWnt5Cf$$~<;cw8(UvT();m@Xi36i}HRG*(2`SP9Qk1h1ogtG|=q6L)3h5=j1c4jA>ZkgyD90m|sK=X0ffl}gu#0<lItc7{7K%>Mo#vy|zIQIVW&F&IAt4GL5`TFVf9LuQqRf&-4LEB<RmiUzxaBj>mcm%yZ|9qquM+~|vWPDz{<ME}!@i^u_iI1L)8G2xCDGys%{mqxEc>@>PXmFUO4&NJGQbbSchJY%1;0^kMO1))AFflcsNf_J7tXL1OYqtqCD6|C2>HB{W4SE+S_h~<^8;N(f%=H{8lZglTWITQ^Q^xqJpOI`!#H=0&Kk|Obi@zxNSYo2(w)H7#VNPQYhG}rm~DQIfGnpin)nU0fvXpA*d9g`D3K7_m_qox{J^V^saRT_mhsWLDnT*Bv49*Q39iS(pl_qgsOEFv0>H+sT)5vKz3V2~4ou%K_e`41cOxb=UIx2h=45l((zNvo3BcZM&wJaE=>xGNs{o0LUXrx%awdNq-}Vk?K*C60f>%fZL?AOd?gYSmsJVTjC>r`B>*Eh4vVU!FF57eU$O@qx}8$+UXNO$&<d_376-a+Rj_z(85QldCK7w~Y#d>n@T<;au`Fsq+gp8$qU~0f{$Xp$q*CnrYNdSWI3QdDsZ72nQzstU#Hp6K=;hXh)47nlQP5;$gWt`M|?QgYug}5JHqB);Pmm5U>5$Srn9rlHHFW=DbwQ&TS)orRaWBTeFFH^I+8`v+2G7ZjB3*zRumC?IU!Qfg^lBRLFkM$yRoK$PbA{;WN}UNvnC(k@cq1O%CJNV34KP#Q<_OyDpA#f8_FRdF!t1)XVAm+29`+h)x<oM%tBvsX&vyAMS|CBPt>zy3zLs0If@de6ic`y3e7>k$qzw09fF~-H{|hD6ojAjABg}|C{30vSHZieSVAWo9gO;(L>ELd4W+y2Imj-C$d7-rykQ&?@_HJg2U{H7DCN`El&}p{#H_6sNa!iiqmn*tadOzg$M&3O*@EChJjBaTG5n(cfuuTw)9CKy=h8%QZXK#$wD-f!&4qO%0Nl7dE#&Fw}X&Bpixc%M81r^MkK?NO8#sdSV+jYksBTBJIZpWCm>f8U~j%2`j!*gLYj<onNn~AFjk11_yA~;DRms`%G;bxmYpP7t8&2{#ai85zee<nKzGS4TJ3=tR1uZRl0`^`%l0<MZYG-s%%DQO96YU<m(2pJ0gk^#nW-%_n)H=Va+c7{mjbLd>guXn5BKQXG>DN5QWSjDKu^XEm+gYWCjzgAndHD=MCM4_B8ok|u9q|rh_g1ec7jOfq1Y!lxq^w0x?8I^-D7b%e-0&C2nN}`!A+HDDqzUBTx4tTFb&sx*ju@tF*g2zBQ+!tZ2t0(3pOT1b)L0gng)PJ^i4rYP!W}^6p(<|Zv@nEBHlFvNZKmjPI@JGwBAaf>Mi6^G<M%tbFi`yy*V5AFrOMk26IyhG+*OpRkOr&0yn*V4fDR~U&_nE<bW^%E<#ws3xEsLUG)cOnMdRGy9_r%Zcj#PM4AD9NilPQsBrn?N}7L=Y={ZRz!^It_BJr&^u(_C$F)RO4@z{7Ltqqr9erYk=Xfg<=xApZ8BLPY>lGam+rXkq$|ch_^<~karIsuT=L@%u)_9e3cR$^L;VhdfFP*+rkQ{NWJE6ZzNg~or18lrv`6#9}RRk(#*`+fL(TBVHGE=1n?aIXyf@QwqGd^Buy9Z%h9^*tX^oA+}g3FD6iyHLls4&WR2}qx%&EE7cBn)#g>>$r)^+!-)leo(YZD}Y#xWwg%y1We5C!g5LJB91k!Ay_OljN3~_z%ux^n9Xts(uMl0CpF!05{LDa3rz93i5)tGb!;0UVtxfVRcrs20q4qTD_LiPB%~cIY}Bm*#p(K>_G%b*}s4}k_kvV<!Zw43lxtoU3p~A!#1Imo4aZ=ypJ45zIP5^MjK=1l{g73{Uspah3~Jx1pRwpWsu+Y0xsSPc(?L}`jX5p7b`jia_f4ZNVe|M6YMaG+yU%eCF!3oKHc!x(#iOcGOW2FUBhV7{1(&RZ_^u7q2jET?36MvuY@*!E#BfxHHO4)kwZHXIM`_ROv_6Bj?XI>nhqt^x?M^5=rgduA9%YQ{<z7xe<E4DD9=$}8h~8ezHn(+s_F(H{qtz`&t9FnR1N2!lIntebxmGiNJH}^R_)2HG~6B-2w<4xf>r3G@)9#bZlKtS=(c>TMT7_U=)Y#ix)~EGR1|{~BuclM4C6%{=IX4);iI;GI`Np5h)%t>==}&>Yj{JjV%;p=#XNoQlOAT}aM+BGqIi@WA}DwR+yPAS9WlB4HlsR&`uny#N_l3lF%y<-STr4nL5AfZ^sT{2e`!0|AcI1oSD2K9zuS(0K|boI!-r*U1i!)+#i65DMRaG;clbwXZ-A*Gf&&dqf#ye#L_bqc#zajOkzD{r&4YLGuJ+ch^JJ2&jH@T+lrkUF5yzw2?7`k^Rlr>!*}T!m$P`G?sa89?LTs~3<nOySY#^M-B+V-Osx~Y;;`xq=f;GM?YGTzvu1gQU8ezm`2sX*qQ<Y`<e<|c%yy@Pg$mB(qS11&f?Kbp6qc~$Wn^##~A@bc+6wqxvS0cbx4uURGhKc&D>ln}%K$AV<qdawqAnF>0oY$I~`f#LW+K;I)ceeprXTS&t(;8)y<P}AiQwz#@mdzZF^Nf`Yg9rF)#X=tRT$Ku?$<7B=O1=335E=Nv%Cv8HrYNbOd}B8$@zMfw9sniHdws{IWCjYbul?th0Leespa`v^0&b`%6k-??g22^WTTQHT*>I=SOlrr5$PIdJF$@xSpE^itQJ`;6_St~cR6CsZjSBnJJS&)rSlq%TEblj=6w<LpRE^3EA%Q_yft@&NTF&+v8l<_0M>)Sqv!}*BMEb}muu@MU>8AGDFyxN#1U<1o)S%7aSuK!`Twy`<7g8ObSy!A<X+mX2?tR26$Fhy`ABfN3GfN-v56H9RgT9zqzt!kM&8v!y6>FGX4Q-ZDY6Rf~I8n)reYE+^3&S9?@rMg}n7$}FHlG+n!cw%l5p;jaw_m^Yd9QkIY1qE6>8r$8ykEJ_*1UJs`hra=6PM+K*KooBPNgiQ)5qZgz{WrO8F4=emhSS~-uy^iNg~vN4hdDCzWRvjow7oTz$52F#IR3z+Z!PV*CuOl@O6~EyzA*vL!o>)uRLzZRVv|RDh<Bfj&?yt5e(i(dn2`Z0}l7j1Bx#9^1QF`(r9I}qux<M8#vn?S|)(C-QN2i<Td#CHp^2D=`7W^$7FP}bQIh-B!l3$^{u>zhg}FQB3;*pCX_=AZOvwyVns*b_oZn`W3oNc0JaObTLOPa6!Txpp}_YnxL!%vX%r7m?m71KA2cJKF9=2gY(?MrP^oM25k1<Q^D)J>$+$|FLe2_6>KE{&@UF_FnY$i{$4J#@HKsLgCE_Cbek4KD?LlFP71s>_WIRNv>?lyDeh3gvLnGbz^~#FrjxEOyRO{i~0ig1vd)Xre)Z@&DCv+ohp*0@ijM?pU`Pe5(4qi7juv0`tij3);6FgJhIee#fXQx*VW0=R^gLVlZCu!)x0|H#Xsv`c}Xi~nrlr?bUz|B9KrfbKC<o>U!w8BkA?jF<GQiN0tZSS%~&QMsy=BZ?U+an^Z6tnm|xN#|9#}aVC0n}(DvO^_APRXvEdu5O29g{IN6?UKn89|(oRI7f$pgea88TSMhveT!~^l1LXS=@QW3&XE-t4L%7!nlZnCm}LYfmL9#pi1y=@EB0gNF0*RR~0D3O2AMVs!;SVYN|?TK53x-Y6BG64l&|*8WY0ozj_-L8A+(p>ohxa)~TstBa!Qlo~|=(c(i>boO|+o0<1i5QN2G}dTsUZ9%7W2#qXe-GVbgm^|P|cIkTQYM5rDLvcpk0r7`otzZ=_xCb`1pUxZ`G(j)(@6$bYd;~qtZ!@2C7i(a|~0Zo13_+E~BOxoBkLUbt**}1&PTuNX~?p7pk_jx3aw<5FNkEJ*<W%_!+VK6mq3*?Pe1_d=;9Z2>dmuMO%=yyX1g=fOnICgy|+UfW<zU;f*AEELm+9m|4E~&8>J)*1MVX(=%-c6FV$yaMI-oGWzZLgDxRcu;I@7pTT{&bF+E)oVy83~69_9ly`fQ!S%B!59bf6U`^9`~yhQtn!qzkxg4W|Wp;puvFS=U+8Vp4Z=SSDv+$;P^pDa`{P8Od1(5%DfEI&!Lkqp*XZ`Bb1Bxu$b{HDbB*Al9D%R(}V~LHfE;-KreRWv0Y$#b-$+uXH0_84zPMd-LIkif6}A1dmfwy1>j*~w1aD1R=*DtdgWkB0xbM+tf7BZ{;Y#>DI+YPPu9RRv4XAK;{AlYO@~pI(XpM74A1&*ZP!ZX5K{@q&^J$np$4VSIId~5FP13t-@eL=h9N+}zGC@Mq(csxW;F=Y(y|eV{||pkmZQS3k_9DT5NSU<P;eA7o`@gQT*yU1fUP6ZtOfFLZVcas1GH2jnox-}qcC#_0L+H987&~k*!|#9^6k})^{xY{(Ex%$*>!y+)oQGQ*?OsJwU=ojAi9gFh*r9Vmc+|$+Zws3L3;<uWx8pH==>MK#9Zv;bVGi@2d9*$78w4n+bApC>!>`$&0RqVrUDtbB&EYF4_qu)3}7-5@j*61IhDO`#8P-BZ)Mz;H(L-%XX8oe!T-dpX=9UQ$VaFSdjw`~dYnmZM3W51<-CcRSl1&~U2YKOk|PDG`YTmG;*CiQni1zF2Y;kPMx2Ky5DL-5@y9z2$<o^sG}6HUn;%@kbGqr1xnrrWltWgwpPn5l6l`yo;BE)7arQuOc;~Zp66FKbjJu;ltftLHVVa7#Qe&t4`-P<=Nz&W_^5q-4*eRu3+c-8s<PKY;;XHa1z1LU{4EUVJXa}l8Oq!BuxZEv7RdWc~PVlW@oTs1?PzHBEwJDJ)d31z=kR&);MPc_eB7z#|N<=hFeP9k9H4MOT(yNh<48&DZgSOGk2n&t@ls7Nt1DQC&#2g{@RjDZfszxc3P>o4<hpQT?6+=WySd24jkr<>fNu6nP8gsT4dyNmT@r`D16xr&%p%C<8Tqr6_R0m-A{iSI;5ANjI0ks69Sn&+O3XA;z#!jYP^Q}y4gTqi9jFPtB;|}4fS`SOrY1T4%tHKAjjw@VARm7IDORwIgFXZJ_9a#Ki14$M$TKP*}Xt;0dP8jFtsv!)50NL!AiI=cQ!kE;r>4WB_t-NTq_Vq@Pu#fi7rIB{fSY0A+s`Cr<za*|;DUO;f^rFDY#`YEpA-mMPEaXqQ-(SQZMz4;PhyYTY1QKf@4je5B=pUhg4MsXWtH<}_rdp#*07==kNe;^A5Ztr3S`jrNxzj!|;3O1-_j2sga6l25*0hN+(`o)<xdMdtX^8Tjrz@rA1YVGPuwLPSx=+A?Fw!mEVqh``h8C<R@kAh{-Cieb$Bbcu^9t?JOEMyANk;TWMF;EPp1E<ZFWB0+J;VCtm8`IM2Ml~QzQm|GfVLdK)+VNp+p%n0OpR-d1H(lt@UkNpPIhaCgX(fv<-M2_(%`gaJm9s10E1u>5n@7~72<;vzrtAqvFaG}>jQDku!cn!%K0(O5Jq@D&y2`Hcn<hOw?&P?&Bw7ms$a-nu@|$ZxyvE}1l{p^%cQ|_AfDgO?~5Yh7bz(2U!ZuV&v71SrCorfdG@GaQQXxL;hzZaAPjy+$czeZND!=5tah);p^RmRcweN~U#&h<p30TQ=(Z(}kPT=7MehiXAP(Ph<RbFoLHpv)_WXKhR}bh77eArom@x?EQ<d=t9Bm{<pO3s7>ml2jiX^&9g!W(N|5ji1Kk$Ylp+DG`da#VFc*{<OI{=CJa5m|ds<m<~Wp@U{TGnMB-~5gsgt=4k<xEc&U=k3k2oAy3m2N{0jwqRk;C=-Ji-HJD`9n@!Esq36$;<AuiX%4^Y;PGh{9KbnmJ@n2D`XQTQ*Tg&K+>)HluTz{P>Baw`zGCGU&duB6?wd<@`0a5=En$eNST*uEo7PkqI1#Bcu?&19dwQyPy5b4l;)-6<zMjT-+wmij4`!<kZ}r9FO{(7fGc=Gcqs3i7fSOoj((%EDXCr~5egJL@e8`B2S{d>t<>iJy_&?@yNdc2Bwk)q%II+Zk)nDS9QdDnN(Uc5iqV`PC1a`NCK+Lf0CJ(32M_dlA+>dj@HeEMRE3;)hNwqJq-^AJElRX^o^*S_#ct>8am4bFBkMw|IN=kBu-V)kL0e^ewy+EJxGQUm{sa9=g+Q|HW6sNUJp!EhLZ8M_7Q109N?kV9ZFt@dH@ZBrnorbFd7@ym<%SR>;T`dCbM%^03GPu9@k+9hGO<}`sAnR)X`LjjH3?fZq}Wzt{yt8UE{EyOD(w;G5RffctxMvtzz^V9`3xjzgp;=Rx=hs~gHE=}*%YFsS1)|*K7gTp4*lh$9-yuOr0&ijPTi7c^r(ps%XPWj3}}45T7YJ(0Y`P5xCI6Si$YKX$x!3tOQZ(wf$-~r96h^6sHMkd7(hoBDSw>r<NSBY6*V-m50?nm)V*u%)EJ*%1SeVJG$IPazEgJQ7QG^-Sn>3-kQ(!FVbsN8@t+=F1)@d}1Ua7HcL;;~WGHda3c6iAGAw<%pUaU}d#M639q)WwldaABa>}Zu>piG@oUv9TfoSKICZTb#GfF0jw-~Z&R@H04VUrFT+a^N^jJ5sV6MUM3SB)E+eS-8xGAt7zJcE#i5(JnrlIebd22l&lrll>;T&MB*f|8P+c;5hg!-9w*=#rI$75Ldpd~Wu$0O7bwKiZ396p@$_V<ZXMuu#}M7*W&NT)>MBdJ${Yh$8yLXE49?I1#2aK?(S+<b&e{wY5>(;cgvt9NA(AhT`#7sv1CSu|qv9%@}pZ!-B=T<HOvFa=-RW)^hl+Z>5Y?b}2x@lY&zwdWH>rZ;-%in@lapG>iFU5hOOvau=DTCsB_ETkb0f?V+SN#1R?q%}B)b*!(^MNWK~-Te)bn$*9ceC;r=a2ys#N3Ix#2!kk}QtV=$7?=Bnz0b`WXbxzm?ZJoG<RodG8gA`|iKP^DGVr|^~*B)klx-^>4q`!6VnpWZ;dIei78xaX!a{QQ!v#=}C=+Jc)a#TT-qD`fV-Oy?&fSyb5>DsV;0b;As8oIS@Ymy-L-!rlhr5`=B*PlnGx1cTczd)J_FZ5t=iR_0#IFolPlg}6xCk7z{%}AisAF)Ytj$FfQZmfT<7U*8REi1{JFd9TQfL4I#x>O6H4{0`MZ7Y1lA;3|Cl+pH)%<9@GX)VyCRTsbOTGj{wT1o{RN;4`v&?<?SIE~AIt>Y%4w#&>c_ZlU7cua^xG4n6WMsBk*wo)QtEpWyuuzN~o3Z5r1H2uZiLG4zX?_i`24jwvD!<(}yy@oqQj-C*ns#92ZXjO?iY6)?`0!X6ipgFqpu6j{P{o_ZlJrtNxB>rf36ic&`tWBqnA635P2jAY`K`Af-{v}i^Q=rQY3y^VhE0YK=*h$;l=qxfDm@)J&CS0IhXWi0T&}cXC2P~P(p<-98Q93ZFOv_mgh5Fawjx^fR72HYfz&EU5fLI_v`sVWzxZfLUSIM;jpt=g|)QKC^-DgtFYk-Ik@XRO|R1^{2d=DqK8igyJR|Qwbes@4NVhrk!_i5)MfB<oD+RG|jZk&*9u7F^iw=TZ7?zP6o6MiWtU=#ZUAguaI7TZ3~uDo&5ET7$2Gf=tui$}P!2(3RXix5CYW^aIr7za339AF|F3#H9W;Q-rO0eF|;u7V3$KoJ%&O^@|DE#U3)I~_eR@pE!&P}Pm~pq%U;ROaT7LHEMyO|NKA=jYGn-t@Z?fltoS))wj#ynKAkC+tKDp8UWT@4z*xB~v1Q6PEuc5B!Q(gmpDy6v~3Yi~$x9vypFa=<Pp1(Njm!IjvMcY)X(@&YEyi0jdueqgvp9$`_PLKdCb<p(hFI7o-rZZ7O;c?md|EsQ$7hK=vR$rcsDai3*6auwkJ>9+tuz>I(@eoGX`PP6n(%UmX$CoHSXUup>glOR`~wbjjG)$0CHyEF#$ZVg&uwP}K^UM6Z0a|I;qR>THepb!>#;qvf>rXw&gWf(I%983QU)fyV*jq8{3=k1n*^S--n1d6%6SK{s8Pb=%ZWRPqsLTZufXmLd)5hOgJ<cffpV=x6(<$zBGjs9)W%Fl%lPBIfcPErh^_@5Z=+YB84(gIUVOJ2<usR+hf5G4$jirbP%SDuD&_XPeQFX23AzIhP}u;(0<*E*aCf)Q208z9Ja804=5+4;TTeO3Rz1uJdx1hUDha7%;L3tbt`RwjMD{b+xcKw6^-)CPiR$4?ycAWs9@Gi*t}1pQS!hE-%U!Fks7!aL!n|e9n{`I@?GpMkB01w$sPJ@?b^xSrd$hT(R)<(8gd40=viqF+nN*s{+>%DE&YzwW8^J?*Qlv>nxPfcFfREQOB<cGpjyJ$ulBDHCAFtzKzdnk)H1#)gJ-<JlhOof2XP!G#Cg3yZ-TslrUcG1#TPJ*u`it=mPaQO`#N-dZg!i;lNg-m=M|%%Zr&Gz5vq_Su(^bfU3;)vJ&q(aE2+K3>H`_0QA!Gcm)atIxd)-(Z3C72-@;bFvpcK3Y|iN@*fV}#_5=Z)@w1UB=Z8qZEpvDKdPMf0uA|~B7`NwJ#QKhMZOYOgF&^*bc%Kbn<(oXReO(jlYyG)9HL8ga+iRccz9YM*+1BCMum+LTe8d|wCYqZFf>0IwItNQX8)P{;Nt@m&{*kxAThjX#gPMEAl3dz(n#!E^9jy#9@Pb9c)ENLt}|zO{L(?6gkUW}k#F0&{6t+MKqE?{0~zXH@xv;VIc?zvR73jad;`q0V5-Yv6b4ADwq%5G@?=3&#(>;xi+Rs@e-y8^+lmuRQvN*0np#9{3TT9b5ntvlT}U<|xYi@OW*F1p!o3@AD+lxwib($6RT7~{?Q3uy4cq)=cvu`XK6>=eR|Z_%n2g_dW6P1yA6OAtq+1i}y~bn4#G9@SHwH?=Lj(_469`hmdZI8DTsd5XzOeR}C>Eu2=#-|4pDcdSNI2pMxDxCc0b6o?Y(uIJ!P3}rEYm!>8l>Ih9BZ87YHo%j$aU|k*iZc>Gjie;F>yT2c6zHf?qd09e&h_K4cV`zlpBH^+J2eOw1yj>EdzUtHP3!G0_XgK1tRak*j!Ef*(65IxL3kOOt0t^sp+k57p2KjRI6vugcNkE`wC_8-Meir+7U9d)k0}bOZ*vC;c`L%72uQ!t|59Nk>}JoGPIa8P#{eSyLjl)(<@1vGZwPqgL{DtGfH6%&P#>-)h>}dB$Cu0Z7l+31?b8w+VeHa1P<^p(3>|LY<Th;n{OU1iJg9;R*!$_ncxj2l?p{EpLhiS4iP?9AEF_b-NpS70;vHVo3VLnF@c!})<e_YdTLBb*gBPW<R{iQb;gBe2;?Qb3&$i*0`k+incbl9O<#W1&IwUzTa7)5;@J#)t+U)|<;Yjb^kewW|Fk+83kiJ4bcDbtxPnY~CKuJVk^vN6bPLW({Y|+Pk?Sy9_tGjT5uE6T|2~t2vcbk5XuO8oge+?YTymhzb}USqE_Gt^T|ZRafsJHQ&kTt(K*<S+T8Fs2rA!6kSGvad=Y%n+6oO-MeG4?Q;GN=>>|)Fu0ebq`UG_w;V!qAZ!=F%6d<X&&$q>&eFMRDN#0a?G<}{(0H*(Se$L;=mPZMJ4^?u}d_EK>Z073|!%%yp``U_v3V-I)mgdEm4CM-0{qMDfzP7spC;C3{>^^}Mua@iM;ENoM7_~6PzFUDYw-B#$KyFztrH{ZabWtvA!pu8z`iQw3jD`c_}X;FW5$qVuj1B26?T@7NuaNBz3;0fJ_JnR&R@BBPUT%(^R0*X&*L-0DzsXWa+MT^%r+J)nEhn+$tjqh=);rc9#cr;97ByiqcxY#A<^dD6JB!?{q10AwKK4iJDx#BFMu0RHw%~PC}<|JqPKU-u?>?pTxF=%_oeF7)7Fs}t$F*l#}X{MgYEYKzVMktWShjr%xaTpGqboi0@W`I_Moqr~Dj?}CV!Iv-9vv0Lo|CDHWb_y!nms*C05>*MZ#%iTwHxMtOD)AIh<`?yjBIN+0-;?x%%#FV;$aH!`Jp1+jFbmoc`7=nNtpbWY!<(QsvyUo0cH^OOv^FjQa<PTDwi9}7CxW_V939T$LBh=7P7%kD{}B(?SJF`>V-V$LZ;~SJo$Z}LEJdWcOB7+EQ&_L)g3!QpcAm4GJz14<waMuYMA@KQLg=;vi6eif9lM_#P+GO8oKFuDapW>GTCRj3FwXs&g*mhbAMWKf4~fNe98VA_Wo^tYXTMVJ57}j0X<C-`oid`GT6h)7^i*Z?2!l-lO${z6tGaSGG#l3lJq^M9Qml#`t8)Q&2-r()$8P`0LArtPINEg8FRiDYl!bLb`>8r*s+C4RjwI5J(R}yf7)Es(xc+LV{3P}!g1~Avd(EcGE_`ZnIM3Cx*pwDxoTW6wPCPHV`kqcRR*7>Hc0P$o7wYz0ciYE~{gP(b?;h^qosq^G-MA>dgX+vO1x15OD~k3;JX&d4AQy)92N|DP6rlT0wNNoh_ig^{0D>oqMK13}YP<&_J2zyY0~jONv4^f5<yLu*aB2r9uXb_bcJW(VyhyYA8L<F1Lh5+H*~_PGn^L<3#=sCwp%+jZD1=6Hkos~^(E|nzza0=>BN789PL&KNfFtp<(;7N?pA&^2nnCLvgC|e}Py_&vG^Z^<L)1#F;v5#EZw5}fgVtAcfJr~rI)&mJCSC6zPhs3Tk~qp0M&qcl0uPLP<PY)9e3mrww3ic`AALh~{s<L3TXG4Q#4pkp2>A|a3uNtdj)7qNKXHV)1j)$oyQLOByR$;@%5_tYY3Ey}nheHS=+~nLT;WnO5m_Xp9+<a;&>s%s#dko*UB!?cUqN?rxMVk+?4iwZ&V2a1K6rk@*&uv;_Uqb?f!CCzye=Y#i~<@Wir`r{84kg;{d(}h&w-Pb5_@|gf1!l{Q(Zfgg!|zIcmqi00KL?kFK0xs>JSj;AEluz2&r!{pa;VjyS^XkQ~Wr6UFYHYc5^?{!kZJDZ(iw|p#`Vr>v)~&YJPOo3_#Cr#p+BL|IcjltNEb*;}|u~ij~c2YCDZnFRh_`zFOB+jgw|tW(1j~8a2Nz(feIo8a+ReKEet-M}tXML4a$HR|cvE0`wUhhjeCYbo54he&$>0P{U+x=C|9~w|oZ;xk0IHv4w17$iyOY1U9Ap5ud^n6?i48XvRt-2f>`T0gKN^k~*cWYa81aE03x>ag{rR%ix!rw;e?iXd1e7J@GE(0uh^WT8fIjWQJ!kL49eMAI5Y?8@ACtDuI3m9D#~gU#F;SAz&$A0r8#bgyoEf-EiL<Ma&E?o-ro2ciq65!wE!CZTJKaeVRAV^MN*5V&*PxkP-!&b~~&m!)tH!DduqS8BN<*PtN?2`KiC>T`qBMhmIk3%%GUfQcz>Z%+-F5NVG~~RxO)*<<>SvC7~%rb?<OKOX;fXldrq}JYK{kmus+MyfoiLWd)sauB}6q2%}lCoj+&9DA6M03Y-<+QqZe?hc>s-10A)(%`3AStFk!r1`R@ZhjJp!w-X0(5$~3&y*`<UR(3k{>&kup%G44lmqchD992PL0mB7}qE8D^`&2ylIUAMJ`}|X*;)f%71~QUMAUyBvfE}W&D#F?jFR8MHrWSTg$%prtzS)#ud-ip+Gk$lfyzf-SfuOwSPx*=App9m%9rct-4nFz<NT7bWd1|5eu;{1>+62N}_s-?828n;uzEF!3GDK?@<q97mN_BFKWu&0(Jxla3wT#j?e_1A!;C(qOJz!fHh)$yN12H2dG*mYma#^*$a<yuuJrIdz|DlRo?g@@B9)E0X8m^c!>`M6ok4f1<YJ|7ZxAy5V2@%yUJ(ElXLa~x;!I<kRw4+5^CLE`ye>E->lr2W>z{~0_GS(6m&)z7`OaJ}|E`sF9(GhcQGlB$7!{}h?wTV<EsDtjPQ^ST<-Z!XQXWoXfL8NbGc^y+;UvbCKVnduDukFnV6CXwgI2WcD>M06TH=mdsR?N0x`>rHf?4zg@_|U6E(*(Fv)QY(8qE;XXg+E#FnzAQg%R;)2N7h>J!tpb9`S8|X`nN#ti+HdO4J?IhEhI6+(|yhgv!OUB8Gw9Toz&wGZyxVBEl|-OR;Zmr3*WtIvld#iG~!A=eLPSik}Id}WGtfx9rHm-OD-s=;D6DTPmXrC0vdwxp_hn?s+ga7mpSW8HLjP67pc#By^7tD=;y!eqk!&W^NDqJm|&o$wa{&X_O{|_CWze_zX;YDO_jsUVj-Y5a}}Q$^Hs6Svh9!xL|bQ~vkny-f#RmQf}qeN9la!?P;)Cch4!74#Xy^qYr8gUBox(rlNJH|#K7u%qWnAfcHYGEA|$8k1)l!bbLoI>s+P@`%5>+ugL_5EV7JOEE&wPw9P=qojJ4!%_F?Ky9?oNRvHV~8)ldI{DL!00XTb@?ng@l4&LF991`fAPL)cH=tYV*Ubo@4Kq9zDm+SJXbw2iPeP8?C%qyWEATY>+yZcX3+hSZ#5MCa0(8%lp_ZV0IqiN`W7WZ#?q<Kqq!YuH68)yp6N>Y;!D5fq)x@+loZgUEv2A}>pTY>vj6(GVX2FgJj4#NY!&nE0|`muQ=n4X7hHEH%~j89@M}z$;3TivpM9ej$YoQ|y(c%0Zr2vD<I!_q#jdUsEnQvE(E38{(GCsP>Ju(lIQGi<|xqUemfn1*g6bg;09g%~|>i)F|5jwpn_^!#nDG7#(R(7y_{fleS;X`$TTQ!wReNNc?X&7aw9dcw}HiAMhL6?O6{?iRL<S-EpC;DcM~~7jbBBSIvOXTvoPIozHEt;Y&#FBKQNd@x&mX)|go&B=-74RllzF*b=QiC60_X+h?JIZx}5!89mH4J?n4@?r#W8B*RyE9o|SphdLj{y#+M|&_&tP%E#jZBR-z1@ON8cgAg_LcASGHaA&@I2`J@IPN8N*=<fuYx;rQoB@G04Z#1o2pr+&zkgPAuvuiQQx$M*Sc0QO0fPqNhe1<HyCBk|;gy)4JW7AkPj3hWCIgqL683rGsYCv32CW)%~*CqSxJ0L0s-J;*6T;S-Z8Fn+pv7k@T2a90zza$DW?m9|n16H2M2U~Aablc?7Q8kepU!Tgu<`c{cD>oD>GLkqeNb36dr!unaV|&H~OKG5jOd+JGVbI1E!)HKct4*Nt@Z}Fo^1Nd)KH}zGz~IwAjgaN|cf7F(ic*G;!v{;wD!a;tH~o2%Bp+a@z1_Xao&4h3zDfY8V6EnWDCGI*9rpswk(b2X!|7b_={OqvHx041lvbOI9xv5b;9Z&7da?yUn~r#U*CDP}KUj@2K=@TV+Dm59>s&AL7r6X{3>Q31a5x<JA{VdL9>=lW`VCxp);%dg51pD2M7v*y4jU>}Qspr`vryvXe4WH=S$vA@9OJP0!;{HwWJNmai2~DI=bIV!>U(C*bXKU!WXbcDG!lJolV!l0kO46WWM(-xy<E=m+~sZSIr5ssq#UlIBeK6}J7<0SmE<(DH8(bBQqWg6Wb;rqIN~G=vpczm+I05VJ}EQ4ii#}6+b!Vg+kq>8eC=Kdg<dCnYXLNuTxP}jrXiWenB=_Q@_^qZ#>Elw6Eq~S^br23)Fi+&SypkH6kIW>jVJz%1w<Cu6Je~GiZc31bcp~LGOjQna+ype*YubQDmpSJ$2pK?6w9~meg7%>QGNTYK$5I9)Ot9I@mX*{eR}$lO#A%aq;s*3g}VO~I01R6A;{)O#($D5v+=*tb|%;1WbO{M>Qon=hT>MUq7z|asgZx0_ooV5@h72XNC?cSMj~>~o({*;A&(djABj-4K_xt;TPTI2{5~JdA(9u5eNGg745B4Lnb&&uk3t1jK->u>njf1m<DwBCS}e(8bis0+z|0b!j?z56<?Xas4aLZcLei+0r;x^xd?&;<??d%eGxzJx`IdS0!VyChDk+>!RY82tQ*oSS5O_4sfgxi;lWmPiy68dgGc;Zv0Jez|4f@^#B!M2yteI<)N<^=f8$)m6GSuLE)D?2y#_s9`a=D40FOrTk`$(Mow7!i#*0m+!jyK^cL`*`_cmLF%S&NuO5Lje_z)dR%2$@g_l*b_hdqEC%8+Dg=@9HS<0u#4WjfXWtK9ylKaXGzdG>PLvKtiA%$lpHtm2_Ud;r<Vk#jPX+2Z80<WK0M<EVM(HHB3F_lseicLP8WWM;Ic?zENZ-Ir<y%WInBGN+1-}Dg1h8GN+6k56U-QDnXyXE*A&y4WD&m#M_Wzb`ITQKrh_0K;0KX{wCwNP9HZBpdNlgGy~Cq(^46`)+IFtn{-^;YkR8Z^09y3?xl0+UYL4Cx}6fCOV#&1!MqB!2+qEfy8j4gfw#a3eU{6d&4@KlpT%@Odw=t+w>2fIIxr&#jp{%G`e35*M7msKBX-GBKFH_7!qjzpbx#%iia<l^w<IIee{5Eua@h)~1V$?d^Db@+0HZ-RfMFWrF6n^X)u*`|sqhglVuS;omz3th=i$>JpP&LeAK#|;`;OVn-|UJmzg<pwQ%{BU=0x)VqJ1+vq|Xx1OeZub<t4&d!&4i3P7X-TCX5yGIEXyiF!l=puh>kpTY3BCuN3hN!WRI^c5>%6MPEe#IJ8n)D+<87L;(5<72wVn#q}jS*Z!<9$yoch&=X8=YlbOgm*dwQ%`nR}gpp7Eul|s@bGTW&vaV7qIDZ((=diGT(&d~Gs_0|fE;+ZXwmO%JvuV8=A4tEp2<7BH8ZZcn#!;chE?tkV`9}a=io$cl%%+d*QWd%-L(&miW@v~ms|QrAxblBwmE~OE)i$4Gs-F{Cicarl#mY^VBVBRVD4fyibBX{StsXSetuMpQkZrL+UG%9}hu+PQ3|C|=iOe2R$<H?xsDpRRePw@m0i55<jH0zMVnQUdAoy!aU_gc!=NMn$WFpI<vr(t^@xQ|!O{0`=JRutbGsLsE`8!^^M)e;=EkWe1m+m{XMF;v)rtJ;vo<D6sUK)|xMYP|gm;Cv87^+!TadARuUHj|={x4(^icA-GAgPiX*wlcC1ZhoCTPg<k190_E(VMBX*2F?Us%ZNl0@+xQmB|kkPj3XFod2oO3DjPBUR^D8kmORs+k&o<0XH7}e_7JnE=R&|h`4H1ic@xWyzIGe*d<`Pi^y;KQ!9izSH$lY>HnUFOAJ08>Sh6$F>tvRxLwlV>Oq3e^AX3u%LOung}PX`4y1VPIut!yTOL!)-HB5++zk3UbXUvzVF|SYea06ah~W@5F+-Ml8mxq_=5v73AXyE`iU}C1yu}_+bC4Q^9nWQAOBG!;rwmpG05-M7DGm{_nhW%?rjM4xxvvs*k_g2J9LG5*MiJ<SwX3U!Bw-0zZ@M!mE_$@?-$KLH@ed#GAIBm~*bzEevSS3js9dX@Jr$=zJ00Kz>*B5Mm%u%omF+Zgu}-!5gjnUp1IDyQnUvb@D@N)E<sU~kEj99!P1UM_96f!@)ca}ggaia$BC@Q`&X%!R={uhe?5!DTCq_o@w4|bpqbt^KsbZ<ADSMa<;bB|&ze@loFIcpOm=yUpLMmc=`}Bq@dS4+)6Ix+-f!{kP@QU>x_^h#|5nf+JrTCp=A{{4=jo{o(`Iiolf>JeANLeNEJ2a@xu_Cn<QKrDMpfT7K4WXK)$WoMjO9oYIFO<WfT(L(`Z>P2gn)5^d>~;;&TVqbM<i05ZL0!xt$0=WCaN~$crY5(tIzHOFlZSS;1qlFe50|qOD3-f!4nT>WH0%9{3pW_U^?EUl=YId^%_ozBU%{rENie;r;6$R9kBk@Lh|S!+AYf{%Wu}FDabKJOL3a$|?N@$h>`qxkg~&q=RQ~DzTD?Faoaym1Cy_-Xf?xg10buFUPB$GtqrK6G1Nt)H*vQ*+hlksN4Ny80f7wZxbhL2NTeU&tN0&k{%^D=c*%SeE{`{%)MVs~pDXGlU4tije<X0HGKA&j@PUT1dqH9GaJ`~2S-FPp3^c-Dl20~YgEujuto?+ZNk;kw?tp6WgxG}Si$IWgx<A>Vgpo!cBDKKh$Qw%BSo977@0bk5~xsVe7|3MKrvH&1boupj8!gy(Y3133SK16iS3SidNe8%y7VrGND50&(K3zo=KU;+|goZyBqY}opS8Y_NM#<^Mmbs*UUAnY`*0QNA#<I;X16LQmF-$UFFxzO7jB!$X2Baz;R6youx=^QflcmA9(iolarpDZuRJ1R-y`RyA0C3Hhn%%&V{X+a7VkMX?UraS}jbPA>`vTVeAFUstyW1{@yT@SFV9a)m}cYm3Pqv<yAY+jO=?}EDza4}K#tP^lJx+jnf!8RzH{*Dn0SVmv1vTRmRZcTv(H4Cb)xAqz_qJrfD*d4=X8jVE%He%4{!h9wKDsH+>I=V87WDcrFD!}p~QpdrTvlgPs1G0Ww^o>`)AhtvsNB(04MplBV>9L101vquz6Ep$v5YsUn*P}!d@8QzAzcNDHVY1H3tZTB>l<(aU`!FUAAXq@mB5jun&W;>;kf+bo5i{k2$Y@kTi4C#ptB5rrnHT-joOg|9EC(#uGRgc*wGNz(6oREN&dKA<ufbxMQ)l`^D;OXzdeu)@pcff5_69htiT=Jt9yBjH=TJ&at6;~ej5}CbnD}k7)7{_&JTig@$qagOXzl#lW<-a~Hxvb}^Ep=7UNt!55H=+VM$cAYf%W<m6t*#JnBENGwBUvZmoholZ87}G35IJ2_^NlEDug#-KEpPI*sx)cuv4?IO($%hh-c*3hz=BcU-3*#a~obIktSn{Mz5`YDigX42t^2$g9|e}!eC<w_t7)Y0I<)6R0tab;%tz20lhNRILo%7H=(6DEV(hoz<$a~x?B+QdzU(VMZIBl^yO8M;!i(=q@@At5`M;d_`7$%O~QyM&hFjV_J6XBNOGlGh)Me)Ad}Eg@7t=TTqa*>GEYXsooh^!rFZ|7pfIiw(HzM$!+DAa3PCt^E-Ga4&+KAVmTwN7nt?Vx3jt}l2*yYt(l)a}us*ji;;#8A%2C(Z95m4?f$T@f^jQejl$nUnqqVxT4jmj}?65p+CwkCWFXk{tgh?W0cR`k6Kb2-ksV)uFxEml9y0&Rd`a}?At04L^HI#gk;SnUUVNbO>MF@xft&zc+_KY&r7N)@<8c|2eYgEoN-P8{7YaHrG9P~!djLNSZ6%Vh^8LkgrRs?F~!AFwk7cSefX2`7T8Hmt3iQ>GA1O#sini|YM&YK?GX1?VpA|u-ZMBg;n{f%}RzeL!}=4c$EMV@5G;eI_;T?5B$MnnKiAIy!h<u|aNIv95+#)j7-qF2pHae%mZ_+e(-ML*Y7Z!V_~>Y|^ZK6H`552DOk1X@*rJ2)UqHEjS45D*MNfWA4TKHk=vR!pns<6F$F$oiqa@9BcBP&{);-mUEJ-kH){(x%Es(FFm7uwbzRhy%m}GvYS7N#jCe)HZz|ZZBXkDE?wFQpQ1Ah;bY$Up@uP(C``>VuO7<tBnxi;@<1#;3Ge<7+{vuwKp5fWa8vWEvQ08%uzRL%Flm>!&R!ZzFMhsKiKdSviKIcW^{Hb%SDg0o4@^;qT%5<7h6XkztU+~Ir?E19mf`I4y~-14|^5NAKpb6k1P*ma6Rts<O<!f5AxyRVFB|Pikba0!j2dW27@5+_|{73GdO)$;p@MA8hQ9#8BT>?kj|T&3!BS8M_R#w2DVr%EBZDuQMnwH`|d5>dCKoec~iSHv7mUB_w~e50sGr0QQnQjA@z(e-@gfW$!tatsy<zQYbJQzOJfq+CCz{t_%mqDTH-to+{N>7X+R_fExFQl>27-O5z+^Jk|xt(MJQ>5r^c+dE~er2@%QdV1Qi@v+vfPi{Dms&wqvbK+G!<qB7FQOtqU^U3O`{+B(31kCGaQS{qTKMK%ihis7SQqIJ~9_zC(%FKs@j!f}?N5t<U*#X_lvAF)HGUNULZ^!XmdN9eHSLsmcJ{%VipVS0)qq8OO1>?^!gbnnhE*&{A`>WrE!aWwNvhS`1vrNpOGwiHNrnfWw=61y~VII7SDFLV_`8GMVXOx>#LN;S_CMifKW(S`t4^8uI*ufe~?8Ry3sC*y3T))?WeQO23dAFm9SmF2C55rGbGUn%{%)#aLg*iJS<6e=ihGD$w+YHp!n-(x*;>gVQbo4jz8hp?jli@oJn3u$4C>F37)_w%A&Rj|vj_cY@*_a%|aW=X-Rc1gDbj{pM+EesJ@3*1Zg>9x(>R5?BCzxt*Rio#1e}r^l^ux-n#x3dE#J>R_x|%)Asfrpe)v;P6yP5mb2uJ^VR%4z#9yO}A=>RP9tMrU!^A|90FChoP930@MNtU^rU&@8!dPkI>cas}jl2_d2Uw_zC61r~qrE&hwdg_-x;+A0rE1<#hA8d}|*{NS#Vc<Y9btK6UtHg*3j473dymfN;wG`68Q$u+atj_3d-Ew4v6<4H8N9Y9XCZVV#vDbQGhWI_pd}cr^dhPWNVXNB!N2j-jPr0lo<(tv!{@$yfuPvN_tWjk`8{Z$$;zz<T6t@D2JtG|)HFm^D%rYMhaXj4Zsz7>URlrG)2nGuHOjWQEbfs)fl1hm67rp;HNgK&A6NaC8mu(L4SBr|rtIx<7O-kx&J<6oKX6{G&=Mo$aAXK#oKtQKM^4g>9^jNnODJz)42NAp(S6*P)_9fUEG(6%h<XH(gMxMYOP>D2c-8cWyiDixGaqIH_~m-fi7EvIqPHkFmPHk1Rxw_*W03{0IYl31y_zKDWYj<ozSool5Er|Iog-9iL(uql1>ZWAQ+Djjh?W#nvyKoD)u4-Mh8%QSKAEx5otj<k_J^*CdN|$7YPv&G+!%ZR^It(INaOYm8A!@Rd6QPB^8b^tqb3m=BdVfCCP{2m^Gxfoq!aR={QJ?YLKf2NVp5G)(t#Iv2oz1L^|Ded^Gw!`QHA$A17q!hc)ov`&<Dg0F#bcR)b6ljp#|5GCFK8{R6=2%M3^7!?-e0z>4zgf>>E@I_hQeD3(el53I_FqP@u$5?&Z=b(j8eyz@@q|ZrIY81c`77%{A+e+tKIO}tS%Yb5XlS_;2`R`%R`YpXi2)#cxeAXMBw&$hbd{X+OfY*FR`A>iW7#1E44p5lDI;7K`+NV`MV6E`0&nBa^R7RHy43a0|JD;v2eYqb0S|@ev($%-n5Ua=5GD<n2Tg*yJnb}S>Z>W_Wi4h4Sm9=@|Ba{z%H@_-nd`W?=v5SjmZO;pSFggTtFE1dWZ2Oa~Y}>K+L)j1?m37X4_%c50Dx;IrN(M)GRPgB7wJjE7X`hQ`+n;nPShST6O4Eex(?v5dFohZGnGXUZ1X|kQ^SxbApb8htzY}x1j7Vz7$=FYR5c*wCwWrpj!RovF{1kI)lI~OO)N_C6!PHMv(>mwd2%|SDE9>ZtYIPPZgw4{~7&5iid%Aq2Y1@<*7SBgk<5%h}-6KPTwJ^$u&j9C>7A&Fd>Y12e5mt$9Xz;dgW!nl{v<~ZIS<qp>Oq2A~$M(5>Ffxw+4JUKTbF!5ZY9VxRBKo5~Z9}b3^Ww9KSL0Lp=kDBkM|X*bkO>KmIIRBCc@ueS6{rMCJi@O&_OK=qX@ybBhcP~_upxa9JvwR~n-RK2T;L4;rb;H2F*4X_W8Ew)c!PwqN+ORTqQFq8v{QQgX(yC4(pVqeAiOVtaDYU<hs*k=jSgkMm9(p+?h(F6+CL$zuvI8)of5LFv?Ya-Uo>GQKYvp`6L5i_SbBlNDV@$Zt(?xNPwLU;P-)`g`PWn~{N53^iH_g8@=Pe9ps?^=q%5hGP|k0jXb!9M|NowkMYHeQLT}9DurZwx1DL6q*<uqiOg|J#Ys{5RiQXo|Q7EaKqAtauD2i%bJ!l@Ldw4Txss{_3V3th@4$-}o{0^hNifQ<+#us;QCGlu3ScHbd%^cAx>zNV~&$|p`HDfft4n<LvqtX37X>c1%H{B$o2gL382xX$@1?fR@HuW;hWe=GQbS)!W=I0v2a#HA_adeRBtVT#z$nE|iACZ$TUUdY=T;uZ~>qW^3@pLP4ZbwfK7U7)GTXj)Gz0y<>LJ!UDsndKv%6soUd0mAn42%r)T;j6Rb+=;EEXLl`_Gn=A1UBQTT_$R3b($b3=kac*v+Gh9F?07Fg(^+-;2shk4~Ks7MW`q2j<J2tr2o23O9%mYWAW*Rmg6`vQfC+Q>8N}+J5C%N1f1*K2OYE}$i*Ouk{Pj<!5h3%*kIrF!*6qT9kc@q)LVj%mLD}LO@{Lu#b-+aMsOaP%EVHns}Y*4ueqWO2;2J6_bl`iPH?!f<$`y2xtaU9edreNg9L{}y^%YsPm>=R;=n@?U&3HGAWpTpP=!?OMmQP`M=NMpY(62DW=mHfr0VznR8$l3m7bCDbgT^r#svf;+y$J@bfz_XUX3jB+PFyh;9tzn+$wWv)fy|oozP>fk;bAe`c>7#i)k9d4-5$7C<zb8z-UV4-US#LX~87Hp~5We3G1ehQis;>b19*RC%hI9hzSN|Tb~=3jmzVADij!*^<ehrR(p|al-n4kAt>!e7`!g-!6X4zRaG_AJaA&Kd46K9d3<`_<b2h>s`weZru{S65o8|N7;x&JnpcNdZUoie27^#S10h^j0%kH9xY4j`c-d=j16qum+XZ5IBKl4U>&7PTLBi%XreYD53{Re)^)P&<h4P6|E{F1UFfPRP+a?$g6&0^59uL|AhQX}K_eE;S0=gQFjYfCH<B*BNJ9n3%^KT8RE_$$rt#&cDqoUpWAftigD3)52ss)&SFw-~VKLo~lR|@1oN1FEFp*(n03?Em)+O+Z42@dy45D*vl?!9l_{-ql}ZEuc-4`&>0KQIXQCOA|W0pkG@Rj8&~p`8lVnpv87k`{ZP#BYtpk+d>6H}P9DV=x4HLFbg?kZ?Pwrn*9FMGkR$mpz`$fQzH(7Gxjq8d6o&=Qbw4tb%f$hMo03vdV=-tqKA?t;>UHnxvzEor=ckzF#@`cg?-Gs@fs1Y1dTvdGw&$QB??!D$5;wy94i53SjW2D>MR<i_3csguB)svWQ!gWYoQMtDg5txuBNd5YmG4A`H&7<Z$8bc%0*V(a5Ma-lS1=-mfbM8xK71N^icnpjg_7P>ASmM?+&{qpBD;%>s&D4Qhi)cT!p7^R;Tv@7MQs{JIwh@?w@y1Ub&bh=H@-D~eTBMKNAq?MGktQQ>{OdFyV8I=h<co+rBJ|N2k!=h4P2?}HxOnw$D`ay`E2i`I{Z@BQoY^Rw1DTQ|nfbNKSiM*m)-7F88ZQ=hdDvDS;zBdV!MQLgiD_1c*@+>USvNzyHcaw8?dxsSKd8|SBmg@u&CANvuV4ac=;=~}#JAB3%)jOn2FB9Nr$k9Gz{IwU%j;jlYr8u4_|a-63!VmXZ0ZHDo7C$YPh9u-PGeT~ki=$ooz<EcB+tVcvR@_9e2^+AWk_>tIJzgOO)Y~nu^5fRm8RaBJ()3n5MIl}n7XUidq!ch2OPo!bzf!0oQ(Ar^y-Z+3f$(iucx1@B<4z7cHX?F>v_1>-C)v&~jFWYDvb6#9r)aT;j8TGVB+q$e5BKmS$x+ja}_3MqLrN?vaWg5D7=b0P%g9rk`4=NJT0}3cM2+I3i&-BYU)*2kWq0nd?)3l*Tz0n?!q^h;1P3q{H)_qr}`4P7nBL|u_VJN037UPF_V}ruN;aF~mWn+0*EEeY%blFhd6-6;O7vW%k-dHyDrq70JLyHGf5}OqPYub7~O2agYa^4qI#&sO$!4H9~C(_1@-KE%phO;gNJl@3C&~PyK1McA>u2Wq{qpwCgTvZY4YA%xtMmz63UtQz9?fAqoZJ)CQ%f@1H9s)x9jn=cSL(ZAT61vvRK)>mil5qI@5plqS8G3Z8$LG*T&Z`dP_Z&iYF38<E=t|Lg{pdfs7CEg#Cq_ph{`sKy*8N}IGiNEIc^w8-(#Sp@WCt484&!v*poeq$(T5*=(8Fy#)a&&5;FHnI=`Nx)CBxG6+j^#BaaKq=ZOknDxns6ktdNIWR}XVxO&yNIcJ&jhKXeGQ%s!?Qos2QE@2uNBo~nbh#(oO1tPnQ}+hULeQ{(ESKVR+PJ`v2@A$81$Lb=X#{vI)0x31;xWLtDLDFl5*$e;`Jl<aaN8a~92>S1wsLD+K9ARNlC2&Fse`i&kvARZ9juyN_P?v*h^V(*c(-i19X>VSA;z>2CJs#ppX(@%+vBS|E9p4-aEc<y(NIC|2VGiLc%yjLB<aC8y(jG~(yPZL|u&9G{!t=m*lrm>)?^q1*5+khUUFaRJPl8xlycr={mfgX7ulwrtH3lK$!qotrcg;fyCP@;$eL<j~31`q@R00mV^lw+D(E#5D`UW2a#UZ*x-dm`fnk4;3`U#w7&36cDv^-KISm55YG9^;wT#yI!AMe{3}oxoM^@2%`eT1e^SXb4?GA&>mjY-T|`cbo~bCZ`&I3`Iv?E(9{9#~Kuq?~m2oN`7kc9$|EM6V_iSh>5`&J9^m#bzo9ZXy;o!b`7hEZ!lgl17>o`R<1Qe_eSE1mrz!jP=GA%xiWW(`@_I%Z;QH_Z68%vK>9ACt0<|cwf+ksIlU9;^eurjRvxtebv$sg`rOopv_i*A3P41Hm5&42*Y!lF$Do)eF{!@3CH$GR0KbvY2LQ+En4`Pkxy5!8t=HC%0p|D+N6x0F&z(G4Z?F}2!f;W3i!e_#B!ALXuOil@f(PWrAru1}c{0<)O>}oFnY@EGDnysjY6K{>Z*PX5(b=@K9HR6_s;2J{QScmE@rF7@R8d?3<ryhM0z-3=;DvdOh3PP95j+<`VSqHJ_clT-wFkwkQSxnTF5*jRSC~tsUv7gsbZ;#?8##V{s8QgG$#2(!|5L(m6q7^M@C5RbfJts5I*x`P%~>KVlXR{PD5O#%tQY4<)t^1@%ZnC0oIU~*Cv=PrlmzvD|Ixp&Q?zrKC$4)U9G@V31-f{;Pd??3d@fWuLq{F~6#LPHjg%GAT3MI^tsW}}(FCmKf*a?eAn8OrTFs7I=(Cy2?cM1p2V4h*96Zau>%?SNv_Er7iEiFqp|4xmGUL&20w!(IDPG#1pWs}a;yQPgMo24*9F|P{x@@V$`#NhkZgbkY&WKENP)i9}lpbla1{H7P8NFN#Dm2*Y=*5N*JHXLO$8MilOR9-yJr)mX5KWYI#Q0<VDjI}{tO=N3PSb*#C_FEG-2@j*H~3B&*_#ykC{?uJ(|i3rSk>sQlJQb*Yz2kO>(62xkXO{)9;|9{ttMl({cJVXN_M3fO~zZVp;urCaS-!QwbGZsqno57erg`smeR*D!-z*2xmxju%J&GMl{`pkNi^R?Y?AE!F0z+G>IK^#D)8C2Zgw^?wI`z9N5aUqNX9Pw5{4NT*F2uPc=M8PXM<nh`j`r^mee6v{G>|9ZubsH9k$K+DVPgdmmGx3{?Wh{mlBHaiYf!WOiKAuHB}P-GFZj$XUF?c=jRDf3#6wfK@89iAg)r`<M<#^HI2Wc-;uzuyUsgGE?GIZ8TZDlSR@Ylh@jW>Pbk%y7-{Dk*s@TwklCxp2oXE-tF`zvSn#99$Kefz7Ik%LHEbnvc90-a?xfRlLUgtT(ql0t3yl3+=}U+btmz5X;QwX78DdvkpPkWY3G82B)hGkHGVSE$!WerB;qc)buFG>VhDCQ}qm53{7&MhQ0jjO7U56%3s`>>smF%0R;B<-4UU){YU=0>sMoe7x3LjAhNhw1bYA*i;W`D0zatS~sr!j;SWjhI7%N|`ChYlZO!PlVkg!Gsf*)b{~$1$EuPtB7#9b~kr(G+mcj8T@1^`q>A?<Hy0&peOqH%-CJi9KnZtkqJ6_DU#GxnGV}WLA=~S7t3xrg^dymmtWV1P{c4NOHiBqR-pFg-ed7hxD&-G<Z+RLxOwM&!(%4AvlZ*t{HHow$=_AD`(J-R*T&pA%;qr#n{+0pH*P^vN!Bt<RH%d8Ud%Ej99HGZTkN!&R&pi6m}SoCoq|#Yu@-tL51zgw_pp_buW1QRE5Y$Fg=c03kcUAxC(8|VG+O(G1+ix`outF6Hy0@gre|`!?DyZI5M5tjO8_Gp*~7x$`vEw5+fvxSsu<C>v0i~mhL{*bdh>#sXhXO3uMs)&|8Q6@+sub`9r_i6{TNzH|1JmLf>fhrbO+aN^psbxUUF5-&$<nl?JE`BM7Ptb`b=uJz+*;2P5Fcqx@#$MF+MY%gSA=2-+@pU=}#CA|bVbQtfrVqlp+qu0)h1m5kORIP!Hu!4<vN-op=u(-k4pid|Z_UP;S_CW;Q3)HxJI6dJ}uteJd}B&OA({wehMND?F$oNVBLAv{MHH+c~Au|l}9xH}-#-Wk`{;DvJO2_ouG*b%3I+Gedo$S=kl-P!`C%p%*h0=6bV?E)NwgK(y~TXVcISwQ7LKa6e{*eE{cJ1RH30l$WFQF%azt8=o*_?MHPX*vL*G;ruytW-Vo!{Sn?BVD)rbX+?_GLqKVbU(+cGj%)=zp1o>m%gOL=wQjWocX^nR@%jXlYyq|6@;JTo($A98{rUeua=j?vhCz}%sQvDqlwOK{!9SqkcSiL+6=xf#@#UiAcP8J4cGCanfANH0hFa&v&U2*Jox4&3eLd~+uFd~3IR9nT^T3t1s8tLqk|nrHO$G13#fh#vBMhsk|G9bgngv6*sHQ~LPQadZnZe(%M~w<=S%1^29nVL1kLIQJ3MnJ^ve%E3V;;4RXNXNMgnb;ja}R^Vj$VJ7h^YzqG^f0%*CQ-zrqsvO=>0)m1298eqW$d{=wp=9thoG5noeq=}KUdE^I2xQ@cu)9X6bb_)`A)yN<KaFRBCIYeiQq1f9xOeksBiY5#B-up?*@sVd~ErKlYAp8#0QMgi9)gsMShHcD!!5t04xoM5}$!rE;-sG+J6+>!SxhsHF~ctqCE{goNPVVOA*Ea&60ncXn^i9HDh(mg)y22fHJ_PO0-b0PFk8J`gbx$*JoReuts<n+{qH+BG>vr5#+_v-qfJOOORk+p(+X9^{6<^O6Fs`8=k3C{bbFPMgaW!JPDqnZUQ@<_CWkc%=AtOFC&>Bqh$`U3h2GzHf=heXRcEtrUt*+AV29OxUR>GH2rkdAxfW7-&QDD*rfEuAOPao$!U6l6GH1PQXv4shx^SL2;zdyrLGOthNMm{7$HE3;@cU||+J*Ehh|0#^g3v@3GAi>n*)MlSx<nMk1-*r)cvPVB^+)Jb4_bl~@9<h=4mA;O3lz5crp6?};p0jnPX0*b?!wUu-OBvq@^mWl!-a09yt?Pxw14G=7w<-MLLmxoIK>JXH)mr)*wMB%DBSk|La+p;NcmQi$4Yiry0B)8>s#0yP0osAyYE|sxT&A0g6=3qgCtu3RUSUED@%=53D#d!$IJ$SBz=C|~4P|8&G_7Qs`zyJ*Mdqbw9AN~#p7jaHoErN8N!T)9r_EPw%Ny(sRGK^{lv3bnP6+t**DmG)uqe*u)+0xs|4`?6yAZ3sP_fcej^3w?3Vu+tK+^kV*hG;kXeg2Y*lpS=Yt)d*tV!A72?Hh!neX0C!A+}Q0#nSh@gnK%dz{<Mc`to2%>nyTmP+|pgRSr9CL-f*kSw1Izwn^!($l!AmjiJ3IV`Dieks59_Wc12#=L#S1+}5Av{B~J7niBhR2WJ-plCIB8J-ewcMlP+J$PNk2XCzJgTRLp*>q2;*h5F8v9iMdRMMxdDDnj8C8^_emj(E$>H6?*A4r7H9R@xKZg9tZ@DD*#PCG`3RdF{b9v*4QB;rr|lLGiBjdsMrjzz)-`QPR{e1Yh^)ojCY)%g~oKxfxze%lb^XmUA*&*Dl!>W3&Tl>k-LDM}<5F9tiXZcRl2fwioVh@vRE<KSFkFi%UbJ+b4stlU><cl@j8s9RSPh6iiu#-AqTWu=oKAcP11RE<z@YD`8?0FgT&Lfgjmnqu19xQOlu4B8z1<-9-KGaHZLYZWG@7*MAYEY~GI8X8@XBSKLr|q*v#1=)2gPHi_TG2Co@@AYNExAT!mfdj_n-jS2t!iNBLEiFT|&=gn350cvB{gjc;C0nS09GlRKZ`cP!euxw&~(xa_XR@4zXpaUytL9t*hb`Dy;5-w&lW)PRT;;UNN2K8ToO4T0jY-pOvnDRJtSu`yWh=B%TgRkVEt{Y4r$8>E?PzMoq?O7-#6h1Xxm6wJ#xYuXt-*loWy-=Yy)Q)JN>3HO$Onh9RnM*Ee8=P{W`noJ7eKiU$%K<zHu?b6ZRasKo@xmVbaKDAU%lyQTFpA6XsCq`Rv?8~)K!9nj-2t<kjfYNf7cTM+mxFziU#y<$D=F+ICD0rn@<>I>2@Cw6^Vycm58pz+ogCSsrSbim$mX5vO@#EKmMzeA<A`grm;(_g1pxl&<bSJ~Kup!U&e%~<?pWi>r>zhsiW-Q_B*>5;Qi!fMPh-aRN8$>}N9y|!(@fRXVotzTrOjT&!r>naJR)Yvl-+Ry8DZxnBt|2^x<HtTMhXX*sHCAl(V{JVBg`>)7jR;)bp$4ST%tg&+rtyf4hGy43DUZ(yIigIdG-DMa%e!wMW(1TOkfJu<RPaE=RO~2W4dBfVWVYhUIRfaeNYfI6@`o70Bk8oSZ2GI(;y{!NddVeFIS&dnnsU;+I-iB)i0)U<0x{&Bwdi<hC5Rc#jOp8*Xmt*s|5LhRvEfV^qJiH-;e;rxWF`J3ru<-?yvisErd6z?P>xI)%Op1dpL3au5-(Lsh)tq`RvVRjaMD$Ml%zS3fR&r;q(Q13B(k52|OOljT-xkoNZXV-aY&+g3WI=y1b=Gk1rMEwh;mYYO%MDQ3e9uuWJHn><eV&9|wG>6`=}mNv32x@etDkXG4ru45*|)H!pbZ33|h{OvAW9B@=49N>K4IN*eLzIKPFi3ff(DX~lK*OpjQ0Puv<d1R!xKLQwd-XtY-lENTbn-FP>5NrLN;aJsAvYhnAbdm3X_oZy778j|;^!obpABZGlAU=9yNe;~Q0^asRUC(q#G`p^lQqeCmSYRN+w*n%<_{P398so1Xi`6<!TRct=k9ot|!5VWaTjiU+LJgsr}Wz>T>iDjV-vw|4{Ii8X5Hq)>-1MYxxaf_y1Zy3EAis7ulm;}I)@)nSbDn^N-WljTNay~SySv`gUL(HDTv-~Vn#Kftc1=miX*HhV6aSYyJ{b+T*_poBTkq@gFCle`^oEwJtBxm9<ElJM&m`?h-SNI}+)R!f3C%E$F+&<!hHIwCz>`MO%el6tgf6{4}etOw%cL2GD<%;KQiV<brC<i0JqJyHWaH6ZOapJdfoEg`_j!k6dS<xH8R*IoR*w=caZX!##n36Rthuc4CWa@O3)X9lnW*O(sN>Q9u#9<oL1$~<b7CwVH&P_O%(6yVynHwAD@`&%^Q~@8+7N}xDiL$7}^v8MW%<kx_rZW+CcC2=yh^o-pNF?i{(wVN_;#Kf_4Bic&LS-a6lMp*NSK039p1{(X8z2p@(Ah4q%XJ=&Ei<t2t@Clz$I87oAX=VKeR698HD#I7wv=bO#;{M6XLb9|a_yD1QB50)GSltEgzitAFtr^=g4?ABHmimRfDxE9uAf(h0NHfI4(Lgfw0)MIr$f&k5m+PJ0;0Ye45ZwdNr4AI<{2GW_ui7Ok(H(XK`S~QE3$~zl%)3AH=lWg@qB{Is9OjFWZvVRgYp4w=Ejviy2U3hay<NfA*#&4T2w}bIgMj)rF;}75Ftw>RbOLrtcRoLhev5uD#Y$mBDlFaa)HOP;<qVOEs9&Hq+Avou3{82NN6|MQmkZKl@X1_s0+$G`t!t_p$<2ounJOfz%i{4h{4Pnt*Bg<qh#seaTFe>@36_AaKXA&CPwKn#QY=(maukKFvhEE;|N@1{(SPp8z$!*stGAMR0hH>D@R)wRv{f$5#X3tdOoZ7m-=k%NC`@7YK)k(Ao%Q!S>E0l>_cNv&E5AJ^S>TNRjc|{4!EEIF3uqZD)LDeTr(*f`3J-8NYEmlVzk3*!5r!gT8o!DZH3fQ7o2f-lUXQH2}_d#aUYJBXu`4a2Pu8O;sJQ3?siY2o>gKcIya$(=*0kQ_WK7(SP!2t7_KNv3+ufvmg#i-aR(=<&5461f}-qd7Fjrt+RDDeO4JBUSmhAw`y2|1SnEEfx5@nn?G%LrG1yaN5jJ$ju#LCDFgNTbxgo`iV@P(yZ8uKd5!W|Dh}B|U4e^4XU7uEjSMV_psv2+M2vC<EvBJZ=xrn=xvu`UE*IM4>$smh~?uMYUYGK>939Gy<AZV6_&xoyASZ%puO_{2KH^+$`XFysMTJ;P>C={|GgyCOJKO7G%S(~s^ki?T2)^NEIOuLH9paet94~<LJB>F#Nkm<hRnl5X0BOW_&yF-tM6cx&}VSk3T%_matx3h=I(q^_TaDIY4A%?kx<8-a(6yXd73({}gQ$hC5IN+jlR|1I@WR~rvNI3Oy7;#4qO1xY6Y)gu^0DA@yCUF=sRA{|_bd;vJmdgS~x#mr#Y|;GO0y_>dA`)|ubI4+M1KowGTaprxgCBtU6SO=jzEexp5JPJj1FTinItGlsQ(Rw3NXhn69csOWI1a^(SWy3Ul{Y}pLrl{f>}B(B(N#A4imhDeQo|P`>!IeC16g{jrLmBSI3r+ukv*Mn=GfBf3|0XaoWT*Qr0Ws#4(iY2ElyNes3;1Xpz&(1oMo$_e~%XlbmTeD>P~#)PQ^(wbNeJdVw&AkhYIfL<l<*?d$NYGX=jI5iMamtRVa$O6NGT^A5_5awqzUs<0`dYBH>}<x=20;+9JK;KdH>r1iP6#-bn3@Kw<S<KM=J&u~nApCWvGM7d3uHSw>=^1)`?J{;~qO`Zdy}MgLSQmV5&sOJ>=p?M3v;A=;Fm6*t{FWnkQRBXhAwjJ=&b-a)xOGtlI5@Ze;5G~M|tTiJ6nqur$Un272+@?P<iWM&0+v4|{j(^O}TTT@gi?phI?*2AW5KUxpvb&Qkm*dWc6E|BP!wS&#c$Axvwr!{iE0D@-Z!Q=#JQwXfb%6MDIfw1Akb9FK({4#Q#bI{DE8?7~){+a@2Kn1#BOdKNPeo>;omLJsWAaK1gBb5*1C80XMuv|Q>&G4*jZO?s}3bPGn{tiFX3xCdwYz}th({ADv#p!us63voxg4vpvF9BbCtr=Y)hjJm3@9ZRXCbqYa)4&2%v{N6=s2Xqq3*ES&hY^3pJv<(}8H&`W+iPovNQx!E5K;^Ib$XYf$&`cVw?n;&9XqD)ioohHbRA(}3-R^=<aVF4H7#B-`3LbrCT|vr%ASr6f`BWBro+T&%h|GF@3WJQaisnwEqU}lnOi`qtRW$5N#(V<$zYgMxfE$sULobxEGn!Ackv6omWt3;npf$43R1BWE9_hF_K4!$cAr$uTykah7Ie3fby_9-$Mz^v`VS$<MjnXI`)*q-XGH)WL8ILKa0a}bhTZ}mHF3(&N=sEx_OL_{?3}wVs>9n6F>ZRTrVGZG3$J|NHWd&ziO>qXxB5{#KqvzF{nNNa%eu`qjAr!g2VmR~lJnL<AL)9E8a$p;k6daLJ5+0SVF3Wz8?J==<$j=Hlc8e{m>pxAtQxa)kZ2&m-sm;|_J@}(B#S3!WjqO@1j@xXh9y(SG<Dm2htN3`960ExS!{eGL9W=*+SwkiTO%HZXRU?$v58S7E`7g{yy}qWCun;y^TpPxsU?%^d%8X;sC3Zj;?XQ9<P`-;IBxEi+*T-<puk=@wg6iMKZgnZn8H+jV@W+1JM9KC!Q%cPe)QLX$NMe}l7wWdktp(n^9r5xe&>rVKYgsr6)NyJ=r}JoMDD$tE}I^g{2RmFKFgx}M@1WmrHjvJ*)?Hxxg^_Unlo9P#Sh%2H)&ljL);8FL9;@^6+D|slGEEOwoaMSi@Q=k_>46uFx*1rl1Qw8f+V?J6kOKY<WwatY0tmoGpRC*O3A$qcXe{aoM547XVY!-p?qH}X1UW$26K6vR#uN-@Jiu-Tu~RyYcZJ4D}(UOhmaynCP1DaSDD_duCAMNQvS4BMoAlvOEO;jF*(vVmKyX!2PU%UK@2*iy!+pUPckEvk|Kqf$6GLqjsyMM+dLf<X8=zi4`^c+7BE`b7%qa?Qz>KVC)G<y@5r#Uj-Y%Si;<Enn78hdtjK1Y+w9!n26(X%mw#?eCo}@^M5g8UG8)g=0dveZom2R{M~aBv8qhbT7#g^r^=~+TL=(Kt(JdeG-;<pfA?Yl=8JBgVh{y|#o*BPEY$I{C9G3csN{c1)DzeP0f`=Ct!VQfn{j+a-=Jn2#2n=@N2K+@O4zh=6FHNj;3|~|?l!8EM2t&7GO+)P+rI^$7GdYD^kB@EwE#nV_$w~8k>VG1(vG&po-0wB)M#yqJCj}W|{SO4}4UZ}GuiqI0ZP4%B;hbWoy}{gJj4JF?0j}=Y`I^XFh*M~4=?hb6<7A2Dx*5=8Y@xAb3$Hl(;%{8-fO|VD02BmvnWIncsG2!ed%L`}Uq0SHNbOQQGD+&9{HHL|CAxkuG{L{t>W$>L^?s%YTw38VE1S3)4TL*)*eZ7P4za|skRHd%fH-w}A696*hBVG0iBvD;`~&**h9B}DaF8o!{WaGqT^1?yeQq*ITK2-pl@N(*TKo4x+`ba&&1aH=(~|mThSM(dFH&K~!8MOE=>=kV?;+w;#Z||lU(Q{{^Mr}>M|k}~WrtKuLCl+P>xOcBy{Tq2g1WDU#C!79VJ=0Tu-0)VjE9>~F=C3>rh6~V7O{GrJoxHBF#3z>%>VvHgXSHq%RYs~e&#d0!VHTJRdauojw-|1EvYfXKd>iVai^UJ;Z~^2__2FGw8pGU7{MdI6nvD*uEI+NW`wMSA8D8-aL%0O@26rMCpSyV;r(}ZU$QQ5oLENhcex~t23StO*xsNUGON}q&Qi4b1v^~0p@J(-9hr%iV+=W-=M+M1u>8GTQ-0(S2zh1S^<TD&S}V4uW@cX+$@ruz7~a8qbPH{uyt)rl7)E$Pvo+ydVEVD?g#>5bIWq(BP8!fp#6~0Tj!gjbjfClU?WjzUs~)Y`HFZj@G!EsEWHg;v=Pn9);kL4PZ;T$40_ys0P3j`DKwP)PToAY^52A=lJ_~}YwzAPbAKZ4QnQ)mcK+J*E>f&atn5Rj%EG=2g=-m9X<LSDm%|{!IHDs%eFET>omj))_%dx;+%~aSZYdxA^9Y)Surg}3)dcYWC^FwMSuY1vUu_~(q$%ZhgT}}7VJzEEY8&BX$*>wZGd<#dRhaEY%+~o5O)g^S;n1}^yf(~2R5~Uz#9*I-;wE*hvHVxNbnu6|=$MDDo!6aOXQQZ{btmKg@l;a5l@|VmO;7E*Gfn~-|{i)ovFJfq=8@YD!awk&O{LK6fkpI_{j|SXiXHm8Xrbs3OLUuLz7d40oXf2?K3qwx!b3LyB;N$Cz>Yosik+sOFMHo|8xbt>D&dCc2!ij1pP5|$_AjFzE3-wCv)Fg!7Z>htIl}2Qwe&*tX0dw;q_8^<EbVKNn02(yQ4E7v`>?OjvA%e=&uvznmco{O`MUpX}3iSyH3P`WTE2f+M#N1vWjFzI9!fUsj^(P8#-3@C2%r=&1^CZ#WjBK0t*}gHGonxs-+$qtn(;J-dy_qD(wq)_r5m~*5uQO3?x3pI2RLFU_C;%nO<9L9)tio|FK5c1B`3&2Pr#37dt!aJlODDC)DwA+Z4mn&xeS?#sI#B)`syIRL(|XsL#+FOiffap8NnxzC`QX@O@<8~LA9R%S-fsKF)hR0YNEHp#oEc#|7P444+({q9<tkxaujX6tMEx7xiNK(=J!XOjg~kCyhBtA#fog+P+uR<Nk%;mDlY0`y01K@i#rFwrAMG6MOtT|EBJRVdhAZCC)Alm}RCrH_@$sm?Cnew*GujIdQ4Vr#-i~lb?Hpvy_en=PAZEzsw|U_lbCt3t<960Y5Ks!Lp)1X=-&-0snxm$#52q~WuuFQ76)*t4Q=V(fQ#7&dLribx%=JJ7hTdC`g{chHP?G;83Cs=xH6~?iQ~Sr*9{BqLZ;qhY$V0vYO`ocid61`s&M`lmG}P1WBmQfjNll#?1O*5XzmFgr1^vN)hT_Rp3zF8A2Q?jm&V81zU+V6e;Xgif6QM(vQ^bb^D28;;PPk=3InOaOH1eDM5S}6TF6UfOFcB;^hQvp|Wt0(rJqu{Wst`*n8LFee(*%@70Pl21buS<D$}Ydi7gCLY(*6YbuFOG+8ZpqC=@u)l<<_!}I_WAsAUQXE1qW?-<R`@0JxYK}frqk?3c?yWo9ynz%|gV<!X4=W{y<E;sJfgc6jieDFAb|0=<}3B64!2RBu|W533=mIR|bA<orF;OHStB)reV}nG)t@kDWERt%gszO=>kA`KVYRDpo23GC0<J_YvE#+)Orb5L~S!5({fG%=Dq$=Un&>S@3f#$&-cG$8iO}-8pDugRd-308oQ<OS~ztw<}4{zipL;uT-72{^o^299CWm4#t?8R;q>(}vZ&Kay=Pgm!!WJlqM}su@0H>A%m2r7xFcl?_vQ;s+r|#>W(Px$v1nH8q}Ure8dO56a&CEBnRE%m>MeS-owCfgK-!$&7u!z4H__l<(+uM@mj@rf@&c?Bxyf}Q?xBE4JQD@kYSTk&AK!UN^P|WW0@yDHbs$}g;Wvp$KK}D4tD4axu_<tMx<6_6$k4*L%;}Y-vL%!hPaAceS&^!VeIE7swJME*=6|lB)&OIsZ=J?e4YZOdd-hER^$aK4&4ERgWO5lg@5P5KGm_q)&s_g<_vW*k0SIypOxh_Wq-pgE81>YT707df1aP;!UH`QzpUv*FT(X{>2_Ve<)4z+@+BZiT0VjupdOfR<F!;{(vFg(Q)}^g3J2dSu9Z`%&9igIjCi_ZLo(EK@cz`EdlFC~Hf>NzDL;0Mn`-aavd30ll(;zqmpum~rj}ugwt<rB=qm&LJ$Th!$GBqDzhYjkbbH-7ob0FI`BL4=QD<x;UKt0-iJ(zSMG1_&OQEz?RifI}=3qDLPWZTkLD$^sC?p+&m?vvHwl{IqOW4i}>PmeoZSuPQ=;~>ioi%ELo;$buLj+IOzpizu<ph??uk==P^m7zT%f|v?KX_yKz&jPNUAhcWY_sIf`4X!VxM)<{szXEW1`4evbm1IK3Mo-J6Uq?3yI3LImK8iUy<~Kki7kXvAAGIi^7B&hLll3Y-;dV}46c?dm;?{>nk2*qZ<TfAW%E5tTYxaxX%T%sCc4ZQ!P86=(LHiQnOz}S&+2Uxt(KX;o;O^@2W-nmv&&0gHG%YSb?twmDh6g4iY186=*pwuyg5d?oWt(6NP%(U?vPSD8Y{Ca=m{Zm|;#Z<9Itg1m5Pv8=39I;qUU~0iM`ItI3Dh&f<V++tKjo_EW4~nHRlZ3z&U2icOf&Nx;pt7qWkiZjKG|59s$z$_lhIP+X>c;jVWq0Go7&4!g8aheQYA->4U48%pgkes9gwcQqHmuFbh-T0(WM+`bd?S}#}R$t63HmEDWmP&P8Iia6pg@H-2;>NG>oXRR&B(eTlDW=yM6pctqx>AcY9Lu?PUt(1&#ku$bY1ckK)`Rm25|{t5Vrk6Y-34B@_{N%>&=@_-Pxk)AV(YajhA-U6w`h#Dzj)AQMetO<q<CXEDPsmP=^iEgwA94TeD%$^IoWJvk-y!hteO8!&*%gMdS!xxHM!%sU+|(7@;ty(tEVP^8mUU!pDlJU_$XV35Ze12PgX*TI1I?Sq9X=!w1AT1{-YI}{YWdD@QHoVbc%DOE5m#nuMnfvaZvBsMOFA4J$j$Cw|U?rcZW-^<l#asfc^@|C6>EbDcJ`n~ZgK)Y6d%<osPx#iM2w*Ut73paMYlFwm;<^-gf9s&xxNHL+E)xCWU!$AT=bj}4Kubu`?r6Q*!ks1P3cjRHukID5e{q`>js%*smF^gZ0{NT%D1*Gx7&FH#R1Y~;!@jBOw*kElIdn!!s_)+?|gHQaHQ3pCBp;?x(Xj82+*hDw9kM0zn1qY&L3X_3fCYMOaAOU!wWJ(7S#&CmV2UJ?n=V3VaFmlmj<V@`INpJuN*p5Wv-P#9Ze>mxCSOd=jb}vOFBCXzIOd&59OO%t$ji4YcRaX-oCI<WeHo#+nO((m29qSRC4e|}qfV=csaK`wt!67nagG=21B|?56ECBbW62589;2}0>LNve*fye}U;dT9!=P!ei6Ac{k$yOvuz@66g(dX!0%xvdij#{V;fTE1{WZF5|Gvpztjd>3BC;cjhBPVdBh(if|=y4!-E$V(<Ye}G9&CW>ro|-4VI&yf3Zru+_O7U){*gL(Hp&YbHi~h!&qJmpH{&RllF+1k7HJYmpT2|O}_1gofqV8f15~B+Vm9w%Er08?abJ5@&0{tKGPJ?NB*>}JoE-kMwXZ%tQUg%ov066m-jZMEMR@4e@e(Hm*H@cbDILmix6sd;Pv~4zAJuh*zrkph-K-JoISbg(bYW<)a2jI58D)zbFNR`jGq)8T3gS>^Kl#T49RTrLAUMzWFT0L4ZExruQ>{Jvym@FUIC$4mlzd42(HR&kbUYYBVm@xv$M?xvQL-D-2tv10!RXDGA;b-5WISsJ+E7!HiZAok4d5F-k(5QyZ`3&?$_;tXqdj7vToIiM-L^;_&b~THcV~=|wi8<mMEYOcGRyQWM+5H1>8gQj!D>}47M-?TEl%HDyksxd4t3z2snO6ghi7u~_Tb9O=Ft2quouR0tC$+wd5_=h)6P&-(g!=9MvMYG$11fP3+do{ID=)5P=ot?r?&U<*qSYyD?QuEk9r@x0Hs5%8jkZ!OEh+zKYDdE&#gJf7VMSEV#O<2qy*5%ewU0uYW|x)Y1qscuGhftIVj-NcyXwxlVJ9(+fMW6-K)%D4dIS*W{6BVv`xG+a8D~FIAJf7ZdKO??5d?$vqrVwY@D1FMWR})I4?Lo(BY-v(OtK7B0BOULlFJM`iyA(BIc{NB6RO9?NZwojX)J!#_Rl{-5Vq>dWKcClgZJY}_Cz5u{?;{tw4HQ|u>hL8+Z;D)D@3c3yZG;N`to@&lz&fKf)tYOWE>|+N}zSCJ@{$fWtQt%NO;w3VS?ouZt!@P<SZ%e<N2o7F4{^D<>-^XV9_Nx=I+WI@cyyjqFGIUo|)RIF3`(V4#{FlLRL3`<Wb|{K~w(@riK;bryOFT)~N{B>>?I@{A}3?Bk~}{p!vJ_Y_{yoW_>2)HCs?7`6E^CIS^DFyR8;Bz=-GvY=>}D`2nmkfF`fitl;I}?lHGG`-xfqu2%Ez-81OVluZIny|bcSNuKVF3StMc^SULq!}>t;nq#IE*^jZX!`X$QrNoUJjtuXfZ9W|ij8422e7+>5=Wwp7QyO;?gV{eGj`tLemomrML!lynQO7PBCGTT1-m_aSZ23#sfIOdf_5y6nCqk71KrIG(pqsR`>!p=Dy(_3Wgjdp{>CbTyn2$1_dHm52L<!8ky&)})&AC@a$~?@+74XVyP@JQm@B@6Jm%kIaN1(_72Sw%WFaI<Upq8~8eJ@|8pwV@VcsE9H%n>=WuQ?wrb)Wbe@I>#va~bT<OX-ccknlv8%QcAz4t_+OM7W`$Omy5Lr(n|o4hc3T`phaG*goP!hAJZp^e`QD4di&micwISpv7(I{lA+D2A=XESOtO>Us9t2RqcgGF|;1+yeBIRbSA;<*Fb8DNpE(d-~4s5ga*Nw*=Km-9d(vt+1e>}1|U`hp<h+sew;sO$|^^w@&E~egvfrEVvx<7j`D^<N*n*<ydU4+yue*Pf|&XbV-a-3Ty}kL#Z{!Ry6_*AF`wor3hz~nf)lRN5C`U~<J=+?{eOz;vGgJJVcE5=R763s1)di@(wV-k%aLUMh@JV_pDzibsi&$oM1iCBoTcVuuO()tWNG=Q1l5lC{A@k?4EQ8s@0~EdWxgMM0c3qv$n4}n2xEq%(?9s7$OU$>>7_<;`&+4$GVP@`16puQRcJu0zSJ_(N*bh3G&kRSj^E54>wUn)81X@J?5v!yo*+s7P$g;VA+r|y)`4VI1KX7}<REWxd6g@h8UESUZD5RO#*q|rp2LEItuBab73E?PBcc&Ir;XcNBQ=GtbYzg^Vx92Q%J`k)K(1u*JQI@hw<&;@TlI5Z8}N*<nn%qw#k!A$tVs){{MKI#wh9PmV*}$(KYkV}_$h)a15|`yW7Q@Ov8UqOp)QITb^;!K15~02X;Lsho)!t;$GC`2z21of3CtqzrjaaDrFVSlI3jgn{8^2Z9zR!w3qj@k98@-yinL7n=tDe`dFQWeb*b9<cRR&*FJ+F7nZuV-^9{}~ouH=p&Km3LF}GxoE&<2EaeCltn^Ft_OWT_FxOPojrb31>Fza?JL8U`L^elu)bBdv$JjEgVByr)cuYLKG1>k<jonYlf&&T1Nx%UTuPfi@2`?7xY%Ofq)h|M{Uv@hm*!Or>1{*xEHqdCRSAgGAW5{_p2938L*<d4Vq$B*g>27me2;*u2AS9ef4y378q03rEsLTWUe<YOivl<(gF)TK9RM)+~WLK|SB31mqi!37;)KI1CSBXd-bHxd}A#x}6l>v@xp=0Sw!IXVQv;C10{Nk2q@mN(*O{k?ev5eYMQ4{4ysDu>hi6T}pyp;goZhR3|}=2-eIgCp8pRhj<4(Vviwy>Tz9WHN7zlaYub{yY;Fqxc$%r<x54#1}Uwi+Oww&x1w|`C|8w-`{mPv1xQmz6W=p7NglJN<DpbNv<ur98ht7cHK~oRWfit=P;1+j8o%@Cra&)Uj(X51g6De6D3GV<bX)mis1G+OrE~0mYKMc=tH!+l)Kc^W`|IdT6-PNi_-T_@Mb_eV)kzDL>Crnn({UF3VIZ4QNz1@Ds2#OsGK2r*BmmQWyJqozbIg<r_YjJ7S3y<P4xaeWtBSLxdM3biNpSO1XRzLM{XDHjN^ivadtCk^Z=c%b2)FN8~T_9p8#r??OYVskcL8igyk(a7~)into*?ZY7ixHWB86Hc#&vfRNODos8eYh{xCRgg0gQpPg40fx&pvt$=jzhtB{IC<3^M_(n<gmxIWK+SD^ih;)u{XMdT*QSS7`<x?5_Wus+L)0a6!Q)+x^hOc#KjCU=x#q4vx#7(V$Re4E*sB=Y~#^=;{~`vvX{WY|K?g0N|b)M&bgQ5mkpa*efqOhbgHvskKf2x&f8Udt*LF3!MuOsDEXEzL7r0YdNr*D9Po23EH>Y6l00Dy6Uc;H(}dn6Jk?S}y!f8bGoHf1Mhfpk(NFXF{7x#%C4shB^jFl`cr(<^+`F9nwml!$Rk5sPg)ylc#UeNDq#n&-Bf?5m9uACT*sPBXM=MJQF5mtl?=fa-nKErZ3i+=Y8@fm26oHg7<VBS4*s<k5kMLuTQJF?CuWq>WmvkWVAr68*gV~)8MV)tP4q3Nt#LihsUdlI2i{T3j#sFqQh~I^4E|YgbN`Y^IDcM2A8(fCQ~U(EB+qK6IGl2jG#(09|SV`0un<)Lr;jLT9<syd%qjd<jCoh(#s^k#T;dy+Oc4uY^GKo3oJ-o9+KR2KP<=U2wJjwC4{@!es`~j^&dY1M^FIuY7Q#<I#4bg)ehh^4gR;dqN67}8UX5T=J&CDXspcI>)g8weThUE9-%aVb4;TgB}HMtJi5`LK^<LU*>d~b)pp{p(3{2=gl4Tfp^EkLq}nC;#o94kuc)hQ%aE7Ok?ZwOu65d$Ii%k3$9=_%mR=aw;1T8FZoqfmEkBlSzpA!NB3AcnG5RZkW_<p%s7$bNY?!)$+=ILimSaxwt;eZ>c0CgY?aYEbE@fzpCvrazc<-sL=pAK%-&U#zSzXY$lf2KnCT1MD-MUKCAxZa8ezs-X%Nuo){E3T$@cX$3-FY=NF!XlCF464)9m`2&d`l_x7O6oOZUL^q(dB+pCB%vdI~|eDs+ke{0Ap${I1(Jwy!a%}0$A7%^{PS^MknY`b@fH`3_AYur0uXXJeB@cR}C%^c&mp)!kH%1#<X8QiLYb9&=<jZ-Xcbb16XD+AAo0421QBH09X%oQ4UCJ5R|Q76y(>b&^9GP%AnW{KnAREYH85XebO+r(4x+J8qU`@hB|I%*oSaXSO8t`Of%&M(;T;lQ8H1W7a!%Lv3Qm-(Yo=t+nTaN%tCHnp`rKlB)8}*f=xb=AZ*3M0#X|7q+t*>R^BS`R00x78SfwIdPyXcN=^ua^Kv$(VIDh=HX)2t=nljJmFZuYLjZ~twkI>OO`t1z$$|*@!ADZ!h8K$c$5bvZ0rUrlN-{cgDke?uRrYFtwya~&pN`0qz68Qi$VG)@ft9$M|F$uP8I9<w0mL6M3;9TSdU3bByR`0(zP&65P5|s#S)|HgOyqR4o{=i29#LufI+%z|KGJv?Sm?Ca7sBHd^4mgwtsM@B0Wfz2tWg2@Dthgq@DF)|R03Ca2q>W|A{MGY8fX?W&PW_luEqM0D;3I(J;~1-QtExKO#1uYMY6W`l^ImC;8-MF+;q39)otI#KKe^=Bd|>`io>S$3Huc^ds6}=!vcJ1xbp(faUbT^k<eThH;OiBb8{+!rOJf~JfGqLU_4HKUdsHR{A(oFOsNNYltHlT_pol1Sk-eLoMT&Zfq@j8j7Y_!{=G*FGSpBcn9qs!ip9N_JJb6~5-uX;C4Asv*s??6X!8O@+tX^Ihnq<nlCp1C{f=hHuE*>O%y>$Lw&`pq41<;wXQIM!?htjWIu+qn*1A!7BmU#sLEX{fHG?Lol~d87ymxfRDjsbJ+E4RYGRZ(H^gxm~y)RvaUQ|XkwUq#R>z5n86>DvG|75P4$<py^eG5X!<NZB?ExGfRYXfB-RKY^v{-*D8)Uk7W%4}dO^dBr(ov%fvj3yV-aL)`oQdF65SC-Ts4xX$9E2u|fM*;JNX*MVWWoNsNLV|}L!h!Z)3LdvAdR&|h@ChYKr*l=)VT&m7_(E|#q-G}|v6&=J%452MVpkvuIQ3)Pm)>Z|A%F$tN2xX-Xv-U#9B9XJ42E@-P-7SZqPkc-x*rjQ&-hf;JVP<u#d895cLJrE>4CWd?!M~nd9Z@j4gD?$<@^x`pyy@Mu65$mNP}|iqcvIvOaFk*JvBiiqov(=)x#u%T~X=c`#V26O?_biyXwvnEMRCau9wppWf*Rkp}|+<l@OixuMaOIgX3*Wtz!7Q`~b~d7lcHy16%h=dJ5?&jc|CdtH<Wpg}hdTDb2{l^e&l^D>M+WFv1^J1Xy^4N{DpJv&Waf{WRx7iGBsEN+WcOAL9=EC5{G<ya2o~?ra6Ug8d{(lkV>>kRDzmU)8b?lsMJx`Y`c~#czZ4*xY;;;Y;<pNtW(lF=@gs-3(pE&OZhd)GQiJ8{%pzpp(F%>g6vQQIB<cqy#uDsTHNRi}~*g#?nM<4(@?2Xm{ArIO4M00e4K|^SG=8_(-~fF3(e*UXRA1`!akAUq%COgR+$n63qes%DVjR#xexcVxmCttdNPIR@!zgp!FQ&)M_qBORL)s?)1P%dS%aI4R;FUU8?3noe2{Y&o`f~g|(ha2K}S}`4en*eZ3sV!qmpXI`&aGSaS-2#TG2?I=j|Av}|&g<t=C8M7{^-sz@qE+?Am(i<W_v{dIZyypmyrJdcN~PSk)gyx~C)jtvLRZlN4-fpAoyYzOfq@{TW}os|U0WR9SL3n^deNZK?&4NHA!iZ>$_V-c)QY0i^x*qJ(n_8b0?r!i3PT@yINes0lYBoLS|h;phfXb)9q07V<De(CrCtm~Dvx`a=g{NdvtC{`d~2oRoakqRpeGs>MA(Xd8{To9sChHLtsHnkKAZy({<EbS&crI~n0WeP2+OwtPE3$=x1M`ihcJpB-K3xpYw0uneYR~%Sold%sxkqtD?DHl>F5A)=(FOK8`XM)F5rYu?KSTtPcWZB;%PGEre%~aY(Ea0YY00LTgbEpX=Hi%{_m=7$Ko6wi-NA@K=_&Udl)lri%m82vL>-mI{C6c3uBd?l-gVtrtyA%U9j<cm!<zFN{9;dq;ArNDCDMxIJx*(#)nbyl5x_*fi8EB+GG-26B(Ds_98AoO$s*5l|0U5kOJ<89=*}6$Yxsz_$Tv5+Tfzf=)`=NMvqFZElVgb~e#qJQp8%+IMlX8gl0I)YpEXRe$xI(-6>!WPh>%IWF)cZ2^YRSrUeRno$UG6Gr!ECsV5jO48s9c3ttAzCg&eFs65E%HbH0!!q{2Mgp5>yn~zJI;oiT(;exiyiTH7%9rEK;T)nI|KS%b=<7qM6BQN#_LK&gY_Sezh~tZwbS780ef32j=W2pkqE0KmeRS73OkmYxHKSED|H8k(Fv!Ac(ufZ-C69;xpo%UXoZwJmp6SK(=Tr-dP50b}=udq#eg_({gQxh=xPnE;6K#5Z2Q}*3dZ3=uxh;Hkqnkxw}2v1JKqL`Pw#irW_ShP2;>D&Qpz#EDI6|9_pm5GI<@)-%@euwhTdu89APv#g#Hq&rqmKl1fcQBL$7H_qpX5th3491YW<3&<;79VEC<j45%;Ev;$PRx)EaOAIXqyUq-_IYQV<b$@#@MkxK<vzEWaPnM<WKpBQg!Y;!-xgl)d9F63eyJ~gq3hM7*~Sv5f?olnuvGm>qt*)Z41`amVTNCNeQ7W@7SL!e9egnZcc;8UAj$QB!a{p;MHigfk|su-CN>s&bEODT#h74o3sr7ryr6_6N&iAAYvGb%p8oFT*uMr$<~*^eO^^f$R|Qb)jEkXn$rBs(GL1Oh6^SR~$0!Bp!^dz~4jbsFc4SDl4B2yfdGbRv2Ge9#kyF=Ee$=AW!oYPf42zA;JdN|*IJpr=piz}z+HN$EWnbH}<;cZ$KKaa5o<%{D_M;;g<=K%H!<<W%9g1<dxlW+`A&BeZ*&uq|2a1q+U1(F+vm=6hy^FUf^?B{k?xhn`95R+T!}Lr@!GaV}VI1h~FWojk_TV^)%1qP)YN;&?Kk1ZXI^?HH~-z)_gSbO1Z7EAb$_YBHVM{;)7l?E!^bU0v;u(IMiPiGu<whsAoGog)=RPJLkf$sS<`C0`(j$mk1IW!O0<j;0t&qEf51dh!?>E&h#*;5`XfjJc;luiJZxbsIC>rwtqR^OA;TiFCwu#V-8<I09uRuB-NQdNbY#CEF7bmP4LXzfMQ{XOa)4N-?~;BN;mM3vp*LlBac!?9uIZYsYpA7^(^roq!i!#sa5p;tW=eVmgZU>O@x}J^{v{KDjpbrE>$!9gOEH)t<akPC%GpWm?0sg_3A!h0vSNyIwMNS8RaA45bGw$a>HXlN$z|gLj=EiI$4b7DO#b2cOV8Z(DaWao(cx;3qb3<k)oHKx!hAma1_s@?ht}&n9)9PH25;=KC4Y@2WOD_pyIm)bVO&n8S=TC2F9ycy%Z>GjLcu!WqyC+HMIatXJ%&tf-E>QCC?Q5n$nfiyOBi8X4qfNUVwnH6#j>C8&8ra0xRE!Z2_2W8`a9x=#djvD^X_)>G=t=^W>v)5+&i;e?)2cI)?WqC9J~7%3y+^rb<4t33UaR&6?%8ej6BuLZB?ls7oQQ(j@PiHr1Qg*h@0=a@a`qbHQ{L7qZW31O8Y5Iy-I5@rKE_(An~i2J#uYPGXql=n5LHe{bAYwXA>)-x6GX8mXWah&kP5Elqs)1QpvyaRzjJ?MNWTrO`2fauG~=C%Y>t^O|f`c^SrxKc3EiE0E*=3+Z<%%Nf0*E~zhE1$ik`%w;>MgsB;mClOur#qJYlLt$LeY=ZcoYoR<GiwKF12?#1$-UAE`zlO^@<KMP=8HAzH-KnQ<O+Pu19e7uRHB-Q+;dJS?POVTnHN$IR(wC?I)7(>P9pg;PpM=z*`^Urfk&I|{83?RQsfb^69g=yw`Ar7EfD26(L<PY<{1Q>{$o8>9ALd^Xm{9n-pnYV?w^8?-d{{y7S#42#u||-C6e%#yI_n!3QF+0$$1)dP(lF_q?*=KT8I`dXeB1C`b$Czck94i7d>SjsuifC{M5nnmg)_xJL%FT#(FCxd*`jONqW3Dw$eJ!z)Zk{Y&@aAxw3g@WnuQ<8?ag-M2E?E<c--dUN@FeNTsDl1fTLsWQ0_}h=W6pzNB4)XPzw4K^-dWcB8;fLeZL-h^V6%Sn(ax^?D;>+Bo)HVU$Y3QBn7Cx{O~7qpm*%ZAyJ8P4qy3pw@acHo$@O1y+FEU~(T>FEMWwwHYnLq{m968Kh(>MDK?nPG}CuC$ZGO1AGf-z7?VmDQJr%#x`4Y-)8g|gjro)R4-bZ@T+n`|0XmMll3DZ_8!&nhjs>NRNSk_?(^QV%OEZ=9jVfqT{OMc#@XT|zV#~yyX_iJ7@C1=(7pjM>FChrIJoTnF@Ux&5Krx$Y%HFVB(C2!E4JC;cwGdTVE-JF{*bnDYSrTqemJ6d&uGcSpG_aeUROPlL6LRbI7W8Y#bHPewfLg{MyGDwW$p_jx>40$9wnWD$ZNgegZgFC=0q+rWKsE?1^<d_-40L&mWhIwM0}0Fn<!+yG&Nkz^(Y`cN&(<8j30;A01_p<akRz~^%qa`LR@5WFXv0Z^N#RFWnm;2G$#tC{zoh%+Y7_q{b}cs-}hfwazgpQi$KgISaKRW(DCm)H^!Fj3K1Bf&{_R5mwLQ(#nH^HJdZ{ZnW$Ju>zh#;dzhD3XEF<B)K~E9M>TGh+fS&Niw~FheHJ5@P8-7kchcCy4&Jk5DCc>ITftE4pyN^#h3-pMReKMAwO6SWD&JrTm&cZ@KkG}##7pf`2V}8XwC<O>drE51)ET)#rqU(fe>eQ1Ie^3la_nzt3Zr26kss68QSentloOs6R&30@WrK|h$1Q0(F|c}JG6riP*(75O!8)b3HPDCQM*ZCaRYVrf!Dba>uQc@hu`+zbifkhj^gU^>SmyNdkcww!Yf`Yaw1h2O)d9p|)K7t#cCW?e3AEnhahnEndf{huael`03O`D2e6oIayf-PFnL`fJN=YoKhmIR+BNY2EWAbOQZEi8*kXL^A%Gf>u?%`)ZrA@SPTZ9I;>@1WgB*Ef-&x}x`QH`j*J&$~wo12@_ga)A;;Rjnf(G1QXXC)%T=R0{^oUJWjPSuiNVwTNqIfD}v#8fN07ad*w=Hf7BQPFJiJQo~9S%AX<71*>%DOu{ikxzu+=}A}gMf<$)RsU{Y;*5d&vs!B)bN*+(GlPXqF6!sh+X_+Ao(BknY<cLvcQxi5#mkr_iLur{w(juzT7IOG!DHr_4QYVjzr3YHTkzTNp}>zUo^bjEg5OD=HKFhEVxAP&NVI^mmSD}JjVeS>)a_crltEeguTMU1G+67Sta=L;TMNcvLajSa;151FXST+rQAgY5+0vmLk3w9aO_3wTj-tk30j-AG@q6*9(u2~$5eUl(fHDnC<ADg8HznDt&%@UA>9+NYTsP;91Sy6~-J2lVmCfyl?0>Ma(ufKjK#;(e4(+3+{P!|A54qGXM0n$m*u+1&v&)VTMbn4Bd`^Of10z+i*M)MvU=;tg2Z6WFPU-H{wnZlRKQH+^6w<NVjW(ux^f|OYU?&<X&1sMHRz1O5ea?}wIxR;9g{GHGMu$HtGsy-sEyg=gTZJ&Sdvcir{0B&joZuvE?WIoefjN+x1d!8B)dK7U!x;UTBLq}McIymE8tv~$M9g7M#7#g0!Z87rri*|r7A~%iT{gRp%JE!?WgT--(#qSOsx(ocauxHMQ?lf50u$L8*C5$U6iB<pcGxTB;`VEd@#zvu_Dz_L{E9@Ls{o(dd%t4=*W5<D^ElS28Lu-KmZLH}0}3#(qnd{|6DA8e&lf!e6)Bhif2oL-R?(N55eg1oi#?l{amx)ei@$&#|9aD}QS$&S&_Uq3_}t6`Z~sGeW*SnF=jKH<im|wN%AvMG%36grC7fVLu#41HMDd5c+nL=--S=6_*C!;Cu`jamIk2?ArcV-O6fJ6iuKell&)DHpU8{lYfGjP;3+FYyhl`Sd_y6Q|Lg)0$8@?e<9X0=-QDJkFL*%f+VB!+iMWwI+2guE~KCNy4Oxl;a4c`qGENfJkAbhY2K|V>jZ5f|z0n)NXZsNGjUN5hf5s%TbywcvpTHo475yI1}E}Y3_hfeF$2(zRpbk_YO0`7!Bgo+L$P$3$5?VRcp<*?5>C69ANIJ58&YPg~Bn4LlzEMeS}bkUY-L=l>9y5}k(Q1%TR^J%*4JM+5m@WW)t{Z9wXA*cUsd9t~XS(X;!2|2}>!J>x(!C5OP>^I%F?x8XTFts3FTlYfWzj@l)!p|*__#Dzw6j%r!4ZJozoi<jC=%c^d{K=(+qAly9*m4JLM{bs@i-ClPdvqa%IwrPd;s`zX8F%oz>(^DV4hO-Nlflwm2>QzdtQ1cuQr{4Pyd~GAL=$y=Uo#NZ>q~<Y@V!H#Po}+{MZDs%j;fF&dx6COJASf=s>Vev7-3GlbkY#^gzZ*4!(wqak+(Yf7%9YOMGEgHNMuG-O!m#`l>Ny}C@e$7pilv2boeJtu)rQ@CPLQ%Q$`cB&$4wAFZ(hq#2QgkiVCs6C-zB}$%nx|&TQ^P<V@h?Kntbn#52I*?*{Ckr^W@jO@~bpEyf=VYajGKTyp#F4&|d<c!3<@)qdiL`(q5?Br$>d&@9%`3kXI~S%cA{(DiW@F6=>NXDvhQ<p6BxNCU+nWsr%cbig#z-CVQs#9kGD4Muychx#IY6*A`AC9I+^5VfEor#R(zt7-T_ty8<%{@C|9_6e5cK$|!~{N+?Z<gN^PIacJ?KzFyiL~F$^_GyFcU*W8td6sA0JJ?%r_;?RdE*K#9`dyYrA<`7uKw^d()MBnIS7E97d#xgY!DVO}Ir=!kRM?m#@Q?^Ppn=UY-e6E}zt^&eE`Z8z45ly>71SK5)<^AVZ3PI06vK<9nVMKlwg;5GW_78g%BSIfzsxWRZ=$qUfW1kZJpzt>n73snhhP%^JwH4!ZF6THZM&1En<AaiU63X%N!%31vhd@O&njCkX^5NdMkK(3!wCS|1z3H*q3}4F1!|>XS0|20-r3!J)j&O-sZR6$1PU}wC<EN@;!VQy38$aiPS5ta{-b|ke%k3+CRt*lqi}EA67eiDV7zbw<g$l9YyCe7<%0(Bs^9Skkg{DZPz>$w%36AO1}Zyn0bRSr<-IRci2@TB!tBD*OsLN@)k0yO5z;QcW|Mun++o{@a23!Ie0{lCdp}s@nU2*xiab*&B_t_N2uS=34W4M+%7<i&J8IvY`o94?Yz?d3TK?-ghE3)|Rg%%Z7hesx{chKt)aF|wTlc}ssYuCDwqL%}ip3zp=Emr<IrVZ}BeR?<R`SNji@?mIOh(wvgxelR(Js+oQQHv;*S(20DgpFr%Om}qE{XOQUmj^A<Ik!XMN;Wa$^j?T0@|Iz2mZ6E4`fZ7ZhV0If5#C_z*!_db6pzXccXChk#Hn}1cIJ3dg}~U8<T&B;kG(kX-Covvd?{I<14pKX0F^S#-y0h+^bzdbImSHUx)4e8|>0lBS5{<BF+F5))VpJXLa%&lPbM>d;l!A<9t=-$1>=w{<BG&uwoLurgr>gJjeJ=#oKv!8CV`g%3TeglQa$mHepR(M8U;+_Pif}D)L4UsCEHS3?Qn7#D=P9peAxI{%AqD`P>R1(x+2Y@g)T9!&*%<(omFiuSIj4OYM)Jjo~tQ@~LLzZbCvU{(hFPcbNB;2~xq1;zyzdmTf*vp^bpb;`tM}rB*NLDZd(Gyov0<1VeU6&*PGQO*TzVWEF4$kWGk0WX=tQ5b=podH(<ExZLh8zM{7=!nl8webytisj4RZkV(3B1pYm;52(knREP9?h5VxBOJ$6uUpvN}U`kdc@Bc=}qQVImhT{n)dc5L;dC+!iO)r{4Cs7bH8rCT%t@I>7*xF5s1Y~<>NRZS44nx`iwY@1ES)_tromXGPj$4x7qcboxRq;_NugE}lO74_GFY%p9*lNd@CD_N)#`IXUCa5WLQL5jRT((s2qdbI?Al-lo!!RkH_&FnD6j~3wis+z_)GV}5B>}v*ZJ%D-^7(oc6hJv$Aba}E1^-&FKQv^usKL6VnW$Kc8DC+1-kShyqp%;c{|UXFfLlylN~j~?NAO!eoO`7=h)9>4rlP;t^}jJ@W+fe;_$Ix{&0(a#x}K_<?on7uVnR1vLM5hF0GtWodgI<Igd@;Q!w{nTKQVA{k*d@HQ42)&R*bwWe?eQW(m|TJrhBqR0IcmZ_DH`8dKD|*P_5743Ssz$2C@kLX5T*%%G-!@8z#f0oYrAT5)*c(Uib2CX>d6(+%iCCw)6)ro(rB@zjoFzOEWAzwm$oBWf>ne5qyu6V1w!Uu}AgzOWco*LtoYSVmRbP{B|kRM-6|p-(jzUe29;U&U)S)5CSgXQ_F{ba8>L~m-JSr;`&27yhMD(QxKV%YE?L8p7keLF8N5yf^uK6B<{9;bmdY4ysuON2s-)o(}epQs7ZyDLRF0Fa472HfaTozPlr8Oo-k7?Oiz&rFq*BD!NYs4cE^I=0eQ>r43=*&bhKmgJB)DMokp!Ph?zJcClmJ@V%(AjW5LPUXKE+|ZKPk27@nS;T4`0x9qw`IJYnY+@S(6RKcPKfagnoO1ym3IOD7_dx~w~3^+T6^!nSP!1#;I<HM{kzldY=ftIV6U$jU-(VaXFY(%la~HBh*jW%xW$2t{~u;)Z_%T}Ds8R{HVS_Mv9IA~5X%GBC4-y~SZlm($<a>!8KyghVNZb4T$as7Tl|Qwn}euc+Hgfnv#va*q88kchO2Y;4zdPM*OMBE+J=Wbts}m`q6rZuF>TQC(8fnh54HH<=_RRgr`c2RBW9PR(h3b4FW2;;0}_%C3x$S|r;yH4t2Sj)PrgxuR8YwIGJQ$4(%>U74G^;Rs0)(h71L6klEl0;=DQ6?U`{edv~97igurhDUz%+nv%|V!sB{L3^~}VfRd5vqw?*0H%%nQy8AuhLC5y@M%Od^5J{m=t4A9k|aQG9|?$nUi=6A;xEC33=FO5SZdChG!oR>RE<OJ{weUJDK@foRqTdF+d>rckx>t0uQ|JzNjyCWXr`X^>8`;Z!ym1?qTjg_Gg(4vn@U(DUl^EDz5ePyZ8$Q^d`%0#M~2T|CWaPDTLa|HnyL<GkdqGTR1Xd@sZnVaftr8ns!aI<TA#cj2KC^LU$Zj*#Gn{^CXQ0Bp0LkIvy-EZ07fM111%_cvfAu7;*0{DVkjBGFW?1ZqoW7vKNW~KVy$o_)WKr<bA(5lUb+XdrD<NMj^Lw0353nBB8AXj(A|f!-kNsiAcvrHl3kczKp~I*?o)=-@f%mbrGX|vf-rtWMDv0;Q&h7n*imhWo=<KL+nhBS{#cFiAcPdY&OT40e^a5)y|Auu=6ag0tu$c>nPLw2S>y4FWyhaS+!@K9FI_r?%8xp$$J&?=B`I*hy4q4WNyR2~R0XQtmgqo-7t_^ZahUXj6zX(uVhjEpL1b8CI!fNrbW#4;RBAN4^*~;$f)&zYC}7#kK8?3s<)Gdu?^Fms;yNdc82FME2ZU1J7PRx^-3VQ(eq;bQ1h;LFkXd2ZOc{bc{Quas%>0X1w#+6=f-BhidPmsquTFkn$?z+C?7%%L2a_v4-0mc)4zu6!Ci=|UPsQ}a_`v#-!~ha!n@mc@ChQZD?iV2-#r9`1#T;EzHsA_vGYm=oR7^KgS#U&UHP7RNlwpu0MS%aEWFJ&_#_3O7HCmTEKwksgNM#5DZD|R3T30<|m@Dmxnz9HN1(0$Sc03=7NRmQt(l7Ws?OE&(Rri(i1wN2JAo(3viubXZ#)c{|N~7Ft4-rW$j4c@=%Tdj&r8ah~T^9k=gm&hwdnvs~##Q2JzoQ9{toln?0qHW1MzYO<Xv`Gty>hJ+?IwdB&ic<|dx2?AbxOY(qtlv4!7V52ef6ga;{s3e|L&yq?=eVhdDY1(0t-dBYCz)477&rBT@M=^QVesDM<NvF9R4=$O_itZ!yTeHyJ7b*SH68L+Oz;o?EdoTwq2~{qm+RTbC6kbD=`v1`#6+KVMJ2FF@bhDqRC$7=Yzqw0Ng53CyJx$x!jd#RM!m7tUEn{T!&{xdP$Vz)2NLDFVu+!(lxRItv2E+0uh4obV3gv;^fxC8z6Q^sH{}Ad!A=qx&7pBWY9}!QUcivegP_WWs=IM3*6MAoNtA2^8ekh!!kG70;A`ihg*`&kVfv+&B;BNQKX(KQi>X<6{n!w=27`RE|55>&GG38=%-yNO{p`UQ^od*3O;8xL*CMVI_iAGj~Hm2!bArqY!Dgvv#r&CM7zte5Smj3F$q}9mPffy`W2=gO~a-Hv);$EInOmM8_f<nvIqvY6ae|yvhfg5^eQUZ6ME^fg6E1Mh-XUX1*&95*fdan1}^^T90Zwr2oHp_d=QpeQPG6$KHfuh=2;nn$(fcfRHQFxAVUf!mKiAY!udvVyys3e2XoXQmV-MuOpUSV>cM^LkV(!D_Dh{0bP=TKgw2liLUOUA<<CQMvn}9UiOjsB^E`7nSxdjjVUVC#T0`fM1V^PW%IQfEC<ReER)Wi#Y=<t%+N2{Ie@w8uV5Pa5D4&UpSEP|ByoJRRGQq~c()oM0(|l2`ztnF+7&3l_buvuA*LSal5`CvJwX}1bV5(_m1z`8OD9Snc7`ZhCN|+<NBydw}>Zfqo#r!jt6ylu-#F(@T6gRnIrF9w@ACAeN1OkZNK^aYM-beBw+f;@Rbhb~D)Oz(PKS6R(DoPbT$yG<Xn`<R$!4i*CL^(}BSACsNakf;jmk@~^)F0$U*SvD=QKad+4*&w>sZv96+89tWNU`;pmSF7gVYHy6J^9JEajJ7Ef>Id*hD7BIWh^5v@a^eg9dTmXt_N0}t3KH~B{++S-j=MCnmDa*=B1g3J2E^;@|uejFSCsB%KN<=J}p>GgP6_68uUP}B7J>;EAz$jkt^mQyc+mCVCJdM{Rem&!}o?y4`yRQN=s03MD)f%&me_VoC9b(2ugzkGEND(O=9~YiSjY8;RDafh?ljA!1h0nJ*xK}9we%kz9#C&k2~tnvrQelT+C@X_ko=hhYuUMe6%WGy_hcId2t^4RZm$;s2CxiF^LVvF#6<fOLGH7jlS?DvhZ6x%NV>NI7$Vf>x7mouQG7Lt`k75duanLU(F^->i~xKPDfCoz#jvD$@@=@y8aqnBNz_VGTCTkuk<X=N5R3`qWO*oF_npGhUO%gf6jyS{b{2`#<yJ#KgbV7h#SC79VG=_?L{T^uY$Wp^nK_X*3QPWdfHk08_1Z_+xX?ha1P1FQj>Y?J$6e$4~TL|MLiP}dKtM^a-2#N46*=q>>)cw{KTE!R4hx}I4}W{%dwp$q`jA=v=FGuhZChx#S<BXo=HQdXdqzG_>wW<T*osxMAemERQMKxSVeWM@9}oGTBgu%hR0J}F|Ad(kpcTTQk$9`D?J-P$~YHGiw+u4ch}5ZQcbNv2L?8=8Odi!orfy5#L0_xJkFs)a)jt8Fs}HnbL4}J;0wJZM}zhlTD8YHUfi)Uz`Kdbox#{q1b4CHeKOtX)7j}Km23}Bj!7DM*+h_Ku~UN0SA*iqmJ?TVKBRhj4E$M@B*6I0Akg?$=euV=A>y3~G`(BW?a60Dv*I3%({V$%dK?uz(Y;s4>n}W8_GB*)6}~lpli=a<u0m&sylS%A3REiu@wTCksew-f2#ZP*<&Tmok2m_C(V&63g8%VsS90_b+Gh&ZK)fE;jFN3``mf)kBm$=!Vvog?F;Iyy)u@~*RU$jKKm1C~<wPs+Z6O+7=ID*0+O!ih_xRq;KQzjHbs*~5%cGD5D)+{x9h*0^(a?NnOo3;L6D=T*d|Gj`S@wd;1Y(AY1m{IKYeM0us1v4D%wqRv6s^t(#*yH3%P?}|Yg9DO`!ACSlnozgL_!Qp&j}<Ph2}ypvjvX#suyqA`Ex#-1tNx^5mOgvDK+czM2M+0wMyASgm0}`OvQRo7Oe3&aIkf<J<|a1iO|H`dP`lv>$to|^wfb>s8{KUby2!>VL-T|%Q`kS9e0$$XM+v{syJ^v8MJ5l#B7SMtzK+fJ_Kpn)&;0>bv51*Ve%QS6qTp~O!Mxn$zWCPADEXwFp4ZHn(38LUv$I6MihH0%Cd2N?Uv4HIIW*?l`be%ddUc<X6D^|Vz>Bo8}C6?BSjzlv!+}`<REZ1|L%W@gIbWXomPOb{W&OPmj)jMR>g@0evV1$HzV?+olBl`cclorrk1hRgemQ<$jI^n?x>9m?rfdvo~g!L7Jk76A+6b9OXZNhQC~+d{Uo6E3s%7qal#ltDVa+5pb|LWe=<bI6iSk9p35Ob22zQ;Z*&2tl>~tErfHkoP+aPMSIIbPnfXZ&L=$ri?UL#9--*?*GuZFtmDotK&C2?uzjatn4Oj&AT@H1E*m`jwolY@^b;u8A+44E2V}wQIH?zAtSUk(N2ELNRG6owim(WGM56Lsif1o3tjg$m{al`C}^f~962uB3Rk8EY|8OVqN6oWEGDM%KDC%5?bjb1Amvw!?jGD&;PoK>K71}VdI6zgaKzrk1ZiLnnHZS|<u3w>EhrCPb>FHnOK$XM7-dz%SLBd@O@4p-I8nk!y%mNrK+mgN2xSC9+*$WPw~{BU-yDmV*m!WrHSh}&^L8+7fPmct!%-cNK)ew<qzxL8;U3DsM?)ha6LKx)k(Rup|_yluym+41-?yG-#H&|gw8G;NYzXc(@^Q`Vk4Z6pu%wP<QiZ^lJS+|z=u`q4dMSse=sxhe(#=*FIhLs6Z(KcC>+xVXhQ1uo@rJ3sB3tIC1<2W@U28WqAjr@c<VL89lCh6hv?f@9WZ^1VHAgnQ6Fu93OdL2_XTKZ;R+xR4zN`ub?&&icSbcbep#vAHS3p4AT$H29PTPzpsLqoBv4h6(5&tH07M_W{ZYapkiW(#aE0Q|d_{vEq3bU~V%m2Oe%${;gUH<}xLD>y{_Oh=h_3uz<+*Psk8oF>4m~*B_B7k3T0`^j5D&!yxr`ZBgcbWOrHEn<v6D-w&sJHI-cjLMxo_A&EkjT1B>9h{2ajQXo=cm$Jd`yOmfKDa&#7vLr?W?;!B;4>y-?^$5@`E)@(wZvw0de(#=2pU_)IR4;tQ^J5#Wj8mbV8B;WFThvC;ym3ThkS845_qWm(B$Z5W2O&fiy2U5_ufQLEeP#?D29{R{{x-vYoD<q$8Xt=#K)n@tdj-3o32yix88E)DO*A|7|31!Lxfs2C8@zf)V^efYkzPLZGt@=FSAv_HB1*1$e5uWHxXvZlSt1Soo@k_-_`7F1aUd$d<muPI(oV!Psv80E=yojpx}~76=KwJ^KC^G_4YiK!8|iYtN+AJA<WP`~XagppE!Ps3p6moc3`r>_rapc-x<X3vpoGoANAvMyyXKFm>r;=cTJ{Tk=KSQ?shQZPBJ3{Lu^E%T502DsD4!G6>7(Y_dnH3CT$8pEQ)UWg!B+)ROVVRqdbr9_6J)tg#3OYwY_p9FO8rdVxmo80U7fp$8Id!J7ZeG+)yh^0^S>j}AdPGB&G~0Hu=;L<1D4ME_ppYr<&vIUUi?_37q8$~wRpzJnjH(o^K6bZgHRT=VG_u)b<;|!5^?HJ-Ztw{dSVH$O>*Nj&L(D6W+6${ALFOUF$6h*9yOfP;Nmky0|7_3Er)e+uHDV#Eoa%f5U$H_Q<sE;#ZRp~9ycmTBfL2b-7qKCX=Sjh@gV0MuC}&nSkqcrh#*Iq5EOo?rDqp^K{0Qm(nTz6()OIxXyWVaNHI$+>3yl0qmE~_aAa^n36{_TRrgDdi4xVhQJYljxUKXB@kZ_J$~+z$pd%gnzCCHbTJ|1*rKf+1&$Lxv&5M_fH{y`Zsb{ZT^)pioc%c~M-!g+mcGSc6U^JCB*tjBWQe@!c9Y7o4F(v<(l-aQg*G?IoiNR&jv+w`riyW9DX$|Kl0Uk3lpv6!jVy;lDAs#O?%93E&00qh7d-nayg9~sENNH+|K%?pnsejBz;q%pabIVmg#@*q+l?ZZ(Th$goNGPLvA;wPv_?Vw|*k}Gt<=r&f@h;%MY}0jve$<lKKu04_&GLwr^9JFG*L_Jt#dFXfN=gGtmKVXd#2F8J9^-U{wsWKOlNs9o-bq@iP8VCrW3_gw+iWlsYc<`WDX;B+(^rnma}u?cL4^R_O^d!=<4|(LGzFg$o)@EiqeOCwSxLmcXzw<Kb+4J*Z6^=$(@1Gz<exbIUdvEl*W>;=V03#TOVZbH(4Sk(MytOcns1n_fMCxtn1WqUP-RFZLNPGKY`k->K{H=~ID<bH^xODo7CM>XctLb;7e3}3ftBb?4fUu96L@ztceeQ6wPV!<&!Ytx(W_($Lxas_X>Fr#?Yc}Gx)T?xK7^-49~)>H5F9am8Yu$sGqC)O+l>LnJIM$_0&|qnJt93#U4O-%tr%YI-<B+LC%{e3trA2s-`Xv)Py$S+7)Qvpt60a23eMVg$s+3@Z<N2Lx$Ro7_|eFTIcYeg^%1iwYwNu1tC>rFW_7Qh{WF8P@6VwIx)3z-a2_xhGsIQW?Y>XP8Vn;sIoaRTz!3ExX5YHGoIkB&b;eyx5hg+`L`xu~4B<AT;aFggSf%kRU;qxo>jcyTFNGro0$F5A&?}cq`CI^eRXrr#bp&RFWL2t*t}QIROF9<v&hp9kR%#1q>{NZ!do6FwQyB9{%;@dQ;2D=fegZ1Z7Wn$)J63BKUScbKG}E)UU{+D;%S&d1+>iGq*a}_@a#@n*Krrn~2yOiRPt#B#_h9sBs^wp-e5t*i4M*Csj?dO5E3n1yQewpLNUMDXhqLk)ekjkiA)kvmP1~*kWtVSV>COK71cNi=VbW(|QRNF?^P@NOk5>o2`ExQ^d?fSn!qJUdV@`sRLXXggC~Y?MGQFMuCf^tbVTy!VS;2YgXqg~5tFyYJ+Mu`v&Lu=~Qsz2Qb|xIX=ddQwm=flA<=d?MY@?Z@OTg`-rKot%%8>BJtRZRw@j=`rZiq>YrR(dO6Q_*%yA`SZbC+F5z;Lpb()C~2$VZW^j9oiWUL)aK;p}g}S7|6@*PEc4Pfm8^61+Dx&G14VO}h+pg6M!&GEoZA>#%H>4H7;pF9g_E$<WP14kjVB7?VXW#>e?Q&T@tErQL)h&_6n%{G%9Sk~}gp{cV!6hVP)P34ptV{nqdq|27*2f;6!FcG0@Pjj9iv`HBanvTepNNbH#%eM~H8bCHW{qi=(#9FW?CX$FDO>$lt#&N>MDuarYcF@6DIxc1Z<2<tkbCJ36JAKFOlc>TY=IWg=GyIY4E8(ynbmB6e0)(ye7fBS|cT#tZ_ssYA7>a4iKEU_?pc1a$@{TMh>Z&mmI>XBq~Wu<s^(qB8zXkr7=aSd!0j@-)yizx&izW5{3-54rM355bFuvz17Syvf6j3L!NI&aqkumQ9J?+x2f@>s2`8P$LCZ`K4O19@cn1CK8vC-QT<AU;lXtjsZ2V52~!X~hbL=lL;sRB@jTXByp6s8ta-mSLkX$tqT2y`<PD0qJEJj(-L#E1Fje$+KE6y#wem+Wrwy-!>wb6O>C)qzf)+7j;2<R!jTbOat6<6kuuuiSh1k>uH5ZR{vD~fuPW)q6UBrIOX(}VT$6vviq+c94LX!O@l<II8yTIB;pN%b>>_oB9xlAN(Cp5kg2rr)X?qB(fdV&xGOP21<T~Ezte-T`F04kQk4JTZ52N*pke0fRk<|V-IWA_qb?|G#*a3UG6f3a`N%z=0cEkJzI>8wOxgo<ALo%U=w?Z+jNWK=sw8nxK$L4Xg&xQ&cYQ&Jz=~bVzGZV3i1$Ze1JSJgl*VaIrWSMCen4YZIeZ+i@jKV}f**R?`SlYzoNhM2sGSVH;?<tmn$@m-Liy`Iq`?o*OkmbJJtENr0yYabJ2q^R$9bp<^f_5E*}az5hO-q;C0Bd~Yz7w+@6oe2tDgX%lL0grz1r?#BthM`!H;bJ14-Zvjr9=&;&q+iRzb}tPcMKHDSw>eAqJk;YY|Lfm8r?pg)Q}$j}!BX&@$mVMXsp<3RLIhOM_*mS&ul*E076A=cYZH!<9}?tya%8+-=px%mEoU>E18t3U?E|VSql-bQHIm*z!?%!(g-?X^;Qk75%n>6!QZSYIL}VjeCHTkCd&M-dBe$zd(cqTZ4%|aW~C|+!P(|VcS!0vzj5Ar&I#z5}be-I)uC+PDcX;h{vC1+*M7vf`T&c+U{mnIcK(VPH+d@deP~vVCl2%4;XKQ(nnKzyCjp-%muWIM&1)3*rc@3C;CTtMYOJ~*!1zyB3LX`nh+GAsZmSz^6!NhY|yh4p=J+x5@^{>R>BJ2<m+BKayl3!N-YCz4a@Mz?~DcS3+7+7i>pIw$Qo|}aWl1y6*L}|>cfhwZ%9Ar+=^!Axq*?LXmcMv(drAMuHH;3H!56AbeybA6n^N8+ym;6IxZ_4I5}uqSme<x36<qWr3rROScu^joz4!7yRJerwU9${NWOSl+wXtEk}_`tTk8>x{<tg~W#$sD7Dg(P{DN&~ICECxjcmO+21~c)$J=uPVdn`2k4$!ZMa9~+H}i^Pv-7zC*$S6j^+cM{<4qd3%q4m26rsj|$y(D?JB@!*nvICT_)DhbMNVi!j1X(2+X_Si1V2Er5vhr?ZpX%%P+SCB!2wnrw=tFK#*EiBntK){kOBwnc#rm>_|D`)fZ`ABt41o%@EJ;pZeJl55H?(Q&kZ#t5fMMUV3pHC{D*d!#_1Fh&zPaMDD;Th0<rGvB=IACWf$<OoA&>Ew;JFt_il1*;NMKS*%^?_yM-5D&2c#8_01H4QKeae86f@x7Fu#v9Mi)~K%UwQ@+7fx42G9aodZqrh%hFOWh7AvhO8ex&Z-`&-lwfkX5{n@Qi*sGYyVc2im_KD8O73&jC20Z0|j>+-I|P+`k<c^^6v#1*?>zEsP;#_CLp`HG~F-DJEMTBql705ZvG8Z1}NDd5fDSX1S!)++zn!#W9JKYa`|NXx<>GztSt+MEQG#bC3#$4X=VV_`^cIrp#&R1wxwfNQEUj}%2I)^YF-5I94e(==xZ@?z0i8f#*j3rb)xV!2%64xU<)+|ooJI7X?$;kX`n+iES(VEI!yP<suMKR&<`6E-OI;il?3A&)41=&xuyUALIJ?Vsc_9u^W=kKg=7@$8e*Lp5ioKq101XR42u!gzJT>{)rb}V8CjU13%<!$XzU&7wE`?y4NG)v=IAZYcW^>6s}-9-Ga2e)U3rm{R)4M!1+dlUh5cHoX^dOvfG@)zR&2G@8C#~=n1ti*ld--P_hSla*w~l@5aF(q_qgy7gddd$r-^LdSl+vieVRx~oEH#+Zyd{>$1!w*XE|1bxviH!f8RwqK1aZ5vuMgO7y5M3_wZLV_W^-puFX;{!|`kk)qN8wBHw=E@Ln@RoTqmX6#wi@aLG>5#5ID85D)?rOe6$c>4EDe9j?eMOx2yX|CmxZ?#w3vUA&C^m9<bi9N9|bxnNkC^FdT~RrJ7Ch{;=FXPz$P1Cw#-x!vFjAtyYCkblxe);p-qvyYu6SKwAhgfXrwXr1ugggs-OXzmv<9C7YlaG~(F#7lo3F)zh_2-aC&ZC#gJf54?i;5n5zfCGYOkjYj3RF?L|!uFZ3o81(P*hhCUudEfXfjSdu!L~@o6Gzw9L4l0j5r-huDaKz=Eu&Y79h%#=UIk4Mqx4F(zXL#uFvTp+FzJ=a;=K_xQVZ&RaO+R0jv32Nlr`1=MqlRZ3|}R(p(r+PF~}b)>QK)yQl2$NyR`lRA>^Fo;<%+?&l?+6;Q)|wC3a!@!OIg|k6{0$gT1at7m7(%PU|08_n(Dm^Q3Iog=fT;cTW&}<~1BbNx@Yz^zkhUfd}JSp7ozkE7YQjV&u1Y%w*9+ADZdFNB)MvDS2@<s=&e^RZmEZCDXsBk%X7;MyVg%dLc#L0k~Vm9pMK>!Lcg@Pccn8M{&EkXW*LD6zUgUFxh#GN*(DUxj|yQr0q!@o#vG3EUn4A6zr`LO!T689apI7_x}&f)4xhh^j!<gm%_Jb>V1|!VjY+l4`y)SQTVNh@M!E9j*K^C%kxp_oFMql5#-ta$HG`XC6#4=ELL)YM=bPv6++C)7C=kSa-D<qgVK|aTK`4{g)gcao0;plh_!|+ExA%kde9C^hA3sa!1#T+V&d`8vp&|Y4H<X`Oy=L~26|W#WG|kmrHk9rnW7UvNq*-GNHOqsje~8|GYE$FM69o`!B+EOixkLsnUzVzwYbr>(HWs|i^7u#f<O+YL3PlZ>5oitJY_Bi2rz?7(67<2+HZg?vCy5rn*L@!jTJ$r9y`;d`R5MgSSs`Y&bd}fztGt!8x-Wp=7JF#BUMx+s%$G}ABC5rD@-&o21&B;)*>!aEC-g?Avr#RX(En7*l3z4b{EFx%k%PKXjN*(?R-Vp;EU~_tmP@;)(u-DPCj+tudrFKifd*2=feVMbccYv58Q07IK(J`M3(A6QR5#IKGWd0Q@&-aqLUy|C0%n24o4fQnlZgDTFFRHWazLTXkq@d?iYlLI(E+$%+ZJ^jpeKhgd*}$BsIxBfC}0rlvCK(GqKovQSoyIP}(PBQH^_y)M)g?N3aBVn{Z-I=DVuF&=FS<mu@B7b#Lu?xImx|1802^d7?|ND0K0LyDzMPusu}>Z>+_Ly7ttLcdRMau9Ncf{PLTbiWhu4KAFCsIl(KiQ#d-Jf)NO=;e@RmCC*(sH0dCE*wzkS1-ll+V<Eqinm-G}+b<v!8)BC-lPLT5wsFF#Q2`-Z&?r!DY`B2YMsxm#)N*naRm9hSaF4rUJ+v^-@GIW9nrxzF8O09qNM*z20K;-BO&<so&Gy}O0?#xkX!vTQssxc1nnBrh#8#jL)v<0^jw2TSRsGTs`b4t(Sp$2*iRs&QCz=)`FIR4yY3xxh=6|L`1A)keIVqP}80j$o!{gO=r@xtn)cjI(DZhqgIF`=VerANbkrbfHPJB~6l@q-=sk1wpM5tI)YS><d){j{s_o-=5&?Lib36>b2V)d~r_n>fDjh@h)^k!|F1}uvx?YNCik6kw31xuZ#gJpYT9Xy3FpZZDfI<#z0qPnGIbo~ah1R*`~d+Dqok3=xiJWe-vRy-qeyr+nY1@v9SfH24D?RW)?;w7n*yGGNf->9tCV53f7zb52lf6+*CkO-JMGju$PZNN56k55Fm*&U@(?1Br~D>{K%3&NRFrT#~ugGqJ0;Ii-~wW9Rh_my3SF;FQV;!WZR;aGcATX(ID32ssSwezC27NKPJMD|<7&pF$3Y_xwTeuH#JQSmhR$nzG1sWaq^eOrIK!BPBx|2BkmAN60sYpS;i&Q&bx5Sh&G)V^(^HSM!QdaVeZBEC5?F!Rk4MW_geutza^U}l+?6$DP}IiKSKqMB8`yEq#agUbV+*AUNvVSJQ36WUMz;-k3IK~bm~5C0oQAt)&d*-KG~IYr@65d5}q&@w2FUHLx^N`Lr_QdBvp3l^#$$UFb0b^$4*y{%=T%U>iJt2twMyCRKB>M>|^wL#zTb0-*=M_qi8^rGp>L(vd>m@%_7yZktfb+u5v`woJ@QD#8=Dvq>)k<UOpi>GPf=z<{B1WqOn3{}i<hiQE#mhmoU!z{`$c!nZxKq(%GIUN?GNhjhw*2x@gS%0cRsV0Vt=9(s=_)05^U@eBnX>C$Om6-qVCG}vfsH2Flt;tk25&fY%s_S&|%aZ&Zek`t5;=}PuWarATEjT#m-g1|?x<syF`owB>S3+2p#25`#BF@B+z%ZG4cl!zITI7?_b2JO*NKtTv%Vj_;<m=j6?VpK4DizXUT0!KNeMa+i1l3T6S<g4%J<)g3B~;0R7&k+G<yD>zFESSa?WHPYJvqEeaZ4d|)15rsG0rFtzsrsxDaWK^LDXxgRC2b+5z%FAXVDR)&XDhKz$tO`u#}|*rEQ_EDm<j685fIJu@9dpv6?REK6}zXuP(4Avu@*<P==!(gS-q&YBWUs!{K#&u$$&4v(Hb$h}lo2zPymq`J1I`^Kc+G4G(1|w)QijKO(cl6*aF>oxSIByF~~2S*6ILghi8+=zv}K&P=y}cSXFJjWkkj*bYqXRYCWFRr%M93}dhv$6y1WQ==;p^ua(|oths4`ZWUQ)u7kDqLv5thTmyb=ao3BXSeY&%2e6&Izda5yiialG7RyG*+*+m3V)Q5LO-U!QJGrvz|w>R!D)gGT}bdL?%eHqWuyYHC7srtGjGWKZkQJ0M=kDi=F;jsao=D#3O-@G`;LTXLr~Os%PhPqnd0`xq?SZ7Z4wL6Xf6NW9jY|p{{OX^aiw}saU190Zw)3*7ti3U@g7@==WLkwNE97|(dhjLc|UNQty5X%)p#RefNwN*gZ79Mvyeeh{)abFBt0&>yeTQFb``G;?0>!8$eyTf?eYJrc6f|L2x;ircxqua#m$B^`QPZigzwTc_hMJ`qg5N$`Sh={oQh-h#UBQp(;muuryRPiuRx#CX0KU}_3!UzoUJkW)9`D?vMrMV?`%H>ic^xp!)zHe+frPlR{%30Rvjm8;47!5P#>BUdeD8Gve;qEZOcmmmL}}XIq;*>=^o2#$D1+GiZJ$CgHbv(SvDr#?ROg*VkFJJLO?Um2gCO|o!LfbHsn6zhMa)#L*wjg3TF_g#o+5Vht29AC{b#Ji-~!ML6uf`K>46OTH&}AP+%gV-0u;VfvFQ{+Sun|UZa=UQKaRCxj|YWrE;%AlKsTct)6J#{_MryCnO9<NmhXJn6xmK$Sol;bz?CG$I5t}Fe+otUe;iF3dUx|<!USo|7=1piYUF2vLgn)usP3Zq~;$4@Zvp+B5MA~B1&5^n5Y`T_A2Z02yWbwl5xLo6H(|@id83cgEdbTF>qL)ETSoG1nh~nHEg0c_N2R#p0Pv<X2W_sF2;jcBmBZbsyW7itP5gv{V&|6?Un9e<p)rl!H?KWfN*C9b{fj@pFL{__-k!BO_q}!rUWJ8o+Mq80h1^l3$8Z{9?d%B%U&7)Y11Fv;yg(J?@d8GQ`sLJRO-sL5=Eg=5D(9{BKbrn&qf8kfw?kIgu_~mb9iz!XC0tVM}g&*rq!R6T0;lrISYa%FHX9u9P{1fl`szeJRt|!+^~M0P**@*OyvhC38|WTd2bwLZM+@4lnt))D{!&KCkq~ZnQksm&u5N!YR&dI&m?lFA)kO2^UWh`oN6FMeyzNk1|K#z6lKM<u(cR0kFfntf32R7FG$RJeNmx^T9VvX`>KXJzQ2oyWrOdO$>%*iH2_OjpM@F4_hpJfDm`I9noH$z-#sQ-^*<3`+tQDpYQ{2vGof@$reGuS9yQKDmarFAhhI)>Fn^4}gBDswfHERHe*L9)bbmB}Vws=Bj+p+vgplcLHW08c>rdpfrVy89s8VB<&Js}^A6z?7L(4AN2=MFTfhH{?+$d_%`-^iPW<(jeBsx#X=bz`MGwzH5GLI)hfcyq<d==j`7HL>2yb7`EMNi2+MMldgfg5MI0-DZUDo+TTr=gj0+TnWrE}DH%6sEBL{z`US(S*PY3p=Bg#=*dx{k6t#%(2^ODBZ!wwmdChip)^M>d^!)k9uA!r^E~#nMG(DF%3nYDuzRFmIVZ5aM0*~@TV{_37|cmfBN}w!Rf#;kSku3`j7xC%@oM3FU?~2`vHy1PkjYGs<uZb7uC)6lBVm7G*?4XEYVdSEzBaK*7s~lb!srUV((vBKj<4DrumWJJ3W5`MIHrX&h8<Vr_?aoO!WF@=j086-2fTq^OdS+0cL7+0?519N;`bJxJ>tCK%HZP0#5%|oZ@1F=qwH5f-HrAB(dOXOUMW=2QbN~0Y#y?5;KHCcxfj8K0FJ@#ScA24rWI~JaXDHoU(U6$pYOaoQH42O?iS&uxjZcr0`#$rsXbonGMh$4v1j$eC39rs-n3z7cdLMij9(KB%JbgF1?XhA40u#<gh5v+7uJhZ`&1HA%QO=F_Hs%%nk!9b>6oJ)e6)&%d&`TW<c3)F~@YJ4OYICNG8?jPWQt+a_vA$=0c}OZhl;p92;fl5ieo%AY|MZdMaB=B){2)ghZQKa0yeGXE}7CR*}V-h5}vHWl?UEjfp8i7L{<tD2I2sS?#<^#R{<}DKC3ZShP6@Bo4v(3KDZ<9TcHIZXpdw13lp*C4CXKO5L%JBBzLG+nZAL{9yrvnc<f+o(*Kv6?yRLS@naKJ8NOn{Q?A`^k}N)i_1OWu~=$gA}8Lx3g#3f_hz7aLE?VoD<nG!H-Jxgajq+fl*F=s&%N<%FH8~c;-knJV+X<u(6Qn(l$#=w+a(^1;_A3c_b5#7+f#MR*q0k7Qoe3)sfQua@x5CjjFaDonqBU+(S`Cd7c^r1Qw$Q9Or)*^#s$hHf3Y}~xAa!!t{9VQ?_P8TrJwDLLR2!~FKf`Nb==s*&CtNFH~YOHl95CxA{dG;NjQ#XREx1PYGy7Y&pWs3UxTMVwoSE9=n0o)PlchMBG4$BNHSQ#Y=|;Z7R|G;eIs%f!z_!q2ZEkeL|HNxj1H-aorVinBcy(dKE$k7!tTr5HhqqW(JGPpttpAYSF$0mjvX$0$}<T%ldjdc9r#{AA#hmQFv51DlFtLJ)T#6^;c-{QARIsVRaZ(a=}K;ZN)9hS{k3lf@d4PTSF#9nSD*Ql$SgKvf_2uW1w_4#EY*Kepr3bhxz+O7&}iLq^B-%DB$mwxLB9^MJw_0vQ7AJ5+@4GWu-POEQ}WM-XN`q0`8?(~EJAYIAMRx32)6`hdUx+MT`z5>*J<I;3uK^4wE7`!#Tr;cQ{Rryr;%#J%4<`uE31C7_Jg|}Y7-^xMCM;<wBp3%1c^>%wUUUnXO$W{wL$_-aC)S`(ceV<%PZZl#5Ozg2CLPfg*^|-g9i^+Wp5i#$nuz;Q!R87^y7IbDovWRJHsiT$QeQ5!*>Q`be<hwbj2pZ%6#BoC-;r$B~9$!hM{IIqwV5+MUytRDtNHTzt(ZI;X4%M>O~v0NrnNEHh@3!i>pMHa!IFPzdg)d*wQW+n3u`DIc+1Y5LU%B!*fS{4kn=+(0M^#8}J;Ji=N8d{;jauRW9+7M;V=$EaV%}9;A3hncZ^0_44B5^VPbqy8O}xmV7Mlj{6Qh<-S8FJVHA64iZ1OvxhR?9fBwmbx$H_fNX5#97;SrlP>uYn~Yl8w@At`6lv_pkxOtu)h1*>SeT&A5q2tyv7Mbey<%?{HhfQ1c?2v3M;E4m3u;mZ*lA)&1$$FqC=KfyAXhn|SUk1)zRALpB_NbNU>CEGg{lk(9bI`rKbDX*U6{{o$*yn1C@1bW#H}`VrA3`V%W)r_E9-VvktUPtqWN&=;SGl|c~9jkTLy>0CrmlwkE>eZ%*Ny6RF4G#;r)YK9W8bEZ$`31$Vvp4xZSCFF6lJq_kC6B*hV4=C846V;1C$|s&$HgLa>Na@=O*{*|*@6p^dfv!Ip4Ij|!79Ms<2gaaPdaLknvwQ4bf|TgCj@f+;C?fsZoS^^b}3ELRgo2w0$9Vh_+zT<$y9cMw}Ml&l^|;YIw30TfD-egzZVS)v}|e@IkbIQdEfV>F`e&)}u);8x)oRqZC&{Chf9r+LQ^9*i;`JA>*B`K+C3stj*77TEi)&r&v_gOK*N^xiQQgUEV`)<}k6m+yOtK<_P&NTtx#v3Fd4VG%Cc^h+fyFYIxJXxzXQVk&I<v{3?pOG$hICY|&U)H2IeI6QZ7&Ag^3aBGts&WhL^k`ioz?mw)xuL^yt+su&w#96P<dV=1q#}K}~4tS6>1At_{(oH;786Yz`3QhtJBsG-FSCKm`<aOA9c=j)p{9?Zx8tBistKPXmqto_;-L&hK$TKcKc}n6b71=vXDCQ_vSn{{&pn23GK?@_X6MLJK&RU)ma?imeK@8Fg4&Ka@U%W1VtfZ>d)Y)Ed^W9+*`h^r;jgX;ChpRUExNgR)TM?4Krsme*l&;rJTgo$V$k;}EQ&>i6C`LP#%H_Fy8Qp(~bDTO(u9<#)^^2xb<!=8_u5r)e?_os2#6r*~Ik8yxBew_#Z}p`Cg7PbHoZpC<AwLuVYrk+UHzPSMa0CCL$@7S%EOZVA#{-d8c69Z<;)Fef%+@;wX=dh7P)Lu$DfW^&WKZZ1Y5$~{>$Z_n;W=e)M|5&!)c<-+Sk_#iEbGFiq?+XGy(b!M^NI74diwte+5Mxn_sB8G^7=T)VU(kE8BhYDtB1n(R7ERZ^j=8<vDS~eO-^+VKONrX>WZ8n<qUEsn-*`WciYAk5D}|gI}Zt(2}}Y!7M|=$Jdl^<eX?-IF$ha!15?BBorb98+6_L<O8cgC?HY14*B;5zrXM3S69tX-k{0C3i2>rECPfpDN_ZbnW$37H5J~(YOoUJ>f?|0Aa`32Y^Xa$_dfqYVaIt)qRtV<$6?;2`FfyK3*(LL$pg&*g{sZ*}ig5|}8<0AYTBz@Z?UQG8N9Y2zS44m+@rH2|0bgVozvKwt-+z0w@PA(MbEC3>i<`FsV#&U#F9KMmb%EMJH2~_yh2<vTS441<#md7{k~K^ra;HB@5C`E!-=3<ezx8aqa~U|q&4AONSOR?vXsOAHOVG>2cledg@s-E5+7o@XRm5mkfgz?BPJU_F9P$?moZ>ZA&ulEipb}bH-np(jd{ENBq3B5^ptIbg{v1kE1l?@8E+=UHfXh`uXe_-yt&|aBGy84I&N@|nnytvAaszMq=d#?WIT;!`HzGqHk;b!{>Kv#TDDqI^HE7z*BJrVo%x2e6x~hM+o~dv0#K@yINTP~`9noGmh%O%tu_5*-R`(ATpvW3Yi-I+kp)Dip1YhFGE?yD(<fVqc>Mbyj#kc!O2>YStHG#a+1J>Xv2c+rveW^t?Q6Qe913y!{auu@j$N!Iu85>XydSou12QiXrQ;6r{rZA2K)LEs;r*rnQB?mhn4aMR5(c_okh?Y@GbR2I`433;9QU^Eagd!Tku@vH3Ljb~`DPe>(#t9ye_qste@h<7ffar#d4Jo6t16`<X)ytWsupmbGa`G|#D?qhY&@Y%pEu_>5Z<R0V{%Z`hqQrwr^U<%_8rTxT2aYKbjhu{Rgk-W^UmWUfZ`ty#jA>NRcauxHbg*&)v4hh=H1jNszYW>?7|?ZKX~7d)$brg`bxa)}nq%kVy7N`9J@kA_1AJN2;jWcrn9~YU_A6f*La_yP)16LCCqZ<uRVzhzcnnT%zCP}QzbESn0um`a1}%7I9u~GF%sVQb$P-CE0+iqtJ6}L_tiG@YQ4M7d!1Wbo{#_8}lrh`o%Ld$e(i1^D?OSedhlAsQ2!v3>PB!2sT}|8hgo#OL4=axiW{=6fwhwaKR)HeX-Lx0DBQhX_A>#ss(m6s{v^vEqc+Dhm1j<kuJVxM7sHOvOvtf$(!e8(91CVe~gM+IKf<Ys_G$atCbyz!;@IM+=8wuZt{H!?P=UassQc9UpN|90Sw70u0#D_7)hGz&NdIRPIxdV{fOJ??}_op|8fURXP#;?_HsvtDDRqw?oMW#q%f?$@$BvqOSjn!xv3@#=`<EN=HqY0ZIK1^$>W+WMOsvC@LewY*@H&KbOvzkJ#`GG=02nM{Eb16q%C~i|UQ5K7O82NfwFU;Fyp_1n2yjVasB2;YqwpnnhFy2}i&zPzv#WEb5kzsXl#i)>pQBS4<&&=44&d@p&?^^3@GA@}nS?G*;j7>wRwn!7?LE9kB4oKUWTv))sS~D^-A`P|Dw+zjjeDLGnxX&AN*&3U=2lsnief^T7XUsFzt?~^RNiVi@4yGTh^Ydk+x@D8Ru@j96;hB|Bl-3wrcnFD@A+v*q6oV%g9Y2HUR+docal=-Ju*r_?;L7J@H<!%YZ(p_uyYaSr-(+;{%kQD{$Fs}Urjr;316`1+hMeRsDb(zEos8ZOIv3sjJIe<h>bk=y<8EY?FQIexSb_JYgYHrzd=1~*l@k>-gy6Hwf8MB1!hO&Ey9e2|;Xmij8&)bN9AsoP3lAK}eSAJjFxtKKuuTcnE)z{_62^sRt&NRM2andIc~4gIi_7d#J|{7_rOg5e9Z&`hm0V^-h_Xxwg9{G}4l*)SD=Z9-m@wgzAmRB$p*g3A%$yhvg$N=Z9&|D!4@4#egXl!6nUyAD=hV)`-f<Ouat>1NBd4PmgaSN}ZQ6=K0|po@GT5$*wc<xzmQeDO-bIfzAAG#c9hv6l?f>XP+_QOX|JuDVwpzRp6|2tOhh(Jd2t)RrJAaye@2sKjNb>uTe_I~^zgsqL+jDaX?Tbw(lZk602^RWae9s*_w^Cc(7=kXF-&~Kp?2R|H|JpFd2lu7Fh0Dz!p>DHW_dW9Qh!X0vjQaiDTlU9~ou$8z@5$|c%Nw$i+o^YSQMaADcJMv;GP3)7=k<LW=68nvx{~>yNA~FMZH&@6$dDbBBbp0B=6(O|y`Pg0|Lt=QKD)b&&!0va<#)ez?XA839AtN_Fg|o<j}I<8mkXU_&&c??a^<$zvg2=i%<a}!*CB*a7s7TW>JKCA-hK}`UZ0Z5(fd8_<#2~9@?Z_U4i`e){Nj3Vw|>d7?c50>RU~Bdv+U^HvZVwc{O8^5Ixd_e8q1tItw|xK2+3#C3DXJFNfTir6Gj8nnVe6r#UU_KL%b;>6d)jUg5d&$xz)r>Bb&<Au~C*&1>!`2K-CCmgfl5496(bwqQRj70n({5`7`_9ZU^N$_Sn*XJ3GgWY0Fl~6d+4XO4hIYY)u-ZbJ-NgWp?bjl#ekO_gU^HssaZY@{4kvv>byEDPY%;Moc628ophQ_#i|grZRKP$ssal6z#iAmsYMAB{D_E;6hb<<1!AW0pTv~24tDQB-lg&3t$>j-OxxtKoS6R5j5Jdagnr>!J_by;ox{|)FYEYQV&eX0Hn-^l3d^fAe|4KV8f?#ajb(M9nc7gMe|(8#&U^RFdZF^1PKx>$b2?39TpHshGVJNSdI%kGMtPD0Xi%eJ{<}LC;$fv*1^@_v4BD>7x4O};RT2Qs(^w4K=AnZ_;8GDES3udvdI9-kN{2Q+MwZV+|tq6TrNz7j0?koX^&5Y780XJ=JOmNOo)^o4~%F=Iujgs*)Q~lvzhSTVME1(PQ^mf(X{js8TouzLN*<i4+ROG59f1XG9XNEfOIH2G#{Ier-B3u$d(R=LWKng(gX#FrK3ZJgXFba=`<mmj0?!)Lt^Q;pu<DN)46z9Ivtq`7S4xbv2ad)Y&tp`m=9>g!l9Xv@n|l1u%qGrIV>NUjt$61<FW9dAlYPmY%UN;JZ%|T@?+un3ohNwnv4iLicE)RA~i`#pbkdhCMG1tK|-3Cm?YQyLyAf`M2kbCx(9Z99Y?@h)lJT=_a^M1O$Biv;-ac6@x1_Z)a|E^VRYo2b>jZ?^}>xkaasbn%l=hL&KIuMMWIUx2Xwh)M30Hv$#84GMg~OK%<Bt#)wx#q$}8WtK40d3GFsBTRrlu|p{b<4YWH2s>>^y1k9EQdqXyO|{NB^Z5v%k@&#(xgk;;(e1vDc6Cq<(xtJX{^I#+WegJCa%`?mYV)-bS_WV1?+#p7NbkT?*5ZidcrdHegLw?6zB{d*6pQY>7S%<hqapGa^nKG@tH&n0<bJH?n{<q&DO>pQ7HN4avH?_(f7SCS-w=8f3o?LKU4198^@ZkJWxyM(;Z_xbB<ZU^y5e5gj}><T4l!T<^)mN9Ad*10YroI54;3h4&saT~&auez@ViaxRseAfM5cZMn@RJQb;Tiu%*C?o<%6_N#sgCt26OmtiQu|9iT`l{+x48B*X(V@3>Q7?=(3YV=Txj;N@qm4&(v&on?8&1R`7ey7cLL)Q@8XCCQfHlyFYM2=+Sb!km5B(odOi)NjK&a@(M8nu276}?g{w+2|PI7Mq<!b#Kw@uviF-9o{T<TF%MS!T?-rbD&2&OEG{sNYAfH3-47F(=+K964nvp@_kEDI8ljx-lP9U)4gN-^EW&fz*o=^TFyHq+=LPUvy_*E~Aiwk<OCCzrj~j{4xoUK*Mo+cku7oqGuNUwivROd01ReROXh_X4ALj^p(a>2wbp(_8+K^tu?oK8|JLGW((|x{yNVN-RX-hJ>)^kVvQMoYRE1R0#DSC*;~p|1WL`yMoI`XQHfPnuw$sRm`bcadENFC#2D2GRusnJ~K8^Jku%0W8n&4q1H~M%u1hP%o&@QWf8HLRoqZjDw)4@J0-S^!@sqlT)Wp4n>;FGM^l;B#G&6Unkp5cd?uY%1XWE7q@(<U9!!Ut(=v6aCz&>2HkQlpTGN^%lQN<XK9%e#%woj#<}*$Aa2X{NF^y=4qt&G7M`y%?6IEH1S*&iK&t!tp+UI&qX_L~b&*#$^r%lvkQG7;BPWvef>!hQ*RkS9?GF>mTAXB8{a;l<<+5j;v^rsCLO5sp4IjvBg4To|j%HotLhk-5=ixtx7rCW;=aYSkEtTf~ti$15xGgZ1~=$h~pWv1w*>zF<ogP}uBRWwx{*eW-vX(4{!VyNfN)Tl;m!l+KBiP)!gs7J(f)4^~q`pVb~-MRedVwAklpOpX7IeJ{F9pZzJclrCp*uPS~b^LZEo_p_JVHcgVG$HXGKG=!&?TWX@-j{Ia6aW4-1h2RRO<pq!;kVn?Q47=2YPx8i**w~rp$@amj*HenIu}#q@I43_u8h1TGYTz01P*?(^p@|jEsQZkr2-6+>x&)X^M6nT+AbeM?&#oa40pRFzsHf=w+#O^*F3K%#&(WM>R>00Cy|CqA{Od(43}McbMuJwb!9hx7uB_cUJ_czd%-qu^W6?WA5YCko$5z~3_yyoL6RsiR4R~=ERZr#E@F|L)8NK5fO%2}3Q(LGBO&ofk>}!)ek*@7f;maCj}sX@6ATjT_5u`kk(h7_87ma)B-kt56dWBk$_Pc_Lc}U;#6~+0z1~7C4rharF=A3Vl01`1ADM~MT7>qY`CVmi&SVu6L^m7^E<8k)WcS*7Trm#n-rXhUBAi@o7;FL@D$)aq0ucoc0Pzu|2k0aOycbmlCLjw2H*ju0Ht@%<G0mKsO+;<nkdR1C^dCY&5P}H{Ksy7*T%?%Ao;5*O4H`JNm?~<(1YMCT1&M9&?8QnlHVukhv=L1sVi;KFqjTY?S{O!xqp&ccLgE650j>rim-7n7V4(>bC};@JGXsQ@N%7#p1q?qQaHv#V!0@0#o%0Fa4;(_o6iqchOjX?fso}gRA~JRxD$&)c@nbSm$w`ShscI>a99z-Ua9o7l=`i+}&5u{Zxdw?8dL<eF_}%7f@%4kPHUIsfPT1#e%kBRmY?qHvoj3j0Oru=+81@!<Cx$&=f6cq?F^*0u7u+WVkSa(O?f9#bD-gnk@Pdln)BUOr$5h6*ukv5zNs4~jphsVZa#ikQb&^|0upg6?d@?$Ak<~f%&Qj$@ce~1enH=2b&X}gAcv+F(62t<^$k0@-NlQE!)ebv9%zc%|eY>;YXn}U>O2G#VjtRNabUX&j?JYyk>PC6<fH570@muVy&yvAKY_dTXefO>Mw?60rxzI3dOf+JX@{J*+Y;1yCOn`Y>#2izT7^xL8S#qn&QDt*ZktA7DWr49GKXYBC6VB9&M!V3D%(THUvKVBK+~!CEg1V`#Dd&Q5u1NA!t`1uQqdxqS==w3lCC+up6~ask#6wsv6H}&2V@~YQ74ox6W@STYHLfLJVT3R4?)8z*z1{CTH=Y<YRInf+Aw%WD1cVm344jCI0mj9EfqK;G#a1tViZ!vAAdv(q7MlzL;-QC#RZP5<ez3MZSGHkRj@xhJM3E#p=BQY5QZ7}?qpF+@`?hXMQq@u{Hm`S#K;i~QDlgQhNcjKG5#0D`jFd<<EGD;A@!LejDf+j_rBJ@P<(Roy=68txbC!@s+mbr&HY(Uj(w9P!6pJ~pNG-TL)0`%zyFzYSHsW8%)Q~E~f?2qU8o5YDt_U?c+}0KjM{*bo2CF;CaxpF>3zz@_04SlTP!H|F!(>$+B3^7PG3HrK8w+PyU?^rm<W!@oX<3@C5J#`*{d4eTyLJ(}+m7Ggv6-QCzZ<uAb@i87JFAQN!O%W$sXzx%DPc)sjD%!T<lAkpc_=KR%nZ|F)}@}$)tNe-jwE%eA08am`r6QX6m#lrfdy2Kr=pzDl*+zAWs^?WgzW_J6-_akk_^oS;<(@-GDS&nz?@$$(dDws8@+7x*Wc@`p=5TDcGbx3<d8mOdv9c$Xfkojj<3m?l!@*9FhA%<A?1yyk+-cQCdk|4ohC^{VQQ)@lf`<}GO0@YJyUNh<!%uqBy6kr8U@7GA{m)lM0?x7!^O;O(r@!4VurEMqt1p+7jv?ws|vE=wkmZiVlVFW8!>8PEW+H($Eq{33#c@>=(QRF0001!KmZsXC=?0A;b=6PC0Uy32jrm$lM4_<)IcdDP7xUeGtel&z<>e(1Op5b07W>7(kxG4kNk{16`*G#7$p$<ni7B`f4@$Wr?G&K$%aq4<eETH%$-jjCA0L}-;4_}!?K&H*uob_TqoVH5eQ?5xuUg>$eCJ^P;)#oE-AF4T0T6LLElPi=3gnaV}kjpNmI|&O^Bf+i`?Ne=d{B@<==KB0O?Fp)k{Bad74d{_e8|lr$|nTx-U!m#`-KTKz!V0^9;QLa`liyu!i9vS1+C_LL*}t`(O-&Y9Ng*VwrWHa!`<#ks?_yF;IoF8d&oTjwi^xc{~zzfknPi?%^R1^R`g{;|eaa(6W6cJL=fmnp7qPV3??Cp?K90+urG=$d2Oii&MIJ0>`|7ba!VAJ?qUE4{&or53m}I{$_;)1t?dAZ7mcSGYK_wLHGm+hTzH0Mk};3s@WL^igCMnP$m&D8^R`|0mD}!jml=;xXO0DMCi)r(yqY>JZluG)U%a|b8~YiD3yNHqo^_$)B>514ueDMp0@==J|<<FXXyt{BM#>*5;5IaG2khASTL+93%CmL(Qjtruchx&AX+plMt$%wnsucdI=IfSP)+d+TT7eFBe*x=1W0tCv)I|^N>t}0JVZeW_mD_7EfS*=h$4G>HVOif6&3GwtitmkdpVpy&JZ1qjblb^uSIWw^S=pE_`#<JRQXF!9YW=`<JH$Zv|3kWk``iMNn2S+DnNN?k%(W6uN`{_4W>mGU!D7&&M2Oh>OVVtiwp5mET<FntiYTlEMtFhZpxLgqbV5M`kKT6)oD?kLMG~+Sfx*zZ*;yae1ddw-&q=yhvk>I_xfy$)xc%CC$=EJR!wbbFsDz>c3>MK9yz)O8S47;5V>#s;7LnWYNh|Z!C|tvJ*<5ldFrELf5m-8cEL%xBi={QDMc(^zG##hB4TWkP8bGr68IZx{HIXzf1HaHxOUmE<#}Q8<snG3(mxaWm+V>TYZq!?J*x@TKq*d@Mm$y1a2|zU>yDv=LcYibxQ;4%Vks2lR`Ku&!F0-#&l(mn`!v7KDzipDHj*YyPZjR>*dDl&R-wFUhS=R-_Kbf0hUrb+Y=27(W`A88n{><0{MGKN$JP%BhM^QiS?zbp+@QuK|1*equ};Nzl&(|J9F^W|TJEX)H}UY(L0`XIL7|G8DOY0wLHOt5cwZtwlpes~0oQiQ({5e9)Z2Ich9?A~t~n<?X^nlo0Ru6U$bPi1@iQQzMN|huzlgCER-qrFQ*J_!q&jq2LP_cNY9Qf&HOkLZLCZY(fkK@d#(z%uB__G{mFS^rVl5>qCn|PoB&ruRv~`76B2+b%idTWp#8lol5iFwY?Dw<hVtofTy1q~wJ~xq19}&)8tMFc%*ZVc#n{0@(bXD(pVxNSWHxV$wC|Zl6b+D|wt`q2EPim3zAj*KUXQVnCJ{MU?aiQP7HQQv;lxG#6Kq%!$^v!gi;jtsOV-?aI1^^BLflCq*{;M*vb<N&GrRTU|4#4v8fu0r?o<q?q{2XJXDD^VqI#edin#_GT3b@cTywXM_?^T~adJNu(Tke1mZ-oRT(5sefbXidE@{}H_(=|Yp6=%byY^{5B8`@op9|cDuE)92ZN8}SDe4B1>EqtyNBS~Y0F8c#JX!5x#h2p>g58E5RFV%icco&NB+Nm&D2h-rk5h%q(YJXYFLni->!VN*zjI5HCJK3B21W2TkM8)Y18y0tvaM5eARK-hhd;;{9wcUg$mamB`OWPlC3u=)OlMb**UVJ%S8gGjtH(&ZLe73#a>p0=romwQF&f=JWKL=Zj;$xwf7_k-4Ru)Xq({3J`*711)pQ5<P1Zs>P8i>j=&PaH`Zfw?zV2^=AHzC}7DYBEK4scdz=5S``GN|wX>d-^cNs)23%ok_Y7OCu3&;YKhuTIb-zb$N$Rg%CYfYW0t6r8`#Z^4aTG5de3#P^9=p=b@cTWr+Whl2M4`gvi2&&J9KF{2<|TOfq?J+XeL5_@+$YLG&wsLtRS1BM3;9ZGYvc0kP~9ukkM?ACitb*2aMUtlr8xH1!)4u*SR_tdHVzlsB3gDPC#^mIlK`zBBv?kbWaQYP?bc?>AHS1cA<RFzZhKb1@!3xZa7`|;j;jv1qRn3=t0y?Ci4NWn)Z<uS9Ku6!C>0<<O(>jJd@r|<-d+};?I+aScj#}yt^%0Zev|BInI@9-xRR<XpQ7d!1a8WKp)bS0HTeRFmemac-^QRkI^u{|iv5t)j{z;%Yy$;0D#Mzn3?keW|A3B<Z}w2#w5ov&ikLb!+A?lVPTf>f<~`9=-VOHMkV_DB2|AJXUxxN)u|4D9<P*Rc)!gn~K7?g{Q)qBOu5K4$6cJvcD=x@dWgt-Vq(9ua-wvY%ZZE5EVN7Gq}xfin+H?5q;2j8An6;C5nGG{0pH1>ll)hog1@a0Nu_AzBjTe71~0ziXxC>4PN!_o>gGZ4{!FgFj=8On^|j9RcaZ(#$E&^*uCD4LYFu9Z5U}bG;Kbv}}J5QSw-xEyF=xqSlMg=9+dlE(Rq+cle9gir|>(yz@nQLh81QJd;onFawaNXSxJP&yA9oqTu8}EZ|0A2iHp~h2U@7tOEIEm(chWI?6qn!n*6;(tI{AS9_L}Zd)43&ZJh6?0dcB?z`VMya2tqv)F;=`4~vbmC5*LmwXB-i`b4LtgV*3z5RLLl6eVi=WcI@1;3lXRd3pZcmc#AgbHW^1NhK~E=0>r@elc+GRY&|g9;_+sRy+#YouWXmpBmVrC{2@V-PAEUL}=XRS@gXumVX4sUW#lQ;-pr6<cy^g`$`@OF=~UT8jA}6m0~g%}rTI7uhWwz)t*;x$2Z`IsNEt+&g&SSSKhPr9i=DD3oX<o*_S4D7^^3slg!n5yymgEF3Y1IX?oC#$`=PBD}@m$jvqHU2nT84;^3ILh?RFODkz+coh*}Xq4$~mlD&pGbTbK^GNgLMrtJW1%_!8Uh<q~H@dDi{ac3HqCPaMAe>fPH3&DesH-{tD&A_hc-8bbqTby~0&-8f8mSN6Tlt|u^bNEYqVcm+1*%U}GI$hf7vERll^#shc-u4dO3nbp6`Bb4qPIX)U`<4027kMNM6YcFLAeuY<lIp<QBTWe%77%P9(FE=KGibI#27WiLJQd-GS5N92(HGFE)md`5eVzUwE!7pG!E%V$CV`<;0_T@)!<p<XT$8yRA+vbH|i{0CW}6>d|03S48NC}c4I$7M%ehNrmpeNKj}VLa3}b)ykYTEzOB+JKi?}$sBq#XqQl%)(oGgQWsIJUa*%KuNW<|-RF=frV*kxxafphOVRlT4t7<nzW$51myYD6B8T;q(Wx(9|G&lbCb<H^NoP=m9gm}C)<$mTNAseYm8(<V#*zb|nXF-m@IX38<&y5RUwQLbEGnJ-)N2LJ0Q;)3Z6|&3#v~^525#S@XDt*^=T3}btRQfVwU#c9v)U<P6sj~s>{)1r%{&<yy=zYB~z_7_eYUnC6`-T|6YesojGNa5@`JHg+0jwCAz)Ydk=ac0G50aDV+w#U%(4QwkD-$86x<8Mz!N8?>c_s=Gu{_iD@U;ABI%fl<07MS0<hl@}!I}Zia}O3Yf^O0RZ_CRx0gvAiA#Eq_cI2s>m?%#6HxxR0hYV>l#@Eg+nrZ_KFa^ryZI$B9x?32aDWCDWnH;F(d4TPT&}sE}MO+7?J|0&rc^<HD3XS9~hC+rK7Ty29ND^q5x}+0uYy|g!Q=#m?F&wnj)>J^046}oXq4dT(=Qu)KD)wy<cZu}h^l3)Xh`3>WWLrkmM~Jvu^_aSnDe&>A@zv{La0w@u&6HJ!hYM7Oxc;ionUh^guO=u5k)WbT9#2U|KkyqKbsEWq!fI$kX+I&T_;rC(xW$@qM~TK@N-f6?(M<bvL)scBCkPdeKSls27zd^rytb9Wg7Kfs|1PbLpM(ptq%;;meU5@z1qD2C9laUgSgN63HDAoI_)-SOQAn-G!gIENQl72pB<N;=CCJ)&J%q=zNom<S5Wj9EcVEX`j(ce&bA?sWA1~Og8X6pL7NyaiQ+=z0x~#bj_Wd?rxLQ6Qwog9QLd2sm?sMA^zAlKHxh<IpgxJOA$@W-2WVYa*-99lUuQhfB8~kJBUNhtIJ@<?VnlKr^olfRRkR5VdqD=>hs<_=>aL1!$r@%+WU1ch&vp~L+1%I$SP`cSPW|)~b$}*GQs0#<n6_$21NUCGa7%IK$6(A2UL|f%Xy|P#MEN-3pOG2GOG0I%49~tXMo*6dC-ORc-ZN2|Z`}}BE$_-u9(3$`&$89l|;!W6a5D1XARUh&#4Qx|7%+9G0CBW|51g57t437B5Hx6>bG--!yBz!32f~g!I*c-7x=!869AB58*7jB6lx4Q^&naM>m?-fs=)NU-Rvs<*+cQ_A_;p<x^8^e=Qff_0wDjca|B&%Ncka%dh<Q}KUvV?~zoTF-vZ$+^g@y=d0gMJO4s~P6$ZP#I`OV<sggKt}j8=%yXzJq6V1ev6WA{PP|Fcmk2o!I$EvMB(JBepKbl!4@!x!~{sUUeI8Jq8R|Z2f4RBLv!`p{Qt6O-1G@gAVDZ)k6f*g8t_f=Ac8}Or&$C#J-K-4X5Uk%6z(rX`ptbHUx&ydXMwvc#}E(*9`S4m4H?1v_ZM)0}u_o5Ki(P6803qn(#dkf0T8JDO9GH(+iH)IFS<sLbcIY5C0oo=h8=h2#nF*ER$y+%Kz%<;%lqE`L{@2Ep7b8tN=ym6Px&N=JU4O<VqH0;I{fvP`+Tyx7s)z3PyHP?7F**Bgw^eIYhv3E7ggGxhnKpvpwH3$Al7qzbNnMTSN;`wxV!Y*6h6>XbWIi^nqh;d*qm9Nd^29Xm_pR%S{}GU~^H1?k-cdA?!71Az)M0AapHxZ$Y}!_&E2p8CudQJKZIv<XE?%NbL=mIjS0QNp!-EfV(0hABy-?l_4rhkufx&6K&$-Zt$MQSwA?pkgvzRpAh8bd$JO;4@8>P45Fnt=?N_8`MBz@6CxnRWuhnDD{lwF8Av43jw4+SAPCJ9s^nGmADnOg`<1Qyc(D0kW*tfyU+cqQ-LX4|^Ew2nMa?wKwnj0Ma|L440A2D@>v6s`qQVtL(0>?!Qi{m#U~r-gIYto1L6q1^<$}u|$=wJB;l430b+vLaV%L;oZ=0oqkvH3~{g9dM4pH@VtO0C?5R(oGhM&P;`&=X6{<jT};OGBNM5Zxzd#H?#iRc!q?iq8Uk6U7O&|%Gspu^x3sDqJ5?+mM?hQ!#_bP_?z&?t_JJ;2-`TDj<}!)InWGjgYTWI~mGv29>JA_j^{bXg{6?=h^g^oip=tnphoP1_7jR57(lAOnd4);QExGrfN`9(IubqnKZfXT-gmP)^`=IRpHgq*N795Z%0J3%2IYKf?qa@7*p!cYII76BHZ1^^K+Y1~Aq5zGrT0XK#3As$m$(^vaF`J&-n1BcFdhe$cyL_u_%AiRg5&5{U511dWbZ)$mgPP$TTY<a5Ix)&GlGd>UYe)8wYu!UkZgQpc`cS;Uw>Xnp6^dZbOoEYsOrcMyY7PVD0q5cKXS7LIv*iWZxVH2Ut8bdxwx2t5EYT2uDGMU2U8(@_sCpa>s(HElH|=>aL1?VCR~85PJk?0|DSZV_u+2AQa1j%K;{CRw_e1hoE<J`-*#c7NrfRZvU7NdS{CLY?I~ND3c2YzydMcs&NIxj-r#7Nu5l1TcJN^-Q*BS^m)ooplLIbgBD*Y${cKnh@ga+n*(q99r1dT*T3L8paiZ%hQz-tA4q)tDy7jAYLxggbfri!o-I)G_>HD+rgOIUGx~$T65<hSe^%OqX&-pJrDzc)9G>Z+2Q_-59Ciz*U^&Z?SeV-*L2B5j*l6(s@N^%<EmKAakzLKpC#1|MF<bDJt;$P$zafg_6=I31Suft%BQ?b7=)F^8xs%L&+3JGXvzqmq5Lh734z$+XlXF=`4bIcB;aV5&KTz<Kcs)hr$R;0w3fxtC7m%w?{sA*@UC~uWz<(I&8I<akB4fH>@(p01_3?9<JgeBBw*c$Y^_6lTaA?$Z33;$XowuZei!uiB^e>K=0~;Qc+vi|C*bi-ATmB5g0-=R#Z2Xxo;Thx&tQ=nCEadoZY?RRWU*H8`@PazQur7*J+$JLDPDWY%%3e<+tJm38hS(usO3x#5PhlG_)C7L&_`U6n52J1Yii3IY`a)CRXV~4Y>=hF1y0LDmct8=nkqCiL=LE}IM?FSB`|{h$f%=vA#Cs+cd<IM<ueEmY++1*f5D~|vc#SjF=?PpF_z814g?fy##n5RpVCC^fbJQt*_AvAYgytXa7m;Yp^~U*(|T-()!CO4<s2Ne!Yz!jEcb<`V0kO>f`9f4A{xtYUD?M=#cpai!&+$m9k}9Hs38c?+=N%DeiaO@Vjhk_kwyLnQjeaUb)l(TtaH-gt7?YK&Ccy8_8Jhra~KfJPLRD4PGK{Zq}*?5q~5RRiKOedChC}U?9y#cY4Vm!RWueA$XQxW@5d$*ai@3d4W!C&l_6Nv$(8$fz`twOZu#Ijf9;1UdG*m*!m9I9L>m-&UCL}?Xcf4ZGYfe#L9x>5<9OlMzwFyEnPdY<W_ZoSW<{ksr`__F6T~7%>GN(Sya75U;G%7Q!Q=~ioI^?)BY5gKH}p~jvxw#aRubS`h7ok<Q+GvjU`e1*Bc<TolSAuR_?iFXEoOtCX`*x#oErGKDw$4B>i~-?B`pi$<*nGIf~8?F%>rNAsmgG+0-7Dp&X^LRucEX}?N77B%_%SvJb>z3csK2}ljk8`d2==Pu!Fv8aL{d$#mKGff@%>$Ydw%jB8rZkkHwrwkBQ62XEt@%vOp0cAL~3@LEc7Rj;?mveVoRRb%Qb{8jJ>c!c@@^Hj~cWwjyAp?*rV3GX7uI1;l<41XHX=EH){R9JA|iSWoIWD+49m8-$vAc8xnU$%*HSt80Y6)MaL)A)Dy7rC+Ev02{r261m>orl;cC7EXo`xTSSuID|kicqC7ThT@*oZJW%2Z&+RI5O@EdX#=f4YE^0d+2@CxA(saUw5$&z!Y^~9$NQ+#n@uzh=Z!q&yM7)-9c0^O`WKBu_Z|2_^hrq3Xx8E>eq$i?Wpj7$#cW>mb)$vJ7fjq=c5Hg%WrOeGiX@H-uog|b)aCV1L03O2=+;Y=lMS6JvkXI%AiQCO#JX9trySp+>xxS;J!ujCZ}jO8+vG`)3@Wz!<iODy3x**Jj^;8EgWp8%1LPInWkm_mI+Ctst{Y)Zw8Uwb&QZj_K-ZYhEU+Kb0(Qy!kVLK|1gCUtGR$@Un*t3&jYEs;@X$+M$dgBP?{eUJI8Bj3p+u3ODv|v;^*9L_cT!6I0#BwtmC4X9xH(tE<sD(A6JD&HUnL(lO06j$edNOnom_V8#Ohc%hZ+o@`)Nx{f1;5hcGkU7|8wbX!+GL%Fwe76><Fe*X;JF+i9@hyZvvgU-c}m=M_i%CR3IOwGPRxu9!8})It5@pV1>$zrdvYSfw_TtiaPU_;f)e)KoUn26KLbt7u$h@@rhbu7P+d?*d<S<{<SrDH;XAEuxL&bJ8Bek@Vs!7eYA&>E<nSX%VY>n^$BNr8R8bG?~8F%-8H@P`CTJ62tBT%+&{z?@Cfpk3?a)jL?LR|p<!A(>CdU?ISHxy>~Hd{T?wmd{PzXZkR6`n$H;$?g-D1#Kh;YMY+rr@{gqn-fxJrAMy!?26%3*h?o?Iyy?O1>CbFRr_FT^Z1ZSNGn@~V`ouzqGl7fFrj#Lgkn)WjpRzKi}2%0`w)3iCw%#gyUeTGxDt7~I)&l#_R?CQ+2LSyE%XRt7#L8M_UREAI8q_<+dy;rb}t}Fa(xEBQDErpR0DWSY&TN~2{+Go?%{;>MSY&%5PpbD4WHZ_F78cHGaiH!9kn~a`Vs5~2oz&W7rblgar$BNX^Ne|m8(4LvLOz_sU*f00nc0&#!^#QaIeEV>5#6v|WsH1Owuj}P|cL=J@!yPL-dH7Zsj5;xV!MqG(P~z7}Gl0m|<)dAP-lD(xp6)!bi4kX3@?`q^Bj1v}Wv3zm;5!MqHBlxkkiy+y8%}nnFD!RAq<AWeY`(@5*p#z1c8?JPW2tFA7P748cLzI;J<~i}NK~xIbKQ%-BWJ0yoznZAIf2Ar1b&fz-+A4g1lnfwIr43Pto?cod9`;&G#ZiD4g}@AHx~=1G2KQXkvTcunKS;Rt~~S!tG;c{2Nj0JKS15xUCd(1emB9()SYr_?M$HiPTB`M7>nBe0F+LgkkxrF5Y(57JXvVbyaF1ZFCDK3M2t**z!Tdl9}UryWr)oqNvj+eopeYdr5a<D+i9mKiaU`4Z+FTtx%AwQ-Y^s8Nl`D8J$3qN;PUA^xxXQV4VA==fseM)Q>9?xCTqX9FKOmUfh;eDJ12Xk&G5V`7Peqp?!=14X8Fw!2Y+_>hPbcoE845g7p#^uEeTNxK&o$J1+XmSI^-k$N&<U}_wL7opZ)eWd6VUenzvjMl?6=^7~5gKj0=hZo7!zf1dTc)b)XeiftlnGK)v3=k2#9Ai^7Q@Z|iV;Ss($$3(?)&B=^U}{Eex8UWk|XH$aKz`V1KSXau?i8ZlgXXJ!tZ)dS>cduj+niKCU0i^Nu{4y82f5hE1DwcqN){AAO6z$bO<*+rCQc^GlgCRXW1fQ4^zJ2Q@*Ix=Vl=I%`ON14j35B`^|$|?)6Y}PdcX0!wHWRS>J?WvLGaUj10M_#Th{02n3WXDP>7u?yvPMMV=XZPe3I3kv|=Rq8yK$3_R_`Xb1;$;}t-3X=xyJOmReeP1yfxvs?vU)LvI5&h{pHo?2h)?-q?boS_5d`BvC^053a4ks8jmS4xUC`S6Y)pc;8dyREbPZ3QZwLTXob@6X0F>_XGh^{3GM_r6sv-$#XI{~hTvKFC>(IDRNX?WZu-o}#O!)|N+BWZA;2^6NCB#3n-SEtrs?@RBrakM}gQ}SL{zRrq=Xc$*@^<*wrasuLy?2vV3E^DlTl{m*-n!uBaI4U|Mu^&MZ1GiQN!d*_?~svpW~xi7s$x0XesGaZ{o5$s%2R#$dg7yjJ3c;w&jZ*P7D<r4I#jr$d0y;(i>w?H&cT%6<LwyC$GPxxp&Hh8oGdxnm)De|bISMlPq%{pyeWbJ*w{yp-ay|8DBNVcv=mN~oki{h@()}y|HixYCYR$=E$yMUAHvN&B_LnY_$nA?={1@h@)#0B6HG?TIM;PPX(>x~k)2Mv^|QgjY>RB3#RLL&tF@l4yt0D4VX>SO11ToivT!uhFpjCqr5ium2$0<VVxDkYX!kKy^n^I1saDTX2rT0Om>3zzw~i@>KXb(>>kbcO5Kri;alqgPiM1(0(t>-nnWq-gsTn3Wvz>>N>^9>Lw6O*DV##KLI)nsVPE%<`*jdQA<s_xq<DxJY3{oRtbI|;SrYfLnv(C>^mFlZQHcsB&d#5o|(>73D7kZeNb391sBNb!Vq*!@ym9`Ao2DLX3+?S8f&=8T1G*%Yn1*ipN7VuYC$*~cqTF0=Gm)RFWXd~dsD@WnIEZi5rf4D4)gHEwypq2!G8k(3PrW{#x86(eeYtOoVJxM4M9hYmUXc>uy?aSV4Pd&g;0U^s(>Lr>|u$Woj?gnE<M0Rd;z%bL8TY*?2BFzov>FEVP9MH?T3=fJ?l$I9gAH(8R@_mv6E9qB(Ae5n)?l}s;rjeK9iUwaCxb#fYgd0(c&4RTYV}nYI)<S}$Ys(94fG8X@qUN0Ds)(RN2`PZG^6@}-{u^0F$62<k46xWhz26BQGHT5?Zbxbs2|#NCWR^<P0fx|e+-VFuLQ6n>q65L9yk}yIK|-(6uKqt1sYKw2NHL_vm*!gUmFUI{zJOOgQlWO-cC-9vkMvN|Y5!tAU_%LS*ZWi~f?`$!=d`IxF64CfdgRHVO?`B`Jc+fjkBLvVe<+6(flxptAYBMzC|et9M{GUQ6Jc6ynv{Olt3p;<=j9WDnZ^>Cj5~$<#>-Scv0)<{U6Dn^<my6Xl4NgUYmru7K>y8finT>Diq0}S<|%!)D8O4~q~*N_uBr+Wla(%lv|vkG?Z>iq9rKub^2f;fz-M>;F|>7B#VQkwZI!n*_j5tJ*B&c|XsauD!o;f<)+N;0%44#37{(@#jPTDJQo*MSs1b++N3e@-Bw_iq54T_imxgo^$ixByt0~Ns$n&O5LOIu83sw)B=W1bRzv-!`BTqWFYi^q}A28u!m88-E?T)x5dS7#e^U4kSeei+PPz_<G0Rw+~t^uT{6QMe8=zxU<F29AqgppPiInb`Spfotd<(DZ30Pu{DsTdYO!e1ydimpV{^ZJ%zhB5*ys+=*W4jw_vr>X485K*;7nuk~nEMCh!QzC~F?8IUYTN4|kP@=hN%DMVH)3O6g!hx)N77tJr&&kj;nf-y^IZeV!oV`q`F(W9*b0{-Wzn<qe?hrAu2FpMK$Xi`l0hOSOf{;)u#<~^hBgH&+lLX%Nc;?l2(!1^!h9jK6l?$Mfq={i^oD9_H=joc#Z*qWTD8OnLxq+E*k8`G_uM0O+Quh4hW}jQ%FDwv0Ib6s@l`fUB$`JBLR%j5gySN(92Y)kGpsDvs%07vk8vRf`^sU@)O}3^tI&u`-s033(-#0~?e{Dk^dDJr~%&G6PYGu}+qfcb?MV33+4-VDsVzNJbjb2YQ^lqyvJMj4p%JU0#_$pyWa0xoc1&o|YaPi(?!dAb2wxu1VBW~F^Y0WHhDrddUHErC2H~oRef}=!czazNwW9@;;_lE~hvl1q+3Is$e6%7#DC3o`SK%Ku(9fR{hKc7N#4pjp`j!`Qp?Qzk{7g~%R@&L4lGI#&DCF;k+2(hI^+M}qCzF1|%t?(Z=NuoiHNVR2c<i;JnO4GcY12wtJXz$xW8OD1ZW<iKWGd{VMQ>-hqZ*_U}W9((d4#i$>Q9m&TRi{b)WTR1Xb1CB|GdF@Ygz;W3e!Z8$01MSuLdd>;8ND4m#AA|1VW+vA$l*Mw_yRZ8jsKTtsSdZSjtNLp6nPh#J1`=kCcsSU-b!FV3tr#RI2AY94~q5}6(tk;E}W;wRT6UQG>lXxr}xw;Sm^LM(*PgTN<s)w5#rWv6t{-I4dOn19r>BC7Vr$e<O?ZOs9Lv(wvsqYBwMT{2Wg>X5@mm>G=UCQO~{3q<&s66JLTW@<c-Z1i<XT5XWikRcGaC!8z%7@#_`)d#p^loYCUc-hbP2X1kJAAUFD3YjQ-u7=J6=?RiVVKFjl+G*T)-xtdVdhiYBGLNA3w~swpn6>@NC3j#&`_S_fIRBWcz_o6iO|fze(u6SlW)2i_#ygkS+B7ZL)rlmvSf=!alOmIA=3c4o%GhH$p)hA|F*{1?V+a*;eC1VimMQ7LDe-1x>SuzsNKuDu1RuNnlW>v3Z4v_?&;tY!^YkvVeTBpLts0{a{GvAVS>wovdIG0O77LG=F0I}L$RIS9i2J;6c)7zjA;*lF9^+lmCyF{LP!y|foApX1E)q2Qskf8TRzSG~4sSM3scxuLFGz^1%{g4gWBW_i^(XzDKU<5P`>Dost&F7@mOUBVh9{`bpCO^M$)0U^14<V~B)F7JZv7HY1Un8IIQ!F-XDD8Ao2P;Pv&C)C)Q#uob0i~EoOOZM|GK3UB>f3oaH3t)_c5r@}LDUkd7KpaI=-}TVUlb0M+^y#E`N9PMFz>%b3ftXOK9=@Dk_;2@MzIG%te?-X5ypdoV9aiomsF4(&Gji@aaG%4h(;1SrwB<6&8mIBde496ViF(;|h-1Efu6?7~ye8#1ifyo@3>CF>G%~vHr^q(osSKEZ%_q)4Yz$<?<)4g10#}u;dbY0GI$7GL3h7h^%dv2%6t;DD_+%>6?2}E68)-zGfe01O5+SaAuxp5{fu>UOoRHZBS2cx8*liXwY@knQ4KhY>t(GK=Y!s~qcd@Z?6-L#kUq98O6^XgT)2Dc7vaB-81r0MD6Km&C{v&3>gN`#s>i6fAB>&X52T-N_KDE2fGSG{A%fN_<25^|`sq85T%MpoA&j!FJfFtlJt4c-ewx<cHu`~E&%PlWZL@zIZ3|#n>5vG{<(I1&<^y1d*JV8nQ`kqdRwq5{cQ(Cdcr>=8+@=4`t#McJGI;0P1c{kCLvGLK#2N<Y01TFxRHHEyIpqedy!+=WO=uN?7nAhn7RPi~k79o5XLL&9~Sn{`y<Z&M+Ik~l16I!<sqSPvtpTivGoMmtuLBEOT(zJIStaYM$Rv+EhKAsxA0k18o+P(@%>Fk}#))H-(MDlb?ttGKjb)QD#jszpL2@4sPOD7L0A&*OwE0B(i|0$Yv=WxE+yo<uEgljVmdjbx^57i0Q|5*?i3I0%`Yl(pogV9<K7xbf~86-#5^5!wRoFy1KZoNiWNK_;PCH~;%=WzDuB2-r<UK|frr7xN48_g|<Y1#EuTLb0?%`l;$beW|>@5>O$hQ<)qZ<5#0nHg(cYA^@c)0{lBBYD3i0|g^MZisL+GzK@%r(-WH-#_xRwBRP76WJ~FlV&Db%Z+moC_$uuhew(rW#ZAVh{xr35VPeEXa~=fRtC0CcteLE%|F-G1vMY;r)7W%c7A4mNEbv8{RWNb)P?(gf%dNhb-r8iI=Tq!_!@udHc^zwt)UwThgp@+Mo*uL*{>v}x-PclVGNV8m&M?aZ~<UgnKjy!@HwQVbz=JVR>itvlp2MZbnW3uoJ<Qx$4_(Y_burmJO>G`rf=I|GJq{fBI&&!?KU9mfynBQUbG(-eZr&Pd!<7ZfkxXC%Wcw}?*{Wi75LbXtzz9|^;nB%$6S1#OcfmybjtZOS!u9QNEV1O@v&}J%y9Q)x|f)iGA1F{!-ZllrF}h8_dh;tS}J5U38MXt5Nk9rKvWTZ4q*hKTfibc|M3=F(Zs5kFkl+plyP6;g*oPs$@7|hZxMuyH;!M+d7&28KW{M<lKm_!+<Xw}+ok!k+*q#RVC)Llllj-%*T7Cq!7g5sW~}{}Sd*z@RO=60KC<w0m{>NaBSM+}<18Ys8=KrEF;EZuRo!IkW4?SEb9MCyt&5i08+H<fFUP74djt(SC$4A`N6pTHS^8(@BPx2gsOV0Rt7TQ5`u2u}Y<%_wX(^Gga@7YWFiqT#_6Koj7~l5c6$k@fHW|g#99?Kfw3P17PR1?$ikAJbB!$LDM~g%ysK_9|q6BpNE8c&B7*Ssp#iz`;dC6nk^BsXA#ZBM^uH4A-PNHW(fl27gC}BMQOy%*YRZ5SY5$2N~4C=*DTazBS7-nEczTs(B+FqcV$4#R{J{eVe_aWuR8!ieZi4;uMTuq~GBnzZ5^4Je+j}k_HuJR=j^nUz*w|p=~|L-=PL)>C#tBhY1rZ|E=C>yl89R<1-@G%P?rM}?B#WvtZcu4e#509xjZz}9hZe)@((Pc}iWbbY|YF5FUp#p!+**r;<g=AZjZoyL!TLWUy<;qNSCRUq9BEmsD$v*~>g)|#nJ5)&6ajM>X(h``OsOL7QXvPpHpFm1HdnYK4HP~kkfP&8?BbQ+{A;Ho=u;rdVJq60_mL8sK_pEyoL;SM=ZpJ7fv~oGiZ;}dT?g1uA^9XP{NV^1{c`o;H^9{0!cW^Shc%_oC7zYy7m^lgvKl@RwEXr}gW~B~dJAvgP21$S=7iQOGUX27OsAuEfH*8s^OKVsup)Ai@be25<d~J$bnmf6)RHXO58^Byvpk^YQHB~PEl3#dWqmYe2u>qp=1qDstUwMXb82$}+z^tD25)f*!%?x@}DG0bh;uta(lCVduIECzhZvs9z7Y+hLhhAM8FXNXXc61QT*)ecJ)0TLSy5R=Y7$lq~f8Bq>o{B;kk#L@Y|H;|%WZ;RwS=JiLX_-_{>M`JuyKDy>q{YQj<Q!{yr@4@7EyRLuk)lFBAb#Rq&!p}h5Di66q+bZrdkk<iP;d)2H$g1iZLWFzd!Bu3+Ie@bp(B%d8qNSne32-thYO+%+zum>z)<71Mq1hiC6=|H`GRq=EF?XNL3gj5^ufu@+2JSVS(G|}-IAgPidlgOq?#j?E!wQB;t{W;HB>$074)mUkSP`i#uTOfHs%qvLVdBg_$q3XG0>o_I7IE5J2cK#sCEz@`&e0V=P=a*R;<`t8u>mszLjtuS+82;TQr8QCE_GhsE8Wi`1w_btY(Cgg$2yMOkuBi5*W12(aCwciiO$<0NNW_mUl3BqOh|)77n#z8OF}7Ld4m!9#J4^a+>XbnleMO*-U>3=Jhzbr*Z17s}M5gDKCQbMK4(JT*Y5ero%BE{KxLwT_mYcj1yONNa|t)pk(O|$Cwj<=q;~qPt%9q3JkgvL??}LFrPhFPHXOw@S~)Ie|~M`JT3AA>!q{0?4zCC8YknDQ0)JT<y!yEDWI}5gl-&rdy^yn)8+DT+&ZLK!DLh1AcEZxtDA0^19XOkLPrVHmEX1#y1u9j7NfXl@EWI1ji<OWTb@s2l`?Xaz?>`xU#Y9>cp}BQy#l5L%y{&TbSi0#W-0TgmNGG{w9VrmVlkbf@g<RFq%pr43JO>jiV~(>ex}o|4^WQ>z;>dD`X4mn*en~z*_)phcHdqFTq<fFg$gzGz_COVqV0Oce0F+8p4~T0a~?IW?Z2h}QDl4H{VnLA!oU_lZ}f5-4jU>u_U#6Cit@D$a`MKkET)-QfSCrx?l+;*w8dgiPrd!gqi9S}KZl~dzcd<pt6g+M4Z`pxlRa{rD_%YgRYT5o3n{{HR?gMVQ4xEnjmiJ172Y|Xot?*C_mm@!(r@n)qfEo{Ni3Ycfm(vHt~ZzvfF28DT4rFMp4H>T{wJ)d6@kN82}y5%Gz?*TX|A5*A_JXm^+HjE!{ULxGLw4vumyO|YmlAsKV<5XNbjI3?^BhDr{7f+Y)-Z`ZoS~0xnKaKNh7*tVs5=$9V_2nOfJ}x{2Nv2C)3w{xBoJa0kpVO)f?X|DI_JbU3o2!zvQgp#gM@MesduJHf_cEsomA;sm?Ak4F*-c6hNA4(2d5mV6IZRv&9uk-VAIg9T4p;64;X;18jWDs%?{Y*DE|#)OU71#OZq5@HB5xNnRa0>8ft}T#%U-6Ej2$@NN0tu&MX0MX1j^ePVK;Al;4HS=hz+3Lh?4es>;-cnZA|#l6D)chsxPWfO(Bk1p(>hr`L{Ip(rAKc3n|jTXqX%Ouuj9&79<SY^=qAXickGZIpY%SsJJ!Kefrh>4ttIRNGnCh)h`fG&-`l(b^VEmJGz<Vlnr%e!LpzYm+u;<QD_Z?UOoxNR@~xS;t9UPT;VYwB?>5Qj#lTY=Ue(-xdIod8MiU$}lgyD>BXH~&o|47S=+Jl0tX<f(s$2iV-ynI>t;h-PByT4^7`n(k-Voi}M~7GhvV@SV4Z!rGBVDBnNnp<{t<mfF8?ZDt9NdVNG@sr8Q<krFnyz)qW20C#Gso2Bj%#0^03>3fW|+XYOct+9`zpVS;j4&e0$jD!rPz-{Uvs9bsFPDz}Ida!>X(`QncGS~6AzI`#oGf?WAD=Cg^_pGNdJFDbC_Q>K@-%KaHe6C`&NhkXz_?%=-{vqBF4h{1$CEi)>`}Jo~aCqYM2F>B?{()Vc-kss;O>ur|kvOqw#vGBj*e2S!t(z_%&lF8*1-}VQPe^G?6XL97LsHQNmK<W-H0yd>G1quj_SKaL_)@}_hG?W9TRi|k5*>ez=sfgcI^e5l0lDN(wV&jwBe5scB<&9#`8J<oA2V5E+Rg#t2yJBP%RM2sT{i^7dW_4L9fgj%3J<_G?8~KVD7{6~tY&%Js!06Saa)Zjql#igj{}7qCWaJwB0`PE`KgOs!rY`qymbC9Xc)Sc+ebaO1nX4+BH$_$q6Rn8e58RwE=k5~7zPxKo342{qLDOuoVJTSa2ndm+01qxY~<U=3|5Num&Cau)Li}kf%8E2J_)~isYSiXV0fXZhnaok9kiIQm6}L3*SMS_Rlv^C3WGHJw)E&C1P0t;aE_^T9)t}<Od~4?27B<aK=}U_R`lB~bXjR8znC_ToK#6BzEkb_LC9LEPwp!PcE@DMPeF63-h&RZVel)K1g4xuE$6CWtq(kdo~f1^C9HC(#YANyYDTIArAvspc7#1zE;iJH3N+xi-#kA;W{@Q&`|`~|N6Cc7A}TY+QFoQNwV8fbdXpsf8%SYqouj?Qx$+(Liir)txq2^OHSUE{qlTI=9=?9LlN}GUrALjbj6Bq-HDu?`xzNK@302h;N^TIM!-%Fj3lbtkc4}8H(}(ik@26?~ipI*mJn&GgF~74Q2#%u%to{Ln9TkA2aycq#4XRvg(W3%Q?w+pF7vV6uV8F#lOF#zSGKb01U{Y+!?f#<LW$=$O9Jy*50<jDe(%xrpUgSY$Gw6>GBX-`=BjXA5+(<^2%sMfwn%hq2wOcz<9yIx%r)z4{TDrId>vsT6n*D7XWmI7Ihcmk^6?vPo+`ib{kzY%sij#1T77LJIr)t8kfte!@DpY*(@EaPK#NBZD@!@j}G9F8QZHR7UILF(;yq;;o>`NNCl3v;@Y2tH^#a#CgIFwotv3;LC>-Jm=+|ya(y{zMX-OB_ZF!X`$lCj6?8BRd!I1g@ucib2Ij0nAe#oQ)wjq#C_<1@!oFmRlvG`(qtV%yB6njh^DKBHu0YjL6c_M~Veky)DY<losJCJ!p0GJRQpIMNzR+h(KmOwJ{xSW~>2<#9R(vo7L-5Sk{Xtu{t4&}J+Ia;zggKqzw;kp;ibbYFBBH{5(r=y{)~@aDI)g)RNE^}c}OjXJ#+T8DtVj1caB`q%XNP!T<31dLSoB-ETAJ|@9pi6<R6hX_Z@16`;o12nlAI(@VWZ`?VYM+dCjLBU*5Fxv}bT{5C$1wGk4cvV_3W@&h3?b{hS-aFay@9Unyb-5)_cN64`Sfc%fP_j<JN?IFC;=WB3z4?-s8PAb;JS*h0#9mNfsF;aw5x80s4#X&S9cz0vX%D4qwd0Ar2e~ypJNo+eFdxjFiIoFSK~VeVM>0fQs8n_&dcl%85UqGJId}-lX-HzCPPWbIFLhA51`#(#PCX6M%gZ?g8{2%gbEdlk6OeF5|1FK6_FO&r7$QhsF@o7Cl&=>2>?7NCG;VZ$Ud0e1NM$3c2?=C1=$$#Ew!?szU`y5gILMHc%O=n-_ku3~LQ73?DlhTViUAe$?W|Cd%AmJasZvsboCs~qfyD3pN<z-A*y0(WWr^%qpfnbI6tSMuSeXyzBbds-fUG;G?UmOL1>O$XX5M(^GP}oU3O+((!U?+l`3Sg+xKc#rW_hf@x-wtI5m@B(h?quPzk+b-#`hfBJ^=S@dZ>;f1^SV}G}9%ZGj3z12pQ-wyF&~`<B^hHQ$?I_eyUoCpy@y&GMx<_gi<P})bu>3ju}Arq}DV!kP=G}t4YGN*H-IsCX(Zw1Q5FGtY`8~2D>^Wi5Tc(VYWf?ot>#B6+|S#gx5xtXLTpti>=NXjihD3d;SCoc9CJ+;o8Bh%OH&<ScIAK`dV<5=L~Pkw=oeX$IgADxe^ns7=Ck7zJ|?7_<=}oGh<xC^yXY&6NXH^g*^3F!v^#xH?3wL>9#N$7^>|uYf0b5gGU&8-9qxIgj)@!367M0<+XDeCVt!3#l46Fj9$&2G&cc6ZfqJL+er8=<Qt!iDBzN+oG;il+H%aXU~m>6cS^Y~#5%zA{Y?^H*D{{s8EeTTIqWC!HpLk~j_>sm(Xk=o`7Gg;aJR=SS!xMF7F&PT+z6Z1FJYXeNlci@x|8;|zAr)6bzu>e^btdX6x$q%J|1*O=mFLXtfBVD!4YiQfr_6yp#~HHbd(fAPT~vFBr9>3*IuSPCMZ618pPDTly4G?SjyK;4_MZ2-~DS^-wVvw0o~8tRf|kv>oKfutEgn3HsF=>%2b?uOCe(86BdZ!`2Qxk>#drIy7%r7-yTLr6LMkUsHOaPCC9|3H<Tx9$%(mfW;@}Sco}LZ&Qy+*(f^Y=51uiKh%=?Y%iMAdKaYGFrGlt^{*Eoy!KF+BV#o<>Pl|VNH;F9-IU3%d64sp(1n~pa`GySTi-HT%bso*~?_&=1ZVWtx^A`iu3a|RxW?MNh<@lx{2@bhODPgAsrUnboXNMO5P*e-rnawvGOrx$B5>6(F<7q2L<rt3&POB(afju;@R#X^IB@*{hqI-%oLQ~S9Y^MVKEap~ET!i!%#VlMfw}RwDHSR;#<D(P76`Lejg)vG!S12eo<96bcaH-H8aJC*Gb_Eaxv_m{vHA#GnLk!@Cf(_ox=Ugs?Z!_gu>2{n^ARI=OVZ_gJAc%44I1&ha57%VLmdI%I{z{ahcS3Sq_rlUB7GPxP$jI7-HP_<2i^)V5icSO({t+b*DLDA(Jrw6X6x>dvJM%22tVi$W)o86@%S}zTF6SPd4fv{v9{p&EwqYn=w1!##!t+eVlHgeCXL9dsnmK=~w*&26r%$><yMdh)#FXzM&@Ylrp-NbkK({lH>G-kaz=JYLk$#v<Rf(P5z)AD8edE)Ov;vF#C{FYQYFchV{fula8xnnU!a%;at^u5d1WYXIMsF##I*f=tNvQ~~JdATnNN~?Ozs@3qV6ACX0p`DP&WKqZIaeINL75a9RgG?VBdH%-lI|WKU+$>j8Vg%68D$5>PCyq*w*bC~F1RCEsZjglFe*r%zV3{8#0HhEb@}I-30k3thAC@1<0d-Ld#mP(A8N2)l)5TXoOv8V!rRES2^|S&PD3>mUnF4FlqKI7mt=aPlTK>Xz9)!}&ZkC42PMkd1!3K$s=u&%{=oGMfUlbSh-J(EyGi@58P4IRbu%fS;i6X#&z^sVlc(wM;TQIb44^pP0k#yU5Di68i4jiK*vy7(bK(x3j5#q-PdA~?P~!1lAdv`-q$d55%(Pm&h)k_7*q?YtO~T#S63Al#&dh@^?*Yg?Mt?U~TW51{ckciv#J0dY$ekA6GuIrTl_B`&nq=ptVm;B2M?SDP>48xGmhV!)IVlr`-7~3nRJiqh5LV5N>W#<<v>SQSXkvgiQjp|<j}*#Z9tw*<e@KPumY6lFnVb1{=*5Y4yEDf*(R8XDW@e9W$a6R8ZnvqHN@tV6=ijQUz_Y`Cc%Azr6!iI0b>E+nAxTk3&^3ekzk=5k0|v*TQrYSwE9%JCaWjYGHhZAx>0|}iTfvC{Y5TY|oZu%P95F{Hbs5gIQ7X=dh?qmuW^6WPh9i1NVQF>5HhgicM3qOrvUdAvQ($#ZmONPaIrg1vDn`rY#vqdtiewc?b*BovIN%`;PNyl6D|{&Tt@ZAm?M9P+B;6tf^Cp?BLdj4}k6+*;(x+B^yAr|N$`;>l6+U&-J!Ld#mZPJz|MLY~7J4N{`33dC>n>cyjMkM;cI!BAb&2IM<!2lUu5T)dw-#xc^il1O7b!SB^V8y5z4x^H79czY^qjpOFQ34XU%^OjK*Qu00IiFRL{r7h9OK>@Xkd4ixd&uyqN94<qu!!qMv!y0Q|wZ$3%52YV$Y0SVlJWlOU8pz_q+6Ig!o5js!=#omXN_tv+%A_g02wi-=f5K2AbVhfwy6o<khxix&B~LGi-F5IUW^BcRW8a6LV?;Tyxh6Icgyr%$;}@sy;_JXD&fMez3^V*uLzm9tn{jr$2!*hIE#D$-WG3a%<;lm8S$~WT<EL(jBF%n1A<SG0OXll(LHDAL1m0O>AGlu|~zMslO#DvL$<kB}$c=;{GPXpj6@}E#j;~6#k%l2cX0tp8F$j9Up|KSsz4;(3dN5`_<1rwnM9(qhQwvNjDgUuEdr2(REfYq;;!_06jqK!Psq~7G2EJzpDz9rl--)KYy~MFx%i-jk-t>0+r*ka}b@4m$C@|HYd4(_Djd4FA$e2cD$xQ5d4nY5H$zDwzD-*ARsz2EGM5ognv-5T9HIB@r!6=*G1g7CA`r%Wsa;l7fC%WEm`WN*2`!IiQbhAv{W7I0k#YL8rtZQ`~@Og^~EsnZdK#DzLzfJD>5Q}ay<J3J$ZOwd3wh&l~3_Uw-Zb?aRBPjC=+4eS5U6eVbYg^sN^Y5N#WIrdGgCm^BrZnZj$~f2sIHoj`o9r>8uP`kcjc|(V>xQhtn_qHHpG-23>f~usky#<M3|G9CM9TL0fc#NW19;=_(Or`X&Ll<a5Vp5n<XEY*{<88?^$H1MkZK?!y-0%qFnzRDWZ_nevEvBsL;Kp4*G!kL{YOM_E3Xv?}uxIYmH<x3?EmpskG=_7*LJdW|CDnp9!(>76F-|Dw{NfJcCVoM|LzLH*ef0wpj)u`vnl5S*d6ZWHXU3d{A`eLKVL4<u2@=S5>-8SY>(g!CINpXEw+mPDTAsDJF_a5^4ahMXV9xcZNpd+-+NP=JBCDdqp!tg9J=e}Gvd!SsN)i9;EpnOBD1M(&;JQn$@)2P9H|!|>My)G8QSW(2j!e*SpyF45{rzQu~aw+`<VaJG}$+NlMZRGv^u9OjrT6wjIGK8)>am$92hkxyvcjyxg1*iKWDe>{TtGA#``5X*0|Hzd|B#ZqreB^yIQluXK_)~^0kq4TzuoJe5jZ(PdHc}rb6o{}>mN$(QvH!m%<e@<@~0GTsRXY6n~_j|~5zgmd)z@1ZQO3WCd;V#X2>TmOo%m*@y56;!bi7+?h2p|=RuZBYrqUdYS<Hk6M4A=YuX%S!9q6v)^gw=>|nlOwjqqzH5!HkSVsFsk?V<u@U5N(DTk?ANW$Diw>pPjvqPlh1GaE?A`s2fJp6$(T?q$ob0ZswX<$h8oX5p7UhW-d-!px!-=f<?YUImpO-<Rhyem3ZcsxWVPt{<2`(Bt{hk6zuwG88max>M$-ll3wQK^SVup^^8hs8`h787E9=K)g*2Jo$mFWbd96xr<Lb2fVsW-l?jjWzjL#ylfhQzH#<bEKVeXUo6D=}U(o;M;gl6|dC5<W8y-NCullYPuO$%#YmKcG^5d|}D7dYXrGg9u&4M5RIr8i3Bn{EDka$gzGbzG+a}l4F4{V56nYm3Zjhu(|%3Wxy3sT*fM*X7Z?qmPxD;f{rsKb*x+M*Q9_-R7E0-7xWFwU)IB49)a;SLd;6JKtz3hC+An1DY_O_j{YekZ7M{etw1v841Tu=$nqu-FI|>t8-Zzn#Wd$}$#7j_O(_Ey7f!Cc^N@Ts`Ebc|IXj-OOnEOqz$yd4r3`iRC}0Od;EJ$Z%IWkmrjM1f~SH^~mWpWPKKB#6e&ra3``AyLHRsg!H7)1L<PD*danKcEY2v^8eyfQIc^-(}>kYk^t2Qv4efpsu%{f2UwxDUtco}AUgK&dLm7T=79^E%z9$*h(WV&NqFf$<~2TCmYI>2;1NQe;7oYuMHV>C$gg-FAkAGV6p`s0R3mJu6R*net**g~F92u2909Q(1s7HImEzLDhBCWvY+)qyuq<@grBZn*3~2@t>!1b;dhbRtkAj_8d88rY#f?FW-tAf!=aDL}KCh(pvLcpZhSluQgdDCD$F*KTPd|jv;;slo#^?Rv7=%MIquuERi8tx*M}p({61%$~@kVW}6Ol8wB<(M07Xuj@Ocw4yr4ymnqyej7k7K^VD{(=c-%qwqk>#$uSLLmLtGe5R30!sc3}k+o+JHxh)?r;I-Z3^k+E0rG4?$MLgwjel5meO?2ub&wxsRy^)T6M4RZvyR#TW^=amBoOl#(Y(UiDBhQepjCmN43d7AR{c5}|26I80gA)guuz_JNv4n89(PzA(4*VM=XGeH4xK@k5H>1xx>j(KeEl4yWvGWqAMhQUzd5Z6Dadk$Mf?Ye=uL9THVyjJ9^y8MCpOOlBLX66@Zhr-H1@U~Yu0XmuQ&2=CJUkV=&53|c|RNd^2M%y>cyRXD0E_b3yWy6PZ68|>PnX$Ft!F2V{PHDsVJ3obc%uG*JB2`>h9*;DcFhC!1ew>)H2Dv-U!90pcPr*C)J1nvrZV1*7K5mp*UPTUBoTigz<YuZ&bm%5dl;PsR`rRB=qHF#s2$l2OAr)bX0iSL>_w3$8{gW9E3@bN}nc!9RW<I|ut8$4M{BTw7{JIU#Nh(qI28X!``lha;1>Q6bBB5v*JEe2g`JbdHe;dKI7g2Z`_1c`91_=H+>`CF2mPDgbrfHsfmY>dSX62Je2mm9e9t9Q1Kwv{RX2E&CLe%>5MlgEBe0?+2%oN+KmbomrOn={`H<B0azS~;?MBLwl@>lhLxR<0v)%olYNv1t_X!Z<fgoNNdc{lV%KW}zY+5RX8HxuRC?6$hrV#}Q6z#M&+iPKWdbV4QH8r;omo)9sOw0Rpr-tn7iv?&Y$6fY^RQ!Je(i<YmP%B1Kdq>B3eqpg8?2Ut&v_@6_0TX<e8D*~S9QDn79KO17l4sYVux5HvETD-+>0F}BNm3UE5Y&(%fxW0Ha~iVfn^R2uEz$$Q3E{?dFL9Rps#n*a&?0Efv+DMaf=*;Nng9E@1yqKmwKum)g3ta4Mz98x6DK5!~w;o(J+N8?%v8+rp}QT9mRY7Dn4bhBIKH(-#AS9nP(3UU<53#m$>50en*@IPu44$y#Ou%z#~@UZJ9k!X@%{Q7Gqooo@}p^>CR!kEDTUNGd^PL~YJ^U^K{UF^jc_-r(8tyt&s8V6ErHvX}auj;NHuZRfMb+^ZYB)M6TC%S11_ZUj^Ef(I`gEZk&{hM|rE=!%0v(YBM<?YN}u}V%qE$oLQmOsVtA^|_$X5?t#XGzMe7De1m@qs^pceYZrCrE&2A@=T`$et8=M{oTJi5bA0Bt}FLK7PUUhG4ltYZ`0CFqd+?0CtEvsMRhJM)N=w0^;otE6S^lzEbuN8NOjRYnL}$TcL?~Q#tAJZOr@vvjfU&rPHx95hdb;sf6{g?YNDP;QS9e(-hkHv~8s*rr(uDC){&E<A;Sz<@!)7CHPw%aJM!NWd!**nj^C5f=zipc7|Qs@Te3Q>2t#=n>kRp&BF*4J?MGBlT3Vpp&!D2X|)KMr7)|)Rr>JoA+t3VUUJmxD*qqWh3Sh~J>?-2?5;LmWDXixsvz#QSC62@m`#Nb12Wdvty&RC<;RTqwoT-Ln_pq+t3vJmT=3l>;4uS|K%P9KDxM)114;#VmUB_|3jWA29g*g{4N>&>F3hqX7i>pP_Fqhblt2`T@kolF)&p-6e_YvJG2zy?@Fw7%Z1{7qM#g&$EuQRj4|7GECVUI;67M6nCur;;;A8Q?1!1W&l`&Od3x;iv7?kmbDo+@zpo2;>A;{6x{5iP<ZWJ1FcTvd<?StV(pWS!56)`67r8!^lr0I5i1$%IXY$D9lhn%9bu+5brdJ)(5#dVAF^i9owBvSkOOQAEPAN}{{ol%$a3nm8=QXaIGEAPawE$aSJ7caG+Ew4Cj;0Hug2?;9ab-P4Xf;8KpE)|5~<jg<^q#>A8+$lKcA3K7+oO0rBB<qB)F(*LdJler90nnR&pe`=HGs)^29P;Jx4pc9T#LlQefBXxoH04yV)J5B@VZ%bR*%@kf@HyTdZKM!O+lLIch0NZSnjf1$ut&VR<Zl|8S)xspcJ$>e4}BpzeGt}3d9j>eCksxi5i;F_UO(V23=RGTvoqdOj#2OO1G;4ct9*rTmIRN42MRzeIohb;7pVjwPywT~AGNh?m|^iR@sHm`rMPmFZ^J2d3ci^Ms@znm){t=ML@A+`J<~2}2vu1f$`5i+$_TI8c)Yqg-&sF}=pIttsWZ>>!`qQ-<@Uf@axmdF%SwT_C!W$<oic4kbwcG!`DI^CDfpL!57h%8(v!9XIil?7HA-qcb5msPlJe&O4}d1b&FkizZMLg;&6WIX7p<e0nh*EYbc>Fb(te&(Wwz?mn%cIB5z^_5<$K)Zj0MYM2Fmo@;yow%PzA)KNNjARr>;UDh&%>qUJl%XNT}mqZYw4r*|caeaUagLJuiswCQPuvgeiZ%j&mws?tG#e1tkiFqFw{7`0$f-87Vp><n24#LDN?|wGwG?B`nk(NEp6}seW>t^$2#eAZR70B<5o)by3@AViR&Id03hlBK#`AhJwHZZ*c`0VJxS!*B@{}(P{n1pr)O<tcS4t!M37_2r?@qwI97|!TO$h@Y+PqYg0=-=yQD@obLRg`vX0*r=B?VgLpClcL=J{foJ#CxX}wr>TjwXSiWyOc8)PWvH6ALf)CI~piW<+x}ZA*;PWl0`<npCswZP1-ReXL`?-0>dbQ;%;w$^ErZ3ZJMBuE5Rv!Gr&$41?A!Y4MCT$25dnqeq;rJC(E`#*SBDP4Id?qN*6A&AbIrk2?AzI`9nv$RD&kms!sj@M0-D07Owtxa@O{gx7Q56ZKgnWJ>;#(F1is2BCS;0-GgMkB~r)(4oQLBmZEvM{2v;dRCS62MW`&QOVH%p<5XBiYU^`7ECHF*XyAQ71oH|EzBCdW|ZDJs318nh9JD3KLvkmdkz4B6z`yN$W6GFbkC`}|@lpBH?}EhP?#4MT0cd7WP_PEhS5buj4UcELq$Yt;bl+RApEZPMr^>)RDC5PL`}wzE!som#ar)j~@@AETKtB5C#vgF|^xrK!N(NEc_AJdN_wKx<V<tD<#mxu)Hu^^HJsGApIXyl=^sR0z6N2crH%$a_zuSFj@Os3pmg$ZdHhXg=^q@v86Ho%X4OKKT>{h(|UqZM|4heMRE8NXXgO?x|Uw3RbS^4q35uleM6T#4G(Sn8ErFGG-Ga#u{v;iZ}*JfRL`voP>%q;zS{dnyEO2YGP<^M`ZUIaR@CTY@h*7$V7ip>RO63UszROunOjaUo^afjq?WrR^`W*gxgoZQ(+}cBdgMK$(xcoI7Y5k97$wD0{U?e_Bqqs2~{AH4`GgPKU=-mDGn5czqjquM(qKhG<&!dyxeF`jbQczU2qzeSEjkB5;dlub$88=k>C3wm*X@-<{4n^l^s(tRqr4TL&s{5WQk5KHWG=~b58?-P_w}&l%SnilyB=cKUDQ2P>d5MxD1_Ix1x14$xURec0w?=2<j0|Y?fM3j!{E_#;&Pkl2G6r&ue#Y{a!$?ClHwf-|r?@P~axYZZi^U(}Y5?vx<ce(ohWcf&yC#OZ{xYEkurw(zpbBZ<fcqJxoHg0TzIO9m4}p^jW)h(ts%Tz-Q)~!t)xwjP*_oVY!gKu*=9=W1X+=9oqfm-$Xp5vVjv)bqrGSk&7elK)iucfn^$ufJ7p}R&Iy35J)J%1l_sSZghkzM0eq`vvPw{QOWZVahl0i6v>@VhT&qL3km~P98he8HIDx26+w=IZhAy01fdQEn_Pc5{(34H<bg)DK7})(Ok5tm9|9%r6nO=)EuBmKQCeql#eWx;jey7mlcGUZDNIJ<@=cK959nYv9K^Rc#Js0!I&%4*(RIE?_+1@GHc|d6NrTq26qAVMY3(;>8fnacrY(*quo1)3?BEG6=tL;f4Ok>4cL+;>ZaO49|Fr$dz>zYx=#)xJU`pF^6r+;cXXp&|plgO}`h$jXss=;6akG~(D~r-h%&#9q&P^%8P+Ax?fNoR>J|b7U0jUh`vEnYXC*Zbd=Kf@hhKD(oV4=yQQO?vrV{j<7zA4YMtva8#`g<fUn|ML|G`h<%Mwv12nrVp#K|f0<`Em`^-SeSSH}<BQ4hXq$`#a@f!7+e8>=kToc0;j95{tn-@11#{6!$omx$OLJbTCX$tW{t*LJzo!qip`EgQWvee1MQhY&r!wNUH$NM1dFbIGm&cFmDm>AFm^4%&!M*uF=5x>|R+e{`>jP1Q32M5p#<)BXAhS;GD+an3xkD5rTjKNK<;4w^{5EO4tqd{N-Xv!O1hWN(85)IZ(0N9whwsq18(E@yQ_0&ItFxGGH!~=6&#D-CUX-I{+I5!SrvoWm)%ujIBd@)UMx-cR0T)wDSeW4-A#Ak-4ro(KGcgc^Tsix9dW=5lw1j`h<!~=HsGD;pm|TP(z!utYC7{6U=eX?`+Q0HzOi^2%_(5J07B65Fc1XBNQ^4OGmwQ5t_#7by85%UFsNzoWTux+_`><ruNaDV!GPe0JO=7A}ae=mY2z~(qI<x^@R|zq~@<e@;1;Sjim#yy~VVskE{v6LY&ITay;!LskhA^@B)~GibsGaeVjJ4e_Vn`^;9UyHuQPCfN7h&U9_XaV@}w0d87>@RR8m+=Uc883b$N@v2(9Az1UL44T)I{sZfLv>Tw@?vw{}3iUyvsb(lZ!scON%r3NU60sI+o5FCy1y~B*kx_bei76btO(-KdjmyMiC>C5~*`BA`$jWfu@!};qOaP6|)BuU}D2}ZX07&w`VsX)$(V!~a5QiYOe`TWhAP;Ye|l61(&fS~!SFOPH@5B^Xa64hMD;r<v|C$_dYAA&?AMp?Rkr_QpiOM{s@NwEQWFgeXck2I|gUaQN-we()pkE4v*T}Kh2cSb?1P#L5(JX%0TeF<%-#yJleK|+H$7lZ#P2(Mx$iXCY8`dZHk0b7BoX<*U;#d>hM@ciLu$Y^-<kPZYW71b?birmaONEOM*Z7Gj<q20&`718`MKOgD~%|?9+;iS#+j&^e`#aKd<n=Hf_UzGsNRnwspLZo0N^X-3sLW5S7Fpp3*4M-A8dmSZ&%tbVQw5+OpJ}DZ>2C1wo>nPC(xTV=&L2w=u8SfNfdNoom2>GLEFu?QTx|<;QYh&~t`W75#XnAv^@z*^?&kKHH$6x#Ohv`5a8fPAeURf*V)7D;%?L)SKBMq?hsiV;}8Q%ZOiguI(+@Q6^G0yilwL{_2eNa{h(p$_3#?m!s`o8@BnXo>V$pgm@{n+i=IPS#=d3759Cfc1+kQa!H90_-}d)Gh0dj>0qWN>y<mz0GqDG5jWPPC0HxC<%kq4dXN1+D`TQo|4lHp-PA?1~Iw=Bg^=8XF#phTdjeu$EQ2KrTjAg#qxa=xw6+r46A65<BB;Xa?mXt@%<yK%`Axm4JzS8M}-K1Fvm<vX}7FVi;MENfLB~%qbXmf(I34$$v$|B^j2(?hns?^z3p^Dn(hS;~h(~z@3F7^F>>pY_c4MWS*rX1sg@ZUO&U+14l}c-Nht5`Xrbc9NCRW&Iq$6A(Y$k%iav2+<^<CtN>h$fTlvZ0WKmOs}@JH$rK<x4nesJgbuYof?l^{D4#O%t9DcWJMRH0XPD$<qSmT5aIJa1?ne(i@pNJ%I9#1XtEEg&=Qw8vhYA#VSvokDN0H}}v58TrBfNV+`GbY)sm=<`r^K5(0!a9+h(GYHgcxnCf|s|@9h-Sucu;mjW*k-QFm5jWh5yR5IwXLGeOmzIVH6sBpy6EZXNuH?P6lBg4%<E^I=WVZ&vkQt;1?*==S(K2ZZLz%9{}Vmt*=8D7oxac?Ma+PZ5Q7zqk)9qabZ^k(uCUN)YlPQsWK?w<ID**snVT+^^7+2vg{p^(wxl{yTcjoGiXybY5yu3WsJm~?BgZmrEH%>!f2){ZF6vG`_OWkZ9T(&Ph4EKpMonvtgW9mg^d+;z4NFvT&YTig~=KlIN?(~@J^3IPF0HWX3hStXN{gkS{G0oozZlBDdOtW%U>j4duSuVk?&lkas>T21+lQ2q?PkSgpk54zHA8)v8bhoRDwP5WM^!e^C5Y%yL<CnL9<Ry5W%3Tlh@f5nkPfNo#7z<a*~3$qk)2gEk~NdO@yfDCfWb05elhn9_r;qO|Y|pg`Tf+rg|$Q>OGqVZASAdl17qc8uP0;!b)8v5{b=&swn}+V=Tk@`t%g(RFG^Y{UZV^8~i}xm%|?Ex$Ok&an>M_Ot#W_K#{=Yd#Oz1yO**Da4KE;@d5_j%m9ez$@blt_|t^iQrnmZICR#f?{ATRt5N!p3Y9Zg(V~Wx>mP$hO9zlMMhK$d4Ua0Dgfzaf1DUVT9DCt`<S05YyrmY!FWh1^rEW*b?vFtSB5p7w3*{W>19KOo)`@CV2#wnkFx+bcg@zGDSz9XUlp7!IVXbpcRxN-vXfCMg0~4WUb(!7RDL|_J9|7Vgl=cUG?G)y^#h22Z4kVmxezr78QdvVq^JifugPaem)BC3wV=vWlUmrfh+A=Su<_h<<pA8reXa345!CuE}l*o#|@e^c+J>cmld7OAFNnFY8CKDn4-}7)OOc&X0h}D*cxI5m+fKa!*;3g*JsRXwxIs+YUtl4BpLQkemKxhD?bm`A0qa}9?D;7Oy@Fe^i@Cd_lKXse<VeGN>WX4PpEl1WYe)c872P2VYm}@y6*OR(Lv4?(Su19d<IP|yyL1Ou}J)nl<C&X%Mb5~4g_U=N673<swD7tma-bI$Y=_IuFAe_V11PF`MfaO&%%?B>=V4o{`e5bbH6qE8kJX?aIJVQ_M{zA`@=GA^E@wK@q3_mFm<BURE=5OodshjgWqTYGfaV-a6An^u1xV_667bPaeOJdfv%`w!j5J@OuqTH$Q6h%ms#%xahe*a>2VdCD?WGX8J%10nb$7_Tc?99-C@7_rfdGh&&q!sq}Iq^dfIEi&Iq*6n(F+)V#N8y|Gdh5$Ld?fA{$mTj3V4ELtW7(M$Zr~&V*l2>MLsl_hm@L}dXMmgO901Hx-(Xm?Cpwuse!+~dfx@E0ItN*A)n5J>qX~%`<<vzL(#{bNEOLCIeFCo!_bWempMp6d)Fu#?iALjziU>DFVUA2iw?OwqsTYbD6hlwahFFh;IeYtU2wt;?x_W>^2p!jx3$Acl8}9at1Dhj}6vZ$fd-dFWp3?)~dy$CYqsFiN--~q;vKEMAtYm@A02PSCkKRF&^j8(HN50Ic6OYFGDin(X;3~=GL$VkN0P<9h<;+Xl`_oT}SrnU@EtDKYFFEV&ob{yCZP!D@I5O!rLP11h*Z)?uw%(=gRW?x6tBR9182`|rkjg!Ec@u921V;_`G*Us)JcteQl9u9D;BX?NY7yo$L|gMCz#Ti|L!|czkl-Yko1kqayWhSz9|B_yO>A7PVUgjMpeQse7*_)a82=yH4@mC0=j5#XNAZ6V+y84l82TzM-UnxL196dN04#oX2JFOz0pU6x+{CpQ;OrkD<-srg3->iJ!;kq|Mx#J)q^7Agm5#E+U{97V>=xT}V1~L_C#h&?KhCmn_+W^rSrtM|;UrV+AJvq7#HZ~`NHh-74yXs7a%}@?M8Zy4^P8G=a06>xDdWgY-`sRdV3b+~J%ro{F;UBV4p5sJYC<;C)kpm7^HXz}b|2?KlIMtoulfN&99lYePIp+wqsm9>m>?6d|6VG<x+#U3f6T>TfQe-`MM6XoQ5yLAe7NXBKoP!hZXFR-Tzp4wnI98llE1=7;wAvDjlgS`ML8RZ5jQQ25Q<TjEZ?6xs1zxOoCqbH;TPryq8*8<V3r?)8~os8@`06!>+6gIb{eh9B-W?oKu+p~2y)l9X?Wm>ltN&atMJ%b)#wMoEhn=GQjwEGfs!oDl^Q}78oFfx{BWD_P*f;#lJL-+`e8tqm%IU|PBrlo1;a^zEPANT!@?)XZjSOCLFD!`D3b+l*?vUrgg?o)5zS>LD9+l1BtAq$Q97OvrKuw-fCsIe*`Ex&E|5-GQc2eL%2co;ZVHouhZ)=_Y2+(HJnk90sSs4Hs}`CItlZ1B9!ssyW9O@X5CZBTDkZLarKP;aqT@ca8_P4^@-2pO#P$~Jco-!3H8ehx_)0v|&*u(gnOacT^}B=Z9X8jxeMP3w=%{xZF$yT^(3ts-gDXHU`woYMmJOUsnNhwMi*p_=Zyox&(FizAl5fb2rkzc2zl04T4FEeR#`Z%)u_7}}ZaUZiKc%Jnl8V+905Mn~TTjzV2eD5$Y%k`s!GoReSfvy81aS&4Gm4c9O1M@m+&<#%bU2GdQx*%11gh7wsJ5+3a8?y~#3`9I{C-=Z6RusHJokW|)u~0*iY0%!DT;VGCv^L=RW6038V9p4rnu!x*~4+m?CwX~C{$*W1!uccc#*+&Ubjtf=s4HQm}MKPO~G~GA5a!SkD;cZ0qI6uV^M?;?x$0-bc619`^80MaZK+{OLM^8sqC{8rNzV;)KjsVMtWmC?-|~WX;2z3D!HR41F2}Ofob*AxJJid4X5a>6E~jNO+DSwcDVUNQ_cRcBu^M08bi^L$Qg<UEM!qFsK7e-Xz}?emTo5lo4D~+b)mGuruwYg!>oG=^Yw4rpuBupmotwN>fE0`Kd2$Lbv;W!!axx8k(PY{R=ZG0*_X=juh&(m6BXyxxA&49{}qYCJA;EEnIYugIk&!I$g-{P2)aRFmL!%&DMPTkz$?&FhKpCYW7O?XWnSDFSjBG<=3u~sOdm5ezY5BKF7OQ(zt<yd<?j-O+{>_%8-5nO)&E&~ek#=?j9QtFXr=Jfgc+^>Hb^Q27fMb*i`w>z8GKA;Z?XNHQTG5Ly}HG50BhHx4j*dBK2JKTY6Ar-D`5jr83RMWHQ6>m@r4iY5>o~@ufMg+<)I>e5HA_G+gogam^^h_v-FQxdG4UPH^YYy<69KfS<J`>N@O^w(*yqddUi`;nV1nEW%n3CKsj=bTgOOBjsQ4_blABD3W>@<TV&q!nHm2~INQT};o%i%l{_%T!bQr;-b0)>_=}OVGJ0MsxoTnC6|_o>GCQBLH3S9Naw}9onOHBI8<bS=THi^he2rh2k~Ku=s~)U(+~q0D^c3{Gl<<7Qhn-MzU`jnAwPyhA^kFK9C2YYdc}KA0;nyue|Bjik&zru={p}^M;i&^@XF=PTQ8`CEQEN@NuAb6d&9D<*d>UC!0A9TkGfy~P!;%AeSu+t$8V@`aGl+V3LbTtTfbNj{8=!P*!TnmE;-fn+vY1KYILf1DpGd*v@_M_e!B!jGL{PtG5}f0c683f?B+@FCUI`p(RvVwb@}yRcRWQVzkn>L@r@c8bXY`MtpwP4pSTI5f=D0!?3O{V1Ld>UQQ=!{ep5J=trns%jz^X_PU{3r3u9h+&ytT=1Hj=4Qhd~a(`Jm_Ra4he;&@)Hp*j1%g{5nc7a3~Tpl$hwo&%TR;(6X)3PyHl_G8qTn8kC`L#v(~(UXDJUw=<K+jH@ZNHY5rn)#Kemvcl=m^0Q4Y!#nbZ$0+{O5L_kKA8@`_y8KzQ@udnDVzz!XrxarzaC#A`z*9$=Je32=VlP7A2O1)~=i7)&5Y@Sf6UYsi#0E~IN0lei;9lUkdjIpG>2vcQ=1>S{IF0(NFjI)U2q>8>${JErEmYzF-fV#qKn5*>5rNitCd-1CNkT~x#F)=GYl>fy_Ekm(FHmY;LLReiNzE@G3<jcjBO5VKR)@YBGf5K{s>j-H_3TUOI0usv%vA;N4!IoUJx?6VwdYGfz1I-PKPeE7jcASs5p0JpyZ5G~>d<T`4B0DEafsC7(hgaT@}TOA*V0CZ>qg6t>?`?;NO`GQT1C$)nkkM_3n~q*@@DaM;}Qlh3<QsFH{f-30%uF&fohaGqW|a+Ql)zaArt$mq@<#5GFB>VC5P#xwz~@$4^h`0$&vV5st;<^g#}7ZbyC7{{;rap7Qp<N6_acdy{443qEoF%94w%Uv@}plQMd}86@O(J$xKy~`X2TcURc6H%(=65cEo>5GF!hR2B1H!@>1B90>V6|j8Xym%2mjaqUXrG4<m4A;E{bV$QMLNyU>=+^KCwjc9k*g3O{Q>_LDnvF3{JuOlx*-ZWXViL=YMOTEyFuHgP-tF!GJL6xy^XxM}AF2rYxq=rT_bf6n3exHQOIj%K}*Sghn^El|>p{dDzWdf0jrvt#6J6%$5Ve4#YL3#iou8pHqtARWxq=34HZZkJxgodlCl(h&j%g<yqj;FEFG7DCDJfJn6IsdKCJSGdRmM#{y24UoW+mB4pl2~;y+xwD&OwI<$n2hKn2F@4z3`@l0f`I&!_Z?H?^4eXJ82rB?=b_NguR7N&2gb$+H+aN_r-^%hRvxJyK3vSq*qnoCmSQ`*Hchy_}%>cnHzq=QUjN@QGt)ap4<yVjeqP>oUu-ic4t9B?pC4=}tENX8{dQIaBHh?6@CdxP)6nytw(giv5hSzXS*jVJDr{;z;`z%|PkK%*8OiW}JJ9N|UlqbXSPb5&n*0?sT_7aSA14iceVWC3d%_;d>{4nyGWn@w>+F>xv#;{Qd`Kz}Q|MPGA&s^^}NY-9Rp5;_QI~p3csD;pVvB~!f$9biB^6vh>Q|If(5VLPI%-0sFQ1-9FRmR}6d~M!TF9pATMW4|<|6k=}Uz2hhUrpN=Qo%El-?g-{KZUu!W)a8dkmb91+rt2gK#qt8w21PgHC+ni**I`_JFt){Pdzdtogt?A035#@x1&}-(GrTvT;{1r1Id>*KFV@&Ev()mH{>j00|i*H*y=$WEWu*2cyUiw)bBw!z%>DuH+8?9s)tv>nhCV;8oHO5^}C%02z0g$4U?-{ZUp^+bry|G@VMNf>^tg`0!rL-@y`)Yn<FN~e?<}`U1FptR|!#GQB5l*7EY4Jzz-x}q;iXR93fTW=2O3)4Y5djMW--}Hqye<Jm8j$Oo7^%(~AH<OOV&wp%E3I<dYNP$QPgOiJF)9*?F$?y=r=X581rmyBZB7aIaqOoioCQ!7zm(cC3FzO+Ip!*)O@-&#KqBNqIbzM<#|#DHDAn3;;O6jWJWAbgbR}_CeEJcSBS!Co46{2RwPTh)p12<<ZakWWW~clj&sVR&cV^hVfK|9WW|ZealwJX!I5~Ri9eRr5i|3j|N!aJJ<n}79BQOR!DKh{6=Yc_V?}Jv)RW5Qgc+1BP;xU=0XYRcBpkAj_j?GH5o2k;su9zI{<W2H0Sk|)b)Ws*RgnlRPOEWVxWt*a1LA_@PpA_^;Tpmhef{elNsemA#U#?#3cH56C1m)fWly*0xsRL;*-BgxDgv^!aoUiq=*}tg@kL!0vCa}+pIXX3YSP!SeRbLnB$&7N_P+%VOD_MTgCZcIyM1H`Xpk2fjG^_Q09SNR$&RIRPAOLiz7zoz#-j<p`7_LYED6KWDB1=b6?F6dN$kcNmA=kSKD?5ydy27x-F-CLmhA)UScp=z!qe23`J47hKW58P~F%JnLQfv+wS|I5(|S>9ixT0&wbkoR?qZpmlg+zOF)4>U{J%Jcmsw+qCCn4EdWI%l9@drBO&W}9(fF!iZX$1hO3aPY2(@N0j&ik#8W>>ag5b)h1&MR3wnuT7U7o#0}>p&neO4E%k^b167o9b&#Z~rw7G{cg}phD;mcQL8Fh<NAPo&5Rl!F>b(YPHN6QAxESqhDytP}PIt#Qu`wg=kqdk6S+HKAC9l=Wum$!M8wml%Yw(|a0o({%jS{=N_jy>=1D%KUQ$oX>D`D^4C!DhpL%y8h61^2I3QD9q|INGjF4tGh!61==?*aK)?0C+J?>q{U&>~r0h@Pd{sAp6*Gut|njpAp;0tHD_3FgspMW5X>VphLe`X%`&|f;`@>3T1!E{JfO+->30WC^($?ufUfZ9v$J#Kut+5!twF(bSbc3rqw&Shn5)&!*!w9V*>@EEBCWm|5rXW9w$n9&#K0Ob5ITL^X5*fTROMIXC>Gp*jwCb?yX5GU#r-uU6dl4;%-3~d_J-MKh%}oTbhB=I`#~bV%JrsgxARMG;S*5ma;^GTlHWYHS67)bwsd5Rs`WC9o2EntwV6-kLs;f*MXW@CaLKiPaYMehT}?o=g^5WkyIMv2!}Abs<H+)>-W<WnML5ZokN!z`WP_nO2{b?pn<BUbqJ>@oVR31q3G>`Lu88{CV@q%eDh-85x1dHlOwuA3L=fePMy5W9oqJVe_ux&T}<^9a<O0-1huP1Z>wD3LLrEfkkI6#IgAj!BTw_ZQND+iz{GR-=(8cKpo!3#dJt)_4gmOsEA@p{FL$xx!&Y#n!UT^^GiH;-d>1B^_b2)vZI*FEbTco%y9fKQLy8wB)?|!UHjR=qoE$7#qEpREHVLxr*F`qC<^X8J3esM?a1#3Jwfq3mC(*~V@(e@cQ1bWXk$8cDAaSxOZwrk5pz4hXk1p2(?A_NJj+!3}k$>+ezd@#mhP${kuGzRGu?BxEhA5F7ZIQrj*LVY2uU$9HAnpfFfd&<MM4>_QE1?*WUod73a?*##A~fXH{$_pC1+fSTtv$*F&A9U183*zX%O0yWBZ*O!yn&x?cEDIv4TZu4V#xgD-h&cL;*lOzapb7sYGD9%9I*voThM)090Cg3)9zEGU|s3iqEDmB#~6EXIOYD8hj0{V_#kAH4k{7`fokV#RKms>g9Dx02B>be4g^E~?+Vd(X34g$+2R2tugS-g5<*?FZ8Vmm@d9lQXwtH?C2F>rjG6zYzt-r*)3uPri6&2EFm!;@$a~YIEa-ZKOip*4Cmc||R8d9-5qt`WDaus3$Msy2mR)ja2<%x!J-TqLHwbff>5o(}*@DB5BJ=ZYhXL)Ll|G5_4TzJ(w`4HkH5<Lv4@b~o%VYyqZ!W&Ju7pWONPAZWeD7(2(=5LFLIFAaXom7l<2e8mZ9d3I2#qIDS~T;-@B|Mfm##V<Tzl815kqqV8g~}icb%@FB}2kL_cCgjkVMhCMzDiLqS8iIB5E746nJ0{J1~B`7HxD!kgV5lEx5lDnt7N`Qx;?Nn9#lh!ZX!k<sQbSKb)a}Naj4q36rDyo3jLp$$pnm$v%Tws*rzVAKu*VaC9i^dQsQ>!s8w@XqbnTy(8Dd4sx(R?t3Rp{8$boawUKu0(cr;>KvV@O2}K9{w5a@dh&f&!rMr34S9|NgwBn{mzR&)K4rt^|7TSJf)0QJ9QaWQ9DvrVo#ZS_g}L!7^f8a=%mA?*0X+rw(G=$7l1>HGdjU~Cw5_B0SApeid&GLgT0|WcbP10T#SHXn=!ClOa!wC6kP{I`CZgl)Q-;b*@)$H)e^t0hP&3#J93f&%F~G;O!gsrJseIA1*}0@u=2fMxLZ*YPK#r#Gtg7@+ATR6CDFDj1{C&PbC%5O$=i1IV5^%=?nM0&6NVk_>0J#S|hyY5z6T5)QJ>WV26HHQ!HN^<6Agl!KYQ@J)QsAwXH1xxHZYf2?P6E{FBn;*TZ6TNoQ&1M$hJfP?9fdMZU(PF~p(E#ri_=2zU1cds>H$p0n5AZSwv|mSn(3R+_;yIgF5kism0uxqT;@gsozHGP=xwZ|`vh#@Kc?0Yld88@u1m6m)6MnCj}QcM-N&K%B(ye7d1|~A^B~p%6?Wqc>7-95tz1i#|D@ZBO@XCHozMn10d|AHV-{N7stpyarfpb~)i|FIa2akTFt7YJ<9|?++z{9bED}*r9v!2addaAUJBbEXbH}(`J6>Eo0(_3Br374z4sN8S61a6=Ke(sC(kV@N8n`_PC%hlf3R9Ct!lvEA+dX?k7cSDa{@zk{cBal$%Sx+ytydco0TJb)fy~b!95q;@)cMzKEW|x6F}`NNLOYJ(7JVgR{sUL~QJ%BqI2m%KbJ8f#NMTrQSE<!7e=U{<HqBTVbDmZk;Pw+6hJc(D)^h8@QMC=rU87lqz!^p{A9AH31+7|xz?mF!QE44<Tc~_ZC%e)xfMSG@=oWTv$fv*x=_O-Y(A(P={|nq1XcR+_el0>}0clwbvq(W&CEe1ZO%@V$tj`I<4Uk(7Vqed>7)x^XWbj?CxW|=8hYl_qEg4+ggW>cj$X~}rjtoX$3<`21MXP?E!s*ovYM>lkIK~O0IL%5v7e$7<uS0Tc5-Pwfuw+ifsx<e5p&L+{?&BN_tgYaKAk|7P*5gkh^Eij;FY~O`D7U7pEs5A1?9rf1c53%tIj%+CFi0ZMOG3!1V~l1e-hz#9dw<gI!C4~d8vOjkYK-8`)_gvI2ZV6OVxXF|lJ~ut!lX_aCO=R-5sv^Tm|qr^Jup~hh7oS7)Kft^u})-J5NMnvhdfE5kpb%TjnD({%_4O}Ea-|OFVI2mv`r0zom$T}GtNI9&_PztyE3odhZUJOTH5&CRKLLoobS2Ww$qkBcK6Y?_#u>xdje#w7BgI8y1k+B>$Ie*=y}{S|2V~u#`c_p8U^-!*aZvxt)Dj$;`WKgEf0$_wao0~>4PaN`(}KNzEWKWgqE4EKF)5FFeuabu-e3<(%cu7;|CZK?seh_-=2m}Q7F!gmWA9?vsVVRC)T8l(qTqt>(cEm|LIn-24voDiF7hhX2LsmriWTs#561BCLDuPOI?I=LBDZAl|%u)KG#l>bM&ScZItGra!v>9I@)BA0G>MSgE6=H5XPs5r$d&~ehU~_j?hk}Q9VegrW>&)fQwpm7=uJR8+NNJh>wN5ny8Lt>nQA^Jk&}-yy7LRzLZ#fxXlmkUNH=LmY_d0OhBzqpEMO2KrZMk2lApjSbTM;LI^Sxg+;JQZ4D@xrLfEi<wL1up1n54)pmZRo)P}{ynVHsveg6?n$gSHasN=<rv|?lwdfQR`YI@kQ(qvehh22jNC{CVPSZKW`T9j3$!R?LH;V(fS;Qj5xzX)b4X;8tCmN|g*YHj>Oc+DD5qg`0af1mwg7I#5_QtB=dvM^yB^z|@1q-z&fC0y6MCe{Yv*S=U^8t6;@u)zT5VB3<wCw&C6Px%!7_2(H-ZEW?|Na4w6{T><moR`ykJ1mqyJ^P5XWHM1%n^Ppr#dk@2roo4F6JRjEz{g?-J#G_c#}kCOcRwe!B8lCfV8#>b!Ep(;*)CJ>We0om)-*S7yLy^DA_j32PL}8!fj-bt+&^s<8lEA_B-bfB}_%o!;n5>XTp|XMX0^feYYy}=i-T|^Kg0{kdTF&H$<3DJ9Ez!LS=}pVnV}_28Shtj-6X4WT#DuB!kEVVbZ-b5_@Cn+-Hm0b~R8(*8l7Y3%)PNT_U7qJ+JNpHE$f|7GuxltdcYg6G>{3nlMQ15jgRuopU^n;Ig>Mo5eI`LDGZ`uU0W_>9IQ5ts(9efwV%Y$Ou9V^PF?cMur_+wl7E|b2DR-t81&qqV(yeSwJhY)8F@v_j66Gi4s4JUk3BwHria=a%q>0|Iy@7N#iz-G?oKlF-_ad(zMmJqw9+7%W8a+^fQk#gkaJIPCpiXK)&3I6Nroj8pxE$Lpir|O^EEx5%nBL(-7CkeXoF)#(443^uaGc@g3E{9AM;N8z(*!yxquXbM2=po*4?TDM8O#8@F^y3R?4J<|QQ=GHcyfn{&3RbX>~pcfMyr1)AEfG=7Dp?j9ES7nL~B+*b*(9N4_fq&KogK|mvOShTzcNv@cS=)2XXtPo)cPIUU-Z_sdhe)@4P3WDQaUZb!@w+i@JVCwBEZ26)2TkL=!urn{4Iq1JJ6=0%1fyMRO&|cFA_3AS5R(LtG$@f}#AO)ubdhI#w^u)WfVftMF|0#kt9g=L5miMqst)SV|QmN}Cf~NFVKQ1RDT~|4QiAoOl9~drSNk@4N$Ato6vk0I(q&uo2Uc$K*cy9}VNf*=Tk-Fsj=1+`J?h<q+h-|aKH%)=*DcLzZ+XfR8T4CO6Tf)yJE!!}qa*2sWAub1t)|9+Q1b*LP;*MwaNF!x7jh2F`b5EkFYZDwR0yD%23MelnTdf$Vza45$(Lg7kH-_n5eHOVCV^`#NelZm}w4sqA3t{R{WOCmRBQzt$#Th1Dd1fPD>~>b@Lo68294%yI+lj;R83T80V*4;Q*Q<ilzJ5GBjyjOotp0<xJijQEomAivonF<2)f<)Q4FA&Q#?%H!I%xb{15iWVlL`Cf_ckp+BB<a7Be|1q1B(RWb7$;ZN*M5(o6^h;R7g<dG>^X8B>D7~{$4_4sIl8YDFqvlAZ6jIt#kq`@$5sJST>l3WBJE{>ns$~Pnn<hGe{r+eyu(X4fYXQK=`Ix-~E{WoeEaj<g6JgDkyvJDsl1w0^DwNE+LLq<HDBUmwn3h1!ylo?Fb_{NDhthIel>sj^`8>iXsu?l7TyPe#qqOIyXy$OwyRZ9|Lg=s77)V4Jwue$J@@UuWqt?K+E^kH%1b>q{XHixS4Q=5Y8CSmlJBCod}sN9hhPqLHR^Plqq(w?kHXO2#^Ytj6guLSz4>kcgg0oHwWcJu|d@VFw+$U*mT2+9mc{IPuQtZI`Hqo8&Zr(i$JC~jQ^p_^W3}kvKsQ5l3PU-V0*VN^qqhbPr1e7O-iGU58x!>`XNm#N1Bz3V39kY-zMAFYn2G*q&+10I8&980d_;eJoi7Bdz#E{va1x0(sB$ybL>QOGKTc&gH?7{w`d>~jA*LW_DIdKXwFUrAHc753gW>IUpD?^)K`WMfe=8vI4c%R-E2-F#gH||n(||ki+PO(bZ&!CkD>txL<vLv5%r&u!R_o?uXykU3s;-bibTL5+aQr&T`%3zMgnWy;qM=!81Y^YP>=`8=FsulwiwCM$m$egZZSVSrR2)Rn(!fzrFyMVk|>48t&>vCkjK|@zJlfbbSmhQzLtIN(*-xs+I5rJqrt~g^yY=U>EFx6j|T+LWD}G^nEX<Wg$Z=rQB+r|JUrJZHmY<mb|F%QVBI*T6OhowRNNuocYq%yrHFSDjmx${wL*}XbsK)@9%(4nGqW`)f1`GhSp@`Q>tTBve;pT#DZRfQkENb)5_2^Uz^J9a84JME%2V981mYVfBQt)q(f9PFY(46iWUVNJG`^Sc*<ofkhU-F1F#oxG>IxQ=YGz#3shvWB)8@cw-5tC%u6XF*L~1+pef_{9Xf^DCQ0~t0_l#;wJ?Lw63a{jF(<qSN1mb^^EX(ZM<hy)7FBWaZGO%1^kcnEvBJ~q+hz~e|d24hytG>|1q#G)L@|s2Qv8zOnS~a#ER#LuhapR|ID&iq%vsRJj-O6g`>u8z@Khp&rzyZJTo$TXt?=BLKbG5M|;ag$Qe3#4I6mfva3C#9~4{A)cW~yr`Igb{-cgoDogjTd(i#XC`CVE5BT24LZn!H%*;-L<6AP*yx$MIgN{GMFiu6aooc)UqU&hUVVhG#k^p=CKx6-lyzYlqY^rQH9~_OTX|(i6a7Ud1}ln`H`Qk80f0(0}dAg^V&2Ufm<^;;2JL(!nDk&ql=M=+(}9_?RZ(fEh=M<9ijGIJx{rkFR)gCH-r4)l?-0LZ>A@`&c}Oxf`{>9iD$&vmxp3sR6W%(5*A0KnAT12ZHLXwESbUwq2`A&ZZ~vVjJ?s@=c`EsV#iBEv#=oR>fA<d;HmLjBVI5q&>owrec1u0hql}Ifb#ECT4@Pr5r{~7PrP)BQ3t3+ixr?5C)(VA~IieK@mmS#f(5|rc_3G&>|2N<ve#oW^8kU;w5efXTySwJ&B3;!0%5%!yFike4Kvv@-&7X)BC{ibT{IZSaoy%Q?N@_XoYv>Xn!l+SVq763t?*)e%3Y)7k;x*`{?>;^F`p_#Qd5)g7d#?2O{ac*KucvQR!A?d*LFNp-x%?;vVlheO){im&<L;+MWig!K}n<oFODr@Oc&9jT}u^{ytC1j_kRD>N)ZQvwDeqz9L7m!4CH~&34oSOUTlX_fisgMD-YY^{>Pe`01@%E)p;d;lXkplLA4b60I!C^VBGkbUv^n&{ayz?s53Bw7&On0~1RuFdLFChP!B+{d5{M8*Yq9{%vU|Z#7`~hBTosoM>38eNgofD;{BD5ndNN^7b2Plt5|HX@ly9s-Z<VAJ|6|hVfm@Q=n^xKN1=%Lb%RkaC8oZv_;LL9~*AUG()XaiAb;6*}$IM+OE|l3&dyxFUcM=0;HLo&QWIegP0a3Avm7D=sq&f9>){D<aRrs%|awd3v<#L!PQ2$)@?bRE8oHY<q^SvQ_^SGP1te|h9=yBot}Ek)6Xja77McPf@m`a1RggmZ!$E@)gN#M&8xo5p#38Xfig)%^6c)&Z`j~QHg*D+^dm+xR1v6dfbb(_PcIG~hwl}inRvZmA;dZlKMJ{{NF^28^HWAqn<mBcpM~xxZFv}VNZK@@$38`i+qrNOS75rLys}5Kb!Hj(N-#mq;x?2C1NdT~Y|oeJ>%=0vC5+P*A>M{9oNnDiMuzLmvj|J7h*u&nLbg^(kbW;wR8MYbK*s8)7|8n}dCo3;p62=(1zT`#`=XUS+u+-S9%C-`T9fr=P+!nXcq1Z6Mq0m?;lF0fhn@U$>VjDzJ8%kXLh`SpT%ICN1zBuaO_lALt(yl~t{kuy=O8w~gv~_(1H1<OY9<^}7DSXLYVM5&3liOv%BAepP70d|x<ZN@k1`Crfg5U}^%Wbkp}cO?^G}`iru@By8(inxyp3#DOquQD0H~lR9NaD9xU(BvAv}aa4|;tQnx0`_r>-+}iI2n{Qoi#%U+jon6NlAscgWZyS6IHXI5^y9=gXFs#Q*Q$Xj@XkU9gl9;vE)kT14g!07_<L3E)&RsDUBAoJepoL=$|ZOgPnAIYH8&y}Knf79m@zaSewgDhjqlD!i2sH)m6ffNj`l8YDo6Jawx6{zyD5l%UCQELEOj3vwF%?khmT%Cn}*SY1v#G!@n0APzmaW9G7p>*ZAyTz!_-*gu94?8X=wAcql80ubfT;gmRjNMz7fKLw^nWP0Vwd({D+i%vd#;bWNWGUI@-<OBYKFP2g`YpK&*kyfBsC2pRj!^OI4A%Tok4j=Nspl*+nu+A+ojXOXDX<t4DC7x)jkG%-ArhEclkHII-&NeW26IQOE;)ksO*BgCrQg0*9<GVMtgCs98&aKoKVohSTHX;VpV&IWmpBK+fC#c^JnN@)q?U+~XSoBc`d{IciWtWUI(yv9nOE%vlAV48yUGZN@ZHCZn<xT=)Xk(_cl&w460aX))9$}sv8Z4RuC1<D~UANt!ztc*66bD@@x44O>5Bw+6F+uuieuS<Aq5P5eu`HE7B~Mc6lK@{Sj0c96yy=N&=7##vMY+Ow*%6+_3a%9Zqxhk}`o&jTKneetiwDfOqn>x7>cG?6>3(6`P>&QKpR>zr33_5OhFr%~jAqYW1x-2o0DPN(0Cr(wn21$-{qQZuEeNRhKP!YdsFJ)%i4CxnA1j7lG-6s!D4KK`p1f;>*r`M~hBH8mil#DaH+<!N=?>H}<f`cbM3^=@z!p%plE_=_(8cH%-aPTBc;6}b47ue&CNuNs?3DwM#g}uhkHDY`nkkAcI_W&vl2kk-u*$z!m=t7OD~lC6N?(KAga0p#6vA&R1ON+o;k($S2O~Yc|H~;dy^8^KJ_>foL75ZKaysBWH*!y#8{oX}W%LT3P%>&o`N5)kqChCtM9w>bb!~d}qUg8Ee!w*ZVzuPa69NSUprt*JFb>9XiPsExbFJ{Jbl(}M@c?N<H-nQ=fWx74O-Ecq@2<n;Lr?s*VCxSE#(`b0|3o7%%IAkLgz4Pv0c>n)<?$%#x~(}G?sa$5T8S9-r55Yb4ky#IqA8<z6Yy76!~&XGANc2`8Q|&}i2%T|=>e@7sM26goA;nZ>+lG_NKd$%3O~hB8X2bHYbV@F1^1lC%G}n!2p4@is89RhsF*zhvIyR)`YC;!BJNvap;2L0MCK96JGImr%S2R&{M3(*8e2*{xqkPCci^RXJO&+2t&(l7BTAgAf13ym(c@V6$JcAbw2PQ$gbI<-+D!t2xHslMd#>3GXZ|J@NfMO<BELA9lDXlvf|}E9l-o%Q%=-qSTpdc?bCYcdq-Ws}?MT_%i_uW7tt-92)@g<+xE8AC#>PrIIxF8$&_;;<_u%-0d*VYKfEc)_hyWhf@~kbQiYM>qtT0A9hRAKB($i}xtD0C4fVuzp9@0pIUb9(h=a#IQ->YpJ&3>d2dv?lNOQ1oHS^ZL~%Ol-Ah0L7@f%=<~nD`UgOWC)ibIPS<HO`)2m$KOz5MJ|+W+4OCa?boQwolaWBej}EW|mT@a774@hNA3r1B{w(?R0G5BFobU?DSD%4d5f&da@=_)vEPri&lMOA%&G<bG}!LILOf+n3+6>u~ewKYH%0xJ`kJEgpX86_TBRz&}HwamqI%^!jLKmio?316-?ic%{f9al>{DSjafxYv)+mz8?m<Xd*k9GxwL*4->NDZ!4wyblI5POXO&CR0}^jVvOzSF8b6PVxl%GcS=fz_K4?BjieNCOGR(398l+?&OyH14Z7|Fsh8bp<0eUd)1b?8V_BklImT`%J)a9^gXmoFl@16twkH*I?Tgo8oKdzsd#NsVwtEgOB**hb@cOoMBAW1WrVJ5`z3;O}k0pS6ejn}aNlQS{B&?w~TFybKaRvcD$=k9EEH;7!Kn<E#XvYaIy$;xqXuLGoAHig~@&b}gmLBoZe@|EJ4cpY#g#~;Cx(`mIzwR;~H1--Yk-fB6SsrR$hN?*Ylf$c{Q0`9-RMNfRAEnWWW$M*WKkFN{!f7$+@l(y_RYJEP|Crf&1nBaKc0yId~AyjTLzzQUgO0<rKB^pQKiiY~XPW=<29aqzGg%Lg!N`?9V7~}Vcb#5n-kk6nNY*4GA%_Q~a>j{wyI$2ce*tM_io9sI;C+RzDZ`b?&D;CwC;r`UYcs&E!S!bP(MYvw5-+KhWbzjF+_<0-87IwP6yl!%?aBmfn7X*E6=-bTHisOR<A~d$^mnMV=jSHauyG8>RG?)kx;^Vxl8SSDBEqIs#!&I|jkYPd37>%HjGAVvkJ;Kds;f2dGZRVRYDVy4p09G|NG~~_T#-Lz6aDw##R}B^u(2NTgwD@2(whK0p8XGcBIM`?j8CZY<1}{RWAhUs6Yyd(HR)P*_fEo<x7eeXqOl_@H`EB;44duGanNi*=l{&0So=8M_ACG3@5GrvWrd3Ia3hg}*=@bzalvF7tf})V19t!oOkd)R>(RwAq;lxOH0#CEYvJup@4xtmWIZ%72*Qfq|uV43Gtu~kT`*Rn2G4)33TdeJG+hD&;!<egc`FKlkw$Ir$U*?9f(f&(~b_iEZt0YVNVm|!!zTQ>B$Dw**?Kyq+R-e7U@tEt?DW&!6zgeTS+MhT+rNb`?J&9pzX3h)VFdK&c!#Mhv{}0grQ8;f55l-fv9Tct~?r&QLnbc-38yfY_$Jg<^{i17Z?XNME(%AWfvx?($|848%er;tr+Bu^sSDtgD>@t&YzdI~bOA-zVU5^!pI+=}Hg@3Yo7h)}EOJ<i@dWX(Sy<C_7E=DR{o)ig~L_TPI*#zIv#Uz4cB*~t-OaYQXXtDL|O=wcVKnLu=R6I{Ag0hOcRiv%e^3-BMOoBEv(Vb4q*|EIJ2=Qzmsqb&*@r42Ph{xNUPGnpv%<`@j=KM^tGLkP?XPrw(H0=M5VAqCvb2gbH&1spb_MK+ligH4^V?3!wx<{<n9@aaQ^1V8rBB!=7op2Azycj`lh6_vPYl21|Qyzq+ga;>bY<}rSuisy*hYz+6(z=Jeu(5;c+C>rQ$z<^?P~cqjYyRxd=VR~eSDkxQV%Rrrl3(=5R>s9fV8pvfT%s0nbYr;#IdEF0jY#C$Wgz2W7rbd$dZ7-3xdB*A<&=|7skUxl*;o>|p(N0<NH)0G@X0WKKG|CR?fI#Eo~5IcoY_tFvZc7<=@5xl)cdE!Ws|Dv&0VF_;(>3JEu(CCrui(~4<XDIm|x3Jk1}R~C*H;>m28qnKGHS^DLj`Ikbihy+8pDB1+rE^C##)TOs}7O-5dA%Y1vY7zb#I%ENYoIuV0^XY0NybRxFq9%L!Ev1&4tQtis`W)=v3hMU?$RB-&h&(<xcYCyrXO$b=Us9$Y>Xo~+W@|J#*O@ZIw)XJ$*)xRzOoL@m;2Hr%pKDL|M)eZB5#F)B@=&fPhrlC@GoEY?7lJ<lxV(GDKWdU!aT2sP%OX?2orgq+<iXxr_2fO~emA=HibU;T~UhWxEge80A&9S(?`Oel_Sj_kQO6$YnnocG~zfpf*UA%Ww;aUVaTI46s9dL7RHd)MvUD33bu0HZ%(JojO`-bEq?{l`jO%A$T7CsKAH0ty-i#n@n3*=6g$9}Wqz8a~)Dm~i%r`w+dp<ZMc77+2nl8f98A$9u=H6%K`a*!AMX;-b!20hu89E2VP#pD%5lQd$nDezow#pw0u)uMh;Kl0L{zYTG`0AFg=R>xB|~*P7C|^Dlk-q2!#iN%k-RqD$P~b&Iw>#%)&{-W)%!(ru+%oj&bvt2ZI$p6YSireBI}eV$%z-XI)-mCamh>swV-TZ?B~)k-6!Fi84NZmrZFw1mBqh*r`_6%v#yNVHRi9IGFRMP96ROYQtfB}fV6Q3{AgK}1Y-L`lJ@+1Qy0K_#6^r9d8=1VQ%zF#u`_!ZiI(5R{^u1T$TtMQB=+t$><r1Qe}!Ks><8irMPB{6H}pnePZ8;(&{Y*62(K5g8H&fS{bMH5>XXN=j(VE4H^xSOK*r_x5pm9-)AZnyiVIqgm78(EeT{kv5*SOhS>NK!HNUb*=0Is))Ts&dTTSct?HQVm8UrL!#|!v262DQk*)(a(}&HnO}FuqZ9Jze95&(&LPmsEX%S@ZQwoaX4yPp5rLCB1<UQp4IlJ)`c;^+yyumtODb9cNiUT^)@CLm$Acotw{B^ZyU#`}ZN~T>w!mo0R-?-_b;#x=>ABQ-7G9EC5dN(d&ia4r)*Jk$(^{*#@U(6*rSfb2?b0L)sL<o0$$HL`P}jw|(o=g{46SGFU()j*{PCO((>uTO`FxXjwz+lefBbyr$7j1Pk6Zug?icl-oe!qb){mY4_waaS$(r$%tS?z4AJ&Lfcb-G6BpHh(1+)O8FaR7Hj|k-9crX-;hIt&w2UhbR&uh!yop#|uginKYG+@|6NzKQ8y9YN)QQ4i$Ac7L>VTsxYb64kV2~`5Xb9tKyAMT(kI?%VZ=J)%|0}r{Sdj8^90j$u{oiF(F5vV3BaR4D)4(fD+6gvPLLJ~D#Irg%2J*bJ_DXAyCgNf417lv)A#LD^BaCHb4jzT?ko<B#!jz0g0J-B;mc>=508q9#|`Qn?o!>`J2$a1-h+tDk!DQbWEXwKzmn#^Tf0;<Ez+~+mFDPLmH)F%p{Knk{jr=yj9lr^a0k;dbN%|9s6GJI^6#d1}RaBmr3*#kd08|J+^vxqm!^%&azs?c$_bHK6#dRQfI9=TEOxCBOJ(`PgLdh*IGI5ls#XnP}GE(>FUrn`%Site!41W7wFB^)kd5>%EVg@4#QHq6peObQ52=XSy7{>pX8h#gQMmi7y-TKKMJ={-kj0Z;+MH-uO4+C`#%$V}@D#9Snd1fSQ<k78)Jv&!?RkvOtcS@C|409_X$3p6nQSLWPH^+8TC#HA%e<|su5i-&=^G5jyYlw><@YzB}-D){oOTk1W=`AULeSSu6Qh)BMud^%#+A?aW#EA-M7ys%_HczV9X+uEEKClJC-`-DupD|-j!-k3f$rs}Zg+E|+SD*I$Ooo|W7;e8TZi=RK0(l<HbU`BkKqQC&=E}LOxvtsmmOG3iSBmX`TVUU_)6<=>fkceIgj_Y|{5Cg(&H7n16itL-_$cn|7M72Iu{ZzE*Rm657+CE1P3Y>mb!jEs??RQNOFXaZ{dLHvazqDP&{GRmoUUDJp*AkYJ!<|uB)1n@7!G7%z>I8zf1x;3@ipO^wR%uHy*R0XiJ>svSw#}=m)uX>~Zn&_RGF!P)VB(?4{^WqQbFlElO^0R)Eezf0?%KbN$p&qMD6(1nXN6y+AhX?@vV$itM};aJ$;Aw|=jgj`1;)mTel$l0jTlfS;4nIYx1o_xi_#Ci$-DAu6jk2*xXLo;OejlQd1Jecy1a<P178Lf`i5dME2bXozCH)c{XeNkk&$ye_AE8{R$I%otz=Y|8!z`;k#Ruz<H;H2N}L)or-Bs@g>O_cEht48wa_z=clZ<mIz2xClt42b^t)MVyja#6qoKaZu%BA&xlvmrU|@F4Gr9B^b}(@)-Z;hfNUaoHDIL52zqX|TJNL)QOTcBA|CKY-H)$?LrwU68lgJ$_erD029%^%ne1``ubCCTql{Y^q>zd&R;$VtgDB<ITR4%$Jy7h*rY}~QFpTKkT)=)8HN&oPFRyRHng=eK!`ALp)JaclDXGBPU3y3io%zUHzqvQ9yP4)%6D8O00hl$Se?1CrE!PPacMC5Bg1wyG~0QX^}=UCQ2=Dw$g(|lVhu`CND5Emg2YujkRhs+@9B%-_}%6!_UqM9qqHw)PwE@2&q)sS)EZTFL9DKPI^7leEwewo$?YnAOgBM%}w(@mdRS?+N<sIMcT$03urA&Oje%Va$4^iltvS{RUKTyvxKenJ5Cbi6N2sfP{7Zqao83%Aml4%8UfL;^=&K(qub;hX;U5S&lk^c0#`x>fb;7?A^+erW`w`fhu+%$!<fgwKak<@Qt6y7br$er=S*LiQsmOa&3)Hb^YqWly<QvI4ivuHlOkPLx$;1>%ZcBHDcJgt0-VHNofMEr5hnWyH)JNDukOT$eiIM3r*;!+l|NEmpCZVi@<UmdcB%fn__xUT>g=%mfiPg=(?IHEC8=Jb~4O(Eqi~@tuC_A-yZ{LN@ck=#<~p9Kg^xH>x^7q_EWKKL2$&f`7CDr$DcW->itkU!>u|BQTO#zC4ew;&MSmV_VoSaqPce994sWVebh%Fjn!liW=!UYH865a0wM45d+)-chnf}wM>u{)$9-5rcUU1f)J%FhI~lHqX-5`aiXQ<lWhze0tiaDbkA2vdPDi2Rq$4G7+C&T+G+m99ULXTbs6g<od{IRysLz@Vg$74i+^a1qMZw|r)-E}bOU9gf8GwR-gQ+drqd9v4klQQcLDg4yC@NW(peZ-Rj+nON#nn{ImrsoE$uuQ<H(5t91Dt_kAwG?SQHk6u}Bx8(WfyJB2NqzsD0HLLcyv7Y6iM;*IgA24!)KMgTsX>=`6MdA9b;X9OW2DwOk&0BRFfz4|w%p{yG*GqX7{`(*<ho)J>ieo};9o%qz>V{_ay;Z1Ld*v2L-I^v1`Og&I?@JZp_fx{b}^?CeEMPk~M@-Tl^mtfR<HPlRBhO{U3QBzkl>1^pIQ8Ly_%Ns%l-CH%!!2xV5B6MtW$JZ122nB1=K;@@e7qqSkp-CN(W4a<f;GuIN3?JgLoK-Wi#5n+$_?2_yeA;wt`QEjo{oyq{7lG>3xdkj@G2z>A32Z7UE`HJN|0Fs>)4P-QUe>T{XT#ulW34Quknk6|rpMv4dIXzN3QwK3pP0FI7z?~}+1sU8KFmcXveu6vM>B_O-QK|HLmX+rel`-<Zr4pt$77?0XMPsNF`wFm1F;*^G>naDXBBi`mh8QjsGO0{~hE?}mJCOfs=yGqtyE~O=o}SeNINmmB^&RQd`u+M?4EEnt|2!uJ_s0)D?F5UiEEA$H)W>Vu;h5D*(4cNv%WY+4R~7%W!%77Iv)SJk1+~;P_rMsZ2!Y%zR4r#p3VYgg67{noN2tHjNNF5aAJ~M>=oGSXBb*MJ=-M6N*e<<*zl;qC#PCfId7L?>TeMQE;s~rZ@Sph@soBm0_hEL2HEctNwH@fhV&4uGDG$%jM)%muvwklksm=-1u`&ZdV{^i)PC+oh;s~3MHRYtR?^4rHHE42Js2O@1J|kS)&+W}(2I$7rFI0u{4Xe2$RAX6iyWJh4#BwYSY)IWjT=w7agv7zMm9tJNl`tXZrN{-=%+S691B5StI0+1>p)jNjum7Q#w{4=1js;96j5TMDq)pbyhj$HPYQOk4=;m=EAgCK`*yxndm|zzJUJ?ApvU1#FSxW5CNv}&-;7-MaVvhmQ8efiURnQDE0dViadM<dn;!{;{fG&0wR2r-|$Z_&Y{o?cr&ajznn8@hx!ZlCk7x8SM)(eqpU0f&b`E(epYZcy30-rG~NrqH1@pG|;ofD<Fz6CpJdCVmh=HR&T5!Ot#>SI38h6YmnGnAIVpi)iiPm;K`A?svfj#dQzD?YyfP@;(}bK~1x6Ly&tE*4KsQCFEP;~Hb7+33b#XCkmn{NQi8tHOY!e>|F0e+_MC2lWT8Ljnm>;up&^yZ-SGg}}D7HcKt9fv4(~rXRUk<GN*#Z9r0G4xfg^z2#z%%uVp@#=pkno9^!T#+A>u|Dh%li4b*6tk4cE?wD1G#DU0)X!Dnfc#0!LFvJ;a*)Of{gST5{rr!^EBjt!`48?=tRK(r|)dpTc5O=EK6V1(t1*0w(;y2w|i)AT43?m&vB37g91i0f{D1viZRPe+rPMlVx1Btb$a1Fxeb+nhSmaW-AL`f!ru?>i@vWMPunP{eFg%qx|ZNw5SR$o)})sY^zq_l4v^Hjr^!6!EY<JRE+&V#CPxKbX(dgY1NMJgl;ZU(s^<Ijt9DOPrd?VpJ2GjA_ySbGKAdo35|_Egt3J@l8$7o-sj)`|R_vpoU=O3c)4v7?dNG{_d`+J^`NP~6=cc4GHHRou$6BiKp{r4l<41f*HWVeuH26axi&pC{+8H`Y{==yk-2Q@r35eqI7eB0v#)&_AzrjoFp{-XAmO!dMIlS?Tltk}FB0t$@Zo<Ej&LC~U1*7u(-K!4U9scbtQtE}+8CuoNI3V?d6=jUzTcOmIMfD+Dva_wOSg58&YBH|wE}Knj|q=(7`CiN2g61&=>0%H4~Cs+H$~Ou^J!$ZWmFybb#PAy6>gOm0G-)D9l!PjsW3zr;XA7>OSf)%^~3HII<;BO4l0AKBWw&+4fTX)XyU_zC|oxJHx0BoGW}RLI#mCO}5)(DSDtOj$u|qPq40y5^noZz1-XHg-@OB#Kq`TtAz<V40?o;)$aV2d#bje_J2X#GB6WmCBg0q^$uP7&vP^xM5j}Q+|7VVhNE>ozx_xbAj^r5c2ccZTCUCJ9bznk*ko=9+9g6L8mjQ{b0L%9Y@&>d{H=J7S>i!-k@h!hr0tcUS2YuUuq$0sn63+vWCg0gd6N}u0&-bYF0eo^rJa{2p(rakL@|Tg2;*mVtB#4UK5_b7az=K3}nS4iVSX_;OC~g%fr}S6epI}-Mn!12<&(#qp~Lh!pU-t6b*rM@yuD}+vQ1Uy_Mvk5i}V#ylEHpOvG6fC&JWMs^+}~pN-IDM<~CESdaa2XF_8`QPjojQuXY|BEp>HZqAGxD53h@S?cQad&X!<Vrqa9P7!CxiS$DOo+2Q=Ve3eI-3idVE#MAyDn_t`?186A`95IlThP9lXRNK}<arQZ(g;zxc_lcWGV|H&=O=b+)m}}V6~DK4fJ+_yg*ukL{fCg<NTAQ5a-Ou^njw#~sb!u5dP;paqO`7oN?1=yKAx$|alO%-^_c_qL+>ef0b(yGLHS*vwvm)+ROE=m7j6(oE}w(b4h3x#CEhmQmiKLMS-`p}ksm4t%Tz*$u44;x^;H~Pl;Tgby}NCv|8@*-a#*o|zprKxrLO1<(R-nJzdjIah5iY>W7rGt)RFgzS~gxt2l$OI_YJTM#Yb`8644hguu|j~ULOF%vMiVK!Y(Lw2J;JX7QypuhH+UiBFzag@{Wsy6C$?=9>hi1Al7n4F#R30pQRo}o){snH6?{qzv2R@me!dzt1+F6Qw8~{aFX!db#@bUrHp<>l6#o!r>9<RkAbCxD}Z|c4AbxyeNqWy9s)KEY;{t94^eO408@>fe^vV4@Y2xya(!=9vrEwmp=fkfIF6arJ62fzL1?E4-V7Tyg9(4_A{g05iUvZ%#sc!54x|%YJGFa`!xin$7!AQ!HA%uy6LLmidPEx32gZd0NFj(ZeOWZKtf8NUk<Y?665BaR<H`Sn|8<o~tzuwsl8`@)DHz42>g9&+0i_IxXs+Qb%Zbj^fwlB5fh$Kti-D_q>@mTIJ+6O5vI;Lc`cYjko?-o98hgt@RthhG?XIQA8EcV{%(SK3cC@8Yo&0Ehkt)bi;5Z}|h`7Z~?-)#NFrVSsAZ}nmW0hWPX=MOYEgCnnQZ2k<dw(k^GAHi^RDx!sVz~~cd;qpKbemv=D|ZJ1GrF(AJ#!V9;t~8rj>O16!B?>@veQ2DqDX2AP0u~Z{}j(3y3;*%BL_&FuheMKCW8On-6F=4T)>ZsR*iN(nj=y={(6<ZM^nIri|!xW5WCG0YVL`U^kS6{;5lzXyj$HZrec|AA;8MNM4J~gOh|=VU$t!SN!g}(Gx$<J?+>xRUG11q`6*aRx%!5?$<8P=>|5gSY&jx43R|nmRvj+q{KXz|97Ui`33B~?P!sU4I7c{YA|pQ?Qk}<-@(}$+@Zk1;cFSkS7^f8U`#Sa8aNwgg%@3nZ4Vr3o#iI_!F#ZN9T&NMn1maDwxA&mmXtupHI@KmMzea-t1irS<=SnD^H=e5B^aByXrDI`D`3Jt*eqeuIj!&)neR66oembO7!=(*^d~28H-0Y}Z;8Qz<I*Dacr^7;T8p=#i<?^1PL(0>;jJqrDd+y@KMZN-Rp+H>2jkTx<mPeJcj-h|b?RiIt86M|hSl>%^4j@SlNa#(O?y9VkK|9OLg-JH;4rq6Ic?ZpZ&9L#4jJ5u6x~uN=H<lYG=zdMnET7ri3g(r2h+I%G@KKyP{t4~8__fb}EcCeNiEv$K5*V-uFbZD7F6$;(UPS=PFponGl)?9#x^tPxM=%^YNQG=_>pHnodri8=8hr(;3g@c&*T)*`T%GAvwQRu~h0|9e&(w)9g;^wqyfS(!3Zy=<_WvXMrt1nC9?jMG6$|~<0gArMF}OXFnNb{8z#CtVQ?g0f&4pYGe^;Kv2jVZ=`*3+w?L%S$1+76Pa@q!KYK$V2w#H4?^OUli!VSxvMta9!j2oNoNrL**>Ni+~A`u;ZX`M+eSyE{qp+jhrHUS=^Hfal$UE(hdW+j_zCS96yywd7F8X-a)n|c^vy=d*bPR2~HCLMEh)@Sl;8U#o!IepYi-;VY|F&A#dkCh`ttDVoyfJdMtmZ42qe5jamRT1COZUG7h=k;IO<YUV0b!FF15}UYi*VZkd4bHmA>_EjlY>nRsHAvvpo5H_wPWR-q=<V(v)&v!_38#Jg_(yUMx`E?cbfC%&6FxYWsIiQBQ%X<`b&g4ZC-O~0kgmk>>h{US-2m-gNn7U%#DWwQpmv@M=yxzOExZ0I>(68605XtKz+}}7vgQ!$XUl2f<uq*M2otUwE(^_yhk@hw(|7k~X8ON|g-05D?{bA1_yKlcF_Q!bbySETA&Gg5O2y$a&RiM<0-;VKf*;8@OK!=`3|9+2z<1Q@re8C!Q~g$WZ&6dCznbBGcPm@yhjxfo&?{{_l1)<t9c6VpfW3YUL(z)4Vs9-QGI>l%5PmJyymaleNk_vjsTGFFI*wbD5Kv=B?u?T#BiJG$pzF#3P*E!KG^0k$S83eB(Wx2HOJcMJOG!$I2j+y*Xx=w2iin|($R(SRC6?hA2qCvo<Q-uAz8KK%^=T>qW5zWg_z8Psa}E3^vA6IxC=9ee{X~885%-BS+Ub^DZ$-Cr`5^AkadNmqX;D_cg{st;GGz?4*o>9$qB%wv#qp_6_Rytce492hApm|B`q96me#RfHI5)@LTgQaK<Wn@xK?P<NGV<$45i+sk)ria-DVy@RX57o)JJz&04fOFjcrtKQUM|$eP^}XM;D>B7K3i~vIpr)0FHc$nM4NozHO2IlQZM1h1UopEw$M+v1?MloB9iJUcJl6Ev5Rq64PCx3vzxftfOW}ZTeOj&lIQav7%6Q(3V5fePj@~z*_cV!rU$9gCI<NsU(Oq&a_dp_^IpcdD(;VcT#9C#%f^|qnU}qr)NOW(`6V6@2JY+xMM(a2!&zG^CEw~VFhA&n8tW&KXW1@ikRmw)`d>a!YjlYg+5>uU0!E8nJVdt^okzrHWt@N)m>mco^=#{s;9~>=1XHySwt_1nY&|z*#gLJNIc#r~Kji#JEB*~SOHJM_4Rt_WjcC4vUoiuaU>if6+d)1Cvxkkj&F=jVi8X!uTG8^2MsYEzTbN!b2G*N%i;DlY-GvE$NH=D6EJjnHUr#|X)}Hlt0!8SEi6V30x#O;6PU<x>u1yu%2MkEG<P^R*-r_Gxrwf|ODdWhi*jUVBRy53gbl?gj4UkCnW7tZG0R*F0rf^7~Rfo1&`ZRd2ff6$fy!}pr-PCkkm;l}}xXf=_nG<kt-Ma%-h(j@6mAX{+=X{D0M-aW`)U+$<tyA2Oc=77g-QkeCLXaNIq}5@=kY$uzhm2_4ZS3a4sGDo#Or7Mp5dq#$TajD~$c{kXe&J=KJTe1HcSTz47mXoA>yfila=au)Bs2Mc0WIRO<wSZ-iJ5J3RI((gVTW1e5pv=2BGJWtY1}&aa7x@CYtS+r7QC`E@3puc<vt`|=Nq_WVJVx5Vn;gfRF}*Uo){RS86*SBC3jbe`nSx(7dt7q6uXo9>Mb7BFm)xg?D3Y!Xi0<rp1evSeT#6eE)8<pclo@$y(e9r$m*71z>0K9!@+X$%)ut?NcW4rSDWlLd|Kl>-1g1vtTv{W?!mFc3b0QP=QYuxPWg#O8ite2$aO1FxF0tA*EYhK+Cc`stA!YVauD(qktI3FsP2Y{slY=V5;llLa-x$%@*MqUHQsHaZhm@9O@avkCRc&9CN^&K_I^d{&b9#AQ!fhD$e?b#2_pM^SwSG&W%{KvC<2H$1~ba2OdP*7UD?ntsWIwHQ3g^dSW4EN7aYctDfM)km{za2X-zF}2kFIuhmB)s^qyX97lfgpS)$)J;?VR95rIPw@cOG3Nh=^t3HVCMrU!f0;L~&hHX5+Ka^Os_CALaJMUcYp-4kwKv+W$J6CM6zqx;*fhxZvY6_xq`jD`*AYxuD_n|X~vqclD7^mT7pOkFtA^Q`Y1oB%co5CWir^6<}5K1m~hunUCQ*!O)W5qCKy`=$pE!xcX63=(}Oq6f>!4DcT9Mtfx*%7+D{mKqNx71oXb_OABa1*n~(r&(ELx5o@_Jpu+A!1awF9!LY&uhUuefuT;$(;mWP>5xQ6QgI%;BmlIxlU+%Yb?75%hVuGt+jU*EBbX~_**<yNhPM>PM*F9yZjdIFa-}MV*$TYTodau5O!Q_eS!3hs2TGPZ?D18lr?VSlLcp3{@@C+{i(e^SD=<p5Jz@9Qf^;hXlLYMDHf?#++wJK{o`>gq+7!nD&1C$E^tAnV*-AKfv!|YKqZf?Y>B4Ut3=eTRnhhlSx~|DS$y%(t>+w97=V;cM#65z~rse@6%n0MAj;bmWG9qk^75!eo8=>0B@3j4W8Z*d0W)bF+fsnSAfIHNz<5{ekWmw;lewS2Ukt2&`gYhW~`1%1tZBS=z2*iQnWQCw$`vY{8w<old@$BKVqafPZKwAXo>ZQ!kl5a59vLRX85q-2{A0_+y9x~3%P&99V*aj(?k4z}3trdkWf#-<FgBshf?klRK(}}C72Kx<(e+rg8XcgTo^qC6uDe7=SJmsROG75s!{8WTm(i><-R5SrKofY8GD=lf0xqpuN%lIo^*tZ@`(sFdR@@nFbh<;St?R(rfzLM%FW&!AnY=<c`VwJ^H^)z_JTi~7m9iVxAeCv;kZSq7{zYS$idO<6>&@b*5*_H$~Az+EIPKV}U1Fd-tY7a>IJw!3y8dgCPEME|&o(~<cU_5qO{>#rteP<$)6b#9`#^q+r58P_?Z*E9IoI}sn$ym#wi3W*(zgv2kH>k53L8jTIvziWe4s#UiX)ml*#cJ_hRdjxplP!p+jgvyNQzGr{1#!IMq}p-NI)<Ejt=qoa1S(6Qm9lYw6({P>Op$<kKQJ~)%y52O7FG%|PyIEtyQ&N+eU%?*&lBB#s}y%01%eyE2(jaeJh#>s%@B)(>!z0cD#sDW?&Jn4^Ge7jkR@TXN>b^q&DyMYpxzC<J9c)-KovPcXbZzEdklE~80q|d2s1aJw;q~jrsW3&tl(Ct_&iSPa3c*O^jMbGXgZBbc<U13%tp;7en`)g<=xa8J4rY$ZU+>109mta$gI;15QXt7m+S=508Q(;5SI=IzLuKu$YH&mP27@oKpl+;hwcRu^MUNsx?{TS*uvGd;fxH{1tkYvvqtbK>2NWtWg`3#ZvKMGH7)SJ&xycx0WiyeLe(2V17)_8LXA>#qTO^z9p;sDOSN}TQaHqnV>`WuLPg-Hz?CwHVff|a$hv4YbJ4ex{1i_AvwJ67cYD^PY;prBj&r9{0<EH$q5f2zOLVF6rUYhB4g7oYrv_fMjPqc9;K(_n*9{)x4-}f7?d4{F<YzC3!;#D$NlpG{SlIXdbm|syKYOP{$LkyC$ML}WQ-Ko+%L<GyQTNj+GCogg|IAC<huNhcZHRn+fw;{=(zC9lVWSKoqP6i&DlrTJaeKsbwXptfa?f3Q6pszi8;nb!wxJi=TwhEfslZ`YgO9>nOL`lte6!?RXYV<<Y2EU~S-Sd0VE_Z&{sPVsen`0&9$_9&9d`Yveqig#Y+*xa;MMd*dQKvGl2&5{`3vLZNT5`&p}oNxD{=fIR+jXFW(2HL18HtjGzg~ohShT#U5op1Q;(*<h13iUqHJ<j8SHzSJNZjy3|?|A40fHq{GpnP!PFHwoiWK3#7dHnwg!i|dYXrxx?g<GXQ7n>5imB0y3}dY%f430jb+jAr9ldm4p8qaTUYrQ(60Cuf>Y`#>k5IRXOKr{JeyLnoc(|hkPZNka|P3Trp|iH#U+o~Mw~>urVs3#bdA}h<U25iI>?ZzyJrN!x%2EI8!WAHWKjaiTUX`}{9?;0N6FdH3HUZa`youbR!OQ>iFlN(axk80lnP)sFe}JG$*TD!AE2Ib=aT|$Wks_G@?9Q*T57pH<6spZAJ$ODLr1(GneHWB5WeelEq^^gP>4+2x;U*}gPgGzRVLm&75mT_Q)<#5I7H04TK1XrCW0QNV{vVU7xwlt?JE)K?Y~uzK*fXCATnM#Q?#B;EXE)3!XM}ppc=nj8+-mjfkY5}6b~zQxby9g`3o9z-sG5ZS<VVJP9n#i!NI);1-Se=wb{t=cL3MC>pKGj=oqJ2q*xNmJGGKz$&j!YDqYz|Szn?`WD28%NiroDY7?u{*SO~i#R7J*;IObH>9-g{rAe(RUWVp<L+iRy)vy5&Q<|TS0>NoBrunU^zCMR`owSUFm*qO4Pm7ioEza_3Qz^^j;QCR5S*-dkhuNZ}(MoU>ePO3Gb(8vr43$6)_LEv~=)br(nmb71hVJ;hP%@dp28SOMr~vF-o!p^k%D$GloY0%`+x@=;RvErtX+E`AH6T9qj{CpA;ZNH3XvU#<WOel4$o=m$%>KBk;q9SY>Xn?WEpI8b&b7S&dl{3OiX-RJS92B$eG(z>_wYifpy*F?8Ixzv&f6Xvz>vbxLn9lQNzP1CV%F>t?J_-Q;78>!J1(PLAJPI4uGPjkHEnteJ9dbVH-88L9hWaR?_bztzDK5R<W(|T%c`D>mkNjPoIHF@>Q_TEvjr;KEHIVW^SdUbkk0~N=Vp`*7R0t2s?(?E+tOBIE(+_^)$P`;uv2{6TP`f6y=|tgdbA46*k!v<cjido_Z7Ql$m5<ptmuXGBT$^RNmSUyA>j)F#<o1Z4W&$E25q%#dZbOlQ*U&Z@;iLgZlB-=;2Gx|u6e}+!xT;tb3VCAY4B5e6cvglmnm`VYsQhM?fdqI8MTkGBdyU}$Orh@WmsRo5d;%Gp+QQzr9+B}KNz0cWijAMb3mn3nqu{!Wel1)!8S_K0g!sPV$cm#UIuNhe1yn}&FYjrIdbSWAMF0xWlr-Pb4gA@xv+qGl(gFH)TY{mJnrf4CdZx*@)tHANcFQ(gNA1MW3kN@CtgMJfEWjgRDp<D3|h4x#n(kHclV7f*}6*gZXm-%=vyzPdk%oKVqMdmYevTO&#2m9zKZt`B^x+i<6M6r1a%xwXJ26MH7T6`EzUr&Mx%fLlr9#6hHo(r4cHT$imtMUJMW{81>G6&;fLeor_0KLNO8N9M^AQb3UdI#z+i!l+VGIsnbYz;GP+tD9pY7(!o#(~7%P-s;eA9|oGnPDi2`tdN-mnz%u~!*f;U7s#4u6ppiKA=i3tYdQG7%ERTQ}oj<<-Q`IeLkT^cKU%<Sw8Fk;5i8fuD(BKmEMCVnO{(v8!;^S#~1S6)T4XwrpWX!10v&AaZMtV}ICu0;ZW#2tD5#zRyf9q?~3xFm?#-N_*fbw)k$&y$GhZ!(F86}cQ3tSjJG!No?$PeJj^BuR#6kjpDapD2sA&pR_*tNWMuH3QNlbih<_JM^Rsu*R>w#5t2%W=o{S<5*;$fjB<gXcqImzapf0Cas@`QqLci#<a`0hz&i+Us`MX&;4{PkN}g^vbNCzob=WBy9i{~0XQwR_qU9U6q8Z=@RC{(5t+t&n-~eWjX9vTx<#r>?iM6hMXm4;uqgT7<~V?eE0EIji6Xf+j$u1cYa~jeZX?N|W^*%H_U*DFSBG2>9Dg_!Eb26#3|M!By5uVGot-vFsCEX!95^uC(B2B8x}7KN&Jp7+E-8BSEC$`@!^BAH?P5Pie%B&Qdc<?aGs&+%DCGqk_WfddUoMN>bPBBqSAZ0*v%8>98{~ongEN_^RReNBuW$xuAIJbMb*j`t{q2QDR#Ft<YRAkYKDWHFUH{^uSv6y^NrP{Oh$F6KS(kn7-#Z#?phgygbVz9d{lp;=p~cnt_*v+GVN(poTIz<ybBS=b1_G&lrL$aDN-i1tRg!TKe)k){OB?LTbd}V2_55b`;9HiIEe?4XR|Enb!7{PQpdef#Abhulxm^O*{lLI&ro7+ja#X`G(w)>;vm|)=LRJ!aEG3TB+0!5hGve60+V1UZNq;S}m<p$gUK|0!6UMOEzrFg7M>!NqH7Qzo6J!gW$zen({dtkneJ2n;>DqS0nACGuS91XxS$dx9-O~w630BpAuWT&3kPtWH7-&y@{Sz_3C#>(-CJA^`bIIeqvH@)ICBU<XPdPs!xZgJU8d#@N#hL*ab$L*5%XlI(@P^ry;d8!4tdYk+v|tVvj!+}lZoE^amwKu7T|eGTkIpe@R=_M0W(8yB?@nF{vHxiBx)FgkBnP+>TcMAl7Je7<og)BO7O||UutO@j3+xxGN?i;s$}KHYexHIj^~n{?IpsO<mOeT<d@yUr_EHD(ScumQCkNaaB1a#>FV<H(x!K<(d_QPrv<;3aHqX$-v=|dWq=kp6K0ggo?74>SCTU^i@N?)C{5Y{NQUO=s?l|9vN5_@UdHF`;Feql9#!WaWYHXN@#9!#Be|Lv6d-5^He7c>`uRp7%o(x7af<XUXKUuBvWrF9k--Kbi7z_vr$EvYU*VGXZ0QyNoD+w;bo;E?Fj)?e5SWZl+E_mA|ZKE}vXbtHTm$Gj6fc_7|!NM9*@^r(yCF`?Q?y`|}&@~7{%fx$|l2~pNB);i#^#FCd_nrfK9~T|;NR~^9nD<PKIk!G(+W1Q*rQ3p2`nctjtgKsKpq7LjHitu)S05M67zWY*J<SJp5K%5fUz^17rU-bxiO#u??K$wHBLw6@|8?UBg-T|4M*i?4V)N_U<~lcSu0PXlR}T)25nSM`^T&r_0oGN{VBUFs4)<_+{(Mi>k6=rm=~MMm`XjY&Ue(A3XBeig{t`aeguf7nVG3HPL<S$>Q~{_COhh(g>4=<JlmfHT9awwFhl3*9mHS?xOGQ44vaIBgUB$=U{Mubk`;DR|QrJo%f>DNUGTkI|+^(3MsU^J1sJas@L-fkr(sr}jvtJrx0r9f8zu>M*9x!Gq)Dp{$4<yxy4xYj<XtfiVNrD`<Ti}pG4gTlSCMxtr?jvGa&`kmtN=1=*(M~mGz(*M+N?6YX(QhG}T_E$_2eA8QyVHEk0ZHa{9{rV2!q{yfVDkvjP3u)A9k2B0(r&~Gq0gz}U*0WTNfV|+kg;08cc_|xGzp{oyX6gi|G_m#wSwT~m~-EI*;TAaPz06RQWl-=Gc!~Wg+_xC^u((I--!*Ci}ue9nna9$e_IdM@f_vd)K?kP4eMUY6HY7D&b@ausqPjvo&ga2pjx6^_T4j~hIzfk!b-r*-rlk(x1c<Y-ttQHShnRo1N8La$8LEjlNo0@f^zMDFBXepC`ACoeHr&T#0HcPqKZ!`Y0kdTAPB;Jr=F=HZdXa#T5nOXBsBNrsb?Nk$qP<TqGA*lP#2gZx}r<o5%Eu#gXsM+NEhCjhFX}MQ{8ylSQ=dGTmc+0z-2JhXe$xuvN5y%X}-Z(!Aqh#P85CCV^N+)=C<-x<CJ;t+e-}T>3hwZ#O)pa&D>kS=O1WEMh23pD*Md-3VglPyaT68P4O2@%3x2=`il|RrQDSH3)l%>gZP3*e)o+rk6}P1m0@d<9BGBA=YK#rlB|GkpzT0QMUad!uy$~81YLW*@>gVejf!2fue>ZL6=XDKJc7~3nVzOOQ=)#2m`F-lBRn)kDhU465*VZsB7lKe+0^4L9c`kB+gX4itijWWgaA)4!*f#=g8o1^Q)sJ<vhXHxC<5}%MEUIjTom!u`98PVpLH3<`zATw)L>-EQW;T1(!~uY9EA{MO5u+#C*nsn%w{%A9_)W&oD>Gzn?mTD+xPi?RACI2Si*`J%<I(X8?)7GEtb;=)@cLNp|LNODJuS2SFN%l_|bnEn;`Z~ByzRc=b7vJcS?X4qn{FA@@iSLR7anz;%0xwq~`*mM<E71s2-&^JY`}vF|6CL@c|?7@K17r@A@p<_WSZ)@7tT`vrNN=Mn4L@d1%Esj-ka`SrToIlLtd6A!ca-34~lOh8dvr^D?UT`oYg1w@;eW#}5t}-M4eG15Cz>Gmq>XmJaYZ*Q?#C&DpBR<9b-fEQ3OlSQB(cIuG~U^%gHk1dlwpcMhToX&pks{;XT-oF9;Xjz(pfssA)UC?fcw&Z`fH*zTx~gD=ET<&5<MudG83=Rr7UlP66ub4BWt2Y7ohp5db2Qh2+b_cHB+iwThDQq=o{w_kCvhK5_4xCIvffquTzi1Nd~f?8Y$9X|ia_kj5m`G{Et9=Py93%U*P<-!y7M*!6JK<GjD=PRY_TBm~lvIv8={RK|5j1Uc|t-sKg+H(=iiA<%nqRd%F+%HS@f1z6ti8TA8e;$#r9Yxv&J$a%MFv`l&d{m&S#&p0WpX`Xi^1_pm4Dpss^;f}c4l!yrvaD^*3fk~Wom(j$Yhk=_W^6t#At?f<&GH$-&Wv!Y%I@^g@jog5A2$M5E{3Eldi|#W29g6t5>%25h(?yiw?~Di(r1lDP*3GEU$-c*CJqa4waqtYYHfb23wCK*?{YT-AvqMQRBEfJgN234%)PW*y&RMnI;&y5S>jzey=OS-`-}1g*&FOWY9%{I5Pw+1K6V=Sh7xiJq%!LSxK;!o)9J(yS^H0SxS^{z326o(sPSa(l?N8VH;tQazbvah#-nAwX+)ItC}hH-{WvV0o%*XTAS@aVM!2**EbzIRt71J80UbBgx8%_7Lz&;VD)2;kvTK341QyEg8nG7g|8pgjDV^5LSzFKGuo~1K%gf7PUaQ|Zz^8SmTYe?kIsYynss@Rw;xaJFxK2XY5g$VX0RnF%qlWJ}px#LNFz#2%x2z7x!V*Th{IX1%o<-Qf3}Z*rroedYoX5KiZ3bGgO=$Qs07DS?W4hIk>4yNR+pey-qT4#k4fg}_att)7T+_rJD7qSODIeXIT)x)6_GBlk_{p7X9jpo=e0q;SK4b%qPC=}?3{B&hq$;fCf!x8y{d*k9q34ZBAHRXPMq~}QYTEEXa92t#Axq{uf9Ol)C0irG6srvS%hQK5a*!GV8)R8KZxLBc3)Q0Lc>K+X%&d`uVrddm+qKiyF33z{J=`^$BV&O;1W^L%d3%-*W@)z5Fcw5eirOO3Pv0gNQwLKOHezXSFJEW{r~M7gSTAf2AkM$eF1m33G7-c3MKFJ@=n4pGs=ClbTlN+nc#&!j1;=tQ=~WWASn|fz0pznB;Qn}HnE9oNb1ny~rp!GTL2sEf9Wxt>$=3f6gbbG`8wJ^tZn_~$@)=mP?t|a0aeC8&;ush+fC&I`bHB^n>qiMRY#sW-*|iDq)}{5|GsP#K@@T10G(?b_W&-2|+#2c}<T;AAooc}NOD=Li85IS8)>Mf)?hH<1$c8uBSJ5pVU>r>MCE;Ivj3H$0K-iL-rCI1YnR!;jB1bitgY$QMT8?_#ZU1E-^VaKqaCH$|LjVj;Hfj<{6xYbs2$aav_gm6?!YYBhEX2aDL8;o%bzIwGBp)_|(slS-BXKUyf|&Wq5M%xqMmdP0L@gtqAk$Ji8X)1zKW|zW2qK;c+o=Sa#G}Q(GdqaL77QS*?FzW9IH<ls)A#2_joCG9zEdyD&J){+g4ZYspK1>cxX6H`2r^B@^o)`#N3PI739>He1n4LaV>x#x`WC#Z!zp8I7X(z2bLk832T3iashY0o>2^_Gu7#>mHY}7{wF0!qkKWN)&@H1@u|s!{a`%bnXIXC@#Y1Cfw*=5oF<T0R(aMY^8gu6_tPr|U|Bk}8OIPsfOnW=mjbEWZdxP*R*$?7TXEeT*5E)(ctO-Na1pU1R0C?WtT987XC(zEB>p%U||2&Ie=FkVFne3}5&*~Gy?p^U^4hGK{Ag)O-?9bp`#R2CRA_H8|Uk8q{jT?DEjhW<_LI#~b%ELCt`jgpD;=I8scI*6Y$Z(rxWJ)9_PXvHUYf&5y$_1s>SMBJ2*{EMtq%cQmjd*5&z@a*D0;%OVxQa&-iBO@QGu#~@?4FSXY~#Bm*||V|JT6#;@e4|d5%$$f0L0c+Ob8x>C00eu&ysudr>cQm$zH(<vy=Xx22ev_Mo+a)jNB+VZ`H-0Ihe@%8L^L`2;!y?{dyVw%ojdeJ)_I8Cm6W-l^*pC+4H!*G33@E7HRYT*f0ZpIPGAqa4Ojx9*<=UR2J_h%%rjsYh3FU?MkCv+^w=Hpu(Hk^`!y&k$>WQDiu-LBV{SsHd(6_ypVPr@?+)st7gF!V-?Mlj6ymucWdKkF@#pGf7uB!d0f$-lAc;{@~<1x`Ip1B7#gZT4BKFCJdMxuT7Z-G!jiel!I8@ZsS>}CSpZ|F!81~rP{HGz?XIV2Yw%o~5O6Cf@C*_z>70>`_1jjHIRAy<g`;LT;$>z6qnPgo%jn2LWFqf)Rq@=y#114B0j6-*Gb{ngnhGy;FOMx%rLYO?n9wW|q$f)WL4W&+KV5%nIUbF7iFmYO2xtmh1db%--FYoA*t=KoiLsJ=c=LVi?M7*7|5_Gy68cd5L9;+1?6wN52?p;&(0wfxC6u<Pep9dd1qRBUxF-8amdB>&{Vlhk^F3ae>!6+6jC-|6qj}4*?86~>HmgJ*d?gjD{Yb1omc8NO;wrp+Ts-s&^wX^o1&c2Y6WvxikvTA-8-`a`Y~1hgtI0x}3EK|)_8p`hP<F8dJ&oIHK|Y1P)OrMWACkfreo-osQlii5d7<bG>f5Bl+biZ~lRD5bTP+0Rr)U&0lrQbWtf<jcK5J>)WG3u9Fm6y$u&3`#l=V8p`-ccA4H6S@ju&PK1inc^wu|Rss_L5mzTm2F3DPg~^4p0b;Bq_jl722Tq93{X_-?_Qki~$}^WM<Zgafv~^!`?i>RZnn_rjRfE+i0BhJ^Fw5_;IkwUzJLK4<`86paF83f~R)iuiok#U5t<E+NI4zL{V);9xS6z8WXA*dYqzynqb!h1!}synE|0%3BfCR#g|csm|gr&5l5WREplkuYj(LQ!aS6HEa)TjcQMJJ|WHG$Gv}&H|dibpZ`VgOaMvz--KuYgh0{C*BLEk05{<S3ay8svr_@CNK8|q<9xKhf88*4cEF%wu*_vw;ER0-{FAjSs*fu3Hfojo1nMrqwX6jQ!rp(19yxh@S-f>j*e(U{cU5_Ez$6FQfFwaPPN9u~x5pi<u}vHp=dBB_VU%#3dsKIHXA9Oit2$n7OJSPm=KzTM$po-RpTxPQ*ZQ)j0Hd6uIkes+!a6=?E1OyV!?N`E6#}&nPExD=nPr--)_Y*48|SOzfKOw?(=@fgZ@!o7A|)<BWzTufMkk;eJ&KsVQ3Q5BCp8YX5|4k#CTU}URqW`fW=-_+Ijx58lQDY2b}7ZfN?^=7P1`m1>+*Ve?_CG9l^rKw<V7lG`JlAJNlp98*y3=;bvOrVtrklB$GLyyQOB>&SvJcWm1GZJM%`@n{eYo|$nYQ)cj>R~4nQZT*s6`1ru^7w5~lC~RHMPVn4jsXQFcGGTo})6b^rn|^{%?0?gww*gtKZGA(PdYtqw0>FOua0hk?*c(H<AUMY6HuSX5gjx%k<+>&5p0>2&6;98W5>?<oC9zIW=iCZ}z@Yx4=!vtP$H<JGR5J;X!BTD1+9A!&|$!$d%2BOzGO8KxnVp`ieARE(+x1*XySaJVu$j49r=zVrqjhS8PRw3&~$&8R$JxGh|FhEhw3MAy{@^AO3K7`JmKS&Ve}ogztyX@l+-nO=z7{zlnH81O{Cn&l}EJ}`#b1S=2wN{{(wy0H-aItkRsyVvDWUsD<Cjs9diV{7jnK5bJ15C3%9j)KRso3sXLHCRX5-}r@$IolMlr;mqA1&VEE17?Dk7r<03uolGwp`d@K&5vA9RtbY+9Lw#w1ZWFEI3KuP$fcIxC*UzNuEgBC6V_)BmpST55ns%#*)`@N^EcZ8&EDBQzTypSS<ES{(CAk!FlH#mCGPUPu~_^+1<q={yb{?$ta`(f8Ks1E6#PY_z!Dtc%FJUC??N-3Q^Q{#>6(0iN176}_DU6iL3DBKVhSDQj3`vkJ2&g+hR1z+$Qxpg4w1<DcbEy#aiH`@$o&YP;axo4*adHZ6v4Jqph)DZhb?Gd4LCj1n6UdlK(kK1FyNKz#MT~EUg(_5BFCz{i<u#Yg%QOPIf0fUtNPl)v%UZ0T>QZg2Nrv~JL6DO*i}{9ItMrn{d<8?L-B-pNEDK{&8XU+)aIWINF8B9hU{>TCrXf$B$=i<S`El1HiepwkT;NVgR%2N5wHGr6-ub*0T|rVf<H3BMjD=V4M)nta^_0^o!p17M9{R9ua{lZnI?@OY6Ke71Iw+sm8K~*c~a*JU;Kwb81#oZJ)ospiPCiX(R-wk8b4YUqn5tDnO=2wSftWsCd%xknHfv-6s;$8?KF8^*_QZbvq`HQiXTfS2cHY80wMbH%!WJEkgQ#hS?f&dKSbSU(df@UIRN3*9niNZ9gqDVyLisnbU)%`5Re@N)F(nbcKrb~`zdidz^8AzAgrJHff~AlSRN;5za<@CB*jjrv<f53#=$$9AN6^wvFB^<I@d9pG=*Cnp!k6;s5`IuIie`9Vr?p8)V0|NDjPfoz??%#2e40PTqF35nn<~s&+8@aSxJJaq>^v5Gisz>p;uVH8hv{|eFH#L;^&YLyiA6ui7!2<!G@j4{>1d_N#$w91ckv?hXyQ1sbpLd@6(CxKrpFX)?D4&v>HQS@m%+T_-@j}M4fN7h%HZ(_;cc^Fhl^b6key~;z=xLUGwRh_^uwFG%;2O{*45@W|wq<m3+72IrtWdL_dok5u9~NLS;UiwV~1>C6^$FVI0~;2dC{;Kn6HrFnXK6b~~rkNB*|@!qYu0@k2Wv-xh}}CO4Q>b*(nxh>he)cEM9JGJ3wDH{$wEmq-<nqt2an-b!2^D8EN-o8pFCrWuIgm!uCRpGO7q``Vin<ayJOnX2vZQu1&mg$uEhyXJ?WM?Ij&nP*!kWR690UZNZgmzK)RJXAPqpC6>}C<q7mua5Fqx^fCezs!-Y!g=NyMsWfwl$HYBWCI+sA!(kBCfq$#!Mf_^7TlX1vU4obuvY2tL{`}bh!^|-SMfeMhqWkJ!G@>f0KUSe9|o~CAfsE4*Fz}B%S_m-2=;kBqgi=R5kdR0vu-Ti!+6=};j&BdIL|uWB2_{(B-X;jNG2jq1cQ;P?g#sf=N?D*CRC~c|1bO+A}2IChkqBvQUQZY5{aqr{erC#RRIJDBAjkB=M}~zg9*+OVU*x22&(E1`;&8s3PB-Jg*C{)4t*c`F=6CxgMrs3I3EzRp8kE+3oPv07h}QT;cCSUZD<gsw7xf9P#+0P%os3+E#5+^{b^sCNOw|TG*U*MR-Nzxe@3n@74fQsUXuV%tgFniqvii3ZWDGpO7~>I1f*0M`~MDw6nu8~LDITvU+lma=LmCEx*Qb+$nQe@KF9YUZ<)j&!&8jeXY9e~c^5T|JaC|Vp(KTs$XRR7zhI5!$5^5nz}g+VjK)31R6orWb&{l`w-3UJLyG`re5-y>IGk8Bc-X6aJF}+~FVMS+fNAZq`bN9o{btjNUw?(Au>_t!PW0AUBOa88|2@uaZSuK$K_ab|tDg@P;S`l&;z-*^oTc+5gxNYIN?3BBsRlpKQS;Y*@%-IcVtD{7lH9<f)Y68p;8L7=)fKN?Z_oc6L40tGA<L-8bm&P}^UN_BM|pC8!|Wm3p)N-Rru(S<)cJ`n?e#@4mT_qV-jKBRH<+kp>cN45z9GQ#Ga`r@t`q)cP2+{7&Jzo-;n3SMaUul>lo1Dc@|E}kC!qzJSJ2YGmj5(10CGY}!x4(6J!rj1oEN8kSzK=1pJ`^Exxov9w%E#U_%gYMDmi11@hlw5f*I7frQ`-4frPkcU8&%Mi3ut<1U5Cqa9~2By;6?;g*E7X(5fFE7b5F@S|O~)M{i(Zfq-c)e!>*-P2ClA;KIBHo<l!`NkZ`C7nFtIqus^DAq~N*vl?JZoUI;g#l7=HSC)k-Vqk$*Z1;;Di|X$7jV6C2FTJ`AP;77F-*kDAzJ~^okV-;S)zJ4>h6vB5U7T!`cOO3iNuZ){sZqS-I9KsZ-kAhz{wxEDi|7Q}X#&_lc3N_n?DP>h6t!-jF<HoXJ22CgPNqbM$N}?h6_nF1U9esHhs$*1^Nhz@Iq0Qrf}aAdgFs$#VJ-h{LEATRPCXYSvA0H4lmW`o-rT}u0QxK_kl9SRa3|@wHBw!GWGyo!x^!r*qS-2#(9?^Fwp!6%QRE2pZgCOKMc5Mj6e^1YdTEnhf!zWeoP;k5KFhwUp*cON>RCATi%s|)YFo~b$VpN=bRi_Ja*b@wOq!k5qY@2?H3tF**&3UTgPJa~wK*4$YJ0G^oSSw0K4pzBn;j$OjAyTmX|&_M=HGT_!Rq1AF}|Bfru>}mzfbhhyqz+itC#RqB8)bw3<r@SIl`gVj-&T}b%bWk-ewL)?p@<xAU<7aOnVJJi;)s+q<D6s4a^dJFe>U3U@mJShH~NX6+XLkp@a>VsB)brqPJ!m_TgabK5Jp-+B9V^pt0?wnp6qB9h$mpPP7>^3i&!DlCJSJL!!be{p#IJM<UzhgnWl^y!#>FkxI9FCC4o-K3Q_*)oxu1t|nW+@I+{bWJ-IX&0=mk2tGiu_rfkTY3HvlzEs1795di^1!bymF3=KbfhPR;NE6=1K_+4ab;Hf1>jN&d(rZgOa_;yN`b(!LNWE^$iZM)Tp4n6qHbIlL|9YhGp+$d6@H*C#B-&*vCj_|vn4+vzPY2kk-w~KoMV?wxE9n+QEsay#&H*o7xK!`u=vvmAL)GcoJ78MS={q`#O2Fr08135@Hv^iNvROAH**;OTkg1r%UAPW1Ak2f<%P?c~HrcG%eW8PMC{NF|4eYcru%(|2E3%Kgm$?8Wpmy^g5e(H+q3SIhV?PuzY>aX@14%`X+J_W*utrHXLGCR7H{jUTUz!BveCh*OhVF|X0mjfWuvs=C$iUg8%;H&gVw|w%-ZEelcV0zHo#6$L!?OW>FifRhR?D#)Bv1&E-`@WR-fsa(aXFh6l_L4(G}AOwFp+@Mj*_9~3t$gQFO>{l3y|Z+yrguJ@{<@`-q+d7NtbZ|+xg+z{Tx9kCN{b2)h;42NrnyJ-U&|u!00R8b0V!3Z1ES~6NEkank|IEo8Tmi9jvV+RmpkxZb981H-jSr0T-zv`c%^ko^nYyJ$9;O`J*+hn#k*(;EY|*H+D>as0TrSyLId!IAKyVPZiN=eeF}+4*S|mGl0T#&;)nnVl80#g1WJTzWi|2?23-Ck~*|Tt!I<O#73fub7KqP(5v)Vrhevj*XG+}U+L0^2rn&yiI20416z%Gb%%C5z1O|QtUb0zI7zssl?)MmlhzcR8<KvWIQDiO-04mkB=k9UOMGL3QB>FLf45Nk%jOGx$A>{Xu@us?{+Brcfu}1)$n=1%9yReV)#6Zo^VC|$qZoClx3GE`x_#TwHQ!X6%<HCLQa#<c%uizblapJ4byTrWU=^g2?ayD<uS{0A#mqoF_m{NhWOU<MWn3t2RT_#kH)1F?AfjaH%5WpqvK(C#()Xp5+$V`LX)1~8PJr`@H@&RjDhx!oP=WuiwL4DJti0<8OA8U=FxIJhW+bTLo$s0ju+`A5p>7MWNYMtEM+YSJq7?-jnxrlMa!JJhVyv8=+e+0KPIMV;%_}bCYB(ybp4Dtl|8Y5hg~*;eFVR;O%_xApnojM_><fnR&yH=;<!XI8?tn`Bi&szxxxbsNU;XTkqH&cPIC`{L+0v^n0}s83)9GlT=D?d#!+5hvOS3T`bZYx=y{5QnGH+$C)%y`Or*f2$VJq1Dyn?-Uhug3R|Mg0(0+!g33$E8I=D^U?tctRZ$%P}aC@=EwdWBN&0ZtI0pda@CS+A&1Vg+lTTETG32$Z1HXT2^y%PMND*T`YsDHXNL)qt92Gpu^?_p02#u5TaOj*e{dAA*Ta<dpnqH!2XJ*(lW!hj;A$=_wu41(t5CXNtKE0+nm_cyB6-qvU8A*QmuOkS}*V4WUPCtg+>t^k|xzGlMYKLmA03njPzJ>By#HD=Zc~j$xfMrDZ73LiL5PkoYJ&65aWjidL8wv}7{?AbFn_gzx`s*Ut`#{-#eO>8l$+`ahb&AebZO(^gk?X4=qwgr>SG)&CSqhUf#Dol1!FYU}(KGxmGlPGs-6HL1;m4-%eThw=(q{&#cYcg7J>s$J8bMkrX^MPPB63Csc~Ot-*|Aw4_jaesgkMJGUD`KY*&(iiEYI=9J~`xEb*#VaV4)-cJKF?IE%IuWty@$)g380=PMpr=s}A1OpzxMWt&AEc=%eXw_}zRw>J#m=IFl4?=0jcru`HDz~AO?qgS2MIjAb*7eXj=46ZA^qoivM#W#LT&Ipg*}8fOuZNXh;SaMInzZy*d<5n;6=zU27+G<%QGNWb|UMaQi>(;7cbMexxRHpjW7W*s0sYz=))=pP9FvRH#kn4i*-l7>az2+#RwT7^O`gS{XH@PzJEsC!mOh{3YyK@j-Gc+C}f^sIDe6#lZBr3ypg;%SYcOdTN&~R9}4;rSxt-%A5vqfXLkP~PMt-dfTWR;l4!OY#Fh(WhnWUOZZ-D@B7n)SxhjgJtKjUhJ;fHU4s=8wj+xU0#SqRRJ}`FDPD8w41g5dN|Hvn9JPm~KVU!yzWr@Z~rJBT>_ZO3W*~7G=LBf8{#=oiFUnouP4gvQ#Qm*LrP>TdRnoUeXvTtZd7y!2MHJHi7viTZ10^!KJFmB_^K`P4`b-{L;goi;GNI|RrObWjziVxE<Opa=-x#GeUvUi5n#8*?AZ|+wUV9o!fNo^yk&9>5={_%0Eq{~qRz|yC49$Zlq8zkC>K|^`Nx6FonVfZvNsf7Yg9FyBHLm;zopGnAOIHj#37sX2;Z!E@hFq3;ThF!_H)8hg>#Z|1DkfYVP@$qPvQjP)#2I_hQ#{@G;f@QJ#${2L-F1sqq>M_S?-Q|$mz*21CC6n;M>ZeDP*HI~*n#cw2&riM()pNrimqg2YB8c$*BArK#_3(Us&vJBFS2jtpsXS-VbxmMcO$>Cjq#6?iP*C&3dr9k%gypF+(Kfk>roYnPD{s2%6ipQhH|z#V>huZMbt*6La)Hd|+**m#5^FE20fDNBO<cYs44&1pVqi%mmd$TCXq%Rs`!P2FTUojk-L)wGiP^HDnI!%#b)Ottmr{l)e>70;O>07Noib-#N-YpuIiMNB;{3t`a@z0asDuw;e-&!X^}KN<t5*=eu#YI93B7M?#y+thM5eD`GOUO0`Oubsw8!X7SOfB%#8@<CKr5FbsWY?$LduIePm*Fv7cvzsl%6PS+B2vo7yHGhiyB1=RiO}SmsyhX5y$|WmvB{Jd#V#1m7;Aj<*9fK*cy$`<RrA*0A{b_skG_dGU`CO;8>11uuKgR150_C<jPh}e2YdS3wiZ*%_6Z8oh~3Kd|qq<a@`*7(4+V#Y?Jj&Gqfg|u@{`(uCU^!Ok2n?Ekp)`!Cj{O0#WNk=ZH$(A#YyvjG1sH<ey0j6$_Uh6?$0FBMSslGx|eKu_2rGw<f)_G<#pbvI^!KH!msTDIyPS3Z55vMAdYEx0G)xlG6k~?FrG=W?A<Z`b68nQOI9C88!FfFElM1M;g+`cGN-3XONt1BJAlo({lAO+;z3<{vylB)+&btF}Q!fw}_A(_MOfXz?XZc!mRxDH#m;@Xb^H7^ZL~BA4=09O&#x}wGFHMT32McA;#lx3ABNo#{~v$^-(@Qu5?{+8m76KuJ;Qh%T^f9JKr70&@*5>GfY@7xx3q^=4G7<u92*td9lGmefDC{pWF7F!AJdXfRpg@H@Kte9Q9UK1CD(6cY3>`WDy<dX#G0Kc=ql0O_Qk_8d1(r_NKo`WRsY`*g$O{ORFiKsE31l-m@1V|EF$g`Y}AlOP_Q*RVj|%>uU~b&!JX>`1AmvBLpFvZlog8x=HuJ0?}X9q7;NCt;!Mzpk3o%KuPx0xPe>b=C}~#z=qP?{Fzl%Km0+-J+tZHqc<OcyCEAk?)5L?wiwy16p9ZEmI&VR+rv^orcB>z%3IVAKpcm81Uh7baDPtX1PV5tXv-_vFXvr-G*Q2Gd%*M)`8<iY%2jF=E~Ev?X_m&C+^{$)MC9#=9`e{<X!v;w4l4rpHrLO?*4?Z6+H89q-n4xW*fB3pVX3LhopgPkD30tJ9VU*cB=zwjq)h|H^&6N3gs<*Ci*L$_1I5Cn^j~je5$5N?RsKf^wBO#F#<s;0=FfW(=wH%RRmG0aw<sQIae`ISvPfkS@AC8y?jr(g?N(HVX8RFq_N-#Vfs!c!>^?Nvg=|LKZ<(i0K{_i}dH$AowAzOMT5?~SIQfBc`$=wfeP;QV{RFJTpHN}a(NEF$#LB?<%;Z%0UoV;otOmF|2>a48R@uu0D*agIywR0ku90wWk<z-FbmYzXi<vvR0hr-IJpJ7mDoEKd&BIzVKI2j6iJ!As)L&a-rzLMU;ST&3G|^r*Q*@`hOwpBXGy(P4Cb2VoYs6PiGnq8rh>u;IEs}A3R%U{%kF_D96vJEPw(sLgSqz5s+1g;te2@BN@?=JWhMdGGWlgM>>ol+?520l+qx<+1?(-425vALgx(vGLgT)NFor(}Q0zYnYOqHgt?v;{XJ+Mt&6GQChMW<T%uruu0=~7TU``nyp!roR87HJLzHxWX5Xz^6;mNYQ>+37M)M%x<zOfzgo`#mKFvgk<S=xhL?+I_Z-xz#U$21Sdib<vqP$*jmN5+-q2#?#2~Pgg&~0`j6vlvsGnv}zi9ql{h=UoOfd4TQc>E?O^9%K6h-421M_<us$Sr_7Bm_X2qMkrG|I+1$ceO7vF91IKvqfKfHd9H=3#Aw1ME;iMR6I@8|?yTT0<sw|H-+DFH$GDR4x9kp~c13cMIN!!*J5Nq9$V{z#yVdSvUA@iKk{Stx^wEG|IWn9M!YIzIb7?cdfzy-)CfnV|6_H#u+t!{kjuVn=SVzL;O8gcM+xAMJDyWcr(@`6?7b_zqYY5y2ueB;h&Fv6T*b_Tv~LddiS!xc*dcro?HVy`H(>+wFmsm?cKkfDIxDmF|`(04YEpI36}W31Wszdh87+t7Fmq0{I`Wqzp#+yEPuU;F~7XdZ_?;VeTHaXvS%`X7f{F6GFuymJ`SxLsA}O(lM$ON*=g>G)Ix8;U$cG1ec<p}^mw?xF?u1lU@%5tT!yRemu9y<F9OSNhHgU#(^UXVFb?y0r>T!%A-3Ks;AbjfotSCyq}0j91MUNa1M)J3LKqaxn)@lq!4DAJnW(nEtR1c=Kvc768nE!p3K03}nWbN=Guh_gT{>lzh!8KrSd04<Y1rcOw>k!P^mWttqGlE_tY^cG@^V!t@k?m2qVd-Bnf~wJi$ohXGIx8rpetgJw^6U?DZL2gs`l^}x+#<Cvs5uFQX(pW4Q?Mr&uxD=Cg#WzK9u3x+5uf(kn{`$hb>aN;%;@P@Ggmdl1@FcVh0zqbV`wzO0qXx=r*?zxJu@wacjp0&nLsC^^>2!4Ef6I;JG+i?n1OvI<cnAna?L2QD$!$bG|#+z0Fu_UD>aRut3aNN1oj1LOe=VS<TIzPdm$dzAxI@YJsDvaPW{*i7#dK%AUlFbP~VE5p``(&L=sME}Qdx)Z1jx;1Am*MP?J<7SCWtA6(W*uFr{Heg=cNAAYXrJB|&w5IL^~UJmeq5$}P^3^KiKJa{lxvIqGXGQDCDt`Shs$Rc%6S*OZ@4KxFZznNl0KGWs7f>G@seml#U=Ch>*o%kk^FVq#9;%(N#3hPMT_19(&j0$U>cZ{K><N@CSbamp5Q2okx1f-TcU9RYvSB?st466DA8#rCXFgTh=>V{;-g11z?6K7mhQI|N_!ZywIVzi6&G&xO}mks>PZ;OmgmE+OqE0W^F+_NoAsdqKOd<|U2)U2PFGEbiMnSBZdg$s>x0eANHYv>!z4CaiY-=p+zkAEU2(48-7cb0qVm@N9E`338l$WmG%#<}0f3=_gn@y9NbRBGsQMHC<FE`h@}pA<uFkLAy>;g7Qp%K4N-2?)k;X7j7^tg)1F`|H0i^-^4{3OwID%5Y1VeQQ!0-ut>KYOZ$;$>{A+j)B=%l;AM>$SeqAIe70M0LiK+-+b0#gxyHmt|ykO=izUz8xBFLyvhS3Vrjt-klEQfqUu7WF90W|Ni+Rk`Ri>uey)CO2Yp!8#XNxlpDdb!8%UBPh(9=#;X}Do4HH=JwA9Lxpj;$a3MNUrMR!YH+dxL7k1OX39oL!Q#<O=(IiPKsp#7&lY0fVllEDc`>$rAN4S{&(O4}r5mzL55kGBxA;*vma21+7Y~Dnx~sRPGQX3W$^-v9FaxPlo!MxRdqA5`UOK!FC?Jdj=O7(}hqHhzAZMW-K8~LsvF%4vjCzx~RW29>GAIMdP=;<Ef1B=G=yzU>sLne!cbj(F;$Rf>w9&$MchM0Ok`TodoZLj|hkoKFKIOAE-oLi%eowIbomjwB9Nx6sJ}Vg6B?=>wOq&^}tpt)~5{ySRf;Yn3Ml`E}{jjm8JI2NqMz|){2Hep0RoqQqpNk)(_P=9xzE5LZ*0vk1yjpu{`_~*s+w1=HeNXzI+b&<fF?B#et26je7ZpOYJ8N`R4Ub-6+eD=-92E|;C{BfA<pyV2IFN@52eNRag_9NO)fMD)xTz=l%o5D@^F_9lS5}7DX@%9;t5YFag|)bL4s9o)d#f5>l86z7*~e^u92|%Ca3$P5*sQrFtoj@QpcuLbKs|;|*J3=DT{=)_Nt9x0U0piMo<;mp3Z@2VNet!}gK4<=&!V7177YvycjngH+^-^mJD0JSYr{_T_TP#GFRD^*UFuVMb&)5Rco9YUG6|6jjNXmVuuVf7ZWT@Xv;8k}<Me)0`{hDH90vkH3TcP5$Xs5pX8HUSNYgoZsEc5U&>Oi}e~T?jKWwSOnl2dGP<3Ok?{Bn@*E&gJ(3dMnacSQK|6L->btDo5KpD;6+}TU&B_l+T(0k#6QWeu;!m85nRpSFHwxC?Yo#J<+@Q^92<EWv8>(q7r6dvlgRa5p@@_-Lv)SjyARQtJW?QOPhXJqD5lyC`tlwZ$(8`NYG$<V+0?6JMA#bv^TBDKDoOeU==W?)t}%Q)!T!K89B83C}wLT0&LZlm{8*RP+U+jZ!$*LSqL4x{K*<B%qbk;CQz6KFw)$3v5REa-R-c{cBb)DBRaIyxI&9iN0Uq0OV|%ulg1ulp%ZoUV7ba}w-#$g1>PmD~SqC-?HcG|*a~eEM+$;bQ+9Zbbn7=L^<v>*kL))%*#zbZrCf&*6s5g^i1*dk-UWT7R;!{mZ%J=~;byx^w+$$gb(5o<k@x=|?qPv3->Gxmn*=Gx0(<DCz5lyVG+L#ii{K`Q_frX?}HmwAFOkD9`vP*I;X`26I9nymPAsR?b4@6k*eVF5?bL_!d{GJ~SFMDA!<~2BS)GlY_eIo{TEh<{Z5mDcJQpq*~xOY<POY6W12MDHi~`$ME^pcN$$&3z8`V@}G6}&(|Kv`ds4%pYua$qPui!G_RVmzwVU{6q3E0+inpQTHod+h_E;q<5-Y#C<9=mNRTfH$#)0w<&qbhE4Ss{bUIUZ;k({u@mC2jc1APdxn3mY{Aq&v5Qc5NZSBU@rh{uGA-j=L7IMRcjHa?EK#`R_m+R&oIkf%i1!1?S|J|%3FV~xHY}}Arc6RzHT%2A|ga!_>nY(n<USM10F3<7w66AI@YK(X5>P4)u-uirZb(Vl^W9yFiy(Q(2+#<W>j@}VJ^4q!BJ-E^KB<(VOX4#fw#r7UepD;=oUG#>&{n}3XX%s~bY$775z6Ae98-U$2is!Pn!A*E^?6h0^LS?Ls_jQBNgyrZAPmIp)e&W)tJLNUpURHnm8oShmKp9?hn^PNO1nOT#QXtylGz5suc-PNkg(y;#*u5Q!9>3{1@>iDM>NVYnD}?>~67IU+1p4Y@W}RrKN2L%jq0pSzwQEhN4hRfk6Xb%8SO8J*gP@6)0K$U=7z!JRCaK~@ly$oleIDQTq!jp*#7|MbvbLM_BWa@e3Bzg9=G~Uk9lE?cSvZm2^0d-6e@Ae&b#}Cy;I=fq$&(&NjIrN+2ME$g8K<powD-H|Yb$MA4T(O~2KU{DO@gnFqLw0OH^$F38Y)n|F>R`e?e~G82}Q+I@f8*oz8RU%jB=?Q1_H@!NH7^PG9%N0ET9jT01%`hJrvZ}$1OCG8@F{rB}<z<no4H4%z!ckT$qD(VNXgjtg{s3TwEx%5d;wlZ1y&i@vKzU4Ry6a0rOA*7!Z+;BodKGB&bP{aeYzyiqR)!Q0)ezAx0p#1$_{SUCJ*Ki>uNqsu%|}I{t_mxY{98V@d}4v%9-d=0gKi^~IPCig-c+^Y$w1>Z>MiNd5$wUFfoLV0?X)LLCqjW8e+&^9&P-rPvrGM>O0V_Y>S3#Q=NZ=<Y51z3a@5an&m`WfRZkwOsztD#R;^S>Ywi#cKhh2ElT<mk7+96rU>bXPliL?kCOL%*z8lzIEdeox)5WOaYEeF6j)%kG*%a4PLZZOLto~(eq@sn);D)L0EfAbIf4ghEn7+q^OnyV5Wk)`dghjE4n~hXLfX7*1p(%9gxp9@dh-w5LxtsoB<SB^21AFGqr-suKpX#FC1{mqyXx%)Gdb9C?Ydt^sLo)yncR1r2a?%Ip8hmphnnH#he}&cH^Xs+{!B%nQp)vD*qT;_+pY~^2CqO#{TOmYIuQNv3?HAM_;r$-g@DeZtcZrG3(h{i+!S0u>z&T=9Jcn(Qs7p08&#J+YV9+A>_l=!09C#*9Zoq_6w*WI6B}AF6gSjxInbA5QVHiNT7UQXOIseO+I`yF&J>f@!P1PHq#J|a|gwyE`>>C{yGV<&a-7i<FVo$ZagDDpPhz%Q})o7B3=P$IFi_dW0Ny>5VBd3h7DIO!yjjdFs^uDDyKW%QHKcIywM=QQgRpUsu*^i1bTHj1e0wU?-i8wG$wnC6V3=J#UPqWLgT;3h7l-U^mZxPijI5mLfNLHDUcwn|H=|==1L5dDT1n7dy04F3r4DcS$hyHs(rczhEdK!m;^3pCwCs*i_i5N<5t;0<Lj))<2jA1`1-q(nFS)?j$BtU;n?Cqg4hi#X`o*l-Ipn5GZV55eXSK*l;N-lB3P+gOW^BM!s8JDc%E~bC)R!N5Y7F&y4Is1jswobeAop5ye@$@apLl66EveCY&u_K4+ppsBb^kz4~x%ROpeSV_E3Xf#tC{+DZPhME5^~wmet}kT(<JoG<t&7?-mbcu*X}d1NnKDLM%cXXnZO$9z5@?CMB<Zh9IUI@42e2GJg~;@QC00ikV`}RXOCv$f>_R;$lV?@L|AW`Dh1YRdQ(0(d#*Aw*lT_oq0F03S>6E-m<@JvgisP{J{DZX)$St(X<b77J#*!hY#`RzLMGHt6e<I0386mDJ{-Y!KAK(T$K^M2aqjS^yr>wU&Kc9=a6)OT!Z?qha{zl<Na+|3wkVwM?Ubu2Z1yp6EP;q3d4Z`ELOepJ;|2B2Tt+P5M|mYWkzd}=r@}D3iVV%kIQol$=Zabjd+i(vblVf&m`i{N`QpO<229#PN!-D$lkVby=0w<^qm8e`m{l9i!CM2V4YhC)SG>TS*!iF(?<S*-2^U?UIKr9ZKEbsz{&x7kr(Np)d>VTkZN0g%)c;l2cuDd(S*|yYvqZ-68zESAmvZ;v+ZJ^xjj76<`g^zSUubPh^Y$tEE*{B+CbNw3<%0R?y`DYmb^Bbj3Q%dl!W`Usm?KI(yq#TRe|>ixA#w7gTV0z3KVU7`xH$nsQGb<axZ&sS$1wM*<UVcut>$p9`*##z;ep~w$+i&O44c4&#2_EaMkNlc-%P<LwkjW^^r(9L%~3k?40YaXJk6i_pAgk--dPCpb72rn>FRO(yMLOos7JgItVC!WsBAnpWuK41HI$&Cwdq%0EvYNenUigb|OGsbaZ9{0We_S=Gk_+Wj14@UjRb0kUtJD?NUiqvCjuISa93TthTtpQANKcgYApb@lV#@LX4ijO2UnJ%xpn5rKf9UkN>Vp3vlfr8-jxB$|vU*KfDSTe}BTomrZeViS7UY)8OPAT!1epfh2h)0220%fOn0;t25U}Pt{b$iP5lF6xX)c4O9@`?HW^q5AQ2f3|nBd+Yy`v?BzL#$bx0zjqp;Yiu4TV*8Ac+1InnD9w0A$(%prEeEmQF&rjnAT@*JZ11rNs`Jn-lurP^Wkvs-Ym#3exB@-BQ^vvw0rQX0?;{>Eox1%u#Zxl_B*a?B4v{cu3b_}&&)X@L^A+K*XhvyUm_H}Drl3h^#sjcljs=rf@7&X%!w5tjeL~$`M%-Fc6pnnPDHnP{hp&b3`kpDN^%8y5MdPLQ!Z_eN6^~%Ig8zhy3i`k}!3sSqpYRMiEk=~qRgviGvgA=p=;Ys#1PSAcjbCnL~qn9OGaAkQ$>DiY;fX~S%OK3<xeoC0R_7IxuZdNYfUFW|A!`{}lGxEp??$}tfVok7u9Vt6qXnL%AEfi1<z_c+Im}bDGSTy5@5H!4_X41r?4uvA4A*K5hA(3Js#qaRX#nnCq7cB&sYh%}5lSDQeyg9#mK586_+meM-cik*fdF-wL9LoWj15&`YKz0f;#w2;hk!Z(wd>6VB>=d5FJQr3`&|4kBJofp*P`~GyM0aX33aWh2J|519wbfoJNSKd=4JAL9Q^16ln?Kyy=$4inX3=3+QpS=V_Bkz#d<{miK_jW#F)hV6=vL$w)HG|M``JsWGiGB}COP}LQpT8;kQ@%>QI-?}o<A)V3Sd+z0W=9FX*_}zt;F2=roMT+i2;Q^V+|Xkr$T%6FM#;!S@A<6a)bB4v!gTZ`KJxgC4C-xcc#N|V~GwOS*v^V{H;Ef$LJGrGsOjcFHpKMq8aS_jg#U72(i!)kFFZa8?fFi8QFgxNA9DD@}IRJth0D`kr=z40#GdVN;c;Qphaj&<`%jM`-2<ti&KF}QWm$%Xu+rba@g^BzBQc202MIV9!fA9u!Ye7I1Gs$KLgqfs9AbX_|{L-rF_wf+r~OR`%zeGVzPo-LSzJlRJxs-R@;tLxjRa8RSRN0<x9@6D(@Knmys*bCZH`>sp7HD^}cy;OJMFp4^SY_mG<DqH04sl<|Y--^cAo2XM8sa@I!-T%OVhymEwaWKencT@Ny3fb`FB^g3%&lX8!>vvMGt*K8|=au2cd)GAVjXAnb_MY6xJSJq=H9SbQT?7>AS+GvN|^jsS`EeE+Uvc4E8ae}B+RCBp5RJK-R~3DxjNNMpzzz)5;7Xm=m;mUGJ7zr#o@TFz|P-{BKHOae4dv^;zZwItR6Cbo>cpm_!)#tjTr@B?Da9v3DD)-4R+uQjBj&Ii3{gYHAj?5E^Vx5&>OGM6;b9I2GJ$1eHf0Ze^>6ej~f%L_NHodDf~^7iy983l+cS%-SLT1l6UxTe%IZU44gI=VgDP)5=BXqZZzeh40Cv6%G~y!5uO(g;fTB`@$L7rHV%_*bPccL9>@Mq*T$CK(IA=-)&dz{8BYLNwqQq*{B@;ik?}>nE^{#M`8lLA<I0A9w$cJ_@(xlO%gdB3nHC?u=xk;bi^^DScSoiPDMqoCQLojrf+i@8w#mD>NQqup4sYkb27e@h!T|W))@DXv&}Hp)U5hCfj;jQs^uQ(iIO8VDWqg^PBZe(+5zq0|kS{UQY+BP`qd4txPEwAA4|rq;q;JqN5~zBixM6{dH0hOMcGASTUq>zGWy;LPDZE920V%e#}O2G7c9?GEYOfA3S>L0^ZSp`X@27++Pi>-K2jKyjJw3Www07{=`#Xlh|7Q$<oUJD1Or|gbvD`b|czy8p#56cIHXw3{uZ$7u%aE5vC>q`>4PE`LAIC0q|H4IUFHO0pNK~8LW+o9CC;U=)->&P<_GUh@jFPO76$o74mRK?}D(zES_1Xy)v|impKL&Usee{%Bz}M@g=F*(9@yeK?Y14Hl=l+gNGI&31<km%xsm`w`?cRJnKX|Xb|QFZ=5Hg^@J3S-Dx-}t`><VNlKr!T5Eo|QE8W+|Nc0dfK9aP;*6x{CSf^5IYy}n%QMc6;E2`R7?0U5;yM5w9Yhi^_k#c?qqBMHK;!Zx6XLRr7W??Dy~dAA2D_JOSX&EDG$x|12u&C8Ws2f#l?lCP5R(!j>|fUEgA*t#>yv<*-wC+Ynb?*Y-#Ir&n4Aq&HT|^21mefdZDhr?%eqmuv{^03>{HGGO}HO#CDPmM9Fdm3#<w_IUw64I5x%kC0ohYg`J6c+zOK#4+xc<TQ0p@MYVaj=B2KiZf^9SXP#8P#cCq<?#qK#4na5&LqJS?~5TQA?AViir4pm3`*L_vIGJl!oenp#ihKJepWs6?C#YDG2fF_NL(r5+AyZk8J+w%B2d>NN=iuV5<crzV%65tOB{0L3`f}TU2EM9a}7mt8Ek`0}6RH=+Yn#p-cEV=|_PyZ&-{{io^G}(zqaw)a-_&vR|%SmOk$sK11S3N3$dRB)Cz5rT}Po|lRA<R-c?%GH&#Ybf8A9R~E9ZE*xc%&rGpsqV&b}j^cJx;59k$Fe&I+M9T_!9cA^B-LmbLvz~Yq?AO0Jeru!ZD}@uV4gN-$i?;>oap5kX|M3blLj?{cq1`{A4V)Nvl}4w+k<2GR<|hI5@}W;T~b?;6}7tRob&ay6U@Bw`(~^Vdy!DW*tH^3I<BdQ%c4!g{OrDhtkkmbaQe0Lxf<;ax$HoGZ5XsDjkrKf3^!99XUxwlAl~QgC_{N1zXBEa)m|RZxmZ-?oVIMv}Z)N==v#JbVvn?GM|>iW{Yn6&KB)I7eW9Z(#X<4MyTIE)Ekupk2M<{otsveL<>T0oM=;g9<w?DYK2ZpCq7e;lUIU9_LT%;QM=d;D3)#au19qnaVopTWq59RZ(1UgisBn-#g!CIa6j*Z@@C4GMUgd&B6$^V9Ko8S==FOXI9Nx_u;?#?kj*)DOx?iQ>|Z}S&A=TyEqB~NqJ23(`4Xcsj=z4*wS<R^D{<gA67vPByqAgb>*mc9yX<>W14nLxT&w~j1lT+SuA?SCIdfJhZorAx;=`)XA~azev>{+j1kj<tK#hlv<SuR|!j$R+zA{yrd^a>$RKnb2t1cL9I~y`#3lp3i?Y?lV10tN{TPJMDbBY`+Eu-K1{v3vRq@Z8e&+Tq>yJSPOStFJGn_hn_hcVTwE}IP{ZEW%K7l4u!D`XYS*N1H2?Tiv4MMvVl0$3Zg=(|2V=yB+Sx=Vl`W2UhVxs6?TtM(+j!cCi9b}#Ea{$kXD6W5!g?^j$b^ls0SB;dF1sJp$e5WYkF=J4ckZ<6W<MRbD%d<K#Qp)?Dvu7XT2I2J7zt174g`3Es7H7gG+QIKJ~dl<6F+_bk}5ksJ}GGbFpqtH^I$8z6H>tjv=;ySI^78s+A%NYY{+w%#&%Lu(yHn;`2G>O53My-Q6q=*wCs@7F|xGI+<gjUBnfg42ytgOhQbBxHbuR*id3dGxhpGpvqJ=m{_W8_&0n6(he&18}zX|DeTM;m^C^VB|f>I|z6bPBy|?NmwKQFsEbZ{{|UEj!4qefRDr4R9VHK4{4rW9~}M5N|IZfFE0S?>_T28=b57&+$KXkQ%P4((04P>ZdM@_OGi<2q0`C`WpZMNHjN#%Oc95^Nw1bI|pE%|C0-}Qe&hn0U;mNNuoU%h?+fdvGcE^VoV+baQmaWcuG~|pXmL`lk^j|_V>1?r_VS!e<fDcr0cdbo~0Hu=EXa83deN+@%U%={$9}yNM@+lxY~cE23rK4QD_huWeRakAfW9eA8_t~@TNOjFfhg-sQF%Ry^ynvtR}%-G9YqIjfv9A8?-3peQd9?ZK%@TRC{Q$Kq(%X6rY8#CF34u^kfDYiR=?oHg#)c<W(bt*I-eKd~AO3j5bR967`NiG8ECoB!xdkG%^Q<JSocWdQfbr44#d?h6*171@a4&=Elg0JittpBeItFL0uZYTOABoTKyi~ct<F7$`T<18DO;pw%Ddcm=Q`NHjw@JaA4_Aa<z~eMzm6R_#ub%35d2B#zerU*5Nca&_EaVw%Hjx0X{?n%61Ytg0%NdOb``R&UlpLS=Z!Nyv8qFlffTUfk}P9XSj=X&=lw%BcU+gwfa%k9Sm*FbmAUSgUz*P?*@@0vz39QlttuFtCGx31d}HUrDAElS2YalDAjLhPtLDj5KVjzK+Ff{2lCb-dK3_Prf^L0t6h6I3MX1_pje%(g3|E@Im9Bimh1$T*r=jYB};0KYNw}Ww2kt4(s;;#-d`Mmd-QFm*|t2@U8qQ-!*n$4UJtUoMEP4-OmrJ}hkexH&42;q=3?BNGHpmYDe8ynVM>Ve9T$eY7_qI!_i98?#jvohFfd-YZ~T~-O423Or&(rXtYiwFHUGa1Fu2k_;U1R{6t6_3&=92~A{*!#{&MF_WDfH5>ZT?}M&0g~K>@FewaM^?hE!(-mx5TdjFu~52EQEv49G)}*U=UI3W)!$_fF~U<!ag9ER%6{wbRvV1gH9aum73r!9N_=<b`)J@{m@05({1+RGy#kD(RhDJL73uBOpL9Tg)K71l;x^GEt(RW)%S^J^U38l~z}FAc*7irvq^8JIEks%1Qj@-}wLk4QNRK)R9=4WZ0`>WFshpY}Q?4vvs1zMII|SqGSP1F%%rr5nx0X@o)V>YU)bd1bdCA1QKchA)W|oiJmGIll-}+ot#$(6=e)@;f^dx5FdXQx?~^g2WH5MNqa?K);D4hZ!+udrOH}UhkZXmDP~Nk$bfeh=4o&bz>aBFJPcyi8A^SgB*k#f&o{CVz%)245OpMRkj1qUygxMRIfiAO7|J<!7_4${><4bk<TZO(J9a3d7Ks$#Vnd7#oK^!+$N?z-WL*}eP{jAr(V+-VxymT{ixUY9t=b4J?~|r)m9=A-be{ax$qC^=TZ11KeILig-qo;>q!muJ&{+su1Pm?epzg3MV!&J&f<%*&Z+ChXy-ii=L=-U~uL>{ZW5+s{1y5W$>M4UVx5TBF<6L3~Hs-nQ*moJ5X@n;_#eW$fKAeAf_&Lv1m&wAIr#$Z{Lf8VNd!bk;%4_lEfcA-f3xr_hJM)5uld+dxrM8pN_>y1+*NG1dj>%|Gib@|sc3fOTTp28$u~G$A5<U9dov^B#B6k1SOe{PvwL+O0q-rQ_DO3Kqf|n=4GW>y*(K`FHyE+N!k#l%zd0$Zp&<8_6BvghdqiPyL(LZd2H-(A#cSJS(B97u8zD0`@AddQqzB7Nr54=Y2+LL7nf{<c|5nQd#8mv>nLgc}>WMlK_B1gf}3r_eejE|$fIvvRlYw`P&*#}WK6uh~p!MYcb&3L3Zw(_{TRe3vL%fqO4Rww8~1aQ=AjM6KRyX7K=XeTL{*Mw~FUS@mQ65ms|%Hr{Gpbj=_QWO{kK|&}iLFp$&bQl1;0kcg$5TJ|F)8tH0(M+vAK-(V|(CwB(G0l3>#Kid1=ln?koQY&tX|LQH_RS`UC-ns|KnOEBcS^jY{MpR7)}Kcc-(B02P3c@UnO?x)>RWqBZ`=2}L(sB6J|o&Swxm~4TS?G+u4uB3fy^|c_2B_9b~0!_;$;;jSe#|3@c%1?{fcx3N!cgtpVFkCO5)KxA7p!`@UMF|*_2@67y@ACWnYay%JGUnhy*bp5wLD85;t>VB1&&+?Fwk&wxRn)Y-ws|e-&^w-M|z1=v^$41Zj*<XAWbukscnFLc_*&jsT&9!9ysT-he5b|4q>ZzS!d>NMY#~c^GEH_PC%}-jn-MbG-^Y+i~7ud&Fv6c9WZ&hF*h1pW1*CvMQ$R0%G%iVI&bz#pk)w;!V^DR1jbIR}Rb{N4C^JFq`yb-l;!My<Tur4eB9F`1AdXm^CPavyz9-1Fn@@VF&#BP>LsjzuaUN#cM?o6@zFHVD9P|^p`0rLpxqbfZZ-75!p)tZfulIOFEA1?{|k!Ba<&ail~4>-hoTu83UTI9`>C`Xx1grL88#Sh(53}4-Bs8o!8KG>#+#oc;2UG(jA1vJ|#z~1O+9uN?^2^K|~X|f7l3a{FZYMKO*6%)yE`W_?(2w`{?lWd^_{l<yOzY&~=^Ucl!PZ1aykQkNf6o|2m$=CX2_HZDU$=RoIyBanC7gP+<Pt5tovF^?S@JX2_N1HFt%k@*3CciZQ;T^+V44K^y~`4;c`wu5QEt$SnY!B6Lx6vzL^K`qq(S`{@*6(mw~six;{ynlxOrApy(u3qWP2X-sV8dH_b$kXq=>C~bkt^L39Mf)S-60`h)!5o!~dF$qN2*MA8~bAT@p*hrExWz(jXMwD7?S!8jfTBSn@D<nuK3Y%k2qmf1qq86=EvmI%PV{FMQvCrU$Rm3zaUcnfJ)nW~7Az!&}j^%dw!y1BqQD$oh#gzArgH<e{7!3VmVxo`&DIi&pw6HdKL^lUWx{ZfA=paglPZyuYCkJ!FeQc9Fg`^2j42bt5v>2D`XAvRlH4#Of{5N@oN}Z=t@;JAyQtKa9VxIs0LtjF4AA#v1p~H|Om>n{{@}NUzSdv7w8Z`c^dszl+q5$|C!b>At>mi8askk)(1~kCcu(Q&fwaS-^I)Wep30&==Q(Ydg#NJfahfB9Wk%Cx#HD9I<q%-$@EkC)hX{se(X-zEmL3>YZ1%~ESTn|VcZ3fKAtq@nyl{8>QG!G)okGs;gQ(;797<1>2KgA0$NlD=iYqCvUwaHnMZc=U#7*wQ`E<z)K{OalhiiO`cAE}BF*|^O#dbXD9SH;=p;V+lYz2kiCBpSEJo`93JFbU2q>wHd01y|!}B~JRkIK5K|6G`t|2cvWXua~T1J^7w1z$g3#_6nIx$XJVk*}Lg2$ndzVl0#<#KWWxqMQV2ms*tiRz3l|nE@qCIszb1!(JFX5kXZ!irE$CigHSQFCVoD$vCklm=(fRV!q*J9CX(>9LI@Q`p#4l0p|JcRjxbKaX*NmAVd07#)%pNks7s~j`7(_!gTxLzP@h7AW-$9wUd@pH!M>u3BewFF&GEN}KlY_pQhVCvb$WC`qZ#%kn?w~ra>4_JH8JVuhOc2LaabSa3+0KxPiDEKK_dl%8!i-0?w3pxMi?Qxm@m+ULAZScSdl(*njidu!R?yOkosIzRLZ|Kn_?fFPwCe$g@zoI=`f~XIHnPWXTjn;Z_1E0hBw0@S0#i9GM4kpbFK@{h{Ujo>)6_<iMGJpKDE>WnPU}uLblxARXN@_l^<@niecCx8YgPaXQfB@Awk=&t3rmE_S3v|K;JqzePjk$sQzm8W{5{C-fmugNJiLB$_8C4f`_@Nxrb~Dzvf{SR<&fovwAOM8wuz`XQtbwb<Bz(g|MrqpA@9(n^zr0OW_wLJhsC=osS_w-E62e5WfbxafO|k>&|XR^!Ubb^?=1CR>5;lxeug>g1?<bAVP!H4i6{`+93a|6FchurU9iE=g6q3-+3<QAlDhm{!PGkMREYo80?1fJ6zZiB6;Bpu`pA*?Re4QRn1+v@TwoN)W5bd&B?36BIjsKjm#({B+f-r0S5H51K#PEs`P!vBeLNCKBRysn#PDJg0S(|IpL_N$kDUxD6F|q>WhV5COHD;Z*l_chY20_p-K%s&1DPp^y+O42eZ&X8}7rDInhhRVQT_<Cy4x)cjy+Wv3>WwxuL#3ssS>^2`X#^*->x9m44T4j`zu(_78<QKdRop6=%cpL=~w-gqH-l0PQkonlKzc%j?Q}i4PAJg3!TW>|03(31*!onVN9@M+iQiz8Qbd$$21i1P)BEt{0^?2i)=dY}~zZut31Wu}~&QWQdH7eh>@C`{a6oI@|yq7_*f|Q#7NpU>LfQ>H0}JsHcfxc`59;*FIja7K0_^#Fx^!#>)^AXv^{put&awirZXK*H7PZH9-ooejvPO1eKV{=*!?YKP4w$I5~L|@*GjZSLn)uPqtS71sn!ptaOhCYEMA9G)v)x;6)}Lfk^bWYbm|d*l5@F>0;6TgjAq|GUTFESpJ1a?)b8Kx_xUwd|$ZO@J8WD>KRSC9_vOn5XTSdqWldXFTA<mYYI3ZqWRlY1>9Q*K5i*FJ`3vBHRqR6iGS+j?~~f&)y;}5)ygZwm?sxf+XRO~k}Jbb8sm}yBOU4Klp?QedjA_RW00-w`6#)<=`HF(6;MNoN1R%tg<3I`pZqTdqhtYQ%DhT{QpLDu4nnpQy!UQYW-?k>PhLpQ_G~<7@X`3+=~+J80VBWKLR&Uc*euT9Nq!Do!`V6JYQTI+`sOtp_27W>=HTmC75F56FYL0@tDLt=x}jMBx?USY&4Rm9?<qGwcQrb?Y4m$#L#$#p39Q_MAjw<Gv`Y>hD`Fvw%!2Sgo(2+L;Pz@UfW}}k4$^{6h8xooT-6~&q>oZQhZ)fs@*1Cf>a8tU#{_VzD_|;baYZHd(Q%4<F0MLBt>&~gPo$v-7Q!cWLRuaY&Ogu-(tIB=l+2eyNlA~@139!mkand%@we)L!NP@mu&YJEAcD>SqfrkB3t(sC0T*)LA&nPzVPPlZn~@!(!eW-3!_pY1`Q6cJnnVtykqI~Q;fkhb4yC#_(eXwVMs1Q?;Y8t$wuzX}ZL}v*2t#e?znt>oLbH7jz%1KfvNMrN1_A$r;kj)5T7zVp;m9bVK#eF3X61K6^a=YTbH+Z44<lA+*`@H<XZm;vBU;v)4c>;^yHt%A3xJe5K>_8Fh$%z5F_Rq~9`UW!M%6_$L4MSPta08!_*?Y6?jCo7T=XWnyhMW<A@v<Ag!U=|hoC!DDePLTLi(K*h*H4auYnbjcuWn@#3N4$JYI5K0YR+eFrkAW+7`!7j8NiV!n>owWr~;2HhCJQUmmZVRcY<-ot!kppj!>DMO)DQf}C_G*sdyAjuhagG2O>m>4R{MH7@~8$rS2Hdg#fjq->TM0)!<P8`Q<|K`p`Q>b^E0<TJh1qObh`$3BpP&hot?*qUoJE@rrhd-dj&gB4EGykoA=el^hTor!(xhr^KFHk|0U>-`MhPsNrKix}M6NRAQ@LoTEvk!4PYJPP#kLw7uWCOd8;5rc|{`%3~bzqoCu(%SjoP%MGD+L$7V(sY_BcoJAHXc}~;e`uHbu7tkGLn5!9h1-|U;?Fs=J&6UULC^@yI?TLB@!duG{>vjWk-!m3G^<YUh<B6r`^fltD5%(7B0QJ^U^#hW_HD7&`PQhZvO&rYZQW1W?I1?9w`_!vTbt(pAgi-GN2D(-*haW7^q_bq*w)Qkfgm;c-mzc!^7<p7gMzVcmFE#*$(awqq>dH>KeV=7IilfrZehN@^SmCcRO<V-$G)Gb1S)>8{SXlj=kOZN;24ZsfkM@eia<ZQJl=)|!4_@X-wHyhO$d5*^xEy?SP!Uk^-9Kc236tPucPnCd7*a^O9avlwE^JslFvHozoi?h6_GY2-1GB`Ae!bJ$p#kD7@xuy^s?F`V+HFk%qXZ)Mu++>6Rr3GnIYV)58KGdS%P`*PRs;h3x}$5S7`-{1eJqV_1?2ETR_tG4Fz}dz1M=1A>22_gwW@%4Rq$P9r}VEYu@dKj&{5jJm(cWG*NkziTRyyO~^qk17D_XLfgizMKJ9A)KlOBkSa`-QI`}I?EvWN_vb5u=|eI3<UAbah1&+{rUoFM3#nWcMb0>+Mn(V`%I_r-;{~h(WZepn=g4V};?O?v#mF#47>n3vnN`nNBd4rrC8nON;i$h*7!XxjnNsjvqP<vI_0pSCQ8%wq)o!_1jZe@_PMZr_As@5ipt^fJi<!RU7Cc>rP+Z$06EUczKGsd&uKz303w#iqqzA}!(qiilxN%a-H>(e*{y<86JPS{gT&|DLjF#fvzuc?C$`FF)foLMxAFpK46*oE3=k!BS{MzUJtfXlRUdhm0M4LDoi>c!2{q6C3V_Lgs$r4jCT*6<{d9NANOj=xhhj2U&nxs$^wRstEp?DoVKQ57ksPxl^9W!QKe}>LX_J|0r9!nwKVC!3!JkN2?&VL|+4h?2b_5n<Tc-HqvfEVW_UF&)FI5_&z4H=R}#Ay7V-0Z$9XG;N#amwS$R5J?y5>z!NehTcK@K%n<+R=+<Y-B0Wz#38KVAOWQ2iLt2HjT`UGpGyuuu*1XZuElgNu=PqOUNor1P{QvPz!VNteh&f_!GN8xI>yqu#NRU<QpF-w7sV98*mp(hb)A<a#XOox!%N-(MN>=rrK6Qh5YsI9L!%=vdu~1_|Ug*(LJ*G{JZ*iT-v{0lb-BiKT42?+oi9bIN#onTAL95(0O;=<eWq|g6!z|Gs-IA`hTT7-({DTuvFfJFGY>X5c<xk+6=MF|I$Y9QdU>Rkz?`msIpv&Ri05tq)$;%i!RQ5S&EE6f1%T@VTUR)4%O2CFP9?6yG;0PEarb?E)R1J>=-?&q}vT*Bcbl)wv{OcYZo8b4KIQO5;(@jks1x}L5M1~J2gJRw{HY}beI1dtxJB$i_j*d^)dJZ8ZZB#EucW;?zOe1D{1KLQIf%`Mt5S0qQ~qFB$j0MKJs~_cS$KbJ%$3kGqNf4oIGGgoXJ+{bO~oa5%Lvj5jr%25lg&GN~Ay+Oq(g{{~|qoi~HtFL~07!eB}s@-Sv7q(U>Wv?>P9=1d2t1K6|hvUwPV}&U;}|I#U$b<v2g(G@V{3li2WJ9a6k(cPSMg?4oRjCb1Tqnapdjs!7n>66Vqv6JoK+D?r|=f%;8nk#f;F7HOtuMLwG<1x_uh8%$c1;lE}H{^USLy&5m`4c=FYv-F*uH^}zoxt^ztG83YdH0Fv>Ul5lXmmLb3xkpZ_7kdX2t_HlHB36^f6F{zI*}=1LLm#s!X(Vo0Px*?d=hS%U^f`kp<7LGpt@t?YV?#`ltnRPt+AfgU7dx*vhh<x}KDrIH+IRUmMKZD-HyDumchlnc?p92qLZZzZY0O-FCb;{BpL|y@GE;#~9j>M83Cs3sr_0Hmsp%)$zfLkVN9tP|t~w1C(F5{(NdTwX#Q6s}aBhd5Q`KwJGuNz2*4Y5d_47sAZJ^=6?v22_BlpD^9*?*9fsK3Qv&En9hZp&^ABl8Zlxj}!&%&e09!=6`Nz&0J>?&@w)#kNRw$<he9j<jHw5AXh%+gohNa~UL^JrEg<TWrKgA$%5^N-34aF9wVZDK6jaW|0$4?z@yRRe-nAjtNRa+GpmrTH`Vl#?O31(LNfpH%ByHfUoV3f(iE*i{4IIrG`(yX^jh2Q`|?0Gq_7SZy4KP?E0;#Y*Sx<ks-qnGuJ|kjTR(wzM6rLQOg*$sERSGStXr=TZ@Zybr3@eZ6BRO7L`EFXpu@Tk%i0Q5vDYQ0D$gC(V}}ccmXBXBJo0uk(F&s~y7T-jWouK$Ej?FEkxc3=#Kbd%`CWaTO6chVG-5v4?Qv<p&Twsp;nRK~>t7M%zP&f!O3woSGi`{tf|Uz^gF61u3HNa+ht;eKrNbim&nm+Uc{kLuf?@OSzn!G#3IAh&G`6GB|idl^FEOqapSUSV+7n_c+_LHKCGZJVLJ^4@LW5i+tq|l%1+bK}3lA!*U}f?fk4jzRsI*9NR*pa-QD_L{X#)zV+LKzj+JB)Mkk<bF18kK^|_G|IitTvx^^{_O-2FGTDRRd1FvG7Vfqk3pPi;D!3FvARcK5@fxNW{vm$~4qc83*sIp2C8rN`Wo;czq3F1TO$3?%M<7mGir^9YRYY&Ao`9_@<Cq|NL?^pGlclzN_K(oyKyk7iPrF0br%nf!UM47H9QF8KqZeM`me?AKU;x!J(6%SSd;;Z!(z3US;ZcE;q!DU`gz<dWxy@hB5Vc34uI;)8wT$@S4c|^Jx7BiKnW@AiV&@qUXQQ9$UtvT2)Ckw<@U@>>EXXP3+QS(h5ovFrY`tH5%)sG1(1uAilcADAF-Xo~$MNNEERA#L_^?bFMRCZcL%7Oe8ke-FSE9~Hs)=0Oz~?4}J#Wv-tYx;L<2Y;gk2CmP2a?on+2Q8G@w=33%q*(Sj@GGjN*F_%X8^68Z_%k8&m@E`1XAYtu|1f80l2n2TLFLDFi=#l==jIvmoo+B&A}_M&hl~%$<!1GHifk{_iK!^K-73q&t_f5UcW!g<sB!eroEi9bqPp#7d?YAHxPcFDm=W!tW2KhBYsI8nYq$sguz-H_U2&%&4-pgX7ER^uZ7B&nitn?gGiQ#>lW3p{2WzGZ!i!bSL@*m-4@hBgIH-0lH;USYQ($@vz8ttcGFw%PeR1lgZlCigAg1AM+-f!SnY05Y#xZKl{WR4Jh;SyqN_tU-@X#qhsw4_ERPK*<;F82q}s+QufbcEO-(5iCW)wfyC*$I>bU!ICWvyW?^jA$ykg;nvbhLNX`LpNy=P%z=3kDWufbHrZ~yby6S>^#csEoOQI$bcR}jGp0}|VO9UQcA8Cs=?HIC-46EX|mHHZ4qqa-B)WvEO}C^Cp2*<i-_uvwW}$&H&6`7XB|(**<OAE*tk7%p-NpqmN!#4OTKm^2u88z4>&=5@Etu8ssn)yWpwn4Q>;=fPAeQ5+ztZIEVrrh#U&CyvlWsEVps`Ij@`t`M|Nfy)mp5&)yRG|c_zl4c!h3XUEUkywNds^KVL3DJ^8&@BB7P_K%P-51MN7<2^yYCwm?_g#}Nir4b0!dFi*n4QM5UU`(`)nx}nzLVu5a@cvpvjegj6<%5?6X9*xWFLbaeLhTn*_zsNOuuZ#IFB^=^C77qUaiY-N#?rKPj)tLUx~YXUkpQd<N|D`Xj2#BDEtIc(|8mKY&wd9|0=JfL+s)So<W2tdbOj|Zhv;=5`tt2Qm39Ks%!Z4k~y6wZBLx%D;7((Ws0;K2qIZ*cvR&||4@v}FG-G=mQGDI`b2M<*LpsN?Z}MmGH445KOI1*XQ8z&lgrzrNb+8MXj<UV0-qX&Lwmhy?v1YK7)zRrX7<q!&v*M$ldc|L@S&|;dE`8e!88o_=DA_xnXI4RJZr6Jqc}}%)(+{)Ll6kI!~J!Pcf~lj&(2|d*GS9tm|wuE#*#5;lpzIKE~JX1Jv8|$nv-XQ*ygljAb9x*A9TO5x!;l6@Z<r(Xo=4>=soK~SJCfF1QN51^-Q#<GR4@N8c7{RUvAr+Nl1z^dMqM6JmzkWj^%9)33A``{B}WChfPq<yvHLW79A;9>3qn*#|014G||Kp!>CakjGaWL?<Me{+vkYdg6iOC+M#ENOfg4VjT#(xI7#y)OVP3NQN0oz8iexi+$X@D4jH7hv%vre{O75coE5MkE^Yt4f+x2AA&q(FsOU)e1ojt&P;X(J@<;`l$!X+(J63E$5hsfZXq^TCV}4;y<}|Q&+#fKo2zo2(rzsuUXkR2sMi5R;0gS5YV@LD6hUd;+vPtac5PJ`iinl53XcQB<3}>HX0ObBPxf1ONZmm{F0y!kSSAQT_WO#l+&e@>`a7PUQj%jX>Ufx>}vMz34T7;34V(6wW{RpOj?xI8heGS&kJ{GSw4K(&0jXMN!5q(03m(kYv?2eggZ*+mke#{asDfYm#FhUzy(KCf#O_i&RmhhcI6KS?)WyP!%SZ4K%@y|B;GaT4#TSkky3tD^WyZNFWJ~3&plc<15*(2y#+QMnPSHuC0qS79X1R8sydP)X##Y@y6)DjG!k9ZRj0Hq(pK1k6^y7;`%*|@rAA<3U!J!%2DWe=ZWD%O}t4u#!XkTOTJDIY)~CdSw@Ry&wmOfQtkROlENtC8)sG{PK27tX)UM;Zhdi0`g#+Q^Ko!OFv{9C26JsI6rQBfLog>UR(nE&#DK2mHPM|Ij-_fS3oPKAQ;YA3*Zwn5W)NM1|#6L_|coDSKqq8v&@QfNEAP0Y3pK0TU3QM|RG3WVx-_Tu2rc&IVHfAJb$qVKDJJjolja)@f~QIw&w3v8~p<U|?_=!1#h;BAQ@uHVGAz$*Gx>@wGX)W}Ygp<N4}jgetXD{d%u7&w|@68kwAV3&$S^#~*4d#Wk|r`(ZVbC09$Ii8)aa@AW?X^fgY4KGsOT)o_8Mu?X4V8zC}@X-W`gOWTdVovqHUXX$CDq0ZFlBd8|`dY<+jR)<aL%BvzdTlwYiNCIcAwI-OAE@kuz%pS+JaX~SY>X`}(U6}!zjSJKCk8*%TXMLWygZY8-juU@siQ%cz+)NI~9cL0nP8Rv|B%%~GsNwUjRWFh5!73EFWTWP{43+KDeUT7{ohaHrR9?juvY^9Kw(MlYTZkoARkgBweaL@RrCZ*Ak@}}zyT*I^jBQ<U>7)U9aDfbEgemqtixT~0HkaZk$7+rWh&JKy+$f(7`R-=u+s2vqxBrytRgkQIcUYa*1=O!RiA9$W5~zAn&3s4FlLeGnjZ{6A49d^;bnVRKzAbsa{MDA?1RZa&*X57wj3$F9z8tVrs0uD!kR*|Waj{+7O~v96Ep``}Hkhf~zt^4}8wxvDyl<m{(-72=v!5o$=#5o%(!}KDWp)tSUEJ49=Xs!pUZ07v`jZnBvE)eY)6^z?U4`7~>}L9?w9Ki_H;6U#|2*{C?I>|BZQp=^9*3HUE?tzw#K*_Shw`uiqHsJJ7#JBCOkx2fz&vGa+psV$Cd;y5U@|f=FeFw628Rf%EuaMo#84=Wq6i?NsAVJo#l}S0@DRY3(ooa{#e>o)5ep4KpvZ{4&eWH^e1<xIa<)tADkY)AOF6BX$9{^*IA?Pxsn9SPU2rJ9#qc54EK3rbZ1$%kH3^C|>M2r*#u5=`SO${}i@+?ru#6=chFKCZ!ong@OdN6HS{lq)EMsAWrKCi$+-*>)Wh5h!dj(o2x?ni^FqtND*xKCR-tKE|i;InpYx?_dw=?5LUt~~uFiat>l4WV7CDycCk;S*UG#iK|3rU3yR`MZoA}G>r=8lv$&%IeT#mdD0Ywpg8j@`|kY?<bLovI_R&)3T^n_Ep7JJRpFkFT{uCD75qFC`XC#v~LnBo*?Xex`S1xwy-8E={I)G1=QsClbTuu9EpfpShXsz7=DtSIy@8h8hx($%pMyoir*tWIpxj^%g|*r8r+#1{*q5rIFx-Xb4dpO`}365G+uYrb2>3Lt$x{P{$!s$&lD6fUsZz#F#c03?3*ruyJ7_IWUl?E7zGGdPeOQNzxOo(|(;~sm~^ZE3?;;{997E-UyHE{bGBXnc0c!t*dooEw$rNdM>hL_0CsL?Z#7QH?eOS?1!6Gqjb_2kt;Cb=4MXvkxBmB-IXHNSOXWvY_-j}Q^c4u_cCS3V8lx^^fyy11M-?U5t9*)gi;j^%zE0*fGm*aL_RbCNB~jHd<kX~5ET%ON7F#ani;)iW~|>eOxV|n$;4XiS=(AWmvCy;QWvI6LEX7{%T1bZo2lqq?T?>x`DZ+SrH%TST?iBdaLLunG7I?@iH8go(SmRoErd|Px}Qn%h*^>x$<bt(dFw)Z`qWY~sIn8YsHn{q0y~>-jxMY;)>}F&5_BXZVE_;gjf%v<XgC^_kEIUt1Ki!V8Wqr=QV!wB)O0&aCNd2bS|B%6l2nd$<rUK5CXj!Tv@Ths7r1k(6~PZ`JSZH!IH_&a&NxlUon7HG(xf_46+gwY+l#Zz)O-I&FS2sPmq2hDnjn;T8TY`z=0qt{Cpg#RPE}{>hW9V*VF%AHD1U7ypbzv%XmbCjEA$^?zqmHh)d~q|2+i!>cMl#R?EqrRFDpx)FtisXGt?(_PA0`Gh>bozFqJHV*=&H`8LuytwI~8Q^sf#OtDPg<6>Y)>3BAk{1XeRBI#6oO7Dm^ksO6q$%v<BzZ^NH6j)*~g<MMecNLQ#es3bT3X5s>5u+Hbw@6Yn~6YLs0cT?I2PT$pAARZe*i)cZ<mUw7-Fr*IOKR|tg5XI4hE-&b*@8L}01!Q5G%R#}U>q>TZnN@#}z0hem#D^7~`{ds<AIIVsU~k0}&ip7=q56inqyVo6`v0R=*0m6eq=iY-Ct3GWkU9ONf|ZaRPwpxs83kPnigI6p&oiz!>lpCv2PR`|oro@HzEKoFt`AYdYT-sB5NG50kp{FxlLbmqRZ&s!9*8XC3P;sN)=^m?<3n%QZhUZ0tH-0*Lv22C0MN!F*e8CLgb26$5e>0BE4dKHXT-U$QeNDP7*<toR|E=khUTx_rq8-<O5WvjT1!Ry7s2tF<SM6dDxAd$ZIomFz0TC-q~1)qpqlZ~?K~WF1vDeR&d}X4UjmxS>nW9=>3(mK?C&uBZlP%Y+S3y8o5bYJj-HZznTf-(&|`BH1j#@U1VP>Jmq9M+X{sLdW@&_EhyF@QDxN_#C3zTJ2pLMoa40hZWU%Vqk|zk`6heFdJ92VIuyJsRgTk99bNH;wUPE-!gBoA^(t9nbm4f!pl9-?htQb*W;)GY_*nj7IH&9Q!+<dc*ih!tn=)!!1;<iv9TIcDsiKzOuUNA0@%!LSTY4Zk#B!1p7ios<032l?ZQK*|q`=&XLOa$8y^qlW}^@!&|OlI=yqP>^@fOr3j*F9|v(A^vF7?#(byu?1>b-a&-8>U(gK=*U;xkSDF`&A6yJp-DSSZy3So2l6S-TE$1G;jUUm*A#21f$5$5+?OWMt89T@&EUZHqJ7&g>_Vz(MZDeeyu#7bZO3Tz0O*WqH6d55U%eo_dSb3EF4@9x6EtUC9e0SZ`uhYH8+E*uph?Hf~_CN7g|2Htx417s}-|UhxFYyt0afq4$N{dA!(k`8l?;l)Ser-?oRo$4MW2}r@|~nFx@G|mhQOwx2Rh&#C#G6utwZ2^7s~jUJTk*NM<{0!|`mVzHt7B;3(GMLf;>&|Bs;BdSgoeH#lE-$izDWuJR1sY=8T;Wz!AUNW{H;F3*j93piUR$G8KDR>Srit7p8&{I|mVwi`am2MC4Gw!NROx*z2>Wb3Uxoq3ykD|qxF;|WYkLy)8hEQJ^wMH*)-48U&`-L@+}Q(_vLSZu#a%gcWq!@E_)R<*g8v%V}CG8VgYpYnPl+7^Zt^TRINd$9ba1tGBnJ-r4Q>XZJwNKGAVM$HKkPXOHxQr9=$<_2GxI5mhWb;DaMsvcaqErna(CQY^<6_6m8*No7w5j6)QiihjF2_f08J-q@XaK&W-yVH0plBE^D?MLDlQuTaQDBx4~W=U+f6_D8Nwf%sHgh*_K$>z~lqTiODbelOy;V;v86a7(t*^E%0c_tq588Z{tyIUc>fUE#O&i+dURa8f9aqi3Y7`<na-<aaYLPE`C4GJnO{~<(5C^;6=b}h+RMDm|V!5D0Lyp-bPFh6FGzknKilHwT2d3v{?4qO&#)QXX8=%Y-inFpDpB%`5`<@pf&hTe6S6-W)fxVk|fy8<G+4hy`JLC7Xq{L8CE1Q7F2WY^8-6qFW4S|}_GvK@##<Q!aG7X}wkstkH=hmjEr=Nwa5Fh5#NQ#5|8&_&~CS_QFk5fQJ%-t_%`**_r~br)T(8Nowks#A@~=YqNJMj4pL6ZkLlzGHMX{QZrPcd+}9ASK`2Nc`_w;hVO%4@W6r*f;5WeRt9O`yi|?yYo0G;K1Zk(Rz-MJt;Bfx-$Sh;e2+NQq_WuDXL0SVDOeI67?*L<P!<@;S9c}%(jRUKK9k8x;tuD^!O4Rp@gB)I+kwKsa)7xyBy72141w_bP#WIU7!X@F10Nc8eLyRipe}K)UTuUe_WM%ulE!c%s!MCzY5c7vlYHRN|L(UjA;<H>iy83o(FaAunZB?D)2aZEA!k&|7xKTVes8Bw^w&eAFsd^|G94vW=SBjKOw-~o_mu@C8AL(SfYuVe`7s;MbV1pQM(R{ZFJizmA;P*dglK3-<jqjTQp3rg?n89*>lqW68_vgaOaWqE2sj<=nzK~uwM%V0mt=f64Xec+Ek`F*(Rpu1Cx=DRmwtbxTm=6zjjah0%P4piicyKMz;M75TG=GsCYMeCA9d`rT$1CQ@lVAr#}@Z?E*k(h?NVC19U*JSLCP!?`fWXyu@2U6pbY}=lXf2LS?8D`hb8;BudIVlv^rrQl8Es1mI`4<GOu@T*pb2+Cq?KhXkCPYC$I&L)J`T+zJh#CcXZHS%^@=xQRr*A8!@%cL5iIiM3Ec&`HyXKae-bGimDv>S!C^;Gm#1L^t<D$|@Da!hj_%8O6ho8rgS%Up4`WjnW2$XLw;4ummDlHe1L|fXf;xpwx$M*r|^yT5Yo)0s5aXpn7fXBK`uBJ{S8YQ0Ie@lnUuBxkvK{6%P><BT*IhOu8NH2Lai(&H(m~=y(C=o<-Z(a&wErx8Gguy|UCVf<n*0YhL#VBjzy*ZV!&8Mwq8Viz#j#clO8I7qB&<K|8|5`$c=cig;u2={w;F4dId=mj2B0-)@anlM{t<CAR|ZF^4~Ri#HV+e>dFGpPl0w^uD+LM+y}ClOsw`<oY_FyYRkCAI>9j^uc(k7-QwX>>QuXg<w5*{+V@!<BgKpZO`H_g9H)iX?{8<$oyaMZPee+T=%yZ1A!hb6*UYmqK52RKV7^<vIBY;4ue#=G$n_2148fU!RZDG9oLKm4D7uQ4PhGruo<+}gD8wMuqWG7zy{cYG>-odkq9PyB!ffgwW^IlYzg?6V&aYjI}5?S?At^q+VXhFGF=4iw+_fZvb~_~w>~2#>`z5#(3SO;X|<xMM})#WXdouEbfMHGw%7y_KdwB_(NeL819G^qE3{)e1+p<qGll;aspK_M<g$iIv-&8yXb&CCU?Ll8dWYEoq1>`yp&2q+W|9GaXl8r&8RAL>@za)r(4K8t^B=0@v_<OGwLXUqcP+D^!lc%#QZJA62`IucQO|^%_h?fb=9F>ts_@afeQPVS%$-4x)qTR1`dD`oyTP50?=-3vVeg<iQF%*mJW)8?E)jb0crg3ca?>qX0nNROd&<?k@Jr17^nE~hXm%XkAy0#A66e_&1Dx~77WpmG48o5-5@UK<8ZretmdC{n{sgSM=%d6i5rt#<n;N`+<oYbBX$DKgNIObkvb7-2_sen(L+?fe%x~7rcv&_bQ0Ig<s}W8U#`N}~pe$bg1=Qv={Hx04boJq~&^T1YXnOMB?fK{aT++)}l_0Wpbn;ggV3&eQu4*r*l26hE!aCZ^D=GfS#|vO!?G375JBxj{sY2vRUtDcyb-khQn-cAapK_4P`Q=-V4z>o<4PBozBc=S@6DP!rOFlw8LU@iKh^~_`dE&$)H=16|hU%kOdzpkuAa{lc_Z#lJsSK(E-(s)OMGY3LW>u;nJFH8K*I(BMy`v0>CZ~Ookte5#<lV1x2R5f!=)rwruZOqKq15Zr1`g;5?T9VDA|6&eiyK-fa!rAct9f4Hfs99DY+jp{ynxTS$_tU*t2EKr6cAZ(FEDqfKk7Zh7y%D?IH1RC2V>U=@<ru*;!yxP?Yl?y^x*Z8R8oF(4Dz}!XMA$W6we4$i8Y=MM>0-|JKP$bq=(Plj{?P~m+e3lZ4B|xR2jk0>mO51-BN!(fm>;YP5~`ZZUCe(h$`~W7$k&0v>KL@-$Hsloxv<3@B|n*Tw!T%i#K{15-9TDEG~MfreHh}-1<DxmnL`oJ~SvQk3BmkCbIDDilzrmM%P(8<9|UF!^jog_9^R$UMUurOZnn-qkqXvJ{SbzA?HYvNC<+q5e=BhI2?J-zG)K=n)fq@y9WkTtmaig{4t1%4unRjl&tBq+3Y>c{})f`_w@9Rc6rz>GL%{8z7;M$Lo}x&&!fpuu<<S=#wfX#lUrum@TvRSEZ!x&M4%WFVMM@ixiot=POp_6esAtK?&ly;R-JTtU+Dk!(rs!9&NTJg^ziK&FdjNmv@A&nNX7vo>;?784IY7P#jDgeuDaU4$c_hb74IJMQ~Hjp^;stVZ<t^=>>m2dxVsrPP7w}~wCJ&}SS^CoxJn%--&FE+J4;}bOGU&B=k<jnu$kN18`2((<5($M?wTmBTT7U3b`U&6X$C->8*QWAnBGD$7f(+omI$2nU@-qzfLx<GO~@U5B8xXJFPB58+7e|~<EEQS_6^99I=gN;#=6)-rFG(a2xBrWeimVneSkU~X$Q59&uRla0wgN1HkV{BPw*5b(V1j5VRO{cvy0Gh{aMi4ui&$#ggp!BeP8Ddh1$kW8(0z=&WeOL(4Y^P$b>)U%jND9*Zaarh>o@ibb10_(*T+0mOq6Zg|Ibsv~LX|@cl+Q8o>}xC~nMJ_)n?gZ%<Lq2_tK9(+Ik`Xt32BNA^mdzVOWqmmp9-Sm|~X6!nOZ!VnF&V~a5OpW;?&4zhRcqZ-Cv*y`6;JRlqATJEt3L9+L|+Bh<6E7GoBbLDc|q|JNDihbejcRV@l3A4aG<*&yc;Atn^XW`hD6&WuG)C7>UDGpne8!lQw4)<k=IojJ^V)nOqz{!hwKjUL@p6g0hy2n*)XU<L&w?q)%_bLeadfaQy?{yxzwPM<1(HM@)DF8x3!SAYyQF5%=>Q?4Arksky;PdkF6tIo9v40Tlosry=4UMNgq1M)`z5<@Y?j1^YG0|1rAXIR3UfoGjs&jy|M3Xc#Gr-FckA*oGeU6NScB;603eWb8!4izD&MMcK&_C$lPcSF)g@O(@4V$GFA|#ud0@JACo-vfc+nd*)eM`+LWCw%o9R#+_80CVLZ8vOHjGR=H)-8_Gb79UB*1Y)=V2<x?-`h?TAZ(*LhF2&WwXJOfwr8yfVTBurVd9LquCwqY%_$t}m~GQuueBE(wYR&TFK)CZPOv|2!aLJ)0YN$FkP*g!x|)p>J57#dxLQ}~aqva-tcoK+`4n^A<`8LvaU2F*!DOjQR>VZ<`9)f4v$vh*dY-~BzcTC9Zzj5FT>$AnMJV?J4$`&_wK{P2_S6$OfjNr}u^B|&6Xbp7e>68>lzqAlB24w<c=7=bMu^##HXoUnm&4cX+(n`}zX=_P)o>GP5Ht|tYjjc=w72<Da<wsgHrH5q09sH_Q@l8vCo}_*<WRNaI(t;o-Q(w76bbjO4a<go+D=Mtz??hU4^5Zbor&^o@_4Ir8KKvY;-s`++Z2Cg@;OiC)f87KuuZ0!#t}z+eAE1%o%iy@f3;ljdAxcONbZ#57Y(^*a*MqpvD-s~Gig1P2j+VMFP_tYtW68NGy3MzZM`su-IBdENuV(t@mXRqqN!V-Ky)TvGkw%cEB(UvkiOh6v*TKaWGH7tLe3!xIOOV(A~S+HYNYP=Sx!UOLurWAL+EB!)dUK6o*5*vdRubl6lDOl9j%rUr<HN(_dwe7azpkf5kgjnSlMY_#G=Pg;bVtJ9b<w`k56Ti{DrsI|MGaHHDrrc{LBAQB(e$z>U%3%Q2D^U!5U*!^hl!pY!M-18E&eX1QVYdo{HV!31cfDqGtXJrbwl(l`tJ)^^Ug3%rROHkD$uLI%M&pe@oi9D91R3qLpRB4q@x`ALlnNKtqzIS{rrv`jc<gL9I;yI9(S~P|BXzNFTF9Y<(0AC+J<M-#j5Ugd!><M>w9zTtqG3lixpe;Q-Fmlaji8PBLOznonUQCx%YF0|4R+050^=eBu`QnwHHHo<KoO%1UNOK?dn=6}8aQtN(|Y+-6zxqA700$zq)x3Qe_fGWMBhGEkA;k`ZDk!!9+^j}cSqroftS&ISW^+fFH_fu#HGU0clmDUR^lNYch@1q4HZnF^<xX40->q17x;?1zW>;X^wH3=d7Gv*G|DY8WKydKLC!aq}+B@K5i*XFR6<325OR7aeF2v<fGc2714pVw0L#dT=YKmra7w@4I+OABA%6KvbB2z@zrNaahz05`;pWyIFp2(cp5BiE9Djytq#)xCDag9-W(GVO{Q2Dfqz64Tu1sQIcq#9guP-2h?g+S#kozZ|>s^RnHYWepNJ5<nfGr1+tDpYBsnSv?Y;+vW~c+g@^?fu?-2A$QO-4tqomjJoLgjW>QJ?QX?qS3v`LSvQO;Xijp2(LxGs|N>l+VF)HgBeo!T<E&j2=(daBPxNVeh|IFIFp<=9+(X4hDytW*Q>xY@8Um7Mpe1DUsm(dn#l+o+i`tjTzb$$JsJO<T=RM>gS8rxtoLq_0=E{xssAS7Su^uaK4D^r3)Yz35#6E`c=isd|hdqGWrbJE5yaq~6jhVnQm8*;y`Jum2{3-RZz*L#0m8qh%l6x)Y#sSXDH%_2FJ-k{&4QzN=i=@Enp&T@4~FzYfF^c({?_8XnJ>YVPCCe3#`2t8X;vispIl@Mg#GVE911zlcMb)X@xieh$TEAWp|oe$~dWL2WrZjC)+{4NON0IaqhJIYMNf)(&_*0F?f@(<X>c{&NBQgD;o1boA|Xy`OQyIKE#>3^Tgxa7b7%5$kxrFc;}l~dNftptYmh2WB(Cp7x3x?!>Y?x%=(ZCR5N1ZbY3m${4@8C!~O41{<bw$7sH_EQNd3D=PO8)=#kEH;PK?*vFrj?H$tPLo|~0;ip&*#R95j}1ndH!V$c?$jzQyDRt{^&TGTh(AKQ(KWhr=z+pJx5_r)T38(k9;&8rXS?zTG8In-2O%6y$`1y^u*qiv>xfz8N75x*Ed%fcF@agQ8S~<>5}Dc@<&k@LSyeM@^IQxz`m^k;PQXo*)HR2m@T2@9&|Gb`G#NrK9c>lwZM&h9X)>ZB9GCk%7E!m4UrnK#V4ONt243^p(bRy1(I#l@EMl(PVF17T0u3ozVTZ^Uz4Bf=O4<?un0z<ej%%wup8}JjVJF4Tu7tP*kbfF4&FGq-Ve{a7X$Q58VYsVSO}_^106)kmJpErP^xq+Nr`WdE!SHoL;v?(_-JQN7Ws91okaNg0aMTNhhsw`03Ti!|Sx@n!5#lh$S0z1w=>5O?pW^=hgGVyWDMV`ku?l^y0?tzAb1q@yK3qkvn$YCHPTm2KHqAw%!vZb6D)3ujp!q`cj$R1`HM5Qpvc!-br*vKKmU*Xn)PnUM4|EEM0`z*SBTt@Faz<|rQ4GmMR6p6{3k63A-b^VlD7aDlqt15t9*tK2O`cStvq}pq@$|b?R;)HtobYi8z;#+pkZo;f^??i7hGZf_gI?o0gMd2+c7dYQxJv=a@bt6Ea<d!3ju2IbjC%=pbS`Y%x;@@QP^X}BNg9BuffM#;!nFV4rNA^O!@nmO?~B{j+oiP3s4D&_UmV2is>1Lz<?lx%J9?!IMu8@Y7Oblnd0}34Tm_n>_TMT7%`b~ifIu!dI9I+YS_@WHUC>hv&VKW!Qu;PlurLl&-TH(%kh=G;1V0l$)@4gowbPI&zAUEr)Gtn9EhaeC^2`)9=m;6*57Pn2iqUth84xP9<aLWcr9o_rv-|-95-5?w<k0oV7Z~nkDKv}KAOJ&lCe|8WvjHGk+h+lH?n5pwd|oK!F#Dm$6OtG4q=oI&Wr18jV65+D4nSo9EJ!a{P2TQ_Ui&uL6Y}EGlVJ~=RF5m6*%DHtD(V4a55h#=FQux`+VH^E6=>^1AOwjmm@9nhiJ0}hh>GG!8g;>`mUaUnj~dmmp48A;%%wtw>2X}s<p79WE5mYYfKl~#A0LqWPIN*lW0`7838ydK<ls9T%vUY|&F4cac8pt1??$vndvIw4&v>P38Cy_x%Z@@nmu1B6OrmZZU=$~y$JCm$-8ezMZkIAJ&07Q|1@w2Azov3CGEio%u7sdGj+uh_*<A=p@Q!wXD6S?czfCK1W3p8w)jGg+R(xd<@ypCKbCgB!xZwEwQ%yW9W~W16PXU>Kn2%OQ;fHN_Um6>C=_<puTXyEW8eA7HZ9)r}jQ;e4u0}dVru4U}QL(W(W7XGimR3{NhaAmMl_d&sBjiUXf?Ht&M6SdvySh|(y79R$Ag;BePcs4!({xFd?71~Tm&Gu0BS`j}3fd|r>5!wQX5`Rvc0lHa9)w=}_CiFzqsUKgN{nvDC&kL8GKn-;;66IY$hi0>jW;Qe(~syE;rG9C7&~?xr~St>TK)(@wa|N7oB1eIKN0Ts5>c<Cf3(S2jlnjOkzZ-!4J^5@R|pj)5f;mIkmpgRTFQZ=1#ws@Js&1yMbI1X8st)KC0Z-OM1XX6aqs4LPo097{4#D<iy6S${RP(BGiruzrw9+z5p@n$qDMGD&7~<3ZqRI5&O|vvE<lvPFGb=<U0hxRf5|?vgC5$`c{HTV&~v%ieqP*VLUq_Dqs(r|W<lEOw(Z=_ta;@8DOx5tc|yGAn)0O1d{UhXe(6okrwP>0E)`h-<r4cw!lt?SQb&{VPNr`SlfrjZ)YE8Q4KqUnyOhD+wnPo7!G?k8tAX?N^mk2RKEt*tN|g=^>2%thz2!^n#Y3kMKoH{mVq_qMs8p#V5W?OF2w?^<HAeO8Ov}j_C`)PgyIdu36ZSa$xU4-ygoeZba-c@Gynz2&Sk1}{=s6}#9P4j}oSLU1NDsnjV8xCHn}kA`Ba+WDFZMtDzmq}hLvIO#I=Wb!M>-WO36!(V6ZrRMOl2Ku6JPRj)B(HPK18f${yfEbQ7a_gX2DlpH1e++MGIELQzE|2pSWpRd=-JEtvE?vZ68?!DBQrz-N3guCC#EbWUy}3ztL?<qztS0+IR52t8Cr<q#@z?QS*jLg}=aN1>D+_?neFs(xOwf;3tO~*v@Un&kGE!i+yvI!54fTxdX4~({j5zH%@hof4^iR<8<=i|H>fx`1Z-P6ydMdb$kTpD*TSU;4p{hOQ9QAZQv*Kp10G(e8-v@y--#NfWOQfhp@sO%jVYx*eM75C@m|l$pj#S!%Z<Dnbn*qd($uP-hD}hpuo}a!M$piyA3D7uUa0&AW(L`R<=n90!SInbAi_@uv;W6J-JZVIaMhp`rJ`%I;M*F#H=*~MURZCL7p`i$h9FddF9LvZAnJ!kdPE=1{h8PI*6kGx2-Hg_s?HQw>+y{`7@r(N<*}F%0?mlT_ZXD@%!OjWPw~S7YX-WY{(Ctx^>H*=Hm5TVo(Mbr_i{&3{K9tdBi*mCwY(LreJjv$UVsBbiDP>>MKf}v@t32ope$wH>%xlC$!3FEVgh^4q49s9e<O3oomqIjR1>Om8`$vAvh^)d2HCEPWkqhic$1vF0@$&4**8zz<Ow&LCj?hPzGn~1r=+PacjKQ?FoxvV8L1rZjVXO+3(M?EF>nZexv|vL*>%kELCID@or7k;K)oh{4QEawZ4yKv33t!;Q&F5%c@eRhNs-h^P3v;J#j{Bm&yTz(N6&?s=+YnRBQz`l~K`~X~f%g?<8%`za!N}qu<HbUUcLxW=vPh^6P8JxGFl(ZouxHhFF-DnwnO@2ByFPQV>~jw?=wr#pYF}%cU8t5fXr8MzfRo1rNZF?i>(>2hRX&kq+%bDvmj!4&mTn-Z-1Vj~yH9hROyiH!Z`V&A#~|FwmXDQ^no2oL`i((CzBN+H4X;V3BVCq_IR*Q%o-}xS8_}a6QNny60u&W60K1HI^%0TVsM;Qt^-S0#zEGAt3Cq{I*o#EiGaN%MCmZkY810HlU6KjOQ$Dl(HRPSH)aly^H!-BFPd=`f2_W(0bxn@#^$qW;yws_PHjk?4rELj?VAa>rNO2g_5jDOj3rok$D1Bh1cZAKmZq|giHoX1Y@-cQk`hu);XhP91q0^vd8H!*}l2P8ZO0i_&W*N&i0;P(w%y>8DEa!FuQ?BNZ^;RG5YlhhQ~@2zy`KUv;JiZqD&|?Inhx&cEYqkwN6fBO1)T4v(__?i24!O3)f-Rw6?dto+S6CdbvpAd}y*mqgY(MudzR?s0ppg8wUR}O9!@`>L~KRsol>sHkr^C<PI+}qf|?hbrpOXebK~ngSx(ujW>R-waAY8$cyFPXT+G94hra_9|+v=kZffT+1s?2?#`@WUnY&1y(lyekJaJ?{(y;=SjabVvQxO6u~?sB54806A=&&oK%~6;a6f0}+35lEA^af1md@dLkjZJNu9zh(Bz(ILdSjJYMt-bzr7_Gtd&+#h4KhP{7)Aymsi5fan##+AWzPpwV&4Pihu{Rt*&~l;xeLh|D_YcfFMh@P`NGNzD9Nj(8xi>{XG4!R=<B<($)H+d^A?Kxv`FIyl5gUsKSfM8g_Gyh1~2K){_!Trtr@d0A*V7s*-c_4-Gmtt=mVguVrj+FL}X(61VX}OIUtKi{Ko6y*w9S(uDUYQG5m_V`L3<)yHoCuUBLx!?9`jS?<^fGJijBIW`pVVYl&%_F7NW@G1$xFWmQd!X%oUzdZITgJrF|wfAgocZ!*9OWH%I&%2EDTn@z=}IN}#$eP@GoDL)*%4mCcHx@3+3NiaRmul2xm^ITP;j8V1@p#qc%k&GT%a5c;7Kq~JjIK&icLNQyoFqyes6=la5WFG<@q|``-2J<_aq6S2hQcGDOhu;FNe66kI)VmG6islS->9`A63niKLQw8s4fu4m9XRyVyy9$ayJ19Idcaaf{5&DpPsz7HrsuB;71k5!u&ZL&gY~be|E-`&0_9=b=iB)17N&JP7;bN4CVOK?FXO6}NYQuy;{TSjz<((U|mu;ZYgaH6ZlAnEfH91%NP6%Sn07&H?TaET-HYI=g4bQ4w%^HHIr($aayRO@+_7g<AcVjoBQ<mAP<E40~m;f#|N@u%h1+!2ZZ_7Y@TwBVroHF-#pxO_8r)u7fk#E@(V~wqB%B-mJqd@etCtAW;O!#Zu=+R|0KsD*~NpG`XaE{c-8jwP6Sv_&f*SGK2AOGY@0c9H@i<@Ge%z#0NucLnC&Mes!X3TY?jDY)BuD3KMCR$E|w%1}FR+2Ao0}S)R^M!k+ax^~>xGOp2k%xquD-s^lkBeN#6P>kU=lVccvLe1PMSDk>Zm$Y=Sap15DR7%ry$)CtEsInT^J_)gdHZ0=gQA9btn?gY0E5LLeKY5D#g;<IT8i-8Ex!o`RHRoWp|&1w?9bIvlv)yXsN!nsC;Q)yZl$EHsI($uRuObd@f5ah&E+({KVv>*9MSu8g6I)QVQC<sOu)JzBGCvM2&fftOUh7G6SR@H{7zG3Yqg((P_>!)M!^Ahw0Gxvg(q7gx!)TaVq!i=no}IE^0gO@L3bLtFR%xDpHWO6bV5Wy81oWwU#Ku<d7V*t#|;Lw6u<J!-4{Ju|Jv99=$bPQD<x19EU_YL)OZO-3za$5o*`F9{~&Zn0e$TVkkTpWE=5P<!=tB2EI9^)%%Y{C3q6~P{Nd%H&6yH#CizfP2?Ub9Y1p>*1{qmxWj&=WVd%M?nO-1GGGorxf?5x&`h&lem}xOBQ>?6$9i1L8{Hswo2%9x<jgD#J)+>;qm{xgPsk?zDorVbd6rnl93R=<@Vu-keAe30N@nBsC3X(YQMa$%boOMgvO-~&71P!v-U2dLx<j|NvmQBPfgFdwvgQK5S0nd^w!ZxU!l(%68<d2xN!lI(RY4#F#2*?hV6qoT+i|YwCs6M|#nB_rboc}N6$<PDhM@6`cBZh`In#rM85ru?)`Hp3danvx}IQ`_#KQ?d~kgah|d1_HH>o%eV98CjESpoJkqBJ0ra{#Qs07VQ;NmN;b@ZF1@*Q@RG+%7$>opfVVD|tqAf5o_wkS+H6Yp8yaJpgbiFbI(Vl>n3gCjT;*-kcX)$2js8g<D%se}Dh!2MQ7*k*_}ARHto<Ui_ff?tf$06?hEmeCOhjr?zj&!RnEvS9>P7H3z|e;Y@KdW~nsLt7Az0{oQ}nU1w9Y1#A5f!KBd%n_C|@7j<6g;^yL0DVNU)D)n;0JaB6LFT33;WZWVCdt1+AOk!5(hd2%i2%w}ZEhsM<1NHN~Zw3OSZM}~uU;H|P3P^>iA8l{;H|V6Vo^<e2IfQ>Wxo>tIw@GoSDLG;5|KtR#i4K&Hwgaw~wO!1#91`$&pQkcD<XR+Vl8wz&7=mG~8GE(_QzL%sCjBpbSD=hp;&;9`h5C$c=z>OLglk_1I$8fY=@`@SlXH%=DNw%<VNsk=lWO$8XzC8zso>mB7=BhoEtRTOmVp$4pcjT6XKIhl#VO)pL|xYQBq=wE(u`;%%Ta1^H01*eU_UskC37<Kl=~33VLnNBZ)mUGU29t_e_I5PC(GCe-(3AWfh^0J=kw8Zq>sF1*RX=#3_coN!ZfnX;O47k7~?CV^uOeMLNt~w!S%Jelh@_m;HX;v!ZUkZA8KtIzu2$oImp$vZ2=f(-~g?|34Qt3+dwosvqN9{h5gFl&9wQc&f3O&dug1`mfMrC=6AF-<HH$-t)-EpwPCYSW36;y79}#%tPnt@BCSxMLooa^Z7yb`+8}3(^bUt=O%h+1TF~{O<mx?gV|1M4Y%IDsyYA|8<{ku=ZUO96a;yZ>oi$N9O)rY1`*iQNF3NIrQ9R&S52UNCDvz0{L_7B?0CO+^95g%}kjVt{Xgo{8Q0+TZ!9`C9l0?YD=1_4QFvI}~&!7w>h(Lfqf)TK3(*b4mOAD6OU{w^)Kr^}lOF1}CE=g5rm8x&GIWrzXIJ)#UdNtxx&mFfmCC9<WpR&w~eJo}N%ibz&+3g2Uqo{(y$$F#$25PHp4?^UqsX@Q_{hf0&@H*oHI6{P!MKgCo@2gJ`N)JuHtU^<JB_vGfH{)LiP$3ABYZOaF=|>ZK#Qd(YzM@MA5SXdr&4}J8Dgs>qn~8o_9fw_)7`#hGhPZJtl}6BLLN_$1H&94yZGAN(r&4rB#E(9y2(Ksh+kn=RRbpjGufV^nOdfPlF9EBh(vl5shW%!9VpSq2FuZ(5+w<%r*u0WK04sxO3Ay%R&6j@VOKudMPdN(NhP!g*@Ys|I5{fL*+5{x)aw668)40mg#g!|26;upt;JR&VRuTQb^03{?G~XZJr`%RkDYBN*j3d7HM!NGM274GpMcGP@W!J22p6vYtnw^zDnETTWou#zs>OZaNl=Z#+xon(H8ZDhlNu>}N^=QAA#WcYJ075#+PCZ4*@DXhq0w5+Nb`937Mgg^W-kXYLSgIDjQm1d&2+|qAEs)m>47*R1eJ!&+a*Uz|Wbyu&DV3SW1S+O$3<Glw0+-tOtZd^8#^)iLk7f+Vv5+UX+Z5?ojKWHTRjR5mId`0~nFsQ5G2n25j1lVln^9bpaSi?*96=N0d9vu=3Ikhm93}snSRH>9J(!414>bFZ@G^FkNGbr~0Z$#}J~DY_k$cDeyysquRzBcS8Zm^(ru#tvOFK3GX@2_?L(7K{6Dk_$V{OJ`j&ju=;Pyd^l(4++_=Bp5f8Ap#U&&&gNKef}`!_ztwqtr-S$+|m#AGfG+#M8p8-P}cAt@iRqp3Q3JH|t>yGVw4ha@Y>3OoAQsnU@ER5j)1r=3)c?58z~pW~;ESe7g|*rpNO)xwR0YNNB#!90GLc;xn7q_gFrFcdDP#hsnKuOeBxp|ts}CB_6~BZNRYByc{sf|fl#oD;nTS}XW{_R(eh>>Pnr$hO2LWUJix|Mzev$r*yt&=%MK3bp$yDBDiLuQ8M!b8OqEq-wH-FdzR!W=q`m`_5@+r!lIgX6(@JssIP&*{S0H;FvtuQ>OYpHK3uuLr1at8~7IUj?gDiO3<8ORY?CBa<M9^1T086q8(d_=w!ayvuaLBT{BSTW=KHaBY*oi1>s$j=JKAD3KJ9iNIP>^kML=*)8p9iICc^)9cn>18rB*98p+p$>W}FNP(apF;+r@H|H0ytk5?k69k54m!=eKkmW!4A$7>%YY1ajS?H8Z)K<|mK2Cs~zjqWQA+cfqt>R%5V&!OmA`HzDw&CD=HNA*udV@ICOWoQ{zKDm4dFlu7UCNVIjR`wB$36l3GgBQ?jPfrF-wUK!=FL5+aJ?7JTGLiX}vIM$?HLHdg{WRwNs3vdQiByt$`o~wkqrHfendY9|;WE6MBZ&*cK|dx%2MDZdDiAiR2<3rbIt8Z&EpaO;aW20saR_D9hA^y0qKGgZ*FeFMKkoXERjms@L=o}F#l|MbLz6)Zp=RPpNhi?*5;u<)3~7x^p?*N?ZbrN;;d6q71Y+>nqmY*m!e+c-(lT>@rXJ#68lB=DC)`EfXlKN;f3Th^y^!%7^<rrpqGw;gQQn0tid?*3kRMtr+rlvS_u5R(2!WqndkL<CfDI*mbiiXq)w^gB>-_+jb;EV?>-7RUdN_9UlHx*m6BU^`NqEGX$6PKB5Q4Hl_vi7wy{-8meUMbNwN!e;mq86}xkAaR)I`PN6Jg_+us8~JTsyXI(%8~RjF~C-gL`DwL5>o2COEhnv@Ct-VE%B02j5s(Ya}^cdyFJWW#%iWphx|YCF06M+<a*#YjHw-3BZVOPD1JT{6t#Ov?#<$xO$F>0QyWV8KVeP*G^1|VpV^Bh9&X6ga&##YTpS@kvCPi!Qi}T?rWq@PjGK3hzvPcvOhK_c1OBL*opPKz%HtHxn0&Q#mS+!cj1t5sNgFZFREx`EJW3;y@)H5Pv=CE-n7x0ES;~_uO&t!s~gLdz)Ik!e&^-6{9~mYf(--)_lZVWg-ahJ0=)^Yj=6-t@H55z2|d53S8WLs4i9&_g@G8u6PnB_PqS(6A>br$d5>KmZG?z#CMh!EV>I`jUPBFM`GF|Q>*4_sOq~fCK43DR#(`*v5%}1u2Of7EM0ETQ7tA&y1*@17@4@H#I24BN7T`+^mv=DQ?~(X}lD^m9a!x(8sX0jNhly}XQ~r^pA(G9utevb*Qf4bu=toX@Qirmf_0vo<2mDI7_l;r?bilJmuM1~tDLi>N$KX;_(Qd*C@o2f0Q-Coo$7z&Nnw(hY?UvnC6~;3|a{Z(Vs;{o%edw}HBTIjv=^EqU#%SVtxLi*KCi^uU03MXEtIiYbS~zWhk^>}<*KV}8fYr%t2!-j?sl-$C>U@=%v##3cB^km7B3f|bwKf^2WFJv%{bQ;*w;(~GT?+czOu6s71+FI#>*K<mLC*m;BH+%<B|qWYmOt|@w!=@bhpX9zrgyay$wwii<<`~SK<J4Nhs1Y=u17dit$0sNH71P2&xGp+ZhjXMy7PC`LhR_g46p{a!l`{i9mv)4p$;5v@%Ib9(Sn-iUyn@cf{T=uD;4<OhUt{i*F$GOwaDBK0TaG~?6SPZ4872<tDmUuuPHyN>@eKfxlPcaYob(-h}??S>SU<gUS`4fAG*gqE-uC~+Pk`k;}Bw@S&KF*<Spx8x20*&J<QBoC|Z(OM1YML|3pXNJok!x)9FKgr3!l|vzdv6BMJ9-=euG=@CpwZtq927phx=A?xWC|1jM8WLBVL@;oeY@(QZbDr>|_gobhS}w3`q_GOpk$j2M3r*x@i6BelPi=V~+l&e@&OwY_v^@+Z-cIU7iRp9MPy-5sMP5o9Xop!Ld&a}c@oOmaIeXiz^+wCQwa;Wnt)GKDlOZIs;8Xur9U6A=ww`nY+)3HPD^>~b&B2wL|~5RqD*{~{@$1jm?Ge=HNS^%KK(6OCBGU*?NArL#Q9h$XZN!<PJWJSYf}`nt}w5mRXLOUlKD!F%<-qdZU8FjQX`>*kz9JKkrj5A$P}yzR(B?<^t9{Dbq-EZ#UcTH6`d!tQ8Z%88`8RBEMJ4rDnq-s2>dU-VZD0INQ+9SUfaVJ#xi1K64gcPE4dN~fDC>QyE}aFf^m@)~6I{^L?3j}R4lLCpKig6AZk`tYMB-`6dCqFC>i<U~S0=Jit>i8UZE{7>EXL?Dq1q^$sD;zK|gS62E-YcPGb#tjY@EDJVtHDp!!1v?&ki6cJH!$QpsH}jx|4dfMPKI{SJJvLt!^;S0;jbPXb7IM<0yTvD*61Z7#BT6y${P#8f+{BiPxS?E7&!O-b4M7g}z%CrqMS@Fin{^&eprkpx#FKACj1{0?9OUf63LN8AEGpW}fG{=;wHHBV)*W>kcM~&!HQEz-x(orpf(A4eO+Fy&;T*z_qps70NX;e-a7c!N4hk?zyN`u5#>t(r@-Zgq)(zb6ba(tvh&6H!1u(aUeIenzf&UwA&nTD(doB<6G&UB_>8#=%lG$eh0&Q8n2Yw2{5XL4W?MPamf%Lqil)-M|MRaFzn;5L|V$k2enogRM@IF2{q=8qjQLaRm$w!^nB+k94@!IB?YK@kAtk&Ezb!b3adM*R%)Iy~S5bq=iB(dNOVD#X-3*D*7rL_UHkCYzo|8t-R5$QKy!5w?mjN|di5ZZXpDiszaQbbxDi0&zgHS*X?jo^1j`)@MOc1ld-VftGSZQHa>5v{t-8a)A_egy(UNw;MT2XNth3#8r%@pgZpz?ez-yOpKkY8nz!NO=7@2RHh)i^$(n>5X<|;$Ht`5HWU-eUM&^u<|aE(c5qVDJu~6WC)OU?|`82GZ8@*U=IT~<h_n>kPF^Hg~i&C!Uw=^d+}~yNM(d?8PK$WG=zQ;br>;)L4!=pa0LQ~BRHw!D0jE$73jx6y1|r*IW;N9mN$@qoK##U0LU0w0JU999^EA|WE=GI6Wo-*93h!iA;@5-Ghx)mSf*^Tocu~jQZpGffMfPb{lyQMIAYCEMDwkiHtPWvB83Ne6bEy-1+c6F<GyLQ?JO{+Ow=n~KY^+M_Ol|726C}X7z$akbd$l$A<;TRMeg#%Gmnv}FX|w$J`^&207DG)><?6765_?58B*5}q^6${>cQ_1cD2uqKU6{cANi^vLfXAgsZqn-n+M70QQYT~CW<@26utf9Z&Kxyo|9Gd2@EB=7|dmi!$!1$)BR<sNE{j-&>V^Fy__1-+;nu46Y*%D9n`du1owMQ#>8-a>Vke3<|Yh~x|-yqxS^W3W-qU#b=XO0N+jsH3+P7ao;QmgW)S~Skt{zc-%T}?lTRvZM$^*261Q%v2~OH!3nV2ah$7<XNbcAQ_2>>xYlsD1p;kEp#b{Q73%8-0)1xvJ9f=KE+@26lfM(kC4k*DclIl2wO8BggZX=HfDqqYEZQ-@S&Y*r85$0wOAn~a0QEn$#R{iQRqlygFuHmK)xa<Btv_|H|3~!%N4jdrWR5^${<Bl0z@W)foZ-YgQMI=^&3hUw#jsm0tY!otXotz*&t<`IrFmTw2(KKau;a+a%e-HF}?Kf<Y!%p<<+Q^CeTE>WQcluMm|KPL39*7z3?u<;kqXI)>fwtrTlY^0Ap^1=I7pGSYOc$G>f>h`mkqvzfr>r=hfy*PDXycmLj1s@K<VS&EF2hB7&FQT{cCBh8wNohNGt-@<;`Os`>2oD<v{6LifD?3T+uzZKLXuW;XygUW$XK<B96Mt`$N(RasPr3;xzqk79em+=B~o<r(+pEwjNOLYfKAWC_BRIgoVY90-md;t1gD_X*J1YaVSye>3&Gy474i6?0<ly-4{GWx1|$-?xYk<jMq$!~>OE-=ZJ$lpf`Z_qzfah^N>mxQ5P(`~unck2;`L4?c!`8l9+G?0ys3laYj~gspnO(1)$M!>4>t&u+88-}cqDDYYvOa7TykRZIb7DxhWkeo!U}k3$n51oHAI4qHKIcC?{SNLxeD8J@8az2#PBI}y+U`ejoj)*7-QFraYhU>8(H%d``=V7?40ap8=wXb0#2`Qp4B;<akAPB=6sEF4hog%5g0**`;$48r!kQefz7^!j=>U_i5+-OhH&FT{A=wa@{?a<LUv^i%@C3Mq&|jLBhTYtT`76+Xcn=C*}6c8B@W%;G&>jBA|y~7?ZBpx@J;8hg}Ifb=^ZECtPRS@fU|l;0bUH3VnB{KR^J6=a5|m7Ec{K}H-%IIQ|#DwAyg>HxH&w~86yb~{#%`@>m13OfNjB%d>+LaDI~~^YZ3DC(Cf~@S>|;&#8G<6Ql7x2EhKtMw2K|4r^Ln8eJ1d$;5Vj--Y%|c8BGBLCp4?8&m4|H^OV@dBxWhc0xR+!J-cz6(^6U-3V(M{RgWuqk_D3E$DW|bXBA6G0&WpWVK7dUd2bhxB9aoPnp0ZVLZXO*5Ji8IuVo@%oi2e~i|#>|7UpqIfYX0JX1o_6G(pCDUn;q|!1zqeXwFd*$!Rfe&Y?EW;fz9)jui;gs|2z3H|!99Hx)?SacM50fJhgapAx0$2+;^X1109VguLLX3${F!E`Zu>i96xG+SwP<N+)E@I3S?GEhesMfQm63ZW_pj<A^^tb&~TYwAFPRu1i<!4~*Pji#rjWkm8^_kN#V2v^O29`!eAsVfT06_T@Zpq&Q_wr4#?RkaYlOKNol_z--WN-7P$0;RiFrh9C0y8q{Kz0Z;15xD4zWbjNkgL1V{V3VQ7V6flx@M6F}x=siW88A+%nOZlVf|1T|nE1<cVf}c>^3v$Q=Y+IxwqP;R|@j2`cimyZiK;Sa*!)y;0@Dj$n3$fl&5mLr1wA!7Vott1tL=AC;bU!G;^g8SdEj>dxH7Fbdqpx!F?F5~jYsc7IHN=)?tQ?W}tVp(s(#+jlOr@hqdozUG_yjvgTJ5|R_b?wbhz<#&-*qYZDdm}fPFlWMyv(=e9<NdiOB|&Hq!~{GmG$m#$tUF|q>bgJDi8)4`2dm%Cv!Ce+bn{7s=}h2|D&2^QA0NJDRdMX=xvt{K*l)8+E_3*Zr3sA)J{(rjWD>Zye_t^aOQ$S2oSFxX8B7(3^r6)|Ieb!!!S#Wq#T9<qCmq8IT>E3zKkR@OS3`#7{SNcVD*tdGvi@wO3)RIbTY?be+8b<aGalDVyc3FDdDh01h=E0#&zgwXCh0<6-4R@%~AaM&z1$mWA3yQ(5nlK-y3s|gfUb7QT#rw@y_v;V^(}blT{Bl8r903TiwcC_x$b^0LYT>f&sDo2*P(0PXCZJ)Q~^&=+BEm$3O_yFHS;5Q=Om5lEt(3#1Sqkm9aaI@tb|&2K2+rqDj2-H~R5>kE<vyL<%1%SCOK>qfnEA8ZQ71bAH`H%$ebkDsWmOUU#^L^xhZJ$35w%)@^F@QRE1z4#C}y<#+sU!NgJ+t@?ydYbJ`qw&>0n!I~5gTmdFATa<q2_Mfe2*ypv$1DAa0@4{`6P)1798V?!m0^1>qggauT`i(CjMyyoiwR9=$f!e|~fENeR15AEYOq2#uenZEPUNLDz4l{>qJo+T@>L=g@G+TlSSS<5-k6Hk!60l7v=d2L353%)my}1}}(Kli^2HRiDpa&$g;Cy2%1bSGH?RJwp4~NrX&|WG3ey&+)b%usgNsnt2e1tVFL1o!)2l`N&_x)qqPl*DS%SI>55pUq?ujE2;-pq5JTr0>Ie93^~fqc~F%SC+9sgzC;gkH<^<m1-we5PyWV=RH{bcSO9Y?hqOo9wxV77Y!m!K(iV*lPZ7w9_6u6@H_(#JG|p5d+g+)4?c5bQIV&SNJndJyV*C5TLp{Q30IOnKj(Qf7RXtmq2)R-SmR&XGPG~0@wMJZcLO?1X2_SJKBvs#nen<ugS~2V-mr%>qy)2Czl=_T=qwJ+LF~7L5s61>}Sbs@_Z0$M$m#9))&8s>xp!cC81~8(`5b~!7nheYYWJroB|dA6&l;0DUb{Yr;rUxg!Yme6IbBZ0jC55h(OJ6ztggGGIu9mTq3lfVIgjfw=#@Ffy)sS-pIv_l-i5%hQ-TZ_E*Kd!KBXG@l8+8(ILC5%Zk-Nr>RJHSYPr+RPB(p3rv%}+dTQitbM^j^T?gtY1VA%Z9>5dah@Nm+SUf~j`?*bm~eL`X0hW-%Un=`yU03H7?9!MaWg2t6Qez{5e_2@o=+I3VTT^2Ili`^gW+$E9o?s9r&70Qjv8+81z8*{+yl~TQmT-5p1B@AV=Mfv`CK$Y26^Ji&1<=h{wTFn->~%qjKIp9!Kq!-At47(YW0qMaGJNzVze_MS)WBhT)O3WMNF0h#(~?79!b(TC*p}B7)<6Q*9BNp%W0Q}a79q@TY`}_b`A<?V!3-Y*njg&glIX-jE+nLHjb@fS6^T-(u(2OoFBVJTTEt8az>qVPXkBz(>`9r>dY!_UDHWrxtvy3>vE~PDg-@Y>Ba&Iv%`bHD;wMc^aGk|%P|nZGj6yRci}c)SFq4bq(?B4JoObnY8kA1P=PT^L)RvAx!5gX>IxXi#ay!79Z09`1^GkBzWw9gEC5`0Y0wv(F(lbh{94z_4@UO~y6|a{0MZmRS=3#^U17<t%;EazaOoHe!f3KjuwqP;JH6H#=kpGBT_MtTEWpK}QFHvmbblZz9cscJC3XdZh!U$pT!t1IZQ)W!aZ^7D2$H9{^oA-Gi$9B>j<_1Qojw!OWIfxt`2I4DgoTT&TD*zHOKJKIu6!J}XM?d*5Q09c>ry_eZsV6<*u1W9m9>dG?u-Mz^<hV`-I2yEP8!rXZAS6Hx2$lyN7U-+8$amfCmFF;HhVi37`(+EV$!-z6_#vrV%wV;;4&n<IsEqO;Xy8mabwIH8m3Ey=P8(423aO`)@9MhukzHn>vg~q6>9W-`g`3OdURP~BSy;&Y^<efCw+jAvLy9SK4Ov9vw9-Q?|UggkAa=(p18#CeVBX>8gdA1ID^aoAqYg(==#Bmj#Ok={=?tY8R%$^ZUycG^t?!AZ?~XyMbbhbJm>JyKmZh`I%G}4dWfrYc_jej6a3F+^XF%ce0DN+0~Jp279>&BJpedIyL~wn{+v_fQ%XqszEzi9Hy+@}gJ7_EBNoS7uLst<Rr{K&ue>W4oE}A7>IKdLXdBD7Vn{G<G=R-5v2!eWw;Ji0;mBwjB$(X!yBv0WfS7f}4OaVPgFbQPlf)k1P~cDlJkL$o4swV*^q3VVh#x<1=Zu}lh^npfY8RPIZ`G^)nOts;mIc@NzMu9nC;s`Wrs{<+mJ(*-A`@I&QG!zsSOI}={$Xv8+*Gwslt1{_otUUbi`RxoAuCV(5oki$BW3`}OGo({!BtihfkCEjqa0tTtAc0)_ch1Kp?M+N_3z_^IUyy~-_=SE)WZQZOjx-jaQZv>DenU%*mv)lWa0jQe-<D<`%dv=P!E5ho~0(A{-fyf?P8pEE<ftX76QctRgY&hMAJOTCk8_ohMA%qw-v;_hYT8Ca2K!t&vT+G8pVbX%rtQ-6znI=oSqMSZsiMES;p+tUiXvUFTY?$_Ql3gW=!u5EwShCU0ilPG1bDtoS5=!vK}n{q%_Yc>$;U~LzrcuX9D-%2yc(^dY6iW3W+mdJHTt070WS6tYWZ*Dh=N${iEqOLGb-rjzpV;sjx#SbgWlFA`E2P?XpV*?!Tv0UqQR%Ra4H9k<mYn4M<vkbbey|WeCTxl){*3`5f`UE8N5~M*_RL7@w;RTb>1$oS_6%5N+qH1|<x9TssA7z!>*|N({4L3BO8kaR9~gHZv>BPNW=g`3dS|pB(X)L-@>KnKp`%al!Qbf1neJv+Q{lMu$~{GAosPLN)y>#u_G|ft-FTNXayItxP`Uy!q693?$wVnNl>9GkbJqO^YMwYhl+2{|jaJ-4p@=HEVIMKif1z?9q6d2NJV=TV5?z48eylygZr=Vk1IUG@<P=OnUv;SxGunGH7ofU3w5ANJ#oUA+O0YWOgaXmjfM6?_hhoExt(;C7x*C<ZW_p!+kdlzbN&f;uyCoFp9LVFvDXCPD=x&5LvTx-i8YI>7qT8Y(FZ6bv<A<l7AI&M1*;@<>yWd!O|H|>vXO;9mo|;+%r|IEK>Xe9wp+WdVRPR{qTjD=<31OgiQMU`Cs}x6C;9f#Dw1<bQguY15xUZdc4A5!beq!k5*buss|ztiXfbx`GLc67iD@|GIoz!Y)-tsX9=BqU`rM24zUb1&7TI4&nRd|Vy@}{wg2sP(E^wC=+~<BYG3$BfH`1SszSLAI0RE#2*b20V7rk$bTBm!@ANo@BDaqaEV*#(fvfh*cKF2;B)Tq)y*}Etb!*|h!>-}&q~o0?<1PTlVp|U+hteC*K0T`$G(%sQXp~6s=~jEA6JSpYR^11zW&XzOdAM+=>WtQqn1a=bS#^?`s_=4+;O)z(GJggx9_YU}nN#fA&;N`AEocTg5_TZn4)vl|`mSetD&{-gk~tk!|HI`iBQ_yK5n-l;nhY;iQ$Bk!|D{TT4eh;(*}M$T4rBIG8CVSnAgxZiCJmnWQy`3RyTevjfK6(sLaD7Nnm(*pZJ{D4xJFRe6^OE+z|*W}ok7A(GlX>MQTkW7HCv21W~f8<zlRl~>=`B5)0{+cXlF;GpcOHc8^43Ccc-5sZ_fm2@WQ4gTx{&*LM1;oPXfQMu-Ey0u_TSkvYh4o|C<?Q3*g=Y*7K~fP>8k=7odn^{Rw~lZat!L!)_>gu)br9GZ>47Nh@!e3O7W^ANj4B#RS)jUt5Au-+E|AHlAEx(UDZR>GxF%Hd4(47QBMx>Uh{KLl*gTU)9Q>nyBc~YCUg>V__$r<%!pk*`hLcPhlvSjw+T&A$7G{40l&Y(Y=yBCVoLe<080Z+wt`{SN1;Y!H+(uYJiMw?{JCSF`~SSVf71%1FxnscAuIro}AjDE=tBB5h^-4FwiO3)A0jH0P&g?96~dF4bbphmECuf2(`;!t70+yv)d`LNQan(gNZU`m?tY}vkLR<Y2p9Emcw5slr{z&_d69hNq0&YdzFpfd;D$IcB-k5i4w>h!vYA(<Zg}9@O7C#9i0k{nrZW8y(NGerZmm#qxTw$Y-0!W!4|zH*wwn%%Ot0GHQ%7fQwv1ViN9ctKUEetWK9bs1~$$E2VP;FoeJ&*>c<KkthFy&4NOr8vKm=<i&>4ab{)h@k#!!IQOYLMeDP|@IyIwn%5a2qLkTC+j!IphL1MC^?yyRRU$VK(9D*m)v#2?+r6MHBDLRoB$Ll=goe%QaB&Qm$DBu&@XN275%>7Z`BUE;jK(DBE>O}lilMm*>UAb3h0*N~+DV2yi=tH`lw5YXGBNR6D)7ga<O!sK@a67=Mk8;sJE5%qPtzxF`y#!bz0=%xkQ`ToB)G{}q3)}$CC8N^cASm|o5)+7jqg8`%GU8$ARe^Jn!>wf+ftw@FMBaL9li@{*O>ZKT9lONEetPZ`bsCQH5l1<Jzn~<qo+RrKKf?w51SpRfb#WzTp0c}TFTlQpLnJ%)oLx%5?CA0{F*ws(x%y^(2GFv*g3I~U7~4N}sb`o?=;sf@U;78Yr*h$Eo$mkZ?>BvjXSbIUwxFcX?!=gh-NR`mAT-ZrcvqTSziNZsbcmNpHy82_C7O@|N;wJXng(}NGtOjA_X!X6!z-G<;c<^fY@_~(jswkSxI=&UOk<-zQ-PD~>v9ywql!3AKtk3RO0oO^x#9;W>WqH_nog(~_35rucRc`YN+gx1_?`JC`%Op%<9f;;hGI9mGd1$9Rl$aRS={a&%tsWXfz(qv=l@K*TNASLNCrS@gw6@o%OyRe^w!AeD|}+VtQqFwlgx~08#a(HR7PidnuWgW{6N}^jcaj)U0FN+u@*gDHwKMDlY_3(smHMEfgl%GDgq8&;cn<INYM`)aA2LxWVVQatzv!K<-slspjH0roN%U9MRZ+k&;SzfB1J>3e15MUI0(_UuHhJ9eVtm{ZYw-R5D~V_G3R42;}^}lAclk+#J-_>Vsqe4iYV&4ITA3Wglz^Q_&w1Rtsk6l-t8;O8w~X6Mz>=Ho}Wg#7~MFEGHeAACyA1oiB?zTe{X=vC$aE6Bjk|rXcRurG+LLh`EOlrT9+3twKv>^e#ob+f(AP5po_s=>16=?XRj#B1wejkfmDrmya3Qh9^iOc_w*oZi4wh55cIw#Ev%lw$ZSKj&NR@CzIqrxa>t2fG774BaF&I(D%HLS0=VQK88kdf&gJdaJR(F|`ZXxe6m5gp#6<O`nx9~#zH?Vf;m*Nd7Ng|@7p{U6&EBJm?Q68V`JfInTW9pVS$H+4$Fd2>Xu_IIO{^Qzopt7+ZT0g7ea*0#yp8EdA0S4v(AdRoyxA{gr-QhF7As|y;QR-(uSDwuTJu*2qq?awhsl5&J>djYZK2hZ#jE66w$V{2MI&dW;@m{j?Iqd#w!&lhP|)7Fg{~|`&=W#H8-%SJFkW+=Hq*cFy4-(cojP+D;mE2MUBki1e2>SP)R0(3NZ~moGeT>MRgjrkLA_AgmL=QJ@5Wxh8wNHUyjvZ>-ON8jP)n8h<gf~=Ii_==!o8!N5JcpM>gWp4#9EyChWF>+)#n@cm(!Q#WUQ&U1iN1nrbNDIfy_g&B7){Tl|9PUr6xLP7~GCgKx*2R%OD*i(CDP+g^OSN$rDgr4HnS<Nv_pbNjhl{!a2n+mwG!gv^M%KxPtGR*qhn`=mD?<26)~1UHB4#7w>#&K^uF~n-UHt(Y}3l`hB}BNuKNh2(;q=&JsOGkXi~{(R!p7cfoxWGDgh0{BK;1!w{E~2A(J3r0+qOdMx*W@A%DE-x=ncu|!#<$F6<;J2PRhso?vKwpvGGPB<pVWD;7bMKKi67Cnm=vX)O&NX~ET$@4bfCxstU@CI61+_Kw_*F|dOOFUV5=qo1IAhi4z&30ALMYxbf{isQ=qBTK&2&)@cgDeg4U4C}(XdXRk8^J%K#+sE6f)Y<mod8XX+llOf|7x(PM63vYw(+u|uok!Qw>1pyon{~l!)cH!;U9Zo74=iK``zSsYC+`*w66O|=?Yo)Q`Nig^g|-!)W7KiTKRlg;>n9Sd_$atIQBuAXXT)L>$xRo<HO(3vzu~}X`TFar|$+!qffr?r6f@$w_eK0izT9%FNM*?RKM;$D2{y}2x%Z2QC(JDbs@)I-9t`-V?SCMYA>s@<}BTNP@7#moZU!>ElL&_B&@B}M4EjO=R$+i^&*@oJtjZP_AsCTop$R=`#4~|o$Q^mSI^xH_^I30Cr&eDl5csMLKGo5272xv1y#4t^7K^*8xEac;lw%Fs*}&Pnh~Ll6v8QQwN|2#Qjjroxbvjt{h<M$>{+QrYL)0P;d3EbD)8A)_;BM5Beiy8nckzT^ip?hHGacLd<IHB&NHv9prkj)RP!2CN7KlC7b2P-J5?`v4+8xX=;ZNxVI<N{Q5Cb^5c?!`6&Hj|Ovp(nzD+QJ&s9j8N0Z?&Mw_SGM18dz+?aJ%s_Mi`W2D_fIVV_Jn3?=nHwmMx_5>^-ZKblw>2D-1H`c|*84J}^)WzS-aM@%FHamyhy0iZQi$C3DCz4MfY_e1x1dlcB-8PV=fJw?5e5LojXLFg{hG`Z1-bd!&P&hR_GHD_f2Rhq<2waFJTGtXCoIzQ6X2Zu7ZCV3gXr)^5I6XZ{-P4weV-$e^I0cc9Gh3JdW#STthtUT2ItILTXWrA2tww16P%&^apcw!mknS+#2vSFbBjrQ?WqU;yEph(7(;yXlF`bw5LM{y2fCtt~S#0pklRAOgR~oKrnIK_moN_>s5@_zLwjLnfAuHn=#NKa!+NjZGz+ZW~`e-ug$>?<~!0{`g8^z5nAa`%GVx<Zvy<LWz#}KkZLpt*>I%oqEU0wOb?uV~@dVIWsU>yD)=S$aeYzVdF1IJxUVf&UfB7awdaO<=W&xQFzc#vHO1{W)juGzk*2*6GtCC_-o$95Sw#K`6Tud**qaq6*!Ab_xPvql3AYT|}woS3gg%n@YsO&<m##9lb3cx$NwX6r%8<s7t^gwCvtSNx3(SotDoK^j+rKGVrbir!*Qcy@=AsL_dW>4m(HtQ4BNkMhl+Yyj4eW<t1z&cx2_k$vuiVW0dX^YtuRsXo=4S``!NM}nu@d9HK=^H12}`*!5K)?I+;g%;8mA>G>?!g_Nm2&CPVfvd3Cq})jXkAyRW4BbFaEhu+5BjR7Ky)JDb)Z;TR(EY5lGY9WkCEx|9Crcjncbb(Ypz}{Yt9T|j{#iM>)RRbX!mKmE_&xmL9VRh`^rF`We+p#N+i~n}2=ia2U2v3Qr=-_)n?;5PV%P7YUXv<ct15z1)&z$4NEU3Vr<VbQYXK^S$QM7b6cOcu2Mth3COFLInB%$7EAJF@a2l;DT0xP*;D(wrAbRm8k5#RH4I7q}6%i4UBeo4DqRE6mr9ai~bT~f&hXGar*8v#Ldn<DGukIhN^6?*QkBhE=0vG~LPCgGjrnC1o_2-to*{HnPUhllWmHYNLu{FNw5S&X#BLyP6-nDGq-uD^e=02Y1I%eF!c&OgVzOA2aJKf~`?R7r=)~=g3Zt68&Os|Gjga}M#5@6aG;mH7nm{8r^>xQj$`?o!RZ2foV@7Gp+e8%67d0*R^Q`t8^(=nNBruVnnyxyFr&OGt*4;!y4HkL`uUoPP2fVgmk05K8*$=zT4){XNH7jyfXRa?8;N9JqHb=~p&JTWu(-+B4k_ZDxH+0{q@!{z`CiH@gZ<MHLqM8rK`|8GQpcg4hA-Bo1GiGQtMJ-ad8SM7i8&R1l~oxZG%oniL$*b5d=EhtuKb5+)o&03~+(~u9WTpL%IYXZUKXyNU^mTr{?MVYFr;`s#lO_8r5=YA@3`#An4a^~Z<wz=H+bVvI4dztev6L~lLglMxN@_y#IxBo<Z#NG70G{%w>6`~HufDqQkWqqhhN*oxwE<~WCk?D9Q7ZVCqwU3tp_VN}3Q46C2aY+&vlS*b<stP0l>jP`~q3cSqSaz#qRiRINnJ>JofWawC%uGv_EUt>Px7ZgJ6mQGCeoa${iBYQM3yDjLRZ1)yXz&1{qtofwjL^u0ED*AQ<-){{+2&d!&ydbVRT&{F(`a!tVn;!s;^TOlc~ND|m8@LXPE!cSp}H>8h>@&~3R$TI02rguHHp}^Uw7!R${J>(ZuWCx9=;fRxkr+<LB+s<ix55>PG)cx^r;XSfngJ+G*B!o!^W&C=9$c87ib!dMx5CTmok}Bt12|%O{@xK$wY{xs$5i3HYg>PJG>+b#a4VMRVF~60Yo9z=l~Az`K<VSd;qYJ1n{{&l#781OGp@2vK)9fERYJy2vaSkS(b~35miwPcmyE2MAm^wBn`~Vs0l{Ua43$oVT75$^n;PFhX_oFjD$dUH-K>B<J%ou(ZYH*w^IX=3es;0xXZ!@?m_YlFCrwCB4>(_D0S+-%-$C$d^jP}6@Yj+(9zjU0CFk3@Lgpc&jy>I&a>f}NFow@CkvB{4N#Pr=yv=dAMVOtxDe5<8Ci5VRCk?%)qn&v(k&lJ$ROjl+^u`TC`^hHMa@8UY~W(@K%{h;+TPl*y>_N=>-wMb9io1JqjGjLqpmk@%+KByukq8dHRC=euVyA^t6$^XZtg|#X`ji6|Ngs8^PBda-gV;RX144*PED$x+xr$3Tf@u7RnN!V?1s*$Z_a&ZUjE)aY~cCC)Z)_EWOOzz#!_Q%3Fm!lCnC9c$%pv+7dlaq_nn+=S<|_Fk@I<RSCco@n}1{dkBj>GJNM3pudS+>m?uK)uNkwoZ13$v@nN3b$@$nm$S^H6ZF$u^tLslTrKl=zw^?ag-x*|<naUIw8!l>+^{5QSN4FD@70hG>E5R^hn$wo^nJaURglJIm0cAi@R16el!-Yd6VxYvtDvWuMRERu0PCgzB0u2uc%0p5Bbsv%|9h><2Tq>Qb%6wqe2Zjg3;?4SCnG#kBc1!`Qa-noS)-_>eji`&2LO#rat76Nug<(+(BLu_QTrW>@+YN4;#)#<9U|iS8$cN!|SyRPgd3TFzlfb6LC9g$rxRq%ZQ_H7Ir1DVkx;`aB>_kskB#Tf8RC;ZUZS_j*Y;6qSKC~_xdU<D|l@=c+6Cx5_D6Vy@1IC46f}+_nnJg0uGr2-24<aHTosa9ILXHa&88*wU4T+IRgt8L%<<DAFti(omsAd#}VIz<aOr}Ip6h%=TAvhG(;u_&$B#wzhDxulb%?k;cn;IX{WMsGo4^jx^h{;XAkgXXH!FXp}G2ED(5t|mnXa}iQp5QJ-hZfs(ZcD@&K$@-bm*FIY#GAp*B8X_OYrc;IkC~{Hx7n>C5&!@KML+@5PyiShkBF%9cr1;g90&F81B60KR!UIi(;yv?LOg>Uk%j>x0|NpB0}Vg``|PuZ^s)b@Y}#}V6X?3u)cpWeKqFO}w6jTwGsiZ73BRCN@PglMFycosEQ2785kI-y9MQ?@OGxLUn@Q!!tp)N<3;E6$xRo7)aQbbe(~M;kjPXL9E~dNdz|yqJRk~==xmF9xN@E-|L4*)iE<l^+Jis>}>}9Mj+kp<7?v+NB?5u-X3<-ICa$(Ps&~3@#<_8}&1K+L$w2|-#R!=af5{s`0GMZa+iq{x0{YV!^<q6q%ngYO$?oa69u9g%BJ6wq>FQ6*hY29KJz&BaEEmY57JrcXSfCDumf_zt`LK|_eV85-v!r_Em?d0pHON)!KTGYobK%(O1cncAr(WMV@oZjquG~W$%h!03z#dAijJvjXAkf>(Iw)>4%mAlE=XZqVxF8n0sNP^>OqCn9j=1u{A4nWSFhTn+F=0P$uRm%2r`}ob>X8ddGMWYwL&P}?*z%+BI!Ga0={Q`H@vP0|U3g|L?oU^AArK=uKobfg&Llx1g#FF}<8Uy9_FS5Y-+Q59-19((L0U%5Kf(8Hq$S+SJgT1&ZY+f|OM%z=jn{+1se9SWI5zqfjF3|a`7h*i7&{3P4g&Ubp?yU`^WD2MWEq}8ZR^ux717T@$W&202Od)Jj_qwPq-6A=^wT+R#j_Nm>FC^PByU;9%R)Z(B$zY@3mtvapqgSxmNK%gT7L;>4WYT;MZ8qdq@EGPN<gdZq2Vgw&bVd|n99F26D0ngs(@ineNa->f3k{fL!!_zYkVoj_7ia`{h0rT?VH{@)<f0e3D@b#-(ElqCIHs>cUG-$7b;XomwH$g${%~hL;T%H;XUKsQCLCVyUFg+5FWD1z`Z6d9Db&Q-lMD8w)dOomN^{_w`tAzMO!7?zpiE$-DH(SJTW96U2u;cUO!t@RN5F(#w6wWBFo@PgU|TU-kaS<<AYkZ<7P#l*;azRKVdPjiw^$6SpP2(>%9Vez7V_|C)_Y6o{tM=+oe<JvtpljWBm{Rm=r?E*?%`jN<LS={{9yhpRgZlMpdGP$nNvu&^NVBcZ#jEJ48m{)${eFY6nPy!KI^iyW(06;l6o`mY6a*!v=awja&04gVOA&-a3k^A7}_#e$&j}R=XS~8Ot#Y;y_Nv?ha||$%vnCyU|x7@JaPVDsT?W|zI^P=SdKigt(LIa$2KCqx~Z9n8RLU-8C!0_M}~uW#4r<vDr2y-kPZoq<jt{TvNdX1J6e0R;u)aDFP8aDrIG0%p3g|y2t#=Ul7)S4ptdn6BfW7Eh1$UY2QNv3m_u<-Hha{G14mxjQ>#a)Ea$&rI3rGrzkrYD(-@|kjNZ7IDmR(_0wr$z4TBseBcriRrC9XuiFQ;KTSyWqENdAS>Byo2q)RXX*(fYk|Gg!&Lvj&s(?6j$LWGcM2lM(;PF=~T>OtF#_RSiXB_{Y4!mW_QOi#_0Oh<|z_hdHnI7G2&SnsE?GD8-B92tua3+Z8KBdHN<puHJyM(0yC<6IBxrI<7z_Ti3C5!^p~kFgq5+TM6ZlJ)7VDaf;ca}<aK)N~*&HmAr$i_o@t6Q1t`NSf%Nx*RlMdBOu0ft6UFw{bLu$&lNp2TJQA0IN@C=yNRv<F$k^u5#M&calnx{EJ8BJvS>1ICEl*mz4@^g2EGFngt8TJ(-JRo;kN;QRRYU6$4qot6)Rp6GfAL?Ov9L{8)tSz<Fm%qh{&vsvbV=%mp8ucI#9V;d83am|OhEh3$?8Ud5f$7{I_xnXp7)2^+KY%~}NS>gqw+sq0E!_1e~9kR+I6#ZaS+r#8_#Ks!1PiNnE61>QzuGx%}<ivrDHA{EM_rdcQw`rgl+d8J&$>}@M_5!08Me`6oq*X%@gxO65eMINv^C7zuQXS^_dlJC0HzOfJ)PTQ7BD!Pmjht3yTUFt?kelC3(Q7vTWg=WcD_vxPr6vKKwF2y}yYoDV+(?74)sETt&exJTFQNwavDiYDa>cuP|L?+yE`~3(y^@GiUqd@wkN#Mfl(Se}S(50NQ0nZxsB>JCA&O^}(hH&gG9=*z{!Uyz0p4HH_oN{^B*6nKXd7A#5PwUIr=H(cD8e%SZ)bA?<t|CGIMh<4UhjfyR8vwT#RMEFnY`EHPx4l@G*v<?Onp?J&>R)`(Y8IJa7|#BV0-N9*LD7me-V*I!N0z&&jx5k?&i}FJmi%L;ShiQjXW`hM^|k&o<j&1>NYae8clVMURDiChRDfk#0}1-3ft%}$;gT+>9oYc^njNGrG)AgS<ycl-ocV&qFe1WrO<E8jSp+Zvm_>E)+g`6FF<Wv%cejZQJw5y|2;UTk&Yh~E^8)yfJOe@z9dK9vv@g)t=!hFYDc`Qt(|W&Q`%Z(3XP9j|0KMFw?%~cD{iw59(m03S|Bk5tZ7*?YhC}wmx^XY!ZTS*mK@QlLp57Id`}1V?{3a0@BP~BlERHLPwgW{3A`CU%X~^UIr`EFIcM71I*q_X|6Mzg)mQC3JH&wyVLR<kTkpp`{ve)u&p0?p;aCzl<DO(QC+V9ix##cy%_>72B+!CyvZn|U&CSMgr&lbBp{nzSNBFLI-C=d{YfG@%BpTN?^G@1PeG&M>PLE%}pl9G^es%8h!FkiriD;_8q0-2#&_-|2!=m4KY4ugc|Zw6EON?tpB$6-A3s<m|CC|t08?QGpc(z41~3XIdBr5!^R*BBZgQS*UMP8NH8252>7{FU9S_z?k7A+wp0Nf-sOmb0@DuCrx~EQs#nQmI3e7|^iw(T0cmt2b~w%U)=F$<%5Ou;o6|P2(4i%iAgvA_QW9@;H9XfU-YyA`AC*I}wBhVE`j0gs{;wrC=T&%6J-zRP)BkY+GUhxv<Aq64Yol!IX!}QSW4fY=Sf_f{ilQD(#&hmbT?!NGkbFB;f!;cNiUUgxBy~2}!=r!tR{I9h402zF%kR;AZW3KF)fAHx64h^BG_uxSKO})Fu#BtN>DQG&*OU&*Zyd^^H0}2qUif;N-cauO_L+nSp+qO#>#P`#dKal1QhPkN$ppK86!#u+L+<#K^^S%>H5I@^=x9EO$EMyAe|M((J_m_GI<{6*06d5`C)gZo62UhwHPZ>2R`2NLuQsoS|nZi|A!Cwd(8{0Qwhz=QIZ|);`|J1Dz*TC%=7*`syfTV`c)&Pmy)pmfwhbG^Xv_=i4hbWnyov0NT5o!QIe=EM7Ym%P+=z76SyE8rYn_%(A~yx1<HdcxM`=+5N-sdSfau`OmQKUnmXpG#sq>83876zrGA&9{u*pW(XIx0Yo?BhAqRt$#-uQgAk!jgXj7oCrzM%JM0WC2IEko%^Hks5COrc3Ah|kB1094pX6iXEQNL3xkZ5mXMnf8o#v)XX`MhXw5%K<AgGHJRI@KHa=FIa)|gB9JHxM~2@kqK4FPYrShPxHT{Wps@z`B~rKo_DFd*#;LsZ%l+Wx&T_UETT4C5_bq>Un%EJh60kkZ=M|BxsIg($wBuVz0YA9~9_Gz#|cb7=}X%)&-3-BQ2NWEJs#aG8iygD`*m`g*|&s{m#aZtTs?Eoo647%0;#-HZfAS@TT{MnLd;14Mt7@t6ApP-+ovMNK#j(Kb{=X~wjF<{Lt8dE2<*K_NVDv%AL!zT}u+=>-IneBgXEh$#R9pHt0R0U$EVZ714|@IVz;$u21C3OL=>GTCfI@-g@<6ooDemtcC5F<BB01gS7BQ1j8fAq}Yq5?TE5yfr68qq&KFTt+bC38(KB86J@Eg9VqmX*cXRx+fq$P+J+fPZ6EXv6H|%#4#f2`s>8rGi4A6qfqJVD3DrWWEWu)y$Rf90^z=pEfB>3%^^M6{_*jND`M<XewCk>szh;`i)QzJ49(b;#S$xB4}8LQ^JoT~$uus8fPBn(RwZ2Cfm@Z3Xf0OCSSv!1(1TYmt_0x#;J~73j1@vuk8m%GAc1-WO4FkUH}}@1)~uY8Sw@+#Xg({gU3-o+C_91W6~I=5tb)90fR1K@fd9hlu(mIjRJFJj6fH?ly2rI8-h$f7)0a{%H!gw~9jREM%tRM~riElSGW<bEw(bK9l}koxV^$~|QuZk@eE$j*2-UL~Z^+I+g`1#mpI|Cavm%ed)koZInrnWy8J|v17n7M`e8A_X(_at_ir}9|yI}`&kERLdD`PuOx;94tVLG(Uf#Q}|6RfX5A1Gerft;v*y}&l(09p|ASoHscf@!({?7c}l)PrPPaC@BF<;k4204ibUT4}!*ep;5K<GnYNIFOFahvm!Rq~IhyXDHJ=;lQ9ZGsY4wUW&jdb@lgC<oQV}Sn*@VliwaBQe(g>r%xmZ=|>C#dFkuKU02CHP=H^A>Qys`3ZMtNj%JtJya!dOWtr?LlYHd_!AFHxCGslz^u=^d4mYN*fyeI`U=0j<^=kfuY;Ny)Mwnhvi^Gpx0?-nGz*}6oBBl1+NaU5VqSJyvRYH66<XigB;+>!KaIj8&vwj6lIKs<8yRgf26-P(XGk+?J;yzrl*U13qW~h$9qNW|?VXCQ){cAlXnn`lMc;i&6CCGtxtpu{1p+FqVzdSlC2?K-t6P>=*un<$CRqFk{r53Xz#(p<U4?k5}PX-8G?7mZA>H;=(X_v-}w0`D<P#xn`Gf!wRs{+>yhF}Z)0HO0G_Zi_!nIj+KZtrkzU`F1<Z>mKJ4!0{R9hEc^ycaQto3L4o41LI(6Yc%(+U{{pM!zJuCfN+nn01ugQc>Ql9oiupiP77ri=Lm(XbjI0mxb+!;b7MD`+!F2=uag}@ZrKA8@hD62lRQ5YyVeAL#y50wF6eLattpqZXQ-Uo<0u_0$(aY5VZSk%&*|OeOlnh>a&zpvUzgT^QsuIIuxVaNCX27p=6q&9RY)d9vw18r?e)YN_O)?iwAR}Dt5~?BX!=M9_Ur?CQX%Od-=UPLU$U&Y{~R?_$*F)gQesn>EJo;Q_yB}wnxy$G=M>pn~gIr3={7e3;tA{kpkeg!RvwiT-ttrD?W>^%0LMQ{O{=(EOas`+Te@`QnmkHvUMhULZdCJmtkbPVtXoaDfftzs3JGQ#g=B)$(iF4M35NgYEqGwi#<&c)b@iAwW6G-EhdJJ`Sz!$zv|-{iXfE-Rx(+S#I;Mrys|$x7~gJ2pE!~3%~IfZKRwgYg|bT;jmync+^<IC3xJSL`fAhq+XC1^1b!ihH67{f$(?Mngh{DZXS$oRdd}qU=LW#QW*t?Yg>^(`E0iotg9;A9+C2g-TYfv(OY&1+^zcf{kDylaDI9(wnf@Dg+7f1+QJivR83O1uRYn?0u-~&7l^_P;i2n`xL=I*%N`FN4ueK1d>@mB^fW*ssI2jJzAPikwrw$gXe=qkro;bAwg92IV1CW5FBCygd7IMPGwqG=tp>0N@ATDOfh>5o-Fd=paA}K-^SR2#R)abj^J@FyhTP4Ze4Xp)}Iy|X*7s}TLNV|&i-uCPrtzJOnkIo4ymJUy%$5E+s1!$8V-G=Z!dIk|D1ETE`=YYKbLr#7Y!5Vs-)$8hzgXG?<=M(CefuIkvqyhl^-K9X@Uvx?sl9}WCPC-teaXJhwyXX?s4j3GOS+LGWNy6^DQU4))U%d=G7eN3XN>vyK;<~UajXocLwWK$UWD%0erb+K$ltDaVd#Zh5=Dqkluvd!k6{ZcMsM25Qnb6>>MVCcLP)=0Qmx;BidX`&9_9aHf9kzxrIS>~Fq7x8Ve*`tD%&xy4dJtf|ebtE04`p_9d`NN5#C4B_3U$Hl(`iz6`Glnux}=56S1@D%s@%aGR`jb)NB{hod^<eg3LMS(2eHo-iA)l0!8?D}E7=cGOJJ^tXIr9a?&s{-%TfrI*6Kl`cEYvkmT2xrm%Jr<`0GplUl-hX5Cr!;dBz_?YC`q}+5I!$DMEwDckRYeZW#CjGILBH!0|{1i=7v?SlvY(zB)TdD8Z^ZkoIv_eF>AXP0Hth#(o9R+(`~iE}#wEQpl2H1&v~~*)F39j#+Yhp1Q8a=zp-5k*LN`T2xid3+r^V6D}dXL6x$^KWX+i8r->DIpa+Hrv7S89m`qbmlU@@o5jxxA~Q$fBu^~o6Yj?1quIzX_aE7=BvBQE(8+Q_3om8V;jNv|b?FOEJEipNWag$Ikj>19OB<|*Lnpf~qEM~qv)XlDd7iTs9Y_g{033+Ccs?fEk<myaG)bJL^Y+N|5{LQW5D2w8{SyhOHtKiua34M{r8p?c!}au}Grc)xLEHR{$S(<=j+4K#<(WZbdA>;a2DIx>$hy~fc}BvWq#cmDN@2+pV)4KZgv^O62m2DwAv;UnWIOUK75dIUB@7wjx(I11G@BOQMLfb+2P6cEn6WI=i%(;GAcR$rq2cu@ogf>xQ^ub246VON&n%TG!kkCDjB_~+OdRP+<46WERmYD_SZCLncGJkCT@tB&@pvOxDjO)FnbUzXrnna`37tkcA!y<Z^b2ykJlIhNy<+5i+Y|gJ>dr#3vAJjEar0%W1f7-<X}jZFuU;ZJi$cRHl;h@2BPs1LFs(cgI`TA6aXxfyp$rAaJz^uYSsEcvAT>ABwfDqCO@rejFzjQCe`E?hHvosc6R=)AtMy*6$wi@4anjD4mkIghzp?*#2oPa8YfC&C?1wZ~b>Xzn#nKSqHqau6h70+yL0HuV1Fbgf1OKE35(#cTWLye_G*iTLk1VACNGSaOtvUTtJ~}+Syxy>!kn96j04IR?0SOkbwoC*Ff-;oK&dNM58qC}{^IvpI+4Z}jW<0A{xzKgBVqH*9s)Gn3^)84?uZT44O<7kc4+W%@t5ZI4FXvQO0(}cjmDlcKIY?-I7pVKYeGJp#K`iPb1I0-A6#NbVW7vVWu*9Q&K|nYU4l0bE@<o*9@?2^iX7z5NHc*?_cO@IKBmOlB;-lN-B8?#x1Lemqd6~T}TEl{{-O_0Ki$Rtfjln#Pm8c0D^|7<Jx{l26U0s)UXa=6;{2C#b&5(NiT?e#<LqTf6#?V4j7FB4IKn9=TdI@{Vf^n!{-&9{>RK@;Ubxzg-NGnU11<C3YL;!@Mu<^%7(ZZou|M#zTi4MQ$qs`MHV&xIt)Oxp3HaL*0Mq%r<woJdn5z<yY;D=8&JcXngU3aF!3qo<nXFDuo3n985A3X&O2@u4l*3n>fgOWYvj97$vrfNx5W&yA!B9b*bET&`N|9q@$gu9PZ^#F?L=kD+X3p6u-^8gSS$l1jY=4XUL9(DKy)QGin!$HIbDzi~-MhvT|d1D7UsZI~p0nZ5X&|FwV#NkZM>K2ZDMHIGDR4Ar5GdZTLQ8kCLgS(bhA~)`(D2f>{PugK>ajf0<vAo<tzEsQ`t*aR{+ldsvUdQk)NUVLfJ22T*ndyce;wFB)H=<~r%qivDdxH1KAAD$R6-JIUgR0Z^2C3YZ!?A6*%@w-6gP-7#%;h(OXKhK)hhYt`5|qjUYc?9?0$@KG!fy<)Pwkr&4X8|>+J=Rt6-OL~YQ;Jb!(NI)bwo!b?HFYJhKuhxud75qo{a?RECYL6hE`RSh_=bx#_=ckxNY=f=Af!@kSl}uhrKtF!He4m({|&Q9wp?K;6d`TJZYQ`x}jQ)kdVjrgPnev`!H{O3Dy(no6**9k1j7HQE%FE-;yg}lzQ~EY}Db^rz55%hN~&+rhKQxS;5;O-Ku5TvsP-P#El>%L5xHom=uq@&Pc9j8tQ@4tB0IKXcxTlV+%;*segBX=cEKeCh5eRuFtht(1Ppu^DlrvcLU?Pri@iq9U%f5jRf(31ij>%f}RcSiFHGqobY=IK^x_V$D?N8#s<OVTI2ze>Yehy<71WHFLH8(l%Cy?I~onf76dnDt1vVY3`{gdmQdi%wKUL7Bh8ScY~8644@z7|=juK?6{p=n97#h8yw@9(@YwX;olawQoSN+568Avi;&oG?3;?ekSd@Mf+grp+Z1GSDXmqX4Ra4}T%f_SwoM{{K0%$Pemd+m5lu3~;dEE`NSlKWD|5(cfxPdm(ntn$;gO@rwd#7P2buCN4Dk3qz1&s;00+8K)7Y8&QPTi?itQsZ*_<E26^mbt--?=OOW|UO`$$>s5`ABul<`2`4VHYK(!I=vZLqqNhbZ$Ow>Ide4*@g6twA>3P1J*G%3=5Qp7<0k%87RyYbJHXp-6v^=GA^^*gf$*gG%fq*?&&XrBbXiv+tngA6hY4;dpz4)wVv%cv_p%huBl7S^vPhg4&N52gK88O91g`pm*&F6cnuy2DG<7Gac6|QA^}|hcSYUyjCO-F6X=&4<=k-+9_Y|aXfR>I1Gfqwmr@wS7KH;4Oq@ianL%yaUYm!8paDzxDT1MWr!y|@R|s#U9Uo%631J*jC_&%3NOeDDq7te;3M+)xhnK}hx~V)ptU(RxpFnY9YgycRw@orYy0qo8_EkDDALMlyIW>SzR1IJ&q1q33m%r=<|HYCajtrfEbM<opw2cf8@b8SJT(|F83#y8hi4o@503uUnEy(R|P8(&7K~FMzk__(7Vz5iWU(ruu+V`+byn(<&)QZa+B2M4N?u=Ukw8Q<o@WEew9wd_zmBU^A2P-WHm_wL-zeyo9<;Qw%4zduJo4cF$0q*54YreKdJ5l=_@e<E7>NEEyv;lHBH!+H48pejul2{BFn!fddsu6Fe$0I}>OH)sR0;cr_U%m?>bqqP@biZy4y;S^g$qCR}NTtBUM(D&)Skv(#epI}ii-afcW5*mISBjD4%<uR5Fh)mi1U>`r;Lr~h8fP|#1!)o`3b^wux9&F(J8%*#*$S;DR%>)~js=_E3m_rE5RXqH?t*>_!}(`XzMKD9#?GKBb9`sWKg{NL{U1}hBaK8621|^s@Q%(XlRVnf(xgy$$qfqV`wdd=Iqam!#Cr(Y>jqgrcl4hD0~X^qQ@EXs+2;+KDinOVd3dchftb0iOWXJ+9o;qah+_o?lB;#lxoGE?8p)o(!0=+<7^oQJ7^GOUGaA_Dp84NkC{Jkmd7%*q6qaNk^b^v7yR?9UC4!ZxW|tqqp`Q4>L}jtY3AE@TD}!7*ud@ZMfMP9IokA?|2L#98-)QFbu%Vswzvjw?)ir!pwMux_0(2J5wYnute0kWR`^zB$xFC?p6-~2jHV=YCoCFk?$kBUlcv&@EWMU6cqVVq&Ay=x2dew(pH7{LQ<q<YNz<sn0GV0#jJ{lw6BQwAmcbNaD1C5y=r9K1%=x;&lrPuhfz@XI5zcCsYB{P}67X^5VhIjGz)c4#VcRFSDjwVLzK^FP^#RgA-U@|SU>8`YZn|0fT-F1nltIk)^g8MqJ5Wy*xZQbtLS9Y!wb@`FOY=C8_NT*{Wzk)_2D=2)A@Dl)HC{2+74>yiUuD`K2)f0{~^pNCL6nbz`GV;UD_M2hjBOeP9uRm7EXtAz>H__xqioYclx(F3u2l_2>1>H1TXYKFRu6?Hd-It63ilPO;%N%mwyP-jVBYnrfwrq83OhCfJ#lxL-vdPzgRD}Jap-Gg$sG+{#SO}-T|2=Uaj&a4r#>+ZeI2iOi-MUd|_=Z3EsixU|9fp|n_v((6{#7PPL|caLhoK8-RwV^VrL$ltjDS5UprOk+W$me>bkYcUb4<L-XHmCx<VuIApeR&#P*ZjrNX}7DZ8q2f)yQovW!vj?3$OYDkyo&!#-ufeg@i*{S|m?mEfpM5!~CNsp!fzw?}waaDVqOwTNPGuOY92}j6VV#o<5SaFUyBWdJ=K^$LCl|ymXsz4KJ?yjfA*-HnaWjZ&iQ)NONlZUMD;dvO2!u-8Q7m$w&_OY23$My40f4;)x>Y5$DVXB}DRTptIMYqN>WRiNnDg-mcr$QvmX*R!3k^>~iZnfLfwhbOi7RVSg7P3Hj*|t3oK(5#k(y4%P}Lt&r2F0e18>aH-tsDsxEoIa9f<8mPYo8(fh-uzakyocbGJM+F(v49x-vuX~K!Mu@@!?0G<6!f=wM{TQCl^$4yQ?6Oq*m^4?D%p6&fAw*uJm+}rs2<8fI@=PT4pL9IBsRNR(R~c0(7wR2EQCE)gXf9W2E{sYUEqz@9Rv`lHY)I(UaT!L(Q`S=XEtzlccdOS#B{n-i?1K;;EdAjI5T@2+!a9CqgNC%eUxW+kEjGs|k&pJ72PG!EPpUqF`<To&WA1@B63f||N_)NV`=yb__x1M#(=Yd>|0u<If`8VBgjN-QQxe3j7K-_YXCK*bzABs|L8ry>dZZ~e39w5a^P8UWD+Cg2ZKZMCoQ0?fF{j6@&u=Ee9Z-3W7FsI+-qD>`wekoEihi2VS$$2s4?D}Nce2VYTBASo04Csu9#dGHq<KEIt$?M_cE?C>wPt<K9Ix42vp%wtA!F6B^d_K=!b)VGTU~jnhDK-9d!-ug{dV5Cp}05+N?f`b5f3y3Vj*42=RNMwT4|Bp*+uI{e+ik=H%<+$SN^Qo?*Og*-=C>!1zabp;;{6%^;zSl2Dt9^FQK*aEwlpeZ)gn|$bsFe>5Qj3wh1Q5LRBOSXL&vpyiLk!-T9Yu!R|pF{P0+4{k<{7?pD70B`#>%Ya(9M7sWW9Z%!&bB6O$*nP1ju<@0toS5OB0j5{j|jz4#vddY36Y)0>Z#y&m@jda&%;cfDap{kIG8IT{S0U}Mx{!xiQ*EUw9dyD*s3PJ`|u!aP$CVSa>QKFGHi0GU?3Z8GwYq~E(dnGd*T(js0O9GZESplIAxi~!$)+R9liO2q4xA46VQFb;VT@k;UPrzc3*j9Xu5dU@?l}5Co%4!+@b!i^@IV2^NrbQR!g~VeHa(E#jWIQ17hG+ohxCJI0v^tG~K;6>Ec~G~uC-uOEzF<XUhwHEz8Wp<|$0sy-^FP<K5X-wkeGQ+ES@}ZQDD4f$Qr4||=6E-8Vuf9*9ON2uV@TBewz*YB;Q`oij^@>Aulq$eICt=%H=inOH<i`246>f_Ic$!&Ffach!^7mR!`y-5%>coelunFHJ)^mk?#7wqD=+_g(T|Kj`n&iq4aqJ2Vk0N{Lk51su_<HxESFmI+@K{)_>oW+_|3*zQKM-;i19_sY0?-Sab~z!@>m*<agGo|bl}?R4{Tj)%8)8^n*Wm|<=D4KB$;J|YGqW3qALJ>-%dxO3Efjkp>#IBmcLbi?|UlZYoKfMo%%-CLCQ`0+{C9Li6B2wGG^UY1#xO-cdvj_ehyHX3JYzNkbHj?y?}@KW}SIe41MQl^ku>B=V>Z^(QAtUKY7)+(;`uvVs1oKn}=K}qe9G(h<9LrtF;wnvY`}deWxW-z!Uk9WrGg!LZ__>m;P@86{TLP`49!6!L+9Rpg>^=@oIT%=r3!j`2{RJ&_05M<y5oXaiA@7%TYY~$Xv$316ptNEF5I(Xz=*423YN5LFjkq!YjNebr8pJ!p<Iww1yNwVhr?HsvUw}NS$r+R3daj16^^fJQ;K6wBQgL`m{g~s<EaoY}_mlZOZrFgl5wdNp`$S%Gsu=D@Y!r&d%b96Rx<-*%Lopb{?a_WsR-vu^^zg&p&IRg~z@->VWs{;=J=)MGh?89$XxJcx9YxtgY<_i+XTnoC3P4snbp>6Z^TiU;^V31F%Xkt_9_de=O2=7RK$n4mY6M-G2d5C@W*pkisiWmyFW@s7wxQ8E26eCt$uC_3jY*7agOMNzA*b{=wPfF9vpY2gf;|cU&t)VVQpMElt3|-o9qC!T*;#=3(k`#m4cDFUrHOWLb_-;I{jjcXA%YV^qIm_%z-pl1PA7O9qVtCB<QOAg9f-!qebrrDvoy#M1CGZ<)_F7S4nO#p7OK?I+B$JiklE>MH2JAiFlwBEu`psS7lVl??>`Lz5Ztn<xK>2Iy(yi5DxpSe47Pj-fGIoHXC)#UU^LI=EVAmU1K-sDoH&c7+veYk`H);`Mnw`}N+O)-jO>s}zsMM7`>iL*|9{ptIfzMa2BVqiS`#NV3VE@!4ze`z!y7^G$uAxat4!ORV<FiyEA^W#B-jmtjP1xT9lD5Q4Su0?=ob=?%Hd%{8;7kR9=^-;zYjQ*^FCS$=&UNwo^rK|-7~s-lN$wjObuyUL`Uz^?czOOR5=4B~yYB8%zJ@*~9&05bMO?3S7}<V~rGD76<-Yc)C+6gau8QMAAaw|AXA+!NM^E>5#;(Rme}>9I4m!Pg9=Zg4LMIM6zkX!2v%gN&?ahx^x+II|p+nE7Axq|O{Gv=gEfOuj0zfoEHdrHTp+QfDvlveFfl7CQ&Tnut4bV3>Ou7Rgm@t}$PL(z5Jt(G_|;J5`T11FzWZEkJC7461mnb4%rfT~Gz@CTQpb?Iy3hDS~Nl7OWC*%GV~{kr@(di5S)C(A&~7q2}r-vZno~p~AfNlL~kBZOE5;soYV$`8#|dRS)VgTvDIz;49VFE2)!QO?@5qE6Gp1L9Mjp5jqvg;TOgYg5W@^#)ksubG?-HC7UwI#KD)iV{uj$^OwvG$fq;IHc{@r^)ovmM*;L|vKRGy-kvm!8pa<>nnM3JalN#NXFDmDP|sv(rLKEsFwF?~iYPQwZ!G9-mcpmqvB^wUqFkWU|G;T#nU;WxRC+S~+m4zamxxiZZDkl4DRz`8b?#W>T$kqv;hY6T%gWa?8~+?sL;$5a@kl>URc8sVjHaCWbFa4_`L1&+Dpq}jm->rmg_$1VT`$<P@sni^_*GP<s^)2@lR4HIl!s5r)M>rNpWgi7^SrZ95f~2i^?Y_30IF{?LzqE9T4v>&lSyW3p1%O7nJ+6|snesFz0Pen{B=Vz1L>#@0pY2OkOeHdMp&X_!4e1S31{Jx2(D(qyoM}_&G0~jPHv99?+s_+Gi~ol`+7(FE|(5UnRu4ZHDVn-7t1=AXUC@A=2*8Lh`A<k44)j$fqnB4HzwN-RQ|~%ax4PClX{+5T^`8mxN)BlgoE!y*P`&xB10%}HiqejTMQ@_Cn@(Wg4eF5#AcMl#2A(_w~-?N(_JMx$l49s<fzm$)P}5cl3YIO`w~*jp<z9(oaP+3kqcSq<yrGf;PDn*=7<UPf5l`OUHrUC1Df5?C_wOvh}$gBDVS<{!mZ~%U9w2znP`uBw4bowqJV$)Z`>R)>Q&@js}jugEo=i}_R`AUT){25DPv^LL^h8mGz4=3a{`V6FJo&9A!+;02#e``?2lt(O{cwXZ_{a-sGsx&8>dgrHkIB_wL>02JT%*EZ&^Ln>S))hwbgBf6W4}4*ve2IM2BrKa6VLgy>wjAVN1<4t(CNUI+zs7NIs34(Qxl15{(c);dC%bpFx_vk6hAqNi&1lXK!Ya>;f~1GrdOXvrK1}zg;4n4(aox?prPtqLiYhdH>ppCwZxQ=bh@D*zKLNS}ZZ8=tTWbYPvrkPu4!J7TY^fNl8jArZWVg(_Z@2<B4zO+Dh+~l=?bdIjzMIs@93|q?3jy!<kIFQLk~J6;Z4+p`7!iKip*U5{w1p$e)=EQMR0PpWduViyQKX#KIwbPQtCNugX{6Y@y*J>D^aSR~^L~ryaz=_Z)2-vvgsTi5s#i)X~v$NAw($1HVh^LI#P+0uW7eTrC84KVexfb&m`^Rm-Qj*)u7CJV57r4qW~KU;_df?+oD|B(QpWon9YR=j-~ggOPqYpYu!c31ZF#OBH%hu;&dlH!XD!j%Ru;^l&^{eUHb}s>fdH(o=E&$A0}O%+-e;XxrE9x$4h%i6^9#$)xBwrsMT1SOwblVXlQ2*IP3tcPwyL&YTR*7PrBY(XIlPK^B^1zH*mTI#upe6$S<tWGws8;XU7h2kcX?^FBo#Pw2-G*NY>`i69!;6Gc0Mu^uEC3k$a#PUnsbJ()ZJ$qv%;1X96roLCzwcod=$25gn@Aa-&QNIB(4;Ec#S(HWU7>y#0KK+9=HAXDPuY^-MX;E0|vlQ?;pj|H^Y__Vi!BIe^8AIRjRHDrS);Iejc4y{?*jqNPt7ApizLid&(X=%hF7&087b&x75UPnd612t&jG{B0Vm41Y<6a%xSLGKU{07i;9>mj!(V~s_opAx^G=hzbW(LkUI^a`k=X_i!V<rVa*16ESTx(65_KM&Rb4NC1^$LpZHTXBo1Qgv6zz#(DT(UEyP5AXvoULPl34Z66nuyB%woMl-{8G2N(BM<b6l*qiu8ZeT-#_6a;3a%5SY@HKjt;8MKu+vsnO1fnBG{`GZ@^H|{JxH6%YnP=>NLqR!A%iR=NE#%_*cRCJZ5(WBiq~@UU4Fih;1&{GgM{|frezYv+g*$_y`6NC_Mc<2yPP!Oj21@(X53sZE&v84S08P3`xtw@txnhe%qmO%s4Y<}4=n#KMPs8z5;tPRJkospU9-{Cl2(UhwJEI(3!ANfY1Vw8Ysiqs2kLfCzpl0*8e$sU@a_m~*%G5a@TZ~aQ3jqc>Wr-F%KlnepSp9ptu)7X3i(-IQcN<9n$r4j)~U`nuk>o9=Zuqj8yq-D?G}rKM4`4X+%-h`)k(G~Mlu+hYW2r3Ji&8<+eS-;Lwy&`N<DSGN<_?RUtTK4Yax{SU*<V#IN^jipH)@TO4;gfCzis>>H1rWb6xAGX8$J_a#*gY1eL%O=5|i&v?b=mwDjb(EgVi`SuvON=ZqN*07mRdXG=<_ypcvcXQVe)Ngw{nE2XToPbo>`WvQq?{)`w!^^{MYl<`5f>&=~w${XFwp4)q1Nu5`EXQOya@2rnTU7JSS3f9v%GL{%AAqoXUz5_|~G@5oTt3{5;5rX%lOel-+nl;%*+y00N3G9{C6N!nPE)5ZN!cNr0|4t~3sZUc<3M#Kx`WH)yWm`*86HI~S+yDThaZpVB#3WH+)64~v6;JF*e0^Z)RPmi2TmQ)|m7wrjH!3<KD{eM@iQ*++{6eH;4Djh7R1hG5KoH8|h#obKu<O!Ix!UYJgoI|Pw-7DwLkPrVmQYy&+g1qYk<^l!5U)tXhAk&ZdM%z{uA204OlDw6AgTPn)W#d<%vh}#K4eVpU@$pr8(H4qM6FxX@j3&;T}%JsvS1-Y8t9|;xveAvG&@v3&@2f>c;KBQ_yf-y(O<`~TmXsz5(XWE8I$^TKT!Q-jHR7(aa>srZ8#lKEYgQ(cqFM8k@fJ*JLgNY32`6}kvxdp@eK<N&B3ow+*}x!2StX82p@8&QtAIpk9X4#D0DF((8baCd@fE0|8#f`%(yNN#zgjLd_v=aJ{tE}8RVJxz&s<w2UN+8Ba$Vvr<?yX$v(|`O7PQCUP@Y7ZNra;M4x0?*7b=`$6zO<Ao?8|$L#RZrJB%IvZBko+yN1fyHb9iizK}dM!HB91X<Ap_i;|h7AQ3YO|bOO=S?L|rXBn{`0Q}=$Kz%F4~$JCgpc%(@ww#Br-P@)Z>qY;#WfHHZwiItxkw%iUJ+>r4~RHP&PWIJIM9TDCfqZTBhcpp000wz0Qz_aSriGCZD@S&%&F%C!sE#<XIjaZt806DQx2tmu!=HFGfJ<Oyoy;1)d+EkC5LFn4v;WV_JArTM=%d2dd8ZuSUet2d*l>FxivUEgbwET=F68ymE-rd!8RDyIM;i-O>|wFJ+kzO0Xc&cswjCwp<)Fk80KnKWpzmsxoy3!)|;QN@vdN{`MB#{_NB``*c}c5)Pg8LfuMr6Di*)sZA2jveku9TNtjX)^2SY*?w9<U!mbTnhy3H`k7z}$n_4pWbKBP%h0SKu?p=n6Vg#k6HTjyH8jYP}I&$PrA;UA;tBsBpaXOfft17K>6g-qCmoffnp>bd5@UGW^#ld<VeAsmIrZ<~VSI<_J<&Q{UCp(2gCE;y3IFQYzg{TjWqjTI~GzX@zZ6J`yD=O`}uIyH(v5Uxj*VUoQJ@0FJsA=R6QN1*JkTT?+73H-c@SPlzOj#o=r;yQPouR@#ih4uG17iuL<+WPuI1U!Y+OHbNud15h@=H?5N2GCKRJJya<bwIqa9mtiShSoyxC0(wm%HNRAC;WsZcWB7Nn>2~uSg+#RIcl~uF!=i^OLkqh8x(<Y7f!cz0Ryi&NP#v$@qCg8H39jTu~vy1PcrmC{S29z%fiH&=l#&yM9;ip6q{jYtYAfOPZT<F$=2g`CL#IQ+K^?@633mKi{V1cIq26eQdX<<MgTdl-6tUc_&EHyvQdaC?G_DuAw1CniQF+wKv}x!SBo<pOv%Cj}~LJwU$*nT5A?lZspKgqo}wqDYb~0Kr!Jz^96)haoIsc_1nxj(-<Pta+0Kb^nJuo+NWg9cS7pKJ|}oj_m8I<M@SL)+1?JHbT7h1mv)(i0wxqKe^4}bX-oG9=8xncKGMg+q925LoM;hIgAFXOV6yc}ihoZ1_HT8s>!c4`<1L-lMi;lN)U}s*nPvn}XI68(L=c<R)SCR#88aC3-72}CwEiYuZs(&<q=fv=tn*HZ+7ykT)WuyXJW(I<{}PkJQhNNI?`7M@c-A`I52RtJMA*405&#4MbO5t302mw+2;|{tI2em$NgQf^RKmy;%8w<)P$eJ>5fQ~g5-`I6A_V{lL@)vX0Po0&s{`2JY|j~+t*JYaO^#ELG=mTVa0qZ9c$lqGbhn!<PJy%XMe}IUgxDklP+X^3gOFKKL>8(&+QY=eaXpZa5)SKOBBKUQNm-#+lume|q>*2pNpfLHu4>C}e&Vom9Eq$tO(GFvE+fJlWy`Eu*U#i}@mRFl;b?BO&kgzw{P_5!^dk?O3$ux4J&><#tK@JGPa+4bXfA<*igC-xnYcmD_k#96WCX=sm@mBJ8e%GsS-;8CgT@GfT%N;p1#qPohY8{b)7MjBM$8s6Vro=uw}c_ZS;GP;&l8YRtjfLOkerF4K|hh_lTg0o7yCvZ%m%JG@)Em+Qd6UE*wyhzr^FH|F31Y+NlePMltg^eo_W9&ai(kV(e6OH?g20<rr3ao!6AO#70WnwkQqiy>iNlF!Bz-oYz6HXsw)){YFgYhq6X0NE5#UKhKnK00-iP42_a9)&2L#s5r7i=5P+AW=DNV1drfhjyNOE8Pp-{URMg}waoV*8!X4W8nuq?l$B2bT+(>{oHap|aQ8I~N97tX$r2-vGfn@VNn@q61L|2Uj?`5rq{JSZn!q<|fIgAKKDtHZ^Xj#(cgHD-re^JyvN$l13WO7_nAcbxuJqUhAK!O|JJs%Ksx)^Q9Pblw!e8r<eD`(LuRx>3Pwu7LQ#R+o`fuA%&XyRYt$2i&m&bT;8%j67!V#3T{$~XsT##wZF<@ihi;_Kx$V2{pC!dSt{I`$mN$TUZ3<&8G}N?X~0W&?gS*3NH5i>C08Hdhi~r--$p5%kHvZ@e-ebYMfFw@5>4_CL*xZ5fWuMP>Wc$PW2*C{L;gA*+2-%qC*zu9L`J*1@uH5F<C*j1VISY}X`=nn;*-xHs4a525F}-~{+04A5ptQu6_;&5Kt{h#$OoXT&Ttv!ov&<slK6Il7C*0kgk=C5r_ypLfTdC;$NZNd+YQAOf=-dg=e1+pTuKg7T<agXYm6T96zBJljF_VgBHw7!KD{TfU5b`J?$EZWlez^L1!g!u!|oB<q*7pJoM_awK%d&+7iUfg3tb0?)U1dF4Yt(|xY|eHv2g7XBKo1!2SDG~wH%fY>Vnn2R;Z3_)EQ39SVNP^oV{k{3mkYlEDdU0N<bmG6q%mpSWgOsF8bkdAQEc-r7X5(HDitODvzXRblLO>3OCARxqJPC|k*)iONkl%ro-SGl+Ym4!}80ut2>-$+J`oY!cc<YM01G*U93wA{3(`f<wd*(6<1`cB<$>&!=&PC=J;Lz=H6#W1zOOJE60rhwtVGDNzJqdHBQv&kLXVp{e7<9Tp2S=JRN;_bxb0wdli-t=UR1hL4-zK>MnOT7sZhjk}#HtaFB6?z%{P1EK+t8~31oE#5z?y=r7mKPUMFw)7uH1;vM)mf-hWc;hQZgfH&iDakoH#Yt7vlZZ3xzqxO2I<(L;7M~G4tCOcrBO7uWEcSzo*7x`wPDjl`bf@E;2_5V9`vq?r2<F?k;VO#;WU7iK~53(6`HtLNvjkQ<^xmq<I6S?vF87#T8eSqfv6+KyT&-}y0Zy75p<|1=qevcux73zkmMvN9<8_z8lFYC&tQ3J%B_K3U56IQ8$+5i%Hd!->&#XR1On0}Z8N6q8=gG{_Z*X?%fy1Zk}1v4WxUhNQI+3}CsALujmHn$q<;i>r!C|4{PpuRgZ>fD*N_dMr+ujumaRV8!@Kn$K~r)8o^1RGFu{E0U*Q;zAPO&kEDzP{m~U*`()+X{VZPF-+au$z64j^*Si#`7kv3ORq)6?27w2J_UV0FD38Gt7pl!;pHKA{8RyiXf(h-en{S)vI(CtrL!jLS6CwP8ia9}``8Uv{l=5Y8_uvm2=8JRHqVoZiFw+mnUV-I+IU=pUn3??-)38W#(DdjLhKC*q0hF>;{)JqgA)V1_hCt<X3LOB>}r7!CftD(u8P6wnS!w4$Xj#U~ZGezbQpcR5M4Q~hds+vv!^!sFoRuhJS@pfZOBRshgN|B>&j%jW&$3Z+!?5oKCj^0PPDJT7fj_}wK&(=>o1vsuc(Y}=7@kgX&N;+Q(AXFdqNTJ4u;QK|W0JB1L^QHILL+Ij(Hqhpplw?OnZPU48MH&JG_ot%wqvMI)?x#&pZuH_36`-l=4TK_VON=*<E9gy01Hq}ZE!xkmMPB?xkAgyD$}7H9q7IHXfWN7Mg!<+KjKmpk13C6ETX51**%5MMvjPN{l=QEWujoHr++|g)NN)!4Jo3iE=B~hQV&9<NNEz}44xwsVZEOs!^s}yrB3KE=BK=Sg+A_c-W3GWJ)(1|^2CUgQi_f+H8~=)_DxaSnZr0g4X~b$H&$(^a2=t$?94hy`*;fumk|D9rNyx^K5Jy-@T;vF$snSwUy3%>!iER>V{zTycM!(;?)RbanC7!I}KG?&v(K%oGCj($QlAm)JsbNiQSVHjQs#PQ)(zg4D>SnfGL!ejTBG%CY)VCM37gwAta1)35sEE{^F1OjGU5ewJF3bwx)qu6%M)?*GwGSN)=*n1?LM382N6t<5!@V12)LZ&PLB(P#kB)>Bu(dZST#NKMFnPcv;siU@`_(S|+9V2`0t>u1^RIf7$@!*hgEGI&OOj&3>qa~@z-_2Y9L|XY3b;3k&0C?9ZUaauVF|JKn3X#4wdUi#>Urj^8D6r2>L8r~LWi4cl*qg`t$U}lcnj7pHWg5@@cP{mU{5mQmW%EY+aC+S4yOVj32golR12*NTX}&HlHUrVps%LhaDQI7VlYAbh9f-YMYL9=Z1&Q7x3s{D;=&QPmcNyZ>~Knkos3hUw}MIcfgAzuVbZKDYCsqhK%+b;Z+_VSLM{{Gz0sM89hE1yiwVqWnNi%DM%S)olc5gp@k*UK&ol`_se_`EbQk-M7T??Lj(d^tnw+F&8b3r&N?TtC1}Mp-KT43yl?KV^`Pb5~t#sd#@LiXWGlam=huNZX#y^Wb0ZrcLT%D)wuE$r0zAQov2>4CEh#ChU=y&r#xh(8*m)0XO$$LR#+I{|L)G?FAPTIkI5*|^(cHTlvzZU&5$n*=F&rxt&js<xEXxcuCP${-i9#(N2QIY@HThtQGq$Ux{ISEb<SNTBGM;Z)0?+|Al(8Y!k*sIuLMXOe>91f4SXdT4y)DWqsW!oHq7>OGy;Whw%W2JEU5PB43zj&$RI#8rV*F`bWFz?ud=i#>6?Lyul>bE1>v;uFqt62wN2Co(6UUSzi$%`v9qIS0K>0kAc)N-kSTPUwQAmNzWS(0rd6!7btD$>o3u5Po2E(nLrj`OJ}DFQo7Ks&z(v${NY&RS%TV3M{j-Fiv#(U%|}Ay)?Omjj4>2ZaaJ)ZGi`ZId)42ab|m!IbjNgJ;_Ym#oYP=4E}WD9vx^*83#SfJ1(SwPJU(BVBx*wEu<wV`o_1`dtdby{hs`l`=m0Vu0+wdQlr3Ec)mPV#nC6VqM>T(J`LxP}~#In$K8ne6PJH$zg#wG(f_pKYo+mpa@jxI2kZO6%uW^t0Te}z6a%qoO&hIdtQn{T+YpqA@ov{Iqdy719`|JT|gw1fW`0svL&c+CI#31Ml9EHo~pzXX+$3Q^!7_$G~mLx=8~L!*R8b(>QUNqrqCw$jwwHcp_7r;zN`a)p_WqAe$xI(b6`sR=-v+P1sTO<HQykQK_&aZEz?D`dRe-R+lcU+%6<lcD3D*;adsrr1{2AMNT<E>6)-rFy*KUd>Aqr%!G>r{ZTe-vx!ovuMGm+dyFEMMu>gKNlNOHNGZT3AteiSQ0_LHOevK3Z$X~D1Y~3r>uV>IjwUi*p0N~ZN9F%yR;a>F{_pfSWdlbM)5@U(DC;!cz8dGO-r&BP_afzL^g$913dQqUcF{$e(m7n{$rr%(k)zK!-C_|_l^2l=8tgf`*w52tx70AK-^&s{<z#wMq6?yp-OzdA*V;AqBL#?&2$&*Zq##oxzU)wwlwX3i~B0>_?V<zr322Q&cFu!mGK`2AfYTuG`OTu$?cde{swtK&VEZUnidicloD1nZhQ+p$Ceiv_uKs8**=k>c>jjQopR&;Z%D&QBpHngvnz#gq*GHuIBt0rbbx{W99N20}k%QgkxXL6&OZy?xw@?uYHV9Qa;j0T|0UA$KqYR>$Pg_NfjI;lM2F_>ZOr?B=;0@45#>NHkD>m8=_`>L?3l1Pz0^DbJwGaAAk%Jkhy=1E>)A(44lao~i>0Ozk{Rsb~YcoH_8oh>J!0FP88c4`zN+7}iW*=CVT(rb@0aOJrqDpT;uIwum?0xoxje*d!oYb*?S)KOSemL<$$-2jC3OSWKMuB*WbPZDZA7KLUKB-#!c)L&6nGCv0M_oJs8QzSUO1Tg@ew}hOC@idB$nu;TdH_KqK{j`}Qtuu#5U!FQS(dBGcWpojUd2J_jI44j5`Eww0o!zox=o4qYgE1h+Cn~L#q}H)|uS}NKaXG)iJUmgCUjvtx)L<QYPUVE((}$@0;2Mf_K6!<a0hHUXw>(mJg~^`ulXuhbNIS!4u+D=qwMB#I`_CD(gch2da(>G}e#B@uG~~tpiJpn0c#KSs>6}f74o{!GW+grvW~gP*ee?tU#2IuUdy2RPBl&S=EGDcE7xJN&)xGr6tHS(pC8-ofM-Ii($~tB`uhgp8vu+Y_4z{^V0`($>%Sj%8h3MtM;_p1tNN+^0!9ZVxda=kiI0bm88PBXvC^9l4h`h5gm?zMbaUtPgGz2Cyx_hvPtNZ?XSYd|rk7Wk&nwcIWAz0=_KJ13<|HF$%7v!=voK*trwiiJXG&J$e<&9=AgT{A<OoJ&Kn-<~f{e>;_^t@GD!2pL?2UM+BLDR`5o2RhR`5h+5DsX4y7XwMQdewBO=La`|?=pyPAWf9`ELZ0-WrX<Frv<-kSUyJV3_w)!0Dm^Y?B3F%6)ID*Xf4m7yd_glR(9js(E(D_08f0TN;LETlnCTNAgRjKAn07`D#q7{?ss-q%t=eA+)h^OzF=sbk~0_GDsnerxfMooT_cWcb4B$JbO#tQ%Z>!NFll@2?8Oi6jEr}HT+yuu%-M7SA+&oW36orxcqqwv&5cZ9@*0dr$kZ%!J2*`n07F(T%COUEPW1gw7|LRgBM`kEe&ovp!BS_F_(F-E-%?&X3fVZoaq2c=drY5H5+qOu^3MbE<mzbyO%c}#NugtIzT>qpV!I3H5aD3F-A7RJGVA!pGzUBEJWC9Oq0~QkA_?IAXQ&YXOnAXq=7z>{bPtorK6>E|D8qf%Wyp%QeW?JkD^&<SJy{UtG|f@51VK_PN8z2JjEq@5(vL=gQl=oI^+<*~o;HMu*?ac`h^q&mNJJX8|M=kV5D-?+<XQ*?+yI`1CS;;h{&Z%ckiSAb&pg;p0wl-zBdx7@kEQQax>@in^9D?ynB%voB=kMX56ZMQ=8Qe|gjn;gkvfS~?mQ*~A{{^v6Gmo}#%?zTc8VsntoqruZKssnoCD^49HW$(_k%&<_^(lvc!E)6_m9C@b&WQw(68$2O_)FWrE;hxa6K>@98SODX<&eLIf)}(Qxo;=%(D)kSqMJ>^u-w@M@NN<U+iyZsd}(0R;CgDAg&Uop-BHN9Q`qWrRMxqt0B_RS!Vs5wBp*9!8vL*`X=$h>&><O*;Kk0$cW?L-VIlS70P;%k3QUtf7@)B=^X=sEjM;=RE%$fI;?^>%@{(e7X(wX-e8VSO%X{f7RBM9$X)Qc8uoSvAP11(0{AgL7(agCIC8E*NP$TfZZ*D8p@LWMh>nT*PVP6aH(v4$SfBbK2a+Vp#T<Ry*P<rOeUu3TO{R7e2W79ei3Whz{%KvI+C161A94S3Xmz9@D^B7MwP#O^zQ!9<#oSe&nDDYye?Nbf(oG%1E~T@XD*Np@*DV}rQf9YexJLA(0I`8^mXYVi_Z7$6N2JNKvnJ^B__moUCC@2e>JZN%9AQ38nIc5&)j|=^6GRJ$zxyEKtx?pZ*P}Jy3+fff|9tH(l(iNMK3J12V~1q7ZYN^~w$!`yS+|}U>y6_#{PCPgp+{Uj8%?W8q$ro`i<_C{R)b#_qto%><E}q4bsCHX0M8;$@58p7?!tOt$f=R9kNSOoNO_=@>XL$685x9D3;(gvKS`Kt@TxtF32iF?A#iOSNcz(<GYEtly9VMJlQ}nDe|{ka83Kkv>nC3ELWy~gP}M;dFHhYHj$!mDDCKTUx}+Q?WUZ&&M73*W(Akp0R>49rMkm%4t!NkXVZd$xT+;?EXQwFp{ZPN@u7OPapS(ZxDLg&>j2fnv;B5_rYrenEgoN_<8NJie)85i{A(>=84*A!Mr98;`D7$$!Uc)N2IXF7HL6PKNArK&VC!?Sq3Kdk=xh!bNa7Eba42Jcnn;6SvzanMG#kkp*2l5Xyb-!z{wpyS?^Be+tJLrarp~p8k(o&8M0>7Cnx9J^2vo#U1t{bK5S;lTPE8IcF(4wc~?9vpnoDF70VIrHbqS;v<D<s{>XJ9n?heQc!DX&@`SS^bydSvk|!r(#GUkhopms&cDw{>{Pe#Ri-oo6!s)AIEWK3d{<!AEar*gegWsLcx@GU1<9sHV9uO-En@O9wfK`K~lLpjF;)D01F(`}ksoCO0^O#EiRoT-x5Zo!C7@9Od9$Z4p>N&F5o+<o5%qFUTiYtb~UlTX$?+Uj&DDcaJCXyWF-(sWtWk+JgUqe>JX~tp1omC}8Y+WCTsoWxOs6x}cc8BaC81uSFGvca7yR0D7ONX%^n=y+*ZxnqIK~!VI$ii%I3Ya9ob_kv)HuT2i%F#`0%$z!)w+-ko?&jtvIN4GAf{M|p+`)!*MDC<tp-?)eg?p1yw)Mr}4j;w$&Uf1{%f8u%%SEzKp~`KyStu@qHym#x+aN4DO9D*)qfA&;t|)+?$ZAS`y&eWaecF<g2IMh<T9Dk(>C$UClGPpQnH+xS(IVI?g=N^FoPfYd6lJACns74Mlc*CmasrIM?;un2?KNUi7-xvxj>WPVcU8fa;L0N<{HM=YJnbG{b^A};-i#OCnrBJzBcCu7pR4p0DgKp>iN-m4C(Laz=?8#_xcNF#)$IPo88v-2)@QxS!3@(4{k&<RWEt?tE$J202{9*Vqw<Uu<~C=7G<F!fTvk4b&MhWrb(l^|QE4seHa<iuuP=K@b@sAThS+C&j{03a&4@c1}iQ;s>m#hgGwCHGga%#r~Unw!B-__#17w?Ws0U`*%iEWvxx4Lg%oIvP~3;*}%+KQwJEC?ILGIuxTD&ZmgZRLYqxPSjRZP}GL2H=(jQ7ZJ5N(O=UX_L(HXX*UH_@*tYZHjVVZ&QZPyf9LtP+38hP-h3l-f(-gLI`2>oyZnfD;)F1=pqhJ?;gSRR%Fx+R(V^dMH|!srFp)^|rQ3`}EV6KL{Sta-A?f2EK5X!0)E?z&-x>G-|27WI71|4rizu#K*@{>e<L3!O7Oou`Q}pRWu7r{);1Wkalt9c-jK)MLBlDzb3Sg;&w!#W4zm}9Y*Z<U4{#7}P+=pR_&;ZD?*h@WADU~LY0^98Sl8g?H`Nr02R8R1*B?gn1a*U9O06fB$7#gv2LM|!*-Fjkcq7r!75+h;mt+nGsIpBTSMlw>JpNv{~sjtZVNn6ETf$y7Fa1If>D#CJ>zYwfWzvhJca~dXKAarxW4mLC7g18tsx8qY?$_U(c6RRjh{4*ZX-}|idPJ>GM0tQk<C=aPfRZ8hTp{wJBroeX$<W_8-dN{a-$i4F#4C`XhnsWtVVCvZ5`#8s(B{zxHW0c0zD&<D9e+NtfPwF{+GAja%{9mT<F1UG!DxF%h*ieKndrF6{oi!ysJ-8l3M&oa4>l%o}cvt}oi7d-5+hbYw87%gxK|?Q;)_vu8vj3S*qSJt?I)%ot=Qo0^hCZ1c`>F5IfM85pV2}$t@||$vh8Nk&Ma0R#TksXOi0I-eqeWCVtdb7{PgD)$?~y!HCVkNuy2Wc22rUv~DAd-3W)8{lZn$IgB-rt)BJpx`zx=G%pwKwgHL(sP7ZXjXpigXF{n`RIdqx(e3iP<2sdQ%t&wYh+tkegbbhgtbX%9Uqs<>E=L0i=BPj`O{XpX79dnN;IvGxj7#^!H=)89slJu(6DOKO2r_<e|U=;nY_cU<%#D*7m;Gw7wNXRcOE{RmQ7y{Ipc)x$c2k&sRjonG4-7%b3@#gp=(LWl?2SpkQ~(3MPl=)QCPH#msMAGOmdzLH~a!B^a#V~AD_Y#37aRO*lx!hp=RiV>-iW40k?YGv&dbXz}8W3~B|XOzC$Qp>5lh>8(Asx7KgmVMLS$`!2M%~#GGeJ<xKl;w;W(_gj8K@?wo`_o`3p_cUGErnut>`Vz<`VY*Pvgoo18og;?VjD$a%hTleK=Wo!@A0hC61cJdo+p8OnjF-DkCosksvR%pzg`z*&BC*)YU%~IZBA+Hh-!68gz2Q1mQ;9fld;O$DcNRJs*V;#KFW|J+So~>y_KtBW<LiR>cD}pF8Ls{Gf#zuSt_j_IrLysU7sNW7a<%MN)>ag4^O@!Iitsj4*<SW^0p~V0a;-YokvwHPu0g}P_+~RZaf$K!AH)+#73RRipG3@E$vbjOJsF0v`KqfA!frk-cmCYU6VcIY%h&PBg`b{f6#Q&O&5zBTGO>!*&OCU=0Xo+3QTWMHg~u<!Fhg{&lcFm5(ubE$iq)goJ-HA$c}q#m|O;yDQ55~6K`rt`Kh*}qFS<^rN+V>RxLq6lv={7QcLt>N?m*j7kdfSk|-uYB+!zb{`EMAK+P*pOBjSX8iEqMqQeJ-^8OSo!<qwpOq)0Y2B4)`gbpxdsc%lSg>5HnAJLL0-RcEM0+d-lUwQdko`w!@28BN`#tJd}5EUi*vjXd9H`Tg*!KQ=?ay<f($Gbm3;3cuj>vC1SRBx56z+<%I%8h=ervC;3lO@^kc2RKq317&^vhucxW#!$ti84F?Twf4hqI(4BzAhh%*)wn0ZGpEqUql0o>;OA&Q^iwrd?VFP8yh|AKL+v|(C}hM(4e&#HD==SER>QCVg#5*NsO@xvZTdF6B(xl2>lO=b5K|xI*ouGdc}JLxXG@7hD@$%nnKTCXb;NrlVAP)n+zZ-McHGj9ew$bpy<m)^a7ABNfA1dSxebRc<XkjnNCEakfV0cvt@6|b~A9xxR0y81^iMI-v&OTZ4Zy86d?Qquk)jb>q+Re=B`g+0F+S!8is--ClwQKd=-XC-fJ`$E?1qRGEqKZ(nTQD$d04CZ(+H(>yj7`=+q^lHQq6(r0>eM?c|8eFK=JW(Txt_of8yzq9wrH_Y|t;gx)&WiR21Jj(znz7lM@tt@tUXTU19`hl;8*Pbm_2_`zAhNMLssbsnK)6zM>on6~@*??PepSGk)q6Y0E|vGSS}fr+!0%@*k1nV|vaEX>)Q>Gslzn722bh`oQpiSP{rkq#}71QL+jF`82`rQuK#{q!pdFm*8qsN2F+@Tc$qp3Pp$V-mS+n0{U2s9r#`o~3rgl9_HIk{fURnF3MQvT?DrTeqH0vDfv~q;;m1rQx%p+03JoyRbZ_+iNuUsxrG~$pTwqN;Wsr!1A6t4;UY!Rl`C$B?<zz4aS2KB$=DG-%r;0nKOA#F0&M(I@UAg@%==T`=+ItAe*8!YX9h4S&v%KM%lF*-7@|^sIi`Jv%#k+G3ehp;agh`o#XCSZyIHP{N7jR43?sQwfqp_WQEn^*g3*V79h%`)zUQ50_9b@AE<*Wj|4MQ;&GYvNv#L(gIJ+kX<d(f(T8N}@<29%k|T0^dCRfXcGqQkeMgIgwgyNYwLH{yrt+!XEi^pF0sai%iFAF`Igtt{1doVRkJ8JHQcde932Bytz^a6zZaJ+D3avKdP;8XdY#IvyIvS<oS7lVFicUwee#=Bj33T%)V5n!L#>1Ie>`upu6_J@F<@z3EA@4`m2)NI_Fxi=rSwO^?C=%Td6>}O-gVyPo{|y<Qh0DO77+53i|GPZ4?WMq#uFa8CM+$BN_H})U=GccSyEw9N79kT&1Uz%%o9L|}zOD4KDE46BX1QR0;BJUh5~6OsK>oN2uZ5aEba}?L({tYA{qV=0Sr)$e!Y=1rMY<1+5BV>$UZk-sKK%GsN2~#es)K`4o#;pZB$!@iHFCYOJG!|FiH0W^&}<+&ZOJQH1I4!{DK@BBycAZsyML-jbF!3azgWts7!M>o1^0E)6V4O=wdB49UHWTSn(_47oGCICl1<p{QXgbwpdvEG)a?kc_}IxvGB#%?<JMH~@q^1@G#aVL_aUSo^XRXo{EGiWBxpT7ex3s~-=s}=XlZLn?4jA#p(Q(L>d@lzvs@-v_s2xb#lL*4`MHmzs6da6`<-XF22L5q+lQa<sh3JTyD^)Im#J!5mB`8^*GYR$+5QH_Adj`^SM;A4qQ(~W9#oLxI_Xvgia@j)p_OFBdJz9naEXa3(h`JuAV*YP9Rq9vBhmKDNJB2L4#8sT)W(%|k#u~`Rg1oluUcGn{V`1BuyFc>{%;n(Z4I6BeQgbC^mE2{+bU6?9NxjNBd4y+^e95;(fjRhW;S=Y5e1tKgPTBp!0xNkZQ)j@6%YbS&NaLer5N&`2`%C6C&ye%c*f)mjWm%0KEiNaM&<;Lu7K6!J@eYaA1KVNzw>4h6W&o|ziF4IV@0Zk0}!#yX#|dslprHS*&GK~&}kX~)fA=`j^r%Qo?%MH!dusgYRHhazD_8h%iYwmAhnT-nHeQ7WGrFh)8P}}V^fD~K3US<b;C8NpOqRLYPirdic&_TI*ransEpTC2#rS!ld_M+@fslwtxXh5S=ga6y^5&2R|RkS5V<j;?a8iSAY=ot-gwwdyFq2CC`GC8Mlu?*7*X(}Tki$BLDX_1R_sk}4SSN$E$M~?a~Tj_c_|DT8gH7Nyx{r*Fd_rm@{t!lLb%&D19ldTg>Ixmk(FW}%Z+<u&bS#MaO*C-s#C$mZrKhTx1Zk<y=;<`z*+43`ze;6C(|iKAh_4HNNmA_mT~(b7W(T|7oSN8o%7)9TLJN<A?%J%=WMfF(XkB9N<dfF&bbHd*x!$mQ9>^mKjzc`yOSlPahuS6FShQ7tWr2?Q=}BfC^;#q$U(~|Qr$ryls*KbvrnvvALFQ#G`iU0siMP_WXy5{i5QltTal9nA_#KX*;cHz{L4qI+UOz8Da>)l*$3j9+CGxGkxY);#As9ZzG1-7Wy#v$_bbmJQ7o&T-kDPgBRuf;A#rw+tXM!lhkOU`3Y6c{E08X|HQ|x|8nei6Z5OuQ&r>YAPn{#gg!A|d)V1zM7XiZW)(s6~098i!Z7&soACQ0Ae@X8-<U?*AhKaxQo7kmt3GN@lU0IE6xTd2*T=6k<@9{fgd6k`}PNOXvE&{?!V`kZB<Cmwo9cbq!Wp{h&9=shQbPVL4iW_709VP;Id_!1?+B~4qR1wt{rI(>Nl)VC5g(jwkeV;=>pzVOHSgy1qa%mya3^Q4mrBP?VO}WCZ3k$0e;VD@A$aFFCd;(&A)e&Kvw*|aJQ(yHmSC<&a<j_3FCz^cL!Xv-O6@$RW_70VmqX%ijl33en{hbMK1yTiYJh>NpJOO*f5TC<C&)*i%8x7*r@`!sH$i{|G`LL2P(nZLyI+JRfEo}3J1kj_3q7{D8?2R81kD~;?Y;GDlD?oqF@RbFc&9`LqPa1!pN{SD>0s9}Y{1YJ<N&vFw*pIKM;{ch1n)-l)?oh`20zMwH*a>k>{XX5irnCWt;y@)dkORD{J_8}_hBb?~4F;Fo)Ur>xI+?|#KcM$II-&%qYAmNew-7+&`?kgxlYm|@_XLV~lfAuyE_W#)I;2IstDt`y0UklFiw+fzpqI7AV9Zw7zhrn>2cbHqTA?yHnO9_mGK{RqH*^7zRT8d#2KXu2jI5&{j;y8i$O^|*J+zOk)+{YBi2z9+2=uQ{xSSOp@S4eiU2{8oh08Jj*l{89+@)YhOVT(@7yIG@Df*(4Y{<}j>4luEF7RqV7LD{>j5Q6N<1RhWU^t*Y7>;=sBrf?5hV@ZEzCfm3wfDmb9JaTQE#Lw%;>ubXYjFFRzheK0OF~&tC%OF1C(=?!4ewuib}0klW3gTpXjAHbJ@j|>FTeA)*}f^(ZB_9f1*|ciWVjTO$o2hfMF55++209uHg^eaKrCD-$Z^6Ow#90jkTOmCTh=nJ@}an_vt7JwLGTq^D{OoTB;kf#=+K%=I)!cIWDqMTAM0`nsg>-d3$_!dhR|28RlPF;2~4cE4!ig<7HpI)n%$zj71JwDx(dEQJz*8&7o%0Npp*72#$*CDdWCqpWw@QQ1j33FoREKQYurxicI-vQ?;T&u>DWAchn1z%{hjFcDjJ=)Zlz4yUL65-Xj`!f8(A(5E4sPD@dL@>{`*5;X#Ltg?XmsFm|-34LKzZARz(%QM*PWNK;##o<)nRDuf-tGoc2h--s+j+P?lj7SU?8?T!^XZ8ID`SFzL;>U-a6CbL|SFxBdamJH957D5d@40cvA1*fxh--a{Jb3JXsdABixl-YcKhx1TP^^F`i@uhoB0e3<0Dt`1L>q;=w6-uPJT;8KYU);+AM9yJz*KmkS;4zKfiIgu8N+K#XD9OJ7H++N1{z&FK}W{3&RXAu|EV(K@AvF`zunE9V-K71S@ijEa7I=r=L(zY$}KrstM6$Uw5KJ|i9<AYR{@WZYxCJ&0K%>x)}Hf0Kme-8kq74T}~Bsh3q+^!jTD;Fx_Cbmz!esJeJdd^G#PM|5Bzee~SFgSY*<3W*BquSNN1oJ?oBCsdx1*4+T@s&$z%N0pZDM}LHM2GBSd~B3mCRQR({(d~!KV?G&ahr}AA;P-@*X6_C!`%Ibv2iz<=gN%z;)9+1$mhH3goh!$z*-=Fomd}J-mjWb-y&R7Ba}oNbD%MYLpJDrOk1~EpLS+<d_ZDdK*%YSA*Y7>sm_2a6Ip92|1smfZWI|IheWl+3#^l47dy!0!46^xX_1V_9k>}YukH8xb*YPF2+}%fQ*^q=f`D*zT=zVY+zj#bDXQEcH!m&mM=>8gexiE@%3uRKt;{!f;9zA0{*6#_%m99VJrPT~Hp18T+NY;2LQ`@s0=sLoC4h5wCn?nSB$q$d=6?2RD+qG7D+Vj;(FUa2M$jE4ap}1yM$)+g=RVjR)keo95r%Cu6$Y=ct%~Xn{J`_3Z|xS`c8YYIS0QayqOuCxv-r5E>?mf8Urd(!f(4_qVB+oIi=h3<C^=GSFTD`Z+<u!B8oHG$myM#xgiE1I5CjuwD}jl8vB7Py^a`|1!}ohrT+2xE_aZ-1C0=e|{Jm!S18@bur>D&qrwI-tC;}lDSD_53OUK!>h_V+lLnu#V_>|M!$7bda&OxuC!RC#X(L9g^5S-a|Iq1pXQ2NdC+!c@s2|f^_D&h^bRu*lUm>?=?(T?f}_$yoYwS8xK?|}8_F?s%uu$@NAN$TxJ6~T>p_H3m)5eSp=@#{TL3<5OKaN~ncIf!Ubt4j{8tyo9+)dry|YAjFAYsE*IcdxovHrtsn9AkPr(@#cs#bGlL@%=vfhy~}QRo56RF0>ou4FYsQ=flWxAx2e^M&Pd+{x0d&e7*PtTj7I_5G&YE*o(qNbQSmUeHwi!)jjxnCL`}Rau{fSRY+^nQ^(>ALzEKO5UP!5K!2b>#@Ci!rxff+#&RkxMX7(&26o$eo9gQMg=$iy2!6RSN3p>(Po^hVG(O+vozugb-e4m5ziaWg@|)Be=dwM^oXNl5haboauWE2}l}<fGTU^|VaTXHDQINe2+gW2|_$48YWs_CYTz|!nLPXij8mGkBz}8Ji<fee$^wWZBQF+xHlushO=y%Xbq;d!#wHBX8Y+elZC7d0nN=AdgT(EuCtYIzu5yMNcLwqL|a@gP^+eifYUW4>_PhkJ`B|q-T88fpf44o~u--jsogSN{mL_;@z%+v_+Sv@0rkwu%2L42zn8WfG-8;yF4Oyd_6M>sUSsp4%YxLV$DoZHkd15#j6Jy46&+XV??_;h!b5Pc8JpO7k*@IVyvJ0&D2e5)y6CPkfr94qrlrQ^Y$Isf*nI|HtfIG5t)f_bi<@oF)-Qf8hR@>h<t3eAATbQd7iqg>MtCb>f$MdIJJ5^hbPQ|p|r8;kdM)axCRbF{;-w|ig^<=Fk1AVQ;-N)PmV#~j-0#M-L|gD<w_955a9Q^U({Mv*rHXq&b=@%Mg_V#3Z&@$P1PFCGUxuA&g`3_Y7_W|lPNKs++#X?aH$?N!uu;*W_OM$77R^Y}!mzi6;@?$gKmN|%7F+0a?Fec;H8<lC}jH98kEB(cjJ^R5GXz+D{)hG&&m0!(JYt-Yk$Kt=w=_DGpV<7**6KMt1|(Nc`n`jh@}ELR&sKGn0IB=mG#gCL0X*MOY=T>Bvq;AxlK77a_%{h-@Vt{=eVN**N86QDpQmBySqvk^twA1Ut1mS4KyN;>JRK5C?Ma1zE2vbmz{KCb|9zDch_`x;UwqVzD3gv&$lDLP*Vj`##u1AI2cUmXc-i5tG}4*D0}T20<P7C|H0siabRq!5Lgc=}yz6I?a7_0oc2oyw}VeilQY4CZj@AKqy3mx{RfmI+~v{EB%!Y4Pi4WaN)G`0@YHDx5C9n}I+lj$4@&kBZ%z%NxYP1?sJ@u3gWNy1`nFI{*l9zu5@zESI6FGbDaM5z~sKUsNNSntso5j3V<9^Ns7_9pfp>m!|!~q<Iz)=<+Sw??QY)Y44_zK?+4QShO%#kf3Q=3#)m3kC!4SRy_TW5aUu23L9xb?zEkwBDA+-m~;9Vhv;E_vc{8!)}m4%7l6i3KQ~bZN@1`1t%Qd>B=)Bi20Ss*c;Q-#%{)z~gKB<GEmrCD#s2Q(4W5_z?v`lF!1}7W^8Od^dWZ&ABzS_}Z_fEFCd3PO0vL{+7h@*zBjiM-elY$8h?2vNKcqcf`wiS{bGSwfKJ`Usy5OVCz&odx<YtG=unYQhT;_3rSIy8_Ty)5St?(wy%y-}hXNiVK)GZw~DPsG^fMAj>%>JRP?^9|297)P=#z${?v}2=x^T3M<bOnB$&OH7f3MpxTRB9vUKneC~j}7w=G0?xVrvK03vO{{1@(Wn8_16)00A`l?UEU}+pIqe?b^Bd^?EB@NlE72G<)B6R0?cO$(cGN&X}NbaD#PYC`e0C%gJ+R&i#80!s0gX+AO<l(M~hf;lKA6*uZ0RdYICd#r<StMcBDUS#Eats-gAf0S#$^EEGvt~ZDW|3P;+IRsFzBT2KQl8qFuQyyJbRlLAwi4jB7NZmS)^sK4V#w_pwtpXxD1k>JL6|MzhgIKrD)vYG{gre_VG36D~WvhJ5h-F?1-Q+rtCq5?gEf${rQ3GX_EgLNY*WH>rtnNw_crTrm-gn+4bXz2gMxXk&CbD-i0#OK<u!2RjbRC=D>aFNxdDF!gwU`P5V7pI(nvh(e_Z)K0nZly*H%inkVE>NS_#T>fayMcF~@H9A+K?9C}r$iwl!xQ5J=e18nJ&!H{E6|+H?Juw%$jI1hCziO8DjAqaZXUIh3#e`pLpws%{i42Z%A~9vu>HM@HBf5A@S=f8n+mDjL={#jb7(5N4^ZO9x#5^nizubo$b7yFnnOCF7Y>oSI*qWi~f*Q>T!LEhbCtwKfI#}1o9?RyMr>~IJ>qXRsUeE4g!@dK;OzWa(vFRQ|A}%#F`8TQAxx)ISd?G>XTmQ3u-y`NTU!DaCoV$T(IMViuh}z>5q)az?PTnS%X<oEj4(4QZ)QLn$ali(Jbg&VPx3@t`u!Fd&u`_+><WyUY!Ober;;v_@vFk9~(M|wwTIRMLG4y~?qIl2Y#3yShI8HY2c43esFsUFb$Qr+%2{Nc(K?a#2fnZVSs>$rsnxG7DP;9X$@RI;QJ+6*VG`c1cVynmwULZs%xy-Fmx%z;w-1svT_V=?yi`oR@X;m4hPt_uGEMJHwa(If*;GY@M2mzPCD39$_3GVm@Ie7#kUQ9eLJ0gF5+GY$6%9V&&FVT|tz>Iq$-K<0RzJWLeA6-X1AwNni7XNfNl~YTdtppGtzenQHz4YM@P?==t!3KvmR`$q?mAw$8Q#Akl5H9XVDD)~FF{{-;Z%&*nr5aXf@oq6TMk<lQRHR~&YjSyLSLddm-Df?oxrh?Rdy^|KLZ7jVSFKE1iD4%v^Nr<i%h>>^jj3t3z}8dJ@a=`mB%2$ilL&9-n$#p1LyXz{W`ysOQq+)xqSF491&!X4gpzxRpo$WI$-lYD@=8C!)!wi9I1Chx3i#W6-HTP~^K|5pNCAOUzq1h42ogPpBuU^wHy{g{&dHhvOHa39QW!c`*3aiqm4W9y-#$Iez(kD+((G^W*6$n?c;>tDKI7o|eJr%Ymb-2db|&uOuHSK;1)_g-NmO<!vKdiyfs@F(5v3l<?$k@Pyp*zjAVLCUH8Zx_5W`!)*vfG=dN)OaU_&MDl@+&Z8R#kT9a5>HS^r=g*Ui?AA-s47t~`ZM_NGPS2#+xgG>56Fp^4~KiMGX#sWotk!ZT0=xZM`%KXHRn`+;c<fqjz!X(bFgEFG*nq*A6ke4`dsxIYBpaP9|{CO$#{wgZ1qw;FsS03FgW1RY3W&>=jOr)FTrpFVA?^iiY6u?i~a05}_iwQ8;BkW;mw10)y`M5_o-@Lh~gGZYEw)x^}>{bpYg#9+F0CBZqx2@j#1bQE5$x@&oP?JkI{)BTHQwJkN`1k0zJ$M<|`iZHT2;NIqQRBtl9&Kd3Q?IoK8L$<6}kzv(%7(p_nAs_nxUf$|4ARpzBIK5Yi;WI6+iq^;X5z>L!WuCY2nx4eFU#gyG)ja8bZI)lFBq3Mj+Y;YH<H{oHKVVhBuO^Eif@L8Rn@#nXrxiy@c@emmI2JGBb3zj<t4O;_#e)!zZBOmS;pdI_QJ>vSm&nHTen>OlBwIOCMV*^!5KyK%z+>9}cFWIX7+$<87EhCuP(BrNem$<W7>jHSb2fA!JWlyO1N-S!i9heU-QU^w6e2rlB!SkspZL<Rjn_!$c`f0JUv&HNB>vnE{9`mJ=IA2mouG@Q&&u&Ih-iv9%pe&wpSF-M;;sV3**0F6ol}Dq?ulDofHzv85a!@7e+}~+k%@YH3K|2h_dbGiF=5_FF%o$D)o&13YQS9F#6i{e?(cnwEw)n`K5zQ11pB+rrqEaC)LL}YQ3CiGdXDv&MPIf?iy$uir(7`N$y|I+xfLChp{q=9vEGIVk!^`h0^?wB^fv{V%I`JHCB@TO?w@vIaSP(+tCqM#cEgc0d6gV;Rp<5*nd##n1J?_bzZw>)P4jZesSj2$NrZWmeSXC3<Bnc{!crmolu;y-fbifrP)&I2LO?8xXD;S95nVQO-t-m@Ko<11_upVnU;N=+9S)8uHY}S1JZk!<^9>V~Did7F$+4Oz!Zs#rA_h*b;opE+Opf5D$JEQP{(eP4>#*?KDB}71G6ErRGHp09`HM-PcRgR{-+yiJkBl9Zzx`tkJ9vrjxE8bmr%=5Bn(@sn9>w>6!hsbIh1HJ?ZDX9xa7<LvU2;M)#+(|7Bz)1*Vu;}bM+<mmBH(r#%*fpiJO~iPJPg^z+7j-!lmv%#LFbtU8Y__4*ws+)$mpjBe?_mAIp;SJw>E^~7klZ@$LhxtjHZL8hXpyie<V8C#~OYQcHQ{2rgNaBlQmc4IfoT#>6oIw3$Q~74XxOqU=o-daA0i2^`RAsk+{X+aby<AwNvyyH_oSn!4EEn^ulBV{%^A8-301Ml1DO?kKpej_GF46ToIN<ela>!6V9`|deHUC<R8oQKSF<}al{_<sZ((;wO`@eT=2;)hb$zzO6ZSwSQc3<;XrH(&a2b*0%LE}GEeoSC14i3-~umfHp4#{`j#~Lym2uC`BJFlUsOQ%v}uA1GKps&69gloNAc0Ow1j=ckHT3MgQ>K{n}Dt2InrNR@ZGI|b9LrC+W>Vb2CAqw9`J**<fn0^U<mh^Ud?)UjbG(=JZX1Tr@FnznxhU25hsZ!4(h+SCpUti#Kt)gc)_uC+KN85;<J#ix+5~GF#xP^59L$cn=NM~K6-|dmJ@UR8>6fwSo|9Q$KD9E%%|2?hLuu)Xn>4+GeHCLw&TK)e0W5V?7~_<FH`1V-G%dx@>Z{qX&oOoWa%Qonu|9O(<@KiX$?|-d=(0Pt#UNh$HASgh#xx$L1uT6m=jvV-rMQPn_z|kkpkh^Jj7xfo5Mylp?j*bA-F{Np@;m2S(vf-4IT6YmyNJ|B4Xg87rS-;DVK!VxJ=r00V}d&(1es)T7VSCpt+xRqkE-lFVM(eLQsc??E^=1L=I3Ki89gL1d`%BMMqx-KxDeAqH=`0r&TL4{Gpst$zcGI2a@RuIc9T{HGx4{Lt*lWR)yJg?L}(S<Y$&QLjLj_l5V9n?C$GPsl6Rb;WIv$?VK6-l)CWNi8z2=$@wAx<@dKGl^w&NgUka60{;eN@EYQd2Sv0W&A4Czjm5+Zj=;|IpMda?Cl*Ye#zH_jFJ*d7+?E0WbqZJUeRpgwvi|M^i2LzZs#CfhfiSVaaALIH$EiW{*@RLBZlqP=mp~$6oXcRZusxL!5al45t?nf$Db8S5E140uKo7dQ{}+S+vi_na9#T^9yp~^yHeLEI69nun8%Ph#FwJ+aQ?K~VB8k{$jeH!Eh0m=dvIR!GzzR+U{l;u=u$PfPp!=Go_H*pMLq74-S$WmTwL+{IrO=p#P#`>kzlgIoM*JyVMfK!kUc}v8X*4`mrWz6lU0J9f+!A@??lKCtgp0%G4cp6-UT-}W9}|q?gK@6L^+Ok%o}gK6x1T3iU^B|WnG))MwE672UZ^KZU<Umzjq;~+wG*DExHSJ~LVBmQcn^w3xy{j7`pyI5Sah}0zK7iGTQJC0QN07!DMJ?W_?tuVzC-EY_(X@pWohN`=jKSbVKug|Q^H2!+&d>`VQfJ%ZB}foZM?z%sE86dMF0<cKFPwoq2ra%Pz~csOhf+};>2~H0Fy_omgNc76faZ(4(9Bs*$#&H$a|~vk{p|wt<*%?AR|AJo16B$M@Gk~yEhiC_B2j!#nxES9dsGK3nqm)Nix~ahx-}mAHpH9gIMJydXR$d<@xm*x(ESFHe_P8pLTVgw81{vvkladBc7&vT(AogrLwogSCnt4@)riO$H5EESbuA``n9cNJK=#P5+caR6si})$0^!jVL6G>1Bz^(&NYtot*t`=TcW$&Bjr*%sX@@od2<9)nkawRov7OD<5e4uOe(VKk$SeBLvUmk-{~6bUaDgWa2yxs?qUWBvNMn(A*dc?Z}yOvjmnnj(tW#ScS)lf8VRm95ZY2!%r%bQ6nKV^eE=>xJO)u|njJsv2;7(JYtPKy9yyHyu8U<5l%7DaLH!8-T3M@Cgd<97-#|Mz@32~QsQ(HPnTi7Vz3T2ySGP;?lu>&WAXI!BC?+TdkvF`puQHe%v1*Mok(~0BYcM~Hu%s+~`Mzdf7Iskt4siROLGSE+3n?dIG~&i$O*lw<75(aamsE%LGfMc!rW_)-N(hDwF5Kyv9`j(v?2ONETCB{Hj7(Ih6hrgcL%C=wka>G9K?Y|*Jl6TwA()SnmY}rC^u<NhzCHB|jfje2R+6_R!=i6&5O|X<73e-Ck2~#d;y_1XrEc<C8cQauGI4y=VOtNbzDJTMMw`^Kb?E}O52V2q4~jksR1;MAueQJB<uZiz1-1SmW*^Qqei=&%Y7B6>%&*4h=ywjZ|JSL>Q|hJCJN=ls0>Q8|C7zB!m}Cxm4=d<V(#8zwt+xVEifU}y<4MtVB2b87VR1kDS_>;>w2)8YznD-}%es#2^Q_t-mhiNLjOSzmfw*3m;=!`y0Y(Rwpr&@ie#YYtRd<Ye9X9BrTkbSGT%h0#1<)y1od{9KD>g>#A8X~v`iz#}Tjx1-;xV`J5TnW)j5SAt_zK_uFy5)uT3gyCKYx=Fgyz93)2WXhq-H4OEBdlNoM>n%j?hhl7AK9U&?rWCQb7!0?)bvQdLTYHnsxkFpamVfl%#fy-t`b{d4g+enJ1VvIb3Z^YMWX*(4l^_V75>mQrPl=|KjAgU)Yg_>EUF9&RJate4~mAp-3_pL<&f%n3B(F!Z9!y2nOi0=D^|g98Vj1qJ0X8_HOYD8zJ(0l;^JC2ZT`!QyPh^eL7QL59Sx7q6#fvn1Yf_S(UTm6Y}vN)`dwUhMV2SNY@9pzE<3~wE0~_nrb<)4IdrmW>N}AwgWp**9Q`%n6dsVZ5EpnV`C^~drN_xZa@#SwX`2ks?lz*55=nfb_726NwCV(-Dp%JLxKw!z_!*|y!Na72BfNfM!X7N+YwqJ#KzQBz*VB@N#<Hwa9l%L1V&~r8GwJ46uT;AB{TKw1g#^KppMaBQ3Q*M-UOFcg#`nwzC6(UyL3sgcy-{p=(J{OlANiNf>dCeQ<k+bOylD2w;t98A5I4b$Dzu=M`L?QN|&JziaQ5PxNV`cz*=Q^r^k!=Xo;w4fG&;dEVWFe99KIF1en^o3aFWXV#)w+K-v^rWH**^ETX1%mV>jj73t!ccT5FP@GWl)96ID-ds|c|!WZo==7%KGss&dHc>%QC!U~Tl9Q+s=iTM%p)EA!K6N6F@8s7u1ckAM>Fan6yU*Rp)9z2xNToXK4VJq}K)D~@FsLWcgVNNo1KDf#Gp}DHpXp!eam=nP|UD`_j1rzsL#Kf-kQlZyUlBEUAwFPDNt`$}ANP@b)U7OYKr!UPbW=q#Pe*>?jHc>6Gj2}@N4HK@PPwT;Vmui;hs{>If2+NLd82?qk?C1Zwk%a;e=3-`sq$aL*9(1N-VWjjLhY+g#`05ZnTY!mt?;6Y`le`TCBN5199VR2yutlTcbZh;_{G~1u8K^V_qqr~0hW0KF_>vpIqo+9mu2jli?>Qb4GT^|wo^fLAA~Kz}2RcHuLIGH*R$C~&sf<-y2sDy$`WPA^@LR`W^pDJYX4l-@yg|1G)h{eSPnQ7{5mMJ@D`onfjP;~L0<8#&rLbl;SfK8;zPQLN-Lq86M%+zJ()7#Ek(%a%1w;kXx?1(!5!Q@A-h@%99l&x)n20#+@V)7#L#-lY{IH(Odr<{KCLbRDtsbv$3Q;eb)F%7wj@*)r2MpEf;`0t?ye-TuTO<f2gbigL!;h{r{9xL5q-mq@6piO5@2(#WFgIS{w36?0Q``SV)xrYUOl|xvYqL0d<?z~pSqy=^s&jkaM!n~5b@x~Hn|R|>G#7(?%BqCDXAmjJXuoBWKQV<5j!bNEVta<@IXu+%r3EuV*LA2|QygVe1bOHs=Sy8qsO;=Ehq?WnkZKpb%TOLn@9XRd=&RTKN*$TB#7fJ^YJNM^I9*7^F|0c7iK@2qwqOcw>(}~8WK%qB;sUUeVv!`4P1O{|CzR4-<z+H%_62>OTGsNo?EjOOn(I>u%x*0%3!EJbt|LT4EGwB$k#liDOyAm(jnr>F>2fb*%dMk4d6WYfixO?EtBPPdOj7I<BifJrM87%%@KBr=RkVU)WYtXHjt#^tfjs|Ki<NN6j{z7;z4UOABw?>GBotj|>4{$g|9D<VA+rmUiPiSo%Hlp9L)ZwG;<`^B&NLEAC}XvJbp~*uYLvcl7{nrbq@ji0kR{ST0xm`rm?|Io0!lBe=EzP*E@6l*U4>v5`>4!RD?1X+<ouvrRG&GKtd3d1FImW7$^h2eYg<#NW-!-)H(e$@vXGgwX*|i=LpKqexZiM-C*p|~ybIY<vF>5yA-1Z8freDVAEaV@vz-=51QZwYrAbCLUOrQZA1^&p(5P0XcHe9P8sPJI%X%w{DkE~gLeC1JrOE!GU<UgkPS-VAsFwiaGWn+IL0zS{5M-h^G6_IAK5<j3y6=^$_w-z%C%~j)!-`ptOgHyH-+JjxRf$8|QaxUuJYh6=TBx5wLu(KeZ*Y4=1lB_0vqC4+JyHX(Avj#~;JI^#Z*UkQ_<8{N0sOLj&=S(F)=KwX6ihT31lWvM)fMGG%sj59>uuC${EKACde5WyRMQFkING@03deJe&!!{F>HIwRBotKX#8o7CsL6S^tg;)kCje>MeAj>&$eX0CYiRAEg$tZifvGynUmqk*QP>Q-|9_U<qv959@oh9P=VKiaLCK1AFw{X3vjRrY4smiH9O2j();UZiwBzgMFchoryS+EVboxyZ4kq}7-HS~b`gaor4w8hI@j!>!ETVVRMKzI?G5{Sz$p<%Hp=#G7A%9pbF?6Bd(R3v+pG8R~Qmn|?a&dG^%;>!aerEs)O%+UTx8wlBzNwcftcnO3VRX}!VoJW|zKMvE-8q3@v57krd1L%4kpFQh!iBF4^gxAqpLO^Ne4DTktwD4^hFu0Ch-^Kxx%ej2NIlpJWJuEI{M!(lA4Fmz3^J}PN{uQvV9`d89zDLk#cPt_vMhwQQ+U{VYgUl6OdR1JZHCS=b(-odlWjwmX6#u;Sa9dkRH5gJeDusxoL!&o`5yk?`Ok94aVHW_t!LT{JoD5l0v;|0E_wQ2s-?^;=Oa0ru>Wkt^@%Vs;+K#J0Hi7^5o(s3gld;qb-&0sAbhgEvSSSWr2QM;mkc8Fv%PX^#e$M=?yJ~&`ELO(rHE1mJWp_suJXc$L&aG&vh6!LwaW*#?b&fd`M?K=HqNyP@o)RKi#0KI>mFe8X;JIJD`L0meG%HrD_9pqis=LLNTmpNKrfncde7m|bPRK|fMS1o9A|kCBcqrbx<y!BFr)fp8U)hIl+qZ%#3&1)OUV*2AQ(PXcv=rzXYi7sN^1{KL~XRH$IbKc5WBX$Ga}YVQ<fx7jrj$(beNHvo(~sg@GOQ6^w^@UOgd`hlP?2D^~NJdwc|j;SziUo|CfQD{eqwcB?@x~AA;prXg1~2esw$p^=Tv6NpOIb?SURtfa!Dd55Hh;Mjy&*dcz9<XszUK7F<`MZ7}y=&oQsN{@syGnK{iYoqxkwO_f9iisdoau~Rd<p~34<Gv>-Dhv>;P80~}ufuUw`S<Fa^UMp%Jbt5GbcUGyyI%Cy<ywVqN@)hpW20tcI+iS^~aTw5T)85#D#nMne#Z!sjzw@}!E(TSVpp#=m^Ln`1=vJHVqy?|tah=M)bXAOX-el^w2lxkSRsvzh<H8sF^Z;tdagQJ2<VPX3TeLrak#~Fg{de-HI;$93FZh9PPsb3cz)1z%bcXgHZMpIOs{<E=wGJz@`AC$X>bN2)#CJrOu)Q+mpdC)7G%*sBha^cmpQnDx3LH0c>3%LaR$BxeE<*ExEY|v-t1dyMgODF0?2zfdrknHik&IajK??)FHu(7~7NP%-iTK0;h64d>qoXEgxSxxdf3`zVG#6f)A$&0UA7~#R6FxZC1EQ}}2Y^s&9{Qz|W}Y}p*VE5M2Ox-TvZ4kot+wMq0JYVF3G~Co@V@{J&I)k!ht4oUw2p9YbT^Uz{*JeGAK?Y?rd)w!X+{!?$>3`n=)v0y8#^P&N&Du<CLsc&lbO+WwrFFj^at);%C)f>(kVAp0O$H&wPIGH5gWbON<61u2*!{U)YO$d`NCMbRQeXtbMp9=I!HYtM$4cL$_%LXA>(@ORSQ;FnWz(9t%$?*t1MvY-It3e>ao6JrqERgs4X$nBaX{@2lT@uLQ6yM7jEgxhw^uju~!}F@FbmSMrz8*a7Hq=!>e8Q<`y!i<A_G_fn4#*#R8Wqgld!xL(h5+@K>wBQugexE&R_wm~x+%KlttTC|Zo1dMgb2;BdA;()#B^z#tUv3{iTdwVxZs#S7no1*DE=?tyRwHgeuu$1Bb1b(&r<apO1#Pl6=JF;>drKu(@zL?8bfgT!9x*V6MDc+un*e<meW%OQds+m+Ki%6b|T5M4np+P7e&YZDa<?~3^u#U3?lr#>T--MM%>Ov_jbAvjh~`uZ1~2sVCngeZ~tC&1+K`^Vl7PFE>61(}V)*<oYVUC7js;p$DWWib>}Q^M3388ZIo>v(j!S~-HI7O&3Z((8yReK&vfm#EG0iT#!dZ^$adI0#TqIA)AM{caKVcz$fmQVQFMN)VoFMVJ!#L9rkb!etPeWRQkA4Oh0A&kw8~%!NiA|L$zM!7dfA{qhcP;OiX8p8{Fxv5))y4dmx^W?;}77(I@jE`ydb#dZKVw0cduZV=n;w2P-<04`moU=}S~+aoo`2H_Z=5eHRw?$4Uvkk#pazbQ<iyf7M$D)`wB<lQH1dnONpqt-ZP+K$}N7<LQ=E@y!FCBO=c^+hMRK|qDyGwrDU8g3QP=`ioCPehMySmOP;6V@Wsrr*)?hIgi=`5bzZcYkvMZR~ItzO8dGhF@@oHD6X8#}%8340){}k5x>w07k<a?Z0>A3?_s;@*MLA^>Tal=6NVM<GC}e8a~s7;WLu3N$bfi7fa4A`U1p<*O~sa#03M_7*4`brfi_Q2q>JtR7VFb^*Zq_3qCKiW!|#o2j*ZjOS$STfZ9}J7OF)wV?Owvy%P{#Yh7S55G3Y8KQj-li)JBZ<~6_E{2opcx|@%F=;PsNU}V@B_=`~^7D)v@#M`uv8~6t6cyFGst0?Lzn7+F=L=Dj+1Mp8`u}BoP@hy<@A*It=hgcBw$2K--)5@LSEnpeNMky`4TH=WLBt8)3PhnopbF+6+Gd~JOsFZs{D4Gz106Im!C-2MywdN~@RO-QlOEdOu(c{pis3^d0KsXn&0TN9AQWakVo+W#46GVr!r@+uw)fpF;g{(SzB^(h;F86TkQkaUVdVX6%`RGOhhUr244G8wlx+c-U=IgyjGQ2kZ2#8pi8Do5TOYd2+K)kzlY#K2ai?Ypl*l`2}o^tu`%hSs{*W2m`TzQ_k<I?aHRJLA)@;;ina7k1}?HRpZfv02)<W`)pfdiEFJ#eB?@wXodbrc7nAPr@axjmqyM=O+i!yghrJ{>lp3eZZ2b=a#dRn4v4#FNX~fK)WOsQ!N)o3v18!QBdKw=X<hQu@J@%yAwKMa1m+CyG`%Pol?wIakyUcpj}OoU03Yi|#bT%Pv^li9jXq)Hl(LwF%ELoA(PbkMT&0xbyYe4Y7*!q6)u>ermp(Dlxq}2XUWBh$N+{u}N|DRtlwa{T#WVE{yFvk%5azfDTm@342a2nyOdmoKCUEL@OQIDyo_IB&4!rIBt~g`3|ZNT!80r58kI|OsNOgV&6#qjR`6ufhdP4bT|SnpiCB{UJDt%p5{<1A&+%~?*mO*ym(zsrobF(O_)KJ5wj3r69e^%0f6=nfPof`#yD<Y$J*q>er0~~>vdA=Pz@&e*Z#vioU5kX+B_pHc;Kw(D|-?m|6OmQL#56FsHNZ<LK1^sI!oD3ttXWQp!_gR3>GlNS6}Fk5wge|d<Y?ihVP;x8#+Hl-KQ(>vjvpe&hn?GFUQcyct~iP%<uML`gyK|m_iQ&C2jE{oSx$)fvWy0GBh|S2hLybTwpdiQEa@cbYfvS?Z(H2n{17<_Nu5!eke*W&XeREE)Lc#f6dUzQsNP=ePv<(F4Z~#P2NcvrIYu6eI6TFBF-fT^TNs`TF9JbmD}sU@woW+NQ{LW!rH{rg5G@x9Vy*Y$hbxwmgsz0)mc1sp7vmwQDk9NeJ6qH0x?zwS*RvsJ5bVnb@;RIXJBjgct~alA=3+0$oH+j>F08Zj7_(^lZbnUe_m{c-c&nnjQ!KNAcAfciIK(KvKoi~<4I+kLuHccarb&G*#$_Lr*T7<L0@B(lcFRxZbV>pZzD<pr(i=oSR;FachZdkPQ6ZXa#}Q+QbB5N{owB8?%x8(ttM7bXGB<rHCQaa7sPi2DR?S!*)e7C^{VgUf4>OjpOVuA$U;Y@h?-zPiZ$;tp*bQb>mO@l(XZA_+SoLt5@?Z7N6msjnjV9R$}#TY!I@34EB3PxF39hYTX+>NN>W^J-$6ts0csl{cG0@d+!d6IHN#688yRJL10;U3PLeKg{W60ytELz$&XZXoH#@<Hwb$_}m^+smgY@6zW7l>_O*14;>y7r_47k<cbB2CeiTY)z&cS+9JJr4b5-Qg~irX}`Fqh8V<y6z2^pDlvLX%`Fa8;ukh{6kz$byX@T868o^u#;}CRDX@6i@K*Jz<y0AfW<lqi7xB`yIoG$OckR)f#dIvaVI0Gx&WxD`*DFW2_s89nBv@6O_|=o!}uSu?gK)xw;9N3D1E#dac&fE`;~pyA8FezJYCU$K<?XC0vCJ8CeM@k>vsUa{L*dlDx-M-m<`Ug1n4i`?njtn(j2n*q%!otR^+G?Mn-mK*-|AXZf!nS$KrVo~qd^T}Z{ixI#Ox=7UF&v8w14^o_cRi)r&&MS|ex;CwSqJqh5b-mqA_bPc~`cx*WE#DGHFr$gztH{{%Q1$2QaKTVyq-nOD76J<bqcTG>oe<|u>;SyqR<GQO9=<-6hOYW`nXcwRmF+ONly#x*2g?hjR+PLU?O@My-f#&30_&PG3-^SG%^`3J<=}>$-o1WH@GFV{PMi*>D_zy%RjxG=jM;F`@^yxxJ65S{BI1Lo%gF+IUUfvpi?D`?u(Z%Xtu8fiheQZ50#~ec|g61&N#Ui*inQeZYV7jz8UZ!x;9YL^j{U*CwR8gM!jxh27Wgo|WO5yPnWBLR?gmrLu<l}Ce6te9uRA%F@L@Q&e13H-uqd>wUJqeFwJeXQ!okhW|U{@xv>{S>p*w+U=`>AZy+18*Op{RaRGsUs$7~NZxNv<q;S|FyZhMKZpsz>m#9@EbP<I`ldX<H`#3^`$&7BX`q%|@?V6G5qn!702BUy+&+l+O>mf^N6PUy|hadA1n$M#c#g+);rF-=7YkR`f1RPThibXA_r{ny40~(3i+zD$x{;<@nKq<mWSntGE||Z!PW)sU7QgWyKNrqMruIV@wWY7Qswbt_>N&$UGJb|HVnaP9ZBtz$Nmez-JRW{4jP_u!8&%O;4HYt>ibdL>MM*IV(@=U>k<G$oC;k;Pp<c#0_LYkJbmS^H8%p51I6AVYEnsyq}Q6>eZr@oI_r&N!tNn3+~d(hq3tx5lAh&T`pL^wh&BXut5uW2gV4`41<K>*&auB?*k~$08ni<U4S9I4_0=40_%VrK~`ODvhB5lPa|0W4gC>(oyF|@RTC;!e5&G+&fltvu7|bc6&ak$&@fGmL5@<7&kG2SxH1Rn(%yawo9f##fBYFko`Eg`!YhW1=}ANP(dYNutkR}3cnulV->XwZ`FOn_E8iGv-|VtoT)`v3CcVTC<aZYnJIK->Nast9nj*rcNY;XL9|N{WE$1H;AU2F_r+d~+bq_MVk@M<T=Pi<cSF|Tr=LW(8YpDzbetIl=<M>OrriKj1>@xvx(d33M{T>RhNfkat1U9AvW&rf+A(2d}_;ZjpQhL8Q&le+PWPFjE<uxGF%bt7U8pPkdgO@Ddk?XW(xK97?Mw-dCA=Ngd$2=kH{IWm<nOd|&llk#o+AF8!IQ$tVMP~E8C(BkRInwHpZC|2DwYWp7`q2dMpiW=B3z067_%G?WYb?I==B8nZ&g$mUFp-7FTI-}ZjHQ9$?3oyO1|2@^4|su@&_K_1LJqCwDEzNHtlt0d|GW7rqdGaPVBBH;MVc`7AXI!QeZ%4#rst9mi`>(PNy<w`e)52yD}4qA8X?bU^OSkyAe^4!)O>h0@6E0oE-1wjW@css_#q8wkq{XaxV7#eHc)U;g;G?7uUPko7pHePF0|OdbADAS7RAg&G)qr0%AOEYhyxAHNPxy1gJs>+;$bqDWpDj}3qq<+Q3o?V`#TW;Lq<H0mo~+Tb+3%r>KK4XkG^8=g`i$nN?m)h90V&+9167)rzyZrLr@^Wf8d)7JM)vb+8MLCWMHr*X&`GDJ%%hrok%^3`WTeQuYe5t)UVy;POPkSLhL<afay-eSWKz~BAD$hv#$3|2W}_ezJRlv5VypY4IXJFRXnM>&G`4)XQ3HQSHy$Rh7NXk;${zr_vRGK#*i{NX9_?A$|RLaW7DNd$fA)-fpD*=_vNYq+QuxEI4PcQBdrwcWgFOILX<s%`Fp#>{m24XEi)xOv{L8n-yagoD&WU;*w`6zv*C{;dV>flXn-j7+n*fMRn;6s7DliWKi9@k0nQEE{N#^~Za_evOR|cw>WX{S=Op$`4hKpW^kkQ3xfb4NGvyV=5tOR@putRnNeH@W4M=z142XRZQRWi3pInHp&ipQ5s`toO3hIt$?`Mbfh06Jy-$ut9%g^!EYrzBs(@mzgQK|C(wig(;TMzubew!Yg7l0x3u@KKcBqNnHd9c@}55S`(3%9!y`VwS})x`D`&j*qyEI-Txl*jCMCaq~K8nQ~aCjsY#a+IED*Q?DP1%j4{o<f71YK@$5DQ0$Xb(ZJv(m&X3pF32Ni9ci1U=r#{HsFWOc`mV`(C#X2#RcA;uBP=u_yxGuj<C&)kB;<bnBMs0*2W7r>~gOG;iURf+>Ncz8sszpDy_GGm@=FQ@mlUa7cZbIDe?eh21R1aDqg$D9_rVU7dl{7&@uD((A2^b=PM(njf)l`@yn-(t)4{^Cz%8hrsr5clQZh8tQsKMHe<9DJos^I-8!tgT}KrC;}HbA>H#!f2MOE^h5v64{E#z|_u8b#mb4faB5-afy0udC8^B=ul?<`((6(QF6k5SwV+-P#d<o@N=uF!vX}}J>2q@*eoC}96_h8%!IVeH$HJPH$N>Fs=5btET^_sC$fF;0_R<_WE7prkH>2-cuWh(CKS)ZvNWx_blo~w4QIxG~@+|~6{bOfs<!(Mt}yo@Snm90=n4MOz#CD`J{YOHJzXG5=Sj3DVb4z4PBGu9I_M|0C+v4|<?z9l_py@hg^63I9)fRPC@enxb*&0;}y_T%Kw2o`B@8|8&lEZ?+;ZVP&mOK|RlaQBiaBi1j9ej(|Vu`1EJQ*m?tBy0+ovMXctp$58<$R72ev=)IY`4&P!!sJv}kl;W+8HB=J9dHK^;?KedNqt&w8JA9h=n^$l`Vy1CcC!80yRck#pN)J(QsL47fa-`0O;wMz5Tau_bixIcN@<BdY!$zr<1D^~SK4>ns{e@F1Dy3>kpeGtSd;!9#<KxtQw}l~6Zu#UpV}2Opo%Pwm~pC|Wm(WoTxcrr{k&}=uG=sTMSzY%K+8-(;*Q_C+$pQ@BVsrsSS+E?0drupoyDO|I%eXyXfzEyRTgH$q@PI}eR6$jAZrZ+TpK_*Af@4%<~4bpAx*j9_z4}3zXcw>+4hfdj?ni5G9ys~EU2y{SdLE@z{IF&r^a{ial3H)d46Al5)xA`Y;4fpJD%sL{<QPZM%y(|00d`R!XyoREn0YoBHFpVmX5o-e(nkuw9eT0KQ0sjFS&2(AXt)Km;Q&XoNBcM)B!<5`hE{i=}R8bf*vZXX}u>**=~|gA}f4FB3Xqf`UuiJr>!?<xohq3<vKjwnI^m3z1#$HYP4LVZOzP`8Ngd>3=~u1rD~;TdS4Bri)#UEz(X}OakIHBJvn?;BC#2dglTImXD__JY^MUyqb89~<~n|+poKqP=eaCG-%CsEbU@w#fMe2Bof14A+kfx18kWPfFC-sW36DhNYHgX<QC7iUxx!q(fiz&Ng2p~PAj1q>diN?wRIZyQ5i}0ep;?mC!-b%7G^>3m`w>7T;F=XKzT-8Z0IORPC_1Lv0)<2ot-5#6V<Twm5y7DclTUa~A^Azw2iFgorR^{^PNo71dC_B*HtO}XM<Pc$6#(pw@7rK!xR{++#P4RRp*Y~wHOziB$l^5>Y(Lkp5S01_A@~A|UEg!f`1&3l8N`s+r&sEPI-M{Lmr12wT_L-@z65VH{)XPWZ@Gx(141&CcCV{e6Aih3d-SY=1_k>B!AmMA^U+nHiQO_iH~F*lq~Zk-X+zk8hZ*7t@E2g)nZCbh_xZ_AuHYCr6Pe(uF3@!fLDbnm#+@CSD7hsbTAKa25mHv1s(iY5h1WIPq99s7Rozb^-+|?_JG=b38Kr?P9)<SJCk~hJ4BzW%qmci2SifITEp~1Ylfb|TxvPuwC4>BD1T!3O4M9(&Pqh+MC+&6Hu&}<z)F+tO=1u<m*{fiK@jITIyH9~>9@VrFEPspIRTsezKK5zZZfhqM3m+fhdQS^bVzkTd56RgpKQQI-cmY=sWl{pd<<=jk@OEv}q?P#mBbp(5=T%)JRG<oYz%x3402UVHnmdVWn7gf!mT~kZ@4xJ>!PKKqzskJzGf>Ty-npd$BuO<L16Q0u^KM!G^FImHYecf`Xdte8W{?GhdY@t_87^<-%Td4f6ht2X3o)LWeT4&8y{kLM$B&?H0w8)}=p4tDlV8WI*Ls-eO{hpeP?Ls$X*%C|l@@y?s#&ZQQ1&2sX4UN~DD0!<3uQ(WOQpD5g;0wCGiQ9p7(pHi0OX#kQd7PF6agY~9S_0~te#bm0|x;%peHk@Bx`E1YgjJ;dQ5;3Y&VQR4<)|#H&2o;Vs(y&HL21FoK<2ZkH@OVftG!*<@AO-q|v1GaguYhNsL%cKEDf!#wbF%L#AK*tL3t=3c%zr-l35sFfhg%{{Bm(gwK61>CpA>#vBs9O!kIZ0kLClX{2_gkp^_dMez@LQ9=_^(AziYwP8cC22th<L2mr=M{eB@Gb3H84wcP_xi}xGWjK@)fL<_6dEu6frOK!Jr5uo3wrMJ9av(W?e}z{BKstklP<q@Bb%p?JOMd0-gl&$@a!wfIK)n_YE(tfe>Nv!S!(>ENj?@JtkA|Y(38~pSdMGav!ve|2X)0&56n)>32@Kk(KSyo!+njd#WYQSoI}KVqz8WGjI5y(fD2qj4lyv#frpa=6Psyv1iyEu+SdJFLqX52?OR8jW;1fp~$nmBmcsDv0c?h#Ei$*+43~(@IpMpFyt&N^mnI;=Wf;Rl@ra+E}A=5C$mpa+_OTX?_W<9ho)VUXXf!yXm?)>41`5a4h;_8wae7c6Ub;1}J*5G}>ai2jMHQqmRSiMF^W-~%F@GOx=>cgXg+Z7N=rhmlL#Xx+h>ajxi98Gd7XQ%O)=ELeI)}-WJRQMUjcws+Jh=e0yctNZBZ<5!r;Fz$X_-{86s5;RI(Zyi?e$E=aC!;=Mcj|MaL(4r<%a#o+d1-cVOGz}U&NIsL4i3f4OX;&9BY{3kj1d#kmGRwHb1IZI(*Bg&V_jvn^AgcUdg2-V1~=B#R7V|CIIEyrH9ZG?;s62HM9{M~v5ok@#^Ai0b=I(PzP7?2Z)Q=~sb-_8mSu5EHMkp9%SMhRRmH(htp3~DGV_DHxIOP2@8CG0fUIvhI5KsCD9mVVuwbK|@XZiA7Td@8s3AD>CL(jdW}7#un`qYlC5}R~sm(DTrDgjCr;GxMAGP=i^4Z}@Q_wn4+{bCrXp9U^!64w?vzlJ{^@`k(PGgbdDgXfD$mD-eUw?V%EQSC!Zi_7-Svrz%BM~S=77my+;pQ@I1BRW!7Hi>Slf7&AX_=%<DWy_UmCai%Ado;BYXEWpi~u@4Zfir9`m-A{cQeOV<rtrQtiSU4gYWwuzv`yjYU@Jia{npA)&A{``n2JD4|)vQ^?&KS8b7|XgD)RC+!sH-2ic@=@k>6c#<$Y_*<ZFx-F}zS-#&lY@SjTQtc{_<hw)LD$&oY~0uve?JDsr37&AFcu}Mm|GNN4XiYD0cp?u!&>B>@E*QpQzapEl(`jh%<!rCvkDtwQbIrerU(&19kS<3j-E&K1g?&IkAc<IXzx>U38laS>~lS1aNp}WF<5WYD1wL3P;xgY)aIh;{tOYip&`a<SCTl9i6<Eo~X6;FJbp!Mi1h>9K3xEdc_4jOU;7!y>C=Bq_VK^x63Hw3PsnrQHd>S1~+%W03IT1<{)ycEhgWzre7JImo@RLII%C4!VHkw7*Q0Nc*U;hiHgs6wy`$XOPEHJxh?9$8DhUBJakiaSBo*3_DY!OWejh#G4b#Ima|Eqi(T{)dVe2^Gom*xp3v2H)z6ziorGPFhJR*l;E@HCg5?jf_+z??*5o06-GZHkLUttc#D5Qj2D>;2^+pQVmq70TL1mfyAOz!nl|V4h#;{EG~+PvFzkmVu6ej=UmI2E&~NXa<C=^Hs?XftWXE<z-1|xnO%^hU$TGJb?cV=;@FhM6Q;8+wdx8X9QzRWjy?y4v8>~pE}Ka~K_MN3KoArfAeYZ1!jK$?aac~Q4{x?7vZ~x8V-2d))zYztV7i6vxv3X;z4qhXgu$%A)<s1X_?@_3SiQ8f|M3$ki<@z1jDH?efQjjFZoLe!rTUGf#3F?vR#c0Fr@+g5)<KP`>&q5y#C_e(A-nayY5q}g7a+%;G1(W+{J}5^^!!`g#8usL4?Q+rvOh|%>Al()=(Qu=)>?18*BP&&-^Est=CK5HDMvdXm`O2mK~^@+zJT~_m-OUuv@J@G8j@-umezCo5p`7wn&__il(&&S$9PPH6&7DO9&Y-k`VjDFW$70jc=hHc#Dv329-#AfkzT|gcf4@kR4rzD-=ma>Rl%Pw%YYKuZVxcppjVcmE;NzP3?<?n=YxZAxvx+4XP_U|h%kCYez&ms;eQNtWEl+^c7+_Hb#c9q%C{Jd2!!glVtcE^#S<puA!Z^vtSk~UKP)@b(d_I}e$$aApTIpPVp?wu)7$LLY5y?aZ*cQQ6^hYEd^G)S;X*^NCGnI%mn3y`mZ8D5xliKVYLgMvPtm=DqLnl+N$+U(F*V6NUGq|Ap8Sr|L?NSXL5;~UA?aG}@Tf;98o;3QM>@j)MuRUT6_NHajR@q&7U{DC#Lj6V9Gdq~F>Klv{!f`2`JpSZW!wqj1STr&ChQW#ls`fVE`GY8pQzqdA*G;`Epc0X0nqscUDJaT)V$VyeP-d!)v6Pas>l4vPtg5BlGi;+_WjZ>{0*%2wa}2GjA&q_jF=UCv;rI|G36`6AeILis2hPi^s_M8HYUXs0$SE<=mX1xwX*YVa0VWflAG~_vV6CL;gRnB!{_No-e{1s+m>v^gLxH1_eD!LCg5)JiYdhLgmYSIq<AE32d+1D?4Ty+YAwX}bysLvW*1hpt9-^n?t9=z_`u*nS>C<8wM)cgxX6GN-Zd9Ii1iO3+ejCL+C1nz&Vc7>*YY$>p`xN=EIWV&ad_ao#<9gIyg31e*LYiMeY|eYm*N~vRj!edIF*CrW2C5Mu?2HrI%4C9rwSvUI80LvF-O+A_DX<VecTctXoUz16#-G}NSPq;jh&A~=L8Pc*0C7K$L2dbEc<pS+T;9|1}Uggcv`n&G9AsD0{ItuxiFE(@d;?iDH;pNPwZc>0}E~R(g9^9fQZwnP*2@qHadn3CYjq1*IMJwjvAC#uv_QYEw<}C4fm59N}i2cu+?<}c6|#v!c$byg1Id7yB>+we}g&+kJufB_K*<!M`Tog2)A4(+S=yC!ZOQ*0;}-{UD9CT82DPxThZDoqrz&Mo@*vVt62(ZtPH-IN3$lgV3bk}Z({|*fsVs1Y}%F2Z`ytww}wlA5SgoBi5ZX-C5a&g(gmF`ty0`W+rl525bSxMEQ#dy&?3zV;3Axw8?g1|V-LhmL0pwuzHZX{DF8h7C=*K<G7wQI!d$y7n4!F-anQWSm{^j}<eXdZe)MN+&?Vw+OKyFmBKB1iD-_>Xht5P}24&-~N^;}dT?U>s*eROnvhb?17Un=iS2nU&HHg)RnYxjXOjOa#-dY6XD=`rVwU0cEw+?wU1dWHu$&h|R(!@3``$pIJUg{icX*0rwj;rkr&ZEFr&}p<^mnMe8FFH@=o(13XEv$sF>bpjOI9zXnA;msR0_~gnK>-G@AAK9n0QkXNrf&ZFI~YBAL0j=cB~Galj`Mn;r%EMY&O=ZT!>_T1976UKQcDEw8xV(9E}^jHhu(7(&x|%x6uJ!0UOYd&5hY(;$F*j7{J_Q@UcTBl;a@dXGdfBvn0fl-^Jf0FbW8LHv?=VP1H^AX7LvmqOKv1@ks7+-5_SEf2!V>7FqJ&s$g)6&X@PEq-YxLYf}Dj~76alTC&s*VBAI*zuBi7!8X|^MY>a~%CGVo1Ugjo}mbk|K<sDO<&*so<PuevMnj1uXhU=I_x!+?ldVyx@Y@L9?OY<#v0aAX)4l_I78)5L6SUF=5@|O}#t~PG|H7LOZcN33U{LY8VqIpL5GwdzZP3{8ehMD^o<S5&jCEWYHDuc&U#bQO9PU&HNh%=DlA{DCyKM#27IwQ8Qd0dB&iq^m$OY;{%%}46T{M6}P!e$MB0I(gp6){Ox1h6KX!N%Ggh}KC+Ypt+4`3H@YQS~HR{JIfI79R7psA<K!_{o*4$xLIP&Kxc1XN5&@?UP5;l`T1N5%I`7)>tU~ZDu1~7uXJJW_f4#Xkj%sA9|?DLj2?Vp&t3GVt=(>3=RLZF0r)>V|sOwOgs(tRw(QP=^oFuU0`rTAs1vJ_=(Td?u?S8POoYr$zXnBWYsYOya=}z^H6B?2r>s^QVhSFkH&Ly=li#^_0I{gyxlY}L4y(KJQIMXD|Vz!`3ESC5Qzt+Cjt4${-?B=L#fH~GSYijoE@ZA)D?6}0P3P9k>0*iwr{uEN`~T?p@20kLYe|t=H!we*BlfJV2QFNFN(Z&2@lGtXPm%xfJ%nq9+U$<&_2a$QV=b{9*Y$MIQHC9HI^yNL{J1^G8@7PSdyxpLI`}G;UuIS-D0n4Xj<sC(NxA+o{Vn5;nnOyAyf><52+u0^d{TC32$LfX*M{rYjdLAS|N6+-Da(BA;@I;S2;yczV#iFMS3R+ll~R+mSkyv5F{FEF*rlZsg#R&AR($rWXfr|S=Knub7hR^{uXee9DW!JWm$|$ij|XFTipOFH^Yg^&XPKTDE`vm-(v>~LI^F0wm)`uA|5Ir#Yz%53Qv5XS%ytiX>qL~B)J6USGirB@X@?f8*|TwVP4&k;;Yn)riYO6WZ73Z$&1-J1;5D?c9Qv&ryguq#3o<<n8aLGo7kLyqal&26l<4S$OADoTso<mrc3g?@r2%kMMF8IB0!g3g<*fP4si5L|4z(`5g5<tONSUR(ovgETpJT)S-g+SGa9Z5RelG_lr-U;2mKG3pdd5iS!Y11VK_P0ldcpl$qW{+0nF0yozQdjV!SdQEDz<{<e0m6e1cclTvTA@Fp|i;Laln)TGbIW;D@2oGjc#K!R>?5dgA!r5tburO{7rwg;@dhfp~|<n&;{f64Ewd37?S81zRyO+Lk}}uRFzwGX@vUddA?oWQd`8*~|(@ZpUB!)7?73{NJ+NCL<I;=^q0L7g<Y~au;MsI&Ve_`j~tK@lAa0y+nLZX&6$nL;!gfr1cMEev9+I(}`F7zoNV4RzaJg6Owze*b9L)lkM1&RSggyH_7}F>naK9C(q&@6d-OP28J>iA~H1@*z(^1+^jI;bXlOsGMt&_f<GlE25O>xTpqtzPY)w>Mzaji=A*AB6s5Dh`p!s_Ov9-#ET4Xo+7yz`LaZKTJ@b-K%<N)-{73fss1MpR5w3AwyWO@EjqHswaf~vpJuFpop!SdY+XlWhuadIXD%$dj2q~^G=|Y`SgBF*X)s>vI_|ZB4w>mk4w=xT^b@xlcpYyIRqnpOpQBrwC51aOLx(7U^6|IjM=@H(FAhNZ3t7Cw-%=rwoc(~v%V6RzJ%j`i0h=g}pGHy8dg7n-A@u;Um<-U*-8taAlz(MWhx&R<#n`hFr%K+;a&<GC=>9)ozg>g(KlMsM?3H$UX$`H+H(CY#yxT|Qa<fp;Mzw5gg!XQJgaa6Fw)eP%Xr&xoU2!KB<8Be<PkqpZorcoY4x?;z1yESb#jSmkfj0u^VjK8UDJ$%MvVTCxcO>kU;3E3X;``ftBWAM~+yVSRYb6G}n=B_y)(*j!PHMAIUJx(^PY!~6#OG*Jtui40BJ25Y8r-eqZfh)EXk4YdIWZ$}7OME35Q;7Qauk27#S~!RpBZlK-E%CxC+PFb$ROA8IE>+7!#4v3Nl$|e_$J5aH?~jMQDR7T61!NV9eXmN&;`LT;3Eh}aDwmYaY1O=mf10%pBPp6uZ^cq#(PpkquDxY!b1;T-%J>$`<EvB!n6WCeNeQj`qpKWA?|nf8Y}!IedSW<uAb}z<eobLI4QBdsB0di&=)44?JM{}&Gg>u%$M|o%i&{gE^~7iDZ)&TlAyi17*&?Zxik`bSvaAqsJV7aILni?VuMyG7`$*UDFY4~&+csnpB7t-ZktLL;dOqku6oZ9i`Zp}{SG`Rv$lh&UUV9*l7+^uG+~-De1Yh)R_R{tbe8hHDPtO)81WfaD2jAqlUKcDQ4n$?uE48a?zekc%7G&eh9wW<2g58b2OrV&X+pTT|4nd?yUIXL{kgHXCwgn(UsD7l!u;kB=(^P*TsA}|X$q(^DD`#{fv)bUK$488Eb47uDfD~gi<Ny~GEzHCWx<N=s5G0(KqU18}y+Rp+h-sWo!74;Rd6uF;)(7DBo(wITym3@5ba%$T-b0qjN@8A(oO>RTolMHr;m>J#<LD+bVO0A^?b%B8r}ty?QDF@LqqT0%t7&HS-(e2nxq+d#%zHWkbH41CCNN<!Z*nlf6BL9T%dye$T7Nd}5|WcLTCm(9pVQn9O3|u$LH#&av=C>@_l}Y9wD(pPpu4QwqU2u8oM;i)_IZ+SNh=Tf0o<xF8Q46_fC){BXh{TSBq326{HH1L3*CrluG)gVDysU~8&r!+OQ2bP>D-ttW*`OoE4O}T(*Q)DgRYK3mpYL9R#l51d=Q@29J7mhd>x_tP>~*JR;6zJzj5viN4|v|$9r?2`<r*>jS%*F%^5A0aM8M7TY#LcDfm-=d=DX*8^Kra%5jDvxlp|<ljqR?8b?+SQx%qqsm2#_Gs_+=`!;l2cu~Vx<v=F8wWmF<Kg-K&C}kcQK3_nfFZBypXFGUqBRWkFM|=*Eb%9a4=BloCp*h@9qxX<2r@ed#6O3ylGO+kPN-m*<J>{4X<F+O;q2hxbOnm?r5jh|LnL5O=78!kQ*cztlVWGSx7K<oswRA^?g7p8x>q7`H04@MA0Ea|pE{=wO2iG*;@i=~PVE+2EU(B3c_H#}`3i-URPuKfFIw_^}q>clrB(*XEZyx(C>Xto<cd?yf9{w+(AYbsVBL<66kM^D2t4kd!bTrr?ufz_SD{!<gQmG%W6)At-H|lDgk6W@U?I+}V*dmNb7r`*IoTDBsV=}`In_`L@qBX*x8*GsQYb3ZK>MMm<n_h{6mH`mJ62IcvC~aD%{j<edwdOqA+fyo+OQqx4k6o+Bl@K<|>j8zatkbR8qyuA65Wq0Oc}O0SM&rROi2^<PNx*dh1Q@Nda*3hafF0STgP+e7V&H?i3M=!yh6aucVU>z)|K7Q#(F4s>;b+Z^t0G9sE|)NB>`#2CFH~CgavHS==*gLUBIT+SccPXA0^v!651!egt$bqIW(V;$BB}&p#r`(3sMaBkRI-q#JLLVq2Z0L9y-6Zrxm3hM+5~QN0CDbtu_IeK0I@okpK|7U_|&|LDQk@d=R;KAV?`=%vd)k|Ke+0+e`rL3jHSKuucAz$@@~n(P*YD(*kWY&9Lo@og_Yp7n@8OWb%L;9Z&U9SU=3TE&P9Sp4$U1+C5AotXZ71a?7c^MJ%?F$ft#wp3dxvVEC=s&M6M#`m_JuHzb~fpOx@~Lq4ENScS$=2w`GUAbPH@#qQJUqmAnY%2yHRd8lh(}ZHIwJDBD4fnjC(xeIu6Fty8SeYl38nMh*!bni}N15H&d@VW#>7B_YLVB~{DVuwx%rDp`<%74ByVJy3zEc<XTVn1Q-;j6$gl_lLvloa2@&8-paijSrCu$P;i~ix21XM!<SM^QaCJ=1kisWeoVqs(KbDpQNJLA_f00m1nDK_)NM>5ulXQBXL^T{RIyy9UkF2ePPh;dxwwth0rD+*OOr&Xn~`NMH3upQ6dYF1*O4}to|l(fAq7t*=J))6FCx(1#b>lNKZJMX45mj+M}AqVJ&WiT@p9i+M$KyfdQsjK>zuMG6cY9NBIQ99zb2nO{B*$C#+$2=FUHFZfpfY>8Cz&Li)NKN-{>h@OwT{dca@7CS#1ds!s@Nn9Edz)S>^FqF6Ych*0^(Y9oA6xE)EVH@<%qsO)TgGl;D>wXLHTdK)Ac-tBnX>Gi;wwRDyzn{jsl`&Rlps-*#4GNby*Ds5m0m;$;`chJ=laK<FJd$}tvXZ6})0**7C$H>0##G7zhZZUoM92V4&!PO7~E(p5a2Oe0~$<J+;b?hD)Vq*I;GeLC2TS!iuaws$T%G5KwI86-POyMh$X6@b4GF910wb=GZaPhw;Kji>uX3&w7BfH@NhsF2#%jPn(G7H4QjKeu4Yeyq}CPOpSu&SID08{x|Zo$I;N`j<l-KZc(4}n=u99=26*M~IOf};VfpI0yhwREi}_>s86`+>)-ur%Dz(Z|$^^3UyK<b9D)VhIHa=^5oS&8fRa3PjK0SmFL2t36DZg`>kyD{qrYO&~ZRm-_D-L&M}{h^*|{C7m#UFWtwxmB#{=tK`?Q+M|f$N6Cl?4c`3J;tl=tOYBAo5FQW8R?M%hM!%!fU3$CwWM7qS&G1YMG$(ea__b=?xyZi>em@e_qIvsnp&m!iU!pS_gUhn%;O%P|25d}FUk}44im;QIiK|FIwC}Us;>^H7Fir=={9D>PLu4Ca+W!OHc?%@zICmU|DIk%v&LVy9jNXY{$D!PKnH7o8$kPl@B@`^*Q@TR_X{x;re&q*c=z)6^jqlCbHGK1nk>W^(l&5nrTaNEkdl$<9Z`K19zGcC4g#4vvV6RFVR#U!dGjvtg(n`RHET##$aZZMU_AJRJi1(Jj9#?)lR+a_-{*=*-^{>F42#^I$(1nT|&GOMH)q?UA{i;TY?8Afd932ephGKD#83D&g8F^-<5>pb2=CO!=S^Uv7xro#Rw#{yQit|$nTx%U+2Q?P2sB5Lt&d7G$3>5S8*@=*%!U*CQ90&oLg|@W{alVEHwvvZM**1V|KTVb#4c~4!^*4<;6!b((jur^RLW)&hOk5)x&5l4l*SW-|^=46f@?%7z!3_V2D@f>~*!-6U_(jgRs7`WFdSMqe8?Q)r{Dzp(on2TOYlW*Q<?a1_j8?cI*g$)~hUk_?!_Oq;+i4~ASuMt*YAm$lc*7_Y(u3g`E$354%ujje^+8Fp+j#?W!p+~{^k@dyAnrok;*DlTj7RP~&K>&hk|CFFSCUOd+SpYR1=m5j@Fm%vB7a<R5&qj1*Fzg5x`+x7+$dO}ENWc-$a5>rF9q24Ep@C?n!kyzO4}}|AaY$IG<G6lc|eSpk2^KhI#fneBlSWLUZ?oVg*NL@9UGLAjUJr{XUzlId~WM@DNY<*1Z`J#=dd+W6X*WtmqWH!?cKH!0@OesUt7`*4s6_?plo%j!vacoF(G_%1I3LREe~IS((L}DIa;sVA-3*d-?)$FzZ;4UXRrW%j!K3W(&D3{h4BbIMp|n)U&|bLZpX%op-YSC7|ZEp5Jkp}L|Pa5EIJIM8m5e7x3TsJct1$v>J4_g<A7#lCWt2bw&%tL#)ay+x|!Y+L|om*R+bhmbPeQb{m)RP91s+O+Ml8i`Met&`RSg11R|2AD0nfFVuO3k86)widq6{fHZ9-w<A0A-S~8Z-6P;VB1I!~m7K2-u4Zo^K$H}Bu<5h}W19q23>4jx_byER@ohH{i3eXO8G+S~vSyL9QttLpDD(O`q>TSdUz3Td#K!U``MLbq$y({<%`$O{zfiu~n>3JX`5<ND5QlM{w_vTuB-c2xJ+6pxufcenmaO3Q*G^JU{z0d}3Fg}cGQ&`%}+8vxA%4ye2DGOuGa2oIh+E9l1&MJO5AY^d9)KEUQ6m<?7OKzVeAql;<D$ZWjE@mH!{H+SyG&c!ugz?;KW*?ny&?reikTnp<SLy`_pjC*@EfdvfXC(-qU0SjQ+HPE09cskB|6ec8?xH_DpQGYo%ufoDfDtExzutTcr?ViWwQ#j-4cBgp+|yvGi)ad%W8CmL>p@a7evjDI&sgbMrQt1Ln&Wa=hY7}Iv->+z`>kYL&B~xllP#F>{Dc)<JP15uGZe{7_iRD3X8So?$eKQUB;1)5)}WHqO2fROlz3B;Q6_%O!}M?%TX{lcczwB_sJin0hk>^_rJH)w)a$4{4@m{bZ)CTX2mV>FcGG%#Wxj5pQUblxj)T~*5Zhado_kk)531O+%)|-?y3s;$X(LqoryR@;TeEelyNbv_5tNy)!|eTBnnCLCebX0M^y%W4L;YosPo0R<A!wWlZe}keWa<*})g5fiA*QJH9-2Ts*~kO#IvAJZ@hQ>~pcl6SN9eu(^HQsfSMX=ngMK%L5Nn?A#E!hKd#uFX6QamY^e=Q{4a1E=K>P08*d7ZvDYn?oGa`;fi)smaIA-@G9!kAZODhvGYZ8bU<O-!zRCHZz-9kIg#hRf)(HaL<-Qz^V=gTh?CP5(~B&OFsS{jeMkfg#qL)SK{FcRte;CD*nGO7-)OFkN<Atb`=Lgpn)q-3Q`$EvK?Nh?0LUrC->JuBv4kmqMW4_b`qfrV!fK0<;gozPy=fcGK2C5G6zhd?-en>lnF+bd^kB44;8(JZ0qyb=j>PwLo3%VIU+++pC)OmeF%y6|rxNcSIF%ADb)5zL-N{|N{}e<MgmwUx#02oK6%m{#y^R@o*5jfv+b%-QvpE!jfhe!nx(vUSd^4gqv2i&*~UKp%ul%UsFWbSrWoN4MJ{=3p-wkVEM`E_cuH_m_qRO7AhvY?Hop(nFqW@*UhhS;u#jgsP!;IpGsJLAT_S#!QgfM6mM}L;(@d6i?a759SH7MC%03;@Pa6<#&fwKS;(YwUzj7Hcj3{vysdE?XFYP;GYxIa{xB4ztDHL3!_zRuXJ4DDo0WegV5~BE=4u(SeB`0dip%3^a2`Z3%!2cAo_p_#H4UUcpXq6H+AKG)Ji<*dvdofV;(J$kd0?pY-s4<dg`0$K8nz2y3Or0hQ5hwq|P$8g-*>w7~KfN*h&jXHbwPVn+U`jB4`x406Ibg{A#~KZ9$l&sPIe%v}IXkcDyH5{Bt_t89vjuF#xK9x`LrD{XDJ2^}(BnzyId%r*L^LuqsW6O~^p)^}(i4ih?{usz`m_1imx--iv9slmg{DZh)N^%B(;tZ-<e36r#m>9!6S&<rTja5!P2a1Pom+HO)vjT0fSNLSYL&Qy&zv3?G_4DyOA4fqkv;v$w}ola@ShTV>vl2D!YHQjnXdIThO#>LJo={HX*{{JX+_%aXTRnC?tF9`2-5jAe~i4@UICWXYw)&`&_rDtSa5`_U>K1vA&b7*Y3;jUWpc&4;2_YNr&0d}?N6X3#YyuC!EIFoM8V1h3}k0&(M8RJL6H>Jaz48NNM^H3|Mx!v73FdxVBtE&o^_1h^*UN$R#l_nX}h!S~QZ&yz?P#mVOcoRnoH<GzhyMz-luF=BxUfzyU~uUjxVzpb&GP-D??Cn`)S8->!;X4mfNkrXeatqY{3hky~<TlR8g$<b0GaD)P>1%#Ceq5gMsC@#VML_>M#ijnkFs;XXoAWF~o*e35uYl!o6cQ6cR<!Vm8p#jfAK_e8c<_d~lmYX97s=Jm{zv8BKC>yh~_qaY(h9^|BzsD^?soq%NK6y5K0_qI~@GeLWEh&Wao>c1>EM~&dDIPkwKce2|(>24`PHNQz!R_t^pFvqeYJ9MJnlT?u4n_&q;+vx40dxbM2TPli978fEcYKA9C3Jo@FYjvPp>yBARK-1Xy(deK`F&6D39100tKoIpf14~;hAlqjDi4HSv$$O90+liS(8VBh=wQ7-(65;*MglcrMK=*GzwhYTTQU&)wF@X-UfHl49cb|Y#1TPmw>vDwl~AN$04FcPY^XLfRiocS%mzoJ-4`Vx)LKDC>L|<El61i|9k*;xW4OaLX^7b8HdbkTEHC^R5e)Q=Dsse7ide01S{6h6KJH2)>O5kY&Y}rx133>%hG&H@;v6I#4}{$-{2O9<z=MHdIV^4Z2U%0S_mInFf<u6P?>xJ8UpLI7l?GGYk$9ZbMXp=-DN}G3h<&64gVZS!>l*NB(mVmCyR4{qtmL5z>KwJ<<x!5X-2oBPq7Ww<kLfF_3dK*3k{f&a&6=F2D$=A?ls5$G7|}635Nn9q07U@q?h01iO@J!ep8G)c3;jY>*WwlYMbkO17oOdG?*pr8Yoai)ySsa*<d-B7%0H7B002M$APEBp0~rGou2Y^r;iJ;IUuA|^tpD~>_NCBaw@5MuLml%T%V!DeGyNssPt@t|Xf~Ut7D9`w7P>ldyicjcWuL!-!gD_HDQWppHh)b~v6)OJBVEjSXYzBj)9G|mRc&zJKzLx5I}0nu!j>_k+D6TFQ#Vq4hO$wJ*h-m9obZih0!~QZyB%39le6>H4@+LZUxb<iCvg(lYc`|^(dYn~dtW&b#e?#`wOe)$nDBW4)X?X%p|AO$!wU=}ty~g@cz_V$0vtdX0HMM4AQWB84n5cMxrXokj83J?gk+=+U5xWdM<<lfolg1jo$`z{N+}(}o(~{EIG@TmW&3>UFwXdN_D|=e{0E_nA7Q_X(?RN9_M`5>pY;Dt32DdoJ*j+>%6Bimrv74-{?4JC^!aq@JQm5qSN&KD9t}&a@?TjGyQ<__4`<u8sTdR{REx%GQCEu$c5v{3At;lFD3TFoF^p2$B7Evcg@Di1pi0KaiJLt5B+uHFgK-ZGhUao<6{w8KkkRa+J|C&MnLEImfbKrVWsh+a9)sbKbpEp8gp}V!fBM{P?^t?t?E-~WkjZK#V{T!Eu&q?pU|g7aN**}4AR=%921sB69xeo8<yaZ=s~UcW?%zR#3lau^2r)BjEYmbiJYA?QdI?h`{0Fd$Xc&jNZvAY9%|~_5NXyB9!h{V?P(P+9M7c(_R%VKIj^Elc&$T>N7JgMH9Nv7eq1`LFvBBN`kVwM5=lQVnJ+vegaQ^#Lw@eacK9JY(#?bAIknX$Z9%L+gF2OXtrxtJ3m}KEl`tMpb8d4eD>onYRhAfL#$MaV|fIB<yi|U}ugs%cgp9<tP0|J4TE6kk<`yZj+?jhhwr;X2FC7?q@_aGR=024=2M4;nh9|ZeO7Y$XRLWL;PAs>Ild`t73>)B31xVs_McDgX{G-2RCC2~PP2TEN8QXC+SPF|FV#Gxk+^c~*0=l`CJ#7p*zyzAXj|E@?C?lKe>T!bSI?sA|Pq&Ub<68)Dk#{w~JUu`NZ=KMjF4<S~+7{7yB`4$qYR)ccuVSs4k!pFFwq}ZhitEW(dX=p$Sp>MkxTW<6U=)#hrK|UPbqz1qK>DE&aPS?AZsGEusvP;rzRm=QoZw@1L&8aiAP!D1d<*8WpV2qECXFi8KRgviWVgC!eU|cZj=fZ0-Me>0=z+|2tra$bhq;C_>=o@X0Ld+ko5)}XJ#s$G)eCD(re<`@7@Vwyydk5`q(Lei??<Rz@SE?H;;UDtIX6)4l(!acBG4H;YSKP-IEC4XULg)g2m_i`zNGpc5TI@e*qh8&BF{`&5pRupHR*C1F9D?r^L-!cIU#ljB?E++>H8DF<w6DP}`G2CH21Ax@^K{e%S5GDc%9yB}FUyvrVTrvYc*7IWLHeqP)y_I;;j37-sseF1Dt690y*V7ek16c4ZKiKm16wmi*oniz5iiEN#oSPl*bFc8KiHUOCy%tw6VWQ3jxDU}1V=b~I&B<%I9E0q)zzu3@@-<qz#BEXs9hTplZVNJ${NxJlu;)vlB-(FQybpIyFj3b%FsNaj}Ti}y1_Z!${+XT#s2vDjD?M|#wB+@8H1Ui)ZCAmf>g^h8x@_QA>(-n+2!Z$fDOO|iKw<tCHhERb%nK9wQxe{Q|%EEU7?B;h+qXQM1UePz4A?DOp}I(mmP(FJk!T5=H_QV6FdxLJ;d^83|JV<rPd3_rdgtGY4$m&V`Z$4%tT#&mh`G9+W4xD?q?=?uy)9YbV0oD7IiDW`&qqH@94F5Ds)0`qP>F7J=qSSjurHt$McUny~RC(I~omZG#{N>Eokb-E~x5I%*t?wvN|R*otJLL*pT7%m@et6)8!TQqVgz>g<Me~<-D+X5CK~P5yS-K+YmlJ=&%va@7}jIx@xlbR=c(`Uuaj<5@MaBF#d*x0zLX){hJEPK0D{JDSgR*ZprdNU-)JOpL^&mN`w2-9zXgvo67~Zze}GmRt>&vT;Aht36lNjpyV6QS}#8_@$yY~kiO&3MM&pIryt*B#&$=EJbF3M*s<k%d~m*d-~N%mCY?wwho8KrTn*n-`SU3SI=~5aZAKT}+jVz)2;00Q@tTsRKpH3TWlQ(yL{53ZhY))F7AM!drbB<fZ|P`^5*U$Cdb!JnuOru-%zpah6({^RaozkmINxiJLs$LG>CaueuNPnKnk16J!4l{$*fn!OQ@JjQ<$FPWfJ0K9c7JNir4N7?GIO*MFj7lgrH`GkrPRC2YDV4XW=B1_sl}?bBxBK=TGkvjIAq~;i<UFqh5xcS>ov)kQHE3tKU2A4DjWr*2Vp>Hv@lu&Ms;8-zJ~=i1u`ri)K&p$D&5Lz<rcH5g|!wA_1XlZCX^JAHc@ZIAeMia#HY3b97N0gHa4hg-)jX`_9<_8=j|s^VO?I8sMuIlqKEM7s=>IJRReqaG*uYGm@jxQF4MGZY7sQ-W=zc7?kiC(Ooi`8&f-tQhvD<#U2a~92@VK3oHkAD`>2enA!}tcSiEcj)QuojDO$H0Xn0jx1(@SyQ*V6>yJcULB$gmHH;w&j)!2!rX{`VhK-%Rm6}V#}aD8rRTpaRVc$zMiLjiL*E?arp)sZO*=uBL&c1~t-Of6e1)+dTua!h&3IVnRIA!=>XM!;a6J~MGRCguswkL@X{MiK)O1C63u)xwp53!55Z48}m{XY&S2XM;4_$CQgmTO^^D;$01+8dCRUR68_G)4v+GKy_mZ?z^*gPIgJSg7+hawII(UCROI8Fg55X!lX*tq_K#O;zEL3^K{i%M9#WeS*#7#l?#I~%PEkBHs{F3>8PRFu^N{2jjKv<4A3;MF73yo0}^mjL}ER7L`p!y!y7OWX#_0$P^`d@#j6{N`wj>KCR8gqMEBniUt=RyLa6x|s%;vZ4Qm?>iQ-s7%Oq-zm_{>YDg!8DL$k5!rZWLTo;@a(m!Z;B%VLmJw?%LQ>uDE6yIQksU`EX-K)PiZpKcf0?+d?r`FN0sDx)Y8rs?D0;KCe9SYNrYr4|FLL=Ju3Klmgx&?U4T&9P)h;V_yi(?>4LiK*bNwyM7OU!}L;#}-w*E-o%8%QYD4T>#iEhT7m3Y@v7--a^IDAVsc8xt3DbJe~%?1ouqO?)B{*;r(~c<MDVrD_tZS)H<quEakz}?tgcy+?$d-ywTN#MO(Yzv=D3^W@i_XbM+#FsR?CcR{Zv`!lFa%)TG@W8>G2afiqeK417PMe9yKYL#ATt)H~E}d$rIl3Mw*cmqFfmqUEh3YNJ}#VNq*UpxDvyjIx~a`1Y#RRMo!OV0)LZEn~8xGM#8C>aB0iMW^)J1xiybK(Q)<R^?!PNK2+ZRMV`rwX%F-Sgdl58`qK;C=9js<yIdJhN~C^mx|Gy)oxi;H5;r~cb(Od!jKxQeb&Z@fzhyQq1tU2%<`xj&j#YN5ijqDf=89w)=;U@f*5;ne@OcuRmDJ?O?wc*5@EsNV8P+g-rr$-3<+g(kIj9;zqk4@IbgFLDGy*f7BpBh8Sg3Xo$g=zOb5oDl4Fz}MVDDpobGh$21YfgUOzsz=x!OL(3>PJyR?xMNs`ACWj^Xhm1?8`Qz(=PKYGtnKU<}ETQ}(q*R^*_L23P3bABQTBlulG*NfTgx=J;OYNb_}y+Wzd`v5AlxLBoO^X`7owVfQlRldE{PA+UPfYecYrA3F?RD3!F*Rpyx6cW=w(6AbHj8dbBCZM*oN^fL0*IFe$8IuOhZ8i@w95@Cv377{>ghHtlO>`h%QxqV<_Z~`%A`Aox861_!M8dnls2deq?NgD5E*sULX&A#41{1Z*vR9dg%tL)(9!um6dP9a;xVl{2s<Ty&R{q?-q_28LLwT%61&#}g8glf(j{UKne9q0u;oxuAl)C65gzipxANwa|wnOL-O5Ak)X5=N`sDwV+lll66{?m_?Yf2uaDUtbT{P-T6P2>C7Poad)c~K^@VPBHja&o=NgU!h%BNF%h^1W-$ew5<w;8V6_HofGNFuwfRVow}=2O}4yT#_gy6Dt4djP0=-gcM1yo~%TexvdcZ00029KmZ&Z8%YG>Xfzh3X&lMX2au_7{iEv<sD+4!o`ZPW9cNOhQ22saH!2m#ZXM1Avs3&0)`iWK*kD{8BF`^`L7rwbUZHAZ`FQ@8U;19;pXE?JbLv-?5=kF+D*Q%-Hvb}jxVBBtF8@Fsmg0hyWR4U|C{N#YMAMDp%uIBT`7Rb`Qo2byOILVHjvF-ea|-5qA(MgD4BzD~=QhvXKAx>ccbMN@!+<7D@&jw^vqmB20s-jM3k?~ZMh|V~1v4O_P{t8xn?rv()hZ;=7QxBlrQ3zfA?-D_9ptQY5--Zy4OsM(@}-g$X#<asfu#enbx~{%sY1BT{wEx#HD~~CrcsJZsF<$_)pWGWfVUuuOsj#H0luCvPdDR9Y}%be9<~DO9PfZr?~=>0zH2(@tF71jYziEhF&6@+D5wluNJBh3PXZCCl8}I>8g^D1MucK)hK<y9Rt*&O%)nK0K}Cqi48}`f!J#aVv01L}$SwW9j4=rxN_5)B#9?wzPVNRzU9_cwTh2~pMVN_K^tsH+hUR@M_03|qS_*?+NUqeA=-<8|U6or`%qkT!#!}&i&1h+dELx*rFW3>H>};B#NdZ~qwycd_`PFbQ_<;5Qr%t2JL=qYHEwJms^FcuFl3ON&`P-~k#lMq0LU~8xihw{xVPTUnivYHEtqE_#A5LO+J+2?dsIE?K*dH`$d@pEXum;&#O*X~aMsVS#K@7dE-Ze1<(Z+|Fq+?*PLpyP_Lz_FPE#@cwTP*tY2qYOQIz5{tyrT~bgPL^L*oBoMp9(&KNx9b}iW45p3KSh%R1p#;=<HC0jT=))Y*8*#oVWRxw(5oc1-L~)Icx=8bog?jHP6>`401WV<Z6Jv&i(g4@0<v_nAbC7)UB|9UH+CrSBr%^9ZI=V=WktqhkAt`^4*7k2#FRZCM=QWO%?W8Z$lJhiH@wNSDGSx%-2&G$?E<Z+HVpI*iGM}Y?-Ay2~}ND7#D|1=&VUNPzR~ctU}^phxdR7x9+iKPnQiraZK9olg$9QWNw+v<$5C{Dl%Ps#6CatQ$P*_TRRcTlO3&wy8<BntLsbQayGYJi&P3VPR22&MiItQ;Q`NhkSJY&Z0yelZ!xwbGf!K!_Vd$bNAuVqQM1O((~2n~;N`LO@3fJ|viW6t#LN(ct`q0tq)w7y-~hrMq#HmtJX?IQZ9jedYJ#oPCZNe2yG)+`rlCjw@dG~BkS#9Ni3BI1{;lpq7td&>DCoD3^~Cg<>Db9x5x7$&v?H*_xbtCcfm*oti8b6O6W~C9(jKtJ%2&cwv%OO5eACC?Ih`r_b_iv4V5f(pE{{v6V;`m_?Ie+47gJQs333l59#f64BKz$C{*SXOp|9V?lDS8BK7L&-Zf*N+#>>N!Z^MV*q|!@IQc-@hR;&b~#*IMmxIsO{t0B~gK=a^%RpwoYPcb1_!r)+y=cU<g{Lt;_720I8JDUW57)QX7con?wSNP`%;Ifoc9tU<EH%y&)J8d_0??L#DXire;YvwCa4=#r(xCZ!go)_!gFYGtEfV$9apnDKDp~Q6VNK-k$`dqX>rMHP_1WB=ocBl=oR-YXN(8}Ewf4w1mX19H?iY2xXj`UXt4tw>%;K~W)k%T})<#ykoJ0Ea@q(K&;YTI(TVQDtyJoZK|V3>4Pmr;hb*~FY9ghuhdBn2*!G%)D`If`-m1g!7X;PS+JZ!D?H1K24vL94p@p6S4r$B@yLPdi<5gZ10wXPh@if3iTqFPBjMNhxsDxBS6kQK?Ic$hnUk`B_I#(&#WlG?L(OF%cNId(0cIGscKU*`is`*2L8_Lo2LYMiXFu^>JDQPe|Vz)FNbOf_e;wq;q|RAH0M)fEF<(1CR0AJkvUoAnDMeeuCi`!_<rw21ZVRThU=Q--L@9_6+-KsLvegVx3}Qx0Q91t71LWXMxQ5hkKY99LxUk?)8rsCWHGNTw^|o-qtPx#0GHH(lhRBQ2w+1H}lDtnHSL}h-APk)ao}TcAILEL#U2TL+BI~i`(aJ<yC;KPz$!sY(#z#RMdC~wV-qF3}X%fU>)4V>{b;8M|;$;A#2caG?BDM^}oE{v(_6?HdT2vMjaG}r(Dj%;b1>`%Z{U*a?M34a%F}L<wfK62~7vJa(ZW^D%CUEIOCp}me*ZOc1l!{g#Da=2pJ`3j0F>-Au~*3c)ULyJ#d|Bj{*e|_r9rBU+4Y@E63?$f2ZCT?$|NE+leO3OYz<`N<vXTk1dY}2<qo3;amg-jlyb87iJ^vu*-ea-Yo1z+?F_aH1Htuv913KG_A4g<dUr1we1<8B52hcNc*AArjBjfBnFMF<cenVY;sIa%b6}5=kPpbYL_p)XUMC8;@)|J<_To7df-!3`{Mt8<3_U@30j;HLeVYB&FUW(_ngvrbP4r2C^izubtAKyk8yA(OxPpCk$Wj6%rX3>xb$h^wgFKh(bHovUZa)~4n$M^4WYT>%V?u%p0FO6K;Y1zDK1rAGq<o&8dFbvi#N%WIZMT0`BJyk;c5yB1)L{95|IP9vOIGM>!E(7!W967-@O4?+HQsI1J?ZL*w)_(^DW6E&o_a|L-cc1B$_X|lVHt~Q85&8-BC`G;h4`S56Mni&Aw-~6ru}=&Q)|gAnE=GY^|g3miUnF7lY)7o6VrUQhKBRz&fk@BI4I<a@|IekkY^jrVs3yiS0fu3Oz*@@&~U09d`c1^`ucGB8w6eF<q8&H%_JPDtN}<)!UlcFRamwXt=#iD)XuNS>t`X5JSBfldOT#m8@9emLMGRE(Lf_@VT+?alpjOcR@@A?SA;UjobpUw#d9UN_o)W&L1bzEtJf9>oiYg+aCb&)dtuZY!_58AAO1;p1~6$Y630zrRuo7qE8tExjI(h4<<vUiAJU>P<V$giLfzw<l;#sJ6L}1tCsHp0ZE^_6lNw08g25~IMJvAG!bm}8Or3Pz6;qJ-U^mb1tA*|w{I`Op0zPQX;CKj^*9%Rb^qxK#tO!(EF{YUt|2IX^mbx{b#{UzSms>eJ@iK^#3ihg{?Ezv2-sASJ;OH+sID>dcazmcc#OHH#g2q5nDEcVu;--p=Wm4dCCm)feERb3fhXRu(rsiAZp(lP6K4|8=1WNEK^n5ug&uOM4=p!17z27z;gMC4301Q~Q2NCM+N0&uT;&jchE@+n#|QkL!aDS{mjj~5Wv5?L%GD`~M+#JqK#CPmP;82x0Ya(SzV7lrUDZoZx?VcDA&cY3SRXulfNB6is<g9JW@i9_7)5&8@P^wEV+}uOc)lC@Y#9)ViJ^Hq-d-aXwOv9y*{@R8AMZjbgtf7|d>xWfmB(;fw2X0$(|kdV0_#gCDau;*i?cEB0qtIpS2#WeMdVmw#P6<fN>e-XexbOLZMk;5{jY|0>56#m8DP%c$UcG1<%&*TPSO0LEgl_Z@7Rz~Ft`wQiUmQ3D}s}u#*Q#V0;9d8fS3%drDf_(_Uq}G5>wrogGs=KGBS55(IfHc(pbPvDQohf0AGPO0YDqL2TPh}q5GU3S;7V!Knn()N8DN`qAGnfA;w_tIPFakFj5xVn2uQO-3in$%QxCb;W2)-tDh<Ngqz}!%ip)f(@tfSU3-7f`En(ITj7PtmxhiDDrA@+G0Vg%*x>73>X>%#=^yAz5ln%%7nsNzwJQ#JuDJr?nyXwCsSv8G8t;|sHlq|)J}gWrZnL0mcA0wM+oTX4{gJ<|s!aEXN~P(V$Hocqi@KzOtA9)u7B8Q)lTQLRD|C;<zDEmfwJ>IT4be7acy?FVBc4;c1+`;H0&f68dVXnot@HaDv1qt{j9=dbx3|I@Ai;&+ex^`ROo%W=_hj?&p49gC$#lty36&>OiN389Vi8ljSfpn=7NH_pL?&zyoeWI|Zb-76mJScgtpQ3b+#rq?e>ASCtTaL!@cOg}71~)m7XgPut^-19dtT(0H^I=O6sN~UfyzA{q*b>MO7Gp{l_b;UeDgEF$5L}|st5*DC=ZC1!lBB?2(rO#{OXFd3eU`DU4qj+$l5UKl#6!hvf=P19dt7ob+b2(1T+}_8`6x`ndjV%k~8Nhis8LWrPD$Bp}3Tj`3Y0*Hfk@bXz9|%txEbd?RO<6-LUG*Cw~Gm;?)DU|86h~cp!nrtSH7|<zq4&DsBOhlC2(iFc__Hcc6N(<Sg+Jv3r=GXl@%Z{e=)Y&A>Q|WPE2PT<@J(HP9C+=>#(-ZmRBHYt&zA1wyhpps>N_VD;1U?-j_-WxTXoYuVD898Eo@v5)%`!KmAjsDW+SQv(s@z_E@ZWbf6TbRmA6IPfrE1W0*s4}j*X*Z++sUd81pXyC7=I?UaZx2`xtd!pO@O5hAqkdCOvoX+6|Df$;f-4vCMsP49J7zXMXD)YW2lv0Yw<I&)Zgks9aa7^7u==H1al-*`YP_exfz17+IrlL%X=~X}Lj7seyBUar3yDyzaDVLx79br<j(J^gTj%G=z@UjxrAshy7Cak2L5@{_75*ypETVL2o4zkBl2}j6KlN~`O8n@xrwCMdQ4|*W+&{7DTwGlRXNJ=V5E7P_#e&Md9=oy}qVu;pOE=BEU1@uMDg%mm<J4BaS?t0=yO66GmU0Qk9o4zo6ju>qFG4R~BxCfi3r>Eg2a>=8^_S(PtR;*qU+MH`Koh!kjP{dSK_{FkGQAuWOw}C|>cFkERe-g#f73D@CiS+*Hg9}KVAM8GTU`1Qp!$|vq#DK!5f$JWbwv0c!&SE}Sn&(^T1nF6sO@kteD*r>ZiBwoLInRj|(H?ibiq#NI9@XPBWfE~Gs8}yU>QvtPBPuF%*rJS78j~Fy(Je>rOiGP=Xhe?$TrQ^6Z0%Z_{KzY@pXSJ?goHNv)FtVjA1de@k8~$A(E(cxAG%`)SPCBCs`FBcr43{{QD1%t5nUPX30|)FPsej8L8UE}NAekWnhJC~F^6BQ<8E1m^-M30xB$P0!d6@4ZDhBLuEYU^J2VxMM-}8iaESias7Nf|cYX<L?V^0o#&;@EM_`<IiyVaD^<wfN?b279s3f{mK^V6oz)>?4TKhD`^~SIb{LF9rcBy{Qfss#0?^<!+J2*><#It(c@!&?#KfZ;+GG5$KabD&$)U%r50dC{S<le`jemd*fF1aSD-)c1#{7A%ZK3mjMDo79z9<Yvu+G9hnOd*ccA&0sF<I?B+y%B6Ml+Th~PD4yLT_JRdACcj}Me2kCW%E-n=Y)Neg!g(%o_tbKoPlv_8{dSPb=cm0ur8&j3yO`bwnN>ZHN)t8k-v^lm<JqEhsi0#UrH60*h>Y}N-mpce#q=*GgLW^%eq&jMq<%`Dd`T?l*TC3;0ZKDTnWo-&dpq)xy#T9B9m2)`HJj-#)aVD{`d=f>~mC%o6M^ApcRwtSw;#=ICgg`pZ14jK(l2(L+b#A+^(o;5BC>5J=M)guCot9_;1rsnvTh+My}$9G5tHUb8tAAH)isQiz|kFX9dgwOzrAiloO6?vIK`|k{Rn0`YO2i8JiEBXGdd(%rWrQ9VP?W_WdMzA^%S-5Nq4PG#DaY*xq^E)mLZ!!y7J~r@Z$G!Sc0itnZR7i9l6RP(d(#d!f(dhueTB(=Sz4qwiYhmUX>~IGcI_*PWI4<UCi6*&E9Fa%0&1uqrHWZVYVrhFT{+F2*<qhfzUu+?OkqC#o?(>~p$R%;-yRsdku$V%v)AQz+u7yE@u6?-QQlM_$gq>;8B~fTM!uO}!Oj!1Fu%XL2V_5ltX)!XsycC}BMgC0T5OV^$y#8Y9M{px51)g^V*K^$oCy>s9^9;=brj#)`_HVpY&Ij|i|}GYQ7Y0H+dh{tpy+y!<JdHqw1}4R85&1-o*B$*k8AnWe9F^-F~48Od0|c|clkWU~>uu&Vh_SW{Z7k*Gl60Vhf!&tZ~Th8X^8ee`8Pw)FTt8~69_WxYAa9iPABr&!|?PAd__YcV^Ji6VwK8k|mXUuwKJRdcYc;20}KS;OcoMG`cfHVL~_g+T2rQN9GBz^GaH4Mt=K0Ub5Tp+IEwbG`wlOi;!Na_>u1io6hyXBwG)COGriAdtRHS+u<saIk=7mn%a@xYq_m_6jMMU5Uy@f~v`bhwkTU@P$vWtOk)h$wMUI_i7sgI$~e2eR!UA*9dd(R=T>b=b7@N?iVH`{NShr!C3~;GlTbZ<9WGT?xUjTHiNd|;B~SvD~9=aQ~iQfj?>$0tu_Qy;D_wedt^26XVHL->=Z{37gqk~;E9^;@zu}1<-=S~YNry~T|eojkwE9dt<Xj7Lx%AGWnBq4LuF?h)z5Y}<{9Sc8L^t$)?6?w%TBhm0YMX7p<KX&`m<+y$w99t-Ia8Y>0_6yUj^O33X1sV2tYWb9<<%N?DdLJh)aryPVMcvk7NTsEa95a<>WjR)Vh4B=iA9>xm1@GVm~s*6LpbXq+&mHgIuzp!X5K!D+B`)>P+)udO!Ek{iAiJ*YFxPb=ms4dX3ugFvcC0c&EJoUjt=i@fzB|Y8rF`&+tb*SnmY`K-nx>f0vTYvKW6e!%1VN)?{{ETP4sq084f9J@!1ly^0N^wKEVW{l_qk$b5$vnk^lBpXpV!EJ1Bk9o9EyWOb7ctD0IRjPwx>E!^U4E9zJaZP(pq<K4(t#Zhia6!lvsc>T%oTvI;|S!EF>%NK<Q2pV#W$T;O5T1HKE$n{NT8V*3Dlknz?Uhs#XDmhaqk^wwt)h6&?#j<uP-WUfN8Ejf`!nat{UP;`5#9_Gz)3yLfA-jHF(xdgqD99_4iEhATaFZ1nBd7g^v`U3NHw=N5x<(0c!J^t8f7Jk(rz?*r0EHFwDv*p#*C<<%D26a(;tLd61a*cKbSU34B+=6c4zE`wy{wS&h6RXyHvaG?JP-yJeq_YGu5<w=<G~{E(D*8p2pSPqKJk0DzNu>U5_!3E9S`WGmI!1~9KOQi_yJWpms5SMCvBr`GL_pc`br+9M14gpI>wiy{^B<xG(=>Z5#w!uQ@L?fecE$k=uy>)zF>Hsi*yZzf*LeSA9}?HF6yNPl?n10<I9zsILZNC?7L#zisp|?53QM)9sKO6b|jusA9(HhJrgsVoKX68A-w(1+oEL~`AjL^St2VknBeM9g2r!Xtm`998*hQ(`7zurFUq+?&<7h)>s5N%%#r4%$bEl}v*1Dw1&}RUkTXk)?#V2_C8H*sK}R6WNG^&ugH#NPy0>@soQjU5u*f!CqH9qn!r%B&F>+LqWu+mO{NDx*=V3R2;AbK{P!+HbAz_mq^;2tZ<=b2vEJ@mxN!?9j<rN5vU|`R*OWV7|CgPcovH~RcdHaVc9O$YC<JH=reW1b(D@fI-M4;GBdjl8+1k59U!20EFzeH{xE_<R8$Jbi%5k{)h3OHa{cM%)1s72$^buR-zoUbuicWS<I?DP&Wub@w5hP7f(UTPN!4FPzgjG*qdA)ASTBHFzO^75Iq1js-($~VZF-MigMd2^=Pg`GG?Mk8xS-pr6b+<ApIczP-T=&1Hsg@uOXlPB!7cWB01crDN(e0^_>Y;E6>)Or-Ty<|*NkWRqu0hqM8z$>J@82Dkd#>;>bH5ki4wg&|tH@=Cd5(ecLmTT2V=cX7v;1BlW<o8RXDS&AT7`Mo0pWi0wt<~`LcPaW}VuVpd_k{+dgw@~5^+x!2h(yK}7S){uFwPC$^m?wU(HHRAm|Bp=f&V6ln|6>*CjiJ@DI&cSz0=a;Qg@%`3tHwv^El71A?7P(scw*)l8AvayFg?9>2QV<q#?bs`eVC$EZpBgUoV*)kre%X$$|c#b9dcV^L&vyXujJfX`^pqX)yI!;!kCg74Jamwcn-`cmO6c!o_57cxBvX2euvhZ}tN_cvst~PPW-Z*_)r<KvN(uN2H=HBHP3jW4W(}j#Q&~&!^es8!b;zA!baj1Efm(Qf#n{Z2;<uh*!B^w6+zr;ng&blZTeT<TyN%&!%`j^Xs{aZTPMt%@mI)NCQtxq{ZN2R%7S1Fpz{$3jh~GeJpPRG|BTSC;?R3Prr{aq+I^s?b-iL385ARs7au!ZSMx^YOQcS%Qb^IoK^93E0tCyI<AaX_;#o2hJ`#V)nf5~n=EPrM_Y9rOHy@HHRLT(u?88XHMwRA-mok<dBR9QkA=YVb<=-xa1_0T%jd629G)?_xUTC%9i>VY*hJ~}rQV|8RTt)v^zvw(*mR_zZG|U${cxX$G*-AKHZq46@v{@aO3eW98+pJYw&%DY>WyE4tlmQsVo>$cK~VjsDwYlXO<#<7{6OpIT|C6eEd1eZ^fJe8*GAl6H8W;WHQWdw=4Xh6E~aXmy59eSs@(tW)^a*X(Kl6)5Dsbt?LErQc8`Wuds{L~1E&v;?__Ty<5~iGnKx+9cjOyx#GfW5Y2#<Hgw`eQ1L^K6<Wma+ylN7(`13*fl!&&DLpxv)jP`RJOoDhUP)=%lu}G&hKr$?X&*Hj;iWjepNc;`^bhmJdTGRd+Ex2UEA{_asroBmA&^F~u^pn!#m@)~-K@g1skfc%o0WlX~KF^#d5=aY7Nk~MuNJ9)*j00X93U>5BMearV<@~sh&mfY`eqYSN4g+j8bu1Khy|7jo4we4XAP67#Kq^I?qQGrZ)`H9>MLG_><ir9XWc`%|;)aAloS{R*|74MH*EUUZXB@<2|8%D|CR0XxzK4ub&$tOg8Yvo9=nmUs7j;P~a146<%&X`i-x@lIzX>yijjyP1#(CenL&`~Cs|*|-J>qv!S9RS<{KW0|%3xy$abHcZyVga~2)e74c_F|;`qi?i{AN}jN#$wFVA_g466<Zyv=w6SJ^pWYe>!*nQ=~0BsMjUvUV5aXyOG3^onLSg+%E`RhJV<{EsSuTeGfxUf^_JIZ8Q7z*r`+_d6&^nM;S+Le#C>~%K@rNk4AzAr|`uU0+Gk!mS`N~=_}$TaA1SZJcwZXHp0}-*%}VH=B~I4%4k^ipDOtFGA%<}HdGcynE;de_GN}?Z3eVq%|i=vUiZjc3jF{-A12UON{b4;5%yYPmn}LrcuXNCv`t!lgD=^K0G^kuI@O+7a?EIgat4>2uIX7u#0tmQWt!rW03VxHzDWN31YD|ER+0SjGr~iRK8<WrkHyl#ROu}u1h_<&ROQPu6vi#Xr!&4=#)o@cI5yeTv?xfR_#&<xP0qB0NQt)*TquxrGhN7D6++)qbs^K?)XNNE#fIQQqgt&oMB{(Af2~VSp~KxX9W(2X3O4vSoisaqaH_3l&in9I?h9ZP4m^0{|Jm04FO5wxV1Lp)NrfR-ydxe`^1cuZ+%Y@%-M0+eu}q*9w$xnN!ZHd^|I$4N>?hr>pb{lHLXWx32979!%4cC`BjQ?Ryeae=d5}N;^hg42UP>bmTx;{(9D)&l>`2-h8&HFVf_)JUOM;0=XwQ8riExdK1D9<JAK#JLk{r>RS^v*-jz5$G*0)n+Gd64EsyWYKUr*wO6d^^sZuBql{C-raiA0j*fk#8$h6ZSzi5O%soP0X5l2U>7<lm`=%2fBKZjcY>+6G)(13+x}ft*d|m3TsnE*{310~I_O9HEFJ+MQ|`a8Z;n!M8VNpNN&(sh3*OE+4odDwuq8uO(leTgc@0?TegV45@DF%uQ1z&FstGeIuZDcwC4AO0Pz$?=QH{>-Jfzjzsg7|G`d&a~B_auies7GaCLj?zBZK4>)?1x1BHwZK#2*RD83MA=GYDNQsCK2zR)WgeqBMG{3kA@wvTE15PpDe7Xnb(!N)H1gDHAC()f~8#2j4r)nWY(5hyAOT;~qT^<jXR+?~ALw8!vczIUWA7s41@gt_6HHag`<GcHp7%!JR)eJv<FhW&J_!cqL#xjjNbRP*z;y0i@ceR<L=N<ft&tHX<OSbVu+sQh=n4lmW>V6F=l{;-2qtL(BMU=V;)GA>Y*!mO?DEB4}Ckp9sd=^FT#jhCum-|D~e>O!gOC5eT21DCNqF(dEDy`u^7BC^-!a7JADd|_gle{@lNO{uiRT>LyCP2kSdxa{JrIQHySv0d(`o9hg<qM~BkrUY-K>+`9hjW@10Yei6Gx_OqRulFTObWY*Kshzf5J3+JX5P4+Z1=64>A|kqe!B?_#rVINGbc{SeQ;TrRCz#te?L;j*k1AE%V+3wdU?3jSO*wCn1chh52^tY2%KXwUK|cUr0l!RIVx+8XjEMc1ohy=Ee(9!V@7ICPP3Ky(Q{1zeMDb~ydD8d`Y6nt$CeMYJbH+saCl`$h9CxJ*X;$=fwa2EHp(yywg?lr$K%~;Su*e}>z|}yf(+&wLXW2uDQ4VkDXGjff}R1Bv}CMgol?g|-pmwEVOxc+D{fct4a<9857RX2Q>RCxen}168Pr=YIlB7H6Kr?|4KY7ZTEOd7;njoHrkTZ}rE&NSP)tUxWLdWX8${uLUtHgSlP#kPowLpI4J*rgjY2IRE2({}3~S;pice?}IhqCgG-;z;Va2erLnLr~l8DwFrY5c`;cILpy}*rL?C?gfuA255h3X682ghAJud#rXkn-_SAs{$hn3ZR()L|rY!g-BKEQ>M%{>XI!_z2P^5Ods~A!$SE5t<-Iopv1bhA=w#X5Hi0HmoWTHOYt^aRb@(WIR(-+D*x@kBcX$;Zq=%ZtJWQUSv0hXXK76H=i7PC{0xp-6&0=c932E8(Sc}q%b^EgK8$5qiT?MRSaRP(w?689pB?73QXN7hD!yr<+Mv)2v(j`A!J#Hs@I7oNTwFVJa(C>Q>hxA2k6AFk$pDjGPJfr`(oMLwzF_$;ZR%G|Nc%mVM(o1j&13zVY;7S)tfg%)Cs_{Cg%5@$>#%S{#OH5|J6A_F>ps7t7$STk@E<}R8j*3x7w=YF3-ZHTWUe{fC)py)%Prqf=GT%rZ^F51p|DmtSitZ&D)*1%Wt$6EDF{9bg1emvA`pr6nq4t;EoKJvq(I#jn+v74JwAY-c7*gwPiVaf}*)xL!|t=vbkLi#2KKW9|6~{Uu9*ChT@Ej)t#_CIf7hxiRl8TL5*N%Kj~?&RJyp>Z}l^nQwOrg0X<(rp1uT^wW(Qo3DNc{%=)VO8K^TKTWQJKFBvt0W3)DiuaW)AsMA?^puqBrvz_>!^2)9d%t~#v9<{&kWO0J+K1lAaz%Y*Dl@2C^eld)L{_YuuSqk`2G>qu(k&T{!#Or8T<SJnSR{J36sl__4<2yvkSv89nK+3&J-&_DdSlLJS1swnI;4^fL;Q|VX$1AcXJs$En70NT&M_J=fcJk-2M(erP@4-@ZaqnB1RQ1Ds9WlQQANApes(BZ>P_iVbt(AI_siH_iY`EA9JAQfoh<2qdoP1laXvdLGfNADz1EayjFX6hf-<54){NG(Qp;cU0PC}A9H^BilNao;gFKaJy;&1{=hSGfGlogJER3zGaEfbwftla?LLg62+P^AhP;VSJM85sWfHBK`ou12P|jP%1#qat=W%*s*iE)O#?H2`5g0g%@M&8pRH5XG*E)_#QA5pcs5^95{jY3GL7NM`6Y=si+xWU@RHtW5%)M7LS9P(m5>5=U`D08MFV)>H$~`--(nlYT_ZY6IXQNlWeH5dlIXA@UY++B2=Dq-Q#5weD<X&~Ok|P{(zkM5@}(d#gRe%x<%_sD!^GRa^9heu9wArc}D#nSE+~X_Rmjn=dv};SHqhhU&2t+@_z|t(7Y!3@D&CPjmXn*+1f}b-AaOuaNJB?YPx<OY~u1fofs5$l5*&GvYZI)wC+0hV$V@Pk4E&Bj=fz=$K+O4wnjvEl=ZGa&kl~WOGeIE~CpKHnsC?j1T@&r0pq}`_tt!32TC5L)wW;W=KTWMR<~iq`IvRwR+&QsIAA7<-(rRVRgki;9Bv<@#*Hq9*_FC2Coo4=GW#JfOcc;abYFX)b70wT*BzHr@p?2VPL3m3C!SNn-#JwyaDUzYY>Lr@v@)1B9i8Ds`Eo0iuf)>NGfH>Z~>u&70%EmAghgYvUVaXKw4~KQfN|~n&l2ESPk-a9w{o0N05YVlKf_t99jW_B&sfe$ZS;#vnW34G&U5d4cC+oZUX^&TFFj<vl`Q*$7X*5vq!Q`YWKKWDU7+lumlI(GgV`eE-uUjcXw0xgV(j_VD<rl;N*SLDMo}{W?`<sA<Yh?Q>hKUwN<NLDHs!iW`<I4*d0vt8(x1xb`r}^9m7PC^6l0zqSw)3;4eEILeR`TFZ4M6;i~AS8=B{`7=D3W^Vk6S<}ge>_l1QlB<JlfWRN|`HE$L=tuRm4&G<>s<H+XQe&dW1Oh30o{mi<Y`Ta|QcpM#PSMzlCTk!NFvrE!{ZBr99KLe%19@;0Oay9yQ4%QXYtyi%j*s0j=Ll7wF+|qi44Gt;Lest-Pf`9|!j&71O2n7{P=SufbbM~MF;SSwn<_yy$EWlHM@UehE3kYGoYP<&`y*J|7o5%7%8;=1-Nxj40ySi}bW<}!0NVC52@s)?AR}ZlglxT+TV2DZ-1f3_l@0%rF)4dg`To#T6c=JubQEd~e9=MSZD^RWX&yMkXU~>$<M2uZ%B7~Lehx?!(S6CUAV%hfLAPRU&3zV10*9%1o<{cGrlJceXb6^IHQ&VZHh|eJJu}i`k^d1Uuc>>D+5LB}6B1Q(}Gv!W(XHZ8)6~bahM9?Z}o;PHg#XACUqLmOOMa(T3J2<ttIfE~L)6)9S=x`W;mHz2=KXA1#A?_Ks#yer-V89H#vi8oUXMuVww5N+Vit|;>q-CeSylY*$M<<bOtb9yZ6={XI%uN*d(W~+Y+~!_5nzKg}Zd>0oypy~FFtA12$h+d;cJfa2n9y_0-BLUf;hqAX*1=(bFP}d!C<y9e=ITFTQWy&fn59Z)Y;!8XXjnmtU^kVm^Wl&(I<w<gRtn`O1k<+)J<7zS*b@tOWln)O(;v&}Z1M%w(3u4q<QrWuU5#CSCCNTJx?ib!rvP~u4^-qoz~Du}oy!$W*iixgT0~D-HOC~u8Pb3?sH+uXEmo_p_72}YL`Dma+M%{3;O+5BwI+KQ@D{?Gz>^qEEb4XcG_oh4qaBO@>X*u3;IfY_F$mtD=#)ye3{QdYp297?s{}<$eU7VPaEI0*#EHQ(Q2^#kLlM)u589|h{l|wQ5SFODzQx?CvKX4s)Ka96kF&gup{vpNQynZQL=~D4r{==KHYF6%ubc^z(c=f|)c1rpVam5rVc;4lz89a)aJeUvnv8_28FCR|p*0_NuXBBCzD&Ukj+k7mINfIv7w|w58uQDVPxJZ?qbs?$@_*QY|2vlMn;3sQFS(|YMxIxZ@;7Q!U+RQ%$_{-tP6)x8fD~<GY~lnZkI28tx6#7W-oJ*TOvYq)C~AgweG@aWdrF!k-eMFtezdL-lX_fO?R~T@=ak!0&a2_nP+U&vAb`>B9vP>rzBui)a55*Iy3vw5{u6>)m)Wk@w$2}b(yew=cEj(8VA%@X?s21#ULK3c1Qppkx<)&APX%a-Ym~GA`&eN6{6>EA+19~Amw+HpPMX~j*sDM!S3;>SM>wuWy`xgFCCGhYABgT`ssTDjsEMfvCk}J3oxi?j49;-^bynv*lP?1L;D@Ame1j6|bjt|+qA>Ct0)OM0g^A;&lLCBKwElW<>shy13vSE2BW{rQYL#52W+cS|#;N^iy&FNfxN7x*Vq3ynMtc{4RZu!rv$65geY~Rv!ojc>n4C)w=^sl@8U$ivyR}QTY;hD8+akB1mMz~Xk2N#ZGZbasSt0{MX%!Erb$l;0HcLlXBx!1IaF~bfI8<{Hw-*Sst$zmIC66Kd8he(rviM}_rkDlToq!d_Jq^=jsz{!t;4{An)0c<ZXs9kj!_bx)D&Lvkv*6fvs^<mxbPYn9ne|2ul7z%NYGekDEIh2mOeJ`MtnpmM@6v_b&5hMA2Z)}lXg0%F(C7mdfYoKb80~fS;L*EFEzj6v4Y7lV9NUp?f~j=`IgZY@DO4|vR?Om$c2rWh()%!LM+>}Bv?ZE8vnI%*6bI$fQm%LvOtEH`xe=HE*G=P#CQM!$LOG#YT#fHcCgd^;MA`Mm5Ro5$X|B0SKb;1;f}1nSvGMn0c_ddZ>y1p)PGvxph<lTjffvUVD-7rQSwMtcr-sQ2BV6HpQn{;^V~vXkF^u;?tg}LcmAxG}F06h_qzjbF8iswo$;hHLilN>ggVp!(eD^+X7SJfFh#pWj^baV>h2*bG+3p9-@CT8&l4-bagSZ&DM0jd2Ry6;04}-d3V0glkwrZG;P?n}fMipnrJ)I+=P>h@EJnxFOXBzO0s)^;;?Xsa=i4YlhG0t(2I{Z1vqiXM3ad|=n;xZ#R;<RyKROItuR~Jx&d~65F+~f;yD7c~QEArr)!pvpkDVCdC<zXsTMIhH3Q&=lH{xy1`6kL->70d1f*L1(>Y+H<n_d@v=d!44)L>+WJH3!A00%M-Yg)`@9pakrx1w-O^IiVI%zUTKzBV%^8sb)gUASy?`R(bQ$i63x>i2H|$tVd3m?C5na9S=Z8s--Q5%oreT>PqVfIHU+7=5(#q`Bd(fB2JsB=Hdb)ekJG}RLbaI8*I_c73)+aU#b^YC#Ogzyc2<$Wc;n4)c^UPxtGLKRUw)4Jy|h<n&RhkrAo$`Al1PWWhap*JIS%dfn-D{v+$G6jZjw)dSDa@P^Mt-42*DM)WP+J1X{_rZJ4UL7=0Md1hb7l5iQqA)vt%(@Nv;5kg;~u!%8etgqA8Ds4HSJLqiY06seu^6@-Hcr?InOB{Qq?RYKMH1!OU`!?y^J*eJ5{Mls1qQQmLr?pp=~0~kDx%Ye*5%OEqtZ(R$9ibFLhG8A?*N8S*#UtWbRV02&`BKL=c+hM6xfWJjDo&y^ngygyBpu!|AzW&b7i&g^bpi&_~G{ow_hwv*pw!9pCsTbqs3)h^uEQC$+n_iQ&Q_cw{*a5kzA!TmBU9uA51b?MOAF)+Ijr4$Flz@%iP;2OxAlq`HHM{`9BeV<87B)iFN2;O!;Jp>BA=Wt7P(U9QcFCH*HvP|VDxcvR)S+$H*D$$lUFFcs=iR}t-t{(HfMp)YxWlFOJ$-0R4Bo-7akbod*_jOxt*MacArp5%il7gziEhrhA<>$}({=zt3@#W<AH)^a0m$gkY)1>{D&)CE9SImW6ghNp7i5!i0jyKL&1`6xjx9-MUINa9G>;tGu83BZg9fn^!ct^Na~r5~IHIVTxh9LY5VoE;oIm^`{!OXGKm&B>FQ^PuTxR0xsianR*UD^Ug>TE86QG}4yPt8Y4O)kN1XGrwd5d}b3RLPcP@<a`tOp)hftA?_P`{}{ZSx&qQ4co@z8rdTOBi`tv$N^nQ#D8<rXZl$h~NxdteePSQi0Ahk;LwWnU|C1vexc!Op>`J>J4)o4=n&Z3Aj3*swUr71keTcsAWVewqL#v4c)9e%^30GSo<x$sc^YH=QxAVtM(Ei=<<_iiECK;W?{a6+oRCNhcOQ2*W(UMv^bMuoOmq*o0w{3@In94&GHPkD!QSeK9XI-Mxf+$FfJy2?w}i-t&kAdEEy++SfOPve=*LGl$z5lc;xeNNEJ%c&-7(p_O|(~^wRjKkYqK9B%uAHHr$(E0%XIi#DQIsHSsc6O|!DL;PLgDp$W{J=c%a$Y~?_`!m%|?Mgc+p_Q|^EtLO|im7#lkVp!x=6(#E46Ve6V4A4oKINnv^p0Af3lw3GW!5Q}+fklP?Le@wO(ub-Z5I;i>i`B4)ccx)tK0~#}?>=7zoc)Avc_&y%mZDIdWml|$%DIi`87~7}FkCFjhh*^M{w-ijn%z#l8HIzH;~pNv1yFXbb)F?n*W-h2{X^tNivr9-DCcA++p62#3Qqp+%(#I?)exbACi~`+)L(lMG*S$<6B_L0fHaJH>XF)^l*5f%JRsD8eY$=ceDP%#$+xvHhE#|cm>i7T6-GI8<Cpl+3$w^IW&XcQoC+`)Zkgxdp4^98e00zaf~2&v-9Hh;n0`{Q*BYocqH{IaxZvmcTt7^phwh>|yAd-OE;_b&BI3QI*S~NSoMt#yo;j-V-NJ--!$vgL&hQAi2}{Io*Y-<ZwO-w>!uT+(fn~YKzN;pM9cz>w7)V#-_!fATn||dKWER(})?Ul0?da*O5K;U=*SsMjtYi-;wfXwl^4qziI?{7M8VRPMH15i1E-?C-tylPNw4|P)iY)MX$M&nVYoN8K*n}Z^#F&iZ%Tc#eymy-nKZ+&5yV&nA7I=YYQif}>TiB6ItTSz`B4}5_o&v*~0}HoH52T2Rl=u_7zzq*~hZncec6ClGQ>Fj|jXF02$FVzv8QMr*hjwZJ^fi}Om}PV_W{4T2fu63F1SS*O@+EY7-2x6ftQ{<llum~!P`0vas<<F`I|n@Q_rEhY@O-q6r{G0#jx*8y&fN1~8M&F)2%7oGJZX`irE#KF(#Qv9HTS<>-}q|*N+V;~s^FV}+<(4+{bv}W3jRX>&go0j2IB-_95JRCRpy5Q9~$-L@#*}^Ncw>_LVn8bNI>igoTKQt_dOr-&t0vA!ZT*9n_zL%P!>}bE1CTXM)q!<!1?`9ImidCA-f{YDq0$RSr0*l=O=u{Ck%7ZQs<zCMwRyKWDS{JRpc1js&v=rA<y;iAtHeYG32zGRN*iU_dAN*PQkSs!A7t$iL}qKv+fHVP)2B_ytmz_1oQR934^8xV0%<45Re=#K%_zVA8Hw*GQ=;rF2)tPOFKO^_Y)1&F+ICD7C|wgtJTbtmubRs;F1pOm%;Xj+ckrCW(uDH1(KKJUV+ru6syE;B$rzN0eGq{<Q~rGl(M6bm(Fhr&{v%ZY;5{lhjWryX?{BlU@{;eS%8~;>GVB>`#AScC%_#~@z%woz*e8v?aMR?koXZj0Q#lCL0B0EFcN(Q&B@9RO)z39XD}UFZGZW=Oo=II&0?8U!nfS>yDg7r_Bij==MX^A&=0`x1$zvNXF%v_mb&brd*F4jl?-}7Al+wSuQu_2h96xfQ@;WT1SZ((7iLBJ%resT6(WeVLN4K1-}zZdKdPBpnHy`Bqw>ck1Zp!O&~HmLmb%PTv6aTcSy)wYq<+jX#``a!Rv5CZ_M@g(&Sn+@9`CeXUTn*DBvRMspk9}v6ie3ncv&Hr`P_NmzXWWE>Puyo;?O6n(L$@D+s81iSYZeB-A+#iiPl3DFw^lcYm63#lKN(!n?AU}nf)2|QI%a=x@;IDGq`f#1X&)saVi)Wk?k=wFxvqp0W{&_PmBb`<rA*dMA0y3Gs<@bn(HbogqV1%lpmi(y2w7U;*4WiWwV%+1u~%Wv=yUM9GflHuOJn|pvXpL&=L7fN!@CYj8=n{W^j5n<h|0iM#<)N_zSH(JGwTXS$oKYuOZ7>Uf+)Sx$?~~w6EIRXjH@@^!|r^4HaXF*_g?i&PbI_<0-w?m;2_MlVFHQg|esZK-o)s8YAR8#2nV~!m2iodNp0;T56;dy&EY#adFW!hrd&%k`LKBEkEY#fAxSs_do%slq#PdpCF%p$TaXCeg7qJ&OisyP^59rhR%xn9-K>)Ino>qL0{AH)*4GPcDQWVf2<swHzRUDXt_YmeEiqTLB9zG_rR>%=Mm@y@V%?})eE23u{*E-gNu?Mw8Y8}*QY)cD5frFCS?zX|Nfh-#;Qa_&H5coes6G2aQV)tnF;m{y-js8)MbfIz^)ng!GN5N<N)}bcOXqVFWGeMP}W#Sym%Ce-<BgK`_FujqhwJJ496p)sX1pq=L|};O9bI?b)!OZ#_;&<!66jDM<Y#I4AhNWOs{0B#)Qj{fzA3#-VmF+uf<a@m2pMoZKuc@E^vurTx|6kW1fe_prA}(eSHInY{94b`XxQU9cB5aZMnm-fGNo`@#S?~fuHjgGeD%KXl<t~qH~OOnGF*RcYnY$<f(R`gmm$N1E4XUe0ylfda!k57?iMo=5bg-9Z}ksj0aX4%^h3mNgnZ17tJlq{?a88<bqNdw&ye_3%&bijSZtEi0`C(`P`D7>Org<9Yu&mDNJC08eQ!pOiG;!O>>v|WMZ`k_#G47^xCUARcksHjngxOjV9z&eLc*jP6+K%__U5(NKm3tmRD}zyE~ia41e^76AjI+3^Hgo&VW0_Vr=$q^9bz+Ws7XS&$1;NP3wzlc=(kZ8OOTKP}d;Pn>H(<iAz3Nb}z}F5?fwKS8v$%z@oy|I8d&f=9+!}?-7lZ(fheMtAY8Ak@&Cjd#Tb{ieeQJ)K01;Ma8+}QKu&iFX51w;qfT=Z4tYfP|2+u9y8_$K-N}g{;%MIN|S$^A}Y@tSYESZXI~EE0DsmhP0;KN<>7=?-|!RHfxaJ2Xl#IA1Xls7vMnnKj)C!QPL~wrgxqCcxofC%P_r4kT!>~7Kyxs(%A|34mQVhTTf+z77ohXE_H)w`D!c@Qr|GT>PfF!z8n2w*$_CJuM;zogn=d^+84tftaNE?s|JU1A<)JhdW{P-nBTmYYQ8+d!*<T)gnpMfI*2tM~9k9R4e0LyW)Pvx?FlTb9BC|V^tw8;%fi(*c*vS1+rTBgt8!#861mfn!Im?}E0(S?fbwx6Xgzg_{DozeC#CFHhocfNYo;Lq3aI_8K^o|rJ)byT6M_LJp<(ZY?)I;%ouCeD?Ara?rp+bJK+*aPnBSF$aN`2mlSVd=%YFNNRCxP-7)jjfaeG)*?D$qREIDq)KGy0e&{Y&WCg-@4+<0_BUS{OeekcHYxhd@qUH%K2+eIn^eG_2wFGuxj(lhj9x8vp^rnu~cbmNd=7%SEZ50h4jzNUl-&psBF2kpxFl=v>>FA3}9PHJK!{pr!!QT7F(PDIzEappd>onZdr6Fw-B!k<)?gZynokn>>I9zI5PSkO^<~oSD5R4NyjjK{!C6h{X827+`fFfSgB?G6cZGK1{LEf}vM|o3=b%dy2V?-M@akNny{{6jG#O8V+6uiR+e1C|mp9!y!M-D#8F;SXOx~yM1!Caz0AHH)?;pRPq=-f$X>Rr7UHduvQ#YE`ozfXe&eOgqj+V{^0V3rCdSrU%K~MY>5$KAC<k?d)!<lEB~MX9FYYk2qWO*ZGx8;KSx<~WF*F>3sGoQlb|a?GO7}eUS6X~Z-mX^QWPP{emd|G)DwAzUJQryV>{?|F=<~IHsX~3k=>WU<gDV5DNMLTDhr&!66T7AFwJ}yQQL#D#0&$>Q9|p`Tu7Lb>ui+f4y4Y*Vo;aKRF@n*)j;|bm$CP?f(s}ugV<gzbd)krN;&X{fUZJgK$wCCKn<%#{rgvGVii@uHDfy-UmWS;bkf_+eJJtBbK^GBMWO$pLTbwbQVIzC{hSRN-~M~XM!VDn?c|jCtXBly)D`Ip&6C#@Z~6v#*OA~&R|UKnlqxn<$~CBBxSym>h)tGt_WlzFiBi}Z;9+U3piFW?-6j%r4I|&cmjDk|%;u~wjR}9lX`WI<zuvyi?08pPgVx9Bj;c`*qIZl;M*Ct9L+B}?TJQh_XS>nhFRVlriE4ifh_y}GjFDpAB?tpm$_?w@HX_F~)E%IH@jp~FscfRm3Ki=Fmd7RtBwp`uwDLJ2N9NP7!avY}_WS6@A941PW$%&GXl43GyWkvE-vNx<0}!t|c4g#`79OPhO^?*oPLhpbGdyYj=#QS`iyS<y{!e<ucB}%0iNJCd%Hy65WBwdDFXN;1JZ0<72scWg>sviTW`x>2kI;Ao{qE`BArlL6O=sGcN8Z!?9*eU4rO`bRGr9p>=_nNjmLY=(hLi>0j7lZDJM#cyZ*i=qPdeu)7BE<w3Lxq1!y%SfvOY-;-TfB2;>ZxU{r~zDbyo|SdJS;#%KO7*V@e7V8?LkZ8{4(E&Ut%AW28_qRyud4`cNtyMx9i9XcL2!1QXf*-XZeem2VfFq)K+N;sX*yM%1o?Ts7Cpz&O037LKivZ`DE5k-IGBNrhDfpf4J$cdt8d17kI0SJN5EV?F_9#5{iY43&03?vCIp`!b~MAP};i;`f~}WifaeNC-7yvhT7`xMs8&kNY*)T^n2Ki{P7rm|ggD0fg5jKd4O>O=ukmARdluYsGeq{iydYd*VDZm*B6&@bW;1Jos@IE(9+8-ru}p2WIVd;UOi069}gLU9rc&*ka!{MiV!pD|wJY=qO!rK;WQXjql5TH?yqJLr?TmbRfD?joS=n)?ptdM7P$eto6mY-ZFGEe0U&h_Hp<2d9h2)FP%yaKpungTp~Sm!s!>C<08r@lB4Jl>9#YX&HsRGqTFV^t-<I%5)Lw?_|d$b(zAC6pU@e;lEZH)C-^O_$L2Br5`>A0$(oTH;S$iM*T{UOf_uev(ftigaLd@O$us;fuu_azn8GQT5|6qTRF5oRn0YYl5J{FE(9tdWQPKtb93Qc>UDX%%xWWKC;}sAp%ZXAti=E<=!LLuj>Hn+d)*-=rMFY70`VF%JT!I)T?+Hsa!!1q+hzjhRAv6e23t)w=1sPo-LM*D)Lby7Gz!FoAoEx29nh$wrV_SGj0kIkFX0duhv}St}h3zQ|nRK<Z9x%v+HkuBgNiaG{K6{nTeY?T3hkhD2$)`qylO0N-n(#miLz%yCu75$O5kj5e8JAlyMCt>2W>)UsxgufhxeP9HTgz}8pT=CnripMXAPf30FHO10Z5pJX18Rlxx6yOeFGxv9nCpEROd}~+xl$u1Q8yV?EeHmfsj*lDWb<jzj5HhbMy=YvR;F@y7_?C8S=FGRiB<zszE_$<y6Q38>mwFzQ4dpr<5&3&*D(<v(^q{;DW!}IK`UGn&v~aJ*tuo~WCRg*Bl-q&mk{$3aFetcc<lbo?P%H*e8;LE8!!sw#kJd;fJ{=N3O&wFtn59Qj75ChFP>2#l(ZmeS}CZ|K@yqzi^TNuP~_bbRQh+r+yI-}-h%aI{+8$U9#&+!HG_7F3aHPYPAcs7u&`pYr^LG)XblcvyXp9nhSVXa^oZD;gWrMgDmE}End%i4O<*OP935ZVdQA^DhGb<ka#<jh^9ZVfuvZ8vyFkaDexONLoZ_0$lI5ppL1Yb~9au~=_;lFzO~a?2355-ymAwtl3RVhxgTK~DI&=?&)8MAGaj?!L5=`fFXO7>F=`E}RW_<Ar>JIgH_cLHeaT}b(Q>UO<2b9ge?czv>HoQJq6I<AvV4%}mlvS!rdMe9eoL@<43Q%`tqCmaDAaCCNjPKJJ-$!I1Mo7&^V|?Y46IM7X<6?AZ0f1>x^_h|`w|O9b<BeIs@)>*7#SDHApV@|APE!6@_Ha%NXedJ{i1aGTR>~T;j0G6nAz+t)SXG0}PzFEwxqF49nz1-$b7%JmSwvP4#QJCttmSa}N3Ku8c34F1Frho*iNm@LamoTs%j__ql@k5omgLPMjgDp2CrIWrLGb5Nc(VjXYEaksC=3}c8DTR7RGnUA%xXw)j_^67sX3`NjBBDiPdg7~`f{5l0#)Pkuifs19xBi`lS-Wp|NqdY$C@3xtvLSfe@Sapr$o#WM^mS6k6hZ^&ZJ*+DLw~V`_*Lidek!C=cKjThjA2zb8_PW@7vs9Ctlhbu@Dkk?W2Cd?3+YJ60mqEA1|0ajHas`%Dh0;fKZMuuwh`J{ldV+TEl}1H!`~1W^>F&o@pa<Xc;HJXqU3QFr%n<;AvV(&Z}TXQX`&gU5_>dl_!e~i!Nh$kT{2xI5~C~nf;@Ani_!+X}~U$pA8Dd40boUwEd|XCs{&ACNaQKEr`+Qj)|6@DOYp@RQVmKhQ|Fj!OWQIr-%V)bGHY~W^NFHfj`88&GUSo+|^rT2SF7=(OlrFpGomakpvuVuy_@W)w=F3-SE6eGdrLP(#iX_V<R{p-Q6BfgO^=$mp{6AN%t^y<c11`HQeO)E!1Y+QI7<WprLvyfD@-XbM!(oC3%IpjT!ZT5E)k&?p<|2)xLBG>M&8)BjZP<u%zZ|(hxVTg#=>ok%CdP8{*SSqr@~{shy}zR?%^z7q97OHz$el>9OOl_@bHhkQ4zz4f=ji`Nul}!*aJHz)go}M3SJWad0SUU#~z0Ifv-2l`d5!D2-~ws^%TwuxIXhteOIEB%Nl=0XlQ+b_a$Y`82M{0gS(2L-H1wWcvhZ!nkE_9o_A8ojNKrdSDdagmr^-61FNBMBQ(D;C8h|l@bO(jCeUgOmn5?)!;uesLqiV6D)T|Pa1K%&tf2)IrSF!H=eY-7@FC}2ycNUT3;8ez`WJCT4hp?k!w6);FH#%BVlb5;&Lf%hf2nSq7JqX#3qoTi*kWz>GvYz9udv=KqwH|6xcjvANA0c7EHI9ogvHIV9=Bz9y@3(uHi6{qG(8B!WdiYb%TBB1hq)sszp7f%-dBK2o!lsuH%5RydUYyp-rYygAY|E5LnV12FTm@I_jD9%!kkfay$AR3rk&)vHDa}Pu;goB{lr&YfeT!J*c~?o>EFY{>-YELR%KGY8$RrUCg}5hF)R%?1mRYQ@n*HV)8oLO*oW}q7ZirWZ(=yMDYwlUp5vQ&8s**Wx@gxMd7WJ>>1~ohb(78FHAU^E}3P9L(}gVX)o#`;X_I1ULPW)v@h_@k%UYJm9UWcg~Xw40SQp(c!d$Zc)5SMFqi`6PgFa+$TE14qQEv$ns{1k=ac^7Pl`jRr@VJ$9@4^qOTDWEns5DXU<xOABHzQf&2f$pg9+Vyv-J(UXJls`oTm)K!|TiRWu>r;03(in?dF01GzAq=5s~s?JjN7?ekg;X3z}q*Hf5)dj86+Vf!!0{1UuSw-J=2v^AoJ)`1D%-3|1;g4c}W8mm&Rn=~%y<axU<=PfDC#6>>33orXYMVC$<^%sX_6fwv7K@|xeCNit{w*Ps6l=GBI9RcH1SA2U(Grh5wo_n|L6n%=3vdPvKeG6yOAHvoaEqF`25)HnQHDB*R2l3e^W$aD5+uyfsIvYO~EieU$9Bl|XGgv$bESB|A(u-WP!M?0$cGBAA6(#~+iafBguPXL@f9cvNX63rWs`%R3tz~IDs&4s)PJ5HEgrq1F`Wn8HnXTW{|YO7XbMPDpOvrX!&`c{_Y*K0Gyg6(f*LJN>TzP#6j8Yr!DPvfW8e|S0KpMx}n-Hho8e(6G`*|Jsc6tEjH^ej+SmubcmO?QfFMQ#k!nUR(9n}-3CP`a2M1g<8SU7pEdsk!1=c&*zo-TW(Jh*9`@V;9=-{-{qcBg;4-!kTO97$U?oSLFEIOl~16R64j@dqGLnqKW(Ha|DC1s0&v7HzZU9Ea<J6+oPQw1owj-T%7zJxZe8^sOG|h5Gv)=vYuChPjz;r;v1@#F!LWY%4iiP#*EnoZ9U;)rC+nDG+1M0odnaLGVbvbUEo7t63C7koDBvj+yl*uf~16QgTFs+Cr@1o&9`BstzW^`;dSSr>Ik4b{Cd#_O-I)UFS&X$Df|A|=$hFt&Qu<-*3bk?31b{v@_6FVt%Qg|mk(d?Nm0X1*cYUDS}uw8099_d{8zY3_)rVqq?5tmM(jw5AjLL>0|=9uWWrVL;r)u4fqiKc{D*K^Q?oq-miZNdIc<oYxrT$D6B5nZV-F+pelSECz5a5z{E%$a2vPlt_H+$Hyr%h*$-gwF#i5-X>IaZ=+o-YD5f?PqJJwf{#XEUAp~y=R`&&y(RV0jh5*1u|H*XdVa8llAPn|v@IncaQb759^)cZ8|GqQ7hlgO_Oj;9DP^u{eE%!xghIwD6ARgO;?HB@3j6Yd(9hUR`Hh`JfZ?kpRw&Q@$Egm=OYHFt{#n&twPFx>|C6Yzp2&eK?EE;ag$miupPZ1f*9n&%HhR<rdI-u<4rbM3cBKs<n5kNU%YnAeH$>L--OB}OR2Mk#($;tpOcPqI7st7;orkP%X)C^4M@mxC@N%oOkl8wu(nn<3csC#LrV%z{OyNW`f)M`fIk<quq_o6ucuF(j0Rox^DL#oV*Ohu0oN9sZlRACt-(%oT|l@G#_s-L@;v?w`ti+QvxLnd4$VfziWP34(S?j2?wpL_i9)FHT~)00;sQ%O#?6lH5r+vq$dO>VE7#T<)h_>!5m)T^Ejujj^C7rUKD5BoQ4d18pFz?EX*z$XwBLFyxQxi?t__j&@q~>TnKOY*E1`SaSl`W_Y@rMb>Uk8cLUVS`x9lpoE5Xjr|{($wI<8xHS%CmoaQsS&<|>MG~33>qj;OuORr>7<7#&$iT*g;?MpdEdzoD&~vvZt(j5)Nqj^$pkHRWsISF9;5St-kCwL_TXm$<QGcS~%9cWuk~SwYKXPuUJ;h(;udG8{Ar8`aYwK%%qr$OV`paxWE=E4bmN|}!6(~^uGJHK=C?jmt!?;7TWNr$mf^q?ODj+VRP+?Mk+<+AD$3gB&B(%FHT}Mj(=FNCk@DKpf>-=iWB%j;}6C{Y$sEZ9v0lvWZlGzNaHF`DD!s8sPO?8Bd5=cp~dR%89N9-x2qMcnzZt|V(Q<JDvd&iXFK%t`*{$i((h_paqDozKr$eJFJ8JPL5d9N2z_Bzjkcm6wik^~p)CJ$}N)I^01=G`s-ZgSL7${+5QqE$97EQi`sex5a=GcAB7MkUAzl%CTAjsIdW7*(W0gt6kHiXmVa@F#W|m%H!njdUHtWHGGycSqu~uwksUZ6Ff?D+sCuQv>Z}Sjhz*Vw5seQw)L=M6a@96pfBUCJ8s_o-kPo-Nx1v>0BW$fn!7ni)I~VZ&tQe9m*Tkt*==tc3Vh-C%i2H9_4O!r%bQssu=O|$2%|DRq{vzP<FNqFJNLAOzzQ$w(eJx#0YKUbMi>8R+&o`5IM^bHJ-gi9?F}S&qf|FK=t9(?8qjfn2!$TJ*6(T6Xg@jzYfDkYRZuorkmQI<MPIN14TfFxG#F8V~Tgnwr&wzXZySqmhDGj1~1iK)!E8+){Y=T9JNg%1*PCqyx`(cfya4N{+qg$XKEIXRWxPo?*yp1P%IS-{+SCaZX@S!L{Xaie}Wty#snivlpUwkA2*AboZtn|nOVqdAf@8Gr=Yh+BHczJ&9`4bcK9rYHtKWmh5FPTjhGCU-(JYBR}!9{_)`&W+O%;x|FpfupgV|e0O^cHpOr%^e7*KAclBte1Sk$5-mI(%8pL49LrTb|8=LDYFna6_E!mbv{2_z-13`ENz3V}x0}aw7>6v2>ANYSTfR?7#IcfBdUtB|Uk~K~Y8|7#3{iA@tn*^hvG%V4eR-@TI@yF$&NNrDb@YIn*B3RB->q_^}Jn=pdJ5Mo55(A`(>43KipJLuW?@<56-@4TTV$EH511^O58YPt1Yo?5+Pa1S<a-Tr9VXF9l=>pvDqGv9!+nNr-2JxSaX&yk?AsM>;Cnvqez74udv7@9M@C-MV$|K(a4Rm<#?m3o1Jg*$l9u=*$lvsyl$<VE5ERmq74Q`H>M+swR&`(|e8v@J@^U?(0+vM%%)6rEdogj?_8x>F}B&+D)HbVoL#ro0muBYjp&P)Yn1jfngYXU~YM9OP!Z+nfQ7trA_nLT$L>+FBtt?jl|)!%jTg3Z(R09@+%`u5=l6#j?yoeb?EHxhavb~?JVZ=_&>=3JO3eKbO-3i*ns40+JVZq<ncI{~ya5F!vXWb-Hf=1lZtLgGS2Ahkn$9I-3ysjl4YupD2-;L>rn?!gpue#PKdzp4^?@$$kwcLv%RL#d*1;U;orXP|nM8nv9Tp)k4RUzfSutkyi>CkeuXD1AOHEj0oUQhF_p4}$VWk{NrZ)JV66UU`a!nAF%jiAUt*fwIy-t2ZPAy|M(Q_BBEsI6(^w{5b0-YN76@Ww^@N(y?M5&@~cUILJjb%(m&YUSqmHf0*Z<YIQv>&yDa#plvl<!4fE8vY=+xj-^H^XG-gq5Y+db?;?7x#vCenVrO#**2ucxiAs#3q{HaUH#)Kis`lDJ^hC5sN$Zz0cW|V_-Ebm{{%1u%^_e`0PMi$l{;W=7uD&#7)LZIfG^pF%S8~CLv}h>jW0|{)TdJ}ArTTGHyW{XiHt&Jw*SjZoB@8+P0A9kc0V<=hvORMA3Eh%(&YwWXmvie#0xNp;0n|c$Ri<%(-#NR-oUuWa42(sfF>%0Cc2;ZoAON=gDfA0uADHAVptp@aXIZdQMW0R)Hd(P}YzqGhXH259ehk&uNyEMNZ7!A;Ob=Qm2R=zACO6#_<Af992@ZxtD_rR<=0tF)i!=!A^{R^JBoA0SWD6)PxhTB`eEF0*Oc39o(5MH`)de8!jvGKOpDPv?amb<vU^ni3_4&>2p7WQT-n;KSUdSs89^0rYBOTc2$5uo;k7th7d{1n2xjv{Tu==srJAHS*)mXn9-la2-eBI-Zq=pTQLKi?4Pib*NFRsCsq&!UvDT=+@+;=1BrXv}CkLQr+`xvQFnhrAhLw1vShcD;&a>`}ue*lnwmBH!zoEQB?c;Vc%56(`wzs_V~O%d1<R7*;P2z9u~nLl(^9p`+n#UAK=g<tnBv<1CooT`E7G5eW3;<82@OG}6*Ah0gV!-!owV6x37Jg_$khzxvS!?tQ3MHH|q5?-E+bhMo=1gRhs#x^tfcCgSaiL~bw*9&Lgimprp%kjue?J&h=$QWJAgym;BGMHc;G`Qk2mE_>HKX`}be%&pgy&qJ|@1#A6r?US&wr{4nX#(DUkKSICd(Vr=&U>-?U=^<X(gHWeU~uX9$wv9B1@^q)bTQ%R<nXg);?wC=YHm=e*uN*Iw)pMWA^4SJX!C!d9tjNP)w>+U$RqugHW9=D<|0~>G;;%LmS8M%7)+HGELcgZ*nXGyelafA`AFS1+TsI4#&APC3sTne(4fk6rYl1(c-+eLkA0(xjY5eG(qDfk0Hmt29zza5%@Wr!)VH^pn8ZmnrgF0LtFXyGyYItbEgR#FrmbQHpSTsljF+;jU0yMN(f)Q;OKmLZIM#N@xs0!2ASaslO8UBuB4AVtf0qY(j&F?JKCXHd+eV&%t5^+y4c?-o9fSjQr6@ScbqFB8J#h}OE@t^wa?DSYy#?u47!Nyd6J$~$F|}y)FhxHLycMhaY}x(NV*jiHJ2Cp?Lz{MaW;W8l-;Qj%%5D>+W1x=CZtx`5^$(+>P>)9Qjqw;UqODrb(Dg@WPm>C$li$__qN^?zcY*383i*IVQ6PJUM-f%i+$>EKryF&Of3-@cNb0xiCA>zhOmDNT@|Sdlb;9p<Vje^mBIV01P*=Mc=~_ewTFAEJyb@|h0~?H8!9t!<8xQz46I19bVFXtYCWwfOCV^B9oT}%8Xf`u`Kiac324aAZ8uV}ZDE1f(fw0lcer7HSh+s+A@%g|myswo8JgmQ8-~o{Lxm&Ed6|g@>Z#S7aBw1;ZfGHJF3s804oFo0P1WwD3LS$<f=kJ}0ozzzp`uOEaORb@Uf)XRNfCW?Dx<e>usItjD3XC~0K*rrzwuRjojS0S8C!JSzQ3I}^rVV@xe5+TnxjH8Lk30?U_Ip|<cf^%I0Z-(y#Xw+R+F#X@m`_l=NVi2fyymFA-2qyi+Hh_}8E*;upa4MEV)#?xD2-K`LzqunkBqZom}}m?s-8<Sh>Qla@)z<Y8jprNkVn|^PGJ8eaJtnS>^OsW9Y2p&wSUO2Ah@4oLBPv}=oSq(&Qy(4tV6?B+B*8C_a7RJEXZIu_#O^nw&PKJ&%4qvolkHDOkHpgvVdgj>jdmJ>@Zb1!UndiV;{j)-4o7I1Qby-36ENsY6=zmZC2#xb40o4jMMjQ5w7ZpJeE8tW3F)M01IKGI*s@P`$MfYYwQmWl2>F<_){=lurWtP*%!6RhzrmB_yVYlE1kVQ*R}D1na)Dlzt$6c`Y|k&^atODI*x*~V?xLXGN@lCSJl%+AYw$GL0zT+{<P9TJL1UBQzPAXMT=BU)?j7K0<E~!`%wTD0i^4V>3W}l_j_-8coehbm;)lD<JAXWBpOw4$6B)shQ`GzHX&mKHcRGGS{86qf8wPwq#%I}yWJR430Wd|CR|yv3QTZrDHwCia2EOiJhbJQ5Hfj-osc%w1UbO;t$hA=|GfWn0US_9uPUIj%Eu#~xD`?U;+D&`C0I*N2pS;fPZh7|7?utY-0<k4)&|&8avlsyxt4a!%Il_7x1MYy*&0B&L#KDWhN6jt3SCfeHC1#B8D#|wp*>P+L=L$lG!=Ae_d=a-Fd{Z|K|jDd;_TwP7H1ex=FPe|z5q_o{AbBkST@ZD6*Z-V@ClUe%wldkR1D$TS*C)dFm4Z^fV0JLd%i32gadw{H00a|gX}ru+=SV%w;5kC*5Kg)^jtU<dr9#x1u4#x`wB1IK4k>69Rwv$R!kvckJVCDJZ$Ua;7U!NhC=~`)<qzUVm@;qm~Fe&Hk$Oz#8`gG$^7}e*}+6cmk#YqSl`hA8tcGa{;gt=QqQAuYIE8%FQG)zYmJoQDGBGukduDd5HO()H)eYfAOlr7#!y)R5B3MaL#`waD|$sN6Z!$gm9U?C?2Ezlet?u2x4rUlSzrg17>cI$5hzxBb8(19j5P--ik}6HSxz)!ZMrq8-@q!7?0$Hdw<o|*W!MGsf)^R``jRB*pYO~54!Z#?xiZ5!(O(OoFy!m<a17mt6{k4aAP_itzZZV8@HxX}0%E%q2TWTIPCbaWXZju)y670q0%debXIkF;0ep|e7&UuNqpWW6RYa8Gq~rXZPF;iDMYP(DWLeU7QJ#Jgs~6E`3I1T;=FdO*<lLtmq@Hx>hS(I1hSUxIR#bD8j8Gp#Hg0-G^AaEHd&V_)1(&<yRIcZgE;w!xw=5;>Q;6(GV9z%i0=6e(*u5q`BTnzZaWFErmKpW9o0b_&a=yY^iPGEwzodlMXZluZx&@Kjn3j!|w+~#6tWD_CBBu<1f=ylk*Q<pLvo*2N8A9h~q^e8g2P^HH7F*rn(Z>8=`cWyO=6voNM`}sjK^dNzYX7D5%npj4N*15V0iTI?>?hDkRJUFjfX7Y#m?rlWL@APXJI+%|o)p2yGb&*xn8AW}0+7~Da^rf>SU%!SzAUQQIiu$Q0f4v3n7vL@{n}y4=(H=)CRY`SA+nrdh{c3u8en%pI*vIo9*|Kl<PjVk0b$U}_1HSIC>#e}mO1^_0e~YrtJ3{uhRn^hB%bgxV7ym3H4NxH2XK6$7L>Pm0^csh6(FmNUhVGe<GK6Zjs6pRAzkL3KyOwz+sMF|fDQqgE4FapEO?B#oMmLmRLjX=vVWkDa3I!o1Jsy(xbwkYKe}fGqKx2=Ow^a$4F4P_JgRr;OxB4O{atGTyE`R>53v-k9&~i%4hw#f2oD`~G@G!*tkLLzuTp<(ykRE6Obz*J^=cFYSm9I7L?HMjPtu!B60E=&`u7oyGF<&Imx>45L==ixus*;y?ed#VyB<YtfMU{eV9E%aOeH?J3p(hhP@9p@_dW6N<byApTH)hR_e_)u@cBrKf2xH8?3H&9NkyynxgR3DP_V{&LKv40IS(C_r0BUNHHb}Z{p8{CT<}$f<HR^*r7aur*-OeAao{x%>f%)NOU)PjBICpAnciAkGxY_4p%HCnB*<uSP}9uP0h=ro7Ndq(76MTYv3&IJZtHmV(J}#xxipjb$e`Cr*~I;(i_mfUrUE4G<w?93j9AScAMTl3IP#MyeJS=#mSlNZ+meC3F~*Ulb*6#0;aePGoE+dNd$^D2c+ori`GyYk4vq=5F%v?a0co8yr2F|_#??am4@pjZ7~gK5Kvgs;ft2YXBly|v1iG|JLRl9}x>Y-8qyO`%^jz|G7H?cSX(x<_%hvm{T&mu723lMb>G?;fwo?@DcB-*DSK$smbJiE!?6p5MQAbsr%rWHtaDDN&Q;S!YMG-2eG{M8MOr;K+YqyS_gr;bK%_?WnfO*1;p4(DlxU04)$#7DHuBN#5BQRjwG&v<vm3<ZzPzRqs`um`cc$~GCA)}8R9ov#UFxkrXlsqAeOc%PQO3=4_F5yyB?l{2O^J%`rzD8_ENa}liI22j6Gg)2mSf65JQ?7$?u{w_{ot$DU(+vf5;3zbHh~`tveaSP_?M*)ehmEL<P&nU^sE@ND85DTBJ2V;s``V^8);8xDL0S2>M0gQppqCZV7Nd9I4}p*=9*fa*O;%P#aWkEX4RW*uK^B9K6;UMze`GDdpXu8raR)hx7+SS;To9q{<~vj#^rEex%?C=Jf~g$Q5kN>QvgeH~iHbt)n&=5@|C?S>h>YWclDj?GGYdd5n#&ZD&#ptD%>8Mkhq7BnPNCB5kDzNhK5ML#LQWe0n<WBb1i|@0YC)8Z`1D4~p-7P{u^SZyCmsPh)jCWPQ#E~FMSn+raDz;;D4cUo{U~s9vKVi;Wi#`5Ij|Vd^z-2hqL9U-k#+SZs^uqM*T)OD5Su75YuIWI&0)88*bIYI9<PYxE!)z)Db=Gewdn()^C^s`YI<jr)EXAZ1M6c}3bJ5dQTc95W=jckyT;T*9nrb2hsT%YEyl^4{!5vKZ**OY-+^dl=0A0xdv>o{=C~<Uj|_A#3Kx>rt0h)%dj|vNkuP4Z_3=t;wvjBaq;LG1*2(V&ZVQp_3oWl!Jg`ndoq7;Re5b)iT7Ux0KKbu<oI!~6?9psEtfc0TQr6JY=SP?39}3JLCj6@57G+Gs1ZOC#Z*FG(x9o*R%OEl~jzESiNR29@mq>taJffhcjmBeUa59FeB{bk0qFPVzEdXo)PJxTIWC`JtjHy~h3S|+i%G8ozX0rU0+UgF#v450Azp`5x5+=)d6T-=S7G~q9_`@5{yhO%kspUd63yLv0|3Ui6HB|soh#NWNsuq~aCmSiEZ%pMbblvliIwf*|h_06W0MtgIweNSp6`I8$jwE|=o=%JhIJ2ty67pp=zm42*hdD96l@DCP14F&0Q4&7rV&J{-55Z6Xlo~u?_uw>^KIdwS_&G1)G<<`p)fN-)!@&Y#x!D$(K&BK5ay!gL62HW{nGDdSpU#Cia2UFFK)TY;a9+O4EV6rtV$XTG85(;xKx(F0VX{s1Y)eGJCzGZ-gt^wl+3s06)mfBa=#8K0ViEwrH#0??5(ra-vX-v}hPBRuz&MGec%O?VkQPW>43X2ZSKnH~D-55#&El$y#V4`w_D?tdtxwGukJT277H6?dY^ig|OQO&tq0#QD0PtUlTUT4;0BwBoIP~9Rw>X}C)24=%nQ71}V>8u*KzPeB2Z8A$!JGG>7J#4~`y!q5%%;CA4gsa9roKobc*_L9wBX1(seoiRa^t$`bB>U>0H93EVEDWIhk;7r4(2L=yd?zutl=W)hd(G@T)C9!JsjXnLM*`XC$bW{P6VjElDT#YAg@0k2*?0Prc&!4K0va|+}N)2Ses1mo0k#_6}J8(VKnf~HJn_($k{DsM0kr><R`r{kaa@b-zq6(2xz=n#uphuOWb(XOQNdF)NAQK4imEZgf{UFCqib+gxj-^2BIuedKa*x_y>&opve~)wMEd%W?)HnupP>rQo+E7u`e|A(^MtJhls5kx<YK7VA_Q^LJTU&wSrF|Za*Rn;5Djxm;S;@*0)2%YN7%?T;tb5^2Oz)^8BJRtgk4`GcvkE=>V}2F$>UX4y=K^&LXULa@x!iveS4a_Jfk(#%T#xUjXXp?mT-5(BB8X4+H&k9qXWOTA9;|rblTk5?~`1Iu<2!gSOqMsgZI4?8#S78i1yLFKMsLDSe{(o|;ogy(2p3$4$eC0b|S8hC(8}@Gmtv%EsYP68G;LlRiv!xqy;jkx&_Y@nK(5#J)0|pFNNeq8Nhh*XE`%_^~5@AlIB|{Tcr}o}g<-2(Zy)!Z64m@6O1G*DeoPnvblh9ut&|mA_|Z?Iqq4APm`Ifzge4mNbWhCJ>C@S^hOai??=jYdH}6aOwynu|9EEL@o(`k!0c?rL*`;r%hZAvRe=e;;3w~p?ngf9-=~u=LVrPKoB!wmj9g}5-o*>r|wN;dV4{B*?LyStTTi7s{jSq6IBe0o?4JLX`ye4wwC1r0Kb!9GAkX|w)^n`0Art(bDS-a`dOTsHuy+v5!6O;7nvOy{m__l0u6G>4+&q1{w_rmLpgo+IQ0RVNv%6BfE1qBMhGGqn=Ax{xZeX`6B|&R7rxnH;Mis#xln@s>CeDfZ<L0r-<WFRx9E>%ZCqh^@{lzk=59oZ*lFxCh2y`7IFI5LnB<7)O+CVa;vJwi1|BGKz1elnJ#MQt`=xrb7?wAL*fR8a*n`1yi4oFs7YJ75KZ_5NoLa=tK_XN;gE4PehGUZfYKnSn%1m2E6qixLKS(wRSO*wH3~t<+xMcZE3}{9W!^+x}%`kAWhW=q^n~NhE^AX+(s;%q<p*>y{ub?G6HW!tfJyvi>{*Gc39^S=e_zJs8m6@@C&5_Kp&5UTsOVyDi7i<6p38rQwqBX?32$^8?eruzC+CXj|&kI;n{l?frVA09|rMxOhLLwqq2pyItq~FZliw3ARsFA~OaYk0%B1ZENj%SG6WJ&QgdR<c#cDyAM47SG+rIZ6>;Q#PHhO_@=4u^A<l)p+L*MjJMu?~AGPEQNZWH`l<p!`^;5R?fDp?L^o$R;kF(*$+!nXtON@_Cav9a-jL!eIHE#jP$*Z0Xy!wz0<6<+Fvs*BF`n`Jo74`aD-hV$Qtk5i3-#&OC3|jPp$Mx-SK<Obq839G_5mCx}^L0E*c*ipqK=rF8b;Ev8K!aL{;SAa0_n=ONQXg(Akm--a+&>0%Pww3H4-?Pjmp0i-Hp+S#?J6ox3Dc(W4;RLrMKB51kpDR>9b%937uWYf{2UHsgyG=!iw*gp#4mv!TAT%ZSJWm>lq<q5Mo2YYf8?NS2pmE0ofG>;(u>SpWDY>o&ahiVn_%G>;}IZ?b!(dlG~h|#Yoio*R8z+u9H&@8B2k*$!{pg;_Hu}z0?AzD}?;;G|`3#zz)@=$urFltt^?Xq8ufMf7ipY@=fry9UXp<7}(;$O31U%Q)*G8LYq7hGUxb%yVP`J9MQ8iDaGV$nD=*x*=soXUbm-4eT-MCJ;WHbblPt%uUN(nY}b3WN3yZ~gB7neB@Agw=$*Q7F#Kzb+CYO^4*%Sr~X`ER}MtF1@@5_F_pDucG-&LOHAxG*Ra~g%hX%3<k8qB1H_Q#<0j^f#3r=`ZDEGj;<PynXGQDW0ux{MxnCYH7y<SxD%8_VGp1qiICHATIUkHRSVUl!{6==^eMAvs<666Pp(F|M7Lx=60Pl%{$v;-1onR4&ZA8ALU`jQQnAkExT_`(@X}vl^d#D)=VN<$i^2gy-0%UJH7RBWCt(6mN+o@HLvytNqrW8zYvN3+3{DmG_NO1NZ!yks0v`lgEuKk83a(K&#nJk;`?^-89YgYD=i8E>DcnN<n%}9F<zJ-&<_`&dVqDD=R~Ry+faj^09!jiK1cT3tHEkJ0KV3|s7kblS>i=SR`2IU!Iy2d}MW$Ibmo(^C$mf+@a5ELS9e={I!)>>P1>!T0w5QPD4F|D2CTdLESxB)E!*WTij&<@W#xyU&#r^*s!RPvq1c-hO^ilnui2vQ2SjuR0FE!@9ux54iyZ3&74b$d{cA-LvPMBP>A0LxgR6MGe3xzCjr(TUsTyQWU7X+w=xaEI#zw0V0VyD81JfHq@vWGs#<(4xJWBn$e8zG{+b^Uy&-=jS6>F1VdLTZpQp%pS_n4F>P1oTGEF*FD?R}t8q#g13bk^iz>!qN?POplqmGwn4$m0rMoxl|L+0GmAZxw~Mv*S}hd7_fE0o{6@tF3<&Y-qB|a8KBB3WPolyWPn?iT+<jiVK#J)P{6+p13}rHyGjCm;pIg%)SHwMsz_ML(u2}(0uAUi*tBrgf==W;N+&=pdzF}X!jygyJOGwR8jaf~FqMrvp_m;6_bXc@?5z_0AAa{QW3nz;3gAaaKg{A2U7{;n9s4(K!&K7p#PF~!Z8o#8XoTdb)fUU268uw){F)A+brk-zG{R?rd62MADO(hmKoIa&kKZN(it+0d<vRut!&Fh690@GX*w|~Ub6Km(K+=xKz!E06zK)hcmv~HH;U;mN>7rk-UsLsp+Z3Zn&EH|hJSCS!)isE=QvD(T!8wyhZNRfXz|tty%MEljU?qJ~p@0fWL#jOE1bM(nU!KHYfI@#rLZ!tleyIgot=DUnO~#(EAjw405)P%-EDP=c!58oj_?H0lgrnOu<$|f<Tin^Ggqdu!K9L?n>Dgt`Ed@xkv86T4Ql-4fH~UEwy_+0XXiZ{>bgR|AD*LJl^$Jng#N9hb6P{moD=V{dGL;~Fhy-)DkpcoU4cz5Bl_04g6H*IeHAfm0h~E>*(ad^PLz$0h4J#Y2gH`UG*LEWkj5*CB3&+<Y!&MymyB4M1RWZgtjNT)%r3<yCsqKHa?oF`@g%lc*r9&zH>oJ}y0Ay3W*aHP7E=(?H+Ks29i=EQ??LtigP@zU>PzOWaL|S1RaBdNn^Ns|^VIf9uk^%&jz8E6`bebo#X~Z;#cIGwhPR{U^RRtip2?Z$IcofyWqYLk0eB~HJsznDj4WDn2#Cuav92#TxKcyA0sXHIm^tXo@n?sum$k@0%hVzwWhuFRmbL!FSU+9HYNl{?6CxmPdhvpVASW)ZdL*=Ve%$Qav_)Im>lA@bE?YYoz6FJygNJ<74C|8ly(%I7*q8j2p%>xAq;LiFz`Q7+|Tel*MDqOZKGk1{=D|Ikyf5Q#qrLYQ~BzaCOjF~460($&`gig;$1haA#^-nhjO4lkKmG`7@P;Vnfsf++ulse;ZvAFvwuIF*zp$s_2*!eh7+%CTNgE8>Gu9!d=0|eTGR-d|{mbk3A1i&#F1(?X|-RJMEY^4MfxvEG8Buc!>7VZ}0c1tPOK3oNagCf@POf#Tcp!`WPAs*F^TYSm`{D0qhbic6N?XKF&_5;U|rKMi%q)TVg{X>!E6FGylh!AqqBE}gdT%^hIN+KC>hXEJC`gbo(3@+fg&k#4{=fMqeWlOz<TVmzcByp;2q1qF*OYLU-F6lV%Qfr*_omv<bxQph$0-`g{ZV-zTFv6nJ6#-04J5b}04l1IxdOvSw52D>RVAk9T{ZtOo-%0AKi{g@t;!IEo{E$QWWhV%%mFokR`xDFw97=1BmRhvj6P^WnI#RwcWrI0fPH{InO35+wA4Dqn(ioV)w&4&qD(aK=2mnw?NuUj6vS9c^4=Ledg|PpT1)6;xS?VM!0!@-zjgjPdm>l3F$vm<4T3Nj}u=dF9>jt&<rxsKyN^Qbd{UT)Tc_S*+NqI;`+onYdafJj1umRfv)Kg)PC1pe1n{>xv<efdObA=8DI>5<n4QDg3Yf5oev~?lUn9IDFyM$^D7hF=)y{G5?OJr78kjZO%d5x@sSbGzjStZ11M#(0PT_@{n=EebGaW~r=kOzcD{3bY%ypt}26&Vy&zq#gSiS**IzLw%fC5${w!JiLP*ffbyY62wv-Q86pw1<81_2N_sd9uaz_8sdMrzc<e=3f=qnYord^%$3q7Q^x~QCf)|%gj2P>-#h)x`7b_r59U0wE&9+6l3~~FyXCl%FX&ua|n1ZUm=sPI7Dao0yrJ@U&l<9=oOgBZHvLHR$^^b-kr5%bw~Fac2X$VVKYb|-A0~K^A=q{Apq0Z`349zG;``W1xq+2Eub_Ecx>`m>ftm}mau^j*(3}KqI%%i`EX1^%8~_KQyRl3xJnTY-sDdyDEH`qk%omJ^>;4W_<8>+rk>r-8_*JOMsh%>M^mOywsyw8q>u#kR(oC>B#?Ck*CDp<OU2rV_1&!ChyNud+rd$UKR%znr<Bg50k40TE^-Mi>U?UB%}tv@z<Yq<q>nU@qdC*J^Od&Iz%quMI}&mOWJ)duB?1ni`E+JB;@R@J@8uLsrf5R2s{l(_iF|u4X<i^we@R3E+-NFo!tDp;=B7dv7xyt5lBn(cQ4eA?s!ElEp!Hg*&*lfb_K+Hfmx-qMdczM#qY&}Lse69k&XdMrKQ<DZAy#H8Iyp5YS(Osx#$V|r!Hn?7HuCxpbCRMh85AR1s!A<7p^qiwR-rrjDKB-ApF4S~W!)~iam;N1!c~=vOHx(4-9Yf98-;sqX)mR?ib?BdvSokNPd@mtP`3V8KKTVHJ?J`StLYFM&m08$2(GTVz-g{hq=ILAfO)EMh!a}>f2$ao)?5A#D=6ZYGcQA4w=&i><y4YhO3jgun4M1bL|O~QTaefy@3P)g4KxuCRPyjDy0JllrZa2^Fn_A$AHwibbe@Ch?XjsXE6^ASl)fB9#&n*nDl;O$BqQ_Y!Dy{-;lb)ORNtM7tiFRK!;3MwU}X*KEb(eZR5dL>l*?#!xSe+^j5%POA2nk*o>34{zQg`O&}fG4uRGm3f}0?NuE8Qg?Bt-l59bomdGGfs$;=nQ*}A^?yA>WjzVraWV#Y|LKWsY9gIvK|(FnJox%(pr9<#st$eJM4!TBkt{;6P-HGNS389n{aaLms<v*0ZTXp|T*MgRfe0D{AcfXSUqTNQb_-6Gz&obZE7ZFW)l0`WH1;0McDh+S0hv$(beAqrW&%j4gZ9%zml$PtsT_s~5PI1IzfPY-@4>;m6%DiYs}TW;fjkz1vSpZVf(lUXDpdFNernnDa8T*wIk-j(ghPJq&ljHFGEbQT-vh|dsKoB_1cCQ=IqhSdX^hiu3d@D83KmhG8!%l4lx!vbs;bB35dD&ULmTqz>9zXw^F5H_o_jV4KimeWR)`55Bls)pYbEptScAt;|=hFr0H7$!#fuQ=UXL9{4w%V1*oEP2%=>WwvGr$K4Fsm_hsW$aM%;t;1Vf;208x|*paA7iH?EF&6xJma5e=N-D<hxzd5mUTxu@$&`NPsD#ve4>uZ)c%SwSn>*-SqN$Qqcn>=N25o<7y6=xw&{TCgVXyUAD;BioT}Q0_&_6Z1>+|^d;Ru3LBO_xs5c%Fazzh|{iMNb#;K^+dt6A~m~3^3*Y%L^4+kD=F;T|I{~Eb5PfeFP(GGI?ZCQ1EI7VN09ZHXzM=TruXJ(8k`Lni{ZWgebUDJa6Va(7RUS%cqF&9aW9j=j)08{)<uYa_eE6$$nQQx&ExCiC)FomZLF;03YQi_csakb~E86(7W8caw&+&K5f5<9UC#YY?q=v{%feBWc{x14{75a{5Q>(!w{W+vYxQ6f%A>}6E^xGr>cQQ~c=p(UbY??iw7$OmeI>btqK8dDjX-8LlROuaHkz@UN%8np9V2lN#RQMr_hOJ?(4JPx9*b{qkwA%lASf9lc$wyeHhxaaV?IYnEL$(W`feW=KjVvwElXaBj#ci$w+oh}!P$o<*0&U&4?t`Y~?ZH*Lev8F<R2w?-d$lF6%KgYW<)E8Ida{ibovkFIFhE`MZTsP_m!n|wotY3kRM!Q+=+A?hb(Cucba>{ydSIyEb$fQKeep{4yqfq_&uzPi7O`T*0v$2^nG;tcLd&^|iGd3D4(U}2qK@EqhDEybJG<8vRF+@dTA^GQqoOWFP2Z0h&dxE>{=sfyN8_uOi(IGFu<UvBd^y-1LRciHr%RCJ=)nHZ-9CyP+t5k&5n&~)PFl5J|#fd;hgRA2?KS?Png@<@QyDG)5Hxo*B@8q~$Ko=+QJy!BlLe4VRV5$(+8Rpc-f6&5Rhx5__seCL+m*I7uMWc8gn8$LycMp0h_vLEPztRBa>tJyiz_@oS_Uk3@*{i~-@2p*sZOgCbXeu?w09IR{(3aE@l#A8`cni7og;?awZDLNW>MzO?Z`;C$V;P95t0H2*h@udb)MU8qf7K=e2DTm{{q9JSAaV#axZz=YrCO~02sGI8Q^7U<U<|LaM&gVw6R~BYJbOcNEfTcMdBp`a+U^IVX*;lm3X)gdGpL^>kw-lC3VS*j!LLz5kR7$InS$F0O-^Q+1VmU2;lfc@RvX|@(JssjNI-c6Bjh=SAd=tv$$y$D+W0k+S$@?tN;;o>PG{FebaXd)bn9kKt{V9w?gooxRWL|-1<P@Nf-_>HP?@pG*j<(Pmcax}vlDy;QniR_V8NVG<%mozh${D>k|&KX;Y8*l-5pv-yQGxj?6}dxFr!nuQFID<>gqla9$Kewn6Kz^I=eAn5ru+^n&FHmZ($W@(wj@WGK3z%k>xV5>d0TPk>yb*uyx_g*faE^`@5@20&%uPD-YMp4uL|nhv%%U6&4gzt>co_VhmX}bML3`v(_=ZTiQug(0ZK@D_09z2D6t;%8Jc_m~m5vAulJIVP;7=QQqOeU>4`1*+f3uZYS51ueVwO;lCknj{EsXj@82)W2#zLm6ru?t!|D_&6pW?G+}me@Lhvt4@3+|rA^pgJQiRoZrc7i^>|~ji2zP5;^x)!QEL!@`aBPdQ`HI&9)U+gUPOT0@ap$j_U)u>YYKl}fjC+3!@sVlh*7KX8VEZWjD|3modv&;Roe}F8y*pzw)1wj8SN#*`dQuzz8>h`a6uldy!%LaCn0PEd2|#MNb(>I_+`soDRJKY1PfzwSBmb6UNm9gN?F~mP#veDMjl-s$$<D+XEYebrQ-+yfSAHyKTt}OpQ+H8^FVY@)g>pTc4VNGGv2yjnQD#!!szD2H<g6X3G0Wk6)_=y!UN&!z=72DtA6m;BLs=Tn20Xvz-5y;dZ`>Y7TX32dR;0<BqI)PpB*NzKo%N`@AHt$q!M6sV^p~G<L|37B20)4n_ue@d*Uzwkh2x<g)~}=x$&>Ek@*lHUb)q{H<0pa%6DBhB@IJ5?vEJV1R>@K!d{55>7X1{p?gn>xOqCnCm(Xev({<=C+>+tUwbO&tn~TL7F`tiRT>@z&mxRGc_<^{yWiDQSqCp19I_^P2pL9p;*n#XcArYbFDO@TDz44N7svm~^{HI0oQ_3$IIrBy9h6pK5X`TaPb(B7I$0>qGX4%whnL@J3_Qi2mLQ<(2Bc{N{Xk-Dl{4hb--Nq?DtDlbxy3UNvlAeVysDE+xFzZ~$FSPz5wRlgw(9w0q1|c)4W*@0X`OnN_n2)8dgB`0!`51>K{jD_{Q9O2B@fAC!uyRX_pAW~ZoGaaF~Y%eNgWDBinlX@;x~asU!0^jlmRRzc5HZ|`sR;H+j|c`?`AgK1H!jbS-jD`oSNvQqF4LYEH>O}f}-e6-RziLfaK!(ER{&n2;;H>!Q~4|{(p>CocTaJ?{|gt;f9<c+qWS7iDzH4KKCkwY+tXO?(*CYb^~CIE`mu)kc^L&RD^%%>OI!ykiJ}~FwAt0LFLY9$4*q>Gg;dp_Fx4gQ>1f#jl$doK>6<plB%bT?5(G=>x{xfWlzu`g~tHE-}^A9_rSBYjDr~ss!PXJzKb==7W|?Vo>op5>W>d2<wDe0ur@{4V1Xk$x_pY3HCLSCf#@9gb*?F#kxPT7Wl2md`De@v|F;`R+H)^+ntFF!QlvKhnbK<rj83nEDX6O?rc~91`d-h9#Z{yI@h1ei=?8Zr!K<e1w@Sr81Aj?iUUlU%CEC96ho5}Y2Yh4kKC);p@<D3v&<*B{_ysBgC^%fAhllD3U<&5mp#ld}Ig%bv@a~EcA*}`*#gp47;*1wmU}iRUss-*ifeoGG{h#q7)il}4eC=a|k#*_F(!<0<V#};RJ4|OJYMG_%4l%S|0mQw(bFMuVXg>5$t?(sia*n8HiI$9!NGC}4nH(31NT&vMV+EKvnRX5z%b#@%fxL(Wa)kQ47M~p2&I(~@c2GRvk@n}Rvr^<XCZo0MIV+Xyn1tTVYHof99!o;B?r@aMx<k^7rpLO&`~%i>pyk0?Dbcr1JRGXqBlENbc_W{zvjn1lASNN8Sg$+cj6~8I1Dz6@L2_31V>?PCWLYO1ISaEADAbB<peX?tD9PMy-GTH94~GHlK}}j-xspQx9q$6sVIAk8Tu8Eakr27Kt(fUCAGUc7<|Q?{iL2k47YAmv%0WnfC&)BKyIGg~`7og>l)VlWvz%~Qfs{(vP!*MfdWv-9N|B2|(TqhoM4jc$GOA&<yg8e@m7ivs2%w^|Fi2b;J)b_NbHp^anD+`s=M5}Ma96G)&ja<f4_uBF)GLzNvkTr*w5(R^sc6=B-eKNCUB<O|<>jxURhFmD=_*+K<KAlqqsX_DqMdHW1Qc*By8{=W{n-CJl~2=1{!A=K5_aMz`6zzuYtk2}87YaO3Q^ByH5*~2Px+$Ylu779S2axOK+>;MO|nIFK8ccQ^>Hu8+jNc-c4=XdFR0gO7cbqsJ1U(!P9P!_q5h8)@rksk<DqJ%0Jf~JHa7m>zsBd6>>D%uX2P<)Ju$yV=Vf50B~0I{vGaz<Aq*NJ(*h~MhFzw=B!Seud;zf~<#EvS)=Nd-TcXo^4%O2r<r|fdvn#X~c1{_7Sp(1k?Sl$PJ(5?i6XdBb$d;nEO=Vz01t3b)K!FdR*3utSU1{fWAh=k`um`1zU*Kb`dIaJJU7Lpku{S&;SYYV}z&0naNu*$`KYV#<k4}L8UQ8ud_MS`)-Xp_=6v{qiBZGlt+u!4fP3dK`SEk&I1;;#rVu^PgMtt^%L#NA!duDdFaw%~c$r=GN@guD(IX<n9fv1^3aO>bo-D7jYckr#Q`KTG?Xbw?MO+lNh|0x>m!R_bxtF^+_^P+mbfxrC~2F%6*T56~hKJaXa+bohrgEFDa;q*3ey2uc>+sse`zHQ8ygdPS|rM$?e5BeOW=raz+K?uFHCGCv--rN-Qi3Xm5AIViK0VV-50UJM*Rvk7J&pFf&%1#f_lpx{_E?}NaDixw>62T4SI;K$g=tr%i5cDY12IFk73Q?Rwag_b&Vdzdu4z8}%msRcJqFz@tWgk;#a8NcG1aCG2qiX8MqgHI=P29yH?l0_=TXxvoW!br_1&ao!PqZ5+b2sUXm7JE(867kqR=>U$S;>A#FVKq5u{dz*<xLo(h*O1~3RcSSL5D_=d6Nc<%WbDKbuzqu?XR?=_w_0}Nr)&+op)0W6Hvar0Di}}PZ@e&4<*kCqv<|hvV0nQp-Xi(br#CuyUWx4%K?o(hY8{jT6|%evVHg_8tjH8!Y~Yj$+$4=pR&~%5PC+xx9kfd#UTH+S8qD3`m-LVhXnkY08aSSEgj3p_!7n}VdF$uufbwzPpx}MhA&{kQc=FDt>`0GyZ3E*bQK9cgmmRRnh44anhcuhs6&?`#|?HvI^Qc`0h~Rp=NxACvZbv-`(Lzn!b-k=YLU4-qcu?sd4koOdt|l4jC5cH|H2#VVcs<SYlyla8ehZp^Z9yFo>`X77h#NK(`Q}U&*4l@LP+McBAy{6Bou0epysemffoZWl~VN4!eB6)g>QLwGVH2yul}7%m)-E+@5k~fyDciKD5I?A#~3B8ye&wV(oB%b#1^Rg*<ZUj>tz=x#i^~c&d<_K+Ud}x>`y@vV|T}AmwUpV)z6O<b`W{+!2|mkkmN;N;b@@^0F%g|3{d6gjQ|2k0^kDWf+S56&q|xXg;GB<mTyIrL)5kp$^lfhRBBz5SPB_SUjzfP6_!QeF`3Wx#&u)^+Q4W`<iD0MfH#p9tRCeYcJU$(3<eXuWf?a7%stC84W-dU`!+LitT)?N%?%g}NUF6?^<(42;i@$=-89iK2ggUszyX#xSb!x48mQm^1eGC3q$;71Dg{q8%>jVSgQjLa-P2`Xnan7qlkU=Me>OHDw<J;38dXrv2wXkzw+96nEc};|3VJ~_y2!_ao!wD40J6>-uZGiTubeIXU;b6xYTu>xu7kD-iPmXZQ8<_WOKdn>+IUtfQv(7oMx?NcNs!O7+~3drL`o?P(RPP(uAHlm@XKZM@Kp)IaIAr8j-Arra9)(5+&b$_ceqtN6^Bt_4?pj=){Z|;7y*?Ie(Iu4hebRcm5YkUqT5BK!v2tbmt|~ybL}BDkp%;llSV2NwH;R{*hbYlAQJZ5>_QcCoxL1&;nu+iMbh0$mO0F6*K|3I&15EC#l!^u=(3liR}WHZuHx*<SMq$=O{awZiT~t#NIYUK^Yw2a=nTP@D0){2EWw%zlybBx#RE?~P~Hd<Xi1s?>opUA@{Mx-bon1UVnPeE@lTIbOKcbfDryHq1X=~8Ges?%O6e@2O<@%&ofCcpEB-^}Pa{5F-WtcoIVJKT!Z_nc6m68PtwU^cgy@m}L((?vSXkk@!u7;7X;&XeYjm|W6M|23L$XuOypS!<wfDoCKTB^jwhD#0mpfP5`Z}!FEOcDffjHO6OwHq}XQK`tfPF%#_;b2Dj7`lNPAnk^K^Vpq48vfBWkOuW$0(DdtR#85DFF}wlRy9*9Fz&9;aDgVibZLl3jVxzAH{x=efl!NgAoy=7FI2&)+gteQ}KC`;sY;JIV5~@XQKPMBmU&UteJ5!Gs7VdX~*A59or@r$97Cj@l-6ul*cR*!>uA-p`gWE8zFj~XhJw}!hSJ1YkQY|Br^~cK>iS3ANy+d-{~2&s6k(K+kFyA1w=x+lE$oP?afkHjSHJ>ty+vTiw*IsF5pCU8pPg0@VYF?ZZMZ%(N769QXTb{eTce~aFYjNaq}&%Xi>L34WgB|LC2jK53~hgnj7Hv8@jqakRk~kGQb|2fR|rDz9$5Wu$y*pSn#N$Evp>+(G;z!$L!$uXdc`xVYfB`UEvV9o?k4Pl1T{slho=tt~d@x92?~%Ca6la`+KHD)MeHPTSSPySY!4vAk5BN^D^bap8|*~=)5uNmz7Fu8v)7Wj`dnlX9f$kmq>&xq?Y6B8vG@RBB%?w-q(Yv9Xl<f@LFWvW|l}V2N4`4AJ&Y)e~Mb9=;-kdIx8*7B;oL=(z-vyqcQ^DOyGebF)#-5uI(Nvrk%#=Dx-_I>#XeAm~#S@2^s#HkgjHd$pfc$4#!9ISTUSR;aY+@23u-+t)PFVpMfucr`=1!5lid*T?W`#yj>ea-6nBDR+)tcRED9Aps7s|=rjYgX>92R7sUU)d4Zt;Fv9kpw<SDFm}p1{j9ICd`>Pb8wzwk-5*D~hakEEk(ULd^tqe-6p~bqtz)N(f5F|yavs2Su)N32%O>-!N@ciX=C{#7OA3p@{edG-Z8pB-M&ya{>*=#F+Lc35C1yImYyu#iVO?q#%<kXWipmG5fDAIKO-Nrr^PSFm_aYN^_&9N@sVZzoIZ*>Y}5y`Ncoe5+JP*MOQ1Y5U9?=@gxU51njMnF2%CmojaGKB<*E2W=tV=~ZRl*7n1f++c0^>uX7zHA!FZqh(_jVYOwl4DZ57{3hUT{DIAXu@<w?n``0K};EJL%1nk3L>X0c{WnhJ{jmpr~d((B%wM2d5X+isZikDP@`@9b1He{R!WN+l`;bN4Na2|jbk3x22(yG(0buuh*?9R`$;i&KKLty&Gl4nXeJM(TH~xzr{n+w5J)^&lA8S;?z6nb8qgp>Dup~p1-4QzMh{_06NL)(6*3pJ(4_6+i1TwscvYoiFJ`!hb9N8NmP>n-YnDpf*aTal-4Z$WJH*_h!}2Vpn@812-sUrL2=_!Jd+VOuM|x8;+mQ}Wq3Ej6d)A{<d{iK@h3&tY7Yd@G3JU-H-MDQb6fM+;<DleK<Ltzz@SOaJQC|{=osNBI%+(bZ6cQT#R}?bE|76?Hou+Is<O>4EV^(0&!?{e$uVy;N5TTsdXa6&7j0*9JJuq!5COKxhw#iIyodu))mQ7*=wm??6sB!$p!;eq5q-jnXwyi`~BD1OZH+XVOlY$bvL&RVv0zU&Bxt4uP(4cZVoS|&m=Ln^4SL<BF_nRUNSIc^qly^upY<w?;wCtm}$fUiR_7YhN=iNpl3oeM!sgNkPc2F?g9fia9z?i{&jbH%p^@bjO5@rn`sAM&8M&j6xs7Lfw>jND(L>!jGbg^F=mT7WA(pi!neodqlNhDj#OWbq^m>5cd5L8S_%YdjyXkXs#g1Ksi>`(D6?}5mHARbu@EG<AM0%}Q>+<utr`MfcZ=;V+B7Q4A!&>0C<mXAr9U?5Yt5#nc6i(GD242KMOLm&G3yuUe1X>YoSzSvqLI}Pqv4pVp{QiPoyHenpR*UlpDKr^YfSf(o<RJhJT&f2unm?vVUt6t}ln2=z?Kr%m<$El9E8=zc#-#DvSx)V-4A61iO$EUmOKuoCzC!!=dO(r$`#G`Wy4K?rOh<sfT60wKCQD?ABd+O5DY8)Pu(zv@<$hqH5Goa5-5K#x|?7lmvPk#<XpLMg)<s4m4X5|lfbKrM5hw8zE7&%@v%sJpE<{Uch|8G6Xl!I)PepX9+D>zu7!a;r1@`27Y|2pTQ?d?jYlsC>wM>N9Bhj9$tX|Sb6$i}H4vk<yApp6BkkX=8QU7dbCCFyW1E_hWE^h&|mPU0`j(@Mnyv5G_DW4I<!hB(Vasb1z7z$^96b3&mqU~}DGST51sW(ikccyr}t$!zoJ>5EZ^Gw1l_2vc1QdT_GlN`;eYXHS|OGM15*ADOpICP4>vyb9hjc339hWcf3`RYv?Pu~hV0;#!kVQY)675Pl96Qtn0|!WO`|!p~l&TzNn7M*Xrkbl^1n+O+8s<{J9bFZK?2|6BHy<LFT{VaTk}RL>M>Fr+2R6%2bdE@W@yAJyen*?{go&{WC=48bFNBuCTHVMp`lF#&(IBqMqq*xCkkf_AK@pe9WOwMW`~CmLh#D@}^m-Mmn7epsDLenyKgIRp4O_3$zL3qMg~IAV?UAnD8SQ2eZnLfJ7DQ|@BR%jL}v6LXliq4URVf=`ahkJ|CnAQ!J^m(KRMAED8vDPx2XJ>+P8?@#v{;SanY&BVOI_jx?p_ryg1C<Z!FuN)6uTAVUG7mANBq-!8Dlkg)S{7-XN8%!V9Pr~9`QaX*gA<QGdjgakY_c6UEQm8bkW25}RV|X2KYk~1#umn@IO5^;>N1>(=+lg}FD2X@cSx_Vjg~2H>*+!>A#k~XNPOJ*0L8#-PhLJe&OO+0oEhHAIK;IGs^flnS_;t)b9S>KIH>dI(;=-<aKp^Rf4TQ(VusTxUJ!VzC8i?SnM_p*w7Nf5Vq)=!If?dp`bLb6FA_!!bD8}2zpWcU!B{@`H1W-w3p-?#oc0=(`39uj~%z@Q}`5IKpf|wQ5kDC!r4LWHTDf$aH&9yCY(+oYbkx(61`Jy2yjj$amCDFi4wU$K_7&<5ObfGP7fVy(&oU|;lNNA5D5AhEH#58m*RIw+S<MK0Yl=n*6P&$(i=OJ%eVJ{Y(NQ_gFf|MHakVAf}^A;hpbVj+KV#Lc+V%%{87rzArq{cWcbX@~m9Rb+Bf+H+#h+!m?Xj*WnLa`4=j)e?tbqF=ay8ei9^e7n*js;N5t_HxtGd+=HisC8hcI1nu_w0#UA)vFnw3nRB4$9U}3@?ELnxT7bd5+sRF^ZHFmPw+~cOnd=4<@W6Cc44gj^_#bFa=G(3t#V^y^jY8_<L^bZ!iF26F!{iqr^E&eCSmib(j{z^@auP&a>vYXyGo<C9cq3(vf<iDMH$1v6bT?wkv#b=Z6El04FHG(om0oe3V&3lI5&Br+hgJT`4o<kHflR!LUgT48;ER>e_XsS~E8W6R3`1+8n8D;abP0ZCSHEL*R;?EHj>KQ=svq-(@y4-pIoHuwlrv=SfhJWMG`bM;=7`7nt+hGb@~FTno*jIt*`kSAK+bDS$c=m};=_Q#3T_ZYw|Iq8jhw&3uYHzr~lD^&t<K%G4zmEF?yMWpmdzU_%SphYUU#a?65NXPdl`4oU0aJDX|KqQ}r5TXMw>G=p>)YNa4C#R>l3RZ&f0-F37MyH?H(SjzUxuRJ9Wa~P;TtA&d9;eGS!fI~W14h?t}`jjQL#>}Q=ZV`h<@8T1oT7p4@1-3$<*yeau3g(S$3+k26$S~D&jAMIh?EK;dvPBS!8$+_?I?XUf0z=Ek9!%y+wrdcPd_J9Pmnq0xsS5(yNIWM`<J>XL7wd^2QOc-=Fzx7TU}1CNJ%uZKI;KTym@R`go^6o^m?_t7%YMp8Sxy8Ec_5O~Z8%QpyD)o9to+BZ+|Pp5BeSSI2@Dy(XGhv_xfd%-{N^I+Gb3QT9TH{qVvke8vCQ{;C7ZoJsIWjh_}(yXn&z$06ZrG>D^(-nj(D+AgCyC2+)O$Q<WJN<B260r8(-0}Prz^<yPT3-)li_(U1FFjKoVT)7k@*PSV8zjcQ9wC@yqs@cYRk}?*-2}NJB|ME&Y@tl1eNaV%Dwhk5UEi54(lXi~#kDzlQ}T7m=2rh0v5HXGn(*@~cs0*Yr#KS;k$#@*e4zce3My(o|7G^ME;TY6&Y)?CDNpNv)qK9{eT_S-UVPu&fLq?M5EzNk^Z({*^7sMi{X2rvHfKFs5ofY44eH0Fs<q5i(7}AbMua#ZXttU?@|5%E-e+tXjv3Wh=Z-ESrq@PvamzomQmuC3&h6jPT;wTip`3#!bj+#aZZq6sGVEy#c)jA7el%cv9gGk)@wWFAhSlbh<!5(Ze_uf+$}5KF+X;VBu{_q_TApj`Z(*YoAuPnm;Xc`k+KgA{}i9PZfq}BDf6=pM_x9hg@|lTIl~5t55ZM8qW;Bxh-TW%Uf@cJh*i#lWa-ImHIN$8Zr)FlK@vei-}x_y6yoCcBf~K?y}Vi(#09H<2k1)OH-^;>kq+g+mF@;V<6blTH5P1^Znmo+1-U0`2}Vy@BB1^RSUt^;XfIp<2-(8jPQU8exV>TI+o1r;n{6#T!mS{eQXc68lTD<GfLb2uV-z(qnXklmVUPWT3>w#X%MSevs<T<d`nMz!FruqYA`t!T}k^1xI_ly0&HxjQJG^CS4|HUwih-{cs~>z=VN2BmRnz@hy)&BU){boisr;+q5Z5QomlEkEjTtiQfMeJ26h1B@Yat3&<70m+X4<MmOdz|4XgV<wHnBZcsjdhO<ja8tYE>aVOV%(FX7f_QXG?hC%ZQ$I|l_>rO$C<)w6!XE>fCWa83*RU|JLde+}v9e7LEKR<Ij)4Cp<!rB0#&Kof;QEh;5ZDt5lbk~cjEW_%6clM{n}*~ab=ve#oqkI2~<bQxqGE@9D8L&)O9WmTNqg(n4Q<5M$40fXWFMNxkKisheH#?W*a;@vwwVdS=NtIi1&;8>}4F~HkYQEi5zXX6Wg5h_G}0Bj>zj}duOTx}1R4OKg*z`S?6$sFe^cXjAMVL@V57*Ff*lPp9qs97_25hyG&)xo(%1u5QVw=cx+^N5Ig&X1#<Ih;A`lo=n|Lz)9mBIPfXyc|~;3(k-H|7l3qspGN+Fm34)-OG|i`UVytZdI4*$E`zyYwM(ER@vQ>Wio%6h@N!z7{rA&ktvLDh5cRve#?5CMWh2AuTd)+(Gu%x5#@P?%i8RJiN^q1JyQ<MTE)ck!3U8?$_f!J5yu;Pdoi2A1PfBHa(3OE7}%sKwj9^ia7p)@CjhY&s|0ngsNyJ+iX8eg_}tGrV$9s?h;&m0wm9{p3h4xLcb)z6AXNRQ>~m=Wu_Qf%1J)8k?Vz8@Gjjky%Le3%kNYAp$(}XE`pQfLx0g^rQqd_OcLrUGkfVQxhCYOh1;HXn{+*n^b|1UnkyXok5yieG;}mx_l?69i-@gcyO=uV4>wu?eQ-Z!Q%Z9?HEjB%UIY*xCzs~B%Kv?Ig`VCOmIy%vbaA#e8KV%H4*;)xcE4wbTshdX?DfdKrfQJ059FCYb!7EizgcxcZw2O*`749x2kZ<dQ4zgk<Os(^)>LAUy85e|fI<YTHjK$5}0x)1ePJ(rL07l$#jP~k&q>84D&`lNW<^_-`o{Ia!C4zn1hy5j+?W9fZlFw?tzQ7$0Unt(LdVg6~L{)#7UF(-b!7g23I9>95IuOKn?$LR?k)<Bf%`ZzIb(C&b)P0MZ2jfLncr4$%V{d@Sell&oUz4H!Z}NWDpkRpz6f*xkQszmnD)iYn_j<y_)7>QlkZ+U@E`>XNwT@u1rxyE!jg54^m~Wr~_FE$g9(gYk4{_D3Y*{qsIz51oBKgiru~wHYYi%Fnj!2>2P*k$CMjS1lWblQmW6Q}zlB1mg+R{Qn>nB-fDrsXXRHW!_9{+19Yb=X}zc^-GhsFseU=GrOo>S?So~vL5N06Ov#Gi14C(Vk6KeY4~*>S`T9hY>*7)aFM+H(Lcru~`V=H#64-;PU6kf}iIMr6`020)YwC4Y3%U@npy00_V?tM0)&9l$7!>r0+Iv@daaX^N3M)nj@$<+0-pqcJxP1wmAgUgTu(1f*r0d|&Uk!K*zG!=T?uN-7u}pp+14Ix)+$JrLTrY^WObmJ|ZL8yk?W-`PWe*Q!v0DBfH!iV0U-{M72x8feWg{J&~L;)IcEh)(Uk>9&bnhK8tJwg!$4PH6U)_KnS+>38W9p)G=kqJ2B^2?-HP+v*i}RANsKkXkyAW_L$|Sc=5BeI9`ZCb<%^(3Y|Bu6notm43e7Y8Tbo5lmJ6>`V7(!qbhvXEJ7u1jfF$HgeI|Yz3=mq)Z_A`>I)9++N<d!ryK7vV!c&*S5oe_cr4B-rIC;_vYak{Mt@`f5WNagyL$Zuj?9FHG446ceD(>tVTg|ywh#ti1%uPx8V`2*z8D4Yz!bHrYqkw@OU1aSKxmEPe6jnqVv%~Y)fQI4gg{4@{T)Kwus9D8A`G4VU;60R#|h!A*Sz6CtdG!SqHf)v4$RrBWwjZt_5fsfOObcxj&)f@LosK%`?R0?}G9NdO#ZDsX0#JmcvqdZftl4XZ$#1VB)>`cj`6yMO<#GAKtn3JH46z`P@qtep-NDRzHSvdoqhDpqR_@EtnfF8vc&Kc1=DHzndgan<2}x5Sk`mG%5bvj%AVJ*)haiI3qWa9{lkP;n*_Y@bZBAHE8AA1fbzsu@RxxZ~(Iu^imhyDSm($wy;)>KODz-DUXHUY5f(5D%-M&LLj47PdMX+VR2wJlA7bSM69trD5gKu1s~Z*1&?ckGmJ#g5#KhTDtK1xf+dx)IYXfA%ct8255Wx$E3X4CY4U6-T?+!_fEWK!M<?P~R`PN}=NvXUrAPeB^@q6#Fe`W8lmvd@q*<#6m%|Vi6BDn`G&ex(Luj;Bs<O%s8mdSxGhUr87s5V5cQeoE!eDC689?%>^T@(EI#HbsH9<U-w%H4d-FzszGqCj%kaU)H431G!Jt{1plg{H4!9s)RCR%8OP_K}e=3`R}^rGeicVdm6E+l9eUw43rfzT9_h&c{aeSAUWuLdb81OPcAW^l2=<x0&f@(ld6(#1M}Dh>fB9S*a`w@5t24Nr|bu=qy)ECaVvt%*sE`*u5`Hk3QxPGb$~N0%TfyY?ow9z$i6fYS{KiqYQ$B%?5Te9FTiGa_@vI0uzXIPA#<EmY@J=;Y$LdE31BPl$?^%bhtTp?Wow!a`H4Y}mN_UO2Qac3~{0ASabHwV1C0%h{<XX7)G10h~*RabCXOm@6h=_&sCqm&h=69>ugxhC^tcRC86LVT+@ugD15UUxrfFu6(mkcZyF@6AxEU<6s=_*Zn^D0j@;jmI@4}e3zLS0U;{`TK#{U=r|gdGkD3-{qt68h3Hj(rCMDVIcFsDWNrn9*46O<(m=0N!)4q*JwL22l_F?}1%7}>Rqp8iQjrMl?T1;dGq7UPRm71AFYF5-M&Nsf{F69)yU6LZ0+3pxhv?S{CtS9=@?#pE3Q0n;YTF>wj(;ceCqq8rFXA}0?{8YuV%cUlRq~P%pHsLZX9JIw44OZ4*Q=ZB6B&vFFXLSP1#nb<6pPEfAF2}o&o2Zyx+2P-pgA%+Q!<}pra5#y+&P|!lp+;1H!ic<Sku@*LE`BE)<P5glAdvN0%`#fmT2-fm1W3Yf_tWWf+ZRt(379dtH0^w=EnCp@w<vHJ=csPQN@P5C!chGpJWyXgXtc3OroQJN~~ha9gBg46c(|?j@e1NkpZz^N@WC7(~Rf9UeYre37Fz}o6{6#kBC<>#ay^+AwDoGLDH))Q0*LrI^YDUs1fjjMuTZ=*@VzkkRYW{UD{!hS|DtjydMH?K_0uF3+=GKGpomQz^gO$k`qEUZ~@66FLZ=f5bGX3U5c1D3G+@5$<(brCijbpl-Vv`ik%eu(i*<)rbD236VSA2A+~ML>{N2)6Hld4E1;%a0!z@6G$`Bd<IdPpK;-F81rM43NqZ0Seoc=JFY3~e-sPbQhxik#zDq8r_q-_!#pF`vW_w#DJT@>jY0X09mE<s_I<zct5%?>xRnwbI8y3JPzx9DrBB5|-sXD<;w6yC?So1tIO`vU-ckso8JCDZuLeR%fW?{$pJDPa0m&U3kb|baLncz%3rHk2baNmvOCI=K-Ar`>kCNb6KMUFf}8LTC^*2FCN|MYSb$#hoH#<lr?F}=<kovb5hjepre!i#@~kYxc3^S~SJbuC(~&R&i~FA4KiULkiA`8VG_&A$%5*6n09@f{_R9}|YxuptN6B;lZs0;6oc=wigx&sKUCd(W0klFcaQmBt^CQh$Y0e;Hc<+y#pj3?{^mm{{{3;wPEDVS?W>M%$sLVSi=-nk2wB3WLc|1?e`TJ5%$nIVI0|zP`rC`J&9TOT@Meb~VfFwryyb@sycR_YSm^x}z@zPfC!yE|^HcvU(_^>V|kDLPuN-ln|11fTOYZR(``%Y`K?AVc2__V#h!XcBCIcVOUqX!i3w2WFcal@4y<(qwXn2VNNP;<VUI1j;-1f9p;+Z;kc%2jIE$ei<dy8gd1i)2@w0eaNRC`9(1mbcr1aP_SkY}DpHPAM8Q^oflU+0H+GNQkY(FQl(be*k-Y6^-Yp#R`;iX@iT^o?gr0Ky{o_MFM_4ZZeP3BV{l14qI)3;xp3^DTOvF)gr?k*l@|HrnLg>eqLb4OBrh!I8o5@vv`Gu~I1#|JImRl?bSQpiM`k)`HR15EgW~-(9qih&Z+5Y1`{`vyzSmMc(!MOvpE+*9lE$w$FN*7eoz$?%Ye3-w7(};3cq6;{6A4lp6M4d08UjqPluct719=D)kboxk;^#E{KP;llr&SUIEK$vi_d@k6r-pTYGB<5Oz{?%KwO2De_4d>nP%xJ>me$XP&8PO|flv!d48hGO}mET2<ZnRxNP<Q2`mehW+dHCjZ9b!UVhkksvHYi9AY7^F$xe_)4m~q|?GxF~aIs0;p^M=hqReq%!&dTw$K_fdizE0*$n+LbaF9>-|zl=)0Ta~rzqZyeo_G*4-&PDZR3l2V><c-Yz91802F}==e+b7)T!MLzEtn{Tar*Qs_lE?-;QCAVO5qC;dMi4;7AC0rbbq&QxmqQ0M3{Vuh%<(p#oLx=~lVt6n3{#Xtur}GQA?eAGy@9}{uEs1V_qS)C4LRgQL?NGGFlFFKMYCQP4HXEZ>3X!tt23FrS-lo|Lyf84(e%$78ma|;{aYHK-tb73mr*m(+6`tiso8wW*8S(u6#cC#_)63BKix0++)yb^svvJoZ$gd7_zs8IFBlSRk^-KzRAS5xLYkN3aKOe~V(sXB!eFx7Ih}$~<4GDSnkduqBe&@xb`Q++be<j{R14?<^mdbYr$Y*#&JE3erKBovgvMj_;6#E(_JaNN5U1}G-2pV4Bk_r0*Yr0;L!-L*GlwOa-cGxqG{lPe7(aFraf}KRbk`b=5H14-2n>(HtP)riqTpSPKN+@F@0<e;Ngfi@nWX$7CQ!xZ{R7L4>%DJx3G5kVxS^fI{BK5J05ws7Eb^@1X2V&Q4juyA85=Arj{W9OncB=dF)B`{Teym%0yTQTX5AT1@Idqy^f~J+pSUx5b2~I!#gTayZ_rxtY0EN}n8wM2W|QRtfgxrlL&(TVoR|Pi!)Ae_!<f2YlN#C5yqIRMjS}^<=fL{7P(pzZ1{t-?z!ja*LFg8`L1Cs&i2I<7C_Zeb63ZHTwCG#fR3OeTjZATLNwLGuguo8&Uaavi15$7(g*V8pRxOhZNt~S<A{1^7!8}&66`G4<X=pA%HbgT!NzbDUAh8|yu*T4(MF|a(v93%aJqL#WxlYBGjMDCn4P;lqd;fH3@mLuvRIL&^m|h7tHSjNY5rE<KD}NKL0}dTSg};DdwD2RdMGInCRJ5fg7}>k@c}_aRE(s3Qnm2fTAtza7{YWyu1pD>9)r_v*JD=#NN21ie-zun~ec5jbmDT*_R268SeC`?o2hX(zh`TzN_@JqG7^MHY04&#mv#B`2VTe%;yQmc@RiBi4I(%3%OL6{s{2zFD`-TuK$p;%b25u&JeTX_;EE{iH2e69b$!E+0s|$ty_e;>p@jb4K-%EqkCeHQf&(SCml=qeC9hS7HN(qU22Ib6VE1R=~jJGaC*#5bCcf~8CS>7<@a-yK%*DDLT3^CZ&UKyKva9~7g&O_XzS~*zB;5PDvf%xuUaWPwHi+)%bi3J&zVDeH0Hi>9Twp!S%WTQ;$?jsdlCsjLm>hc{h<5JBu4U3pg2wtoLsd$x8EP_9U`+7G8w)N`92s71sFxUi#*hK#}fYNi&!V?9Ou-QI*@GxW1IH)lUn;xj3GI0Dpiw#&p467-7?`%ao1#oub(bY!1F}&-Vn+@S$%DS5gAY)fWooG)%zBwEB)yi=v3bWE$rR-0^7C16sR}8FGwRz_lzmMBn#wzXRWiT$UEd#Dm%+LL$2bl}PQ$MocyIDe_8YDA&Lp~9jr<9Y!R)@dQ8prn^Z5Lbt-FB4qCn_Z2PUJo8t?3w@PdW!lc>dIsN6dH`poE5(3RYCtA`GIul-lA#+Jw)|iTGC#cz%E-z!nAuf+(e}834-&Jw6GP!~3dfigXcY^<#zi-y=-_rYbEtC@V~<HJ7LgJ}bf(<->flaBFx!T5#xyOG0o9sv=3PIonUYhYN_w!L^I69&<hGY-c<L$Yf(G0vo!)p&*>aOA#4x5pBkSQr8L`1T1e>TpPaG$=${V9Ks)J4ag-ON*Q*CfKVN9e!VIsP6j+gc77wlLCI-_r5GnxG+-1L!`aaaE1!HAej|4WOV`n*Qw4^rOAVK|62X6oq{-S)grA-<zMZ`(Iv#=SJVn~Zid;Ej5AlNUEfB+xSr;66ki0z+V`rBcLXF^4^KVLZLrQq&i8m&bIP~#qZKW1gbYIwUNs()VNx$T?Sp#|pcbc*|J@u?%EbA1Md!*no8w?$u5v-*cgDt{)<BxHWiYAc5*bK|iuT-F39|7oV)9%ZOBa<coc(cw5K#o@^y7cvsXh^nZCor!oJ?;=6St-*>GtL5ZZrSYe6dV^ucp|-tUq>m|J3;9|wtlysc$-@fqsyOdmi#=$l<u=MU=<k)2&;Y{xr;cHH)`Ip=0FFpl%}5o;$KA)JgmEk)MkUN)rX>@9_Dm<T}Oyi-?8IUenfl$wB+S|?gSTmQ}V81*`g3ruz#S9HcEoQEY8gxPme121h-n(uYig8luu1VaXUuqgW^MBTcv!<#!+XOf=F8GL6RHhKqoLgNt!V5!!E*9VnQz4I{%X54E&fn>`IsRcbySQ%wVaKiBID0o)$GRD*EBr%ut<uv{yAQxd4aJgx0ZjoZcx_;@8>eg4ml??R)D6)9?1d4IJYV9fyI2nT|f&XL##eyyI`Sj%UZtL<TQEI%{pXB$achse4{$7|Q2Ghq)A*lpUZ#t0Nln{X-;~(E*o&e7s7|*$!gzb5bb_g*Su&Lp`p$b!G<sgs*}+-l@%p+$_k@AVO1WVsX6&>`)z5JxPd|6RPcT82$x&Yh=?D!yhJWU}>y6&$WKtIg3%`X%}0zi~DY{4{kD!I9<HDBHm=q-2J6kti3S!X(d;etX}|JpinCKIUCggd%G#m9T1!d78DW5kR7#h5ZPL1w3z4UGLXTHc8hNmMylqkjS*PW3nmH5ZG=$-H~a!P38;pVq%?Dp4~v4YYTF@T^1cApt4pLjVii?BLhf7?<hcp5u^3n@h`TQ(CMZ6yv4Kmgw#4SX?6gQv>oy8R%54@ilvNnj1xEmIDudFB3lM<oU{Py#w1yM=P{}2~l;y#lhX{M2Ch9Y|MZocUT69?h;@LkN8NmKNZEZQtoNVlvn3#@vd+ZNc*jD%A)oYu}G_g{2!TL;zm-CEm^wP_HdIi`J7b|OsmFlOeCblQeRpiI37qCQTOeDW8k^3<0*<JrH?#IrUeQuO<?aYmg(xa4S9n!&?5HYbRZd?%&oGx50)xiACq8wn$QHT?%K3ul|Z;`+3(r>SB$#W59)Y%JMbT~9smtPr(`5=`}OEOS(!UB?_<Ef4of+lH6Hmk>uqHdnUcME+}M>A>uSowz5158-zHqq!Pn=pB?*y2b;pdB`2U?XDdYlnT+{sbF|myH*E-3VxZ<2TsIKyV#*%#8Y9%?OWC0e&+Ts06B9^}5}pGhkVi4uL&DZ3or15Mv7Tj}~4$KC1%+`A1{$?{o%rY`)tM8N<x`Y7MYVWv?M{HnKUJU)G=wIQ*Kp)qW03zcvAV0@0InvzWEKoRxE`>1`$j0h7h7Q%lJD+{^>|45du78&t_^cx9N+)r!?23yhHV3Os<9WSz68yBc#z!BP~jaot|7p>lCmvvaBD<MJ6sX!E#)%vHD)Kjr`c*p~{fUt$`6u4}r<7XO*5!_H<qGkAX`Uulz!Xn@9?kVtE-$H!an2xVdciQ!Ep)m{5ZRk$%M1mVAD`UqY&YN=eSo+1kw6^Bb~*zQRt40ZnqM_|E%xZ?+Gnl9pE7C7BL+^6wHkNTNj@d0^ve~Yq7>?2|5VWysB`()xE31vgcD_gjNXHxskMVDpycJNJ>QV0)Rz2sHIf*6-}b<`P;LCF+r;fok-=%%g>h$%(%V7bf?wPJD^Vu|(Y%d~w7lD<f~8dq{~apIch8316xYIn)9&0BI*r;ECy7P@HtX^(R~tVjeHgQT(v*5(GlH44nq@pkvCDv7gN$m8!p*{8?GuIsE*!^#)dVKHj=OLm0hV>>{|+NoP+<|yTwy{uhs-4rRz+PXdeVx=)g07BKSX#G@UkBx)#YiTsB{=v9z5JLXW^EM1d^EZ|qlT^~TbAUCzTVNVIzMRj=ZRz1=+?salV8cia&lfB&rcI9SU^=w+#T{eTE5Ka2!0{QSpO<_aYD<|>bneNv=_$yhh_$1;O4J)E<}$MOX1pb7qR2>ViVqgyelv9BT_AqK*^-K-8*wIfCaLH|J?mt)z2S6zc9(&$ti<IND)I<lO(yL|Kt=TLdj=QF4fY%!Q4yMU&40znIiS%2{F+icJ5z|$&GyNUsw)I5BCUGZJmJMpKGb<c0`!NWb*SQVR%Z6)AWlRx#sf*vdy_;DeT{(!oah-Fb2D=T=LzdXvJim_%mVbuF#6gX;ldPq%`k|v9#MT|3trvr=z4W}OzT1c*Y$s^Oh)y5GHKRvlFskk?o9J60x?5elpMIv&I?cZT2Q5?M%nD+1SCXn68AEaqlhp0l-L-f&=7n1(t=Gb7`rC@#4@MP^n8aoc($h4ydoW^{^IDfq&Qb0dzrN!l>M2WgBhz$$fT5D?5iE68c{EJ?y3RXvjyH&->vzUk6+1@!g&Hux(vMHpGzJN6(e>3p$|zOW*Z;>hU&*m#2*+|=GTD289*tM;moQdB9wBk_QP|uYf87X6it}<N@f&O^SwEc0?b2mxAi7o??jG-IEwU<B5EkQs|m;zc8f@no@R(4?&QNTf}T1)i>etD<(_~0b)_bgehcF&>Ne27Un`4JrgL|`S4q1_0q9whkn&QhxW`T>o?gkOfgMjzwA33e{*ser8<Nux=<u{U4#bVPm1AL>twaFl0C<&TzBBIUMB+a@AqbS2s9B~3j+caX>Gx?6%o3Y*HRi@awT)~Y&voT3lNAvF{0{{u*(@EhELgJ(c!m2e$25E075vB}8%;DHlP0FW-T9`txz3G>cgO&`d%jF}fQ0l$n!S?brTn9Zlv|P2F|+aqR|O{bPRW!-{B-UaEGN06rVTjbh*X1HHg?c-zv1FG=QZ$JobrkO9#~FG8qR0li4JVy>@{8f_~T7`B<1t=!wicPVNo`TBSV)ONR_T!*Df1&X`?!jY9!ExD12Wb3pZ>V-uAw@*MQd1Jx0C-M+5U*-TOVUHz5B1?bsW63mq(DbW)H%nM<o$0JbG$MX?x8>CBYK)Tg|CG3Dw3J(U)-eBZhM`IP5(B$@@{a}_TcCS^>%enK-mpJJ0PC6DQBY|0ZFlTHa72=H#UFbpK{1o)aP6Qh|aQWN+<@QvukM{sXru2NjptuvJvMmjf2#n0h@QUWiOa(uluLsF5-uF8s*)w+Ofbn0KrEkTyDlO+z`2t{k~Zswdl<0O4SFeS7Mx?=OlM1arWTn0C2d{bIOYATH3XAcfYMrZZLNpxs<x~a|R#~oVqY0~z2@@@qKpaauH3S`Zo^}u{>Etqv|c+1&}Arv`2*Ff+kiGrm%#Z&WHo)eIBU0!}bWuf||6oggogF<A+R?m|CTvPc_LdQzM3#b}REtrWzYMY#OfRHGv#q6n&jvdUvL-y*4zgz1{R3w;eQ7^c|%HTqL0OsH=7no%_OrcMvgn0%N1B>Ey%Yv?wW@ZTt*`I(Uh>)X3(>me6jsBwwLd1V!1U!AFc33kL#zwF75cfw-sT-Pq540==wpsx%cB{zb%)FH~ee0f7gRY@!kH)Yj&8=bS`b$|ITgVKxSVM?ytEdelMf`()Ky*J5$!!Q8|2<LFgU3yU6#ret2pxGx5E)`)^Pw!s10bO`Tb;%Z)bGwVP*ntFyIGGKpo7<;@qx5XFeEWB3bAI4#a1lAblI3;Aep~La7w8pQ~v*$x5=~F?prQ+Idr>JT|w?_H^^#k=!o$ZLyFy8Ho#acyhK+6C5O;FV(A1jbjIZ_J1J=pRb0-BHDX}eMdOAbM@T<l-GrB%8XGEcPOzE)q~+HTDj2s+cb4MeOs(;*7Fiml(pYt_-E{B*6+XLKe6Q=QarOjHIEoQl5S-QvOw(wH)>=~IcD8D=E#dKht0>e0xqNPYxTicf2hKCAKpf0#(xW`3K!@}f+t`AjWV5<x5(WnL=6W2ErtXwG#3-nY5E1I2C&Pv$m|%+B2;VUGc&*zIW?X$`@tZ?QY2U7~C&nGN9QlZ!N3lBBQ)*Ekl~Fs%j@O`+Y2~9<E>3F2XI>}N!NTqYAE;p$!EMxaYWyp&bwj>-E^{Dvx4=@tz;ya@02x#<SzRKt9T?0@XRVc#5PTmC2DsYn^FGa3Zv8D2eiU;fvkaEhz~g?JAD*@uOgL?8519#F1Pqi#`^Wl2%~lsqzuYq{F{|I%j4Qw`leH8{t+?4lP;HVHYy~z-CYb*s1$P%De~nxXt94hTGp`LLZQ&E)!BZ{mji19NBFH#HJ&OdNL`-iOsEaGoZvp)<jGQ_s7Zf^@CDCsQWFJ0?LE9+YL8W*qy~@fiAO<vK#aOl@D1roY9Kg`p(i19RWB%x3ideMXCl=69=2nxW{9vJ3^*|^m_LM?csQA@GF9cFx%~&u9v>Rz|3IUH*J_Urq@)`8hYAIR_sa^m4;4HA#VcG332Ow8c{&@8Q4Ms{GA1s!~nD^$+$sAUpXF4T~p=QCU<t#dFBO(h;YP@+>7G#6zs(SFZ(dwr!o9$wBr|dWJpCurq#u(L=qxIpT`IEbGEr!QT)=P5z?DX5`%eewTWh9PgejG?_-2)mZpGv2Ls-f14(GN5bL?S&W65<6X%SHsfZe0CqVr-2Gn=T<4<R<q=+*1J?@s?PvLYW3wUhI-EMe^bq5$Qt#EGR$SKJnP8#qJ92mk#weKE-QO#P7@y78U0bRoMD*nrQIx;I%<!W9T5QNONnO@e9W-^bJ#U36-eq_I^OZ_tD|STb}8t5PJBSI!dDFT%krI3pF6buDcqBEwni)we@WU^|-X}wz8rnD>PuQ<pbiW@dC$900_vJMJ4Y@he$!fM2b#vomUuU$4r?+f-gbrXkWrjWDNZF;F>se6&{)ZR-;PZ|6VTt%B#yt+`~`t<LD_Oq#>AOPtQwlHbv-5tUlBNR`j8$%}8saN~_;25$u^bkz?uzv9N>?{LjSEU~CQYF;F2cEgJbsV_6FEx9BcdOW{vM=GB`ucV5a>Rm6J`Ai-xC+D!>pXF2-4k^@7;nVXrXp(Wi4&1iucQj$&!jSL##W21&KNtPI{AQ$mFimKv-yOy)|lnD-^f|72{QlBA!Bbs@jlPXsXea)Xbqobuz-UpL&v{d45XZ}A-<PpW0?i#J3)amf*oQwS6fq7Ymi8*fltj~b&`;9L2=k|Z^La21(;l3?jfO*IJsEYD^L8r2)&OVO`5MyFnSXJO$R_dmns|M!wRbb;fvHP%Khz{Y6c}zdD{&yETLCMS5f8y~<NMSjn+ty7V2r14Cu9fSEUha)Q)yf3h0>O6fO}D*eFGvZi+7p8w^x`!v%0J0@8I$O3{10&C*~{u#nD+)&1*&y#l)RC=1h3z?C91<_(0b5Ed)N|+Wq9^q;}V-+Ly3#06!U)#sTW3T{y8%di3j!J{o*Vn!~NC(EP1d_jdecXh|mnx3FN=QAxoHfn$2#;<;x*`(r@Q+i6tsG1jtFs!`*p0wDEOwfgojpbXE1|o*A?GWjaOWLyo{6)1E;ihkyi8yUqh*zk|fDidyMC#s=K5v254*$R3yY=c_V|6#ODYb6v;+QLipEhEp2&QHnPaA<}l#VlzYG=&IQups8q8sdyyDK>~ViEE(m8_QKF$_fevQWem;9xxKMlv3=g=9V|!&k`3BI<J`kl6&NER|9HEBnxC-8ngwIBZS*9?5o$X!ij^d|PeJl41EKl1j{TAuw^SG}y-s&!)?>z|N;coWWL9u;0)?BVCiMV|B3BiwN`0GWgl3b0#0U6l&*sp2;)*+uS(S%M#_Cs35=%apuTmg#_f^r`WK5Y?KNEiwyX8mC1_I-Jg_sf1$W9wv$)mE@9h5yEcCLx~dpt@WVOGv6%Pe1G<&+#De!l+dnIdy2@%P%B^umLNyY*oOh{S*3fCL?6&5T|gVH?=LJDtBQJg9?-aTxeIs-69NTmYgpkLG-~k=Bdd*7A;4VdSzy$)O%4&g;yRW3DK;QMy_Mq3gr2K+cc5opP8w=|x_ThML(Rw0k&KRP4poyiwEL4+fH2896aLb0qWT>j9&OD$FWWcm8IG#F+csg}DkS{Wy#OmvUv^@}U*R8Av8&GLWWqeB)`LnNW(EB-OzD@m?uhXqMwfTkiI|uCoez-V;tkyu##0j?qO-iHI-Vb4&=kzy&xLdX|71a>a~{)O87pt&$-w7SY)z$(Vd?yi%e9+7-~j?C7c}Z>(3q8h~f6MK%50TqxInC>gp>F;C`536wOO8>b)|xCmv(wEy2LPiI$Q*HNSkfF_5@{aIn8o!O(~=01CY$4LG^&}4@_Mv5yp70nw`um}}G2GPs5*J{B=XEx}dZt7HH^Tg>k@NPyHKz=HBddro#2MSGnllX?JWW|6**@Ba(=@5O(U5*{N<ebJfyE#gt!hwj&n$kbv04*Jm>|=-S?HY}R2Pw9)0I=8!iDpB<*afunAa=YK$n7IK2n^)`%6a`SC-Am19Z+~dW;rd^xy#s(;aj!-D{4w9Q%W)=#pXt2^f<RTtSC%N`2wH<oC2?zCGlN})5*}VJ<W{}B8!XTa%K}NMCn?aZ$DDVIMm0np{Wf?=71Emjz=<bl>SUE6Or|mmMWW?`p`G_Y=`4W71vC?tmHLupb;|G;2BZ}hL1PmnPFESsTzt;a-`*5x8}e1s*!^`$rTeZ5|i-A8Tgm-@Qh7jO`Yk~Q<O|gW(m)DG@aF=5Nen;rOK*(Bgu^B)LQw<<<JULQzBT8HshktrNc<lsFhb$hRD>#V_93rgl}>=9q?eJio<@COQ(I7cZXDT%BvZ!qD}i?)M!+r&UjXk5;<N)t-6e)gD1hNcvwUP9pH2}Gb8Q74l{fZmCL7j(`_8qJ!Il~MOFA?m!x)x(+1U$1Wj2EO3Y#o(y?Co-m`wSo2a@MH<L16-fB+aT8%n+kOKn*Bv6*~L=RF7ld6`H@0|W6M5>9lvPcoH)ogf^sb9L0l$`d;Yl4Ho0~j_Zh7vwfRtN4-q(vd$F=j_4dZT4_#wV2c*xqR_Dv1{JkYeb_K1N4+zeuRY6D9w>l|z}tC$s8e>5H3~ij>{EM8?)7L#m&~Bs5E%YuXbTvI|#aVpzD=_7LezDvx=x2r@P&vDg$tVO~s70ufe=xTYO_$Y&nE-F2C1$`&p4{d=8S5>M^N`KnfHF*}f<L!k*cpqXTdPUd8M`*N6xrwP8kpuBrabc+=yDoJMUagAQcij=A`ybuP4=^uolgeGFLW$Cj>U&b|a>D0s*L=RPTOf}1B6B%a@8&^s!Q}hT|u*w-#(dtl!4X|WBp9UNBRP~GaP!UQf$;n|xYVn?`I*x!${jG_|%d-ltkPJdRk|~kHhTG;)@79Qiu<!vAC@45V{bB}1K<3h*1T7z;6hc73n{a>wU|<0RRG7d73UDC;7b1WG0U9cRfC?E*aInzu!2<}h2^dsY02B-cC-A_6l2AelE);+S)BwlfD;S3hj359EJdDu61P2J9gO0!f8?**!!v_~MSP%egut9^618op9ZrMb;PQ^0Osvg=YQyr4pH^sL~wagymFs^qVS|n;z$|YG!y7TSt;W;$q>6Qu6KW{1OX}S15*%8LbL>OF|8As7+r^esnyemrGvPagBBW;LJB+1pk$~S!}kq?RJ!QG37r-yT-#w60n9Vyk!H|E=|vGz929j~Br=1yG~>iKX7p-Rcj5_WgW^dz&6<>-CswtX@V6i#NwNkrQ=lQB$2ByLS6wJq*1=~^?%LiA;F;>gl;QpKWhDI0?bxviK|4e3|r{%=8-Diej98NQ_jJ(^pIm@*5&%Bf6TzB*OqWo(i?KckF!v>^_aYD%P8=M|ARA!GMaDcT%^5ND+LnHeEY7@n4KmbxjneVvGMx@wl|`Ap)qJv37f!^n_EXkLdzeX9^%A**A&7KKjbd}ehamdGR_JtsU2YE;$xIxV<bF^uZ9#^=QNq1`QVrD*<=?VE;X$`f)VCN7l=Pr-5h`g|v&V4$m19)@2cs<!r_nex_4JVL}O>4S|Dv2+bZX5?pU2^o{2bd()&B{?VY!sNOi42KFr6tYJfCGI)=Mc8GDBoSk~SJ5n<YKqUqXk4#f^Kz6ToS;L6YF!~*IbMMiR;(4J*OcT)Nj5>5GiFraK(8c{`DKwavwGg-)3T4ygY=)sJIJb&q8bqstwel7=$TXA3h~eur7I})u$5_JluWA}3i)g;*Dr6G)RISRF^w%{;U4VFL|8$p^<?Vvw2JH4t69u;$KEM2&_g~^t|xk_ST5yi&ZwTDl!-`+#0?T_f;<kZku3TOshb{z3#poaGAU@)?>G6QN<FA_N8-$fE|jt56wCEEA&IzJpROR!JX3W`q|uqu%MPos3Q5VI_L-MoD^n@dSvfQcJ|F>{(uw5nX+&e2W?qy;?x~5<alufVMwe;wnrUcEqVc6-7PDLL&`htQ85vVlWHRNjt5h#fp5Rd8>|ABt%3~ru(V`}kqnom1O82-mBjig_$YR8OO(E0je1@zl_41X9s6^6~JdaEwq_pggK~<j2JsF{8$QqfDIv*;<rIKm2-H=#DF^wwM!!W}ZP08MQRH`)3X--?GO2V;c`pIi9kMT2N59^o*jYhd273)mL359G1O{<sAuP#x$uFo7XU$KltRGoN6s_ao`iVZ&<J^AZYQ$E=qDUPhq=$~<8SA;X`S=(%ONOA6~t~8$$6bz1YVni4udd<6G{dkQKU8@ob$%xcVRmf1);S@Daz00ZJrpaNQmaIGutLY()a+HX7%IYHnqq@!~@<FYcGBiV^h{%iP%4foUHlpAeIJFOvT9L^p-_Wo+RUSPSx;zsz;-oJ<JdVp{BS^#yw-<v*q?aiRY3EB9y6B3aNEJg!)6IGcSD7}ih<?>m^2y4#Wa?yG`be}Y3D*+^$1x&o6y2O!=hUzDi+4}{ro5U?O-am9Dzc3u+>9P1e~hPV6;d*lxpW*NPg=9>7U3@w#nraG*msVQ2~IH{%wWpO^~Lyg%iO+6Gg2#xL^Pd6#7S3FsUng{QCF_8V^SBn>oZ05*@)cJc8yk1p_xf>6nb$afn3sF^ss(2<eAScB9pOlnHExeka-}5XtvE1=aEek&K!j##4MRAkHx^)-&RaX^m;Zfcf`YY?by>omOA9e@std-klmrp6yj1_nZJmnbdxB&@^o%e#fzsZ3(H7j5WZ{oj?AW9Q%FO?*Azk0IosJeoPO5Te+d$Lz3d{(Jj5(c`zzx;xDt1;8Rnh(P)!pEP(T9^pnwQiKm!LTU;+%aFaZM#7UY8WVE|DCpn0&+5cLzl00CS0K!gT1Ff=qcP;k(ogp6=#pv>Jj2z1I5;rdSrdQAx+w;XuD1ROLpL@8WAb9z{TA1aJrit@xW*wFv;Aosx0K%uk>oWlo?b`#Mdi4}^8SqZf9aAK={x5MLhhz1>^;X-MsIF#T}2abgd4iG{JA%rl&b%G2&Xr)4YaKYjCfII-90SF+43k?io$bbhH42(bwj8LHh5TIb;f&%~^HUME&f1ohYbo|AGL=6iV&=+{%7@;B9!vqRMv{Gmwfe03S(%L&`8Au=kHRe+?WEC7P3)mngjBViXldxd{pUEc{9y0hq!$SrFz(58TG&H!ef*&7``Ve7+N(mK6aBy63p#-8sSg>H>B>@}&(BJ_H<%5N-Ae;aI1h5GjL<nI63oEb?LPJ@w5JCb7;NakJ0Rb9(sIXyZ9xY~LnY0xWTZOzVfFS@37qfvXRD?8;4-;stMR0If1`Qr?5Wxc;WZ)n|LkK2>U>7ueK%pT7rG^P5hz%^nLj&u5pwNQQKt6mR8Z0FAf#Erv)i8%V?1Bpp9C&*eg`(gB2M2L@Frh)hp$!x+R2boc1rH!xps)!XsIcI`i@^mDKrn$q)Pn^k4a8v%CI=osuqlLPhufj&R|f_-h+qLC5P=9fn8O?{G*Ac(Ea<?35gY&zuZ0RQSmqQ{q68?AfCmdo=zxO_I-o%W5YXyih=bZ-I&cll0S_+JgTqK5gM)~Gf-=x29z+nK0|pB$z+vjL)E%5hNrlPM{R~^fm(`c74H9z{WHv@d<yVcfH@8U2^NO;jS!Mi=q2H+bk4<EARmQ6|zGk~lb64Vvp7E^od!}i6qRTj{DaypzAsKEenaJYOH|U*dO@sQ47^?{X@vu5Dl=LDWe=N^1=(MWv(}ycQ?z^c+ik2$k2^qz^KvgsIsvjdN+WvA?sUnsWnX%LIkufGQ7vrpqvZOU5(QcG7XG-Gy>ip}eIDYv?b$?izaJ#OquyCE3%g_zUTbcTli1hbQ@?NScC;2LdYsgrnXe~!=YNS|+S3L;Bge+`p<V2*}CiMmbU3K!Q_0(eg(uQO>Z+$vNAzG0H*V(DOMmJOQDXEL)kr<xJzF*kFsE5p$`l(uqIX@z*x5k|@k%uHScEvDNB*})j{S5WAN2I4(eO+EZN!1IL*r)^#jcTU>0uxjL5Eh6@B7te1#!1DP!Ut4Ah?X9i$flt&G#rGbFdl*!lA;j<AOJ7`0078l9_C?Y1>Ub9tLR`(DuhSTg9O4r;JBFp3}jNW%Y+5a5WaypZ+6)-A1}IKk+23Cht3OJ=V(+DJ}uGdvh-xbJxEq3ib(5B3Y*m(bpMe5UL0qQOjy}n{8K`Q&NQcYN1v%X*chvUHoz<s)>GTQ*}YUUq4%gyzt-l8*3A+;>!y6G%;#+&PP^F98k}R*2XYD}(gZnd7W}L2V1wovxX#`i=cr@g9sAB4G>MrN#fyW6G%0mn3m};;!5Yf&*v3Yz^Dt}nLqqS7G*kV-mIe8785^*~H1IN0K|{{IjSkg8pLLkg-8Jc)sZNcXl8^$b3w-NpaiXb}MLbFln;cO8IL4O&D1yZnG!ZeX|9+bo&!udUNke)8cMZb8QKI{O`F$+E*k!LAAt?$xTSa*+zUc~<7wz}qnqNA;vW=+|3qfTJTmWo_yD21z3Z&-v>Wr*hByAXZlszLyUMhSlZ3*As4`k>tqIUpGA+!mK9O)Xpe-bmCD$bP1xV~Ou%*xgzC*K}H%rCXd!AGwc6*hnrCp1{dje>jxV*#2mL&uA?!M4gIL>26gO%IFs?M^6L%7e4);|P4Tgq8`zO#Hf5t=1v75qRZ*5=Q+kfxqjHo>))MS=E52m9l8lkIQzRRdeAg3bx{DgP2TQvG{y;a8iW@(|sNT@8r9sIaY8}<0KD9zQCjn?49Pv;dWldW&rX5yxanUPd6I^0C3WSJ}1D82J#P?ioTKRksr9+i~W(GIKqH`<F%`p9KTi>1@;C}7Vw}*FE?$FOoY)q$;B|)2nnjtK%mB1?#wjELAt<0@uQzQgCUdVTp@@TfgA~K#KeVsM<(h1!|ojy;-d|k0ty)3bEXurv^Ur~NW`#`{nsGoP}u#U2CAzuZH#RaaP)dJhX)2XV%pjvKL<)Vf6l>bC@$g)VF**`3rjhid;x9f<=BSm8!==qnm|{t-62d`&t>Ul3WXi<p^S~qrx%(v2{AzlKguCHi@OuTpU@@&Ll5eThkX!iG>a9w<3GJ#SgaOGkLgoaUb;jjcMiBiRAIxM!6KAPqEwq`a)IG?5RE%az8po8g9wbS98+Mwgfg$Pc}2xLgLr$M_)0Hc;SMHD^@1VxU$OvA;9DYK*w>HSt_&t&Iq`1&P$hWs!@t>uk%A*3^F6?5Wp`3<DRz6{x5k)%FA6PH>$#SxxxRB_-TosuvQT)>HkeltG?x`LE?Ar(I8X^CIC|0?(gULss3a_Myo!uh33%14o1|UCmhg_2-x8`*NCF{#O{Wgj*xy?r;DKo32qC`YAov^;s8Lgp2@e5F%AwS>zh=GBhtd{uR)F*n$~;9xx`PvTstps-%#LhnZ;cg6i6uRYr~e8kMDnp^lNcRkmER12gwQ`hLYSj#GBbL?+?Rwnw5|^u)nF20Mq-$(Ap2>B$o_U)$w;xw>Hh!Plgg+LgXKgetFeg)C~BVsC!G9)=?wlOCtWgflC{yNHW{(TBrz@KmT9jtxDbyXy8BrziNFm@hB#!mcJfA6OTDlrBYcPj;pW}XpzppSTlg+jcE%n~tT-;;_#MMul+Y14mO1*++=l|Z3zy5@L-pX}diCKD8uG&1Ga@0UWfu^uHc+8IY+o@v=O+x+4BZa_poko4E;%wmvuZ1K%PGM=$^Vz#B;#ZWh$F@k<l(9tPaz(8dVPmW@z%9k^w?hiDYJ(b?`qLNXiR{(s<Qcb+GZ@sv8s#^O^H!(fg5M@2J^;3an5Fx$tO7dLlh~7GorwZC1I-Z%ylN=|3Hj6MPW}(=E4R1h=maX%1(pmr!=mOVq)eR35G4*mKC~d%oR1HYpxzdR11L~y*xa0ifo$k(pIhl7?7QinXP^p$glsp#iy!sK@aUbgiV3EM2vD#epn<de(3YWAhqkSZ6`Q|eEP=`=&wq>K-@R&7V1T4y=<<BlM{%&m0!^1MZ=CcN-Hd0suBG(kiKDRNHgT>tD4DY+qBPLVHg5vgsD0~5uo4>jh$kKDQibeTQnOW6I|amcC1ATtvNS3rpWEG2@DflYUC7%m?v$|{%mYq570h*H_uP*;z4$8^&l%>W%^bXW{C3Nex)+jn?Xs3;|xC)kJqezSeCsp7DTihsjSj~!x7j6_1!HpDe8;v#qGaQl#x6cltfdtww2cuo8a>jdyyM+^5<Hts!rMbM|tq~ySr&L+im2}zRBsP3=XN*7^5!}lj^TWu%&j3gWI)yXb}UmSk-a`9Fd-*k9Dx|-|GzHF9MMy1;OOzBMlbw|H%#o*okLvmUKBP@qADI`W-rfbIWTvSIu#}dCfBUwL{zkSJQcYn>=VPkTOFXCz*^c*8yv2ag&BTgUj77`R%wyr;6JveDjN@pQVCJ&7mQf^IhM2TeboUUk2WyWhK9zaj{if8jJJ*7s(7$T+G|n=syIn(khBd4+17DvQA0HZF~>Z__;D&$QR2=SI8w!zTQ!*s16CZJY;GBmEkEgPbtOkv2c}a>eyT#c=>qk9F1+UBG?TET75G4=L2s?Jrd6asXs`U43&AYQO|2)*!gm*l3>_{sNrE8U>Mphd^h=9wC@h7Ob7N(u&0INYxX+pxbHO#ozD|9@<x=@C^=d)69pz+r<-{--mlvmxAVApQ1qKJceZoqem`26U50tA4M42VN6m>-7FHK+t+_=PjI=k_G({j%0H5Hgoz~6qt+<H?DPsO}i2@Fj)}$0m!pi{@hmo?P>8P^ccvnRL^h+yu@C^V!1A$pbCm#CtP8GOhCYLY#G0fOc7J`?0B)?#^0IX%HdBwQ3=^coy{2M<iY~Xa55<zcPPatJ$?o?qMb!t9ip5FtyMg_8x=)vgrReW~S6B=JMpcM{^-BtTkL7GV6e+};QSWR8b#?}F<Nxi{)-Szf_+0EFwPN;-XNh!Lu*zhajUcj&YKA_5OF@rDyo_u<9obu^nR!4?ZAJ=pxAYvL%1^l^Z9!*RF4Qj5RFC#nec))VS*jx|0(ptj-&SYA2-t-$KjeI32d3+GbIHwfw`&aj*a6$^NQ0gNnA>236r=p9Bs<knC>Z=Z5Z|RrFn)(yM&bKm*PS>g`<PbW<j{xN6(r&$NW4tg(H_Zxke{^N!@O2ny4J0ElPmWhgH^k90s}5zRu9QgiUrME9ABvFhkvGn7LMK^*9mBPxx`d3_+xPqA<h5;A5I2TQ$bgcA<+R;$5Tn@L6ohSa_a$Rx4kC(Sgp_*^0n=r=6goeYN|2N>LBy~QZgw~fJ<>J9VBnKlr|%XONw|^UoDRH(P}Co72$+Q|B@@ih*?(9(lx$|poLrMdBMWQF9dwH+Usu-c_$-+e?ZZRykUvVu^S<Mug_*z7WVeX!bo2uzOfh1f+toPQ2L0g&q*UjzHRmP{9xOL(l>BteI2r-4Z+QvT=FUh06DL`}c#YCFBp3Mx-9Q+q#UyjhA0rIdgi5Rq4voisOETcq<N~^8+Q=0FzOqO8tn}K!n9Rx7H@$m4-MD)7^e6g|FtBm_r`jf4(dLC%AUDpgR}&#RpaH>s*NY)J-&EPQPCS6N=d2hC71@$nq5u@AW@z<=1ZZXywehn|y!d|%#Q)p*)Qo?ZBR5hF$b_IU()P9*K)6c}9+p`u3LRinGKsm_$lUn8)~Zbf2A5_(h4oml65DurB?Roh4q{cJ?#OF{h}{c(^c-brhR~vSr~ulK_peeKvVms8Bk8FEbU}hr5wB4M@_qYrCmJA`Ld0WeZ_=}^K#kk7y{Ut?)yy1ZMZplL`i+9mrjFN4-wmZU^Pt8z3eg)=xcjf|T38D~dBnQfr*67djIf(X#;;!ky-hmD0{9+E1KB1y)UlNr-2rDn$({s=>{sjOxWVfASz0B^lBSvR)19^SGRr1l21$c)+D2dpG0Ey3OAqS+pMn1~Nlx><RgR?7%Ru*C&nOO4W*Rs43ez=C#SHaRY)<+@*T!FMV0-%>5|!4_Mi>JZ$q>t>dH+4zh4?ODoOyDp-56t62p7{Np}d5G)xzKCDAnQGqaMZ@Qj%5&TN7plwU4!7B}}nNrskoLt|djR_>2kBKcLtT=wCWdJG>ge!2mWDCa*Ek*PwP-e!Y~eN}5o+_i$-Fyj^V5gug`0YF_NP<Z_8aHkdzC!DMCHS~8UTIdt(+lX!weM_j$HrNLQ);=*Ng9Mzh-;>Ov)A@cY>HHox4`QpWcEe~(#3vv*+6>T%78=Ous^pHqZ48KdBT9F`2Ad--OBA~b|INzuQx?m`YTFK8L0W)g;8hL!V%z^f?uyeDsoS_I3T8vEPQA|siLIsLRW4N-;z_D9{z!~BdT1y^UP3=&Dv*ZCp$OI-Z*S~GyR*tID1~#+?q$5DqS+*2>!rZCnA$-Xs!|oVL6g>5T7ZtJoE@2Qt=!9vzdkPiKZS**4ly_vEvWux5+?RoVhw33x2E2|K4dJBAxM7|@T~8KT<tBj;Kyy%74zoU(``Ir3?TS*&#iqrp6;0-m1EHG1z6eqEsfpJ5lnUJh$W4-H!%N(RwICarm2d$p(&mxz49iE}lLbvoH=Y-O#+kF>p1Xe|%F(A6!*VkKtY7w6G8>o|7J#-7k9ETb8?s6;1~&^D5<piHrXyPFc#NQ&ya0h2Lw4XyAv(eSLt2tY$0f<Ki6a0U>9SzDre6lGn#xhL)$LeJYgTq|1DnT-MwnKo49k67kz+8&Xv-Yi#I>notR6tuotQMLNe|Ri*tNDYPw<#*Tp<h1%Ptik8{9*?in7QmyVZav|2mNU>hP|NCL=lZJ7{oRP5Za6#)X4DjY+9Y!Tx0wHx>BDg}XKiOXNL>9z}>AYN-ZQnju1xwZlsu^Ly(YCH*eMEetjjSmN4PhOnGu5qP@dTwdc4bChy{3%qN8i5WIJx<O8+U3CafM9>$yC_;Y{k!ewF7FxI}mYKf{-8JknWhqt8Ld3@9$yp3sPFd}oEv1B;+6ZQ*9O8g1QFw1Za1iB$T!Es1CoW)ji0*ACn0s*R8cq5Q2n|X{xi^j0u`c@>UnLie$i9cqLE3hupb?4Lz4lPuP0xN@HjUd-7Y!(@`_{U$$Sa!JazGKa@UDj+aqE<MI0G3353gw{5JpJlEg>PE5>jWI?N;tsCLv-hLR(lBjC5n&8t1gL-ns;8vy;k%oeQcFR~Bvw93oD84yZ~J+ofV98>SIT<<B^OCpZ)@evKK3?f`%_oN01!OwBPeO!6^CuDTp-h01?m@E8IdqH!-nO!^N{s_m!7LNt{t2BNZ-7=%rP@CZ^_D{>yBBXfMLF+xhHQ3`)gZDuJ&JEXN`kbhA0-@Y8V11;PNfYNU4MV7rgAPXJUBvJ!0aG77<h?WwI)RaTkhTuNEq`qj2H_;4=a3n$E0YYh+FU~LxUg2F!fL+cFoyck6q&N4nl@lVI_V_FW(G5i&1=qw%c#dl|ijEoRM71<Iww^U&AWzR7HPT$>O{y^_t6vZZ3!@dmcy?-}rhuTGoFTDQm&PpZn(xN)`xX}mD>+9F9z7)izT?8!t^%rAbBj28&I$9ae%Oy{MCBBJm}heEk=3XNUmAi$J{npQ(y%8Xh#sZYDosz;G*Y{=+q%#UQ`P9szp2r?9*`Fx?6b7CwHoAQG#bQ0)x39$qL*+;`1R>#I>i1EQM#`IcocmO?TXmVPK9`TTW@+@*@oQyI<o!~EIwNa7_B~Xl5KL*<deQB?CP_F&BMIu)lb3H*l`!1LO*~%bDAsK6@pb%Ct?|y@hERAfaPu@bo`?W3`SPKd{YN{>D%>ckykvdkbTAq4x$zU)u^6>o}pr>@z*;T6Qh><KtqBz?+>=jywA9kbaXub_{^|i)R_T<a!>MO)<VM<I0;+0!>f9skiTOf?pUw%>m^&LV6AG1svW&5iud#;gAo$<913IQ4NKhl4=<pJj;hpC<UJusD#H$UTuah1FI)z(#Zy9%3=tlJp|=Npvc8a(tV9E0=(>0*InHS!c<ag{EmtFEl<0+XS+yfL4h~WT{B#ZFUWni<iosQfdU`|ac=V{C8ISIrn#KRu0C!9jgzQ&Nz|=vtKnm-8`=&P}cJ30NV8&w~b~$WcF#P2Bw>^f%0sx+Uc8Ev{Da2heft9S?R^;r0(sLFs9#tczBsVx-LoWz%wsK8$I{PAzHa8BwbbyI?ChK8+B#m-FIzQh2FgL)M$t+L3Fk4PIDOmLu;EO+d_en+a_tZ8Q6nJ~0&`W{?3{av}-LVQGgG5#_O05fM3>pX_#)><s3Sg3W48RYayV&7p?Vi~)USw@G6)zBYjd)puSKJ}V+g3b4C28nT<QR*lEUnJi_VFZv4`udKIR7;9iqd<L3@^d;bl9d0$r^W&O(DO9HgIh1?Cmnwj@0Y^CCOaJNac@PPu8lX6oHaJ18Hiyk(zt}MQ<z-8{%cTrMw7zWp1?(pp3N~<nq9Rfk{f*5(YKEMTwrS=|10sY{h#?n<NLyj_wMJV?W~)HBm=mL0LR*Mb8{dJxhfOV35KPJTRh6m0QiaRk~ezwfwdcy~vvPbP`yv@2IMH|Do9!p4C)hQ27w6P+`Ubhs6ZV!6+ETK&tMq2N-fvXT-bcJB>>6!%|H#T(~@5RH0J%R^baNuM=6d+p3O1GK0!FT>MuoK>JQQn_+(;cLc8@SqQ){;Pyq8s7#`}1!>UYB~N#S=*RG3?0UC7|2qS_m9DhP>Ox7Dr_G?ghDNz?{B;3B@)VHuyi+;p?O0D(5r_2uam~XwMuKK?p<zLm?0hN2pD7w62%C%{K}=)<(xFV)tpica5)<lWE~}+`?2~VmHw}aEloSN&sl#$tBz|^5>VBokI6(|%D1+&%?UH>rnk0VKU{qJOjZql97hQ~`U_ofoTzxpD3bZTme)i4xq>@N<Ww79xv2y_ZvH=ygpr{(0C+cKVI==M~KQ|esB`<1q1i<OQ?*5rv4>f;(FL1R=ChCHDslz$wi^4mcbjLn4>b#R0z95X=o#O~472DyHvM7<M{i3B?pObugBBU`*;#aLB7!4<`T<ieqdU;``of*idA0l)iOtTWMd?AQ|+R#23w1aj4IdFSb9kF76EeO$opMf(FD62EC@buG5hr$nNEM$aR8i<^kh)|h11PRehbnJ$whDvFAanp0r>V>0lWOnYFhWfxry2lrD)2G{L)${457e}OvBdaJbN&wA%1mpI#jq(n-R=Kz#RkY)|eohn3f;p&(htqfowgcTaeJ%1DCBQqWO5EHN@bmI*=qfG+;3qo5nkw2`_uv$*_dx6G>iPEtZ>T4fkAS$GPW6HmwKB=x5+DW{s>;6fA{k`AZ{c_VvVtrutfoaJE{HbTJEzJ5d5%pL7aOG!$D*I3EZ9Dp%1>i)s$CA~=6FyZBs`5HL_N?P+rjn_KWaw<{^k}Ae_YM>clC{~iW;{QNxb_#Oq0}D2a+sM%5Jf=ispI>pM2cn3(Y{97_GLazD4}hom{^Kk^%I7rVcEODs~SG6ToJ>83K?HctbjG_7P#TOx)3}Xu95U{3IOG^`%2IN-pOl2~&4*A5hn6m-y(02_U5W@LqGEDz|V$YHKsiTRQM;EL$umfy!mTln98PXZBT`g0Rc8O%eHsL0gVPVjoXwfRg@-p5B_#)CE9-cCz_z3UH%n7*W}YB$Zjes_%8UAIF&Efw1RXJlLX86>yuWCKlXybA-HM|L>T}kgqOMd2kkywIBkydmcmmF=z`}xSKRg)3IikFbZ|4P#Eult8BmfoPtEBhstWfPVHWv@|lcV6z;OI?>h1pHFd5Z#Xp%6Hlh_ObH-(ARxZRoj=DHpedC=R`?+2AA*Mm9&j9X;ZyN<cc;p92en*j*%IL7mNt;z~u(SE4L(Aw^1>9cBeEJ&AR&+<9)ld0WuX?Abw!M1*DUCt@!hTrYQ)%ND%?GyAw5L;~7nwdlVF3n!mARplzC_#%)hEVNdI&IaTRs4<AByW9Z%R!=2iCd8=x+};vwy0!$W2qv^&9~_am)&goGEw>VU_DFZ0TFx*?D1)@KWdDUKo$+!&8^#h!Jn3a6B<31zt^QeF)SV30IE`^!NlvTwX@?+noZ&U?}KwO`Kx&)(U;8G4=PAkZxM7RS1_i`w;|IFs)p%D%LxBjq=ki)BHP1?~XAFLZ4P-+XJB(l4+Z2GdIYKyr06_tCo=%g_TTbgi&`pq8Oyv^3{r{3*%o^Ivgp1O_0I~)u6OD&Ig8G!hX?wn5Y=oG6>D4zEj<oNko?_GA=prKT+eoqj>7~X_4w?o{tkSS2kI-Om=wZCl1YsTOOwN3`|wjB?HTe;_wHAJJ&*o3KW4Oi_o4#73lp83?Jvz4sF5kS?_^5oNm7#y1EVtre9{d)WCc48;j5*u!gn9_QMdi#cKpmmBA}<ivPz$JQbdEo`Xd;<hoZxdU$Io`Cg~O4@~F;Yv@l&P6{f%XEB79kPH@9|84+fjkCb!tz^<(_M>5=d8n|7p2Q{h#7evjYC4x5-uBJ&DkFX1T{%iHoQ5ebzf|O4FXe_Fhh68K09eeHl|G7N?c2F)W{#emudJfqE9V3qW9aT#;V4EXov0>A=yng2osZr3)m5SP^054i)5Q(u;j-sC0|Z9(F}QX1x3nMq@A?4&cnsS6!771#VL^@Y>&<cerO94K2mTRyto@Iy0Kn&oNT=Po$ZCfaknEeZd+=QZVfYDxsEQFqL0o0NK5ztJLsn`5k`&~9Y!LJ-z}`V$gF#n{INgpI*#D_KP_(=v4A9MsQUIXI;)<7W5Xf?LEaYfv+y@7gd`oMNsJGb{1YvP?{S#tc>K<u;?zvBODbVA^?05<J!54xxF2nRzt+!eSf~>$-&zE~csY6*5Y#29p_lZ3^7+Q=^CaE&G?F&7I!cg|foJ?v8N@*9#F0^I*Bw}=_$|W1tj+zohs?j#x)UTCM`*W~7+gBhl4|xJGEH-s*0;5dRL1Ve79{%n^!bt6F>JDsQQlBUdYxm0wA!pdfu1Y++UcFrLMdj63@wCFp#+A&t=&sUZ{edDFG!xst6~wwQ<92bBgF*P!cI@hs9bjR;gFrnMq+k*Tyri&$khL6h_&-9EzG4v%=nuIoz<DQ01BgW=gJB6ydwu^u5f}i94l1xM=H+0w6UvnLAXxGW#b=B_6kQk{!c};vqDttcfjYH_gyfgFx64VD1gUqvTBdtgma^-BiS@AFZV4D7IfA22^c<%4PL!n?54hpFv^wbWP4dt^tPCIUvxuOt<ZdsIQAqcyRircIzdzw6_2>{~zLTa^+<p8l7!3~~W(b3Vm^db8-P1<emlzWbqr_<Qbt9Au({a`DB5uk&DSE{=vuU^YZ)iHoKUd@6FXF1rlUG#Zx@b2C7;%&5mR~e+?HwZ7-vdS8El7!|Ej4J$;>Eteiexy`K^KL=69r(@jO9OHL*uS(2e~S{qFd?M>K)iPSoP+N@lHHw;32uvGMd;WX*58VYP9J3aC>~C5i?i}#X6l&a3NT;esS?vv9)_&=4d`XNoC5b%n;-sv4K^TmXSbyxquoRSz)vSCb~UJyBvu<z2HwU^;4<6a$zl$-wE9LZxz5PR1Z195l;LQhGh&B`r-e4F@JZxuo_6qyuLR9YJ{V;d=`xZ2MKjrgh*{GA7wP1i0H+%ga$&|O4hjyk1axe2f_)on!Rci;2KsLqop8RQx%4ovicYvKyk;>|Lv@f2?|_knqPQb^|h4)T%gpIK>XKn!Z=AGgAc4OR=>9|pFza3DT5OPW^(Ok^7*7K8P&mng$M)kZ%1sByg1U;KZ!erh|wR{2v3YoK}9_(F*QkUpEMGwRT)5(jjnb`)3e8zz37fO$dnKF5HS{xAz!2^G(>Rqp@$QdpZ%Mtp1aU9K}G&y#CtDbVP-8#+I}E<TqLUGCzJ!cdgQy6$e!Fy7uKf-BBP3ZpV1$RHPRSS)wZ!rQ345EUR9#_5-Tl>>=#Al^#Ap`e6wc(qC{*wigHn6#32yHgQCrsR#SQ$p@#_F3@>DH_rdg>PqeRPnnq$SVvkolK9~33rf-_E7vkpXN;(rVO(4BZNQvtJ>F5B?N*!H93BNG(pmU6Zo-TB^A)F%U{jH;&%x)~Y4lx1Y9sHOF2h>vnY%TUwR~s6XE^5%n1QuG50U1LV_5A<Y*H=9=S#py~4Xk!rGdFg|;%FQ+=6Ps7$+~cJN7&iAwPgejyuh0-uZm<+n2}#UHO}wEUjL$prws@~GuqlX!J;?&7>L!Kb}}>&NOPYfk#`Ri3W{!r+%nx4PSD{RU1CydYrB=sXg__w`1aLf^bDzqx6igSKzo5D|6dPxfV1|;fp`Fm2f+8iT=r4{IlY^8GvPEW&H@APrar(rj8hdYk3duguk*Xv%3n+eqM;PI;As7P%pQLjb>}l=V&9h{blqPdH>}3S%UI|5e*DE0<=b1ADFr+U$ne>_eSphgLD?*M`}26L^oU6B5H|m;O64_a*@KRxz5+r1p8U1fiJzq}0oP!bd^UW8nplCT+?+W2ob_x_83eI;*ER+Y3x<!uDXXOmwik<G0sM7EkqD0&R3$kfs-9!dj>Gm|SLFQfVf>$l1E@=&CzGd`B+!*lVEVgrQ5RDcmbL8;&&-!pGQ{(iTkUAi5QSlNL{0<`d7-=1r(H9rOuaxXr|PfSf?+DOeGx=cDb#hT+zeKpHcm?VR}R1$P2cXw#1dtP<qg^a_ujazZ~!F}E)=(TP4Y6Yc8HJ0!AK7ji{4)LH#t<mC!%SetZnmVDW=2>W2!jJjz10f*;VFrSz&#|mp*Mt*x_KeYz<ET!5Av^%{CByqk`C8$e}9unjox3;ZHZ)SiEMYtNU2d<b8#sNvde&9mMd_bM@LlhZLY1tKvOIFX%b_(VZhBKL}VAK#uyavv1^NVB>8t$r`&=gX!yLOyz;F5$hpgN`5MCKE4!`6y=CfmeW&<pXTQNroQc1YNFj}z3Ko)6xe^REjm&_`OEkLs%QE@baoynmj>Yf<m+SP3V3JKW$LjiXAtMJAei4_(3m1xum-G3p@xCHm%OSOpnl*wo=I6agK8`wwf?7dj%$xgB+9(RH=r)Ko?f8*NT%!vz%$rA3J)ZseI9U8_>hYxm#-#z9RTa7pIKWn<K^1pV@iV#i8xeJJi9qRD}p1^_qMf?;rP3}1Pz&Gx9QuiAu(VAU?r#NRsiMUM_4E=sl32b*By1!O$w5A89W8?4(=RnTAD9#0k-Y?;2p~ihQ)U7t)}MVvKHWaWY1x$UMlq19`2Ui!Hhd_jx@ID9$Vm3zFsKq+JvdIlG?OUz$c0*YVL7g(>MeR&_JAQV8Z5oXlVhuNt?h(j{NKOgb~KdE)Ig3BEvlrbP)a=B<KQbACgRl`$2QxKoxt(Tl)RMnlWDI8(1tHK)1x^zw+6?chFVjAutGd509(4La4K|^oqV`5c4BS1ATn{i?PtK;s9_dd=Yr@#6)0;LFsga`}e=Y`XV`mY(kjeoq7^2%3!rZr4C}#Mwato*#~uR{y$arQaEd!Zav`ugV!`Cr3lo$$KKj_-8XQovGV%9<mhWpWo8n@TmU9{5cc%h%SIBQvDwB>vZ$pF25r$Ovdt&HcaDz{mF7yw{Ay`-=)HaiyU(KpQnnQD7y|U`fIz`(im1dd14;oCuUn%#-+;dTM4l#ce`?#ZD+vj8KU#iw0x=OsJk`f*Va{8jNi9Cq4p%VwUwEVH_GC1$_0UJBN2S|#iy6F34)Kn9?E{r=1W4c=OShwG=n>&~?R{5UoVqarChKe=FTmY^WOa%mz-d-lm-4oq4;uz4<3RO5BQ&y-Dk5(3v5CfOxp?n8lh8<2nKg30ZTlt^$lBA`j}f?uGzf82GFJPUq6SP|KSF*JaOlIFQ0$$&(`aaSc&96}9XAlb)qkfR9?R59@AIl-|7t7?2z`Mb*aYB41HfgTqTO=1)7xFvY5vI-(a8coLfw%`>XSwPl8^hvLs`rjoQVlPFg?XlHjApm+G>`wi6(vLg2~8e#+zy57_RRBI$@6HY8-&esH?;sSCB-E_B#!DHIqHf0UW%+_V%;ue0?_sH)1PIcJvHL{E^<qfTT$(^zc^J7HTJ&WRkf_*dYIwi}aTG6bA9l@!fJOOJ}Ijh+i_qqwWO$B=Hy|r3Uy!KOd;Q4_meXA)VWrxIpRJlyj?nj0uF}82N@FvIU#*?%{ZbLuvz}?idQvBG%s{NOF#~{BKzbz>4L@Xu`N$w7MfFIl|6*mKT)?UpzKt{vqPdZ0&RI-ZpFf;@l4%5Gjh{dMmzA&=_!*ew6i{%d!dCd!ue61jqck)!r?Eg0}e`QJX6&kEk7_T;oM_utyd?j%KU0)^OSZIslM4e-;(a%K_*1BS54TK;RK>kb~Lmh)xV<N8pz^%2mi43FZr?=QbZ#B&_8CvHRT4ud_2}_G3lCZJCx!<gg0f+*ywVKb(yu4<fak(fvJgH-YBQbM~d#nQbz8@A1?pAGxN=1*z?{4p&}sDpTXNEDgfj^<jAvF;2UP#}84#S1s^A4IVP0_O46AC7El5xce$PyQHWw(@RHVL_-^Nuq0KM`%4{nZwRx_Ogd&3t$bl1i-k2!Q~uV3puy#1u_!lfF%d%BPdV65%~9gv=WXqX8w^48%P(#+(GpvTUBEX%wjXos{gJ^lcGZ&*6lpaKHO46kHeXB$5~AUQ=?ekD?%uXt8U_1vC-XZL2c#&MKzM?2mE+5RuqCXziY!^sjB_E9F$^Te8#Tp((;8FfV14i4QU`(H_ZaVtuh3r<4-eJB!Af7%oohu?c(;*!B=g|XjNh9W`OWM+6aWg#)%s69M)qd(HI~i#^Dx<8>QQ|cbWg(-CY!iN+QO#Eq2`|mE(}o|#_W<E05;PRl#$&HyS&H=h;aGrfPxi|IkE+SB-_^h5C|J*$OAw`7oW3^tX(2#@&QNN*h)9d+`>l_uGoym66zAj=JC?SOa$td`Ox7&QQ^mk3R6m<xQ;$eqt`mF72D9<W@-AF!TLON-vdH<gkl6eP~k61kdhENknFUvX<*T|gAoUNNvvm3%BrRQ0v{m5ueb@^%<RgYksvMYvN`GwRYTpz9;AMiwc1NozG7mcKXN3pm}yOW_vr(^+lK0fZZ#5!tx!iY7GT4rrycajuQJmBn;FBPT8gsV{viL3D^8YOSeMuduo6THx`CtWEN2+}P6ExXz^#<X1vTW?UGv{!VEd5L1u&VT6v*W%U!Y$3DvOgGrVyPo7))P?vM3CwN85Th%ha2QBvPx}b(D1xB%p2T3J<(}5vtO4dy4Xk-q9v50Ndt6L$Au_87y|-519!<yX>_Ryqs9}QL0ketL`=<m)w!B0qwKFXSrOYew$60dGMO#;NLs20RwB{#FfVwZxhPJEU3Q&R<cyG$2o3<l57#0Xn*5zTX}{8L+^XJnEU@#An>=AVw_pj6W#JzVL+`|ZZ0tkQbe=+VDe}v<(EYiETgbMkVKe1-CP$9`FMKlw_4;8Q=Lx8Bg}3WI&nFLZwHa-UQJ8}Rq2&Kmx}g)$nEacc}7;hbd1_X_`|{+&`5iAdKBydXWJC=oiYNP-VLg74L|v2;sLIh3DF;?WoceCjEhNtiHNWUyPnL+X1hF?&736Sx=TcOIv|?3R_*4>R`x?R;izl?NV6WB&p@9WS;Zg&r6LaC3!%pvTbn5S674{jUqh^vwpiHF9bhS<F5Mp791x;i+L*iXSh4%J6TXJWmoR}d;VD?4-9YXkLNk2&wga+Fa<Qs9kDuKgwGK;F!0&uLq9DCn6{$ZDK$pV284O8wy8Bav8LOb9`=7wG`q^=`ybmv}c=lpDb*k`;052<QXoKp<sPNf!cW{Pmhqe%<e$`4gpP+?HPA|7qy{ay01zAYytYM8vU91Aj+|dWIYAbTi5|M7Lcds_TjT?+Cx!W%5vSJ3A_EAqOZbJ5!`eO&>uP-|e)<!u^CWxgGS8w!B8}3Kd2O6#AsMPp58rKpwZh7t9lJfWIqGo~H8Xqp#@d3@ve@#o&?*oxzu#9jlNzf}|qc*ahC1aPTdz6>`Oe^40zeUzzjqnBpNO`rcxr`6Ku_GJabm44B`^6w#z<{fl>Q3<4I+z`>r(p?_Hvh|3*7&ueQv7#L)#+fDaY~^otAKtiFyj~tJIUd1s#HC^WvcVXD17XKP|CbJ&8YIcxTRE-#r@yUX!mJg6JmF=6tZ15LD^0Ue?VoJ?ZnTO9m(jr#|#zRYBM#^d*LGsr)j<t51ws)iVCupEo6WsVs3VJHS~vR*QJ0<(DK@3b|F#Cf`D3AOQ>N9%J&G28r70-LbJSfg~QO$QciCRh?+GOH|l+xULZmMfa)LKwBOa%x|@Xc!J@jW|K=U7^<jc6Ya|u2Y=YE7T7bhA6g_co!bhOu1p=w5%xI66TpvKmZf&=?kdR{YLxQ#snFAf~5*UX)Yx~^)A7oiu=>9*%X<Of<SHOK|ZJ)gi2tjD8>MDn@eH2>Gx&$)*AmTnHFr|q{3gz^09*~0l{pgkz20obsPi66|#O!dtsjY_fKNWoHf^dpvr;?&>(Nj9{KXZ)-C(n8!k{u820@{9&i>a_Mteh>LM@X6cbY|gn%qx;PCF+DjwEVHYbHTB%%LC(c24h%G&_HFHqKsAnO!0v-?f;#BQ=tgaKYm2;#av6_D_w!`Xb;V~2$VzzJ==DEjg}BB&E`PChk(GYsQtZs?-X3LcJ4rWhHv7E!4`9S+CS$<<}WcYj5x;NyyjFBo<8Q>JIcDWafql(q(BPRy(~4|b9jD>n*Kl4hc=Ir__l8;spzpJK2VWZE09WUP?s%cokB2|6coI%_vRZI21h;WPu_J(?Ng{X)!axQ(kfVs@<wc3WJ(Ophn#KWDe2KMlXWO62Oi{$SoU)NFcpL_=A{d*EjGWw<gmv=<eay#41PYMCoQxKf#>_bGQ$<!_p>!#A2#2%yPsf>+7zC!`F9l9dB=XcPpZ*aXJ5l=#!%mrZ)bLuL+qz|8zJ$Cg&9qlH1RCI(XQ(Q9x%YF-S(Fx*E*i3_$tNW$2gkXxLN$Mj<<Gw3gRK_D52c!BO)}l1dVBd!0|yvBq&*=JRod9Cp)r@S~(+@(KOq+rn0)?Ezylh>%t>X*k$faM|N@6w`T|cwa$zGs|4*(_RcNP6G5B%UY?GEuqnz8GiC3v<~a+mR`PcWFx0tOAZV`2DTL~9H;TDbb_qoq<U^m;HS2R;kYdWI%(dJ8n`oLvafhCYUxG?-Ig%41woX_p;&uDp6K2E3?M*uoFw)ckQLE4e(SCKk4db%xGnBv^6Z*ylXPbEgE-M}u{+{t-Jv%+$Al$oohYm!%82)W7PP#r3igrCbb`PJz;^9LmRfIzPdtzZ`NhAryMcXv!EFWCix-d1ROiarprc$I*h<;sY21%2q>>Bfx10i00upZ9phJ(ST)lH$hXUMB&>nr_mLlgJM#!0Bd`CTln;vuvg@j5t2W-%b7LrQR<YKu3IPFZz`3B9(~q_T#=+gq~&IExcEfYUysZll>G>_AOck=nbMWdIw((jw(afBx18k>Yr+8>k(&GFJ+){J{Yv^n`QjcCCx#vBx)g8I*-c4E(>Q`oq`KgXJVsdct4SGN8xM3mevZe-sdC!|Y<{+xs4-sRWdQa4A#0>7!4NeqxQCR6~HKatbrr*m?*eo}Vt|H7(!&kz7e&V|?2jlClbvucgPTO0h`GqAI_2wDho~fMJWv^^wt62Z)lP=myrM%_}BaR_@F)gS&BVt$yR_O$%$=Ix)}cM^W^~*}%PyQc&^^6%3Ct2^6~?2zHDXRNRPL&rxNId<4rdyu&o9HlN~av!*s-7{R#ljH|_@f}^3inUOC-IKldvlUq2>v5u<x_zw$t7W$77gE&9i1a6$Gs#*DFEPlwZA(+mCpKX!H_Quv=CKGMDp-3(giY(T!U-zibNU<WE07IaRtSJJ$UoOIvlbOLyZe?JhC>9~xW_TZdLd%D%PxI3@{+u%UexiYfA3sXeL$A@Ow-`H~oA53cY<P!b98>!!A7)WPWpyjf9>O>~@>V@MX@bGwxMyagbaYZ4_2EH#d#CwDchnYX3#LnEs7+h*M*?(B4aCC&3egB9H{fiF+u$@P#u)jlNR%ncKWaHlQP~fcscUDq>KEyxpzc{ZL}#z;?wyh^Hybs%uEZE)Lm1%&83JztHUbV3c6qe(+OhtaVVO1Dn~BPjy8isnU4)K7fMqhqH`}B4zR@{GpYWeE3N|63@SpwjVb<gFDu<fr+VIx3Vb$w5)=f0~Mm$H=N<gg!JdL9y5w^lOp;Nk%!#CIR{!Sr;GDeOlQy8P>_|H`KeDXbqFUl$ZLF!Iv{ODsu{iA--boun7IA4@c_Uvy8X{1s@+1_eTq8R^K!uS0PC;SO1?0->apnH5C6##)az@1yZjQ@|m=p8al>iD0>cJcjtq;qG*_JV*oAGUng-?N<~^cOk(p7R~TgeX4!Z-2BunjWRcelO~#b4rhrMly<!Lg*3tee>@BqMR<0a=u9NM&oe4_oDX_8em|E@h9zW+A)&UL4*lEJfzdzW^$Bw@Zp@kQC4eNTU8UTX+*5Yau?RRbIM&nqMOe}y`V_=&Ja3%a3@RH@+<J&9SX@f8Txp0Ht%(OW;t0#-2ZY)_;0r{bhju=^RP5-dp@U;Kedeq(;(S}m{;)-v(ZLH+X@E%e_nw0odIK?|MI=#iVDs=7TS7-`#l!Zcc=4*ZG^k){@?%6<wyD%j%3V0ZMCjVYsY=$dxS05;-MYiKgNdepN!tEDfAUjAC&Lq`v(pNpaWd0Ukhr*i2W~u(;Y_6Bsq!<;m7WtZ&r$lMm;xp%74xwM@RTnJ~$zaaz4k;9m#*@n86W!@%fuCGb|A8kpfk<rS11^nQS%FG8Ch*P%uS?D+ECg)~YtK-aJt;#4e7oc&HZ4AYT5)yS$LfPLql0L;v8{<r%0gH(AqzQ!xv<R37}QSFLSv<&dxvBrq>TUqYi)4WdMN!$=$?5tg-fO%t@$!GZ#X2@@hnJ2k+E!Dw&>gwJtkkT_Uw-GT#iQ&5BgC|pP;G;;(lV8a`Z_e{GaGR=};7);Y<3NaR`s%zTH<uXNBE4$M*nY`7m$(o*aakHK`j^GZLpbUis2E!7V%f*={lN7PFnj#d5$0gC)Khza}t0a~q2`WRex{v{@8uXzDqB0~RGBVgAL&{(Zo*olNQ7e_0tltJxY<M%$X0!~x)JsNZpn6@4p<Y!Ho@tfE!iB0b<PZcz!;l~vIM`c8ARr(rkE$!4xK5ZIdY4=!gJBC)T^Cmu41~$>VkAt9WG>RBRp6Gj!f<uDFk~~>y0nH`9hy{_E<BO8!l)QSvT+DLhp}nqO>;mSmXJ6bife;}+rj!Est*kwXoL_|9O<SKOhu@RhzseSt6B1;iDp$qcU?PNd`>>sItoAqc-alw0qn1Ar9nDET~v_sV6aeNI1C2BE{k26fuSPc@sU>+afZCnx%OuKC$cJIgO0U)2Q}2Q)mewBRnrz+1b=gg!Bul%-#tLLl2nmO64(XU<7pfN0}y~f)qoY?XqbqPmv$9^8%!ok;Q?n^mi4eK2z4bpMNyY>l!Q4HkBSQ3-HlvTT*XazClahd)rgG)T)_@7qGJvYBoGXE;J_3UP&2VLBn;31Iy{J|?uV4Uk%h9zFv|Y*8*eR@9*_nD2Lh41r#clCPDNb`SqNDRWv?mfZaA@R8yfl3^w_CZDRK*AlACBcQkHppwteh2!Y45nfl*{x^Y)0M1ZmRy>&w=lN0>T(zG4=c%rd`-BZnlc(6~X*B2(<q9r5=23l<g5R!artoW)XQWT_|}sv?zCRSOGK)2YeQ=o(urZT`H=aKg^-N867ny_Yi5u(1bnptKM^VBHAws3UCDrA28Qbu>En$nvH4Fn#wnlrIu>dH6#Ywbx+e547=_wAG^__v4<?nZEZXwL{)0DrM`3-YSZO`b7|K<SnI+ss`cnPIuJaK5mZX#?+-LZ2P?<PSq@2T6M8Rmd?%DsY4G_$?a83nW=Xb^9;iH6#3e2Dj{|@7kAIc0tC{?_@`!69O<Y$m29v=Rd-~GS3L+)#ad-#RH{;`9Th6{b2~9Nsj$mKdwAFjcCNL#bMu3|E5>lvx_Y`KBUhyY9Rq{4OG9b>G8)#!IGgUCk=l`0Zpl$K8cNk{Fn93d^zW8&Q!OWImBpfgoJ>t&h`^$(8VgFT+xS`3N*(!19gz%0hBKSlZSLpmYMFkh{TYKNOVKW_Agf*#wjQ!{4CBFA3`&Bklzk|?jMR$^3to$^9Yu8_fy{-3#N(=LDsRvJCe7HObsm&~54tBo$UE7VlKQn5kuWXeED(fgoTXVRK=-dn(8AX+55xk(K#_!BCho9uZp(%QQ%=`SR~SsCC<?Rv@$pcT3VG$634E@bO;ue6m4?P)9vDnTakUI#6KCB$?<MLE+3xplu}})5yq*4-k)uSO*{)T{Me1UsK+rWxgDm4XEs)Ah)*Xd4p76U?xd&Xi2UUcw!sdnCgTpQpvD?58p2g#H4MxsgwG0d#kb8LO$|9)`frhm=<&;sR06z7H|194Gn+h&)PTfq?<fe)>6O{@xZ)jXK!cK^n;ltF1s<7I@_;RTgXW~pef?zRMRsseHevhGlf*XJ`M)5mBcbGPFWyua0!m;3lP&RxE_3j$fRo!OFQ5AIF#>GFJwe*HVwwn*j_mx3#z)&HLJTTz`^k(~*!{}-B{f`VBo(Kx9fh2$g0$3n`$1(#0t52hW?s=>A@)CagZo@~>-qee8fzM#U+%*V^@v(f}A0Z05Yvx2qrf;$xg%9U!;8PbxPELQ=5Iz{|2E+GAjGot>GYW*agQCNSmO7jf%1shV)~416?RDK#;>eOGd>)_M`kdJAl&rAKH@x)9%uZp#rJc&Smu)jieALWjC8fjh8f$z8j&i{wfUiv(?l>ovs6vGaS)V|?nM@4Tj_$ceV+bXtBTN**NQaTpx!j)p7>zs?S*23J)CU{JgDpBNBp4Kr&YK0FNERl}{h-&lwZ!0Kdu=#8O%wbYY1=)k=CYY8%<4jRHdo!?y*Ah*l}cqo@n{U<X_2KM?W#Bz8c0DAvEpQmey?J%%UK>z<GM7>*~V3UTo<ehQ2m!G7oO|FW7YW`59X#Hk&(S>ldOxne5su0A*+~)`Ou#2sPuP<Iup<U(?9?qAdraz@_0BLPC^*Y^L@0T2UAUrg^J{)s5nJL6bvcC2qXp+02qM500RK2TFL$D%9cw5tpC12K6Q7?yc7|<rVk{*@Rd@po_@G_be;d_*30#&Y>J)wzEl7O&zW6h+-&V~gl7Ir)I3?B22{JjI<CJE)sd%1i(o2M8+N1&IoY*#)SWKsyLe}?eeNbMpN1ErU&eUjLJXG(0ID->Nob0MR9I|^R!2oElAsCdTwp2Iyj(;TfsXbweyXYwnvqaAEwcJI6AB<dsPFdjoV9hQP6#O4e^W@Gs-@obu2&_bPg)5j3QBGB2~8O-_=W`u)ZDR?ob8mNl*pfW1ZU|`fXBhC03@)PikQTPe+Z}w%Xd-DG!y44U!e5><;Pa9fL1kWgvx;&KMBPoT5<Rf8m`=+rYjrAl&V<Ps<VPq&KLYwYAk&?Tz8ue56~Kg`C{~>02CO)fU`5kM;x>@LLz>xAUxn*b(I%TOkF-#F4Aeh0vA$8cw^8?R}XS>FJQ}xdfFB<7k?LS<EIr-_MbsO9UuOUZIwLVF4OST;%JCkEzAfSXlJ<Rb)Np(v6>1r*JD>7GS}KDIj!-+2-|Qp69tc-svik1alvgoMCx?7QC|tZUlc_IUq_D!Rr3z-N2_e9mW@-~%Au{=yTN&+Q)#6^apdf{jWQZW*=gy45!9E7DH#(E;-^Aw81uUYl^8ZTn9cQXFZbosJ9ljf9LdZhTmW%LFH-HRED+s<wXR8-za+4co|}o5U}GNf52UyNi+d1MiqjQP=p-~V#UNq=AGLL(4EHMAU1B5hez<{YYJ^XM{(}>>$8J?F=Y`af$HqRzxWR0Jm#f>F$MPl`Pkcr2cF)BnKHd_-$?P(pVRp~c3{z-|g{+EB;VuZ4v4hq3;Q}wFap@f=0y~#ActhtwFQ}25#zx@MZG|v+i$rICdioo9j<UwqUsyN#LEwDJLc4!*3{BES$#0R3(zylLrC5|ID9&axZ(Y52*M^*V=7>Dx|NS9Mf_0Wc5km!KR2SN3kwi6jqah#yNDzA12XNEM(y6jIX|)3s1~kGScvOXXcIX_{1`#_VBbQ42VR71%$QiF8D{@!)OHx2AEZd+<HC8dwi5R28N000Ksk|aO(l*A7Vl<nTDhiEVVr#@mSq0herxq<KTw7?|8EnN*q$5|l8$gk<o@)^<{}Q3i*X6p%1ns|Z#8pfO$RrkbVwnO0YQh@w^t?4HweMqAcyv)fACkQEtgd0B%OixAVbJMm?GZX3MgvyG4OZkeB3kdeTx=WcuIJs(ep?OXV58<}lNom)|F(jR@!3X@mSI36L>^Qj0+M4o+ZC^t`2axla7WeriQ4#S*C0BNbe+TCJO|asU>KM#rm>(-KR37%Q5RcEWkw7g*x}!s5?s`6bhp5wZ&8#Q|J~_S9Fjp*Aj<nutb{U)z@fh)WXz1AK63>yysKMW81U+&kSJf`^ZvZDina~A>1a9FN^!PXgXCL?3Y&jIndo$=c|}cs__W{DaBBm3(_HU<a1qL@9TYpK+VOpC=6-={oO=_%$4x5m>@1a;SG*Y`!O7C%Z*t?XB@>94kVq{ylQPUuftFsHSPnQt8=13f_W#3PXuI7K``sDjf^6i+6K1cu_4H&Ct~$Cy#N*82grK>DzP?<I;;3nQbNQwZ%AcVB?r>u5+o-_6K-#1)S#;Hm-<_hFt3!lTpwwJxow_-M?i^_mX+Y2bhz&zKYS5#Mp+?~-TKR4{0*vB4>b+NSn%C?v7dxhK{0e`^ityxM541T&p|90LPVE1JrA9NNDO}us<1%n!_fw8UN8ergRmT7l4wMr-<_{r_dZ3(g0B)jLa$=f5UpFvT9vRlA@--liw#FZ#kxp{|6!LKvC>6!xjE!*6#JpoM`i*dcE3lw}6P!z7a~jJJ0ykXBZNm)S!rf0Dlf=MpbUNWk->q*nh3&)dT}Me<LfC43hMf#O$r#RAl}oCF8(8ptY`_fK&~pLVo|He1YRF8Qp0C_ocgP!pp6_j9#7`4UVwNW89?(r>_#Wv;i<c5DrmohN2NB9Zzn&}^Hkde|W!o37*y?Y-J|$kkrqF26kvEMHt`+_t52rPp4_#txO_XV_c5@iLKQlX6L?frFaQEC(p%&d)dtVNz8PTe*mX3;I^p;<p>vZK+2dmc4^lPHK%M3zLQ69g>1NaV5<wbXRx>Vgxe5jd(+t<E!Pz&20NuRx(FNJZQ*3-z~tQYt7qYFZBu;i|`0?lg$fc4tf8%^kcy;SY6CPd#KyCRm%y_&w%et)^BqE~Ye*;BT$5iKb8<#1HlVRAIdn!W)+P3Q~xf%<LAsiNW<lD%xK!{H?5KVW#}?_D~WDff*XvIyd4K$qVw(Yy}t`U%gNaL;06GJA|Iob+&b1_Hp(S(`;?tr=-@T!;Ydj1qJFm+h3g3t&d;5oyuTh7G1m`rZI@$BW+of51$vjc7N>P$Jqzh`M~!pq~sd16n$*6&DczbhOi6LD(1KtU8`V&XMaRNYb$*_X!S5O+cl=A-~+*;l;cQ!|vSqI&jo`Q*+ClHK+_FNKvI`I3X?Si)x77ME>9n*lqHEy5({SpT8~yT2KX%5T=9?dtNt?O3Yn{3(PdqGUDpi;i2W+^NnZ?{s{^k1Wew|@4ERkNy_fpX+>Q5RiW;d4xN8UOht$4?dcZTrIB=<9^-aHwo8pcWl}nK9U|<io)u!6WncGl_vA6x?bA5!bSn^Xo6P_AbPqCNs+(F`3kHv3P50*k_MFSNXu@Wd`fM9C#?4IZI?qYvT&R(1jZ3}Zs2js`yR8lEXiH(*as}D5<4HWv-)qK|f{Zze_IsoKRzKl%sd;#!F?strWMAm<_ZXK3LVi((N1ic+WccV|+21rIJxmMRxH{EApHHAdE8nAC^8bx=;%U|lk>-=#nvx%G?(=cTF8c6^L(XM@v(0$WL4P7M4CnpZPv*L%EN)5b(OB+i>dTCT5%)H8>(HaM2xC3zbAn8Tam93)(Lpo?81D-4{xDM~)kxY^Zwc*C+|FbIY#bS;aTTaWvQg#>lPY5byKin1eAQ6%GmM-1Yf8k8-H_@efkFp<qj{r{YcF%Sr8n(y%D#ThH9x(V5K0(=@4)R1K;p?UJ1>C=&NLK7Q#JVGXrdAly_rU^Aqb$?3ou>YgmGmyJMV0vp)Yoze%!z~asm{N-r!<jaJ#W;MvdSF^1I$Vwv~}yF0)xrVEv%4FPCI}w{eh`<t=B2N?c#W03eZ}DYJ*4VyV__F5(T9N<MhADL1G|AK)>5->7byM+b!%m`B=lP65baB~6^Hht_Uad@8K~Lz7h3`>BjxY<)Fm?v7Y7R~h6j)}|Y=)#eDiF5~z|JkF-zGla%rZ-E@HI{5WqgXy$qFrd>+V-#;!+ai!Qtl7Tg)eTjglF}V<<Fm~??WMGU?W|Ki?>+rW>Nkk<ECRtw8;7@1TYw{Z>sf>QRa6w7x>4Ab1k+PSdgP?$sAQ>?J!tL?^N9FjRc<bCrn6TlRKr4baf)EksAp>Bq1}SCLbH`@Y(TQvJh*L4_O$D3IQ;XHez^rGRWC1b2u?V_S`|jVcXz2Xufb<eDT&ue_<r7a=8<^BEoX?Uoi=6TdEP7xKYNbvj%_@3xS^N@iu-pWJLq^vANCEs7~L?zyF^ZV4m9Bg=2N4U!GL$4V(ReOwP4$-t7a}!Vb(dW!brE?OaK_QMTDsgsE=_ubNs86$IC~HrFkI@L6{O3Kn*mFDVZ<4bpR|(f%43!FIz-7%{0>CxYCe74H=tnwJTPmc2pdG(SZ7+wQ4G%0=qyu)Jm!-B9j0bmvtmcVEJ$^mdu6uDE>z8u&At6GyQ}3FXmee@s)-?o8Q;kGYLuf2*HUWsL(prlS<a80rK~jUiYE4eiZ5k{V|~$9*q)?OdE_&rV9?dZfM{6tH*hv3Bj8qSM_zeqR_}=kHSaVP4PLX_-ZA`QPWwVoO0RGE*LfqwJ1eo34X2%ayHp(nx7_HlD{*fEUU0XD)~2!`CSr%BPGlGPBB-3T{BIy6%Pdv$)HTLlio4^(N&Wy92XQPyDVb*MA(h%C4R%iuWgUZWL_sYC_MSY8_8o<seS~lo#YAp08Cj40ope9skydoyW1uwH9y~x-a~&{XtvIQ2%t9wK(_|xMQRhh2LW)7K%II+s7sE4ml%d_u#cjeItw&ysU1O|j#6k@Va0#$%9;AW*>G=XoqE-jO9RC@Yraj|-SVpiRw7HVvBIh2Q9P%p2d2%Ub9JUlYKaAnhKtFQRc?+Vb$heytDb@~_FW}PTDIk{R9@thfrOFgZ|edZK71n>w`-1I7*#V^*alvyhD^67e1dEx(7}xu``%w@Eb?ei)G`@RQP7&1&xWn$soRE1GUTJ7u0YzW2AI1m)WG>FgJamRNq>AFF2JC-239FuR%lR^makKbwm0K=$S+5dt;ZwD*?xV0KZ0)Wgl@8-rk$T8YCtU<67pGUn?w-}I~sC>;jpiB4?lkoh*9VYKP5SNX3DtqHHeo66C`MxVq@MY-Qg>>yOV21n4^%!_PsD6g=i*8>jetVq93dV=dl3==wGuOoAHRiXILE)@XPAg?2|4Vsx7Ew%A;U%xAML4p-C}Ipo$T^(Hti)z`bpxG(Q!A&^z&CMavi*mVr$bOhq02r8S`k63tYlXLI1aG?xExfox+!5d8{$;-NC%Y9hcQFqEqXa|QUpRunl4xQMs^0H@;a7y3g-@HOdEmGhmiD%p^HP4j;xbvkIv&)T!h&U<tIX6fK-KN(IAx~)jG>LOVrTJt{5Pjry|fqxG*GY9+H;?CZyn~tsB)O=r6?YD)EmQbmPd}Rf(j%FQnrDW7-!5U|fqywY@rN<QNL$MM15cACZ3^YsXu0Z;O%t!l_;2YEf<Nh}RO=<h1GY-OtvM>`Su<l9gGENF)%bi%zaLj3<d&sKLx;$jl{d0pDr8h*6SruuRcKPfQC*mW%I1ygnrZ~RG*BjX|5VS)R-~pn7A5vuOJD4&jezVKzhavyZXD<5EDm7UKdc7ZJjVOT+%i_RMYBLMEZHs{0f)tWNdV*(a2Ui7@InQ#w7!qC0iA>1j`t%C+h4v!pkh1GJY{XG^xf#1HBDW%xRYHYK>fZ!~x;oK(^{K(0Pxq*09Arb#+OV-RFCPqPXOYtKO9X%Qc&v!=oqlxh(h+y-LqJ$OkrR<~oa^xAgXT!es-OM+_Xv9WoJu#k+60<GwOENs%!|p$NNjsjhI(x^_0KjOM_?Z@G(|W;yKhDN@m%@n){th!y5=lbU=k>2)JTqz6B#Z?YVHD~$To%&Z>@8jexll1C%1?LC1|;?#QiAP6;P);ep|tcS`Mmw*n=R%6@5~SAg4zW7)!(Io7bm~r|l6!@8>$y(eR-Nv2ESINsI=xCl4CK@aOeNG){|Q)?L@x3c%Pf9EQ`Ps`bmry?z$yGB<_Vm+=V2o!#1B_=&=b;v>!GA<pvgqj7m?oWGUgTx>im^hk%y*14YMc>ZkLG;fb`SiHZY+EBRT>&NEc0=XW_Ez)7(X+&w>nmVihw8&0(@T{M%RLudOr(T-d>6l}1+qx*YeKj=luUXqIz6}8Us=yRDo+)VPe_%HJA4$*#x*7@DlQ#YQpiy#MqnMO3bygZMl3RBCcQ%e*1WN!z*j&0xF66k_SIN-+AZP<tP+@!xeFY<^gF9EFwad?`1$uK$YMGCOcQCR8E`&qBy1h}31w-45zRp%G8(lL%QAw??qz0xa^b$Scn?0dR9JDZ|8$rRuIJ%-WGRs=da(|-ddANN;L3jY9xFKC{-=FB!589$3){@`~m{xhm=ZdG(Bb}gXa~N>zxZjJPGQp45G4|qnjODc#y#(67(+ManHXmAUvcB^a2&lQTNRK>d$GmPdga@#!nDH{rQn7*seD(P)$AfO^zkx}y^f8e6!_RfXd6M-sf<xs;=x>T<CSra#FQnVf8!HI<>6*g&+uE%9s76g1nL3(5m3b+k<FzzoTQ83IN|&b%u7&u3T^%0vY%F{L2}BV`E#^$kKRtDMaXdy-AI61`TN)A~w!_E4g{<X~>@ZIF)Yrr)n4t9fvJ;tSUB_pkW!IYRGox-%vRPTH<!nYc`~hiDu!Fy7Q$BQlC&WoYk=d3sgGk6d-0xw!`p6C98^_Ka8u&mY$BX9Ofk=~_-f92C8;GQPkr`)0L_!+=EkvZt^>SUUDg6Tkc<zS4{gu>v^VuPSFcOinDOGfFp~?j1At<e*Xu<(A(6QaVM(Sn$%PRUxPBn`2t_f~2`R9X}hRicMlI==7h36?z(b;d|pttYU<&i7b2QDsYlf_YrMM%!ebZeYP5_e71L~0LbybqAgwLHYI0)l76k0LHB=W?!|B^VBgPOq6e=*`A@q<*;6>bd|`^;`BLz--iMVSU?_*`*ICdFg7<p8Q3RCgDz0$$f?)EgVyI#F!qeNlX?e@})u@jmg`_iCv?#Vm)N#P6;;|0e%TabUzelY9EaW!WlCo37>oZvgz1}J>(jTMhBc-N%@?eHD&V(*6KPsPTw*`%;g&@L&%xj4Ou&sH7Fz%k6-IQ@qy{Cx#kOwM#~B4c@{lVP^=Jj1mFU-=nSHXFt`}#sXQEp2hd$utH|D9?&vi{+5}-VqT4Zi2}-zc-zBK0m+DHd*Jky?@U@v1jROh<{(c#~EIjC{+UEBfL@&f+pX<68>jv+3j}I~vTBQ}dmguQ?)nF5qUclW$Q@*2=*9aFbx_$|8AA#S_%;dtApUHjOi^>g&8wG!GiXri!qL}0{9V|~2LB-_v<C1=KZFusBmyFR*XjJ%DZL!nDS!6N4d<)I?NczB5M1?sz*VOK0Pg_}c;8bM@LpxPxW<w{Krpx6j3-?qc66x$dB6)E_MQuGzas^>_(yOtu<QG#t3zCVEn#98Ku_y1FP2}Is)4htCHEw9t<qz}GBbza*YyT!iomnRT?_0T*DJn96K)o45Yd2hDc%n6(na4cQS}`7r97`9EfdYD%g6@l|)Divg-+S0bs8^z+TRuA5wwOx#s<zKbCde+u^|(V&WK4SAYiF4zsbb-lI167FgSm3!$Y1RmL=;&@koA2KCAK$4SbUK)1MUXJK*ILmY5fQ9R~VJ~lrgHJ%;{{MM6D#s4_@yLdNah@spgd<DR#5S62)Ql-m&VUj;kT#P?|4e5sA12ICRSbTdXBlc!PHF34-tblEqjMJ7;N6lsQ?j(p%c~g@XKz=~eNk%`Cn3fca2_(G3lJ*lz9d)R3}S{AX3=#a4F-qiUxQ*-kh)&OFq_TWT`z$UH#T$I5W|00u)0m7io_1WxI8k_Q6F5M*3$#m)gU`?9$Q)ftLMWFMk0`a<@>`=mr94t;UfoX9#bnbBc#Z~-<eX5T<k`d)ZA&tv8k0UX0Z7#*bIB0-E+BZKw%0E-T+c{qhlDIM&K(^06NjymPYbf>1ms+j9&Z*wb!e~CvHBlr=p&>VyaFFc+I#)U;nAL+p&g=--dSftN8Vy5z_Mx(}NR-{NECd=3+U`5(((UV157|LUjN)bzo_fw=kf@-?bvF5@e4IPVA=1hZeP`%z_T%5Fj{12g#zNW;$aa}LVWu%*86)C;(MY;xMq;l}QXG0YX5I%YfOaI}78M-v?g5RhBO8JNZqQ0{*feHf`F4o_=sfHh51|qv!OKd;OLp&vQyq|<K4SpnY8zf8#L^&eFLQ(AP*uxM(77M$SCZ@t63dg;oDYeQ~q<22!pq$ZVh9ZeHyhfkbH&)`)pk;P;7wjeg2b5<rND`V{oz_AaG@N0`R#u8>F2oBCgrnBDA??bwu(DszzYb;nDZ0~o-pZv^twLzJ3VxW-NRFZoVL?*6#`?WQ3VQK5^|mTYbfE?*aK`F@yNSpMg(5-T-N*m{hZLO<S5<t70T!&$#07W$8qHMbzxVt(7p5g<DzVj{PryF-(g_SIegO~&n1vbledb1;U?6Xp@WjrUkmtol$pZ?bR*h9CBgYaO0jP%*cpwHnMBX5i2{MRZ;Cxd2pPRgJ1Jr(j-x_w)Ua~4yN|p*q#oT341OszUEc&qkaX^q4xxD9es;<<qv`XLi4;kE8aQLUy)+?g-@fH)FNU*4A)ltUeLmlUbGH%ysD^3!l9bj0WA!YH+r1VmnlsET3J-OrhAg`>_VJ(yU3mRNT_<g5w1CNXSGtsG)I82SozshJ*7*XkR2ADULwzzde@2j05bnWHP*Us#r9Fimlb`Vg&;uU%p4VJ|@_00e$<fQIqO=go~syV4b+asS_(0VTw`MwjK00k$fZFhzA3X-QvxUiN4-=nCY<I8J}A{WbK;$~}?-ez&ayUlqwmV8;AD*EG5$8+dk9Ip!Cfo)_*IwD)S;|<YebG@cv8rxJB`ej)E!bADNSxHUFv;nEb$XKEeyWFf|Tn;G|0gj%G4%M}=U34SL<xN1*fU_&I$P}p8>ezr+^HblnPGTpv5+LgDpc+sy?mlv77;VJZFmGE-nn&1)#^G8%QzH=>N1}YYKKCa~cCqg-(qNF~?W2bY-qC54{ZK?53-%L9V86=I40)c*lHj-4z(XV_tQ^L{oi9zp(>>dmM3v$RHVi~4i%NqUaOoedwd`q#%^LAtlI%W1iXbP8z62*rQC9Ip;{zQ4Y%A0^A=d`s7tX_JiMsD0*czM88F>d66KQhXPbSPH?LsrV<%p0!v5t})Q3H;i<asHh<5UD<+`A;C(e-Fp;{0tEN$`ZRz*4fMk!KC6z9MrKz@Ry2ntQ(bI>wG!-7?m0pln=?0}gi){49bo(;|H3jh>G7(}TVMy4GWcqwFAIDs&3m`aqTXb|)t2qW4$eu>)%7RYYHN7nHI;=u4GAw3R+~HN|h-K||wK^*{n&yYu^V^FPG$Yq{V16#>1vVkbh#$eLtNf#O2TsX2HzY#9BzVSlZ~jeIqMo*qB0TZYtzt}uv1qKlUz-PR0w&{45|upwne+g}EE7>Rr-CK&}#>HCx@vWNzcY-5lv3zFhwWdd9b2<7#$3IH)A5ZwEY$CV%Q-4=?y^q0K%gN{nVKdLZXS?$E5gGlSp(AIe)m7)O!Gg%jJ{k5@ZJ49G$tgpY-Xo4Tpw={h0Y9Xk)AjtK%;ckpMmcf)a-5N7SkUW)#f|s$A<_$I!vl!U`BjPjLCW)&AjHW_zMl0Lx%SpQj(IvFb;@ZsU?xtTA0R5aL0-7cQRo&po&nN932KZU=VV4q!8kIuxq8_6^FjhE_U&H&m3fYgug>o01Nm%J!iWY37ZhIE0_57zN>ZPhFALM$aky13uhA6}MuDc2k-AOZNqr8v4cdx!_|G_}^HVtfEt-Q6(5CK6QaG|Pfj-nHK#(g|ehGB2z1q7|r+jmM-3enNq9{mTHudoM5qq#GeHvycGML|X;{)P&6yF@0!FwsheR1FkNjG}tG4GhMAwr3Q=CEz36U28gxvVE%Wg<_f)$zH_ZPOk*ul$dXIKq0jp*f-yw7eE($_>B2-=^QH%=(XSZqfzUhr@AkkkqIZZ$aP2?-#ohooIni-D|q7<X!(-qLcM9#2yo6A&ElK46b`~eaW6bY$^RXSEb*zxxLX<@YK1M{Yp2a2#u?PPN$Ti1&L`8o+u#CGqJ;0-5j1bf`)2TxrV;DCvFPp!B5LayP&3X(2x!F%F{=kFxm9n!xPTt#XV(IzWRNq$S1u*)K+*J?GjM{+MY#0H6}{G>KrXZhSc?v?O{zA}5tI{|S&W1xl99Dw;3}7kHdd!wUovlx<~r0U9IJcics&4kOlXSXaB!pQ=4;YQ<)V@+`K$R@tyJkXE*^FT&b3CE2B`0BZr0LRV*aUe733t6iwwrXCNQ%a>Yi}}6#S={Jd~!VBmQkKTGU|UbpBf+ikfiR^;oq94=tW#RRcLV6OzpFj@%Ixzq#e9{oi2UE^v9vj3wXYXcy@oVBl7E34f2QQqL%(m6EETtUPAHhD0IGH{Ah3tekizTle|_BrUT#jyQFgYC}fW+u{@Vfv8BLq2CXn94i*ScUe~6;aor<^em;eSn|nZW!SX-*cb<^bNiMgj2kK+w2k&=uw7x+XxFykwx?%p;8=5H2cq2}MBd2k|KaQ5ep_6x?w4U|lMJ2c&d*LlC7KvJ>}Ug@w2`eVGW8H29nNW>o?bI@^tgNIjh<k}V?7^+VMEmEoKzCCr6RIP97jco7^nk`_i8Wdo_T$?{Z;}fe3*UKdy05f`>dYp!Qa(zwK&>|tYTd@gnQom+-XXE;G@~Rg)W>c>h)MjsO+wzHr^If>*ZeEmqebjDU7}hSyIch@Z95a^&*!CQb|)X`92J2B=jZL?%qaS)?uP^e-nq5v+ZXZI-EO@h(G68z@AT*pLyZ|#U*FLr^CRD#>FJ9c6b`#w-q#KKZUZo89MN{SS(WB<%&}f5qD5*4+6%xJ8h1SrWG~aiG2D&d9V#w-y?5r05GugzYuLrE9lijRqu~L-qLVH?`-*cbG>F>eFjScE<7+c23gT^z;Nx5gYruynCBY3M7qg-mmjVDN!$5lsf;}ii#8CiB~wV)jRl3)G2u)~#QjD3Q2q(6e|hK;h57ijt}KRNX8xrY1%pq<>!MI!d`zN;TwLQWhLu?Tb9wdqJ*}#dBWIXp0l?#%|0(7DrA7oSE7)|<)4<ekxc!qi)-I<<tO2uqj{-M;p?#1VD~{Jz;;XW9Hb;)5V5-j?)tE^HQ=0j3gi^BFHFI{2zVb+tztnKX!r&+DhD&52bfF5d9Ji>}klsC2ssG#X^JM~GSVdv;&m2_?MLi(;E(xliHianGZl$ufb0m|M(PqYf&Om(EdQRDd%{IqFfkXJ2ma~`LKfv{)32=`n<o5E76|bhj7DZv)UWpJPuQbe;J2{WTFRF{bC9u!Zw9Ff}8Ot?YZ65B2Ey<L^limZ1C5vXLSGg@{WCyXVLVS4?>*4v5&RNz(_qn4>ZtPTQQ{<IqET#<8%NIJO;X?eE9<kZWFbC(dKK@#1<%1)YefGsJW9*jAt6d>eQD-Hvu%D4)hMNaztN7RDiD^<NTBf`;0Sj9_^^fY;r~uv<7^smb?tKuM4KjXBBY5fj?;oRXczkp+VN7&dgj|u(3E%1e0Jd}5@eT*(i8^myyhy9Z#>TFH&<`fyJs;LR)YS7LBDD?=?$%a|BCawo?!R!_if~hXPXj5TB`v8aAl&1_NC+<D;s#>I^O*vwd6!G@%cpgR@{XsL!400Wz!G^!HGEM@&xxl9Z)4l~2*g^5(6<PeSq(4wp_X<urWW;zRGQ@z5$w6Gz{qoEkjlCniAjr>)zi%-?M#fnHze1X<bcMGY^kDr(L0pUui>s>a?n;00Pw62f}v0xK`<IWtSU#dF7?ki+<2Gr2KVRuO&DAKKfSDLDVHSK9i@<PjCVDre=pbXYB8mv#zOCiIoWuACa@?5ha+V7grsI^7N^DXY3c;Oh_I2a%GQnn%`$_l=wNl!v{|d<*$5<RY>g!jvik69hZf_`@<eQT>URVSY8WjX?|#EWxYy}yi5O|g3-dlI1y6PrlP^sO{$Ox_7tFQppkSjHNB{#FC*+tNSoK_#5ZNQ*&Nd>KtU~zLUmr>9R!Ufw{lf))^#cw&bHGSqpGm>+jDUP{y1y?q#OEFe%B~IZ=lw?(<HH-&)0?dmOB1rx#QwdFIx@H58!k8!j5JVrXMu1kKS|c-y*UfE)Ccm2Jzf#-t=BAOJ{2pzWvG8dx<ht=d)#JX66w>lW&~6TYE>QfEN4z@$hI9S8jRD16zh=Rqv|wHz;oYK?>_eh;)?}z{xGU&*TgkgRgw1`^i_DwWjy;v2O}|z6Wi_1k_LfceE$D?Z+?Znf4`I5C#HZq0n_^mJKnwV8oFy$6~r5z2+Q5CA^(CcN7V2Vr0OB#H)>jNOoFW=txajJ#Fa!pNqr@N{thF)5#0$)x(GK9GqLs`xFn3t00kWIg>)8&?==KD@XYnPSzMOjzYx72PQ{=`f;SNao$lF~`hcAm=jG_&9ELb)^zne8xxga2h;xF)_|2gI=^TO@_$ZVyK|g28e*gofb?QfoYeIF*pvZLahzOn*JI~qPjseuxZAL(Bj~HY}%@QVA7?*;4sSDHfW0rR5=|EffTYR_`X-~c&x(9?D#?yH&d&RJ*zZVTVGe^pSvd`|1csRT_KD!P`d>Szp-;@#0r~Kay3C@u?qxKc0vbs0FFW3I^k?a9*O&ep*hWjXd%12V9XCt@Mn16BhB1%%!J~lUm(EFd}V4Yv#{JVJ27|=NuSkPMDttSAlBBnt7){n3w({mUG%l5M-tn~M1O)PE0x3?Z^BVCbzlAJQqIWMA!EuD7};!nA2uf0lnX_$BIapZ7OjL1f|gSkb!3bZzDyvA(P@XFQVBmr<MZqHezc}u&=Skp5DF`93SHS{hs?-&1@^|!2M3s}w?W)$T3AAyA`FL+b&=wTMAB50B6Gk5k^IA13w7dEnH8mIEvMWEHj*{w~D<-p*V!}}wcsQ2>&2fxN5HFPj}P0VmW@T>3{z<;<2@^6^@9XfrnQ2UKc{zC{3zHSBKcQ7q{^H#0$oB<EpX@G%*g$+)gxn=0pt$LAzmaFR900N+0wo3mIM3#d|#);+HD`P8Nzv~@ci+*M4B0=lpr-Q(w><%(LTxtd~No#nmNd)M-s)WJBz2&TvAu-k7Q$EPfQM&=wwB~%J{?ZlnltI<{Z@3uM3I@dvIs)Y2UM$FFD>>B>(JwirF%V<tPo_>#e;Akx-Z7BDL$MMp7V%WZ0z6MaYW4&;OTuEE&whf&@$$5qlIvx=XCFNv*;mmUh%tdQAr>nQZ(~GvbuL3lErCntP-$GHZor1EEwL^6?6iP&p(8!s{p1dS!31F~;I_1VPlG~l_|CgqPl&vW2rl4wuK00yrQ=!eGR>3=s5(swh&%fgDAExpCUML;qsa*Q?Rvu|rPgjOEh7_#LGFKX=ltBI^D;tL{ebS=Q!zfx_fw{>xmDM>7xjC=C=!l+iej{~q-%JF3Gr%5+%r{!1|4g?AVD4CM(ILRCP=wmI_^#>507;7z8XI7Fi{VO2>k3<5|;5eM0%zr^unJ)FFd7`*+xe_6DJqN8Zt3Vs^kR4?NnVPYbC^NUy{+7n~9g$2-!Wy5VD8?WTB`o?Oo{2p;!<sG5uM95gWi|n_=O|uNsF3yp;+$LX?*{6-yPLTQ_;(g52De5BmA2)Ij2&c~-0os`b$%(AVZlAW1gS2~Q>RK=`%EQ8X1_d@@|$!j?0_k_pSZRDhOdgVJ>>B|*LWYEz%?)LJW$!3v`-m9EUV;$QTx?ea<u!bD6?o!X#dG*Q~@uO2RBnlwv65NqwTu76{|<Y1288Fs0Yc8P*SFEk~LeyRgAmr@MrA!7M;C$F7fc0zV1EA`7dE630o%4*tt!jv%Lik%D@km=a9VYYh4wu@o?&{|eh^${1sWa~4Bd;dk5CpWwRmg@*g@0w1cL2&%IgZ7hqdKCGdixw-RiRko5UForb{>MI$^3RDnt#8O=?_xV-jUdNj4`+ga%m)g(v!Un-bDfes82PAkLe4zb26oYwJ4VK3P7%m<F@liD?@wFEqd#Y<W@XlZWK||>?{YIS4pwWqflUzb?o9w3>)AFOMBQ`ejS4~d)z+3yjNmY5FEy4*6c<Y|b?=92+NYpHcwHQ>dWxc!Wm>l?EfY_)6I}iyDn#}71SgoH!s9$vN>Gp#_y$DYEgT8MZ%uC`F0_d;w>?#)2n~HMf>N`ZPsdXhU0kr^i*&MXc8MrxOb~wYa(<z#_lMYT<KzM#s9-;5K|`bg9WyiEsgx}PmXJQ_h=7X9N*2~|*oL?#Y4*CL)Igv=rtBll7f?GK!Z312@OXOUgyac24M*Y;-WS+yYEDouR?!3VFJQ}|P_hk3qt^FQKV8zzco7Lmpn%v>Hd?yZmex}3&avQq*^tHD?O)K}UbWcf$|C8gbKzPOM7?TD>Or~w$GEGvlJT-TPg&nq=Z>iH)Nh04ovA2XSn%cKmPLzBt}nQ<G7vFoz7$$3?9)hED6jqLntcuHPm6CXkiS$q{5rJZe_Rfh?8}O@Rh3auMk^!KoR0Da)xbw>G3!+P6zF!W7%{y}KD&FNUOatz_;fG?P`7SUpKwHw-q+uzB7fvTMf)!Usz?wk;uNd<7W(og;;5#MAmOnH#qQ-M88>7DDGzW!>=VX6Et8>2&3ZMgUlH(1xE~WEf3EG*V2qn5z1=x=cZsnPGB@%%-d0wD*24o7A~o=?Ju&4hm_KSsmza;Y)~JQ+pf(UiHfpb7j_O#gCst=^CCw*I<rg+1^MTr(IBVJ9(=@W#*X<gQ0_g{+7NE{W_Ku9|24os!jo$NLs7^Ydd$0q^gJlVd*cm>I+Se_j<nMNz>YlVL^cY`vAB019`f_}hLGq&zO6?$E^{G=7#w)bzb&u(l1n8azOhsGVy&={j_w^xZQ^ohTkJj-Mpz@r;&`E<E=7^)BZ|ZRt?fuMZ7#lkx783Jxa%YHaj&vd1S`;@2LJTQ5*z}}y+z|NLPxD~tL`IM)DU{6p>IQ-^3-Z6CcitIh2YXb;m-D0zsH6fHK@G7=(39ZOrGM+!Kd*=e0|xQddF$in`IRdU4X2Ug#cVf@PvxsrzN-HzYe{V)DAEZ87d8vLZ<gOatE_Jz<Ybn$(-N~mLgoI2%x@lUfyw(x!j}s|gW3j@Nemz4KAv8XKFYQOQkH<{7)H@4`(`Y)shP`#RYl$pWmXg5G8Td^a}-<<T8dAsMl_LRnPRhA`n6cWyZ_(%se=KDn(GnOb=abJ;oE*;7#EmFxHOX@Xp+$bpqJbHrVv`rX6!$K2b3ZBLA>)7j(&^ksNz|+_8}gl-r;+cXG#CA_P1dQOC$=+#m0Q5@e%37IJ0ZdDHtSx+pAH5`#M+9PBvkOpBtz!nG8h$R&^RO!yquE>K6=x3zOKT&5Ly(&o();p*g}L3h@Tkp8rDs+FX0AWC4&dE(A2ER+-3YqLgte<H|@x$y@xP<U0JTT1!P{Rcjn+t}s2H_)@3;2#UijK(58$U{M_iC!8+cSHAg5sed_c_w!(<V?_L7NHP7=cSm-eP_0z-9#flyN&sa2Wf`c?+fm1|qGwhh(G?HXXZwm(Zm0rx1yYS9R^x;BnW2ab;{OyI)<{<u<oPimuqW!|xserC^E)c=*8lS*Rw{)iOGZf-wh7?_M%_zodkTd{NiE7T8sfR!eLO@<m~ds?DPe~YM%qHhNIzKmF`5)OZzvBd9L0VVk$nr|1vzp_C~qg5FUvPx_~L7_vUSj2L@K_IF_5v#;SA4QA?kc|<?Gl*kvf}b?HltARGDy~ewNm*(UACvM_qtxXWj<bw0t`L!k&BB!rW<Yx>-Fj*Q}NZYKsa>G5aRG-bP8JH}wyE&%73Kt_ljb0gsWG*v_y_A0d<OCh$_loDR+$ELg=~N?w9FR`Rkb+rH_;fI@Z|yJNv)b5kLdqsH4z5G%+iVPCdy_E(5-vf$X~srdWEd8Hltxer|06CE|TaHo!-TUE0d=rXEcAp?Scf>=rJwWg<2h8d$Ncf%l`<$s>WbJSk&-U49QVKcKgM})U5la^u-YJvt$Xo}*X<n<(_YQQ}`M;D{ekx*Dw>=81IbR^}XHFc5hSq8_UG)_q*D-uimm|5||1>9dA#+Pwp^d5EyMD5X+(s@MAbVqRoYo40@oVq1Zi$0;vNdYMvw+}$fT=vw2o#Qz)jWDT3>Udpl5bwIPy__6Ap2RGm$X>fbSI4(z;X#=Y1^ey{9;+$^o$bk{1Nq_R6$#%A(926r`2v^n;9@a>gD?_KRaMG_6ZU_l$@Z&em@rw}lCqd6kAkI;sSjf_zeA-$;k?6O+*p6Db&&1lPQQkwzW{6QAEPSrN)B0mt&<;0M4O}W<3)9VfZcyxxTs?SE6$3ynHi&Jc{4GI78ES~8o4jJ<CFO)!OyyP`pSKyUzv-=Eixi>s!%IXII6ys>b5dw7FRos38WOtkgPyk6fV8lhAjnOR?owrD}vqbFC(J(6)vzqH=$*hQ<1GrRay^dVbtm<ln5$EAePk+eQH9)=Tl=S6vPx0h|t&#8;3ymSmKETtXY)Y<&wNPHa3h3=LKQNq1=mj66=2$*FMMYTDqspf`Ol}_*KsTOT!Vk@nR=9@Z6?8mghuH`c+0FT<Qx8{2S{*B^Fo^elOiIJR}N|`P?IFk>Qz`9q#p0pjvAkrxy5yc^UKYASx2eLmgqB;8%EC5pxtfPzD4xdehBbArOZeSo@BdS(@-MRp5D_4h&kgdQYq{#=S&Yaz$tk{y+ef7wvXwlDdNTji+GY3AIEElBj;JI7`W$g@$xwl!B$z1*(#moh3<(_g$TZemYK)@;k%i#>;4=VEGK`F@R;Kl8A@K9hR6IJVLQ<+^~E>HsP;%DYijJ?^iaCqfp!Um+LW6&<C)u$NmyBsox0(J^AY`hnxA+_iTI`_e~4b7mC@-ZJ-VZOTW$3CFSwQ;F_&ly6ZMm-O`4gaOw+DcTIj2VL3EnW4k|!;q?IMu{W%JL_68>RqObF0PcTSUT%cdG!!=WT$$mI0YNa<-{?zAV-&q5t_IK?8VXE~Bu3Ge=6aQ51H%knQL-OWo?LbYv~6Qrqds{6rOFfZL<VUPhEufQ{8|5387c<0A(U0iKWH$hjAk}<*aG$+oA!v43!)QJAeGZ6C-^Os{QaIjxlG)1Tirl?QpQ58*dVz)a$vBWhz<ZDczha<)TO%hU@DZdsaS?G+=Dn^()B-fJ5hjor_uZqtfXq3DH?afPY6D!%2(SE{wVBL8boxfrOab+vM-bv!}1UrIf0k;Cun#w*Q&~a6Q~3%&6KuGXSgo`SSq?Y5EI|zszhhXA-vM(;>AlLcN9^A?Abi}YEmp#IOb}dJ?f$8b4PF+Hko>(deH}lotfx*D-+NJZP0urM*q0%t(C}S+WZKR+g}JQh&1Ae37*=@leUEzE{v>4UjhQ4x<~+2h1!MmkX8dM<;W5l!>L^x8syb_6I?VjToKY0Vwr?Rd=yK@AvlHsX|}`qNGsgviV;u%lSawmrpq+VB@>c>f24J14InJb{smSM|7lsIr^og3y~>#g$DP{<7N>Bur|xAi2VYm^M0oAue9ld}{^iQe@7_}~J?j~!=f`fqVM!(i!q)kLqS2x4g-^3YZJM6Gi9aJxm$COtctvC|6++-;GlqJtAf~JuIgxKKjWH228r6}M90H_We9+DVRMHM+aEZ1uSWT;t_A#^-fLsHoe#=}Vsa%9%fU0G$l2e%lK}(tG!Q?8ipD1nwTwE$g{aRs@Lp8rYjR{#Ap3Ezd-aP`1O})ij!pZos1t5tvc+ghGY;C$Bo{m7HsV<T(Wcj;)-%Z*g7hS9JgT158j4AR*_Q}r(nC1%*gNr>iY#7B5ufSsHjif|tm4bRE7?iL(Hz{}^mW*%8YEwv6+(87ks1YFErv{7$dsuTcA^IAi@Q7=sE>6_Yceca0@?d&>Vp=t9Mhl?rB}f?0x=3mOvx#@y9O#foi0!WD1ItyLu-vw`X<4<1w3I^|s{lWNxU84?$ad5u@3lKVUyt>oM}|^!LTZs1ME7b6L_%6m1=srDkk>lqqH@NV6VlssXX?pjEe0)VVZjQO>}88OKG|Cqn9e<0#AEjrHYh-_BMFj2>1a{-1(8+s^TDbIQ)P4%z7hBS!E@kJ04FcxcwVFqI-SlD`B=YzRV7ptm|Y9Td10_|+5#>Q=49*zYthkPT#k&<pBQo!JWD^N_4y=*xM89&RgPjIJaJQmpPv2XYu6aBDBj~x6fFr9FtzlHTn+CsAMr*=*u~JzIM$iA<bjB0VDwdhubV^(79%j2qTjz(Ga>wUy2^d=dujSC0TZDc-)MO=ibLrMZEl4PXlzyK3++`N@gO~ithhmvK%JkHc`wCA?MvdFG!&ZvTHJr6WHuoN*Rt(xa3y40pvTG4hKWGxCfQbblC3_~%y*<IKM4TrLMap_IPVB7BUm1c@G9nHSYi-2KJd`laiexdips69bbuhw8hT{j%X*qjRytBzS@|TsHnK_@hJDLSb5Z+7sRJ=YkWWteQ46k!RL`c@`;)dTW$CiOX3Yp`2npf&v4c_l;C(STcR>>cqEV)Tcri{#J-y(e=|BzIN=TP$y2V=@@O;Z}`x%hL$U<b@XG#(srkYr!U$<ena<77<L&#1lbC}E9lx6`0NB%|;ASNhs8lDVDXKH{6hTx$yt2FtDZK7gI|G%rdSx_-Ghr*tE<l&E&N)9c6%~3BRo-R-X_)BoRIj=Cdf7(om0y@&gHdt1m0Z5fNLjrxJ%Q&x%%v3YP)8nOSV|*TCz`&)GSR1*y^47a5;}kB%dOG>}fo1FxSSDiv!|ki{p<2Me>tz58%aL=aRqbu>yPA%a*>fbvS82P+pDwTzVq`*oVyPKKHf@kw;r-{wqwRRb6+5Z6fGthOJXmn83eov|Noh5sDmY2@h~2I7u9Zm3RycMn%=oCWTzO1AFVD1i&A@_Rf&_H5DpiOgB5yI#&>YeGQFB!XiE7T2RQ?m<lMi@assJd!6r!CZ85SN~fG8SkA$>MCDy^;U;H8TH0w~ZyJ?4S`8mRNOBGtOe`pSv!5b3dE+btAydD`Ue0R7&T*~M~Q9Z;8WN9zRuefh5d5FIGxVmP`d&nj>mjA^kDyH%i9<iL-)j}VX-_;PoF>83?~P7<~6`8e>>^6Op;w9|=fLS(xY0s34PXKU7O8MISzu&2kIJ?zdhdi|(+qcH-zKv=r0P?K``CjMK82LP|gl8b_12Dk}@VKwCn{I105C>eDJ)+v@o&Hvz+B{TpzE;y_3_#nUzXPtJHvMprQGPN<L9?pJ-PJ?%?Sf}EcNu{;oxD1~mAL&_-t9ZX?ao}VLYq8Q$5o=H}xJJf^qfvy2gG=eB3C`+jKrGU;6M(70e_gtMza5GL%DP;W=Ef2$x>n(Vx1aS08w05Y;$k9wDB4wWD+t$9nr8!Nzk@&mBQ9bvwcCZKg<?NzJ{OhH^ps}jHg^OZ83mCoFzczfrkhaPI36s&)|Ly3cA*3<51xr9rzaI+nS!`brA%gP3Hd#=ud9=!R^8#<KL`2G9B_8y<?771F@!YPJHLh%qVJ^{yv7Z6G>uw?6+u`tuZGKQ*8I|12)RaoD=uFk+4Gva9D2|xz3fMZKsZhrn+qp_fHrE1JCZ=0Zt2NG0#SfsX2ma`tr0c<Z3{Ipb4C2tSTPX!`JgSxT<NN!2vgE}EK{2S;pN_EWR9So76dVoe)@2RjqPynj0*lCqGzTb<szdVV;%~q4L|$kdJJn5NK&?Q7FsIj5Pb1ND!SeKiD`u?r^Ikn_wP@E4zT{=nW>Ps<#8E<AVV}{HvTUoRIq>`)oQfR<ilkMxma2{t40jV++qxR8g`xm*48agPgY*kkQa(HOAjXeht@3_syg8aS*TW6WUqO7gt%r&at1C=h0?%(6@V*ZJ`zJEGDLt2@dvqS2f$Ht|34eYkB<`GsA=PX6uEeAj2#B{BvFhK-7xj<OQ?AYhNEe<#P~J-@`m88gW84B2|yJMQpi^@?u~}bq5ybIjIs|>sZJit2-Hca%MZqI79o1@xfOACrH2yy-_8G&g`*J9QSI^<TWNl<p6@vO>ayFNlJ$<$n2)g^@{>B}^4afl7;FFC7aVI8+Nm0DHVET9+nP;b_+qA7&Z|x~tjr^<xvgh2>MT|68c~rSKYD6^Yv8)9Kc<*9tzgfK8=o=gd_U~f6FlkTcynkkU1J<dkNJ#|n`WNk)tfapf_~qxe1f>w4d<2pdefa^GZqtwJRX$Im|QqX(x2v|=yKwv^4OIxD7!G#FGxjHyIo=pqeZhoYhgXQ`K9au7&|)(8w!JL=qRsjFmq=z_d$gKa&M^NBlmrWm>`nmmnQ_67J3AIA{aB$XMwzzAP<Co|KYt6n*ZR2Md09u8O?&+u4KXB4i3drBygg#)c&thon6ufdFc2N$QVGRq`Ey;6dDh)$DAv37M#Owv{lIm27}bMNxkykRM^ldoH^v?j11zEo_?o(bFjk+9Ze0u69!Z&i;(--K-ctmNIxeS_H!Mg^<Ku^ihpLx1X>jReKWH1;?LF?8&@D=Lrb*>cHSO_9)6juJ};s&2Eqy;D@6FBHunhRmNuonq8r+X__=n|YA9`KF2zaT7Y}ytwuAZ395u2o>kMTBY^r1?Y~ZeI-ESsUg9kFrHomi71@N=WBPwJ-)ID=kn+7)I21z|Zxaf}~jtnVi)7M!6EPQuV-h>cn)2^m%n%rlml5S@Q(T_06LEp@T$5#b0V1;+SP4vIYdMnrPz`;^BWrfAU`)LJz`Ng~-d2n0SwV0zTF<&8Z*ampsE0bhB-K@R`dO*mZba0wJv)(J^y$?JwW=czI9ZT<<ll>rwFLMp*Wk*t|5v#=yZ1i7^{5Pme)qx9gTag-e21piz)=Y2*y(<?ipsbm`r_a3#Y%4;8+dOpwvUPkgyA&j}c10_FzU$PMM~S778KK{>aMz+=ODHr26p7Uv;`Jl@=I-L9_$?{nrn04stI))U5FDtx3?SUCZQRB#o>~0=y1oT_ndh+kS(IAd3@EeerOWjwOWKu=C^H~k?^QRetyV#*&cN#P|M#|28CBGpZu8K*=bODeIH|vA+0Ue*intLPRD{N{CIqiSSut?j^&ZO9O=ekeG{)9pknmFs#R>(cQGBMU;HaB(QK8oRUP~kg4{xC8*bOj5Z<zeOk)=tyc~t{xr6g1CRVGr1Z;}wC7_x<%ZxvCduz~%<t5hFNR)Ky&VhMN4jg~@$kdr)enU&Ik)%hcu-4dtRe`#TjU7Yw+VU0X|2`5J~`D(xo+f0gV+5#fd6X5#@0|jgFk;-!e<nV^;sL#2b7myTGv4o91>M<@S;D$3J25qaZz1&!LNFkrK*~Lh|dAC)wS!>iCvC`llno->+R{R4gvJ_9O7tkhQ8Kf70zGzF)d+grTHr!>pje$vh(9r+Yg!8}atXgwbYJXax`2Jvn4iXqXRU8*K202`g-Pjpi8OJ}Fo0Q5UxGsGeo!+rcX9Wb2T&$gXzn90cd<S~7z$6O=T4LI!vHijK)%#}OsKLbJi072ZMvi>trrhDEj8;gp8X1;Hd&K2;ax+jEt(%t9d%MGUz)yH&W))&agbUHdy7yj*mTIz*l;;1J>>J~zcziaX*8FVbPfNxIO;gxbyy{ux>Yh0mHPw%b+I)#`)RA2hU;*=CVeVn5(D+F_=Z;JA5>f~&&px)_9L+N2BY3#(+cUqH{NLbUKxo~VSf|?M%ATFK=nfZpg(1R8o;3n$t?*b0)+XNELU#efJZ=$-0>lH$7P)_1fyyhMHzh_~0=6J_pP|&B1N-%f0~gw`3@0d-?4sS<2Qu~p+>IxcAXZX~H4_$t=|gR!k4O{<A)GtWz%xU|ToK1A;6B09+^MveocOuYGBt&d#9Vp6wrDon>s}-$RTmZ;fM6VmVk?{}r3g>PKhIGz?D8$pt9x(Z-3mDt`3iG7TUHxVX*K!NTDGtw+aD{$<dJagMi(ql7`7zx(|oCNpC>)hIky7TzehMM9W({uXoiU~@e&-weCG#@tNO(w4txrZ=Qj+*P((-b8XM2U{x!hy%;h8H_K}ik;TH>La~$H<rJiAD=!pOO1|c|3A|<oTb<7ftrjJL_?uZ;74RB6^Y-(c$0t7&YLPJ#DrP1H#H82)Qhw;T?5~|m(2x-7HRT|M92HYqr4Wo3}-N2!cQ97?>rq0W37aQ{8V@Ze3KVLdV!*54lM+d-Jw5Z`3;6m_Ti-XMV7Jq9deJ;sm`EOjG;^b7*5hT{K@0Ee`!i7s>FO_lEj2A+-{8bQbny9D|dF+U#v3T8HL#BqhtLmIj3x5j?M7$zZy8*6^c}u(Ju;}ZS^Mu(jidJY%ro7QgE1^Nbozam(+SnEBye{_vMXx^q*S{)h;ND$Tna_J*=HsnHz?}12<R?MK4HuXg1}-PEP#06~7ZubSt#EYc%~NVfDpeC3ouK$%C-k)gn7gW}esN^0EIt-YM6GfUyFTc<NMC~gGIe^4qi&gWL~L?U3rn{po?xIo80~K5t|u`zF?;y<gpxFf@0jdAwSOQ5&5N1*x<NM5N_b-)#a6e?l98|hU%0fdEjg%3HAbLWt$tjX_i#Fc>b3z_<T@Mz8DijxeHjas1}41>4Gzb);A?81Yt@x>vfAyZz7I|#rKA9apZv)Q-O^tH!0$#8<=RXcqOQ7-J;_Ifpq6Hqu^6o?N6CaV6;l)tfXM{w)R27I34p&gs>9P9b}%NqQ6tt)t8mY5*zz%f-3%6U)NUv70{V*0ck0>OE_-#pauOAUx(i|*)j97>FjKQWR6l$l3G<z4FkK8o{75_QqyVLj7WrijDS-X|TCoH^cx1hmO;_AsFr`{6UMGQ+LR`>@!Mh<Kmy@%N=W=>B9brVB7^c0ba;sT>`i9QFZ^5i+l@CnmQGIcq)9wU-t26f6%vHC0neO62WTIByyIbMSJEJP0I6<Jvc?hnQ$qOS#7)1XJwtgO-O*GJ812_L^o49oq<PNKV2~HQ5je#a~tRF1RsWckdJ!CwcBIr#_TH-R-`w;;&#vQaW{93XDikqz%j|TsBh+&LEv%?z2<v`L6amIbG6%mV$i$nK|5f~@=!mlG&Re@z}E0}?m;k6gp*P$f25gwjD$AvWt4cgIYyhT-KWurI_ihsPFdhkfW)IRa|oM=|B^?RMBHL>!7WUZPva)UNQAU;@uT)Rt^&fAUq6<a~OF>PxYnq(ciXPOcc!iwc@x}idZ$h7GS|B$l1&q~o0ZyOjwoFD;IRx};UrU<%cli@*3&-Gv>!CDyOIx(JM!nX0mG++Z6^a5l0hJsLh1|k1tFyMKbrcvZhqI5?x`3c6zZ;hU??@WCJ!U4j@an}BbGeRNq)KJw&6n3-c-r7S5JZ|HMHE!F>a9_oqKA<|H9nT?cS0_|Ak9=f}F0U-(rtsNH5f?|5Lxi37prJr<$2X3V<QOvyGRvBNB^ei5GLQgEqX!suMZH%=qD>zpm&_KtHon=P>X2gxf!F<A^{Lo$hF^Kmq`}4@%hT(<#kEYCJ$Qy8H%~se=v)xHe7dj$F#@oLtUDMv7#`iycyS(E+jin&@f#GE{r*Hk8vt(zSRi3x3#@d@U29u<g`_`%qW^xLC0+cs%jURK_l3($>2Ljdt9a=7g8#A}gM)VvEJBQ>&@&GIrY1waoxUF~kA=0$tagDV0hv5CJSypr-3+@nXQ{`IKLmkNK8iaOs~tmYpyCHa@R1qT0GKS&!&0b|VBQcX!9u^`;l4fPVIsLv?EHNQA~`XEn_);B8#kOZVb*=)gk21OP`D!Q>=G#7h7!>+BXlZp;mOj%mo!MCSw<;@W^8QXPcHw|2W4cZCU!h47Ag~L9f87_%+r1n6HuT#$L)a`ml@O^xzlxwg8X`GZrbBZ$QZ$`3eVYf=O8p)p;|vw+z1s3ZVG5Bbqn&uJjLQSxs5|$No!;Rex}(Ux|U(($$_r49QNX(6)T#x&7dYfm7Zeh@$Y5o%UpF${j7++nFad)I2bUB=<7sxDNo;IHp}VE{GJ|bvZuj@2uw`<?s^x$cCpI5;^8Cw+i)A@XUbJ^DU(tRxr{X8$RwyrPa*7W1OVq?Gp-HQ?7DvDUdQn-YO?VvCVbQ{Oidt68Vcd?sqt$!m!OPd9ymCekvN5iJ-|pDp<rV=x7pDb^j1V3#KHVASvrvVWgx?w@WDxh(^Ck~O1|(W8}{6cbGlG^>75iOJ-YrT%qV5gw}BRF@ZEBbT}TzV6xrHrqzy8%bsAEx%I2q8>s0`0uK9^+x!U|&z}WZejVQR))_avof#{c=lQFdFMQl$5s!Af|Y^whsHIDVtC@F#D;Fd!-v&cjzJiV?7r|y3irzUfnozzHq7Rd4ov#>q^AhJGCalse7?*1E%{cj;#<L;|{n8{xgu3GH_Q=PL1Ps`PSutqKQ7tR?p`?o~mQcuC}914#@XH@XaBJqCn(K+cCBa))BwK&)kcuL<54x*Z0mrykKRE~uTyc{2TxIU+o81K|`MFQqEZZndkfTV?bHXN#leWOm1C;6W%Y%Ez<qx_^L)hWba;^Dwb0%{PB9^7Fti5HVnE}wf(#(uC(UodHevgMkvl0n95!A0<d!^F^iJqxx5-i>MRIr~*k${vb~|677;oHrcu>~i=2uwjI{!VP!%ilScl6->u2+%WPmR9OBaNk&r{(CZInRMfgYUs3FS{t|TmrR%e9>eghLfuit+AVua=fH8uV-&v|TZY3isXduP#C;?F_=Gzt?jH#e$g-79Zo@-a6HQJYzS15>l&DH+q3<Skcl&Bi`@j7rH*EUfEzNnH*32CA_unM+tbG@%u7Bx39u?K$+i$o=O_*KQIC@`=KMSv|YuGOH=2B?>Uc!yUky{d~WdTGgRcgatdnKK8$9zxcJyg|sEF2$Yd>Std8a>ZP0?MbzeB8aw+RXKe5BAw^i@L&$Mx=gfKbKs^)CLGckksdcCi;*lJA=WuClVjvsRO4eEkNhWjQx59oJ`!Izp_K^l<5XZjv+ar?CKXZR4OEo@aUd}7B_kz*h>YqTBAOT%4_2YG<Z?!ot89e2r+o6gDm4)9LkygTg*uoA;I`Zj*f0!w8){K(HyMZuK*^S4gw}wjd>Vzxmp-t|kp&oaOA(#dSL}fRvzuw%ajgSHAnczM%Z)tmw2y$OavPnvD#e%C0IW2xq-6$%VNxdb)<EMhRe2*;60SQg)^L|r8H?u71J(Tn5c<-#FyTrD0m1$gpWq}5!P24$)LeqL5C#$_HZ%cJnVv@7#9sai?WXB5>4|W*4(kX<6T%iR2BbIh9`_vZV6oYk+t1)yB*8FG?vqrL8W&cutr$@xE4$M-9{5hc&xjG57mp)v6R~$ANHwXvkkv%n;;?zC4R(lmU_$qoXMa0}U00~f&6pIR^nYG@MS3M+?lQJ;<P}NvX=a6kkj5;rYGaNiz2%c@Lij>Q1Tm@#7fp^ri>kqsep)bn5Cl;#dQj~?`MiN!L48*{eAv4mxIWGsuBf&$C*WGDnhb}2nqA&HpKl~Kr`@uK#Dk+DN%YV3FCV_JbnRw}0P|ws8oG>9GN-)C7V@=?ba`JypVuom#cFH0V%X67Hd}a%Xr9WC5C^S0grztba9CwYYoUh&b(5%tzqAz@^6XOrC7T}YINYg#;Bn&-7R)a7{ZLi&;~5~KzW`7@Qt+ly{)N47<<2~WIfjA1-4@>tnsZGGC(nEbUNU4Pv+jNwbJc>f0s{f(FzGNLCUPO<=&Vb+!H{GUoLw3`=G@L|9-1pnf}X{5tRqpVFe3<IoK{Nnqeb=om}j_C%FeF)IR4gc^}J?@TxPa|Y!eU;!eah4Xx)dWH#TA-yhW@&|JUTgcGm_880}%jz<@0yM{oGp6lgctf4x<hx4Is<&2hX<1_Xc`DVyJl5uUp;`-gdl$zLK;MP}=i;DWn%JX@G9BhUh~1;ZHDYn?852QBv@*%S1?o>jMb0zgO417-0XvWoDdlXL1W=MGzz-2W>F{?EppQU-D#iJoN)wM@EgUZ=mvAfo3&S4G54WmxZ4K_{}lYmB+g)l^B#=?6gU5`|w@zDe>(&j2Fw+U8$Zt+USr3~fc)IDt@Bi^3fCUU#eBqhH`WD=jD_<FgCc1$x3wDm;aPsdyxkazGoLHA{eR)ZaY=bH{+ZncR9nB@4UfXl#M7870_efqHOXox|J%>Og*mpcr|4AHG#b2a~1R7Lq>g<6o0K+>2C0?f=!K!UogXCd9<u<)i)gRRdJ9lrE4>lS<~Ml;Q5?ryTV;;yhcuNnV?mszF$Y7LY{u#M00wjz(z;Z|1EZyc<L2D`Rd)1J@bap8O0zk!5SWSRQBCS6mAo@Emw|nDucRYQf%#g!!fXyGCt8Q{UXr1AYekK}&Sz&J45@I@+1TUou3NPdiK`FH?2dXRA0!ZgdhQmv%JQj+NK{?7r1?%!rk2*Xcl14Z$|Z4%{RddeFNS$%NRzkqG32n1LI~rS+7&?%uPdZeJ4Pefs}&O(-x^P=htBIFZ|{EB?Jp7;JiijJ4j~0JbbZMFfeYCQyQ1u0J0+J*O$RfiY-zX*tN{HLszcI?kswAcRL<3@U<a1moBm{K>ZIU8OqF->!bNt~KI(9d2FnVP-7%0HW3dm`gL#tSrs_$F%`oB<HLEueoFo#LxkXQH&5k(9)^{0AKo`Vjcbty;vg>B!ms=?ryK#SwuBG{_{fyUL?`t$+aLt8KmiWUG|nzN-0xmyV*G9=K^0m5_*gZ_y7O_=m0XT+F)82JG?N@tX!xuYx!<_TaF#yDz))WS22d!G>1dn;JV1P7#Ri#^Su2lin%!*+V)Nn^+uO8Z!;;K`t+;ldLbeXOjkOHh^Wf>AuiU*BvFyAQ8_&b8;ssgDr!;{`3mB#q*fy-ZLN0%A}iD&RKKJD`r-uTG@2grB<Wd^dP6+Y$5fD)$@9FBYekgRiST-bRtDa|29Z6gJw+`mH0l2BknWdyL1=8nO^HgC(n4e9Xn1-SDf_IkGTJ=sy}vD{U}1U6_)CdPU7VxocXU$++=7KzDR4jw=HVVX`EXF%(bSuQBdQJw)E={mSv)(CqZ5&1+v?fe$({^v;%v{Edi*j_2LqCn0HseXmYzYX6rNJ0Kb64G!<|h0u+6#-_jR~#R*>&4HJlI}IK+%x#PDINDUH5Md-u_9bi;%#*L^rP&X5yZ;5I;JPmJ+LXN+yeGVz1soYB~(r1Ise>2NkqFtZJ=f7V*frYd2%`N(<L_@F)RYqtlS3u`4IMh5O=J~nh*Wib~PB+TrC$qJYoe>1rk+_MUs?<V?NkC)2)Z~c~!f@}Qcl<1bR(z)_trp1Wb{VU;z!!i&#7wCu6lA}?JAJr!2_y%(eQ6h6H7F{9cS!kA{p+=25%dYnha_lxbmT%>o!64qBJ+mR1^OZj%l){i-CaPlHi(Nk;0iThsv!Wo)urNU<HkBj^NU~*!>$dgEpETY3JB+<e`)APZD+ptfYOnLPZR`E0m9y3orZ#<6{rbD5H8lUHf2aeM7FfPN*5;o#S=(LSa$ITL@trL};8f7*p-9N(RBO3ix=?bw%I|*7y@<JKYpBG<QtA0DGDNg>5kd3OD(!m+%?<6-qqOhz)q|N^6W0E|3kjU873Z5RMn-15+Q9McynQP@|Kq+)=bWXmXuNGurRPrK=GymOW`&(ZiYayX>)zzQ_k!m}?W~~?os=KEV5=#W$}|8(1(bjkWIFMQy#+gUm|CzF4D`7?4!%4NLX+rW7K`=jVmdIEtWdxe2m*ahm_ZQ5MMIf<mB(JLR!?q@AnzD-GND4ZAqWb?uoOla>lHQ-X&4B?U@2G&HM{*mrjKBxdtQ3~yD9hduJlJ748;%1#JAH6x=8=?0;7ilSs=*V0>3>XI6?IxwE{scTBNbPL>W&91mjpoLULjf26a48st&N!npA!UL~svObg8^hq6?g`3Qq@Asn$rOfQl$Q;RLf^B~Z!=q9#fJM+pQFfI%sYl~hFSbjpxr@x4axZJ{o$jqem<-c3pfC@?AUQ2qbe{q>bdsMH!4jQ|3JAOH{$3WkKzsZc0XG7yDSebhh+l@}w4O`=vz3;~Ui1OWpK01N;O000001Sx^%?woPXPgOA`q4h<TZLl{IJ#TWIH+%*8lDR#9NB7IoC!AyOqH}lpW=8vUV;ExboVr`9Ds|!I<BY*@nH+b@8iQ52LF_89YBct30DyOB_9kTDuY=%bH%m`4KJ=5=M00Enx37}Wu@R9QWP>K4x|}2B^JECCLI=K-P;38+(O+)Y?C_KRZjeamMVFWmF8G}5MZw8;W`ZkezOYU^7$W{4LDu>0Atj$*1M6zl7G+hgYf<&SyE~N4K%aAF#8<Ys9Xt_43^ga=Qk{ad!Z#^|PsrZArg1wM?)Rn>t=%_;H=;7mD7;H<!?0Gu9P1FupGJNz@Ky+v-LUDw@xW;Aq8cf{d{<>XN>q%Pe=<-X*n!4XkmF7X^wSa~ycj=z3$YB|X*~uI&X;Y^r^_N|wsVTq*<PNEwhuCzuzWJAS^*R)j%%IQ4&8Cf;4o@m{rVsF*a*k+5jN3}?{=Tj_~w&`2P5kQfhn?#h&fQ?UOmt;CH!eryYJ}NHGoP#)j&Q(TQZ@rAL!9ev>uo<M(l8KT3PEg-w<&@!aeOHdGgJ@1!@R&!6%eLjgBb`l<`g=<bl9sfeW=@YdfxGcoM5^A`lUp)Iw5;FgEg-*&-6Q`vxoH8r9~*6*5QNLnjX(OMWkDPRAVvkjWc^B1C)MJOcHO&<?47ZaEPJ6CY9L;Ygm?tUdx-Do2>z=!>u#JM6;}0_=5rKDx-tuwp%dD8bstCjlT}Vr4Kf$*`T+@#sTjms~h}W&{8)#ry!9?hHl+SpQ=k)gz*juhR^3a>*P{z=v=|MVXvHm=_RMBHUkn4@VRP373R8Vi_)s+(_tH8P9228Yl;yO_W+T1#YgSOQcU|v~9Cfarp;WEbJYAvdAG!NPX~rkS_7azVa=xK~u{09n$^kRb9G+Fmi#*5bQTawQntl=fWi~U}xPsaYL&owuSoduO>vuXg%osVbhgdAueL8BE5Zug<d8*Y3%nJ;UQH)l}va=lLUYHvUgy{0LmZ_Nw6Jz0wBgUg>M|=?O+V?BZ{MrflCS_Q^3s`MJZ;4>Gv<%g&~5U7@B(yC?!h61i6suHN%=B^zY^})%ALMm!qQ<-;8IOYDT5R!TXQoVPsc*xSY*VC*ZOO8<4wrFWLNld9kK~|Ls6gW2{L|ltL6{&L%W(0Y~rwL6lM#?g0Ubyu{@&4!K5VY{%;rf_c^EA{maW6$xEo!XA3xqc>uB&;<|Af0O6R!;l-~!l}~KmQ=5TxynKb6AsW<cFPOkzn5pKWEB=&4?@FH<hG|`_s7lQJpv_2aoO~!BNOj!6EO8QP^U`r@EI0@d<fyCq6u&}N9W8sli=y1Vxh{$X2zFj^e7hbo6@bW{PJAJV<4if2hr6hhz{KZQ>#yylr}+7xhevgtDdf^C;OyO(3PcB*(Z`u0}n~ALPWA7qPj^?OWR{>0Q?54NCHiQ1rTF<cj)*CgRg?3hqeJQ`q`I%SZYLITk}o}SAEORH}fi(5>bVYa;rRjK$(JiY7)uGIw#twR#S;Bt;XZ)nUiB>EKrDk9lqkoBmMIg#1rZ*>Zcpgp-W}ziVL&{`+4u$>y5ZG%{g)1*BtlC_f=7qq8-|$RItihCvD5ne?AzEK=k(=<1%+{u-bQk*lB$+`;G8ZuhQyzO*N{A0{WbTlU4%J*<$Xx#2@a1hX7J{IGnx}4T17h1#)vSL=BfV3k5I?*6gw-|5urAF5mjW#%3`O{C);C`izEBzjsK(-K@^Y-YGiMd=E11&b6k62s1AIV#UDe2TK%7{6dPdIKu)T`e(GFbj699-w=0q__`axho3y^7f@Vv%ez)t;cIT(pzpD0n0Qr7gjy0V6L(w(c&ZOS@9&0v*6@~SJcI5&=koo`rB{7};Ym}r&@s4paF~>X&@z`D=29cfP^#Z^0e<-J<{1LiFZ&KMb2`~Jfv5mgJEH;3X(pK{0UF0^6sz9xpQGHE+YXcTwjJ#1^k0Z)vo?X_aaI)eM)P>Z8``W4Gqor=C?YeE^SmCPFxzl*<5o>)ACedD@>@q>*m$E)i1)y-hMNU21lb+V3;uUBMiiK_Gsu62$@T@^^uUgc347Q^W_PgvM*2?samDd~Mv(vJL_*{#y6p)mKPR%JGc-x~>tpO`QmDg5gt_{H&~93GgX(VNEE4g1&H8bl^o>!BZdLgJ7sz_mwPDoPRoZvYjbJhFt%qujM!W5tVFs^?#DY*3goOe}Hytb&y?&l#U`2i&w)dA7Jf9<Kp>b+yq}LSdP<IfBIPFJNmq@4LwsS?FKA?x8!Jmmwao9T+D_*fl<5<D?H?8qdWtP&2cH%$v`uKX$<TNE@N=8nEa_5i)M%%7%tGL9u85rZSviFr;7uzx)FCZ>kv_tUy8wF?Rsu3AD)4vHk<w!y>PxH%T&mp39k|+Y_LRF$eyYz7*n86(hmh0=cA!5c8GX%vJH7c`&sES_UBF^NKq6aX?S>8CJJ%@q;qAE)lDTwO@MK@zPlzm58_`@u?`X+fUSUI<B?Y{!+tmr5fvkxiB>4hGhVm;4;9M&i1C^G6ok*81_90Y}fs2Gd~B2h*F*fjtw>*sqcK)4y^HBJSdZjyDel1vx_*P$AdK5{)apdURWB!M%s&#Y4rs7Yu})v7mQErWfYxrV;4%CE|-e3?`GxHv29aCwkvG^jDF<t#kbB4!iVl0r!Zqy-HYte+WlGT1*x`hmPWr{|&2DLSv8fS*tqL{QWsj-*h}mY3mA+YS)4QiVsC4M<`NVY4$5D`)~@_|e>^ne!vKj{sl1a0j>7iosmLh>$2R+=rBTJ+5>05tK2c%V*oT9*3mHH5!vqpM}eb@q)L<VX(fqWl^O4EAa+FXhDS`D^wHV@?FRD2Ul_a6}K!j3fV%pL-RCPABH5QEJ{$YX;BBKK~hy6HA_xJR4|PMJFo8<U0jdlN6=0Xv;?^uQuUFplL<sx=#^S;h*80|F*0>i_wIhUzZf%~p@Hjv)T4AyX;o`m4{5{%$Bd?%aI{fMH|Vv-WFjgECadid%H_{%AU@#iy^0lzTlR;@i3Wwf(m;3}CR$TPbaC}IDG+L1I4jV>7f60|elQ9**a8vG=NX8gdr+rESlxdNgi1|nD_o3&CCPMKe_S@NGc$?=SI#d?a&Z!rF65Duk8?2Qb)Z^4g<U$4La)9}JAYn2(R&61!bZaaegkq-%uNUMq?$ik28UDSfrbi*OXv8jLP3meGb^qn)Q=;>(oyL#DwSOH5{3I45N~UTBR>=*80~h=7>{&;=OBs&_ZuBP4mu*|V(`uh4z2|^)%JEQFn++-t9*Akb?5aud!YGDe5>$y9X5Ioc*$e+;~DxOCXr0WyJYo=m_QsA5@OSl$?E#cfHo7m;FK344cKmF6aRFN6b*#7DqFooa@9MHwt(XfRieKw9g0mryWUEJuC^A_-^yADCdyc%P{QvzFA}`m4I()ZF_*h}fPQ4jRdX#G&^yhQrhYb|f$dY9%T`nzK091HTpQT>XCZrLqR-i7jf1OHC#_wdUe;UgvG5e<cH~ee`AgDofk?e)zJ@#EDv;T6K2a!M2(P<26?!A5*p$#4wCK4S+fMF?N8|=7t2m)$uGu3&hV!Q56s0$i0xU-i2q(l5qN6^uBMdTT<eH-+Bk%Sw#*{@9u{1|<5@@$_#R!I;dgz)Wc*tNx9fsX4Zlu&>2+IrlzD!F*em(@imFkdIu}SEG;m8eJTcI-C0|a6cpZO0i@IXq+v=H=*cOnwS&RL;GyG8Hd!=c$)b?<rqKrngIGe`sMb^h$R{a|7qm+~oL*nsb--%|kWTl&;Qoj3@UNXU8M4Hy|9FZQaf-xs?Z^O-_dTkAnUaKkVi?xetf{OUwv7xOkK^U!VWVDMYGvmq02lIDJ82*ti2AD^jm#uBS^M|4t1aYvF<IjJe+()CzV<Mef`;2Olqd%>e_5Cs){sj66286CaGBy)zoE`5<bdT0VaGBpo;9s~Bn3Wc|@1{$q2gG(1IQ}c(%3`ZEX!DWGTi53K?*=`(uXVvn08;n`WxV8vPi1#!~#h~eRTk9ADsdIZIV_B~>(P|l+O-$$UiF5=R4+W<v{{Cy=7@itM!z-S>hvF^vqoHas?INluuD=|!!v#~M47u>bhy^G?0uGO(uAWn|SiVe_?;0Ocz}l}|A!tccRGEWKscQYE*{W{EK`KA2`mIvz3K<AX_KSiB@(oP$!s;<W6I~6h5M+HbL`t&{Gj`L~cCr-+r(oTUa+K^v0%iRuYgBwAA($?VVoY7H_aZW?g2e`_a>;@`Ifcxm2WaeSi0|7Sw_5jYp3Z!V4BE!iKm}Uz8VEn!0=YmjLx6<>`hC3Z1i3=c#(f}|?HUB7ix7g;{FK|Byc>8mHE1Lvj9C2~c0WUOrF+4~s%2~fzfie*r!JGOK9tA%Fu|K`8#Y6P=cY{lgubIJ!??n}rqfui8kpvjJ#Eng`vI<lx+P|+zkIk&7E}qv5M&MytibD1BwgDrq9HRYMF|j8=6-q|X)2RWs+64;CC)pm`$WiOHsn44>6uWPBBLvu+013Yk4`Zt1{1Of!TY{sC-T4GyXBMcwd}egF&eTch8m;8--p^2Q@SXbbT-Tp^P@yzYr)C)GPB?`*VeRI5;PFDG@s&3^GE@a9or?F>*Fx+$d7?kdr^jS0DXo|9!Lnr^Z~-nr9LK#5U=Vu4WY|hhT;IyyJp0th&!!YG6Ycvrw7xpqi3xen<falIt49s<eGt9SrX=L0DFxv`whFF>xJ0ZFvDA1eVNlk8Ny6Tp>aY&zV5Ix9%AI3{G*6pz~(^|wA9I8Hl(@xc<DGEw<4Sy=vaEx!z`M&D49}=`RsNr&%2w?8!~HC<Mbw^P#x@}dbNjm{`kvFqCM9$b{imKvs@6T&-3jBh2Uq1znD`##ju`GH~m)t36pdaJasg8S?fTxC-PxAp6@Zcf}##-7n?lZIu8D`lh!E}Lc&>$#~5Q|t@U8+jkWaBLM)SNbJ|l&vL4AB(U)cVH*FtD@B83X<QxRS?5qW6YSGsr`#Jzm$sJjX{AXKhVF}BwbWq7RcO!i&P<b^jr#rn_(0Xbv<ng#nTs)qJe+qi6Xf;*ah+3^^`{UQf*FE@am2Y2D=qBJdYcyF5BvpX4;R|XwcQ05>%ojL~KV&bjC~pK36v^`5g2XsHFEIxwSsw}2^Y3wa!;1r(y)aNnW+8SMc0wR)wG(aI>VieR-+r75!QvBe3X9ElHfP=TC@3v=q6}6qNns&SQrjkAB_=cCbK|XHB{6u^>&KX!hhl-}mTFiRY--@)B?yw5ix)K!yRxRN--j{Assv>y8LlS8Fo06p?lyX+(`CKa%vX@U4~&Q&UYh>o`xbpBqMGWNM<0xcg*5uAeW;ys-2m+6&_YU>Wv|qdmi<?fa_^a-J=~d9r4Bh2Y}VN5Ha1&|x&o>cs2l>3KgE}k@?gU?ncaj?E(RUL4NW{}i;0qhtm(gVMLNDeVk=x`K5mW|h!7e+J`53zh{O#UFxraGj^2vmkK?y{$z9@fVz|*Bc}`T1E!F7^ve43c*yX9!A|p#cb)k=iRv#qIY8!Q>`hd!Mw%2L_fm!}_z~yq`Jkfh%tk%f27}~3vNcJWCZov8@7I{URddrEbmAF^~qaZ#24EEA&JUyLZ<pBvI33#B5P?XP&XO+We3m$mjsDEL*CT2N7i-q!@WJj91=OAMsmm-kp)I6%#xUw~7JcfK_Mk3JIrXu;u&!nF02Un>K>$(vC5vF8Gnme`8QVE}-U_P%}v{7}YO729GO>^TRmI#4Suow3%yD`gVp^7y$8kf39Kn#K_@Ljh1+E4~lJ^|LuP;L~9$7bjl1O8raoeqH(TYHUwjKT%N7cwOCZ>Yx;C-kp|>C<AD&KG|j!zf+uLJk>-&0RR6sJQE}8Skjz43Q=ePpDI2KTeHG_f}z|R3~d%oT{QeIMf6>-F5xX?eh4e_;`d&zV+}4t%)#C%p|Z1Wsw|8-6e{n25ix9b1yd$r8etVn2cR7u8`v?NgL-Q4z18oTn)sWDs_cef~H&{S55olCAqtU2_aA@4C|cnO~ti@48xO<r`<KKLjD}@;+A-sUK+z2i*Rs|U7t}Cbun`%Drjdu!<Qm3H8}6`>b8ig@Z`su!lNCk;3c^76CAdP(kTA{-3(olrPb43<I)pVS7KFyNx^kDkVQclB*FN8+Ww#QsNq+nbQP$W)^UKQCgfIwpnGS(_QIeCIP4h|ef7u@JCvRbmcQBuq_qFqeFiJ~NK(OC_#vg%u!M<AOIA>iaT65qT6`vXJjE;mPv*>kT*Y0o<b<)ff!%=c5LG+Rk6BLaggun@&SONCP<f~2>`xT=NcTmjhU2n%o*Wa67Y-kR5TB0utP3y;|I$hoi$!<O<adf4!Ar$tqb+(v#EY#@<}Gk2&QB?RhNIUl5GLk2Ey$4o^Gedl<5jrwT<)t_%__%L$Nw`q@P--@NLzxj=?v?eTQF+mO5Op%*g+LHf{f{KG$H}{kdeaFC$9A@NsEtITfD284+HlY&?0<Cm1be-sKpw%^$rs+#DMaq?GCnNA)QzSmLv2P@4~<ov<^Sp+`I>V3k9c`S^{AKA3A_3oW<9z0oeY`&o5sk#-ESDVeF`Er+Ol|__xd!3-bzQ^86Sm?{Mvv<-RC4P>so`bcltT)mEtq&{N*cjXIm{=V+)BG~t;&{8~S=S`kKuJlA1cuNP!YmR0-TT6jC;(&hH2FiEMnEWV*sbx9h1DYMwE78KyH-bn(1Uode)?V9D}aMkOl6^~B!llH|YLLD#X`PbVIXh2D7#BYa7`5KmG$`RPlGUDXJCv{%Fl{oz+R^kywhUy4af>u~MGlMyL@`J*SsiEXWj1Ud0+pEAg7Ad#wAhp}*z4?cMe4E!rcs9~#s{s%1a<S*L(_v&dxhO3THO|gzX%qeo=0ejWyx0jPk*u8YF&2qypeySG_+O-DjDQS?x^TMI@Z{ntP|ld5)+8fLEhOJRbAw<QEAgEn+Kmj=T<6};CXehKi^p$dVIkH0Qwg5Ff3s++N313aS$nTEjvx{QW|levmCeT9&FI%!`S&DIU$|4joa}J5SvRZCgPqh62>gHsOHvnECiz*w8aBfuG2*CTzG=vWFoJ?yR_t9IEOs0${fzz;V3A;=o3D~fjIP~r)t|N?+z7*jq|x`l#D)r4#1mYk!3)`_KL+v-PP<ZSTZBbxk9>HH^KWZKnv{Hq8R7gJWUcx(!~!d;&L<oqY7XEXJLis%|L=_P%@M76U0A@%C`}Bu)i^|!nv5*jts6-NuzOfm^`pAwd9N9rJu}6Hi}Hp(F2gah4|Av13pnsh?4?t0$=(u9!!hg#Yk?9wAjO*r*p|Q<yIlub^ZR*?IQ8%R_ki#XF|E$oN;ZvgYXzKnuw1I?!zNh$wT5<K0e(BX39<&<BgUWSSjfX+D&Cx>lufJBejT~kx?6TSe=TRS<Ewnktbnt{jE6)+x4xxB_dZbsR^$q}{|Rr&Q#Wn{OcwClK<mZ2*iX;@BH|gK)W}fsg}&5<bqpw3D1He5#!n=&4~qF**|p6(5Atp0rdH83h3Y!g;d_J}tq}~r*DNb>BP2z-Uuus9rlOHxIXS<@3_cQ#%kRsp*R@xuTMXXFLaGtjK-Lf4QkjJ?A=hp~y{jgRTSC-F1nY|DCt5p)vX4mb3nNn!jE^`w;TWQR+3yIM!1jCMn+#};@$M0AjL8wtK#5yNj+T-B^=)n&SRwy`+K=L)pL{PHQPZ=Qe5eenfP?`-XJo1cCy_)oivS@!_KGs!1MKus9Pg~0`x>fE1^4^GfZPXi>zwEQI?m<UqZF<MmmdRACBleBpDowdTeua_4g?sy1>=C%>Qiji9v@u!&1Mw{h~bUmg};okHpIfy6N3*+;)*1+nAqel={my%mcw|A5{d;&B`Y|+D-#vve@WS*{BmFc&Bf54asC9+0$T$!7=ZQ%=SUUz)h;~+*r0Z(pB*2ZIrsY@Oyu;6SxA7K*H%6kon|TPIMr=a;1bzyIYPYLE$n_Oer0Q$d<9{pMYY|rK!EUmK&K=UMo|N7Hjp1z;`tX1=hlz@AXXOX@d<DnNHHTg4wVF8(b_8MmHdTJMgcgG4NomV`Um)#?!g^}2Gh8cQH~sqa!9T7s|_4mZ4u!I=_Q-}|8!J8|7c#lkl19GoVbVEZg426YYwZn%;C@9opYA(U@~yxJvGd+yEYc17Fn@Qg#1U7U9f0H(o=Qa6d5w_$!NKaJgzk(v2&&48u-u!;<toamI3-6IavHpWGkax9VpiOre8R&n!7a=BbN0M8<<xWNQ|_rDKFt_$Tx9;KGtEaw62t#0da0}f!RS>8%%Zgl|7Yy)}f)BqzX<}JC4p$j>+9Ps$k*jJTffr`ZeW;ngENvx)-(81x6bATKo+ss@Vr^oqbu8A-a@R|52u5!aYvfE-A_Wjq{&_8wMTQ3{_*EYRzZGX6UwYk!NU2jm9ycIXf|LxLl}4dJAN!Qo<ILR>R<$1RI?-SPa&tNbOY6tttCTs*za|)+`2lqXM5TAuk;>NNIIu&jlWuEz}G-PR#1jBFpoLqx#_#ib4|!`Y(8lnUiaaMNamdEL;JiAqS1UH$6(`a4{-av#Z!YA@w&hq8n*twKRcO=>z^y^T8?+FuFmlhTQ__ZTn~;(xHB@q~~dSlyOEsb!$ibQpU=2m@uZWZIyhk%x@JcAZNwim0GES6VQZJgpGpcfw2{(pk#WF6IO4t1!*u@!fLq$uboI{SE#Db(nTF$U*EXlux9jYCdjB2^gw}ZgPx>$u-Dj~(PF%s;e|TG%d3~h!}=St(fmye;lXy%iu6DsJ1f}0dcY%T+m#K&@my7dhD;-1{eQ0d#Q}qe%+mLUignivj&2&UTYtCO_6jK6H_9|7mZXZ@gY#gVlpwca-SR<-aIBSu`PQdEJXubzf1#VbX6;pSv}*~upseOX`9IK)Y-F)-D-s6al{o@Q`gpbu!>ZNB&MahTf0NTIO8;h}l*1F4!H%Pt;>O9Yhi4S}qVEvxAKxL2*fV#WGxCv%)Ov>!_M({rAW%~HWcX5?&t(PbO$F5?fZXTyQE}jrRJ4=%mQ(V)l>>CAstgUoKlYvkzgkaL=j&(t_DeFfJb?~_r1Y|Z;5#c7E_vPp7ZiZ}&o9+gh{r<~sPr~vBY-@2I>w$7F2kF`?wlpeV~!O#-yL#bN#88SQ6+SKU#cb;cJoDp5Z&3@C}X;aa?0A23}W`abS%auYjw2B>QrPtRP}vc`E+df)5`fZM@gz8`Nt&<G#gPwJr%2){k<3)Pq@<LqG@7Cuk<Bvcuf;?^yw*K3tdWS%2mhWzZb(4JkIli$Kqwd5mG*w5SJ8{F#J3NgC@Tn-;4B44ed0yeD&Iep^(NUu4|PJ<7*nRYnkM*O>PA+(aTCiwp3V@ql(A_Fxe^{(}FTzpW}a@VtV<FY6E!nCW~5JwS;~bXcw_j)pR!^!+N5;PMaybgp0XY?Kd}AV(#oM;0`Rg!iSD#uJ_F+1pu*nPP-xI1WvAjp@jTRzDiQ#AJx_4$^720Ks^a7dH6pLCp~!ytmN_kUv7|MY`tSG$D}DnkGNTq$eo2=hL+t74KETx#J{<Xc_v@SR_@Yr&b<<=*cO{^`6wZV_$`g8qDZSf5y7vGzcP?SmrB5sVh$G{CK?TWf`s^fk-$CmU0(Yd;Bs*IcAk2|!vvEFL{lzL0L&|Pzzx#CfC^VG=~$!q@w5AuJ>sFJsw1J)@83{u_W<V<ilngRCtSf*-Ti#<H$$JGJ4;ZqxZ!FyIPNs)wJDU~5v^3D<Zg+UFjWhhwk=<o+9^k!QLUP`JVjoGQbpy7+U-p6$x)v?I%Qhg%#%%Lpp1VQbFxt74hly@E}r`nuo}&3c^ol>$cb%fA~BNy?Sl(N*KLp;CyS6mI81pmPv}r&W1ve?B51<Z3$K~Empkq;Ast1;ze{LS%dhj4nxQ7`=PMi8NXStsx`S4sj(Hz%O;95I1S&^Mea+SZS$NBXZ_vDk_BT<~Ykk*a0>oU4Rm85`79!sVW}09+^D;#=M^)g1Cwb(4^DfUe4FQ#X;E9jpAZfv1i*akTE!6G#_w~a7*Fqc5_HQZdm4a?P2I$$r-<|Zd6m2S}Nv$O&Z=^@uUJUr!8R{<$x*SQysgCLS-w{hl$YU_C^Bu(H)H=`PyeZ)sEYD^vag4akVnkgenetlhYHNo_u@J&)y4z^>r$(7@Gh1N?K;PF?4V&Hh_boN0Qk^XFyag~U?nsE4!Y7nVg;v$C^!V_riMVj>RFEI?WeN_Ztb+XkB7kJUq`TJdYFd++K%))<cXP&q9B>E4W6ie1_6+XME^IrRnTv|R9~v7H%2)u1B6}}UqBmh(03g`s{2R_L=Z0R&pRhj0oF+IYyzmj-2T&^?Gf6816Fu{)FS8R)@V>;+n07JA>-ZX7(^B)~r>jtqlzR%fE=(;tUc+MrRSFydNju;4Ecy9UO%!ckGAVeX{e)W-)|}S_ca9+k)4uPt6Wc5~y*qmDzi@46<x7k27Lnf%&Td>AVx}_!Us#w0J|caw9n+420|(zra$vwJj|8p#>ua`>KKGywssQo__1EU5bfknPMs06H!en!RlEQ9&Og&hXGto;}#&t>J1+pEjp%7$IF&p6o6#;rww#>b<Mo21J>Om&hIFS1bCO3S9_;U|Ro-}Ok@1txNQdB~^0|&WghXKj)m`W+7gny7H=Sg4h4<0=GIxE||8cKArCu-_!sKzxj+6hmW?)fq21Gwv&P4Mn;bn12(S;p!kghb@)0|NrGhbi|U1e_8WY@HmLZkHXaxTjLgLw7m9I6)udoiIrz%(NR%J#;_D{Yi%-mD>cbaW#O}i%bT2PR(%F0O=P=P7pL9ZHg%}teVSm&kMp<LVyxw$Mfkvu|D|}Bb<H&MSAUzL;5yT<7BMVIfeP5X60YfKDv<=;cGoYPI4`~ejS4rtn2<j31#i3U0<#B9)<7;W^2zI2X;9zNzid)xoCD?&l_fB3^$nT)H+83rp-(IY2R4PZ1*|U5AIwE&3H_(Hr&?m!sd(Qn!im#j6BAiZxgAZzc)S3MI~EbpGEdPCfEpoz1W?=963D3Sas+rmk1V!zIk@GI749<6y!R=f6vb?GUdxqg{hyLvzeG2>d$XNQe~Uk2&)^qdeazd6X)lHIqE$GBFpKzCsh&V>C`=B-xnpW+5M)jVVM`~;_=|Tzu3Lt^`nCsMU=^96u%=;KUtz|y~5HyU7DJ?zhUr73_;~%5~iNShgVeqVP{<vVeA$5)odb^|IT1QE(z6PSy<j?`&KW(#%7k)6@u79SmVU8Nj_WCWp%5Dyiu;@sDE?NWZps5G0WTL-99%4%K<XGu84R9j9%xt<A?CX`?XL(_ID2&ulME|2%?@!j$NM?2C~q87j_d&X>U0Z+mPPJOjWGH4`yB{u3tv<wTBy?V&D${Ntk3|`vgiJgKr8CK9=hv1HST3garZfZV7U~n*&~q?=SuztmxPp&Ye4#VaGIbQtcE;l=SC^)|8`eA7&dPHWYYV>9dkL0CUMJXfIa;-vv<{s@#UiaxcG{2SvxY0`RvHqhPYCTv(w@RHD^<4S6Tf*h(jn^b64i{5)#6-}Y{x)zf5zd<hA78EV9+7Xk5#d0i*kcD)lA4h5u00tu=*&r1%rBg2ldCtJx11|II7*v=+~bCH&dOVBc&9qTuEj&W|SUh^SnrT&TuWZR>RzMONRaDnYM-+)c{{sI;u128#W9SSO=>gg$kfD5Xslpts=Ujn`#)1=$)Q0ig^@)G7Qe)Fyb!E?X80yL6&mp||kF^UxvzzD?h{PeyG$eU<2Uy%4MMN3@IoMtq>Bug>4GU9eG@J|mhK!sV3-{O(0v16%-EkFqpzypE7Roy!~Pf&sI7cfUO#+~xE!p6Ki;jFA;5PlUi{(GP(D$g$R?vmt3Be>+Q#Us=~3druhAk6~OjtcEK_gD-1PT3)T3&VIueO34LH{R$cY`tVhD0y%7b+5v_Vz{FDaU$4X9lbT_(%6icRfbZ1!oh+L0Ylp9Suts`5g?Zjd2V6gY7C_3oZ=x0wToFWS3D_Zijy^+&OsmnD*r7_b~2iOjts~<)yNiG=k^LfzUQ^Zd#9$wODQbLL>U=ylu-1lh@!1(or@nfnspGn{b}E^|5VI}Cjpe_Uyb@|;LE<F0M~6(;#jwu3Jd7gdoiKSl3b(E3A?hSZ%>snJs^=WOh$0?1YwfkUKXU{uYV>yE;Q>TA^u@b-8~rLO>mR4U8biTo&0LpF`#$qpsiw3x$6~9V}oO~D#21y)MLRNUTK$V&@Hqw3#l57jacy&D@iar+<Nz5tJ9r_5mj&umE_-$?_(XQnt0phAUze#quo%2bl+Up@P|CS`!Qo9BaGGQrgP>Hpn1TZGmTHBfOx`W?#s~(perOyA1Q}MKsl+JuabiXpKnBrH>EK7>*&9Nu<z~<q~>g$GLQ{fmXUQwnI$~Ju@k~LyNMmzhaY=0K-Gglwg0Cr*S16<rN9QDNV?RhK4B_jGp}uRSG(si%2{dGqGzygex{|@sJ&U+Q@$BN+wUX2PKN8*Q}zx`p)?urMN#Fp_4;-P**!6Xzc9eJc6h2^544rfftb`x?pb9q@F_r_?X{ewcN~Hr=Jd0QB;$RlOf5OMJ-GguQcugKBskhCkdb?uF}Tf%RN61s@#7W55~pr`5_swLBNW`L`_0|&gY5SUC|rTx7&+K$fM_IO%+%+y$R(setz*)`aSec!Z3d95ZZdJN@F0yscn1CbYi~sWZb~~QBvd)Y`*4a0ZGiqB{IOP74j8Nrj+O*Ty}hPm&o&A*5r!-2BY8<?EZ`$Fl;-9N&r3CGx5kq+DvbG=850k*|MS7Z#%5$Xm33trT6i+e*fy#m`abYQ#^LUdcrbfA$)B)M#eZZP!5DR@(T#)Zgo$7q<7}X}3k<iUSUPkG4_}X!#9t0Oz~(@Nkb6C@A4^g#ThNn|F5m3!|Awm7!un!RBcuU4S!GZ$XVA&qux+q~jE(7zeZJe$6hsZX4$~1S8Q`n(tBf<|8qMkOb3kYDj`S|9?sfj^R0Cg+{#0PL+(oww{rrJO#JMaXt8X7jbn*9C^OO}*+$U<DmN1B&@WzdlsMf@1F}=-+5BBrRIbGN_$a7mVmz_GMJcq(K8+jyw%kqF|ojDI9hhfATpwM$jIGs}CGw<s1jScW{IyW<VvBSMeJ;G2lY{4I0L+%<d1&cWvT5E|P1S|}x*604EPrUW2<F7SUml0$}8(O)IEjn)%Uj~UjeH8Y!t}0{;f+T=1*>oyuMY^aXu#G{w#2V4{m=*B6rL764nT1|e{kNcM1oZyaHXWTIA{{&Cr8ORvvF&c`A!w&HEY)4G?&ZSAQ9It(u=016gZ+8H7M@05_)U1f>=-amwXR!m!*5bXy;1N<t80~+R`GB$bR!5HZCqKSl<N2XmN_>Do~9<2Ef@;qmJ$h((>OtNiB<fB0mWxG6KL?<hw1)0qpi<J+1{Tg`ArfF!xNritdjcx(mK>;is@-v4^{V!Zvp4>FHipoP&$b8iLrW-%x)2$9XXT6xPwU9<y+ptm^Vle<Qy}Rk(Pa$xH}_(mU*BwjuOF4NFTPX*G2Ly#0W}MiUvGmWz~XvKcMnb8Hf$;=s2WqVUO)NVlT5TT!@D!CUq3(x4;Ru?K=r^)Ba_+JWJS|$w;hoV6PC1l9H~DH!f-)7L^wu{_uo|7}BfvN47d`O;MV3dt}&@x1|imbzHJ91$ve8B1f$0g<!>;Ka8YY;PDKQP&@AP!t~{_uHT(9mi9~Kf(4=rIn_L=H3E8?meo*i77r8x7k3)=E4>SPiOCBleH=l1sMu=ivdDGA{BlnHo~Y}3n!u;ekFEqS92ejS*msc`lTK3QpAikUJrk~w(JR$fF@G4Cnb^}hq0Q^@6o){d<UWHvkLoZjH6!@<?yQuBi*q8jQWR`13sQKHnjZroN~R#QcQ-Kn{)|o$6%Mk;Z7wk%jjk6w`3A_a&7I>8EsMe&B%~@K4Dpe#5lKaTgkxNFcK-TWRi_+sJNt;x<Uy(ZpiEYEhb5s@^&QUQ3hwm#)L=BpojZ|zM|iyYGl_I8MwF6l3?{rrPDpvI^^&Xl%C6<9O9V=5?az-R6#-M52UV2eGduM6Jkso`Hj)nvo)y#Ld_stnWvBy?{U%*++>q9V-LVwhfm?KAwP+nBh~@4O(|mSR7l<TI9#p|PM9{{Z>E(2q&_h8K-h1uNJIDTs#j69<kU47{=Kl%}I1Y=)0yf8z|1OYGW#Y<7eOX&t@=ctqiIyTGxB}PNOj#=k{4yy>axQUmm1$zFucX;KCU%6?*`GO;axnsLeno+NgrcYBuMzuo^-`3L)r6$A;{MZCn0)3AAD;g~8Rdq1<>m@~$`<w!r-;=Jt78Z)l+=;#@DW6LMgXSw7w1IKF>JjY4fDAPkfwdwgRrSLLo<?XjeK%cLTg-4b9PhJDa)s-RtpM~#V9N)T^l;uA(4Hf_3QrSnTHp}O&hQ_$vRb8(ZXJ-R?>0b;6~*m<ITh+75aAF{9v>r7PdvrxyU%Oc2V(6n?@rSU+Nv`m8hfu%XR|mT#DIL2p9bl&)drK$TStC-=)Amh)d5EH|J=wBzXQSMP=4ZZ#?M2#KP!-7egX8?yP6)I}o-tcPC<?QYw*%c4-rUf`4$67LwGrxu-sZ;+#+OjG{;fJ9EAl4unOJK0enJvw07}jRk`T6GCf7Gx5hgMiDZpuC&mPLcQj|DbO({&ygSGf{W4^RFbaf?SKuZP=1of`~Yr#w?az4)C(zP+NWQJRf>y%KQ2;}0>9ZtK0k5z%xB;w3##nz2c~OjUJWojyTPEUIpRZd^mv7xzCsj^fQsPyR&<gF(IZUZ4R)anc->1e0_UM#R$R8>kP%{<-_i~iG+@>=l0$Bkk5vzOUZ+vvSq3-ZO?xNW4+tpE5|3nHPZDkQ8!Y?IUvWa({X?}`Cd<EM9vY3CL)AMZTEJ7cuYeHXBEVmf*H}@igMpld7+=JG!CSQY3cYgnM;f>MG3FeSctQ=b8n;TFv5_<J36MUWVCB^W^|TZ1s7%uRt^V@Vn9-IC0q%&9*uaJS`_;U^XFQW#ekibe<e`=3szVO9hj!BzZB#LZ)LWU)`<!`0X#Pv<Xv08$sjFZAuM=^LRouCKNq`n92e!?*RF1q^stf{x@-hKDP-Xb)&fz55Vn*zx7H!*iWrh&5X%TJ%W3HZ@XLfDYLeCx<EE!sql?mrHw2eWp%vS=8ikZmJNcUp3Adu9nX5YTZ%&~#U@&NXxKP-N@-Am!AfP<~4S{#k+{;d3f)hHCIQVcMk&(6clPU|!aYy5&Fo7(EfNXJKV@J(y{<=sY7*M$d@z>6!`a(}JJ9}?J|H;(l<&50~;54ZfOht&SpNVlwFz&p7FS~%yf7=yy}Nx2v}^hn22v<BAeaVv~zRmuPROV4*c!0^z51^kpNLidRo^ZzA4L*#DI0lG16zFU`1U<j?lCp#99;Gy*mxgL$Y3Ekj~d_Tj6Zs;N16Am;|xvj+08X&Ko&b!m>vRGY8IKZQel48ojrkkpak0~Ejq~3O?6SX<CuhU$NB0c}vYG`MlyWpN;UuOn-3+y(I>KJd8z8`u|qH7F!C?&n7=CrDz94~u(>VdkwM=s33&x?XYjKbyKU(gIvYNZ+q^YUA2;X0jyT3BMTE~eEVG4X-EVPz}t|2TQ2!L4l_ESpXB-Jb5O1}UuVbGGN$j(HoY_@oeB5O5CyPuJ{bfsENDBMBd9W7{P2?VIlTWSgs>fec^sekFIALkzh)vrB==K5Ju|P-lumTQ>M1a;3mjqY?eKl(6I2+6?7<?8CLWoj^ZP<1F$FLc5cnE`vNN-Rw+3NOOJ@McacEGniPCONY^Ca5{&e>2!J=jgb;nn&*_{jUCcD7TJ~*gr+%Y;veh`3M8Qs2w7}64&$~=Nj7RNpy{2#eTj$M7ZQs=M%BK`O!@~ui8Zg{gUUXZLUgZXlL^b70Fpv_ud}`QdA0v+52M|qNug#fJ|`=0{!rregHJL7=L+`25!?~XT#q@Tgz@UD`Uyz>19u#&>U|1I{17=|I)p&FmKZ6y47F+ylzs+f^vHrWemLe>Cex8Xh&@5l+T`+?Gx3OSLl=o`pW{aFkR2HqHU%_Na~g$%Lm%N(=BN<ql=R{X)t}A#r<NJ1V6HYIOu?}ZWxu4*roQoxj+g8Y$R5Z4IFsJDZH~VqP*Rv*>1ybu!ia28u4?ss(vMtrg^I<!bj`c-uJ~hxL)3|!DGWx8yynrsjHbY{7qzql{ADEX>259}z>&<7`I&>WFkmQ-6tY5^WGZpM*0M1GD&%t|dcS<24~*VCwzkSX$WuO)E5PoZv9M2DAkM0niED70i$b%^?{G%zcJc?IrmQTLkC(+KRX(N7XB8`^LgBN_5-dl4)};eh1rEN_K{r^erUF<LbpZ|nEMe!TcQVd>mCb^E0)%Fhf{;tm*9h$iA=LP&6$R4`z4S3K7vwAAJb?&Zt^lvO+8JU%31u5pGa1nx@1W*$0ho-~{@0ohtXb`2qr)#C-(P$+m>?Ai!$Q+Y9_SR+w0Nk4@K}=vOdEe<)<U`9*n=Xei0?4Kst+>BoPnwr3}r0QK^J(ZxUl%mNoP7$Wiw-bxCg96yb&{paK69TO5!@E9$(J^j?1lJiDh<#8VRBvy`VQ?R*z|fWtpM~20ak?(i5gm_cv=lp7XjT5m*WaN;9~3iV;6hQNPXMFnG1|iPB>NtjLd3#IQc~WA?6hdMlBQwI_U5k;#x8&_G?TnOE}cimDD&W&ZumEvgsIi_ym1_h9Jww8vV|*~PB}1Jj|0B6k`$zJUEB^Ss66NN`qY6?irr{szQtD4yU%N0;}u;V**LRdbU@0`@V7{#eOp12>w)+uQo*y9E0|R0H_)O2}ks9#X%RD0w^tRuMV)cl6S0iq%^%=U1DAQN^jj|7I4Jf|<zabT%<1bxx&nz{iGgK^~V@=`>fF?dT2F57qiI0A=M9TS5L)C<dqH1R%8xF17Y=F%5v?CX&`hjZTtpY?bR`>zk6L*fTlk>R<xB#b)3C_Mcm=#X<2Sk)tGSgJzaN48_a<wrM`F2|T^@>{ryXJ#4i;2O6D+s#1nn0ecM-+4y4-g={j?)}$2$UP?kL6s5s83RkF8smf4?;~f$-L!DEuSetrj8Dv!mYc4T@QMu>(<ds5i^Tkv{g<36H4tkB8l96kZx+xOyauFqT%~UD^0C}IhRE?;q@LG>K+Cj+-HWa}z=|$rbCEEqEN6cQ}U#ESd#k3L=N{R^8u1Jn}szN8&pqO|&QC@~F>g!{QWPHa#;QVCI@@QSUex@L!M39R+`U)wStghgeK52SHhB@gf6E3rn6xK}KxzS_uYX?LYlJ$)xB%<6B@g6e?L#7GLE6noZYKHuT7Y7>_R-Ww90jfI)1a9Buqa>}P+#}aQE!md1bB&@*xc?v{-1X@#9Zl=+ITI-LnkhNwvhWD2OcVojKE}~GEBqv?a?()uB3;6Q#a(0^1PpE|_E~2N#sSVj3=M}g@06yLB+z%ncJ@tNKHG#8DW*Ba3)Y2MESrI>o6`U_s{lHcTU`CNAPIi6KLL7~v6E=NWavgPW>#xtu!TdVRW;-~cL_jNOC)SqX5kj@^z$pZ=orIOW;#kg{>tl*+L|z01`Cn$*5DoC_W}~c)lIHxEU}^={dBh=NRbLoSy>$w`D6M7ecs&G-^5;;j3-M3q~8JD`2yOOU>ijsZ_^wA3;;|_4OXhuwiczc!_pA%MpNwGPVD~v?@!ZyzIN1Vra2%nh*6%ygNAXssqrL<lu4$PO(>C03tqN@KvkUyr~#k>k^vr9WhH4KB$0}~$w0ElG4+-j8j_5BBT~&RuIx}GADki(y7_+Xa7O+Sq)<rgmT^+S83IDWup@yNc^BCCb_zzh?csnzDD|)FOYeo-AR^qn^nP$Xdm={(i^OHA>|Ju^*`rIT-jsZY9nb|Eiu8L>A-~pM+b4~JHZ+aPYE^|z7^<y)V69EqAI*79;w{V4fFKTvHyiCxRS%Gk6~SaUbbQd~o{ny8c0!nPS<&W*VauV;oKR+BGL+{%Kq}I5Q{ZD1n3$h@j#wVZctAsA+9^U&HQ`#uX=Y|-K5@c;Z77?L1eCcQOy;6uEo(w^I=W6aK|u6c3ruq6?yiT+#up6BuIeD%Xf!>m=v62Q<vn#X4Mj(XTMc7Zms?_HXmV&~)Pd=EuT#>V73kvVOfYl0`0B|9dY?{ap}FZ^cbQY+?^+VIT&53(ofb5)g;NIxs9D)3%6J}Sbf%egZhKZDCwnZ8R=8qK*fuMag6T`<nUu=LZuF^hWD<dKhcYH7!eQ)lT_CC;BifN>E{JB`j4++1jOLn}#hz#Gq-0=fSpgH2lBD)wG@X-Zzjc2Yjk|$?@cVb$F1MF!J-T0))Zcach@kK*3s!i_A4A-Tpq2mc@O8BQy+_g`OpBD{%*>++3>@=AnW<9%v*ef35y7j~D0O6nQwOO>zjQ+`BR>_N!i0P8g-^N4j(%lueKCK2Y?s+hRY;mF^rH?SzKP21Xn<#e)+K)Nc>vOke6mn>#;;ehYn7j<Z2Hhw`9>)ur1jm=_2@oSDD@=&cIv~~P#NL@Y$>b+g%fU)h(N)H#E*-S5C2&SPPy3q9QRWie`SB58L>QZ9wj_XkFL#dA~(wCKGL+vxy7jc=Q1spWk~Xh_HI=bv?`>BQHTY*f(tH8EDSKQj@(3Zk6aRk?7F%s14*rS_27%rrD|WphqPo~MtA?(Ie7SCs#%d{Z6+!u3&ziC(V&cl+dv|7!A$G&!MT|UfpI(#HrKf+vQ~-R4GX}CWf#>#?DIqbP1O+%v<vcNS(as)v+ee>^=vzvAhP3o@7bhmD$qClKCW^*#Zp2LtJU`)Ov2RjpXi2+uxO0R_FF}9KMHVzC!8~%EQILk_C)fi3Dw?;MuuV|T4?$C0RhX_)6q>t14~s+FBur@3{_UE6^QQ#um1?SFTWJV_*10jb*V$wf71Eo>tBby-0BjNe646rk2rJ)(ZOHE0pjQHupv4)5q`1Tn`4yL>#8Y^ukqb2$~G(S&!v3ZItwOZaq)l7ZBv&%SgyXe<RE^KohwMvjEj&@!`!GD>4IWjc$8dFbn7#*PhxykX;$7ZV1#io!o!4F%H39S^`cy>UXId*@m5~@kfTVH{8Q)FSx{wmaPwhT+0y+#Ca0VVE;zy8d4yFV!j0?P*IP;qJRjeCWOID}UDDkhO2|<{iS+l6v?$NDFH#aXARG{#Po`zpNIcRX`|k(b&%Yh#7^7Q<ab=8>cK7K+Ir?A0S1wke>K{FnME(dRKabeAg6k4UYP(Oo2V!wQ@9o_iwmIkSicDz(#%+twuwTCa3`lf0Nf7hz;b4Ln{OSA5xdjU{BHX}0cJ=tr(w&JxcYd&~Ooo;dgQ;(*M()>`X%fN{9mw|{NC`qX!fF7*J2mx*4E$L>XO{i^B$42vj1}eay_fK@<S0XYaQwQe*l>Uc1q|4>0zJ~GxD5f=e`*3;0%TZ;4B3SvO`2vD(asH0560Koyf{yOU6=oLU6+QJvY~TZCXdZ#Q?W7~^CQF}PVK@W{O|bs@lUUz$CVw@;7DYUY~I#{QzXR*O)$^gG(AdOWG<dZ1f2NdlEHsZ!nl%}re&uSsqT%~lQ4<Pc<DzW`!4FbB-gwqnpi!{!OvS2ll+VPr5IJ1W;LEonj#pjky#cK+uePzX)!HoG2sMyoasQ%NTO@@_N+v*EpGQ!>mor8CGsc&iCzP$k)X=dI2<cSp$vt?<-#th)E7zUq3R(q(zfWZ=gSZvoE@37gfrm+U7igfhI7fdY#8e@DKM0GpQDyFAIJk_LxHh*MkWFt9&s`(%i5gBd8}vJ%wk>kdYy9~$5h7-&o;GFufuzv4WKYcC^fWKWKa?r_Y4eu%j*%8Y$lydIYhxYjCqc6qMmy=900h<&cX5Fz}KP&tfnWShsTuhcDL*@O{9*qLg9yCZ047&g94#FsPvha;Q#~)gD?OP79tNw<I#9H9#6v<5&Hr3K*y7koQRjj&B5X@FvDnu83!yFKp;W@gMo$swcb$FacZ*M{yWO$D<4H2@Le&)${h~KcBNP&-Zy^$%btc#N9Be{=l(o2N?AlVeL_Z8;5t4VOI72;jJX$6)-O-U(OB}&KUmdC{+vE{DD^2O7?aFR${uI2?53M5eCm0x6vhHyNo-rAdWWS^-yr_HaU}t-RqX}lhfxI4`tJ`}s<}x$ge%U~@+N7ZGO0r0hnNArBu;grkz$U?`q#%HiYjS>XCTD7r^Azt%UzHaFc30Jr+mB)_m-M{2c!T8LM=Z1JJcvc9(Pt4xQPrb#Qx6dhC09?h7i=yNU9YV1h;L(3zIPM1QTY^`E>#*0nt`#*nfB&H%_r`*cIUT?a}g_4-*h}x9J^A;Hri)nuS34;yaKKm2PffEDP%rkRQr@5-w=8QMj(CM^BWl&k;O{3VZ`x_i+Iu_S9Nc^HzpZe1921WX@%2%Q^1(86raYqof`#%b~Lezvl6KXZn#7>7eGDhQi@I6kq38P&pl)-aLn;RhSC(C`KWmyf+SReomr0w@-j)G_uz)5sFw;gORwzBH={(+myljM>Cwasp2#dITC5|G+bjoqB*%yX?y%npfyZtd{HPnB5j0U?)u*suMvUhftXIC7>kn_Od?ybGvg!Gr__6drpP9s=jEI9xxy{GSx}<$h9Vzjc*p~jwvxuqwmw<)bW||Fvxx@&O6rO<D6L>VtZ`*A2BB{HF`9KgCIB+p6SwK++2%m`<3(8NEy}djtl};hf(?ArSL*}Yw=jzvu+tD3kZrky9V|+Ex~62(w2)GM=sn?hDX$$!R76RWSE^Qs25GG^`@RPA^i8RE*s2;p`)S?qT+K0^_MeudPtRN5RgGs1(Eo*lMy`tdQ$>=Trh?HfKRMfe6}%cn90HYs??pWUwpnH*n{1l;l8?SMVNx499FTvd@$3GK!FiK-=Es-?kC{BxsEYfN!?WbSCZOpp=wk1Oi9?APj}^o1h>2mF&ZI;&tAr|bBG6ygPCcJF<e!Jg{@3zPa^(rUQHMabD1cdS#x^9zp%x8*xTYL8xNPrhq@_k`w64-?ZVz@^!vD#RlJ(dv8qQ72(W7MVj>ZG{CZcKXl{oXT@B_b-@E7pTCj&Jw^@e(fLFh&Eo5E(3{W$AeTkpZ&!8w3OauFdm?z2Y)d9pT^Y#eWf5}eu$ps_;~bcjTruq0tPI>Ta5qk$1!=V7iY=5k{5+wh;{KZn|p^3q@i{(*PwG)M#HLcjMo^e0KmGG?ra!f?LJs?&gYCsQVhRoNAWz-c7lIPn;cDzuYD@tSV~M*i=hvUtZU!0`Up!cu5J{pOMBUAO>IAb8Yeu>i%a2tuwj0nm85c`6mnK4o=hz<(T;PM)mdPiTGEZ|lw03Y&>;$PN&*XsZu84;SW)id;m^C^+#rhJ!A!<UpuS_9yx7YQ&@9F~B#?76GBzEXCOgm1BcS87ziyG+p<>s5|`O>2Gz>qF9kxMrf9U?p^>_Q&LW=9)x(Mo&%15;36Wsr7SaigSmwxQS-s0G8R4JMKs`wO&OOKe@I?kz_$QSDWP3s#Zm|J1k#<&&IyBg`vz3tffEm;RiMXOuQIZHQUQkJWYE6k6j153NVQ$TARjo$%mkv_sg)UTC704tqHAc#w=N@dXAbx!PWTVPd6YNRg^T}9ihp;99|3SEO26qnBO@C1eS4vQ>1jG%mA+*J;>;YGzk>2b0!M)LW7=e!^YxQy1p+3zJ$Rg1>=6$W$aFVuU<<o?-<)ceR3WfAD~*3i{3>^jv!EEC;a;$YJtn4yc~>p`BL5zVkr?B-qW@?0#S;tSP;sLr^Tvpz^mcaR?w2?WR#TQ4^d?2}sO2$__Jn3~^oGyc3&UaU%pQzDK_6{}ynUuYzC9*4m&yyPDZo?qv(huHqd2fX)M+9Jy2H2KNg_e>tg^hRLQ>&C7s_?`)b38e;TrRCorEBUZu$%Td_=qEC9^fzo=5?<csOQ#9u^F%2QMqgy6^=;4g91#nx<s(@wp?>@FV3ped@FxqS#YJGLv<`Ixw7r4z}8w^ri`H2SJ2CamS>|ELzq-Yr%naoUHyS8vU(6Upg~k`QWx0es<*oQXresitRy>eBE7UffEq=ALn|5A!K7du3H!x8s#Rs6$yqh@#X!Lh3^FwLZQL+h$EEjCjbT`U59)u2@5Bz`kuUx+@prIuTKd9MWiNL6Km*>O?iF)6qef+3Ieq;X@ZxxgKT?*Sx?g*R>h)VZ{!(10ii|%F|ed?$;q148&<_FQXpJg*0eeP(kd?ItZ6KPeIB9r6I*YYK`*a9#bG|XSPMoPXSLiAD~hQP2uRFi!mJe~9pZ~@|J1v#MS+jipY|U8|D^NI%TkE+HFj$U5jy`qF&?JFJC8mqy!4+Y>jCyqg-*W~9L207Rmkls2<+#(77b#bT?&pD3UA(V-hyiuF88Mw1|DMXt#6!#oVlj6uwkPDo+L}G%UM_@(SsJE-UFhATVK5`EbY^n`?y2d@Jm?$ps|ntePXu84UHHiIMbRc2&Ydoo!j9>g-%YZ`*8N}eCs}J1K_E9+lM^W(7bFP(oMvDNG@hUh?3At5W=G_)(6$QAZs1R3Va`K#SdrwCo8iE^3T@Q!pPf71`v-Z1`t>DUQk3gf`B5XMyOg0AX2p<!6{||#OhZ7@dq(|2r>~-A8IFlFoahPl=&!;NnLP05tnkBe&s;|?862!#hfsI9+FEda$hPexs50~D%TJ6J3kib&j!-_knzj*Vf&N-Xo)GVOPjUpzkV1sTRCGXya?ldO%@GDhlbw#FxqjQp>}?FcH6&$S3GXTgP3<85JI=G1({WoBGaG@yXz2Kyw31yUeKmjUN#H}D#Nm>B6Cb@7MwWVp$iq2zUHEU(LO^eR=ti+QlJ)@rmi7^?a<Ku>|z)+Qn1*5=!3`{8qVCcXI(Kd%s>bZ-nX@V*((x%gXW$?+a)O6DA0349#mEMca!cGdA{KKTMcO%?V82YElE=P)Mg@XbJB+d;Efsd9uiBja+#@CBr<7e3e0uv3b}Z}^tagx0wG2~JATT0N>L6n0)Bva65I%)#6l&P(JOhz39GONPJ6gk)BouZ7AjtUyiQxMo&X|_&fF#dFLQIAK3>C>@|b(Vc=`MofwKqdWi_(;GNQ-wAfaXd$=i@Nlo4G%IDvYo?ZwB&T_bYn00wyH&`G*XScB%oNvCO1-heBJHs0~`S#r3z<f>|>M=~}&Ey~BFrWmfX_$Wk#f$c%_uwLO|FlFKbwI%r|-LJ{}ClCa0iyu2!^2H#g{zcS*F&8-P&sm;J_lru(9%CNk?*nHCISl*i67efxUn0V0b*{($@+n2vD#%9W07+)^^g$$YBrPsU(h|_^ZCG>ldBO&-ktdGnT3{nGr<@HVmx65i2A%RugfSpVxDW2o>6;Hm^HQ>69lXfwm}0?9U6Mg`3E;wbQs%FLPf?yol=`Fc0qm0VY*gj_Yocx*BP^TsxqD|vCeIrzOdro1I-4Ptq#XrrgdnSEt_phlf7}I40d|ka+dWcu5;fcO0S=@@04H{Ov=rkHimpslGV}3>kHrZ0a~bZ7Sln;Vp6xgt(4k$V1HYrTLoy#ql8dC9z<JtjR5!chY%gpz7DxH9iS=LfV$%xQ2f2>K8^fNh=)qcpD&H#lQFG-5L7WWu3QIDfG*PY@*Bx&B19wcVEBUNU@Mj(0x5-!K`L1=SX1SBNW=IZE8QxWEakl2wQ%Z5mgSFz4t*^S&391eaF}6J~LelOXlZHy(h&p9-RwO%d16;jOJ$hZbQ&EYY8b1|sGfKJdP{}m#{&9`+rY!9b>7T?VbfYo|_8ez6-?*`u29pQ%-tf%M=KFlQ8m^g(vb{~>*m$70K$4d+4Jcd4pKny%e*mv|4fWQKLCF0{+cBazC#LdqTGjW+kYuQt(SP<x;=NjwtPbBiWX6e{(XvxY31RBNbuuCz_Il$qejj@DNx?G3{sSE0H_4G-K=Gk+hl&7w^AW!{7tv+ai3PANB}@vr0YdKyn|smx^`r9zpZ?SBKY+1BeYfjRgtUuqeRO1$!e9_t$mxl^gt=N`F~9(FD^#osUtrX6N#1QYIeq_!wVJ_x%?KZ5WMsa*oH&ZWy$j(~6{{~mgq`_ES7=3|S4*h~7QO-XhP-$b;+9oJps;y*ZbzLkLFUr<6o4f3Cr&ERTKI4(@NN}yA30T&DgSTIRCR4kP+X`#u9S843w?gSuwM+<y-)VgoE&<XubTrkBslnHOi;D_k-(3zLO_n^Aa(H{qCq@m3G~xSt$Jm7+=lj!PcqrWxRk?T)W$9AP^l-8?tMaIu+z3o?lpP92I?HnWrG3uxBy5rhR)^x;t&7~tQwG)BpUgl$W$pg&j=Tz6P=>M<S`0-bA}zEt$s5hd7p-qDoY7f6XF1YMx!%pK?*}rfHwnVUW_B6(-JAA+?f)EY!yec5PUDyFl#?5(p=UU4-$bxn@6IS5|1UUQq523{9}lg_Zo-h40%ZwLMQ7^z3Zt`c((?mRGJQY8x_VDdTWJQ;8n0EiWRJvic{hNgKh8E-9}zneAVdPN}5tBIHOdcc9X(b5P{#Fj4%KBW(V~s9+ch1HR?)T=R9QOcj;YlS_@WqX*T5H7dj9$^o}wjWa-BozVZs94;AyyBtjm-=W#1%`-hFS0G12dWxF2<Lmv-ODSXO95kk{e30r*^i$ycc3JF2~@q!hVW4ovX|Ld2>hwU@9-$pi+prrU+W191Q*IzqJW`2y-cMU;V+47S4YN_18ggK&lD9VoDT7#fI<vik#i3KM{Dhp9*DrFW6kTr+guOD8^Y~t*pvP`j->?qkG9DF_&HARiU2W832Aaw_<R#k^wc8uV61*tWjx+ir&XlXaxFcU!fqKql!R4EF_W^gMDjTYr5U9X@YZj<Tz?IDt3FJ8O_OCC3?CW1wWA%C!FJto593Kc3?;O=r+gS8BJt7HkLE1_V1$A{Lo3x$`|pQnpP%L@VB4`H3}???QTpD+!M-0$KME<Ulun70KyA$H7B5cKIzSD=cz&2As9F)I%Ffos($GcE!_E6L7+k;WjU%r<_PV)DY{64QyfFX?N(kYOfcP`lm_aU@SkQjeU(L5L7Pf_9CRi3R7PT_4&m%JT>LzlcPBaMK8nzMFQ+<8Wrs?8zGxVm35D&tI^S!Ap*Y38aL!+nKGAj%e#MNU0l!o)I(gcV@f?>9UJF6qqFovJ+g;OnXZw`Coxva&(1Pp;?$0p|L=XLditsITf+)X2PSi^^f&fp4TOk9_|kg<C1J>YloyUL19q$c+A%U>L1XuSNr~y2k1pRpn6JEuH#LE6%FP*g#gj>Nb7!-!f)K}Ff%p~i_R=yqFa~vwoay>vg{B{6EPeLXo+%c>OJFv&WS(@2(-P9U^SsAF)3Dp!>joJX<73f8QHI}d^;h5k91>gq1dPb?7+w8W9871yu9l=tD0_H-hT{TE!eYKoIXLxDvQWtQ87SDT5%dmEBtk#{<UA1^)KUb94{?oEZ^;aXWIb_@my|ttfNj>X`F7(W5+wIg(fkhLP;>X%x)hxW!2|2UB%B-J~yIJu<YZCIi_q;pdl1t!$=?%KM;^0IBhR@lwH7I&qEDhxpoBV`Qt>m7nN>j)5vc*AkNqoUADmqzIt~C1uG#jQtLMqsqq0!`Sv1cWi8IHCbDFI=El>{He5v5PqV2CO`|>c#~SsgTFPNqHJ>W$P@>{4Z@rXPYly(&h%^t?`<I!Feyn5M!jaBX|4m{-x|{Wk2iis1ZF8F!{KUMF8+XQ%dvJ9xO5d1P)S_>6KVIS?kU(bRFi=U9U!@?#;ElNwiN{OCB25kGiwd<CJk1)u28?aHdIgr%u>GyM9z>5v6;DWPx{c3%8PJGfy&Q4A=vNH)=4UBQ3e&Q#g3&RZl55e;K6K{5=LSctj@V<Yzq!<rvRFbvrLpW_T)Uq3u#;iV9|e8aBWLgzo#Q-59A~7xt;#(-^(vGAnnpfEdkQE^*#)r#|40i2|Jvq+OwBZqyQ5lkm<-@Xz%3nz$A)g(h?127F4kmQ>iQCN4zR50p&g~lU)v8~JSsR3P)9W!6{J*{k_`?vP$B!Gk%GJz>NdDdPQTR8iv3Wz2>l?n26k>cwA++{tcvxG)Gjc)9o4_2A}VPV)?`(F8W;m3*G=S4Wb$E5dNiGY1gg5;avUux5i+ZFlQV|^)LmDOr8fFVu)vyVq1k+(fFgeq{>XJx28|@xf&Ya1%VT@yt5tbc$h4zsFmbfg<{&f4aAn;SBod8{e(E9e!OT%c!+ZUXT|RX5G082x9b(#;@k5996gl@%orRF$5qlW@qBau$q6v#UnlEiqW#g0c_>|d2wtn6awhLbx;LaRDmV2!BA)ymJWIZP2Ck0)&15s%YNpDp^2lEjI3M#w8*c2SV%{?5%_xRout#5dI5C-HJ{vKb`QHHFC_Kb#1&woG%slx#wW=J;!Uwk>(2mMA`I*)Uq_dA6|H7PpF-x^BYU(T1a@CC+Y!Qw~@^5}cO@8Cgpg#!v~Oz<W(_4{F?gsN9~3En;^;WK|n-Lu#r$nXP?O-BzA2LJ4XwW(gMwj0zD&)4t@=ElGciV~cXl*4|Ol+kyc?K=A)=Sm5JT`ZI7>cWu+bU6-=XW(R6+!>l?fP6Wv4BQG9LpC5oj=KIi5DR@)F*ftx|8!g1$fyl-P4~U9WO7M&);19<9`z1!Ch##Mcj7Itt)X1|87CRw77#pprw|(C7ZLn`=Hq_|i!wJ!1)7L6%Ei(o<`>&oXC`=`l|-GSmH2y5#E2UNQs9(XuPKgb+#t-Pn<ZR~&dOMb31FZ@5R`uJ2*;U%GcYb~R+_e4<4+ySkb0&DoJkp4@PTZ`!Zm%el)*o0q^C(GgD|#W3Vo-=67tgC55$Iiz(~|MB^q`LFn=nBk0%&-M^mxY@i=lK;Zt%+bk)il<K8UO-_#6#9p12oUXccylN}Au9gaXZI)ypn5aEr^QXReVey&x!qq$G%ow{fp1u>WOy@O`ar@lteEael(=`f#D6Fc%23P;=gwRYrNu`<Al#AfIdfBs@Zy<ob4m7R?+bRz_ZZdY)KNPMdL326Fy;h7M!qJ0Ri+RPNl>aRMP??iTSx&7&mO?Y(<G&<)rgfRoE)qt0k(27Sg!UZ?%rnv(tu(=9eoJ(?R$FOyT1wAF)a$;W0{95jy%)3-Tu*mK^K`GIU&%Y$YcQE}ZZwb_4*)H|1nQUh~F%n9VxsTbAb9xhyD+|;Ppa9R4YbgO9siHFGX$kV5qUtGYW|o8wYsrll4)vGP_S6Cf3ZB_?^YE3B227m?2`htSEz~rSaRm?V8PB?|0lTTZ7)0w3)lzx{<iJ4BH1%ScY5vR&g5y3V1;?#Uw#)$aHCGQt*rlv{8SBG%>3te+k@h-VWZp_{#1A;SE>phGA3}bw<5fj-T_C^OjCo4_NV&N~P@vc+Ja$q-R%)yT#sQ1_7{db#RlH*7Wdgm1ZRl&>IXXs1GCbFaG=N5E9g!x<G80ZvB(!QQrSYb8)<oiDc1MbOYmwsMuw53za+cWr3VMh()Bi4yk5IDV;|_-kg)5g?+$;FvGHxEOS_;CJb4kvBnT+z(D(Xthq7qHc^h>~8nz~W>W{>s(X0eB&(dnd#z>}@A)@uQC%pZHANa8c5#OmSwwaJC_Ky`mH1OviKov03*D-oeYAdPWSKvx=#YRPN+r90S!1>EH1GtG!(wNEF6qvaX*d!h5<UcFy(ozdOw(55(!<^c<Lva}&Au4=~(YRf&^^^EvgQ0aQ)oe3!KG3S1q_2a-@yhEHY2uAIolQ=^Mvkx+u3|dm~k=nK^lt5_b?-<n{zgIy~2bs@Ut~x0&zVO9lA$N+Bh5&4p)Zi|-Hs5H67(~4^i3<pKs(0=v>@v$GK(5TRdbECz{fY^`-qL>3RHQvhm`<cY>UWe*Jbj8zHQHGs5??ozK0Y?|j7zpr3Yar9Dg@K<v~#v$a?GWK>g!mvP4bnhN?zc7Zr^O*0HJERyjtd0KPUxrpuH!@jaHGW2PpPL4qe~_3&6`eT61`73QID8VO+9k@AGf=b|g7-NlL?V0NOX;=hW6O)cg%%^5@^xBKeQnu)#ore$;`Cy%y4C`IE=*t__yQKOO0S>WXA4%;^&IfD{?et3URwEujD<LsVlt)f((&9^Gt-)Q=o7af!z)!%@rn<FutP!T$JmXl?G3V%+>8^Ethm3C2c>Nr}#-vcM;_emJen5j3eC*0SHK3;a7mr%P_j+u|h)vcD#bCmwB}hZA9z0;CttcLq_=fg*wl9oJ^s*7264f0$|;wvy_zaz(DP!u}u(M@oa1d|BS$Q!aEfgI20hm!t7KZ?xgl2wk4qJ-=W1eS$8V^mz?pXld7LcoiIJ<!?&}bR9X`_rqwjz$B@)CoMieDXh^&QnO}SVLj|f*|*vT8ux#tk7NcJXS4Q5Vpn{-jsMK;D@XhH-UH~ci-I*7AiiI$Jkj>lqePJ4VPGQYSinLUu%Pp2+72<mOxN02zh$&rZqSrFf|XRvW8W<L772JH4d#9n8oF-)MvkJu8McaxvxWNOcW&x$?u3O&08}AadKY=`g1ET4Ym|^sWMM~WUQj)~%W6OXtb_=hWQcil?9Do@5yiHgnc~C5$IFLZWD-}HYAzIu97!<BdJy0z@-hvP8n%1^<4HXVIJhBv<fHp)sSTzstSG7dV47^g-JrUm>piUy@zqRVZ2U4sOnk$CVz4|6ubv+f_Dvblj9Q78GTLwshICvZN*Q^n=5wPyxe^aUM))4cD$aA9=%|GV*}o9|DP>khf0jMd5S^$H-eN04P@%2~J9|qd(K6O;z~EV^StUl$8uDkPNpma;^%tz1jWhdeXg5J8+e(l_jR;1A@96eB7kORnzXK%>7EvZ!EEKimoRPdty*M*(XVYG)Gqu-Mk;d)CCZ7}eB%Z7(WreqaKP^@)0TvwV5@7@(cm~bEqcuXxW}GoaXq{DWxo8@l#4AreOaCO6*dvKQrfeh+pRjc4fry>@xDccfCHZqGmhyEG{ld-2n>ts&uzGEw^9irTBhDDFh$iw}i$$RnNwG%^pNVU*bSqS)yP0D>hcLJ?=z%wr-C|(IRAqd^K+DkFZe7SA=aEe!aesoT^CN`O`uGg@`VNfS@Fnbki4F2XNey3Sa4L1u=~f0VQUkU^r>JQTkr$2dRlj|r0a6HTGb;SRn*$${YOe|oEZm_BKs4%WaRvbhT9i7F`!OP%?GUxJ#>fADk!IYCkMbV?Vy`RQ5(r}(>1*1|y4osc!VtPLyb2mYk%dW5h;0Na^()St#9i&=Zf99aVS3j$r-o;>u}w#pF!jzsdeI04L%ja~9<w$1HBSjuI;~<9%V|4>?Uh~lq7k+g?hP_X6bp)RuwD$p6pbHjLE0I#kP~G`tNYx?iIt~kLo3NpOOs5m>nkOTQFGPPxjrcIO3{|gk(xwq?-Q?5Q|2f_=$}US+#4Apzo7$Bl9+t?y)+wQwklP~D-n8qLHckmK2OFlOV+shA|yt+erL)Ja9_*4k*b+O#knbZ?KPodOUoIVR_Ko`YXAc7neI{h+5E`s;TgK&O1+mIFlKba5II&-P&j$XxEPchDZmx)Dtsh_O?v;y@(KNr_#JMX*`Tz!!M-q>Imw<4b{g#Gu6Aw-RW?R%t-S<S*h#|iAD+>CEBrKBn)P~G1rzff&K*?hL&9)KPf5uM!XMkvWvZO%IcdYUF~xMz)iPOUCUEOOZtQ*op9+J4TE{Q@rYc|>)ZZqW`^G&HZa5?I_?>&mzubDnM+~np!MI^c?>i^A@^7uaB9`^E{^Lf<$vDTu37ICR8p)Bs06oZ9K?QD&+5a$w&Et=lY7QbZ5EN-X|D=F@yvtCz1nxH<WThz(r{n7v_XB<)j9b<2riKJj6r>ND@yxqFC*c<quq3h)M?V*Ww}T<V|F|0+MpV0<UF~{h(H=>O%wLR&Hf1tud;YWqU@_E5^eq9{ArXH_z-2o>x5Y>=wyE;8@7nlTL&k-C4bi~YA}WQ~;}1qFf<dfayd5|3EVtDex9sBw9x|fS10_%QE5I4hzr1gZVHMVa>^@W<$ESiaqZ;&eLgG_$>pJ49dlaq=fESmeQ4q=i>QUDSqy=M{P!<h_N%+yDY+VrXKgwNj*X>u`3ezXngaid%4YI~2o_~0}5wjuwa#HU$YO~nZoTrHSd~2PTmbu&72R^3!wgtU%0EcnoCg;gtd&VNhmm|br?DVp*aE!lJ!c0$C-G<20Rl0lRKSEqYc0e{amrh1h*nqoQ>M(HI!%~%&z&Yz;Gl2v2uO1o$h62J!F^7CSX2Na0eBQWo5+13t-$T8(&s_YFXc?ASA#b3_c9g8{0wqgOjJrLUsU#OT`L&ogO?+P>jEyl;HaM{Ur;%u|S7=yvLZqys50r?L2;Zv6^e?4p%9iKUU-=)mX6tr`uPA?bN5A>Tilr7fuc7+ogmd57mnQ&HFJ<aW<bpH+=E&<CdxTyvniy?+X9I&uwgL{fGiJ>Dh3A4vnbWuPkuHE58stqM#7GuQcGFr=_&7wu1tLk=$(>nOBo=3JL3#dUQk}`%R6uidJjWgR`$kHW@xTuegDan!fv*X?trgh1JBEK-2pv)HCpRrRfxIb&2qRPyMw$toJQUO?mCb<Tm2<N7&(mfQG*S(6d~kX-MHsT-gC5SR%k>|!D%9s+_hy3PywB>%3#d)MpNY06CIjy<WIyIJpv~EeRXSZhaPVeGk_?g1E5GA+(i*O>9|h5PY2x+P+EaJ*rP@bh3RypyxuYu_N)&T!_q(V<VYbCQ7YQ*R$``k==xc4C>w232P<w7FeE2iCAG~Pocb*KHu5MimfT@FJR-t)z@4Ij$H8R_;?Z9FV^jy5`;@_1feq_y3x-`x2A}V-(ncW!Kx<mNN(<H|X(iY^#T7KcCBdSa`4}fFw%QxOEc*uz5<}0O0qp-R4VKCvC`mck-XzX@ES#x0MALlLz&!*?T2{x;#D3Z@8=>L|7<LTzWod%ZP6D&uS%H_QxpN53TzAA&?R9g%;BKbcAS~?pcCZ+CBL;_X)%pW$&E3wfnb*9eNNU)z$4_v);>eLNgP6I@LQx7@gdQ{QT0RwY&6HwU)c}?B{tyO7&t5FqAjTB`mzz#Cn11m*B_gl@@cnhm$#e-pL1Y=<XlS|KCYxAo+-Oc%!((2(+i_AcE$NTHCTB3>?ZUGH`XV`4&-vsFA<h<@Y%;PyJP|we{!7FUJ8Oi&Y3L%2=>B~F&52+7wd-c?V0Z7x=v$TjvMW$)F+rZ+5Y+S#R*Ptm|zDz(yF#=<(^-Z;zes1l6an~Qb{38MFb;_GGyjyoAdB=j8o7A%Tx&A?Op&yn~{dbcMC)_FllE&g^j<gHKRkFzctPSb;*IF&DO<bCVtwt0g*7w)xG;;Q$y~xzIUD0WEFh4C?rd+4lae{%f`b}|`jX7%47pCQ?hgy;^=XojmN%N8lTxxuS<M>NDpaS;@nfL|pROjHNSok6$3N+8*p=BIQr_ys`*Z~3>NU<R0+J=|O>Q|H?C$N#ssWH6n^~z@u#~Id=9eXWc&mj%qR9E#^Qb3DOp_}L?6xkjMgddALyvj+To{h0=1H)aV>sxU_uf?(flcY1!o2V^JA`7Ghu+%LbgG?KK_--w76PDpCB{AWEtsidOhd74{Q@5gIR_YW?o8O;Jtqdl-XBe{`h`U6$j<lDWkIl^gv7;w}nzv$~qQY#y5Jk=<`$>dB-Cy@}<64;8m3`TURc>IA%C6z8L2UbA+295!V&e7Yxxk=>bT@jawqL?*Ul;A$ENoK@o3`EGdV!ta=M~bUJ)ec<wfl&p7hmMvD*5mFUzEbGS?yMYFrd(gQi}boEt&Txr1IROvM{Hu;v&&V$FzH5_K2skX7*`3=V2si_mr<%bRM`z4NoyvucvO4+>Y=I=jgn3^T1@Z)jUZM5L<7zSirW-0viDq;df+IR5|YM2wRx6oGuvIcXYPpEspBGLEJ_KOYX&7kEI5!@B?8cEREm)NDJ48Gwo+38mX0NnVdbi{g4E0Z$sLdK>sZ1Rafvn1JCmLiY!F)E?^Q|C=5uXK$x!DhNTCrPc!d&o+l5d!=E7ULq*d?0B`ffMxt96n6X5oWjhnGjieFE4jp<tF<WM*^qyXO$|y~}j&*Jh(wqPJw9Tr__Y){Gm1^D|+3{he1!yg$ThDc==B6OW!$aZKqa5$#+<5*}_t@x&svDPW%sMaNN4%C0s5?q-ZQwr6$z_(Bd?q7|3$q}1wQ$~hTC(3!>eR-7krSizqS^opC?B{*PTPsu%ozCi5f)&^h%C(QpgHOpk60tQ!p7#P<tF%*mZ<WLjIkthtCE3)Ifarvl!GP;s~pD)k`IYQkoE1)rxfsiuATsGyy!+vqdg&C-27=Qc5@gCvIIl9`dlW>XOT(1^~bpxNb@y@H~DTg5<*<gOdza99A@EoRX)oo%m=B1u%f!aRBQwkrKnVfb=cA*=|(%w)ho<<(m`+Y-4DyTzg`|7nH#ez={w{mom_8C!rT#PPRzv-pImIHTXoHBY%rZ}a>bsteHUwJB|wYx_2yI%3dT{CquD1y15-Ey5o>gnZF6iobkILJuA_x&s8kdTwq~C``&_j~P>YIHI&Qle7C)Z08Fg;9xKACAZ)^I(2$_cDJF05TF>}Yo=xe~<@3mu&WE|_qgzgWQX>pz=kZWyfLnKKzvv5i>Vp^iRC`GxH2$66N=o)Ku!-Q194filonAOMQ!-JFBGT~zgzMABARj92Y<Q*ZV4m(7nj*~OeN-<7FsRzW_C^a9rJ4M0HnD7@WO(x}<dYx4mbf7mzau)=Dg4G>c?iL#y(>s6)h?_>_QyL)pEqBR|#58~6&CBI|V^Ky6g1a7+kW<qVZO&~C)v)7e0;-4d%1luaS$1f7RfW_1O^8s-^_vQVT}>f1l<!VwIuiPDU{EC`RgL<I$hbvG>sDh%a|pe;ACTq=2rbBX-e>%ZE>TK}OYAh=HoCpyo$OY;@C?Ez^C5BtuIT-@cX065SKUNH<`5qjAFQ8<^xapA-g(Ty2L(x3XpjR9F!VE9V#Kw>4-P)+hm4ofxoD>-KFXq$TCX$t4v+q9nIMSGB<pBpo?{DV>%{Jap4H{%&1Mqew&$=5Bjsy;Yl9JP+%emkD~!k8zqJcQV&Yb}(2wjMR1EGz=$X;99bD-Wah%~9KeM4~ia@$C!H5?c0lW&SsHgdXOCXQCU;Z(;k9O)`G=1I;@yJ719m}4@T9qudikXFKIgxfu(}@38;2}<t?Lz+6V4jBTT}M2}$oeo3zq5$!&xriw4bn|m425Z-ef6*S#*Ujt?tlW1-IU2}Ld10LrJt{apaQARgF(1D(+;_YBQpyk&L&us>%Q8Sz)elCP|S0+1BR~VFlc4IqW`wYNl=+1F6q)t1}qYLvHiMLhS;1O4_<ZrZXqS36D4m8i@;U|<I5*isd(3TZiZ&D<WuNPj=htCxNFGbU$R{X&Oho{0=k4^<V^PpsJ*^2akHYLQp|LYE0~8(J0YebMnL?XW-S)EIAPLAl;vnJjg`K@IaX%2Wheg*10_dweEhH*Ki~_ekVA5?CaZCP8hwG*KeSbxZqGRSrIrstcy3{QYL{0R{RXBnPdvFut*m0|L)IZ7#@!EK_a3RYO}8+&DgOCL-n?_v_}$d#Do;h5Ci=!h!-z~1IrLUjBR4Y7({edRat+CgQ>_4+BS|wL!b`^LZ3j+;zT~1pVm+!=lK+ZlaQIV78R1a-O-Uvp;$LVJ15>N$*MS3M#%pV@jzftMlKhFZQ-Nb}9@tD0b(4V&w~Z*(9Y<mWTeJ_^$X<fniy=-7w+hsX(e;pw0$$9n_!x-5LJR1yEX;|e=ADGRjE}AE%1+nl0cS#Od#5HeMTvHoVdlaWP#3qRL6ZPatD)@9W?nF4=YmoJ;jA*dnB(-)H@WN=0DKeGV2Ku+c!C8YlxLhP!`7GgUF3g$UjuRJ--S>|YTAdu=CYi@8gx8$TzLwKvP?7hBZr!EcFbg1d(h&o3g78#DSy;`d)f_6|MADt$1qMp49L$u)3XORX|aIvewIrwXJio@CF)yZtviJgCBK)1|4Man&xTJ&H~+q0+(U0K9a{KZORLGc`@FN%>?`zg$n+M&!LI=5J+0Y4juSu2!eDj2O-&4yNZ3f5gqsDz&q%V$0Ug4cL3A)TIIvf_&<@j#ZB6kLY5<5q$MtYn{p=-*;S3YgfxMpg43bBmgs+9QYJgO4R0zc5<Ubp`-k!dI59>ts-W)DSBTE}Rd?98qY}9d@igg?k6i6xNx{2%BtcQmn0=ro6-9Cn$h8z6a6Y9O#=>AX^C<*U~D6{AyUL9~scQqg!ClY&NU;!hHjf}`IghZWV_&29TyT}9jVvqKQLRLw6PggG->^UwyIM@JF0g(w)GM7AeN@iYyrVZmDv8<At)gzMs;bZ>iu(c%eENBP7rb)-s%+S%-SBEr<;DRKhAVLgB1Vn?ueN*JQVv->16+vlBM2e%{ohTe?Ma52-m}V-k=lpL)f|(w~kY!`2uA)+BOInzF9zrDb>;u;zQ2YbgN-kXcyf9;_qbj<4ItGkCX~cXTe6Csz5in;CN=mxM$_F>e(ci2j>Vl_IA_~ocNb<rG%AJDbj!+A8K(k~sK-#@#tU*i=xE6(<7_C#s2On!P+Ik9&(QQQUyUxhL)*SJ$&_o&qAy?Emj(KCFIX2llIwD2_==qm~Dox;QdbJ_N=>S=fm1HPU+*-t^Q0m%a_}W|h9-yKMnF~_i+|>qE`3!=2PXR)3JFK-!4|DVsG&NQ*!zPXdPch<xxyU{sA*>PYn@uQNfY=zf(_{iy;<ai=Y0541U%se>Bd-9U2HHoD34s^+r5I12_R^QP`nbYYM|9nw6t>S`ZG1#=QF3Edjh!GDETpjK^k@=}!&*xBJx*A;Cbuc6y|S10sPaKJ@tj_q#0`=j0B@wlwZobfnCG@4lyO&mhW8?BWN556pmUvkQ9-Q;%Z0F|L3%O=CK$^}tmway7}<$UiewKq+1<2trVVt5n+*g2eOrSJ(6n)x7n({C?JqQDpWG)$IgFxjAK_RU-yz<|Xbnkyd(`l@%bQ3N1d3RN0kw`|$i88*_xV66^{_r6EpSLusFrV|FZBDUHwgmDSA{o&fVf(Lw8Q`CfG~<HW$;W(e)}bon3z#Z*!vJ|Z3qkc4GK1C^ELqWtutMSt7)-s_~`QGwc`72_2N<4M^feq*9FD)bOKIiu75ig+txBjR*!7W1F=d-*GBl>9oB#)k3N9jB&K_HUng=P==s|Er#aBOM{Rsjzi<0PWNxH}y^SU|K)}NH3IY^RCiYIf2Hkpm07ADKU)0a;O-Ygj>JvO<)OvT+7R|vlVjda7mi2%&A6A;$cy{d1YFI@a2JS@h&yj}ly|V%s19W#P1RFBJh}6F%@Rajm<Gsu@^_+8evJ%}&1jHug+LtAMp|gDb8U~&n(m5;mw={f=oqo9sj9Hc$zW#?el{P>d&WQ*XkT^JcK|#L7qO5{nl~ARvgIls&4?aeIyhjWRraMSb6!L3XER3uQRTR)xno%2;vJxM(3%A$@%-9ey+I7)6lRB3G^<L5Z$Q5taNQlP-)79Qlf7Yr8;rQC&hj?;$-XroDZBQa4HbO;8ckA@qBbI#@kGgszJC9fG#ma`FMeHV2*hwdpr~d3SD$WWmJ+&rEm}$VzJVu`%%vE7}uwjhEff+;=?u>Y->FGm|iszkEgGrul>y#<!*3hP?Mb+GBQ4)|S!k0=26=7u}UbbM<OhP(C(SxkCK&>)pe`>*O94<C4+W5c9Xq^dENx<6`sS&LY(vTd4FpRO(sX8U_G-O@pW0pypZK>W8WGAwaW6SwKJJ;ttsB$U>{|m{W^fI<fH)RU7jK=DMg_2=m7T7_XGbQ9u0B-aSk!a6U4ZNw!gk%)_?ZdLb{9K21$Jx~^%BfOoicVzMHIJNjQQ6Rf5?NWil~Zby1RgEX2(rv7ZaZMw#F5oU(Y!^ON(s3^auNk`E4eKzkcEl>iqb%=On{6nHKXzxOpr%xT`Gi{Km!6wCK$muXF=Q;X$(J83r5k*xX4HuFNmQMXwnK5*Pic_wkFoDrPKo9b8(D)8e=nl$*9<{Z71kY<b|qQtVkr`q_3n_lA)QI^MMMVd4rYTtu^mPzptF<sbQ=P%O;T_$_m@cnq-(Zs5_G(DbO8Zo*u^-eJMw%GD}j)ihC1V{ZF{)MFl-pDRIMcCv9kRNcY`OHZsC27yID%J<)0d_ze;WOK|BKFsCfzaqrJpnb{<Y835vy$qK+Mi$ZU6aETtQMx>(Aivzdj`vyrK*EYmNW>_pJ3>Zcjj$3aKQ9X#Jkf_Uu>mxAjb&A~5hPYH46;(r$(*JO1%wVI?VGyKDscFm)kwa`udp`KrQ9vV%0x6~S^EB<IjXp&UV(xxK2WOgHXJltECN=e0rA*-NiiI-<7AN9R;(6o3&j$s91sJjAHw6GISPnkwqL)B_KmECn*|_MiBP7yaN2#}Ox)3qOcL9Gi$Nfp#_0Wd<5=3q7*@hn{iDe0lX8)3c{>pThbh=GM^oFtHYZ%DZwaM~8d#pIj3|{MuOH;5YRr>jdA?zJpdm}$h#XQ0vz*c`zmZC}tWg3WRhV_2HV{no$&G2-fNUl&9{y-VHxs$lQ`x#u%AP0UVlaiAd<Jko;ICPx78;c!MhC7EN<W`&7t+B#l+E-u^GYE;D!8q)|IAHkJ4iMBb&6~4ur~`GOpih<_qTD&*&y;9o#!ZnhaAaHADX}ZunZieLW&YFHA_T~QC<;*{BC^zzsXE*4Ly{08Ab8A_m@+9lq^a)_PK|!({XmG%-e|fPC$vJfS`r+k=*OY8cS;h3>5Ku{LisRNIye6Gt)pnkimt)OsG+&0D^-D1j5JAR+#8N#m*t>bL9@NUe41>6pIaR4?l1PBR5FX=x=ucqI^ND`3$HDcA|Ll5GL~U$4vW|8Gx=0^L6olF*muGYf#0j*a;xE#CA==cBu{n;-j~y>rE`X=S*WLw-(zp6c<b8XQ0%QFCAUIZTQ}Cmi11y&)kZcv^}NQF<(LzY&^KwvDAu5?e~0jb-giB>&W4EYjnQG64{6@ms<8_+do}mUG`N8=6<0P&4$hc-nr34Ed2aY`Ih^eg)l`u6oU|fcYzFmM0ffRRLrJ+q0hfxhIJ`eHkz7|s=@xPnHFNL*?g+J|5Snt0A`*VF^;)<Yz{v<>p7Ru#vnZbYE_+lI0FQnxDZ`N-71c*XRrMDa?{WMqYb!P5!k3oq3v@78k<`02E1YC56p|`CginNLgZHTVq@amYzP7U?VjND$M*9?P8h}UG>wI_{(Xl;%hG&wbqolg<e$>jQB)e1&4Acz(&rsv{WEI<kNF~Rt?asng(Y?4W!5yEciLEY`lS+f-*$~nwC{Tw$tT13K%z8W@eiQe#HVZpJwSZ&iD1Q#O4umCI7@&>5m^aB^7Qr3B<zUwJWyF)obCW$ZrY%MqQJ;Fr1&twu7+c(bo=!au<p8xlMxb9@Pck3X@Y9W?C4Um>3*6IM&fZRSj;EFKJPQnR81qlYD$s#=1I7R$L6A3)4*e<pBVL&0<e@r*D1H~9*G&iOGLMjK#Z6_F;M7w`A!msUK{k9&SAQN!4o8qgYYat4s2bpCbiq?c;l=23#+4+$B-J+0p|8afe!XQ>NM(lfv{AaIH`f@=A@D7t(^cT|t>hsNm4R@P#cr6CofBr*g9SXoVqwxYEZdkfak3Bg7yuwHH0wo(!Ack(aj;ZfGU9LQ|DCFX3D+Q(ev_-;pVl|TX1bU6jG+&>ZQBG$7_|}YEqnyNt}PG}&Rqtdj&3pCin*MYr_;=ch(|{h6E#nwkf5ClWTB{d`4xMBqP`nl_3gt^a%&Vf?N?>-kXlDhu4j9^bgwV5^uG77n!_p4-YN}49%L=A?%s&(VaaWc)&Y{-MubbI8!S8^`J)32Mtotn_f&BAnrrJ2^XRhWRm~2Cck+*)fYxd{2Vh&(0uvAo%oY=WsX;PkO~Zsj$ycDGav)dHk<rwasI&{o54V7Dx8BHjV%4i=#fS#jX`rQF$leG5ZA-imKz7pQk}X@`-AJrw<H{3A8}U_LVylnC$>{PpzCNed?VRi;;6NUO&#_Q{&FfE79-Oo#0fCfW5KCXi&f$_?4Y{7tcQA4BHoS+PHf<~gLJ=d8M9xe?F1n>}&GE5eAajSOiHFK-aRWko+77VuzddP9RktbOy^*rY=?ym9BXPhXBr|MLa7s=s+DH3^gJ|0mmG1jl6g+Uqb8xzm2-t`ShRQ!m#B>64P8PErA-*e*CDtr1VX$mOAi`gqYB`om{ER4}UFhorf^l8U@f2wlF+v;>#;_6%zdekYtwGA3P%gh@`cv*YZff)p+30)zT|lrwku4EfO(8J-Qf`|C>`26ybr!t#2sE<SXVEICeIh*yCtU##ph^(&$)jEk;ytxvf+fc9P6KXD0(yMc1~Db;WTClS<Fzpdodmkm8wOf~fNPT21mGs$t}t*G-c7JjcIApU<`Vc;C*;0<PY9KOnxaW`Izt0b2Bb6ySfbYd9XATrOr~JQ0h}S?C#Z=U1{hm9K^2JYasHOLO-RR4kU|M5p_D5)JZjM@#F;?O4P<YeNG8y5T_4Hv$=bx9PnNsxldu5j{UYiRL0N@A(n)$=1qL!kEyM!yf}k(4fV)p!aZ6=rgoeR=SZV&{=9x|5^uE1&UNgQ%b1lB!(`UWes*Vm&>rn!l{J}B|bFPs6&*mCM_srVerXv*tA%SX?NAQRMIFcr*^~H66VQ@_dy0E@I+Co>SHJR!I$yT#R&L2}!7<5@h{|Awe8r>$Sb!EC%526t>!}U)h+Y0!wO&`w)Qt=>pWAA8E_aqKVL3o~UjOeFT0hvUFPQkAi`|vs3ibH;vqLUaPgY=C$JdLKSTWts4#|B0&s^fJYMj6URS6v1(lu?`0%WG!Ry77mEq#2uxbpa`q`1j+fZFmhVSARXj4F8A9=Rg0IpyhXR!}gK2BP&^A3_a6Vca2X)Nee(1G;T}uN_w6)IoViTLdshmYXoqTZxcd5i0Tre?raHmY<n|ls>j=y2~z0D5~7&QKnAuCHF7AIr@73yV^lpcPcOcBV&K5HNnA!q;*NDfkd1-1Wz%Hq+bYP6zSplLI=p}{d=QLu+Ij$_$YFLG2&juUb#l<fIqb4~qxYWQ7XWa18}@it4sDLAke|4fL~JY(LLiMA4j_cE6A7X2muN|n&V2x-@axMvk1x;8)}rCF_r?+HCp{j%jWkJzh;tG<A%;i5@jw84rpw?Kjj&*<%%YBG-;SJ<L(pwXY4s`1Lt;*cR(x%-{Vn=_Abf%GoESE&h5cz^%xCJYK%OBj&rrf3D|~g2>Iaz4SY)RO)u7{sVK+R`3_h4O(CbxRrixxkd(nil(Kk>ZIF2F+`3OSOX?g}?)U5<LLs~s1NMF$ulqap)kc^9G9VMt1p5R$4-cYGM?UqyQC!B&o>9FDvfn=Y}m|aLdkWdPc7tM$oW<`ea&H71G75w=&1=fIs!wNob8MGx?EGBKe08!}K$<}FQVMB8};Bg`f>MzWOH-V;<HqTCAFu{|@=#g&EsNr3pxky5Q1SPM{kd{RaA?WHe$^Xv_AGx)Rc;b7_y??tF@VGIYptHROf_eC2Ay-`A%ns_ENxxl~9_vsk8Cm};fi)sO(|tgX=~=keA;grRR)3|w+)6e&g|S5FM&;cU*}3@!Xz6H{toJ)Q?!hc{L(p0~xK=_TjjDmdctwcDg0Ie%XnmK)JQ{8t;-%X<o49lh<(i>-DN+d&`S=o@yCES5K&~s{Z;F$dWc}ID-mcuA+3QBB(-5|{VS0EKH98j;78ZFgDQGBvKVJ)uLqM9@L#KX<nz)IJYfW*;7nwC6WK^Jm-Qq-Z-`HU^5|J!JUb*Xy%w;e~zu^4v>4?zNx&+Ckg%I`HYHQ$wAN4pYl%Ffe-ze|KFlMT>26<O_8~CA@txZ|MW24!qCePF0lev6O1hZk?^*k;o5}cDaLj5{D<)l!DX_nIH2bSSL1$Tj|t<q$;SwK&INMw3+r~C|`!3BRO+Dv%3tLYmY)E-N1RQ)Jw!gPEqn>@K+Dx$L_`zAwsI7m!Cf%KJe^nk0Q-|V!I;3U(u{QhDYOgg{io-n6fh!oJ?-YzIeLAkpfNR`d8t8C*U6z@?-KHwd16*z@(S#emqQcG=qRB)xlvTi(-eU}PSH<7(m`kJ2f%b{J_MVOLBha$05R;CG1Dg^U#J2p#0mWqmZJxhhq!>ntt(M>ggc&=3Vj)J65Bgu5WLcSyxr#6^|82R9$Has?rNEc)9W-Peka3emhHkp~L5f{_yqSzg>Xzy^n$`~k&LYTqo?-jb>G=gP`|ILM>oLjP52l2>WhUw+TR?ty_f&n(Rkj4bwbnRy~Pplkftm7CyT$@9`*POSHR#XB7n>h|Ocb`OT)>0v=G69!VoX)uu{O4k=6=;R30`sHk3_DFE+m5|Q%h>X?eS1Ux-)ta;Y<#A2#oXfL+&QAesJLgbsq76_2u)bHS}@}d3avdn=nFBRK9Lvu2a6{{5IJmyEsI>C8}+k?fAeI+T1UaJGth=B1hkGbD3+Nw5HTj2#iwtcUNn1N9ej%ySrin{(?;n6Y8^KZi|FZ_FjB2WachA@dwOo-Z)?`c319CC0>_eQ=IYAQe}ex*3Rt8|xVt_Wd3A5eVhZ~i_a^zXAT9->jE>@D2yan+XbgmN>SGX9kcOr`5iZE#u19pJ&Ly@gXQV~nF+4yIaUV-1io2b5i<T}$11kB1rI_kaT`(0e<+TnARvCYY8cfgwaH;SlR16XM((m;O(nKH1M6)HnQ`zk8D6TQH?69FitveY3j=NAxkctKZ(TdsX`B!92%n;%^KdG?skd|s~Zm#S+py*limeT2d3}vln9WqD#ixK*U1y%|yrint@CVl?DxOmDisbUJq99wtraU)S_X4DlzYjuU+q$`}^9U?=fL(O!GrdI{Sz5;AE7pxFK^N5PP*V4)AIghAor1Wa$<PjyLi($XiR2)VpzXHs=J4AD+3|UBi<>{GyFWu*NQ$#mCWTf`x195X{VjQ~*jzWVs{jJh4p){^}%D8^-wYYlHnGqze6gvrVZ89V)xY`$iYdsFQQU(#sg=L*pW~-IW>tYJAd;Bt6M+BzT4Dtx_P};Evb-&^=8=w*|Q(?=-@-!BT_iIK9PHwM|WZQI?8=R2n6y2P0!!QMn_lSa=Nz1a|_ApKIzXMqo9N>pYsC3LG&xi{_6`lg20DF_5x{oL-rANc7x%1Z`y@j8V2bd0{5N3iENH)uXT5pk{BTjKFa3kpJwp_i#lh+HXEy7qq1ZXs3zaUzFHr7R1==!CU)oly37bklCUd9v=vT-098$xr&*#lLG+NtUyqDs4SECW2{08jFHk1jYi7Caabnx%OTFW~wSkp4+Ory&!FH(xpXuqbc=f`9?!{uw@xv#bC9Q9b^+I5070&2HFmFrg^HrEyvYc`r9@^NX}i&f02o*lPcMPy`20XjTk(xcBBep_d@`Ni7eVj9b_%;>K^<-<2Q&TX)Q^Ut;-EFzt0P)h`yr=#gt{HTzJqQ=e^V?mI)gN7Izu)b0nD%Au)ymgS!z<OM;RB3N6+B73c)I3FtRqJoCRggL_*TIbpKzV}kJ=OCiLRuPaH4GyR217>9z0+1LQ!RL+kf{|nze7LsJW*LqAv<iGpXbQOO7~N{*!5*5FD_0j`Sh}$xF1c08p9Ips-^X`A;4?MbBy_xo#7YjR2WyPW1%bQFgkHiW3*<(x;ujhmkH*u%i^0H;2yeU(_0cgQtNQ(7Lag!6(xbvR7kf+cG(Uu$=3*znjI2D_)jl`L1OmM(-bc!UGTNV<L{VU5iUviSL5cnyIiXYNu>+W?DE+JCoU!x=jO}J$RXDW{WCi<dQM4grOzUKSZ&uULcTW)2L7SxSqL_B{hy4Kb*}zF{JVmFfl7yn8fC;h#Xa$J|o4_=3aBeSf=Z{srY7^F%<k%Or)~Pn?O*|=ld``rDnkNH^QAFvIo;1d!12v?2&pcu2nHFA86T0=LT*G7$!4OH~8{G}$*}9hl-&kZ3-Uo{kU^D3>CrH>`99Ui7$emPCgT3#&svI%_ep^1YOaeA@7qxZOOuSrNY>kWZO)xWGS&s6^2C|pUS|{y6kwD4Ado=(89({)wY_^nibdg4Bfvx8}yXswIHbJ9l^2su?<dgUqoG1NGfSXe?V1Wnf@PLFNnwXdLhd6!oYJ9c*L>@5^o%WVEMcs-cyd@eDq1ExlZTbhHRI&k4#j736hT?5o`m1V@!vH8rWuFYg;`bA~4qyTbMM5lCi?h^h3;J2zE~^X4mIAz}&m2=rY18IOPc{wvaE1Sxaw$eAQ1@VOk1Y4yrPmk<`(1ChCc1uNd|4WM#HaW9VuLqWThN@4Ry#sWPOM5g5GC#%YheaDSk~*`(iVk}hIP#q!iqg<a3N#lrK6MH^!Y*PqHr65tB09?39>czx>h6xgQ@23_h{SBsaZp-cmO~18orOv82qpw$bjMWB1(!xQ?|bhbs5zxTd~!c%O!c3x63IavZ^A$(3YKl_MvhxszmVtnXmROL9QGBKD{jqhO^l9;vombosAIxM(MG6ClPODv3z$2yigX@4pt+Ih9#{->}itB)<;u8^#7DQSHQk^4Z_Xd1(GsZW~keracD-1#ymTJggtn8VlfaQqr&Y)S3h-cJ8`_<JQx2sqgGmHnoRj<xcoqu9~Sm?pAApIs)c=pV`G=TI9vSYo?+|Nvbskx<^=*rcA&WESlvdiAqNLz#o|f=j(oIN&@BI>SltA+0GmC|wd9&sqf@p$xh9Z=07rjgF<j>M=;omjdqE(v!k)D(doK-y#BXz0${h>R@?oyYAg~}iO1a*<o^b|nNE01LY#}6bRPo*Sn9u|@-eCcDZOA*qr8jt3TNrYn`Dhqy;oC)gv<!yCs3{{DM6Oxi9aJssrm^yH)dMCQtem?FnrT>C5N*^wX>-<JYx)SAb{&O(1t2Q!vRR#uVh%{>4Q@#Zc3bcznKRhM8b0meoCl1_ca-t42IU>i&dlweO}7Wqd&6*wi*AX_A9b8I+f9TjkCx8BfGd-qCTcZV@R*|=Tc{zG2@8<a3#+_9I%zHOA%_NtAzIxw>VEt)#tW@)XmG6<3yE>h+ZA(6GfB*vbvo2%c=NcBl_w~fDH=Q+r)}_fwl5(My_mpdE^6kYHIe+&Wft;;W^adR_~-8UGSNv^v0a0yx9j%C=;(|e!`|RiY$|Ng5E0V+6EZQqLCs=6nvdT?H|vD296TAdcHv&y1LQa;4Ol2z#aw{|JTXF6csldY12U@CM#kVMkinaz`s2#g1B3rq;{xw9VJN2L^HxoDBF7Of1-adh7Q)Gm*dPBOeIca2HinS8WC+QsJdeS))?gS{Tfx+sw}QA)lNiF#_q}64F}m-`{AKg-cv7|M<MgI9&l=MgC`t3WxvuJ?b5<XVBh;{)hgh9O7gBvZE7PV(s+YYHdOpV!T-`26ZpK*XUK)&W%v_B1sWgGm<k_ul941^!kokw;Tr)~Z-yed=mQ|2VW!H)+uN=uB=oC~4GNEAJhPVhXW{U0_uc0zZco#yVBesj&8GP{DoSU65St*fa;vfe(QDp@}sCTX)e84XskL8qzjS8w+;%KwWR~Bb_%NI(5Ap5_JRALZ99Djw?PVD_2pRw!$fP#=s(oXV~cpa@LET3Trs1oI_nj=zV?mpxKQ#>jrhcvLyHA6T1Bs2=iJA}~BL*(%ha;E9=5r^&yXM{KaIi`bn?CqP#OnbJld3MxYBkA%~%{?VP>z>mm4hI6`;U3{x7Xi?b<qK6%_>`vXw>_T1mqPTLE(!En^$YES19{6rk!IV$x%P;i_CAYddrOur`>avdRM_upfdK;W4?d63i(u2T=%fQVUH&tD=v|h>@~il6E2o7=7p#~ILDcbjbr4Oho6;N5+}a)Gdy-0?bk5O1K2biWsfdoZ*HU|h-MIGb;Dy|HkS;_e#kjHh?J=_eCB%(mqH11pEWdYk`Ajenj6ymW3}k4y*q6m-Pg5KO{u@N-pYlB#>+=J^M>egujaGmt9d+ZBBiwRGa=R8R*^%nWTE=WBMYs^t6A&k+MAzZqkCdTp5QpQ+I-4&_aN*T5=MNEyF>epb)n_uRIKHZZgqAY#LJObJiopt}om@C*c>zmOUQE~<jy$>%$_vwthfWfJY3Vs{qJVJndjq?YgaO7t*+dNFG1a##4xoCjd!7O-J2}lVRgt({dyWkEuR|vxrkQAy?EA9}G;3agIf8a}#6?K0D()2f&&=nSSe4gYn&ceG*=j!V##$Jq{CZj^A!8#lmQnm)Yo!;=hp>%A53WAtmdgY;R8|iJR=Ej0#ZxCs)b&><f!4b~gPVhIi4u<Ba*5vp4wZOH?Ro~sKr-)QH2%&m3*d_E$nmA4UdUpI*0Io9!pZ}_J7ohu@HS~+{lj>8m%Bc{zhBG4Fn(3P3rg-V0moI5_;PzuRKO)z9~c!7!*UMgl!0BkxI)wkHZh?eC{A5ctsnt!P;bHr_+pSp*#0@75q=?5Qv^T#M1Fu12;GMDL(H3apo=5L7^;Ta&<%w%hd1~TDQb=o)%;;w>+YkumYQLPNLT$Ad%Wkv0U_%{7JSeIN#~KR+sQ7A7)RJ<3`2;x!mY!K>sv*knH3yBki?CC99^t<e{7;nIu`iZQ*esRYq#kdj<P1DvBfx@lkfW77#Tub%diJxQ*IBda>$+)((>$>r_=49K?JJ(n**;~10JGjP0`Um=WzYJe4`L&H7fF?Cq}fZFmTF2JfK)!a!=PA*1%<TiOwd4(bIjc{56bflitx1ydV>5)idvZNyyTf#Wp(uKKPI+c`FgM-yWVUMJU+VO-1%hdCH!h;+|-q_tVb0l_G_SvhG3KQJ7y$t4g~31@obnZmCXc8kP?S0e#4@s8I<WIGSEgXm=1~pqUcdgMUydHSJd~@O<!{6BuUzX5m*2Rg~ovNPxkbbU7~-W2g)WOC??Gx8IFxQX1NMry!u8p<xi)*+}jkB)3Kz=XN&*=9#^VMrvYd09EN2ZsE<{hN2&LQDDuO88PMS>Q@6*QE5U)z#<aoBqn)$kF3v1zOhLnNbO<i@^2g$K9>9%m{h|e+IkEz-_*xz$~Eh{eA`X*f6>83(Z;hEtBW)VF6(DACz8GR@PL**ZXDCtMnfwB^#|n9>zBop?X0gsVqM)^T#(ndA4fwC=hz|CL0#3d_NQaulm%ey1P#!YeX~CU2`N2C^J6}ZYiA8SU+~LJ?&)7+R_{#FiNK4L7O=e|2*N%y0H(@FgcqOXTtmQ_=GI<PN$WmtBmyB+PO4d2T^f5;XhD0dcyS_g#PAO2jcu`fu3Lj8V!?Ao$wnhSC8LFTvz&vfW-VL!1=w?6KRj`{fBcffXFz}C7VT{Hz^WQQUrVE`LtSP%06<v6e6lzeRq)n(<k@OuAfOk(s(Ut&D=lg*cc8lFruzkPN9-@WJ}Yz1ccHqYds$f@TnQEleWzEV7;^2J%k_%7I8z0L*K^BW**2_yVAAzBA-vmd+rkXQiH`iQ^#djJB_Dwu6}tmQ3UUXZvLQ%bj;~*Kxq$AIE;!{LMRVsh2O3lyD*DgtVo4JR)t0dFOjH5MbPCPQku6k(J2kx8w#jC?sEC!^dC}<H3ly-X#Ddz+Iy~i|psI<B?D&7i6u?~*r)cc*$Z}5U4q*4vC><D0I8o_?3Ck!X%S~nDW3w8E8$W`@Q~o(?RW3!YJJ{W4pif|w|H%qs^zk{ASHdnfTT$aAma27~EK~Ud9;`sm_W(~J`+&ai+}Cjh3PuFVmIr1@;?_Y@!Y{aGG8?iNg?K+VdQe`@Z2_;Q0<n5E8H3hrAr?-GJ~<mXZitsAi!1lqSCoW+*ZBw?qWm{LL&tPbtb^T>x{JC?S|-3NZF10!Vo?-Q>wJ{**H)Y|oSv6hJl>J^$dyDe@V*#@|6~usk`8E0GlC!3EO3eGwEeeufMyEc9@q9F1JV%L&pdKj`9i2SnKKzm2Q}}S2w$KpAY=IemF&#GC+0KXMi|n^FxfntqjO84;`cKO-4#z(i$I)j#LM!?^L>TgGHew^RKEg#RGtoG`~mW3@bhTYuGu!pPKJv<h=*(NU(vVtziw4sX6}1uE-}M-rerPVxvHstrD&DpM^sk^#EMAA!U=BGhz`tRWwvkkm{ShXLB?(QvcVT@Lp(pzn+~~4L2Ph`)S9WZQ+G4ZrLBbDyWg`QV6&_9{H<(~;EvIIW7Ur2bBFMvLe{v9zrZBO+^LaB_>k?ZJR@rKrZJ!Z5Xo7~J4Oh;l2`1#tk~e}tDUuB{HwJuZId|*E5@$&4lx|WraDea&w3;GX+>R~{nWC`$fK=d#Zdn(<3ct!ozFM~5_#6_;;?EPiO~NSn~>dI=9GXCi-6D^BqhYA>O)U8r293{=JN8#u(p?AW%P3fWnc2BU^Cj`uCM~(tl%N$C$dVu+eSzw-3%i+MISl0uHzX!*7!z}CFZvdU5iSXUg!6AFj|X?H$CwBJ<b3NP%xc}i$(Tz_9<`ka#Hpwh>vQ@P3@AB9${>vlt8)2Utfa~%VXQ(V0UDxo*0{Edt~0ZtY|4(4MAa(PzDwQw|!N?WW)7K6&7IziAA^>kZL`NHUcL>^61n_PD&u=hKE6Ji3hIb*Jy02XF6i|W_~C+IYyo*kZ}ZIF0q`55HE#hYW=_B-X>aNLTuh+X=^aJd`sV@ozbPjJ=}6lM*I&0-W3MGiZU$)H9#mXy;p(1JhZxUfvI2!_+!>EGNhO|B<i;*W=Vd%w%kkv6n#4F#@W?g)M{E@XJ3m=oGvpoB_mP24k^DSKx|KA4s}g-e=KUiAypG_{7-eSto3as0<MUh#SZS$&{~wm2W3)k#}@;LxhMj!xjSpuCI+e^&^`mHCG{*ri@=8?4UdS};+iw{qn@~^trI1azEtu@unkNfN_u7Q_xm47i!U7%OceGbC71+3QqjOEN$GTesjLpLpKMX6cx+D_`srCR*W1q$p8=;?rs}JNEP-<ur4h%@Kq9yDq$4O{)6kVqbgSUkU_XYC53e;uST$b>sKULzTL$_%)>=eO24r7baC1{NgfJtdBS?OI<kAGmQo?v|fa1W)wVwCBWp14dH?d2IG)8i7Ulx}&b({kVd1>|1vhS{^kq>e|7jytZmgW#ab1;GX8uP`u5vr@n>y?_0|7iepSc?W!Lar8AUY>D!{x7P`HYvbpmE7hfjOy#9QX^e&Eon3!Wk#yoB8JpYH_w!jQiAB#^$Z=RH&tN|DL)7_JwecP4K<QF@X49;!rzHvLUSM&`)%x~ky3&O4GGaMenF|?XfAvA=jm(mvN3TZ7Mmf6)2Wy(H%-<jl52E;qlbZ(7(oasXMpPAQcaWM%dXZiXXtHI5VXlW6C$NeL*JvaTQ+F0&t*`vMki^Y^eo)PjH8h#E-T!!c`6IICIW4+6jUuj*D;TJ(EP{%G@E-onYjs+9`gxqN2f91PQ5n024Z{r*aTn8MW}9onlm0@=~Yk|0V-iKb=-0kT~3WE&rvS?`QJ=GlTw6t5WER1Mf{(f{7y7;F+h^VRG>bxk{3t9iL_knPOyNZfxxQf?Rr)k@E$~_oDl?wn_tf?rxT|yIBvJcO0Vob4Lhxy-At$pJg*&~UgL1>x`l>}DZ{GisNaMUl1|~%U{i%;EOz!8zv(V|$?RRtp_b;vzu<j>w#qq@9~sLY8$|fA37P4SN8~9;|6icf@GyW9K>M>A1z;JyVK#O70iB_G1lrZ0oKl;`7{%W|1B|a4W@0#G1;z8|D8@1LW*+dtOfZV1ek@4!9BUN~AB{j!K~!ikkeV;!$jm6s)lAJaT$^L>ecMfddSToE3}$-yE*zTOKFzx^n6F>+sCo}yR?k8UC{KXeGNqL`P~#Pody=I&Vx>Wjal+c*VgS;BKG;;hwzm4XT^&jlb3ps}+N*~xmqZ`1R@-Iku0qBYiDgR%CcwOoONAIz0E@rDUTFhVi7qarS5>RAjU^VAb;svk(Qm_5<meTry$Y&vNGj&I8(2w7;|bu|mdrAAEs_CUq>L%}Voe5>W48MPH|+WbQy3j=>>vh593+U6s)><f>r`V%D$!?dB$a=hR0MRy{z%cI7y>wd{TB?l>JHtj;l7%#3HHX2-IF!~YiLDNXGyiw6)37r9dLeTNzoJgE<`1+AvveUwM$EdCvaoBg`%-_=os7BGzq6x{<qC!Cw!4y#9F5sZMkpy_lw;&5KzMnQu1H>!?4P|(I}FOQ174op(;SpY8$mG3}rLKwpQR(d;g99^@;Gm`wVUuL{y7yh+>pbQgyp77VtTE{Z(19g%0Y$?jE)Dn1*)m?X3<3&<sHs0=!{>wpF5rwQ9#HHxvObyBCi0y&5m4Z<bR=kD;}(z;>hO^cX!9>~1(<HH%FU8b~^I%{%I_?Gl{xH>p@lK1g;z8EQk>c(2npCn-FJVbx?LY?LKpugPMC_V~$r^q`IFEQC&DEP`2;gJi3KK~E35nVLI4;2{vEy2*X`N+g!nQ$vfYP++jTx|jTu9<(Ho(Okaa$o;`L`%*Jxh+w!0UX8Gy90-L6B$K<7AtcE|;<m;vnP0$-A<+&of5ffY08ikk4DjD3k+Vo?QzK7@x7|jFSjrNX_QXLJauW53x3W_MbA&{h<YB*iFEFOCo3t$`DkYn=%(+7dnD8Ja{jTQuQfL9vRLvmQQlF36e^&#Xaue~;RZT?YG1sdgB%{orHCalExJ2Bf=5WqRo@t3Jbq&Akc>mvONPu(oONb&PriC}>+Yur?;TDY+f*}uk3;UOwAI}RPU#a5cg_R>I3_nJndz+f=^`D!v<jbs!Zl1~R;@Hg)IET{0e;scHGN3f2rp6!(Hqw{cb@C*Um5oj=P>59{n2>f}1}2F+s`A6tQawZv8~4nr?agp;P0l3Un_2S?fTI{Vcrmvc1Udeq7V@Cs!u<MK*acT<boT*8otGOuGn`7x%yq4?fs7Fyy8m8@;%+m5-iw#5{M&;gA@i}7EAObjh|?{msfXKD&XYX82rp6Adh_R|Q|7PU;gSblx54!9V4T^&9Q6JGmamg95O;HyPz?B&n_i)+k|Kt;!tqAgNpqq<a>uVcd%>{XQp%K4a+{Dm)iD47KmZ_#0EYmM0L$&jKw(ED(SuJZUAp&u(oGN(qyP2l-QCN~7!gB(P+Jzz3HZEr$<7hXh9{CzR}yhWMoAQMjqq<nj!V=b(rqLe%S*CVBtLTPEH21<+Wgde*{h<@Hvwn9%$=5)EY20riTq}vGW9{@QiXF|n#RPPsgaRWW;9NalzRdr!*gQICf26Rn;E_Pn=$my&FEyx5JXZ>U8#%4NE?&1dOW;3V$-n!0g%rC$h9#U06xXKl^E~nt0UNz<Kltn^;A;w>gO?;4l2@!;UPg3VWJ2T@V03*ex|+l9JO}Ng4;k_bc@zLo1g9Tvq#yox!#_>#K<t5o7}TxPLtXOn%wkQ7bk`d&#Mk0PN9O>ZdIv*ZApg~3)I+AeGsHQ92{1NRe5+ys*Y635?E-VFcj+ZDH*9>NMZC4s?`ZD{4|kjYpu2SLg=S0V}BJY_`nRiMiyqPF{7N&{b3f{7f5hMh*C*cood&xk`%%^3JMSqE(pv5cD4Ip7Z)UxS1G**hy#L;{M!*EBklNeH%i^cc9Qo=2Mw~P&(8v<YI4Jn5Kl=!i2C?IttA6L2E3Y0e>@+!U018By5uOGc{Wey1yPSOyIjw9zu3?3q|jF(-z)lK?|c82`#-6B-#6mry!mBsiZajsY~zA<Tajk(?hV8pX~sL$-NRY#^lUvZcx#ujMGOdvv%hLpecu`Y<NS_Wjf<14lzK-^BPg>#5EK@aNk!6tIFutnmWHuD7+|vgkSz3OSWW;;&_Url{GJg2#9MhNdf^+XVye67bqhPE7Q+qo7&E*Sax~?`$1ldEq@4+($h%BJ2tt5t{u(G$5F+ZN)-6kr8P`pm1G^vVS=XUbGF<RMu`!Y(p~c*c?JRZ<e*pX<k6S;WrEu0FjLy?LM}je1eZN2Cdh&DtvZU9KC*FZ|bkuHpKD^3>Z8S{h2aB38G5{MeR1Tc+KsHbAOv~KeI#*Nuvf^Ww=YPn@!gUp7SUd;L?T0lQc$Ay~L?Qbb-3Ns-)FxQt{ZAEM)o9j!7*A#QYDIJeV(G-dcUNCe@<1kKj;&{Dn5eRNA-`>r&l|Qb0NLD4%Bh+_Ojl|y=T(T{v7~W?GB*tC?qwtX<d6l8jv9D$V6cR_Y;k*fa==b8L5Y?~MG5s}iDCth8dToM_vQCgLc%wkO$Op{LS@ivEA%~taBqMvkRlGQyFR9=OYm2}&NSv%tvVhOuIR7A4AKnld)80`9)fJ0<cG^;fZ!J2ie3-M1WdDy8daHn+X#13_&WtE8R-PuU%;`+Tp}YuK!60y7e1gV9YUp)M7FsydPXDZxkS?)$*lmNg^xQJCnm_-^|8sFXU%#&cW~rdj#^||VW$A<=0xd><;l#_DN<_c;1lrVE7t??ioaM96)XXsd|x@|i@&vcb0zFnYmy@pUD@5NY|SQ43&eWL)e6hzQlfn%9qBg&lK=yd-%F=EJKv(D$HyN<#e6;atsK>G!1@GgE=c5DYZFeuF#?V^0cZY8{f2L-L{O+Z_bgd2ftS?l=+Lso44$$eGHEIOsq20moX<QRVKLEZAZqsc*>luS$?ds;pfahKrmwq*CT!9Mx$L;*e5$#1j&&6SV-TVk9L%Z-l{l&b3-lsuBF9QQ3U#_!#@2D#hN1n&$?7gzSCV3NQRjpT+?ZJc#?WT_<O{U+O#&iD@)aB(Vwyob0fJOq+Yu9aKAed1>3&(9e+jV|Y}@3Tb2L@{#%P4Ja!Wf$C(uHT10f3nO2_XoxexU<=LV&9?RijTu~fowyJ`oD!(XYj*HJF(lP}9^{gK_vm^sfx4;Hx-F#BEefYP^Pz|H@_6bdU>4QnjrjE~!n(pSJ>s|?seX^yktR}rR!9Fwf#b9;Fj*8{~kaykXzKq%dZLWTlSDn8y)I~5LwsDLg(1tn^XwE_>1_DmyyTJ&U-M%NXEq3BC5TVa1~)6QML+3}*;dpJdhmNa3wJ>J-J!0|+AwT59Q29%NDQG4Wd9|4K}tU_Z(21uY7Ebc^=1XTcAMg-yn5?UL4LScgaDPuWWl=|jgwW8aHumwP?8F%dwwO&_X08a(Sk|8H=CXyw3H8Cwo-~YA0t4T1)t@G{*slfFEHwLSv`&?>rre|@3xj(`7&r-YUXq#_fC;uw~#TJb?CYFO5!Xr8+HudGAPr7M$_Epw%O9<hBE=YYenaqpgJ{_{lnJzM6*4tkEiQk4YJ$_#a?L~Npg3oE;b|n?QdWNkMtb042RDmskZ<S|KWkvgi%jJ;M*OcKyQAejm@?Wj3Ku0wVV)zDQSQJv+M}qUkr{Xx#JvaV8heIlEnVYYJQsA%@CX!mfjM!Ob-^Tj!E-q%U_2YLB#JI0mN?{GvcNT;D?0%;syN>4~l+F4oiVDTA7}{WEDKx8eI_PYGysq`1{$Jh~!<6DL^?W;8cUk1HccaTq6{aUw_<#X){d8>fephD>eJtko5^H<g#Km@)7~(z_Sl2!<3|XFw@8yySq8}SVdw_kin!D?+ilL{bc0cl~*Cw`~bYSzuHC>;V<5XSgdrNR7snK0ax}}?#%b_{8k+D$Y5-~7jhC|VPI~7SiZVNc-_%v1~F~<bpF))|eos4M~2lFoq3}TW+D<PmY&<CIGPDI`dnWuk*H%Ls4kSbxWj*xEGeE&Q%pyi5=bj5Srd9D%j6ZxD2VtmuQuo>Rt$28w$ze(F7uNTwG35azbCOD^O_Y78VmlibnSv4;weotSv@o@fKs%JKKT+N}-EoC65_C0ry|JBS1)PB$D2vZu$o!aMUbxn4uDS8{PS1(5HIfIK5i6{N+q2N62Bz8DWqp#F9kCeC<XQK_!8`L2a9sc)Om(L30hZ33hOff!U1(;tlED318NgLY^IufIl0$Mqq-kDujABJ<eltcnLczOg7nz{Zt0SJ3*oQ2OiG7Ot12dk~}HhKF0meZbPl!%A_B<%w7-Mevxnv7G6i`aTQ^-`ECVEB*t@Ra*3c(y-Jx4tO@92z#ud1)c5?-2s+E<p#|PVXK|0EvlTE*6`PAn^_E54^6&LA7ob3r8nP@CBr5M^k5m_`UVf<^j)W;!{hkcqFsDIPN|?p_?tOSoGRL5?971_2*@n9S+%Bp@NKBaBQPRVX3!p@a1@RGC+_o5CmsC1=NS+jh!I@$xT*#+ofKL=5X-5i~3IggCjjN=TR5zqhbQ>%w;Clo08LGKJiB(U}lP;LI#Zm-;E#NoG`(dn4rVFnHGr;GF;L|m8@@<G0wSf7b<EUzn$I56N-c3wBQfyOYB!NOv*bIVXY}(fD#ylSdS?$+WrR}D&ForfD^-nSRUonF&lx422YkRJeVynZ?9T3j9(lA1gqp>R=g#eCz3@sf%Rmdi6t7gJ4uoT7*W7W&j=oHvWV?vjs3_vTW<x1q&uH{6_|9<)IUbLln8R`(-df9xSMst2w7a`xIBZ2-1=tOING@~!9wn~dwn&DQpa}%&%1ID3U(6-3((ONw)fAIEcvxbp{hRB^ZxIXdA8?T?|pVA&p_10wzXAH7ND)i+=H&Y55OW&?f^m9CgAuy^47pzDuf_Okhxu&uK}S%`rnQjUEK_sO<}b_(x{T6-}kr$agg=ELfrOP-KFf=n7^5a$!BNTwv21271)WtYAtv~21ZQGI&{!q`TmxW$*6hCGsG^cK3@merBuvC(QyAhSxrv81F{U!6p4WzM*xJ4j>xsLd=vLt&t`_0j9@srbzKk`QFic@9@tN6Syi`V`iAjq%dYCL5^#e%=|(KkOiZ9VJv<0weChCga)Uvq)YK*TSNlR;y*!;)9oSaYTZgMX7nVwLp5UR|N9rtO$2ANQQ6n5T8fs0yMTu7OAMd)ih823D43gBJIy5N+@68IbnTIKwj*qk`3)ow;xf#QGD>8xcQex|`tkrKwiD4DPD`QY*Ptyc}64X|XBcscCy#3-^8V>Qs)rNi3j;O9GO;j;ZjUlS8GLw5&do8#x{^w2FE}l@;EC&Ru+uv8FhDGGMpebn22%9RBEktm%-WPCTQ#8F)9evgJ#)p#Fr+n#*io@}hW=g0-k-(nq31MI3SA8^J!D~N=<aiBgTsAMinH-C(oyy?@X3KbtUXl~lSI*6Z{FJWpZLN-XF1~uH*vX8ovYOr(9yuw5tRTQ4tKp<)?B&Ao)R!xm!j=knx{X!-Vu<D_;>>l;GXeqSZAEmhC@d}_CuTSU1ri__*zx6R7R#K{wTP7am;-sCBKIo3hc_48!}DHNu9@58;u7%-NI80B?6l%!tp`&=<i=W9x{X<z_EA{lxp`p5F{^;$p9bo=t4@IS9HA<FRBOr$e52Fx@{jdbnjp0nh6Q`oT1r%g6{mGyNZuv`#307V<Rfhu!{G2}NiDD0$Sb2YlEM7TMeBY+g`4MPR|tCuc)fSC$Ics%VI>jA`CE-SWH-Mwk1jLN16c9Dg>W~G8x5kQa!UU6>v_EF3KH9_t|odu4P<9a+iJbw%J3j;bKdtLL_KH2O2|8QqE*xFWR^vXD5jQXWDR%b=MQ7^g$?8GOFrUOiwLnAim)@zO1hM3K<XNZV@iN7k{}1rv}}Ja0EVJ_)M6MkZCtK=Ec~42pYs7&HB>1lJ5g}3L5mVVLOQ5EDLpYg<kv_j<GJ`%IbNp@>mLGY-=Gjku&DG2(f~*x-5>oYc{HdWQ~}SVu8A53tknju-Wh;Mfp}9`fJmU4cm^l6@;(H^gcBq#wMG>GQU4yv5!rxlcnF>WnF&~Urz0&F@(UE>%In}N-{s8ZqI}L7K_FXNuVW6rJW-s4=_Z9Qy-~6@b;auEKb*pa?ARBkWlvo#r}~w#<CYIs3ijUY3+o*1GnyuCH_-HAMyd+pOUnTFH%IqY!(&)WP%^Df`d}m~6|s4w7EckZ-=w}wL?tA(<9)|p;L?IfW0R8a*s4e~r>IZV+sQ@CuJ&=#q5vd^EV|&oFe3MfpJP5NEpg0R!+F7$rBqPGp;{6c6QzK_r(lh<7fV!Rss6S1)$-^_id<$U7GJY(`rPdWPxg~FTN!SxIPrvg{S|6Cr!|zOME!`(bIZA!8_iai4Y}*Ir1WF*$(z)0ZI9^Ut><`GPS51biyz8{FG))CBfKlnn^R~29*|K|!e*Y}8z3^hf=8gGXy{)r6ESTV`{o<8D9nmNxX-~+hXKT!JKcXsT0@dFb-Q42l~{!=odj$BO-a)r?Mu^`STa`9Z?Zs#Z%VgcYDS?<gO|q@GUa1k$j(qFjrBoZ5|{Q@=M2Y((a*^g=-zyM>4Svuvjgyz>M~!0XrOY$u5`ppPGjfk{0i?{ZT(IABA5@#ieyv*gwq?K(rJf*6*lE6j7{B>6P>bXQCfpX3;-6KV&0e)1)Jzhp-#^!8!7?-v3u>t%bx8zv~4;FKSwLKQ{7x|eqc3UAc_n=DJG`vlPP~dw>d|hE>v+(Wp1t_W7-M;54qZ1H)x?-W425KRHu^|%?gV$(x!phW-^|4z7D;hShRidsX`Uwizg3O+r}3y&E*x9c_ew8(e5f$7TUvMjRSwmv6W%%6QcStZAvBU>}J5&Mdj7gR!N+KLkdhl(g`pu{7)e_|FMz8?8wriVPS$#QkTwU`bnrSfj|^}qg94xd@+t9ssQ+pMf&1ol*=lfbSgm(6nrc~_dRVW?Kq*XRoO}X`Rfl|-x6ulQxoNHLtR~@S2CD#@g?_6Yy8Lxuz#VNfQrSOxSP2Xu$_TPxb%X6zzigf&>|WTpPWtid*;k$;gx;MI+qh~W7@TBq9E%?2Mf!=R6v5}4hE2rY1W6R!_G!eZm(1ZGEY`TEB_6#ch`q|Bg4*T0p@#^*y=`{OgP_6kN~*ziE|hJp8qaXs@I<~tOod$CND-Irej4poBy`T31J|;dqT|qs-(D<f1l<scu8cQlz2kLAM}70XslCQkoQ_k$WB`KlHn7OU?8i4kZ!JBnL;;FDQ9O$&em?%0^4V>d;x-#)T*Q-+ct!XR|Jf3D{_27k@NId)6W{Ey<dv?YYkX_YyN*=y2pNN)6j9KLx!pr%gcZ87Pt@7Tue1DiyK>cK5QaS<Q>&S6Q%8ajW>t|f$yXqNr;imph^ckjo~W1rS7$r8P7w%h<+RLazp;fK@x)w^IB}2R2O-;(m)%sugd#_?u6x4K@rIq_T$EWJY)icw#7E=!y9aEO>^DtCjR`2_DSF)9MeUurXtcA<Qh+$p!EnqrF-5IxX!5l2gw#NQk#zJO#!QJ3LlyIU|RA)?m_F5!E<Py-=!sx>ZdQ#(4FMGDQvU^@E`Ii6eM7~r48@5L_DC3BH>=LL7miLTsQsqJDrAQrLxhZX%0E%OME?$J-W8f8W<jCV1u<F{5xyu2{?6v;_Q=pLOZ>xmVz2g`}#ROCvHDSZ;Dl@v`}GICH<+nR)#!KdgmTVDF8ehBDAEvPkk#UDRv+{Ese6YvCGKL+#rEU8P=a<f|-F^aM<e@8kTI$ElkE)TR{|l5Z|ia4~0R4v#7s!6{~^szAeCqS9C^n-=xljPj-QGISpCpy1dc#D3ocz0jb<<NonQ1KrfSEAAvtNHyGf^%^f#33}y>xp2M&&Vmbvw-kl*{9XppVjF<}9P6>llZnU;4x^GYmM;BMg0A_Z?2{ZT+>SgZwbO6c%n3VS>hnDA8$u_6msE#YI&Av-CdYn-d!BhPLD<9nc&bbN8r_k<!JGvuv6%K&`v8*tVf)#oQUM41k3!wbykHyQZ|6v-RQYSXP={JUM9l`ked3#70>wG}qOw7bxcvU{k=hIufqloZ4zm*;Vi~!_L)mH=>fF{)<3JG3y#t9-t|Hx`sa_pUVch<DDnXtrUGxT${jn$wP#RgH7gq;$m4r^Ma*Q|=dy7^zHzH42EKzrC;-P~_F_usI}+tz6;8{0t*a5(D9tfE{{LINhlXT%hoQ&HZ;3scDu@mH|^8)~JZ=4Bw|<}{b6HoRQ|5x#p*p6J*m=L6o3BGsqQQ@X)gwR>x$tX;bU7fJ}F3uR-qXn!Va(L)qW1Ms+CF_V6Juz*fcb@an)$_L872im!5Z;!lpVl3C6t_V0h5q5sC^dT_DO?UJwg@md9wnnZ}ZGknEah`JaC>gF9M(BKXu~@Kqo_SGVe4JP)b|5E08KRRP02!PIoK~Zz=Z=Mkk6tS(UNf>5+tjkx+${z=gOjuJ689K}J4oz62Ig|Yvc|!nJ{DFWtL||T&xS{Q7n~lbIl$$<qyl>K%o4KuZ5EtIfU49?0nz2r$9Xe1u`VUrP3e4<0A$8>nKfVn8!=D?5TmS0EN#q_sbf|)nK&-i3sEljWPaJ9)<4^(lRZeXB55GB(f%|$w9DGYJz^~?6~f$60&OuB8Uk`?D1Xox6f;3|tmo;ZIY;o07Ig)#yVsUF(I4!M{tX4AMdsD80V^SqexA=)DuOl06Il73C%~m*6pyCY5Lyai57ndpG+`Y5ZJ-MvlzdocmmqUig-Pl9D9oQh%9qg!xRsU!t2ERY-&Ki7!#ozK@u7FuWS2TXtarTzU|>J!e^z6P_Vz{(MiYV5@Oyj03TrrgcZz5gn2VqFtskh;deNG=s5D-Bo<TE@m!IZ$cQ>QBTnkl@ZoXfpdtTunYPOU9)}1}~qe1P@b>gDICOF1zL)}I>kCI`%2bGOIZ_Z)#%OzN_2jcAlMU+RyL2VA$EjPZRi!Zfcm=`;Ol<(k)0l)f8?Ejn5#UfwVlK_5tb|E}FAwNnxmvJ`oWIxm!K`$Iye?<h*VPE0f++2_qx!U1ll$oz_GqJ+6k1=1^9Ixp3YL9MWn9uYI3o$te@%Lg%^C;q<ka0UJGzcGUFLL;J<SA<Ww5+X)5qr@p{-lw1%O>WvQxD#T8P5%7J8HX+DYSQ1;Gxj6BkV4)@ef`~V>w%Ji`Glf7J|yj_A+GAiUmP;-E#oZ%{#p%K5nq%hQYgAYy-!a0f}|Z4<w(kx<oBaPZJ5z6-WExH)=quHIfgBan8)6<h|DAKWKbdRw0-+upOxo8^9T6DgD_OX<P~oh$gfLr>bxULw>Yh(PWeLPM8IzosFZxu;2UA;sy9Z5YZ>9h(Ii(m3sJ{)GlN()_)>t-lF-<1qk_|sH}}Az#$iH2IL(eJ{rxytT9ifXEf{(H|_=qFAkX6dfK6)v`wZ<Hm)>YLR}Mc)zOZR1qRLX#7nI6=hkKbq@9BUg;}&`*GVhhNybTgHodwqSAATzXSVdD=`pBwg*3TKdafo3X+2<hH&?C2jC0PT%{66=YN=N{AtDp@w+n+qs01a5=L<Ryg|r4<p@NGdfHyXnsTOScf%-1|f|9YzS`NcUn%EaDNff$vN+=z-TITds-4+<aQf5}?=*UMVA<JrkhEg!!@Q}#BRSPMf4hmtG4pu`bPdWUs$YzBf9D9*m5SK6Kh+QAS6M_icLEU*ZpuF`@OdrjMU3`|@A@QON!d3>Q;^4Q)r6}w-6cieTo+RhoQ`uMxFNq>gPlcOGjG3FC1tOSwBC3c^kL&3Z4FBQ+dE8)n1oM!(Pj(GY_c6JhM}g>Be?`L5o{$v2*=Fqk2NHr}VzeL#2>kwL!hioUIHlbRmVbDngf3AlbK8%lvzeKq<c7%B@4RyGM@*Xvjcs`3c1I5AB8hpuZ3yXcO0!mGOkw=dp%|{{hiO$r=`c@T8|>#COMPN~>7S?|Jd8y(5#=vjgTr$$+P*_y%edI7MvOWnPa#hVDxv5$;Q@m@#&?)+aj5%5xOM$2oI_$ff|hsuEh`1FTa&{7C6}v&Cp|Wyk<Rth7&BkW4Kk->!Ybk}YujlhRwhzG)h?fClF~vqifqgdmW*0cO@~%U)*)t!>Iw%qnu!39F{~cH-_uSXx~S_xKv?+=uT6;{ELbcEYc!X0;4K!n)=@w>Ri`^s+SE{xpp<b9f`$}Dw~-;lV|KhO2s%HY?Gpm`SIV{a8zBIHP=oXK%=^0M0`2R`-!q+UE0srOBfJuu&YZ|xIX;BfCqNb=eWLcDzD?X@sNN`(s+b>2Wkov4w#MNDlMacmK70#_xWv|EJ4<9Toc*!Yi8Z}E_Gc{0VY;18$rqlR9hIqqN_Vdyl?t`w<(Xy|?<GM54OvrE&~xvz8^#WLH$XCx*YP#XerOs>yUF2^C^Zi`x5HaICaAi!Yjd))-?u5Plz7WAc$--EPujLfu0{R7fV%(_&S`{YU|e}If(H0gvho_Z<eze7^~}9|L^sFu0Qt`Fb#kP>>7@k@$Qw$%HhX1$vjEYf=PX6MbLLC}?IV?VDPZWXboM{hb`FHhv;6T8uQVRtb>}Zf;+4V_Ij2uO6|K-R4@E{y?0r5$d7`x(xx@L883LB51@dn@f<b8RfJ?$#y(TJ!3`Xl&lpHFF4w1k63dt$Taol^4c_CiR(c5ehUOm=uG4F>1L3W3lF3p13jhUZd1BaCM7Wd--Q$3lsg~egNeKXUd7=WykDX1Bb_~D)=!Z<q8wQZ=9Jdd!tCegJax}ZNP*Zm$4jrj1^bwGS3TU&+#`a7o7k`ChXuxM?jDC+m6%@C0F`%{Ob3&}66`ew+I6WWRxjJr&9lP*ZHSYZM7=pRl<;F$jE>ugoIUVv0S>CEsuCnVw|13`Ckslmb*J$SGDBp+Pi1O}+*e3#26l|48ZUGd&tWbwS)K!=vElEJBA9(Wf^#sB_(9HQIzaV-H$G;1rGJ>!OW1cJ(W_zkTRUJPbm$CoL*6=Pm9s%vaUN~ta_@ibDw9F0l}C8q-dmbA&&n(m|yl)DmaM$mcw0(M`hl)UY?WnB73?b-VKCfL-NCZHi&j>QHf8Xh9r550$|)m2j?{VD+W7|z~dDrvcK&L)0C2iUZ@%+lKvpb!!YvvBr1i0qAy9Mpie3r~kDEO!S9m1)~PyEo^aux&jZ!b-1RAEe-QQl30}jw1F1#q9BF>P^e71KOTRJ;Hc_eM(U=li`BgJu5;Onmy1%$?-{7klcCkmQ`?&_lO7_D@DOjMV4i1GPjeP;}8U_hUt1CDosrk-|yo##Vi`{SA}VMnUuT3V<!o`qG#cJA_CNdLMb1rd!p}#DsDfcU(bUUSs-<pMH*N~8GtCnEzoc<Gu+if1T0#5l1Z6rKJ*EA*vj9E0|h$iK{Hrcb0I+gCt*~(&j)+I!4AE$ab8PHOnJa$DSvT*#(`|0aS{0<m@$l>HV4p@EY(~)0Boen|MT8OR=W@H?ASGQ*82WJ0z%T&w(%t`f}6QyCM+xJY7)|`ZyB(KysjSnTRO<&NFpOe8p_pY+S05xU@L(nam3BLbFj_3ZTxnXP<w;`K1F&#T%0vLv4{_W$dCRnwoD01n@^6ewWSTH&_KjT91Q1Uqlc^YZxiYUQ-VaRi?W-Y3IiQft0V8QMYCE-QxjW*bR{LMhN>yJ(R%QbR~S0BR`<E#z;qo00ByEN6}><_<r)kB?6{XdD7T&Rfwh-aMCGt%Q&iFTO!!Yj0QJ&shm1BI(R$0R^;JR~Z=vn7zMnn5Et{x-(4NYs3-!J)Zm{Ke3Yc)}Asy1UxqB(HGXA*a@B$=?0G5(JCO~%%!%M5kXX-NNXoI}{UCsQn+G8HANR+C!vgO{(kx~@_tT6#K05<?M0Pg(<0V$R%seEn+Z!PzcyC8fG)yKL6UY)(sh%5i;K6=R6<M`kHE09K#9td6FnSth75doAt362QEogqOv1dE>6>fPR-#bUWelH8ema2l#aVaiMSjp5g**Gr`+Av^Z#1@wlfSMZZbCYJIj0oDkCn_a=~T*^M9&n{<Y8RdV$$hpxEogRY!%>3DoP*XaK4H3w<*(rB~r`4N$5fny*wkGzU1UA#&c<q+!xDj|QXz;qh!oBcbcbibFAK3k4@^AL`kjX*M<}siCw<3mBtmB<e3LQfrAW+aiL8(+66GwwFk_JKK2Si*;LcbidDjfR7B#X@(iK0Q$O@h(bP78HlH;0pWWE}<_&4FZe0#5G=JMT3BpD%>RH{hUAX3QCG;c}U-MIP>4&Q079v$1k^*Os-!K-c*Ul=;Ru$J;$*@~AjYf2bKe&)`WQ%t27CPO>SqZd0b>w~L_3dXVV~<Jj#gV<g49ZF67P(s?nG|L%Y=Dz1rDQ;1;Nde_9U+tYv2pSocSG%=pY3=)P(LRIO8N%4YY3--x6Bs0V{1&QV(zW)6BbP&|B)18kIC$ncr`2Q}v#vt?0g+hM{Oi43Z^SpSHGnGwIMe43O@9F-sKr9f}ICDL|Z*s(fS!L)(D-*RRF!Kb!vuY#X(0$U-*1WwYd_gzbc9D(1Qz-GEKp2@`d4EbkQ?xdE(Jf5ZckT#>^tzfHu`FMg-5xD!f|(5a;LBvWuc6OD==eEUC}^IQezCR54BEmk)%<TjDl}1pAle4$AYRbTtNuL2{PW0vsE@*1eF;Z679A)$1I%bEp}&*i%~__2cD46#+*Xp^JD;6i<fb7pc0m2W0VEIx=j^|(Q=2Xez*22Qj-JR8w%ugerp>7=(B~ex0r!-?`|dU8>s<vRQ#vH6Y;7S3`^!~J%wGB&v0Rv90b&%e^-`EMn%0!w*Jei017WWU+S^Z_8uX!184HbmPrCdWmrY7H_c1<3A`_$r{=E&*d{2{MmNfHDn~<=z?0KS)Z1Ll)OmO3uZTE3s3Q9HRULq{!cFc~bgqQ5B1~kd7UDCxMG$gO)S6#D)3l!DBp6>ZflTlty>#BoTRL{oEQOYocH;9}mdr<{@S%7E4i-^j_Y-N+eQXZ`C3jxqrtZ|{6%sJrpN)rcha0?(j6%gDU-VKwSxVd_Bb|`6^Lcx2%M4P9ERxL4$eIFQ03i{xcejDMuZzbQGk{CtpE@=1(oBDt8hY7jG9?touvLp%vzr2=^AQUsxc2+!<DW>zm@DWEXUX>lCt8zn_$kz^fTqaAp*j9{%<k5uvQJ&_gOGy(e2vrU?>&C$pu)!UO!ZWYPKzi65Ng#3mkcUdIqC`$q(&zQ<5N&w++I3=?iJTAgK7u|o1_~wC(!uuv=>Nd?Yvnn1M<?TNtqI%^t5B^&AxwAx8d?fMx#SO_oNPX2wtuOHqgtNZ_^p?NukmKLm+E-8aasIzSAj;R`>(=Zy>Dc~))$xR?FP<TC=vVi#M3G3i+(KsG#UtBK)`LIG)sGEFG^xS{}R}SV72EYx##vU98oiCfYCM;d)$N<NNQ-5ZQvOtFaQ@jnf={Pf=I%-?+R@C1Yhwt=9FxCAu+tYO$|ouzm5+}n#;>&{Iq)^O;YJ-2o#ucFeB{CWm&7qQoqG=j3>2B6toT)nZ)U}g=Tw!1JSQ_yqMI`yk<(Qv(e26!X2Mv*ffo5=<-KVN<Zd9AzV@0mL!4ny2*}wGixAQg@MC_Wg&Vik^0$VNXe<cz+TK*ITDsBxoOprC3Q}+YaMiJVl$XTadwDYtLaDqEM{gaVL#lzTuC}j2dN-$zDbhU`i=B|0k!NcnlY@gLx6hxJ61Mso&w^BlKFbA3Qv(O_+GQDQad_IXyY853YG+mPo1gOb}V=}9m8&_$h6%*w!g*RyF@b1Lu*MoedJvO=;s9#WElQNX){;*Vz4Wgj@hDCpH+fz!_Tz}6b+D5G(Q}|Jv^@488Sz=1%sQy1WW@Xdq~9wxNt*y`GK927xOM)b3w%4kqXUVaRm5k7>kGp6sYCr9Eo;4nkWv6)SP~k@8ElT=X|G^cSp3O<FTowd#4^)N4^5ho|@mnK-94oViL2`cD<sl^@i9?U`B?Z`+!5+>m#USmWYKc(%bWy-W8|I>V`d1Q*Y~*Whm7BZA3a%abYH}n1xcbe?&QCvbwr9vPtc8TsD*Ww)yXouic}l{b&Y9Y0bjZsZr>fh*2{u{{Payz$KoPg94>X3za!-0jfh555?DCCG9C}NS>}OwJEFl1Y#*k$Ndm?$qANTxH<IOIeayH^M2;vrgP7yr1P{;&$?_*vCDaax6da&S>XT}ZGt|AI25Un$JEn0-TT1Jk50*Id){>r1WuO?>kj;Cf#Ue<0(HlSU{5V%`GKywE~YQgDp)enE#{Ub_aDLc3w1{H&|rH=qSJ)04{_^DyYv{gVV<FsQFTc^jI3)bH`K}~a3xsj*<XJIOfAojq*{5jE?8Scd!gbbRD$cZba`n3$V9c~R!Xfi1y$>FZ>l>w?{u*b$?BtZiFbj$3Yl#xeXQFP1$FKsDoq`y%a;!RrS&4Kg+#>m$Pfj$pRbU4D>>n-yZ@Ma|6rpFJb)E7#k<NVsWm641uO9DdkoA(JVx2~<M9(l*eXN~HHx*lTK0Ws^rhSVzUMEVHy%l}d=dS~L#aB-?6jXD`0Xa$7oC|sH~Mqa^#r>06u>H+4Fd1S@CT^z5#cck&p%0}6=RX$;)gO;yed;5PpP7x0n0BWHw|SF?RFwU(XX^7sGjnn3_`YEWkTADLjN;{Y{VffUZS^bBt{!pOD%tl*b=l&7md%Hnf?Pp8-rF@JJ*dg%q!h3Z}lGb1D059bY3kR22qd{H-0z~89QOgUG@7&{n?5_4@u<K6WL&8-0i2q=@=dqP+5hYs9MI$I{>2g$$HsDg`YT`LRzQFh`yPwV61mS$CRM~B39!A0AkSE4r3M)Y&^T<;y21EcD>STYFZ?vkoC25&j*JH+p?fTV?aj#+%$|oR2kapD3H;ea4n+1^EYakG+Jh}y!z=!o4=$@>VK13Vth1dgMfb6+EP>?B}(#xq^8q_FR^4XQgVMO-8p@UAS^9wNmi7?a((p@jPw<!CncsEymFT~82r|NO-`KzoBuwetzX{pwblS$@$1$B1}Uwv@ldRDY{<S_%Ih!?*3E``_g6z1b*-+{!t=Lxv@Z|h^Q3Oio4|VnUhg1-oYlDV2NnzP8JYOZWRY;F%^8Q3V^j3Q&&q@~)52ebn+<5<$VXT*c&}6f=~Drl4TZrEI>d@glXO*d%xl^B(bX)<uKAM4baha|IoWT@po$O{Xtc2I@nwY-NU*vG>lK>czP%M-UC3*USVU89ep@d_2K5aDVi?_r!Lm3VzB~CSe*nwUT-=q$7?joQ?^lcCB>h0b19rME78@~c{Fr$T^r4#fw0b@^)x7GMZ76*vu^9Q9RT0tEg-S=3LTBJ`wYH^Hqd;b=tW2?sc+M<0Sw1A}26gj!cAB%Dh2fk*+Mhb-<q=bVy=+V?Ju^G4)+Cd@b7r60^W%r)H5iv=8LK?N94T>#6f(wT-qhCOyT?0ywC^1a1pj&PzG7!eBz)^wIn(vb!n!_po9g**EKfRGFn$(Cv!5fJJj)dAYj0zsI!N|R7K>1X%5TPc8wxcP;>nRB!`IGAk23fhPK;e+xPO)-xwfj+?GgE=LL5}RI_>_zK&3T=3G)hhF%1FJx@P>U1BOmqfb53Hqz(+l&w|7csu1O;6Ckjp2MuQ*hcnLHvk@8sSK6=-USmT-sz4=#%GwgGbOw@3q2di{`2aKW*WPQX$cYPJ9V+M1O&HlRzQ2pv-{eImYE$KLc!Jt9lAY=N1uw6f9~zqT=Le^U<pbEaTRC8O-$STdM=MEesoNLglMF9}fh~C@SiQy_8jn-1fWH!)j$!J}VgAJ97I1AKQ8MGYtm!*F_7~J~W1268OQUMUlZT%}xQ-Ag<V*&Slbg1l8-r7V5=RFtrcx5}Bpz8Aa9tugaL;{Izp=(AxfWY7@P~=Ue?U$87TW@q`XP_?CO2Y&S!^080N!uGE0qC8AEH^JI-ffzo6|Kxh#k-fY!S|xSV2`aKUrVCTF?Xv!4D4BJZ9w)nbzW}*oFk$MBdO}Q}EQ^XK_f6H##r7+|gt#ilE8kK_#VF3N-mc-QJtD!rSppLKlB^lGNziI-z)H5eEh!%N*%2dj=LHLaLJR?m}U1b!%R^lmL#B^4ab?s*b?zF-FKwKfh;#VlwAP|MxKJc9NF>kMr)ou7H@7vD?^0JIEf0yBL3XMrezPAlmig*TFU&ZZ#5|eK@rmMuW~$DrCJn<i7u=?hbRG!}rL__A9>%sX&p^!(|*`ik7$oPj|+g*4{Lkf)WqZamPMIV?bl!giYeYcR;j+i`;gzf7i8Vn4{gx0d78%d9?P$`1wKHHfqm$<I7UQ5GGXbqEpx5xyMSulRaW4Sw?9eI$P@+tIi9Ps4jrc35_-s#BFMY$#sfvef}|-55Go*dLsggBkOlI^I3m-f&;j2c?9v*$9xN6#A;Rt8<PK0gk^7#!Fn~|9C<h@GW8{IXkeS8zuKx~H+J8iE2#bf*lZhMMGw$xs=u&Sc~UW>H9XtDnbtS$pMQT(H6HH)KO<<Y8cnw4NZQ0ftDW5QRJvba9;MlB{IqrYagjgc3rO>cTrr;lYb#Qm-Yw5Tp$-4p?m}fKXL#~wfJ@*Ftjc3ZZF4F(hNr|TbV6eO(q=p9xueH1V{i3nb#b^cwEzG%w<D#o9@E36Fuo(=2I*udY+zU7Qi{L-VDRfXB&9n<&6+;(;^diNIRSJ}t@pfZ($bDNnXi2TFbG)$a;wA)v720(OpHrl@*2v59&+_-rgSYkCd-VpviMPZj18&h=r?u&A>`X*VBp0Ib&5<=EIb6V_%v$(7V_<MuTAm>g|m|D`!xD+q)B+m|3+EzsCjQN$3DGmnRiNI`k&LY=O+pa_m;VG6f{)m#Q(LR%eju&rlzH9sIp&G8uln?ZKw86WvC~ZA8H~|e}_zC6SPD-aS`ph!q7g|4R)$oa|8z+7NnTeBteGg5;Add%L8|nB69^H^5e!=f(Psdig6-7yH0b6?R8vbk=e-@>q^=<9OvglAl%_qD>V$Ut#BRvoI?CfKK_G)kEQ?#w}~snx`3|em7a&qO|{|Dh&<xH=9KP1bBzHH%==zL@99Ptw{(Ig9<t*7gS$gK4B-Mmp@3e;KmeKXfA_@F648XxpbL(>PR1|7xjS)N1l96ucerAs=W<D@=TcyuH)1IMsgDbRDO7|YQGO%o8c^||n_wx})E}{-G(IVZK!L9&vz8OG{yw!E0}bTE0;4|*_@HT$gp8TrS5ENfqidv7+lhhqxvE|LFc%lf6VaC3*A(@KBUVbrtqi8aN?Mp95a1ON7OtU&%bZ0Y)QDO4#0wz#3y8=IeI84y<o8$?IQ#@a04JuE*U=rK@483*<*51)pqT|THottcvGnhY<H?g!KMJggdl-h7rb@9ar{eFeBl(Tsw|*4P1tC)r;qAANQe15K*kRs7&5F)+hQfP)OBnMjW#|C!s(?44!@3??Uo0Pjp`)%dBt$QV9wwTvs3qauBfqfg)PwOhExIVEU%oI09qLsfOo6^oB<+g;CMs(ta81$y{Qu)B;zOa)wE2W|I9~)tym-LuB&C!xk%O$n`Kh|12mxgPTmV=Anuk?sy*8Vkwa<>NJrUC(GRiz%P=D-T*^bi^{kz(%Y_b4Rj>bg>#NYrZ3c*8>h&&uRI+TEg0HfIm;4nC%UEZ;7hI(h)@vWYj>Glav!KdOo_3&N6<DRD|YPU-VCKIJXAq(berKQ6ZaXW9l%OxHjZM9pMq!1<AT(OB@%$(o8Y&zYl(Vi^x)Y%y_{-@3kk?wfrj7s$Ctgfm*I}Z*^K_US@gd{hmGkv+6Hr?GRTH2OPh@`w&mI!6~8!tpfGpsT^doAs$Q!7KrRK(^lrNTO98ma1`%Jpx$diJfY)TZ}DA{#7Aa!HxLFJX|8L@eD}n?zI_q1UDKKGUsfZOztF5z&nFm>TZ!=}9xPY-(~seF{OvM8pC@vIGb?;PJv#P%sQYJ?czO1I0u7YT{`crAYvIFaZY!a=>tau+(|+-4H?uAwzenTbuWzsiFkYY!i`8jf#bL+F!1yYx_dqSJkrfQB;xi>(J^y&0ke*-BfkUVmSqdRjA|ZE|Zih!vQm)5D*d|%%fqkEDdrLifQ!$gYa>J=_DRRMOX+y8HPg)F@zC96j5YEL`bYS2M7og|3NHgtIP2iD3*|jyk;hbr!s+W7)T8irVpZy5fU`Q&1ncJ*&MgG?ylj+7?fBA{Vh}M^|@6CMci~7HFkKwO*BelAwp4st_hcM(9znXB^n49LP(XUNx<y~AIbJj6E-Kyp$OcztD*bWO#f4o1pw2W(-{ERYB@;;fJ9*kBoL3TN>_-0Bq1fSF_;sdz@@Np+IBsE3t_J<{{phsp6cJfS&@rByt7sW9!bz!s-9h*(76X39!^~akr|yV6#OA^TAa?|T-5+I@Jf_fIk_8L#75j{522)GLvv3?N9x(>q&MP52qiBaqRpWeVvqvbpIUhfA^i;MktX(>R_^qg_A9aGCC{(Pi&D~3#Qgh8l&})U4?)Sa>b9gh-+9V51v8KGiZ&RrvYQ_UM$T5TE#cD+Vb1`=wpcaTj-brp`cgIc(pfw-NH?OTif`ZehGE@foa0<II`ZQzu|;0k?lEaio^@Fq*SJrH)4PJI?8RfE6%2aUbM=C)*r8p(U@Pb*t0v5=tz^DIBK?8{W<OK#I=}Hi;Q>D1L1F#^zfHcgwANfVF(yFG74lb7$GzC1pz$jr7Q+N{#tZ{)yTOClOfpwH2A~gdw)lo^`dMxoYO@qC1LAVLs=$9}iS1hm*|l!>51*@=(v!5zE?x;X8xsm&JpdmhnaI_DTPiY;kd^y8ky3aC3(wsp*A_%7^q8hm;iS=I;dn&KGjGfK0;4><!`msI8jL)j4l^?dMvCnHT1}&gr$h=3xT3;-$uv=!%H8_L2uD31mQp!}?ILS8dN$(2v<0z|tO#llUq2c#=ki1wyG-|77U1L%c}G$hp%YNP3kngdAbA3ux5{)Ot};n9L8e6nf|L$$bO-bmo!9ls!GElR!zUeL^^fdPVG1U7i)I!@#<2$LelR_siJM<Tq7o9sJG;GTkrVtPE{El4d6`O8!4P{Idw3G&1ALRzq-cpnr?{C?30Nw@QM`)|mV7z=O{ftXy=O(@k3Tuiyfw$;@W}^^gPvbB>rG>69mm<XS78WS$*m#P!Iq07vUC=_L`DNTD2<f$9l7dQ@Y~4YZNIt(8UupPN#)TfKfX0@r+6o>r5pd2eWw!#Z*L)-w9Qv}9J_6VC+R)QQuEv9<l>rEm;_QNQ`9x7s6c~Nm<?d!lh131G`_4`#<wXrlrlrV@-Muwl+ujdo~+hXKlb}~#@&o>n5;ZeQR5$GR?l1lHC;`QW=-;WMH$HO8Qc2`AO$j$<KR;w{oCc(;5YztOD>JS1oB!p5#J0Rb}uP|Dgbw^hk0b=AQ!B0vx&#0kPW*!<hc3)bzJE>ae@ti7<RH7Tfte(N8){Esn(%RFR%s5LM$ECnQ<kobyjcOrT#~A0=>o*stGij0`M*rQ1|K4<P=Ad8{fb)qC=)QahWH?4Zx>>#I@f9wG2{?PqO030jk81xh#BbcGYVwQ!+2$@Qz3S78~75)h6D7+v$6Hr^e$ZFO1)H>{AgHVJyR@QT1*!2rythcU<DC$c#=af5P$?FZ__njINBNXo1`Jo<wS(ylF?KkZWd~%flPxnai9bsYD1*pnHxIm@mkVqSXx2LY$CK(1gnn(imTp)AUIKP(9^Xn1krt68QN)6{_%28ExDY3h2W8*jG~7m0YBmxH8yOR^$j0S<I|*0$HjDdI^fTmH74;=fLp8dhfJXkiL?tRgF3KkzdQNx^g?V_XMbxgBBNTJo1#|0XJ0UK-!_-Wd2pXoaw1I^{zQ`X+G8<=FUsnfH%&I;6MBD4?MB8sz->BhuhcG58V0XMB6hLC!H)kMm!o!*@$xg#lkhgZ)1;MM1mOKTP(f8225|HP1%QO?TKj@0AS9y1Ub^Lv7Y+I=E&_U9>{D(rut3UQhCU4&$l0GRRTPPy)2<^9WR*p6CuNdlCaSuYYZKBE1mI)og=#}lTv34VdLRl&4DZ7dT>Abt%&vT{|}hEhJ~Z(v_hSl%Bij^8uU09C|_7t5INmC7LdoJIP(N%5rXb*z01Ss`M65i8K<V!F6Hl#qgZZSMcs3YssOUd^|u>hXNf4R$-ovlV3k<okd?)>0>zySRH`hYPH}0>p_Y{}fZ)Gmxx{L<RaL>sYI<fDOWTJh(DABo!CIZqM4SohIzC^H#qqvN;B)N-1h?L>uD9DI&^Bc5-jXg||EI;xhbikdRJd0V3jcO&GOmA?=dVIHx{!3QHx{z-VwYV0xcNVy+0=?zbfKlSQ`HlB&8f!{w)p8!{5w>@0?)`q(pLCiWe}QI&TE;k2UMJ9A>F58;Z5UjQltLuth5H1ttcH$e^HPLKP@#sWbbKFCg+N$Hcg08l#RYy)Z`|W{2-cllr}eK;BoMm_G(Jmd+{rCB|ZQ%I$n&3g6T*fxlTf63W!Y$>YBHbbR!A`eV$>*W2;o!#UBGYcI__U>wHb<zw$3z_zSt-Asc+joSEP2xw0NDJ;#I%id#d7C0-Euj=&JD=Lr|37j^|N)tQsBP>@mfv{AA3(N4!z4*Je=kW#}qXGaO64xG@*yF4@qA)}$%r8N~?GS^)2Z$?kx3}LN_yG*?s_%E=<`{2DZvoYw8F3KSAACa1o6R^?cvLv0W74z;t`dnf4#8-Su+!N%C1F036+wl;GjRw1U#`$#prAIWxp|s<L#wFJ#4MA=)R=Am1fzqLk7E3S2$(lq+E$29|8nRbYcvFM+aZK`{bDEF@uz}_nfZa1XPpr<Gs$GT?w~vlhBvI|`+H}8?m2+FpK;hBr6`c3z#Fx~-d288lAPmQ2oR+?_&saGU@EIt!N*ea)Zsp7UgeV?1mnL>4vkqY-{UDeGIDDQK6Y4^tL7t%{>-LA94Vs@AkA6`sY=djVb_chmqXDLYr-|nwH9Yn**oIO3K0wKaXaidMuc1X<kV6JI#@<P+t6Lypzu{kS&ha{bHme!(Q&?C$J;k}ugt!TVRoL`tLR(3#&Uj}Dpw^q=B7`?7t2rJ#m@G4n)I{w-&WQl|{Njw6CqbTAlO-%<2<I3f<ah8wmtBWcxIDM@EThDAAP(JGy9_DF<@0({G`Tb3t#>V=H#8I0NnxMWjJDbIS&ca7L2kyfSW##g**OfMl<|rtZsbwT4=7_EqTE#(=2X4+pP>L=`H6AluKz3vE2UI<COpvxTK;V#)*AD0e%fGU2Adyf;ny7E4+-upQAYwA8;ka+M}x-BQ_asi5rXFs5C9x}*R{x#ICEx7BcT2{YA&C2BukQaTJx3k{-bDia0FpT`%5zI3^?}Bf&QFzp0hrbG8@}ocZD77MA~nblOywj!qoNV?p6nOR&*fg!$V;#B&(;1*&BPDEIJQE2**x>Et!K&h)<&3-58AG6C@SWs69UXr#LTvo>yXy0Sj;(fb2JnGU{WsE4?}x3>&?XaQX{fdAbLhs;-pjXLd8`;sVSIc-~k>PWWs8#!>Ai;iQ8M2Exlx)hV0XKS2imrflA3(b6J>J6d~UdF;|a)h3FS@14Zb0c*YBJBBTR*&xaADre`b^NL-w`stLn*0o)hXH5iSZ5pN+(-;K*7q-iH^?r{&6p1Z49ta3{)vXsrI4*YX3qrM19r~-3M2j9Gk7C0`1m9vJFpDR$)!lL!g0(N5w;znRweG>AhP_TjbJ-${Rgt*HV&3$S8#8{*zk-ZPY1|A?ASe_I6Z~l}X-N`wZIJQ|04QYp4{xdH@t{YTHRQFc-17$f&Z5fjlY*gYb-qVJiRdIO#>@LE(mT?a7nYSY3TM&wo=@y;(rC^p2sdou_AIIXrsCnOiS@<hUb%tr#e#b7&II?R;I5vXNYTQ-4>Q;#<j^$??NXp}(LHK;x1M+`BHh1|sP=w9@D_ytt&(94gMvHYkK_VF&_SkRQ=LIb3klIS|0c^?QgCSwRQIhHec`3NQz%}jefH>pkan+;)2WMgS|IS%#vzC}xPx^pIOnFDG*&MoM(u@13Qj|6d}C6xw3$dzn>9diQjL7!rB!g{E3w@Hpz?&Cb3@w?i(0wLUka01>IGj?irbL>Srt!g&tYf^>daYCvMr0JptJf9`Q1P7G-BdYJvX46jOIP!upz+7+UZcAzXSukfbKwE>dq6O+rSUtK$MukUBw>+^bVHxZ@IviHeGC*8$~g>D(rVAnodPKJ&$VnR!)6w;uxfzPYpO2{1A!435OGGMe{^b3V7*S?AnOXW}i9b>F?!J*J1(Z|B6N?-dj+R97zEaAb2v;-n3B=t=Ey$H)<rttq!+*26|znt1r5PVb{bjCJ40#_Z(lnkWs31U$SpNSr3EWU_;C0;f*DI?i<hBR>Ty~{ex;6k4+89x%;MhZ@_^5NT07EZf6WnHUvW;-T^4XQ0W&Y2Jy2R;ib1+SzsXW!NzzN>RU6m0HxOV4b_n)mD5FYwqIh(G9pY&HHZ`A{{p4DSpmTj|9;D9(a*&w$60)eOK4?tMRi+PVjb6jYeY#b2<}yP8TpH}a}Q#0oGhHX#sBAwYReMOog=W1;$hd;6qU7a4l-Xb5A~>3jVQy6W}8~(V{b;bV<yuJYTg1Wy>v66)!LFFbJPQ7nN`t-7Rnbh-?PS&T{{)ahu-0g!Qd^s)W7#0ceLejAQ8x@EfgWQFqLcWNzq17G8tcdSALg>u$EHi$Y2XN<jeBQ;!7o4z@)z5-hNPPehS}riK1N)aM%j-$z#L5uOvsguSg=_CI(esarap%_<M}lFLVI9RwUZ-?o?Dv9hu+Fnx=u>fvcpg7Uq2|nK!}2*bK_6fKEt``F(nFUy~c<OJt~^55ZdU^4>jyP6jQ0^pht6y8;B<D>MM6o9^^&B@KS>$pOB|^|EIjEJ^x(Tr4(3?;FQdQXV$4uM31<;S%~BYqusa0u`*TdpKZmF!^H>Vps9#XLu0;1VCIY>=uj=N(>*v^e(=9L@bi)17wZ&7VDz9pcHBi>?-O=ocYKN7O9eG<lK0H1wqJ?Twk>9`DMkop68ivn{8<PeomOrQ8M(cy#ld4eYT`YqMLk7Z-mRGa~^ui2UV6;n3h0vD?D*fhz_*9qIcSlzn?%hde%P(wXB}p_Uxa$We%~<Z3$Nvsq*KbowM+3+P&I_Qk4-e7iM@ddfp7jh<C}ggLF{!BXnH}c7<)qIBqmm)MNn4@ZpYMe5$n@c>ytl65T84b`{LlTcwld^fKc&H3t*4ng9R*",548361),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16701},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",12857},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27709},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89242},{"Mix",24138},{"Display",29357},{"Force",30386},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local serverOK,serverErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame)
serverOK,serverErr=xpcall(function()

local Players=game:GetService("Players")
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local net=store:WaitForChild("Drivers")
local R=require(store:WaitForChild("Region"))
local Boutique=require(store:WaitForChild("Boutique"))
local exhibit=workspace:FindFirstChild("Exhibit")
if exhibit then exhibit:Destroy()end
workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-6.4*60)
local last={}
local carAt,carStamp,carBearing,damageAt={},{},{},{}
local db,changed,pending
changed,pending={},{}
pcall(function()db=game:GetService("DataStoreService"):GetDataStore("NYDVideo_1")end)
local function validPrefs(n)
return type(n)=="number"and n%1==0 and n>=0 and n<500000 and string.match(string.format("%06d",n),"^[0-4][01][0-2][1-3][1-5][1-5]$")~=nil
end
local function flush(p)
local n=changed[p]
if db and n then
local ok=pcall(function()db:SetAsync(tostring(p.UserId),n)end)
if ok and changed[p]==n then changed[p]=nil end
end
end
local function park(character)
local root=character:WaitForChild("HumanoidRootPart",15)
if not root then return end
root.Anchored=true
root.CFrame=CFrame.new(0,-121,0)
local human=character:FindFirstChildOfClass("Humanoid")
if human then human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
end
local function join(player)
if db then task.spawn(function()
local ok,n=pcall(function()return db:GetAsync(tostring(player.UserId))end)
if ok and validPrefs(n)and not changed[player]and player.Parent then player:SetAttribute("NYD_Video",n)end
end)end
player.CharacterAdded:Connect(park)
if player.Character then task.spawn(park,player.Character)end
end
task.spawn(function()require(store:WaitForChild("Midtown")).loadCityKit()end)
local VXR_ASSET_ID=71720379915026 
local CAR_ASSETS={ 
{"civic_v3",82862205562321},{"e46_v3",112321609286530},{"challenger_v3",116080640027209},{"porsche911_v3",85252807530005},
{"gclass_v3",91623044413628},{"wraith_v3",133667030597481},
{"taxi_t3",106885601951009,76538950066650},{"corolla_t3",110781600757080},{"gourami_t3",108773174079810},{"gclass_t3",71737591111715},
{"sprinter_t3",89368736876977},{"eurovan_t3",74704063704278},{"police_t3",102330280007088,124277218124135},
{"r63_sirocco_v3",85508825399474},{"r63_velaro_v3",94910244188112}, 
{"coupe_v3",116432893882800},{"iron_v3",116642714159329},{"lt80_t3",122388115410516},{"sw80_t3",76960100584512},
{"urban_t3",100658772454668},{"lb85_t3",108991830147542},{"cq89_t3",75301856154489},
{"asti_v3",131159107768452},
{"canyon_v3",108605313459166},
{"phoenix_v3",113487691575890},
{"rod_v3",117950255861779},
{"saba_v3",120765398698151},
{"tozzo_v3",92949623586598},
{"zhiga_v3",85743566591654},
{"carter_t3",116643469162594},
{"chapman_t3",70504027396228},
{"illinois_t3",101484760155374},
{"kiri_t3",102941475789177},
{"lct_t3",117777501079158},
{"murphy_t3",71843190566749},
{"negot_t3",123425639811103},
{"police97_t3",121996684561384},
{"taxi90_t3",80135179598850},
{"travel_t3",138879300286997},
{"trinity_t3",115256508783002},
{"ace_t3",137199708812648},
{"alamo_t3",105975530190104},
{"ambul_t3",106487982449059},
{"kirir_v3",121849561342820},
{"sialia_t3",126072590388824},
{"vantor_v3",117793267087778},
{"kaveria_v3",77624891592646},
{"regent_v3",83704358779874},
{"maywald_v3",86630857656368},{"hai_v3",108089482077953},{"sonder_v3",99176009620482},{"kaban_v3",116432433960074},{"suprema_v3",77628996995264}, 
{"spectra_v3",132545998687340},
{"aervelto_v3",71115197709801},
{"serafina_v3",133954658790542},
{"valor_v3",95349300600807},
{"torvane_v3",81590591234816},
{"taxi_lod",100653356966329},{"gourami_lod",118850934722749},
{"puck_v3",84645062368667},{"puck_t3",70998231222529},
{"kasten_v3",100771786350352},{"kasten_t3",118507241477369},
{"stamm_v3",126099077597107},{"stamm_t3",132530776949418},
{"lord_v3",75949447459073},{"lord_t3",134333636298854},
{"treff_v3",134132042869070},{"treff_t3",133793338969762},
{"funfer_v3",113503418837218},{"funfer_t3",72727572776793},
{"sek_v3",112311425013659},{"sek_t3",72488774990353},
{"evo30_v3",118981452664983},{"evo30_t3",128916967974115},
{"bastion_v3",104429350578300},{"bastion_t3",100206898831469},{"btr_v3",94746701368135},{"btr_t3",112963829106408},
{"bolide_v3",84413552283449},{"bolide_t3",118621280822007},
{"ramp_v3",75685831042695},{"ramp_t3",128941276401834},
{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local CABIN_ASSETS={
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
{"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
{"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
{"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
{"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
{"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
{"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
{"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_bastion",100310749874872},{"cab_puck",94946794031702},{"cab_kasten",112042969162574},{"cab_stamm",112736892149945},{"cab_lord",96901247509524},{"cab_treff",117954197443720},{"cab_funfer",123170913039840},{"cab_sek",90330539896830},{"cab_evo30",133353168102389},
{"cab_bolide",87163132401822},
{"cab_zhiga",125367391851866},
}
for i,a in ipairs(require(store:WaitForChild("Rooms")).ASSETS)do table.insert(CABIN_ASSETS,i,a)end 
if VXR_ASSET_ID>0 then
for i,a in ipairs(CAR_ASSETS)do if a[1]=="r63_velaro_v3"then
table.insert(CAR_ASSETS,i+1,{"r64_vxr_v3",VXR_ASSET_ID})break
end end
end
local SIROCCO_ENGINE_ID=107009182757896 
if SIROCCO_ENGINE_ID>0 then
for i,a in ipairs(CAR_ASSETS)do if a[1]=="r63_sirocco_v3"then
table.insert(CAR_ASSETS,i,{"r65_sirocco_engine_v1",SIROCCO_ENGINE_ID})break
end end
end
local Force=require(store:WaitForChild("Force"))
for _,a in ipairs(Force.assets)do CAR_ASSETS[#CAR_ASSETS+1]=a end
CAR_ASSETS[#CAR_ASSETS+1]={"r69_jet",136758512464517}
for _,a in ipairs(require(store:WaitForChild("Copter")).assets)do CAR_ASSETS[#CAR_ASSETS+1]=a end
for _,a in ipairs(require(store:WaitForChild("Guns")).ASSETS)do CAR_ASSETS[#CAR_ASSETS+1]=a end
local fashionN=0
for _,a in ipairs(Boutique.ASSETS)do if a[2]>0 then fashionN+=1 table.insert(CAR_ASSETS,1+fashionN,a)end end
local shelf=Instance.new("Folder")
shelf.Name="NYDAssets"
shelf:SetAttribute("FashionReady",fashionN==0)
shelf.Parent=game:GetService("ReplicatedStorage")
task.spawn(function()
local insert=game:GetService("InsertService")
local fetched,nextUp={},0
for _=1,6 do task.spawn(function()
while nextUp<#CAR_ASSETS do
nextUp+=1 local k=nextUp
local ok,res
for try=1,3 do
ok,res=pcall(function()return insert:LoadAsset(CAR_ASSETS[k][2])end)
if ok then break end
task.wait(try*1.5)
end
local fallback=CAR_ASSETS[k][3]
if not ok and type(fallback)=="number"and(CAR_ASSETS[k][1]=="taxi_t3"or CAR_ASSETS[k][1]=="police_t3")then
ok,res=pcall(function()return insert:LoadAsset(fallback)end)
if ok then CAR_ASSETS[k][2]=fallback end
end
fetched[k]={ok,res}
end
end)end
for k,entry in ipairs(CAR_ASSETS)do
local name,id=entry[1],entry[2]
while not fetched[k]do task.wait()end
id=entry[2]
local ok,res=fetched[k][1],fetched[k][2]
fetched[k]={}
if ok and res then
local model=res
local inner=res:GetChildren()
if#inner==1 and inner[1]:IsA("Model")then model=inner[1]model.Parent=nil res:Destroy()end
model.Name=name
if name:match("_v3$")or name:match("_t3$")or name=="r65_sirocco_engine_v1"then
local ref
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")and d.Name:find("REF",1,true)then ref=d break end end
local k=(ref and ref.Size.X>0)and .2/ref.Size.X or 1
local margin=3.7/k
for _,part in ipairs(model:GetDescendants())do
if part:IsA("MeshPart")and part.Name:match("^[SQO]")then
local half=part.Size/2+Vector3.new(margin,margin,margin)
for _,b in ipairs(part:GetDescendants())do
if b:IsA("Bone")and#b:GetChildren()==0 then
local ok,rel=pcall(function()return part.CFrame:PointToObjectSpace(b.WorldPosition)end)
if ok and(math.abs(rel.X)>half.X or math.abs(rel.Y)>half.Y or math.abs(rel.Z)>half.Z)then b:Destroy()end
end
end
end
end
end
local bones,boned,meshes=0,0,0
for _,d in ipairs(model:GetDescendants())do
if d:IsA("BasePart")then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false end
if d:IsA("MeshPart")then
if not name:match("_t3$")and not name:match("^r6[89]_")and not name:match("^r7%d_")then pcall(function()d.RenderFidelity=Enum.RenderFidelity.Precise end)end
meshes=meshes+1
local n=0
for _,b in ipairs(d:GetDescendants())do if b:IsA("Bone")then n=n+1 end end
bones=bones+n
if n>0 then boned=boned+1 end
end
end
model:SetAttribute("Bones",bones)model:SetAttribute("BonedParts",boned)model:SetAttribute("MeshParts",meshes)model:SetAttribute("ImportedAssetId",id)
if name:match("_v3$")or name:match("_t3$")or name=="r65_sirocco_engine_v1"then print("[NYD] asset",name,"meshes",meshes,"boned",boned,"bones",bones)end
if name:match("^fashion_watch_")then
local ref=nil local cubes={}local names={}
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")then
if d.Name:find("REF",1,true)then ref=d end
if d:IsA("MeshPart")then
names[#names+1]=d.Name.."="..tostring(d.Size)
if(d.Name=="Cube.001"or d.Name=="Cube001"or d.Name=="Cube_001")and d.Size.X>0
and math.abs(d.Size.X-d.Size.Y)<=d.Size.X*.02 and math.abs(d.Size.X-d.Size.Z)<=d.Size.X*.02 then
cubes[#cubes+1]=d
end
end
end end
if not ref and#cubes==1 then
ref=cubes[1]print("[NYD] fashion normalized imported REF",name,ref.Name,tostring(ref.Size))
ref.Name="REF"
end
if not ref then warn("[NYD] fashion reference missing",name,table.concat(names," | "))end
print("[NYD] fashion source",name,id,"meshes",meshes,"REF",ref~=nil)
end
model.Parent=shelf
else
warn("NYD asset",name,id,res)
end
if fashionN>0 and k==1+fashionN then
shelf:SetAttribute("FashionReady",true)
print("[NYD] fashion queue completed")
end
end
shelf:SetAttribute("Ready",true)
local nextCabin=0
for _=1,4 do task.spawn(function()
while nextCabin<#CABIN_ASSETS do
nextCabin+=1 local entry=CABIN_ASSETS[nextCabin]
if entry[2]~=0 then
local ok,res
for try=1,3 do ok,res=pcall(function()return insert:LoadAsset(entry[2])end)if ok then break end task.wait(try*2)end
if ok and res then
local model=res
local inner=res:GetChildren()
if#inner==1 and inner[1]:IsA("Model")then model=inner[1]model.Parent=nil res:Destroy()end
model.Name=entry[1]
model:SetAttribute("Parts",#model:GetDescendants()) 
for _,d in ipairs(model:GetDescendants())do
if d:IsA("BasePart")then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false d.CastShadow=false end
if d:IsA("MeshPart")then pcall(function()d.RenderFidelity=Enum.RenderFidelity.Precise end)end
end
model.Parent=shelf
else warn("NYD cabin",entry[1],res)end
end
end
end)end
end)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, 
smg=3500,shotgun=5000,rifle=9000,ak=11000}
local WEAPONS={
pistol={title="Glock 17",damage=30,rate=.15,mag=17,reserve=68,reload=1.6,spread=.011,range=270,speed=1340,zero=90,kick=.018},
makarov={title="ПМ",damage=28,rate=.17,mag=8,reserve=56,reload=1.6,spread=.013,range=230,speed=1130,zero=90,kick=.020,price=900},
m1911={title="Colt M1911",damage=46,rate=.2,mag=7,reserve=49,reload=1.7,spread=.012,range=260,speed=900,zero=90,kick=.030,price=2200},
snub={title="Colt Python .357",damage=82,rate=.42,mag=6,reserve=24,reload=2.45,spread=.010,range=340,speed=1580,zero=90,kick=.052,price=4200},
taser={title="Taser X26",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,spread=.002,range=38,kick=.01,price=1200},
smg={title="H&K MP5",damage=22,rate=.062,mag=30,reserve=120,reload=2.1,spread=.013,auto=true,range=430,speed=1440,zero=120,kick=.007,price=4500,black=true},
thompson={title="Thompson M1A1",damage=27,rate=.07,mag=30,reserve=120,reload=2.6,spread=.016,auto=true,range=380,speed=1010,zero=120,kick=.012,price=7900,black=true},
shotgun={title="Remington 870",damage=13,rate=.85,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.055,range=165,speed=1450,kick=.05,price=4800},
saiga={title="Сайга-12",damage=12,rate=.28,mag=5,reserve=40,reload=2.5,pellets=9,spread=.06,range=155,speed=1450,kick=.045,price=8000},
rifle={title="M4A1",damage=33,rate=.066,mag=30,reserve=120,reload=2.3,spread=.0048,auto=true,range=1500,speed=3240,zero=360,kick=.010,price=11500,black=true},
ak={title="АК-74",damage=37,rate=.078,mag=30,reserve=120,reload=2.6,spread=.0066,auto=true,range=1400,speed=3240,zero=360,kick=.0135,price=12500,black=true},
tigr={title="СВД",damage=78,rate=.42,mag=10,reserve=40,reload=2.8,spread=.0016,range=2600,speed=2990,zero=900,kick=.034,price=16000,hip=.035},
polar={title="AWM",damage=165,rate=1.25,mag=5,reserve=25,reload=2.6,spread=.0008,range=3400,speed=3290,zero=1500,kick=.048,price=24000,hip=.045},
minigun={title="Миниган",damage=30,rate=.05,mag=250,reserve=500,reload=7.4,spread=.017,auto=true,range=1500,speed=2970,zero=240,kick=.006,price=0,pass="minigun"}, 
belt={title="ПКМ",damage=44,rate=.076,mag=100,reserve=200,reload=6.9,spread=.0095,auto=true,range=1900,speed=2970,zero=360,kick=.017,price=26000,black=true},
grenade={title="Граната Ф-1",damage=125,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=150,kick=.006,price=800,arc=68,radius=15,drop=71,black=true},
six={title="Milkor MGL",damage=115,rate=.5,mag=6,reserve=12,reload=5.8,spread=.012,range=700,kick=.044,price=39000,arc=230,radius=13,drop=36,zero=100,black=true},
rocket={title="РПГ-7",damage=260,rate=1,mag=1,reserve=3,reload=4.2,spread=.007,range=1700,kick=.075,price=31000,arc=430,radius=20,drop=12,zero=150,black=true},
ar15={title="AR-15",damage=33,rate=.13,mag=20,reserve=80,reload=2.2,spread=.0048,range=1500,speed=3240,zero=360,kick=.012,price=7500},
uzi={title="Micro Uzi",damage=18,rate=.052,mag=32,reserve=128,reload=1.8,spread=.02,auto=true,range=320,speed=1250,zero=90,kick=.009,price=3200,black=true},
obrez={title="Обрез",damage=14,rate=.3,mag=2,reserve=30,reload=1.9,pellets=11,spread=.095,range=95,speed=1350,kick=.075,price=2400,black=true},
molotov={title="Коктейль Молотова",damage=30,rate=.9,mag=1,reserve=4,reload=1,spread=.02,range=140,kick=.006,price=350,arc=60,radius=9.5,drop=71,fire=8,black=true},
baton={title="Дубинка",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
chainsaw={title="Бензопила",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
}
local ORDER={"pistol","makarov","m1911","snub","taser","uzi","smg","thompson","shotgun","saiga","obrez","ar15","rifle","ak","tigr","polar","belt","minigun","molotov","grenade","six","rocket","baton","chainsaw"}
local Atelier={}
Atelier.showcaseParking=setmetatable({},{__mode="k"})
Atelier.showcaseIndex=setmetatable({},{__mode="k"})
Atelier.Guns=require(store:WaitForChild("Guns"))
do
local A=Atelier
local Guns=A.Guns
for _,i in ipairs(Boutique.ITEMS)do if i.gear then PRICES[i.id]=i.price end end 
A.limits={molotov=12,grenade=12,rocket=8,six=24,belt=400,minigun=1000}
A.cost={molotov=60,obrez=8,grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3,minigun=2}
A.ext={}
for kind,w in pairs(WEAPONS)do
if w.price then PRICES[kind]=w.price end
w.pellets=w.pellets or 1
w.limit=A.limits[kind]or(w.reserve or 0)*3
w.pack=w.arc and(kind=="six"and 3 or 1)or w.mag
w.cost=A.cost[kind]or(w.damage>=30 and 4 or 2)
for _,n in pairs(Guns.ROUNDS[kind]or{})do A.ext[kind]=math.max(A.ext[kind]or 0,n)end
end
for id,cost in pairs({felsen=89000,sundra=76000,warden=185000,gelande=175000,sovereign=320000,miravo=95000,ironvale=38000})do PRICES[id]=cost end
function A.fitOf(pr,k)
pr.life=type(pr.life)=="table"and pr.life or{}
local all=type(pr.life.guns)=="table"and pr.life.guns or{}pr.life.guns=all
local f=all[k]
if type(f)~="table"then f={on=k=="tigr"and{opt="pso"}or k=="ar15"and{fur="fsan"}or{},own=k=="tigr"and{pso=true}or k=="ar15"and{fsan=true}or{}}all[k]=f end
if type(f.on)~="table"then f.on={}end if type(f.own)~="table"then f.own={}end
return f
end
function A.tune(pr,k)
local w=table.clone(WEAPONS[k])
if w.melee then return w end
Guns.tune(w,k,Guns.clean(k,A.fitOf(pr,k).on))
w.heat=({uzi=.032,ar15=.03,ak=.047,belt=.032,minigun=.012,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k]or .05 
w.cool=.24
return w
end
function A.rounds(pr,k,w)
local r=pr.ammo[k]
if not r then r={clip=WEAPONS[k].mag,stock=w.reserve}pr.ammo[k]=r end
if r.clip>w.mag then r.stock+=r.clip-w.mag r.clip=w.mag end
return r
end
end
local START_CASH=10000
local wallets
pcall(function()wallets=game:GetService("DataStoreService"):GetDataStore("NYD_Wallet_1")end)
local profile,dirty={},{}
local function publish(p)
local pr=profile[p]
if not pr then return end
if(pr.owned.felsen or pr.owned.sundra or pr.owned.warden)and not pr.owned.gelande then pr.owned.gelande=true end
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
table.sort(owned)
p:SetAttribute("Cash",pr.cash)
p:SetAttribute("Owned",HttpService:JSONEncode(owned))
end
local saveWallet 
local leaving={} 
local function loadWallet(p)
do local t=os.clock()while leaving[p.UserId]and os.clock()-t<12 do task.wait(.2)end end
local data,loaded=nil,false
if wallets then
local busy=0
for attempt=1,12 do
local held,strange=false,false
local ok=pcall(function()
data=wallets:UpdateAsync("u"..p.UserId,function(old)
held,strange=false,false
if old~=nil and(type(old)~="table"or(type(old.cash)~="number"and not old.fresh))then strange=true return nil end
local lock=type(old)=="table"and type(old.lock)=="table"and old.lock or nil
if lock and lock.id~=game.JobId and os.time()-(tonumber(lock.t)or 0)<150 and busy<5 then held=true return nil end
old=old or{fresh=true}
old.lock={id=game.JobId,t=os.time()}
return old
end)
end)
if ok and strange then data=false loaded=true break end
if ok and not held then loaded=true break end
if not p.Parent then return end
if held then busy+=1 task.wait(3.5)else task.wait(math.min(attempt*1.5,6))end
end
if type(data)=="table"and data.fresh and data.cash==nil then data=nil end
end
local pr={cash=START_CASH,owned={kanzo=true,studio=true},gear={},ammo={},rev=0}
if not loaded or(data~=nil and(type(data)~="table"or type(data.cash)~="number"))then pr.readOnly=true warn("[NYD] wallet load failed for "..p.UserId..", saving disabled this session")end
if type(data)=="table"and type(data.cash)=="number"then
pr.cash=math.clamp(math.floor(data.cash),0,1e9)
if type(data.owned)=="table"then
local back={saba=260000,phoenix=56000,asti=42000,tozzo=34000,kiri=52000,rod=72000,canyon=29000,zhiga=7000}
for _,id in ipairs(data.owned)do
if PRICES[id]then pr.owned[id]=true
elseif type(id)=="string"and(id=="prism"or id=="tube"or id:find("^mod_"))then 
if not(p.UserId==game.CreatorId or p.UserId==3555868066)then
pr.cash+=id=="prism"and 3200 or id=="tube"and 12500 or({drum=1200,heavy=2400,scope=800,suppressor=1500,brake=950,grip=1250,swift=1600,focus=1150,cool=1350,quick=850,copper=550,ice=550})[id:match("_(%a+)$")]or 0 dirty[p]=true
end
elseif back[id]and not(p.UserId==game.CreatorId or p.UserId==3555868066)then pr.cash+=back[id]dirty[p]=true end 
end
end
pr.daily=tonumber(data.daily)
if type(data.gear)=="table"then pr.gear=data.gear end
if type(data.life)=="table"then pr.life=data.life end
if type(data.ammo)=="table"then
for k,v in pairs(data.ammo)do
local w=WEAPONS[k]
if w and w.mag and type(v)=="table"and type(v.clip)=="number"and type(v.stock)=="number"then
pr.ammo[k]={clip=math.clamp(math.floor(v.clip),0,math.max(w.mag,Atelier.ext[k]or 0,0)),
stock=math.clamp(math.floor(v.stock),0,w.limit+math.max(w.mag,Atelier.ext[k]or 0,0))}
end
end
end
end
local owner=p.UserId==game.CreatorId or p.UserId==3555868066
if not owner and game.CreatorType==Enum.CreatorType.Group then
local ok,rank=pcall(function()return p:GetRankInGroup(game.CreatorId)end)
owner=ok and rank>=255
end
if owner then pr.boss=true for id in pairs(PRICES)do if not(Atelier.auctionOnly and Atelier.auctionOnly[id])then pr.owned[id]=true end end end
if owner and(pr.cash or 0)<1e7 then pr.cash=1e7 end 
if loaded and data==nil and not pr.readOnly and not owner then
pr.life={career={welcome="pending",skip=true}}dirty[p]=true
end
if not pr.readOnly and not owner then
pr.life=type(pr.life)=="table"and pr.life or{}
if pr.life.help==nil then local n=0 for _ in pairs(pr.owned)do n+=1 end pr.life.help=n<=2 and pr.cash<20000 and Atelier.FIRST or 0 end
end
if not p.Parent then profile[p]=pr saveWallet(p,true)profile[p]=nil return end 
profile[p]=pr
p:SetAttribute("WalletTemporary",pr.readOnly==true)
publish(p)
end
do
local function copyData(value,stack,depth)
if type(value)~="table"then return value end
if stack[value]or depth>40 then error("invalid cyclic wallet data")end
stack[value]=true
local out={}
for k,v in pairs(value)do out[k]=copyData(v,stack,depth+1)end
stack[value]=nil
return out
end
local function sameData(a,b)
if a==b then return true end
if type(a)~="table"or type(b)~="table"then return false end
for k,v in pairs(a)do if not sameData(v,b[k])then return false end end
for k in pairs(b)do if a[k]==nil then return false end end
return true
end
function Atelier.walletSnapshot(pr)
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
table.sort(owned)
local ammo={}
for id,r in pairs(pr.ammo)do ammo[id]={clip=r.clip,stock=r.stock}end
return{cash=pr.cash,owned=owned,daily=pr.daily,gear=copyData(pr.gear,{},0),ammo=ammo,life=copyData(pr.life,{},0)}
end
function Atelier.walletUnchanged(pr,snapshot)
local ok,current=pcall(Atelier.walletSnapshot,pr)
return ok and sameData(current,snapshot)
end
function Atelier.walletRecordMatches(record,snapshot)
if type(record)~="table"then return false end
local data=table.clone(record)data.lock=nil
return sameData(data,snapshot)
end
end
function saveWallet(p,last)
local pr=profile[p]
if not(wallets and pr and(dirty[p]or last))or pr.readOnly or pr.finalized then return end
while pr.saving do task.wait(.1)end
if pr.readOnly or pr.finalized or profile[p]~=pr then return end
if not dirty[p]and not last then return end
pr.saving=true
local rev=pr.rev or 0
local captured,snapshot=pcall(Atelier.walletSnapshot,pr)
if not captured then pr.saving=false dirty[p]=true return end
local ok,lost
for attempt=1,last and 3 or 1 do
ok=pcall(function()wallets:UpdateAsync("u"..p.UserId,function(old)
local lock=type(old)=="table"and type(old.lock)=="table"and old.lock or nil
if not lock or lock.id~=game.JobId then
lost=not(last and not lock and Atelier.walletRecordMatches(old,snapshot))
return nil
end
lost=false
local data=table.clone(snapshot)
data.lock=not last and{id=game.JobId,t=os.time()}or nil
return data
end)end)
if ok then break end
task.wait(attempt)
end
if ok and last and not lost then pr.finalized=true end
if last and not ok then
pr.readOnly=true
if p.Parent then p:SetAttribute("WalletTemporary",true)end
end
pr.saving=false
if ok and lost then pr.readOnly=true if p.Parent then p:SetAttribute("WalletTemporary",true)end return end
if ok and(pr.rev or 0)==rev and Atelier.walletUnchanged(pr,snapshot)then dirty[p]=nil
else dirty[p]=true end
end
local Economy={}
Atelier.HELP={taxi=true,parcel=true,race=true,fence=true,robbery=true,jump=true,radar=true,drift=true,fishing=true,cash_truck=true}
Atelier.FIRST=15000
function Economy.get(p)return profile[p]and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
local pr=profile[p]
if not pr or type(amount)~="number"or amount~=amount or pr.auctionTxn and amount<0 then return false end
local left=amount>0 and Atelier.HELP[reason]and type(pr.life)=="table"and tonumber(pr.life.help)or 0
if left>0 then
local more=math.min(math.floor(amount),left)pr.life.help=left-more amount+=more
if p.Parent then FIRE(Atelier.foot,p,"note","НОВИЧОК: ОПЛАТА ВДВОЕ, +$"..more..(pr.life.help>0 and "  •  ОСТАЛОСЬ $"..pr.life.help or "  •  ДАЛЬШЕ САМИ"))end
end
pr.cash=math.clamp(math.floor(pr.cash+amount),0,1e9)
pr.rev=(pr.rev or 0)+1
dirty[p]=true publish(p)
if Atelier.career and amount>0 and(reason=="robbery"or reason=="tide_vault")then Atelier.career.event(p,reason=="robbery"and reason or "vault",amount)end 
return pr.cash
end
function Economy.spend(p,amount,reason)
local pr=profile[p]
if not pr or pr.auctionTxn or type(amount)~="number"or amount<0 or pr.cash<amount then return false end
return Economy.add(p,-amount,reason)
end
local asked=setmetatable({},{__mode="k"})
function Economy.sure(p,id)
local pr,price=profile[p],PRICES[id]or 0
if not pr or pr.readOnly or pr.owned[id]or price<=0 or pr.cash<price then return true end
local a=asked[p]
if a and a.id==id and os.clock()-a.t<9 then asked[p]=nil return true end
asked[p]={id=id,t=os.clock()}
return false
end
function Economy.buy(p,id)
local pr=profile[p]
local price=PRICES[id]
if not pr or not price then return "unknown"end
if Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)then return "guest"end
if Atelier.auctionOnly and Atelier.auctionOnly[id]then return "auction"end
if pr.auctionTxn then return "busy"end
if pr.readOnly and price>0 and not pr.owned[id]then return "temporary"end
if Atelier.sourceCars and Atelier.sourceCars[id]and not Atelier.motors.sourceReady(Atelier.sourceCars[id])then return "loading"end
if pr.owned[id]then return true end
if pr.cash<price then return "cash"end
pr.cash=pr.cash-price pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)
if Atelier.career then Atelier.career.event(p,"buy",id)end
saveWallet(p)
return true
end
pcall(function()
Atelier.motors=require(store:WaitForChild("Motors"))Atelier.sourceCars={}Atelier.auctionOnly={}
for _,m in ipairs(Atelier.motors)do
if not m.street and PRICES[m.id]==nil then PRICES[m.id]=m.price or 0 end
if m.sourceCabin then Atelier.sourceCars[m.id]=m end
if m.auctionOnly then Atelier.auctionOnly[m.id]=true end
end
Atelier.auctionModule=require(store:WaitForChild("Auction"))
end)
_G.NYDEconomy=Economy
local economyHook=Instance.new("BindableFunction")
economyHook.Name="NYD_Economy"
BIND[economyHook.Name]=function(op,p,a,b)local f=Economy[op]if f then return f(p,a,b)end end
economyHook.Parent=game:GetService("ServerStorage")
local shop=Instance.new("RemoteFunction")
shop.Name="Shop"
invokes[shop.Name]=function(p,op,id)
if op=="buy"and type(id)=="string"and Atelier.auctionOnly and Atelier.auctionOnly[id]then return "auction"end
if op=="buy"and type(id)=="string"and not id:find("^street_")and not id:find("^mod_")and not id:find("^look_")and not(_G.NYDWeapons and _G.NYDWeapons[id])then return Economy.buy(p,id)end
if op=="arms"and type(id)=="string"and _G.NYDArmsBuy then return _G.NYDArmsBuy(p,id)end
if op=="catalog"and _G.NYDCatalog then return _G.NYDCatalog(p)end
return false
end
shop.Parent=store
Players.PlayerAdded:Connect(loadWallet)
for _,p in ipairs(Players:GetPlayers())do task.spawn(loadWallet,p)end
Players.PlayerRemoving:Connect(function(p)
local uid=p.UserId leaving[uid]=(leaving[uid]or 0)+1
pcall(saveWallet,p,true)profile[p]=nil dirty[p]=nil
leaving[uid]=leaving[uid]>1 and leaving[uid]-1 or nil
end)
task.spawn(function()while true do task.wait(60)for _,p in ipairs(Players:GetPlayers())do task.spawn(saveWallet,p)task.wait(.2)end end end)
game:BindToClose(function()
local left=0
for p in pairs(table.clone(profile))do left+=1 task.spawn(function()pcall(saveWallet,p,true)left-=1 end)end
local t=os.clock()while left>0 and os.clock()-t<25 do task.wait(.1)end
end)
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)flush(p)changed[p]=nil pending[p]=nil last[p]=nil end)
for _,p in ipairs(Players:GetPlayers())do join(p)end
local function valid(n,limit)
return type(n)=="number"and math.abs(n)<=limit
end
local errStore
pcall(function()errStore=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")end)
local errQueue,errSeen,errBudget={},{},{}
local function logError(side,msg)
msg=tostring(msg):sub(1,420)
local key=side..msg:sub(1,160)
if errSeen[key]then errSeen[key]+=1 return end
errSeen[key]=1
table.insert(errQueue,{t=os.time(),side=side,v=game.PlaceVersion,m=msg})
end
game:GetService("ScriptContext").Error:Connect(function(message,trace)logError("server",message.." | "..(trace or ""):sub(1,240))end)
task.spawn(function()
while true do
task.wait(45)
if errStore and#errQueue>0 then
local batch=errQueue errQueue={}
for _,e in ipairs(batch)do e.n=errSeen[e.side..e.m:sub(1,160)]or 1 end
pcall(function()
errStore:UpdateAsync("log",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>80 do table.remove(old,1)end
return old
end)
end)
end
end
end)
local perfQueue={}
task.spawn(function()
while true do
task.wait(60)
if errStore and#perfQueue>0 then
local batch=perfQueue perfQueue={}
pcall(function()
errStore:UpdateAsync("perf",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>120 do table.remove(old,1)end
return old
end)
end)
end
end
end)
SRV(net):Connect(function(p,x,y,z,b,g,index,paint,damage,tilt)
if x=="perf"then
if type(y)=="table"and#perfQueue<200 then
local function num(k)return type(y[k])=="number"and math.clamp(y[k],0,100000)or 0 end
table.insert(perfQueue,{t=os.time(),v=game.PlaceVersion,fps=num("fps"),low=num("low"),mem=num("mem"),q=num("q"),
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,n=#Players:GetPlayers()})
end
return
end
if x=="err"then
errBudget[p]=(errBudget[p]or 0)+1
if errBudget[p]<=25 and type(y)=="string"then logError("client",y)end
return
end
if x=="prefs"then
if db and validPrefs(y)then
changed[p]=y
if not pending[p]then
pending[p]=true
task.delay(12,function()flush(p)pending[p]=nil end)
end
end
return
end
local now=os.clock()
if now-(last[p]or -1)<.09 then return end
last[p]=now
if not(valid(x,14000)and valid(damage,4095)and damage>=0 and damage%1==0 and valid(y,600)and valid(z,14500)and valid(b,6.4)and valid(g,.35)
and valid(index,80)and index>=1 and index%1==0 and valid(paint,16777215)and paint>=0 and paint%1==0)then return end
if tilt~=nil and not(valid(tilt,16777215)and tilt>=0 and tilt%1==0)then tilt=nil end 
if y< -30 or z< -6400 or x< -13900 then return end
carAt[p]=Vector3.new(x,y,z)carBearing[p]=b damageAt[p]=damage
Atelier.showcaseIndex[p]=index
if now-(carStamp[p]or 0)>.25 then
carStamp[p]=now p:SetAttribute("CarPos",carAt[p])
if(p:GetAttribute("Wanted")or 0)>0 then
local model=Atelier.motors and Atelier.motors[index]
p:SetAttribute("PatrolHeading",b)
p:SetAttribute("PatrolGrade",math.atan(g))
p:SetAttribute("PatrolMid",model and(model.name=="VETRA"or model.name=="ORBIT"or model.asset=="r63_sirocco"or model.asset=="r63_velaro")or false)
p:SetAttribute("PatrolSample",now)
end
end
if Atelier.hustle and Atelier.hustle.jobPose then Atelier.hustle.jobPose(p,carAt[p],now)end
for _,peer in ipairs(Players:GetPlayers())do
if p~=peer then
local c=peer:GetAttribute("OnFoot")and peer.Character
local r=c and c:FindFirstChild("HumanoidRootPart")
local at=r and r.Position or carAt[peer]
if not at or(at.X-x)^2+(at.Z-z)^2<900^2 then FIRE(net,peer,p.UserId,x,y,z,b,g,index,paint,damage,tilt)end
end
end
end)
local SS=game:GetService("ServerStorage")
local Debris=game:GetService("Debris")
local seenAt,shotAt,bustAt={},{},{}
local collisionAt,earnWindow={},{}
local function stars(p)return math.clamp(p:GetAttribute("Wanted")or 0,0,5)end
local SEARCH_GRACE=12
local function searchTime(n,p)return(14+7*n)*(p and p:GetAttribute("Masked")and .66 or 1)end 
local function setStars(p,n)
n=math.clamp(math.floor(n),0,5)
local old=stars(p)
p:SetAttribute("Wanted",n)
if Atelier.crime then Atelier.crime.keep(p,n,old)end
if n>old then seenAt[p]=math.max(seenAt[p]or 0,os.clock()+SEARCH_GRACE)elseif n==0 then seenAt[p]=os.clock()end
end
local function rootOf(p)local c=p.Character return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")end
local footRemote=Instance.new("RemoteEvent")footRemote.Name="Foot"footRemote.Parent=store Atelier.foot=footRemote
local armsRemote=Instance.new("RemoteEvent")armsRemote.Name="ArmsNet"armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent")shotEvent.Name="NYD_Shot"shotEvent.Parent=SS
local function toCar(p)
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
p:SetAttribute("OnFoot",false)
local root,h=rootOf(p)
if h then pcall(function()h:UnequipTools()end)end
if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0)end
end
function Atelier.seize(p) 
local pr,gone=profile[p],{}
if not pr then return gone end
for _,k in ipairs(ORDER)do if WEAPONS[k].black and not WEAPONS[k].pass and(pr.owned[k]or pr.found and pr.found[k])then
gone[#gone+1]=WEAPONS[k].title pr.owned[k]=nil pr.ammo[k]=nil if pr.found then pr.found[k]=nil end
end end
if#gone>0 then pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)end
return gone
end
local function bust(p,kind,who)
if bustAt[p]and os.clock()-bustAt[p]<6 then return end
bustAt[p]=os.clock()
p:SetAttribute("Getaway",nil)p:SetAttribute("NYDOwnDriving",nil)
local cash=Economy.get(p)
local fine=kind=="blown"and 0 or math.floor(cash*.1) 
if fine>0 then Economy.spend(p,fine,kind)end
setStars(p,0)
if Atelier.hustle then Atelier.hustle.drop(p)end
if Atelier.career and kind~="blown"then Atelier.career.event(p,"bust")end
p:SetAttribute("OnFoot",false)
p:SetAttribute("CarHealth",100)
FIRE(footRemote,p,"busted",kind,fine,who,Atelier.seize(p))
task.delay(.2,function()if p.Parent then pcall(function()p:LoadCharacter()end)end end)
end
local function pistol()
local tool=Instance.new("Tool")
tool.Name="NYDPistol"tool.CanBeDropped=false tool.ToolTip="Пистолет"tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.82,.42)handle.Color=Color3.fromRGB(24,25,28)
handle.Material=Enum.Material.Plastic handle.CanCollide=false handle.Massless=true handle.CastShadow=false
handle.CFrame=CFrame.new()*CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local base=CFrame.new()
local function piece(name,size,cf,color,material,shape)
local p=Instance.new("Part")
p.Name=name p.Size=size p.CFrame=base*cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,polymer,dark=Color3.fromRGB(46,48,53),Color3.fromRGB(30,31,34),Color3.fromRGB(15,15,17)
piece("Frame",Vector3.new(.25,.2,1.2),CFrame.new(0,.42,-.38),polymer,Enum.Material.Plastic)
local slide=piece("Slide",Vector3.new(.27,.26,1.32),CFrame.new(0,.62,-.4),steel,Enum.Material.Metal)
for i=0,5 do piece("Serration",Vector3.new(.28,.2,.025),CFrame.new(0,.63,.1+i*.05),dark)end
piece("Port",Vector3.new(.02,.1,.32),CFrame.new(.13,.66,-.45),Color3.fromRGB(120,122,126),Enum.Material.Metal)
local barrel=piece("Barrel",Vector3.new(.12,.12,.12),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),Color3.fromRGB(150,152,158),Enum.Material.Metal,Enum.PartType.Cylinder)
piece("Bore",Vector3.new(.13,.07,.07),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),dark,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
piece("Guard",Vector3.new(.2,.05,.42),CFrame.new(0,.18,-.42),polymer,Enum.Material.Plastic)
piece("GuardFront",Vector3.new(.2,.24,.05),CFrame.new(0,.29,-.62),polymer,Enum.Material.Plastic)
piece("Trigger",Vector3.new(.05,.18,.05),CFrame.new(0,.3,-.36)*CFrame.Angles(math.rad(15),0,0),steel)
piece("Magazine",Vector3.new(.2,.07,.38),CFrame.new(0,-.41,.02)*CFrame.Angles(math.rad(-14),0,0),dark)
for _,side in ipairs({-1,1})do piece("GripPanel",Vector3.new(.02,.66,.34),CFrame.new(side*.125,-.02,.05)*CFrame.Angles(math.rad(-14),0,0),Color3.fromRGB(38,36,34),Enum.Material.Slate)end
piece("FrontSight",Vector3.new(.04,.06,.05),CFrame.new(0,.78,-.98),dark)
piece("RearSight",Vector3.new(.2,.06,.06),CFrame.new(0,.78,.2),dark)
piece("Dot",Vector3.new(.03,.03,.01),CFrame.new(0,.8,-1.005),Color3.fromRGB(120,255,140),Enum.Material.Neon)
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(.07,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=14 flash.Brightness=0 flash.Parent=barrel
slide.Name="Slide"
return tool
end
local function tag(tool,kind)
local w=WEAPONS[kind]
tool:SetAttribute("Kind",kind)tool:SetAttribute("Title",w.title)tool:SetAttribute("Damage",w.damage)
tool:SetAttribute("Rate",w.rate)tool:SetAttribute("Mag",w.mag)tool:SetAttribute("Reload",w.reload)
tool:SetAttribute("Pellets",w.pellets)tool:SetAttribute("Spread",w.spread)tool:SetAttribute("Auto",w.auto)tool:SetAttribute("Kick",w.kick)
tool:SetAttribute("Reserve",w.reserve or 0)tool:SetAttribute("Shells",w.shells==true)
tool:SetAttribute("Melee",w.melee==true)tool:SetAttribute("Taser",w.taser==true)tool:SetAttribute("Scope",w.scope==true)
tool.ToolTip=w.title
return tool
end
local function realGun(kind,on)
local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
if not shelfFolder or not Atelier.Guns.read(shelfFolder,"g59_"..kind)then return nil end
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
tool.Grip=kind=="grenade"and CFrame.new(0,-.05,0)or CFrame.new(0,-.06,.02)*CFrame.Angles(math.rad(-6),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.2,.2,.2)handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.CanTouch=false handle.Massless=true
handle.Parent=tool
Atelier.Guns.dress(tool,handle,shelfFolder,kind,on or{})
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=handle
tool:SetAttribute("Real",true)
return tag(tool,kind)
end
local function kitGun(kind)
local w=WEAPONS[kind]
local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local src=w and w.asset and shelfFolder and shelfFolder:FindFirstChild(w.asset)
local ref=src and src:FindFirstChild("REF",true)
if not ref then return nil end
local scale=.2/math.max(.001,ref.Size.Y)
local turn=CFrame.Angles(0,math.pi,0)
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.1,.05)*CFrame.Angles(math.rad(-6),0,0)
if w.melee then tool.Grip=CFrame.new(0,0,0)*CFrame.Angles(math.rad(kind=="chainsaw"and -6 or -80),0,0)end
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.2,.2,.2)handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.Massless=true
handle.Parent=tool
local front,frontY=0,0
for _,p in ipairs(src:GetDescendants())do
if p:IsA("BasePart")and p~=ref and p.Name~="REF"then
local c=p:Clone()
for _,x in ipairs(c:GetChildren())do if x:IsA("Bone")or x:IsA("Attachment")then x:Destroy()end end
local rel=ref.CFrame:ToObjectSpace(p.CFrame)
rel=turn*CFrame.new(rel.Position*scale)*rel.Rotation
c.Size=p.Size*scale
c.CFrame=handle.CFrame*rel
c.Anchored=false c.CanCollide=false c.CanQuery=false c.CanTouch=false c.Massless=true c.CastShadow=true
local weld=Instance.new("WeldConstraint")weld.Part0=handle weld.Part1=c weld.Parent=c
c.Parent=tool
local z=rel.Position.Z-c.Size.Magnitude*.35
if z<front then front=z frontY=rel.Position.Y end
end
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(0,frontY,front)muzzle.Parent=handle
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=handle
tool:SetAttribute("Real",true)
return tag(tool,kind)
end
function Atelier.style(pr,c,p,appearance)
if not c then return end
local old=c:FindFirstChild("NYDStyle")
if old then old:Destroy()end
local bag=Instance.new("Folder")bag.Name="NYDStyle"bag.Parent=c
for _,slot in ipairs({"cap","glasses","chain"})do local id=Boutique.dressed(pr,slot)if id then Boutique.accessory(bag,c,Boutique.byID[id],true)end end
Boutique.apply(pr,c,p,appearance)
end
function Atelier.sync(t,r)
t:SetAttribute("Rounds",r.clip)t:SetAttribute("Stock",r.stock)
for _,q in ipairs(t:GetChildren())do if q.Name=="Round"and q:IsA("BasePart")then q.Transparency=r.clip>0 and 0 or 1 end end 
end
function Atelier.changed(p,pr)
pr.rev+=1 dirty[p]=true
end
function Atelier.bind(t,p,k)
local pr=profile[p]
if not pr then return t end
local w=Atelier.tune(pr,k)
if w.melee then return t end
for _,a in ipairs({"Damage","Reload","Mag","Spread","Rate","Range","Kick","Scope","Heat","Cool","Hip","Aim","Sharp","Zoom","Mark","Glass","Rest","Hipk","Laser","Lamp","Dark"})do t:SetAttribute(a,w[string.lower(a)])end
t:SetAttribute("Arc",w.arc)t:SetAttribute("Suppressed",w.quiet==true)
t:SetAttribute("Fit",Atelier.Guns.pack(Atelier.Guns.clean(k,Atelier.fitOf(pr,k).on)))
t:SetAttribute("Long",not({makarov=1,taser=1,pistol=1,m1911=1,snub=1,uzi=1,molotov=1,grenade=1})[k])
local fore=Atelier.Guns.INFO[k]and Atelier.Guns.INFO[k].fore if fore then t:SetAttribute("Fore",Vector3.new(fore[1],fore[2]-.08,fore[3]))end
local h=t:FindFirstChild("Handle")
if h and w.lamp then
local l=Instance.new("SpotLight")l.Name="Lamp"l.Face=Enum.NormalId.Front l.Angle=46 l.Range=58 l.Brightness=4 l.Color=Color3.fromRGB(255,246,228)l.Shadows=false l.Parent=h
end
Atelier.sync(t,Atelier.rounds(pr,k,w))
return t
end
function Atelier.reload(p,t)
local pr=profile[p]local k=t:GetAttribute("Kind")
if not pr or WEAPONS[k].melee or t:GetAttribute("LoadingUntil")then return end
local w=Atelier.tune(pr,k)local r=Atelier.rounds(pr,k,w)
if r.clip>=w.mag or r.stock<=0 then return end
local finish=workspace:GetServerTimeNow()+w.reload
t:SetAttribute("LoadingUntil",finish)
local con
con=t.AncestryChanged:Connect(function()
if t.Parent~=p.Character then con:Disconnect()t:SetAttribute("LoadingUntil",nil)end
end)
task.delay(w.reload,function()
con:Disconnect()
if t:GetAttribute("LoadingUntil")~=finish then return end
t:SetAttribute("LoadingUntil",nil)
if not t.Parent or t.Parent~=p.Character or profile[p]~=pr or not p:GetAttribute("OnFoot")then return end
local n=math.min(w.mag-r.clip,r.stock,w.shells and 1 or w.mag)
if n>0 then
r.clip+=n r.stock-=n Atelier.sync(t,r)Atelier.changed(p,pr)
if w.shells then Atelier.reload(p,t)end
end
end)
end
function Atelier.use(p,t,k,w,now)
local pr=profile[p]
if not pr then return false end
if w.melee then return true end
local r=Atelier.rounds(pr,k,w)
if r.clip<=0 then Atelier.reload(p,t)return false end
if t:GetAttribute("LoadingUntil")and not w.shells then return false end
local hot=math.max(0,(t:GetAttribute("Temp")or 0)-(now-(t:GetAttribute("TempAt")or now))*w.cool)
if hot>=1 or now<(t:GetAttribute("LockUntil")or 0)then return false end
hot+=w.heat
t:SetAttribute("TempAt",now)t:SetAttribute("Temp",hot)
if hot>=1 then t:SetAttribute("LockUntil",now+1.5)end
t:SetAttribute("LoadingUntil",nil)
r.clip-=1 Atelier.sync(t,r)Atelier.changed(p,pr)
if r.clip==0 then Atelier.reload(p,t)end
return true
end
local function baseGun(kind,p)
local kitTool
if WEAPONS[kind].asset then kitTool=kitGun(kind)else kitTool=realGun(kind,p and profile[p]and Atelier.Guns.clean(kind,Atelier.fitOf(profile[p],kind).on))end
if kitTool then return kitTool end
if kind=="pistol"then return tag(pistol(),"pistol")end
if WEAPONS[kind]and(WEAPONS[kind].melee or WEAPONS[kind].taser or not({smg=1,shotgun=1,rifle=1,ak=1})[kind])then
local t=tag(pistol(),kind)t.Name="NYD_"..kind return t
end
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.ToolTip=WEAPONS[kind].title tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.8,.42)handle.Color=Color3.fromRGB(26,26,30)handle.Material=Enum.Material.Plastic
handle.CanCollide=false handle.Massless=true handle.CastShadow=false handle.CFrame=CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local function piece(size,cf,color,material,shape)
local p=Instance.new("Part")
p.Size=size p.CFrame=cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,black,wood=Color3.fromRGB(52,54,58),Color3.fromRGB(22,22,25),Color3.fromRGB(110,70,42)
local cyl,along=Enum.PartType.Cylinder,CFrame.Angles(0,math.rad(90),0)
local barrel
if kind=="smg"then
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.55,-.45),black,Enum.Material.Plastic)
piece(Vector3.new(.2,.08,1.3),CFrame.new(0,.8,-.45),steel)
barrel=piece(Vector3.new(.7,.12,.12),CFrame.new(0,.58,-1.6)*along,steel,nil,cyl)
piece(Vector3.new(.17,.95,.3),CFrame.new(0,-.02,-.62)*CFrame.Angles(math.rad(8),0,0),black)
piece(Vector3.new(.12,.22,1.05),CFrame.new(0,.5,.8),steel)
piece(Vector3.new(.06,.12,.06),CFrame.new(0,.88,-1.05),black)
elseif kind=="shotgun"then
barrel=piece(Vector3.new(2.6,.19,.19),CFrame.new(0,.64,-1.75)*along,steel,nil,cyl)
piece(Vector3.new(2,.16,.16),CFrame.new(0,.44,-1.45)*along,black,nil,cyl)
piece(Vector3.new(.28,.26,.75),CFrame.new(0,.44,-1.25),wood,Enum.Material.Wood)
piece(Vector3.new(.3,.42,1.05),CFrame.new(0,.6,-.12),black)
piece(Vector3.new(.26,.52,1.5),CFrame.new(0,.36,.98)*CFrame.Angles(math.rad(-7),0,0),wood,Enum.Material.Wood)
piece(Vector3.new(.05,.05,.05),CFrame.new(0,.76,-3),Color3.fromRGB(230,230,220))
elseif kind=="ak"then
local wood2=Color3.fromRGB(120,64,34)
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.58,-.45),Color3.fromRGB(44,44,46))
piece(Vector3.new(.32,.36,1.2),CFrame.new(0,.56,-1.85),wood2,Enum.Material.Wood)
piece(Vector3.new(.2,.18,1.1),CFrame.new(0,.82,-1.85),Color3.fromRGB(44,44,46))
barrel=piece(Vector3.new(1,.1,.1),CFrame.new(0,.64,-3)*along,steel,nil,cyl)
piece(Vector3.new(.16,.16,.3),CFrame.new(0,.64,-3.55)*along,black,nil,cyl)
for i=0,2 do piece(Vector3.new(.2,.42,.36),CFrame.new(0,-.08-i*.34,-.7-i*.12)*CFrame.Angles(math.rad(14+i*9),0,0),Color3.fromRGB(150,70,30))end
piece(Vector3.new(.26,.6,1.35),CFrame.new(0,.42,1.02)*CFrame.Angles(math.rad(-6),0,0),wood2,Enum.Material.Wood)
piece(Vector3.new(.06,.16,.06),CFrame.new(0,.86,-2.6),black)
piece(Vector3.new(.14,.12,.2),CFrame.new(0,.84,-.95),black)
else
piece(Vector3.new(.28,.46,1.5),CFrame.new(0,.58,-.4),black)
piece(Vector3.new(.32,.34,1.4),CFrame.new(0,.6,-1.85),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
barrel=piece(Vector3.new(.95,.1,.1),CFrame.new(0,.62,-3)*along,steel,nil,cyl)
piece(Vector3.new(.2,1,.38),CFrame.new(0,-.05,-.75)*CFrame.Angles(math.rad(16),0,0),black)
piece(Vector3.new(.24,.55,1.3),CFrame.new(0,.48,1.02),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
piece(Vector3.new(1.05,.22,.22),CFrame.new(0,1.02,-.5)*along,black,nil,cyl)
piece(Vector3.new(.04,.18,.18),CFrame.new(0,1.02,-1.03)*along,Color3.fromRGB(90,160,255),Enum.Material.Glass,cyl)
piece(Vector3.new(.12,.18,.12),CFrame.new(0,.86,-.5),black)
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(barrel.Size.X/2+.02,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=barrel
return tag(tool,kind)
end
local function gun(kind,p)
local t=baseGun(kind,p)
if not p then return t end
return Atelier.bind(t,p,kind)
end
local giveWeapon function Atelier.giveWeapon(p,k)return giveWeapon(p,k)end
function giveWeapon(p,kind)
local backpack=p:FindFirstChild("Backpack")
local c=p.Character
if not backpack then return end
for _,t in ipairs(backpack:GetChildren())do if t:GetAttribute("Kind")==kind then return end end
if c then for _,t in ipairs(c:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==kind then return end end end
gun(kind,p).Parent=backpack
end
function Atelier.pick(p,kind)
local pr,w=profile[p],WEAPONS[kind]
if not pr or not w or w.melee then return false end
if kind~="pistol"and not pr.owned[kind]and not(pr.found and pr.found[kind])then
pr.found=pr.found or{}pr.found[kind]=true pr.ammo[kind]={clip=w.mag,stock=w.mag}
giveWeapon(p,kind)
FIRE(footRemote,p,"note",w.title.." У ВАС, ПОКА ВЫ ЖИВЫ")
return true
end
local r=Atelier.rounds(pr,kind,Atelier.tune(pr,kind))
if r.stock>=w.limit then FIRE(footRemote,p,"note","ПАТРОНОВ УЖЕ ПОЛНО")return false end
r.stock=math.min(w.limit,r.stock+w.mag)Atelier.changed(p,pr)
for _,box in ipairs({p:FindFirstChild("Backpack")or false,p.Character or false})do
if box then for _,t in ipairs(box:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==kind then Atelier.sync(t,r)end end end
end
FIRE(footRemote,p,"note","+"..w.mag.." ПАТРОНОВ: "..w.title)
return true
end
Boutique.server({note=function(p,text)FIRE(footRemote,p,"note",text)end,store=store,R=R,profile=profile,spend=Economy.spend,mark=Atelier.changed,save=saveWallet,refresh=function(p)Atelier.style(profile[p],p.Character,p)end})
local function arm(p,character)
if p.Character~=character then return end
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
if Atelier.estate and Atelier.estate.guests then Atelier.estate.guests.reset(p)end
p:SetAttribute("GuestVisit",false)
if Atelier.career and Atelier.career.patrol then Atelier.career.patrol.reset(p)end
p:SetAttribute("InStore",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("InApartment",false)p:SetAttribute("InParking",false)p:SetAttribute("Studio",false)p:SetAttribute("NoCar",true)
p:SetAttribute("Armor",0)
local backpack=p:WaitForChild("Backpack",10)
while p.Parent and p.Character==character and not profile[p]do task.wait(.1)end
if not p.Parent or p.Character~=character then return end
Atelier.style(profile[p],character,p)
if profile[p].found then 
for k in pairs(profile[p].found)do if not profile[p].owned[k]then profile[p].ammo[k]=nil end end
profile[p].found=nil
end
if backpack then
for _,kind in ipairs(ORDER)do
local pr=profile[p]
if kind=="pistol"or(pr and pr.owned[kind])then giveWeapon(p,kind)end
end
end
local h=character:WaitForChild("Humanoid",10)
if h then
h.BreakJointsOnDeath=false
h.Died:Connect(function()
if not p:GetAttribute("OnFoot")then return end
local t=character:FindFirstChildWhichIsA("Tool")local k=t and t:GetAttribute("Kind")local r=character:FindFirstChild("HumanoidRootPart")
if r and k and k~="pistol"and WEAPONS[k]and not WEAPONS[k].melee and not WEAPONS[k].pass and Atelier.guards and not p:GetAttribute("Ride")then pcall(Atelier.guards.drop,k,r.Position)end
if Atelier.gang then pcall(Atelier.gang.fell,p)end
bust(p,"wasted")
end)
end
if Atelier.estate then task.spawn(function()task.wait(.25)if p.Character==character then Atelier.estate.arrive(p)end end)end
end
local function hooked(p)
p:SetAttribute("Wanted",p:GetAttribute("Wanted")or 0)
p:SetAttribute("OnFoot",false)
p:SetAttribute("NoCar",true) 
p:SetAttribute("CarHealth",100)
p:GetAttributeChangedSignal("CarHealth"):Connect(function()
if p:GetAttribute("CarHealth")==100 then p:SetAttribute("PatrolDamage",nil)end
end)
p.CharacterAdded:Connect(function(c)p:SetAttribute("OnFoot",false)arm(p,c)end)
if typeof(p)=="Instance"then p.CharacterAppearanceLoaded:Connect(function(c)if profile[p]and p.Character==c then Atelier.style(profile[p],c,p,true)end end)end
if p.Character then task.spawn(arm,p,p.Character)end
local last=stars(p)
p:GetAttributeChangedSignal("Wanted"):Connect(function()
local n=stars(p)
if n>last then seenAt[p]=math.max(seenAt[p]or 0,os.clock()+SEARCH_GRACE)end
if n~=last and Atelier.crime then Atelier.crime.keep(p,n,last)end
local patrol=Atelier.career and Atelier.career.patrol
if patrol then if n>0 and last==0 then patrol.off(p)elseif n==0 and last>0 then patrol.clearTarget(p)end end
last=n
end)
end
Players.PlayerAdded:Connect(hooked)
for _,p in ipairs(Players:GetPlayers())do task.spawn(hooked,p)end
Players.PlayerRemoving:Connect(function(p)if Atelier.gang then Atelier.gang.gone(p)end Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
local Wanted={}
do
local K={at={6,24,72,155,280},wait={0,0,15,40,80},sum=setmetatable({},{__mode="k"}),since=setmetatable({},{__mode="k"}),
cost={cop=14,runover=14,car=18,taser=8,shots=7,shop_shot=12,rocket=20,civil=7,truck=26,heli=36,armour=70,police_car=24}}
Atelier.crime=K
function K.keep(p,n,old) 
if n==0 then K.sum[p]=0 elseif n>old then K.sum[p]=math.max(K.sum[p]or 0,K.at[n])K.since[p]=os.clock()elseif n<old then K.sum[p]=math.min(K.sum[p]or 0,K.at[n])end
end
function K.weigh(p)
local n=stars(p)
if n<5 and(K.sum[p]or 0)>=K.at[n+1]and os.clock()-(K.since[p]or -1e3)>=K.wait[n+1]then setStars(p,n+1)return true end
end
function K.add(p,reason,times)K.sum[p]=math.min(K.at[5]+80,(K.sum[p]or 0)+(K.cost[reason]or 5)*(times or 1))K.weigh(p)end
task.spawn(function()while true do task.wait(.5)for _,p in ipairs(Players:GetPlayers())do if stars(p)>0 then K.weigh(p)end end end end)
end
function Wanted.add(p,n,reason)
if typeof(p)~="Instance"or not p:IsA("Player")then return end
if Atelier.ride then p=Atelier.ride.driver(p)or p end 
n=tonumber(n)or 1
if Atelier.crime.cost[reason]then Atelier.crime.add(p,reason,n)
else local goal=math.min(stars(p)+n,math.max(4,stars(p)))if goal>stars(p)then setStars(p,goal)end end
seenAt[p]=math.max(seenAt[p]or 0,os.clock()+5)return stars(p)
end
function Wanted.get(p)return stars(p)end
function Wanted.fallen(p,m)
if not(m:GetAttribute("Police")or m.Parent and m.Parent.Name=="MidtownPatrol")then return end
if m:GetAttribute("Guard")and stars(p)>=(m:GetAttribute("Cap")or 4)then return end
Wanted.add(p,1,"cop")
end
function Wanted.clear(p)setStars(p,0)return 0 end
function Wanted.seen(p)if stars(p)>0 then seenAt[p]=math.max(seenAt[p]or 0,os.clock())if p:GetAttribute("Lost")then p:SetAttribute("Lost",nil)end end return stars(p)end
function Wanted.hidden(p)return stars(p)>0 and os.clock()-(seenAt[p]or 0)>2.5 end
function Wanted.changed(p,share)if Wanted.hidden(p)then seenAt[p]-=searchTime(stars(p),p)*(share or .5)return true end return false end
function Wanted.patrolOpen(p,site,episode)local q=Atelier.career and Atelier.career.patrol if q then q.record(p,site,episode)end end
function Wanted.patrolClose(p,site,episode)local q=Atelier.career and Atelier.career.patrol if q then q.close(p,site,episode)end end
function Wanted.bust(p,kind)
if kind=="wasted"and not p:GetAttribute("OnFoot")and Atelier.blow then return Atelier.blow(p,nil,"wasted")end 
bust(p,kind or "busted")return true
end
_G.NYDWanted=Wanted
local wantedHook=Instance.new("BindableFunction")
wantedHook.Name="NYD_Wanted"
BIND[wantedHook.Name]=function(op,p,a,b)if type(p)=="table" then p=me end local f=Wanted[op]if f then return f(p,a,b)end end
wantedHook.Parent=SS
task.spawn(function()
while true do
task.wait(.5)
for _,p in ipairs(Players:GetPlayers())do
local n=stars(p)
local idle=os.clock()-(seenAt[p]or 0)
if n>0 and idle>2.5 then
if idle>2.5+searchTime(n,p)then
p:SetAttribute("SearchFrom",nil)p:SetAttribute("Lost",nil)setStars(p,0)
FIRE(footRemote,p,"note","ВЫ ОТОРВАЛИСЬ ОТ ПОЛИЦИИ")
else
local from=workspace:GetServerTimeNow()-(idle-2.5)
local old=p:GetAttribute("SearchFrom")
if not old or math.abs(old-from)>.6 then p:SetAttribute("SearchTime",searchTime(n,p))p:SetAttribute("SearchFrom",from)p:SetAttribute("Lost",from+searchTime(n,p))end
end
elseif p:GetAttribute("SearchFrom")then p:SetAttribute("SearchFrom",nil)p:SetAttribute("Lost",nil)end
end
end
end)
Atelier.safe=setmetatable({},{__mode="k"})
task.spawn(function()
while true do
task.wait(.5)
for _,p in ipairs(Players:GetPlayers())do
local root,h=rootOf(p)
if root and h and p:GetAttribute("OnFoot")and not root.Anchored and h.Health>0 then
local pos=root.Position
if pos.Y<(p:GetAttribute("InParking")and -75 or -12)then
if p:GetAttribute("InParking")then p:SetAttribute("InParking",false)p:SetAttribute("InApartment",false)end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=(Atelier.safe[p]or CFrame.new(R.origin-640+24,4,1300))+Vector3.new(0,1,0)
elseif pos.Y>1 and pos.Y<40 and h.FloorMaterial~=Enum.Material.Air then Atelier.safe[p]=CFrame.new(pos)*root.CFrame.Rotation end
end
end
end
end)
do
local ok,err=pcall(function()
local K=require(store:WaitForChild("Career")).server({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,
profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,players=function()return Players:GetPlayers()end,
patrolSeen=function(p)if stars(p)>0 then Wanted.seen(p)end end,
driving=function(p)return Atelier.hustle and Atelier.hustle.model(p)or profile[p]and type(profile[p].life)=="table"and profile[p].life.car or "kanzo"end,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
Atelier.career=K
Players.PlayerAdded:Connect(K.join)for _,p in ipairs(Players:GetPlayers())do K.join(p)end
Players.PlayerRemoving:Connect(K.leave)
end)
if not ok then warn("[NYD] career: "..tostring(err))end
end
task.spawn(function()
local ok,err=pcall(function()
Atelier.hustle=require(store:WaitForChild("Hustle")).start({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),
Economy=Economy,stars=stars,setStars=setStars,profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,publish=publish,career=Atelier.career,
hidden=Wanted.hidden,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
end)
if not ok then warn("[NYD] city life: "..tostring(err))end
end)
local Cops={}
function Atelier.exitPoint(car,yaw,clear)
local frame=CFrame.new(car)*CFrame.Angles(0,-yaw,0)
for _,offset in ipairs({Vector3.new(-6.8,0,0),Vector3.new(6.8,0,0),Vector3.new(0,0,11.8)})do
local pos=frame*offset
local floor=clear(pos)
if floor then return CFrame.new(pos.X,floor+3.45,pos.Z)*frame.Rotation end
end
end
SRV(footRemote):Connect(function(p,op,arg,car0,how)
local root,h=rootOf(p)
if op=="exit"then
if not profile[p]then FIRE(footRemote,p,"note","ЗАГРУЖАЕМ ПРОФИЛЬ")return end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if p:GetAttribute("NoCar")or p:GetAttribute("Studio")then return end
if p:GetAttribute("OnFoot")or not car or not root or not h or h.Health<=0 or(p:GetAttribute("ShopVisit")or 0)~=0 then return end
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local near=OverlapParams.new()near.FilterDescendantsInstances={p.Character}near.RespectCanCollide=true near.MaxParts=1
local spot=Atelier.exitPoint(car,carBearing[p]or 0,function(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if not ground or ground.Normal.Y<.7 or math.abs(ground.Position.Y-car.Y)>2 then return end
local cf=CFrame.new(ground.Position+Vector3.new(0,3.15,0))
if#workspace:GetPartBoundsInBox(cf,Vector3.new(3,5.6,3),near)==0 then return ground.Position.Y end
end)
if not spot then
FIRE(footRemote,p,"note","НЕТ МЕСТА ДЛЯ ВЫХОДА  •  ПЕРЕСТАВЬТЕ МАШИНУ")
return
end
root.Anchored=true
root.CFrame=spot
h.WalkSpeed=16
Atelier.safe[p]=spot
local id=p:GetAttribute("NYDOwnDriving")
Atelier.showcaseParking[p]=type(id)=="string"and{id=id,at=car,char=p.Character}or nil
p:SetAttribute("OnFoot",true)
task.delay(6,function()if root.Parent and root.Anchored and p:GetAttribute("OnFoot")then root.Anchored=false end end)
elseif op=="landed"then
if p:GetAttribute("OnFoot")and root and root.Anchored then root.Anchored=false root.AssemblyLinearVelocity=Vector3.zero end
elseif op=="enter"then
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if not p:GetAttribute("OnFoot")or not root or not car or p:GetAttribute("NoCar")or p:GetAttribute("Ride")then return end
if(root.Position-car).Magnitude>22 then return end
toCar(p)
elseif op=="seen"then Wanted.seen(p)
elseif op=="repair"and not p:GetAttribute("OnFoot")then p:SetAttribute("CarHealth",100)
elseif op=="hijack"and typeof(arg)=="Vector3"then
if type(car0)=="number"and Atelier.motors and Atelier.motors[car0]and Atelier.motors[car0].auctionOnly then return end
local tank=how=="tank"or how=="tank2" 
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or p:GetAttribute("Ride")or not root or not((root.Position-arg).Magnitude<=(tank and 26 or 20))then return end
if tank then if not Force.take(p,how,root.Position)then return end how="police"end
if Atelier.cannonCar(car0)and not tank then return end
carAt[p]=arg carStamp[p]=os.clock()p:SetAttribute("CarPos",arg)p:SetAttribute("NoCar",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("Stolen",type(car0)=="number"or nil)
toCar(p)
Wanted.changed(p,.5)
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0,how)else Atelier.hustle.drop(p)end end
if how=="police"then Wanted.add(p,1,"police_car")end
elseif op=="cannon"and typeof(arg)=="Vector3"then if Atelier.armour then Atelier.armour.fire(p,arg)end 
elseif op=="alarm"and typeof(arg)=="Vector3"then 
if not p:GetAttribute("OnFoot")or not root or(root.Position-arg).Magnitude>30 then return end
Atelier.alarmAt=Atelier.alarmAt or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.alarmAt[p]or -99)<20 then return end
Atelier.alarmAt[p]=os.clock()
if stars(p)==0 then setStars(p,1)end
elseif op=="hitbycar"and type(arg)=="number"and arg==arg then
if not p:GetAttribute("OnFoot")or not h or os.clock()-(collisionAt[p]or 0)<1 then return end
collisionAt[p]=os.clock()
R.damagePlayer(p,h,math.floor(math.clamp(arg*.5,8,70)+.5))
elseif op=="earn"and type(arg)=="number"and arg==arg then
local w=earnWindow[p]
local t=os.clock()
local odo=Atelier.career and Atelier.career.odo(p)or 1e9
if not w or t-w.t0>60 then w={t0=t,sum=0,odo=w and w.odo2 or 0}earnWindow[p]=w end
local dollars=math.floor(math.clamp(arg,0,4000)/10)
dollars=math.min(dollars,900-w.sum,math.floor((odo-w.odo)/5)-w.sum)w.odo2=odo
if dollars>0 then w.sum+=dollars Economy.add(p,dollars,"driving")end
elseif op=="deploy"and typeof(arg)=="Vector3"then Cops.deploy(p,arg,car0)
elseif op=="windowshot"then Force.window(p,arg,stars(p))
elseif op=="runover"and typeof(arg)=="Instance"then Cops.runover(p,arg)
end
end)
task.spawn(function()Atelier.ride=require(store:WaitForChild("Ride")).server({store=store,players=Players,rootOf=rootOf,carAt=carAt,carBearing=carBearing,Motors=require(store:WaitForChild("Motors")),stars=stars,setStars=setStars,
index=function(p)return Atelier.showcaseIndex[p]end,
spot=function(p,at,yaw,seat)
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local function probe(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if ground and ground.Normal.Y>.7 and math.abs(ground.Position.Y-at.Y)<2.5 then return ground.Position.Y end
end
local frame=CFrame.new(at)*CFrame.Angles(0,-yaw,0)
for _,x in ipairs(seat==2 and{-6.8,6.8,-9.5}or{6.8,-6.8,9.5})do local pos=frame*Vector3.new(x,0,seat and seat>1 and 2.5 or 0)local y=probe(pos)if y then return CFrame.new(pos.X,y+3.45,pos.Z)*frame.Rotation end end
end})end)
Atelier.air,Atelier.calm,Atelier.serial,Atelier.shots={},setmetatable({},{__mode="k"}),0,setmetatable({},{__mode="k"})
function Atelier.blow(v,by,kind) 
if(Atelier.calm[v]or 0)>os.clock()or not carAt[v]then return false end
Atelier.calm[v]=os.clock()+16
v:SetAttribute("CarHealth",0)v:SetAttribute("NYDOwnDriving",nil)
FIREALL(armsRemote,"carboom",v.UserId,carAt[v],carBearing[v]or 0)
if Atelier.ride then 
for _,q in pairs(table.clone(Atelier.ride.with[v]or{}))do Atelier.ride.leave(q,"blown")local _,h=rootOf(q)if h then R.damagePlayer(q,h,65)end end
end
if by and by~=v then
FIRE(footRemote,by,"note","ВЫ ВЗОРВАЛИ МАШИНУ ИГРОКА "..v.DisplayName)
Wanted.add(by,1.4,"car")
end
task.delay(2.3,function()
if not v.Parent then return end
if v:GetAttribute("OnFoot")then
v:SetAttribute("NoCar",true)v:SetAttribute("CarHealth",100)
if Atelier.hustle then Atelier.hustle.drop(v)end
FIRE(footRemote,v,"note",(by and by~=v and "ВАШУ МАШИНУ ВЗОРВАЛ "..by.DisplayName or "ВАША МАШИНА ВЗОРВАЛАСЬ").."  •  ОНА СНОВА В ПАРКИНГЕ")
else bust(v,kind or "blown",by and by~=v and by.DisplayName or nil)end
end)
return true
end
local function parked(v)return not carAt[v]or v:GetAttribute("NoCar")or v:GetAttribute("Studio")or v:GetAttribute("InParking")or(v:GetAttribute("ShopVisit")or 0)~=0 or(Atelier.calm[v]or 0)>os.clock()end
Atelier.byId={}for _,m in ipairs(require(store:WaitForChild("Motors")))do if m.id then Atelier.byId[m.id]=m end end
function Atelier.driven(p)local id=Atelier.hustle and Atelier.hustle.model(p)or p:GetAttribute("NYDOwnDriving")return id and Atelier.byId[id]or nil end
function Atelier.cannonCar(i)local m=type(i)=="number"and require(store.Motors)[i]return m and m.cannon==true or false end
Force.share=function(p)local m=Atelier.driven(p)return m and m.armour or 1 end
function Atelier.hurtCar(v,amount,by)
if parked(v)or amount<=0 then return end
if by and by~=v and Atelier.gang and(Atelier.gang.mates(by,v)or by:GetAttribute("Peace")or v:GetAttribute("Peace"))then return end 
amount*=Force.share(v)
local left=math.max(0,(v:GetAttribute("CarHealth")or 100)-amount)
if left<=0 then if by and by~=v and Atelier.gang then Atelier.gang.last[v]={p=by,t=os.clock()}pcall(Atelier.gang.fell,v)end Atelier.blow(v,by)else v:SetAttribute("CarHealth",left)end
if by then FIRE(armsRemote,by,"mark",left<=0 and 3 or 1)if stars(by)==0 then Wanted.add(by,1,"car")end end
end
function Atelier.carHit(p,uid,pos,q,dir)
local s=Atelier.shots[p]
if not s or os.clock()-s.t>1.2 or s.left<=0 or type(uid)~="number"or typeof(pos)~="Vector3"then return end
local v=Players:GetPlayerByUserId(uid)
if not v or v==p or parked(v)then return end
local car=carAt[v]+Vector3.new(0,2,0)local ok
for _,d in ipairs(s.dirs)do
local along=(car-s.origin):Dot(d)
if along>-9 and along<s.w.range and(s.origin+d*along-car).Magnitude<13 then ok=along break end
end
if not ok then return end
s.left-=1
if typeof(q)=="Vector3"and typeof(dir)=="Vector3"and q.Magnitude<4 and dir.Magnitude>.5 and dir.Magnitude<1.5 and v:GetAttribute("OnFoot")~=true then
Force.mark(v,Vector3.new(math.clamp(q.X,-1,1),math.clamp(q.Y,-1,1),math.clamp(q.Z,-1,1)),dir.Unit,p)
end
Atelier.hurtCar(v,s.w.damage*.22*Atelier.shoot.fade(s.k,s.w.range,math.max(0,ok)),p)
end
Force.spread=function(v,q,dir,by)
local at=carAt[v]if not at then return end
for _,peer in ipairs(Players:GetPlayers())do
if peer~=v and peer~=by then
local r=peer.Character and peer.Character:FindFirstChild("HumanoidRootPart")
local pos=peer:GetAttribute("OnFoot")and r and r.Position or carAt[peer]
if pos and(pos-at).Magnitude<420 then FIRE(armsRemote,peer,"carmark",v.UserId,q,dir)end
end
end
end
function Atelier.blaze(p,pos,w,params)
task.spawn(function()
for i=1,w.fire*2 do
if not p.Parent then return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")local h=m and m:FindFirstChildOfClass("Humanoid")local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]and math.abs(r.Position.Y-pos.Y)<7 then
seen[m]=true
local who=Players:GetPlayerFromCharacter(m)local d=Vector3.new(r.Position.X-pos.X,0,r.Position.Z-pos.Z)
local block=workspace:Raycast(pos+Vector3.new(0,2,0),r.Position-pos-Vector3.new(0,2,0),params)
if d.Magnitude<=w.radius*.85 and(who==p or not block or block.Instance:IsDescendantOf(m))then
if who==p then R.damagePlayer(p,h,5,pos)
elseif who then if Atelier.gang then Atelier.gang.strike(p,who,h,9,pos)end
elseif not who then
m:SetAttribute("LastHit",d.Magnitude>.1 and d.Unit*.4 or Vector3.new(0,0,.4))
h:TakeDamage(i==1 and w.damage or 11)if i==1 or h.Health<=0 then FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)end
if h.Health<=0 then Wanted.fallen(p,m)end
end
end
end
end
for _,v in ipairs(Players:GetPlayers())do if not parked(v)and(carAt[v]-pos).Magnitude<w.radius+2 then Atelier.hurtCar(v,3.2,p)end end
task.wait(.5)
end
end)
end
function Atelier.detonate(f,pos)
if f.done then return end
if f.force then f.done=true Force.detonate(f,pos)return end
f.done=true Atelier.air[f.id]=nil
local p,w=f.p,f.w
if not p.Parent then return end
FIREALL(armsRemote,"blast",p.UserId,pos,w.radius,f.id,f.k)
if w.fire then Atelier.blaze(p,pos,w,f.params)return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")
local h=m and m:FindFirstChildOfClass("Humanoid")
local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]then
seen[m]=true
local who=Players:GetPlayerFromCharacter(m)
local diff=r.Position-pos
local block=workspace:Raycast(pos,diff,f.params)
if diff.Magnitude<w.radius and(who==p or not block or block.Instance:IsDescendantOf(m))then
local hurt=w.damage*(1-(diff.Magnitude/w.radius)^2)
if who==p then R.damagePlayer(p,h,math.min(90,hurt*.7),pos) 
elseif who then if Atelier.gang and Atelier.gang.strike(p,who,h,hurt,pos)then FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)end
elseif not who then
m:SetAttribute("LastHit",diff/math.max(diff.Magnitude,.1))
h:TakeDamage(hurt)FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)
if h.Health<=0 then Wanted.fallen(p,m)end
end
end
end
end
for _,v in ipairs(Players:GetPlayers())do
if not parked(v)then
local d=math.max(0,(carAt[v]+Vector3.new(0,1.8,0)-pos).Magnitude-6)
if d<w.radius then Atelier.hurtCar(v,w.damage*(1-d/w.radius),p)end
end
end
end
function Atelier.report(p,id,pos)
local f=type(id)=="number"and Atelier.air[id]
if not f or f.p~=p or typeof(pos)~="Vector3"or pos~=pos then return end
local best=1e9
for t=0,math.min(7,os.clock()-f.t0+.5),.02 do best=math.min(best,(Atelier.shoot.arc(f.origin,f.v,f.w.drop,t)-pos).Magnitude)end
if best>9 or f.stop and(pos-f.origin).Magnitude>(f.stop-f.origin).Magnitude+9 then return end
Atelier.detonate(f,pos)
end
function Atelier.launch(p,c,k,w,origin,dir,params)
Atelier.serial+=1
local f={id=Atelier.serial,p=p,k=k,w=w,origin=origin,v=dir*w.arc+Vector3.new(0,(k=="grenade"or k=="molotov")and 20 or w.drop*(w.zero or 0)/w.arc/2,0),params=params,t0=os.clock()}
Atelier.air[f.id]=f
FIREALL(armsRemote,"fly",p.UserId,f.id,k,origin,f.v,w.drop)
Wanted.add(p,k=="molotov"and .7 or 1,"rocket")
BRIDGE("NYD_Shot").Event:Fire(p,origin,nil,origin+dir*6)
task.spawn(function()
local at,way,t=origin,0,0
while t<6.5 and way<w.range and not f.done do
task.wait(.033)t=os.clock()-f.t0
local to=Atelier.shoot.arc(origin,f.v,w.drop,t)local d=to-at
local hit=d.Magnitude>.01 and workspace:Raycast(at,d,params)
local contact=Force.rocket(p,k,at,hit and hit.Position or to)
if contact then Atelier.detonate(f,contact)return end
way+=d.Magnitude
if hit then at=hit.Position+hit.Normal*.16 break end
at=to
end
if f.done then return end
f.stop=at
task.wait(.45) 
Atelier.detonate(f,at)
end)
end
Atelier.armour=require(store:WaitForChild("Armour")).server({rootOf=rootOf,carAt=carAt,motor=Atelier.driven,launch=Atelier.launch})
Force.start(store,R,footRemote,bust,Atelier.detonate,require(script.Parent:WaitForChild("Cops")))
Force.downed=function(p,kind)Wanted.add(p,1,kind=="air"and "heli"or "armour")end
do
local ok,err=pcall(function()
for k,w in pairs(WEAPONS)do if not w.melee and not w.pass then require(store:WaitForChild("Guards")).TITLE[k]=w.title end end
Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick,say=function(p,text)FIRE(footRemote,p,"note",text)end,
against=function(p)local k=Atelier.gang and Atelier.gang.last[p]return k and os.clock()-k.t<15 and k.p.Parent and k.p or nil end})
Atelier.convoy=require(store:WaitForChild("Convoy")).server({R=R,store=store,players=Players,Guards=Atelier.guards,teller=require(script.Parent:WaitForChild("Teller")),
wallet=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.heist=require(store:WaitForChild("Heist")).server({R=R,store=store,players=Players,profile=profile,Force=Force,tide=require(script.Parent:WaitForChild("Teller")).door,
json=function(t)return HttpService:JSONEncode(t)end,mark=Atelier.changed,spend=function(p,sum)return Economy.spend(p,sum,"black_market")end,
add=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.liberty=require(store:WaitForChild("Liberty")).server({R=R,store=store,players=Players,Guards=Atelier.guards})
Atelier.gang=require(store:WaitForChild("Gang")).server({R=R,store=store,players=function()return Players:GetPlayers()end,profile=profile,Economy=Economy,Guards=Atelier.guards,place=Atelier.guards.place,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,wanted=function(p,n,why)Wanted.add(p,n,why)end,
mates=function(p,q)local ride=Atelier.ride return ride~=nil and(ride.driver(p)==q or ride.driver(q)==p)end,hurt=function(p,h,damage,from)R.damagePlayer(p,h,damage,from)end,
event=function(p,kind)if Atelier.career then pcall(Atelier.career.event,p,kind)end end})
end)
if not ok then warn("[NYD] guards: "..tostring(err))end
end
Atelier.lastKind,Atelier.lastShot=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.bloom,Atelier.asked=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.shoot=require(store:WaitForChild("Arms"))
task.spawn(function() 
while true do task.wait(1.5)for _,p in ipairs(Players:GetPlayers())do local pr=profile[p]if pr and not pr.armsSent then pr.armsSent=true local n=type(pr.life)=="table"and pr.life.arms if type(n)=="number"then p:SetAttribute("ArmsPrefs",n)end end end end
end)
SRV(armsRemote):Connect(function(p,op,origin,direction,ads,requestTool,target,offset)
if op=="prefs"or op=="stance"then
local a=Atelier.asked[p]or{}Atelier.asked[p]=a
if os.clock()-(a[op]or -9)<(op=="prefs"and .9 or .12)then if op=="prefs"or origin==true then return end end
a[op]=os.clock()
if op=="stance"then p:SetAttribute("Crouch",origin==true and p:GetAttribute("OnFoot")==true and true or nil)
elseif type(origin)=="number"and origin%1==0 and origin>=1100 and origin<=5513 then
local pr=profile[p]if not pr then return end
pr.life=type(pr.life)=="table"and pr.life or{}pr.life.arms=origin pr.rev=(pr.rev or 0)+1 dirty[p]=true p:SetAttribute("ArmsPrefs",origin)
end
return
end
if op=="boom"then Atelier.report(p,origin,direction)return end
if op=="carhit"then Atelier.carHit(p,origin,direction,ads,requestTool)return end
if op=="copcar"then 
Atelier.copcar=Atelier.copcar or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.copcar[p]or -9)>.7 then Atelier.copcar[p]=os.clock()Wanted.add(p,1,"police_car")end
return
end
if op~="fire"and op~="reload"then return end
local c=p.Character
local root,h=rootOf(p)
local tool=c and c:FindFirstChildWhichIsA("Tool")
local k=tool and tool:GetAttribute("Kind")
if not(root and h and WEAPONS[k]and profile[p]and h.Health>0 and p:GetAttribute("OnFoot"))then return end
if tool~=requestTool or not(k=="pistol"or profile[p].owned[k]or profile[p].found and profile[p].found[k])then return end
if op=="reload"then
if p:GetAttribute("InStore")then return end
local pr=profile[p]
if(pr.lastRequest or -9)+.2<os.clock()then pr.lastRequest=os.clock()Atelier.reload(p,tool)end
return
end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or typeof(origin)~="Vector3"or typeof(direction)~="Vector3"then return end
local host=Atelier.ride and Atelier.ride.driver(p)or nil 
local reach=10 if host then reach=26+math.min(150,(root.AssemblyLinearVelocity.Magnitude)*.6)end
if not((origin-root.Position).Magnitude<=reach and direction.Magnitude>=.5 and direction.Magnitude<2)then return end
local now=workspace:GetServerTimeNow()
if Atelier.lastKind[p]~=k and now-(Atelier.lastShot[p]or 0)>.2 then shotAt[p]=math.min(shotAt[p]or 0,now)end
if now<(shotAt[p]or 0)-math.min(.11,WEAPONS[k].rate*.8)then return end
local spec=Atelier.tune(profile[p],k)
if not Atelier.use(p,tool,k,spec,now)then return end
Atelier.lastKind[p]=k Atelier.lastShot[p]=now
local gap=now-(shotAt[p]or 0)shotAt[p]=math.max(now,shotAt[p]or 0)+spec.rate
if spec.melee then
local look=Vector3.new(direction.X,0,direction.Z)
look=look.Magnitude>.01 and look.Unit or root.CFrame.LookVector
local checked,ray={},RaycastParams.new()ray.FilterDescendantsInstances={c}
for _,piece in ipairs(workspace:GetPartBoundsInRadius(root.Position,spec.range+2))do
local model=piece:FindFirstAncestorOfClass("Model")
local m=model and model:FindFirstChildOfClass("Humanoid")
if not m or checked[m]then continue end
checked[m]=true
if m:IsA("Humanoid")and m.Health>0 and m.Parent~=c then
local who=Players:GetPlayerFromCharacter(m.Parent)
local r=m.Parent:FindFirstChild("HumanoidRootPart")
if r then
local d=r.Position-root.Position
local wall=workspace:Raycast(root.Position,d,ray) 
if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and(not wall or wall.Instance:IsDescendantOf(m.Parent))then
if who then if Atelier.gang and Atelier.gang.strike(p,who,m,spec.damage,root.Position)then FIREALL(armsRemote,"melee",p.UserId,r.Position,m.Health<=0)end continue end
m.Parent:SetAttribute("LastHit",look*.8)
m:TakeDamage(spec.damage)
if spec.damage>=25 then m:ChangeState(Enum.HumanoidStateType.FallingDown)end
if m.Health<=0 then Wanted.fallen(p,m.Parent)end
FIREALL(armsRemote,"melee",p.UserId,r.Position,m.Health<=0)
end
end
end
end
return
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances={c}params:AddToFilter(R.glass)
local base=direction.Unit
local eye=host and origin or root.Position+Vector3.new(0,1.45,0)
local occluded=not host and workspace:Raycast(eye,origin-eye,params)
if occluded then origin=eye end
if spec.arc then Atelier.launch(p,c,k,spec,origin,base,params)return end
if typeof(target)=="Instance"and target:IsA("BasePart")and target.Name=="HumanoidRootPart"and typeof(offset)=="Vector3"and offset.Magnitude<4.5 and target:IsDescendantOf(workspace)then
local m=target.Parent local th=m and m:FindFirstChildOfClass("Humanoid")
local want=target.Position+offset-origin local along=want:Dot(base)
if th and th.Health>0 and along>0 and want.Magnitude<=spec.range
and(want-base*along).Magnitude<=1.2+math.min(target.AssemblyLinearVelocity.Magnitude,24)*.3 then base=want.Unit end
end
local bloom=Atelier.shoot.bloom(Atelier.bloom[p],math.max(0,gap+spec.rate),0)Atelier.bloom[p]=Atelier.shoot.bloom(bloom,0,1)
local vel=root.AssemblyLinearVelocity
spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,host and 7 or Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip,spec.sharp,spec.rest,spec.hipk)
local rng=Random.new()
local batch={}
local last={t=os.clock(),origin=origin,dirs={},left=spec.pellets,k=k,w=spec}Atelier.shots[p]=last
for i=1,spec.pellets do
local dir=base
if spec.spread>0 then
dir=(base+Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*spec.spread).Unit
end
last.dirs[i]=dir
local result,hitPos=Atelier.shoot.cast(origin,dir,spec.range,spec.speed or 3000,spec.zero or 0,params)
local part=result and result.Instance
local struck=false
if part then
local model=part:FindFirstAncestorOfClass("Model")
local victim=model and model:FindFirstChildOfClass("Humanoid")
if victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)and spec.taser then
struck=1
victim.PlatformStand=true
local expires=os.clock()+4
model:SetAttribute("Tased",expires)
task.delay(4,function()
if victim.Parent and model:GetAttribute("Tased")==expires then
victim.PlatformStand=false model:SetAttribute("Tased",nil)
end
end)
if model:GetAttribute("Police")then Wanted.add(p,1,"taser")end
elseif victim and victim.Health>0 and Players:GetPlayerFromCharacter(model)then 
local head=part.Name=="Head"
if not spec.taser and Atelier.gang and Atelier.gang.strike(p,Players:GetPlayerFromCharacter(model),victim,spec.damage*(head and 1.8 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude),origin)then struck=victim.Health<=0 and(head and 4 or 3)or head and 2 or 1 end
elseif victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)then
local head=part.Name=="Head"
model:SetAttribute("LastHit",dir*(spec.pellets>1 and .7 or 1))
victim:TakeDamage(spec.damage*(head and 2.6 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude))
struck=victim.Health<=0 and(head and 4 or 3)or head and 2 or 1
if victim.Health<=0 then Wanted.fallen(p,model)end
end
end
batch[i]={hitPos,part~=nil,struck,math.floor(spec.damage/30*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude)*100+.5)/100}
if i==1 then
Wanted.add(p,stars(p)==0 and 1 or .07,"shots")
BRIDGE("NYD_Shot").Event:Fire(p,origin,part,hitPos)
end
end
if spec.taser then
local first=batch[1]
FIREALL(armsRemote,"taser",p.UserId,origin,first[1],first[2],first[3])
else
FIREALL(armsRemote,"volley",p.UserId,origin,batch,tool:GetAttribute("Suppressed")==true,tool:GetAttribute("Kind"))
end
end)
function Cops.deploy(p,at,yaw)
if stars(p)<1 then return end
local target=p:GetAttribute("OnFoot")and(rootOf(p))and rootOf(p).Position or carAt[p]
if not target or not((at-target).Magnitude<=170)then return end
p:SetAttribute("PatrolYaw",type(yaw)=="number"and yaw==yaw and math.abs(yaw)<100 and yaw or nil)
p:SetAttribute("PatrolAt",at)
p:SetAttribute("PatrolTime",workspace:GetServerTimeNow())
end
function Cops.runover(p,model)
local car=carAt[p]
local patrol=workspace:FindFirstChild("MidtownPatrol")
if not car or not patrol or not model:IsDescendantOf(patrol)or p:GetAttribute("OnFoot")then return end
local h=model:FindFirstChildOfClass("Humanoid")
local root=model:FindFirstChild("HumanoidRootPart")
if h and root and h.Health>0 and(root.Position-car).Magnitude<18 then
h:TakeDamage(100)
Wanted.add(p,1,"runover")
end
end
do
local ok,err=pcall(function()
local A=Atelier.auctionModule
if not A then return end
local function ready()return Atelier.motors.sourceReady(Atelier.sourceCars[A.ID])end
Atelier.auction=A.server({Motors=Atelier.motors,profile=profile,store=store,rootOf=rootOf,stars=stars,
players=function()return Players:GetPlayers()end,
note=function(p,msg)FIRE(footRemote,p,"note",msg)end,
settle=function(p,token,amount)
return A.commitWallet({profile=profile,wallets=wallets,dirty=dirty,jobId=game.JobId,ready=ready,
now=os.time,sleep=task.wait,active=function(q)return q.Parent~=nil and not leaving[q.UserId]end,
publish=publish,temporary=function(q)if q.Parent then q:SetAttribute("WalletTemporary",true)end end,
readLatest=function(key)
local opts=Instance.new("DataStoreGetOptions")opts.UseCache=false
return wallets:GetAsync(key,opts)
end},p,token,amount)
end})
end)
if not ok then warn("[NYD] auction: "..tostring(err))end
ok,err=pcall(function()
Atelier.estate=require(store:WaitForChild("Estate")).server({R=R,copter=function()return Atelier.copter end,Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,profile=profile,
store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,auction=Atelier.auction,Market=require(store:WaitForChild("Market")),players=function()return Players:GetPlayers()end,
showcaseParking=function(p)return Atelier.showcaseParking[p],Atelier.showcaseIndex[p],carStamp[p]end,
hustle=function()return Atelier.hustle end,career=Atelier.career,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
place=function(p,pos,yaw)carAt[p]=pos carBearing[p]=yaw carStamp[p]=os.clock()p:SetAttribute("CarPos",pos)end,
prompt=function(part,action,object,key,hold,offset)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object or ""pr.HoldDuration=hold or .3 pr.MaxActivationDistance=7 pr.Style=Enum.ProximityPromptStyle.Custom
pr.RequiresLineOfSight=false pr.KeyboardKeyCode=key if offset then pr.UIOffset=offset end pr.Parent=part
return pr
end})
end)
if not ok then warn("[NYD] estate: "..tostring(err))end
ok,err=pcall(function()Atelier.perks=require(store:WaitForChild("Perks")).server({store=store,players=function()return Players:GetPlayers()end,profile=profile,publish=publish,
owner=function(p)return p.UserId==game.CreatorId or profile[p]~=nil and profile[p].boss==true end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
gun=function(p,k,on)local pr=profile[p]if on and not pr.owned[k]then pr.owned[k]=true local bag=p:FindFirstChild("Backpack")if bag and p.Character and p:GetAttribute("OnFoot")then pcall(Atelier.giveWeapon,p,k)end elseif not on and pr.owned[k]then pr.owned[k]=nil pr.ammo[k]=nil end end,
calls={scooter=function(p)return Atelier.copter and Atelier.copter.call(p)end,
guard=function(p)if p:GetAttribute("OnFoot")~=true then FIRE(footRemote,p,"note","ВЫЙДИТЕ ИЗ МАШИНЫ, ОХРАНА ПОДОЙДЁТ")return end
if Atelier.guards.escorted(p)then FIRE(footRemote,p,"note","ОХРАНА УЖЕ РЯДОМ")return end
local t=os.clock()Atelier.bodyAt=Atelier.bodyAt or setmetatable({},{__mode="k"})if t-(Atelier.bodyAt[p]or -999)<150 then FIRE(footRemote,p,"note","НОВАЯ СМЕНА ВЫЕДЕТ ЧЕРЕЗ "..math.ceil(150-t+Atelier.bodyAt[p]).." С")return end
Atelier.bodyAt[p]=t FIRE(footRemote,p,"note","ОХРАНА НА МЕСТЕ")return Atelier.guards.escort(p)end}})
end)
if not ok then warn("[NYD] perks: "..tostring(err))end
ok,err=pcall(function()
local Market,EstateM=require(store:WaitForChild("Market")),require(store:WaitForChild("Estate"))local yard for _,d in ipairs(R.dealers)do if d.id=="yard"then yard=EstateM.frame(R,d)end end
local hall_ local board=function()hall_=hall_ or workspace:FindFirstChild("NYDHall_yard")Market.boards(hall_,workspace:GetAttribute("NYDMarket"),Atelier.byId,EstateM.money)end
Atelier.market=Market.server({changed=board,store=store,Motors=require(store:WaitForChild("Motors")),Works=require(store:WaitForChild("Works")),Economy=Economy,PRICES=PRICES,profile=profile,publish=publish,
save=function(p)task.spawn(saveWallet,p)end,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
guest=function(p)return Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)or false end,stars=stars,rootOf=rootOf,players=function()return Players:GetPlayers()end,
share=function(p)if Atelier.estate and Atelier.estate.share then Atelier.estate.share(p)end end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
step=function(p)local at=carAt[p]if not at or not Atelier.estate then return false end local q=yard:PointToObjectSpace(at)if math.abs(q.X)>66 or q.Z<-122 or q.Z>76 then return false end
return Atelier.estate.leaveAt(p,yard*CFrame.new(Market.PAD.x-13.5,3.4,Market.PAD.z+4)*CFrame.Angles(0,math.pi,0))end})
task.spawn(function()for _=1,120 do board()if hall_ then return end task.wait(1.5)end end)
end)
if not ok then warn("[NYD] market: "..tostring(err))end
ok,err=pcall(function()require(store:WaitForChild("Radio")).server({store=store,profile=profile,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})end)
if not ok then warn("[NYD] radio: "..tostring(err))end
end
local function daily(p)
local t0=os.clock()while p.Parent and not profile[p]and os.clock()-t0<60 do task.wait(1)end 
local pr=profile[p]
if not pr then return end
local today=math.floor(os.time()/86400)
if pr.daily~=today then
pr.daily=today
Economy.add(p,2500,"daily")
task.delay(4,function()if p.Parent then FIRE(footRemote,p,"note","ЕЖЕДНЕВНЫЙ БОНУС  +$2,500")end end)
end
end
Players.PlayerAdded:Connect(function(p)task.delay(3,daily,p)end)
for _,p in ipairs(Players:GetPlayers())do task.delay(3,daily,p)end
task.spawn(function()
while true do
task.wait(300)
for _,p in ipairs(Players:GetPlayers())do
if profile[p]then
Economy.add(p,500,"paycheck")
FIRE(footRemote,p,"note","ЗАРПЛАТА ЗА 5 МИНУТ В ГОРОДЕ  +$500")
end
end
end
end)
do
local M=Enum.Material
local model=Instance.new("Model")model.Name="NYDGunStore"model.Parent=workspace
local doorCF=CFrame.new(-10287,0,1127.4)
local base=CFrame.new(-10287,40,1164) 
local function rgb(r,g,b)return Color3.fromRGB(r,g,b)end
local function part(cf,size,color,mat,o)
local p=Instance.new(o and o.class or "Part")
p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
if o then
if o.shape then p.Shape=o.shape end
if o.alpha then p.Transparency=o.alpha end
if o.ghost then p.CanCollide=false p.CanQuery=false end
end
p.Parent=model
return p
end
local function at(x,y,z)return base*CFrame.new(x,y,z)end
local function sign(p,face,text,color)
local g=Instance.new("SurfaceGui")g.Face=face g.LightInfluence=0 g.Brightness=1.8
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.TextScaled=true
t.Font=Enum.Font.GothamBlack t.Text=text t.TextColor3=color t.Parent=g
g.Parent=p
end
local function prompt(p,action,object)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object pr.HoldDuration=.3
pr.Style=Enum.ProximityPromptStyle.Custom pr.MaxActivationDistance=7 pr.RequiresLineOfSight=false pr.Parent=p
return pr
end
local function note(p,text)FIRE(footRemote,p,"note",text)end
local function move(p,cf)local root=rootOf(p)if root and not root.Anchored then root.AssemblyLinearVelocity=Vector3.zero root.CFrame=cf end end
local Rooms=require(store:WaitForChild("Rooms"))
local frontCF=doorCF*CFrame.Angles(0,math.pi,0)
Rooms.raise("front_arms",frontCF,{parent=model})Rooms.raise("room_arms",base,{parent=model})
local function spotAt(cf,name)local p=part(cf,Vector3.new(1,1,1),rgb(0,0,0),nil,{alpha=1,ghost=true})p.Name=name return p end
local door=spotAt(Rooms.mark("front_arms",frontCF,"door"),"ArmsDoor")
local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
task.spawn(function() 
local cast=game:GetService("ReplicatedStorage"):WaitForChild("NYDSellerCast",120)local src=cast and cast:WaitForChild("Seller3",60)
if not src then return end
local clerk=src:Clone()clerk.Name="Продавец"local h=clerk:FindFirstChildOfClass("Humanoid")if not h then return end
h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.MaxHealth=1e9 h.Health=1e9 clerk.HumanoidRootPart.Anchored=true
clerk:PivotTo(Rooms.mark("room_arms",base,"clerk"))clerk.Parent=model
local idle=Instance.new("Animation")idle.AnimationId="rbxassetid://507766666"local an=h:FindFirstChildOfClass("Animator")or Instance.new("Animator",h)
local ok,tr=pcall(an.LoadAnimation,an,idle)if ok then tr.Looped=true tr:Play()end
end)
local function waitShelf()
local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local t0=os.clock()
while f and not f:GetAttribute("Ready")and os.clock()-t0<90 do task.wait(1)end
end
task.spawn(function()
waitShelf()
for _,p in ipairs(Players:GetPlayers())do
for _,holder in ipairs({p:FindFirstChild("Backpack"),p.Character})do
if holder then for _,t in ipairs(holder:GetChildren())do
if t:IsA("Tool")and t:GetAttribute("Kind")and not t:GetAttribute("Real")then
local kind=t:GetAttribute("Kind")
if WEAPONS[kind]then
local replacement=gun(kind,p)
if replacement:GetAttribute("Real")and p:FindFirstChild("Backpack")then
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local held=holder==p.Character
t:Destroy()replacement.Parent=p.Backpack
if held and human and human.Health>0 then human:EquipTool(replacement)end
else replacement:Destroy()end
end
end
end end
end
end
end)
local terminal=spotAt(Rooms.mark("room_arms",base,"terminal"),"ArmsTerminal")
local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")cat.MaxActivationDistance=16 cat.HoldDuration=0
TRIG(cat):Connect(function(p)if p:GetAttribute("InStore")then FIRE(armsRemote,p,"catalog")end end)
local inner=spotAt(Rooms.mark("room_arms",base,"out"),"ArmsOut")
local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
TRIG(enter):Connect(function(p)
if not p:GetAttribute("OnFoot")then return end
local root=rootOf(p)
if not root or(root.Position-door.Position).Magnitude>14 then return end
if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if human then human:UnequipTools()end
p:SetAttribute("Room","arms")p:SetAttribute("InStore",true)
move(p,Rooms.mark("room_arms",base,"in"))
end)
TRIG(leave):Connect(function(p)
if not p:GetAttribute("InStore")then return end
p:SetAttribute("InStore",false)
move(p,doorCF*CFrame.new(0,3.5,-5))
end)
end
do
local ok,NY=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Midtown"))end)
local okR,Reg=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Region"))end)
if ok and okR and NY and NY.patrolLots then
local roofs=Instance.new("Folder")roofs.Name="NYDRoofs"roofs.Parent=workspace
local list=NY.roofs(Reg)
local function make(L)
L.h+=1.17
local door=Instance.new("Part")
door.Anchored=true door.Size=Vector3.new(4.6,8,.3)door.Color=Color3.fromRGB(60,64,70)door.Material=Enum.Material.DiamondPlate
door.CFrame=L.t*CFrame.new(L.w/2-7,4,-6.2)door.Parent=roofs
local recess=Instance.new("Part")
recess.Size=Vector3.new(5.3,8.35,6.1)recess.Material=Enum.Material.Concrete
recess.Color=Color3.fromRGB(90,95,101)recess.Anchored=true
recess.CFrame=door.CFrame*CFrame.new(0,.14,3.2)recess.Parent=roofs
local sign=Instance.new("SurfaceGui")sign.Face=Enum.NormalId.Front sign.LightInfluence=1
local t=Instance.new("TextLabel")t.Position=UDim2.fromScale(.24,.2)t.Size=UDim2.fromScale(.52,.075)t.BackgroundColor3=Color3.fromRGB(176,140,82)t.TextScaled=true
t.Font=Enum.Font.GothamBold t.TextColor3=Color3.fromRGB(38,30,20)t.Text="НА КРЫШУ"t.Parent=sign sign.Parent=door
local up=Instance.new("ProximityPrompt")up.ActionText="Подняться на крышу"up.ObjectText="Служебная лестница"
up.Style=Enum.ProximityPromptStyle.Custom up.HoldDuration=.4 up.MaxActivationDistance=6 up.RequiresLineOfSight=false up.Parent=door
local slab=Instance.new("Part")
slab.Name="RoofDeck"slab.Size=Vector3.new(L.w,.35,L.d)
slab.Material=Enum.Material.Concrete slab.Color=Color3.fromRGB(105,107,115)
slab.Anchored=true slab.CFrame=L.t*CFrame.new(0,L.h-.14,L.d/2)slab.Parent=roofs
local hut=Instance.new("Part")
hut.Anchored=true hut.Size=Vector3.new(7,8,6)hut.Color=Color3.fromRGB(150,146,138)hut.Material=Enum.Material.Concrete
hut.CFrame=L.t*CFrame.new(L.w/2-9,L.h+4,8)hut.Parent=roofs
local exit=Instance.new("Part")
exit.Anchored=true exit.Size=Vector3.new(3.4,6.4,.2)exit.Color=Color3.fromRGB(60,64,70)exit.Material=Enum.Material.DiamondPlate
exit.CFrame=hut.CFrame*CFrame.new(0,-.8,-3.1)exit.Parent=roofs
local down=Instance.new("ProximityPrompt")down.ActionText="Спуститься"down.ObjectText="Служебная лестница"
down.Style=Enum.ProximityPromptStyle.Custom down.HoldDuration=.3 down.MaxActivationDistance=6 down.RequiresLineOfSight=false down.Parent=exit
for _,e in ipairs({{0,L.d,L.w,.6},{0,0,L.w,.6},{-L.w/2,L.d/2,.6,L.d},{L.w/2,L.d/2,.6,L.d}})do
local wall=Instance.new("Part")wall.Anchored=true wall.Size=Vector3.new(e[3],2.2,e[4])
wall.Color=Color3.fromRGB(120,116,110)wall.Material=Enum.Material.Concrete
wall.CFrame=L.t*CFrame.new(0,L.h+1.1,e[2])wall.Parent=roofs
end
TRIG(up):Connect(function(p)
local root=rootOf(p)
if not p:GetAttribute("OnFoot")or not root or(root.Position-door.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=hut.CFrame*CFrame.new(0,0,-6.5)*CFrame.Angles(0,math.pi,0)
end)
TRIG(down):Connect(function(p)
local root=rootOf(p)
if not root or(root.Position-exit.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=door.CFrame*CFrame.new(0,0,-3.6)*CFrame.Angles(0,math.pi,0)
end)
end
for k=1,math.min(28,#list)do pcall(make,list[k])end
end
end
_G.NYDWeapons=WEAPONS
do
local A=Atelier
local aid={{id="vest",title="Лёгкая защита • 50",price=280,armor=50},{id="armor",title="Бронежилет • 100",price=500,armor=100},{id="medkit",title="Аптечка",price=150}}
local function location(p)
local r,h=rootOf(p)
if not r or not h or h.Health<=0 or not p:GetAttribute("OnFoot")then return end
if p:GetAttribute("InStore")and(r.Position-Vector3.new(-10287,43.4,1161)).Magnitude<=18 then return "arms",h end
local dark=A.heist and A.heist.at if dark and(r.Position-dark).Magnitude<=26 then return "black",h end 
end
local function pack(pr,k,w,full)
local r=A.rounds(pr,k,w)
local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
return n,n*w.cost
end
local function owns(pr,k)return k=="pistol"or pr.owned[k]==true end
local function sells(mode,k,pr)if WEAPONS[k].pass then return mode=="black"and pr~=nil and pr.owned[k]==true end return(mode=="black")==(WEAPONS[k].black==true)end 
function _G.NYDCatalog(p)
local pr=profile[p]local mode=location(p)
if not mode or not pr then return end
local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor")or 0}
for _,a in ipairs(mode=="black"and{}or aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
if not sells(mode,k,pr)then continue end
local w=A.tune(pr,k)
local e={id=k,title=w.title,price=w.price or 0,owned=owns(pr,k),mods={},damage=w.damage,mag=w.mag,rate=w.rate,reload=w.reload,
range=w.range,kick=w.kick,spread=w.spread,pellets=w.pellets,shells=w.shells,group=w.arc and "Спецсерия"or w.melee and "Ближний бой"or w.auto and "Автоматическое"or "Оружие"}
e.kind=k e.base=table.clone(WEAPONS[k])e.boss=pr.boss
if not w.melee then local f=A.fitOf(pr,k)e.fit=A.Guns.pack(A.Guns.clean(k,f.on))e.own={}for id in pairs(f.own)do e.own[#e.own+1]=id end end
table.insert(out.items,e)
if w.melee or not e.owned then continue end
local r=A.rounds(pr,k,w)
e.clip=r.clip e.stock=r.stock e.limit=w.limit
for _,full in ipairs({false,true})do
local n,price=pack(pr,k,w,full)
if n>0 and(not full or n>w.pack)then
table.insert(e.mods,{id=(full and "fill_"or "pack_")..k,title=(full and "До полного запаса"or "Упаковка").."  +"..n,price=price,desc="Запас "..r.stock.." / "..w.limit})
end
end
end
return out
end
local function buy(p,pr,id)
if pr.owned[id]then return true end
if not Economy.spend(p,PRICES[id],id)then return false end
pr.owned[id]=true publish(p)return true
end
local function toolFor(p,k)
for _,holder in ipairs({p.Character,p:FindFirstChild("Backpack")})do
for _,t in ipairs(holder:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==k then return t end end
end
end
function _G.NYDArmsBuy(p,id)
local mode,h=location(p)local pr=profile[p]
if not mode or not pr or#id>48 then return "away"end
if os.clock()<(pr.debounce or 0)then return "wait"end
pr.debounce=os.clock()+.18
for _,a in ipairs(mode=="black"and{}or aid)do
if id==a.id then
local current=p:GetAttribute("Armor")or 0
if(a.armor and current>=a.armor)or(not a.armor and h.Health>=100)then return "full"end
if not Economy.spend(p,a.price,id)then return "cash"end
if a.armor then p:SetAttribute("Armor",a.armor)
else h.Health=100 end
return true
end
end
local op,k=id:match("^(%a+)_(%w+)$")
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)and sells(mode,k,pr)then
local w=A.tune(pr,k)local n,cost=pack(pr,k,w,op=="fill")
if n<1 then return "full"end
if not Economy.spend(p,cost,id)then return "cash"end
local r=A.rounds(pr,k,w)r.stock+=n
local t=toolFor(p,k)if t then A.sync(t,r)end
return true
end
local kind,slot,part=id:match("^fit_(%w+)_(%w+)_(%w+)$")
if kind then 
if not WEAPONS[kind]or WEAPONS[kind].melee or not sells(mode,kind)then return "error"end
if not owns(pr,kind)then return "gun"end
local f=A.fitOf(pr,kind)
if part=="none"then f.on[slot]=nil
else
if not A.Guns.fits(kind,slot,part)then return "error"end
if not f.own[part]and not pr.boss then
if not Economy.spend(p,A.Guns.price(kind,part),id)then return "cash"end
f.own[part]=true
end
f.on[slot]=part
end
A.changed(p,pr)
local t=toolFor(p,kind)
if t then t:Destroy()end
A.rounds(pr,kind,A.tune(pr,kind))
giveWeapon(p,kind)
return true
elseif WEAPONS[id]and sells(mode,id)then
if not owns(pr,id)and not buy(p,pr,id)then return "cash"end
giveWeapon(p,id)return true
end
return "error"
end
end
require(store:WaitForChild("Airport")).server(R)
Atelier.copter=require(store:WaitForChild("Copter")).server({R=R,store=store,profile=profile,dirty=dirty,Economy=Economy,saveWallet=saveWallet,rootOf=rootOf,stars=stars,bust=bust,
down=function(p,id)if Atelier.estate then Atelier.estate.fromRoof(p,id)end end})

HOOK({copter=Atelier.copter,liberty=Atelier.liberty,convoy=Atelier.convoy,heist=Atelier.heist,guards=Atelier.guards,pick=Atelier.pick,force=Force,giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS,loadWallet=loadWallet,saveWallet=saveWallet,dirty=dirty,job=game.JobId,career=Atelier.career,auction=Atelier.auction,economy=Economy,boutique=Boutique,estate=Atelier.estate,atelier=Atelier})
end,function(e) return debug.traceback(tostring(e),2) end) end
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
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()if PART and PART.ride84 then return allTestPlayers()end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 or PART.ride84 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
return Players:GetPlayerByUserId(id)
end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
if n=="Players"then return PlayersMock elseif n=="UserInputService"then return Input elseif n=="RunService"then return Run elseif n=="ReplicatedStorage"then return RSMock
elseif n=="GuiService"then return setmetatable({GetGuiInset=function()return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function()return function()end end})
elseif n=="StarterGui"or n=="ContextActionService"or n=="ContentProvider"or n=="HapticService"then return quiet
elseif n=="ScriptContext"then return{Error=signal()}end
return REAL:GetService(n)end})
if not workspace.CurrentCamera then local c=Instance.new("Camera")c.Parent=workspace pcall(function()workspace.CurrentCamera=c end)end
local VIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
local c=workspace.CurrentCamera
if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k)if k=="ViewportSize"then return VIEW end local v=c[k]if type(v)=="function"then return function(_,...)return v(c,...)end end return v end,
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
module("Dents").install(G) 
local Shell=module("Shell")
G.auto=input.TouchEnabled and 2 or 3
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.motion=1 
G.automatic=true
G.autoBudget={}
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
local code=(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.motion or 1)*1000+G.distance*100+G.density*10+G.range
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
G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
local R=module("Region")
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
local light=module("Skies").new(G,player)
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
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f)end)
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
local cameraMode=1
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
if spec.police and G.badge then G.safe("police rig",G.badge)end 
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then rig.workshopRecords=G.workshopCapture rig.workshopID=spec.id end
rig.low=G.lowerBy(G.mods)
rig:place(car)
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
pr.Name="EnterCar"pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть"pr.ObjectText="Ваша машина"pr.HoldDuration=.25
pr.MaxActivationDistance=12 pr.RequiresLineOfSight=false pr.Enabled=false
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
fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(.25,1.05),NumberSequenceKeypoint.new(1,.15)})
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
glow.Color=G.color(0xFF8A2A)glow.Range=10 glow.Brightness=0 glow.Parent=at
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
cashLabel.BackgroundColor3=Color3.fromRGB(18,24,32)cashLabel.BackgroundTransparency=.25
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
local function layout()
local cam=CAM()
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local s=math.min(vp.X/1280,vp.Y/720)
small=vp.Y<600
if small then
holder.AnchorPoint=Vector2.new(.5,0)holder.Position=UDim2.new(.5,0,0,54)
uiScale.Scale=math.clamp(vp.Y/560,.6,1)car.Visible=false list.Position=UDim2.fromOffset(2,0)maxRows=4
else
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,314)
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-314-8)/(21*uiScale.Scale)),0,8)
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
for i,r in ipairs(rows)do
local e=i<=maxRows and out[i]or nil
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
ui:message(tip[2],4,now)
end
end)
end
drag=nil
end
local function recover()
local fr=root:FindFirstChild("Foot")if fr then fr:FireServer("repair")end
local point
if cameraMode==4 then cameraMode=1 end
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
elseif key=="tune"then G.tune=not G.tune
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
if G.career and G.career.locked(want)then ui:message("ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..G.career.locked(want),2.4,now)return end
paint=want
spawn()
elseif key=="traffic"then flow.enabled=not flow.enabled end
elseif key=="stats"then ui:meter()
elseif key=="garage"then if trial.bench or not G.estate then toGarage()else G.estate.home()end
elseif key=="music"then if G.radio then G.radio.toggle()end
elseif key=="settings"then if G.estate then G.estate.settings()end
elseif key=="hop"then if spec.cannon then if G.cannon then G.cannon.fire()end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
elseif key=="map"then if G.openMap then G.openMap()end
elseif key=="lamps"then
G.lampChoice=not headlamps()
ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ"or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
elseif key=="view"or key=="inspect"then
cameraMode=key=="inspect"and(cameraMode==4 and 1 or 4)or cameraMode%5+1
orbit,zoom,elevation=-.8,25,6.1
setMode()
ui:message(({"ПОГОНЯ","ПАНОРАМА","САЛОН","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.09,now)
elseif key=="reset"then recover()end
refresh()
end
local function canOrbit()
return ready and not garage and not visiting and cameraMode<=2 and not player:GetAttribute("OnFoot")
and not G.photoOn and not G.limbo and not G.purchase and not(G.rise and G.rise.playing)and ui:cameraAvailable()
and not(G.career and G.career.isOpen())and not(G.radio and G.radio.isOpen())
and not(G.life and G.life.isOpen())and not(G.estate and G.estate.panel)
end
input.InputBegan:Connect(function(io,processed)
if processed or not ready or player:GetAttribute("OnFoot")or G.photoOn then return end
local k=io.KeyCode
down[k]=true
local key=(garage and inMenu or keyboard)[k]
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
if not(garage and G.studio)and cameraMode~=3 and cameraMode~=5 and R.space then
local from=cf*V(0,3.8,0)
pos=R.space.clip(from,pos)
local free=garage and 1 or flow:sight(from,pos,v,G.patrols and G.patrols())
G.viewFree=G.viewFree or 1
G.viewFree+=(free-G.viewFree)*(1-math.exp(-dt*(free<G.viewFree and 9 or 2.2)))
if G.viewFree<.985 then pos=from:Lerp(pos,G.viewFree)end
end
camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
camera.Focus=C(target)
camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}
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
local s=Instance.new("UIStroke")s.Color=accent or Color3.fromRGB(255,255,255)s.Transparency=.55 s.Thickness=2
s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
local g=Instance.new("UIGradient")g.Rotation=90
g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180))g.Parent=b
if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)end
return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))
exitButton.AnchorPoint=Vector2.new(1,0)exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0)carLabel.Position=UDim2.new(1,-16,0,104)carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text=""carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30)soundLabel.Size=UDim2.fromOffset(420,20)soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text=""soundLabel.Parent=hud
local versionTag=soundLabel:Clone()versionTag.Position=UDim2.new(0,8,1,-24)versionTag.TextSize=11 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R91"versionTag.Parent=hud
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
module("Boom").client({G=G,camera=function()return camera end,sound=function(...)if street.oneShot then street.oneShot(...)end end,ignore=function()return{player.Character or vehicles,vehicles,scene}end}) 
local arms=module("Arms").client({Guns=Guns,G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
character=character,camera=function()return camera end,car=function()return Vector3.new(v.x,v.y,v.z)end})
G.arms=arms
function G.ownBoom(at)
if not rig or not car then return end
local body=car
v.speed=0 G.blown={t=os.clock(),seed=math.random(),car=car}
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
local y=(vert and 288 or math.max(61/f,77)+97)*f-inset
if ui.hopOn and not vert then 
exitButton.Size=UDim2.fromOffset(math.floor(math.min(150,124*f)),math.floor(math.max(30,39*f)))y+=2*f
end
local right=22*f
if not on and not vert and input.TouchEnabled then
local room=vp.Y-451*f-(y+inset)-3
if room<exitButton.Size.Y.Offset then
if room>=30 then exitButton.Size=UDim2.fromOffset(exitButton.Size.X.Offset,math.floor(room))
else right=345*f end
end
end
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
table.clear(down)flow.protect=flow.time+1.2 setMode()
end
end
local function footAction()
if street.ride then G.ride.leave()
elseif street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then footRemote:FireServer("exit")end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40)))street.dropButton.AnchorPoint=Vector2.new(1,0)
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
index=i paint=Motors[i].color or 1 G.homeIndex=i
G.stolen=nil
if G.estate then paint,G.rims=G.estate.look(Motors[i].id)end
if G.leaveStudio then G.leaveStudio()end
G.limbo=false
spawn()
place({x=at.X,y=0,z=at.Z,yaw=type(turn)=="number"and turn or math.pi/2})
trial={active=false,gates={},next=1,elapsed=0}
flow.protect=flow.time+3
if type(turn)~="number"then task.delay(.4,function()footRemote:FireServer("hijack",at)end)end
motion.sweep()
if G.estate then G.estate.veil(false)end
ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)
end
return
end
if op=="busted"then
setFoot(false)
street.clearCops()
local text=kind=="blown"and G.blownText(turn)or(kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0)
local lost=type(gone)=="table"and#gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and#gone.." ШТ."or table.concat(gone,", "))or nil
if lost then task.delay(4.4,function()ui:message(lost,5,now)end)end
if G.estate then G.estate.veil(true,lost and text.."\n"..lost or text)task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(text,4,now)
end
end)
end
function G.blownText(who)return(type(who)=="string"and who~=""and "ВАШУ МАШИНУ ВЗОРВАЛ "..who or "ВАША МАШИНА ВЗОРВАЛАСЬ").."   •   ОНА СНОВА В ПАРКИНГЕ"end
player:GetAttributeChangedSignal("OnFoot"):Connect(function()setFoot(player:GetAttribute("OnFoot")==true)end)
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
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly and not s.cabin then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.onKnock=function(at,power,kind,slip)
local d=(at-camera.CFrame.Position).Magnitude
if d>420 then return end
mix:knock(at,power,kind)
if kind=="r"and d<220 then effects:ground(at,power*26,slip or 0)end
end
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end})end 
G.patrols=function()return street.cops end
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
index=pick
G.stolen=true G.rims=1
local nearest=math.huge
local actual=G.color(obj:GetAttribute("TrafficPaint")or palette[Motors[pick].color])
for i,hex in ipairs(palette)do
if i>12 then break end
local col=G.color(hex)
local d=(col.R-actual.R)^2+(col.G-actual.G)^2+(col.B-actual.B)^2
if d<nearest then nearest=d paint=i end
end
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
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
flow.onPick=function(p,obj)
local _,hrp=character()
if not street.on or street.menu or not hrp or not G.lock then return end
local pick=G.kindOf(obj,1)local m=Motors[pick]
local x,y,z=flow:bay(p)
if(hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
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
if not garage then chase.tick(dt,v,tx,tz,onFoot,clamp(player:GetAttribute("Wanted")or 0,0,5),now)elseif#street.cops>0 then chase.clear()end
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
do
local told={}
local function why(e)return debug.traceback(tostring(e),2)end
function G.safe(name,f,...)
local r=table.pack(xpcall(f,why,...))
if r[1]then return table.unpack(r,2,r.n)end
local k=name..tostring(r[2]):sub(1,90)
if not told[k]then told[k]=true warn("[NYD] "..name.." failed:",tostring(r[2]):sub(1,600))end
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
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
if hrp and os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(hrp.Position.X,hrp.Position.Z,false)
end
mix.away=(G.limbo or not hrp)and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
local s_,v_ if street.ride then s_,v_=G.ride.engine(math.min(delta,.1),v)end
pcall(mix.tick,mix,s_ or spec,v_ or v,delta,cameraMode==3 and not s_,s_==nil)
mix.away=nil
motion.tick(math.min(delta,.06),false,v,rig,nil)
light.rainTick(camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach")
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
if q~=G.quality then G.quality=q flow.quality=q prefs()end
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
if G.hold then gas,turn,lock=0,0,true end
v.mass=spec.mass or 1550 v.ramp=spec.ramp==true
v.dims=rig.skin and rig.skin.meta and rig.skin.meta.dims or nil
if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=1 setMode()end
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
if now>=nextDetail then local lead=math.clamp(v.speed,0,330)*.7 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead)nextDetail=now+.117 end
end
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if garage and not G.studio and now>=nextDetail then show(v.x,v.z)nextDetail=now+.16 end
local near,contact=0,false
if not(garage and G.studio)then near,contact=G.safe("traffic",flow.update,flow,v,dt,garage,D,index,palette[paint])near=near or 0 end
if not garage then
if v.serial>0 and rig.serial~=v.serial then
mix:hit(v.hit.force,v.hit)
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
if v.hop and not v.tumble then cf=D.hopped(v,cf)end 
if garage and G.studio then cf=studioFrame end
if G.works then
local was=rig.air
rig.air=G.works.frame(spec,v.speed,dt,garage)
if garage and(rig.air or was)then rig.stand=nil end
end
if G.blown then
if G.blown.car~=car then G.blown=nil
else v.speed=0 cf=cf*module("Boom").toss(os.clock()-G.blown.t,G.blown.seed,1.1)end
end
local body=rig.bodyCF
if not garage or not body or rig.stand~=v then
body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
if v.tumble or v.hop then rig.shadow:PivotTo(roadFrame)end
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
view(dt,v.tumble and cameraMode~=4 and roadFrame or cf,body)
if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not(garage and G.studio)and cameraMode~=3)end
motion.tick(dt,not garage and cameraMode<=2,v,rig,body or cf)
G.muted=mix.muted
light.rainTick(camera,garage and G.studio or adaptation>.36)
v.scrape=math.max((v.scrape or 0)-dt*1.6,(contact or v.obstacle and math.abs(v.speed)>14)and math.clamp(math.abs(v.speed)/110,0,.8)or 0)
if rig and rig.skin and rig.skin.bay then
G.bayUpdate(rig.skin.bay,v)
if not rig.leaked and not garage and math.abs(v.speed)<2 and(v.front or 0)>.45 then
rig.leaked=true
G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil"or "coolant")
end
end
local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why)end
if rig and rig.flames then
if mix.pops~=rig.seenPops then
rig.seenPops=mix.pops
if G.effects~=false then
for _,f in ipairs(rig.flames)do f.fire:Emit(9)f.glow.Brightness=8 end
rig.flameUntil=now+.08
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
if here.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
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
do local ok,res=pcall(function()return module("Copter").client({G=G,R=R,player=player,input=input,street=street,mix=mix,ui=ui,root=root,freeze=G.freeze,now=function()return now end})end)if ok then G.copter=res else warn("[NYD] helicopters: "..tostring(res))end end
do local ok,res=pcall(function()return module("Convoy").client({G=G,R=R,D=D,flow=flow,street=street,player=player,store=root,parent=scene,ui=ui,now=function()return now end})end)if ok then G.convoy=res else warn("[NYD] cash truck: "..tostring(res))end end
do local ok,res=pcall(function()return module("Rise").client({G=G,R=R,player=player,street=street,mix=mix,Motors=Motors,freeze=G.freeze})end)if ok then G.rise=res else warn("[NYD] rise: "..tostring(res))end end
do local ok,res=pcall(function()local kanzo for _,m in ipairs(Motors)do if m.id=="kanzo"then kanzo={asset=m.asset,paint=palette[m.color]}end end
return module("Story").client({G=G,R=R,player=player,street=street,flow=flow,light=light,mix=mix,kanzo=kanzo,freeze=G.freeze,done=function()local n=root:FindFirstChild("CareerNet")if n then n:FireServer("arrival")end end})end)
if ok then G.story=res else warn("[NYD] story: "..tostring(res))end end
do local ok,res=pcall(function()local wall return module("Liberty").client({G=G,R=R,player=player,street=street,parent=scene,mix=mix,store=root,car=function()return v end,cars=function()return flow.cars end,say=function(text)ui:message(text,3.4,now)end,
gateWall=function()wall=wall or workspace:FindFirstChild("LibertyGate")return wall end})end)if ok then G.liberty=res else warn("[NYD] airport gates: "..tostring(res))end end
do local ok,res=pcall(function()return module("Market").client({G=G,R=R,player=player,street=street,Motors=Motors,Estate=module("Estate"),Works=module("Works"),palette=palette,freeze=G.freeze,car=function()return v end,
garage=function()return G.estate and G.estate.garage()or{}end,look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,chime=function()mix:chime()end})end)if ok then G.market=res else warn("[NYD] market: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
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
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,function(dt)render(dt)if G.boom then G.boom.tick(math.min(dt,.1))end end)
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
local t0=os.clock()
repeat task.wait(.1)until street.on or os.clock()-t0>(ok and 22 or 1)
if not street.on and G.limbo then toGarage()end 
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
local cam=CAM()
pcall(function()
channel:FireServer("perf",{fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true})
end)
end
frames={}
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
if G.story then G.story.auto=G.story.playing or G.story.shown G.story.shown=true end 
local function status(name)local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z))end
local function shown_()local n,l=0,{}if G.estate then for k,s in pairs(G.estate.shown)do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l)return n,table.concat(l," ")end
local function shooter()
local HS=REAL:GetService("HttpService")_G.NYDINSET=58 local pics={}
local function hx(c)return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))end
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end local q,any={},false for _,p in ipairs(g.Color.Keypoints)do q[#q+1]={math.floor(p.Time*1000)/1000,hx(p.Value)}any=any or hx(p.Value)~="ffffff"end return{g.Rotation,k,any and q or nil}end
local function node(c,dy)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0)end end if#ch_>0 then n.h=ch_ end return n end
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
AR.view=function()return VIEW end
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
guard("perks91",function() 
local V=Vector3.new local X=R.origin local P=module("Perks")local pr=H.profile[me]local Co=module("Copter")
local has,down={},false local Fake={UserOwnsGamePassAsync=function(_,id,pass)if down then error("no answer")end return has[id..":"..pass]==true end}
local profile,notes,guns,called={},{},{},{}local function person(id)local at={}local p={UserId=id,Parent=true}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end profile[p]={owned={},life={}}return p end
for i,q in ipairs(P.ITEMS)do P.PASS[q.id]=900+i end
local S=P.server({players=function()return{}end,profile=profile,publish=function()end,owner=function(p)return p.UserId==1 end,service=Fake,note=function(p,t)notes[#notes+1]=t end,gun=function(p,k,on)profile[p].owned[k]=on or nil end,calls={scooter=function(p)called[#called+1]=p end}})
local boss,a=person(1),person(2)S.check(boss)for _,q in ipairs(P.ITEMS)do assert(S.has(boss,q.id),"the owner lacks "..q.id)end assert(profile[boss].owned.r91_bolide and profile[boss].owned.minigun)
S.check(a)assert(a:GetAttribute("Perks")==""and not profile[a].owned.r91_ramp)S.call(a,"scooter")assert(#called==0 and#notes==1,"called without paying")
S.bought(a,904,false)assert(not S.has(a,"ramp"))S.bought(a,904,true)assert(S.has(a,"ramp")and profile[a].owned.r91_ramp and not profile[a].owned.r91_bolide)
has["2:904"]=true has["2:902"]=true S.own[a]=nil S.check(a)assert(S.has(a,"scooter")and S.has(a,"ramp"))wait_(1.6)S.call(a,"scooter")assert(#called==1)S.call(a,"nonsense")S.call(a,5)
down=true S.own[a]=nil S.check(a)assert(profile[a].owned.r91_ramp and S.has(a,"ramp"),"Roblox did not answer and his car is gone")down=false has["2:904"]=nil S.own[a]=nil S.check(a)assert(not profile[a].owned.r91_ramp,"a pass he does not have")
for _,q in ipairs(P.ITEMS)do P.PASS[q.id]=0 end report("PERKS91 rules fine")
local K=G.perks assert(K and H.atelier.perks,"not connected")local t0=os.clock()while not H.atelier.perks.has(me,"guard")and os.clock()-t0<30 do pr.boss=true H.atelier.perks.check(me)wait_(.5)end live_(.6)
report("PERKS91 mine",player:GetAttribute("Perks"))for _,q in ipairs(P.ITEMS)do assert(K.has(q.id),q.id)if q.car then assert(pr.owned[q.car],"not in the garage "..q.car)end end
for _,m in ipairs(Motors)do if m.robux then assert(P.byId[m.robux]and P.byId[m.robux].car==m.id,"wrong name "..m.id)assert(m.auctionOnly and not m.street)end end
local shot,pics=shooter()VIEW=Vector2.new(844,390)onFoot(V(X+0,4,1500))live_(.5)
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do
VIEW=Vector2.new(q[2],q[3])live_(.3)assert(K.open(q[1]=="phone"and "minigun"or nil))live_(3)shot(q[1].."_perks")
local gui=player.PlayerGui.NYDPerks local empty={}for _,it in ipairs(P.ITEMS)do local c=gui:FindFirstChild("Card_"..it.id,true)assert(c,"no card "..it.id)if it.id~="guard"and not c.Preview:FindFirstChildOfClass("Model")then empty[#empty+1]=it.id end
for _,t in ipairs(c:GetDescendants())do if t:IsA("TextLabel")and t.Visible and t.Text~=""and not t.TextFits then error("text does not fit: "..t.Text.." "..tostring(t.AbsoluteSize).." "..tostring(t.TextBounds).." "..t.TextSize)end end end
report("PERKS91 shop",q[1],"without a picture",table.concat(empty," "))assert(#empty==0,"empty pictures")K.close()assert(not street.menu and not player.PlayerGui:FindFirstChild("NYDPerks"))live_(.2)
end
_G.DUMP=table.concat(pics,"\n")local keep=player:GetAttribute("Perks")player:SetAttribute("Perks","")VIEW=Vector2.new(844,390)K.open("bolide")live_(1)shot("phone_perks_new")K.acts.bolide()live_(.3)assert(K.note=="Скоро в продаже")K.close()player:SetAttribute("Perks",keep)
do local st=G.career.state if st then st.welcome=nil end end
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.2)G.career.open("today")live_(.8)shot(q[1].."_today91")local v_=G.career.test.view().root local a1,b1=v_:FindFirstChild("CarMarket",true),v_:FindFirstChild("Collection",true)if not(a1 and b1)then local names={}for _,x in ipairs(v_:GetDescendants())do if x:IsA("TextButton")then names[#names+1]=x.Name end end _G.DUMP=table.concat(pics,"\n")error("no buttons: "..table.concat(names," "))end local p1,s1,p2,s2=a1.AbsolutePosition,a1.AbsoluteSize,b1.AbsolutePosition,b1.AbsoluteSize assert(p1.X+s1.X<=p2.X or p2.X+s2.X<=p1.X,"on top of each other")assert(a1.TextFits and b1.TextFits,"text too long")G.career.close()end VIEW=Vector2.new(844,390)
local n=0 for _,d in ipairs(workspace:GetDescendants())do if d.Name=="NYDPerkBoard"then n+=1 assert(P.byId[d:GetAttribute("Perk")]and d:FindFirstChildOfClass("ProximityPrompt"))end end
for _,h in ipairs(G.estate and G.estate.halls or{})do for _,c in ipairs(h.cars)do if Motors[c.i].robux then n+=10 assert(not c.auction)end end end report("PERKS91 boards and cars outside",n)
do local at=H.heist.at onFoot(at+V(4,4,16))for _=1,60 do live_(.2)if G.heist.crate then break end end assert(G.heist.crate,"no case at the black market")local w=G.heist.crate:FindFirstChild("Weapon",true)local cf,s=G.heist.crate:GetBoundingBox()report("PERKS91 case",#G.heist.crate:GetDescendants(),"gun",w~=nil,string.format("%.1f %.1f %.1f",s.X,s.Y,s.Z))assert(w)end
onFoot(V(X-640+30,4,1500))local tool=hold_("minigun")live_(1)assert(tool and tool:FindFirstChild("Handle"),"no weapon in the hand")report("PERKS91 minigun parts",#tool:GetChildren(),"rounds",tool:GetAttribute("Rounds"),"rate",tool:GetAttribute("Rate"))
local r0=pr.ammo.minigun.clip local t1=os.clock()street.firing=true local turned=0 while os.clock()-t1<2 do frames(1,1/60)AR.pull()turned=math.max(turned,AR.state.turn or 0)task.wait()end street.firing=false live_(.4)local shots=r0-pr.ammo.minigun.clip report("PERKS91 minigun fired",shots,"in two seconds, barrels turn",string.format("%.0f rad/s",turned),"stars",player:GetAttribute("Wanted"))assert(shots>=18 and turned>12)
live_(1.5)assert((AR.state.turn or 0)<turned*.5,"the barrels never stop")player:SetAttribute("Wanted",0)me:SetAttribute("Wanted",0)
local Gu=H.atelier.guards onFoot(V(X-640+30,4,1500))live_(.5)local note0 K.press(P.byId.guard)for _=1,40 do live_(.2)local g=Gu.escorted(me)if g and#g.men==2 then break end end local g=Gu.escorted(me)assert(g and#g.men==2,"nobody came")
local function far()local d=0 for _,m in ipairs(g.men)do d=math.max(d,(m.r.Position-player.Character.HumanoidRootPart.Position).Magnitude)end return d end live_(1)report("PERKS91 bodyguards at",string.format("%.1f",far()),"health",g.men[1].h.Health)assert(far()<12)
player.Character:PivotTo(player.Character:GetPivot()+V(0,0,90))live_(1.5)report("PERKS91 after 90 studs",string.format("%.1f",far()))assert(far()<20,"they stay behind")
local cop=dummy(player.Character:GetPivot().Position+V(0,0,34),true)cop.Parent=workspace:FindFirstChild("MidtownPatrol")or workspace local ch_=cop:FindFirstChildOfClass("Humanoid")ch_.MaxHealth=100 ch_.Health=100 live_(2)report("PERKS91 a policeman, no stars: health",ch_.Health)assert(ch_.Health==100,"they fire at anybody")
me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)local t2=os.clock()while ch_.Health>=100 and os.clock()-t2<12 do me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)live_(.3)end report("PERKS91 with stars: health",ch_.Health,"after",string.format("%.1f s",os.clock()-t2))assert(ch_.Health<100,"they only look on")cop:Destroy()me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
player:SetAttribute("OnFoot",false)live_(1.5)assert(#g.men==0,"they run beside the car")player:SetAttribute("OnFoot",true)for _=1,20 do live_(.2)if#g.men==2 then break end end assert(#g.men==2,"they did not come back")
for _,m in ipairs(g.men)do m.h.Health=0 end for _=1,20 do live_(.2)if not Gu.escorted(me)then break end end assert(not Gu.escorted(me),"dead men on duty")
local Sc=H.copter local Kc=G.copter onFoot(V(X-640+30,4,1500))live_(1.6)K.press(P.byId.scooter)for _=1,40 do live_(.2)if(player:GetAttribute("Copter")or ""):find("skybee")then break end end local q=Co.read(player:GetAttribute("Copter"))assert(q and q.id=="skybee","the scooter did not come")local o for _=1,40 do live_(.2)o=Kc.shown[player]if o and o.u then break end end assert(o and o.u,"not drawn")
local body=player.Character.HumanoidRootPart.Position report("PERKS91 scooter at",string.format("%.1f studs, y %.1f",(V(q.x,body.Y,q.z)-body).Magnitude,q.y),"parts",#o.u.parts)assert((V(q.x,body.Y,q.z)-body).Magnitude<22)
me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)player.Character:PivotTo(CFrame.new(q.x-5,4,q.z))live_(.3)Sc.board(me)live_(.6)assert(Kc.flying and player:GetAttribute("Flying")=="skybee","cannot flee on it")local s=Kc.flying.s
local function fly(sec,x,y,l)Kc.press(x,y,l)for i=1,sec*30 do frames(1,1/30)if not Kc.flying then break end if i%3==0 then Sc.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)task.wait(.045)end end end
fly(4,0,0,1)report("PERKS91 scooter up",math.floor(s.y),"rider",o.man~=nil)assert(s.y>40,"slow to rise")assert(o.man)do local rp=o.u.cf:ToObjectSpace(o.man.HumanoidRootPart.CFrame).Position report("PERKS91 rider sits at",string.format("%.2f %.2f %.2f",rp.X,rp.Y,rp.Z))assert((rp-V(0,4.55,.55)).Magnitude<.2)end shot("phone_scooter")
fly(3,0,1,0)report("PERKS91 scooter speed",math.floor(math.sqrt(s.vx^2+s.vz^2)))me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
for _=1,40 do fly(.7,0,0,-1)if s.ground then break end end assert(s.ground,"no landing")Kc.press(0,0,0)fly(.5,0,0,0)Sc.move(me,s.x,s.y,s.z,s.yaw,0,0)Sc.land(me,s.x,s.y,s.z,s.yaw)live_(.6)assert(not Kc.flying)
player:SetAttribute("OnFoot",false)local function pick(id)for i,m in ipairs(Motors)do if m.id==id then return i end end end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
index=pick("r91_ramp")spawn()assert(v.ramp,"no ramp on the car")straight(0,X-640+4.6,2000,0)flow.enabled=true flow.protect=flow.time+99 frames(20)local car for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then car=c break end end if car then break end frames(6,1/30)task.wait(.05)end assert(car,"no street car")
for _,c in ipairs(flow.cars)do if c~=car and c.obj then c.hidden=flow.time+60 end end car.wreck=nil car.hits=nil car.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}car.x,car.z,car.yaw=v.x,v.z-40,0 flow.protect=0 v.cool=0 v.speed=110 local hp=v.damage local high,least,upside=0,110,0
for i=1,240 do frames(1,1/60)if i<60 then least=math.min(least,v.speed)end if car.obj then local cf=car.obj:GetPivot()high=math.max(high,cf.Position.Y)upside=math.max(upside,1-cf.UpVector.Y)end end report("PERKS91 ramp: the other car up to",string.format("%.1f studs, turned %.2f, my least speed %.0f, blows %d",high,upside,least,v.serial))assert(high>7 and least>90,"it does not throw")car.free=nil car.wreck=nil car.hidden=flow.time+9 frames(3)
index=pick("r91_bolide")spawn()straight(0,X-640+4.6,2600,0)flow.protect=flow.time+99 flow.enabled=false down[Enum.KeyCode.W]=true local x0=v.x local best=0 for i=1,900 do v.x=x0 v.yaw=0 v.travel=0 if v.z<-1500 then v.z=2600 end frames(1,1/60)best=math.max(best,v.speed)end down={}report("PERKS91 hypercar after 15 s",string.format("%.0f studs/s, top %s",best,tostring(spec.top)))assert(best>150)flow.enabled=true
index=pick("r91_fortress")spawn()report("PERKS91 fortress armour",spec.armour)assert(spec.armour and spec.armour<.5)
_G.DUMP=table.concat(pics,"\n")report("PERKS91 PASS")
end)
local qaEngineRoles={SE11_ffffff_bay=true,SE12_ffffff_rails=true,SE13_ffffff_bankl=true,SE14_ffffff_bankr=true,SE15_ffffff_ducts=true,SE16_ffffff_housing=true,SE17_ffffff_ribs=true,SE18_ffffff_fittings=true}
local qaEngineID=107009182757896 
local function qa65matrix(q)
VIEW=Vector2.new(844,390)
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
