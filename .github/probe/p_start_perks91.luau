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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BplYoi032@tS~7h*OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxdU|O{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR=?G<j`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aSza7^VC?z)7p*cd|lXH9teP73@9<eak}<-J@jBh4m9l0g99&qDEaWfi|KVJQSictk`6nZP`CBEVvFrbv1>D}HBTij9U2lF2l6tmgZ_l70RkRMKSc0?0ta5;Py(VfS@42~$p;=vGn8;B-7rlEUO4dLf)_QErW{I>4y7DQJCtlFUGO3V%44Z#uGXk~#yY;{Vu;(akPAonTg*A2w^<jT3&E%Clz;&q9v2h68@aJlVXqH46AEblgZ`gi9`h%_4<jo{xqzyO4FN@N2u7rafE>8ND-<cWh2E;N!BrVsTtzjlxa#yV#Nonmyu8U%pDrt*zM4F%7S2@-07#ggSL%IPdT(H}60$B`uglU1agxOFW7v8bvM_Azb*IJHT8pl5Ia3*G=$wHSz4ZS7mz3V{v(-{s^H-Ju4GX82<_&uB?L;oy$v5(4H$>ycDWpmAC@j$=k>mCx8fT(>;h4dR9LZNx$Wm<xE<+V2q(hNc&bnS0N^zoWtd#DIFNR&4DYpNrHiJSQ3~T);Mj*_!98^QKX0J<gh6CehFwM2|?JKyoOi<|ayzDilIq$lwwinO93HtifhW(RukkUI`*JWP!XruUn6UakEP|0^VC`+ns%jWdp4e(CKOSFy`;=KdE4tCu5)YG0MGvOdEZrudeX|-Y*kQvWPA6q)Jl`LfOY|~6@z3R31^;NAEs&vLO)8BPkdsZx=N~nS-wn$v9(9=qkfx1YoMu=96G4fDHl+`FhoE;SEz7v<76_2BIItF-*nB1IHh!7bYmx(xG#|$6*zV0{fxh<5*&4cOlKafuHk@$2Wjtnlsh4fHrUG%t_joJ8l%!>R}q{WF}RbhCiiG+yS^r>haCIjTW0nj6M5>#~&J2F5it4tGn2K<xGcRJsTA2WoV@~Mr+gLitUV(XA=AtjDo6fYSCN{pLLhRi-Tu=lWkj9o+q@AMTX8LKU|B1ArN;79u~Z!;GRhKnQrae(|zTlaB*G7)q1zKyJ3tNvj@Tn2%sMu2n<#hP;&QAQ#}Re39BBp)r~0GV4ymx02s1o-jI9HDR_5nanVVd!H-)Wxi4<)YZVkb`F)vzs~zJ~iT#|J4an*t-#Cf^_hzz0>B^b7r28QM@!#C{RH$If$W*!X7%HgVh*jQ%6>A?ZvtJK*o=RGm#+zz^CG2rg0GfFg}(V!awqAja*GTV=+~uFAk1;?WSTf8IBA#dM6)A7IGkx?Bf}^EDRLqV1Lj1Fd4EN#Sn+;p$hrALwO4Hv6#dx6yXFJG?-3OpqQ0%Ed}P3=T+G(oD09!%JvzY=TlX%MP{J^A4taAs_UTGJx(;w)M+Bk9D#J)W`dy<LD?u~+9>njU?@K)l*dQ^Jm}(eP@hST;`Di5Yg+S44y@P;V|M60A-k;ufeAi~Cs`>h6f<NIN@`uOMH^pMi!>6=&QlZRe4}#9xIO1P9lfDJqL>B62DVUWh_bb8j4(@MbVA}H6VAbOYRrx$E$)>xsyg9w;DaOub3!>UEAivwk2nXJND&0|5XjI#4^{}_1rO#67=Yk{33P%sWTx!~30p?<`v$m%XY8_0!1skd&R1T^M;sFnGbm}WfeQ>Y>ct7t82iW^fj-UDB-OzO7fe$I7o`|VGN>?}Q2OA6(&WLY^9%qf6openLgd~*3US6S?4*7o%(};o7<C-bZ^lf_y2c4Esf}kq$AIq(F{2cb6=S5ZV8Nn;Ea-C`NudD4Pbf?rP@S3p2vISLTnA<)BA0k>l|_VaAD(BbD2gHg4C$cHGe1%&@LU9dkm<vrDM%=$^?fY(2l573$clwGf+qO<u%P&V3g2-YMV|UhdrJJs04bk1sSIk)jRPR$WZO)5)vy@bYGLeNOV<~%SJEt-&$rJ!CEr(a&iUZ?ed63!EfpsLN6(xd?v;EV?%^{8ClN5D^MzmtRwn#|8g-k{LqMa(UP4kN8c_EbyJtcSJNO<`<0#%kvyxg%){vtSu9k7D*g9(k#5G7H(d1+mAG5B*`RqX>y^|!;%hBkiNc7*xK~w-D6Jx^&8Nk{wDgmS=!>AabUaUMCr^IT@diYf5+D@Gq0&Exph!|8gOR~|%agE92+zW9Djz;cB&f_{97lF74C<L^1j5xdM4Al80-B`^=ndu4c(Qz@M@z9zVfYD^8_xcuQBflxGxn7g3b9SY+ju_KluaE;l{ZCG`ruV+Roj3|T+Mi@hO}M@IqpwR-j9u$};uiA!3C1jTVY`c=&jV&`$IjPvzGAihrS>n2EfYS9l;+AsbZ9V_YA=_KF&L&B4Yt7<jADu}ck@22i<-Li&Tw#H7mH!xgnPl62Rg7=1I?AO_5jP2a*;wQgR9mN9-x~H^+Cyn4Nfq-Z^kyh?5!H(YW2P>t@Y-+>xJ#L?^Ua=_hNlzjhRq4lzy1tMFlUu`#w;#^ix}Nr8?KD(Qte?&Qsr~i7M*uoY9AC3h3ZC$pMENW+>q>{R}%yIMk5Cgy2PvT&UEL?B-D|5zUMM00AHXBViaQ9vDj{a~W;+9fU>=5($n(gHXxAkVM8HW(EWR1ONaC01yD25JZQ>ND2#@-41!n&*sikUpt}!%7y2k(e6)7C>ChYZ$GxZ^r>84QeIqz;_xO^UCT<Yv)(!AP4NcJqv3JuvTFuC0>?p$Bv2rVzs!k2njHDwZV`30r*+aS>34kV3XKE*vKNwH(D2$aat*vx;5OhryFt=N!)>EGhtk`SvPOdxPh7A?TVAE|(uLJZe(f;w|LG!&MF=6o7)+29kga3|lmfxk8e)ks!O6@DzV-o#ZlT<^$D^m{`A`W*(bXCw5|qXLbg)9=M)uWYjwG7mn%37@qbuUQzs6t>$YL>yNd^me4FaQ^jA<Hxx4^BDT%M^ajm=xmRH{a+H-b{nfFH_C!*1(E**~8k`6=QkP!>#B?TfcMcn)YiNS}a_0vds7&og7Iveo6E$8a#fy#t{GH*0v91(uhEPu9T-)C6mSMe4YLphN|YF6b4C)fvVfW&|iPs$i-werpEf;x>`uQ|ppzhMYp0;#HWvlktXlo*wmPA1n14^{P;;al$sCA&LkOR)L5%8@wPV_BO+QVk1lu7P^b!CLcQ?$q!C>M*eamJhrK~+%WPb!bk953X!U1bJG*G45QnUX4W2A`JfRZfw$pW{+ffWF`Lc^irS)z%{Y;|9Xcab97q4>uEFX|2{)->n5i$H+ZmDOay_hou(vEM45|?=U$+DYC1^n)V{>4GyqdI5rM*eB*L0=QG;U4EW%3DXTBQEm*!};Yhw#RW9~vc&0c`EV?N!&Cz1xdKmT!#OD#hA@?Vd`H^C0GrxJJ^-`jgyK1qCV7agF3~HN3&`Q1R&npCmV(nGk~DdvMx1h5GCk+!euhLt%Ie^#btbC?QexS$anrh9zJewV!+rdHSAHOsz0_#NecP`xTh1Zf(hEb}+!6LDLIq^2MqtwA50#aa-=Z<T*%(tnGhvbcWL8`z;bCcMt^4H-3THIkpNbNfprZSuzim6vJb~wzB!Vn{Yo9`e?_P2^qued(Ir9_Ng6gBar8ctV4=e#ET9ZGS^VhL@k{~1znRwhw-Cw?1Fz6m!~~{1rLV49lI%#LQMG$Ya$OO5)AokLK0ryx23IEILTsM(_tQ)R?}cOYmUo<ZB!HAkaohG<_y!RA!a&~%3SU@H>nbMvMe|c5=yBl!t9_}?%9|K*vv?(&!LFl+p%{UvDA{+c$yA`h8+}vElII@5(Oqk6TamBo9uWa$tLtD55DJv%}Q}&=4i%tq5VWh6L1sKf;U&lH?HT+dmaojF6EO=x`R7tI6!p*+%H~Fvgy|ux|hS0-@FtLExtpfUrGDpmont+(P2H@C4a`)0F2O0e#G1Lisj3e!wbzyr`QM1AdcPQNo^5<?utJY8)&t4ls7XtYouyZ+qO}>=)f2ICMIko_WVBGTW#W|Aoo{_CS%DIK{X2#mfx8zv8RebkC8$30#nOru6|dl%bSWxX5h7+8Y=p<XIJNT;ja&i@)p9@2OEX9_Z7I3PEYd?uvas2h+Z8@5(ZlZPB40%8UWar0AQ{XRkT?LI5+9RUhB?4`<v^bLH>7RPD4{ajC-MIU-`FxLg>giEEy@Chf5x#s2SYu<7-259|#<@?{D-uK%_8|ggVeHnq9zh|3v(~B+i1S5ttU;CB2l6hh)w9&H`%PF_N_TWd4i}C`GPuJdunU8Dkf=v4OFbn7?TNUke$HFURt$@J%0I-V?yFdRll!gmyMB0%Xvi6W6OCtrcQU;HZC6E06xN+XDl_2{WV#ooUt*$o%rL$z<p!%^dyu%1sADU`$68#K+fcYutSGp4+l}v<JYADB-`h>8Gdy=cGXQb}nG6OnJaQk9X0>_`-5H0!-$a7;=Q;0=oIAn=yIspJ$!>_eVCbH&B3<bcceD^jV;dZE=GUVbaVj`PlySKA<_8rGWNdg<bNJ!cet$HXv?}*+9(EUuc}%J%lSCk3udKO_E5OPShTv0?-3T1u>6Z-VHT?npyltZ>fb%#@e(?+Ttcqct;AtR_V#FfO{Jsen6B{;<UQ3Rwhgw?9It(@qkHmpNx7<_{wXk#WO!jTty-=Fj!FOJDpsj=A+mq3jH>H(6wjRDGMO2Uj(;a{YZKHMIxYTv@YCRFZ7737PF<`!qQ+3n+#!)*`-fri6Zj<sM_O1X~+liluhkfJ+yr+b+T5Gh1fK{!S^@vrS9H=e6(fCz*HR}tvH5v$M45~GAFfhjfjmtnF{-nV%LaVI{ztK_cBc$u?1g~uENGbpmG;kFf0eY^>W%#bAZ<;ksQgvd-LSWyXTv34t^Lh*nD3y-J)jFSGd^t&O_VqZq+`+-}_6O8IIgXtxtNd20vZ$r!x*%oRQ+qjwdA}q%f)dnNKQmqA~uwB)d|wqezlz+@DZHo4j#XlXyJ9l>8rZT=KtXL>0iZk@d#5IJ|{0>v|&CiE)tgT%>dlybWJta+wI>>Jd+_-)-OJl)?<9d^p}Pr$jZ~N^=pLwKWV4<rNL7tnF#^9$wD_26n#}nH3ONtGzDdmEhS3EdYVQ^3ZIpW6DQiO;x3?;%j1D&>wf#OLMrPe9FlsdgsdJ|HsQ=P+3acG$%T77+fQe-$yvWT{x{VVzn22Ubg4>=i<%>Zb=E1<Bm<M|AZ{<1UU&}3$Rl&DuLZZ;M0`SiXy;91LiRApMdi5RSc^qYy2X_9kw_L!a{VxNGsgogJ1&Ah}KGF=m6qzL_d@~t}%<tG~`!B7KUtK3w9l+5C95{M~Xg$)YS&2V~q?;r*sZSX=@tkdJtg?r!NjgtWJ(%NJG;Rk`5~Q?0?K03ou6yUdTC<bt60f$N@eufLR|vtPOjj_N!2Dd@{Dk#C<C;hsbP~1ZPe)igt!~*Cq0J;jvE5w&)OgC9u5*rPWPHq@=`pw#lAhOx4GM*q1bL=MC|D7_eQ^zoWenHp0pj+zxtvlN0V=(Oe0;d&@Nu^~X{l(<%?&xdg4Y3jo6fgO9#Ef(KBF-!_~rp0mA!r}B<06e8YNom`?}-lk_EXd8yxy#p&@74_>!A<$M1Bcdh><6n6DleMtl$m?vt$+#<~jSNiicGx-9L`YWsv*e%?E|bSxo|OT*_E$@39R5LvD9VWJDjw`dcE$J_jVf4VWk@ZAaWSV1PlF-^&>1eiELoq~Sm|sotkceD<8%<+!A~z-Ke$3+A9<lAtUp}5A3`{S9KPMgn4+7Mub=JAU7{t54-NB{6Y{f6L!m=<81P%$1prVFhL*rURg+!B=v5>#AtQ|Xqa^&4g%oHqf}RLI;rK6p0ES-xgJrLiGQ?#;dP~4z0`njn)HsVAcr92oHy?Hz1ONE)vl)U(b|iga<2xB1KVz?u5~v<@fGm-tF>P|55Trfx+Qs4*()V9osJwSvFTn<}@Tunjvot9CW_ShVgo9*Oz#oGJBTX+-N%}zqf4^M6Qki)ct3FO`P9`qa&2o?e5rc+A%MORTaKMKBpioQrxecwcTU+rEvx_Yvo&kVOX*8$kemL(h5k)m8d8KI(X!0JFalOBEW>bjTz?xY|2~~Bv{;y64U9?W;5>u2k9*NM<Z=m&X!W4e$DXefhN*xVC+$NB)pQ`%ER36vDmK0vJbLmaS&ZRg!Z=Pb71x$GAp<`jtHcW~-!NA%+fCP=vhT>4bqhy_haK%>5#V*=;HYg1pjU*KYtcKKF+hgZRC1*J4mD!X3Uog18F;lr-L4&%7J>6VudJ8s_&N(t*X^%JxJ3PSVY>WbX-e;swR?H`wXQW)xgRA|jUD`!5MW_Tp+OTp!O6V3-BL+(Uk}3tP#!VL;3#egvJE1pVxT^{atA!Bjygzpd>d90K!SjPEReR#z!nar-q^Z_)hYf?yLc;w;#ivp*LfHu$o%U8ec!sDAF_msqjm2RqM-0H9Jtd&M*&;ieSpjc(O6{<`x>lKeR&4ndR^`sABK9Iw(gby9PmM6dvh$VO!9?I~bLbk$-CYHlUO9LUx?Nk^DQ>h;%hARGTBpa)Q8y0>B{C6qci%U{q4_;nC}4-86zDX@a$tj3z$DS9KQcn`j1<=$Knms_q89Kluczw`Lq59O!<;lx@{%7i(p+fvM~|IHedn>;h^?}YRgHQlvZ7##ySD9g{`x6)gG~W?b!Z<|ptn31w8J9EaI>$|-^nt}=u8&HNis`<J#s*sSm21oj-;d%m5pzrr8>U<<vLyF(#P%otqgmJ6L`Q({3k%6<Iu<BZ@Mz3j31_t=LvPBp^%dJYHWQ+F@8c7MA5>7!t*WOF;krXQw3-WsD3vL3m(KP$aBJ*G<hBJeNFIp9v<5U{(<+#;ck3gsdGzw)Y^OHOEv5BW{wXDIt4&2b#(GMj;U2pz=xeOqS{qM(D0GpI7BGpWs0YQEDd5t|CpHvCm0``nHLv!<JXnS^aeX1{(d)ZrJeUAtJ$W~U8G+e4uw!aEf`ZR9kMm2v+>IY9ak8enq%Z2+t01g3@F&4jpRH)-WYW7HMA~?=x#X*K%CD0-ms^f^_FDiyHg;Vlwqk%Jxm|EwJL)vCjzYZYK6(xy#k{So$ef$S8h95PHG_&5c!|8#vu@qtw-}FL)uA-IZ7iELZ7ju>cT(5wA}`9quxHpn0I_dTBqdii4|Y?D_~Ko#AO?6ZStW8xUm5|P`giP{F%>^GTSZ>uz>~v7+vSU?7b0+FUilxiLgrlQ`+KhqTKdL$;&+5?zDdH^gmJ5#vhbZ*qe5=3G{c0O$uakhOZslk$kOQiSVgwpD<j#Cz(ck6it^Q;@Q`bH8lJ<D&jYr><;)dN6Nttp-f9U%c45}ub0s=edsRHeKm&Gp4qrJ*-|ISXa!e|qg)dz0r`glz?p=Hv^MJjXH1B1)WlNF;?95JA~lBMr5uNEd^=kK71eaVJc*le@<ro+j`IM7JsEhGaBB#--9aC{=%=o1An;)%JUDd)ki+*O?1+Kma0youPd^1&IZw$#0uZL2)S3=v8jm#F<wpMOmRBQ6Yeog%{@F?;KIRN#^(z&+D^nHZlnmSyHWS}r?TEZ?H}i^OZi;ht+S6%*#Y0=&`ILC(k^*mr5sTL|r_p{EpxoqAhf@^<qV^H`*Teu;gC?Zp(Ql6HHZ$++*xZX>-g<U8-h#&TNBlmk&uGqD5xij`y2KH(tjt<jzsd{(k@vWBAuO=<jCxKUlA=6A$;pF(q<qo88(Sq@?m#w!0)5eMS7~F?u^eAld1XQ++hq)X({)C#f{P>z5&&)aPj>kMN%BVBQ8eY$i$nWfuJSPGkZu`gvUaqH9S^^6<iuH9(JMAys}n)wzP>0AMX=9fJWyzE%i#b5*(>%CmJFy#40TVBq4DD8nq)b+hP2Kg7Sib;ptq2r%UAn<E&i7jE_0NHDfb3Y=+{*{%Ix+$^YBSL!2u<P%(62D=AiL%__IiC<hUvFfG$XBj7pTvYz%C2rr^-kZhQ1K<)qDXrE~!(n|f40d^U6DNmxA3qOmB=MLV!#XeMSECVq7S=(T9dNqRvv`|+dl=aFt6)9(qoPZ1h1d|B&!CRxm1F2BeNs>CZ~1d(@ktdqnjn}CIr1n@t~C<^+R)V5XlSdMe9<!T1Gc%K*A2Co76ocatl<7>f*^|wrAu6=A;QAK~XW8q5eLymq!Zz$Qo^Olkc!nuL^2bm`>NT=Qb^sWOj#%FEwfuKjmV#yDU318)QBgBG;VG?A3&(_&VfL#x2OpdO)pW_WDul11HK9SNYS~x`5k*L?!GB}Vcv3VQCn95{B0kB+*JyOr9mN!$3C|~=GHq$t1O@w&^uHxiR4TAMK$WPAOujLR8&N712)-7U^sQY!zt<nY3b%NZ!7uS1}4;pu|%T8B;!;;s?^KC|MUsKl8R_dbk=a#yj<AOmS#&3Y7#i?h9gxT?ymUR0k)B3xU+t6)4+;7lsk!;WKWwm^7e1Ti2GGuVP@eCi^v5phJ*7#dS#JUBIts-5Wa?wuD)t{l`yL5~dkvC{Kn(;)lpU9u)hXc&Wryq?<+vVTo0#{xx$;ytxaq9)JjM@^BQU2fmK4@m@21#Yi2f~KbgoYFs$tj5vDCl!qGBm0^R_W%2#zuNe5&Hna4CRkD^8gkflASW%DetDbt*NYv1n@$Z^i3A_KC~gYamiOqWAM=wzW<RVeS%~1)cPz-v_5#h^ctYV;`feQ$8q(9VK#H1Iq_XrKNO@d*7J+KUT>aME!ZL=WAG%1g1*J9>7{kx1QW4to7P@&zw!DPt>@9A+j1J+0R6)HUR3qlxRWJ;Mh<5o=-DO>q-du*(i5bGl1+aT>$<MkhBT=o@xS`br&X2(<wOYrfsp!KjKjQ&5t`NDk4Pj$2hG8B>z&Ww`-w$*(7}N`RRIa9ojkb?DkJO1fy?#GI;jKY+FN>uYN$C=xsZy)Be&(ppybpb{Se*;L}k}qJsqPaT(E=fOCT&@5p9dJeA8Ah^F=g2r$ip<!0s6~#y*HnHYlZXwyhFAjd_iCQU0U0X;J~gD24z2o0SzK!0;P5MNRUq8q!}QO^dK?mVlfSA|DQjH2Dz-clO^rz9nsqmU6pjyNDHbGl`iu9A0$uCuiD%Kj3^<9_lJk&dB3t(PZse0^uNd7`D`sFOSpc9y-ds0Tv#g;2jDOQiG<kEy`S3k$nhvQs(*B0wCy7Zf>2jvkiP|etCXtzQZ67=Q<NO*T(#9>GWW~c~ai87NnX3mYkIpeu%*Rsx+<`XB^eNe#A~F@}oV$aXJ-$QJ0u(zLSZ}XIwTX>@m1A0U1#eE(d*&A$J@5%n8Hs-ZcOX5>&}&KrR>LdWmgk*=LY|uNI8o1CSJc65olunfhcJVhD*^eFpARF#d864X${(gdM8gn`znS4}YRBVloa%bLgbAdCyzPeJSFEf$EM>S#CJP{v5~rZs&=ICb&9dcMmL5`v_G$NXYlcx?1QRpg8yTBW!8tKTwv0DFLiHY1)O`V(WW$smxqVqGueQ(sP{Ro}rncl!giF3y*ei%r_HTA~9%}3?h$LT?b3;F_W5^%vH;o-UoGVROaFXqun53z<of-yR&p6_Jo_sRTi}KuZdVK>Cr2DVDGJ23;|SONh2{uUMrIcoval?YY|Fzdu58Hn3F48E?KxF57|~PWVjPJ^TvV+tiP%As36hH%W8Z1vN7rTa0NE~$&O$ov)8&Gs>wozx+*w~O8fl@%+`9*szO<(E0+u=SpZ<z?Q6@_f+uZj9ZL5X8vASwt3*SrzQ|mc2z$9hI;Tr<EKDKpS#(B7c)hu#2ghlO*#QY+#`RROGe-oVIcokw<wPh`_pWSh5wlbUUY%ADAVUUTt11w?FU3Z^qF0?O)I-+k+W8!~wJ3bG?~#w7l~H!Se5Tw7<Ph{Nxj0?Wlhgrjw<5e~m|r|UW2A0szUd&LBiP($S|`M_Th$FYWIH65yo9=w(kQQpb&*Y5Zoi>{SuZ57sWvZ=*yXm7hlV}@o^8HwDxNNK8Hrj=TLou6kyk_!!|hLWS_~|_r^Ez!h&HB>>$9dr-xn=RQNOu}h<z_;I0nTY4DBUwNrf}>J12Os6*#IB`2T#-NGZ(F{6Ar>ZxKxV>zI&QBu_fyTFJ`n=ZDD+bO^mlVvR^xr5;XSKP6?zsEz_2=Gpw~wpl5h?8}AOncamc!5ZQG05SE6viYqeKA1FGQ3~pLZ1~a90e9M1Pm{tunLVG5F}04zwKA3$k>E4wxCq@vDWN;mNKaM!?u(V4V(A0)q!zXA9D%xSjTFxq8Ng61U}GvTul!rZEy?~+glAkcH|Z=Vhjh1WM4^{KDMPlIQIF@~Dq=6kc77Khdr?J-c{Zp><EBKnKx8Xlgm4Vr&t;A|)YoBcV<qR1iUEz{zUtkGi91)twImjkv|_HbVG6H85CoY&_t8%qrn-&>%n1gVP)nXT*laJ#LnPfWuUJH=g_gy}taf#M-a&K0Rrx<0wDkEJGGC%uf--;KHmMvWz<lb*RK|jtp)4(n=KOBi1%ZPmX@E#$jW7jI#Leoc47aZtbq0n47wQI#PSx`$2BA3VWfOOXR#vUmKN+(>Gp<DaxT$#Bd5X=F0M^%}hP!!pp{z9*^8w^d*)TeA9JWymTKYO4A^c;|wWswwr5?yeWWx*sbWB0dpz|4PaTIwbPOr>husg>P^M}+Xdk<E3tctbStxX$|KvYR?a7sitV_w7e`QzH^Qh58sB@MMK`_Uaa&B=9u1E&NW?jrC0@7+`Egf;1s8R$7$nDj>G@sHuT!0MvT<e~cbgzp*@5p0lS0FyDz-6HykU@<6a&qS>&4?;lqIF{z=)6ZQTRp=rhxY5&9KpLRaowq$$59I2pCcXxp+7JAIyyW1n$Xb}YnRG(+`w@=;7k-V-&(!(=UH(X9$vfShAYb7lIq+KqBgVU;GdHB^(HW6GR!ZiSb@*fa`mePV*OTFdD~!L4-94|czaHie7MUtZ=&t+HV2@#pnRmD<o4pSu707i1BvQi%6S=g0LM?C-iUd~6UNb~w93!)_#02P@*R)K21sb^BNL6;?<oz?5n#gsJsB>gp@S0lKDI9}7VP*{Ny9~$+H_~u^(rLrV3P%q)$0+Q;wD9ChaNc)x<{{@-2Pt~?E~KfI)V_05&QMukJBRg*{a=XC0}&q4ff#zhfurT68E84ON}RxBP{M<XH+!xmWkr0T^u;b_=y~n6JwPh}YjvA$?G}4U*Q+S(yrFb4Hnm{NRMjd$cqP!tS2f`0V_v<(3TA~plzMRo`ATnUOfQ{0b>`dTvfU|F4gQ?MIzX>EAEMPe4-*8QSIK5(wxK-+t_@9pV;~^M!;U8<4dGhOvKrwNnraAl9m1?nfDzr%0*EGrwi?_?i?l#7fy2H4DT6v)R#^h;VPiHlagN7Vg-L`1n)k|tdKY7Rpnjw^2$Z2}*aGhHo9?ljQcj}&%1h&h<%nG4-<Yxr%W(V}l(QWRY48M36(22Yd=I`>#~d%^bD<Wq4k7%T%65WndN<Uq@PjQQWOi+DfF0U-%Qd7YxdY9XiTfmMlM!?j6buV0=19~>_?l%`ZPL1l-CRRj$y2u76q90^dR#!GN*L6~B`Gkx5t+N{uLA>5y%-{L2okAx`JwKrMIZUoTG$u<AA|$iPZZslk<_5hbXlB6CV!X4&<V!`&7HAT-u$q@+k?sHnDpCW!I=d<8u}T7G)`Q1feZE9jji7boN9GF{t_huhu7z=vB2mJ+^k(-l;nZz$5JA0;TZNy9cvfN`^sU`$e01M_W*3wQ`L?F{O0;b?Mp_@QFs!n>@i?Z;=ZQzBqngtM3g7oUB?)nxfU41-|)*@z)f{mDTwFhFU1~>i7y2RF4wsE5g{CtVcLi-5%fdmG15KTo)lXr=@pe#ta43CY$r{T0_E8gOZiiP3cBgn0BL5*i7{#-{i?K4HwQgRN*73Ld;1rn9YU+`hJ+gUE&=7#=sb_IafJ>-BR$sep3GQ~rsg2}(H*)+=An7aDLm_rvQt6lVyTm1q-DfT2DLNYe^F^6QOB^<;@)IMB&BeFwk4fIO1J_7GR|*iFdY96&+b%X{B;6Fg401*-KjPBlEAufMS<RU<5hDh)Emp96jtB24CwGMsB=l6sRA<5Rt##wz;TA)PR=pzg2gO!)ullA>+H4AujR+0*5Nanx*YY?AQzkr5K);hr<nJM3$1z7Ekc@>ENL#Z+!&SlkCx0NSDJ>_i3$v1(ULO_pdWl#Pc=lTb$iriUOGS8&r4N-r{y7;rV6_mI6QY@>)8*hhyVZ0+O48Bo<F1)>}Hv4rHN(PP^xyDguPFIZ$LZLxC?(urabr}<Q*9TpWC4}c+Xb=Fzs0iz2G3n`4BhXCydi6M$M@I3+*bsEb-N;ge#D5A6b`(5C3>#+MWXP4z}Dxaw`(#ilY^`xDlcggs?lvs_!aiq)}>?w^7#gO;e$k9Q#x;wfOTF4&LFT6+N=e!O5PrOzn2jt^3*42%IQQZusEepuLDME4Q{q4)x(o7au}v%KXVUKkf6k5fNf`=kX|fn4VzMP!preO$~q8Fx#6@uD_VD_lTyO@`H!e70Tmq`{!D(0M&~%DQG}jurcN9^&&i4FEXTm#rC$3gm&!iaH^b`NYozH)f9(G{?Rx;N_l&SBM^?IsC!P6gcXvIjpGfH<L=gvEQE8o&1(A>eSY=(Y(D6ewUSONxpuXEn^p3S+r0cCMx#vJLV?^-mbZQH!*B`CRF-oW(IwfQ&ghfpLwjwI18Y%UO}ui^TB5hqJKZ8VTl|J78ukMmMgh8?WFJcKj<!0?z%2tauo1l_Y})J!1DCHFbdU7ZW*ipy7EiW&h2KzmOX*KYZ-RoUj~l3(Q95D&3-58?Uy>$8#v~yNI`M%saHU0f0pS7P0oegsi`Vm++M}9|(EENTFXBO8$1XN%jV?<qm0kB95}s&LnwmT{h6Xp^HKA6dSTeN$k}i>5Y_ki?TfAQ_T5idv{5t2rle1BFoIUj(N&>;NGs4`P+|mbf!)%-A&nUCeg+IbKU!LBuMqrHwxpQZB-dWsx|4F*d;U|{vIXxQA5%AkEd%4=3?2Qat*y9}z*JWaES|hoa>mwO|*Y0&OtVrIVp}|4p(cuMnpQqSQ=C^^|+;ta?_lf5PUm0dS^-=HrsII>l7@S=i%qBj<Z!i$}rUp)|!2F_c{DOdhNEL7(fkYrwpP(0J*ejFz1L)&KbaJh0uV2rcPAC~?FqjO#=GI%+glbQ5doc&?4plpzVT$Y2joWTjJ+rFGE7dCX>#ADi;}ilr#@c7s@x`cy;Ve?@1YeIuT84~T))r-!Ha**y$z)bW!7y8KHC>9U%+0Vxh8m^oVqF>S!_NT~5sIuioR4n2OD9&4us{k@3I<SM;gUGmi_L&D%Qft)#oC32-M=ufhOh6)(Q0H6pz$=yje9@%GkInL*qD&spmBLJDo@OVAye}oLZD5K_J;I_m*BQ<PQnzmH*=;muM0vu?%DJ>j^pUrrnxV2XB@|I+#PQt1)ymtG^?&#qVgy})Ou&}ys!y#>x7%*9jH4lp3yjZgqVDVqzI^7)KHz<&LhO*LA)c=imWDT(r|1L7{cgQ5E!y89wAQFvQiM3L$-t5+jv>2EFB@BgWNQ=x0N1VYrm4tWtD`JaO>u!)ZA;3a>W9cUn?9D>9i_2Fncp)bMl^pL;OBUk4N%!8V@gFJPqIIz8!8JPxfp(5p>FA9Z3CoA6S;8xgkTN%k84`be#=(`CMj?f9$QZ!7m!IJZv19trt(;vM{g<WOE?K)h^{lvc}@q;fCrXm`E1C05(K2hz!k1Dc#h1?OLMjvkHi(9xiM8=ca6apd`Cr!4&%y{P)70OtYKv2W7F!UUwpXi3`K<*UUPrlG`ZlRy6ZVb=yQyTJ{yTo?Z)z@7Is%zC<#KACXT!H)sOew|rPkT}*vs38j-;DSivHt1LO1NNY|QlFHwA$=Tb88^tD()EqEup^MFB+-{i1FqbyN*=13*Yfaov9J44kyAzACW+~RqIy664lOXgb%=pje^VvKn;hS%ND4FG#g(=Uhl)*YUTEOS*!YZ}l#*XP%d$WpCT)Gm=skzyW<Llz0qobqxI+S{Ncy!1OV(%XvCnf(nKBBXB5!1_Hj&%W3xgj?qj|^fC9ZtI(>VUZJha)zVpj%sNP?U2QVvJ-rH<3&+o%CnZV20eegx)I3to>XiU9LR)``y9JSu*AkJF0m^*op9aiWr^SU%nlFf8oZ_7a1LHG3pF!hvWNQm#>B5YqFq~c1+j;+$DFRly{rW%SV49{3G;WI3xVlRMBz@ZRKwOKZ%5T&acxQoL(?4oZ$ox8z3+Vq&Q$jCc2!k0tuRkLvo5SE<+S!;SH{fv1^_xSSz%aODQI3L2^y=%i>#aw%#-D#4gRMeo=B`LOjLj<yU4m<+>y}<~Da6mvP)S&kKHz<G71(o2D6=rfG)TyBzzCKSOe3GHl-7M1AXsU}$sD=Au&yreP*dGdD9s44aV}rq<*RIT@Nz!_?B|J2~=(%;9;bbaxG>7=CVzl;Zo39ivXGS553w6@T4yCtqJt>{2#YvRj&6m13E4r6RNFIXRCAv#4BwaApaonrW!AnFXaRS;ZWym6|(3Au@&1CO=V8#%*8bvGRPRyzG*ZQtUN4xqFxbg?QCNJPPDdd30Ll5YIvRa%!Pj@1ed70evFuq0p2=4l19TM3BA{Me9`UY%`{OMSKn~-7|^W<e*sG!^2}zRp^)lDSiYM3Y4J21QjP%gdlPExOTZ9n>EE)R;y!=H_OTxu33j0=+?bC;~3-2;hei<UNR>EfMMi(ld2JJfQXXQ>GEF!Kym{lzZYnCVUi~9EIAnHq)80srkO-EiIR!mN|jJElbAM*?&nJFauj{eCLEA7{1nB$Dlc51fd?uqE{HnH!Z*0^016ZicovFMmFH$>pw=taGPf#|Ux#5KuD9wmb>QDf%u77=!arq-ug4Y%Fo@hjsoS!mCbzl!o<+7m0t>RNIi0ppr@VL3Csz82b#kX#amFkYj7_XBC6vQE-pQ5P%i?<OSTsmi!51z|HTRw}W=U=vk&sQTLx2HhxgY}(K!{L4kj?kbP<x)*iT*NhBnnVq@PP*^BJTi#2_o1M4kyeUX?H%jRC>seY7~vC*M&9hnoz{k!_KPLFDt{AT9L(A#U!`*bn0+<4J0y1*p=U;LpBnLS-OXWKA&+MN8fpiWEv9k5hezGYo$XP3xT01CAFtJYSGRH+`<tN&rYf5%b64>abk%l6j*Trxkpiy#4K7mIk;`kZ>nMRyhl79-<$rJO?2NlhOhyb1$sJ~5VH<{0~M!D7%I=-leo!FXQFU-K=Ub`NHK#U2aUNJ0HbCwqY(+<2z6X49g+EuX{rK_U8uxV%%l|7kRT`kvoH`OA`=QlGNDki3xDLK3)2V=1(e7rNkcG(jDiLc1PBHokby7&0N65*h8^QjA;E9BLFEM6rr2}?ZIF6O=+H4#26XDNjno*gBolW6`#-!9wmLcw@9g&p-*bnIDB9*3?Si-f!aAh_nob(g5A=4c^2L5KC*kcra!vHzV#{~Zsp$}|hLOCLh`8@Id`ZvF?|K$u(?aWIlMBWb6*&0DJqA@)j5zN{U<hYhP=cReOyBaYWd&ccClB_^^Le*;HWnE3^R7&yx-pE?K-2QGJD+oM%1lnE8sFisaRYHBvzYmv+LGq<0=xoC%Bl|RT3s@@DwG=25|ZRD58Bm|?sd?BG`XG}bP$Nm#H#XXQXqh%7%s?-6JcWXA12URU2zKWb1nC}bcdN=4_kNn7K{!wm})PLE}gxBSXTSfAb77oD8d^=V9Rfl?oAMe*ZI8LR=-;u69;<FJ=RZrsZDw2)~<Ev+C1$w%1W3I;hyu0b++5Hm@2b|2ugC0-`F%^=?TRXi;;(wt;cR|v;duKnJA%lnuNC>Up?C&Yj799h{8cC2Aw8!8PH$rP^mj}Fl=vIvaVI$+>8uG6^PhAY?%j1PTM|XaiN9a(BSThzx)5hRLfyh5SZQ8P4Ogbl<zBv`pO0t01^lYw9MrTHV7ypTB{KItS##W93L!7z!g(4K+zNIv;Vr_<VR;^gec{E;qUR@kDU|m%3)Y#l>W<(ebpGjsQRSH@?t2J@vML*)s9-NX1Y(GD<f~Y1%20^vmIxT``XP&Yw_Hg^~LcI<BpWsjkc1>3UBO!nrL3cM^g=Q&W)0BMk=AQcgdr1mNJ&dd$Zqf(%{T(^QJ(f9Yx&O6~-<#JTjEWT?nedJx-n*qH{Ney~>mlWRJI~bs>BcHd0z4eCK%VUs%<Q=2`mhC(kBW53)gPCcLTBUg)AVJ@_+<f15?*JNLGOXN9jd)}%B~!5XX5Qwcl|#Ck8nRLTNzG>sZFju%kzPPz0WMN%vas`QST3j<8Yf{j=$OL2ndqnaQEN1*?p{ot2e*$!k*Ocx`_cV()n<|#0bGUXpU?|3?4!br|tJwV&l?UwAqds~ZJNq7|25b<&1u0MwUgclMRS&5<QP^W~4dA|^1=vG7iGWNb`Di6Ejb=nD~>LRGC*Srf1WH2z$HAw$?L@yN56n0vaURqjo_KG@s+Np37ilT&(btzPIS1yh0uH5j{T(%k<`RkRcj7~v__g7d~a?3AGeTSM|`u#Kq8ZOU@C_JkYqPz#vTxR#A#RxtvqcR;RexX6}@$!MbwQEn)kqFD2t2oE@cW!!r$;HG>U3tLC&3Mp<h!M?@O6;dXjQSF`WT91T0S}CjjQSNmb*TT0PTc<V7f2d+#na0ySaQzKox#)Z+sOpdCR(!uktL-x0MR8RE9Y0waV)r^)VDM_k|^?@kmJrUiAiEGbBu`z<SLV=)X3pe>3gk}aQ(33?}il2q-697L9J9AQqo7Xv+Bc!wvty|EeSppS7v8D>{t*zW|yIa?6~K<=CNM)?(88{O2)H%-%7qLAmGZ&@YEgNjQ67l;&PvOxWBp*IMaOB3oH_x@yhW9Dg@J`+Hff)zj8>-#!BxV9`TL+so+|atRoj8+U2mK;)4G=+0f?jXXwxroux_o55ejY&?cSAT^JZuA4I?>0~iB&t=?Ep(>!p8X<-lgLYfp<XrMhzr5sp3ktLOmu!4oKxjb{?1NV!JDrM8u*&jd#9mnGkc7i@@-u$e<Jkr1aVCX@OTA>M`NnX-kB(D1h<=;p!BNw3mBctFX<30JLl_1uYtC7&$^=pfkaym}!BExeG%y6Itzf$Y5@e+PDdh3H<KLO8tcHV1=Cba{|`N){VoJTK7b|~h-gwRF?urNu<>q_J*rAnNKZv=jbC^1JUX-^_I7u*eU5#<H65nH4ls9}9fs<QNjdbqmxRtg+os#=CPlI9zTQFv37u!eN%;eRlZS|)OdrMf*C8@_Ve#UZ$`1<W(P@nvX=T+{CwwD5aya9a&>C&gV3?0taF&VDEW5XWewR=&W!35|So;NLKIjP%L}_*s*vORn+{Gt_mZN$PRuz^V}u0z&(O44RE!VPQuWrm3dvSX5zZ_pLOSgXt5lA#6`j3Kwh)2I@EC6H!5KwgTP@`w;E3hu%T}b=L+$eeTB+aDJn1W1);WL^x_wgK;CvhM0qHFBe9LLN}>5!Rm`|6EUp8C1-QiazHVZtA#XBg8imn?jG{%j3}JOz*RADknS-rik^kj1(hR$!-ZtE-T|Yz&Dfx^s6;XG0^lOtW#N`VW?jy&wh2Js`fe{x5Fo2?i%o9#=)cJ~N}C5da06huUifN;X4jJved`C_2u~KqV%PRw{q?Bvq~_7V*|Q2MHDU9v*i;=ru*X|_tN0pFNx<zuB@C;Fsuu<;MsmiZ5l#K~>L||SK1Z}Bj%Jt4RM$RaSUH;HByHQi%^>;MDs7)`MUya(D)bc_L^>lW6Np>H$LN{UUS9zfrO9(Ub~L&0j45w_){R*WRN%z6qyh`+WW_SxbTU6ZNPDoBWSt^nPK>23LF^U5OQhf{cQ3k(jf@X$4nQi^#G#W*Z#@YI@7q&Yb#t$^nTX3=>v*Y;_fDezu*ch^2Ff{J^i8O;dgscFSot!=pO&8$D*1wujjF@W%BqhP`AYi-Bz>Y<^S7L);slE<wwEbM^CVfMHY^_B8Y_^qW>E9p{`Jv(Sj>Pk-=>%<b;hC(ewYhSXj-p`(od?@g&J%R{BR(fC#O`zDoKHzIilIWr}FXlSnyWy$!XxdxtkVk*|f!fER!pGGjSYVKWd~4cwAuDp7fO#hv8++NkLew_^)e1NT}sJsuz)XlqDuU=ty-kd(*>7**k37G|Qio8>PM#ttS_}>cQaJDYLlfoTO%b@Cwehqbat$Ky{#b6VdBh3a)R1GuW?hsYMvWwZ6{Rb;|A=y&o<Wqib7$iBr#a%kkhK;xZvn)_T9>Qg3gt@KLdV>4e~o>9SB(lcg|9*{8(s4NPuwUAM}Y=?C&U#t6OrMd_Tdyak%FA?3*z7MN@tK@IWrY{o>L2W52Gr4vTG7ZI93$DRj14siHizLlW$3+0-Y*gdftbfz>E$8pP)n1jWXFat6NtqHR&HW9Y`gw_y0%CI2U9pg~<cFVOjCTq|537u@7qEg_qpuXM0CIUNcuZn^su!`gVExz8Vrig>Z4*?bQ!(|i{VqXv=mba{pO$bBse5484%b3;}&ZYsT`Os!5wf-u`F4+>y&e5@|m$!M%ocGL-0DS<y6$FhlYsl*|)*f_5xt*f|4f5p7n!-liJK7}7bnaBL%2!w!sXqFxn$YQU^b8DCQGVC08`g>TfPHxD{~|R8&PvT!(>H;IljNmexuKr%uZ9>$Ht=P2mLd0um%vSM{z#nR)^f14HdpMD&d}dL%%SzzI7qxKkN-))ZCv&Q5Uop9XmOegolBdc0HFeAnm~&`ASRl6|9K_e0IPhg)b_Mt90DCC+aph(waKY@L~apPv?38K=mpOxSBMB?&SU|_^tKry&+)nCWpMZfGl2!7=~mHJS?v@G_aJ;bqX1puWrSXqJQ>yKCp}A!<Mzwk6mv#UKVaE=(^Z0%c5#^lc^z3^ceJU&g&U-9QfpD}s{BZ5D!incwv&||WD%!m(#t723{^M5gcbSXqGz@-r;=CSt+rSt+yMtIi_ZjVJ47aa9?J7|D&T&4559e}J9idyjscBfPq?N#)j!yR={Q9#4Su>%0@P;gPcVl+2P$ji<W3#%+yHNAz}c*w-%<^5TdZVGN5&&82#rUT`q*#@vF~*8Dm7R5Z7ScOiqOkIRFo{E?<ef-A=#rs@g8I2b2XoR$6HHJA$q-RQ`{eih0VTIb&q-N8?v{67^i#nTrj3%@l(u7d<Y71fl(VC)bFrP<-Kw_K#v-i>%aR|bVAufW}l}A_N7i|_`+W6fc2qlN~a4Z_(T_kB&#b$x}oS5-`^Nk_TQjBIx-;1#x!}V)#X|Z1yQo;rc&97iV8l3C+ZOYzz<juU$7hm4MO5Q%V3oc$t_=t<zThsD1)`O8<Yx1KX9hQHY0}|HRy{E@U{o|1i0MZ<^j11+Xu_ggryCBk82kGet1@~;yPbj#{RhceP(#?Q&O*N$}tZoTdlfsuMYXQI+=(5UQk%)lYwe;kj{px$TzZ2^Ydm>5(5qZW*<hK&+eMlIRW)RrUsY~5#nOb;(|%&A52KlW7IG0S%qYEOS}!G`Z{!6YWvNY#aHEJZc?MHDbUTIN9H2yXdVKpStDxwKoTWL%ux-Vawz;b<FP`iv6-11Qh$h$vd}mKJTEUNfq)Vp9VR5lxvD^Z#z&>D_)`Gd4w!~;XOyNGYDB&i4%aMF_Y_1)qWz9Vkd65xBpJP#Fnn<O+w;^!vzIeonBH2B#Q`ZmG~|emx+#LWJ|o6H53>)>*WdrbuZ+d9gZWhnLX#Wrnv$@w|NsAWy?t2#3z{J7sxAL61UXX`Bw)~B@7?|&-KVpy!6MU}${UBionoW_TnhiS>byDcWKbl%b<yLyyA>}BG3(Afzukt60-y0T?a+tHvDg~Ty>$qo$8BAt>b71W=G((2)-UZ1nJWGe+JZ9d8a(OC*=5%47z9z`rrhqv=-x?VD4LMYXpRYflV~jM>54F3J8^YojXm+5%^DuwpLB0Jn_N0}&n7XhdlA&3inf2LE#OBmzH8`sdmj@}z|PIB{BcPmL9DsWTP^bA1V(C;Etn1*aU*<3Blzrx>@kIX(=ppXut%%m&O<aMuP{EuqE?w5{!M;B1Q?1RQkoBS)a_+9&83CNxJ1%c|0GcW0TQ@c53=&?iBvfe&lTcLB~Q|==~x;(kUdYCk|v;4@hV%)SNb+nh%NUu0@c&m;Qh#a66j-Ph;Nk#e71!*_i+0nvJz=0+<7Amp9YJGvmnTYKdfd6{E|5`X|ryNJ3L5-|85G%u-dt`1FIE9<8phAD5ub~i;gl(BO?$y(nq?LZPt0aoNSq*>bTYzFWNFrYe&LyL!6OmvxH!gK16nO*ze_}+u~@@7wE+HB)iIDHZ_1>qbqXc^|B|(i{1mhe}EI(21?RZwW#n^D0u!>I+K&mq-`M9rh&hr$<H41IR?>LJeFgHPac<4NxZaExF|%dALj2>sSwjIt2?2<Glp-wq~TC~o4YztD#ixj5%|~<)G1xr!YG07AbK4*OJyI2BO?>}K?WciJ9{l!BY(T50EwZ~vr8Z2hz74{Vh>ngjMelah}w7at&I$0c}5bc-q8L=Cu?XtPo~4)PA=(s>LeGrIzpPvY6%{WP2^lU@FArr?$F2~z49p^%h%Qi=72!HMvCUjM=zj#%9FrdRt!~$<eQRB)5<O<G8V%s^5;&Sl%YB5`Cs7jm)Mil$qKqHySnz6Qq$Ja;S7&}1CtQU0j}W&>E{i!;*T7B1OvxDJNQjQD{)jdQ$q<&M&6i)tAHXflI2;&a{pbY{Bjr3AaM`95f`MbHYpNFLh>w{GNVU->{dbdiaJd_S>zzfdvKuQ3Dau*<nr2DkXIq&*60L+i@pM1{Ag%4lT@b(xwVez!hw@=E#^6eQRywa!{M671BbzpKH+xoLl9v=p#*UqfF9nH5}v$|2c`2az3z@xPYrh2%z%g_l@FC4cN<u<A%Hkmdq2`;ftbLDsJlig##=wa%qAmX7wBJc1^8nm?O@0Y63Yfxb+-JI9%5wgp|mbx%z6_VUh@P(J{IzAyO>CfFj3T-VQ1CVMr+YDzsH+!I9@AU!r76F4#)dxp3KN&?e_pZm>rU{oq(}Spf6IG6D+1u#oVFV^9mU+NxHDcUd&xAG&x0cD~{3Rh&}HW;OIKggHF@O+?QY<|3%oHZ<rGg0BIU1Yzq}zWBIZ18ast5j{HrflAPZ{A`V3f{K;HfC2JkU=@d?tHba0DAor|P6r&%PIjix-ozSMdbg$UiT2>2_3J2>^)57YZBg7R63Hb!?$~i9~6@0Y$sp164q>-4@pH)OO47nTqCb@-yTE^Z8gokYi?G&B0>@?J&Ndi#?y`exk-W-T*zftfsO`8QXb`@++70X`L%{}OxfIFB_-V@-Gkt+vQ=&-IzwpvvcrY}CedZjj~pXyUfUw0-T2x}wAw4c%wQwkC8IC@Rx+<n(5xR0WzIdtdrx0YEhyF1lpzy6k-GYxHU5XyPRwcZ#llpsepWxt^1LB?6n6M$r9-%8%u()3Hp72@P{g{Hkyp$|?hT#0=yp$WH^t?r4lTIDEAhS;A>46KGQso-4{17Rtg<}865#L792q_ltuqjDZWb5SR*eMvS%0TK1Z?x3XNvn$b&U!J#hR6(ST0Gcrx==Pz4&g3;9p@uz>G(gTD2TQue=X{{1ug84GFB6^b{g(7-RVCn`rOgUeMPYnG!=`HlsV|Ki>#bH_-!co_zbScp8&XTI2_J%M{`=2uB!<GCOz0va3#ih<i0{Y!#Z5!7JrGsa?++x<34eBz(wHZ4yeL`m!RD-6e*<8CtJqnSTiO<6UQ&!*%K)1!DxoQ5kd>mb&_J-PzX9e&XuQS))dE+||AoY!BvH^aRgcXNX;mN^8Woc$&rCy)P*J%t&o+H<AKhXm{V4kAqbDRXCE#TpZGdhvxu+k>$cQ1sAggk1MSu%sBjFfO2ouxrG0~>;slT8|wd}U1PP>7~Oba%_zZXQ+V-|H;(yz->l7{~LkCMcq(3S^AbRFz;lz{@U`*ByK=$j${qO?5{jr7QplLi5Bkmb(nbmy=zJp8qvNtnVg-K|8+Ra@QIAt*PZ3Qi}X2l1Sd8(acJP>!uyAfDkMiK$*L#DNR913ZQJ36bDEH%BlGD{J><bLXS%de_Q@&=9hyWP+Lb=REmjdmbP?e|jfKGLgyFxX-(DCqN~Jy-hgGzJ<!PX7J$EjMY3;XVg7Fdz2^xqpKk9B_KiqkCs3VVAI_tAHh9XZ1c?YdB5_Uh@c8#y_9fANiz2loQ;eF*C{JIku&u#DWTJS3?PrqmSn>Sp_6LxUhL}*bB9u9Krg45T7N;zj;2N}NukAlPImKrHp>UFZz@>-Jk_i8n<ABu3Yx)vn5!+Nkl{vPN;#a(uTHsAS6p+jgD9tFaZDq|o`R*gcBH2lQB3Oe*^af)BV@Me${=o32?JHNB?w+C$tmxd!d-_%(+3a$-^YA~M&_g>$vF%rz{Q2b-G_$Jlp6>@D}SHYWq|K(**O~Gq3BXzdK~Cx7St=0V$}@*S0ixE&k<n52&WxcmZ(BIFJt1x&hBB`X(e%CT)3$^j#}NMS?M!EjO!EF7|5KDu+)`yb$stuW&>WhU|M%^YFbdOzHlE<zI!7xZRz|qgE%jTGQd+ZFyGD@B@3MeVWXbSr3q_Pp?`iZbBst3n25+K#l};3ZP|3IBWjwSrywt}F2Ofun+fz{t3#NA$Hf*A7(=Vny>zqjf_8nU=<T4%SyKI#2#CJ8;QanbawXg7X&b>I^O1wF9ub8_HzDf%QymT~^yU2Ax^DnmIZILGXa{q$z~EHP7NHms`JCP;8A<I`HG&JRs<J*{ya^RM-!p>%KjMB|Xbw=ki&~DU6pg`UW#y(|hG^^M6k#NQ#hSe?`#+D$v81*L2XrgzIw|?k2+$wR%F6c&9{4?hfG7i{&SQ)!=02fejEN<{;o;Kh-2|YzcVF|^*Fa-0x0V7?P*sL@j87x$V%$g$+oV!y7f~<};S|i5^w*CjB_fX;OP{5kZ$YJ5K=ruCrx5?j*KvM4@-qKLg+4|)v}SwRvB~e$0^>(Z;b^Q}uTfFWW_PI1u`7U%BjpO)+QqSI#~}eJL4^4q#|1^<-uoKZooGvJiYWNpRbk7?Y+h^3Mv`GLJ0CF8ndDwN6I&O+*?5wbHVux#n?fJ3OI=>7N*&~`J_iAotili;6Fmd+;IJI*0DDAn0ZTEaOHWn=uYsoQ1ZyGunL}nz18mD0LSG~`k7n9+awiS{3iH^|r_IkwJTDt1-nSc)f70yUwvx;c@&4R8Kb!Vh)r`YF9*zv4!w~`d#(k=Mck)!KkRw)zAb58bx@x%YTr3i=_@j2y4cekLCZoP;`nyY3@8ml6)k_&V)%uKWzX~n>S7K+#G$}}%O<>!Up6t>89#wM~Ekoj(35i~1j+^HsBKAHc4IUHtNZO3tHA%GqF(64U*0Dt99Q4lYG6rsA3|`eZ^q*t|kn<{xVH_W2w1{dC`s|emRL`$oQqfsKdAy+8BTmR8dRjy0#PTe{P&HC32)zmyxWN+AROr+ak=~=CSHC!HFGCbAMRy-JjKl%QGv`d9A2f<7Zx1Z{rWTG}uh+Pj38pYOqq4kXtmS~9P1n*-+lW3GEaFez<cFy>q-mr?2s?W@f^gH(S#{J-8P?}(scVZKt4&rN!9IWI4{G$#Nw-dchIoT5L>y2%rkMF68n&|-)-)=TyYSX0unJG{6QsySi9}5bWaj3#)@VoQjRpw_UM*G?_Y|>tq4U@scx}~4Yai|FkQN<{`GmZ4sj5MSRjn0&>CFP?3@vq7KmZ;%H1D|WB$ak|)IwkBX*R)wzEUKZ4Z`UOH~=<h(zY}|;~A*XLL4p;nrg^pDRl9!C{$t2aF+^jLo&C;Bk18)Li6)ng2XdnTfXS5x{W0&ve#t1O}(sug@6RZTJ<02@O9x?tld6Dxh1=F-jJKZ0#gA$oNmnIv>E-NG81#afiYVJbmsY~5X;n1->VeRr$GW$z3_EXZ!JIODZ%M6KRbB<;xK?@a`2clf0Bc+BKIX32-e#Ivkvp)lha7dDR#;puDMk}ZgVjgTN<~v=~fZNWJt+R*{=8A4r^Z4H!^;+1;NDX+#_c|rbA5<se2Hj?UQK(s-6Nz&nS?;J^!J~2+*7X4oa%u(NOuqbA#QDtbQEFF9@ipmI6;rY?NH@T9RZVe%+hdN@bYOKLS46s-0Kdky1L}N$V|Tu1K?nGDjn~VX#aY$KzJUq#t~w-BSGEH?opH+-5JTy2@-T8WrDjZ~)rI0HR4!BLFN$bRKt)YEQZX<hs^Fy4IX=5=ftn=vK7kDa7VGB~k=xQlcLCMi3Efxd<@R3Op>HT!dYj+HE3gXG~SCsc-v=OmPT1D>rHdHq&3n7#K?{^0d6K8eIv#wGA=hBx9ohy|<(h#B!Cduaz-@ssKm5M$|i*0}T>RWb)z88m)x*eqM{^$14lExle~OvdF{<Hg^il+A`;&y827ybf+I=M-~#GINQLdJR4wvoFiT2E#6Ym7VPe8s5qMPt-aDBq52o_+S5M*c|<1Gs{O>CixmW=PmnFvRVNXtNeOloI=ok3Bt^SQK*YyfafX^l{Z4M6Rahzo^T<1->a43>t%+>bc{B)s$Dax0(8r~<Z5b!cTgB6ox+BOm2xdfbmaf>SqhFx))rJ;-`e;Mz5Av8Umh`%W@X7tn=*{}?)kyf70$@~3WS~Q2OL`$EA6g*EAyLFdgX5@4cN!C%H#|`%Czui3okJ(F0&siKM3$}63m?ZA^9{mV!5xSti(qyvZs#ap)Vc7?=3@P<7>IA78EmQaX|336zlCkn6kNpp6YXrTR#MiDnh!e(L>WXUn{ieoE`!(#i~o6dTj^Tn<nwIIvBB;Y78lb3jaD%lLKaaPymc10UE!;Rrq!imqqU%@OXG+T9EYXY-3U2Z(D_tH&C)%=(I}2d=ENrstk>RzYr>gaqE=*~(HHoW5GkG4p-FuN_|?EboD`W25xb8&aY%arFQT`zPH6;3rxd3@EY8v=<yb{B9g|z8ahrqAY;O*U&-++KO-}){bhx!MMgBPflW)3|)W*`OWtL2x28OkF5Gm8b)}p|Oz_FFxXD%TxfiSB8RP<38>7@2nwql<I<HEdP6>p#5Y9mC17o~_be->@il)r4=V%Hc(G6WZ!dygGC6x)buGvHqq2*t)!9-0ogCZyNGUm#uwdG@HEkJw$Eb{DD;PJ89)>foMC4gFJ1fjGsF?!v?bjQ%?KAmqo~a**N7J+AA@cpjj?3jWNS?R66`uNgauv#e2PsT8zqyLTgnXa2s)c$Wq7Fbmp12L+c3^}2kWMC^6>mxK6lC-0nB9_hgWf>6R7I5;GG%*Z1#S<tC#Gqn;bq7>hkgAC9vNT9I3?OcnEurFL0NmTucY_3Wjp%~N<%vykaGBRHyz|K|Z0e-wTLfC4X)d;7W9<`>_`EBJP6N-Apo9GEJu!AiJYYl{=o-jsXw0u$C`_MZ<=LQ*c`b|kQv4U#6<(jfjyjc0})KP1!C1SNEepyK^q5>aFK8gIi^ngbGblLU^^iD4<ktWp_Gh?rn2npj_8mkHNrxBc`T>UVJL=Ua*vYg1qOd`a}7ce=q?Z&OMw3uwmJq230rjV<LwWS=ZE#=tYz5*KV!(QIIT~VWm$VV*Z)M-J;#3$2c7xIfaga?Uu#GjB1w@4FFAOcL@PCpCE=qX-?TY5aAfa7?_aK}bEUI3tU%^uXuyQA00uEI+auxv+rO?n^$EQ`^U8`(+W2}9z^8rD}ZjVr8m<(+pOBhO@{AhG<kIR!gE?f>7tR<Zs)sQg8<Fs$hrCr=&0X>;hlZQ_QXibdZOmHs@miI4hx_%}2Pv+F)926f)^jSWh(@s>K8t21asZ1q8Ykrozj^c<(D1|<u#|EfsV`pU4f*o74e36rzvo~!R^$#HnXH&ixKLrw&8^--ff`HL01+`qVT3W~&(y!_!{2t!bVEN`%QA-6WBz$3D3BEQB7gJ>bsDZuV8)!ph9;}iS~>Ev%hhXX+;7}kht%nw3MD)=dYj2D!zfVd8Mxkkp?bm%7OD9}v8|8StwV;vJzVNVCQuqPU|P#;!^Cy#OL`gh9eSl#=>W4-0QAuNYH(^h=k*YtfYSg&THse=smCa!#m0)l=x3FL(WdJsi5OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<2ntgOQ0>-Qn$5vTFq)3%ad%Xh^iy#OBfuI5bF#|aRLIa|S${-SnsA!|<upW~HGqkKb*XF3>c1~puR6`ZZ7QePzc71&#j!M{#e@4%rr56gz6rOBzww_5_$E<751`002X2y<8rN8hhT=^$UjB0iqGo85ut2aT)tZWs#Kx|bJk?Q~sXW7z)kh2wG4Q$Cy0ocHV7TAhJU%D^4iRewQIsqC>C-*dgyJn7Ij2fb|>rP_mbv&E-Gvwn~jboXD+Prg>YxI;CqjK({k>hL~|A!TZ@>Uf=VK2xaufWvxLZDorED(XLG8h}M<TuME<W%X8u65pl`1<vWz2qfIy_%5!S7RSy`N)*+rJo>+(#9$Ft1Ct{>>D<zLSDwl2v4om_E4BOb;`LJt5lKAh%U^rOH;MFOvn5jX*8UrRG7^-%anfg+jBSFt1m~M%Cyf+Z;se#!kNV?%*7JPu$Ey|6{TiaMY)d05`(d}m9YBL!=3fs@)%TxwTybw14&M}_r9ul8z0eaIa5HMoXb%}#B&-7Em*TqzLKMxFS~&lb$dK+dL_%tdW;{W?~YqcODNQqQmfEdS{}K#ix=H&JnC-3lGsc|^gwK<)|*YglUaGnQX$CegdMyuCW>1A?5VqXY-hR~{IU8f6FV$FFk|{mGXuNiO~`t;`_1JG==(g+J1&kHSI<qa+?3u4OS{QYGm)4LL1cyWOdcxBAd7H|qXzMp;|Ix`Oz*D+ZKWX3^vsNRF}Ac`sPz2)_V7c0cgw=d_lP7NrOkw>a>@`p_5c^_nckxbJs{?LA7+QzP-TW3OLm-+A^IUs?=p1nR3ibjnmis7)Oa*6ilSJNwCz)9Xq+g~yK!dd#Zkv}iY*x@ES+wc0*&SlNfaL@KHg4L2IRX^5=dHhS?zLfN^ex+g!z7Rc2TR#y!E_<Bk%f|d7wF^G}vH+6&?UEU_iIFn0wW84rs)|h#l6R@SiBu=%*TnMt^d7PnI6BL|BO+IlepH{|QfoUqk;?<v5z3s#L-<i!UywE;x7t1+u=V3Q(MDox0HFiwA_b;K99ba%!oqRI60hmLabf8Cx6|39+Q<nY^89pg1jf@Np^t140BC&9d1*Le?&rEd~-KvW4nEtpNIH29`}@hahb5QtmJr8kkHcLUANBLJUhL8g%5GpppgX(SSsc1@+lqX#B(x^(o2GBtfIk-lG$w!0^mrSdOG7Bza+IltAfiyb|P4<OzC6u+u3=;OC<}a6?hdwa;WwbYMzbce9r1EN2*|bsEc^*4w5rEpzvB8JBauI@36;+pw(5GR<XOw{h6jm%ClgSj*aWx0`8<VHw7>jMF%*>8r7ZZ<k@rZ5U&D(=OH<zBuD9hp~)doW`*2YK_af>>P)4w{@HDa<*msD=5Zv1V!$&mbZ&_n%*w{o3qYccCm~zt@{iC9T*c?vtaL`@nOL<rZ2{>-vANutHL_ngboTpje9=84e&swg)$%G!WC`3Xu#xUPG6u#SO5ctuRrm;Nt@2ndXyKc)d(<DJwoRmeeU&x79f-`LJJl;&;SE>I^u;8yoGQ7I4%q${7b<a#eyme0$p!`e^S-`{<{Q8V`#*`P2;)_lYwE$O}K2++QwO|VT*Z}udw>>O}u7I#E9MXa=Xjj?RHKtB9};shnyr94wfY2sM))-81`Oi@+6K|uPDb-LlrgJ5@YpnWI0OI1q|%S&_S<s4#nX$S8c<<xawxjryp8X_VHg=reRw<yC=_|pN2h7GM44<YKGf)-PGxZdbPo7_eh%L=*fU$XtXg*4_lU_s+3ex^(Pv{716(ltT?ubfQCBuDy!ICN30zGgslGm6TKSFS+`ju=eO$2b%m)&<K<E@>nu&~y4>W1o;{l0IF&>lf3X}tuN8ChM>pxFtOg8d4izZSLkG<eQQt?)(OA;jFU~XXTyGhSR*uH0IhB5bB+YE<cirZ8im@D)qq9B>ex;&-8?WqG&^oPWL5~sSAdrP$aI`Ub4$V~hF7Lt=YBVpA2$V68l4r**->#2LN2yfx%^b(HwlIL;rON3{<J!K5W(er;FhK&-|3N_M=Ij^4nrqqQKU8QC@R7m(8zoF^I7kNydsb=$wPJ);pO+<AHB521Qc)eF(n;$*eUj1Kgd7<J{;BatvNLuv_K2d2U1N-rYeGD-gl4xJHBTB3)5>A5)pdfdjo<Kl)>?`1o2prBbFp!HFMf=Tb2{i->uoAS5LTnY0v{GMTQlwbbnNUscJ}`_4nV;F#(rZ0+eu&!XPAU7zc{1>sn^A2>t@Z$`LZxfscXwMzDVZPIm!G0$;=BY=dGz4-x?0fs95QJnPO5@?N{#ZM!omKE|QY3&2v87&A^uY;Z(0W;AY}b8HZCd7ag-s>z<Wkl66T{{`0~oCcTI)d^#rYDZ=qKNe~hh#Xk{6ajH`(yZ5G_XU^NJ+OeuRr}<fl7oQpSQ5+S+(PJdPDeTNFQ~#{yfB$y>{xi{RjsEsGxr^BS+iEP`q_wTn?%|(2b#k(;`K=gvN_ruS;#Z7>|6$>YZ&AGGOP~LIr++BkmGS38)laAT6OPu|if9~-r?x6Ahx5UnuP*R&geMiGI<0*{8ZQ@7e)7|E)sTm-i%N2Rh2%-&bTf(w$Tv%IF4q&3t6^PTU|Hvko*qcW=jZb=H7sjvVrF&DQpN0;SX~Xv8pCLpF{d1q0Ky3<V3*6;0}j*R;<7AX-U0;=?%gg5f(0sw<yXGq*NkIHrs7S8APhZ#x-O6nPP3GajS7-=z8D4aAQ~k-4v~`UB2^@dG1s<E_+?pEMHd%WIom(6Q2}|=s>qmo!I0pzOkeWN9L5;)p^yZDqDO9kh<w9AP@vcz`u9yatQf3u+xOw7P7q02H0$}$Fo}D)yHjh1U3;ffmgs<#e!CN<_><789JAI5idXJgv&6&jlzf#E4}-*-7U`>ytZ7nJUyC{8wkax%C->*1&r5a+&r?e4ODG!a-!sXc9ba{XYc?+4V>$^fahrmoOo(`1$yNCY(p8mAK1GRNl7lrg5msTC!%C?fg$qEm?_9=J_NZ^e(8Od%-hO<<em>MT!wvYqD@xxfeW&#4)BhA58<~y9G%npmUoUxy1POid5=J6JW7EKJnuhk0CCivUO*TF{G)x#!K**&Oj=n;Nwy)3}3;jnvA(tt`$e^!=2^p4*i~=EUKp|(KF<1tP2&g5y89JblwFbvsw6>uG&T=z0Ee9GzD95eSxI7?43^z<5ghoaN2@7^FGXxk#VYnK`Feh^36T1<ZsGBhcl>rN%=b(|t0s-n9&uT76pjEU&qfNTdqVi37BxS=7B)~vnASfVuE87d>imelEuh&eoo8{Qljf<6P*~;u@QCh#OqC{RZhfAu;EvYa>HeAUUMo5O4-it6<QBDXHinUf05pUXEMH+l{M4tf&7mT~st1l|5zy>WuRS1;mZkMQ{@VH`y6bD~NtP;?#*01uWZ{PR*d0%}s9M6n%c8zKFa!es@*;=nUU(eUx3gcBIhu9Lwu*D_S0aFPH{%ewekcc=m91TUp0Yj%8WL3AfAx9h&k@HorqMd-%nDslqZv?UMwg_|FgdD$`M%g0YR^+0I{P#*GFLEgA)qh(uF+J0x-s2vPNQh+tvL3$yIis7GSTFv=r?~vrOHQ%nZ&mF6N;Utoj_<YCV^sVCdyI<GvejJY=dcWr@zG(zBLg#_<AWfs4C}zR4!fupobI&7G7PoDG|na)Tlb-H!o$Mx;fM?rRM0~6aKQ~VXqm#{ZVY4)@)EE?0wHFgDsbRlEo)#y3O<yOF%Kx@&_EBa0}nWOG8`HoCO$G69+>M7@$j%<JX6AQp-LKiM+!UrMy0COfmO4^laYmw#xH#~+4-ir&5<NI!ci+t6#>C=gt2B=wWoxb8;S~dZRPVMktp^0SlyraMx~+xLxm;Zv=}7yBB}fThCUQegcb5^#u4z3n_ddfAjnHd&k@ivTltfakd39nPNtJj)r;=mqZz~hX|f#k!#_-md&euMQbjrsG1wa*aG--BXa_)0)CLp_)D^K#T#%JtAV6ss4XmMIP(lk1uuH7B`i6z;MtD%Q7Lve{;%*JSa+OtHWENACKQ$DR=0kBOx#yqiywrPgRc&P%nUOOxOwOEA5Tw9U1N4jO5O%M=+O#1FEMr@KZJL!jXJyL8Bd7qbra)*RyIJ#5^e*?}H(MAbk5z=#Xm6b>Oc9=^{HIw~zRKs-`_jqJJ+qo1kYz;mP{=p<-i$9N5#6(w`Xb5K=6aGDDy@-hE;d%i<t8b$e7Q30r*Dt!K}JYy7j2<JER~hsWpme+v1^^Ja_nI0`4PZTwF+DLlG!H6;f!$<lsbo5CUCB?2b{X76c#JOWCQ>d6aa%T03<+2CX$GRa>1y|J5)qVlF3iyqu3}(Q#7X#Vn!JQ0|Njs5CjMSDJM!F@AO&o_KpNI1cSo}39u?M6?8pP(1+VIK_HTXgiXT0O@{*LvM84Cg3sd31;bcCXFF;i)}8GSxHeKE+K7(CM>HJ;|JYc~CRF~hmu7VSjD+PG<C6v(*;_|S@qZ`N7}Ieoxqv9>kvMDwBE2YS0L)E_0p!?B=*<Mvph6D!S!Ou7z_uNK^*gaF0%lJh(c-2<n{WzI!d?YQp=#YYY#@W!*<i2ET!K-*z@2A9m|d~bEiSfN!qCLPT3v**-mG$ilnj7x3kNpFPLki1e_~nH;>jCCKNV5=pv$8$(nq34c!`AM&1ntY(VJb@KQO&R({ha<+?L6(330j{`9dY2N~BPE3tUGgdneg^P2@H+ds@LG9T;(uIIHwPwVYn;gnl7xK+NQ37@5g1v(`BwR#Zp)Y?p$55B77z;9%py&t6uB9gtcsJx7eqpmEagwUwKLK=0U9J|J?1YuGRxCkeGt*@UDHl3bqJMr>PT`=+rxWExapmz+>60Iw_6ze`(Y0x=5QtgdfyMufmnQYajSQARooke5W8f3(HHAc{16C*&yIw#`1wnk-mRkq+e*F2Ph(-WnmvGFW5+*Gw3veJK9)2p%6I-@m*9G{(9HQcU4Ukzzv28gh8a^*EfxMj@>td{-WU<Kz?F9hsj7#q5fgY_CnC6A|!r)r991h_Rn({zA$FoW=mCl&IG!SfdFolIX<pa6qV0hUYfaS4Sw+;pxADiHZs)?766(XuUV?h33(JMk>ZcGi|ax>(r5hJcG?VLAzJb&K|Ajw~?R+?*vpF8PwuW$b~TAByV$=prw(&z(wx~J7ywWnX*)5#!y`gBa@}BD0K8!MF}ZyxNHi*XgMw?K$00KHxlCYrUbxdH$(f3VngsNac~)30t^(LjFMXnT(p6%lmt&TO8t6<*Btut6Jyei>h_#d#m_7#P$+Uo6Oz3#FRVH<bfxn;{;Bn0<4UYS9f?>x_%YH5T8PW$oKl@PGG7yk0G&Rd4o?Sj3WY$m?}>OyIUr#&zIMuFgyNBpdI$r`ETOx2Gj`QHRPUCN7D4-g7^;<+M6Daq3PD+IhlfnK4vPRFM89qpkKoERlHY3fOJTIjjqgj6SUL8Rj3EXJ)rGJ?=84W*m^xx}$)8+2JtJ^!7fopGFEw$HXhH_6Gn6@>h_`s^PSifs?Gy(d!Towdyclve0(bmTz<3lOtEIZQCqOUZl^^t5ky*3&zNmABicIyrs7b08kFtXbuCKGd(G!Xk*6BF$3yc-9W<X-s4J5qID37}z*zU;6vokOxnR?Emk=D=i)>G~&_{w~fq`Ug{R`$C7KR)dG87n`UV_(D#cLUayQm&-Hu?JWREdK+>nTIQY;kk(lkLHx4)e~>#Hw3{>LKSw7eN>swzykdMh^uVGlwIJ<qyV(ULKl)hIHUd8_vpHgLOj91Rchg3mTDU!xVVZrvaQ63^c9im<)#%pHi%5*IZk~DVC2)ODk)QN*xI>s3%$yZd}^H8`}F^uX>__4HU896jhjPpB!Ou=;^6XM7lKr^5pR9ZaAA)9xggrth?#oIntdJ(*Z65WkQarPA=c<xJfAc(O+%FPFL1TTFq{qila8qfnOT~>k1g;Bh;2EM7IJt7vhR9<0AShhc~iS;U*cv0IzFi_zNfHMMI&Q<3q9oO5&7|2o`x@pOeCB{sYPSsK_Z~C8Pbj0C9tupfS!RLrcES5@-YbU<oX0mCbTtkhdPav9m0(ItMojU(Mfy{XQ1fb0!=XsGFzG=2xBnyvKRjAow5ElQ`$!05Xk~Y9lx}`V-xZWB}ReAhP~DZenqYdP&s*JAmDGL)SH`L6cfVQ7e8YXmXN>SEV#`TL_GRYM}`_70*sA!(xoxed@-vkBg|t%ZgIr|MOxj^lmd<t(|I+D>brl$P0W?^)X4<f&8IIn>)7oA`0r>0;|E_j89Wd)@0&NJSu9-}fxG5Y14G2msDTA}W$a2Wl3l$PHvE=o)seUc+=uS|G>aiY2q2T^ga)%{lWQ)S)X$Uuidx|c1o^Jqz?aovlWacPMtbcX2Fc1#O`8Ju215)H%{CWwm+*w$Qx4i`8hQGZd<B6|v<&<IGAK(}!?f^>vMstET%rv^Rr7~F|1;@Xe{GTUqhT7!;0^p4PfN}l4~jpLVIX_~B5UIVqYJn;vl8@$oMX-$gNhpZeAM{?l9`X!$GH)3+d$7bTfeH6>7V#wP?f?3WTMWCt7W;_zDBlZRL1eka#sfV8Jx7}71OB2Pq}Aeque#P(_zw|IeF5Y&1gUoc0U?ac0USdrVtDe(y%kPRdU!#1`w(DZUBV9IFJFJA?<GjE;TbsEiGZEism*XLK|uiVJ4wCL`B!oDhnYntV%PnOdizDxnT5CCA>n`C3&H7>w>DqVQeT&zxIWGUk7a2xD`V66%J7dJ^6ALAgpzMNrOS&%9l|7@3uh1=|NNRzGl#;X59(1rCE&>!obxd;=ZRQ(W6G;9;ltA@IIA&Tj=p{R$z{0dcpdI_evgWe_{72P^es*PZ?KiU`Un{btoUK&;EuX!Wti-!H_g{pOc-06@<jL!dm{g$cG|XZ|s#)qHUjkIwDEcVG1(sYv02TjMOW=63kd7@e4-D*Y{vv$(4Xy)L*CWOQdG4zB{g#NzlJSfa&U{i)P`2p~jQpY}mSV?P=%KNs{Ort&$SP&LvMKAialk_<Qs?C54=Ku2aH(S0dpe9t^$ML3^0ijvaXul~o4>jx1?yV)(0UuJHBC<BO7u1fZ52d4QmkTAn0TeH9XxuO^;B*243K({GV4k7#t0kQQa++G&c?8YXtfXUGWtOXjw&+6|+;yc(yqK)L3nz!P*svNl$3V${MY8nY!qCj}r@;%Dr(;fd7Z742t44KQ-dG>bV-Sh46GI2*uik`M~IW8*|&i>h`FU6}xBZm?cG)oY9ZKeGKJB0o86OQ9ZnXCXnuVsj&$6j&>_eWWPz8}Odw%QUg^1bqv!g7Lw4?1VSNn0tLTMJ`NfZ7~Xc+r4h}K>7(5LExMKt}{qe#d`J}IJ+W3s9B4YoV_w>g`B)b?P${ja>d4sgu{sfEomnjPUEJ%!UQS0D4|vzF=24Z)8M&)sG$Q4Q8)9#P6m`R!FRlw85g4RX9sn6A)0M5OaKZA4k6v4i)ZSO{hC`}ZHlvI)P@yp`9o*6*!71G_Hf&mo6jA{O@FdObYge_5t&W*hD5c<B`)Msncu>fZ8rZ?qzj}O`S{)oq?H-^xJ{Dp=}`uWB7`yTRU86gGpgU>^~a6;t3>#g`o8J@m1l7w9Yy9NNC-i6H`~x&t5@)UAtib^L7Wk{Y?KrE+)HiZ9pp@_Nn{W3Muouu20({Hm@r4wt3%!Xu5DbFP$%`o)aB2liC86J(uCLGO*&@S1=-bs_bG5A+f<^j?GXxZI_w-WR4~TzV-n|2pl!FrOIO%R=oIDUoohh}t*TumhlJe%LJhZ}6-cwN3#$AU+DLw=y@OYe7@JZs_8nNy(+UG-*p{-EvcK$v;5YXC@ZJ$@1O=j1M4?k#o=wy^Az1Qo>nsE>s@i9qt3M7gQ%3{+v!ingKTLGWgunPlUItQe&&VCire;3nV!)Tv#A$nF3-%{MOAe@HwF|2I81_HJ@(`UvfRxszSS*6>yFkqEcQd6D1avAW{bO@R;3_fY9GH<ecl@MAHEOZOU+ZaVU_Vpziz35A#zrv(PcoFzB95XD!2(}=5I2}m4TfCi>EMLv0{tTObWEV#c4%&Y$5|Q%p)^DX_BDQPu?18`BPU(33&0-Hj{IL<^$Y(W=v9V#q)L-%njYZ<4w`yD3y;8&grGJ7FN@Ok$$^v*EOG`X+n0NZ`w*OLDN(X6XOBEcqH85jQ}3D>OP{x5cU~lP&@RYgl5?V#5Ln({%zSuXj@U*?$XOA*;KF(%vl(2oTwyzpGZPHEw_XKMrZDOo)g3hbH*SB{4+Xu{gcpHaWxhrd4%1U&)>_cfS=)%#wUmvq2<{+;6i;;!y0oshDqo|(F7;ZsYYOvB_HZ@KvA><=diX1p&oOHc<DDXROC7iB5>G54=xdx2PR1yC!75tz>kL6zs}X9XZwO77a~p4UZ(0Q#L7=NNbGi~Bv<ilzh`UMS#Shmu6WAalPQaAuwXqz~)|>^AR6E4RVrBe=Y6mc}*1U>{$Qsx!ma(=Zyj}qp;_^;;VZ>_OhZ>(nmhm{S%(G@P@Z4Q!5IVAh;($31F}Ejc-_lI(NTWZM>%=pp83A=UlcvT>cFq6<PFfeC3oNlBXrC!v$jO=8e}C21iaJ8d0KXg}18Dsf>2qvrH@N7~c$Y~17>?;<uGCb~fQy-T4r0mAd1WV4>ivh8>A%s<BnMykN3|wh&6G+-M{%)q@npOhQN{p)fna4=ir@vp1BEno%7wQJ*E;(mdO>`Y&t1s@A%h%lys#7lBB3G}7zU$Bw#FhYHr5wIE-=kI@=v+lA>zU)V_^WD#$3?#c%fG(4`>Qv?x*!@A_1jDgI4^N3Gl6)dSmkR=#M_M3!f3ReJ+(s5&%+LOC5u5b3LC$W7^;9LYhLjYeQVZ(4&x!4QeSizUFPZ2ylJXf)O$Mz{&Acm46PeU)ldq;witm4~?jMikDzWSrIsD<$NS^Syz0WsfZwlBa#l+1Cp;@x)`?+qWycvU<YZ_D&)L=-AIUoe)2WwahVy)u@U4YiCsdoK$@-|gFd4pi5E#@29D8$r7l5JTogDf9_UL?D3V}{-29ZY^Zn4mBxsp^EDxCwqd+1sd%UDG4@f!W3D#TIO6Vn*Y9<QgG;?9d1kcsa^-p_9E>Lz3n^G;GK;R`RpbGHk2-E?#;W{&vcwNrL%_yTG&R!&to9V14<+c&xj`hsqp*P4;m6UZ4(m=g-<vQE5)}Jf0<Bxcwuh_XWh(TD7Hz$|^Q$k_B`KjI&%p?v<zSkW&36=9%K4{f|=<lGKya~?KgYERVJEe<htoGY-$d&-MEXxGItIRCRsH=$B(IG(BgB5|N?N5{&=&qW%I7NLU<1ktkVtBg|5q3)d6Y&lD0zUTn7Hdm@Apbo^;6gQXyOo%ed@woWhJM{{SiW4%$oB;k+Vrf?2G~L!N$#U)maY`jTJA+1(@2db3zSpshPg#g9>pzTr>KBAE++Y6y+9G`n3(Zaqz^oKK4X2sXZ?k)Gap5oAI##OoJqeMc(6K4U{g+d<Tez{;~*_boXdeVyHj;Gx$U71NsHrJ8&vn-3`gZM@Q5n45i5Fz%RbY*0dXj@TIR*Z9}xaPJFZ?`xriHm0CSHUF{gw7oOl`oKGv$E%1XRGNDCG;7HNWaK)r5mp=nC6&Gbbqy2{ILmr3f%qn-srx0rXrff8zzw2&V={a&z`5R;tbpFAZtwQe05=|}%`)ZrpkzJ_}!q38oi4W<q>mKKVNWU+pXLoeOT$@WP?QAj-F2RieT$uA7y4Q&B{WbiEIDV(p_5Q@gQL3aowecQEQPoI<JcH};m%MhqC!{ut4a=l(h4<}>4{AeG8Y$ecx=7Y~Vr(;l*l?Lr|dQ2}e{&Q`_n=SAJ-{d6c#+oJTr#L<={~6&}k#2h6itK*($5?QOJ;sm)8T=uh2yZ)h3<M7sO#(~$mXZ5Bi&hG#MB-o8>G4ryYhwiwypw_Qw_1!g)gj-$^wRv-Vp(12)jet(XA_f+$n=dor9>F%AWWg~2PLNvymQ$_|AmJ&TyF}EyM*@TW!}9gvCLFT<=XxN9tGp)mA`PegQlMqY}RF}D{B#FklZ8^@*SJ#810j{*9+%)t$F)kroD`jyuGZi<DSwL9gAka$md$)=l;00F*elzMCO=6v)irpLDr^u(zsld&t_PuAsj`4#WZuNLCmyKm_5r*us4k2-4O4+Nhrc^H3%cWwE3S-s?`Gy@V+G79ke#qr~)_`oGHEtFR_w2#Z+vG4alpBfT|1zx!b=`l#A|Hm1GJQ=~fC;&~M&N=5`MtK?sQQm8rUQ6$$>RaQWgEGhxIkT>5K4sF*kg9QaICjQU8E1Dr;&wQ*NL<_qGN=TqpS<hcOg+pj17eH&-rLNfiI$`NHs#tM~V0-OkF-&cxpR*VetS(j@9{bebIS&Fm}+NYj~H(uK;>~ZeT8V$z(t5>>N{f0P~eMk}px{T{X;hwta+FNTJU{%V{tSfg2Pz5cS-AJSK@Iu?Wh0F3b40+hkCDa~wt84FP=a4HiL_;ugUL|hfH#{GM<3;GF7}*mK#w6Ofc;od$&d}o#NX$=T3X30^*YIW)<(LCBJ))1O4%$g2)uR%hutg?HisXMM)EM{`;2wUP4@($5B&0e*Tsze5#yUp_*{Pt8C>M#EyofZEf{R@wfolgH*I#}HO4bRq#a#P_F?QmxZK&>S(80{){FsSP&d0$IpHw|!$q-OZfEQ2UT^OeF<6z-CE;fWt@e<rz8LC{ECKB6XQrNN`E}WpANypvxg=xd)Cb~GwS?=ceU$ZIaB_%MCc0M*wi(=mZ2ehd$TZj_UdtZG6zQhc-R8}D~0lDd{&5#pznn;mtUOtgs%N004(Uc)(=;`}vQ%I5y`ke||a_F%6PJ1d}-QEtJ++m>Od&acX!645brmbcTGWtlTT6Q{aI)|o1_z16jKVoO+#M@z-Z0_!{NZ};N$Tknji86GHUgIU>$7~)`(0wpqYP=Ek<Qe~jrZN<tjSSc0z%pSqOY8bnzyx=uJAwqGKv)MAcSQ7w2+32G8!`uGit-ut5uaG#=X9xZL%FEi>AOKctbLKS<oZCoc40$0tHP|NI0_1~6cocqp~9ir68Kf*Fo;n_x3p8Hw|N@0ALIZGUYxM&ItcOeij>Rknp(lE0<jduws6)`xnYY=u5Ct1i`X4YijI>R?Lq`ifjFuaXu6txPHn|&jcJ+ffCcU7n;yiOP`hmTw%44igxZ|qJk2O)3IYPCj3cbFjjrqiVtftH>^AsYAfpFlL&PsL?Nt;6-q7tR;euz7G9IXxD0cp_!r??;Kz|zUk}m?ts@3}hsC69EFH%VPSEj@E5|MSq4BM}-15BvD_L#mJFlwLKAHbW>06v9{nW$3`^eeJIyX^amll(CXQ30w#rUjOD1V;<aRclZ1_(EXdoKLi5Qe&z#;N8tXNnY_|qtE}J;dy)m8`s|ifJq+OPTFvJ(enz|oUSjhGZ!?abP@62k_@gRM79&$e(ta5QB5xI(qlW>Q&dg~6x^rB*Z&12B|Q82I;{rl;a{#ta+zr+??<OdnrY_TP!jll-ZktOVEmR|^8hRp(HXN{oR)19I8NJ~yE(eiwOWn~buLivp)CgMrNT#`IW{?W@NXtzPkp8o8tB-je=)b*95K&GE-e5yWwcU_p(+&nQWdiLr`25mt2ci3^;$>QQ@RS*gGnWuQYy>W80E1l10Yg)$aQsi<FV9+-ZxX|Uf@gn5H$0g_?|W$oGw{GAp$7cgQCNl&Hr49ReCmJ)sX7-rqePd*^GX^F_8BrHg)(e!rq0_CHHCG`FUlYmXks^H#BW@QtJhcKvs{Al*&C#@<;K2&$n1%9>!o|#1P^r@7*k7>+mdBoph2kW1WVYQ_b%EOK3F8IK2>PM{V4HG(;srsIMp49*1e`)kF&3>9$pM^h0ZZ!fiXeDm)sOqMnQ7WtWS)p9VF6jMD1iiJk=$|DU*DF#tL;RE|(m5+1~&py_}t1aPfh2itjl+N~U2^PnhXfKZyjGZEXz@FyD_!+SVQr!^Ph`9A^}Go%<1P5#T#nQOBP2NAan#HGmm8Q(?2LF`ho?xVL|Kekt!k2VgS$Y1jFY)D&-0UmN{(tC{a*fqZ=DGqbbfs}K+%vetIAWsN_d|6IYvF4Qq0w}yG#Xm$Q2Pzm2<w7}m6i=+aQJSn<ghRolaTK42<yDG)gI~|GvE`~1YvDBpS})IOFP`z_Ge(6WiEDI|_<7H5Ry;M&f38P5ty#vxS&S+v=Gh2tFmv)Ix5GwKHYlBBNy?~Xx2WUSVOdLVvh?Ty#At>8zC{TOh6&<sR*Ip30EGt14IU*%5lna!jfsM{*oUordhN9S=pbtbvKk=EA&R+ejxoMY;rnISN+^iHZE08VB6LASL7+6A6YHRrb1M>YFd=XXjz457toT)L#SNLW$FHRd%kOK^^$DkdhifPzFaNJJ=~6g9`pAcNXUEwED`S~|-YXkI>EcBHx6w?XiV`vefm!B*V^jRxFP-7Runb0`yz5iDP#gUI0jssyYD|yl&<A@704#xLKaD^7JWFq?=L^tV1-L%yn5R*}q4>+K;?gCrwTnmxV=1-gJj3^F&og`B3p{--{=ZXC!(BX96PQtXVu15q*Sd}ZS~sn@BvWf~jZwmg%&qgUDX&2CB6tOfh5&uTFpR7-K87F^#iuwMR=c;*CO=dNr;huaZ{Q|Zy%ga;8+rVvFF)rZa>*NdH<8c8fc73{woQc`)&9j7HiW%?0n3Y=P*I543agr~llMu-5X0LIC>%heqbKExBuMUw=zlOuY-K<>YLu=%K7v1V#iE~u9<ypG3cwjHF%?}w7msrOYBh$3tT633p_lijldY05{0c!2as)4h2M-@jz0iazc7Y7o`!AVwCZpFF>Vqw6uWr)Jo-S@bYl#yuA9J?x>K!53)2#Bqd{al%FyZUwPgW?j^Fdp|Wv)$&8iN}<TB=h+9DF9%6At#3i6TIE`ceXTb<-uIWtr7uB*28g6l%aTI<igWH%1=p(wJDuyWq6(Iob0t7kquc8x_*le^AO#&tbM^Um;NX!Ue>a;@8|qH18O53=T}o^Olo4aEJiuZmWoHnGAV4Ln?>b>Dl<owkaPoGZk+Ui6*wAsZTl`Ek7lz(_s%S<|I52&{2=hJ05lsAUTmiBS)Dz{rM?3njgXRIy>2NNi^T+@$pJBXXZ%!Byi?32&jNO`5RBn<OlKC*ay@99o6tO;?UNjV4hqLn2ViAj~xS<nPK3b3*DB1?Y+|ZuzTCe$%o@*&oBIw0V<O!m0Y3=i)wNA2-U&}am{+d<C#PR(JdNWUkiXquOuMz&0x&d^34F<vm(+qbH#w@lM-N&E8cE&=PF*52Ix_5^3VvyX&_^HvaR|3s6Pt<IJ*!ij&^Xta$3M<Az+x~hDM{7>Y5SNL9>(xpgknrd0q_ZJH<%JYy*wWZ2P<5;m)1Kl&De{5FZO2lEiPvonMaNYNF4#67OlF`|;dj#S-k05JXke_ry<0?KT*QLA7$2L>zy``t2H9@?{|ikQi@iEIgPW%pl<^T{sS;ag~s4SQhtCKF`cPO03Wo8xPb?CDB8-LP`LDgcKv;4|_tdY=Wo^4JR2ynHa05&!?nok=_(jKllpkhE|tZbV*~jB@uqx9wtsvmyP4X|33+*`k<)8B_F+mM5wQimQ}gDU0J#Gfl%_JK*yJYfLrGR#;%Z=IYWaD%W5PLnrNGIkImyLHnA4IO$5GNiJ;a>c|k+wDKTkRD3D`|_vI67yUIIn@z>ifL6tgysE{0h8q<-~tC3-bfiO`5<?xDikn;fpiLE4y!A>K3Lo>jFdjLii<YdKc-eDwNrYDY%hB`FXg$6&l6CO080+}`)BPEp4Cx-2@9LuD(T#x-f9Q_i&*uhAPd{;?Iu8tvg6lXX`2KmpDjKs-mOj+;=UVT2|AwBF|F~cR%c&3aytmDG!*9}arIw-G&8%V(SGAG|~2)rGsq_50lP!+!4@@eeC?V5vi?VuMy`&evKCtjBi`eNlXI65uw>J-zfr;xG3h5;7KRs;U7q_L{iRA{7e23Lxe1dU1h<Qdy-re38wNk3vkxyDv02HF@ZRW+fRasSsf%eDs0<}+AEYJzKdf6BUG#87iZ>cR>3gsBW~7OroD4qlZ^QMAz!yDW(yfL_D#z!rh6D;4{Xx1iIN{she|5|KG(D7iArH-2mAC`EtZ{|iEWH%7PSb%CM}uoa5up|nXtp=`ri`gVh}f<OtB7!SNXAtnEVHFn{Cj+}<|(+!4_3+K?VCpK>q-5?lAUg}M~RFE1@EWA`lW3Efn_YP*vHJjn8i^F1r6L`%D%`jnvKUmRkL+nG#GA*v*sl0?1a2C-;_v&#zZeoCRph%WES1ubwp;a;L0|^Z8j6Vbr;M;G*tbgZ9xwoKp?mWcvg&Vw#1*!QW4iFV`h^`HTcRe(XVqTFPhll#np;~)=CjM)8Wb^s3k6tRuQ28JmTF7UtNM|3p<+cy83y2cHtn)|r`EY`B?v^l7g`yN!o1ZGa^<xPwXDrm7MmCVnx*y*_&2L1wV>of`U37DK7|Z2MX)n9V7Bmo^nCN_S`Z*d*Zi;c?khF?WSy&;jLP>*q0eyyY$UZMz;h3fMoOC__aD}10$KLYc?{WrLXMZ-3`|3CVj9hqc0mzuecxJiIWlcUFK=k3ZYq^4(oQD2{xtnlDsn3|Z+`!Vl%9(JGg4Lmw3=b*^8sM!Jj36f)U49^i%jCOz0Sdc-dUrQ9`v3$Cm<dG5ydCM%2gVeI`&Fqo#|0sSs1$rXNP|TbBkotr@~uL-%>bAh--sKTPTB;P5vH9ij;LYQZcRKvCk1Qr7@G17DSh;DSJm)WUEuB<%>gM-@*CqY2HCAze;5W@nBkKfD3hV6r*RKb_GwMB3D)OXz7_}Ronu;CV|cvmLs4r79zNa#(-rQ-2HQ^$Ux<KlEjPBZT%`Zly2ZJK&y$Hut%?hOij}nT%A3N-_yIcU#u8!*zxgyc_9`^!@?_vVs5zgfee>oAybNulJa=h})9Tn=>VU@tp(p1x13VeyRk*Z8m{R)iN54VxO}`0Uw2;2DAnZH_5UZIEOCsql-lm*;MILPIfHbAc5sU8V7gKxTNlh$oU7nM}*B;uKeDS(3z-6|E?=xr5oBJB{PuS!FjZmbGQVc=~=8My!XNIdqN)pPfS#fY0PQpOkiq409vv`w#=BJHo$37!0b9O4!+b{+fNdQ)$q1iiPp86xXuD!OO|8DSrjZRLSfME(%Thq1fKkgV|%Y}U$FGEkOIt6EjjKquJ^YvnAE%tp`-4dsnij1U14JLjz)e6|P1U$tl2tfF*<Y>jS<ufITh<*=@CKKHfpiKMcZxAXi_i^;RVI~`a{QaA(Z=qFZxSC}MiiUH;g8xwmN=3BpRCT9Lwg47D1R*DHQZ{~SpQ?orMBvC1yyK`r5E7n0KEp1B8pd?+^n<}$8?Gv1Dtl$60eIO6+pxi0De5*rwAZ3Q$f-O}^k}g=pg$WAkg@<T##%Q_5*DC7r^ptNEH+OR2$by2+rUCMaX9>^rfp9hP2Nzk=F@a4m&XR?QhL}_J|=be^1tS#el$@+2uLvn#+6d9iCoReb^B+P24mTF=qLuXk<%$8;aZSz*ZLR+62-y?8WI5iUO}`9RMBY;Q!V}I-&wDGMg!gdNqY@%<1D1auAC8P;15YnmaF<9U+BMf$ORC)Qz*-9D3F;husM2w?z;WS0ck!r5JWW~LdwhyyC=~YtSaX|PJwP4iob?|l^2@r9WS%)nK7~HB%>T?+n(*kpea{HbSy_=ci6G^7>>QE*U*w+kjZW{wFn3*1`%R+aul$Lln_=@p~28fh%3Wwqg^35wrDKS#R35CU>f<6(uq;dc7J(ga`By~ufI9YwNE5=M+E1zmWbqktixRS{3O}RHy=62VLGsK?I%AVZAw-`GfF1ewN4|X?nmW5vydy&TT7n!!0SHdBV~MShbw|9+QLaH>AK1L4O~#Z`<YMRc!Z8(1ndC&1;bb?>5&R{{FDsjb0w`ulIJ}Vv6X?FZ3?;U$N!u)ay^F9hrOI$2U-aBR8ug{Uh!?cCIjRfr<@`RPxV?rq<gBtGt`uVFz57D^}VMtKQvUNk$!9l=M40fN-8t252%tZo-z8!eGjJw4!u?p#Lsl%rfOgCZAg>gd{gKZyerIYZ1v(73e=K!d4}|n;-`dPyeTzCAq)X<_$z#Fqke-Vv?m|fXpaaW9V0qXV;ys<z>Rcq0L~FgRSLnd?y`c$Ex|TN^}h8i4@;qEx9$~U1sjj+_gF6a#a;^jIPy6Rf}e9)sPwt2eX!Ly+y4cuJ$V1du{b`ca$0)@ny)2wXtQ%s=xqJf!H{v6x2>1<MQ*rsn5?a_q*oh^!;4=@Ii5Hz;+(^+3g*FSFm#@{{?F>$|9Ipc$6k@Z4YN2hdl88zU{XeN&OF-X6A;Drb%%=4q|0*$`)?cW9x^*S?sb^Z7PJs8$<BQB1p4NM?R28CF)=nazqQSP!>3X$9?sanv$@Vka?FBRgr~Xqjn~?(qxNwYde19H^DQuU2@WdeoX&lhBa{CTA^iey#~)?D_UNjwS3e3d35Xo8-G<7oysp&mBg#)kRXU(yR#R>j)eQFwiea9wYZPMTIYu-so|8feh5Nn^?IO=_cf!|Oh(Z5+y8wf{PGu?CC=C_`9D!i{Fmt{VeIsYGAApEpm*;93CB@>!oHbt-KrK*7Wrq7tL8u53G!^1~{BMiygxHe3ir?nV`ZkInd>4V?y{(!d;sqxRRg=RcFP);&b`lHZ&i!iiotP5wh6q$+gOxm!RnqR_$<~yA$9qG}4m#r{r};{EoiReYR=u7AK{v3clA0}DVAlS22J|I*+kfGWHNgZhJO;vHCeWLt;FRH^Jb{Z9-$;zS+q6mAdM2F;>PnzP^xVO_3s4rrZ(C}zerwI012P7lh<oiTos*$#VHKd!|L~vrUp47oq}6<oh~UV7kAaCe_|rrW2PA*qlw%Y-DiVQM%bSSj#*zA*cpmO~5eW&<3x}Q~H)^JU0f1iG<-w@+6^s8a)zj1I!t6gWPLgdyUvV(#wN~)zF`-;KOHsXxbl@9ykd=909<CIGdldG_VhOTq;5Fa7QRFjutx|R>-1VZpKNS0mzmJ>O6C_D(Q;J6s4g%2h(?qUh2g$u4B`@UIwdW_IQZ`F3r*t0W%Z4}kK7^wNLJEBr-R!c)PY~cXqD!lQg4~WJH@2GZcn_|fM+>D{jrcW3*~Vw~{#6X+1`~xG6su7tI(d5_{%zv5oT4MC^72RpmxHPVN0~GjDS5;|`B|o;xeB%}&hpMEKw}k9Dch=ik1ZcV_v3@uGRLrXd|@MYqZb1)4^j9%d8%zJZNW3qi0)@L`M^dk7jyX#fe?1Qs`g-~G9$ohLK4*&0VoKj<%MWlTh42erNjrzCBSC*6;c=0*sM5RuRHY|PCG<$mF%J|mdKoof4X;dqA=QM&@ci{KlLqquhMY=dA0+1$EY)C=<d2Jq^AFLa;<9|aCq!aOCF3np)$j?GeSOW!t<yH(wldd8wR%>qbRRmoP>Q@fnIGB43B`rIy$0eEC_}cff+%KJaJ8Fev8h?FP}ivoS=wKmbr_&zVD3&jWX^($ZKPfWC$!wE~$>FkZgnCSa-qZojx4HKC#OAE9m+{O>92gy0g!EL$35mD2q@p7TWtt++m@*UNJ(R<Y$2UJ3ZH9X9P+oO|{n)md<k|&*usO;gCxDW-?S^knOChLHV@BHZCc2D`~XTKNQI((boh<SG1TGg<gxVlkX_)+cOQ^gT;fvgWWDbmo`aE@2%a;C;RMf8a`I*PZMh6OWZ}#xMWPsV(Pc3VW%W`2QEE|kjF`Kwcu~)S$C$>2F4F7&nE-ZSpNi>*`$^}NR^|16M@k!D8IjhU0g)MF@XVOFxXJ@pE2QwP(!bkkDr=ACww1JmF;y~lH22sErZ3?vIuQt{0R%MC0Gtdv?Tvl+dVC_&{dPDPK!4+gicC`PHD!aCq%yHMeNdmT}N>okBP{$e!uDqal-8UC0ZwGiD8j<l8JGBIw}-vmWoB|sI1UJy1FGoq{8V9qoG+~+$Ut*-h})l(Yq{S*iDe#r(uJpAGkNf_^qS&tA6Lxv2aC$hI2LvxLsflL7aZyH>RRqC+N!WhYFTK6Xkk#A(;C<LQ@v1Aur8Z=mPHglsj`XsR_OhkHb)QuU90eS%~H3bZ)#LK&AuGqP8H;SJYyGY*1*+@dhi}1X&gVI`9*{xr}A2fF*M}7lS%v`X?S%>j#~b=d6(^BuEB~+s~l;e2VVpuNNO89m|?s&eK<U<XO`G=Ou1sp0t<QJqzCI$JyB=a^)Xd7N|1SFMK3-qUV!*NkX((WW`p3<NA{L$n8mN+=D<Zqbw7DB|IC2xj8ijZL?9-q96hyu`f=X8mHVUtpZ)WaN0MeHauFy(hxPdh)A;b@S0t2WDLY@&E+*UVV-8D3Uwxsq<Yo-@Wp2m?JsgNIgFHcgxAm(GBC&Khv_-j%Yu+g_sxF0bHd^y4b7JbUstVb(I@Dl@az0@YNQ<InwqBKnvbGL-(wQ?MDi{B5Pyhg8)tGY`x#g^-LcsQhyBVb;y$-VIStY|<#7-l+!AH0J0?SD^g?^>(1BL<1Ur4gdbSiM@@cyU(i>-YxEHC~Z?X`@1+1ksDh<^|;;1X6-zU3)ko5>J(<$#K<^+rdNas5x##Rt>3G3%TOi?>WKL`lzS_P^+->0>=s@<`IvuZmrchtlOuYV?;hVd?Fr|~W<;$Ncr3JQm+FN_66nNHkI%A5cRSTEp9!$yDxal#0NFWT^k7D|{y>X6p}LZswyE)s=e8Jz-J000586b`$dn&EPvV$0tk*=Lhyrivkt4Qj~V*EC~zP^^q_-z2pZp<##skpYYZVDX6qgBWo82(9o)J9bbczm?l04O0Ub#Z}Leldjh&o=N1_lt3DZ2g__pOH0=y+t$7%#f$uA%x9jIx(-|TtRuSO571?>^Qq7)xHQ#gJf1B=f1`5L10xSagje$T*~<@P@70;!p=_{;P@y*G!FQ0G^ugv5Jcm6RP5F3<9Q)bZpru-ruT13r1H!Oi`I!M_?lY6LOsByEix^<HOH6wuX_=-Z%R${cvwpBU6`FxLhY7}rYp8!0To51eslI*L&>*MA-rit<pX{)9gV%IIv_IYybxOtq<I^omv(@+|Lt%fZfdG+S3sFK)3pukN_bNIJaFm3eivf$uK)17?xujNH(#=K_#pVfR0_mBEG0f2gnjLSti-2sz+gDt|e7DNL?CmR6F$^LzA04O1=jGS`fA<p+40(mqKO|yPjPbio*=IGZGqML{mkenghr#7jGKo>=Lqs}7AR4&g{C|M-xeo>o{A!H9f@7?x`s(F~kh&CK49h#HJaqojNhxV55vzsw$ev&7+Rj%_MgUwR>9`|S(!2vCkCueqaXHc*6_4tYJ27u8u|tvLZxQl{;xSLuS^}rv`e80)4u!IMg9{qzx1I`1Jpj`=%?sDHs-ICT`dX84s=UvI{k3k5DhNoSmp&@)vMk{3O}&zyA`xZ~NYJLwbjjEsI(wp*M^Uc`iH%u|ufJHp?5y>dnzG%JmXmEChXLnkJmOq_r~N==KYhMS6l28~0491*BRGr(seGsKPd7`2z+4d@M2Kthe?qdUF>!><CUO^<W&+Kw2?g#V71yMIU>ledX*yOV*Za2~_ot?@Ag;2Wk^fnbM;B{frY>!%Mur!N0~(pNC`h3_H0;B&3ubs(Pk122#h$5o`jXUBhlz-5i3G1j%lUDOW_LQg1O%KIg2_j@vGdPbI=q}tgHNVbDu^K12JpfZ9JU27SSO`vqlP+a5jq_4@iX(YaS^y*U3dq*L!7~7&<XLn0y#D|SR3~5<KE3I&6btxPGZo_fm^>0qPOT;EgVODr~i6lJXXOR$ZdBDpw&{1MrLPVut=2_BGgKaPj&H$UEqcyu3?*sFUXUwgi6xk-b9K@r{xlr16pnfi^4@Y5wfj>IOv!G+Pk(~h~WU?1lG&|oe{FZ8Tl<;DsiX5Tqpd@kt@YL1aju2)Et2q?I5XIiWmE*Yqm2Ylm0Zm>syTXEL*v9mS^ipstyu)bNxcLGzXdXvf0Xwwd_zjsx<a<2TqA~RE;S42qUTgw+qwCsM7TAh6=`&%`D~g&V9JmK165b#(sgjsRis))_ugL)6o3&%WPn_k3TK36p0R0G!e#rR=SUU%N2H;kxY8)D}aO>;6U#vO;P;+Y=(}V>CbTiwxPOe3x+L-EfdN(gNlmWS}J}lfM@RCyte*hHy&G~q%uHJCv#v`ls~6r9`QVpOtb2#MJWs>WX1doLl0SpSZ-7h0W#QoiO2KaxDIa;JimP*khC6X8y_lY{l8NH4s%ZWXd>~>IxrrNYt9D2M>hGQn+D8n3o3zxxNKMoLpiVnt2EOEXO1*C4yLylTq$ohPv@EiBtakpbt*Yz)&n)5^hWh9u{;XAD6qiDZR_ed>zM_gf72)|%)rDXp^Xs%XpheY8484X!o~U}zMrR5(^TvXLJy*vseprgTgO`3s8c0hEyh;&TDixV<T?vfBQjJz>{qEkdyoIR1RSITu3u490ru4K;re3Cw(4Vmt+haZl?5{fsmH)`rR%Sr0736~q6BWJ_D~(p1mwtOX8L1jcDoRc$TD)9Dc~6b94kBR7&!)zf5i1G9a42-m1k>n|La+$>Q$eyResRB?;YCYz;HPZu9gj%)oaR>p=dUi!`C9vT=F`W$Z;omDZr$Z+>&Kuxk}j(U@ZKgF2?@lkBC%<k7H={y<I3_AMLOX2KhQSY?iLswO_2H&idLwup=ijInWioyjT3;#u8{7oeAOR^+k!m53<t*gxpUrt}P1|@&^d*;Hb^pbA6fM!WL=?of;ILh3cP$xEsnv5QVX-ng6n^qdqw{V-hM6@7M9L01E(vz;%zg<qYWy7Cb=T=<!L6AA`QT8=c-cSJN#PoSwnN6G}pbhzeC<Lfv~V3REs2sI2nH=8ztyE3x;IRNpMBQANbH*#x3RYJv?~w=Qg+R|c|4>jdH%35@+HU6va|G)9a}6a&`oV|Zl9YrrOk_4~Lcqog)X98)v>l-d2rUXTyptE{p8wtk1?Byl2j$>7tnc(TzHhqI4FD(NKyi)#+KPj+7~HT@G9pTX)U2VBF}ZOD=)<;g$G!ab|b?HcHPHl9o$j=V%TdwSH#w6%kp<L;<Us}Dgg9F*M=4<o!>fzpOlEWmXx(LmrT#bDFJuWpD!S|qwKM!q_3%y2wbsjBCEyme;n%WxX9vhD&fK+xq?I#lh}HG=L#aapW)6;Zj}W&G!BnZsp~lkz`%8tiDc=#3H^#FDXnmTl0AbEHq@oLF8Od48sJuktcma<G@y#;fTV8^#41*p-VHr12A6Mg<fv(0H%qXD(PYE^f*jN12X2!r29TStbRu1+E$p>)dWpLVh7P18X3l0CKLps1ZPOeZat)Ojl?w+3pQYK<-$2M@Zjhv^g?;3E@a~&*K5;@bCWWK-*92a+#5GMIJ}vmdsx#o@F7nRve{hh`$l@5uik@aRhT`w8tG1iF8?y$P?Er;ozk11V|(QWek63=wxE1o@acloM}rMhj`vcCmQ9McS@$y*8N!xdr_^HCGNCMT3N0_mbS(;+u4BDO95Rb#{6p{*p@DWu)`!Wpj71R2<q4h)*pi%ZHedQpfXK9lK^!LUThyBoX2wz1n2!Z-MOtSedib$kid#y&;mVZyo`8Lyyb`8XohL!GIY64C4J<lo7}SDz62=5W<uIgN`g&0Z9#7+j(s^L`ik601uH!{GRqhFoD?n~T;^4$6cgS8Vs`{VIa?B4porB3`<SQz#a|qS{PdW!k#S$iPGJkNEh4pG)L4W78Nrbv^gfNCERoch)UdQYiqMpR2cxsNKKyr3KNj`FNOUTdr(V3;RvaYirwub&yDsxRp}X|#TbV!#G#H_=v(izt`uSZwln`<OUn)P10=k)F8$$Hnk8cc&49gc}gq>#v6bE^9QSLK-sE~h(@^r(e45400>jU9eC_WNa3VCVq3HRDyF9D?t_>0s*Nbp0NF*4jq8>@e?Z@kmmMDE$)h8SBI3=I76f7i|yzUQ>`ubZ;d5eX!}9za#qoY|mAG>BT3DJOsl;HU-Q;bxig!t8t0#326*s!9JO28xHXzlRAg)vJE#A5s=!_i=$9?S5lL+2Tu+EnzgnBjM_jf^@V>q{)5?7ul_=>geh3CC!eZ#Wx6W1;$#Tyx9iiR00Vt0x%Tnoz18IBc|VyO|tDqxufR$IY0Sg41n^BNCDmA-xXOwXFkFh%I7gYNw^J&^2|Jco-0S6uO$!0o@tFj%zEIdAPWJamHh@JO{!vDQ)-%s(^{UTUn?`s|8A59DR6;dr%FKiPivHG+xT&uP^`9*J`qt_if`jDc!e~W92j~)82m5?fOmGo0fAMdQqbq7kvTQ;W)0_>SssU3kIB@XB_q9e`kO_VkdN<zItfp4<{DAOKySL`_T%>$FgpWd@hs`GmGq~|g+EQ1W|*A`!W7S<`nIaMN|wy6Z8a(XH*BoO0%+_$>?bn{?2m^W2nsjIpps60UqTiGX1UynEJ?iy&R@eWzf^X~B>X22r#1B!)laVOVY@#AD2rpsB^ZS}v2+ta>bcrk<UMEsC$8?xbp70wf^&5E82BBAS!W#7AU>wnZq3p?u~(J3Pm(>4J7jlz!CLT}ozBx8#$dTy5!r^gg-}z7)XE1mPL6#?^#B?cKV(#WsI;E0Q=<xS>+FiBOdXS6YQ4NHDi2X@F2(Q*+dedQWrGl^QL1PvVM|E{MRiRapst^;y?BMq-czLot+X~pDcM0HOkg&*fPcj~Dd^`$Qoy9~E_f7`fH{%POf3j2yn#GgajU(@<$gYrI3Z&0_i$=xuBR{-hE=hHR_6o19gSC}xKaX8dDKXzqpw{+U;embK5n}q`9${xA(e2SFg;%$5|gctgoV_OS-`AD;9|3-$kF*Q;k@C*U5}x&L|Q&Ud^4Bjo|9cS1jhHERfeX0d}S&;_Ck83NBkIl#W^bTCdoS=Q0D<7k>lT=IrJSr1t6`j8hjRcAFZONQu8@p5j8syZlKpJQ$@`)VU1eCs`cbqw;YckQ7i~TlMlCpaw#5WT#ZqJW^cDksfX<5z@Qw*l=I#t5t8I#bL@4Sv)x=Fo!inPFeoY}NBNR^BkA)l{n*vGAYLQP>_tM35wSuLFb0{{?0HD7zoR+JMhoP-*jtf#c*P3?#0=yK+T<L{i%x2q>)z8h+X^WCDDB@&_B+w1M5glR>#<eXo_-jxx!9XTwP;?$5os5$EcO#XOIqx7#Ov(2PZ96LnSm10m1w=*2$QGMmyB5UHrp^^pdoB$7C14$LzLuE=d!^ehKZc~XYB+XHkx(%#yG;k3y;XfLy_)^;5^iSdI^=d9FSH&Eo50bPr1uctJey44}}R7;!<IxZ_HD*n&vS3$>{|z;0f1gmwLX%nfXj+DbDrcPgU*N$+@=@kD7tgS*YQ39l^=1Bj9E<GXcbgn`6>5uN_HTX+sU_@_3^{Zr83rm$mgIU_6+qjInd)4LpGR`Q*YC6gg?VjMKq;-f0;ndXghT4hw|*0?5<f8lS`&T=|S-GgLxK{RWclq1hNvWx<i<JV>Ibs@LdGAu(8FydAy|rZiEZL#OZzOp~jYs!*oDqi8rP5c-OvUXHAM6a~=uLc`M>u)X5jj-V!?mS!&0Y#3zLNL`ID&1+z${Y0>~f5r4n^uIEi=3)}4uB-yRUrVc06J}Z%6!omz_z?l3Y@Lv~oqYjhU^Gk4{Nc)A$Y^lO#;z)ht(Sel%8-Fp4raoU$Y0GhV1aB`6n(?jT%AE{W_etQ({w`SoM~Vh&N0U##xt=cic$(ma4o18p!k;{PC}^M(+Mo3Y}++8ZO*)7eZ^#kZlSf+9O6gCr~qUcreRWtd}cxZaa}l*g04Couvs;k|M{PGiJwbVw{fn3au7=jrX}!*UO8C-<^)lC>5wrp&e+OHj}me_938*!6yuDc$6G?vGZ?<_jzT^tb4N*YCkm{vmdeEH!Id-A@aK+oQP=xY9GIHU<Xf0dJ9_p}12-2VIH$o%^bc28TZH)|5Dm@8=1$WFE>2dw;~Fjgs=CY;@*QFHa}3Nw8E)gh|6qukIc!zS@(jsm`jt=#tLY0IOGjvZVE)cS<1(Oa;1=d)*{=bt&(Ab<vt3+KhC#El+;7hiyiXLoK+w8)1Wjtjk+5ZqID)crkdO&-c<|D=7b7qLOcl6kLBEF@!Ms^bsLs`VdrM{NtLFXKr}IK?0=dcnhJYAeQx=7kcHAElQA~?Rrr0R9(8wK;&$=8+lAgv__W2~1c}DFg^yFJFJ2E24w(epL_B;<z=3QE=FJ-b38c1O7n27jJe#(kg`1mGP(huOa)?kg0T6A^<a7B3~=Z;@0jlCLj^r*Ad>{_BzE0H=F*uhCrU?L1B4=auJUF!RG^cg@iK^pXU9?q0{Ay`BR_&(4;kEUTW1$X*1Tz1od;=qdyP!%<ZlNu%3yHBf(PBT}=WSh@e``6h?lp8H)(T*_ml$P!t_ytn&2rgMPh+@e#uwdoNehBB%w4N_<rQ&m)*zrgRZ?raNxgiRICoQXf?t7)XD&n>Y_cL(B@<Vg0t`#20cvO_!286p7pc>B(fe9``5=F+hpYlgvayw?H*#-Je{yIBG^La;4%ThE>KO74+mTd7aw-FR`=uy;fhbtBW?fmWX8nM5=MIO)^aQ+~&&{fS`ASL)b5I4*~a=H|9=0FSY>?|kgPdR$YU|e_quR-|{bmkMDvJt0slrPKm6tFHg)Be<kAp>rftHV!Hv|=*%m5L_$vT5X`5~ZOe>+9T*dHKtkfffw}9J)_+)c<)+s#EHjL`+~^tCQ$$HyU#=#8H2!PwHa^SWtp|)!&k={cl-fQtMu6;sZRTjTEBD2b#ps0pbK$C90p0GcgphsaP`uc0mo}bU4m25DWSW54H-t0UW0TV!jVsw?_EeeYUfPJzhBWBF>k^o^>Lf@%z`baMAuXdx9C@nttM9M_u7faxYeI!l&P4@BUpx`l&W!!V>)V2+BZtk-{1^2fpLHFkRt9U!!O?+D$~5bcQ$f+fB@^+xJ-YeRdj-KrmUfkB0^8Ky~ZMY1{TM3$Q8tc6ImVRL*$B4JS2tJ4c4xh7gwGeN|m&WyZ;$l$`(aOvY6rVR=bv{E^zUweNyM?I`t@xa1$S1tSKiGZ{a=7U3{sr_43uxvZE^K^<L?P6=gUuQO#1lL5qYfuQ+&-d_W>me)V%e3+WXB#xl;I@<EbKbh~t4e<DDgwfyf+{EFCR*K|K+|~_0*w8iVSqXk<m!VzInl)?%0cX)&7Og;SE|$ONkRR(IDPyrYl=`_rhScY&Im(q_8X#w%I`TT?_Bphi>BeBIO$r&_fh`Gar^mZg?U)7OhK4@$+h|2hMTfrG(P1SZk+hy+N;e+H9s4GHt!WnYjuX7dy(JAgbU&$u&OMW(3{cz=wvoRRHU;LUAk%`&JuykgAoyKHGMUMiM)7BWU)eTe0veP161YN*xYGLX;Qb_SD^0*_KENC*YVGTD1}{>|ZIdE4Ye>3rURtW9DV#k>@)IcXzoo~GuI?62@IOkv3E{YA+^c<eib;J2?cNok=0I5(C24s_ajqZ>z`o80-y7nc9b*KzG+Kt*x@;~LL$ktoY9cQUYPh8tk_+QTi8`hYwdEayJKtH8Jj9R&XOb^_U4)N9IQYj<x&ml;uwr!u8AUkNM^R{MXh;~ei{x9)T8Wn={GZFlj-g0RMHVHNq=VEZt@U5rNGxEm#S9#eN$+O=@#VJNqhp=qgIl89wC*@m$h=~jZzDh+2nIL+;ge&ChlvH+!z31!IRCTWM1l*mL%47nC$~gk0A4u=K8Oa}BN!7R$?uK(I$pKWwdO1oO&LCfl7l}VKiK&)f^`8h!Z(+1>w%sSXm#UbjaLd7*YTKONX>>W6Ct)dHfVtAC0*3NC2D4A69D&j?Q>!`bzknm(>+z0q=>;{&_bfHFUtV<*K(}{Os>_UV+28(4~(gV4)g-A5{75$+)yG;epq9Q<<|obQ7&rb0HE&~P)af|+vIzAOyiw{Jfs)s4}}7YM(3lxXdp<O)1llB4u)iI64NJL=zo>ERfuN<vUarr>BT}gj3>4QYe|z}I^#g9HM%UhJ76~;$za5;k1`JX{KQ9@pQ>|q3CXENi+?Mb<`)(^|M6j1<!)fBg1Q~K%BfwfN!bG4=nxUo2{i=x(1%9O$5{Jh)(tD}sV`UPn%bmz<a$P{dOyiJMTne~fJ!KX0;`!MRhQWHkeZnrI?mTp?pFs!ZigC$g*mO|4h4XHWbp#uj6f>Ug2C9omk&~kz&&&L9;^P+10x^UeS8s5iGN2v8VNpk?b?5<F<cQ~m9dFOr92YHa;}g9Ylh+CXQWuR6r%dw`(nHdNct3O#>1Ff{gb-Tpc;7ROe!8k8M1(8bc#UByR2<C=}y-9{Rv7=2Dw=5<ZT2xag9eypw>|5!0Ye|ycY0Qd<F&$QZSP)x-h<svmfItsPJBYcl-VS-uL~k6FzbEa1&K^wx`yynW#*JNGW9!Ig&zJ7s34|$IJ1eQ+TRs1Wg2F1i72G)X|*%wZjlWw1B-_gcPttM5GJ`&qjNsKXBnQlbE3d4Lie7ph06kAg|A-1!7=^abN`IqSL~ouE7avGt1^jEe?RM8Din|JIl*c?^0%^ha3Bi+SEqm9g%ZH{tiQ|#P*OtP!%GIm?;cJMjow|8mabr-OwV1X^MrIVbNG~A7?$fc@*F6XU+6~WoPPT0DSH|t^fLUo9k~M_tE#4Z(zcG&5gI`{Brpzy@XPCW)9qamM)(&*V)az1O*+2dCl3s!#I1_ISdJmc<p8U*EPlddi}t|4lrm0Gc?F_W##&O&H3jT@64ZSY`)2we9l?&PHC!yA%BxwlSa3R5Cc56&YP=q&fqTd1@Qm}46FnU%z?R!Y+Ed*`kmRQr_p?9{`<7u)Z8RBZEu#xG9+b4%G_{oRH$ED&%-{VqH9l?ix2r{wc9r2ws!n~v)*cX49s;Hf`_a{?p{@AkXiHe$Q~W1<J)&{6msv86`SQY$FWO`2(+0NO)BCh$Mh<_Y$ePiK}#GhX<;Txq2}D}k`zwTCD)7hm2yu@-3o2x@v>Xd#f`G!L|idD15T9KCXi>PyB*l$H*E2?d})myS6MC8W#!p*YL94FT=B+NU$iYR-(IoauJ(DI&iKBH6bhImfPlye6Cof6d=%ip*=RaGL{fwlpj)br%`vNXdh00db=-`H#oI=sC<Haw-p{>Y1`Zvl5CrBIVEpMU=Dy>;=f3+5?`EWl|NCh4mB?EnXNktCH>P*VoTpc<ZTrm<wJdtFLQ^Lknc;>RlAa+6$q-xNF~&fK42nH~9e*vXL}oG*rr2@eZ#l2K)w<dIkQVrE9*Ndw!0;U$D}iBj1D!edu;p6ZXa&iGn3-o;=3U0ST3fKX#`ZN{M)Z5Vug~JVrsdUYo7;f|Sk3sc64kTXe&=51{JWihzE7>aY_!7tJ0Z4QzM~cT<2*I%vu1`f%kgKg_3Q^CVr(!25!SmWU|4%<Rt)l5$=btsr*5U1YyRP*l_gUx*rq8gwNu`m*OF-#yql4r6tlB<r8({}5EQr&UOAAV-?7K7zVoho_n)MKGGMMO7_T<wN-y=7vDQ929dKs*`gXkc{vWoUsrGZqL-I@|Wb$l~A`YT4AVh<mw0eT0DAd6`<f4ve_7;&RQ4~c{ER}X?qiVcSA~6=MGlnEkhnFeHN2)9XXk~CFyPGJ*=_t@YU>H*R7^*Vebv4ry31vFXIp1=Zo>bxq?3mPpsb&4_u=(%+ga{)Kh6*2}P&9D{aw5}Fg2TJ!gd&j0{IDBzm@zT^Jgd7jFXxwjpJ%C{SdL>jS(u`yCJAb}NTNisgH*~Z-XG8u_r_YJ2pFkK*=>tRp83KB63Qok_Z-^R93LQxFoBZeN&g43mg==N&Xe%^KtT>Kuo9)(noGHcS!%s)DOnhe(#D>9d5aq3Y(@;4&2m#R1EPmawN)G%S85q^XyAPe2aYK2dP)o5>kw0&t@bRY*Ir1R&iJX#^!v=$`&=*f=*rvNuKTF&tSCb-?(}<n$L*Z;*-Jb7l*`!zci?Ql(_L6|m@8@lQd@cUqxbRa%-j4QXKCI_aK2@_wHMRcQSV;PTl;qBuVM~|W9`MBjZ!mDJG7*`n#0}(zrb2_;DOJMc0NliAN@@8Z#Ejv_ql$?(F51FmtJc->fxU+r}gc<mZ#reNY8n0xmxS#Rf{<{eXFyr>lfEnU7mHZv^l@CnL2St_e$;1WOT-4f8($IrEV!kZIEhbyLQ6_avcqOiZT5Ti<hSyxqX`Y)SkubG#j1q$N6_LneX_lXZ_3iB3it;nS0;*^se>_g)1d3p(Q@GT{1V=$4Pe|>F~_;ye`ve{x=`z{suW=KnN#=m$(UyZ#bT(Y4!+5b0TBW*sb21dMl>b?%${|QJ{9)2!o|G2WGhtbB}wLX`m1Y8lfog$WsC(Tb+~`h8d0FXWOOu(WZvYxmk!ru6mJP+9hm{MqaWT6`x+wEm*k8kPJs6EQdTF{ouT_^s-%M)zt11BpSibId5}n`j-?wFP9BW)4M6KU9`)8H$OJ&``nl&m-<mR(LSVOyg^s_6rlzhH9Q}_%S0@P-?JVXI3l~w8^_j8a}Tq?z0klBCeTpizMX%$R!7_%7B8zvPDfs*Wl2}=&2C$j8<&pDP)e}yLdT=c>$$V#KepCtQDZOD|JU<0?y}Ik)Kjg0{y3cKJeuY{>f`rhZNuLkVc*>n4Kb4)rp#KgCn>Y+6GdB4=7`*z)GYpKDQLZ*OcvRaGEeB!cX5*`PWzBfX~(fk9dV?AMstMKY1+^(zggcH)2DK1?2qP&D~)qb#m0HSeL3<nzgo`MXfiJuTTq$Yai1;OUTxls>0Dh-e!ASTGwXlX$BqVSnTZ-Z?k9h)16~JRCKrmd%_2{*O==i2lW~W)xtiZt4T#j9yZop2$d$VH(d_j%Qv3$@(m26JWl0JF4;JECVj-vE=L3p_J`}<>qyY6;jj_gFyBCp8I+n6jJDMOXNu^TMM{rj<BJDkTWh0sURol_GtEbn#rMb(uQp@?{6$_S)Bp+;!MmqSA!wPhixqw2V)1%&H1#LZG2;R*$E+h$h(oQ7k)KSkbeeW*Yh=)env{dufcyHWxCMl@L#OKFH=*M#n`f-waG)_s<kq-SG-6a8#0Yn5lY{%$~)|jH0Wkw7VG%#WV85!vu1U;Crfd&s?C2*j?LI4H?g&;;oF#uw$>=6_u9ZRQ^f`XnvrX02dVpbTZ;-gk8!CHN47tK*#;`Aorm_YH7>2J=7ObFI#s_p(L5#elHghR4fq%3obn9jLDDHbJ|BFRu-0;iK>ufnC>iQ;S);?_K%%?T7F2b9>G#R~L)`Y4QiO*=|v`E|ba`@UxHUVA;yYiFy@`73Dj$ey$I|Ndz#Ak)}kkN>JU6VKTvvrVJQS|@EX$DYP}&TBe2-er%K(fr$y`3JX^E+$;Q)7njSlFU*+pY^ks_Qd&aOipu*y}OZ8DO03WN<c`G=p|m?tIx75v#av*yusC8`O3CXy1kznm#L@Gcp9wfoHC~+nMgJ|%7}SLzE5C@b}*%m#tHrG&jz94IF<nEpgJ84!<GbvLbQa1LY1V>7<zfqJ`=yiSkSVnS4#qg(oEopBDGXB=W;Y%?(jIT>2T+vUBCT})#%M;g9>-%)SdFpcPrV4%$O@Pu2DA%HNA~;;^C7_r6|dC;X(!tV_7V%&NgRfy5&X&tj5_6tEKI|T`o(-EF}fp08kRqL(w>nmdTxf8OIAMNcl`E?hnaDAIubs)oS^(W|n3C@)c}?#+^EmURk!{mhMvN{?b&h?Xi?|pU7bd&}NcGp$Uf^Ea0f2%78!u7u1t&7NCuh9ToLh>Zouf3tcF%l$k^k+o`=lCofBn$IDU_MU4|oMP*Z3&QvM%Nph2q+vF>I6t^f&59t}XRUfa@$vr4{6lSr~EXPgaTCMuN-5w5QR(jc9Q|&_XY=;{DmLt>%J$z*)Pz8=yAkv6eC>kdkgW23z8uv&^G_({EG@}F(GH78&4;{SF;fEqJFd}n;RYC%h`_<}<)0@__JzmSwMZk~RC|9XG<s**Jgqhn<8?;%dQX}>uZIly~lNq8OOTtlmsygAQ0#7H9X`4vLHi-$OByLH3X0|n&Fqy!LwRhPf3UFQ&!|MKcQYfDt4hn+!M0twJR&fm#+9{3-IRYR$&H`RrWrHdoN-|fn>_npDSfZRbiM_tPSFXKY{MB8O$sm{jb08`OIEGg-9xUA)TW6fVis{CT+Q>8KylA8)r~KrpG8MXsliH}f=xxcBZVtzz-c6F?ZUrnG-~00`9fh{?x4-m~wk|U@l+RJB4Rtn%vSPcWmM6Kb*zm@EbgsBO-7K|QNZT-PMPA*DxS@D<Z}Le`ZOlt;vtBy8>Am6YX=nL1QVCo><z;sFGC!Kad|$7|!D-l3VX8D`r+ii=s54(aXP4>9rgiJf_5H(8pb1b%RbrVFYsc1<3W>Y*+N8x31k3|VE%rQ&JA6BodpS&7w&U~lGJpRu#-uLm`+h&%Wo{#F*^(e>TuN(V(X5+FKW9w6f3Cjw-OQyhiImbw$5WU&Q=4U$8z~^(NO=^DvG)7f?MmG#FE4Yo)+_tFoVJ&4T7&a%e9op2kDObrwMWk6v1-rLINAE2W}le09M_KP^4A)GMlBHX=*6{n$giz`tyd9SKie=uXvL!%r(7>w^!az$+V3K6nY+mz?{YbdZZaZHT4sk@AVrA*8j8XMM`j(i(-!~R5?ihWv)9uV-=V}siSmr~{X9#X6SKb8Pg^e5@#PkGEeW>akXZVz^X2AyOI1J_!r5pPCNNHj<^%$o+D>cjB(J;6k!aUHas9smmV*<aD$=QHTc%31fdeOiWG5h<jS8_Ui^XC+{>)-^_OZSnQs&pX=vg>2nf2YHqREA&n7TJvlL@7bqh<bQyw7XBrHpSVR5PAe$~V|sg~ICR8-(c#5KyFyxsxt!@654d8Qt5ZdGtM4VK{V3B?mR_Q_D?q7#<WV#CYT(jr{cVElUxHNFbNv1!|nkasZAE42l38m=hF7HUOmqWS9XoQUP5_Xs|$|PG^=fkOl3OLeXnpui9?VJ!7LfHP9zx?I#jt939bSq47DQAZ4a$(Sl`ip@SAI)P~GoWRBV{mzF65Q`?`>Rk&CVz$A?tr7>uvXYY_=7V4TV5KQD{H)?XFXCBmq?(KS|+~;1&^((#Vp|yUs!#{n+inelPbI)?rf6PQVL1~vuw~dy-w;GG9QL%NWn(KtBP(fGP3Uk*u!KYIP<G~mWYT2eeT6wAAqQ+J&28I^4gGQ8R8TDjW-6D}{R95e+_G&TCnqrUB{^GU<iIYvcXl1r8O*hoWwC-iN%h0uJzRa38c8SFj(Q%qcosOrdYlkbO6<G32b;{g=R38;kXPcUnY_&cnirU^7EnQS2>JiJmL9LOC9}-A*q+k#W5XEc+(LH;UHUu*@4D%9RFIM7W=J#<RQ7ma-#1LETK($2=sZ?Kx`fb{-fW-_I1QooPA`ir!0Sb&Ul!3X75HipQJc;(JBqN7XDMr~r8t0r<<7%mKB&CSOHM&GD7YWAkDrtzAlDJDEsT6C;A&Oh&yOtp*HA<0biagcf(V$LD&oGh<I~|dTl5{YbXm8O|B6msx0*!=7sFFxyv4?Xe?-GRF><h`@keO*R&CPfk{GM7NNC<&ca(!COk-*Wmy5tqOMUi{#Rr@sCr(3if*8IlXjL?~O%tRk;`Pb<o9fhx^Cig4t^azLj<>I~fFVI6Ek_3(voF9uTG|r4XVXk{!_%}o%&2>VKxbFV&$eHev5d=P7*nnEMZw^SNWJKQ%R3Z6Ut4VMHg6fA+{^IcO5LPNM%_a%SXi$XUj{mM^JnFZxUDaHCJ2YDJ886=tkDz$nu!0RPM!1277+4751kbg?Om0qRC4ll_=A@U=$IJ9?hcTm#73eZw>yWzI{VvrD`p`xYNzPK3Drfb$DVrYukmLNAWoQAX_F`_1&9i#jHWOU^(L<hFjT*)pJ$rRGYgDnKwpCPK-KF72_2qI}O2clRd(M?(78dxer#RQ5hLjVA(LC$7vp-WJQV0IG+gl%{+;eYwoX2%3jWL`j29YDve8)OQ5E@|4xp=i?i$9yI4bIZcMFmG>8aR+$TeanU{!b7L9j0S_PheQ3@-*5z4|1JRnS01RTC#`qko9saQ?=X5w6RRucGu)_Q{z5Hp6%nhx7qC@ldnv^$33;}@658d?y=FH^{||8>TSg;r{?a4mOoG1Rq3tLU#F7@Sw{vD7)rzIKB2s0--7>UA(`VY+j^~QoPA(I$FV0TA6GWQ6Bn|gsB||<E}H=$fB=&~02mq&NJR3GOd^u?;RiHB3lT`r!=wl$l8I;z!Z6Yx!wdogBQOFmzyJWZI|`V0DW+^HFgbCjHH%b$u8YVeUwVuO4_IBErrQQ2AhY{JCB+}iDvOYW7*lc@nTQr6ZWi+JnJFQloGtnhA(IF3`Og;zeG^G$e1LA>Az{i=iWceSRqY`_%5dS_&^1~gvbd>W9j{Rm3RF_eUMWeHD$7tDnXoH*C`s#6=NyYrNRmdm@Z1*_eMYIrqipUCoqMGCi9_Bg)c8o_(pAzVsi#XP<5(vLfx{L^Uu1$6>3BGwwHxKaG+QC*J<uop`3q>Ni|0wbK;0!(<z7TD1uIorw8dG<)+!`iGfw>&W)%3s6hfTn1J0KV0rf2YU4SQWrNRx`M~$en)3C&;f%puFr4b5@5YyBX{|%)nt{O=ZxNLEfkx;Ug9eJB5aP(>Oi<-=IG~D9aYz1SHwT2^09TFps<c2)J;WThB?J}GQOdI_k-w#Md=LH~4Cnq{X8k&5%@5E`w^yVbsqjt-)yWoGPIJm6Y<j2i!`F<h{voP|^0NbM|+D@J*d1we2dXm@6U_?$R2a^9I;NlRb!+*h&hY;E|20_!7ua$V~WZ4G@8e586hqgq6VQi3v){<35@Q_AS3N5ZN<)uXTqae#SQiRSAwX7*bq@_GW8VVo_85CytccgH^K306q%=h?pw5X2AC||q08wd&(y^V;E|F8W;q2Y{rwk_(Lf>IrOz>nOpU{E%NXG3)y+bV!n#~hr9$PGeb0J8ou#$v=bSpiP>-DGc&ML-NCVx&5sx1g@gSHn<g0pQOs!c*`9iaE!(qUFNIM{Y>XFB7%HEn_?<8LbU;ebW`wT8|=5Dc&f<`&yg%^FbL7ii94=dE}`{h-}4!DIou*pcR|K_}R~MC+}Rq(`d2JXfNYK-ENld3RnW%H3Q#s$trLa!URFC|5@hR73_0xu|1pO;_!B=_1Wq%QJ2BDZ4K%3AuyzvVX1_T^T{iU4HxM_dl0uaEtm%|pzSHLhAnvO@%{2V<>kkl*3q1LcI6ipkp4ez{zs_SEsF9IZUue~I6Qj8phtW5*C?II%S@KG|0&jM;c|bVL<dxX5|F<iFgrkK;`jGBh_^_o3t_g-9_6n+3HLl!Erlt(5uu$}^nHBW(o-4oRD-XjPqJP#<X{s_Vt2T?NZ&J7GnB^|FyU?8qj#PfWptA_rin7D)?5{EL(~3m^eZg}`9C60*a2xxuOj^^(Hpx<CIzwCQ2@gO8Ml<n->g4e>|xg%_^I=2LHtRxMID$xB>p#ZPyf0~On0_x?(b$vP<Hhfr~<W0y-SGuF-+wRI+6yf5dztG-Et(WosP((6`L8Do8;qWi!_oB9I_pVE(eDc6ON3G3LEUoHd16~18gp|yKcYmMxw>6oH7_fI8tS|p?$KoP<(3bIJ_^mh{N<*CiSb66;aF!cpJbLK}U*O4!1~RnS#FpfwKG`qtM2K@i6^M))fi2oV8lpo6UoYkgg?;&>p$Wi-ZOiro@!^_bDht-Ym2-<Xp8ZLp~<!LJ@mRDy(pZ>~uHpVHLUn;k?ZtEi#7D>!1y@K8i2HoKM;;v)!25AXCZASk?D!->oWJ!*$r!&LpkDz=4i<^u)=o3+2vjeLKC1qiA%aOaUH4vKpf*-Tq+mrRbq9EP@jcX6)!zzG4aN^ha6V_&_4R>q3%lYcE2x^qG=^=6pXCz1>a;gACvk7F9(dE*6wP&Y9zA|Eu*6Javo)?Q5v^UnGv^hjSkM+%=uS3c`HEtW9Ht@@ig>odqN`??>f4s;jQZclG1#(}!{q5ov|uRgY&;b9gBefx8`b0!=z-dM#I^@j?^fHQBUHc&3rNVu`eJMT$HiY8JfD@HnFNXr!^8OW2Uf)>KrtSY#T)HJ(=EGY3YVIW1G9ns7H;2m`;)6MW17cZr&N^e?jEk4x4rrROUu**4D!lFA4;EEk+t(nvSr#Sl%UtrLlh;RblqF(s6bL%Zv1#cT=q0TAK#!s9+Wsv>57a1{)EdVX%dGS4p@&L(y4{<M;@5D99Z(#EQRP0ovYiyW_ediQf^zp>H9GJSQ!d#-d5*V;?oON?6$V~kfwHxfcN(k>13hXF9}4FmZTQAg4u9qq3|cYK{s+4%?HW?*;!;CMA9;bn_yyG5N%g)|^$n<6b)dR+&W0cc8}c`U~$Sb`WKM6e|(`l;8F)AS3{YdB-aD@y}grmtPB>gB%wpUs2MlZ(_7)>r0QoTFhHT>9@e33;yhdGTI>0LEhG?Z?Ym9I(mB+luOEPY8y1@!9Rf0e71-hE43mW}42K#@=P{6TLE|ILR=-w*w1KMh&bQs1;+S9e0Xpp1R{By|-Fp<nFNYgMLiT;of12Tp4k{scc4LT*<QS#M>yAh^3rp4Vb)w)(8EHc!G_gQthKT6$6yvp|Duz&F`-ij9swa`w8|A{k4kQnomh+d|^P~u>5U<#iiDj3WF${d+Tz6)}VTATag;pHZ^~FZl7fjK<vLK99RWSaLW}SfTPz&U**<VpAY!X`nnLOGnj{~TFkvomheKZ!|H)rxTh3U`~+ZvE%!Wtx$)mfh_DJg^T9Cb&VhAzaciS3z)n!+Acp$iOT~wl(i5?^avwJ7V)~1DBVjKt*wiQ$M(h{z{**Ree+PbgynLE`D<3>}0ZixU?E))!f#+})@S;#4jKYh;^c%AT3}%>40D1Oc3YrcGL={=Z-#}>z*S|7xPk5T$w_I|DmXO~F9HPO(0W3}))aWq+`}5-1+d^if<awJi12;U4?2~24{U=(hmF_<3q+f5wnl!`^%8AeUXw<NjfGj&$zoz7oD{7ljm~kg>EDv5CZT%rFK)^p$9+=N@r}9sUkp4|-zt~smxGx-FNXQrBVk^h#EfNPq$qWpQ8}l27NB^=S1%WiYD*q3SA};g)!NnZffLciK{$W%x98Uz&hd?%GA2n3wTIV!^v%Mvf%w#P7sYy`HJjuBf-5<mP$o-4>MH@tZ)ft9dDAQoBjx;}*4A_AGBs<mY=q%m+Vp8@;G4v5huVgNYv5V-=>5C$S!PEkgr|_M)FM5EiS0#%3I5J{ADZT5}f-(ne3YSMstv{Zm%;E!TEH8IgP!yW2?2dKF&&X;8L(ISnaCGhV4hkeTaK?Jv^t{s#6Y`c8RE;VgdxpfA)&uKdY$~oG=?dtHp5g(#1dwZf1=+&WA)T|^=!v1#@9Ek~tG}*;U}<U;bj>5cT_nu>JR%ZGAzOIu>z`>gUq@&1bk|zI=W%`0P4Wp0K_TAJ=`w@=)H3E#sTs*bAY&LdtQg@U4imXi6c!$2+>?VT=EU#&zRt9xXauL9v59edc@D-Z*u5SRm%uZDg9b#m0mpfFzq7@7cAhk01VUTSFDc^1dsK+dGtu{x-%6JEeP8AibU2-4w+qeDjP|9*X-s7p&}Q`g7=_zsJH*yQwC%Jt8FZ*>NS$a=holq;p>hr|$L%5~4MF49=ZJgK)yBjJ(5lN-q&JcoP4yl?0Je%6aIC6Yme@cFwjba1Q%z^UAlnX358fE{Fs0I=l-LLuCAVFZFJY3vsn$V#C)|5uLx3<0G<K-=0Y!{c#^)GdmDAtM5IA07G`l)N-`uKHAb93;%Qt~pX(SgJk0O%KtO&XyZ*8D{tgfRPFcvDVDm~rOpw*iK(1HQzhah5_Ayjln;j}EVDg5S~(8vxqVYC;-<jU<Oy|)af)ubm5L4@l?CLjCY?m}pZ64ufomp0xw`&!ew;t|rsLUm}LVF;wIO8$Y(Fkf`jA4`aZzKsrRhzyaHkDB^2j*|>$hrd)6d|~uB6k=QTd@oHvB7bY<FBKo)uq;x}v-6NX3OA+UX7!?D?7nq&AhR*2vzl^X83*Gl2$Vj)e*n%P8=u<^u@){sF5;Hbr?ZWZ<G)#V-a9aJB+J{qY;PO*u+?-kp4+I|02#`tvt}ypfUM399HX@IWJ$vv-!q~pmcC(#UJ^=)eC<bqjFRH9g96?SHEeU#ObG-uA8a?2h}^@<j%rK^5<E%Wt(S>KvzxK7v)T{13TQwp`Tz~9lrn0HY;*|D{G)ptk`B_kcf{QD$;B%?z~LU6zmKt&M1SgyhC1`mvIRA#Wo)K_5|2ed|6?~yVmXLn18?9b#cls|cV{c?BSxk)$9jR144bR#%xKy6CzV`TK0Fn|EJ6*B@UN*OXz{O~UPu~R18zKiqOL3{4a4F0AK%gtxi1O829al+W7`&>ndcUO!-7c+em@C_9{S?}NO?sL1!Lmj(c-oEa;FAkgf^E3owpPpAI{Npn{D?aFy)QPR!5FyoS)iLBZaLJF$6O1Fg&fmil-%PfvhFj&m_*8u=DV=s3^umSuJ|p>sH`*y7}LDMZ@T~RPF7Zm|j;=C%KO1M_GZGUQv)6btih=dcQX*9J=4*3MuqPxFOwFb8r6xepNQRt?NWt&3A_W%^MaSV<I@sj-_SLCV-7S=~H~vTiw;a;M^SFy~xbo!}fXamFNBI`DF*+?pVAp6CFn_Blwn)%z1EUP6ae{)KA#boA0)DB%wvm0^Qo1^tpg>2BqiPOC7<w5ZxtOyEoVlQeKJ9tXS43WJ+4m^0wngFEQkjuF~Vl#Dm{ogwqLv=24OcA2mreLx+_DTjEmHU6u4Ey%#GDwM}HI?koplv3WYdxohhic7qBjYor=9#r;f8PI<57)hs{NkuDA$(7KGE5S??k2PRz5;lM#>9vQ?hmW@P<9Kb%UAFaDKDrT1cUR^i<*c?Ar=c00@_;(|54{7YOC$gi`8<&bFEn<l)lHVPygI#_}SGU7*exz%h(uYjxy-v^~$%xvv_AnQ96y`wyE;S8O!%x2+Xt%Bsw*XxT<TRkN3k0LKq}}HJHgUznpp&{HQj*)1o7%KGFH)M4M6B%g98SB1sNlfW)94E2fNQJaH%T`^L3MVYr@*mF=K3eUV@EP>NC^>ha1+gjJZA<-X~h_pd&Lwp*hh16a_TN-3r#GCX#W^Cm;gudHo9h;!_M()!?|XkZZn2$_H*6$z9-tB;j^m_@{O$JkWlXDL#d=Ew0y^p9SVhK7Jj544Z0E>V6>973|I*QrGhIznn5u&Rw9f|d+`1<j26<8jCoB`+@;5sZG~zwuHc7ZE<V_r%yCKRCQYP$r{(Fc;ULH=yL=45!5&}9SyBT`Bm%=yTX6nhawS~IGWdi1#fr(@E~4P<#>7J${o?xjJWjh-^li0JTK<3Sjp}lz?N9xoOroh?a4C^O*h?c*XIs*h!b%Fm9J59i8o$T>NT18X$hSz>iL8J&ssk$k*|2q2j)}Set<;_h35(<%2>^~PD#W#r<gEw?XcMHEsxI{S!KB)2<T8<RR00QiqnVucBp~#tYnXw#oeF{2WU75rPokBIcRUGiu$R0Bfk0A{T`+;Lda=EsaM*_`!o#YWQmhjMQVA^>DzNl-#~tCEWct~mbse~xqAk2A2@t*FvOkSM4qR&o#&31O-ri=u!!4?!2w&><6Tf8mFUGii4Ic%JWq6ns7|vph3ceyCL6C$>dE9{uN_3+QHL(dK{#TxMwW?A%pD(qTB5}SrXD+tv9f(SUWG#^!Y7CE7(toe+9%G9(;CO=`ZZ8wa#FaHq<CWX3hdv%gSzT5JFx&bQ?cmYD{Fd&2ovk|b`46x{yOi$9r1m6Db<gyIUXob-=YIB=AU_UI%8I3=MNp15MiO7dwH5$5RDrv?_K^RSdNPjvM07%f#{}y-`?7qU2KgCV4HMi)@A>N7tGp)cz*)j>WXjQYyZcB8k7^f_A_HfGRm(`V#pNs6T{wMh0v8eX=;Ka!5G*|x(O4tl{-PZZa(YsQ>=Gq?lp968Xf}JdRZZdC^j=oP$cV1L5?Dj9i!)^_M(dR}`Y$5|T0dh(qD4`DhyomnM&G7Czy&LM`P+-E4B-@{k`ywkN@beY)|_ghGi3NiO1Thj6TqkZ7H#s&%dhAdOEvgsWNz(#gzb*nQi<_=XC<H<e%-DFS}qV}c9+cn?gpkz_$`oU!SNGGUqgD9gFdbL*&^8gcYBDEZ1v%H3Y+lg*CTWYiPI85Y=6e$)40BUg$>-3mKgoaehFdR_q!3IQM8wgbu<0ZHp<D`A!IJ3xUUaY=Ou^o!^*4Ps8{R&qsl#+<IMrfa7%n@A5)_)yH*S>?CdZ4n3>y2WX(R&k}d$Hpy;Ujb<i<{ixOCP!m^-K$NN9{0m`4gRp{erZ{|TkLoFvs6Ojt;I5LTC&qCCS>7W#e3;}HwvtSD;_er&P19nLu)hE;ypVVe+%hG&~u*&oMxtm@bz{tiz?a7sYQX@a}P^@w+KjiT+FlSa3J(4|bN#ihLLf>;|r#axf=&QpX;J#K8$+t&P(%~6EU(JOP&grB_v*~zaKHKJJB&2=u?}iY*&;1sb=ZKR2Fw3XtGgiqrI_@7Rrs`x9C?iq?m#}hiwYhQKpaMsO(w92jk*PP%;$I@hK<kN+k3faS7gObJooSfd{FWLmXX;lz^E@blD?4^EXggl#vebLoFVKDNHsKNJ*uEie!a5Ca&9pIPX6j#gJ+#rpo{qAgd2F|z9S+8AC`(AT@LiT`@9%{BYrdeFoRRqDYj_mrZk<d+TI0bEQkbd>tnTSmr}f2&t>6UwKnaLbq#$;rvbt%L8uLaZOOU8Td8)Y}h>iE_^7OXCY8^~#O8STT(IPYM+XVSv)5*n1ZAWPj`NlscH}xSAoES7=R4Ojy+J*TOkPF9xeyqHk+wa%ChgX=O!Ysg#Z&FJSrW$ax%<44uaDpj~%uhPuEH=yJv1bam;#<5}H*>spD+X^9>shqZ8OnU5zGh8X-f??!H=~>aRce!K=_D9ZcmHrxIbpnNZW~RLKQf1e#7oD-M`N<!%@k7z%nf{gXKG=ClEX*(rRLx1N13eYkKeM2){H+-zgFbbG%jbtH)8o#01Rn`GYVHHdUzE*Kc)3F@F;>ZM>XCQEUT*35(K8wih8lNS|1?Iu)eu$%sOQ0rm3Js>)mO4ikS51HQy@*^oc#_XX*1whWhFA?YzN)Cdnj}N&)%|SKeaOUYl8j;LH73Ytb1GrLdVWOV^HAs`j=eiBw$<E=zMB59*XH5^3*?@(f(TMf3QYdfoc?^zA{??dC)D@l?B#<*0I_q%GX_{{m-~f22f*zu6MMwk40yI7Kf6tUXpe0Ve|tfi=JGQ$2@1`Mu=1Ow;j;dX&<<MzI3?hG5;gwtIcAwB<`IA9NG$O#1EfPKN8^lBe63RJxck`IEeVP1upyLR@N;w68~y894Z5dqZo|`CK2q-DDsxE4>C^@>pP5Zm+$jrFd!|kvk4;=Km29*NcM2o{7xqDIr%?Z!4{Lx(M66XtQU}0{o=Nq6{Ut?>c5x{VcBGt6Uyd<n$7{gi~ho68W$P0p)|%!$St%Yt)>1yVC#c{HfO$F#a{7nhgJ%y+=YN0t^}BTX>owEYXMjD*%%*e-#7{6pFTob{J*jM~U&|?t=HRB<OdB0XZ2Cq~iU9|1|csCLoUV#dS!bg{zw<<p|=kMlSpPLsp3fOpy@qLKJs7CSfIn6V1P9L;wRTgDf}24puDX4%cxV@r1<cgPkC`Q#*m%b%Oj<9whAB#_Fz=^ad+Efxx)aFj0wjh7%FK6SOl0pCY3G^ttYV(c!&t^wtsI>wIT)Qu1CMw9s~<8!6F;u<(NY_$u2Y4hkeBSSvP4C^J{N$MZ40dGDUzKoDWnq^F0L#t;gvOj}T7Oz}?NNqaXk>DO`p4=u4;_uNqWRU|<f03sulznKr}f^e=xO7-NN8Q}R&$5^(nkZ%aq4(IswL>CVT8huwsA7Sm=8)##D1R^9dc~;tbigz=9woYk>lQ^xXW{1$p9|{ygac2jCT(g$pe&5jdod8l}uxk6p0(E${h8$`<EOn$u=7=23;gU$T;7N@C#NUPg#if!E!}N*mH3*pQlV#}gNBWF~u(80EvIHRL=sowjC#$S+ZV}QpF|?jIlgX##QKci~Vt1@30&W%X>%P!dfD;paw&C-9k*26SWA;Rxe~5UC;rybhw#=Nam1xMOh>Kt^JU+uz#*^gtpS%F7(e*Ad0S`Vgc+@PII*VY6j2nP!?$VD58VtvVSA$N*F0@@;kWcJxv??9(2`RR(r0fEt%o6m+IHieXF-(~c7{(mi+mopRe>0cl&}ZF9N4tZOhh;LF5&eni3zl;}l8MPnOvV5LSWm-nINl1+gBsNc2v!jY2&sCh0A0F%P_)Wxi=GtV!860_K<Vbx?#@l{Z>@oC?RcjjhS*iX7yx>d<obNcwflhWJkmzCeuNS>D+Rj7!l!b)^TW<-5#HdQk}-ecG9IWi_z?r%5oTj;5`fqiXMcSTXk>0y$aaDfYxc0t4=>VNJeOt=mIT9&;RGlojmbOX?~;TJwI7AfM@pWSf<wH>V0H!l{mW>$RIqb`uXYs8#4|(R4m0e=s=+c0;-b6%BeOP~oGl=~D*o(Ik7qDrG=_Sj%pQ98sP*8{8!2USX?YaG2+!Z|P|!-==N#P*U8pmGI#Sg;mJBr4TA7sNE!KQoqg?1P^etR2?PQ9$k0xGs+lq`9O$9jxYMJVuVzEi@2gj&nvZD1B2wgr1D`MqV%9F*UQ<1dN)tlHn>{NVSxVG9m)(#a!ffl9XJf!nd-0}h?Cc?7!DJmuKQP%dw-n2ohvSUuP2&$HGPUBxcZ$!aIV2IW-Sd*rZi`z+>EuX#BK?!0_JrpG@DFuf~Krnq8Do+xGWJLdTy+f#;C}4R<ucTBRu;R#fNe;9+$982rU{Z2s-L125@1+NCxvTKWl)cdvnZd?}wLU$I%G>%|#M4O!Qc`5n?^d=<C0%MQP|-_y%9L<*j23-3^!TZvYxTAuWC3!yB1Lv0*)`1BSA7PuzB1zLrs@7X*;+YioCziT#`tRL>?2Ib^+@mdS3y?wAA3l3EC;ZtZ<z~ccQL>rPZ>wW=U;T6I>2HSD@ZZ-Mc{i7hCi2;H1!)lzc@z<z`JH9+pa;3wqzSb>`A+H66v-%F`v=0p7K~Yn^C5p>(JEn^V!98;iTXh?FKHnhQV@&ibWUjUMh+J62B;Ln+}_AaN|AJ352VQrsPszkup<~s2pMf9TCpk2M-%&fD)!V=bM1N<j5L0sjwD6jp}R&A0<FF|CMo&9=#{5GTQFxYj1PUP}cnRTsPq2XIRZ1ptcfwJn05Y&B{VzRf<3+a^z+n);yu3%Te-?4MBG)s(SsLH!#!@myC26#(`hRAY;-!P}+ILENByEy2)tX%1U~fkdM6=BE~7lTArZHE<-Z2K2U)jUpL*4OqY%&8eT#7!cYm&=@Sh569w=@v5ry9FaR8}?b2r;R4!X7AO(&*rM^HR=GuR%B$$I6hBTv)f*Q4K`>zdv(>J9YzBBCzGJSVb46<9D+wrtF&j+2>P!JMseKvl~rci)o-4PuP0z!(j%Ec*vse2}7hB7f{KZ{ijW)G!#>7+dB7e0wins2+3^9o$5l7{ivcV#Sm-K=XRu==?^uln!R+{#lp4!@AP-c{!_bAPjv>aW2d5^l{$R=qJmRYNt&gWd6Jh9(>8PMCKjriBHCt$$y!7F-2}R*-Wk*AsOcw;HwMyK&cfaUVi8awlR50a8wzg8Skc6v3eXX6WOBfCS4S$fZxggzTB=>8uunZCrx~xoPmZ#2_^M3zQ@v56_-gY+!Y~6zwZr>fW+U<N<eqs;j*K?@FSFf1xFFh*8+>9(%&*JP(A)zJt@~DV;)-DF`S!BVV~c|87syEmfh3fQgs9IdEZ6LbtEXFyXfxuppYDFsx%!DW&qLlhmqrOA-k5h|i9^z<ej36JnQyxVm0pZwR;rWbX7u2E8fvj)b-+={r}2D)u}3`{#t13U%Vf)VoS8xMOsey$@vLaN{a_VcnZMPSLy34A!T?gHQ2<hL|wEKLYM4s>qg%YT2KnB%hY+_1|b6#8DRWk85-{dHpKpSJtW?(@`z|J<Jg#X$OHUAhisMDK7&=ymAneMd%_5Z{W75W_eC2RVkJ}dgBodTj=0k09HP)Tk#c;sdYco_sZU9OdTfN!)V29;5w5NJW#r73ZND^x-iRg7NNq<4|=I&$%J=3cfEDR!d9NsJ8D8YD875GipE0ZLll8qw`n5j;J0&)LCTY#x>)G&fw(Yta5PGB4IbsO(}^zqIerIp0*B$TbtO(+i$n8AYeS^W2qEpQny-VK+1`aPZgqbyl(5&*o&)x4Nr-eKWK!X9Rg`_3W542=48|N)#`M!G3|D7aB5}){MetH9x^@fD|J2wiUo}z>XB#6EzRd7RCSSW@DCSjzkAXZfLpT`&MtVfi2?vVO0b-Xd{(pkJSnH!XQLGLrwpzT}d4>ZrmH_@|4!F>4@n<9uR$!vchVv3UqmX|NZE(=}&sC4RyJGAduK&hcrwU%lZMXolKs!);2bR|$#BEp!{}Chz@M@Sz{P;d|*ogK(ZS4t{8*aIV&koPOGC+LD87{nRcHMBGDXYBPDyP&+5AP}oZ~T@Xz5W#Tiz@{yF?v+i7ehU1uaIt_WGFs2WO&WU#{+j#*kQ-4DX<Z7ARF@1!8y3g{YqVU%^bV4o0%2XR*l9u#6IXoghurQ>5@L3C$0Za&urj}(?b@J9AN?m7@13;C!Vy7N3iLjJZx-ou8Nr#mSQzt{Q(6ZzxHe<&8vmRf^-L|nKGNSJK+%^(hn-jn0=WK3moNdRc}WEIK(YdO%&$a8^#rp*R5Mje?+rpmQAvHg<bEohR82A<X78m%mU>gWnfZXLJ$Ei@?`c#e?>ih$>O(^qlIEtD!UG9c*-6gUQG(r)seO;R<&LyWA1zAUGRZVTW{Wwmz>H6K>vluZNmCyH&A2Kc2Tk$TguZ+I$l!c+vWP!I$}&nFn`g?oQd}_oQ8`?T!b#Cn+0jy3?Su)76V>&uWe4SM36W0dtJ7M-N5NB@y`5+r=>{4<G*KmIKKk6kuDB4fon(&Esw6+Y?N>7pLT`oc!|fH?Q7y=c*MMtKriX5Sro(}7hlT&lV+d%x2!q?98z-}Ao|`{gNlnOnhV@)VWsrat&%a-O6EiP)BPz&Iw6A&?h!7z84=M01uWBzj>m0rhFBPasLyZ5s_c5aQbp<1db7iv*$JXol+Va&89m;5BtJEbQqPzNNs6k8jC1%rckjb4;t0P}js@itbCHu%T%1vu;9!eaXG|T`B)e|JliPOPGm{F)b27G8*=E?JBsTpzVK8XdYAzB&emL9QeOEZ;6KLJh7Em->Ol`!izP1r6*K~h!L;zZ6-ycxffp^_i)A`sITDM4;xK~%zcH}TnFSq=o+7Ansl|NXkle79lw35MG^5Kj~KB8_2+N%^lr?2tn8|WqYi3!>kGCXyi(>&91MdG@gDW?g-UcF3O>3Uk9CgsDN8;=OP3itEH<&B$NKDJUTFV0sxk;N;LU!<IS^?}=|zR~A+kh3MHW`~KRA>Zo73;2vJ%`VcuHE-!c^<a(GT3YnAL}#7SlZcrJBUT}UpC1fC*rzvug6UGC3)y&Bv|~!191-5IoMEaoN?D5`#9*#jf?EzQ151I1{xlOYOJy~ul`B!1QI1GcGaLBYgePI)ftEq947MJuVFwZBT}s~M7TOE)NpXv)a8w7}ZsEEWIUGPHXn9;1-SKWT((M3n&qS2%gAGV+sF7*S`B2@_srDF+#mCx*?5<?Z2ih5HGYP-#(Wy;$uC2)K2P|-+<$n!>;q<KB^DeFVhK5hzYslK7%(phh#2q~xgQljMIXcDVJXxk>om{I&Wam~>O$^V4idu6OL+u_JO<<<8zqWJXhS-8HtCfSE--1IBTgJ0JNwAp8cOg3l8(q*MA-QuUVzIMgkJ^(*hr)X>Y>X|nUiJs7p_MR=uFkKKvd^-G=9sT#cTFKPi%p}fOzQXZ?ex#3YVOgNGTnn26eQ3cdP6ziA!$VV1cacC1xqTts2*9a^Nxb-Y8IfdSN$SCs);}Q7@g0HtM(fbbA$7E0+k4rOfeIiyfq0`mraz6DhZ_KEsC$mfMfEC=2ZMJdicG_mF81(p3|i1Th6!~J8bDM(B&f!DzS57yEy9)+Q$IhG6M1gsc?(5MArG-Aq*o>@n3l$RD6CZepX@vUy@m#l1}b4)9Lins5H`zl$-rb*H{1~T+~>!Oi<CsC_8|BPK2=wH^B95S|Kpi+OPDW;U$@pO9{!17|}<--b3xvAj2-<UPN9KsFXh{zY7cj#sp2sVK4P?+exL~ogrn^8kitym)c@ABq&TxiZSCf!Ds(7Q8#)d;7Qn1ia?W5?_#n#4~4i&avx|Kqd6EUa#wQ}pqv1r3AIN~CjiUz+q)GH1kl~0;|XQ^7}86W$1rkI!KUY&)Z3e_BHZR|p+Q|_PUjKzJUGYt%}cVyCU~gFFho43Wsjcv)i6_|A8kuD2rfTRDqJnwqYR9!oNe4|8N&^^j>Xl`1!l+0b$Q!1I<%GibF&X`f!9F+t|yM)fo)a8l~_G3SHWw!U$BUbyMfk{lb(!z_AvAm;3>5<O|5U*z1dw}UeW-tNlcZ6SMXRIh6P_ezqYFWPui6o_pL5~UnH(2AO@w0pcuY+TTO>hI508IlzQv+Ep~(V;pZ2tW;z(o%ulGtEahX+xzyu?ugZt!az!R)E63uuUlSYNK%14`038N_zwX&2TPc$to~2$jlhB$U8=Ws*yICaaAfY@ZN7ioF-g^P=_q(x)HYUi=ff|H!UXZ#heo|xT4|Zd93@xVEp!k@|CQ4salwRj4x4ecHw?;7o<Rur&{>;=h{8_#k5ObzfJDe0cCV@a<NKV#+flV_>ASv$ijk5K#feBzNK15bg(cpmmXDd8CKFCZl#$>*6G8y(5qTHaNqtAB&d2PDh<U#!F0y@`tpe8OT<l2=jW3NuX!tg=oDH6?ze8!c>I;AmgF9=PN?{(4@guI?}W^TjXC)IrMKb<I)h54c(jYxPVeAOaMQ>0><S?_4yt}W2KMKROD)B%lEUkSO*^8@JOcl%E=&IBuH^J-M<@Q%b}*O3eMYBl21)^;T`Z_ZjK-N8ME^6P<UIQ|nR-OJ*{?a<)-2mVa{G0~RU1xn~l(X<POQZN*V>`2g#KC@w_e9R5lnqaU1GSvU_rA7r?<|v;q>!Q=_kQa)d_nBz0Wy?|zSEIX_WQ=nu;@oiS)3SROYwT3W?^e-^$$96e%5*bX86ASETP-Ry{0A>qjzsY9uLnB}89yGWJcfodn@B5S1CBw%In-d<{K-fnlJK|Da@sj``Tbht2pX;N9V<?omR`pMtj3`FrN&2nH(B0d<p>16c;Oq1&@M>J=1yf4!L0#wWY%1XC-{W>w*wleL{+rYKoSAX(CkkjRR#=aPim1y5KHJvd2f;UIYMu^NIo`cTm(KyC4VDkMNTrk|LLNw`69QQ9$(~W7p;XubG&?(oYKWO;T9uBR4opT(EgQ~(<@mCc6+AMlUuYnU4+v`NV|#zhbkIbB4rh~yWXZ*h|zb3iV9`xL_&ug1nXX%%zNn6TaTokC<|p9xy}>Cwos%D#>5qBJ>E;k^k-)Bujeg&BgroZ>E*K?gz;U)tU{idN+Wwz$_Qs>M<oduuoq(kXe%OSQ><m3yp@3AWrqS)7{w~(B1gMel<|{Fijs&?61HpT@ITfj@F#1uv11_l6uCliY|T%x)XN^ix<HcI<+&X-&C-$`iUqoiHlO!e1gHW4f?^C3{&2Iaug;kl9%A5X=BBw_0%pj-<<ohOufby_F%x)R_I#Q~UkFk$tAbO3t@}$RRv@_EIwsYoG$DE>r8FZ(d~}G?OpXfUh&wor0#Nk3{~fsr<veAy4+0y@_nGX&gPaa$<wI$Z8w{?)dw2-jq^p&AlHv*6SvrbHj{v`s93awv=LDk8#uFlhW#=X3db3&!AAXV*8BrJW^g4%&w}l$1QRMbYLWG3C;S}Esp91lr&q2F%5a4+5uGR5O=ClS2v^CkdIFUV|$-{#v2worEbsE=Guu-`hD%!8gT^Uv;uhKbf16Ax{g86DE@XvK&YJT_EYJn51FVGwwmql;6;tXz?O{Gd!p*llm-68ta3lYI9qvHK$J9`>N@ZSP>Tg_~<mO&+x?PnVQQsRa)by`>7T@(Ec^?gSN9tVfVLDRZ<W1smd{SusqA}CRv!rdTfgrWwym}?GrF!*aRS4wE@pr&8d?q!5(2p##X69jF~pGffAxNqesye2-TQ@;b)PD!IDtD$_<`Kbzz4OtzAlz-@nQ>2mNx=d6>Wp*bh)xEY)sDIV?<h9P})nW)mulHdOvDlm$du(SjVS4r&KW6$SdQ_Yc=p}AtBCnt*8`Q42I5utUV!g^TkX~%g62-uVZ-L*PP$kh`kw(;jdSuo|Ud8M{kb>EptOBf6+nPE&x=xC0nkQ++XYyMan1+9<#yQ>u;Mk(I;T@BI`Z`vy`5rnI#%?+|D0BF23*T!Z_^!;ppn?L(Sz8!UN2nOUiA67)_ttN1a)QydImkc2G_-w4mAX94Twkm!O--CtzT#eN_JXCHF5nH;98yphn#g{a2l;Xe-`q1WC>l5{Qqa%_Q}Rb5D<<3`E5}UHT#EBLrRZyJ>y~jo=xorCGIAZ7D7jiq^PWgF;p4-^VY&Yq=Mz1t@nBb_5+f1zem$R)l2jAUO(e>!=q$-G3Q?OT4|s8s-T%BXlY8;*d3Zx*^R;Bni8w{l{q;N@$sN;N|G*zPu6tN&4p8^hztC#4LwOQL#Bhhulm_oNCbbQW*A^}J4`5B0Z#h=XfITO-xwUglwUaI~hTSo7xnOccRHAKA7F~O~TB*X5fX51>hp~Lhu*hz%7WWH~_D{9O1g=Vz%#y_I4tEeHu=sW33zAxnRJN-YK8kt(wY@^6Vs}BpET7+s=(t{O26MT2s>JBl_?UMS^Yf0m3*x?WfJ3}7XOtYXAKf$@t8Dq2iktX#*5v`10>6EYp`|J++hDneYXlBSxXm0OYm6}~u+yex(ZkY%<{jk@GMeHz3#~=X*NW^@FXZfAs(FdIk<Z>(?||SQx3HLT+BWj!h(E}~Mn<K`>S@%SG_w&=9Sxb2h`kw7(;pOGRGsRlp||bQl*Kpz;%#zJps{$D<KY{+0=)6irsgY(Zm~=CaFga|f@&h0Sv<G~+#nfYka-AKmnMh7O1Uzv*^o6nj~T4vIHa1mT%&Z^zUf>@X6%bI!(@wDb1k*3$<DsdbCoaq-`+Hb)w*{w4<%w^x9d;LyE3Q`Mm|X;WJaC^4&7BsPP9gQqnKf^VW==!6k5=C3Xd>1twsRTZn$fDJ=T8;<qYe04Q~$GUm*ZwRL3isztz~DD1eUS{eqx4j!q&Vn>-UmTA?k@@yseJS{%R;pyUrMHA-tooo%6=Ob;ENtws`SYQH+zjS~o-$A)s+9LzI}Ol`VVRa=g=MNwNVH!`+Or7^bO_-{t2=ffPN1BrDc=?{*UL9o{Mc>uL?^fKXzv=@&sN(xFweO5**lfBSPoH-1W-kYrso<m_|FE#k<gP89FIs;_-zR!KBJI}g1;YP967MzQFxiTBZ`ybEexEd~9?e4g5sM(ikE1Gt20TDs^nvYjHa50Le7@(^A20HB#viBL4pSd6|(ngE^Rr$u>PCyEwd6_rwaiCJ$g4-0AuoaaqYVp>mLyHO#1$h4Z_Mea;=gW^AgF;fj_%i2obyx%?gU)m{R*NLo>O()09h=WlJ)DVbn!|02IkUNdZYa#INlZ_dINEZ0B=yu)i6XgN<*io_R(4ZdG%&004~_Ed*j+YB$)Xl$wSZ5^fynfx8U$90(Nwg@(r!~}brTRs0$&ajO+?uNccv+>DKVj_QGLnUY}6|~Z=13H5L&OfR?95JHNj9omD_B98}8z+VtsLuF4ybmdngHxb516Z1-GdjKh6TBNaJg4;2lIYB|^98dUazexH?0fk=0MJthBySh#rVwCe4Qj-yMO~SD<Wr1%1v)PU4a(<E)@kvV*?_z~sp!TmX?+)xP!6Km(}HM+UrdTn9EsQQD|n3V(74r^o3Y&vV_Ocw$;Wp&cx+oOD`Ed`E~Lp9NiJwBk@8MzjH+cKndl;fl#a_zqjU``>th0#VCueJ7ixwtia3z_2vLE482J<ws`F@IA$ICH#oI*BRy|#jtQ?Hrckkssh36ME1qc%DmfNx5tuE=R!Y0TGG|+4734{YZrVinO=sbQ6{!gJ)k<$ZDeaX*+M#iVH!|z#$rvM>q5*^t{f09oq8m+PeELVaLcWq2-3gc=<fM|a$yH!(TrAvZc*66@S0LM7_1A1q0}hL(M^nRE-<7q-N1NTvK5x<8Bv`Q)EM#BB79jGm}`4=g>|X_1wil(eSJ2v)gJ4V`YPbi;W?B_T5gGXiias1E%ZS?gIk&r1yt%CVNq&zy9%v@Iz|FJ<~PYpa+C^SgXmL0^;v#jFb+i?Z5(=UCVwjlhpxQHLdInFUMW0In{~BpJDL9e{Qoxd6e;5%5E(!heh<#<sLH~h6mZ!7RZXg+zI{I0pXP3KwKq^lWvwXk*2;V9LPh0TI?&C}L6(ZPxdQjumJO6mk6*7=NP@$qoN8`da=i)K(+7iC%Aj$)_S04zrm8yCoP}aL56@fmHAvNG1w0kTDTgT@aNstomHM!k)n`ejpv3Ch`$$OxgwdR^S&D48J+L#U{!8J*iR(wJLhhv928&By8>S=H+gqZfyl@NXL*Nf;_^JSvDtO?6*<eAU*F>kwB4+^19R;N(54?QR?fV?mtkF>pZ`m}+Bt!87(8C~2iJ$24bruA{IFtS*J&``lo?0UT8fW**(;Rrh0TR$D506u*DLWgEQf>%5^CfX((RWwPgmlVSpsS%3%Zm1gn-Qc5&&s{FX{(+4by2)a{Z_a2E|R*Nxy$K@&KmpS;dY`>OGJw0D`wAk&+v4&gv1m@cSt1s;Rm&hQW(^!hJuJfpgMsDevTU~*_-K#kva(pPB-CS-KfM|LF~Q$>E0L`q!{a`&yl<J!G*qfQR->NMpfmEIa|`9&FqL@z!pl!a{^wT<X!vR3%lp$!L5HBXPX+}NUTlTflQx7cN}bh^2A!a3UyFUHO!KTa%7qSlwu@7XVh(J&}SP13RDIN{YlNcWo*l3jkONmiSgp6Ft<=&V=6g<Nge<Xt@Bj6kjqE>Y%mXkWdCv}YUU>6L&kSPI8FR1B8#P2LV_$#U(fb8svbmHmQgNbH}L!KSx}Q@Hg{$S{4`2hyRQ%c!|V6(yfw^XMmN5QihNq~X$lQT5qR@EPQxzK3wbQxZ1FdX6dra00w^RUUKeylC2Qo_^;J>dA_Wle-EB*^J|sEkE%qx<i;<k9JC?inf%MB(!Q${02>=;+Y>{k7q`%FG3Z;w{3|HsNX{tPBdbHv#&4BnZ?`69n$(xRhOU`CbG43^IJ5oM=?$4P8MGK!F=keSB&gX(5O&jV(0?fXpk6I)?svuEdmDY?L{D2ZbNq21#<Vt9ugcH_a0LQOM48xkX+>V^+McRz(`e;+wglS8IW+%@EMGN%acrC1*#pYqJ|B6T<kLrYu^9fNxb}=04-BqT&J^ZFrl2p{xV1Ad51+Gvk`;1N>*8&8KW%_RiaSj+DVv_!|kRs+op^gjXAu$%8G%8aIG@D27c0iC2@(YS9@MyFXDYXNA3uNGj*ucm$1RDGt36-YR9K!*q(Zh@~Rx%_2FmtzKaRm}5$^p_>x<k=l<x6phqCmW=|5pTSPH~oiT5|&B8XG^~42DR<C5xX(3!pIG+(FTQtT5=4fIuy0pC7Gd{<OT+jDnR*|8p1pvm9dg#<*|vtruQ1Ks4a1+fpcqjv|K&uW`!o<H#i{Z&N_<S*bBC+S@Pn`vo$bB_gT_7cfutFJvR%!0jb9st>fvA{I_0+#G#9!0FRo4^623n=ouPwo4fDF^g!B82tFGauyS}{x<fMJ{U<Nbul_qQm@JeLqK&983vT_H=B6XEG6U69eG3m@?`veNe&mQX5cf{6+zD+EK+>BBZG!1_nT4yD-GwI<eXr(1v(3Hr5l2(HTy36nts4Rfxas1;7!)#R@fbev@+0kxEeWrKJoq(f9;++T-ywPwzAxs0DZxV<><DwLgZP=1I9v_yj#z-asD)`P8+gMY-;m1Aws<x_Krd&T2%ng1P07G6PX{#wz&Kyf4!Ng!e3N)75mKurD5QF9%aPjQHsO;Av^sZIn|^t)rM(@v~9zpvYSa6E^?JzfEsuk_BTI@kJDud%MYh^K_0|Fa<p6kf_k15v8P7@@BtoCy%9xinT;t1!-X6@HFh!mA$_NWE#cF%!)qkJ;x$#8NVhv7Z!_8V1l-TT3bUj{SW)wXpP}Mm5yvIb8DP9>F}|ws=?E^PR`!ASo)pD|6~UaH?F8078Dn2MYvIXN9KXVNb4Y$Sm&F&3$e4&4en^lD+|%sroz9J~<T)=AG9u|bOzQJ>GJGHduX(s5$#=e_l<S-r_cK|?GNPu$9XyKVOXi%H-RPs<QWmdL3J!w3Z*73~7S@)U=wfXInr?1Gia$*<!jX+5fOfp?-Qk>wJyHlaovosGdhiU*sO@sEf~TYcAl~{R!cnOTMA4M2y_NCMv-R&y*XbccR=mD(qOllIXs+~lwhv`Jn!2%nc(zrtmH1^QEYa9w3sXg2*KS^5?go;&K0hK+Zg)CQ50fOt%N>nUTbDJ&sQEZWF6y9}y~S9$gc@QZ2fAEyN09O(3NV`Pm{qIuaQ_+m{0?bX-|&jcxX&T~=`+g4B}YcKYd*kKt~XRv>8X@eZT*{J4|RRUF*zfr-l&}_P^s@x0+74Aw%%bVEm-3dbG_a0vfvsqVHDbI-8Q?W4EJLYZ*x**3I){gJpy+laaE)apuSY;DQJ1Po@^-sc*#GF*7!lsApughM00(GFBh{RRtbV;1Ut!qx`>LnJ4)sBt?5H{c=KwpC@)OReg3#Ha2mNZ!b=0GZNFVVnf(1`<WSjorw9$b8?5L_td1>e$?Z;GNi?($@Z`;?6N3?2qS&y>=bGUJwfF(@M3C`6c;}x}b6DZHo6@&f*<|4qb*u=^SncuqCUT<4Lz{<ytdYBnHIg>F>P1eb*KxyQ67>hTZ9IK@JE<VqNym4XUH;&)!*Eo=LaO@je-?@_{l%Q};d13HJaX>-J<;e(wP^$K-$2saUE@VLxjMo&IV>)?pb>C+&I;SGxkeY>jXzE<_Z$!VGvdZ6Zp1wC_yqM`1Ixp&Gteaf&_8g22+5kI5DBx{l(CNkGA&MYJ5<~XUnF+Q1(Q)!hRgU&lhlG`B;$+b!DMR{*3~y-nwRSqfd)b{SD`hn-a?5gKkH?#J7%j%&8N{qs@=6^f^DAwgkuUg{sSKOTUL{{i#{&w&*y_r%1~(iRz6IPM1ET&g%j*UPKeC)71C+e$w~I<hI2iYsaj^qjCpnD^Zv8M=ULxCi7<HIbcQh-m&w1BSt?vKiG9L+10?Me)dh~~lsuSA;=KSPjm?3cTgb_?{kGDJ;+@;|9aIsAh7?7BqK$Ok04JclKH7}ZJ!hg7FPmb!!z7I<QMLU4$<0+CKnk~UVt8lQV)AQ6zDr<%558dhe>3P?&cA!$;{=NZrbb)?o&Iy<v|`7utAc+U2}cTl5f34tC;5xa8x>EBa;)kimQE%ZhYms$tyhS+=1D-C`zIB~#e2HbYkXiFxI)_)Bh-M4A@b;ea{S9EYb&NB>Ki$<_lEkNuou~U;iw}aUFRLZ6bfWLV}vk;ww1-`in^3mY|un_#Eg)omz8iEsy{z(&*u(=<!`#$R<EZ6`n=H&AnWu=V+WO|hZJ+2OLZf~u@R{~_8fg~HUsrHZ__$n(G_o}7$|oj5?7GbcdKSdui<AQY(Vsva~HI{KZXg7S2|~193|&xD23Rzy?6jcZr#gT8y2mv`XgujLzU5}Jyw*aDd4JJLaPNtnq>Nv|Iz)(=OeErftNV5QEnuqLLV>$*wwx{AwqjG@3TvjMDR0;a2>K1X>f$VX9MSBpQ{oWmDmTz|D)v$*&bhhTeRo&`EKOqJ$nHVUA!Ch9%!ocMD9Wc2EecGW`gh2VWaks_g87#M<InLKL}xX012(Pv>|OOe{nVxg(D?qoFICvjAGzD6c06>3icK!kKB&fg>ArQKpAl;l&gZ^|G!H-M9M@SAm~F(FwtP%!}yNrH(MX^Gr_*E5X`y@Xn!rZ0A>+1Cz>Z-8iep<F7;U>Mb-{9wH|5y_>V&5V#n1p?u3_l-!q4RVoH*ViN!H1gKsjqt|G4wj|3+Zuwprf6&th}Wuyzp8KZ|q3Vu2SxLdCI^n>qm+f{BJut}B(Bwu`I2Z@r5qTPKtow_QK6|E_qIxRiNqfM&Pz-{+BUmE5rfNva|VrubMJS2DX{g3af&u|SRiliBWnuItSnud)Tm>yJK=?A_b6N-i3C14$BtK`_jtU|8fd?H{qKQ|k17TTr%KqFx<C1A^{r|M!crkWLIaJWja1AjA@SfYZFIu|fC(Y%u{`d}wr*!yOLR7<SLUDdtlR`(=$?QAiDC(6yT_ut<`7;f=yJ9sDPfl`?F^^DQ1QdUg^vd%M#!Y4MN9$<OVjKsD?bwLz>`D?*Da)8=#sI@unY$0`5WnB)28XwO^V9V~lR^-M5QlZhLEvEtFtve8R0lo^y{T1`wwA8QJu*ZuQFbpJ<5L9T}8XT?xC!*)r(0H@v^9;hs;liY?8jjDiVQ>3CQ8WP>8U9StR)SOs^a7`MimE8sRjrnrl})-5UEhI}t$e+7K6U37{#0Ag>bq116}@1ZH6lwXtd=hSR~Q?CsMFR&hZJtsiiU;9*$7ml?0rL=lh8`sP-ORy@=|*cQ#R9_S-R`m=mIWekWzm)Y_8C7HA`0yH={v=6zfvjhM<OOP*k%INwyx=1f(i#t)IaENDE)?Q|cGcVky&e_$OnjgRb0``7fKo{M8q^_-UG~)8nL7#!4vH98lw4a22nDf@keD*8J_xVEd!9LE>4LU`xApyR?d(^<)6^`mG=w%-XxMP7o*V`TEXz!HEi76-Dl6kN9S#M!_j*CM{_NhocxcS`Tb~H^kQW1et-^D)oO`qutqnYy&iksAp6FkZKP~+y!4~csczi1!12|uCd<TmluH?@h5e66-gp#74IoinJxTNC0-c5NbFILy7(fj<^Wk;r4VEd{AV(abMnw^;}Epr=x9@h@pWs#5ntYSLc8^+*G*&FROdoOF_?r#vWiZdTBAVS4GrnpgZb(vKZ5W?okQoXwEqYyfSXMT`iIzbtUI@yLx6xD1o(qzgr8x%AyqFBAXMhzN&tnuNI#ep;&jCTk4eE<EVS#s%IKRioJ<f2M~h!A;H{zvLs&!m1m}fKVeGi*2}ZO@urzd|F!Nrixk`6T`dld%OH$2PZuonDfr5816`&Zh&<+}|D;qf-l%J{+iLbueR3SRs66B8<5c?e+Ac8Fpt0&;Tsm=N1O&W^^Ug_Wwf@ctYQW$5o!b&=~+n!^qMe-g@ji*30$y~1PfT>utlf<Gd$8A#Ct1fTL7J39ww%GzsiS7UYaSHEI2JMX!MnhEKCK{n0q)Sh*np4%dR@-hir@k^cd`F=g757Un+%JP+$Y$<GSdJpjX{qGrCC7!@&Q>+YS<YyH@)D|@M=_&2-c=u3_fS_7;w7|=1dk(zH$^y~UTgohCFHe?T)$mYq!&WRq%O_~r~Sq{;E*~pQ|j3n>|I(9VbJ0E?j$;Q(W|pLPLYW^Bm_|NzIPgDJN`dCE1moVv$w9(PU(i4dYn4H@NeF}n^tK>X@aTcAMZ&@J+Dz^V$wZ%7}zl_)LEHL$+yg-HR?armOzscPTH?vn0jyHA{e#F>sEG@MHwAsaB(6QL4p$bEH&n`WJO>6?~c)%s0NNPyv7;Go}pB9a2%tbaZJU`IFo=JOv;yKPe)g&VnDQi;n3d8;NQ~gf7?tOi<|GL*E#O|SCrMt7j~;*vzJe2FZtM?IUBLc9=?CQ=hQx&KItxmQhn1WrQ+A>92|fSuL2s>eDh+e4%CeUQ0OZI%$OHB+;zhb!vi}?jr~pPbvpF5nW+}CG`uHO<06Vgg(P#3iWm;yGQz9CQ5ji#bKFk}Jgjlu_=5P7U?4(Cg`oOcUrxL#tCe5;wcy^y{u~KA**eZ8pQnlRLrj|nM<)&Bkd7s9D1KTbVve}&5slkiIpF-6T*7BV1?XWFFEzw>n^QJG@yb%G*jnimW2Rj|FcBPy+OeoB2ch>0*1q0(3m5>{lQo+@o!fCY*=WE=?1XkT^LMXeBoSMJUs-rGYcF2WAo)kWLM?%ypF-UogVQdf5R1iU-w_a!QQC2B@uQFuTmyS!*7dY<$*Cw>ZZ<vv7u2i~^7+Us-5K+!#yhke-k&+Oq0<9Z89A!5id*~I@_<l9q)mgA@`-}43B21K5n+zdlmlsbCpHF}AX`-^ddnVv;gBbR5<3`ue<;;K`$u~jYJO_w$^CXAC-4IxH)G2vYJN{b1R2xi???z%W}je_y0fddWfe%}WOL~k5#qXuq~6RA;3VCp%(ri?ew9@!V+T9E%X&w7p~oyv(8*40ElZ+I<w|R9mnq0ZA;!-xgEygE5q^srOOv2RJZFeG_wvpg524C`$o7wXh}H2`HRaXOk0}-vaW6>UCXz6;8=SO)P+YJ&_rl`X>RrPQMka(+PXiai*tsF@h1R6AaK@2I@34YlY+;P}-2)L!B1Y3oK#ll#)ca{Hw~#%Lt#tA3UgoZ(yz`<3XqlH1rIX^%c*FL1?nx|>v2RyZ{_*-ra{wh2R7HAoNR0Gq@5;<ne3B^%exLf)ES;~;R3>nlhBHQ)s$>O_wu}k8{-ub;xP8^TMC@+8brVHjD4V!j-*qcfi2@4dZKwD*O6cfP(*8XDx74T8gC^>S*5b~P%7;>^PeBHBgPUL!CRD0HnVaI#>KOKlN4qZ>oL}g_)x^jzND}*bayGexv2NBi>Tsi)XDx%)bIPgfY;sh*#z?E@O+O6A1CjfDxaMU@Q6PxliMHGy$fp9)_}$WLgSWK!d4luiT$G<3T(|r<=CX!*pWz>Su^3|hkvQ6vYGZ$>oYE+M)%VaySF!6%t;wntC!U%#-qp}_<K&C^YVYB-Sa*fU*_1*++{y-ap|;62CG(o|7;9Gq!Z9d1jwLua2d$mLc*Q?u{azq*OyD#)v>w$_t4u_cAtn2}Y*&1tAM3j7>~oGGw%Q8LgtYl$!S-R;H$a}a`8D+4Sk{5^Wf9WgKhu?BI7h+84v(759|e;QsK0tJM0!hHw4Q@{fwW~t>Eu+~f!9~#H~AHzk7+|GPcJs-oK2r3<7fGQeqg)a8|r++{sV>Bze2Az7xNBy5YaK9!a=_~N2TVg*pIr4xIekf<tW<Asn0k#$wON2?&?na_lZIGJa(xC>YVGf7HtZHLG2Su?eS#Ge|ALb`P<aG-kywHaIFbbqRGWZJ9v4lppb-?mfkXGLKIt2wHcPe2QOae5renvz345>qIC7=_P|jg4g<|M<m--ihJLRxx1=;2P9&F0w9RY&g?Hl}9|j*cceAr#d&fqS%2s|sc!1z~v{qZOj3^ZzHs#R3zZYqu`(iDp<jhNk(jf6tw9_qzXBIc*qg4l$>Y71L@P>1OA7D*ePbE-=ri?3Ei?($-&wcId`eLgfL9M#o!=$Wfu2JD&mJD(@UbGOuI!OSe)B#iBRMiZ^jzO!P7tJfLR?)p%>^C~oRkobD?4#BtHbeN-Q0uKZ!Bx4%LMt+kt?#2p2cgA9J6FfmCi{G4y*eEK>MerR5<T&kL7^=aU1%6kP_;H?%|{g5m*rmhTm?3Hz^W)s&@ys@Q=1miAm}2wh*FLt-e@MpPSNw+2rDN^z#)KHwp*dc8XJ{a&?l6mbglQ?QPO}B(T=HVQirU9VEA18VbP##RIi`M(yRu}1VTTt)>8UYwpc}LUJ}pOK$C%R3K4Ke5s@%-mm~wtQOUqeIA-a&WwDX7iBgA2wAw)D=@;zh7$W`-oA&>bhWwab^9Uq#D|S?M^+*u9T47kO#{y_mIt?_rw;QS!S{{4nIg~-rz5W5!HXStd66o~VU<waxW;Qz1KszbgEcuFitPM%3qpOXbqES0&v}|$4zm^g!i2FKMOGfwC89P;_j7n3G;`<;I;;W^~i3!XATh;qCk1|e8R3Dj8U4kL!1KFB&avNOmHmcgs4f2L#00;j=Y_5loG+`|Lp@$a3&XH_)mb_K7Lj9?e;=0Hag78rQM;emtO^;V<z1B1gSZZ!?`b7wxr1Sw4Jxv3_$KPjEP!-OGznk(8O@(SmCQY<~M~T0N!*c}f9N>1)(ZK4D08i>j_-N5HRW$Y?7`I1n{r2}d$Wg@LaZc+Rwgk9b!1lul%m};J$pmTwm=SZ%`z>tZ7pQ!tPUi@6fKP=T_fqZd#Jv{QZ;-(>nC>8HOtmDOE_W<4C5JK^*LW}Fr6K`-5Z)@zot|nK!1_hSkguHjZDOt_@qokWHwG7SRpUGo{wr^cGLn9PIiDJ|se*F`i*or)bAkwPv{YLiHi6{!UK)Lx(0qz%$5y-Ak_D}p6?kAqtY+48@&uLjk}g`uWO<+*ENmu-bdCZjI5Z*45d;X&QY~9~6_<guCR~eLw*MP?4$eN)_oH3hYpodRrv-RREOGTgx%#vv3}(>lX|RS?lbS($`IWJma-=!h<FtACAKI$)uniNY;Na^83)5_0oBkJy5WnMVyz`@oWwKq^5u6K)uRMPd$6BYa6XIh44$^-ibWH~f=Ce<`%X~K&Z1lU4!IXr=7ZTq-H~J%9|G3MG9XWZP1xVsG^^~iSF#6`EUnp7=z{`>XTT^H;);~O;I;>14ip0#{%0*_;{G_<e5=X6CMI;-=8B@-^`qIDfhrv7XLhp%{WAhw|l>BUK%m+E}G-ae>E`kaS_<CezB{}JXSZP^WT7|4)jl~<o2gmHN-s%mw$9dDzFni$ukF#uIeSGf8VQYXgB-Ogl7f%~z5ep-LyN`L=rH3O&jKuj@x6c2!SMfap?+5*(1R}A)SKT&59*+6E3N8xMLSf>`{b_oI3R!A>fGHvA85qC#e1Oaa?&+oye@TWWzCeC$YUwcsEpfAc8T;2Wafcseo#l&zgd9+>4aOYt9jwv@C)VA4WHn;mc5}pjY_qF#A)nN=otCuCuI=+qdwMD4a4{F>Kt6i3Y?kq)?f6f4c}uu2mBzbF)I*Hy8B(YzP`WOzsLf6Na<*P4$O-LTFKREsgh&e!DMpWdNs4+d0%q*zD}{pLU*N%`t!m=7<STT;mok7!&Kc0)(IF*v1yX$qUs~(7awJBhb)s~;yGYrwfS(ien@n{Oz_b$_2O?;ETSX!#!vJoO=2EG8>7M^%DIgTd5=jBCSo&dR0X-<Qr#GO}>d&YzyiyKZm<~d@=SFvdp*BPFEdK1*P3C!JOeS5E233sPs+&2EJ*S6}+Sj|Y%0Id17AC{#=i;uT&<vh?U#ve#mvhU*gp;72w)K3-Gc+|vv4%_;7oG~kiHduRU^!$_zXFGwWSNS@CLqyZQnesg^{&v-I@chk!mNTLwq4*qWofW$*5sYR1f<+hcESEaev1*Lt?j{%j<6maR*u?7xl4sfS|HIJKm^C0+g1N-HzLiue*+tG=06@lD0HQ`@iznUfKKyH8pUCU+eXp()}zo1l;b7fcLOOAO5}(ebX=~#ZjPZy379~8sR%($jkh3)wz|55nV8(^DylsI_@1V|7ZX)nE7s8=Ew27BzhU?(2?KhLpDVcF7z~xD1Uo$Z!jSJy5Ts$~qF2F1c@XR2y5*;l1`(O_2SjV&@CLaoDHnO`V?C%P@C0R>z1O9d1XW}yy{66T@DW=FETPkkZO>hjsQdQQQaaF;T>sl^K7j+tbFfE?_3T=pAI7Co{kET9-3J?qc!Lc`cG$bL{m^wo7O~<E^aztFhU_cCOdl`BpnU_W&X{dUc<eII7;}E&A~{km;6>vfK8xcEc_s*Sux=vc4~@@wtl0~vxR1eUNF~?W@bfU2+)o7Y|9_)2TYnhrLMAC<e9gc)m%*ALAEP#iTruuVDEA^XzjRmNHF(;+u$CSpxPj2ZbOS=cU;>M$K$dXQ>6!1V=JiA|!|v0!)5gm?9m(dD5Vk^?@DvXI=^@Y&BK-nq(0Dv9JS2cZg`A_7mnZOfPK-?`*7~7(g+C#Y#}&-MM%tD-*Xfd8`5<3`vu%^S^cwzw@6chJxs}ktJi!ihpfp!(K!HCHAPKzi{1!Hfy}@Dc;%l3rw)tY_G9zieM-YlK6ISm>aK>iv5wN3ljNwq8pHNA1czmR1a-|;ydS@aCHqec;7lZ=pYT6K~#i10eS%k-+Kqy^=UpN;*C?y4d^n+BKWC-wT)FQGTe^~i^Y|CT`48;ez69A-!YOTCrFJ8UfW|$-<#<#K8Y0?TY$z2KyYREdXvn|J>z$#2$wqTUVmK3?z0O<HG1|OKfsvip}V#9$u3Rj-a-^+Z{d##V$-}WK=m3V<S5$r?g-INBVqrie(uVpMm|B%)~@_$4~FAwyEp08VcwmlIH*0pDPp?WNye|IfXBOZY%21vG&{=^#h8|_P7lQVysL06$)ubL*6hfdI+I6iH!g2?~w)Irkn1wZ?x4kMA;t1_NWaZqZqCg3w0-p#}TzPoc;5y`*5&&3S$O@1=~?xizim@HaKR7WrnF+NoPD`1u7yb|8LA;MNjK_NVFpr5etV9T;8Wx<dR3O(=G-E7^8FKdh3*C&bVKjTPPGy98`Jh7ps4r7?zI8+>OD5J|yCM@aj+ylzc<xpqB+=qwCH8w&%COiz&UBL7>oAL&n=xp`yp9Eb}w?;3C?O-Gs0)d0-b8mqK1Dwv6vM#z@1uOSD{VG#X=OuyELEp53-D_0Pl}IdvI2j|&$a4^}Rv@ud{fLw=(VN`cVF}n_Z!53sC_Jf_E}FA<jagLthGBS)66N!rlF0kf$x{cr_R;vAWOr(7F5SGgz=>pl!0Vo<vGpW0p*8Y&ed?7@ueMVyX+}UyXqy44VffWB2;iGk*&YF(uaIu*O1-$4Xyvj{;8-C$ql4R#Z%J~u*B2e5Em;OLs{|ZV34&<@bl4a0+{`#2_dx=yg2$qx)BgR14dYMh{b;aJAm}}+99;|g*y$UB&GNh(l|WXe0YgErcqt=CRs^%ST7HXxa-ba*BIjB#R_5!pK2{}|^I5j$j-rW7W2Y4+g1VV;ZV3>GH9gsUj78PYgwq@vB`)Zxpe;2}T;rqo!PeioekRAI=||ej*KV#m_i3_o2{>;3acP2yRH2&F9m0jgb+UTJh9bIZ3N??zooaSKOuMsE06dUg%G0>*5Te@}5%~LIV#1nMP7k%B?dzx6fiNh({sw{HmwiIYEN=fwQ7fGnOWEzCBQl_UNBb)~+_8<-?Tx4x7tA%?%#bHCUsolqZo~i`r0E96yKUNgZvfXAK(-h2v9oA#6DW`Ny}<bjle{1cV^%t3CZ~>=EQ-{``tE5)L{<T=AsE^ZGg}_*NUw5#+3R(a>2A9r(2sMiAUoDfX#zlDF~kD5&YLr?xm7o2bp<^`dtTgQ_p8Cj<kGMrsI;^4=7Ak)Ra?SWxwE}Xcg$zxU;XI%C-MUcp;CKyaHmZ)bBxvFQRs)q_%U<v1~k-^0XTEl9LL+@%h6uNod(E+jY5G~WA5+!t$g}XdU2EAESgI3)40QQ16%@b?!9;_vgY~8y*Z%q{&@nrxDOx*mPd?7(xJ8c5D<&SOi^Zf=D%Eun{QA@CI4yZVb@>38n<O|7mIdI<qe~ETh;QK$*s;aJs`y_DfN|GaLuOFj}VuRII23P8N^o?@*@o$KQB<c{+vpW)(K3gIWGeU=FbX$lIZSt<Yo{R%0VSUaY{;l26|hqY^cT`JWZtUn=h+X=Esf=0iE4DN5MEKWzIF8)PL0xC+UiETk0STB$_yYXbg@yKv=~A{T^R4(jh|}cR?c%qh>##MG(L3y@twYjIW;NUHoy|%+oN_y=9Ric5(Ue2kRKL<u66$MG-T&Yx_S7Dg)-O;HXqAkWq_wK_1~&22Y3BJwR(9R0da#hIE!C!RtX@ugq84Vq9K>X}Kgicu+G(rAObzDN!01jQ2YgBmYYTsbD%2;)nJsfRyD)b7=Z-W+cUFlg%2dAr%9zpO6FAhDJR^`U7`FG+Oq{(cu_|VmNKLxX_bw`Uaqdkj0BlVR({Wc9U2tOlGUx*})7nM~A+Ngt?cH^DkRKd9I5Z2TKS@8LZN-un*_3z5$8bv-%}qS_6wG)&inxu-UDL>R>h!^u96uXVSMvgXa`6DC7TQ44~8kJy@!Jw95*WsI$VM&<S%PiTF^MAv*li#i-s@`)ZdUW^z=}Xbn@JYI$ib3mPbSMOshJp7(Ygps+GHX4ECn{)iJAqw|oS$1*{`9o;-b6O4uf4ppOrNWH`p8U*1}<q~Yh;lnb9Xg+0_@jkh0`j7TT9N-MggLy3+!Av3q??`%zxYsY}Dj{ZW0!w-A10il8`x)a6H*e6)z=6{};3#kV`nn5uhOk%IVd9Mf#?T9A7usnGSde#GkY?)xc`Mz{htdFVNH`ounR*|ZtN|@hQ2FztH<aWcFU4NN_@hI)C*%z?9zt{0qhu8fBp?=<s7Ik^b9C&Z0xGWYO1=oqzP9uQYa}v@gr0Gg2P0K?7O+o+(i0g(vO;$Z!Q_`{^as75Gz7dg_KMH&!lcP{KfWM;8XN!6bmd-Oo+itq^}}3%niko*P;bll^=+E?XE~`!pyohC>}UYZMs@$bKf(Xf5i6@+;@<a85B(wleCV-MJDnh7b)#!~0y{AS-lpmEZ{fm0xB8{N;|>gd$H`cKVqkpoFc+NQG4TO%%LdCHs^lIlx~Kqkr7xuUBll2Kw~qF`VFnNwM(jIdIT0~)g3b71yg4f}lCF}!&dloE0J1nGa@kNx!tj!c`y}PaWEzc?(_sY2C^o2|_h)@$1jp+Q3zr0{LCP^x;A;mHmx3vsaEZH#XVXMiPG>Woy~0WHUIPUz*%(dH<!U<)n^5`QZ750ku)1GN#CwSx1PLbqkva(|W1VcHliVwn0kosv{l%-xJG*D!+AJcPpeDG<<(apc)HM^Kq@wLy2>m`@x%{#$xIZQrAFgp|ytp+FzR7ltllfY!wbcA$4^Wy4LVh2%ewQw3s8CLt86f-zgPfebI$8IE&hbJtjUG3AwP<TD0UP$O{uknTmdT#+j#~-o03*lAfBMaIxe_zQF+So@>?At?by;P2NEs|J>j+~C$o;T6H%g>@3>?tNZuPnOt>clVOyw<Q5ICx`0n|}4q((bj{egm%kzF$Zcc7|6_}DbK<ynt){Y?3*e|yr6AX*h6eb$QcI2bltw`sggMDZEH#iaV|S5Ke8I{RUDwTU&d%D7`hyNuP9d1?(DUn-QwLsnwvTPl?IZqDXAt-WL%$VOlLDY1g*?@Pq>^_eu5CJ;z9B$HBO6D`iv@|+c8AC7Kfi@%GuDjv;>29Wb_@>lLn>L3N})n&%TL4#4W&#k{&J~7KA4O2}*O>|9?=A|zX?7m!JDikOaZB}Xq#TmwM7wB9Cl06c13TXM|pxcv$RE0V@^PbWB`+?K>3><qZ)=)&eFf3pT_2g@QdkqHV6;dkM<d9X_Wdy6zO+4UZ_pfOm+rA9mC5A5)y(h$?+yc-$xjzJw7|FFTB+sOC9fnK*u;wTTArnGwS>+cPiC>X0B3*6aar3f9rd>x~hUAD!5vU1RiOCPr5GvwdT;2I8f&#Z%In#}2rUR#_f6qWIY1t#Y7BKwkJU0<|fYYtT81R~)9*a0dd*7d1hh)7?qai;!t8@?rFxN<x=D7-E2d^*Xb+LaUwE2I1Nsz#dO<U1O)Uqu{y4F@z?r8tCwgZvq<->~z2WO@6y5M7r^t4TOS<o7mx2egGAx)z%A7hbVK*wd?S3MTsh+7ag{7K>?l_778_{aCZAO2DQ+={P5es=hy>>{h)F9M(p)G2%I`4#d+=&HqBE`2CYrNp2(90bwqdrXaRoE>O&{b8l$17$|8wR-s-mEABlj3hXf91!F^*llj*yo@sv^BP6qI@NGe$k&m=%IW7WgTavwh(V+l?vd%{B#K_D`@<};>QLK<fe;<TiNFl3yK2}=9=$s|P{V9g8_=NjHaX`KgY5yPOdCWOb^nLUxuSK{?fD+=+Vp<F`k^Kc>H4i>b%=K_M3co3P;$xyfs{(b3SR&`Ua+ISC-c5g&F%$xj@ppa|J>mS<O-q9nmx<$*tK?Kx3OV*_<?=<dHq;?X8co-KzqNwTIBR*l&(LEbM8J6Eyt|0U=>Rw=%bYy(P?JclorA?%A_7W9Z*=1JHTN<LX^F>)I*w-Z+&c}VfnQa&ak*Z|2=xFR}YejW+}D15OC;T0L!Ps8y)d$pZ2I!4fx<C1ACOph?|~Ox$ZQ3>`(=il9(vmq*D^?lp$h!wYJ9E--pVPc`1<+APjR@M0ic4>+;UsLTGnkpGexs#rQIgQr{98v0@!qo}p?Xu}7e)Az)Z58?$lY?;G4TqYz&YZyZ2r8g8+UQmFbkIBE1=(lyyMefH59C0VcI<Zmzd$^KovfV%AJ3PUjk`)JJQFxvvt0m^!;^oT0%Vy4>qeIIEQnJ)^{skoHI-GY8MO3gHlPEKzDyoC)5c2y`0L?WI7t8j)dfCn}(Gkdaayu_&Ra$#Z=1SZi|Z&u?6xzLDY#&H<m3^H8AF*S%g3&TQf;dmr-J%N>WStZ6yR0k^BtF&R|>X?=Ub}ek-Lw7o2Bx(Y@k@TFN<~1>f*r(jApNpu&*?&mvZ&<V$CN5PX^M!&BIh;6x-zeF^^6fRa;%v1}Ds;7+T0TsQJ#h_JLV!clm<6x_yF>dX5SapQ9pr>z)p-Gl$5HV#qIarLG+56s?iJFX8`qhLn`rur`gr={pDF%hTDwOaI*hp?i-62|gOTZx?eXGQ(1ma>{wt~&T)<@GJgl)T5<Vv^{9<+7#Ye1o?7%+pHB+GnrY)s>X{go_GaK0m5@%b5XWZ)w_du`k#D}2=3)jDqJ<=a6Ti`G5|D}^{#BHAxDKl~z@!pu_(z3&ku|5z1h!<h@OW5zUIeddm#jFV-0p82DNCBBDjTD+^^)!B#+bMGDiQU3e-15dm1+BsGYMQ4u8B|ZckKxQ4^RuFbl%M<6P*OTXW%#<D6)erCpra@jhN?gQT7-Qs7sE-MZ62jE6Zia#t^UIeIdPpmwAlcCe}?>Znfc0SA#_}slXPrr@z!|w1}6=WmtQV_iM5{;BvO(#k=g5jEigKJU1tr<>?QkkF}|V3Y%a&zWCz<QSaVcM8hDQuak*^;nO&ql&8EQL=!bCu1}y`Zc>?I-xtVbRe}%g=5!wls;Vpi1^o6W`m>mx@B%4$o(OhZ;wc)M#pW9!)Xp`xxF_s5+8^nB}j%jU<?f{zs4Lu;GyKe=>rn+q!@AkJZzUt$Am3`Ug8Qj~X`z;AdK(TKO0t-f+*CF584*>XG`f2mUZK_rL-pt*IUIioUmi=e#5`umM;8ka&5E*fEQ42m320!W<c>ASjgR9$kNa8h{v$)`|f{X6$t<CP5IcHJ(wt8Sy()0Rap%R&;A@T+YaRzeXW;FumcD3JJjs^4ITi~&ksc?PPmsEzq8Q{dID5iRVU@~ItFJ`VO3bd9_t<86)#pLs0^bX#Yj9fB0FKP$ChQ@gSviOfJ1iq=oR7G=7k9Sv;+((t^d7g3cCh`IvW*M<@lw=>>r|XRaa8Q<LNW~@mi1l;}`pu}UE3j#(QE^@|-BY{A1Zw~d!w4&{n?ouFeq@cv7bu=1#vdc7zhNbmlg(NRG^9&?Tvm-M;Uzvp(e!K1W#<laPCjs&UL*92<Az$vJMPf$F0C7u;S#p0ZdsQ6Yj_p%bA`X!fM!$q<cRL}znTRwR3@@RvnHxSX8!=bRhnf#lY|ezOcTf~69L`$KQ+89y(3L|d6C9?GJ@4+Zw5wJpswa&YI*$e$hyQ3Hu4|fanr-l1q`xs9Qp5Xa_P$3qwZC?yz!zAF%Zcp=OC?2w?XhGIVNgd?2Z31u#q!SX3S`nYPNsDQH8a`;tzarR}*Q@84(A0sgYoPL>TJW-;6V20p>UOC?MQwGdB?-U}_I{MQMc5Typpf7_?oZ7jh~GBEBKPJrsszGa80~7;eTQtwdd|CCd|nb%gSrMoOV^koUE;V?Kso3(!b^!&%E{vf0(yW1b{=zGP_6!5q*+_z7hZ4*cNT=>~qj7%+tm9%+5nR2v!sOski?=%5a635;B&IIj)FCh3JP71ZFQ)S~|;ktdC9?O)&h!<i(!e%!P5Hz+H$5cq<55lXrKsFa}nUtXKVW^nJI6YIeq9BFu-x40$Z5H0w_?AG*+10~ybsD)KQV;&xwRi!u3Yu5{5k#C}X8%>x?;cWJsiq9I?N-T}1$TO6-BpyvrNRWplz^4VwkhTOZe%!}&j6H}@B#B?Ppv-t~<8pwg3Mi%ou<f$w%`LlYz}T%nEui#@bJrMDs-<w21n?h>1T!pP`+0jPau*QN|8yNjAQv+Y#gIwGC{e;rS82!HVTiI6j(JYpWnA2~+_<}M%#nlEYKqJdwF;J9;Nx!4K&Q1dY~6YAb{NA|bAP8l>0j}6DGUwm-C*V~GWI1S)ZL_5slOr^^kkNrCZ!}oLc1B+8b>60rgkY40@roQitey%Rbj_5s=58FD~pv=EP%8>R#Sp2gvey5)~^8)ib!T@(Q$oF0E01b*gkbGgtY}uEUUKHT&*M-A726zjw%)jK!-7OdtS|X<oVe+_pRsEF`e1jd=-3~%dmK!;a9&|L1&$`*FhF?48+7n4ROxZ^(d7MLewAa-WA$y4979pm*l$3W))Gb-9T!Z!9Y>y6=rWDRMXm9=KI2M_j01ahQ=%<`lDl0<!=6-A8WJ@fieCD0nRrF&yVE5C*!dBwRCksaV&eswY<~xE#d|z4qPYiJ3SzR7dxXcIvM7{>e3Gf68Tcv5t0|2f1}f0%52g;pkpDAG3GGQ3mMpP5WOg4^VE`qMUeob8)eImw=6p|dUZ{!IC?P02=%bmJe;xH$O*ovgf*zNN8mW}{Pnf<w7PQX1=QNU$5gt|ISGk7ax5>6+>eyN-3)gQin-iIPj{BxV&RP5s$kC-5eqsRQ2;VF4Stmz`DXOJ_wyr%7jO|1-qx_9AhJF{BWa?GuL}#n3k28tye(U@t~#V==wyc`C2>!rvc)?zh{J^P553<}8fA+J?#2U`$BXVV8QJARgs-Szu>`N#w@ynsx)M;j<Q`adnQFhMv9g0rISx}GV%^l#Jn)AK|KnGwdUzO$Au)V5Pl_6gCHfBrT{}Jo!zW^EC~yL@_i{-h3q<fc{a+iw#<hP0>A;!(0#A+0ZHc*H00h~cE*paQCM0lPT;G}jwTKx5#!`TuXR6myUG5HZ!#4hRuDcM`A`y{+4U3vvWv))uK!99;*Dqf?dBj~&J&rM-;<i#}!4?i-h2mAZA5V#X_acH^3!JI$B6nMhXsXoeRSHM%MbT5kBfenH54Ve0d7@?hzzQPzmC<|=r^m8e)l6Hg7PV=l8_|v-BE3Koi@$+I5#-JCo82yrqN!_Jfl}n(znV?r_&9PM=)Cqvq49Rby`aJEF9_^I(225gB9oXWmjyMyr?@UM*mPlwXSxBJ8d)1KPqa|RM3Uc-7hEZLS_5VhDHg7v2sLp4S^d}3gd8g6A(f0#mOTv_P~6k=Sy9=4(G{$vLV%I_m}MCw4d|L+w#8So9Tai84gK-JNoNDGAn4FR0!p4%j*}qQfw2<WV@LS@%*~~f(XQ)JikO-nrKX!d>WH-I-K}3-s@Y7}tnB)-fs9>2^=)g#%)(8)sJ1{QokW}Gp#-+_vT506oBI)?5ORcNizqDwK}<{zy#;@qM#hDC;W0WP=|MBjg}CvT)IJVlFG9m;dmXx<0CbstGZqYJP`Y>1S>|<;V+chVn~rM1b738c@gNlgEi*JVM0~@Y0VFAn(JTKO<HXigt3<eTlmSB#!r3{A#ncx{B-(O6nt5>Sxh9wMNjjDz;egLs_(V&i@NgJD$%u~9D~(nFK7ipP6wplBzRibg?Q6LcbWhAV4R;1f(_Z`*FOqs$JnU6uhp#XFjiXo5;PP!zI8c-&i94MWfEOpzZ|UiF(eR3y84TnJ*^kSk`R5JJmTco~{7pXt^EeAAAttLVK!CeJb;C!#KbE}Q+8Cc$|4aJ&v=JgTFF&%rZOXIMhoRE`g*xw3lLgH=UezXC)da8WD85j`mDr1<!iHQd`@bBo%ZJM~j(%d^>=E*7AxMRODS|OiVK^%TJ(gLr?0mzy^D5N0ovFZwhxh>=g0n)l;PeA@W8*zX2Pm`;Mjen%;#g@%XfL#pOCf<9!p|@G0uUnhxjEtatniIRbg>SFMY=E%4r>e|RXbTd9zHo5vrsgl<D>>@v7A)LQ+K(SNqzDNq?}3;k(!J`X`iM>B_|=xQ=SZIq^I+)ENmk+pKGwBoT2>|E*S&V#H-d6jq1&2CDG6Xix2YfO(u&-`@EIJU<v{FD>@2twTZFB>3FB9k6N~s=Mz=abgLe!#7RJ(H<iZy9vSi)pLzFMnB=LLyn|r|?RZY6UczyFs~}}OuW9~sbvxTHNvtt?R+BR2>^v-7xZ`ml6j!1iDz5UOow!7>E{87mP>7#H%Qn^Il~4H)Gp<nw1uNxJB)-DmkQE>|$)sO|1~3_{HW+*!!Yh4-j4Y|QOhmW<=Pa`);gfKU2g+|{bQ70PD}lyf|Ji~3^8T|Agw<jbzE2y;pSmCHs3Ig8p_RD-vb{7^@)#_shlj?T(C{ip16}8N00|{=2>M{%u|<p#gW>0!v@6lAcZ|_-iiNhGB#K95zze1Z1^#sj*MO1+JYE5IYBKXRK*W)W$7zCx4ew3hltEj<wNY+L%N)NV$OjD5@zmUH-juY2CC1)i7Psiud8(bj%N4H^$hb<DKOXoE82n2!iy5LfUy_W897XQ)a->=1+w&M%V;kxc?9oz9Xao@Hsfr^dQI=OO;6<SJnoKQgv#Nh!q_8K(=oaj2S8ti*hDb7m7m128Gb_@*KEmw`8HDEKE(((<<t@Rgag6SKc$bALw6yiw(VEg+Ie`t!ZDZ1<{AvzNp`DnueU=IDoaaKd=d#9)&|DL7(Rd4Y#+KU<&JFSVPHH~%Q^z$&pfXP&B5-cV;KZEVq)~tO?5K9Cx_v?E3>!d#S=}IkSp`niF+vns(l$1>D7)JCf5u`~f*{d9$CzL9dP&qL=C4?9^^xC1`t0)<S+J}*dfASi_M2G0U~(OV2BR-1M3ZVCkaQA}er^mZp)idakpa%{_TW`HE4ZQy$ZZ7O@)T8|rt_Qh0^qDNu%J;xG<1M4F-w|AT@>F^QJiId?*+1JM9L~3;W-&t1|WESF_a2hWCuhuO?#n9ynYXZ`bJhqyAhfVgx7dfOocy_2!jua75)R`MlofISQEC?&V{37tPzJP*UDMz<A@srX15}Jt<@O{LBXi!9g68p>@Ws<s~$6yE#*~4Na#%%ARY<+rCqov@#}ZV1Dv#zAE4E$v>Zr`x36TQ6>NXy@tcs+VRSBG4S~G=b?3PJj<>aqb&TTMnQ{qCJUU?T7uZWYC&$CxGnuF*&g%`EWtR@R@n_vKNcJ+LobQ2)y(FV@CxP-|PpgvlwW<S50{H46CG{vU!3-D3X@lsHO0PrFi9xvWH;u4=-2g{E|8<D^=fa~MGmn4%R#1bbW65y51z3S_WF)ZMU{kJr70p6_an|ktRK=vth?G1eu?LW-Oe<++PRD2tj{3Rk{Z}e_vOv(hMyMCiDlcQ9ZrC`anr+5l2w)2{%KQul#~V+?kx<w+KF_$?LVZ?0lF%HeqVhMiOaLGb?)>i)VUGAw$<DyVK{4l&avR`x_lwxY4O{))Te^E|lK>y`HsF(3dNFL$dmzGu7N>>R3rGPKMV{`^@FJEj>zPb<0@qoq$=DU@=3P%KB^^QhWy-`ILgV;$YH41~gys$SN&-+4DzmG4sBKWnprD-nb&YCl^dL7ls&OF3183G?6Y%)^Uh-`m)L`(%{0g|8&nG!SgyJP1Eb2f<c)kCSh|7gq2qD+Y#ak*}UL59sOl%p936mXDc##-~iP&4;en(>kqG4@n1%sgZ8Rbu`xflw=bx0u5b(sa{$M78nR|^rEZ~(0Ry=1MYSZpkf_!>l863SN41JsVT1>2d1j!c2TckCV%(X6s5*}Cd1yiSX=RBs$H*zE6A9E<FTLyE&<<u7O;s=|j8vH>Ae->rj-olzcgW(@+O$nhO&a>W6mEzZJyWXg<n9(`Qb7{DZNhGp!8Nb24cbZ&`Y>GrelXoYpttrng-|C(nccD-d_V^vXQR>ffI0GKMika_7w!u8EIKJ}P1D*~#LSQ>b)L~iZQ_<+AZ0u~uIZ~WS|H4^kEG|sh%nOG<M%2il4T$*47woCbBpQ)Zr?ytZ1mvuDrmqpo(XsXlpwBPNI8Wj|hY19euVa6%dr0waO!)jV*zV<N8l0!%(*&gz!qg>AiYG11bAafo1Qd!vV%Q;2L5W_`w=>>k4f_=&k7M!fV`1B#1_jSy{T<pcLu*{xlFn6QY!>TUGwjXGk5_vH?8wE`qgu|0H7>*%eq$UhCduw@EOe+jXL)OHGr)d_6as(-*I9Y_$8R9q2MROzfJFi+QcM1}$lTxpvq<g5LrG5ol46YbZZaeILQ%Po>*w?HN=V*#4H1QvhM<L~u*wYM*fVD62IMMAM8WChjAA!?b$tAZ1*eMb7KG07#R3QLUcMoG5T2s{j3U-w`4l6P^RQP>X!Lih>GJk{+c&%`R$d$zdLH2F2>Tu$ju{=>6zQ?cnb%VGzlLhZ`-_vY@4_PR5Jewk;I}7nWq)GWG{zyI_1kA`)b8<>^&x}lo2B*T36TBT6X?Y!vjsb-6DC~3&O~h=h<tM3q6iG-~H_Woaz!5Y!I?b;)>R^3qU;d@EbV*YfH^*e9#TJvpyqWK(H6wkT=3UuCBun)Vmcx?2#xX1;RAy=jogIdGU328l2fuMbEGI9moG8ZM|MF8@&P=4~b>ol03HpxSF#e%hFz8&k=qbQjkDxD6hHJf30X+2rLvR+cmQ8<r;{{3z2pP-is2Y;FrqyK=8#PLR%dy3H_w7wrdiYw`3JpHDdZd_Zg3KIKN?G8D&+o;TIo>~Ofi6)0oH1QVuM431Ppa2Rv!i@xeJ4owN`yZEN(WCtDgQ}N(v>@M$`p+_`oO8Z`fc!(f1{GbF|iM_aqWi)B35!$L+XgtE_m^P=uwXrE}$xCiTqrgcZ`u*6|X%jl)g&?4yjgt-muTiORN~Xn0ghKY!H^n^F8}ONVVraAZlgAIqpI0Nnf^5UO-GDZB^J&mFJ&F66^;+!yAYx#+2up4JLJUYI3$~?3?}%=)P{vN0U^}%nnTY3N_;^6y;ljO80LHa5?nOyLA|R3w6XbpSz2`F!kRMaPQ4H^05L%9Q?I^XWPqU1Dr@jfoN{#F~s4ul<j6ZXOd;^ffD~bG&-VpR#|-{;dW-EeA4#WAz?&@z`sW=p`@Q(F;UtW1!!h4^;Bj#4@Wl=mi}rzV&6BjCkUF-7;V+a128H*w6!c3&ZNV!%hoKz&n3mW46SNEsGwA=G(A8F1||EE4JIIsTYy!HhvsS@XNeDQTJ-O`D;neV>Q#9yOKIi}&_PB&s+G8uXrizuMqaz5!5v&YjfMkc?fX?I1&1iFMbX{UOjwvUXN=iD4dYM_{S3r=6#@?KFo868z7HVyq57?3^L$5<8)-29`z6y^kKz2JW=xU-)xKo*p=t&Wyu%}(z(P^U!+Wtd`N1!hj~C=qDpAGZ3WZV|Ag-7X)-{v~h9R?PxFRZmH04g!f6diIQUr}R^iiK1#Rv<+7i;eNo<>M>Ak5CQg}xFvRC}vw8yGi8taKsZChpA--|0+#KZS;YHFLSaXldwY9kDSsA7<sp5@TUS#*}UDc|3aTp8{Vq9YdxK(ETgn!RNS(uy_A=OmV(9&9uI8BP);a8v}9Ib;&p?UY1H17+c(6$?Ph6kDGRz&_0dP(pM>lr58IEOtF%0!}jBIq{d|H)0ti*1|o|u8#oN!0TGIg{KD*>k&JBNXkf1<pLEIN&e8EigKZwgKBtU;_NQA=MqW-Y>N&#yHI{vt7T6e92$;aXXN$>_&$2L&pV^{!kd+Jq!u&wD9Q*)BAcH3)03|>0&jT?cFOa#Vqs1x|0@xpjamQaa>b^mQVGch~Brx!_{@AT!phNb3P(Q&HG~<$4WG*9y*8eQn2&28utx4Yz{|pm?mU_O4v=)5KIeZ)G0G7gGS>O%skP1bd!NUqb9y~lu>05-rCbKB5S&YCWEU+vd2{o{RA{wsPvwp&Ku~@`yc2qq1By_GOg#68xfgd7&=>f7vVevA~tL#vY?fm{J)Bimm>kS629!LR3Rg;GHv`yezjSJF@j47&5zl6fR8D7e|bym%*&u3a{{($iw7%aJ7Z6Q@~aRSTgaGStXd=BQAz#=nofThZ-9!sxu;>*`{DqDQe6~F@^ar$4wF8Op<8L_P3e4iGYv&x-!=g%cfRNe!s%S;TLp%FVo*X!5Z20o0=XDA&UP1W~i*>KDG;qNdYh`pgljK0_gzWnGE(cvs&wy0mj?LFnV73iSwl0&8wQ1#}09d3fdVUOYOvs;$Ygk`NwMOR{P7_Vpev2$2~mgF~7EPz7>B+&Z6n1<gmlh!*Ams`wav$?`^^&%sI5BV=|yX^<6L)=5akUYMUFmr%+T1oO9Q5AzzgH$=lMg1?0)_1W_#EGqAo@fY?8SS)e48kqTLOs~xQRV4Pq<^~eyxGLppAyIRFmNT5NyQG1e5lHmSF#}=#ssM6=ejOLBo)3txdwiF>CWjB$1KUzo=_#4+E~Nc7+(It>xD>@_scP(Ab~2?aMOA$r9r_^Bx|Qq@Yd9t?_tRQ=dq)6^N^;?ut<j#KacC+y#)s8S{;-!2fW~eo`#PoDR2~oLitAFx~NK4`WY=V08rEaVF6%-s6GHYUZJIgq=Oj{(2R%Bo&HHASj(f@-gF7S9ggHc4oKbDE=KDWR_|5h=Z{fh;Lgyjkmh(-hE$qvRJ6{El|(s;l<YQJ$FJKEvLfXQe-cvwfPq;V07M9lIsgG4*j=077#3adN*GSj50{60CIGMls}-j+Qsa%y%RW>y0Tk;)(-RA!Yu*EFg2Fz5&>5y1sbUpM=sDV!O7qnc7|&8PcA-zUoxW-jgWOX?){I;df{E}l%<w#On?ZOqa*TxMGJbT%Si3<?C}@{uI_BR`(7O{(58wA2JT*O=Fga{yFpBN2vrw<HB}~JGL@K2CvxzLE3;l^cTciY}zlb|f0bTGYz6e?^R!NwkMLoYgc}f)PZaVcJ#fB#PnhGT{wiQx)PKS_EhMGgT(yGUawl?fW$99}UPF|omnB(+e1vB>%N#5$*!tRn&7kBNcw{yO1*7h2zie84HT(N}8)!zwt3=@5~9)2W?US9buEg8{%YC{uBNNxg7Eh5I~15RiPoEW$YVc`Z79u7?J=FH3#M-NT#0q|6d_nP7UV<HX043yJrlv*xG!R}c>=0O{%K(!H<(=hlY-mTi&u|u#Ga(-fx4K_4RGr?5r<#v{xRQPa%lE_lxy9B=I4b4d{v`EbD=V(JBA;(Fs==CA*NgB#@o*t(Q^~K}I1T+G*fXr(O8Gj-t4CUoUKUJ%?5!#6H5r(azW#^vEJ2zj|`RnTtwQAOORe+pkA#o7!G<NM$U}{0sLvXG81o28W@|_`*>0?)G#$aG&bShZB+K%cmWyRKUZ_Q`yu;y1Y>Iaj;2xawf+8ctkgoMu`%RS{Uml2=F;L>9x+l0QUoyK(r3o#r?CZ>q{Ih}9_m<>PNLjigM2L3n~enr+Je=w5*n4u}g*Cd&29F4LEkmae%KB1PYcGA^WLf_w7P>GMCW8>~lqe|ld0A!C2RH7YG6?rloM7?c<S|!Q0-+QQ*KDmZ2{NI&~MkW+pI0uJtVCWaY2o2Ob;0Vx|xjvD0T6mm6%8x81>aSQ9yfL5t0*0539FgOYMAIlL8E~pqZL9-DKCP^Z8`ES3)9=Lx0t$Dds)=h)sf-$8il``Xt+L?rtSXu8te-6HO!1X%%ro>2aD3c$tRsKAc<;BY9$-5Iyjt=$|GM2?#8xV%NE)hhKt56YIOp(s##+v||DHLkt1}~DdO(@Zd_%9esj}Tz3<$`IMuav1ZhBLw>Gs_Y0x(jzS;*O2NkPde?)<dOIzo9<XR2<0EQc0qD?1DUV=`D2HcEdD8(n_A{DRl<spVWBieKj?4x@E}sM7L6J`aW(zb<OKm*;<d*_X4sNO$&!O0C%!&wvGz)*7o){nQMCZTSV^p7EfOX8BUb_&FeJUT0dU=_@Q}GGt3oVquCz+`#yQ(<!9Er!$G+H7Hi4F6Ff~iWN*(ejV5XY(Wr7!$i0ju^=WO!RZ<lf&!Snw^;ucL#q^JtyM={tj&Gcm9Ro7s7)*UJ29wsA+A50z8_@+B$ZoC1U_vEGLXRZRQtnE{&;~sE6oJyP2?hNW-KLH!;=C8AKxaHx>|jv?95W)jmr{BCQcv=f?$(JV#b%WmJ1~|2o@bVwet=4s*ouoh1v@`RqPHP)s|CQl>@W<E>BXzuqh1}2>2pHWyT7h9oSjjxfSXyGePz-j0kUJ2EMvLWpk`3Tq)j0QfrzUi4*fr?50QsAvQBGCe&eEo}P|c?x&X;5E&{j_Tp`lR}9zwvvp>|e#J-K?4Rg~8|FK9Byodv(fke7wW^X;`j(GP<vDn!Lx{rdQb^8=Y;b_qxb5VSq$6iW(}(e7(A@JF$akDb2Kh4sZv789P+DaD8uavxAXAc&hE0S#(vtErdC{|8n5VRI{-(0aCP7Ku_0}PhuW*H^iHECd_9^L01u^@7Yc;DRd}=Jg4#IMl;w=_>;#J$j__LKcMI~KWfNOnn=#KF}ImTsYLD`M1Q05eRKy9Pw%g^>SqlE*cfC4(@L@7kjl4?2tUp%NvqIMdT4wRU=+l)YEH?v0Sa2>A2%1Es?VfTsPJCDh7aX<%!=YJVe%9K({kx}m4#1T)@Up&A+9>yTJ0%QVe0w9nRpv$Iu!WJQ-rfC6~9z;&kFK+bFN%aN-VcexcL=-Jok@AEj#gm!q!l<fUYzE_U5|R<k)qtmkC1aT?llozzrE?k2r^IzMd7kjXHf}#)$!ARKXqt9F6G0krXf`%hw|I3vm@qM-fCjPA0R)H<9334S9vwos^@{*b3rf0GPdZ%@7`Q-;7@%PQFfnPaY7v8+=}BZ_)JM~C+I}!PO%Emj4ii>WW7C_cY4u-K=uAA$_452PXl+HJG8!lntn>Q5nLqto1o$TWeUMpmH}8~HuwXO3J^_>IRy!2>i7&<>gb7xd+T|I!Mw)2E`RK}wu+8=H@iF4q^-fb_M57TA0xcmHq${MMg3Y=-q6gV--Rb9aHgL1enq3nRvvBIk%i?RxoHf1iPK&c}d!4tf>k;d)^Vd4c=kLzS$;wG-lq?v|#M($ZVIzs5Mop8nD-y93u@tJ4!35lB(m-+IBqhYeuBIM<aKdw4O+*5tktf6m1<N(DD-$qDOrkK)i58N`Bv&|rgACw?Bj-7{I%NbOSR5S>oDLo!#|~U!g9}7-aBOI}ItMqdA;F4FA%hN9kdVR)@H;U|V&W)4K!}cs7I%V@PV^CR2@#^3$BA&&73)fbG(rX(NFR&zxk#U>qZQ(zwUp)Obue8N<tD?<BxCETPUOAGEv1y7n;(*mj+76i5~-9ZQbdzqr2UI!if$v&0M+qTeN6B@?QVp9TOq5?Au7L@kwo^giF{95bv2@NPbX@V11pk)`^+%s>0IlQ9)*)5kU>|^hlzwRxGoWE|C3cC3pUD-e6zM7s|&rHoHA*}Oe(dQ$wvy?XsxCPRKT*HU>Y`1m0p)9O)e7+2z*=>i(^0_QAc7D>IEve@Vu9l7QzA(JoxbKB$Y507M8yd`Dh`sHK2bDbjlgK@!q^mv^ZZ1OIfH&;msY_?$ub$TgDQ!5u_K0@pClRrK412J{b=qrHWAqzxJJXaQC`g?}nB4P@(T?Xe6()-Dd0<j0-i{%Y>}YxUd(xhhoOdU^YP)eYLTsHI%nEc0YT1HK(W9w(vyNZhZq|4r4@BA&NDaA8PCdYBW4UdtrCnT<G4}uWRF)z1IGXS+kwiw)^XLqsw8v;Tu|fWI`X-gBlu;^D{PM<32J$V6q5#-{ZnT!?)?~DW|BQQf?LQwrh;97JJFmLo+(tt{qz_@-1X7LaOEI!aMsi@wo<b{vAdoB{vJV*ED^EzX}~<Fb_V}6&P2dyEw1vD`YS}H$P(<`Q4)fALKl4EOMCRuo-)`_-OQw+TZr&Tj!k)r$u#ER?c^X8f}@~z*1Bq)HcdfP@Td`p~1=EKo~vy+V1;aZqQ>1F~2njYHxF$jAYJyDo@<@8jSlkuesI>w5`Q3lQo$zWppSpZ7}~CW8;3wJoy}$!R@NkHpoWXb~BP=zV0PIbR^rxLOd+3qeHj)-=2KmZKYcArRvAO+N|xk+tan+CBHpaKDOdqNlaHOj-ylM+@~@l2%Wa`TV8QhQC5~3$b!^B)=C3a>)!D{Z3&q{R>4kTu6HMFzOA8qXI}-}BC}d`dtUhvowN_y%|VCOZ)|K@wlC7U_33qgxUhe?J|ybThb2ZPL>(M5j8gV2>Z+*g$_7#;MI!ZNO9%=T77w@UB1zetu6}1ZDwAOqE9FZ2T&T!+LLcgaaquu>s5l8t84t=U;mpL8Dh`7J1#Pvk!qhBygZt0&O}F1xtjGvDmz}od8pi$ZM<H3T9+&}!3MLs^oHhMh)7`qlQLf-H!k>svPDDmpV|3nJx4MtH(OIn(uswB;UGpOmp<ogKg%~7Qp)G8=_l)p~yz#bcR}evaUsjB34)3D7&lZ;v)52W)zSXxJ&4&=ve*24K1f`N$i>VMLQu4t$W}-w%hGc@3U{{IC#N}ElCRdXVIKkAjAHR$cLJSYVma$w0<1#&eEw*G-sZ>(AOpH|VVrAI{E0vJYES2O+Ge+n~dci1<?&X+63nN}!R#dFZ#CpM~jERW`Q&a1rq|)Cd6>CL>QJGP>N+T+{a$Ve0jFO9tv4VLO2?}>5Z26M2mHKw6q>74qS0s|pG%{k_O*7V~v9&Ux_W6vaQS&geJo8wKYI=R-OcDeFF`xk>qau?}+h-!NfUrSk%GkGk&BT2$BgV3Q+ULVrvcD*vl4)vjAKa%&#tW0l`(nq6ks=bgILYd@(yO;0x70k9|LMDX?$CW1x^>^D(S2u(-Qe?N(LvU|^hRdAR3C#<V*VI1GyBa|7SUjK-?Za!N0VPq?*dHkyEj(Hx>}N<OnZE|>`ftSs&VM-t`o=lsP*`o?&_xH8;$3z$IkP7uFqDgcV26a3=ZVpiS=<a7T2&9PARgP`SUlOXUO?Y_I~+QUF^<AZx4Eg%lK<~154y&$!X!m5|cmM{4J9E;?(Q=`fnM-);&RQ+`4aDFis&yT@L$i9HSac{;$Hf%FEGK(&XcpEdIOmLT%evNBdo=p)-!$nzv3bJ}Z~uKihT-dS?tA9S|KMGB`Fs#CF?|pJV9Y`*+ZJe313`pEo)f<L^3$Ft(=i8UB1fax?G0d+nLs9e-k4GeM4sZNEQ4BV!|j1c(wJJ}$ri?z?us*BWEPeU4BaI{&LewRqQgKiJFB*SR5YI{F;Gm(Kedf`~#I#Tw8NF+B(Lm|W|Q0SegQ(0FJz9UV3t8&}Eb@>gx%%<H>wUE@}`(cgnl-TT;Z)y2pUI>XrfzP0~$`*+I94f4i$yFQm*@nnD7blS2C9mSHkhL?n{=_nsx3DY|Ym^|YEjSdfwsXM$*nvM<}%w+<^1_2t5j*bV4UX^Pi=5#R<$O}VcnsUku!!V;u%XD2PCu+G=)TRsO;;xHo&vdK)n+3B}MCZc@j%fqL#K8l{Mv3Ww4v32e1g-{J1Ix<g!ay!0ntRp|qtxFqbnO-6A>^qr{pPW?bIx)5UD)6z`?g$2I%Y9auT`lMq7nixoHxfnp{i<xv!nzCCG#@5x~DwYHrVboA&H`K=#1i^z1d14`x2rOgfSG0x@^;tqoxpFSSJ@4Bv=U#$cgyXQ&v)?QXGK7$aZ3zL!}yUNnKQ%*r<W96k$yBLPAz`@!qOk7YKE6B2bDzASD+O=%WpQkR(W=P$1bv*+kPwcS2AIyQq|?Tq+_S{g=3}?ou%#8uND9|FvBVr(ZtGDv8KQ=>n$~KiB!TK+kQXX8v|j+loz>yD3KtwmxlZc5l#Ie`>?Fuuv$5Z6l18$O0u<bbZa=y%M#E^;=X|Zapdp6}oTO|IHpu#+la)O64*r);{K-N*K!p!(~vEgxbiW!y>aLSE$1xBtqfP0Ko|ntnh%J``ulfO{~Ng8#XHfpaa8D02~;R2m~^DNE}T=QTYMlsS?Z}@%$B}bGaxWfc}*SPi5!=u!z^8<Tx0d;05ZqE*Wn!qv9!O?O*0CU*_f(D>g}ExI+WAey6G${!u&P4zC*8;~ZUaL%sScJ?|0g-qP@t4-0r6!KY=}yM`!#N5B<6NdHgdK?;*nBTNZi&q2aftY4(|9hX=1Y)jM@e0^`<UPwiHs_L1<U+|m$-C|NK2&5KyWw_nJF=TEe=H}q3wQOA}a~wz`kKT0ra>hX39MQSjYb*HWM)^UPo-VAb{~vcuojy}=+r*}EnN=OZz2Ak3yWzrtzp%`=z#K}xZ3b}Nf&BT@DO?#YUGHb=Qh&$lQK<v6z#E)C%O)I{E3_6=<p3u%q_Y0;#AXQX6%Kb@3!6PjpSa$ZeG;m;HC$GZjUg1L0Wc;WTwRTZJw?<Canwvcf5z--7L7SFTg3)F`{6EDL}9rDVn&>v0nVt(aqp59+ww_^l}R<M`0WNcPZ;;YvM@xbwVcGD<X~i60x~$q+9T5{F2Jcd;ImJ)wdq03nfY{K8$dUyOR_g29E+Rzu5mJPLqa1a4VENsaAVJFAhedMn5lLv-#lc6n4R19o84_d)!e|I3gdsE4u=YU2R2g-#Z$W@yvM*y9@dmYAgF^fmxN&aNhp+<UbRjm%c>aN+1z(ZGZc}VPi>~J=Hlr_#Jx?}ikG?XR6+Ko1s90aeq+#~B+XOcM$HeF)HS)pI^ivxN^m!PvJ^3*s^h0$j}~)mcDe~INst`jM($4?ntwY***BzIk=eBz!v;)G0uKU=dVP||0LRE_P~I4ZXXbysYLa6ASNmAa%ogW^=#z&FeM1wVNq{OItK*n*VsRi(ekShAGRTIMHLvjKb+tbYY0}%5>3K?r`drQLOG@23Yq>6I_M~+&9y}T%Tsn*nt;4($*2(q7&jQCehe*$&h#L`pn-cBcxve=7nxEi#uK2_Siu;R&k362A$sp&k<X)#)(5na7H6b=ksdBKT_~&;vZR+8p?pC!Jipuq}9mZUw(py|p66w`y-DUjTcM3w->C7^BsdWX$9bLRH%>xBAUd8Ad)A+}fE93^k5hHTolRh3@5;d2Smm-XI!ZKTxVdG5IV{;Pytbp{~q0#Ws{zB2HNsqubMRrghYRJ=5yFwykl1NmUEI6VxtjM4Wlr=q{-G!EjW4Wq3%YKy?ERrC6RTAsPGK9ly3=f(}U%HufUh7Sxa#ho<G%>Dh@wO_0z=9BKHX#CgZUr#`|M6?mR-uvE2?taN)dJ)hMB6Jr8x>70i9)RA=r~(wh!0?QCW%?*6Q977mzOes(#>Vkkq}&b9!BoeyX)h#Y}B(bsF5^f=4p|iLkSoPiAcz3iUoTu{XV7^+qFr-U%B$7f9mHaEcz~XRrgoH&HU%yU4Vue7_C0!Y09DK;nG$wB7HK~Ks<yr$lp`bz-U&md$kw%=~F$mP0A?Q+U?MS0YW1?;JN*v7+a|CLm#3BFb%!eDfX#?z7{mTdK$=CdmX_70NFN#W#?}v`G`?45&?kXSU^l?wciArVMK|LBY8U7)v1FfI;(@>Fi9X?`FEfe)W>ZxDUsWZAZ#%caj&9fi)PAWZP-ivdaw1*X*kq6SQ7k)K(RE@D4~XwPsg-0C_)n45t5EyQUQBls;!(fUNDdE@5*TBU1;>Jb@;eaTUV21k563NP5+ChA%PjlA&3tOnz>5yokg)wfFRv0q}HtLY4Qjg-T)-J4HeF<0CVl;F5n%vu^tw=e_@6}B!DRr2p6Uljp-og5-MovrVnthOeVCex17sfmdygTv3rqSY`_l^nxtIM*o^hTl_(4ErdDGh5$I7Eks}AegVpDOA`EkaA{I-vWX{iT0~p2HUq<v9{QIMq+&IIT^$@P5kJL|Ae)YlL<N*QBTwM~uuRI~*<=dNKt5+^srY07{h$s5&y~>em_T<dRdqQ`v)S_8t!2MV_@GpXi*&2DpgD@Pa+jomRhQ|}`AnfmhsH6WJRJu4(uZPGHZgoFkTJ`dE!*tHg`S@JLd23b6wtoGu9Q_t~uoOlh%Ew>2wvPt9XD)Kb@*iYxYR~9O4$k>UCjYy}88S^7S>fs`C-e$~6;MQYHn?S*ZHZpGgoPnF75d8{ZPeJPU^m3dbucQY{N`+Iq8JLPv9&z{{=0TRW@1~t&2rFr@*2w%dn=EYS8Yp8qxD$Qn5<>DlrXlTwH%ZXv208)ihRq($nx5iE!w-xhd`jb@rF2X5r{iDsTxE;6w~Cc)Lqa2J%L>Wz;L3KKh<7yZ@+o~V%Wo<S~KdBtakL7eTC<is3mjg(PPyi;VDW90k03L61P8}T4v0Dj@6w#kAE)xz>Xb-P4uZ3sepnCz8feP*zU_pJJ8VKx|b$<hp_e*=7bL+ALxx#77jaM>`{CID-xZyi!JB|(jnaH-xSjtC6xG#7+jrk;7XS~N=ELle^dNK-KDGw`dnp$`k;|5<RV{;%+Nba35V=6ipSVe_z!@A_*fB?+vm0B4MH9q_wg;?aMTsA2fe7(Z%0eXbOWSm{Wm^7J22=2uQY_Rzm8-Yko_Ga$ulI0Ga0O^b&r0HFB1=Xojbd;Tj^S1crk+#=e7qHH&hCDJO?0pDR*39fmhewI?}UQH1rOsM1gc{L7i}0G5o0A2xwF>e%Pj-YcZz%u}OO}Os%ng_4z8cTQL+2l;D$OcfDzBSS>I*IW`0)z(ZV^0!2K%ejpdxli|?h-_R7tmKehhCF;i_Es1OSC{QCCR`QD!GRcMcsJM*BMLI09z@mdx4Bu2Er9egPyb%UcpvTqKJ^DL~p*f1}9nUfOsTjv>&#l(=pIll%8VgUn1tjP-SJ6{IcB6(Hnr~0xBQQm*g*gCQpE9XJ!qx*B+eH2+yobmvc>#?<WInkws_{w@cc_rpKZLlzX(BrOEFJ(&QB#6<K*JP_c417%<+%G=FQ-cbTFO4Ys9aQo2m2ULN~Tnfs^G7a#muPd90yNJS`J(xNCX?-wIM8mo0eP3>C%w#onxx;h6MMtLz|!~FW#mHrtMCy{VNs0#zl_OE+%9_YJGIfTgr!dhLb?27w;|~%9wmFyss1)1_};b6mZ}lyxbM$tgWg4|09MaJ?dPj92uma9Z9bk7GZ(d$|#{2w!2*Hr{V&VWiidcYEz~PEr(xc84paScxv!}dqLiT`Bw)xrBklh`Z^!8-~V!d4u>BR!)aEAo$j9SQzuy2co^S6gY8@jo(NQ}mN6S+n+Tm^By4>ctl{tm{v|svdo;M6wIjHey&xiy+2s*moLioL4MTtKF!cVAV{_eklX@PO+KphqtjdA7@n9ey{f-49>*Ud>fLD9pQMRpa3#AsAeDgLEoFnqdW{Qpv&1sjDnPSHdAOZkMFv{IBxF;2*ZU+WJ2{+>Zxo{y20zb28<^Ss&h*C^l63P8*rJ1Hk&?7b?NY9MrlOQ5#wl{T7JrUwsWvAu~HSAtcq@`fxs%B5Y=^V`BD5>3Bl7^&UxTQl?j1{c&JC8c{el{?5#1_%4=r5f1nDpq`+4&n+nZxJCf`mTj7<MrCp^wIRv_Xvjy(*4wvZNwB6f*{n5O4a@sa*_U(me90vPkdzuwk|+f+#9BgB@o|8n%yW<J~Q`Qq@aXqH{%)K!5|4$}fG56+W0}WMDt!>GK{w6(*$~=YZ%x$b1^A7Az*#2m*bv0D|(pQ-JX6cS(gJ6a`=-1$p?9X;6R`Iy6J1*~0+DiH!F`atrlVfq-=oZbG|QhFI$YMZ6M1-RA&U$s;dX(i(;c6FNd~2irU+DlSz*qRN5kMK2<@EM6n3ytNYHW>K2`T1QkR^m<7$JNdbgau2pWV2gI|hO%nvK&0I^G}w5<l?JUQJT)H$Z4|Ne;EcrSbtTBLqJ(M;`h);<?EL?3i{yqyGI;|?DN&WEhc`_kiPx)FvN*mdnV%55nVXgR9S+BlhJcE~6*~oVup{M=;1_kpA@Plp;E;Gy^w$lE3wy;jB)%9TAs9B1u$f3`iF8bfq;^as!&YQOmh~q;QUZmUC6XvrWjS*vFCE$^RTWm+7VJo6AqjbyA3{s`bQJqE<J@^!RARf@<D#X?pU~SE&-y*RqkIagVj7PGqo#j-JLaRm!GI%l&}LGM6iEfFAB<YExl<LNy{(p^&)a^NF;OGfj{>DjEdI3pUQq}7{#Hk08|i9eY9yC6ikP|OwMfjR2dd_u3s72y0ribGbNqxVZ&=w7NlV2hlZTIR@>(o9w$d>-+{qDC<Y5hNz=J2%7P~`iVs};Mz~JWqA6p1hZlGaC@jh8MWhGe}h<n!`gCU6Nw=t3D4@p%D_>H9>3nycY9T(R}_G-YtxmumH7a5cuN_~s<Lui>C^nU;YS-}TCVbDX1i@knYSoe^`lXU&W_ZFqU6H4AIXgXU&y$`RB8=uLwwmb0$#GPh?69ufxfL0t{dD)|g?&p3tLqTf`o)H}Ab$oc*mTkJ#ZZjyML2xT4P``q<s`l?;T;mt9aB40PWcX*X@Yu~Rni~I)9L`l9Zb6R3dJ}tGMOXG7Oa<pR((%v~x=PRCdqvc;&(Vf(or7>xdsNXi${Ah42RUY#g~AW#o}V}~#B~ntRG5yl0ITOCWtJ-m@LgRH1XSrC6^W-KtH4J|R2Sk5wE)X(b0i@hLKRbZLWKk2L3}ot&K!I&o_~ZOx~PeuzUK8evXdx;ajE%>!jp+Fh^p3LbSyUi=4@?CwKs+~3G_qWXqqzfoJ|_I1fswOBUf%_H46i=`wK3gEUF6JlwCN?h|wp_PGB(m-h1ksuOoL~m<FMI$&6~t0BV#8U|MD(w0b<iNAf^Rw-VJyJX0m=(^$KNTboBV#%1QYsV{C9%w`-xwwE7-_w+|&hW2V1bI3?t&MyFZ!LsjXs{%NeY#|4Y3f9fFQoFrp5CN40Pd%qR)kkw0soHF84n-5;5@;<D(ft>Sq$^f((5$^L9vgfbLVU;~@pr@Lk!qV0SuD4qqr}XMU$`sp58m)XuNL#kf?QDcEpSE?<aO1{i}fMh*&gpEQlG4wu-V_NJ*K5$pLm6B`aH8Of2Z?~OKF?2=H9aiK^A?F<l_%cD5_Nd76>QDfV<CPhzp1Iv+@Ol6AE*Vh)hi0pL7AN^~|uBAK_czx1z&>ZlN|9h;0-y0n$;<Wt$kxgI5j()Z@fkp{%_RDS7)abW~eNMf3rs<Uy=$FI-KgT5(Ui)XNaZwi+Z!1L%E48VtR_3C=FVFttTjc>f!CX}N4KTL26QiWgf_mn>$y{7VaedskuYEI(fhe!A5AFn(n@6^TmG0e9=~e~OA=Davu*?0Jw)At2het2@?vwc0{k#wKb2y}ac{A#2@?xU1+4>liNqv7;O_!cKbU5tAlAC5jc31HYAwK^O0Gz5)iQIR0oyQdGla3RHK0N#r1fBz!L39T0VfxBKa1cm%eJ1JR??V(b>vxZH)}d3y3kp2DpbTB`TioOr9ZV`3i*o4jRi)Jh)fkGQ5a`?2r*Kl`~BKC-5oTiskXot(Y4xfd2iSxUzm+@W~JNuD8QwUK-HMwC20&8`uIP<@X~<TOb@X?_MACL?ZC(3;R~lcUhch;vN@`V{u;iuD~Z;(ldYdzAVm==X32IkyQ^f1g;5>!J^&%mR31qzc<UCR#h|u?(lIrB~RragH~kpa+s*iAKH*|Hha=-JlBvsMXpUH>04%pLZ~fN32lBDs7@Fl>UqL`9hcAjGXNN4Uy?^Au(iI#PzD_clP_$e%NDxgmf2WXD^4)*}IHV@GR=w%0vx#hLentB%1tycm_q}C5yOq$a2BaHZzaIcQOnh<VMCufIEykN`wvFc^6LPYopeYkAR6AY`f(kGvM0G2o)DAF|xStPQ~cgNv<O42H&9$LP<a%b|dGJ&w9XL#Ndx1%HDX*6BQ&#QqPQKn5v3n?ku}VJY~ytL;(+!O&bAeWTf2vnx*I@5HWCm4hXFLr2Pykjl%|(8ExPO5pzToY0$J$tgQe(@Irxp`GL&TZ&4t>dmNLF4um%o$DCbwk;E*_JzPy#oG%IQ9>%aKIMIWJbiW6@Kv~A^47qdl@Pj!)BQ*?c6tS}4g3k=}3d^M>nGQCTxnyM8ex#jTXXmB(Mwl_mJv2B<_yi3tZbQh+2%wbl-hUSnn%p9ukT4(bTCnn>2WtuW`9o0kJxxR}_Vuve8b;XMi~bQqGMeTvqtmjaD-tCamF_W=otUtIl@hwwi#tr&9t*)2x(04B+<l&P9mZWjGgTrdK{$;Ktni*=;Uw^`o?NWtj)Y<o39^0Adk8gCX=1g61I3C~K-MA>w;Bx50;c%*^6XIr?b0!jD2D{V1@S4yc&xK~t`K%WNrvIdkhHkfSYePqRks@=TSk`o#B#5XfVXT_EC{^YA#vm|s7RI)7l*XwOpxU1cx<YqO~plYOfR3t1^-tlfqaND&epniVM2wF1l^8;6us?F=rrI4z%qIbhT4gdC=op>1ziu=PmGcvds(k8hN=H)@QN550c>EAT^=c{q;|7(?0Ydy{tpzM<poah&($-gi6dsSR?!^IolM!Nc>k#{bwOu*)=39k7TMHRh9RG#PN4z2Nl>gKFL0?KB$Rs^UB$Gcv8F|0C%^ow6JT_!iSEDV1vKeQY+8tk2o|5alpwTQeMZWF79L_Lkq0gGL)u+Hg>p#`C({p2vOHQ15YpcXT|of1{`fC1?=Lef;iDuDqWQ0!sNLQfWI=&)_{-rDKK`?i*3kDbGVhkr`zX^Hqtyu;Y>bz8`p~iuZ^La&eMbs8MEN7W>_N=QLQ2M`#*NS<*=r8&wp<&n*vy`nBH+4+w~TORgy=#w;WYI?pv}LMiu?)+fr0OtuOGr5&4(<d%p>aa5l2bp0e`t*o4uCE*E5L~Hzw)^hCJ#Fz+(N)q@o!mo7x?C+{k&byCttgr%&hxkW>POT}eSf!`lmMDxIZd5EVB4p!Js~YQRctkQ_AJW$9wlJ{;G-o+1~?NRX#yP=s_hGU-)XlHkSACC12f&w-aN7zbu1f&p<G1c=w`kKSS|?5nhaKGyI$)CU=u2**bVbf2HLmgVbc!NprrS@-=2^>AFr_HZ-_(CDo@*Fl*m4vETTfeL?!i4v_{aQD&IJtY+~*qd>^bwaprshfl<bUbumjPhOtN|Ze4xKKBLHHov~k$V4jvt<~-KyUT)XuF0;xfT83m{u5Qr3AYkf4?C_6KjCrMkZu;;qxHu3Uw6CT2<b%zZ1?dKN836MDQ_xX|`IM`@vTjg$Q-kcSeqwHD}txW1h$!eGgfVgQrdx2c?RRfXra>-N8qxO@x4wTg|D70r?+?n}iz$TVW3`6BOrPkraL(kjjgOFba(e`CV~AKd0;nodXwy<ru?Oz?e9TVE`}M@3EEciFr5#62pUdTmwd(jHBTa?u<j2Vy!!cFD^`ZO1ZgUp*K!47}ts(yx8jzQ}_3~80zxodcT7K0ad~KQ)L?ZM$>?Zz_HiDzKgu8B%WfQtB;szucgG&Qk-nq0;tcgxKd(HF4T6hc0l#cH{!jd0602a7+%Kx_;24iAbQO`fgG<OV4V&5+xQoZ9f%idrOjHONIM5L*I=jv_hFOK@{KM>WFT(L=14eP*S8@t7m>pr{O^{7y6ObTzTHWG^Q$l)bsB5YpLx)^fH_Y3j)UJ?0_00&IrGkg@Qc?~7w`fnpui<#f~GKRGCQ6DLdg<w3jf|AFZ~bZFGxxITSKM1!6x(&^kSwyiFKxh?bmtBmG-gacBfL(i@Rr9&Qo3m0&_LdVklQ1(=&h?A=75`jOhS4ao-hU^oWF~#43ZcE>JgQw#7VJQd^${ZyP#R&*|8T{&qfoPeun01l<YT&jVC6KC+XFhJo2q-C!Ofjxj(bI)&tHKh7@!MTl~lv&xjX<50z!!p_--YKD~8!7Gt!$0dwzGYl(R51FtruI0AlP(92QN!GgeoeuB#_s|io9}WOM2E(n;NqHzY7K_vI+z<lSx4a>E1<M~wR8E@lg5**D+=e*h(|PFLfpwwlWe8TJ-L=HMxzw#vE-?j`EkM3x@z*%Fm;QG-+&C=Z#TOMjR~#8P5;)+F`6gz0=L1J+TqXN3)N5^q!$h(~Se_WReG|D;_{lTZ4^!4>%g0u?@*!5A2~_qt7oYZzP@GEEYe1t@+1ng(R_KzI)gJ&ybP+5`XtP+pB;$m62k0<DT3>C!EWv|4nL$$FS90~+8BRe9-Pq-4m6&+d;Mtd0@WRdM)?@wr6$fH4(L`yKKylfkc{RzBk$D!392upZv^HqJ*IdJi^Kc1(I0r`?<;rf$1u*(pwBXh7k5ZDTP?Osp8mYpJ`3nallcfl2bYznwk6l@<8LGBMJs_17=on2IhR!O48%2t0VF^zJbyHq-JEfJ#Cj-V`@?8=MfZi>3P{G>-c?^w#+bu?|%$ZF<2SP@4%!v&;L%rJa7|gXgI#x(jqbNdwCrs;;_3ZHE=fO5Nqg#i)F>RKq(@!hm=1OxLcVdFP&Dn2HOVv%i!kJ#fp00Jj!I_DCIo^~L*?p9CH4m|ZOxKTQBqaD5=HbhI^aVnZQVQEt`ZXTBZ8w!c83$(aV-+hyTIKrXD%M-GgB`F@A=v@?j&gYX993g9t>r9-u9mDr;>pYDF7k^h7P?$bLUc6~Xz%tl+hKgWz#J={k?bCWi!sY~0M(M#m6TPkG5rNsR4GEO3OZn$G?mFiS?=JIlB$W=NRS%*(aFA>yggi%yMs>2{~ER}YonE-m7<f;HyJoULREE>Z-_f+C$xRckfh>J(waO}u|$yaOJWP;0?SbF;*BF^*t|KqLYE-Ar`>g&n!_=L07v8Wi-y|!oAw4jZ1T9%G*$9EIiAxt9!_=wDU^0lLif4@s01k(L&0<EQ19EI^L`*B2{e8O>jpvp9GWdUq=e+%(EZ&?HRE2I%dFX;RbAzUb%@?ohc<`kb*=Dy1Nj(3^1UXFQPNkk!*BQ2Uhf7S{fMVCO@YjA42*8HIgr{&Gfhgg^5hSlB0jpYm3nU@kw{kd3zKduc#~!<`|DZw#)CJV=yJD@bde-=ur-Nv@0H@=XxFvakVk2T9i{`me(g$l0S!Pl{xfQ=OFg=vz~afPBZSq>0#qI6Ha*Eh;Ujl4hx-e1x-Z|Bdl*K=jbS?m3PilvY&dI@#obZ$reVs=d_X}dwmo!s18@6Gax95DKIGv;LWdbKo%QP|gb(Nf2gW>Q>j5=6W`kZTOWU~_=Ot4-C}-WZY98;Kz+}CdCp}2mR;JBGMoTtNyG@<S&zO`#Xk52!4s<SJ<d7RGEZo^FvpD<FNlygP`9ZH53+h)cU^xG5@Tl*JW7IH(R(LPZ>Ns~PJD^qpkUxgwt`ex6iB0t`&JJDyZpuj1SHAW`oDlcdE0+3izf^vfBN?Sf**$Ba9)2~edO>C_?cG#KVi$O6K8D+YZ87;fp-Iby2@F2=5>&>C@<7y-fAjnF^v`PrQUeT(qrT8oQil<1c$2i5D)Tr0sum+%rZS)Cb;{3D|A4Q~Ect<yP`%>Rqo+XVti%d~Y*C5`xQ9VqjMm$QBS?*J3n(iS2~D>&b=7t!sDAV3b5iC-Hf~o<F9`mevcx8WNEW6Ab&)d0I2S&pZL?c?j<BL_Fp7o9zhLWP#wf)mMwGS;t!h~u)^EcWuMY{*VKsxpMPVjceZNn`2Jb&bMoXNP$rY7d5(+96mJ6T|i#|PQJZv6$H90L{_DYq_bV+gVpKWw}GHlG404c8BK`b2wpG0k}2u#1FL+FP8y4%@ohVrdRBDMBzALcWYb`9YgdPEQ1wj8STYZ)p>*NJJHBl@sF3NCXQ-MK5+F^eUUQk!QJs1IN;p;Am{Xc|9o$QYzM@?va3?t{+!8E!$kABC{_x^&`#xI`vwM#~!P$g@T$__|XqR}I-rf>Ih)8flG!u_#TuiZqZcxwUc-8raZpzbW+3hh=yrOvB%WcJl(dM-IG}xlt+<XM>%4<6>Lt4ht%og1%N$O7Xek!7e^R;!U+?H}%?8H=5QPh`YEkn=ov05jBjfp07&9N-kOC!%loHDt`sJ7^*mHQ2JqzYzDA5T@)XxG&t)SuI)2T32u711Bm{~p>!Y<kqbCerWU2@{^Sbwwn&RWmGU5g@Vm_f0k;Gk$^;aM_g5Z438W8QKhHzU<##nDCJ?krMpY)23a8q#ASRguJ5&gy`BP79qlO2(#K&QMtk{!LuAPVK9bxT0_z2}`CJI{?khvIql2WC)ktnFUkMPn8>cAA?Y<NMIO+77x`kggeWQ$yuI2eFv&aoCc1fyAP47~pSKnKcDw*iKa;m`K?09Of&dT|+=FNU)<|NeJZ)>eV}=6~CJL`(}SiDF;#z}!4lM|>dBcj7olSAh-Nqp(lGa-|Ytd<v|+0Lx=j6=Y3wG9RIG*}Wa+spB%wING&vfj<a2eSwnB#&$Q*uXkA&o<pT=L;@i;^iejhN#=Yg=7oB}?f@ZD{rPwCeFQPsLOJvm2n8CVAB0?(s0;Ar^+Z)gzMau|V}D3h5q^HcjcSew`$|0-XbmItXE#B|aWIA1cjDRgBi^D901=y9S$Vb~QtiuZvPqfP<I@2KDWg42B66-ECsje;N`~a?yh#%@L5xD66sidL)mR<ul_kKn>9M5*YtTk!I^@?#gtj%ONs3Cd$j<^dK<6n$uO-JUhDUo0>j}3EDs-nBedQA_7o;q5;)StS>uUi{Z;@{TB`I3033p7a+alvi&^m<Gyw0MRLxNVS0u#PsreZfP-{Ii4G9Fwaa_k+1Wk%$-kFb}x2{`eW;_=0cb8U?5a@OU`vo!`II+2#&FnPG!EzF4~J88LSB?%Dsf82ELwT|nA0RsVWj4(T3o|d<~b8Q-@Z5|n%Re@vfb|p16SD%pVU2cOTS}o92Cbw=>&1SQy2Kj`Fge33LlX-*h)`0)x^wm$p>vU;j6hyak|7E>T_Z41I4a1#p+U&4{){qhd_iU}s3)~)#qz|X#R<I$!x;v;$!NrHm)l^Jnzf=7KYPF}GR-oBtm?V*$qY9DLCAZv#3<-z0P1=at!+xEpPtS$E&46sYf*@O)x*iUR6`!s8j6em;ysn__D0k?h*7a5ei^J{fHdo+j9Qs=lqW`-M3OY9G6JZ|`tVj=@i@%~F1hN{!j5$)yXoM9tSd#XKRSxkhl|=m>Q;PKjr)s6k&UrfUrKN13KRpQjebyfK*qRpYu?*In%(7ck{+(sH`?>^Vl)23-)CT*WV~hXIzM`dAh_xoV3~k}%cYe+Z=X!Ol&Vpx!^mlbr<S|LcE-}m9+2}nD*20Cb2e;}0+X!`5RJDHB`q2YAS&7D_CZ0%a0Jh{S&sk3F$JyBey489eeKZP92Sipz4b`FC4Q4?=R<jrrWK&?~->G@-+yjndk_;+@IW^@ePQ@OG@luZzu3_a^+f|aLYcbQs2K`CjtW$#nIr2Q~Ba#NVX7~gYkw8ln?#0@`S==^*K?14JPP+XE_NDyo3{R$!`lbqHm^+<Zg@(97C2%G2%>DW!BdNz<2f-{!jWSf5f<=NLPvOf|&Z){4c?BM+9doQXg_A1tQI?7@Iwk|bOVJ+z*mlV`mXOgn_Bx(mXzc%^U&S2fCl;RnM>6;?(y{s=o2b)L6_^(*ug9d7(aqT?BsiM5!I|Tg-MeFP+;H#kSdd+$Nus9pO6bkLb?3Mwsq7^fL<nv!fTMBA0vuI`F(t(v=HvaBr5FNmn5rXTrz-=L0o`8;8gqExHji&7Z}hcwTB+rOfe8H`hLJ%j+$74-6iLhHQsONrSL5IY2+<zr-gy^PEe^8f=N@a@xT9ctitIG#^T<a?Lk61m!|8m+DY98Dl8~|$d6MYQuEoNS?f`^=LxRoqTSp!!gT@eEE<=U$P$;Vx@ryo4#1_Bh3Wh_NUdzey1$6I^Ip7lc*)wg|%k2gXDZw8s6Hc$pdbc{0VwM`PRXIDTZS3ZNsLKK}p$E3?4wh8-w+wX-XD?#ttS;2Bn8&?Q#5sBpi@sdthvLvStawlxIf!KOb1oAL_Hu1)^ejV5O*CmA70cAOU=1=ZVg#AolIr%8pVCPt3bC&JP+Ci649w8EL>u*p>k7oq8zsu%^>EheI$4;zPJ(e`SzKEl<T_JTg>r6BE!${qTL-I;7Zyjv1k(#0IDA#}l~4SKx>&^so4Os&8bP_}Y&YOCgo`T~z?4BE@FP5(g7;mW*a{X0tbBPTNLLbE<y$l6bfBXXyi51bLt`_-d-b|KSvPJI75F}EpvxkrosHy|PP3ig{4Z1McM3=PV<5K#DX~rS4kMd@u{3$O!H`4tgO!3^V-g$yHFZ!uhIScQ*mnlpe!YjkvJe1yklW)WO|cwY2n%dGq$io4H{$}799snwkAdQYe{%m2b}7(Z<znXwZPDx^q9FK8I|?W4$RA{_*Sb5<SH@Fq2qOG~9m6|O%J%(@Z!sGa<1k=jy|@K%-ISG5Wi<KsJe1D9;j^&@Y!^=UlGkMKiyexEw2(Tnx5AED<$mwYa;>dG)gNHa!vT<b^H2r<dZTgP@NqUA^u5O`#Q>mjbJSOOJbfH1jhDG+aU*M*Q{-Yc<JqwrGN2upxDh_HFf@?v%QD(UB#jHopM5o)N%wLz7)zzGxy3$;D$Czd9*bK*@gq}pSrINk-}7<(mfd=f(zS6>?0es&#uS$b?Cy`CJPjI?&tLSsjV>|$b#n$326_lFnx&dbXGSM>kgJRTT7uX>u6s(<dj19#BdCI<oUw!zC{b`C3gD*mByBYvDzTWic4Y4R*<RAKBGSDH+~qnHb0ctm)hn!*1!%)Zk0vR~C+QO3NDS$L&Ggd3J&Jw8Z@ogqb<ZS0U)om%q#fh}Vi7sr`LltCf%NkO%`F$pmiad{+bCJLUV@Oy0`+7mli#y7&i#Y4KRbGy0Zq)uWh%rPFDLwkHK{5dDHbHi;s$Eoi}T3;9LI5b&~6E_>q4RI@4)vYye`-rYN|*NMI`j_C-fv$d}v0b@bvC%YcFH4;Cl0ugzes!d;zWifAlGPAl|lJ{8+HEg_2`<p4(3|Xdnq-F%q%}0RDMN0R2}Wz6`*-2x|?X;{ddCz;6Xi_B?%Wzz<Y8?g=KF5#MNuM)IF+@j1;*{eyPnh6*M99bjQynKWQw!8b)jD`mbu7pRn>6JPP4Z4~duOw-{Wpn$gjea(z6%KF0-738!Wcwy&q8qxMBuw;ej!A!|bV?;^`-~$z9N?M71>dq(dVw*hgaEXh}i=R~(=+VTX<V3p<gnQlTp;zfq(bZHA0_$Dyp|L3E^HAnA0vncRIl&u9?JfezRY8hwyg@`!qARx&WoLVretU>uYb@s=<mw$dyz#wfQ7YzcmXE$4#i6_-PQ&uCHti28-tbp_kY4S`iJ(4JrhktdHMxd2%;(=Bfl5nsh_jjyhpAuD4p`Q!^AF(Mfwd>zhhV?#T>S0Yx`5$tFF?#S%dfA>z&K{W@bO<|;Z>M_ok)v1=w`&C!Jdkf+u1+q-s|_v)u5BAXT?qfrp%Pej3l^iP+9aV-NGt>%Pi(X=&2||W6ej&H|T+hzA<bpKoi*0#*ORnBAyyBH6R3q5qVNfC=Lfu{P#{Gzq$4a#@V;kCY+z%t_eUWKw)&|XdJKpY>JEH`M%REJMLu8vM7q+y+WfW7<t>Lux2-eL!<9&>y}yhj{KlTBcN6gent$$A<k55&+9Pc`AYByv1mhhk{~{7W(ge7e4lYxeOAt;(^ShiNV0hg_iXqn8`H8_+UGyp!c^c=L_hF3RO{wAuEojK2=1K3!+e<07m6KqM>*csNkVdDLnk|DoH0{!#1*uid7-pMyefl%w+WU#2k{z^>Y^0zRaqe6607@5M^3njvzk)QrPY??a*t;e=%bB@^n7{%OTfY(EXtE;E&g>Ul7w-va5KB+Xk(+m7y(M#EGK}MHYC0mSsEZB8F~V0<C1{}&F-$W0N)JBvleDQ<2rZ$${C#h*gKz2OA_JpIH!w1LO(&?7?6iliy3p}^N8&K1~U&C!HNT5Xk(x0LC&SVU-N@B46HUrLms6Q3!q`z<oP4^Ly|)h$YUS~(FoQnY%72%IY)H4GC|wmi0^P^#Vo}1xUD7$v4*Fe#pLr+kvYLDGI$QmrN{3MUY{L9*(f%KoMTXbUz`lxRQCe@n67(a1z~0^nG(h2K)*0-C$Yj3P76k9Hc?!)j-L(oQogSEYP6^Y{#Qe-RiS8H9i<(=(G3#wPmv?hYVuPbA{#iUMuK+U%o<?<sbFXX43DOq6ew`<abIO#*4~aPOO>(@Zmf)p6KxH*FAL=lRQSo$Kd*n3>$sI%CYlEVLRIHEy45Y!Wf^492p-e<sU=b%TrWbg<$z@|!NKqc0U8UFnXw25!{%K08@W^F-!Zl<WbLCtjBuD8-u67T9}2mgkzfNHK<*bVqVadw#pKw*kbcCl+<dQn^D3Sj_vb3J3|L4I<vT7|x#~k1NnzXzBhApqPJyU#6o#?>=hnW_$>+J6hX{G@o4v9%&;SQR3@V_v?|DMYX-ap=LA#(<#}vJ|NU~kqXr9e_+3kdm4p!N!$)2kMbzH)Bv_5lsmZVgZil4GaSkV0GA=K?SBcx+<%9P|2*)8DdZBhiGAo_o(*=gLu3q>3Uq2L=;+%d?u-u)KAsYhGVa4wPn5c?&$@AlmFlW6mpgjAS_B@YZ<z=RP}T>rwrit%vo5*qeIaLjGW+KU8k3r`*7;n1|-<+Tcs2zh1}ygvN1hWOgWze88HyoVeFw-K7ABi|#gD9v8Lh?CL>89kO-wIGCO;$EmOvnh^fxH|yrYjp78kH3cgwrE@}JTik0W)u$aMWuMAxa}y)>Sko-^E8<uS>;4?EgHGSZStRtPPWKn$J(zj7QEx;AD>qeOb$7W$<ptnmq@aI^^?nAu)VNKs_%nV_;<?C0!p1d0C>_MigD|!xRtBfgO)UifG}OkGQ)YYN?(i*+FnIYQG$<Xjn-Hk7^Cqq1zO|uzF#@nS6eOLK3>VTQlo&9xlPltNuz=1|2ye|92pmoJhB+>*o8_~0x>1}JxtUf1Cy><<Eq{rY@UZ^h`9y_j&@5WU$lkQ3wiU)?YKE;Z{xT67rlW^D%8cuPZ=1plj)&!We)<N&h_cs^6~8$zmQ8nq6g9ih`Y;Z&q6*D?aH0#ng6a3FvP9mo+g%{D2&cgfS(bzq#%KssQm`{=A@LRl5VW(E8XLvC1Ri%nbtM>=39=(#>D_iaGR8}r}zFseK~j{v?{?qO5}b1cNr@JF64!*3d7ntk!u9z96kc=ux8Ms_;Ss7(`d_134wTkU~kA0zoL@KrtSS3fl!;$QcBUDu@ssukJ$UQQ$mIBbg#^yoDoPcnzh!8IWqmg#U>}ZO4}wvpRg?TCBXD)i5cWBMb4i{ukO+$di&m|>EWDinK%xt^1u-tz8y-yMuBAJLx<MoINh_Eheom7D2QBlD`cz?#$l_+d30WYayA&#j#9oB)WXp6KKm!(7ukf-S{65MtiQs{@e5~mwQZ8b(tqx?Jt9yz-zQJznY!#D$Kpg}t~N6Q`oHQR5&DLGs(_5V0UWNt-rHGlOtQe5kK}cbn_MJ#-tq^Fe?ofiG(u_S$zHtl$s+pgcm7b@v{LYs6kBsmN}lU|-cq-OnfA%&BzTnbV41k){7rh$)Tobp#kr3+p3aETl*BL5Wn6^|qq-V5y|N4>ja+me1=psGvOo#$)NvpbV<v-1E01Hjh%f{!FTAI5^&HuTax&Jw6<;Eny%UA_>2d{>qvuyn7YX9xfRyNol{XQpN3yqNKZsdyG$jiJ)*HFvkmfc}ZbeWxEJgL*!o7&4h}J!-^5xkO7VY&(@!=MILfxTuNCRg5fr*|6T6Kgqxs?h+WJE-kzlg-zs)_N&G%I{;M68%n8`AmwcpX3n{tXx{5VYRmPzLKNXL|0-+9hw|%2}Yd=0*fEeCmh(4oa)dJRhQiRW(*d&Y3wm)k7+MzuyW*Is((1>-jQjs$q408&C7rJww8u9TDe5?MLp2LBUi<O4vf?<6Pcm&Lw$9Zar@|SBhb3YO6-f7$tUtlP*)oIdO+ZWVZd`YZNNOBuVE4EZft-N+N{>{}-r^O^wj{d#iK=7P>mOR~R%xKw}X8otH{pSEHoTACl69^qSduwo+)#qu$lwwKfPeLEx_8C1j8kX8|DzYs6Gpf*alSHT2|$Vn{rZfDPsIR(c?V1)Ch?xU9uwQ9@8IB!1}2-h_x!372CLgN&}k9&o)i!=NXQy^G@LV*}Yvkak9UaQAe-guu3jm&qhjMLYCvt_+U<H0Jkj%NheSd;WNA>}-H-jcdBw3t8&k<|YDA3^fmYF+pI_vACciMhLX&us&*?;OG=~5us#wVb2FY|B(SUYN<w|QVqe!Jjp^>LECRAlJo@n+nhXF`%U(7RIL22P@0+|t5Ti^;Abg;XAwqmh}tyU@_0H&lyzo3OEtQ(S8a`!X^-~7jH<Ri09)%*06r_=d@Po0w396G9^Rk660T7&tx*+;L*x@H4wyT+EfC+06QI>AyUW!Njppa(`R9dM;WOa{UJbImEX>WU^QKiW{c;mNG#>n;iLi6g`>jMBJ-XisSVx8X=p9$CsGkPYgkh%s>%bbddpk7(waXoXlWIrDZvC(jIt;SnKStWCw`hT39aWzzp9F&wZ>%N(P7xRX?=ZO@ZVu_75qAbSRJf_r(IHb-MsH18U=MnQUAVe)bTepetbz`#Kcl84Cg!FqyZe>w)6DT6{wLk~p+tgNu3L#&JCXN>s7tceM&jj0{j(;kh|BTmWzx~|(B*L8O57=_z`bO`e@cjyHRdkZ##>#KI6tbzBz1kVdEIf~#!+t7Rz|xfcJ6cD2}GH?*TVg-wK39Nhwzcy0uYzcO&;9yg`1rz!7Srt^0H3I8c>_!%DHYg>W-ipG+@~z++4JX80ewhiO+YfGC>pda1BN!?Ktno*O)Ut^XtTwV~i}+#5Q)+f9Ef+U+r}!qTzf!>@)7av^O=W@yzf9L*0j_t?`zZ4ZKD!8Z&Mv{A+i8Lud@G%E<R}O<4k23&d<=H37qP(Q-dYI+1b-b?W_J`jG_jmfRP!xUm%#UhsAMcZi6#F$3hO@5g;lUi^2};99@!+zD{OEI4vVfu5=@hAQZlIF0;RZ5uhb5{C%DkLqpFx|oaB;zrE^wF%H&rE3x*-U11}?nhpwY$7GwCyXbE!;X#$br*Sg=H`zgj;fib_EKb|H$p2g+D)2$Z=$b_C@A5ZZa1mXFGliJp4xLI-s5PcEJ9>Hg&3Ku%*yn*hCxo@;Jx}r1YGUHRumejTuX=VY}V9y?YFBQZ|Y#|V_46RdQv9=^JA?R;p<}+^QkrSG0zZ~3+7v2l+0Hc0_Hq!n~>>4{LucdwBV9a&BtHjKUP`$AjtF#wh3B{mgF=Us9xmjed3MRm|L}z-9A~RH#(jQs_Er#fnJ>IFCIyIH}?S7-5f>R_OIvYT{ne72KPptrIzP<mifoq9&#<6D7)F57L#bl7)i+nO;9-Eq-D8G;^vmA4wOU8+fkxAW>HutenVO{02`lM;)55X-)Q$2&hMZ+utu(1T?YGeVq(WKho8XhdV{+ecuo4f14K!3PeZ;;sB<pb?qXXiZ~zh+H>1R@K0V3$v{qIVIVp!D6lhs1C(eQ9%Mk-3AO33ZFH+g=OoQ`qa;)Hjjq)3wD>am2xOS35ga@Gh-LR{06x{HNWcWY18&?jW1A&2EIg0|ZVA4?aoe5#1bc~6fw0XSLa`eY{xxlOGVVh=Shp*oW7b^TEr19G_wj_F|HR#Rs;^GonH~BDXU}xRA5~n-BVoKe^#qKidWK*g0Ao1~<Q`U?+MU_57lOq{pcjFwxPcACRBnHh9){`Mn0I;uAR%SLrh&9Z^f=~inLHo)oI(hsOi?Ov}UK%z{4#*N3V(JFKszH_;qnQp;3Lk<2+nGL?26A11L7tkDkwk5=$2pkD)5E~Pk>uD<))^EHCM{`8FdXu{ZI@FEwd|J{Fg|)7XC;dT+eW<rxLrsmMq3wj<(fqt$pPH5_JD%G;AsP`WlSw#M;!}_HCD;S@=7b9V?CLYEq)k_?a>Ql(hQ<(8e}Q97_R)<IEz6yl;%{0Z=&EJ0B!=rjlgtT&%ew?k2@kx+YCXkY8m0Pf2MLFQfO<$EW16GNencEoecnnBR#_={8+jh28LBjX5Iy~CHXGc+)=Y5Y5A+&bD3I9pLl4P+rVx6jQ;3OeG<@dWh;f_^n&jU8T~*DkHYOMVV7A-ZJXsD5G4z@PkpiWo#FO-xdQxCEq&YeDYxff*>@Mdb&}N6EzlO_-3Gmnx)sFf;7sb)^^8PdRbK48gi+7ZK~^eGYmCL$g${R#b8ucPD6uwGT3Ln*-QNvlwK^*sZQYU1A;jk6Wk9GW{@2C9jwVKC4|4LXi+O3Y_%I}Bq&~A47_@^fwjVwqn16FhA_dm>%VdOUmG|F3up^udgpYP+z1;5LIZ(gtdN~Uhq8~xRiSjTQHpeg6gAiy?UKJU)7BB6_fej6-a|+Ttv2ssSX`9iwKZ|?3K(wa$9M)5o2%X|lNChl+9=V%Fx4WHU=xWj{OIKbeXtHu>J)jKMZ0QJBYn+cGZ_gxDu}-9-!fiKpu?9{KVvH_Uro^RSq|q-_#EXghkqYM{^tDe;bu4b9E)alt5>Oq&^UHx6hi_x+NyjEO)R;_kqi9{RjqQoe1LbxMv(Kwo%W~7bk44R<4U7WlZb56}X-}tR4GHeYiFXo`!^Pk6!>})z1&A;Ec{*!}FH*^Ws!_yL3-}c)Y_Go9VbpyHVJ)j0h_))XwCsDwdfGBQG-{UC<{_h4Rt3q(WkW!wzN~!HlBeBS(uJWz!V+IZGe<zfBGi;h<{9~l*EpHTCU6L|MVxCsMa|W(<yO>)=6NAb=}1dAR;N(<pw)uO=@MrrgJyE%86{R{-rmNdH^zcvMuUty*7+k`1tw*zj)#{!ztj#8E?m5ZU)qgS=Sh3EAeqs%$I)*!8QI{;(MasSH;^LBiMx=aaY$2@_|BV1oG_sPXUUbr=2ZB3Pt7bZi8Kf7O`xE<KgVi>%sz#k4&jORv^!{iy0&hY09l@=IY{~G&-c6z;i>+|uA2`=S1g>p-^B0U41{osPnB)XfroG&uUKhE6C$(ls2A!(=x3y??FSXvtE-Kw7mGu)Fuw|fDSKH1&P0=y@UmPeI_|ppAzW0UK<DI04Vt&_Ua8OOykAQ1uZ^Q`(hF)E#xFd78w@@H5BY(h`54PZo_w9~s~utB%7XFtp{=DK<KX1d2^vdJ&_$$*%S-Y#qk^++fNv4kxtcW6RRplf5n)<W;x@tc3giOQ1ly$$2F4!-iIX&2e9AC*6gX9iiz`%NcR}_5v~~Ms7)lztGEXxk#fC(Ew)3u8&q>c$s>;Bgs9QI1G06|R&ObV5MB&3Autn^=8V+qI{&F)H!OdFlcitPOhVn;d&xt<wx0%TW2e6#P`bd#piAX4{MXU}h>?2m`S}ayRl{sRQTC7li50O>$GnK4N$MK(=g6F?K4e_oMQ*E|+jVI=0X_xXNL1|tm6(u3fUVGKX?%*rf=P|6@2k?C@7NB#nLJ1Asrek47m!^&tp6h3nrZ|I@?eUof`0D5wgn;w{s5OeFL7ni~6vo@v1*cAf=g)HKfq89tAp#1R<}}w*5G#{c0YAQ)>pYNmjobZyF%VBJHy5mMs^xeKXIWAlM_fTDn>#xp%w_|4OP}y`lhln)Hfb_Y&W=W%NgN=t8A{$_%NEE0QWdvZ-iL?WSj&yIhP_*b$LH?HStyM6EOr-TamB&`hIONBUaX0WNJQ%AieM3}x#r{WSO83Pz2@;4WzuHq<kZ1zI_OhSiIg8x2+Vf13(aojftO!&_-6OB53|TWGpA}NmWL3FTX~QycUzdN+e<Ej%YMAo?gK;S@ghu~mBzpd*t=00%`O)B8@~l|*Le62bVc$43me?cI8Gp#ep!3wKd8}vKn9M-KIq?DK<(x!9smTq5m@;0!GRi>I<!jy5)Tx8<BB-Et?36<97j7i`W2A?Dc+7HU&g>U-=(6Z3+{<M8;&!_vpj|?7lKQOOsUVmEixNjmee6VRh?Mcl*lM`>n{XmPLnhdT*6mi2?Vh?fXa%w#~CJxqd17x89jpzvJ7!>6|)A9Nq08hRBT85^Uw>R&+$B=VvXi*6%TU*2S`ztw=_Eumh5f7$~|Do*oV$XkWnTu5RdI?rR)~jfupCGmqX4$koIXwztjsz^9>fqa_303-=H<eXVRsdwy?C7+)M|=I4}@2M0ov@8UPk8oeA`$igf9`VR2tz$0ICbSel$!T?&o@tH!Yi)IGiuA>&oOFs#^YyAoNMn3fCHCRb_A*4MP#TpUDwew{D$^w~BY-kqEUb}DBVi~#zi3LM^n%idO}E(7hBb_799-SPTg%J0r)<i^SngSmFq#;NHysPt0}RbK~aZ6N}wUHmujO0G4AgQrOhX&}KCs2mUxGmzOuiDyEI4$-ZEv=(NJ|4EGC7LlBf4NMPHtiXgJONHuyeiu=XQn?bUqj&<`bMSmQ6B!tR`2#wG%I}Ss1_EzuI5qEm83kNms{1n_t|>ePSCH(qB%BYRkS!QenTOzGHl-0p#*wBh`oxG6FxI26rJNTKsN+o1#T{`v2zY*mcqqTLk=7^9d=f^-98SGKgfx6S<e6ZQ;`>it0|vu{C?~|XTi9(DI)jghA}6fjL7JqCfE`?_wOTvfH?4c)L9Y$>+<Cf^0Dk7xn<#i3p8PQcUHlErR5dRrh2NAmWk^nGM0?-`gONVUc!7n$pr>bqRC$Eg^x?KA#;An-`pr}R=xPI5W3P|jaf3z%R%yTYQW6kMl&J$0DS!9ZSK}I7CVj{P+3k!A2w|jSZ<3_!EfTQ3M9Sii1TB*3=5hTMf|1=7^bbhK!4%B=zi?;6?Z2T7_&hF$4TnhR-U1uT$%dXj7A4k8WtllV>@hMb@PT3t6z`JZY3#6Pzv^0SBZO<s=ZErVEo^@D{jTX%4BqVP^I5sL-(p@l=RUz-Y@N-t>|DUjMtA+DTDI>D#9?uouBhwlKzNyuZ=k%|TdV^NEC7r$tDOxf8`00xKA~4_d|-Av3SoEFPnZ(z%NAYD(RY)tFI;8ubTs5FCLk>J`<UaD5x17Zpy@Lwk|YAGH`J#&zk8qw(WvhMa57m%(r}oP4-(;d3b|@3os<D-mS^O|Q)tzwqrzDGtNWV}d98!>;Nb%D9~qcKvWv*(Gza#Q_K5yx^({k2D-PcLN9Llub*11sK%a2QjZMx4&<^q<nicAuV|XR@xoLYPt(~T6i|y)d$#Rz;OD-Jcs}A<yrBKg-0K{2c>>)Q*qM{R+UU2`DMk4Sd2+qsE#mgD2IqHz3X>4<p%zLS=Ll&SObr~EIAGcGFrC0w#mPvx{7z4%_)SpK}!90Rr21}uyVERzF%4jv15#H^jnig?H15%dc0<o_`Dpw5&Iy;Yp(co)Gum$0CHd&omnMo%1Z?wPaLgpk=z#g0TsbKuju0lBo!ZM~<U{@G~gV{%>sE{z`?$u202A>ardgB%yefRWiEI*k0^#Fmo7<^r+3ZEBu4kAezVUTZ_Id9XVh?){`9;2RC(lm+v6sSO{-6ZGoh&Rz2JFl#ybE^zGWTF`K9>FXyR4E@Z$cBLhi;y(n#}`_t2{5FyR$<VepWo-LNFy}gAO7}4<9Q7p{a2*zRg@1L*EzZdhTn>F12+e8m-42#q{+!y(HaE#RVn{sA<d<0W>~Wu6;edoV3S1^a>9EOa?>8&v&3M>s(j>j+KzU$`;uN^?FL1YGdmY_Fmomvy_dI^#F6Yqq}cN5<^agCdgS>)z=<St_qU^8M?iI5Tgx#L;<hB9M}JAJnhrsH)v!kLRR*(aLjb`>0H**H2hM5DAtXUCIvLXE;RvqFlL&#SDTi@8t#WQt<zQT9sKX^|L=6H=cTn}DD~MPFod5Hl4x`znH+LUVE#&{u^KKCn6<QL0GgxX6Fl7`-3X(LGtE5%EJR66!k$%M;hdnMOA%*He*W;+^JIG#@Oow9ND*@1H@-%O|Kxhlwf)JAcx2u%<e@`j|?psxlW_rPp{#9Y3mATd5<CUrrCmjns$uQ^HTNJvr4gy^AHb_7F&%BmwA)UR;5NziVcjpS-Q^|n&m>%ZsAFG`xOn}$4L4te|0yfha_q5j)c5OpUx#AIYo2>5?3!A4X_&+S+uZxP-C7PTSH5kIcSVl9ky7PL7H?SfW9grf_Lr4W>M;|AO)5$_bKK<$Q6Yk77pe%xJjxPE*zZ*<21yrPY_@xz1(^iJ)VinpK@0KIK^|FLo6e`;6Kz53hDJ023h7qBU{i1mXS|zCi9B>Uuk@sDK8dQ3umx+$LMCRZ18OB1~LGB2jHdy~Oya*Ty4fLn-xl$xvl7At)+)uuRiJQ?en~>@A0Gr`mHBQW^Kt17Q<Z}ZeJ`HGbD)D?}<Se~py-g_JoN@w$S05jCEL(y0-e4#7VgTk~s18i9kx4}L%LlzMQ;dR(WuJQOUyP7ifA!p82zrC9oK1C~yj5UqYb51U&~Sa&$k;N4de!3)iQL)_#eR3KDMG8TIL1w(dd9!0+F41f&{4vY@hg&1H1ofYAPRtMQ1oDtLr6o`0~`Sp97l>kZSC}8k&hLau_P%&&)ic)<a{gYDT5HGqEIb0<V++s*nzOubYmDxRTt)!__{<y$rN><5aA4?Bk}(eNPyt7XnY0HkN#)EANJ!|7D+pM?B{Fgb}Et_zVsZh&~}DGaAI1wQ*l<Lib9vV-<vBM#`jbT_U$%~q=>^!*tx`VCcIjckz7jYsn$kXEAUT6f%2omFNtA)r-Kc{ptvV}i>x97y_RrzVvfmz5|E$Qgi*q4d#~bKJ(OFaj07#--kusp!-j8QKe0IR#I^OeB-|oIzzv`WZq2#X#93eG=1rr*ww@=jlI;+v?1|ZE@H<8as#5T_K6Apo4y47d?OS4@_KQ)M^dfCVV)AsDt3U1)-T8~5?}&2|wCm)1gp}e{&nx^%N}$#}l%_`-K+R_c6WiML!>dcd0?hi_ax-6;SME--UP3OK-WKDXsI2eZpiq1*0lK}UAwM8#iaG#hAYfb!BS&_P91t=BG{3n30}X3m#9I-`gE__mwY0r&WUZQ8!aTlPWs)hSl#+Z?kn^l{1;Dh}1m^+#0rUailwIp(%<lZXxm3^OvA8;%w_(4W4%xNlqHCV3k4a(yG%58!1r(~YrvGfLi_3cL?^xZsJG<_(ItYf$kLSXYxH=z-ckvj@XV|r|n|otx!>6!)zdk2G!9?*c&3mf*mWJz^uQq3HRe2pLh$@s?QwbzA6A+RynQxh{&EMF*bNBi$=R0S@-6l@w<FUw~co)s*Fe&!-y6@PTmH)llHmY~R=v;jHUUmQPb(#I@*;rLHBJ#*6ro*`|O#{TJ<=h+ZcK0JcLwwbJR%Vb=353MmP0#vlUIzk%&c`nf^X=Xd-Ql<9t4L{PV#0VdAJ0?HBxBs0YO;K$-M(2}wKb``Gck3uhQjJhRJ>G+HZIeq?y0!xUcVDvK^veE`@?n(Jj>&K&HG!o=K0*bDKF*wD_U;OU0R!WaZ&EKnw8Pt{ath2j_dj_rvIHjor`yADl9q|wJg^#v7K|jjNQGl)#*|Yg+NA4^Wsf-rj5pP$>?Az9?f-8NNB9fy6AW)loS1nGv`)YJ8$YY>u2PKZlMr`=HB{*00k5l1Z!hSuw@*o;*c=WNy7=IZ|1(Uc53dXvu*zA?R8trd{uV--JWXS+SjRS`|p<Ms>q=U6G}>%ZsZrt)H;^SV)D#{I|bV#5s2ttv;4tE)7fZVyVsku|DbQ`GYCjoQNK-_&TEGaowpWY3r`gm6%G~-C_3&PTv|h>&igkmi>v(;Ki~{Z$MWg7IES6=e?dw=tQndgXZR<Ij>N;j@MlbX5(^GY^`+JL)3YWn&C7f?%!#eSx?I+#bA4XLuX|2?F9C7*SX`_JmWJ~rI<L*ytpgb;3Hfu)!jw)Km=9*tnRw8#D7U7XrFS|sC2{e;`MwTf7Kf*DqOdp?8wboX*V1{qSUxD$iXpqK7&^@=s{=e7Dn_Zc0vTDZvND+{&dFA6tI_5Cg|*WyWA+2gM7n1FC%fJs0d;FCJd;Jy(iB$EG0|1ux$a(vtxq;8fP_d$Mixrg$%F>&FD`sg(?&qZJ0vJ`P!8o_4he~yjKzUNMRQ~4w)G#oHBXf}I7SlIF*|+gTrQ~>%w}KTe0T2Te)j(;L29R$@i^91VWE4$SezwY!**@X>Yw=@P0_$&boF;G*`55Ny6?8;f+}d<#J7JA!_G|+*&AZ(=sDoiW&K->vzn?jcKqBJTanu~#_n$>ppR)IF<~|jBja&gg;ia8qC0A`qlREEpt;_~s(AfeCRKe^cX`wOYqno^K{Nq$aSBc5UDh{W|9y3SZwjFi=N}47!m^|#*OI!dp8u=q%H19Y{RP*^1xDczjaX0~jt9}m2m}fNQF79FOes5l^k@I(sqXLI^%&VPT~|h4bj)wUWMF!BlB<Z%%rIH`w<)hW_QZILXIUr|kxHYUN_9p@xl-v`exIPb9?;;{QMjs2bK~<hef#ncUNb_X6~@w_q0K=pqTyJid5cg=EcN}i?yeObb9+YZ>B7PV!4P7LJEwd0_THRo@2P?15o-R{=d$y6rjj+8H$!2O`Tpl$*5-_vufFq?$yiJ;etCS&Tz?rmGxtT^Y18p+aTny~|9@_#%D%WdaX9bebyFv=&sZ7j^14o5O4;++dRXbYpN_YwllCs-P|;x1$q<T&h{%VC2qi*^;Qwk{ID>P&Q6`@PZ|`?wcg%Ym)!VbhAlh_Ha3y^_n+GB5^Pwa#2ZqcAm7`LlX}HEWY9P~S4aQ{d#a&eQ{mq<Qel`rfWyKiwXO$JJ*Z~@<u^b!|AVT=v4dCEt=lR;4b<u1(6|S?9aQvmgWtujtihI$2m$mt4-<(no7D_fgkm5~jEG!(&^~|R}U7k~R?R5PJX>GDN6>ox<wRaK_3ZV<Ht=wD=PxI+WSQPEr7;<}FCJ|kn#d?dCi;srl(V08vC{z_)6t^w!o2O}Y+4!C5Oma8&*3_9)2(dhU)lCx>mjy=`)diaB5Z@758y8pIxmlZ2&sYA2uK62#W7^82Vz5Bu0lzKicwpTsBHFeh64AI!gwj!A9U=^s#4;iR1s0ttO)0s|A>(0SUgxq@;0V2T(?_qW&#T~Ayw|gE;L-Ghkm)dMt|}1b(oB5#Q8k#y$$#L$Fsr7Vp@fowm7oJgTZ?JplhNRMri$zGnt?IlnLZv1W3|EI<C&B{7!AiU(}l@oPMSy2vFJ{#ZF4E=;qg#q;Ha8e>rN0zMuufo2v!<fnOs=jZ`qp7Ez_}Mvs-NH5|KIEHQ%{ym)qVNH1l1q>uRNUb5+~F+Xin9vpZGQ)4SOOkzJ)asThTkB1$FJQGtjkl}I)yBmz(>lc=f|j3`ls2vLOv6<Ae`*eF62LaAg{d>^W+#7Gk=6{|*+NvWzx6ax)3DT%5zVH7PrOsGhd$^*o9KrlpCAQV&~foLj100U69S|C#0s614f5sZ?Rs)KQ`>14G8Lq#D<DgcPKsys#=6vjF}N+1v=kO&e81PKEpsgzJc7^o0LNr?(oNFijMp)6fsqzjB0P>LXd80A}qLV5@R5P`ZpstgnplMW^TsUmfRAW9J=2vVs;ZHy?CA`m?VAXV6C<5eRW;h_w`AyWYvT-O8WV*x~gJ%m_X8zmP;AEQi{AP)!{c))=PDkKL~7o}pbxvtH0Whm#0!HD!Ra-j+dc_9_3p`t?L+C=D-I2Zwm=m?-B08a!7B>_-0Hdh3VD-+=XqkxLTL6cQP!vvNCun&z0l#fxv$w!R?s6>(O*DZ7c00aQjq5voy4F{tlp;QusmeK>ngo;rJ5l1D_97QscLkuYbLI5xzKtccj5CCa|F%LE(Ft&-e@eXy&BW;>2(Vz&6fjtt{ijN<Uy?KYz*UZxQ?tr1yi%AM7ii#_t1Q+dn9@w-1Ac<QhfOoO5FMV7mEJOKp-T@o%X*U(KdEg=o#5BlCAZFo5<pWJ@&HTrA$9;FfbpEB%J`Pf=d&DZ&MB^N4j;u-U2zdn@Zb*6~hHph61YPVSC6LP3ma@vOG`!M0QSG9Tm$@R;Y2`L9SgxEnkXWYnD_|18#~*=0ZId{|gx+yfjXWV{6-A(%JyOC%p<$6*7lMdJT|-&U2B4#4b9HHRuR)sQrd<`cQ^Xcy)5!eT^w6^BaxuW1`>lwuwPwy$)C9tm{b6OyPoQMVOk$t!<B4L|iyXNj_i2&-=;aM5h(m?Qa*r|YEbwr~;$kmCzcibPsr=4C+2Ug<GUwJ&RJOpU6~6Nl-Aur}pd_SPrscPLFQW|(F-Px=YCK>A?J5ihxr|Cx6yj}f8Pf7DJjVL^>~F>O8QR0c%;H@P2GAQ)U!TyaH?xbl-)0&Gbx*-zATnw20H!d+E>Bu0$r>Ov=ri_iP@>>P8He*C15yoB4%7HL;$%ZzEc`4<en}t(d%>scZu$AL#VV~?<Y36(?lVx-LcV|bMBTqJN>cg(MP`b|W=zXrkf~@FaHpEE`)%kXxN1%&*`$0K@Vn!lQW2Y$+X}W9R9Ao2SGBcsR<Q<^@VF~duk6d7YVmwGcSoHPQb-^%L&jbNzuUTL(Ed^&MJi?HO1g3pzTHLfCgTNFuIe32mhQ7~-S769A2fA)Kec`QJdDsg@=c5~r@65MjeC(3jb6^yY^qGG3q;?qBjEa(ERm30#6Bn<{~y)E14pg6^w}TYCb>Cy?-@gsQw3NgOF<3zYJd_giraDSmn8M;WZ)uq&>>$gYcR7sbBmEvt$CF&@}?48P_U2JwU}nzSSckWbg)XUye=P=216J*;K`x&+fs=umTpJ9?S$0|Vy>Q0HZa6qtbCl$01mvki_hsr7Fy&%c}w6r?pxbyacpdWgFBBhcQ~OK*;=g!?kHyO*@a3HN1UkeBQZ7&>Wq|#({1)z<S*|PT!8&H<MpT)Lz8Zi6{V@cp~@H)V^POCo?|q*o*p`mQB))O1-7?I8gJ3fwL$O79qmrUE764+kIB#f&3;-(kq;KXt|iUii`8_7vZ<+kv{|&wSN~1Y%Qm;edIX=N{ZpRqq`LY|>o4jt;6=KQiKQk~nNm<GbMyX;LSPp}U|<q*OUX3V*nwWU<12E*!BTqN!b44jj|JaZM=Ay4EO!A5tdE&TvcxB3`!<&nuXxR#)vc7b3QTUG^7?tqx~!68l-Es#wM_O7V$^|Xq53!OX+zluKH|YA5#Y(jIaP|G+6!mm?tKDVO?N(d3|EM%Rf{l;x}?sY@v$^_E}RaUU(2B><_Bc0>;MY>mjcd;Se^hT>>m^DJyo0auT`Qj5d6(Xk4#tfI>pPk7Bdi^sYk#dXbMtPA5VwR^dYNQvRP?Su-wiKG3h0)woJ2*0T*EU{wPN}H*d>iFc5mkx=3<EdEL7$sQur$OUsiG+F9dPfLKuy-QKW@3ePfIoNXkE0)cV`0>a(>Osn0LZxxqyaC8=sWyqH1dQ**UEx;?eI*dao5lZJnbUtY%PR-fLT87dYeKm3xhFG1$Pjqb(f#q#q{&IbW`=P1vI1J<#8>kF<Vq`3wYZnRJ>6w|3H%U6FruBvhP%$&Cm^P7w494`%;AXp3p{gADr<2nFdLeli0n9WNmvq%PX9nc^<>@q``-N^v<4U?@CjIczURcFj<Hb?SJ+l)y=){|Mo<q{1GwO{>yw<nq>zE_6+}uS_+HG6}r6of6E##(BI^o+XE+(t=S20&wGQR8^h|c1;sO#4-z$}lJ{TYo=LDf7NC_V|r<X*BY4$K{a(F{650M<Uz1_BHiv%oZ?!Ol&(%~8ka4B{j4(s0OKVgz@81AaF<-91j0QqD+niD&Q(z4sb~nJk04VqmjH#5X{V)fs}|Ohyt|CJszzDTbA}`Ry|UnA)(5{#nV<&`_csdV#6#qsuBKq4r)7@?vt=<H$h=VXu`@Q1f7@r_8WkGDgtNTF1a;RDD-Q+_{_^c#@S|GlXia3nWH>@2LbYNM+%3`i20sa)eqGAc>;zmR8@Fd83`RZB@g!3rMXq^Cp$LHkfD>m*B2%<&kbCF-c7`NyY5_3`8?(eSdSRLG>o@Y`oAaLTHxAU<>_6$LblK{Y?dWUDC#J9@fXvrLx$au<|4JW9jyZ3@4@MTE}(B$-w>s^@T}b@idt!D6JaV6Bx=aAL=&?-7TeROfUrAvjnj~M^I1((u$f<Ek3ywb^s1tsV}8A<~F}UG$oe;PQXqH+A-kMzBClD_e~x{Mtn!olr~9}U}{p>`|)n{<f`@Qw9%}KX=sus_Nd{xUM%T&QH&3!EA50PpwTsS_~7i9Nn;m3mRdq3l{T{|bRv*Agwg@pAt(mTY8Mu2*Y&y<Aro>q5ToZ$)ll+@XojFR+*$xY;Y}fFm$pSwB>rD6YHzG4b_~%|vrN!!jR7ii5^fSBG>tHXxLQx)AkorF6L~lQTPo%!!}nPdey>$?VlM&^;N(UOje^0D-GCpR=_@rD*}5FYlUK&F_YD6NOyv_dSkDSj@cP#@Ghr1MZh%q<0AtfupS;;#K-0>VM}8Tl6;4bGQXg^%50xKCjTE`R)n{5H0H}Norjdm>xzHL@WBz{TNeVth;uTc6!sa*D{9?6>AAKu+y}Vve%`7vEs%~Y>EAHRuB{0HwzgR-yNagcchTFy0(n&p2mutK2j}S<iKvOgPi&5p*ur8+9$XxyhCy<qpudy!ta(NleCR`25RRM==;iFE7L$u8RxnU;K+le*)>QLMmg`9>2S>8ge{*d=UwAeR{^caWWG20|#CN5|ffE&!IvZH6N_R8&^$F)<viU@(eJAp~pg8LuUL6Hi-ZtrgT?f$2umDClwI1~Y(p3}%7W(bbh{dUJ;jC9^y;k8q1Hjy>kV%VN$GH`C&&(sRvyV3RKP!RIkL@!l8c5ndl5rQKh!G+Ioc$sB#|1y{JB{F*^y9_M>0up>ydV*R}CBoN{ws$uQnK_%<%d!crQOM{|+7r6@wbFGgSP3l<Mh;?r+!7Pgpm#zCSG$^x5qNQ^zFuW(vCKH9m3+n|lYDXKX$O_drk%6Yw#P1<&YZYTFP#p9q)h+h4cd7ZWF#9t@NRuG8JTqJ@uORvSUMXu$yUs*Mv)x73aSEapAm>VS;<d3%N1N@=Tfm)9%`a9pSvM0^BUZCj|-xX6IlL*r2m2sKjc_M%gIr^$Ktm)Q3Qa9DFL4FL*`bk(5T-(TO;^+uK4zca6VZlfT`y}rthE&&mMzBML``#rehj6p)hp6l;IX0rA#Ku5_+KHC!GZ~0%ann@cnR^!)=}|AJ|zdtHybFHMv0uwW+5-e0Z=M%z*Ia$YycfC2xZh^H)-i2>G?hfzsoR6=+>8VG;7<Rm;<*Hw(TjK^TLEBtuzR2^VGR1g0X|2s7?ip_8^2_4HHPUz_LF+Fuut0VHAzc)hYF7{FWc<RZJ8>_4ZPQ|0NcjDcz=0+X|<gsYM0A)O#yn@&JP9^m5Pdl|IU3;g^^QL?s)hjkQBa01#nu#hKx$^BN^#TPSVDF^fD$UQg?l_FDwD_7b(dLg@WmURD5BbBmFbkyf>Oanv=;mN152x_jwIL7a!3PxL%>wlp!a3Q(r1P$)sDvHA4wCCh&T!0oofcv*BqSU5*XDv03rXWtLi~q(u>uftc62y->8Wj|f-vaUlKwLTS#{E-+Mu<;Gs!?CmrZ4(#==c+BDko*>8v_>@k!907=%<M>v`->H&9q&qFxH;gfKQ{^e%;A8ln53uxBOQBb-|%-*INqN1x~4{I65A0P2fCf(a_x#^jdfH*wFz9aul!T4^E`{4VfCx)7fN9JW>h$B9Sm6?@ov-_lEo*VS1gZrj6)*f}oQ@BQ&biDrpR%_uO3&cO=+~5Gt3*GM3;uV#LH8u_{lbn@0U0IyhOv-=%E0I)NAgkMSOOiPS%YamvN4W|A!^NS8uk1%GlWI>!Q$CK2^B`p0A@^web|zJ=Nv9C(pNX=?MJfd_{Kn4dwaYgL;^`zT9Er(r?fM8>3>RQn0n_q_q8s9T^Lm<xtRaihf1he8_`0mV|PCJbu`DT`_>wobN>Pg>6E&nX#h=x=w~#N_wF+1mZ3m&BaKmf1U!lG__OUm~o=c*f&Udj=Na`>xG6XhRpZKA^!z(s37R*ko_M{wu@`xvq>woW-oeA?OW{bl(iF$qB{Grw?IY-US%6oRnjWE4qn%NJIuLIeo+5DE|e+GuD%c0E^8OanOe?;GZ@QV-X~(5t8!Y72Q)KUuUH#Yx--AY_EgysJ$0(8%6BrSyu@@lHKruY?e?B5ylR7loV2hQE`Z{?!a5e^|x^B^jT{phw#&vh0*gOqv&Gq>`Jt-d#2zrOSN3+hxzORI`ML&Sexu_&j!c6;i$`VEBt|66!!69bB2L|r}1e>ZIy@z8`9poQ|_WWwDNO(DAIWWmOyGK!YNJR9i-jr2@YvtVAoOXk+FFrMK{vR)j)uW{uvIT#*gF={S`O0qBQW8RHk0+wkdJ(3<pL+KNJqO5<P35bhc5k8@L>{>K^}u<9@T&j}HE}dA%A0+@%l0?B}jdT<1wuo(@@RxrTzYSvcVCwazOWu}&h~@Hv0+IS}?5NvLi!elekWvS&rPH^0^skUgx)Ag-cgku9F+@W-cYaHE?CXu6ERdJAg(iu1zaVNvFb5mDl6Llnmz0@*7Tr!5VMOR^rB5gA>Bh6q4NYcMxV6Z@N8`<2irJlCyENSf``<TD4ef~BtUEIyE2gYy%u-)6mCH#WWmEQS*h0%#XOPWE_g!F3`<LnP-)J5F^G0UPvB+Wqv*YOD>rjdeCnZF(Nx;IZz=6I(}rED}ZQm7MY7I?E4D3RG9^T9d*$Rat=1;CaGeG9JkOzlNfX1tKaIbsZZPmZUfxSd`QV4&>)Jr$i9=HrDWqPq0b2(p(J!2a_4~sfY=KdNAnpe~iM<IGaW|fV?vi&BO>fN<II;vn>)!e_3X<q-L}AF}161^I4?w#z_+HH!-=c<f9a_Z5L`94PjCXSqyS@Po6{ms~fCli|5_7a{Jz;9V$sc@}i;~=o7>EqCAJimT-?x^~kMKwX5}W(4t}iR}}#vW`qbJSXcx#dV>4J*Gvrj@tGGL%-p6F0I7Sp(Si?~)ww+<Z9|IM;hGj!g!Y(FM#a)Lk;#aK>cdh?S#V6n_+eA)haA8?zaH<K7BC04zkI#Xa4P}om*1o^E~{b^Fvd>KHho@GngYgLJ<}IkoRg7saVxld-xANF9=9wGz}{Cyg6E-%;|)`%?LI2c+^34;ru7=uyP{rZNc4(;ey`odQAXGPlRz#g%7u#a@-<rf&7HOwEN*dQfQi@->yKh#n5{c0OLez`EfL}Lv<N2Qqf8tdT$dxpQd%UBI=Siy1l5#EBXueKhrS^3RXZDjh&sXL_@rSM)C)b@GBN!;p=l1a&O4Y}G=fr695b-aQF2Uj83OX*QQXs#jt|tr(*R<9BN$3iOj1=(Y7_2d(!^D4>cKG@Q{-%7rBC&bHCi)Jy;|O`XZey_gV|;&to+3#&kC&>-MKB`p=foDAf&<xn=6VCD(a^PS>X40MmZicHdg;BzMbO8m5FvY<n#;qzf!^B8dqchnGs0)x#9Z5$$jL1$$ph7rm&JbtyooB2#a!NTLz}QJ%D*tDfEgr_E>n$y?fBkVGLQx9#VUQ^(dRtQITXiwM$@j8SqhPo~V+k)yyw^TPLO$0BF#4sqRj>Yh86>Ej8WiYhU6bzq&jn`8=9;bT78KSi`j6_qwRaO^0(x_iv7@E02PSd@7V;PzFBS0EN9vq5t0?*VC7)5kWvjfW9ErHITjPRZ;?RB9nGavJE)qghs>+h7@Y96*rK_qU8YY#laNPq<W5R`BeEmhmnFmc2<=^gVd>|$V*+Z^-xgXZ=DXPPc%oVWGF+7E=E!s(7Rx%sw>-XRt}%XGw)-v0i=9*PiA11tEwd}L?y;!E^C~=qJokVsby-%sY^uC$?c&fYk=?}=pgA6gzls|DgP)LHAQim+=yU7Ro~2Qv9U|z7AKAn-bWST*48Pz?a??{oWB@U*tzXZ#mCB9MjPy0{kUmMws2_J(W~)k{?;GZ=#>=8e&e?2XS4VOcQL%X$zDZ+YNieRwhl_+_t^e3H)u^3%w3LWR;w?W=WAb>;)%C3`;*~lPUauBDTAKN=}#-wmuoDwe?g>)u9&uwPapHLQ2)w14hysBA#XjQnBzGM{d=4_%~D(rn>sE{C!5TQxo7?*C#TqMK=hn3!4RfG5SO$1gH%sA9<hN5YaL7%fzY=*ULqz8hv_;o=92`zX+rgUOImP_YEC(bJU}Dkn3#C+&|U|;owh>LRVF<2B38Q~wMxOOmJWt8grs^j+h(GO$;Kx=1no9u#)(IOZ#{_<K?Nyqjo3_%`!Q&}*qfx0?*gVGpmOz;aU=o_`s)`p4PR)#3o$uF1=y#B0OED40Ws(sjgi&AiznU78=Fi(S7aUhgE+tMzne(!x?N{X<MB??djYgQV}R+9JP)kb6!|P2jdXCpQ>g>{MT~{`o*>zhA?N9=!!tts@!#|~=d)mX3t?}E3PnM>1wO`E=aw9)@}vPonibJp6Ksl3unRG9oQ2i{)7rn=&I>i<CiUrJsoCcXO>V5-f(Bn(+Ej<HjvKOexI`wt@5Hwr!x>3H(M3Vcq!}lU#0Me%krnq^u9=$92tvY3p{<yU>IZK986nIfCsE{*JC}N~gQ-HLD@fr4`SnjxR)Q$6Gn{#Q>30>G*3}yu!vQ-1ma?H)DsfJW8Z=UHoS!YE?VpZ59K#y(PI~B3OqP5r$CM7E06DX=CUJdpUwPzN8@_j9;a?YvGl+?WY7_Ht6t)i)BmNUWm2xBjOko0x2S^hjo3G)~y??g{v>s_n(Z)F1Wa@dwCFwTYY0qxV9<-3OCFKyEWEtgsW|g3aj-(*u)l6k(DvgKSHHX@BY24(?QR-)4b7iiZS(UN6dIa5bARDb^zzf*uGDr5;)_lp5f%>M#zLO!5^;TdOsE;$=^gaz(<h0jZ(;QeS7w7rJbT=biOoKRKO9vx)_sVRONoqE2k)Z4-KQa5$SMAU5K+<(FK!*;!Hl3%#uF;cG*eoyAB~=n^xmYOJ8L>YN1T>5Su{5<DU)>9SwtLF2NF+_pa^g6MW#~iO7e6|O4d`~<hWGIX8JY**=~2y$Q9N;<4evx0gv;`-#f_OHrGcVjr{Hu!=%tIjgmWCG7OHW6=VcyZ=xh_Qdrf#H?s+S|s%4XIv1own<7H`M(H#7t1A(><l>*%E+m1*Jz}q5{V~7GIjt}+cQu*MfU|>=-3@}A`q|gvz>YKi%#qFC^n&Gyn-gS9gaID=Nmg1XnQ>wonbt8C!WEk&z`?|^`nh9#xHb~znMR&fWFZ7S67j-K8*G<XYg0F`JFP_nh0?*TPFf>g~GeHgl`nE_>CVE{{e(a^$4aeVbj3lgA5%f-5W_-2(p;@VV1p)DCtXaVjnIQ=FYQ-{~b@u7fRpxQJa@l?~#y2M177!eVC;qU6h+`P9@j4BKkJZowd0Rmhd=W^o&`dAzVzdW&MZCR{=}F9y`Ij3cX>nUe<x$Z#VxA##&WIJYh+ZJBYPZ8ooy^d`g}I?*cC!nt*rj7TJfUywu}iV7=mi<tZNkNzRiSZ6DXE&rLD|+l=}&qf4~WTxOpj!kAd%gvLzusg;NHebF883{kwEBv8D>`dw1Q<e@*DmG^@0cG{8)nuXzu@?28#ivu=?T>)><HUq3f!Ec&pCP2B?Lksmsrkmx73HSbS4wn+^IJZbW|s5pdu^x9(vZ;_(RU?Cj37YDgT)pBScg(GC6d<Nr5w>wlPe$rbv&jXipmQSc#O3vpAV?-3Z<)+RJiVH=VXbidBVaqffN6e=CM>lHtde_Lmgq1DD<iN^EW#f=F$5>RF{&ulc&Hkr&49!}SIkxBN{r@e3nRSL*^iDs8z#E^mAsE$jy8sxf6wlO#!#LbyI*4!>lyf#-?S3viyS+bc*XU>qpR$AECm&?2>yzvTIzqt!sPtGhX3V>H8*MMPs3@zNHAK~CNhmm*XX>kaRb4x4oMdHu`wCo>YfTk@KEaygnuly^B0EHWaTt;Qup$gt(jvQ(Yg|o(lSFE?1Txl`63~U(wtN#JoDk^wnGoLIIa3%3BUJE=I(b|D=143VK5{$OCMKJ)#>#@lb<f1Gv`3DJ0{xJhP`FXnKts7l4SX>P&BX#Kl^TcfGzpRY1_nj`K2!#0OR2pLTp@+P(I!Ueb0fy|NQ87-qo?7{kUgQClilS)&V)mf@OHnch7e6@T&mRR^{kIkS7n4<hDQ-3XDTYOqlr&7NRD95%<hMrMh)e&^8lLRcQF=Fs#qth=BVgw@HhzU{7QK?rMgj;~h(tcTd!0!_z_cq!nM*<7zwsL<8onIl7)0EPSvPT14BT@D79mz$fU()4Bn8JximaT|1MBI^;|EB>M^It`=G-xrE5J?lbVIF*K&}P+X_;@G2V9k)mt4$dT_Y~Jc%R4}qqnuiib7WPCR;blN|B#H=mj_pE(EwjV1iQSMLh=K3a)9lkks+ZzRm1Ji-_D8Xkv)YD3_oBsJ)2g0^7ZL+CjG&RGd<qRo;G?q)clBEyX<-&$L9`0x@p`9j1Kh4zM;<MtXLj$G?K<0M%V7P0k%-UG6<K!xM{_yJKHC<r%#<JF)Ux`!p8+%d63N--&hUDB4y1?y;mEHjT_%?C4r<qO!ywoRWXYQZ<BE|D*7R@@F*t0n`JN<cCDmz-1caVuci96=-(pu>StW;SvF0T0XKm*E4?3hhf=m0|{3_jGk9ki4~25{(_`z9n0WByiQ(%A0%GE?5meh7a$-4gYw6H&0xhAt4sP9mKduQTag^oF<F<Lq#EW$0;|Qoox=hmx1PMcyvxuSj^XrzOl+Q0Sb-1c;nb?qR(^z1)sL~y2#~!dPwN0?5L>J{FTP|sIFw2LB`~FybXiGmRY~`C(#92a5>Qgns&;o1@0dODK>OMt$rc{TO1G9FLY_z*J@a2R_~870RnlSBVM6?;fA7(+kM=k8BDIm;lx=niAH$DcU6+h~0WfM8?=Atdt(Oc_WzVohtLSGq>`5x6k!epC8=TK^A;U8Abi<Rn&r{fgT6ieL`l%~mE2eN(2|8(vs5$(){*9))OlxHt=7r#m-`aP0NI=n5d1lX&=H#7JoDad}1`FGK#rFB|G|tTri)7O5rRtJeMMhu?K@7Q~T}Aiu+L3lmxCv9p`e>?&MVYg1h?lfcxGfS-EeXmLz{Fjb7g@MTMMhkS){C9_96}cfVu=xwNuRQbU3TT5H1=Z$z-t<z=2BOY0M`J?Y9n;=JFvTiPg-*FwcH7K7FAhcQ{FP@`9jSXA*Muj*J=s5Xq<v$Tf}aSA;z)~;eZR$FDlWy!r#FtcycT4aaxC}>k^US4=@W2J#wep8pz9Mz<~P!Y5)x=BA`I3yj<1npQ3xhw><nFy9)?Ff|I-!OwVYdB2gQJWM=@@zHJSlrLY5`Wn@#f0|4g)Y5-{fX#l0hXoO(=8OVm2v?XuLfJ$4PQ(iMUxv(s^D`KU@Hv96;-DjM)<Iyb=?^+htjcoMmUh=Vtjc~HF_k|HG+Ay15j0^FV8^Zrh$flLxI;gPAg3g)x-8v??xX(vO(?u5@OR&ovxByI_4{2S_zJyL+b-u7;w|5-!LLZ^tt+t!g_Mqg_#<g(LOQ<Urx9v6bi0=4)E`~W8M&Fe@kIczqVX9_{x|AocJmD8v$a}CCQNvSb;tOm%tne<2Xs8PzJW2kTI~Jdno+1|W95U8H1u=26$RdAbQmHB(g;#2k*qu<D5KqFs<$`pxw{xRudn{;fOrf+T!Eu%~&U<^qTe}l;eTBB?zQ3>d_S@)aNEKhdf6QM57SKW!3h5Jk{_&t{uOFuKILl9BR#^KG3f5-&ncUUYu!wtzd+|(-s4MppBf6kje6A}a>+TwU3sUgK-F!o|!Js3!3FX{!yb=zfnF^-EF8|wPAAMYp+h4{a-R(*??<#84vb?wP-aE^7%r3R2zdFpKjU_JJi>gT@_p`VntlYbojl9t}hJmP)YJ#^8li~<q*ujLPr*Y|RI@7>HQuvb7!AM3#f~cf$4i%^zMcai~N{FG7_hBWRe22C8Wy5}~#`+?5?HV#BIRl63P;z)M80G<Od|CQEi3CSOgdc{4`#yp$q6khZB4TMGLP~;&eH=UvvHu%O7rB2tWc)`1y#LUb-2beJ)c><b)C9taT{slHzA)-0qo7eD#dy}>b!ZjQ8X2F|x1`%MD_(JzL_8XNo;PO#J;cb+11ceUMO>?8GS0bDi{30UknHR&bw&M_9gg365cs~?8)1Dz@dENq28Dz_nSt|-f8k&o0)K<<H4+=#LL-)TL}j)1*%YuI<X!8bZ<6bAfy}Q*=zb+|+*j*<`wU8|_Km3)lPz2I5cMLApci4;4B<kTW{!q8{zl?>2i>6WsSaImt@Dl2T7(798l7cjEnvCmX7FFU<J*-?BiQocs5Lrh>k(@tW@~BA(1BW|>*R^(%B9`phd<U+LYY2&7>>8$>YL&W9w|v<ec9^jF1a<4C0~|{9P$W+khGgS4Kn07BXndW*6?R)adk&iRY550;h~)-`VM1naZ{)grZwSWc=6vEzZ%#7`jRdJ<z&;LTTv<nbqxn!NMPu?1vh=_8vJU(a-1XID;DhPrE@OnAm;t1BEvNg^0fX>^Rhp1W(FPYxSdcc9|Q&q4CkS_`m=^JRRr7ey!@~T_Px)i$ql+Y_mw427bQ(??p^E@4M*ch)<uE)$m8aT!LtjQM<}{kWoS`O+FCMLss|Dg>*gzL|HO!iSEqYSVYo}+&p_c9daq_D!r_aq-wj!6L<n6pnBVk#-W(H$*(_R-!L*7O{2_&Ji3<3p(Yg0}$I(<%#v-|p+nJxlf-%g24FuVOM^ww~PY~<<8>9IVa-+d^-4vE;K1<@5qW(dIYkyy%FVa@==@9gh+SgJ=Dg|l1-Poit+fR&CQmvpqr8623jF|A509Nb?hqw=3q@ym#Vn(xz7k^K4|2`aI;G-<j7st-pnZ0g_mPDcoPo~jH;G}J9)j*?Hmh9OvUVQmr5EqkAy1woQQcj2{R>N>Wft~=Txjdm2@b#dtyuLNi`8`#GyMjVbz<+UE)mJ$5T@Vh;zK^j_3YE1QIyVZ~bS}udM^48OGrH2OS)kj-k$QKmlO(~j%e(-N?1Eo`>z}S50X*Ny;C#k#ptSLgA@ERwGmjCM%CnzTifMptwOpU`B$mB_rm7uDv1J>d3h6OsQ-e9hwf}W%ao`I?Eze1e!#1(l>A?Wu8KIF>Q#|{Iw{&=2kafq)-d<q{a*Z_~>Euz%<L2SM1~l`Z&KgF_`C1uWf2MI{oiL_qQ;mKMqBy5Zxr<oS?nGPy%9LQu)_CNvNGPGxZ0<xYuGt&j{^@Yk2trPnwqfLrP@GBpYNiaL$S@S!YKL#j2U7S9Rm$v^LxgaqgR>m_Zv2@UAffJoK55<<Di%hxrMx6>GhIn-jiQ`UvofnbP!{vb9R?GpZXESv1haUwzYVxBoIA|t=*4QcN5r~}k|U4W_SH+LM?T$dj|*ue5pc?)X@l4~<<W|oGEY}Fc^&S&HBO0+GsQRmyr0WV>Sl|URpD_|(3T9}oY|tveFRj|gQwYGS?n@U`;2`A-^+Dusr{9VNC}Dr#C(+v6cs`k(|7a6`(~~#Wmx+F$JoXt^fD7-THQ`#$EZETi3FH43xk<S*D!<wzD(u(HADuPZc~Ap-4B#4#qndb|B$FS$NcJHzJa>Hs*5XHHjBQk3c7|3k;vCSQrsR^h=(l~ftbYK*?3>)tZL_(PDUt~loV_9YSvNyt``g<+uErVZlm;5_Gh80M$IhNmxDiD=Y3o^a#H3-Y}6x{2s{~+?rtYKFWeNoYbEf>`)i3LpZGZ-Lmb4hYYK~5M7SEv6-#Mr#@$YnmviSjnD3DHcgU&7J0z>z-4LKt?;wI`B8QERD={}0^M<Yu4E>{{?`uQwnl8H?eekm0MnqCl+Z!0yqPG8>f?O?rnDrqLL#>&IW9B{i)GEp235Jk$hK~4uUZI^(3ANcHbUqX6vD+Nk=n`4OZ#!fFpiVEH6vr$Awo4_bvH_)tV}IK&+NZ$$r=g4=X?x|mGgx{7Go^Ruc+Kw5jsme_v*kStG}sdC(2>%8oZ&$&FMWMmozzUaQ@o$lh~PoCQRdvM`O7DFa%c3%a^!wWnp`MA!4n}`E~8yU5pVn=`nM0W^lEx2i#b}6h<mmCyA(2-$B;a*4d{gPLQFQTR2EW~K-%N5Kps;vyMonEW|Tz7*{SuleZzH%^>=+*f%ruSLef1=zb)YnRynuQJ11#LF04sUEr=#Z4BZZq@SR&Mxd^xY3V*K~*-g+pfD%aIiBWU}D>hiQkVXT#)R1BYZg9wS+Zgb6Dp8dE+WZFXNEttV#AzZ^@79#^Lhi#k7}c4%;sK5%k8J^h>LxeXzh-^Yw2FWs-d)ysi=w$xzTY1t8%hLaRgWqkV?tzUD|e*q<iin92AnKm(|Lae_$mhc?6<zT(b>0?A%s#}*EbX%B6;`iiRe+N=8-E^>%vu$iUcyx5fH#$1H*W$?+C-kth8V^gbNh%Pqm*Y+!B6RLa+^yr_0SAr!hjq8GHXADlYOJ#A7>?F8v#Br5j5>-Wkl_VyykDIeb|o7g$htZE`n9SZEo0nybO1T6*I~5IH^w@+dxUu4qPZpnrIM7k>0fs#>uME_pgO{Khfmpk@XqL@Q(Bc|A7A^WTPhfqNmbEto+JH4G;MK4UpVSll}uiwbm7Pnu1oAC)MO*?zNsO}<uktfZ_g><MVLj#zQA-wB=^X{BC;gsr6?BoQ<c1(Y{xZ;3DBc;RvhPAUQIWbaF<?m;kN;``oiOiXE6Z!F$5;L5B~Hd6!@xACwv9lq=3fnbxaS5jH`c(i?8_d9YIrSFD+h*~~T>A)+ON;;ohJjqDEa{SGw-Dr&i80fc8j%cFe!U9DVsBE(}p!#Y8&oV%8=*2X1z^t4BOEs)3B9OQUH@XOfE1ORR^X-}2|9_7f^{}JiB8Wo3dZ)qxeWP)X3MvGMUHmlNyMqC{ePRlu5_@Z&fn*N}eDG=3(wZM92yFug$jW7xIU}VTWOXOW@-*=EhyHTqe(f1pvwKFRWmn@puK_RlgPe}>s31f>sx^%XOReAwEu-?uq;=Ro%m7ug_97}va{=#aGUs$4eM?|R^l8PLN_AJap#mw9VZJVYLN>pq&}apQhFK17JtMuZs=G-hcwfwJ<0^WuXrck9!S}iA8ytwME4tE02o!=*s0AN$%Y21jS2fQ4lDn)6HnZD*RqVfE#Ns(RAp$8C-0mg=tX8ZV93UmeDC$CvuyK_X)JKgQ4~m*w&_ZZPW-h7!aih_}jpu{IN}nYlvQh?L&@d*$tip|oWmY3Tx3hQBcs8MrEsQ4(BX7nqE+3N6JK)v_0R$q>S+zF3W(gljDJhXC#RL3bG$DgcSAL$7rA(nJhanTD-~-7$xd{e{-K?po;N{oUqpRN-zO>duRhscakwQTI%6Nv_W9%%w>04hWY`hQ$m0(auDhv%URH|)rBLn}6EZY_f3otXGVkt(yrEY%vDS76O@Wzf5j1Tr=6mAj73sZ4(b301NlfCo{c-{RW#@v)Pw7=h??J_~*ak^=6K)3qrNP}bwCsK;sB@6m3Wf%H=c#4Dm3xL~zwO1U9`!0<@JtNoz+E+j-_=EU;y#9aJNLI%n!;W*-)D!{qeE|DeEDEInp#Y%(!uJ(2@Kic>9UVY|r{;iml{_YskU(#m#apd?zkEh)k&)7>14IkBt${`lH3M-7dmte$5nT|5P`!<$ogghgwxAKOyo!DHLL(MzIzqctt60eD1ZoCNF{bc`SeR7Y5D@~U$vuG*xc!55FrnCogb*3-`~<QG0G~jgsDm;H3lRb%M3{C(z&LAl>Ie)-1`}cvTpWZQ*bi@P4??JiWB~Xe0gCn==}T&60G9q)%-v~-m>l8n$h7QaLA?)$*hmCG=f@R9)aVvLCrk*NZJ*YTHW&|pP9z!(_B1-<i3ti@LLOp5$no4j9=H?7;gg+!@t_?$eensM@gXYy$m}RN+!R(fu?i95u!JBH66jt6Qi8PA5*Kz(fVc|#GfOmrhu~oQ$R$p1EkoJO$IME=|AoW+5i+7l?6Tmd6kYc@<_wL6Z9?z!Q(Y|LA>41KlC$=KppKS6#~Yl94B=y<qHn|aJzJ~~RnWwO*!_M<w}_CiSz;CwP$uNQgidFiCrkuG#33e#z($zJ0v{R`agec_Ks=3D(3;^U(MLfzi4W{dH*_E-XNrp>RAO9ibHA2A%kUz$BBFsz70rWeVVN6=2x1T+<_TFy=V%`ykmA6Qy?W@Q9YeqlIw}TU`UV;!d`E26i~}M7NO8=BWL#H~JUHB!=zES;dQM3(iH<4ZL@q26Ib{#==;`I-v)ns#@N&k(&s)QdXZ#|3p~=iJ(ujGQNrKx5^#S2ZgzaF*p*0Z158<(x@Qe<dnL_=Bd6-FfACZqO48o3t78o2J9+R*=4C0p~hP(K3M&4}`YtXx>EVKmI7!3>GL}2B^jqI_o_Zm0u%D2Q&0fvI8W7sRN>7$YeK(H(%6;6n=UQ#;qz~Xw?5UFrVNdw`GC}}wb6pZ)nUXRm?lWWdnE5<l~`_RYI7%diXg0YXJmd8;LCR9-nVfQy?qDLdJ1d@XA!E9`X3YgSu0p2POPaKpq{icf*n@3T0^~HgLlYZAv2beR6#0R1t5c1{dM7%wlqFEpXD1=lty9x+>J^?!G(7Jy#xJ`1Du(`0IIpSqpS_DuZ8|twRR5h*{b10s4KTk^)uP4pMl8+Du!CEZR8mA&^3{t{=kZe*e32woY^~BJdkGAVD7no!;$OqPxW!n2Reh_G35U6pvd^A5Fy&?qiL0Crf($8aEy73F@nCfb{xCF$d6W@D(MWXzfu=`mRi*PoKdZJy8z$r4GV<?^<+IF!rv~d}6`c`@%?MhI*8VpvFZ^n?hWU+5KYygB3UC6T_-?l<GRWf33><;<%1ThY2@JPIWI?n~F4|)`k)sM%8qIg|s8K&Wb*fLsN0aiZny|(Luhla-NF1a?Ep&ReP60^dzU0~HECs71ptLGx68nzQ+u^R?+%5{DvUQvAOH_S_b0@*<Cih$Q2g6AM)ssxH<;G6)f$9$Gr1TeATM9nr-P41vD+=VE74?g2sMj_FFz2vXUIDBm-u{SL{YXwMZ2K%%ooEk9(WcnLB*^bA8oy5v4`(@BfhWVuaZ-U=qWg9aS={DUWj&kqz$S7j}=Y@isX{=gBivl<*gfET~l>Fko^2~+B1Ee&TbBO=wuB2XH%gBXOtyndOBJWhzS&(Sb?t5E^Hs^-p@xGZO_DUG&f}H(nn1W=9mZgPl`0BQr!<K@1PU)qfG_3o)o&AC^Q&`0!(C5}l^g`St@z*;-N~F!_Z`+Jp|6i}MoAH++T#CEiY13eP<ppfPt*e+3S*LXD8~(AVQpIoKs&<{9!W|=0^rxSd#AmD(0DQ!VUhJ~~I2;DPQ;ZG~k~b^I^ZRF;D)l!cK9thPAbYX6%$>+b8%>(?P-d_XNk)E{q^?HU8Bjvle(x!pgoQF;njWIXF$;9O>||b+g*2$?B%H4DE7TPyCLnzjci6ywbWnTSQC^XxD=+V~i_dv0QtiJ$VN?-&0wz~Dp;))DJRFQUz+dEf8jF#&YtS539*&+lj(8DUhA_H<e9>_8G>yJV$K{o)M+{MfTQfG2DaF!4_9pu!H6?CvzrxM<g6m(lJ~|v&MD*1YNcwS;br<Ro=1Z4fzR4MB5kz}Ym8y0skuV++fq!1+tA-;tQ(K6?u2w!reiq)6l*NF2#;7>P1ZVJ&!95b>i9KXwwcGpK@4l$uQWui#^N)lCqS`}{&ygg?(~eRsml!~1(Jm<y3+qG~$P#xd0|O`<x^8SXoaxl~TLO<5{#PLmXwJ+MlMaCDJiX%-C15OuCw>hrxqY+C=7<g$&g6$T!FyT^vW7I~fZhVM4aC{w-ov*ilr|5k*}LfNIRY*h)gnaqzvUCsB0}zUG%Pxd&WTALmZ_29s>Dk;T!PxreTCpE^cb3<COpMy^5U-x-_cw10EVey;NJ+q3^4QkFkD0mv}iB;))oKV1nGuF_}WukjCz=Zofi6G!_)5jc$P4|h@i*urZ9OxYr$#JP>XW6ze|ED6;Ir>wAv1ft&`Pk4pOy61>4Y$`Gw3Ne~@LK%U73k#rV0?$^api02+MTzj!dYX{ImmvLc<6Hj)(`;^vse#Y%Kf7kt8&G7Z%C5(7NbJ_x>#r6C5LA=g)dL1v+u{3cH|UusjFzw;<=-+t>Co#L`AG1B{c(ph>a-B3wPK+F7+Har4gB82YXK|a4_Qzohqqn&hHQgIHNRW8JoyzW!>&8@`$+&nCP)qtruP<B`CLj+Ks-8X6kdXba}0VmjL6fAm`id}kTeaFcgpAK)M>;RUnh(-!&JYc6wqYB9pHG~sEW&&H7;?IYP+(~c-=Fo5+Hua`I!KEs_c2gy*M?}*ItI8e@6O?_QIQrwT+w2PM!iZL))(5u#c#xf#;t?okMyq_DMWssBAj|jJ?imj={(*`}K^-JXkp;UYULGVtf3Y|qRaMswaV6hmW6*@+@|#dj(%Csb7bW(2eJdK_OB~wEfF!xqN0N5Js5(H=2REdfWI|X?!`k_OMhCMbg#u{6>F;pAUM|)6ofatdDFRvQ0D4OR_c)>bj%ZlmUa-k@fCbtewiZJ^Z}k|Qdj<fI+6c3S7wT{8vH^#qD8YsXfuc~DIX3I=%|#jwcUFaMkH-};ib+gwSmW&kVNX<x!Va?;Y3y+Kx~mK5bp`-^K3IEsU~K3igNW-_`evvA(w@K2x+^^?PNK2Qz?x6b8b+~Y9uV;D*Jr~moG7rlk;yu)f)IUARHYuFCDedz+cv`ul(aDh(Es?!dR)P0I&t&kYIGIWlEF6)m?$B&IlrW-*Z~qG#H{Ln=ukqJK+!{plLhPJcHV)FN-*2PS&Gv4>aqcd-5<^+l`u*awhiGEaHpN0HEf$%E#S|3JaDre3+iH8t{l+@#9u=PK1`7vsD`HkFd3T_lJ#4tTkIle5#K$1jw`}hPVZtw9A13T3W3vTJPjvYAjT*;ofdR5O^>FL@#>$B=r=Gudi4}4ujNu!@_FxsxS64)tA;He17WR<ORdd<R}lK?<-Ir^ms6szK^<#*FrMO8s_;Gu8VTC&jTxPFCGedJDMq$Rls5MvWP_;`f+a*4Zvb(0sl><q{pkp=l||Y+bro?X38dIOP!)h#SjVZ3nYEpqd=)}3dJy3@qcLXCgW3rh*~)-BsVU=EU8YF3s`1(O>xF;tpNX2#VumSM3_@lfHdo3=rE<Eo<M8Olm4WPt%@oxrN50dXdbw^P18#ph3o@l7%v>xO;(`QgbW@bournKltk?G|Rh)=Z+!v&`#A(l)8x*Rx2e;EX#`XsQQftL;4~TD&qX5w&Mn8$z>lpD50rvb9w3J;h<c|aD@&Kbo7&PF142h5(m?QIugISVbU2_VO%T5@e$o56kL67xL7#^EP)y#va)ii9$y&JkkP;hY;?MP@LWCym<!_g~}+t&8HiOTRT!G=r<Ac%{O6pLC}DR!fY4}@@F$MVR73aYO8FAFalSd-ryvJoHX-pSXYmDBFZ+Or$xmfsFUA_Ls{mJ>L?AA^t|98+QN84jhJI=_CcW(X;_@6R}dCugPDouAk0DU>2}qK}i+4=Ju9i$dUH=An3ejWYY5<@78*Yy4`X^;9GNO8!GONq_R_=OpkeN9C}KZ;caKE&pt!FYN4ac?QRtLT3(l;UqsUqa@Y&dWnO8o&O-G<L$a<q3Ut;=@L$_G+_JIeth5C*yC(<8$LXCm>W;&N_?U-xv4%riT)*S<3mE$aRB;Qh>)^^XcSx1q|$Zf8Y~{P#Suf}rm<$;5{@{QxrE;imLs_W1XyEn^jfZ41JfbXC%A4eedKjooUq$v&67{U%E!Sa2bIpP+T~PXkC$PZ{RfduN|>lPa>feaQ%(F}Aq7_mIjQWv|75|&<p|>`1aF+u1{=G>@A^>v)Sf+5nXGH1US2s;KxlhNWf%A|Nsj2B#rFWB9n}AMSCk?{hXHpW_`V`7q{*uL`d!NvJ*<cYkODTU3(JGTOWUh6o=5u!0On|8QTM|ihvLvgfnkZGEy};FBD@=aJkEX>fB2T;-Xrh?@*Ri-P$Kj&*4|eN9l%59LWbiSXeC%t5r~LD#OYEpYkM)jO)%kR-qzaMPe>n<wW?R4<`3()guk5zQ5(Nli}}~=sTCy_e(%6=m9cIV935UdtE4GIrM>yS+x<h2(SebN4xnRg1WoOpeQPAoPX2h)iYPBXo*#&ypF785yh+jOF~cKyKJc8tT>9`_yE6a>o(@PKD4%p*-O;W64ELGH2C`?A5bq1aROK-*l3u#*v2GC{46d!^v{tQq-cnLAK)?)q{sC)x0Dp)PZ}YnhMSXHTLSPq53lgGUrHZb;D63z77r?r^7?>Zul2u-zb<1JUI@*uuS@?M4WN6?Si?^}sH`GFney2f7QB#AQ>%1<+%<Z%V@<m?^&a#{IYQS0B6>@ISxdd+~Hwh4yS-LfI8Lok}^qIQM>Lh-ORmmAppGrym9=Z3^oZYFT#0rAA0w;0-fO)3X>7p_%dT>+x=_eXeOrD--1<R0cjHOfH9WNs)M1lk!)F@A+3t55O)Otxukf@xF4+&>~yI(W`%=0V{o;o-ITxr+Y^tSp6Py-$z1(pp7@uWZ+w$6L)cNim~6Df)dBsGM%O4z`Ho|q&)_&Yq1wzL9~kdzI<o_Kx8L!1yln-bl~Vji4VL6bQU+Et(fX@3I4hSJQ!Aw5*5vi2M<d0-qw6cSQFnDzwakrJh*kI^^Pq>tPvmH&hV#)rd<!87D6={9u&8Qm^t=!s>9%(()ZO$j_k0856b4gCMlAOA0Vi+xrkX!i%O{~C`=qO5(8uBL2VP22xb*NibdRsjUX94co{1E9Nq*Y57_osr+0E9<RqL;wHlKa{2etpl<HFcfjb@<F^JgSkXa$`o-5dzdLXhcbnWt}+%0*}7K(2GfA)g9HR_fPlaNz_r3^q$4D3Lw$HaWf6%=u|z}zgvUxZ1Qu98Wy;U+4}a9QO2-@`ZOoq5csw{69_L(NUWXtJG4#8OtL|LLS(eN5c%f%m`tp(xb#Y}f?kIIl{mm=;+hfG@LQEUeSR*JfOj?f>Keh0GQcy5>sL*{zIdzz%_+^Z<MhFGO1Pm_nU;anx64;94OF)>ImPiKs9U~ALKtLRlfqZ0tD(Y^JoO8}O)*1?VblRgYl!t@;&QROlT0y5*WJIL+LhCd71Vw};GX2^at-JfkFNw1oYq>L<_F!`L!LaFw{Do8iR^0pH9b^Nou#-m22m0_94Im;Y9wKZv*oN6q5upK3N^gY&#KA<wd%yD1djSd!5_F}pB_2<R2p-(qp<-(t0TUW3{K|?OKg5&{6A=?gKq$2T#a-*2E-5Bxc;8Y+im?G8+-l>MRx&>_ApydJuD{6@`mO>I3`ov7yK|s*NRSDS#$>H8lObbTJ3KfX;!}Xa84v+sP$LEaHDopt^=AYi5f=Yb0LOxVOa;WkX9g<BP&9-B4yb@|VBlG5(ZHa><lK;=Bnl6jlh7T6yFw2VXZ=dQGTCI~lSA*4Ix=A@F6cq)loEf02#1L&G*H~=@@c<6fM8)!BfKX*o%!XEa}d!5WCHBu2%<rZ-jA{)YS@&HX?+^y(|Y?^lznNeZ5YKbX)DsP)H-vno@g_LedXuNm)>Mp*?i22Avl1oQf7bv6+~1(EFM5`KoJ2k5&s`j01ZGu0u?}T0GSXWLBo4T1Oj7(fB+kqKm`hzpaF8Hc;DYrm+~o&KclR7{@*z3oLI(7t5<91-)q0lX|2a<FTL33dvy9zR-YIDoU+mw@Adgu{*C|FPRI4{jqxLv*KNK36~F1#onDOXQ~w(2bv)^OJEc=R<I9)-{uf)Xv&w($|L-4feW&vM<;2!LrnS;}rPEvSPdufi^r>{WQQqkm-^Vk0l>RR3r1dMtKk@XJUag&V{>P_r`eSKtrP9uSJL{bNZm;A1Njp|aKgw9?jDA~Q=`QQvO68St-g%?TO8;+__3@ncy6j5n^jNX=7+*fNvR=3T)Ji*D;#p<2Z+(7!`IOq()9Zs@A5&;uTCdSBr1x*d@6xTLjw^-M=gY2AUi`9tmHl?c`d=Tv%b#DXt<=)%6L+2rh@Dvi$h6sSd@K^%lP-x4p?Okx9p#dEzI*`@I}eqaI~%rLy%-I$_?RxSCm_=9H_`w|e>|q+|8p+(H+u8<D_Ive8-?s;>zl{bu1lC<3f*7GTB{G8ypCS(9aX!~Sxw&Ocqn}JUQ(+_&ZS~V8;z4IG%XGVA*@&T?-u@RHo9;&_l->{&G^&NcbE7xg<@)RwzP#Z8Ld*z?EZVEIG0dr?q*&FJH$xf<fkxKB!_W<=*a2H;e$n;JCk$Hkf}e!)E%VMA-xP+3GsxK3=+p?A5L6nVY?W%DZ5fBt6+d$qZ77{Adf_tjgQtx$vihZ<Kja{Yjl6*lk!g39GvzxH{0BX<1@$mjMF0nBhdzW>JlcMl8G`|!p?-<N9_k^6N(+xM~03|$J`){!+gO*b)t^F=}-}K*?Kx_RpJ<-a|>mJ*)dL2@Z|@aS5|+Znl@C&hMR235W>UbC)2XxoVW_DdmM$9bV+^zE7Z+KCvAafRz^%CVIE21%~2ktT_g!dBDIe{j$<x02Pq1ZaHRa{=Yf}oXqxl5M9TKeN}IDJ;b<J8Df3Wbw`H1zX(nEmc#bfgX)8k@B}v@Eh9&1|?UE{Sw5U!Po0D=OalGUon;LJUH!Qegl(Ok4qpk2It<5|c>XoyZ<A*Obx}jL``*+rcrnA}^-#sp}W{u`F#zIXM3k@w6dc&#OVu_F;MAI+`3JG~iXD{27{8eT}TAKdre{{;mB*{UTWK{yC*z+x%7rr^swCwTj4dg*Rhwo*Ii#+~$P!Lsb=3GS&jr6+Z+?b?7zhad0+xW0ZH*2$2=&ju;fraWokVG+t6W6R?Kgu=G=O@&ZCB0VYU7^a7uaIk2$mNJhSfy5SdAr22n*DURzxIXAL;5aPS=zlIi4rz;g+iC5;TmHb8(o{ZO!bAy6ASY$Ok0>vTgaftC?q;QmIogMlymgxAP|J0O4Aq+r*m193)C)9V;+>GDV#?kg>z{ZMNw4u>&bnj*HKwEDycaRtrJ7%(J|Cks99y{ij5AGz&z8&WU4Yt(D0xFN}#BVLU$#6nL@r`FQsP_wT7apOrx<UWlcm;()$50$#hB1%3zX)q9zPdj6dsr8g#i2ykO^9-H|9vs8k-qqv}YRPNze4By>7MS2`F`&L0aKce(z!xH9_lvXv1vD1Z9mLp26+Q)BsJ0+bbgEdB8}i4<p9SLa!s3kU_QzE3EV=jB8AGKG3wJ(tI}`4ZN?G3FOa9t&k-L&7peF-ej`4Ut4?&l!m&WkxG@nL^<J8f#a-ubeXsT~~fUaFQ@aJD<WN_N-5KsGOxO9Z-&4;aey`7F*tQDAX6sOw%+mIwfo$fz<kfG;Nx4a1IU*5wkL(EAy<(%iUMTSzv9URgJ2u_xXH2RZkTM2i4K24!4;)+SK77ad!bWNL*^nxs)wXQ>OkU4_(cZ4QFjU%W~H>H8`q;K+qvy4i7dwhi;IlzUU4nnP4E<kVMJ^2o(M0ac?<iStiW#DmUTa`0H`>MPu-|2^-xIN}hbW!(WRRN^E|4@giaI@|xtA7@uEq{A34#Kp@c6>|(A`F44uC@ZP$nR!tVr1yHO0>bJV5=>n*GYEWm&<-#tGvp5l>D2lSYiZeM@P3`(P%harp#JcoFa$O!ZDQTHrS6@x})7Iz0d6#reZ+aF*O;lG@Tc)ls6or`_X6jImD9l7jn@qE~t26B7jHN5cyM#?J_$GmYB;}8Qdemj4w(v4tdb+&K(M=^c^)#W(6AW4c0|}|j5hfG&xvo#BRnPKJB$sC*xf=5~=Y>*gQ&p!IdY}G;LQ_);sH3F^n3Nhfxg7b=`=mTUZ;xSPwMvhtbJV4WF=7eb*%_t#M<}&(E_!>_Hr5wg4(zhGcW+~lO<JpzZNKigo`j)zVw@5UjfSKh)~VrIvo1`!H(QZZ(zc`aSd*G2JCF3IbU9s<5IgIRRmq}#cM@|fH7m`TDfqLc1K;Plxui54Uu7jay^_}7#3}AFDj676<-jB(zbKluN%j>=l51=}hgle%^=k|Byz0D6M$??+uIq12F|DN5q6Kx&Y`TRlwHqC_h;{YIHIMCcAv0N9I>#gjbLY+(r2Kg;)9CenirrEuHOTHuB!}JO@fI-|;iO%c{Ma|v)izC)A<Qo(n@JZGCVV0~77#END@ZY0=#<GI6ZFDKC?p}JL*{xRg}Lp>`l7I{cJU;HQ$kAhCpC?Hcr>p)_NG&ud#ocsWG10}R;W6qW1(#+R*6fw<Kp3Kj6#LzdhW^;Sdp=(Kt0B;%P~eZNF#@=j#^?A!wm;=;b%~{>Snm-JM7x>GtJ8#6$rBV*wDD3vXw8ZqZ}#Lp+KN3%9jqPVcf&-=qp>G4AP@aAo7!{h83Po2fJRB$&$tiAHGQ_J59R~=f^Y^PK_x~8kA7x!l&agjSjl723<HE3)U|d49(LxjYN6oOP}qO?w1V=1fqc_KFkmd1_RR(^8`I}gO1r^LPyZkL4L@PA4EhjsF)C8;Vd?Qs4%hM5~1b^a^$&GdDHEIK*8ghGR30M`I<5o3%`Et*EubwlEH&TMXWWtrLjhQ-$wi+jXx`;*3R2df#M<J_#>v5Vu`Da4iF|B=!6E>9e9)t(XRuAganNuh%!Td@ELI<yhH$^`wcD^L>e;E*@4J}jgCkVfe=*%_IW_+4_0xs4+@G22?~ik;Q|FxyjE+N^?+1C`oLG(pR`8&lU|BvUpkz6tF>NzdX@F<z4%%zX`DVKwLdMcGh&z6-Z^dbda+L{X>BQg(zfy;b&u2E<*f6{S-pDfWVpOg`jnI2IP3H(D|W9Q>sOa;ua%Z!Tc@=1Vf3GrT6ppMtQ5Pww!$l+m6TrV^8SQTTHJ5r{Es(E8Kd9pRbIIM(6-0xHnvL%<7;f^jb0_Ju-dCXzD}4uZlqNMiUqmCqCo@;+_g!~luVf*F}{;1x$4}1D`gA}<MF*&$A9R|J?*YDMsGrshM}7g=AYhf!<d;u<DLA3NsC34(US^>yNw5;EMI!nMki(%KOT=qiXQw+9DjbbbXF;^yMu}f4<JN5SWw~Xz0<3_b;|kJ{#R*n%dd3Wrnf$(UhB12LcDx9A*vg-ur0WM7^zB_eSp!1vHZ93j#ZA1kzF*Lgl-{grpcJks(#CiVBw#F!7)fr>0{DTn~Ztm%5IuGdrnKw+ceE#ceAdQv1T^TPt)WIhNfj`T4h$`!;EhjswPkNfoZLiN-OKE8V$QtHQOp1=NP#g`a-1@<16u)Mm%9(imz>$67<dpA*cO{FLmm%T8!ts)#<#IKA!eo2l@5kEycFl=|Jg~bYd)J1f|o$31M%=Qc^50wYbj8`B<h<=2Sdmunwm?^2lgxNET@$U1!`Z!ew0)Jld+fyKMD8jDt%A1Z=867_o?8IHZ%2iK2U<r*nn_7@ZCp;YFlgFA`BkX1ZA3vpi$X+L|0V>!?|p{v=u$wUOPDH$IT5Ety#uHHDh8w1w(u3wzJUv!*>!1VU`q4liU+zQCkR6tyQifRS_Op_-85&S8!yh~%WBD2jM;-mu{4cGbJM@MKP|WGbpqnbN?3Sa21`*)|#CI51#5eKMgixo~j7CW<UjQRdlhB4tW@gn2??(IEx@M7l^Mxhv1)0+FhmDS-0QjiEvS8dFtyB#bl?CqrHU(H<}M!Q@Yeh(UL3!k)RPWHhXmr5XVU00Hw*04O4nPDLV_I1Q61aX!>zi&aXIB*fS#%0d=1$|y2003aX$03ZMW)*1jGkc$ES1z)m~><An7iWt*Ud?4Ejysz_%(QJMqlQ(J~WvCny=O4pR=z-whQxGL+MUe_cS4yAk=gpB#;fCsq!5xw%QNXw`ypS2Z6g;#E<ov_NfEv4$3_9V$|7skr5m%zHJMl%%Te8xnIVH#!JuYp~*P7HEm&5iW2t%<pkK$ZsQaD70pd8?yuqgGxkIW<%8*&6LfKZ(n3DaT5cd(05beGyMC=zL`^=Vr<WEhHZ<SvthDY+&_#^gIO6n)lHDzUG~+`9Cu=h_CTA>BO9LX=f*p*G0UrB3T!D+ckJ0@Vgie^2+Df|o906UtXn1JfB9mZvIM#wy~bDzEigaUVfp+JaZ2*S-sQ4OE2@SEL07)|k#gD@zMCc4QXuc&Fi`21N~yu2;2f4S07yhK00MTou)EeLfqa4s}5e?w^tT;18CsRX$`P?4M6Ge@pG*T}i3lUgTvfdLj?jKxG7;M3C{6Id@HZ<p)xRfx+exs=h({`<g<R4Esj;>C)@En)kj$aU85q#<0eQvFKZ<(d_&?K`<~aR5ZPGJyj#UHIW$5*G^)FYHax|g1mh62J1w`uTe)e-f111#LlgR3GX+>HJkZy6=y6PB8Za#E4j3xi*xvz?b!rQ1Vu@sGC<%p0}7}feJU|N4J{2zR&E<dwI~j&H9E#K__#P#Jt{<-5&5dUN)iMKb97K25I@`x!D(r(<>Vl`C!6BoboYlBq_YSOF6boY)$jv^ocJsj0Gb%mTn`YmLk&=o{n}ss&|d;Jj!yD1;t7AgIBvrM0_`M%wx+|oYs(b3BDHz`x;0y61r>SgYEQZiwM>KKk<tXD!Ew(LYR9IOV=JL6y;UWp!ODn<P$$E=Xy&;l%_>d(2tnxS*#_T1y4QWBGRvzi=bCXSi;S4eKA&%iq%o!2An{W~pB75hphXsx8dyRF97n420}vq-de@od&Xml1{S?ZUs3})w1dCK$0WUtZ;RHVT{sUdhI0zOz2|><ff_>-Ak$j^mB+~}g3xtqK-#5l%g}5voN1MmLps%`nLHIRIb~37A3jeAE3bw5NXff?uExNtYTnhAlw&~Gnzy3mC$IcJ`5P@*+CP`%TqfwP>+Xg@E9Mes|VMfo6BCFpS2%3=c5Y=L4$8eGq9QOZs<#NiTG@*g2nM-N}9p~o~C~z9BQ?iZkorH1suJJs`E+|Y$E-*%#I2#Hi=qVi(1vd|R6yCBE&5M$jedh90J@>8O!%{K{4YeDV5Pr8xKsQF9tQj^uXmaM<$ZBD7DB3^!_Yl(VWo6ktiGw90vNbJBiB$V$tsITXBW$--1i8l!iWX3gZT4(R>ggQE;?3yhY#aQQBal>!YC-EWPv4^<q;zzgx^t=wy6KD_F($JX>4H-+7gA1Yq7&^H-_oU}&hdI6mjwdSuPgNhdg%V*bBBqn&JX#a*Ao>2WQ+iYRKi{x)sfEYhaRjPJVIENl?f-dVAsle_rUr?08pJFeh0)H`8EWW5X1>N`y1qh0bI2v3&{XdEX`iTu(?MGX5~arv5W4(`h&wa^o^~sg>dYWk~?RN!QYM%rc9ScXV4#~z7@RbqWOgzwOjQL%PYmC%H>pfA6Ji-B4hIyES_thnfBb_dLm6JMZ4f_ic12Kg>o{F++>#9%!ZrBxlaPWAkboiB$Hype1@uy_o9TXFmh6AxeF9yXPtsU;CJsr89NlCC^&v)p#&-KIBlv(Wx2(-^j#){!S$POyc!htSC>0!$O~a?aQ&@K6hi+MaFYC&QXVC9qqpzi;XFWCB_;43(e_yOBHMWELaqr^X}R}iJl@4duTVnml>o&Zcuo#E$aJMVlejfWHa6fa@SFk0a!I9W?b~cd0TI~`q;y|7PGd{Q;J1~$UfY0r7QywGf59gc0M$HJG?RAAM~J|O0oTPvN=SSyy1{Jo0(b=5K0NBpU^?mfR%;b04YgFQUn+!nE%j|dNfuvp{p9+gzQB>67~VgPiol8R{E`lh(Ws&=cOg*^u+UZON~EnHQ{P1yA)m)fFCstJQ!yeJv@GwiS9JQUwk+$E3nxZA6YAGOn+62~f(?E68HOUEM5F`xf+kY1EU?HQX{><OeETf<-@;~}lijs83kdY21R5dQZ5|xF<k0nT&5#vQ;q^Q}Y7eK&G-g(OSkQhYlkh?10u-PE`gISq3#$DX<+$f0IO-?pc=D;KzUVO~%%;Slri-sPDmIG3A;VvVJGW$e68dmWi!DVg3o2s`yscPk%@o5FoTUq@=!Gw+8pACC{30UKjAoZbK+epp4D{}hqbe`_%3Y!r6)*&A)K#}u^l!-LQw}5WHUJH15pfJHP{&QW@{SmTwL{_<^3=^d<LC-ME}{HbRkNh3BWh#C?P1m2t)OlVkDPG~J^~eN$@#cmg3BB9*%$W$X(Kkv9+@!amm>K;H<EQXd?O?1RX%}!sjXR%L;(#>(4K?rMC$h<R+ITfxd}gALOO0~!5$op_yatvbnw|Ft#`I1fH{_4iyWV}$(p%BUG7a;csl()RNE|#Ii`GGp3pLtvknj6a~AwHr*19efADB_2pbZ4fu%5^RH6JL0Ouxs0MZUM`2P;d<|W>E&t~q_j9+9gk71;YgGKCh|Lr7!+p{4eTTx#dP9xBASbWTKl;8iJWqS=dbo^v)+x#@~pN=mwOGPNxi%8Wg%^Yp49E6eCmX(vPfODF`D~ojzs0WEv=;Cn=N0U>&IAp0izW_b-)DyX(@(cXz>KM55!^Dlr5ddm^3~}6Acw3M2<mPC7>4z(GxYnI+7y`Fc-_%o_?|@ObSqsT9rd!>b1#t{8Os`8hd@%?iP<g`(a;|jD@eS=@_gF|~z7j?kF+2ZOqRiHFk`;%yGs$}a2P))*nhr@@%zk6h3dP_=PnO|pSp7e-vt8;QS@KD#Zb2{Jw_C^f{fGW<7emYz^(Ti|{xxJ;Fgi{{l(!@p?PFFXu77*hLF&G1>)Pf3YVp<IFVbCRU&2>1O6fcKg!m1fCE8|}@=;f%U%9f9;ov8XOn->-I2+kfNtxrm<cRskJ*O5&oP!kt@iXgbr-#y*7=wgZ6n$xj#8h!eOWimNF1#iXORrEJbdNl3nQ6}szX$PGsBj$mUDGwkhX`O_9t5XCgs5_OQr7W2`O#h$zi=oCnyW#721_zQ?;0?W@4(~u<OYB&fVmV~Z2u}pk*hH2&O5}b32_yl@RNf$Qm%&>@&M7TNeW4(1yBb^M$mFtM&Cn8td!3Qv8bLR>nlKm<Kxm*Rmp5~+hh?!`ZFn-3qa1YSv(h7zY|wu_pi~;?g)6_!bEk`xzW@fTdy@B{Q1owR-H(UAJF-D&(k8)_rq{`Xq*q>6nOCY1<E=VpJ5&iwCyvg$`Mms^Vp5zW;@*9%Jdl#ckoxb6iJG4S8Rbbu`#=VDmEDN^jq2uAOOuRgasu%42G6i%l9bd+(AKZQZTq7?&z&A^CviNqaF(2PE<(3hFW{5VDw99VHGEEILX$Q7rbYFZ@P-hJe~vofUT&o(!_0lcKZJ!1%yM)artq;wAN4r#Wc4n2uUA8EE(J0z<p9b1}6uYZs??`)4Vz)EM<ep=HlKN&F!NrzvUh!AI;kGc&p`!@w@*?5<uJT&oaK@J^J#&t*(hQeh<Q#QPjsZTw%-qZb73>W9@h7Av|YOCE)lw9KLLGoAuT?NH$mgp734M>`&ON%B+y+XVq*2nR(Bu(-5=p>l+aa@oDC+rz<X61j4+W1Z)jk-jPM=g6#D@f*s>TUKuij5ZNSOmaVBTBY?7H68aV=QdvTaY9I3_49~*qAv;q0B*L}@jlFy+H3k_{nb(P8Glp7-Ojkq?*w6EQB0?6$l&i?rugaVXG6T4IH8pl+dv^uoOD_qoEdIclFa_9k1j~{+cxCy2t)}!nG_{fNwtaaO0^doXDWp+rm~_H7N2dZMc<`{Z!*7k&NVODsP{c>{p0Bm{SgO+fGasiFGd+2#DAYKnnJJ2c*T7giy;5`hq?^D$c4LxeQdg#|_peO#>)lzI)@TWLvD<p9Q_EgkAT0dh_terEw1PteZtE}7Czd>>lF}aGex40xsEz}y3h40iF%{V(D6U;p-~50h8^X5f(N>t(OFz(siBS6SUpn7Kd2Bp6lZs0;(7w<;Z{80$j<ykKfy1$Bbd>*cG;R9(m2mS$ETdDJ4!g^nntHKz_UzpnlV*&-%B@iV`MaAOx1jzN?dmM1NESXZJZ8g<ATU`ww628Nx^KW10hl-v{H<$a>#?MI-&K4*t{RDjV+_|xE^>G(45$k(&+`}XvS~TUBD7+Mp?q7jyYniG8gOc1I%hG%glt;gZ_@6Yj$}x!Qq_x4Tsa<=a<NJ?UTyN+c2Q_TFbIn{ZJ?krc!qI*V@9UzZ=SHzbpE>_>^0p(`2iC<CYbI+`VelsnfO1)2M}?VxdT4{d}eI|JF*n4ognsBY~7~kK9cq}3g%6fs^aIg=fHVj3sBUm#A7PW!U$k$Lu&Rq9`&JgIqd!vQ(T3)%FGJN9R3!|!?D9D<1|fO$!Ab6?9Cn@Vc?X3o*|DH7dHr5NZ!;HS4ea-LtZu{!x+KhjIW>x2s)X!zgqxCLQjCg1HP7lPA;!*_;GhD6U;+Frw3!m+#-23aX1iW9C!j3oj?n~wF0tVh_zzqyjscsQ8BiJ7bn5oVYO3tmbp0oKCw@h9pZtmiRsse5CQ#79_V5s0BIj%*X#F24<=zSo*EQTjW&iO?|;LIqH)AvCcH5Y_sk6U(eutDEoe@MInd*aMMeuvalLB9T2t4Mf{y99E0q4Ex-$+a&`OF8Rnn`OgI0xcaf!|2l>E%!i~eK~`vACNbv(g;X;#_pnYJ^A8>?HAB1(-IH%5mgb)ys!&F`zIE33Eh^<#~q0rn5F#OlR>BVB3qKEEMXfR#Bn@LN?)L8K&yM4I(p3|70urT+7m{%Ed=AM};N2~8r1Plm&aB}%Yod6Us}2IR_U(vV7PBdu64xv9v@O#3<>fW(kGhqVM};83;{`i@1f7)8G|F2QYK&8q#%!*Ysmg~dn<VLTC(7@Eh%_E)x+6a$0X=D$ZHj(N?M5|7%qMmEsP7fwuSrUS0DU@E{YE?9`KB)GAANiOdri~7Pt%gB%scsXimV+w>$FoCclB;gca7Y9g>=f5D&07~TfQVD#6__j)4d0|3PM}ZTyuqC{Au&S>jv%OJgHHFn`7V;|hl$M(_bmPezLL_Og(Xfh_rGM`6l8{=4NT?T$@t)6|$Mko!^u2iceQ`M!D(xiMq+v17XzJ45!CNCF*P>ygGf9%CVYvE(NjN|$j)rF(2bIW=ox~p@b46ls_P!H$*BI)ocp;5avU+w^q8))U8lX0DWtnQj(Mwh~`e882rE3x4vvAgg8ijU?TkT42l8*d>r``BXQaBbqf&D-uuSmy%(=Sd-rL{!CuqFn&EP4}OIeOO<TVv{X`go=Tcffv^%N?aSzA1&tPLEGda9dfj^Q*+azb%5|Ob*v~a!=}7@nV?lumM>ZfOLwK!1E_T$8tP_M*6Su3@!Y1V9AX>YBh;{4j{`POi?@_V&aN0Zw0j8`Nf&mrf%@VN^jh>;^p?#p5&xDRLueXS_eEPV&;F=g+0S(XSpf9lKK^z4LldC?cG-+k7hH9Maho9p0-5fL5kZqkkskMNC)PM4C;IUgz<6oQW%T?judHDI-t^R#G{B8TJv&a!EG|yMp4x*zSIRve<v&Ao0tFrRxR<JvN9TWkP1P50gJ;|jV8dDI)YN~6K(n#UawGbuusiuP|K{J^{Ol*$Rv1m_yQGnnIFCT)A~4tA}u`6ijyw5zbIf7)B}?DNJze{PrTi#2T>q)yA8-bDeAn)kd>&g4L54F!dsmkIwGe~{|}<l3G)U#z??TYUTR+$021_>^Z;L?8C`HG-oA1c#2(ww0*$+8>kTbj2g2`1WBY;ti`_Yck9q0=cw9y2gy3P*pZ9(n+@(|HqKZTH^H{yALlQ;-VKeG&7ZzfF?DoUQ5^1%PDpnxVX>&xL{N*{i4!5%Q@TSwf-^$$IFrg}7_&Gd+Q7ZlYaGAzF$~5*i(<oT7xM_(T`Zc?SQ;S72K__g;7l&_hZklngfzTdP=f|%Ac#}A#H#VAD5hx2GmxlKjH2IE&cz3*1QL!Kg{B3?w=AN{yD~KhNwAFe&T=P4?jKU84i8+P`28Z1!Zx4gbe4%>c#{KA>nu|dAHGig_gZSwZ_t`+5+TJE=>Y1VvbRxsN)js4yOOTPP8?usLct?b1y(&Th^kzFn*OO^g7rv4)6017<)``&5nA+c8+xdAZo^}wK`p6$~D9ZMbYMk2xHB?xbleh&L8%J#kw=wzpg>;M;4L#J9?r#}(HzX@06KkO|El_kbv2GzRw{6iiB?F{WzLY)XoHNAd*Ccyt0wE(mv`b}bMNz3dNL3MxTg$?MVboNaPvZs=d#I>xyHO_a8M<pf<aWK9BF7OLy^LC=H&*<PSs4{2nBwjmF2w0)4EK+BU}u1e<Ksl~$%@jT`_3@&6r}z<x1-ZV0mmW)_7px4GN_F#T7xfn!poxldeo!7jJ!H%TxR%wo>hzk3=Cwjn$FvMUWbrHs~+s4lf5aqKg$sBO;<1GLokUWm~l%0qpdZO?zpB_MnjdNyi@EJ0Y`mctm7FmXJBcM&vn5-{(b#~^kV!K_QXt>5>39I^f?i=D25W?@>_MSt}G%JZa2bI`#@<w2ow45c~Zq^b2MGA3*U$#ON%#ZII;%j16uL^2k3c%PpKPIU(fqS+KX=9qTZpjrYb2xfda1&c*^U)a4Z5uh$H>~0pWY<y3hRX82uwAG55rUv!QRjk;5omy8vWHk3l=rS(NSLVREGt<@Mb_w0{@{aD#Z9&O^9~lZgq9`YhJVi69g(L7$cCib?d)IQZ#$qokMRZIslh$r(KG96ugaG@5o3-KgONoSo%rndzoYAP<l0AH`cVKoGel|G6V^45|6Ie-;-c!gNh?&~PTD!TWkuvvVE9?igjzm0h_CG8yNCG$j-rJ}C}b0q`)a!lLCvVUSsbCg_=9vPEKalG+j2eDm^GUzd6`EqO>z897mume4<MiZX$DlrWv4Dkl}{Q^svTQ=tJ65bP8DbfN7rD*-koJfr82^vykI<942~g^*@AE=>R;tKpzib@_l?ogV4%kmr)l&v{W%S?x_~TrP+H#1t7d>l`rJPyEL27#@%(7NNF1PCBC(sFLOVl~{GYgG5&uvXT#-1&rLZ;~HrQQv7PeNeB@Y7Y8~G5gusX)SfO9D1J<#EuSBHzFUl!%fBBL5Izf({z$#YdAJJZI;q=fC&#Yb$S2+CO*{T)#@#4J5lCL+t1r~ZNvnO}#>zjbV9>wvxCw@r`z$l$sGonna9yQJA|O>ZA{C)~DgRHgRt1>%X8T9zJ<4-2>YJ`VjZtuEWaU(%A%BtIlhRXjg@po2HUQD{68Bs~YW!6HD>I-BK#tLI#<?p;h}V-Wr!OjCO`O~IPG9f$r=+h+fT6K-y1IW2QN7}AWWgsJ$FyrU%YC9^`&D^Z#*{0~%EkM3$$sPj91Q&VCI#Tw1T-!^OWo9e(5o)C-$b|?t)jzok5tCW7F!@3plJGAXNl!;vB9@+Y(jj`VX@01_OFnitN-{;E%4O3<<A;ck*i`wbeReU*-teOUnBSi9q}0S6ST+-3Srgq5-x5}pS&Ui6m$&h<N^v}P|*Oy6Aw&)JrT4<{Gb88z#?Wg4_n?q6)WEwqItVBMHHhP4~lNZLx-g))BX2Su;yA;Ty#>Vr_|%VBygt4N~*~@sUTDE!KJcSCnXq?lZQ7+$2cBag7I8RnDmev9VT<yh>VQoXBE;lp+9v<Te>bW;B75n7O|Y6hih6(KE^r9=4_Zhxot=t5jn~ze^%J1T2p&LtWEpvPfi?^fKv@ph-=6H9s-Q|d#r^0$7`7v^C2Uu0sLJ%v5b$>m)+p_#6c+FmXLOqJM@6yI}1T*u`ZaUgCr57Dx#gWMWlrI(vQq*IhfCj;=feY7xUfdFI%|+JU~-o3GRduAUB-&y3I7e{^u@6(H>PvFd*9Ku{4*>EXM<$kh22+_>0=;KAAt<I4Uyp;?ES|`Mrl;qJ262&2*mz%!%p8E<9u+UEF=cj62^U#L^3f20qR3MSNIN+wX{l-%E_lLlnMFzo+|iu%NX+q-OsrPJ9~&yOURSNAX-OmZX7V-8y3rdxt=QHhO87GeGrNBL)12BzZb8@`Bg*6AT4k5LAbXpi^w76XT8=_i}Y*>&LQn(eqqg7N#@0CILxH{z=Q&Yj4q#e?rC7pU9+V7H@C#2P@x7`63GAwPize%?}95Dyi+k`r#H{ru&B*AK!k?H%6%}Q)Bfa@(ea6Yw*`w!eE&nW!@|Kyi&+?T8(F~OC!<?odx97wbY^=@-PZ#1(Pp2TWY&4TV?DV5v>DoZYa3hm?S(z)Tg+&aOAXjl@dsx+a9?|q151b%{vy_%NHaAceC2VS8M1plx0)QHFqmf>h8a7{74H=!9fL@_xI6vcGjHXB%r7*chGN+^T;ev&g~L~^$wLvgX)>K&I6);k<SR!KI7n_1tX7twG{B2A9Z@^3^jYN%IItRc+yf#(gea*g*JfYQs>h{gvnMIe|Ew6BF6_q*2S$N4caCdbs6H(c|=J`UgVwYg*?VeS5gR71+YV}-IBG1Qg}+Hfpy>1l7q$z%>aT~f&_ZYK0P<w)PKNwk%x_^T8H2%|5Ju#A>WrKP70IznMZSLEj4FOTBj6;X_+f}JnBh*i?0~)4<KDh0jPZ@*es+kO*9#F7^z3z2ZRfK#~&&VT9+i*{B&ySr;)Flw9+E)k&M@RIVf)WbC$KI2}=Vwc4bj16~2lFHq4Gm)8A|g7NV7cZ)5NlrcQ|gfLtlZxgk|c)<#PH8H#BEOz898iO!~Yy%B4iJN5U9&P4uZ2kP7e<P_9L%xA5o4|^fWS>ba*_K~23GJ%`BD$2|Z;nQSfkYl)h3e!`))XVP2<Xs1OBPCOHN3(`gcTN#0D)gZ6toPf)1<NWs`l?I)0CN@%^xbeg_sry^tH%VMme)uk@<0V)fotI*>9jn039QRqta(R0QV!D)$kHIF#oBJoZ-fuhzR3;942(B{Xq6h96*3qD!hH(60TnE}B($V^a;FeRPue17T;26Ci6yTjRQ=r11wr|Ju~efINMg9P`;N1dOqQLZ*^9(mB*vO8Nj{<xm#pWCjMEK>m>O%8VjN-Vm@rTviE(3&_B{st!M_w9)Mz2pxZf&^$Xw-Kt9}Q=9#1h(+hwKAnn{#+MShgpB@c{P|E%axvjQ_4R|$%JG0HpX0-+fh?b-}VL-R?4utGLjZi_Ibm&}VScTsnOMyEd2(o2S{&b;xMg9?kfUQC0_nU<@zFeBTJs^+p){VJv&0mux9ESVHO^<rz4MplHI*NG$1v;K@w^gQZ8G_Xv~!r3cL_nvF6_C*1kK$^GIHY@7U_Qq;4OrmydDVk=t7Wh=SNep_`#m}tE3^4TI1;>)7_lEH_wUZ_OZ9T76YsY~n&hoIkv78n}zMmUTS6k*O6(JzfMW<8LsFn@$1?s-k{e^tPrRZcg1Xx5C2)IV0rr1g^ogl7_5b9iEjR&-+BF1laTD4J_079ELR<2+hmm{&w5If8^_G#xO`{eQZT?9ay3++P5z3~v1G}El&aX=(G3V1621q<#LgOLi%21HhroLl(zi4MPD{)zbjV1vR4EGJq;OaufEr9kg}Y%&$=xQ=NekT5R>yg^9!^;fA73Wr$`GP?|R3?86;{{s9Z<~ZapnB6$GGP50*H+)}CASJ<O1M6=~3_cQ7L;&mUzavGpsRbkk6&h9D#wIk-e-uJbf?(V*cB=nrVCO-KsU88o(;SgM1NuXA;_z-SgFPvG{gfC5=eHdBIj?D-pW3=x#p<+`GgJ>rF2LZhNjX=kT$I`%bqDV*c8FwIj;1SSh*{GB)u^1V-=p{JAs>JH3Av9=d5M5`IR9*-9(iVXR2cOm7CDyIU+3DLkFXAFwBS((`i1ZF08@Wswc^(suj35bBY=k`Z-ei7=;BD9KS_L{Ng_xXHHk^k8yn#rAOIOf(s+9>yhkY!4SvVp3{bqP3cn3e!r+HLcZOEgnF~@JDIW?J02}FXeIsAB(=tZ&;kiqPqDahYG@i{OTLHuIG)eWY1b(|$(Z|Vvu)M`i$Jjh+kQcS;HJ?kzEsP`XKj9g^te#TnLJ=&wmBpU&*$cRfI66U}gR}t($%zJEw0`m9bs-Yi(*vuo#P8{BU=wSr-a4oG5`@d1!86YdmRC#9lrEN*DG-+70g#|@O|s@@R~-2*EW@O*i@48iQA=I)Q&oB%^N~I_{{gjAiwt)l>U)7zu`s&S@mBZsfZ52C<=~DVk>3<~7P-eJo7mqWd87tF)#iojjfLx2<OgVMHP=1%%tcGK2CFr`I;YCOkE^0nMwt*Al9ZK>N5xv_@?sC=BZ#o9^WkYGRTIEyS4bRPZn-Pk^E!efOtC)G`M>rg1EKy*DZwgHD>$!(CXvo0{^h~C0bD?N(B-vrdQfFT;vPjhWdW0<<@h+#UII9l)&Kt$MP3)OFHNnE{HNiQ;;kYnFNoiNUCDx46Y$1U;~D2j30Zm-IwY;fBY4Z;P~5XMYym%yl3DLcck$$%?*l+09sjDM+GZD&%}nQ;Z3#&)fj<wL<4HD+Rin`k>z7B=eQ5|%*~bLF4|3`5KmKpkFnwNi1zL=oW6c^fVAxD>PpIiymgg@VZ+z@viD@R3qg|{VhGLNF8k|yLg^dN{HaA9ZySwE)G{@e5?Z#GMV}la1-?UGycxls~FF8F<i-e(-0pA`BhLP%4;Bd19cHJ-KyceDtV15Qkl&zMyzKsOg3K{LtKx=5iA8{3fy=cstMfOmXJiH3WF2~x6Emb$a_{WxaiBI;J?+=z=+}9M?F(o`bI4utOWMsKfbb%gq5HJr049cVk9`-%EJ~hr{Z0>tGx3aq4kti4BvS*5|)*kzL&iBTWdCEu0KnX2{G927?3g3L<F0s5za)R6{NzeK8v90q(e0opI<CIkAaoyYHQMxcV7ZjC6hM2KExF#|#ms%gjgtbeh**F5IwddQgzg6x6G+Q~kufWtMfe7(mPM{rRr{i{t&D-5+efcX1-vVwIl4U!1Kxz4<gKx|ZAZZmOta|eSn!(bpSUy;mjB+rkCXet#)qSnVTj<lYF*w-|k>k&5gP^wv9($Rm?*Bh<5!hY#X!Ta9i4G?dbCFQU*L7XpUDB3vKWC|k=^_Gx?<4Kwp_Tk=gbD|@F*tUOFg_H+aT_?s|M^rwFY#O^R(xK5m0?cmwWORHKWilabnx>J>QuMn0UcYw;9!nQx>t|+Sy#a<0V=nM#pcq}>VmqzXF?$yDX$<W;D+Z?e5sJ|)P)k!V&U=x5*CoHgQ9j8GyR;IsT)cWdPWpAyjL2eEHd#paN9(0d$U82U+~VUXGN11m_F>3$3>*IN&_=%S~fCDf6)t!wQ+i5+{{CMeVVG2GrT9%*|8?PYzu;_DS^`S`{C9b5^DPZ$CXkcX$eR%rlCZ;*xvi?rS#OeGUa4k|I%9X<6!6jbuZYhb1HW43=CGiy?GPDty)k|mY>=nZgv`8)EAziBGT<3Cz>eC9IUo*#*~^4e1yF1>CwKqj}QpgFyC}3j^v+QAmki0uK60}<}D`NzqEszRD2W`22$)km6EXDeJ6iST{{$Vz?*VS3o_MwDU<^_O=sXDFYsCS^bZ(DI!DW-PLVufg5_4kb@Rc8wLSPiRkF(tdDSV4waAGhwgUmX*!mbYjP`hv&lT5p#c!KY&mr6rQ4-!=cwamgW4%l?1+E?nXWWMzu><xREE{el0t|wfb(iFSIOBkE@sA6ruXpDQXki{z@euN=IQ|jrckj6SFbzVnfrCmE$XIcwfF$!P<`SL*C@!2ZL+Q$yJSOjk$z9J07TUhTOZF*y3fTL$;CT)AiT%w~Y5$aEUpc#OMFN{ZHgdZ~rUe!6*xeL9cfZw>?@r5s%Y-4AMLYOWRcGXt+3DsFCQ26BWXMib)MY#smvfnhsr7+amuvMd3CZ1-;dNO7I2t8B7=q-}g6cbGHLqn#Jv60HY!Ex!Fmy^6RPI&W9Vq;RGF7o#p%cD3%hL|@?U8iw%reMbJ=IW8zzM@m#cQcaJsbpju@?0S1j@<%YJGAAMI$}U?`F(_vz0ztu&1C0;|yM#)8E9=23&pPMCNRxek$*0L?U<oThE=3_yRorzWu;v7+O`oT!HK%fw%#spw`i%RZN_66%|?4o0mY4Iq$Lu{RQcFaqErt=^#U6woe;iR;*a2F?Wm9+q^`1^IPamz)NOe344->uN3m=xD%v<710>W>5$lfaJ-Jq4XM#SjiP`U%}?mTRj1=hzPL$>q#g4GuE;V)3vdugQsfw;QWYiYHr2{EH4fm^%Ws8A3O(%IOa@V#9p>f&y`h7Osk@$2wu`?$us|ssU&*PM2$2>;^DJP0%7f_V5ZrErhtKCl+qae0NL3uiD#Brz;6>j9lSO{Mqhd%mWOHqwdakJ7JN%*#E!z5eCxc4F7T#6qdD0{4s^}Zue{w?=QI<%izygO2*xP1-vctFj_gNNV0(!zqw~#nwSl3%QP<~ET>GXqX>nRz8gTk@vhG^#-^#o>G_uq+fWq~q@0|)dOaq%zXaNQuAj|k6cL~L17Enyoa6Y4WlkcH@wcB<C25n$v%8uZwpaFbxW9QQ+t4?*cczxCS9JB6hhWvZDCkAqR3=CU$d2eTQ#!&lO6dK}|67s&{P8`61v*=5QTN`@T(Q3=PIgkX%ygCG5ywn}S+Xptrbf*nZoJU%FYyJJj0r=qPv8SM2Hc4lZ>H+9=R%WO;=RJ=x|<B;SPRC-C&Xr15CPXUCY?cGaStQZBt3eCs9Ie@2D(`ns(!-&TEbw=*AyQvT4+8(lR<_A?;DqA8glXHAVj`V3~;URY-3xO@Si;K)@2H7O7w3(#V2{dOU>eo6X$bMt!7f{Q;mn#3ChQHW{Sv{wjblorF9pcMaF8)L6x+QO1|LIE}6q(E2k?~|+YnV`R^PUn8gK5*6Vro6xX4arA(kA!;=~CJuVo#XxrRX*EFftB<<gSm~gaiM+EP>+fJ`x%Hs84c(w+r*pS+Z;{!4~cO1W6nx+Rzz7^ks03QIH+`uGhhFi(kkfVIoTu*fSejl(T6gVQ5mwr9BrINv-y}AAVgYmHFL(sDYqLcfYd<j3JiFmV_D*f>N{K;Rz%6CBI_F7!~fSX6rQKVPlWn5PnmM8%>5Nz+o9vckB>n;ZI!-Wb`_6H4f#oXD=yFT=bF6?tiYM1(vxl5!<Y;elp<IfZ3dZGDnmfc?lCa_Te9lBis%ke)+4rNWV$~&S<wQ;z)!5cFQ8wE1;`*)R<n#N2N??;@6@Q>_>W-#JC#D({sQJ6jmdassl8y<Y(^fRdRg5#;Qf<^NuUYOF2dlC;+GO@`&%h!2p_C{9#Gq;{BHaeQZi+7hCy_40&vNoQ_#dP?(HJe!w!`5P21Y;mZn7t}uoNu*K$PCNMaPJ|;q$Pgh7iRVGb+x$}h9vrmnq4MsvdNJ<G?8*x1XfOGe6qwj~npKy%u*2hxe&j+tuuNON<{Wsc%86=HWK7m0@j=cb~i8VT=>mC~YvD@?4Hw(oue1%92gb^MtNa6q(0~5e!5aWT`qoNBuQ3%-@r+idY=)q)8=uqq;q9=sn#prssEp|1=p7HEAQcfb`a?jNn1wqq3n^>0WfSMphUJB|qj)=Ve%8=R$_NGPm=1894ipQ{e_0CTdQ8}Zu+{^ATMH0!~99%>pdjqw>*BUj`1-N$gr(1H9>Qg8c377(i5|61(iTF`0CmUb642{qD9{ldVag3mDK$Xy;Yb`F1*uo)kuL$0y0ZSXczo16?7^2FW!z;mzo7M-$y}i)s(WnE4_~BJ9Hr_Zk@0ehwz_`=8%r1I<xS64`*2Pj-BWuf%VGIGZ@%I2Zs^Nb)Y%v_v0qi&|1{>xW(vufQqj<kOkRU{Jn)%#WuudLIL%SZX6xU8BCKZ#-rj`w%xG{O@eP53f^nY^)^HWGc=XB;@Ia1=yvH*e{+;pERKHwwu1GHejO9~G^q8qWNO-i>(XOYN8-P?mRKWEkzLHDIMhg@x!N%z43yt)}{riffaP8b6&{92~pv9*ed0C}isPB4Zn6)gqD?6yCf7fYTn`F7{wOJ!)qI(T`|r&x{jLvTo;(_4q>hFUGCsXQl4CbWd(wgr-?F-S2VP1kTQ<dFuTKS8FA9&YFNC#Fi|A{uTO|3|6`nvyZnsVt{!(+ACa4%*om4d_Hf^Sq)&<fn>rAgh;Ix!^K$lOd$UJXf(}CyUBLcEx%!jukiiCE^s5Y@Ldh)e`?HGw0*bQmHI&9*{7A-TC>rzHhf@w27jMV<15e-SJ@#QsCe_5)ySE@W7!g*@{J-M!T4cI3{;V_qcD;bZ||C_#&TMytF}+_FEGu*u6(p_OU&P$?9v=HGRer4taBY%dzJu9t;8wYXtJd&wmBII%?(*a##)HT2*qX8-bnIoig8%j>+v6IC@7;L-`{Uu=0tTALnXAqbC|M5?H5^^;E7+$|B|K)3s=)Hd%iUpz2X@4ES93;EwUDCJ_*RDWHUXdRtLx%3*qH_!;j(@aY&9%8A)6^#Y80+vz%e^>iP25KY-`DhMB=kA`3bZMhfHkGLUpa$E$a<K6E87DSj0Yf%4>VJShz=n#l2-Egc<0cw<F6h~-(L*q1q)cmlYB3QK@5OM(<<;erHwpbr2<0iqKXk*^lbz(Yj&^nB*(wa^=>YHB4s!VOgZA2BW`M2J%KSKT#4xmJ&R10CbZy$%TK~wTTZ|-V`Fcag&Vz?fGR0S9Zj(DW>s8|zcfXI^va8z<VGmBRz@}!IHD3@<x27y^eespgTL_-d78?jt1200P{+)IcKM;6>JJg0M6Qq&<1bH(M(PjJAu;Ub2<@41Wtb(FdhY*>vUHtEev!ZM=HMN4Ip%CHT3#PgPAIPoWvK`{s)jwyFNw_XKaI)FGeor$?nncoo!H7k-iT(7!;{-F^o0~5mXfg?eDSou)-<^AwU#qaQAM|q`Q>HSbE7I-O&$=O>FWex40;t|he((4zoj!d%<Y&$50IXGiW>gJ~g$)w3i^R#U3gf}Hbc+3F~xF+EUjBw=X)RAi`ADxA>M34Y=?NB4=&I1$-zY9kp7zJLWGB!Ag3s9Wl=WLY%h6oB0^{55#7DJRlCxZWuw3Hy8G`h#nE+~Qknq_4;dIC9O4(1uGJBoCkY=jpDn?+-IE`N)rSR?yzDjV6U<TjYX5`=KuiMLC};Kk0W4I~dopR2;n0T*&o3t12&7H1;B%5UjvTPtX6mv4y=Hcw6%Cu9G~gaNcqan7TXs|q?7{Xdk42!nNLXwt81IE*|Bbt!MCYHe=ZPZC~<r$qUM8D1bO1TaedLLqz%$OJnQtr_kbsQMQk0dgWyFSj*U1c5C2d#Of3f6)$Xxb25A7vqO^yb>_5=bHR+c845=uCblZ%pO6Bv(=Mh96t7Dr-srUd*kBXHx3$#4blLo8Xh@a_8n2qj-w554P$bhqwAHclkhPn1P0Yx67?uX#bck{t$$?}ev1Qi_Ms}%X&fUH1z6<wPRV7c+nw5`0$M*TP>vxa3kbC1fRiY-SwLO0HFc9)$;elI4B52IWEZ*0D_qs;93Yt-o4<)eP{Rj5RQ?$-e@h$@S?eN=Ifsi~ELKy05&hF2${FICFoZG<Y8hZYnm12=Lpra0Emqk}z{;!2D_ZSE(>gz4MIPfdr?%2~E||9#1A84n#~F*KR>e9Z{iB7yH2^}H@Id4hZQL!zk2FWpFrU?VA}Uom{)NGfw+&fwgc-vI(@{TG9T%ZAuxbOWtsrJ)?SK?#*s%2aCtM}ynn?qIB~inVv(c5pi?*D$)3a|T3@4x*S5ei0Ma&s977HGvvEyT2XjAlzk;-=*{=L~yV=B+}2*ZE8?1r6`;#qW+8eLmLoiV_Pc|p8MYX&_`cguXbn{o!3-L|GFa{HqcAWZ({2i4GRtPpR)k3TZTzaIiOV@IJVBuT-PjVlywQHt&Ycbgk>`_ZYp+VDT)T>|TW?6gwHtaSs*4$5>h%VwX*)Ln}JUc8Rs<XW<$e}&Fv4>@Vq?qKy}QHQxeFbeMtmRob(eC`I2SwfTm2JA34;t*5MKn*Wgmdr3BZ2G6rs6^r1EYNhPzakMPJJbD#?WM(Fs8|3VlCAIy$eGdHD@oGy;>Ezwb9*jh)9T>)b3Q$FTf>Rc&TD-21xw2@Kr9t$o;hG+3U9fON^hO)lq+d!n+q@7_(u+Ajm$qD*%PM;8vlnnH31m1iob%FvEFW6v-hYbZ1*jY1Y7uDa^bO?3*_zoxDFK9q{+27_#xRrL2~C2<RZ;-Ulu}O$#}$L+3bmBriBRM)uoLS=7tT&^RQaDNN5QdGHf-r$J90BijYKg!G?jT5Ht2H%!3s>gqki8tw6yH%++gV|5pr?Wt$vV=#OC4Tqs>_dmrG<FQW<bjm?>?y4N?y6NJL$X*!TA>2AZIzBh;!y--s21*4L&!4=>#?&u!KmU0kl95&-gn*a%=J=6d3bE#6!nS6Mc!|a8G-S}0T)rdJ^zBAH*{9ASAKpz+0H#_9^Ws^pi_1GhN$`DeZyQMOQ9W!xX*V#}^n`#(=)D?=$vIiGTj&)j;=fYEX)tcEWh^sDlMV_W@8Q)85W1T^;$p`J8&x0Jk0n_BCHGUcnPf1z?n$MbMfgA737DWuhfy(3Bph!e|^8(~WgmbQXsb7*ZlDWGxi-r*A4aNb^s&^(bvkWRGR!bbWa=?^hH>hv~g7FuiwixzU0Mb)wsE-s`#Kjiq7-I`Kv7nU)M6Zr7k06DrWDIl^;mS$cP`yaPaeBIvPmTau`79@712Ury-b=aYM$8(;c|b?XBcl%Ckiukv(n1{YAUo8C)u@`FwKp4WLYW2-rF$1cN@tEf)xW&yi77@py4v?QXYz;~CKTUVlJ|_;%j(iIN_(utwx~%_K92Ax;+;D-@}uPmV-c=3KLp-7Ix8EZsMu+E==}!K7$rPxg^F}TL)4gRR|PsEoQCH(YLQsXF{LUlWDXu$_JZFUkmJ`v6Da5bgKb?jiF4Y_A+#045Ibb#^67(c$Q|+yij&Wq+*6=AWB>$<7@!1)VeELu%)!M(`m)JU;N$PAz5;);S1z6#J<3jzSY-J#bp6Dzk6-nz>g?uW__tHB%j+4O(q>^_1JUio&cqnNhQUWS->~7R*uh<F5yHW}Y6k^Tlqg~WqppF1_%9Ch0Syum0YlIU6#}D}nF=oBLXMBZz0{<YDgM`hG9KCC2x3qNb_2)qOZ$dNCirRsJrUs=Z!JWWs>R)VWvc&|uqVE(eV#UdLuHn?U1P(W*w5Q7+SJWciyBmF*S9gwwy_G#(mqtFg2t<&a-v;+RFvgY!c4!lUcJsHkshD$5GMgJQ;!$VF|@tsSKnRlSERs~Vs;*iEY2W&X87(K>RL8CX%R=Dr*>}I)|DfCb~^6jaDelnvLpE8Lu-G4kC8Wu^+1-9atwCS!~rHS-kiV}PR=Wc401URX02}^AbVw4q}W2#1N2!Gx5fev(<uv|g|;rw>B!dIx(y=r5PxBUDQubEG!pvWBW`1l-R{(ge-@poyMsAbC%-ge^NO9q{GWWX%T|VIk~PX^{UvFw;EyiW6#ePFM7h{X?*=-F)L0p_=qtN~T6}Q!pCQ&0wRXUxYWA4aF3K1*GR=+xgc7C)JM<G#sOy!%lrG}JnYTS~E|{zf6$=U=7$7ZIj+}zhI0M~JjD}60F9{aC)-Qz63(A-Vw@5bHS&d?g-E|Wj_+Vg+`VSlx^u#I0hSLoa#B?ov1Z3zor~rnEuN&O-IEf*?axbVJxD8O!lby0S`b~sKN;HH0ZZWuD0OEe>t8b;jCEXbOP=Z@M_`-?m_c#MKHJJtvyyG^#Jq?2aJGl>H9HM$gPJfk&NHngu^{tooh;$F%jR*z@?MbK_&_M*GF&6TV%ROpo6~l6wE0pW=>1IqalMvLyCejtW_>+g}IM*73sXJRc_z>B*t}vZqBVu5-&3v?^LMx_Txd3^Pz);{FN#BSbi;lmV*I+IuQt|JORS&+OkL_FFSK;P^^52m|lB1nbVYN~afrZmCdH(o>Dn*99NG`tw_{1@OR*|R?ysq)G8)6wiD>3d6<S5Q%BjLlsrL_GUw)LB{Iu@SRjjOV(P|1yS8lQT;k9}RUc*F?48DosNevTGQ39vXf(nn`T+W(k$Z=KCdRds-+y&ID7lv(A_Ena#mb9MFJvF9uxOWc}FW5y{=lD0QtkrU$D-PVSCQ_NRCr;6*WPN76E)?D-Z1EhGbDn>m}ed1)8zs*4?l0>i9XWoVUD@-%9nX<>R|L>w*@;sl8&dvYyc8>2<UTop9c+Y_yS(p?al@<0G`lC?*zD1hG3rn|zXC%*2!Th`g)TdMIxkY6Qm0{QQ2dzuUUPO@c9mt~iE8`0uk5mu}^BdB3L}nJql-{6NA`91~pUB8k>Yw9m5}C2$o^lVio*e83v{>07va;O?`pc6{MTe1Q0#Op_mgjs{lZf6&#I85mvlmHmies29n9bnqptCfNr_^m_f8zcaI;A9bwmh^(XHyU?#@J}3Ei%HCIsqPyZ`K|rwdE(WFpf@Ip4Nnq9pGR;+eXWIHlPs^t=k%vwm%@ZlWvfJ4LC@X?)GSEHhyCl!;Zt9lUfNeOI%V==Ckq(6VX))ovg!^2bo9O8~sI*2?7E}VEHN&&%4<d(S<r2CH9-HjSx~cY_O?AdGx;QsH1bF09;^f4%D7m_Aj6-nBS~VYdwLfnN$9Y6VfglUg57Xwbi&-;Z@{p`&!YdYbbKcP<Fd`7i1&jF<5}}ut*Y}`vE9)dMyykoVtmRtx57;o46twfx^f7MN1F#9Rsn@b1k`HQ$dofpzj{$gM91>%9BkD?uJa#S{bn^2{U_C#Ev*ck7!P7oz7`@$qWWX$_=O_83r|5t@oJ)Qr=+o=w@Wle=D2HyzIZqTc;O;GA2utA;-u?(4ht|R$?Enzwt|E<)L`$YEvJ<=jRIhpVBNI2)m{b`FEyTU_!<`6Q^srPM|x_i(A+m?p$8!W3QlYIPFT@l>VRWz%B^Ek{I|!g;c;IZpjDEm-D+rD8p;uo#~Ld%wIy43LN6xC}joO82C>2i>fQ=v-TVS#N>QVhR{RWcs#DsDzXZV|L2?lN30|VDm0&;480NV2wAl}I=qnwV9R)YE`JF9mi6i~C;>09@Zn3%Rb3V61d#1>J%w-z-7XqqdI~0Yhz~H|o$oXjL5D8#C+NVn8LKN~GuH3CtUkX_hwVfABCZId+k<0U&>6(FV@5Ej_nKr8_(c8JyE<9g9R3~p75%6cfm&{Z3N{GA-#^8e4o8r<3p0Meq|1b2Qhs097};x^5uq@Ou*qlw^5~QDsoV*>VxJm%k~A!;-(XWinu{yZrzb|2*$1WS%N7XN+I<LzO^8ZbX#c6Bib5h^Q(LZ>Y;~$jFM6y|*O`PyB+lFM^kzMNA6$bm#(o8>{nltY+w)DsGUS2vLV~A;&%=eo%6vP5sa2DP6+7g8KZdY$2ZB2C2T8P8QfV=!h|&@I`8M<!k6^(OiYb=)H!<_%!t`EW@*02=^g;#wv2R%2#fMUry@#3*RWTm7pacue(`bz~k4)k`RDGDR>d00=45BlGVgYHPb^bL*TDfc78u>p>MxQ45H^7h%c4oeIqv}_c;%wCaBEiV<hQdsQTK~ScMi;YB#VKqXQ16yTNGOeEnhn48E2D0f-DZR=Zf4>u3?Jq-gK6;{_E+iS6dx`+v)<gy`fgO2jci-zKZhsT9r#;+g7@s)P_+dKs{#nCUI2T4O+)J1t+noRCrQ{ad5Db<0u$OHJMHX$Qct6BRo&WE8`Onyq6@7eHz=HZ;hRxPK|D>*5j#(g7^~Dd(52bEAOMdIpkE7#Ya}fR=H9I7&=|^J20W)ZGggDzJ?C>AlrFxc>z`ztJI(`1+w5F4NahE4jYdo*8wTY_HLdjm-#};}&Mtv7%^j#z$Nh+pPYgf7>CPX5WOq_UKug%xvU@oq`cp?#>W??J>b}xq*$I!b-MCh=*7bm(Xf)kK_k1B_1%^m7Ga)nUAI}=`m*y7C9JEyu5<u!-54`~%f1-ndQHl%Qm@8eq3L>@mQ@5l4@rDb8%_zWIE>>FOOh0P_F88%-v0zKVYPO_z9@toDXSGkAaOx4znT*hu1_}`a_Q!;}YrLk-_}%F@E7tZYwc4qMd~Lu)%)YjZYa-olqH8cD?P!T_T8XKb%b#k&jCige4hyO{grA5?^<<wqO6ps`w;sd!$l9~LdXB7C#$S_J^i5WCpQI{V6B+p_7pYU=gbwv49N5YK(roj5z?!!%2vfl*3)vzSk=HWWUKOwneXA&<O=YCO6gb7;GMDYI`-H_U*<))Cb9(SiYH3X5+0RN~OvK5JsAc6G?`bc)|6hUF!aH1H1V!cnd8}qyKM?o@(2@H6GMvdnFNT%o@H8wKT`9lsDgr7HgPKQ}&8JbFppc3Vt!||1>c%`WC{OA|#N7rDV)F1_>zpXb`hgq_(z*-6zlnMXR%_*<#gYu<ECK=BxCO+U=OalW_7=^oE>j`oNaz-0_uHhe$#Z%r{UE!Rv?U3Y7F9`<&7SbJUW^U4)@|Yq^Cf2Em1wt%v??ei{|PU_;4Sg}hmloAY+8d?J5E7pQx#oUnq&%EL{HkP?slcc^RU<i**IlFID)ldn&hCmFi`BgmkH;gU>YC#31-w3lR~4KR5c>@BO?G)C^NLJ8M^q5QdeGB<wI!_JJ8*(B+)oWEjUAe92qtwbM{qPbG{6ZL5U`z1IaR`B10rttE#B@%qdMcrP-Vu)-Mwe{7n9%WR^5pz!IhX+Ilay-%OY_^hc%Q<_c!?u%<f!9IpCOM@bR@qIpeSSd!<cKXN(dca>!(1gtmYbyQ<!IlF(LKItVaDNcQ;gwP6HjWhwslBUyK%}M`d(s;Y84YWTm$8N#8ja1MLdWDKWk!*rO*C`_kj6~^WACen}us~I*fI;4+L98r4{yRsHi1Ui(H6*kh&=6kFK~5_q#^V&Q&KcdZQa2ePcB6C1Ru&^N=$eJdM4HPqAeQseYa=7Nn!MXGFiWPxz=RXHZ`O}+8~}Xf971|>g{5*I4Mb+??6t6=6It+AI)%i2yz3abx>o{CF^J)yc(Qmd^#q>tTo|jxnC_jxxya)fAHdu%)!dx$_S4idRK5ky6r`+6z|0KAPV#=1f>X9Hc82b)@3m-{k=_7BDPB5O5JbzJ)L#g9tW}yxN=|i^Ny<<h<$FszUsgLNj1h&P*sZQP>4b0B%Sfg|QiSko)`dRbirCgmg}v&B9w%R{B*7{lIMt*CB76lMq3=@1jXir@SC-(X(R};+22y=z!$>0zHBF}<V|E}}k)<|mL^XmOORsFMsUa7YZv1~mR87&=AOWExcoeN0APn{yH45F96d~rPJp7NW6&-c~0}1(tr<({-r0n%srDP>9db3)xF#sB_f7jC~7sX~mxb{fCXFujLzH^+&WTuKXuu`l#U9N`H>Ed8+uqlGDmy0A3_n6VH8s2u6PMApJs~?5pMHL4&)NKE@K^SAKr2eh*d%0m%h0#XKqm>8%VKkq1*4XZb6K0|%8c&mqF);}Vrc=x7mIc>|jo590JtMD~)7CU0K7q<VQ(?{f(1EDEDr4zkqR)|pMX$j{m>5(T{#nrklXv3G^ip&~Y9o(My`hQ106T+aB8(0dzG}fL8^V{(9oj82N`eugxR}N7HY75^(+-SaF1EKIL)VKHkYb35Zk}hy&2fCeB@P>(@+$vIbkNlceNbLI(s`&f=l!zLs$vG)avHhw#IZ>anw^E10r6Ct>NbRjk5?4(0`A)K;IBJH(@^SOQxY)mdZz4ik8KBlnzzywS=L7XgN-dJ`y&tN+P9ljcsiCrme(Z}u$BU-Up<+80POp+s!+^A68NV6((i#2mbofUY`69b`ME{t?+sF_H{Z#IA&af6y_M=lMg71P0zOOrNWPs7c=xl3wXk^sOO@)Du}>I)Jw~Ch*p|C~1^ajIoLme_r8p6l>UDCK9slHTN&I#}7VHleC5YoQl#$@hoDm(35hU<R1({Z7;ta_6dn<>JN%DCB9V&LlDd_++KFCQSeH>Ci$p!lafh+jtAtZivZVYTh0irUmSpzs2dzjZhND;3@%s>)^z`n-TgQ~Polcx93x2Dwr;39*}@O1?pp=#cP3Y=$R@aU}XA(S*K)O9r5K!<7g_1&CjqRc*|mPuV=heBP_H7m5Er-gM}2^+n9z3Cry*PByJ1ZHrD-(5-jYd=fS*HNURJC*SG-d0Z`S{_gz;mojNWd9YUdJw23;MD`_kvoBe?W*g~ObDz5L!yf4DwJ%0?grn6XhAqWc~DXFRYWk%1YAxxBVDW%mrbFUyz3Vy(vCD)G;f!3ftGQ<ptjEOKi?IDW+<+jqn?^n-XZ&4oxrs-Jj7RY-ns5&RDyFRy*w3cyRJZdfUmwsU!~d>d%?pB`N^3*XV+=g@zw|y$m3-M`*j8m9-Vxh_;PDS;)-I@B>;MRdSLYfyly;FnCdxPF1nV0nveVL2<IR^3HH!WQ_Uo<Z^!Nsj;7*jU1~&~O_YpX%u!<$xPw?ReK()FDvgQern1cuGWUc{cjUH?GIxG1*=TlQ5HLA;z6kI2H2f+AXjMB?eW~U89?N%*rU$9|^k;AAP=oIq)Re+u&Di1_YnCZdIC;V%HAG-}o53fs@BaA5T7!iqe%GfxbfIyni}zj`q=0Y;M~24OaXQBj9B2TNh>{Ek=9F_x!FKa~+#Hoy;7{~>=z?m>#D)|h2`7{QD{DHFY=Krq`?*|L#%$5>w?p@iZKL31F%R<~?e)rQ55#09ojpR?QNi^#|G1<kd!22Sjjsi-1na!088->~#gW^rmK5VvF64u*`eCMnEzYW@P3Zs=yj>rTcr_1M*);!$^#xPEO9St-vM<daD>~0@ijEmCB}<nnnO!9&ZPl%RnI4+qi;)%C*wRqLq-djbd#~cPB={c<-1-smfcyJ)O@Zo~4ax1x%)n;T4}WEvWWy(LB!%H_6tM$L{jZ6sP7u{3Eb1PjgujXJ2;=$Vr43#1k0l&YRg4eO)X8Fi6uK;Yej)zH{xtz|Ky0qmO4K1H%e<d|`UwKjO^Tv?#5BHnM24k2Lf72^jFubz%Hzb&hvHYoR&B=JgOAHCmj-p4B8m^pyfZNOsp__SAr&D8ItYF?sw)o%y$PKQ8@uuz7<Fqk|0s9*oTg%eM8AhN?8bs?dy523GLVSp9AB^REbYA@PS}>W*Sg~r3Pje9=a~*Yvkp3IgZ;G3Mojh#qT$qj7sa3%&k|euSP5n?dZQ8oR~ltv(j3Sen#@hM)_a=0XpEAr#JNfR>3&qhhYcHMGcbt;(gMkYiKevK9B9=-xFzpHObQ}7q6T0X*a0pI15n^iTBoxgW$rI56g3pq$2|_PaZl-%u4iIJj?SCje<j$Ijj@(T-$<!fd~ZV>Wl@oXX!w9~z}2+N0B}UqO1nC@1o{kbo&U-oY`}`re4wN;xv96Z3I<gyjPG7ndU|O{^>WWSz)X9~eYTS<K`)Fe81?*vy-vWYmSZY=ndXVi0iCeTyKv+6+FNwxV!~Yd0TfH?cv~XMP$pi*VL$?-v6Kzv?^Q$U5E#oBH-bry<0RpbMO4^7=tc(SQnq;xVvUzaU*eZ3jmiU#)DUT8wg?i@9(F!0QnQRi1%!TG^I+64wEqA*Rm=|u0RaK-02Zezjq_5cGrHFY`LV<D5?rT0C#cx*<;r;F#B;(<{4g=C+f0=Y4?k_C?_MJ)Nu}F&IiVp^V<z*Mexy@+1awZztkmfPmj3WSKXz33i@`p<&CDsEMm*=kL!B7<c-lE(zeY6N`0()1kqfoRcfT@TIbp(thzSufPIx&{0ijaPJH-iuYpfq7xYB+@LqtJA5dnq8<Z;%^%~)x#Q?G8_{UYN>j};t5Fd-oUQssmSh|38m#Y^BgMo<B%u|Wl7(unv_5kUkN5DX|JkYFN$2MHo*@IWzv1Q9$;K!C&s77+rlAcF+5LqP-$YJBRWv7RIKp|FtBG0K9eF_D7@DH6#6pO1b?)bEXT$YoH5c;B>GESX4Wh&CET6ngeF7HMe2*3ihWslQiME`v6gj!V8En!XlLcu=Dw2&|fQC3!v-?1Dmxg2V&VXi%e);A4WMTPGksBCvp9kReMrG{h()@z5!N5KTZfIu943sUiZ%#|DgbB*th;3_asB!3N0D0k2%ZVG)5vys)8gKqW@=V6m{LP%gvK?~DmBTO1NG$phie3FvHa3GRdmHew>B?zCPmv0^BON?GO4d*7p!0RKCk(c1YmdIWRQS>NsZgSAysmkB#{%%xG@DX9fpDxLDJjChdm?vp-!m@uKvIVWNS9`8%q&~UL>u*GM_129(?K6H$!AT65_N@i_g-N19G;o<j$snhBEH1W&o*!sVmSYGUxgK>NuHhQBy|A|I+9Fk?{;b>1Yzla)112u9EX;d&W5T1(ajnVf<dxo}ja;F2io{4@VJ+X*Ms5VxEN6X4&dAhVky*>S*OP{d4V}{yNc8zF6Z^sx#k*Gt~X6(8@caC*+9n-^)?)yi}Xun5?o6Mx6JPMPkIi;I^b5rurRE$oG#S-63-glhr0$U<Ti_+Uj7K;VKm~55rW{kSjBt0V%SS+$4bNt8<c?IhTi&#K353Gtl+M}0bNRBG~Y{F0-92)_WS}m{B!6GUlg)e6M!ha~+yr5lM!nRl(`xx229wSQ3oC?N;Zn0P_7521HD^V&K@-332JPXv&m{Wx8LbZp_@h&KEL<k-<@MhP2?4#<YfS87nV56Ztd5SQoK2n0<hDA7#>f-_?!v)L)SwcGW+)d>Sl)uZvx_o>f0N2%*hevx@(4umM2Ay%^Cd`l+XM}FX87JC_QWXC(_8o6`#MLoK?Y)GQ43j`DL8gS!2lY_8C=wBQOb*!+r<h}RW0<GH;nL~25NYr4*-<;v0?y5o{Gcb#$3}y;@9~s;66uHSu_|ScCQ}S=_J5^Jp%`Y06y=M+s6-e0*=^7OQ(_n(8V^TgGLbk9vn=d=RHBLxhf?E{KqV9rqgn=pSOywM2vL9t%*fQF2?9VgM^r?fy2`;RF<C+gXUC&Yax*!xjW{>o$@Q3?;9tyy$7_7fd4>Ry&2kLo<mFBs6%(@APg@H}3Tg9ts~{7o)vP=vWLx=^P75)wyw$j!VU%0o4pMOGo$5l8bScO>py$g<EUai;f17?|45Adwn}$|IxHe!Ha;`a-xdcVlP;xxP9?pht30Ry)!}Oe>Gob<i*x{|y@xWz!M?JF!c)V~)03#RL!I(yHg`-%azTIv?h<c1*Cwqt7IITayC26A<Pu{wKB#xC`W~@d2NHzB3NfJ7CgresJ9}PSWY0WW@{w3@t%^A@Bs{6Zmt2kj2<AYRu<SpAF@mjw=FGu*ZT5s^U#3dt-@y&``p)Qw+%2vD){bY_Y;w^zZ{fMZ}eBaW#V(`JhfnX+*6CHp&v(3g=Z&S-$GY5!e_T!*C_GDnfM};d6VQ7bsm!V7L@I`-T6WkTU<<BkU-6~x3NS7vvAyWOfD_+Q$q3!YH0|r!*w#4*|wCvT|q1if`|Bd`n&WO%nRvomxAGV_rpl2bJpIx}h{U=(NP@!$BTb|1Gnkbc$4Ko<=siukIEE#zvckKPRjk`MUw*-)%5~khwD|cZ@dN|_2%m0m7SZBCX@dcGH^VQ-+1PowQiA|kNQ4pIWyS1tU!$DE;q;KASPb*N#_RnUTofst9iOo75OfR)#QRb9?&h>Z!FQZ$i_7JR_rXky~SD0u~Fx4*%FRrz;YIz4Wq9X!sTqGh>8;Tks<$cZcD6Uq=QJ#haYkV})-{6n)H>P`Hf+98kLR0bMAV@k^;@$`sd)gGM8fI1+(IxU604YE6yj*Ihl={)vSKDw6R)TNhtt+QPf<70F!TZ35md4vNA_2N%$oQQf#Cs~!267m6U<0)l9i8EZkADl8=7hf;(wdS$B;FuO&Q-T7ln`j(ZEFDrr#;5ML22nH5j$zU+E_73>||7Im3t17WN~e?Dh8z+T}Wb(;vHzJr{GJ~&XCTFH_~Y2Ok`<+$BTx4fI@}^R~|zKcmxeA;DF#7m!LYbHAeqnY}?T}cLw!paEb0tu1m<dVbQZ)-crKwKqHbeqii}BmftgrnX)HmP;SdPAnV5lM5QNW!P_Ku#8GbfBR@CLbKs)46xxF*&`>VO|4=qp^f1bxOGM@W&0VsqTS(eKNoR`aRt2n=9UiNCzjSp3OxE)%Gub7ixbDt6_EJqbyUHlVtOFS(ChMrsdrQ{_%~fI`{dqv-`Lby9`WMFhwWeqxqrQSYpw02c{!nQ-Fij2cWg8<P2Z6?4gGH`)qz}Ymp_(sry>b#u@^b{C5XMJ0ErvNHTYuhPsL(%Tq#j6#P{<`LfM1KisUl2YHV2gB@u2}{sVP3rQYN}eWZ<ze_CwH7cxHV-;U=aN)kwR+RvP3RhYweLU2v6yFh>afM^{vK1AvMzel>1@?oWiHB<fiqHXXGAI!~C8OO*G~28iz%1OniT_I2M1>F!hp!sYtXR%g$C?5_Oe&Z;@imA1R-@xA_hli-k!D0)YdL1g|ZE{WZQQ158Mk4Ck^!oL);9s>}Uu#hLk{6!SuImxuzq{`aV7OV!wvj>Np-d&m8cJHJPDl1QfcVnpe#n`&;ePoKW44lp;?>{wN+B8byr!h#~x_P%GjzU*1gLD81<!#Rqq2@Qmj*5PiW2y?it6_Fb5}!jA75GfPk_AA=q??eO?vlyWtq3~COm(Y5Bbs?-ZFVk?1<(2VIs-@{2W{_K{AhzoUTJgcQZCnCG_rObkbyDdgknEbNEjWr|7?YL&1s=461ysno^+{BghP{NAIk~28lPI7&KRG5dI~2;o}z}QXzV%4V-Qc{*y%(9@m>Ws=hM_B^3dZvdWCIh;OGNF3%E~N{a`Ctzlaur<gAMWTJR3B6%)`@k}t!0jnVJN+BKc|MatGna5tbyh;h4Md6M0)kw;jDGme13^usg&ZlTrx!LzUc!H=A(o~>{hI=!Z^o5Q@SkFKGBe&~!Mj{<4*eAUZ}6XzzLSF^zETL@trpFk)(P9}S6>(plSM6QR@;M1Z?DQYb^*=8Dg8T88nND*L(qb3T?zts(Zf``SDhwwXX_LT=rRSvS3wMxq@E5~Si^Ri9oBX^1>?Z$~Stja6)j3`)5WlWLsBDQ+EG7u`V5(mQbo0f3G1@H!id-{5jIqEKJ(?vtrQQ!pJzAznLk44*~XhYFxrz$(2sFM^~(M`yRd(`oKS-g<slSmO9pV^q`8<9e)7R`Bqnio<EMd^=3#?W~$zF2>nG12&6l+%(n;k!g?c;K+2OB76GE#RzHF`FWtn^$AYy(*Rzp#)FaZHo_0ib=;wN+bXA^>=++=$o@|LtWv-5F7wA)62-}JZcVuJ-TZ_emOHsSmJKrmy7L%oF5fS3k7^H4NklM%gVWEY%TCrynl=OW*&ThG!D%YDEcML9}iq^+*5NlIaV|_=o8@si{B#Eq?)C`Pul*(S!(fhYCdOmHZ7YlzPT=c7Sik%5YAM2eBz`ju@sxmv>O78zDViFw=lpeD_Ucwm<QzE4Hy9PUJmkz&WmymeH^1c*k<(sYUKl=7|i%;6ka&v$V7?xkCIX}yXi7r@e*pwjc|?FQ^@|3Bucb0u2)|O6{**UL^2=LT$Mm?7NS?MgGF{AwQVjLy*S4+7&gc`j67HD*1SH~>e&d;^yCH)Jq~G5W%xK}!!gpKWwqp1$6dEB=UR#-trd${Y_rJi@XA#vs%A$jD4+suL)|sfNkTA1g<BsXP(=sBz)j8mBGT9lxPuvJ77tSiP<=bPjHm-Yi3e=l{Oc{XUOL%25jUfrF4h|Wl9m_eu*Nv{kosF7YofpcbE!r<-9-1Il^(y@9el)LAj$<#!jQZ?B8TuRs54jvDI^yeX*9z;)1}%5lga%e#Ef0xy!belbUf!vfaMbTwa#ZY^o8KRW{FNZo~RgG=p?J_cJ%sYL#K!-S%uLGPi-$J&TN21q5pb_*OzpyP?AFvR1<LN0TydlW;ElbC__FrG`0EuiYg8faDuSUje7nv=Y>ydW*rbt&#%rPJ*3pqb8lu~7ZqEVgdK%9C`x&=9n{wC0TB^}2zzCNI|NH1*LNb3cjfyqV9Gk`dm`mFxCys|_?0ourl`->HYrseOg`}#f#O=5LUi&Yl8Ai4NUA>tl~|vw9I%_0Bd*z$!1^DzR!_m?1koGBwnc>F=Hyzag&_YB4i+@Sz#Npky8LJJ_3_7J{gfREw=Q|)<|WEA&)AI71je8h<8~DD2krO}LxnLugKWqY_sy1##EWvwJ3KlnKq3b#0j=SIWpo{>Pbm%FAML^;k=8)|Ejg-t(;JZ1eEW>){dCz>?oGVlzHv-yy+Tk#+~EdV9wE7;-W-usHJb#qOX{V8wyp&?i@zGkZ^iVF20<agmK`~?B~@u|OPSk<o|hk`<EQ>4Al>q;miO<Wv6<0|?Gm$MNuc01!4sgW^e$xK*3+aIO8iQy%eM?nA>}J2&1==llZtE*43H=7_r(RZcpQyv5>Rl2w8Vl@jy0buWCg?@+A!`cT8Jbst6rRm+|6J)T>KU9lFv{HZMEMLXz4jf1uTT`+Y-@LJSZ))&{G*{v`-kz>(pWPst4#5l9x%6enM)_LubcSqhR~hF-unkZXafgWRHcKNNhmKFq;L3LS@`%!$-6VsL1|pdB~DYWWsM?elhTdM;TV>;CzQq2`^(#j0JCzqA6{wATefA!Umx9pm`JkttJ3BQ1yO1fh}>=a6cjLYof7#OrwbqF5c|<h`(*L?=eR?e1ovAREMl{1`MWngl9QSjxu3loj?}ggdNyc;v8k%jExm*!g0pN_q&vjEkX9X-!h5BkxaWzmB75QD^+KYdFC|Hd3E5hz($HgYvusJ=OH{LWFK?@8qU{^0-9xv8BuRp>}5pD`ju%(`q{jd$M76%<y7yYNL}Cx!PB`_cSsCwW66qJzjbAzqL{w%K-I@m;|p-kN+kUKZ&1(=)6Zk4$<!1f-i$9MF6}@oaEgv&=uN_XyWLp>#tI4J`7bUM0<@{iGpuUzRk?fOS@hr)MWfzL7Dt#v;VZD!FidZ3=V(koNIQP4tuKEJ+6MY5u+6gTK!RiO%UiiQXs^~*;A9shg&ONGE%tQwtqtC{db1mF6anE4mq6K@VdHuo`H#~LY4lNlX~ZPo!uHtw^vNQ1XL4Qv6PNbL<O*aF>-&8*QZ21HI~Cq5V=7H%(_dFtR}k`wW-Js@0acbz4HROt4U`-M2g>)qC-e=JYnnmmC+~wfWljFQA?&t?q*|Cleq-zXgi6`&CrNo+ULbR!VtEtup2R7yJY}77u{>XqW^!qEF%xeSLkzU&2%$U9s^=p!Lmdd$L>um61;ll!(qC#7<P_sA;!DKcZk2YAc6oZeCFwr#{I9hD^F<i!A>&Qk%=h34MW>bV7`&zu$$1iJFDLV1$djK|9(P&d+4)Mr80HziZ*lQ!1V5c4Gd5}`N0gA-*mbMGmDy^sg#i#fv2ouu;I>c(g?Z~dc-}oGuDuI#bMk8J%Mk!)Iq-T-7R{eku<-E?$O=U}#1g-ek0sn^urbXwerN)x-fNYaJq>(!D4B1eW0`ys&WMbqz3w0T$Iu?xoTy$H$f+o!mzB|tBzRKNLjn#czP!L0pmm=*w`<i;KjukEYkiM<XH(DxMX3r9rOv9V=o)^pNwnBx>#olEvW?vWBGtmg_8>3Vcxs1e3iLv*@}n(GQ`FNaPFeAcUd(-zXnFX7F5E}T#;md_WLEN_2D7sA0nu}_WGXqq_C;lW!YH@R*NlMqHs5L0j6v327nH(_$dpRHP(6o9MSXf-V=m!>JsrO%5A#aWlGJ%3{)@<KBST|G^7x&6bca>+I^d{ZRM3{h28_KF^58I7eXHs)#q42?_(XNQGOTj}cg?1Q?%3nxV6kG8K9+LQ6>%xD2r5=TN($)8XbU74$%28wO_w1e5yI;bdj5KLb*|9^{KYm`UYvBul4E4*AuK)Www|cBU-ds7_7xNJgU25$PY@;sH$#51Cp2aU-$n%5N13Xh@1^HbH_Pf8i*t4~`P6#D$<r@(%4$vIOi)sep>n%A=-r{WJ`xg=*{{NxTL{YXIM)azN6%!;xm1eJUMuw~QhCn?H+-z4L6&lvxK6!nt~10HdbX1+4f35P#JX1SdS?I56dpf?e425JCIN;SWy!PM8%1W2qwLN>k6JayJ9^;zhA|ewxW7wUI{f&tQ3?pmU~oROW6<OlD)|6uS*H@6&VofV#R|$_iCMZJqi?vhPa#v_A+UycyI!W9&0>|0tOq$|#7|y@IkPYTLQxADidyHt|0#rG6_2?042MHh|EUC1pJ{)D*;g$ybr(odSWudv((@xF>4}8@dAsBhekr{<U3NPB%=(L&;H4eMXlz^B*#^I)Q>*yL(tCkF{=S9(nV%k*Jxf^FVpVI(jz<7F(U=E#vjK_76NlBr>s_vX+tbz`%U!`(acJJ|OO{bI8*^aBS62!tLs9sB*R2jQYRi}`NnV*Pmh7w5_7BVlLj{wVIGUokD;H{`aVL+%&cxkpb>Y}As4zCPHcNQ}xrT%EExg!_ak!!yi}YeId_YYVZN)k7!P3pM9I?k^b=SJ&Vz<yYqc$fhx;Gq{tte(a`0`iYZ8&5Tjj4r(@a#jL9f!}E=0FDxA_OihBq;@`j$aWH?I%^mC74;`;HVUN1PPCxHs{--XxfdaVysKNL*NJO61GGwhf)=eM`Ciqr89xIo!vX||18=MsrIpWLSot>;|^WX+^`FWA9Ga$wn#<F>J!FdnuBMySjZOmQfbuJSZ9W|vO%VE0s<`M!G?k&^*3n>%3d$1JD%<27QCip#Wj1+L^;VLW#%2i0L+mh47O&}1$N_?zvwxE8kng92uP&f#on6y0q?MTopQ~1kg9AoSGVL<Cs=q^fAj-ZUlb6SBBZh(JFlhgQ7`o+kA+{yAH=V&SfoXdX>;B>>K%zvn9+KG5qetup3_<s_Z6;W0L<^5Nl+6OT%^p9v~WF+x`VlKlu+g=QJVFRtcvwmFVBMr+LZ^Z9@|~#*GnSvP4}7SJbu@KhmBaXq$k-Zl`I8C7LS#fQbjjNIa?_tGdj7~x_7}*@_<o689tq!#3yau4?q#PYt#1&yeX=ep(C0aAN?lo-BP*-C*p_&y5lo)y<A}sw{JCefo+}O@~FwN2)lHh<>Ze9e2mj0haeP+-rEE^_LAuDGbg%+qcFRLCcUd8<eUGsI%9_oM4%AiP&Urpw}#2^L<{vWY_@tuSMPq}46=6fr?o^oqO~h!v)~cwiQflpi$FB=VPx2TMM<sV{HEDxN=F!0KpaI9AU%9!6*wki%w6PC#5g-7zf4QDz?$Z{J9qhEzptaZyB)%bC_IU%h86w8v$_rQTNV?YtF=d#<d;Iu9x{U(^h>qQO<|ApD2Xn|4`1Qrq{D?;g{LZ{Op)M}Oe?-DSQ%$lAuccH)j<m{+n88}>sfCM)--n_GMiMR*GO`PgBh*S5oO19hnQo*C6nv4n3kfSpsSJw>t}yEkUGP+Uf^THS-@E4lb>hr5h#!|L30zp8(W4EZ%3uIt58Y<N4Ai++yJ^@oVL+glS#hVbdM;#f;^`&laUkblW-Djo{cyLiGp{4XF9)fR!J03<dO1*1k<-qTkpgpOdm;Qr_ouOm^!|_=~knv)Ql?mdRB)@%vx)%K~0eWiCI#$?jY>er$8^~js*zM;WbM?NRy>s=yo-RIeS=PNrm0vUkgNlixaAD9;CLN+9soLCmB>S?5!|eyDf1i;NKNhTk$xO+z8MVK^E>#fk0%?W=&=@h)=xv^8*z)ZGpR9>muAfiN*+SoOT__0{hLQIZ7<{zDPQSQzy3%fo)Or6++R*&!;INy)*RWF0@=|*3Lw`NU81MNU6hL{JQ_9bvIb(V<6-Pd&EbCa4wG@0Z3!-o2;PcF26y@VrN72dg78WVt0(e{2OCq_<G5;S;5CWZCG`8_8m@xjaQHuW(mD?hoqcsqK!F{64QXQGiklj=T2v)OAnv~(cQ(~t4TC+9)5;G>w$YUU-<^YL61edgT`(4_6iRmE#v)}t)Csg`Q{+a7#C+nMujZS_G@QQZigX}iq_jL22hYJPoGrB4&;}V<7`%E1_vji?&2-eTIMT_U7n(~;Y8fWu027ooFhzpIZuk;DX~2-eiA-*fE!Jqk=~}Ni+Xg>izNyZSJ1&%O2M`Lv&bW^2d3J9o(MEMMn2wF`0gEb63eQFJIwHlDRj`F=&NH=NUN$JmiQcynv-O<QyV*TgD#;rOAn#UEmgxvT!ldF{2>k-sNmS(GJT+otjha@vRTQ1oBr&}8XS~}iZ0-tDpogQdRL!$Ij*@=kWTBYf_~tL)Jw9X*xlKqbA7`c%SDOgJq2T*j!E~&+yFgu{)Nww@HJ`1*N!geQLssu8i)m2te-p@+N`snG+J|nwek!tka5pVa!+`JJ6NA7`{6i9N<a%*I^mg^m0RWt9~M1|H+vwB`?<eQu)klm&bRv6G&h@vL`aC<(!M7&*QQr~Yb)!lm@Zd%sRlOdjM{9)%$$3G5Hfm~_*0|(jXT03aoH8yZ$n`PVs`ejLA?QC9(B>iIwxbdS#5f`E}1wh1Go5Z9~a)C3lMeL^!qj)k(t%WO;nbuwT=N-jC;=S@y<xj1=e0FBAWLY%N++C<`%sslnNXsX9FTP5XF=uW__ALcjG#LERC4$Ied^(v^^C1HcXXmT%A01MTMjs^){VWZSFccAOAujh?xd=-3s-k1*lk@#)#=qv}1wJ?gck77(PxRrpnM@a(0%vD-ohBCo!sGgvJ-&d@dtb80-$CCU>=B9m~0jB8jY}fxSJsE37}g6lNHEgKVpkOgpAJ<cv{Jq_>=4WE3VG6T?Bje>f2bBlX_6gtav}fO!P-+b6EkcSwj=p`z^z$8+iYPw=qRB@bU6^t-Qf%zL*(*<vGJXCE(O3q_8q>=3}(4pv-Cxn56SRvhI_#ot1@?}6w%>47w#;vH0~bZPGPfzT!Kh7AASfMHu-e1lp&+J#Yw#VX)yzdg;mk00nG2rk<Y*IB0SfUcTjZvB5@4#ZBmyjm6TRu8;3*@?Z-)c~9xr7~F7-nxqYD`Di^-{foffhs5e3?YL-8-sq+V1%Im3L%PMO@4{@iqe_!3Pi2fwYi*dJ7t*4Mr-)Sr9*&I2_r>-f|gA=#XLOpZFvHZlLO}43KNxO&NHMR$y_r$LCl1S?M1F11(JodjV$*VsthAdf9VW0+0$b-3ef<g_XS^CLxNVPV5Up)&-hQ9g@Z(M3kCwJ(4LLD<(U(}aE4KYq!zVd)`n3}vL->tls@urx>CU2o?qc-lr&_<K-xQ8!KQok`t#A*A~2xMimy5zfrA2E%9nDI#bz;fL+IC!I<4=$V}(@Ewya<k(zDMqJH-yb(gWUyUzd+nRhhdm3Xz>EKUL*~se!O!N$KM+6D6|n0N-ruKgq8TBo2Ww2D8&a#D*5T*o})@E;Ah~F(H9-nb?FE0$87%(K0>U!+>YNR1ZduFd@TuLxx98JbF$T!3fO&oz=DayEa#6{mSZ)?>BeRJ^PN1u0HoNJ4A4Do3eXV{SF>)MuT{mc8we0Op*_kh4*=i+y{djKgess4a!u=AIE5zP#^-Q+kHBx;MI6H`8ZrqCMAfgB-~q#^0e|EGQ*`ZKOZd?{#(gmg-A8$LGg8P8on&O;k8j&B4Lp?gh#}N@_JBFK$1uBM=6+jqBkf&q_TvLBzc`VecvnUExPgc{y*tG45Ir~b=>3lTQF}rPF1_wqv~G-3}%gwO`c#Qz9by-2dN@`i|$cbA`PaQ3_CWaRBy()!v(bGHp!u7lR*>dlI0ith#oKky#OdOj~{zTw798FWH@3o^#~kLnddH;Tqfcu54uD;vbI9gbIYn3741(hqII&<n71bCsy$GIpbB=d?nxnkxhE;+a<%(ZGxi9W1EY-mcLyAWuz%J@czzjWw%e+Gf|EkvQ(?j$f-AZq%O2O_9@#*R#C^XM&VYpK%1?YZR83CA-d%}EgxCa8^>=Xm;sT1mal_S}#bZUb+`)q7mje;;^x@llsRy#K^&J3lN%g>}cFSA1ArcVy`PinQuHs-2-DMaq52jd-->J@g)q(!Fx@{5DrTD}pZWhhdP48>j%3BhD=%_Q#AfkKap2;3gC{4zl>h|A=23j3=F}g4#Wg>?a1ayf2_PVAc;8^95_DGiL@srzbZ1^<@jp4&>%G{JR-EG|B0faGzLkz#K0Js2$0GA7iM535R=AeV4<isjM>xC-TGcdu3ux?~*>mB1~znaX@FN`0{YS!LL%kyWct9i1_#j9+Wrem(<txIbVwEr0rs7_3VU#Df4fZ8GyhnAb#2_cjOs^y(3UIS}|s<j3(Fy6Z~B#84CiG@%hq*r<&rK&;{AXpoUL?UIX0ZfKsAD${B0|R4SFp{MNj}jG#gj5j)q{>6Y^GY67kkRXi8bl(|8;MAm>9kfU4ENJLd)wi*?pODg%`>HAElMjQbJ<`RyOh?e7N+yKDQBHtRSQcCVPcso1Pw&BE|-f;HKKT12qO|zm<Mv1>IqN;CJd$~0+S9<049?NQ$i7Z0GPKSqClV#pD5~Wq(A_u^r=MFd!T1B;+Qs72qj7?R%kSkA-(sZJ|z?i0D#b{su2;B(JovfoTWep%h*(`B4d#Z<Vjx1u+B2EPNxdc0Dx%FG-%cZLesD=8i<A#46D!t9Z!22qr(Q78#eE^wu-I2drj`;Tz9`VUR`c&jahk<GuNG6>$cVJ&DEyN+nW2aIri(S)6d6MXLjD^ZvN|ynaarMKAgn-jt2D0=|RtTq{(Vc30(DLSFYyhvQdPNyB;mg`@P+XZ~IqO_uswF$nG_%h%Z@|(@vI^?hq}f6FY8;?&&hRte?rwjjX-<7j@g?H#X;~4IO_G(>3SSnwp2jn8>Jt8wC&Q^7}g6UjBx?yy%>l({VGlrqkvBY}f1CvYoeX{l2@LjqUA_+jraM-u&5ZrY1V)oXdXa9FyI4<2yQZXZ6hdM0JVn*!tDj?do{<IUL9NeA-7p+?<Yk^o?ukCxzgw^U9LTw$K_gK@cDslgGnBkuV~R0;c-pv`7dch5<rCCBu04@8Q#W1oOzRSMdQ^6`Fm~#ELwmR`Bw>DO0SK45yv))t69Q#Hq#Duq4zVU1J<v_4bw`H6_YLBj~<0C9gi6M{{Y<V84l43~VcP6+u(NPG~_)rz<{Uq8F6=l^}q*XP-%2Hj7BnD`~JUJ;RICV7=vYny}M~I$)4NAi%BA=8{`AP{uQwhJr(jau(f8Ygdp*I&5L7p;}qp4WMvgLRbBZS?Sh_j|?DC&17K9WZ@P;2!fx`v?lG=lb|qEB8Y=fo0iW|4$>!bat)x+J-h+*+o1%1qDf@r8wD+w*c@Xt>>q&)w2bV12o;|Exa=@Dw3DxceiVo4cLT{)jfziKGT@?BGAkoXd=2&1nSuQ6yICZ=#q}77&?@npijQi~%6u<=E!tc3C4}ey@e8GuLC;$Qy-*<;XA(L_@|4kg{;TbZabEB{pjnVc@qY6BKZQ)i|A#+a39(epS7*U9s6CMR=DaDHwV?}~;Luy>lRbcY4Fv_$u<XO;+IFOHDwJ1tA7RT=3S^h{64;@-6Uyw8%#vh}{xP9#h#V<sYJ4A?V@ttsu?RZ`c)Q?^Whj_{92j6SkBt*Rh{}nB<pMl92XPC~WEdGg9!-g503Gxd@2_)8;^IZYmhYrEvNo0+Xz0GPWWHW|IN}wo3H~K{d&S0*^NoBNRr>aWYg{V(4~|U-k&AlT;M2)pv!c8{sXwsC*Kb)&&5gJOnUNFR>#ON7<AlOH7st5Tb3zicJSBe%MR~Y@@#l1~zv4h3An|f@37DZxJ3UAL^J3L5Th%$;))E<71<q*{oCrdEh!MddUpX;Ot26^*)9*hn%^W61T2_IotWczHIWs1@k+)(UhGc_#&qPrgco9b_)pZ=^2(OG*3~0eLMayJHVjib&ygi-Xr7tnK|A@41ebSQ}6l`c2Ol3Xeif(Xt+uc<KL^LH2i<=)0j35_=qJ{wE@5d5&Cv#&XCn}uxka7uzLze;r9qBybC}~i`Qguq%Y8Ir#g<l1EJ;^<mAk=O6i^h$f-2-Kd++h4%g=SzQvWyk7`y<hpQhjNiQw)&Rmc0UvSR9+#l#3Zk^gUIGm)NXoO9P;jq!$-T#?PJd6f9#Yub|P!P(~KTMK?^HW+oHvBGScYZS{9-QvOHF{$s;A;!s{YoXTb}yZs<HQfm(I*bh__@aYLswTqHJnZna86o~O~6M0}OnhH=INR<Q>&{cLO*%}g-f881QT2T_!o(<#db9}8KaYWKWkY=}`%ml%CBV1-jM3Sf)eq!h<>a$Pi+DzcM(lN3_l|B5*D4*mSF63C9L?f0U$oyQ<`r({ma|yZYlw`CeOG9{yjt{%gD!<O0dXv^dEW`2<Ct>M9fGa86mJsn_$Ez?WNKyzOCFBCCt?;FSzt|}NT_X@)Do9yALsdx;YFrQ3YB@ELohXWSBy&Y_;-zV1v2Px{LrYmU?Ad0Vw$Xz1&7X-~4ZBQpo5uUvY>6C%lD|750rbF_C%u6**&?eh8c|16Ai|bgk@o_L#@*2Y%emv}8Zyj*y=L6=Hpo~n{&yc@ju!dGC|%HFS#|gttA;X7A_SY+3{pr}m)1aQoJZ)@5m?oE$66E$6Dv7T>4)1XW50q98w*Y*UyLu~#V-8a2uPPzWTI%fwwL8+z{sED4Gb9aveWZEtqo+Rj?H2#ED)W^*6n~;-aj;RC0dG|R}R**&^U2iIPOGgbiqdJt?SYvt_S}Ul$o@qrFds#s+J?eLaSH;H~&>EKYCJJa2pYGn!wbULQ!19zjZu6><M&=&F%Ey?`XFvE)DSp{9UN79!WZuHy5)rn!;(I(s>t)4s7cH+-$Xi7<F!{s=$e+nh{487TZ1kzG>_wsFVo@1!SMmc8#$~gD*`)b^(V=ErC^@gVIIhhz(Gk(G4(b!xCe(X|AV4Nu&W;c&;gfplfEvCF|RXgpDTT-eO!;O9ZYgS+QB?H=2M1u;h*POB)gv-s_z&Nn9@A-PZ7PE>OSNrP<>S{<Vv04@ec6a56>ZM7k|)UI2FteQ+qS!0mXHw5WY9IwVOO0rvb7QJDn)+zXU~x3_P4dI+d0qb&|0&fD3e^e0dw<cM7Kj0QDqE%v^)g+Jx$dlshiw*U-Z83tn~n>tOxLfAMVO+(nUx+WiBbTh!=P8Y>VOepDaqL82prF@PU8{9~^iuVgIn%LJ(wDM6p^D{`WC&(^L8bN08Au*)j2;k>DOxwMl8A}*@&nQ$TkS7-Xk_7%u8pub`sjEo8Fyt%94&2o%=uu>gnn|RJaut(kY-_X!wxQjL@;xwWl_a3;fd!sgu>sN1LJG%!k0WNg%vsDZDDA~K-ov<9>D#g`Bi?bYG3;CnC}HySgxXH<F0?40W7?Z$z9()bAF0x$Syr5C^;3&^ZXOz)p&l|}1@%A)ZvJK;h;(`G>8O(QLt*J@6bXgs)W-}*i}Y0E3)EHhaMU2Q&-WlBrdkF!OOUsR$l4U)h7buw7%_n!5c3r#5a2o7C&DDo3OVV|&HHyhl9EdV5)#ce7S8On?LbkA|7FMF{{|@W{t^2_fC15w;iqcqVdpK$I+qMO1)iEpXufi2vU3}Xv$~s2{*tvoF$P9$La|G&t}95!H^jfnT5D!MLvP>6*NK|LHa(a-CF$Z_O^T7akG6|Kj|ikoeZm1!$r_(`)rF{`TIKdxs|pAU1%ku@<;`8u4CH<(#Qv;7lTNChZIP)79U)=x6_tb|C?|z^ba%E!HH$w!w{weCzNTKf@4!bhmRTwlyalh*)@LpgMHk`3EIC47V$8hTQMJsfM<kxrks4YlnTPGtTbiz4EPZGblzkeyhB~1ET#2xqdtp<GfI-N)Wu3WLSKxUa;?M-K29q;vuECt8B1f8bX+%!N&wfrgti9yN=Mk-Of6z%Gm;t;?KZ+qT{A8dlO2_>(>#6X#&OKg{VaOr?E&|G_Ne^u22uw<H!Z2Ou(YjAKHAm)#hv`_(I=Lem90Vk4{mIvB8Vn1#aZbN<+%#asO1f-mnWsgLa#f_Mm(t@{*FH%?uKfUv5u<~-J>Gf}_N_erw)CBS5;mZF>IqU)rW!z^zh$lIsQdV0-t?|^sap2Q#Ue0PNU~%m^Bfb1!7RE*#ds}^3}G8T)O80_tg)EV?r*_fAw{FYp9Ko^Ni5uFZKrs|yF-9)adtJ5){OwA-m7bMu~9~{i_0*;5%Z!3mjTG|Mh<t#j!J}Q^r4w&YjPs(GB-fN(?Jiyh}cWr#WT<^0P+x6>aJ5qMW1kWc<>VRIo#}ukuI_XHSbl{CZurV{5LbuNt0-%8RNl08waC~*_Du6{3@GLgLVOde3K5pXK1Y|AQ`+-otf0YxX)Gey<%B?I%R>cT6m5;P?%*fs|qM_1Bms9&U`0lMBVAGB}C@{jg=N=F7bp7VS}#7av?Bs)0JE{Q$hGg_<YVsBBAcqS)&<s*4t&zl)=cW{RhZME3zS%ebX7#38Jlu!j?ziFAYF>DD+pmn3!2&yXiQ!e;PCg2@3t-<4cYZT|b!kR41psodis*{t;WZaF8aCe(QFtZ&qM?aALa9c7foR)mXb;fwMxhEduwi9aE`9Wa}f;7jXJR=81MoCEf}o$|3y3>g-wZV+(=KsB=lJP)d>H(+E|WgtOPuqq(6w?ImPXJ!+`m4Gq%sgG6fc91yRQ3Zg2mAgCCX2(~1Ko+@a?pcI_fm53#YT$`ls4_YkwjU2ts;=XeEiyqSMAPqK=2UBSegqky7|0;r;_?%u`pjqk^br9yVQ`n8Ua1N985yW}Z9TGSu#x05YY0M(j20E%}SfH4zLByKDmh3xVeqF%|I9$FDQt<I;%%E12wC0`<T!7hLl6`cbIRrO0g7_!q)A*;uZewq?*6wS^zbe_xnxV7#F2TGJ#+C!j86((T7OV@lGz2r!W#BE#b}SDJM&+Z_=tQETE#3~EPWwEJy@C{`fQgWNFkyg~EU$iBv?f6^;7HJbd3903IDu9x&lA*Hocmj68_9dq-iU@;jIjzf#KSr{ICQvXL87xO8C_xmj1!s`2o?{tuPdm@)`mF84-3KAT1Yjrn{)!@L_kT!*v~eWe$E5DUcdC)x3*y0S68Jq5sqh?lP9@M5nLqPinUMNG)ZUh1ym`U!HUXYq7;Oyh*Ey<T)&OlZ~v%l<DVFPb5tCdv^6Dy0gT}(IljK9b}9H*IUaP;_8pr&s+d?6@cr5Dvcj`hj4K0M;Nl5h&dYMt&1j#~p7+zFtn_zR%8Fhte8%?5GcDPzp(dK}xyj)0e%*#&<LEv3W^$MyU)ub{w+YdK-~;rL<zFh-2|6CbQlA$MBq?mVF2h|_obXCMR1vNQG{3??VmMmvbr%2KO_;;XnPauj%Qda5^pYwzsOW%5Xkw#)LQnpo2R-bm1)`o!C&Xyelu{DE!G0_TYOGG1#%5}YS!myGbM60u`Hmt<z`XxH%Oq(9VR!D6<>4k}fcyConD?FHd-r<`_~tq(h{TMa)Kki-U6Ts4E;;iXkV_223po5hfnV&=L|n7O;?}ZhB~7ak$k|$t7hteH+9mST(|}*l)sjRhkcM?>d;jGweLkx3AKd7!8%<g5ivYH>cZ@U3uY~P^kVjMu$T_wPRtZJw2n7GCt(aSk^fdVD>xKi$5r^iGf#fwUGwWKnI<Vx-L#Q*j$>`K&0l(#u?=Xe1%x))hk76z{-;#e4XUS$uK3$RLO_`z?V(UQ{dBmYRAP1_NoS)|8wR%D}Z2#`~jUZxdrm6g@AGRv`ag4`1&_V_BD5x&&X)#6K3RiH_V&cIVhXIsw04i!Q3>ToO(g6U!e$}#?-C#pXnPf^y5}B%E6TJYz0J#A1uR+yMa6__B<r!%VWoim5F2$6rPf78Ui61yZJQJ71cPntsQ<t-I?I>q4Gd--q3Ce_wb=Y(uVdEmB`k}uHzvZ_StBfX}(5f>(=FlbKSB;C@i5V0k4S8r7Z8D2Pt7YC!>^uoevp9r4GDNkhAWfvA^FE><-m5nx7LjN=cM>NnOlO3|lwvi8B0+6X%m<IUq<@JjNP<x<dqj*&iEUBZT0Z0HvM-gir#E&^{81eMb?N32Y-|S<FI^TQ^-R|MCGwz9MhhJoZzyWCV+Z!4+<O=HB*PpIox0JZR<SRX6Oo;UQbn8*adlIU)*DbqfC2=*nt_=BCoqDJqlQc<O#ME4A3HarRQZ+?k?}{$U?u+wk>SmaM_8w#3+d5As7OUMemowUbK%#CiWa`TGOFY<Cz09Tk?6r6v>1hns8vSi@KY=?Rea&<^73l4KE5OpB&W5)`Zx|)nm(qaykm$2O+m|NgowkL^HoC9DbR$=o`qDEvZI&^4VC<b=_tBJ{f~`Mt4<@4ScvV<B}7}CIhv#6iU<*Xd4mN~cTtHF{lb$vPPBg!@`$IC?$w&rsn+1s<C<ZJf_sIC^!Ia=F>zL;yQbD6N>*OXxksWgGK<nv&WMD&87W=gbdpxqlk2AkSqcx(%P4*Iy~%5{G%{oU`lt!h*}0@t88S`@g*)4vp?JS4#aHVpHN_$yiN5(m?mohwThnBD8u9pvD%Iwtk#Wj@jLA|~Q34Z2k5rjbMIS~{hDLW&G>uKMcxTS0<yW{I@`O?RiXPImEs<+eNo8nOdj*EkX$+(=bE7s^+&rZ+YVG5a%j2FC36X`VA}*pB@mKVFq9j+$WObF}X{WT#qRb^EisY0d(IY%}1?yQ^YGYl_sNs6gc+z4^f1Y5q%;H6A`ABU~y%S|Kvotc9>lW#SAW!YXs8dX8ovcRdWLVERv1#25*Rry?n6A}eu=V{Ur~P5AzS^iO1BKzJv!<)*H3ze02~bcZ3WmruUGoU)0mDIqnplzsNe03g&lzQqh=_<tAR^MFppan<0%r(3>yti;14$OM_{Qo#=NXZ{TJ(n%Jjov_B;Z_5=DE+4zJ2Y__jFa^CQPtoX6Z+^O2DdS!*_C2jZ`o|@A52Apm1T(?=n9VoSe;G1ZGh;ZxO<`L<b`9i`Cx2*apg>Agr-7UM(5tZ_<ci0~*$dYXE>1aV-`sq6_NhX<X5n<Pe^^8MuHQUo^bMTOL`K5nQ8K*ChYn>*k!GnXiQx`C69I8G(%$P2Z976W0PevUus>8UkZ}39>lEoLAPGIE2*2KE*9@2?MO172vpaa&`m?M3~Vc)Tt5G;+e&fObaZtuC*;Vsa5Ruhmg+$BK>M$^Okti*H?^tyAvOBnFI(BrNZ2bYpC~*+ivo(o<iaNL5pk)LjWV5QJIOPva|@!-OA#Dg)-$v=t;~FZY*7IlFSV8=@y}`YXiONY8!J`ei5CxtF2UzW@!sg*rji90iu@PG5Phx|G<ptnC{!EeP#i)55||1rtj(I<*lry0O7Z;vT{O@Ng2sFH^IC+f?;~y#&ifu2Y}O7sX%R()~$gw0moCZLUTb#<PwrsmgQ<PKdR&~n6SA~meh;Kq3N)MHxfad%i)O?es%~FKsqUttAJ+PMVUc?$RiWqX(uw85Kp8|OBm7n{6!)_6(eCL8L+;Rmt&hxI~Ot(PVZ*gj#8{t$Pwhe?q$8w$5fq%nR%Iqb4X;?zFg5;S1tA(0wG_znY1l$ok7HFHZo;Cta&Jz9YJeV21l30$21i4cFwqpp{a;;*=+)mFA&LkqmCAn-G54qn6qeM<e3K6x6z@bj_R4`;t@3lSk`7`l_*OPY+du7icq}yaxjY#)BDUUoUSpRI6Zs#WrwC_lpF7{Bx(*eOh_qpf<uP`nbZExP9BGr69UKo9}P}tFSCn$7R+l{9gt=8|L+<@MKDifNJzB9#1`i3K94vXVdz}V%2UpWmiY(^unrY4kyvn{4l!Du+X{1vGoQot)D{nL$P3KY!a{IE4=g|SK^@*!kBoxvOz&vk0G`C2Ge<#99Jy2Ny26LtN9UZWptB2o4oWrvxOqP0=*q!Tik4i01k20J7$;H_7+mxEk0Fz9<eTRAV2c3$gIyty8PD~4g&7cbBJy+IBp{{JnunSR7a~XL_*I772h=R62_mepo(Rh$qdK#(?3K&kX-L0Ar*J)?TG(@*opiDU4@xk@+c!dMTGZ4iT+pA4Ps(E(hfzG+Ft9li5rD=fwH5wNm|uC~LNlPHGQ~1?MUDoY$19(F-%*&j4}{E-{}MmlBTF9<mMJtvF9@xCIu`w`Tqp`%dY2ZNmM1jP`MI1C?o{&2+$?C8&1-T_wkX=<TMO$Ro2;(cOzT*;5(V2#Ww0h?b%SGO5q-mJ#{i$n@9Hb|7;ou2zqu&V=8JTS8fjsYS-=?)h)%d@%znPQUs_jr1GnlWB@-E1vYbg|go~zF&GexU-ECfSj5RU3{anyf@|Rpbk_0)XEdX)Jp<LXa{=bLPqUdAi=-35;t)8`A1@Uv&JV>zw?R_a(e2up*&Dd=>8LHxLYuW42{e&-DM~dB7p|7{8uCwBGS3Uzzd#jGw9x!E*#1G_UPEa)OX@2&#m9vZ#G#V1R5BUU^Rik|b9|h^e<oTF=uJyFsZFOEPdXLv(g^zt5G*e&|FPXKuChu*|Fw(V$W;_6RQA2?t)?nA-LFUy)4PB&8Srq_v{eq6yBl2QaRD|PkqTSkm*v!nEB8yA{Ys*2EiW{QA7mErVT|5Y)W9UWMp=+cagz6#%2UkL6&a`&dRPlMa<_1xMDcZue<(q~mmsOwL%AX6F?WNbs+Y5fTgfUaQj^8p6CI8VOW*Ks=1HC=89T`p~Pq=5dNXkFem*LR!-~vw1z~$SDelU*yABOmt=u+GDsXY-YxiUg~iWwKBTj(g?b@3b0cG)NMoPz}N830bk%pFi)yltn_K5>|;wJ0ALFYS}K?V_Kd>YExK?EmOrcv_^CAQZD?sYgb26hC&Le_5J%#Yeqrs>FvG+++Gjsc(}GYN3_(TbWL{j!0UY=R_*%v(>z%nQn~UEAGW@2LmCU^7qF31{dlTh_y}2I#MqAH1p`mOdWZMKBXmwx~#Um{8TEI+_6@(v+>aRSRbg>2rVq7LrH(;%r#GB+=p3vflb?j@34e{%7eY<gtV9$ldr*by$s^y0v{cO!OiYgz#)6yVNttrhAPjq@}WQ%h_ML|hf`gcbx(;)f~_owrZA4O>1G{|ZpAV>HpjCH&Aq+a_I>@Jp`h%;5Htq?5gq|Sn_&QlsCHIy5&Fn!0PQKPxw;YfnYSPkC}tQ2PER~px1uXqLEP|rqBe#GxLjHafFt=A6m)XQ6IPfU5i#f3m7`vss(y1JXb}3oaQS}+8ZqL}R!A6eQ}Mc0OsfysrcC@{miQ3nzMVy=kyO2JNny{G8YF`f3`w<;X|Flp-6yrBLEcS23;5H7v<4WKzhmv8)zw}<PYPmsuVf$P{B!9PL!ep3t3u|M4g|G1Cnoq`bcW2l2Zp{S-J+f}zhcp->CXXjNZ!$Uw;riGlZpPxGlu1WQN)+`nq|rt-GlHlKmPV-{(%4(VMi6I(wqHnl<|u%3G}gOSeiqdLhg=_hsHG**~p_awf(tiVFyy}>ZD?7LnQqO(7B!Zzife6#?N8wyK?x}vXqqhb)jWhmQdy|$?QC4ZMqYk5oYoCc*$q%=P2=x)3f<CYHR6roK|Mnh!{Kr`)dBA{J=nQCX9`r$^HgN|MLVZX4+CRz53+H8q|xhrU@18&))R<cCPrHx>hYLB!sdflFNA@3&M93Z+N5}P|F$K6XPcvis~5sTrWMSyD*1VVnd390ZQ+U#t%!9nk)LmzP`m(V8T7G3h?)<MWh)+t+(aY&*wAx(<RyWD<-YaNl*T)rMyM{6je3DR<s=K{11jsJC15_1$XCxS{32MKnEdc<Tgwp;qdBL<sP3B?(K?W)SoVk<Y4GzSj!0JkGG8iz8WucyDL2pSe8)k`Q-Ky?*rM)8dIrp1E@<1fINlxG=3F*Im!&uyoeFUnw)=6CGa9<^vkrsPhQesZX-WD2Kd|{PC&L%zkho5-!U$Y%<tPr=_Yq(3M0TJaHMKD$Qr2944KtZBA*8OLb%`Hj2;80_3Nt}czYNP-P)R=$7c6JvWaKk#zC!<f$=VqzYDd@=c2I)CYsdA>mP&R)y6l_gTNjH(5m1NL18dim)qilo|+`)*MAgA)3y?>_pkAS4^bi*90Wr0t>vmy0O^D6qRX*C9|F2JDeB&Rp<7!QS|=}fCPs$i{Ck1O%!8(cH3*W6sj(2fE?M%eu*LNF0OV$V2-riky^;eUSv>{lzwT{z0KiiA|GYtfJ`qopjyoM5!}(Xuv4&z5(ojU$=Rb728EqzI7CVsmTYtbg#3=#FOZZ4Sea5|!*>dh^Hbs!tJkz~YtjRt@!KMthP<-C+0qj81<xkGCQ3e3(e{TED&fg^ja0Q8_P-FXx0NiZH*#1v*AQ*d;6QkOYX#M_%43_@Clxa}hwlXMy0i$96x%6j6KVREIG!j3%oN7LOs-zbQxTM5V7eyDLI>1~O;dPf7`(l`5hKPoLQfYm00sKce{b~B!qa#(vl=;6<uZ3diXO>4OXY8NBTnz?ahab1I1g_1M+Rl{#Ey@|pJ{u6Up{3z9T*ns=hqz-Lp8(356cQeAi(xrdREgSwrc&{^6+k|Pp_C~lnG(5;#Sy3yFAM<<0TTi1W%%BAu<D_=BL`9ZQCgF}vFeCK1pmvzoTAx|M{$d248?I)T<loULS@1er$!pLNZp^pnb)DIk!lAiU&kL&l!k^?aiPRa2vJ`_Ra7GGXr$jrULF66N6GFfO(GMD_+F{g$cos|MA~K6j~O0@D^a&ZJnk3T6f&*Ue5Y3p8DfV)Cef=4Jz1$7quyN{L@arsv0NS<PA~r_+>PH4M@%uSRMbUwQqgf!UJ_@<Gi0Jt?>^C-UCqg|daJ0~J0YE)BvLO>nOGf`{3O#t)AOA}K1I1VRc9vp$L3HO|0gEvC?2+}kuD_Ko(_`DEGdQ9T+CTRq1YT3-C1oi(%1ZT&a@^UDLV~hOZ6b(UU8Xam5EoYRuYrql<q5XM*XtjdOr5}N>7M0b#oy`tS3Z<^{+a5gewTSOe{?j3cFI5fsb^E(sd2-aIXpE@T{U<yIA$rR+pN{N?y|GR&m*i;w<Qy=<{+3Ukj03CLHuBpCDOt(Uo<i6ZN6;RGpYpoFOBx%KbP}kI$T}xjftSObO8=YSh_Ud@%mXXfC^^u9(SQqNI?UG}5%>nQdzui<35?rq^8A_~O%*<4h!zv8(=q*h*1s+@K*&y}~7NpA+M{q>UJ3DlubKHS`WuWS!C1dUH|FGV$cF$h6rmSq&%C+tEdDasOkHr<wLdbr5M>A**o0n&3o8hB0K9OkC{uC6b}NdJ0i&<h0aCLq;zgANmTJQs@;AO7s*YWW%e<hHzTxlqOh-n@Aq-)}m~T4~cEkrE|PdjASfBp^oUbn_yi-oDGY<A&DX?c=V9shPY%-yO?5H<KTI62}v$X&K`5vEj11i>xqi)t?5h}e&!Nla7v0Ubr$uKLS)Wf@61SEoZ_o9xHKFZBHPm;dNM*Hj5@rk&swS=&T2)rX~t>XQJs{uvd1#w9e9!%6E8}frPPqeBzDX>HbhK9h7Ly}PgI6}>Bv+bUTcQLBD9FfMPp*n_M{|oHzF#~C)Lk9nQt?OvtA;;9aXgLw9GFL#~d{FMO>XmL>q1s^6F%>Dmj%+VT_@PeU^E(kShWLVF3dMCl-Vd#NvPs9f$)B6g&VyfdLj2(0~914-9xvm;w_Zzy=D1C9nbj0Yr$9fDR-q5J5GHF$SAL9wMk+THAb)m8%S*@g+kzcI7lQ8}h!%F!jAVMV`MJQ6j3Mha;xB$;G(HupSnNO8baTvQATF%_e6Nvg`bueMJ`~KucPESq`Tf@#z!Qp&Gq3%%p0Fde2D17a3B7bC`!r_BgF1vg6Nu6;)#(mtyyeef3*$<aT2tg<d)x)rL}I$;&C(HVLD$7#U`VBBHTnkm^Dvs~29gYnqo(JyJ=P$BIxXq8w_l!c#0Uj6b@SSkDA!Qy%zHXWTtfbIcgZ9J*Uic~WCym{x8=ST7Al5z7uFP^2I&hc(lYkuqY)A}yLK`8PGCE)LNQ&v=QZXo?Yt0I2f?yzMgvb7l!JNFWLVQWi(5R*?^*0W+#t7{*8j!WbM>&>$lsA|io^$VifcBptKqyg)yjxP6~R7ZOIYx0M`iWnj#xMaV8_JmoH&KEE1UwnWfZWQ5{;c0oM>%5@{nudI_(Q*rqDwJT2hqT9rxoGjl#bSRzLw9OOv<Hh8A<<=2^a6`^P2z}fOuMc-i?1`Ld&{W-Lne(ozE$VI~!u(ap@iH{UDH7%y43Zm=VFe=wGnKRObKK_H@3xLA(6btD2Oy>Bg}SA(`OjoJmsT}O%xT+RRVKLNz!7N`+#xkH5IIuFH3=3Sgw&z79Vnz<m`EnBK|p1h6=XrPe+rORtEhf1PVgcgOY!cShNX<U2>%965lMMT0Jd*(?}+gDYln@1Qe-WEv;-x+E!Bb{eyftNga+3v+No~_v#f|CXW&1s(t5L*O8~wTYoP)<+83|Mt*9y|kM_iU2cs)^;lS!H;bs^&&3*~&JUK+tkd?Xk0>`8En7_InWeGHz@JT_Y0I@$1B0n{xs3HG<bCk&d&#?(tzO&ge-|=VF{M<|&PxWd@iFn8ER#xns3*O_Ys|VzAQfdrna`cBo5yVuKfPTs`UPn%YqdTS2ZK=qt94G5Qh1jY7C_VB+t8zmNtF`hGW*c`4n{OVp=~{;?%oJxhe!&cN+6oR{JT(hH=>)RPgtddm;+1HTNG2#&C4zzkn9O16L&cP4<@1tFOts_kikPcEd{E|(Exe1^C+?OsyZqYnaG2o&>(xJKeSEPKEZ^v||Gk`PO8&LiWQ=)s8hfX`FSUU;VcPTEsCvHTK**Umu2Y~kq#I{$2jAFo5V6rum)KrEKO&ao4Wm;U^xI}tAe}@A%mC!pOYt2KLnfbN)Ue{;=g%s$qCjmEXf2YH8thgRcV#(5GPTV;vwb%KB`==b>C7NU8S=;ZK)_lDP>_c+*O*%s<QKn;jdBm@Yl-{w0i6TkfLnSmN<V6~AvQE(2i*9d@<$oVT;$ceENK!*_#>8pr=4~Vy<~|dO33kMTUGNrRp3^ozjH^inQ;LwGMZ)X!a}fIJ*%gDbv!`0cZArnEtWX)DeyZo{;yYw3q@5Q8qDx5k;BmW6}r-McpZ7O0uVW-2!otNJMX3crIa*gvr`+S`F?V>Sz7Y2Q3+_AJU=3Y(BPfzK1^(Cd^3xYTH(9o+lp8RjF%+$5`}2osi|>#jz?$=$9(#E8Fj~u2VpJ|n%nb#WM>#EiJ1d{q#9aT5$RhX;j>)qu=st3+>SB~H?Tj)?V}w;bAcZ9=P~{f&(39G251)iEM_e1kL`knqbPo{31oev=<=Z`ZiTFmYRm<{ji{zpnxKkW30A9(KuTzEg|u^A@d^Xy*RtClUoU&)PQteUM*f~ClX6lo{l3mo)1Ve0FCz*-LrNzE$Mt~vAvJ`V3=G498m<A;0;%9>(KOgMIq@-8C%CdC<&UIQe;ovWP59es9P)%U^V8)GK{Bo7COcAm#_8_uz81=8mhM$JEgPXkSVLXiu!tPyn+NXwV0UY}V`+CgU*q4RdJ|yi-oWcf-Mm^xAG#a>SJt>81z57?6=Ma|@h9j9e@y?lwF(C)SQpd#?lj-mM9j4F*+!P!0c7Y>!sW+!qi=HoGlE$H$kWzNQ#ilnhq!ikPfL#trsI8#dMU0de<;;(#WAFY%SQEw&2!pgc{0oVxonzUyvMaI5r5&M>7#7q3WLg3Ovxjo^`wYKUGC3;aI_BEX9PA5(Qb)h&`t8-4vQae86^s_tvh#gw<~5bXihCN_65zDGo<5MhWrU3;;w6BZrw-JXOmSLVE?`(S;*_7nXw7<){o?~z*rZLRJ?iC=qj~rWbTb*O<>l)NvAr^>+kX|vZNHpMUsEY!F-V>+c@(C7S{|m$jo=1U#rO?ng_oaXC~mh@==M-V<sz;NVHwUytjYnWb0e(d(_+la%7<`z@K7TGHrq4SiEu+yuge>u1LI)LW!qOdHIQNFan=B*vt901bG%Wpnfqwdu2$iVjBN{!epB$q)>dR10@+_g66gU0^~F7MeBJvZ`G;LW%f%A7e3AwNyfl)ltdN{wcN1bU;$*~dvw4@rJh&0qtOJw2dI}z>JBE9wyyzWTVz7{9PcK`CYmjyUUm-Omanq~nVX@W%)T<Z7_Xdq*z&Z{=YHE5o_LozM&L}lLR2bpJvnO$&@t&$;CmMQQAT@*SNC$Ly<(lp-6VD93-qGZg8e`BU0m%+Sk`6<kN+-z1DGs-R%#n6$5jDdi&w4<i92~2nK;ew7F!Tvhf9Pl9KphLk{cFubu&?;(=)H3rR*(hy()2#$S0(zlVt@^qbgy@+klP?gC<hZOw~2WiCN$1w1$PW95-8&vT|Py|JfBNI*$qvmlLDYb{=tPQl493(6!z-^5P6X>1vDpQf393E+p$tLc}9$zvloJJ$i1eUMkkIhq<EpwK^28zK>-?OhRM_U_2pQP*4t(d4d(^7s1?qq|;#*$kJSr=On*LFLIafMn_je#Kfu8E6g>ZX~F~S;Q?UOgi44zaEykVM=gA2#~MZfj*hjfv}e?GVIK=7^(sC4<+0!nw}vxOwVYzjqnCI*n-Ei~J-P^)5!Ea6)OVxmHLho;5MG=Oc4q=Evl?HY!%qD&vcaZ;uCgU^tILFHG%Nb%n4ioxx#@3BECchW19g;Qwvu(w?6#dq(?GS_g>sGSwSb_Q8dnKL9G5|dBU+9quogMJ`0&RVOOto`%}&9Hj3%4P%P)8h1ocZ6uXXZA(5+EUV5$l>9(e>Jie|H9ps&M@Is(GBE9Nt&C7y&t!-9l!)nH4)0Ay|!U1J{5R`{&boI8&x6)_i``{qtS+Q&<D#>ZYud{rBm5gD4Kn@xaH_^ctFEv57?-gZ`4Qv(g%E^yO9KvfAWe6F&@D5C+yx|Mr8)pgT?o^Z#r0-~_LA=w7yiWRbpQ`y<4M%9BWqo4)Nj#rEp0lXYYKInB9&vN?+!Iu50=K+8x&0UNfua<1(a>?VNV`i7j+dgTh^*mZ{GuAbkJ}5S(%QPD$v6V}eJELI%sV*~ybu<LX%#C$GNf;EXOUrouSZ?~JOV3O(e^f7aS`RO+v_uOxU>RjMCHoRuT3fp$Xr%8@8{(*=GrMhmq5W<-X>`qQ%9HWP=WjC{Lg+Onia>(3j%wb15D-kJc1R|v$nd-cTO*Cj6&&`Sxkr2kPg#sL=fzADM+yY3guhl&5mF&5eQSSA)^L&2LUyW?;p*gX1~7YnKw6KcqGFt|h*m*+(_Wd4>D@gPnJjv$Y@1rgOro&(w0I&N%q`J{<(G5<P>EDhKmj|~qeR3P7WZs>D}b_HR^2RKnAyKiXfyB0%K^qRSkC(Sf=L__HZBDvFe|GRMHc)ERQqX3`A#>)!91}kn`S}Gz&f>j*EwU(Hg8{_enqOx&aw_uYkq=QMKWZ`WkF}Gki5y_sKv0M`%bHCrqyxi@8cT2|1wm*6)Q1i8=ShQ{kv7d&-{7<1}|QX$>0O$0^7{K(|vz#Jyw*q%QwpN*p+PH7A`F=5}D<1$;C2zxoFK-i0c@|_(*GtiG&Hv7&m-{K&91WIhNmy1{w8&dS^>|IWZM50IbP9q-)*Qz5&Rw6w35tdBEUma8|kh?pjIul$e<rRYv<LHBP4^$OL#eKM8vsOQ>x#1Bc6)x4|LvV#!=cMiBG+ym#aK#XsVh1W6|NT<tdGq=1yj{-}E!UE1PPgvJu9YpQp`udM*MdI)+$1qM2arrBpUd*zj#xgqB;J4s?CvI)o25X=m?%$BENJuAcRAO}1^VunAodmt{2?ZE^>&bk2{faUl3uS=TZ6NG-<KJ)IQT#D-~U%6}<0GRA%2H=6qI=;2)htF#gydO?#^g~5F{`&2?FMrh!PFK0XAxQc;u^tN)UTRpIq1x$`r|_#G#$e~|Dzrq$(_Gt(oDgwB=FK$VeIm*?cKS#|qs!3EA&1^J!M1bt2=b-B<gJZe+;25HCJ1A{6FBci6(*Cm1EHt^UgjMVq&6PdGKC5fYEHVKL}K!6GpOMP^)=8^{m1LAZt8<@lfDx7jQl{HnSwgLrn05~v;iegj65XWZ}Sqctog+~WaZ9=lVxqMwbd_EQok9g+kjhE$U9cYh<60Edy-M=cPtkc_sVghU{irEhy8{##*+Z}$tw$w);PYuH6OZ`3(E9Q?3#5Mw?$K<+Xz+u#b}${mMFl^!Ay$hGoeknjVXw?-Om~~{R9jXXs?e<dY$Kx_FL4yL#`)$bERm2V^qwq413w*uQLkbUk}z6tw%ol`2(fr!jJiQ#{+`S4}X;G6dcgCuIap&66gC@)4g8J(5ZBA^>!*$f8u^nTMJ+IXgaFhZnWsYWC<VT?_9EluUO^{1c!o8$qCpm{LP>7@ZD@IiH+x0p<N{C-fI@Vy`v8oXLEP)i%)-1DrVSYe_+RvB1pbwmhm$a66gdTBLr+&s7}!)m$rfp#MQ3GiaEN!vqD36U#*RRS6vOSUFb*FII!%g`Vf*GoUWV$g~#fTeEd7g#=G-+{J5%VzB%0duNeCTaqmO0z~%q=gZ10AnZf5Zhw)#6-4W;qfay1r1*XDxvJ)Y2A(*?m{z`rS!@Ez1p5yT_AuFBppBnt{Z^UnZDGmP0nT$pw-Ee3UF^L=|?>i&@Ay~)ln>(g??q1tWuPCDZsuMVmo`9`$kwWce;wCVAyh4Nt`9~2WlUSsG3PL@10OJ62amfh9q({JL_6u5o$UzOB%?g0zEzsEwmQa~<kb9?OeRfbXn8>pM%qRoCOn<oQnZ!Q@e)v|>xfBy{3z}Essi<0~6us3``I<5-ecXd0{D-m5O)xyI`dJUN|LaB(ZbTM5`ru>Dyr+3pdExwc082I0K>ByNeB}%jt^NkX|G`=|H*kMtOZY?rP~nMAuE>b{sRL~CP)3FH${^r6ft=F)rLihxS;Ptv?WQWj&H+nw&Y$q^l4gLY*LDH_!#4lE>+)9M4bLBmBB*O<b(+#lhM7QdiTM(jE9(Q;Qxn<-$PUv0v4(lT3_zRZ0X|~*Fscq98*gbr5z@F_7FUm*LaNydHE8`7Cc%j;P;OD3Prw>%g$nqS0wj3@syE#>HUMdi+C1H*|08|q-}rXp0-FttXG4Vb%3i*eU*Hq+t_7YRpxoWPQ_9HLl!VkZX#D@b^#4kr11$qI18!k6sE>&~$d#efsS)dRs7~#06c~gH&!+yX9A?^B)jnJ{QLU8>4XZd;tJW)kfxDQhNc!m5g#usHi`BFW3X0HTGz&&$sg+4xj9u_TYE+RbTvrmTif|Y%k~$(Cm4wM|ttc44C8*ngGHDeKNdSj`?o|qH=)Gtq_Ek@qKuqk!#Ud6kV1lhBB@iKeiWGQsQ=|NgLM`X_x7?7+>slHTQm@K@MNFbM5)lj}B0Al!HHW!&6~)^{P#sZdtq9LY+nechZ)Qod`lTomfr&N=+%0QOfzvU6)cNh?$Wp%P*467$DZAZ`D?&!}T;Ty>iVq@74U3RL_o+ALjZ_t}&Lc{gNR?8DxlrpA@?G<HaIyy_WE~$LWtbQs^r+Wk>1%{2HiyHB?aLQm*CjpnbK9@zy1I%)&`C~+UO1#$E>?yK7b5IOhHJe0T^2;#VjtMr(Q#d_sRjbqv!40frF5Q`&zp99`qG&r%n^E|Q!-?FfB+3E5y9Sb18nY|{2(`A3nx#L#K-Aww)ATBFL~p_mZW#`JMtr7Hai0};QLr_Mmc@oCDz@`Q{<3<LBeqinBYVrTcJsSVi~7`!m6eVMqP?!6%-4B6G`0fJz3BeY(+&?DQbmlyq6~kR0tq2H3SwQz{@}w3#zF-(5Dv?J`9>*U=UP~<>RB$=~&Z5U5;XD852sSWhN90L2XxLsaPP-W>9=SHd8y*a>cQL;SbFs*y<9j#L;06D3625LFDmxJk>#61rNo(y71(=a30XdRVD}!Fkn+30AW5D5KM(J3J5a+eRcu@eLf%<sctGNKok_8WpxAE&1W|tn1l)Yuv8Ps!)&Gy2vljz+N)mIM8H)+6%`Z|b-_}3u!XIg<+>ua8M~MLtW{YFY})I9!gb&xp%8JdGA=7xkcgNj_Tu7#P8n<EQYTe1F-b7*Q;~o#fl<J%J&7Vw7EoZKK&_t1dM*)T5t}%j8UY{?!6FR^n53N;EX4$4VX4>K^$%CQfj`KUN`Ebx68kw)I46_|eUBmK7vY@o!5HIvkWPnDPAGFe`QDrT-23r_0-e8ka!c9YJZV^Pz-~kn%OMdhb<WTxMMc5TqT_{%rlF8()PW#9sHhTZ1OyOVn*w*K8xe+)34#M+CqfvDDI@fF-*kl`CKO1KP6=gCrtite^<jVo5-5OJAYx*|*VhZF3qV9nge=pV(ktx!m95MM2^0(+3viKgH5F5#@l_zdc92^-bd|?;(<{)SnqP;K3YchaI-Dy)cK`hKdxm{>GtYTdlrd4{f6mX(&dVea&Rk)3yJy$#nv7@~JUVhMSxPW&j#5(hhaWSU80oV+bJNEU<HG00`0tZ3_BL#%%kQ;+^vIaf$r4hIaJqbkvc2PT_@cXn6^-+of<OrI@#W-6CG}=!$uaWw^25{j+A+IzRfcMDHc(_B=6@!=;`cY{i(0a&Rz!8bl6I<e7+l&vLUtCaHl(4#-m-{s%S=0KtSmAyCBxW}-D9Ng@X+8~#Ji)<ela$5N#7eX$nNNj&5_;bPxeXwUyP60luqG$eE_LXj~H1xbnI^9<k`^YO8J5FSHXLceeVyQYm|;>GoNtIxsW~@Rn$-HNHuN88or(}!q?vt!Uk@E3K*Z4L+Jc+>t^hv@ot(?)ygiAq2`RP(dltv{|}Hh|I_F38Bgf^l=@{GpxrQFL5KgwY_A(}QfJowZ=qvZJ=YI0K+DhH^>=+A4A8s7%Fm#5u!=w1#9-Wg(pT`AKB$197=><`xmldfs9tY2p{u4S)KNFI85tiPZvnI&TPuq&&SvsyatV{l*-cGg8v3qvH44?rIPO`fMjO_CG_I9kOhkSxc|YaLxIZex{IP@Gn5jW}HY1!ZscgqjBR5ML92j@gpHKQb`=o8Lj7mA7>!6@pG(7l2gTx)ar$Yk*_-3S#p+ria<kA2YGE}oyw^{bx&SdOwDnnU5oh~2Zj6dVj4EoQ~rAPL5Nz*xH#>R#XWozgN*V&>1C4B6Yxfy-!s(p;=1+i3%*)O_HeV5#T0OH|+BRf+`=S$o@HU!h>hes<KAIoPY#v&e8g8I*~$c|gP<?tONbPo@WtsWQ{tFZ~Djo90%Mi!IH{?RSSrR9I5<5%(2K%mJRS45FEHbMz?H~Up}uaktmV@}Aj%YuMl!7;#26AUV6f`MdVamVs`M;anaRnZ)kWh0Jl>Ke#JxM^V{khuG}@GNSC3B{<#&7(_=q<ff-dpnAFXFH$oB#iu!rBlkSniwJyQJpRz2s|&RgX}uS*$W|sFXj9Wi_V5g2cPr!`>x$Jd)Mq6(Xz<Kv=og?2M`Dx14IP$@?awb=3yK7Uv!R3#ClI=26-X%ibO=B7ut}B?d0GffL?#t&GE~PS&N~5r`g$X4~rEQFqrz;SP9bUkta*1GHtB5*@>q%o40~oNlrs{8K=Yt+JAFXEjHC8vs3Crfi&q%eHzO@@CQKp0Q)rdo{LQ5kaZW|wN8@jA~8iIrkZhuHi6A;;w};{Y82X3i3Ac34i<c@2hM~yFD1jdiE}$`EEBH3in^%wy`rjOtr<YqMN$6iV$4-Yo$jK$+C0*Fq{qWpj1|>RPgF7Iah`}9n~{M!1_quyg_^R&vqXGdBldOIeQyCGtj$+)*+7`GR*qUZ*q?1i^Rv@<ih@Pi7&T2)?Q~2~Y^nCHYpj?xQIu|#)vd9ZnntRck6o!oQq721o69^ZO@~4D>OrH}zxvtOsMkwb;ie{iy-<~_6&kyU+{JW(X@IeS;#k0(s;HeT3;OTPvmZCM{V2Xobv02CI#2IS;U;YW8m8gOaX{sW^uETdA=%xKb<Vt+E*A}lmL0plqpLXDr8P@OwJ?^0L(|#Nuwbf<t}ReVQe~QD659mpZm}A{Y5M!=dwYKsH^**%%$dfX@U?%`WsEzg`}>p6yXW(ia?+nGr*!_@(p$2Q4VO}<j1eJoFqYBi&o2#5@z)MzJ8&~Y#7HTFlOuC?GrDToJyM<%!YIF+Muzb<^*Gz%%Q!oBd>E;O)G>QN>oJ$X=o0z%e?pJ)f66&!M`sG9zn<;Wc}B?K>&Z3?8@Bu?NlE`n$&4$WYt3k>z=xBgd@4Im`TWT+oizHSFiMAilKyMvhw(LwZ$kd35lFMhIPTn%I_1Xhs7j;JQ7pM3t4s|xD1D;QP`E86^V{39<wJz>U!?7k9lk%0@I}yB^ePCI^F1p0xprA97V8N+QlBz9b)NK_{(EdGrDTthK6V(VQ>T))chd~zkeMgL$3D`R&-5qkZtvK=-_b1Sv!*;eJbs*#I*n1j{$|+l6);ote^m6>%+CsO<Nmf}IIDw5y#t!vkbN*l6B-G)T9zuY-3OAosj3z=hWi#;r5)cg#<q$t%AQr5lVU9f17oAJfw`y}TRE5-gv+oEwHvA_jFn<3vx<*SV!4}=lWNuD-PWk8b}SgGHC46cYBATVn!!}NGMlK0vXqE(lT7uj%dEs0H9ekg;W1cMs;pHdi(wQE<xwxH9!7Z@m#G;FGYd1jx~Wx&cO#J$g;w*P<f#&cmw7_Wz_B(NHA8cGyil>MRiCw7sYDwEYzC-s<yn<0`zl-6+Gj~2W{YK+HCx~0O)5)IK}dQvg2R|H)U&uul$k<NWJ4Q~Tq+4Bt9CA-4b>2gN~sog3c!jYRM-$Q<q4VfPYo2W&#G?fWUht)U{|b0a8|99iG!fgz?QCh9Q#@0FY4IOuzLYJp3*sYAt^aJ9_vr??D$~U*i%Z+M*py+09eyt1aKIbNK-iw7*X`37cm;43{B`!zJK24=^iJY4tsia7h@rQk-t0cZV1QC$>58QpxYh#KTkLiu}EYiX*8NBQT*R~G<u9I0-w;Ko4Ux;e);nw+cHuriTfl1jtFFl$ec5J#DPD@9&B()UtA(KJbuOo`mho!bCK4<tVv~V0n>PVXjl^<4#P50Cp=emfMbLC!1y#^TribOfXyZ}qXUgoN+3gt1C;plJ3Kg{^nZYoVLzPF8yXrU3*isxobh2kOzIFhw}@Rf(Ozr<#VxX`#VnNu2}mqd3E635sVv39U@#35_~?90l?H=Rv25Qy7Lg*m7i+Nqt1K*3mRU981w0^NE*4=xV%&B&aux{;Q@wcJqDX27$!Q#_HTF*3NeqP{1N(0nC1rQl7>y5NG21OL?}zrElX7f^zS-R1gIE+RfWC^4(xn{SD(i`XGHF1HETRyb_zGcDbEDL$T2!EQ7S>u?YL!*fL@ULrC>02jx&l$JiK^)N0)@p`1k2^KXR3I@0>e>2^JBDK1Bn(}Y3d(-<+<9aNuisE$w|XQ`EDST^tC9MZl7wMA?sfdbLpakuxo`Xf-?x^@6_j?I*a;9SsIh;De2DRqfCuWj4L)XJd|gO5u{cg8q;NR!3sF5=3*^a^S%caqi_%Qqw`U@ruuPJmZs@=$G_Tp-cNZt>M3|7`yvabHC0s$)LMHW45|P{{Gs?nR{QMxIL^ev!eZ*DXsD!iD#n@t00000<3Io$9ux^g0(n55W>LJ@2Q<P-5(<ulq=8~QqQW|eWTa6<0RjReFd`UC5&##l>e$u{x!h#)=+tdvj@8OS9te^d0|@xPAo`%%{tQwX379xuyLhM=TW1ui<b#PdlfaCsZSmdq!`E$m?n*Pdfu!Q%R1-rsKXs%inv5@{f<qAw)0vW}4LEiIJrwmw{4N)lvklLpfdC=7uOQ#hZVzk8K-ZjHJ<kBJd9QVTU{K(Ud}x32Nq~$Osnwq1h0|a{-^;w-Bchk{84KbAc=E8de^x;fDzCq4z@H7bab5R<n}#MRYoD{}a;pA-$e0pkRa3#KogO93@zpKchJvD3N`hA&7)>ETzI3SBHakt_<(xUNj6hr(@%Fe*LX4jIv-_(AwAXtff19e(NO%e4XIGxLzN134Y(2o`Ax2h`q=rf@I=lOs!=|?SB@-e8@+BjkMXr~ODYR??&hGKVNGD&|ekGhy{L%49?{Lg|Gsak;b5L6HHC@~HlDSBIKw34lw@>5zyd6u9a>2Y}K#45+ncq#FH5S5Z%9`cpIOjZWK<U}FJgm6KouN$Z<i26(1JDM083llKy6tJ3)GVm#S*X%ZH^oxWeNl9`w;vmBkMIN1>oC>36wpaZzq#~*|NQ_4<r?tPemkPG3RiQosfm1$#{qcHE4;HgGL3I6A<HeO1=xVwQ+f=+S(YIKBY%>2xBdwbIE+rA><3AFKeXJ~Jf3ztM3-nX7G^cnYGueaP^SU@?60on)%rcHWE<G&H;&%F0;pb=RB8e&$q3}as^pPsOF(q#8z9h#dso_#sj?`Ge4xAM42Z^_c-O}a;T)mT`1;(<McN0uEwNpJUyJ_v=tymm;IgClm?B(lr~;PR!>vM_!8BN$UYK5iULW@=0c29&no$!64GidO>k*V{h@3dX8hF@n;>a#1+5wV|y4wH-%n>8+a(v^^+pbhv0}+DcH>wD*K@L6kK$(ztR#VK<o}7g{?K-+}YF*jj074*_gtZ|<!xB4JY2RWxfzqDh0l>%C@VajOL#M68dq?wRjl#-8E|4y(D+_-z3Kvvi?!A^yCW6e&f&`ze)5~6oq`~b4R1;Mx3KQ`0KV;C<Ad6>D(g~fxtDgx$*P~52u;@6c<2UuGlU1L@5R1H8T>aXqRvG_SPzpI9GgteNn}q09^vON8Zd45?8ln_O0ZRWouCK{sf_q&LgWn`H8S@sQz#pbeB%x7<H+7%%B{ZVDHktEg`^=C>(nTQPh~uF|H0J}+3-7Bq<seMS#h}em3y(`AkLL>0$(HLzkJ&#N7bRqMZZqaVfqRp<rJ#}cK837lXVt5@EmAD`G!*thb%8bVItK4zwKauMNRhk2`++$(Siry)UCc&OsX$pf-nNuB(&Sy2BD|&aAFQga#QS(x^6>k2lMELc+0k)?rb3J^Ft67`7`2TBaG|v;V?ml3%^#`>$vjT;M^<TbAD@dX^|+x|(fmZhNtRC#r5*=VTnCMPhhPCZKH|v6Yw#ja+S4@Ht^&hMuf3nek;z_^HFqPoBN~A2m;jo?+a>cw+`(ED8J{eI5D?!Pu&B+=FabPS5d9x?6}-k7L9*bp(AAF9xYF6bi3%uJ21t5CjfMdLjjD?Xo)2jqu<}7dl!fI1f-UpqQkfL(k`8icQHVRkYnl`!p7EKFtnfaPq@lGuZHZ+_FZTjD%()Q#*%ReFQFBbBW>QcqIFs!T@MxI95R_hmjtQ8k_@V=z6@@+GtYV?jEkQ;!DcU9b76Gc^65w51sP+g40E$YJE~{ddy%&S2(8kwpJS{Q89-c;~xKSc>lH#2V(Y1Vf%mb6C?^;l(<B`a}{o-|qF=<7w8I>HuX@~x{o2kE4<o8LQQAZO08)&JIS@y-s6lOsf3jMYUZOJ+IWrKx(`!D9MR?McyrG}cl^q<<}T<tB6b9?Y>2|_S?sq6`7rF*!<(`Z~vX<3@UwsHP>)z4NzSMglXk!*(Y4M6XWS9?&ZfGqrT(uIlG_}GFQNCUPJjXe(XbI%fK&i~Q)(G=5skCc}>X*Ly2J~#>hyfh&nyGo@edAS;cjvu*7%cRN7sIuX7Ww2N_$}d=TspCBsYvGCk!Cqh|eNyZ|*5vUNg3&7kYW7p0AtU4b@3Yr~_G1ps-aVk?1n2IKMHL*;w+<1}gi*)S#Tr=EtoEk4u|#j&gWQ$r6`%}fR1D%8{(mm6eL^9z{D^@%{`78`;Rcaq2}PqyIi|Z}je2-oLsWCu^2+4clfDqp;rdQ%QQaR4SO6>14&NdUi;+#pw+`&ex3N-9pUL&1HG-RLb(Um-PQRo&v`yp(d>reES<!=~&HEP5*gxNONS7McvlZvAWo^Nx#$vMDb7Pagok&dz?{2Q0Dy>WLV%z!9WFARt0_9*o6!$q*(#c+~;3v^HvB8R`_9WCJ%Y-L>>MX_A%1M4bN<gjx@hRIGB}(DI;w27yUO7%3$n|$oNw+ZeDU~cCpRE}yp=zcdz)5qz5}w0_P`F*Em4Ja!UkkTyp8R%8t7+rHtWf4{Odnovqin)BTu)%#SF7w`+Q?_`3_c`!*xw=CmjN>0A23Gdk<$FBi1p%MH_j#GZ34MBB9nm{H8GG7^>;wACU|@Tz|E7Lb>zCRFfYxoUp@HEcRVi$_|19to`X`1x^WiOz}73dQfaTiV`_twaZ#ipY{A+1&H4d|EDaq&0nmk{z-IIiys3m#6@Okd5PKvir6`2<10r#PW!`TW!8}cRXMIw<Cob+H(n%LuGCUcmG2B7r$zQ63F7R*m9~=)%8VKwV)a;)kB<DF4{grQY2wP`ccQl@D+z!KdR-e?EN<F^NUE;QT?ih2hsJ3u1dmP1dNmFqakh`96-MUE=7<&RR$#Qy7QdpTmtF7$o8@|b{b}N@95A#+7$zZ5<N-<rp@O3XKQ(4@kf3x%n1}Cb$xd(f|Ngo(Ny1KQo8&J2hE1D#xgr(L|rVV;rVWS0tMQXO5JNf0|OUNbnal4+99PGpF3iD?=Wj5gqTp!}Zkk*Dd4ag*en>DKlFCRFoO{)mrA=^$vWj@yEgseUGbPy`-`EgdU&9xnfqx4Rf?I<a~#$!~74qC|qta^eJ@b7}~fU+NxopCMKX<XLNCZ{t#?TOa8!PdcDgdg;^JwZBdheUw0K<ZxBe1lfnR|qAbQm~^uS9l02A7W-i#7AC(N_MK$!sm5v1hdC>&l(`h%sQ()h+G1E8)jp>3*xG*CWTFY!9PioU(MVG?LbD;PbJ`ry7SGgKys%K8=|!rHcJed)1fy+|4L?)fi0lV#020%YJJ1K-a)Jfya1NwtY*6K2mTpG0{j(&3yTQ~bt7U4i@}6Qwz&`^1rzzk|7`f7TK4~9^pK;q$!GQ9jqN(V%j|VW$J#4je3{a4$-jIK_v`-hANpwb=VW3o{ZPs6Mllm>I~>s1lPG)mB(>Qz%P;+3ahnS*Z8)M$vkRAt$;@g$2^5L=E0Z<K5b3pCnBR>v>*i3<z*kns+uSZIOB}FNNYo~^1c4enUgLIDSSlf*oe^EcpwNo22+_*p`Dcq2;v!l(rS9D-(5lpVd%eF<47`y@Wgrkns;LsFO=n}6^Q_*w9XBz2BOw}xG^*7Ww!GQz*XzjlX^`c&lPtT9Yum{*k4Sjwre^7A&<+<hqnDkK7?<Z|ulHWo2KCHKbFi;eAzT^4d|geybm55(t940dxl5_pBQW0YeEU%10R6^K4;y<3Q}+`%@6-y6#7?E#o=U6;6Ep1JnJn=ZHDVF(JWjJR>`z)wX?1eO7{0)(JVFHwdxI6-`=eVLj^fs&-vMzfE`T(;S=hzH$mi_d%2P>>%m5R0<3QIPG(N`XkC{{6@Qrlt%-@M%xAZ~}-E%(qQ+j1hkg_@m9A7U)C4x#ies6aqb{&IxBoBK}13`6=m;NK81}o+|C|uo>TE{MgN!#v%7eAVm`?h}KsNCDw9I~-7te|G}zRTpXvM|qk!a7M=H@*?`SH%?%6w!8Bf$H`COkOHH-a6FCEyw$%s6`$0Glo_+_e5<u_b6ODi!iE-4k}#Ce?|l=fSyYsuJ}fS54e{u3D-pC!PSdK7Zv3z1N;3kbrl>&SIEAme?O2OpJo(q%iL6%8$?KQe~r_d=~Q9iC2H&5ROFNtORgnbB-0WLVNFW7=W;NPvwdpPZNsGIr8;i2_jIzH_9`w78X+q701?A8AV*EnRzHGN&C=hKt<^>{V89dnT=8wF4<Va3K^dwrw2@*fFV~MWgqO5+;x0mgYqtt7JT?OgODpKU9!bqk2=L++k_vo5#!qnEC6Pp$EPkc3Wv`CfZ`lykQU(!O&jz#-04Gc3pnNcT`rS5I+62Ij6*1w{Ra38FXq4I3hyg(L+6<am)3(!d{`Gz?Xqg9(jjtP%qmD50Jsj+;+{Gfmv2|3hQP`(dVwseFrcn5lKIHBpg)8o{bXj`D6y#Z=0gm!6-Dv1G>(y@mSjw|pVE%t0?aG6U5K{S9_yI*HLxAkkBunsm6&78y77eWpnj6i$O~Gs3<LZXc8~W~TvwD%@!bLM&=qBO;7pfPBT%gV`#3kRLmkwn^lsDCMc>(3ORr(p(;x=ul+;S2SH4<uT6;YJOoo*I+UX;cT?}Dafbfl>NG6&GBgbH)K$yRB$!;C!}`9^g<$RAsO1l^|VyYrcmG9N~Tgq9PGW`EF%;u0#*-c@@iRmVT{J~8M^;5V@_+FJr@KF72U7;E|6J`AMqvTL(^&*#69%J~Nb@#gc)-s7%N2tdU(jLgBZJtxQ|XY9QLwHL~!LPu4CG7ePz%yhaF-<P`=)PWII?H&BTe~ZA1SB60e>y}_#AUSfQUgD@rg2XSd#a(B#4kb2%avxlpU~JhzB;S{P#MSF?Zof163&@|)B>+np?^X9fR0BeLiHvq&mVU0D44b7NmJm~r`$0(+G>y>~^~)EbRXS}ERcX6XElcLmr<VF9NUnys6USO0nT@GpF|%w#-Qex=V^MBtwW6iECZGi&tZ2ukvQ(TbLzl0LxOL#&6SW>(d2|awOrR04g^{>g|2>(CQXfnsH-DX|6ca;I7K0=b%dnwnWRgt&;b}rOi?6O(vpNTyCIQz9?eW;~SYEavT50hdj=gxNbF~CCUaBgRyVuZ<>-K!=2gXW9#5j$iL0B~+_f4HAfT9}mKcRV0(#91L@<2CZ(QHhZvd@wn6_@VYP;0xdnw5ygs=Lme8mFb`z7SzqidkL@ta-^OY7S}$!g!z|VNs!?RM6~afzhLTF8A_S;@<y|gQe*%^tRYK2)~+di=YmNG)^zafmg1GOHU-nsiU<<`HX`FIr41a@uO7+kRUmfqwe|S;^gvbW=t+@(x@2rjcc2QFhoUPmd?8ItRWN|n4Kx&QwVOd>BNu&$A7N{Kg7LiPV;D%HA3odqAuL+(QbX&7`3F_btZtYclwG=IqagKD6wyaZ#oB1(4~nnefrg5KN6K8W&SKzKo31;@=lYZB5-?=yth<607nGq0~tL#f5KK@%^Vx}=S(E>vI{jrPR9RBFK0wy*c$*QAf?8&x~A*er4M7!qoFRvln#iouhpjz5_QGSE)JXZ+#Smein}@tCfhw^`QKX1dOCoDOp4i+IwujKDOil9bGu?A|D#dAw=gO2%bs5f6v3in#g{wOc5akPokg%J1rpatxo6<se9e4d9}$2ouv573nUvIVC(2EZjE}E2b)U_*sK7f(d&%6{4}2BxUp}g=M>;nTm}_xYLZJO5wl}#47Ai9bMgf=#%#2Gs+M=T^HIkFAzFFr-dr$OBDPwhDp;$CDV3yau%vcE=G(^%M<+g5}9q1xtBIi87_!sPFmZURls$WVeN!Omtaw612T|r*TgK+WBn~vJ?T3Jkn$=HO`Kv&cgh%+CKR5y8-h+0NHD!wJ*VyL%{V9#}>v9gYS?nS{x!kH{fqMFa~M7cD?BCL>R<6I%FIOLy<7F{SO9T4auj|Ry}=<17PNI6-JHsUHo{@d2gkqB^I5dB?dtXPhV&2PbaaO%hld#uCC;75oMWw0;IeBIZbCS6A~c)I*2eIi0d>*a+noA??L-trmD5$N8!5w2ZnUHZ~>!a-HaDUTL|6@4fXa4ft`l>{z{zJquqlH1aVC7dqU-(uUgtqKv#$vUJWJfrBqn>aScms0yq*KSqhC5{!FiiWeiTe4^`{ekAHbRZ^dd3sKktrfE^u*cRqf4@Zh1P8IK^{f7uS_z)^P{N4msYGu_#d1NkYu3tSl&mINQ2-HGA$5L5yO}USR09m>C4>PWz%we{I){dN|4h{p%rT%T;GSfV)^7VnfKiz9Ai^)NBQq)F^@U12;V!Dr*|<~b;b0e;S6S;yY2Mm{@yg(H+o%M21pf19q{Z_F_#@ppyG?2X>Tw7cCzQuh)F@y>D77|mK9;TI2IQIddey4W>qEl&yvZ2Khc<`X0!t@ERUpiw?T~&JVs<no(MLfw(I|Zq0uJ~xcryiNg^l`4X#q*}24P_G=^9XRwD}@Vw&T}8vg{h-Bl~wruXeJ0%<XU0PSa2(Ls3KOXZ2*@dS&O=Vy42hfyyFS_u(KIT~wTHtmL#sg(X7uW;>djJQ)-LD9m)~9I09ODU@bV-vY#3u3o+uF&$s#FA4+d380ALk?kiBq>UrSu!M7IY_TwMOdoimiA&R{y04F-DJ*Y^iy-ci0NBwK$f8X>yi&9i7#$EMRJ}B5HvsGl#cpTh0*)be(upU&Og13spB<+8_k1!7)0~Sz=J}WjLrkk@PTXu?5#Th{+LMfwfR;6?t_o=~xh@O^eXR6RLt;p+F=7FOGIC73slte=8Ie75Q;4w>o^vleXs9D@{T;2pS5>l&Mjq(%27A5{RUC%iJ><8SuswxV7kcPOHsC(ApFG3~r0u6mP{rfhyq*VFPj0q-uL)SX^@2GMVUFqwD(l3AhC8A*!Y>h)Z4q6iq%x}D0qu}o#`a4r6uz5K&_O_3>}$nH$i8x{0sjH5H=Q@VBK{J`Z3U5PGfCO5dyyQ#yyr3~Rc)?DnyFH@-fTg9`sO6hT)~AK&o~#dTqP>{ng4Y$pigvvBsAp&NJOA#01xlB>J1QW!&arR{TlXJ;m<QJzJZjWS>2n5;|EAt<jvAr;A+LIrRk(nt>U}h^KNBWjE1K!)Lt3x2khTlZA4UnyyXQq#4Lp&*l=h~i&VnHIcEVDDsEW2<MhR@b2fLpoLiRvsV$0#Pi>j7zfL=&>Y4aXV=DhNbd!qTSKG$A>W8UL!!=4waC14@;n3QJX8Bg^^KKXN$lbKWBj{Y_&aYpV21$sAQ=C=sFKd2=YmyZ{5|D@6bqXv3?|^<S{z=11g5+BhPhSb@Vj=UB(k`+xk;(JgsxoFS4%PKt+>!L9r=eVuOtabw{sRk5N{!%un1k~9tKeF09P2y~0C2@S#(k-1Zo)Vqo>f&Twt67vN2gF65|)0)IT6r`EzSOvp`1s3vCwpN+%70ZMO+4-=NJ?AmYj>f<_-T0dAv$PD;Em9vQ@2bvH(@uh-wP>>P&A7N1e$>-R?LONJgMC{R9X707S>X-h;SR4d<49B1437z>5?dc<5@MU-$qa(r;q;3hR4b5`_fExuB7l-M8-JH|I^(ql^GEb281BRUBQ({g0g~@1S(+3qyWE;PCSKJK&P>BJZE8$MUov9+FMI)z6yNqYw!y9!wsO|NF43H~3nKkhKrZMq7lH8-@PLEowk+oIG+KzwR_2l$3fmUl_wr?nmC}n)SMv1@JkgVr39W3wFa@=5O^g)<4)7!xsdywR1I3m4kK`;jwPJ1+(SUf4-<Y!&qjpv6Q<77QC?o`M?0=q>`Ll%cRfAcWC8275K3L%{~xpg#ywPgjH*<Cf|q(P~oMs!zaN$@hM!L3sC{Sr>Hm0wAK{vn>pId%!x!OH;=UdV^rrBix}96*w`{S=tEX3KgqRJVvN`Ys-&}cYjewA1!wTR1Yv%|Z_0Wk1P{rCjNI_OsYC;4jH53jfsz6@G{Xs2k?_0j+<Lj!9@m1QwLDPXQE3<heRMZU?qq`>a|h9s7Gvp?V^ZZQFyi4u+4wkD{a*3`$vGsMaJpDi%rY-tGZ3K6<Ic<Uvq!U2Wk^|$P)Vd-$F&0!lqG`8cHmPYUM;hcdv}sud>$EYsH3<-;aB(9$i6GQfc_T#7Fw@KOEnxpdD;>GSsUHjw2<enpCl8s7x&4Jw|d5@XXYKqeX%hB?S~l8!tE&=y8@}N$sTG3(b;H;_tkW9*sgap@SaODRpn>`J|B8DH;_mBnP1iQ-sS;nPG5Mpg;hQ-dvUwIvLJ{jG0tODvB*B|l`DDhpogBK+ST<Lk-nK@tR?m>Pw?x3(>-ZxR%9L~Y!-dfuJGYntHQ3QsHGNxB`S>hYBgSiNN#%04WX_J2u-9jUv0JYOz@+@?D$!eb%Y$?%FGY(vfzub9?R-b#_5N8brbB9L@g;L=`w2>ov@`ZN8uWCLY5|j426d#C9NRL{y<p_zcqd6{6ks`3(VrI8D)2xPOR{dQcDjH$J4Fmr6PzE;UF;c7UrPeC^g2J$GD_4EmY1%5ae4H1~ZqBN28PC(L1>>&6nvuzZO%(?@aystaW-Fafdr$|1W5N5B$Bo+SNTZM+?l~02tkqn#R<Nlh;{*6M19d-KP!TEc%n}P=VzWDG*2AupRChO9RBp!=gjdO#w#;s#Sdl0_*D#CaV{1x1jps4`h1zc*zEI&OujB?_vm__EBsQA-iyKpoFDSIO18~e|J1v!^P3Y*RfrZekK{nP@M)m8wu1Zp<vTBl^ZFC?F52z`Zi42jt_Zzsg!Gnqgdw9r!cvJ`bm)*woyuAqVW}|%j3wK)QMqfdE1m`cqvLwsXYooMe5-jB2<pDYhXppRhAuB%Pa?QedJsuj6m@alSI1_RLci#?1zxw6D%u^nIuRm`F6Sqml8R^oiHuIJC(xjmiXx8ysK^}zwBU#{tg@Jtp`vU5Dz&wOZV=BL2=@X3{W4>5;h3v>>*&%la1R8x@m*|g>%{$R|&g^h0opk(a0llkrQMH*$30@U<@DtV1NdhY$^`>gk;CIpluDnSe#}mF1-OhCnC$;ePRO&)y5g-2wY4CDNM7pM@i#FMqsyMXU!RzoIwxbm?<5#u?Xb?3Lpu5UM__Blcwsfg&o_~%cm+??^xVrBW%#t1~7++uiIXHCzv;TW1}zON{m<+ZA3tk!$mOBvj~GeaIL52xZy)uo&No*pH!GzCDDuV{>;mx_h`aP$CjavViQ1zk0hlUfHrm2WeaKeC$QYm@K?ZcT!amf`*5r<gk7=b(1sSB__oUvxkhM&H|FG!D08U7rld-vfpXr>I5rjx{QB4G1B!Yb%OWB=O@7}7YE_cOTo1vjeUKE^fsK^<QhaQ**RN7@lPq};oiBIS6vu+h9x|$B<yEy~XUqRaQHNs{`7V9-jp|~11M92?%FWseILOI?K=f@34u`3{wLQT*>CPm=`a+#I?G5A#3dp?b>Qx4{6^P?Jt(~c6vE)QsC&Q|-4;$BGwr_SGK-dSqs~Gu&TMhOSW>ecGd4)|wKo;KBOVli;)853WbY1C?@9IKrXYI2Wq~9(=mTWPR*&j$fD>u=sE6Wm<F*9g+7W5WQu(X#y?|}Op*j_`8dn;B={IDuSU@Z$Z2{EHCpW#p`9U)wVcLiL6E`IMcncj4+Yrd6SKBr+NfL}*(OlOHO@a|F*Xa+7S?bt{X8$y(cu4)^wczqJpCfSk<E?EwDwsXHH*pG0+^UvQJpLMGS=E)}TZGp*xHMnM_^yZVz*oX)~lB;A@In`YUF*#Uztp1K@*pk0Q$I0C6oK+GC;#wxB_P%R4Lb(uj-HtON>xuOL5}CUB(2S9X-cXMS{|US5#*DD!IEPBQ>O52}`b*gp6C(0zkx^yCV{qI7w=#MzhfVI$2J{zbim>iQ+2UxQgcX$och-XY9g?8xvsJz2qv!nnV2m}w1G^p#>oyr0QgU!s5Riv}(i)F-B|I;clhR0Lf-*r~h$xXS03)w4U<TY4l(@4J`G57XKsH!+XD}%T(|8F9xcFbeLXfQ7b%?lQ?SCQrAkgjas#j9^E+N*<IW*Eb7e>HUM`Z$E(u3WH^ehCNd=#h5STy)f!l$*OVI2*RDH@UtP8CIiS094)>ri8Cz*X7$){O+$F_*^5u6TRIh1+z9TXJlQ!jVH{Ld7dFb;`l|6CvF+r@t>87K&9^R`SNGiq?3oI!~jtf><H1DIk#|Fv*qjsKAS8+u@04W$OEB=Ul-<B?~>+3%tw9<FRrkI`n3QG34o%GH3qupU5h4B9Tm~H48exp93Kdq?8xnskKI_W;->%@G%&)B}alW!^Lg=w(T=_+S)MtYrZG$@6Kibn^1qwMP_?R@3aDiq>`w$Q0E_|@|+F$P{UPf3q~^?u%SUA2b6Fy2Z}1<FhvJ+i+l*EZ4N>sCH(zWha}EW!RQ4Jm{ZX~_EXAbS9xf%OF#S~B6n6RlJnC?z4p+0wxV*xl9{RGCM(zXT7c5U^L6!UAB#|i%eL1NOJ^H3z2aQh-lO}XoYR4H+7>0wd0Hy$F6FCbz@U5+6^mZ1vW#vwbgWg1$!wb;Rp^kVe26S~&9UX;r#Lirh`a%c9Nfls-XC&Jbit(L8Q(I}L@x6Z=1eDOs~DP0Yzz4OopMLy+333C@T5?7>Cf)wQ7#lNw0Sr1y5x;J+I<m%m7fIvPK-V4BqmB~g$RBdeTDriGs?7Y(p~bpu=E5`W4r`9qGP;JSu;8L3bLBxr$$I9=+ybX{CrUgx<U2kZ2dLV6O7W5+6I&rZ7AU>9<&{YPpowk2w~U!r*FM9EvCngXu!1j7i5TcJDfh&wrO>Yik6JSsnA%5RWcCnlgI|(6GnKG;Eft9m?X6ube>P1v9`2vX|ex;6Gb&n?`d2Kf;k0EiBUNqPw$5QYy2iG_)5z%e)p@o_@KT8*8AomT*S@js(g~d(vu{O&B*TdoOXULm6dX<Lie){m>lTc#zN_5YT_~M-sFu}`lIJTm+Plhq_-JUfd#|mDt-&}Sz9Pi4!goRoSL|GnKylHr}GFHRu(|xbaf0=Pc5OdiQtU}8^9F;TX!s0pu*0WLzcYMIeWKqY&t2c5>Wnna41)o043J9%G4&5J|#Jt-rvU?tA*OT5J!Z%PE?S1v0Ia9S$7R~TzfA}9Q}It_xZrwZx-iCR>KKr!Ta!Hr3+AaB6|Ejt+&=V5wKu*%Z|G4e85ofLQP$P4Lvkc@(Bk(w{yN11aAVD{B~N9Uks)Nez?flPsO5r;uJ>AVVr6okhsumiD9ATwHZPe%Tp#K_QN^{e3s{lRP-L49Y7s<<Wmk0(T+8VK}fzq2X(I%<`pn48A$h7)MM#Rp*P>*fB=qTu`&gu2dq>FOJw-KA?}6t2k5I>_i6~ipr5CMK1#&RDGOBDl~>NJKx2YmN}*cPnRI!mIKUfT1f^54E_O}sc{F|9e#`?AewWcIiKpDw^^F`j&xlWZ^IU|8fdTb!4yZtH#0n@o1J!wVtlIk{7pZB`44GMya>BYNtT|*z_MRpFE}DfhAi~m25rn6s!?5K;vb%US7J!+-^EA#WvC4>kIiRqic+QwDTFm%V0FvR!w>w1;7hS;G&k?TW0T&27l(?;PK$OObbhesV`yP_C^V^ETBF$0}Uwj{fC!2!z7aY0OQ63&nBGsgGN}CAhB#p7fY0DcSmPjN2tK4CujA`U%U>-8P@j79K2XNJ-%GuNt<QHqLN6@)SVtC=F!ayPHp0;z;tNMR$ramXZ%UBRAtsUS0+g@Oswl-=7D{9L#9<Yx=Gif9oKrpI!ML0c471Bxw)qX=rJdmOYJKNKW13SCr>0ECM1hGl_G>APQ9ZFlNn~<K0f=dlpbBF`xu#PRN_A+DR>22bheIPTnM|uV@^+z9q*B=0OtkwR&W+R{zHm3Fk{=3d-qPQ2iYj%vA%a&=b8GeKRwzpNQfp0bOy>W;1YBqqZ81-4)aZIP5Z7lt4v(%YZJgaHU{iy?*Wvd4$Hks&%vDC@MRAG$cJT9`t9f>xGrrPPIIRHCd-OC?6QhT|jeb}QEH}E!(vQ8jfrOTzEjDUwGk3YbM7`>`Y{11DgjDJ0rxM~Q8+02Y3fG_@c#~ep<v*D$=ApI%X7Kr`Ah=GD%Ru}P@H^*S`bA-&IDWb0XvW$1WgljDcwknxf$ua>nryK+q_Ty+@!RT26LlARpEFSxjmhk{u&g?XUv900e(vjqqA(JTdH46p7jC&Vx8qgr(s4u*=5zZS38>uJN2C(Ul?LwXJPa}QPUOkpcx!-AgNlm|-fh&)FSurHH%;b&c`B-dZ<W6DBacZ4IdXLTGT8a^tFGKSqM<we|4g3A1a5QHu6UPt0M;QlkTFl*pYYrX2k4cl69zKmcsn}uWg)oX64MwHEDUf-CFB5(Wm1*hT!Uv1mrhlcq%%CD5*L83RGae@-j7KufJ4}L)*HO5FGKEQgdm>yitn@)t%c^N;TD-k|&y)v0Pf;uHQlZLIi$y_T){HC;&ILHG0|DKET0iwORA`l_86Wram-O?Hgf*Dxc6WoM*J6_~WEfh>$R+<&q&euFDTZbtMh!TESGB?bH{V(Oae;(%$3=|%O0Mbt&f=I|{c<r8oa<$`Kt~8D)40f6XD|PJa!VnL!y2dO{vPhCs@Us0cl5cl<ET3X+_ZVT?B&c@>jy^dgkzu=bk&2A6!@`&jPZeAn-9DQ9tL4(<;S&rL7NlnAG@6_WyEykEf!b2X`c1lV9!MJF&w_UL!SGk(clQ6c1G;&z}M+EY-13SV0fA#j^EmWlEF2x{MTDUxl9V7%QNnDIf2_uH2|uv`#=@1jS2?c<|^tG85s>LuCl2mp$hcUsk^KUZtvRkNN{v`X!ob)M$sA>dh(hE48JvvX6p~y5zO|mBw#Oe)lEQV@Jjf;Rf1Tio#?aB(*vxTO1UN#F98{v#mRn1JnW&~kwHs3X>uq@TdCIe&#k#@&XOzvb&Trf)mIb-x17gcqYEuf76VLTsFWQ3X^n_tP)>NJullYv@r>?A;L@l^B|GP$Kh&2QEQr-B;4AYemaL&@eV|J6MHBlSAO~;9B)cJUfAZH{u2|b|QLZ~-g4;;JA4J&=kHzZLI#>~e2mwKd#@D}UtRK<w>GQhbA^+h0x#O|H<Zj|B2s<wadx7sBNZrj>2*|9X20S*0Js+@LJ>PkaZpgj@^Z0><pTc`Ze>V<PG=)pZb%UK_SM*2^x!DCYMmlgH%lbkk*2_*{a(+S$6~KVG4oAq?ac0M-HNE2Jcf@cmFMq3bWsy()Y0J%)fY}B>4B3{EOq2GNtPzTcclyg`Exv;Cr|L%FbJ^(=<wti~z{yaaEfpG$cPedb)EJ8|A0JVyk6mchv+jq1IUxw9@u@G{A}<f@I+{N9?G(zu>&!1xp}T5u(Zz4Ke(rOXAA>r`Mj;5J>#I7V!snD8?Dp;W-n^Zd**MsRgFB>#4A-kTXWQYh0F^A+uMsbu^vSojZ1WHoi3}~U9u9EA7{%_}jg$rKy{Vc95@)kD=B*xQY?ZYCHC#O=Ecyn$FJKi%xSIJLzyT$|$$7UL0Mz8lgBUM?+xpD6!%=Ujndd`k^(a{=0&ZW$WAf_KCQ9^s6<6;poRkN3dyv|lN)J*GI-Jg#%LI%4{baOTG+}w*nAK?&EHy1GPPXNUom1|$y`F(55g$(r>yMx~J0Hm(GK!is)uCP?3aJe~JHS^%uVwc;Mr*HuYl#x&MSNug_{%^mh0R{HTN?AN10|H}fWS%J729XxE5QYoH6K*)Xq{0+>?+DbD@IMmKqV4&a`enF@F2{CAv6E>x4$%Y>`D2k%8ZL3rF(qd1_H7>faa0tK@-aL+Ra$4OHTTn%$7l>kP{b)fCMXpLCCaso@zF8v}Q*?Y=-in%|eb@A8^aTxJJ2AnyWpok`T!noowAZvFl|0%Ys5u^$0T%g#c^jb)v>av5d90|MbPLF-`TAeLbeH{d8+_XR~{quMedl<p5bus+*%~8+hhxv%}+Eqaf&zh4th5!M;%-Gpx9>N-I>dG|?Bq)&wHa%l1Q;2#E>0RYeM;c|T2&(Bp-rwW6X>{n5K6%(XlaFI6GXj6zz$=O&NOPBP~u1NEL0dWxuP@yV`M3A`&*=$X#WH4kQtpB0<ke<paqOP#5@LuB9Zx+WLknE3fe@cL+8cU53vl({-ZF`r{N`dq8<&BpPFh5{BntcBNX!xO7$@4-sJX&`u5y<qNMsDwk6$=4t}-m-heaS%RP2jMgbM?zJJ!@!cJ>-^q_eZuwLbc73}7u0?o_Us)`@sN(v?XL3J@ho$~&oql@OPA2{QFy+8`Yoveyywxalbg-1f(k!YH^|3Ta<<$$FFkr->%s$|wlV<RB{+wk|K2gn4C%%2CkEE)f8#IFW^H>2A?uT~`8P-1@yQFc&t{{PqQ^q9LdZWK`na8OYR$ge>Xf7<15SE3QGV+M`)iJ8#ujYnN3^_5^^TYQ+=rCf$6f=&n5TnHJ*^n-Ox^jtI*%W#VMC~%H>2nfAPQ4?LaA<K@Q+lBw*N6+F`<eeW9n4&a9DiMZg!W7mG4u00Mnk23b4{?+2eQ+JSe{q_xnsf!=sV3jcwGwBcdEW_Y;vKD}^Aqcv@=cRWQ1btf9AJRCmWLQC=~H-6?0Ch9T_99Q0+~?ox>dq43uC6J0f|Ox%Q2z<>vJ_##FL;&BsF*rMds(%B>mwb@B$d0Bu|pQJoDVBU#412kEdKUnY~{Cc0F?Qt(f7hBR06hk19Rm;u%J#4ei@Qz*eugA9`z`#k{6aXIXKD}oUezlqU5~xTB#vB2?q3Szi5n8pfO+z#uXv_lUy*HKWGG^V^v@tK~Mx>Gi;3dSrr(-UdW1N~aoUIbm8xfWF%B@dXfC=wb=q2fYJ3EQCh{u5=1s{ERu&m;0os*!b{Q2HOd-0iJ%|Se6KLeEi*?z_}`DbVf{u0=)!Yw<VhaKb~H$)SVYh5-e3VS`wh5|#c0%f#t;C@juI7^yW6hF0jx3FUqrs%S(o-~e%Q5KQisMk!74Cw83268Q;SG>5u^=elU)(Mw#`Mq6E+D}tZ8vDE?zUFJnV1&^MxrFXbqJT4c-^MMxUm_2B?gNt>XtcNDSFRwS*~YvQV%I_Dk!S9sJ#EKtJrkc;b7kaaj4GT8Y!n&av<Ku!?W8d;|DxY!+6RZREpX34CS4|O@jq;|ZM|m*zG5%<8b2@3Q)qhZZSklBn6#$2$o8QirB-|7{!Zo-;$@)*K_H1&Jlxi|7}EPMw>sGTOn+2IC8zPMGQ95C*{XvbhcHs&{0t|ioC}6ps8DO?mndY78A2pf@M~5k`UklySHf*l$kE+mFPW^bpw^<O+76#-!4?V6nq3#C4`!mHaVpd3xD#T-mp(q5AW#mS@<3+U1WYcy`QW!P55GuaM#?q-;SwqLuj6hpNWvDHw%R*%r51`NWJ{cLtZ)K>s1&;SmqX^amI&9AU;@Gol4iziJZ-D!!bkG6h4-%D!l;Nj#H>aV3<42}6{R&So;oV;?d(%Tns<seYi2e48#wI6Zt?qycOv_fWJ;siSLxnq3}B`q)|N*y*^FNEJVBhUHr`$h#6i5jjXGy(@ipgIIg^sGLKF-n$K*C(-D%M*hsf@`iYatX-tg935;idI<nPuJW@d{9qAnw`$4F*<IZZ|D2Dad<3r51p2hjHQrgD~D)>4%e^>80NZf}<_5J^GK?}>ODT5KHJjzHnTx<s!u7)(fPf-%eKi|ZcA1^yHjf7S50%j_0gN)R~hg~-CA5lYB~NqC|gIVRD%SooUTS10f?Hp!^*JrY%uGQ3H=+@8Wwuz&onw3Ar&KJr1-mX-Qr2M`+iLxhY?)G|o$90krEBwz?K|9hKD0Ytt{Qa{mVd}-AN{N0kC3J6QB@FY5Ryv&g;5B>`z)T-T}jdkAbIP>XSWKNAtzv4|U1=N@dEkw6#U_^Tv<;&ZT*jjzUd|>N0kmTotvI5>IREtO7N-cI9rpyn^UCA~W|M}QXI+lROO3(#CWig1Yg_A>S_6NJ&b<Jf0BnS&GIQyts?ANOv@w7_2AZ}G{2so)uGa8%2#-7@G5O|x7M~uH%+<q6R!r<Xfn2rs>S7W#(5QfY(tdVuf@<5L-bdrHuRl1$A&|VN!OJ_M+<C*Cm)}AAh;f)z>p+2fj%z-){^($d2U%2Sewh#Ov<B~MgQ#x`w5Ct*F2j$$CQYgOl|7j6-uFFcL*hG4>%w>%MZZ7PZs7J?XkCgVH>pZ*d9RONL2FV5JY$kTQje`7wxd@6Qtrz)HM&#+PoU3weFJ8=!cCQ;e&6yCeVU_+I<c`OV^NSq^s4udt7b$<&w&6_!Ibd<4d|vs_ipKdlg)^=RlYGGkFGdYD@Lc!R9A$?P7V>LRSP)vMYMfhBpRO%8RkW@9+V)kO$4_D%P0&HkL6`}B*O!k=MH!mgl2bz}QexSqicjIT7*K2AnU0}bE;-4<r+<R6&=7meUwuvO!eyyba}*t~3dwE>Lw`!fVkY{EUwn__hmv$&pqhrs5z<eH;*B4y`6ma7LXhAtT?C_R=R0zY7ft2w3NeoXg9PxD%xZYz*`HnIKL_)V_QIwDLr_6$DxKW-5u!W}r}|(9GQ+o91Fv||c$O30$F1KgCX^ozRC!m^Kfy}@o$geB-=M1ysWKWygjebp4g~_>6YRs9CD`-wul6)y&RDz&ddk&p{+cj?rNI0QU%!06jH0ngeG7<_ltv+HN?Z!pXaJ$S#L6tdi=1xp8Y_@qF>HqtwjXlr$Bb*yw>5N^EOLQk>7-fMorht$QJyE#dtwV<6USqg*+N%YoXIhKKts`bnKRpka>Pzq=LRvebx$-3*G35lLG3Xz{ZZ-$f&OKKFv6h|pXWE)QUhwR&y!Eq*mT%g%k~*8p}^KZ*f$RfRYc#ZIsZ>nn}JhzJFvvY{0@*s<eiu>W0%yG7TKug|5O@+d=>yq=5&Y`jqK5RR=RwT*+3w%PK59*u>fEJi_#NPg0LGR7(`empwzRCIVcyHVapw|F`~b}?IOdCq{P)C?yJF~)?{2Dd|%n<J5yisun8Gw7^OFj#T(I1vDTGm-VW@adQh!#&_~P5QBkUtSb}R08FVy?AbqQLp<DZ!$w1H1uaCAPns3kMT6zPEaKyb;n}10bW$&F)*O$H`pFUa;s|XA|MTck;0tMM|pdALu(#e;B)*JJfnm*r+Dew?B9LJYiu2KZnQBVazs|4EOi5kl{DUxWMSC(!hLXKp;bUjF-g^MMXR8eF&!23cbmd7)KR`LF5@<z@qG@Tz$6M)DX@8RTsdZX)<YZ|89TPK2$j?-`BV6(d}7J!)E_cX9ww)bhft~|0wcp$C2u3<zsgQAjW{IG_UZN#rf4Hr_OpCSgD!;(|ZS+RIfxyN$<!N70_tIu58T3*y1^t&)LsaQ8@c62^KqfaZ(h-b4Vfc5W~%_v8?&{M9a)8HFdl`;=-sb)}l!3T0eZ7eI};;m?Ju|my>Ra2<((B3Pcz&|Lxzav~;3LT`?{ekU}9?t#GsjrMda8kT_i0ey-^e}?&mt}g&!}W*RZ`vWz^+h8JL9^?6zY_vG6-3XSZ4x}$pVW8{1Wu7sX~uyBjWD(!Ou#ixPX-6&N`3opMzYI8vNh2e@H>LWSOV0mAw#t2;oX|^iKX-Qq{;miEhpR*9pCqufuQ20<*y?KspTj4Kci1L@zkXZ7ijB-`sKZ6K^GJO%y3ND-+IAaGJ)VbayL#jfqH$kK5JD(Rz@t#%wYr^o?B#aD@R<fDE7nJtXWe<T1uZJyoq|~nvg3Yk9p2YRHNNyTDY+^sv1er644RFSKD7r3pOhX$d{V>k8DT(Ay4!d3GN)WXe!Dp0?Ug0W#~(7Ug{EF1&zQxqT=m+u}2r`7Is}a!4)tll3pCVRuhCki@*bUU+vMAt_0!o`0IPZr#NuM8jGiDX(>8^zLs>lWW~Vm#`>%m8*lgHNj!A#M9604qTNfgqao-`SO}~Ho@gqJe8Rc7+Pov-c*q~X6CgIq=K;_L1{gXB#LzJzmLGt*vz7|EJM#@jWTm2~eT6r(9a_nhYB>GN@ZClw4yn=v@V6Q)7p%Z)2;mysMq`&0HdyK{Lwms<LTX4~yy}d_20^tEGDSdgX_rOfMg$4fgBEqGQ3BKraGo8fxIz}X8I9R74qE4ggA+A9LvJ<mB?u}m8!DN8KR@0JUENPWQtV3cE+(a{`ac76!H1*mORte#!b1u5w|o3#?^sXE@Nyk>cGQ>1F3Vhh`diK8cbXKeqnyTYA&XB`NmKdlD2b=#K1@9x0Ex(8*hMp*h6(jZ_VAYN7h{$M4l9fCR;iV+s|&G~0|QRedKolp2RTGfc*#jT<s2Q3T@OlqsYkeM2OC7pf73l6^5~?{lJy@pFkPMy79@DzQ+ccXFf!1ZUgQ%vYtv5z`;j5p_o4FG;h&(T@#y}LMmhSEjp7O*7C(MS;EY@|r53W@s+v$0;dJmeB1HuZk<f!B(yjl7&e0NWW2feY3fq+FH^v43D++hyaCF<DM9Qe>&aVmO+C>>J0&Px$WTy((z&ET??uXfG`a?9C7Fp(wGm)ye=K?QhXiNrHRT4*x=w)!~0~kc-NHf&s(9|F82wT|d>rXKU4@=;xAnXUkOO+lY*t5#c_BWJ*=>@n6uNuPtyfJ|F8ka@r3+JyR;6wm_ehL#%;BIJWwxAcrIHeGB$H9tPdPC+Gd$aA!P9>-?#gphoWUO`f!Mf|5Wdhn`inD{9yZ!mS+C~5}s)BxTTd7wAqpd43GC#)0T+XixiLWqLAeAZWr2KvC5kHLKmf5TSB9WKkC!2auWf0sd)feRtovQ(4Wb~5MECB4Af4EzcHjFbgYm_~*Tt0YOR>r%m<K2x5+O!TLB$B7X=Y>_R*H}R@H4)=)UKW8=dV(};QhaDe1hV->)meN4x(TqRxVV)KBNgIN^spXf8+Zm>E@J%zVvZWfQ=$T=Mq=;LWCnoYlDtoiU(<NZm8x$6{lBqPKL%q4Vcg$UQe{851}S89i9O5n1_yQ*U5vx|Xdt~?T|(-N<vt+%@ew-~V<OS_SNLzFu|(}8uPf)_!R{}L4m677#Uetly@U+Dj!Ie!f_jnAeySE87UOrpO2pLO65c3r$PeK;J5b?Nm))`Cgs>E@-XF*badP4^iHRd{fUstdMIWS|pV&{Nga?kCF+j%4nK2{%=g~dg0{(Ux@&JsitCED+?@rbvbCWFJbg3<L&-QmEacg??QEj+F;<miB2r}(fi;IM3={O-vo2r(OV%N%`)Zv`YU$B<=GW)%&YS+^<AbI6txa<0!Pi%x_2a)hohE`hMX~gAA!YQzlO&-Rn6*ToYEED~D((<<kLeBJ`=V3ut=jD_l4)nHceOjc$h^LHvpbdFkJBUHj1Ibc}xOfb-144>tyE|Q%&QwHvltmEUP@EJLSX9?Wlf#ylo`22ppIS21&N57(OQu*yorHh=J<LLamzA<7LQVdFd??}Fh)fa+gc&L!b)5`(XiOw^-&(3YVq${+T9m3deE}d!bC>amf9CcsDyC~rw56UNo_1QPkiP<YywNI^aT|+ImZt`wrHxI`y@1d~;XojlrWF5gTvSBVHai5c=-a`25oJ*8nRlJ!49+Jy0gjC%_@TQXoBp<Y$)<C0ikuhn<FX_|#ObD5Kx(P)CuPl@=mr|24HI@09=29YzX4K%A8#<zJhY_{t)qV*U8*OH51oUEfIFo{CR?3Qce$+PenPz7u-F2?rqHm~YxDHE-X-*N8EC!PHVMMh&J{*T8uV$((zyAY^WRH{hzESDNPwp^3NY7qj&B5CwN?;{=n)CS8WXHpvkIL_(^FQTR${A$7;j=j6RpIa#k-cN^5~oHMud)a#MnD5p^2D%CjZ_iKc?!L3xWl@BOz;n2J8^utoMU7giF9BcIVN?7fRjzy$dEq##n`a+g8i5Uma3R3jgQC@V^Vh8<C4WjP`~BjeZRptlM?l&z?<4B=s6nD*Jz+6@fIB8|nf85$-r@>E2ODd5XKhB)r>15I=sKOhvCgMKg>~zWXMT?_6gzz8ktDOJ;(O7`DAzvE!2_l&c;dF!%?!1%9S~x~wGKeBCp#R!e>u!OnN|*}i|1R<@uoIRi97rd^0R=xU?T@)qNj^{L#&_8cEiAl&2$CS`%>d%RNX)s$y{jxeJx)5<c!RVz!ELQm4_aU=R0ZS9eoK?9ge{eqMZ(<8Wn<pU_uu6XXZ7`%L*a!MU%SmgIwhHW>wczV@6bYP^G{0sgFK38y=#qg$Rd!r9HlLGj8(~AKQqH-p2bdMs(6t*N5@n9|7AoHQslZ|{lw0L!Un*iacyhV>oO2)3}*OX1Tu=)vP1M+E_3UQcND+x({uKEi)DB20QEv0ZJ?@Y~+I3)J7Gg`>-N>hX?%M5tGH|b9dO`Ot4e`c9SId$beP{PIk-YrGe%{$3fyhLRv9_gOCHjHq4XS`r~3us>pK%5}myDTP+@TaA|pHNhE9>cj@I-!HQM1JdX<M~m-ZMwJsv!&rlky-7q=I_gQ3Gn#bdy<4cv{O!>?+N4AA-^Q0YrC7eMA64iHFSFX4IV&@ad6lOn>zD&aXDW0EY8)2fng5(UmlBHb9PjMR98&cy)e_iKmAc56(yk=d$C>LX-m~R;rsu5o_ft(YEQxBQ3k*rQldivIp6D$ES=3#zM75SgrL=!8b26FO?B1Tj1A)D*+t6x(dfl;vOnvb!a+VDQI+EXy9E`dX*|5*i-;!ZrU<y(_mWi|V4TD2MDW}Z4<`j%aYHo6W(h$aakx@k9v~XF51<^VvDyiD@^_&^45$`ka^+7+Us{}O8K<6-8vMdV9VMuh8B12)U^Lm1({r#&qMUQ3?J=L)DipJGi83@pfxS|74}-z}vg#A?cCS${h~4su5KrjdL@qSL6`8>2ZAzZlvqOoOTSmi0?r#Be+QHC-lEfpZ-8yrq<BgB&M{Ew_=?yraua@NOjit=8#RA>`qgY>^xiR)joJ6C6r@UDJEZ%t9Y5*Befp8wDr((3wO+6on#oZ!Tmzzs(zGJL(doTRvMXI>2o(n=BoXG-oG3FUQbkH^0Lb^=1m(@)(zTf{@@mOap@N#5Wk1}}p2Vh49&Jm$l)xO2JfPo0)z}I%#R)!qLxXeyVHpNU~mWB`m%GJ=P<9h8pxjWvri+BiV;cebp8C+yG<|89H?keZz0hJgtgKaC4o`od!E%h^S1k^~d2&A2nRV-h(^|5Z6uGvjH8A5H-6M?(uxhaJ-R@`pVtZHM>Zs|J@+8Ffx`ubu*YYaW4IcpwRr7?6di#r?F$pqke<^g6+PSLc;9k8K4X7e*H!lIm*l67H8djfDHeH-nqjplT08L+G_5f1QDIDZG&Ad<MyFe3vPSaO@}bzhgk!2#$Zb6ExP{5J5CsE0D!2&7A)oNTWde7;peat<<S(P9vJ<(&@xm?2H^$)f~N7A%r@VG^1g914)6;DQJ15V(&Edl~B%OSdhg2NIlmIk7Vm8=@{34WFD#$)7t6v4;GVBTSXDS@ozC$`J!>A1+$rY!N%E%q>K608)=$K-7(!t(bTvmr}YC=WjQ6)W5e}UaDT>jVE??f*8IJpS_7cI7rhe{?`I_Ep7Ao#Zd=9%Y@Ndv)pT$ComzPld&5k;3&aYRV?{QEFQ>ANzIW-LWuyF%$d4PG8Sw6H%&=WCk$o3K!VLu_Kviv?#=sxjL501(b}+-%%LP&<mfx2pe7Nr4~bvm-zA@dO_MLgxxRG1*$6o^j0JWdiO62NZaw48jvu0_)Va_iiUJq`=2%>pZRtlr?x>?g6ndE0^{->d*FRF9N=nxQiAeI+qq1Xx4(O_X4BecCMqk`#BM@FQF6ulPU7U*L_)&i7Zi?Y5n07%VOdhK$*5<&77YW$iTDf=3c3JwS2Faz%_jsMj)DKD&Q4a)DCbq}|L{SL{eob?H(5hq1%uCZrtvIk_Aeqrl;~45hj<udORtt~c%^eL%LKLV{HcK#m_w8J-seP2*MuV1x7$ZLPNl0$9yl)D<+GM8*w(y+9JPsuJB;>A58zfG*B?~2IH4!EFp%ihK6bC~zN%;iUikaBNeTnBYIG<n9ErKSesAJmGNm3r;m3{Ox;rJFa&5p&AC*?Mb^OFd~m|;ITr+~|@Zj&4)JsVvQZ6M<t9f-umaD!ZoA%(l^OUAff_+%lxx&=ZN5W+DhPep?FhZLA?^haegy~-oi6SWFcOBC<FR0J@5zWF>?bSMKVcbzaVQQ0foW?nr<0hnlLynkK!5eRKPd!Y@%%S}~Y$G#sv@bSe+Gm=!l3(h$I80}<T9-5faBayxjT@a1_Jd`yRVa2@+c|BCzTpN<l+g)xMUOni$dJd%OD=nL-P)UgdGRCQuO|2{`@dtt{(Nk3;dbWS%X1@j5SSecnz0Qg&zPf?zx#3{R!%RhHyKfTvry!nK{}j^udGUi^_As208M*-{@rDUzq^)iWQLZK~8-A#98wB+)-%q^+@h3^Jw9idXqtRA%(G4klB{{yb?!g8{PTe)s@W?9`7TLC#TJWdv%OrSMrU!_V(jB&*+XbQ9kpa(#9LLN>5<0AfieJvP@e=83DR{{2QvT~o76DNF=U|3GB{CQUnaZlOgJ8JtvVh-3c;dKQD)^sjw)pWs%Q32q|I=j34I4YdGoRX7A2i)Kpa_=iE<2tLw2*r+rDvI;{bxBCm^yOJ4Ai;mKO+M}VRm+m_KzigwV?curIY`d3A+p+b-GTRCf6f?)cM}!ooRhIzS?xp7&`fOPfYBzx;`q@$%99WZ#tWP;H)rd{WbEX={!$C+EKtZVtJZs^D4HmAkbW90~oaBMU(ZLe#(npsOQ`uBn#c?ub>d?!n%ynbu12iA?J#w0@wD?R<E2Y`wgR14?J@}*zq^gSO#S?K$c(2L-Oq(5gcY}^ct+$Dp$hELx`GJBOpSiHkzQ2fCBkUFI&03!H%~LY5XblqF@!&!))>-s@15OPYJpk49ELO$O<H+gYfYtbzl;{@V5EH%hx5tXMq`V{Fc&lm4r(m$IMFZcoddkriwGU6px*(47YH=#JmzsEmLVo1xIHS|4>;py22;d+cCaun({*P3~7dt7=q!;<A;<;&?)2r1A7HW3qm2{_U77A^8uGu0gpl3(0X`Z1&eK!WLZzL3SweBy8^YqfEWsF19O#hmQ#qntxJFv85Qp02|<d-#iqbs%uv=6jiR=;2r&89zSoP?q}Z><5ZoNvZ5#UAv;mJ1$-pIG_&HnjQ|TSp@6J_r%-AVO%X5XN$gWxXq3*^->q7>}SMrZ>0F5O+A+m6u`ceI-6J(d*bD>=6_M*)))A$kHVzt>5!248`>fG7;WZ&^9N#(VFRJ<Qp{<$WsBH2IAzbg?DKH;R{yaRs;>h5tF@`I(=2Kg2=0-si%`Ue}YrVGYf5cGYEI!-}~pz{a_;i0v$Ll=I!An5r`d$i&O(n%dh`m!3qp_yl{zWyLE0aQsl$@nbnb}lPwP#F<Ss+YV8Ck-ZJ=F-2h%sM2+iTV?rz(_oj!a?+ec{PNM2u69%h&W6NIt_N<x@;`Tw7i}Px$fT<3(GZ&1cEIiNA(8P1dkz89HaK&eEiTRDcI}K5}bY;Yox1vL;!$|r3H%xZWdG&s~0xqq(=$?M2eyWKyc79TCX$*VE?8BW*ETrzSE^^n!g)B=!Sm*qLxcvJ<Coh8fn^_bc~5A;ygG8t#Gap$~A>5UNCXh^cPh9{Vbb-qiKpCYH(1e!)1WSRM+hulEG?r;O`2HOZu!{*&c@@3!l^)Gb%~~C3Vk=@94(NoXjrkQqU@J(IxBMOt7G&aR=cY;89SpensFFi$|i#{B+lG?tv-lPICHG-i<xUfSL#>Gua3Z^L05OPbyj8pSVDew!*%G!~`^g5J18N|NLxrw$j3$9+Mtt1YTVG{C6(EXfWOx;UfP|(OMO?9Ak9GiDm#z7NwYpUEje_aBbwV-zK=v<}7^MAm2HNaAqk`aIcbJyVRp*bc<p53g`BP`aZN)$Z%TJRo1R0O9x3H>X^fQMOU{z`S0-*2=Jb09RrC>(jvXCVn>A<M~!(d9vw@<6=9n{K&uqafc{-ZVZXiNo85725U3gV;twn!jt*KIFTkx=Z6`aTp#w$WVpqbQ)S;bdp<}{cc>NO)0nciGb|7Q9MD)N@aS;H(JyD*(=sI7nMPR%3=LxBI-a{}odxg>5QOf{oI7zJ~y!nkB|L6tw%G%wP1|3e5roK~@0%FcO|G7Hi$n;<-PqOJr0-4%Q0h1+mD|#8hl}RmzN}&10=Uh%A@IuE9%!~1DqjNWt=QGGKIU^=S3D1R@B^VeulB&g2UPXe@Fp7&+#P778`PZ<7V6v10O<P&`Sk-r63QoN*+5AFzzr5I%aDz>=Rd<1jg&NY>J-}kGS-(jpv&e`YTN!YXT<xna*-en49vppTs}-o=yuOXyZYhGzA$#?ZNGdpK;YUi5PXwsRIv0!TRrVpG8URyuxy!<V7w|B6*(hr7w`At}uhCw#!Dp3Y4|y%QKEe_W;$CBVtPck+>z?V-_OLITX}m@Kv!Z@uon538o>I>%A|22yzQdL4I@NCk&d5~J>n2E?l?GM04eNI>(shPf33(0BsB%&&F;v1;vtn)B6i5=fVfzZ3pw<QC>}X$v*&oEs3g?<#f>l^{pM1kek^V~U)S@oFQ-eEmp^BXn`ZR0ICpEdmRnu@dTuZS&ep6|VAisy>he!VRVr!(HMR?C0>rrtGfSInO<S`WtFP6GUGN1wF^l(v>EFlZOW<{5})HSKwhR9LDRdrc`fp-q}D@f~ZVl;Uo7fL*ncWeio&*N8{sp2Uqgko$UQg9sP?_)BF>{kPnYmtJ#uu+WQ6gWZ5I%ATYAGKH-;w5u8F%mkR(#m{frE7LB6cvi;G4Z7opqnK7B2nMYZTU4mS1%EnS~>FD2<!^eM1#YEsZ2=k+n98Wg{S_D*5ek^-V?}3FD49S2uPr{W9~YDMd!Yso{md};u*;=$X)SMLUM9?#(Q2A3apGxW)eR7tF?vPzOrdHYxu+<Z7J|3JNnXJO|CqYR5nwDH!GS5%bxPno<LA8s?ij!l8S8Wx{?U><f$(8c9lJG5ARGl3OO7*f&{QxRwVwDPj#HXBL?s`aA8KBQvv{YHERLsBD9N`pD*BOLZDP8QjsA_F_$R*J<#mK`G-u5A4&QK+S`9&oQWU+$fUO^RtCMsusbb<4#Ga$ipwm|ehFt2=HJKJzB=P;lwX{Ao9^bf$#dh(iiDEIANvj%Wvgi^0xGlp5sd-TlvCIezEGCUwU$GMH97Pk7IdKoL?#Z2%{C@A0h6=>fB=)8oXM|1U(|i%p-^TCBQL-T2A+hs8WvU|DBXm8K6eo_maPpROu^>1M_@~x)rf+uv@%<JL=aEE8Jh2Out(M;vTWo^&|NP-%HyOPOgr!u)~n=336&H{tWS1L%4r)^-fQL%{ino&BhnPtm{(Dr+_!O^oDAm-qg8QlC1a6tjrraYV$m?op(b;zfzHDUCrc51z>aL<np}CMpe%DLUzZclT+SQk!T`mFwuE_%-s()8VaWC&dVVUS30Wq=vnm-a!9jGJ2&loG%Or--sPQuGEqM>Hg1)vGI0nN~8_FhZ{m*XuwTn!o54vligdGjjp(kUea4!cM{QkbdvgWBDP6VEVK9R~Z=E0mdB=ZlZ{WM$%68loP)M(z(`M+@lntH&}Stx7dzK&kyr*q;^Oj7GIGCFk!3o{#wgVDI=G*xS@!&1pnXpFjRw~8@S2sx3^?aN1W@G-sc7knQpspqQ!^Z4Uo)NJdqI&VVz2^DfkuZL^G`=@I!G=4J{`Qn!4eGm|RGpOWZhSeC0j_!m|tq15UtbLmmjbiM09zFYJ)q~QMh8jV6h0gO2&gXIe%K?BoCHKu^UyXxuwEC<0HAljlx^C~2Ozb_@QrB*K(Sw3eX~sk)D`~QSe%xQAU$bjKY+8$#n}F27E@23k&TkqvLQol!s+h{1*_Nq-b!WqgoX0GT6n_f~?F6ajc9b~bLxtDXanThOtD7Fh43FD~sc0(~rOlC$rQk_$K=?>GKH*&I@5+h2^Es(`MWOOb=9NO9%*4mpDJIbn8^krHr2Kcz$5OsEQC>dt&^SJzCO9hj`*ftLI$d#s@w%76ofs45+!gt9(%lb09paTW7zqzPPYgaR+tBR;48rUC$k3mKsoDBPNMep5P~!LMNIFf6?WZ$%w^uWU1K<DAJ~p$74pex8d@h@G^nV0|htz0zzOcVo?dk+4q8qjW4T!b1wJ=u;&(8x4W|}nI;@(tLx7o#1L@*4wF!|CJdX%I$;K{AxmCHKg40<dR16O#?!8UUYa3buc$OAm2x!k(se#|?psBuJ&vRnRLvg(NI-_ej58?qZtg9rY2V?2aJRjFbi@bPWnar)C+9Ga4DH$1e^t+$-ax^h!7=%*?Yhlhh^Re@6lqvZFiSs?BMQ?05JgHA~-xgvxEFAmc0DglWY|A%yR@LBdR2Y?nQb$0s}nc+y6An=Z)yO_PcT2H!r2twRkT;(Xjzhp8*6f7ok2gTC5sK7`IH=ryXj7MHcfZm?AU#!EyXMHwU(!zCb!`ChCs6-w%_?Kesz;@QIK0Kn33w7E>tUkR%um9Znt8IxP45eI%L!)^2Iv_}h^m6<_%a%+Ke4L2!s5)%kChP%!aB!YxZ53U7htb3sK{v6ZusJ7LXL&)YoTYWwv+jWXC@YYBJ}eGJJPKdU?`E&Jp>;c%v(Ns<$2E!U)|T*x9dFVGv0M{+1eNN5!0Lc2EK{xDTEOqx@VXc$GIkBtV2)qDWs*eDOBQu<7hqxuQe@e|YDm_^r^in!tVJutct@WPYb=&y%EM~&qEnj?7%}b;Q&rKKr?I6yg8i230Ms@N7IO4L;RC{g+XSvR997Q<&>v{Z!hr;X<TjRK-#HXiRU>h9Bv{n8=$)Xo@Zf)f16dP(9lKtdo?ZMm!qd!XBeehANd(!4#vaj(GBod)y}HuWPVkMQ8#jmyYL5APh?4mqiw(m$uUnSfUREhDtE^KLBI}C_8x5mVr|IW)i>mG@kmUbGHmrb1?>**cjrIUEvgNyW>m-rY6P7LV&6x=>MWfr3gWTr-@X$t(jWCpm=CaYqk4Y_)B6%AwK>|@{f!`yg_adWa9~YK~&mL$*Zbq<7ET60%%XQ9;?^s6`>VW?X)%ak01v@}{Fw(BoLPQsetQhzx{9^#yA-K37oFNL++z-pKx*zV(`x)o$$DaW|+rTGR>*svNv3{Is@LDq(+M%Nh5Q=gjmS~cTA5%_)@g~t(gGuU&z*Ax{54J;iPAEwLjJ}i>1^tK;-tK9U!Q&i2Tip~DD1#CNV;#4Ati|11PG{zd-sdyjwROgG+ZP8m+_U50{OIW_A?48<_oUX#&Nco3qrnx1bHB5vzEd%lxmK8n@&5>AJWwBj4pI>Ww-N;);?a+8al|Y$W<6GuM7wj}k&8Lk{fd>>hjA)UmxZ2B%`g=XkIdY#L=BgQ(@DqNDSRyqRieQ>T9T4mJMTfuBWE0Bj&uiFkRy>!j1e(wk%VaomA=A~TbX8}*C9CRykt^V|J>2*4e`b1a-Ci6nxNJV)CN3Uo<0cOEl=c71iP6UG50qnk?Fgdh$;+#N1QvdE?y8n2TmMq{M|*f(W(omKWXXIwqV4O6r8jU39zE$6~f37h#k)4QHGYJQO$^TY~V>T!fEP|s2vSlnOpglX86LIqG5w25Z{$qTroXbv$mTCu?nSSY{20rjxI1AMQ!IW+8oifpv@P0nTVi^t^a1`P@&wRCfuN|p23URX%(jEn)^@bo*JtaI?O`V=2dzVRg;unYPQ3~(3Zn!XG9p}P|%C6>FYcWq`s)2S{j;NSLu<8R}hvdf(;$rSBCy?C}_&Sv6(1{@=#$T*!J|4{hdtpkgjKsZB*rZFQj=JJDOFY(d01^b#$E$s74m#om-dCn<e!@MN>g@id&EpgXTxv0-9tJTX?G-fal{gqQM!gv7zB<PE`>Nh0<u6O&4nXn-q@*^8h#7c#RX$s$tU$cChUB8M*HA@^~X9Tnd6kxs5t?F>y$l#h0vXiOYAE;CL$+t&Ch1fB(6(Z{ts5=k$|8wC!=iydSL~n1~xY6j&#-Bzil-gh0?&0+fE_oEE(XrP*+%uKpUC57vT4z=AbjJ^i4{XNyh;=M5Una5JiX{Ck%pZJxH~yi_RyQP<6Y!98IAt{*}?Mvq=XF7-B{3(oiWc%%<+Ci=-3tc{%wmr^=2pi%Y&bd~HKmYD0Bwhyyi7S=(L{DOn$wcI5lQj}+!4%*a!-57Dt4Fmb7721S;RYR+0@YSTbBu`HRQxd`>_Oo}RrO+8Vu+CCGWxinesUZ}E_oHOr#S(XhE0vY}H)gyX(}r$#O&JznJ0gn^Tix)!#=ARW)fx0gO>!8smEMY0KuP)@Ewz)m*j6$F0PmRBNsVcL3V%Fxp6CmX^8_4RQ<>(b9PRJ!)YbD5MNdctGnG8N6ZX#pqJ{$4-VtB^P$8mW!5I6(qfOykg!K>@gK-#DG>(F!>-S5Fg6ePT4kKoc!WL`~iCiB!MR{FsX6r)00-*Or$lk`t8nFON$a;@`heleKLhGbb;pifq17dSB_~yz%P#`YIHCKxcXfJhfi@(S3+05`>^>g72IH$US-8dTygUCXISg09Ec#Y&?U>wK`%Fj|JgYecv{gG=ECJskX#p(Y>oEDW340u<*a@sPr2kkY%zCuHu8#zP6-M^bbV9GZ=N-)G;_1Ii>YJCeM+}I4=@*7mo@QS<m=O?=Hs|q!&g(aHGT~TGskky%Ws0Par=^9Hs{AmWkxiuGFP!pUmAY1N<ps0!oi=K*3oe6g?VM`i6>Dyz-^M7&s*!)H~7U@+ALzJFRb=_rwS>_4mfw=_cIFQJo7NE#2w96hRE>?C$O2H@thl3O&EvRo8&<qbeI4FK60xJ0Yo-r>bG$Y^&cuJTkw`U<Cn;n}kdHg;xij)6wD}(xLY8)SJ`9;DG<(v?~=#=0-C~6lH?-2(cD;$^N@4WmfnWL1BE<V2>KX*ZNS!Zu7DGB})9gFLPC=nw9O{$6#3Hc}2<Z+m>3rM1h93I-ks#os|X2%im5pb)(@~jK*#CryrguRQ(`p^%p0O0dnifBn)2q&DoRnW^4L;Twb)jLqA+3xXE_jbtldlmh}(`jX|gU451N}~-$D5WHLSK20A#4`|T@Qe1!3%Jpz4lm@VQ45cPbB%Fc)Npl&ZEBF{@5Xat;bUk@S9!4;I9NOd^*l|6pn<t~voN$LVx2_R`}dy14_XFOo*MH6G|{Xx)%1K;INnq0-1FESiHNXNCD-YNDolUrm`OM@hm26CaJ5iL2=lSQwW$#V?adWF#|{@dFlFp46C1uRUL8boC}yd7Au_&UAqRmAJq>+*P>=03pZ@U^`_)rNvwN^b{QtO6fH@Ci83Aa?-#B^QshRCUh*&u1Rw>-Y0gOq89_ZB9j0B<$>8@{A#jDUZgjaN_!P(+26pK9%cVO8~Wz`_gFVsmyH$P7d_V*EG>0(;~Iez0mYC8Nc%NIA%A}#{5s*OQXp(m#eUOWpXP~uzsL&I7@-Szh5po>D`19;$hB040<N#9uCnVTWB=L$Na`uU2r)%M1>bDG21E4LI~x|LGT?E~8rqmOYJ9H73#WLiHX1UTH4(bule={QRHXku_NKN2X|@4BZwf$a7GDB6Pl%=c7H5^=Kg?f4UV@!=Q!b^!=%HvT_-t@!97L@S5k%BeSrAat&Xpi`7bzn0!4xz}QGrc+Yamidr5x@xUlcLo8566O6)>Eyp;0;6ABpu!`>`3?jO$%tqof{p~V-uoUV$8+APFzve_DF*g{a5=P#mX=tW%5y^e!c1a>E*#D(-W9#p;d~)sU{c}2bn9LrFx4N1$G_a+5%OpD_Ki%<OQ*g{*74COb=WsUd2lqk{KF5PpxDI0I5%&Y>+ItGbXfcYvZugRWb?X};q&Q>SX3iK(8aN}NBauEKQ_DHIPuIoLhd*19%S$C)NsD+jQ9nm`0eu_I{&7LK}c;wB#<J;O0n}Phh6i0+nKj6WkH!~yj150AJs$R140Qr!L;Co;2(~ts9RhoIu~M7d+L1XV;h+h%D?H8Cr*>x#aOf6)4TAp2-QBRHxG5wJY1`lW`Bc-@Cc_jfo%pM3tgSF`Px2ruFMnDwDC>NjUWy>(mKkBTEfJ=uYYb4*lkOmkC#b|*EiN-z3GIHZeQzi3pwE#=pSm@sXn=*FZ&U?6~f|~_FWMC+@e{2A^ETiV^ZOH$HhXfQPOD?t0645r;7_-j91xzU}~(HzonZ-ji=y&5e9oTB47vlbs0Jt8kCEDydN%LoJ%?KUNl9!EpDUM=(5eAf8hJ!HHv5NGn{<so|A1hc3z*8KSv_HgM!)NEH`eR$$Q?7S7Cs|<sjd|HZ+z#?X{C2W265W$ftq;<>)&U`WIE(7;*iSehF$G&bro<#H+x_{(y$k|7^17K0W-*vp0H^Wk%DxRWH%+-q+LBrY%|%!)LGUlG-DkFfmh)qQl7wGou-BMk@7OB*xH8fqkr%G9{ASQMYV@RJx-69=h6TP|FTK)3dfT2V2w03YZ4AJ(O99yF{TJh-yRCMz`68Opvhq)%Vum*|Bx+P2S$B&wv{Kx3I9=Jq`R3Z|EGyWy32nqV_>zyJ^IZi3N4vCLJG5{AQ#JKD_7KTnb8?(iXq<d2drR(Ox1e{FLYTATLbm9o?iT*LgeM!<TBD5Gst1q%|YQSn(A6T)C&WB=7t+IzVkpM+$cUTRAcMMCA%17+~Q=+DSxudKf&?(~R_83X-&m>vbfNgW0$~{?AauqlX2#OlYZ#h@DJT4z&i7JRk>duL$dfFTgkX9K$cU3Nd|M(?lM0gmZdM6yi?QNlX0_dDWb#2H%RxB@Ts=24s-3T`%}-B7>ITHSMn=WP9v2j4cNnc>6;4w8}Xt6;ElG4*l+XTxe6V8WBkg(qcx)*ck!vM|RxKSS(raDG-~c!xjT#)-dNU|61b;RC@Pu59UnT!t&0x9fw=M!ETx>shu9up^@qLs>}qtgYCD7%0}hzvn~QU3pxqlQuB<)@X~$ZHw1k>c5!l@C0~u11#xIt9Qp8ER^}*+#Sj9%5?z1Y8A}@YGNX_fib{<(=V~fVF06g^{@qkCNCt$QMTv6q+q{DI*n#$#1JNGu#<N2p`hOM*ZGnj<@OeQKd-NNy?B)XTaZEP)v^E7pI9OUl333iL6D8&e@ei`3{c8!$1i7>oaxwrVH~5o=D#P_t$iCv3kWx)r!5J#-;h%?nawrj)5FQK`LABA|*xKs|Z2WlbjdNMblsrP4_Zhi7qM%KtGYpKG=OgHwXYDFz%8r@r#*`l?NfHAJnZ!J`qx?`n0oqs)nma)SDXTvfkaZKRN>L;&-~j}9Kl}ezPN9fBhk%fmb!QEYJVYo)cF9Hr6Wst;OhwHpuS9Q;t7x%m=Fx@vntwOvewH-a&+?Bf8^v&u#(er6F%a77NFF2B2UHpg>Q#vLNx&TW=bbbFlinKkdQuDIizhxnP_UmWV3{d?IQQxN0`#H@iHFhDJV_BN;ToiRGn!VgOuG5Sp0moX8{4BV=&R8tUiZNHBjbg^{VjhOA|xj12stWoZihNnb1XWU3N_dDG)Dw1U2}2GGS1LaSUrc^E+^OyGm4%$r!GBMt~U}V9`dSrS#~O0$CoKva+&{xW^T~QKlKvURO8P?X*3tx%ycup_kSoXB3y3OcGG<=5T)4pBu*}4lNn1YMD*IeLL06aDc5xR&VG?>8wq<0pEikBTB}gvs&IBL7s)U^`U2Ak(-YGwe+WoNlVoDRv@qn?B!tUN*z_r$<lB$OYO*bWa6ti*;pcdV*nbZG-_>Y`7vbHko3aYhrNaAp_Dh~#C$(1ya)9%DH4c)voQ5zcdrI6|pw)Y-xn6;E*uYJ@@O;jgYeTi?Hgx3poG_Zr8kbV$^BnrXW;8ccNLl{Y<1`L;c|ZfK-KbsgB@v!Geqo!FEpc#uUJzu$e6Sl&cLv~N{d8s?ZC@PyuRJM00GE#MV>}|R4l?SmA<|X0IW-Z>kSq*;9AMivF}?<e-v|I1G06c3gBPiv7<V&2{0&IIZ@c22u^|313IfNZ$QS6?Sa6jo0Q`f2t{%m6?9ac_1Qr3xO5_bTAdOZB2oS)+6aWJNTobPkY|al(<IokaiF>_W`9?qL_aL)Pz1&SonIgB8k-LsT6JUUV#RJj+%>dE>Tf>z~r6S`5`W^~UC^*zxS;l6;>n?1!KRiAzkO=W|asDq{Je<8S=b~aIZ*TUDA)7pd=a5n<J`~nH_*RngwX2%$J<YdXQk|I#-E**gYcKwFf6l@X@ry5~@^U>^8Zj1w7n>8Z;k1oi_SERnsT4cDqu-MeGK+U9cC}^iWX(sVQ}nLfOy>2D{R9pm*p@7QkIO+soJ=x%GsO|pPN3l9LFO|V{%4(bJv_(*{jVP`ebV!yertdGa*c)8uzUfEOTv;-m%9S&q=JaN;~>>ODJcsR4Qxa~Nk3^iou=uOzuL5W@`zD5Nj2L3OZR6kRnj@R$|{|rQzTLENxh|0pZ^&58H}X5D@-JHw=`#++JpP?|3i-kw+r|*2!mNb(VaSizS^SbsnN-$4s}554XH;w%G#WNQ?<eEE$yw(1|@wieBmxdk33q>HWi-=Ub}iK?1yQzO=zK<EN8^h2YZ<1GxjLD=e1KKDpY71l>7Q0(J2CB-A5)mn<b+HbE;EmjSCtIB$pg=XgHuKf{kxyYZ~-MZ&U(PNB2~dF-@kNX@-Q9m_A6<T^1h<1Z?2YK?8GO08R#qg6lX7y9?iY>nM9y=qJ}t3~;w377$==qRRap_b7{jL}`6ME*{!7@!w1)p5NmkjH%<Eg_<Ux!DkjkoI-{m>8PMIG66Ts6ArFy*Kd=`f8|{;mz^veR3==xn9@K*z7lziu?P|QU4PC+PCgbvn4|ubg;r9pYP2*rJAxXVqHE6bl*WG5LU?#_RhDJcslN&2aEbrq-ri1WM{?4iG5&>dcl_+ba1+s6SIzgwu@RuhX-5(SCL{%njKbPX<lYxD$)(o0=SwNO5FpW=Q{%J~<z{Mbl_<V}E8l`Rib*!K$nJlZt0;w(Mha4#(`SRcn{Pvu8byi2zw9V}YlP%pt=$zRT~`(VBl&IUGX9LTBv|@uAke<W`;DXMTRWE0lCaL=2!V~0wd769;AiKpT?hn1XrW_>f2$yerNBa>MR)=csZM8&r1(_PC0Ld>X7qG}pJs%eJwCa5Nbhd=-v6QqEe6x<#&jlk(}lLZNfP-8jF&tFjF7CfII6h<0CO+^7$PJRiUb02L>xy^9Q|VQo@^iLOhUG8A`42}v}wmTMBoqCILp9A7=n#3nZhuTgNf^B^Px9~^4g){VZYLD9X~Wcm1N_|#<`fHuYH{tlCM8<*fBR<LBafO!mW&t8Dx_OA8euN>@4cqs#Z9>9dgGoOMXP4VtsabeT5|diJt28D%3GOU4@!87(o4%QC&=gi<(NjAFzz&9mveWh}&gSU=$uj4V}W0nny@}2~Lb{+}8>U>gmBVfkX0`VELA!h$c&x4~26c`NJp%`k+R5+wKe)fa;#Kx}z&u)qv}sicQ_Y6oZFW3lD##BF%s8cH2NZ!cNTz5Vv7b6;Tt<gf~coDe}M-+DZa>nJhW%nfz3wQ*F;JUDSyKWzW}`t?n&YLp=r6Ku4UKLY&3l8kiGDvSh0?jL}<Fgzn@FKrK%3OUC7<Q&GZ?;e)=OeS@{oN=axDvt!#rZUs?9fevEmWR=P)fZSN$spug#w2j<;xh4<hn$c^nI^w%{m-}o~hrqZ-I!|0|%+w??Cor=Ez_{sCpdki^^0P7=qp?&WL{o)%E$34M`P~f@8y(#;+g`IZ=!=(^Yyw88EuNf7MD&BJCNU`NFXN6)pKQiQy*fX#gh;Jeg&HDZCtQ&~c4>+C!MV?*oxIGS$!XkQHAYt3a=o;>tRi3f{n7rpJY|C7@t4#G6kt*}s2w3BvPQsWTxxnSsfa^b=e^{Kj9k&eUPbSVR40a<_4PeXi@g<Cr*?>2meC$B!$d=AkhM<gPBcAS<jd(ne2btw?=Dr-=$AK!aYN*LY~zIvOe68bJmj<Z;o<2+-|951627&x@g`X$xDPqwc8e5j{~#ziFBT_cau7c2L>&zR@Q9*`cf~6YJ`6Po8dk~Cv8}h#@H~tY#}x5mJqD3kU%_$hlN*fOIw5s{@XMl4F{C5UJ*Ek?F7*`>giDU<0+IC46`r|gu*E3iF{dVm&L^yD6m0wi)L9l8lvz|*j;{@_y?z{-^n|D<^SErnsqV>0SRtk1fau=SVNNO-3EZi`Qfh~8Spf07Qd18Y;szB5$pBD>MmilRf)>K3IB)$L_*65m_Rd(d-25|e{{1iJJ}RXV-I4egktst~b@yV@gZ7{TAVK`O&j<eEL3pIkSXKCpZ~n5F>U2ZK9RA$SSE-F8g^Y^7TDI(!Z31+2`7x}hei?1wGPtb<)p^1q#SAv8qQ)GCgqVa*7CE~rFt0`(;6l|2kUa#1ch^;=aZcS6RQOXciQs;N$x$<UF^)F+KK>8{ggc&UwFu-ceZi-}QT#0(q3czO)(q*4SPZy{!r%a3RUX;1cM|CCQDKOPnbUZ2jY|-IsuI--POzf|*~{sON*LQesw(jyR0173Ed>Vcu$#U)G+&#zi|_khk`np<D0ww#lZ|8r^$g45C?1Jqrobu;^`+zzw$6J6%o(;-@%!x4896tOSX}zIi-=5rpDX;G3xL6y<4+SaEy1Q`AmPiFbU%Uh2bJi9?lT?K1R``HU(SQ@goM#Zct$#e;vM}O>OgMCQXPgj=lPjI!pJJ%{(jO9&W(aXwGHKyiBh+y5K|!GGnaD3sca>Yll?w|$aF*;b4+f6cl+YI=fDAFT?rVMqWxaJ)dFOfH3-IpUDBsM=rh3Tra9uj)^R3Mobb0ju5oS%>Pc_Uf>cE#@$-pzYo-gQBN^+L7#wjpc5jrv_s`@lcgCmtFZBj3KYKz;e=gM#FIt6@2t^%^jNM6v)puE&Z6cN_PK|z_T$;MvE|z%lU<tA1)JREj+U(#mYVAj9+6+pGB1T>qjveRpk${chWX1+3MpIyxh<h@alfenWTWaQ{m*g{JlO;&F3as1(w^9Qgzn7TiY2fGlx(-f*^p;DaKkcLYM6W@^f$h%v-QK_0AYG@90D_>B^%FrP*wu2edY=SMT2J0<23eFiC_m(G^dp?IkQo8peAOo45M1_^+k5A298i6K;6jpdk$~-1s{8RO;>i0M)rT$b(pxK)mIdn-U)Cn{O{LiFlFm2b`0VhMb@$o39<jY^I%h43(l-7z`aO<X2S-{}ninwe`N0lp4#1#NB1F0i5PoPM2e52VX=rHb2@c)U{;r48?XZutbPv`h<yL?9yQ3*@4n#Q3bTP$vik(IwpE>Kv$G7^jc__*CPD4#6o|pkLesj~G)~K_Lp*|cXv`dIFEBnauUZ}e35!8do53NZg5X_6y(`r3(Bopxbx)AIb0YWg$f&MY3+Yu8{nLtkxyB&<`pal3e9jN|TFV5{#FG4#Adi4#Ob?%pjh3-y$(Iia^-AN*yfjXmeQtSGiD!d47SQZ#uIX?U&ULk5O+~?XOHl;cbM=3H)HN<4UGo&8R^b4*GGF#GRbc(|_5sr|lm2gTQGD5uz)~~aO$iaZ($q-R=&J2<Sd?VnI;|h&ixCr84ax{2ARgp#4T1~NCiu{Tl2w;i)8ZJ=ek2Q!W(Tsd>A`bVF5Ft!E$IBI7Zh(;%1n31d0YVMswROYH$D<juX}L|8<K&j7&XLStl}YQX4;Ecv>Kx$%hDI&+$RHUM-l&(Zp0-0cElGH~bLi0LzIS^x;E2pLdyrn)8>bP3OURqk>$_WVZU;N6FLgqF&Jt)KnKONdXVp=q5Q^F2Vv}MC>FSxt)%K_IbMFS=JF?;EFJ#^DNze)TG;%DfP)ouI+Q`}k1oa-Ktq8#o*bkcLB`%5`uh3|P(d)q`blOn3SSV<H#3f5u{WN#7M`*XP(|W^>iNv>Sc7^e~by~q~F@DDl8-EUt=l5EloO<=YoHCFBiLh-YYFqMKBqky6a~W^yfG%+11|<OFw(X8!llUqvJ9j<#`<f~us@Yo6xfrRte5Kc1-%c(W`nlK({SV3;zWMgejlDO&3GG!grAc|2GL;6`2VC{Nd*aGzHbP-_<O{uy2$*o=X!N~7-Vhupuc%_1451P<cx9e<Xp{hz+HI5a5JE|ZhE%;G_I;SsEuyMbH=5SS^Wt6TOe2zfjcc5_a2w92Fj8WGHV)!XCU}zNljHZ3PY&ju!mX^IUJSLPjtF-YeKHrF?lBDUS9Tu;o&bn=N%#^~bGkBNT&j=oSBM>c=teDH`Y(@6{6C)6+X$T?K}zJU;ECu!o+~()oRk{lNiHu_A#(!7A<c1?AJsc$ED>AD2jU&h-GbG-MiXbn{78(Uxg+bqIpFPHqGTj5h`tlfjnbV##L4N5NW=^`=SXB45ziTiiP@?!$NoypAdzZz%B@?n++)B6BKRO0-_Y@GmqMC@A0oqHq#C&VJ`%l{C(={ILUQI+(SXH4Mi^{;#L%(-hS7w16VItJ&u<Rqf4>B*To9P~t7Qi4lbG&c|BV?bdg4&*fE7J=u@*Ol59XICb7M`+T-=$+F9ek72=iCoH++ogK(8gcL({|5-H2x83dr54d|ltT_bF9*7_q&Qq)M)hQJ4+VOdPp<Oy2q{6%b$8yB*jT+o_C$LCaf=`sMc?5*N!$Wu$?8kY~BeHxfwE6DfjwHv0mTVW6Kox5I}NlQM`-+stN)6yuhWL%7%?DwUB&UxckN&1X)}`4Y?$D#Y9u98+f!NdI?pg=uB)h2uI)e4_dJvgJAJ@pg-AF+rGWfJrRo#I_$FezQzRFZE0eFyq}gd~VZ$l7k&*Noh<2&I8g=p)(0qapr9%!=Nl^>-mimmlFU1u{&y*l}_j%Ylr2ZTIoFK!4E+F=!{E(WVek`1|{Ni&ejcDh+#(F=@h-pfP=BaVLYC915aW&2B^?wg$~PA*}_zupNfmxUse_qP@2xr^O5~z5<cySMN1d44=NEBUwjuiJkRj3Y#xKXS5ART*l{T<+7qLDI-X1%&gPqUlbbP}@Tp@+59-Xi_vTNL`qPc$$piBht%wV1qG*P8!i}J)I%*n%HmX?_jwtV?3MXi>9eRFN0PU$u;<7DV{P4E*XzH)hTR&gy^KA?%8)sd7m8EU%f?(8lFe6kTR2yMPoF}BT%^aH}DgoP*k{L;8?z7}+<G8G;D1wmv0(wl6!eT|3Kxe<<uZWSVx-$zw?UN9dfZlqtrJ{L{bXfpgGn*BDf!$Zi;+a5kG`gVh>zHE2<A2LoAFPmWI9>OFn-OQ#<$=y9u79h^D%kFZWuzw`>``PTkR)h5+c+uMDrPgZxT)o-1}Fd#b6mwTdSWU*LFS@vP@@4Q$d-sO@o18rlAba+EZGAg!0%O=_jker`@|PPap5d)EAe4WPt1(kHb{{AKV9Z8doers4D)!ozdIv6uiO_(TAnhn=0h&{Y$~_}HiX|^!qJ^2A@tQ~7=CNLMDZ0|o)K-3^KC}#>30K_Hu32Vcfds0Tygl`Y&h%17`LaV^6s|-eke=%X9K9($XA8#0Id8}d!WW8`=2_lG9IEjbYw(@Q)X@^_YXL1Kg1Jzr(TB;j+|uYCw1+(lMp+(fJ~_7r54ma6!{;(jFg=z)n}GoK^Y{Q2-8mCi{D5dLvLL}gQgeC5WhkNc_-B0#Yg*Nq3hBWu8Pe2G1o@uutSu8ht5DWIJ`a{Uk+6dd~L1pa#xd2SKP6<>Td%wp-6H|dR{OUD)(Juhc^*;4}h!}Y8DLqhBm}oS}BjGJ1q+tJ-_q>I}E<M$wpFO2}Oo95`_ALO@b>V{$XnszH^G-6t#@yF$1suDG}bqOzq8j?9+zEqEm1tlgjUF6O!N(DJE<1p<fw{Cevu3Om;p^8OFvM?vB$AlJrxTYgB?bz4I_tp_9(=Q6CI2_7~W6q#){!Q(A|j>z#yjUnFuB=h+;(Aw9xgdx9ZlrTs*hy%F8ERw62X>s&;4oGWbsuOQ%+@*_R*Lxa5+em_2i@&)~zyhNIADi9gR`VlFO@xa>z7DzQX_66G>6gipJG$P3aFw#@Zf~8u?c5(0G5ZkCuE=N6IM~oQvL`Dsl0+4}M)JZ9K{#9BPx#um4fak$+bdfXRb*Z^LB_Z<Ntd58}bmw^gV78g4nBj9_I@4ua!JwyauM_u;LmC(e&h*e@*i1c63}hq`&PYkG3JmiAfG2O*B}Gwvw1Qkq;8s-&0K0KN^hm56W*b^I+fV0?PN{s^`B;(;^HPrbc*i=fz;e(##!Ifv<GJ26kj40U%&x?~1_G~<T?MYH?y)3il({#xu$eog7W47*MECBVhVT<F+~mbvI}u?XT0|S-C!YASp61~05Npjz5~Vr|%4}xl)N`^dS*qMijZO$@Khq{UnW|?3+`jEm$dQ-?elpp*@nat}3>@)PwFNs@qW*y`sCeZe)K%K&{Da_8-~tri6Y9(|$CqyyF6Y{;I2oJEHOtJ~;6CR<y6o=%r!p&Z(?38mpsLTdX}h#1NrP!jTLFMGfpN=eCLwz%=WUjj^Ens_<*sSB&@ZB=+WS9tW7|8-U29@rbkj;Yr3+(B!ql3o*SHghe$0(~x^S&?Xs@`(Axtn>xS+uQKL{f0gJTORCQw+aUOtKm%cg{CMR53ijbXxJl`xxjb3ng*RxN9pt1Y3kZW|8DHp<X78D0HU1tZO;cOot!-0aQ`)?QLoEN9^ySdMlfS>^XktQ};@BsZV;L^k@ph(jA<S>H><HUS3vtb57EbCCRp3I)wp9@TTbhAE+_!*E;2YqPzxz(j9XUA6bZXb)68en7{z9fT#-&5*PCfJN7CM*@Kifi4-b+a)NOYRK%d<rCS&#uHYNDisRs;~3;0)?Mi~?4{vJDwfJR^rYT8Xq!;@BSQu0%<*JDFpj3eU^I_wa0QILrRtTUC2ZEcSD@?3gxjG@FifKP5)(=kC<llIwXd(}nieQ}j+BnDIpEnsQ!il-n2j0mj%LOxVOF?E!mC@0UQT+l-o)>c>@#(vig}Dg<wSx+u?RBPi%5na>^Ef~@;Sp6N;e^NTsyuZ4S+!q-u((T?RqrS1{p21IUZm+;yv7c)KLGe4B6Z)?F7x#s8AesOa%3M2zYXgoGNJfR>|D7^U&K*e+?8^b}-Ro=?^KLOIKl?c}-{d_x2QOkPcyMc!iaegg{eW!_%{FeHhj~A3!hq6!)jg4g?~z9M!eKxlVZ6>DWQR$EH5m+y^x>X1)0>UZ*<$SvN?JLI|%EXt;z7bE1@$g(e#g8`77*0OSLR&oyH{?<gY;)I}AFmxx?Z0wODy1X<uS+%S2l(v06i9ooK&3IX7|w1Mb=-L>&MV@XSGj58oO=60CK2TlZZL1^h9<IJ-jM5p~WSK@JOWo?Gw+Cx$FP|ZjSW#<y+iNq!hvRR%AsFuzm0Su|g$V7$RB%ybC<yFKi-7d|qo`Za1c&!9?Cys^-(6|VDsAc$d5PMe#TskN`2o617j1Uxc-NBaJm_-MwWLw}G)9mhvDxk~PxCcU=^y|=PeojOz+?*)B{FFlU%P62j-vRn}ugE;51(P5pV;6-Ka$0Fjxdw3WW#_0%SjSmy`IK~g8{yAIUEJaD^C5?~$de2<y5+L}6Hy-VaV#JN3*mK4qb5WnRT^3nXB0DT6a}3%$_ckrMhyp3B+9H`Sem&Wzo}}UR2JMe@IWpCtD`%?nrV43l>{<SezbldrazgG69cq?jK?!D_tNmu%jp@teVu&HRLl>towbDB>6L^ziR-yFl`xG!ry99ud?PTdQ#nLGRskriGU>r!JbqQeUEG`{%1v5w8fKru+jx|+rt&My!c+H6Fxs3Ym<z3Q^939$_@Z*4zMaH`nE;H~9RKLl)#+10ONnY<q@A&jzzdztYk_63SUtQ~5Aq<C*1r=q)(8K=*`lD$SAx8#G7cIMPhU!DQ>V`6JWoI~11xPz?M&M4Nwxu4)r7^tiYFFxvbm;!auQ?z>p{%P#{JpTGc%*TWr)lNqB`2Blis$65&bAv@hU>wQ)~hkmo?~8RYNqI+c+uKTmy}Uy9i?#<u3v5)*>vm*wh^4P?3;)3e2J#w?qOzJ#f2eS6-U1VfCKa9zYG(qqqRxRHY`y_vdcthCw!5$1!ZHwT4k4@B`@YcuNBJBrYcCk+cZdF;-_&%Ni5Oxo14YEeGljhmxztU)w<TVjF-K`5e<coJN?Y)~t57Y}5p~M9+zy)(TEunPxC+?Q@6LuAjh?4M#;!gP2aCp(#K&r7Y4K);nT*qqKCrxV2Nzc55iSkN5MdFo;MOuq^f#VnR+%09ZcsHaHX<qt6OD&$O2#P|fq!O~`^MnA(|5VZ`DArK_n26F9ZP#)z)zv^`hwr<^2`(D@>Yr<N+?g()&Ak@0`!{6@Y>d4zqb*)%4YKN0QDZ*W;VOI?YbAUIzUJzB4q_)gAhJ#d$xFco#t7wFa{KEulDaPKhF;lN0*kfK_2X)f9QEfl?{lG%gcOiH8C(ns^OnGJo-x5TR&0pr@OIU>o3A*oZLoQ0avqpKs9qTsvLDQ!DYh1V)Pk>y7TRz{p9?OZX&BSH-Xz^aWz1Z<7bJXt6D^i@Sg6T6zA45<19h*buTE<L6?(=83qh}goC`AwQ~^XRp-U`FA<jR@RiykO8M+-A3hn!a-4Q?m>&0*^<Bb<P0x_{xU>5>)yWVHj<;p^-ovLZl;#C=q#k3c`{hKV{@GuY0wtkr`0U*csc0#-O1GD*nv2ZiTE0usYDFE=Q|s-4&i+gP9R!Tr9GgRVB*<$2Iy#TYYNJ|BW47fD;MO9e=~mz?ehsH;lkqWdb~)hVn{?6kRJK!MO_u<U-;ox%}gZjArj@ki@?1KoB-qECNRffVwcOh%P#_T)|lgb>6*ttcaq@>1cBvGlVtuY@1?%Ls;sUKiTa)_(qab)y&wn`=}dGV)E&58#+FO@Wj!PS4p61yW*rq%?J=Ca#>7taNRsOY#0KE*@5*&eIN!^5YH!X@^#$5aD?>e!C}zQk4Pg4gzg$W?y`gok3;Y(yId8`%d5P;{NFj}^rshl5V7SNl{WxPm-FB7c(n{!HJ>NEh{ArmUu#uXH<<PSTu(|<Zb<5d+N)!zrqHsmUg*|b8<m+MUCwxQezdm7dp!Vh2s<rF(k~seyzk4d1Ywq#M;UBYEBS0ca}+zUfpnT}ua`}ebT`&pSmd~O>55A@Y~w3zZb9@fpQ7L6FPlF#4V6!#l*?O&!328{pV#$Xv6r@@m*->??aJa^zbqM!x`25AT{Ol#s4y;%|6D><-jhDy4nx?hpCJT~P;cGGf!Vyh?R13&?4^k-BH$qrLbO?inb*3y2vz!gA>@-&x+><Kok8qOA${<?5CRA4u@J9=I}wdUTaI4P??Hvk(6ND<aK*-;p6@;SMtQ}^`Q{UHAgsOjD~11;>{Wz>E^37&4)>gqpe5jY8<zDSG>><1lx&%I;?}sXcm-|5xH=R6;$Z8D-n&NQ)0{HVk{)MRv-HhkcU{hO^yI6}^(OWFtI&>~n-SA0Z>I>z0I&x<HAyK7f#|*Py1q?Qu~h|c2>@|C7XRla00u5U`_mwd%uO)nhX8xAyNi*B3E<Hod{MwIDk`eGam2bS2LP($2AdZ78OnI5GHsPKRA_Re=dv$Xf$W1w;gv52@kQW;#~}vuACLkLj6b(=2g9=c^tig;2DYFmFx|a*xgV%-8>qlKWgM$CBiEbH5Dc+rt`(e0_-G5HUtyayDXkV-5l6!jSDR4n(b{mbS^9P+;j8|1v6`9!-c~bs^Ap$l1AP}8H5|Wfp<*k|t|V3iT%HIzZq8x|d-|4cdS4Jb%XTRH;ogv4sMR>Fscp2*8c-smGwOiJRaHYl9b~enWJ)}Tjuu|4ZD}#m8iLlNXH`8G_s+6&GF1K-`pkeP#0w14S7?6LNo$^fUdhG`z=Z501+%|-%>&>TfEf87e_S#o0AXUOL{Y}$8j;FwLKBo7G(!pt4pWBc!kS>BN5;Nx>;0{<l*6Tzbut$(axBytvUimon$B&&WHS-FJR#7RVBp#i8;puGA__!n7Kkkqf^}rKu-_WltUQ;*dwm|D3w2ZRsfG*=S#b?i$e|8(pxW*RHr`>zpEMh6tq$8@YQSUoX|!r~`6P^2)RXr?(~}wSNvA&T)cw28Vcsgz&1wj`@8`?{j-7oV_;<S;#iw8sI>IzO8uv``lsq<nnkCTh0SE)atcRv%z;I>4>Vu2_b(bzWF;jYz;98g(@;8VV=@!2T4U|{u-^ME9OAGDVwwbWa8TX5H*VCzFXx1Ro8U+@a2z%=Jeqq)z<SxCb=($hNT!N6<gk4QeQPjcZbxL9j_~d2f`h13<Fb`qIgF(kZb=RgK>FztEYFi;mFT?-FBb7qO^R_O{-MMs`2A8MaG@+SuVv~L2oKwQvhsUfxgF7P>+l09U8@y)kEN&lk0X%2G_%dj7!I#gi1~R=qJ3on&8bj0w4dFJh&><K<OzAf-o^Xv;G}fg!Alv<fFytQOI4Xw>Q+w68li_&2#IIp)3ef^tB*p_IuCZ_?Fq^+r;7`&dwU>p!#}?iL0bXBVlfTbKrIk6`b91`vARv9XG+{zWJU<CwO^HbqK<$XEFo4l3v<qR99!EM@_#riSd%_=oam1qq7LxpJeRM!1k5({K-haqTkBAI;(;OWD_Gr!3+KJ{q>hUS2r$(ei!;et?IueI+fs@SliVB(Fq05qETqRuXZkk$?F^X>qg{!4VTAUKIiwvkBoP06HLy`ETX3xvw<)Z}UeVFU}+$hC(g(Acd#eTW7FX5tN(@^29p|928>yp_Hg9V?<S@<735CaUTq94*Tsj$*oJZ~yuSksBht-!#~rg?!9YClbkjO0XLAzz9aH`l-QGmf-oGeSGx1W!{3!5UYLLX<QXLx$cdVAP9lM$oNCpUKWJuh>+Mgu&0+EZI{s`;_*H?<n^K%YOUzkSW$F@X7BgOfs9pAs#)QdXSMc<QJ&1)r7T;-wqg=51SPer*N?-GQ~_{i-u++V`|H#Ppt&oAACB(BPhm{-{uJYj220XcNy@lU_Ziiv4*$G9J{3e=3-Xjfzsd=02>yr|I(hXEA>-O?JrZ!C?tHeKZM`(<HlUCc3o%&FZY3Pkf>r4D({+#st6~r^0SDJ>Nb6Xl3YJCSHpo4eoUFeZJWWP?U@fvJyUj8X0ofSy%3u!BC^-W%%NZml_qh!Nk*l=(V(t^fo`~%Q+fJFC<_BI7z2>g<JA4TtNOmr6-Xe9*1lq=fsZ*hAoo<04k)G1;jH9G#x=)Z*)D_ICmciVAzo;=LsgDLN}V3x6|#o9rea{e17NpN6aWCv@jUR>`c&!7!SwfhodGd5EQq88;I`o=h-g~~m_8(|mX?SCk}-*Q0gG~=l(a^Z{IlTSGpbDV&m!fSOqofLUMerGzxv+2c#{tpj1>QMofOS2q9<*7lo{4t=bc%w!M~hLh3|`%8$9f;CF)&hrKRcYEO2rVZeM>k8f$|u?H;4W*X6*|E$pjpT(>DQ_xubjy927Rl}1EBXE^D@FzgQK`8QT~esCer3Px*d9OZ|WskTJj57Jh}xQ?m8KK=o%WT+BC_5iKHno>$BrIfPCE%z2GSey3DIY16?1bhT91Pgij`cjKsn=xe9E{~nEN9NHiB8zZ5on_qCVs?&(wN0XG<F$*SiC*tbe{&itqz2R=L7k|8s8Yj14eK<li;Ig3r4KpPcye`_Z>KiuuUTi4;bbE7Zay6UtI)vOI0-Z`Ku`q;2!sR;791o>VMK5=Z8O4TWE&kD9VESO9KDE4hjT0-2TNv}3~MdtX&#nGavqPuaLz;0Jn+G2_+U(^BjJ(pPzQh@4H_Uo6)X!KFq8ri6_5@b)CLS>mcRhA(4c_%DwPKlTo?lkBAJZBUPwU@p<+2&E=XK1pbiiR$5KtX5z}e;PlsfEd|WIYh|Sx;qk;=YW2l2ENv1&u&THL6U-Z*<S3kY{MZAXU-q!QA#O9ypj(Gjoi%tLdH2rq{Tk9_8O@DU9OuTgOrp@@@>E19Ow{7!p?9b=#yt&w^y8Nz=o!?Xwm0M%x_ow@>V>UNmdurpRj(M1et-tXuBfc*t;$Pn7rE7C)OZ7xXJaq3@WNh1<$GUA>^0zniMBlyC?|)Xu>|{*t(@WNWWlwBmPrSQBKXpXLWc0S&n}?_E0gVbGpa2pnh@xw9>pRF&54qZ^*Se7pf^fL!fq)>03#KNxSeb=QN-Vp#Mc2Kiok`#ULS-W(bASs54HM-e4FCeY^pj2wf*?zAR5$<xDI=M*vBqI)gTw*@vYRjisDd*-r~!+G#zg@J5-1!{R183wL{n5@4LE>AeMhNKcH8g8YQTZYh)QpbCmLXo0iX$m=`iz#01!kn00|U;%tHW{dcbzxI9Ky_6Bw|7)dn~~{fSI8NTLGnS`UN)gUYPLjR^>kq(Ks;VM8@Y8|!H50>W4Xs4WOCO!gq@>f$aF8KM|M!Gio4Dy5Bs781u#LN#6>0LugfK}K0*Wn5Vvzl*?=u=G6}YHdIkk`4=6s&NU_G8AjW(wuiYEQr5lt9*Oa)EQ9{PogSOCc6|SOV)3N*>&1FpzGLd$GUYg_F+?WhyZ&kqgnPDjz(g(bdoiWaZC2bMfQ(~n}6!i6?HA^G?^x3R;m_8JiFRUzCLMPk1&!VU;bu`s8Dj>OGSv1B8sxR)Cn@)Js>Io0TJL9O&&CeC?XGdx$?RHb(+o$)4ao}Z2MGqG_`arvM`OSp5D@k$izSxiL?7s9(L1bpSW=OHp{y^wtd_Tj~yz*i?it{aa?poNFop+jzmVL$R1ys;96V?h1a#KL}$@A>WideF~&WY=5m3$NF?gVbeiC?h3$>6omx)D>5H78Lq_brJVn>qlIm8PHs+TmRCmZql|Lzx(m8ba2~Y16i9<#ycE`2Iw7E!_wf53u{!#SO<eev+ox1#%j06`X$gGP`_ZNxmKP+uNT)HS&YyG0+0$RqYnth1<)93ZBHfz4SGEdo~<8zCM>oMCl_HwS3xRy2Q!2t!rgNR73SB*~D>+02bdC9n%uHx2ZUFdkoti8L$+Bw6A<1|9KIvf|9&!%&sG8WAP6Y%G@g-n%pQ5B_ZjY`q!q8!hPl})2cNwmoZos>wFLS+lbP?bue2!iQZvO*A~Mj0U`qkUzosORtkmD?~v!nr8lv75FV_Atwc`iNGWBUZ_O+KE#($_an8(iBOQ#_W$@`JTE(FJ&|_C1Q?#O09IO?7K?;-cclFq_ceTG#v~_vcBcAW4fNho9h!5<NI4zm#b>@U34&5&!2q8zsE7%m63ZLV_8<y+k5^Gk)55xVQu`ewbc9MrA`gfM~CI264yQo9h8x<Onf)W8ACDFAzgo>`?|{C-o1$G3?>H@6^ew3q5*}3h(d`VAwmSogo$E81d2!m1`rrb34lNYiU<RUL?Q|W3I<bzD1iqLBnJ-^3?wWdA(B7>4k#i-A_@wT1}IQWh!8a}MGPQBV1P1FM3YE?2xY=@zylmSIEe7zfuz6`X+U8QrU(EYq6meANED$=aKJ!+nRYY(c1LDi7G0{n+F%+dGyb*96>fdb{pND#>#|+X`POxtH9|FJ)%!@OrgsiLk!@tCLm~91_1)e|yzX}O*O;3h{REMpv*aXs+c}=6y_m^-DO}vJ0b0$c-&-42-vk+5fUaDbcT0|~zuRKG!v+hWKH?&I6d@0$tKAJ}XjY3Tr4cZGT#cOA9f6e2&i~vor&*+py>U`s<ZBHET5flG7_NCE>b2g50ky)uG-`<=y`IG9s(!uWH{`T#j0b_JXQ`#V9ca<)1(Yd~p)qi2&WWtm7&Ft5*WM|ly_CvTO+<DD;o)yN&-(oJh$dr|LJ5SSVuGYpCKH8sN{_;02HPel(`M^7lQmn9$=dpM+)8$HB1RMm^*Wh_3|$s76&<)a)CP}rcX=Gvw+AjP)Uw<B?0A#P1gCYK<hgoi5IKMZ=Mac$dYNa5Ij`AIAs7ew*4+Y(bGQ^<Kld1=uS+wYGbGq(=iHOH6OG?eJ(?t)(7B~ZI?>6s#><ClHC-&}i{M!8(K_LwYFWF?9tgYQl_#4F#_41kb&dLRGl?hLl?PGx%eTk9e@&6}E~GZ`gc%vAOI=2WKIJX?P*M|H+c)-VO>tQ1-Nz60X{Xa(dE=zF{FG=dZ{pHmL#MGm9`AW?>$6mS;+Kih@$!tOHJ1m%kkP8Uxfq)GzJF`)=o{@X<y=x?^5tPS&r8J2`mDx(%>}XyagiOj1AXw~SowH-MAXHyAS3~G;J~}w&h>%9^UyMkWuO28Ra8u<g@K+43-@3!4up}Auz(hzmC0D(105oYh|SrBI^B$fNP{S3&eOo%Jr5UJi>$=rWd+7s58tP|n0?#Og9Z_UHKCI2@+{3_EcN)~hF_d_5G`~?ZjeAY)vOdu09}BnfHJ#}*Vj}^Dck3%-31s-FJDUk@rm1AimxF=F>m8payf9Yq756Gqo62g6k1@z28cq0f`{wo+KJn)&L9dR!{{3}Y;*aV=o=byFeI7?sfLw-;FTLzSgZD;S}#237v3!@L#4Z#s^wX|I8q@~CQ;AiIC;7*l{(jM)0L}_KXb3$JJL(l{wJM|F+yYkN)%Dxp8IM1+$LV0SL)j?&8@4aBl<@h7VC{n(%zAQ85Pr2k9XNJO_cCiBV6a`8n(n(OpFBMuuc_hiP<)B^DP<_ENA3Z&fX9Xh~oiyxO5ZV%U2@HYMRkBnQ-r<k#augN5>xP;YhIabv<6seZm&<Qam5_Ly0F$XNeKdGUpzR)Xql4Q*Yd`*>yCLoMer<@6dQK8JvuzlTPw+<<srt#PeXJQky}NA;ZF`-{}67x`cu{>D_*;*O;H#9&JTa!#x@>jMF4>K04>i-()=Q5nqT}>1=R&@H8JMB^TvvI|n1w@{MN$V?wf_i=iT%GdM6XnKPg_Ki6$AyT{U_sxM-B%frU09}b2Gu#b^ha;ddDR>osP_4}N`ft-_yO_4t@Gw)edrJA3Qj=VkZdv59t@4>u==*jG4-Y$NIsncVWteNX^9rArfqT{H&+c<1jD{;#yEiv={M8aHqEKrxK@1f@$W;Msdg=uH~CGVo1#8FK<=QwJUVXgo2yo}b7^E%q{QGM;9TJ%8190ff}@?1cPXX3-MJR&$8qF{p3Wx1OY6}n;TN7r@cx47+Wl#Ge~tX6KO&aRKXsJPW~j%G1Y(zEcf#I1ELs!eY1N!{}Bcy`b6ko3dcUNK)UW8E_z%g&IjTh6Y}{*w?DH)K{jk$$2S=9jn}?dqO>V^%O5*`u=8ZA{J7ePvDb#)8>NrY>g0Q!&rCQ&oP!m<v%4+MT$9*>=wKuG>Be)3lS(9A9QMdXG-zesy3vwz-)#bAMH-t)9``_NjBHwr!D4dOKbBan+D@m$%&|ov`0U?X~{meqUnr=PgWQV>kZg+LDZGR76xN(PoGEfZtMe`v_I=8NDCFyt{~B=!fiC>w%@$n#+3Hi@U3x>Y&C#EX&_3P<(#-?9zqIsZAHzeP&>)WkDHyxwbD^1kRy9ECLn*HW1E186wZbBY^}E*RS4A^>Rn)dOOkM<y}zgsh$L6fi9Yl3yGyd^X()sLbY}0?BUvD=VsaC%!><O*Uh|@O8rtf4MTGa%GKAgfv9+J5MdzlATmJ#N@OzOVOeNi$b#xsaF8fn%J@1sDk5U#G^3<o1(UH4bJH0kRLwx~iYp~KSEJ*2dJh*qB6YiaE1%^`VjIsbe^@7Z91IDB5H7SZAa@mKp<)392m*pAJpJU%zLBa|xOsPDmnzewQIkCSrZ`6TCpFGWB1awVbBmOsl--A@Xq^%}@zGEs0%`yDXGlph>QS0R>Gv1;w6@{W<?rMwDo>|ZM$enfgBX-pxoi(vu9k?nR@b)P2@Fq#kpet?MkxG?NDp4D9RKlKH|o^Q*Hk0eD;+VJ>S}w{7N*f$$Q$=3we(EB2`6LQ(A!bb{q`F5v={sM4%=aaUU1oEZeHqqiK=>=ySMDiRq9f8(Ft{lVHYD4i>fGb>u5U_cmiBtX`BuX`9QB$flEYQMZR!F8m>z{NmF#13?soD<X|8P=)!7@2BY#+w9Xb+-?GNeR=4f$I;zw1ndby#kvY4D@q9+K+l97KU4Sk?L|~fK%apK_4=)=R52yXzO>OFrkur{){-vW*YDQpaFdPF;C~PcAS4m}$VqC|BAdbgV7VN?~hRrrd0^o#%!?E#nd^8;&7EBS!TM2}5VIgTcoDUDjqw#Pg7mZ^rw~0@k-1(?mW=^m3L#61U<0I?oB%N0wEMDr}!fUuW*<XNhFc?vyl_(y4i!xTbzTRV*kh8fuL!Ykkb0r2JMvc4su)xA&wvT?eUYR1cTbq?c*T%I?8)Ke7suQZf;b^-Y3$r#@qeMePo#Xj^sf_!cX`{{c``lMmblw*`sv3=@@jw??w#!&+MKG1=wYmJaMvA<m8A}~YJm)bzy8B3vRYIgU!ob6}M8(CZ4jBdAE162tppOcOB82kx{)Oqwm(e@dHf2Gw6cqw3<fIPWIqITxHFQ@;zSj2aT0~;vZuzD5iMw1MZqQBGe<d?cn)1)j3{Ud-=<CmY?mFk0%1-lcE!=A={S|7nCNrulDoiueTkp4w%dZiWGdm@08tby3wR*jVX5R*;v%Yn>a4D5xX+Q|&0*$pW)T>70IUmkNnV;{&-t|*@?d_kR36ET!Y7I{IX)efJ$4a#XA<Femmp3POejY-w^YfK+{ZE%#ArehEji&!ytWP@_=N%5+3k*{<d227X3&bI@HuP~}W7jK2JWp)x!^5_Cy~{6x#?@K92%ZQeDJPTs?rUXzb?$sibIfPSMcwSaT(I|sdPgteWJw7X`MCA!b_{V12PSAZK+$l3f`$VW8V+PYnN>>mX)dzsO1wuk1n||oQJ2j^_#i4UDg%Oxr};D|n76P^_$H=I{GX*?it2J+wzh852{HtjCeeW&_4GOY<XwxTsFN|fBc2~$g<74uuvO)TjMHPvHtT(=rTMccK4&RiWXHqBT*wU_V39MLJm(ajo2L1pP<fp}6>x-73A;dKk`+T#@M6TmTL%^HLo<G3qc^>NmrM;*6nO9;5^?b00fPw-(gF>pNF)IX3rr?Rh$2KH(RA&B)~FCER3?6_6LmnLKxESRl;7vj;chua-YXLqvp(K>dF^&{xx8b9-ni(<+R|Q575m=VZb$cLsaIv=$8JL@E;`A}+Jxl7LPFtE*FAa7?G_`4XXfnky<5#om#Sk*(&Bfe%3<Upx$2%#MT(XmO^fCt;;gUg7h;z4m1wD@FwLTKZ(*@E8bxQLQ5^Bd9+x!g+y+Nva8uCL*ZpPTwA+Ie^IIhEIJpw#<P+;JN51gbk2?dXO{f%=YK0{$0006IB*Q=e7#5RB<Pmu|91sLK%sa$E3ReqH<g*|pAP|9-lEx7P3J?eg00IC20SXLK7is1X*pczFhlRAm1hN;D#RMKs(U$yP`~k~=(_<4kFCJ{8XJKl@iJ}5i(0oGH*n%Yj9itArwET<$ktECm4#i1GBNSwAiX2|Z!Bis)kvHkYTtK3(u6iA0sDQC%V2zpNqb3fKO^^i9?BwyQhty39t|rc$44EU`UUepQICpX5=Mdt1lng<Xjn2gy8Xf%{pdpdfXkj7~cDrPV9Cm89XvoE^XuBZm;;}!5gse|yN+U>MStAgLG=C(Di$d0OxXp<&+Yl5HoMW64JrLgcKB)>d?750WdqebhUoKKxvO7_o2}irZJ>KvPhKyqRl?GCJ(h+9A>(K+nF=GnLZZRK%#g35*g8Wg$tfJV4u@NA2zfTGYaKi4G&MU}|Gr89ZMYNU|wD?aB;lc`WSjk4@@R)%e|A}?e_KmI#dNNmfF3B7Rf*RmBtRMD&23cn*xO<tn{v||ZNrPJ&-f@uEsCvV*BVI-~sRxkcb~8<-w0{&nA!P<T2{W3Hu9?kv(U>VVDxdo^iw-r=0Q-X|<2$}^D-n4!i~FTHCZAU{pV2Ic>MV+Ll0Xo=mB_esGVaRmDZ7dbKmgZy#sX}bX<GOmdpp9aW_|T%sq_o#`SC-mB*OpONbxl@EJ2IN=g{+c9)(dH^1ZJZkr`{@yC`drV2Slmn3}-^0+L1Y@-M<nklW<hN(}o{z`j8m!d3@+<G(A-i<jNcnGeSKA_fd#`g^|(<!+-Pc9?~SeU2G47d{T<gijMV#BNz%3?&HmgQ`U_j^^TU8KU%c>5qIThnBB`GFbgT*DO=CF7ASmHtZmpBB1C0*kzFMf|;dWGEB6p;vb(9;Rm?oMDDk(>pPmz?E~50#A8_x)uz!SkUq9U<g2S!1E&pe8UzRtTojVkb44NI$N$_G4luWpa5=7_FjxiExJa*p@-RP^&VM5ow@ZXvvr9uu$7#B_!H`+vcfU7F$^R=kbsQ+Qm!6SBHUUzgNoV3lZg(`w9eSxm9dQvQ{n1T}!R-YSpYiyY-pX3&0@Xnf1whBnwuxOGC(-Td$!(_vy+0wLA408sh?(+Y>e}H>D-+T2Wm-502a-0>EITRvl`I=8MKVe|WWI%s?kfNo>*idUk2{X5Y@}h8!?R<RFRB@#6-@Ji5@KXhhlMQ!a^(6#iqnn}m@w37ZSl_+?9>A$-$P3a$0sawqEg7m=O9R1s5wsPNYPu*{$m(ty6&ZzM6%H8MgNhOMVN0Q2P9uq!$`Sb9fIr{&!q$%Nzt&a6PKAv$lw7_A@rBQ8qHm$>1<AcA2dZ798R?JDkOP>c<V=9;}5&)m9$%Z40J4$I$a8s5ZZYv<BjvGgh9D1=o4Ef5%o@KU4%BkVODG_#oIRY=?t?2Vs~K+pJ%Q^ah*KQ*EXf)tSP98#wH7d<ySlhBcv28HmQ~lT~qsYR_9<c>XHJmJyjL_454B+YZB{Z2#;#YQ%Ni19VRB9vXcNRv;6gh1HQpyjN@B#^x+=YPJvbrL40?q2dyp%Q|0KbJH_nEj5MHPrS<rCX`_<RaPMh?_QgHYO|A10ZsvV@oeo7|%1QL|nGVH{1+<N91z5NX@it6QP^{rL*~AQ5eAE~OYQnHE75&xL9t<R276hO_mL@!{Mcd_s5sFXO79B3{T2h3A9o1Ht+---Ko%c3UyAmD7W;!{1jXWogWFV#<u4`R$9{_#1MQyePck+~%Tvc2Hkb^fpA~Y;1GYGtm2;`Dyy91$Jh7=+Q8G#5SbKfzdT><in$ue=d6oa5{Yi=N@gm!t1drOLAl<Lq#?32b+C3BrwYoS}yRt>Bi{?1gYa`1Q07I)4zbCXGKVqkc`$}iirOl)UN+i`7gwY&vwP<}jp2#wCA(l1#5lRCwuqB1Ro%%^4Qb7DyEnJJ4ucOQrMzyofuu{EJnbVtE42nZXDB#EDfAgS4h{XUhv<P~CoW-98xl);f^FE#kUR!1~?S?e2>u@K%0yE3W&2G?Nd$1fX1d{c^uP+4P<PIu@39<q1TQX1-4m!}J1>_WeS4B+9%+{nX;Q|KRDr~AI@LlM-3hB><+w9>URj=bL_uI_<4NA%+3L*Z$3RRbE3HOi3@``#AJD;%Vm%Iny$G0)kvZ}Yh|_tfIVR6l#6F?M2<U`H#iHmk7Jn;g<o1^!Jgr2T=#!HO>vH{=xesrcQc$;QRdh&;eOs-_DQ-!$ezt*7Sw%$)88PR@Xf&f*#?B@bYyXS|4d<o>J_q+Xx%9zJdgZ|CxX{ax9r%HQ4Ft(3lJ<pQ44{}tC(z<=>~m-wsV-FpN&i7he2=UZuc$g_m=+%mI^<$`Xm-XJj1w=NA9T#ZS#e?BU6kaVOqE&|*vn@gWb3Pp@yWlD3Z(7Pvk*I+QI*Cvy0&1b^BTuIQ-R4%Gb2^24VD$i+tZ@B0WAn-|Cr)X9L3%&B`nT~}4Mae2^C{}jW`MJd1?MT+QO!#rAJ<q^2jqjf0oANOLccs)iTouQ|omFwP=s0C!f&;xIzuXbt@?zA4IlKabh4xG+U!i|To5P_3=_ycp!$J%y9*59+YSKIJRoSNDgOCig8^c;0PV13m2QTFE|3PKXM{kOt;F+_^s}E<60H&z6j&>MLm280uLzv2~aXqkT&$2?a$Sa6UBL<Ogzr~pB0zOTcDfT5?Yn!#Dj!b<44yeU|%%_BM?*)1&o65`LAy}d36Z9K)V6%(<PU)AS3e=@siWfqf$IMuWcg45Lyd$Y%>_{joj)Xr?Ohb|T+lE0qX<P@lzYj#_S_Pb_Wv>MSP0;30l>HyG`rZOeVN_*=bt?{%Gw-?OKtX2*ablKfp%+g%H0MLm6*&%T!KI?+w4R(MZhJLL3ipzgY)EW*=XU#Aqcnx}g)Q~C(7gMDO67#e6oy}v*malKD7}vbaGX<DcTV?M&qt@kkXpw`B>EL^o;{7>S>z^R+jR?uSW9+aoo+Ug8c*%imEb`1aNL+ORp<K}mc4Z=<QKMQ&VBW&U}-sRHTK!vFNf~GH`K?NL|JdvS_2sWPLUaak30+pT1mS?l8A#wtR1Xfba}yf0M2azuod?e`URwq+-;A#FQ~SGC3&$(oyTEFWdI9(uE42Ee%*T@3$_Vd5XT<VhAMPwjQqI85(<LDm{_CE+CFT7YZb6hl%7^mJuF8`0TpzqSz3-LoVSJ%)DM&w--KHJ=vc{5#)81RZFfRkubdw{&Oa!p`L~Fn#m{vrH}t5&&$hsS>C(~9DV%9vt}+|wg!Db$yA=SaGB@r#eAG*f^9;V^&JirH@h!I-cRb#>aku_e%`=fJ8i!l3-;Rk>l|iO9bYo*3p6^NtRZ-#$64WC0FA41G(Ow(SI|QmaeOfw_21ocwDs@SHii8Mv1hgPMtxbF1D-9+FW)pIl7WN*3i5=!!mn+fxGs$Jiu*p`9QHe;}{@>Y30lJ*bvtkq|b2!&eaaD1wx0UaV9t#uYu6Zoz>#<z&Rg{#6C4Q4dg=I21(p39Gouy_sh=VPczj5kD0?G52Fs^fjQ-O#I#Mp>F{bWhi*QCEypci`Kj8?2^>m^|-q9Y`ajljnbsAu2?{0iTv@4Tu}!)&Zs^SAf@$`JyU^WL87`RDCbllk<klZrr13+csgMhg<)`8Os8m25=f58Xo*-yK9fO$+*E;ft21@Y}monKsB2<#jva*mpeE^g!O9^5S&^?(9RP%;<wRhzU-jhD&P1oeV<EvH~j)K4p#ZzPu6IjytP2)|p2UF?ak+BAiy2%bN}Y<KcKn^ahy&?Vj5}p(N7@A^J~c1pm$vwbDp}FC_u`>RN(9qI&wy=0s0gj5tFX03fl6#Y+suZfDHS=+N+#EV!Hp+jtJy-w>QyUp;fw{Q=p?Y~$u8-mKVP-cP9T0=Axo^=k0}@SJ^NQV2{OSi-`(_Y=jzZVC64@e^wMY7@(n$`x5v2H*9Sa0(3$qq^yFslvd&Vsws2-6~TMtA{Pu0BtA>ovI?Td(O#(ehc$xoI=EP9cr<5U_$`N^1{&_jWOsiFn+_nh{|+dUSv-^?z~u)(CUVltNvC&Xtmh;IKwzVx+%=58dtUUAx(bI3I(C|W9iDWE%u5tG}v>A-6k8ObRLj%;UmUYiOql6><&~Y){?5xIq<}`dZc&TK6{%N($W1eu5YIQ0v(Z;XCaROSU~`TK2z~g0z_;@ui8&%Ry$Z(93`zim#?G=*rb70Et{LfBbh8*ihyHQ>yZ1GCIo=ZWA1Fq$1QkS6~(D{^|>z|%FnW=Ez_=2-&de^Ng@OR--!s@F1G?$uIV4-6lj{&LsNxapt2vbiL#?$%O%7D9R7Gk5{{lo#UWo&7E)bcvTU5D@^+d4F@rOw_jT4iXRX*bz~z&Z1Uk+uNm+wG!ZP5vOOEMg^;?oWKQhJACp2R|C_}7gAz?BBhc?;NQqu!V)qGFhx+)92RbRH*ucy^@|I&eoF=M;IZ`(EZ@NYve{z)3LzfNdgR-(#%GXh6f{MBR~)<M92BCX3ygvA*2(l{1p17npP@{@P)bqcnJ=|s%+H9gXP)TF*#Y8qUy#(k-#c8s2Dob2O~B-Qn|t*~`9!crqpTN2e7Kupz%E;aOnyGx@^g`cKPIq=Y3O@%6+_dZk)_ic)hCvwweTpF*Jmg~)cb(MMhB5=AAYx`5N0%lfcR0!FgO={ni{uKCwA<8eHb(gbM?dqfd3p+e|LNmF?5x)CY;?8ScDD=Xc&SOb{_?`3&2Xv&HtF`+x@AA_;0lvVBct1_3CdePew1W50*-v|}__R$g6fip^x@)MEoG7CFQ=qfuG%%!qbM|7dM|Kk~ta`@e8C$YFfE{6~(PBzLdOnM_5tjQdj(SJ=KqY%nA1l?;P(gyMSciEMvF|AcGJC&7Re%;0W^H(NvW{Ls1Scpum>M{x!1Ho&?}GKmpi~K?%&QHhMn0aliF$96;Uuj0=kP~alAoRY<RbK!$U74Deq1wJp`}>MHpg8k3^%C;c|?8uYrVvU2^rr4&AldBBy83D-pQa4#1Zc3iWl2$sudcX;Y8`-6<jB%M`esU!Yb$s)Y3v_tAAyv<|6U#m_!j+o7pOb00XzuX$vNFY*L*keD0axG0Z<v)DOcCYKd=$Uk9fp&Asn5>ioBHd76Lu6N=3|=Yx=?=ZRYP4U&fXP#1VVTFaNMm@eLNi9OXpblyu=lp!E_rb=@w5F^nOU){Sy*DE9yVN70_=VDSHK`0;>JPt~Y8M<PbE*3KT8HA)s8W3DT<C5hqjwp4xDp9k{Kq?~-0&2ccq6)we55FMj$pzl(T8t@zZF6JY8pnCNe33E=i!4Z!ZWd*L9hQ*c8jb!*$Kk(YM&`x7j?7Qi2xox$>*imv7&bS|3LJg<hWPrnpGDApp$VLr6A8J>_yL9Kt^<BSAYt@KpjA15fwr)*hI%M)yNeAXvdG6hk1&F$mK_?F3^|Op2w97w@ip3V%NKx1d58?mrIne){8PDIKyVB0f|mVjxXta2<1$}hi{+rB{1^!0s$9thc2J~fd4}!pa3#aoWos+K_2a{5%XgCWf-fbciWNgd`hn*DmW|k5p(@4LSesaZ^lT|rVX1o@>A&q30mz7A+p`w?Ew3&C&Sq~9pTT&SF2#@YNvQT)a(fbq>C0}f^?7XSHN@zWt3zpkFVvwK0rEF=cg%!Xz9th*h@8xVH8yR>fz?dwnrzdAAYzYMfP@cw&8)x@%3S&IZ@|JPLE)_)O@kO3I(%LG<lad-X*7J}dS%Y*&rMa69~gi}=@(bX7JFDTV*9oXtrD6@(3<-M8e&bTgi2K}eA)cHx>Z*B4qtQLsc=sDDF{W@x8ERdY&4tnKr5aC4w!}wO4~322l0g($O-xR_hj=(6%ezVI5l)*!U^3n8C5HG0b9?tRq3uW&15TrA!j}EuSQ&oS60Uqc93FMkx7oRXUrh&m?uGJ$q#T1!wm&XKIRe%0;9o8e;r(EO`+i~&cgUSB=tt97yWWu*&CrUpHs?!oCjbwkssdtb#)7djpcuC4QZK>MaErD?m<5W@I($t<-z^_OgMV>N=d!}N7Aycgz?~0Frw)Ct_!30Axk9D@S);Rci;!95!&#A;SYZ=o8#=PZFaLlm|=sY<h&d2*+l5&Ac)j2F@-et=Zidm-SE*TesY&Gc*;Vy*{>t1THUAHsq}=Fidq=RfI`hbeD9-(y2igp%x=ddCN}hURzpj450nwXmgCRYcTeAbprV=~{u7MiTnh7+!PH@d{H$t#nYw6*8@bEOWo$YC-I^9kh5)_R`>k96;dZ-fKqo?~Vc#Y^&{<{_Q87qc;Vfqo0AwaZin4)=FFS<<h!Pk6V7f*%?9*1pwfT}Xmd6r}W$jLq4MK$T=8U84Mru%k5a+Jqyfj#;O;6Zh&Jm5Hepx>8MZ5S^njJ_>6mEu-h!*z4;^DCt!5P(gA*z*51^%9DhUSDZX>P~&PVm0m%o(T&U+C@GbwvI}G#00L<Ez^1e0jDn(<E2J^+8wl#B$j01<Cv-`df_Zix&0)0Fp3HpaUuaX<>hrQR56P|Li5$_`av*unBe!FhmRX)8i50MY_riwKp_Q&)5<oZ#gL?p;o)+KZ*bjWy$A4%ODydQS=m3M19p@(gvgAB=;YTtpo?-DUs~14X`Y8R{mT4`7wj~(Gm}J@M`|G&%}_`2r-g`WCv6N@I~olIht|6m1~|btAez@>ArC?g2dshrtts4joJxr9_%yu0>rGFL|DFRX;=lVi|EsgzmwRX<MY@u$3i;rF>PDToN}Av9O!D{<%}}OaWxVEw0AG16Bui$O)x$u@o^fa<`@lna2J8K&`lRP^OpxOl2qn}(hH$Q_%%X=7s9w<*#DYr;&dk|bR}jN@b^whfRZNge<H;+t=#ld6J0($qk=i|1oUB0%DYsjQ?qhn5USQmmH`k4x^*88Q7hUqGpYd$R8Ghql3g#_PpLjhb^}}ukxPZ%9o7P=I1YD3cxsixDufOsG2_%nigNY=I4dYSX}jDu>(W)L-b}z>x`9k&sSQh)COOQGYeDyVBF?ZM3&;M!+Dpk;8hImGmU}U&Rfrh7jXW+O-h5XqETkvH)cyj@a?F+FR#sM+n1~eyer?8}5C{gKcr1XMvJmb>7V;74GoLZz+F2<4N4Mbf3!&xd(HE;0#bNqTg2z3U-)A!#&R{)44F@%7*nnP*4uho58HfNhwyaIGO*7CoXxFGyLzE`Hn6i7Fp)mk$64LE6(+k<xP8^UtoMB(%U@^K<caL8tcYZ%;#Aiq{Q2eYb(2;}CT6Llz5>lwvV2o_ff`23>YVQFFlaMA*QMPbXf{;dI;#kaP0BjBSsFBG>0D(X-XGVNcFtj?9<d?!JQI?pp^1uN?6l)9<1M0lhwArjC8KyAgZ2mqz@mxR_!$R?iGdgL=SF(gO*+EF-$|klB)&jD^>Mfhu5khJ?3L<5CK7V|$!g2sr<_y@Y`Cw(>sgplmIC*XdbC7xBh$_er6~<oTLU+*_qNjDqojy6|45}4yY^Ib1o8Ra+f*!3As;qZ5h>esgc|v5On6D~-VExE^#mie+Ku=U1`7|q0Jp<hs10(PNJTB?}KqYLmXkf|(GdU#_w^_^;7s*TThh^NyvuW^$W!tN}+c;@gs$@{-zor@2uA@0O8O3#-@d&gsAoz*{&Tz}!hsqI_uU(xQKx3C=*Aj8rjnRb-^NzBB8TnNi9Pn2ByVfBG;E^~d-$S}kUo_u(!^pb!z?Dgg20B}CwKZT*4xG=Dg%`IWndCzt1z|@%56~obW&qe_DIOGA4hs9}Q*`Y(z8D-qj@FiA4AI7Wi_OST3Xc<??(D4HXdw1YhxQm&p~p}X$U9t|Mjo*d0gj&z{nNENWawMG1Z=5MIzdDnEBdn$8nBO$ApmLi<%~Gv2tkOEU{`9@v4K}ImEC&t515C+YUPj2+J^KOmeC`$b^0U%$-wIzdyyx>0Rqew$wnh^5x!ku%@W7ISux~`mW-PQ!(tC2>g#%>g`gXv<JRRiAV8)Xg;qrIJr`dyYKUp(;0{7<-_R9>@z`Uy=>(a7>3K0M?ps(mkvCnxrq~GQ9`&oAFYG>}d^%6yxuO+M{xfe!#-Cmy%gm|h?hEOVX_Th#p&i`CP~KQrzz1X4_zST9V^C^aZ4pjKt~Cg{EO8AOjt64{AO<z!6n`u?JANw*4^_Jkb)<O@utmmFMFW8L#DL|*5d5YY(0UGlIhkTCJd3zw!5JaWU+`}N25wYnvpemhN|h7NF3d-U&}~k?{W>x7UQYG!EXf$bsB_#O<^USBNzrZiq+CcHVCN9gnOUgIM8~PKCw@r}t>C57kmEFak=%6Djj6*DK3<vh%kGgvoHmIFI&G=NYO3-CmY?XxCP%ZmmDXax*DJR65C#1?%SM?6<GT(DZMj=FMI_iYP%gN%Nv>h4Je!0#vOgO?xcdxMOC}U>O@SDPXq{0^WYb_*K#YSVuHY^^DiX__VwT{0E)?hjhGI?CWr2nGq>1e$T-0J39od_|hru>_RADJLZ2b+|YC=psOlPO+{=ss|qYX0nq)9X7?wy#t?$NThqkv|2P#{k1(fxj9eH;wi=G53nh$-D?;tarMkOoKpBu%c{#L-xUhjkF^i_}i(#-=;ffka%wR@?4QVERR<fUll{I`SZoMAKb6eh(qvtGH;#uqhzABl_Kg8K!!ADH&T%OuzH~BuF<n!8`UVXwZOFjG@!ZF;YoMqTGWSAU~hbdAkg2Nt^q0;b#L1H^}Tl7JF4*$|;gmzie}vVIe$|fe`s>=+KW&l1e{!gG?sq4FtXA$B{a6)DQru0fJk1y5->vPLHI~JcRO)FFsASqgQBco)vROC9G9j9hXy>EfRPfDPyHiJn)nF`|0E1MWk_$8jj|<Brskxf@Si8DacyBLs~~7Aji(pg8@MEbw3L$iu7+iW=9&o?JU6GcFC*w`n?dC3%VyRS;f=+(Bv)e7i@qYidNxRskfEcXMCPn7YBNdukJJ&ZFT%t2k#m380&U`)})*UzoL&bv#gT8G`lH+bIJTBVZ`(RAo&WZ6(J(bb(JfcjpycTVkXlS+735PU+^Vi2f(T0L4BM7p+8!%0qBUv?@R+nyT%v}$;jy;ZD6%r8Rp5`eGudOV{RZJpdo({j>d2%y@V=||IQ<7gp6FRSz+%_9iArm(;I!6RiqXUCl}hkC}Zz5FTx3zw5vsl6)Ht)qag1=9ND8Lda@}ZaG^Sw^wP1Ea2x_BaGT+bzE!3#r37oSey+fs>sTV`JoV78-Y{ekV!_~gS4iKH%M8Cu(>TOSV=V{W14K)`yi&KO6D!&)5|l7m$xq>@(Fc4zFi%2#VY&>r?B9J0Qn>N6!JE3RMB5fx0(A7YswRh_+pDKIZusn$NFTN#=q3p$K1fwf#n+Nzo5<hhj>A@av%0V*5UfDcWEti9sRoJJcFDaGxu+Z2v#wUcFamy~*y-H{)y(}7{L(=-e@m_Q8RI@!`{b2TH$rM?X<C61NWgC-MrrwoW?W#K9eQNIRU}YGXzWHj3$<55lnTHUHEcDO@tM5uql%?xD44w_2@YbqS<#cfIyabvFA?e?QoOcbCjR|-+s^eNf7d72ubYuxCD*UeBU622?ZmzsA1%SE){?~5B>cGhRShy4jZuZl+>Sz%YC@1AMd4O5p{Q&y51z_JgGY#6*JX~uu+HNak}@hLT4x**kOf`CZm>&`ib3mjR2#a0DsxD`>jOe4Pnw!oSY1ZUdIRn7K>WvnNTBzFb*jdS$Um0%e*!J)<T;UfXxy0#w?eSGu(0YooLiC~Os`X*xGLhYG?#bj!r!P(_)jbT$xnACt>V8f7vOK0_I?8o)Wp4*Fg(I42~4x;$^jxGdRPq>VrTLLo%z_PC@Mvh*nyfnAwnlNKeFh2gjk?RoQINUdItZGc3}hoQ(`D2l*Yh~2*H`xv=2>h7k%>quWl*W^{VhE-IE58EG<@AM=+D^Jl;tQmV9h?J`KGJSZXXXy%AHtdDc)aQ3b4)6Oc=9R&+D^jZq}C7{L+;{b&Cj4%V&1fG!*UP*g}RujVgCUu^nk+gb3(@(8Q~m9G>H(p3_Mo1L08*Isv%5@&^wmgxYh-xShfqX1FIO4dY+e`!?zEOo{H@3?Y@wcsNt(yC*W(`wpi4<un>HK~M~*k!I!N-}#nH&<{8o2o9AZF(*C;}A(yJhb3f;F0ggp37RKNP*z;OeQ2Obbv^Rr|83C-;7x5xzkF?f)f3r5LxN)P#C9)zv&abfy%v7nMQ=CMf@yf@;V}|{*r#5yDK=C3He{%Flr17DPrIN=vBrvpUc=+Nx8nj#(MeKIPUN{+x&kR0gS6G3NyCFR(}X~loLB?=!WQfCpq*g8u_mNSB?~!c29tug9$DHsH&aXVLkc47Y{%saZ+ggrxlWsKY}<pYM`@)yG_uTqr{vVy<T7^a*N8;4@wWuu%LIOhiK(9&d&N0FQ*rB`lzTr;Y10hFb$l6N>pyZG0>o38OH`y$#qhsR`pcuS31<m!*k2}%p-Ah&$)j@Lks+GT<%!Wz{(Z2Rb-RuP$9LI0J2O^nw#~^87irNVoClw9}-1K1-K^=Pg}ll_Zq^pFlmE{;5WZv(m12iMveJtX2i2BqD{yQ904ogbE$=*r!U4zT@W+5dYo+|ClZauH+s-|5hVrk_`MK=>O$ZC^Y1a{LFxY;DXXH$CY)%z+CoK^R4reQ9q_N^b1Po+O*PkAryH;9Z9=>MODmL*98xTu{~unijO}FxgtJkD^eza?X9}L0v7<i``7!#k+qhc<hp)${jMT{7IwqH{DAI;cmuqpWG>r#_$ZC?zUg;V(DhFqGX&&vu0}zwCS*zJ9naTttczxx(5WCuJj~2kn=?Rm^Bmh4;t^s5P{$y1VFiK4fHUDs7G6iH0O~?&IX4?zOFB95<jJ8-(e!C!E_=kBBD3RX{CLzv=jwmvTID^&Pex_Wrxv}fi@=9jYF~r=ijHa#5eX#A5<0vCS_<qZf{pzG!b{)(QN#BQ0M`+Tk=23Hc|D8_`&)Hyb(d#*f@<WzB92xzQXy5W)S9Um-)5ZB+JuXxyO*2NaE(H@@lM)^7%!KDh-FNCO?A=dVPe4{;x2fqqqmz?nV{HeZ#*0%VNrpnC7*W|{O^+X&($uQQu*W^R#c`W5rvo#BnkMrS;ED_e9cZt)!j(^nq^C?#Ef<1w=!in6n(ejBBJ%pqrEI9lkwX)w!=G7YFdvQxyE>Yt{Yw=DzL&V7jh*jmO29zryFYr<e>qG=Hagp7kuHb-JTI4lQnbmHANw;JLUMt|hT@YLLF99%ubGqK87P0&1Qvc}+yIY`^%`Zl)ssXm3NV_lk|g{I67%AnT%=I&Bp7RKPDB7<$PsrLbqO+^P1&6~)@J5{j$*COyR#Jbi&%H56_wY4^i{!21d>Gy!dZEnD&5RW`;kFKrX1|A#D&eat3d;QYnzoV1dsuhuj8ypna>cc7It-gkB58t-849`4BiVqw1!6gh6{3m;3u+3Lk`VyFe1cH+aiuV&AeV{pkv5wE$xK+&ST|AO1dNl0d<wH-ke~<<-8CorU=G;*A(mH*D6s`!2jR6$evQb6kNZv339zgHdO}RzEBCV+2S9!%b0-0an)d&YzZFan;?_#5mlm4Kqy|nb*N!AW)}dEv~~H0^h%=8LYaXoQ^-?q?1QiR&dRNNvt-;Kd?*na%1!;zgpZrWWeN5SH%-x1-Gk|0&MynhfM^2TJYgvU@DipgfRCGHt;X|rH{3wp9)~s*X*Ik$#f%4{=+c!d5q^+xC#KSY5$)bKxtY!BiE8|hP)EwBP=$tYsG#U!(kHTdHmJgbGC4yg326nr4(<@*h67c14w<$KmIY{As@J01zChS$u~s<;|3zmprP-9J(rE`g6^R(#nfkkI6&WV0z|R#+Va3{5Mj$_oM!Jy=K(y|&iUMrV_7`Cxuy7TB?&CFgY7jJjjDw5e3sjK|F4_3EHqaOUcznLcAtx?%{iZkCk(fhFoD9Fa;&reTiMvrqRzoSlC0mauewM+d0E?|uhaPSn8CCf_iA1S&|KPL6wlz_x4F-D3tuW{=eE}j~l;KF6g(Jz!W#^~<ICwF=z*X%mC?5J4S6S>!ly;~wu;<j>aQyvL+j1A8I_3F-*+>v@?eyM6&!71o9f1_tg3K#^k~yJlh(}HUZpx}jgkGmk&S(J1JnNUpn7=kOyzub~Y^8rZtc(HH9^&F{#_t4TQ(vF$wWUX=z;|6dCz2_+bjuq?VF1A1BT0&|i(B^`wycgxRwi+7^lO+NKR+=E|J%*xG*l|9<-}4?=am$TU&ppsdW`|>QsdB0bPg^}w6v_A7w5djh0s5**4veYC!P@rl=8dP@P|Uq4Jy*-#hDy|q$9{Rl!Z$bS5<og=p_%dCi&_peiaiW%2h7NQP%(!L*b{AOI4b0)$8_xfKX#V6;=Uvaz!z-a08Z32HNu7=oTKdMt_(c^v#&@qN><CK?%CmL}@R=zij6$94)ou2Lm3{8tv4xuHJ7g*P0;&>$A<mcu~_OE&bu?98N@>DT>bchREX15O-iue8)^msZBuVApU+$4;s(-V9aik$r4TGVFb6l0)2}=lAyE^ZIDG#=p{@#;qT5P2tYox=@6M^ZSh~GTj0>lRmBKr;g9^|b8qador6O&G0^<%N*8btJX8C}*e4Rx%iUs>0Wg7g3vXa`&LQ5A@qWUbzV|U-aXj(OZrFQU1?+_}&HKC<h{6MPw%X*VzzMs2{=O%}?jd(f(rnq?+Hisq&st0rWAW9ZCa{hO=+a}kQ4(Fo1E-VytFpAhFRir~gZZ1RO<u$v3ZkOW?ouxl)MiY&dD+#3A>Rk$8@efYffp>=5Vk}JP1J4C$qP}+F#L)~=c$&0sJ>CiW^01KhwC=`KPpAmT?w?-K8!G%mUy6JUMV3swfWk&+svWFGsb6_&kQ`QSjevD;2ohf>?~2G6p$Ygk<Gm!+vRpci%xy=y|_u$SPKlfJtt`+#GSdtjB~)s{ZB2>f`58L5z0jcs8D4n{O>{gx2rR3+~~?|hdWdU_8l7zG^n#OV9@n_iXKVf0x^G*9s}A@t$^FFRF*UItl$b_UkjJ}xR-*8k;)cjSQL8*-PrXg7{^hGa(0*%Lz;2u$mdNLdQx^gNS`vAAL=QX9cT}E!+;}Q&_niz6xy{gs|9Jv6*imxLc4Q4>yxtiCKRmX5Jar>SXSoGM^zYncIg9913lM#&=fQ4xf&g;c}dt<%@4C-T$=@znnF0&6aV_;CvrZkm<GbGzi=TB@QY?*0}}HjEHeUqLD83t{PJ76d-bGCrQd&<zI+*r;Farg%zvw5FE~vBZQ;-Ch87Hf(CC5zef&#(Z1|y{k!?e;lwN+FnjhJnBnCOqv9S7Lr;pFxX%Zw9@CZJJ4Eq!*+XzX1oqiUc`Hr%~+lHQ5DwN;#%8wDb3KK?5s{z_=cdmA{DziUyeWbR4Ab9VLq?mJjn)jV8jo>9E)LRd<3Eb`=V1lsU?Pm5M<p$f`#_0tScS(KwLX4KBqZWBXN)WVz<CO<H+*LqLq&+q?od9fTB4S8WOgI&GB|4EbhPX#Ev|S)%<@E2qm;`D$WPeW(S7>jJ+D*Z!JIB*h<z^c21^Y;Vt@KR+mAV4)(4&;+9HzJqA6LmJ<P-p;qa-}3wN;CoxtoW0EOdQVK)c2*MO;Lhrv+%bnpc_laB~j8j0sVk9nI=A1`5(7YO#$U^;>a@0nQQUYR!h=0D`G^(?9KkdICRpafKrnvEq}?7}W~E$CQZX06^PZQ$<vy=uFEwK`6GA!*{qkJ4Ij^gJS=ECzgO}k_LnU0md_0{=Q?-<`yMNy`=t^wKedJ1CM_;jSrzm<^J8P7=@db?>@1!6$q&q-QHx0JY89h&GXBo?Gfp$6ytv$#PLF4$4hYO8mM>@prNwFUCFNBy`GQes!5odfpwtO%0Z}>RKEUjP##_h(OE6l<I`6)M{xf3f$zMU7-Nld_ngQx!T?EuC&6c=#w#!pyGo2Uc#0@!<oP5WtqRgY9$+mERVermHN{_O?!MvrYTYEV1t0NIjEn(S^uQGn+R!@9wmN4jnz8Yix+7lK;eB|tc{iMU@;!kFUTRVK9_{hA`bi&Rh?mOW!C4u%MuGZevI%Hr9YRF49=f!{c$~_c`SHJxH<3tR;hHbP-fZc+JZoLYz0bHurEw@PJ2yKp>4K4_zP3J9qaG%=?II885GC`L7dS)-T-R<z{PsRijP+I|yrGGT`&Xv@0vt)Frk8?zz15>|*VVzahv^bEex-ajJ)!U^Y(+x_wuqJ-#D*`gc=uVUjES~KL8?nm<V7pf6*&wx6_}*mWNlI|Tx9ZZ2}Qh>+MOykG18uGrEY(^#4rvGgR_)GrGh(?g(~2}GGn}ffqFgx;^%1Y*@dLUNXKP;SS3o%Z3b<bo(%>te*Q*j{CWM!xawU?3B?af)kQa-Vzg(%LxOLZegK_(pW@<WoAg|~5X4-r)YuhfOG@6qdLTq_voSL^0E}yQJT|GO_vQCu_{Ah~ZHCpGz5SZ8{ZG)_n&!a_C=eb7_I42J+AjA&ptk{LCBTwxcZohz<u5q+mSWWKf5Hyb2`gx;iud#T+jQs3OoxJiWYei{y>_jH2r<bx2J1Z17;56{jAyns>tY94-|g#tF$ocC?CUp&v^wMnX$FEY1PzuT`Ts$oWXTDJ7qOsJ5^?4ye+0+N#?$h#<UlU?2G}wviX$Kox{cuvae#mnqH&f;+ZINO0K)8Gni&CP8Jiz4O4fe6J=mL&nhT&TC|l7NG);##nCU20W$k4*1O&B+3LC3~V1;opw=JiOk+65n96&dFtj&LUn1Hsa+->+Rcrug%s|CH^M~!j_>lU?#S-A`$SOXvfwWgdM=c&eW+b*9e8b0PlD4Um7MvQ=0@zxO9@{T1*T#vSd7m`NIE-*I9h<xO8*h6pTx{oupjA+srcR6@Iv(`C_b;>2e+<b&ZRZpdgBc3qQ0%CD)0_-pBkddP31lc2c7=9>6mn=niZZQPDV)J_%(We8Q%*EGbB@gF-{bcA!cVT-Q4|fL#8^;)Uk!RCOCs95c(6~>1=5?Aj*TQH@!bL`(_}Vg)jwnfUZ<H@w8Nms{N_W52Qpi9h{1_K04xFe5@a4=f<s;zFZHyLI9TjOxpc|+g5Y<%<>GuS;3dU&`R2nk43#m4>Nh2fdO%OxbYW`y5o_<QNfi9?4GWi7N0PG<lfPd8{<76PEk`ief3XCvz4BoYQfj4A=CMG67sV}XZlDXq3wHK-bFLJn(BDD-ex`bRhBQKJLG#jb1Y))p*=3uXB?mf3d2KTJ3o*D}KK1{$Ot%&OA3oo}co%R3&c{;%AV6=&zX;vN2|BujlKs&dUDJ41#euD;SZ!Y4nUUgxxRCUNImp4)H!LM<JW4j_i5W5ucUBc4e-s-aj0NFsIVyG>DJ`MWzZDQhxIy^jt851CTfEmZ7qLOgHs$e=aFD(lI&ES2#9whc7g>&ho9qd#W!p&5m#r@29EAGU()j}^KJDFjtMR>rJnkGU1C%5>E_`s;mk>Uy0i&G)7#=!BcC3*c3LbE|tr=?mXKJKKy^b#QHbrh1rJrqDB@2w`RiA#6d&H?Alhv7vZyK)AU4Aa<~7;B!UW$ZdYNFogqX2^6Ud}`nY*$I}p9Z<vzIB+1{l0Ozt5MXHO>$fKYjHJVh3w92Uz;$^l-XoM`Y1Beb^ail3bwK{KaiChTwQ_rw{sl5wp*aYKKWfwws5xD1Il`??%0Di}GSwJ5xgie26{LW}E;AflI1NG8=Manc;vCYk(;9%l91bQ7e$r8h;b+l_7jy@l-dRJ+stNOj0#Sz>h5}ts`!Qe=M&R*0i|EbgIS`j_3k3!@w__bR3`_RIUW}W@GK)A7tm3VGHNCPJ5frYl`_e1%(H9h}OpxU1b6g)M*)Gs&PJC3bAg)X!AbvMmt~N}5gh*5mB%MyGSY>g5v1;i%G<Z?A{%WD7JT0xPk=toI0(PJU65jE<GZDTood@JafcAZsE%H^(JZYde*t<_F$50TA|0<RbPz$P906x-g%tN;8nj``(5w3q>{>_5b{|GlDfw;46<>*2t^X5-Yc<38B*bV7%sWk(a`#ZeAVxc7;-+3ov2=mMNa{VWnjZL?Tuo>J$?>4l4v<gHX&R4)#ylh}f5AyfacS!J+aVK2KQ!9wPGA!x2CJy>1^u??=Oq8PDpjZTwf$7s2oq2~#JcRcvBEbfQE>uTV&rpmU=lm%7qnypO*pcj9K&lqq-Ur2Yse@RN<B5O%@zA`OJmRr)(Eg*c&Pc1H${8oXN>hmp7H~yqgx$z}6Qz7A<47+m8>Ffm$piqHD8=AHJ;0t-PD738->c0bwPUPBgM?z5dV&r-A433$xq|;yL+KDmyx0K>l3pxr9+eUHk|P(fX@uZlFQiAepngLFNfqzJJCl0!BgrV&)iOqVhu6OWT&x!UB#u~GI<hWkaz9Gpm74~e%ez$;WedB6C(&f}O8;ViSvclw`)DktyELJGIL=A~T-KYg6@|+$)$L>6?SOZATD94z;eAnFW(!RaWci!^7U$@-Ty-9!7Vd?$rL1GKpn)Ewb)|Vo98?msNO|#a9r%5gP|Bw<KhM=~s3bsG>$K9e0}YOfbFUdV@DU>$^i^btPKI6EDs!Wu*5ADW+W7;<v>f)?N6%06tm^CLfOv)l3MA_uISkj4-JI1hd{P06v4&%Hzr_3)3}1zD1(H$C2XCjw%YlI2gHb$#uTY-HrYB%-7m+p~_VL48?eaCWrorVG*3`naHrg1)UXH`5JvyRjVc%_d4HjNS$MN=wsgP26I1<!FsQ#ZEUm8Rq34&Ce-v@%hy&#l0TpkUm8bgHA1G0bVj-?7}=-!`i*KKXr8>cL&Y7d04#~C!5R)}^n($|y<I}gJo5r|>m467I|IM~-gL)|ttf$_JWcmh^)IMcX|wNDVvNcLp{hi6c1D4Bp6`!fAQXb^wEY|L%Jo$JJ$Ysz(wP01U8qpi*{1d~un5rJQ~4$%)<79a)J35@S>jKO%!2rx-R8x|Rx2XxguGZ#X~<X(PRH6ml)VkL}FJx+#Gnn?oYR&sv44s2~yRk&NY97pc418O{;<f;bDKxnCllQTw@_pmrA?D)!W72lVBCJs>kzF8?l#bF>oFG+JK6VYJ<5j;qcyfy_nP#=r+WYIpGFnGl`Ne}4<DqD^O5?~*)MxbqZl9F^-_<dwU7vF8yX>rNu*ZNxm5Gqmjwgk{2V4Yt>y8gTU3O!K3*i#Z;3A_7!oZrF{yfE{l;7I_V7F4=26`B8Q0JFY{8eEQ~zrA-2OYsju3tKF^s0d!-bIgS`*p-CPp(_<~v>{57e3iwbN?j2^50~_8ZCGDWDcWc)acvvFL)fkF8R7EObDr6=+auFW(3ZZx0Ir1>aWJ_2_rutk$t#!1$ASKdLCU~NB+Q1~G?RUH?P5-I#R1(LYt<|<$c(0b1H_un!2}4US6G{yb1PcJAsjp~QhqcAX4TbDl1@>4pvK;Hoz)1LT}su%Of&if$V7?fd>YJ{h2ut>Z}%Zto|+OCd2q_%YUJP9Mv!FX0;MFyPT&ksp!_N73Z6%H0ks0Zci8Qp?-WTJD7un(gE!ey#tnBcIr<S!)aFNb=t7CQuo~jj1ya#;AUHa?FBqdhEdoYf8>&dWbh)EM%}OS0jK4Ut<t;jVVS5u&U}ybHut}y*EH@S)o90$L9bA|&ZLidsL^d#`=v`>|K)c3zo64qfM&MxBhJ6Ocv|FRZe$jH#vm9Rg*Vi9uWTz`?BsHOL9LW%{VhZXp;7ee?H{?_SYbQW;EtwNW)>4Ddq~F&tBHrNHY%Zt<B3e-or=}$iS5B`QUKy(ZkN(9N7;->N%UM7k&qF;+R@-tDG_nn@jf<V{jc={Jq6xRm2|xut0d=cV6X0$ir!9jx8_Nd=)C?r9{KX5tI6`heEL$WvBgY$H!^Q!E6bCS5V|hw5s&D}0D}2ahf>&_y0#NfFn3}O(n<C&%Ech6%-=Hi|^+)Rj+3ns|v(2B_>4oT~R~$#@Cx)1N6Sfk}J~_zN7Fs13_xK9#)WH`#QGqRz!24B8bVYt3mjAc*`ITi6)<ua?E+7I{9A0qKcD23Dw;uojZmENh!KPHb<sc|z6~O#}5vqlGr+hJ(bc8xXUV75@eoYF2*rtL{;l3UsNgX0P0yGG!V;bFkYMq0y1{;nl{$UB(2u52Wg<Erh?PMsF^ws5oo0D4CmX=89u_W7kNSE4teW--6RU+!#*HqA+ovKz@N%Tsa{hoGN=(9CKtz)YWAB~x{v73%z37(LEy%<os6nH=&E?zZ$KcY-~&KkAL(ouF|-lze=tfWjmOC=v-{r=)wN}bcfEa5X(0`sY?pN%?CJS3+I?fzlat2nAe%jHM05W*(kUFZe^(_F$Lrs5ax$ZZ**7f9V1kIF+879rpV33lbrhJ9MipMjF+;#OqR$x~=|$)Lui5pI_BisCU7Xpa{!zzC`;?b!ReAH!MfWnnvQp^wDsMwSw6J;|)?YQvhi+6w(P!-!G6g|0=EEshLcoRZ|o<A6k#7cB`G<P=3X?Qpu>f5r`+Y4Ql8v0Vt=_hVpnSkct3dE<{=k@55Z#ux@cE-Dc*!31xqJm?F$Zy<Jg(E8pN*m;L}24`qH;@_tz*ek+_)q+xp8WDiEmrzbY<1=nhgo{V@E<nFQ+q1EM=&Bdj1p)!Je;@>@O<wE>TpHQ5ZZsH94fs)_5S>gtw&!4d;HObc71|TUi<y&OtI?8LF^W|~rECqka{nCo|BP)6wr47UduiFS0$CI~0?p0%-3D|VZFxX2CzIiePT?oz!$+q!Z<-wIbxl=(c>yfgi+~q|N}9dEK|aVqVF4r3dlnBBU%6OwP))O(;_iaYylM~yzGB`4pt5}u(WTC(OZ818dR3t9FV$~4!-g#_RmD<Powo>F#!qvTM3S-D&F4NWpum9W4!sXz4;iQulYjz9IDe*Uu=?(K0xiz-RG>LLQ=Zc6?3AY>cF>OyQxX(8Y8#XvolD5mh%-8n7r-nOtU{617OrY)NVz<3z+jeq>$1q1fL^L0jJT2~|7>Lp>OU8rSL6MNcrElkO)%NoXD_B}k#k)@gZ*9V;k>0~vgLy@Jpzit^aq#kZbn!+4V_Sw`Fo*Fgrc{v!Juf^z$^GesiN^A=SBA~;CR9~{9cIdgP}i;iX<Z4dX4Ngf-p#by0%p~P=Wy>JHi@UQw;NI0aF15XCz#ewN9b}lx9Fdo09tZ`vpGXKqU~LfcOa5kn3U_xOK>Y#+J1+fXmfd?H<`!<A$p_r$;=mYf!P*n}f{At{3ODdz!4%Tla7mpQHKL8C5qiyPDEe9x^)ZOZLWE@Az!am@Q|{r38#*fmK@HA=|l{_BJIpbE9?&7oh|J6|DhO-3~>QBVK{q;EpWehWQF<<GYvNTr@OfqN@edoQ8ULszNG-A1Z$;Q#?a-L~8X?XE7A*26&-X3hwZsm7Y#4ZO*S5)q)Kku$$e3HF#VqBn5Vf6e3YlZB%WYn3e9zDxjB7Q|5jsgemyEVQ0XT*J(rdFcSClgRCA4(=#`3DEamU=L+JH#T{yMtPYEYWJTKKSE@<Ed3cJ=rxX)tU|~Ipr1yzFC1EQ{c}F6#zMi`mZp{EL>HD0rI0;UlHe+^!%QwB#sx~x4rIl*zIi4kdm@a!_Zpm6DYw(e9a=Z3h`I^!Zs!`esGSPWDs%a%*uC3@6A(i@-<PsUKW47+Kpdg0i#LoYROvIzQM~lF7m2DG{)Ev1+z;NebQnz%D$xr*CRHrA>7Cji4zXC!nAUd7-<ZU#mg_}~1Vf%@fL8a5h;w%<AWWkopDQSx-IU_XlmAgy?T?O9FybpiENcj-F5#=JDuPTI}>%=^AKg+a-&R27M3&;QbJ8=_%>-A*hc;Aw{322KEoEl8?)>ds_+G7vV;t74MpG{b_l0}ubBD4Vs^We4)zjc<#M`ZWDXe{i8=cM4uqZ!6vLb|OG8+V0<-)=U^qUD=MJfhgrXo=i+l`GV1muk7cy7de43x;6|_Sn_y1sJZT#~chB_p!owf$+p1QQ`#n&2pgRl^O-F8%d4TJW{k6w*Ay_FnZW&52w97P7c?*D?~w)8Y_Wo-G$jM*(?8j`l~!_aTI%yFY;l_MWZXuE_DDhRB1BBnRO;PTlQ=b$pmqs)-8~2HfB4m)HRa<n4vib07{ejL<Sul^qYhQ^5!Z32OVMl+lgWPXdElANy$HRJ;zguhsfm}_4~I7txrm{V3nek4Uk&OlQHUsH3?F8xf$issS?j7G7q|UBvWnz`dyWNP`+5~f=Nto7-qkI4YTlu$PaTBUaBD5GrkhMGrMM`A8$N5&ho}38W&rOYnM{5l|T?9qp4FZ9;CyJ;w8oi`5*P5`AUo`*#@E<>^(Bl)7hRI2pNd7uS5kT^o4b$GUPNJXXh^qy^v+kTx~U{1Xm7RN(j{_knr+%daIknnV@rJ%Gvpl6r-%i5p*Tw0mIX;>8(Sa@L@_`bCP&7Wt#+%U)Bn4In9+H{J~dVEu)WiKT1z>yoxR~TA3pV<5eD}1`#q=s^b!lurxy7L9o6ssG?zHw}2CZsikJ;b^jzN-N5!IaQgn1meWpJo;ra2R8^U3XV8zQCDQ9@er)lRM0NVEzy70yMl4WAU=y1`%~XX~SREarYpQH)7%(W6^2a=<7cM$@o=Y=Uyt@etnZy{8AgnI8+Q-m-NdpYm9`5mukjBn#T$tW@@60ms&Q0Y6MVlfXMzjzk7gkycj>RtuX8%*YkeDQ4H2-RV+Y?_^QGEq5-UIR8sR39dm}1YU9fiB{LO8W$C9iUEa=Yh3J6wdh`!<;#Hp1+9AjT_t;MTyqZXekYF_8>V`dY%&I6%^J5cd-|4YxWVoF~!>zDAD>Cx($khtryTN`@F+Jv0mJ8H2|x13C_XhoOyEfK{lKO>wT4-WLXbx`R?GdW1=TpE~K|8?GJpxSo_8CNezAwT#BmSAmDKd*lzQ&3v*M_f+M~{2hI(bpGfJq*%%%lNh<drce3&wgpb^E9bsp^A8~eQG(<y{EnmR&+f!0_zt=*$4umnR(3};7b0r(0f*#LGOsKW^$?iJMJB}#;-~L`=3O=BeOo~@eb{X`r^K4#V43&$yviEtgfkYlf8O>o$bjFJBwv=xk)(hIy4c^jn(VNZ+xvgO;^#10%BDSk$X~^Uz;C@eIfQ%53xj2kzX0v(q35nea9|-Iojy+bc%Vmb^X6u4U!L{-XhpX#y}LTVb+pa>9E3NIZQj|H4wW<&r<dMcEtQX&)#+JNSe-%le_zvodzI_$IEI>mT8TLwB}=FH!BKkt*y>j;ophsRM$TyRg_?W3i#F={aq<6G;0|dpX$!Vp|NQ}|nmK@s*oM-XJuxFJv>TaEp+g;>YGdeb!M9~oGF%k`ih!+H8{j4a$id)=_V>6tPvqwch?<X;MmaI9wP8~}Zx(bqSU$YBsaqkcJ54Wl29qJ%n|CmX3uu}g={NC?<R(FEMp(*qJA8&hA^!T(M>NcI%_g~Ne0o7Y*N$++tM#Tswh#$!zrw=H)Cr}e!k7u&8+S}$7c+4kws+9L4<jEUP{#0Wgg!C$WAeemEd9=DG)QR!0Sh_!spnlxbZ2uoUm2zyvTx7!_~Y5nGisL=v_qes9dkcsiydg0NTw~%7Rgra;U(*#7Z2^kh!xs5s7x8^n<QNozN)#gOZW><a`28RhDooSYh2(M=L#^aB8*&y?ZP@k$r5c0u9U3!mI-Otnb78lW|&YbTw&#^u_zYTcF;md@6Zu4#O;JN7eRc8)>xCdyA947e_iR!ec5|997)`{`=MG)Tmo=G()4MOV;mM!e$FCddLNVO!TfMdS)*)c0}|{zJ0OHqtBSrivL#h?LsOw0Q{Lc0CNZ0`-|qk1>=dy(_1@np2(^trWfH>yKk~75hf?hvd|WgLK{ojNQG?!d($NOAIgyc^lJ|KUD*vX@KrP>UjxH|B-E=vMYH|!zk;1U|ES;hEGD;GDSzwVsi#aQ#m9S<=@5C@RQ4zy5RN!o=S@FIwwQ9UQ(0H0<1QnMr3GNF#_H9`jxJ(&PNeKZSldM7NqBl4$_USQkB5DOWlS~kf+E8-g)OCg0V5+uE1g9sXV_YUHEr5*9%Ss)AlPb}(H$MMM8-G4&u1PE%vKe6;-C%Uq^s*NDji{qGg!9OT*2Xso>gPO$*%PK{%JP~~Xs+0TXmM{>2;Vuh5hk#s1HQ}Fm$O7!!W(7Ght;cXN3SahY~stBW<EXEk~9H0in;*qySWpRK(R+bysFX@Yu%y_;_+)i?}C;AB6`?0UivpcF2Q)P9t1kVcPu1{#?xg(6}GuUmJINHTpcy=M^f4D`9+{pzFl}HhnAvy(|2u5vXn`c9R1@0Q<4^^foE_;589h|mkRIws32`o>SvCIZv}*b@ue+kimFfy^XfS3nQ9z36`5S0BC2(}Bg@Z!*&PAhm8KILb(rw~P4xYF;^fvs)64+7sdzEb87<*1Uc^GcZ05#zVmzH<=YHED8;F)i%4i)cHo|~SbBiNZCB=JxMxiD#Hw6q#$_k=3C2_iD*vJ(sV=2P}@rl97r+WDp;mf>9*9CN($_jk+m+#WS_{3K(3oFxkcL(<fB?Hx}mt6o9>2OReoEY=c1=+^bom)E(X3~uS&cC|*f1u){iRbKDE3A13`_L9?5}l?vSa93ai2X!E+wFCXo-pW5m-YVAvR3VfjN`-<Qzg0mf>H$zk@blBJ^<vLUtN(D&fFmUskxz~G9(_<zmT1ww2hBWMXbSBB~&j@0;nNd8idbi!YsdW{0w#r%_3Jc17xR}F{2^m1TZ#0$PvRPQ0@7$0XM0|FC!&Ia0uM&?=w;|je-u;X%Vbrntu=q8_L-UOVx?o5EpOQmh!v1G+$Gqbz&JJvl-%u8C~tOW2MVq6jxw65WFVoQWc!pP6eU3LTOn>pvFM|LCn$>ezvLavGqJL(FnwLoY1T@?-UYp57$7IIpcrx`3A_(;Ufdb`JVsYZqIrhN?gM!bH_KcraTWD-G-r^9TfpWGez0XM?SZ_Mn56Bir^30Mk9l8RrIrnO6<Xpy#1Q(p}ZCQY#eafIDQr?MTSvxGS0KK>0^gW!fyy@k_<=Xb$BBp8qP5j_bw?dfQyu;l_7a}7~MR_$6r;t03k~7+wou`tOJti<!DNv?i0~egf&1D)`QgyTL`dvB&+MJrsN99`WM)PYjHfeY;f;wFL(%mcuIahL*lm=32PfX@WOz4(*QP1KR6?J5K-rF<`$qLM^(4vz*W{uO7_=xeq}_uMSqbv!O_1x=;n%JL5V~FD8lH+CJJibb<n1bR%(|I*4}W@1d|_7RU$X2dzH7K2f+$+uUr)wS!s4y>h<|2?_}9$dq#(r(oV!kArih}IEpJa%}~l#JCn-8?hi~3dp{OF#O57*gQb6YA)WZ=yR!&Vv5&w$0O>oUch$gYn(-tR-&v&gUVa66^1IvtD+N-4RLudb&2z>M_kz~#uLR*?ms0NlalrcrHkhE4wvZP+F6FkVbw=QTY{`Q*VR?H$K4U9_EF7><;#Gv&wX^8Cub1U-RDR$PE?7u#ZyfmBFJ6rq$FZ{YNx1T0l~>>mI`uM$R$PZv9}-VeBd~CkP-1-gHi%coc)Hm)M#APUPtM(##Pn<@3J_-f236Rr<C!%jtDq+)zQ|W{U5kI4+yQScXU7bbVfx%0zy%wOx3Mj}ki92c9&|?|V({X>a~S~9q{A}<+}M;31!c2oB3wDck(&&f-Dw8ui)W96QJe8~V`Mou&;d?g^e+DK^&;pLE{^rqhS6LS6x+ae4=Dv>(yI3-JnNz|XQX)Ob9HwJ|LtlLNQ4vy&8E0qXwk-l3x?PM1h%g3L@A&Keo|fn$|W8t8Hkoh0KIvFbd}Z}>(6l(${uHP+xF&pc7O~YX%!kEE3Jzjj>>!%s8I!&hU<a9bI)ZiRzHd2e+rhM**)Z}`*{5)`Ctn3!3)addQRr#fL4`or5bd2_^pdXXDoMSi8+t7YJ?VTq)I~7Lqd?LMv}w%Ivx4bj~+3eMo1ZDq7oCO+dvFQIXFHIhe%D2(K%7+3`|Rci_*KnRXGi=6Ig-ZF8sJI9h)=b(#;PoM9E9&5^|m3g^0$~Z=McxJC}%;#`r}cDedKLkw|L36IRXp*o~{nvg%sro7(Dm$#WF?;K~B3AU;Q_IIR-yJQ|k3kno|owIn!P^jIHBI)*Ld7P9IFbOyLofu3g8ocEGSB-G0Np*M#bYVeT)i<fR=fqNZYW8%jYNk`OuBtpMYRO2A6w<RISn=tzkli=y!KXr80GJYcnY&1c@$`u5pI0}Kn<B$bUkORe{?h<nEdg^MMiQAFcVv~?hQ-VZX?rzd1aadBF2sFR==p%xYsO1|P-C=^*N(t;Cu#A?B@v*}?H+0FPmsD=4qdgcTevvs^iYP$MJws_xq!F0;#HOZ%nL(XNU)fA1Rvd3#IGhy<s1ewm8@%_GtT}MJjcl{+Lw6#*Fe3?C<?iF!pPW8oQTILkuV@Av;2xwh7U_~&d75;r;<f!ybD5QY`|PD>VJ{3^MH(*>Atlk5Il(cN5(t~VH+3fw&f=t?A~e#FIeTh@e452nVD@g}S>HCbRCS<DhZofW!X<4&f2UvGuo16gM^w(&W{&oX9pzI6h>Ae5^;>d+=^j@qP^4@HtAo)>>AZ_^3It?O+kZm$xR!Km)auiVo>Xvz8yGz^&hMpE;r)5i$S38(&IfMkQ{CKbZa0BS$=j9--l|s3zB!f=lc?X!Ztk;0=hKPqOL^IHit*HsJd<})GXZdg>JB2$P>jui%PS$K*;?Kr{wv8pv*rr`H9J}HngXvP0705I?aB(k^+W*Xg$fg@jHvvQJ(7LioY2+&E$Rv8F>O!E+DmdbC)zL$HiU6kBVK=KfgA^z<gzZbb)G-W{v#k*z_2ox6CK?pZkL+7Ia^&+u{Pm}nQy(hEkXslj_v@^sBz?`vCA)`EA9z^AW;Y$IkT~@eMbs-Nkuv!Epr^Ai;N(v757ER%uzX4Xf@6zgz9e-St`@JUoqk)O9f9<W5VtnenLY4kFp0H?A8|z&X7fHa4sh5J*9WE>kU`JNFpPZR>?n`s>4AV=2U@)8(RS6cQ~WySsgL4kXge1n$`=*!o>r|7XY8ga;me*rmOwiut#AORU6M`LqHSp>`5<<m#nB31CJ$$%Il@(4vo)1Uy^M91V86mHXtu8IFFH!@6yAc-@J3R*QmH?5jxZEoZbIAvT$MQ;tn^}4+C2?AXFi(F|?&RV159i{Sl((h}PO82*};#L2!_=#Vgt5L&fe5*vk2D7X=|~N&KUTpo3tR8cq^)jaYNzG5rOC9!PWQ`R>P6tG!N{sH1I1TZ2qu(_JLf>tBE&)EOVY5t9C&KU}s@?3OnRG3S{}U*J|k1HB$37SFFe<{%fyY%J9CI6aU8xz-^tdAGw#F?V=o`E3&Pb)LJ-(!&zl6{s&?cwmG>w22wA=V@?B=;p5k3Ihohl9d*4S9x1(K#d}56f8Zr%PsYN)x0uTX$`Oi2B$cCL@pQHftqGOu3&tXjGIJALgTp9nP_w;o}H~0HKd4^kk!fa!C&;~zhMgvK;5rzynmoYmZ>9jN6wCk^rG^vawb%q3++_a6RfUvzF&f!a8_h#<N|Be=5n#h2M3H(jWQFpO{9iXE=rq@ZYpXFRH7C623dSEvDCYT(;1=@Jc>zKos%uYX9M`@S;xCM(zcC^k12MsGE%Ns!BNE$Qd34?!o0(_bVio|+q`BDP4g^1407FbN?|VNe;f4ZJwM4uXa%(dep{!*1E~KXqsA6t__`65?gvqdwB#QeqwQ|Wce*NlOBDoxjFMp?XaGFNivKHkN5yP{#%!i&l+~=xr6@lw1=Ql+VGf6Q!yYN#PI)5G90UE6^PNTIjX8o5&Zaa4b?Hx(sC+N=jq@j&u-Zyk<D>gd9?xtGZUD?ST+WuEYU{eGAXIj~%tsPA-@xwQQAG}(i2Ro~UtOxdg3VTwEc{5p0W7T^GTx0xF&8$IK*z0SU%U5$VsQdi+0=@6L38@CnX<OXi9=q-JlFu5*8+10CE@3XL>4m$%GqC_z}!juUU`C1q%($|3qUhg$KKK&Ee0C|u%)Qe#+T&7w6_K9zGVb5el-g5Z&q_cjG*{HALkDQVKm))PEn%dseizQnl6zu70VV+!o#C-(g4!6k|rjUvW+`?Pe^o^UHc4@6+kS-3$xGCyOl4G3WgZSk6IWbXUf;)ZerMvr)!}vlZhyp*LWs&$?1{j`A0Q^vr$@=!&mXKG5DMz1B1EMrMv3l0<oYe;r~e204<yZ=n6Ex8luVG2{Nk^n+6zEm-Y4{5e*Yeb_O9O*eZSzX1^tfSw<?xTrCZ5NR|e|okzgXTKANR@VXRlD1<yWJl+s+!wz(Phhd={-y-7AAx3<CnyNz&p2)x2Mg=^@=E)YIBoTn5-0qy0vl;hR>8Vy>hQZtyB&f!XmHMmlY!nZs(3B#lJ5qedOu))w6bIZT1OMB>p?W^^uX=HeO`|U7#XE&Aw(S!aOl9j6()7}&Os5I%5x_+!flbn5%mB#Ib#GZVx>Ghv0fL%^SJ#$s4c7|9G6i<0;nR*{r9X`rcyo=MN$eh%aTBMm<D_|d5)tFJ0*i&HBj+t*EgzEs4lQ(Hl~<BM>@lN-Qx>&ZIlz}wEEGY3WA{BZ2;f3Uj^WH6B}ucwYpd;L5z1$Qr9V?ybI@Sk;YTdmao2$G1kx;Wx#a3X=h*gi`i!QyeJ-yf(kpT?#I*NJEMmxdv^&kbYxG!~v0U3E`!hLm0OjE!Mz8ZEjRS5yGrN%X;iXnCAX3mtKVivPsOuOTFk6T5-9kLH9(*oA5t&vYN~hR6SU8e-ZSvFI$PmODp$^H6xe)N3ym9khXZ5oNg_rX=wAeB;xEl-`iiCn^D~5CKx)li6E^L^1;N;xk>jHY^Db`#u>*RdKwOenhcZoQ{N<!>oQz-~biYB>HTVR_sc1whI<kHtS3K5^}c|&ulP$kn^@Wq;cTm7^R1FS&=Li>Y@8V+Q;>B8@*fPaM<DUjwa3_|)1SYqSsLfOht*)7L~u0%*P1p3Xei~ie!q$ZNk>MhIw6s--o<1eqWQm%>^xKv7PE<*=US>6<R*)lK?a7M?CXMZQl=p~mt%YYD{otyO#RL!Yx%4MRPrlmpP(4@XkSoXf<jqXE+h=$5Q!}B~)kOZ7^QIW(y6Bnxjp+tA`McVi#g#HzYFvdbaTd{y(CvGA7U4u~cqH1TwZkkoV*pIC8DGNxJnGnvS9=WriI$*`9vplR3dazZW(J+SglSFKYPL_e~N;6m}01wpA86f?$wrLzx>mbLgpu96RfH}!%9Td2`r**j0ghSU>qrqZ(jxzQOi)RpxsL1(jFIg=rwFBu(6y;wW6o6+&MNrnolkP(R*A*|pff|$I1NQXL%l7#U)^%+Fhwe^7IPYQx!TXn|2KdLhyAx<{*mBfJMz&d?Z^{+?jbhzjBIjjuY!2NcPd?+UzMkT)W8*fOFWkzfe{*elF04%*gwBPrVQEj~fYw2rHWv@PaQ574&vjwU<@~2EP6>2J7Zq=;lE*3}%yw}gW8$|HACY7lEm|;X;c7qyyU-?e=#!-i?{Mf)z7p^R^-AFVH?Iw;kSxg{hPxiVIzwXUX|o=A>g$~%Nb(88N1f27H1bP=)8t1%2eNuZ<&5*?uhqMD9fW38s|s%#1ll&H1RGsFkQ2WC<vs>j3ala=BhNKHVz2q?NgMcW^6Q}A4xQvNCkC+J3sfrVA-P%lbtooL!ykJM*fCPY8}YxB-Lyhw0M;O#`%snLVJrx1+{GK3Y0XMLp_wzTMmB}yM_hKh6QO7Ot?w0LklPrE29_?|)Y3JWY86eoUy~>=M2QJ|G_t>E1&;g&tUJm7+GvYmG}cF!c|MuV!8{KT+;W2_R{BS>nf?XJA34jfUSpZZ3QCcwn7cA;SV052AYRbcn?ABiYnO%qUS6ES4D@MkYdl;Z-gH%h%}=k9vK3_Q^o@hrwvl1>mPxZx^G_|jfe8C9>WEw>ovxr$q-?NcgN7WKc&9I5UT&C4PF>Oqdb}W%t#3?J#Oh@Bbm)uK5o>-$^Pzp<WWNhTUrtsekUK_mC~rJb*er8gV3m9kY~h+Vu0(#<OE_>li~fK74MeGXjY---$M54w0;Ed0uWqMIGmC!#F@a8Ne!>lgEEMb<;6nl6?jeEvq?Hb=+H?3Jq?J4kM#Lszt=}N;O#I0-qrANsL4UGMH@*--4Joe0dcrr(MOebtt#IJLtRZcn5K44A_u-~>aq<$?q2??aH+wjLZTQAi!4t+~1b`D#q&jE8Et>Q%-RVfQbyS3!=hS2?lI?XOTN14fnVa|Sv!V&q7&QY@lII(3$7{w6v)l>7L%^fQR7nAAdZ=-JBI-)LaV*0J>N5BcYch3KTqXlKV$W*s+OTs6ymu&=AM`T^n4!qu*$%D={9<E?c7US1y0e0eG{OwT$*E(6G(3r{sBuzgmlWceCD2|NseSu0=ZoS?q%%2$_tlAs2u!t>dX9Hc;@xFV5NOxi(Z_55qzHHlfj+K%LEi!!ITy7^@^+{dq*|{M7z2_f0Bj)uZ8dhy5w%;co5Glb9)TROYoNp}ixADw(v-IR@g&Sg#i9ww{Ly~|XRNxM*5>1xH$)a%5O>7GtQ@bp(66<>#?cj(f64{HBVMS0gT`-wTF-#Km4QhTTj}o~Z}g*r8F79KqsYYt_t5yR1<%8uoM2S~bltdvOj1?sO4?z~pKhsW$K4Memj6hS8Y=cC+#!m2La#||cwqBLR{I(+mcm&G48Aa!lcL`d-p<i;C1chACQ12?AZAOV9Plx6jLLo7yc-+!Enwygpa>})+}D?yyx&@hzMxR@iQpWJ<mK}+ZwexomV8VO2r;02NVetqqV=bx$5JgzWvz<3ZCu4G&8xPzzkbC4Xva1Izls&7^U?2#Pi?iBfDH)oHhB&<{QfK_q*s)Jkf^CR>?Z3$#fIrO-35CiPOoq{CrSJcAoqCvyxrZ!L9<Z!&w~WgDJTimdm(fdOk76=>g?%g^J@l=KUYQMApdv6(3g-`)nmCv7mp=#S|d+n&xE`;C^g0~0gMcXKvp}gl6s3pyu_a&S8I9*>*O5@lEz6!m7{dZvLU(?nx?cV19E$?G-|u?5TaHqWENc7PRuokqH(6_KApsQ`pQ90%FQ&ahJH5WZ<U@wQ>z8-<*iH#<+BGtzqM}xH$^<lO)<2aaHZ?HP3X@c2>0ow-9v&X%w<o<h^~zuT(&`D7GIe0m{7@pZFsx+wt(Fc-_CO_i-YoTc~HGBneZf~RyaIJ(<>aN4x`HdFpgiqNI-QOCHUm<S=IH>^hJmubb7lW-`j0hgo*{zV-oLbP{RTG`2u9X+3%9O9-XW`8vh0@)Ph>dq#m+5`FHeSCJ3T}3}HBozEac)niF6SDF5m@oVNx+=7W5fS-HBRn<I%B$HWc5mUd*Q?ko<(if^ZaB{fxM9fIO?Pl=NV_H!rhcL7G)@=csM?V)=<cTBMFbZpN#71iW6&w!h*>EVwOT6qL!B&<V3Dm@KO?t_%WPq*hB@J?KhzHz=zNcf3h;adUHw_IAfe|lH=F9qP>LG@k>r^r0G84YMCkeQ7$+Za*sKrPml9D!CTM@0YT<pgEtQ(^kX55r>@7N>S;0y8|+wy)udz&tdGT%+MgsmQ>AI+T5DkR12Tkx!Q*I*x~ay&X{#!-<%Z&&pr2X*zr}EZVP`q#VqyrOEi6IYvPJpkb16DMxyv2chQ@6fUPWoj(==mI)%{?fTM*V~dXw97OST!nT&1ayK7$D}7Q!xe#7y%L^Kf3D$<5g~$=aaKi4Hyi-*l^2gtfT$u&KU$4I&(?W^igGvk~X4G|7$|xR<5+VrhRBe)gjuYWSjV%as$q<T04busR%9UOy^wSs=|2T50HwDo6i<i@VK<%8Q#NU}H5U}7*3*!~5<@AaC3-+w3I&lFx(Bt@l4_yf9HDXg?jt~zsN3Gq__CS9-{ATmd2EsarlcQoTbcIP}D<0KrCHHrJZl0J{o5Q?dqV@>r;(sxrd({P4aU0Ehv8L-tu#2nyx)A*qbqWe(UW<3CajHVeWTxe+#`#ru!d<00resl6%-nWfW9f;o9?WA+lBz}josoIujl1_8&*PChp@{be4}A;z77m_X5g;{lgkKvXfH)hq-85-d_PELx1Z&KfklM4O&$z1alU=g{9Lz9v-BQvGEhCb@0weMdxw@%J97Bnr;O=DB+7!cv@7Rgr9aXqyT)O8-=oZfvluE9DrzaXFmNd$F3fH}&>i~j3;?AMqPX}d5ms*9v79yt84S$I|d7GJ=)-;j<h^f>A2R{~}+}dgRe$*+ZOlpdF@kVKVt;^)HTMQxfCKgU5p>Cb=C=(b|LDo!j@#FH;p%QgB^O+)m3H$=70SZb?fm9kz9~TmI@fom@9T^Oyh2HUVis@wW-nc6>j^Cv2;$(tDTgso9KO|=gAD8Lc`$QiyFe^#e*x;E{gH|Pv5@gN$OZ1pyOUH9NPL(N&uVgOT+#A=n87d4m5PV8MPI?Z;kN!WWD7Hp03V)P7#G+c~c%fRdTx%zwNRiKRd>d&Pd-UNYHO_YJ8sIUt{0>V=@G_3x5%JV_1urTDPO_~KoDz5OoX466*Xl{KUKqjH*s*yH@tDPSN6Bg{ou?IaANVQu9r{;@<YC&WWXVaCj8P|oiP-1VTWS*&7mXlQmfXf?qb3)%u3w{c_r+U{VxH-LW5TrtyGN+IFD-1Y6NRHP{4j{7n5BC1&RSCPBQpPOk%qsHe=_>Md9mZ(Y4NeA6+X|ubkpi?0C2GFfM%pDx_KKpjzXe@)U)w|UGirUN%<1lH_)K~;!;MRf?>k(L04jt5HMRl-rI!!uf01TuHuEZlo9y}E&6OFz?`o_UxUbUP92$q30BXP?ol1s+GN32weoS*%qTgqhVsx&Th1a%e&BQkA<M9{9J1q5ddl@+^>%9h(d<J15{^Pz?dVM%WdMe0{u|ouY^g{^O7;X}W(b0WWSdFfVaoE~(SyGI27p)EwrIXFVbDQP@6X@N!aa20Qr+F?iT0J+{vP9$J=`$RR+pXi#~o;73al*$i;0p4)w;lKRvk=Vos7aR`)112W;|fgTPr7J<hau_EYVdX<;V6KU4)Kwk1P{K*eaIdKhultSd#`+ux14=KH@SlyWTuXw!m9o*#0N^Y!FbGVn`EhtR;A7y|5sWjX+9~GK;fmnpZBg-eRqUkk*U{J$rrrpN?^qB0X_=ne=qP6Zl#Oe7BCE%_YduJ&odSV2w{L&IVj=L0_T^A#&+Q1^~l2VTE{LT1bA6jcOYbL)h8^>u2bisY|F!5|uDNtRz)xVB?|#5lvQBUXV00=TTGCu)z?T40u{Mtbo9$TX`VvHD(x+_GIo!rLCw4h(uvGw^3b$5_EXolkE*wqdrdhIVG#}Vaho=Cb?U?(3M0tc*Q<9fdZEicg*AU&lc)hXc2<l!v2Z88&<j_pTd8%vpy?cHJu<gdU>=WFGN7(^tDi~VM$niLlBW?IXHBpbQ)qSEPO9JOmF?lq{>LyqIAEe-zI2uH7~%KiFaqMopi>K?nXVR1JwQomc>ZO-g?~`v1%g1uSqB<d7oXUPv08@-MQFCHt^bE*iKx`^>b}ZSI@jgK*;;5d??UC*aai5!8%OXN^)t(sO+;v(y?|7POH0xSZ`zAkKb#K<R`89FQ9<|zF9z>EG@y7CmhdW0ix!Fa-sa6MK<xRdNsh+=2R_Q=9h)5`s)4gb^b@cR#ch~d8l5^9kI<herF~POHcF6^rK9%LppD=RUWt_5I>=p&ZVq|s$4?jM*O7$$}BkhaLka?_FAQt%S$Y0^VX(-Q;?-h=26R+$(}|;{2K9d?MiiwKPqLH2(~S#g*T!d)B-+rI~+hkfqLicn7hqU`%sV^I=9>)SAZxl^Wt!3zi2H<qQfL!b4E&;^zo=Pl~@5uO^y`_zMSfmsX+00sKL8ukb|T{MyR!mB*)HXoNc6D<_V!go45u;qlYN7{A>I>a@MM2NU~3n!fKJX+R7solVY_!C~F^M<b_<amUwXZ#6mAfriOu?#?gJ28gj5#D8`3Sg#Z+2co6{s(vP710B#O(`@PQvQc-9a_^NTdKHS1Sa2PUL=FH_Fjz(T^szJ}*6hGj$-n^>XZy6kY@BdB3)`+4XLJwgwAc-{ur|({+@6kEZ@hQfZZow?@1Io9Fx@wB{4t0d+k0<ba<JtL)UEy0MkYCx6a4z%-c&AT*M5y-BH2(Q0B!NIJ<O(~oYPMlk#<BU9Mg`wt@Uj;U(TY7AQR47TB6Zfgzebdn))Y8_XP@R{WY-IS3G24{t`Mw<4FR4|m6X$&m%{vh7(irWTywnhD+;DZa$KXMdH~pI?PD#9lQ*g%0N_)S$Y(>7wd)3Uyrfc6Smv`5C=(8lN%b}qh7VbM@A^z))J8b;T7A-nkK;?V-x|hbPX`s*!edg}&5kJw%b|KI5Lz4IqFQk&+Dy$uyl<(7Go6iqf13Oa3vBlqc^F`_jlpRz#l`?E2^}6c$n>KX3R#R9^JmG_M7=af%lLi4i}W9Y#r0C@aW5e02W_DY5eC6VOup>u!DKgYUc1n@=r#?bO|bYyd&ss6q&w`3m)j^mwbdQi%}HV*<-hkgk*XvwuMB&gV^9IB;-We#ED!*=z@M+St9&wmdkvKH&}Lvm;m9uutpc6qKqBP#w|OB>(%JIMHtjpnG3^R<hSK&kOx6PPC+?+v<LkGdKun%66&G(B*kTKw&AGr+k@grONZ1_tH|uz;XxA+ov4)y2r$<{|?J*uA6Ax1}oNfY)=^zj*V+umd^?tylB46?~0LwbZrh6{b*~;yF7SL#heRZ0`VPHnNF)T7lw`g{Nw#r|;a~>^F$R02)eXDtYNv0tiG`&{j3$%bZ`9JW}A`)l$(<jSK+R+f_li+NckCTrP)$1z6Tmht5Qs%xqLA1n>LfRByfr#fr+~(|=zICxp=V`8inVW@=L~%2y*kpBmkEFO*1*kXXN$i@fAqFR4|Ic}?B!IP8wRPO;1MJW)JPesq$k=&j*%&8yRE;L}Y|vx>N=A|4^f;dJm`lZ(rqYIIzsbk3kbIs#FyZ=JAVO>*pzdc1l)R&|7j5#INX50u^Rd`5XVe`l1uiq-Ip&txgB18Q=aJ(j9*GGbG1nk!+kictvEPW7RzFW4HU4nAWKFncEn@-nn{$4}2|CkXCB>d{H_>pyK4CpVjS9`U>cMWw88SvQwjw*hEtNo?DO16N8aioA$pZoC*Ky>)hHD4OnSK<9PC(m-J>1}DgtuSN(HXovwtz*wg6VG;lpe1#6zxh%hpdtNsGbaYuEvnF7|eef#C+5as_21J!Y4Q=Q=(3jtIJs>SA{6AnXUb8hc-gP_3vU|kO^m5*ZSdj)lAxDE>b6d|LUs=B}BI!0T`>a|I1K`@B~D<VVZ>M<da_UMf!}vnn`Jk$HbxdoO>7sR=_mHg<BJ-2Fe7qGXgrmC?Po@Ye*dc3=j|uK!EK}sewB5PY)uDIK!e>e%255eQ!WbOKawqUzJj(lv0ZPa;LrhS&<q5s4Fl55CRDT;sLSZQ01~jOqBy#AU@B60|f>M8Y957GGbf+HCI-5gGB;DTFb)1!lJ6EDxlP8RAPdnL<KRd4g|4PB^jcP9z1{`F4rWxH7$w;MMB-kLv*dMP&llrRN`u#73hNFc*xb-gF=#&@p&H4!@(P)<59slUN6(*`|fVtv(WHN@c;+WYEK<8J|abX{Ru4S5kgCRBWHpZgp=(Egg0g+Rvk=&V1vK<h>wM*V~KHdRaLIW$`v0dM#=H?u^w!s1xbL6E1#?~a-kuvtQt}CWNPxXSi)c&lBHvrAW0o)tp!CQR8>P`p&`;(9*&Ma91U#_S_6rZ3RSU_i=mSbMpIoL-ZxH&6BtLLf)dy$fB<JT^lj_Q+g2f;!uBAL{nhu+CHw5l9pTqb*GHM<U9h#cO-c0mvv2AP;j*(+=MmI$H}~t5n?H8FtTC)gQJAB}d+xWEGR>2dxP1$oF6b!lO^X77JbjSeujBV`HM5PhS;wGC-XOx*efX?>D|5Q~G+P{z8{zg0nWlA+e@SYv-g7m~H?4fhZ7pXF>IgFcMg9%8LB<OM86Ow_s26$t6y=m;wVR^+wL{iF`+lj@<c~W-dJ&RelqJW{tj-?}c<$R}HKTBI@pX6K!F;Qq>M~OZ#6=W3vt?M2?xg#8?zx{X6NKY|ctCu!>A^@5pa>Ozl+$OZF5>vH>%XeatL<{1`SJAF-+Slf&!s!|)gBq>t7&_WGOWN>B2wb`UETLXf0dm6rn%{HmP|#oi-DO~tJyqdvUf^M^bC=ZfV`~TatEFLH&<p--rf9&VuGy6iIkI*5c(;F&8iF6k0~SLC8mV)Kw=|@W3gy($eibKzTP5`0vG;+%?}f-wVWJmF9)Cn*79dl`$@8}=wH8q9GJ~RVw?C#x1wDL&w7^UUVG2!%Epv^mU<%``c^4AK&-W0=GxR<5|n85Lklt&Y4j)gNyunP{V)mQNg2B4BdKX5y)1ih^brv`W%1Wzg%`hEE)vdi+~<CCc0LY=qX5xf2qA7K>ROEK+x2zS^5$Fok(D^p$zPHY7f3224Nz7@L<IEMDU-oO2@Y{p(^c2|<~y`1^{G%e==0dJ5~1PT)Jl8Iut>1v_j=owQS~MLgB?#_eG?<Ipg577g;Yo~SPXO-OerPgi5#$sXc@X-urNqSv_y4fRa<R#jkU5=z5${(mI&)F{=o-H7y2S?Ek<}i(^A6e(a728=s1Ph?@10Hx_g=<-FFXSsN&;YcnXpcWrgroG;_IaM-(I`3K)odo@YT-#rrrwknwO?84yUw2tj;J*TlpW5osW4^H>^c(&Ph?sF;wXE(zfVGr&rSStM^_DivOf=b?zLQA}$yQRHSx(vlJ~A|nO+s_?mA$p4xuL<SNStJEVrf7^2Y+jM=+tht>Eb>fHlal_x-wLw6e^xL;B7+@l4G%z4C0aSLc>fpNP4StXJ=}+Dcows^q0%^|6^jWrBha%ng-m#_5UXxJzX;10x{>&f=I&^C-n8}slpeNOob31>zGTZEpHFLG+-s=uLO;SZggD}5hHEw0##JCi2_JsQjdcy3N%TDR${Qd9pdasnvoB2bZs6wNHMs~iWfTZQHvBxLecTj{Pp)<Br&#6^KPA1DS1StB(z|FwWQS{qFNyJ4W`^L<_It6*zFG>5WF>8c$GwlY7E~K|C?%Iu{o5~V*le%fD>*#K*%~n;q_rI{Yb#mT;%>Cm%l^QZn(EYS{IS4ghJ+eHU-YF=eZRzzsr|GIap+Ly(%RAw3PO+R}cA`v1YJLz%p=iQ|p78P1Q29j>5I;*Ns>%|*wqR4(xTV#*$uFr}{|h?AL1xC8*5>pf<-LZ{dZkQz9bvYqGKHG03bD+PfjCO}>AJ2AY9Wj`2t$-wuSt<KL9~0^?#tcl9w)oDtj!!`(l;wb2cQyf#)G``?g?zzFGC_xit|4R)h1MA@|?qW?S1&{u3f+8G89%7P%r@Et)c$f!&dfO=q?|00gbg>``&%vK+WgCAVEGbCJ7=32^yWn5z|Ohm7y&c8e+6OJWQ|_V_c|kCo*|mYD!3MsI(epgQF1RLIY+gJh(7CFq_<DBp=LX%C#)jsw|MSDph(D1LJY`B>s%vDc5?i9K0ZAx_KHF;)LAfW03=b9_m<Ai&CRG1cuh58RUSC)eB3f^BRj#X_PdZr(vuIYTFW~!m@!d2V@0JNKjRkGYZy&!FV#`b{y;~MvSr3>7+6&Mk)qoHGMQkoX~j>`oKWyU{f1t5kmlj_8Q3pAQcm>Jr68GUACYYRJr8XT4E<ZMt8_DEi|NN0l*aq77Y(5BorGongua(Ne#t$$aDd`N6{1%n~i1jAXityf32H0x!*B$shLo9wbbC1X!lcXOG#QO-40V}xqYb#ud}yvFp3>cQmacrRp(AAyA0dH?A<KyW(=J^6cH<%B<S-^J>@#{e}4GbDumrOs?VxZqrzL+rL4>*O9WIVefP6(%exAvoFuGP=52r7?Gfx-34x#AnRAUji;BNs+5inat5FkHn88r>9W@NW7bnEHz=22s6y@3WGhI-C0Z$?!u2a^h&Yk($>%fEaE`09c)BY;n3yx}of<mmchRLKMN@2>vh@<%1ad$-Gk_pw;8TM1ht^Kuc`sf96sIo*jm}=Q}KYiF3LvFtBF@1N9L111lPz8xXn8T=qml?*}fF83z03aR|%H+{-FcygtQQLi_0g2Shkj2ADB_vK^5ri2C5GX)0AOHgd0RRBHYBqpPb~&=iv7cWqI|Uu&6750(%(A}O;yxD~99W6r02Ky-Ny#lTZsZeK@boq-zM^H`an&D*mqrtC|88nS>WTlEbgK}Olb-hThQdc6x%pu0B3sSUAFBLhQ&DHkki^*NH|=zV&6gjE$BZ1F06?lo@H5_0V$S>AAgM|~CY5k{1HN~Xo164KUb82~^(R_tQ7%|>-l7H_5_MZadCF=m{r`9PjaAqBC?tcWvaR)Sn2>qL$MAQx>6_AVX}m_;e`C{OxQB~e;LWe;#*ShXU;$o3h4{U|Na-<kaO}(S9MGeIiE<#*CZe``<>#rJK0UL35zft}BSG49x_q;{T^YTVBl|fv>J2eW2aq(_(h|P{%71u*^SYK!gb3gI5oP?NX}IkCQR>$4bLS-Jc;Hn9+W?jGV5Io>au5#I*@+&gw(VX9|4b!6S0No}eYDZBXPiSD$tTfJy{A12Wz~<YwQ!Eqsna*Ev1lmC!1n2*(nqrC1&h%Z)ZQaZt%_W>1^$cDA{3m2R=w24O<?9zlaTs!fZB9BIv9sNriy?n_j#b{PowQLawLi~%Q6)xM5vH}>{DZ6i-izZ_mokuqvBl`RWRu}n1mI=_W}{M<5%sbIc<{EF<>Ieag8&R9|hCv-R5GY<N?i=0iU*8sBflh?aL$#R|WLE^ZjZC%y7HtMdKJsDZPF&EMv+*9~2N}N8uP=BQXKz+)H#3sL0a<_$MP){;YoSj8Hr9+Lde`vRiIE4)_y#@UMFP8c7ep@&bXY>~n*K-s?}QGe4xHe4p3YQ2dH}8xFOBk=DAnQ-TMd#DhqYN7P@LpdDO4sg7TL`3Qz&H0-}<e3B_GZND}*qlOp_P=r73eI#}aiXk=4IUom=5rp$Px56dZ?u9;iyP+rj-VNUnqmGcgn5%#<kZ~7S;fXAl<&IML#KBi)TN>83dnPSs-G<wEHjp*CgRp7OboWfiZTmghev6hZ#E#?k^u4@_h&UX}@=Ew7R%6!Q6)~P(waD2ayY93eOAMv!LUg*He1N-f=}@j%1S(jQ*KVq)Rt|gCDXBQ;e`hKWp)?o@!r7_v1{0S(NiS`wf`HH@g?p}Vp0XeBF`wS9FE;4H!yc0>_dg+zpWN;_%9EAZ<1Fedb#i251|toif|FiQPcn_4rj?f|5cLXnb*Gmu{uXO%yDi)CtaV7+qX0m-Z&2Rm(&@h6qN(_+JW8&c6t?Xmisw6M4drHm?mkGkt4H5aSi{5>=DpB+ov{vnN-TGA8slg;b23<X7lJzR0Dp)ltk<(dkh#QasVQAuKdRZa>a)_I^7+0`(F0L_&LZGVtX!4Ok-Z2p!1g~`vZ_g~7D<>dUOIG0M8asR)&61-w&ibig&20kXIzE%MMxsqDkka9=(hdIqbR5Y*$}9JqCxzV=(ye<(ADs(0#h4^3CB>Tq8KQ=44Yw%UMWS*@9!xulC|(*NsTj8U0XTJ`Rt4v6VJ{8=>{aIr@G5=o9UUNw8Nh-mO7~UP-J}HIg}3r!HagJtBZ+qgg@K?C)om~NV5>5mj(<_WZgk~lk4NZF6@EJ&YCB&mjT#sBW>G3%9;}Wf50@xm$+sn47@7*+Dm(EB<f3(Dr8}{OL@945Mkena8@2WInx*gB~!cM-mov`SQpskZ>@LS_{*(DRNt4poMGhofWBLPR_kFG|4Bfa&U>ySk7cp$eRyAZX8ci<xdPyOVJ<785Iq`Vr5(c|vSF@_UAYr~eO*b#!6CGa)Vtd-CpP8`;7f!E_)0j~KQiVQ@2;op>uEtKVR&YuMw%lv`??*tSpmXcF+A6rklJt(=>Uz(#!cL<d{6!#hZ*efY)*S3uvgfzhf-o6@xC)TfK21}{E-JfF6wB8b?c<zQ>62=n<t~n<fbs5)N~xcTV*39IdRk52u)aGa{|<LfvWq9bsnm+K$UW%oxt<RJ2Ur4HIT>eWzeOXK!HXRN`afW<s^GP0fL9y=|O+B|LFe!Pdjm(S4$@7sL5?aTc0%oSid^~huPWBivCY7L)a5|?K}R*rEFIPb*4G4tVM@saH+saGsRKMd!MpdshMb7zb}?!wtT*+FczkXelIP%oS>AOhYe(e@qjqo>&sQU_k(XwAy)UX{ZDBjA<;aLA@Qe2NO9#c-v}(*Y5HnP;6325^&;&Y@_&oL&~j#XC4G$U4T7QG-wC>tN|H6QTRwRA6^TlerOG+CI@k@e^^+TIjbC2h$V|>vU*7mUKwy-g$%t0d=(Y!LF3|sM@oq$>#X5-!k`plp|0n{yQ4$d)`A5M~%x9Mj6Nc3Z${>|KfB{ZnOaE+YgsP@ZiYUN+>*EL(;;aeJToa}FX$q7(-y_koKu}IYFO-2uP1sjrxD}i|?MMR9?6V>M{gvA$HLhGOJP~U&7w93-9DEnZT8I1p3+=d^BB1Hg)?{D-D<1J--qr0Cqp$Rm3m(K!#-8`SAs#4J8?(`3SQZg!r>2V$DARdm-1*Qkk&YsLUX9Ahx&8v%mnLt7<Z?cH%MS^N+&mD<QSd1SP{D%6K||D>i5&RP%uw*2TY=v1xmSGem@wejp3x=^wQ4^tnk9(ZpGh`mm_ehbTBF=e^cm*gPu=<pb9|X270e{IGFqnD`iEI<#7CJp%Gr!*IHOJZ)z^3vv<C==M2wzCdO1i^nVc9^b{CMq5Q*tz6bNzgiE&=B`09Y#VXudxx7lFyKBPYD4RflhT0dl=E*zn8kBnm)IfnTm{cIt>XZg~}8ILZ={uA7iQ~~j;r8B8eA>tXQHIoY->cRZmZY9u*;u3BtsQ2e}Bty%T6bV}^s4#(?dmR#x9DsxUHUMd#h9mRW<e&5EtM+d|-hFgtiKe<eDy7mH$l}YLlKBR>Q>mzSPO=2*P}-Om7Dc%lMJ`A6LzByf@hhQ6F+nW+Kp4hLp~uge6|t3?M7^SeU@2pv3zd|~t=M*mvaz49eN%vXXdc;<Co}kr^x7Jytf3@WXPTjjwUFuxL-PUvuoc0`LiVr!{sH!4;)7A#fFIzG>z#WY?qQKGmnIdx*hMDez3V3V9i&sqsq<k(%x?C=8qw2SKw_e`tf6kDR@8jV;acM&HHV|GdBPAP!9Ou?aFH9zgs27mdn+2>m21M)Rk}knH+N6g8i3h8V;uT7kxgYI4g~xRuCNPns3D6`X{r8+pxiFH_%PWkW;Jp5Au(a=dfnc(rD6EMaFzg_S@6xb7%f9;bnPsWq-|I|wmx9q$|8@NEUoX8U?c4MF+}xfqyfgpLBFcqX)xr3bbE7_SHsV@-(3oFK17R&WU6%zh&V1_>E*-edMn&Zmrh-$BLAVAxkQrUDO8zP)vA|fo+Uh4E?cDKXo6j_q*BWub>)(RB2=mv0L`*dO=0wXZc?F=P!+}<4x8N^uzU;s>7b6t6UL9i^e+)$<#eT7l++hmcPs%O5GvWNnTvxVl{*IChY^(MY;*+%@s|?<n7A({Zd^3DAf}x~PYo5sMx+I?!=Jy?e5i`a)UJ}w8tlx0)|EQvXG{ea7wsEX&hj!p^F%5cq8cAozlp3EwL^U<WINMT^)_dngsh6TYG#veu55R+EiEJ`x%<(!o`##bxSl5riG(MoZuq0<o;3TlwHHr)A7aoe0_}bMfte)OFeOZ>Z2gUh6D^pYBuX)y^VkcCO0eg2Dfo$BQ8$*lucb{Yl&>e6BhuQjv3Iho@Qg_adKM)>riR<eWQrTy=%U#;*y2+@E_03~D5;77LL9iC`mAP7bBh_Pgv7*x*vPINn76fTS!y8oagIZAD~(0iMaY5}&~^lYYIZcd(R$=aiojZd$U%AYb}OKk#t;Ta8=;$S*-`{r9M+wYAGh79j}`a@J{?4j{z<r>|5f~anh(U6nP0$mh;5KP@Pbc6mC=Xq9jL2O!Xl{zxgn9j(on^JP@DZnCS-)R#?}ftNYY3|)OIkAc885dPFiI{hpXZ_Xw)2{IC+eY7<*xMS(9MGYp+qf+G(-YIOg`OyUf4R5>sh8sY)uhM1E0F0$;=QpB7MMwojTz{$H}6zYs%9Pg?^l!Zv9zXSNeHyr?Q1ir084CxO5}l&Vtxs8c^|-~v2oi(gkZgfJ-nNG4?|7kTV+-K=Er41f{g@?i-@sAc8(jQ~mbr|36E@Jn7{Y#qH}`kw&eeXSLKLLoj6fc|)-m2?lAEj{=`Vgw&H>Jc`-&?>C{LI-guE5x)jjp7hoPl^iWwG<u`TLB5P{_oiWR0%%`N|dd$FB&X~Gg;cRq8-xW^-M)`$j(_y5|B0VDnm%U%B<^Ylr_iD=LqYH09;Q9ZKa(@Aya0!Pj`6yU3Pr&ls;3~%Q!5Z(()rx)#J>Vk6KboAjXQNuw!ZyI@HPl{X%4-$BXG@#Q;0VMnQn?&D7+~qK^y~rlWKmO=tS|OQpsFtX=Z8stqBni-MQ__G!@bXb$s6nYcm{Bd)=X#K32*I3Sk#)X>fodLwkY+H?VKykgtn20LTd^kGPO%Ky!^%!douY?%p60=8h6>K#wJ-xK+L8JKAG*n#$ygUxFxr`>6#s^9CeIr>cYr{Z%TKJZp)unUQEn@lW)BCHZ+ZR#NaYx`5MN**n6mS~0c4~LpRW!8=E8ch}Hn&(S`l=q;!B1`{HQVOd3aQZ7ajTRygkhB1|$6rBET3P~W+p%X1@<=P9Ce3kC03t`h&-0-zNeX|H1i{~to&_<;cwafcKoR)~C6nXIx;`eR(clfVG|HLTa}5(lV`~DX<~Yp?sg13->%M@j(we2$X-n@U<FmNV-_hBUHv95aFgeENBF4><NWqlVy>ht;cN31DgmnmG`v|5v{**o<qf<C&!3JmdD(z1}W3E4mG1<BM?=hI@aDd531{Qu_6;bd_8yJzuavpR!B*Um7??*i598{Y&m}pHKhFe5dd%Uq?borQAw0i(f<^J*?XuDG5Lsx?I&4sW$R${%kujH0W&5hKB4hb~oIvTe!Kj+QLVr@S`ofsTdg{!E9t98vbvyJIJWP5m)q}N2TK8?B$K;cd_p&cbF)D{w_B4<CChaP$$j+47k-cZ;brLxlG?pd62<#t$5Q_u@Q(h#zVe(@LOmGzZT$8Kr?Ob-z)`HAk=Suu-jflzYKLn<@PgZ}Q-U0{>TD1>eoDTS1#ic=_W!zhRi2_#Oa&G@ti4%4m_q1743RMB3s*W=7)G&|eRzB=FVA%Mm~&niaFR*-=wlM!5y{dZA@7MO~NPRoW`*QtH%H#=qCH0-v`-X72Pooo7RG>hL6AsX4@0qA1O=7GTbI;Q+>xY9e;4sufv!<Ebpl?B13A@##y{Q9u@A#?A{1Ia2M1X?RNny^!g_dv-!>(vg=qWA?m@q$J?w2fl%LxrTAZ$K+xB&s=}k-88L?$9#P$5mI4^5ji%IX~K!((vjcNcCi$#`QuJ2qxL*AyAZw16Lv}S9cy%4tLTDE?pQTm=)iY9FlNU&lQ-Sq>0KQfny~&1d1?p3E(CT(febfs&~WWYGMovv|5owrPxpwPhef8Lse&M-A-@AU4Ox9V*@T;hI%rLf_o%sR!ODP7}mFq&LPz_stMK<IYymM|Jcw<1}&N+TmHYPHH3e}tjGLA@)aW11!9zmHi})TxVt(H%aUd?T1NnJa8O3Ziuds{WE=MQKzraO$+9kt@)Ldsg`!m9lg{u+gC8tuLa<z=5>eU{$W&jKBxW$xPIMv-gZd~=bifOaU5OFBEdwEdJkd3-j<^A33R0}Vw4}>UE{&GE^pE@%Y@9Z(c~DAEz`&@SF`8xI2^x&_up&WBTCWFIoGU7M`#EtI(Ak#UI!&CKZ|0?R9_|kDB-_|Ujs8C=@|0$)Gdch)m<Aa}Xbn2g1JK5_2@4Z3Zxo4R;Z_a22rzTz`}_wOKI0CM*GpuR!9`oA<b>#r6V4#zEzTi&I|$u}0}NdWd9xJ#kRbV(<nY0k$%u)yDQf$lbD!(I8!?q?-Pc4l_;H#pXcX14ORb!iyBpYPb?{-sgpbzW)r){KAyeU@6G{S030Q;3j7dbfBqK_>TS}O$NINh57+EL?&+;nV5MZq!IGkW#<uw$Xxpo4etzKHtWg^*e(n^BCxT7Pe*ukIv--Z3BQk}X+7jT26SnH@ukU`HfSryP!)0WS3A%L<~&9FS-?B}fE(uam)QT#TI4?p5ShQ@1AcVUGTNVUBzsi+U`j?(v4HLUGDXF+J^P??ZurMJF$d~)xpo2Vuet$S<>Ko1~KNktvdE07=QQF6Yd31C*x{p>-FtbdY2#Z@fNH@4t^aCwr>>KoK$`!58b@`04n4`RcY#`gBl)IJE9J@#fye(U^8*rMvQ6czeI5Yto7`n}ffamy5<&+xb+llEGbHZtFz!*&zYv2u2Uv5XyZX%)a3b$89?yEV8PBxGQtf=E7#(0Qy<FHb_F;}IMxTt$eR0=S6pCr56O_P#JGX=u=vhC7p{9arkuxj`3+@Xnx?Xl8d2+4!_<RO;6BlV;ny0pp86UN;e>RqT|SbN`_5yX7QF&Z$y8u??J4l_4;Ga}WsXR+ak*Pl!+=0`;IP<ND;Yuq<^i<5-^|+`vVpmUK^D$J;r<7IF)cC-5)d-y{%RUcu-Lc~Q-ew%XE~Dc%;6V>qC(1H$GcQH(64iQ^5-6BZSiEBYTt2TD#h_&&1|4f^YGTPfKh(SJQWY!a+?!!o4!7=?buR3+$C*$}L;xTsvUs1s=h2nzy!!R1}8D(g;c%;UR?|3M1$)u2(dERTX0DCIT=cHGm9enazdn*!k|?rQ-d@M$HTW+}Lr32X@}5;>e))`YyGqDPof`BvX&6b(v7JVye7l-|g4uMyBVuf0t6P;l@>8W9>64M&;4uFcI>W~*xJ$yvM+<j=X;EaVyD=~$4eEl1Xl*AU^-)Gl4%4Bv3Gx{0->vWmpRfP<~nb~ORSMTe&It+zq}uTd5{M9*-mvQ(ufFpAPb7xv<czMErn=<37ym5q@YwK93*Awm1EOwOi&8tO%5%SSUE?YgiUSA4_k3R|9zrRaPrkUU94MFvB*{}|N-#<+%EGz;%fWz-E1U@O+=B+De`H*e`K-0Ag<csWsy=_P|UH5cy|6uW%UZJfcX#vb~Nu;zcU)q<FB#*P2w9@Ha6<g^0f>+g$HT4a3?O~r|B{du#z-*k}`ZJ<2exhF-?(ORCZdFhB3n~}u?@KGBN+-aS5j;Y4eS@=B`MRK;mx5^>2N4+bR`e8upOe_dtL<cb(DVdtspb{wGf4+qjQYbHNp64Mv3{;3~_UO{jD6N2lBx9P}Z~%3`4P+c082lvQpovvN|I7IOztfYURrnRWl~5#l-ipVhgE=gxJ}g4PE(&!5Y`yr9PPZGwTJ#%-{yjN{d4$D^n_0+p$e5)WU3W<!4TH@hm++VlhnO?E8K4VZ?v$W_arSmYcsb`ELMOrTd0H9X4P^a6*iRWyA17O^lgt16M%~KT**^sAWK!p0XB9S`L5i4;d^>HzH+YbIV&#EpwH}pF>C0Lb)hbiW!8I7Su0?6Hw;5C#0rVBp;i@=g4d*4OrLhuzT_tRB_2$YQ3CQ0Ee%M+;1!o^bID0pR;}-qT2Cg5O_l$!o_Y=DyY0oXL2VJa3B6o|oHU<5Rg$gM{(U+umA9eC<JhHM29Df0XA>~2SR)Rc@&eeF<+jD{)$!uRW8|71zadj9u(_v9RJSHsc$6|q8C4i#3vDa-ulg{1MCs?Z&k1$TFNO_ppFJ0{tHc<PZ%^Qb?ETQ1EA1&Y{(37z6fVyJgg0vaOZcjkMMGB2uWNraSE|BHlnrjgBOJay(6*!`a58Sw>L+<08Q^&^a$l#X2ry5{eumm!~azJWK0Q$*tCyXzjrp}Ncu2!*}Jk@Q=TJ*6ep7#Xk=EhY}a2xf1AW^~ef0DNVdGc@~VdVi<6Kns3y730HW}v_RPfvL)nQhX`ebt@^F|=z#H2+__%SS6Y5eDiyoDy`cOehd0aK5_{XsHrZ5ZQ%<Ww~!dq-rsQCcD8_LMPH6arHzeroG=mg2#UnT>9n_U~61{rwu(vph+Tmx>PO->@jlpLKM$0(P)K<3XL(Qh<@9`5GDJ@`4xlw;n)<cm9`?%3HEkyB&r}TzF~d^-uT^Twe0Y)yej2SFdQKHsSQTPu_!92mkr*&Zx@vKhL5#D&-X=A%b8xv$N4gsUmLW+Yb*jb1^txu@<TpDt4pdS+}1`zitF)ZY?jMcT=H8^q_X!!f!cK3d9l+2Q9=A&zXtN|1dD;A5wu3PorJ(GBmRz4t|{`FeTQ#g>FCc$7t&332;9<=g>2LYM1}sQB`i9b5d^7EDP}u;=t6^0f$^Y>*}=!V@ua)vFW~hlO;s)XS)Vy489TLxeQHeZHZwy5%lFZf+BNcX%sL&)T%%XAlZk6AD{-DLKMVe7Fti&z{hEL)OX5nL)`@{qCl#CRC{^mC{+*jtUeJ8JG;IBy5x1cD;O{G29p-;1M1!Dm@sIP*RN>a$BOE~d>;GNV&&wqZyZkz1k#AbTk7aen=s6hc((}xeUxScKs$^2AwQ|!|x{}tZYK(0}LzKi?U7J+LhdM)LHJO>Gp-+#W(s3zrf}PsCrJ~|9N2?O2kISsJe9G3%X3b_9x(3(f2ouu?$IK57o*vy4q^-Rc7-D`-%sdL~tMP>AZd+TcH$1df#z3%MCT4|)YU#3zlq=><=eCGNi*!IIHQ({|$E$`$tq0$i&78qLix&r!7nG>vFFfy;cqc4XXUuKVfaCU@F9;QC!&l~BZCDO{=(~)h{dn2m0KJ}m0-rXl$ZAIKM&5|Ip3~oZ%&LdjF~AEwRtEb3ScXye-h&~?Zjf_DFe`}UW40*_dx$(YmT1Z`qRzgIfrpW9(X;IT@g)zqqO^vaV$#QqOk^SJ2<|KR*`UVDjJqV(Ho!!(_>6sHc~BMnO;Q@(B7mWKL#>YaynV_WZ&0}_aH^~8w~})Xkx^~YIca9p6=HlefPeaFJO1g*d3Kv_Iw%5uVYUG`ct$PFEYOX^=`U(TyQW8YT5%uA-txT2M<|sf%FV;*8#3bo%wz1V(C%)On%RT)H*2;jy=k%iFve@Ap0mOHT3g)@MZA#qO`j&C%1I<gF%`~qw<A4)kTY___5`0ODA&=xp=EW7nIK|ck9V7!xYx|F?X(wo1Sw5;{z>-lbr9<7{NG=dZnq~`l0Gm~`h;XQB>w#%e8WrzWcwUo9Fl^9S|laJ+q`MB@lIER=Jy9w5B{Ln6Xv5v&=jnc1=zhPm`U<9CWc5mbWYov`|hY^{P?~M<C_G`(E>`*t5XTP@sP_J+8N*4ZJRdyQI{<<{49cu4b(me?!bH+834=#uw>*sj=RH`U<u-a_EGZP7xcNh{;hlV7slQ{En8tsfE!+Jtwj=iFBb&F3%Hq8PW#$xu}&TpoRYQ+0a*vmmA~dq+qG=@(b9-HX~@!gWoA{Lb>7&kVJ&-Qm#?3FN`pD}=OBcA1daGP1Dueoye{c>-H(Mea4zzQ>~Cbj5LFH{;<~v_oYozkabZ${jS#oh5(rj?KbX<j3+!8~DEtaUoWuW~fSTLeI8vUMUd;Vpd2Xdm1;7N`Gwv=$pgkUyQXOh-AHY)3vCumUK|O?1TRffj>Z6`Ym8nQ!%=Jd8=U+5uT(bNGeDqrY=gD`0sa<%+R;<b>XKx`Fgox%hW`ppL_hHz|ObllEOQwNf=a&$4{OF#hF~G_o^{9MHf>_Z~R~n8o#NiRf5EiJeQedlxOACC%D=qO|AI{dJ{cd=!?|kBA{BMY;?V3|&`_}!r+3zP9S%W-Go(+#GKm0X6W9Hw}DY(|36TrYn7RFzzgJ+HUi8=~Bun!T#Y#8oI-u|0-MpJ}&ur>S&PIyPnL2!;HOpiFjLM(9l3x%Z2#iZ=4F*47wCeTp@a=bE{tbD4`3~QGFvS@LrwN8=}-VisvA!-2(fq*AYpX8a1^>y>ase=67ENfYFmuXSJaEgEF_D(iR7F4aGxIz%uN5YjMfW9pkilGqnHbJmHpxM#GcyG$wNDXN;?PM`0g@9v-iBgu{xyp8bL07Z#7TLH;MlY|B`GhfMOtyG2KFQ~C{}#rdb`!haKf1s8M=4{ec%(-9TZFnL-=)A409Pya+d&-vh8Tv=X`tq9V(S886C5~d5wVd!JKEr*W6mVLjXkrdS;TTq7diXds0oOE0jXj!O&J*d=gLjt&_Q?;m9ktZHZ35GYtPp}*o70?0YMAI&_=Gu>;KElIT`J+`!Uq?z=^dgHoTZ=%{Sh5w1bkedIY4ZTITb_eiL_OiH)IW59L8<V)aNpeck^nL?ca$l?19D-tzoM6K@%VFjABva?d7ML?I|j+KfbvF?5S1;0~mKe~o)#jWdv2LAw6v4A#=H0Yql+4e=003Ue75)qE50;d~~^@;3VeuP`EB@>3pyKE0v1tgBpsVFjYbA|dwO1H#}@<vtsuq`L!^78f}7+ftacEV^X9Yp}ZTl+4IG^XC{>+<q*{vs8e-1EVn-<+V!RHe4vDEyAwIGx&QK^>cZ5q508IBe;Djz^Dikh3;<S)(Vlp{#15DP@-Ln9(sCk+VqtvEAGECy4Mcun1FMWcA|PXQmS?U0y@FEJVTYJTTM(z1$9P1QyjRSb~`ht|0`qMnKlXo)yT7bx(`AD?by>w68?jaRSa~ghJmOH$fY%BR|^mlbwLM1J(5JqfGo(K=J)gj_=GLy!a%YyP8J|$oJU!=n<XJ-bl|vCC8t0EdB52Ry+B?W;sqUIDRwOz&Zu=DUQ&T|L}UAurq!DC7jsKZKx6fCWscW~rr3za5B*_&y*(Wc1{=U4+s9748h(tB+O=z<{Ok{DY~}e4X6?lz!dW1}EL@tiVY4(&R275l$+~#=T68oVS3XR*!!ckREhL^7Py4KX1^}D}&}4hHJz^vaaR<P6+5Rwsz!^rak1dE7a)Qf5@Mm7Mcr8+Xk;Ov_o>xm)7|JSBY3g2=dMqD@^7<#@_H`OuivWzJiprPP-%PUtahw*&goJXvp89Yl$y3X(XENrq>Qci237mBA++E?!pf}vtr#y~gTN80RD%(AnY*Dnwt?!C|Ti#-RCqk|1?O})>;3gtvHjCiZVel7-L;>00^d}C>ye+pE!#!j>^%hg}TUSfNK)NIn5YIz17Q`7e+5qCQEt<P3#&r^uQLx?3M<r6Rl{4nfdg~=_zKo^c6rY7*0ZM;T>FqF?eBMk-yOiXw06`_CmrnG@ctxyQ<;13MO^YCVsI(J9tZAW^?4>seGv1)5h*0yFcoM`mlhJ+!ZyPX#9XSbu#K+4(L2DVF=#{Zx>Vo@|yEt>ChNSTp%x#8{vC78du|AC0^$jr&I&5K^c_f&!6ZOppP_-Vy@UAzre51mOK*uRS6RkLOrt$zhNgX`OmYN(S0*gG?D50|YQE9G2!d)(8f$;1~qpYg{`wRJZRpd89YkTXTFgx?My0sM%=#NXgQKpl_RqjYd4a-1!+C@7kWDaRdkoPV2VCia~v%QURc4|}bNS@m(@L1cpnfGFB_5c?{t#Bo*PNaQ)yh#h)x&O3IQCK*>taZq;)A*gzY`<S^{mbYvZ<BybjL_o{*a}qr6@D$*h!mu<K1BcJp>F|N!KqXnXKWg<#*Ak_nmdycNM0RL<b(8B{LThKfZ|o`t8g_sd{%yf{8xyHV6=UFmOcf*9)Hi!fDGSYQ#sXbdfgdnn_7>kP0Jg<6C@zhS1PWnZnyv6JIe*Zc-`b{?ca=)5-}j3u!{?|*mO|U`etM>Qf=D740Tc(i*`FJCh36_kXQJEJRepL;o&7y=Sb6!2=<9ABRfj4U<mX<whE+L{rCwoBVRX23xF3%^T%tiNTY(gA(n=`Jx6wq9L62XzsV?=4?0(3?|VV~7{FKpRlM03I%F5m-T>Q4XE)%gFrjO~Jt`2*0FC{DxnV>^kun{KyYZKUaK5l0mv4_>mkA#91!X~4g%A|1WQ@zJfGLE+0a=qJl%P-%5l=c+)J=DRu$aM{nHRlt4t1&*Dy>PeUg(^%HB?M$^)Gy_OVgPTY$3^{6O}4PeC}-|&B;)PWj?~&L&mAB`ut`ZcH5Zf8hqhRN+4bXllQ%JklO#vkO5GKR8%)Zt^7eT)gPtX8p6S>Uys~kADgLq$NCUcpWXV{YD8H9ng5ueF221qY3v=*Ujb&Sh9!>OdzIx89sr=2^3_F7FxiAyt67vntAEXh&e-dDVLYjX8RLFyz%>I&D>k{{F%CqtF%dVo3upqG@QW$?kg>5b0GHnr;#jUJ!!P**SM+S&*v`Ao51L4ZC<@}-ZyXcd<Cy1!?>Sa7-NumHdEbSNNk#^05lG6h?0vea2KrTNE-Zm#q)o1tp@i8W3%ZH)2jBAhc<cMbvg&i-75_LB9CxQ^;u^sX2=0Rk)(C+=^}y{*hdVrlN&HT&KL8cZLFQY)CtfJVJX-o3j?{{axmm3`z9CwztZ4IAh(TCW1)XlZlahIlxsl-QLQWxvfd9}ngIrpjXBs>2E8tdR!WiIM-FSQ(#2!_PH=Bh-M}RwbTqVGb@zR{9&8wJPK!ny;Q|i0aAFy>)0H+dla>)RKOb+U&%Ct!qwxRSo$4#lk_Ig?CXT1q7)PRvzZi?&$6?AQ46)5cPcql<VB~rrbc)cd=)ZBLZShU9&CAd^T??4eDpUh$+A-yuL*cd@;)*^n3Ud_j^1A^r`vX~lu!{y96y;rPjXbYn(1_^aV9P$~%*VDu3x!XSsLWh$U$4v_Mu)9$;2TiLCKpadzq&zwGxcD#m>Fi&-Pz+HCMHQG8{Dg}(ze!)Y4Ml8;eu6kBUc(uMOjo_3!&?+u17K;j>p%bPt3~x^L~mgX$bzU3L(`#({I&Kei{VO0agjmMo{*|#-+o840pIS%u@1OPjubf=-0cQ@gdcRqu`9*TpqrHN2l~y`fV)ytC@7kR+Ibk0I`$&D3^87o_ar*)zX~Uo`u2_r*3zILdc9xAD4^?)pA6}rU!_+0-~>Dhwp$81%koE2;q&6C1*f_SoD~uBrjEgQctavQS%qFi0-_v2im-nkMmbKwIrPU$D@O3nhkj2*WLVis(9%_|b7nrw!sH6Vzwut7sa2I@)^=PpS!1sXvjj=SwC^W_E=AW%z@7+ASUfdZm$7S8>h6G-iM?*fg%!2ji}&g&y>U7h_xLACgnYp|Q)%})D4Dj6z;-jle1#f@N?P`(Xq0EC%R-xCMpuf?jD%Y*Ph1xScGwzJ&;Cy@>y+%NVQF@N;a-AXxc=0?0l&AA&cW66BZDqh#HSuxwn4x@v&gZ!#{)Rkwk?eUbf@f8`pM1;hC0RqQbAv3HZijwUQWFN(!?k_l8xgc(M7SYx4e$#_~^5VI4il(G!e}%jMA4Um_u%d)Eex34Yae1eoofHoN()eT4OX0?)Ti!tXJM8$F|bv7C7~-fXk=TZ1Nmp0>CJftgEXz(3E2u7}_bHk5$w$B(LP$Ip${83aMCn-AZ4pNU9*Kja@~%@ISj>FbYfA(XPy*F;5Lk=Puv`gQG}MGChF8w@aEP-d8vo&|ABr&*7l7&*b8a8!f5X-zgJe58#@xzByR$&4Z!mtTt0!C%fxt<MW}bKpg;Qy*Kh?lbBNIiVt_sUE{&_G)26zjuH2pt=8Y!Na1j;%FhGlHzz87`*w1GTz}>qsxV05z>C_djuZsKPAMc&VOhp0w(+p#83_=(E<ns9ekGkf3(M^ny!i>SEBr~6p7*vkL1<Kf0xcK{)JqyLFxpbi-^f@_h)xw;>OW%Qt|*2U#sq#vT2_-STDBC~LHDR^5)UwZs5C7@n7D2O4;p^cpq2wp8?}=lQqv3?wIdi3C1}+8tmQbmz^#@>L+F>1-R}(SIVYyO;7(MJOI|KB&h+*uSL;7hw}C)AfXM(+FHBxc)zJLvyPDt3?f}2kwUpoDGW?>m6^1F{HfLj0*`H~ur)9ZTy!C!Z6R(QJ?i@6xP}Z1@aG$Dtf)*2I%lt7uTkK<3*g-vsBzlqIk2iPr6j+u~Y3d#}d+SnvY%J-LJ_z?lK)?tQq!cSdtwUmZ5)~vR=j*2+%OcPdh?j~Ac1gs|H1+8$h_GkG%5sYMlmp*I9JHex6qjefUPKu>At0JYwWE>*HYzr8{Tiy1CPh7IfK`y_rs#MS(OKp>Jy;O{Yj;#8K?D=BuLuBHEG*AbDuo?U4JO4s!IQNwskG8MxUXz37|#k;m;j$Yhe_M-!dkR4=G<bt*Um(1WrogY2IaPzoO3qeOK8tbDGsBKqHbwuC#zu$J7KsV+uphn2M6i_WaWOvvfqCN7u?=*_6%7OqfBICpi<fd#I(~L^3auyMFr-_{N&bBicr`eGMZw-fuLntSQa=ff4=TjLXB5d?~*nO6I@<-UPCJfhEFJqCiJs@yN@{BK~d?G8M%$3V3HJN_@$`KoT5AxmcHR|@G>Z(fd0>Bca1)lQk0kjBvxk+2%M)?yTU2#o~>mS-ESl{s(E2}Tg#1_?XhBXHC_Moxl<9#qb{kK&S-jQC>mxSs?ID;DL+nnR}1TRg!n)>u3W^gypc8x|BQ=sdBQ1d5CqejgdoYUUzNPzFrsJF8(woZjDzfh(<t)FmEwW0rXxQz>4EKO<>zQ4jnm319Ao%?uUSKXue7`fRu&#7yO<(d;t&sGsRu_v9fk7NWZX!xvfdrl)#)PZLhoHT7FRBp#qlb%)7lUwIJkRnIWn#;?=?&slw^0c6U)*O(oj`$CMGNx&N3aun^;{GpE*rLv*#Sif+PDV!?2J?wYBmDbB>fM(qVE80yHR%BSk}MD~3(ayWyYcy8tq(<eid6bTZH3McYLHxd|E>R}L@hZV3aicP9%MjPw7(?>f)1<(R-*Am-Q51380pM1C0C-E;$b^7i;M?xGyk*nO8%k-SjXCU0$N=HN=G(PTdtt2qpHvnN4bOat`bXAsAPJskBO%*$}LM7@8w!6J}c?524+du0<<%j~DAgC;Cuz)h>#JctmRD51=>&wM6uA~Gw!Liie0@_X*hTeRb66^M%x@{^Nn>Ok=6z+krC6?*wH#z|{odNCyqgYMBTgnrF9#$az9gAGj12#!P0M?!^_noD){Ydp%Uk%n>01KZ)xv?|F<91t+&g&Yg6Jj+SYvXNKCtVKFu=eM~o478w%(mees1lE;|&I5}l90U+eu<}HLkK7JkT(6c2JUy8Ly0c-D?(c@_I)2nLI%fu%ro?>{g`;3;>+Y*Hd;o%C>n$@WRkAzV9|tIWX4(|)V$vG=zdBTD!sP$UQQ%GW9yD&8Gj9#%N*7NV*LcrXiKnJ8?{Slk!MxD>DGTqQ8y!wHiC60)VV2)$>VsPmJu@g{qF5HQP>J<KX@sfXlz3IVHrby(@HIbCyoKQZ1?jmwi8!H|xA8#2E{dCpB=N0ij)Xze0ry~}#*0>M-}$|^<eZ8Zdz~LBoxe`#dkY=Hpx%zY63wn=IY{q^U!AQ1@u!h!hO{k{1-}t+1r(<lrNwNSGRr}PFDghH0#_EN7~ngnKB^p=6s+iGn=G=!aBO)?0b~+(W(T~y?sQM?J>q6eEk&5;tzo+kO|<=qcN>oljat&I#soBAKG+7TQ-*D{wjsBT8zK%i4UJ1aTb#jUtrTDLao9Bf0F5#L7sKQohI(3I8p=oJXa$p2(&!oqW52gqhLNVB32*%z<`bO=k37H7{Efz<l*$bWNjAGjpUVS&z1xc)myqB<Nsdx^42u;@RG5(XeB<YeV`UO6!BvT$LK!Si2g+F~E}v%M^V<rb&KlP;HUTj&g0(yC-}FT|Ui@HD#OkFo5@W)HiG`7kud<qlV#hto-mQ0=Xs1glR;l97WS+|8zz5gLh*R3gxhL9sD35OTq?6K)-GW@@(HbW%!5|jgzOXjcsBs|6Po8Q2%YE7&&kojp03|Rmpj7|}%AbKds&bgvvx<Sgz9y&1Ic#G?P-2YR)FmTmLFpK|-t5q5R;e$CqXBSCe_t$?k_0c_497FE_6Pe)T{TytID#L?Tl-d|SR&(VRL}sJE73$a&(*kyCs%$Sf<D~`%k6Wo{*2BV7$wh`YFKjDrH{{H#$6r*gYasCevlouHi9KJ4=8mK4Mkm2s3lq6_`|IBZHF#<4fp&w{kZri36Jh<N0q1b&s=P4YV3B;M7fSb{_u;%)FW%v)liXQ&n#+gKNzv0a~9K%t;JwjhwYQOOZBjB!PIQ>Mb?S|OA=GHugY+TZFXQ7R{M_P`n+eO<{Rl^wh&J7=<OJ!MCLq@fmAW=yJJ}^nolZg3-U;;gjsSp3z?2w3br+Ph01qR7xuikBWubU3~t8Y^Msa8pfn90cK*^C3I-aa<HApjkC>odI-Th<Y|vw0AZje3rdfdFkXOH2I?IWi7#MP(3@xE#3Bp^8(VL8j@L1F$_*Z8hR&{{5u63RR%s-Wg#JIB;^gNz7K>4rX_zJx#gwh5oyxJmq(M)rvMrLXl0>fv#K*5|lohKxRr~Q0A9shc%Kr~!XlvG%B{}p~*(NX?|<tU>HjRTeW`^WBYe7@UgE&U*0LzyqY5Xn$b>d|X2kCJX1UoiuVnK9dyxQ5y#KXM3uSU@xi4z=`WP(sW>0|?Qxkbb@#IDI$<GQ(@)j?!hNb`W*DpDcFve}KOH1XtkWWqWjTQQes@X|~Qt3pHc|6<y`%Csag~l;??5r{sex9{<gH)LvpRDBlF1>5UsGa41;Q?6y()p@#Wq+8~)bp4S231}Hk8FRz}3l8^KRkn7h}Tm5x&nRLm362}Bpwf|Q<e?D*Mi$)KEEYd)JEVy41wFQ?gCYgKy6`K3DJ}49?4IKP~Zk2U0P-#4g+0n=&*CxXWd;d!o^6kSsJT%;NNzjB>OJhOm?+es<X?K^Y0UCw_>W_K;gCE(d^J??a>taN)pfSCNQ!37-vlQ!VWUN#i7C~1Vj`-cSU6Cu_zKrlt3iS9pu&Y*m(>(Q7AdGF6WwtW|mv)Oi<}Pi4<V$P`Z8iE+ei#T`yKhP@bo!Ca557_`Q+6KVYK<O^q5<QO&<jQK%QxgJ+T@<gLSdfu!wI#@AucZziYhac;HEn!wh&}N16QmzlGe>i#8oQ52#JLFVg`mqOZai(uqI#OF-NAN5c>I+W#|oL8FD4*3z=2C$2#_%@~>TTN>xCI1$=PFU(P-nSk4uBaW%W@XO=tLXw!TF1RLm4R*imL!ocH))Tob~-S3qfRglmdi|Pf~{dlbqP7>}8K4I0a>xzUPm;a6Q#;(0EiQFlp$j!`df*1WGoPQ}L$q;VGcp$_L!%eS;Fzfdtx?3*Z|Cm@f-d^M$hU;<KZ;4n#Ek6&tpEJaT2FtwBVD*?WIA0DUrBYBUpyKCz1}C&gk0gD$V_NQAz@|`=Y-dJAT>_4?hPGOVhV|Th4E)-X2MRKcsD#wP*yd`<addpufR!<9aaj_!a;yF|%>J?8OY=fcy5glaY<r5(e-T3Xf)!*ya-_1Po>lG}AzTczso@?_J*zNVN*62}3KcsM+8&OU{Z>D5)+>nJM^TbKXTR}MU46V%l|hkgc;v?pcQM6BV(O$(I&Q4+nLt-^PVIGs%|Inw2U=x+^+AOn4MGC~pN>~u)m_rnV`Q`!65saA>>%+~f0N!D1wyLNtei-8Y+k`SC(*)(l7*Lw?joV*>E^<3`OLrS&~o#r$}S03Gm4{61SQ7^KDaqW`2e^1X#m(yqHJUS+2Yq&6$T=1K4&!p@C1RG$Qt36#kuPToQ^6vn|G}XVZQ`{CSlbNgB5G^8kl-T%s7oS7FOPL<(gdeGqnHREl!&#yIV3RNuyOeQxqh!lhvvS)+bdW?9@sMG~xb{)X`s>`j=4MuN>HHc1hpDP6g$G=;5W_+h&EVw~;*6vM<Owo-apf(3}k_PWjkBuPJ=^WI%N1(W;BCbW(@RhaK<4-H3rn6Exc_)yx619j33^q?=R-qPER1Vf+C0K?J_@2nLx`hKZvMfQ0-)eN+*>`ZCz>g-Hr`)5lEnKuO$bd&&x7(abfx0jtj;BrF#zub{R8rv<t1tgMaS3WvREGYWaso_IMR8C;c4DmTh3P0p{ERmIP*miww1oX8>QV>y+3@LUQXJmc^PZMwIz{NNEhJh+7+$1;KVAP0l0hK38E^<0>d$#N8A0n`3gN(-Y&i%tGm0tt{dA^(GgA2)!Y7z&N;4DLl7d%HOIfztdDFg6_hi~tvQM;SoS?NA0(2Tv%y@_iy#d0NqXY6sXjfqy9%%ATpv?^B^Fd!YrcypB>i+@lllnFz4!C}EV<`aR`VtEhWMoqfo1j?Ts3&g!+3$>3<d$jM>D*_XU0lgidZ@mS_5P5*JlF3#+&!%v~TppN%E9u*T^#&$FE3n8m}xWqL^@o+Xsa{z3tQ^(*CNyvnX+=7EP=0*3$KcR~sD|x;Q-g__T&*0&LeX!kL(sN-lG*qYC6lVn?KD2OXC5+-i{j0Dj6Fg<yF7!|qyBcF+@XOT<5(0M0E=OGz>skCr^0mj-w9?y$zIhRUQUt|tk`{m(-FZ{Dq<<1k4i<6=!2k-e$`gn*J$NkW`C{DMaQ~f-x2e$^gs_Zq|D8b{Lq2U$TO`AFjRhutr@K&1=peA&4cy*g6@#98N%WDX;N|bviGcgOPnSyT(y{+ve#Z!x)%&HY&<lHZg=lOY)|?6(aEg=wSfC_bfLSL!Y;Bp{6%M~0Tw|~86S(;#DNIu}S5wA**87j_&^HJ=hHd7L16r+DXgWE$t!I_q*baDT=Hmm&@1@sxst&*uIm);MT=x(zx2+<pCRFCIL4E#Sc>aq=IkelKaVM^Gqd`@=yr5|x79!7X{1l1Ab6sTNiSo|T17OLyGYDFu4%wYB@>#3}Nx4aRPIr3_%mj&mgbn2a3ttyM>%D4(bhg*D`IcltlaRtGi&mBCNNAID>t<ZIV?pTGn5i|;d+K$@mXa|z1hCP94VF29!v>q0b9sKXj4l9iXsiB^>kGfK`bB`$Bw4fO_1{^1dl;E9(F*z`D;A&j$W5$cTz$cCReqg9=U1a-$Y=r~*e^NcW-Lz&u*AQ=@Vu&&GCJwOql5@yJ2=UERd)8U{??@zY2L3xL5kJ~r&#JWB1A%eQ2moq)oq3G=y_lXn<$FPsr)MpTCzqOWm(Fb8uKJycbsU@^EJ;Cap(o;&F=5kj+79C%;|enB2kWn%QOjuD__=n506$%@p~l>+_fM|X>!2A;pM|xuBI&KH+P0xkv09DC>OU$2GGR2>%Jj?Gl6!4$JA=p9S?3L%J0eYL^@Iv(JV}b!VwzVmrKL=Y_ZojoM@MMN1)gvWNkRY$W=k2;fvAYntLJ@9E?&l*tP`X<Edhfden;)P$9Vsr72OYE<i4Uy0$+ZCqoB2re<C&O{M*nxgrhv-fCx>>{@zJxX&r-+O;Kz#c_4`3r9PVlu;iows+6ykVBU*tSDTn;|=ATXpN95_=5BNy8lLF;g?#)?<*=BGHy;NSV&Zwa-sGLsSB)*W&^M;HgRqO_=w=XA}WQY2;P%~$({Z<2it;ooO`Oa_^mhNZ94-ZZVx#95fV5*pv7I)VA@wGjl-Wh#|15})rXbUb}vR#Gz>ASa1z;uO_8obEnmEr;+eu_fCCw=oFcC4^**X@))dQ2CD4Q1!-c3sQwX=&D%SzfS{@-+RnwR<e_Gp5h?n=b?RM5%>(g%IugVSF^3UCJBR|1*IXB8}9}$#imFrBSG@;09i=NQYnMHc0e2jczWxCP$Y}zSi=ZRUT_UFWf1s2g>bdbV6j<8|$!9-n$DL~I_B!2~Kl2AM0Y)RzikuH5jxXBBR^Quh1C6<i&Dsl8f?b!u#xgMAUPn#f3=1;3w)V%`njver`)s^Hz)>ru7b1{<{RGi+_#WMw$Qo#iAtlbnwxIvv?ntVDZUH(t7bJ4XJsHya=J3ivc_ziXAV;%X3qO*M}eRw$Z{F2vH{3Ba|KV;1daTq5!KHlO62_3kk@&;TpWUQ1Kl|PVMZHw9tnj)weVJ;^>$6o+lX@Y)cDH<)MD)F59qUV2Za63x8x6<7GYfynL3Vh&UC31(8k&K`&+ck~h`s^)Zz7=JoLeVj~?3NCEmLPU>e-PFEjq$gWt>wA84!joFUJFV244G|H#~Ioj`|B2FD+<5J1YeHzuyjhY(X@iG;8*qxp^^l3cAO63s0Z<2NDG+n@QOrkmVex*?oam#0zOiB11<Pws28@0lXp}*k$Ii8#7Hb1I~s84*tzf(qG~UW*Yy=9{9P{Pl+oSgwhy>VWJg%r)Ee~N4%g`d#Xmyb`eZ{q(N&+E&(xR*b$U3pPw6pvw0%V8H#QZCc^-Q~Xe$Hq1+NPbV`oKS+5h+WrazSR6-zW>FBXJ|;;zGH!qpam#$NA_I;D&C2~u(biDYRM+aYc5q%1s?`2HT&4~z*CC$Ns%n?n(0h;|}!%moFTRb<05n17K|Qiwud6laBfna5QN+Eln89%7&1WiCOij6}~zyvza<Qe4R+`_#eFC06k$a$1t`h~dstl}aGY7)fRWrQx(ng}i~wg9l-#<8BnNkOMdIu-s35lTc4j;iVw~v?T({m2es>;BJZ@0~!hd2tJD=h(oLYTPN?#Ukmjo+&13+mRmx|4cSIe-NYCp(FBL30iFSr0g(Ye;LuYKL{xU;A056!Lm=>YS7?XYONLpb|70n24Va-d6bMFSITEr`6}h`^vNWRD^O-Y}D1#d$yln>nb@|-PJw1BpX#e3s@qm7EhtP`-wY-2pCs;~N9#bq@mU#(UWbqvh!zh{n25t1afHXrIqAs$Y)L-^s6TjmY%d2o1iUu>hgVvO$#D;G|7Fu?gh~vykCATS`QU1vqiz@uBZY?xn6Ft#0%N{$3^@5v<G?7+A<CRKV5dQ!w6bb;NK>`GfYBON>GoQz6<UieUq{p}ZMANVUtJ9HROav2|OdG_73dJ?dKBbFulF|AIt!`M6@>7LfL`pCkYL;bLSM1daQtZ(RI`+JJvuZSpG|QMmb}Ui~Yg3@S+Lc;0t)fG|fIJ1rCkEE~z-q1TAC*F(R7}^b>%$o*MskpwV`Kq&j{duV9U((XG-SRf8FWBUDCOrK*LS1pJX;;t9{yJO#`{M`r4bP^JED<@0N`Ze7_=i)QxlI}GMDa%=L?1eDqTKT=`l)>oEpZUi$95o{}L7jl)RXV@f#U{Ne9<~k#}^Z5;s``Y3vpZk;F!`sI%2^Nxi@IscAF~KY)q!bpMXEP>}jWxfy};nkpKNrAB1!QiLOLp`!OeY1DuUk8*St%X`|;#M5*fI%Ia<#GH^z6Si{VzLS-e<f?-1Jq2bJ6gyU#RZXg9h7R5eC;cod_T-(mrkSxw>!P}^>#cTO*A+W^z#guAoT;$v0Rk<+2v!XetfY>^R9525CdTg~Lqz0%_IQ{CIxdZy*%2Y!yN}144=b*@68+nCU01twQ)ei61y^2KIaAa43Th?FM7aR<K(!3?Z~`AFlq%b?95GMX6L#(+Jw&#0aUDW-(NN`<v~ikAQj!TdgJg#6n-#XZ94qmaZfalARRe9kw|a!6#U9VF%vR~4InqaBw5K)aoYQ#;Nm->rkzT~QsCt*qM$ADt=@Z|j(u~@Ws~D-SDneD&xEl57%E<jACx-Ir1S%gXvoJl#rg>B}jf9?dTB#ZA5^^*hI!@iUrWgWvg!XkyuC-?EBO?d>%EzJdwq;0Y4BEGssCZ(7;|vV21FnE5Ha0Hr`A+Fck+3fmow;y{6jhb6sK&$y6qUus;(g@fD)&@E)uj{1YbOWHRg;Ua3l1`s7=yV0p=gk=fMg&I1OjQ)Ns-Leon04mlmaN&r$=_WdOt72P}hluuSdpFfc?b2(~6ULUD8`}S-!Q_FkLL%vrlBm5#(R&aA_`*U~<Ox1*2f@2(pomZ`rp?|D_venZrF6VMHq3qBh-SAp76V89wP~I&6SsAdog07}|ew&%H~|l*mq%u{pwnrX=R|zaEWgH;x4jb9LJwx6>s$wF$L{=kzK?*GcYDN>ACyAv#fNWt>`sYO_{864N^+>am+rNK)wRIMe-x0CJuwYG!2zOtx2hrPC-i?Rh?rXPwgH=-%Vd^*ifyChA<5lhu|5(hrU9T?sEFIsQauc6z#G=%R%dk7H*Kw}7iETI0y|vyjv33mCzuxy?$)+9{$AyXE8xlJ!Ei=_9cNNgSUV9h53mks;~$bQd4~QMg}0RnYq^>)Vx1ed6jKa!!5~MeFcBQgvr5lp@Rl7D>4(=Y1wfde6=rFcIE-$D1XRiz$qQfTO$H<$}Rv8RUooxZqzd45a=(4rHf02lb^r`@e#^kF?5;*^wrxHCiVG%~8)Tm}S`o*-<E>*4;Ny{pZnRcT<nU#~}F}>CZ~altT1HfAfjVPXCl%6r20;D;+mk(vsLsSL#jO^P?An?u{KGzu7qQZhYuRrZ{C05rbwF(S~!=UZ1YM?qz+OpG^h~3Ey5N%8{;FZ>@&*%`DKFM(@PL1Z81ryRj`p@e@t`#GKKrHFmRHDK#}G1&XphpSD<*;|t2VWNGZu`I-32$+bow$Ke`e_YEiBE-7}|R0CD2D+*cZmGw;4HgeT1AV%(RG-rBK2tl*@!dfc8#@N&$=Cm@Fz6ggSi@1oac|fcm@7Y%SCWX$W>zY{n;F~aR5n{LK5W6u$XB-xjYPZg3I>(XC4)5@hcCSFWIX|0^F~yJ{Vj|{Vi9`ZDiG;%I#rZ_{unRc)xgp&Z1Ts4VX{wnrPD)ovT{`6_mzWw0mVkIn5*MVH#Hge=$}LJj50fweARZ7&<N<*=B2o7wcOP`YM-ht81PLU@pgat%7#fm>5e1Y1AOR9U8Uz67$ix+hXrOYmW(mCf=6wNhGUmwWEghLO+y_cR2k<Ya;|e~6wU+IzxL#f#LyCh#OqKkeG4A`Q_=2|L?&d`~T!dlKQ13}MqKDVi0uNr}Fq(lqaWb=NTy!VzWS;XjDgg(Abpj}~Zm-R+s6(~028Un`W?0Q2v7ktJg*TM#WQ&|#tfwVII!41Gm4qIQ1?e!j2(vGOvVk;T?rmg6wFhsNGMO{2xiBH64VnvYzud%i+#c5KY+wC6GEo2*lizs;|A&U(_$wOKFbw1+r6>3Kj+eq$<~$e6pET44*i(WL*5^28>(8EK<>gyE1dVu!b2DQDd`mss|ELaj)O5~R;wDIhnf12ELl+O4CZM2~D;FwZ=vWv)oqt4%k+K1;bqLeIids2BLBJX|xN$UkOQ&qnWCCI<I@^P}y^A@@A!pFY0cKf9y-7X;Ak7pKiJPme(AOCfNp5mo+OlAYFrInO?{O|wak)qlCM2gt+AgE{bytDneNWzQLUWy5N5`W%=(L1vKaVs)go@AXj1nj24$V~^X<<Y7L2$Gk$8NK%uT>M1do03fkV%yFi};g$6}>_zYgXi!)r*cMisOaPjNlIZE<Z5DLqk0uCCE)Qy*<5(RY_e=UXgOO*sQQ!e?#i#yrMSu;0BWyn~Wad1FErKvO8ilsZG81U4dc!{=h%gs;n#=-BdH;r}@aXv^|a)V;*J3)yf!@%14?Oye6sT-|$VWAc@Rxk$DzUcUcToU@E?K?TqzQ&50Bq2@~EOXYAURFpLXv&9vq&u4BnpYS0dtd!PbX3m?eUkyE9N?H)j=!!|a*3K~Hx4?{xPUodb*MhWV>0>80bCMAEFpPY#pGT22M%t!lB*5`>=3n<-_@T@feAf!u?$DM;jr8w}``;Odz-5KsEPKnxiCAc?+6^kGf-w1l9eFFTP$wNC0fi3l$g;Tz2M0l|ylh#7rV4+4$#o>(xE$Sv|HEbnN`k+mb!qL-c#ON%h>9O>a1%~h=_9a9O_UlR4;GQ#30kJ!R{>W&!0`{*c8D(%-FLrC6Qe)2v<M1sT*X0=i!-7HC@Qx{(a!w`YKy?vo*V}7SgI{39|AwdF^b((adv0GrzF2gMn3(5naYPA7Dd7z@kNgFAe{X+W0`cSoLP$|?p3wE-qf5?=K0Gi3rHb(cnV4tdQ&&FDGmi0|8fTsk4sB5NecY366w~<rh;V?vgrW66&)fffQ83EH5?VL3S}OZqX$zJ6`PPbrm;ZW2yalnzm~0>u#MYCXKm!nv2hLDFzYW@ONrXH^d^=Oae@b`;xW^Z4y6D)x!)X0AgZWgY+aYBYCEBsoVz)MAs1gz}Hp=^1JshdMK?i0Ug8yqQ%>_~9az#n+|ABEP2D-7`xgU>aa)IvG_zyt^T*~vo7A#ONc(PQ5(Oi_CL)rp5y#u$rF&B@Jf(W>V=g}vAn@#j(CK8HFTLA#1p4OLnX7fSU5CO_3nH*e!%f(Vj7+rZnH?Gto*ezXsY@H%C&XRqEeb2vD95`?7@#WZ1H-U?Ony)CmVzjBO#&3KhsW&CE7F8lcT>gYUi*M`&R#$oeOc=pSCBqg$UfZ*u85Ljz^*s79j9i+)(TB@|eN_Z2GIu~2sIMaNk%6j~bvBVELX2FAC@C%#*Wy0;>U6=C+iOta2S4Zv&(Vt8wQikI%R){Rok#{9LJP_R;}N+5Z;<3et8MeEEBHtvB3Ec`X;?ydlhNlmA1k?f;_iT~@)o&8fEW0s_=(UcVaH$r&Csf`klPO)bo-O8I2&o#5^jyK+Gsfj@o?7QZp{&XGO3kI@G$x*kW+jr?x?c?2vjwc#Y#Q8Ssgqg<Eu~p-pmJN4si4{+d`W86GYOeBY3y|a@?A|X(X-i)PKj;{hc2YG?kY9;*L%+aF)*&fxR>gSiSP!tZRDz0{U}%Cjm80Dk2nczskeIRo}_63!M|aXwu?je<p!+h{J8_`UF51W8a`R2y=!S&Ug%HHlKyZ0o1!(rvyiUaqtbO3eG7Wy4qfBg{>O*W{n|u0nxwb5ts#}$IKy#3n=m$!C{SiNugqmP?;-j^s?EgkVrh5O{)dIT*3m&y@VlSNFNQJH7jfE@YYah%a2zTAQd{FoM2`i2Y#)Wc5)gqde?6o$C<jPMG`lgi{XUd@Ur>uC8~(}WBaM!M=!*mw74nLgp6=)ujO639+;%_KxG+aXH#XT9v3dY{3<`$K?zBN>f-%**-3$*=hzxwN_~+U4~O9#L0_e+<TEWr{ntkVuq+!jsY{5d2K{Wz)=(dD{O@PieCciNw$P~I%n0sIKlDk*PSJRn*3XTVD#2TtIRPooM|qhQIm_fx1QT@+iwS>F(lPt|)~%mWt+0%bRD<018R9km3R7~S>cTp9@RC_QGxF7TAC%Y9^Ld21ARk4cBux1~1BH3`R>Q)rwhb0c4P~h`ZTL~^0%Un4iOR~wM<mg~66$zZsYDM>lL98e!RL$==bW52>twck4hS4jjxwkG>l-AR-q=hhh6@auz>-$cqj7X>D-#Mb?$~~VENlnBb!{u}I@}P_1Q!$C;bSmV{lW|^<qE8IG0*jl@w#DZz#6Yf?%rZ_BNVx4s!sM4+KCP7pYK>sd`}C3ZM^}QAtUEGZ`5{;&`?cq7Z!mO)d*7c!!Y1AW7gzL_b3sHI!r1fRRXu92#urSD<2g58CuyDma?B#`g-q#q+N{iMyxijs$pqs6r`3-@=cARr?s|9l|9@+x3UJj$_i&c(gUle@UC9ICHppq6y$V)Gx~`KM}{5qyhzSw9s=sYCobrcOLHhdSypc!+mkW|0L<^_WI8tE@04;84{2o!b=R5l&#2eG^gnr3VdxnFqbi_on&6E@P+ypf9I@o#rMs-O_jWb_ZAe2XgWaD#ig+hKF!L6-38UeLol+yqcB8}RTPjixr2E;ObBLgWV3f6=RXF^mDm+B6)vlf|vFAnJ)3qL0neEmWGKW}+MdpFR6v%@(?7Mp~ql@q5G~*|kl;9N^Fl?fsq_@O85(mwrhI@*Pg)-caz{e$b>j}?qi*ZN8!oJ+kcQJbMD9qH8=mkdPx_g7dp~1X6q-lYrb7x-@|2(_u2~)Ia(p3~8Id4^s!Y6qorfzw}TO8Mv($K}BsB*+qPIxXvSiB;s)0!Ee*Ei0c2iN9<Yq5^XGaSN+yH@-G=a!0Wsi$W3lG>@>b&DQB*I1Vf0c6dA)s1OMqzTtH&i?J<`pt_3D@NKV^4VyBM<Rj;VlBe`2jq|8s^HFXUWJw)mh{;6X#wZiCsl(nOkg*JKJ3+&1G#L~D62r5%EJ<tYk<Nm`xO)xkjW}5VcPRxK&Q1mI<gZsW)e720oNjt{xX}ZsDI#BdaUR+(cZ7eM6_h{#=$;+9liF|P*};Ua}@u<xSZ~3AdIB08Kn>};53kOm8R>l+(Yfk+WFJ4XR(NOtegMM!SZ9&#109~Iw8V`fyABVxhwU7*J^lHhxDjYu~O6#IAVnr>}IiGrJchwuab(P8L{HBH+&gb)Sz}K5UASDJq=AGvCtkTEJoA7ff(f^w%jvZ=*m8(`?8+_>R^rAo^)zuu@$Rc`DkNv-7Nk2C-T_~&Uz#9h#Z)XWje|PMq<p|UQsJ>%3<&8L8<Yp`QWk?=;nwmmE<b06m91Zdya!HmiGPl=^w%<Zokvk8LhCQO=|(6(OOFaY)2|SoM4^t-5oBddXt;45^7cw7bY^%<cR^~jdF#7`8n?pxjf<P^jnBWEV@061&L7Y93l}?|5}EKj+rB_$P5QsQ``Y$xs#WrnK)0?o6gx$P_7t<*DqToOq3Q7k0geWWLk*xchs2S_E+)>NnxpyA*Sc5>u7`|Th$w{QisEd2Oj;+k}ceE2(rdGsg2QK#JZ5^L?bY4OjK~9Kuc&#)`-#!-Um)Jv5rc@HzNv+bsIhL2r!IvA|Y7!w9AcZb1JF7UtEBavrH+-f?>+WI3m}wMZFk*D_!}QuyNQLM?sJS00aRoMdK}a2J7`CmKm_W3Z$ox`QMgomFUyB)@ZR%nd#cF+{7eraw9h^(EAKGj0#mj++2Kk@NTABg#`u1$`7kV*ktejO$b0N)zb#3!Px_G9lB52LbyfkuBKQhVgD!=hZC#oIzfgnRe5Ef&+*ypx$64#nn81Uz?SOk=~eWWAXCgppn6zt!uJ(t{IGD{{kL0kH~%)ee@l^2SQVUY-v{=uy=+-fHW2z%B~IYEUEtq;G~%H!gen|68IJM9Zl=eb#vR2mG)aN3u7H~%*c*Ul8jcQ?l37nOO2q>{X~c)Y!_B`c$aGm%t+)iF^oR>#%dO!$03@y@n1vMQRC~pPi+6w?jT7PSCr}S*(B&mE=H5@y)9A&D0M01XIkit!3@i;F@)-7c{w<gI5QL(c+_`ht332GTN_B$vr}G`e>g&NAD3{_Ze)u#LRBSo@I7>9ORqSM-t8Xwh2+B08zG;Fon@)Q7W!NB2&{-%ODwsb)&d+JQ;TiV2fV+fT@X@s54gbEOUD!5EoPc(~z6C8(#b`uY24S8i4x!zf)jEVN#6%9yN1uhtBu;A<xOOnTexA0P9C+u-N5y=Pw_@C14puQ<K{ix!wpommoGD>%lAMPzoeWlC!WZ#{dRfXc!Gkcz<Pm?Zag95kEd9X{pO7o-N#(n^(hIR2=I$C+MLg&AMwCjUoJ#{NEW&6MUaAU+PW%l<GULkbx9MY^g=-_&bun~~_YiMXLu3hOiDb>#;ch22nfe?hshp^NF1vmp5yiQjILH7g(BbESB|MnpSQE|~G(}G0JjKR&c3y+wRQZoY6I79*L^<G){Vlz8#ygZ$(^-&e_e?trQPo2>?q!}+>1?Z4FBQEWgUi6DU=4}R_F^Z_<?fFBcq*N_976uyda9G1a-G@3b^uiVt@8xxW30X95zW3(1iLl;`d6xDTgr32CfH7tXM!i&vfs*1tz}#DJb5F<3-`yDFx{Q+gPZ$PVAX&NV6jXZtL9Z<0x`Z}qx7VIZJ+7J)A8BEBdC$B*q3Sz2FLl&L~)W*>=_-bdy`35PGuoJNO;|8wIy1#r*t<B)JMdEOn%>Gx0bK~{O>VvPznMczkL-R-DVRbay%TSFe?baTD28f?;6+q3Z?$Cf;6&3q59f2$L-K7Kfu&_(@qQ_ksLR1k1pUrRcUQ1MT;^IWlYOr`zq%7L2TL$(h&EwRT(E)jEmrxN1qeV8L4nXG^+p_2b{^8sJhn}qg4XSQXS3?k7UCm;SNTA;t;G`Mq-rG4Y?$5uw<OhI?jM!8+XYyLgtARO_&^TRHH9BJOF};l>^EPt6UX5ta7i5Ofa9tm8m{^d!*3O8V!brEXY&#PVrHS!GzFAs)2Q{Ihn3Ud0M$2L~#%lu<rs=P$SWd!F5Ktx{ij@&VFrpXp$DB7NmkYL$Y{XX^aTJy3mfuY^sG4TV^X#p!!2QB$@(m{9#JpRJVY=qV9$#wquosAUb!<LPTG1X!dmnNoX-i80<pi=L*XbC}!Ey@#_yxaxsaCObA5T6^;mr9(v1$4y%+F4q=Uq*wJ&SA?{MwFx1V6G3ceJDTu*!VVSV~Ov4VkG9+$TtHg&CFNPu6^|#%2@{Smn5kja{gt`zfqTTfg6kg?H9^}t>i{q~@D3pB>=FLaUl?3UwI@j0ogv|s7m>6>iYD){-9#7#)1Pf5h5<*ApoQ2ivJJzhIDz`pP|2T7{IiXbpqt%EcTWuNMHoE3yf@R+X$`DL!%X<x%XMwbfY#FpEXoS$VR86|#GlqCKNv;jDW>4p_0~*2g&`XK$+I0>n-Bx<s>isZTpKM8F+mh=iC<}?tC0M3Ao*9G_j4Vh-MxY8(`J4kTkh*eUR*)68NXw8@F^3Uz<>uoZrcdSsxCOLl0M`<Sv9Chp{R6!;#a3Jv=*cxvvywsc?H1V3#72_P0q7x%9h;smOhKtkfIs{Ims66KXUg#UK{X`bTE<OlmA8%oU#kk&)d@MXy<Eb9w-8FhWyB))zo_!2$UVdyy<sn-WQ%y&fLE-4QI;CMyf6hdzjbBlt(C@7IpPdV<7@2nd6{FIR%fso!f*x?JtbYx%R7jFo-c8tB0xnWYy#!08KKKo?|-Ke2@LU^r`4U+#+`~2GVS>!_QW)sS*tF%59Csq+_qR_aN2oVwnrR!eV0XXX#%Vr|BDd_x-Hf5pR-CWOC$np>J<r6&|G=L;7M{!?FwcN<&D${0tFi9$^_BoiLFaY>2iP#+)3Lq%5unpRg9W4a7`;9rOGlIUGz_4Mf$IlvScKr<-KpO{A5#lSKKrmWw6qC@p8nY>E3=dsi5KhFwkTvc<}N(nkMv>trT)IXxH|8Oy$LqRIQaHnTKJySmaCGbWSIXTT`dA+_eTjt*2gHZnPc>>KH)pI6?BmKSGkNvIBCH*Bf@sr}((G#TjZd59T1Sa9J$mulKZtFcLOIc(*6pLSru4IgMsM_Asm12BOBp3?#n`2F}66-7iXuYx&u&4mt}PGZMRDyilj}3$BZYI2jI?t<2bm#?WlTGH2t5x5A%lk-5c=d`fI_iqdYLuS8>gP8_#pz)PUEuQQ|zMJNqMa$qO3W^DKNK^RzIGW+bKrl1DyV<8q7USov4xQ9w7+{TOg%(qc3LnQS9J+KbK1a<N*L**$4r`uY+NdzIL?^1;IJpK+*V)4z}N1A&zXA2d)VkigkDwEd`NwX(Rrh*6oKh2wo(bltx%&L){Ebq|7lJwKj-!uOSrE-x#)so75Gn>IMNo5w$s9e0u>t8CY%kFX&diiCds#LC|ry8VU8dmr~@Q$r`pLU;An56t<D=a8uBOF@w{Kxh<($+(0kdU~<SbR4ptN{_=k<tjUAMUcb)1b_AQd~1yX-yTB0F3U4m(EcyswdigFoIsIlMWVJBwrapZ7R#$B%~B}-=aoXfP)cG?$4b1%<DGPFkVIpKS0R_t<F0Uq)E3g+~A=>JvgaR6xHHvw*`QC4|4&Xuf&fuY%)LkL0C%ICQm?v4`d8%utx&S+fe$Y1IdEt9E>LcO5b1X#IWR=7<OG?-|e02iUZy|YVr;DNRZ8T7`qxZcg$c7L!TD@__0}4@JrvhJ+I335Tw3d%oEmH6@JO&lZLNPDwU3fTs#_sLQbLaiQdiKY1`@o6Jpp4!xuP}edG{IKc+Ip-9Ww)fi)^1Qe%F9XdIV)zT>f#ABkF#>EX5rU2X{q;QcC~?(+GuE>TcndC;j$Zh+f+*RWiSOKBR*)IJOC{UZXg^wPyWw5&1)fV@;~GL4KZPSgW;@td@4kbc}u>_W4)2Uq6AOp@haSOz*)O3zcNi+;uc6lk@AauE|N7(<feEEp|&7P)tbd)D*Q_!y_m0yeo{=y07-%xNDA7B=0oh4Ov3gIWGyw_&*3^aLKkuav_6s;KRl$aOGHv4e2tUq%rI7a;VHN%^1F#mdc@8~GCykp7dXXR6wdiy0Rq`{5CkLm~^}FgPK?x!(vr3G<?LQ?!|RHiB7qIJDf>=6Rrd29N@IK8#sji_z+FIDW*Q;2%pbs9xvxj>t<ZHOlv}7|Ap#^A=l@6_47c5j%GZfJO7k*N-#eggEa`Bw2p%p|QoKp~!rj6c{M|$P%Nsw9!+Fr~(Yx3=O1jG{H*@-NH`%C*d9@yqpbgGF>+)iY&|AmT_WY8<VRThoz8cyjU^|CCmIKc$gz0{K%N{#Qruh@9qrhAz?AzkXTeQLq3Z3p4Cdn`l9-q7d=XUnD-QGg6LP2GE38Ez$qkmd{jJ28IRU{&S36SK8e^6wU-v@e($I^LQdj2nP7-@CUBB$Ix~f);&+B!gXa$C)HCg$os)5)*hIBAb;kzQM7ZfVg`Q4VU<#d;B@T+qfY!D}_m=fian!}%*xUo>O+<h)X!d1}Jl-)=+covO{+{TIkfh6v$Ruev`ENebUnrMf=%~Hc*K_XMoqi@+TmnI!$z&qM+z1;T_C6iG&n$5ap~q1;AdV!~hZRv?!w_d7E7dd2Kh~#L|3T$|@2s4QZ!QD6JS-LT+{{mv;(7Kj01|7oB=ti4zS{1MpQQYjRA*-Xb{VxuAv(@0kE+*8+gWe$ICbB8ue)DR=f*u@0`wsKzfdWYiam$<==MIDZc&(OiAJ_}KT14lUoF#8ez0~vd`<am@D*EFd}nG3ngNbeb)scuRru6%q%-67Lo{fv#X9u~VQhV$p?795kWg{=Cq7li&}>rUy?j84ba&EDXM|hw4sgWI`q22Y7Z_DhehK@{DW8Y84a_}OK#w|O8aRh=AO5Lu$4N~~InDku<4Z>84W32+{#NTSI(O%UlbtNxP`I^5f0kmu7f0Yi0u@YR>bxaV8}82aUKjK|ST1O}0Pb)e3-2pp&y!_mYN@ksni-&<P)2^bV!VUy>J}iN6x*i(4CF7N8K-qFlK=RV5FgC*%FMtLo(9wr;ZXX!WAi3|FJVGLI}Dy6*IHf)HgBqt7)LN9*-S^Q+(lbnTB0m&Z1kWKP`hkR4MwEaxbA!|z}%E0V%#j>hQdL&vi$Qo*<5KRAMR{WK?|)gHfv*^I=Cgbe9BB+6I30--UGA|(T27S*}wxu25$7S&IF8)1><TRL=RXiF~P7gI36<9bsXt2r<j`$DZRW>McdZOq$-icVWW1T-u?UA00>*2!2e{Y1$uGDICucI(V*qzYYf%3)nP^<3x)u7UfD)jfkhtIQ=YZJ!@WLr>MwIZD<o_3_CY`icgi9S72%fnNcGI|gbn%2SPPIls8`^R@lzXCj`U73w4+A8p1hJoigi45-YEIgILT-|OzIb}dH|NV10X=}8c>#O#Qdj#Di#LM>|ZXg@cLsDqB=0RG87jHxCjI3DmpLB<4RsY6i(!sI61+0QH-^5R`yEkkVy}{U(Jpp4vz=`^)qh(1MZ6tK_fin;f9bPwltV!22>pK?ZtDnp}q1n#*E1U9vCvwASs#ywfzZz4btDJ7}G6wz`GY(qe&-(-p{z#pDT9jn$!aD+gNVTx08Z1S@*yPJ4QAWk4s(taEU&iCPl@!YkDp=YK}|q#eTfUbtdE%rZq5Ah1L#t1|&y$oY2^=3oVKpW~;=KpRmoIr48q!D6NnD?c5qwWq>)ALkBLQJmO?WeJ?LRs!;s+39jkvV+%3uz{=FBq$)N%AGVv!CXloT0v$`<+gM+0IEBFyRgucgncTNy@sI@PV$#c9E|2Sar?<X~`d7?}Ae?!#nZ>3;Tuq1nyop!=z!|LC=2ED<R+NUAoL#~T`=a$I{*)l&5i!Be^mmOa;{5t4c%=>-+0Hsp>-K~u$D=npDS>aycm)pO3vw1_M?hB_53q*vB-{@E8ItyGHE<4qQr0bQ&_xiM8B}j8!LN6%FgBn@J*WRumgg|NHOTg`4tEz<IxKHj!geAA_?dfGj}REny$uM{id3Ud{#T&rZxHBJ$_iNR54Sz+-4{4A!S^E%l_I9kR*m^=r^Mk{_nV}{>1`8#h$a`N&K=2W1<3Cs;6^hY{C50271e^QyYi&wEzs$d)ybE}z1&b)h+u@y;)zFmSlwbs0qi_1=aKV`nUz4^U5Ak^Bkx4drG$y#o)~5x=9aOV@oHIc3#+P8xRT-q2v2aL3<12C9MyG+m{<Au#au{BgG}@H9K4icCMvPj8cG+d2DvX;BbnyHD$tvoD!_sDJ95hHT!zxZ<?2JNqAH<AjuU%_cGbD@J8+vGLcQRLCaRW`Kzh$CoTb5;wR+2qN8<JxNzsaxRwBx{)zyPvTNN85_`0*`SlRGTMbpPdlb+Q*BDwi}B+USnYBRXhiC1u@EXcIDUW;&M)z*b@MMgABJuRmuz~%M#>GhG-@udqW()kwTcsIC0P5>CvsJhFv)Hnbcuf?8`7iY;jQ=AC`$W<+TSI?15@<C&p5=hY8g;Tnh$fDv(on5kGiJ^OFq*7D!@2%nI$p0r8&TVB2$NUTA=e7p#NC%T+ls7AGQLH^20R<YW&i2*TM;*?v))tp+r-aG3Vb~RcFP1_J*&KqEnr0->oF4cZmani(<Yvc(z=gI+cTUV?D|Um{t|QVVEliQq2CyXujX+`w!+nWJkN+8vRc-c2+!tImjh`$nGSu8&X7goU5)w-CKB!$=sHow@6OX$7up|ww2^rUQYvwScyiO~q2Ey(KYabc(nkKSxz@G{*xlzvh9f^q0q}S;)XI_4N^LMu|jlae-?L*n6(b5R!PwKY^`du`6=$6yh6jl}5>^iqg2J1{8Py;0Z{;;)A6lLUZ9nPRfSj`^P*TOf~rLWedZC>VtQewL4j4m~WVr_=-=dL`jR2lIAuW(7DZjB`&s5O+jFRc5rpYX|}J8h^Ywh*KWoSWr1rD3**-1LxA-H9M#vuu>9LxdeJwwJz5MVW?xX?s2YMwBbT6zo70wqLkScHvL$`Z!Z>!$FGa4qSoH#|qiV$1jz+38iaT+b8$Qi1A>va`myz0lnAK9mg!3WV7SoE@>(T`~<d#Kk`<XP50L*QR_g>Z8@Lax!5X02g409J)x9h4{?rwGwOu4+kBs<z}Q~D6fLO5hT9czZTU+!zgh!Bd!vcV?pQ~h0>14z2(JZ>F3q@TM1|gzcd<f{*@TM(63BYxPq=5Ri=wCKm}pU9r=SkHj2uZ(P9+@BVwb<&JpqJkkE~3>*2%e;J0uS!oO$u1dlkpVjc&jzu{&3fIn6q^KM;F=P+HnJ_dp_Cfd`UM(ni>S*h~_g!*CqAoD{YI9tq#@)>sI_2E9l#cxuxTG$%6mNyx>RShDm4tl~r9THVPuZy((q)U#!B(55Iqz>4=HSTgT>zF95K6N8*gGZ)SD^h(P0MXQtHY%Way+o7doG@W=F)J}dFqN;PZ@v<n9i*UKw69Hob8Pki{6OFzDa&xcf{)rHp%a0u0+c+b(bl9nG;RBCJMnR^G9?$LZxKsFO1dmjHVe;<7$f>oeA^yB6fB&xb@e;MVcKbQWN%?O(7MdtX?T5nR&vJYObcYbzj#945)K+u;lh2=LCfqdw-tP2MarmdH@EnuXjQQ^4kGhQup)oi{=YCBdN6IDF^Yh?xrSSFyPt`fYplq|h2$`u(iSlqD6w@^l!2ChrP`GlB>6fvlLk(Yep+xOs@Cp=7yF5$u=$~=SaJ<;{flu0u6!fmhAU_<z!W%x3H&d$p!(E`DC{NRNCv!p;!va)63&pkvagVuXItLq<CLcr+jp8v_IUP<$a^A~7c5=n7cg97cTs-!7IsHC-6(IIje`JAHuf%fc3~2$3@ZUCe)+L{l2x&P;Mm@w2Z;|3rQ>%|=1(t#Y-AJ4ZDf*uFwsA`d3?tD2nwF7=D-VS0yZzHS668=3`*kcfL-MmIkL5}yC@CW>rP7h@DF`;YUIc?RV&Y+++*MQh0jFL3&guiQhQ3`dVbM}&%dJGW_R%RB1HgfIGevJ;QL{c0GN=I_c%BlA2*YPVUxBK^^?8t-n<y7m9hr$6pM;zNfs;ujSgrjg`-9Wf&<#AH?|v?UhQHtE8U4Im|0s*HAc7ir*{g{ZfY{yt+iVd#ZaP`aiC7QRY|8gl9OAWe!Hvp~4eQ#F4U3iklnCo%w6NB53gq2)2E16?LNus_30f`Co1N>QOFtJRHq*e7KDHJQgaPLweNm3a$C>R+&#4-f#VM*rPnOTgkU}0}7MbTHKk4Z)94Wxnrw=6>haR`(chUEFttIe!#WW-Fd+JV{V&q^Vh2bAEI>mdvBJ$T##?jIyHT{jpqVl))@^d~R%?`=hn%YYSePY;j6_E#0#Jb-Y*q$y#P_E`m;6<O`)4GlAA<F+9J2RQ4k&R^xxFz+{<fL0lh6`PZIsh`h@v+gri4|*4nx*<E>)mLkm7)THiud$SW!W}wpgwVNv<60KNRVu8dpoY>w^ZyvH!NW}`<U40^@fzs*ODetC>i2uxJQ?=ld8HIq?1^TL1`tyG79!(IB%!2ia#0IKs9ljKVv&F%&0|<p7wIAlSRgSNWLdicruE0>b4dIZ>z#tco)85N3b+t$X~g(G;R~^Sw^jR!%B_HYe_3~5xySs+smhHQnmuGrAtm2{9tVH>DXh-B_mHdfCUP4v8vY7n~Qz`nh&nTBt-`@bks&+<jspQN!Fy%uMYj2I$q7nnCS3Ta$uM^+`QKO>A_J+J8AST9PVW=C$zj%AL_S4$aeH%J1Q|Vwyj|a@Gox0>B)u+?o}YRe03yfZIm1>oqSoE<`0#}u@(HX$=*j(@fcP{3DTqrS40JlxU6ZKwUKL4TNjV%2(FxBNoXc)zEG(WixXjI(w+K-nJ|n{G5IH86pukYD#M)qpB#pdLZ)4w?YAp`TJ)csIkpw!4A#~E1p(8cz-K@psRhx2Z>JgrWI@3O%T-WL8&;;*8I~&YKJ1^-!ahwn5gV6#FGXpr%T=qDf0uo}>gpO(^?|`_%9CtaaYp<t6@tN@+7u%jH2BUX-1b%ocqLKsA9SkvlV$+_o`w{pV7Qa8ILTweh1=Q#)h2aZSkJM9R~HmwSkiHW*Lz8lNdblbZ?1H?GE`&#)ta?HSC*4`hs3}HfW@TXXZHLvQ;(`CdzlJc@}8w3t2{ySaPi@(sh|f_g%o0_4pCgIM&vcA#1@ZB)=+1Ja4=)gyed8ymzk?sg9-Tw6jUUCq|AE`2<qx?s|^gWyMltX6K=XW;x-0w+zUA~%NSIvmt}_FYqP(rm9=C18T6&gCegijG|RY>)O(9n?Cp$Xr<Wa;;DXl#Xi8vzj08IzsxY*Tfp_Bu0i!R^O@~7qbU0DhzNE?La2Tr7%Xbpf0zDoM^c0PkV#e(uypbIWWQUA8kK-!u*)MOll~k4|&yzlz2o^9st;(H1L_cUkcC^6K$~%ALKn^R5e9;AjxJcZ~+H0OU`r(>n-G}9noX1SwtJ=<(<Tn*~!DK+%rk|h>pOBMnMD7|;l*pjyqjvBg5&@8B&AG8xO(wDEI!MGHBLwCc%<Rj_AGmsA`5Meb@4IvP;?Ilm{<Dy{LYGdLM7SkKgjuv1E@Yy$R^fup2s<QbpXhVb;`8bwj#yL~Na$f=)O7gdwSX7}bqEOGLOtRSHOVlid?i-l)e<17kwd4wOehA+!NOa>!azf1>welO!eG){9K^Q|ot)4>g{ypqBT%8vO7L1cU1aQUC<x7}I^f^^LFqm>NIzO=2*i>7bi^PKO~;$UAjkIbxIXDnaLeF&j-X(^wOa&*GZ(6ls<;XgmKFX7BIZ+!qJXXfinxHRV4GCFI#jltqB{QsJ+Ke$k41K^t%@j7z<>i#k6b2V*T#g+pMGh>{;W)pk9w+%hGZ1A$1gP}_Zk|^6pNO>O%Uc6-=M7r|AFr%@*a2N3-Pe%GeQETLdMC1zx)hIPygVDldD&XO)osP+T6xbW}#1AH>7pIR2{v<O71Bm{WOTrqj~>&I{r9&z-Isx83`ql!=ZBiFhQ93L*>wfn9N!>*n#Y;0j-sE%OGzi@~U<=OXF;?GSC)T$MMiR&uc*ySJ&ejof52wK^n22X#;v|7^l#$gC0qEKMKvTCd%)01#<1e6Pb|yzfcIsJ*$3TY6DUS;^0^1ngZ`*K}gagQGVk{3^p@_GeN+(5A7eB2FHr<>i`w8Y_c_I!72#t-iauR$O$4CefKC4Pnsyr52OZ!;U6x-KfOj52U5-?CY!)nruw+>Gc}~+!upD8q%wZ4v?uIJ`g4<QDgd`k5A-3Xn|UvkFt^m<{M%29`Ad`>Q*+7}XXhJayk=07aPK1P>h+d1)g@IN9IsCt+Iq#4Ep5zs&$!eyFqIsQVO$rt3Mvf%%+Ep>pR*k*<SD-F{KN-b@9t~Ncff6s`@+ia{^{^@bFc@0PMjQ_Cs%*o%WvdAVwcRR_Qtu6Nt}=MpY-n?4HtGsUJ*_D<YrpY=l~WFZxY|fdDIgq&+ONVM2f^zcYxHoEA_4*hkPt4H(pQj=@6I?rElbQ$(vvhe()@GCYb(=EP*MIlmVvMaPz1#Z+QHZP=>H=0}=O%+~o7|IHUQr4v{msSGc>}+Yd12i~g(;-#qM@4?~&~3I5|M#wW*<W+76Cv#SM&47~EjP!cSI>)AYOdi_14-)kFtDj%@2V%`*!k)zUnNK6qkRD6n|G-IKFFHRzhFYYeS!@(h|*geSg_eTQQG%v}wcL%Cfntem5R^KGaIh!tLZN&LWWzagRFIdU5k0YzuRNWK(3EU4k1ZqMAIq3PXCCI&QKs;teu+O<iYWjY0Y;ts>W6_#q?ot;U9YTfN+fX>i)0bo69SH6A?0s>fS1HtV?u$b!=z43t2GIF*Y=baRqXWsi|Bx@saR0aUMSEI3%_P07o7X~{=tlQcEsMnSw&1~o!+vrwV6P{S+~wU_-i1x(ZF3CW18sWsGIgb#^1)M|;76zE+!EJbL!rlr>09d=;w%uEaB!Pz&>Utqd`~iXQEFjy;U(7Db8UkIgVO+_?4##NZ$6IJf$FU7w(XO2q+-dq5mn7%CGgX<&$HYWXi8n$rD(Vya=}iSl45)A7L^k=VmWC*qOh9v%(G?T0#MMbPsA+L3V<oVCmn=ub?Fp{=D$JpZ7JmZ0+9t77Bgl+cpxIRmv#?hJzT4DtzSR(Lj>e3I;o^3O$3u?S?wj+8T^UqTwSPXwuilEhaYfAVaYL2(B2S*8T=`=U-v<Gy^%5E$9=S67+R`KvK1zE+ReZ_p<6(YZlYSYK<0qdwn3`&kO~)6pd=?qi+&~%I_F%K=O>-q$>O7T(39Ft-~5t@0t=dCOcO?Nb<R8!85(PFf_cw!a@BN-FW;HDe2OI%PO=vA_jEj=66TUls+i$*pO&RvcX$8Q4K|FGXo0g|fSQTT;cpF@S4cuijw$&ygH26j-8jrF2nqp<24{biKOpBIOg^-Q6Yj52mKqJGU3WP&#I31X=`(^o&73iiQKktw6cBAJk~m%RvF`o8MU$URpY*~>fCD+AI<*5@plrsKCnN<a6(=Eg^uv0F6)xdl389la;Wa(1JMn`$f)a2dbMRz80Y$>E-}$Ac;{O*{N_uix0Z`{LHz{jmV=2~NyWh?BMfPAX2&J5wW19Dr6c&T)8QpyEZ4XzL(^IRqQv{H{X}KT_w+==H`|@mPyZ0AoV=%pfP1ia$udPL1@u#>ocMCG4%8$o`WuMyO1lV_qk;}S)_`JCMSX}-p>|T!Zd<z*XRs!Gw0C|-Z*kf$L5P_T^?+?pys`wr(o1hiv69zvkf<3yGp^Y!-KIRYaB>@6FlJII<=_#afk>Jk20C-WDG3j=VE56QAx`*{_yR#Q*b^85jAA_jorwY3JX#zPUgT*cr+XMcVljeNO5jZZgLl->(9>o!we^R-M6%hk<L<&%oS?oT>G)QoO!UH|zDa``jV>>KRg)BxV-95Fc#pxOBF7oWz1pzz<qN^@JXb5;?fJ5|5KU1Q#U+E?a#+IQgg42}c{tzeV%yK`F%Op+9mr`<TJ<dh(D-9ng+I|U=%1z~JN^B_u*gJy^Ai}8upo8<I@v#6lVECNp-xvclZY`u|I0h_`qIW;7V1sFd>>-z2H26ss^yynXi<M{{X)M{A(nHLWG_QcL_w#$VI1tC1bRt3E(8Gd>X%U)+@@kA<C&^PeACg4WA1Qk+5;P?zbijEXh^clC@JAbA%u@(Y#3C=#UtkUa9DxqK%ES^J7sn+FM~xr+h>{y#$lH%m<}Pt&!6Cj3&zOiwLwc1B8RYotpbyi*T+&CyaL8R$Ll#fs=KPh%u-IrsAI(6OBSwg6$~P<y9Z#oq;P>rSmUysYe>H?vy}3GP--v`&4g49=EOfvVnH-`O<0N6x;$KL-laJpP(z)J=97g5t2&iO{;|+Q30sM#PfK(1p@z4OFE2J+}2N+0{#hj5Gr<57%Lo*e6(H`O_im7}&S7!ZvuR^lU_L&U6vLF))yH=N%ZZx)BgO3Ig+&gU3V-LOQG-01Xv&Y|;{u!O5fp%Wnx!l7HClZ=wapPr^Eg`2;EmhhlBt9kdfbr(|dGP*%BE?AVh`1iOD1*SuM2VrI#2e3fqFh*Vxq}qDE0l^iVtcigi&Mo&7N4`{6??yyZA@<!5;Bl-9lz8VrX&M#<apte_w<@*!p$TNNEr*jgy&7Os|J$<Gai9N+d$NQ!;K|H{HPV-oJ31al!~5J)<jS#EdJw~OyJSyHG>Y+(o@l4-W?tBiq#Z?)~Ja{GRY(r(j&QYKT8+c7nM!l+7w4`&vJWjEm}?OzsbpU!b-dTr*FmxSKpseur)YezT{MyNB*<$!f%XO&RBNROuZTI(Es#hb-rby8BI-SS(}>iNEU<9dm*V^I=BNAtRSlzOS$Y?jM*Rr@-y3I010$GL?)VYDK>6pEsdOJxM*S&v2(AcRf|O88G>Rmq*hNr51S+k2YWz*vV%whT)#2qyGo=x1aLv+G1UfQu*g1;19Y6-)$A@l)R>8g9J*NSZa?D4XV~?*JTs5&xt{>zod7X2l9?-@wbgsSel2SK9#P0aufLHC_q-49TFJhP^fjkFdQ9_J`Y$Nyr=~SB+Mw^RYB<rLNR?K7r}U$7G+%t)w@wqA0)`&N^?y2h3d5l?G&pKF7ck@fH3dU5eBQP+x9!jM2WsXD5E7^k%>5)e6k93HUOd>_v^kuG6ck~`Ze+qZE}5Bx2Aa$?`lA&A4tBXxmu_e8F$$b+b5>56FVL#eh+PGa4FvvjK!a~s0Dc*F`a-Y3aY@qJ@pmWl!)qK;wOkJ+j@&J97*S(|x4|4+WIo6FQbl@_h4E^b6bP2?AX-NAPs|h45Zbm4J#Q*Lr*Oz0^4A^eaflu{0S;5La^H6G|Fe87y=kn&J>VMc4j(j_xUBrk9b@@CPFTYqyI0U%^ORrLBNDr>hF|3CWO$oSsS-kZ4tQA>KmU9zk(d_03>1%vgo4@tZNUPXD#5N+b8%am40dC@Ct;;m_7B!rzd&>rs=091l=;W!UCq`~tLKtItR<jaf(2J!7mO!oYNK2ybQBKUoI=3Uq{z3<?v4sAYkuQAWSU`?dvMl^q&MR34=w1?)mhmmHuHxNWg1Z6QF>KpHE<7axZdy3#_hA)Qx3QyyePbG2XPrGjW1@Nl{(}EM$o{L)mqw+w&+^7rNw26H^z%GFi27wh{-o9QisKUH$O^g43KKq1Us<ucfm381xy%DIk^<H->%L8DPDRXV|*ykZ)Gi!@YTuR8h`r68UhBa;aQec%=sNtUU0k(YmmqVqRQf@>C2_5C2Jt#2=cXL$Kff>20|*EX-Q?XOyFXujdnUJ^Z$=m|3SC5Fe7A=1kP#=Jwb0h-GC=DI?X+Ggw%Nm^W^Ad<sUesKb`_$NfXDS7CR?PeUEkmhKt{<o&@Lu?rH-N+)MaVolxf>YE>}%SSshCFS{e6k?`?#t|(Slo0X{~PdK3S34)SHZW@j(ZL$chS(<kV2yC)e7HS22k<=uf?$RT42)j!t5m-^zFlyLoy(FoNr{tG`g8s0F%1}YuYZ_){nNfr;_k}%_!3*xCe<qGifJAh8FqX|#^8iyOpD*J-6f>XbmhDdbL~hN7M+o-}8vI*ln1iJV!1I<^!G%V<La6+op~CDnMu1#Xuz%{+s+9@85@mELceQ>&VW1Wx`0dgciNdSg#Cig)bcptH27aj~PHt=b2CcXRy(3#wUoVi+U!cmZUy!rrsPddG{NG3B4VT7ctFOJdZ}JrBoJ6+sL2Ln5`~CR+LAVaaofAU9oBK>V<_HD^z#*zIcCxLJ_j6{ESS=b^jd2CS(wBS#jGYy0iNk)GVHr`AAL0G8MH}uca|K?teafktl6ENmpyiqh9-35ni<BW`A;hMK+=Fy!M!@GvYs^$F$yN7k2?K41<ZH8SXKG(1)DAB08}n3?jm?Ebf=iv0>CEdu_1TL{-;*;?o0bt5v$!&p)ibnooKmTgQb<7~aDHwb1|^#e*+Bg7A{0i>s2w=<3WmwkG3}s0ez*v+svgO(ACSf?e>Je~?qsyYH+e_}mr+t;bdXD>$T>0IrkG$W2){}KU2T(#5qxS2M8l#EdRDPPC!{HgZN@H}YeJgq6vOEyCXg2z**w<se;Z^2jnB!4jUWC8fd^@^@lC%0{i*Vgi2*Pp9t0kfj%p7@oTX?VR6N%u8YcvzhA`nRb$umjJi(kc@nW(S2`25yNS>s*E<C9tWn7T5mR(6kP0|Sz6rT|zDxR3P*4a?Sf3(TdIBQyU2Jc9{osocxWcovbUeRxnwjZ{BSH16W`*^^P?zF2i)}jC!eQJPXu0ep%AGMfUbETxy=B2@<5OA990`ah{zOMvz?z7~WEnzlHmqVhiVfF^JdzWEba%Y0|c(M2cba2DS%{sH>ka&+8Sv`lIoYt*cIoEekB>{Fvn5qgG`J@2B3Oufcl8Djmz0qjpGy!E;k(Kj|;V?s>iycJ=Fw~kH5ALZZHA34TErh+m1>x4WQ~QIHh~R`cY<y*AEI=nZ&PF{-ANZ8)G4G(HdC8D6`qWfeiSOcwF+)i=wchIOgs~C(zf%M^p73$ZlL-3z-gQ~GQQ$tsVd8&2XIO$mN1}lEax;K~p<v2&m3VG#EBCz8@I-Fquz2ds>B#$CWV=!|!+he1e23`}*N2hz{cdCzZ}*{gELDP`uAArtJoj?`p4N!xXf?LeQ7r9FG_}Ohz-Tm2u4R1>XaG@xJ2jOGPs|fe9LQ&3T7&+DlGM;H(7}{9TQY@GY(Qg%!Vg${dWi&+M^QS5<znNB9EwleL@n|Yd?I7s#{4FU^Pc8G+}OMY*z^j<YsQe4B;#Cg;?4zEx6}!p(E6pBM$CZbtJ(|hoBsHej#oBi4wDrrQ6u%m>si^1mcu3?oRMSD*h)aQUX3@Up|1JHMP<Po;L3orf45U=3CPWCIWr#A=MY0(!P6TeAb?^Jt8CJbF<7f$d?J7lDHfneO{tWpTg`!HH>O9W9=cd|mG5D_JPt{WG&13IPlGy3<^5AjjTuZ?TZNAzQtde<8f4%pj~F&lM(S5#E~3N9&~q;NgsvZC#x<1?N-2WT5e*DXw$+3BRsTr1n<SZ{{scx*)}ZS9fG(kA?JTn%W&zpPe=~jT4QCrj0HK?n?>NpvATSevPD0@_jfMb|jyFNJ<p@=aoeRDk)shy97W{Ey2|<Fn7|#-Oz?=f>on_rCP~WWmGy<bW>i!12&OYT&my$j3(Uv@Y=j3^u2T~q$_XBPNE8I!saz<nOnoN_*i*zKw7aaxF075>ICzvpA-aPH&uVZ8q<}m3Yj}@27A@z(DuZ3Kv?Cf7lB)8@%?@3L3X@q0(c()He8oj2UJOa^yJY}Yq+?b$MGC7{kfFg}?1|dWL0RbzoR$Sl8ZEXQ>201|KUk{;?UrhAWYkSbeS|cfilJLTIL5BtjP=Z%`^QO=NAyjx=2yQXbkqFIARbtY*|0GP|dYz-sjh!;@kQHb%ed+)WtLhCPcG6{5j9Vlmseo63fbQWpt(9(`5#j+1*?4c(i)HlAN{HBlWdhI&65UPioA-%^ag<-CrovdtMX?EPNk+&s7{hJIjCKMS?K9yqQCWwAc0xw6C$V*RnQ>;mZ?fXs_<GGPF<CXvRH03U!B}wL2hh*_TIjMqe$XT81Jtqy0t8>yqq)Hk>C;64x_ZvFw_Xy_DtI$CVbTJ7n#PmTr6eA|2XVqV$b1rO@OO!K5B7$A648Q~NlN2s)5>jTHy~`y<*j<5i#U)Km-+{x3t~QINGWosRQ{l|xQ%*!^;iz?ZFZT<1%@+K(X%_dYoT=FPqMw95gE53LJiY3pl-~$-R#IRg+eDVA%gN5fwngvPx3q2lV{Hp*FTsQ<DtU|T!c^X`8g!iAhz$&s&_5?Sm@vl(1Mmfp!=|eSjCF0ZxM3FEgD5#$m1la#TYH%=tu3|ai1B{jbMAUmBcILzt#h@S`U|6B$_9XmNEY!%il<mwZoEuCHui^^4F;5jgHJak%pm;Py$Ui1)RrJ@duy=WRZ{~2YxKj-vv#id?C|LL6ktq_fn0z3==$PuPA2u9}&#iUZ5!U&xjX&-(K;<$MJ#Je>Y{ZNPNr}-EK$hWNdj=mcSqaoxY}bEn+6G1X^<&>2)l>CMu3-y){o`w|f5rxJ_m`i~7pz`ia4<^7=nE=Gwz0?w+zeSLYhx5Oy^7M1=RON#|5OM5Ugob+ES7#8LMJt75l@Kk!v5Atm2X4rY!md3RQikk?}Mm>rPaV9_eMgx|kWgN8VVsgT*Y0Qv9On$sKzXagC@M?l3jjdmY#-m2qTIMhL6f`r0K+eBKn(TL@MOPY=iu<S7T({i|Nk`0@({!us$lxKKezhod6poLKnld`c_2sG6-r2+YqI2`{0knlZ8r&wm#^pHx>%oZ_+Rnr1(VS)oFgHh{;*}K>J;u8q(QQxK+n{NJ$G&_}aa$-lx(LPz<JTh4b&cK(0bXO8^x|ojJI3pZ=!!Y^(ziGg><B+cM(3M_&f`G$GK&>&|2rpuYTkgA1ZeaoGQ*Aiit>I4X?edXt*S|0s<TUu?m_69RiA6BrK`R+%I(#RO-LtiO=Cmh`N}O;6x=}SeN8nDVrUP)ZVT$;|FLwI@NI0m$!P5u?1Dnv&kU+$Wh;}I9e>AE#vZ#$rS6y+!&!vi@N-1SZDMd!P)86j35Ff@E8=fJAfdk<Kz5|URU~3wj@oV*)Du@kk)qC+tktv#(Aegl=NmV9dV>enx1B^-8_-Ss;Xu@U&8BA-cW+WMOsvC@LW-uv4jzS{B&T9HxGlL2VpA3jG=TeTcP~4_yqAC{kF!JrNT9~)VLM6@3X{m&0M5x&IZL{E1WxTaAo-tKTifK4DBg5+Aicz0=(GKQ<&eT|s&d@j%?^@$%G%T1mS?G*;j7>jOSEL#8ply&QC!}#qFf3qTtr{8{QHEOSn?~kMK=|=*+~<wCY>iF*gZn+MzJAHk^W~Z9RyhZZq!-(H2U8Hn`T4R@-LgsM*vZC(=*-F|N^1=;K71nPXLit#X7I#fhvVlE-Kr7_J#N_Q5H{Jd9bEaG?B<er`|ZmXVK?4(@0*OSefd3f26=Yb+H?}jXrK#H)sU0iC54(DuanXHLFb~oe`ooiLtS?mW!#Od@+EZ69xL#^bkJRDgs<UyyON@Uh7f#q`Oh2mNx1L1fA=7}HvH$@c|!>cii?Iuv+&?@ARdsCjCOB5Y*PX?i%F(6DFdUk76*r>gGX!9yeBL9#btIVpOYBe(uM&94k$yY#4;m3$}pb>7#|iS(9lq|urfGe!h}o0M8^|_=A0ieb6zqOB8Yr=z`>9_5Sb7Rf)i<GR+)&MQ#liR$5r&nIY_yWdO@(@fo#)O4IDJcV3EOgVXPHD>av8ApY$$vr1>6ivj?WRdHX-Q5cg~z+rM^ijI9<ggvF|J_aBUO9pPu+x$~FV_s$yXjwHVi`M2fq|GQ=5wmmhL(7xDoGMRWLl3=0##rNE?b1SvgjUni=`OW=r?U9$g@rL$a8^-wHzVx?nx%ng1ZI<i4M?4=<LVcD|zn^={{`j%8^!M>Sx!rGhKP$PNdPf&^+qr88--9nByT5l{-<M&2XXvjhng4lYkM7>aD4l~0*+DsyxgccT_ut<8Ir;G4KIh=GyUY0eX_QfZ_gmNA+Uw6jcE<|iLudB*;IebM&`EZTlq<KzmK}fFV{W&;x(*?Xx)8Q2QGXa=_x5|p@$!^Rj^6Ka?}j^E(Fbejb+{1X<`>s{yY)+sZRgGqNn%1aKg*8JEn7<P!GGS(uH(WvlBvw8)0z}wija6FoiLp+oiq_9GF>)6oVoGzRvh9YHN=}DB1iGCj#e;c&kU&6*bEW*kbnYnt9hA5G!mDGMp;f3XcGYfRU?~`&7^PuP1VRo#|8vQCyB|Q+5dJsDA%#amiF7(Ic7{-wnC-=Sz=PMe%)tl(jcA7o<J_MW6!00jKR3iayL;IILMG+l<TDB7<@PZyN)zs8nM^#?RLZmArdi_xns@_kvXGipJlSNa>Xc-DY6C_s@fZub+8QxcWE`C$^<sSCI>(O(~v4hW}*R-0GNxAQ4bD_q?`;E1rSWf=0l?&m<*DBTs{;?7!W0)zz9M(8yLX`4=2;H4uWt%BP5l~a~_(?B~rO~a5fSoNWcK&;lOxQKp~h-#e!oyJbYj_n2!oPDi%B(3Km$vVS;sVHFPSVPsIbTUmI>g1keQ&Pypcr1jN%ZqN!9aP>3c2D1!kqm}^63qw$IdM`O7z6*R6($E80!5!xrl4~*wKK$nk{9Sw|RMmQ84ciAtrW}}(#-eH5q1CB(6gp+CcAu{3tseCjZ6%Pdo9M8scT`-_abA)gzJTf2}PN#x|3dj}ChJu9!2ogm_NX4TAri0|QTj??%jfMsE;UTGbc<}fT>2NF`6^;j{LS^IGR4$y8AQ}(O#>E2~sdQu}U^*EO4{|o#e@6ub<Dm)hWI7ig6(kxB5RC-_NvADCOL{6D@4?dDoWY2&tH5}4CQ_3W1S-J?90i5MI7~<s6qDqdgGf;chiG+ZRM)_6uVV*ztGda#^&U&mriMr$;-ac6@udKB)a|E^Wpw16b>jZ?^}>xkaT)@+%l=hL&K9oLMIlSc24t~lM1P6P!EkH8#st6!n|Xa<uR7NXUwP%**5}LIPex0+x9a}9BQllLSM9!QnO%gd^07`>VYI;dgx`A_IbssM(J?GSWTY}=X#tJM|4GT{%BnMyiq6&Kz+Bji;J)pCu{8|rCE2WUQ}MW01|$qPpqrs{T;Bfv=&cVwM*rS}suc^DC9{82;3pECiw`z8r*lbO*iJE~SUW@-?)pw7&{3{j=lk)wlB5STZ^R~V_hDNXh`S4LyR7=&CFF&^&tG42dq`(OH9BWkC_$41Ob{`RNvpTcbqV3zDXCXTH!zRe5dM4BeJxP*k%i#1?)SPgR4JjdrSIJ8-rP_jRUlbN79<XmBwaAkZS}|c{Bh~4s#h`iUZqBd-quCEFw!VowvOZq>9CD79aW7+W723g5sO?DRZt6!&?IPZ;GP54KqIPQW~g8R!h}Ece^5bDF);x_LOCcJ#{N_!Xc+mo*c3U*y%ChF^>5rZanr{br5SLkM@>})QM<jn8SxQJSrq+2ZZDbHtKOd;F4{b9|C&dq+qOlf{^YXv4}$Eaq4}|0Lm1b&hfx2uH&4WrZ9LLPk@@3VVD!#$yg(v#hwsS;j>1hiXkoMibj$n=Ztw2pnD@ayKl^vj)#Fi*MWVBV2M>~_GhrV%*z}e`B)u-iuWwVKu*|k7i!h|mT#0=Y?&rgvKaoz=IVTEjsSxVFO~|#G{$Jb>_5~IW&P18TL=j0dvY1oV0^{;9k0+$jWU|VPram(^Q99G<rBh)EzCx{>NST#B#h5cTG3z2?FRQqrs#G$6>2^wN8Hay+LAiFXDK>RfMovazT2qI9w`i(VgyNZWS`kz=F_4b(4|XmbYR<~Up`K*gaM4sOziUlvj!epkI`~wwr?86=*BZ|>-NR)ROvE&zoQ+nKq8^<Q4^C87QC6|Kc|4OzMr)qyF{MpPt2`c0W1BWnlST0vF*)t0Dy$QZ?pD#7m&$Za5uJzGkSW4(IaSd_MH?XIh5oeRLMa?dCZ`e<N7JF3iLy2&x?v#8q+*3Mdg<2ML>*C@J1Y%2$D+?^>P(fc8M-DsMVKji={zQozF^=`Qx#1W2e!&hYFdcjw-@S}Gc&3Yn=Y!8Wg_Nj9{Le6)o?PLi@q}ULU%6zxfmrc^e5%NbdDZZYKQpX<6ZuKG4`*NZymqgiRa$COR(!?Jl8vCiDKeCe6SSl+Y;U$dw;^6Q~dka5M06~X!43t2*0;+)VgrAnlM^twvKXUh{Gz=1EaMN4#pHYd=El~D<f~oj6w+TfCN8Tddv6N7RH!C;sOkk>x&)X^MB9-+AbeM?&#oa40pRFzsHf=w+#O^*F3K%#`cX$D#1<~Pa+MKWI8O=>liM(^yc;v>FdgF{4T0%2fZY;j@QFBZ}Z(!ppR$9qfYfBJ`_k1Hb_zh28jzMBn+esl#5to=Qg-83tXPmAp#U<#z;syQq;k?q~FTlj9^Yu>?1{n&IH56x}^YxStcmFLPm*-brb9o+!Y)hHp&P^;X=eJYy?NU554|Et<6Tph)Ly0>P!ZLnKrFOXds#2RrcOYW-&ul)6oFqLsUt2udT-w<Dl-{U1Bc6$;FnzAizOFdLTt0iU0v1K7zymopgW~qpH9JRLNim&h1AB{`fVPnKPq_sEzyiL~5e{5XylLOjrQg8!+Y~#Vq!$3Bq#Vz`4Ctkpd>@ic~2`Y(r-;R+6!8Q0$_OXd4m3z%U@H6?T!}DlAN}n79x!fXl(>a&EyHEHps_1q~D+AasJ^0)!V0$YiFHlM-`MwNfHEwxXHYxCooWVeBuPAMb|q4HAwNdL<eF_}%7f@%4kPGynadPT1#e%l{8yvwVc=UNeny<zLua<eeAxeEl`=w#PO)k+|SKsX(eANodDkl`H`vTnIf>?49mcc{rvrzI~PdB%ZA3rww}aWhhtWK2|5Wbp-n{ImsuZV;5PSQ|~NQZgjV+{FceVeQu3u>WY^V@>_;fKpGkuiEGl5&PBDu&V5zKeY>;YIDvNRIzdLqgj{7jUW4WKmZ4{Lqr82{nC`;(Eq2yt*#ILp*&vI)`&Ri|AMAu&Xc#yq8nH?F#t>3AHo-3-z&b5rj;TqE)QXraxmDe$vN@+nlB}t^xLA>&xh~VmW~ybQVJHY@;$RqA401<qb2I@#-PG1}gTXdeBy}XN4qF1FKKzpC`cXEQIM*dt=rSn~4^gp9Oqr^UIk7`m$j>U75*tFRaV_}@BYbgpFOPKY?LOzZ@x-8^f`thQ86+-HKxmQ6u!*=DWLymzXh)r1Z1v)&IJG7hGbEBA#bT2|Ks@{qu@7@vu!*<Q46JR>m2H@n<M!J&Qxr*(;|>W+PRgZfbyRhuVc*tGNvc|k#pd;nQAp&tNacn46bb*|If5HMjgb=RhQ;KzDt?=&I7R;zxfIGbw;VIK%KZN5KUWE5v@MC_j)R>feJK=4xtQ~c6ocsMOmm``?h3hC*@*r7O#M`!3wGfqYUCmriBO}%ZC%-HBzLJ~u)32hHv>bOfCvfzfRYLe{m>siOjh+F;>E@iW1iKdxp3CSg<=>)PBp5UmZj+mZS;!XKL=m7YZsxr?fCs2n;A;?yHQtvnYFXRm>vu*^q|TGN`XWPOA=!wB$FcFZhNgmVG(6!m=?1x?RYNE#Nl)#sZ#~{*tEWO1g%Fgr`{M`K;3jCbQ79V**B<c(g~Zeogm(#=_OO5k-0z}7bJ*GQ4%DGnDc*2WU=h>MlZYh>+f~eP%?XnMs8<^1R~peBhy5aiCcDj&CR4tY-a{D1Jx*`yzw;hwsph=d3(ImB#9_YO;u&O*p5~vRcXIx>TRXmErNuEZ53amfY@3jBU6iLZykKNn3+xbZGuG1G8THo(Xa_)PWE(FLp0o0rEW#+#hrd5Moo-Gn40-`Qk|A^fH3k{7F(=&Jda-lvp^YJHNdbgNI*K$T=aN+v_h3)x{aN~b&k?E{upegF|re=G`RS+5&-}J0Fyuf7#=1R3B>VeG@2z@n&}7hp-9t95Jl8TDI!iG6$LZSFrdH)0RW5ug9HF$2n4lyy&45!Dr$uUVONge&t4HuxMzs9#zrgkx$B@eOxWK9vJ;{`mYum~p3(x6FY#&r@p?sE!EL9+0%o)_Usg2bgd%>w1>bheFdBbP7Y{wBJ%v>xi|~JW@J*7|s}YV(G_VxuC*h10-uVibgdJ^NY|OPz3EJ4A$I(tG{cTm-uHQ=dmhg#F;{MQD=Le24;!^3RFIHQex*sq>610L7P2p3Lew$)8bR0QSrL73?BO`Lcaqg)xRgt~?9|5bvbNiV#aO4e(`u!F2iX;UmEuMH7=%=`_c<azGGlY``Nd93M03^I(4Bw}CgP#0>ly(}WUn|_gY6s|>X6ZvlF|gjVvJ#d*$C<QVSJa@rtTYv~8sI#NJgr-X4(k0Pd!i;)^~7T6b)Mq=^8}NVC)T|b_Ika3oi|I(qS7`^J0Tfv=&}8KC2i1c)O74BFMIL}fy3iXoo%%xcFbx4G&bv&4ZEwogdRJ)84O!nlOj$j2C+e5Ns=`0;-%-1lSG+Lt>n1J*;L>g6Zp);Pj$We<;h!7YYS^E=;c7MIOYs3;BE)ddmv?}5VUa@k-CDeAL|Km)V1d1L7HUm`UydH678PFWzq~NO8VA!sE%Sh#?NSOh=BX^BO!v$U@BSmUX2y5`4$nND+T{eKz2FIos4J>hXp>b4eG|K2Hk|KDqRJj;;o80(6+?Wp1=-GyW$w*^F%7PO;Q?1`_1IrMPWUgXJ2U)oNpx(Ws!ua*Lq@@&pE9c9CIBGR2fgY!w2rA!8{k72>|c6R;=Ob2W(=eKavV55d|TsZniMpyjf0h4HeV-jI9T>uS~h86sj=Xgp`Wl%F{p@5_UudR#7!zKnJ9dkEBpV(i#->+oZiCz1|t~O@1HBxtZr;bSNl=|6~ji#VXBEhc3cy$^1l~!ZFyewc7}LuafMe{NUZe3lKs^P{cKvtJ7;mZ_gP&O1Y7Orv~7%yKE}_-%18-W1z}Fl$IsS!j3I?tPf-4Z_;h8#mSYT-ZqHv8zX2>T)xZYDCQ{OVc+&CuUd%?-l4U;cB(My5RxP9h+2nY-M<HU^hn7lyrwzfTdQYgL-!P80ulZ8Rt0(^fkhXP<m(HitSmrvzRVVC9c~g8nBbCerMa3VL&jSPv<k4QX%9N6CcGJ(kJ|8#c+Pk)>X_rxHeWnSm*YsnFG<qnC<EifQuQm_k`yB6=q@8O+sRde>~L{635tlMrbz3{Adu8RZAjINj`9yCF@fbjs8mc63}7-y;=ufXH)Q(3^048Gt)t<;{9a)#jGgVv(71cupA_{YztvdAx}=~`aQOBrnrGxbpy!TuaniB0qzJHDuxe*`djHgjM;Gr1loDoL0nh>tF^!PDry`PCP!ZYYiG_!IjFv!otVZ*ZCm9IIwodDVfPr<RSV`&p?Q(EUG;<JBT^u!m$uX+UGz`o|oGlmK+=2@j#-n*zXLUYw<el2WC6-+kF)1akMPi`9#)z`U-=4X)zXt<wEC@2^*2#PCIhN7tq1@0G?d$7Ja5u7@-UUZ{fkij2JK2H_tc$LFj>2PEnDNE{-fn3fZnW_1x^m=fcwY=-yyM<)?8}nLU)y>8X!3#3X{$G4v+`_Z#bGr!9Y5(G1GnI<kb6_K)hrv60z7pH=x1&>9&sL}A&RVBWjHxWXZi~6kd}-3e27!fOpp<(m;Wf}p2=wk6#n;r@gsK!kQ?(#R9t~4K_A;RVkwx73~#OPImHHyQ?*Fv=_!D(*U_N;oY4v<5lJ2=E~eRQsyjUUoP15|6r6*BUDN7PXMC{7J+2`2$@z^>a6K+pcX+9%9v6jj9^eI)Q%cMD^*au>mf>&7U9V~OY)2vLmLM9%$OMGi)?gr;QqEN5_P*z8yg>u1=Sbu=G@n?)&RIYh7D~^4wmwszD&)mZP4V44h?l~}L`CSrpV-q0jx(Jzf0iet+`Y(V621V5Iua327l8E2QOa8s%F>(r#V8DMOF^aZ;O*wMmtReFX>mq-j-4s&qMM#3c=PPzXBl*Vo}TT@Of6)AuUFT=<!vIDAUgNQmuNj7qjtH$49Dz>Byj0pHs3?vA{*5_pBp$3y9D&t$#0=Ma1pQoH;p?S2_&~K*TUj0lJ6DbGd4?&2g{^ZBxOh@l_P|AOsc|marF~od2khSLgQhAO)5+7Qwo%OLdI9e7h+V*L1D}}VKU;6$h5Q~T82<@!e1z4k|sYWd|+tuEkcndNp{PCy#w3k87OVNz4BGwg?K9QD`28h*ugam<r;|x)SC;X{=;2nA#`&@edZLHZeGpjFCer?!#%$#sob7%q_#C@uD46d1LW0itbm9XO7S!UyXc9}GRlm$%lFdhJNBZHgQab^kusC|jNu=Xvwcn{dR<quzD)qGZXbG6Y9v>yCJ6Dv@VdGF^a2Y)!c~$t+NA<347pmm+OH4YTKPdh^le%TiE*}51*#9M#9I_<Bi=&6jn<s%pBOa!3X~<pK{Rg2rk}GrL7NyTD@P7X$zIt6f^sX;SPok@J(HJBl>tIh9CmI<W7WI7icw>Tg;xECh_5s&W?WrNS`6jDjIs3(cR@TigU@gVPGBZuv8_NF!eCx@p$FI<d(N5M#X<Kfv!?yMbE}&#H2PuO%+(AnTUEzQ#q~fyUWEOfXLM9UrwOk^!EUvY@?)*khRW=18y%jr5-wSAQHH~8gh4XOKsd&S1+yfi7P~KhW36e5%tNh`dDUoBDAR~VprVgLTi8Eym)Qz2RGP7^m(%os=PflVS7Zr6s-4r59dVda`0H6{DFw1=dJEVN=N`nYe(1Oisb$6(GqXJ*IC)CZZT^^0zlPlmkgdzo6Tu^qw9+q^9J{-^8B&ENb6;UAa!y%5P2(x^w*;tK<dv^%cld(}4Y$jmZVuchZ?-6wcovj*(5+Uc8ovAwF@Y7U3I1E1+CH5)K>_VZgmKiTLt*V@yGw+)@BVFPQ`k#!vo@pyv4HIL#J7kV<Q5cS3Jj_iXYcIefO<~Qy!Q^O7r4^mi_6O#B+u`PfVnAdJ95!Yb|fYo8;*}zhpgr7<I!Ujt&Rgc{1j!x&C)uj<$)R2l+S(LWErUEJb+zANVSsgFZacxt`fucf6kIL#Wy*}puox*h7Kkf<O$;?2<RMmY}h?umVm^RObrSgQB?v;a@sM*-Ck<P!#G}Uk+&bj*C0hlJw4B?zT8_T+Cro1#eBJBJ-}Mw9(=_*3zNQ8;G#FvUNgBz%3`%%E?{-~%uv3=7eVksF;LN6BIp~|-+CLqDvbite|6X1bd!){{HmZ0-(sgwK_bgOrOo3$Fw<VTA-N555ris7kCBHHa0lok!EO8n3)VlG__@?Leijy#Asm^$`k{ge+EG3T+_M=2mdZx3n)iY+e`y}Z7l~%xgB|yM66bIE3v`2V2@E?_JA^IX<aJ5kH~g;Vjk8nI&Taj+S&GlF&wNmIKN@v3D>tKYm-?zq9m?FY^t}vQxH0m<)2R8c3poO}xqfYL;kv!tte#*I*ugHoPPStCB(sJ0TzZL>n5nTrSU7(#@tRdXa`f1U&{3e{+H}B<G~|#|`F}ci_{?qi1u`CWodUhi+=Ww7BMYpZ-0=sKK=sYoam$%MQP$eS(<fb6XIOfq@~k5NhbVY-uN7i?scrp=N^}3qXUlYoEeR0?$&$HT&&aeNKFY9vcdKV_TWI^&>GR`UDMxhCLreka;Ga5n#j#->v=F(utzhJROfpS*k%H-Llq@@ZlMv{6s5@c+&NK*krZEAsF~U%q4CYjP;L4;6y(a8j$H50{yO?nWjR%g<%M>XR?pN?Zv%YdkF5IZNzV8E&7S7K?Y#AAR4niRvl4PWOBPDAsbaf)Hq)<;WuO*~R5{}ACz!&8;;tDq23=C@oM{8hAzq}6UDP5~cQ9gb}X3$cT{Zr375M*@YNNPIrV^3~QbUNik!XW4{u4(m-DX(?6S#$nC;q@1sPArYe+Bzj+$PP|lI<4+5PDSRavZ3koM2rZXMfVS8U+7ZpO8B~kx`w0h29nLCRQN<)O+lT6BnpiXp3E~f@R2#au9@B_T85SIls&oW2OtgHW+$B*l4i89&ikHGe-^@vZ7S@`e+EZ(M2KTUD8?MGXZm&3xe@OWNbqcLzRSN1C8avx^WUnvN-#XRU6XwgFn|v|n92nl{2IfZxRS?=t*w3<C<q!8;apF#2_qya#X8*in#A<V{3MtRt7Z+-JS${^6b4;^I@2-fdXd`EF^C3OwodU(*ZG1M%nh(YD1sxuO63qUBnK2!wR<(~a~~dIP}GyG@7yUHwly{~x@23{m0e3w|Cg3DmTre`8~w^uIo<V4%dwV4P~{%31q^+Jn&_k$QM9k<GgSJNAww;}N$M@&BClxAHNc3~$q!*ylc%1WctW&W<jFU5KN~gF24PomI}_aQ+;iEVO+`V)bxGH{z`F@rGO$%?2PZ`UAftH-PlMGq9=vU5Fs55lda&K$N;<TY_SYBS+I)A4A&5xVqLws_PfGzVy#*4c6<rci>wCuOau_UXHIf)jcZ$^RV|+UiIYpqxx!biRDuO#2dD#FAdVD`p*|6aGhL=PGIFXgJ$@}l4{Lsa=CP8`H*U-GfqUivFq10~fk6I$P;=7*f_nUtwwv-xppK4~u*m_{Ahe~`L06>eLV`375jfv59x?_td<H1C!xoF_+IVpn{)0B@ZWyPdXbdk}mi!tA_`IgtCibDaGXJ@S$;?Azgb$=D}9#iS@&egkJ>G68YP1Fqi+iS{7&>(|uP0R6F2s_eae=v+d!bN&)S8;DBAC!F5Gv(hTrEGvE)G5H*AS!rbvq=tm8l4iXj2vZ~tonnl>?{Rw1QZtJd<t7TJ}O`45QC9Iuk2|5f#h3_AN+6XgD&~q+YhWJM5k+!F~NerYy!mwzLh$#x?N}tT$<S+#a}Fovv6yNb^(h_8|K|$9V^PpNXE?N@;hAXkvSD(*+$d5v&tOhb{~6SsCTb8VJr$&G;DTh_V>j%oDTSfFaXHSP3Z$BVr;WbU%m5{iePNj?E97YjWemZb6#q$RHoLb1D)H^Ypvaxv+j`jG|Qa`m!<I*&^maD(Q_`Omp#X=>{<->8_1P6Ya@>$&*5P_+Y!s>0~q}0D5(UQpGuS?$=RDt9LX$IGowK(TThsIoVV+8Sv@9mvJL0QEktw7MbD40x~$$Ej)xj?^esiX4?|`6f*t_FF7>E?G7?HCkvGkxAyUcE!1%Yv=?5H;ZR~-83?DkHAxr@eVZThN!WHnV20L0mp3hr-FdEJhNOQze(-k)Apyb#p%63O6W@FXI!-e6PokVD8MtB%~Xc>J=#!e@ck)!?E$Y7eTn&e%HqgHFOG3i{t>ORynS3`XU380GPlBM<drC~SrBhlcAG>cFhmSrq1-2U+^UI@tCiMf-e(rkeBP6=UA;E7LMMwIFI4;x9|<H6yQIFvWA4d#bPjt%pd1W%0!j$|FOS&`n8AoHyBkwg1;;VJl*973zZr~}7~;79#UksE3>7vqo`8>=(EDo3;YusgC0e-31_9ZF|tRkIRy{!*^ri-{%0CW9WNUj|YF>^KL7X!ZPe1R??knwsy>atQ=0ye!bzcI8w{ynvm|+dtCXNCqxo>@YklRux$o%cbEN&h#M*??vEuA)J}B>}$jRqqNsGjo?9K?5lakXMUmCVHw#n(}aiTdQ2>RttK$Cdw)&*AkY9&b-Q8jc&;hkP^$G$$)*wlJqg!#S6D({mUs!cSnh|*N>;<Os4x2!L@7@eU1L-OWw}f!9SH$Or{Gll$`Z}?+cnsia?a2U1FF&a9hAng63!yHxe2aPjVlyd8uJi=qKX^_WFFQ%y+#{fHg+jUmGD1vnw`U=#2*m&=9(bloxm`~I0nreOF3w1sI^~@6pg9hE6_FQSP<Jp)#Oz!&VU%%p(wQ6<p+sKP|2p(zo)QpMW@2(+e!jFaQc#2NaX_%FWpZ7`E!=AKI_4ys2No1Ytd{vs#WkKeM^^QLUB)1YI*stc{$#6GGC@7xt9&l%&K(tn&IYpB-0{~rFAkAorCw-1(Mx#<lFBM%;zP^fhg3$qV&uLvnfrw%PnMwG5hP*-NQ#!oLeSKjY+`)M-DdX78;S`$c-&D7G+2wt7@Uu5)Jm{YDulyuiZO%sd{#4!=yo!{+%z0R0R@7A-ZGE_Jmu}s?u?$?o~5a)Me}>V*v9|$klwh7SC(u7uSUw!%ng4?Kl$D8p>OjsBslSk3nq;9YrV3$2TYTV$S7bF}(6>$^x5(kmWyHL2jcDN7qRc0R6_r1<kTTXCWDRLQh58H`B#z7qQ2fwH6%fGU{JSX6k<=f^#i__?l$P)f*KgtTO6Wgq-r&4I-Kfx@HcIe-iTP)sKh2=)Sd$oNc4FxfRqKfT#CEjR1GHJeY!wo~J`lG}CIraB`pxT#!eZp_)oEvQ7TL_pF+9i0l7<)^XOmw+yrHFB(O>kjvAA<sAh`;8(q4w0*SnW}vm?^A^G`{3Sx=h#%%MplO7_`?fnXltsv9G+TI@zWEpFv(+66)0me$HPUkO1(Em5H2>j&-oYDoWoe;8&3~t3md!<xqVF9k+E*Ks*M^>uF~iVbA-o=;bKR8KfSh*`uyUK2P+F9XR{G<oHF~8-1(kVXvRY}D1&ol_O1n)2fHzzAp@^&aI-*3W?m*Yh)J?XY8a3NY%9Q7aZ)*9076^ywNp~syVAS_C$tjUGxzBZKDu)(AR-t7H&Xgx3<ncgt3v$Q<E_cmfoTA8Am57|94P8>l-EcmG!IFWP3L&VYCEXSk`mUy>6F00r-d)j+D>j&yKSJZ49qn@LbaqxYL>-M!-04$GJrR>4cI)m@5A)q`#A4)#F<(t5=m=(1=_-YrNpqQNkAY53%U#+Vx2{aXQUC%|K(rng3?o1uV+xwD$vT~>I4YsS&ANq(7Ipas_Zz*rLK3x6OlFkTx3z=R_ym55?P}G%N>Bl&4rOb2xMEe*`*ECRaMW;hz;op$i?>Iu_JoSL;(!P=&l_)fF^W>4&j97%`abH&Cto9KA@t0OxE}(~Mg;d?hQO{g#4>{D(66-A`azrn&2#YyZ4sVnkI$-F=S0J4&_G!7Fv?_+1e2D~NGIH4SG<2fk;v<rKwg!INmrIAR|uU6MXJX0z3FdgGdyF6dsZ{J1*p${O=u3xW+{Dk%fi2<nzN&k3J`M|B0Qj)Dy~UxZ(B~=VMy)Mo|iqR_D(jSb0(x<uyv+i!C7;1KG>AdAf;_Ro+%H~=rLpF-a}fBnR5KBUqu4mEydV~bQ#{_T+{1c?X&G{e<;2|wmqY#P^B$_D}K~~I;AxDgwmP~EY?R#4`^5(a8Bzx9X5XR*pga*GQfTdS7+ZA1l%d3^oxQ9Gwt!MZt=MW%pRV{3LpuQb4*GK8@Wv5{s0w!=Fx!jfdyg+C>^dZ5@F0xSRHobg@~dmL$p)k!}K?Kg3~E%qTZP-gs47p<fF5vw|Rv9#DAANElTwQY1|Ed!vX;Qm*%dn6wYUG%-7hmRynuE_{v7mb2t5CI$O6Fe83grQ;nsC1kqeTkGm*$<jf}96Pf%oZMGTq;g{FJKMO-#K=_P)M;;m@wt26kDeKRAqs{XXbxq0dl_%jeTGMw)abwvg49mOJndd&?s&BCSpz*qRNt*;vt)Ezm47#X{eGif>KR2JEXX4{Kz*3pfK%88=i3nd@sQWIgx(hqnUQ3Bn2y3z-`3hDuJNU_;%sDPK%u0xD8QaNx7_}CXi0YJMn%l{=6J_{r0(p19O>PMT5NUW7a9C8kDtBJKVJ5~ID%)>RXk!++j{2`L8I@<ixGfv<k1qkmNo&iyzdN~na*6TuTpD}Sx$h+PRfV}7#NmB*%8y==_7&>YhL)e}qbY?B$tV3ce^1&YBo7%#VJ^QO6~h_L%fN>AHom>(lA5esiV6nv3Ml+A<Kd!f$_8aysQ~e?M{$P6b}LJ{4_+XYdB;!DqCue<O1A+xN~243@uI_l<RpE^KabqV&>-e54!l!_P3XxCeklPDfQBIUHV@g7s{;VJCg>5xjDu7v;Y~!=sY5a4kwF%Nm1c;Hky#cs90-!StE>g%w{VV#xruGH$eCWiH2)7$JJ<|}feoif{qcazcZ2=YRcT5m5VYpeE)kGLfJ9f>n~zk+5AzZ@D!G2)6M)Pm7gjPEA=s6=rK}?Pf+rUOPchz#AH)j+#ly3}o<dupGeb}XLikkv9`k4vx|@*>1aCGz5y#X5%pqtLI;{dj_>`fvzp|<rLojZ^x;pUy*Un?HGzS9j0_*1I$0QhT#WHtESGNQdIsqszfG`*Uz+hc|SH;4f=B`8D@U~D`UMjK-*-ZYb%PfyQu1uEvU3RO=WRm{0jpbehbm=PsM245dVVZO6@?#G1g4S;Q&Y1A6iQAddmm0J79{R7%ak1HZ(_+7y!rAq2k*mR7;hJyhF49_wupZeM$*W=|Sz`JwawGMt<|i9^g`Q{(;8K1DBr7MBm-PkzMBE0J$bL+d2ly~-Br$#cP{WSqd9nRA?SzQV!9Bqjw_|i6bOZK=YAV}Ni+i$HZYxLcDc|CEZRPb8&MpIBX|EoA1MN9c;FFPSSGXWcR>^??UAT(;8&QcrWR9d-7@8WRmRp!>K!!C7WA|1u_ccCn-3aH>DCijU3u(rM?$!DJq8k*O|Co$9-xj<)(+LC^M7pG@d%NO&`n4Y)2BK5iiVTS3VG1>~+o1*3LV#U~s=0jtQTfKaK;v*|RzK^dAi|;n)KX-yjdgGhd}fCxksD(m!|KvO<3KJq*dnP2NE;WZbCH;ArxwB2nKggvOW>$F*JBH-3W&{os$dvdJF^#MVdsr^wG%-vdr-tqF^CM&%8dqU2<}dVnl*+YE3AGF6JSFcq&KZIGip#O-4Z;-cG{+ErbWe|GP^Ag66GE1egmaIDCe)pX9%d<N1Aty5(Z`na0~j6zU11Zr&B9^$qUS+B{UHz<(0M2fv<9l-%ULAy^NgL=~8QnKP_2r=zFzYH3sDk`tbSi?B`ts#jPdSQkpF}W5K9tHf%q3sK6yJtM+}T{_)WCcd{j7HW~dGI{o1}=iqFZOze8oz=@h#papo;K;ydgqzkx3^uzr+t6Dz|=Sw`Rz?K#hp-qyOs!d6PQ72E+6`XRpH5RlfKKu&%cSCY9l5K}TlE}CalDQM!)wg*<b2K8zJ7JZa*gGEZny=2Gz;^9hkbxg&>Uisf5EzMnAZsO+G6_sE0bgnN^o^mM-*ifa;MfxUpXdNHTlgI;H$KtUCRqBMj(Q0k`BF6W^U}oX!+mdZL-GJ#2t%lCvn>rI@yL85IU5Jt3}`gzwhNsahaj09aNZVo3Fn`3k(fZpv6BhhgeQf$?xQc<)>_<g1sEcjgUG^SFKWyUr4rWwfARyPoh{OH*F2#j(Gq?=cmd;0iZ^v)v+=?Z%4|4nPS-G;eY?vrg1GHZY^~1a$^75YJfeFDsN-pQz=F=R1){;aEI@gW718TTW1^>vfQHktUn76l7GkvK)6GfCY4kb39}XB{E3lF&lS2(`b7k(X_L{HTLtBjJ6i|@9VAjO{|2&VP!$_R^$YB2>G$FEUrk}vuK!NwKjLGSz9aSssxjClOK(<a`{VOL7;@=6PW6O4w!~3;(#NfAAi-hc#JqhnfWvZJ^Xom8E4GvXSvW&)XlH_F031&f80fMGQeXulCK$y{B;JNiS;7<I6Ri_ObQ2oNiw>~Q|u0tosKPZ=!26yZo;7U*)Mg9{c))WwmS5HQCE0K5}yCsaFO}$qYGkzYz6|uQAl{^_Ts<wBA5zB$aYjI@C=Lmuw(3p5@(u4F%{M1ajS|4vBn;=VPAc7lZQ+u*?O1yF2e_S|oQ(K^#I(0NG^liIft%Tym{qFsEte2m22`9*UU1otU>dT%GgELmT6>(M0{KAz)-}QXv6_+;cJayAa7VpX(a7WSvGX8P~TJ)EE&FNPv2z8EN{)=SKOuELw(qiWr9E_XCfWw)nBkvg&s-9IYrlS6FX1*9G`!f_eEa)zN7cqn#;!hCsIHlyD#LbO<q~0xH?zJYT>3s)5#b`4@siDLg&<tS`A(K6RRBnaZg#7qhzpv=SIr@67b7q5aHKa)B&(4?FDzkpYRe=pypTKejtUG#2hfQu+&KyA)XO$VoGn<I`FW%>A%<&pCZ6xS?%aux!US}U4BVkrX1IXb3kr6N;Jo!|PiG)tm36pm=SHhiy0Q#J^06B<O)&_nZ1nD757&IW*eT5dQ3HPT_Yf36|Q!Of5z8&NM#@Ney0Z}Rpis%TUoh9wnL6p8&m%H{j%-iCog);3vOKs@nj-T;s_s-GWR%R^kn<W_ryAHF)5KA+TlU7c#DDM9!^Xjc;X08;{%-n+)XAFk0NiEYx%XjA+YFFk=${MznW^O*y%ut(D)z2X$PMsOqPO#L;4q~2XA6+s6J(OPK|8lJ8nalPhc3ZRAw00JG12PxPhzx#-BzdE|#Q*{C$IDt$H)5#9hY!@N1X)8qEbmeCs=}T{etr4$>J%k9^0OScm0E)?0=S~}^%}0P$+i})*|?))Cdf6X^~(hTE_UTK7o0+ZpQmk?(rqj)eBbNrW-cob#OH(%LcCn!9lEnP?(PgX+nC|m$OC;3*wZE7lTKz5$nhM<?y2p1F3+LJz5eP68dE{D5zf1uBT%HLJJCE|O4q}fV0qYD+KjvW4REA3(tskH!t=<w0@)nbYgZjMaIG^MYiM_<O#CFZB}aPGkSMUb56%Q7HvrP-31<$5ti(-1?v)~B_gD>0cqvYR*c0K!YT*cON!<YBaF74Ou@*0q)8~M!aWT@eud<J`k&{&ijP4q_k$o|XaHsGpW@BinNf}aTF)|JZ_%@WcxU#{%!#+pdGMXHK3amK(HgV71m*j(dQjsCtK^ih)*e4DA&QVHim%wfD5C^%yEtXc;NVN>Ie(P90bfHmb%l@kozWcA5M1nc!z1ymvV8MLTnT8$S=eW|eTRy?3NQNpTCD1PI%@w-j4_^Eq$cdJTM?%y^5-ifowcW{pVccb^S=X2%5yF6E<;|UbOkR3SlINb#eQQ*bV$g%#Pejk{_n2pBw;(J|Ok<l0ggaOOF8e_Rm^}o=VVm<i516^|^nj<n*>r9&e{+~PR2ct>NnJAJ{TU5Mup!2KmgL+a3AUNH3U&n6%DO5x^6N8CK2rzG7&@a5JMHaS+8?vcHCqIJb3G#madrf_&SH=KC@B-)bIk7kGnbJTp;lNUmijF-f(tnrAN+9SBOtjt8paKknB9}u+(uX37Fdli6Z9iP+Z7OiPFX62{q)kq%=ftvGjGO?y&E**8wSnNd*361t9Y5>q{2c?Ws@NA!%**Fa~YEgbfjq^TnKJP*$W{=5!<&}*j?7ShK9N^&b`uwnKW;PnnQ;QFw<OknDYKtDCGbz=h+}HMpB5>399qeX17EYj$h|)yH28)?yVFOlV0XxuE#~FAeJE_Bt2vb1=*GE6za}~5lSemq|28IwG?_WCfdCiMdo0Ivhiro^5Tw?nvB6K!l1g|-%%(S{xn8zP5D4|7V2$jp<*GwH_|mmupa33TYiZyWp#h_CMX9`91=-7<rKxX_EyV?hWE^ZH%1`DkKvk%R7edJ7l>Q77`slS%xFudJVJTgp0S*<%GcJ+DM{GMDv5ax8nZhgMM*+;BZj5v;@QH+N4H;ibaqQmG`a?Ggi_!<7~4{6{Q0j94LH?$N`j-;V|_=X7F!*Is@^I{J49h2usY$VUF;w5nvD8WNKWCQqH$r5p%v+Ug9<<0$A=Zy3hp1pHc)Ai=yYlm2#bL&MvP(it2LrlV6JuLF%LdiVb`6l5d`Cr6hYe1a8N^}K_mU#&dXUaAkU^6r!01j<1PqAG>S@3N!1GeIoTZFthB^C&TM4^0TJhwlCLz+oJ(vt2=~}M+vl0xBl1ekDc?f_-hrA!P_lQ2oU(PtaQo9TEh!pB;%Y$mc;+?U?RyYdb!3+hPlTDn!~-}H580mx+vQJd=fM1l4^u<<K{u4Jp6Ark#G@}FW_DJ1CQL+3XRaUmhDOxeg|pMdLi4^l@lI47y$ebnRaCoqM19I7iyN|nla;TEG2g~ab2eHH!hR_+MuGah_UU-N*vABZ$1*_Tb;zKwbayPMzFlFIl~y&$YV<z*vV||esP1SEeEwk!2Qk54FE^kqQy1q&lE2AD4FqguZ1itm=vJ@h_JF~}S>T-T-)<6-pWE=;S$U&@g*ddW<ZgnEq6>@{w_YgF=8hQ@mq;lw*993g3k0PX;%8-e;(O@zsauxPETP=IO>e1x4j;dLvu4<)3TNhqD38~WPOTUgs;5Vc*n;DhU1akTJ!@7;SR+;y<mO6h;wrh&9EUi0ndXiQ0x5uNktZ^Ks0CvjUf`qzJZqz|1Vu2zYxKz^H=+14dwqn?i1o@^x|0u*AW=A1ePKQI?d2-o`vWQ2tfd8SdU?Kt-lF-+R1_9aa_+39*n_xxIJx&RuL~b1U5$jQ3x@w4J3mpJyK2myhDNv>G>znPGg!D*{xQm<-4GiTx&_G9n8&a_|GSWzKi86MNnn*T>$-u)H<i=|vKAu6=Y05Ymf_3hp>QV-(m9L7t6Q^^hRR>d$Wg4PK)KSbB0*nPEXWnON}ZPM3BVMg4Sq)E`!<qcg6!Q2CV(1s6Cl%dVrbsbJq-xS4gE99CCs05VIF>b^06^%#K{MV2^$J$@{up~Pj=_))zRM2RHz2uYNQV;z{%e&w7wxeYQf%0!6koJG<u8{RO}|t{qXTozRBKQ;9CT}&w21(pF_nw_)o{xv{Ni_27`(eLcCC{TH3qP0y_x8nE9iyO|`KSHo03Ke0+ktW8yQezBHydnIb&8peUTo%1yVKO?xw=P}jVQaBawZ**4P;5Z$p=wHW;Jof*i4I?a+;_+VtgmZy<ew@(Q`9?EQ2)rRP_nx~55c@D!g?UK_E=-u-INQ|Qo_A3H1|9rQ|9$SWRS`H8JANv1FAtfhM(6jFzSC4oIofPnW)=OAA_o;khO=u1}1SNG2Q5M;3lm4Q_;&OAoCezZaVEtb4QxY8iuT|^}rrGd-Z_yej%XZkj)Toju89&4z@vy{{@OlfrsQ~3X@A<vL;)}bq!>2OJ_bf->vK7fMrU>o3LK1LA@ZSHB@VXTYw$OP5%5{7nhreP*yOC2Y<U0L8L4zMH!;Cn?&*ob2q-Q;pV(N-BCm}1FAZ~bth_DnEHqkafl_BEurV!S8(WxNP`rg&+FpP-<1B1N;D`raB^Z{E2b%j<{h-b^+@M2<RQKZ*GToLe1oI9Hcc_T*ppI*-W6Zsh&12ANQZJsk9z-sdvv;ucpKcv<R4zoLnj0RMWb0zQ#O!1pw6_~9hiHF`d&TGRn-U8oRCJA=yBBprwB;y=UVjDR0Vgyqg8|jKY7?=L8zPJ~+xPmZM>c!T#G%{L=aE=-R^DXd()QLk#^yiaK)I>8iaf!M`aR+I7$tXgzRK7Q%xqjG&&69gQqJ3k-20dO4<l0HUV|l@tQd(eR@Kh_+7Z<0dRBaPq9mWJW)wQ`r|3wG!Rp76GIOvpgP1`1&!M&9f@8|9t3FYSl{n#DXLPA2Tbvgy-RQvF;7n%r^8|h`JfHtC216)uhfTPxiVzzz;sn$lO_Z-VHM2$=eCOac$ss1i&X6JLo`2R6<<z_+!f1X-^>UNVbN!Y6z+4MsQG%jXcG*h>5WcOkWSS-2vCw7LRF+Puo6arr(+gV8IQ^gN;Kbx6q<+3A<3x<rVez&b1Amj1}a7MIl8p0AdLaZIcNDS<UO4NU%Y)=cMM0nPrzPiz$pY{53CR239|MbW*FCVK>cW$2oAnbTkQ+aCLQUjAs<;b0~m?)zYJ5wT1#P1q@1`eSgS}2t#vs+x^sb)N++RS{Fr|`b89Py_hRQ#Dsa=KHU)R|MNwC~J?*TQ`=rtHC7bh-4G%R6Ix-Wk-m>^}LWtFcVcNO?%nX|$hpN&$z3+A9z*nK8s`X}ZS~!1mxs9!(la$;&nr_U)fb0swiKTz!>N_`Z+$K*XCSP%L|C$#_0R<_B`{zaVuTAIYWvBWRn?j$E+x%!BP2<4C_9c0nsTlK+l&sV;0c;@rj(Kc<;zgSDB(Zns3X*ha25qdLRDlcEufBOZ$OKEtudt+wcfG??SdB->oOu0z2z8|tp>BISgi5wEM6vmj=Au9N?BzPx)SJzG!X6f3A`r@tpP#xfH!mJa};gHCB7*w2AO;69)#$LJ88x>t```Flc_b(apqO}D-MV<Ln}!Axs~Q!z9I&+r=chb|t_>++>WxVqS$qZYErmyCq$Ewah+vcq{<t_~O^u05aEKGFAdtz0-ByQaf!Ilh?hGl`XZFJ>+UPHM~!9$j_cLjXWZRVMVgo#b2h(^8^KOPo;LrW}TIruZ^Zp#Jc}xZu3=V(PJV7#PH*J(@(!B;O@)Pgc?Ks4|vmw?XVe8Y-3nz-3RQHZHVn2>#G%#|6M`0Nd$yo0DU#^+3N*lVeIvZCHVEF-1TM`z&@EwZ^p71Wrr^Emqd$-u}4jHyUACEVXJlgG$<)2G|Od*s;c~0Rn9L>ISNGIWW#bZva#SzxgxAux554>I?Z#Mk1Y&jRW~*n<yOvnfc|$ekQR>9;NvWJrn(k>fyC&<)V<Wrm(77<bzbnotQ;H<*kI<)f(uCF{W;w8@X!*>7AW$*?IX{Y?}vuvl~yA=*z}B-&op1K>iNxxU3!NF`+KNd~KwCL9K{EL_w|BgRC<O8V6Lj4Ac!6+i$C{&Bk=gf53nS+Bf?EzD5F`8X9cS^o<=)x`flU0A`|=xjFTmmbuO?n4TQ+-H6tP%|>da*zKJ&VfbmaJH2lv6J8Spv7S~haC0PI|K6s}w4jaC>c#wNb^GVW&;SuQ<=edGZ}yhnPsex>FS!N6IY}xZKCfVk(^ElVeF(&pHqm-ORokk8EMiwzU>*wmPFxa4;9Y41UG{*g_3-|??W=rD34H2$IM3G2*VwYaK>$<J#fU&g8i<FXBwWwY5uAL)p%dMP{O++>A^r#4k>8~#`3*Uv>TdzoDLO;4Cm}Yf-m6SUZ;qouQ><Xm?X8C!tGRT}R)~%RW4s;eOtV(`h9qXf*7pn6O7NfagMC=d5CmyzFg;g;kNQ^#Ul;8zY2?$|#g11ZSw*2VIs+Gu$c|%%-{m~LL|%{|RgOWXO|e>3ObcL_mgzKlG955qRpFXNR?Q~8A3Cy<?aI=_cYp+St$)!I;hmalbeyM$6NI!(Z{)RlL2|B<t(nDZw{sQr;8-EEBgjQ-xJ~>VC@6AEDga92zf?$IRs2xiTRV5C5C-kX>BP+}t1I*@nR~$Mhi9Oc>`}xJ<?S^>v&{DZ5I2>{53O$oSk4fyvjBdRBoFCu5Iwd}NbRL9A4bYUHHhLAt$N1+_@|tU{+!R(*XeS#>*hFfUw^cc*P;6;kcHGhjX(Xv-aq1;%rk3v9#Q&)69Z=|v~EerQ!WinhaiJZ3#A7&lf)W~hvQ@M!ufW+QOZ!m3+I|^w(6?O+R<GoSbB5EKzO`VqcDDIPSHb`qZC?VD-x)bzi;0LZ^+t4_C$mj)t6Hksf5QC8S&E*USK!$`*<H&!cyB@1zz-2=I#f#v-z|K3J)Z4ycotDYy!K+yrhwOY_Ya$UijU#6;wUj<<!Ww@2UJLR)WOks*-bY00aSn_$4c>ytx*IYh(CLdk;foly_k^U))KN@`-ynGQWV|pcVL}_pRp9OAdy<!{|+>!ZHY8P%%f=Xom9vih$tbE2`-CH<+?wnVdy!JWQz)o%l)ZT>#TsDTk!^6<A$xLw+1Nm&#c>$fh7)UxF<aAGKVl!oNQFjMJ!Es!O<KrWQlxiKq{$1XNza^Qw4%B!<|)2Qg5&^nv@6hxB($4CY1M8=Z$RG>%so_`zsc;_kiv3iPI?`Gh0wgPr5;vgU$N0zDHlFLZTSzPRHZDo;r#i$YxWQYTO$t|t|ZkBmA<P+z&7pT1E3-L$IePT+3PgeEX*PYZHW^cH8kg3b?>BJVfx_ABq7eWmK5*iBOpLeK&$oRoVspo%JhwSsG_M4abxsg#c@Jh?=_O3N|E<f4j;(Jen27Q`Gmn+6rdB}e+B>YBkH%pvZY4GF|COq6yhd*36~m>NM7etmc9JsBA&;OvqN4mp1+V%1}hsh4Pt2<pK&D1ch5HesTR4pbiq5d8|^4z`S%(ox90TTt$&R5rJY^H0OFL^SZ2bKKbgl~t<Hp%aW88L2`LDUal4g1hY|t|T8~StH}i=yw>=q3St~zbE%h)bL>Lcdj&3;+5_WJ64ashk_|X0frKxkJFPm%)s?O2jrLKNFsijF#?M;>+ZRGtiGWMwAy*#D}Bcs#m|6}FNh5@6FakHb8=41Wyf<f&@T<~YbfrR5#Z-XwZ!M19Lg4VI^Z6g97)=XfS!EI{ecWZrPMGnlNUW-V{Mf-8a>L%dWzNBH`5zq=LqFCE-0kWsod2j=~ddSFTlo^_yd$qcOf+R>UQ^Khla+b58*g}{zNF;oh_{G_mw3HIycVlwQ?c?17!qd6V!7;&_^lJ!&FuT<&)5b3Gi7JELJn=Kr?q7y_j;vWf@2q|Iq!ZoOlc8@C+RQ?hc9`2Zad0FuITtM^<aiZtE*lLkdeLDeI9=8+h+8&;K@l2E-l{7*B9xgiZh$K!7y_D|c-&Ncc8U^u~%3X1tf<@v4x~T4*tWp?W6%MdWG;xDXTBMf~<k8%Gp#RnDs}|7ZO)oao=`VaVKfc3=+d5uJ9!52qFJvr;iY(aTGUL7?yiqvgS!f0#rgqO7WuUTVA4Mo!$Mxg!m#m6yN~gj79jUmGe8tS8|Q{>wI&_qjUqF$tQy>HxFYW?(J<w~xAYq`>GNylyE(5NktS^A+*?(4RBIZNk7E<&~}*e9&zwUl%Yf7h>OUVrWgdsgGjJu30N6R=`k+nn7=^;-!p(%n|yp12S*rO2f8Sto1lReT(U_avH4oh*FPtJT%YpTc^57K(>9!h?dtW8*gXcrtLt>+1+Dkg$Chx<^)asyd7jjoB)}pH=C+r4P`bF6L?BUgcl<|hC$WsAf+G9Jb>qHq-7vgf!@zhg6X;wW!wpzB9Z8Dn1?jM#?whJ&=65#er%PG;MajJa*&lg2u3P2sXh5n$2dUuB%o<VNXeIsbt{2WYuo)ea3qHed5*m6u_u4C61((C91i4=AY>!CJf11F%8n!vhPM#PYj@jQj;;I|jWa#q3w@a!c5yJS<1%1Y0mz937{Z+bY%;h7HV!Yu>oEbbAFF;ta-AluWPIbIyuQtt@bhJEqs+K8=*@V!CYem3#%lGS(!S_V2Cb${>bBUh8mh%*9(#!w6Hl~6yM>6SB)3`?7#uSC6?W%RF8%|stM+1g^?Fru6w3y*=Geq2h2wf#w%d5J9Dt{*I9ZT3wv}!WLB|&V<#fHui)Dn_{AVTjuth$l<#oxNMfL*+cJYa53g7dQWZ5BpMq2QxaBmV^GO!#%A~fc<xk>lx2XR!~oS9h3Mn|%6hd-;V+gK$koX0_eE^a9)eF*7E=$m~EEF}SuA7k0P2Vy>Cq9#zNcNB-1oYI$FQ`qG0q`hDXD~P4lX^0TVTHhPPUac=TA+RX2mHa=nZeQ4U5IRS94~vX})|(u-sX<lylmOlLE6dAiJcZO6w}2qE<Bc{TaBu07)GfM*@OKzoSBM|BG%cY-*W*66XecdR%Zb(v6Yzu~<K_8pakgQc`~gr}Jok(S5p|R}FY&x%gFNIVk_y`PJ3F>mo{PZ=8X=Cett`Hs-5Fdp4AU^6N_gg!=!Oq8@HaFBU#Q%UtSvMPzYB2S)EGPwqO2HZ*J^dU?b!;*d_qpoN-&uyrTU%HPYo#^{!bu&F})eo%~ajYm<CysCn`)}#`~s@x;Kjz%&1*Xe!I~~tu+{Jl}MR?2=A$C#6hJ2;+_ijxR?e#k=OMWX4!Bdw^bS>Dy$EI!-p@LOe~UK73Lk?OtGglf9+f#&C_}Z!tsI4Z>&%>ZE-xhXc7zS3m9?%1t#;%S9{HcuP-IC5=uKGcQ|yGL1xe*2nf@IIpPRp3)dpaRHWgET%Rbo?D^!%&ZX8UFaTwUWb6Wl)vCp67l(*^i4FloxJD+BLFV<5GAN?^KH(lk?~Fjqut(O-<Kn?#IkuWeJ?~Dz40KhIJNoL9>|rQawH33lkLN4Nl0>^ypac}Q>4g2Q76$G4Zt1*2V*}eM1}xtnK&K>6k(W?WfevT)+lkDQg9l+bMfzecyb|u+z#>iD_y?&Q`vMI4LM(v_^rKu$#f&s$9;Cjpn1LX8pHrO04$M}}$+xt!IzYr;m+yjuM8-u?V7q5x#7@-kuwpX}!Jdzjy@;7Y=qrM@*9<9*PI(?wftGuVLpP0g!@Wv%jY4CE3}Hm^D$vXOEqE9bF!M-Jo)ZB1jEcp}&v`~7c7p<wUD8|Y37S?$!ww18<0ksh%T@E@M{4|0=(-U6oVfzR(;LZz3++%eXNMX(EwX=-$^z82OJdW}2|PEcoe;c6*KTj1!;NR{ey}TDRe9`~(r{I$X;>XTVzXzB-5Jw=hUst%yWYhi8jT-#wy0tF@N_Hu;EFxh0lXwrfS-jkgmxQLm&B>YHy5sL^4P*Bf=)2hQzFzjl#oprC@`YIsinQmOKoIvL}CCBZl643Ogb4mA5?>YtNGwb<#EN25!nU!tpgw2mv=B*vEBYoUiS;@%w<-zvQ-1RJo4&NCuBF|$j5L`dOt1i%*7O5EM>&m{ZJ-C+HRd63|MnZ_aXA9?Lv%cGz&+U6mmI6CI!yN4+U}6A6fLeU1Vuo=4Px*z#{L{-Gu{B#G1+?Ggm@4%Q<Ymx8tfcrZ*)fc`EI?z$|9Nvd+fP4XS<#%StcH@T*uQ^v2>yUO~NH$MuD%wBsY26(I~roRd?X(jFT19A1g;d2lu0yxljg7fji@M-b~t41-p8lmPu9&gMAY9GcC!!9-uDFvXW_6TZNZcKeFIGL6w7A1tbnrGkZh4r(1Wi=lAT7(Vsw$)18#nyVzS2MBw?gRn%2Z=kZ+YCW-YL~_#MBnVQ#1|^eK451RH=NAf#bW%IPT?sHZWoyb?g%P{uPrqB56H_NS|M{uSff}4q3Q~Pq02v}nj5dRh+3h&m)eqleFw;1sg5cD6A6)!0&q(u~5gpO=B=Qw))!#F1UV!?Pf;t-?UNG659{^l#44%m=KnUE7<kXYRyb9mx`E_@M;Sgj9qTiw2BlM!28$nUqmladnD)%-i0)8GYp&+6DOXh=8^LF(yLOe*Qs#!WTLnmsd(eSQOOHN|%-y`wekepp0tG9)a1S+=WO+e_(41c(dT^=R-9U<Og6tg-3SJ~7_I`UDp#GSATZJ#DsQlX&BdQgVZHRtSgJYpY^lM=xWLnM|{z#d0#err2+Rn!4Igy8ed(lPuhtbaG@8GQ*xGTMrzZ{lPqPRx+O@#SLm`PZT-*<y|&N2UrOcd9;G=xrji7FnSo<o<xm0~AFFlnWfSZUPi)v};5p=<QQ+zp2i;wj;0IrIK}o7)%=#MB+0U<$6)S@O8_4DLnx8sETdru3rpa;+2e*=5J{SqJfgQupo08r_Sp}V4-nF98`_1in6@_>crf{TM1@TT-nQ|C5kDK*ptfbwVJu;wzDo!fT`#RSWZ9R3I9-ewR(xXp^ISVX}8k11bqXnhRhey6MmnTzSw$Y>|j!*@=h*QfO>iNVu1#GQPNtakqzy_zPY;taUB_~dpupToKra?5`|tIJ!*Mw!$**h{^QZH&YB2T)Pb25VQ4A%(uhpy7XY5~;Jc)5oudEzDo$h6V_gnORx${r_$^NQ!4!U03NFlO`G^r|<h<+jGy^s*0X>62wT1<^nX~bGf{dPL(5igJx<R7d^dQyMk1NWPfLC&c$0!q6E&X1+isC5L45{8@uiSTbI@y~*_F(*?*EHo2=J0kzq!_mqk3Xb8RquKE=xIzbD0YgVFrM5ws8F^Htl2wL0+UFJ@MsbT=5I2Z-2Wo;M3E5)ChTcs{GpBmB7}%C!qEmJ{#7{Rt??#A(kg`e&jvyn*Ptd5J<o9XhNZN#4G<~@jh`)7wt$PgTcfP`$gzNVy$s=ZD04*~dD`OxX`(BFQCG_HY|~VMwG0un#@6Wpc$0#1MKrk#y^RDt)h6A(*{(>W#)iS93#e5{vTO?a!Tuc2;8i2;g}nSEmE(H8sGtKpspd{+WRlC1DY4PVr1?{wMEl@vMY8m+EQOzX_jUvT>LTf!lJe*gq{%hY0#dO&lg+v8?z+@hw^s6N6+|cGy!7tMf)?7$wHhQI?-c!>1zK+2l}A22BP;G*HWKPJr*Pbp-T;_AJ#<p^vGZ`Io|sjh=n<YcF{X;QC+e2moYP95Ua=!Vjsr<_ZLUZ(X#h8oLgLa>J||ke-}7`r%#lrx(*alLtNS)#ss@$3(6<)Ad8HaF6D#a+Bjr&zWI5p{g?VC(AxDbHpp%kxO_YG=^7fNS2)&q7Q;h<XH00TYNQm?_ZX^HP%Wb)fLvnq4G~mxwc`xYlQA56_w9w-$nFah9{xX6Abk+EALF@43vaQwCQvsKA4V$d|xpQ>>p*@N8a~Gi92pG>sKE4eMGolG%Yh7lEkZP?<T_@e+$og9IoU(Xse}0JyGHwEJ787N#lKGNQLhBHi*yZNLzWP`7gGQX<LX5EfQ}f~lq~x!De#L7@M21@<K85@kylNBxtYn!=1HlSHkX4Sn#5&22sOhS_#?qOjFyXq0-^jRN$}9A~O)clmjMjE`XzLJC-Of?}vc_#@-{|NK6u?k-yF1aMD%ehGUOqBvB#lMU&14ldq7BEL6oe=LHvTf{3H%-^h1lko%x<M8=yP3;MBTCc_GhK^E3CEHvleJCS42f&jYPg{tUVo7n9P#aR2@3f^oYcN>`a$PA)IbqG`3F`VyE-m#npiiMy5cKou0_>QyqxOPYHr}f}~YQLrgLWYSA#j({#8|?u|XS9cGV2rI1*zV@JkDB)nkOZ)5VmF{@tE^p^Xm6Gtj2Dpar&Bdcdb3=<JpQz?IaN(`X#*i(ceO%d4%6|}<jgc%7B&3cvaB7AHIeYiH0nk~WmnLIH_SaCgB&JR<m@hoAQuPM~Q<~QhOv8CExwFO*V0F5uAXTZRL2yzh@f&WS|(-IJch!5B{X`QhgjBF~Yv*e6v{t>HC2}{4zMwxHHAiH^l6~T_VY76!9uM{y#wJfAp!lGGGykdsDwt7k{?6!ohx!_TP%xM+E%#gH$|G8hnxtbH-d_nxKwCPB}p}+n-FUW<#?e1_S&MmBkO-ek33?9tF8a%Y4l7(rlDq?gDr=TS$TI}1A`-J4klR}I2w&zzalMgVjPR;-XD~nus%Wd!1_2Io^)2sY+W?-;n^;Iacgdw!5&X!b~6izi7x=KC5{WuB!y<DUbA$qfT;Ree6t$r0N3xYLLPTSbyaOYZ6m;eg36G_#?3l5W+b#=c;%qu|-#$|BKjABfKDlx9cA0%KuKYr*7Gh?~=FnURb*I`-qwgmS6UP@PhXyHe55IDVn>jkP8xZ*`ck1^7Ye#UGdCX)dGRWdY`^h!|aGT5fTDO#NcC&Ir!AvP1Gx>=csF{yzcgn2$81(y@-wm(ebj{==rFL@9~kESZ{Xm&vr+TD<`Mp<ly#&Z=ke-fJ*DVRM~u6+)g)UvhPWm75k7El~mk*LA#&<@@5Zr~L<n!-zI9H8L@NZlAaAT6X`6<+EB5fRUS_SB0jbf4f2D8zI7ZlIvKU=HPX*eQ(nD0Mn7E!DvSJ#sqMB92ePCG7S|0h<153-2YTmqHvMoT7j#Nl(tdUR{4;1}Z_dr>i#Ta{Ami_71PZNC^_rb1XW@RpJw>O;O<*Je{VgQyFTW&Y5d0R$Bc3H!hFt%5N`sA{9$F0Vc!IZn$G}V@*ZnTx|@rL2P5y1nH70faYa>^W&gIowGt3xi<;g>ov+t6B*V4I_CSiiI^6O!MwEFTuz(iig#dj8D=5R4v3(fBwZRg=OqZz+~bI&HCMoUvcVw@loFKWn<ss9qp#rzF#~*x8J6f_WcLzM52|E8p)--KQIZ#aD2ckLM&gmJ#(+!yzkHIG*S1qbXVWY=1u=~!mF38=D*9|~XOm5)6X~Qb*DveZYqC(+6;kVT%%QGWCUEj>=qfe{2~%l!`xG{{5^H*cbs92tQYj>SvL>833#q_b&azrrTBI;(RlhD`;?Me1eX=@FDT_&wRy*nxlQj)5K0R{LO8(H>3X5VuN2@UcR~b`qy;!&78Dqdp7*e#Oey<*D5Y19TmI8a4G+Y=C?ry1N&xJ(%nsl&Fe!=Juuz$7fiaAB90|}jRXB}b4TzIB7Y!B8~y*i@B7RcH(gIhJI&bty-^wIdKs$eZt;IBG4TIYqwf_&&^LC|y)2ktQ<&9@-E@u_GOPxb%ZmHaMsPF0&Mzvb-_=5F=Gd_dR_AC^C5>qP?6bX$QO4YUC-3n%2K_-F-ycLb*}G?0<URlU2j00N03BaQmJ#0>eYigm0AUvxb1hG1?*I2vnZC71G%0Y9Z;YaNydqvt^ggHrp$ir8wIv6Q_w4Zbm^xSJZ=t+|9H+D}@18)Lua*#XFP)#)&sh@Nu7)JFi?)^5o~aDIxNX-;l@+R#!IsP9VV$nUw>zg2Zyw>~sa30`wz-qnP|l3@NB&5G<SgH0zLJHW0b9+e;>{oHWsW)1>wvlfwB6?zr$Bq6>)^oOut;+8;WDbuR(LT|i(h_V)eSDc`~%1wuLEPZidPdV<?ovUq+%)ykU3MqT7(u21cOI4z7K(;X!V{3xM6U>;jZIguH=Ac;`<x)$k4!%eSKr>!wMao61;vwW>q*U<Tk}l9*!4Nsq5mJ125JiFB1+nhqy6wpM{)|bG=`>R@5lPe2YM?jqr!+ewo|5|39{}!&KYtGLWSq94MHieF(r#=c<jdW=borIm1bh#HSQd_65d0xiA5jHmL07BC@D%T_@`SAwbdWS|njF>UPn1jGN1-7@M=EvD^&?@d>@KGp_fhj88ux<Vn&t5oI;XRcX<{IKwA3F(z0p~Ryf~HQT?3V;r_@ZKhT8tW6bcy0=%0?fGw&(C$Z{aj_rt9M^G=9cK=;y0@lyS2c}4%?ey(V$tDv$)4u;4In&yG}pMuafXGTAOWRFQ%9gaB<$0_J$%Bk;1vd(>t839V?Q5*~j5MchnVgdfnjh3LnsxOBdV|&XIJG2_K$1hMNDW^hw2XD&*8;xe87ui`!)x5N{afn#251AJ=8EMyVo|-_gxP({WZ|G&_ur@*WOXn=6^u_7;pskZTV>!v8pm7{Ph{XzJ`v6%OTKE@CXS}D5QP1TEx`hUY`3iTI1RW_H3Sdcuw^5-NSP4L=cP6ku>b`84lH&iBhYy?Hy>c^RgC=!~%FILn-;|-&Y8=|8lo05i)9_&k)gv6r4?RlqfLBL&Xj~o9(jN`+vQ6Fb$MfLl?d-FX<0M#eB=DLFwatDeo<FTlLE(%Dp#qWeJ4#I<{VxQ8^8v8vsZp9YqB!>Sq&GfTv!T`i^Y#D_Kq17<cXNzE-c@?d`4zki9tD_Mhx?kkCLA4UKgX#uyz0}NlER1)&~?UYo-*Z(_298I%G6+?4JY}yd1g|Ak_y;U?@u3yEY&rZ|Mb2R)o-%fig`^o7cC}ACA#L$3v$K`6E84f#-Fe3oyr%TPuN1innK~#YoIbdJR)mHi2Q`SLC$s{{Mn~gQ5#(43U%iKhHo$pKRFIMg1s#WQppL$jNFQm)%MzH(yx+Nr6zLas|v7Z2uvtEu0RGr=dAV~2iKXNI{z3H2c`?B6e}gzxHeIkj5(>R(OV+n`UH&ECJ}jU0@8z?sL#vOZ3wzQh-db+`=)--awcF^qttdFkLV`1ztE@tM*rZ=_YDiG83`gbk2rAn0D%b9X%f|~tAzr-L&$Zh30PTQoRI3CP7LmI^AsbAf}Yf!6<_HxHF=pT0~^%Z)5=3v{J;+A+@q|6Ih&2Vq9`Sc+!Mdw)YP-!EaGWslcjXx*#TmMpL0iWfT%U=uPG@|`|S{fB2_;lS2`B@-NsY!R*UM=>{5}COTy+HBEDh?q8JW0%<|WCHkc0(df|;iKebXByXI6IL<?RzY-PoVECFRbd~<fXc+vqYQ_m_Mz4T|dfr`jf$i#kxFgbRM#<9{9-k=SPM2X<H47ndLV}MUMz1#BJmyCjz2-y3@GJh+0kz0~Dj8BXQhw}<wxj13kN6KI@<#xeBZJWRc+S1B)Y&O{FrRiHJUV!X~er&Q%EY4abG6bHMZazmd;UP)v0R|^|yh>By-AET_ATbT_a)D}<P=?V%vE^dlq<xq`f@D@oPki52l!OpuF9AgTbW`{qrdKc`?Wixw(#zcvmSsMt7{!afuES}Y(%0lu3OJ8!Jk$ANxoi{(^CA(vzc$T!WhzLE_8v`QX>>LYMHsB~FKleWfABJ!SWjrM?OF$FTmpm!IOnV?&UBWe#LztW8X7m!xli#vXv^SugRnsloDjkMMgO%=XJ}ysfWgX!3tnb;^Bd=n2WFKYONc$cW=?@im^l``<+wB@_3w;$+C<X3NCGTyPwaE5z9T9^CJ$jQZ+^BWbO&mn2<s1Om$n<y0EO8@dEjNxIW^E{KR`OCQKT|0txCG$^{f$U^b!8z9Jy(Z7dlJ<*8cvOih9KYX+S7ehiI1YNU;$Yyl($AHih~FKDh@iUVh4rSo1?^pG~opGr>(tWZeq&2AZ4hX|)s$VT+4Ltp;bQ1!Wjj1VrhYe3MiIXM5_nd-sw84SIp$Iu!V}x`KjRqyCzaSWQ#di=BupEU1PeLocXmQZQ_#1-C?R9*|uLctcx0+ik|n%~<3O7CT0&%k)$5+NptPma@+&*A%<E?=lK8F}USIFhZ0;Xblivz3!;*$Gvg+N(wzEB-dq6$%hr)*?}wqfQpw@7+MmExLXm1Zbu*u0EO-h-n-G^RfX>2VC&8e+#;6eA;W1dtw2*w=c$8$i4;W)WH>;!`!%Li(<|&6b>H+zO>iz9@LgT`@!@&|Fk;FYDLzFOK`RzLbQ>(C&&tUP&Mn>4eqOD!0K=CS$s0t-gn`0GR*6tXV$4mlVj(F|0S!NIu^QE9X&t71plNk}*(|S8j*lpRe3Ay~XQPsczv=%Q3L1q>+@_u5Mc9bZTK7tw7hEDLQ35QIHg^ahKsOEvx1V(X3*g9v%@?66I1o_VYQ!kUKrl2zy-sfZLiB^(aH^)lym7$G$^JxXL&(SD3BlnML?|f+NkY5|k<OQ^dLWhSJxk|kjs&Jzlm$E4^3iLQ>Lfhp(K?v|t*IRPRzc-?<BH9vL;fE2Ws}*&Pa}wOToE${>py{Q5X5cS$@0I4YCZRM>KdRb6;;TEdtXo=7BUPVrM)6LCWI&!Zopz-!+WdgDxE)8GrvBc7ahx~uCxmbhR}OFaTLt|>>w{83iBZ(giWX5jB0g)fhcfZ9*37y0KP5a9mng)-u~+W$Tf_dPxF=5#lO=6OaQtPA93L#VD#yuYUkws3+7SbB_1*mfJ{n{)|7=Lp@iIE55Jr(DG+(azC>_4nj00l?Lqo)pIc33AMXqjKO<mZmSuB+H188m>ju;G*c#YCGN!+@E&UmBWNs+cvvwVJyklCop+he=eqzWejjHR49zfIm(v~s4*sjaUjcA%9(I-*lF&~%nnyIJ#>>Ao6g^gK7Pf)}?kK8SD-3%Y_A-KP*wLq6zLwsNnjZo}pFCF#LMQ9qQ*Gyqcj;Ujyat1%>iE}BKP7y|b#niuR100z_dsNn8SyrfNh0rWw`3s>qDay|a$$p?kPrU<RUyEt8@9+d5v7E}F8BdQbslCmA`2rY$ibuqrLGCwm_b%~C^*SlJ8M-}QAZMFFT(ncg11{`30BM6+SO0&r>SN!QQ@7=WF)_O}QD&)KYwB4~*;ce2PCp;3zk=xP*9@Lfc9;zHDNn(up*j?Ykv<=A86J(4Jt9M7-JK23LIeQmj6=_sBb8H$$z^_ce*eG;;~6xbaCY1V;=62Xs!9>x1hWT;jHbR~Rd6%Nz`*#RY@sA7FA4Lv3Am{a*=yuu4K#mctDi2-1N_W}=rETy+aJ57rPUTMZZHlBqb$wuytA-%X(FM{EH)qyOb(yuk!Gudi5s(Vmfj83P?W*fbrdA@z6HoCR4$8}k9N*HmPoT&qRuKKC@`q6V*a0kj)Q*UTL|rfu7#ZtFcqlaC&;!>is~7CCv@RK$LW*NkkNw;LI+!_RKyg?nUirUqR4Hji+J<g$PAvL0qcLVSs8j<g9^#94dgv^J6epfl*vt9h%r*tAt<Z1Lo(z;!Rq_%)BXg3R+Tl65Sj+$65oBzTnL#vbo^-WD1JUEBE%N1tSfbt=mgx-ieEusk5L)#6fwP;DHjOgQ8b|7d2zPuAryAgezyAd=S%c&>QRN7K9lteR!8o#MdODdp$>#I5BS}@)#uY%AHen@M&Tk2khP0Yq&k@)e`SDB#{sTE)8e?&^@rM_{^&kTRtNGeW&~H#HD`KXcK@ERUd=>-V}}mxer+6nV?tiV6aVger<AyCMYqhund65yXX8DS=8&A4-Xt!{Lf@Z<8&)U!SrniOLGVxjBB=sM+f#xx#2cIbO4+!APkwW45d)ON_@d~y*=}r^Y5X9EPz}QP@h(WuqI%qh(3_*U(SY#*v{j3d`BMIcp7iA^V-xvTp(Rn@UfV}fv*@SqaJ()6No5jdSHbvO4=Sn>K<tLTA*}fB4<B98vsF6n6zNdMTP(>Unigl~Q?`z8Qg$lHJWDVNCN-<QCWgs}5h+C$i%GiuN$_hhGQW>XS<DthK<@6Rh%tZ;2kHpY0#H7}l|nNE>Iq=13GGV#6c86U#CeAX{q}eSq+>V8I%N7R?xy}X%mZ7`u*gY^T2<}fI-{-KvmU_2)51ouxH^e8p*20pan1@Hsw*<FbkNxIA`dKM6QfW$yfc9!h8EWgm^`yjw?A_QQ2bgEueN=GSfnZDH*cApNMBnA8Cz7g9o1(rZrc3S{-eZdAn?_FTNdMQ6cje1A&uNXiqsWLgD}8^K0U(ChgWN#!{+=@H7I}>O(wTpG6R}F5aev5e?ylQvbmngG@b==7vI98fo#%op_d0zXKl*u>)=qGG8OO<_y;zr|KP@YP&EWuT#ks!5NApt!(<Oy#k4wU8g(8r7WSPgqyZzO`p@25IMa1|<v8Cy;c=Pm>UPD)8ZPmsAd(Pk&U%{^OpFr0%_|K6t0BWKG7zj5)w+1#Gr2gU%EBF5s=n)i??n-+3!cWbXzHPqeD&$sU*xY{G$3*0JMK|AI(wWR4Mk0g=lslsOfWhw+XRRdsv|)vi4A<QWj1+q$SgACUh2Z2p^&3M+@&g{*Xe{Jl0kiEI1zj`$z9ypKyh`;xlECuziMd{?Y}pR(vF!3mAdMs5X@(x^jA5EM#+e7PjfV9XrdLTNU~02e!v`IQbiMqvge>`nlk?wOC-1mJ+++TI-z;~hyaxhj?MitwMTl^b^<!ia*$Z3=mc9(wBVC9l_L~mO&JTgVV8bH0mE*F2=M}B`)&-BEJJ&#Z8`z2I;+@oR-nJtTRwy?%9#=BsAT0@&2?(6V#paf!7hWwyI_-GOgZ+h%ojArM0g;n5WBXw#G?2`Tdbyx+fj1+V-$giKZazXoCDp<-v!nBR1GRY<68nRdwrl#F``J2OC`O@jj#5w7C0xX4`Ah+i^u$6B1W^i<QqE$q^kdS!2N`N{-IwxWn7h1vHw&@gOf5}J57d9Mz#vD^O`AP&bR6Ga#K9Mx;pL_4^N}E0E^i)3iscq$ehV}SZqqLo$*5CTJbmMveaQ4@$|<Yr+i@;N4pVa(uWHHAci5?b-Posx#<=+$QxBbXtx*I#iW(3AbcgsKu3}_FNP$}6MYj9H^3={5&)%hi4d!bMPHAegyP}^VfF79>@j{2eCr-_$*K2ZCaH)IswBo>BrKA2(ZfP}GMXsR^Ga@c#6%p2oEs3CmKWXwEvEv-qoOu<BNLjWR0ybH74)H^TPNDPUd@~IgVx%|Iar$jA*u+>yb7rq;u7!Tb83w5qzp^3c<+PVB`At9^pvVE^n>@j_~W0xHf7=eq(trP75155S_eaYjd?`VhPH^Q5djAGz~Qjkd;GZQXc2Nbvt|gNA*w<oe+<*gPK8?(A-P*KIr;l-i<t`(_n0Pgt^he-J3=~*5h~cZzXs~1lY(_}@f#{vxX9;3IU;bft#Rm9LpWmxh;~HDHR$b5U&hWNkzs|k>nycxsKHfaXL57{+W~-61kYWs4gD}>Yg3AWB-8E`WTn1iVXZcFGJO3)7GDGVEe_Wa$Oa2qN06pwrR=EA@4CEpj+nzDhhPO%TU>FbTEb46&A~!#T|mTi^pYru+!VXHtSY*Z*z<h7wZ5Q#J-GvFb0kb~*l&068XR=>0B<35sHde|5ov88?Gp}cP9rI5VOs3fYx80>4qWR+YK@QTygH-1u9G0th_kWM0oi{lAhMtRlP2l!B3>JOIf0J*#`{8hED*d_k{csg%<KV5P>zL|OMCZIrqjGATxMdFgo$1v0O*-+q%26+xql&f($zviuEwrAE~3TsE?Td$foZR@Oy0ouLrp^}m(w*e-i#<2I!33lAVu>f1)@P(HY>p+6)_Bpu+1f|n&Sca7&8=FdR5pBP6*Tl=Ly}V`^8y3BrEr_2x*Ohd<BA{>^d;6BPdPhe|$e6zvn-Wv-BVJ|3zT`ulZo;sJQ(foc{*$BF)gSc<-#(iCY80#UnToPc@M1Z$Qf9pJWm4H(-Vy=6X*@%?e{Cnpy(@$^df#v2-D4k532QsEaKU#m4sIB<mUn!xhbnLWt=hkg`8qP?83pE*+i0I9zc+tqu}C4P+H2OJdC@D~W@f*KzeSjwr$yGjWMVYRNki*Nsq#!tOa>-^{v?r%d;c`0>+E{bJhn9c!x4$r0c63WRNH>CidQy}46W62*Cl?7~_->p-Aiiij7PlZgUbmXcH>5k-VMaO?Ad?u(uxeDxe=E~>Ifnc;HgR>l-R8(^ZQVO&xIuMpNd@+As|V2FGyV~Sa!OW>puQ>eZY>Trh7j~|GkB*)n|LS|_2Lzl5$ZYGrw-2^7)^qI-(PYDq@sece;ZQJH~;K<*#K&7kjJ3Fjp4&%H|J=CPyWE3SjU+5_{1i(tV%LVYsHsR~DQ>2pcu%G%NPM3FUGN<5bLLqX(2@LmoK+3}&MUcG*0g0--=kF?$#lt#(9sMr>Wvdb8Wh&^^V-sJy5tUZy5MGoxjxbX^h%=^zGBB(_I?bSxZoNu#lr4T!(gvo?AZkdbuLzyH=g_7?%z<OoYCdIU{H*ngaixdESAxPEDEyEq@x-eo<u!B;*wAi}Xa3;5sKRw~FM54Ai{L<b^-Kap;t}JQjFDyfr_f4wM~(0BAsl{4ObJ7bcN$hmP`uGq<~xVWfZq5Wjz2AHbN-5?`F<SeJf5<38udkEaGEUN5HOlLo8aIw8$v1ocBrvow*UsgI5|v&K<Il)OaJvHl~gH!Zm?uqPuuGzVjeiGAP(8!x6OAlr4zY=IJF3AMde$FaP66H_xbH~!j41}hc1{&RL^7^wXG9D&I0i`1lDT!UAGb|TsxjTNAR81A?4tT{d>77xx5^6y0v4gxP4OTy5q08xP436lg{I8x{WqZ>YosTbI>V#9<U9KQ%&$moZE5C7&e8H+d8-oC_kXsP{Y&!qDEZj$l~`dE<#zspiheSt8j3UmEIjoa=-z+?1Lpr&BPewr((4a#m3Zh8(uS}K?A)+xl#pF(zw>Jt4^m;ZO6+PPQk8&H}P|vMzLu(@LK7nM1Po4PpASkwWCSAKa>G18B(>Z1M3j31q&!P_D%*cJKxvfo7hH_>i=O6^XsLSlUW;ta>HJ&&>2tIbbp(_p-OD)x*!3Gq#$%h;`eVU(E^bQAEQsLy<?%SG<+ZwADAB3UlAU>k2u&%8$#Z!^G+)@S#H^nOzAkxS|XF5HKgnU)ArCB_Fv(0<1oJu7sgzJRVWbQd;?-g)G;^t#ZvwYbG+fv@AZOT`8%SJ!!q1-!|G0NbupHnVFe`AN5fJiZ3DLKj%m$*gUp5CGSX>uak9TLL(pV)bM12&brk|qt*bB&J?#qDv<42z^6*W4Ezp8$4A@F4W4H|9C-nwYMBxvlgl!|q^KLD9eKdhr;9=(TZRO3bOkR3x0Q*N2g*$@W8^7U`4QO<XCaI~AK03TXk>u}wGbDwjZ7tH3{g%c6=@B}P6C)`dLg;~}b8{6VY*hwg$$7_9VO(23!vpei;1$T3;bBUGD;rC=hk$Ch7eiuYu)J1q(4yHD;%JOcKY!(QDFwivJrI{naNUXwnkslrx=B&rCG)_E8X|P}9xN~Q@>JRM-1oec8TdNKPV_Y7{7Yoy;{kTmFcpR={Ba(=Ba885_m;-KV-D2k4QAs0mgT|m>;h@~(KhO;G9#|2l}<}nc;Z|!?Swg1lT0CLHCc&0566qh=Rj`jn3yL`3LXk>i0(Tf{`W7dK0N)#EM0SO|4UC%cIUNX%n&G!@?q>KDVRjNPGl;#)w-LYu=Gq;=J<pTubxQwY1MzP`G%UMDxz;RQufKA#Gm_@={AuM-a49M{%=vxYubh{7@>qYPN53J51UtEe$&yZ(2bSnNBt*Kd|hR^sul!DCw_&irO49WI`W$zDIKVzxRT>U;(0p;%ODqe_}v-(M3*Xl3rjE-`Y;GeJaJpS@8TF+GHcV5BoaiW^u}A;=lwTh%#xWeqff`{i13(+U`k1vBnpb_@$Ru&;S_fHzh5ph9(n7-DF0*#(vs`1IA05B0j)J|UQg7F<R3d%e9Qx`xae!<sV4PL<=8T_rwZVLCdasZ^>J~bI`?O$=LU;dI?3aKK}8z&8Fp9iPaV8IH}hi-gK&n#R>v2gLarNv)~HMAY<9}2m4JbFBmfDJM~Z+WI7_5?ws^9aD5I4VQxPZjUzJ-Q{>Z2WI^q)1#JnP@nFE92B1#_Fu)t*X>zgr>^nRl~%xtDGzwVUhG5N+~Rq*_f%R&Ag(XpguzS`A>8VLC(2%xc_<{uFGdc?4MY4EE2&#uB?dv~gsP=ZD+pVgS3aCY&owb6lynKVc7W#c7cK@u#OqG$0?nn<+;w}n>uX7P1%5rh8*g3n{#@Epm^*((V^bt)a5|3#=&u{?vIntd1*Q;CwyCl%J$VH2sd-382ws4$M?sQ;I0kQ&Beq5D%YRO2`YtT?9y96x?DlYJ7hrU={i3A#ue25dEJX?Tyib`?}ISd~zuYfyF6_xQ4s!$b@9&7H2p5Wjq$S>c{Dz`Y5RZ^EuLv)NhYuuAVWR#72aJx4}*7$Hf+>FkpyUob(gO53cHXmd{VP^n>8V6hg2Dh)pB+P-F)ZnATuX}BE;s7M!SLB*CdN9|aJk)JwisEGx@q#1Wlj0{2}Cv%PnL<a5;mjav1>a1T9+1ie*B_aW_zgI6tfu~QVI!2%=F=156v6M#sUd@`O!4@!p3d~Q1tK|+tyNu+!)4=*9?M{$TkY310{Cd~if|!gL5tf_db$^vkhqKzu1zpaX0WB)|2E072wrVhzZ|7CEFma{6VdXSb(g)3ZA9ye)97-;N9(GCCgZ;>dZ~|bnvl7kHc`zf*Jd_C$-P=H<^sjGroZpbRh*fS1&e6A~kytyt%)25jn;W#jtP1LDq>RJLn3`HQIiyz*MWU-)LKE0P;Z-{neI<iP04QofOF}GjMG=6=u|28-8x#uexkcohs1kC%hHogPAstAE#Q|Mzdz$4lQU+k87dz731+P$EIK72Xl9{<cf*BL$I$%iVSGiDOlg<$iTKsUO3!agQNVL$wOdG>bB_yvdc^2qs9>57ea713vkvu<Dxpf+37c=rhfObnL->&CWOF1$#Ux3HXhZ{qzzF=6wFi~0W?}0mMaB5pL@v4D>FT0}8@6J`AlCiHzxM^KY0|0xY8aMCSK02U?pJ26b$LGKi$T|B%0Th8M5e=A#^1MJ`vdFVBC8#^UkSbk0GX0&Aw)p_qL>?2#MEGbDipr?wp-3C4NH-s4>2xgv-vS2YEWi+7Sg<($8#8!=kF$PokNxcZL=_-6kxKe?<Ic&{Z@X!Nv_=ZLSDy8Ie+LE)whc+1u97~2euH&3k4$j5+@h>I>Z<}u9CFR)fuoosro?|q(orfjFj0N!Tpmpg6Z3V>y~fiH^DhB%i!>i)RpLge-<S;%G<$6)AY;jt!)_0_GfO4_<(umwz)z&}wG6M(#)b3bgcQ!jJbR+`gnf2tTO~e0sp50_WAQ;y1G(L+clXX2uwgJmVOWprXHk>Sd<XVRZuYZ^1vg|`R3MKG4NJRB#1b07xnO}YlNCDFd%u2gWUhQeY|9BYwaf=RsaV9O;jnV)KbA6Z3&qKJvUe+337f+RRbfXN6)V1FE3X>8#ha>6y~XYz(bN9|7Wg`W!(2y)4FoHsL1%umUY_TDJM3)w@Pt^zCURtzuU|@`1hhY3+LEKnrpX$J2`90KUtYNB=)g^<o0s<Vp<1qEDu)?0^j*Y2A=<(_xIXA4Oq=Vy*Ho^AEKjT%UOPl+eohhFS+yoMOs|s)Q$-Dn6yTXhU8Zp(wrD~b3HIfPdL#hSmyuOW1Y+^5ICCmpBB{JEcNJrJe+G$k5HMj20smXYbAughyc8ozxWed6&BqL<ajyko2|Ha2&g{hznaqv2VvA7@C}r$c;dNpQpDS6bdI0FzS@#Fm0jZ`uceO5fT3g)~4IJ$*?>szVa99}5vWytepmL36duyY*@|gpBNO_<;-Ln`h4E&&&w&@NAx+Ad?F3{b18z63jvU(6=4a@xv7}>S{s0~`ch)5)9MhK||a{NECJh)_(2@WK<3i76nivttN94;YlFC)b<T_?~)$bPs@mN=#rzpUVp;AoC?4{trWzM>-`ky8Fl39eI1H-s@S!h;cCex=B>EiH;8Gypb75|f~_>@Pf8wkFK7(Fk(nxdj3*&^YXu&t;zO<+5+*IjPtYY|4<x{72qQ0l~X;56UrBIwq5=!dnEj=N+tKZTrf8YVpEJ$G-?RRhGaI6E0cs<!TiTwxvnp=HTUsqDSO{m!4*Xg4TVmBXg#^1o6r~*S#5D-XRLRj}5EEa9HLEdsDu)gbnq$<2AKC+yZho%e_h$!e?{H<JYNBUa6QL)<X4tR33$vLm&JKWZ8x-j=*i86Ob!87JfXvAxI$e;{EMWvc|e{2Mbp8fw+S!=doE|lTS&<;ZJ#fRfE7ep-${`w62g_P_{g`QtZ*vTjXg*y~!)T)b-R7m?8x6F`$rrDwO^^@|FE86-Q}Z`Fez6*KM|m*GTdd6e?nt%8vvt^`ID$aNio?h+xZBLg6hP)p1OzLtx4u@8zzp<8QM}GSd@19vz{EW0u<I&`C2{P#VjKLl`ZoG9NZW{^@ayML>xiy)HH07~1U@XcXnp;KQb=rBe{jD{)BS_uH2PV#`@4#qz3f^_tC5->6+H5OpU_BOl<nUZc!!+BS%Pz_X8Tw)z{nix>{Vo>ZexpmcH}`9v*<?eakzMo8?47<k@Ls9z-j<?Z?CO(N^uM1rTgi8PH0I{$=2|AhrDx;XRjwK(%L(Tk>8)<}YCp9{YKL`Q!%%eEnUpO?SggLRNE#d|4M7)HxDjglvwval|t<Ejb{2-EG?MHt-Y0BFMw(q21t63V*u{Q%Mr>I1Cu44{`Tne?9#s)50ho`)$Tri}gIunZAy+j2b$z(sF3iZB*G|K3~v&VeGDHE}0VZ*s}E;`M0>5oki)A_1z6;0>fH?YgamxSt{loS@(ng&5=mLcTzL8#8O5NFRQQz$efAo2{BIc@ffR^eAKD#Ffuy9B3VYdQ@vhLZd4F1~O6X08&hc;yDP!`1%39hyN@I_MZ9%B%(o#!oa~;#}+7C=<2Kr2MXZF#wk<K2Mz7x(<r~=!XDy1a`TNt&;{BzD3(drDmnz=vGWQlZD!)(0v&t<x}v|u0GL0!qV$bf-mMW@ya5Ta@?C_%*HyTUhHFG8w8cR!2s^uH&DPB5{O9m%guZ%RKUp)J;z>C}hcAtEG)-ectq;g_e#g0>0d<^;yJ!$aOh5)fnKC^d=CYo$5685EU95<yOQ-b)V$N>;3I%uDNca>udcLb;nB8mE2W@=&FtGU67=pcSv0JskWEyPAwz28Wh3(eGm}HE#cVWTzo*Xz$;Hy_Ck;Ct1DBmca13=g26B`Mk@dQhYwx1ZD>><4zDic$*cX1jqI47WT=g2nKDGHi1h~ZZ+b%Y5U5p_ibi(4crNO%%tu=h&)4{m6Ka@)1|#vGK04f4<h_bb@2z_c=DaYJ7Sm7O#^(;BQCL2UYjPXxqu&I6M!DOzCjDfqDLcL<gHGMK>#`L+8v&h4J{Z)HX{a?Lo-e@y*`dHmpAGChRI!Qpx7KRL>&E|3|J7Wh2CE<87LbSF}7wKUT=xqRr!%eiXwOj<SM`HmMl0BFAKJ!)mk@|%C6#RUlBDg{>X14ZCed@h3vTr2?Qm;Cc%e#J9G9k?>>&Di{uI44&-xvl1c#`!q3j)=c5mgDNN<`GkgI%H7VJgbNZ5XjKY?7q)ARcv5Q#6pHfYmQH0TQAAA5WW5<xtK-GtQu=V>`XDN&$7bz^>S&pjC1PdQbmwfrHDxIL$*>mZs@E?`;4H!=Fuq>zi;^{dbLjO$Aw6@oe`RVR|{lfCVffXUVH&^_uyv)@aayB6Ds$JbKX+$rtdK;T0lcM3A795@R?Zv?}(z(&*I#eh(kL)q)w{P+Cpn1!5pk$q}cWWe<pMy<{Sc?DyeMe{Uahzi-LBQMJcVvxo%c0&Ggx0(=Mu|S3oUxh!QTFg(OwBhYTIbO&pz>T+FKPw^FtQuEu;!qal{6w^yi&WCyEf^&pQBV&%GTy4OxfG`(^O{wiu9)<F~!_>AnNFRwJ#mY4nk+n9}!rw5(T#%cog2F;_aG_P_-HaLrIMU%;KVh)fnd?zreplthpGB&yLFse)&(H<U?P>miETEiZRd#W47TtGUrSUe6UN8wWLxfm59(h~J<y>t(5bhE5|6OI*JQosq{I;3E1N{_IqxR92fJzs$9r7d}Hh5eDKtAu5xIJnls4S7UFC)GfmWe`r{S6_8(>&Ak_n3iZ<+hXxJ=5ljdSvLPcs1j1&v*oRfwDO!}NMxWPtX7cJWSB=SmS(GFEQ}&gs|*nTiOoPjKZW(Wbs@bPJLRs@bb{a<=(r5IQjxH$){x;$e7WfEj<`?Mwx*MIGz<+fLg004JGYD}uugi(>=yJ^+qc3grG~9a#Y4gtp*(`LNQRYuoHkgubk2enjPlm!#&829mJ6}S=A0groPXB*E?4m4%IiW+kd5+;4(`El`V4}v<5Wljqc0W&xe=pPheqM_Y6dl44sH%(`6zA_C7(-?;qKQV`I>|}%mUrXQ-LAP{XFUcDlan5X^FLkKL{>a$t`+}5b{;$F#cw~TaC!pWwj*%oP&KE%3^zV*h<#5&?AYo6ndKkRduY^?BqPK&TaXV_B=Qwl0JjYPpsew-i#VsKzu+5|5%W!O)Gh?n|UnhNOJOZ<>)8^IKjkIq_Q^wt22zKwn}{#q!V@`YXyPMNpjeeBr-BUOWz1{;HMd-8?=b7NZ|!KK&Q2;p{Tid2r=XQkN_NH<-bdJ^*-g10oBu*U$6a6ctCW|fwdQI*%f!q0*eMh$r2~5OlaX;ORVaRPQPMEs+JalkoRx1_|X~wI!L3yPKRBv(7EMv5@FnaPd?}20awcinmm0_W#!(CAJNyS>qlrj)76Kx8zKyfo)63RcvNHhqIUd%A_83}PUzdy&?yS3nNeUNcQYHyyy3(?8(%sU(M6Q5XG?tr6;y!SEgVg$jN6Ry;mt)*s|L}?8uyaJLbU`mp@iFVEK*FYim!^$b>|#yz(kv~1XkyyY+Xl8O(ejsh#YN9HVt8j)`&l3Y1X4Dm6c=KseDvX37K^x<}GlcWQQ?OXh>nlVFjgGXhIX&v0R73hk}QLDG2Vo<i9T^nGd)5W7$^>OP(!ggoeqr>(eJq{RfZ>FpEQObPg6@9jX+9g`%)%Y*I%97|c;v9-;V9YMW<=jd8J^|EOn#`aN%1?WS!QgbJ<UGE&|@jO9~-zt=T%N{c!aP=iyA8`wi9x;3Ok#ECEI+=E>HBK_s0zW#-10Ze7YBD1;CY`>IO;Tb2Iz@OsqPDm5RO65ZDj0)4cTc==y?ar&AYTyG7P->G6I(uMY{)rlpaz>uIpZxgv&}Np_<5t!c;1VK`CiDat-!R1{UJdi04zFdVi`3s)V9BBsVdUrm80dre1LEB@(y*1b?~&=7Qs#atrkRig(ayzGg{g%!x0@mrA_!p+a11d8;mk)UiwK6?*0`SCcuD+MC01QzQgQ1bfOUml<a!KkH~6AN7c1N=OuluL1?CRLLBSGoE-k?>k~vJqXQU@i2_``8A>J+4hW;Wy(Jcgy#{trNaS34wo3(}Sp+c}TglSKpbCOU}iKIiF>Z04>Qr>$I?jyXj&y6asS{?9gQJ7Z4cRc$Kdb;3y8kv{{NmezaP5|wDd}NC;?{ZcJ9R{%^?TEbuDJ2B1{K?8Wo)J7QF7jr5O<53U!p^Hzd|7%dPF8LReMJBkXette@WP<x99LywN743$2+7=Rn&j%zs<9Y-x=j|x`g8hw_{QyB6YIHrPvZw^9$bbt7sI%KOU6$$F9>wphA<7sU>}}}npvu+?X;tdiR{asY?D0CRa%Z<+J)*pr9L2^Ahjlt3^_EAg~TJgJaSFw(tSb{7e~S&c))${AuSF0;v@O7GC;91>dsUS<Ww6c%Lx+Q$Ypcwfi<3W4%k$Cp2?zNdWht|>4W~2@*XnF%~%kkv?}a)@$C2Ea}xv6+S+N<3s>BN77(bTIH<b05|A09co}GqyM`z!)^=FcJRFc*!;8yzi>K^D!U(u<D!QNAKJeWBlPn7Ig{fYna4t0{;H?0(v=Kb-6YBSE-hvoUsy8FR|IXCS#D4)C*2_zKyS`$o3%s{NX_L*~KLm?KJ1vB7Pq?WY?`D9t`l`fF5zKV7$Ts)fL)~g+&rL13u3!X>`djBXBr*|RWftTvIUGY^c#P#A5j3<FD1_~@hV-cJsH%BA=T_{!Eu<zrrg?<ASuf3>NJY6T?aU^!c>y-f3DeW`ITp4}Ehg54c~6*xpM6@k9woVo<V7zoH7Z(Dq?@RDn<3hcPU>+0Wj0Nhf<woN#6LZQ8S4zqg95^ol5J0H0_={SQ#1-Q%NqmCMwmqwGsP9Tn*2*ezU+NSkx_`o&Lm@(!e33m_HshHxSp_)2D_aV`eA5{XU@iqY+KY!JgL?ro7}#L&3je2H?kiPkE4QeYgGTCD$kEY)()-s(e+;Gg{8DgbQJ&h<;En#k<KXm>;Xulu2oL`3U|vGpd#AC1|!kMvq1-$A$G>TN4ZD0I@814K%9h0&eZ5fPLeOoCD}`eR&_2rC|wEz(y{!yYKuF-FGhQ4JJ#N5&Nly8Se@YV_$f2EpMe#~Be2znD#bp6g@_+?<gy?0)S+mVO;%dpqk^)}t`g@GD8lVVXB^^aHO_4bzU)&&U%+%v)sFBigXBK^2dA&e;CO~$p$Ii%xD~jf^Fy@1CW*PEWLk=eS7sn3fRYii$*W?3;jp{&xa%g94;UW<-!W3DEG<aY(7uGbgaF1wzMOau<D@BV<$((*h|we>qNUiubI0fcE<jwM2o3_Gz|!h;-o-Yjoyjq0gpE{d_?oURz_=Uc?63@5yxFH_(ow$$&yZr!mIN}rjR+83p7#pEm)VflSZ)>HEy8y@j{Zn1@sw9A-m)~>@SU0zt{+0QS*AHpXLq^k`R!%<dL0tM9CU<CM$8GB$6z;voag@Mux>Q7le>ymDiw|Ea@&TWPnOTefAD#Cb;~Y<0*I!1*b1fQ*q6O79)SJVI{tXDg*T6<9o3bgNze}vFHlNdrnUwnq`0_yv%nri$;C)!20Cdm)ML?@nJGu1a-sBQWPCfjrl*((nTvaSgeQeR$Yx07Shq~KbdtbYkNwkw!&6>qs|)f?vN=eMsBt5yF|xW~*u_>HQl>2`7fZ=Qpss3BqZCpKPjjEtG((Ip*8Sr0zWh|sMw+(txnE9XkG1Rgu}1^N^6Je;NSpLVz>kNu&jco@&M;9^jn#VSm{VAzR2g~36fc!=Q20XZA3^uAOYeA*-BjGw{qo>}k}_HE0FTQOLbU=0FzapnkY%Qw))UUwSZxF8BD)2I$=1Wie1API76W>AKOVy!;ka-!9Ds*NXFC?agypEX&ky47o{T<zsJQPvKG*`NUlLF;4yL{r=10NI)(O|0nPBI0s_F`MhZ@DW{ih;_HK#~{Q#^N={R5e3U!T-==0W*^MQk-}b|`zu@rSy0t9#Jb$rMuLa2-g>?*PPSB1M+j(d4@@KQ9W}#xsyy2+3?M(h;E(@`z6pk$-F0nL)5H%7%xYf{L7V^Cgw)@pv`T9bYP60{iwG5s7grs9o!gvsIzlNxRBs!mw#Y2QVPgd?yR>nRZ`+<78;8XnCzPi0{`j&>}aegU_`5@S}!Ptr>L9r00=TC{JnJOgM_x>l{Z~U7|NMS<CVBR+E=&CH}E74&X7<^JMOoih;?+xNF{NVV5^aybO;8q2V{iR~r8hRM7-CV9~)JQ%SdXbUxO?JPn^?FdzI2q{cFVCafB#^z~Q!njsVCgj@H3aF^<kIdPy%$nFTVrGAmo9{%MM@XzB&ANgLPC;TqI>hUF>xRO?_4r(r`lF+IDPjg$=VQ`}sxWf}4*DOf7O@06^N4u5N3dllhLrPGchn9c3Y-ZPr#gWxXyw5`=w|uebNNx)|ErIpT{VH~q^$b3{bVDm!p2J7DfGdj%?5ccq#GOudT9X-OZW)3R!o{sS>!rn-bMGIz0>KQ>u>|5&MDXm$&KVt$8Iba+7z6}9j&eTCU>4huU{u2!AEdAllP57A|MI;`!+=j{kuQ`7s66f3V=Ck^c)c5aiB;n6f3k3?I@ggM3GJ`8i_Y82f`TeCo?msV8=jw0WInp)+o>A(*HC^<A#i>wwL><&cVS3|&!}`0Y{$OHjjH>nSe)y-&XtR&esQ^dS=)<6g@YB48+${l)oZ@N>!qWq#ovKZE|G|?ZmnQ09>pF#ywDacY<gGx0(6t#Yq`$S;jNbhl2eM@J=`nV2Y!_57D6N%hU&0fc>1v*L!y=9@`z~^$rcanDAp<^q<b8}SX!a=_`udBR@a8~#Bj%&Wk`%l-iBKwl5+PH$lF!0e1%G=H%<hW>OZJ@#7c-%4GUJoJAwy0zmYo*l&Lyx1mF4^T5R%d>S*f!zKdxDI!EEEg~s8&>!1>jL}N}{luJyF&yA6W(n=LS(rerr*i*=Mgu3L)8!g=>*<waGG!@f1Ae_h`h{7c0((@Mzj*PRx@q~)pZui+=@(a>}fOI0j-WXWx9DeYX?+E;i@@2qz5%Y=@hR=hcpF7B;7x4Ybv`eoAglx_thRpbZ>kTV`47#~41I}3Dr8_fdEQAQyb%{JN`;7AwS$L!MT41VvBuYM0<nShu5s2Q?i*qCRd;9qmuNP2+rjNt<Nvewwp2~)P%1*_vB`E&0Q2Qh|4{V2b{AKUC?-VWk;PMvNugSi=NsnY=%b@xyJt1SoE#V21_EnSd;EVkSjzxw`%#|w=y%AeEj?hEKyI0BJ5_YOcR<a^O#!VK%@RXyd@{YlPtkzEj<jWzVoL#^_?fMw?H3aVFV(UH0!?z7R##<oT_SD0mzF0_TVI#<lTmNPDUvu?gOhycKL1B@-GljK9{uN*@Pnl1RP^>#3AiNCKO>$W>9<Ziz_zW;ngGCJjtOI`Xgd>(3B1#!+{?TA@t!GcoUG{2fjZM(5%(K#?46)Wgfy&uxAwo7xL+5z@ht7HfzPC^gSEbP0E}KQ7XnhnD)!qqxx_}+cnKoAl`9;B3uWye`Vc3_9bwnzOAjw0b?>nBaH)2u68fu_BWYowN9$Pa9hn%t_WG_qi{~c{$OY*&0Sjs4Qmybf0qFFQmoQ*XEAUoM`cB$VpEZiDYhL4mor;1ljN$_Xyv}DI3WLfR<;gGbVWsggMzw)8rsm};r+lcJ|0CdPuXI2}JvJYAb3JhmRiBoK0=EBi%1t!dSq^S|BtB@Ty@e58wnff|jUUo^nxUGiO;!;)rV+e(%86)GEFe60)0{$#cEyaOE2G#1n&k{#gR<69Rdf>T8<OAzz3=@fB55Gx1p#4V1ibt4cKFxK+3cn3~^X@xb46Jez$e;oD`5unc|LB9E-V$g}0g_Mc@-YDMoEhmtMFVTZ=lAO|VukZatFbd=!3rt_G74~o)?-ouSLNWmyIniT_EO~plp3SJB&)R%u0%Zs7rBKI@!W=iUfMxq6_^<q^Qw+TA9aH-3ZVn+l7S-yHI%o_=0k)6l%gyu{@c_xx&78dNMM*XW|x*Cbf?p(iY@eLoQym0f*&Xx^LBI{zz2zUT2Wgcc{l+BOm3b?7Xs;L<>gg}Va>{-A&~@qO7c>rp95cs6pv{*e4Dza%Io!Ek1}m>wjfB06%;#zMX^MG5<5X`0iyn07Y___M-}hH-iL~1=Zx~QNo7=Hf~_mpOMt{=jN@*k3^z!86{y=64d9yz0=rtn9T5vFh9a|U%OrqTm*C2>gHQ4%PHceA{EKcV0Y-L3u~VkYF!Qd_MyCYfsGcD}Rdf$>y4#<2lO8~wph`^-TPIN?u5JN+#6&mBLv%N{Fy{&7#fxa^&wwZoZZkWN&ZM05jlNvJe*z;{(3b+pqLWU+m!#rU0>Av;g{fkGc!N=aQu;dO9*X~>OX2yZLa^Dw!|TJ&J=nP6{a+5jdtD5mc2F>f92A{^mJWE|S^4k7eAea$ATN6Yy@Dr@j$T=Qm5QDy%!{_jdHG;nn<Bj^`n9w_;2J=z)*_mVQj#Uj(%x<ANtFdE0R!I5FC;4cwj4EHR-(|&1ZWgsDReHP#5HEN>#(h16Mrq*`h$RRVDHy|BIObC`Ed+k@^$L~8=I;;9^rP~*1qR^-JEn*00vO0r9Elo$?OPd%H+}<fJZ~IfOS#xHj|=^_Id<jH?VA{5Upu|b&%iYy*SZ2h~9VP7V+MUpW-Nv4AaIsYqu4`J?8;;#Plz631A%5rx-XDWRGZ!r*ZatN}o-U?XA~nOq4Z|c|a-~EzQL8>{U#E>dB($m*PyWE7wpB2#N}hfgqE+bU7Cp2}*K)FhXPgID`Lq=ZA3pmCQ3jzQ|xKkwHN8#?;TAYF7N2&z429rE<{T!%U`pYBH^$TcQEwe$qnfzQOLPL+$lssVBkIe9vHstZaBOYnpBA>Kxb&%&;$96ZG8hvy!#WiX{{*BDm%~IIG|u-%$S(gZ3+ehKG|pJBw)T?*QH1ywQ%~aoebU3R}v`CJGF|_c7l?fN9$MY)0+ev}^nuwX4zWd77igt*o^~X^=y!U&?5Cq;XFnc_%^uelx-(3`Sd0_AU3Ha#^aNVb3o{HYr%VX7P>&*MK20wLV5XCmQ+)wB|mUG%-|tM~F5_i0r(4MzLEvB`biDMd>NF^qgZV_z3TMGVC~O@P6_HGrqBw0$b5LU%I6sXloBl-8?s3E~-vK=EW!sb#rI%Bb8QtcjYKt**l)r(9RrScq^>ou&!=(+b@qxj>k+Kf(KVqW5rUxx8nOoY~%c1R2g+HU0oL+vSKdB<eJ7nIja*`+cH!IiK`(g1r2H~hsXL{HCb^iYzU7Fnpq@8uoP77x_mWrtN#7+L2vN2;4!KVxS7cK#zPTN+K8D8x>_Wk!1{R}Of60o5?@RZEO>m^o&@=W40Ukj=mb{^OGna#qais`G30Tn*$hI;?KshpHNVpS2QE5RaUsN>9!PL9CuOWgu;iyghY4%$j^p|ZnqWS7X-Jk4txl$jhW^5R%n?@0-C%6n1V~d$R;~#)!Gv+@mxfoFP?8XRwtb!AyPbIzwy0^d?Zeg;fc{0LE9w-q)-OcJxc4n|`Z6UAkmpKeI3GAveMDi}L;@FNu>vZhC?8GWj)>YY%wWO{Gt6KIFHiwLP9G*a575AVOh@F<Q+^tS*0=iI6Z)+_s+TJ(NUv~+%yafI)aOhUMV40f=1Omw2#Lf*P$C#(OoW*i^8wNU(*anP%Gk>D(ID_7$1lN@RI1fl`RkFZiuy0L*j`WOI=!#Ga*ptHbob*10r-FZRaYigT~7J!-(BqAeurV2f9(1{t<~k{)hiUbLRnTU<71<z3*aJ_k5swD04RiDO4&dhrfeSBT{hJ}o^^&s6$EcvwlKn0sZOB(-*w&3hn8|FlhJHZO>l6tqYgEB=WPh-M5QEbo!#8t`sAczialBX-HYAg{<j^;ev3K3z7*{(;H8#w)Y9)%U_J8w83B0icxER&#oo~pm%eE^Nm0Pqnn>&c$2zq;bk*9xNPr`Q!xQ6l;NZLf?EmCoKmvx34jn#H+-l)3s<7dOEMrk`frSZgQ37EzWm62XyyLY{fd%YBb?9ePMmfksW-~N0B)$Nzn1DJ!!iCY<3=$I5%?cHiz_=M)1sTW;4HhdJa8-m0Oq5^&iVrB*Xmlkq@F0d8!3HqE4VHM9STr=suNEu+)&A76;5jALEZwJ*hE__GNR|$PHq^x^<&B_PDI&IR5;-j<A}p)Z%0y*BQMF3-rjpg>Z`r(MauIUk?%}KUnO1_^rePE!{i0q>r~NvAVm$Gj-fD4E-uKV;vxf#NXKXed9Gf>E84n$tjR%*qZdAId8rNe+TUN<7Jgv<m)4eXZU(OcGr)S3?0war|bxJ37&i2Kx@ftksthL&=-_%BVw@-N{l@or-sBxyT8%i@Br{Og9Tl4B?{xRVEu8`stDpo3{A5~{D@N--yq4jPu8W|ST@9^v>_MRD>&vs3%H99EkG~2~~|Lxa)_V!E5@lqO5`O@!|@|2qV`wnuUT$YURj24bQ+KroqztU<9yDjHS<|(tBpGq?}gQxt)ndx-GKp{M!Oh#(#tkU68MkR`5MA5!Z8G=NE@OF1<O(9Ce0w5416Vaem6lD>ZyU1%T<}2ocorl8@|9o81&o!-#u%kXtY(L(7hiOE9(ph&>D=aWpc1^bx=G>@wImwyKHP0z1TlSAnGAx6|IjhhU_qg2H`?GGkRXwBZF{W52?k88f$n_IS*=^}tB;7iwkoTfZ$0&L&PFyl$RCMy4<vCzJh<M@#H*x(q?fYB1p#x5XystA9H*R2`zo??FP!gZQ1n<R((Wf2?g)XMv_Pwq$>t@GQaz~MTZC-Q)IvVr9NKV>t&+-R)AiYpmheUe*E@07FrsFbh&D5vS;EhImECBUXP(3P*KpILO1iH0xxqEicm%DSwAKW)`0j%p?@}ace#cL1}e;GCE5~PknkOGDo(<s_k=MN#w7ns{+$V)lHz>w}t%O$JilTa$k>l&EQQ(i=K1oZOe6(~$ddl98BfAfNBZ`tmh*WO#kT;{|jR<cZTnVp;V?OSk-8c153<r98MA*)Mx7O==J7d`Wq$`3E3JV#98%@;|hC2x7<RZJ$0fMR9Cl>GtHY^DCsVOa%#g8F)B##qkWHZ2m#NgR&G$H#T0LU2Hh9BX%bvno*|&+d7|lGa*o#(<{v)UKtg22gfIKo=n+&t9WiDfv1ibuUr<a+rh8satHhiurr@G~{!ZcKEH!3etc{3Z>d`-^d`$V^er6=jjp93LY%RP6!?m&-?gM<w;$hRDV4G{m=cqQZBt$!G;t*lA_-T3Tw<`Mg7lCe##_ojg%>$P*K9xiB@E|uKe=#@7<M@Tn-z$3#cy7%NrrJW0JbXG2goG(j7Mo#dI6}Gs{Li5U(=~#R}$xrSU>SNxHYSO75S&yp~FNJs$h^>S!nWw5Yy?9BQpq))!q`uiw7-;fSu&Vkonpo7ei6KCXX5mYj1|$)E)|_y?T1SYvUllZ)18a~$;6woZe6G9U2?QlFH%%^AvRZoL0;t3K-NwwZ2qtigCZ9Z$CseitVfsi&+@CfjK<T})7pK-p3mdM<AijLh6SZ@u(ml_V#Ut`?H5l9-@u$+CiRyU{lkic);FT8TtBDS}f(w1CK^DC2mipeTg932yv@b8wuajes2OL=>-hKs?||tKsZViBUBfn+NH@aX^N{Gknv5W8+}}hw9;+)2TlqC8fqZf_n^w7m;(ab06u<9SPjX$((q-nmL~fpZ%N3)R}q9CJ-735Fj`(taTM&#q2SXUOqp_Pt`{*W|b^wNxW`vrg0!kh?JLHbGCDx%<cXW`HVz9e|j#Ga|ygs(=@GP8R*`yrqK|L38Zyevh1MjuptQKZQ%;@Gq*r~V%3XC&eKVBul5l=AeBk}oft>W_u9#|(HOfs42&qPRmxD5mvHkWXFh%ULQK{R!pGJ^YX7n2oP+mPjtAD!J8xI3d~2V}xJLmNf?h;j{jN!cVIC|&*6How)%QLoK_BWy-otf|>3>3@cN7puxzGKNp%5JjaTo@gcRrnSVpXJmLS2p5e*FBu$c$K?E*krE{pms(xjI_zSzN82oECd+2AIx8ft`v1uL~u^i436(V<?ob)?=rkOQ>%xtz_+Ttj@P~7Z3=E)T+~;VqR9UEa&F4m101!OBquNo*t|u*@`6%C=#PE02~~T2*lBFFcyo3d7Q`xCPuCJg7B1P@v36JX$Z$Nux&!!7udQa1(l64)!<VJsJWaSB1WLk)-w5ng;-=#4MxcL1#k+9APi^A{3z#S;%VZ<8uKG!)zioSu~3UgIt!6UADvOa`l~{IiFSC)*@W{tY&u<qFkAeB*Ht)rdVL1~7xK#~F&$~}zzI2H_eUm)EMZV5Tb|rkvSL%Kg;%=axF)DBj;=RXI8yom0A78-{4%rQ|9YjRqM*P)8gRRz13TwH*AwkE@+F=zbl|(+Y|kc(86ZNl&0;SrLXv_Qa_@ZhK8<r!{9Tc$XRth{pX(N6ELRN0c5;Yjg9^lx;R8GgEo@qpXi)Com93)iiPgWmjCjtFdn1(Bw)0%ShlM-@$#NknD7X>(?#bLI<h0aZLNaMu7ADhAOO2jY#WIZmfy+bzhQ3`gDS`(%YQ}&!Cti6~uv@0kjVRBUB}JnayPSRLEh9G4^AAAzFw4URfeQ!*W;V`a>aGl%tM{jSHhGl>^~W)jL;QjOChp}8yZ;9;m%~zPwv+s8;o8V^e2l&Z{N;&$IYkhZhGF!FYKeK6{H5a6*9Z;E-_7KUc-I-J?02lZ%t5#P4MUKOn#orZ)N`i3kVikIFGgk4PFoQ5ACS1Kj<F@l!|^|_@<AwkwyDcorM~hkZC#!hA^jkr#9(NQk`!hvKfYTTtl&knXO&1KIzO}-DC+{RNFOB;pAr`cjQ|4fD-!gP=S&%OPY>tPZE^--&bUA=bSIXojc5`wgQ!a!l-?9Rnxx_g0AW@MlyI?wYdWm190%_6IGE=N%zIZ5k`wWpMn+hzp6G!-hya?l^X<#aXS>zLor&hF%;xGkau>filS>^)M#O9$Y;xe5%a8qp@YB<AYM9OjFoHPA>iQr}9GV;tM6eQ0u1i4F(tLt}M(TfFprDjkK;A*`*+YFhhvTGbkA^r{cY>av{<3tR4>i&DYsj)`PS;pF;<+JvPYN?Ag{=*qgm+2zwS9w1#;kD#4N6W_pE_M#8Ve%Ys-CyH0gtVR&jXN>JazAg|0PK1j$`5AI*Z6l<44BxR=bd@Sne?lN%h6xCHQ_hhqHz^s0K7ar<6jqfD@W3t17O;YVJUS`PYueuexsVY`hTukT6g2ckc=?N@0#J90+dbblPMjixZ(5ZDB6JDjqkBHuzs;I9?+#>GXq66}5PwAc<}Z-ANp^-#s^@L6EQan;*95e0fFex{e`QbY*VB8AzfKcicPR2lpZq#6@+w#C=;QIi8eADa}V9PVXov{G{x9Dc@w<{D$C&abBA9B@mxOk<StEsrVeedqAte089=SclBIJgefBim3@|1Ld5Y1YJ)6*&1}*U2YJj)hfzBywSoVa4koZGX}e}Y2n7a{ca&fQc%Hi`Lat@nhgemgcK=D^bxaz`Chx}n)f}gCqHC)UP~95<eTG=!;_;$L=gI+C6|2do%?uSI{Tv<D`jgFymfdw5Mg(}UVe5HygRe|Gw;&B&tRp9Ph*E*ev&{$&PgWLw1HIom(#I@WL^*az!JU52)5dc&Ol!Xm9adpO2nu#SU=!;+(~{m;O`+A8_U`u9xS-qUF3z(*UN$UjSkj%dF7~G#`Rl1AWwXgQnfvZZMXexs!&3Uyr8@a7Pe@PXSYLw(BX|<(Yw)BD)&?#<2=4zoHFD@_wNXS6?4IlPiU8~I19IjC*9E9I(sdCwMNfB-y}quVWfj#3llG~4?pdj=`n-QE%^0B?W&az1<0!CL-VyHoNt<OR5A)ZAZO?TSI;YO3b*0%Qtn(QF-lnC$p)+j|Vynp#8jo)7Iipm?orzlZjH-bkAotWAK{&dawg9{uOHo4xc%`bG_lK+vJ*_onmHn|`qKrfLqBT@G$kYg1mOn&1X(IP!`O;8GsQ!oiH$x9|wOr9(63sqQt-#^^p_bD3C)VFDip8M9O~uG_f_Vd>Mdlv6{$n?p7N(kl%iU7;cBDgfv$fntzPq#duY+j9(Q(l#_nMGc^WJm(%S8*;U8m;~z@%ByCRtI|4v{s8ST_w_W~)JQ=)^zT%_XAOLCPcXfPnA%givJNs6ljYD#inpW4daTE%f00bl`s(GuswsEYACX57)4b-rFADQ5NMMK&&DG*#f1p7vh#<7^J!ssH6M~K&oxRN`sw(cZ(Y~fzIi$^-&CN!`2+<oTet_`TC4;ZJ&oXiz%QRd{R+$%J+$Uk5&vNz*)Pmi1zEVP(VPniygA$Vc{CY@99n@RVo#kWR|>_YO{Cyijs$eK$#@4W<vq4WngQBqK$4v`HsQlPOyPt9W?#Efr_#<6l%YAY@lB)1y|4#FksdwUFgAx29zkEM)Awb#WIQ6yEkTsV?iY4$d3;!VvG1fXw|+mrxVHGiE12)c_Xl@9M(ka3T!$*_`z`;-u=?_3U+zEU9el}c)~T0=a>97Eh7$tYF$7l?LuGtr;icdUd#0vs(O!{W|l>@q8%8exFZ-V^up{qwI0Ty^8wbVwdxZekcI|4LTF42a!^&x^e4%@-cSxV`9@2$OBj260$hT%%Q`E7F9C8r91huMLQ!d%tR!b;=$Um8VN`{}9CF6=11tvE-G7h9_Q4lY{{Zm^&?3P$DZ!H^lvNSqjp~7IDRY^6n*(3bD~*5bGslM(BFE;o`lth$TzkuzaG#q9+uc_A?1OiA%)-fM0|I0wWUmovTdbfAEsp*(Br24sMYMTG>jLWW=sZ$NYni=P`GdA?9Waq2@HEO1n^F9i^|FZ31?3Gq8*1)V!%8$a0~L%~d<~DhdVQOv_Q4|s3z@VUQ6w1h2SQU8)bfHS$GzlKL~e+`MXfYQINX`I(7(vWbWBRBP@A17!fG3n1aAs`G%Hx5u6>X{dP5o8o_<Ba*OGd@ZN^cJI)i2SC?6cuqko2nmb0V_6YGH>I&R@0QGBI#EB>FCN~2hjCm0jtn>!wg?1t`Fu;a>d$u@MQT{G}Lr2_x4{)V3M9RTT2&}`}KXsZUALECbsu^0RF!5vhd+hJ#MPp*nrIX{B!b8R1ocOf95iX2Mj=TZ?UIOmM%D92@8?inSISSJPHK*|@cGRfq$5*YoHUPnK>8p``)V0OOCa7Qe#`_rT@fsmS=-G@qLr8I`&@^T4}SjvF`KW5<>{0!|Bet@TdI~5BH84?w-`QeTx<;^q+1;2bB-FS=#C&7OZRm*nJJT9TvkV*7+aytn5!;6C<J1AO<UHTmqy@ky6HRf%gOVp+E=|=k|<W;SiTz{gw-0Tm6J;0D6Z9>xT=%e*eGd~hRP}gC5H+t~TLkq<+MHP<?xC#+BcQ}XGXp<nf&TN7)=?|GZU5Cq-TSMyh4A(2@8Tl#7o^~Q{wItD44JYiwqy`&-kCaY~YTQEwM1U?`O$UUZVK+&~{F3^gaKzCwKcV$ot)v*FTF_7`B^)UVI4AW19+dCl$=wwW5@ct)M#a$;X-UD+1xC=ktz<u#>5$NAnU>$75aNZ$5tOGI<B?qb6q`DijHkz12=LS!LMLs6ty9PiJ~6XI0$S7{Jk_+R`SKAwXB~{?D!XEK#Ra~`gL$(Sp681XhB3Z##gjLkj9=&frn=0h?!D4ZEarN1m)Ro;<vSVfo=gBwmQ$Fn1ilw)PAK0VAx3K!oCA5FA-LS-uGcFO=RQtgsjm(X_6z<SkCPp!;w56;?#2xaohwC~7u`?QV>*^xa}u{Yt2)Jm=65lvM+x$i?@Nk_4|O?3d?Y85oeVrhKz!_Jl9+PCK=WR~lQLu+UI^JOur_7G0os*962+H&TW^xB18VMOqEQ}yB5F#j(q`*&N??)nD(`IJz1+1fbtD(+SpBxRMwUss3@vqi8gV>^&XrBQsuQ>-^$n^IyGANuWm59*OiiQfjab%a4)~8_fx?@agh2_6aLKmSbU&ja(44RUq8L^AAm=}9X~QZpG5Wlvaiv>KR>|Fh05K`5ijH<^Tj11Jf#af_PqUHnww>2>HmEeCKLbvOzhN8iJ2>pdo9lb_p_Qxjm-l_6`mi&Og}+o{<AnskKcwX20J}i>R}C+#e({3VPkzDl1uzI@617aS+qA!i7N^{j;CVKO;S!7p2|<jQ>e#}RT1<kM<05PvW}+mxp254HD~}@I@DOkRC56;mae)uGJ)_MajbUR^VQV6sWc}AX$qu@tqhHeG@I&_V9lLG8&XfSs#NL0yG`z)(Dyf*GhE0Rai|QS|)O#ELg_gDOvbi$gW2xU#rx?{xi~~EwsJtqOV~*;PD6IN`s38eH3>#L03IE<jxZ6e>27;E2NQXU5r4w>$<<*?@6~*k0QAdT=stHO%$Vr=(_8SZbmV^S>XBkj^WptSKp?|iT9}VAV+Bphi{{K&-eU+}PP7tG;kgG5h8RMns%k3cxr4EQ_s$nHdC(g{lQpdc+qmWA^hQpx<NsJE%UjI*o4tohcBx|orZ}%H^zeBcc86>&uexr|*vPI&NY0LD_(iNlH{L$hjRr;l1Y%u<3@5#g>cChdUSZ-}2YXgwRO2Q(fRtA?6$+)cwm<JbZ)VG3lqP!Pa_TU<a_Bv!C1N6^Zv<a?Bk=GTZru%K&yB&opgh1`2Eq1FCEW);1J1v73OI<hbRNgQCCr|vLO!p+b93;*B`9!PL)ByeN7HA^L1^l>Z+-S$f94~k0w@K-HGzDB-jQ$~qSmhsK+2yQI$F39s9Q5W)y5sI)%9hn90R)Y2S~@YuY}8EZtB=M`+Wfe;&zHP=e-aBkS2IO3_g(W-9+BcM_p=rcf6JOZTQd>9hN!hNt&ZrK|FB0WK?BsOL9Wjf)C9yUkmHda-PjjEDxC164%TxL{M`P%-NNjA6`nr0uj_uv349RNoJq8qzNSi5{Ny2j#+ye<h8mG5fc`Y>@F(rJmaT(EZ?Z`Z$J5}2z&8=|xrB>T4Xv&BeW1&h>S$3v^2kq$zx_*x@$FRKA*a^nCx?_mxMV?)HL>^HVIFlEe0qmvC-DU9G+xlA-I-DDGB;X!NWmVdR^G!c5-xTw^7f+^H;A3l*B2mRI+ajX6hu(=K5t@}g>Z(1Ie4kw0d@mL1iy{x4)@+ncMr-mSmLA|K-ri7d64tRhm9heT$}x-IebTpV>$o9!8f(ca>%`<5H0pf-$g1$&(jm=pBmjBPWuIOp?Bxe2seBtYXf|Mm*BO?Sa%-F3$LV%@<=E`N$}`oI4%=LsN&T@+!U!O%7z~Bn;ubC&MOFO%h!s+9~pS_br95gXlw8&B0V~?mrmqGOg9mk^<p?jE&0UM>>qTX!#?P3(Hz~cPE@1%i|AXgarI!!j6&nW)hOlI3Y+)?UW9c1v3@?J6VD3h*VAp*8L|m^(He=!xfwj8#+5+Yy3J$>c9E0XZ3uZ9qdMNkV{E#K3M88Azt%)zL=+Kn>}*4>NnHD=40e*VuR0F333*TvkH5@2E2&sBb!b80mHvLBk;mg4>tQH5<mIy!7`pUoXbiryYLatqkbx@2+{a7$E4RXnxwz~xdk7(NbUyz8PoDC#tZM4*p#p-d3iB?5MKLtd)_-%74@hR$$S$n;fve)ayKIGwZiG6}Y92P@=esOV`1L{|+-SP@H#gHzwtLtMDl{jQ_3dMi)M*(GiJZq;izekqi)utiW_-whL1pjECOjpR;f5d-KF4dmlZ#mZ+I5n)Mk|04DGxt<TNld(!$4a7dIwp5Hen9%zCGW1z%vK|&qn{M<5!zgv9Tje2`6zS6w<c}Cf?;@!#CI3{|aB8@fCcRbKAgg*b$bQL>=g>LT(Ak*Hc6$4i_KErBNUd@)8kT!iBTSEs>15$$?AWyX@%ty6`&XMd5pETPEq&3|H-BsnavHifs+NH0=;*)3SAxXS4(0`kQ$p&7CV6D_W4@!<0ZpYKr30g#a*34lPNoSqxd+b=?`tnor2i*o7I@79j(1tQ@dwstnTH7%>T<F^*B48e3j+-5RO?M9iL9x|Fwhax5G~OsR;_+l-zDAx_gKnFB?oML=*J1J$NL(*@w2*h2(QVdG%0n%^Y9=;3A;p!P>U7*0M0eQ;1a-(pc*^VT+>JO3e(jHq6(Xu91(Y-+p{Fosgu3|+UZIlzlzziljc>M$_A1q_)ifS)P_^e<(<`v+5MvvTvNW70SCPc#sr0{t!o{&n6W1my8{PktXUjCq_!?mgU7p?QcD=;b+>7a%LoMd*{Tpc7@RhuC1Qovy>&iY!`S$yynrk>Bu|s(Q+`m%tu^y^qf}-Fe?$Mh^TEUQir9zdH!n6x>xuS4)iAgC+)G6_VJ_*~p_9em4lpl(r!S+9{5tdoNA~a%0;KK|0vipi}hA`CpuFfq;(Q^EaQt{dGr6k&biKI4?W%!fTVd$WA%G#0^4Hy#1(`%@sE=b!(NTZ|w?p2Q^UB`y|;c`o#t*g228X41(&IF6~1T06s5)$k>Hdv?e;}^te#QuVCP^3E0W~wm1nsR3M1qxjnNLz7Y|zF(8?~GSc1bzmd`oIXaxLKTSta(`PhAZ=q;j&x`ykAP4$wBNrEbkf|WOA!m28d$(jUs&6W-(0u(UlSzsn<~xcd@aEi5@n75SlZzLXzgis&qs8l&(;$$y(WsrhM7S5Ct|7>CxBZ-3qPvPKpb7;727dE)P;V4p*^4sP#X-#}DdpAu6|*Gn8W!kvj140Zs95!*t5T9a8KYM$eyFn@Q?=RgGzb^o$`c2kztdbGH`fQIJMV(i%@455&Ty}!yV;2lSH<`P^^q(n=kiC4HRya-tz9&3x#E)SJuuY!g~Kc>s)t!<TipVN)S>J!!H8bohG!RUJ6uOzKS|bR0F|FgMFLh(JOX+BDK8uQ$jm5t7D=QZpoDN>j~1MI;3a#r%>Ms^G!YM&6DgZ=tArn;`bZ*x9q_}Gn1qMcG%rrtIEO*TDbWS?p{U_RAc?>{)Z*rq4USVU4qWE2l+Gm5k!7Ceg?|V$4b&YE1OPskyU&UPU*^FjCWXiC?@4n0`JIS(PYKPBeG_$fodtjp_o;;0qMl1cgNgQCTwjX!+yy5@1{Lu|k!@>rw3s||*aACR{h0P@1#%5IBm3Ury=6Nq;m@XDoTp($`{`A;=AwAspMu^DarTUye?^kJZ?lSQNsO5m)att^#NfM*Jx>vlEhp#d-iKI7o(Zey2P-BAcIc3L={E;scuG{BpT5;3g#f_bB;jug<Bp*BU)>se3t&7cqEL7U)Y<(q(pkPN3&K_K#*_t$!)P7BjAGUtho3f3Li)X$E!{NgR4@u|Rj>5zk!mtAr_&e{=@qdTX?d8IM;`cZjAGyOX=A&fCztCI{k~X-bYEz_Eqd<7U(^V$0uf3&E9G!w*_oJ6nG@{NfTPb2PWM_~s{|`LP>^#s;r1Qd=j@#CYT|VC5PLMdLrS})dIB(%+CaR9r=MHHYm9cMr3@ZqD%!G)3*en+9(041siQa{&?<xhUmm3iX#^$gq9q#!{~KLVBll$AzBxdg&&Q0GL_5R(VA*a1yj$F&y*QBj<Yv1a;<<&ZwkqgT`p$a6u#=Z*@esv3;L!aflmiZcpb-R<44L{X16C(tNV{{whh$j7g3+;#IL{?cz`fhKDqT`^J3hz*&m!Z76<mCDzAU3zZJ%4<H)cC$`{%ZA>P?Mu#eIa?8d){m9HUK4G_sW}qj8m=SJZvl<A2NjGe2WORThIS-N4(6btyd&U=;8VWiQu)tSjdxL$ar76jr$xv*+|YX!ZDnX*`-V7y16{3Dxh?H<D}8Pzl3zJ=lJCjZeomo(~LaW`pSKS9ATOZ2RGFQVdGxAjY#49}-Bxn=gbbBTT+J3R{uZA+?JtTJ2J5gwrHoxcVbJ7_9k;7Hza*NVI4P07VTgo{KfJ4ET<8-Q?ry%2*FQFy1Zr*AFOZcU@~k7K>6a8iFR<9H29IqY#{okD{Mug4>o25LC*(O*cSG4ujvz1^{VC$90yyL2Lt}$shL59C{n_Hb}`P7NJ&b?F(C)@kyVkHN5}*>eOKCZS-F?Usw}@MoDjU=O$CjpLz+0d{0G-YFa_SW}jNE<wMM41lC;8T~?hQ&z-h+rH&|-?t31+0Qd)n8MYjuSH~FfM_50ndKW)#ENsL&3W5OqbZ)y8QY*`FQ*~XuqI{On=ninWJU;eU<aYZ+AK%8&WPNHY+3%MJi!o0|sx+|Vl}>+%`k{+n1B<M#)Hb{@UN)?PCs@58%%2a5vF&(pk>tu-RUZ#gB+dHEJKxHwn4fVc)NU@jf-7$+8<w$mrX_7m5eIGQA!9jdYm7|4G-(sl+#z&FmapAZ5suHL+~?@#wW(StrZhSUkxzxLw-<!qSU$ER5Oqu^^;#SIrWdH(V9&ATfK;5woSEtY6^-B6jF{o<*e$H4VxInMZ+2CYp8Tr(+?(h6cURAKe(V4@TuQ`_4`Ohwx#J-g3D=cc@?VZ4RszZ~s7#G;K55ID(V30ZC!0;O-dTR9=v`a$4V5ZBgb?5zqwGEKe9(we`|O`t1$t{HJ>PCWAQgbY`<n^`3Z_y&stRI^)wxDP(x^mX2Pd4r`fZUydI+1m>#}3Fgkv#wK(j$9%kPGqJ&g&X;7z5*P81w)tC9;r?ach?o}VDuTfY_Vz!?bY2*v?uP>>iHNZYJCxY~}^J+mfc9I-CoKHxT!%U+oaFJ3Lj;18jLHuRNgfrRb2MXU(sYwi@0+eI|7|DR;`Wu<6Z(UAYJ*9C8cPnz-$IL#`b)iD$*wrD3;V?hcJe}h9M9a>}9zzNQ`GS1)ZjqVQH<|Zq+TULRTJLLqLjbb<ZQ$}2JVU1VfARltz-zy_>;H70`2Wp^_z^MjLiW>lu1TpEJGy7?N_7C|Uu68tzGhIf;zTc!%Qy}2A^>I9MzY)<K4~d@&5aRf|z&kC%pN=Bq`6N4%c_|rgJLgeW<iki!w`=x5Yf2jS&`?A)eK<-gtgcx%Ooe8Pm1Cnsy13iq9Rt#UF*m3!mfdhFizyBlZYJFrNAUWS-rmZ$k$vmbc48+|L7zBZ59+&2@d&lQ;6_yt4fle1n5-7WuGiEL{CYB*`TPyMHU)`EN<>ej)tDjw47goSDE&3GYSdXvTz<s5OM0Oh0b?penoWwvgK1vE_MArB+s$=HMblq`)QkpE1`DeUMthn|{*p6>yzdL#eZLNVs8*L`>eH*vNODtSl{u!B!8^P%{$Weq<vb^~&_~$_l;5S!bp+{LVe9#3Zqe>NXb5UgzBfc$JNO{9hsK)?EOjVrgqWi)6O&j3z*3>aut_Yh86d%Yb?DKbX&rR|6WVNRClZaSA0MVXeg#*;9Xen{hIaGD=$^?0Ea%y2$yjQ}ZK4Dq0k5J@QOIxJ9P*IA2uwiPAa#bY<XUy7S{-{<I?2IXKUV6uaKW4-2W6<ymy8UV>}^M0M7+tt9@r3hgbq#ZF1>?Q0b}flJEC0;driD`dI=z)MFRhIvZ>f>5(^+Tat(yRTKMUB2ZY!M>zI;#$L5eN)*acWz$+E>@QmdxGu)09zWl#Ek={2bd!<SqZbOkn;N0VHWs(?!!PWjjRt2Tw+hy%JT?#NDIy8BxC&S&oxzArp0Ob8@8QTl4!j}{A?d1jc<|)|X2dRx~X#oLnW|sTRG$N1DG>aq~FuzeN5l=P<dtpPAnXu~%#EEESl<;V|<T7P~s<{Vz#GrD7UAP=p9f_3`b6;VpTbkKJ^GzXHmvc1?P-3FR&vhd>{MHmAO4f5U(><z|k>zELPUsgv8#arxmfFa*qViq8DQDiPetu#0DU<UJ#EHIeIZgFZJs`duq?-FlB^f5B>&yRrmRK@co@)-x{$vB*ua$E^G*?Fl2fCzRWbPApv;K^joW@y(+t1X;_Mig@0l%sJcPm`6^L>_a(ABn5GwNjKJ9V%>P->g^&}*iYPihVS5e;%_E<~`5O-x5p!0Ug`!l$3?*#<1QP+}+=##~m;lV#_!ZxS$ua`bYLjcO{HNz$7wJ>q7j=NI?|24)AUy0CRx14pi?F|M|u&*07x@x4tEbBW`KozZjLTA6FT)jWA~X1h|Ka8Xv_NSDV9U)@RVMrQWiS)5$M^ns+<;y9LJ;O$(Evf+Z*_Ca-e^?WNC#mt>yoe2W%>K=AxroGM1B;MO*+NwdL{H#zG%==k@?SE@<a3;^LD8q_ZwjWVv2Aj8qMGgrGutIE6{B8IXOcP+MKlWg)=vibDvXs-|+jW8zZt&MQA92kq9{8r774YMdrjJ@wSyMDH5(t@#UrwX_JQ)ITD40=x+|0xqJ%o@GU^fBmyN&Q;+7m8F%~-m>QE@wi*^eK?oeZZjZReEQ584Mr1AGKqR&dRWt%uHKcyuIH8A+xm@G8Q3I%EuO0@?j3?wp2r%w;-Bd4UD>Es1Ii^&GXCdCY?IYDIf0$lovdJk`%cG-$5rZ{;RNJVy0#HHoG~rF){xVvy6m3!gZ0+b$i?$Tn4Wu|Yi(vc5%f_h)@bt5zR(A~L#cL{ra7W=X{Xec7<%^;thicu+TUI<xk31&RkgA2BW>%{2<}fVzMZG`15%tIgh&tGX^fJsF1}w$Q$mf39|5W^`GTi4;V4GR2a8q(Ue_?l9CL>o&JD+c_<-MD|jXqj|i_gn_s@OrJvO7v7|l#o+=No2ZfdsQku*nt_VzPH=Y-E*S=m&&q_op=-fl1h4NHpNiW5dBZJ4THq{uu&Y<;o=?vE21aCCDyOC}QbgitQElf~OuTWbIuC=}P~~m67R~zbEB8*5yz}lmh?c!&hj_j8xw)etmc6n|9t0i--%Ii`yD6<?oz3W=9X;uNe<dbBSSOcjj<qU&eZAGR9g6O8mPm;8>^li{B7%~Mj-4Kc;_Zkj;38Or=^(g|&4!*y0T%SNQ=ao#yOkGN(fRNCAfgXfHOqWARjFv+fL{<OsW+*&!BAzuVAF95F~PR|Ev0)PkWNKvQQIg5oE&=mxCm2tA3RLxw0ar2oXPl7_;<hvqM7V_{}@eF8}nLgNs5%RflN-$c9!yuV@>%&&Z_|ZOO?_C{3CL+9g*%pLOqpA-PV%jPIZM6<l}@UR}Z;BJ<f0nDyqUf`M2(X1&IORc6ORg=(7!0kwst?815C8$1rG-H%Ig@?kVsn;S4(dhbf)ZbzMLA-CfH-dIa~3I+Oo>P$~#E<aO%IpZ4qo(<v&ERh3i9vx``bwUG-l5>i=33kT$wQQ>6FKHSq^YE{`r{V58GLP)X7)kcv=#eLZ;;I@m4K3~UbA|;<M5l8IaSt9$olRJu!p++kWf|Vi%=Em_=hKZ{e?^*c&0-phn#nuh0X9wZ_E|(H!NxOuWl$;?w+>#L@{OG5CH#Wc^(|t+gwfxIX2FqCf-r~}A@lJq<0G6>PlP$uy1^9E@;Z1uJ@du39nKXVU*ik*haCcJ1nkBCa40*YTxs+<)Rb&IMuSC=8YJ;t>b^o;sVQP`8r$Pc1Asjbii^Bv?Lpi6B3J+^-CJ+~TCz~-u`YVUG+s;Xd*!Aw5Q9UuAKQQCP(DZ(L!&ftw0?IuA8rc)Qpg;k~R;xV)g_-0KoUn*vnl^BkZ9~jAB2%*O7sh6VZVDXHV%xR}dhn4-RdGjN)CEkzPehz};#lT3!~6IaMomcrPQh5Sa6^q;d-6`!GYR4eyu|Tzt$lt}v+`uom=##T;Jxuu$ov!Yb;}=U^FQdSxDM@zT6E&xWwWIIvfXW)wmVV@(zlm<&lD@PNVh<l@*@iJ*ng-n=by~kvGgq-<e;p*ZI$i)zo%(t7|bcJ)`ff^k+rMaX@>B1BWMOeHaOR4-eTl5O-zC1VjuH<aggiq1}kHe$YSLkI}HVIoCq4JAXDHzH{b7}<M_mRF@wg9xP+hOO(s*+NSL<7pPEoVNl!j|5+5uXxPjEKC00M^4954L%06z=d0Cq`hR531!C<>21_+_8YIv<{^cGMPv(~B$02e{0O#p@?I(>~SvL>_}tnFUg=wMD%clrb$v5xkD?nmD8%Ldk8dj35O>e@L~*~@{3?Mud`RPkmk6SfJx-OqAJK)ri=T!YQW#oWdwfu=-q6f2sauAa1fiuGIRYQ>a3E<s6F)+>TfONu$0Q!C7U6c=&Vr%2(RCI>qxvkRlDN#cCf&2zq601O{PAG%;10)j?mvGKFYC7OdOL^MLW5A(JqOh0Jg^Turl0uDJ7Tx`_2<a}#@1S#hwUgGFOHQaT6gOKb;U`u0hNcQ69M`~kvRf7#RVOVDUh2~&K{DSigQ)=weY;|x`^P`bv_L+>vNi!HI#W`^}yiqilmeahG+}ETf)NB>XvMe;ayqLSj+Pf}59MP7<)hNXXqbzSSxvu#5ia-d4)_AEw)k0wzerD~KotT59dC?eA?R$OT4lKUp&97!hMQgb{yV7*iK`d<Nt&=baY@UQ{<#N>~t+=o>lNI((Miwy_8Za#m%CpE+XL+73MWaP=ORW!rgXqzYyF4B&Sf1tRGyq~o0P)ffvDH~Z)N~*Y$dk1T*f&aQUA5(^Z)%`H9Utni(j8h!|K|9VY1)piM3{iU3P|922by^Q^F5T-Cg}ajbAQ7E7Il#r5NK*CzbrsCCsa_)Y=mF4uJ52e5$!D#6CWQjDH;E^rXO<yoFQG;i!r-cd1uEWr@t=sK7swsRw&3GqFnx3EfGH9ym}xqcs;X+CcBgkhhBt!;~s<W?yovQboZ3er}Uwc-MwXT{JR{nq1wE<i#0OLE(7A)jwzgC1H%WAVy4_Q`(FnTgy!D1;Zzg1>t=WDv?!`Fj|=_O`y|}$C6FnfGG9`+%LB%)CAoNaK)1Wz;a8050$`?bSyBXE_W-MT9oN5A009f|ONLS>aRpkGhiSlcH`rW(nQ;hZyv}GB)n1laUA`Jx1(M_KQkUL>)mo6@_Q~Ha2UR#MDlUM?kanuL&zv{`Xs^Y0c;Zr5@&#QoK+dzy^onn+o49=e1VQE?&eF&L#d1u?FvL$~Dq1y1wlei<xD+NM>!6#?P0-$=1I8HU9UN*v*F3LWzAO*S)l<MIFMB}6H)C>uU=cgh2s8)w+i0^dlJ_;j|ECy*po+RWo>D@X%m6K$8a5x)Ocg<O90-Lqq-hko#JjJD{$B-F6zPc@WFe3f2AH*u==58oYkHuFq92FheI-ZQf$I2P7I!oW4jH#pN{XQD0+p3SA*3e0@H>{X|ItgbTsEuAA7C>l|IhEy5LGkzF#Qn86NY6h<&h3@b!yhXy7gLImRmaCEy{Euv)Ia%$$qU+YpnQx>8OqsU88lYy`o|<TD&7YaUk31F9?CST(((8QU6x)hCib%Od!;t5KRwijnWmK1XE2-)-T$Kbsee!$P3_Kn?-J#yrcs}@Qsr(GyIIBFNBsH8l@d~(ur1<?nvj1s^}$MwbUTFnak~=K*6Nbzfd)VpZbi@J~U4s`EvyH*UrVZWa4Yltb6BRIsnyNA5^O(Csjo@=xuConRrP;aMKxYs=?<hgm}S+ie&H|bI_bu>lhNw&tV|u_Mpt?Xkts){ig#$@!$u-_&)Sv3rBSxJY7YVr^*n#r$h6vAEb1)K>UINQj|35tJ+&DKrermc4j|~kIeqvD}m%oQ6?X6UC2R7THQv7Z@doZ<Ip|*$`4kHZDD@YpWpZ6{b0UVMKZ;l6NIbwgFVJy`O)qG#HO`9C)B(9^X1U>t#ed>$>>vC9{{IfMz01_&^^-DL<|;8kWkdRxA;s9uKtAOx6o~2-JV_3ZXPKVFeNCJmOW7%eRsvsMk+j2<52UG0y&Gz-t&owtohDA|MOt3pIDUrLiR1%QEwL|wfl}WPkJ7iz&}$<e78V>Q5B0!DgEzowVQs~4p7Yh2Up;N!vMhw%Kx<i)VqLOgQmCwk;1Mq^QiDdu&rUD0zG{?<2K5XU1kBT()s3)+RlgC(@x0Mdpc%-1#o1oGI2kXL$Y8M?5k}nbw-Kt^nR=ceZA{>1JIMFhfS}Syjt^1xWrSGI!He=G6mygC`s#5^03~iwIVbz{^|M!=Lm&LKpL1P5rmV1c1#i@o*=rTHgT7cpY7|TG4uL6c|;A5K`gQ0jB(L99;DR(Vn%~JLpS|70G}^)$+%8}(h(B%n;a72I;-$jaU7~#buCC2BnxF-O)Ds9w72ZoaR^Amq^+l$_y`)o?gy<uZ`(-{@YTBMmR~)Y%N9T;ZA#1x@fmz}T(3pgvx1?O02nuda0Yx|pzuifdhWXeTv$QT3KY3rkh085k2u-Ge2HUW@IaH;#v?}=+Min8UdMc9KuIY1bAb9Ue$hZA{9BYbVYi+3#`EWg%!ctRuFkFz%#Iegk!-h!sju_CaI)~de%k*?4{r)B-w4^jTWPzaQ_HDt^N$_v)k|@4#_`nL;6KVq$34A!3x%8sovP4Sa?=LL<y{}b7p<AAVYDw-!r3AvkSwH1;0UfXts>veKcw_FJ)+~!b`;tf^u)_7nQ;);$R=-v?ZYPBPl*^ZW;@HAqdtK^GJ<{^gE#X-%!)}=Un6svu-gLCs0L8JGeNHcp{)gEFG`@5Y>pfc_}JK6(Yl`~Gyc{6B_js!q0zsTHYo6NdtNW8ZT21>_!e4+YA5Po*sGLZEP1J`gNdUKmG-J^2>PO1cUA*s(^7|*FB75EMEN%0-amEJrP>finkXnlx+w>;#Fny7`!5h{jq_7>6Bk_KfozkA30!bCw;!d9**ec|wPjO)d&kCq%y_ZbmIpSrt2se|KNEfBi*2ZWaN(%9A6}0@U-A|MrKu>$xgbfDrptIw*s_!+eHEbM{)Xf0^auV0!)QQu4Ad;?C%+|FYn0)-5`<QhF?@Z;?ByD7)__1+BIEY6kBTm0KfC~@=~`7gbLbkFAVH}-eRJ=N6P68h&q6#tGRirIuE5&1fXs^-w4z@1x&lt#tdyBB&{YQiCp#A>D%7gsgL7l>pMI_c2W3Xq1%iktQNSu68}g{*->D8Fx&;HcwcQ!qRteR2@-hC&QDdAloG9yMnx;}Kqu@14BIvoR1}hqib`(fMIeqO4%n|fhka*t|{sCQiFjvoAXuhR{d37CNI)&rm=4ksW%1GPJK&>)tdVThoAvV`Q=0QkPjVOe^BJg?WHRYBEQFq*;$c%a7Wr2xVM=@#LQI)U}s2DhcFzRQ<-hG892`f~a{IA*Ct*5c@X)l%kZO4Dn^2h#L@t37JACbL|x$AOd$kLlI2(rKIYZ3sMn!M{U3dxh$nKPW|_BSwtPVc`&x0coqKkEX}k3Pf)Cu4SiJzGFgChf36OPm!6t}XyGa|4bJbd)5=zNZ>tl4Copbk3B&U}oz_X1}`ph7Rkk)3=D>wq)KbX`DPb;JzQSSPiNTGp*a&(REo#zlv;NZqgbE&)|UrdEi1(hrz*ZP*RkkLKOgdw-EZP*b|K8J1nv39*cdfsq^H0u#{fytHVi`EyXJlYz8ZFsId<k_=_P~UzTD!si<Zr{Gko*f`CSzw=RR6dO1(PMIE~U(aX<?ks-^7npEY#YYzK9768^7i^g6af(MuMxU*!RXL<gSTU+^p<}I))A>herkF~;CS$}vXmM!2E&#+1+%hRl}x8ZR^zJG~(?^et?o-c{p&I|~~t}kBWMr}X5OU%aaTeZQV1DMG*$MDw`lDn^xG`ka=$)ZYVx!8{ZN4z~`_lSl=Nq?j<y!0#(rrRGptkypkf-2&+h{Jcl<@2nT<V1VPli9eI<!0rv{I~)y60_5iGkP|#JUd(Ku4>v!f7jN*1Q>LomE^PCoy4#IVrY^beRlPn1{Sxm%Coa5X2Zdvm1H4=fETYSqsb_52ij^QJ=|3{-oRH=VV>_5v(+{fb|DoLheVRRVppp5w^HIW38{j{=M-l;9&M77mcbk6HTmA6_Yb660luBcU#g#I=x>fIC1LBAWwTH09tx(k7}bP{`iSMppq`t080%F|X^Y+WK>DxJz_CLDwOeF`w22<D<!*eg++Dn;+IP*6SHncLfx8W59aHbSN_5Lt&R~a@#QNE?H?McDo|cd6Lyyv5-m0Tu0nSjc+luQM=vaM2@#;$9eir^u@-SF|z+tN&wY>vg7fb8AyRGTqQ+Pm)$^`!ORR7^DYA(E`(9BdCik_yzh%bI>&D<0^BHh27DoAJqjiN3I{(aa>jUt`2HA0srb#DiA366(7b)AWQgIDPI@RHLsIK}fQGv|T9o2+lUL>|+f)A{d1X;qgf{kE6i?kNH;8%B5W^(ru(n5zlj?T1NG1|7Zf4YEyb@*jvT5R{F*^_+>rDqAK{2r*V6>G(1TG@BXR3L0!5U4YOGpr*aNd_A09>+|f}C^|E{gcxTt@ylrw&AD6<HoFaDH&NhtfyEjXJ#+E+qO8ZLf27oFt8$`TfyJLV0Vh>dX|&tE?0}CKxBxqASR2@4`JVh~LPE_iZ2M9sv|q8}5D*BlqSODs`qT>8=d`tZXKig^pb>=WY)Q_WoeH~Rx~2kpB-`5SYYJ0ZCk9^wPk!Oa*Y$%r0lzIv_Gn8Tqg6iAAYgWOWi1SZzNb<2ykr3K<J!p7T?*veRoO_Bnb|y(l%iQrfk6b1i$bipO`Me5uJd(+(J&^+R*UNR1lBm1BVcDsVZNa=6d?AK3Cagz@(q`-{W9&qtK_j+=$^d^JtxeZJInkg{M!csma3pm(hCaN&KFzF9}Q3FXrqo}DkYJ#pNWHq^M#;`BsV~<MvaqF6=fAF3P^jS92!R#Jj|OkkALn8)yM*?MC}r0&En<rl80Z-m{CX)6VHYfL(JyP?o9938Jr1Emc6<)2~Obd)m6OsK{--R9s7h~#39>p$PUy4SX_Y`AO4b2QTgshHY3d?$<WS%8qJOZBXSHe`v5O)=B_OsicY4j`6AWkRd%B?_~9Pvy1{^&o~@`tIe}VUJUm4#0j|LOy}clt2UGtf`c*d})26QrK_5>q(jX*<y{MT6t(5ZYc4JoiI9VmRh`WBNkMls<UFIz@PAWeeoEDwrdkzSbJi5M=^O<%d@XO8mE<`zlMEGL8tqm@bG;6Na<VSRSo0bWMX`&{*kQ9RIURBLfWyz~S96wfLibqj<<AT7)h6Ro`v(DRQV;$IIV6KA;&Sj~zYj1;XnByjl*EwTY%qPrFkuk(PMz=?b7hASJXo*spgqE+ULzIUP3`*OCf`^^agTC4RSOI>$1XAP&th=fIbTK85e%qXOw;vcjr&|IHpKwrS{$rO-TD-5C%|~EgIzh&OpA%>=goq>r#Rg;pl@%BjK%qFWmOukvQGTZl4mdnnrB9~}%dHPnup)x&1aO_+HC+X`=)rr;&A_`;sIQUW8T(wRZ{XH)g6QXrJbMJjr>~!?ARoKf7%W`Y=%w;hMm@%r;PU)lbc~@Fj)Y!bF$+vQw&8k8e?sIbuPN$eza9CqC4WURpm1kWU@4D;H2Hgmr><HDQZLX$blkrdh0d*t<o4+Wo5xb}c0YvVB{9eNO=R{vLQVH*P<rPJL};DSyH-!f4IX0%01FlsNCs}mD!0D@P7l2py&@6PbYosv$ci|LsSm0<N@K*5V*z*}Xb?kT@bPL-(^)C=<hO7_+@E!>aTuH>_PBz~I6#&kKC7Z;=Pl<t{pKl0JmDWCiYEeS0)|w&Y(5!^8nzD^T*3K^T+rks8E>-m4y%p0Ft$3~Ipag$*r`E<a3iKON+_HIP@?!!K02t4v>b~*M+$}IY=S;KDStjmee%WE3Mp!T^Fz6Ag2rUdGS-Yq)0~>zQXhox^P^#g`jnhwqJ>hT!#Y#lAQQqP)vOAXmSk_%c^I;I)K(l7Lw&^g;d2d()<+(RDtZOB?XoS}dsp>}pDmN%pNoLP6MYk9i!e;hxGuhI^4Tc5MCA8wJaeC*ff5BZ>5i1Jzy`c`afsMdIN~4>5GLYNA1Hvl`U9o=op29>kD}mVXVQ}!mQNv02PqA8<H2Sei5)&^zj&YdW0P>+_uSLh=t0*!;WHXACDUF(ya9>yJ&i8+xKBdkc+<M6cRw3u8wiH1&}pLsq+mGr?!;BCp=Ft?29xV7al;f2_gmW8EUs6<6(ZFAOx!=h01$&1c5Dq^Z)w$1lpeOSp_s^G`~Erc^iYL!ApL#OMlYza;JajeI&l;gOtfU5?7(q4cj!BwR|ty3&5bYtOtt^AEi{R{PCQIT?I4I@>^Ni;T1DFTir-+q2Ps=iZqo<9I|1*I+}G;3@N9wzossC^UBf53i=YHq=H)9N7C9Wu`S$cUF?<wpDnK1LPdJV}tojI?3)E@kmt=gtsaYxdX(#h%=D=BUBRG^!%q0%ZNN#2qa7sq;+z)L<T;YVI@}ko=-wMvV=kj=hn$*j@uCHZ1J{gKhb*S(&xuEl}eUjpzH~lNfIxK7@qxYm;EMIi3{17>!mlApFZ1+Msy#OkpN+XTwL7SNug|ohbqEwE8SOEXQQGTU+t;fjiS!u*9(1J=9VX#6KQy~44fn7n9Ze+CVMz=J0WL+`lb;G$O)>N9GC@;gvDu00ZjWn=^<CMBss}W!9>*gy^C2YzY#G0xUV)yt{7jxsugbmkXx9ge3yZ9s#W?8lCjT=q;R6<PbE5#i^>b$&NYZ4jqc3h!SBI5O6QF#?KSb%tjLdrfi{~7at!Pt;qBGEZ~yeJlWLI8u|P{oHT7KX5WAc|?xDVVxI8p$&tJIk1r2fp%9dG`EI&Ppm2s7DpHK?X~DMe%@H|GN#6s(~UtpfL6EUtE2{a_zoiR(wtj*Y7$KX|`0huK@*RaKZtNHDlQJI;>is)>l)UjwwXrXI!&24d2{zByI0vB$e<m35gEd;U7DC{s%~dV}nr@o}5fdPVKfe@6$+e!3ZA2)qR^qU2@~NFegE`rFVhgu0`Lqe;@a)8;dqAjxmIcZSk-NG0+j{H79Vcq>|`ZHVYsbLF^74DY_86JHRc#_<<PalL%U;Fdb)nz?_V=a7%WaDD+IjbtA)u@#Nc>y$g6j->J)R8}}4zRQowP8zf3Ue%XjU@MPsgEuH=2aXl#BYr@7%D%>OXfwa7IOTkp9W2h>iw5IoBdL$wK^|a9@rQ=;SNb<bSgD*z)VB+PSC$J)#Pn7H!zbh0Laqi=$5#d+~o#(+*nrk;?ih4|#9(MJamzi<6=o@$(YqWRs`siG`uL_)>lj|Bos5HYegl`x@x2-ok5vfi+!hZT&1^DbY!m_q)>i28ygrw}eSa|J0#!ZS~q@=P8IQ%4^C7^*x`&IN5YUQ&$H6+P50Mc**B{wlVB1sObpnWE8_Yo0!?jpH~GeND>D~tBBsT(XL)n1dc_{<XSw2{S<n^u*H%cFMnN0vDxs)bN{n!<3ng0ZcxG%$~Kuk9JSPZUl@7R=C*`c4I4f&c)?Yp&1X!|{FjQZyEYnG5{4AD)!_@?`Urg#ggqYQ&*0TCY1}V7i$lmJrPy;R&Xch$#R7S}X2b1<-5u1^cERcf7v_dqB$UhA!g39hs(v8gTYiR#e3dkX*hA2b*L-bWDb{R}Goxq_|C4#C2CU+DzWkhS`Qzg5ZiICMtCU{AfyTF}Nx9lMsvEtI&w+5qWL23W%pkf>5NIT*-=bv8Ha*n)?4`Dme5;=VGCHo@mPFLoq?~F8L?$FS2O+7dcbE4Q7m8V+%Kg8fkC195Rw29z^$4v!|e0nXDgk7sIBP`7Jh;ktOLTE@QNRVq)$nnjY#Dif^zkLLF2*g5#p`;y?#h)NQaJ1;;0{7sUr_p;a&^Y*l4TA%BS|M28;hStVLdYSmPQI1?lFUMun2L3&g|A*Aa-wDMm2tXfjB>AjBF#RU-;R*>GAVBhDfd8{JR^#cSAX+uL3db#-wcTXq%`KOh85J|H%=d<+bSv1L=GMv;)QspuX92MVGNm(B=C~C0N?|<HowbI@Y2P4W3V*P18-Dpg-u5)TEhd^>P%iK=L5_*V=^U3xSs)$Fqd_bj)fyGeNpHINx{D@X?-^Tp#{F|U#IC5iywC@3NbyAIeLdOhvr?C@_hlI?F&4?)3#hyS=nOURt(9^B8Dl-*Gjkw<RkavXg%CVov;XL4sMSH2Xu8yl@3vj(R7b1~T*jQoI`9Xw9%IwF?hEDAK{KdC2-H>yH0PsPXQaG21L^_)Z*gw*nw{d=*SOHxLIO+J18g2ZVUXFZM*+Q<Z=?Tc*7_vtze4L+ZdQ5Uqz$StL`Fxh>7j>SV;F55=kz)b$b%fApQq`zK?K=WF!nGmB7M+#o1W^+xyg^24dk<V(2Xl0CYD0!<FcY6GO9JzA9VJPyK2{9&ogi)|l&|Z|HY2NAj<b^#=II{Hb{Y@{r2eG}HTceK(#(uB1TQY9s96=v)HpoLUluF-S4_4U1PQs_e4-Hyhv{~9I~=tcieRUW@}Ge;qrp6!MH^V7wwpkCmWK++uyrd<Li(=r8U9AEM9_k|(Smb_d60e$+;C><v!6rmsJP-1;1d0>dZZ)8`N`oWgETPAgnKQ;v0)P^QMcec|I_2ovUr`(>`^s|@tjf`G36i<kV$_sR6p_Ypadln;I#m`+L+6dVlZ^l;qri;#yJTWM?mMF;Sbq0^fYEWuwL~g5}?nuVC=2%6f}7B)i7`V;#4tS$+Lkdk}n~)IdGe7a_hm`iWs^abwfZHx0WM4BD@4iRszy~{j|iE)aW6q2IG&yb2aVLV~fmsfeNj6^yfYh1lpa}o2PXq<T+Qw^yA$9@QWemUY`Lj%(fGZAeW_px!eV<*Zp!Q>*erx$cl48>(n}(rj{t;E^*e8U_CTjLrYZ`?7ne6lM*eM^b~?5h=f(<IZK1_yWE7K?e7MAeD?N^v8R{P(5WCpte1&%!j*@lv?p%6i%xs!@5O{b#FB}RB`E29H6aEss(iwJyAL1oO(XKcde_@MXCtugOVQjd*x^yZY^d`fDuhwFbUfyepL)66kYRMZ?>R#!B!+!;4oIqxk3#{tHqC;$rC3K(pA1%yn|JxA<#3RR?X-}qg=a0TW9E!P9=nXS(k7eLN#I6&O-=MoW}XUel&4D!xI}dycO`PxZj*?TNS$wRR^fq=)v2~2WbQc3m|q2r6&2bG2b9*bA*zh^f6oAdvc2!ROp^cF{U)eI?msE%#&bwO;@(<t(3m&8-CQnDJXwqtjln(l*k_Th3Fe%?o7a_6iQ}A{hwkqc0kXjCurnwaHP_5e3fS2hvY7)QF`RbUTOOU{(}6zpaHk@b64?s8M}FAs15+?jl7o4JUOKz_A;7^#uew@{77(1PdU@C>Y&u5T4O~*2ZBVe2G@aNz3pRVkQ;lhk5<c7WH%&iPup}-yotmS9)ee&d^T=~E1&bS)0WmXC)&V(jBv#C2ep0Zo)Zu|!6DaBff1eX9?29I0@8d}r@_v&N^mI<JlW)COjrHPPEWFmMcJVZ%<DQRI0tCJU$+N4oXxklYoiyljq6Z20LP}ynB4joSkr3p~13~>ta}9>gjWNUHoKN8F%}?GyZ55nM<qx){DkHezuJb`?oi#SLwv(n*Q(yF17W7cAy}|kX0O~&FJ#K647w<3i6QZ=2U|sB^>WLe!vV!Q^D^Hqvfigrp9l*SbYG1_;2>$r?<rM#++6@c6LZkyC-k-%UVyI@Bs^>On=K#dh)z|t*D49VY5L0Ku8m=wox190sfqEj`6R>G*!aRst4<hpA?ozv(<0D2|bXY&`0vmDSbuWm;1pJw^Iw6Y%<0||#Ll4RTjg~C|n)A^vjf7cHqM8y<tddtmxX(8Y&NNk4Y<ljhVD&wT*$({2_;K=gp=gZqJFdb@#D$RI*AVgkqAaP^wY}jGL9`OC&w*F?3g;}sD5>8Zej0+N(Fii(;q5YI3O(k7_LwxqAe0(eyY3(4Z=XGrTA6yp$X6wdymqFsd;H$lHe7nh)_O57+=*wP6aPfk|0Wy;cQ0n95u`GlI`wM;O4S62!!a3I4s?AK;2Ux{Hx~nNVXM3u&=w~d4Cgi35D1XXRzgz4kXN<XISPH7!N|j2o=`{z3kjY^2rY|F5ql@yf7tZ57SV5H1>zeVAPO&H-JqDqvqIrDK%Dgof{j?vtd=CW8`~{<We1Lixo>M6T*h4{mvGe?$wV#hMK+QuUcl&(zr19y^~0&swc~Pp*VI!+=7=%-+HE+BfQ)gLF!SBpO!&zWI8(?K*CU|Z{p}%rqd^zQ^+aUBlQ+Cfnhj0+F1%Nu@sI-99G;3uLgY8RM;Iti_N8|U=$G^w7Nf1CKvWFTw+T;Mjlx~Kk%X^A7`k#*|Ctm5CzKwp;IPffScega9SHY42%e9#t}iks6VT4T@TMn5V!WzlLx1<<lBEABT7>1M^M72?-e8dmw4tqhLu#46QJ9TsR}34MOdLqCNtFPO2S9=#7x6%RuY90;gV0(W$l)jVLKR+Z@=n4jc&cuw+Oo!7z~$}H@Qog&B|x=X5g-K9hXn8iQT-vLsjh2PeDu7AA^y&i^;a{tuqsn<N&g8D0J6<ggvVsg_eUo+hy`#FkE4n9JwZzN`i0LYW_lpMUcmA=SXZ8;*ks<>={k2<aMJ~WKgsgz!0RCYY;BJoh72qiOUi6+Hq%p`eCdYnda|jXzr)_OkorBr-iu`~Ufht;&eidinwfKuS0Io~jklgJ3Ijd~hJ-AM$7L5p2OFl3+azY|Lo3UZqWd{TV=~V*w5G)~2>}Es5F=&;<tP4-`%X;+I-O>dz0)3IYX{I7`WRk4*-{IWA}o!;+g}qJPkItA&GrlSU)VyO$X)N7mHmhP2c&$=Y8iHmBR<^Z&)I_kIF@ix6j!P33}~4NTWW@uO7L+}Q=dGTQjs1>yV4J3P4<+T31ds~a8ZM=v#R<-E^jH617UZw6s`t8u`0#EQM6ySuu34!FX)R+Glg~v#R!|H%T5RK$L_5>s&L{1%xx9L;+?;eOV4WaO34|a_i1z0CrN<le)odrjAut+q1*E-J^lg1A#se_%6!;tc|p*2g#I|kr)MtEZ8Q=X$TMZ91hy<X&tLc*-satDOuJWtJLOhDdExk|c(<aL)fAD%A!?e^LgxCn2J_BvD9H9@B^5`Wu%r^8M!QA>ERX~#VCjB&Y14a5o<#+nyN#PVWT%YrgKv}28h+g}T<(=X8Z~Jg$&f0WIii-Yf#lRg+~HiP4Gf|k2;Xcim3F*ep}aNWh$s73f{nmJ;+|DJG5OweD(eSe#OL)uxDgt}G2Z7%uF!{C9Z&L479&*BujsnVcc@ALZh@AuD<y@{a$F^Typ~5&sqw2T)KmYsD{8yJu}W;nBy<XlYfdh!sja-`l6yH$MKVdt!cF$@=uHcd0gQA(XSkUTyzer4zpj0UnwGkk)l+cc^I!unlZ#DvuV|&<HRhlGV-mRO0Xvmd{7(oliiRY%C^ohY-lT3`MgEE%`i&?IBn}A|S3gPz=F>?|xu7GcJ-y~kEg^t32wFW`Pa7fs9L|JIK%99WRgiOcz)F~aYY8tJ1v)kU0!qzrAe<kPa6XHT5WbGzt)}eN2?!Ab{#C&b@C1J7B{bRwayNdl`sc0g`O*P{y|3Y2Z)jFhSY}Br(rt{I0Hos*2ol>Y#X)f~rZCh9Pvv*Zmt2v{c4Jx@>Rn3n{WEwTp-Sr}R+9_UCi#uUkzrvnoF~HO)uMA*-n*wBdtwgjhIcQ7>;cw2b|0Gydm`Svwux9!FrvPdx65q`jy+h8>>3>=T*=bt?j^<_2TJ;_SqkyO@7=t36zhT@a&bCXZwwe__dw%E7?k+0eV4Png>MB&PbbuZ*R&d7HzsdUCka<ntLSp2q{^Lo8V~Lh0TL&$*xu0ULUeY_F=jQ&2Gj30nd|M^s#Vgf2e$&9^+`Nel6c+S=e%w9sm(n;$@cvu4P7Sk!a;vR&W-Qvs_E$I&sr6!hJ6|@p1!TP%>;CVJ3I(8>FVnPWC=<GyUB0pvz)H-C|>GO+}AX5Bi@Sv7~OhIP8iJ?Jhle%CQPGct?8PT>gxdv02f$WTgubY*?suFUr1Wg#Jy(vd(P7i%&v}s%fTplS>X~_cA{Z%BGK08zU=nSSj|Z@Nzsp?A)=}b+<UG2Eq5@!rwom&s^&<>GFf`ELX4L3X-woVChHY{cuSAbV-AnM3_P&&;cz2Twg+^1uv{!qu#3mxwX-xRYOb+bHBEsjF876g`{Mfh0@3FcQ#A#Ms5_z#Q&;srm-pmd=jjmj{L%`J1_^fjN-p<K`Wmg-p&0vU<H+7~7`EGH+R{N3b0b%pD1c;p5V~bZ45dJ8;-iY1baq6tEV8jc*=sdx;CT2ME1qEii7XD4fuAzdEr*OFO0SgPiY6HYp~amOt@kLCd<a<#Y<l8y_MtOExJo+{DS7B9jIIL>cwu@<e=E#H4aM?sP^!g8Z$2_DPy89zWCRo&8+l;viB<&>w54}`Pq)BaX^PeE)UotUw%MMU(EY2tfdX7|oO=Wtc%{;4vPkJ`2ZJ8rkkH^VCioM+?hcf&QQj`OVKmkfVeGdG3cVE@V$|w8C?_c~oEU8wacl?HveqTteU3>9V?|P;;?`_IeB@#VclT(@!VZAzLjNDi$-uPg`lRW20eI`YS19i5^0?zX8=G`wdcn-P9wtX{Kbt^|@OC?Kcv~AoF{;MtXHIOhWBhSD4wxk637x_(`vH_lj>A5wm!XJ2KF(LGACq0KUu0FjBPnSdrYdbs243>v$0~ot@R*1UBSG*mP;AcW?C*^HXo0PcOuJ~(>d^V?zE=fZu3FSeLkxwNtmgOG=|(x_wX&w$ak*{4EcK{<bB-BwkY6+8xbjV=@Pp4E5Kd2W(Sat)DqrXiYK{$*{%8%m5q?ZdE=o?(#%D+b8PS-h9}WC^z2*{C<$oCzdnO9969Ol`IE%jE*NDBh3}6M9FB7cuOEch0V+I3Cth=W7-*=LLB?XYkAgi$ku=i%_dH;TRWT*DrC3FrCzBp{wX0Y#+*?A=BSRCo7_*SzAQAoGMur{vXfs?QyWcOs}5I-(9zAYBKfk7k2GHR#?-u$=wiNUx~OZyh3Iia!GbyP_1<^CN)uSwxljkmy5vv4IGGLyo=Wi6PoR*zQq6#OJA7joE~#N9RIqS*>SGEC8e&45IE4KbHN?V$_NocYE8$U<F_R<<&sikos(m}Qn7_;7=(Up-Tre@+3RwC0=7fjW67og?pVL=l}rUXnOphPD}Un=X77qJ$aF9zZ4VAqmn(o?icQfudV&sHq*SKXZQjQes&_kq2)}KpK};u2ku?{&_eArP-VgXCkAh?#`$Mav@{S+$*@KAX>!=z7{3&Ukj@XiU{ue0VfuR3mj>4q&SgNp?k}$mXHbac`Ba4lsQ+2G6F0@z;**GDk-BQnJOszcI;BGp+Gma7&LXT$kbm<1p&J%kpVE>*QiAhia3f1<G2BR_{3)GzN9hUFBTl7!iGuhNMxl_W%#YsOrBVniOQm#!-FY5whvw103FqB@KIM0b@K|CTMZoh!}HDPe-4oRw>IV@GO@$!437w}=p*t#m&M?!A_Ir6Ty1u5SqB!`Kb-}7n%EQ|h}%*CDZY>_>B(8c$23M}&gNWb?dB?g2X}g}`<sCy<}}^RceVhf69n-+9s+@YSSY$b)t-$S35*A+rr?ysf;NjzBLl(u&Ad$tlbB!(H7V*5xd|CBNxr;4P4l2zjHQm9CXn$=LU2o;{g;}u7JSE&dt@cei5$o-g~SFdPefc_3i}*+1&sAwkh0>j16K@uJB1>K68l&Ig!+e{EpF9JQ6;`0g2OkmzCN&j*85x2RvfRXxv990)WwgjvSAO1Jgnl4;@=f(%Hqo|rrFbDae}KHRr5KIYoQFeRea9rjr1?o=E6=o-csv%F^t}WG1&A*e|5B+a|h*0A-b3ql3zJtiKhNgU6-W-3IwJTJGd}Uf!0n)XEc`2Fn8S8#X-3?U=neb{VWYRs<M=MZO0wk?IWoxjY_LXz~B+Wfl3H{CsN1F)i0@}Qa@8A9qA8#+dc{p?SkCq6tk_+G$W^fQ(7mm^dk}4DH8*qB2NgHzG$%-Mt=O$=ptK3E(IQvwJU1;pZ|YY(+8Hjd4-SfdFY@3X2;;Jcd(MAjn33v-j#ZHPB;-oO$fM6l2b0ROAHLK0UDy98#FMD)BykqLmUhY)b<m#p-=Qz>=Qqf^GQwbD}GJB=a&4*vr8#cN-0HtDI<+x%3)Am3J0kHuK}n55c+ZlNOa}H0p03*pDMLD7>iMm!f-f=!B7_rPcsiE!f<jQI2g=>krxbQ8>vh4u=`+P=0vBIaUe_0;pX-b$HIkqI0=K{D8H0a)#d1<CyG2ASIw4<P(lTynb2u_(SdX@LY^(WfQv=Ra^%I>`i0cP*j_^uqnPdpGd&0^zTRF*Qa6^$gOM1}0*Jb+x1}=QlbZ_!|2<F>sZy=!Xpw_N98YFEybdIyiw3Six&;td5miL4LOp~WKSN?uFHxe@o6PN!$tZ9^8Ay&Ubo1Y)`xJWLc{8Fq|7`9y?OZ74X{Ckl4&xIuk`cueoZMvTkG|q6J|(m|-oLi%en+tTtyI8N9^SOuJ}Vg6Cn`gdOq*G!EsDvqNd~0)!295BADUIce%Kh)4M8!9v9W~_u87qEJG6b9Q`}8opNk)(_P=9xzE5LZ*0vq3yjpu{`_~*w+w1=HeNX?n?erT{2NJY8gAjF5A2hqOMpsq$jWPf8;zoD+-p^h6_k9#IiCVa}_gG=acV&^Erx~FIK0m>KS0De#|H%0tpQYhQm}W7NugNAX#<lZkJqg`g)%X;MC|Q_&%=VYTWoQo<!rg<-ntQ^k&k_KNp?d(-f=<_FK$c}Zk!MYmVrpGwJj<Rv{89?$2E^pW#qY&M!_9vf1wF!WWN^4Mx8CM{6BO=T#$K)sJ<;2LCn#Q2rQEvIC*{>eo*d#y7Ujz<Bp4aJ`><i0jyT*dn{;UVU*yK={igOzg^ajPB#JcBkF3ySUaw~P{FX@5HGrstfPv5}!B~HbElWRa%7is#GP0rS#$MlFY1dIG4Ek~fEl$}t!G9Uaa-NBWfJmd+n?0LJg<#QJp@LEsv!cT4((qLy1S+PWT*IB>ca!jtC9GqqA%yGHb^a0{>bF%>_ILt;524has_Xi>Ywc~eZf9iXlnCJv{4Bqo|1hYjLUN&h_1R;4+lowtiiKi%?<$o_tBM*IE1PK?boE@Mb~G6Q@PvY9xm|9f_fyxepP}1z=&;wfw7U)^={Fv2q$oLTzW>q2^TZOQ^iML>M?i*G;8W+AWK5oG02Cz4LIqE{41~1flqaepg9zySvPdKyL@_WGfe6ETY#xbFUthEct;+5Hwv&5#Um9qwP(J-wfpD>Z4R<1d{&NNEw{>&KoBjk_y0!uL=MaOYLPti^y_XR?tzYTb{^eZq^sK%?-MJ1mWY-i@&mn}UG^CoY*gjJBxmn*=HL*fBNYU2~cc<ql7N_io<d=JIr}@<t(pFQ3qdcR#2D>@dIhZr@;GJ73uyPeDrwAJdbQ*Wi;#*v$3fXLIDBoPX&4sGPO%Cd+gEXpCn|t(XlwjBYNTtAKzyNiHD;5aX7QZPM0J_Hz`qg(DT~i8@Ed%nQb@k8JAjtY$<L3-fo9Hs#o6W0g?63O;gM?)7=C<2|gx1G-6cCmNV;(Egj%5Ih77EN{B;Q@cmrq`7uH2TF)9Gy4h3|SB#$PR9Y|SRZbInkc^QQ^wM;5mAwzV8roDbJaMz%wvC?tjmn$2ZNh$5@!a@}0puU-)9e>ZE%%k`!k8#m;Zot}OQSEpA5fkA_8<}x0&8Q502gERvhCn|;UxO5msbuJz&J30%~i8Nd~5ym4ioxD(9UBS-BO<mDvhG4dzFEaI6%PT8K>~z9v?B$sdvAs*vCzRlWpD?=U4SoByo$^yjiW@9KLQ#DP{*^WWyJr$mW^IEFGmhP4L%X#vRL079UpE*<SdYE{#pvwrD=yu-TVBKMW%akOu}j@Zbm29(IkhoHp#Ev3C88gv9XO;$LytAGP$Grh+au}mo1P_qW%;dM)0MbF*iKh}AHrStt3Y3U%&Zmd^r#X7DiWFzyLPPz^?AS#mLe7GgMvtcUlc_&iU$rTE-Y+7nkW-bvaH*+==1otC$+$zAbyhim9^cZFHt6muP~e@ZQgAy{n6#+%EAg|S$fOUQnvY9f~&3b({6&>l<8F-<z>Ve``v#;kxI%sZIz?F|JqWvEyqONcN;bfUoT0oC1*Fr&o>(vsNR@1-Ng0_MNvg!0-E@ViV5}d`D$n)=u@LyDyMM~iD)_|7Z)^AL*t1mq79e;QN%%kD5$TH+bAM8Zfk^2mNtVnm(*~n5orj>Fv-d=C?^``S&DTqFqB#e0?7n6ds~SVd_X>`Bt*gIedO7^6;eN<HhnxCT^*r}G9wP8>C8{DGq3w8R-CSPw{sNO?~qmL2a^q`bhYhl#X$k%Pyied5{^U?kw_wlNsxJcG$IPvh|eUHI2q1DL<FG_GYlxe$Vde+G7}&Gu>!YxD5}LPD0Po*<-zAA029Q~{h0Pk&{oACr$9b19^~Y7eeW2x3pa9afG3p_S=e=V`qldo-kZR@S4Zn<EHph%nGratAv2Ym<$uHNE!gAeRc?u^OAh~w-XBXhBay8CXBln!CPt_!g2b(B7w6A3%6engPJ&%+O;O?4C_`;5zy<ge=F!^e^8ik|m2ptNopqw<SmSP9e`mzmU;-BCy756c-ZaQ6?S}BG>#L0J7pL3I1TNna$YPacNNhm_;n%GW@NzgJ*(0<?!*lm1wv~E_>HbkmYnTxK11C2hEFm*z2SA(XzkHf_cc``9#f5&+pkIkQOr%~6i{e`b9j>A{gc|JXg;Q}Ks?H{kt^-gWj||zet6}!U%J0%E3dNzvs{>1XmU}GNG0?p#KH+)Zxt&yN`yAMnHTJpcN2PcaE&hmx_w{1Mn3`JR#k^mC3B|><SYRJZ3sy&4{rS+*-e6hZqTPmfZ^fC1#8@D+^Yzv*jFg`%$m|D^SEPo-a33e8<6r{Tzc@Z5fD|p?<FN+sVbJub+MB0)F&&Xq0_5sF(L;$Pb*(^mzv7D^{rPh+nax#6<9pCUDI)mahUGwy1*7EGp$fr(CiVynE3pt0n4Dmht|3X06h?&8Hl|Q8dztJ(U`d(Ab6+8|OX%@<PB>Xh27JTc&s3(#i=lVb_#+9xJMxtc;CXSX28Zlio9?^snMkX%m?W<q6PMW1tJKk34hg^chQ78H1xm$TAutL;UF4(Ssg3sA2`OBGO@pM|G^aWdFAL1)79H~%4CpD36(&(~QpXxRd7%h?^*Bf=C;8KMvd>fx4`_4unE|+-4}av8pnHqvmcBOAHD`l3h0nS;9)|^`HVad04C^7`Y27p|3R>9p_1=rV32}aZ>Ij56mqoF++S^4vr8MG#xd=AdbB<*vUM2hIpE2er&SYTk5lt)KF?2-T<}5v32K}^7&dRGgEre(C1TwZdTG2<llmZ3Ok~EP_74@Spv&WZXlk@)NO$XWmoOhBbcaeVmW-W{5$k%bse~K=;WF7>54$RrMn`7%?nw>l?6u49oWwAs6{^)2p3<Mm&gf`t1bV9Wm=X(Lb9*tgGUfRh(WVj(l(Dwzm2s7rz367xq?K4R*==n#`c?@NUm+)5)bt49tVOvefyH?a<iq(gJfIXBT2(Ye9^0{SaSmCm7370*7)Ga0E`~QE#p)k0dybJ&mFqHse*f%G<n-M0?ZWcYQJ=PNjD6dnb+A<r_pe1*D1Vbk8*t#6H&~CRbF9s9KZ;0h?s6{<uO_|~8S;tn5l@=N3Y=3%RUihfHmzeV~|G98}>X+t**DM)?WHBGv=co>Z)dnN>NIPA`g=1SiVjSqP$aPQ6f;kZ`BSRb=jkWGZxp=HbOvvb^I;69B^aADx{cFlCcEM(VoL(w~x4?0;ql;9%whdIcbXvqb=J0S`6{10uhUN;4jn)dqF9EiZ9kajDp_vZJlt!*1@Q8YkB}ak;o^~eQZ!lI40JGgS>|onWa>{wc_4Lv1<6u4}ADpPdG*7#yfv+a;EUdhieDs1q3oZfA_2+%_2lz$)$;u7+#ZQU&`(D()-x10M#Mc>(RI%iGdr6RY;G%H`+tmapsFU^Sy~gjVWD$XiYDNcxWcr0WYN3oDKtM%()EG{dG*Zkm0Ig(CI1sT4abqDbW?X|%O=!uqg>CHnYVrk*21V!B049yoCz>pA@2>m2ERRJLfZp|hEC%_zSRm5@8E1JhW93vi9;b(p1Y1T-VlMtw6bAD{F1|v42nPAV71y0&N8!mncmU}$7;g2iMv?^0cSFk$<rKlUUi~45wr(}KN)!onCoOBzpg!4!-4WDSG&Yic)oG~@P?w4iSDucRL+QQPcGx!F$^@vN%N85A42CV=c7&3`MFH@H(gGe#Q8LroQ0KN-C6|73a@8>kPm)pSf26KX)h(o>e_fp2z2aSp+zj4*v`K%$qq;VrQThmVo2HrJ#umaj%ADuH6JbYJO1+Qa8iWw=UeM+QO+c`D+ITEJ=tC4$;IY)g9x&@QxW>rg{Sq<kr>O?(ERed$iL#y!txt`~4c}|BouUnOec6Paj2qF;sX--`2n>w16#~SJk3BfYbGh+23=C|K(Bu#1A+%cv<GdU{5p9grEW;DNK$9ezIjw-Au>#G$_a!yCT0sR#8Nu0e-S4LAHXAB_M-@l(1*=2xk_}SD!ZrN!BnxR1#<o#vOBj8<qrJCfNQ$ELqCkX|M)Jnjk);IfCZGpk*IAbgJ{|%o(O`xYA(+TYK^sYlvZlzhb`N$;l~+Q#xX`i4cz7g1mz>G;^I#%`4@4-z>=Z#@d%++OHpVg=0w`vGdwKUP7D^TJ7-oYthJw!p0X8Dvzo*T{-=_NClkA(T<<3iCD5_v+l?FJ|<|GSbBaHwK*vHv&j&Sby@HDC^w5j*Uk511nfYykHhi_gj2^YXb$;daPU?7nUp74|@I7(|@hVd7_ixKz}>U2rw0~p$9{odJ5DVdin^0<zPC0+a1)C%`}<O+_TQy<{rWT1HR^3~FxqkCsnLTx9D08yANP%lHOre(A36et7d-$FOSJANDL7L7vYQ|Z(XSrj(Lzn-ewjazV1#nkNO1!jm4_{_lOsZxM>GAY$aW^CnzD+U;4X_~$fvY%bCw0Sa8J+cS60_SM^32c`DH?=Z&LRC=VZr8yQWl6q@?cNfU#mnrHBorGC<*%61>k{XfzUy<!h!)NFPt|3Um#VC5JUO5aa<j=G%4F;dvcW^e5X(m4K}k}R_j$&y!CUHdr46&Mx2CapF_jVg^k(ESqp6vKVY)`DY*(~hndGhcs1#o=s9z8IX&LPhNZ&Zu?mFlU7x9dY7lKrt?gAxBl}VHV$5eP7(AEfMr{F?~@zYQugGY5xa~?{se=>{kzC?x{?>}@z13$$`_lNyyW?vJ>rRq;pF9V>24Pzp@D0kY4=(A~z3)C$=FQJF0p3f|{x2}ZboCFqb{zm6WrVo&SV>{$|QhW*kN#<BEW7;i|TRfdUoZ13aXn35#?Y@tS`~AK`YBIxJC~{25GwU(0t{>}_*?_N?or|Y><yNiu(r7l|dO$_Bf$eQbsonYEOWsW4IV3=v!QyS|<Yi$6(T>*O#C?TxC$yS|qLDQXC(RW#;XqpHsZ*=eha2+k(r3RvDAB84Xog*5!@0?z{h4m0Oot`g<VIL-^_Cq_yv+h<fZ|h=WX;Wmq?*yu{7-hrHEFX0@Qfb&1}(|Hr{oHwWLlY-42Z@!t}AZEdH#Bq7z!~V$^&3Jisb_@YbD$Xl-2b~Ou;<CX3}*Xt>YQb&C%#=Q68qZl9-Usar2p2F*=Jt>T{D<1w8xYbwK0)$Kg^L7d4EgmeR(5g|Bb3T$V8VvDbl(r>J}mJ|WuITIm?Ni`3w&>_pgr19@;9L{!1tX8Pb4)b!pA^M4bPK~^S@MZ7fuc`A%WLB1uVNgZdMLi&%<y<R#0GQSOEn|dY+)A*&Gyb8xWae=^|8ih%t&9~PDop84!nIdxPc=o4gAO3xB79N}o{X+&HgRkH2^W3unj1KDN5x~}SLr2<`CMe{Kl@G$w@QnCOZW7HI@D|J_I}2B!7O)<Fq<^_S_YIS;21AtUzfxXUiA?qa^F7)!_FPO7`s^|5yv4{p<y-$Ov_ToFv>4H&ViguT+#SxI3t1eB(@Ni1-&G#r#DC2`LAzbeM_1FFn2BkL|6=~>b}deZ1P_i-*y4J?LN|1M^15--E9(%y(EkDzOtG|=@}@TM?l9xV*n%o4&6SwkWsdKFJpk+A-f6Afy)S|W{k$V@cR7dlV|4On?E}xy1nQ`#RN61Ir-e4o*2H}cr*->Kux!e*=Xm5ZP_+M=aoRXHY}Xwf6--6$NiLg#C&>F1E=oFbu|UW5`nhO&nO|ZQd@OX)<t4i4t_%sjuixaO3*Dcj3uT_`A{i9pWNEBS?!>?A<BA8Mx=N0oO)D-t3TZ#rwGD0_^N&qzafY@3o*VSZD`d&!^$roQefIK~S=D>bgKuTr$Jh+(q31_htz}Xnzk^U*Ng*89=|f!JOlhYmLR>L;?9Ll0<MAjm@jYhr-#s&2|I#321|T6z8u*%hvu73=xMS1Fj+;o%aV|Q^#b_NsYWcaG2$OLc7DNb#o~6BSRq`6UTL);Dy%$nYh$hI%Dj-6@<1+v|itdx7nH9hdn0TEOtXi`O0c`U+q%%aC7^)R0eaK$!;mtr#spG>hCJxioH3kc{2=t^?Jq(7KWSg*H1ZPXTzZdJUheP<xP8+iKA}1X!qZ52GPPzFlp#Lxqcsz7_Bo^C<CY8aO&aRdB=>Do0XCoo)L-E2RfC{`Rj_Ul^?ZGVYm=oZll*HEr7%?F9RVq9%a^!=U3chVIgHs3kO;IdX`z&3d*=E{gum65$F@E4Aq9EBfGoLo}lH!SMAfRqh_bXxH-+A(8MTKz(kjesLyJ6aXsFTe?$sSU)f}~G6FIx^*m6xb81!a{wEhjC3=m*a?46tTyvr{evp~hJmq4m<VXqhy$TqDzZ%(8|toK~>~7ih(D%1YX&eS*g`Qfie8w;+}FJa}%Xl?8`r1`(3mADt1dV3PFHDlDgFQ9QCmdTZ2=S2gx~`xM)yc)R|o%JP^j{R6~Ap8SASL9U(9CfQ!iwbW(VZXe)RwGRW0ja9qnr3)iqwNQ73o5DfPEGE)C2f3>6hSj71&H=;%Ey5VgJ;xc5?Oo4}v1RwtVPB&~XK6nV{|^RR=W>`^Pxe@O%*cq(^#UOPQA^vTkOl<+74t1|nO%-w?*OxlazNwr0&yW+LL;dW5a=+I62-uPtl3}~J7XOMPuvVZE<LK^33$DJV&YGdrH9&j%ge*`+Dy;+axqMEt>&MxC9%wijQ8||oQn9z8#6omT}wB|jF8qCVgJ%mwsdvIa^Ns84H2({K;R^Y!0rJ3P&=D#FfK<>1+O>1kXd-E`b8}fkK8N9{6Xb?UzA~eT(9i0ROMu<Rc_j&6yHmVbs*%9aZ@nAD(iuSI}uaY+I^JKD~RanpvEt9kCee<-6(ld^-fu`g$QMm*3c_jbOu8P7UeNLX#T4V_XYh43KW43`3sbK>&~SdZBLX#p5=|BE{W_`g@FsKx#AdaA{b8q0&^fb*5|=iZ^j5?p|n;58TgS8D!uY=3wdcoZ-nPwa>$neL5o+Oi00I;n&vDGK(Ggy;K7Y>F*H!wsr;m*@;5DmoS-t<qq)wypIhQR{BVo104fEOK?JvoAl7N50D8=n!k(@fs<Q4OC<N)W{D{gf*O|SLR8ZEu3<OFnqJRb#em2oH9uNg#Y1A(P1lEz8l&CJvudxvg`;O^{U&jv$t;6vs9HC_h!2PPq9u85gF;R?YhqRz@-hPA-BHfaOq7vW^`_!i;|DcxXX*&R<7oL0_>S!F;4C5aC+G$R5R74kw(de*`2C3@-{+BfSt&UXP#^eDr>U?>?ICGyi_GlS!BpoI7o@p>8Mf%RIv@b~5*u>tF2y|g&&=tz@!iYap)p=O}bVcyNDvLLr{b%j}zXuqNw6AcF%R`4(;>rzCN<>r+Jz~9F;S!P2{_RX9DWg&<RD?8nU8uR@>J4jWE|(&@m=ju#V@8fVqDDwSkhi0&`PHNTTh5)~O}jp3`oEL$bQP_EYGkVVX|4ay*MkRkTq7G^U_^w!#!fuFl2p2%N|o-P?>XcBtWk|X0L8w-sQlITA!4FL{>>`9EIs)Zs1>a%R}jqO6s7|b@jH?(ufj=;&A<FDbt{B2fKErUnPmOT^2o;AY|E_d4|Z!t-Gy9Tu(HV{juT3Qoho3YKk~I6!PEqmI7b{Dj20-txE^W3sD<;Cs7y%b%6f8+KhQ%pjGH^MHX=S~B@Gi@v3_i^toT}u__EE21H8#YcaLe-CRF!+?4?+EBtr(dZ^+Y(XOB&)S^5TI>SuKOe4rF>FTa~8KY+Ewu*jA8>OonTJaEgos?UouI+3O3+y}WpWaD!-8_{d_XRQQ}idq2aBNv-3rg=&xplFLxek$xWO67>V(&3IG=yR<oF%l;ruvb+CEu3dM-`-)zAoZVoaO8f#fpQH$@AN%Ji#L_OkkHB+wd7ogM1*E7ILGf?DU!nk9D=LDOP7?Zour<x5db-6Tp<k{!m$i@;)hXAVLNjZU7A4uK76o!=Qj1eg4k@Vo};x&&L;Tqh{;2U>Z?8^&GMh}-ciV4ySsX!y0Xfqt-k~M7WOSdC@tSv9~ut99w?RaPDbf#!3sntYA_s=qP<L&WM&Ux%nw^tdf`Y{m6G^89Zb$f<)&S`znbYTxNCGsM5a*<rr;KrwT2+^IJ1mI(t=m0ax5!8!6{lDJ}mWWl_0++u^>$zh=Hmx5^Vp_8=4C~a^z9SNJRV=@DOM%CV@`W$MiYzYXx{PL^`>azYMVm6Sg0nYIVGa_+b<x*?h|jHcMON7?fW63Mj?-<H#6JN2$nKTtCr1h{A(f=#AP!_afYkM<&N2kBhG=hX77-7$ut<2Yp!59TXcQU4=N_^6!W2X&TsNA{(vCP?fzW_G-IWOoGGL;WteJEhDXw(1{Y1!bu9ByI|kV%*O|k=%OJ_X9!M=)YA;`ui`@9+yN+tzZy018Gpf?iva+q2)mjb<;GaAn;`v^@xnS0Gh*)qct>fef91M-zh=Gz+fNO|4A!)~fQ{BS?AmAB_bkDqWqy1%*^OHg%T(ng7(DxGT8E+x2B7uj063aVf{&b7WhfprZB_QaN^qN4!`P#JD$fM4e#+pF>Q3+NGF!y5YuKuC;p7Q`-?OitrmM^7--_f7kfarXO-47@m<XabeIyG=ZQIcBMJzO#HG@5*>P-*e36tF^t0_Uwu~5vBk2V#<7hln^PMvW@D0q=NDr(z+5$FCc(FDHi;S=Jp#DhE-X2W{*R1ECNiK!V;h39s_?r`vmkGq8FARW;Z;*fxCricnDCW`{GvR-%fn#lC?j%o4ejsyV2NB&L&)Q>A-Y9RQz{f>8PiBp9ad!dDL&l1&q_aJ6z@Zmc9p;LitrRT8YRV_7v4PamHeU@`1jrtn{I0-Nn>y-4DAyKA4ypUjayGf$hm!4~5_xYpJQLewygHX*Kp9+es1BFfof`m5!G+`gsl1O*g<$m|1(9Dc-ut*1XS9Hvq-*hi55;V^GR6DxHCiayCFQu(Nw$)6e=LWH-Xa9&1T+J;fJS>TX_gYUNxr#4BsF@$|)Pv^?fXb~#z#Ht_ljrv#3J7fFgLl7kUHb`@JchJ*oNuk8MIk{*-yXB(6p0E3<}Rz0o>#9Hvjm{KWkt<wp{aP|+DkA-ujrV_Nh}a2uNjIIkE*NPNYrv0M{N-LCAm3=@I|BbwSkT^)ggn?j9YgK`F$e|i*^!#OTW}pwJ9Yqth_s5L?R+VM_SrabDr8gs@t&W84<YNtLwrxfiRPxGnD`TN;)Rv3-kurqwIQ$tfdQ53q4B`j!#$VE=;`M23{Sm8FQFMnm~vOXoZ`i=uI30k-Xyb%zUg;HKTFIk5OJO)`;O49cqWw>;KlL;$lrP_?TrF$b|CV&IpaA9R_pl;Y6a?2q{pv0~W5U->hQ;2Xf6r9ksn`h*>39;zM43u#j*kKWt4QiNsce<NSy%#?A6s6_c})ip-S%I$m3K?WuG;I@CRA{bxzN=HGDX3nRLVUQtX0IV2cnhbS)#NP<C1C{V4mjDv$?&OqTPr~IJd^^yJaA#n0k#1ZNTXcBZtS}FB9>E%HkGe|%NuC(ryElVtD4n$Bh(rv!@DE6PyN2a`@lg;edFX~&h44$uWD$>)5zgIU})$xh8NuqLX20YNM>{e0Px(toP93;#DcO|(~=5}t-cef6j+8ZFQa`6guY@0f1Qz1!(Qg8-b&PjW&Y$ZT``F&7fVRM@gsWOm_A7(p#w7edwIO!f<7UA5}*K1d+7XUU&v9T6*_JX%gsZ%my4Ip1)>;JH;*C=6J2>u!=D<`gD63dCp<GB!gLUmvtBpSkHZ4V}Sv$Ei*Vvf3IUQqZ2a|d6koF%|e+O`DRtyy`QIcBPEV?QHQ!500Fq@W&+;~y{pt=@IO`QnWJ=ft^gJL7Sf3G3^Sga<16reX=&&(SRu0NBX!dDN^KDLFtC7b&L!hwd+MKKTywFL%VAQ{$hm1cG1+lmeTf^!o^p6*{)U#&P-Qvp-JM_+%E4n236GOT$3+9X1;yfW3q#vuk2<zzyHcP-0<y>=(*UC_tNVZ6J6Hq!L`%7x&jHa11jcBMe_q4g(VU2vd;?ds<HMhbp$qk}Sq^Mo^XfCZs7bEq~H>{i>S2pzy<Z3I+=Vk$4N1=M%~I6JuC29M>~BgCGNwUuFWQa9bphPy8X)YDu(W(bcJirx9IMY!Xs*oAfNl^CS@jL~g8Ny3mAF$e~W#@xyj=doc>xFxIJ2#Q}qL5YdqZV&nGr!J45m)V{f6`5_U3i&p!wR<<7|d~-NtQ;h%2NbUaQxw8^>8TcC5qMa#j2f#5vay!(jUiWFqRUf{J6fL%2rodxY_33;L3Dvjpqfm^0&;dMmcU<G39TNME)>47RPF4|f8oLioih`W3c@!-)G}^(Co1(kQ&m3&AevVowwOk#mn(fZJ@iOvXi|nshw)@WkWNc6+ig)m;BeWr`u+>En(rt>~i_0;0fyBE<>5`DOt+^Yp{N;|Ld(Jj<lg6PQC6Ej#Y`4$TH%aNAjYnj^90hFv(lkeQq6h-^uRyw!M=_3G;!x)r5v6ilsMa_mpx!1UR>&9*5Ps-86;s1)l@?RJs)2e|0a3-38IY5}L|jD)ckcwH^66ayl57xy`kw36t05VHtpsL8F36<jZSvV7yX~7k+3JSTQF=(;>)+lp;p#-OAV*Y}UUC5-WzG)B;PWi!i~)uqJOuO(2b=NHz9BrEb++(d!W|tU_VIw6`Fj-31CS$_c6tcgWp%Z5$Nrh!Ektv{S>d{rlSm4YLZTnoLdrf>*IS1zIS8lrnbPIUsNPG4j@Jf(vPxv?W-&1-?DovYE5O9w&OQf>kzDgU1RoNzd^PM*>fnktSL^!LchpP}La?9G_>3A-g)wGZi%w3H3!8AKR-~|#NQV{JXE9`u^?Q$_vW@!gp}(33%$`m{HA(PxVvpb<^b*>jUP^5o$Mr?AG#E!h(6s_$Q3@^plH<UW+&q<ApTVZy>qL2T;#u`9-m-pyqY8<WGH6kL?B5=E)6Q$gXcGO@ZPsJ}4u{`rDG6HT9oz-4yb(-)x<%sCy(g*mV-^NCd;(+7E+ktJoM}mZhD|ue0R!eZ$>&{)%CQj^mcg$<PMTs!(hAq6Y&ey^dOb{j-5P$<it+o23B_O~3ofsWzx3zc7)a%WWxIoW|2w5JlZy333Q6ic%WedI_#(KkEwb3bOJD6~tz)ueZYS6gye2Ngfzs+C!aoupXC)lGz@hWz?(0xt-6TE`c0t_L3bv|ALt}19s9Pfci$~@->Q&PB*7~?<9KE<9wwMhGR_Gv+#Z5_V$A=D#*maOuc>hO|1f7e>Xte;W`2i*kX~~y~&9n%f>kyR6kVD^VMj#pT=O;Jv)|~Ik0IqZ;<Kr!2n6d|7ZeY))cPA+a!`D~_myd;If$mOpmWN>chkb%HHY0{$?B$R{Qm6Hx<5316p3;x~v^vNOKEg<_8xVp4{m$^xsAm}hgiQ8)3l(>`&37)iD^7Vcpl$73JjQb{9FQ7)k2p=XNDQ-`tRr8GXfou88~kQ10#&}KO->c=ExgA@Zbsj#TBkxlYPbGdl^4hOH?089-3AN1+?TEdJo+E(rt^mkNs<h&g0dJ2O7Pi@AKM^~m}mAo%o&L7K8#GN7uxvtXMKB#Y=GBf4St7A6W5^L?go;X%TMGHzbPx;7{!iDkLRuFN!6{}*&mdUan9MlMXs6GYGdAj4=s>)m*AvExcUzop-Dwh5QIYwj?<+-NPnaP5g>2=2Dma3{hB3ho5*)2_N`PaI%2O6hIJ5-ZRx@=0(($aE--R=iY;6!e7Vz-Cur&y=vNM*M2bNV0}U+bB7y;EiywaxCm9hu;OR6w-UMew_nW7ZrOMvvy@6T|kLqT6oMwSg3e3!(h9xeac_oJG7CM`Dtqu4aTE3*Bul4}vK0X3o<*P&h<MnA=%yALd^=x(r3;m`!Vy=g%YPj2L6Wee<eE09BOCmJ4H)wnT6&pcV<T2~;cq(yKa@Qgpt;IA}qbP9QdmaQJWUDlye3@Li<4GX?i%WefEsr-01pqVc4L2*42HZ@kVAv9KyrRj_aCmR%N;DnWCgwF#I5hb@_uNIcXX|iU2pR!thuQZizPecAfB8n#NgJ0!Gvl=Mo;Y29p$w3Qg1X&-)q@KFZ8tBTq1U&LYE4L$cS!Wm?*3Y*Au-~=WM!8A7q$Nr_D=U)So*?~gms+Whjuc7Pd8!$f!-W=2OZ?gYlvV+A&jrlJrATOXTE|mI~pMVtWN4O84Zv9|NPApka{xQEiJ&cC(pj7+h6>0`XSUD&Z-*DQD-oBrMW$xBSz@$N`E5{mV3Jm_*M{t>)X^jlWSQIWP8Bz>LMA_SE|D2kad4u7{iBRj6kMQXah0=cRp*~e*-s$b1{u@aL@M=K^Dywm<`-TV|)aI(951z#;WY{m`qUPkk0*dB5m@GH*?<n4_i*8-yHK^N6atL7(}S$t{2a*gm1oe`gcRk7Sxv^h+?Ac-y^s=?n4lHQvK1E^Yk6grjz<H@B;;+)g6D(-Z@!H-8=?L+I||Y@je>MHDnT)(Cp!BXD)buVk<A*2Ned+#NRNrTY7!*cSX?k1)ug7CZ6-cy~qt`jRepq>BJUAo<Oo;DS)T*`-Q~(2P+ecz*<CT<-MbFv^)G`I7YC`ikL*=>KW_j)QKi>eaYJO_7{o+C5VVq3Y2^N7fW2P##K_+&5K91dBIlvbw;z@j)ddf2h4saeI17YaPo4t|Ex$`o5wN{h#K{F4IMbjzw(fpI)x?a8JM3)WY@?IZ#Z{`9MB^NlCbDmh&9RZj`mGjiX;A)n;xb~n`k)1A(Byii1fmPGa-G_Pv*8yPfy^dlD0KyMWnb0UU68mYL5r@+r%r#)7tIA*p<oaFKj5CeLX|!#^ca;Qpd~K+?378H_HYt1neDXQeADr4gGY1+s7=c0kosYERY5_w5G(X`o>EizX|5E`!AEwp%F@Ar{Oe60e#00#e2b2$~@012X{ZZbK<o`RKx!ijrbW0yDYq(Bg$1>K`XqLiL5#LQw8^g`Z;<cPcO)@QR!@!>%UIcwe5{Sx4RoQt=$`EA%pGHcbR=_qZhf0loIwXDOH$g5Ba;G7H05VI#q`F#A5>C3u)rRHdg#0zxhzn<eDznfGVXt(g1gzPQlt#Y!i*7z61j-YFif-((#)djQ6`zr6xm-L+|!v6lu}__r(f(+VOf_J)LpvgL`VUNnaIl?%$8#Ho3*$fA6}Jop3jTR=*)yR2%1&ew6^<egC_$plB0*-innWjD;Q>=Z1IxZ&-b?{bco>9BY&?m&3Yrc~KvMp0=S5-S^5e5Y|AoLV>M8t5eb(k{W`gPaOu{&592XV({Gze&{5Cv5Z+oN4qSHht*wg+e@+Pc6EWG;LRwC0*l#5t5JO~f~b#n8^>p*zLDhnbot%rP1-3OxjeP&JNd5{=a1na@=*BXa@yjgs~D1J)TA<53!E*Y`oVAmR+D_xXDl!EwNv7OwW7t{!B}B@oHt++Q?k{vUE--v2)>3`gfG8oTy#ORj}%n$z3HmHK*TiOxudy+n<hvb+1k<&&Hl9x_nD`dCHHn3SFx4pn}8)Pi{Jd|*035?AKK<GxA^H?FXcjc&xQxPktJ`tm(*@qi-I+@m$q1=$s~bQ!5O`ZF%8G~SR_)?0_1@NrZ3ZrU`Xc}T0b2H^4U)*$hCl}U{8xmDC+ws2qD3!hyMOSBbsu~<@fB~IGk(d`j0XuOuNEu?5R-EATEq9(-SgtkDP#A!9x%(l)*oBjwZhoKwHcDy30aG=e(xW!`-r`0l%W5(0DyvN$`BeQ^qE(CU7>#M&i3&ftCHX{NNWpJW016_U-=Oi?y-YQ~#Br<k_D(Os?DlV8i40YD+GSkbyb!jc&kaY7aRS=Vh&$$qwvh2-(yqZ;zmM0z_^h;*Fw{W{|`{NVcV6Wv90Y?;vNA6b<xEkZ6K;UE<M&c2M`K=9&%8I*X%ShHe(%T_(I|ubt`z`5ohog1GUEX$ci-=UnflEbv!05|_6q+9%APWl@k(R<5KZo#+w|Xl}UG<{D<!Y4?Rrw{%6mc8o@60bE=X3zh#-Tdl;1FfcbqS*c0n9+iDizjWycVx&%@0l@+u9aLk7434ei$@ZM|D5c*@)-4Xp$HCu%d2PQZH8__gx6y%`{!Hm`trK__d=~#**5%-lMguUwU|^F(8*oD?JJY6t;`2ng#dvO!h=JO$-9yhVQ3rfc#b;6S+3=f$G=l9GD9V%@=QW@D3yzlHL39nwt14^X&rG0(1O9oKT`L;VzU0^|BcV>SxQc$Q?+>lE7PjApR!9RiJ#Kr!<bawGQCkuUb3rtYh{j_$4YjOC5RQy|fbp?OcV2;J1+4V!4IK(X$su!UOQQf=0ye;F=>!C<2LqFS+rT(BDMj3`LJ{rVOk9!0Qqjc}C|7H)%s8ZXc00}xaIAzIpGR`+uUkmG(Dw+_)0&W%q$q+=ArB?>zl(g;sF+K%NC8@S{xfGIo&Mmg0?lEZ61CqBLPe9`4vLbcE`8wbVzn6~jMZj`kcG=XL5$ShZi;bG%4O&;r$gtq-#6KUghygf6fE3wyA)8z(_vl=Ayk5UXtxq^!TiB9bQ92x{n^X5r5~qpcV*D6uQ+DA2^WE8IF3LZS&HBx)Kx^V46%ULSEgNO^+4Dfg&s|9S*2eDFO=e}hoFjwHBa5RExk;xP<+$_Hh^Aol@Qw+T1>5(PND;m>t%T?95toirV&O3PLW0^G;EpTyFM9r=G&p>6{^^deh}SA2X9n&YLN<50mOVQtBm`60P#>MsOB0r$4-rOI-M}>2fju2Lf*0ltqMdkIVhpshkDHQgb^UZ#^=i%*wJJPa?75qFL|srPtZWXJaKDs$bOJ;{$UzIT2v?zWhB*#Tq=R0e1<(Go`S4>U+(2Vu=`UO1Xu?ePsuFibFu4Pp0e9K)iw$o-svPPr_KIN3)EYDcW0kycjcc%eR;Rf2^gmIDbZbW{xWSqQLm^NkIDGW6kyGa7cIi&60Q>LQdK-B#?gG+h<kx}x>3Uw%3Qp@=8VjiC-P=hISF+MmyjIQgo2}*e9tVrxncriClAFNiAZLtbjfB2^uxVkm`v&#mn4N~UcWFXFc4@c+<}qgDip4%8IDx-WDa8>{#;p33xzL8hK#Jb5UTJ$t?Zn6NwUT<s8WPCvXZ2<WDmCYkfiGJNa3CErD@Oz(KRqAY>~LuolQwg9{;?c7;q?uw{KAU+11t{;sJDWr15qki){S+8t!H}u32P){TFpRqWk$M9e2}Zf)HlvdsMlpx59gt`Q7bztu*0#cPU8o<!g%`Zl)r*{r~MBl;t+STcUo<Bn|qaf&f$YZ>cl&!RIm4&@08_LpWPH?`+nF9qQ*EB_kCpgKh#)EGB-u!OW0vJD6G#j+@`EQf`OS1-<5?gCvCdfW!icorA_FUR%y$(#Z5Ss>lw(<EzfXwhbE9=>dc_FGFW9#H$=aJprcPBuDZ8gwM|iUE=9*6{U#s*R#UeE@(!9=@cxMfa1J3=F)Y^wN5T&)te!ri!f$ad<jEPU9z%Sn)E<wRq%M7L~X&KM*t853LyTr%zXiUtxYM)Z#lE#`B|Dx%yPe63Y!;*TQ)6+T`)W}pu}+LrLN@)_XC&qF>T%S<;X8Fsa*-^m)IHS;V=I%BsIaSs{CeT!td_N&BdK7xJ$RNVTe~?$(CK4+V+l$eSs94B1L)(I3f=j7L5f;EjnNv1Vu4WJ3*V{GY5wb<b0&gggS(q2#Avee{83oVCKgbsLh>HS$qicC$<YUaiyAg)(fWJ5Wsc-*N`Q8*j(BZXP6Vg$y>oqf!}D32nP$5abtUNrvv%pg8s|~92F)l8ahx2E4jDdHDthaGMewBm%N1#K~0Nzd?|-G!{?WI!h|_Yap&`4<4#$>EsU|1&^7q}ZPO0v>Vu#j7Tf<NraR;~_2m;KhSlK0HLe4#xz#ReDwxAwv5_u4^#tdOWYj(UFP_Ij`A`ajR|MJbh&C*lRj^j#1r7eMmFwW{_XS3Yn#K-8<fHzHyO}a(f}+i~ZQS&{f}UpftFa#R&*=_)enXVV*O{wbsNf+C%rmc0RQNTd{bM?UXyE(V!O$j#coQ%d)ak=D#Jj@hm*+aQ&C@n$E<=*#H6`z~Zv%BaqscNZOV?NVas3vebWY0SoJF894w-o>v+)N=JT|B)T>@+nmb`qs5|fobM0?JY86B7=l>hFCm*s`ZvkXXFPK&Gk*#G}P++r8daw-5f{K80>bHQs|A22`!Y@7ARNO#_I9QVE_@E~WJ*sMGLrNv#tzQfLJlKq8=y<epA+k`(F#q?9d>2nki9DlZ42|XUIk?HJ~LtyvnAKOK?GIt5*&fx&I0|mg3MzaONV*sD^Lw6ua;W>e#Om+zin8FAb!J7Crc<tJ;T8{Kko9|KX#K%Q%;@~o`s_`;JG@btq43X?HPK+21+ibdzwBgR5LpKXfU1eFaK6TmCpv>xuPf};hVlu^^1-eZ*bh|@;l{WA$oO^jk|7DVhY%Z+xtbmJV>(G;Zsd?V(T?Q3PM;>ED$~s*sD+W<8iuy}`VhXy}H#vb;It1(u!hT6o^b6UIyE{m@{W<Az^E6|2`HUYbEfW=-c&WwQGHbT^Hqzo_psl^y{oDe7q0#R`pK<v{M6O*ChDBY_thZ?GpqX!SH~QViqGc|;ZJy<kzXE5q7nWvd{qWB@LaCFqO9y~FLDd;S$e|SI>$n{wHytV!CkG`)Vs1PLJFRGIJ1y=12M8wfSe;#}!55)U_;#%qx4wPKA<H~CU9J9O*_N4ErHzjiH_6ndARrIA&_VAz?}4zVh9bvF^1fCCI6Rlw62w41Qc67yzQnOl^6t7^1TWvUo{8s=phNJ{adnN5)KVwH(`%cFLEpc4IobR!*^Su?j@!pnM5d?_sE=qaLJl*WtmIes&IG?^b;`%gof^sm3fF1djrdV>ADs>WcxyQK!jFfTEa1nX^Ma3FL(^Nbl}5nNiRv9IvnO9?bh>H#YaxxiKrJl|G}byKo$Jc-$rIeATE~3iGvy|SFn2s+QO%7knOaZ=nwIt;l&~|~{EgHrF(oN3;^dSq5=w^+wLM8ob5cCR_+dzO-r@pJLJ2`UVrett>PcDFC3x$lQGlOvlog?H|FB5(lj7+&5JMKBKA$u^KWePA(gx>Ny;Mj`JuBK31gIziwRvF38|I#~8$%>u>ZZen=rLZoEHjZ9lO3ia?!|Q%z(%yamEycSLzDVMzx>q#!;n>mYxGP0s3IS)>yS2BuX!9%9V64BKV7;Z6Sfs6St)Aap8Afa1v{@WxiF?vV}UL?m)O#bR`HYQ#M-Vob`2Cr0lIdO6D|<1GzS0x0RX`KoRgau2l@Zjp<Fn$GwQLM2n9s1h=_>P4!LVDE|jXOj)21fBmqDHBLTOIN9L*GGM=wYKB!Q;)X^tRZl^rR<jhkr{xC59P&+BAkLBJCs(~n}8v0DkNOE|ux8bI*aZ>d0gY?@985j!%1`8A42a!Qc(Gzko8`^IC?QCUMJwr`1?R2I_|2Q2v&U3WSure%4S5^~<*~u%0KMXKRDaD*rDWgMR);Ow*jKnL`uL%iNnE{rIj41j>Il!W`K1Zy<+&Fp1i61q@@HA;|CI;h-Gl(K5d%S595qg@_@Ojmyhe+RG6N((NPxD)b%C;%p&wznpCZA{jP<a&<1_c?0vSlYD-Z~7is;QOb>pT9NCf%GV)Xu^(k=YF1#YBxZL2;#3Gb3yBE8Fcd+Pn_xHoc}SbsI0E5!K7O$^4Vag`CW#txIiCFajzMLQ!P{1g2I}uL|D})MNo&`yf>>C3Et#JzYC9xo<<B^D%;sr`W6VNA{)39f>aoC=+RdN)-f21YuNc)%G%>JRZd^gXw~qy8V0Y*>RDu^Thiu5HRgH{W$w5VvOEcRU=JIUS4Jfo!!NK&19O!Y3H?x7^^oKIS)e&)E-4G($`hTna*yejY7+u%6xNJJO9l)uicIir_%Nd2d8nTWl*I`f{5VY;NVCaEI1O3#-gIaqGBZ$KmyE>#WoA7B0)q^6bZ}1qM`yqSyXs1P#pmyNSq~+EJ-2&M3R(`01_9G<YGerTgf6x5t0o_$`AoThZC{Dd1U8oN0!@)O9F_3g1KNSfFp`TA_pE9BVMMlTVvibt&NL@1ZE>P)w&f43zY%O6$#6RNW>GV;A{{o=E|s<lkv4ZTmuTTP;#xMBq9TaF_4HjqC%xCXrY*eLIz4mNMgCWU`oqCJ|6dpv&@rVVf10H<zblG+~3~rYi^5+jf`vh`){{1<3?Xxm^KzmKq^F0I%$Y4?KXqr+f<ed#1I7p!UYT2@Gy__=r*%PLYwE_EL%cl;{P>w=S0WuX3tBut9f6i>c{Kz^)k%nP7y|p^!x7PYwb`8Xk7412nCZdh=dCSLVnXt^o}eScUPy<T)m6Q-hLW^7%KOa%-{LU&20Cb7&E<UHs3dV&;VC9Y?W%HQQ0B$sYkD;Afl_p`Kr?U?@|BMYuEPl8QZ#|(#X=GAOSAP2TSaG6e0S#Hdn$Z#)LzQcsw`BXFI;T6#8~?=Kbxzq<Rw|>)#ht=XHVf0sOJ|itTA;X5)IRYTZ~v&A5}Ei!9kYUpciKPnq4szFpW2H>*Crhzx-dH#akqk1P3acNcnCV^kQk(>CLBVnz>R%G}EsE__%ih5lxVQ9xD^=OOZefk<gmfmu(xSBL6YE(6B{01Y}6GarIkgu{fxvau`<vgW1qmYK1Bui#)`BO(z>wMK1g?Ht0WQ%hBts??o}r(C4@w%0_TYJdEk%KzH<h4$%Ny9*=+ppvSUT?+XWhz1H1k6Li}C|oeXx|;~{hZ%wxh|y%2c`BnlJ!&YKGuenyOwy+6fZ24B5qX`dD|`9ubbjP)mDEiMLWWghS~HLR6mxmDM+k&v<&yv-=_!Wquw@y7SY)$58K^<dqfbYVLNtbC;KeLfF2-Of9F8HVG}c=>D-v`hBVhm#42?>p(QrH*6Offm^8>^o$<RsB1POzMpe%$m6v}Xv0}Lo)3<N?$LefG4cX_31sdyX_e3D5<ot>w}STINXWpKwgOI@1uX0{fx84t$Jy_m;%8T56E=??KFXDXzpY(u6;zokfj5AJs)cq3ClN*=EnE=+uAM_Yq0z{TN4dbPPcL2@Jr0&VsCW@J|boj(uSlSbIX39poHPBOAhiC`uWLY$Bc4v;(#(<lP;xAVKz)2r^a%V_$r!Hncp{5)?SoI|KicsSpa=3r&-D>iBu=c?nrvzR2X305sC&~rjk-TmikzGLc%pL<zt2qI)@zoiuCtAMroR5le)n|voy`?iQRnSDnnyv^IN81lklF9y5v^J|miQK++~<%`icA_Wv6=rY-Pm@m%*Su>I9i@%GS0_Ic~Z-GTnK)*NGV|WNX`I(r&N6XF+H>uHCfJV(lmPp?j!IVkhDjw_}xTeLrY#f-Hir<5^-(Wz++LPY>HN^%PBmC@MRV^}t7h4ej<&DsGEz{~rlO`A{wzVH>#hqPOzPI*B){=}>J3iCa{&2ZBS`<SgTYJ$mAbls-{+d3Hx{zgT9?|H3lRvY5qr5J(d(2wjrs-D0a@kb+>NaaY54q`?C6ACaE~7q5xe&x_?hSQ!*39k?jf)&GuxPpI&f2haN6O#wr;4HEClE+S+&l94+v{FLv#W^Ac4VLFvmK!ng#mOp+L|KutNpjr5W{k+J#@MoK%b0?KU3Bb@Ze|H-Tv&?mZKT;Bhg9Vb$MP{KoHbA3FZ!8T!M{ztQL3=tkMePZD)L30f)kJpZL#I-K26ZP3;%PTi+CWE6{p<_XIZIP&NaBts`bi?u`f+mhyPSCvR5-tGO$-2c_jpzYhCdeqyWA#m&`TaEFA%-T<Y%GK#h#Je`xmF5gU2fJwP1dIY*RAj|EfKMhio8Jkg{Km-GTW&|l0A-L$@S0<nuT)DboCg|3&+<EeHafoQYYx^<q0lBoRlYR}NIgkfDaM?|i$>!+kML>c^ToxeTl(!;TnD}jHCVnAo&o^NK0lIg=v2<I(huuEe4+cp{immXRTJ1_KQ6H9OW&V)3ys2%v2Wjj!^C%Q%uE+cgjN)qU9o8Vgr%6aLkDLL6)2go=3Z-LgaBawMu!Cb6aeor-fVSi_j7WdUOpuOKlZ<<l=SK?bWuE7!O1A+0l@0j<B>t1C?<S-6ZUGv|EK<?h-DEisW$Mn{$oeH26uMlVZ{yeWu18si)IF4x9rUp)gv9ImAV3)y+33%udKHNPzK)J|y?jpLViBT+PQsYlfvCeU)YaXsa+Bx5pl5Lyd9iSgWYP)}Mzb_7<+%&(QohhtP`ZoBo+e4t$8Y5SOQVrKbh$c7VpTM4(rA0Gflq;S!+AUv|7G!ai~&Q)zY+2yP5@#(>EjxS{|i+N(lhLvGX-Ka$ofnj*n58aHmsE0=}=HW)8sfaJ%5qCcrhlaGf_|YWA?XFb%u>~Rnb!;@TQfwdX_(VK?(8UY(m7<9vLxSAait;ZPc#RQzbT{H`b%U^Z}`&av`ds3Tbtv>T<r<Dd9@ZunQK%QrorC=n5lhu=uf~exX)@!(plSbf*Zw2Ec9dmoObbw!)J}9VJDZAsj@ReLv8pjBWfagIZeG@wL~j$BXMn3s*Pz-7vU%y|f?iz!d893lK;>AYxo4z&-1Ix65EeV=9=EfSRXsdSIQRwVg-985XT{^H0XdQwKeBIrniGi$yjOm3#2s1Av82`c7@TjoICq#6AU8cpe?v67~A^{UBg2uR4SpDTqzY-??r!3cdw0GPX(>)Ox)+cly_gNME44zGC!1ocD3t;smsEDUX$<tnUd;>45p4)&t3VK*Im&chV%#sPtGVXK@@H5d6F)-NebCr#~;zQV_r5?H*|TEUGXpRh~mYkO&bd<(=m;3Z#{%a0v1K6?R<LXVkKsM58T)(Cm2tgQ+*^L_x@$DF|300o2^I%9w@VB8-AaT>A0IB{xxU;r3Z86a*D&9`2`4VBSyL=rK;K{05T@N&}MS&ZM|f=_?F))g||MpbD5}cBbG7kZ+VHAk={$h5-Oli+xq2#Z*8-QGq#eeVd({U(t35Yb4O`DywWeWV^^?64oo&zKM@H7&&wxy_0(+_JH!xj$(vMv?I9h-hOZk+v+nw%8`;U;Qg7AEm>}~<Ax~3%d=Nl`_)?rNDb-Bx9}()BlmPP>r2B}x`LQ*<D0XozkOX%%^V&;nY>`MC%uSQGtvEl9!U`{s>afvh=<!PY1Pc8h*xse0Aqpn6Llla^Ns%+N7wVEn?t>bt^YE`VgK_)kVh-{>mv$@e(5)42va(qUn+Q5`7@kz+jb;ah|WJFU&(k=WfWSd`3t8&KRxvy0*n~{S0e!Rr{{IQ-oWIi=TZ>}!%JzXZ|fh#TT;JIZ*G_iD3|VXXgosb-5Z25kj!z-LufTNB%R^05jc`yQ9U@Brhz>YItAhYn?NJu{}ADh=0)-y0$z(nDq>5VzIVg!$lq23i#eYay-miG)eV!41BmNQ{u`+UZM$@wm}5;90b2_Y%B;nT5|9XGf<OanY1h4=E^V<1$=JAZq@%^LhgEdAn61#1bqc;QYbd1|txU<UZIR2&Ce6Iy?M0h>Fp~<|&=ES!utD*bEf$*XVwrgyLTP4a?=$2_1@Uuq7NK*VV|xZ_b=pwj)n%W<4)=*!0CQ5#-wy74Qnm<-ZT{1C5WFWkrIfQ9$3nw5+U*OPoXgA!<k8(H_Ue0hCxI~TBzz|-RwTZI+KS5crtt#hn!5Yw-Q)eaV_r^7$pthh7egx7AOq|<_cQ*0w4vEUNn(B;M^K!1{fFqBKUgF>k)|d;YD_@&vXa9x=$FTR4*uG*?gBE5Z*DEZ<<GSt{Ub|et){~eB1Zn8{FkkvgLS_Qdl)h=B4B*8XvWL3>0m5f-dILBOrYo6Bq8vL^1p~<VYsPOF4y7~mqNRsB4DVte?9lgkNclqmOve{c}K^;l7O#ts+hmMtSiwHE2!GHmuo3LEE)p9zuQ|xzbx?@USUDxa=o|`&WHWzztIuxe*P(0TwWmGvK-i28N2G<oS7))XP;<yPdUj59T38_f=uk{it!vLKD$wW#YA==BkUa~Orj7+rl#LeE0|GK9at9V3*Btc(Q5)o1((Abx_FhKJ}47ALF7AyMV@<dE)pq))p*0Tn^cVM$Z$QvK6$3z<QkZ9N6?Mv@D<*nNESEP%E&dCA6Lb^#N~_!so1;%7GQ{<t;!2~PpdRpY%CF3qb)G2&L-FQV~iij<iX&M*Sb)@F~}GC`6pr-bQ*Y%sp)5}53Qc~#T(G;E|2kvkSS~#sP1dL5**2dD()z2bb4cbu74C<W%^@>>1MOXVg_9ertg1TlGFogWD?j!=KoQkiSlN^4KuBxe5L|<@%|5VnX?n5*E<=^QUetLTZb$B>plOnFGJQx{+k_&UYZ>k53h}=5Bt(Yh2JLxMdo8KrpZK>y;ao|tjWY8YiGodP`xn_L^pq`du}r-4$9?!adtIgtS28}1o2RGBsTN_LGefcW=b8-KVjc=3YMDDnQ7cJ%sGqqsx<Z(1T6=`)>O*b^f_$yKJ$N$r!;taCPup~?3M-6s&mB+7oQ@{X^rRN$vCm`J{DtIyOyI{Hd_Z%_t9EBzIcgWVI;zc8N=m%_N<#;ODg>4-0zLg;i0T%F#_MvnDD(ctJo&p&JXnA=qO<PVno}raGly2cSYDos|4q53jY-*y?aVUcbr^14$4uy`|3aIJ8&IkS?a%GLd;)p=u38YXQw(vumx_>qgk=53QFVp^`7La*rZjKz<rh<5pOfrAC3TJ5_7*uy8y?%#Z`BeDK1<~C^fqW-dLKk)WSx4-fnzu2+XzXCkIOeOZsw<`&S@VBRdtz9egl~>$AL!hX=Lg&#uNyH<xl~l9P4xxmb*LQC4ukiQ{36skZpF@gV!4dN=~tj@!4@27Cob4B*sUqAZW(Q`k;tTGoVN+N{TTvqAXtuZdrQxRw$IEimyPE;mI|TaGpS+vvJiBz&bqJ@G_l`Z1rFyIHu_7fc2^+V&vl6L7x<$oyLVW;Y69VZ3bLH-xbGjUqGxF`g)HtXBB1RmESMqFgaX?Qv5)=;q~MD+7*Pz@EOa%$$`pAZeIm_Y)MAi;&_I4L7>6F)TlSs~}C-c<4iZ@fV&=Y!Dt$<Xn3gi;^OHH__G`U$!FXvi-_!+ceDpvx$Awak~$#_z1JwIOTsGhd{LtvCmi~n5i;e_^(wYX%i!CRah?CvK{W)5?}yrd-?9Ka=^(h=Dm(D$9Y~XS)<BTyw(yNJ1s1cNLp18^7Zs-&cC!gGPh!aN8U=8J1l_R?c#?k+9(+y*y=m;^H7c;5aVb4^_;VfKB0ef_AWr~{es5AMxj<Bs;|xIu&c9@otc;vbA+Yd9Irc9O7-1vR`w+Ak^#Pqc*MxL=5v$|+Da?%lbriw7$kLtLacIu49Y>Ld<An@x=I>)UuLslA=G742QY!GxD1Apo4w@V$8@RrL3T#7y;xw8jPV^vnf8Wg#psu6#%@tkJ@@V`;g`T~!A$P|x(GW_fiSjO3tpiN>gKm~Y!7usD(k>N928&Tx+aHj2~Go5$8a?JrmDU0)9_bzt=y;#I0Xbuio|crB?TFRLq-$>4wp8L>NHOAaaFHU^1zPhffYr90x2Tl&Y{u*Qz;l=049qKu87yuA0M^!O?o?I>v^=_Ze<<>a6okHg+Sn6jG}kV+tS9NlpG?vLxM~W#mHipwE@xR0?R&qHqC8K@IRyfA~y9znapShk1^UyOCTfW<v99w4hhjP{Dcn7YLo*t2)$^<moh0i(7yMh`t<aBwl=ZwAhe(cQ$#r{EHq1yB*@o}>yfBnqX;ORL{b@RPqNvV7DCAlonyuJL$SG?EmyuxRd02PaRo;y;Ys@gkm4s<K8dX?f#Nz2yEinGti<4!Z_2P|)3W@WyjmFCOIJ^t+zwYi=Ky&oPcdU9elP)b3ayD`z<dqh_c;yB8k@j;MxQd>8VmC{TNYcC1geDfK1*LC8hPslM5orBujjqATo^(RX^8t0J4We{kUbj`aSjQHo01NxO$bp?BaPc3IZdJuQbVK>;d|MuEE8_u%pfJ|Ez4CY%23pHwOYzd>%?Wh2U5aAJele`6f(ob>L|SWMetL~V~19q#{``ow}Bbs7uH@!+oPk_P*b#mUOs>#Au1fS!LewMs%!4m(%5fN<|OLg7B5OHv!c~Zuf*r3rv~ouM7<SwsF}k8Mx+3%DUpmX^^R0mzT=OFN4_$V4q3YL50W-6$uX8uG`Nh~f!tDZdVb?IXb8VlYn^Vi{!GeWP-_|huE|1hN;w!d4r3A#n<@o53OW~RG#`i!L8mh6!0}AY1<@8V`3a&f2H;FzQc}+6q#>s4h>f1adg!z};1QPrP_;fVCdML~Y561pzbKl>7m4X8D39V-Qw#mN`hTNgY{E3JC?%>mSw@o=rzsa_WdA^uDHACrGO~v<i>D^C88M|=i|u@KJs5D?u1zsbAl+7P<zndz%O}1EOWM-g9$>*VZ{b~NCYP0IG~Mzxet7&HKJz10c&KqY5FE<{gh98DxT-I9civ?L|3W|Gj>kkkNei0evWEusD}WG%wL!hiFhk9h$UqTV<R(Gj$6ma&kN=%JP!%>fATU7ud{`_C3Gyh;DP1#Z(XMikwY8w|LEPtETmn6pkCNwkSoc~&82mNo2J{=?d>a+pmQusc0p+`@SRVo6N%e7<s)36g<|rE!VLY)P!(itCwKXpOVo5BYtfSmeZYdQTY4^n?mXBaiaqT+U9ePD;Z{j9;ai5dv6-DetdtwKa4t0qe0>mV9lBrM$@6u?fhAPo$@izuXGjWk2Y@<~AcTU4Ygs~Pwv$8(&-Eyc!6R)Md_Dw!-<HH9{npKTPC?pi9&t-iw0J7fKmliunZAjL`sQa)DA{j;pE|f4zmIp7g(k*bq$SJ4f35^OUdraKwsC6jkrQ3@j0{ECVd5KGxITx76rDw?fw;oc^-BaSv4W;+~!8D*l1SsVnO63F$dT&LNDT_hBK}RAwK<TxHspy$nK~Rx93p&YeKRAvSU3KkyrQ!3h9ee99o$Y?$78-(Vt}@I?X&<3Usp?1}P9H@DWUFl+Yds$phRNQHz-@|qM076*`v9zEJ9gt)t_7>;<4k-B1NaZLdrc=Kqf)4r+mw3K9DC>@KRfV}U_ZZ4bX+7~fA4eYPsLq-oyu|4<7xyH@B84A*Ap7-S+#z#?!~7_b!}On5-c@1)780*8X32UZe*bg9Tz-Zrdv!UTf~uR@5M+Dd|-DSQp^(oy4Wqm@-~{zs0q_{7R3$_X?Wl=(Rs@<$8%F-vg~p}o2d725%7X$NFU8Eh>371{BpCjp=FEYk?c?f3m37`e&AP8s(ccvXny?G@Q1ZM69s`o+kPaq#r(_Yzu?3+3slC;(Xeb&yt_Q&+FfSWaNE^IZcV?IovjL5`d8g^pcZ~vE(i@3^Q$!C&|uO=zk!hLWTC672)t{Z$KKRh$FBnKCNQBc-eBCkDViF1W3+u6I}sr@_Y{yjgy1^96~<3SOO|)nQK~2z?03AXU7WZ2<P^B6R{IG%i$BB#>m${LG!sVx!)Cm9iJG;^VOUPB693BE0X8#ZJNkX5(3QjGPD#|the3Ce^<lKnvQB?eK#F{qq0^9W;+zZRmX*H=1^s-st()?=BZOv*>2UkLYnlD(oyC3Sp_Hk%h}=<KRHw4Y=>e|jg*K|N@u`aPg(wbcx+n)Oc?U4H#SnRcEYRLn5uL)Y`x56p;0py!SV!$kj1h2}Un6cm??^+*Vm;S^Qvtz2uk-1pljlp$DuP5dsWK7er*rp0iy^$d%oRZeU>7f1Zuk4pZ6#rvLq#~N7uZV=u8YaavVYSlhf9dOp40>>t?ezFaG}~slxWXj$!MfDaSuR*Qz;quqfeD_qUU7k@0+?K?z@=WUqWO0D>e>Qdz1*&Nu*rT0Knwe35!mc=x}%eZ#p-o|4E$uORUP<cA64Y)!Arop%c$lMQ^EoA9f`B<VrhAVf^HI>#Aj6K-MCzItUo#TUD%ifufUb?gj}N)Hgl<priW+gHekiCH_>!-Np(82*FfM?=T0*d+)z<=;?D^rmCu{8WOQDi(#S%94o9&$XvC2az!;A`ArGcqCm3#^i@<y#1Ac*>>>zhkQ&1+MmYElN@Qp`cs1~4hEhuzQpalWfFaKm_YLpR0Fby*#xO9K0V5Uy7s^erc_`k3{UUz$@St3xkgIwpb1$6$R1N?G;0253hZyL!zmTm%-V{nc46u#l@hCJ$1Z-4AK@|2@l*su-s_LMPpNd_ZHd%;_Ao&Vgg->G;GoFgzD308>3r@{+8A>T?6n6R;XlG%U4;2c>@l01CAkwR-<q!brgY<fIK&}g45yA^&stpGk3wy(Y7X-0)`RJ_A2esHSNFS93L~CS&>mhg^C{@td!U(r)Q|J${jO@-Nbi*s-vH_j)*goyXnecUrl%dDG4Jj$KzoY&&RiBYTGiy~K1XUSWRI*3hg`5TNn2^z;YLcRFTFD!e*&?a=)3Foc8;f{%`KB;IS!lHke$PK{@vvETn)>zp!U8z|Xq8~pZxVN{8zkw1hfcRpjs9v@w^&;94w#Jg^fMZYbgkvot5sjIAwJ`%uRSk8q=*iwV#KOS6!~TakY<Dq4+#if`CaDc#{YCfz`lU^)^3$%+&oa5N|o{r*r+aS!U%3aQku%7RdCLQS*?5IaJlT*CK`H#zBuZI$oY;%zsyfE{2cM7be9&ZZLnO&wCKo)ikdWugeP}cHDHDVPv(8?+HsZkZ_j80ZV8H@_esS}=E98%FSnO`c|S_jCe+plLfZ`Vq>YaKQlwrXJ#~xfT&A;^F*DVI0!|5tcct_QnvfOcUEf~8#n(zdD#Ap_4SX5jjgaD<j4%NsZx)Ri*V_G9>%BQ@256{uabgw$3s&NC9AN4Y>Lm@1`}e#tM+hZEiCyJx{m%F9W!f0qjXUTjJe_qzN(Vg;72DgAfJ{Ao=gF0`L$dpjwz_Rv_a6i!IWa{G5GM_Y7jpBf^(;^jd+V=y+X5x@AlnR)b5^<hzS-S07rvhtxYnurts$Zqf7tzz{%J#!O~9_>B;FoTlWMS741~?imxbREhItR$PC-@PEU=^lCziBdw--X47bg`F;`wPQBIu&=KNJy-)rp8B5w5YV&t_Vtk6-Ruxx)(qC-^x1vIrjHZ3B%F;XoZRo<Z@o&_d!Fly*!QH;&(2ppc&w7ljw2hgFqoZnmNX7mBg91?>M^l1E^z55yAo!FI8?ZuIl~CeWH-o{qn~W9sfm%Zl2jqX*d4{~_x67bq;wlbWA+a}x&wqwg5nsB}Xc&JxkLjMJMo1y&I*ZN;(rX6z#ckj@)7xf_t*ylH&u?F-h8_&=LXiOz(j_S$z!5nono%hWgkjZ)W#36>+%#)Z0XGj}7rGjgH+S^!D3jkxJ9hM$)Lx{G~#l>isKuL6YT8QpT<&NqH_Yz)6wBJmCP1TfUFK0aM3&s_jyx{<iWX%4rI?;U#CbgjN2(FQnDf;v21&Ua-q<CDk=x$sr`>p`@Td|8dPgLe8ajw!Z68!F?ThN8C$!;(DBnzoMy!xt8ED>ej{B^ozQ+qyO!IkDctFcv}9SOT>d3^m}9TF`@5uMp9WSn0!s+Qq4onCNCl-DvsMtO2stCn(BdRA=(+SRjvu$fC+QEwoJ=t!F|qZw9!Z1ke{nt+lPhhHi>un5ONl5;cgi`%lfu-r<Zw^t+B#f1XTu7dx=j%f;wEsY>~^gKgbXS7V0bOD2`!(!x0ME`!S%w~m;p!b#ghn<;o&FJ)>LOudUV^=nO0r`PNl`KfYu?7lu(SN^hafP)gia-NGhGPl?H4|TnB@T97weE<)WNkI?TV$*UawzsQ{d5;0Yxn;DSVn`3xku@bs&Snk`o~<ubEIS*wrnI{0uoyhHtOezYK!Sq({)Wkptl@n~30QAYE{(yZYEzrstq~a1&QxpOvP-H>K9;St3qpwl3j;FiaGe?!<wo{5wV`_=jOJM47a$D6{!dZufQhDJYqP0Q-Qig&Hd<F=<8$1O6cmk4LRNbbmAl9{U2TltUPIhf;(-nVo8J+{LZ{RVw89Y#mjkpQvf>quWVRKXyiAvCGn^wN5DT+sotG27zz^FwXo?;@%8BJStLRK?2;~NAfHQ@q_!Y#~EMVYw)9xJF)6MpRfju~sDso*j`IUf$F0d{H&1N71W%xXxnZB-q_lNVz&5T<K*8>(I<h*nyLvo+0QM}^oG$z^-6#vKrr~>f}j!DRdeaeclw8#~NHuF9}w$+i@fFH4Z;VIvM!FCu_F&9JcLU=4uu>_qLpZf*0i~xJQs(K+oyPQw^fW(JQlo#2jrLmq!!YELbB(8{))$BHMhmUTqy1qv#AzB8BP#TqiR1VNtK%75h!G}x)WY6?xseJ)s4VJ}I{JXr`&UDW&!O+&H881@0nA{;EB#fi4P5N~&Lv2<Qz@F_M1WRa{pxTw1tmt5fo!GQMy_3Vd)aO`9TvK`msi-qShj8se(_DKyd{VwQl|@C;=R-rEMgg1?WRpL)qNc|xZ&v;%mTF@;m1ksiYV?XoCf3>}uMBdTOBIxAQ$bP1E~D}^v6xUVJF;72N>>oE?r8a1-m?s%nZs4w4`|TlRzq48IFF`Jn~XV2P4Y7IV&seG<M2T(cEAs;#uB@Hmh&hDO=pJt=k{e5$!nBXR%bv8w+#2^G=6F$V7>)5Bgx>qT|{L{3>oZeV%;pekWc;@>}ZI|N>&<E@3W@N$H}04<wF>GqonwutR7_UBe2Y>Oqsc-ksn5)nCFf>#C^Y#=S{Ru2YEh=^}k!slTz{zrW+IZt4sqpZPvEna(#oU-sTzo{Ip`m4QOxT27ii}k`zw<WKi#}0si+UaMz4N5kYRvgxNu2Mc#xN|LMb_tB`2P(jdz;^ZDEhWd$IsR{Z8xF58D5`$}<T7GU_r!$)5FvG1nbA5(9^Gw;-c;Jy=gbm9EYW15$z7g=q!t-Cy`n`e-Ed6|svT1g5|Wd^?4NXGM6l4z|USO6EFhPPCI=V!IuRK!%ld;*q!Hg{K>hlBc+N!lH}jDHd^?8o_u9zZpmRVC<g<JKWWgXKY(xkU>qpiIiA@}}y7nEp+&y$Khxd4soE*&axiV^7eQ+Nj82zLiXzyfwF^iABhve4wpUE2%a0QideQX9pTO4zxVaQqTG?!Mgx~o&`1fur{*0?uo%VDEyoIf|Gy}Iw^rFL1$D{B~~d3L`6SnK$glb;OAwddiutiSbYImPsKKp1qceo+4>d>OclApI1?g58&G`p({M78?%aS|wn18xaRPhhRVH4I;%WhqimZMB$za!3Bje1E=FMNjGpDPWi2(Lg7#hKF?6yiMS8MkZ+3j@7n>P1g9Jjb{07Kf;*%q~87DEHT7)Z{vrI4F7bFWGye%QN^>Q1tOEiKC0P>`vFigE}Fnw$k^B~U7tKPDO#y6ge)C7o|$osSgf2#oxJ&ZN{D45+|LeZMCBQw|EK90<L*DfMKY8VvSzyx{UAlTF)Wt}&(q?oGLVr7>A(IfvMu2=lNc`SJk3U^_hTzvslG2?c>WnM0o3kjh*E_381U%8xwJSul1c4WdiV;>#vFcblm8s#J&X$5)mD@2m=Uz-D4uBm&~AR^-~-hX4bL8uzi%`H%r>i<9<ASnx6F5IU41HFxB1LUW4r$0^E_vYq@~accR}REIBaqo4G><0wYrVdvC}blG&!Ej=sjD3zYm=l-PmL^-1KoD;T3fbi0Qd6{5vK{BEdHxSG^Vwb7`wkFVofoT9ufUR+UW<#uI#uEh(+&O;d-JT6C@sM8tRI<dw9LY*?hU{zae}nEka;LB-d7s@(o)}w2L22d<;U1&H81y>L@{TkHq*Gky(Yr4?U;hF!CG<sRiDgY79hOKE6|Dpmqm9Y{YL6GIb3f^rM+tp4p_JArNTZ_jb`9iGB#s<IKxPrU*9E|)f&Kun@%%%@i5r~LZ6w6LP0BV;gN)S%YK?#H!b!QYgkIfF@=$1Np+SdLm<F(v$WRq0#EO>wrPB-6BkKeQQO}vK^q3X>W|C!$*HUjQ?J}&S(;fj^5dyDMK^)p;3{hDK$|xHK#j;9)g4oWx+%kP3tFF#~r#c0^W(L7Hy!(Tba%dMJBct@nOi#1LpipPE&a)>MX$YP~yl++kE<u>BAP{K(q5XtABtMWRXJfp@kUr5y<@x&1Tk5EcbNoU*Cp;h*RC4<cVyJ?x8FhMfXGkz@Rxn~Vj=c|%Ez;cC*#_Qc#I@mcK`jPZZ&E~4s#vjgh3ePPF{Hu=I4uw2YhU(@sN%}Biu8zMVjQ2$44eo^R9!;`$$#M6u*{RNO>XK42hl}V2N>a1c45_IvE)zE*@f9I2ky_O!q}xUAq@P%&yPzaZxtI#e?;TXahd}o3&q%;8-0+Lb?l~Rhj#Q=OkR^JcrBSdbd-2o%&g=>%2oG((J~3Txspb199%v{<2Ss@TU<`fo0pesXrmp*raHZtY;h|&#at>fT*E(KmF>Ft^ONpUv!iAu<rVHnhT5ogQkumKR(2>!Kl2rp;|EOl%TRwi9K$+YV2b%DwlDX!-(wxn0<rPKX#UBvh>}FPqo(B!EvZjB501N9La@KoDI&8IsKcrb2CK1$OxS35mZ@Ve^ShGzw*x4Tx70~LVWnE)^dWX*wW2$VHr$eKXi|}W1O?_(O`5WRAC4^_tjG1^1-Fz2-S9_WM0Z>ZR<L;2MR+k&x7KP5GpXPJ%81O3VVyJ6rJe_ne5<mLksu^A7f*xJZ^kv5Mlt&Z*AQGJAgCAgCm5<Avha{2HwzL-+*cqzgog6r$iz_ik?b$cu-k?s>Xn=EHgztE99|j!MURy+TO&Mh#d`<%j11B9H;h2+TmeS-vNRx*a{#Qs07VQ;NmN;b@Lhw9W2Ak{$u_o8u9XpiNX0!r=i0JvBxH-d<X`Hmq=3Mout2B)q5z-(AlDqAm#a<AY-<BQ$_nTE`@6rZo65H63R3zZ0_r5{1kS6oI1hQ>3qbU%mCMLMbh?Cr*iica>h`LTafkTtT|bX8S(#7JZAd-=ues8K@*$S0)Z>dlVoL1qzs0)n(Bmh_?mJJ>wjXOe;rk924-W<ymi+`og@Z!Igak(s!ZvfPfe<<doqV&+bHH&02O7xJ(Lfl(S%HQHu4BAuAdb`V;L6EtpK_3^qC@2*?x3SD+AeBaCg^a!k*_p9>{=v7j-AO<7=j_C8GqFTLnWT;9{n+VU7ws;@$<bam4|c*?uW#Z@NMLMQuaqaI?guyqm-=K7OH2EuofwmoTvU5QQc7mE;d&n3?JqH%CApKQP;sDxy!;^`uqFKdZ0iN3c2g^{n%C4)x7vWzuo`NvfKGA6L^7(Lw?pi{a@3AZBm_Bb7b9I`2Yjh4@zofPG){~Ptb9h%hBB(+G%%F+STUoiooG$IrHF~DfRa{nwB+==fm?#ADPR(Wd+R{cusA~PMT(L^W8Lz@eR%S|LR;ube2KbQ|cpzxjVRu($_M^7?#-s^GwSD_{Dxv&oR0<j-#XR8_h(3v+FlsFMb_C1%$%TAI<(`e}g`{>qiGiEsyXILD`L@=XEJAH6<w!+YeX<ueQlwb>22)#kP%CU)-1Q=9g8c#t3T}u67$)cB4C9HB#fvgk>0}QQK@7&}xk~>~u(mk5B+2*{U|k*^b`vK&>1xc4z%yo;kYSBX>4ga+Hll7o~@JS#u5oOLr$rnLIOrv{z9RH6`jrademN-B$E^v0M}nHWp&^R&CYRw5?XRYC|am!7mKG4%Hq2qLc&#ONCkP$5QUnq#4;twVTrhkFTf{TX!ocb1(oLG&~*<iUjgtI7`A%O@4I2g%J=Th!KU%fx<Xwh~pU&!WoG$f{X-HGGen$0d0Jcd@wRY>HcuQygYZO%_1GZD3~<Rq*4`@bjS6X8Mr<zh8IJJF;0HJL>3pH7}|daPiTUSo+kVUhMX@)6XZV_t0s?b53GIH12EmOx1`N0(hD#@+}FU|2Pm%`hd0!(L%Ej##0N@B;f8={!9jpSW~YWZt=FAv;P$99oQlTFSes3oTVJ(5r(=kg5|-B=f2?Zyk11lhD_P9-q^I+ccf_aI%H^{oi(lYOqBeP>=#C}54fee;{ge;=2!1fWqT{jYF0wGaLyDC|gB=^}RNzDa8kUr6r=2V%Y*4^ad><bUu_RnBpe8K1lLb{ct4kiUgSnXz;gQ+zC{8qLV)dv__d7eI0a01H?P`B7jSL7lN05TlkR1QPBXsbCerfd<TCE)W>>nXJ^qd@L=F3OQ&Z@jPNX>T0aC3%z>ffCBUvcPu1jX3Nc2^nG3YQ6eLAYPGPx8n(k#VxyPS+i^*J|W7`5zu-T~+$2iEUV9F<#nXdsQm-Q?uuE^5!cRq67E(Clbg6O5G8BS;f&mdev3A09Z`G5gFUcrIXoPT}g8a=rsf5&A<ZsQuXy5r;zVjF?aGwd6KT$$4_Nqae$A8ogUA|^Vo@h=}<RhtzkXzcbM$Xpn=p$KmjY15+`tg_1}w2Jzj~3JHWylAST7>VRlyX*Vpos;hrx5wt77Kxa5g)8(cmt?LLI5dDC#`<$sKk>fS|{<KLY0do#VSW)(LTIgdQC%B~PuEONOse5eUgOwyfFE7AuVBQ{SV6UczLyh$2V(pJs7zEIG#9@Jm-x|D1;I4uw<thslH>8A;f?OJDTCoYo_U?4vD<M#BlOon?wzYzA26b*(00TW;wfSXh-IBit1=0H6=MKFVyQdbVRg<r-xgc`OXtfxn!t1ulHpy2W!r}5`qt!qf22pM-{=-=hV6zzxL4Zu?P8ybXe(37V1=xC=!hVXnhV|IjaU_wWNAAC}xkVAsiJy@E=!`yFGf4fgamw(5Jqv#zCFtXY|sFS42GF+GmTkJygepotcKV(tL1(*vuL2HFg!RG#cThSaL;P2F48R{T_C22qhJ<O<{7cBy|9~ng;mL-q5j;$;1&rU8W21B8%(sM&b4^Q(r!(}Z9E$qV@dVcuZ7CwllZI!8(Qg8SIYeO4P30XCYsMySku-!>*Tu)!Fd|o%1F%IMo^OcQ+`!4GfM~QM#iarTiRuVcGEnMNDPq3_YNKV(rZ%afn^A)<{gD<kgipxW!_@ym-af*J)ghaVJQ2Ir%E6s=P6iXy}!7&lrJX52TQB)ZLi;bdKkB*-ajAJj(K!2}oc$iaUNOgNKH80&t9y;lX$J-X7=N^##k3xyRgY6N>L_LR{D~>a_Ymt{5lJxe8-n3<^f=ZZ+%F7t>Q9I2+qH=zF=19GpBU;I=Vb~<K^=Kq;&7`H+FXRXLd=?l&gmH&pqQKw-a!^#^XB3OLq$w8zk19TYcyWLE&hL?{R>DNX1DkFk8pd8i^Ce4sw#Ys7C;?O6o7hK77m%9?WMcl9G<~O}RJ~b#49`4uakmA_4F3!^e(yuI5KRj5JGQEFsIvo(j$qc6*otd{jtPqQ;B_#ki8=jdk(bz*I6T;I7m<iEey<w8P${&j$w=!riLl#LxWCPaWFTI2XF9xUX3J^#k&r(baakMsY5w2^@)K}vhhnF4!0!rE7+kdk2M>aW)P!9@ZSaJ65M0Yc03j`wG<HyWj<$1~7V@eJp_?H&eo~duS2yiG<j|&xX+O{|j&UlEk((Zlr>An1{b-h+M-<!D^$89woa%sz0}SA`0cl_~buu%9!bE0yVqCo{2;Ui9cWoRb?_ranz?~SgO)e6JevQ}y!>u`gxkbrot@!Di@&&v7rPsgLN3+8S8D&TUZD&R)-~3BmWV04+haX`N4<ehEZ}JKAxR#i_$2QP+MVPe|hs0fjGV4EM6~$2yj|WHeXTq5SH}(q&ZALzZZV!152Nc6wuT&yJ9lt88p^lH*!tWPbMuRnvu^pLU+<-(y(V9bwH+74X{hD{0sYP<_Q2Fr<%9n~LXK1BeS4*$D4@dc#%9-*1&QY2UT_TQr#L2DbuSQMf_K}spY4zdt@p3VaaaPJc+!rqkL9N^<CvWHey5))!`!JV*fdm_7(K0{s>JyFx=ebbwO{4hwlMw8ED`X~aWZKrpSKk%$!7IF~^qe542R#%=<#*DAPY}Dc1VqsugL?xEMmur*S{rBEAs!1VpdCmMX=lN+I&MBxU?s+Ec%;ppJYG7eIA>P|ejCs;<4C{naklr4lzf<QuNcLMVAK~TR8~WU35SZDHse9Zh4sU-ecP~BlLn1EQ$$0e$>q>T%ghZ)ifG^aLl|ses0#sUa+4@JhVoNEgpanqwd+Dbi-gvQi!a>kmx(cxS+Ih;$Rlxc7f)D-WxNX37CyBTa!I7lT^H$yE;KD9CC#SdQN0@~6REIaU|+X(b38|T-)E~d^FxpP_Nep)!z9Se#wpWmFkd;?a3^lo-;w2&FG+K*c%}KtVRuTp$3?0S(eD^ss&;1kwdv7<wTNd1$SQ^?psWd$f^PcN`cD+Vt*-sx{*a-5086P9Ar``enC>&#nJ+u+<F`ciTQ_u~2)}p9NeBH{!H*gw)?FX~0C(*^JS5ej&`K;k?nEefWTgPo8aGcGb>;Aar5GBiFjZw-6h|6GVu_=ESRA>@mAF;sKs$bh*Ph}*v~A5IeW0b$h-tPZRjz_GzW5BH1VR?v>?lStv1pUWt<Zw78(M-XITS`_D9E8vs)^seB*D?!o=&McofI&q=;RZEF&gx1)SOM;1IJJ<W<G5tyhg!w_AQo;y2*6pki!f>n$|N<mtP?K8UlTbCKj??90#D|An))b3Qk!9{E`v3lLAJ}38Ellz_PQle5^*fb<6%vp$0aF%u&HZCq|oL|6jza`<FcOISS%iqw9nF5beWl3Od5aciCsyK)b|>!J<Mi7>X}jD@J1;2x}vql>D7m>3Xxb3E$Kn2HE*niwK{IhT{VU8hG_?3rwOg`DpkUNALSZuWfLt)?~TcYRxHAXbohg=Q7lhTS$ir;&*~ZawrP{3ZUav$cCKU={Z0HN@;!m|0wE&*akh8;Ml#*0FUdB$i_P?$YBAfCiZnf5ac4($Y*agLi0yk^5kdRDW?oWX5QMI+fDne)nW~{vDh@KB@me4^qpjzfeR#?dy4(Q84hFvtW3&%P+1zMrXiO?rs~gK*BTegIREahfs|m4cjif!kC9~V3-w}xEAJi|{WBQJ<qPRY#tLiq?g$Dq6OpI_=<vBx{^Xd3a-BJrEY{bFwE-1zT<*3F=>Xw}15nSD9@D$74uewISda;euVVIagngSGSa*xJqmMVpJs6aju+cJndIPa@?&2E+>=`Z=Kp0-~@ON1ZF&@4A2s9;<BNk>=&PA}(-M`~#%LrbLlNLjgjCt7&WXxZrGU5kbyxO!GhravO%zErXwB|wH(ZNk`0iG2&edPukocqR(iGAhzp|wh|pHumZvlmr_3CNPMOTT-G_;iNyz00VcDT7SIyMqn&&3(}aMlon=f8Ya?gl_oEpt2|+wIF7r!bkzht9?FkM-{aH=&TAN1z=JD$lm6rd)P*gw)}jkQQTor&|6kqiBwVOM`ab3;MqiXjyVF!io_wXy`L0dZo1*2xHGoBK)V5(Tm0PAM?B4EhvN1<alf-+ObnXS9{S8S)*%4HwMS0aI1~*d?xQ8G12YLdgoHA8u^0-PFWusb>E<7F$r5V{uqhYirb$W7_*wdUai4*j0N>zVa92_`C^~>n+sFQ^hnGPz-?V6hwaU3vjJPBKavO4RdW=HR4QAK8<V(eg$V^+*1LD{PR(0ID65ej!fsqq}%8Y+Q-th9+)vE832r0ALAWzhTDb*6J%I4~QaDs*y*Kqvr-FtjpfFy`Cic4K`hZsn;zZ^u+Zcu~1eb_4Q{h>uyOeAiB3UieZ2aA{k&M0IYKQ|*mf7zEJVbD%nV+pG50=nD|^F1i_+D~9=$2P>XNk+mZ)-rz0-O*qD=m*~l>;ckf_aidxo<6LCCl?b%j9oq&ViPg-J&tb0(AmQ|6;iQjge1_{fRh#88Mq8WE;p_b#q97~BYqTk(Pg+vuQ|UZWY?;WtaS>U{7d{IbDVnCP3tsn4yHO%_`HPf9T|31yin0f2#xSUX2kb6jc2zO5Hg$(M|g-3r1EK>4n6y4++_w@;-?{ux8UD~BmqBkFX%7~>H&0TbGUo=3vy2SRbQuDKc6N9uC$N`|I3KqAFAXv(@UjO{)L=Ga1_@XtBokkm{6Q1&0Xx#CTw9QcqJA*VW?L-o-bsrm57%i8)>1iQyZZ~!db4RJHEN$Va+u>u>+WWB*4(0e7&9@3z%(;vOE?ft=gKHAex+i`uUv4Yo~$xr$0#qd<0~#<v~W#<;J32A?A;CiyaDuO}KY^>|x@l9_Cfyo&1kX)r*M3?vZhq405=!=7snFC|wwa?1!iZF5-H6QShYC*_%oEW-vQzoIOy@?n$^R6+SVU<9Pa=Tuy9OB3=C@w6R<Q%^A){g~w+r6Xf1Ql^^-VJdzv9kW#V(O~ixZkS*ap%o>Z_hGq9qz$7+xI9bd^S`pUDPbRSWb<mkDN_uzQ=HQt~_0>6%Kx?$;&)>!Hx=&=+V|(^Q&brg-XK~UZw<%;6FoDNlC*25U#<Bssb133`z!3EG1TR?L7Z8Sm<;^J0HM&K1qY;x}L9Yu1QJB|-5?kq<jW~Zsi*$8ca#^zZZcAug-IM}-6=x$mn110B%LG#xIiOht{>+CObxw&bCNWKUEU;qMv*$Q&vryWTo8j+{s5TWXZ+z_BX!L}l)LOB`$HFoqnS=Z^$#ew|2qS9lRNGp+6-oL_5JF3o<$PJ>!+OI*-b8LNgID!-VB(P7Ka6)l6Pg{W`1>?&S}<lNX327}L^4_k%zRiLcXw9MO~(p;^ul75{{w>4|C$Po?zr@p&?)K*nRkgI<_OmgQ3GIe!fuQ4s-r!R!?{CkGj&IxuLgFKv>_6bGE9gR*bj3kQAe>T2PO^V>w)o~C!Fm0JDT~r6^*4U=R+(vu2oGeN$7WwhDVD~Ywl==DZWfTC+v#2l7H~qI>lSBLAu311>Fze{Br?J0M4e`MC-=j6w)C$jjDUdLz3eQ2?Nd=4)SBTwHzSjSO<$8v!wA(2goy0?uhzi_1!qCLZ&oSKA5D;Y5yeC=uKbHZBm4v@Y3x%WKy>+co5OZa?0X!ZmZ0XCelLSql(B(1`AmUV+IsrLG5C`j9EnO&K{qevq*#;#TAZUC4!3U@GjUBi&!6kJP4z&^=8ltE}VGB2uiewl(JaP92HwcX$ZT_>^CN4?O=G0gp0!`z2xieUNAfM$PEFalju@%orRr%dAvGVylQvU9xs9!d9S5iNVDOF{mU@llE3PC%8tWI)d+*Ed;q2jCv%m+B#R)YYHv}_<<VwYLQOWZH_#<Ckg=!o{l_?-1+ZW)Zmwf)yj>a?Uo_~ty<Td4aOOfoh7jowv%biUm=P+h{wK%e$}lU5q&P!yP+(VvT<PCjep$H8ti!-ekWd|ZK?`Aj&5Va=Q$nt}(n&dR|HsYhp)Gy_b4t2@Y~ipvcJ4l^#)-lT>_je?E1TBqXLsbQ{>v1Qi@BX0o?cywa#+qC2xBpOJo24h<IUtNcU_th>)j`wGS$j$Y~9My82Me105CLvEe5{wb06ML=>I1PuZHx?V?k91=LY;pe=>;-4PpKQ)_{7}Z6D!ss|;`*ly~y4KHy<5iyKA^Fp2SeV-S(7BfNZDZib8gWI;7>=-30$r1QTIVssvEfdaR6#EXXelioc+`kJ2f<4+EneH0~xR5I|^`1{MmZuv*0=dAk5Pr|Rpi|yBD7_Cn97F>b2RhX1(M*p)b8oFw?$%{)qJmb|jsHyXo)Z%!Y>jHjSMJt_dsD3dEpcK;;)h!?g`=+}q`|y4O^g$L+6ceo=TItjA!?>6m<HK;{BadF2VaFG^4;GPgU@cTBlO?V+Rt+^|O4-5+$>+meeGZdLnil;jhLf;mX!#z8WtOV%sUlN{P2qMKlyb|_a2OFQ`@L^rOIw{qhGs~Q(+R#YI4+@TITH^I6vGJqW7=1a3XqFYCtEw-Ncq1KhQf2R|9KLNAYb?;yNbvC(Y-Hv;)BLeBS+|VHq#S1TVD*ouM<$+3HQ@+hJkrmqL`sQ+#ingfT05A8wkZ#*55e0_UKhSiP}cvOdKN_xLq}!l5#{GfzfisxytTO@LX&Ff_I{#d`>47mk>%T<qzDG@ETv!3tnWQ2@WlQ%O{D(s4GQEi|Uc1zu8j;&ur%%zs&!KLZ+QNwDI+3>Jt%U--4&TslF)f9JLKUyL6L3f|xRb*4MBl`9)$+6jsv`kGwt^GinLM0uzBY58KTtm;o@u?!9elX7u0`l3V$`*HM$W7r%Bn(dA@hU-9?+Ewdo=NOHpxX$o2h;zqWWxH!}aBPJM8E;}eS7fJ3fGJye1#Z*q&^_`9V$&nsp54r$Y<$9W0=o-=vada|=Y`B4Gn%!<$K2h-(9EUshlSg2i#H^%1LLsj4!$;e?_p8wS?*#Act^`W6JXMJilwfj~CYcHZa7Wt==E-3gj%?UrG?M5O3Yy`eLire9`{1bWn`5sVdb88oExNFV8-79ZI~J~M95ktr1Uk=@K&SzFetSL_9U+4}k>uvJ-o`2@GgRNG_2Y5!(^H0Dt%+ikFCo=r68Z#velNyo7ZPWmrAl1d{CGu>EC;0nw_7ZduHk0H3MUu|=497JPLsiCmlshdK>C(o%&Ptl3fi#TRT#T^%SBI|o@EM%0<YRQdu?C(0#T(!JI7}K*frpFMeV6=RET?;76e7^<Moy^L*2UWZxhW2iMa|Wm%^*$#wbN?EO3hnd6&p5yZB^UcUz9h6Yz}mt_v!lbL$Ewy$$r3uO!b~DWX~*)ErdsZD|OeZ!ULlfl*hWO0G(!CE+j%B;O_2h|Jkv&t{?fb>9a4QyD|Gb(V1>xVGgbKkG4|NOoL6?JdMbgxh{FdS3V2f&AP!JB$TgYu+c88PkLhLu)n8M+i2x5Ce9se#9UU07isdH;@tvH5rOh3<biylAv&%A)k!4U#YfSu`dJ!5l3(d&n>w>BRT1CHIOfTMo7(iMt4<vRvRuBE`vk955@1((G9LTJ8VA=kb6g1bobYsd<MFWM{r?V+kM-cO%ee^KHy%79mNnqu(h}@Q71q%ibuYf!Z{mJ^0#k%DwA|FrPq;tH|!Xj+8>%EeOp*K)nsrCrP<46NN;mgtnXpVj5NmZ$Qydd%?h{v?SKc!h3jnG`Uby1sB=-L$wH~9Q6H%G)*<xZSYM2^l^b6i#Q7c@V1Tj!`ZXP~i0N5U;^BwA^s2|8=QWKF#CsP^K7<-32R2~CrE~=anrpQB>2^>8+5-No{Jk6WbgbLS?gOa3h%bLELj98DZ6N#~d>kPFB69@kUZNDj_4a%L0h|+V<j?ajOiRw5t<^xq4R{NXD5@U7orCPY6b^6Z^!$_(v-aHTbJv;&RPrEeSVAQh|ERCe*1OgE8k3m5ZBoxCg>P>I(WwZ;0?9KZTmdx>$u044EO}E6FwAgVnC1*jEc`Ba7d|}1I^rFxHSIG{Gs;PN3~wkps0KLxCXs^#B(KewwF>C`ud)ed=W|8XpQYT5BvT%la@Qx9l}FRWHRA85UCfDdzH?Fa5Uyd{Ht9|#{%zgIc@Ve(aY{po4IgP&6Fw35!GFq$>5mw$9U%o)m`Eqk8}LM|ACi`i@-KoTvxqc|Ty3KqUZ|M|(FXo&p2^wv!aI-Whx9oi*j@j+6^=m<$1iN!a!KI-cWQJSh)4qQ-YR5?kB<LY3O@TejPF4`kO^Ftk9?FF(dDm-!JBjW=0mpH788bgz|Rm(!m&OH2?-fW5-qw}Kr4Q2&~VK)dEzlf$5^QoGedBOiBlXf$?MwnRG>#I-}$i{A?$xmmx+)2i5S^)z5{4A@e3`nXWn1ltpAkKV&Mc#h56848~!dd5>M<F%k41RgF1_WBX<Nojlp7<x>AJ%D_|4EHU7@hwZ!@nY>P{_?$mfR#Q_B0t96-ZGgMMGkOGwrlaS+qY$mp>L5BS=A{Dow*SP8^Gg_R{w2TdyK0gYW1o+a`$50bKMzp+=c;NrIX^4#kqWfaju0Y=McHHDF-*n-fPGV=4O5|e(DWoO?`N*imgI`PddBHjbC}uKPb0>BpV!&FTVD<atlUt_S&&<ZOM~zJ2(e3r@p7_dg>~j(wNG;*67<z&S>0c?<fPk%>en%h$)!4}!^W?lKdf+qo@`fE!qnX0&<1(wi*P#4YVL$p8ir;bb4TP|>fUbJ>Uq&4s@?HmWr9CIZDq<N{3nxArO`c-TBP-khKz<5?k2<RgIaJu$+g~mq3s)7A7MPG(u?)RN%mK=wi(|?5-h&n&pA834sBiMKx_!gRt_CEOdNkq~_oHEj+$+pSMCGn!-crD=*}-|nqK%Z+o>?Col`Fd*Dtp9V0q`Qiq!MlPn}yZv%x;~>ywg&ybdBdzkjmJLMd0a0{0OfP2*}@G=oDS+_zI9o&u#o`o<)di5nwXmrR2ks{qFXZBB35>aJKMGD#@dJRu&Gw2zoK=)606$IPU71-u`3v#1}<u>w7{#Hw*+vR@sA#JJK4-2=Yw@JtNGebRChF8_C5`yzbHSsPrqoG$MoNfT7O|4I)50>eE6z>76?Fxc4ZqXwIb*?{`I>RT5*#2hkN*ZM5z%Oz&(|UpTWqL6UygIeUkB68Ch#83y?X0ghic2uO|s8_hsttd^8+R19);Edb?KYX&ADlvY@|0)~~5qvt$)_yR8SGQ{NCb&-+yxrrPqt~9aGj8E1v)1?4~nb0}ief&IT1gO<~$lA68brTgZwd2>o7V<FPl2**=ACn~R3>oPOE^5efE|e~vah3A5i#c8<^I>QQRMy#r$}OiS+bMGEDwmM_k>*4fXBZT?BV6{dJrkh4e$+Z`D>l<r3!E-f5frWwB-j^%6O^1(@fa91r&5UcU&@vKExBgfYpykY5x(COB9c3!A$t-hjU2k*WGU2zm@@FMZ0kuuRwV3YXB+&nDa!@<SFR4kXZOFU@i~XRjn9xMP<^j$IX}c2kt@^RKZB|NKNc{eEhhyjSI~a;uOB8T8kgg7SHBhVY#s))P%1kGw@2b+X#Ygtng?mEJ^E`4t!36;W5^~lR|4n=5zg_xb%ISN^L7O}u*@C94i(WrK2fXNGN^1;B)wXxw`CS~h+9s)I(>R9IrOL}!*u+>;w|KxxSgRKqIGpiGRAuxtZZC_c>cRfX6YDDm>yj1Jys1kY`bXd@s8i6v=!R>C8FmzHEbv958`=fA=FF~KO{oLxdbpe1wl@EP_z*Ap&X6qY9s?Ok5)O#cP61W;EgWU@Xx-0B8mgZB1E4kd!}jAs5cv!XU`T!e;GU+I-%?`;J`zjL6hVPhw+GP{LWD+XX#T-{Y+#c^BC4eP$KSjU&DjSdg&Zrfe|2ppYfKoZWwLT;vBuv=wTc1sSkE~nP8)LuP4sr6sh%!f_y4#6x}s|>p=^NazSso;4r{*yX?6ytMW9s1MP^`ykITek~Yj+Q_<RcSrVg-(g_~i*U`F-<&)Bw>0i53TF+#3_A(rsXj<x|-BFL%=cX&I4g%2<*_Ukl(_BhSQ|+h)3S2>x<V1j$?DbUuuF#|VY$|f=tIb5m8cRZMUzvas_Ho*d5~UWk+@A=(suwg87l*~I*&;EEOQ!!soepUxvYaiWM0Gk8=;<dLg_f`GQSifQPp%oR$A9O<*f^~Mqwenru)PAjy1<L|>nGGgz2-vn0INtnAL8~t_DWPPM3B)}!Jo$CVJcOEbD`#JlWE947tQqER=V+vuPU~wL}(quIU%;|b3fhbGs=HF${u(dB|cRqnS{*GbifZsIsGUNS1y_yS9kdX>`u5w$Uehaq(qxhzg!-M42>&S{Cu6sT6Sw(&cdo^dwlon3|oYP`~#Ucckm5EclGJdAG!VlqEC6|Vl5E5#YdZ`>hSaKODp`PdA0z%g01=`Km3XZT9R&m$h$<MjV`Wr%SeM;nP*6_c=ib#_`?h|b;2_qElqg_{D{-%XLb&q<}*1)rA$>PS9&n007R8toX`vDx?sohsN#wbkSMVJ&Ltg{tLj`|Ew{Y@5lAF)ir=l@xchmedvQHUnU5<R-f24WEwW&TUSe;DYUZ;Lqk+OHopXMMl&uN1Wn}|^Izk4?pr+RwNa^87*H>W2-jGjC8o?$s^su3bM6a@b)9+Zwy6Okk7@OaV<Anm+$v;HwX{<451ezRl7@K+wPmepfxQc_k>IT_WS5?Y+SV9Erv`uFFNH7#DlCEoZSsktNOXmbats<f?iG=!)$du<A>fyQM>M?@Qyu|~@;WzFKZ1u9jEsJW|h)#tsz%!Pp;R0`m8}y(dqKR#F%yObkzmc|pZzamkFwsl{tkFipty*0in|K|L*pAith8kIj4aXS8wiOg3v4waJ*j6meaZK!!m}&MleU&NcHa^b-Y~mC5>0NHZ79E!=4crQq$&FV*t5ocuih%31@nHAaD*@%=D?d?z&RIOn0MIfY)OZQv>ETe76TSWm^u91H?qqPR8#HQX8fZ*kz2lG6!Lck^hcQOysc6?y?Hyh^CJ{A*w=_x+<n7`-@~rW6*`QZbw1BXz6V<J1eu66hj;<iZJr}sVq~!-LoC8NXdyf;Jv0b}YKt0UN!n%E1c44Py{|j^1gf+Y-#y)?~(BdU*b@j4ZBUVg!V;Y_r0M{&s=;AisTo`WA0WzTWD`ie_o`c~lDD~lH^Z5g!ZYt5k)PXxWA>~vNY3~_|(B!Ig9i6#)J!iGyphwf4C6JZ7Vq@AwYhjTv+{*GxLH9%%&`879fksfT^I!`0yROl{Z>JI|NRX^Hz5Q{LA-nBa(+klm0uZi{+8|X-vB7J!D5$dvHOmfS32yt5aF&4$4UVlIIGXv!(8*FgAJ~XWZ67mT!{PR5=b4E79vofW_|^8Iz9I7YuJxIXYsl$~l#C^Vml*e&geW4lq;;H!z#@W1dip6ULnS9qv%zCKMo;-fx^mIc$#Se?0WVyRu%C>8>bj3%(JOJ5n3Pc0o*N=3e_P68Tr?Y#Gqf9D$Vxn|1n3#C<OO(@i+|xKA_?z&`GPU_644aAD~taw0AqI-`y^C7nhz~E42H=~af>Y-9NFGfi#wFE1;}l`F8@oH;F!hbM2x#hxKV%bv#z?1!Atz+tM3}Fz>!B;2C&&?4$m_!I@H)5pJt&Wu?5HEd04~d9UU31XA6^c7TM@y6TdUtdJ3s+>XYb38@!E@ws;wDM?68OmDh2y@=#Yneua=BEgDj-po?BX#UN8T?V@!<{1BFdumVUL;({TqykJ{e-Zox;L>sjKzx+xLQ9J>>G-$;h0_wp66R~1g3((7sl9a3QOq#qOr?yZQ($h34#uqq^kNm$e@ZJfibD8D|`bPlu=@&xyk7U68?}r3-rW$Vo+VAr@j@x1HP&M%i<MgvI&NA@kH#kdXj1PB)o<-ONHfr<eoW3|D%6`-h0cs|k*!^9XvT=#1>q~W&F%{#zpNnI^mS9@JMpS;ND+ngX{_m~h;Mj$3z3tAbtgiJyBhY3q2xrILh6~BXMN45TnU!Xr#V%~PBlIF1#EB@er5^^9zNpN)q%{ucf2Zf>!mF8ThJfpqXMWTpM!Qf!X&y5W+`$a@C4qz6YrN$Z!pf)4FMs@3Kw<I|S^^@Rkho~d?$r`%Ksco!E&ibM(#sP<Ly7Eus6~-g?sUS#0!bIx^b?A5FAp2q2)#_dzJ2P;cI+zM@Bp6ysy<0FT%K-8FC^8Rnp8()H3KK1HC^nK2<W>51S`<#yr7{xkrG4={Re02lN_r!A)sPXz@hk70ttLBLDD=;hQk<pGu<uH$GE}$s6$Dzo^xpou|qp2_e)7K6MV<gV3gIEfK&fg8Y1VPkvIv~#lRU0=?VmkUzz)|ix(thXm0cw=s`c9T6~TKIz(-13JSu2W%IjWA?pBUmPh&KR?(hiZ89*hRYd)MDTG>HVUBaeOcv4CqInzW2-dXHW?jnzK1%MhY<yfqn+9ALREZS~HtcVzd-PN+Q$z=nEpR!`JYN%_50?lYj0)WA1>aj2>3x>u8wv5hiea*W6nH5C^oM{Va7_)SBHt5VbSv^F-}&WE0agYI=+Mq1zffvJm;7KB*od16*2&&p4)B6yg2LK*>aZ3{7+$%ybbuJFtc;-$2fU$YQ$;lZe{sS0@yn#A>esQ{I6I-A35PAX*-$&G)jdv*x)d`n<Fd0uI^Dl;&`z`Nfc&QHC$zjg#vqk|t4CiO)-dGQ)V1W*$K3}H`IGxbzpklqO@5E>0gPi6Ui%A1<&}p{*(9k5h$m<x&-fdU!SQ@Zd&-S3WfL|9&jXaXgb>}JiY5p=6XTlQFhfZ?-<ZuOU>FOCy@EN}kY(_&@t|brrO}|@VYG<&yb5SM!pc{eB?4#(jG2cgIg=Ju!o@qh=#=J~OK;Nq2$|w;M=6=JxM58Hq6z)kdxm$=AA#XM9&Apyox`%Lr533qA+6NtnF&??0xj(J`=1jC{dVM=*j)j#sy6o-viloD%H!sgA*T23z*R-qr1nt>GeN=fMnB~t7cSqUL6gB!#rD3a_xN-Rh%UBMk>(q9MtJI5%_8sse`jU6?fi4kD$WRwcT+hD`!Xi9pzBP-_}%+LXFznJpwdDEM+D;Z<XE#e$n0LJ3_N7+l(ewjqDW{p?d5~b*WSwas|)7JVg!IU;J_lvAWo}1|F@k(=A8O&=cPm}S+PZcp(Ur%+Cx@g5-`YrfvO@4f&vm(ToH6bjVFQY80XtYmE**I?sf{hkw$l(s@OTk*Ivwz_1<Aq(5$QYMiiX(o;K<h8IQogjWrd_3C^AGR5eqlc;WCE%<E^jOutqWP{{tH*g}7Id;O`{@57F{#%M<lWnr}1k}yLe){i8+UQ3OhFhYyVjNPD%4Wyvr&zb=Z_p&83-3^e2hkpyL5+l?@2kS<xc7pL0*pxT)^cG<V@SCx);Eb*s<2G`j<ztld;+PtAJjboAm^|9J#Q*$s?yi|w9>6WVTfty$lFGkj^7g>=635*XRdTiO9?c`-m|27_g*N#b@Q2Z6KBon!nb0yv6kXnuC-wanByQ$jHvMzZRR=cnh4F&d{q`@OjXcETFFMrulcCpI!~_8<I=RcB*q`bX)+HJ7dZ7Oy+{z3RVm%9!G(S~wZ%gLc3aK!tCNDji;o#LuxVjc1a$k-=@ly5X6AZY+<zy=AHjR#$$H5{%qAcXXk%b##ApMRlMtTiJlNDV>MW&*g9k##Y89v{<wL2`P%mHn%-SBnqpT{%U!y)`~00T3qh}jcgQv`B%DySiLL7xi&>x@M0t2~SQjA51d?RA)ixwiFRZf%=&mS<EDr5phyY5_WdAQwNdRB>`r3xwvFReT;EWkUNr^)C}jG2RS#W46E<I~Se7aBmBmt3m%&<?>0nDJiK`32lQ33JLTd^k3vZ*abKNf&n=Jn9knE)Sp@QW~1^Zd%g4iR_@#1#NO~shv=X*A|ya$*E^Q1+57%N+}y|WTt|)^7!TDu*_ZXNWv82*zrD_<&)7Bd#!WrOd+FU^9Wmm9i3W%~NNhMlNKUA3?lnWky8YRnKeqn6^SA2bFMf8+``XT&%D(xTe!*lfy}#Aw_2xYF#W+3j@(&rWDzb&i%TpVCXh2XOAwZaPQsnM0K5NE#hl{y=&8m#u?IZKC<+|>8ex8__`|rGb?R$%t!R&5aAVVgBO9{;eB(w45%|ygKU;l4Je|N>iUENh&&53`kUp<>G-B;~@?ao(R$(_EejD219^i~WSNG>W>C(|<4lD$}_H&c=koLm`Cm`g$AXyNU^mS&TPREegRvEgK<MpKpoS_KW)wDF-rRi*-31?zGJnaI1@C_I}Ck@qvto&6``Bkraz#TY{=D?FMG1VU6Et@<#bgaBBpHB>+&0;AbPFCrGEX&)&9milU?&`M(hL1hVwMMh>?rYXe&)rZA$MAx-qvFuLC>O!CPGB>1N;NWy6W~ODz7H#U-TWqRD#o02iw`f(SWvYa<GEgcUZ14aAM56)8kPv|(X@I1G3WjJMug&%RkZ77TafHZ-K8v5vI*Ec69LLkfOiFbzXJkfe8<lVXOs#=F3siYbxI!)h(D-~>6nWORUw7!Rx)^4nX7)2$BEA|+-6N>-kY)hkMG2gaj^yar5YD6kiOY&4wLyZh3mbEqmSZw^wUFrZ`7mZ1uEZirou*EN7p<w2p%a~xDWgeQ@u;9=+#!`G(wg8yXgU$XA;8mFjSwIK9L@xs5l#S>69G7lQ)v!NhyuDSlm&p-qY7D3`CO*0u*yPt_(+rFfQSH|=BX|O1k#qkrQ^L7Ir~@l4_Ep4Z?VTkXMll=0Vye*2tJ$=bUdk1_ht6RVBrIblFlH72m~OSOp0qEhVSaqY&`gcbQ_ON1oD8`J7GjGK2U*jqS^7M7;)DX<HZPe&DcWop}OlBtOq9{Ce88@1q?3!%DuW6OS(u9lB60WkPlu&B9w$KQ`=h^ve(XAOyAb^Kj%9{{r*Pf>}Ez?XUv$Noh@GDrz2~|eN0}>OwLw6#<|_xtAfKmlM(;@cbVoh?K{2e#K+BK*>{|pQa`u%Eh;jGmyN5QkGa_leM#S(`_8=ly?gk;Gm6MX6OrN2cr?aPV=oHlJ!2^)xww~nh`)cGlofg3$;p;Ao!b{VpBHyEc~hPFv(^8&sGPrZ?_~Jes)~t;qO<;*F&WGD-cA*q<=LH_kL>Z8A|FG}{ZwSear{l>%*SPHbD8n!n)L7YGUs8}Fb!iu;sFXLqytHkW{@Nts1J|F0Ta>6SW5)7!XqM*!r4?5hyVdX+MFC99p~giw<2yFDnrvI%!f6NXlyhr&Z?1xF;SUVw-~50sEUSDwFsx`BefMG;VcN+#Fpnu!=jZ2$%T`-woNiy4`!LZi~!ltXwAfgv#_-)%CJ=4?V@EC$e5t=dc=oU7*;K<JZdG=rh=_;OmtR?rnJZwolZ#Tl`*o_3$b&RL4f<PqV)2v!YV7i3x>qwX)4-!)j^|auu#!lv8XH-jYRTLQZk|$X(JPUG(=p;Dz7pnKAsV}Lfp-NxtLaHk=RH}k}m6$V&sAeNs=T<5=e*+NpjIhY!>Jv0)b3yZ0aV3Lgwa%n{04k_y!SBC&clRnT{b_F-~&v#<*U%F*`_XR_mf6q*l3tzwltSGM&p3v4#-M-tea(g#^UQ!ObR=Xs>U4A2TnE6E-@ekHx`csjzf}kFN&{PL!B*Lhf=P0maC(yEVaXHn-CQ&kE3Q3b+g70~a~@g;dE&r5KN}sKj^4sUi{p00Mv@0n<<b7#a_Wr}B6#4znD_^zH+M;>uLY4@KlC9g#9XgPd`O0RjU61Rx>|KmZCyah2`<*?ubo&;DMc9;PEI=j*n#{GGXuAgx>pvkMb~$kyP!w;BY>^O$O|e)HO%jl|?QFGe|kLnfWp&}c(&29I$DM!y&C@&LwTvw4&@#yz|mAq{imXkVo{gZ`HRF17)m8?mTcK^_<eqd`OcHAlm!3xhawkkcUv?_T1lg-)+@eM~8Z3ZBDCt70l4vK$J|7|Wf?!a+d?1(O>m%tBd^x=@Q<U9t~5B|a!Q5o*%x_zQNU)#cWLyV>QNVCrbiOd%$Lq|6eeDIa&f-@FRo6;ra(ru)$JL!ACbU0bT}4b{5XoKZ*dN%xl=kWACaiF;NPylYB?j`YHbkz&C8GZBGI`RS+THzZ%VzCud(bHi7g2oZ!tI`Gv<$tZs3TN$VCc(@EXBYtes8{D6zdZaG_&_^t<4>r5+JaMf1TfAo=gMeH?n_~<l<*H65A6%A@OxUaq%5NgOS}A<*>GYvUHusJ%QB*~$ZzQfEhPJ3{4>?d_*}nK2$!6TqOI>sCkpw*sPhRN4%zd=kDe@95l^p8EFJ?V6jz^m8yj3pyP)@`bG%J~gX0tGgXv?jB5ObPG_et9Zq`;8L>ZG@RR|M8yceL1U)9D?zy+AYvz;a<r22&~3bhPB(wKpzM)&Up6S~nHi7$He-vqhVBP=kXP(jeea;>i+4b|Qe&uk6+8A=O{~rx?yqr!l0($58U<B{>6bTpWSq%y2>d7Jnlwhl&1%NV8I`)y?ltsLBnk@2RD2hThnAk%v0IoDj-WOX8or<lUiP1h?rYOqCEr$aF=#zI3FnTyvk$T1Wc^jf#m4u8MG{48+q?V|yK4U{XjEas@My*M#Y@&aC{B2tPuUxRR3|w*0o*#e&*<|E+SqQ-jRc!)Y|o2Cpq#(J58^!yOuHqS9W2XC7FerpiwF(71voHU~||=7qJeO|W$AW?;ziO@NUkdQtxdEiI3DKwd)=tKsEuQ&<zZ&-7%}5C&j%Yz$AXg?7A_C|_DmHvCV|6$!Ezs@&)1^@%ep#%LJw1G4FSnk4mx;=%`fai3@Q?U-3E?$~1V0_iF{^gd`b2cHw>en^1@kp+>bP5#y_+pg*b)6R6|g9G7_YbX^{B?@!j|LDq&>!(<i*l7$L&?*zg7ue1QE`4o_$f0C<Bs)?a+v`JTokQXBv73f9s(7yzt%Ethqj?V~Ql6moZER+54j@AI4c=8im^IB#DxvR(49@EXMGS4Lq2`#ruKPds0DV0Y`iD~xu2STJ`Bw27>+pq#`=<LYn9EH7GSS&KRgz;@#teorAnH=r`jWmB$_&=c9i_CGh*g{c5vLf=I`-1XU@^xIf@TI}V~MUfH}fm*EATZeq1G#5o}aI`3j#x7CGO3;(W!rK4l-)epPOVnOx93>goY1(kuCqosAo;rCONl^w!IFtD`x<FSF1i2kA10zX6fjZccQLz9?->!`;4`T#s+dB(q$HN*`sl@LU0Mm9+u_chEI`h-!iapdm$8!pJEWJjeXk-M~N*od(gFITVMX-g+|7(fWhJeI%aITa|EXq4|z)zew{lvVjP*Z*LMGtqgy7A%{q6#gU`~nzarX_22ffzBV@@IHtFsaPf!6!Z>azybsVtuO{2Q7GsC4~<2!~01lW0y?0Jk-aTS=ex}fs~w=*Kd*0oyhBBcnd0Cd{EaE0D`B{8(R(!e*l3>`fDFbW70hv1xAh8#AuVBpyZiYQ$*f~S2G-`PivfTrw3oKIDN3EQ_xdOf#n)1~%uVs#H2n+b)Ty_Myh`u=NZkZ_FEO*Oy%De{(8<Nfs|!jRmnFD3mIu`T@s^uJCb0;f#@G5$EN3~dKmAP`}Mbf*z`@gG>rc>h!YO{l(P=)OJ(fTA~L1Ha2enZ<ksuzA1Q*Zs5g8$4}U%*r+Kc`1j|Jon!xR*bJG3-L`ZIJqGVK0)iU6zqO!g7%@=)$~U%5{ZK~v{CST3E@<NT_S<y>C=XNbaqM{AwnP8Z80VBb&8?`mN7Kw#uZX1=z>h57Jg+Efq1|*5vqWU*~)??1Ej7A--WR|p|w^g+zc1Ew{~{okUGvAmS5vEoS<X67I(lYL~VfMlY=C}&QpSBjIy#TM?V5bRIr=byM#e+KW0Z&=Ry|N$>MbZEyW)-iM7m{jJBmve~muJW9wz-O9oYYKv>$55rKde)laVf5T+0hkN1Pa2AB5lIqs~lTZ<qs_+vaVVT1{KR)XX3(9}b)Qnjy|XxFkI<ihH&BooH-+!tfYLfB_GWLczW>1^^`>!50uf7$k%c~HTfu)$&oMPLNoEs%^ODm3vGhTR1WS}9ez`^V0-iI_XD_}KQ$8;AMT)@MNSMI`1!O;aF@MFnER(fH3g<H&c5>kGgDp~tue%aiBQyqY91&J5sd1|P`N?(@KC2qT@wHu}LWeax^p1AHDES5Fq7W0R;Si{B-Tq06(M?_|pC!v`8ax~JB5SH~bTE$Z%GyMG$C&u4~Bql0Fpm9(f3<v@>!NYu-~)T+ZXQ2h(8GF&dbk=ox1UeGgAb*$famtW0?Okgv|GHX^PYuOLtyv9VoZ76z06()A@6<B(gFaQe8?cz1qV!p*VJ{i>52Z%x{)ePe+vL!9J#TYd^jeFPtXPa$-{{D;}{-M+8RKmf>&k-5|zt><8+fT}uIHOF|ZWie<&Z+GF-rKR2JhaFccs<t-IWaB@-uq|BKln$1<IIq~K?CGKrsZ~AiCnqZoiCn^I~MJ<Gtq(s&IvDqsmwMf($?DE^Q>|7Aezo8Lguw($?mdfTjM0@ckWuFaT@3br%=9=)}@t|x&kDu;?aU9t6Tw_JRmzx7$T;H;(In>Tr1BSwvai)s?fFB2qDQ3z+jC(jpq7amqI{@BKQ&4$bIBPioB}%Cl7xvEu-&RjMZu^`Wp>evBBAz>6a=8^QkXqEcj;?e5T>Xn))*)J3WPgGPsh>NFY-^!a+0gEc?->CU*2u%ssl)B8w0;eHvO?R7024c+cz`qF62IdIO;l+PaOm$EO7oGCAo5{Yh^4e>9-P^aRvSH4Op6z$`0=wvBLd<)>O)P;LUq)X`?Nf+SrJI40age{7{vHe@xqgaaulg4gyHdB;n^?!iR<{qY=?F40FW-nGp5+<3yMdqvO$+{VAaRX0r+b{ud}iXR<V8A&Nh&gOc_EDrG-fpqPDYVW!;8ici|^v4uPEwQ%?WRk^%tAc|-+f)m^VoY)rpP_%`e1Z$=S0(@O=btJo%;G}PXg}tU>>_F@K&JyAVjCaL2NGmT8Pd{xOg;n%mmI)tPw?j-Lt(5xAV{>rs|PhfP5`*p(DY|TO6(&F#6n5n9)Uvj=-AEOda1>eYbm=CH!K=U9NP!aQC+PQ5_yG!#U!GVX9cJ-O${(!JV(<e#6k`!7lFl0A|NribcVm!TRHZn#75)+;k^Xa6#6sQMd-FvEJg<YlF-)hu+(vh<=RNAv!UufHNweX4}st}{_zZU7Nn#JlI(L?<!o4FIz@j_*{rxuZhV05;JO&-8BPvnZW4cj(4f-(8PN@wc;;vpaJCs+`K0eR3IWs0+dmPf_3HHdx|M@>G33Zy(#r$;7z+S}{2g1*H~^<1`C;#++2I}}=7PM(S{FIltyQJMJ>N>B<H9WrNz&d=nb<>QWj?omxiJbO=@*1bo~K%upZ7%0wO?Mz1moEi@4KAmo<%U)$1qQl%8{(b069*NJTUG@0}1)kb@{HN`5jgOON0a^$lDWe4+b1Qmz#MPsDjTDnO`PVgcA=x3Zg3DMe$@x(zhLRP~8%bHy5ZHK+e^hzz^Ttp2BumL{YHAPe`Jm<$;D<tXz>__grD}`kSIF<Wi-9_MWsl{ZAg9UwI&~j(}!O2CXe}mV+v=W4X$-js{|L>e~f89I~Ho0q_2Jhqk9y9VKC^sUH2c-eR99LAZGIRBB9+kw&KsvWi!D9P3m0gk2Jgqd62x?rNkIN24X`g}t&Cvr+ecH@X&IRe}s72=l_>mte*N8;99T?LBJk!X-?W;jI}?Xj13`9|q%QYgd5%@S*#luqiV~4bgt@JU3V)Q>Zr;5hMq<OOuX-H3{B}3J2)2S&WRo#G9!1if(Utx^C2HqF>W(hCjP{P5xBTrq_-hx<z7vZPYd62Rs_VXXcm1yJI*=_W9l1j<o#87A3Ah@W*{SIo$*5--EsXyfUn6cX!%>74#fK3w$&G)_#P~UxoBb^>RHs?`5F)1&-{C7eAdgu4{$hkQWO{4Zzg_3Y^f1CKMqh@4$WpbXCjCjm$mN8f~hcn+vpfyuT)}TYz$C(C^zoFSTr;BqfVqQh0~&5Wv73h-6ZE_7-s>gOau<IXpx7172HndPdL=X!x_|4T&?ZEd1~}3;r9zkwE5bL-IfXUi$F<?mP=bfixUk+t};zEOgv3nubgUQc?dAWZ&Kr#Rt)`e=*GLYg?D-D_<FZsak&X0<mV+?#z58AR%Jsbc$WO%MO}U)FlRyX@$-bE+!6+`1YKqzk}$QMv#~3RudV5#5Fg>7_dLrjBm+C&zu1CrdRRnPfrNi@$4@1*yY|-Tq~n#hWC++c_C==ZMWJ21s^6S1l<Yt%tbab!g^M#o?c7YFEh0FTLULhqz>1ag%~1cE96j1$(k&Jd9R0--QM!-W&acuJ@wKAk3_5FOC4O0O!+cwV2Q*=aqR`hxx$d})8I1F9)jA5Qof`mgya5?@yU3Y%>n-b@E@*)U%3zO?*^pj>)}i--3I|g3Y@@oDDAxh=8)q14h)WDs)vIhDwVuBZn4bCRBY<<P==N=VMTXQ2t`P`MInUPV~B(sGTd#<o9<O#Q?EGzvDpH9_r7f{nDm0n>)n~s1Mv5n-o4u!Ia(dTmQQT%TQNDXh#qdm;S?@Sdh`Xo_R)9D+r$W(PUH<d`M=@BNmQ(%)mE>!2fW^W=W{e+usmS;%Q8Ix?Y~h9D!$%HB%`bmWp;Yzu#D3+@$U=0AmBje;EM(83rZ&J&ihz0VoTfmDY{aGcv7-MAOM65%=zaN^H)1?!@d%cu3&AFVpO!iz=}LXz=mSx6!AGRDvBT!-wnj5vA-|~&|v<e%ZNy@M+9tNvReg;c6T><s0g`toDAjkz_bZO<M3(w3C{^Dy9y8Z*nnX+&?B*arrAN@LjySz$NLK^6c@A)I+Iy(V3^G4l7iA^F@yr9<@gt15nnYIx>=76BxD0VaKAu@5QWT1?3HK^-p%tunGvM5JaR&KwgpY|PVT^dl~TFHrygWh?_46bOYW|?tNv4OT-W3OAt}~l2chW;W_+5*2}NJVW-(7d4MmJR^8uY;gRnm)V}<F1ke3DWrS#>CnqAcE)!D5Hl`OUc03UT#(=eH`NjQg<#oU@^b@J6z6&gT#hny;`qECYx-?A2P%yrY?;7rCi`_Z+KL{j{u;i{^0u}&vD6eLnOT`4;FH;w+m!tK`m8DO$w%A+;)p`3btNleYRIrFJCGV>5l3m`*2VXb5W`8eHe|LE(g9~CnQE&n-N9;rwjA65FyAANb+={Ubmek-h--NeT0y}7mqvA^r$4b=)KtKIUx&thBAmz2Y3!hzLv={J`|%En{IN_Nns4`^_k5YFEX0bZ-qm`MQkOy_}?`!F{t5ui0a^Cvf*lV&Vq*1~6rB2h3qR{WLE&y1tL^oI&Z0O!cU5O@v8vot!Ac5ocf3USUaizV7JL`You>`Od`>^#IKdlj~nF-!mK0%(YkMR=w{lOyFXkO&tKAR$LQ&9d-S=$bja5SCwFN&E*10V&)x8G9+N;(azfGnteQa~|1cfbSX@Jv}V#M{=JjToyH9-2h`+Q+<whJ(>DN&l^psY-9<|&I5TcExvf2_O#1{@D10f*U2T>K!K8`ijn3`OVFi^(g=Nz<vyDj;Cj+oGp@EDCw0|}fHPBMn1`~4akVm(KSrh%up>jB<tchcuJ4o&fW#v{LYap~fB@2QW4p#Sl&5LLUBbhoZA*?4-Te$^j#q>5)iAZ#1@68m3aSR}KKWma=ls|7n-4(+Eq}JeJBl$$<F*$V{$P=Y;Mm4k(FL3_A6Y~RU*J8_{y*a<sf%z^>e<I7H+Y;P4Cly-0U)8{BS|s**Wd@%<KguNstL(Xa?v;e2nvvB@ovk&w!|ny>4L0iRJP&X8`=EDY|6%%8<dC_6o=^ahby!)<q2~Tp~LSM1n?v^EG=0CSOx}2h$|U(h!*D%S4uyeroQ>^a*>fJq@P5$vl}w^RzqRx>@URuu^RZp06AGWMzxei-5Ve=7<}!RPr1P;wW9NLea3>LXKh<ut&5%vViV-oAjB8GilH-R2MJV!rQ|ZXEz*Yt!<{AQIyx4u!v@RL#kQyyVUD&_r+O)M@arzRcDgP;4fjPtf3zWHjlGU=3zh;c!1k+gr7Tit6@i3`#q}3fh*!u}W^Jz;g;4{opoHVm0|c-)w1te>2Z7)M3NDZ}AGPaMuWsXC?-Diq+^fi2K*Tgg1hM68J7`QWtVQ#Zb!aX6ZdUlMG@c)5)ohB3Rtb-aiusV^`@$--=qtpzH7rgknUMLpGmo7Es}W@fyEN1;_TFD>UxlB^HI6iK{IQgSfmk`i?&7(BZqS%w5`S<9cJZVE_~8e@&p=L1LNGrgw7RQ9EMQQKJD0vwHXoVrkTmtI37W?B<pAjPpYEs`^Ue}18$@hp9xO~H4lv^QyQ8*Zbmq$~%lJ@p$UV3VIb69kui&Ca00u}bus_bGqTjpAiJq^)c(|ocgJ7HAI_yj=(y9P!+~yHK%U{af&~e*c9HS2u7$dt;33@yD2zk$ks#b>O@brS*+TQ3XiG?0RiWjs0n**>doWttQZ4LRH)GQwB;-!Y#zjDpuM|*&l)2<$mwd_;BiE;y~(Z9lDTioG@Q@<`)5s_k*5jAbPXGl9tN^mBhoAm730=8)SnbXgt-V$zl6$?UkzudvzDA#hE`KZV7DtyV6LH->nP%@7!_u=&ex}{|jxe9owymSf0Y=_HK`%HM3ar-SKX?Z_TKRy%G3*0k$?!nQe57B%#t*UQ*0AN|8jJgSG;p$8ggI>cefVvUgfp8X{?9fHD*~6_J8fmvF05%XahJyp@b!RxqDNH-7p>*+~l?c6vSJ>D?q$}3H8=50Kfha4TRL0_SEecv-Fn|8qsqC&{T(^NSl~px((<8kg4olE$TT{~5&<j|1L6Xz?l?dJ_xOlG37=AVwT&{~AphNFeN**n)1p3z|#gH)VhCHLuNNm|IW453}BPGrHFS0llg;y{^LT!baN!eCT1z%2bupPV;a4LwqsW={o)NS`+yyCIhu)nyN?(hcLky!45$>Iep#0Brr4y;SRm+duOiSs^`DN0_e5><ft^Re!d16LzS^8qUu@t@ot)|p9>23|iCS**+$F@MNpwr}v6tWVaX76Rjr!M^?odc4*Uuxyc-!-0+`R|sc!egOduAXuMxVy(Ke0BBLIkg`P|$aerrKVoH5r-Y!#<b3J4H~*6Za&b{=kk4z1#PHL70q8DX<^j<M3?vZ*X$yrp5`dktVSYfyL|J#8&jewPqHgNKi3CYAlyI4vX4ZIkN~8Zkw_JY_rV91MFu94?7!^JL`SDbV)%qsS(G2hEyc};7=`+o09dp}F=fo&!I2;fUU9uk&BR9HT%0URnHHVS?3JF~U92FJWGa~}TCeY(HrRneaJEEgCp-sYsLpy9h9;7f>z81$d-<)71pewbT-bjnQ0r|D`rv?mdyUw(DtwK_a9(REeCuD4k!U%msLYkE6OBHBn%dXRi5ne4eLRo6YSrlqe&;+W9t);@wPPLMe)TJ%P6-?F%7=yfm*UbYx*YiMo6RHi2?zYUY{d2z=;?2+r%&VVj0BvM=vrExb?jl9>8m2<IG67t75A-)>Ye5LDq)odFzq!UBNHU%z^YWcV%B5f_(N|{LcUGq30f9tR2EZKjpFVf}8Mir9z?~RBn3=R5M`nm|EI(2GXR2aa+74HCag#8M2M}!}EJP73Z$4(SG2Ea2Ci)4DP_pwmv_+0)RH}QMN7d(u+Qhh-85A3nC9&beP+jY1j7A(X{kHjXxaUVg514*76Y^3JsdD6T>3(CD27~Y8$k{^ODNn%=8&!KlkEUZTew1~IA9*OyiygS!_Y_kWnBHUGw~Q+I7x7gEljAY0fiK!63({>I7(n5~x9pE6w)R^PZ>v<zq}J#n9`u`Tb!J0*MIPsiRtEkQhUL$qTbU8G#?Ay?=6PJNf0@k~AwdqhQ<X#^fF)+8a2cJ^cb~O8AE)>aCY%La^EYhnljo$ch&Q}sDHdd7?gh~d9RA7Y9^vK_lj}Jstx)pij^WjBzL<@-E<IzgbaciEaIY&BNG@W~dB{m&36~m4W)L=I{=YGB{E=fovB~U*-aV^#gJH$$>DP*hKp-rcdXSd*2Igsmaux_HQK-9Q1cy%ID-jiiH3-n6q~8_VcaF?fPXWa*sdvgcwII+c5OmzaYn^F4Ab+hZ&#F7KEWIiLvjynvFo)`vWc}s9p?8kB3%?*p%M}HiD1}oc;stQ^CMWKq<L%Y(dB+}&wv2Bn;)7CI^{NqU)jYbe2#>HsNgxR?SgY3>kc1j7!A1d^aK}9w4+kcnC{2Vipq0gkOK;Z8V&GCcq-eApl+3{U{wCm_H@w@QYTw>C!lO2nd7Oxn25B4QKW>r=1fXb{-S<obNFC@G_^wOVRCV4RdhS<tg=Czn5A0^tzNWK|g3Fr&o(ix()px!O`4x0$0zjqv)lY^>fN?580TyhFiNwog7f?@FVAv!%h2aK*vt&ewZ}H2G4GxAS!d-uel96Ox1#F`4MzXx+6}_C4R0v{i>jlwFU{~7jRp5Q58g`uA12|6`g_m1KU${YoR^$INFqmw0cFHHAlhs7;byx<UDXD1uLPwJzVASYs!7&<SeBXy^#GfBx0+J(lw!j$Ac)Gz+sB~xmZB;WycpWwv>U;CZ4*xkONlsgKXjwxdqxn@%$acff69nv0Kw2(ooZb`LHK!4IgGd~m4~N}$_{wClqDOl2Xis5n5;?n`n$jQ$RAbsp$$YOFEz<hMMHb2e98+qNml}sMzmPV`Mxk;rUh|LQ!SNfE(T~NK?koQXvT$1gE#SOBLI05U%zZ3qZ(+D5O%kP;mskG|`Lb%lmAtspvr5II*vxjYzxCBsA@`77ctXepn(m;62irtx4~8A+?CT$NiHwa#mq>KpA8}48C@VRxx9Pu96}c?8sRwvCB8QWkj)IP$^|S)EqDjmwf$p2U(F&*z!g?@=3~;LBRfQs4>knuJe7-%XwZgWifg3S-V4-s7%gqYgyG&(kHDG<{DY$&~z;c<ro%A<AWDc32k<9`CTK9M_jR4dFd_aR<0CplvlraTC)+2l|*uk;%J86!gWJE<OBduJAe#YZS3`5=krRYfNFxQdqChkb$-56DYS{4u$;a!!N$F>~Tj6Es>X=(Z`*LevRXTt4SZ*Lf#pR$%epKiX3bSn&rTiNV{uqi@xIru|tAk3P_8f$4|hi%DGVCZ=GT;wiKBJcN?2uiH5Pl~^M_n??<o+T4sES6I{l~y+8{LjSL?;8<OwO{k8eP4=mWB;rUc}f*lr<Ac<EdujD&xXEV*}WWBLCcEsdL&Xt5@4^Q_&0;`s}~aI+J>#&d6}pQe@@@5&u1qxJ680f7E~)}v0FT^+I|Ez%3@lkvwBec4nmz*Yvj{?SzEoONn3!x3pI|_S^>}TR&Y}Rxl5>Rwq|`AsBN#{npMu$@D94c_)pLjg&SnZH`;KT8?@UC`&Z@WG6`eqhUz#;j<__l5ltqn%R;)A^EBL{_2osrmWx)l5+&p!?~of@@A$LI%>%UV|GXGwr;eTQF3Zv~t<M^<>vZg%Zwak?Z=sa~$%fW1XAhPeawiA$<HBK*GPqaL7bFG*viGl?){Y+=WZFHX2gVT#t-RL^vBfUm?I$i$?KN+`GfYB$?1iOD91+}D6E#+B2C|9WZ4ZIBedEq9WrvtM<6ZJaD(2A)H2V)4wJJgSu)P;Q-&}npQUjubW_F}2d470k;@SY8N^g-9u|13rl~p)_#AH`kFKC?Uc@f#@qm*+fy(aPnWKT1b#C4u!S@32-$ZBB6Aye>k!&%ZRAnvH$tLMnE3CgBIICTU%W(L?FNb*uOJ9XeojnZ)dQlMIfAF?zL`%KwVr4giy%#gTtf*iw12pqnfClOMCIq?!G$3>^n2H;wf256M*6H5qip#hL`*|9pK(nv*J$v^)l=l<&*V_506L66p@_f{YYaFmV$<Wf|udq$pqfZ`~stY&iky2T`F0r_vMeK-Rf&gW+Jls)9gfSfx@c*`fh+s*cxT@v|e(j1jX+}u~;kSR2|%VchI@x1W*OiJU}PMMqcoValf@o1zhUDAt;(T!a!m!`g!{+(%%{P7h8aBP312$svi#5ictBm8Vrg0Q@CEB1TZ|7Uz*PT(4wK%5yBOJ384BhC+n5Pe)*|AAefG5g5M`6q}arC8feI7%jrj+sAJLUaWn-IsPG8a7asLe$RcZuv(w#THc2@edk|y*%OcIY@!Ek1l=?Nu@4MISRsEZ&!G;WB^ap>7|KkIe7Jkxa4bP(F+K~cgmU9X6Or}qwi3=7w1Kus@LC<$MTwQ2j#?^&YX{^Jr8xIOhhpz@g)NfYyK;hlX_O9MLI7{ZBND_JDg@>37ocOFZp~EHwuq@^C1iisA=K$1G>QwGV5i{&|jm{*2Sx=scq4OwNuSDil+7hy`)C?k-3C}2U5Jzli=945mxbIJ3g_G1xCC(FubaZ8U$gC6Nc;|YYlIz6k|9ZOYjQnOFi4+`FEKM8sQel`p*w^PWuj};jXFHR*hx7P{U?nxap!ab2f9CNTBidm9vJXEFgJDoo%Qij!tncvL_O`XZe=FW#+c#T$Vs@1s!N0l*YTWP6F%clvBu1kF;F6eTO*60bV)n7&qGw#(D%^Ic2`8^7&7yOqzRfIDwa@K)qQ&S_`8bKU3~|7UsqOpHoi3NFKu)D0|h;P|B;b$(6GvsKf-e>@zAGmtej%^==te&W_Q13C(j<|C2H(G(bD@2giMlpsv+aj!!>`WfMZQQ?Ie<36o~W->OP)ujRbpi>3G#Da#Rq*$|(3kC6w@@#=R{;*^)34HQteWVEbhY3<AoD5p7Ak+mdE`ZH4O{%LqXUi=wiflTN`d)%wdHUIhN`WgMOu7mz*uxq0i+2WE{Ev;F+*<|z|I<=`B{p;6#z`_5*_?F?t*mCV$hDJ`~q}N2iE|TG|>#G&gQf~xc9r%RC@6d)^^_@O0Dje>?uYDI{=UIzoWjq>jj$Mx}G9f<bKeJQxJ*FBiGw-`ECY#1JpI(F7??PA%-xLeVLVw4D>FUzFsIbzuBnf0HpGB&&Np$>sLdJdXdwsl2FCD)OcC$GJ?C#QfP$i_E%eewR^6T@gymdfW65@pFUOlQ2xwQ_;Q<*wBaSB|;gS4v5xbCYDTR=W7_bJH$kg!k0W{FuuyeX^{h3*v|TSdp7IVYEDj0@wc_kiEK&Su<`?uRZ&JKBuAN|xy{PKd?N22!Iqj$Cq3I+AFDy^8?xc27+E2e-?!M=fKw)SAYZc1O<Mgc~9Ox6M|f#G#T?80@89R;q)c#txgMCk`nNjB_u0;hLdMY2`DPEhYQ(cwK|xj-9zRq8-};qEcPpc9s5hq*G;6NnO$31T{LP-FA3!Opk4x)hdxp`Dzh&#Joan7t5S4nnQWH)SP<0)u{iNW|*6PQpsI?ZJk=LvcS|wpTv&<980YVm(=GSTu=3tb(@pNsjqp5-(-IM%vCEx>tF>){ld5<zyzRr@gd^*Tsy^l*{p0bk=#psUe>QNW2JcoqUp?TO(IE-o%?WPZvcm3=|vr2+-DP`hJ{C!Da0D_W8aSWfKOTo^<+WX{Hn=(rnjHiUy4{kSS~~kPB7$mXk;f8Ixx`fAK|nrW)`I>m7YSk+s^-ZO}I&HvDEG=jUJ_?ICpqF+2I_?%K!!uD;D(`8p#g2Yk(r15O$-d)PW9HCZ;qU-EP{?rsVA^%Z>QC{O>+Rc0uOBc%CQNQ-R4cyErM@q^icrDTq4InGFLplBtuou|V5g;PasK#t|44Of#RoWdW-HH1064g0x`fo1h`6#}`*TIp)iXd+PL9#9k-gn|?FlYB)GrBp_UT;Z2&44kECEV>uJvur6ol`2<%p!MH+};u|%Hflh8Q4&a+Z<uh#^N&6N@`*^lyl=*m;=V-((_gow@T%N^Kh&Lp)^$578k$+Ixrh$E|G;T~j9Xb1V)bp|MgU6ts3c5TnkHB#)A@^VlN}p5IY5_tr790j>Lj(pC+>#XL7SzkBsbexqKCowE*e?Q+#FV)b-Cer{W%3NQJGCL}9JZ2=w!Vb8a~@ky`Kvh>HgftZ^h(hDhj_dtS>0)Jn`3HnD67YA%w;vjTNHnTX0;K8azK4@omPb&g8Ekb`K}`<qsvmGN3L(dCUVNA@1wavrku871dE#k%e45hF>d=o_EA&=ak8u6A4Aa98xKO@qK>J5{dFT>Ti|t84;hOMY13;zapL!Y8M+wK{;HO!-vq@84LBb20IGrc^;mJ4D7`1)pXe9-^%0j43c-x|n^}LOh#BZ=Y$oIg)o~VG@`7h%BqDjgn1Ul{d!he7s7ts$wx+!9ky9<WBa9zyr3f!1Hab>VGDYznq7_}WtD-;XFe_!%*4v^H$Q_1cHurEPLWg0H&xm85u><6<#23I)id^ZJ9sFhqMERjN>afp26e@)~e8@gy(^I$<QK6ct64vDo((=D{6`N38xs;-zi!L&7-LW;_7X76%OO-$4^ZoIkvLw!#64T^2<3RS_i0GV+b8Zy^MD~DVnVt-Lo~&x1IO`ODFu_lV=qwn<^jgyz@UeeCepEKj@Qjw3ind2sih4!XvfxXwNRvN3s7~z(C4-AHH{3@I2<#f{sOmmv<0QSQU54fQ;VTXLrj$Usr@^fZo-mBuXHLp5M~ZZ~4l;-+|C51{{mulG?l6#%We>VjHa>`1ZULN21DfGvDL(*<h}xX{FYX>#0BiRa0I*|;{$tum`Btc|_TAew=>V$dMxqicv&#T<Py-5NX=U$>{N9OB(%azD|ImLZ0e%8@0-XZf94Ba6IM}sG>1;Zm+u1D0S~Qdi=rT@)jt9k03<vi5aoki+X_U;)z~zflq%x)^!@ZMC5<0v;XHZT5dGbSj1e-8ydY}JL{)v1r?=yA0C!GFsrGM@>Or*mx{dKFp#f?T%T2|%tD|K7NYR&4kn(nq~^*E`GR$8*M{@tqT``e1rx0700D;cdQCAHE=5b3nax8Ay~l}e|q9;NlOs?jO65Nl4i)@5};noPJ^RO>v8Bs12G?!6QKaFfYPG8L~A-!&GbYjLsLyICd;Vz?iY*Y8mdqA8u!b!)7*;=)U@nQN48I+?W&yO((s<s?&hCkh-5#PGRB931U(NWT#`?02*%Sb&%)0NJ#*lR8-Um5sB??zj(hain6sAeR8*fOLvt;O++i7!c4jUx)UPyxH8-ds5bPiYH~=i||LMTvtk0&vr0&ny-VBQO!VePGxs=`pQZlsMFErgFv7*LA1(_pi1|@?b>f;ZvF#3+J0UTHs8Oa^(QG4m+*AP)AK8t1j&@jcwD8g+F9q#T+al~a&Jc?@5N!bU`*Ia$SU}ZCYryxB^A$gJ=b+X!2~z^cyKiPH{bw$+0*M=vMmID`|PY%iX92EiCkHdBN@6ulBuX@+UfA+pum%f1CR@8cLJ$o7fvh~B(yY=kp<|C?;x~t55(y4BhMqTR?;KRae9Oh1UOb6fw-i@QF!_7*noXA6F8wVp^8_b5#naHXc5eWS|bFRd^Cn&=mgxSVftoh?b0e_H{muY!TX_lhzc!N_BmGTyJ;}nD$Zy5(5e%s{r|G1Pp^DB#8Vj|lj%|`QD#GTZ0OGer4MzYniJOK1~=m@QoTzWqx!<j68F(WqRQ)vsIqC6>Ef%e*B8gTrkgPjFu<iYSO#csVn=aM92BZnx<aa4%n~eYOg3_Gd^)HNFZ3`ysSd<gWMNTJ;ie1s^ZD>}U&r-0VgMxyK}y6e?uE?MRO@h5AjQr~T6B74Q5vl$^7GI*tqF@4#G<aesiQ@q-Y{`06uUcdMv+R32Uk?_V7l-iLcTnn6vsWbDp)PfzvEwv2VL=?FFa^(aoT61G`pIayxC2dNT2G=?T%H(b4V>jz##{NX#p-M_j*WS)3>%~ZL_NM{c~OJ$K;7}nYcVvDH{qm5~u-T*3u@_-y02fOSEuUEX|_@gT6-RS9v#~*BNn?;USy4H-@prfnTOQjb@I#b}tb2M86z)OBlAgm@Zi^?DLhz`BrsrI^~7m67oJjN=&YlSjzd7&uTj5b)sg3-Jx5QMurR%_vHdHQ6y!H?hDeTUW~1Rk<S}dbM|MMomih(rtnh9FyBc&t)}p;+7sfzC;eD02rGSWia($F^p!05dXvtm^Pg)*IW0Q->4ZwqSk-<gJ6NUP?;g%-^uKZ=m)%Q3NC;bHP2FirhVTf#aMhA8oetYLvySrJAqE3*0okQ<l+t5`5?XgCE1XeM_N$)KqLIF|qJ$W=B!2h~Gs|L+FWrRU5!o@PdR9MH=%~K!J8YD$r>x#2p33Tzk`hmr54Do9w}$2dA!S6NT*PNEZK%zrRg0y;4Y)CS^(D>d^U(8dJ{nB<A0i-ZUlyJ~OlVc*N7#76C{nKeK&`BA`z_>*rPJE9vaG7g`Uz8@(7S4sWo&+n8!`dukv9(;5)mI!LCnWegURBwo>34#C#bBZt<_uFUp18w5?!apC0(*W4u>%k#54s+(HPL~8e9z;h(r+C*?=vvlrjv%Ou-t)?s<m?jap9~IM#oVm&GfwuH-SD4z8t%qXhwC5q|tQLWr_bTfKX=*wI<UxPTza_+KT36}sPSP6{43b3K{N{WOiw)#yl#dBZ_5#)Yd?z6Ca6!i6-^OYJXH35LjdG(F^%j2uifUk5$WS3~;h7nT-)V!)KW&fd)?rkE+w4BZTO2iw3tcf{$iM7c~KjnR^1T1d2`Kh5`I8_uW$X^4b!xSrOixWE}28$k|sfpth&pm5-EN0kbH$U)64L!wd5h(uT?BNW0q8akxmI}ZcHIu{WawCRWpN)*~O$Z|!Xh|s$Z9YUhYZ5xp*ajxq9|4j7dhkbe>j<H&i#!2~wIwna?7K^3!q`fOpe^Ml0L)&l-KVdEiOec$kp)hwq1mx;;sSswGs8D9YOxF`xBna-IL%5eW@e@I~@H^Ekr_Gfb`Zcs`s5jK{aenAQmasu+`o9QaZYZPyG~u%~T?FHrs6sP^LIGhWP=%(5uzLqY+!Q^+@jy-#(V>V2MO;Y~!T<okq$fn7z9I`nVtqIge)Fd#=)(a7y6#?iMe1IavNv1(CZ^sceXRUQS?Sal{It=8kd|ETNZ#y#DHC0gXl8CCGZDcKr{;12fj|t3l_Xux$nfvEcOm7}#X7DFpD|9x$+FhLnjJ^Ns=OUHcEo^-(HS-6awrzOo+QiMyk@+x3F0!H7}l8c{+s6OU7L`@D2)DuIqI<|LyNDQqbE`cvq**e251^43JQvYf`SsYSK%%^iuWli^oI^qX5QVj*B$}_$V?GOH{4bQZKG+-rC2_m{2Y(^;olEvks7nSXzE|4RBI7991gp8*Fl2Pi;~tN6+MHk>kP-0x+7pT2KS}G(WH(i6LMFjT`oe8Zso4E?-ST^?TzMH8C=|(m4OGxb2-f6jCl67T%Y?9$@AQ%M7SWD=|%^_;k1$E(Kh%(&INB+`5FfTk(#1nX<ac4yKT{MW)X1;!yMI&d5>Dg^^j(ja6^nEM_FL3mkWXS+>ylN+~|&=*?ianMYqHlJRR0bC>*P$L66H|p-}o)>oj&<5nzo)Dfy5xu#1b%wvk}(Vw(*Mi;9YN?}m-u;0~C`Fo(gaKdv~r%o|N(628FZV=%()s9+d|VIvAulkrlL#<`F4*jd^;G<Fn!ERp-!IAw$JUPrfryBkX(!2yJd3KAknOgNw`Oe|3qVX1jO&t|UZKXYSIh&D&bl$ue|WKhV$s;HP}ZCYK^Q@&H2cDb!*Q5B-hAWzG;{H2`r(q3IOZ78WD9wZt#c%6|kMW#q4DXq7<gRX8NQZ#z=hty`Wwf3oSwAQGl)S02RCP7g@N?Gv$K_a5xuSEk`ao0IW^PAtRVe6pbSWVGUl6q)gq;Exdt3w=U4otW05SqRF<1M!ENd(@xxgQlB_2487yH5cViFQ9GNN|SX3v=k*(BvFKQ>dbXUz9bBXb;eW3nrMLqO(S6-z$FlbvlZt%YU5lRQjY+wH&8aDF$LHf8eEm=7pFCV6(8aR9&S*&4p8SPVQaK=Ri#LJnTt?i0|>~)gdNZ@<CeF^0aJa{lou5xMgGP`0CV0rfjXxS=E1-5wx-<{dHnlE4%V2C1k8U<yRY{jZCR!O{|2Ct`VeAs3f?#EgAp_0O$a-FaQ`F5(vcMXgC;(WKo`Jeng^3RLW09)JP#7OCb@(LX1Geh%y2MFd!HR5CHKjAF~J@8bUx?2j30aBW1c3Y$!c1X+yqZSYceE&<?AyG27Zf5Nja|b7sM>UM)0npx`r(7G`<;I!K6ehS*IQvypckmg8}7I&mAH$-DSUadD_mLy`boZL^L#^Fw5=FYRAbjlcRnHc)OrQR|xaR<uP=Ii%y2>pCxBtr!7)Htam0;valqL)=>$Q0weJ5GH3DK6gZA*wi-|@aforD#ET6^HIzukMFLP;675YEI^5R9nnUS$N@t&4N(&*JUiSMY@t`^ap7>nH4p~awv=ovVYS?tSLX<+UJM$EFqBvVy};!mT^V2l$G(BtUr$Mxf;jP86Bd3!Kvhy<ydOlQGlypUpJsNeK~_*~b!+I7{%{-V+gt6sv1{m~9EHztaJA)zH9`-7AENOB{VcAnhsg+nIVV{jra@>{n3E&=ST^Ou#}D9`$7zjxQ?dAb>M(~dW&R?uPTf+zjx`l+N;utr?HCXXZIg3Re9lmtG$o-~{NbPa)+2e!igGu|2eZq_C0_ZiXnmQl-fYnf&J$8*H^(<5xFA4q-_1&CJ9oAkMQ=Qf^MUw;D$PeFD1%z6l8$MCoHi-ncXDN+wcYweFNu=msF9OHbG=mO9hzo9Qj(V6`-&ga{60_8<u2c;+3mz1>M0a-u&#N{>wssNf#4-B!tzzvOJLZLF5s&Uj+`;M$v@{;_0D-h@$fABijxI)h5$gLYFyI>S?eYi-N!y$O8lip_Qav@Iyf6fjkgg!T>fqcWN}$S+7Y11L!C;oCLzm96_I#&CcU1jAxYxqkGjf@q2ettEmB7!?P=VW1Rs9Z5#U+tYk{mlx{;ya0dO5CXUS8n(LJ|hyU{E>O|pJ%R&TC!Yz->Fm|zCRdRLVZ1KeeiMQO`$FT+}#Q$)@cnvkIkREkLTfot|FW}7CkCJCilvKkYOfeYj<#=P6LH^iqa$X}FN=3LUT=1-Bf=OiLN+U}iuKJ#+PV+n{#??JCzMvK&np_(&Ve=vdTtTzV&A*oB6ASMrm<v&mNkRM4G%LH{97NyTWu+um+auJq~>#MiLjx-w?|E$6Rz4C+n#_%+d{*l(5(M~|R5qX7!K9GLkn4?+{=3RgpGJa-E7?}Al<tHSB*7IjC?p#?a(ALEC1UoY4S4wnh#+dsNYN`UOpmvW<o2zz0(~Z6ud8?+EM2VhP(5<`LHiK#n?l&~6sF8<sy98}-&R~S3{ppszB#Xn7pAR=UEFi9*fgmD0J#0?So9`iLGIsl7y2E#T7e0+)52$Nk`b&jTEFVcJq*2K!RRKXhQ2QdOE7?@CN=jF#>+seNVI**cI|yK<)!ZjGoXJ}{P$aDM1oEogt2BW)MV%u+6@s%u-VS?Jl~o|)63GtX6IKJ`bum_i9C}m4lA}}Z!`yBi$77z@cP~kvR?o6COZsy<w2{M`lmABwreEFbjH&JM$EFpRY`PTitQr{+WX6a5$B%@~iiL9XFYmEI=n4~|9O<HgWNM8%r$oi-8O$ZOY!T1nQxXI2RXpa^*5ZN`!KvyMgksi7j5UM{+S^$x0-hXR{3qW;AvuvAg}I5#9cepzU2-3*-qi4*sYg6m7g@RY+<TRbc`{L{wOV6?1O!)B^smW|8lmjmft6JxGAl4IdB1>|e?wu9;L`Nl88ifrLS<cP*ch7WMPE^;tc0r~kLeStE5szTM+0r^0}xYa>))Mw&o$Kz018j)p~*VStOKdih#ewNrENE1GXQkprE>Spx^kYjHxesODzqC3HIzo;BS#FHCYE}xY8Mz4_?5_=PXZ4xI$b|8<+xhv@FX8Dw>_K`-5xmrBLGfDx}C!qIkaNKnkC<=PD)Wm!cqTHT_|&9z`KtwSspFYeXD{palIt;-5j5f_SpH{<-UnVOp`e$U0DGPR)+41DBpXi%{AoULYZXDdWj}3`w-ths29hLMf?7t&}QmM<gqt)Y#=5@G*+Kyk_Y!7PMD&4J=;ZAn*>VD!Pf6h=Mmk^ypnY9P@0#nNXBLr`#Dbs2`;jU=y~vfHuH^T^OnyF?tmgCEPlouZ=nuar}ee2@<SQeMwh6r3UAH;u>z26D*DCNWZcs(-U8jO8>6g%^7;h`@FE#;1vq@fPLD;OT&^&Y1QwQ5thrPLk(?zWSh)o!Acya`_}&-p3+zS8#Vb*5Bi^+vn>X|pOfBH!w8p7L%a`GMviOuXL6ie^0tUG510$UQ2uBl6ZH4G2{FR?k98CQIIvQ15fJ^6cc!-_cTvjuu{EU8U#JhGam<%0WoNspO5kF3_O;HgrXyBM8T6ht7_w5Dh>7)TQll!r9(o*_5q(Mm-{WY|0_B%*46WEE!=L)Wy8D9_bL_`Q|f0$1y11`O&Ng(rn_S@d<j(H?a@pUJJK9s+x7t!gU2mNjxD4B)*?$VlZOmYnxHQZ;OPCTZ4v9uk)PGuxcY~peE{p-K)x8J{Re?|tkQ!mI_plOV^mP%q9oejnDcX`>6HLIW*8lOTLH|XT<sy|Wuh=-xaPJ6M#%Ai$(^mqN@imH`!3x^{_?FTQabC}Z8LMU>EARQ}jB{KO7`vaE`Mqfd8FP1tk0|h3TJqHsFa>pL@7Pke}E_n?M{cxyFtMi7XTkIY)c;qOzD0STuZE=n9W@qc({*j}kI#dN5LwRK>CeVb>ipVws$G?Tn;+O$-RBeRNbvPtqzCbex6_B-roAXOGtE;AS)}|Z^j2Pi{sozQ<O*aAwbjfkQ1Vb#TIrShm<6oR?o1|azTg>h1QkQNXaJGqX$$~}DFRX8kbACgIwNKIk9MV_VjdmwEl8CQ3`(HPF?10q`r%RE#SG}p!cgH6*!OH%Jh}xj;5+`Jzs}*;QbKGI?-xm&yC&h~KJV1KVmY?7I5Z!WBKoS~Y7qhfKPA?4t6@H3OD9|S5EWltR67&F(kI3nfR3F-Vt>yx41}}sjpUm>!-2G_}y=ND|R3*AS{_C;?<&)Wonm?Bi&Q53bMTl;i*8uT8E}q6WY^u2=zVEFinBxCCcPA8#luBhNjxa2AYO9wO060{kRJEV@gL|GVTtD91A<aQX^QF)A<=;@r{((-s2(DgocnTotzA^YSY!Ma0%Kdmp1Z{9d20OvrjjRAgm)cL+?nAn-1+j3LRw1c%r7^dU3|>nCg_Xb$Bs}KL&nfqU%H4QEOl=L5v!Y-=R98H;MQ`#~AI;XGO4aHaE+f0LVHp5RYZe40dOF-IihKjUZ|s@^FEV6g6Zhtyv#Ig&%&}?WvFj*=o>EhF4ZWzryoA(si)yJ$6a4o@Ve7uPZghs;hp6DKZICPN)of`A&lfW3@_Vj&9(>3la|L`pHMw@<Ro2Bj-jP}dslaoS>Woo_P+qQinm?<sun{4!)dNo4HxEuLNSI&NLP)n^gleDAIVIt_$TsW=$;|y`L9-KNjp+Pic9cNzjzD`uTYkrE2%92Yh_L!vu2%gA6tnw?Q3y`OQ{nzsh^ZhUZZb__`5ZX&T(}KG-0!FD*rFRw6*W^<jjRf6zO3viRv4<=G%f8hO)S_e{E0I^#Cp|J%eLp9@(v}8JqWD5f&sxm1?*C~(5b_ed4BEKy>ED>IaQFRcSd-!hq8BfLO5(okP?iFuLCVi25kOHg9Jct$CIq!Ooo{T<u6Dok*x1Xa$j#?(=-cbN%io!1E)eojv0~9suPpIK-O|sVCmlz;G~6LZUTj+Wl6#e)-6Fe#nu4nez_72PGmAr^Gz)5lOWOdGbn!rx1##-H~5bt)F4)Z6K9B_@4Oe}3}mN~J!-PN4d944jIG8di6mz*j<_>@-cc8*T(zo;K=In%(c#X30`i{&milnu71f(q$vc3AScy@oXUVaSD}QCWS_guBgMP38Q_GrnmehP4IHPhhWu}ko`!1X1JD+@nksa*yp0|9d+l1Mk^h>^J&PeO<O|ZtaI@M@X(<N*fb3qFoJ&AowyZoRPLm2YqN|&AqTzQO)n**aw{4I<h#LOCvhS@l07=PLfy?aJXCHJ(n1tZk8(AZAM91iCIm(?L~Sx;ep!6m7a(GgO_f<rH7RPUQr(ReorTn|FL-U9VH;S$|jI}1MWU;*Vk*GSk{fW<(41bVU1Cpd$6A&qCGfiVIxtWDQn424XP$S?tAF~p8QXZ-il1MB%NZb0Eo-K^<MmNi3#RbpL&6+N>XqW2GP4DH)x&p1yD9j(2H;nL7ln`4`-!4CQsm@-uhe@t40>-RIZl&3XTKZYY%ew|FU5(U{+nyjY6M+bJ8tm44Wx15Xs)`dF=5zi0B22PvtScSA&N+kS(p2-#VTeatH+2HkQtuY@}$phlqMA3UkKr1wr*rHvY14K)Pd9LiHsiPxx<O62-gbm<BF&S(?wgI*(bLF6Ou`Cng3()6wq5zeg3FEpio~5(jIfgg9+)aIMh3AhV(fKxHsQ&3>fYD;@0Duc%Z@-Q(01?i}ATyX9-CCcVO&191)+6mOllA<D(wyhq&lD!F#%M&^%|iEsQ@{aWveKr2dx~(P2f!x`)lh`w__ufdbDkg=c=nqw6znU%!fQvUO&uJTZzKI4Q^!j>!<LY3Js|$B_*y+)cTWfbO~*zX>%s`M&YfR^)}iJea!JeV;x{HfK*zkzav)`;uH%V>kCR7pSpYD$NkB6U8f7DJnS2%xjKu)`Y+)`#utyBcS_MF<V&l_;LR5!ojs+wL!fZJT?HbC6)aqf#XcTNYxv#H-a-(_LKuC<&-4ABCdeBEA5n<<#55|YJ0dpo4g~)aT;1-%Vn>K`EXBNo$D*$=sabKKdGP3`0ZO!Vb^c~onh9{LbLjYwNppQ!O_^4-4W^RdRT*q|9Fxs&kStQbi$<&B+_<9T$Wj3V?1+rv$Y&w-q&$1LoajxbZZE_z+u+VY;`Aj^`8pR(vjs6FM951S0)W!{is4RDh8SB|9xwT|zO(R!v`XzLh1I{fc0i}Bz+ii?6`Y1I=8(`5c&NwpwM=HKC44~aXW1m=kqznX6e4&<Mowslp*BsNDQ=YtrMnh+w9dgn-{X8Sak=Im5&IR{FZ$rZg0eKK?j(->T&kR;5-#{n)a5VmPuYsp`FbH(fm^rFfzZKQeO6oM@mJjNxt>l@9(P@80{r$C+CMa^ZePLGLm<vP=BzOU4j6KE0XC6nEYam@<7QUOo7fN^V`aGhec)k<(&9lZ!+kh2;eoTQzM}e9%ANLvQq#z$mS+L9$SmLZ$eS3URX3Z!q<ETNCt>+qaE{AN1sI%g9novvf#8SIwW2&0Fx)2kq8vU;s$*KFPll(aPw5c*mo^#mp!!HHLLZ#cNP72`CP_4!DX8OKfx@|<M2s_IJz%ZXV?OWQD+NF-$XTo6s>XkJ>#JX8v%kzBj1Mv<QM07P6B)wu$116we;ne3V=0X{YL}8%Yo+A4^c55m5$N42Nq|eUknISw5vE%ROjug!+Ys=QkV-fDTT%T=bmQcO}!;Frvq91tth+L;>e9jbY)&)6i+f0|__(10k<NgGaeMsTFZk9_5T{$NREj#|Bx!xpUuEBHmtR{4=0EED?WkNC)mcJm}X)M(05={GZ6_faTMG!o2R7Rxe4Tnlt6l|&v)cQ*5)_4vxt5caMgRV>JE}>#Q=_aimD}xR#8)y|P1Z6t0;@FB(%6u5G9st*(LCe{hWxpfTuLmK)QISwbpPLGK;y;1|Gh6Vq1D%!mzD`U+b^8gw6WM7mpnNeysx<kZb3BX65j!rs$sO>+%vBaQ=DxvAMp7Z@2e=KRv=4>Esw`I)qh+}AsU|KV{*=~TPQ`bzNZF#KHu-txOEdrOx^8H=2`yUi5HQ{my;KY{zIBk6;#>%X4UTv>;V}qFYXFxx*i~&}3{xhCK~n);*ysRyiGgro?~je$%S0f>IhBWo{t;Q!jl2JaTq~jc>8ka7p?H3j7=zdhJrMngw2hU&zq18BU=I#zTo%a&xG}?)uaEK3b&pFwnzh5$X^tiBBF>QsYx@jE$44|B5gS;Y+CkiRCEx(F#9otl#MUyF7yC4M+YyU0%WK?OI)J~<VY=q%Dfe0nzyj*L-wOgilb3QRU5j)j2rWf+moNQZDfGH~;oaeJZ<~D3*pF@%ss`+HmK~4!zY8LU5%0)ZLj|4jdQi{>TzV!jD%#=JHVDrgmg1A>THsWpf7DwIx&~@Tu#26{%vJ;@Re9l<@8=@~e5keLYOfv(g7Y8ZF-0Kn?(K#rBZS$9+!o%eJQslK*R>JEBV)R|F$t5-OkbfnBb!0*E7^L)x%SM4zp!KP{w{u%THJ}T#4NijqgGQPTNi{Y2Kl!frfR_Su$B-|{<e8bpq~1xcRj0-gV=wSlz6Xlr3kp^PG-Pn{94GcVo8wyXXc>?wMrL6zbwXz-m#h6hK5P0Vz)3f!|rubDf~nZ$<cf5I1K3r9-f~jwM)3ICHN$!ALY%8ZOm&iK7G5CJRi-=a5&V%W~LtYh-N6<=i!`9=;6wZA%0IOiAfok{YSdufXm&KMWKB@Lcdkm)N-oT?EsNmZ3fM(xxQ!hpdpb^6(j9oauOLN8$;v<x*~0*`K?nsV~2CJ#VR2T1Jc0W5=6tvOjnrw<Xf^<<3mkJIkx@RJEaNz+~Qs%WkXDO^N%^f@PdKN3%4O`V!D{KRP9BNjcDy@Us7EP-aAq^(1g37z<0~jAy4g_K2UV<Ajf!dylp|n95?&gz?QbV#HocwuTHbC&!lANblDjO<94uN*vp4;4~t6ZiswI_=d&Ua@B`_|jOl*kZig@|z>q#tI0836=neVuX3`2@fpvDUjObnIB));EB(g96K!mffj?Wx)4Lt5F86_#h=K!9heyluAzrzy{ybY|mx*w1C1%))Opj4lQ`2vI?i)&}JDEj-58&JuVD8xxoQy_jQMmb^rXzsH+g(SK|o6*siUrN%=^?%AH_iHYXu18o>RRH8Z=F*U;aD`JO1ueVmlH{~(Ccd@crJh3Dq6jl5kqi|OZ93YQ7&>KBLi!*8;CkxV)TqH(AKo&Vt+mTWIqYBQG7C=olZ95H{7GJlhpX*v<8X_KUDdsF#9wHN15O1+?{gYp0u;(WVZoajh(TPOIJXnton@qLyN^{QDgJ8=v3uXodB=^?djUf!(v)Y8NL6sf7Dp>|LVdv3707+aKK0YYhDfpVS`RfD;hJ-KGUwN^ANu&l+>-kQ^%%7QPAf%3vR@210VnlXD47*OK>kXm@Kx}Bh?<x~wKUTaz4Vk?N3@z!fF4{jM6ua6wN)zkVsh9|3n^fhErzhPoPMxJ7KFA`D1Fvpv`OH3m_$JZstPlWA-mrQvJCBEc5J7<M-IL+P0k?4?ch4$&<P$WyEW0;^0I;`R81sYmK-%vTVV=*$b6zIn!g9=nF0~Jl;L{uaSG9mC<L5rO}J+P3>%Fvqi=w1HWhJvju_MrW4R=aQ%H%m>g3|EDIJxGePUR<;AIY4*61w2Wwf7o*w->o>M9+0>sd}Zi`*oUM?tD7oPtxdtylNQ1IY{P$9~#P%b?J#Q3Bc6{C)1Ww$XeJIk5C?u)zIHE>S<anXT1Ql5vT0KVInI>UEfzt4XDPxTuz1g%`NtVST|g<PAl{uXPxJ2vqXo$!2IF;(~cr!0Iu`B~v2ZzFd&D1c-;+Omnex?7bF?#t*DSo`F4rl%6c#MhoG#d0jC)G;d~0s56?botjkLU*9llK23|lT3gCI>8a%ygh!Qr!OHdDG)K7%m6tG<!sAG`FqZh`OoHkEy=lM|zpnU$OwA&84f4RzWWPAeL>vDPw34zs=ps$OG(dZ@;-(k%9Y)2uqSO0KuhOQ1)*s1~WYI6roNOvJ8H#Eoj|u8gM$2VkwV^jd!6coF{dXdE9a2?wm`h6vf8NT3W~D~9hq`meo+2NlVklB};jn(CbP%_nn;+`9v#;qwDCx{oVqpeOL`-TJ3`oFfXyk$j*M(Ze9P3k>V=>TZJ;KAlS37^(MAS4_j-vDE6w62VvAbI>b&ea4oIf}SKr_J|4AQ(~KD$VDX@DhAFC^MjJcW>sVMf!t`GBsmKWesD^kYxW<o3U_RH2xz*m1vEMT@v&!oB1|F=MN2BT{~1a23IDK9$c6Y~T_I|4X(pCtVyv&!=(-xHfAJ1wh8nNGUOdH($xAwgQdBM8_-t*s@S!;)^(9vM5JPZs0y%D1?jWED{r^Ce5LSNqqe4;VA?rL5G;k9X^7A5}1HogLUQoN!N$w=*Ujl9|0M1saZP*m`ze&Frosxfu0Rxi$c263rT(`eRW>tg<A>@o$|F*(ZHM);)+9Lhse+c+&??r4gfQ+r7HJ(3q;;<`v8GT#wxFpt9qHfHLwI86bURx`XV*`4FYN~$%mIk!5zzkAv%^7yM=_6h2n;lHTqxrf+{DvhXDPd_~f$D{KIaerbP^-4q2EE6nlXx%8~OQ>A7so?=#S4h}Q~Di!B5{TZ=hFCbEsEJ82|pSviUm7~7JiE25c@ZE7HN2ca`}%i4u$B-o)?ysIgvLJnx8?5ZY0p#O5=058A%T=$>IK-?6q98*ofmvTY@UuL<d18GXo1DmX&l<mQ9+(peadyPUa#C4T<GZ$CrgVWo69K)8wSDmjmsDid#A=<D2A|B|KADpfyGUX<BCJGgxMS<2ZMkLFd7|Hl6GuL^q1-Nj9^#GNg^9er}JdiZ|YTYFRE7e`gU477?(u)LnXR7jjhbOs@B{IKx8!<=tI8}#>An8ewq;-%}sE!l%R;o@U-xMtt-|yU|(g-nuGM!F<9YsFmyN+$8cYNXp`wBn+y5rP&AS;_B3n|3x4y#&~#nC^va>^8>(__XuYjOn!oDDZipkZg|3<$F@WjjrGOB2LkDD~OxH3>}z9Xy9SJUje|GPm)4Cl_%Xr$|=QZ!^G%iy*LV!>Ja=!{K=LdMSS^a-1@H!1RbPhekZh^Z-gG+@wg>_||7SqONzw`LZ|0^pr$qcfyk!F#yF8*H_Iv4{%((<%!r{LrS5Q6Pl&*YEjIwp<H^G$B{FjH9XCBD5O)7TCi=NJ@g~Fd>9bFT<7=8)DAi8ayRo>&kjd66m9IAmNG*&-EZdQqh$XemB3gEk7{&o{_mi2dwMkspKlEy|L)`wpFZTbwWoShHG}DUaXVi*()}OuhX}TGEJ`F!syMLU<g6jel<1u{(g(_mJ!H_yNRI_GrNr|;yhyzokpw?sH)$la{lgEDuopoSqL4$?jhRJY;0f3-_xdm*Nwh2@J3=1wJ5y03yIb^0i~}N{zLPrkEIE-HgoNO5p+~9KjS_ivl=3yp31j)ixM}sc28FMiaili_GLIT703A*O@w+l=KG#s$m=SDuNGXJ#G`Pq#(&Mpl7Q4M;#Tv^@Vz{`26wCV&sY>^&FH9<=XcmQIOl$}6E5&R!c+@)Y)_(@9wQv^TDF)Ug{J+a<n^y`v=-T{qTBPB|U|;r2H2pfOvkSIvwP+auC*YZhFX-DseEUf$qu3+Js^tQGr}!bRBm{KpN&F8sUJLbo5MUZtr$f5OJJyRPwQ#-W3%_32N>d*g=ssd>ze;2I1w!&++gkS!qTmtgKQ&5ACHUmb5_1>jfJ@j)8TX_x5(`Q^w-r$`3*5IRN(ii29?i3Ip?|777KE5-r9sT-k5|za7Mu>+oS-4NC=Rt6dEw&xKdf}}^kUAq85+sP?RJX~B=~eOHaGlsBy~T3GSZ&O*^P5+67BfW=fDk<?62Su@_2jnYAGM*|EC(Lrz4x^0F^f;9woN4y(C*+<|DS`Wz7*=+&(821uMTATW<NwwzD7bNq7O{*s<R`!*XErFy7Gjga`Um;s@=QnRswjEvw00!E>E7=afCkk}}9+Eix-gqzsp_MOp_HxQ8%xc>x(zVey*ltWEhB1qYF+H!T5v0&|w?>dcH0wMo237#>;yoe?Z-&#A8bnk3WLMYni9kZxI2*T++`rNz2WFc0T+tsbJ6v$A@qn4gpTZR_gxRCot?{G7)q%SQ&KgYLKgJhLs}#ufM+215h+xjR)tZkP{0y@32sEl$LhD6Nox+Q|rSKi%hA0zV#RXoE=<tRm*?FA}yu&<mwLva8n>&P8FC_<L`*FfosE+YM~VHtwtPI{>l6LPgc_J_$60NHeG4qsqAfIhsa8<517Ut!bBXwP0&)QOyO=*B1>6BZ!<j_L;V?8ZToZHE$MQOpqqW_qc0TO*c!n;&P~_{|hPLbr%15prVwE^-x=9;RW+e#L$L_;VQdW9I>PD5QCY8k*6IhA5^Nldw1{#0;L*V+n%@;ID!=R>X|c}X)?%Z6>?E3UX@7q79$dQbi==tGKdOmVt?Y)wz2#7x#iNJWiC^sD>-4vy2{O_GXkzJPikZ!R6eqbY>4<t8eHq5u}BjYO1>2PbZ<=Omqs(nCO7DXPlp#2Ma%Y>@uu@q$YzsVdcwvm*F42cc`^x(6afugK@wXW$Th?=#6p02Ro^pzP_$}(u@$ID8l`OZHJy{owHY(US@CY$sn`9?j%5bA?+vR$AO}<pFf~B~X}sB!CC=LSh*S!<Iu}kUGfI9Y6?L+F;%ose1jIrxGWo<J{}`8?Tf>oUo+?sNGRPFPEn`^e-HN2mGJ-poZMR}+<5GPh51>BZobtf*;eD*8sre_dulMp4FS#?9H%2TC-^(fu{?D5XA}@Xw`W6qB@W6A)9+HAdBCds0(VTX$A&vXl{B5!w))U0)m#El&wspznzMqmcMb$we#HpfKAoJ^frU;CFGu+4sgR5l_Zz-w(>muLkMpt@|PqK3IC{e}AU*|6sU=;o#@T%1SLnUo1oD+Ww9Dlr{%d41D>Y#0@X;<cWfi{c7HnN$JA4-dFq%4jczR*?u4jqG+Qg>gS#loc59g-0)Qk!?qMzz=4y6$Bq(U`T)R<VZZSAFLQs3O51?=au#2=dyIUc=wg%!i>fgZ>4@t{#d#7I|9h`;p)o-TWrRK2?wRn@<b)4pUzRBmI&nlzSNA$4@u?)N?}Kh94l!4(~liv!P(1v66VmX#2MbZ@%yh2t3InhV}%V6%C({#(HoK&>O%m*TNC^WS)(U9{h0M@WM-_A+T}kz%AU!S39Ifm0hFy?Xt3;1YYDg{YK7dxbca9bHg<YI5r<58$icLKQ1XgNDa#TAn1#P-~l!%tHjRlf(Qp(4zJ4xxphZ3<_oKNPM;I9nhyO@^IDS)-oOD*oFfN|h=wMY{YG{cbf;CWx}D+&<c=`*t|yeqKH^t`T55btzoihA<@?UyiwT8ZYPJI+W0R=8n!Vgv7af>0@%eoFzI!`@s)}A;IOX&G*1?&rkm1|Vrn*CQlWN7C;Euwh)jsH>)qew8CR**y<p_^YBmSecl@rp+*hE^LMy;1(k=8(!mbTY`N4E?-=QlfEs|$dW353~l`}PWFIse$XBl5tdmXy4uah|Tj7Xwl=3pS>;;plRna}ps1mb8jJBEAg08aicN(hR8Kb&DEGB{mqO7@~%fqu^-)s9lA-=*b-x;3v40YjkAGTGVTB^O!$QT^cq+S>Q<(`H6Xv;%PTbe<LHe7~&<bze2Z7DYJTLgX~}0$Zc~G%~_kPicTn;$9M|v(hDN*inOCm8ZOoRlQ96^QRfPgJ<6c86HRO@pIhM;SOH6|54eKaORa`oyyyxQmcv#6R5)<D(QWRqHHCIKW8ldyn|ej;GC5P3r*IeliG#~?SL5~hXAM-YSQ@hj`wbv8!Cz$C*m<EpTs(3W$>BX=k<45W6^I}`&9iu80!#GT5fGRMIcKd!6emoFgd3%CJJgM|7qGr}xwqc2S@_mh-f!GvZ#P!Pb>0$7E9l1BQ4rEtdM=v}sT_iK>m4nKQX@3M!xA0+`S`rn_S<{vo!AQ%O&l2#6)BkbF1rBr!a(Nv@{wJO@szom<6kK20mX5cVU+iNlX1_X@cSPeZwg`3D!YH`+O_9ep^Vn~<73`ww?qnD+S4C3HYN|=94c~JH-ahgeBwe#0H~gI=<h@5yU@({PAdcANJ6V%a?jqKPI0Sgib)CdiLrxu5dz+X_@~U&SeRD@m@FLL(S9$*rPNvi!TG64Od>d5ZsY^66i1pS6`CDST&Kn4H-+hhEHo(jKWcgS6hjotD|8$BHpirGldPs92@If5xnB7coUETOaiF2KRR<$0QAL9O8PM5mAv+Z}YXTn4EZE-3HE?}VteN8sE-d244}D6=@D6!y(lf1^aJC$I+AusdE3hN0Ey_`&nqblkI)jLWV3n-rKSiUrRz7OWDI+=Y#w{TC7_u9Ov9VrEtjr4e`)e|rU5BZ?oz61h!-;nwybp<6b=4TgMp3b#C5=7$M-D5SH*?F95{G^t|3E%<F8)s5Z-IomB>|D?La#SK5HN?6YY=hexHhpqIm7NqD;#ztw5QtAo-WlnJ2BUpigfC?F5{FA7a8XbO>BwXS#6brTfofc0F+g0*Zl1s{LC7T-ye=O)1b@^(voCT<PL3-`w*mp_)sIc!Tj_!XSoa4FYW6nXJ*}rHGCP$I0H6T<{Og0=VJ{lj!>eFN#l?m8Vi5`h4aj{_kQk#TymT>#5=Pk`!nxaP~6&$0<T-!r0mI7)TF;#gtM$5IIY^cuzKM9IOwY|V($th_+SG}8!yRC8299<%)P|6K6rPS3{N>_($0R{xkUH4le=jwDAoY9^U+CVlbA72v0-im3y#iO$)AodGVM=L0!V?pRAxYPW;Ac~mRl%AZD*0!?*1-8=#Fh$$rwR$W9h+CBS85v9~Hvmc*E@%(;`ako=k$^d%edWv~G~kENy;76C9VE2D&e<Dn7A08z*N0U@wv}VU&vb5~8_d!I}mbgg&Fjnl}^^P}~J8Z)V#qq7Wjq6v5?(P~aj+&@V(4{?ghycG^B;0tjoT&D04Zez%%wTP!cW!Plcx@O;_jci@bZPFnv^gM;PSMk}pQWtic_Z(4$zlo`c&^ar(n4X;6!UGk_;XKe<Rn@xq%tUW<HozHmQae=Swo~DS)#;tbd!)4!nM-aK@o45^>E<i}jKYLbZ&Pgam2#{Eu4}FjeRVpKOg}+h)^hnl0;o_s{%V#}8NHCaC(zcX{xb7$X91`$o_cH4lDGb0O;XMQthSnsd9jgw8DEhG>R5Sbm&4B|sU!iUte6iE*%RySoQro9FVmJM5Dgw_x)x4A9?pMYP$7Py1czRN(efXZ)c?xSE4<;J^uC<JneYJh;wV{`{3CNM@ag^DZYFM1B)FSL^AxYDKw6H)vBJDkVyG$`am;6lB-bYWP{t6z1IAznFPYGqq-=se4<}gs|%>~uM_9_%ym_#@N`H&!y3Q|Dij@OgWwCK7@Tm`2pje|fmNrIM9)3@YT43elDu$}m!!!{GyC?yd01PB6oBK@~6d1z1WpP2|?7;Vx0K6SVuXq!}_7`n}4ma%ZeB0sWMB-(sOdtfE3L6IKcXoD?i(jc=~HKA!?6nR50%7Ti+X}f$G`v)56abJA29fyehQ1{jnlJc;!ge$4M1%ENW5ux0|wNLr#5%rNQsV<fz*5dtX%0HM0XoEG{&$_t%Fej?#04-%!;+cAedAxV7pt*lBkp_rKl<N^WoSdoWOdQst3wH@9iFHmdQtCUfc|VWsIqLSxqbM*6e5|dRXhU;K)fjXt$0*%*hP~T@%oYuD4x}9|uQAxJ1>}wF$EF1?{X1Z!P4s7P^N_3kOB^&jSW$!{Z9U6xX5HRbP-l<wP`jIlG;-={^T))E&$6P!41Kmdwpv*r@6+jxOWjG<Jmpyp$lyrvi`zu9EIJnhBrzZy^Opj9z*QYdXlRw#0hH$Bn_g1A#I^sU$EHxB^7ZmSKN3o?xJAZf{hfa(mZ?o4Ej8Mp8F`4ym|#)*%P98#yIln!@wDqoD!@v(VzYbjT{FSuZcQ)sx=SYIWsDl2g|kT9N0R!`<d?P+u}*JOzY%#TI0;?{qg>HMgUm!YKax~ozE-KIoqRwhA><*zmaeb^<@hk9!L6DiB}THfWH)$xd;H<L9r5W7DFW=NP*ZswDHeskp1uv)CfJ)B=5oQH4$7*veu{yQ4Cc6KXx?b&%S`?;iiG*qpjiAaNrOK$AO7R8^KpLYB%DhH&*Gvpi)%O#e|onj#OL=agQ~5^mt9xOf^sc0y95YA-CPXtY~iB?XGjV`ktVUF+f^frntsC-L6LV5|Bc(g9aER(7f!nX6KIw(>Dqa=UpV{VVeiZ|Dun_au=AXQIruiMr9NKYvt<#Kh|&ILh<~Zbifh`%4B5`n6uN4!{dxoIA!b3L*nX2koa8Ay3V`8f=OzdmS7>p4J0w;f68rQ0DV<C!Ubrw(#h6pzr$>Jw5-q{HpT7th#Phnk`wq0L*W_z7>wk_j06M_BC*shJ*6lt;6X^1hs4!?TQ&#iEHgZ?mC`?@0qXKZxgg#HF1_Vwu^qLW4HVA3c4sUfe5HzPva)(1^l`#7BJLc}<^*rdhsCKkeP<SnxK>#WTy{i#J(k<PGD4+twSd$u0%*sG_a<V!8)RGixR#5{p_MHR&&w*DrkPCcWGxO3va!B0)`O>D%7ZU7?9rnXtqX7HjObbFYw~-WH$}M0`uVF{Zf!tZ<So21?a#AX<`tDf$v1ga}bT_A>S*RBAOEI6VskwP*@nulJju~&|(rJU<3Z6N_ExKfAq#`6VLnQbF9Y2zhlZ1vtzveOYjPEfqxIM~J+mRr!5kDIXh@Lwf=Onw3v#i}3@V{zi0_QDfkgyz*G@*`H38wCD5xokxdB!X3bgYL7^|GxCbDd?i@VA|^`QLN;uUmLHjMR@d;)vutK*OZ;{u|sh*ml{i8uAGgTTwlZZXF(nFJZ`nFe_%f&S+sHP?G_gc2X1Nl9V1EXuL#%x){{&cN-_zpr6p`xIkK{Gqp9cIcN%1hVjYqg(N0#rV#TZmxk6!hI&0Xr6wAXK+X9WsFv$tUA#2~ie3Y#3p2cC6;4igtLfr&cTc=_Dp#|T#-wJR!YpkFTMli3t_DBDj7CTr=4^(dI!?3vXE=^66iOyKAiqRvLx<kDFd{6oi$tacVMob=jPT+y!ovE3wVBZjc6usVQo!+CpN;bBL^9L;gXKPml5eFUH}{biv9<TZ7P6Iw(~h(#1e*<JpIH@DvxOaEx>B6iip)Y}u9xam^-)WzO$Hr=H0nhcV*5IV<f7DE{a;eE6NRivc~Tc3_;+Fb$)id7{Oc`9oLQ3ZVNBbvCA7;-#KDyFaM+vTrg<SRIf(OnsW}kXV>}v^nL$-F-mM0q!|uk#(LOcqm1Ar}49=54gK2%N_D+Y;k9GrKXMFdTiy@<hl74yg^8@@A@BwZ+T6#isfd_<!;H2>{bCGLKlw#z)mx3umSIcMj<CkS6f+E9yn2!a#&|A^5vC)Io60=8E<^6`}PQAJWjqq#o)yJQ`p!q*yw1g*sKDnnsC{-=;jO7bxBEVA?p#Fr2))bXS4A+1(TwJJs8pvZ*2*<|r(GdyNw?g*tQ1y*iwVNj512Y&G>2L&@Zx$kRFhqy!iTP1dviRraM<Ukx+QNkZ;XMgp15I0ZV9G#-1~zE4v0#r}St1C*SZnkP8NyZaI0Lv&!jB)dfrdNDVnJzGK|xiF5p<~#jEtgAv0b@zriq-J(gmb7d;dk0_UTQ8dLgr~8P|JP=@rJUobDTsye+v9fPSZ@0ftUb*%Y~NBBP=Kap8r|sb>}<hMzGjNJ=B$g^9`r3q@i3vl6s}$SqVUS%Nx)P)_#dCjU{ig0F;xGY6CM{++<wcQxN!s%O}d2ft1Pcln)4JraiNIUq?QHgJI?$b2T#Hdq2_w-{=}yi5J$X0m0idzI=sh=F%^WCYCy*4X-Cyp_+_Z@lwpKBvY;d_*$Wt;=%j4@>$T(OMuPM3+QakDHqjwF#U=TpLm0k!(_{q%BG*^aF7uKvomB1)A8l^^2~8X@kBga0IaJE8nh&U&|nx3bI3~R9gLm47n3*?H9r&W#BR&EoFO39Y+){hUq%Jn!%a~Y$$0Fx4jx1bX*MqY5;dJDf|O5#N3ZXt<lyuU9+uL(1q4>wL`vEz6Zx`r%L%lAnS#HjWndH22jHC2c@o2Bm&F>S`c)Ygq;Y-7vFyhT>Myk%Q)E@Fpf2G#Y5uRI?G;jJ%_yZ6%XKLM8e)HJkK{PJ|#}*$oISNUg(?6M-X#%iJ}A>?j`=p3)hi;IVRomfVI1TOK%{UnAP!A3V48Bj>6XiF>%B;{_p{N+9`UIsbbDZsGymsco<R1&)OWHW0?pHC~f)B3Kr+&iGf5YhfCUfd`3Uh!K!HeuP8CN5HSn3MRkoSM*J1^*rLxP^XstrwR%W)ZQPcUIRs8wEdMch1+diE0{5{jbk-~t7=C&j^dm2B?pywPH-8RplClabR{;(ogpKy>+_+BP*v&JvkBKK63-&|I@l8^1jjJ%=suls|l13QQ<L@;ddWYd*bBA$aq_kM^;sI-9&BaJIjlr&=1Ho_tvnMEau(U6OCsRm1ZzrOP2+O0foi2`V_O-E=q)z=!RQzI>*TD6Mb}%4Dlb9Bb0_|_ixaL{o4};8^6Wa*#r=@7C=prId01>#6^|H&0{KPFj<Yo6pVidx${OzuR<3?nc>;#}Oyv4<juxlphG}%W%9qYetINl9t?5%jN+H^?YHnBx}GQ)>Jzg0$-*O8RL>TtD|XgW9mtAU<1IcDk0{@Wtfy<?|qMLd~|&ncUvLlSf$(_6{g%o*{d;(uTq+S}?z1j_Q=8Fja2*r<yMuvnPXT#+Fa)3@D1lQgUVBTwbPenfuySn<G#fuiO&Cogg2i4LYPc?xsh`tXQB>#)6{RZ}eclo20EK;fxfkUUK3f+m)gGw9~`4_%NszwYe_*s1k}`41|G^&+u7ohuwuLA=iIepKiun~egN(kQsngi|!npKTKaCvHuyq0jh8ewV-(%QBJSlK>723d6!@6nW+k@!E%om1)CQF7V@Z-eonNf0nbsGbs@vcKTQP5TU&*bnj@zPNB&HB*r(YcvNp53WrKLv{yemq*a0&(IBa$9WjR(U!meal1M{K>tLTBownebiH0o)n9-Pr@>E8N&oI>rwo8cDQW5~t1rBBEa;(_lG*`pBgR|coKDG`le;p|xZXwtPR`*Eq<^>w}`@5VO@i1pWiG=#0toIjM>&D8j0R-A2OY0IAA6PLh{ay540n~%YXe`DF6V907BS0f=4_zd$1!Y4AJFzI2vZA-$h@WVc-$@_|&Gd5kKV*Bm>FiS~9>|O}exA$ik|~1FLfDKnS4?A_zjWm#LQHs-$63CdH1{LMgT2tFZpFpXw%j*sL0B#$>_{a_!p$e*60%tQ2X0zHPgC2A$=+u9JPk-oFeG@Pq_^B`cK<l^1?jF5=pH}>2B(s%7=~^^SQB#YCDzv}I8;QBvY>q_2m8RrQ)l1}&d-|{qW{cOtUfiw`#NsqjeI=o6r!bQ%&MCzV6=l$S_9DhAq5ooF4DUnz74;{;=c=?oZEZ++&wH<l(0YZc!wdJ+^YrR9p~NV3?i-5%v!{C@M_<~A9+<{7*2&p&)3-{W;tUj@@XRNFXq~xva<oP__cQ^!l7%KSBb3}Hn8yD07LF=1`^~AfJ^ej6-iJ3hJpROh|EDqRcE5}tvuP9c8aqhdqui0msTLAh1t}e8l(oxAm!;=#dwNOlEAjQKX$(Q?1ExG$Fzn){rQyX;C%xkLDpD8S7WWki*Yo~DPDz>mWtFt5BZG`+)1|q{ovFBCS%bUq{!;jYW}2_dp52B?z&LM>=;h`MM@Ho?sc$jnY$)2-lK~-<WfUWC;UXgLq3{mIzE{4Cj$m5b)H{CU&i0P?oTZb;n(A*m015!p5qc?m<Ujk32}}Yf0H%tpselRXHocqG4(r1wiTwD<#nq+{|(S?T_-yq_2_FaC}p@@;>~tW83f}uHT8P3XIF~92yq$2wzO2(Ve&y*0)p82_cG3gzTyoC7)Jz7VIboElQQty^MA4m9<nx|lg{jg>)?%4FB6ARfTnWMRvi1z@5MCU8GyJy{z{YGw-B%+1~HAJvlVgR+l+1KhKkFn_4Pj>(Wx-AuB!!~J_+73A!*fdy2c%+>hcR2i_f^_z^-|V5E8Aw=)yzF6g;!buS9NL+5v+Agp?_z#mq2;oNG(0_>DncZKFq;3`vIORtgR7G0~$dsQP_WHaDruNI%e*VAJzC_O{~d`lYPAVh%7vtc)_JMneb?p8fK~1Q;WJQZmv$<(%=voUAmu@u%rD#6fCWs2to<(*$@nB3R<=u#tYqS0JeGB^A%(%!^^ztm9e}%d=r{)V7Lf7-VHLN^z#7xMZ5EoMyt*%^~oKe*b#;Q@z@WN>f~#|2ZI8RbKRma5mjNgi?O531V<$<+5MAy7<Mfu&vBvPVG)13l%>WL`UCwu?4v>4PxQ6(vIckcDQkV?YFz6wn`Vq6SEMrAUQV+Y*;qli2tZmH~CZm4*~@4f~2S8m6WM+q+#DfSUME$KC#Tpk5tP%f;D@BVBJH`-kI1beb3|D4)pD@j@e2(z@ReQ199j`)z&sHcboYBHhnKur+3zx3c73Y;k&p}_$En4!1XadgT6p81bz^!Ay;oDC}%NX&!H0$hVO?I)xkSgh<YT9L=Lxb!9ap$x?Bb9QnFtr;`j>nO(%bW?VlXw299^3_LjW1eYO*xyoA~V8M!xaGU7Q!!(f)vlEy+c+v!{wZ{XT?IM%qj1$+L;<LN&L<~h2LAhVO^4?fncX)dqY0tDG2tGhCyRXQ=}cpcB+vW`!6;sV?W<mxVFZX=$iEHPpO(C+a*WSsodf-c>=TXwfWRj(qs?9Fu{6N{(f*iF4)c-jZhT8D5DrKYL)h1n^;7QgnGeM8GN711u1=Hv3jtPLtenA-}vdKhK`@%U*iph!2>IIwyy5R8Ocz%4_-i<`RLm%AT|qEO_~bEJG`ZU_gd(1wx0Bps`k>tD-tqb!d3B4W6-zRO?9KJD4|GjO!G|C7V#b+?d;gz3kP=(M4cv*&!6@7;oe`#%IxCEE5|<i4t42xZ|`J@YO@Od;oS9>mV#E1NUZ5tU-)PxnL@jRew!V%HqDS~4B$49)~wqND|AI#CdEFtu-YEsr*&Vv$SiZOgDY8VfjaWo8O=w#fsZRtFK}h!HV2Gg(>%6XwA=M(HrF!$l)T)*yyJYFfG+0L**vfRD%P!3Cy?M|gRshnEi=Nc4Gus&DGgxprIzDEp0>Jooq8xL#V1L&yJWxEPk5QzihBY*c|D`Ao`=K}jY(rg6l>Kr5{zQ}@;@P80+i+vs@WfI1l!mNG1E7`8aXN(HUME7^0FRn@w_Bg3q#KEyIT*`P&CsZk)V9n5(^lZ#-{L9y|vNO{C@nuB^flCC=sDRhf-4gCu{I718F?&>il3LGw#q5D6roU%TF^m_|Oub(_(He|%8#)7f_Vvt{<oT%r0zFO;b+vK5d(ralRSej0)321BR>Q|@VcAAN5mhwV3Ik7mIOT~FQ3M;9_Mw!SPv#!_EL31{`zM@=pL|O0KF)C0Ru;uYsTe~{8{N*-|jRo7(iXcCToVBx=+*(232ddYdkNesknwSxTjXPI%9d{Zd2@#4ki6|mV@r>hKuVz#3s+cN$9~2I(u9tb*&=%xVpi~f$_tyx?{i8Z~eP3M+9*ow&4ec|Mst5#z;Vd+7`GPAbb4q(Si<9Vs|G39cYL-jdKF)z-F#fd?^wQ?MH78Zek-So)W6?}n;b>G~2Nn82oY+@3XFk%3w{+|b%IV&1*s-0%82gsC<>CAOts+=j_zsBlbDt<Qh8?}xHF!m3Fa>N|0kBu6${0be^y?6=j2ke4h-OSz+-YtFf}Uh1OAEI(q~@1I3uJ)$*Q9(^DX=q3KO|@^M=3Lm9w9}r0Q3%cWL20-U^OyO&u7xrnZ+vzPuKaIx8LTpPl~<*+Yn`0m2px%c(W8{X?$`z$8nrZhAp$-`|Bzhdi5wgK*DV+$^sijRy;jTBP0eDt08^jsm}Cok$YT@3(RC{8wX-D80(dd-GKBc9L;WKaxB98oR|H*aw`JHV0TRAo#0#R8#w$X!}b=hjscJMmhTHmG^*`13i(pn-La)-(IvPP8Rj1oztk7Hy(jfbJ&@dctat0kUtt&!t%<_hVlRu75?&J*uCV1*Lv7b|yfIVaYnYylso6S-eF!+|wMGWP3JyfDW|p>c`GU>8He6%ZzSz)fTgnm>=31<my=$!sG9Zya->${S{Sc>lyQFk2moo6$g%Z^Q%eYmgQRTFb@<=`S?o!RF70p?dzp%~mO)UlkX07<^{u30q6c;lPl7hI}o9Ij-ffW$u9DSMeN834k905#>yldDH6MkvXj70Pkb(jQO!`6?6le6{O^Vd;0%T$?2F!J#&J3PBMz9zR(wV%G@rdpJp*>iNXu)?+GdLqQw1u9?dorA&$j{{`3T5aiiQxaBf3j+qmX$5G6%55G0Eg$*x%tmr^EG^y)REO07GCl=T5lC$YfNA#-H};Ya5uic@wq*5)U5M_78ha<3bL&)UBe|$`-5jt)+G?^7CK9Cv^ZFk6866~QcoSSo?QxY$Wg_CM!}o*ci<0soW6Gj0?}&)t5c$0o@FP6KDT8Xx-0gH%@7PNMJ}@MtE|eF&$V0-++=7cvB9wv*GhpeO<B#*c<0zY{r|<X`e6oHt&b&T@b2B%~O&n$xC2bv`J&kd>+3Cg6n#1cVrZYVIs!q-KUAx1ZoVaCuchc_{Y3|u9o;^PHT!VOlwY{9l1;n%wIWi$v({0V7w+-Z5LJMY9xlXuLO$m`radvB$ix;VEjDnB5$NbKoGqpc@6F~Ja8YJBR(5p!PZ9Ot`pH^DhME>n+;}9T<<6L>))2h1pNx>ADe80{T8^rd%;6vaQ#lpm4CcSAF2PqwoRr3kZ75k!3c>C+EOBp%Fda1uYm0xyaD0pGq4-_S#2V!}j`J7li7$$wIz1c{O>Pi3oLUw8$<u>ph^jXvooo2NH8!1WUnEYrzt}XhNigbwFa8Vn0Cd0gDI_B6`j0#He?`<5yaek!5*c`7P97&RR4I-fqdzM7v3*f)_LJrU7FqwkH{<&-o2AL|8Cn~S|v|e$aQM$&~VAUBkZ)b!4t$-jF+anGwb4DPMzOA?{(3w4bn->s&enO7KJWL5=YsZoZw!-9PCawZy(aanu;(hgxG1B@RzWoyN45k#os=c-~kvM~)5b!%osmEWqDeHqL&0rWCp^4?<)N~?~v{VEk>&1%cqi6q9t?FYi0slcSM#eCmo*_Uv$Ty#42;(wCfsevzwSxAtkg5BbERc--Uu#7fX(aw4_iza<mG%#%PO#r<^v20zL6(VrlvhrVrg>-!iI#eYNdRmFQozz{`q-#?)XydS0;bJhp%||E8(<jd3o@M&l{iRYs<8UxeO!Z03ng1<$Rt6Do{UdTVBI9(ROrUsBfXU_1g9t-%y-UkA{++bzWM@waJj5Hv^?4@TIt@4l8Kfs0xm2T8DOaHJP$tB%=-te|5Cohe$7yPV_4}{47CEipF5?3ADNuagLRm=N2L>0lE`R{1zHcH1$9Vqleq@O`MecF_#xXK4qO0AMqUMzkzM9#lj2+0(f{RzBQ<qF&$rR^In#ACDw;D=7>g{VPAcZhh3GGkkS|(4D$|Pr2|n~<o?G81<2?gV=r{RizTt89)c-`ZdxJ~END?q#2o<w=7V{_&_1%}QZ9_y?<}HsjB(^q^AEwA5+DwWR!5fU{Q39D1E8uMYJi4Vld)f!(8OMPp9)_ELa&EA13`<rj0m6@HBS21#BR|PDabgtDPI!nP_z?=fv3*k@ez;WS!oT-DP{=G#9ezvCph7hAd+lxWML?92Eh=iRL=mhRO%5kC|JUr_&t6v&0E{bF)=wq1i1@(=1wEcA@d{Ybvn&KXJgoJ+HKm9&6I-}P_At^+Z9+$y$=Hxp8BLlI_}tm`=b^<cpM++6XV=g3oWlPHtFu2}@5;bybEeBcNj>kdfq7b>3+Dx`$Fv^GiJ@VWsuUV=4Id_${E`p?Kro0(CePMfVy%ns;eU7sbf2sb?WnuI#s7A3Nk)bIZc}c1v53mImmXV3_BXlSDf6O$Cjs2Unis|>)MeG!bi-4nNPH-@VTx}^ra=KZwq4sE<ZZfkvA%KLV8|OK;q68QjeTG53r<$SI=diJDAy!wP>MVthoeNV_gq0%=K%RH=>26axy<%3!ewp<GQ#|V8TlqtB@iFm=*9?c)^`Y9N|x(DfB2~a(^j=rgO`-)qx(Y<wYftcJ6`KT?7rO2Y|w+6Gt#i|6>yHzU?b;yKDl_ovzU9J&!fF+(vf#0Uy>fx>x3Lz_Y3r}%A=OYWhp)(P5c&UFm!SFDa#?E*=Ls`bv$j`SOZ=sEhtw|1D@jnSmzl&FoIEzKGfE994~@E#U+<{aP5b-0fQtv&Ahfx@6Ix9ZJPRZLgv|<rqv7_lUTTp?Pa#;43K}iF)(8iqNmMZE)!A+O!(_&HC{PAOKn54iC~jpqKYx;FscR&t-lD8FR9@+TtKqYUTenGW2VW?0<8zWxdc&){1fH>_{S}AVO~|Nowkjh&=Dr%wT||=7jTPOb~ys;s*8sk&D4uE@yn<=EyAqJ1q}Y^DX2QfcRxbyk07<R(*C?6kH`G0-lb7IHaxT*`Uk!p$B<ElgbLR?{_lT}xg9QHHz<p>4j<Tj43r;nxS}$xd2lCeud2JyO-@ohG1ARLE}3?=P5p-oX!kGE0e?-b_6;4HLi4*U3w+OsUdC%i02Df6Del*(n|Jil8MF4i1%JQh|NMoF&_7a+{2@rvfq=EgQ6pz~0Z(ktB%(Wz3vcbCJ`(*8YK|6DpT-9iX>HmJfKZ$#D(fUqPf*gk^mF_v5zL#czFa8K)cYN2jonSa4;NYgGBh{?=dL|OmJu>P3=i^-+5d-+2b)K~<z@1NSHN1D(c6e-*k~JU;6Ioroe>-)tGR0P5##6t{#&VVbe<}`$s4bXw0j1Pl#WKp3HvWuF{)^kwO-JO^GOhzW~eEekg_KWW-JYqzU6;TzM<yFVZ-^T4KzXb0Tqf6l*YblaSToq^%d0;0)d~ECl;9dav?+&YbmBQ_X;tz<*6PKw(NYMCp@Bhni3LXJ6O&e|DW`7)$0#`Y)&)MJUAJ~lMy?r><Dn>pI-*2`xFo5ibd{6yHqDoOIaZFoO2L<wI0l}7y8=zezt}wyEXm6Lz+kVV&s@zI?{)~Mg|7fj}`<bq0l&@^yO+lloThKRHX#yP?F`I4iv-%U~4B_>eB1}tjc7=kpP}lI)_ZGmq1U!JjRG5jE+p7z3Q%|kFtEZN-19?4G3f=wh#+jI(m)jK}}e?0)ez|(QS~^-(uk14YU?#Vb%_EBN?xAiFGcp?vygH#2)SI-zuSL{OG1ogkm^AsSosXy{Db7lpaem8)ad`RP?)KEs*hN<)F>QbfhN1)M_+j9LHBM)XB6?1WheR{l~nhBPPL<{=i?N2+JpIcDcNu_Y$u_fEMDIK@1eS!Qnf8SY$RTq~ZaC@D#Vm2E7nE0xnvv>I|AeDNHqBVVf|F^YuF}G!T(|-=G_8SG-v6cX*Roqe=c8$x@$F+=sG&*sE*%FI!5(cl1z#+0w$gyZUFVI<wb674QyNJPiW@GqVK0XwCojNaSpg;p4geFbPljtho=dI=%m!LMap+qYxP?Kkh)@>4Z(s<PbReK6ZHV$Ul~$NT9%d1}q|hfWE#@JOMnEQ22eujvG|N4F?^J<<5HMfz~}wyl>QERZZ<KXgx3f&a{Znp=o(ZZd%aY6AH(7dFNK~U}?aj%dkPI*bG19zr}1tXDT5uw!-ZHgQHSF1kxhUUwf>Vo2WO}rPCSIoq=yWz%O969BtbiKA>LEEIVBkU_F41`<4(L7{nu52%{aoXz!wTIe(@O51Q(A#x09{?y+TJ=8zw-*Jze!R9Y;h>4_f#i}=SJ2oLv@6VBFPV==%@ERn=!9v4?jEzR)iZ1!J=lhmd1#{v|7xE&N3(*?sKv=OCUQ3}Dq+R6sLJs$To>|ZHG8x{)g?(MzN|DOPK;xNXCk~2Q(Q_7@t^7@D}1h*M}gWkvm_Jayjb=-)cL~cu*N1tRiPWl6y?Rj)>jsxrO&J>U7-Vjs|`w&c2k?-)%{2yzHq>y+WJX~(30$a2$nu@Yf+DU|S6B;0K_qSBV!oZr8f^NviP|E4++pao;9Kb`?pS?0i#Kg-zuKonFVqMQ~J)tx@k$`brr@s+`m08yW7C5K5_r!+Rs2l;24>Mz%FYf_28WTkWdk1dPIhZ?flfpm>358EZVG8!$%bV+ZGGI=k;e7aAd5|kxBSLu--YHztNuh*1++V;`0v@>)<t(WH#heXhG%7yM)22Sads<N&kjOFy6brS7M!oQd*&=So9EJ)C?2t#hrKL)}wOa}}ep`l0+F-MHQpe_kGwnk8kJ{}IPZyVdFjsusIt@kTxU>(#qq7=%Y}?|Bihh$e*e5qlByW+kX6V}m8wv?j@>_l7$XMHXciV_q6`LuBw20lQ*H#^?vWhB5N-!T7-cSi;_;tk6iG+4iZH>*jS8q}1I@b@8)94Fm-&qW}ILVkOsq9JYME&QziGX<$bxg#0MOM+@#D_JNrRC$Sy36jMbl~bdr#*Owu<VsJ+%YJZbY{Y<h{SO$AmxZ7&|A8o7+qM%z^@+-1Yh*>Hbs4)N!}IIW$8{#tW^&)vuDhrx_=d9yrcqX&%hi2dL;1mc66+b1MDyIy>FP4+7z@f-*5Kscq`qEFTia$W(6<GdVZm&68V#kE7GLY8FDsd)@_l*J)(AL*wlKiEcVKeVFIBiM0OQ2-uI4$*<gbZVr+O&6+^$<lhcT`x@s*5*8m@A12mA!p>#Ph5;~*<yFJhb^wkbbp@+t$luON10Srosckq+M6*$U)gA{vgnN4018?Q&hSt(At;Q_Bp8xhmK2%MW&kJ1YTOFDsA2P?>5GZe5beY|U5iI~4jr9J_Deo{uz<o*6+kohyQu;e)5yBtUFGUp!ih8#Hbihp4fAh@9_W<gpQ-PhjnwtLD@aINc(umYl=!BFSP5iBzyO0`nxB=9a^MP=}!)?}szw7K6DW50cTe&ZIBNwXBuE>X$NBk<FG)1ToI8MAId|F?I*6X)3#)kbz&cm2~%5Uy_(<p7J9Ks8MN!InywyCXL8!LRG_(*;Oemhxt)FJI#sC&j5MZv@2ZUL%NtsbCE}7}<O#f3g@KZfBi_a_X>}GP+bovQhj=$-4!}Sq)vF;}J2_j}W%(F8E^vE$~z<Sv<<%#jCzY`~CpHKbg`56$>2;)tsDx1Z&Qmgn~j)rGK=>(zsfi+}J3t66kub4vs+kG$LjqR$_F+YZx}cAh9edcu{1Bm(wS_xJhwV`wseQ2+*fN+!tNzs-1$aIv}$tvq_}8HXzGSR$hDqCNHl%v)+`kf^#w}m1ZXZvi5!-;~C^TW$^yH5A6aDiByEd0lLvXpgy-6m}ltjl&D6t6Am^rwR`QzAff0DO1J>3FTKRTE*v#&_Wxs*SZLNy1@dYZ1C{hr2U)PlS(@Q#sh$W`g7vCah~NpRZ%>3J8EB|v+bFUlpub~SW%mO#Q`O5~fy`^w<qUowF26JbZ;W;B!;a3!@L~&gS|)gqlW0P>Rj6(<GvSh;)?X`2?P9~l_iiJ_R6Vc_CzzZYU$KCNRc7>rlhk>Dmt3t4Pf5JTRI}``eMes2+5Rm|uV!>@Mq#pw1IG>{3%9iWB^)e12fV+1Wcf$j^#77g@rCzT-JV&XpfsZ%6~?vqDq{Td1-|c1boDJ8q$A?OaqT34XZ3~+@zN6bCHwrx*~H);;T?Gj@}6Ob-nIV%vqBo3X#LPCmP|weP5GKW+%bsD7q=y3m(AeF(nXg?RoJ9>oi;&$4e7Yo8gm+HTrUbC7ignf13LnI=+~E%dh}|Noum`@Z2A}43$H`H=mfplu9v}r=m@^J7$RWETLoVT83kWBAM)gjU2k=P&eb##9S91EfP;B`yg}>7(BO-8d%OBd0>0LD0w+Eqi4BE<;frj_byl|XL4wcH;(FP|Nwx%H%hiJ%Z@gjWH9D%ugA)5=^3#OGO^jh+{!B%P6TfKpE%B1YeW$X%C(&maBRNRPIvf=dyYwU>SnI*mMe?i#w+d!m!cfD8acB*z(zE}}Mu^&)B@>GCPikL|)o@ebq)eO1lBWk^PHU=D_S-mu59%>}2{A%U);wvoiGS9YnADz|d1bTVGUi0vDk2~$e7LU&UYF&jR9*pNwnbni<=e_^LGeaL8<h4iGsUq(Gr3lLE^e3_0__eNZsk2uRYFnN$gv`UEgB2O_QQ2Cv|B&1OTlWrE+FN*T!_zFL-eRot<-0p*32y8nXD8OGIS|D7NVktEB{L2E9KWEDs6#k6V~{UcUEXd{Lwb_&O=+t{#7DGApl*6PjF{&SiCs*5NzP}hE*aevZ#-i9a8%s{Iw5W_6%*bLP4IJkgMnw7r9qQ@7)wTB47(q>CJ^vi<mFSWxK@|Oe(e@Nn;Q}i&-wk;mu4B3C-CaPk%xJD5D>!-ZxJGjl2&j;a{rO0ih4FYPMoiX{U7>e-mw{8phW(X7#UWP_1IW9z!~hQDx|QO^aD&&`XDgtYHk=lr>Ib5IZ83ITe?F`pL;u0>k`$GlqycqYCh?NM=kj4RsZu(QjBEZZ5&|p|k$JzO_ooj{c)u*_dv2iGllOD8O0Wk!z=2@P!^VvpfeFd@1P%q_B1+tMl9efO%BQVTEFk4YZ{+J;74lPne!Cc^#q?F5><X+AxP=5CS=AQ%WRtdK9<Of~B<yunZUSsexN?5`oVB0fmVrbD!n_HvVKqV0!fs2bt2?Ij}s^+%J0b#T+oQlfalI7m$Ur7fx|a8O+?l1j~`hsVsHe%o%qJO-ma<Yn%MXl$muNr9h-cZB-Jt_~<Oii*M5$?-`$>^^C&rWsN4;ljf+S9W6>`4~A|wprHGp&SJc~HoZvnuW#Hn{ssf*Kv*K&9q?i?ktLy8D>*ofYs%*tix_!n9X`@SwtyJ{)9?Zt&cw}2{O=rI-v9o8xA~%jIytal++p^jhcNahlqRWl!-6<$c(EK-vQtti4I(4(@DMfj{|tOIp4n()D^rm3Ej`?*_wcN|lU*}hRKiKkAXfz{kQ{I#iZ*a~Fa04luv&o<O6zJ_k@~~qr%yO86#2SysVWjHiWx=Jzn;R(o`6$`0{x58U1N^evWn<pY4W#e?;pMknpLTt36*?y;}JMTMm&#~cE!bYkB!*sD1b<>zT)jQP`#GMQG7BS1aDFtTB;Ms6fk;eTp&=%V2c+v;FlZPnO-x0VDK+-E8`@3Bz+w_Fdzzu8I<~0lMFhvRQv3lrMTpT=&j9QGo5iPjMfxK;P6J3E(xUrE0g9t>e<ca1IJMhPns^(o7A|?09);c-Wk7_z(Goa2JAPfWk=2i#{<iLpE3ew3Oxg|lPW`FGo;E6l_8bEmaw{K(F6iWW0uOARGwW!MT+%j`^e*6ls&*7eUIYi$N~l|be}z9rH1wIgN<b`xCpzAu~E4h5Y8i{25}+qfOzBER2|cg`Fc<wjCdk`ddE;9svAN$oF6UwZ~3gM6v43)cnQm?5)7Lx2U;ok$``6L7ytV+d@G(K{+xgm!dx3p2+EfYNOs=rA%bmYW)g^TV2Hl(<uG6%9H~wzwr<Sc&u#n*ReR3gMh8mOZ$5c*!4d^SOhRvU3gzckF)+JZ=PHFYH62GUz#w4e!fk#?K9#h)vsZSC?d6{fwYt;w>jn&2)V2~=1Oh26q2A-A59@cXt!Z33MN8}_0T-u&m$GMf_al${!brNOQkI;qvz;mfGsC$$WA9y5A4c2fu<8}?Ta21;GH;U2-Ju)Laa<L6VWo4p+}q>TQZIbB^ww$s+f3)t(d!NK8z2ALka0szBzu4r=Y5KH*jj3k#{%7oOb>9B;aKI&a_6~V1g>Ud3qWA_4qKM^+J*8^iI&2l19L^un3O-*yuiOmm618c5~k!SGTdj8UL(_I!o;1{<8kKGJ*#Fm+ct{UnMXhFu3N6Fo9Kwie``Uo;vSCi+UvkgQqceQ!0)&c*{@AqYydB5p(E$Ut_LV}RRdvczp5av8rnpw$DtMD^A&@8lP|d4fX+mhA_6|(kpbS$%MEd`>^m%$u$WSIK8q>(sRZ|H4#S>6sIi%x>si8jQUe#d<g*&-AUzkSb(xM;*YcSPJQD_=Zxj{#ssn!@&04*DijJHjGVHY!=47pcch?n6YFO*7U&~y)Mn<0Ya8}96<_Bb)(|)UxZ^kG><``~T8jJV^UALqYK)5d#CXwU<b1>i`qs)lA>~X)SjDD2x8O$OLh@v8J3O7He(2Y+ovKY?27w!OMO5yrNr@^G$ACnTb?i4qN1D7rPDfwWWG1T}q5-Cs*F1kf1gKG!whTy6Fw%Pn2CxmmY4qAe_ifkPTNxdMqXwjQNB8eJUEgXx$cB1&$D~McHs*M~psX*2M&~!P5rts}s(!;T+vDE{jl!A`m$|{P^aZ0=eI@<AXXTQnv&GI_#lfowCOOxIMql*DXgbmfy1W75x8g@n2K_|;1A_n>nYEt_qE<go7RF#}u=r##M1)!q^ATrY`LE}L#z{>pTBjR=hE;K4|gL&I*&*Dr89rJZu4x0dAPm9bjf$rfAmvj9hpty#i?S~+DkYe_(e>&aIkkVZE|Ct`=*ae=|KL5)hL!y@h{G%8l>riAO7+y~o{KXi)Q<CQ3<GkSK^B6DT>?BYZ2H2p@9nZTNB5HG3L(4s7fUM3kVFEz*Emyp~QS`XIu8q67f4%|RZ$*gOf%J>u1-WlQAV{^F7b(M5ifgru*C7%^I(vis^kps4ribFyv=Ebew!6l!gcV*U$g;4I-a)!I)3%#??%J<=xdX4jOt!k*72H8iHIi%Gu32hl2ABvW6EY=|RCx4Y;Hv>>aCrbP@KEojE}l2ro5O!d?rg)uZ`x4&;@kbNwy6Mw)F@;w1CO~BTJ4XgzsnTT_tG0XP1s2UxTZ9rQi5NJ1#PyiZ(cC%e`95=gsHoB;k`s#W?2wat`HqTaOHfm;AW`?1Vo0dm#%_Y$`yjPNVCqgG#5FI=@6Wq=E}{t2m|O8WV6Ci+P(t{BdiR8VrqgYP*{uT|Jwrd_B?I93><pnQo?hBlAqx5gZtuH@*1WxGA&kk7CpP9&Pc575jmLf95B9tUyOcMSIBvV(?VYr$8Mdv>vFUncBW#1@QV9cL8%)rR2W7*?(^4-Q}@x#;6&yA{K~kf(-*e7dMWklfRduu5tL5jZHT@5c8kz`@kc~z_kwD*Ah+zjZ~ZE-fx2J80$M>KA6*DEu`SaZEJQ<0DyBUoH|#BVD228Gw*hR<^wo=YKbh=wHjZI5(Fa#qAnwfws|SHH7wpj7RCjSG^4krLkSc*%&$q`@yso?L1=0FZalbtK?sYD?vH4{<VGVTRQE=b<b10Y?aizI)3hlv=rS=8Y(9X><H!yf#ca<}IX?%Z1Fk|7Z7331>Qx2dy+x#jV#giU~WX2>?6Z%h_y$Yd>-~QY*Ta5~ORP%*a%~q&g%Yta|ft8kx3^cUjeC86U!f608rpp|7A|9{&Mk%UCC*X?P##nI4XbidXQiZh5SB#QxAJJ@g5M%utR|u-G2cFRe27UP;`3#Y`4+C!pso0}8c%zZVH+T_1_KD@K<AV%=ST<mK0VGY+G3B`$gzuIFfBp+Vy$VgXAqC?4Nd{SrP%kNFB_H9f7&qz%XhDPx{}smD3TNTNRZqHO9QYBoOaLrdMCXu*aPlL}pjvzxzC;u$6j0d^FcJR>U)jZO35q-{1C;$G&kVa=<q6x^>N%i%WvR6NrWaa807ci8<%}RF0<e2eh3ZScAPxaib)A5;6gZQ$$FU@oHsh9=^u2FN?OL@LlbB4Ts&Ee*In+sh<Tu0SuMnLh3um$lCgG~qE6i`x`!^PMFK2qgUt~EceYg18FCtRr=K62l-e)wHhC!x>{c6)}BdKS?h<8{|KpU9xu~Gn?wA5!u;q;>;y_HF+?*Pb(Ib<mrk~Gr!(t-mjdQqH<{BIiyo)PsMX#LsnzY&!A;=fC`{LU@=o6JaaszV(zVhYYjg`Ut-O5j)wb40pJdXM*`;8NCtUN@3Tj)%yYDPYz`5rApX&{Ze1Lpg2&bCX{YT%H>mVmV_qAkd_R?MwGfMtEU62hoJ6iZpcr?4#j@g(0JBeHzv>5|i)pvD0(L$)fKgbo*Ny=5ux#g_%=dpC|%D3QZ#k|A>P?1!qtEsK_D{@FeE{-=tYQ-&^5>5s$`q{?pMy$|!)-^CFlGZexNf7d);bL(LYK3!lf2PM%&EAY}h;^<p$LOhzq1llfi4B)q}AkS>+c<eFl6PWIqSUV4>j8`@Foe2=|WZxhCyyBx6yE;Bm$=E#hbu8|d&t;ZYIXa(SS@JL3D`ag1H`sh%|j9>*KOQey0_(;^b073HfA3$A|h|jxE)`!p0=yl5kVLT>2tlGpvl{kxLkYOV)6!Y@fa<mOEX!U<b@){408MY1o?JyLp6B;GDpqsyrtoeH~>MrcAJvV5yl>5|c*+7T)Z3j1(Ea&Px6EN?AQOtaozUD*#=%c|@u!1hg6}Uh}g;@3Q58(ItRo3kU4B1gpJOi&m7<M({QI|IQ6{f4^>)@$aILVy!=&TX95n!z`*x21VZP-*egjApevj~8x2Gr)FIBk@KyUSZPB5CIes?}yiZow89oB2<AI#Z>C!y61zZw&ER^Ti!7qp`<`F@C~%Lrhs5ALCF{scSpw&8efc?IdmjPe8Ew3VEeApK>jmoi{kCDJbF8Vl5<Ohs#vKdjdrkryoWn!BWMQpjFMz6<)B%cSAboM~>T1bHxbP--fp@_E|%^_u^$1w=su__V4PQB0+shM^&28Y$@W*=rdvN5EQ$*Kw2A&$UyPSAUyE6P(&ac(R%eI?1%-c-^@*$7I~-0qUclI%2Gi%QK2wI!`mccaA&8BdH0Is*DBCT7crfK8naA>am*1Bs<(0xwsj>6zr?{_qV+=h0wVQztyLm(j9JVcV#$*WL`%|ZOAbH3ZPcau?Fz1q6jjJ1s!%-_U(rjNTU`qB7%(X#QEcV|u<<nM10Tnq5VE^k_8sihl*l>)s>le4>&yW5vUrE8o{8fJ+1;T6PS9ENt3)dNN~=Zb+X^^v1v>nAeidEX{}OGPe{@VFDjtq?2`n2o`w*)bz;5T|&|5bZMG7LeF=`cqFXj{RG%~i`d9<orUO6x)=_zx?lbFX79IwPm7CqvNo$#W7^x`xO?%dpigsG*Jtp}v}1l?v<ZtF$c6F-KIz%=NY5v{?3nD~|l-@~$lS#t#d20rF?Qi%{%k9`4xYpNn61jxQ;5CJhzw11H=^J_!>GHSccN+UEa@p}V+d$wR2kU_4YD_mbRd(ighx0|s0NN*`KjYRUNlS7r!>sAlm3MAF$j-xC)_q{cexVORqLdze;iltoTKDUw)G=~7TZj3Duc{;SOtpL)rFq)Lo)I~5?sW8<hiBeH)Nw18WCnYIUN~vfp!}kIJKn1u8asX`rjR2Vop?kOK`mWvcR+p(vX>#g&{pv3FX|gLTOqcwebFbltYP)~0CUoe%?fLubrw%%F?veUVK_79L37vkoZ~Jq9DtrI8Q`i3d+~t3}Qv34xgRU}_+QMpFEEqUG0vZ{r2BbaOtJK~*B?uVseFOIb4E?=pb}scvP&*^SgF{L4>udMvNwUcfa^`bxcNcQ11callVDCS4*>v00JJoG)bojTrOwQ-O?zI(ftNXXFUqU#w<JX;!-Fptk^<;*;AJt*Ix_%Mn^EW$pul4O_Y^a?4_R}Nt+hyK`9&M&4b%BDqz=cHhlC|bg5s(HiOASF=up$=v!EzTK>uQ;kuoU}{3;!F`=^GJuyPD0##9O^64+1Nqk^iBA7%4X*25(KM!1}<fpLSiNE4IcP8=_Y>H-L(ilZJYkX^FE8d#7$~0%n_;9(FRZDLeV2oV{TpB4J}F6vn5;O8r(_`fvKs#N<q{^a2`<B(9<gDZ~<Jb_4?fBY}V{r4pmXRnaj*TFEF97y>p*tN}|kAR=-dh)|G778NmpL7`z8g-Ie}DjL_3HsE5UwYCytyHJe;7_KOR#b_`REtP>YXs4A*Jel6YHa+`jXNpm*SpK%OEuA0=%h9&d?0gPwJ7`%aeR*`K#U`dROZ?UjbQmCQ*e(Za`^f}_w5-FcE}M~pf+QW2KoAfZk4uOWVLT4RFe+!74>64psO*+)vqO33N+KN8_IQ}=YzcqkOpWT&gs~HDK;a1nl}6ikPfl$*QXeNgU10tQz700mQZ%>3*SQOwu36BU5u8@fOK-mpjniDh=`^QRW&S(_y}lUW^|d7X)M*z^2i8&&EXyqhN?@SOnH3DbqK8W8@%2<`rKen|8>fD&lk}c!le|}k4y|T__Sx|us_eWUoDqQXrx`CUOC(l*D$<?TW=#_jJeoR_wj~?#kX-xJ1mnjB0o=`aFmdAe8!mH=lxBtPt@QQ;tFLM4_J!K6=4Jh5X3vUq!Dq(XeGiEULl`_wA@ArNRVI~X1V^QH@>&eH;Ef14)3$5A<|Ms=8)TghEnkBW>Selx(*>|p4uqfAn0;{yYR-}2H4aRzlM=2|t2jsMN`bPCM{@oJYs!Hv<6;ozh2U%4x79fCU>bFZq5jx4R08Z~)qOmIR$Tp3adgLymnj$13ImDvoa|$dfSo}h=Ek%0EMtcvP+@TN@Dg-|LEAlM)=?NK5J(Y^3scn{#sLihs4<w#ZvVO+nAb)x!BTb&L|UECd%{7yp`Bad5V#G!dH&oTRfCcoOb{HqEp=_Nz4xmO6~@N+*edG05I)^))G!q@C&${N{cliz!y`LvA!ibqez33Ob=u$SZ5ECOV=c@w)xr89q9tpvwher(^RTwIit?~(#B<G6YxR?=M69G;d#zd1)iByAh8Nh)a`-&?1e-Dn(VGG{$L;4{q?!y-u*7X^S4l)j0WwY}?3@(e)VB7}Zv@xxlkt|^2GUsbY`C<kodUMri>blnb+D*Xd&w^K*wp$}A7!fjYk@K<MX9nL%U6_EY6cd{@QPK)w4Cz+=8bA?9k^V(ZAR$nRLg!e8$8Zu>zXssIHcnK3TOd+$Cv_>#y&L;x-0~#@P!f(6_uUnRZ(IyV5YVxvxzErW-k{4bfv<U#nYL`8rNYBi>QldK3O$CA<IIQP5(yTyW&(I|1=-qLIv5T8Msm4S)kJ>p-YE?!!MmDs%9#m?iN;HBpMzim^!$dz>>aCwhir@F;Rd4>&L$~FaS(2m(4SO@(v2&;-UR`C3d+~l5pOApx3<;F#J(2xc6%;E<UHdZqAzkN<EE3=a*0rw1-~yE1qd!PKt;ao;57>OxP7#)8W#0`1!!b5WvuyH^c9~=NT$$Z)HKn^SmkhYU(vN&)6yPr^D&nkHPOKKv6c5PIQ{7a$z$6QA9+=4*s^-x1G7zl4F3a@J<FIx0dF)@UMYN$cZ~kCqfoqbr<z23L=Q%-u63K{TzVJC&{>pTqT>hzx-m#4*(vj+Y?m{!>NXWPn9|*IoJ1?<Gw&MUA9g<;N*OZy9frqlfyOVeMOiwCMeI~4|zgaN(RQwdJRe!!RLraWMtEaq@#IK_e<N`6Pdh`(hYR?36rBFF-!1v8qG<bN?nVUo1M~weiCQ!_1G#tI6fSlL!Ci3cFE-)rYl;Hd@OaL6}6&NJLc!@UB%5J_yF)e53M+GvPuBwY(h5HKu@%01VU>iTAYBV<eMs1H|jkL;qoDCZueb03+ie=FD|ngg&-i=CL$1a9{?4XWuaU+Jo0jBj0pxK^Or6VY^Rz#y|Ybpo*J<)dT8rH`s48-7U(x(KYguzEWWrd3~P^$>BW-}-7E|)ChkjWbH22Fq3T4P4KjKEme17Bj2cqlU)4CtKzX8ZMScW0BT5$^q0p58vfKTn4XZO_TI1y2_5;dRBPT#}t1@1F$V2cx69mm%>_{c$-w+@|lujQgLiotOz0xFxP7~8*6#Ooe&>^L-E~;4tP*-9So6S*5zV}sCG8SWe9C%)hO0|RqUibXCK2I?jyH$4iLL|GJe*m3&P91E=LozhsK}~A0_QiNDfoKuzUu-5&uve5JBU=hwL?hrP-4HHqiCpazBQW3@t}Lb5o1>hj(%M~HM`bF^)65N`y_x|jgp%MmJ~c`wKzExp;Vo_{&6bXEY(juzDVFYUx0&y#2U{!$D=!y>w*o_gx8LbtvU|mxAX$1y2oefd3{=o+CFL^UO^DMZ;N)aMA#9j{zV4%;-#IveAwTQIQ&OaoFp(3!eQ7Y4`^gFG&XLZCD1ICV;SC4ALMVQew?CGrB4jEc0woO}W%~F4P=*Z;(xOvC`ni<)S4dry!$&isHa5>T$Gloj#igV%T8xl`lV!6pwwF%ldf<H;)+h6Mr5<cr5j%+-nZ!&tHodt7j#if2HrTGD*au=eTsl}aJx%gt;YYj&!-jH7K!E0?3S<AS4sz-N*-noYBLvFmi$5`-r{j>WUZ)cbxazgc4L33gRs4f#E49Y)9-klP;+iwKS!b^8$M87UZ>;Km&lwH88_d$lnDBq~;)nP=P(0MR$&l_&_VHKPSXGe18YPi=^0u<F9jRrXg&#VV9^QdPN%ALy)>GQ|E!>Q#Wt{lABeMb(1Y$dnsXtfSNvPc<A3kAbu3N<rXlMD!UUxEIVHub->(K^FT}B4(mrYE#oIC#7POsO&`QMRjn+%i#MgQz1T(HEBxw{P^)Q%nL?_)C&#7E%({=}6<#Xba`CG2P^NK0hk_$^L?oKBMXfAQ*;P7!YwCS2@d0v9>gOeV{vlNx*)wwLK9);$^0L!RUvE<VEoD~wHGXac+p4Bu5K2x3FwOwV}$JqF<<@4WqKhGP)g{STtYBWuZFS!enn16n`&+7Fd{w%6t?carsijzQ?%mAFj-Qx@WBZRvq3DQR{tO6EsmA4W~mo=J1?yw-agB+;4$48!S{r+d(W<Kevj?5{HLJzNpUVyHOf1xu!!j7e8|a@IETn?F`^y5L8<`oEQSJiV3SxvuPJ(g2r}vKdzzU!*0)dwG~HnWH|)DQ)L{c7nZGL1atATipQO()7hp`o#qU0ecy(Zt)!iLZpDp67mP)?`wEJpGSlp8~23_(^xOVrypvs`~?6qws{^+yMVA*0jLUxh!`+Dse)q^nn+@gOZ9Vt4kB2!L9d%oa89wi1c#0g|E`So<V1#i!~MVxJ9;Ki7_kN~BL;t%MV{dOkqk)o@U10?M8u9QcWa8-kq>U5a2*e7GW@2pMfu56s&ysAHW6?FCvf+OlecjsJqCBe?P9$pjAj`<m%GLWnKsmd(4ytF3))dBiaY(EX;U<@^xA+#+*w72JLAykMTLjE9WaTCK^CIhwU}4JgF^reg13ay)xzDSe#c4<-x9CS9mz$Ftb#rR?wLv@BD9-a;OcxyJ)Zh6Nk1Z4xxmpD7vNM?_Pz3yKN7E!(y}psLoUf$Agyf@?rGLYgQRFw-HJ8Fq8(bB+(obKqs1O25auqd$5$f-m|a#Lk`gktv@Q#hwD-LMlmwF6=~?9CfyALe>uc)L8L8>ZNs&Q7pu;TyGpS!}t;tkpd$_tib7vbk))}9H-&9sp)lebBMi;5IOh367Y`W5s0}f?hI}qaOytbzk_NiRcKhzz>x1W<)w3pIFB#X$I^5Wvd5)U-Ik2+TI<>)3B=a;={NJ7BF(E^IfehaCnK#RV`uC~m<dD5QhX>AKI0n>Z0-Zwc2&;{#&1L4r>m8z-Q7ofHAf^4N`54C?vzILPQZYEO$3ao0u!NwQ)!+>mo4Q_AFbpXW^;6BM1g7I4pd5XjlRQ2I4RYRD$LV7w8axER{{U8RrxniMafFENQI<OB#3+`eD{Xs}I1rm;yQFc)F9#4iK#WX&?;Gj8x4l7e5_9(1<&4e_j`$Rn#iVQ)ie*x3o5<1RBu58x8+?`bQ;m<^Q&vfImWW?b|H$va)`tFHAqv9H3TWhm9Z}?wpoY7<GbQ6JLnU~Q=5XJI0IcTCM_=I@KQQBcXq2c5sB!^P8U>t!Irj3UxnN;)Q`k{Zc5Y_p&iV@(o>8+GuBU#a+>_kt=e=+H`_StN;a2~E5wSZ%V+tkQ_2{W-!`4G|oWGKz~XIkRVvS`s<0h$?BWbfNDtZO^Wkx&6;1iYhyKeNRQPhfFm)XyvwFeT;h>oLWq1PkQCyTv;v;H5PK{$d{AI_N%od~0f2G~UFu8>o+yBY+rhe{+EMYlzW1H|k%_8RwR8rFScB0pZ(cgQzxl4*``M!H>=l;|xQ%QoVr8=Uy0+ht0&Pzha0=;|t;Q<>6$*RSXL;sA0l6u#nwajw0+q_3|J}nH`YN7f|n?#t_T#2hVXtr|Fp!qeWz0kUcM}s&0?wz)z0$=9C~8M9Yc9BmvnJH}Lv<ST3m>a{{pv#;s{&5{?koKySM?x942VwkezNkmJ!wI3(r(IGh}aJ<LXmGVLbjOM&Hi(GavIg5o5?P@MCuUz)J^$wKvs;bIOr2oL;2Q{uOnHdEpRH@kdAH-zs{!aJ-c2~t=RjyC${7Y94XouE>ud5LyK9ciZ#&@#)?`dK+v7>gzzj)q_D^R<5xKQ;rWPU&G3v0_qO4+KHB#~gseYXQC$$%Sg6;_C8^i5r=VgTeNP3`MSqSu*dqVon8!^_!HmN*OH3C3D!R0OEMMVmR@G8O)SxMvN#jV#Fl2ot=yd-KdL{r=;9e<e7U#Dmj}%gT@Nnl!9OKYuM;RhJkAeyacv{Qmg9w8q_gxqx4CQy0Deflwwn^WmRiRPSl*LV4A*19+d~t-2>WAF$H)y3<^i;JuPGB*sKC(QZZsCv(^?eeQhCASl7S12=$cQG<E~|;6fF0(WSv5^cIHJ;Km7Q!3TrmQhEfG+J#`Mg4SF^lGvTkxNZR9PxJKGW(X?Et}Hw4#|B~r4fb+}{;5Z4F<y|I07q>miBp+0OT6zPJyBE$bZ7(z?+*N4FccD9Av*EBd?e)grjUoPpN0ndNRU^-3wA<gxhfwlX43TzMJ>c$eFvV*=(;<)0ABvX0@Qo}5>GK8AkjAPaOc_HKW>)7pEwrs?vkN=%fldYSiOW20LKA<o7SjTV+m|I|HmwLXFG4hm}bwYS&9;{F;!`owrP#-meli6>_^szsth!Qq{#hqir_gAu=gJQo#Oqu^fAm<_4ncWKTDJR$<7}{mgl4RUh{OzmH`p|`PZD#!Nw*C^p-|L5!^8$kNzCx3;l@2I%@#^|N67L>lB~T1$Yyk?HrTsf0y2S?^iZ#vQc1s*{mO~07lOZASvol5GQGg>JBFmg|w^#o^8fMKoGznVgn+9KpYPU!z7CI=mW6{6EDAJR~fFG?oya>WrZ?vx-9So|8@?KOvi)R$$XkeYy3KB5|72nFc4^gqb&lWl6>B379hy+!?CRX#&KKpvz=L1V|;W=GLQxDhbyGGoV~`GSU+xq)}m&O<;YqRH_aNGg}{R0omoJp^93~zfRCp6#DvjXJ<s8#hyOX(;5%chKW{E=g{^eGSVTthRSuDCvsL{(IZ-;nZ^|;TF!pl2kbJ^;#$O~+{OMCKghMMr5EuJA;}ha`WT?)t{Zq9vMeDUd3^u6w6V(31B3*f@EN-u_=aku7r#umkD*@CgrN4tM&FfwpJx^*zBTm8}aMtT?b#+=!X(fl6LV^2Sy@gCbIJtie(EE&dAAad-CTE}jv#m1h8X$mzfWdv>fn|*>+3BoNUoO{*$nPZqMEZqC<<<dBIo?dZ?sOn8R1yQHFMLg;4emq=N0sEBFP0n`IlkxQr#3((!05<PF`)4*;qW~HrEVF%nME>TW~Llr%vob~CIe#HVRb(%XsGhvZedjaSEiDpCsIMvC=Ih*9091n<#T&-59a~+P+kF?TDlMv-XejZ_mlNNKuZ}bi?o(#RCw+eBk%=<#1a-t$lPe5>C+%2X~AR;@CD)vNBf16NyCUgwY+g9HR^E`pYh+-f^vkHQLMzDOFE{&UU~}ehCfSOUhl8tGfz3L8m#~#w6J-RmOS*tmnak|A&fbIT6wg-L_bhfCFyOFC;J+=h~W9Zu{njh+^^Np&IJc_@g<a?*2k-{dAq~!`NI`tBU69L9VC7AfB~UgRQMh%6nzgDYjYIR-zbN+UmOQeF#mFgL;fwX+z{D@$?<>LdzJx7R?o47VQLV_S@v$=Wutdq)~St2UQKrE!+e@CQVG@vM3+*L558)*5`+0d*-g0T)%eyKT!UBqn77(yWcGACXG8d|uy_Bm#G8Jg!E`QoY9bx=j0>BQo@&bTv>C0oXj&;6A;r{{A9I2iR4D`71Zu((eBwmB$r4#`=ua6no&O3!5Fw|a3C69+0Wu!}dS0XF->+(fiyvmAN3UR%cQF<ln9&&{$~bZ>m6#N)==DW((Bco-=VGFpZJXBl6xdH`E7!W~4k|ldaja5NVPrF~8DQiiju4?wXCdOi94G|p0NYx-oV3BL|IpJ3{baz#Pm?8yh+sD^LaSzh0yE+(M?1o>y0D6fG}nlVvLmpD>%1k+_RNc(tP&;FVCI7iCB!*21S@HmTfi?W&P8>^j6z)_YmhiM?!>>uOknH+aq%x?MN{71=lA_WVTBE}Gh9W}G#WY~DK|VVt-09-7SV<+aR@j;nUgYDyAjAw8Hsqxn<xb(5#P?6krQs!2B%vL0D^EA;s$SxFk)1%Gr&7!-{l0>=vQxfMcPPK60@#@GT_U$o?->2vcnkltEPuGRJu@FJh1jP0%cKS_L0}n<|kL{zh6SuDy7*?AXVC?pn}Nn5+Old5#rC1FSXp+X@Jg+<TV*j=)vNMg(<Xok0oP+X0j3DiC&gWkj)uv-BQMhn@@yxg;6iIW;K}aU$H`D;pM_@+xP=DunyLibAtn$-i4s-olMw(5>!mPF}Z=blIqfP5qOmy`ZRLuzb(wB9TYymr|Ia1N`^Cd;peCkp@l&BsNxVPLSL5F3d&b7qR`|Kah*`G6?e=maiK)&11G80rMwpJVHB13O;Y>odkkPFq)YV%yK)@VjLZ-&6OG$*(+lI0zOHUYb%KcBrQItYjCxxGDZd`Ssgez}6!ZdwVu5^yUL`-Gub%)#&n73Pn?!SPRp+`%sA$}SwQ1&FcmBsVq=ltpJ-%}uRU97)+JdFU%XseUVLKTqd~KzYYe1LrXu9}M|1=d4rqkqRq44WK2j3FglXYYvY&D_KRH?uRPH!Wg==kezOeU~EE+VT!YkR?0m>(Ng2%IGm4V}lskl@ials5VrcyFLZ25*Cs=hoP?3-*wv@IA2I50zsj-Nhuh+*oL=l)@lq#&Dd0s1{u>C9Iq@!*9S9!sB=*HB<kAKcTVn)I!a)6~lJy7-a4owUX?+Rn2-;0}^{Dh<A13<~28*592wam>6`TgO=?-$K3#&uS&}kKni%))h1sfp30jq(zIj^x{~i&l+=LP&(;z@!lFNoA5L*d9FQa>AW1hKe_#0)uHk}W*1`>{HJs2CS@j@C7YTlbkNe<B>N!z~e~<XFpTXdzq+tgzO$FqtmI@AKwDt$2a%IJ?3{|5`qbf|}`N3)1JjkkHGo0t0^=y%0Ey8oQU`l*^58N3I)*yX6srlL86q+f?Zq$DaczQUkjk%z0_@xvnyj|hrhYhwly;MbD>foqtg{0#2H?lQwqxD&aS8Y4J0!3R;EP=;&mecK5@Y$k7&%Lj{hwc8fm_=#^y1}5hv;iveUk~COTf1?pu8PQHZQP9OVa)wp$sqT|`}X@u?FZtdApfI_PmmE@AjmqC+;A@>XX+9m<&FX7@TGU`4VsTnHuTP$T`HI3@g?b?Q`$v=qv(DAC#6yuZ}c+jcb^-><2NYNOCztdGZ<rUVaUm9_!l&>hT(=I7=Cwd-j9WkDYhVitH?h_O+^Pi9y4RM78O;gg_pIKH3_5)as}2Ys=G2vV4<DiV%?ClXw7@oRg`EDdtqv;N;DQi_t5sy;y95P7T1huDA>lQ1!DIfJx^&|L{*X5laJ_{5h;yXtbNHe{9dW50bb5{Qm@bPRCv!!bHxY(c@zxjZHsNb$iy$gcO`hB6FN*9Ffom}=nxy*3T(NLLt}QuG~|qkh#Kxl)0K4wvn|9drk4_=TU`x4!!!^uGr3i|NB7Vaq#R8x#AjIJ!0egthn0e<hc;x=wwkrOAVK+%KN`#!lhIT#kZ5tjoQA$^$xRdv`JD;Gt#i&DLfr8yV&NtSdPr%S5lw-gQIi5W{`;o{<8#SCou<Bia(7IBe@TBc_5D1vZ7u~<e_(a%?;xS7FK4Eb@O&mXR||}%W($xsW|G$?f+}AE3aA#Fd2UWFFju#fG`G2y6S8t{t2?ay36Z_!Tl}GmQz3Jl9r71Aik?R;-JI-a%5C-f3!}Qd8{K0QR;vg1ZzNS01WQj;!mhE=YLj|Y>C1TE3uuR}^7_MutQ{uMJDeGTbi|vz8JG8YuJ@$xz1@}=BWg*4?73WLV?zY%Q$L#fFv3aw=iTu#<VRdZcQ)J<cxqOR!dpy_L6H|TQ)G!Xsz40vrpEotv?H|PuQONZd58=}$}?%9Ei<iT;yuY=+oaQ-;k&+vp`jvnS1`2D&yz@<58j+p`ES8|YB;$-O4CHgi38NF4;Hxn1`%9Ft?Kh0^_|_<RZRO5vG)V=0(KrQvjT}ND~yy84vS-c7|F$xSCtxRSbuyG2XrXZ7UbQ?Rc!Prj+Ofijfk=g{S<qMd7<B)Ii2~ICQai4Y_mpkS~Krwp<E;jFz7}w+@<Y`)vq!(egeZMem@U^=`L>VtUHrDNbDplw(|Wg2S)xNW|`I+^m9$onmlSp|BQ>@Hn#ewzB50F;?_jbJi)z^@sxsvuo-Vu8$_A}OM^y>Ul1=vc*`8MA*Q;ekS(%bAaQ??b?vEGSHVAh{B;4)n2x#4VzK%l%XMbYr9(FQjM+5?{0!m#D2Wg$ju9smq$DfZ1j89lvQ0;d(S&IT%rx41?T5|z)fu}M8d88e(I_f93RS13x%f=Rq{2e_ULYaL5BO<smE~nVM-qv^M*+D7{FMpM|76OcdV(8?hQ!cq1JbE<s(Qg&l<_IzcG?qzVf45=ECz%6HJ8Srf$~D7G8C<wh0QL@p^*cH-2tn=b8E*CMYGcJxK}Gfl%Tb<<W?+DZwzLi9MC;4<lhqc>zYH}Da3x=s(1c22jS|Z89Mwi;(qffigEKN<<m@YZ@l345?Di$8f>*LgOA$gV*(=aZBLZ}bYJJepywnGB$usEntUL%LMO`{?F=E$Qhomb9rw`fJu2pygFPK5sOCdg13_#9>{)ytwm^ETJVw0F-d$b?l~4N<i$RFe3*D1oS$$B9q&dZyz9m{J9j#{zGC=#a+i7C2?A#kMw;DM|IzevdoTdVqxJYamPP-0oh_A1?rdbH_hJT}7K1xD6t@bW;%j9f<xY#${2yN7l%D(krh$y*@RRUkr7fOr>4*EhBIX;wXu2#TU7Hu3Dzmh!m2{E{4CgE!!*XgCctPezpgQVjiVfXaSLvbE7l4%HpC4<IC)>MCD<PtMD#QZ2cf!*(SDuGnXW2y%gug<1qnCm_fOA>)_n6y1e9RZlgfE^_b0x(AtkJ7|V&nM`Av<5Vd0t8JCh}?^EmT0_@ubiJySa*~>;L~re?der#PsIN2>cqxlVpg3})&UWrM6cpgUN7)?n&bV;0IQK}F5+csJgXW>z4W!W{1aft$T+yzCvG;dD;-YPdn(wL-?1eYJ{2*<?Ht7duW6x#oK+*s7V5<9P;$sB!22fkBXLKFjy*R&FC3m~F<h0vJ9iwauDh@FO?UCvfueEW>(f9lF9fA)qj&Ffd{4;~Mn$_<9w%uZ?Low*+Q>8hX_`d=HcO|{opCfAtzY&^9hN@&JQ}aNa|$N9%Q{>e!3>dqLRi+KSBdwTz9Bx@(P>%{q7xs`y}2*Upe9{z(m^E27X(-cUO0gYL~Cz8N{z5${d6^xNn~jcz-<a>l^gk<sLzZhj&~&we&Iq{J?!UtJsBhI_4wAV5c3azFF|*O(Rg5Ea*Pa%BYOq;76U{e=YH#0vq~H}fp2(-l|&~!NisXI;LQg>(#tEdSvvhROUjX{?#A#jvt8Ey>C$ho{!t*sD0n`a>()r2A>fjDIB?b5x*eANe}ZM6#9Ow>=oPZ#9RqtSq%X<F(Ic>IGLiv3q|B6~$Y@g|XKe__1STYi)z0J|QEdPUXCx5`&r&O2?1@N`Sk~+{1S%GFF+C7#h}r-}0PgMzR@_a1D%u|VVD$_ALRHt|57vs-Fbpp|yZQcaGefHdG`_pLd#B`=BoWF#lNbO1KmZ^P1N#CK1E1+H`F^5KcSp0?Jhc#7T(!{EiQ|1rEiU`~6%(HGiBCz(kFxpe3Kg5lWHQploOdQaM?0NPH&xXJ_YFh`X1TMlVk~SKGpcRWTsL(i#b+qngoy3NM#^L&g>NhrkV5+2?Z{%8ocZd9C9mHvLd}7bIEm~v8&(L>=m42}UpWz_gYv$$I|oR7UH~=p`E2NG{^!txVWgEy!VnJ-B3!@#5C%YKa6Je`*Rn&;wS2DOdp{$UE)$ZGI&?A4Cmo$oLU%gl$9Kvz(kP{L2zx$&0O5Qp<CN|5slzzq)7d|rlky*gE`EglE=~ujd)be=2Y=H4HzlMU-}j{QNh;sH_?r5QQTjWFa?<D1rSn)M3t#nPCumq|mH*0m*i|KuhqLY4RE!A{)uM4))YT$`9R_&75R}P76v+s~D5WjJr+!oj_*@ODWPF^s$%9YwtX(-6@4#SqE{8^e%9sop%^vFWX>R5YuqdFrk8#;!oWx@=9FopoHk^?1yXa4!o9!J-kFI%8SOuA^Rx;)mRtVclRSm|4nWyBz02f3AF2Dc@Ou)m1K&%`qLw;4m&(Qr35Wz!&1BehaPt!E<<WXDn5~fJ_4`3J3Fb;Fw`dJDa>7#l^T22NNBsMfb{g|Q<<r>vmnJcWn|JIgyuH~t+@T*GU@aBUJ?Ow@^4es`bL=yHr&xf7wp(TOy->14|k|^_mypA`9ZfAsa-#zyrW7%^Frs+Mkc&o-F3y0Ew*Q(Kw%HUq7QQdQfEQ=Y>U%dnODm~|YQ5|%d@Kqq`Q-MA*0|J4TE6g2<{f|&@_Ym-;)5hno6VM@|dk_r5!Nidi5wLKv4}yI!8p=a~0);4JK|cP7`IhE6*R!33aCbwh?Q~(@X~MvPO5}oo4wSkGq&PqtoxCU!i9=5u=sUb~&;LCciI?mbdDpw6{#}tO++`|UaFHl+mjk^Z#X)wG=)a6P7KmvnPy}~)ARJj73goFB%Oo4xt!rf$KphtttLsrc>H`Q65D+Fvc+?PAR7eCGOhW@w2z}el*m9#+Ko^z_4f5geCN=o=Pq&_eaJt^LMBP-BkX@2yt6Jtydvh3}Yfhb^g?bQ!C{M*|2V;DEJo7o^smesx5Bp!(1>=HIKNnt$DUuId2a|bvnEtT0lD<tiqi?i13Ne4UPEh=_8y5tJ@tM<h{GH%-!t(|Xb_=w-MgQzmzMBxrUa4;Egn!5*o3U3LNdNMh#k~7oUU45^xB!5}g^&k-m_i`zNGpc5TI@e*qh1)Zdb{x%`>Jb|c+SZo_+Bw|kKy~ZYC_mNAPX&u*^#1s4Q|Q*6#X<9vfDfzMZwjR34t;wD(B0x<!E?fuL<5T1$2<U>S49BPFnaXcCu9!h{I8_bKdFA;rM+#VV`X?eHz%BDZ)-14vu&+)-C3S%EV@Png7AYJUe-$b)JY;@pNoqRVg^a+0$v`=)<|P$*8VQZIy2m^G1y>YS+fZ<YDrlvWBz)WmF1_<f_*4)P_g#E)Xc9GBi)<Bg7V#Zg5Vw@-Tngmlylv=Q9>I${Ls4{bUSgf>LuoW(ra*&umn5hK7viA!L`I*8*$+BqpNTI+f@nb=4HsV%5S4p-;6(L^OpeQXqmAxDWw~$n?rbkugmg9$t18{Nwq!#oYYtN5aEE)<dk0#(;&vTxz{=Y?>w7mS&%WI#$NYP}JpTNw12cjj!tHW+r;DT96Ovf_UF8>Q;RBvwElA(QEBc=!70cdj*|)vK>MlE9kwB=O1@^i+cojG#b`uK038t(A14xP}QNBmEjI$S)j;tUb-1$Lx#6wx}>X4msiw_%6yc@LawNga$Z<Gh=47D2x8*f5I(+U=&%va@7}jIx@xlbR=c(`d$cQR39-&m7=Ob;fgb&@{!ImCpPk31^d<kfCCj()%?LjC&{>oQU)tkG-)3{U!1j0P6UM5+m)^L%$J-Jl`_VzkH=MOzo`T}#o9-Ze#}lqoo<HHE(z#z{hFGls_EPqx&|$YoG6q8(^B&9R2`lpFQwnr|6YAQGF1okt?)DJ2c}e0mB~5`ePT<Ry?$L>y@`4W`^!P1Ku6a#|{(j%m(HJE#BBAthmknP>t~r_g^vNqu_;2F6`Ezi-*B*zi`kB+8yLMkMzS=cOB!hz`&|R==#zRxNE{WxPL4ANjQk`~xYRjb$fEO}zv=J~;OI)Roov@|UyUS`u-REXUJ-MmHs<k9z(VJS<95py(;dG0ZGv0;&vN`KD$(T`wR0}^-xne3D1*8XIKxniuS_4LPU@OM&u)wB3hQ)*0Dj-dzTUo8#Vpg@V*21A)qhQp8k^<5u>a7^W@(-K%)D|uG+t{G0eXkW%*{8hWowwgag>`v#qGDt95Pn@X7#Fi@U{9Z>3S$`a1@FaWnwCv1f`;9UiJ9AdC#r?1@ZHE+{Au_wd_KI(%{xKC0U?LeripzYl~FZht&9eXca1@|0P04NsuZnT4K%zetpd#PvZ=Seh263*N)k&Do14adRikR`#M7MgW32!bK-%RiaK~_cZfRT`@?LnFE|o(8b2u(rdD_*HD-_V7@UV7HW^qg{TP)TmYRNI>Dd(gNU4*E$NgDx!dHT%6;h2~wI6t<hD2V}yfmWef)xwnl506a^F$QBG^s{+`rL#dA?PJPCq%D$A6z^&n)sVU;qt-A@|7!dK)r~2*@6Ose*(Ko$-j5j8f;^8{W!?!>gN`Chs-#UCi|8s`OmJ(St{RKTSywBIwZSf3xiAQ`oB~;BbB=5r3pG?NtcE3h<Ej%J12oO6OZ)NYfCQWrkysBNkrI&b@CHys8Uf2b6f5v!@#==+-U0*x64go$(fv2X*Vu@a5NbY#YMaJp!`eneqBxe&vWZ$FrqN89$^eSk&}^)_=}17xa|gxpGE|ysSqzfuwg^sOJ?(;MS8J9H%%~aCEyMV9yU>1L_|?nD!$edWMUgN~ABO=h%+ZAPl?z*HF|bPH(AWKgPeKD-Li^RG!eY)JMEMY6^^5T>P%Ga;Le*+eZap}NHZFXO8%l~@ny`8b1Mk9Ls2Ccg$Tca~QtFz=(*Tfg&-CnG-`)}4f9E_Nk4L&lG^lk{{aC7lsonqXR=GDNd3d9%3yZdP!D%7bI?T>4BIoKw22&Ht#;o}5VTDD9+NnvqJvK;livnjf3K;l)M){s?KZZ=j)Twu<-S%psTNS9ts9gqm<B68Hil~ihnFWhls{%y}4bLdcsg7^2T1{2$n+>*i`PwojD=O28mZIMJ=3I12zj;uaY5|H>5wt1?<3n09^`V+(t*w>i6T@PaYupH<B{5JKYVFJFqrq?$gWyszy0h9XtEy&$_3Ey(I#L)?gSF4v_%JXoRJ#p>Sshj5*+6_Y;^qBJ@TgMT8Y(qf5aSN+4{86Ssu*aqX%8Y;A}lx@EI1t6`#X$}A)##UvAIk9d#ewV12)@{@&LADL4!4u@t)$|>Hf9PbYR>mIY#MGbeSc^=}xC^U{r(Z_2XlU?v_Ccy-CutOB+d%BzZhh=A(X8sYV(wg+iI|qxUTJvsH?>b(7w3U3;e#l-92`=O>adg5MQ%i`neDN;QaTrB#@{LaEaG04lS%Sf#uBLDzP2{8st)Qaib@fdi?d_DYKmv#I!W2(D%IY$`}h13|-T)G<n}LNo!jrB!+(ySdgn@yVDpXl}E4km0~Fph>_yXd)C!rD);+@^ys*B>3J#X;FlMAR&XJ5}8PNHyCxJVyk^B^3Y|Y8Z-@Kn8IM9c3Ji+(~x<n56okUyg_fsFbh|gi(7TJ%F)W7`<L`p&uFNQ?V!MMVNpYlKG?B8wv*4fIXN8s?V3^-U4+oxDeq(dq|9~*{XvPFuHTHj<QtXHM|(0~zt4aAk#bGRqckNlAB`X1gR^OTKl>?^&^a&4BsT0zGFwirH+ir**<?iGzNvignzJ9JxI6fiEtyR(`6P@lf40~Y2j9WSMJbmgO38%Ee>!7(>;@r4@?3;;esucrO=fI&l*pr(1C1S9zQ+gWyZ7xM`D@aN<Z}4QYs%H|Jq@pws6?2#tq}kK006U402~|}N#x;RG!~_49O=;qBtl5iNsdLz!iAVDg+&m{IOB*jiVPG8fnYQM0N-X9+woGE4jQmXD*_I*Rt%@dSOjEe|0aTK)d?4q)t83i*g4#s+x$UO!}mgRWv+2LtEtm|+@K`f6p*2}F;f#mr)_-bP3p;+9a^JcJG48H+9ESudo$_Nvp3O@(&^bH;VXMssOw`K*$&5keTw)5edS)yQJipR_Mk|xWk*POvuEX1b-a@R^p|FT$C=K*o~u&z_=HOol>4cmdltU@S@WC?jzLZam!t;B*SVg*1KS9?sAY9hlU$}1mfg$WYIwS%%jr-jb?W?0`3~JUi<b5KkjqH4@RW0j;MP>pbJm-tjhN`idYVd8s7XeB5=mzKfT4XR0Ry{fEy{LXx)UW)S5)lcv<sct2?q{ah?*rNGVEXqXyCFumZGI;J5(Iw*b&fXmM#x{zBvL9^H`y~i;w8fAAUIhK|w1<nXSxCYybLDskW}l%JvyX+pVM$shKj4(Z$m+?FwD6p$7%&I^f3M*}yHvc9K80wQ4^<&B8Vh4-!S|%LKneg%+k9EBQ_v*4X~zO!xj3LDqF}cuwlH95bK9tc3UgdeXCn4t^4-+ONjHb$SGvSg^}1*5NetFg_y4=Y%EYk~@*$AZ@?Z*)-)5V2XAri=t1DpP3@ff-9GHxS$1Zjq#Cz6-oNTl_l1BoG1{0J}7&@4v%q(Q_cFh?dQhlpJ!+0{q0=K>L8gO<hnv#I>q}qn3cEE1l?FgF{i*qnRw97j&;y)2caKlEkf{qmtVV{PJ3KtwL)v#C$|UBAHEGEf0L>=(XGP&;x1M~NaI#Sc-ZNBh(jS%i9qwrfi~tLijOyHSPE{37EAKmz4)P<?G@O#Wp{QPN->@UMDZ?ovS0ZR6To39Cu9e<Ic}JpcvK>O>gYkZ3u#YK_-p1Xs0XjZB%B8LvdHV&fEbpyalu9)*g!prm{5X!4o$NhDSa*rpVHhkYy^o&MElgnb=PMvf@9^XR<q&{pILeztXff12*>WLlZJKuS#jmav56c)NpiaaFdQEcM$#aEP_+U1YuIBp<*2>!A7H3-R--DzX4~veJcLGsx3^9%4mB_t0S1b3+5xO1YH+~BIuKe?o1nDYHO+C~y2t52xW|xz;G;WEbW0i>@n@X3#-A)u>&YejK2i#_{4IYtXi;ghwQ>Yhcm5O<xUuaaga%m%izWh(erWS);fyh^P<8;<vo*Q3rjCZgl+gt5Up)q`fj^}0OKK5dnY15MSJEZE!e?A!5RgEOGXSoUS~h4Mff8SIypPM!jA3fEqX(NO!mZa~&fH$^E4J5tHPC0e)v=CLlG!r3$)RGv2yE4w6Ac$WG5X8?v4PjW4<_UPd_xd@&%dq63lJp}wB^XSHxT*H_TS70`trR*Gyq6auMiyHm?S-|MGl@ih6bUgp!kk5yrlaG7OxiioY_GCXelP+A@qXI*t^EW1?dHkQ?*M|6s+vE!szU+<LHVAG|c~H!k$@K)wJ>E(L4$?F^=W(J`QPN_f1_Pb4;r&N+CWo^eHb|d!A4-u$9wGFV)>b+2$Dc1hu^5VlpH#izLkF07OWY95EJpj{ZyvNyg)o)a*fIx)TK~1iN=ntwB1^uF9OaC<6ZRUbst)S@E5KVV;TiV4)<2`gweLJVa1FM+_H5Y-j{l6?b9wJx^T5qZV!jUc`mOfpr5NS{>VZNJUc{woZ!WU0(B60~J9#y@95$?`#Ui#+b~~nx$4WCo`|R<#x_^h2tQe-%R@wzV{4z_5IvC&!Kq&BlaGc6yv`5)4#FWY?1^mg$ZADOO9sM%%VA`G|pTian2ZR<HX%y%o)n)x|6y%l$A+w${wSf$SF)MUnp<NC}l#Qj9{JJ;(-GpSAVx?H^F7J5jkgFZ%Tl0Xb@vARV|%sZIt!~9iNRid6s!Y<+I$hTbh3j3x%Scw~3O91Glo~I4-M5zu4ev8N%Fq6T8LS()R%~{kXKDztjHh5R{<TOf_%Gk1~?92)VPD*;2-7D5i5qIZ8%(K36@Sop5T7o^`7bbs;)eQH}tuiyN@jhrU1JySZOfoFD!(gBnTIto|1ZUfnMdmu8bIRazTTdBS0uB(a%v_vrxiFj<kudJX81^B<QZfFd(lT$q8wVJW#NDow%_Xlh+~teNA588Mp%)jPtmK<S<mu4^?h)KDgyWs2aFt^3@v+(X{FxC|ilX`o_bqW05{m`czed_39u0<lb#fA4v@o8Zn^lYSTOn9FrqVA<Rs06B4EHVn3pSTG-|`hm|B7!qny7B2WC*Y5~bhOIMTDg%B1VW<Rc<W`}Rck4>zMJA7apA^@_^3#2_{3%+JSl2~YmK2IK(P!h_q6*L%0JCIZFiY?*WN|n>IGLskS;&~aMFUIL{`};kOl;2MO#qGjF9fV7+7z>p9uAm<aQM-)iH)583AS*MbH(=9Jv0yqVNH6KC)cB5Qw8@7-&_)O5t)xob{FAs%}p%^gtB0;KNrFtkJe`75z?15{is&$GqUHEc*CSi$spU7VOw&Y)%_A)wUE0sLPi%($N)Z~+~7bB{@2TcT|wqw%?i2qiwkYL)=#s_C!QE;{T&?^@q4)F*<w)+iawNOecdiwrzqYZP`O(vTiHdyAbJK9Q^Q<$`5Rr;$CIvrfF!IEXvMTdWfjaQ_ihEMZ3{^W^k)S!G@^OhFo)Y7VhuZJcrF_HDj5(-ihuK*y1kwFX1g*yHLOxjAFntmw6(K4f1PWUDXqipcBugyp^}FRksp{BDayah3NqPz4Kx~UvFO1$)PQ3NV|Zf0DosuAmPb)%baxea``=7=>5BYHF@Piml63;p$`w?+g`{zbwiM_nJEb89!QeXDDb|e+S5!`hBLnA93r72C0Wm4CRy(OT;b$E(n5IB52O|I*mV>!eM33&J%V9Y+rL4~P0_+Fgurt~~3<PMJ1(oOY2or3mC7LyK9y@C_5Y^mc0x<@f<Mc>^fL#%+5OojH-d&e|mC$dWCt&;vi)B=l<efr>OThQp)2?rn#dwDT^X0x7V4;D@*L%lB6K2aFF>Aq?Z1ANo8m2Y$lpKLjvD$|5BuwAg+y%Hr_pTywEw^kGso<=u!tU7%F{3n9eij&{_WYoBc7u9^HFpSah0EVWRP_4;OSSD9#KwtuIKQN7xeq3rjWD+|%?~NbD_BoiQwNx~T83tOouh3Wcy?o~Bi^cZ3mU+XL~}GjdWO;zT$lXKV9^FYlMBIF^2q`xK&lFz|4hMFF(H~0-II>vJ-OEHlPQuDqbYBpHhG(_tC0ge)<~(;8tDty2rX3-MVW?}yTP!$BUle_;{sG%I6!1l?1-sgndPK5Q1vk?EW~R1E&>-0xvr3qCwawN`v_i-dN%Pd1}fYHBCWb~kd%TSDMTzU5SpI>GM1WSQ`32%YI#63DI7X_jA$Di<2PQFtticG4ie7yA=ZY;L%ASGmuL=e#uVtoSem^#BH4%06(G%6lyUO?yE*udVj9YI>Fzp34=1IZfKOEe0a8Ua)D|>aid9MTru`mb(nqVFm12!8M%;M9?Y|z(A`hgB#48HhuY9TuhyE?_v}7v~4+aD)TuW4sXD%%sBK(g(7S(OGq`w@q@R<>3WDMlZxctYPp#>7LZXL3f>n0-IYgGNEGx#Q(qiO;+*Va`%|Mo(5ao4$n+Lk-*V1&VO+MeD&lZ>(-aVprB^AfEr2kw4EO7>oHNEfl<#4QdB=ggLycmFb1y}K`f@hZ-n>{Lj(w8ICOycLkwyI05VS6pC_f)q?0lV0r$(%9c=*d{nMqM|mmFbw22)cL+eo>GeN@qpzFY9*DAAxr&(&^x&ADb{95m}h(WynT6kU$nU8+n0XUowe>FBMjLAv@b1QNt5UK9f9g1_Aw7>j%MlvxU2;Di5Uid6=u**i8xDwM7b@*bz0bo1~lZT1RiLp$=V|m&D6ANdYAqb6ncpOop(sW+6etTWItI;E8|%@c|lZC^a-9bYKVxHOPuZJ7y6=_MVD@r^@dz6_kuW13gY;4*I}+@<-U@hV<WaL4?L$ME|JX<(=jlJSQgvidDWlpDn?huSFT<;bPHH_@|&vae5qy7D#--eZFD2&U32^8PyRWE0&4`4&i)Sczy^6Fjg3K1P|>z~7^ym?cvxIV5UNKeCF4(hv)Hg7di0eDAwDbFa8RJ4ia8YcA{9e(&y8XgVvp%pVKij;j*9o$G>J$6DxQ~t{#1PZiHdqVOjSneF_UVJ=qpEBCVh^pXmmz`=NA)ww%%HrMA?<jpT_7@LWefX>XO)=A1dgJk1Ph7_T5&4m2Qy;EMXboczFrW(n&L&q%S{7imof}?q9A|Pe-kkpbk-}E%}Vynqt;Y$wLY&*6s;{;Y@pu9)@4X!t(9UHnLm5G;tr{1I>`XsJb5r?9jd%6@}sZb{B8dF8b;ue5dZ|xWtKpkb}T`-6<bhE{S>*w?}ucVN3=L(s&-jS)WF?xIJv$_xQ)~W_lY!)pi1)cPT`F0q&b36<KX}oNz<vAKgMh88;5GSnq8b#<L3X055Q4^3ca20G;(n`)(7n-&WNO%Sgn=iB0_}QY6H%1Hg=h1Y^fnl8M9eAz>YfVe50UJQX(Jm2bq3M%S5cx>}pWACV#JBE1Du+2zzrQVPBugvWd4fk!DqVZotl(`d5KVs00C2$#%ISK$U=8(Ce}+G6y*=3d7trW1!$^h6J3B&Z6r+;M@M68;vS-_-1RGoU!x%Ec>nBd~12ly-+hl3`T3;5&3q<cbM=&<$ELxeMTElgX-yi79YQ<0|0a^|6FKvqPdR;@fI@z=g@yEdviHI}VWuK9U2&z-P;pU3P#E>RnM13HSGMVbI;hW!D)n;rph4FHI(+y1j~HT#!5@faMSqZ|ut_&b=7eR|=*DFm-6wW3KS7XcA`wla{O??Zdci84Gi+XI66t%rWeXFsy=;_Wb~V(fSiuNY*OHG{gnG;9E=F`xmABhcT|gr@W&t!HTLp&=D^ihyhiRuLAz@HfC?n%iDlr(_g+?J=mxn5!O{t#2MN@uS+ly5kOy+Z+9u23y>-5!^$Xb(l@Zt9%{YzIE`_RB2&Sy)xuY}PINv&?6tL@n9*p>WLAxeIEND6zWxN+BI+z(?IzR0lb+?BR{!(G`vJ>0&Fg$S#ly>?`IGHVM8#(TE(mY#20;VLaVUkbxsF+Ju+R({y9I4hV`h5%k&id1MKKQI&o}N(Z{}E3FU2Yc!IrC%rQ-A(#~hr>a<qTJTjW(ZmuZcWyK8$;0W8gW3?>_Y7m<9eJXeb|3YjhQnw$@$JzY8*g*~(ydLquLH5rN80}rBvZ+Q-v%WkOnmv!wgkFrv5dVc5+*-KYzj=uxaBXUH?uPbe25D&%d;1k8FXxxKhvyUP^mF{;?T?I!sxLKoemI5*Qacy$FR0SgoHZewmWWY#C_zl{!<3&et$f4+G^9y(b!0aza5~S5jwbs5Ifd^we`x=~<*&z7(0%CCn6>!7^EQ790ui>5t5MfzJL2z|D8wtW@iE-{fH;gY_qGoN0#O4Yj0q4iqCTT(Yf-S>yv7B|0d&kk$y*Sg97neg=u<(Pg5(LF3h=v)uXMyI+-7X)AH{i^+4K=Nk$@*j%fwv&Au;NJX)<$iE!38+vQoZ9>gDw^g>}m?)Lea*`^A7lM*?wBR?YHR7<z9Cx0gUS>VH!#E-1c=d6n4mvlrLCU(r&2inNnKWj!vGGcmP2BqX;z@Cd;yaUv_|If{URQ@Id^;+g^Az{)y*G`tkJDm4&66Zip|6@a9NnICkGO*8eQjno-CPih@?{t+>%t4L_XZHlc&%N+_mvzTnQc<EBw)C(gwFZOkB=YjP2U{nQ0=n?Wf<M%h-V1rn-9O~v%SaiaSHb@mJlcHpKQ`r_&ZzA1~?=deVO{@MTPl#%7v0ME}U%{e~_j(Xs2FBmLmY0;{>^zGuu%$ON28}qRybAD~rMq>xGsgswn=YjR@X&B|4D{&Gxd{enFirA)!%klb5ue!<-TsCcCeRD&0GsC3Ud@G5q5XRw*>r<<vBK$&I?t%OFja)R3a)abKDKq>hMUFF?baY7Vib`2DPzX%WP;evT)GxG5AteFVny_eof;{oU8$l$%um4nOErlX3;5jQXf&bE$)pmr(;oOrwrv;aMbT<i=#0@_jmg_117LXLOGv_2dnpJF)yn->&&AFd$(==@4HnfqJt1uA_Lw-`%2t}N<sJ5$Jl?BYx{znwZ#V)*3OUC9sS`uT5A+VT$0b7=3IzwSPv^PGII2(gw=~Zcy71E|*fnJ}j7ha7G%)vrl8FBBGcYw(NvgkiFc|}SDM7xzwG&#x8S+%_UUR7MD9<oxy2IOPhR^eHGa8)_iioRB=x1li^zwQp*#RR3Q{!1)6z(=kAqMis{BT{A$qiBFrF}SMg>?vaC@!AQA;69;AVuA8Q4F;tT?Ql&O&7}qP39<*{%gs$(<bV$LX~b@2=J85*!7Q0=e)b$Z5>KX&c<qSLk_kypDEYd;(*EaOHN~xBrX1-kkq{Y7aEX&(A~!T7_()UrJ}_*26`$cnIpA>Rvs=<C!Ad)Ht+}alU#4b7FdAi<QZ|d1qa|Q>g5`fvV<B85)y!Isj5;-=T!JX-F7NE(6<tWp0-W5Eq($8wf8*tekz)*55)82}|2CwYhu!29KU3j>20VWVxNnlFJhkT1zRk7qmZXgdr@I{}UxpAGj76p`kb4)Sbe{PbD}algU;Z%FBY*WVU#&0g6$&>PgY{RXGpIqww_AE$!2IUJa5rlEc6acptil-|zlTmm09q#%z}2$u;x%kh3&W$!O?7ge-z8ahEB-si_AYJ!!idViKg9mrV5Nu$!Tf+lAP?AtXJX(RNko7=ea@8t`;k@E4RY4#-43`s&Z%|*Ck|Z^qOGO}_rL(q`MlGAVj55ZP!CjCKuSJ$!srf<q)>}s#}wi0_lA-(_Z>&AL{ZyXhAPFeE^pt7Nt@-bi1K2$2lpB-<9hx8g-2??8~pt7Z$6wDmB9K)O*tsX#h8QoC?|e@pEs5Qm?VIS7Wup|$VR>f9iaX$eP2v#Fba1+!(dc``X6!FU;ln4UAV&f`brez(43fl&(%Bj3cL~%7pigSzscd<4rG%AC`A?gsA2AQ+Q&G=-J{G?%ba}v?fErS`K2sX9{i@H#gL3HFfsoyhOxwLs7o2@yEQg;^!MKOc)lZ&x_?hOu>ZsFzSYV-U%U?HH(Di~=(|}WOn7GetE^_79q4*(wQ&WW!$f9~J>eO?6gU3+ZB73N{X=Vg@7dTWv>8m<FQ5LRagkR{<<Vdf!1f+<c3+JxsYa)sPt(!)v^?=d4l%hP5jqQ1u~2-r`O7RqUgd7poK%Q~SCb-69{S=YeBs$X8@uyd`DgFghEWu0=6OVc0-Ux)T09<RC3j8>5=jWh0C2Gg?(;-IBdccx8$cx*8~vI?$_F33ef&>zA>pC`dCog0`8tEH){5LirZZi`q$zf8r5J%oYh{STAExTAEBQdGMfv}2f(1;LZFhCNqAF9>vW}@@jVDTLG@B^^!ZO+9i5mfWlmgG+rqkppDjM0Pf2c_Wo*}xpu4`Bw6-w3FPU&ns+M?=J3v)|)nY&J`CQ{H@&BMq3sXr_Y3p($gOjV2c$b@fFBWIA~9srN+iBJ&r<e~t&=O7<4SbI?+T&k%G`$a#y7x#lvP%bK5xZ`BzG8Z_s%?Gz@i*B&m9mghTaMTR*Gebg`OrB2_?|%U)XL&oXd>>NerD`-!sG9TM1K8Qt)yisbOSFV>NZ|MeihweOC15A>cJ28Fu;Ik{(>#$j>@7~<ro=rz9W#tRPoc)RO;QzqK0I7vqPuZu5=TO0cPi8bzsC~gB<rpuAxQ%f!#Mh^tQ#fqsLQCbZ_kf+i?^sj%0J`W60pv1%SRRHP11{vDbL>^K{$>E#{mO^7@)}{_yP#Dxd20X<|Ii`txzSFh;BoMn6o&bz&4QQ=z*f#tJXXFb0(j`k}dq2%|Y4>aNFq^Ak;Oq795VazScz$qTj<QMKeV~Or)&)@g-Y34mIS&qF)F&Dho<%34=MAYm?#0V*9Q!O~TGNh{*tTr!WRpMrmA*jOv+j9|AtS8e()u-{a<WwF#V!9<BIF5Xh$w9Yk$Hc|p@x6oYY|dw0Mn=}VD;1Nujf7Ik&5JDIPz{VpAB+(GKA`E}P>Q8c>ZYV>DhuyFiZ<_5p1$s?=yX!4j=j*k>^^GI7G^WNRR+2_!?wx6Q6?4SXcpfzdQ9bJwjdF=cuvfzG)z<9@plW$?la`rtKI0(|Q!}rO)4aSaPjW$2|NJnHxM?RZDQRE;=rB^3mjZ^sV3hBt}azkhw^XV(~5_n>tp7{g8W->yY?`#`9yXLOkrG{~=`cFFynwe5)%cdg>3k`rt1^s1)7HtNBu!gV;avt8er3zZ0l@GtvSIVp!dY$%KaV%Q^@VHF%L}*}IeSU*7Nyj~praJvSv6P>2e&wt$$+)Iqk%-lgvAaISB>_G)t>7Yc`N_H5v*eO|^t04c0{U#(4v+ovyovrTJ~JqeET{7EG8=|9@7X*aTgK<|%sEc@BWgZK;N!)m#Gh&tGLfckBSa{WZDpFuUe(uwTIDJe<<tiaL&SFEqFt?m7*fUmZhxvPu|kLVnT|7cas?afaUwB06ysEv=9kCeq4Wi;6b?#wqkGxboL|jNEztgi%Ov$6SE!>0vf_Pl0`6D?zuvbj3fN6Vl+Dy!KVcaaNFUHW2au6&S5V24+@i-^?touQ0QoG6ZDg;t?3{wCk>~z{YL6t)^HLh~!2OSB!zUQS#EyXa<P>UjC}iZ)u(O5OXXR0bk_eZhaUj&T(El9~t$-x0Sv~x5$nghmBn=mPCd}S`Tv35D*sce;nTrsX&U=GO?!F%lX&l2XDeuvN+t9#VCz=FF3@0n+tfahQJ#06-p%T{pc^UWwzP6#m)&Qvb2|&(5^SVBv#i9;l%76;ij6~CsqT<dT7zh<5(Ba#=W&grTEw-gr8u%~JsYfP(IdI9BS}Dlng5DQ7NDMX&+1Zn(EA8Le?;dohts5s%0KtotqWKHjdEF~()#uTCA3yuku><UgjBB@4p6mzywju4y%H0mwNr2}RLmO(asT01b*AVKnDRfM%2EuJtlJHoTtQIgkLVTm%r}a}TX+Cujb7^<0KGIRfBP1~(+UA~Q!8b<{UQl1NmLNih$S$?F^^qoss-e%(tzOix>uRz*J7{S9;|0Bsc>H1is^ZBdPle3;<ggIdLPU=YQ~0P^4qg5sNt}ZK>b_{^$h?E3qVB7x?~+9w(H6(&7poPtLT9HTr6-;C%P7*X^(tlE1PYOG6WHAn56GCx6z7A~aeNk^_p)T<{-yXs!2cwo_cyc&g@g7#LU^r)rAP+Du|SpO7X2XUrPRB24goELi2R%;fv9NnGlc^e0V^4i0GdQ>&LUgABKUO}C|?{&R5@>Zq&V=0zn{~zjtx!7Uz^gbtOn6bFdY_X0>xvV?@14MX5RSvZ}*92Ok>wu<#zLjVmMz+aTAw#)vS#7XE`ueUI)@nNmvN!=rd@a+tuI-;K7b7*fs%upVb2l1VY>QFWv=EGBs;Mt_Pd8W>;^4f310<aH9wJ7*vgq(<C=PqOMnlK8lOd*P~8)8ih9VnEM5mN02a0hfLX#am2u4-JW(dG*^dh)eJNDmRW&&k0MTOvw@dXKUx}wFgR30K|G}jG2>@T$x^Qo2n?9Sl3`2MO<Du;m)XyTZB}$2x!vAZ3*NoAs(B-?*dC2pNe!v|)LYmeU5)Q)BzSFxm>XAGFzwa%)hlY#=&@*lIxGWRCgUv`RJSP&;<>pm;%>lc$f)XcvRb}j%<?gws$Fv>wJlXLnmCSv5Hdu1%7Pt@wDD0`VWVuH3mjeK&^n2!>7&Y-8XGY-aHG^eywSd!<h@4y^o9O`<DNY4Ho#K|;`rpy#5kN)lxNGRV-gVJ^BOgrMG*u32!8=MTGA!UIGW9nC`&ymIf#{Mw}W14Oe3G~J#5>C(FCH?jF=IhCz}QW*P1oDsh@pZ6hQ``0cm!JX0XC0V`r3z{AJ}rhGT!HDK?_p!W5ze*@bqa62ePn1}ilvY_h3V4Jxc^A#AnXQ*ORvX3V3&OplUvsXXt(clQgy3UVs)k#&FcI#q)7$by)8r$n8atI_R(PJJ5Lt$8lJ)>gP(6y>%pil!_aOzZmVL4<dgh&tt@b(23P^iw9id6Pwk04#6f{Js<Qd;sQu#d`f$=KuvaomDi@$gYIq&5Ehi4G^AgtD3vK2#;>52GN5l4AD;Cu|x<Wv1~GhE1)vigUe*iK$rF>@4PNjqqS#|)y!0nyvKApA}a7a$#Xsem$)M@${CqX?9@8Rr=vu?OSlOpF1E~b;!uv33ks3Bu6(ttEu7IA`rqKG^()542$7y~OWn`y$!W6-@0%_qjpYb^HZM<m<!cW{Qd6#ellmEZ+%0?wK<`WF)}~3!O8|#dVXR(NMU9^kt6fuB`)<?-m=VR)e7WpbHaMLn8U^->ID5hCQeF>)VBDyU0I2<aESM2&-2iE`0yE_(UT!evfe$gfXrGxOCPa{w_c8ppUzuctZEc6KzN&;)rP`Q)o~wA<&KV)nCaT$@;I`bd|K{Qe(PCq`k8=E9figj-55K3dIbI%3iI@H-N{GD#j4~L1vL{Mn?M~0FrXH-VOSx}F(^dEI>xiApbf^zE7|np8w<Sv^KXUmCsZNO`#rE!*0|_eN@~kR=O9!01Sa?ODM@WDvZ?j-W4G_ONI8VP5n8IM+-5nqXu4^tKHFs`qKutt)V6m6|fnXfYRmo84Kf<)aIj<GTxw)3%=Dyc%y3@jtw^taW`WV<MEl3%Fdi?rfa}rm7QCn8}&81Ojs2o(}C<+(4nHUfNuzc>A*Xg_Nb{nK)*TkkjB6I{yX~pyf>p$(p$qd2_2MyZl=wulZ=J#Zic1d(WYvNKMr;U6cCj>NwhKi>eNMS72sxawi1{NNG2QFJ`gpX(&N!!d@BplCpr=+dxq&<4)C4;sTVR;sRPQ_IPRodI+Sz&@}_P$CyGUU~w0qBD$(L79@>Bsi<*T*-)k)`=Mk$g9h9o~=^d+IjrQn&V;lrUU0gG2XxBoh9qX$|Ba41MW8P}+{8zTczQ_zD*3??Ns6EN<v}&{fm&ppN0;tDbOt+dt>|T6C;ejcuissFu?>Qf?l`K?Yot5M*@W#L?_Lb@(`@6zjcdxxXDgli>+0H$t3vHbVfq?vf{|Vyf$V=oJGeqINZ&2mpKzhYc&nmmmv&j!(ZkYdlKD6;mPne146~0Q@Rz&lu`V_jmKbxd}f$d#?BY5bQ*)CyId!*u20x=nbi-ugQ$y!^@r|711n@699+2d}5Rku~I3EhsT71YT-jOk8Jv!+nNAb-Rkud5kc|9X-LLVHG7bE;L)ezWd!-!zU4e;$%!7|Hlr#C1h-YuVg@3I*t#L+w&6;0;4u&Y(n5O*#MqerC@SO=_#SZ?l(@$arQhGc>=0PGXC_4<UA+1e=DtSZ?~iNf=1d)dz|Q+(v>5UK%wK@RS(Ow>r&7<SwN>?AD=-Pf|B8x#i01+QhNy5MJE6@_Rbir%`|Vbe9qtgdsh7PKZD=MgFSHO}>Z)@SEt==*Y!1s^*=$hvZDW`c@&_UdnT$Xftfn5Am^X7wD;!-G@%Rbp@oyn*$L-u5Ob9oneljg*R{qT+*Eo7+n`k<FQ}FnsE|T<Le9nogpMmkPm#yqkm^AvYCJ+kg_OG%b7^wHzhoBcY+_qN)1c#y^VeI1x3<1Z(9o-yf5CbZh-jwd4Z1%tg;mo-^bB4<j79dxEbhm&A421CJ)_AXi-dn-5H&zgS8-W3GNU+17pt@wx*^0y=NJPzn5LV=}@jcij*xIb+P%jlrn>r)xzIjQ!UjJ4^R~BAsfd!l+=ie4qeQ(1YRxDZvKlbCvflU+K(;2(wFNF2V!~KGfvlAc7wr%@;;{qPB0;NJ2`-NhZdH;bpak#W*1(*Sul*(=utr?_`yh*rJ?@<je5`gd@^0G89>aaq>sv^tq1dfKN=3dMI5ws=EbDvB>@s1w8wGyYMi1{TN5Nj-O&*0l{uC#tJJ{-PhrN6pe3_$H^#66Mr%uZOi2`~eX?7esi?Vu-28+H9gfqoTxX;J>=<()kulfE+LTn*8RqI|YVZf!k02<zrvaGSGA6E1Ci2E5aqNE;0CHcByqI6Ux9ggW%x{kIg~ih8Dizu>81Xw2uo8I(S_n92MPUMT~iNV60-jcm>qPbw=q5bje6*Jm>+9c6Y*8kTZ@!X*78(6uJUi9E3oQI-m{nUq1hPQ|{UBAmR?Air^u<Z6WEmxX*GMweDf!b!=8;ek;01FUq>;o@=yC04EQUkmIhtNl%2oOu((lWDfRu3u@@;NCH)7-2HOrFKKx+`K)Ksn(rm2J%99`&1Iv_-lhF?jxlov9yK}XzT_84BXO@E(|LD35!zc+2e^Bf+}bl%j&jh(A&E1lE7#mLZS_xJpxEsX{(q9pqoY=#eSEi2)vXFi7w%+%9Mo;O)V^Vyge&eG&DL8K-mVXL>voE$gm3wsFYAR>tH5)T#w?`N$vT+X_<dV#pN}Y%NH~E@VUn-b&lB9^r47n4QM{h(Ycm24W{G_jx`#r*q>&A7x3#yXe5L+4D&jnfUj7f?mwP@e=LW=H+-3SFYcN*YThf7@(60+mpb93WzWB`PSUdOg)~etlJay#p5)(rZyMog6S0O0lUeq1idoPugNP^Q&+v2fEUDuS50B2!Kg_`cU^m0dY1C~>Yc-sCgJAUzk`#@rV|DU+s*^B_Vk93_B`vw8KOu+enti?dHvTbRy0qOZyZT9vh*=@F%Q*^l%41=_con^mweP`)EMSUoAMfB=W5GBUT!oa;#(9+>OT0Nz>j*)r?wG`-ggZy@T&_E-bl%eOz6=ON(|xLe#Sv<rRXh`iIcewkIA>hvIJ2F3y*#s&fFkfiC|=QGLS?#TOusOU{D-h@Tq|zkco$Njh!s}99(cW}+bDqBUS5bB#9l4ZH{^_jvw(4IAFX$nSh;wXC5-gXuOtAh1lXy1#(rP-(R^wkvw(Fta_%rZKbCxJKo%QI)u|M4iwkeD?OzKD!YfeOWpQ8qIHmuvM8b~JnsA)fST(gdV~Vhd<J8`TI1g7nRHH(y4+yDR{{*?K%8*nw-nR2m;<MRJ5md0D16H1#q0?mcqr|4v@+k<@ArG~s^klYRXd56EV0OQ^;g{`n=b?*}%?X-VdKWNA!o&`0WJZh|vVO>!X7B=;+Fr%qWeGtxH>h1!s@p3mHp9)H4MZsb%4M&P_G&zUX))J556?>t)8KK$cC=|)Y#oA}j|=0p((`K+XkDYxDgoia3+Lm}ftn{N42kGf_KAWhSA%kSuuHvsP^|q}CJBAux?T9P8zxVWP{7D7uEs}31i6#}Hg>(|L~I!lnu|@vz?*{Z;O0X(Hr@g3!HFecE^F=<-_A#Xs3W&0i{Zs#6ITf5nq?`5aXHY*smCLtM+xVu#iViZABORUHtejJg=Jd@yh147QQ4C+Q^Sxit4tDAuNbPC#EpC(cWS+lQ_4O?SF$E05sOVq5kvA%rK6Ss1N|AFp_Fm8Z$(@TJ`r9I$4cj4w->0p5yKNu+N#EOgq}1tY$yx1;OXpvq8rzH=Xs=P_|pJRuFgcqtFI}Vt%%3Ki<gLlw9}799yR=q+gwb<GnW~k<5!y=j1iv)xeXB&gx_tD%$YB|*vP4~ugD6nX@bEU2rM_7k%vjTDjd1q3gDU)_!sg*H`SY*E0!Okdebp<XnQf9vKPur>@8FZCpy>O)*LBD9Uqf*0HC=+1CP+B7O)Tpo<c1s_&rA<jf|O-DVPZ)4PQCZP&1y7_Wpny)VqIXWZg-^#73`+;CS#Ksq)=&s63K~Q%_pQ#E>E!@oX2HpsPZ&6oHT9nrLe<;wPeW6jH`WZSiR4r2MH^-2y;Zo!pg7)F24)$@CeKQv35i;Rchosv;Yg93^R9*M{%ofJ(;0m&eWt%1*I9*(t)s0ml(FW<ixroJ?I8EBsLx0APZ>Im-)*s)Xw;2d$THVNE@782ynG2JH<f5hv5rZr4L9`O^6>WsbAWht{txnk00c&=oQ>LxZJWiX^J=6}59)HE4{{if3E>mJlxQ2U+ZQycVGVTRyD3@0c4>luv`*{ow(@I)mRESs`8Yon%H-0asp0ahM3ChC)WXmN$I$p*PNEF!$Mp-Q^*n_arF&_qTA4=f2}(BYEzfT$n_}*Qem~nw7wUFBN8RGqOs?5Pr?Z-Aj~7y|CGQ;k^@=cd<!0Fh$8b<@{uVox)9BQ5I6}`a7W@lok{8v1k=kNe@{4J~sAL#KtZE)OvS0Y!J=NJwl=J_CO=lCaxN)s86_pwY>(|8j8WFuwQ9qiu1!6j`ta=o;q}0U&9@3>uyhG#?u`H^cJ^SYc2CA-yJSmA8j~n2zdv86IXj*6;Dct!zPAAi_`6ZY?X(@hBsWQK@OYhdvnwhgEJjHE^@mn1UPhM#-r`IF4m;g@0`W+y(Q{RRk9-P0@$H%GdLQi9hD@pF9Fvd%p-@*SBS65VGyxfhbr>7xoK57oWH1<ugUl=;G>>D&)@zcVhLGVpaD7bH(%Hl@HcV&2U9DHZ)HESVzuRC3DDD_9n3h#39SP;!Wj$Ec#An$MN!H#&WxK^&X+uyyOrq)P|v7Bt%D|Dk%>2ZzT77Zm~eSo+1a%2slK2Qw-8YLtGE>|R)c<;Kp_1MN0EC0=jA}ga@6i{(2^A<|HgA14=r#p2{@>jRkClJ4Il#cNKiy8;cx8x!VsI9=8QPv82T-Su28)_=KzDxYk3ZlYMeNw2{&AW3~v_T_iqOl+U_z&S8~1Nz=X(|NXf@*=^56m9tJ+B6<siYzlEY37OH^kW&sMKfe@o~`s_k<BgYEfL6^SgY!oZp>}56v9Z89Dnx#)Zuc}jptp1tSvCBrA&(>Vl3l*}nnnc+>lnwXo*Vrn}797}tO%pFKPzx(--yL6*8Ki)DKhdMQf{7P2^Jra%WE61pZ(la7$6Co?BkbMVkH{h~TA_J4?1k>27#N*|xx~8){)YBZj?2BC6r35~BPTI%V|b2)1d~<G3B*t8D1eyB;hJe!AX-&B|L*fwd`3=&mR9DMM17~K2&m2qshrykp7Hu=3d6yYTv5gl1>Y*Mq>0)5Z7v*42EyS1FEFojg=0?Bcpe|s){l;SYawM8Kjnn$<U#AUvU0`WJsCHU1lo0a(L&x_z4g}ysz#T<p44iMxsry<p5mxHN;zD%#nVw8K&0y@&=>m5O5wJaoAd*MC*Lw6wgxHWz~k5NM^k2{nsfeR%Sabs<ZgMJzj;!ES_;uY8kCTOmC1je6l?U}f_-R+s3Wv0^u{HLH@R+SOM2*L=In;ZaJ{H(<R}sEOL~35QIMKpl)?3g<+sx&yc-*$jXlHBZ-N4UrpM~bm%R30T|8CAhcT7kWi9)z?iIGzNF5kRSBU5qc!|4a<s@M-F09sG`$gMPf3W^hbkMMQ=$f$N*eDh78aU<Gv!jCFbC5O)rF}MZmHAzW`j{J}`YKc#LGzs~AP}|g@#!T&tGal)(drRu1{Bqy3CFm1(KGz0f&gU1e*G;l0MDcrpe3?!lH7AxtsL#wt_-acOq)#zvNVJ68vH69OYA}h58vT}T-kPAb6WXK0XrIXIA@vTEeHd?AsK~s5{uky8d~kj=uc(HMa1nsq0J9$CQSJ_bbj3e9X9Mc*e+R3cQK)CU3t=Z748OE0%7pK%QWCw{*Kqj$8e5W=!BiQQNOxRGm}ZWIn_zaeNZQvIMT{!<PWp4{coe)`1b&XD`Uu&pC2IakS{<S202y1-{{|+K5p8;O@OE)dy2_2cO39xxG%?^uIXY)Yu32er-qMwOIKhRMF+Z@`Q$x!)z87^;#)TXckrQ(R4iFCX9OGX!A^7eK%vjA&%(nPM2?`iY>;CILFt~KR2-jPm|W{0EHzZ(^uKd$wE1?s%iv$ot~rK0w|x&84j_&p2QdW-d(sH5X+&)bwulkzxqU}O`3!t@FW?T!60Ot+hdw2kNngBG(KG}0k1hqdl9LK2H(38emSUts)g{*vUy<9~=}C4`)QY<O(-Sy5XpX6`>K<j8W{LwB$v7DsY)`pe1>Tuk_yP~GYB?nfq#l2|I;-PUYX^AairGT8MW1fYj^c}a{k4F;j)=g<rpr12Cz%u&+(iQd2an3~-E23fiy>V1-9L>Fo%hmP&$valy8gO#rzsOYP4qyoUwVu{@EL*~^r16z)_%|gJ*C`IOn7R6;^XyVBZ;HM7Nps4*EG9-9*5iGvsPa}fTFbjAJP!)6zl;5LXD$guMf)uulu<~=p=#go`nFV6MqS~kTMoEXFy>10b73g0-%Q+<FjH~w^vFez|K2g4e7^)%vWX`xk|Mk<z5bzjS$GlxEixvCZ5;|dEvzAW^<%7@5IJ9FQE<?vc~$+kzCG(4+0+bD89UIE9>A;*Y}X8E*%<6R_b_Jjx6&zZQs9-f=21DcNWW`&rHzbhN9a6;b^gfAM~9|Pv(f~LKKjp<6#mTEzEvbPVhJV^T5a5Gl^3DE>OC>l9BgZImU!e9*Q*;Vi%F8F|<9~(Jp~CQQ%KR4NCP1_rgTG5Md+cyE4piaZJIOn^gxNwM1H#KCwc@G4ips<SUDTq4Jajqf?igt(R|uC~6SImNMw<`%P7DHJEIz#!oXIel<!_X(y|)d6Qn@4`_mG^YPUl{#Jr!p^?{ADnHkZ^$R`9_O@^;;t0L}L0>~f7h<+IS<|LnWq<Lg*IKaOtmh;wAyQ=Zw4YHYX-_kSe4nGo9$Q!y_E8){SNVl*q^%UREhThuP44jbsHx;Rhxzhjen%ZNNUaCLa%rl}aeVyv^h4ytdmR5uu$6(%3ZO{b+)|wtEp9=_%m31}3_+ZxE7i<cGB&bom_No3&YRIPAe&qmXDa=RdC<=ugIO@^=3oo-IDCUbe)aF?b+~bZf3UUm2rY5*!`G-U0g9<F*+SWb;iDrVk5aYaV3fbq<bTmQn&pFo8g3yOY2RdJ=w!)Jz^)ng!2p|$aD>@8Usl>ZFW+?Snydlfz@S)=-j;iU{W?Ct9cA<ZkMRr96eQb`2?ho476hTaI(Z0lW;}l3I1~)z&`23A2EL=k>D4UNDOmhtz(!xuEn;(kzj)H6vRqXDIz{1d0YsELVC!g%!NDvBg~Vvp*C2pU%V(Rf7uEy(A?tqHpW7RYQc3C{UpR~_fR(S#0K_tdUprzE31zIkY`9>!=OutJe>IbP%HjiRpl>{Eb{CNK5cH|Bm=JyD!FoY$S|X=Ri=rGsy<T}p9`I5ZR<%xF>5_3o6s6F$%?(!Oc=yjH7)E=M)ydlOc?3Jve#{*m%210^m`vY@{_dj|ldOuAx!3q42ek)GI#9al4;-utT{?1&H#Q@6W?ogdJ)osp#%ig2S_g3m4^dJsE|>gwkxd^Af8Yj&M#HVFF=&R(fI!1yY;bS$2JL`ji)`>`86^#yKFJ$$FUd|;v~DugwY>DE%t~<LvQU<>OHQVw^xf<d9P^GkDx|d?6kE_-!^j{#f}V1EKjn`w3_~kP!K-X1RbYB5R_<0g{#q<h8M%0l(9@pxx{&bv_@4MPh%H>9Vq!P0&zK`5Sz8nMzx>o*OFwo+G<Yhoye!8~jU2}D`*~Cv#B3TEhZACbe<dDqeZNnd8wIQhuEMj*wpS7yKKtsY8%i)Cx7=5VnC7`!Hsir-|5*fN4~8@{Y3wq~4}8qnh&T8J2>h)b-82R?S^*Vk&TGq)QmU$ARzSSc(6+WDXUoY{rN=>r=6eR;R_Wh=@zzp#xQunUBA(ocjWWm-vQ6&xm!F$%C%F|Dawd-hcH=S+8i*hDxOzLx>7-ipT1V1b*1zhcw!|ZB<UU1-yq}E?ued2eysvW3j%PaA-cfE{D@`Il{nwl7$ytWhcL<wP(oq9!>(2#_;UOH|QJe{N@)PN|#07CFqZ!M3D5IZi@jNTi;%+YNIWL*p%3cssu&|IK*Bfz0ktR~*4=fBiP%aMLBPXv<<||qWm<OM$5raCTOVe$?C_TH_y~8+Id8}@j@z`p_ka&C%@>EX4#v#>9BpHc@1!4PHdx2Q}`sf`25M@}ig4gPjb9s29NZ)VZA1)l&^<7Ax3iB9Ah#-Z^Ya7cDs{0}vl)M){3p&>F?Yc=ZL7`8D^gUe-hHD9O|0qPB4*coX`Gp_kLH(vn2M&i!w^YyR&AUqgJ|)KJ0EILXEf6+1_(I?(kK8f@z`769X}o9XRp6=(u2fO=m$CDuA&*+vGybU*u~>%l*Fp4Csv^(UoX6*hPqRAz<d(qN7t8KpS1ap837*#rkiM0?V^1Jek-juZnf}$%l8RDUQXRB%yH2Rz1JXY(AFYHhnEy+sG@vb!GWM}yZ^FT(+h^r}5`dRwfyu)NIJ%EuvEpYR7TrT)S$82iuHp*1BHYEj;h@XeHua6J;cy8eq<~M}U0D!|>d?#T?ER>W{ZuD~i?IfmBuN7OdYIh)xaAbav)alHXRrx#Euf`llgp(|*I43<0VYGoc22)-%;NnvN=*k+HtJ(|U^4wkj?~pa5Eqw``D*NIkd|Sm)fbK_Wxk+u;ADa%;a4F}p_xF{m0ACeRcT_yDxgBK9X%JvJ-8k9cJmraDtm5B9;woSglLi4vLJj4fe!ZCVDN267wBk5UC=;I8I*MwwVar-rlHyLn#@h#Deprvndxd+F9x10hDwtMl}h)M91StXvQE=~!YDn39d$e`3l4%QN6>8|m)9`z2Yd<e!-}b#bn-J{HC*5+Rr>kuYtVkk6*t9?(R1UMu}TQhaJ-jscAAOpZZ3o`cs+vSel&Q-D7i$U1aAS#+9-R%2#a@FVQ?trX1PxpT`>)S2M8_ja}-U6He^|$Ds%!1Y7@v5UT=D|@-4W$_i3*1cW6NWK1$<{ulvXjZ|!MxDEdeH;*74Z_`5d(a58~+Wj1@H6XNVm5AkXQWRYPrJgI&34gvOS86GP?>^x#SwLm`+SOy~OxZi%6zdYyl=Wu#<w(e{lR}>^~b!S*ch_~nQPCNMDkM5mKu#mDkQxbW^i)QO%5yM|X`=MgAd$uc`p890TYLJ2<rQ%IrDH?ajC*a>JhhqB2=A2rA>8wcr<S%;|5KA1@W6PmAu0_`fD)$xsFUxfDLMBtc09+isu35y`r6A$RvF*RH9dpY&FJ{n>tSW|}r-U6I&V@rud2b(PVs+_FU+upSA@g0iOERV7WtS`xkf1M;j?*jLtd7GNhevDC+nR-~I=nt+FH2yl;I~PAtI>M*l7WCQsKU}}Xrnade=+ZZNB+G-O$egHk)jD_Ms1r22wD~VzPG9@Ohi^BK1b;0yG+7Y7dGP^eLWDj;jH>%)Y)127a?2#Is)`Z?2|RZy8{Bs!_{uTu^nZf&AkhUND*^MY9&<I3dJJ{UPbl;fggS^Z%*tm&URD$9|=eT5@<gu#vbjg;BPZV#eJeHnItiEloAI);Cioq<8plXO@-~IwTS*t41_7wUYc#pdgZ%-Xzf9iRkskXw*cJ?N1lT<GhBpyO6iIciKjk;nxjDdFOeuUJy&GmB8pigM=oKtm@@*k|AE*PxqW|IPNU*JIS^>YDC;eku)Syegw8RS5Qn7PT({6%!N^`q5C|$4YpUG{89<vZMs_9@T&env?lz=^TgG}#p7kGr6=8(T6y@4V9qL+y9{p;V!C}~CT2Vc!ql65g<OzmQd}fEUYFub@+hhC2GXPmuXH?Sp?sT8bPJH@K3$L0Rj0DY9RKfe#IjjY6!Dk5YeA#MRw!}CPRg^cwb`WM$z!<s}q_;AN|H;T0aV-kneO0M;ZX6SC_TU|lZQ-o}Vi#NWBI6Cw%<ZuX^k)~;=!$qf;FRMwc^xQ{V8lsX_9_wkb_0EH{AD(`Pau&jI{?5#;lVeoWUIb^|H!09Tsq?{E;nx|-dE_MS-G$0iX^iO6)xf()%b0EI#>;xl3;PzFMxc-V`^J&yFsowC{q}D`y*Go0zg8-l-rlVOOk?^D>a~q*pbO-L1@}cMT<p_Hdlh4Oe^v-)N0|Y&s6O0MZ*gtn+OVa)7XI0_f3;XQ5|<XW2Bue+G8p({wkmD7AE3D^;P>RrSOwQkU2Bw@$NJLE7gdCj1Yu9h#K?d6~w&c-Q+L^p3;Bw8k#oY+=1#x8;n$Vk=X5RMW)Ybp$+o|BX}<+0}%uFPo514b1i@uqYUQVNouCvPLjSn!14wN`uMx{+<*ip;qLl3f6E_w&ogn|n!!6oEM&}|b}Hobda(9pPhnj4X$_8XyJ<*CqSWE7^wy^d42ps8Ha9Tu6xAy$y1*)%oT0w9bxnWiSj$fLEwfmZ^9-uWuvcjG!h`mn643Z6k>Z-2MFKl%8?p${J8WiC>*+wOg@%uVi3uCPJG)27N!SJU_<pSsMd$~%+#sq=cEG?TWXSaB5*(4e`CC{8%y8isREX3T{qLk4#Q|^<Z_kTj9Z){|wu>WODDe7nnLxqjzJX(}6|2}yQgq=LL-I<>DL`Ep6D{?|6NygubKIvJoZ_`X2O(G=jk|$Q&N8gPjEj>)3xG~TxM#X3Zu3ALS{zeA;4}8FOBno2eP(;VnLPm#>){(1(Dsii;OSK~sFW{mnGWnbIKkKfu}TSH#>`prIQR0Y*Ja_%#?I~$j)=HG(BiZoSj*@1jZ~k5?J$MfVRNs6Ck{(BP|5twq1j<pR;v7A*5u7XmTqI!HG1!)j^Kx;3}iU$YpAUmQW%0>D#B*S*me5Qm~}~S+Hj89Q*(rL7;d6?p6GPk`EpaIBdQQ(Uc0RkQXpl2B$bL9r2j*^6l*-)ZLxTc|0R*APW6~2-lk3sK5~I}J5xu^@d)G9>{kmGW>PD@&Pmg1W5-dX@yXu@)NccWm3Zmbi0qJ%P#;kitkfhv9E*iP`ST6$9d`<u1MIiAiVorE0*i$glrIb{Q}caL;6`c-Vs_DN<eOS&4$<Z07uk}KpBROe4v-2cNq)`DNNF_YT2uLkpfOp%SX3PeL&&*uNr?lm$ZVEI1NIZ(Pos3<`fQLN$-v@GR0Be7vZQLrz$At_>HuQ&Au`cMnR2;qfHc1Yk<hUDCU`EUI@4kR^4@Kvvk4eP5XB#2X!9nYXU6KSAG}byb~FlT>Nm9U(?|j=8!V(1jD@Yc>*9ER+04E@1?g&k+ld97k52X;PcDI73Ne3lU5P}l?3|$rRo|Q>m2IJ{dq>d{jDiH!(|t~yZj@sN$z<gf$2Mm00ii%#U6H%$fMT=i4zzZ<s7J<TN+BxbYi-CBt;KUzDkM~*CLzS9B}OmOJkL8(ldNRBqt{+j^lnTN%hRL5UvYXf>m4lugj)E1P?_VMASZISL&!~sXha&PsHt!$O_8|J1lfXU&dRr|5@C%F#Hz|2;NWNOd#q|xZ)Bc^&H+Pk?EeRtJxLq<<N$>atRXE6b+VnmG-1UOxQ_04+Dsk&84ECCZ-TseKMC4L6_PRDKA`O5f@LQRFd_d;5R+Ed5MZze8MFso3w@TWq6Lk($Y(JcOk0Q-))G$^T+BP!avi)tAFYo)E3oQCU9EDd$G0^eH2CB<#7I~hu^ewo>rly}ps4otftbW)^h_>iE&WpS;76i49S8+Vn*yAtdF>wS(!$dkva@C}G#D6D4#$pmi)9K7{6-c@NEp+7y-q7%T1u(NTLbmU)cJP92n0gjkm5M=yYqv@<!FNGRf|z80-;NKW8qbTC!n4Q%X|n-AeX&Qhn}e_a)X~rB&O~gf|44tSV*U};twRQsvDP*(4U#`Qiz>JW@lX5njbT1vi(=&o!!8gV9M0cgo?b5W{X47C<>jn05^^qh?>b@_GP0YVFnAFQzlF$qNvF_$@@4DX{d50jP8=483m^^r)cnw(SPx5k}{Q=_xeCV>~<F4|D=881&NW&q%;m@3uuP=;*|lM>c#tFZ}5N?q9i-(%w<IYS>HAhX7Q9S&L@rg&(Xu2sQ5ZEPhdgSr4=fH=6k=3%g&Q5knd64=5kXk$rN|Kx%vj!GX!KE+@}ol;q?UiV2OAyf|bX=M)JV_m4XUB4aq!-Q<*{$jWWn{#U~lOQTC&eQD<=*cCWu_`fAsKj0!F6UBcG!o7VDQv@(u0d_<grhalHW)BXOG|ADVhQWE4<@rzMjZ3whQ)nA&$C_*0@cpETIulYrqRD%|n_4$;O!14}PHMgG_FmncMy85VD@%>_<>9bT{=U7e=a}vY<Y!RqBFJ|#Y-@NET#McQL=fBf9=Ip7#j(YEiFVQ!&fE^Ll?lY7ThMq9HDwYaMv(;TTfT@*>(IBF>oMD%9Y(vaF0Ze;3%OZM~sBX~tH*vX@&50>B7t$m*Xu^zh>IU}b#<RL{(&-mKdDS*nWMw&0pv+&aXhjvHeI`><+y3-v6+`~i-B}ZA#Hz|YpD|y**>Xfw2k94fGwvt(vM5z$gHkzdz+Po2MS-dS)9l=RU9a{RX|eLojCF!<5`Qwu)y3=taF}3re3%?Q?#i>kF=NDB^q+V$MgjZAZl*Rm%0EMm%;TX5Yv`#2h^c3;X!zWa-9nrwMOd>oOi9(aCr+w25RS2^Z%zD*CR7|DXsw9bubo|j_hlShtn?kY_dZ0Vxp03-B;|yy=U+i?b(Wx#099=>^Fko<k`+hBeAxwEJ>m4wuc52Bu*U5=33#4$+(smN$%cR>l8)*(Hc3!G1I>H|NtxOa|F|8ix~9SNpW4yc3f2kFoK>nL+4AsvKpR*ZT_3o1$;ssS`}3e{PI+<WYT#dkLa-Dg#uFuvBM#k4=qPmmZUvvrO>c!{+Kw0IlCW_=l}pNh1@#DB)UGt?#0ajV<xP=FY(r20;rEj#Ty;OZk1#XfD{Ywn@LHDNY=32$ry(%+0kJb$chED^Xf8SS4C4NS4{Gf7FLn80z%Wim0@n7rra;8ge9_ONG$uywpXBxfh;wVHv4{~D6xXuo`<c~0c{-p-N$~l%R;VhW81-Kj+?!8rRxFsHe9A+yuH6U~SB>}kFN`~n05?r;M+Sr6WcVvH{PTS<^yB6UbM)P%&J@*=+N11BC8Jo-NOkp6AyQ<irtYG#o6m+z?TVdAc&Fw_$!^)YX|9zLCSbt*d@7csb&}EXWg3~$@(yETx(}E+jX#1}an*~`c6qM(wWp7OxBzxQ>JxVGpwr6Le+rH3&Hz6=5`QS-#ziS8w6g51qBk-shC@XvQNCuW<FJe{D8M7EDX8l(o%Rt?Cf#$n1puFdu{JCn<2WD8mtx`cMRz%M{F6bOhta~9`~ZlzuRUly{M|T~CKVdYPl=g!7-tK6>?{7k1Kr)*Vn|iH0vCC++C!=m1jm$^6BG}T7YR>a+-<pZ2m~OOOGIdKyVLMvkF5&y?!!JD=uf$}OZDU^UEqq1VWcO99ML5x5gk|t+K%7#4o?9nU(pkM1jymVT7M+5d|HtBsD`Y8NM-m~+n;Mtpt@Ti4Q@^j-6eQSB8m_c@vtts{{v%MNQ{G9qg!^uz-F!$L4~LIBdd4)%!c5z2>vw=9U+S8(wIQK*-vSTCRlVV2td)yl+s1w1GoXR(=1n-T8tWgQ>fBx?aQ(ChdT`yy9zixD?}sGhJp-9D2D$jetiE_>kvQ0L1=AFYdbfF9h@V6na$)v+ef=)oH4a<1sYz4Z^jEHVxyjjJJyy=SwLkj7qD6d&;$w<X1b5tECtsbimqmYCd#Die)5TGa$toKgk*Z%ZH<}YBN$=I1`!&>upuhI)A?RCyKc2!mz^!l&LOq8kFFw6PYOnltGdYWJ-JjA*e~Xy-o*u4$x*e@O}T=Ej@IvmlkOnW>IBok4myl}y}2`J#%j&;TqsDLXMIrE;BR9}h8w?=AY1U7D2;=8fb#E#ppMdfH^wrhvN6Af)|T`0Y=K^90o*Yv_ajh>bpzU|i*t$1qN&D{wHS2(k<Ji2)0B~9{Z4Pyei3&2-I_PIC@zf+|454hG9R$IQ=Oh1XeGl+0q_t}%9xs>q~#zgmE}-8I_{O2x}o$Onx!i?wz4M}7ME!pV_mpx7Sim7#@38WJG>(M+Hfhi6(E@FZIQ>L9Kha}>2<D(0l|Mb=cQRC4>y3Svt@VzLxf;*29Ic&u|By&XuF@QM{>oLvK0A{vyiB9&Rb+|&jr0=@&IZo9Nu8}I}ts6bS{%Ib+eu5Pb`CV7`{-AbhPlKsaG5q25ui{15k+j)@yJ~@uF<&id3EL8<KmrACTT*ih5O-6WduEmfmsHN<{iu!N>3dyh8;h=TXU5va8Lc8?~<pl(pfrupXpX1s2zbYb;h9T7Sb$`O}XOG#@;Kl9+UNuTp<TUTY#tMLcIP@n6%FYVe-Qq(2GSH&TDT{l?(n^A6f5*n_Rqr*1|37+QXNQ-g!aP<rBNMYK_mjnnkg_6~#YKz0SvG*&(<fL8VOnqBTr<WAXhuR#2)tci5WfYn0^=cgM3PTY<dD?>})(g-|c@Nr-o{@_tP$aK-8$4RQc?%@dkYXMlLsW?N8^g2ZdM5n9<ieV%6Y?*%)GPy}G27$xU3M3j$F1uq~j*8SaR0ki592yD}iK<x({!9z+8!__~7)j!XkTV_qZNXE_lk<A&zgStPRY2U@b$5Y<Agr<o5qV9U!_z0=)0*~~P9sV2f7Nx{?xM_Gs2MFf2z=t7(kTs4W{2c<`-2V#viLU0l+&W5G|2$iRBDENHxM8(LI~=pgkfMsjP{&q*HXAT+!Nyst<O>h3OYClv^-!LBerhp1-6L-6FINN#P`@C{QQw}HK7wEhhQUO6~b(>b?`=D1G5;}v}7OsdKQ~$C>eoa*$~+Xb0Lv(L2V<DY`6$?Bu%2@I*zveFMMlTm#UiV$6`3)X$uF_t;fFdaLTd&f%cK1xn}RDM;%T_Z|oZx7ieQ%^~pO#a#=VWVdb-f!gi|^Jx~LnZJdh)o*|pL_<ys<lZkdL6hLa}<m3FVw5?Nj%K^(7HKL31vvrs$EPE~kNPbaD=;h#rd*2x_t}m!WQC_&ETy-f{Z`g<e=@_2EM5F&Doy$$4d6>$QAR<LM^JzJk5%}<?*J54}P8(a8v4^yXpfr@hQ;exgVaSubqR%{VAPxMBA8D{lme6!xQ*6r<TA|^`32#aiis-ZurVOG!R!m59jZ6p-a)`d2Z93&O=Ks$hqQIqW(__<fBV<|PTiq>Kq7$zqs9oBzcq~Ou)cOjck$fvJBB-lM7e>AbYmN~bp;K@PiBXok8G+lzRu*q*uR-V`@`li~UVc+Dj>MW9zOm^4z6emC$-#7Dydds}>m<1KrB#OIQeP85-EN^IC%L3W^mRTKY<Hoh9LxK%A4laK*KUk~JZy5cUZ^W!OaZ`m3BRTo4T$BYF#C_ylJtRo0)1W1^^sIo^wPkoUKNo{D}jf7zKA*F4^fgBLv57nkj-{h-|{m72I92u7s#8Kgs!C9)~07!v{R?gYoJt_n`iVCJ^;>2qF?<OiUAXg-@cM=7%dnU@LZmTkxcB&bc3UlQ|c5ngH5bJFIy}W0i;rD5VS{76|ek+#@eASz#ZiDcnvJz)B7+%6{LToQa@Km0GT^DfS7!4QdmSXi!8uq-8J0L@7Q}zU*@*g)p_WV*9m`YOB_r)*l1dyL@Xb%4%qqLp<R|PsHfb1{M0*saNa6+1P;g2*(3S(#z*L84Mri=TZ(sGIpO>(bW3Xrt|cAC-gq6~!gteQ9yShx$O-$t6goYCOi_51$*f4rIW!Mlric@O!LO2(zVFMT&x02ZOSRzaKK;(D&{u}R)(|bJKO$6P$~jy}q7od%9$kB|=18C2JIod|$2hgdP6GCmU+@Ysam*+oZ$RYsI!`8YJ7D|GsdxGQX)q96z=m<uydo-<RZ-yb9MqDJbRlE~D0l@kQ@MlvASZ2m&aS+`<PAWV2H}oJmcJu)Z6(v_T1qOPKeG0~>}YT`&*2$-F{sghaN2Pn*)6)!k0h2a2v7-)vQNA$nrVY!Lg{|bi8qgXPpoC<o#eP!F>4ulkFxPF?>a${M+8<7_Pi*&m^wO3KU+@n>6AAz+ppy4AEI+o{Pwt63(MJP^EaTL92v^1w;aVtBK?#$Aw)Lj>Rj5F*`b<AFqSJAO#KNqvnEyiq7*zlj?E$X)%~G^eWeg0Z-_0Spkojpv_xmpE98O;t&Ax5jea!>F*RuU`fCG_#VU0S7=UCYN5@`QbC*L&bk*3)X_%{UsDF0o<7%z6nj1|cyn-ih7c_IHe97fiGetdGj^^~Vpku?%et&#^Z^Iv&9k;~OZA1k|a`@wT``3Q#%KdTW`u;aG1ze5P0M4jVx?({%fRp;fS{GLUdAbwlX!a7z*Gl|?BJV9o{KI&FyiM|w3hSvw6oV<+Szw}A-Iv@0F)jR0HP(r2aUY7<<+*E->P2@f*cEh}8H0j)K05+9v92o&TTqXJ<}=2F#*jv|{YKZHu{}*fP^bH&Ca6&*BG&{}Nfg2X@^^|{f*t`<O{3vjPSmzr6m!&Yro7ePqBm5Hjxs$XTm43Hg~f^A)x}H~GTqMKSiq}xF=EwM2ik~jSAO-=j;}UY9F@hEQEw3N?GIDvbs<qCXe1B_o3@`+6m(V3-Doxg_+7Qf(6EG*k6QQ7`6x~?7>w3vRw8EZHzG)&+j~B+8Qw>VIv$X}U+Msy_PN7C-46Ipro5X>E+(vWTbNQYv|wDP$vMUjOZ;5tr2K5{()~3!BFYSkLXW|~wA~uWQ0Oy4QCYCItvhtchEkav1DTlXg|Y&V{cs_JAdgMxcHTL~8qT&!EB2;~tzOo{%_d3&d75S$oKJ5$yH4n~Csw}2NNDHxC!v$LASh2sN2DC4<*0qf;ar^BaL2%mvxmLB09<Qn^Qmxz#wv-45>WfcL9-%OH*cm_KLBeG@Rw}mPxKP79t}StkL_~Jz&<2&b(=QW$$~2&ex6VD;$~Nn?&V}bBjrMz5p5l3jT&9np*bLJou8(IPh^a&I7k%uo}+(f_eOkAOsR*RuebsXUHv*@;7^Elb=hsBFjf764e-{nK*3dgAEc*9c7i;aNln9QO2d8>S9BJ0L`inW>GNz6O?4nNPC3!B(sgLl9FnJcR&ap*JzZ07?9Vci4>9Pl;FzIM8V8`#9kpqU>t?5eMfigWx={YZH7r9jpB2Tw1yAseX<#ksXS@v+_)2yM*&sB8prB{NslkgtH4u3>?J|u@X+0O(8zVcFh}!?S77t6Z29EK*vEtSslmkd0QNLnn^`1T6=X=wm5Hl7bd58dt&=2GwhZN@>Yw2qkYAsfME69k`EE$KiT)<8J#!K8tK@c{qxG|(qWJzKs1i569Fabm9Xfn=lEc7`!c-)w<Wb#%!A^p`Lae(2jd_L@AU<Y*oA1F$HE}&qjB1p<{EBX92lZ#TvvzGr5`#}UXm0Lu|a1C&Rfqv{(ZBRYnWLw+UR#_p(yN9W6`!<r~5h2_`)SF&I(bOr0E?h0Wf*nIVD+Tj@YznnVZ|(?XicZO1sN5S2@TOs~gjd4=;JBiN9|jb!@*6(`fN7Y&EUOZ0!}Rc?CQ1tvf!>`t!)=F>Asl5E)gXr%w>QfJ_YAimc5F{Lw+9NXoV#jBH)q6}FjJMy`07{#%x2<~^5o_c7rGRrNK9^+?s<#v2xdJHlmJ;VC&(t2xXL<gP2}K;ka-&30~A`FKxmEm3?MkT?N)&`8C(-%fgDa|=jY8J6T$=ar(eQCi7ue94y@(>>OCp-AkV24)}aLxx1`tW3n+h1IXXuM;@Pkvm<B4jF&jaEJg9h#6a1BUnI8mayOMYU`-)fs`hl)1!6WzZLI!^P0g^E4o$@iYjsTSyP*eMmz21&3A&PUQHHW_+M^cSh;*D5aM!xfh1C_{7A0I^e<h4~9@<3jw&J0;o?-Kg^I{S0mjV1hvYTSux>%qd1ujSzfx}OJ};^GH^0N(v>`|Y03xyjxMo~=0Gcsb1WAaI|FePnE+V-{6d?UI0Lc_ojbdo0e8<8m57ATPHPTN!HP3$UWhs4(ZEMfgaT<>-p?ZwJ2wi8c=K``|Wz?UNPG<$O^7JxE`*rfAYh-9TMYWK;6Rx-ha-6B|JQ@!9D)+}tO)l#WyJH>X5&+`<i8O1@JF``~1+F^WH)NkG|MJ$O4)zn`N$isk7@ncC1T&;AN)7T=S*v{a7If2(xOF@4=<bvqSs%*n>G+hbWH6EyUgk;4c;&x%1n(bbH#0h(C28Lf6CRXdN&%u4&(i|M=le2nu)p&!^1HEVa*coT2q3YFoBtNJ3<$#$?>Dsk``()b;>HhzUO$)<e{LvZ{bA9uO}Lhek`*H@T|=h-Ki9=0i<i*YMxcVHyqNsbcU8~tZwvz)DK6h2csI2MaD4by8el}x(|8BKQH+GN`zIYF2$%)1yeOamATUdIa$jE6UZ2C)VdqeqBZs2}nVV#UC4$&yVU!2s7m0afWL$&f!|T9Qgn4XyWQoVp^Noj*8^+72}-p1t>daRA5a_zk-Y{W`gQAXfjazR(o&ZlkBGn{9-^my&@1(G?F4$_3Affmue)8EG-B4ACD@5q87|-Pkk+I(NQ7uY%q)mng9K`6o&_sv<UL9qjB~TAuHsMGI?ncTQso>m`;#1FDap++iVG1cZmOjOLG#7yvY0`-_SnyEn`<C{jzl2Ko-gfJ8i$vnLUK$%FJKCI?m#<I10q))sa;e)8mDEfL47T#G31o^}eFwN{UmI$&lAKQJ|%Pc~H1xP&M-stEtlC;mP?#Pky{o5L1!Y+(;f?ecsC#P5AUGWH4pholaweYb}QGbvaH8v=Bt2<~VFr7L>2qlT$AqM#5x$_T!1a-0x`tlmGH4_ww-BcwcmNnKo7Ag78A%J-UBWF~pm%z^tlz|c4*Gd}0--l9@yonVu>jK%muETe+x7(E~S3+XzZ_L`zlNiNM(d}Kh{oNQwFrb+1j^QHod_A*WAZdfer9v{=WSwi~5E`2GenJmG)Y+@;j31f_-C~H9D{4K7iFqvOR3}@sYZCBAd(tNuIddJ2)y#W<MlJRL>s&4qJ{#&bsq#s%}{Rn@%8HK*+gal%shm1M^-V^E40?UssmPo61E(%QcQRyk<?PT9oIB5$Q4}BW$Gr4=c?WAb&<2~#XOtl>;xZ9DF)j3f+_$>gzlxAc8$VVN!aT;vMEzJ4>t*5?T(VQYCoYJ6&W95mLHYF-O$`G281{PG#5(#Q(g!O8cntHR6r6kLc0(6+-S{R9fV^hoF($MW+QCl5ZKJ90Kl*Mt@X@(3oa(c#=1i@tM)3fM=3@8t6hblqv<upui%|QnU>sy@l!FL|99RUf;gG2yI?F?Gihnmb-$dt(&zsxJbEGHk0<&c969SkJef@mmexp9^hwQ$oHg%cGXli<!b@cZ~5DZ7HG8t{m-z#?pnxXN*mx(StOaq)4SFgja!TfmT`HVUk!$9PCfHchOG?#vRa59O!~`WVKN_=<iUg2<{4xzl%2iVJe$-7p%))!!zBa8AEcA;@C4f?fucS_P6YJZ%6-tnv+y`Uwn$wQ5dIj{Y|ip-sm7W##TR4CgL@(~v7uumj)@j^+J(VJOP}FmiG>BcN<vGTh8q<%jrM{<JI!h@oR~=}D9g#0$$5r$|4R(i#;yODzKQu?9@ilc${5S?$P^-yoB{2uI#izZZ_>E!r5aNEu+<<9tjA`kOZWC>;8*%>q!flkx;n*GGqw3ZW=5hipd<8L%78*rdUufLBDKmhITyl%}B&s_6rnj4s5bYWm0~sS4(~2bN=23Zs%}QCn_Hq?VF-yGCG#I;Oc;584;!Ew-08{Yw!R-^lap@W5$hu0D0k{p$a%bnud@M+zOD!j+@-ssszPii3fJ$QKC~EO|Dy2S}K&_BZ}D>xADAriHZb#SmCKKa5YoAb9W%p2pxiEf52~KKMX8-2fQr(CABeyX*HKQA(tM^`o<K>Z0L45&Zad$>oAbqSCO`AB~LvMDzm0G96h-0751h^p4`lONnE2o*Svb*%;15nM)tFf(3koQwI}#!+`<dl)k<tO9n1UUDeK0NQ>ZC#_mZnCU4!$TO0>a`9$$(6LvR5!h`|ufN&yW;TJoVue?#1e~j!*EtjbqU5rVC2BgwlBL)kFxT2H4szsyxlfj((X8gsiuY0M1=+`X)A6@K41k^>LJKpbd7Mhh>5$bPPj3?0tAhoK#gd9%IZ%z+*_d5}<$_F?Gzad`Js0$yuh;--jL-45(rM8>eJ)g$9&$)|5{7!;6@!kM!9XgyVl7;gGWE07@TLKw1DER3Ru}ZI!75gzj13o(!Yv3Ka9yX(ZUosD(%WJl)9mTO*cd+Oxm4WOIv%<KS<k>D#r;jTSJ_*4bIsFRvq)t$lpkQ0IYa*XSEPywd!fF!w6rq5ZdV(mMfdw%TiMjYw7EOQ$5{^B|-GHlaJOKlSGH)}QD*1BFSQz@#t;bd@$eu?Hm6JcR@=H$Db@ZE<(L>NE-HUYd&jQpwE(-u{bosXZ_joOitFsAG!wSzdc-Gi8b&DV+ew`zN4Upi?)cGv)9s5RhPAr@LimxC_vp#;2(csMzWZr^zbyDjq;>g`~Y7VqQdLoa)k)Ovm=07}7Cvz}Aj@6S}@U#ARPxJTY*azfNH523Y!y00*Po{{m&{ZKu?Nv9nQ{a>)@xy}*U}6d<k?}Yr)|vJ88;=v^)V^tuP#b;gzXe8f$y|fG`bEy#V%`XEsp*B%D<hUC)c#hRSVoLSw=yo7U0NcxuY3{#neJ`N4F#DL=M%!?bv<#t+f(lQJp`gQg_k3y!0YEWdZEdeIBJWul^}8X7W6whpJl+n9oiR~9;iU2hYyjQ8#*~9J&EZ;<b~2I-L!(4C2q7AdH@0Ode9}Tl#2I5AgjrRPq?htgb9Sp3-L&!Guxgx%Ufrop>!6tks<{^ivueVuCwIw3v(&6#La1J1@>!-%JC?Lfo-?Vy7-<w>r4WKpbs7T=NC0mH%c=^MZF2g7N(#eLUlK#tOhwsaFZ_42G|p8oo)a$RntUY*-*N^#`M%YDD^J<xq(|J5nvn@-!TP~^g?D)6STM-jw2EMzU}G-sV)xbTdeKsoG-rrFX7);?(@F~lGYSM5P5Cani#*H3K7UPr%r!`KM$NV-8G3SoA8hy^2fO`(qHWg6eIDGy`)D;pJQJ4UaY;%w<LyPRajuU5!aIDLNo?~dZ+wr0;|i~51r-k^$GuxQ({4ISA@3&F*(VHKWZWPH<vbO2K?QES`f8%ixGwEjCx=cLN`~I?g5gRc^V>4LjdFu8dL?jqUxIqlJD2-GVeN5ioXgd2|H0GSoC;kd$S(;DB23rF#*noG$kYU1a9WvPzlibQ91YCQrFkWso}v_Vv8^uWmQCVfci&r%4N{wlAq$fEq!d>7c=@Fv_J?I7)|Qtm<Lk0_-7+jXKcC&YH{@k*4oMd2Nl1$Fz{{TA6Y0-qPqeHCwA0EsACcFS8(y4{o1-h2VF!qK+MI6f{fGHWqQX*$#xz?b3dsdL6d4$%VH(3+L$}Q<a)E_oclwp&a8s!&5kXp3Gr5-<N=#O{aO;Da~%p|=RaN?JUVs3(2*2nyHI1R*t!EWBlo9uUX?}zk2D}tgj*1O5U>C+Q_8&2Vd_QanvT(o2#1w9Dg0sJY7G73#19uR!Y?F!tE<LYCZzp5C|)y5cB~0eZWdYz06}sTi|}w4m(N$&O{lB~`fQG5aQARTfxIF(lB63Fpr!y5N21z7zK9SNqxW+gbr=>~^;}=T?DZRS3z0=71C$cDBxykw!9wt0Hz9p9CodYZcu7Z)n8O(vT#KNxkIKM-j7pXiEcDu;qp)LqnSd(21yKrFhosj{|LElYm!%HpFIaOdZ6rI<4N;#x70pizKV@qkZNb{H8X!(6ouS(_Yse-Q9M=Tt_^el5-uEEfJS*(xFal70pPW?|WGHo8w2f?*5zgyRzQ)l)mLG(`4Rd?dA_nJUe_oN22<OGS=HmRD*Jl*G+D|Qzz(%5(^TD3|0hnRSqWBC+W~I8rhRgzWfS{EVRUrsf-O%resfrlve$&ZVB{S2sC2%Y%WCvKC-ma?8X;-C1Wd;#A(ZSjhSTXl5$)x3KPk{*p2bSXF<4l}4+O+3>lMsMV4gn66e_3Z@8yD<=tSIYd>Y|_whERw+qg{RhUc+sL*37|yzoKgUd=^54aN56@ym7h!kUQg5Q8DjCWyBs$6h#*O68e~MO4{61uJ9q+>k<${S~1;7xR7jEBe{X&x+guk1wT`^&(L{M+8*a}gUW9FbxnHEf>U?kL~ATdIpTE+mA$x|P6;YJMMz~J64hh5fBjz(p&|gDEnLyo<T3tY_&AjdmA^H7jS`J3%ejc!=3CvQ<5w2}+bhh`n>_Q~|2NxX-2<oz2Wk_Ympfb}M76-S;L&K{nIPEL)_QvRfc657DjTNxOZHpiSAf|%YTI(42{53e6`2%$HT5bY&&p6C=%G85Yj>nH9^<qw)H)`ShAV|?xRXffSb2w0I%W^hN-7|y!?PhSc#|LTQCopG5A>ODM~-*CMTf7JfE;hXFiJ{`sKn+9dcS2yGNyW0dU+F{vd%qTfZZ#&_E#837tK2C(B^)7#Q~b?>a)5vLNkN4{3U2vC4E!lwi+8e#Px?Y@dB$4PKfgMzczHX=>KunCInieKa(&8S6T?<XwB_=c6w>>olQP$Tk?^@z2>0#2@0^7tyF;jA+b;NLGy$?OfJ0O#$nYrA1i(G>GPj+T+YxhGn21WZ#w8ceGCtuxdTSI6Wi^y{8mAPX8RQ~cL@UlLdAW)r$n9Z)<Sx-K5eDFr~Xa?A?nF;RxQM*oCPQ7C9$OelTTfaO(z%n9}o$z`2R@&q`xi)r}Md9@7}~<N27PFF>g_t)!+^9?oStHu&rnFBSqJO$7P|1+hY<*1uyh+aiaoDs#gON*X2#K0vV|x4#1n;A8{4!u<2gYJhg*4^F+(A-{#JVu?`#16%Hffx;wko_9zd1I^bryminYj3<Hb-CZA9S0o}fHOdpcRRRkLH{_;-l$Pa#(uyh9dtH(^n8GFsK(hK-5Q#JA2ap}3h-35(%{Y&iDgRKkxwj;L;fiC#+j@B_`K-NzogBJTCgL+wVnqV{mX2S(S*Zpk>1!Z@pDG~7Xmlx4cZ%#&}B3LC$7fQ7W^aFFSYvHH@oyfHLV4!FAswo<|2^N8JRGdpBH8f^`0boIRyvFQ2@1<;!$L}re|ImM|$mF>FEr2vSLe)*q)ddVujDO&PnN<mvC+dD%`V|?)Y9`d7dNh_l!tr;n<`;AT-h-;AC6BWOW-(z5j&4yTCqdAy{$x!C2F0(_%-9}460?-+LJH)pTUD=7PAjcdz63Ug0vi~o^$}V(UA8>NqLajRCRV?!zNU&HZWDpxJ%8^TQ<hwcRM#%riK>VI1jk<H*@5z+b8OS()(-|c4Or<Q?JU3mr6I38zd;@#AlfrsWWcARHeuGHuF9*GBGOlXl}+=WfRkjJ(-Or>En60x{0$mdJuNWz^Ms$=H01)!;aiEbCBe)Dv-BW6N$A;S&MgJ#V56cn%zR3DQ#9+5X2}aAtje2?AwpDpdOiKBEb3dLD2w}jj;1J|>Q+`p<z%9R@aYH&*+!}e%mi|m1FF%af=)|uid6||&=J2!76*p)s!TFpX$?yr(giCOJFf*#Bp4@|#eT=v^5ClP`n#4;@2a5VAMWN6WldELdupY!3)oHJs)Q60``bYe{|y=43;_OAZ#_o=(S>0KO?mcoaItH(egUZ$3o2VDltl;0c7m;^4F$J2OXcf{Q@#+BZealp0$&UT0d#<el41fH3+?L_{f?VkQv%%!U}BE|%Bp=;b?@6kx)?Pi48yMF17L>FcU9s&xS_Z@G5dno9)Q)I???L2hJnrDB`Gt0E|1mvO0z@hUx7Iib?#qiMSD}|VKwSPwm*aBmJF<@o%3z;)l+ATS14em>ae89&^|X@D3@UzY^^>T256P5NMIfN%{EjGai>iQ1&RHg@I9H_@B>3^MQ$ft7AG?cNt~5BHf!I*4Nj$8)t)37Bo?5M69>CH{=i*H&mRJ_k}mZjHHLnlijK8CwGz~O$x`%9IJrtcIp7*w6n1j49{1lnA~5Rw%tpBv|LXx`QS!R9!C{{aECtOxbzRLa@^yI!M+mrQg5bN)Mz*p@3C8HE;_wr>cx$%cx)ku*T(0e70tg32&cjn+K-*1=bAC|ws7<%{s~z}5edn0}o}vT3qPHXvctLgn$FuKW&ZO@{k?E7xOj;z;@Lq^Hof0krcDxdcj2Om%i%kBzmoV=Fu<d7v8xnW8A(25*?9|OnC5K<rJHE1oK(Ey<Mdsso$?xF2)~C&PYT-3-Pu_n8MD7}Kh(#wrg+*m40<>b<0mvc!U_@)}eum6?5Fs1EteGeDf!Gi=lN6V39hWAJ5ka99haC7G5LCpv-xIMmpJ3x5RN6mU>bB85;TBLzN3@0cGMFRPTHlSoj!OppL3IURx`Z@<HXJHK1s>AAB!fyyAljH^L5DA7))FqGgZ*!6c<u85QYSJ0Xp+=xj3mFp<babTl3m}A&Falr-^Z}8MBBd4wV(niwPC&L!NR_8ji{iK@=z}|z}8W^G*mZ$E!bMqrz$g+l-dNiN!LP2@D2i=E2PL70;12>oSJF4e2R0Qw*IHfxlF3L>!`4K!KEwRdk5~n53>p^n!L8lpY1BsdQ<KhpA@5UCCg|C9ip$SG!7Vx)}ZV*;UW;kei^~%qv(kE%7|L^8#y;a)*uJ<wG=mM<>g_<Z9dE}(^!O(tsv<~_Qr_N`u4?zio?njmZ_?@pD})Mda<?w|1AN4nQJXlk5S=h5h&q_t}fjnaMrh9--m;+8<Zhv@M4Rq1z58{JEzac3ZD8N-y4Rrj+nb59%7Rh8saRzfYg)!54AiK!PuDfWUTO*ceB1LV%Qy(NgWY2?6{kg4wyj#>sI)T>bL0bI|?}DVK||3#@VBuj%wmh(gG@C0Dv}*2|i3CWhkl^kxK-lAo`$^od_oqf-G75HN`P}O0T4Mw8r?9!n>ytC~6#RWZ&`<*w0IJ^lIAeyu&TEX2?czdUP|_Wou`Bl?o!j-?-<s5pJy0?+C&xQYzLu)BBq%-g^lt2^1Vf0K<i9q{Dr77cl#~1UqTe>dvRC+}t#Y5BwLHvJ6Rc91VmJoqx2AMwEGQ?&vOeOa^!{C@|nk+TAm=*`KYL`(9M@ZAvBtI|BH}s?N6{B+bi6dM}9(1UH)C=Cb|x-Q1{&jkP^S6Np|LBB3Hi^Qcs54@I*nRkewN*B-)icyZIMV^96zXrAiAc=n$9xAWL>)ng-z8FMw65=?%al2)q(Imau#<uN1j*hVV;FlR<oCbKiL<=x-jD<mXWt{5E?7v<#@`MFo88y3_>DbB48Kn$yLu_Q7DwVMf^bboNUmiE0As{F>@XIl~tBITxsg_8BZ8eW7@IcV71tft>=_!AtB7EHS4;$L(1l|q^UfZ^4R6;3$)(=8y#w6gLyVL_3nV0jsKxRtqIQx1sqBG()#b!+NLPo%|Byaixmdq?%2n#f=CXj`n;(2WiEG=js1K;kDHzcCCisLnIG-Wr=)M8WQYNqbAW$l&L#X_H5_d`dD!9+oV(D_$(>jO=Hia>aeHH2q>s)qtkdo?6CDBMMh<7o|EX9=6X16vn79&i~pSj^`7cD&IN%@tTc>gD*h04$plhgD%_>f$t=xyr<`0(RnZSDtP7#rW161p{Fko3B!!wYcXSL(H{=mU_xtnD^RgN`A>Z_i)Q1W(IeNh)&z+foS$IopU899NR;{y)aiecV}69+0N!GZqQty80_YqE5UkAjOm1Y_I{33`E#kX$&Yz6?DWhTp;yXC=C#xuyGAjKEMs7i5hpgU{;BVa?ccTVeVUyQ9bPNcGOO*}BWACIc@J*>C{wHo3kN?Gdl@~wr^~O!H=0)<(U9NA180wk-RDsx)ZN*LiY>$kzO<($&)p^p-3M)bcG*T1kW*fnZ1xZXc<Oq0uelLdf%%COcKi%X4Yy&yN_U|C@MP05G|67{}8IzDXt3XD7F+xk628Xa!#aFBvS}IzmaM_VS1(gt~)AIi?+3UZ8xwj%@QR3EWV)!Q=-E^{zHEhm@()d6f31Q3VQ1b#CWM4XaKlorPYcGN9F{;&b(DQ|Rg3f4ob04brpL^6Dmgvwftq+I)pyWi|E>o)&V+YPF4rV>2VUN;CaE=g;Vw32L4QS5}R1=)?BJ$xgcIH$QM8rEa666Ix@${zOW@kBTWYDj-`5;6W9~L8}!AK=oIea#9Awe<Op_8o}jW|FTJa!pWG~~ZX7MrJL44rHs7udI~8XXR$WL#&W?~yERv%+U1#+?2vJMLzcRI?=@$R9w4rjM)ar#@goa_svW8CRI%hxGlUE%ox=eMbFAPt+XLi^KF!8<aW;Su`GYOXBLCr)JI)6B?LFZ@9tQjip**8~z+|AOpo>X4&6knr=BiEA!KlQR4Da$6;c;NiV7^^tG4y`0-JU@=_0PLx?7cT6w4L=tmFG1F7#!Ux^F~h)aw}_e{Ms8bP6E7}Vc+5FZo+g?O_k;*yzej~F*i)y@ZiQ|RIc$2hwPfGr)b7lLr8f2YU>d@UxZwm*pWKCx=%{3ZT$#uFTm+|bL#((ljR)>#*)eyYZhHEX1ZuF6&Fh>)a1*StO4^tWy|hMb<rE?JL>_Eh1jWoS)3&;8L4AOe$GJTg4ly4Y?SU28E{fbs!-)n>i{u1O1cOGioo&>WYJzEKcUABvt;)+8ixEV*uK%&$1Db$2pZ$wq->CA!go<gAgTs`3oj3QLz%7jr5m7UF-rNac=8OAt<+)IKg3NaqoUv=Lr<gbkk>unHt{cI|^bF4BOk7NllF6_nWu(z_dh{aK|mwWf;0#fn4>CLE2CbP0OY$dKf4CG+5}t69On4oWVv#}l(#jn0+Y^_a*{VJypOC$Vy?nlj>R0g4H?RybJ+2wt=#e}-3Q%lzW`Adfflz3&N8xjR>bp5q4?{9xg-k8yu1+V_&Jv**G&?ucD=y3K)QT%|nO)i{=gwI%fewbq(A$x;D*J(`^TYyy|6>WH$C*cQ)ltootTte`$VQgjXuF%mA@W3`E#k*~)}*&VPXgdE}+oc4@fX(raT15H})QVfi@3&W$U@tg4lMQj-?&#EzAi)1ZxUa;_vw&TDY+YVG-LBCb^B=p8eFc6Pj$^I7x`!)Ymv;&!1Q@D-VWXq^Yh6sy!oH**LK?7B4<-)ar1dd1ELOQ1qa`Su7MNR{u9YG@%<rhPvg!0MiwyK`RICs-yw>Zn9RAaZuy}^4~WfDnR2X+)uT#GzHmPwoB+dgyRGFD-l-G#5{RZErz7L5DOJc6m6sIra^c~bEup6;2X)1ei#OHJvc9d-Ie&A4rHI>Un_p3}7wh;*&ny1-ayaJuk;vCvPaihI4tXQO8&O46`P9S)%haAdpeS#@M?Vit1Lk!f8RW84bG@BZ#;GC-W2PSwNrvO^*v+V^wD(zpbLGV5lDfEdF~d*k~di>z~u?@BwNinv~-q5En9$zbNPN!ilO5INhF*-7|><d{IbCkSV8?j=C;M&ns&B6n}(l#t2Soz}PTpCOLnexVzI>Y?GA7_6&Ml?8{T5{pl5${cqz+q*cBT@hs>#LuLXG}~Sn4Rk6?Y(J3oP$SG$<>R=f4*DChn;gC-S+&A~2bx<aF9INL;`{xdeOIOIR^iWCAhzH8+3T7?jAD-0K-G!OXb8F&^7O+z)pj#)!!4oHmch=pr@gFyKg(;umjeBtxzd9v?;J_u^c=NHkKO~UP7i+I({zTVz>ioa44<1}sdXQ%+JuEx5E;Wl>-f^w^q?PUvEpN8QK3Oy$4LOLF@=w9mQv~>t|Dtji0EFe-#ICjl0k@vi7x0*^+feyZkz)?UBZ`x^{s1o%!d8UqvAS{h*SeqKg_QqtYZMid65o!6+*$-D)M2~w4o+@t)h}7z`=ys*d-K{rY$UXJ!P3#1j+xZN^$-8d#?<n4>7^!w{*k~pl<--0_Axpjn-!F`d4SNS^-2ow=(PPMLaa+hbn_0eUOIq5*==W965px_A3lKqz+}Fm8W=h8#|7X583ruYk?Ur$w-Nm^(xGKs`<zkO`7diI*$s^Ck!%sDI?i;pQl$@1ur~|qb7NXIHBx>GshSVe3jV0V5Zzu%r+Oh9{>7#ui^^!4e;pU)a8DbP@M`xRbRUnUWyvkWa$9a%x+}I9X}`ro}N9Wpp)yqqe%rXO0wK4NBYcPsCJ_@cOb{yLSWk2fu)VK*C+Jof^<tO)4KzWi@eiOFOqD#O)fPhwF-ULSy$e}gL$bpp6(tl$?_Tx2(wdEA$7<ul2OU^Agr{!1`W80oW_ZfFSIA=G{}tbP6~401S`J8A-%Z<7M|E%6uyy}I%sysJvz8WZ)h4&9j1cdjTUrj0&z;N@>|BX;eH$}g7*EcFaXK<Jk%-;7Lb^6r8*cID8uL)`4!xQ$i3fXt`0Y}fNY;q>exKH6LP(;Es@fDHhqY&+1Y@*(M1_b2^!>MB}*7)o&RIq7}C!^6@~%LF*uZa&+Wts`0Q6Bl^FKIYRd3nU(^(LLCAl@0&exdREqTgItinbP}~XfuJDorJ3}AlZUQ`~RCZw#;D@L9$`{ZY_~IQp!?TyubN%rlRj!CyKEJ4F4;CERnbbVCble{m1Q^dX`$bW?hFlQg)MUxU5=h3p!oS_(Yonto9aZFqG(~p~4Hedgz@qdz5rTRpF?AI#bocwMSfm(j=sz*YO;5QKvs|pQ|4`}y8gRh`{;I(uRHE&FzWd2HcEC4(?<1k_HJ?y>n3_<#k<WsPpt+w_gm|bf0aNg|cQDDe3O#cE30{0LRwwVIQZ{n?IL>$#7b9h3*R;S5Fxb%e?*9a+q?*$G1h3_(FtVf<SqDzmsOgy%aOWvTqVUP@c1UEsQVjQg^jyp-!hA>wwE_V75ILgIDgJxFA_d&;(`f-%gs?inSRo`59$lXfXDmI+K4B*ci$7`9=i@#o*4h<4Xm(#b;Q!jbPP@XgHngHmEwn2QcBmpR;Wd80fgXa8p**TQh4KjY0QsOinEqLs4nh0LuIwxN4utByvY(bf*XWabmO%d9tVxJKc$CMAkuV{~KnfjOk;Lihc<o6U;tawg$u%p1uU53tni61wk`yPRJUCzBtu}%^(4~P2abFcY@hS+4HEU+s#VLUo29b;1nuI>`VVhshUDKD_>iV7eXkcc34odWQO4Xcn2I1vVT#1694B${P#YyZ6q<-R7Q}j9bQ=~(&wAz~#T}00z3gEYuVU*SKPB!<CQO!0HH?{Irk@`GnK7E?xkTJKIe*i`&1TDsMSFS7Jga4Txxa2BSDv~YQ#=9$eQ7y+U(JZh`4ZTKPF1DED)ka0DM@+rBRY3X2z1NIIk*AZQoqomykispy!zQ2o+5e!GPsJ~P*eu63?A?=mSAJ|QEflEhD~X8;QU7K&`>@gn#YVv_4hDj&n$&b4wXai+q273=ikfKkaU}TUB(u4>w1B|(y_bZeFWu}IrJXy@G$V;n{~ij$L~5w>R5f!9#*bGU8)x@G_vMm(?{WU$SlDe(%n#VS6PU6j9a}XjZk3paLF08=Aa$-`fAE(iFmNxsBX(MO9IU%_JW=eIP&A*nJ1t6pej#)2Q9SZ4WC=fNvO}Q;6-3XlS5zg)9lIdwpW2&(q=X9ADN&OJzOq}(q~ZCB`Eh_~k!C#~E-8K)Vk~$J#3`k!2Rkv;h>0*W&jxt~Czunyf>wXo@*?3QCgJpAidNZspBlVc<`OA%akxb=Q}TQB?Zl?zOWtFKW`YKe07J#%KMvrB3ZzXZ8q|Fj#(ug30h}bNlbNoO*3mdVZDZiDP9S*cm{9lTI=vZun$&#jq#SfYl<HE$Ce?9@H1W3myni+GaM=PT@HWVV4d&8Q5a43JIuTrM1A?TSphLG-F9Pm53NN!tLxbBjd6fz{f9U=2dxC+~P2&rnOCxp4?u;<1{ZG7}F9aleNsLBsqW6dFwp`UqCrY3P2+!p{cq$fcWh!PjcsaaLs2+Cq^c!s#MW41YL<=g^dT|iW9W@N|F6ko-k&4)^O`u0lA?MynJ1n&hfYi<}Md`aLJPu~%KdrGw#g}UBP*CM4S$|by5O@XQgpn1<i1o@di?Ixqy9SG^K7yiWiy5rvxQ3@GY<{o#JbB+)=Mxs}c7mBQ^tnavtPXf;0rNQ2_PJO2AUhIJ`*x$ewD4Rf!JT-4Rn=!#<5WD$QhSv<zCBk@+!r_H8Qbd7qw*4lx3Q{|+ZvC$gx_hBQ*fl~OppZj2>DY)iN=nb^n3yeU-Xg_r>}lmd*cC=<W;P2btn<Y0%;V=YF&5v1F;H73hVkXCxz3~QBpOJjTPs(3dDkZANGtdKCFPL=;(07J44*_35D_$&VyX=4ALz{lSxT_tq+h2j!ASnIvlKdBk=OyeAMmaf}owHjIl{sRZ!z31r-q;p9r)M0&0z989xwhIBkFcAQBrL>BSl9_%sN1e;;P#ZvPy_UqemN;^uS_5e|RuHj#B2<XPmc+_Y(DN^hA6iH0Nu000mi2$=zY0g?exrS?G-fe-=&>KM?3MSIyuAq^lyv4K1wUzH#NNdiDaMS~<wlMj_tfsD!w+3a%}Q4LXAg;X|B6Ei7Ym9&z&Po<g>oC>xgW=KURiRdTDAleQv*riY|6VXJWu-u-mtqc&tjM5b$h*c&|ro+ihsM3|ns;Ik<ZN1*}uya+DZD4hAF)fy8+JsEZ!9#_!nXnw?fH5`m^I^^m$I9r)@{Db2>2|ADhHfv<3>d2RJw>iMn_eH^!S}NN-Gbg5bZx~v_}E*_XwrEH6VaI&jIvOLn`ZM^ppr)jo+v>Fqd;J=EcJLMPseIo)b&Z%Y+)CjDnylytC=Z?3+*w*pgB9H9=A1HyuE$bqVIlx`#d_<*3x{A3qy7DmElo6V?z~L#1v`P<Z76vje27g4wM6v$z(J%I9M_n_qdWdwALKhn;&D~Vu$C98?x^P`J?Ur!vy=Gpndb$7!Sssb1Ac1LES`227zJS27ZuKkvyO-jF=0v$*SqzJ)`chz8$KcY;0^$%dz)qsu0U7VoJEfUTjbx5{qboqFa*BhwbeZ`+$h9u2whJ1~=@@;BIM$PN8}~Um&r%Kv8-4!Ps7-Q*d^pvD&{}ej~yvhNChS9+R@0`Rm8UNOg#mK~^v9g-oF{GC1DYlpu_?8yeNxrZzeq7Inm}c*7m++3NCfSs0i7SYOqu;<fIkOaT{=b?Tz}m63daTrMsj7`VE)T(&);zBZecUaiU_(<xmZ@o)nyDCHi5EF+glUd&mxTNkN$i!fXtny5Vwjfdt}?AB7Wwrb2RKJx`GXwNU%iueuNXylE^&YV;W`qtu8C3)R<a-z2F)Mi)Rk>rS%cp7Y;u^jrb%Yksl5M_a)bIs1r$EPLkZ#J7}t~tr(`=>_sPG@3o!sK64@SQ+08DLHbsv?vJSnaSHpA@;18X6iLZ7x6bw=sm>(7og9$K0H`eq{e+mhnON+=K7VxffxxY*8uA6uC@`ftY=pRT)dNjfO~dX64ad-?u(`JW=DeS5!F1ZJ9wns>|Q_p})J6WnpMX#|36_!NR)h$GWbe#FKcTdxouV-y3uM*ZSj}J^wIi3W|Bg&VgF*gvCUzc}7@@)l9^=PR<I6y&w@+B}|%}R03$vjQ~`ud+*=R-7$r48NOQomQ0MRG!U?uAlneAEFzvM;>Yp5-bv)xpo{UpxdiE40=7pA?krtZ9@PC$o`h@eT}TwEdsU@9L3t&(cF`S@lpBaPi^Ud;FH9d9ep;MvP1bybo}S}vQ@yKgF>7%%%T(?Ax_Vb#sLb-GuaZs%B3YHevo@Z{TAq%n`dITrBakIvn-VGK|J@6NGdJ9(eNcm-OlB*YOr}|2KC(Eti#TXx5{!siNLlfL@@z3@v4jKS(Ac0nXZ%_KjPhWEj9M#m!6FYD8XA#fbQ?F{bZ<5r4W-dU%CuwZNcNROUI+~gkTmC<W{5gUgk{c-UlT>M9z1-c4IWs@0|r)Vz=4SeBA6RtBF#yKG%J>(sUiUAkoYivKeoJ0jPavtw5UI4zAZ}>aLx#}_YxLLtn-HoG|=Y$0*xKRkM6nmVuP`HD6nCF{`$S<-`qof+|T?^zT?*}`#Jgi&o4i^NB5w=_wD<oOK$wOC5P?WV?*Q@9gOkgYj)i4{&M-n{s>#Yd~WUD`Q2kbmo3}J=p7w||KO9{kDFuJ?WE*xkDDYxf953VB0KlGz2CR&e(&Iu5WaILVS8?|AB?g&d{Odq9GRWthRhf~chWrvW&GBjY%RSZM=2xwx}>3{gAboq!tjsM-^<v{Hy@Ag<3i{pxA%`yI(!oj%72%zeS7&JFPF_#Xzp=z&|_SN&CI;=o!MJsZDw@he|Y4-d)?xM<0mZ&xHoG~X;6=+2oWR|5{rT&LNlS6kVN!?#HujuR1TJbJV~T;#0QjkIzZm(Y{v&g6XBr`Xt*B&*Mb9qfpIXC1qh5MU;)E@;>uC!bP)!Iy0|gEkCMwosb@_}h67e0k=K}URG|qik6IRWv2-;CMX#4mbUWLrECH6wtdyAPwE{o@!%zSm9+L@#@n9$r2}NNb3jRh(DTo_fN<mX4rP}=vt-_?G%&VJ^+$@j6)kKb;tpRF<jIxsAL<u7?i>}&waN2+{xjHjmcftwDB`=qP^xYTNI%W_J_lv(aVlGjY=jG@e0jtRixp0^<wDD|TN-dnPl4KAGwO-h!cY5S%0F?bZx^O&gzUqp&L#5mH>>>P)f%miKZK^dX!HPywXIXL(X*}&_B5lotCg{CehXks@hVYyA9PQmEOS(`Rm|_dpR?6i?_A(#K+7>Z$ZRZ7*js!s4oJ)e>taU0SK`ipNV(F!Xdm3#kg)xYjXj65Ag)q9qF#S&)a$bn|x(Jh7|2^R&B2wXPtn-R334D;fTPWE*<wbng61RDYh{iYAaB<BaekY1~U|{sBNYGnfSXo`bx_zbW=6gS~2R{G^MR__t-dEcGDigCA`TBUuIlJ=;FH^G4A3MG1iUFUsHC+y8`53x$30Z>IJ=^lLR2j^P+gwibkrX<uX>#)UZn~nYWEdlik3tfzo^+%N`Y%xSp`@KT^{o!H(N?9Njfwj-8;oFn$O9`wt-gH!Gi`V6G2CYO##NEj;yRv&42m_&z0jUY$fJe;S6BHYrwY!~C>+{#+oef7RpSFuoy#aHECVwu72S{FUdSFb68~-cfVG!SP~yzs@t0H_e&YkB)Y^Ad9tO3wV%DdDz=?rMVR%dxd<7f6D5}PL^3aspQwF6<+~}~ttw<Ffg+U~BIXCC%_(M;e8l|ixeV_b&hobV!hH(U~Eaxia38BhdQfc2B<8O3n_+XNAu8I$jApDb&cA=VI%=&plC`xbTS|3hrNq>Tbweji=>HimpneTm@oVv!bz&9P8mGD}L+^21KWc5O_QVH1z*;d4w(ZrsNigT>rk%Jwu&H=b0RfzLXB7xMQriXO0P&`7sw_AGN8@GBbI971gXDbQj|06-Xc}y%@J5W19`6~liq#Za5-r13jcBv-VPGDx?t|?N#bW69GE)SM3MOtIiX}`CoW50o1@LDHA!h8w;hid9wxDQrDMGg;o2m+SLxWnAS?}*=XmYBVIdLW|O>>!+v{iba?Zr7bIE^{#08fqgst*{9~UeFzLWgCkOVDaDr(pVRP6-YWWA!e0O01zhDFAO?<|1z0N@J%~)Mw<Fp{T0Zf{VKf;b6oa02)xllyk02T%!lda>%qd=N&)qDOWz<2LC=GTh?h~kZBbpHf==ouNYcY6(X9}dsR*hPP>q>6iX>9JWt)_oWuz;03q?Tb0!xv!JCXwtji%63?r~Z}O#HP;h(!<9uFT{*{*bj=-84HV0R48hn$>FxVi0*5j#~$cJ!7f6HCln!!7wsWz(NnHS|DtTi$-s$I&eczuqHqc2cug11Dw6!1|Z{DUHH}{)IyX|q;|%A2W$<mMao59{?_PM1<@sdOl#@fdVocZhuA=e^8#(Fl#u&-FE49Z0*MK1UV(r3X2e5l37NuXC$<dEG4~8-^^D~Y_q5q}@ppSqJIyF41(lYmYW?Veq8ChKCv6B>l~dTPv2_&@&wBu$|48l)Z0uy)Nm)gyuNBFPDHf3@s&e7c3KmOB5VoR+ct+nA5H%Ftpjg_Bs5vcb>dfYCyPhNPtUM7ctkGSTb5`?%{T4959X_g{;|>B@_?VO^P!4n>M(Y6Fj9SmA*&;v0A4Un&H05^1f3vn<7|v1LfCG+6g^u068T*S+xUC5;?pQjqTvfkdSV$}sr_sr_Gu)Uzmnumi-;9e-zJ_4ZEu7)D=_ej1f%zA;?IcMqdXLSPA;0bswMnres9^|jD*cK;HC4nXC-dMYS2PwXC#kIYfet@0>*HP<|H$IcDfa!u0*4>BUep6ut@XR%@!ZmHV!^H)j!{wj)#Yy|<9FR^b{@uw$9n*sbiLr-*fUd<o=ihc2rLJ!-!RR?d=oW|c)@hLftns7e6qV>4k8u(vV+?%6KEZ$U^z35)U_`qznqRwe-<AIo5~@;IW6<7*UkBh2Q$r#OWO<wC`vm%Bz5d2#HhBj|0zy;SxO%B(~@qe@d`O@903aP>I5rQf+K%6lS@0hnMN`Ls{pQraNt9z31CCS0OFlnSA6%8B{hrv=?ojQ0&#Dq85<gGvRI-RXH7xl&Gn-E*4c`2jScRGm)-Gq!O(t=8N+q_k@lgUZ;0b@5SE#5w4#MF@)wJigRXR=#BiW3h}Nv8;Q#6Bx)aKzcgg@wd4@f|Rr28pHo$HpgIM(<khZKJbFC>~s>gr}oPFg0{e;~b8HCIH$n}I`;VYRm<84xl!dl185^<y;1(~3fZ1?wLi7587MtBSN`eIqxM@*Q_Y|T5z3TxCBL5F5dtS(;aXtoi`nA{y|L8VJIWVY0ETSJnMuN3f?TomEHklSIsOk06k2K`#Z1T*W?dkH}oN>bL0X>tlYQgkzRlXRBo+sXPRwu*Ou$a8&u<eChDAqi*<z1nq;1l3Nn$vN2-`v_N%8549S%Cv?58<uqQm^22bHiGRXdVDpUOA=&)eGE1Qdd&dQrXS!h0EP{hgwxkq=ZBR<WARpPfa<o82>HoiU~n-8ZBWjN6+xWI44YKi=x`q<De&b54FEH?BfTxl8I_4H3iPNb5V;3Zx$!*CO~Lk(SSc9n!dnD@Wzu!h2_v-FNDRDm0fpu$LhrT#-F>{aA#~H6kRUgITp@z0Cg(9vpne}YB0)9G_4W`TQ7lul>nk^OiUj~$JN*mXZQ)1&MN5)7k^@Wtpu&k@w*Jb?;9?arWUUsCzxf=+!W<?^`{D(-zy&=F2c$ExcmgE_d_tfB#q{j~dFPV5EHh3fIoIuQ%&u@?5ED|y`ID1@GD4Y*`0uO|3sj$^#TX&9v40yagx674Qb8P(%I^b=R|#$kb6zDFL_}kHB-Uce@Dfs<;?*NL1I`m8HPmSe&F}PapphODC&*L${gk=@jvi_><6l!Lcy7sB)Vfk;wQpz|9&a2&vf@sWG(zeR2g5`U1E(j&Nbr~*v^|$$xk3J7mHrxMER&LhKLD|ofh9@rx0T;cEY`_#1k&~7fhDk&Q!#o3n_g3>l2`aOr8Seb-;mqr=HQ$vIlP#m3g>7zAUmD*z;BiWa6=2WqTyB*v0w8kN4N1Tr3@&qn}_n}+Mt0<B7-2lU8*ssT5L_e1%)D;!iua*rj}j>(zRL#$7Lv3GF8y|`3rJq0HLl?A09#3xSz9zfWmVVN=MC=9{SQkqzP5S)<z*A_P?T#<G+V*8xUJ&Y0DR6jk8N*QYHpZ_lZ2cW{9brezSTqoUh{d$sReI3KUK}-4ctZM=!ujf80hk09zp2@UwCJzQd0LSkic$6acO4R}zh>xTJY9l#(*81jHtoiEY;TL01bOi+WH?XU?Ea`$ZjB|DZY-5E4{GYgyiKc|eEAm5rr7m98Ge7BOj9w!MVt!lm12bioCUdle3K2p9^Kmv6c7+HJ53ZRwtDujKLQbv0{1tFqd`8;K)heDi=%<vryHO`(yTy@_?xIGcvRDAkZ;;Wv>Ia^1F_Q<|nb@V_^2il8VRTLvs<gn;E?7X7PM%&HaN9tTF}b@@xDV%Y%26rH!~=OZ%vP(hF2obDlbEd040Aq;x=WXud`#WFLBRpMt%7rA^^40k`AidU>Y<9MNU*qeTXmfTvyeGSG315-E>+96u`qUX^5#4LI_qbZXfX10c)O2QDT-c}oI#w4b>>d+Vza~5_D;P4aUh+_+P1INGb#`DVB?lhC<GaIsO#OW@p#FQ{_A{Jv#GgE_Rg9lv{LWL)CM35E^i8x50rDIv9hre{R`j1CaY1|Sk*z6ZTGhiU6u~Eu|x?)4OSbq+r&q20e1f7^~27#aC=X5rL4$wnMJvm0I1RYo{L5CjUe{$dCcOX5bpDfYdnB!0oAyJ=7C(<$DsL)N`p<PJ^<@Gl;Bn>k20UHDNdu*u@*8_A&8-=b4sG3y@saJB@b?`ZUNutN%LIov3OB7sY;{L)UTt_^(sgy_x4L&4gh+`>|>ZQW~&QuR`PI%!m*=n~}|GMREK12J$d#SuEzBZ4l>k$;$k;wOvOmz|HOOAC96~<B<^o`4vo4{5*#RQHhBORw9P_TiqQ!xSe=g$amndaYPQVS~@wN1H6S+neT#v9PovM_>Nt3aBW3#q73_8Q}H{j$S%Igt4^wdtb%8l%?o>|Nmf?~pOa`lBY+kU7;<&jQY4O7qH?dcKfes8i&hc-2;I0AoAQRKOP~!M6{VL$sq&j~UIo0H4#hBPbPMIs-ZdIuucOlc?nVM?-46LcaGs4&eRX=7X1iv^f+cMoVCFmT~@S)<-^8{VbBR#2OP_(ue$^ZnHAzypvQ+k)?T_EpOiU7-T+%P9J6y#NgmQYGYG_f_S|(>Flq&Htmz93?In#kUQ>?bE?(||Dv;OCPr7DpT{Hqp4jn6u|^p6bmpN8fa`?kg7o7HA_ihb5>Ms5|7lXtg6Z?mN$8^@rBlldVJ>WLgsZ=HACG+^g#vdvmf{2+xYhx?5*QB#nxLjs8cV2rn3_Upl_<lbq<M2Cg)SRq4Nig3GSdSp+I^QhlvOAgMkj|FS>p64RWiX8B*ajqddoh5zB1^gs$;H{c!+Vl3znxm7qq7b<jTa^9KdVLs3Qf!Vpf$xV|~11>+W}Lt-4mUBZa2m)WtAh4lMu~Kp=Ww$H?T#(u;o9WTEaJ0X(TJwwH5YIJi4p0xXDyIk3Q*FKJ5AKW1h9mt{EA(2;g2Lw^ayd^N7y(U2w^NsQ;Jk7!765Vnr|CmJMT)-wMDhMGv)U6=tG{41CHiMo+k<lI}3!5)b?nQlM}t+x~AcKMkG<h|Y+N{3gc{=A$huoo0hMCEosL8_6$$a;Lw`~xGhbi#B$9mJgpt1YvEs%uOFp!sqOBwL@pLpZUoAP5#MgcCg}n#L(TQE14>0qZB5ZQO;i?v`O3ag!EKh=DG%tBvvSOiy^3qH_IuW4|=-Ju9L#1hnTatzHMXZxVhdb|rdHLg=23d5(vzgd%MT%e2zyTd+p91Fn@spk0|ehao|R4P;AbVZ1SCXo9`d9i$Bv8w}_&;X||fC|SrQKI|xDN1Iu>-jIo$Ino@LD6D6ih#msUCtgpKYLIp@ZgKFC3_QR7@<UKw5CDq4G%&?KE@jqW#Bx@R=U>huR#_tQ$0574jQS)7$cX&|``Y#WT0?CX6R0|1z?4_nf|tjpn18g)C#bI-OXg4B6x{NR;n~TIO|l?Y*wA?PT!T@OWHQbHB@Y1hAI#b9(T%Q2i$(i2J3<qHx8VruSo#7In6g;-X>**={i!qL^fbO$==;ode!DC+s{#+01yfU5-bjqQmC3Geyo3s59|wFe+?AU|xION+55aecoz3IZB4`L7TcPF#y+M11K2nf8!3ln{7S*z2r$={6*UE^6m)m;yl^5_~4#w06$E4!@=WmueMw1RX#}>RQFv^k~#(2{{po&2b@8U|L+R3E018018ZBwr*T^!oBP3e_QX;7r(%eJ|5wgus7+k3pE$8Fp5lNHNIV8D6oL3ViC0*Hy^(@t;O3PF;kE|lv=;<<57l8<TDwq^udl2gWj`Hq(c);5FHCb$xa4q=^$m1NMCjTULPnQlF38KLa0<;0O94~!Jth7+o(i;Itm*}qQIeSJ7D5<~4tc?|RWkoktoQL%tzG8Z2^GoovH&@*)#!<-V%AHL^1LfA(^g(8IE4Gm+<G;du`;0LVV$UqXmju*iSlEljLsOzXIe;S2EmU;vA#YHD1>cn~fvcz(guR!DY#W2-qWm4+9_Zy<97~!Y6V9uPzFGzIW^*Qi*FE(?K8X^U4C4`gs6T+`!)-CNnN)>K;*zLPA0@N0N?+X-D;yytO%{xub-US`RRHLd*)9>dMio1gQJ<^v+w&Qr2Qc(st$jcjygz38XG(;@@GdD_qe!C$HK$rlIm4E1L5=1)rNwo88WdSm!8J2k?=|pnqq$(usujJqYi3uvIK25?Ko-Omsv{oJrW96qzpfC}@)^S*E^^y~-Hqrl6LdeHXs!;k4Ze5`Ze&Kvl-F{hPUw5^27Krd0Q+S29m#)F43@AnKINTjs`k5r#L5OLch#{be!=8vBiv3rV%RmuNY=kRyw#K4U|1N+goYk#xr){AR@}R$@Q+A-Ihl$DnSF_=>APjxkx~|cR=YNrXblTJ8HT+rILIz~{czZNegjqH!n<cms(=1*?X7oD~5L^>EAvmI(dEl-M(D_IA;3@$Llo{0RIVWPJ39wQtpXxU7N0WlFHY}|c_j=7l|2IauLmeaEsTs?IpWm2jA)!9}CsA~qZ+wqYGvE{`>ikB>I4lg_gN@p?o<(g&;czqHsjPZNX|MnFEb%*PKl=aDZ_;1uMIS;)U@bKN?>v?N^t2~f|5G3hCa2n^3|WBRWRM@&&32g805<W1?4d&aqgJ!@Ly_QoGZt%Q%bF?r@QCl#?f*v6B`ynnXB~x!rJmIS4YFe;u?$9;KxrJOA95c3{`0@(K<e$ckDmQubvsh4fewhL^KN?FH4i&47gh~q^Z_r^Y<-rwF=;2|)NQddqp*YY`5vqqc!BKKX=+W(X~{F+i^MWDq)-17v5M%>2XYMP_LfflMFTEp1_u2>yOh*iDx}Jro(h|M4dC|^gY37BeNorn1Jhe__LX%RyZ{$t6{|tJ;>5{ug}bj;3ShcZVKffE$$Oxnemsi}pH5cD4ILuYJN{<mB4n)Y3DDr!P}|{v(wNI_3`Xh37tA5nMSdWDBN!a>c>Ark?=Bl2c1|_(UVoEm@s*Q$$cVy}cvToX)nkM#s2MD7Gk0NvVPqE0Wgc=FZ-Ep`nRFa#^gP1cpEJ?OKFep$_Q#CREF#U7n4<8ni-eB{U>dHI{I4LSOU~o6jE(?fL@2Xlk){U=ko4*@o#n|(rNNp<)}sO%zqFvuUnWFNI;)D|!qkWlH@fz}4FIMEtr{gd8As{}iblw{iljvIp5c0KT3;x3Lai8;HuLWid1IJ~<dH6L7maaCLv1f+Dlx$x^~IK5=dwLEQUo+Zv~jrH>c$c@JH>jS?%7m<he+Lptg|)P&mt4dgmF{4C9N%vilF)$K)GAteyISe{-^e{w1Ak_IfElLNz%5$C-}@<>c9vCa^=f?ks!&+uo3;rMu6KHa4(6=6OgM(m*Ru2e>Z=!LUkaR_F}}7-L<=H_d5{B@?MItZ?2yAG`sRzM-50C1r!`DX?z`cBR3^z3bU&@+O!2=(#wJD2nS|bkqm?xP1Q@Tx<+l&PNy;Js>VCSaG0(2f}>gFBAfDf)G)axa0l>Ie3kna^Jb8%g4)7RrfX}y25@o>Qz{+wKByp9%miJ+fDv%yOpoJ&h^KS-Wv%Wwp>6>#{L4vb)(OCfI~=3A+>gxDlwo|Uhux;!#SvEN{BY-$f0JQ9AG4j1s@;K;B(E=!e1|WnDzOR&JgdL5KP-2?a3W%tE(o743-=ueVn6rtJf7lGXK*hZG$AcZ$4Do?T$)$&BC9%<7xIpSAddZHM49|1!=dNoVPwBxT?D)`vpuiPQ$tnkVdvuZBoWqKLq@W1ly)wKJ0*)1K`V4^!8wkNI(#t?Pb=6$;jKW@Q6#?g6`J_V<p?7^;~gvc&LH%vE?WZ)NTyEYf!<K0LgGw-FF&CIrYvL2jRO(k&IN3v1;&V!tz#)^!wxEH<u;GbH5GSdv8-AgGj*YH+5^l%dZp!5G%Y<U_J;%F;Ww-UcI!zaO(TT1vqg>`x!VvX>|+dQX{_{|C==6eUMO+0B~0@WCi!G4c!w#Qi;H+@r1r=woiyZ&R6_s)TAo!;@IxH2D6Qu2lc2OXv0wQHk2-y2avQEAXA0vpH@%LmtKMM{%s`v%<=>)UO}7DOyB~wD_ftxe=7d5KjkHqXleuV(YSVxv;a-P^Krhb*q*1FB;d=iny2yr002We$anQz3QA|LBDE&epRr?XaFkTJssHktcU?P_@CK9|rg5<%`+t98J$E7pqkAC*m7IE;2a*xp<AtH6#>bl2b?Lh#k_|Bspz>y%3io^#zVl#qAK}WOD7TJKR9;(6WtPn1w1)vI5h_9--zH~)*u+ADilbO;;L>_hf(M7nMQCUykG+E&9srvEa3VGi!y_@4K9kRQq+m-;{Thr%z&G_8z#f2mDYii!@4L^jF6I(J3_XV?x0)lx4)x`CN8U;P^PPhF)ycZZ4bH~0?*^%zFF)&}5upDOt_dD2g6aZHK1ky}v-bX9N>WJ8K0AQBOaTH#0ac>6HELo>0$YGT;9;>{y;t)d+tlK)lIuQ*;NG+r%z>xvC9M=*cP#`8X-u5ORI+Cv=304N9;S25l=?-5E@iY;qFwU@)sx?ZU8nYk^Fi=cy*LUg-{c2los!->-hj)5a{I8@<HFjD6hOB;de#2}QU_cvQ`4(tC6qK6*$ah&n2Zq}$f1tF>)DXIruT)a7xqZ|kMX6(m8{vmI(GU2eEQEbalHlc0rv%knEECAaxF`dv&T{Z(74=d{=Bavs7`qT%jh{U3=B4~<z0>b25Cdw9KI>(JtvTWB3+F4)ijUM>-;%<?Hbvb3P&Ypo7`f+f%YiTwp%Js&fM$4B+zb{Z<FX9D!c#JDnmu$1ZK}q3AX)eJC^ZXANNF9Pb;y%~Z3)VkgwBy5<)j<D+Uiem5nvrIF;fyx3rkB8F}%S+oyJTjpJ^CC?B(jhR;iB44&I?GTxPtv?nZ@u1R-#qa0)<Gn=^>;Iri+s&d*T*X*b&*Pqt6OU~S=x)co8!Erq&E9o)l|RF4cwiProWC0J;19hX{uGxTipw)xofg(}oS;9x(}oC>cR;;w79s~}3pF(LpC)Hm*u78Tx=6f%GuF)`TRROaL36$u1>>hq3zv?>mt&mBOrHn&KO!3_^EcTIfi{wyoEQeBNn%?b)U#4?mzzVKs>@uN#cG;8fyMQB5u6$NbzWrr8ZGq~Yu^mvSi!@)$g6yqEOn{b%JWyy~mVj{@i^EZ*azRzbBnajZ3lwiA>sbG_BFJo*i`LO&|mz}VA%pp~gG_|^4h1&|V=j!uKunEo$4&yAk-Wal3X_(v4{U*;aHH^g^Cc`1%Pfqa((a;mov-8i*$u6sf-_Ee9pljVz=_H%0r*mx_<U!&woI+NjH%SE&>AkyVMj$LJgEdG%a@2J+3^!Pbqm$>Y42vq)zT|veZh_<5<Wjm7B-hnp03v~2`G{rQ?s<Oja!YG;m({#kMOBv3{cV^CZTD}wtz`O2;;X)pu`I!AEC9pz9Qbu}_6Cg8X)s8wOUKs}(@Px3YT1uz85oj;MXJJDrd>U>^Ie4+dNk55weK#LYmwb%H=w}F<nAQoTnY_lox(|<IqlWWy_k@T!*=HU{slm(Ke~#`4GPt1fae!_FS>yCAD|x+15*I2W2T?F9=cE1WV$02!5inje=KyU0!&`e0jx~(F_Hr4feF+A5vG9oxRj-)e8xR#d4hd)fOfrz8|uI5x6F+<kA{CmDm~X)k>lPCr6HdU^gaSC`i6x+?vjb%O_w0Xq#ujPB&47r6z0e|i7J`VenDGOCNm(uM0>%?qzEv@!)>G~n{q@*9k#jblNLgOt$YjvJ=(&zDBx8SOim-z2o&IFJKlmYSRiU8o_)r!2n`@ZA86kR+&Xwf953!T-znP)Inen`X2{t=`?-*5P!KvsBj|MxFE9EsuEg7BL<{Sd`^;U>MCx-Fcc3)|lW#1s0XS6}bAU!@Hgs=$bYYfWZ^bM*T!9-UAcTXKsKH{p4}hapm_!G6DjVZUDw%yCZ%lgHcu|Lo^j<YaF<6YV2AV=Xz0;;>6v0UehwWWXxYEFss<Ri`u#B;fn`y7&BG9kEc7Sd+evpDE+$AF?NJ3H2T2w;MV`-I}u#9<Vgox_Q%ixQ&JJ+Iv3PCS(6NbJk|ENsG-o91K(v6gc9K%(3^ewu)dvE7qMGhOc0`Pz#Ok!&DqGf-f)n+jqGqJDypR?SA;+<6@acv<WzQ-q4bJp9m#vgf*aPEO2TquCyt-&LNj+6#U_AZ3z;!(az0c80h{|3;fIokr(f}I3IM6l1~#}xA#KFzTjCY&o(5S7IcT?~$f(v{0%Z}gJMrx~ceGWQNp>fd+j?}{;jQDBjIsA%nI!J3L89>wV!p7@prHXTe1`=0}#ASby|5i=JhPGqB_vL!FcDTJKo&uxUr7nKmZg!7keQ8PQ;_L^~KoNW{83IWHY?!cumNl7j*kBMhkR)-U)xFLRo#mj;r6p>ytFh}gYA#WSS79GhHw)>7=>_~{Em-Hj@JnKrUD!M!3*=UUOSFosg6f6Z_{iO;U`E6?1Vyl`#X<btTL01W`W4$=q;u{dzv4QO!1n;>QM%v$B6rHPApOBDGo4=gd9??VUw_xjSV3P{u8`vXJ%Ca#?ltdR)M&8I^-sK(nb(5BZbm2J()5LSh{Nt-k+E|1!ec#G?^m_b|jyG~90n8KmzljBXr-qw+@<xZl1<()|eza57rhz#`n;B4k3D#Y)1@`e*$z@m$25b9#KG9DQRExlcW(}qLW7$AMWj?n2I%HDVDU~PB6m<vKQA{emQF=sIfnrqA5RV}a#TbpBnh|APiFWe}X~#1wAa%Zky#^rN{jD$=VcY@_9QeRZ>j9H<Lcz{){AXj~0%1DEERVV4xLI>1D9*KnWB0bvC;_XN#xvm1mC=L)646e1XGDl?15gr6;EX^Q>-=51XQO>8zdAG*7os7@C?n?ic5pO(JLdgsf1@cO^ozc2No~0i;Ba6&%m5RZa*K%`C!gYyN_|BZXGQlkucJiXjIKp;7CIcTUkPGQ7urgGY$|IT!Ebbk{j0s5S?&Do8=d<R(gFngJ04Ur-0STsi867%55|G*u+r1YoJ=?_#h4AaF<lkDN$<!}83EoBe>C56d6vdVub~41;xodoZoJK>!j}{8Hd(tO!xW7x6DL`RDe2*3Z)sq2E@KuH>~EIE4r_BF0wJH+OBsGpMH49(jjn*vOnMCEk=IS$#2X8}(O{~dfcfW*9*qf3|1AZ<$~=*)c+>>X|E5SxYJfgvBmL(fM!jDZ9E+*qKgTXPV5sz8?v$s~ds*Yrd51$l7L2+uNdfI$HcNann(<2}wX_M5(swk6Ej8I!PkTWK@g%J_%|@M!lDL`Cy9bYXI%udA>R7r3v~RYMceqHv<{QrYmF`mB2#trX2PckZ+Y97PG*0g&!tc{;US=2!J3~BzRGjMlXU+g*!bX6D=*1H7G2HDWUtSJF+^&TdA%U?t1j3?@h6{UyD8{amm>g>Ln=`jUl9a@B&$~aw15}|*zrZrn@t%8k38zLGifbnk%x?*}iy9a~7HLYnwV}HV4<6F8(>+KYr|r2xP^e;plE+z&h09Y^pqn1BcX5V86qM0Z-z|2QUz3=;F*)z)apcb84a{2c?`645O#Aym%fNGi7!)(p3`~_ZpO}EOuvx~plNj~YW=9*#9E&KB^`!LK@c{ZblNx|835~Yc#dWCZlUoXH3x+1ofPRooidAhVJF65LTVPu-PY|UqjZA@WQo=zUjlfQ4FV=666%s4xq#CqTbY(zhJZ@`>xD{1nV;-w4G0qoEJX*VOrqaxg^iWX;q`YHPv@zebC?iIUS9H>@TZ}>Fbocn>)V(W+fm6yx6d+LOORP+?NUkalrf<XJG?2?(Y|QZNvd9zfnu}h`4pw1^SAJw)(E=q_+HI*h^HXs8nv)i(OM;`deGKZn0GBA<C^?Wf%YMDw<}RT4s7mk>BT<I+TfL*9-2?uUiZzEjG(EkqJ4;0Z2PI$w(Y->=d{6=RoTUGj5-fLF-qf*kG2~UlE*z&S)h8`uGoQZp5;JlSw}&XZed7xQ`C!Y8fx8D@AKm908~9DLHs}S5^6|2yltSVE{mSCxc!Rs(_d;da#JMAoI$ukJ%zR6|6_Xa#U!LDHSj&T2+0;SExV$jF@b_rEd)18=dBg0M6J;WZ*DGTGsP+ovI>hlpJkqP|psgG{GAc}-FkVmlR~))6v@RYN{;?1XN|=~kf#n99fp+d~Rvsw*N=3<=E}c*tCicS9q+O~~HLDTz(&dZ3AXUv%utwAd5MS@FV7Fe~=vGuM2ZIUj5F6B&Z=m#uUwE>RPr|0^VP>^)km@jO&N@M5fW1D84XT6=t)`srY=Q44K<gk#r#6bS@UH7$HoODdZ{oaw%dRceMUsMi*KFK(D#wj)m@>38`4qgskp;M7*tQXycZm7)xV_<ZrnfD|)bg?rC`K{UUrEo$+~J+NVZiTw2#G3?%r^~(2un0&91gcdf1hVv?;qGkeFdzyqXcBAkVFzu*u&oSYIHwoGEBg;rnWzM#uov*G$1axu3i>lfXXW{cP`=$!*Fwp-vI<(Zc{>ZVPNQsl(uKmFJt$eNH{pei<+M3GRe9f%h~rNnI?J_Zpo$?GNsl~qN-<Gu~_tn<;}<~_kLuB)HPHR;@V>sNjS{er5s00yel1Au-K|)uE%Y6>nY4k6r&<}g8>~{Tv-i@F$34pW*nBP5#u1Vd3%6uh;(muV;b-QbHEzjEGm7pS~fsHL=HXR9N>zRG}d?|+WcMy2krR_8yN4ZXaELhm$S7OcA)$)ZAb1rC0(bL&Jq~&aSnHEK?MJz7r6Cu5l-I3czk<PUmhvC^Pt+sklZK5p6DC&rBvaEMMva$P#K=U-C4;DQX?9#`L`<2Kq_|Ti55(ja_APYZu}Nj!oILON@1w|Nz~-CLkg%a*ETUZJ*Do$n9#ZQ_eepb&>TASQLsj@4t5B_jV{YU6f%M6{5Qm{U#VDCeS|5g*>+!IADMIvz?+s8MLFel+C|SpLQxuM#uJ#`r^g)@AuA58G)+yGa|`_%a)JY5gg4mG^)o_B>Aa{wkOk1Kr!kwWgb`xZHqCx;VoLNG!eFh81>jM?YurJcg&WasS(9Z%FRyr`s^bib3%}~=5;<jqE$fLzo{7#Wb8Q7dtB|nc7W1Lyf+r;}=eZL^c6`aZxD|(mn5Ml1dfq6B8<ynUOfns3L2Yn@x_;egTvX9jcBs|0^d3q-3M*O)npGaP4O5V!rCw2TZw_qnr~ju3Onrcjs7mb6Be%}FQk+pZQb(TSr2(o_7>QdfRf78@Qr|SACdLUG9GeFUzXb8njw{;0Aw8jmvT3Q0N|iw7taU*&ZB-+B>$dUtHgJRRxRi*)z#mRWtNYG+>rB~ZhpnTJGaMqL>^?d)H(XlEIpkDAe<lp&c6A;uh2{zzk9D-e0Al|sAeo7@mvX(Hl2h0mfaPbXs*l1mz_5k~*=coV#>$Cvftsm<?g=>$$i+hh)27I}w+8f4POf@diRv?{?YaN|4_o@kRxO4ZOl!a*UUlBc`r&exM^LL>tb8u+d)Gd=ah#7N0*+$hO=zL}Ppr5px!F%ESzT~x0q_8_LV@YDTMf|O(e_-q;54<MW=e)SsPVI<mUV7*B__=t8T7YXkXd2mtb9d00wcYUP6DlskQ0FxzmQIXR>P1E&0NTb5y4My+wnGeUnAA^CDIeIN@CYW-d7YPzX{^U04xl!-rq43l)7u^;!;vuin(DrJ@ybfT?JzFh8Z(v`P%Gq5CAkN54WOQ1o$FY)KDD>=7cvY&~sF>JY3)qlPlC7b_OH}_*_pLg{*;Q*0M$h=$=`NK(1~oJ9wsjreywB`}Hiqs{gd=&zQ?-u|QP7`h*d$(s@htI?Gq<LE6v}x@v%w@(rrg_k>v$J(=_ckc`@7f3RhU59e-nSD1>UwC`r0>*jnubEAa!C<0jr@mQO_Zx*GEdh~@u7f!8jV9i++V%T!`;u0#st~`XJ^N)1tx2U7@exr=?^#b=j92)eNa#_Yu^;}0NGEn6N{Dz|HXh3O_PMXb_*iodbb9h3bZ|7nrP2MlxaIvNeKcGzjI!Yo;TNb+(iQXxO&8XIhY1@#M!rFIYw8YCk6}|=t(Ej<QbCgGLEq44$tywMcjnQ7b?-Xb&NcH(*!Q5wxeJvBw7vygTaw8>UiufNW(F=W;0D|C*#t=dLObE8VtN$>D8K>1eV6BwBmcn>s0h?c9K}k>eHQ8Oe9G1@5Qj8mTt~F`#NkKg;cdDpuBMJgIj9Hf}A){@h=eNS$vM4vG@<irMY(7^LtPTM%0zND7R9u<s9GC8@lS>NqQM{YFjpvNzx2lBaQl5^>rEo!;SLKA%z@<Y40RUhqDwyvO)7bc~=^g9*=fJ~G+ge@l96Dc-Kr$jUy>3FH*ji7xL-q`oaS0L!`_icHbSHKEhTjmR+@5Pj@IqBf1yyA(vizv%xX=lhl4SBP_YXo$HJFNbK0pEPq9Xi)(e2}OmNFpYY5v7NAkFl*Ky6|lOg9gF^&~`3rX@%a8cOKRi(%+YVQUU>WtYw7V-hC^(Zbd1K{fW};?j6W6?_cJaaaqR&0w^9a@|2}BcizFO+(Z`lH-Vl%R^r#@uh<E1+1&FekO_YX?V^(7Yp_SCn;^-rbl(k)*apIq7_A3x9ed8Bft!jiY{22vjF}Ps8g`rEw&0kEc-&<`yP}*dd%IAmK6r9Jbf}O^6cIN9g#kE|5_|}NXz6LrIey+xr48pGKKeAxA9-JHpb{zk=zxcpX&DB4xiQ1)>!R2cDqGFw!riD1&!usmjEiMxZO|#EUs>WO7Yl@eNIuOhX=*2QMW#cktUxnDt=e%t?ppS{q~7F#=}>DVdcWcGYZ5k`BFwSo5kSVJKLs@+)I^cM<-9Bfzrlhq;MDcrKH{>Bd;kwD8Ww3(9ycUQwe9WDpt>lli8UBOeacSCrf)HRp+O?B-6<f9WSoRBb;tB@fiWpr+=S0dRlI9trZDYQQS@R6+7numpS?C<nneAAx_bTn0KnSh|q{yNwE2Z7e8fDl<YR3P($mQ5$gQP>~Be&2sBC<^hUflRdML66=A|LAF_SRd^dA1Vf7>nG+2;!roIDH<HRGSnPPW`b(fBfiq)rhIwhVCI;Y1fg!1plgB#qBbr1}oSqIJZ@TBiF&C38{Mn`hF^_;D0p7KFK9(5mO#`h$+k=3NPFGC(h9Rgi~+89NU`j>AEHZ|~2^6BTEIbEiY{4fW=nzDEb>YRf#o=<U$rG%VIq4tPEYNj7dK5s()_XMqXn-pn8y@9!_1lzN~ysO-_@>@Rsb*3lI6R5P4c>aM~JK(Bd4g`{hv>#?0-+v=`9>IY>sBAT^0TJQc$W7R1R#vQ0YPH%A86L5zY-gD_@!;E>QGA{EW+?^O)6LyhC%oQ=1`@*e>7$U=P-LtoATH1?qHpyy1HHIY_`nG7)Is`cS=WkYvHEq@qD=l!jH^B<LpMFXY)5&<ZgOc#+QliQEE|NBi!Q}IM!XAq7&i9+hP_f!Z=4%rCptDH{y8AjQ#(EoHzJzcjxBVh!?<<;Z)WBg^WbD7#*Zf?u1rU1&BR2DN!PCFm<HjF5W21=H;zHKkuCjPkGO?e5dlHup>UGJr9*uPrn<zi@bk-YcfaO>-}cBRvB22y@$~nO-;^9T$A<GAGMuiQFDrV0<S8Q!V3V9t?&pUTnjot?wesCo`%}cu-TD$|a01w5U2=y_8*tjSutu?rm_bvL>7D!M*TB<blus1)!18Tnx;_-0=!CTFUf1)-FE{ORADy=!G$c%vMCBAgnU$zPNOa{@9k;McRr`VjM*_{0!uJ5Oa7eRcZSMoT1|}hJWV0<eurfaD-k*TIf!6=yjlD5bTbO~UNx^zToJMV5+m`$gkz=^Z`AvyTBc&T3D!K=hs<apeS9sqG$Mxm0Um$)6g35wlG8~u5`-&~gz%8XkvY|X?;BiKx21H3u%!43u=fg1Q3s2x`vP?Z3lg6#@3<T6S-mDG48Ra_Qs**UH#9;o@;M5PUS^!GBLH&!bRbx^rHt8y%(8R0@XGTl-Ybi6xf{ta0eS73qtH}*QX5En@Uoe`aEd!6Sb>;NI%y`T(ny9)d*^tT#W9ZvM$0DOgoj8e6$2|PhW^CdPT`WG?{X7}Gg2Au@=S6B$GqZZ&xwcjwikZ$uVa2eO49+#^{ZdLHuj=HfR#+AaXkeEWKA?Ku{2~T{E|8Fbnfkn4LU~bD#z+Fnp5UEVgQFHo#UXY1%CsP`6qTGOD%i!rka(~gd!p{#iX0V*t}O_JHYGK<P`rp9UVZ_%A7qkwyd@0VnK&;l)GZ5~N{pE$pl4Bnz7vB{hqR~Qkb(YV1$yDaF$9m{xK>*;m9ZgJdZ_nDRYsGae=iJ{2Wwi%6T6jef;ZmEdVTAbR5h-l>Isd(CW)^hYCo7A%hb>$N_wl1wiZ>5eMDS<egJ+y@!Bi;c$@Eukp~Hy{!{!fib*+$Pl8DAzUD*qmj?i}%DXy^HSX_BpQ&099lp8A8gKwVjK>FpG*!KbVFr>B_9(jvmpfC-1d>_R%jG#J$$a}iW+P2D+i}VTF$3K$6?WfU>vZtE8@l5cVJO<ozy}!d0AJA6fJ||e;VqqGrJ+IVW%`l^(T7`H?HVzlv*d9@<|Cw=S(oi4Z-EW@<s$4b0O`SN2ptS)O?Nio;jGrk@#tK-s&1^hByPIMfeIVA68Xm8tP%JGk3TgMi?B}j1*Y|Ai1xaq21r|dkWAQL(p5Ipf-I$!epIGB4-U9%RsoDW-vp^V;i`u8SCX-1sS<j1)kqlVW0TJv*tHHhcZkI}DZ*UHrT>r(b=NUPu8XNKx3>A+2$*I4aPiAQN!Z?y#-7d{rDpkvy1%_T<v`g&WL2bg@)-Yu({xvnttM--HIclo83PZy6KJ3Y2ZGz^(WwDjUVDW_?Xky!OWguh3I-OWFGt6qD%t9yLpw0yr_9nRDS`5PoH&IwHv4_rwcf~gM}8EMBI_Dx)xf>I#<Pp|Pb+Z}ixZg%2lot=MgP_LVaZlEs$Z_rmnhe7FC!3OfL-2-q<*h~2nq<&vZ%mDqX}kEq~Oj4$@9jKhSlj6>6>apBwJS2@^Dm3tH(brI1vWUP|RZepGv23IH;QyBX7r+HDs*1dM@Y~29oG!7pSm`jG@U}yj!Jcb>qv57cc`FA~KA&BS3(JJq`nCMZ*)Sjxm2LiYZcIz3(HKP3Kl1q&pzRt@MXb_75k8uvPIZS-cQ%upOGgAh0{4*(n5;R(2Gq2I*(eGppG9F<i~*^8*v|V`pV2dAUlyNO|<t3yMO@`kb{OKSrq+^FrrNK+iPL8Y?sl$i{1N<&9>vHmP9qDpYXVqpP^Z-^Tw>2XEqti=9_*R-u-FU>B=Z_Z_W&@WVgcxoa^zU~*h4*3X`Cp9bd&oCxOJQ~7a#vUL{J++Zr(bG!yxFGlW&#E+EooI^zGoE&aMFp+WfLb*z5ObCIimKij;KQ_EGU?WBm&#X}9UFP*J34?dTey5QJlC*<F)9pJVo>8o_(Ef;^{+6diY-$b83=2b|DN!lS5}YOtMh;#z$m|3I)3`Oa;u(Jdd<(DjHJ9KPNpJ7)X!t(7{E#iFjuM34Gp1dZr~y1{5X!UW@#-p3qqc=6E2RLxtz(b*`v7Zow4a3rZRJ8hU^QNRxhX>d1EW-O)^_X@bWfz`6pna3V)m$={ic&k4vw}Z^ee`|g%8w{m0yJl=0-KjK7IU4DZrh&tc0I?ijNv85g|!JVS9RkI)^FxUatC38Zb;B>TCO26Y<)5S)!q5;;t1_M_$7cy6xX4j+C)AP{jaSxU~2rD($Bfl=tslR5?ZA(c6m<*4%k<SE~qIAV8vGF*|2Uyc(fF?_D2YHfQcn)Q0wMiE+jUtVI=GYBZF9!h1IA#2{JeaJXNDjg$-(MK@}$=+W*ta0X0SzsviK034{#``yS~2mNV(vI%TU5u8uL>Xzx^Zmj-~oyaf5nTj=9XF}KkymPMZ3lNwYNhbI6`kAf)-wHIu=)V&F_tvt~jUoEBs{+ht@1sKGyUWQWbvnylCjJcW24+=^a~W6t^<1S9#aAI1SG~rGeeyemALQjbz<T%g>^vt=X+M<5dnAP=EfQl_V`%E-84mDKl3s2-{S-@+;Xo)N_*uGbdR&lNQnl9$ChEn|u*Bhp^x$gITZ|rDk!P3cj(*-7rwht;Zy>#qD9Yh)+<~gYPN2)=*O}Ong%9~8e+>oAuZ<*`gi_4M8dAT3)*S!L1O(c&qW6oWl?=D}1z2wRp*jc<zvdxawiC#;1Bb+6ig9LglR{Vyc{u$hiA$8zDuy61q&)nbrvnz>As1*wo(f%6QV%^d`Qwb>s66KA>2caKC^Hq1AgJq9K<vBP@T({;y?@&f9M+SZ8syns!Kd8k$sm^bMTo0fEDOZEgJ~AVIzgipFC#*n_o&6L%GK#u)*zs(Xq5|M65}B3aBf@`<?(C})8NSw(+Mmw&E3%6*om>vQ|!U=%|Mcgfob-0)>V~b1l)tSyRmT>T$XGbyaJFO(iWOqnntmkg8LC<e`O#y|2k<-8N!wmqvq?|MqoAKFRQe6_)B&lXE|({<`?G1kqm5|z{>JBYc>H(20;(t`-*J72pt#LdF*}zRI+csN<=JKQoafk@wTs$yyav18CWyTo7ho4oegBwIV8jZqVXYtK(Kr#W9dZqR<UZ$?mh~rX@v1TfLUfeE)Xvj0^RcsR+@%n(AM8;H}?w%`s>zpg`sc%vjIuyAZu*&VkC1QfH?JeWdlK-ErP*D*HJM4-$NxJdb&|?uPW(M>~^_#6djhAf=LH=lsG8IRUUw%;L@Y3kb<rcuP^|eTxaCz<Vl|jTpFt9hP>{}siKY*3rV0_89#6MX}`%y<5@~Fqkaz<Sg7JvM0I3u22G5)UtO3B=;_Ba2rQ7R9V{PaG0uXeTqXk<t=l=Cw#Znmm>jA8>5tJ%;evHIuBzp3Fe-%ivd^4wI^w=e8{~MlV)_bvNi)ZU(?z8KC8KBQw;@wV1X9;{FfA(?zE}jk<;#u9ee(|z6}Yb_IJ|SOq6~^I2doHqn=Pu$zd1r#+2_i*zxuq14nwn>rlehko&pymAELJXy@F?IbeJiMbb%b_uwj4pS>tC{bcS_o58N>#hz|hY;n;7-^_cp3ED08Ggl<E$vv_qN)zRby5okwCD$1YZGzuP09Vy8lojVM4C0anC^I;MOLKUYtzn!>161xqJCb&b|fwOi<V4Gc<lJq&yEoDu$Jsj^#2fzKUkT!IU`oc4CZZm*^giWF`I$-RN*m>6f^CYjD!J7<miYxT==(@>ZA!2vSLF|4Yv)&5FO`eFVw}R+bCBI;Hi9Wv(u$kwZ3hfYCVR0O!%%Jfl$}}pB82E*Jd_CXrG<&b9-z6nNVeC|kj|jZ{i@_bqjfXD(_!XMtf?vuE9hT+Kc88>?3@^__>K-W<i>oMI7V4*K?2_XO3VoRZA6&>p+S=sr@^HCX*>0bctI_Gqm(#Gy$x!)KH-cG(5OZXcI{j-@1}FJLVue%<%HVP1BofZGKTT?t6Q~aP%VJ<Xm<+`1H8CHQyGJK>%Gxbh(vYggR4Z5pJ^+UQ25r=7G)Uq^W5|9xgrYT=0}4c=yDoTQLl9-wYRiDvCW@?815XX`eHH2(#D7Tfx?6+U3LJ6#LZsSCE;su|(LpH#VUG$P7$;+Haaq2gl(-{}dPdx5MCgyTy{F?Gtu*ooRkINpV%J$fpr`;Pv*ZRUhB>YqFR=;^#XE+xtn4gT@PA=oQfDafd>hla(%q8W?bEsnTfyylr!uE7169U$nHvmE^j7N6#SChxAT%+#26uu$3n2zoE=V!oQ5`Wxg&PK`pnpQO<Aol<j&iWm0tU?qWR>@2P4N}4EPH_wu*%Jo8pFv+A~d)K_I&VcFUXy^Wm4TDy~qhHoB=9HohT>(vn0y_AZ|hL98JVIqs`d6pqve1E=Va;N-`xG>5ld2JF2Pzs#yV00!IQx0!7Zu>Uon-%RWL6(tjd<kX0u|H6kWjiTH-lGpD>2;-M{SperaV)5a*7Ryp$7TCQK-GN~nx*kT%6%ECR^nG#_Hsn(OJ&(kWdW3Og0+Z}tSXrPDO^+Ycf%cWe+8PzkCG7(9UxIrR$4kU}dLh7ak;X<nBpG*o`_4`f!s8SCq-H~QKbfJtbr&zAX2}#7&o+i&cQ*}$E(V5b#6JZq+@~3^~<=4to3UyWv9fAwUYi3D&SK@RsG;B|EBZSD};<%jI#0pWm*5=z!=HS@S)P^KifD|;3Nk)#+pM4^-zS7F3rattIJzI_=Rot)Sa-b11*5Db^gW=<icxKquN2-S6lN@Pz*RA>Qy=vs(PIARaOu{2K@Gs@z8JonKI@77AD4CYb5}xsBI;$nrFl$P+_KhSn&gOXXmFv(5R8t~Yk2d3?m4}g}Q7f;itPo*cE^F(U@J%j<0ve3=qg*=ev%EW`qElYY*t8EujYc)<jAsNXk>gd=s>?_oJPB6C4;Ik?1!gld(k^_M;e)7LKFynMb6EF~iR%?r;g4OC+96IGR6`OpWjQD@iyfq6z4E<h{c1N+buVrvWxTxAxK^W19&|7$fB`$m`C_=Fs%7Lmr+*2NYND+yQp9UD8{TB58%fDtc};K%NPuB;GJNonvNEtp%M|h*V|G*;EweK|p~T1bPIFO7w3vsKp(Fbk9qIidp&Cz={P$KQKABZ<vh>AGOyw?-v31Fi>ZdUY%~I!@_C$v4!WEeq7Ou5DL^_ko17wqgGe;o_F-xY(V;LCx+lncPUeCrO9=>bGo)&V*kK-u~w2<AQ%@pENTbaLzq;!)gyz+EzQpJm>Dhta<GYH?cdq-wdt|_D;;cJQ@VLLmA)6cs4FF``DmtEw8Ewd1_IPI^Dx8O?rU>oM0`cO?X<Caad>r^Zgt?HqjGSwleeN%j^RLkr^hjG2L&>~TzQZC6-(w%RA56__?Pq$2n{&`DLPs_#k$&N5aCSq`9W*kMQof?0O^R6g$%N|)jj<g{@ktA3DD&O>_L{38@T5$KG;c4MDCXq(&NU3JNG2d>DwYO>Rcm<U+cj~%O&xId^DkU>Z*xf19lgv7nqxYrT_Q@P5oXm`qh_-D+W|)jf+?q^kTijpLwPuoq=*#59k)`RRibdg4HiHPct(a25j{Cm_U8+nJZf5wF7B<ZZnKH}3%Bf6TzB*OqWo(i?{~7aWLmVpAlt{DAD<W?~#_pw3v^j&&jMUJ~2yw#jw2ZUVO|k9kM3mE2vs}+-60hx{ncgrmq!F6Fj`~(1x<XdRcr6N@%K6OdLM)L<LV8Yk7}TnIU#A6EE5oQ>YkW?OAKKj_SBmB@*}iFLraU1>V&YP{@D%j<PDWv%t5hC_Um~iu_Mv%{mw1GTRni9=C1U9sip<E*))F$Nq1cfSA3Mo8i5Di<{a_p-2vNu$ZIrm@@FVQ9M3RWHofL~RO+OQ(alL-c%TbDOf`<szx<a^eJOU@ISSw1eAxBCRlsRKY1P6L0k<2dx6mxz=RBw$tV<HbpXza=`RV2xVxcv<Ev`3_;T76w!KS|Z&lujgnPa_)JH1nb)a!*Z+jtfI=8eOKzYo?(wiN=?TS<G&|Lo>aKW@JoJk;#<9u2Q``d4fZUvvZYoE02lvM2nhCj&915Dc$4NjF2xyA&U|BHN~{m`3$)bRqf>~6;X+#DR~~5l$PBwsLGSMCnK~BStAot=R>8qR5Go$8xqSXrcvd33^Q!el<b{HrAqU3G@q7)W6xAxb9s!P5qnt2JZLn^{a9x@PAFtEXj;8=eszi3b$#ZD`HE#EqUyvmQe}@iQ*8L@=*eHFn)1o^NO5F+M*oZ(yCR%f&)R0QLyB`>b*1^7pfEVji4kFt=r!+#_2V@{bgfD#BqLHcRiUA(!zpT<dY4nbP19kWmaII7)%1`?IZDJkW%bd(sIK#gd{Aqq49yTJBJ!fS@|m!ojVO2nr}iOID>5178yZ%p%A?0ZmuF%|ob;uK$8ovL1Bsa7_F@o;^fF~3?R@F75f>>^#SqeTv!23Lrp+s&U-guHvhppNIvJNf60J(Y^+dsOj0hV=H>cJ)^=tj&-IKp5w>*+5s`!)yr6Sun!i|g`B!8T)RY=KH=F)M9JZa6gTZF$%6j$5!V&6GJCOE}du)(r&eKCIBGPiHijMR!E5lv?ianco4s)!^~)Rimjn3Tv}pDC)(M&zEhYqW|A%}k1;(2L^-$R+JX3+p#Sp84D&G8rqEX(6=*nFW%BXxmJ2UL26%v@ilML>RvmCGiX@^#3f#HE<|EC@lha*ubORM07}Eg<@hpppAzUTkX3KkNXe}9zx+lQK%d~IP}1gZ~*~0;D7@TC~$$`f(^71AvQ4K@M}OCY=D3Q5W)ln!weD7zybje2mucwI6wgqBuqF=uz<k^tNH?kX*&MmL869)0nim_;P9Xs*a8I*h-ihNz<~}V_@uRW&Kfw-0X61RGGq}B7Yi_m31b)>eiABJ@R@ufVc~)cC@fqM00>+lfkJ~DBlz+0sE-ajsC*FN0|!S16FwjwLV^SdF9mRzKtY2KlnWBJZUBM_1Yi#+bie@y5=J0_1BH?xfdc~w;BYupAb<uJDpVMnM~m55CT)epRv|AI7yw|nm<kl3B1C~)pn%4jhfQ#Sf&~s8SU`gd4jm|DfPxIH0)-7gP{=?@fr1VM1`=XHf%PsxXg5$G7cLMAmJf7+;T_IWm_rs;!GuEvye$kuLr}rtAPx;EP>?uO0m6g`9!!v6VS@<}Mu7w(EF|y_V8R9%pa4SDf&``s$YBRl0t*}16vFc1KJ@&0IKV*z7HB{N8pvRW9VRG1hyh5Dfdn2LCWu#p0}Pfq#gxc^1{h#Lf)6sN00tD8zyb=;%3!Dhg~3qZ6R-p{m{1FceSn68bP$3X=o1SabdZ7J0TvvlE=%3Pd6ZO`EZxtrHGElp$=V<>M?q#|WK@3DIC~-Gc|}>%_?@BOsQQmhx4EkMYK^biuG8G{MbCJu<li$*)1Bxtx~52(I6I`_rjm&)E`5XEnbtI@|3-{eg#TDr4~CLn<l~R!83vtJ6@L0~#m9X&^+?fDMLZ#+coV2<W?uDUL`B<Qt}0c;aw0Q!T0SzyB<5nAl~I<oW+d8;QszuaoL`-PJr&0<@{Q{Lur%RzU0q?}Iy2YM4ar-X`jm+D_fPUmRplgK#c&N7ixjQps7;L&EAgrYF-*w9wnk1wlG-NqhJmg+`P6!9F@9-7GMu+QouUw}NP_F^R9>T-sri)D#qvlDPi5aPY+=+xW=#E5ZIZ>Pq)rWsw}Ap<Q~?YWhY134VWQ_r#Z=t`RN;q}o*0PcfiW~3g-dZT1Tj2BGY}YH05AYRz-)E{ZIH0IVnE=t6E@B>h;Dxj4)wbwe60Pt8Ygv*!n8#jG(63Z%XW(L%|LM@6mTSD$=!q{K>MVleC`e$+Vo!mD*86>UVRk57n3;Wnk){E9<MtwiBArDIo+<Vz3xpndStO-A4C}CG0ukhMaWKt#S=NFo-=Etv84O7k-2}mFbtX4&J~Be$ZXYWjnrPqi}^@bMA==^5D$2uDdlB&BzXyfr7hlC$Cnrm<$n!dhhqDNnqscTsI=x3;KZ7F(p}Y7E@9qNPzUPCpHH?8vsI2$4C#=*Ov$ga@<rOv)ngk9GOD}R(xh*_c4x&L11?1`qZ;gpddk?Fe|jLz<~3POIFTIUcHFl>m>udR0Op}V@c@s41zV$HH2%{&FZVc$7Qi$$x+MToa!0!Wqck!dY*>W2Bm*GR;E_UH91$(b+m~BW5+OndSB{Lg1HCe@ta}yhodI(C0DP4dUK|4$Gos*z_&;2LA-Dk|u<h&mZCC1$VxO{ZJ<C#OGVs3+!pO!+N~Vcmw3;!gKw$0Az~_Xa{{B5J>8|HdrXKvxjoAB-EXG1%8>>!U;a$U3ET!0lAX`ugF*pje3AqOhB~W2W<T$h$sYUs!)@}fLge|q@QGf1Jr%>Ue0cJ&YEn_p?8Uhdg7FPoCxPU+uOeln!w<SE_B`JfW7k>7ABacj5<jMr88j*R5#F_{b>{REL2=jW`Qsc@il9Sy1EZF`lG#LZrWQL$~6noSe^oMjZf=rnwJej<CVcD08gJ#_amP-0U+^3Y7EJ(ZVWr!{hw#=-<ONjp;!jr^39eVN{OD;Fo3P6)S1~6xHAEX2FKXNFL@dm7o`nS*dH71GNPPgp*Dr<;%^z+%0)v_(P5jSKdyK$H|5)axSX6l<CP(-+r?K5_|&#{FGq`=QG#VI4k1rxht*ov?^>c(Y)C*{ko0PhsWQTR|&_+cK~lq$R-*50aa)^tL60kMJtZRwAJ=f*pJT(R$=`x<~;kb~(ZN0MvexfSbklCQ_=XNxy^I$1*8NG)P}w`%rJJARamZ`P$9U6Cp}MehPDv+)+k*P?qdCIc{5+01JC$^et2m5h9w>Y^Zv8%6VmT4Qr@4rJ7wCqVGS0x3=FqrhCqjS2aUuel2UCkM<aVt8sL7qH2X7%B6kbpMz_IC8VxH#78+h}WVoS)o_WJV@mPN!7QCYSHNZ%cG8`2)-CE`Rd*So3Wo|PS)~)?Wm*DS35!zrl(;%46_2(O$=;MF1<+WIy8xi(I)l3vaeNv1o~4&;IcCRT|WeM0#)C2D<E@iBeC`VTy-w@JontJp@hP(N|%ccCxo&<4)qK^Q`ItgrZ&A*D}E#3+5V~^G(ifu`4na>DatY^(8kaPAPMQ)z{jfS?KgA1Y$^V%Y(m2_?XzUViFis|bPIqsF$1($!p(C<xp+WXTiwgbSNFQL4YSw!x0$LRKWCZJAt^(&#N)2kA1qC5D#lP3@n%-RfZ~AvfjV9;ZYgkUpm7H9%arsAWid&M`#P1^qBgm9Nm!8vd$Q2AeyZ;0bVnKdZ7n;gp=9@iKl|y%Fnl8tgc=$5otU(LeFa;~Ti|xD<%{w@W7e73Mc{<4bM)Z=HY}#iF0M)-21{OOn)q_ah0w43p#U%9A!Nx}j+VT_nx*~vosdH>ww$Xf2oT1`ad=1(gMr(}3G7YGE*EIW04^t)m@LbJwY9j*LVm#E*ADXAH$?Chx9`LY7?*vPN?y%pMnHkxNjIjPO$uM0+@h5;e!CijSwojB(z5KG8K#SvN3mwb3VIcw=sq6aOg3koQjFW2TSw`$nCZennA@(9tJwEA@odEzlEBGBrZxl_<fX}y(*GVvRLN#D&GjqF$L{86Z1?KXZdN9+B$MCj;7!zgwpdUL2Q0}@lT~aKo=j>!UzSu7EM3Z(PE1sWQJ96b-W*o}r-4-@hb>LWza{C{&wAy#^))qQK10o<J^a0=x@gT<B$z$Ul;?%J(`;{?Pja`VA}C{~<<6a-3H~sCNMB?b0HT$TO((Nh(%1WI@O`ntrSH1t0Va_`G6$ZTN;k!9tKM?38S|fOCU6)=%B*-vdO2XC7?@Wy9Y4#AcL7L?etyi|hXKILLQw6|iGaS8QG>aBJl`tzY(U+YM+jcx-*$rzAGIZV2LBSUi8Cgf(mp&z7^7Im(+>1zh@z;pP@O8$qfYSp%p!e#{Az)$M}IKtYZYHk=?SZi_|}RQt*PG;m2|Y2kX|jv_B~czOxV@|aFlw3^SWz%L~mz(=Q`a9aXY15tYz2t+G_?*`HLA9m&Xi3tY*ct7yQJCE>Cqx^Y9=zm(|ikaw_|`deCbOAGmRQ$;vX!@|K5pR|wC~V^8pFICWS}tGn+pMr=tC5=?piL_(0&)Z)FeKTzCUg%2ofAS_&*Xdt1YE3`4X!ne+^&CI_IUV?ZsgK*loJ4jVF!LOoJ4k1GHUNe_AoNXKR2t!#DwGisj^_dIjRGZcSa{}{-+)C-#JzD1G(6s1Ei9-JY@syaaA`d<?s1w;hm#~1Rhbu>Q{TQ*gPwY#iz_=9#++8v;_r41gt>Na3B6fG#k}8<HO)I{0Tu@RC^71`IG8br;)xo7y1}TmaD)w+dGlyC9V6hhi7!FeFzucl~G8g!p)B4vaL#CSzL9Lmkl!y$Sl{kxs*ssNmd}|_lWFgL6S`Tc>g^m3-6P742EyXMTA%8f|^B$Uq7VN*$Ok8ig+wLcmF~y*JZm;pbGw6@#Q?Ba5mf3FNY;U<?%i*W1?(hqsn#)TFC3i-3nC|X3#ubTVQgZWO->oBKcQJ-I{+EKJo}3x0frgg)zd#SioO_{YX4-@uf$uOU@}TL`ur!$yvF|qS$#mmF>S-p?y~V($Q9t8ovK6N<uLX)Y?P7f%&IQa^aBW>Qq~<fKnoJv>p(#vDjv;oxq_rsT6JXA0>xT<xwhbry$s(S!e`$d8?fo<}e<Me3d^dn2f(DhSi)8`r4&i@zWvMiD07jBY=Vl|h*ZbOZHx*>CG&?Yi_JVuZ#>^_kWA{HbD@2RZU_RKvy`YIbM-^snmtqbT*b9+{Dy3>M&`e86l1s_1Y|uU8HPHC1Xn*cX3nY`m@tEy7@yylqbBj!G>a4w*nO0oEG7$^dMzW{Rd^%H<kE><!x?h0`<-`qXM_4W|tcBQOW4W1A_W-RJg&~3&Uxp3WnRJd_u&MzW$l$}Vjy)d_5cmM<_9PO{evQ@}Xt1JvZ>vsR(o8HrZ6@tFX4!`~&(UC9b}&YPk+OOR62m%VV&I=}B&QMFDkq?LgdjbR*r-ecE{)rBiswsC#Wna-oS0oz*RHR&<aqmL6O|rPBaGCF1a|SJd5v6~LwuJ9&pbJ?+Zbbi6fUGlp*$7>tL1zvG^)c}i+VVy!C@^LvnJfau<X-@Rhh*mv7m57qEjehot5!`OhDyb_P|^z?eHxD2Y1+%HF*s|FdVhRJL{#eDrv~tr478+!{N?0jZ$^)tOOn7lFHLL=|^=k6%uLE)|e~z^I>UjHso~-f(P}!E)5YpiVNSw;;4p^D{h<(93qwH^O8urSuX-x*YYqfMnMknEETb1QG;{>`GrIZL0PBdsrU+(2}COHzndtU3{Ha#fi57FMB|s_pBPWYE0O8c^>bQ%EO>7=En3j{2_X(otu4zzb0`k@8db?UNgfA%7EUDY8(LmRV_+S&FbfzE1)0F&6Z3CdILlWqZD70BfGr7-vy7h$J|9l%dF-@^T>3llB}jR8L^Tye{%))`Lv-)cc0)JdAh*$S(jwpcY07Sh?jODkL10srlQM7`%4le}`W74Jox=^&E302gAdqYz!g8L{H+@|^*gv1%Ew&D(#kX*id1OE+Ww5WdUa(Pnojxk@aT;MuNwlXEH<7EzMztVZfca<h$YG}CBjb|=P1v^j8F1>EvxJtr4@$&r6;y_6W&r4!kD{_UAulYbDBnHaH(WMkp)t(EjN`%2R}#4=T6XwxL5IX`dS}ym;Lw7Y;Itep)fb4{`Zm!P<U+a(qKpt<6IC-_xu4yRE48Lr_tv%O@p3M4Z;_;2QK*{+RtL+HYvplQ3`rh+k(X(Bq2yO>5I{d`8Zsk&e%siEOxI<2jF4e0x*_S1u*%jp@P1#1E`K-(5*x^jJOiWz?O&Y;2&JxTPgwoE<naHQh|_d)HG~_AuQ4O<S+(Fz`e5SB8L*a|J24P?%t=@J1s)-FPv!?PV;MnVZi`^XoqaqTeVQZB1?JGMjdW$TQN_)DmUh(xJP~R>MMVvIgK?qd%w|>L_>k5R%lObnt|`l!atb~hVRFxKH*(6_i{nxa+^~UsR0#ZVomfZSRyfGVLN1~NdBHI-a|q_W6HND^W<v-1)?I`A_|BV~9bz}X=A_02qrvInVb2qzBxouDDOgXqyG0Qw4Ikqc9#8=;u|E@17TKL<rY509Exgt>Aa0S3hbxsqeDKyv0%636Bo_eN$~fDBAY03@Op8Qy2@N?`FdE*QYzQMx!&Zt>n^S82c1om;sHX7pVL9SNIbc<Cnl3e6Mr_MaIwIWsPa;zML(rJXN(9ijaHiggQ!4=EFu}Wt8*({hcq;#N!LKwNqBN9k_w*kyzqVzLg}~6wI2EOUuslwEgV}t#Y=DPJ2RticBSx)sQ7X)y+C=XZ=|ijNL3R*vX3WP(Z?r&$1Eo!*7d9Lu!b&^qd0bDmoB>_mS%<erBtQ+;#+u&8oAX7hL|>!PM=}{_1e930flJze3TGDyFa%-f<lq!InQ<?NU=p@z-_rjX-SWtz>6(Z>sr9d6Bh2wm)TK#Y9b-cka_^Q=qv3Ae1S4aP`eQ++`zr2G&rb8}f(V-1*vD3NHfL$0fXV&A`hvwlPK`khHtb|l?c>5hSHbYs+=9)Xp%Y&9*Z4y<8uW@kfHBc0kktr+FI_=gI-0O8X)8=}MUQ%Ek4sNt6{)?Kx867PRMp7XSgxVRJsK52$Y+&D{~Asi@dm_V!r!~q$4WRI_*EXybc7#c4CI~}@hFCS+I5SY>k08q3E%YUv<*e#GqRGIRQ#<H9W5j|(Pp~Q$tMQFhBP|Z)bys;P;R(}=d<`kb3kfi_?*kGX?{^1<7DLMN1Cl55b`Sb{21xSM^;FkQ)h<PPbOU$B|MBXykG^R@3eN#RBxcdN(?pDdj~z9$8jH!AwkRisT%d~gHMw7>GKcCa2<wL$Rm_tCO>o)8qVOXM1l;js)fe<-Q%psiq?3d{X$&es>X`%=qGiiOz>cqkXV>Qm8{^{q;&s80W;_*6-|-JS6&^~cG2AIuW4TB0AjQ9vw&A3Oa()25BG$KZ1t^>o@I9Zr<CcXHIX%SWg3{PK@h%vfpk{I*RlgGDINVpz6CJWaPr#Vt3zYW*#sNO@SshjJN}&N|0^RmJOu^)Ee4<_=&DO$5##0)&}}Gb!>7+&>?4)}X25};HGhk4m=u6a<0Hjpa<m}sh!9)@1!y4B1w8?#zE~Y$`aHRTV6%RKz^TPGQPbJS;nLh(_+H|kh=)OM^N}R<3^w}lickHmIE0Nkbz&}d)z~B=S^y4@Gs!2!;eq7RU8EyHb#YFO0~o-a_V8F3$q(Mq1x4k653vnK6gJTSXT>eB9RtK;dM_&Dvu^qAnT=UvBGebuU!x#z@Ul%LDb6Y98j=Q{u!3XJvegvFJ$}5%K2i3=`OB{oUr}suGuRy5pK)xIQ(qn_vis<_7#_zS#x6ioE5Ee<=aSSnXJq8ZE0Uy;GO@AO+aO_^Zc5098}_Cl(<ff%An%LV$>jFhJ;_*+ApZ^AB}{@=t6UfimrL~ix0-g3e8sab_w_p{JE<rv2tmXr5$dKYVVsx6V>NZnu{z?yxBwg)(zO9bR#2~xhqubK+gI@>;6$%^^IEF{t71?&74QG-_~GemC58bU0Tgh=h)!Ni05YKOQ4B%z`)gb#CqfP33pY$7g#09o6a%O&_5}r0xy{bLAn?&+(Sjb2d?)YpoWlkEiUnv{ZYVbUOLt<m^q<;}oKPVOimCck+}jc>YM``gBAuZt1m>ZHu>)FrUSAK$SGu?<B?n8eGGDp>>O({CPuWVnNF_(MWF>T-P8W1+z>^V&nE$vg;Kw3CE4r|9APbflt;t7;ZwUGXye23tGk~<!C(Jkylampl-j!yx{2puAt@6q+pjIS@K)qyM`HDo!DM-x?X>tMr0|AwjceTAI*hiC#3mg2;iiaPC;oswhBlC!dCLeJ$r-DQqjr&P=Ui(U-N!fx05o3RH^O0f}N`;~#n)#iR&ED}!qm(Ycpq2!vRhbb^=jQyRiXK{(T@<)n9wUo@9yyLVsH(<0+DVLmjjk?}h7%q}4|8@F{zu@6i82X<Y+SV8Ejvg)eT97~CgN2g7DkO9br*+$W=USaZD(cq?CxE>xYEo{DqmPWpj|b=K}DmT9E2>did{JBbK*xdm}18a1n79?S@HBexvAj+J)lv0=m#Q#ArN|vhak{@L&p+%YSEddm$9=YtzIKL2Z`q{Oj(p6=g~>#CP=rp32UlNPdiB$*HiDh@CBN)2WRVRKjt0tMt8A}l=UZ%ejIJXg6XSiW8!}ewsXa|{eKr^g5X_`iMW9X&*$W~VG_9Xp^t$?GNxp25zz3P_mB?x>VY%_Z$R}*M?g7%C)F%(R27r7D?nR2RdoaD%`nSg(M8(;)DjufvudW{y7<m$mOE7&<WX#@m~tW`4#XG|K1@EE_<&0<d%VE%6w;guk_+QFqJNFRc7O@hA3>*Szahrq+fNsKu9~Nugz?dk#G}(g(SwySKr%l}WW&*7|6NbHkZZXhcsGy?(~A8<bfIW!0awIn89;x-)MbTH5&!rYaLr`R&=0bfH-1W{KGu7Th&uW&rt3-0)7b!5Ub;Y^mdG7#HgyjK`eRLRnL#(@0Cn)2_#T3<ywno8oT>I{>EK$WxLBkD6~llj5fEK)_8oJ|Jd?9cA^2#qq+q<jcTeHYK!3cB!pvww$8|vqJmt3o=mZvns4UR&6SyMf%CGRvG2o0Wqln<KK$o2exZukU?AzGo5b0I<XUDoBAIYQgP^{gz&<%3ac?^k<oh@Y1lx>)!V;d=9q{z|?FdjCp(x&OR3KDU|@!Wzy*u6*T=g~do?vj)5x-DO6>a*X1Z)mW0L_1F8NONjd-Wa=%N~BWet#>lL%XTR)#uKTY6QEhJZG;gK^?ra;Yl6fIq65k2dDiZ#OKC41>|{zSSZ?*!=}VrixOudLpF*|T%Ns`(?&jl4X$*M&sS5E-t&U$MKCnS#v{sScg?#`4%K@NM=1LOj)1rcEF8*2oFo`>lY_LbT$Dyd*4S;p7#i+1nK<J;6Eb`o@-Zj+8a!yDG;l|)K-zwi;IOA{Wq4OfYH)XLq7lA{?u*N?$l>kQ==|&1Cl4*<Z>ZJ9ffzn8yzfo*gZNrh=6P3m86r|b@g1+o=3hC}G^r^Yg4<JIa(`s!eT!N%{dRXoJ9bKwei|aK4Nw;X@$63fXLQIHjT4g32ubdLV3R9aICNHXP3~Pf~2CNiTU<D+Gp4pM6AkDB>S!`2`W>s%-6qYnWN==9j)84rLYGhXJ?WGM&6iwK+hi0(e0i|abqC4{nx*++#g8beQf%rreC;unBj}vf?O_q<CaK7`vhUPmEC{ugq=BekBfp7vn_yZ#9V$?+iJjbWik&{HxaX<B}@SF}YcNhoMdy*XPP45SAEV{*HEST~u;604!5g*fPS>QEp{G_H|3`)Nzd#c2({iaN<3dk690gJ3GIiy7Oc~%kmL8Xj$R)PlPuEsI>y)*cJ@z0jX4bCF{J4i4R@0+(&I;6enhlZv4*fBFW(Ixk8l}Zza>6~QK{t=1+u2RHUncB&qPVD6u%5-~JxS|aX8%enUV4)Ir`s|^{f9Q^ZIeJvS@|wR_HVSm4W_8cDGK|Jm5^a!L=N?`$_PXnStA^Tx_JuH-cQcr9%$|?PER5>o-{&am;r_+FFa|_iiD)Z<^+)(hLEY+CP7u7S%wDU-{?Bc!UXj&Vu>CE~Akxttky>pE1>`7M;~u!cAPgOfAZA*ND+p=M*JC(pLTrVRjiuiA;AjxKj{y5(@DD>L=sDdU6xgHMVo}t*-tf@P%U=L8WpUBY&;-gk^vr-IHRc3|5d7>u@I^K|Jb|zU{(dXolsc&+KnL`b90gLC4ju1o_28F59G4*lyry2)fu1OEI0HZ$6_$O&DZeN*@4htgAjaMCi3C+Zw0+VlO$<anRm!A>R$Bfdp@tT{XNA6((pj>t-Qjg2-AAhyDgA^6ADM#1MSFzAd{TS?ir5r|ccTinn)Ifz8>b#pbjc2oeSoP|ua{&37!A_?%ZpUfn(b6Mdo5l;iKg<3T6`PAWM{LCU5LB<vB3*AjKaj8+*;Buv~bJ+7R0FV>IJ8|q&%?d{&r-9GAVdh0A3qyRb(w}fcObkz@dpm3jOKrs%UwySO-iZ@^UQob+6w33k7|6Gbdu)V%8KkwV}-53&9epp|Q&dMCHPlAY5gK8dU;bB-DvQM1x<6$nZ|+El3TIYSEwCS(>^nO^}3jfG>p+*Abj%q6;aHZ>lUQ>3|z9POBY~Z)${|-7@Uejl~uE%DsDeE=GEXU6R%n{?i!`6LN<LIT-0yiPH23L^Q0py1Z+Hm}uJD5Daj!53)ftj4h#x>P9G{rQ>n|K{bjkm0r=8i`pI2H)KZZ&(sGU44>Ql2u0$qiz*C-@tB-<{Gve~?+}&!^}zqsL*gnr3#y=O2=lvSn;LTmjbpD5aP{EU=%3}zA~!M}l=z3`Sjjf^?yEQm#{~wN&O9|RCYhOKG+`uI@E~ggElLr%t!^}n6fACF-Qfx@c#CN;diM3wsIr5jDKl^@xmPcDkgpK~i@lZsvVBTndpPov2^`3DbCkB(#6EyKJm?Y}8&j#Co3KXO?|@?Z=K?T(bc9QAmk}3Zp*zEb2-=^!=8v`iR|95O_<Ix7U^v>#wNG*2;80^C7kdGDQD|{NMEleduLBl$){{Yx&3RY|v17DWt!5O!238rvI3X%k1L~?$@G)0NaYxYqZJXX37hI2Ke&;wyYn)TM2(v3WskZe1V3LA9Tice)zg;q)!DQJ~OSMcEa?R*{xM+(I>YzR$20-%Lab`&#Y0`y3;*N)k4UlF;E~E6eqQsTxZjuW~BZqC(!ihrJ)p$(<|HU}a-O=vl{Xj7hBjz!OMaqSetEhjtapv!5H51hwg>D{{=+B3s6q$`rykwzVzlhm&qAGAuZZZ3-&-N;IauN)R_L*5m^)wdbJoF@QWL*3$Qu+1B`?$Ot6E)SLloCXN6#ev)(N+C=%2W`wI^$6w7Tx(;gXj?SFu!!Q(oSl=U+mgHLg%|5m*+^jXKb0$Ni0@$(L5gb<+!{mhknFKe@%NitIanM+aNtRAuZMchtXluN}WU65--8f%=V(Yh2D&~M5&HCc+Ef*Y?oMRQ4cB?L@dHjTyP-F2Vg7L(>J%FbzD>rZ!8uT*K@WGT$I({Qfv<!0*&yDfb>3qS)`bet%<o{7ovg&8b=<wda}yhOjJ87kEcZU;VHaVCuMq9f*|vn{>TZWiKXR>F008PdTP|S@w!EAjC&9ocec=>h%e1?_7a$*uMvbd^KnF(pq?(YPmpwITKBdF8zl@Gb+^3_>3qe*dPXM(U`@gdfEi$a=hvrUa-sbpZVq6Ph&+HO4!=}Oy*Q$vCsit#>+tDr>IQ4Bo9gsc8-!u9Wa8*-J%K+6@ll#zKUzB;^TGp*(&F>V8~`FGt<Ta~;c>^|kPqVr>0bnNq_=+b<(kwu0kBsY07meqg=xvl-te!Kc5~mMPX2XghGd?!Flk3po{|}V(f!)b44&PeoNG|O<T-q!52b_ftT{>gNPJe_WD$aR*AfB?2{4PnSzikWTMuBE0CxMLDB|Cby~$lO)#k-#2Pl1TQO5rb{QNR-0Q3^nGD(k7N<8_57AyG^b;nkvo+*y0OX88bv0Qe|>Ra!*KYVB!TD?3n8)ehL7iE62>3)8V<3Ze}nqju=KD9jIBg9i_7FlYJXKHUA1FAO?UVM!jzdR<fWaweJVcNkr<Q3llIw^P(F0}KIPFel2cA$vH0Wn+`OZvF%pD-BUqZDf=yV#^{izyY!NPlg!yX4FkcDi)hNVXyN*r$~V!F6W)Fc=U)7@@{S0YZ?9>ge_<K}86-gxEAnc5aqYy>>PNh||P`_<t8c>&h<DJe&E}p1pyNQ3UOwil`iVNO|^3cY+1{{lJO<Ir_iuzM)eUinjq<X@uSl2GGr}w*w*P3<$z<ek!MrkMx4=C6?Xg^eVzn9^QXKs2$%;_7|;*0ATEs{n2glid2+GnGcXZ1QDW{=P&bI3Gja&e`FRec!{y!_gGbTl3->-D!zYQNhP)6222X!n1a0QBYvh#?o0EG8}~-#@)-m5D|tKwC$NwfZr~DEn(ul8PCH?Z3j|KdkXi!3C{Pu}Kqbf_4_MHxuNs%{auJOM0PKpNSy_bZ%N0vvO1}x&k5I`zens~VayE5(9!T0so>u*aZzW41v-V}mDybm`j80av$!-M(Zt&ZO(wJtTnS$%6Yo?Hb40k;KLM$}p1U#k56c^aqe$nIpnwJ!t<`SfRf04E6*CV5$TtI;8v7xk|wfq=6$$5le>aKNgVZIJ1Z@`2<yOPDz0`Top1eUuXuxgSDvjDB*<P%de4}?k!;8)sIK-A|SED5JXDCl1he=Kt5k?LRgQ<r=Wti+W}YPf?qrHM-O!dmp3Q*~=W{f5-oZ&_mX%zUcyt^RgQ1+TJzuwaj*ySYj?Swn3?d)$*ZKSNn>Ab<Ff#)6~b0EeUyJ<$Kj)nbXA?(Yb1mjAFOEgB+0A(Nm<mBK2@DBo$NT*G<62%Zl+CF-U+&G)RSa8^FubKxXImX*$>YRtW>-uiXj&tIfg#kKl=Onwh00QJq>t}8wZI~3t%Z-8)P`>0J?RG@whx2VF!=D+XV;*Sq{6^*ck+~2oocJaLay}CvT8z~!f?~V|lHGm0$*Nm&+Sq9Wlc)MFn@@y3LD?~ndxI<p0xb4PzPT1Rhs_0NBPyz@&vf{CB{1oQk0h%E3a_#97lefY*ssksZ<*tV*dS|Fp<3KS}QHkfg8LwGD$&JVsctmu2xCA}2;n(hzwdLH6J!AgJ)=UMs^JG*fp8_~0JL{^pnet}ia4rYxMp1=Cu>f9$n@k*{0X*IX_D3)@7^nbS75~|4??yapIpCXZ?49)QK$J|3ua>4H{=fshG55RJp;$%$Pw&*YzC*v5chVr+{saIg{C7t27#=Gbl2>ioa->t%C-4Hp0uz8*0>A>FjxR|Hx98=$b$Up$u<T^ck8=l+i0+g1?SV7K>_b^HXI~RD$3$t(QTF}N#3WE!4kDUNoeK|Ax)~$WGQe<#@asr9+J`u3IHR13J0|ItFxtDe!FnQl5Ys8bMFGWktixHz6ll1qH0{DCmHBplTg^!`kLf)MGk(<0G06>uk`RzTjwI>L=@hKwL;Y@}EI@QnbEjBx@S`_FepT&Y9#b=WqUr{yJxE(742kWQs}m>%r}$EWLbWqBfhinkZJ5CpFsn6d!9C*5z=qnk9hf0LEv>v92@lM%1pj7~0xPj_=W&=vcvdF`UXF08XQAXaVa>!Q%O47Y!J=K{DX~VCNB)5KOHbki2KKoX;sWS!$#uvX@lS9(+8aDSN%l%&u~5VQ{!}itTLcG5hId@OCCDQ@P}+^cto6Ehaglu^gO5Ymui@#jaEe<M;SsFuC)IWs1WV?|L8L_;c%CxI*J(r|WdJcEK|6D9s4zt3VN{qP+nB0Iu*<o!`{*$R&n_zOQwY72UN|myVeM-UxKDzv*F+}|$ifRo_fO~7B*I?|5l%6~6p5?i<C&i^xfqorRoiJbRW5NVt?v~VwPG0lLn#w+aCQ+NEs~P2NZ_w7JTc-oetP#T?G^QK58>u(gbz+Z+&(VVk`XbN_QEn$d&HL>-$mYvo&N@iS^Ri|vAs!@Fiini%U*-s%0)N*Kw)C}m#sV4s(&rv_gBQKjtw4-^JgtCvq%|t;1+P*+1rnu-n9!!1~=c;g2Y=luw#V?sw7~(u$@S4jAU5FzCazZyHdCB?fE~)C%@Y}Ws07Nr7jqfaeP@18^KznWRV5h&IQGcRU<JDYf~%=;R}2Gb%d!q(%jHH$MBtTqh4O|>RUh_mYfC`>z}A8ceg!!++?0Q#GizPtY`jw0VOIG(t4m{L?+3AZ34262szm!FG12lU|1(rUzlQDg_sizCkxCx;aM0$aoie50PGP$1QPD#kmb=x)b!;Ufhnx%`!YwZ0vtR^7+ix0=S&%y6yb4JIHZ+F1kE|%+S^8Hk}}hhr3sf3sIE!6(Z}>wx(yRS@q(!|b1=&H^uwJ0O?{$|ju3M6$%lQ7cT>JimolYK%#7q_gZK+@X$ZwI=_AvhK#|dDKGi}%P~t7%)4)1y2M^jjV_0ARgaxG@e}giEZSh=<nxRVhkpN%nrS7QRR}H|%H>ZX=dafq(t{5cICpnr~EZUu&`-Fw>YgY}A_md#Tg(4r}4Q$xu^cqkC24|XLvjqp05A@lWj+WnP#ii9%|B{~oAY!CWe@aS@V+f6DgVzl5!c)05F*)~N`7NINM*$Gk(lsRrI_hFH(DE_r)A+LBzvM+4etv?<ZB`btC9FzYPR>$&l|>@8XuILaZ^WD1R+aM&>}z}V8n?w2HT0r9;R0+)4z*uZL^fCof~9*CG5@lUg9x8M)JF-WGFv-2lbR*letE>7-F3P4n|`xD;S|sf$)0|4=*Ti_Q5lzr0N&upZNjP#KcEd$%_KeU$0E4|G1>o?^?c>9=S0fua(nt~tM157#2lP+9vNLFgR+FK&dn8PGs(qF@hm{WRO(H+>><6*sChtm>2ROh)lC+;H9Z+_-&-WQ-nT^p73?Y&w>!B>0TK}Ri3#jbzLMv*MT-i#Q)sm_a`h055=%PL_c;FT$RtQE0FALxeduKSK)zu<&8UJ&6)9N^et;?95;KnZV=KxjWz4AE2#GHQv=Q)$vSn?nFzQQ^vs_`V9hZo9bWoYNthT+BD)uj(<ayW2!2nX`GGiI&uSUk~Br6q|%!3GrXzY3uMI|OgabHM8skA%5rj|ii6O2<I!qLG^l1p!QmjG7mg!kIlLh&VJdL}Ro1}&Uj&#->_5a8(B+Uni(kX65Z`qA7`Td-6S>Pgb0l-EPPsV4=%EJ;kInbIjuYb17vVx%dRjtKjc8;PF<qRo0ZdmYb~>J(~=mk7YRz7_44{TwAe3vY+5$U$fui_8|!q?rQkH1e9#&4XI?O`GvTQc4@XQ3$dwfko{P;nh+WFeaR3t!yt<-W@mN2!u*raAhfzofhp+e%yHYwyaNw2v1)tZMTieES3;`CvFG!i9g&Co6!{Q_`?9nW*XN&HgG)8Zj1YN|ManjgTtMOAMWR|5zVY~OmtD@+>>6!MdBzQ+NceMVJQzQ&u?YgsY1%PS-Dc+21}1tLygt}0^hybbtdbFW$vh42*1!P(zg3-7iEJh^A@ato>a^}c+BCXnoUT^lm+#pK{2dxGQFob%M6_CP`1SXGT@n`KQ$7E8n4m-+NiDbu}669g;Bbu`>a8T0oMhKl?C~)al3ZkU`etvS@(9A9knc>R)M$^v+M0ow80d7y#lJs5F|M8jA+|bjcyjtz|m|J1k-OMGfdeq44;s7;S>GNo54|IfE^8K7er)t_fAQbn~k!1^~2)uW#AzT0$Tzr0#H7mbE!WkxAOiz-+K{4rjzG`v>E>Mj4fSs&Yy!(#&>VJ&k3JCq|=|aqtfHgr%*Z=U2NI^CY&+8*v@K4D1`qUpZorO^1XcX^?V28<+(%Ww19_*1KhdeNBHliqwmk*ox^U>{X3j;W##Mz0Z{(y*x$09;d4j*TgrC{6)61q-|l8Vl@8st_DH>*quo===rB$iDSY!ipV04_cYg<?Y&1scXygpWpLEVq_Y@j%aDedT?C#l+#`$1Egd<Q){hQKTMrsq^-ajdQVXW4&wyG!^(|A~q)h?{{=2N?PfK5IZ^<pBve?Hw?$?<i3%6s=_K3tm1e4I5I=Ndk9lpHDdf0XgP+hzRRt;xbTEKJ*$u3_R!Y~!IAKz1MHD*jPRH!9dxIPd>u258?KIPCI2x^G-j!IuXETfcC-$3pt9Z2maAyYBz}4?RAde_<No1!{|R?O7Y{6W`(MxE9ZB`2Mipdl#WM>j{0uPxqqx=zf3)5GI7`w}M(RV85eJx<A@TktyW&9(K2MvQDH)TW+w7@0vdi4d2h`o_r5R=^8&bjsMFGGnh^Xojdt4qY}|h6{sK}6aWE1!UIwS1PTtXI*(c%6klu5^kK?Yw;zlT929`{qS{}FU4B@i?jN>p-gge4M|TCDq)>K48e@FdGd?&UO!%H;f|2a@d!Q);7A#b#Fd<rr!E+R)!5Qzl27&<u!fNXnAeeiCCKO<yLNia`0y3P@@P1*J<iae8Ls31OC*(Mfs=B15Ko$wUO4*gJNaQVcNtX1mi<#w|u>^1M2)axp6vYzCVris^6iIBYq{oEBaY-2ahq~ftm1LPprpx5ieGQzdF&}!MDMONx!4?@&2D9Xdv`MW~BAs>{Jjw80qRn6#mW;kY^}3dtUR4r)VO0e~hN?2;P(%d7h$0whVDI>dh=`y#s;*e#8ew+mJ!+H-#TBT!F0L#TL|u5Ph+>b6C9<#!+_6>^R~8FDYzA8v#-LV*A{QhJN20ATD#n0h9CADtVPu*)(;A=*OCU{V;>rNR-CiAl)(8$FOeld?{OF$6^q4LrE@FEwX2p*v*i`|&b=}aQYtc2<P=G1G$9B*UUO#0i?4cjiMFlkuhsp$_VK@NnI<PA{I8+2Uo_cj2&W{(i#+-!zK&M8?UUNErdzk6j+H9k0#WaQ{!O#3*aK&WUZx76^AQhaD1a<+(;V_K>2nbXTSOE<TD4^q=T?JqVk;qzjpjmBM4$G=EB-D-U)1>ayCWzBa92FJ3y9>FZG)jx`MkK5;Rf&uPT)_`8U~?cIKqMG200ae3OhCQB)}R2v!GjopPTlXDBgS4@nJg~O#QyagZ|#g6kVXRsARvy#(ar0Ib;l0NjN#5uREE^`=Xc)VYYqae6Crf6ox1mh&JenM@7$R<6p+cpU-rw#u^bjxH4{Zw25(&(R=s{>8%49Pglki+1k`GP!?X!9Ve1Q9F|}5y)cDv5Mu)0L6;;)u!jtqVvJ*DO7CV_g@A8Xq^ZRt$AtU!OKKe1|ftnZXdyZH4;W%yh*koZaS~lB+%^h<5$UQv2xy)osG+7+}uTkdMqy9h(--)(z^y7Bi5;{-!&Z2h6*)(Hh{m)r75utYUy`|nUYFe@Po^QG-bL+S@EHj=gJ>hJ>_oJy81`De!70A(<Is0_z;Tf5^YA5sbtx^wB4*A;d86j>m7kA4C!vmy|@lVaD`0=>LY8Bb5P}L1t;wlF{a0P3Xkx?fKrEa)zp<P?aX%UKJiNGR6*b8>9mAP}XgS;!oXx6$~dK4cQh4LH&!(kU@g0;)&SC?us-7O!rsaNi(p<*x-6|>=Zdk>|5cZ8X0HI!8q3kNYG^@PI&2gZt-sC5~;%dt^Y-)O_*GP&?&FT35(*TpXVQ2X;v*u@oO)r-Q`KaLIK!B~vCkA;tqdXZtlYteLVN-ISImkWu+aZxgrw`D(zBxKMw4!S(|nv34Ux5##i+A;TtD0XQTh|&iK(<-cT;k9=xg7!H^Jr5QT1yPAxBJQtp?#hOQr>1MBD~hVqG*R0R9nTc0kXNmVyyu$9RMlf`_iUZW>V;h<XHuE)q(Ttna9G7C)|)9RhMbEfEFx43b|7AU#=E=^l$9b9&xhWx%P&w{O|qm2O{Mn1LW$s4y=rZXs|E^7fdcbF^C_^2ib0HmK&->qB}vd$2#XaA6-a#uFb;Dv%1Gh+>Hq#Yx(PBDP+&o8YDSWzCNYMB!ps{QSDmmD;^p`7l$j__-QcjrQYlTOi8z&DF;i9ohX{7gp`U^qco9<g4WBnWo4Io22OQB@PreuXePw!Y4C<;*ZK_`5HZI=LY-cpYZt~&izB&>fIMg>E4^+tTyq$H9Kl&5;{=)_kkAwy001`j~0W1)JW7)yMsSbmA&AoK?@qPPlKR3<JR7+!d?_l9LgpT8T*ZmNhp0{=y35fJ8cAL-9n#}vzC~Z;tzkbg>_}(9oKCd@-CL+8W1pPg<)1Q1yO^PqFGPOEpZ|jy3Lyjz;bLiSu*T8n4BE`8pgO6UB*)3GCbW<Jfb+#P{bks{^<HQE9u)=T9CN7)^o_mf-8Ez;e^uh)CupWUr6OkCI4V!Zf#_vU{DMcStY*d8J<F;()%*RjAp-?DPb&omNVuJ+)W5Qu`hQT8dhKO@J$T4OeInOzJZ8R)N();>g+bt``l94Fv)P3A!uDZb+><<cs5}7!d6Y;ReP7my&G#8jRnLI2g8Ka%67*4A=oW^xwShI|)YGr`xe?-afTp1p#%HQB%?)i`S*sHS0x~R*|^UtXig?uLU_SB}LqN%7mAND<LWnwRhcK4H<WgD3IlC)B-5%r4WL@k18II+yzlC9&m@VV&G$2!cJgTm;6Mena48GHWV+4%X&vAA58*-@qr#dm=*gWiEWIgW11+wL=1R0N*JsPuP<HWNSs(?9?qAdraz0(m?hPC^*Y!+peoM^nv=g^DDVm^_6<6bmT=i6aUK48Xu(fB^uT#v(C5wmK}{BEhmhEjWRmqgZ3hIINp=;B)q60qsAb1OI}j)Ytu|RNMlr;dM&%8)uV|w=SC3(T3cZd3hc}XMY7rf&oEs$M*`8S#m8HK8sWUel02mJwO8g+J2auR?er&N=%s^tolS_JUgT|7`{WtoS2$eb&ecX;s%J(ekEs|aIzvN%Z{Z0v9Llvljm5MkxtnNUATI5*jIT)qU^lZTfV!ND*f4CB5J@$S!3Dno#U}`T)}I&>9ogB<W8>CDL|30o@?Pv{}SP*uO+$2#NitX$u&#|s4k?|<Z1%>YQoI(ZND{2qcCIkN_6LrTqJF+tnMVE3s+rSatO?46ba}=&tw@;Ky21&MAYKD<z|3bY0t`z;<lR6!A7lUllOB-lDEn?&7N!{R%Do45h4z1m4M_aeY*&#rF<x$I^^AI^ki-Dv}-u#;kC{&r#y%M<7+ZaFKy_?PX{+iiS!opdSqr#GwiciJS|=TT@Ac&?~m{$Ee*sVeoE40P)9JE{S}r%nW?~`DG+3IMxeg;1w6c~Yg_@mnp`o$De>bzt}IQv^moc)m9sMEo1#g2EyU@aJOzGzDvrFO-+p@SH?O#<fn(ELo;tWF;?<5|0Oz^Wtk@hnf^Hn`h>{O!T=}f$Dl_T(WQqhQrO)4FjA2W{hTD)x9b36G=->mLvy@muc@e#4N^AC+7kdF}yFKZ5$LZ4Z5gI1U>cDO8$q-*1>Mp2^Gbd04%>`G*2{gV=u<2)HJbf#FRR4D;i8(dM0_{MxCVgSom3jQ`$jsb1BBbe3bI)}uP$P6V(=JIvp9LU87!0G<aifP?5soj&7t5K#DBg4Gy^6<q4Q07#c?!>0SU8jjmj>fOo71|!R^#d<{e#<xg|R?;#O;rlfx~Bh%3&+|?#^HF4Bk4ebn#Si2r%k_#q#iQC(V*m)4YDUf`NTx;hSpg0da(?6*rC;y8D>O$6)}h6pMMb!@)cAYVrL|TMq8S#FgdXS%u9T7FeqRVz~nl=kgW+mvT(#2LAYTLcfRJl_xZ8Yku!SOImBf_R!~YGBFY*oU@)SYaN_%8#!dxWq?8t1F}6nW*e0vGwFY>a&wg|Z-{u_+Z3SpCa8$nOptm&x0CIAB>mB4dTcRuSZ5vtDq|21vv=&&!~rcuGz{&waFgjNbs;tNz@Vq!G(vo>fDS=iuUPh2Uu7HR#&fNoWvnU8>;OeHa`u8V=e`Cts-3mh$ssKeEebg0(KLSFQnAi;s&dsq0E?e~{E<nSL0~G%gI(ikeFvy2>kcjKeYe^WY7^mhtFIk+!L~u6&mO}&%6OaBiwGMiB#g(07lhr}Wq|B7*30|Cdc6kJK>-uK{NxlBqJJK{VwKFjgRs;Nh(m_jt1J-Nx7paxQ~CB~xrgGR_^^jHUkO3q3Rd}nrEMyZqT-?{*!-l!VP-OR+IZRTT|%0v){Py%1dnI9%NLI5)#L*9?jD&uU}^omy)U=Q^l*p<LdBJ}Hj6WBhL$)k91L{oyF&iRb_&M@Fw*O>v}k~XebHfE@qie>M;?KHz{u4`j5Wv*wS;IJyR_NRw*cW8n?BWw3s)v}ys2|RiPym3bvzlS;9shuW5;5_EE`0_6nWzwr2pmSKwj)!AneYquNk9W5G8AwGuxD*om?vA-V<n1BdP}WCXzJ%fZZnR(=8XA>~xypD+`ejk(ymuEY9n;Scw_^(t~S&uu)vyfIhTLQ|7Ui!FP`Wf5+tArt7B7&X7mhonHMG(66ctrKN+Oe+Z95zG`>6tgLP(ou{X`9hdD$WPmdsBG>tb9skoOrkRY_y>|~Ua~(+=#}@Y_5hJ(!kEmZD6J}XcOIg6+p>+;_9$?R~@+F!?R;er7#>BW;{jSrR)Xs()8C=Y#Hyq<EW;bu`z#VOA(WWCTnJtAxI$D?ry1HS^6t~|8;Fsvr8%50{t~E~Iem=+xe19JDn7DL&%;?QHhMb&eJ!<m9x}*m$WCM3PJ0Sn#-ZtG=Nw_jDEP-m)%s{PtN-S~vk=}hi@!mxr1Lcr&<2&0N4Layp><wMNJ1o<zhQx&|X(JlTR~$z*i)uOU*8FowXf5K9kLtZZrovRQxvh4uZlSh!1(t`+)Gak)cfMU}IkehyOc5(khDuzmslgljeBp0pj9~Z8NBXTAXMV<1g@{cZ3TUTTo%B&8(+|_T78>nqQMdF4Iv#G{#SEM^wJHQO=IT2<cmwqC&d)kX0E;t?N|97;ZiSqHB8lEaBV7;%sO^QVE^jf8qRq)W8)oQ>^r#<iJC59rg%dcq6c}W;t=dovcq;kb6OU~!EXmYt($iU4(AW1xS@mrkTxEHiSYaftH(&rDVrUAlR3T62ubY~4LnWFI$8JIt)WQdNl%E?q<!04EAs%XmH-}RI;(v+Wo2>12(TYza8MT(u^}ZxqY;1i}Gj~Q-9DNz&_*~xDD^T@ob5J~WaeP2L&Nde_gbsaF;T+{U`0&1l>CDJr0Mb3qXn$9kLjZYLvpMe-4>h8avea=~mY+avytKfHSZUYuJ?cv8Y>@jFfpSVn9A0x<2u5~6nHKIRTTuv6qtINCKu|06$Qx(K5>k$hQ0E)th%m*e++0Rao3AnrK^)Tqrs}^$gqr->DJ4@-B@LO8B^{gPnaK}y8<QQ8>T8&%lM)#OYL>vHKL!Cgz`_!iP<MAxGp`Zl=3%mJlK3#*c#<OVI0Xg<Dky;EFF?PckDr~c-`$JPb+FJY1~g+%(SXqL&Y)K}^fI+!7P>^fW*lg;6Vx<iYr}wdp)z#<kXo<>z3|Ztu{Nk{CaRHK-b{rUwONKq2(Ugwnf>{#`+?^p0Ht|3nTx;|s@_&KmRHi~!0l!m!o#*d^fAXQ<sMs|lt|WC24zy6Z#7h`Mi!|!V9pMZJGVQYs;LY|;RU+pOL$N=#{x7uKrvso<-<i<GJ5$a^bNhklrr4<`iJN*wz?R<S28$Y_O7*O$RuI6s4mK_LW^2YDsrO+q`tQl9v^B4hZ}FE#)Q$(VWM<o5=V5>E;#shWBl$wJsuyLv}uma2N?7fDDh4fBR=v>%HsjJuLHS{oy-D-&awkoNw7&xD=DHXSj=Bg*kq4#eu|?cx08u4tIa|x>)-qHJ39nNtt{_id#(e!Mx7QH4-pXOpr*6)udn`NbCWC+7mk~3hp!k;n8o#y`G%<rw?&c3Hz(L9JS~Se&ts0M#0b1v7X<u(sIr=Zfo)8ydEd6K+cHjdLF1#Qheo$LwrW!ZNSXpvx4!cdYK`<>A7~kY!1RXYdyI!(J%+5XC#GH_3t~QHTjDJpW#_Woisj#-F?Bk*;f}CQ@Yj@!Bb_;RzfF|g8m|Rcl0_<i;#}a^BAwJ1(h3f9btWa1#3D7r<ynbTZqLHQO~C3_JwO>OQzZv2+w`wgUdfY4gpo&p)`br~h$BD^Ywn6ZR^?^bR<Be;3vN#=f^6;NaE}<2yx(#x@`|5qnT&K4w8<=ILs4^zw_znA_^8w2nf$8JKAZ*kGTTbVF+xP8kI|wRSo>T9ue2ts8x&oEuQOj;?njHruTGLJ4>rlD{g!_}dTaX)-6w`1oqsyT0kz;GL{QR##P|%mpbrpok*{MJe#j5#TB{a*uyS%&6maotkddA#NFdE?1Ex`UczCzdlWUggj>y^eoi-saX{Phg3rvt>NQe#QV@3-6ShEbxAOV5Zu;$0`i-|zvI90aBr&96DM<K{{=6mOqCUr^h4<lBfIdopIyj_ChepymZ8{_ecp0Oa7avKtuiZ<>qO_UxOG*eU0xB%)`T>hooPuy%nnlt3%VGSU&$%#cYFIQ5}6=07ovB=e`5pSL0q`tUcXo~9LYhezNVV!YR4oLh=w|r}u976KNwzHU>R+@8iq=Q>_GE8&OjU&-IYRTex&HG3x8p7}+J3iUALTG4<yLPW`C`P;4`M%nmzoLIyx$z_>3sn0dJ>ar6A=OW-gv~%E*^vt7Zkc>O6x-K@n5Xd10;Hs_EhLI2AX8@@-}pUj_y24(&bGgyao~tpk(vL2b%`{M(NkcwT<!!7ai9{7hW0{xsgMoCE3OSGW`u5;7Nl+4Meij}{EztJ2#NAW!F4>oeq*qLpt+R*PcOx*ZjwdZVTW1un_Q#+R{UWxH|a|y6-xr@bw7A#Q$95;y91ZhEDOTg76E4yDbT%oqRi9|g9?OmUgi8T2)Y_4BFcmAlL<CA?M3d8ve|Rkf}?D?8LKKHS0Zw%Xic{7zX{(QO;KlcqFFT0a9q@Qn%2<dknuCW8I&H;zS9y-or5iU9LBh&KRS=0BenH$gJ3?%$)Y*0YvJVs;poT;g#Ch_1>t_q*R>jLGLeT`Ok~H*3vi?)9z1Ez^lftev&p{<u#bD2+6<(8X#IVVT-R`Ginrpqfvihm3CcZHNRC>GEZ|5dyU=uGqXE!cD}eN8uCAz)Q-nc@=zTRB%Te@<0_t?GH_@!9sZ-^{wooHx(6P-30(`iGv4G|Ed3}oL&L5@qe$E^mZ668{+txL7V>G-y*q}iU(bppyKYt9E+qut{CyWh-Fq|o>TBSrz>9a`aFy02gj1VmDe4_ou)m_%|K1wwYVIUtrc*bY=`I!`B#q}AdM>>IRwSGSSsbEt}J!D}5e?|7OaECsP4bK9R9^x!p#KOZxzP&ZYJxJ6TAl)HYKO?DHAP=7m`D*9s_5e%kvg1~2XcUReei{pRC4;PSQ{XU>f=2G+z|i@`gFfwQBx6t7_oIVGrQsR_R6?x|)M~&8V%deLvyBogC<++r<<io*ka8Y#kPMv<f;_P9dGs};5{#8;-pL=WsU^c(2;zED&3v?02P2K(LTF(J_s#V2Gz1;d*JZ_`&^5b^O33L-w!nds<<u~|T8dqosgtnp02ZFaaV{j0e@uLq#}jwQ{iz!Y#lyzM4I#ZfccNDwXnO^pN&;v3qh$n$EslzbcY^TGVenkX-7NlF2tKMqWXDet*$@T%C1CXtoxtp{c}?j?)tx8(fbuJgRPBS-ZR<t@dH~A?W-(JLRXtcTSKnPZKJ1o(8e|=&pMmTk5wF6Ww^Pq~9EuIpe@rwpN#_T|Lb}tuu|&{Mt1Ij8>1Mr0HHvAh=dlv145bF0s3rEcUS0UtLf%qvt;_?4wq!i9V;KOQOh1&Wm^1zC^ycKnIse{$B`$oNZAb^%4hMw`rIts(Lx)wUD-$C#0j}3Q0z{sPc|IFif-7nqkM@OR;+9s+*+uXGm(oW-X(XhV`NZxGEfNXJ*^ro-kr>{w@oRJSVK*Aza{WBafXhgvrJLH8k)nFirv2a3GE#YwsqCYXXx-yM^k}4r^l~BWYmEYY><<@V3csmd=CiAZzDgt6coJ`Mp$`*^B9PHhRQxGtT)W-2CuME^O_iX4QJQB+aFdDR|2KIt4Jjjf4%?OZ1JBd2qT~g{*J|)rmlsq14qRN*=EYI!LWsc2m}H#!6W^|MiOz@Xyn>OAb(c#@!x}OYi^zhNT+vhl5)4BkLOb8R8ezxGrGAKQbzO$40)~1K#BJ0m(tUfYBg_yiRe3e5J?NrkQ+elOf_s6O7LJ)Z;!Te%PD~aJ`C6ck#N<ii#I8?Tq297`<Aj?kfT0Wn-JjZ-&_!dy<d~VWi1XefHDNJgkG#er;)7woQa)#y;Mp9%l~hNiPTvxAOMO|&2y!s&hK!C-Z6PI#1J?QnyeD1!uelTF|6l>F&ufq{1}j9vq<T^dVGxlBgMmS&%Fh)ZW$r?)qS6L)LrWpjbcNA)wnYsRq3K<HBSPD~lUBsNHk0IAUz;6jETX{2?{Ct}f`YD_e(u*Ga)Ef7xUMO*Zu|}Rm_TNNT3W%e#61<K_b?Ivz3(3I%6FW&Q8c$I3teZ*+z%SRojJHP$j=@I@NLWudyj%loMQTTP)Q!yGF_X$Izr>b<1t@98u4HGqX`+Ko-``rS8Zs~#Cc^=sEiA3dvlG!#!rRyF4tsvvNupUW8knd7NM;-fVJUxn5J*#{D6Df7KwCIACWNd+M>1;%$j97J5iXi(%|o>9v4gRx0@{DxM7p34Ieq!&J(UWRDy75(!B}uc_y3Tsz-oDZ}Ti8U+-Hvo)i_$0F}KNgRu=~tDd8s$%ydhXuUBWj~q*{%7Fs<n1=3)>fRA$9^d<JBXmciy*qD(ZBR`mwbk6@B%#7)%Eq|E5n=QI6!y>GlN@8=x;Sf4YstLfIHFSR8Y+q`6c8>vh?MP(G44#g^OQFS27(&w!Rzt|PdA=X^C@ns|IF!}aj#p6!w=rA4H`MbS_+4iBjtCqs3i(G_5QHxhQq5NgeuLqlOY$lBsg@7VvDtIF=n`eeE2lryFYj_*7ad%XLNT?d{{SjbwooZ`vrM5!qW!%yFVCwC{otV0^grCSSl=TpmrzQtv~-O&$l3yFtc|0s8g3S^*~2Wwt^-$tjt3<AzDi=A6PFpL=zbq7&>;}QsP3eGDOHVt=J-BX76O~C3rBxMA=8YcW5ZI7C^TtqP(wb4N_P~mLVd{8wtR*;`faW+2cc?6MJS}6F^D?$mqZ?gp`!AYUI5>C9vp7n}=3xdZ9x+(IMq&9n!QM^*c3N8D-NS!L%tw<CplRI8V3}hQcKj;Vt(>@NMg)h(WG((hYlttdk1I5&z1kHyYSBlaR#(LMF{%A?c)Y#VB@Clh6P=>9kl}+&CxgbWo%O2&-+K^at2Uc}nE;jpdP?-ZE8$9Vh<v+b5N(MEKEGFLiv<wH2K-mysuJckoH20Jl#k6>^~?1sO{}xabX8HEw-3)DKEaje(xN6PQ5Zix)21zq)CTAK(d+T@jfW%M?VtlUBT+hM9%RCh{F5rUas!<5Q}l_;xtdBZ3#3T}sTRgC}~8UeQdoiBzO>pJ)WHQ6q=qihP{iwJWriXeeD}*3=i;-2w-fGnq4~nd~|-aaFFIy$CleMNbzviwOu4t-(yY49M2Ar!>AUTYu^#(?Z_Lsl@Gt?sSzym{3TL0v$4fB(gq>2Sz!1_&GJVDob>!1}Sik)qyV`{x=I<0l?kJcL4W$uMo$o`2Tqjto6i)F8kWeT<E{w_;U^x9njQitLLA9J^0)Sj6wVYClIiP8J81aj&48@*f8Odo!gM-z44?6{9~?iRVE`R5(`dt5b1r8K7)wbAX5p#D!<@p(ttk?P&fnBZozMy6v@3e_3b^DLT-mH%25;n=C-hvVwvKAq3OKr_F3VsM7}f<-}fHrc(Y&tX!ZMa_Q>?{?g_8RwJ2&8V#fHPE_#TPpx|hY6gQ($hFP5?B>`cj3|m&3m|NmMVZ`-$wXBwYy(#?#J(m$ayc5O1eck@a>GUd2P)*_ZX%ra7D_zb5|0G&c+<MT9AJ4=>dkyJ8kP#x<O7ban5d6S`9C{Yo0$rUIWB?X&0_-Zr?^92zxuQbb!6#$r$tsI9zJGv;A|fZt+Lu&$k~bloSC*`ZR)nJCDBMS>5X+>s%6%7Yvm{}=&3TCUj@kLc{$r)BKU5nfxjO6v+W_MrA_lpygm`^(E7FjIZE1^OWmsAjqdb|jl8KTPm(<84E0K;}ZjE5Pgp|Soj(m)6%(c)Yx&zAFj<g3Oi3FT)k&Pjkq!qLuy!)Pf(^`)@;@N=ye+bnU!An=fox!jvZNn(g;udpTQ{)I6_)sQEB!ztb&Mf9X#UCp0zhFUP7LkuQZ16+VP1)ZO4<4XT(^-SPM=R>tF6-g%t^;+E9Ig@~4)J_=eoN=HzY<J}CmvT3A&EW>e!!W3RIy}ZZaAyryA))9W;TL8mPjF#EX9Q4k%JF(JYXxytil2Z!f!t-(>CwE7iN8btWyIHmu#oW>_3@&CiOzyxA7A7`oyB^U7~eDK27GON5?6e5T(0})9h>R!}Tb6Ez-XUBP^DZ!;x1x)VM;+RWd<y?mPD`>g$j<X1OI;YtFQB9S2<9MetDsY)y;x=Z!lb6^4hq0!TLi7|voc;Uaa4@bSUSb@EP>+l&5rbF#$K&O1a->-M$&gJ9d$CbYF@?87A8xC1W&4;_L8PVA2Fw&s6MykM)Q{#X9(>U}m1fjKMR?Fx!)TCU|hyJ7qNbpxzx=Wdj*36pzRIs)^F4cR|O6TvKA!gdKKYk-cLp2>z3GuqOdkX%jFq_AY9e$tmJQD`C>utyuiUyewMQ^N#aG9dcv6D0ujl|Xg(9p;xGnSNX7_4JoWzd;vIf+)RUxV?6gMF-#1q1VuP11&X?`7_DyWBtFed>uxZHI}c{YBYkE=`H%8tl&0P`6EasZ{aSBfrdfBo33ZG8bdrKk>ZN9lMW7$6xkfv5JH3^+s->z3DZ+PF^~G&?d{Xh2k~BvoW<3^=x+OdmBIkecbS@Rl}O!tqwQQ_DR&b|?kJbKCTdi1^W3qcdtgVPlAqf9yKb=`y#<-7oZexjH==gf+&XR;R<>2k?<eYoT?-!Mz{)~MGzx+shV`z*ii6#rqD5P8^zzZiM61t^KU8LKvA|ZTm6sc`CUCv5$5_?)QDhg*xPJ@bW9Vvh0hx7s`%W=RRdn>Wi17jDBK81xEWh<~pv)EOR}jI(4W@#P(wKP`Ch8TFf&vBezEp1)00#U1)iY|ncKCI=YwbW&vj6XUfX@LwsSPpiw@bhs5tC6tP$r9|{r&wp^Xq~k&$!~2&Orl#-v3=cTJQXM+Uvqa4?W?ATus{Y;8~==3Fw4?xiWr1cP^zZ)LTSQC1+4*e&77uaUncV_aamq{tvGRm(elC|F~bM^;mzep==HjDs^XwQcs-i4@~dH1%!yc625~+&~Ho5c0Ml^Mr`(`vO6wFtTu4CJL9@Bprt3w>^c~vR=u%{vpqqdU6WI|gKP*xajCfjHrXq0-~=)!<?<s3f31)Lt$-tF{dGM5B-lJ5V3Rv;kwu#Hz}Hr-uKu``v3kC>(1|M01P^rzv5pR1`~yJ2v>O=a%3Er0z9yxHHyUvze?$@^5-Yuitmm%yNo$0J2G!0W&FcRQ=MYp<VYfv0$>3Yej~Stf<_TLvVK2GZhSFR(FIe&=4h4IJq<>4`GDV!rv8!&%i=Zc2U$#)^vL$oOoIAqzn{z+47qsx>{4SB3v1BdO&C$3=A=yS;ayKv@<r#ah61w_{=En@r5Gg3~76c#-u@fk<?IIq4z%pCoNKpsgZ8XHmcFDRQN{6rxN&DoKDPuvf%SrGK`UNx_&ys4WN|PAjLzVjbhrL*R=+h-}Z#e((1loSccF|l@i&z8MV$Q%CXq6&4h_<Z}c_l;ohffdiZE+C}#4M6v$=B9*8YwAM;*{&Sjw$j9I@#i!6NmVC;hcuT^qM7K4~vI-^k{&9WD;T)Hbmqzr>2-Kb>q2lMng2HfxVD>3-zj!q33uTvf8WW2NjLpw}_Ybvk+g8{@{;G0^}}PQmi|zajSlxJE$-VK4Si4=+3*^T#qrq-0sw%=G(*pVbaw>h{%gH6@ix_475D6&tV;cFUs?nlr$v=>jIQx2|dO7-6yF_0YvEB|L5l9oPVY*@8t&)Nx;l**i)1JGfx~*<Z~thb)@zpAqLyJIoB-t*%1m<Q+2942g72Ee?*E2RdG5?;9~dxz-gg(r+s`Bv7%j5<Xj4r=QdzHb)Rf81A`0t3lT}mN3R~zp}%eNXADR5q?Ydk*R$r;i&zS9$0Mkz>5AwJ18IjGEMKZ+zOT`2QrqljKf3gX%bi~$WNc`_Yy;_(%$e?PEW*8xtV1dhJulKt_!qSN<<uj({PAgR{~CfibG7jlEPOH&o<bWhX2u$FAbg3DW@0hK<s>Zf;iXU=IjJnmv>)Getg`Pft&)1#*wf*614(_ujY0eI`kY>i4H)u;18z5j_GNjj!mkaRug2xf)E`HI8=e_~F-?P;lEK4qa>+{2TCi)C<sqK@<&ZOaK0jeNE|C`KLR)Hu#iE@;`jD#x{<lStFK&F{K{c_T(N--<Js@hkBu&$HoTSjVx$@hKH4=o%ommW=TYkPJ|Bz_HlGflMU_)qE%So4|8ktFJim3$rLNk$aW5r3s2T4I6CapwB+$#;E<t~#Z(1+?$ZTZ$E=@HBu3drhamt+sTm73H~S<C*ZmL&_e)N5b^qsWfGEIxgiipTUsCKy`AMDX0@N<T<0jf3Rn<>gEx>6I7Srs4Mdm&UZ&2Qi3KTOZ%5$nS$ml{x)IZ)0rCW^z}^HmIW#V7F)OK*Mc9+G^RlsAZZ|(aqFsjdtPPr~XU&)i2ZgDh?*3VebPlvkT+hY5bPXeXwUG1fJo_qoa&dq5~1KT5qA_`FBp4cSdC%dGcn~7ismlZ|n??M&=6MBkk@vPd%?_r26on*V^(IahV(RzJU|&+B!XZT4h0&giS@rla9|OKD%riHi#RZ*A!6AS1!S3KCKnX6+ZQ9Ymk=rmdH%0X^K)CPJDiNOAX*xCd*1zutoU3Y6S00wXr-lbvSmU$n-sRuxF?W?18g1TafEwlFiHN>bT^RzsfHH$@wL@5@ScayeN;T9cty*GrDgbRD}d!Le^(D6qq8YM?-`S%Z1RTzC|oIKCe6}wK#u2$L3|vF4rw3N_uwjDP%dudyNgesrBDjNTa9|p%;EmHhmuPt?2jR2mw2mGR=p@V6k+c`ob?K*hsM@(lH=u%qSNfmpsC4E>ylYKt&CsSQU?ae|VL_LOzW73ERBtcd!B?#*4<g-SA-Gbu3#3M(g4Wy;C`gr-b(HYX<}yjPE}LldXGB+2{fiz%b)hIz~{fKGg~$dj`AN&g5EAdNJPgcDuYCt46aQzMx}%z$ukE1WC|m5;G_x(r<9!`6(UZ)6Al>>m`0p|B<1`6^H5chEAobyq4PBzfn0y=9YZJ1?L5OAf9(@Ae^|BWT_X8DPc>EkOxo4LwWB!$Mi2$dgH4~ts^Zjq#)q<ZLX8>kQ%F5Se0-t9K!w|8?>%603xBmI59|J0&#vonr1&dSH*hpyD#u0u&nb3Q$?js?1t4+8Mi@S+hZDF1Ga-u8+n|7z1@3x6Z*qP|Eui{JnRCqooq2N6}S_eS|}EI_bhLitW^~TZ(t|jIJ1U0#nw-#-Aj;~N6X&Gso+WzwsO9$61!I~8vP^%jt%{Z7<@Z%cgr#(c07VE40!Yxd!7$y(V-%&)XRK#Ma-eC{ny&!vL1rv=>3!^25u7Gvk<zu$LH6F?cszJqT{tO#EGO&7lM}L6hTHDG#27FTs@*(Aqw!RV8O^et5N*HT5{~59_dUIgqR^7gXa;u=d`pmXNeyps2PE?9I;Gd5Y?K+4Qye|QTtM-P1nz}eyyh&ZAx7cxGRF3e7oQtkVKdu=b3LX!XkMusP)VowfkqE=pRe4U|4>tod88QO1+MgEIeQ8zZMY8v^Z(oCrR(#-u$w!eX$ARL3~ZycFx8a9FJz!r0C41uoLlra`qyV6ty`vH^RvLPt#(B69d7|@kkvgK0-LtuHJAZXscYFK^NDLAV4NI+}SeDvnJegInX?`KAN}p;DZVplYkPOGT|aI66$u!P!r;pWkc_*N_pg&ci^GpaPdZ9N476|N~;6}n>Jj>scC@B>*6FWa3v0pv&wd`*;%ZKJTn-HYt}XNDf90g{x@^AbYP2B?gv8-);fP7geq@!!`SFE%eGS4;?axt^D7+Yf=P#s3}H=0`Ro8_ff35TsPZ@viVz&KDiq1RM^J-bBNVkU8no2HgA^ltIF<t?kHzp78>ThmX#bR{;G)dUkf4IE7Zv`6(-zkJ*m~yn#9KNI;5OlFfRk5VhGFVf38KB_s$d(S4UWrJmE#tXAiyMZw`|mvK}^^0y`$?6zgfE4p!M-!VBmGT2bqXV9{`!8k*aM50py`7VV=RAIV(L$zX_{yK7e`DUa!cl<rS*t=^j1(_zF53<4bevEm#l0g1unOm~~$wa;neK%Y4d?6H)G+A!?#OEHG7fHV_j~@&Xo1@>FIX&y`2&@Ck5S!F|1MUx-ra@>HFYvx?pOpa--1CmGuz#%$eO;=0|h8MR#}=Q8eUiB`M2g6GwvQErlM-(|_sU1Ximk%O=@uD_p55MW%s^#zD5ZHH62p?B@PM`$P@FHW%s!{=gn+)-+H(7Q~NyeC#uNwIRrYe|GTia0T%G3PATXzJqJ8@7^i=b`kTOqdr^QDk}EUtc;ZDA2V4&_#PH#>Oj%no+}C-J2;~=OIzn1!QA%yiCVY6IW)#INb9pnGTTa$Q2rNd+S@I-4GAUC~C4G<$|T-Zbl(J(o_AzpuGW#{U$}=(~e7GDUU#;%UD7$%qa8{T}o5m=%|P;=Q6D!JHsTAbWu!S6-BaY-I(ntjK<m7bBU`U)}$37{vJSv!C<7ld)gcb0kQOKr1kQ&c&=rJNRFGuQcA?rRNWD{yu_GTssgul6CYNRnA>tF&qo0T;yDy(>boF-rXzu52D$`F{%oQL+bX{i^Lig?>Ee?k`W6m7%QDUJ;w2bpX+|hPCw}tIyH}ey=}xW25gDK`YLX32;);Pq@8Yhn)W9gK?$nzNdbB1=mig*wbgx;G6t-AvKLs2d2PQ{53eK>z`G!vv?4Dt-F#01Mn4Oejafis))KH?^{IZnQP#)JWyIna3k(4RP^ctar=Bv|W$o8Z|)lAt`GIklm!o#Kr2CL>=-;)K;T<-lFrAqGbVpyKMEInnaXurl`;10@&>1ki&YwP{kdkVz)Oa9(k2lPGm0gX$aaO-?Smiw@;L)H>>5c_l{5y*T()7=@$pD-Jm?7`TN1~59sxi+xcZMoZfUFMvEY!^?PiCp<7-zeppl|Hk-O+IDl+cr02@kzB~T5f9RyGsPXQPyqKN7TK~-oOeHgKcd|#@Y^Z2C>GpxuIGTs5@M!ex1u^gx7Cz6H|nOxzw6bY3qp7uGwv}Xh2kdCisUbPCfmxQqzW{z#oJJkLF02^fRBM_k}i52m`7n6$8-c(o*tP^Er6R;)n%1zMy7hXDYgjW(DE5F1Hmby|0gbvQ94Z!wmLw-ZX@gP`;VJPR-o%zzJz89nnTqMzUZ{gKfV(N@lMmy#^Hi5oJGVeuFx6s701L8pKmv6O5yFG}ejd*L^YRvbl)*V8sH?vtTZV4kT+pT3YW)|Mb0o;!YzVmeTt>+MLYoq*}SN`^(_n%aHWB&%Y{pJJHzYnj-1Ia~bShL;{^!P6YA#Uv^#(N;9&1aQeXE=5i>?)Hs7CSf-*`nBWr$HmizG1iv_KW&C2AaY?oB+~1M3Q1|~+8v7d39~R$WQiut4_(g8Row*#W@*gs2YgR@@hgL?MxmV>4YC&XcW!DM+DI?mkl4W*Te0KL`zkfE(Q0<VD-4MWkx)uECi14~^Z=0(5qX$*oe*~%|B35KXZ2j@*!%X5tQ5_kF$D)w#-AFP;WCK|^@CC6ii)3w*L)CHWl^?$<!K>vQ69Wj>_K@jP`dVnx1ELf57c(Lw%RyrYr|)XP>dBBpBoW@V6;uv1Hbnh-S^rp>KlOVD>IOvQ{`W@bG>TQ8L<5)hX+Eh}#`bGuE2x{qC(G)&K_oT57Qy(rkbdlJ5$R}O?}N{)K!ibj=$#gYe8_h@#2Q!(v8+H5jA4cmhXh7M`TLJE+>^_Q9!-SvgL25HFON^zZ7T|~L$6S-hC1nEyrRjz0ht~W0Nr`R<TTga8@3Xk?T^|&oB5{o)H;5En$HP@PB^$>COFBBQe9`k&QELxp@~SeAtAm<?(EK1N*69$ixO~@$04-@2_Hs|8_u8mn<sqE$O!35fs({uJthdCVCwJa5hG>ROwYyaCy*!r5-Ru+X9H}-T@nsk`lo*NvxaD8Pz!HO=tqv(kaEQ-;f!QF*LDv$p?nqXhx=c*k`^X1ARXkp=&(=wCi+bULHTF{bxroIo%S;uB*gSz(UgV6EiT^g627^eKElJ9*~IYCxY=@vw8*SMMrIlGdLdL`W($RE`+&JzO2fOOs6PB9uB&b8vPKDk5T*EpeWK}z#T=U~zi*TZK5$OfPi+i^NOO(|u1I6QKi2k3`lVp5gd1Xlx+WRZ0sYvlL<#}SY{oGY(Tp3S9Z)+Tk}HpTNZB3G))1>!D#9T}=4r{rYJWzih(pqrxtOnEq@N_6c;>hEim^Zj++R%|xX^iB6K2JCIO~dfj3z_PuzpV-GMYz9s)$q}I9U>>w4K>U<EwlZ8a6Ljs1RphY7$_;Yd`Gvby5<o9idlQb?^yg^XQd{z$8lHqe8BX)P%ej9Fo@YKd7~oC0A|}lq!K~?}-!J3=o01jS*}t1_u<?f#kwx@V;t-pKXpbKdSvahC0Tr{|zaoS&}<s)JYmnkq<GjNhl$3x%-e6wOhLcF;M&dCx|)4LnUS3czB1U1EC;#NMhac$j~Ax-XNPig^u;V)#d(h59CUsZrN?;aKN8K0s#J>-7Nc3ws<~DYO`VpGhy*O+n%S;V3hcxe9^#`%AMk&JMhaZYX?Msh%i1Ex<;C@(pxc4*t{`$SfMO-P(&W;SufJaH9?6nF};}G;KHb;$y%&~=T)R4P8=WBU2QWw^9#}Ow=02QZ4~EhG7f*T>-y5pmengNHqzSTxXqWE>*54D3-0|t>ZAWJ)c2XKy6fhq3xg-R8DNQ^{-`iLX5ZA)+bEUw2L2)RFxDdWfuTqpV8>}p&w0#rJ20lp2wYup!oOz(>s#@chnr;9mHceXw$FW7p^#F?t}Xc4+>|}#uqZH-%nHgB?3ds><tqxD6+QOJGX6e0uc|{r?lVY_!dT6<?mQ;wTHbDG%uLH$lz{M45Mz>iN$EJ0UB=k^-7u_Y`I$E=L)LISNbyP7@sVa9rCJN8NkuUT;TsFhXNn>Lc|F-kHQ;GLv#uNHU{Y8z_Kgfn8zgg;HSK-(Y;J>WX`HH-QHUi)EC%tz5b$po<I9LKcrODfqW0)ZsVO9v+cvoZgE5<noVwwj0dd~uq_`=W+Xs%B(8p~0JVzgP;cUH*LA-7O@Vl;Xd&mhNPmS&iWUo{nvnH)j;X!E>1xvmL53yB>A@?9rr2KvJgIT~4(B-Wy5`ng2Va=TUK|<t_Pi1D;*}J4ARr~j6{7r(<>MSNI3}I^WyAESH?yym@J1-j<e-YYiW-gB0s9$;XgM!`q#}2hS%O#dSLdb8KNc$)%zZeq`ANOz<Z0eY}7-v*%X3q3v-lUmG!6igr!|pM1{1ZM7cv<((U6$b3D|5-Sb6RA;DpUZpbW$JSx~*WC#kyo)2_kfjC*ZV=dYY)T-7Y7pRhTf;MbNUN{gFuZ3b$3_CUIlx1Z``PD%Jrl?pUdaRtPFbG|}pZVh^$A45+~s3ayGA97>{L<2DVHtv!NeeO9-3xfD3Z&kTog+n_A+tgISe$(kR=Wii>^$oHuNu<GX?f0h6IdT_w~1z9Ybp50g<p}!+%lOCqwTjfHQ{C;?dkA*qc<ChBN28ou>O?yPkWK>PeDEEJsP_3<_6AS#hvy3@l5K3ZEwvNdr_*Hym5nqWr_!EIIowR1JFNh<J{Jut99~P4g6RDo}wS+<Un~nqo#@Ld05Yq@Nf`4_uBvC{zO>!vUu#GL8%xcQOzfiaO?fjL*tXXItbF>t!LKj#swApo%M7-~64*KaNB`N!VI2UVR2yMz|DA@ouCH?C>^a&6ZQ}9w1zvJ^{9Hb9_6-@#+eR;oD?l=mjX91IACV_nbITP_0N+$SD#?=!GeP_6tUp%kls-kRKTz*f?x@ZFhH&|S4rkZ|y)2tW^Tu@uc_nL^#bs}vCkeZSDUSIKwut<v7Sb(3*@OlRK02uI(ppzZ1pLH161ScE{l)D!-4ect<<!PN`s3Mr`SoYoBn2J0p+W=afhGifJw^1|zd%gM!fg$8+6ypymBQHCH%iEaWk$s+z?FIWwLb0^e=jmtge!BmQ1~P*u2w<wU4;nC7Ml-uQegXTRru}eof7S`<vlsq}56+Y7d`j_8-V^uSt4QOY^s$5$2asI8926`kIRvN)HsPZpNbS5$lM0Z`AR<N?3R%!%^12)+Pxnc^hBg0U<WdFYheq4*Ikgxn;j3-vzmSF^6%e7+1O^^l*^f!AVI6=BXTr+@6$HNizN+K^1XKd(DoWd`Glfb3mJ_XxfEj7>FEN;S2skP6^x9Df{6`g`2R5%^9xFC0AiY{>r#?~q4k`G=Ri^%(<LOaiXEuDj6;?E3H)y_#@i4-?rW6TtY<?c*ZZ`zBL>dcRPEWK{?eBQ}B#f-%4=k0SC|3!pP0fCKNZSiG^hlA7{S(3M42qq``8aH7I60^%V$p<QzFkS=p1Du}Y3j`SC~Mq^#Yl+53<k;1Cg61EQhbuYJ?cAU-z>)R{jx-K)wC?Aq}x5iy@*U$up3-yjF+D5ll`TWlN9&hbh8HHCe9^ae>4}+*Z7jujW--B=ErgXVnZejLhJm7vJJG&gHJL<ZQ7o`DOX8Q`)2R37(ryDw0(mGGejF)tEH@pbt1D>?qVV&fz^>zBGyYAuGww?B=;T6!9}E%frSbo?W1EW7^VZLdM!iW^LZVf1}w&2r4Kh6)GlSFkC{~<e!jTaxwuryGgz`eBx?Eo^i1I3@Z`5Z>DM}F?2!?3;fd^sL4YKd&4VluHvY2hhrR@wO?53zRaQ>EnO~pjvGP#YpK<b<F{M)dqs)we`M#(#xJsbK;&cr8xQZ1`QYtfkp}uE=Xey);CN&R6n(;wd)eoDCn}dZdnhz*<uun)A9NZ&jg(QZue;A%M7bp7ko$ZZOoWJp(BH(eYk=d&~bII%pdz5Z~*_71F4kQSa`dyEVhSfcn*tA;PWL&i<OUfafRRBt}!A!9>Nqdl!Gqjt!qmKE)L59*+)M`aBQ17}l8-=W%Dy#MX6R+FMMg7ykE{(al$kY?%S`1HUVNnew#bt|RoTMN-n5cWUDA(@0Xi&gEM+cHa4yaK01(DtA=YtgxW@jWG-Uzw=Atb=E02p3~dR}**bUI}#@=?El<-}4G*UbyEaA99`hT<^~M#)$Od)6l}E-%B;Zy$10K$qUF^@Ssb7+)K)Do1;P{J1HKPtP#tYtjMlegx(85-r;kF#Svrx%?nJkK9JM-lovabDWx%<beogO!QTJt(&_D7UwZ2qTf%o)bZ=3gBac~Bwm_68DR3|mLH#PM!8CQO1oRZ0~+%!ec`XlxG2(dUDa%mq}Au=eAg8*$DQ1~SDwWtuFmeCPu9)0)TwNv8C*GlG4<%o(S|jQ|7rp5qI7o4k!(+L%9R8FslWh5>AQCXVAz)jW3?8V4ID~PrfB$1*b$~SFhS*7S^CqFXL&pd|I6CIleGv^Rn{7k%Mn@C4fVcdPq-+e#!bLHEzlRt{HU80Mb)#(^^TD(OW^>cV8t_nRv|%o{`MxlelSGjox32cKwCpe5jn=G?578Oq=LGEx(VzumF{4#3l!}9#XWPBfO8>oddV2kVQ&_TvP?+~4d_*nWA<rirHZ+gSfyDJdCiY30wgs>PPPd=(wX^q-VnSsvtAPjvk43k;bwGXHw#oGNGY?Y-hjK&mdK$!+#CZzbjt;bV15Z8PRJ_^^iOM3qJS>C*i*~WZ|Mq`o@pRN>H9Odp`6MCF=PDcv@t1EoH4n;F_uX;*WZ5XW&F{-tQQX+Kd_<Af<I<hFx<LzK6DEV6q+*N;1qG}v#NR6`~KO-Y{o*Vin{Dh=Q9FJA&s224+Uojk%bF#tE&IA@Mw3uCq=zfThnIfm}dvqf<nwci=v@3stzZ~en<sYJKPf;Vk;ccEO5S4mY#gW?aPuDuXx4$byWc!<)aEweh4=vAZd<XzdNbdsiU$gCABg_9We$TDFpx>U<zj^@(e37(nWa38XMohj7o2{9Yj`jtkMm%smG4+VFha5h)DIAvIcshTSR(|v%M7tU5$nycR+XVLWsn2nO(}4XNF7xKnBQL04NeDRc)KzlYhC6TL;$bh;b_T6uD22x#I}P=Y6@;V13CV|C5l{_xy3r6tBp_&i*NbHmb8dK|tFJ`fQt?StiYGbenoCz8<%;jP!j7ZZs|z9)!5=DJn{N3lp!~;fTNnsMRe{`~VNG{#b-@#eXZ!AEg%EVGuV;BgH>_l_fKPlmTZkM`Q`iz**;a6~Gp<PQ1T3rdw(I&}kUMJ=Q_-%A{tkfLMl4!ejNUr|Jb@YYqxS!WvpMRNxyh6ONn_I`sR)<A_pvAwg+%H4}^Ulpg>%4<HI%55FDpQJixWnr8RX6*?B*<Nk~7@eGIc2U0$(ed404<XzydgqgHq%zg(xK{)PxAX`le{6ew!);ty}p~U2PXA*Y=2pC+VW-#j?;Xyciwl_Rj%&e_7MaDo03I@--B`5P0B8`K%j3Xv<+f;0Py{}7`q(;5Fwto)n&m2JR#!KayaS@9&-8;YbIz(T88TiGGYnrAA!ipJK<6I3Feb$U@Epl9QZYwT5aMAPHoV*|CY+CkO)*!e{8T+7fgXl2o*>$)<)NbhwZiC=Aly9YO9_kS_y>07mV|)ejt+8kza{VB|DZWyeL=nA*A*@nq45Im7W5^sqJ*^DlwgvdGCZFvv(2#fzL?Y4HSjyG5p%E99sf{Q0TY8GMQGMmML=swR=kR;+g9N(L_tW*@Dc!`TuVU1nLQ`OcixySNjhkG?V#v}2G8>8z2o-D~V6n<J=-Y7_SuSjs=366-F#}{Af7&w7QIYK4NYCV_R1y~o6{Lsz_;c%)hN`-9giEL<pmVQ_dxS_+lD+`0Dufc(cN~K&M1LexB{E(>$9O5+v=!p0X?u(v_47x%Z`2HPggvJjgvJg(e3Ix*$sbJp*CNzhE5u)y)e`t?{KZeOvXVK)&;dZzV5i7fFb+<J;8K79PmE$yDj6q_MGoo~>XJ_x&gvr={A`Fg>(E2<&vA1lhK0zrb29b<<5PhjtX4YCHo8i6r&PS-w0$u4%kd=6m3%(C&br!v@Rbl7j${kQIa<W9&-Q*!48JpH%fYJG8J6TZYyQ@?8GTC?yN0O9j~~sozc+AP#*ewj+EcK1S=UcobiRvk_QZnpailp^pN<iS62`p7$O)9EG_-1yyNl)U@2`tU(hX<WzS25120NxV$Q>838EGyg#r-Egqv#6brPlB$Febae>KDX7RFxh6xZ0wrK&xOqy7{H-0E{g=GfWeMNOY8!8(d@M1@}RbpmL9Ccw-%ZH_S+r<kugHS{c^J1~dr9wl%gm{w2s6LciB|Z-NcjykW`FykQozG+Q&-TJGSPc#2FvLYJKXs|1NlS|%Ra6dW-|MJ?mC$7-PQ(8`%-)KJfL=wxkGB7-f7_nTIfmm%WA&W;QX>q3L;w!^!1>Nhh7IibTNLma};mg@ac|0%n^GNS1MfzjVayR`Dl@|)tHOfo@_qCc^a#fHLMzPK9q1F>PQLLh&=14|D-7_5F4(HaK%3UCr4j-tkUmd=(|7G%+%8Y_H`MYA=>P&zC`l6ZJ{w;la8q->FOjb|z2W9%Z4v$6IXFmUs#dR`#Yf5V<-P|OdzSaA^pq;A^Hbz=ClF-RPV<HcbdIe8wTXTDwtVAZ>$lo^CTwstlDX>zqPp-kr;eSQQb2dXi1hOY^Kz>4sEyTpIB^j59|Zdj!5hzg4b_rwZ1xr@s|@&HiQ)jMZNWWFkK*o1iQACn||8oZB>TtEncbagg;7TsI?y$=a7@@Pw|5$pcV<@!NDCv#2U%X+6!1IX7Q@aeyDm1#Kpyn`ijdxV-h4Y()<4L}HSx>w#&KpDJ#h&cC3e%rkUUpRFF<b?gOycER3+7*FXn(Newd6EShW(1Hxeb=Jbmr&sa6e+VyZr6{f8c`BXQ7$q0wq@BLto|Lj5rCoY5<v}G`yDB-1hc*Wy2utxS)Rj|v&_1Pl(G!Fmr>W(NZLg}QO*SO-G&cQTdfBv&4BasU(IcaGOCbkc+HFY!#Gd7&g+9=zmSs#H?dtbstC1XlWuTDx9W4C>aLWjN6J)itW~YgQ@?l&wG~LQwOE*`V5pmO_f&2AzWQ2j9p1p$*aa{Y!!UU<BehSvtySXzpOjJZS`z8fw|Ufd4B5iXw~7Q))W9BwUEP=_xWK$1@nCoFh6S;?5U3wX{qA&N_4>$|-I5)wr;K4EE>84^VFMk0y2z1KwHk24{-5HT4pN8(1^5?=Y*ZV1rRrS0IlL)7id47%W~72MmN4(3h#6XxH{{tHXu9ea%Z;^!%66zX;~Od4om>I>kBuBh{5SXqwVwR$7yl3;OVOS60{kS>OL_qkQ`;23SL0o6H67Y*DVWqB4r*UbSN~mm)!J9(j`0;1@1H8^Ac3V*<#DNEl*8qGh#gQ>#+A&`72~AttJ9A{uOxK?L1`q&YX{-?9B_=_aM3L8%tFSJ_;AzMD+m3+@Zx8}U}BQRLkG!5v<8Bc?{HLhAh4`PHs{ga<_6tyITJ(urnT^%=rA5UOv1}zC2~fDCDFwi?y-mtJ=q9Kv*AnjD{;fhhZ_io5jXUwMX}MPDQw$b@hoyR&s>w5>TgADzKL(tB`+0Nfcvm;QW$#W#2QPu<C1&{&4iWtGxf(r(^L6K*bmkA%oinkH#j^GlB|~4r?O`YA-bayyuwi8B+vPPTG1XWadZ=}$k2V`FppijPC?SKEwJ1jsYc~3&tDRQFEw6}<ul}&_2_>6@b7&XIK!okrd|BsB7+Qr6TI{YC3Fj$hR*0>F!!i!C=v+^x`+cq^m1k>Vk%;_>LDF$f;*M-pA*cLutQVwNTih?Y)huu-mWDui78?E4hY7GC`h49>5n0c{l^?-)h;Ioy}I-k;#OK>K}?u<ux0f)fL61Dt!1m+--5)ymX!Kvb*i8B>&ntlewwi=3G$?8IC3i>rL2v^^$(94M|FsPCGYY<%o}~0vA44r+<;#2ufAd6L~C^@ud#72>>VOmPt-nA4j(Bg5q_~FX22otE^0k-RvrC^ZxDE=Ra-L40FGHg7=q~0iB6iMrU9;7ki9l$m*oJ^^lylw>*e!wCF9lGI$S&!6Z~GgN6SyBVPi{o7$Cmg3MJQ3cm@uEsdV15rp~+kU>m^V$6H6zyX1AO#;-wNc^1IL0IRt%AVhGnmjlxhi}z7edKQu~_V2xuau2TKA|(30KUn;EQJ+hama3NOB@Dv0`c)7$P1Kl)PIngeSl&Z%gSMd#KsqPx0)_<!LRXQh-F#`GN$*|Zu|R&yBhc3&T~=5o65fERA!(&R-)I*iJ#n9QHOqY*v87MJTHjw9^^c0~>YJIbzASa?%z0WX%OuE1T~a7UfXk`2)dwl}AqDmNWXn1z^3(xIr`46j2k883j=h&;_>TEhzcSeB5+6G!vR1i|9SQo*;;+Jg*+h?(Ue_R{Bjz4nHr}`No}8IOjP`Ej2%QKgV}#iMtSV{HeN4_h^goa~l@~ib!VxeMG7QI%Vyg?9C41SxKw!78Rc!o|>Q6vltv+a&*I1n)>Z-<9WKwcS|7MdD$%d6Bnp1k&Jw)Tp;|r~E;96~CW%})R?BP*E@^S$P-u{yk-m+r<1=mN(#<kg$RvovXCrr}-AqmVZR573`2a}654W<l0AYD#tfG6iX8~`6}l#8V~^k*!*8NwKwt!R_ou;pWV-;6Kru-y(v7}S@|Mb#s*OZMuI%Sl(Z!>jQ{HGl-r;?X?XqK<zv<~#0`E(R?86m;B4@{RQF$YssnfFF+3qBA~t5{#fW6}Uy_6i2OiUV>H%s-O|Wi4TD<Cx<qUtQqYsg%P!XnAB0_V$JerS(&A^B?Mfz;Btyl^;Pnm_7pIdXYA#=>(5pWq81OLkZR{rfrUjLh&l>o1));zAGlHxPnR5FvymEzKJ<7!o2j7$Eb;?t;+CYKE@{dpK)bMvGMZ2le=<j}l%|pv@8Rj}w@_l!5|=XUA_+7xw?!+ZYss*)xcNICEpx96i7}d!UFIk*YLadUbrgNwQ7qbB9M0j@K-@udH09l@#(T%Y@#gxCm%f;5?Lm_J@?dB=Zdv1Obe6_lTbz1Vwu<K%A>_fSbsj}9(5FQ7i9YBhzqZq~CU#hIt%c-`+`Y{Y$46z5L=djR=z5~aVoCcqrs$8M>#XDVOrk|#m9h9{B2>JP!8Bd*9#Yo%m@JwiEJI(A09vMZMa1^mD?|5;Gd$?<IRjP;Sbbwl$44$Ej3}NMGd5U`p48>za6`psxm`koc0#YYqKX(L3Q`h-9}q`c*685A^QK4e4v;yHwefez2!;C-+^VESbj*HktK>uAcZ(mcW81QfqZ0O5f$H$(^C4HbO058Sl;1UFapfC_!qZmBxHxoilGs@&4IGL)+;9wZ4$bh*WN8|XWaQ?O?gA`<55UuvS}z?$n|{5~GOIn>c#M#?1jj!EZ^B&_MqJCne`QX^4~tEfX{`79XEJ3f@C<+3JaJ;tXhG~Ab>Rf!0>Cm;cQEQRJi4WE#(1{Y#krWb3`)yZ*BT)>z#A7DNY&Q)o^DFl+OFP}^o>xIy`M+YF_-wVSq{0xXs`PhlHJ%U9(caww=B%y<edcTYNSDDj3ukt%aC$aHm%-c!KcicT40GlCRbla@%`boV%KsShn^~YvhL+QMTguhptZ(S69Un#Wd_HvByQ=Eq|+prH;R*_5JG$S$sU+sGJaCDi@_{3{dzzksIZ2>#yq7-pS5pJn8Sbp{a6IvT>`BkP$FJtgij?d99&xPnFc2{OAvw3Ll#?b!{y)eri|hp)NUn;g^8%Hd9pBe3rL`P0t#fexU#^E!v}?rM7EAxATME?o8bA9(~RJz!b{h6=O9$6fEqrIAQv%YS{R^(v@M7e^GL;yLna2am7|dZ_@QL6cCGuApF>S)<?SuduvGN#4KXJNs^x;E-DAkOTn^b)^i!qwR&}UK_8Daq+t*3GQVhR`U^$r}R({iNYJSOnkReQ%Sl0*XU8ve67xRk2N9akzG?dqpt3)f49x*&V(#TFGp^Bc3us4L@IRI+6HmKS4v739n#lJAi##Br=QNOU5z+@T<75G!rLbFAJB99?!LHU~E6w2eEA#sGdM|y52;1@)si0lyu?g>fLf$Tr*8j1)XEF<8ZLI_&|9)#OKzs*U-A)%!k)2rfwS;ut3aG?CoMm1GU(RKN?3mK5JibnP9e55Q3K_@TeHa0&iG#&+2XM#@_Uts%$2^f2D@6rXgX1G_uI}i}MGd?g?Wr^+aQ3>O>XNUd&s1aT-jS_@EZP$E!r^LOk3E<~{7SJZUpPe*{pBEItg+e$?AgrPvR9xZ<UV{Ja#n!e^)~M!n9?#6KIjUBB_Ee|hK{GGwZLJ-A2Bt|=oP}BoaH%)<J1cw~AwWAlH<0+;e8x_BV$_;xwo?xC{X8{y%!5<rTNsGuPO34vz(lNQ57BSxB*q5uLN1Y$M$n8TAD~K5PuD`Kzi$L~&PdbX3ac!^cN8SartG<^O!|Ky>wp?`a|d?_LdwOY0?X&klOa|<xsT>F!XvpRa@NlXS8!>6ZZI*VPUr<Svw*{i_l$m(q2-Wb^nXja@&(8KV!X@`vo<=!QCFZ%>Q#L|>d;G^M|9kYrSOtC&Q#2}{!q_~TCV3S!nMp_R`*{Tcs7+zXfli0P2f1-X8IO<a__Q`J%t=~$v+B_Na;LE(603isZB9sp4zK$0-SDlE#hg7ud<R56of=F>|5>vAtW+N6as!k2_OpGE*62`sTYJxy6z5Qh{4cZAN9(jvQA7K*q_58Q3*J|Z3zVhMx;Y=fL@FYYS1S^+@=8L!%hZpQ?gjMC27gQxa4O|W)gsaQ6tTUd<g`r_KsWV<-%4$Dq^n9aZ)Wu7RNg%D)Co=(Ux;2JR}UZ%}%s{9|_px8Ya>iVV;}v^T-k(A>av^*LZTR2b^H1BmX&mB8PafkAz#C&=w{A(KN81-*&~#ebPf=531+`;tk<{OU5En5gDa76k}r08a8xi$(lxptZd}|PWik})lbCZ=L)!rg&MF2pQNyjnED(f7^L6WZVEURuqx5cNY#KT`7}!Emp);aGYl{aV<HUPENp<vWcw5M;~)o!ShRmqhmCODX)j=+%0oJVi~V4ZGFTm~q@N57lS>&^MutW|RRK+`>~I|`rNyDGGA)`zkyMu{0Ch{x!h{5F5(zvLpYp6If^tQxVsnYis|>h9Y(LVxGQH$<6Z8HRMNQLd+ADFkT0BA=KZGqDF`RGamGX0-#f5TNu7|<7NSni4-6tuhswh@KlsckFrC_Hf82CPcp9Lc}KORT+CZ=~o3!3(OVZ+IWVF~k6cASX|X9A=zkMSnMXjiDa&5#tJ^n5~NN4g+k?ltzth#ko$X*Pz`&xeFmwa!u|$?^%9LkL(0VKM5giY8B@F2M3<;Vu?GXoU~~eJ{HY=e$91O?_8KKdjylj8zy1QQE6abL*c9LWTow29USY&rA{nX}7?`kON19pXlfGF9uJtbmdK30=AD`7rN-C<XCy6S;!}jROh}38?V-JigniV#jv6EZ?@WuXg*ei5qTVU2oHcKaKv4cE}@4N>Sn2>gW3`(RN#b&ol7<i-oaZhn#B{H=Uy;-_kFag2LCg-Mq2_KJrv;0mw1LP-@;CM(D7u1zv3)T2^#g9ln<UU179$EB*N~#<RGDW#DJkn=U~ztCk8?gs!-M?@xdTtB-}2Ed1~AqY91P7n(RG`uZkUO)wnQrG!m!J_c3Stp7VJlN(}F+1h+(WaXhc7Uhc+rFb@TAM_6d71}$yzO2$SEJzTu}=l|a#RnCeJRwE5oNDq{=)rbKHOo67A{mom2`Rba^&*n^CYXJdyjg;=(O1jTozs<ww%C_Hz$Ro4CF1SDwo!GWcM-euGS;#P|_j*>BfTQ{QRQ9BhugAm<nSjBfXK)!)4;dVO?1-qT<Ffje6}$hq$p2Y-_l<$5HJ-Sh8JG0jHiz#o-u@XMp<_g3sVx8QoBPD~FK6t~T!MU9>GuE#HYhBq^3D4Ps|0{AYwH%{(Y>^WaC@{Xs*2MX$|WeAZEp;;hdp{y`fnA6LK1d0fjZ`}kU)jaDwr}!B4Y-$8Em^WVwd^j=U(j?tT%gD94IgedrsySCwp0<Hw%0Rc<S_p-LMX!m=Wrb$9LRYAM`d^z_zG$s}%pr=eaNLHB|4vlFDVi&%7ZDL2!QMzpt|(b?tWjZDLX^H;J}LHyCx3suM>PYDzw9UPLJW!dXBb-!n%I9WJV*Df+ZG8_8&liM~SXCXI|U+;UP^1PaG?&x?5+d%5DY@PL2v>B9iQ2&n~QQzT50^6$O74F$fr`U3UyXM>h+ne)8RwUCU;c%`LwL^MgJMM`C={ytmh)N)&sC<e1fYwcKZjnD3-u4BG%L%Vc-x=KkIB6Q#)!JvaC+XyJm=FTI~7veNQTTV--<aO?yZMc0&2;ZmA(ls;Nq{;^Cr#mBVPw`aPC9Jld6~p4`Zrq0Rpr4yW!4N1FFV~L}a(d?W+W{MB?`AoeIfAhXIXTRy8WF-%j#4UukwgWy4bk1U{9UE0)8BZ=w642xP8@C;`7qtdJ%ArF5e%XkDfceTt-q@dkV)1;0~!Fvnq@TaSDds2=0k7uQ4F*%48-GGwB*J=Wp_tj;Ecc<fwp*UpU8EfbrJ(4jl}j|uTzd{0?wO`f6|l1czV^aI9L`wWy=bL_Yd7cmYg9b3Nw*^L}>e&W~RHqnQCGuR^Lr&_Qn$Q&p1UU&xEd_Uj5pXyrVZTH+qv~s}91?@M?HAO9sxd!3VikDA8b;*;N0l4b+JCQ+Cw|p<{s|2>UKO|JF=q5f#TGv9&%mWHwU@ENa7J867iY&4ho%^tMae>QB3DV#{n6uv5;Ny%)52_Dw8MuRaN89^e`4oC}5Q1~sk|m3{$UWKEi(ETRKBY*9e{rCc8ayd%>V6hn*wzQ1lP*^U#L1g00*HHd|y_Ja3K`gnfI%C3xXuz_bAl*j6n;&pkI?~$u9y~%BRhIGEN$TD0hz<|NUl#n#s2I0ydE|*l{jMO(qC%;tUoMz4U_h5#)lH%{sNFhanA~SHE?Qan?y0!Ai(PqZ^<Fe0ht?TmbHDP{1sT|CCg}lM8!$6vkiAu=XAO$fNxJUIshezxK*Og<4Dn`c>r2qIuLnybDrSf0EI5J-?5rr_ygkP8CY8{jsfmaTwUDOi^4%QuMp_7ubszsf45*L*p7r;CNcKH-bx1qdh0bJMtnp6Z4LD15w0{~z8pwhg6tFkg?;KIpan7PqF01+4|Vt6JR;K<lI4B8(uiW(N)_`2*ZrIb=8B_x->_5QWO3$BV8tO5W51p)Q|ILGD0AXG4VT&>7SH{|b!_mVmpQHt-)qYo-U*5J-O`oAnvSWcrlL7qfC9C9;=NBWxk!7_QC2a>VKsyr(!R(B%u6Z8-2qw7`VRDzT8X9sbgx%tDoWIHG(CM_{B)lJ67VbS)iIhe-Tr@jBopG6ZXaJ88tvXz+|Za?I17qm*N0|ltGI_B(BKpPf^+)lS166apGsa0JixDmEIkSlRzCFGg|Wb$xRZqV<@b8>L*^ruRdQIx|oVo#z3Y=9wYv$P#5RAq<iI5<#Stl|iziJP)b{jv)ssY6K$ZIxhkE+j=fEm<TS2cSt*H7%80_2iTx_xZR&QbfeVVajdHzKl=##b|cK>?S`Kv$jx+Dr_2HfBLhvrfoV_7|yIxOIfQNsX?N<b!`6i%49PW6qp^4+XfAf*xUZPZ?MU{u+Y-R1B2}Qa;=y^X<!^2prE1kcXOMueV@?zcH(?IW45pP`M%RH(X#$(BHU@bw!W~qQ32w*|4aC}=vRlD%ziFnZZc%i<Lbm)(`aZROYBa$;;QS0b+Fon88SQjmA#))$|TJ9^2O*5KfgaPoBn8YOhyee-7geoz+%4a({V@Hv}<w9b((aA>bBM%c5E_sEXHmDwmy$Pi)wPsV;$!zvfe0@D($AlbKm|IWe+4|fhp7Z5hA*@K1d~5Q8>Hxk74Csu+=3O=h+$SIKKI_m{yrn8d;sNJM;XB?d|G+o!@D&bOOx#$Lsy|D~(>ClhST|V=X&ZryXo3Z1q?k+-etNpLE4io0oq1?~O&gReU>?mCD8I!@&69_yf*oFU7y1s~CJ%&sxuQo-nw{Iic+H%Y?AedtH20#mES(PcU?RTxs8n*Z<mc+gf2QDjAOzT<XmkVkhJG-sYueh*VoU=giZq{W(+k&@8UE>uj~nfYmyQ9UWg!C)f69xD%^;v#r<v;zA@PEdfd(S1dhAsuZ45r9YLx@6*y|29whENt>(^=uer44DBJtEmrtkN;e3ytZewA-`B-jsd#Pg$W7VY$%G0g4nZyq!%`SeFBL0P5aKNmY_(D?6;ySf?`_|}h<nX8|GV4vI{n%onP3+|C{t&TCy@3*EHHW~Pz8eBD&TuZ1R<Dk9}XZFi#W5HX!G%Kt#-+hl2ey7=jlM1gus$YwG<>^Wp<$A%7w)eS0IFw@KnGgr7{X3;35iB`apG738eIbsEXp)D1iV1kd#7K$wlPTRvPvz{*>9AW9+0D$Is6QH9sAo3_#!j#jCTs|6k?j*}Z0G`gNrghRrfr7d*Y_7sPRZMx^J&et5US1D@!XmK-2ar=iUq-%P*a$e%xH0+pPo#5xy^00M&`01y%ihGfF2P$-i!5JqHu1VKqv43WepK`W?*h{ix-hyo=700IC400019T4|Bln-~S1_H1}W_#3ef-uK9y$N>|#qM*+VJb|`~0{SJ>HoLiui)u8CZ3%&`!}h!fk(Cw2uA*4Mn%yTaAZ}u1cxRGfQ?c*ScH}yXAp9U^0|&+OG274#3YT&Ph*b#vqUpY_znH<LmYuZV=8+3ZGy*{uAkWvhJ$xRHn9w#Z8{&vhT^PNQivTiS(u`%K96Fe&!i)=Cpd_+EED&kCveSQU1~_-vI}WloA%Kv&LMUJ-fyh42+huZGiVPf?{llv!xg#)g6U*=`=}xszB1i9qS-kAcI@2VE9G>tL<lj)FR9K_s)A<9b>wpHhh^=(``)Vv)EZLbo0`?|}s0vkr@X8&ve7R-s;Df=-ybno`Jofe=#xWh=IPBX+GsI#r*N-HX6gsQP9af4`R2bm*FUqD7fif{Pu?;9?>%&3v%Jd3jsT1aR^AUBOdV1IKXmM`FgPr!EC~-jYBl+%FSXZyInXVHgT7>H4F6vfWe6mQ?IzSm<pnw@&EN50>FEi(~1eAb-a96<&unYH4GZJ|rs5zU?Fv693g#^0VS|#JSS~{L9OsGSTi8vsJhri$<<u`fVJPfHou8X0ZnuF>p80MywFyTUc{oV3z@ZS?MRWjP5>s_JYPyms!81cBdsoO&7P->gnb|k>OZKh-022!??JZNGeh-O0h)Hwm}TI@4f$2p!FBowMFm4fqCMUP_flqubJl^?*%c=#0Bdc?Z=Wa-e&7X`4n+tPpuD%VgT2Cb(n?2~=60=lwiRrX2vr}0XXYnVLQJybV=s->;ok_p#fk(2<Fphfh)&2(1%2qvI{ii8Ua0Q2Lee^`P>_|&|AhpU6-U$N~DrnpJ{Mwz;pAMnsrPffx&S?942s#PF|rPcW1eCBrK$O6rvufvyRK*>L`f_UHFqOzr}j+V4gmkCCDFtLFy0^aG)T)@fSzGjfBd|%9b7@eVA%Fe5(4%aRYow&Qx2t<D0#mn52!LYxBoSk^Y?B^CfRVJ-2>Yh^55zwcpH~}9Z3R_%-YmMP&@DR}GPKNJpg&lH0RYW+4h^XPlI-vkY^Wc}+<o{CA%~P%)%rlGRfo0D?OpoQzUiJ?2y&Hs%?9J9w1$dNV^OQY0YAnrB{wfj9)sL2_lK5pYWzdW)AAg^rWa$c81HK_1=g9?V!&f7DR66iy1~;!ER>~KdapQiE&x47yS|Z>ift}+n5n#Rg@LB#2yU*$wILDLe?y~{j>Ml!pKX|^}YJ10s8xIaK;=sPV*}57tlV`x_SCK&D|8@4vi9yZ^647KJ+h&0*KntGnK*=?8NQ4#|`I^O5O!%BJHZpBTLVDd2mui$-h-a`iq4By_{9<kM*y9a7Isu(t6de@78GveDkG9Vix4Ckw=C@DN#ZmZuBd)l<p(cV`U}T2N3!+5x4)BZgJ9_a7?AjSbUV%M+HWxRL4#p&YhLPD3?SGy2T`y+547~_qd`^JXykgg$5aw{sr_v-bnUAs4(|bE?<Y*=N;F}O8wCu)^yO9Hm2=&#hQ2<IDWyhePstVv%>Q`SIMul8uT=(3t7Bks8R|jk8kDW7Yvx<DIJ;|b2OmHrt8>OOMKL<eIDKtGq?=Wo<AeKmp4!xxja#PWvPB{>9su@vDiS&=V$rb17gKb!6{Fw|DhuyVs=F?472O35dX^n4_so_M=IRG@539mP{FQ<E^{5FxhbUj$F5ZYyhO2s98hk`LSo4qeCa$zmI>;=Sji*`7^pRnMJYcf`Ywf!5{Q(i)PplN>5_3&A|lR}AiF7zGuweY~)2&TCs!5FoE8|jiZG2_olN^LS<5w++m=*^i-6%7XC$nwVd?2#A@Fi}ZRmV$9FDB9xhq2*hug+I`btFy^-QOdbxl}i}d%o-D{G24)iLx11n6zd@#<gh&<h>}qkic|%*;Y7eMBs^gJV<gH+fI$N$>5RgQ1!(m8VzVk3@@TRK=n*b3Vmnmx(vfT6*#c!W3jdywDZkSRF@uC=Mpm&9aS!g{8egva63N=b!j~nr!rfYl!<%E(z=PMUJAstPZSGLO77)TFAO~o$aDAA7lfjKK(Z_4rIw=o@V&ZxI1fYb9V2Gj?VMq#kw!94gI-P-_k}7Q9WCOx#tg$lhS%DJ}2XS*dYR-?lKLWIp!X1>~9|t`aBSMnAFfgQy*S|Kf*QYQdfl;=P8u_1UTqBf>Of0M<jueGG0M|Oxy{TfyzY;l-w2OxiC&ro>F8Os#A-TfiuekU^)0-`HZFI?l+hIsD7P&kKn;CU*7$jBIQSQl!hzX`~8NjPyqYG-W2MF3_j&?w_L%lv{@HBv43%%L8tQakRIz}pM>R#!G`@1FiYgpYFO9)E$*g+lYc1W7DAi>dHJp^l%A}}4s;Y?)(!8o*ClDM$Hkm-Z1ZFPO2zGZ)}Dbb*OQyNI<FcG{-MK4@gniR<LE}VTx;R_^0bbc@@Ft$LX?E4HvF#e!UPhscz7)X6KsqOY*9861Y+WJG+oSnH~ge%T3Jmi8{FI@-|z$3Sa5u`!2d^lg}M0CI)IJy1j<;(mt7!U#)79Jar+hN>v+>^%UXc-L7yI3?dU@B$1FM&cOYzM5kB2qu@9hQy&fVI+haS2M|e@AX35i@^vkN~pVRRyls1>T?f8T4-$Fb=vQr;2t9m~e#<+!6EQ*kM?Juh;j*Z0pWLy7vg(PkhtiIYMl73h<J4^y8uWAjTagAi8ATiL(IaITHP$%kt{_1B4ceU2vKU5qhwF#HQGEzuz$g*?e#%iNwHnTCgBt&N-2gEgkkDtnG~@wL!OHc#b7!2qp-YS5d;R92N=Q^9Hg!(45Pi8lWHLW1wa>4gZnmf}cT~&A|5N=E|-a$DWO>{ml(%qG70b7VqcmaN}GmRj;gDpGNjp@mM&VlXc|yN&eFGn~J2HXENZ9pbg0Ec0N&1TxQkRoEIu3o$TuQfqd}H65ISeaz^Bq)2i<inQLlD(968({6{(rsK8w44dDbT!xd6$I>LaQOn&n|GV=P@#+X7hTvBrsO=jrU21PT0uII9*2&x#20v6aE-i?&kZflW40-R}ybe<0}xK$l~6?0EJF#I#a*47>dXMkWiVwwNs1pr7%vlfE%@@`b3yg3WfXyvXYd^l}vt?w}JZv+#Z^pw%Wz246r7(XcMq*A6NOfTSr_hbs_`W6W@QOgg)1qmGvyg(xZ;DNnr^{Z%iV?IOB6;C~o3GNuipq-TH$JCsx*u}i9X7dnzYaRU7`fcEXH`%$<4?=+y<kvF=oPlH4?sPpVEZ0$u)k$jXap`lssljG78MualWIQ-Pmy1FNz9cPH!bitaV@-2zxJwsmM;<DJ*O;1DlE;AcVa0^EP-LIh3c;leUdc8@J;MQvy5_P2x<u=1RBSsizrz!4dlqAM8w*PW(#(4rrzv3Rxvh1}LrS?lX2!y-G<vn{kxhV$`MEOc#zQt;5p->;4?G2>+!Y_*qv$QR($Im7g*R4^tiOKQVKgaHTrNgpHv#IKfP)35*~^+13!lkST;oF?Sc{P>L?~;DitS)_XeIN1E4D_EinyfaR<Q^-tHKoMdZjIrhG`~QdRTEnk!dV6);Hro0qJ2jWg2E*tw4DdpuAB|X|GNwYm_otMJf{RXq<==Q)0ar{ZRq2*bqc6R><>r$jn@T$1WxKzVAb?MFw%(*<+A(H=gcfpv7H-sD~`b1%77~SSVoM|Jd%z6@s<p13|Q}L6Dw=5PagNeDCBPWvi)MBOGDG@OGH-X`(Bg1smhZ_&oT9f$a4<=Ush_67R!umA7r#ob?yZDEkCMN97DU!oH5N0b4b&YA1VyqX(uqmxX#J0M&R2aGR`B;l&W-F+4DJ(xnJr+byXBVpjSsASQFaUo|$W-fr7rQxPRLoK^Eg$S4ZA--+~008Lx=6=pqiZ5E|b85BDbUxeV0U$W!+kL0_d8SvV^Y>|qFtW{KF^vLg%pAuPOE?muqQI_(f+``tfgSuDq|MWb}X)}pzhAr&^*G-)W2-4W?lA(ieM0=4Raj5o!?{$biLmUunm&(ME|7M9Fg%RVmI!@gN-rH2;0lBLgp-B{jdNoOO)PdeXRRFVvTBWB6mM%s?3xr%7rHf4o^YDVbmiOJEk8{0t8e2u>7ty&=T_{7y7$`IvLrA7O4EB)k@8m!fF%Ym-z>ShRu{>LA?!K3F(A&2OHv%1h6@4hoA`B1aN-aVgwrlx!r=>IPEN&X-gRsLoSgQ441S0t1R9+(Oxz5-PE;E~rg5y4~w_7Mghar|>?r`dZ-wM0=zXITzikm>K15FiMN=|ztuI5<yyxJA~I>atA@K)=%)Sm%c=ZH{rW-&j;uq3t|gMNhAqKFp4>eSCE*F|#kNZp9uEz`d#<G6a?1*c;3AV_9sEjU$+q6|x}165^k5?g#f`+G=BX?E$2ig-d8S5t<{;>Pvenal$Jb8?~I=VBt|@xAa*0dPmFyta<|Yq7S!n>K#+fK;n|&mM;^8RR5(vY3>f2N+Q=$TM?yyqJP7NN@Zkxz5PFwI(R?v-id(CiZ!Q8~}AmOQ_=CpXER=&cN(5f#ShJ$T6%?0y${~SaoY2mTL(6u}`=ZpNmt>HZ`!3b%&!%X<3l6#IYqeg(OUEGl7tptd7rvZ!s&0Z&9ytWAZr^yF7Q2!$PsCA0FaC?r9DSsUg^vWy-337;Rh$%HAOWt20&uM9$5df-^vuL0vQ4MEa^>qDKz}F5d^en#i20J0tqQm$=+$ul6qOlv@XElp_o2VwUZtbhOM-Ny@!@2ncYeP?aa-R<KQDqx>4A6#WXD%Rwa*h#VYW1}uVwthLxpPq{R7%sMnlTA0j!Zd=o>J6G3n@(921e&!hzcv(W|fIDJ~U_?;dkg;h?e0X|W6#gJz<0f&5qXom|?%8vqifqkJYatVt)<Z8(MG_fx(abIoe`&EHX-3-UJE|3^!n2uF3urLKUkCmd6z7Ss&)8}SxpvV0rU^t}!p;qhKNgj*;?&#atE|M9YXk?CLq2#>n&attjg<#jB9b5l+M|npBA%r<d=z;$1IO+cxC<NA31{&v7bZI{>IM#>`f{&99;fDL6;D?-YA!MED_coijFBo5to+T?vtUrSkkzi+{72agAxh_{I$E;v4+__hP>T>%=auB1NWz&LI8{tok3w{DDY6?&ZFZ$t=Fzz1e1sVv?gA&x_Mi=A9L6VLntA13w)oJDDPv&o<(Fv@a7AnL5wH-(CwxsyGQSNqHbI7d=5U*)?uupcmEdhkuU)7sr?|O?BNWwg9VX-T6k06Oq{0*WXzWj@Rntu*Ojhd@sfBdiu^*2%0o(h)OLhxA4lO>%kO@jXd_pT2Ovg-;^k`ZPhmvopa?}7)6x!U>RYZAaeGHR{<0UoZc_rE6e9A+qnkE+yF$<-xXuP2*SIAYme~a_*-ETr26dqw6b^Ho(WkN>vBtDrts;iJ&fOm<O6sFpZq2Y*drXZtdY!`Kna|aicGvE4mBw*T+cPZ+&i>heyE7vJmsMO7}k`o-ZisO_E0vd*Hho#|Z)5N6{R&*g%;!D}+`pC#ZI+C#2KF$7bdDJje#6jf@tJXU}izX!Gp`fc%ti7brfA0A#h`u*+A9k`&R>)t^0e;%wdY`Ej{fbo>F3g3uR!u_oC6laE4-*N}du=|G0G^^0fjqO&fFR=1up}O1ag5zKcnDBC3y)b&gTXQs_G-<TZsokE#WkXe9sl;lZ^Jch9;wHK!b=y9z{Zzj2G<3{!e4Dgh{eKr5A{=pj)YQ~Z6oA*cjCp+Cj%3hAM;bn9K-)>#R#)^9Tl{gpn3H^@^BTd+&A}Ctgg!W)Nyc3zIa1n1U{BvDLY&1<`Rrna^+t@08~)5ivWSCEE+jLZpx1^qX^S_Qqs~!iWaSErog~`2KEVG-$^r6`fsrY3bgx)KVmSvb^K;q0wHItd(RQq)#rlwQ(ClxEo0t8jfGmNn6kmGfLl8{3a9ZEYOrcZ&2g9S5i{qD!1+5K*eN{`5coG~%MbIO8Rh)0%e$iXg5>_68zN(+C>=ujJ+lhlFT71%H{aJO*gyTDwa~=G_V7!~nN39-8|G0D%Rsy!6IuN3A8EncaV?#<Z>f{C6xYC4rRpr1(3d%j5w$`aNb98-2$X>zZ@8>kt`b*0VG8$Xx_&a=HAUh1wHScD{g4BcNJjkRxD{V#S(G^fvsnU8K73M~*Rq0*zckezfk-TkP_`TmQ<>?TxhK4Kxp6f(-qZ*au%>%?_QuTQwmn)qHVvA8D8siUTm-U_bz2RK>0PKj=bi3shI2w`aoN_0R%@GpWWZ!JJ%ZRyxXoncKo2%OT?t&78PNYyDPxGpgw%y|wH8Y*^#Yy8{7+4Ck*S5kJ*k@o!z>ej8zS3Cqo%a{e)4)$)v<WuM$Wp~G$%s6@I3XKMcA>i!YbtXdq;7ak-(l=zzBpf8!44XdDqI<B#8@QYzlT|$Lq|>>6@N%q((vD1atvOowH1?WdSR?5tGEsqTKwqp&!D`1&vstcCD~aaIk_j`rCk|1=Dc8RxW9~_QsWA+NyDz4-<<<VHFcwP-PKKaDj*;Wxb*xI6nB|N~s7D9KxLPp~516TWHcG=0n^O8VHr8=-bc+tY&gP;T=(PG;ivhQhX?SPryHq=)u>;23FXzV)CuV4U80n_sNvs_$qGQaamQ2YCg{!O?>THb1q!@Nz`{4(#W<pcUoA$if5WBU4M(m8FLzL@sL<?l;;%E-n77W1kTf~GLU0_q-(@Mee=H{8?+(fn9S`b(io?0f-^6c>za;j0@wp{SSl=dX=kk<^MLDSyk&ks9=%MZ%~eXNvI^+8l8ZEQi%i$A#XdWsN~|&(uw60Zr~&PkNlN7J69vPH6*2&z^DaF$jo$!M3w}#zCb2d4_VZgrGy@22MBN8bm%1Pp@k-XjFB5?K6Mgr=E}uzuO_|O!w5=4YL7I_KJ%~E29wEInPU80pWhD+DIg;)OZ7g8EYRoTZ_E$fH35m(_3-a7`4Jp(f25)+ZYeXtQ_6oQ3%|a;1-I|c>I$^~d5Kdmh3d)l!w$6?024&KPm6WLQandw6hN54>9py|A`xW^{IrMD2Zmh}1n8Y(6aUIgpGt#iWk!%AMvRrcdTRJyN@8uI}LW?DXEBh2EFp$)lmTJLZBynaD;0lkTqD*x_HXRU$Dl4zNMp{$Bkx4LMzCdnm!ToRK41D4%g)nfvF+fa-7GmYI<^B3o?#Z+R9tOW45AYs6$L83h1y??(SvdjG-avTaEThsE@L+w1&k<YH=^5H0HepNc>@d;hupFa=tYFs33bw9OMMVW)Qc1eIJhOm}Vki`5|5Ry#s)4B{*7gS{F<ye@PFDjq*lDPX9e>80xceYf<dDWJBtW{?R#J;Tl$5<H)v+mXzZl9GA?DoeaK8(FMYf%O#jy58rS2FYzzANT-?tL>r~_<9;5Sxg{EMA)t7(4#Qcmmb1G$Y$F}G-mLL6X7&9pJg_HI)82sqfVNi9I^2Us&5&K-qR(|D5zjvR$jCvzAq&K#?n5W$irlFjx<c2w7YG+(_C_-j{?*k9gmMrheJ)vG4R;fvoha{l6hJa8A08q#rGgBUwA?6F#f!;e<GY|#qzQ~chD3_0(~YPp>Uu033{aQR&WnZp9HD<L7vptX<W#R9N(>!e+sV%GbHUO0|V?tT<=1nLqOFvV4KjFG7+72!dUuj2v`*0i;TTq#9E!dzShv%|1PNOkBdi!1%CgjqLXsGOsAOar(am%H&?!NL(evXlh((@IG-DHc1t7f7oBj0X978(B_J%c9yi|1v5=WGT!2qj<rD`=7L3Qj*=9XNMLy47#@&s@y!)nvaQ%pj+!Am(_kA{a^rcx@_L;a^Zp0EYMb^SX9ubhLJQ0Q1olCC|JW!wIe~dU-q4;7XKx&dJJAd1r~9_Q#xiWN!@9lOC>bhRkMgW5!E9IR^|mn6)0FJeiljSi1|2ej%bU<oa|S!a4AHF4jOxJdf3k4V^nyv?P9N8it}bfPqB10Yr;XP0{j8vo5eU_bQ!JEOHa^t`)Jo`;0?~C=Slr2<2pYzW=HZ;&6T&9Fy?QoDjm7fZj~#LBZ(c>Td86TX^GXOc7(ctv6ZEe&#dz$R(Nv{(zd0<0=R@7J4wv$Rn-X6g%}`N->Ac(XJlwDNU9YyK+*m~Jy!F$*4Qhf0ev;13-#O!gf5H6`rG4a{w5S*$aZE$`md0yRyJU*S{Q0q6%)fru5d*|jFE}%VVC^%0y>CSnf8Vjb(aN9Zrc2R!-LxPsv+FB;G0$K-mu-zIdq)lkV|FV9w6m1)<}i<#-+d`LQqbAp_{$c_8OABYx`W#=;pHgpXo;`vM{x+69&-896^Frs#-C^=Bi<57Ta^={L(9ge^XM<;0cVz5-9d@<89Z)W;D4=c!G9{?<>sU%;E2htYiw>x+Dp^(aZq|rm1|A{&moEvsJxGLNy60$-Qme%kV4}4K3p(DtX@c0s5#aIKc2vyeGCUrYGs*{HeZ&B?((TPKUuvdiiMwPo4^zc-~zV6xjar3;ZfXGSM_>ufem0ATKc;Sx?cGadKgI$dV43V}-Ks4mnVvZwlwA5(>XB6&9YqQ_&#cbG9~(F%d{PA#Fs0``#D*iuK7_w5hT>3YiZydPrXRDG5Uk^4f5@1*#{{o}|H*w>y-yxU<=7ySDL!22FmGCI)i=QDVYt;TWk;&p==35|dM|^cVBJ2pZyX1_(Hdmmx$*X=p-Rj6sP}%`;wNAveedHck~I(cIEbYnN?88h>zIt9&rNX2y#|54bnG6~F{7EAiG+p=pjP)TqRywsZ^y%JY4V|9uG4>UT+d%B!~yYRRi5fnCyeL67QyyNMgt9OX6JXkn{dY{qJ<WrH2&&R&z-<_a4djDn8zT<@EI2*|Ly0*Qmp$<eNXp=A7<f0iW2AC<aik=eYDfO;*q@$kzSPH^%(SkvR5zNF)cvGo9a%Sm61f^hSABFQWi2p_w1G|Wf{iKFNC;F&!8TbZckQ}<4+@}z8<@==PI`8PBIi(ai3MZ~|Re?>cqE|rHTV-CJPsA`gZ0&e*JnrH^RzwCJpUge<o+j$8D(qy(qL_WEs09-33>Bf>lfZ8h!(<!6K@Z<iL3SvwR$U8$t?@v)}R~{T5icf7k6r=)*y8F}MjE|wXgC)p$s9|dNCGIpIx+&DnV_vEO<!%?hFarphvMsx^m{Vn)gxbVyHH)0K()N-TwKGhR+oL|;+JG6OnM#`uw2Xf{<`hJgUlpN-EIjvTY&Dzeb-ZhcMH3rqB5{-8+BFwC9_WyclNBWeMi`4&P~1?YzyJoRAn1eD-&`|RALed9A;%-);x{MnrdA|;YM2q7bjjB#vd`JF^6U<Z0<-yexP_)f#ED;5l2-W5t-G^?mRHQ6u^JNH^r@u!-tYtja}!b#(2rXPxQ_}nA#>)^6a^dwg#w=BrTxfvIngxcRQ9DNK8HbKgEbf9CTYJ=AIJB_hq=2$8^ZQi8vQF5ommDLvkSaC>S?*!R7aCu+iKoUkGx*&@a{JBR9d`9l8QqMQ}e(3mW+_EWnRp8(3eyAJn4DIgcq}Nn-Rqrc{PhIbwy;FwOpR9NgmD9CM)#rq?yGU)q<N~g(L$#Q&S~uB=hfY)Syb@vj`6<SbD)AA$$rPMK3qB<$oo}hleLZ&81KQ$Dx8L4wQTf)(+4xB<tz{HYit<Pr?M(>h`z?Gn~j#c~HE3Mh+(y@Q%ray=d+)@C43hphGM0AfPUSdKrjzNaQjn{=R@;`s{)muTuU9^?m2GuL<D`A2=UqyZFFKstBa)zE>TZhj2~rO^#;nh+$t3aQ3x@nu$N23Kk0QQ?_;CYx&u0@N>6P4vdhb^Rb>KueNI9&vpq(xHHyI^hHg7!KS@)<K<u^9E>~IW+&+#i{9>~YU3m?Tlj(zDg5Bs#=WVSf)NlU>qKjT%t({8SKA&qFof@14h)tm454lRnv(6(=MBn(DiArN{<OGMfK;xDQNb;;Fxg7br?5{SQ-DQ_OurJj1ziAm;oXyMPzBjGI44A*@<Rud6?2=`SeB@iy3GVf2SI<qTn)M*#tMH)D2<={#Sz^RyGY^hz^-nlVTc_MeC(sL=U?n(hyHphf(Os3v*hozp+c9-iJF`Z>A3FEPTSL^p9kiAhr4*Q3GChNPAv{wlyQD!lZdL@!eAxaGi3rq8>g#*t-fj0DOqV1S5)des4nMMY7NNl+m;N$OtQu+4@bu;f6^^WTbl?N*A}3A(U3tNjv2=_5`BD<EEOl@n}&)kt0qzI0dwJM6`;_vBY5H`=AYV%k=1XOSg+x6NZ4k&Tp9^=vM^uNtP0XDkk!a)_*zfOAzRDJy^iO{>AG~tG&5gu*H!DFNAa1zS<UmpfGsCt7<6!8xq_Wx@P=8|us+!BG<lHV&|D>cx)<r{tl^w64>ArHlVlStBisVKV)HGz=C>w6L>^7fx0%&Y*_)pCqW^l|cU|8<HrcqbM`0&Oh#bZkqz*k-mmUi+H&2i)2T<@Kh3`&)-}7+Gkn+h?1^2V**-U|l{F6=ErScm#!smuA>6zGCA(Qh_M7@_lv~oJ%lTL)&C~F<EuR}|(t^7`E*qoO-;*poUuk5<Pi`BslAj-*Q)aFN0JlPnBz*78jo=5&~1h)+auYMz>e2iggh<tdZ3C?!iHGRfjdAph<Lh`>Dc;xa{9h-&4*i7$zCWP3mUsZ&V08(oj9lKYtYlbY@Du_44wXgbp56$blUUfL~8ocw&O=dYXW_KwfzJQt5;qC|{eDQuwDah=$gT|`4`3^x;PbE$3>%uM;cHM<;f`IlZCz>=I_|&Nsr1S@a7aQoO5q-@e4N+OJLjaqTPOyCnUyrPBstO+~`y&BgVkh5%Iy12ZUEU2aUJMssd~U4hY|X5S!7ARgtI=P3lI#>~D9z80fs|9XG|V|hY$|ws=rtw%118P8XcMmp2MRI^h24ha<tD$H4~1u3+2U>@LTCb2iL^o)(A8L@8S;*?vB~l&DJMi4_<7H6h3zFktGA>6e8VhgI53&^G>VG=eHC-l3DsSP2@i*2=1En8|ITM82V2!J;@FdgWW@&_%jalklO0@ikqbZ&j%U#I8z4=wlB@T5UAE$WCj;Q^sh}^wxgc_ZO_q;mEj~U0!Il9S1-lLfMd*4jlnS{7m8&$9b&XsCevGN~?O#wzFe7mZSEJuNV1n+s-(CS8%RJEEeTW#uiW6X5V&nXNF$s)gjWuGB@Ro8WE}EP+GCm@f@~YD8!d+CJ9tQxQS;r>w(V-c~54j_h5@5h%<<phqofXGGMN1cuj+l+R^tQB(-#dY>42nT`E@lGvBvsS}yA0nY;?GRDRDZ}vsDl*b>4qT9mf}i<hdB4P3HrXgLmvyHeMT$Q*3~!OYBRLnW=E*!2KBpFfm1OUMQ=Fi?ytOxm2}D27SUGLxccP5x*j4#+UcwY)9@rfjt{|U;j7gMOV5~MHwvE?CuXi7Dn5#{Xu2?`k|4kTbzF8PntqP#b?0hcEr!l{1w=mVwQUrvCc;Z;a*0+t;24mLP~fUyMVq8`u48RAYk%zan0+t*WX~&~#8RHO8rf<9Jo|K}W9N;;Ic^zLG(fkW#{8QFa#ccu?TV7Vy;#bwfCR-b6v3w^h?3;~vVMwh{t4tUY!+EU{GF+G7lY9R{;-to*?5{&<X7{If!a^i+S-$*U4N-*SoqN5fe~zqMHa|-&0Pu(4RR~PP}OQ|<m0Qe(hG{=^mUJ>Bi~sVF$_mMCjXY`uGW#F@ULy;(^Ew#?W!uI3v&$)zs$q@#}ONW!g!qSg400Y-v``F(}5`Ug%dR7K3H)G+9M(Mkv=^_@42hdFCk*^l@S4YQ;M*29y=>Yf47T@YTT`wfo%1JkZf@@D<J_6kPxD0r*_jm46`Z%d><cI`+nN$ZEFsxCshJ6YpNFRb3++-^J-SR$$3tLoKHJ7#N@g8Gb~+<TH0DU<ts!_`&H8WXE@8=eQ$vZb(3XZWhb`}ulG2}4j04b3v+X83#N>CqOFuTfJlkuo|G)2d<qC`f6GZIn?msV91W{TFqCn-s*yKtb?;wNYO`#egqy7g8R_xKK`ES=rTy|BUwZ+qaxLzIfS2|;LWz6p-`qt$sD34b!4>@5K@M&W07ZHY$9;udxxyXPhLT<%*T9=nSs7u)lc)Z92sKcM5vlJ#dkX<TP1-Rzt)?mV3#XW}q4f8XkHmGQN2(YcEi)sco*)n3>o4}V?^3g3_^l2wZ!w8$js#Dbc+R)H>PGFaIJ-lUaXu4dQbB7!&n;|Bwme8#U#8K9r)<VNr3yhA16yP`++~SxtCy3E2utz@&|4$CqjocTa?qtv2)41B4ete@;Y*6RheGi7>&Zy$#gP@*9E+^Lm%;TdN#wBY-DGm;n?3&DP-%@#NDlUds@N|pt|*QOouUk(VGCz$tk?1Moihz;)lt`BeYcZ=eO0y-fs8q!IaQAxP+2@9orBe_ooi`%$Vb;7_b^*(f!jrJf4mfN>`BPV)W-{5SbL1<z6+<p;?!<S7=oSgUy|giRmZbH-v-R9`Z+ADj@C8yxhR>Now}AhiDBxG9I3#=I9{~eTsI@nFyalE=tpd;?xgY4yE@>;u<%fv8-QNyM7v5lVT3h2;J;LZ?4&TA#cT|dwc8(2=!rDe=l#-`ztz=&K7Un!5l%)s)M8`-FK?YL1ABhN76#h72$~vHMF411b#v6(=%Stl?S>4BO-0uzHN}&xF?C>5*WoJnZ%J!}<o(TTD|7|oa_o47*1H~L``Q>Fazw3eDbj*<ZiSB=wb8!9%HAai7PCslaBJ-D-h}rEz`zRC;by`0dXse2?*Sis@T;_i6%QjrH<!Ti;>x<Eq&W8Xxdvq1b+55`!LaZ!mIxX-4L(F<tP-CPOM5%`FaY;FOlPh$n(};v?7eVOdy-h-p76xapWNplg+uL=m{HUHP?N`T%QZKAc{+!HWG952@Yjn+;YKj-7=+Z}4iCzL-;w~vyez>2=Kx4XsQ;*S*coNCfCG_n=$I!WCEIemMu(?C1}8Bo8taU{bqg-!0qINaK=^P+2eG~jXY9cd8}$ucA+DX+$x*bvrAe@MgHfpE_EN{CjIiw*K>8F1+zPWOFX`&s<Dw?Sq7nl{8dej5fo%0I$(DFqF-kk#O6xg=TY7`>*-tjhO|LHAN{Gn*9bK{LkC9r1Io=J4=f^Uyi@pGs`h8O-c!Vkl*g-TQr&>g`hEGpjTQ&8@_gx`G=}ttyGQWT}F?p^exg(H-tgfa`6G>$#U(U^6*K{9G6C8^CpebpDw+6_7_+5a;q-RwbV6;WPM}{kU<5NM@0X;B*$euO`UAZ3bU<iZ+$sKfhRJXSPHUe?)q023RYA}L1MJsYyAr%Da{V~X*WTKG0uYn<L#OXGq%OKl8`La0Ubi3fmkAZC7tVQlnSrpSMM6ME;h!gwzk<{-;h>5Gt-mkBRe#$}qezXYfT$0)cgv&E9E&Zid-hobB)6TjNZWxzD-K}hJq>9(8Z=lX?gpmx6RFrT03%P|?FS)F*P%YoPbfENE`*SqO3;wkMt!)`HvqOh~mKJu^PW3=hSwY0-6HcTu40SM`pX=J=hIC6|jIqG|-1=z@6+LplSf@ZbEpr+{H<1vN=c<*kBHC&<O*_RC5>Xh#%T&8_*D-El@j9qsdBDqcI_(S%Mu#=Pa-HMwe;4SeV|C?Zm~WdFvnEb9q$SM=oWpg^S*-;Eep%U=OqjU2eVRaWb!o#L>K(!==Fc1}xD$cM|FVFDLRmO3zft|VV<}F@YSN||biZjUY=LrzSLMG@M!C&hKbQqNU<-?gn@9g|*ENL_N@}|9@OYv;;{&Gsi#sA<7<OJNj=8I%ly*KXMX=>JLlcl~4QBEo6mN{Bi6x%vFiU1t=YNGRV-%JkeGHZE5Xii`{8j(*l85Kwrir#Q2~Sm~XtS(LD(P{LBSxJf)6K+z6j<A3{Ft;Z7H*4@bCGenb_?-LOGYDiUg{{&v8Y%8D**@V#iPY0Aujqzc8sM@VL3IV-)?x^>80l=H`-}sN$}g1I+-<-beMEU#XPRSBgu$iI+?RY9@uOpx`P;)uT>MlT$+b`a8LrKiDdL`CaYgj4CB-MqNpgw&K&o`17Q(?c+s83Y@Q;x$H8(AhtMw*jXms-34|_t%I+oCt6sBm3bYcFXZ;`Kv=?nmILSMDdclT^Df#4O{>5&7M<S&k=_QvkO~Sv_REi73ABV3g3T~N2zJ7AJ)R_^Lrz-vvLDR@I;|552o{&#fC*m(j`*ES#zPu<L0a9=YE4q*eqqj-r5H>)0^4jWRQs;S77D9H*0UBbOeUbzgGz?}MfhCuff3F@AUdK_{T9(}0nf5Ni{|E@4CA`So12-D|jX8Tun&RZNR~}|q=Dhb}7HcdtNJTttwAWMpebXYq1;QUMZ=Bev+<}~ZDn5YY(;KF~LS;=f&>+%y=#Rj;B=H3QQ2w}8>X1k7#V3G7>g0~s6ZEI~I!on9)6_Ri+pkE=U--$LB&|3X^4C`|My_!kJL*G$sZ|&)%GC#1KrtGzwjlLn8lm^E_!!TbL#IhyBIXDXJWHj1M}OfKH?88%;i~|KK{>Dp!%Q9I&C(=zK`>t?{Q&c`ucLf)qxok%Sbwzez6fRmF}KBjTOiNu?RffYB`owTDTAeR%Rm{e*U<WYVwST?45;kgie~A4<`!Mj6F2kN%gksBh-w}Vw44Xm57VJ4xCMy$1l7+SlIxxg%UF%tp(@1zM){dKEbb}5NF@}%zF=eX>cGgsw|DRjd;I0h#*i*Yj?_$!3)v}uoXB@17??K>%VW-o;BO~v2~tm{{V&RntkB4YQk4C0EU$1lj=7dX1X=32h;?fv*6aN)l+dcuko$MncRqs;Mym(Bv}nTN{50O)OMp$}ZXQ6#7`L;xF5i+7twz`5Z-i!nh>Zahj7E-}Zg4q#N5i}~b|g3o0qm?K<p64QAV{Yp?leoc;9V#pu<D|;F?DCtEpP+KU_k|9Z-G+)HIUiY32;nGPh2)yv{9e;;hqX=+5^2c;UIV(F|0b>k1{8_@?MgGGA^6v+=@s9OfCQ9QEmOB4h8h9qtr!Y;UfE+X^tu3sfa>EKVDAZxW0l~menSViP3)&@bA81Wh?CeC{6KT-nK>}TVVCw_;fZHDRB;K$>g90ZXC%teImbLum^#pF5b-o8S5oeo@i+E+$1yJH{0{cP?SGM8C>T5`tCCKp4PW+mjb+=rpAp>X9JL3et=@+Qh`ciDf(>>VaK1dXUO>|;qtkOz<5IJEO|2sjh56Kweqmu?5rRP&-Kg|s|ce%WMWBzj-$`8K1aNd)wythL>BWyFD!kwRCalc*_KoRO|!`)bg(mVN}|OfNwMM3j8&PQY+g=<#&?7JVpqs-*&qXps(pQ#^iRZO9#WYPRODkRMBt8X9AVivASvX+E3y~AlQ}~3Jlee?DV40nH%J+NN)!<Sp|#1th7Ey;3>~OC*G`KlbY6XdnpDXE;EtD6z29RTAg0Ec4k06CF=GOk;jwx}X%jK4-cch6h*eJBO+1<i)CtC`eNEgs0teH*k<Q2kZ&3OU*|)&7QgB6TPDrmDq6oibP7;xRNiPei{#x8WtdU41b%~>6N{@A1C{@aBimOR@<m^pA_9p&kGU+_q=Au19TjxAzQKOg2Vx*vaovr6(g5<L^Di*JyE5)746@S`VQ{UiB0T?k-H#o}~!~*eN)Q<-eIfHtSLUY>zax+Wz!5o}}flP5cWVIeAi;V-evLOSf5V!-~{vsuPhkE4&T4nF?m&hlN?y~rdkA2#Z<BEFSTq~~H*}mmY4H|jU%~O7PEz9QBaq*3vPwD(@jISvoJSDRuUXokgw9Km7wxf2?jRosM1r~)}5`)+<nE2_PjJIE9V{)If+1#N3b17+raZJt0ObVpNN2n;+A>q=;MnI6S{E;`;=n?^Z^OY$GIVg}%MkQnfGTsZCqYJ>aVau&NPpD>9la0=DU{Szm&<-s-5{8AQkvz~Tu4!>p2jQ8f4wzE;1e=8tv}`XFr4HX=3aBP5#&;%G_cGKuISB3gvUS7qILn{uBrbVIIpznlHrgj<4qgC$vDKGptap6<M3$F}CKNmEIGz&({;;B#3a}p2d>~GUB0YL<u=S><=r_UFK1;55O9HiY9Vkt6cZzXxprW?P-T9m~e-ot*4OZl%=ESfs^<xsIcX}F;jkKQrtRhb?Imn1?Zk{*v*_A&*T?PGp%#EoO&M7C2x#M8|akq^hqq75FiM7`4LXo?S8()T$OjfvIa(Fn)KL9)%41WjAITTOhL@F@+w#_esUR87NQUdoe-5(O=vke^W#~Tv*N4f-CO{_}?lv>DS3n7-@B9}bg8WvhU#XEYvGzGF(<nyadol(#C;C};z8DS=ZIh~D0i9MHu9PoWZxPr$7=7Y^jhC7NZ`oXgB6<~Ve#$J(k6{hoYIS7y}aZ9b$x4s4-u!$tSQKNanjZfyf*eFcN%J!HKc&US_?`k^pkND56)hf~tB$J~g?XUTkIzG-!0k&y2u!%dp^x)5N8O?9C-Uu3<&#F?!Uje&{=w|$JjzYGCw6*+dL{%n>6^cSijq(R*ba~}7xbj>HntjhH$FEJD+YGXJgf%mbm#7<Xee+7du_5M@LBW$tI`F>UP02X3NqrIt_~?xZtN$+503h2ZFa9HHdV~98h;~pbgZ)J?h>Wp_Ez9<R^tHMdx7Tf-xH0q$lu{RcFnlB<p0Usu|KlbeCUTHf7j61zM=~y0p{I!MH9uN6*8fu?6b0ns02Yc|9;>Tif)7bOA}c>#WjC@os_I9R6X4R18#pS86n|rhZ7#P&lEqTOkO_f!3bTi}(oo&-;%Ww2AlgR(5O8z{LEVj4K1%5B)Z^DE7!OIdbvxIn?6ms_8JfKJdW|Od{vH~Eg6?ms13QhEQ<cdv!0|^6A!h|iMX4wal`Z;6SR=TIB|#+NmO?tqC`=Qzp6Bd{zRp9hag8WSpfAsM_F|}?Ye=HhX*y;4>#iw_1`yVOj8L<xmu3pF9bUrHH!u?ZH-{&H$Bdnd=3R!i0wZg+hQcf)RnDO#-aiXZvRXpL<|!6#%{A%Y-$er&K$+>l)FG<etrV;Q*fJO~kz9ktgijZ~5!WBtl3Q|$#`V+ggCIdF7-h|>EusU{C#Lh9HhvS8PBMJOt-}z0^@6fFK=fa^QmBfNUcFodEXW5Ea=tFqo~O@)Nx%W{KL)*AW<*VKf%?86Awth6GE5Y3i;?p%5BO#CWHq2a@-BiW>lmCztG|nWvXD@zn(Saz3T79CRl=of^J{Q$uq~#)f<HM_O8hg&8<$}i&w$kGXONT7q=ZyZ#uVj3MGHBGCU^p%rJ=c(ksSh)KH@m)RSj!KA#+;LCWR>}fH*bbI<HvGGwTuJon&^k|E6a>g;Bk0y+$OofMe;70(3WL!XZYBnPEZnY>CvV&vr_6NaX80t&j1b4D*#a3Z`HiYcU24m!K6@Sj<J3X;x`J2x{dS|HLK<_p1_MrQ#V;I!BIM&2bXFs=zFbGu+}@c{X5Db+N3)AuBjK{<qOijnapQ9`01d0IexJUy-{GaQTgt#M$5YP;Af|ApyJoNO*t|b?+!pOnv5DIgrx|8+MjDLONljtM{y$l{k2%&gJp(v@K*kfVreysEMfTSq6a+{{LHyRq_n3s^KLT|I|^d(>!o<*cmRT4w_$JECzw*H+B_H=32jnK;F1%vTVHnO`*|;KimeRF1Wo3k=1cFQC~)1Y;}xy*KPuA-I2G%`_c3*)haW^tqxj_p*RqV^sZJKZJ1tlWRb9BpEAD^*FG|b7xI)0>8bhuqn;G=d#RNW*yOkv*FUD*mr2;(^@JHKo-YFg#5s47CEQmQlAAIfg*sLDt$-NPb2OPHSind82FYZA#gm~fl}iQGi8!07Vi7S>jjF{cgF7nQlVT&VAC*BRHCi@7@9;UctKPHD&eRg@+1pNBOi=(?J)ax!Ey!Fakf*C9@9eG~m)JxZA)KU_`GhST{bHD>QY?&8(Fu2!Ns*;c-(&45MkHK%!R2V@GA3_OIZOpLjhefR_yU@fuo^@VZ`&LI00022j5gL(SozGw)39@vpqUSE?{|OA>}6*tybh-M?Ml)M^=ThigYuX>gCvnM$&}fIl5|YG%M$=V1pp4A0ha-T0WU=wb;NENBNm(;9v}=g3cSeMz`nOvFv{%>1PbBQzpgL67jAoq@LzgAxUNA_gX0oW*-Cqte0lchQmQv*H!ArKH4z3Idh~lxA-~>U+o`RJGB%9LZkCl%7P_r&^cG=<w&%5ozpe`-iZm+DWK^T7Sr1JIeeU__#;2ot{2}B-n`4%(hCXvfmub03px<yN({fATTNap>r+j`ya1j9p2DQ^eqB_F0jMTi$%Y-78A<IZI8U>WOAIpVeuWLqgKDv)KIUL1yBAcGMyUReO!<7unuIeDnU@(^SCKaUep1K-FLZflJS?ua^Ps|)m4a}4@7R`H|llGiM7{@1KnH0uYM=}xQeLk0sy4O|aRQS6WL@%dlhMiZmkg9N?nv;d3i|5isYkFDdw&z58G>G!(geMo3btVUuSh{k7reu<_8-42hpg>sMqYKJ`a25+;7)O=!p)FzNaxm+rlqp4BFxbRw20?SD<Ra7Ss!S9{FcWI!+G~5mxunX5v*D-!8?LA3LS!0{Ta8A8L17vN0yQDbg=1c(Y7`a*D}3djA!bO?%KvxxI$r<YCFxSO#cFz{=5d4uj`^X~^dW#*@=Ga#TdPs(M+m1bQjcEgj$B6mD!#-B_udP?a+Mt&gX^35^JlxvZmLETHK8vxhWH{Xw<Q4}Dq5fT#pf8NDS2d}Y>i*9WZx!FRT{OS&+?5^M@Q@XqwCRi;Gor;{M)OICqre&I))S$g2D)nf>^K}af9Nc!@pL7S1xux$NiPYU)dgDLM%tzhJ%6W(X|;y<VN|NN@?39=QgYMp~|FCmZQlh+xul%ki+y)>cC)EaDie$fSI-ABAdJ95UFF=bpu(gxAowQ(kE+w!-k|>UPgES+B<;wW!oifS0<uzqGa#!St(m|nQ#SI=2hw7+`N3qG@vM(>)iC%i(|Kd24Kvzif$hkf+mQj>IWv;g;vuv?dfdiY3tgyHaW86d+*wmWG2uv{64O7d&N>p5Uthsq71^-^N;9ugqUcHN$1y+;=bfjTGQqM607JMM}u6wB?iVMCC`v_bBZf_B*_OU$%AITUpt(V2N3&@kQ;MMVT@13YGRl=bp0otU%viz=*z7xqsjM**K`SiiVqe3ECeEc{)+uj;XL@oZf}lJUazgLIKIYrf0v{)C-2Xte4TZa%!A_M|D2tU`n17v^}Q#@53;irO?q(<@@<$KJyJ+a3Xc#9iEf1`_DGDcI?c&D1(Yl(LNGvCwsN<YT*WF^tC!=1S-h3lKIG^TA^+65byqZ*6>dW8DqFh$2IbXrK?W!IJCm>~M7VLC`+CdC0qEm<kZg|7KTNv2LkT%b2$B9Cl9vR+_Qi^V=Ys>H^9Z%<n+QnyWB>Jl`}z0d9Ak9rFs_Ud((X=eC`<n<_{z;VsQOC}A(1~q$<HPBwct7hvfAzu-gBIb8+vc=E}%2#++B}3Wx&|!#An!#(a86I;Y4@T1TFud4k~!TpT5_eTfpEVLddQj|5^GoGw99__I1(Fa#}L=4Asc}+CoJ_fG8*@S?$B=97OxA`?F}=3=4$cznu=|wt}rkcMOyIyKWVJQ<^}RFeWY|0QR3-09XK8#-Tx@cqVF7O+wn)fz^ZYwKglxlw%m?k6{?L;iYWo+!Sh)nOqmm+~}BybE9ww|2w{Z{M73Ra*ojkCqe_H<9$s?NmGnbBy)|L8xD#K1q6YB6jM|*`0q&=mn&*gc0RG{-k7~9gSd>CzSOY~t1t|LO)P?m7PK1tyj3&EKgoZJl9gc=1L{oE!=f>?Yhq@*yHGYKCPgPEj6~2gALti|gw5Wb6G`^P?Y??drs$DKE=e5eJ)oE=noP{Y(RwtxND!!0*e8|xBnf5J(?-=hqO`%DFF$yA_G3;CXF?^aKpa4er*cv0Sgy*Huu$H8k6uu;;bbH%GSCM#0K^{`*L8Is=z%VXT5X;7dYyY9$5qD)s6(|^PvgDM22>d&lpESPXiyOs_X`Vs%epQ>NQTnMl|O8Gj*+UKZypT*++^3#*m&S?aRV*tNx0ci7jHkdqgANL)NxKE{1J@J{E&4Kgd@0TLRtvY)9nZZ(h)krxJYD33n@Q4BtYr()XoN$s+(3WEZ7;Uv{o$--!Gv_s3dxq<p>CaFaQu1A`eL8(Rer>53?8%`vC+YM-r2ph?hmq!SXOP#la9}AdrLsfdUv93^W7)ZUqrHF*G6OJi5j>VGJtVl;Ym3n@j+-zwNV4l4r;RMbL`~*KYC8zF5Ukz;LNRu4-Dx-M$5+J;{cLC}g&k7IwS^>2>umX^@g7KdF6Pcw|N$eo<aYlLV`YM1$lPH6g$LWO^1UA8f1`pl#6sd3@${ne3mIgip^a)>it?7*>3(K^s`G{8O?dEx^Cg)4#(c|HB+TS_pxJ#rH6T5O!kCNd9g5|LBi0G+`VWI+793lJa%`TZ8kH5F|pGxd%>8lTp>-lEb*5|C;C#Z=nzeAPNp83L~}%x1%D4K|7ODp;>jS)HpzwT-f$}hC2VQZvA(`o94>%{o*@>p`zTl-i+t~HV&;60AdBd-ca7XuMbNrQ<EQ+K5={3w_yKLIs)slE8=i&^p2jEygTwAgKvVV=1>zo4-0EoP6-MTc&ENY4Gh}e-cv!y)KJhcI<ge};?^oZpmv-DP|AuUK!96vRD||X9F<V9E~AW7$OtrcgieR1=}$OA7$!SH?CAp#*mWLuGI8@0d!t8SPJua8lN~V4X2&0RO&6%N^%lo_50XNY++@ty9(Q_ye~#0DZbkkl0@R3=U$OUa;#l_>8XW@Vfq2dOJb-^Vpt5+!7XWzw>!Q+yLj5*aJ}=`4QJ`BY55fWzvl4{ZQUZX+a<-{dL_TG2l?VSRl1^Ttnharm*kotAZ6P)j=*SKrebH8G**WRy?2}wXDh(dFeT1cc99=Q^DPx~(Ar`%>kww8{v|5_ooVjkE#@TU$v4QCf76oxUt~_L195nWPT3uD5X^~m&XqLZrOMxmLDmSRUhq$DkYo{`B5sSKySsK47xP`m7S)vs+Fg@Y`w2g{QFH0*%<f1MxOwrpNq9Y&grp3&&=z3=7M8!t?1`d#l30Wy1&|?6eDEV(v0i$q|*^ub8ap|-uw<~PR2i|XH0-No0c*e8+OKBCtsOa)r+{#>^0lyq4{O9F7w3<q(i~obl{0YU6z(<s`ZqA><6phBbJ?H;hnqD^nYF@}kv&)%ZwtR2JQLTPV|Jg?4|75ZN0n2U=GtMlT5DznG9vwHZ5xd$)PBm**2yC;^EMSm+6@?RA(8OoB3RuH6OUJ0~bu#=S?})^R^on6YII$Wr1kXBD{F-F`tC5u6&u-XViNi=V9g-n$QbHaz9<y^HY^I3b@PYWPI;@@9Lk~3cqb+qw(7VaEH*|BmxUeb`Gi5&=`mm0&${L88br#)e;3HPCM1n?IWht{5bM=aDi0kmrmSv?wH>TJ-2|)%y2N?SKXm`zv^og=7kpkl4;Z*xPh*ee(B`B0F#}}l33QAKoO&RP-1}2H&J4=a;)rW3Pv2+m$gb}}-#7ajD=Cn1brWV*r0g)Txj%FrWxU-M01&26&vdvR8v>O3!@65zLT5^L6*oxI82Q;N+mJesrT6dXIoc!p27WS?ol3jgVC4DsH=`wXIx(jLIyZv2-&ka=YK>76%LMW-|BnHl>=J;4T3NuXgy+cn#mJLg+78IgFet*5DAfY=jxYiO2QMR)RVp4`QL47WYY#Be(sD}uvf*r9pl7(;WYf2ZULPZWWfoQX~VHLYYdcm~~o;Izov>G*>wQdQR%_Ed(V#_ZddiTww=f~$Z0%Ppwtj-w_zL@H?g2W33#+pjfA;XdFYQ0M?ruCTgX^++a&n531R0=U#W0!PrAm>jr<C!_UW9YNkOViVoRWQ^nRQk0hqPXGB!f;nX=zqRj(hyB{MR2@?*|vW@8jidWy?=TYABNc5^)D~HOkwlFg^dbsBw3u1c_9%;s9s1nPOcZeJ}1Bsv`-^SphMZcm9hXpjeU>zIk(2`7qN+!r?nG=Lx4Oj>hP;VNhUWz?Eb^wn;@18nD;{oBCV=Me@PJgMwcMATeBcS8g$8o@LLz_yWm{_H*S+eK}`Mpm|?nP?H7SRRJ&>zdEb`_@mweq;%?&@6y1#gSG23|b5kb7t~Qi*!Nr8gePTi^TjfARR@5DcTjB>j;l%*qE7E~Yq5MSLnLYi=Q#3;m=aDHc!aNa)RIc<s$?arh#0sKZf6#x{u}EX~5ER7YUlK$ZP(o8nWVtRZ)<nb_M50=egQdzMjDhql8i0<Gj4+6Kj_ZaV22n+}BZ-FpTwaKn_dcL6-NM8(nYUx+p)&8TBe>X|*{iW>qbo1z00h&qY*fh{+8PBXf_ErSMP+9OD`2<JfQlY=$de4H4M9{lh+xfY=nUyP0orO=+>k&-Yzhr#uHLge;ur?yA{?BxwH?+dl6`~oo<kE!yWG}kcv2-)RpfUQ;}&_gVE0=MQyT5M#tkt^Qux$nwFh`2h6E?H8mK%ZY+^Z|Nx8^5*=Y*T_2UY;Q2F}XY%>ZW2DBYNntOs#4l?+QLOclF7*S%Z63^(>K8xM)5P~>9T&vT6I#km+FDYK9e(+Pk6h{Zy4+1w1rUx{s;YwG`J<qG$c`(Sif_nHGS@{LgWB-uQ0`TN*NE`f!5Fbvk9^&?*(c^^>Ih4WxZ|Ue{M@Fupt~mKEw5Y?t6GXdrApb1+50^Z(>hh7irYF@bbJA3X)ma>eAZ1`XTYAJ^;gNzeaeHk^_ABr<VgCeZI}TON4wm3&U?skY>Sf0Ty8WDCa2bA4iPU4PQ2l)%>>!8ror5C^dbDuFuB<M%*|I(*gYyX~Y8)ULBTpZqM2>*RC3Y2rN^fJ-MSqsq;GpD*lU)nEM)L5BL$XtlA(KHT<r6*(NDjWi9dLT(yU^s7>{|zKVs;ErnY~KF9$gZ$FrJkCHE>guBw{7+D0%=x$thc+^4=s-w~!Gt&ARQq^B|MN))CXM?HlUEkRobFa5uh@)wiqi*6cR!o~HNQW8E#~%{#xE-F<*kq{KHTb^$E~+XqE?CrUE&@nptgg!q#-?h63iZJ)C3ULClhowozO<925nQYFd#)2qNa?KY~L>jVH8-L>AM{NBX6UG$=Fh2)LIBk{%upRNDF$|UOED(Y8r@`51F1AGOHl1ZAVI>t2vhxFkargm5Pta+SZ9h%!dRx2`Uu~IF$(~M+DhEN&VD*Ar5cJV-&Vv`3m5SNZlcU8qy9bSl0`@9ILcJJsKD!C^L9?@BGcH)|vdZ8M<CVr)&azn^|%5pPO>b`}L>G=I6J0ec%=SYN_#Aci}Gj8%ZpKQLNMdAic4@%<U8Rm)uEq*m@Fc*cT&E(j)n%bTuug^MAwh#c{>bw7dU9lKyTR#R6b0_T@L`^P8<K-;r?vWwRP&tl%<{@dFp;$84@byF5gPSwAJEe3^0D-tp_A%jp<vC@CG`;y`)J(ts0gmjO<mQK!_)yWZiU6zA9Jv=zt!35a4Cq-(DB|1z<$c0N<k87W-uZ%;|N8bH=*F8ry)+Ub9pqjg9Y-l>4I*oFoROFCOiSj28bG*0WkTVLg*s-*djpzKTmE4!WUybpgHnbWng1zAp{n_qw48EE|1wb3GyLufe`D<JO2x6lpFuqgu#-~V!c|I;wDov;-x&}Dk;ccFaHA)7a!c#;hhGNo8juU!sne$X&q(H?YjXhU2M=V=uQacL^CbmDK3q4C-c<~D`0xks0o0K4{+|)Q`7&h!-y``zHlBk*gAGK3RmmRdr-k+10d2YS><XP^OJn6yuEVI&x5uF(WVPLBgvRiyZJ9aO<e3<#EjUdA1L(N`R%i@e!2bmX02p{RAh$IdX{5-aP_mN|UJMyJMX|}d3%q`Y9ltF~WI}&^nw2U68>)`Q04dh!j8TD9hb4qJ14NLejp?*ZN+|~>%ucrYuq=e7muk)0f3`G#YmCRh=Azk<sG{Pr^Q%<bGITx*>*aKI(dR;57YpHV>rR8pl$1DP9#Sf;jNV3i#|=HT!c0Pyw1Z>?qh-Y@od*V2!mo=XuWZrk?%j&*r7JiibAehjg|UbQewiCzUJx%HRAn9@-d$;ErLH_YWb6U{(#stWI*Y9R!n(JH-pq1C(f|mxb>RZ*p<-)1iI_-|S_7u2y!Kg=t);+nf2z292TJ>R*ro7^4MoUVZIyuYT`UL5Flz$={YRHsQJL+c^8T+O8Xxw?M9dc141#cg->so+?z@|JxCrxmRNn=2DBJXhnKJQ|2@#khMueD+H?|rC8B<Cl{)ky{vi7nNl~Yn?yO~{M;C^)2VVTY49x7QBOP(EtIjn=v7hSX72>jz<J{c5bz*<n#%3Waue!8NXnp1Z(2ZRvqhQlxcWMY&DQ%;Gaa18CY0;AD>+@wdr=izn;e!t~KGML2+s$j`TXCfe2kt^h1i3(vN8g_-62;014#+u$T5Lb<tV7jGK=Ak~c;JVPJq&|NJG#Z-_&|wVg0PcRoYVz~;9ZBsDFyUf?mKfHxL{5mGa%O@S-{~}~@)zFiql&XmAV1Ke8mq@eOxhT=vv}uIq?8QDhpJd#c&Wwpm^)kgnh|7}1u<^dGr1fEDcH*-r$-RtWEg2R!#i=}U!>?ls-m?0oc<Sa%wKNW%%epUW(*xV45mFvfdb$S4RFjCdi|{CXmo2SxNtk8HPX?{x@c4=gP|wnPi!8P_fU(yK_2R~OhEn}FBoj&64CxwbuT%f!mB+Cb1TqTNdsImv6+mDSTC9I<jeeHnH8_=WiK-6fxI}$lw`x6`#p^bnIYX<V!ndCe>BKm2ioUlpd{@8yXRfGj*$kzXu!Brh@qZGR>`L<aHDVs=n(_4=}d=-PF*4{nzCOgOJ6Y2Pogp4lqd)L_lzq#4+2*Jm>YYz)%=YDjj$34uM+>K$eQ8Eu&;2Uu!9O>q#FmR*w_kSXT!&_ennq-`R;WkH5pvq@7Hv-2C!O;JVDc{7b1@>G(gf?@!!ZI{6#|j$1$4~QwI7tMA`~0bTR;wCIc3Lxb*Z`M?qaBIC`8Hj(7G8J!Wu1Pi16p-9C_%&CUt16+bqavtf~%)oQrzINN7V>!@r?5Svu|5JG}5)LwvmS?)x<o+q$_<r)d(@P{nIJsS<(rqNf*0lBd&3|kvVYjr4Q79@qldad6>q$&zv=G*&ND@)Y;X3ffGFmJMcrgi|tpGLcigrmLT$AbKuzm(&)8aGvDQ!;$&Z#|}0aS#Fbh~@#+OUf>ce&yp3nj>9V{|)zSx*K)I1Fdw~4S$=LGQzwdH|&hXd*kXxrElhmTFAAGi0|U@B{tbM@CGDGKPhEo@b+1WjABP(5ql>6g_Q~uJk17Q!(H2sO;648^Zr(t2N9*mi&Lb>blbU4jA_KIUIv{nKNQ0i^Rq;s!ep{8!*on@a6_H-4=Hjov7sZXBRh=s-IlsW7SSxqG!|>dQP$H2eKOYiQRq2vat4p0bFA^XafY|I)!M^4S4j(?R^*0S<V|O>R^}y4kF;3(OPdogYNk2f9b4C7sDm5Fa^W~U7`i<mrmYOnxQ1(~>Q|vT;IgL2>L^w0wNHF)SHV?*I;x3Okbq!H=5nxS6|#we6l8axZZl+Z3Yz*^$%m>$=)+ShoO4@;-4-Rts_M40wrO_LRR0o;C=O${Ci_3N<l5{Ydw~6Xm#?}iN3GHcT!5->U5?|d5}_HjZd&9JVA^%%DA!KUiIv^hCN!JD7CSO4LK3;2#6T*Dc*vP#fBE#D`SMhr#5yUe${$A?!VWUV2G%EQYerVM(a$?#7|e{sXcDd8am|O0xsxHUw}YUKnU8dMF9qp7J2Uk%l(Zg3Cu_^`FRIQWkBO2`s>}~LkI6B+7}w7u!U)8dCfs>)d_R^~5u`PVg{(JsenLva9g?g)d_&LzT`(UH(PP<c#-{uPra;z#F9#l=!19g9hA^PU@b_4Zj&{m=&}TF-J#Pd$#199#F~heR@czqz67(Ax(fO<ky*mdI)%ItWhc%QECy_8o=oc821q&uE@S|^<-@y}hg?BgFSm;e_>c2ro2_>)c61=M^Vifa^I_6`8pvw=enJ*n<82odwwy9oG+f7ap&ztuu^{6EvN)IHGv;jDa<>=eYb{%$*jy?%-F1AGK>LU7&#2g3rY@IAi_Y6(%KntgpWfNBzYd0VhG>rUy5Mz867MrQ=e_G3`Wa#!JKuJaTb5h?udUC`{9`#N*2lxmi&+wM_4k*{;87C2N3kV5&7%dHw3ljW*gy)}|MVX(Z0$qtSD#p@e@+HVYX%fHBN*E{UhyFciV#Ey&H+5yq$HjmfHyCic&z20Mvoa>c1liLeK=v>_qWPrY3`eES%G;J}-c!jKmdMnAby9*Be2~r9wx-xDWlW;R^faN6MT`whq33*k!V=i~0mmV)cp)_giAH%hp+AbD;t57*fX%Tadd!|U_=GDGU6EjoQO|4on=*iB4iW6N-%DHK^o>ShhhtiTPvu7(TjJ7N?MwgN&lT40u+ryqrwv+K0f9?TclcQJ!Cm8uMSNHCCyIMIIXl`JOOHL)j>J){#Ihn`49!I1pD&s(ps=)}ULz8_hTu->%Hl>6v!Ox3S6?rGx1ubKZ^fI)Ou^&*8^``mG+YdA6}TCMSK5I)=bS2G%z*Gb;6*(AEQ8z_8sdU023U~6Y5rZ^U7XALwVTH}0{Wg3;yy92IKQCVO6IkYjxVxEJHdcx^7F5*;k%7~GFSq2SGL3RTPE8XPK@-RsDj7r$eiBH@X9>23Mhm9<VTu@lvL3;?PY}RP*LeA8D*Ay7u2MN7w-N`Nn>gO(-=InIrG??G!9Ii2kB7;rL|CFAY&f@_>Xq$x(4i~@+L^F!_U*wBaq_;dO{B>%S!VfE?kaTnp`V)x=gEk`q+?O<in9A?qy6C%`_G&{Y6^paKU#g>4>YO(T(@?mB0u|T*qqz*>$m=IslR@`Gf8rb5lWE&+^z95}d%d7PvpwfkDGRK$FEQmM#<MV%Qd6md?@PbRol^Mx-ccl)@1yh!C1cu`1A*v6Nm-$uUh_g!)QSx4Qh~!C|}Z#pUdC_bUS-+5&&c!iPc(hL3z3D%e!Hq`g-VkE_@`+*aw@*}^7Oe~<>jsa13kFN@kroate}TynTknQb2JQ~$NU#H6K@B?3=UWu4U^;h5idf{mg{Jn!cNg&#Ke^gvzqRfrxW_ewk+c1DQ^vxKB+97+`Xt0kH3M|rTx3%F@Jr<xHP^<+9B9GA)5?{%FQGbf0NcgFB$hi1lc^aPkPl=F7fB3wIGQ2X!LuBYRpL8UW3k0+qKiaF!sApZro;vI^FK?kJ{okRk?W*@}#WKd2T9x>3b1_G&_=VDYn`fdoSK#(-VlJDdN5mzs=%gIxe%mf5hQiFbh`1?kmRch+0i6eZt1Kyz1vF=EQnZ1(Jf>w2EtW}K3^_JjPvy%2};jNJdc^Q#IvG*yuuCaEBNSwN%oaq?t6Drw8CEz*psc>93)6N-)2{5;p(AP21Hp$~vm4tGiThB||zCP8}+wwBZuMAM??m*i#IqpzJ<SjrEF!G%O9~heV`O%yMT2t7NfCpodh4!B_-5bNmsY@Cfngv3+0l!S0eWBKA5EDzkrWVO~<c|#oEcBy3Wb9v>F3X=Dzj@o79RFO94mh)jU13g9%mYgMfiC=Mx89i}=yJqk<Ef)yFNV?0;%++0UK1Dk7&YvXtUpOx3KjOpfrr*OJ}CyxAEKVqQ|4l9Pca2ax}*r)MvI42o*h9oG{Bb0t-79nM{jkdVCi3c`XKvRgz<!}4ODc=XFP!Cg~w-*h8-wc!s_F=Olo>qlg)(%zac7-oRw(qTG)Z{EAS5^r2*0$9B=SI2?S;a#i>yW+Z{abs_|*8T07W1Uw-=gsA(gAo)O}-T~}y46&!i=_YEX<9cjk*18*}SvQBGP95X;k+R;T6lV)0X_OQcylr<{H?&(S&$t=ar5$%!8E<Rrz|Lxj8BK!9gk_ItMfi;;yFJ2Wq^&!ZNTtDf57?>YA*26-^tmE;S=0g<Bob{%yZ3&HZlN&VP7QxD^@l+0anneOgq+R%rLPPf(fRUrPIm4FX;&j1({L)R0&E2pt2|%_a%lbv(9Ud1Rca8E6MGiWyc|l6kyJBMw?@C(W1STsst#8)hE5){(nc}m!j+f8Y$t2A1Xthu*dOryU(Sv~Dk(W6qHS8=zF&cZ6;7}66$K$}S)%Lr)a0E#yf+=JZ)8_Sty4Ns;h@TUJLB=n?u{aGvbO^J-SmOMM?+%~QVbq!0J)?tjvZv$PY0t>mYi@4Tw^QOl%LvWGw2EVi6Ooh<p$uFIV5*Rn>CCc6JUlNd*tFQ*2r4jc!Vd3JBw9AQjUPNqAFBidTGPG2njDTrq5gu&**KGa4K+RJ#M^)z$|%8z$wAwG2LKDJ{TsXl!6J6D#fD;)oFkIQssL%`wXEAqcBXm)I?}kk&*U2-55$u^rA&C+nY+cBD*%FHlSCL11d*U_@Qj9{ve`I>6QZ<gI%nLWleo*1&eC6jCAuN;hbdPi?>j8bQ6M6t`Yxih6-aJB6f1t~YlJuj?-tM1FXXN*6nw(R@`y8%SJ6aJu3=G#A}Qq&ir3>Bh}>pZsqVG28aE7Xe+GeX$!?hfV`{rThq4Trvs)Lo&iT}XNW_R@s_GG<wLVqD;opIEH|hs=ph`hL7!3K#48uyD%(|6POKM<O)V!lcJ@R%Fe9f;08U_>s-$sRTxaYtpQnl;Bf!aGH0TAV(T0HG^L36ALgnWMqT{>_rt&#9)z8D!4$D{n=LhNFPTVi28C+$s}84mRXng=o_hF3@<Bw09}5~xWErGEL%&$vRK-0`eSDXiWlXxH$pLP#^|6s8Vb#V^XD?2gx8%VY6Q9zsY%+oydP#gew8+zuBPUQNKZB6)+bv0_0Z4%XX1E+SH;YRFuJ7HUP=k>|$GcVZ>!`A{Vpi)oT^@A}G#1<hP_Hmpy%v9rh-%#q)O(EChO?%#8i9Qr3Oyx&HKFqO~|nouSG>0X+f<5mR|@+u6yh`K(U!2XjlQq3BNDSBNkKiorc1Hiysp;0w<sBW5K!CoI!YzC8DX$6asr3{qOJ?lMctIc(I{TPRCB&qkJ0mIcB#!`+|4hj-4aUr$AOR{-2T}5o7yJ7yX3cd~>UhQCvGXse>H)TOan3MeK6j+1(=Yr48vdYH(Tc0mkN;pZy{KK<z--n;3IkUH(3t-Au4pIk|ROn{7f{(X2K?uRtKfbCoy?EM)f3^4!be2r0oC(4@m^W6RgimGMPS){*{-rAK4eCpY<~8Gf05_bSygARikPEjS@qdO_STb&ylJK2VwDPZ3w<4DHTK_3>ax%>EfrKo|sYa5dKj0r^WXiy;!Q~H=2G9BtMeR0nF@hoy#6YRAFJhOuxRowd%5qe!9UWg`xgXVpmF^~on;LqEQYX=ACMWNHs)S$V0N{{o9Q|wsR|P{v{<t_gj0kmWSM92EaV(M&lLjbrVP!Hb;f8uBvpDc5^{sxkcf=n^aoNV6CH7IzFwZ==cWpdHLq@ARH^v&}ihA;T<OE-e06tc))*Uz5liLD}TUP#$Kq4{aK-C`l6)YGTF7MknZTG5acDNkZ@kUT)I1%)@MdGx!b@Or6(S_>~)Tszk0)jGt%2n4WdBK<i%K8r2Bs_!Yt}e*(9|bJ9>*!bAg6R`$f=7Y30%>9sb3LHk7~K$mItlN#Nu1hFpQl{Me5=SyyT03cS3agt=nkE80Ov~M2K3|vd&cstY)4izc4o53S_5E>FbPpu^;OAQ+{QgBA7NSKc0gpBOPW#e+Gso3e;8~d)6!YHK<rw1Gr<n%{|k+ThC)m|GMo80jnzFnrZ<kj505Or->4?pudw_O9WpFKAxAmQc89F)1tlk<7*4+bsbngJ{<51l`FvlZ+pZ8>j8hKdD;An>3QfPAij)<^10}{J;%`;T^GgYzvc)*{W&YQ#8M?vYD^dVn_W!uC@~M@`Yxv$X;bc4e<J*IzOPRU?xgZXJIP!jD&yE-E%1ul5StY3Srhw<|jKO(-Jcm}V#GZbe+v)-k(FoG?L6l^{WH*llg^NKXR3egeoZOvtb!>6g7nIIRCcT-=y$WbV$MfEizHicQ5`pibFqrMJ9rz-Fx2mA7yJPd~h0qxFzH!q+OUj#2h_KE|0$oFYCvSQ+t(4_h1Ec<sYz9fQIf6zSAqQ`qUWXz~6nr<~YQ1#*x5x^0LUnmF`FDO}_2e&V)9k<0tqJQCBK*)#6?`IwUAaJ4mk%4>8InY#B-qMtUA?r<o9jnI^jMmhzO@Dn9(}3y(GYFckC}FKd55>e(CyY+tbkZJF;5qwny2{UcG5|;R_8k2CIF~im<k8J5&TwdwD_GTtER78*8?zdVA*DCp3(R&nWP5A_JcgI^#chO-&y>-aN>7iWXmo#^1J2`FK16VcDFJJpHiAoJlpGnR;<-lxbcW8cIJ)2u?!iHy$i;U*tz){2{|g9vigusxK{t+aM<bEPTV>N66Wacf<Q5Pu1B!vJI9cGCT-_wCODqx0dCZ@^fF+%FR7g4itjZfLg%VLbggDfxDlKG!yxEv<Y`hGqx=b>>)-vb5kQHJBD7@coQ(+f)AxZZkxmV@y_YKkQ2<&(J`|79a;tP;9&B0_H%VUaaX?Eb4Jcbw!Bb<tSqj4-f$6Y;NQnIkxsMxX)onc3Q*FZ*)*`u7x$9cL-RY*Bj|HusiCScFtUIKii`5cTQ6Vj$VFJUZ`u<JAeoiZ|JApi&DhBnWDwv8ziNm3`U8+uq)IYksGX*1SU2d<Nx-|gx_w~Jsh@@kh=G|U5F%U6xCiOrLZ23*J9mSZ8T8lF^H~pObV{NWKi17>ndfXCmN>#VcmE@8IGkr<Rg1MYT$U^@pefk?`lYzF*07(lt0VeHYc9lk@KWnqP{+*DP*2a!z;i?gJ)%8U>orVC}v}iN66-$w=j_A;ewv^vAJ0S7?>@1Te^D&33_Jw&F_3$U50y!^foHReE_)3j$JB~jE14`H)0*T?oQ^lr}V&sb$Q6PC94^87>ol1v^VF3uGgA_Zt*L--LtUg6MIRO=kd>F&aS=~N^Xg<Sw*&$}Z?Huj^`?~6PB{FF-;k*g7P~rAa$ns-Zz^echV%Yf0b}`&xy1pvz^jgSlz!>g~G@8onB>I6b0LHh{F_vkg$i9(9ZWx_?sc<GxV2gkoV2I0Ck=qT7;H8=c(>nW8(#mk3_mIVGmvmd{-XQHI;bT+zKXOc5pysVuQ&bqS7owzcNs<$B)cy4_H+l=WUC}4DVV4^YQV}p5i<)gCmJOf*id4L8o&yY8i|&SoYWXFZ?dvvjoCP>7!=|_Mw>s?HeqLcUYR}iuyf%tB`tilSTP1&F9;3Y2HH&UVG6M=}K&sf9wWX&1gfP!NQWmDNRXh`obWCqgY##BDYeqJWhdhiR*gds_7oA7NQ5z@*`1K*%q#Hi`$2n4O;QSceZjENL3&fWAZn6D%`|&_PdiaGia#ikm?!2vSE!P&z|6OxtsTAjH-z;uZfTi(bBF7SP`}sgnGAuF9|6mB$<2h%{N<Y#s(Pm=y^nI$=9=LJe*<}CR+^Z4zaM;iC`m0P71J+>@W+)6#6e&bE+6LwK?N6fvpMI2rZ{SZ5>%&FUBY;=(h>dn`T?qzdj3&|yjin`xbav>e$1B@1dzbf=+7s(T^?EFFb0od_Rc4!UFrQn-1y#blowDQOl{TOalx`K*Wj-<mRk|Jut*7~T{_2hAFKmLN7gX1{9AF+82|pUAM4-{peQSgJ7!Kf;N_-|Hj0v;EcQxa@7h1ADQp(<C3PxQf_M*rDCy+kbB4^ua0GToH^&<#i#u8ch+W|M~(TG^1EuM|f)zXCcl_ik{ghH_-Tv8=th^H1MLq(cR=7pg41!FoSa{b-gpJyrJ|2(|{v{CCu5{v0#GmhR;E~?ZjO1XmZx|&0#qf;r9>^hmb8B_B$Y@U2q@(H1i&Kw=qBIV4&F_6zv7!m`in_5vfVR~o;df{@avGq>JC5f{;PWTEPJ?WTiYksEX#(OC}kvxsrNcv7ll1|t+q`~x2G^bx2k%Nm3&Z(~185_jJ*jyO1HqynKdI`{yzPLF8Lcn;6@@ZB?XeUZzB4Q1pvuuu?4xIzL$7Qupm6VEN&c^ApXCJH9NMTWdO2<n#!|>z%HlxbTg8S5=@ofxVm`kQ1rH-l|e$3o*F?>6bGukG(4%e}MjMx2&GcB&62~@3(^Z80r%&d-*OiY*PA2U-f6QLwrgSM*$S>{WQK;LTkOlBo{Ao$>{wj_KJg0JSdL5A8IG{0kp=|hKTDC2}$BPnvzQi_D~Z4}8*eepE>GbWq}m1au0Cb?u&2-0}tfx955uex$a#a(8DV0tI2QgPGdKBX~5za=MGk(lO0cpHRqW)@Rw5d809csWLvc*{9sQ4QO*rF43zuFUKentF$a7bu))0)-gH=D+C>b~U(^AMifE*O9CU2gX@IQq|~Btc+Xaw0@5n4G!oL_ZZzg+0eq~d7tqsTB2knZm_F#+sJ-}!>(KL>={fQ&Bx?&T+!EW56|LRUv-;=-XT6#KJk7Mns#65ymK%Ip8%v`p+VnaDMp~|&&Vk<KV1CC3S@;!U(im`Hk5@^YEPZ99M0jhg-Q_ZMByElDv7O_trJ}(Jem=lF(*t^Z_i;Xj0CLaw}d-zn=HphmohfL^KDdAwiAb(d3ZE`P_g-mp-hXi?cjPB>G3AdxSb89DI)L2L`J+<ew|fKr%&^nE`bd0#}|;{zVFoEqUnbx#4`_JeNy%>)~a1<rRix@(}`?jRwMpffdz4Dste#-gHALu?~3G^L(+tKjGsjW%nU!3<RkeXVgyX<@T+q#9(&02ivtSk?4~?ri!Y}4Fa0wT0{S2o6O8%lJmHWF6q)>_cnT>IxxdyS1k{Cs&;n$togV7j!vI6(M~(WTfS@w5xSNt@GEpS<kS*6O8DjIU9lQ?l??OuOPBdj(=moY~jc;~?skqg69}UASdlTtR?{UgYxohX*9I^{X=^s5=0#Pe7>Yfw|G=SqWOq`?=E>>}lEhf>RJrTV`bRvH3+0ia?9bwX_{p4r}4O_S%94otN%T8Dh0~PCheB`h&exL&OkVB_HhfHt)zP|3PKdM!Gw`ZF4OOX#TI=5AMYSmWPtPON9Pp_enT8%aJMV0{}2FDK@_a3C)HZ@TDX1VZ@z<K8=^1Cf{uRM-+Ci*I$D<cFYmhP?Qdh|2Tll-EE<QnaZlRyBaKoV9EqG^yd?ID~>TM|5sVwBeI+j)zFIlAwolE^_{U<p+MpTE$%23oCRw841z4{Uy~u0)B@Ecx!!(Zo?W55Xn@)nxMwRV=Odz`7bN-aZ6U_O#><fQXwYE#OcL_hZc!aE7x*H;EG#CZWR^VNO)~>m=y*nrtIimR+M~CmCu!o!Yx8GOAvN@p-^Nskk*+Od39|2J?HYd4Y917s>)6ONH=Yj(6HP$_DKoFsi7BrP|lT6A=jCJmXLf{<*xfBL90_Er^Z(E{$D}Q$qrayyZC7pzo>Uq*F*VG0jjq%+yNQF*CxNgO=>7?@nu`{89StSKX-Mk3aT?l~EQkApQ24HG8l~i?yeUv^;+~ql(xhQQxr-<tg(z`M4yY)t-xc?Q<R7`0DG$9C~}_(1Px?v<m3%V?RqxQiYyXrpGWGs1=ysxtRT-ae}ZcIPd2RqTHyb36->o-z<<Y8!-ajNh+<AEgy4Pr}33Va=SKT!z<oU4@CUZaY&M|dbjh)kQ6wt<2^xA(I?5!!g3QJZH;OVaW?sfc-M!ge^=3Urr4X?1<}URI@N;+Eq)Vqf~H~_iUb2G#gsQGb?uSiA<MunFmJSvNtAGdfOfWy#dveyfCbisceco8^u@0p%QC?mFwTj@&l&E3dCf+~l_Vi|=NP5t_|h&icziiL!f|QCrfkvGe-C@UrXIXCU@FZrVM+*+*NI??myc+}C`_zX@@1un<a79#{yCaj5>N}e1K5+b;|Vr&r2XoUvMq2yax8!rlNrire%qQD2}QP0?6SOj?UaT?0DIKE6UBons#w5COmgK#$Y-!3jHiqkdD|H9eXMM@q$T9uYdA_hcpwgxI0iC5lnbbxU6^_E2#RhJ9Rrv@X=vXppZlqScQDPNLs>n*@j*;-z_+~VDtJAr>_GEolE}COT&Exz3Tgp9Xztx4*zWDH#z}(IGy#5MoRK;{*Z4N0>PLKxJ|v##I>U6f;0Q$vLD49Xcg2Nc(O1~LGs{@jQN$Vq6~2V0A_s1x*Ab*F5?lmXd8bds>SBLtqpmf>x87p+fUl~kxgeNww|_y;rxMIC5D;$A!&+m?$(u_-^|6E*wl@-_5+nK;&-VcdXN~B_Y{JL_#A4hgBolC2zV*<eDd(jB2v&s_c?*CH&<Z&wzFpWaMR{uIr61nW$5mS$L4rZ)ZJ%M%_=v(q$>K?l)yCGaLt+2(2oiV23efJMIKj0hPZOyJ%hKsl^+q;l37R_zL_A2TX5_6si;YAu*K9>h-~iGYzChH-sIgu{=d%Bz@mc}Sg_Wd1;$aRPfC}MQ(Rm^<0+5>&tvuMoMbn0jHk=JNqaZ};+Zr>VvBqTpI4VT6U!k#o^7|a`Fpj<k&f`UVN6?Q^ZV1rZqaA8H6r3;<#8}M6KnF)LD6GNR_W5!t_1K?~(sDRbsFtwk9rXLwn*;&<tNqO&Ag``Ky5)bmAQ{C!Wk9E@-X06VCT4jl?1vKdHbjel%O+JyP#fsu{Y+zbv$U5R-paq2R=lXZdOFH}$xwL0b<b=!PQc@tyZq(iv9&CMyp`3lfj~@Cq!PZzKGrOfC+dOXiRn~#{}4HFZBA}o*NE=jIX1ok)VB>TGKW^f9)A-nFJJ>Vg2)62$Now`Vz;h2!0DRC7xc4xQ4%EaZ-O2&s@@&UMJs6<sYix?%6f0jiz$sZo*(-o5LOY!fs0Z6dgOxfv8e!tfry=S1sk3a-%3^1p_M4H@rGs^=A0LBvVd-N0%9|H?Mo1TA;PkM2Lo>$QqL;5wlpNhP8q!mn89icU*SU>>M;Nu&WZIGU@kbWIVDH1_*G%f8C3=D*uMm^9ugowG&~IR&>bWM7V=nGEOxB^IR&znCh&$OyNM6Lg^TV3c5Rd#?K&cy8O}4Hv|Op_NOPM7unlBM>FOoa^J>+jEk5z#hl6r>o+I)&4=^GmG(tt{n{_tr5e2!6CSA2|>dDK(VqJ&Ij#v#;7D;zLPyN>%ES?IDV72Bf%(UyztkCB-_*MCO01`&x2o0j@?ox!~l=2}+HrqR=_9PFS_mpYz)=)qMPIHe%dnwN`n<c^*ZU_~*^J`w6j!mb8bkCxP)3l^oS<wE>&#ZH}Aza4r|Ju>|@T!tHY*%C;S_h_KR1hK@GtW=enegPzdy$tdd(mu>SgD|q$U+oo>I27IKYLImtQfc@B*V=VS((^oQ&JgSscRD=(xPDjAhq38F^~fo+8m<MWP(t5qobV3?EKAzkpds9!<J=smlY_d;H-%(k=55crtPA(p#>qb;^J+EQmrKL*sLHaYF;Gs0aFuaQ=f_E1!YPo+8gAPC=fTnZQ0jZsA*!9T4Hk4XKbJumDONA9qDzcA=G3v_?}F#j*$(7<;KJ{{ES;Th-T+SM%u98A(eoUR*1Ov+$Ur;u|zGU1clEG$C%?#o3ZbMKznYLuKt8ER0Ua)DEvvEb+wW}|7vy>Dk#kxiu`V}yj$SDdUc+Mu_RdL8Ch7Cb7}sFtZsvDnhc3XV~NNEBa@@5a)i8QN&2*6FtJJhD=s=vL65Bz+%WK<4eO7nzpG&zb2ZDzKNz?tn&p7sLjs{Fm!3P}l#xXN{NgG{O-{@Ju$1Cd0hsMjg!q}hz|Cqz%v?hOaBB(ut|W!ph5*h?!h!;YEeP{*>kWC;ZK5fsnl=*XVU7F%x?2pni1!>EK6@qg|KS*zgG8az5TvK7>0mNMNrN@@`ye!<@{KSOiLLeXs`!15zSkQ69(ajMpJ^=4$ig3t)Fc&@GQ!Uln~|{qn205WnR|(!4~7U9tjl2E3=XXLJK?BHJJH+yTpB(G;G%;dBn)pI7GJgLLQA~wfd3ebo|8=7Lpt{*7}MG#2tN*Jrw|zF|8oVsKfGTm*xat^<zdH)VIZd0roaOX*yE^Wfo+aUQvjz_2In8|utz=Xje<1g<`HWK%YVx+A;T%;DG*Wg^?uZ0aD10$2yvk8T!}CK01n+;EpdIk46e{1S9+wFl2a$+IRY@4VQjn`FCPL3ccdm{u(s^h0D}FPuWX4Kro?Js4R(T@R{6dGF>0AKnj4}~2Y#W5CwUj5?mUG#PHdYDP4OXcWN1iEtQYPh;LC1}|2eiJ1c+D^LG6g<DJqkxLbm$=5ro=!YB)|@mX#fHc#kk<8@&o+t#J0)6{b6QiaN9{OM(!JessC^u1SJ`8)JZqP+m`!=gOb{!EkA^$7=vXYWUaurYfKVBUqgo_psxw`z!Pkezv#FDg{>%xS7E2vJIJ(CQ}sG>WF*E!`sJl;XU&A|8XB9V;Oat!v=YMMjzCjtkQKb`$p<Rp!Tv|&NQ563I7F{$bwyh$(2a8oMEWzg?bM0d*uy5ZJiJt8o!lLZ&$)KoX6Veg_o17jnVGy`!!=0(42r+-vm0*l!hbyJCGPU+C|Gc9*XYJNNAdmcHa1nu~GQ(YVgYBuz}GwuKbgnz?d>9g`z97!N9q&tnIni+{=3IMUjSW22CliVW!8Sm)!r+rDD7I-C<D7uPgg!^g7zi9H<L0Luo05KB1vl>|d~Yy=n#{p2`^JJOvvp3dWC$BPxo)BSA|_buyBQY9OL&ER_rQ7#5T*m3nmHL(BFBA|I?oD&3l@PGT1UNrN4bCmy!J@hJIZqlrgf+o2=k3@1|VmK5EUU<8}%40sz6Y#+b!%%U4%Qa-#NRAnQQ-M&x;+6KTgr2c!d6`PM9lSyl_&k}aAeaw6?$Iq&XWlIJNrNL@8gftWsC`=$$>N6I1C!Qa^iThofg*>BLfU|QHgJD~B!aCar&_<K8Yvlj*AVlDuV%GRFLK6AMlReB%^FkW&JbGgVnMZ_}THKczLp?t5&b2<K##^OcvJ2G^{*9zn=O)q@xU03<H=g<(XOQxImKfytCmM}Lx<o_;48n#}kbxkb7D!1)RWixRyuBAu;V!wao6gr|o+8;wkxE=XOV0#BPA(aOOy(ROjhJK;jv#5)n27#(YCzEFfTwQ3i_s3owZtM(DrugBeet?*!q%n2vSu($o5gFIZ^cxJ1BY*mPOJix?<EhZO$GuPS*(Fc-8tb;A1vmz9XnIn#?6K=6Q|$79wz|tq@lhDE3Aa060fD+RaQGj{@=-47?D~)>Fv0BzG;0E5UvYVFc|t|bi17du~ZxB+`<Rv>spGCv)pCw({&`KbCb(4K3$g?k!f@<@k#S|3aKPqJZqBeoEM^E4|?j`r>hQqXp>u`VbcS$6(9=NkyZ3e$V-<tpqAr%55YKkNVIRIVK6|}Qo6fikv;6));K*~NjSn4Wf~brE6KN<nlR#Xx_zdCyM|p`_nt?Wz^`g=C_I^eAPQO^OfP_eRn0tzXd+uo%B32T8EYE&A0_7m9hH~3s(cx3QtHs|N`6XH#Or!zlRHr_IZKCVAvFRm{zCSslkm2vgaE>ku7qqU@a{&Fwi%aG0;wnx6<cgwb2yoo$My9&0lJ-MH?0rk!TVe@^VfcS8n400v?Q@e2?+7H%gAIdX|mV#5q$?|7u@h3UBjlt`e-9DK{CdfMdhNhd}|sW+j2^L5TtmYycVSpiqm#@d>*ZpY^rjbQtXX%tDM}j*^crDmo_t_iyBgDYSDbOOj$(J9#?7J&*E;iBC(Xy4Goe?lp7xEDAmy^o;%9Swz&9qJ(eoNyM*CMBLe0A;`H)Z#)DEKLv~>l21H<W`l;l|+#^P)iZBK)@yFX+6SMhA*~4@B^l;bZ?slaT50L@1=N}D%9T2-nL}m&CQxoNuT~9j_#-e(`qaVOVwvJiS1vPJ^LvXS~>A{iYM>Og2*BRcEQcbXwy}Z-ZTa$wy-)17Fgd*8#E(dsR%%hWnp7e%qYnX9Oay9`p%10FjjD?REEEGfa<5Rc<M%D?ruMHDIBwVIw5}j<2!&4wqjwO~(#eYW#1@k8s7$cx&9yud)nnn(ct*}r9g7r8bQlX^~F*wD9LRDHWazLp?i}D49oEM<pIN6>+L-M$i_&2?|vy(0BczD7apcieZLtL_KeWdevUd0s17ze}}%L_a`$pZV1X~nmpG!py<_a#$JDmU+>!ee`X^t=XrHOLk9dS{>YMz2!3{S840PWgj<Fl@F$mOPuw@w-3Q?n{r9(IMH?=mvrZ6W~aWnpR5v{t>}7$q|Iq_R!qkI^SdxD<qrE9%-tWk`SV4E&BwB*}iC;p!O>h@)ps2=B|TlHHpcj4x+w3eg&k0h2-rHrcxzK9Cv~c2g1qF&$I$t5>-0|`d;iSV2lk8<6VloGH_<N><7XcV^>RZ8lWc|7)4RW=RJ%f2**{IM&{2(Z90@8kMkpnab!qHRK_NX-CKnc20xyXKfLzkyw@}E`u|XY`OljZv=W_MuYF|V$O@GhLs|NoX~QQ}(t^o?(5)5~COtc|8ywy5PYH*2Hwu#F+vE@sqJ|1lf1-?TY_?{L>hW-|k#uhCiD*A2(J1i&4ms%a^thRMjjD$rWX3g5nEdNDjLV-$+%Y2vvT4w^<eNNw8v>dA_u7#}hZpdL5W$eAzYc(uILvhh0?_cLix0Y(rd@Vz^w#nF!U8Vu#2%;Kp$(-fv>+NGjs0L35ok!^G!ele(Gf!Q#f2obwhCqVDE+T5!Fha!JKJXspS?GZ06!qb`jW!jI+j42Sf3akgGVF*c%62F+hC-c$teq4pWO=NBnYy$d88qyCyeqrolZd+*j8Kg#fA_G#&ZOChOO4G0b`bQZ4tqh)IJ{<o~`iU6;{)bjuH`vCRD>SH{{*$;21Vz)>vsz#4>4^QtHqMl#POd`oKmMLFn2LnodzD5hHFTs20+y9~=3VD3v`a&xT}NeCsGcPW6QMTJe-h?d`UlVn5*>42p*p4*~Z6B&*wn;K`E`p1fF3)Brs)47IFZB~<}%-{vwUO~|R><CsCqFc6FRN&pd$yv=MySXp>$P97e!+d+wDbjT@aN+^4t5g4=_d1M_)=owGF3mj?^f)%UeMc`wz@`sA9KJ!-od10N?%V37S*L<J?9y4XVkP7kzQ(%vQU=Lpq$Q95x(;#~1=(iRo$2uk@BL)3aV3x~YwJ+^adT7^72vrd%3YXVcw~{%hFgBR`s8AqBHaFi$FC7gH?sNH$doU?>h^)2a(Mrrj!vQFa^O$Ud;44UF^W(+8gu}_7c<G<cCXTM5{4{_p%>iLzI=;AbHwLi6pT%_3x^s~kDI41J_4~6B_)$7GoEx}65D!I-+2X>6MLz8*4W-|c)Pf^7Fo`{M{EtaZbt30%Qyk((_J&y*>NHTkI6e1`b`0x81c;D#?gNg@h2|(C`s0II1{61!<a6zy;q0?g3@k?~J>P2VXB{&8-FKD`TotWZvr$|Eei&pcR#qt3`ZjvUN5mGTbDa|rU06*m9+yLckI4gmo#qch1C*2MP#CWujS^r>2P%Yx`?*RJ&zrX}Ux?Y(<9rHtk~ny&cYQPY>CHO8;FyE4PK~Mur5vVX)v_6o`&kh!*4TFp+LKm^DFv2T8D|?@9gaAwrP6XTlI7o&6JTPyfNq3yS^%biqEi5aoD}#U?t#+H9ShwyUWBq9@5l#_=2k&3LN_aX(5{r!`lF01Ws;?Ti0eRwVg0DRRD8`dbinz8+C@(3qeGKeD#Z~SP%5!<iJg}bB1<KZk3LH!6+W$Pu|206tRYt_7YD#6bA*=8SAZ>v1*{Dw7~=z67!4Z?BO<P1@V)@9WZ1rlYhk|0HRNJP=t88xShPo5ukr#4qwLN=_@hA=9fTk%sc$ZHlXFWt);CYU$FO`U+X@~PC|D-hHb+e0QFS7%4#&!&x;l=5%e6Uldgi=~ZY85Y!6H?_Ciqa6YE>1YP)l&++}4?2R0GXJYsE{bDiHnXp4Cp9B<$FG%`!HyGHh=b{&yRwx603~u9zD;Ij;p#0xNDEZEBweE5atk1{qAbgM#%Q9%@Fo)Tidf!ej9y2%-v`uare~B}cvN;l4Z>LhC4<?c23swE?Z8AbK_PhL;#`yHe<j)1%Cu$AoY3YN-W<<-t+9B&?+7rHFfK6H}!{Qoy{fC|A#(_^W1}`tajDLE~7BW-eV>>Yo6ANI{Nt>FaI{BLxjDQMjvsdfue)EC_=#D1)a^87gr-A@TwuvThncmw}-vn#cvjcc&*hG;oP+&KY;<JLU|K^|(h<3B}z`*K(yxp@Sp7R8vg#oGzGJoATPhf~Uu?tX?MQCAd_W1{F(BzWi&wf-TX9SVFUP^Hg^Jb`*HbEM#ox3hQ!Ofa6})+EdX?h_(W^dbUpEi5bS63(y8k71B~&o0luQArX9Xm!^d0VWn*2S%<o+e|b~iu-Hn0%rp_GZPMfa7w1gjxhkfFF~`x(<wkVemr+;BjaFB-n{;K;c!xNX;ihJqqv>tIu+9P6-UVw2Af16lX0UY9dd@@CF;cr)bMnv=(jk6Qo(?WVck(sBJlrAL24xsSewC-^<a<GUem#oRauy_=x_po~a$_7~Kcu3X@im@R8pa!VHX@aipc5P}u6A^0Jrh@6t4Cbx41x--ABe!!2LM;L5W)SiEJT~FhgQ{$8?5f}<7*v}O{_+c=aYxh-JYTQ7%r0n)qPomEgO&b&?<trNhUZ6c!gxVP50~IwA7?XBLRq)z|k0vC>Sr@mHk?U3!1++oMu4|KSWeZ+39#jY%l2iDG*e!w*iWLq>r*<>;!*z5C+m4_>6r0(g8q1Td)F!@*k*zF1mTN7dH-W1nca)s2QHxg`hYkjFqB*EmZ%@XZo{CES?)(Kihw&<f7=XtMR{-FqJ_z%0%miIFoTUcnk41Rb2<GwCfd1o|g?!|3AO!2ZVlx2Lp*<X`bkwxN7z3{Y&TMGl8Jvs|_C(B_BX2Fs{`<8uK_8{_p=2$DxaZM8>RHh7A`coDy8R%}0=j>89N=0lHv7TU`#T&3`k9;PDCRqX7@M<$UM#62x$lAVVguJNBG7KF$8$6GUir&)xM)P`;E`d#ykJMT8hLa`>xeIFz9Dvt63;&XD@h^tfq3GxXt-^w9lQ9xY{nkPH$`&8#rRB)x(tgpby8fk}&EB6#Cm)p@G!_?=+oa|qKnRaB#L2M5EHqFJdIfDZSYLN&KJS};<j0Swo;+k8c@kU`;C6WR`!9f&KDiv%662`I8stismj4{>?FTKXgy{6~F!7d%FH@Xed!Q%F?gAU{~6OQsM+%S?O`&PK#O$}N6j>Ucbt4jv5*V5;y2`lN}@3JHJrM+9PPe15c)ylby<p-%iE99mxY1Yl+5iHGesCz)+ZtgcR^EaIc}k<us$MrMFf^f2h?w<9NX3q3A_naFm>%KWC3f9SE@o>GOA;{XYJ^cF4~6VSBI{(bX~7;{%bQ60o2EkD|6N0-(=cb^S_qQ+A^s*)u<I!cR%=|C&^JlF(NBVKcR(E_9_8C4IW4hD{WlHNLHq22^;&6LjxNl&*bQab7=UD7l4IJ_E%cIKI<D%O+2>v>1FRLV6p3nCa&G`=yvfxIJoIgmlnEW%qYevyi1=Ew<<yo;muMmKW&Qq%zceGAk>CfIMw4KGfhX4j;at~RVQca2@R+rE$3mRHPC9*Kryl2~h~Jp__3d3Z+BK)@UAVE<-IH;66)PDNsCf!8>6*Wf0oFd=ASix@wN-vpba-_>(wr9W(*rVdZ1V9ZV|X1pR!3w?$kw$J8d3@)dQBu@Gm>k&2xFa&LNT<aVD0hCJSFIsZ7107TxR4$df3UYXWlKSoU!*Fyzv8Yf^K;b3m?zK=$&E^q5tC?lAP)bsOi*?B{wZqnJ{pLyLun$j-|8y?J&<u4CSn!c$tjl|iL8Hj`!j;|YC%zV_V~?yf8DF-7C96j?9nxw?ugM9qasg4f-DfS#M5krV`j4~}@X;{UTw$PMPcAI}jG*Y~RDk`!QQhhOAQ=5HbI~GOqd3%-Z=|GZ+hjeIx1yRg_y#&4$*&fCB+2Jzz;M_vU*&)xijtzHmF>SqorX_KUhGRny<8L$=Td=0S(O$rhnE>Y>a<H(M<#y2F>3oy(Ak?!9|Qf1!6J5z`5_bHW+UvsWP5C}^TgX_v7{RVZcrux4(20@jwQ82Uulxe-bYiaH1Cu<Qoz1<2ZTH6MUp;Q-B5Qe+h|5Ry*vW`h&i~dwirktqr&fnR`26}d*W<AeD43aN3DFxtc)knxZ?7azb))5ppCbbsfEA7VZ-kK;zs;dioh_H6lZ^dQju-NMGLF@?KN5nHD<5y768l%_6ovDIcrxLU<+`(N4X!aX=OYuu|=*4a{<8d&q~9~m>z3Al*V4TBKGYyjAd^mfRLy*ho$qeAPJz}^)dw(WW^NEz3ZXl1_x-O<IJv$GRPL+ewPrMFw8BMAFT~}6MTAeZ)*#I3oHsQgDr%;i2vGPNE}Vo2nNu#_T6FSfZQ~e{Q7)=&;bp(ltVHGOAEja?(;Hdy(jaLaNn*&;Cp~~#a$JNuw&40cHZDKIb6644p)2zkywsTyT^I39{G-7qrO37&)Au{-2>?M;B#+!PE+B#y7^qkgKN8q?8;xHBf#)v@)0<-MBX2BWKAn>Nad~zB=vHY7l};#o%qmC1H@FzP#YOX{ju=^&l?)6D3EQyG!nGMgUpB|W=NWje-3X>MaaquG6jkTf6?iR@R#ff<)P;YIOdC*Y0xN=4K6D}$Zl*lb!x<gKChFBu298lHki7oZf}N;&X8^F4Z_T(0v-(!rSme8>gf$4ivS{CJ3YH)U%2bR7L3>u8vuNO9Q=X6|Dv#(S8d0WiJt{dn!`OH<7RE7Nk@SU-At-KtXw@X;Ezcwz&;a$$K*Y4)l&EZJ0Us<mw2=g3iXNu>-(oKgwk(g2&I<{q0*M;G1S%?fLPiJivPS7)D2By2uHu~9b<}NzLQZFyT{*W6eW-cH>Ekzn7*lh&FhH%B#=w6`uL1c1Bf5;b=KQL63Cv2HboM>+8bf!?|6cE<$@#@#sc)E**s(BVyUmv1nNp2ZEeu{##QW0GzD*kQOdTVDM)Bp1w1OdaOL!>27rQ2fkNmL3W^bs3kG>&R9EpD5~Jk15Oy4~mCGHm2S4ZB3PGZkAXz5&Fe7g|RUm{n&lOB5L;?~iH)Q>x^EFF+nG*4p#V|c@MjI4N|Ca%e7=)3-wy@d>zP`tqHCq8tP|=dKlew6@qxEw48HT7*wq~Dmn~KbtLk@Nnqhj8W21;`5&`p?xW+Ay_2w@0n<?#p!)Aaj@Lw|+yw;Z?<AwoRX|3Y=9UAM4lsp|H(bzdm^p5$nFj)a%fiyI&Wj&nVsS~VNcJjxdzP$(j;_itNH;b3zArdM2Iw(O^~!Io66g(8J}bgun6oyN2mx78yH>OKom*M98>X8{fb;4p`t@ItVdvS>*MYP<Y5^e!7YzBHG@@@uktD<=!<8n%E7LFe&$SQ8o6O$jStfV*kI4N5Ou!gWsQAm5hH$w5TNJ+YGYg;LzxcJLzH^u%P?l?wZy440T$fd1FRWa#*1v=fuz5v(TWkQzEH7zogDv2oXPPGlSeyVei;r>qg}{eCj(qaz?(LFAq&Qmt~zQF1vX#;&E;5=xOl(IOj4vCN36E(j~8JnFT}ABT_<#9eVEsh=Aa*zh`Tj6kB2r=h#J`Yd6UcUP^E&`>5`bKw(OE?D98lMB}<FW|_^`w5%Ekw3RUdGXkYy|XSbEkWi@#1c->ZlG3@W?*2T#v%su=-9XG2Z%q{VV>faoxf%osfejudq9Re@6bs+(>1NJ^?l+8@)}$;M?_#p(2f)dFHzA+llgpUtIN-kD~E@qu2K?n7=(f9ulMX!G&V5i5_RWmP5dHz2-|4r!PSV|a#L^v%Ie9>Dw)7j{OV*`xQaYUZ`~2lVE5o-SIQ&2kvL+&DI*?$U321?SeB(+je2%53S6T(lze&A>tF1mbrxDnSp7h~Qx@lk-zE)Nk31e{V%Ohy?^p9MoUiJ4L2El4;5bwyzS~|26|;ob-$w-mVL4b%89YlDS4wrFOVH^D+Y>^n6^QT#C=*6lz8E|R8_5B4?-+)1L<ppxqX&Yk5Hb8ZBu*2<;XYDKv}({j-JmfSyg@V~Nq`Z$f<J71b~jiqmuCJDd3FC~Io^=)fRG&_i#}L_r0~cxcjL<<x+82FLnP!}?UrHL^{t@LbOjIKN+L!-4hvSiF*Z>r9Si)n6EX$VZQFEhMhOO`nZf9gkHYo4_zWSd$rKO6Q*OGIG-RIu)_GkSzSAv}0g>~4`GKmL!ADWErf41PbrAcn{8Wgp8WrTECkA}bu;!G5@}WZV-6x_A&(pHvi_SzPS(DDK{K<_$OD{+XUN*^v?pY8FY5D&*%}#iuA2Ma`LZaH*J5Np#3l6(UBYQSAWzUlCiDIb_Zo9LtXpyg?Y>S}FQkcin5+I#v!F;vS!c`|$hUM1;0bVjJlho!8teh7yM0KJWuuPdZ!MRsTt@GUyV?GF3#)>m9zVNFNDvJLL4Zy%6UC!Rc7)1;{fxKR<i3M`mm<EoXEeOmn+%S)JQj&Z3(bc0&=XOk4^USUVAt|w<0;+Uux9}otL)RZStXnh2{Fw5E>SxZZC@^75z#55f5|em*$D?aVKCJ{yNbN}Mwl|Io-<AvwjH_Wa+WK#pui@jYrGV?2{q4q@e}BP6*QUM~6~LNw_1e#zliXfB5<oIN<{#5IgS?es$p>uV^~+(($gHnfVxsOXS&-)252K-na}%LsL0!aU&6{JuZvqg&1PyF%##uE3$0WTY;h0ZL+F66HFQz?{`?=Sc@jHs9iNMH93)u7sjj+s&yHy#9>%z=ZXb7m%+-gev<<H0cL_ilRXKzZ25W8PRyg(i+Zk$Lc44%8`jotl!rl~m<vDQnY1w<o7$-cpT)0~5IvzD<Gmh7ruUoLS&KfXvR%)mc<i(s~nz$%TOUs5Bk4t1mLD?nI4KDKdeDJZ>{YuRd)6`;8QSN9kpl(eWVJ0PHQ)7C}OD@LtepA|jl8$aC<T~=1=`Ubzd11k8UnC<$St8R$8C{x9E*K<o+Z5y^4Nz!#aA-rR6+oA}>iQfLNErAk<2F6P}*>`J3ip>E!Wk8TD?^~5!%2EqRmu_;1qFM5Q1I;oAtpAMMZ>PR<z_}8p#1d6+Oeb-;`Lu-!a;H93+ho~HhlyATQZAa3dqM%PlvuXyn8VWzN~;=m!5!((m}+QXVi%2F9U<p0-5qw%jnZM!gpEoym@pZIz}!^!J2q=^xG4-4FZt(QQ@Ihj;=!&717!lu{ZG~qqkrU(UzuHo*@^{D2&xu#`k6T2!NUqG-{m`n+ylD9a9;-~NC6Q{T5iRX#D0UM+<#du6AsAg6?mcKn3#Blwgp_hM?~?}WRA_>7B8GE@yXfOp(AoHEUpZ_zM|*=3c^Q@5OTe73_5mz;zjl@nY*Z6(ozCkX_Fks6pIBR8Iq&a>7;Rb<}{%M@#7uABX?-1f*Idb{#iT-i!PuSni1>3W@RO&%l020bDC-VJ+5I!hSVUJf9546*B8R`nKv0z2j#kJ;;=wh9E~LdsKh8MKJ#b(GGU;Z+u0;(4wEe<s^8%ha#lQ_TEud`v7EIp&-YkuQ7j@wY+V6=u{;=ML4o))_zP;(?rEDO#7(fijt|L!@vG1Aziw4oW`cR=*jV5^AIQ$)xvJs)mGw&UZ#rGsi<MZ%h!)(c4Go}RWy0)N0i|(}gpAt)WrNRmgdFTlQ#%Bxf_&Ca=frU-A)UoMmoN#xGrwnnK(VXi%v+g4f;;c;ji(*y=MK}03Yq1wBZ)~?bEhuG;zRzg@|36nGL0DlAZyMVjGH1bL|%dOvOWgqQthmb^sk_O=}1;im>4_VI|K_C<J4JFIqL^GMJv+k>|e_uqs(m;C?@H*>=&}Ssb|JvkjQV%6^B&YNQC{rIfU%)vZa87SO$b1q(nd`e3X>+fd<%LQ)8~I?3lyvQZbC^ok7h@o(pV76Wo<Ofp98#hUFJk-P7%6DcA0uk(k)Ocef?t2_9>C2hI}lw@xBLB}n1?OBxt0&s{rpd3~`nz(^E)p>D(?-ZJ=<=4pE=HwvOBH{}ew&XNp>v1wku#R>g)63U0i)`>^n(NRHaY=eE&yhNlzrL-D?giS)3Xbjx1RfWuk^e$Csgc+pM;bwrp^{zGodj%<!Q-_+Az^M(5L2eWeVxM2b*;FshF$iLQ139^bUlYg}3i$y&oEVE2r6yDUw_@L>SmG`=?*Y<lFpT<^{z^O5rQ$raMNEd}1xCCpOoBCQS`%u3eq6n-LVtO%I_v_|5(xOg)G%UAF-b`Lvnkz@e1KNCNd%~RI_<96(=OC%3||YC%g~T7Gifp-QM?Z2{U)6Meo>sw3hw?`^xz>?+i|5&g#=kkb*^x(7(aJYdcL8xxKs>Pr`}E}2FP4A0<Rzt+g2n-iZ9R}5ve8GEK396!wAfbh?v&jx&FJJxG}2}C6!)P0#v~^7#~U&wfFn{87XOBdbnB1BPE7BL0HkwDFrE;fsb}G@HzZ%=qzopGWx1n^w;B`5uAag9pYrH_bWkS7mpFgG$WA<@T4OtVUzUAC*&+n>xdsiP}JGtC9E1e0nOlk(XEmmAM0CDlkM79g52DP4FS$_f(=4e$+!tYJ{)e*&*BCs9$2{sd(W@TP3FQEYYCIaB;#H6;*Jfn%mEO%G=sFrz3VBXgVHBT4ME6a4kCXJEN~4QzwkFRb+vT8((2i08sHWJ(SRhd(*k>=XPo&)RTZsG$~A3}o4P#Wu^KnYNv~R)ggQsmxO|IXmH+93y>HUPA-eXTp#%O26=q13gDPPJ$fj$!d0U6hg7YNMQfwDADZK5s`;Hn>6VYhc7;SWy)TEAm*@6EQy(XW<#BF|o7J|5-irJv)1w1g7uPYlplxbz?Du_kCA|95aniQ|>YV`R^Z^I`+o!m}{M%r}tEo8ThAsm7(05uJqkOq)uVO1GNGorW*j4h6-EM+$lv%!*tf^Tn!GpZWRkEo#8H1BzuKq=D8;1e93PGduzd~JF~#P-Uw37WUaQ0oBUGcyDDH7txGst+=?&~i~Or=aTTP_Bpb>q@7oEoya5yf-USOhK-HC$7CbK$2nfi#~yJf+OM7Sgr%7`?yiGz!;|BI}2iXkKjvd7eKm_L+$WgIeMJ_Ox$jVE4_;QoON0^ax<ZB@I1Ca{nvx_?G}m|R}8C0p}uWK=#s)WfsIE<#za`?1^!*25bRy2p_WhDe@XR<_J)HaE11il3q&yE3Yn>nN8nSC{~w?eB07Ku0Q$2E1t2$i!)#idbDenf2;x>_mr`ko@gcuoJx9bF$b{f<1p>pwQOsv(&2sU<7-5vxhrCPmfYQn~ME`(8VS6+f3N4LVW~wW`s(twnGc|YVQR)eSda<%;gPHSu7bfC{FokbufAH5gn!IP7{jkvLn4h7xOy4Luy7BJhejC>uA!?ArnGiI%SX*gs6@IGU6k2`!pbkZ@cR+J|{nf*kOM;=c)=g)tRuRh;r?REP8!%nQ(?SeU0E^pUue$+Si7piKsH*kxjkO!+h2wLo=vU|}y7(1GUL{~TWT!di3#_Ejc#@oL;SNJ?kz~_FQcOWC)_`_y+wKoW?D{rSG8}BoK@3YAM26C;iHXC;sm7Q<>reI21pe`AgmlE+v!q8i#4!B!As7JGojzAPel=Ys*jpikC&36TNB-AaN^_?WC>okNV8gYPLL_*>no3?m0!9s}CoL{b;6}T}NOrUC7~AV<60)s)Yg<P*{o?-uwoWzra^Ldr7r$-bpoY`6<iGZ-VVry8P$aLU-WT~3s-Qr{wjdQU4rZ`}K*6E*>(BzwM}+U)XZN}QSS_|;6t#o`t{X<RQ3m1puWH2>!cg;M_pPNzLD5#cHzyE?tVG*1It?Sat>VVls?I0%p%`~sy?~<!Y~ZGE#;S}81JuSMzN6=SkD_|nod<lY3+(N*A}PK*?|8$uGjPsj?qUJ?AfN?h=o==)do`n+B=Rvld`m`RM_Hm1oi@7zkDruAkN8|?@#Qqeu8daclx$VHK=<fXYS$d+5Q!iiBnrpZNMKv9BrQ-wfkV5LRr(QnFhQh_<}${A?zV6CqHW|M!r&&@ja5JoS6Dv8CaEVw(B=zCuzI)OehmPRM0;iVG&g%f0Kt_QU`>;FYLU98T%MqBON0<$!4g;6TL)SGB=Qky1*Zn(2$?X+hyAu*U{7JU)7Dm0D%)zA&khwZ;6ap>OwA*upn{L4QiI${eLlP;U%i~WP1T{hhZDeK?hgWiOv<1&{!wD}WPnSja0HkDGZF>WHJ+U)cz``10ie|(A&ZQ-6`q=JyAbUON42(43VGO(&_Ch)2)xYraup};SUE~z_<eNU+l1L3OT4LVzu-}I^G|jqj*+av`6x~P>r_zS2nMo#H4e65BSonVCu<T}VsvsPL9DvO1pRq5JxNwk7dPA$tB0t^xMwkJZx;M<_#f20nc9CJj$-j(E}Azedc2+*)f0gd^Bc4i7ks|xUIw5#HEvY@aEg}Y?^?SDav(a?<-KCX-R6e5m$kO?KMbyiG_oSCFi~+PIBs!MPiGenPvaOsUUg`_BE-$j=U2VM^#xu^gXwR{&N)cYzkF8F>qnxPQjN908sAWAMDaJd4%$??>znJp{hJUfNAFz;l&@RubZ<t%wR;$1;W=)%R%N^J26Dz=Damo(YYaBt4I)Uv(!=cANC3*2{A$R^6fwbZZk8U~gaMQIoOEo>1?OjIbE9R;doT)6I?f~#hYVrbag#5l(%Qck^jB*&J0z>GB1j|*)siI|1YgKrG?RQ(F(I5JURWm%?y*N9Dy#+b2eLlDMxoW3Sdi7~e^J%GyE|g8udfNS;Dw@M2>X&qXa!<i4@!_$bdo}N64BOcs2&P2e5u)*1PYbJ38J(~F&Nfum}4D#{xnu21#Uu6b}^F=$B2)D*F|aCMXw0zF{fg@{gVk`%nd?UG2NXK9PpMPVIAK578)A7vx4^syURAgblK;btxl10*LgCg2iY(2$wp`eU{-NlZPyLm0j|Me3g7s8F0d<wV<{sL(kVWO$Eo#OF8&%uk_3TSiNre(q~{Ls!jj_3X~?_pVC!0*N<a2MKJ0`{D482~-ZslB&RCtp-{_kyf4(88fE~s6-+4UrzU9*p=+vBG6E%vjY-(Mey3YflHbFSluTk}QF2j>D<s%TWTD}T$BxY=AotgVkm3DtH8Lm+oKU^_CZV#Pm`)BgcnZXX;bnOD10Rh&sn=TM}I<~0aQn`a{jDBZ3p${iCX8mJe?VT1WOu3kJODSbasdSTvXr#KT3ci{+j{uVZlK}kNucLJODA`sh8q15a^%Ng+Q@9xSv-zj@GFMNXZvv2{kuo<FN|@0~{EnINBt*yK3kS{gyn&m;gA-+>6G|+`U9rJoDX(S~(YDAR*eqYD{|pU?G4||B&G)=`$E6=qm%XEgkh18n0H4uIj7lmQn-rTZ-JeE>6iO<Q8bN0)LJ23Ov%mlW;^ClM4qZjPt{o*7fL=XPR9qcdSQuC-6vIQpDZ+xnG{CD>HsRCkvuBvKYZuxITS33*?5TXZ&(98H$JToF^CQi0O={1PwJc^UOg_})NQB|Rz`=3V!K5iz@7i5$Q3VQ%N}V2D#^}+xu8VE~F@gGDuio9g%$xx)miMyd03m>mqtGL}HX!?Xpr|(0i7PZzr;(CL7YPZ8lwwjllLG3&RIPnoR$^_fwf2?}dUk~UCIZr<SIJ}_-3<w&eD41!Y+pz{2_aM|o8?irhK(uH^+7;@fKY<CF5Xr*(uIMMvhW%s_W)rq@Q{BSViC@UFPB5LZISm=1`V;L%cu00GW5%(Q}W~|5~rV(PD&HP*;kwu<X@@bCH)cz5FrW3pVzkW;zb1oyjf3^Mx?jfRxPV~WEh=Uc4X<i*yJX&$91~yzp-IIzo$%HMSQR5j=AprJMO=n&UGD%z4>GB$z+!Obm5jXdv~ueZa66qO?MFIxN@{=iNRYpjn%`T?5~+s-?u&}f75ouQdzG>(M3<h0Tq5&-4p3iM~7%cWPzkuA19)KeIk;JoUCMeS8XCF0>eNM6c&_7Wx{wg5=VkCO_P2Vb`rn=PvRe(7cvf=P&lV}Pedp4a2WxKD9h?l@dV&`@rwO?@c|;9$6!w0QqJY*$|`1M3qd$7we=Li751i=lIep7>30vB0Sx%+p{F~WwZ-Pg6g!GaW<A-ksAxE#NCMedkT`sxNmRgtL+D!pXJ1Qw4=2(+P{^K5O+sD*6RFps(6X!<yyZ#lq$c{allyUP>hpB?Hqj}E)Aatr=ctd9#B<|=GGQM~U(=adY|@Tf+0oGX$QZ&LQx%KU5F$&!)9QyRiBkm@^P+&rvAaIXCfzLO)@j}_G^TPg(M4;Tq}a#RnY@AsX5No6wB<fGQe4xJ=%29|g=FD`<_2qyP@ii%?M6%u{ZZ+Mgcf3rRD_&%Gp;!YtC}=MHl!-I)E+SbyJ=a?naHn{c819nsILdNFD-b_15#e95{~y$vqMTu3%8wq&5~vHutRt|Vy?8lTa)T6a>ttesCY=&x4Y5J|MOFYzN^M{H2KWn+lx{V;3?}T*is0Nv*@b`)3F`%TV=VuCYsJOV7WQ{cfbKQz8~W<2HurxzJLMX1d*>8p9Ga(o04v1k{xYEvjN82X%mfZ5eP%E4nnqt>QzfSxAb@8MOjba6p=Y;0^IHK)4oOe6JcO$Bs=J6FcKTJfxK=8Akms-8nb3Xs_oOFxD>ij1&Ey@kY6Anc;O%vYTuv2m!rk2Zx&T6s(A^!o?gwkWhZLgQqc-{Dj7@GoV-9KOLS{u+9iEYu)i55K>)X|xQeL2tq$Cnv~&Z+zHOKJ>veAN`x^xk;zcA;+d&QN0FDt9&;o{If-hw7Jc?(6qCPo#Fy;1_zsd}^q^S}}k((d4CUXP0v4`xcrHdv2dVBA#@JqN%@6=bKy$Ekt@HrOduB1v=&rn5#bob*)wbKIlOK>LDulU`tiJR#<Q8E*XItHyuzfDdW*sppJtFB;H%i9|gnKR1y<%`$3<HR-G06HIq1PSG1zpkXf!B-MR7BFL4%IqhYW#6luQILm?*QKF+|I)`AYGo~b9otdekoI@PjCjL}6-6bj!(!jq&REuv>2$EzdXlbnQ~F=NT^TB!UtRgQmnmqGVDILf8y!qfYr+SJ9QX_H!8cu<x%$RpE={a$XrnB)+$ya*Wh$@QfPchXFW*aoC5T?b&30z?$qsbaZBEFUxY{epuWp&cof=f<fzDyimg9(Yr9YM6Cg~=pCEdOoF_(56+t^yDNQoFP$qbI@pgQMFWos)|k8SW2lbAsQj%`4f*`0zqt7-p7`35oX(J&QSgD-@;ZI2M~A@gJ;yaC`Z^Fh(&l6D27Gzs|rdCmZ;)o7(Jp5xB!M$EgB7&(yBH_fO2`97zn`DXl0T0h2K{K_wZh+K?<v-|AcWA%35vbmsn^Kw#Z=CX~7?C&B$X5+!tY(%%@0%VHVb4LYU&0J_3yn(@JT1=AE{*$dEEWDc5x9@uOGUT2GT?CZa+s_{8&eKJ2hbJexoLcpylvHs%+W_E#I>Zk6A9Gy_M$a#mh(a*MFy9LB5M*%a(8VTgG*5lxJf&(hb`UbpPF;P{=k`;Yg}K4r5sFZmdTjy_uNJ`;uJt%DZ0`=1Mdj@D<wql@i<XJoGyh)N1wgr1nZq<eUhNjKm2^f+KCXaEzs%vOopar6e|v#Gxd_r|KRlarpF%_yl)$#znob})onj~eWD`@)l)A})qzZ6fTXm(JYTat;8Fh5Vqe$P5*2*LCd!h-OBc6Vgx|Ue>m}Yrl-pqJ$Zc4Pm?6u`cvn+aQ@2fF8oMf~#1v$6i;6OXVQf=WN-gtIwfgqqlgw8k!Fa^omGvfxy&FuKLh{HI#OyGH6;5+@rk)B8lDQ!L~y=iA&W@6=*oZkDypGeJ{2`DP2P;2nrN_?Qx4{nbMYURCU5n_;j<lflf`gSb#i~Dwbb(rznZHb3a9PbXq{=f=izcRoiQ&JJu2PFhhu7D70B;}<9rqM;z+dZ(dkW7g6Mw%S^BARIMzD32$eR+NLszso(`uvC1OEzc4%iBDWSneh;5i1(4MZ>x#k!yfgWWB^0!TTnQ+<sYe6j|?aOz_fqKh9Tyi8l(tze*E{)Y}$Kf!?<5mzEe(med^AGKkczZx)URT`3bR!QFPiuO<%FzSX<otG-}ix38fHbeQADFFz&Pob7#7Rq(|4)17po`ULdS%+6dJh~i{hlk3TuwmrG$per0Iv1rI01c7Y=h@VH+7r0B(N~FQ(b}4^#K%df(J7zZUY75yEiVGyINFMurJKLy(tOO2m)mHDeWFRqr6P+p1j*Hup-Bu^q&%BowJdO^G70hCG(AoaIR>)*!dD1(?u1=rc0K1?UyQBo%1t)4Gy@%o~Lwr(V;OdBYun`Gz?F8RoUdzwS5Jn6(p<5ST0+H_oPjTn}b8oT=Gp27ly|xHdf5|a7<&|s17~Ogzw$tMY7<-kk?|X6&#>lC%E7q^}0d*^RI<C6&C#%X2SDjy29^{OP2hSg=4UrD#GZ0Z`IBxQkcDg7ktK|Rdy0`Qz^tw@=sh#RSkv@3D3NpeYRW#~8(#i#}w{*@;hV$0Gz<7mh{X^F3cc#R5R&X0ID9JM+QlUiER^XA*)qp2nd`o7+wQ<#C-!x_<tf3~82kH-*gtgoOcl8|v_ce8%9-YzoS5=4u3L5+SN~s|jxh`&5?HO@XA>KknOzV9e3!8@1OZ8EL`raBEfqiO>4xl(}Un8qmpxZ)8zJwu!eTiT7k=nG^{uVj$t5l<DULI<qY^2U~$1hlPRt@wLA*wG)n2E?!x&&>lbnILldZ`%X8CO)adenI2a1y+O0B5D)WGC!ZgX3v0sl#+yDpX<{!^f~8w$s3wTLzD878E2cqI1BoJ`n9O!%+khaCoG%ldA!gS;}WB<m+P!^6-lAZsISvIb#nenX)>~uO4ejq+aNg_9I&kZ%!un*b|b%7!0Kw!)nQVf(^T8V8(*r_}4g%Kq0!I3D}-$x?LZ&r@X)yI@K+ISU(FK(r97WGgmgIL}h4kN;WdeWr>1S1Rja`f*8hTaZOmZ(EV+IW86m4ncsGK96uyx^SmO3@b3YE?63CNz3!=5No25p&zM8;`=y!FG6ONgipP(_ZSB&yh&2^}{5`Ig<E3(tIJ3Hb?K?EopDn#A4#I`Z5Mio#Wtf=!oHdnI?yHGbC9?hf9bM;`T8q)2@67RjT5a78kpn;3nOjLKL>LrdiTIs#sRw{HXdupz0DU0>4xnAr{@fh(Mo-jYILNedbn-F#oaTMy!z<MAupGohO~-~66D0}1!TG-QwEU1?k5CTe;#c2oIu8S32`FSi@$&cz(kJ)>I8U1M6ny?-pne<#PhedRYSgiqe?LQK0G5NBrq}_Dzzh)!r?lC9Fo8FdOB`yA3O=I#F#;eefUdD2EQT=?d~vXzT`u4*z=|ucimSkvGx);sIqQskw<E8soS1kRaT3l=LSE2DsWo-QWas>x;;ZcVg_D*&ExDY~uZ)FNDw$pE=KmNHGnyH0n$&KfY0Q(UQ;4sH0se~|-9rqIAq!fGs5(T2ace4w;3KI!<-+|Yg)%8{NIH(cJN}|TOGFwQgZS<y6}fN<?uj^dTeKSLU`)Em0dlBESMWeajG1763_?mvbX#k77g(|sE*cW5B;kLe$PpF_)_eA%HdR0SuM)o6939Eb%giM42ft6-c4MH-xw1A64Yw{1Lc+EFdSkiCnsCiS<8$LV<9R_wRcM?XCMBOzOO79tnBHU_3T#9(-aTHw<aABu{`gULys-2=k1)|dBYraixLQUcCER_2w+2y16}%lSUq^qgEX4%I*ave>TVW;#fo})LxEVlU<xapFl2%+&8De-C4j|Sd3ps+d6sE8mr1iM;FIJ3eiZqj8RxGB!Ua-LJPNSB`6>`c|x?s=nDh*!;d5`G%XgyOnEDXAnZ=iDF!>bPt;b;HyV2Yi2dAbjZ+Pm@-!-QJ9J>6C8uhnY3Y59nfpcKfg)rjEuf|zt#nqc{++}E-6|0JHyHnQkI@I(T9)N(NaW<~vJXLvXba8_6jA<*0IwWu|FtjgBg=%dKpak+MN^X2jb+4#-KRVhEwMhqS&U;N;1lS5rLs8CO3bs16?w-Eus<f{5^>LG1r_CyU(H%7KvEGW)MfdjRZWDLpqy3azfYWvz2Ix3<US97qEVBV$am{(LBwB!vAOy~0~3IL%sB8yZQo|W}8Jv#eSj@q)8-1>w~F0URod2<S`4*(|7Um%Drg5uJw8e4_Uj;y-^%e|2)MdMs%Z9;t!2}BX#(XwL?5#A%BQr9##5-(Jv{0Zbq+XxbQRLJ7&e%LdnE$R5R79YYtw?1@zpMNf&IF!EubgL{q95Cgk=ng%N_{j=zzlCWIB$i}x=iUy<Dhmm@Qed<TGlVq?5z$0^!ZU@qN3uQ(r?-u)Gj~c`80?>o3$hN(kjio-3y5g$AU_FQH~)A!glsUu?M-7|^uz|Tay}4yUO~8%Vpv!&!1%8cOV0>}34GiH9Z=^_{k=DD6APkrLn5ly)j&XLbYfs)QC5Sq(f;Z&91nep2?6;}(9>&{Z~!;vB@vONTZD=q&<hQzu})>d?X@;&3De#S*e76%xvt88%3ObCK3!VD)19XayC!5UfIK|Q12CeJQzg%`Ji{M&9AMP%c#dxuolciGX(h-s>jgEHy2knO+Gih_9xmiHZ|FGYAw!v_^722t1sI26m!jq+f5u&&tzzvHghM979Mk;11}-Kj_&6<&oMYy~AXZnOMs^k6iF<8vjYp<mreZ^EaUj3^kczpFdF^{ns(oBpX`ml+x$OPKcfz--_K;ExdzVQV51Elc+fW<!1pu}-dUN4_Ros6?%M@8m=%9;QUPWXK#yH-hptBQzYV<51{2@_`=bh2<Ug4MPts6VU6uzffGJ}nO+d*pr!T(I2@3l27)vG6xqr1u6vape(@b}~cC|H2)ABXo_I1j~%0-Gw?<UQ=LG&fb`c3O#LjxxHTX_7nTEA4wAg6Ps)s9*wH#XjnM;UCu0+i>bg$bB7-iB`0#Ru)QOa_i3b+~0nJa8vwRYe$ty71K@GKUR6TwCp{SQUdV2L_|P)pM5JPv15&TdWw>TvdbjNgh7G|nZch#4a3(hII$}oGyrbREtwKrdqGBrFx*h}el85!%%c98tB55y?+^fduIT){t&f&pkK-*(RGNb{{nE@`g>a$m3)o3{3$T_`o;@=TjsX}_KrsD@+??FNVDRaH<~D_(h>2h@<l+kPDsSyl&j12dA={>55ZR5^I>q}2H5cjPz8Q8Ik$_|d|KvTLyTxXJC<vH5yQC&&Xb*RrX*X))T41!bL8usK6^q~rFQFhGTx#bmg(*<<??EPlmbw}Vfq|J;7*5y*U-Lp7Dl5VJ!dq^B(Sd0IDLM;@of_Y?^0PY`s(kIcJ;bTaaVZcuRSsU|Dj$O9(_5>fsDGaCPLBY<$(E-nNDF=NCe;Lm1eZSJ0HI_4$ZAY-?6Es2Yg#^=aD1|dUd$Sd)u4UHMj}cAkR?pL>9k4&t%^dp!Gx#LYg!o&?O`!=i*sA-f5Wvv$xgLw?4mosVR-k~iW3ASL~R0u5sBbdU>W);Zn#5=K6TPh+UY7NCgVkJPSZrS(X%naExyZbqGKyLA57Ga<dpT(rHrjMyZZq`>_|KSLP;q3R_>}Lzk9NQ{!V!xa1bL0eBSB7609o9M}c2czM=eEgm7!S{p+pm!<>G)BL5ZR5!lQ#KUjJRjKNKzo@c^zL)><Pw~bUCZDBK%F)P3LpfX%#veDVjVzEe!L8C{2XJ%vX@ZeYCneYdZZyl@xk5+Kwxnt#wY_F+{*VIIdE!DCY@)lb<gEMJ)sXsac1(55&4oY$^UgL<TRu*>Fs$+K1{@@Yo38o3uge-Mis{oij&#K`4wgAr~v{Y(~faoc-U2f*4<WizcDV=8vKxS5#SvyQHBl@oZtti`=r8VH7x{3L7C$=k%p|azBDz5aX31<tHL*J^bt{RwpwBhC-Vpx+ikH{F6g)q~%K)a9X{-zzu6$Hp{im4Q7R4|=RoJo1BMO{;UJ7GOJ@f@rH{~QJPBKB28qn8Abe%kvhGXj249BA*(bK9jH6^As`5HJ)1PoT#Uw<TVB$bd^Ag{)g=mom9lVIo!^k&(o~zT0F4+@_^;RT@Z~GHY+7jd75up3=MPuuIJ&ZsdAtGO(}qKTAB7(e2lQ(RB4J-k1)<Dwr-l$Hh{K&g(D@7nhxBC*GR)W&FIH)rUsdXA~<53?8vvlIpG&_K}{vU#fcUe`;!tlQQnfJs+!;S|rzZqCs|W*t88oHew)3$>$#Q340DZmxiA!;V%y)nhTrAAnJa#_+U4@@%0N|M%pl+_7ObkK|u_>K4lU~(u^di^L2d+;Qg~FgJ)CuM`?4pFnTD@puUBk<Ip=-WMn0d3+I}M3%t4dc(9H#(>!h>Eqw9u@3WgBD{i+}=qwnzG8w|$A{Bw@JuhgCmuL}&x!vLmBBq6aoD@%!N11#&YC|mIkZ33osn~DCiAHwrg0}(CREQCda=0odnzDrsHPMI%^{$l8onBDJLWL3_O@*KogefQasP3at3)*|_E&$?g-t(Q;c!~Wx48DGm9XNhp=ug)?4ugkTNJ44)JP{LxKBmv%Yb&%zq6xJzNSW;_dH)jlrx>40G*qI8wjCDMRM3Tg#s{r|v@Wegt0kHkXA@BIgi+da;m#)Oo!nPWn_N!4VeB2JtxNhskV@U?B$*VSmRN!Bq?rp@Oa-CO6qSIq&IzHHArv9jv`N8)9-Aax3W$WJ##q&;Ky8dPd4P-`ZCn(g<lHi0YR9xzRuo$<v0ucg(>KwiwT+&nd=g3ISNaxeUeYPshQcfy>=CAE_m~n)!)>k~Lsut_|DR2hTvOz5|ESVLC+T^-QfaC|@J_m{7c;S?C#}66$9S#J+8GgfzrXP^c7#goPB?u}^H4});0hHkD6W_oLrt~tlVPb7;x8x}%)QkrzR1LBVd<^H_N0U&daETG-zsh%Bs^!Pa*hsTWRmXO7&O$Zl8e6q9N?;pKSM+cm~02DPZ)$3-*5T<#8Zkm;W7x_mvexikN&nz5w}69c}<|DHHl9H(Fau?Cc#kg@&zF*FH&&;c<rTM_Zv!ZBXdvIfd(~VtZPeEk&z$9g&5QAX3_!)rR<0*3cic>6$KN2aY3*BKrRA#(C(An!wY@V++w5D=%T;!V9B083g5t4(}M#ETxc{}FfIh%w3#r$e+>4_$wKTOV3g1qtF^i9$2x2MlyGhk(E2i;P6e{fp%87$DdF$P0lH(HY#JaTAWjU{O0WpGJ_yBd@dn~ny(k@`u4)IzIc}+I_5_tM${q^NiUdLV3#cLU^BS7RgGI~P*vadrEhA4!pbIL=fXncphV;kfna?)R`>eXP_!W*QVu*saWBe`16~y?K3he8yR0+?^Y{Cv*^a8Ol-%P6H)MUb9!CiK2(@L@@k|x(K4`ag4bU^Bj@(%`6kWR56TX@nTW_)V5xj4F$rWoVGdrZ5h-F&*J3n(D0;)d7QLJ$^H7lbwQ<s8(X#i(_(2q)ciXFQu4;tR$Z)BzLXw}$)VLB@KAXTged2DBX_0RN_vIiE!Vkq0&0*`DdIGb|ACdM@L9vTfz|2-*lkvFQMb%=K$sVD|(fBBF>?Kz%9sHi)vUjFjLxQA$=iaJQ=wK6p4JrZ4KaG>1#vOtzEZCPVwjRs(Ar;;|!PQ4V^Me0r?#aqQ^Xq^SLS1-Vp6Y&biW`_dSL2pY;x#WUy&v^mss=-r@YB6DDHnDO8=l;)7bBT{Pd8MnjmoJ|yyrq|n@pBziJbnrcyD|nko?4OjW-CpDSe-U+ACP>zr%aZWLVzjwnt7Po{;0QnE+TI)V^7$Q5+Q{>*%#r0ttyPy+#c6K|D#YxC`ep&CM^BWLa>JVY$&!!Uk)?pyJ@FU#@_H}0G|$q07GJ&b_})0hJ5tFC{e+M{6`*M4o_RPMVzKu$3Qa|8nHF!GhRkFdQ41)yWvR9+Z;ek{SUoK&g(gPniInfk18tJ6TbfWT$}y1-Ch|g1VaT@_AlPE8VNSX>p#(d@ajG^8#%Ux!!6xQe>@4NSV5NFeehaIx!;BZqv?v{uby5`K+9Q6er1dc3v~`IRTG;1D4PBGmwIRX{i^6xg_CTXvAc*}T0JtqjVW<8bUACl?r#u4THgkFhys#N;{Q*zNaH5tx=Bn?FEcuMBh)Hmlt*ZwGDGDeoh#&o<j-&<C=f2JpD$&Zg%2a0&uW*+lPHzySC)Xh?+UT(q2v8Kc5Y9A!e-3>){)S?|%!s=8cDdr2UmAYlp51s`I5mj}UbIyFDen&&y4`qOvH6YWilPB#EMp$0U^}m7Lud(aA?eo<GKFKsm=_9p4TO;ar>XUXMrt>uQKwOIYM4?fo!nZpozx-kuH=!CKTp@d?x&TKXFuz*M0W<LP5HhcHYL+~0gXlrV!I0lK}7owd_by8*VNegT529cUv{`AO`^`(*51$@n-+OldOraQE<>MJX^R!nFs2Ad4QQb7^hIH8b{j=HecNX@W)59O)zi9J>4`Nr1+S9w<fx~RxF9HISg$<ZPPYzAkDpYUkEicb8Wpn}e#_q^Lbo*9i#b$RKIwaU*W&A~f}`sZAqrNC`$dxMx#__yCN~Ep2&Njk>!n?q8qsjSk7sUKRvgj^rxDVf!9ke42AGd`%6|Uds3(O|K2-Mvmxf{7{<(fB1{JqJvSr3-AXdc_A{y-hh{5=~y9Je0aH%%ql=CRl=f(G1{$3pD&}j~tm6f%J09{E5qv!ji&N~1W8=sB#&Mh$&3$CQ{ivu*5`+>nl%oELw9)8-?juSN12XlBgqLcscOscF!S#RaB>#3~uGeQE`Hp;EX3uXj2b?G21D?Mfsl-1=7*n-clV4^i0$>RWnkRCGv+D}Povp&Fj0#xD%y1R2vZI;^j*?h5`fB=3bdQDxNE!DLcH36ZI#8fs=2_VcTXVThIC8&r^;v+ae&hJ+~boy@!b;A}WOv^>t4Xg?S+N#fxcO;C$nw-jst(9~ZC9I;`6fX!4yz?vM)3%_CCh>K;x(ooAEz*)6*mF6Pg|R#C84k*!Ptn8L*A!9o^yt(NZhY?iX~@&tG?{}NO-HQVLeToE$>dtRUDn4OWIv5$8Zt4PG}QZh-C#rGk;a51NA-|?a`&>#mGK*QZq#wavS$AsZj-MJB40p;_U>@-*_9##@qTCaEG;y2qsk4=&i$cK6J-&7R0C<Mz(wQ%%eZlp8KXr^DYZM)XztKhYqk;seNHzLD0K`I5R>dA6^*kPG1KuY{QPMxML@ynl59925=Tk4Z-C=oSxJC&Rh$Czy-@^x`tR?1s=2v7a1_1Uy+s<nOsZJ?0X`kf^--NDtH@EN|9c!_wGu3SO^eNY+&$UY-X~fC-;g#sRmbZ`-cnWXqZHtfsKxi=nL6!|hsFwn&}Cqun7h4hs1FRH3!y3?rL3bsQ-4GNM1t?dOqk&Gu*o?BqOpPTatIMOK4wFBE#UYb+oFtz2`KAs_c@lTsTz1>cDeASGT`Z`)U`EI7WNCsuj>7Ri)G&+s*BL0r#aWBF_LbD;1wM8<038ggj)2TmaD#wA9=bUW}U-5CqP8_7bvOf_&I#+!N>LZ#hHHOP&%mUrlG=I9*Q&ZD;x_U<=s3-&??MC1&C3gRNhMgH#bS5i+7)Zw_3AnFcB{-s_r9kp(5d^i2kJ$r^&dU()#djvsR@!85MeykpB{jh!lPa{=Y9mBLZQ`hB{)z7XRo+B2!am#)nm(cAz7aJuLy6UA{@hg1YP`oivR%c;TkudJpf}N~q*)L&yV<O$92PJw}QHadjmD=6<s?FprW00D~<`D)dPKp(sOr;D3mpX@vCg15v|<&uY}YHkPSdRzyU|MQp|Mnh+Q$0i^`a0H6Sm08VR)06LFH1tn6@*{F!3rit?$38y_C?zv}#^Ry2jLK?_vnF<%$nuMk`3IWE3$UV}54vvEwh2aojR2XR#u7LAQ6_ySV4~@rJg_9JIglQAe1ZvkbXwYyIAs=^7$VE<E5V@csk|APo!LT?GO+ZAX1tAl*Xd*yC6wyQ*0|pZAn?(Xj0|=7^4lEF}DVP*!ivt;&2&E(+HL9{Pa;-VcT`(byx?GyNHo`Fx5^@rZQ%oaKPZUw?Vd}H`_*e@MlmhAK068awl3)gy4ME-d%X=A-EnS+LeoM8rfAezXH#1v?6zX1&*#GhvHBUR6_4i#fF*6uVoraH*R&kC}l15=FO-6|l>WL&5rVS5=if7L4ea6pZ-&M`iPyFs?yPokX{#Lq&jqXx3`@KqezACzaOh$EFG%%px3E*^KfUSK{)Z?hitHbp4piGd$-nYQrYVQ-(QFH^Iy9pGospr&XC>#Y-xoBF9YUzk||La>MmMoQIyVR#<c2x*^T-Lh2*{idaD|2N#Gp9m+>B;N)*)#7-wAz_6_K&!iV<%f?msjmwx}t4fepdC|rD#EBi%;)7T_lz6KR;TnY?mwNv)u0QKHS`dl>ZMme}nDwOE0;_7dP?U{Wnh|Bf?gB^fxTMSZlX#uf-PI-F42^j8-=b>f%b$F`?qIVTm3984CF{k~%mf$-xFMa}hW+*e`FsX;PD;kpMEJHfb=ih;TL1{e&P0f}maZT)2AwIo%<)F|Fysav7JOU0d~|clMR*k@fZ69dp$oth7EZC;qSZzq?;DRbLEoqs6G~k=Z$u5tCPSC0mE<i3zcUm({<FA>(tmLhim0_R|0K<*T|&6J66^Gnn2fjbN<g`5SKlXaKWd02CG$izFhUG#CXz7(~$z2ncWgRf@CK4><<v3}lzrOu+C|Z}`-Lw6eZG(04pZpnW%|9a6GCZ`a#>dt=P-tips6B)i~l)u9qM9Z`)@eqa-gA6SU^Aka13B^Gov23JcoCLKb!qNove`zK;k_Dxgqx#l1Z+_u#;{5WzVQBec{;W<YR0OXccI0k^=Hmnkehdq~Bpg@u!EjC8B<4+l-u!-5Pp1)JWik5%jeyyj}zi(m16Ms^+?l(P>$N{Pz9jP#Qr|Oy0;#VRw!W0U2K*X(_Zju}xK+RPlb1b56cAL#@^jm`r9OHGE5lBtiI<kGljT9v>a-z+pZ9@o3`&0b|3t3GD^|C~S4$%!GPCJ)aeaZT1@}ep&1;f{bMTgkOKp-foRNdB!&Uc)(O(B}6EZ+trG<N<lFamtVwvA6a1O)>O$A5Cz2!Jx7t`?ud*URFe0eeJCLAZV6cNFU$<vpOwjw3&oI(XHy-Q!z6MC%%GTtgN9`&}cd?0kKt6^!ky=V}|tc4#+d2n)LKRuc}=R&oqBq}Zzd@iRrS^BVvZKKA)`h53u&ZSrGjEwm0PDx&5J=~uRKFX~ayup?qoNf5I!!{EejaL8=Rpc`vdls?3sUUlZvo|mD*Snt}b2mx%|XMwIv6xhB6Y5R9;V)&J)Dg7SH?6P0o%w%f{!q-v22Nx5$TFc-f18uo-A6LrI6)e7-l!99j3C;o9I7b>ypEw>tdghI?23B9<yth-*8jJuQMCv95B^j*K)M}dMc1ol_;EG88FPSFS0IOT`+X_dQo|&e*U&|&3xZG&`2M^QuJsWl4l5S9YKZ1QeI*%W*v5!}JZ2Cv;5Ff7;R6SvmX}=TeQU^|u=8w94>3%m$Z)eipl%N<vZ}sd0;A<^h@D-i&bI#vkg2N{RWwo5MhhXxnRJ+U}W#GtBfnM33p~Ov+HjWBLvJKURf_uJRWPDi8{CB4^s$fVVO)w4)NDsawHL16x<SA~B;u2y|l3U~bUSTQqI;)%L=tw;XMYw;g!EtOibBq*xh=9}R(W2SDY0{ZJ&X)U_)F6|(%w|=S7dI%rw}P&TRe##M$+<B)->ilOWvM*5#8^1kKVfsfbe5knNKfD4#tf?qZb5iRTogC{A=Ta+hf9Yc*l3%M9HRbhSUbkuU0JH%Hi)^1R4eq0C={KoHEFv*hbqhrFp*o%<IZe+xh?adDV3m%fSy}`CtBugM$S#FS=mqZ{X1<pqX-j8KR4d<531EgB_N}Kh$+>arCDC|Kw!?;<X03R5NaIfwi2ZGx_k<br!cQ7NE2)Vp{-lY;V0+J9uj2m3fLIy;egEbfwOD8?YUC&h{HYzIiCLjs)SN8#O@28AckS#vZ2rxLyLHyB-H}qBp%rUvJgwdIFnxqD=Vir{8WDqoPez{V;nw#Xy>NnzVD+6ZX88z<_-Ob4qM{HAD%EYfJh3!@X6eS5d%e|UKTI%^3^xQLu2<!-N3f?RkBOzT!kLN7B9P!yqK6i?;rA@mj_&k<fS^KGSQz-)W9guY`W9lZCV2Z@G5uu#C>i!H`C^g!p=?b`Ud2P9?km%>G-iNe<IpIDJMI^hFlZjTzpbd(m!+7l1fn&0*<)GK4m75-HVblM2>)j{GSt2Jq#3MFu4gna{wtR=Ue9TIHw-Jl{C4jgP3C4FdYi2Sm0paZ)KTqQ9beA1V8TarD76s!E@b@>z^Q?-BJ*8^cVOZfg5=K?e5-zy$btE8t|$~;8rMqj$h&Bj%>?Z0MByJDqurp`-pkOhHCAyy90`3wrlSHnMQNh>DpVagkv*eHe%9td&&H9u0Ma+ji;B?qKQz9ACA7ZJp+Gwl;;-TSezSW(G(+YL5Mc4)t{^foG`U9O<yGZGaL}JltCL9&PZdj57X?4DO3P!oo@*|Ijq_Dj2;^rZeP7H*NRLgO<7N+<8ROPkG@r=Lb7>DO`$qgW8#eBgnroQ@-zn0-xc>39SaoPvh;?Xox_`kcM$+?Gp=-I#^1tNmj7qa+=baVKF1Ua%~a*yb-Y234S|w{H42g2jdOu}L5XaMgV94=@HV|XrvCimQg-&MsdWYMPvsz%+aaLC+_X9t+2r}OOT<j72RRdGisW#TiEWCKj}A`-r2EO(QZywbitEEX!*UTENIF;YPL|=Qim51D^v>+!sD0ohRAl&;{-*O8xHDn-kMGWPIi7ow_*@@LE?lC9s*N{x0@{Xt+#4s-h1SaAh-b>9G!*I85`}x>*xkAQ+4c|juSb{254?Xz5?`$4@;4(`;f8w}u?t;jr@@QVIsD-Cm7H5vz+Xr2P%#SVMkaq-js7}=Xuf4b&H8>oW6|8ScbY=OG~!Ka^tEMBQG-lds34I(ydV<>mu>!e-_y!FIhU$7MT=2H_~;k+dhBi?qYxD?rToo7QxzUC?bV%vZx#oezqbdRK05UV)eV?75|ZSS37J_GOLf#W14+5638H1s=!j$baOvNTWPpoWY0BdG%sas}H$Y!mQd-DlAaNi`_HBM14Ocdep67UK17z5aM(j&K%sb+rw5}5_+U>A?lb6hKxwM|hs8lDpUko<d+HsXFxf33wv{9V1GlfYG{JrF@4$ZtcRfbNL*3aQ$yXJy0QuMCO2=F_vyQba^5Dt_+-erCnXR_se9Ta7>NJ{i~WE{M>EK7dqs<HFbybxMg0?g}fO7>3BG>+zRSln0`nRZ6^x?xlE!T!>p&k!R|dkKUFd|I1|pe!-wxXe6z6dg2VvB4TR7jp8vY5<R#yiE;4#}AUn%_-L=K;X$7g9&=-&T&&6oz#|USX=w($cF@3R0INQijzGNTxI4o0DXZ0_&pf#3rXO!n)Wze!|g0i*P;?Gb{skI8RoW3HS9UxN`ng<qRq7~hs-sw20N1T6HLMZY(6cf`yN8`&d_pPV*hQq`piMcqrSL=ZIE|tFK}D<8emE-(w`@6$zw01ZRqm*Fp>@NA)xf848`*JbI6!D_C6H5A~z(V((o^|bA0K~Cc;F13iErNo{C$j5I6ZTU2OV-q1B@1J8b7Ze9L@u?h}&R%Jm%OkeK{q9O+`o2J)8(_W8dUhuH){p1dq}VO=mggCs+S7raoR>yXxlJo(<UOvWS5h!Zc>E&~<hGOeBzpju~G1KzbTUu}kr2fTe&8M685vtozm95b4AnTT6GtajW%C=q)_GdFQmGn+3{BBIt+VCFCP)(=4YYQ@RVlbhq2@)#-wk~2>ek)(axl31i;CBC0FiWy_e4zqWtOML((?-)==;vc7pO50H5;DD~S#yb&=5(7WdIC9sukR@@Z&r~O{{yD0ar)?&L`b16r$_`0VUDCh}2s`aB$t)X$9;t)L^DCNj9eSB3@>`cK9T+1^4N5mYcd}Y@cMZVe`~FDUhBi2wlGURKk!lsDzdAREO2MY&me9rs?50?EH?+y39hG7>YA-K;Qh%2}kCYI`6tP&3oFFue!t`6UD<e7>1c~OY*9^>a4)H)!@+)ORpA#)>aRFuzl#j8D3^sk#<2kg#-*P&XAt1a=s!oZu{gWg3JE=c8D^Oa58iUdki-jr&m`xO=fA1u#18x;i1vA_V%*Lj4R>VDDo!6;n`cEf#Yu36Xoc*apH}|I?5o1vQYjx$j+RAg>DiYhcJP_33KDn;D2*)`01@hKTH5RWDNNCYRPONNbBN}2~1ZL$RL%9|QuKD*Rxy#_XqY3W|HE5a@jd}|tRy%RcBIlGSH=M8eKcwZ9#x;H-v{0<M@;ARERZ~=J0fI6BFi9eQP@Kw`L62B9B)+R0!lA;>0zdquEmW<jdL&CkWnwY-$*X8as~I+0RvH#&tG#EQ(c4&Pj!)<?9OgExB|oQlplI595w=&vh)FD{Yb+|LF1PnQc7kw+|3~L6bJ_K4IB$5M-q4kxyjzVtmM@*AH1tj}Ki<L$E~aDvV^Fzc7$g^vL`MZGHnlT^VGt0#t((klNkL@uyY9bL0EU-uCpvhcH-C3P<lgB3`*vdGwBVo+I0TwFfRGCxy>7IWdG!`CYL`4xPzEW!jd{1UnY*aXmLfROkn{A?DqZ>U+a2ZG!%*fNxAJhYm9u^+OtjP+rOS)kV1ABwPh21vFa;ee3$m1D(K~n(|2W!RpPj}_K27mMb(3k<BQ72SN|Klkg>^(Tz^u@n^}T+ce7X%Bgu_&x$NkzLuF9P=EN<ENOWW}fqKmPZLY0npLbrB`cJLl_xlrZ!+JqflF`qhp0sL5@@DDdWY=tM0gcL6bi>V_*3t{HDQ^WG9ZpDhvibaG8#TFC<kUB6yJ)V5DH!>n?mEv7}NF%ZBI$ZCg(hH-czHkS_jKnWSMXkXq$5$?TS(V>QmJ6ETVK5yV8or0uy7W1p^R~ibik|pET8&#%Lgd_cnll@6=ns4O8v1s7J)uL|0r3uwSQu*OU}6B6)d-m0FJ(~=gAaDqaqF`(wi8O-;G2y#OUg($<ZM4;%2I}j%^TT??f+#^<t)X)5%Gh1iu%t5%s4|rArFdguH?7vmo#yWsYZ@rL8@0JI`Vgbv!xgkPI|)K63=sn6=f{k+6ipYJci$z+**5ctNF-0Mn;X$C>mxMZ)!zGrx_Fj$EG)G-f#6_VKSgK&C;RdC|g-jE83hvo|%cBDVL4ffyswv?y0lj?GotUdq-D=MRXt$rK0%fhmx9exjCy;Hg9J4bx0YXh}f7KJhCAH$6#45vZYk7%bdIy+<OeQrcC(0PDPENCBs(7=XS$>uTqc8uUHWz6SCDX+<pEC{$_~%QUlNxMS-Pvr?6t`kh_}|Ndr5^RpPv|<bAE;O}a3)S$VeX73wigPrrJv$qn=p89;>%!P?nd+&y-jkhCoEN1g;gn=Wvv5F9wsz>`laU;5vl%=7}!%N_w1;Py*A@zjvn@4>91k#K;$CXg(IZV=zdX`YZ2eD~@)e@Ddeh9B->a1LK0j5bXe091&D@4*P~#0(r>a$(ygB0g}@4oTyj#>Vj`b&CDAa+N1?+4GUQ-oF}X<QVH}3xdG3Z1})q;g>F}0mVGi=-Gz;51%k|!OCdg+UqqP_WzWwnQqCT=#5Z=b12iNd@!)<qiLa{TZ6<wZozMRf!?Wrzn?1`K=}Saq&xHETD5<2B$69;PD_V#Imbw+e9pp`w12e4LRCh5sxX&h^muPLMttvc?I4d%{Wz^xg5AOv8^_gF6_*%5Cw#o^3t#2k{0E2`3f-&2+x6JvTct5_daB27g+t&(TrY-@9W&)F{1}thEg*=ZL0}0DE~-fg@g#wc$M6_@7_@>Lq^XG|MJsCj$^(2*ApB-DUx6~BGf!f^WU5BT?p($yp%InF%1pmyufRV8JoAl_!rSfL<n1_4bWk(Ep21Utc!oAw9RMk`@}x-5Z|ADXdZuYHjAIp^ag5^qwI#@K+1?te|J@%ks<VkrQv`h4Dp(U|xA*>hJat3PnAmM(2H@cVp{k0=r24_#BRJ&?NsUrZK_Yxnrawk~I<VHU>)>O=weK0^`Twq@G00@25YmVQYx-nsSudVwnROFik$QHL_H=PskP^XeoRN)>T;hE&tBh^5GU1=VOj%-BwPBdXCtGN1xuOXXm{i+t5Fqe4mxL%Jb33Hq!^spBtu=4wHi`8eL&70pttOYSB5aJ?qj|BxOh(-CWwPB@(C0w(@N=LOG_Nduk=7<7)y`n5c~gK?((FQTp$6$-F6c%|e?GJP^Ryr8{HnJaCydHibkOMQV-|wlRAas6%wt!yE9Jv+mXhp_Dt7v~rcp3<aPolz$3Zrnv%lqCLAor;-~JIh^+X1cc9Y?FlTQ^^pZn2`-%}dzyVsmv?+BJMr3<C9(S;y5w_HUU_R@65>cYH)<Bt%#gu-m}T2q>}HnTfDa0@D^G(UN2(1-3a78>n78Tq#^ODz4c*730%F$n7SH*^^6dt5p*pv~p9iOANimoqB*7C&Ig1ow2=?muo#LAgBbWv60p*LHZ4@G{P7p})N0rG5;I!`Ic+hie*lfzdRu(#4<nWI`@&nbv16s(<6g=9f{=8`C?Jz3>Kms6e{}eMAbzEYGHcWp=FYXAU$_9J$b4#c5KTrqKc8-2%v&>IFAfu%WC>+?-=`c01Z8x`43yQ4voKnUt6c-inMxqx;B8uZ?_OEy$<W6E78O7c%*YgZh!l!$g*sA})v~D^C=L{dz5)a64v2b{2J@rkLJ>;Yl1duqt&;SMLr%6!|))<1!dTkGB3QB!MQZ$I6pdUG7cLBUHJ~U3WpIz(ejpI6T`VgIB}ek^~aKhuEw1ihB~JQhr|FkfDuHuTys{4<qMe;YZsuW9Y2Jb9C^#Sm-zM{kZd3+!5w+yRHeZ8FVPgp({+N8fwS|q1^I^P)-FOyDDI^;i!_GTUNDa_rKoHZg0gAtj1-5(OoAR;O@U_y!xm>4sDegsQ%o5vqmLi&3|HV-t?6knf^3dnXf(|u+a!hd;AyLF`$iAwqaPVc5=kizR-w>3u^!=l?o*^;RVEeETunCF-ky!3l-1)7EJ<40_V*v@c#+EW;eE7vgPf>@Fp8IEPnrWlv@za8V7mIVUs3T=m-aj<2dF39A;SA3zK(WnsOAAT6R^?x?z$;{VGmFe&GPwn{_NOX;1T-wXq<h=R^>0W0Iq9n#a&Ji|Hu6<A(yjqTlvF0z>OM$UEk#WFmtTj{skRc(1tUXOFUy!+dA=VlM4Sct#M-r;c26|B{K+Nw*|6LspT@4v}p2pi<NmQ~wXK&ifbIxY4*Hv9h?M69HGY@#$-U|BD~3kQ9#5R*!XzwG$UpKy0efQ?J?Z^saTfSJSKXJ!%rxINP2XE8xVZ4vLXHay=Y40B?bjS?6CiSc`ppiA0EpREacwWU)r8UmtOhVOB|L^Iz?%uwE=3rifYrR#AN8<jM(!Hc&KbKDEL<G7s2=W{xy425yE4?E^+DlsQ^*aZY;KVCUpxdlwLOK``Lh2yJR{2l;By6_EzYsa@xu6X88=><JMld4JQyL*IL+TTCyXF3}Rq#-`ivoth&Z`2uD3)WC&(mSZh4Xv|96>lbaU48&%Q#8@vhKM>#cdJwhF5^)q3=}n%Qfr`^*>4rVPrgrL<m0hT`+la|j#RZ$ZV#*IR5mM(PlO;53Bb#`i<13Q+hP<z4Ub_eB-3S&(X>I@M>`>?$3Q-*|{vYrb0Zo{U8AZWy3<Yzh15`IEekH!SDrrxwT}u3#t4*2FCvL-0Ixa%kg&Rvu<=)ZLbNCwkn<>h;ZSq?>C7n92{9M##Y~Ifk?ESpent}OXC>Hb)t97LCJPt^syI-)IALztt&)#_g!n$i=z2ms@L2-ZELcHUH%U(lR5kXz~Tufh2XG3M!3g%uR_rD2-Dm4#!@XGe^Vm9GR2yts`JN0yIcRVdAqpBzQsI{(DuBxd<X&r)<1pTgKPCR|)0o4kZb)~gMB5RGkLM3=!OS+d9ADO89+)DMzqGa$l-Q#r!@14%shh+ZIy4$-bT_Lmol|J&V*adZWBPyI7r%RW@{x9{S9En6k_Q=p8Qa@iEc`LO*On4iZ`uuE<a(DnQY9eHnQOnkx92P9p*TrI>NyPJ*eg7Fhf5TQ`rJ<%<o9ngjw~xMLcR$Mfh5p7_8MUu|KlV|o3Xh$3-4JZM32q9>nKc`&oSaMsHGA-46%LdD`OR<^pvE7BX92uiI+Pa4o*t3k_pH%X!hv+8ntf(u`3l`1lsmNOD#|3{N?`$FPI=0^XX{nKa6(bC4UFN$3k3g4F5?{urpCAb@`o2&!nKKmW@c)p+yEjigVv92>YOyYtEVlm*+%vQn^@bJRudEkNzjU?|7;PhIp&gEwbFOP=S|e%@RZwpWCP=Iw+W3i7@i_fx2sORk-5ABDz(5NR2xg-Czeu5>YNy`H@Pbb=8|YIsWuZ)rO_3ja`1J#XO>4SOS=y68@U#9yK*%(Z9?hR_qw@<(!&AUgy5V;6WRWGN!V<l%8**eAQ>`?aS??u-HO0uW|_^fil-m#;WlmJ{;SYZ?ng*F3e>|Wmr_iX8Hx1CuufmU#FG0+K>ejzo#rzN?&-WGbL%74qT7pL@ZOG|QZe0t8&!6^lXKnKBuFe}gZeW9{PONcYmM#|KmR(wiadWdeadyR!`p+(JbnXV^<Z#!f5ipQYzajR&ro|uANC+#N=os3V(%MZodW{&#TpBI$X|dLl!=Q=79kF`5er^*L74{rwEUZyfp`JkY@j3%`GJx_Zlw}RKMhK=L>Nqkj)KCknOVUcTT3?m%s>`rY4IeE!ww$FIazdNP_=`Fm~3Iu@nu;TP({lJi!N;A7JIyb1(BECv4~vRHtt?T1`TI{7+&^aR4j0Z?{41Z4_>0p{jBKEfY8AH@o90Kk`E+^zSDiJkRqnW|G=Y5AF8W9R&RiL%|9!1h0<p#dNrSzD)wAm=p@KdWCjinYFoNI3YO{5${f20F&XL$<paWQIK6q6WplRUH4SHwN~iWXphU@FFSfkW%c4u&+A+CWjrW&8(tZ%SvR0QjPnb7}{Z_~r6!VU2&BYe)#4Gz24TQw~;GM$G>Tcs}#OhercoEk1x!Y9F_eTTiXykZynP^%G(R=Svgs;6ph_ORM&*ZlFk6iirSVV?Gk%eOUS!DKWuj}~*e=i`$zKHkV%-d^0_1w)rA1QExzE^+fkqLxUL-#PJ`9&s#wAQujUkhM}iPDhg@g%E5K=CuP2%(z7Yvy!#wiDiA^rLiEGxt1TntPNcQTVsFk&_y#5@t-mnpo+~&jV19+tKnt8Qa;e$Wj@Mv%os!@0p%3vM`*!-@m^>MkbC>jpYD@8WfV9bv`~)GC2Q{H1nSyoE{6WVQ;XmfG&LxV{Yr(2a%Mz9Sk#O1VU)rW>=Exi@9@81aJl7n}<_zMQ%>=Cy4%nhXRt28P|d}eQC%30uVP&^O9p}R^L83ZF2-NV+aM-WUn~6ozYV?gd`{eI#I?{Dv{3c$hrYI6=}^9x}<tbYkUV+6A%M+F_EVqP|vp5X5T1n3ud>=#Dvgf2vA_->*YHn14KVEv%>0p#G!0T*M!pTz+TWI9FX9Hs`^FOK8>|t*$2S|@)L~ALL(}z#Wie02;4;RLW?QjRm5K4=sXT|1UpPelerP0l1F|j-D23#<R7@*G#LbHM-T~?|CL|TTHf7>>pP1*Fu=*oSy?j|$G(I}RRFvJWJazYT`!lCM?0EEu-&Km9f7-J?1-P<e6bQgne&_fUovWME}H=F&+EF50P&Tv8_$h)5Cz1wFh2W?pe++iwX1ip%G-2zC3t}0nOzx4gU(bdPI~pnHUCZFIn28b-@_PNH)Iu3IV+{t<p$7FOFUJNE9@X#GL`zE#EEs>DZn;{lS?jGeinR(5iMZ=x81<rbuD}6Xh#7!SoD-`Vo~Ln);8m3pA^8+!8DF4O9|tB#tj(DrVh`&mJ|r>5hG+775mWLm#(pjyf9Ph0-!vhxQc?f##v#IN%1W~J|;&)hB~93ML;ZM{SH|<>q<{l7p_}7a(wgg!$NAXTFt{+=D$x;-aCD;-z`1YOQY^nU)WX&YzzF=#t*x(E$ms0>YvKZwu!1JW26T37v3sQhcn5R=lE}?b(!|h#per+xjVp5HoZw>aa*cL1UP7{lc~HYHz)W{X^$IU0%86Xnm^-f(%c@oVv&M+D^kkdMS)mnqV^l>tLp??@9vsvW*~OrWR=H=*5*`e3`mJH(uj%qPmN`Ax^ExHiXG~sO@_mikOcs**=&{edQ9^!o#Gt^9i$|)-oU!Vr4jzl2J^k10|)7@53Y^`PCW^hbEXUEZ=ZK8Exr*aYp5^4IU!$w+-j2{>XR!fljD71^4eI8T&`A{R<1Rw$=XRPGJe#EF$7h?{KoD?h>GpOCoufNzC}kA?}vdbNM;Q<g?u{**J8c>J&Sa8KMkoynsj<9>BvbQRqhRDHPg#J@=k3i|K|kO^Zkaxy=PU9`Z!el!2g=@pmq>^?FSio-s=h$s<B6CYEh_vDlPtF=Z8u~RAt!SvFS^|POPAI{V}w!vq3Fu)?AH)Di)+fQ<5M{WC?NOiY*VURT|HgsPd!oe+V8h5y-<t#C3PfA(mV}E{l#`j0ION8i(WPJ_H;cV6c*d;qHZ}pq~?!f53-xZt&6JAi(zO6=DHFgY#0)!*-?GIBh~4-CvV6_cV2lfj#E^$k6+NL|<1r-zB`PApY3w5QTwo$xWewUdKQHv-|)4fzmQqL22Cu@?9tE9wFA`JBvZJ^mK<y$mrQiGEGDSyz|W;=U4V|VFd;2e6RjSpliVYLt&zhG1?#5QJRjF6GQ<{^Us_UdjEa{HwIJBhfGKJ%l9BkCdnjbk**cN*BD)2o!Wi~yqBbQ@sGKdgQrMa$>o1q-#B8WQ?)V}*D8sj41s}Hgs?E_8j9x}`rt{-u_p)t$seRvUUuiPGE9EYy1@G<EJ#|#C3&5(Av(1Co(C+I7Xrjt62{lB;ar5C`eH@%#L|ypYoH@TV@u&u3?y<fSFIi1Li?i})o{VmG?(!9gHeh;4IhCJ>`_}@XFBrWX`fY$`Bi67z{;y&H}M6!9{pb|Nx{$&r!zoBqYOPvE?-e?QooOVl+~#}BWqePRgC@eRaEY%YdB$wObm!${h@jby+K<PIm?x2$rupG=B+Gb{EgC>ToOHMVfoZ*xS_UYhD<N-h<y0LW(=gNnRJVf$s|&sHpphofx>&zQ2{kWWC;s!U635A`muv_9ZH(vn9tzWkjsUZ<_->Ld2o{hqAT8BWI#*d%!zQH-#bGF?Z$n-PuyMX^f_4;G2a>Qz=BNFF6?|ty${<}?C(cFtzxVJn={Z3HuGSJCwF4Kk@sD$=JT?$fjQ@Y&%-Db*0Q#Ej+|ovdl`7)aRQK*_%phJ3uWNVH>LTX%3kqn@9YOp)sD19hX_=_69e((QJ$m@Da{;A&r+RenBp~DfD3g_+`5qJ25weO$pi)`&iR$cB7$di<6NXGeXhgKF8|5lFR(vqfZ)L3E_2bvXz0non_`07jK<U&P!CNM%X*aF${Vp>e(w?zriZhUA+VE_LA<ws-++O8TXcaGX>eVHF-@U@zdbpFD=)I@_%-5+#wxo*nysGS8)|qV=2|ED;Bu))jE~>`UKBF{<NrsYSE)E`tg{?HjbJ7tJ#qW1G;A``WF!p`Al>tYzED33p{}yX2iH9lOLObFB-9<r`vE?wk2?fTo*?hmW0NP(n(%rqpGGdF6^8ZBTLJ(8",548862),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16701},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",13636},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27709},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89242},{"Mix",24138},{"Display",29357},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
if not AR.state.fp then AR.view_()live_(.6)end assert(AR.state.fp,"no first person")local r0=pr.ammo.minigun.clip local t1=os.clock()street.firing=true local turned=0 while os.clock()-t1<2 do frames(1,1/60)AR.pull()turned=math.max(turned,AR.state.turn or 0)task.wait()end street.firing=false live_(.4)local shots=r0-pr.ammo.minigun.clip report("PERKS91 minigun fired",shots,"in two seconds, barrels turn",string.format("%.0f rad/s",turned),"stars",player:GetAttribute("Wanted"))assert(shots>=18 and turned>12)
live_(1.5)assert((AR.state.turn or 0)<turned*.5,"the barrels never stop")AR.view_()live_(.3)player:SetAttribute("Wanted",0)me:SetAttribute("Wanted",0)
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
