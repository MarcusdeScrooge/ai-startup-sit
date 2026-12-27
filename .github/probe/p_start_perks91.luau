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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpy8z+032@tS~7h*OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxdU|O{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR=?G<j`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aSza7^VC?z)7p*cd|lXH9teP73@9<eak}<-J@jBh4m9l0g99&qDEaWfi|KVJQSictk`6nZP`CBEVvFrbv1>D}HBTij9U2lF2l6tmgZ_l70RkRMKSc0?0ta5;Py(VfS@42~$p;=vGn8;B-7rlEUO4dLf)_QErW{I>4y7DQJCtlFUGO3V%44Z#uGXk~#yY;{Vu;(akPAonTg*A2w^<jT3&E%Clz;&q9v2h68@aJlVXqH46AEblgZ`gi9`h%_4<jo{xqzyO4FN@N2u7rafE>8ND-<cWh2E;N!BrVsTtzjlxa#yV#Nonmyu8U%pDrt*zM4F%7S2@-07#ggSL%IPdT(H}60$B`uglU1agxOFW7v8bvM_Azb*IJHT8pl5Ia3*G=$wHSz4ZS7mz3V{v(-{s^H-Ju4GX82<_&uB?L;oy$v5(4H$>ycDWpmAC@j$=k>mCx8fT(>;h4dR9LZNx$Wm<xE<+V2q(hNc&bnS0N^zoWtd#DIFNR&4DYpNrHiJSQ3~T);Mj*_!98^QKX0J<gh6CehFwM2|?JKyoOi<|ayzDilIq$lwwinO93HtifhW(RukkUI`*JWP!XruUn6UakEP|0^VC`+ns%jWdp4e(CKOSFy`;=KdE4tCu5)YG0MGvOdEZrudeX|-Y*kQvWPA6q)Jl`LfOY|~6@z3R31^;NAEs&vLO)8BPkdsZx=N~nS-wn$v9(9=qkfx1YoMu=96G4fDHl+`FhoE;SEz7v<76_2BIItF-*nB1IHh!7bYmx(xG#|$6*zV0{fxh<5*&4cOlKafuHk@$2Wjtnlsh4fHrUG%t_joJ8l%!>R}q{WF}RbhCiiG+yS^r>haCIjTW0nj6M5>#~&J2F5it4tGn2K<xGcRJsTA2WoV@~Mr+gLitUV(XA=AtjDo6fYSCN{pLLhRi-Tu=lWkj9o+q@AMTX8LKU|B1ArN;79u~Z!;GRhKnQrae(|zTlaB*G7)q1zKyJ3tNvj@Tn2%sMu2n<#hP;&QAQ#}Re39BBp)r~0GV4ymx02s1o-jI9HDR_5nanVVd!H-)Wxi4<)YZVkb`F)vzs~zJ~iT#|J4an*t-#Cf^_hzz0>B^b7r28QM@!#C{RH$If$W*!X7%HgVh*jQ%6>A?ZvtJK*o=RGm#+zz^CG2rg0GfFg}(V!awqAja*GTV=+~uFAk1;?WSTf8IBA#dM6)A7IGkx?Bf}^EDRLqV1Lj1Fd4EN#Sn+;p$hrALwO4Hv6#dx6yXFJG?-3OpqQ0%Ed}P3=T+G(oD09!%JvzY=TlX%MP{J^A4taAs_UTGJx(;w)M+Bk9D#J)W`dy<LD?u~+9>njU?@K)l*dQ^Jm}(eP@hST;`Di5Yg+S44y@P;V|M60A-k;ufeAi~Cs`>h6f<NIN@`uOMH^pMi!>6=&QlZRe4}#9xIO1P9lfDJqL>B62DVUWh_bb8j4(@MbVA}H6VAbOYRrx$E$)>xsyg9w;DaOub3!>UEAivwk2nXJND&0|5XjI#4^{}_1rO#67=Yk{33P%sWTx!~30p?<`v$m%XY8_0!1skd&R1T^M;sFnGbm}WfeQ>Y>ct7t82iW^fj-UDB-OzO7fe$I7o`|VGN>?}Q2OA6(&WLY^9%qf6openLgd~*3US6S?4*7o%(};o7<C-bZ^lf_y2c4Esf}kq$AIq(F{2cb6=S5ZV8Nn;Ea-C`NudD4Pbf?rP@S3p2vISLTnA<)BA0k>l|_VaAD(BbD2gHg4C$cHGe1%&@LU9dkm<vrDM%=$^?fY(2l573$clwGf+qO<u%P&V3g2-YMV|UhdrJJs04bk1sSIk)jRPR$WZO)5)vy@bYGLeNOV<~%SJEt-&$rJ!CEr(a&iUZ?ed63!EfpsLN6(xd?v;EV?%^{8ClN5D^MzmtRwn#|8g-k{LqMa(UP4kN8c_EbyJtcSJNO<`<0#%kvyxg%){vtSu9k7D*g9(k#5G7H(d1+mAG5B*`RqX>y^|!;%hBkiNc7*xK~w-D6Jx^&8Nk{wDgmS=!>AabUaUMCr^IT@diYf5+D@Gq0&Exph!|8gOR~|%agE92+zW9Djz;cB&f_{97lF74C<L^1j5xdM4Al80-B`^=ndu4c(Qz@M@z9zVfYD^8_xcuQBflxGxn7g3b9SY+ju_KluaE;l{ZCG`ruV+Roj3|T+Mi@hO}M@IqpwR-j9u$};uiA!3C1jTVY`c=&jV&`$IjPvzGAihrS>n2EfYS9l;+AsbZ9V_YA=_KF&L&B4Yt7<jADu}ck@22i<-Li&Tw#H7mH!xgnPl62Rg7=1I?AO_5jP2a*;wQgR9mN9-x~H^+Cyn4Nfq-Z^kyh?5!H(YW2P>t@Y-+>xJ#L?^Ua=_hNlzjhRq4lzy1tMFlUu`#w;#^ix}Nr8?KD(Qte?&Qsr~i7M*uoY9AC3h3ZC$pMENW+>q>{R}%yIMk5Cgy2PvT&UEL?B-D|5zUMM00AHXBViaQ9vDj{a~W;+9fU>=5($n(gHXxAkVM8HW(EWR1ONaC01yD25JZQ>ND2#@-41!n&*sikUpt}!%7y2k(e6)7C>ChYZ$GxZ^r>84QeIqz;_xO^UCT<Yv)(!AP4NcJqv3JuvTFuC0>?p$Bv2rVzs!k2njHDwZV`30r*+aS>34kV3XKE*vKNwH(D2$aat*vx;5OhryFt=N!)>EGhtk`SvPOdxPh7A?TVAE|(uLJZe(f;w|LG!&MF=6o7)+29kga3|lmfxk8e)ks!O6@DzV-o#ZlT<^$D^m{`A`W*(bXCw5|qXLbg)9=M)uWYjwG7mn%37@qbuUQzs6t>$YL>yNd^me4FaQ^jA<Hxx4^BDT%M^ajm=xmRH{a+H-b{nfFH_C!*1(E**~8k`6=QkP!>#B?TfcMcn)YiNS}a_0vds7&og7Iveo6E$8a#fy#t{GH*0v91(uhEPu9T-)C6mSMe4YLphN|YF6b4C)fvVfW&|iPs$i-werpEf;x>`uQ|ppzhMYp0;#HWvlktXlo*wmPA1n14^{P;;al$sCA&LkOR)L5%8@wPV_BO+QVk1lu7P^b!CLcQ?$q!C>M*eamJhrK~+%WPb!bk953X!U1bJG*G45QnUX4W2A`JfRZfw$pW{+ffWF`Lc^irS)z%{Y;|9Xcab97q4>uEFX|2{)->n5i$H+ZmDOay_hou(vEM45|?=U$+DYC1^n)V{>4GyqdI5rM*eB*L0=QG;U4EW%3DXTBQEm*!};Yhw#RW9~vc&0c`EV?N!&Cz1xdKmT!#OD#hA@?Vd`H^C0GrxJJ^-`jgyK1qCV7agF3~HN3&`Q1R&npCmV(nGk~DdvMx1h5GCk+!euhLt%Ie^#btbC?QexS$anrh9zJewV!+rdHSAHOsz0_#NecP`xTh1Zf(hEb}+!6LDLIq^2MqtwA50#aa-=Z<T*%(tnGhvbcWL8`z;bCcMt^4H-3THIkpNbNfprZSuzim6vJb~wzB!Vn{Yo9`e?_P2^qued(Ir9_Ng6gBar8ctV4=e#ET9ZGS^VhL@k{~1znRwhw-Cw?1Fz6m!~~{1rLV49lI%#LQMG$Ya$OO5)AokLK0ryx23IEILTsM(_tQ)R?}cOYmUo<ZB!HAkaohG<_y!RA!a&~%3SU@H>nbMvMe|c5=yBl!t9_}?%9|K*vv?(&!LFl+p%{UvDA{+c$yA`h8+}vElII@5(Oqk6TamBo9uWa$tLtD55DJv%}Q}&=4i%tq5VWh6L1sKf;U&lH?HT+dmaojF6EO=x`R7tI6!p*+%H~Fvgy|ux|hS0-@FtLExtpfUrGDpmont+(P2H@C4a`)0F2O0e#G1Lisj3e!wbzyr`QM1AdcPQNo^5<?utJY8)&t4ls7XtYouyZ+qO}>=)f2ICMIko_WVBGTW#W|Aoo{_CS%DIK{X2#mfx8zv8RebkC8$30#nOru6|dl%bSWxX5h7+8Y=p<XIJNT;ja&i@)p9@2OEX9_Z7I3PEYd?uvas2h+Z8@5(ZlZPB40%8UWar0AQ{XRkT?LI5+9RUhB?4`<v^bLH>7RPD4{ajC-MIU-`FxLg>giEEy@Chf5x#s2SYu<7-259|#<@?{D-uK%_8|ggVeHnq9zh|3v(~B+i1S5ttU;CB2l6hh)w9&H`%PF_N_TWd4i}C`GPuJdunU8Dkf=v4OFbn7?TNUke$HFURt$@J%0I-V?yFdRll!gmyMB0%Xvi6W6OCtrcQU;HZC6E06xN+XDl_2{WV#ooUt*$o%rL$z<p!%^dyu%1sADU`$68#K+fcYutSGp4+l}v<JYADB-`h>8Gdy=cGXQb}nG6OnJaQk9X0>_`-5H0!-$a7;=Q;0=oIAn=yIspJ$!>_eVCbH&B3<bcceD^jV;dZE=GUVbaVj`PlySKA<_8rGWNdg<bNJ!cet$HXv?}*+9(EUuc}%J%lSCk3udKO_E5OPShTv0?-3T1u>6Z-VHT?npyltZ>fb%#@e(?+Ttcqct;AtR_V#FfO{Jsen6B{;<UQ3Rwhgw?9It(@qkHmpNx7<_{wXk#WO!jTty-=Fj!FOJDpsj=A+mq3jH>H(6wjRDGMO2Uj(;a{YZKHMIxYTv@YCRFZ7737PF<`!qQ+3n+#!)*`-fri6Zj<sM_O1X~+liluhkfJ+yr+b+T5Gh1fK{!S^@vrS9H=e6(fCz*HR}tvH5v$M45~GAFfhjfjmtnF{-nV%LaVI{ztK_cBc$u?1g~uENGbpmG;kFf0eY^>W%#bAZ<;ksQgvd-LSWyXTv34t^Lh*nD3y-J)jFSGd^t&O_VqZq+`+-}_6O8IIgXtxtNd20vZ$r!x*%oRQ+qjwdA}q%f)dnNKQmqA~uwB)d|wqezlz+@DZHo4j#XlXyJ9l>8rZT=KtXL>0iZk@d#5IJ|{0>v|&CiE)tgT%>dlybWJta+wI>>Jd+_-)-OJl)?<9d^p}Pr$jZ~N^=pLwKWV4<rNL7tnF#^9$wD_26n#}nH3ONtGzDdmEhS3EdYVQ^3ZIpW6DQiO;x3?;%j1D&>wf#OLMrPe9FlsdgsdJ|HsQ=P+3acG$%T77+fQe-$yvWT{x{VVzn22Ubg4>=i<%>Zb=E1<Bm<M|AZ{<1UU&}3$Rl&DuLZZ;M0`SiXy;91LiRApMdi5RSc^qYy2X_9kw_L!a{VxNGsgogJ1&Ah}KGF=m6qzL_d@~t}%<tG~`!B7KUtK3w9l+5C95{M~Xg$)YS&2V~q?;r*sZSX=@tkdJtg?r!NjgtWJ(%NJG;Rk`5~Q?0?K03ou6yUdTC<bt60f$N@eufLR|vtPOjj_N!2Dd@{Dk#C<C;hsbP~1ZPe)igt!~*Cq0J;jvE5w&)OgC9u5*rPWPHq@=`pw#lAhOx4GM*q1bL=MC|D7_eQ^zoWenHp0pj+zxtvlN0V=(Oe0;d&@Nu^~X{l(<%?&xdg4Y3jo6fgO9#Ef(KBF-!_~rp0mA!r}B<06e8YNom`?}-lk_EXd8yxy#p&@74_>!A<$M1Bcdh><6n6DleMtl$m?vt$+#<~jSNiicGx-9L`YWsv*e%?E|bSxo|OT*_E$@39R5LvD9VWJDjw`dcE$J_jVf4VWk@ZAaWSV1PlF-^&>1eiELoq~Sm|sotkceD<8%<+!A~z-Ke$3+A9<lAtUp}5A3`{S9KPMgn4+7Mub=JAU7{t54-NB{6Y{f6L!m=<81P%$1prVFhL*rURg+!B=v5>#AtQ|Xqa^&4g%oHqf}RLI;rK6p0ES-xgJrLiGQ?#;dP~4z0`njn)HsVAcr92oHy?Hz1ONE)vl)U(b|iga<2xB1KVz?u5~v<@fGm-tF>P|55Trfx+Qs4*()V9osJwSvFTn<}@Tunjvot9CW_ShVgo9*Oz#oGJBTX+-N%}zqf4^M6Qki)ct3FO`P9`qa&2o?e5rc+A%MORTaKMKBpioQrxecwcTU+rEvx_Yvo&kVOX*8$kemL(h5k)m8d8KI(X!0JFalOBEW>bjTz?xY|2~~Bv{;y64U9?W;5>u2k9*NM<Z=m&X!W4e$DXefhN*xVC+$NB)pQ`%ER36vDmK0vJbLmaS&ZRg!Z=Pb71x$GAp<`jtHcW~-!NA%+fCP=vhT>4bqhy_haK%>5#V*=;HYg1pjU*KYtcKKF+hgZRC1*J4mD!X3Uog18F;lr-L4&%7J>6VudJ8s_&N(t*X^%JxJ3PSVY>WbX-e;swR?H`wXQW)xgRA|jUD`!5MW_Tp+OTp!O6V3-BL+(Uk}3tP#!VL;3#egvJE1pVxT^{atA!Bjygzpd>d90K!SjPEReR#z!nar-q^Z_)hYf?yLc;w;#ivp*LfHu$o%U8ec!sDAF_msqjm2RqM-0H9Jtd&M*&;ieSpjc(O6{<`x>lKeR&4ndR^`sABK9Iw(gby9PmM6dvh$VO!9?I~bLbk$-CYHlUO9LUx?Nk^DQ>h;%hARGTBpa)Q8y0>B{C6qci%U{q4_;nC}4-86zDX@a$tj3z$DS9KQcn`j1<=$Knms_q89Kluczw`Lq59O!<;lx@{%7i(p+fvM~|IHedn>;h^?}YRgHQlvZ7##ySD9g{`x6)gG~W?b!Z<|ptn31w8J9EaI>$|-^nt}=u8&HNis`<J#s*sSm21oj-;d%m5pzrr8>U<<vLyF(#P%otqgmJ6L`Q({3k%6<Iu<BZ@Mz3j31_t=LvPBp^%dJYHWQ+F@8c7MA5>7!t*WOF;krXQw3-WsD3vL3m(KP$aBJ*G<hBJeNFIp9v<5U{(<+#;ck3gsdGzw)Y^OHOEv5BW{wXDIt4&2b#(GMj;U2pz=xeOqS{qM(D0GpI7BGpWs0YQEDd5t|CpHvCm0``nHLv!<JXnS^aeX1{(d)ZrJeUAtJ$W~U8G+e4uw!aEf`ZR9kMm2v+>IY9ak8enq%Z2+t01g3@F&4jpRH)-WYW7HMA~?=x#X*K%CD0-ms^f^_FDiyHg;Vlwqk%Jxm|EwJL)vCjzYZYK6(xy#k{So$ef$S8h95PHG_&5c!|8#vu@qtw-}FL)uA-IZ7iELZ7ju>cT(5wA}`9quxHpn0I_dTBqdii4|Y?D_~Ko#AO?6ZStW8xUm5|P`giP{F%>^GTSZ>uz>~v7+vSU?7b0+FUilxiLgrlQ`+KhqTKdL$;&+5?zDdH^gmJ5#vhbZ*qe5=3G{c0O$uakhOZslk$kOQiSVgwpD<j#Cz(ck6it^Q;@Q`bH8lJ<D&jYr><;)dN6Nttp-f9U%c45}ub0s=edsRHeKm&Gp4qrJ*-|ISXa!e|qg)dz0r`glz?p=Hv^MJjXH1B1)WlNF;?95JA~lBMr5uNEd^=kK71eaVJc*le@<ro+j`IM7JsEhGaBB#--9aC{=%=o1An;)%JUDd)ki+*O?1+Kma0youPd^1&IZw$#0uZL2)S3=v8jm#F<wpMOmRBQ6Yeog%{@F?;KIRN#^(z&+D^nHZlnmSyHWS}r?TEZ?H}i^OZi;ht+S6%*#Y0=&`ILC(k^*mr5sTL|r_p{EpxoqAhf@^<qV^H`*Teu;gC?Zp(Ql6HHZ$++*xZX>-g<U8-h#&TNBlmk&uGqD5xij`y2KH(tjt<jzsd{(k@vWBAuO=<jCxKUlA=6A$;pF(q<qo88(Sq@?m#w!0)5eMS7~F?u^eAld1XQ++hq)X({)C#f{P>z5&&)aPj>kMN%BVBQ8eY$i$nWfuJSPGkZu`gvUaqH9S^^6<iuH9(JMAys}n)wzP>0AMX=9fJWyzE%i#b5*(>%CmJFy#40TVBq4DD8nq)b+hP2Kg7Sib;ptq2r%UAn<E&i7jE_0NHDfb3Y=+{*{%Ix+$^YBSL!2u<P%(62D=AiL%__IiC<hUvFfG$XBj7pTvYz%C2rr^-kZhQ1K<)qDXrE~!(n|f40d^U6DNmxA3qOmB=MLV!#XeMSECVq7S=(T9dNqRvv`|+dl=aFt6)9(qoPZ1h1d|B&!CRxm1F2BeNs>CZ~1d(@ktdqnjn}CIr1n@t~C<^+R)V5XlSdMe9<!T1Gc%K*A2Co76ocatl<7>f*^|wrAu6=A;QAK~XW8q5eLymq!Zz$Qo^Olkc!nuL^2bm`>NT=Qb^sWOj#%FEwfuKjmV#yDU318)QBgBG;VG?A3&(_&VfL#x2OpdO)pW_WDul11HK9SNYS~x`5k*L?!GB}Vcv3VQCn95{B0kB+*JyOr9mN!$3C|~=GHq$t1O@w&^uHxiR4TAMK$WPAOujLR8&N712)-7U^sQY!zt<nY3b%NZ!7uS1}4;pu|%T8B;!;;s?^KC|MUsKl8R_dbk=a#yj<AOmS#&3Y7#i?h9gxT?ymUR0k)B3xU+t6)4+;7lsk!;WKWwm^7e1Ti2GGuVP@eCi^v5phJ*7#dS#JUBIts-5Wa?wuD)t{l`yL5~dkvC{Kn(;)lpU9u)hXc&Wryq?<+vVTo0#{xx$;ytxaq9)JjM@^BQU2fmK4@m@21#Yi2f~KbgoYFs$tj5vDCl!qGBm0^R_W%2#zuNe5&Hna4CRkD^8gkflASW%DetDbt*NYv1n@$Z^i3A_KC~gYamiOqWAM=wzW<RVeS%~1)cPz-v_5#h^ctYV;`feQ$8q(9VK#H1Iq_XrKNO@d*7J+KUT>aME!ZL=WAG%1g1*J9>7{kx1QW4to7P@&zw!DPt>@9A+j1J+0R6)HUR3qlxRWJ;Mh<5o=-DO>q-du*(i5bGl1+aT>$<MkhBT=o@xS`br&X2(<wOYrfsp!KjKjQ&5t`NDk4Pj$2hG8B>z&Ww`-w$*(7}N`RRIa9ojkb?DkJO1fy?#GI;jKY+FN>uYN$C=xsZy)Be&(ppybpb{Se*;L}k}qJsqPaT(E=fOCT&@5p9dJeA8Ah^F=g2r$ip<!0s6~#y*HnHYlZXwyhFAjd_iCQU0U0X;J~gD24z2o0SzK!0;P5MNRUq8q!}QO^dK?mVlfSA|DQjH2Dz-clO^rz9nsqmU6pjyNDHbGl`iu9A0$uCuiD%Kj3^<9_lJk&dB3t(PZse0^uNd7`D`sFOSpc9y-ds0Tv#g;2jDOQiG<kEy`S3k$nhvQs(*B0wCy7Zf>2jvkiP|etCXtzQZ67=Q<NO*T(#9>GWW~c~ai87NnX3mYkIpeu%*Rsx+<`XB^eNe#A~F@}oV$aXJ-$QJ0u(zLSZ}XIwTX>@m1A0U1#eE(d*&A$J@5%n8Hs-ZcOX5>&}&KrR>LdWmgk*=LY|uNI8o1CSJc65olunfhcJVhD*^eFpARF#d864X${(gdM8gn`znS4}YRBVloa%bLgbAdCyzPeJSFEf$EM>S#CJP{v5~rZs&=ICb&9dcMmL5`v_G$NXYlcx?1QRpg8yTBW!8tKTwv0DFLiHY1)O`V(WW$smxqVqGueQ(sP{Ro}rncl!giF3y*ei%r_HTA~9%}3?h$LT?b3;F_W5^%vH;o-UoGVROaFXqun53z<of-yR&p6_Jo_sRTi}KuZdVK>Cr2DVDGJ23;|SONh2{uUMrIcoval?YY|Fzdu58Hn3F48E?KxF57|~PWVjPJ^TvV+tiP%As36hH%W8Z1vN7rTa0NE~$&O$ov)8&Gs>wozx+*w~O8fl@%+`9*szO<(E0+u=SpZ<z?Q6@_f+uZj9ZL5X8vASwt3*SrzQ|mc2z$9hI;Tr<EKDKpS#(B7c)hu#2ghlO*#QY+#`RROGe-oVIcokw<wPh`_pWSh5wlbUUY%ADAVUUTt11w?FU3Z^qF0?O)I-+k+W8!~wJ3bG?~#w7l~H!Se5Tw7<Ph{Nxj0?Wlhgrjw<5e~m|r|UW2A0szUd&LBiP($S|`M_Th$FYWIH65yo9=w(kQQpb&*Y5Zoi>{SuZ57sWvZ=*yXm7hlV}@o^8HwDxNNK8Hrj=TLou6kyk_!!|hLWS_~|_r^Ez!h&HB>>$9dr-xn=RQNOu}h<z_;I0nTY4DBUwNrf}>J12Os6*#IB`2T#-NGZ(F{6Ar>ZxKxV>zI&QBu_fyTFJ`n=ZDD+bO^mlVvR^xr5;XSKP6?zsEz_2=Gpw~wpl5h?8}AOncamc!5ZQG05SE6viYqeKA1FGQ3~pLZ1~a90e9M1Pm{tunLVG5F}04zwKA3$k>E4wxCq@vDWN;mNKaM!?u(V4V(A0)q!zXA9D%xSjTFxq8Ng61U}GvTul!rZEy?~+glAkcH|Z=Vhjh1WM4^{KDMPlIQIF@~Dq=6kc77Khdr?J-c{Zp><EBKnKx8Xlgm4Vr&t;A|)YoBcV<qR1iUEz{zUtkGi91)twImjkv|_HbVG6H85CoY&_t8%qrn-&>%n1gVP)nXT*laJ#LnPfWuUJH=g_gy}taf#M-a&K0Rrx<0wDkEJGGC%uf--;KHmMvWz<lb*RK|jtp)4(n=KOBi1%ZPmX@E#$jW7jI#Leoc47aZtbq0n47wQI#PSx`$2BA3VWfOOXR#vUmKN+(>Gp<DaxT$#Bd5X=F0M^%}hP!!pp{z9*^8w^d*)TeA9JWymTKYO4A^c;|wWswwr5?yeWWx*sbWB0dpz|4PaTIwbPOr>husg>P^M}+Xdk<E3tctbStxX$|KvYR?a7sitV_w7e`QzH^Qh58sB@MMK`_Uaa&B=9u1E&NW?jrC0@7+`Egf;1s8R$7$nDj>G@sHuT!0MvT<e~cbgzp*@5p0lS0FyDz-6HykU@<6a&qS>&4?;lqIF{z=)6ZQTRp=rhxY5&9KpLRaowq$$59I2pCcXxp+7JAIyyW1n$Xb}YnRG(+`w@=;7k-V-&(!(=UH(X9$vfShAYb7lIq+KqBgVU;GdHB^(HW6GR!ZiSb@*fa`mePV*OTFdD~!L4-94|czaHie7MUtZ=&t+HV2@#pnRmD<o4pSu707i1BvQi%6S=g0LM?C-iUd~6UNb~w93!)_#02P@*R)K21sb^BNL6;?<oz?5n#gsJsB>gp@S0lKDI9}7VP*{Ny9~$+H_~u^(rLrV3P%q)$0+Q;wD9ChaNc)x<{{@-2Pt~?E~KfI)V_05&QMukJBRg*{a=XC0}&q4ff#zhfurT68E84ON}RxBP{M<XH+!xmWkr0T^u;b_=y~n6JwPh}YjvA$?G}4U*Q+S(yrFb4Hnm{NRMjd$cqP!tS2f`0V_v<(3TA~plzMRo`ATnUOfQ{0b>`dTvfU|F4gQ?MIzX>EAEMPe4-*8QSIK5(wxK-+t_@9pV;~^M!;U8<4dGhOvKrwNnraAl9m1?nfDzr%0*EGrwi?_?i?l#7fy2H4DT6v)R#^h;VPiHlagN7Vg-L`1n)k|tdKY7Rpnjw^2$Z2}*aGhHo9?ljQcj}&%1h&h<%nG4-<Yxr%W(V}l(QWRY48M36(22Yd=I`>#~d%^bD<Wq4k7%T%65WndN<Uq@PjQQWOi+DfF0U-%Qd7YxdY9XiTfmMlM!?j6buV0=19~>_?l%`ZPL1l-CRRj$y2u76q90^dR#!GN*L6~B`Gkx5t+N{uLA>5y%-{L2okAx`JwKrMIZUoTG$u<AA|$iPZZslk<_5hbXlB6CV!X4&<V!`&7HAT-u$q@+k?sHnDpCW!I=d<8u}T7G)`Q1feZE9jji7boN9GF{t_huhu7z=vB2mJ+^k(-l;nZz$5JA0;TZNy9cvfN`^sU`$e01M_W*3wQ`L?F{O0;b?Mp_@QFs!n>@i?Z;=ZQzBqngtM3g7oUB?)nxfU41-|)*@z)f{mDTwFhFU1~>i7y2RF4wsE5g{CtVcLi-5%fdmG15KTo)lXr=@pe#ta43CY$r{T0_E8gOZiiP3cBgn0BL5*i7{#-{i?K4HwQgRN*73Ld;1rn9YU+`hJ+gUE&=7#=sb_IafJ>-BR$sep3GQ~rsg2}(H*)+=An7aDLm_rvQt6lVyTm1q-DfT2DLNYe^F^6QOB^<;@)IMB&BeFwk4fIO1J_7GR|*iFdY96&+b%X{B;6Fg401*-KjPBlEAufMS<RU<5hDh)Emp96jtB24CwGMsB=l6sRA<5Rt##wz;TA)PR=pzg2gO!)ullA>+H4AujR+0*5Nanx*YY?AQzkr5K);hr<nJM3$1z7Ekc@>ENL#Z+!&SlkCx0NSDJ>_i3$v1(ULO_pdWl#Pc=lTb$iriUOGS8&r4N-r{y7;rV6_mI6QY@>)8*hhyVZ0+O48Bo<F1)>}Hv4rHN(PP^xyDguPFIZ$LZLxC?(urabr}<Q*9TpWC4}c+Xb=Fzs0iz2G3n`4BhXCydi6M$M@I3+*bsEb-N;ge#D5A6b`(5C3>#+MWXP4z}Dxaw`(#ilY^`xDlcggs?lvs_!aiq)}>?w^7#gO;e$k9Q#x;wfOTF4&LFT6+N=e!O5PrOzn2jt^3*42%IQQZusEepuLDME4Q{q4)x(o7au}v%KXVUKkf6k5fNf`=kX|fn4VzMP!preO$~q8Fx#6@uD_VD_lTyO@`H!e70Tmq`{!D(0M&~%DQG}jurcN9^&&i4FEXTm#rC$3gm&!iaH^b`NYozH)f9(G{?Rx;N_l&SBM^?IsC!P6gcXvIjpGfH<L=gvEQE8o&1(A>eSY=(Y(D6ewUSONxpuXEn^p3S+r0cCMx#vJLV?^-mbZQH!*B`CRF-oW(IwfQ&ghfpLwjwI18Y%UO}ui^TB5hqJKZ8VTl|J78ukMmMgh8?WFJcKj<!0?z%2tauo1l_Y})J!1DCHFbdU7ZW*ipy7EiW&h2KzmOX*KYZ-RoUj~l3(Q95D&3-58?Uy>$8#v~yNI`M%saHU0f0pS7P0oegsi`Vm++M}9|(EENTFXBO8$1XN%jV?<qm0kB95}s&LnwmT{h6Xp^HKA6dSTeN$k}i>5Y_ki?TfAQ_T5idv{5t2rle1BFoIUj(N&>;NGs4`P+|mbf!)%-A&nUCeg+IbKU!LBuMqrHwxpQZB-dWsx|4F*d;U|{vIXxQA5%AkEd%4=3?2Qat*y9}z*JWaES|hoa>mwO|*Y0&OtVrIVp}|4p(cuMnpQqSQ=C^^|+;ta?_lf5PUm0dS^-=HrsII>l7@S=i%qBj<Z!i$}rUp)|!2F_c{DOdhNEL7(fkYrwpP(0J*ejFz1L)&KbaJh0uV2rcPAC~?FqjO#=GI%+glbQ5doc&?4plpzVT$Y2joWTjJ+rFGE7dCX>#ADi;}ilr#@c7s@x`cy;Ve?@1YeIuT84~T))r-!Ha**y$z)bW!7y8KHC>9U%+0Vxh8m^oVqF>S!_NT~5sIuioR4n2OD9&4us{k@3I<SM;gUGmi_L&D%Qft)#oC32-M=ufhOh6)(Q0H6pz$=yje9@%GkInL*qD&spmBLJDo@OVAye}oLZD5K_J;I_m*BQ<PQnzmH*=;muM0vu?%DJ>j^pUrrnxV2XB@|I+#PQt1)ymtG^?&#qVgy})Ou&}ys!y#>x7%*9jH4lp3yjZgqVDVqzI^7)KHz<&LhO*LA)c=imWDT(r|1L7{cgQ5E!y89wAQFvQiM3L$-t5+jv>2EFB@BgWNQ=x0N1VYrm4tWtD`JaO>u!)ZA;3a>W9cUn?9D>9i_2Fncp)bMl^pL;OBUk4N%!8V@gFJPqIIz8!8JPxfp(5p>FA9Z3CoA6S;8xgkTN%k84`be#=(`CMj?f9$QZ!7m!IJZv19trt(;vM{g<WOE?K)h^{lvc}@q;fCrXm`E1C05(K2hz!k1Dc#h1?OLMjvkHi(9xiM8=ca6apd`Cr!4&%y{P)70OtYKv2W7F!UUwpXi3`K<*UUPrlG`ZlRy6ZVb=yQyTJ{yTo?Z)z@7Is%zC<#KACXT!H)sOew|rPkT}*vs38j-;DSivHt1LO1NNY|QlFHwA$=Tb88^tD()EqEup^MFB+-{i1FqbyN*=13*Yfaov9J44kyAzACW+~RqIy664lOXgb%=pje^VvKn;hS%ND4FG#g(=Uhl)*YUTEOS*!YZ}l#*XP%d$WpCT)Gm=skzyW<Llz0qobqxI+S{Ncy!1OV(%XvCnf(nKBBXB5!1_Hj&%W3xgj?qj|^fC9ZtI(>VUZJha)zVpj%sNP?U2QVvJ-rH<3&+o%CnZV20eegx)I3to>XiU9LR)``y9JSu*AkJF0m^*op9aiWr^SU%nlFf8oZ_7a1LHG3pF!hvWNQm#>B5YqFq~c1+j;+$DFRly{rW%SV49{3G;WI3xVlRMBz@ZRKwOKZ%5T&acxQoL(?4oZ$ox8z3+Vq&Q$jCc2!k0tuRkLvo5SE<+S!;SH{fv1^_xSSz%aODQI3L2^y=%i>#aw%#-D#4gRMeo=B`LOjLj<yU4m<+>y}<~Da6mvP)S&kKHz<G71(o2D6=rfG)TyBzzCKSOe3GHl-7M1AXsU}$sD=Au&yreP*dGdD9s44aV}rq<*RIT@Nz!_?B|J2~=(%;9;bbaxG>7=CVzl;Zo39ivXGS553w6@T4yCtqJt>{2#YvRj&6m13E4r6RNFIXRCAv#4BwaApaonrW!AnFXaRS;ZWym6|(3Au@&1CO=V8#%*8bvGRPRyzG*ZQtUN4xqFxbg?QCNJPPDdd30Ll5YIvRa%!Pj@1ed70evFuq0p2=4l19TM3BA{Me9`UY%`{OMSKn~-7|^W<e*sG!^2}zRp^)lDSiYM3Y4J21QjP%gdlPExOTZ9n>EE)R;y!=H_OTxu33j0=+?bC;~3-2;hei<UNR>EfMMi(ld2JJfQXXQ>GEF!Kym{lzZYnCVUi~9EIAnHq)80srkO-EiIR!mN|jJElbAM*?&nJFauj{eCLEA7{1nB$Dlc51fd?uqE{HnH!Z*0^016ZicovFMmFH$>pw=taGPf#|Ux#5KuD9wmb>QDf%u77=!arq-ug4Y%Fo@hjsoS!mCbzl!o<+7m0t>RNIi0ppr@VL3Csz82b#kX#amFkYj7_XBC6vQE-pQ5P%i?<OSTsmi!51z|HTRw}W=U=vk&sQTLx2HhxgY}(K!{L4kj?kbP<x)*iT*NhBnnVq@PP*^BJTi#2_o1M4kyeUX?H%jRC>seY7~vC*M&9hnoz{k!_KPLFDt{AT9L(A#U!`*bn0+<4J0y1*p=U;LpBnLS-OXWKA&+MN8fpiWEv9k5hezGYo$XP3xT01CAFtJYSGRH+`<tN&rYf5%b64>abk%l6j*Trxkpiy#4K7mIk;`kZ>nMRyhl79-<$rJO?2NlhOhyb1$sJ~5VH<{0~M!D7%I=-leo!FXQFU-K=Ub`NHK#U2aUNJ0HbCwqY(+<2z6X49g+EuX{rK_U8uxV%%l|7kRT`kvoH`OA`=QlGNDki3xDLK3)2V=1(e7rNkcG(jDiLc1PBHokby7&0N65*h8^QjA;E9BLFEM6rr2}?ZIF6O=+H4#26XDNjno*gBolW6`#-!9wmLcw@9g&p-*bnIDB9*3?Si-f!aAh_nob(g5A=4c^2L5KC*kcra!vHzV#{~Zsp$}|hLOCLh`8@Id`ZvF?|K$u(?aWIlMBWb6*&0DJqA@)j5zN{U<hYhP=cReOyBaYWd&ccClB_^^Le*;HWnE3^R7&yx-pE?K-2QGJD+oM%1lnE8sFisaRYHBvzYmv+LGq<0=xoC%Bl|RT3s@@DwG=25|ZRD58Bm|?sd?BG`XG}bP$Nm#H#XXQXqh%7%s?-6JcWXA12URU2zKWb1nC}bcdN=4_kNn7K{!wm})PLE}gxBSXTSfAb77oD8d^=V9Rfl?oAMe*ZI8LR=-;u69;<FJ=RZrsZDw2)~<Ev+C1$w%1W3I;hyu0b++5Hm@2b|2ugC0-`F%^=?TRXi;;(wt;cR|v;duKnJA%lnuNC>Up?C&Yj799h{8cC2Aw8!8PH$rP^mj}Fl=vIvaVI$+>8uG6^PhAY?%j1PTM|XaiN9a(BSThzx)5hRLfyh5SZQ8P4Ogbl<zBv`pO0t01^lYw9MrTHV7ypTB{KItS##W93L!7z!g(4K+zNIv;Vr_<VR;^gec{E;qUR@kDU|m%3)Y#l>W<(ebpGjsQRSH@?t2J@vML*)s9-NX1Y(GD<f~Y1%20^vmIxT``XP&Yw_Hg^~LcI<BpWsjkc1>3UBO!nrL3cM^g=Q&W)0BMk=AQcgdr1mNJ&dd$Zqf(%{T(^QJ(f9Yx&O6~-<#JTjEWT?nedJx-n*qH{Ney~>mlWRJI~bs>BcHd0z4eCK%VUs%<Q=2`mhC(kBW53)gPCcLTBUg)AVJ@_+<f15?*JNLGOXN9jd)}%B~!5XX5Qwcl|#Ck8nRLTNzG>sZFju%kzPPz0WMN%vas`QST3j<8Yf{j=$OL2ndqnaQEN1*?p{ot2e*$!k*Ocx`_cV()n<|#0bGUXpU?|3?4!br|tJwV&l?UwAqds~ZJNq7|25b<&1u0MwUgclMRS&5<QP^W~4dA|^1=vG7iGWNb`Di6Ejb=nD~>LRGC*Srf1WH2z$HAw$?L@yN56n0vaURqjo_KG@s+Np37ilT&(btzPIS1yh0uH5j{T(%k<`RkRcj7~v__g7d~a?3AGeTSM|`u#Kq8ZOU@C_JkYqPz#vTxR#A#RxtvqcR;RexX6}@$!MbwQEn)kqFD2t2oE@cW!!r$;HG>U3tLC&3Mp<h!M?@O6;dXjQSF`WT91T0S}CjjQSNmb*TT0PTc<V7f2d+#na0ySaQzKox#)Z+sOpdCR(!uktL-x0MR8RE9Y0waV)r^)VDM_k|^?@kmJrUiAiEGbBu`z<SLV=)X3pe>3gk}aQ(33?}il2q-697L9J9AQqo7Xv+Bc!wvty|EeSppS7v8D>{t*zW|yIa?6~K<=CNM)?(88{O2)H%-%7qLAmGZ&@YEgNjQ67l;&PvOxWBp*IMaOB3oH_x@yhW9Dg@J`+Hff)zj8>-#!BxV9`TL+so+|atRoj8+U2mK;)4G=+0f?jXXwxroux_o55ejY&?cSAT^JZuA4I?>0~iB&t=?Ep(>!p8X<-lgLYfp<XrMhzr5sp3ktLOmu!4oKxjb{?1NV!JDrM8u*&jd#9mnGkc7i@@-u$e<Jkr1aVCX@OTA>M`NnX-kB(D1h<=;p!BNw3mBctFX<30JLl_1uYtC7&$^=pfkaym}!BExeG%y6Itzf$Y5@e+PDdh3H<KLO8tcHV1=Cba{|`N){VoJTK7b|~h-gwRF?urNu<>q_J*rAnNKZv=jbC^1JUX-^_I7u*eU5#<H65nH4ls9}9fs<QNjdbqmxRtg+os#=CPlI9zTQFv37u!eN%;eRlZS|)OdrMf*C8@_Ve#UZ$`1<W(P@nvX=T+{CwwD5aya9a&>C&gV3?0taF&VDEW5XWewR=&W!35|So;NLKIjP%L}_*s*vORn+{Gt_mZN$PRuz^V}u0z&(O44RE!VPQuWrm3dvSX5zZ_pLOSgXt5lA#6`j3Kwh)2I@EC6H!5KwgTP@`w;E3hu%T}b=L+$eeTB+aDJn1W1);WL^x_wgK;CvhM0qHFBe9LLN}>5!Rm`|6EUp8C1-QiazHVZtA#XBg8imn?jG{%j3}JOz*RADknS-rik^kj1(hR$!-ZtE-T|Yz&Dfx^s6;XG0^lOtW#N`VW?jy&wh2Js`fe{x5Fo2?i%o9#=)cJ~N}C5da06huUifN;X4jJved`C_2u~KqV%PRw{q?Bvq~_7V*|Q2MHDU9v*i;=ru*X|_tN0pFNx<zuB@C;Fsuu<;MsmiZ5l#K~>L||SK1Z}Bj%Jt4RM$RaSUH;HByHQi%^>;MDs7)`MUya(D)bc_L^>lW6Np>H$LN{UUS9zfrO9(Ub~L&0j45w_){R*WRN%z6qyh`+WW_SxbTU6ZNPDoBWSt^nPK>23LF^U5OQhf{cQ3k(jf@X$4nQi^#G#W*Z#@YI@7q&Yb#t$^nTX3=>v*Y;_fDezu*ch^2Ff{J^i8O;dgscFSot!=pO&8$D*1wujjF@W%BqhP`AYi-Bz>Y<^S7L);slE<wwEbM^CVfMHY^_B8Y_^qW>E9p{`Jv(Sj>Pk-=>%<b;hC(ewYhSXj-p`(od?@g&J%R{BR(fC#O`zDoKHzIilIWr}FXlSnyWy$!XxdxtkVk*|f!fER!pGGjSYVKWd~4cwAuDp7fO#hv8++NkLew_^)e1NT}sJsuz)XlqDuU=ty-kd(*>7**k37G|Qio8>PM#ttS_}>cQaJDYLlfoTO%b@Cwehqbat$Ky{#b6VdBh3a)R1GuW?hsYMvWwZ6{Rb;|A=y&o<Wqib7$iBr#a%kkhK;xZvn)_T9>Qg3gt@KLdV>4e~o>9SB(lcg|9*{8(s4NPuwUAM}Y=?C&U#t6OrMd_Tdyak%FA?3*z7MN@tK@IWrY{o>L2W52Gr4vTG7ZI93$DRj14siHizLlW$3+0-Y*gdftbfz>E$8pP)n1jWXFat6NtqHR&HW9Y`gw_y0%CI2U9pg~<cFVOjCTq|537u@7qEg_qpuXM0CIUNcuZn^su!`gVExz8Vrig>Z4*?bQ!(|i{VqXv=mba{pO$bBse5484%b3;}&ZYsT`Os!5wf-u`F4+>y&e5@|m$!M%ocGL-0DS<y6$FhlYsl*|)*f_5xt*f|4f5p7n!-liJK7}7bnaBL%2!w!sXqFxn$YQU^b8DCQGVC08`g>TfPHxD{~|R8&PvT!(>H;IljNmexuKr%uZ9>$Ht=P2mLd0um%vSM{z#nR)^f14HdpMD&d}dL%%SzzI7qxKkN-))ZCv&Q5Uop9XmOegolBdc0HFeAnm~&`ASRl6|9K_e0IPhg)b_Mt90DCC+aph(waKY@L~apPv?38K=mpOxSBMB?&SU|_^tKry&+)nCWpMZfGl2!7=~mHJS?v@G_aJ;bqX1puWrSXqJQ>yKCp}A!<Mzwk6mv#UKVaE=(^Z0%c5#^lc^z3^ceJU&g&U-9QfpD}s{BZ5D!incwv&||WD%!m(#t723{^M5gcbSXqGz@-r;=CSt+rSt+yMtIi_ZjVJ47aa9?J7|D&T&4559e}J9idyjscBfPq?N#)j!yR={Q9#4Su>%0@P;gPcVl+2P$ji<W3#%+yHNAz}c*w-%<^5TdZVGN5&&82#rUT`q*#@vF~*8Dm7R5Z7ScOiqOkIRFo{E?<ef-A=#rs@g8I2b2XoR$6HHJA$q-RQ`{eih0VTIb&q-N8?v{67^i#nTrj3%@l(u7d<Y71fl(VC)bFrP<-Kw_K#v-i>%aR|bVAufW}l}A_N7i|_`+W6fc2qlN~a4Z_(T_kB&#b$x}oS5-`^Nk_TQjBIx-;1#x!}V)#X|Z1yQo;rc&97iV8l3C+ZOYzz<juU$7hm4MO5Q%V3oc$t_=t<zThsD1)`O8<Yx1KX9hQHY0}|HRy{E@U{o|1i0MZ<^j11+Xu_ggryCBk82kGet1@~;yPbj#{RhceP(#?Q&O*N$}tZoTdlfsuMYXQI+=(5UQk%)lYwe;kj{px$TzZ2^Ydm>5(5qZW*<hK&+eMlIRW)RrUsY~5#nOb;(|%&A52KlW7IG0S%qYEOS}!G`Z{!6YWvNY#aHEJZc?MHDbUTIN9H2yXdVKpStDxwKoTWL%ux-Vawz;b<FP`iv6-11Qh$h$vd}mKJTEUNfq)Vp9VR5lxvD^Z#z&>D_)`Gd4w!~;XOyNGYDB&i4%aMF_Y_1)qWz9Vkd65xBpJP#Fnn<O+w;^!vzIeonBH2B#Q`ZmG~|emx+#LWJ|o6H53>)>*WdrbuZ+d9gZWhnLX#Wrnv$@w|NsAWy?t2#3z{J7sxAL61UXX`Bw)~B@7?|&-KVpy!6MU}${UBionoW_TnhiS>byDcWKbl%b<yLyyA>}BG3(Afzukt60-y0T?a+tHvDg~Ty>$qo$8BAt>b71W=G((2)-UZ1nJWGe+JZ9d8a(OC*=5%47z9z`rrhqv=-x?VD4LMYXpRYflV~jM>54F3J8^YojXm+5%^DuwpLB0Jn_N0}&n7XhdlA&3inf2LE#OBmzH8`sdmj@}z|PIB{BcPmL9DsWTP^bA1V(C;Etn1*aU*<3Blzrx>@kIX(=ppXut%%m&O<aMuP{EuqE?w5{!M;B1Q?1RQkoBS)a_+9&83CNxJ1%c|0GcW0TQ@c53=&?iBvfe&lTcLB~Q|==~x;(kUdYCk|v;4@hV%)SNb+nh%NUu0@c&m;Qh#a66j-Ph;Nk#e71!*_i+0nvJz=0+<7Amp9YJGvmnTYKdfd6{E|5`X|ryNJ3L5-|85G%u-dt`1FIE9<8phAD5ub~i;gl(BO?$y(nq?LZPt0aoNSq*>bTYzFWNFrYe&LyL!6OmvxH!gK16nO*ze_}+u~@@7wE+HB)iIDHZ_1>qbqXc^|B|(i{1mhe}EI(21?RZwW#n^D0u!>I+K&mq-`M9rh&hr$<H41IR?>LJeFgHPac<4NxZaExF|%dALj2>sSwjIt2?2<Glp-wq~TC~o4YztD#ixj5%|~<)G1xr!YG07AbK4*OJyI2BO?>}K?WciJ9{l!BY(T50EwZ~vr8Z2hz74{Vh>ngjMelah}w7at&I$0c}5bc-q8L=Cu?XtPo~4)PA=(s>LeGrIzpPvY6%{WP2^lU@FArr?$F2~z49p^%h%Qi=72!HMvCUjM=zj#%9FrdRt!~$<eQRB)5<O<G8V%s^5;&Sl%YB5`Cs7jm)Mil$qKqHySnz6Qq$Ja;S7&}1CtQU0j}W&>E{i!;*T7B1OvxDJNQjQD{)jdQ$q<&M&6i)tAHXflI2;&a{pbY{Bjr3AaM`95f`MbHYpNFLh>w{GNVU->{dbdiaJd_S>zzfdvKuQ3Dau*<nr2DkXIq&*60L+i@pM1{Ag%4lT@b(xwVez!hw@=E#^6eQRywa!{M671BbzpKH+xoLl9v=p#*UqfF9nH5}v$|2c`2az3z@xPYrh2%z%g_l@FC4cN<u<A%Hkmdq2`;ftbLDsJlig##=wa%qAmX7wBJc1^8nm?O@0Y63Yfxb+-JI9%5wgp|mbx%z6_VUh@P(J{IzAyO>CfFj3T-VQ1CVMr+YDzsH+!I9@AU!r76F4#)dxp3KN&?e_pZm>rU{oq(}Spf6IG6D+1u#oVFV^9mU+NxHDcUd&xAG&x0cD~{3Rh&}HW;OIKggHF@O+?QY<|3%oHZ<rGg0BIU1Yzq}zWBIZ18ast5j{HrflAPZ{A`V3f{K;HfC2JkU=@d?tHba0DAor|P6r&%PIjix-ozSMdbg$UiT2>2_3J2>^)57YZBg7R63Hb!?$~i9~6@0Y$sp164q>-4@pH)OO47nTqCb@-yTE^Z8gokYi?G&B0>@?J&Ndi#?y`exk-W-T*zftfsO`8QXb`@++70X`L%{}OxfIFB_-V@-Gkt+vQ=&-IzwpvvcrY}CedZjj~pXyUfUw0-T2x}wAw4c%wQwkC8IC@Rx+<n(5xR0WzIdtdrx0YEhyF1lpzy6k-GYxHU5XyPRwcZ#llpsepWxt^1LB?6n6M$r9-%8%u()3Hp72@P{g{Hkyp$|?hT#0=yp$WH^t?r4lTIDEAhS;A>46KGQso-4{17Rtg<}865#L792q_ltuqjDZWb5SR*eMvS%0TK1Z?x3XNvn$b&U!J#hR6(ST0Gcrx==Pz4&g3;9p@uz>G(gTD2TQue=X{{1ug84GFB6^b{g(7-RVCn`rOgUeMPYnG!=`HlsV|Ki>#bH_-!co_zbScp8&XTI2_J%M{`=2uB!<GCOz0va3#ih<i0{Y!#Z5!7JrGsa?++x<34eBz(wHZ4yeL`m!RD-6e*<8CtJqnSTiO<6UQ&!*%K)1!DxoQ5kd>mb&_J-PzX9e&XuQS))dE+||AoY!BvH^aRgcXNX;mN^8Woc$&rCy)P*J%t&o+H<AKhXm{V4kAqbDRXCE#TpZGdhvxu+k>$cQ1sAggk1MSu%sBjFfO2ouxrG0~>;slT8|wd}U1PP>7~Oba%_zZXQ+V-|H;(yz->l7{~LkCMcq(3S^AbRFz;lz{@U`*ByK=$j${qO?5{jr7QplLi5Bkmb(nbmy=zJp8qvNtnVg-K|8+Ra@QIAt*PZ3Qi}X2l1Sd8(acJP>!uyAfDkMiK$*L#DNR913ZQJ36bDEH%BlGD{J><bLXS%de_Q@&=9hyWP+Lb=REmjdmbP?e|jfKGLgyFxX-(DCqN~Jy-hgGzJ<!PX7J$EjMY3;XVg7Fdz2^xqpKk9B_KiqkCs3VVAI_tAHh9XZ1c?YdB5_Uh@c8#y_9fANiz2loQ;eF*C{JIku&u#DWTJS3?PrqmSn>Sp_6LxUhL}*bB9u9Krg45T7N;zj;2N}NukAlPImKrHp>UFZz@>-Jk_i8n<ABu3Yx)vn5!+Nkl{vPN;#a(uTHsAS6p+jgD9tFaZDq|o`R*gcBH2lQB3Oe*^af)BV@Me${=o32?JHNB?w+C$tmxd!d-_%(+3a$-^YA~M&_g>$vF%rz{Q2b-G_$Jlp6>@D}SHYWq|K(**O~Gq3BXzdK~Cx7St=0V$}@*S0ixE&k<n52&WxcmZ(BIFJt1x&hBB`X(e%CT)3$^j#}NMS?M!EjO!EF7|5KDu+)`yb$stuW&>WhU|M%^YFbdOzHlE<zI!7xZRz|qgE%jTGQd+ZFyGD@B@3MeVWXbSr3q_Pp?`iZbBst3n25+K#l};3ZP|3IBWjwSrywt}F2Ofun+fz{t3#NA$Hf*A7(=Vny>zqjf_8nU=<T4%SyKI#2#CJ8;QanbawXg7X&b>I^O1wF9ub8_HzDf%QymT~^yU2Ax^DnmIZILGXa{q$z~EHP7NHms`JCP;8A<I`HG&JRs<J*{ya^RM-!p>%KjMB|Xbw=ki&~DU6pg`UW#y(|hG^^M6k#NQ#hSe?`#+D$v81*L2XrgzIw|?k2+$wR%F6c&9{4?hfG7i{&SQ)!=02fejEN<{;o;Kh-2|YzcVF|^*Fa-0x0V7?P*sL@j87x$V%$g$+oV!y7f~<};S|i5^w*CjB_fX;OP{5kZ$YJ5K=ruCrx5?j*KvM4@-qKLg+4|)v}SwRvB~e$0^>(Z;b^Q}uTfFWW_PI1u`7U%BjpO)+QqSI#~}eJL4^4q#|1^<-uoKZooGvJiYWNpRbk7?Y+h^3Mv`GLJ0CF8ndDwN6I&O+*?5wbHVux#n?fJ3OI=>7N*&~`J_iAotili;6Fmd+;IJI*0DDAn0ZTEaOHWn=uYsoQ1ZyGunL}nz18mD0LSG~`k7n9+awiS{3iH^|r_IkwJTDt1-nSc)f70yUwvx;c@&4R8Kb!Vh)r`YF9*zv4!w~`d#(k=Mck)!KkRw)zAb58bx@x%YTr3i=_@j2y4cekLCZoP;`nyY3@8ml6)k_&V)%uKWzX~n>S7K+#G$}}%O<>!Up6t>89#wM~Ekoj(35i~1j+^HsBKAHc4IUHtNZO3tHA%GqF(64U*0Dt99Q4lYG6rsA3|`eZ^q*t|kn<{xVH_W2w1{dC`s|emRL`$oQqfsKdAy+8BTmR8dRjy0#PTe{P&HC32)zmyxWN+AROr+ak=~=CSHC!HFGCbAMRy-JjKl%QGv`d9A2f<7Zx1Z{rWTG}uh+Pj38pYOqq4kXtmS~9P1n*-+lW3GEaFez<cFy>q-mr?2s?W@f^gH(S#{J-8P?}(scVZKt4&rN!9IWI4{G$#Nw-dchIoT5L>y2%rkMF68n&|-)-)=TyYSX0unJG{6QsySi9}5bWaj3#)@VoQjRpw_UM*G?_Y|>tq4U@scx}~4Yai|FkQN<{`GmZ4sj5MSRjn0&>CFP?3@vq7KmZ;%H1D|WB$ak|)IwkBX*R)wzEUKZ4Z`UOH~=<h(zY}|;~A*XLL4p;nrg^pDRl9!C{$t2aF+^jLo&C;Bk18)Li6)ng2XdnTfXS5x{W0&ve#t1O}(sug@6RZTJ<02@O9x?tld6Dxh1=F-jJKZ0#gA$oNmnIv>E-NG81#afiYVJbmsY~5X;n1->VeRr$GW$z3_EXZ!JIODZ%M6KRbB<;xK?@a`2clf0Bc+BKIX32-e#Ivkvp)lha7dDR#;puDMk}ZgVjgTN<~v=~fZNWJt+R*{=8A4r^Z4H!^;+1;NDX+#_c|rbA5<se2Hj?UQK(s-6Nz&nS?;J^!J~2+*7X4oa%u(NOuqbA#QDtbQEFF9@ipmI6;rY?NH@T9RZVe%+hdN@bYOKLS46s-0Kdky1L}N$V|Tu1K?nGDjn~VX#aY$KzJUq#t~w-BSGEH?opH+-5JTy2@-T8WrDjZ~)rI0HR4!BLFN$bRKt)YEQZX<hs^Fy4IX=5=ftn=vK7kDa7VGB~k=xQlcLCMi3Efxd<@R3Op>HT!dYj+HE3gXG~SCsc-v=OmPT1D>rHdHq&3n7#K?{^0d6K8eIv#wGA=hBx9ohy|<(h#B!Cduaz-@ssKm5M$|i*0}T>RWb)z88m)x*eqM{^$14lExle~OvdF{<Hg^il+A`;&y827ybf+I=M-~#GINQLdJR4wvoFiT2E#6Ym7VPe8s5qMPt-aDBq52o_+S5M*c|<1Gs{O>CixmW=PmnFvRVNXtNeOloI=ok3Bt^SQK*YyfafX^l{Z4M6Rahzo^T<1->a43>t%+>bc{B)s$Dax0(8r~<Z5b!cTgB6ox+BOm2xdfbmaf>SqhFx))rJ;-`e;Mz5Av8Umh`%W@X7tn=*{}?)kyf70$@~3WS~Q2OL`$EA6g*EAyLFdgX5@4cN!C%H#|`%Czui3okJ(F0&siKM3$}63m?ZA^9{mV!5xSti(qyvZs#ap)Vc7?=3@P<7>IA78EmQaX|336zlCkn6kNpp6YXrTR#MiDnh!e(L>WXUn{ieoE`!(#i~o6dTj^Tn<nwIIvBB;Y78lb3jaD%lLKaaPymc10UE!;Rrq!imqqU%@OXG+T9EYXY-3U2Z(D_tH&C)%=(I}2d=ENrstk>RzYr>gaqE=*~(HHoW5GkG4p-FuN_|?EboD`W25xb8&aY%arFQT`zPH6;3rxd3@EY8v=<yb{B9g|z8ahrqAY;O*U&-++KO-}){bhx!MMgBPflW)3|)W*`OWtL2x28OkF5Gm8b)}p|Oz_FFxXD%TxfiSB8RP<38>7@2nwql<I<HEdP6>p#5Y9mC17o~_be->@il)r4=V%Hc(G6WZ!dygGC6x)buGvHqq2*t)!9-0ogCZyNGUm#uwdG@HEkJw$Eb{DD;PJ89)>foMC4gFJ1fjGsF?!v?bjQ%?KAmqo~a**N7J+AA@cpjj?3jWNS?R66`uNgauv#e2PsT8zqyLTgnXa2s)c$Wq7Fbmp12L+c3^}2kWMC^6>mxK6lC-0nB9_hgWf>6R7I5;GG%*Z1#S<tC#Gqn;bq7>hkgAC9vNT9I3?OcnEurFL0NmTucY_3Wjp%~N<%vykaGBRHyz|K|Z0e-wTLfC4X)d;7W9<`>_`EBJP6N-Apo9GEJu!AiJYYl{=o-jsXw0u$C`_MZ<=LQ*c`b|kQv4U#6<(jfjyjc0})KP1!C1SNEepyK^q5>aFK8gIi^ngbGblLU^^iD4<ktWp_Gh?rn2npj_8mkHNrxBc`T>UVJL=Ua*vYg1qOd`a}7ce=q?Z&OMw3uwmJq230rjV<LwWS=ZE#=tYz5*KV!(QIIT~VWm$VV*Z)M-J;#3$2c7xIfaga?Uu#GjB1w@4FFAOcL@PCpCE=qX-?TY5aAfa7?_aK}bEUI3tU%^uXuyQA00uEI+auxv+rO?n^$EQ`^U8`(+W2}9z^8rD}ZjVr8m<(+pOBhO@{AhG<kIR!gE?f>7tR<Zs)sQg8<Fs$hrCr=&0X>;hlZQ_QXibdZOmHs@miI4hx_%}2Pv+F)926f)^jSWh(@s>K8t21asZ1q8Ykrozj^c<(D1|<u#|EfsV`pU4f*o74e36rzvo~!R^$#HnXH&ixKLrw&8^--ff`HL01+`qVT3W~&(y!_!{2t!bVEN`%QA-6WBz$3D3BEQB7gJ>bsDZuV8)!ph9;}iS~>Ev%hhXX+;7}kht%nw3MD)=dYj2D!zfVd8Mxkkp?bm%7OD9}v8|8StwV;vJzVNVCQuqPU|P#;!^Cy#OL`gh9eSl#=>W4-0QAuNYH(^h=k*YtfYSg&THse=smCa!#m0)l=x3FL(WdJsi5OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<2ntgOQ0>-Qn$5vTFq)3%ad%Xh^iy#OBfuI5bF#|aRLIa|S${-SnsA!|<upW~HGqkKb*XF3>c1~puR6`ZZ7QePzc71&#j!M{#e@4%rr56gz6rOBzww_5_$E<751`002X2y<8rN8hhT=^$UjB0iqGo85ut2aT)tZWs#Kx|bJk?Q~sXW7z)kh2wG4Q$Cy0ocHV7TAhJU%D^4iRewQIsqC>C-*dgyJn7Ij2fb|>rP_mbv&E-Gvwn~jboXD+Prg>YxI;CqjK({k>hL~|A!TZ@>Uf=VK2xaufWvxLZDorED(XLG8h}M<TuME<W%X8u65pl`1<vWz2qfIy_%5!S7RSy`N)*+rJo>+(#9$Ft1Ct{>>D<zLSDwl2v4om_E4BOb;`LJt5lKAh%U^rOH;MFOvn5jX*8UrRG7^-%anfg+jBSFt1m~M%Cyf+Z;se#!kNV?%*7JPu$Ey|6{TiaMY)d05`(d}m9YBL!=3fs@)%TxwTybw14&M}_r9ul8z0eaIa5HMoXb%}#B&-7Em*TqzLKMxFS~&lb$dK+dL_%tdW;{W?~YqcODNQqQmfEdS{}K#ix=H&JnC-3lGsc|^gwK<)|*YglUaGnQX$CegdMyuCW>1A?5VqXY-hR~{IU8f6FV$FFk|{mGXuNiO~`t;`_1JG==(g+J1&kHSI<qa+?3u4OS{QYGm)4LL1cyWOdcxBAd7H|qXzMp;|Ix`Oz*D+ZKWX3^vsNRF}Ac`sPz2)_V7c0cgw=d_lP7NrOkw>a>@`p_5c^_nckxbJs{?LA7+QzP-TW3OLm-+A^IUs?=p1nR3ibjnmis7)Oa*6ilSJNwCz)9Xq+g~yK!dd#Zkv}iY*x@ES+wc0*&SlNfaL@KHg4L2IRX^5=dHhS?zLfN^ex+g!z7Rc2TR#y!E_<Bk%f|d7wF^G}vH+6&?UEU_iIFn0wW84rs)|h#l6R@SiBu=%*TnMt^d7PnI6BL|BO+IlepH{|QfoUqk;?<v5z3s#L-<i!UywE;x7t1+u=V3Q(MDox0HFiwA_b;K99ba%!oqRI60hmLabf8Cx6|39+Q<nY^89pg1jf@Np^t140BC&9d1*Le?&rEd~-KvW4nEtpNIH29`}@hahb5QtmJr8kkHcLUANBLJUhL8g%5GpppgX(SSsc1@+lqX#B(x^(o2GBtfIk-lG$w!0^mrSdOG7Bza+IltAfiyb|P4<OzC6u+u3=;OC<}a6?hdwa;WwbYMzbce9r1EN2*|bsEc^*4w5rEpzvB8JBauI@36;+pw(5GR<XOw{h6jm%ClgSj*aWx0`8<VHw7>jMF%*>8r7ZZ<k@rZ5U&D(=OH<zBuD9hp~)doW`*2YK_af>>P)4w{@HDa<*msD=5Zv1V!$&mbZ&_n%*w{o3qYccCm~zt@{iC9T*c?vtaL`@nOL<rZ2{>-vANutHL_ngboTpje9=84e&swg)$%G!WC`3Xu#xUPG6u#SO5ctuRrm;Nt@2ndXyKc)d(<DJwoRmeeU&x79f-`LJJl;&;SE>I^u;8yoGQ7I4%q${7b<a#eyme0$p!`e^S-`{<{Q8V`#*`P2;)_lYwE$O}K2++QwO|VT*Z}udw>>O}u7I#E9MXa=Xjj?RHKtB9};shnyr94wfY2sM))-81`Oi@+6K|uPDb-LlrgJ5@YpnWI0OI1q|%S&_S<s4#nX$S8c<<xawxjryp8X_VHg=reRw<yC=_|pN2h7GM44<YKGf)-PGxZdbPo7_eh%L=*fU$XtXg*4_lU_s+3ex^(Pv{716(ltT?ubfQCBuDy!ICN30zGgslGm6TKSFS+`ju=eO$2b%m)&<K<E@>nu&~y4>W1o;{l0IF&>lf3X}tuN8ChM>pxFtOg8d4izZSLkG<eQQt?)(OA;jFU~XXTyGhSR*uH0IhB5bB+YE<cirZ8im@D)qq9B>ex;&-8?WqG&^oPWL5~sSAdrP$aI`Ub4$V~hF7Lt=YBVpA2$V68l4r**->#2LN2yfx%^b(HwlIL;rON3{<J!K5W(er;FhK&-|3N_M=Ij^4nrqqQKU8QC@R7m(8zoF^I7kNydsb=$wPJ);pO+<AHB521Qc)eF(n;$*eUj1Kgd7<J{;BatvNLuv_K2d2U1N-rYeGD-gl4xJHBTB3)5>A5)pdfdjo<Kl)>?`1o2prBbFp!HFMf=Tb2{i->uoAS5LTnY0v{GMTQlwbbnNUscJ}`_4nV;F#(rZ0+eu&!XPAU7zc{1>sn^A2>t@Z$`LZxfscXwMzDVZPIm!G0$;=BY=dGz4-x?0fs95QJnPO5@?N{#ZM!omKE|QY3&2v87&A^uY;Z(0W;AY}b8HZCd7ag-s>z<Wkl66T{{`0~oCcTI)d^#rYDZ=qKNe~hh#Xk{6ajH`(yZ5G_XU^NJ+OeuRr}<fl7oQpSQ5+S+(PJdPDeTNFQ~#{yfB$y>{xi{RjsEsGxr^BS+iEP`q_wTn?%|(2b#k(;`K=gvN_ruS;#Z7>|6$>YZ&AGGOP~LIr++BkmGS38)laAT6OPu|if9~-r?x6Ahx5UnuP*R&geMiGI<0*{8ZQ@7e)7|E)sTm-i%N2Rh2%-&bTf(w$Tv%IF4q&3t6^PTU|Hvko*qcW=jZb=H7sjvVrF&DQpN0;SX~Xv8pCLpF{d1q0Ky3<V3*6;0}j*R;<7AX-U0;=?%gg5f(0sw<yXGq*NkIHrs7S8APhZ#x-O6nPP3GajS7-=z8D4aAQ~k-4v~`UB2^@dG1s<E_+?pEMHd%WIom(6Q2}|=s>qmo!I0pzOkeWN9L5;)p^yZDqDO9kh<w9AP@vcz`u9yatQf3u+xOw7P7q02H0$}$Fo}D)yHjh1U3;ffmgs<#e!CN<_><789JAI5idXJgv&6&jlzf#E4}-*-7U`>ytZ7nJUyC{8wkax%C->*1&r5a+&r?e4ODG!a-!sXc9ba{XYc?+4V>$^fahrmoOo(`1$yNCY(p8mAK1GRNl7lrg5msTC!%C?fg$qEm?_9=J_NZ^e(8Od%-hO<<em>MT!wvYqD@xxfeW&#4)BhA58<~y9G%npmUoUxy1POid5=J6JW7EKJnuhk0CCivUO*TF{G)x#!K**&Oj=n;Nwy)3}3;jnvA(tt`$e^!=2^p4*i~=EUKp|(KF<1tP2&g5y89JblwFbvsw6>uG&T=z0Ee9GzD95eSxI7?43^z<5ghoaN2@7^FGXxk#VYnK`Feh^36T1<ZsGBhcl>rN%=b(|t0s-n9&uT76pjEU&qfNTdqVi37BxS=7B)~vnASfVuE87d>imelEuh&eoo8{Qljf<6P*~;u@QCh#OqC{RZhfAu;EvYa>HeAUUMo5O4-it6<QBDXHinUf05pUXEMH+l{M4tf&7mT~st1l|5zy>WuRS1;mZkMQ{@VH`y6bD~NtP;?#*01uWZ{PR*d0%}s9M6n%c8zKFa!es@*;=nUU(eUx3gcBIhu9Lwu*D_S0aFPH{%ewekcc=m91TUp0Yj%8WL3AfAx9h&k@HorqMd-%nDslqZv?UMwg_|FgdD$`M%g0YR^+0I{P#*GFLEgA)qh(uF+J0x-s2vPNQh+tvL3$yIis7GSTFv=r?~vrOHQ%nZ&mF6N;Utoj_<YCV^sVCdyI<GvejJY=dcWr@zG(zBLg#_<AWfs4C}zR4!fupobI&7G7PoDG|na)Tlb-H!o$Mx;fM?rRM0~6aKQ~VXqm#{ZVY4)@)EE?0wHFgDsbRlEo)#y3O<yOF%Kx@&_EBa0}nWOG8`HoCO$G69+>M7@$j%<JX6AQp-LKiM+!UrMy0COfmO4^laYmw#xH#~+4-ir&5<NI!ci+t6#>C=gt2B=wWoxb8;S~dZRPVMktp^0SlyraMx~+xLxm;Zv=}7yBB}fThCUQegcb5^#u4z3n_ddfAjnHd&k@ivTltfakd39nPNtJj)r;=mqZz~hX|f#k!#_-md&euMQbjrsG1wa*aG--BXa_)0)CLp_)D^K#T#%JtAV6ss4XmMIP(lk1uuH7B`i6z;MtD%Q7Lve{;%*JSa+OtHWENACKQ$DR=0kBOx#yqiywrPgRc&P%nUOOxOwOEA5Tw9U1N4jO5O%M=+O#1FEMr@KZJL!jXJyL8Bd7qbra)*RyIJ#5^e*?}H(MAbk5z=#Xm6b>Oc9=^{HIw~zRKs-`_jqJJ+qo1kYz;mP{=p<-i$9N5#6(w`Xb5K=6aGDDy@-hE;d%i<t8b$e7Q30r*Dt!K}JYy7j2<JER~hsWpme+v1^^Ja_nI0`4PZTwF+DLlG!H6;f!$<lsbo5CUCB?2b{X76c#JOWCQ>d6aa%T03<+2CX$GRa>1y|J5)qVlF3iyqu3}(Q#7X#Vn!JQ0|Njs5CjMSDJM!F@AO&o_KpNI1cSo}39u?M6?8pP(1+VIK_HTXgiXT0O@{*LvM84Cg3sd31;bcCXFF;i)}8GSxHeKE+K7(CM>HJ;|JYc~CRF~hmu7VSjD+PG<C6v(*;_|S@qZ`N7}Ieoxqv9>kvMDwBE2YS0L)E_0p!?B=*<Mvph6D!S!Ou7z_uNK^*gaF0%lJh(c-2<n{WzI!d?YQp=#YYY#@W!*<i2ET!K-*z@2A9m|d~bEiSfN!qCLPT3v**-mG$ilnj7x3kNpFPLki1e_~nH;>jCCKNV5=pv$8$(nq34c!`AM&1ntY(VJb@KQO&R({ha<+?L6(330j{`9dY2N~BPE3tUGgdneg^P2@H+ds@LG9T;(uIIHwPwVYn;gnl7xK+NQ37@5g1v(`BwR#Zp)Y?p$55B77z;9%py&t6uB9gtcsJx7eqpmEagwUwKLK=0U9J|J?1YuGRxCkeGt*@UDHl3bqJMr>PT`=+rxWExapmz+>60Iw_6ze`(Y0x=5QtgdfyMufmnQYajSQARooke5W8f3(HHAc{16C*&yIw#`1wnk-mRkq+e*F2Ph(-WnmvGFW5+*Gw3veJK9)2p%6I-@m*9G{(9HQcU4Ukzzv28gh8a^*EfxMj@>td{-WU<Kz?F9hsj7#q5fgY_CnC6A|!r)r991h_Rn({zA$FoW=mCl&IG!SfdFolIX<pa6qV0hUYfaS4Sw+;pxADiHZs)?766(XuUV?h33(JMk>ZcGi|ax>(r5hJcG?VLAzJb&K|Ajw~?R+?*vpF8PwuW$b~TAByV$=prw(&z(wx~J7ywWnX*)5#!y`gBa@}BD0K8!MF}ZyxNHi*XgMw?K$00KHxlCYrUbxdH$(f3VngsNac~)30t^(LjFMXnT(p6%lmt&TO8t6<*Btut6Jyei>h_#d#m_7#P$+Uo6Oz3#FRVH<bfxn;{;Bn0<4UYS9f?>x_%YH5T8PW$oKl@PGG7yk0G&Rd4o?Sj3WY$m?}>OyIUr#&zIMuFgyNBpdI$r`ETOx2Gj`QHRPUCN7D4-g7^;<+M6Daq3PD+IhlfnK4vPRFM89qpkKoERlHY3fOJTIjjqgj6SUL8Rj3EXJ)rGJ?=84W*m^xx}$)8+2JtJ^!7fopGFEw$HXhH_6Gn6@>h_`s^PSifs?Gy(d!Towdyclve0(bmTz<3lOtEIZQCqOUZl^^t5ky*3&zNmABicIyrs7b08kFtXbuCKGd(G!Xk*6BF$3yc-9W<X-s4J5qID37}z*zU;6vokOxnR?Emk=D=i)>G~&_{w~fq`Ug{R`$C7KR)dG87n`UV_(D#cLUayQm&-Hu?JWREdK+>nTIQY;kk(lkLHx4)e~>#Hw3{>LKSw7eN>swzykdMh^uVGlwIJ<qyV(ULKl)hIHUd8_vpHgLOj91Rchg3mTDU!xVVZrvaQ63^c9im<)#%pHi%5*IZk~DVC2)ODk)QN*xI>s3%$yZd}^H8`}F^uX>__4HU896jhjPpB!Ou=;^6XM7lKr^5pR9ZaAA)9xggrth?#oIntdJ(*Z65WkQarPA=c<xJfAc(O+%FPFL1TTFq{qila8qfnOT~>k1g;Bh;2EM7IJt7vhR9<0AShhc~iS;U*cv0IzFi_zNfHMMI&Q<3q9oO5&7|2o`x@pOeCB{sYPSsK_Z~C8Pbj0C9tupfS!RLrcES5@-YbU<oX0mCbTtkhdPav9m0(ItMojU(Mfy{XQ1fb0!=XsGFzG=2xBnyvKRjAow5ElQ`$!05Xk~Y9lx}`V-xZWB}ReAhP~DZenqYdP&s*JAmDGL)SH`L6cfVQ7e8YXmXN>SEV#`TL_GRYM}`_70*sA!(xoxed@-vkBg|t%ZgIr|MOxj^lmd<t(|I+D>brl$P0W?^)X4<f&8IIn>)7oA`0r>0;|E_j89Wd)@0&NJSu9-}fxG5Y14G2msDTA}W$a2Wl3l$PHvE=o)seUc+=uS|G>aiY2q2T^ga)%{lWQ)S)X$Uuidx|c1o^Jqz?aovlWacPMtbcX2Fc1#O`8Ju215)H%{CWwm+*w$Qx4i`8hQGZd<B6|v<&<IGAK(}!?f^>vMstET%rv^Rr7~F|1;@Xe{GTUqhT7!;0^p4PfN}l4~jpLVIX_~B5UIVqYJn;vl8@$oMX-$gNhpZeAM{?l9`X!$GH)3+d$7bTfeH6>7V#wP?f?3WTMWCt7W;_zDBlZRL1eka#sfV8Jx7}71OB2Pq}Aeque#P(_zw|IeF5Y&1gUoc0U?ac0USdrVtDe(y%kPRdU!#1`w(DZUBV9IFJFJA?<GjE;TbsEiGZEism*XLK|uiVJ4wCL`B!oDhnYntV%PnOdizDxnT5CCA>n`C3&H7>w>DqVQeT&zxIWGUk7a2xD`V66%J7dJ^6ALAgpzMNrOS&%9l|7@3uh1=|NNRzGl#;X59(1rCE&>!obxd;=ZRQ(W6G;9;ltA@IIA&Tj=p{R$z{0dcpdI_evgWe_{72P^es*PZ?KiU`Un{btoUK&;EuX!Wti-!H_g{pOc-06@<jL!dm{g$cG|XZ|s#)qHUjkIwDEcVG1(sYv02TjMOW=63kd7@e4-D*Y{vv$(4Xy)L*CWOQdG4zB{g#NzlJSfa&U{i)P`2p~jQpY}mSV?P=%KNs{Ort&$SP&LvMKAialk_<Qs?C54=Ku2aH(S0dpe9t^$ML3^0ijvaXul~o4>jx1?yV)(0UuJHBC<BO7u1fZ52d4QmkTAn0TeH9XxuO^;B*243K({GV4k7#t0kQQa++G&c?8YXtfXUGWtOXjw&+6|+;yc(yqK)L3nz!P*svNl$3V${MY8nY!qCj}r@;%Dr(;fd7Z742t44KQ-dG>bV-Sh46GI2*uik`M~IW8*|&i>h`FU6}xBZm?cG)oY9ZKeGKJB0o86OQ9ZnXCXnuVsj&$6j&>_eWWPz8}Odw%QUg^1bqv!g7Lw4?1VSNn0tLTMJ`NfZ7~Xc+r4h}K>7(5LExMKt}{qe#d`J}IJ+W3s9B4YoV_w>g`B)b?P${ja>d4sgu{sfEomnjPUEJ%!UQS0D4|vzF=24Z)8M&)sG$Q4Q8)9#P6m`R!FRlw85g4RX9sn6A)0M5OaKZA4k6v4i)ZSO{hC`}ZHlvI)P@yp`9o*6*!71G_Hf&mo6jA{O@FdObYge_5t&W*hD5c<B`)Msncu>fZ8rZ?qzj}O`S{)oq?H-^xJ{Dp=}`uWB7`yTRU86gGpgU>^~a6;t3>#g`o8J@m1l7w9Yy9NNC-i6H`~x&t5@)UAtib^L7Wk{Y?KrE+)HiZ9pp@_Nn{W3Muouu20({Hm@r4wt3%!Xu5DbFP$%`o)aB2liC86J(uCLGO*&@S1=-bs_bG5A+f<^j?GXxZI_w-WR4~TzV-n|2pl!FrOIO%R=oIDUoohh}t*TumhlJe%LJhZ}6-cwN3#$AU+DLw=y@OYe7@JZs_8nNy(+UG-*p{-EvcK$v;5YXC@ZJ$@1O=j1M4?k#o=wy^Az1Qo>nsE>s@i9qt3M7gQ%3{+v!ingKTLGWgunPlUItQe&&VCire;3nV!)Tv#A$nF3-%{MOAe@HwF|2I81_HJ@(`UvfRxszSS*6>yFkqEcQd6D1avAW{bO@R;3_fY9GH<ecl@MAHEOZOU+ZaVU_Vpziz35A#zrv(PcoFzB95XD!2(}=5I2}m4TfCi>EMLv0{tTObWEV#c4%&Y$5|Q%p)^DX_BDQPu?18`BPU(33&0-Hj{IL<^$Y(W=v9V#q)L-%njYZ<4w`yD3y;8&grGJ7FN@Ok$$^v*EOG`X+n0NZ`w*OLDN(X6XOBEcqH85jQ}3D>OP{x5cU~lP&@RYgl5?V#5Ln({%zSuXj@U*?$XOA*;KF(%vl(2oTwyzpGZPHEw_XKMrZDOo)g3hbH*SB{4+Xu{gcpHaWxhrd4%1U&)>_cfS=)%#wUmvq2<{+;6i;;!y0oshDqo|(F7;ZsYYOvB_HZ@KvA><=diX1p&oOHc<DDXROC7iB5>G54=xdx2PR1yC!75tz>kL6zs}X9XZwO77a~p4UZ(0Q#L7=NNbGi~Bv<ilzh`UMS#Shmu6WAalPQaAuwXqz~)|>^AR6E4RVrBe=Y6mc}*1U>{$Qsx!ma(=Zyj}qp;_^;;VZ>_OhZ>(nmhm{S%(G@P@Z4Q!5IVAh;($31F}Ejc-_lI(NTWZM>%=pp83A=UlcvT>cFq6<PFfeC3oNlBXrC!v$jO=8e}C21iaJ8d0KXg}18Dsf>2qvrH@N7~c$Y~17>?;<uGCb~fQy-T4r0mAd1WV4>ivh8>A%s<BnMykN3|wh&6G+-M{%)q@npOhQN{p)fna4=ir@vp1BEno%7wQJ*E;(mdO>`Y&t1s@A%h%lys#7lBB3G}7zU$Bw#FhYHr5wIE-=kI@=v+lA>zU)V_^WD#$3?#c%fG(4`>Qv?x*!@A_1jDgI4^N3Gl6)dSmkR=#M_M3!f3ReJ+(s5&%+LOC5u5b3LC$W7^;9LYhLjYeQVZ(4&x!4QeSizUFPZ2ylJXf)O$Mz{&Acm46PeU)ldq;witm4~?jMikDzWSrIsD<$NS^Syz0WsfZwlBa#l+1Cp;@x)`?+qWycvU<YZ_D&)L=-AIUoe)2WwahVy)u@U4YiCsdoK$@-|gFd4pi5E#@29D8$r7l5JTogDf9_UL?D3V}{-29ZY^Zn4mBxsp^EDxCwqd+1sd%UDG4@f!W3D#TIO6Vn*Y9<QgG;?9d1kcsa^-p_9E>Lz3n^G;GK;R`RpbGHk2-E?#;W{&vcwNrL%_yTG&R!&to9V14<+c&xj`hsqp*P4;m6UZ4(m=g-<vQE5)}Jf0<Bxcwuh_XWh(TD7Hz$|^Q$k_B`KjI&%p?v<zSkW&36=9%K4{f|=<lGKya~?KgYERVJEe<htoGY-$d&-MEXxGItIRCRsH=$B(IG(BgB5|N?N5{&=&qW%I7NLU<1ktkVtBg|5q3)d6Y&lD0zUTn7Hdm@Apbo^;6gQXyOo%ed@woWhJM{{SiW4%$oB;k+Vrf?2G~L!N$#U)maY`jTJA+1(@2db3zSpshPg#g9>pzTr>KBAE++Y6y+9G`n3(Zaqz^oKK4X2sXZ?k)Gap5oAI##OoJqeMc(6K4U{g+d<Tez{;~*_boXdeVyHj;Gx$U71NsHrJ8&vn-3`gZM@Q5n45i5Fz%RbY*0dXj@TIR*Z9}xaPJFZ?`xriHm0CSHUF{gw7oOl`oKGv$E%1XRGNDCG;7HNWaK)r5mp=nC6&Gbbqy2{ILmr3f%qn-srx0rXrff8zzw2&V={a&z`5R;tbpFAZtwQe05=|}%`)ZrpkzJ_}!q38oi4W<q>mKKVNWU+pXLoeOT$@WP?QAj-F2RieT$uA7y4Q&B{WbiEIDV(p_5Q@gQL3aowecQEQPoI<JcH};m%MhqC!{ut4a=l(h4<}>4{AeG8Y$ecx=7Y~Vr(;l*l?Lr|dQ2}e{&Q`_n=SAJ-{d6c#+oJTr#L<={~6&}k#2h6itK*($5?QOJ;sm)8T=uh2yZ)h3<M7sO#(~$mXZ5Bi&hG#MB-o8>G4ryYhwiwypw_Qw_1!g)gj-$^wRv-Vp(12)jet(XA_f+$n=dor9>F%AWWg~2PLNvymQ$_|AmJ&TyF}EyM*@TW!}9gvCLFT<=XxN9tGp)mA`PegQlMqY}RF}D{B#FklZ8^@*SJ#810j{*9+%)t$F)kroD`jyuGZi<DSwL9gAka$md$)=l;00F*elzMCO=6v)irpLDr^u(zsld&t_PuAsj`4#WZuNLCmyKm_5r*us4k2-4O4+Nhrc^H3%cWwE3S-s?`Gy@V+G79ke#qr~)_`oGHEtFR_w2#Z+vG4alpBfT|1zx!b=`l#A|Hm1GJQ=~fC;&~M&N=5`MtK?sQQm8rUQ6$$>RaQWgEGhxIkT>5K4sF*kg9QaICjQU8E1Dr;&wQ*NL<_qGN=TqpS<hcOg+pj17eH&-rLNfiI$`NHs#tM~V0-OkF-&cxpR*VetS(j@9{bebIS&Fm}+NYj~H(uK;>~ZeT8V$z(t5>>N{f0P~eMk}px{T{X;hwta+FNTJU{%V{tSfg2Pz5cS-AJSK@Iu?Wh0F3b40+hkCDa~wt84FP=a4HiL_;ugUL|hfH#{GM<3;GF7}*mK#w6Ofc;od$&d}o#NX$=T3X30^*YIW)<(LCBJ))1O4%$g2)uR%hutg?HisXMM)EM{`;2wUP4@($5B&0e*Tsze5#yUp_*{Pt8C>M#EyofZEf{R@wfolgH*I#}HO4bRq#a#P_F?QmxZK&>S(80{){FsSP&d0$IpHw|!$q-OZfEQ2UT^OeF<6z-CE;fWt@e<rz8LC{ECKB6XQrNN`E}WpANypvxg=xd)Cb~GwS?=ceU$ZIaB_%MCc0M*wi(=mZ2ehd$TZj_UdtZG6zQhc-R8}D~0lDd{&5#pznn;mtUOtgs%N004(Uc)(=;`}vQ%I5y`ke||a_F%6PJ1d}-QEtJ++m>Od&acX!645brmbcTGWtlTT6Q{aI)|o1_z16jKVoO+#M@z-Z0_!{NZ};N$Tknji86GHUgIU>$7~)`(0wpqYP=Ek<Qe~jrZN<tjSSc0z%pSqOY8bnzyx=uJAwqGKv)MAcSQ7w2+32G8!`uGit-ut5uaG#=X9xZL%FEi>AOKctbLKS<oZCoc40$0tHP|NI0_1~6cocqp~9ir68Kf*Fo;n_x3p8Hw|N@0ALIZGUYxM&ItcOeij>Rknp(lE0<jduws6)`xnYY=u5Ct1i`X4YijI>R?Lq`ifjFuaXu6txPHn|&jcJ+ffCcU7n;yiOP`hmTw%44igxZ|qJk2O)3IYPCj3cbFjjrqiVtftH>^AsYAfpFlL&PsL?Nt;6-q7tR;euz7G9IXxD0cp_!r??;Kz|zUk}m?ts@3}hsC69EFH%VPSEj@E5|MSq4BM}-15BvD_L#mJFlwLKAHbW>06v9{nW$3`^eeJIyX^amll(CXQ30w#rUjOD1V;<aRclZ1_(EXdoKLi5Qe&z#;N8tXNnY_|qtE}J;dy)m8`s|ifJq+OPTFvJ(enz|oUSjhGZ!?abP@62k_@gRM79&$e(ta5QB5xI(qlW>Q&dg~6x^rB*Z&12B|Q82I;{rl;a{#ta+zr+??<OdnrY_TP!jll-ZktOVEmR|^8hRp(HXN{oR)19I8NJ~yE(eiwOWn~buLivp)CgMrNT#`IW{?W@NXtzPkp8o8tB-je=)b*95K&GE-e5yWwcU_p(+&nQWdiLr`25mt2ci3^;$>QQ@RS*gGnWuQYy>W80E1l10Yg)$aQsi<FV9+-ZxX|Uf@gn5H$0g_?|W$oGw{GAp$7cgQCNl&Hr49ReCmJ)sX7-rqePd*^GX^F_8BrHg)(e!rq0_CHHCG`FUlYmXks^H#BW@QtJhcKvs{Al*&C#@<;K2&$n1%9>!o|#1P^r@7*k7>+mdBoph2kW1WVYQ_b%EOK3F8IK2>PM{V4HG(;srsIMp49*1e`)kF&3>9$pM^h0ZZ!fiXeDm)sOqMnQ7WtWS)p9VF6jMD1iiJk=$|DU*DF#tL;RE|(m5+1~&py_}t1aPfh2itjl+N~U2^PnhXfKZyjGZEXz@FyD_!+SVQr!^Ph`9A^}Go%<1P5#T#nQOBP2NAan#HGmm8Q(?2LF`ho?xVL|Kekt!k2VgS$Y1jFY)D&-0UmN{(tC{a*fqZ=DGqbbfs}K+%vetIAWsN_d|6IYvF4Qq0w}yG#Xm$Q2Pzm2<w7}m6i=+aQJSn<ghRolaTK42<yDG)gI~|GvE`~1YvDBpS})IOFP`z_Ge(6WiEDI|_<7H5Ry;M&f38P5ty#vxS&S+v=Gh2tFmv)Ix5GwKHYlBBNy?~Xx2WUSVOdLVvh?Ty#At>8zC{TOh6&<sR*Ip30EGt14IU*%5lna!jfsM{*oUordhN9S=pbtbvKk=EA&R+ejxoMY;rnISN+^iHZE08VB6LASL7+6A6YHRrb1M>YFd=XXjz457toT)L#SNLW$FHRd%kOK^^$DkdhifPzFaNJJ=~6g9`pAcNXUEwED`S~|-YXkI>EcBHx6w?XiV`vefm!B*V^jRxFP-7Runb0`yz5iDP#gUI0jssyYD|yl&<A@704#xLKaD^7JWFq?=L^tV1-L%yn5R*}q4>+K;?gCrwTnmxV=1-gJj3^F&og`B3p{--{=ZXC!(BX96PQtXVu15q*Sd}ZS~sn@BvWf~jZwmg%&qgUDX&2CB6tOfh5&uTFpR7-K87F^#iuwMR=c;*CO=dNr;huaZ{Q|Zy%ga;8+rVvFF)rZa>*NdH<8c8fc73{woQc`)&9j7HiW%?0n3Y=P*I543agr~llMu-5X0LIC>%heqbKExBuMUw=zlOuY-K<>YLu=%K7v1V#iE~u9<ypG3cwjHF%?}w7msrOYBh$3tT633p_lijldY05{0c!2as)4h2M-@jz0iazc7Y7o`!AVwCZpFF>Vqw6uWr)Jo-S@bYl#yuA9J?x>K!53)2#Bqd{al%FyZUwPgW?j^Fdp|Wv)$&8iN}<TB=h+9DF9%6At#3i6TIE`ceXTb<-uIWtr7uB*28g6l%aTI<igWH%1=p(wJDuyWq6(Iob0t7kquc8x_*le^AO#&tbM^Um;NX!Ue>a;@8|qH18O53=T}o^Olo4aEJiuZmWoHnGAV4Ln?>b>Dl<owkaPoGZk+Ui6*wAsZTl`Ek7lz(_s%S<|I52&{2=hJ05lsAUTmiBS)Dz{rM?3njgXRIy>2NNi^T+@$pJBXXZ%!Byi?32&jNO`5RBn<OlKC*ay@99o6tO;?UNjV4hqLn2ViAj~xS<nPK3b3*DB1?Y+|ZuzTCe$%o@*&oBIw0V<O!m0Y3=i)wNA2-U&}am{+d<C#PR(JdNWUkiXquOuMz&0x&d^34F<vm(+qbH#w@lM-N&E8cE&=PF*52Ix_5^3VvyX&_^HvaR|3s6Pt<IJ*!ij&^Xta$3M<Az+x~hDM{7>Y5SNL9>(xpgknrd0q_ZJH<%JYy*wWZ2P<5;m)1Kl&De{5FZO2lEiPvonMaNYNF4#67OlF`|;dj#S-k05JXke_ry<0?KT*QLA7$2L>zy``t2H9@?{|ikQi@iEIgPW%pl<^T{sS;ag~s4SQhtCKF`cPO03Wo8xPb?CDB8-LP`LDgcKv;4|_tdY=Wo^4JR2ynHa05&!?nok=_(jKllpkhE|tZbV*~jB@uqx9wtsvmyP4X|33+*`k<)8B_F+mM5wQimQ}gDU0J#Gfl%_JK*yJYfLrGR#;%Z=IYWaD%W5PLnrNGIkImyLHnA4IO$5GNiJ;a>c|k+wDKTkRD3D`|_vI67yUIIn@z>ifL6tgysE{0h8q<-~tC3-bfiO`5<?xDikn;fpiLE4y!A>K3Lo>jFdjLii<YdKc-eDwNrYDY%hB`FXg$6&l6CO080+}`)BPEp4Cx-2@9LuD(T#x-f9Q_i&*uhAPd{;?Iu8tvg6lXX`2KmpDjKs-mOj+;=UVT2|AwBF|F~cR%c&3aytmDG!*9}arIw-G&8%V(SGAG|~2)rGsq_50lP!+!4@@eeC?V5vi?VuMy`&evKCtjBi`eNlXI65uw>J-zfr;xG3h5;7KRs;U7q_L{iRA{7e23Lxe1dU1h<Qdy-re38wNk3vkxyDv02HF@ZRW+fRasSsf%eDs0<}+AEYJzKdf6BUG#87iZ>cR>3gsBW~7OroD4qlZ^QMAz!yDW(yfL_D#z!rh6D;4{Xx1iIN{she|5|KG(D7iArH-2mAC`EtZ{|iEWH%7PSb%CM}uoa5up|nXtp=`ri`gVh}f<OtB7!SNXAtnEVHFn{Cj+}<|(+!4_3+K?VCpK>q-5?lAUg}M~RFE1@EWA`lW3Efn_YP*vHJjn8i^F1r6L`%D%`jnvKUmRkL+nG#GA*v*sl0?1a2C-;_v&#zZeoCRph%WES1ubwp;a;L0|^Z8j6Vbr;M;G*tbgZ9xwoKp?mWcvg&Vw#1*!QW4iFV`h^`HTcRe(XVqTFPhll#np;~)=CjM)8Wb^s3k6tRuQ28JmTF7UtNM|3p<+cy83y2cHtn)|r`EY`B?v^l7g`yN!o1ZGa^<xPwXDrm7MmCVnx*y*_&2L1wV>of`U37DK7|Z2MX)n9V7Bmo^nCN_S`Z*d*Zi;c?khF?WSy&;jLP>*q0eyyY$UZMz;h3fMoOC__aD}10$KLYc?{WrLXMZ-3`|3CVj9hqc0mzuecxJiIWlcUFK=k3ZYq^4(oQD2{xtnlDsn3|Z+`!Vl%9(JGg4Lmw3=b*^8sM!Jj36f)U49^i%jCOz0Sdc-dUrQ9`v3$Cm<dG5ydCM%2gVeI`&Fqo#|0sSs1$rXNP|TbBkotr@~uL-%>bAh--sKTPTB;P5vH9ij;LYQZcRKvCk1Qr7@G17DSh;DSJm)WUEuB<%>gM-@*CqY2HCAze;5W@nBkKfD3hV6r*RKb_GwMB3D)OXz7_}Ronu;CV|cvmLs4r79zNa#(-rQ-2HQ^$Ux<KlEjPBZT%`Zly2ZJK&y$Hut%?hOij}nT%A3N-_yIcU#u8!*zxgyc_9`^!@?_vVs5zgfee>oAybNulJa=h})9Tn=>VU@tp(p1x13VeyRk*Z8m{R)iN54VxO}`0Uw2;2DAnZH_5UZIEOCsql-lm*;MILPIfHbAc5sU8V7gKxTNlh$oU7nM}*B;uKeDS(3z-6|E?=xr5oBJB{PuS!FjZmbGQVc=~=8My!XNIdqN)pPfS#fY0PQpOkiq409vv`w#=BJHo$37!0b9O4!+b{+fNdQ)$q1iiPp86xXuD!OO|8DSrjZRLSfME(%Thq1fKkgV|%Y}U$FGEkOIt6EjjKquJ^YvnAE%tp`-4dsnij1U14JLjz)e6|P1U$tl2tfF*<Y>jS<ufITh<*=@CKKHfpiKMcZxAXi_i^;RVI~`a{QaA(Z=qFZxSC}MiiUH;g8xwmN=3BpRCT9Lwg47D1R*DHQZ{~SpQ?orMBvC1yyK`r5E7n0KEp1B8pd?+^n<}$8?Gv1Dtl$60eIO6+pxi0De5*rwAZ3Q$f-O}^k}g=pg$WAkg@<T##%Q_5*DC7r^ptNEH+OR2$by2+rUCMaX9>^rfp9hP2Nzk=F@a4m&XR?QhL}_J|=be^1tS#el$@+2uLvn#+6d9iCoReb^B+P24mTF=qLuXk<%$8;aZSz*ZLR+62-y?8WI5iUO}`9RMBY;Q!V}I-&wDGMg!gdNqY@%<1D1auAC8P;15YnmaF<9U+BMf$ORC)Qz*-9D3F;husM2w?z;WS0ck!r5JWW~LdwhyyC=~YtSaX|PJwP4iob?|l^2@r9WS%)nK7~HB%>T?+n(*kpea{HbSy_=ci6G^7>>QE*U*w+kjZW{wFn3*1`%R+aul$Lln_=@p~28fh%3Wwqg^35wrDKS#R35CU>f<6(uq;dc7J(ga`By~ufI9YwNE5=M+E1zmWbqktixRS{3O}RHy=62VLGsK?I%AVZAw-`GfF1ewN4|X?nmW5vydy&TT7n!!0SHdBV~MShbw|9+QLaH>AK1L4O~#Z`<YMRc!Z8(1ndC&1;bb?>5&R{{FDsjb0w`ulIJ}Vv6X?FZ3?;U$N!u)ay^F9hrOI$2U-aBR8ug{Uh!?cCIjRfr<@`RPxV?rq<gBtGt`uVFz57D^}VMtKQvUNk$!9l=M40fN-8t252%tZo-z8!eGjJw4!u?p#Lsl%rfOgCZAg>gd{gKZyerIYZ1v(73e=K!d4}|n;-`dPyeTzCAq)X<_$z#Fqke-Vv?m|fXpaaW9V0qXV;ys<z>Rcq0L~FgRSLnd?y`c$Ex|TN^}h8i4@;qEx9$~U1sjj+_gF6a#a;^jIPy6Rf}e9)sPwt2eX!Ly+y4cuJ$V1du{b`ca$0)@ny)2wXtQ%s=xqJf!H{v6x2>1<MQ*rsn5?a_q*oh^!;4=@Ii5Hz;+(^+3g*FSFm#@{{?F>$|9Ipc$6k@Z4YN2hdl88zU{XeN&OF-X6A;Drb%%=4q|0*$`)?cW9x^*S?sb^Z7PJs8$<BQB1p4NM?R28CF)=nazqQSP!>3X$9?sanv$@Vka?FBRgr~Xqjn~?(qxNwYde19H^DQuU2@WdeoX&lhBa{CTA^iey#~)?D_UNjwS3e3d35Xo8-G<7oysp&mBg#)kRXU(yR#R>j)eQFwiea9wYZPMTIYu-so|8feh5Nn^?IO=_cf!|Oh(Z5+y8wf{PGu?CC=C_`9D!i{Fmt{VeIsYGAApEpm*;93CB@>!oHbt-KrK*7Wrq7tL8u53G!^1~{BMiygxHe3ir?nV`ZkInd>4V?y{(!d;sqxRRg=RcFP);&b`lHZ&i!iiotP5wh6q$+gOxm!RnqR_$<~yA$9qG}4m#r{r};{EoiReYR=u7AK{v3clA0}DVAlS22J|I*+kfGWHNgZhJO;vHCeWLt;FRH^Jb{Z9-$;zS+q6mAdM2F;>PnzP^xVO_3s4rrZ(C}zerwI012P7lh<oiTos*$#VHKd!|L~vrUp47oq}6<oh~UV7kAaCe_|rrW2PA*qlw%Y-DiVQM%bSSj#*zA*cpmO~5eW&<3x}Q~H)^JU0f1iG<-w@+6^s8a)zj1I!t6gWPLgdyUvV(#wN~)zF`-;KOHsXxbl@9ykd=909<CIGdldG_VhOTq;5Fa7QRFjutx|R>-1VZpKNS0mzmJ>O6C_D(Q;J6s4g%2h(?qUh2g$u4B`@UIwdW_IQZ`F3r*t0W%Z4}kK7^wNLJEBr-R!c)PY~cXqD!lQg4~WJH@2GZcn_|fM+>D{jrcW3*~Vw~{#6X+1`~xG6su7tI(d5_{%zv5oT4MC^72RpmxHPVN0~GjDS5;|`B|o;xeB%}&hpMEKw}k9Dch=ik1ZcV_v3@uGRLrXd|@MYqZb1)4^j9%d8%zJZNW3qi0)@L`M^dk7jyX#fe?1Qs`g-~G9$ohLK4*&0VoKj<%MWlTh42erNjrzCBSC*6;c=0*sM5RuRHY|PCG<$mF%J|mdKoof4X;dqA=QM&@ci{KlLqquhMY=dA0+1$EY)C=<d2Jq^AFLa;<9|aCq!aOCF3np)$j?GeSOW!t<yH(wldd8wR%>qbRRmoP>Q@fnIGB43B`rIy$0eEC_}cff+%KJaJ8Fev8h?FP}ivoS=wKmbr_&zVD3&jWX^($ZKPfWC$!wE~$>FkZgnCSa-qZojx4HKC#OAE9m+{O>92gy0g!EL$35mD2q@p7TWtt++m@*UNJ(R<Y$2UJ3ZH9X9P+oO|{n)md<k|&*usO;gCxDW-?S^knOChLHV@BHZCc2D`~XTKNQI((boh<SG1TGg<gxVlkX_)+cOQ^gT;fvgWWDbmo`aE@2%a;C;RMf8a`I*PZMh6OWZ}#xMWPsV(Pc3VW%W`2QEE|kjF`Kwcu~)S$C$>2F4F7&nE-ZSpNi>*`$^}NR^|16M@k!D8IjhU0g)MF@XVOFxXJ@pE2QwP(!bkkDr=ACww1JmF;y~lH22sErZ3?vIuQt{0R%MC0Gtdv?Tvl+dVC_&{dPDPK!4+gicC`PHD!aCq%yHMeNdmT}N>okBP{$e!uDqal-8UC0ZwGiD8j<l8JGBIw}-vmWoB|sI1UJy1FGoq{8V9qoG+~+$Ut*-h})l(Yq{S*iDe#r(uJpAGkNf_^qS&tA6Lxv2aC$hI2LvxLsflL7aZyH>RRqC+N!WhYFTK6Xkk#A(;C<LQ@v1Aur8Z=mPHglsj`XsR_OhkHb)QuU90eS%~H3bZ)#LK&AuGqP8H;SJYyGY*1*+@dhi}1X&gVI`9*{xr}A2fF*M}7lS%v`X?S%>j#~b=d6(^BuEB~+s~l;e2VVpuNNO89m|?s&eK<U<XO`G=Ou1sp0t<QJqzCI$JyB=a^)Xd7N|1SFMK3-qUV!*NkX((WW`p3<NA{L$n8mN+=D<Zqbw7DB|IC2xj8ijZL?9-q96hyu`f=X8mHVUtpZ)WaN0MeHauFy(hxPdh)A;b@S0t2WDLY@&E+*UVV-8D3Uwxsq<Yo-@Wp2m?JsgNIgFHcgxAm(GBC&Khv_-j%Yu+g_sxF0bHd^y4b7JbUstVb(I@Dl@az0@YNQ<InwqBKnvbGL-(wQ?MDi{B5Pyhg8)tGY`x#g^-LcsQhyBVb;y$-VIStY|<#7-l+!AH0J0?SD^g?^>(1BL<1Ur4gdbSiM@@cyU(i>-YxEHC~Z?X`@1+1ksDh<^|;;1X6-zU3)ko5>J(<$#K<^+rdNas5x##Rt>3G3%TOi?>WKL`lzS_P^+->0>=s@<`IvuZmrchtlOuYV?;hVd?Fr|~W<;$Ncr3JQm+FN_66nNHkI%A5cRSTEp9!$yDxal#0NFWT^k7D|{y>X6p}LZswyE)s=e8Jz-J000586b`$dn&EPvV$0tk*=Lhyrivkt4Qj~V*EC~zP^^q_-z2pZp<##skpYYZVDX6qgBWo82(9o)J9bbczm?l04O0Ub#Z}Leldjh&o=N1_lt3DZ2g__pOH0=y+t$7%#f$uA%x9jIx(-|TtRuSO571?>^Qq7)xHQ#gJf1B=f1`5L10xSagje$T*~<@P@70;!p=_{;P@y*G!FQ0G^ugv5Jcm6RP5F3<9Q)bZpru-ruT13r1H!Oi`I!M_?lY6LOsByEix^<HOH6wuX_=-Z%R${cvwpBU6`FxLhY7}rYp8!0To51eslI*L&>*MA-rit<pX{)9gV%IIv_IYybxOtq<I^omv(@+|Lt%fZfdG+S3sFK)3pukN_bNIJaFm3eivf$uK)17?xujNH(#=K_#pVfR0_mBEG0f2gnjLSti-2sz+gDt|e7DNL?CmR6F$^LzA04O1=jGS`fA<p+40(mqKO|yPjPbio*=IGZGqML{mkenghr#7jGKo>=Lqs}7AR4&g{C|M-xeo>o{A!H9f@7?x`s(F~kh&CK49h#HJaqojNhxV55vzsw$ev&7+Rj%_MgUwR>9`|S(!2vCkCueqaXHc*6_4tYJ27u8u|tvLZxQl{;xSLuS^}rv`e80)4u!IMg9{qzx1I`1Jpj`=%?sDHs-ICT`dX84s=UvI{k3k5DhNoSmp&@)vMk{3O}&zyA`xZ~NYJLwbjjEsI(wp*M^Uc`iH%u|ufJHp?5y>dnzG%JmXmEChXLnkJmOq_r~N==KYhMS6l28~0491*BRGr(seGsKPd7`2z+4d@M2Kthe?qdUF>!><CUO^<W&+Kw2?g#V71yMIU>ledX*yOV*Za2~_ot?@Ag;2Wk^fnbM;B{frY>!%Mur!N0~(pNC`h3_H0;B&3ubs(Pk122#h$5o`jXUBhlz-5i3G1j%lUDOW_LQg1O%KIg2_j@vGdPbI=q}tgHNVbDu^K12JpfZ9JU27SSO`vqlP+a5jq_4@iX(YaS^y*U3dq*L!7~7&<XLn0y#D|SR3~5<KE3I&6btxPGZo_fm^>0qPOT;EgVODr~i6lJXXOR$ZdBDpw&{1MrLPVut=2_BGgKaPj&H$UEqcyu3?*sFUXUwgi6xk-b9K@r{xlr16pnfi^4@Y5wfj>IOv!G+Pk(~h~WU?1lG&|oe{FZ8Tl<;DsiX5Tqpd@kt@YL1aju2)Et2q?I5XIiWmE*Yqm2Ylm0Zm>syTXEL*v9mS^ipstyu)bNxcLGzXdXvf0Xwwd_zjsx<a<2TqA~RE;S42qUTgw+qwCsM7TAh6=`&%`D~g&V9JmK165b#(sgjsRis))_ugL)6o3&%WPn_k3TK36p0R0G!e#rR=SUU%N2H;kxY8)D}aO>;6U#vO;P;+Y=(}V>CbTiwxPOe3x+L-EfdN(gNlmWS}J}lfM@RCyte*hHy&G~q%uHJCv#v`ls~6r9`QVpOtb2#MJWs>WX1doLl0SpSZ-7h0W#QoiO2KaxDIa;JimP*khC6X8y_lY{l8NH4s%ZWXd>~>IxrrNYt9D2M>hGQn+D8n3o3zxxNKMoLpiVnt2EOEXO1*C4yLylTq$ohPv@EiBtakpbt*Yz)&n)5^hWh9u{;XAD6qiDZR_ed>zM_gf72)|%)rDXp^Xs%XpheY8484X!o~U}zMrR5(^TvXLJy*vseprgTgO`3s8c0hEyh;&TDixV<T?vfBQjJz>{qEkdyoIR1RSITu3u490ru4K;re3Cw(4Vmt+haZl?5{fsmH)`rR%Sr0736~q6BWJ_D~(p1mwtOX8L1jcDoRc$TD)9Dc~6b94kBR7&!)zf5i1G9a42-m1k>n|La+$>Q$eyResRB?;YCYz;HPZu9gj%)oaR>p=dUi!`C9vT=F`W$Z;omDZr$Z+>&Kuxk}j(U@ZKgF2?@lkBC%<k7H={y<I3_AMLOX2KhQSY?iLswO_2H&idLwup=ijInWioyjT3;#u8{7oeAOR^+k!m53<t*gxpUrt}P1|@&^d*;Hb^pbA6fM!WL=?of;ILh3cP$xEsnv5QVX-ng6n^qdqw{V-hM6@7M9L01E(vz;%zg<qYWy7Cb=T=<!L6AA`QT8=c-cSJN#PoSwnN6G}pbhzeC<Lfv~V3REs2sI2nH=8ztyE3x;IRNpMBQANbH*#x3RYJv?~w=Qg+R|c|4>jdH%35@+HU6va|G)9a}6a&`oV|Zl9YrrOk_4~Lcqog)X98)v>l-d2rUXTyptE{p8wtk1?Byl2j$>7tnc(TzHhqI4FD(NKyi)#+KPj+7~HT@G9pTX)U2VBF}ZOD=)<;g$G!ab|b?HcHPHl9o$j=V%TdwSH#w6%kp<L;<Us}Dgg9F*M=4<o!>fzpOlEWmXx(LmrT#bDFJuWpD!S|qwKM!q_3%y2wbsjBCEyme;n%WxX9vhD&fK+xq?I#lh}HG=L#aapW)6;Zj}W&G!BnZsp~lkz`%8tiDc=#3H^#FDXnmTl0AbEHq@oLF8Od48sJuktcma<G@y#;fTV8^#41*p-VHr12A6Mg<fv(0H%qXD(PYE^f*jN12X2!r29TStbRu1+E$p>)dWpLVh7P18X3l0CKLps1ZPOeZat)Ojl?w+3pQYK<-$2M@Zjhv^g?;3E@a~&*K5;@bCWWK-*92a+#5GMIJ}vmdsx#o@F7nRve{hh`$l@5uik@aRhT`w8tG1iF8?y$P?Er;ozk11V|(QWek63=wxE1o@acloM}rMhj`vcCmQ9McS@$y*8N!xdr_^HCGNCMT3N0_mbS(;+u4BDO95Rb#{6p{*p@DWu)`!Wpj71R2<q4h)*pi%ZHedQpfXK9lK^!LUThyBoX2wz1n2!Z-MOtSedib$kid#y&;mVZyo`8Lyyb`8XohL!GIY64C4J<lo7}SDz62=5W<uIgN`g&0Z9#7+j(s^L`ik601uH!{GRqhFoD?n~T;^4$6cgS8Vs`{VIa?B4porB3`<SQz#a|qS{PdW!k#S$iPGJkNEh4pG)L4W78Nrbv^gfNCERoch)UdQYiqMpR2cxsNKKyr3KNj`FNOUTdr(V3;RvaYirwub&yDsxRp}X|#TbV!#G#H_=v(izt`uSZwln`<OUn)P10=k)F8$$Hnk8cc&49gc}gq>#v6bE^9QSLK-sE~h(@^r(e45400>jU9eC_WNa3VCVq3HRDyF9D?t_>0s*Nbp0NF*4jq8>@e?Z@kmmMDE$)h8SBI3=I76f7i|yzUQ>`ubZ;d5eX!}9za#qoY|mAG>BT3DJOsl;HU-Q;bxig!t8t0#326*s!9JO28xHXzlRAg)vJE#A5s=!_i=$9?S5lL+2Tu+EnzgnBjM_jf^@V>q{)5?7ul_=>geh3CC!eZ#Wx6W1;$#Tyx9iiR00Vt0x%Tnoz18IBc|VyO|tDqxufR$IY0Sg41n^BNCDmA-xXOwXFkFh%I7gYNw^J&^2|Jco-0S6uO$!0o@tFj%zEIdAPWJamHh@JO{!vDQ)-%s(^{UTUn?`s|8A59DR6;dr%FKiPivHG+xT&uP^`9*J`qt_if`jDc!e~W92j~)82m5?fOmGo0fAMdQqbq7kvTQ;W)0_>SssU3kIB@XB_q9e`kO_VkdN<zItfp4<{DAOKySL`_T%>$FgpWd@hs`GmGq~|g+EQ1W|*A`!W7S<`nIaMN|wy6Z8a(XH*BoO0%+_$>?bn{?2m^W2nsjIpps60UqTiGX1UynEJ?iy&R@eWzf^X~B>X22r#1B!)laVOVY@#AD2rpsB^ZS}v2+ta>bcrk<UMEsC$8?xbp70wf^&5E82BBAS!W#7AU>wnZq3p?u~(J3Pm(>4J7jlz!CLT}ozBx8#$dTy5!r^gg-}z7)XE1mPL6#?^#B?cKV(#WsI;E0Q=<xS>+FiBOdXS6YQ4NHDi2X@F2(Q*+dedQWrGl^QL1PvVM|E{MRiRapst^;y?BMq-czLot+X~pDcM0HOkg&*fPcj~Dd^`$Qoy9~E_f7`fH{%POf3j2yn#GgajU(@<$gYrI3Z&0_i$=xuBR{-hE=hHR_6o19gSC}xKaX8dDKXzqpw{+U;embK5n}q`9${xA(e2SFg;%$5|gctgoV_OS-`AD;9|3-$kF*Q;k@C*U5}x&L|Q&Ud^4Bjo|9cS1jhHERfeX0d}S&;_Ck83NBkIl#W^bTCdoS=Q0D<7k>lT=IrJSr1t6`j8hjRcAFZONQu8@p5j8syZlKpJQ$@`)VU1eCs`cbqw;YckQ7i~TlMlCpaw#5WT#ZqJW^cDksfX<5z@Qw*l=I#t5t8I#bL@4Sv)x=Fo!inPFeoY}NBNR^BkA)l{n*vGAYLQP>_tM35wSuLFb0{{?0HD7zoR+JMhoP-*jtf#c*P3?#0=yK+T<L{i%x2q>)z8h+X^WCDDB@&_B+w1M5glR>#<eXo_-jxx!9XTwP;?$5os5$EcO#XOIqx7#Ov(2PZ96LnSm10m1w=*2$QGMmyB5UHrp^^pdoB$7C14$LzLuE=d!^ehKZc~XYB+XHkx(%#yG;k3y;XfLy_)^;5^iSdI^=d9FSH&Eo50bPr1uctJey44}}R7;!<IxZ_HD*n&vS3$>{|z;0f1gmwLX%nfXj+DbDrcPgU*N$+@=@kD7tgS*YQ39l^=1Bj9E<GXcbgn`6>5uN_HTX+sU_@_3^{Zr83rm$mgIU_6+qjInd)4LpGR`Q*YC6gg?VjMKq;-f0;ndXghT4hw|*0?5<f8lS`&T=|S-GgLxK{RWclq1hNvWx<i<JV>Ibs@LdGAu(8FydAy|rZiEZL#OZzOp~jYs!*oDqi8rP5c-OvUXHAM6a~=uLc`M>u)X5jj-V!?mS!&0Y#3zLNL`ID&1+z${Y0>~f5r4n^uIEi=3)}4uB-yRUrVc06J}Z%6!omz_z?l3Y@Lv~oqYjhU^Gk4{Nc)A$Y^lO#;z)ht(Sel%8-Fp4raoU$Y0GhV1aB`6n(?jT%AE{W_etQ({w`SoM~Vh&N0U##xt=cic$(ma4o18p!k;{PC}^M(+Mo3Y}++8ZO*)7eZ^#kZlSf+9O6gCr~qUcreRWtd}cxZaa}l*g04Couvs;k|M{PGiJwbVw{fn3au7=jrX}!*UO8C-<^)lC>5wrp&e+OHj}me_938*!6yuDc$6G?vGZ?<_jzT^tb4N*YCkm{vmdeEH!Id-A@aK+oQP=xY9GIHU<Xf0dJ9_p}12-2VIH$o%^bc28TZH)|5Dm@8=1$WFE>2dw;~Fjgs=CY;@*QFHa}3Nw8E)gh|6qukIc!zS@(jsm`jt=#tLY0IOGjvZVE)cS<1(Oa;1=d)*{=bt&(Ab<vt3+KhC#El+;7hiyiXLoK+w8)1Wjtjk+5ZqID)crkdO&-c<|D=7b7qLOcl6kLBEF@!Ms^bsLs`VdrM{NtLFXKr}IK?0=dcnhJYAeQx=7kcHAElQA~?Rrr0R9(8wK;&$=8+lAgv__W2~1c}DFg^yFJFJ2E24w(epL_B;<z=3QE=FJ-b38c1O7n27jJe#(kg`1mGP(huOa)?kg0T6A^<a7B3~=Z;@0jlCLj^r*Ad>{_BzE0H=F*uhCrU?L1B4=auJUF!RG^cg@iK^pXU9?q0{Ay`BR_&(4;kEUTW1$X*1Tz1od;=qdyP!%<ZlNu%3yHBf(PBT}=WSh@e``6h?lp8H)(T*_ml$P!t_ytn&2rgMPh+@e#uwdoNehBB%w4N_<rQ&m)*zrgRZ?raNxgiRICoQXf?t7)XD&n>Y_cL(B@<Vg0t`#20cvO_!286p7pc>B(fe9``5=F+hpYlgvayw?H*#-Je{yIBG^La;4%ThE>KO74+mTd7aw-FR`=uy;fhbtBW?fmWX8nM5=MIO)^aQ+~&&{fS`ASL)b5I4*~a=H|9=0FSY>?|kgPdR$YU|e_quR-|{bmkMDvJt0slrPKm6tFHg)Be<kAp>rftHV!Hv|=*%m5L_$vT5X`5~ZOe>+9T*dHKtkfffw}9J)_+)c<)+s#EHjL`+~^tCQ$$HyU#=#8H2!PwHa^SWtp|)!&k={cl-fQtMu6;sZRTjTEBD2b#ps0pbK$C90p0GcgphsaP`uc0mo}bU4m25DWSW54H-t0UW0TV!jVsw?_EeeYUfPJzhBWBF>k^o^>Lf@%z`baMAuXdx9C@nttM9M_u7faxYeI!l&P4@BUpx`l&W!!V>)V2+BZtk-{1^2fpLHFkRt9U!!O?+D$~5bcQ$f+fB@^+xJ-YeRdj-KrmUfkB0^8Ky~ZMY1{TM3$Q8tc6ImVRL*$B4JS2tJ4c4xh7gwGeN|m&WyZ;$l$`(aOvY6rVR=bv{E^zUweNyM?I`t@xa1$S1tSKiGZ{a=7U3{sr_43uxvZE^K^<L?P6=gUuQO#1lL5qYfuQ+&-d_W>me)V%e3+WXB#xl;I@<EbKbh~t4e<DDgwfyf+{EFCR*K|K+|~_0*w8iVSqXk<m!VzInl)?%0cX)&7Og;SE|$ONkRR(IDPyrYl=`_rhScY&Im(q_8X#w%I`TT?_Bphi>BeBIO$r&_fh`Gar^mZg?U)7OhK4@$+h|2hMTfrG(P1SZk+hy+N;e+H9s4GHt!WnYjuX7dy(JAgbU&$u&OMW(3{cz=wvoRRHU;LUAk%`&JuykgAoyKHGMUMiM)7BWU)eTe0veP161YN*xYGLX;Qb_SD^0*_KENC*YVGTD1}{>|ZIdE4Ye>3rURtW9DV#k>@)IcXzoo~GuI?62@IOkv3E{YA+^c<eib;J2?cNok=0I5(C24s_ajqZ>z`o80-y7nc9b*KzG+Kt*x@;~LL$ktoY9cQUYPh8tk_+QTi8`hYwdEayJKtH8Jj9R&XOb^_U4)N9IQYj<x&ml;uwr!u8AUkNM^R{MXh;~ei{x9)T8Wn={GZFlj-g0RMHVHNq=VEZt@U5rNGxEm#S9#eN$+O=@#VJNqhp=qgIl89wC*@m$h=~jZzDh+2nIL+;ge&ChlvH+!z31!IRCTWM1l*mL%47nC$~gk0A4u=K8Oa}BN!7R$?uK(I$pKWwdO1oO&LCfl7l}VKiK&)f^`8h!Z(+1>w%sSXm#UbjaLd7*YTKONX>>W6Ct)dHfVtAC0*3NC2D4A69D&j?Q>!`bzknm(>+z0q=>;{&_bfHFUtV<*K(}{Os>_UV+28(4~(gV4)g-A5{75$+)yG;epq9Q<<|obQ7&rb0HE&~P)af|+vIzAOyiw{Jfs)s4}}7YM(3lxXdp<O)1llB4u)iI64NJL=zo>ERfuN<vUarr>BT}gj3>4QYe|z}I^#g9HM%UhJ76~;$za5;k1`JX{KQ9@pQ>|q3CXENi+?Mb<`)(^|M6j1<!)fBg1Q~K%BfwfN!bG4=nxUo2{i=x(1%9O$5{Jh)(tD}sV`UPn%bmz<a$P{dOyiJMTne~fJ!KX0;`!MRhQWHkeZnrI?mTp?pFs!ZigC$g*mO|4h4XHWbp#uj6f>Ug2C9omk&~kz&&&L9;^P+10x^UeS8s5iGN2v8VNpk?b?5<F<cQ~m9dFOr92YHa;}g9Ylh+CXQWuR6r%dw`(nHdNct3O#>1Ff{gb-Tpc;7ROe!8k8M1(8bc#UByR2<C=}y-9{Rv7=2Dw=5<ZT2xag9eypw>|5!0Ye|ycY0Qd<F&$QZSP)x-h<svmfItsPJBYcl-VS-uL~k6FzbEa1&K^wx`yynW#*JNGW9!Ig&zJ7s34|$IJ1eQ+TRs1Wg2F1i72G)X|*%wZjlWw1B-_gcPttM5GJ`&qjNsKXBnQlbE3d4Lie7ph06kAg|A-1!7=^abN`IqSL~ouE7avGt1^jEe?RM8Din|JIl*c?^0%^ha3Bi+SEqm9g%ZH{tiQ|#P*OtP!%GIm?;cJMjow|8mabr-OwV1X^MrIVbNG~A7?$fc@*F6XU+6~WoPPT0DSH|t^fLUo9k~M_tE#4Z(zcG&5gI`{Brpzy@XPCW)9qamM)(&*V)az1O*+2dCl3s!#I1_ISdJmc<p8U*EPlddi}t|4lrm0Gc?F_W##&O&H3jT@64ZSY`)2we9l?&PHC!yA%BxwlSa3R5Cc56&YP=q&fqTd1@Qm}46FnU%z?R!Y+Ed*`kmRQr_p?9{`<7u)Z8RBZEu#xG9+b4%G_{oRH$ED&%-{VqH9l?ix2r{wc9r2ws!n~v)*cX49s;Hf`_a{?p{@AkXiHe$Q~W1<J)&{6msv86`SQY$FWO`2(+0NO)BCh$Mh<_Y$ePiK}#GhX<;Txq2}D}k`zwTCD)7hm2yu@-3o2x@v>Xd#f`G!L|idD15T9KCXi>PyB*l$H*E2?d})myS6MC8W#!p*YL94FT=B+NU$iYR-(IoauJ(DI&iKBH6bhImfPlye6Cof6d=%ip*=RaGL{fwlpj)br%`vNXdh00db=-`H#oI=sC<Haw-p{>Y1`Zvl5CrBIVEpMU=Dy>;=f3+5?`EWl|NCh4mB?EnXNktCH>P*VoTpc<ZTrm<wJdtFLQ^Lknc;>RlAa+6$q-xNF~&fK42nH~9e*vXL}oG*rr2@eZ#l2K)w<dIkQVrE9*Ndw!0;U$D}iBj1D!edu;p6ZXa&iGn3-o;=3U0ST3fKX#`ZN{M)Z5Vug~JVrsdUYo7;f|Sk3sc64kTXe&=51{JWihzE7>aY_!7tJ0Z4QzM~cT<2*I%vu1`f%kgKg_3Q^CVr(!25!SmWU|4%<Rt)l5$=btsr*5U1YyRP*l_gUx*rq8gwNu`m*OF-#yql4r6tlB<r8({}5EQr&UOAAV-?7K7zVoho_n)MKGGMMO7_T<wN-y=7vDQ929dKs*`gXkc{vWoUsrGZqL-I@|Wb$l~A`YT4AVh<mw0eT0DAd6`<f4ve_7;&RQ4~c{ER}X?qiVcSA~6=MGlnEkhnFeHN2)9XXk~CFyPGJ*=_t@YU>H*R7^*Vebv4ry31vFXIp1=Zo>bxq?3mPpsb&4_u=(%+ga{)Kh6*2}P&9D{aw5}Fg2TJ!gd&j0{IDBzm@zT^Jgd7jFXxwjpJ%C{SdL>jS(u`yCJAb}NTNisgH*~Z-XG8u_r_YJ2pFkK*=>tRp83KB63Qok_Z-^R93LQxFoBZeN&g43mg==N&Xe%^KtT>Kuo9)(noGHcS!%s)DOnhe(#D>9d5aq3Y(@;4&2m#R1EPmawN)G%S85q^XyAPe2aYK2dP)o5>kw0&t@bRY*Ir1R&iJX#^!v=$`&=*f=*rvNuKTF&tSCb-?(}<n$L*Z;*-Jb7l*`!zci?Ql(_L6|m@8@lQd@cUqxbRa%-j4QXKCI_aK2@_wHMRcQSV;PTl;qBuVM~|W9`MBjZ!mDJG7*`n#0}(zrb2_;DOJMc0NliAN@@8Z#Ejv_ql$?(F51FmtJc->fxU+r}gc<mZ#reNY8n0xmxS#Rf{<{eXFyr>lfEnU7mHZv^l@CnL2St_e$;1WOT-4f8($IrEV!kZIEhbyLQ6_avcqOiZT5Ti<hSyxqX`Y)SkubG#j1q$N6_LneX_lXZ_3iB3it;nS0;*^se>_g)1d3p(Q@GT{1V=$4Pe|>F~_;ye`ve{x=`z{suW=KnN#=m$(UyZ#bT(Y4!+5b0TBW*sb21dMl>b?%${|QJ{9)2!o|G2WGhtbB}wLX`m1Y8lfog$WsC(Tb+~`h8d0FXWOOu(WZvYxmk!ru6mJP+9hm{MqaWT6`x+wEm*k8kPJs6EQdTF{ouT_^s-%M)zt11BpSibId5}n`j-?wFP9BW)4M6KU9`)8H$OJ&``nl&m-<mR(LSVOyg^s_6rlzhH9Q}_%S0@P-?JVXI3l~w8^_j8a}Tq?z0klBCeTpizMX%$R!7_%7B8zvPDfs*Wl2}=&2C$j8<&pDP)e}yLdT=c>$$V#KepCtQDZOD|JU<0?y}Ik)Kjg0{y3cKJeuY{>f`rhZNuLkVc*>n4Kb4)rp#KgCn>Y+6GdB4=7`*z)GYpKDQLZ*OcvRaGEeB!cX5*`PWzBfX~(fk9dV?AMstMKY1+^(zggcH)2DK1?2qP&D~)qb#m0HSeL3<nzgo`MXfiJuTTq$Yai1;OUTxls>0Dh-e!ASTGwXlX$BqVSnTZ-Z?k9h)16~JRCKrmd%_2{*O==i2lW~W)xtiZt4T#j9yZop2$d$VH(d_j%Qv3$@(m26JWl0JF4;JECVj-vE=L3p_J`}<>qyY6;jj_gFyBCp8I+n6jJDMOXNu^TMM{rj<BJDkTWh0sURol_GtEbn#rMb(uQp@?{6$_S)Bp+;!MmqSA!wPhixqw2V)1%&H1#LZG2;R*$E+h$h(oQ7k)KSkbeeW*Yh=)env{dufcyHWxCMl@L#OKFH=*M#n`f-waG)_s<kq-SG-6a8#0Yn5lY{%$~)|jH0Wkw7VG%#WV85!vu1U;Crfd&s?C2*j?LI4H?g&;;oF#uw$>=6_u9ZRQ^f`XnvrX02dVpbTZ;-gk8!CHN47tK*#;`Aorm_YH7>2J=7ObFI#s_p(L5#elHghR4fq%3obn9jLDDHbJ|BFRu-0;iK>ufnC>iQ;S);?_K%%?T7F2b9>G#R~L)`Y4QiO*=|v`E|ba`@UxHUVA;yYiFy@`73Dj$ey$I|Ndz#Ak)}kkN>JU6VKTvvrVJQS|@EX$DYP}&TBe2-er%K(fr$y`3JX^E+$;Q)7njSlFU*+pY^ks_Qd&aOipu*y}OZ8DO03WN<c`G=p|m?tIx75v#av*yusC8`O3CXy1kznm#L@Gcp9wfoHC~+nMgJ|%7}SLzE5C@b}*%m#tHrG&jz94IF<nEpgJ84!<GbvLbQa1LY1V>7<zfqJ`=yiSkSVnS4#qg(oEopBDGXB=W;Y%?(jIT>2T+vUBCT})#%M;g9>-%)SdFpcPrV4%$O@Pu2DA%HNA~;;^C7_r6|dC;X(!tV_7V%&NgRfy5&X&tj5_6tEKI|T`o(-EF}fp08kRqL(w>nmdTxf8OIAMNcl`E?hnaDAIubs)oS^(W|n3C@)c}?#+^EmURk!{mhMvN{?b&h?Xi?|pU7bd&}NcGp$Uf^Ea0f2%78!u7u1t&7NCuh9ToLh>Zouf3tcF%l$k^k+o`=lCofBn$IDU_MU4|oMP*Z3&QvM%Nph2q+vF>I6t^f&59t}XRUfa@$vr4{6lSr~EXPgaTCMuN-5w5QR(jc9Q|&_XY=;{DmLt>%J$z*)Pz8=yAkv6eC>kdkgW23z8uv&^G_({EG@}F(GH78&4;{SF;fEqJFd}n;RYC%h`_<}<)0@__JzmSwMZk~RC|9XG<s**Jgqhn<8?;%dQX}>uZIly~lNq8OOTtlmsygAQ0#7H9X`4vLHi-$OByLH3X0|n&Fqy!LwRhPf3UFQ&!|MKcQYfDt4hn+!M0twJR&fm#+9{3-IRYR$&H`RrWrHdoN-|fn>_npDSfZRbiM_tPSFXKY{MB8O$sm{jb08`OIEGg-9xUA)TW6fVis{CT+Q>8KylA8)r~KrpG8MXsliH}f=xxcBZVtzz-c6F?ZUrnG-~00`9fh{?x4-m~wk|U@l+RJB4Rtn%vSPcWmM6Kb*zm@EbgsBO-7K|QNZT-PMPA*DxS@D<Z}Le`ZOlt;vtBy8>Am6YX=nL1QVCo><z;sFGC!Kad|$7|!D-l3VX8D`r+ii=s54(aXP4>9rgiJf_5H(8pb1b%RbrVFYsc1<3W>Y*+N8x31k3|VE%rQ&JA6BodpS&7w&U~lGJpRu#-uLm`+h&%Wo{#F*^(e>TuN(V(X5+FKW9w6f3Cjw-OQyhiImbw$5WU&Q=4U$8z~^(NO=^DvG)7f?MmG#FE4Yo)+_tFoVJ&4T7&a%e9op2kDObrwMWk6v1-rLINAE2W}le09M_KP^4A)GMlBHX=*6{n$giz`tyd9SKie=uXvL!%r(7>w^!az$+V3K6nY+mz?{YbdZZaZHT4sk@AVrA*8j8XMM`j(i(-!~R5?ihWv)9uV-=V}siSmr~{X9#X6SKb8Pg^e5@#PkGEeW>akXZVz^X2AyOI1J_!r5pPCNNHj<^%$o+D>cjB(J;6k!aUHas9smmV*<aD$=QHTc%31fdeOiWG5h<jS8_Ui^XC+{>)-^_OZSnQs&pX=vg>2nf2YHqREA&n7TJvlL@7bqh<bQyw7XBrHpSVR5PAe$~V|sg~ICR8-(c#5KyFyxsxt!@654d8Qt5ZdGtM4VK{V3B?mR_Q_D?q7#<WV#CYT(jr{cVElUxHNFbNv1!|nkasZAE42l38m=hF7HUOmqWS9XoQUP5_Xs|$|PG^=fkOl3OLeXnpui9?VJ!7LfHP9zx?I#jt939bSq47DQAZ4a$(Sl`ip@SAI)P~GoWRBV{mzF65Q`?`>Rk&CVz$A?tr7>uvXYY_=7V4TV5KQD{H)?XFXCBmq?(KS|+~;1&^((#Vp|yUs!#{n+inelPbI)?rf6PQVL1~vuw~dy-w;GG9QL%NWn(KtBP(fGP3Uk*u!KYIP<G~mWYT2eeT6wAAqQ+J&28I^4gGQ8R8TDjW-6D}{R95e+_G&TCnqrUB{^GU<iIYvcXl1r8O*hoWwC-iN%h0uJzRa38c8SFj(Q%qcosOrdYlkbO6<G32b;{g=R38;kXPcUnY_&cnirU^7EnQS2>JiJmL9LOC9}-A*q+k#W5XEc+(LH;UHUu*@4D%9RFIM7W=J#<RQ7ma-#1LETK($2=sZ?Kx`fb{-fW-_I1QooPA`ir!0Sb&Ul!3X75HipQJc;(JBqN7XDMr~r8t0r<<7%mKB&CSOHM&GD7YWAkDrtzAlDJDEsT6C;A&Oh&yOtp*HA<0biagcf(V$LD&oGh<I~|dTl5{YbXm8O|B6msx0*!=7sFFxyv4?Xe?-GRF><h`@keO*R&CPfk{GM7NNC<&ca(!COk-*Wmy5tqOMUi{#Rr@sCr(3if*8IlXjL?~O%tRk;`Pb<o9fhx^Cig4t^azLj<>I~fFVI6Ek_3(voF9uTG|r4XVXk{!_%}o%&2>VKxbFV&$eHev5d=P7*nnEMZw^SNWJKQ%R3Z6Ut4VMHg6fA+{^IcO5LPNM%_a%SXi$XUj{mM^JnFZxUDaHCJ2YDJ886=tkDz$nu!0RPM!1277+4751kbg?Om0qRC4ll_=A@U=$IJ9?hcTm#73eZw>yWzI{VvrD`p`xYNzPK3Drfb$DVrYukmLNAWoQAX_F`_1&9i#jHWOU^(L<hFjT*)pJ$rRGYgDnKwpCPK-KF72_2qI}O2clRd(M?(78dxer#RQ5hLjVA(LC$7vp-WJQV0IG+gl%{+;eYwoX2%3jWL`j29YDve8)OQ5E@|4xp=i?i$9yI4bIZcMFmG>8aR+$TeanU{!b7L9j0S_PheQ3@-*5z4|1JRnS01RTC#`qko9saQ?=X5w6RRucGu)_Q{z5Hp6%nhx7qC@ldnv^$33;}@658d?y=FH^{||8>TSg;r{?a4mOoG1Rq3tLU#F7@Sw{vD7)rzIKB2s0--7>UA(`VY+j^~QoPA(I$FV0TA6GWQ6Bn|gsB||<E}H=$fB=&~02mq&NJR3GOd^u?;RiHB3lT`r!=wl$l8I;z!Z6Yx!wdogBQOFmzyJWZI|`V0DW+^HFgbCjHH%b$u8YVeUwVuO4_IBErrQQ2AhY{JCB+}iDvOYW7*lc@nTQr6ZWi+JnJFQloGtnhA(IF3`Og;zeG^G$e1LA>Az{i=iWceSRqY`_%5dS_&^1~gvbd>W9j{Rm3RF_eUMWeHD$7tDnXoH*C`s#6=NyYrNRmdm@Z1*_eMYIrqipUCoqMGCi9_Bg)c8o_(pAzVsi#XP<5(vLfx{L^Uu1$6>3BGwwHxKaG+QC*J<uop`3q>Ni|0wbK;0!(<z7TD1uIorw8dG<)+!`iGfw>&W)%3s6hfTn1J0KV0rf2YU4SQWrNRx`M~$en)3C&;f%puFr4b5@5YyBX{|%)nt{O=ZxNLEfkx;Ug9eJB5aP(>Oi<-=IG~D9aYz1SHwT2^09TFps<c2)J;WThB?J}GQOdI_k-w#Md=LH~4Cnq{X8k&5%@5E`w^yVbsqjt-)yWoGPIJm6Y<j2i!`F<h{voP|^0NbM|+D@J*d1we2dXm@6U_?$R2a^9I;NlRb!+*h&hY;E|20_!7ua$V~WZ4G@8e586hqgq6VQi3v){<35@Q_AS3N5ZN<)uXTqae#SQiRSAwX7*bq@_GW8VVo_85CytccgH^K306q%=h?pw5X2AC||q08wd&(y^V;E|F8W;q2Y{rwk_(Lf>IrOz>nOpU{E%NXG3)y+bV!n#~hr9$PGeb0J8ou#$v=bSpiP>-DGc&ML-NCVx&5sx1g@gSHn<g0pQOs!c*`9iaE!(qUFNIM{Y>XFB7%HEn_?<8LbU;ebW`wT8|=5Dc&f<`&yg%^FbL7ii94=dE}`{h-}4!DIou*pcR|K_}R~MC+}Rq(`d2JXfNYK-ENld3RnW%H3Q#s$trLa!URFC|5@hR73_0xu|1pO;_!B=_1Wq%QJ2BDZ4K%3AuyzvVX1_T^T{iU4HxM_dl0uaEtm%|pzSHLhAnvO@%{2V<>kkl*3q1LcI6ipkp4ez{zs_SEsF9IZUue~I6Qj8phtW5*C?II%S@KG|0&jM;c|bVL<dxX5|F<iFgrkK;`jGBh_^_o3t_g-9_6n+3HLl!Erlt(5uu$}^nHBW(o-4oRD-XjPqJP#<X{s_Vt2T?NZ&J7GnB^|FyU?8qj#PfWptA_rin7D)?5{EL(~3m^eZg}`9C60*a2xxuOj^^(Hpx<CIzwCQ2@gO8Ml<n->g4e>|xg%_^I=2LHtRxMID$xB>p#ZPyf0~On0_x?(b$vP<Hhfr~<W0y-SGuF-+wRI+6yf5dztG-Et(WosP((6`L8Do8;qWi!_oB9I_pVE(eDc6ON3G3LEUoHd16~18gp|yKcYmMxw>6oH7_fI8tS|p?$KoP<(3bIJ_^mh{N<*CiSb66;aF!cpJbLK}U*O4!1~RnS#FpfwKG`qtM2K@i6^M))fi2oV8lpo6UoYkgg?;&>p$Wi-ZOiro@!^_bDht-Ym2-<Xp8ZLp~<!LJ@mRDy(pZ>~uHpVHLUn;k?ZtEi#7D>!1y@K8i2HoKM;;v)!25AXCZASk?D!->oWJ!*$r!&LpkDz=4i<^u)=o3+2vjeLKC1qiA%aOaUH4vKpf*-Tq+mrRbq9EP@jcX6)!zzG4aN^ha6V_&_4R>q3%lYcE2x^qG=^=6pXCz1>a;gACvk7F9(dE*6wP&Y9zA|Eu*6Javo)?Q5v^UnGv^hjSkM+%=uS3c`HEtW9Ht@@ig>odqN`??>f4s;jQZclG1#(}!{q5ov|uRgY&;b9gBefx8`b0!=z-dM#I^@j?^fHQBUHc&3rNVu`eJMT$HiY8JfD@HnFNXr!^8OW2Uf)>KrtSY#T)HJ(=EGY3YVIW1G9ns7H;2m`;)6MW17cZr&N^e?jEk4x4rrROUu**4D!lFA4;EEk+t(nvSr#Sl%UtrLlh;RblqF(s6bL%Zv1#cT=q0TAK#!s9+Wsv>57a1{)EdVX%dGS4p@&L(y4{<M;@5D99Z(#EQRP0ovYiyW_ediQf^zp>H9GJSQ!d#-d5*V;?oON?6$V~kfwHxfcN(k>13hXF9}4FmZTQAg4u9qq3|cYK{s+4%?HW?*;!;CMA9;bn_yyG5N%g)|^$n<6b)dR+&W0cc8}c`U~$Sb`WKM6e|(`l;8F)AS3{YdB-aD@y}grmtPB>gB%wpUs2MlZ(_7)>r0QoTFhHT>9@e33;yhdGTI>0LEhG?Z?Ym9I(mB+luOEPY8y1@!9Rf0e71-hE43mW}42K#@=P{6TLE|ILR=-w*w1KMh&bQs1;+S9e0Xpp1R{By|-Fp<nFNYgMLiT;of12Tp4k{scc4LT*<QS#M>yAh^3rp4Vb)w)(8EHc!G_gQthKT6$6yvp|Duz&F`-ij9swa`w8|A{k4kQnomh+d|^P~u>5U<#iiDj3WF${d+Tz6)}VTATag;pHZ^~FZl7fjK<vLK99RWSaLW}SfTPz&U**<VpAY!X`nnLOGnj{~TFkvomheKZ!|H)rxTh3U`~+ZvE%!Wtx$)mfh_DJg^T9Cb&VhAzaciS3z)n!+Acp$iOT~wl(i5?^avwJ7V)~1DBVjKt*wiQ$M(h{z{**Ree+PbgynLE`D<3>}0ZixU?E))!f#+})@S;#4jKYh;^c%AT3}%>40D1Oc3YrcGL={=Z-#}>z*S|7xPk5T$w_I|DmXO~F9HPO(0W3}))aWq+`}5-1+d^if<awJi12;U4?2~24{U=(hmF_<3q+f5wnl!`^%8AeUXw<NjfGj&$zoz7oD{7ljm~kg>EDv5CZT%rFK)^p$9+=N@r}9sUkp4|-zt~smxGx-FNXQrBVk^h#EfNPq$qWpQ8}l27NB^=S1%WiYD*q3SA};g)!NnZffLciK{$W%x98Uz&hd?%GA2n3wTIV!^v%Mvf%w#P7sYy`HJjuBf-5<mP$o-4>MH@tZ)ft9dDAQoBjx;}*4A_AGBs<mY=q%m+Vp8@;G4v5huVgNYv5V-=>5C$S!PEkgr|_M)FM5EiS0#%3I5J{ADZT5}f-(ne3YSMstv{Zm%;E!TEH8IgP!yW2?2dKF&&X;8L(ISnaCGhV4hkeTaK?Jv^t{s#6Y`c8RE;VgdxpfA)&uKdY$~oG=?dtHp5g(#1dwZf1=+&WA)T|^=!v1#@9Ek~tG}*;U}<U;bj>5cT_nu>JR%ZGAzOIu>z`>gUq@&1bk|zI=W%`0P4Wp0K_TAJ=`w@=)H3E#sTs*bAY&LdtQg@U4imXi6c!$2+>?VT=EU#&zRt9xXauL9v59edc@D-Z*u5SRm%uZDg9b#m0mpfFzq7@7cAhk01VUTSFDc^1dsK+dGtu{x-%6JEeP8AibU2-4w+qeDjP|9*X-s7p&}Q`g7=_zsJH*yQwC%Jt8FZ*>NS$a=holq;p>hr|$L%5~4MF49=ZJgK)yBjJ(5lN-q&JcoP4yl?0Je%6aIC6Yme@cFwjba1Q%z^UAlnX358fE{Fs0I=l-LLuCAVFZFJY3vsn$V#C)|5uLx3<0G<K-=0Y!{c#^)GdmDAtM5IA07G`l)N-`uKHAb93;%Qt~pX(SgJk0O%KtO&XyZ*8D{tgfRPFcvDVDm~rOpw*iK(1HQzhah5_Ayjln;j}EVDg5S~(8vxqVYC;-<jU<Oy|)af)ubm5L4@l?CLjCY?m}pZ64ufomp0xw`&!ew;t|rsLUm}LVF;wIO8$Y(Fkf`jA4`aZzKsrRhzyaHkDB^2j*|>$hrd)6d|~uB6k=QTd@oHvB7bY<FBKo)uq;x}v-6NX3OA+UX7!?D?7nq&AhR*2vzl^X83*Gl2$Vj)e*n%P8=u<^u@){sF5;Hbr?ZWZ<G)#V-a9aJB+J{qY;PO*u+?-kp4+I|02#`tvt}ypfUM399HX@IWJ$vv-!q~pmcC(#UJ^=)eC<bqjFRH9g96?SHEeU#ObG-uA8a?2h}^@<j%rK^5<E%Wt(S>KvzxK7v)T{13TQwp`Tz~9lrn0HY;*|D{G)ptk`B_kcf{QD$;B%?z~LU6zmKt&M1SgyhC1`mvIRA#Wo)K_5|2ed|6?~yVmXLn18?9b#cls|cV{c?BSxk)$9jR144bR#%xKy6CzV`TK0Fn|EJ6*B@UN*OXz{O~UPu~R18zKiqOL3{4a4F0AK%gtxi1O829al+W7`&>ndcUO!-7c+em@C_9{S?}NO?sL1!Lmj(c-oEa;FAkgf^E3owpPpAI{Npn{D?aFy)QPR!5FyoS)iLBZaLJF$6O1Fg&fmil-%PfvhFj&m_*8u=DV=s3^umSuJ|p>sH`*y7}LDMZ@T~RPF7Zm|j;=C%KO1M_GZGUQv)6btih=dcQX*9J=4*3MuqPxFOwFb8r6xepNQRt?NWt&3A_W%^MaSV<I@sj-_SLCV-7S=~H~vTiw;a;M^SFy~xbo!}fXamFNBI`DF*+?pVAp6CFn_Blwn)%z1EUP6ae{)KA#boA0)DB%wvm0^Qo1^tpg>2BqiPOC7<w5ZxtOyEoVlQeKJ9tXS43WJ+4m^0wngFEQkjuF~Vl#Dm{ogwqLv=24OcA2mreLx+_DTjEmHU6u4Ey%#GDwM}HI?koplv3WYdxohhic7qBjYor=9#r;f8PI<57)hs{NkuDA$(7KGE5S??k2PRz5;lM#>9vQ?hmW@P<9Kb%UAFaDKDrT1cUR^i<*c?Ar=c00@_;(|54{7YOC$gi`8<&bFEn<l)lHVPygI#_}SGU7*exz%h(uYjxy-v^~$%xvv_AnQ96y`wyE;S8O!%x2+Xt%Bsw*XxT<TRkN3k0LKq}}HJHgUznpp&{HQj*)1o7%KGFH)M4M6B%g98SB1sNlfW)94E2fNQJaH%T`^L3MVYr@*mF=K3eUV@EP>NC^>ha1+gjJZA<-X~h_pd&Lwp*hh16a_TN-3r#GCX#W^Cm;gudHo9h;!_M()!?|XkZZn2$_H*6$z9-tB;j^m_@{O$JkWlXDL#d=Ew0y^p9SVhK7Jj544Z0E>V6>973|I*QrGhIznn5u&Rw9f|d+`1<j26<8jCoB`+@;5sZG~zwuHc7ZE<V_r%yCKRCQYP$r{(Fc;ULH=yL=45!5&}9SyBT`Bm%=yTX6nhawS~IGWdi1#fr(@E~4P<#>7J${o?xjJWjh-^li0JTK<3Sjp}lz?N9xoOroh?a4C^O*h?c*XIs*h!b%Fm9J59i8o$T>NT18X$hSz>iL8J&ssk$k*|2q2j)}Set<;_h35(<%2>^~PD#W#r<gEw?XcMHEsxI{S!KB)2<T8<RR00QiqnVucBp~#tYnXw#oeF{2WU75rPokBIcRUGiu$R0Bfk0A{T`+;Lda=EsaM*_`!o#YWQmhjMQVA^>DzNl-#~tCEWct~mbse~xqAk2A2@t*FvOkSM4qR&o#&31O-ri=u!!4?!2w&><6Tf8mFUGii4Ic%JWq6ns7|vph3ceyCL6C$>dE9{uN_3+QHL(dK{#TxMwW?A%pD(qTB5}SrXD+tv9f(SUWG#^!Y7CE7(toe+9%G9(;CO=`ZZ8wa#FaHq<CWX3hdv%gSzT5JFx&bQ?cmYD{Fd&2ovk|b`46x{yOi$9r1m6Db<gyIUXob-=YIB=AU_UI%8I3=MNp15MiO7dwH5$5RDrv?_K^RSdNPjvM07%f#{}y-`?7qU2KgCV4HMi)@A>N7tGp)cz*)j>WXjQYyZcB8k7^f_A_HfGRm(`V#pNs6T{wMh0v8eX=;Ka!5G*|x(O4tl{-PZZa(YsQ>=Gq?lp968Xf}JdRZZdC^j=oP$cV1L5?Dj9i!)^_M(dR}`Y$5|T0dh(qD4`DhyomnM&G7Czy&LM`P+-E4B-@{k`ywkN@beY)|_ghGi3NiO1Thj6TqkZ7H#s&%dhAdOEvgsWNz(#gzb*nQi<_=XC<H<e%-DFS}qV}c9+cn?gpkz_$`oU!SNGGUqgD9gFdbL*&^8gcYBDEZ1v%H3Y+lg*CTWYiPI85Y=6e$)40BUg$>-3mKgoaehFdR_q!3IQM8wgbu<0ZHp<D`A!IJ3xUUaY=Ou^o!^*4Ps8{R&qsl#+<IMrfa7%n@A5)_)yH*S>?CdZ4n3>y2WX(R&k}d$Hpy;Ujb<i<{ixOCP!m^-K$NN9{0m`4gRp{erZ{|TkLoFvs6Ojt;I5LTC&qCCS>7W#e3;}HwvtSD;_er&P19nLu)hE;ypVVe+%hG&~u*&oMxtm@bz{tiz?a7sYQX@a}P^@w+KjiT+FlSa3J(4|bN#ihLLf>;|r#axf=&QpX;J#K8$+t&P(%~6EU(JOP&grB_v*~zaKHKJJB&2=u?}iY*&;1sb=ZKR2Fw3XtGgiqrI_@7Rrs`x9C?iq?m#}hiwYhQKpaMsO(w92jk*PP%;$I@hK<kN+k3faS7gObJooSfd{FWLmXX;lz^E@blD?4^EXggl#vebLoFVKDNHsKNJ*uEie!a5Ca&9pIPX6j#gJ+#rpo{qAgd2F|z9S+8AC`(AT@LiT`@9%{BYrdeFoRRqDYj_mrZk<d+TI0bEQkbd>tnTSmr}f2&t>6UwKnaLbq#$;rvbt%L8uLaZOOU8Td8)Y}h>iE_^7OXCY8^~#O8STT(IPYM+XVSv)5*n1ZAWPj`NlscH}xSAoES7=R4Ojy+J*TOkPF9xeyqHk+wa%ChgX=O!Ysg#Z&FJSrW$ax%<44uaDpj~%uhPuEH=yJv1bam;#<5}H*>spD+X^9>shqZ8OnU5zGh8X-f??!H=~>aRce!K=_D9ZcmHrxIbpnNZW~RLKQf1e#7oD-M`N<!%@k7z%nf{gXKG=ClEX*(rRLx1N13eYkKeM2){H+-zgFbbG%jbtH)8o#01Rn`GYVHHdUzE*Kc)3F@F;>ZM>XCQEUT*35(K8wih8lNS|1?Iu)eu$%sOQ0rm3Js>)mO4ikS51HQy@*^oc#_XX*1whWhFA?YzN)Cdnj}N&)%|SKeaOUYl8j;LH73Ytb1GrLdVWOV^HAs`j=eiBw$<E=zMB59*XH5^3*?@(f(TMf3QYdfoc?^zA{??dC)D@l?B#<*0I_q%GX_{{m-~f22f*zu6MMwk40yI7Kf6tUXpe0Ve|tfi=JGQ$2@1`Mu=1Ow;j;dX&<<MzI3?hG5;gwtIcAwB<`IA9NG$O#1EfPKN8^lBe63RJxck`IEeVP1upyLR@N;w68~y894Z5dqZo|`CK2q-DDsxE4>C^@>pP5Zm+$jrFd!|kvk4;=Km29*NcM2o{7xqDIr%?Z!4{Lx(M66XtQU}0{o=Nq6{Ut?>c5x{VcBGt6Uyd<n$7{gi~ho68W$P0p)|%!$St%Yt)>1yVC#c{HfO$F#a{7nhgJ%y+=YN0t^}BTX>owEYXMjD*%%*e-#7{6pFTob{J*jM~U&|?t=HRB<OdB0XZ2Cq~iU9|1|csCLoUV#dS!bg{zw<<p|=kMlSpPLsp3fOpy@qLKJs7CSfIn6V1P9L;wRTgDf}24puDX4%cxV@r1<cgPkC`Q#*m%b%Oj<9whAB#_Fz=^ad+Efxx)aFj0wjh7%FK6SOl0pCY3G^ttYV(c!&t^wtsI>wIT)Qu1CMw9s~<8!6F;u<(NY_$u2Y4hkeBSSvP4C^J{N$MZ40dGDUzKoDWnq^F0L#t;gvOj}T7Oz}?NNqaXk>DO`p4=u4;_uNqWRU|<f03sulznKr}f^e=xO7-NN8Q}R&$5^(nkZ%aq4(IswL>CVT8huwsA7Sm=8)##D1R^9dc~;tbigz=9woYk>lQ^xXW{1$p9|{ygac2jCT(g$pe&5jdod8l}uxk6p0(E${h8$`<EOn$u=7=23;gU$T;7N@C#NUPg#if!E!}N*mH3*pQlV#}gNBWF~u(80EvIHRL=sowjC#$S+ZV}QpF|?jIlgX##QKci~Vt1@30&W%X>%P!dfD;paw&C-9k*26SWA;Rxe~5UC;rybhw#=Nam1xMOh>Kt^JU+uz#*^gtpS%F7(e*Ad0S`Vgc+@PII*VY6j2nP!?$VD58VtvVSA$N*F0@@;kWcJxv??9(2`RR(r0fEt%o6m+IHieXF-(~c7{(mi+mopRe>0cl&}ZF9N4tZOhh;LF5&eni3zl;}l8MPnOvV5LSWm-nINl1+gBsNc2v!jY2&sCh0A0F%P_)Wxi=GtV!860_K<Vbx?#@l{Z>@oC?RcjjhS*iX7yx>d<obNcwflhWJkmzCeuNS>D+Rj7!l!b)^TW<-5#HdQk}-ecG9IWi_z?r%5oTj;5`fqiXMcSTXk>0y$aaDfYxc0t4=>VNJeOt=mIT9&;RGlojmbOX?~;TJwI7AfM@pWSf<wH>V0H!l{mW>$RIqb`uXYs8#4|(R4m0e=s=+c0;-b6%BeOP~oGl=~D*o(Ik7qDrG=_Sj%pQ98sP*8{8!2USX?YaG2+!Z|P|!-==N#P*U8pmGI#Sg;mJBr4TA7sNE!KQoqg?1P^etR2?PQ9$k0xGs+lq`9O$9jxYMJVuVzEi@2gj&nvZD1B2wgr1D`MqV%9F*UQ<1dN)tlHn>{NVSxVG9m)(#a!ffl9XJf!nd-0}h?Cc?7!DJmuKQP%dw-n2ohvSUuP2&$HGPUBxcZ$!aIV2IW-Sd*rZi`z+>EuX#BK?!0_JrpG@DFuf~Krnq8Do+xGWJLdTy+f#;C}4R<ucTBRu;R#fNe;9+$982rU{Z2s-L125@1+NCxvTKWl)cdvnZd?}wLU$I%G>%|#M4O!Qc`5n?^d=<C0%MQP|-_y%9L<*j23-3^!TZvYxTAuWC3!yB1Lv0*)`1BSA7PuzB1zLrs@7X*;+YioCziT#`tRL>?2Ib^+@mdS3y?wAA3l3EC;ZtZ<z~ccQL>rPZ>wW=U;T6I>2HSD@ZZ-Mc{i7hCi2;H1!)lzc@z<z`JH9+pa;3wqzSb>`A+H66v-%F`v=0p7K~Yn^C5p>(JEn^V!98;iTXh?FKHnhQV@&ibWUjUMh+J62B;Ln+}_AaN|AJ352VQrsPszkup<~s2pMf9TCpk2M-%&fD)!V=bM1N<j5L0sjwD6jp}R&A0<FF|CMo&9=#{5GTQFxYj1PUP}cnRTsPq2XIRZ1ptcfwJn05Y&B{VzRf<3+a^z+n);yu3%Te-?4MBG)s(SsLH!#!@myC26#(`hRAY;-!P}+ILENByEy2)tX%1U~fkdM6=BE~7lTArZHE<-Z2K2U)jUpL*4OqY%&8eT#7!cYm&=@Sh569w=@v5ry9FaR8}?b2r;R4!X7AO(&*rM^HR=GuR%B$$I6hBTv)f*Q4K`>zdv(>J9YzBBCzGJSVb46<9D+wrtF&j+2>P!JMseKvl~rci)o-4PuP0z!(j%Ec*vse2}7hB7f{KZ{ijW)G!#>7+dB7e0wins2+3^9o$5l7{ivcV#Sm-K=XRu==?^uln!R+{#lp4!@AP-c{!_bAPjv>aW2d5^l{$R=qJmRYNt&gWd6Jh9(>8PMCKjriBHCt$$y!7F-2}R*-Wk*AsOcw;HwMyK&cfaUVi8awlR50a8wzg8Skc6v3eXX6WOBfCS4S$fZxggzTB=>8uunZCrx~xoPmZ#2_^M3zQ@v56_-gY+!Y~6zwZr>fW+U<N<eqs;j*K?@FSFf1xFFh*8+>9(%&*JP(A)zJt@~DV;)-DF`S!BVV~c|87syEmfh3fQgs9IdEZ6LbtEXFyXfxuppYDFsx%!DW&qLlhmqrOA-k5h|i9^z<ej36JnQyxVm0pZwR;rWbX7u2E8fvj)b-+={r}2D)u}3`{#t13U%Vf)VoS8xMOsey$@vLaN{a_VcnZMPSLy34A!T?gHQ2<hL|wEKLYM4s>qg%YT2KnB%hY+_1|b6#8DRWk85-{dHpKpSJtW?(@`z|J<Jg#X$OHUAhisMDK7&=ymAneMd%_5Z{W75W_eC2RVkJ}dgBodTj=0k09HP)Tk#c;sdYco_sZU9OdTfN!)V29;5w5NJW#r73ZND^x-iRg7NNq<4|=I&$%J=3cfEDR!d9NsJ8D8YD875GipE0ZLll8qw`n5j;J0&)LCTY#x>)G&fw(Yta5PGB4IbsO(}^zqIerIp0*B$TbtO(+i$n8AYeS^W2qEpQny-VK+1`aPZgqbyl(5&*o&)x4Nr-eKWK!X9Rg`_3W542=48|N)#`M!G3|D7aB5}){MetH9x^@fD|J2wiUo}z>XB#6EzRd7RCSSW@DCSjzkAXZfLpT`&MtVfi2?vVO0b-Xd{(pkJSnH!XQLGLrwpzT}d4>ZrmH_@|4!F>4@n<9uR$!vchVv3UqmX|NZE(=}&sC4RyJGAduK&hcrwU%lZMXolKs!);2bR|$#BEp!{}Chz@M@Sz{P;d|*ogK(ZS4t{8*aIV&koPOGC+LD87{nRcHMBGDXYBPDyP&+5AP}oZ~T@Xz5W#Tiz@{yF?v+i7ehU1uaIt_WGFs2WO&WU#{+j#*kQ-4DX<Z7ARF@1!8y3g{YqVU%^bV4o0%2XR*l9u#6IXoghurQ>5@L3C$0Za&urj}(?b@J9AN?m7@13;C!Vy7N3iLjJZx-ou8Nr#mSQzt{Q(6ZzxHe<&8vmRf^-L|nKGNSJK+%^(hn-jn0=WK3moNdRc}WEIK(YdO%&$a8^#rp*R5Mje?+rpmQAvHg<bEohR82A<X78m%mU>gWnfZXLJ$Ei@?`c#e?>ih$>O(^qlIEtD!UG9c*-6gUQG(r)seO;R<&LyWA1zAUGRZVTW{Wwmz>H6K>vluZNmCyH&A2Kc2Tk$TguZ+I$l!c+vWP!I$}&nFn`g?oQd}_oQ8`?T!b#Cn+0jy3?Su)76V>&uWe4SM36W0dtJ7M-N5NB@y`5+r=>{4<G*KmIKKk6kuDB4fon(&Esw6+Y?N>7pLT`oc!|fH?Q7y=c*MMtKriX5Sro(}7hlT&lV+d%x2!q?98z-}Ao|`{gNlnOnhV@)VWsrat&%a-O6EiP)BPz&Iw6A&?h!7z84=M01uWBzj>m0rhFBPasLyZ5s_c5aQbp<1db7iv*$JXol+Va&89m;5BtJEbQqPzNNs6k8jC1%rckjb4;t0P}js@itbCHu%T%1vu;9!eaXG|T`B)e|JliPOPGm{F)b27G8*=E?JBsTpzVK8XdYAzB&emL9QeOEZ;6KLJh7Em->Ol`!izP1r6*K~h!L;zZ6-ycxffp^_i)A`sITDM4;xK~%zcH}TnFSq=o+7Ansl|NXkle79lw35MG^5Kj~KB8_2+N%^lr?2tn8|WqYi3!>kGCXyi(>&91MdG@gDW?g-UcF3O>3Uk9CgsDN8;=OP3itEH<&B$NKDJUTFV0sxk;N;LU!<IS^?}=|zR~A+kh3MHW`~KRA>Zo73;2vJ%`VcuHE-!c^<a(GT3YnAL}#7SlZcrJBUT}UpC1fC*rzvug6UGC3)y&Bv|~!191-5IoMEaoN?D5`#9*#jf?EzQ151I1{xlOYOJy~ul`B!1QI1GcGaLBYgePI)ftEq947MJuVFwZBT}s~M7TOE)NpXv)a8w7}ZsEEWIUGPHXn9;1-SKWT((M3n&qS2%gAGV+sF7*S`B2@_srDF+#mCx*?5<?Z2ih5HGYP-#(Wy;$uC2)K2P|-+<$n!>;q<KB^DeFVhK5hzYslK7%(phh#2q~xgQljMIXcDVJXxk>om{I&Wam~>O$^V4idu6OL+u_JO<<<8zqWJXhS-8HtCfSE--1IBTgJ0JNwAp8cOg3l8(q*MA-QuUVzIMgkJ^(*hr)X>Y>X|nUiJs7p_MR=uFkKKvd^-G=9sT#cTFKPi%p}fOzQXZ?ex#3YVOgNGTnn26eQ3cdP6ziA!$VV1cacC1xqTts2*9a^Nxb-Y8IfdSN$SCs);}Q7@g0HtM(fbbA$7E0+k4rOfeIiyfq0`mraz6DhZ_KEsC$mfMfEC=2ZMJdicG_mF81(p3|i1Th6!~J8bDM(B&f!DzS57yEy9)+Q$IhG6M1gsc?(5MArG-Aq*o>@n3l$RD6CZepX@vUy@m#l1}b4)9Lins5H`zl$-rb*H{1~T+~>!Oi<CsC_8|BPK2=wH^B95S|Kpi+OPDW;U$@pO9{!17|}<--b3xvAj2-<UPN9KsFXh{zY7cj#sp2sVK4P?+exL~ogrn^8kitym)c@ABq&TxiZSCf!Ds(7Q8#)d;7Qn1ia?W5?_#n#4~4i&avx|Kqd6EUa#wQ}pqv1r3AIN~CjiUz+q)GH1kl~0;|XQ^7}86W$1rkI!KUY&)Z3e_BHZR|p+Q|_PUjKzJUGYt%}cVyCU~gFFho43Wsjcv)i6_|A8kuD2rfTRDqJnwqYR9!oNe4|8N&^^j>Xl`1!l+0b$Q!1I<%GibF&X`f!9F+t|yM)fo)a8l~_G3SHWw!U$BUbyMfk{lb(!z_AvAm;3>5<O|5U*z1dw}UeW-tNlcZ6SMXRIh6P_ezqYFWPui6o_pL5~UnH(2AO@w0pcuY+TTO>hI508IlzQv+Ep~(V;pZ2tW;z(o%ulGtEahX+xzyu?ugZt!az!R)E63uuUlSYNK%14`038N_zwX&2TPc$to~2$jlhB$U8=Ws*yICaaAfY@ZN7ioF-g^P=_q(x)HYUi=ff|H!UXZ#heo|xT4|Zd93@xVEp!k@|CQ4salwRj4x4ecHw?;7o<Rur&{>;=h{8_#k5ObzfJDe0cCV@a<NKV#+flV_>ASv$ijk5K#feBzNK15bg(cpmmXDd8CKFCZl#$>*6G8y(5qTHaNqtAB&d2PDh<U#!F0y@`tpe8OT<l2=jW3NuX!tg=oDH6?ze8!c>I;AmgF9=PN?{(4@guI?}W^TjXC)IrMKb<I)h54c(jYxPVeAOaMQ>0><S?_4yt}W2KMKROD)B%lEUkSO*^8@JOcl%E=&IBuH^J-M<@Q%b}*O3eMYBl21)^;T`Z_ZjK-N8ME^6P<UIQ|nR-OJ*{?a<)-2mVa{G0~RU1xn~l(X<POQZN*V>`2g#KC@w_e9R5lnqaU1GSvU_rA7r?<|v;q>!Q=_kQa)d_nBz0Wy?|zSEIX_WQ=nu;@oiS)3SROYwT3W?^e-^$$96e%5*bX86ASETP-Ry{0A>qjzsY9uLnB}89yGWJcfodn@B5S1CBw%In-d<{K-fnlJK|Da@sj``Tbht2pX;N9V<?omR`pMtj3`FrN&2nH(B0d<p>16c;Oq1&@M>J=1yf4!L0#wWY%1XC-{W>w*wleL{+rYKoSAX(CkkjRR#=aPim1y5KHJvd2f;UIYMu^NIo`cTm(KyC4VDkMNTrk|LLNw`69QQ9$(~W7p;XubG&?(oYKWO;T9uBR4opT(EgQ~(<@mCc6+AMlUuYnU4+v`NV|#zhbkIbB4rh~yWXZ*h|zb3iV9`xL_&ug1nXX%%zNn6TaTokC<|p9xy}>Cwos%D#>5qBJ>E;k^k-)Bujeg&BgroZ>E*K?gz;U)tU{idN+Wwz$_Qs>M<oduuoq(kXe%OSQ><m3yp@3AWrqS)7{w~(B1gMel<|{Fijs&?61HpT@ITfj@F#1uv11_l6uCliY|T%x)XN^ix<HcI<+&X-&C-$`iUqoiHlO!e1gHW4f?^C3{&2Iaug;kl9%A5X=BBw_0%pj-<<ohOufby_F%x)R_I#Q~UkFk$tAbO3t@}$RRv@_EIwsYoG$DE>r8FZ(d~}G?OpXfUh&wor0#Nk3{~fsr<veAy4+0y@_nGX&gPaa$<wI$Z8w{?)dw2-jq^p&AlHv*6SvrbHj{v`s93awv=LDk8#uFlhW#=X3db3&!AAXV*8BrJW^g4%&w}l$1QRMbYLWG3C;S}Esp91lr&q2F%5a4+5uGR5O=ClS2v^CkdIFUV|$-{#v2worEbsE=Guu-`hD%!8gT^Uv;uhKbf16Ax{g86DE@XvK&YJT_EYJn51FVGwwmql;6;tXz?O{Gd!p*llm-68ta3lYI9qvHK$J9`>N@ZSP>Tg_~<mO&+x?PnVQQsRa)by`>7T@(Ec^?gSN9tVfVLDRZ<W1smd{SusqA}CRv!rdTfgrWwym}?GrF!*aRS4wE@pr&8d?q!5(2p##X69jF~pGffAxNqesye2-TQ@;b)PD!IDtD$_<`Kbzz4OtzAlz-@nQ>2mNx=d6>Wp*bh)xEY)sDIV?<h9P})nW)mulHdOvDlm$du(SjVS4r&KW6$SdQ_Yc=p}AtBCnt*8`Q42I5utUV!g^TkX~%g62-uVZ-L*PP$kh`kw(;jdSuo|Ud8M{kb>EptOBf6+nPE&x=xC0nkQ++XYyMan1+9<#yQ>u;Mk(I;T@BI`Z`vy`5rnI#%?+|D0BF23*T!Z_^!;ppn?L(Sz8!UN2nOUiA67)_ttN1a)QydImkc2G_-w4mAX94Twkm!O--CtzT#eN_JXCHF5nH;98yphn#g{a2l;Xe-`q1WC>l5{Qqa%_Q}Rb5D<<3`E5}UHT#EBLrRZyJ>y~jo=xorCGIAZ7D7jiq^PWgF;p4-^VY&Yq=Mz1t@nBb_5+f1zem$R)l2jAUO(e>!=q$-G3Q?OT4|s8s-T%BXlY8;*d3Zx*^R;Bni8w{l{q;N@$sN;N|G*zPu6tN&4p8^hztC#4LwOQL#Bhhulm_oNCbbQW*A^}J4`5B0Z#h=XfITO-xwUglwUaI~hTSo7xnOccRHAKA7F~O~TB*X5fX51>hp~Lhu*hz%7WWH~_D{9O1g=Vz%#y_I4tEeHu=sW33zAxnRJN-YK8kt(wY@^6Vs}BpET7+s=(t{O26MT2s>JBl_?UMS^Yf0m3*x?WfJ3}7XOtYXAKf$@t8Dq2iktX#*5v`10>6EYp`|J++hDneYXlBSxXm0OYm6}~u+yex(ZkY%<{jk@GMeHz3#~=X*NW^@FXZfAs(FdIk<Z>(?||SQx3HLT+BWj!h(E}~Mn<K`>S@%SG_w&=9Sxb2h`kw7(;pOGRGsRlp||bQl*Kpz;%#zJps{$D<KY{+0=)6irsgY(Zm~=CaFga|f@&h0Sv<G~+#nfYka-AKmnMh7O1Uzv*^o6nj~T4vIHa1mT%&Z^zUf>@X6%bI!(@wDb1k*3$<DsdbCoaq-`+Hb)w*{w4<%w^x9d;LyE3Q`Mm|X;WJaC^4&7BsPP9gQqnKf^VW==!6k5=C3Xd>1twsRTZn$fDJ=T8;<qYe04Q~$GUm*ZwRL3isztz~DD1eUS{eqx4j!q&Vn>-UmTA?k@@yseJS{%R;pyUrMHA-tooo%6=Ob;ENtws`SYQH+zjS~o-$A)s+9LzI}Ol`VVRa=g=MNwNVH!`+Or7^bO_-{t2=ffPN1BrDc=?{*UL9o{Mc>uL?^fKXzv=@&sN(xFweO5**lfBSPoH-1W-kYrso<m_|FE#k<gP89FIs;_-zR!KBJI}g1;YP967MzQFxiTBZ`ybEexEd~9?e4g5sM(ikE1Gt20TDs^nvYjHa50Le7@(^A20HB#viBL4pSd6|(ngE^Rr$u>PCyEwd6_rwaiCJ$g4-0AuoaaqYVp>mLyHO#1$h4Z_Mea;=gW^AgF;fj_%i2obyx%?gU)m{R*NLo>O()09h=WlJ)DVbn!|02IkUNdZYa#INlZ_dINEZ0B=yu)i6XgN<*io_R(4ZdG%&004~_Ed*j+YB$)Xl$wSZ5^fynfx8U$90(Nwg@(r!~}brTRs0$&ajO+?uNccv+>DKVj_QGLnUY}6|~Z=13H5L&OfR?95JHNj9omD_B98}8z+VtsLuF4ybmdngHxb516Z1-GdjKh6TBNaJg4;2lIYB|^98dUazexH?0fk=0MJthBySh#rVwCe4Qj-yMO~SD<Wr1%1v)PU4a(<E)@kvV*?_z~sp!TmX?+)xP!6Km(}HM+UrdTn9EsQQD|n3V(74r^o3Y&vV_Ocw$;Wp&cx+oOD`Ed`E~Lp9NiJwBk@8MzjH+cKndl;fl#a_zqjU``>th0#VCueJ7ixwtia3z_2vLE482J<ws`F@IA$ICH#oI*BRy|#jtQ?Hrckkssh36ME1qc%DmfNx5tuE=R!Y0TGG|+4734{YZrVinO=sbQ6{!gJ)k<$ZDeaX*+M#iVH!|z#$rvM>q5*^t{f09oq8m+PeELVaLcWq2-3gc=<fM|a$yH!(TrAvZc*66@S0LM7_1A1q0}hL(M^nRE-<7q-N1NTvK5x<8Bv`Q)EM#BB79jGm}`4=g>|X_1wil(eSJ2v)gJ4V`YPbi;W?B_T5gGXiias1E%ZS?gIk&r1yt%CVNq&zy9%v@Iz|FJ<~PYpa+C^SgXmL0^;v#jFb+i?Z5(=UCVwjlhpxQHLdInFUMW0In{~BpJDL9e{Qoxd6e;5%5E(!heh<#<sLH~h6mZ!7RZXg+zI{I0pXP3KwKq^lWvwXk*2;V9LPh0TI?&C}L6(ZPxdQjumJO6mk6*7=NP@$qoN8`da=i)K(+7iC%Aj$)_S04zrm8yCoP}aL56@fmHAvNG1w0kTDTgT@aNstomHM!k)n`ejpv3Ch`$$OxgwdR^S&D48J+L#U{!8J*iR(wJLhhv928&By8>S=H+gqZfyl@NXL*Nf;_^JSvDtO?6*<eAU*F>kwB4+^19R;N(54?QR?fV?mtkF>pZ`m}+Bt!87(8C~2iJ$24bruA{IFtS*J&``lo?0UT8fW**(;Rrh0TR$D506u*DLWgEQf>%5^CfX((RWwPgmlVSpsS%3%Zm1gn-Qc5&&s{FX{(+4by2)a{Z_a2E|R*Nxy$K@&KmpS;dY`>OGJw0D`wAk&+v4&gv1m@cSt1s;Rm&hQW(^!hJuJfpgMsDevTU~*_-K#kva(pPB-CS-KfM|LF~Q$>E0L`q!{a`&yl<J!G*qfQR->NMpfmEIa|`9&FqL@z!pl!a{^wT<X!vR3%lp$!L5HBXPX+}NUTlTflQx7cN}bh^2A!a3UyFUHO!KTa%7qSlwu@7XVh(J&}SP13RDIN{YlNcWo*l3jkONmiSgp6Ft<=&V=6g<Nge<Xt@Bj6kjqE>Y%mXkWdCv}YUU>6L&kSPI8FR1B8#P2LV_$#U(fb8svbmHmQgNbH}L!KSx}Q@Hg{$S{4`2hyRQ%c!|V6(yfw^XMmN5QihNq~X$lQT5qR@EPQxzK3wbQxZ1FdX6dra00w^RUUKeylC2Qo_^;J>dA_Wle-EB*^J|sEkE%qx<i;<k9JC?inf%MB(!Q${02>=;+Y>{k7q`%FG3Z;w{3|HsNX{tPBdbHv#&4BnZ?`69n$(xRhOU`CbG43^IJ5oM=?$4P8MGK!F=keSB&gX(5O&jV(0?fXpk6I)?svuEdmDY?L{D2ZbNq21#<Vt9ugcH_a0LQOM48xkX+>V^+McRz(`e;+wglS8IW+%@EMGN%acrC1*#pYqJ|B6T<kLrYu^9fNxb}=04-BqT&J^ZFrl2p{xV1Ad51+Gvk`;1N>*8&8KW%_RiaSj+DVv_!|kRs+op^gjXAu$%8G%8aIG@D27c0iC2@(YS9@MyFXDYXNA3uNGj*ucm$1RDGt36-YR9K!*q(Zh@~Rx%_2FmtzKaRm}5$^p_>x<k=l<x6phqCmW=|5pTSPH~oiT5|&B8XG^~42DR<C5xX(3!pIG+(FTQtT5=4fIuy0pC7Gd{<OT+jDnR*|8p1pvm9dg#<*|vtruQ1Ks4a1+fpcqjv|K&uW`!o<H#i{Z&N_<S*bBC+S@Pn`vo$bB_gT_7cfutFJvR%!0jb9st>fvA{I_0+#G#9!0FRo4^623n=ouPwo4fDF^g!B82tFGauyS}{x<fMJ{U<Nbul_qQm@JeLqK&983vT_H=B6XEG6U69eG3m@?`veNe&mQX5cf{6+zD+EK+>BBZG!1_nT4yD-GwI<eXr(1v(3Hr5l2(HTy36nts4Rfxas1;7!)#R@fbev@+0kxEeWrKJoq(f9;++T-ywPwzAxs0DZxV<><DwLgZP=1I9v_yj#z-asD)`P8+gMY-;m1Aws<x_Krd&T2%ng1P07G6PX{#wz&Kyf4!Ng!e3N)75mKurD5QF9%aPjQHsO;Av^sZIn|^t)rM(@v~9zpvYSa6E^?JzfEsuk_BTI@kJDud%MYh^K_0|Fa<p6kf_k15v8P7@@BtoCy%9xinT;t1!-X6@HFh!mA$_NWE#cF%!)qkJ;x$#8NVhv7Z!_8V1l-TT3bUj{SW)wXpP}Mm5yvIb8DP9>F}|ws=?E^PR`!ASo)pD|6~UaH?F8078Dn2MYvIXN9KXVNb4Y$Sm&F&3$e4&4en^lD+|%sroz9J~<T)=AG9u|bOzQJ>GJGHduX(s5$#=e_l<S-r_cK|?GNPu$9XyKVOXi%H-RPs<QWmdL3J!w3Z*73~7S@)U=wfXInr?1Gia$*<!jX+5fOfp?-Qk>wJyHlaovosGdhiU*sO@sEf~TYcAl~{R!cnOTMA4M2y_NCMv-R&y*XbccR=mD(qOllIXs+~lwhv`Jn!2%nc(zrtmH1^QEYa9w3sXg2*KS^5?go;&K0hK+Zg)CQ50fOt%N>nUTbDJ&sQEZWF6y9}y~S9$gc@QZ2fAEyN09O(3NV`Pm{qIuaQ_+m{0?bX-|&jcxX&T~=`+g4B}YcKYd*kKt~XRv>8X@eZT*{J4|RRUF*zfr-l&}_P^s@x0+74Aw%%bVEm-3dbG_a0vfvsqVHDbI-8Q?W4EJLYZ*x**3I){gJpy+laaE)apuSY;DQJ1Po@^-sc*#GF*7!lsApughM00(GFBh{RRtbV;1Ut!qx`>LnJ4)sBt?5H{c=KwpC@)OReg3#Ha2mNZ!b=0GZNFVVnf(1`<WSjorw9$b8?5L_td1>e$?Z;GNi?($@Z`;?6N3?2qS&y>=bGUJwfF(@M3C`6c;}x}b6DZHo6@&f*<|4qb*u=^SncuqCUT<4Lz{<ytdYBnHIg>F>P1eb*KxyQ67>hTZ9IK@JE<VqNym4XUH;&)!*Eo=LaO@je-?@_{l%Q};d13HJaX>-J<;e(wP^$K-$2saUE@VLxjMo&IV>)?pb>C+&I;SGxkeY>jXzE<_Z$!VGvdZ6Zp1wC_yqM`1Ixp&Gteaf&_8g22+5kI5DBx{l(CNkGA&MYJ5<~XUnF+Q1(Q)!hRgU&lhlG`B;$+b!DMR{*3~y-nwRSqfd)b{SD`hn-a?5gKkH?#J7%j%&8N{qs@=6^f^DAwgkuUg{sSKOTUL{{i#{&w&*y_r%1~(iRz6IPM1ET&g%j*UPKeC)71C+e$w~I<hI2iYsaj^qjCpnD^Zv8M=ULxCi7<HIbcQh-m&w1BSt?vKiG9L+10?Me)dh~~lsuSA;=KSPjm?3cTgb_?{kGDJ;+@;|9aIsAh7?7BqK$Ok04JclKH7}ZJ!hg7FPmb!!z7I<QMLU4$<0+CKnk~UVt8lQV)AQ6zDr<%558dhe>3P?&cA!$;{=NZrbb)?o&Iy<v|`7utAc+U2}cTl5f34tC;5xa8x>EBa;)kimQE%ZhYms$tyhS+=1D-C`zIB~#e2HbYkXiFxI)_)Bh-M4A@b;ea{S9EYb&NB>Ki$<_lEkNuou~U;iw}aUFRLZ6bfWLV}vk;ww1-`in^3mY|un_#Eg)omz8iEsy{z(&*u(=<!`#$R<EZ6`n=H&AnWu=V+WO|hZJ+2OLZf~u@R{~_8fg~HUsrHZ__$n(G_o}7$|oj5?7GbcdKSdui<AQY(Vsva~HI{KZXg7S2|~193|&xD23Rzy?6jcZr#gT8y2mv`XgujLzU5}Jyw*aDd4JJLaPNtnq>Nv|Iz)(=OeErftNV5QEnuqLLV>$*wwx{AwqjG@3TvjMDR0;a2>K1X>f$VX9MSBpQ{oWmDmTz|D)v$*&bhhTeRo&`EKOqJ$nHVUA!Ch9%!ocMD9Wc2EecGW`gh2VWaks_g87#M<InLKL}xX012(Pv>|OOe{nVxg(D?qoFICvjAGzD6c06>3icK!kKB&fg>ArQKpAl;l&gZ^|G!H-M9M@SAm~F(FwtP%!}yNrH(MX^Gr_*E5X`y@Xn!rZ0A>+1Cz>Z-8iep<F7;U>Mb-{9wH|5y_>V&5V#n1p?u3_l-!q4RVoH*ViN!H1gKsjqt|G4wj|3+Zuwprf6&th}Wuyzp8KZ|q3Vu2SxLdCI^n>qm+f{BJut}B(Bwu`I2Z@r5qTPKtow_QK6|E_qIxRiNqfM&Pz-{+BUmE5rfNva|VrubMJS2DX{g3af&u|SRiliBWnuItSnud)Tm>yJK=?A_b6N-i3C14$BtK`_jtU|8fd?H{qKQ|k17TTr%KqFx<C1A^{r|M!crkWLIaJWja1AjA@SfYZFIu|fC(Y%u{`d}wr*!yOLR7<SLUDdtlR`(=$?QAiDC(6yT_ut<`7;f=yJ9sDPfl`?F^^DQ1QdUg^vd%M#!Y4MN9$<OVjKsD?bwLz>`D?*Da)8=#sI@unY$0`5WnB)28XwO^V9V~lR^-M5QlZhLEvEtFtve8R0lo^y{T1`wwA8QJu*ZuQFbpJ<5L9T}8XT?xC!*)r(0H@v^9;hs;liY?8jjDiVQ>3CQ8WP>8U9StR)SOs^a7`MimE8sRjrnrl})-5UEhI}t$e+7K6U37{#0Ag>bq116}@1ZH6lwXtd=hSR~Q?CsMFR&hZJtsiiU;9*$7ml?0rL=lh8`sP-ORy@=|*cQ#R9_S-R`m=mIWekWzm)Y_8C7HA`0yH={v=6zfvjhM<OOP*k%INwyx=1f(i#t)IaENDE)?Q|cGcVky&e_$OnjgRb0``7fKo{M8q^_-UG~)8nL7#!4vH98lw4a22nDf@keD*8J_xVEd!9LE>4LU`xApyR?d(^<)6^`mG=w%-XxMP7o*V`TEXz!HEi76-Dl6kN9S#M!_j*CM{_NhocxcS`Tb~H^kQW1et-^D)oO`qutqnYy&iksAp6FkZKP~+y!4~csczi1!12|uCd<TmluH?@h5e66-gp#74IoinJxTNC0-c5NbFILy7(fj<^Wk;r4VEd{AV(abMnw^;}Epr=x9@h@pWs#5ntYSLc8^+*G*&FROdoOF_?r#vWiZdTBAVS4GrnpgZb(vKZ5W?okQoXwEqYyfSXMT`iIzbtUI@yLx6xD1o(qzgr8x%AyqFBAXMhzN&tnuNI#ep;&jCTk4eE<EVS#s%IKRioJ<f2M~h!A;H{zvLs&!m1m}fKVeGi*2}ZO@urzd|F!Nrixk`6T`dld%OH$2PZuonDfr5816`&Zh&<+}|D;qf-l%J{+iLbueR3SRs66B8<5c?e+Ac8Fpt0&;Tsm=N1O&W^^Ug_Wwf@ctYQW$5o!b&=~+n!^qMe-g@ji*30$y~1PfT>utlf<Gd$8A#Ct1fTL7J39ww%GzsiS7UYaSHEI2JMX!MnhEKCK{n0q)Sh*np4%dR@-hir@k^cd`F=g757Un+%JP+$Y$<GSdJpjX{qGrCC7!@&Q>+YS<YyH@)D|@M=_&2-c=u3_fS_7;w7|=1dk(zH$^y~UTgohCFHe?T)$mYq!&WRq%O_~r~Sq{;E*~pQ|j3n>|I(9VbJ0E?j$;Q(W|pLPLYW^Bm_|NzIPgDJN`dCE1moVv$w9(PU(i4dYn4H@NeF}n^tK>X@aTcAMZ&@J+Dz^V$wZ%7}zl_)LEHL$+yg-HR?armOzscPTH?vn0jyHA{e#F>sEG@MHwAsaB(6QL4p$bEH&n`WJO>6?~c)%s0NNPyv7;Go}pB9a2%tbaZJU`IFo=JOv;yKPe)g&VnDQi;n3d8;NQ~gf7?tOi<|GL*E#O|SCrMt7j~;*vzJe2FZtM?IUBLc9=?CQ=hQx&KItxmQhn1WrQ+A>92|fSuL2s>eDh+e4%CeUQ0OZI%$OHB+;zhb!vi}?jr~pPbvpF5nW+}CG`uHO<06Vgg(P#3iWm;yGQz9CQ5ji#bKFk}Jgjlu_=5P7U?4(Cg`oOcUrxL#tCe5;wcy^y{u~KA**eZ8pQnlRLrj|nM<)&Bkd7s9D1KTbVve}&5slkiIpF-6T*7BV1?XWFFEzw>n^QJG@yb%G*jnimW2Rj|FcBPy+OeoB2ch>0*1q0(3m5>{lQo+@o!fCY*=WE=?1XkT^LMXeBoSMJUs-rGYcF2WAo)kWLM?%ypF-UogVQdf5R1iU-w_a!QQC2B@uQFuTmyS!*7dY<$*Cw>ZZ<vv7u2i~^7+Us-5K+!#yhke-k&+Oq0<9Z89A!5id*~I@_<l9q)mgA@`-}43B21K5n+zdlmlsbCpHF}AX`-^ddnVv;gBbR5<3`ue<;;K`$u~jYJO_w$^CXAC-4IxH)G2vYJN{b1R2xi???z%W}je_y0fddWfe%}WOL~k5#qXuq~6RA;3VCp%(ri?ew9@!V+T9E%X&w7p~oyv(8*40ElZ+I<w|R9mnq0ZA;!-xgEygE5q^srOOv2RJZFeG_wvpg524C`$o7wXh}H2`HRaXOk0}-vaW6>UCXz6;8=SO)P+YJ&_rl`X>RrPQMka(+PXiai*tsF@h1R6AaK@2I@34YlY+;P}-2)L!B1Y3oK#ll#)ca{Hw~#%Lt#tA3UgoZ(yz`<3XqlH1rIX^%c*FL1?nx|>v2RyZ{_*-ra{wh2R7HAoNR0Gq@5;<ne3B^%exLf)ES;~;R3>nlhBHQ)s$>O_wu}k8{-ub;xP8^TMC@+8brVHjD4V!j-*qcfi2@4dZKwD*O6cfP(*8XDx74T8gC^>S*5b~P%7;>^PeBHBgPUL!CRD0HnVaI#>KOKlN4qZ>oL}g_)x^jzND}*bayGexv2NBi>Tsi)XDx%)bIPgfY;sh*#z?E@O+O6A1CjfDxaMU@Q6PxliMHGy$fp9)_}$WLgSWK!d4luiT$G<3T(|r<=CX!*pWz>Su^3|hkvQ6vYGZ$>oYE+M)%VaySF!6%t;wntC!U%#-qp}_<K&C^YVYB-Sa*fU*_1*++{y-ap|;62CG(o|7;9Gq!Z9d1jwLua2d$mLc*Q?u{azq*OyD#)v>w$_t4u_cAtn2}Y*&1tAM3j7>~oGGw%Q8LgtYl$!S-R;H$a}a`8D+4Sk{5^Wf9WgKhu?BI7h+84v(759|e;QsK0tJM0!hHw4Q@{fwW~t>Eu+~f!9~#H~AHzk7+|GPcJs-oK2r3<7fGQeqg)a8|r++{sV>Bze2Az7xNBy5YaK9!a=_~N2TVg*pIr4xIekf<tW<Asn0k#$wON2?&?na_lZIGJa(xC>YVGf7HtZHLG2Su?eS#Ge|ALb`P<aG-kywHaIFbbqRGWZJ9v4lppb-?mfkXGLKIt2wHcPe2QOae5renvz345>qIC7=_P|jg4g<|M<m--ihJLRxx1=;2P9&F0w9RY&g?Hl}9|j*cceAr#d&fqS%2s|sc!1z~v{qZOj3^ZzHs#R3zZYqu`(iDp<jhNk(jf6tw9_qzXBIc*qg4l$>Y71L@P>1OA7D*ePbE-=ri?3Ei?($-&wcId`eLgfL9M#o!=$Wfu2JD&mJD(@UbGOuI!OSe)B#iBRMiZ^jzO!P7tJfLR?)p%>^C~oRkobD?4#BtHbeN-Q0uKZ!Bx4%LMt+kt?#2p2cgA9J6FfmCi{G4y*eEK>MerR5<T&kL7^=aU1%6kP_;H?%|{g5m*rmhTm?3Hz^W)s&@ys@Q=1miAm}2wh*FLt-e@MpPSNw+2rDN^z#)KHwp*dc8XJ{a&?l6mbglQ?QPO}B(T=HVQirU9VEA18VbP##RIi`M(yRu}1VTTt)>8UYwpc}LUJ}pOK$C%R3K4Ke5s@%-mm~wtQOUqeIA-a&WwDX7iBgA2wAw)D=@;zh7$W`-oA&>bhWwab^9Uq#D|S?M^+*u9T47kO#{y_mIt?_rw;QS!S{{4nIg~-rz5W5!HXStd66o~VU<waxW;Qz1KszbgEcuFitPM%3qpOXbqES0&v}|$4zm^g!i2FKMOGfwC89P;_j7n3G;`<;I;;W^~i3!XATh;qCk1|e8R3Dj8U4kL!1KFB&avNOmHmcgs4f2L#00;j=Y_5loG+`|Lp@$a3&XH_)mb_K7Lj9?e;=0Hag78rQM;emtO^;V<z1B1gSZZ!?`b7wxr1Sw4Jxv3_$KPjEP!-OGznk(8O@(SmCQY<~M~T0N!*c}f9N>1)(ZK4D08i>j_-N5HRW$Y?7`I1n{r2}d$Wg@LaZc+Rwgk9b!1lul%m};J$pmTwm=SZ%`z>tZ7pQ!tPUi@6fKP=T_fqZd#Jv{QZ;-(>nC>8HOtmDOE_W<4C5JK^*LW}Fr6K`-5Z)@zot|nK!1_hSkguHjZDOt_@qokWHwG7SRpUGo{wr^cGLn9PIiDJ|se*F`i*or)bAkwPv{YLiHi6{!UK)Lx(0qz%$5y-Ak_D}p6?kAqtY+48@&uLjk}g`uWO<+*ENmu-bdCZjI5Z*45d;X&QY~9~6_<guCR~eLw*MP?4$eN)_oH3hYpodRrv-RREOGTgx%#vv3}(>lX|RS?lbS($`IWJma-=!h<FtACAKI$)uniNY;Na^83)5_0oBkJy5WnMVyz`@oWwKq^5u6K)uRMPd$6BYa6XIh44$^-ibWH~f=Ce<`%X~K&Z1lU4!IXr=7ZTq-H~J%9|G3MG9XWZP1xVsG^^~iSF#6`EUnp7=z{`>XTT^H;);~O;I;>14ip0#{%0*_;{G_<e5=X6CMI;-=8B@-^`qIDfhrv7XLhp%{WAhw|l>BUK%m+E}G-ae>E`kaS_<CezB{}JXSZP^WT7|4)jl~<o2gmHN-s%mw$9dDzFni$ukF#uIeSGf8VQYXgB-Ogl7f%~z5ep-LyN`L=rH3O&jKuj@x6c2!SMfap?+5*(1R}A)SKT&59*+6E3N8xMLSf>`{b_oI3R!A>fGHvA85qC#e1Oaa?&+oye@TWWzCeC$YUwcsEpfAc8T;2Wafcseo#l&zgd9+>4aOYt9jwv@C)VA4WHn;mc5}pjY_qF#A)nN=otCuCuI=+qdwMD4a4{F>Kt6i3Y?kq)?f6f4c}uu2mBzbF)I*Hy8B(YzP`WOzsLf6Na<*P4$O-LTFKREsgh&e!DMpWdNs4+d0%q*zD}{pLU*N%`t!m=7<STT;mok7!&Kc0)(IF*v1yX$qUs~(7awJBhb)s~;yGYrwfS(ien@n{Oz_b$_2O?;ETSX!#!vJoO=2EG8>7M^%DIgTd5=jBCSo&dR0X-<Qr#GO}>d&YzyiyKZm<~d@=SFvdp*BPFEdK1*P3C!JOeS5E233sPs+&2EJ*S6}+Sj|Y%0Id17AC{#=i;uT&<vh?U#ve#mvhU*gp;72w)K3-Gc+|vv4%_;7oG~kiHduRU^!$_zXFGwWSNS@CLqyZQnesg^{&v-I@chk!mNTLwq4*qWofW$*5sYR1f<+hcESEaev1*Lt?j{%j<6maR*u?7xl4sfS|HIJKm^C0+g1N-HzLiue*+tG=06@lD0HQ`@iznUfKKyH8pUCU+eXp()}zo1l;b7fcLOOAO5}(ebX=~#ZjPZy379~8sR%($jkh3)wz|55nV8(^DylsI_@1V|7ZX)nE7s8=Ew27BzhU?(2?KhLpDVcF7z~xD1Uo$Z!jSJy5Ts$~qF2F1c@XR2y5*;l1`(O_2SjV&@CLaoDHnO`V?C%P@C0R>z1O9d1XW}yy{66T@DW=FETPkkZO>hjsQdQQQaaF;T>sl^K7j+tbFfE?_3T=pAI7Co{kET9-3J?qc!Lc`cG$bL{m^wo7O~<E^aztFhU_cCOdl`BpnU_W&X{dUc<eII7;}E&A~{km;6>vfK8xcEc_s*Sux=vc4~@@wtl0~vxR1eUNF~?W@bfU2+)o7Y|9_)2TYnhrLMAC<e9gc)m%*ALAEP#iTruuVDEA^XzjRmNHF(;+u$CSpxPj2ZbOS=cU;>M$K$dXQ>6!1V=JiA|!|v0!)5gm?9m(dD5Vk^?@DvXI=^@Y&BK-nq(0Dv9JS2cZg`A_7mnZOfPK-?`*7~7(g+C#Y#}&-MM%tD-*Xfd8`5<3`vu%^S^cwzw@6chJxs}ktJi!ihpfp!(K!HCHAPKzi{1!Hfy}@Dc;%l3rw)tY_G9zieM-YlK6ISm>aK>iv5wN3ljNwq8pHNA1czmR1a-|;ydS@aCHqec;7lZ=pYT6K~#i10eS%k-+Kqy^=UpN;*C?y4d^n+BKWC-wT)FQGTe^~i^Y|CT`48;ez69A-!YOTCrFJ8UfW|$-<#<#K8Y0?TY$z2KyYREdXvn|J>z$#2$wqTUVmK3?z0O<HG1|OKfsvip}V#9$u3Rj-a-^+Z{d##V$-}WK=m3V<S5$r?g-INBVqrie(uVpMm|B%)~@_$4~FAwyEp08VcwmlIH*0pDPp?WNye|IfXBOZY%21vG&{=^#h8|_P7lQVysL06$)ubL*6hfdI+I6iH!g2?~w)Irkn1wZ?x4kMA;t1_NWaZqZqCg3w0-p#}TzPoc;5y`*5&&3S$O@1=~?xizim@HaKR7WrnF+NoPD`1u7yb|8LA;MNjK_NVFpr5etV9T;8Wx<dR3O(=G-E7^8FKdh3*C&bVKjTPPGy98`Jh7ps4r7?zI8+>OD5J|yCM@aj+ylzc<xpqB+=qwCH8w&%COiz&UBL7>oAL&n=xp`yp9Eb}w?;3C?O-Gs0)d0-b8mqK1Dwv6vM#z@1uOSD{VG#X=OuyELEp53-D_0Pl}IdvI2j|&$a4^}Rv@ud{fLw=(VN`cVF}n_Z!53sC_Jf_E}FA<jagLthGBS)66N!rlF0kf$x{cr_R;vAWOr(7F5SGgz=>pl!0Vo<vGpW0p*8Y&ed?7@ueMVyX+}UyXqy44VffWB2;iGk*&YF(uaIu*O1-$4Xyvj{;8-C$ql4R#Z%J~u*B2e5Em;OLs{|ZV34&<@bl4a0+{`#2_dx=yg2$qx)BgR14dYMh{b;aJAm}}+99;|g*y$UB&GNh(l|WXe0YgErcqt=CRs^%ST7HXxa-ba*BIjB#R_5!pK2{}|^I5j$j-rW7W2Y4+g1VV;ZV3>GH9gsUj78PYgwq@vB`)Zxpe;2}T;rqo!PeioekRAI=||ej*KV#m_i3_o2{>;3acP2yRH2&F9m0jgb+UTJh9bIZ3N??zooaSKOuMsE06dUg%G0>*5Te@}5%~LIV#1nMP7k%B?dzx6fiNh({sw{HmwiIYEN=fwQ7fGnOWEzCBQl_UNBb)~+_8<-?Tx4x7tA%?%#bHCUsolqZo~i`r0E96yKUNgZvfXAK(-h2v9oA#6DW`Ny}<bjle{1cV^%t3CZ~>=EQ-{``tE5)L{<T=AsE^ZGg}_*NUw5#+3R(a>2A9r(2sMiAUoDfX#zlDF~kD5&YLr?xm7o2bp<^`dtTgQ_p8Cj<kGMrsI;^4=7Ak)Ra?SWxwE}Xcg$zxU;XI%C-MUcp;CKyaHmZ)bBxvFQRs)q_%U<v1~k-^0XTEl9LL+@%h6uNod(E+jY5G~WA5+!t$g}XdU2EAESgI3)40QQ16%@b?!9;_vgY~8y*Z%q{&@nrxDOx*mPd?7(xJ8c5D<&SOi^Zf=D%Eun{QA@CI4yZVb@>38n<O|7mIdI<qe~ETh;QK$*s;aJs`y_DfN|GaLuOFj}VuRII23P8N^o?@*@o$KQB<c{+vpW)(K3gIWGeU=FbX$lIZSt<Yo{R%0VSUaY{;l26|hqY^cT`JWZtUn=h+X=Esf=0iE4DN5MEKWzIF8)PL0xC+UiETk0STB$_yYXbg@yKv=~A{T^R4(jh|}cR?c%qh>##MG(L3y@twYjIW;NUHoy|%+oN_y=9Ric5(Ue2kRKL<u66$MG-T&Yx_S7Dg)-O;HXqAkWq_wK_1~&22Y3BJwR(9R0da#hIE!C!RtX@ugq84Vq9K>X}Kgicu+G(rAObzDN!01jQ2YgBmYYTsbD%2;)nJsfRyD)b7=Z-W+cUFlg%2dAr%9zpO6FAhDJR^`U7`FG+Oq{(cu_|VmNKLxX_bw`Uaqdkj0BlVR({Wc9U2tOlGUx*})7nM~A+Ngt?cH^DkRKd9I5Z2TKS@8LZN-un*_3z5$8bv-%}qS_6wG)&inxu-UDL>R>h!^u96uXVSMvgXa`6DC7TQ44~8kJy@!Jw95*WsI$VM&<S%PiTF^MAv*li#i-s@`)ZdUW^z=}Xbn@JYI$ib3mPbSMOshJp7(Ygps+GHX4ECn{)iJAqw|oS$1*{`9o;-b6O4uf4ppOrNWH`p8U*1}<q~Yh;lnb9Xg+0_@jkh0`j7TT9N-MggLy3+!Av3q??`%zxYsY}Dj{ZW0!w-A10il8`x)a6H*e6)z=6{};3#kV`nn5uhOk%IVd9Mf#?T9A7usnGSde#GkY?)xc`Mz{htdFVNH`ounR*|ZtN|@hQ2FztH<aWcFU4NN_@hI)C*%z?9zt{0qhu8fBp?=<s7Ik^b9C&Z0xGWYO1=oqzP9uQYa}v@gr0Gg2P0K?7O+o+(i0g(vO;$Z!Q_`{^as75Gz7dg_KMH&!lcP{KfWM;8XN!6bmd-Oo+itq^}}3%niko*P;bll^=+E?XE~`!pyohC>}UYZMs@$bKf(Xf5i6@+;@<a85B(wleCV-MJDnh7b)#!~0y{AS-lpmEZ{fm0xB8{N;|>gd$H`cKVqkpoFc+NQG4TO%%LdCHs^lIlx~Kqkr7xuUBll2Kw~qF`VFnNwM(jIdIT0~)g3b71yg4f}lCF}!&dloE0J1nGa@kNx!tj!c`y}PaWEzc?(_sY2C^o2|_h)@$1jp+Q3zr0{LCP^x;A;mHmx3vsaEZH#XVXMiPG>Woy~0WHUIPUz*%(dH<!U<)n^5`QZ750ku)1GN#CwSx1PLbqkva(|W1VcHliVwn0kosv{l%-xJG*D!+AJcPpeDG<<(apc)HM^Kq@wLy2>m`@x%{#$xIZQrAFgp|ytp+FzR7ltllfY!wbcA$4^Wy4LVh2%ewQw3s8CLt86f-zgPfebI$8IE&hbJtjUG3AwP<TD0UP$O{uknTmdT#+j#~-o03*lAfBMaIxe_zQF+So@>?At?by;P2NEs|J>j+~C$o;T6H%g>@3>?tNZuPnOt>clVOyw<Q5ICx`0n|}4q((bj{egm%kzF$Zcc7|6_}DbK<ynt){Y?3*e|yr6AX*h6eb$QcI2bltw`sggMDZEH#iaV|S5Ke8I{RUDwTU&d%D7`hyNuP9d1?(DUn-QwLsnwvTPl?IZqDXAt-WL%$VOlLDY1g*?@Pq>^_eu5CJ;z9B$HBO6D`iv@|+c8AC7Kfi@%GuDjv;>29Wb_@>lLn>L3N})n&%TL4#4W&#k{&J~7KA4O2}*O>|9?=A|zX?7m!JDikOaZB}Xq#TmwM7wB9Cl06c13TXM|pxcv$RE0V@^PbWB`+?K>3><qZ)=)&eFf3pT_2g@QdkqHV6;dkM<d9X_Wdy6zO+4UZ_pfOm+rA9mC5A5)y(h$?+yc-$xjzJw7|FFTB+sOC9fnK*u;wTTArnGwS>+cPiC>X0B3*6aar3f9rd>x~hUAD!5vU1RiOCPr5GvwdT;2I8f&#Z%In#}2rUR#_f6qWIY1t#Y7BKwkJU0<|fYYtT81R~)9*a0dd*7d1hh)7?qai;!t8@?rFxN<x=D7-E2d^*Xb+LaUwE2I1Nsz#dO<U1O)Uqu{y4F@z?r8tCwgZvq<->~z2WO@6y5M7r^t4TOS<o7mx2egGAx)z%A7hbVK*wd?S3MTsh+7ag{7K>?l_778_{aCZAO2DQ+={P5es=hy>>{h)F9M(p)G2%I`4#d+=&HqBE`2CYrNp2(90bwqdrXaRoE>O&{b8l$17$|8wR-s-mEABlj3hXf91!F^*llj*yo@sv^BP6qI@NGe$k&m=%IW7WgTavwh(V+l?vd%{B#K_D`@<};>QLK<fe;<TiNFl3yK2}=9=$s|P{V9g8_=NjHaX`KgY5yPOdCWOb^nLUxuSK{?fD+=+Vp<F`k^Kc>H4i>b%=K_M3co3P;$xyfs{(b3SR&`Ua+ISC-c5g&F%$xj@ppa|J>mS<O-q9nmx<$*tK?Kx3OV*_<?=<dHq;?X8co-KzqNwTIBR*l&(LEbM8J6Eyt|0U=>Rw=%bYy(P?JclorA?%A_7W9Z*=1JHTN<LX^F>)I*w-Z+&c}VfnQa&ak*Z|2=xFR}YejW+}D15OC;T0L!Ps8y)d$pZ2I!4fx<C1ACOph?|~Ox$ZQ3>`(=il9(vmq*D^?lp$h!wYJ9E--pVPc`1<+APjR@M0ic4>+;UsLTGnkpGexs#rQIgQr{98v0@!qo}p?Xu}7e)Az)Z58?$lY?;G4TqYz&YZyZ2r8g8+UQmFbkIBE1=(lyyMefH59C0VcI<Zmzd$^KovfV%AJ3PUjk`)JJQFxvvt0m^!;^oT0%Vy4>qeIIEQnJ)^{skoHI-GY8MO3gHlPEKzDyoC)5c2y`0L?WI7t8j)dfCn}(Gkdaayu_&Ra$#Z=1SZi|Z&u?6xzLDY#&H<m3^H8AF*S%g3&TQf;dmr-J%N>WStZ6yR0k^BtF&R|>X?=Ub}ek-Lw7o2Bx(Y@k@TFN<~1>f*r(jApNpu&*?&mvZ&<V$CN5PX^M!&BIh;6x-zeF^^6fRa;%v1}Ds;7+T0TsQJ#h_JLV!clm<6x_yF>dX5SapQ9pr>z)p-Gl$5HV#qIarLG+56s?iJFX8`qhLn`rur`gr={pDF%hTDwOaI*hp?i-62|gOTZx?eXGQ(1ma>{wt~&T)<@GJgl)T5<Vv^{9<+7#Ye1o?7%+pHB+GnrY)s>X{go_GaK0m5@%b5XWZ)w_du`k#D}2=3)jDqJ<=a6Ti`G5|D}^{#BHAxDKl~z@!pu_(z3&ku|5z1h!<h@OW5zUIeddm#jFV-0p82DNCBBDjTD+^^)!B#+bMGDiQU3e-15dm1+BsGYMQ4u8B|ZckKxQ4^RuFbl%M<6P*OTXW%#<D6)erCpra@jhN?gQT7-Qs7sE-MZ62jE6Zia#t^UIeIdPpmwAlcCe}?>Znfc0SA#_}slXPrr@z!|w1}6=WmtQV_iM5{;BvO(#k=g5jEigKJU1tr<>?QkkF}|V3Y%a&zWCz<QSaVcM8hDQuak*^;nO&ql&8EQL=!bCu1}y`Zc>?I-xtVbRe}%g=5!wls;Vpi1^o6W`m>mx@B%4$o(OhZ;wc)M#pW9!)Xp`xxF_s5+8^nB}j%jU<?f{zs4Lu;GyKe=>rn+q!@AkJZzUt$Am3`Ug8Qj~X`z;AdK(TKO0t-f+*CF584*>XG`f2mUZK_rL-pt*IUIioUmi=e#5`umM;8ka&5E*fEQ42m320!W<c>ASjgR9$kNa8h{v$)`|f{X6$t<CP5IcHJ(wt8Sy()0Rap%R&;A@T+YaRzeXW;FumcD3JJjs^4ITi~&ksc?PPmsEzq8Q{dID5iRVU@~ItFJ`VO3bd9_t<86)#pLs0^bX#Yj9fB0FKP$ChQ@gSviOfJ1iq=oR7G=7k9Sv;+((t^d7g3cCh`IvW*M<@lw=>>r|XRaa8Q<LNW~@mi1l;}`pu}UE3j#(QE^@|-BY{A1Zw~d!w4&{n?ouFeq@cv7bu=1#vdc7zhNbmlg(NRG^9&?Tvm-M;Uzvp(e!K1W#<laPCjs&UL*92<Az$vJMPf$F0C7u;S#p0ZdsQ6Yj_p%bA`X!fM!$q<cRL}znTRwR3@@RvnHxSX8!=bRhnf#lY|ezOcTf~69L`$KQ+89y(3L|d6C9?GJ@4+Zw5wJpswa&YI*$e$hyQ3Hu4|fanr-l1q`xs9Qp5Xa_P$3qwZC?yz!zAF%Zcp=OC?2w?XhGIVNgd?2Z31u#q!SX3S`nYPNsDQH8a`;tzarR}*Q@84(A0sgYoPL>TJW-;6V20p>UOC?MQwGdB?-U}_I{MQMc5Typpf7_?oZ7jh~GBEBKPJrsszGa80~7;eTQtwdd|CCd|nb%gSrMoOV^koUE;V?Kso3(!b^!&%E{vf0(yW1b{=zGP_6!5q*+_z7hZ4*cNT=>~qj7%+tm9%+5nR2v!sOski?=%5a635;B&IIj)FCh3JP71ZFQ)S~|;ktdC9?O)&h!<i(!e%!P5Hz+H$5cq<55lXrKsFa}nUtXKVW^nJI6YIeq9BFu-x40$Z5H0w_?AG*+10~ybsD)KQV;&xwRi!u3Yu5{5k#C}X8%>x?;cWJsiq9I?N-T}1$TO6-BpyvrNRWplz^4VwkhTOZe%!}&j6H}@B#B?Ppv-t~<8pwg3Mi%ou<f$w%`LlYz}T%nEui#@bJrMDs-<w21n?h>1T!pP`+0jPau*QN|8yNjAQv+Y#gIwGC{e;rS82!HVTiI6j(JYpWnA2~+_<}M%#nlEYKqJdwF;J9;Nx!4K&Q1dY~6YAb{NA|bAP8l>0j}6DGUwm-C*V~GWI1S)ZL_5slOr^^kkNrCZ!}oLc1B+8b>60rgkY40@roQitey%Rbj_5s=58FD~pv=EP%8>R#Sp2gvey5)~^8)ib!T@(Q$oF0E01b*gkbGgtY}uEUUKHT&*M-A726zjw%)jK!-7OdtS|X<oVe+_pRsEF`e1jd=-3~%dmK!;a9&|L1&$`*FhF?48+7n4ROxZ^(d7MLewAa-WA$y4979pm*l$3W))Gb-9T!Z!9Y>y6=rWDRMXm9=KI2M_j01ahQ=%<`lDl0<!=6-A8WJ@fieCD0nRrF&yVE5C*!dBwRCksaV&eswY<~xE#d|z4qPYiJ3SzR7dxXcIvM7{>e3Gf68Tcv5t0|2f1}f0%52g;pkpDAG3GGQ3mMpP5WOg4^VE`qMUeob8)eImw=6p|dUZ{!IC?P02=%bmJe;xH$O*ovgf*zNN8mW}{Pnf<w7PQX1=QNU$5gt|ISGk7ax5>6+>eyN-3)gQin-iIPj{BxV&RP5s$kC-5eqsRQ2;VF4Stmz`DXOJ_wyr%7jO|1-qx_9AhJF{BWa?GuL}#n3k28tye(U@t~#V==wyc`C2>!rvc)?zh{J^P553<}8fA+J?#2U`$BXVV8QJARgs-Szu>`N#w@ynsx)M;j<Q`adnQFhMv9g0rISx}GV%^l#Jn)AK|KnGwdUzO$Au)V5Pl_6gCHfBrT{}Jo!zW^EC~yL@_i{-h3q<fc{a+iw#<hP0>A;!(0#A+0ZHc*H00h~cE*paQCM0lPT;G}jwTKx5#!`TuXR6myUG5HZ!#4hRuDcM`A`y{+4U3vvWv))uK!99;*Dqf?dBj~&J&rM-;<i#}!4?i-h2mAZA5V#X_acH^3!JI$B6nMhXsXoeRSHM%MbT5kBfenH54Ve0d7@?hzzQPzmC<|=r^m8e)l6Hg7PV=l8_|v-BE3Koi@$+I5#-JCo82yrqN!_Jfl}n(znV?r_&9PM=)Cqvq49Rby`aJEF9_^I(225gB9oXWmjyMyr?@UM*mPlwXSxBJ8d)1KPqa|RM3Uc-7hEZLS_5VhDHg7v2sLp4S^d}3gd8g6A(f0#mOTv_P~6k=Sy9=4(G{$vLV%I_m}MCw4d|L+w#8So9Tai84gK-JNoNDGAn4FR0!p4%j*}qQfw2<WV@LS@%*~~f(XQ)JikO-nrKX!d>WH-I-K}3-s@Y7}tnB)-fs9>2^=)g#%)(8)sJ1{QokW}Gp#-+_vT506oBI)?5ORcNizqDwK}<{zy#;@qM#hDC;W0WP=|MBjg}CvT)IJVlFG9m;dmXx<0CbstGZqYJP`Y>1S>|<;V+chVn~rM1b738c@gNlgEi*JVM0~@Y0VFAn(JTKO<HXigt3<eTlmSB#!r3{A#ncx{B-(O6nt5>Sxh9wMNjjDz;egLs_(V&i@NgJD$%u~9D~(nFK7ipP6wplBzRibg?Q6LcbWhAV4R;1f(_Z`*FOqs$JnU6uhp#XFjiXo5;PP!zI8c-&i94MWfEOpzZ|UiF(eR3y84TnJ*^kSk`R5JJmTco~{7pXt^EeAAAttLVK!CeJb;C!#KbE}Q+8Cc$|4aJ&v=JgTFF&%rZOXIMhoRE`g*xw3lLgH=UezXC)da8WD85j`mDr1<!iHQd`@bBo%ZJM~j(%d^>=E*7AxMRODS|OiVK^%TJ(gLr?0mzy^D5N0ovFZwhxh>=g0n)l;PeA@W8*zX2Pm`;Mjen%;#g@%XfL#pOCf<9!p|@G0uUnhxjEtatniIRbg>SFMY=E%4r>e|RXbTd9zHo5vrsgl<D>>@v7A)LQ+K(SNqzDNq?}3;k(!J`X`iM>B_|=xQ=SZIq^I+)ENmk+pKGwBoT2>|E*S&V#H-d6jq1&2CDG6Xix2YfO(u&-`@EIJU<v{FD>@2twTZFB>3FB9k6N~s=Mz=abgLe!#7RJ(H<iZy9vSi)pLzFMnB=LLyn|r|?RZY6UczyFs~}}OuW9~sbvxTHNvtt?R+BR2>^v-7xZ`ml6j!1iDz5UOow!7>E{87mP>7#H%Qn^Il~4H)Gp<nw1uNxJB)-DmkQE>|$)sO|1~3_{HW+*!!Yh4-j4Y|QOhmW<=Pa`);gfKU2g+|{bQ70PD}lyf|Ji~3^8T|Agw<jbzE2y;pSmCHs3Ig8p_RD-vb{7^@)#_shlj?T(C{ip16}8N00|{=2>M{%u|<p#gW>0!v@6lAcZ|_-iiNhGB#K95zze1Z1^#sj*MO1+JYE5IYBKXRK*W)W$7zCx4ew3hltEj<wNY+L%N)NV$OjD5@zmUH-juY2CC1)i7Psiud8(bj%N4H^$hb<DKOXoE82n2!iy5LfUy_W897XQ)a->=1+w&M%V;kxc?9oz9Xao@Hsfr^dQI=OO;6<SJnoKQgv#Nh!q_8K(=oaj2S8ti*hDb7m7m128Gb_@*KEmw`8HDEKE(((<<t@Rgag6SKc$bALw6yiw(VEg+Ie`t!ZDZ1<{AvzNp`DnueU=IDoaaKd=d#9)&|DL7(Rd4Y#+KU<&JFSVPHH~%Q^z$&pfXP&B5-cV;KZEVq)~tO?5K9Cx_v?E3>!d#S=}IkSp`niF+vns(l$1>D7)JCf5u`~f*{d9$CzL9dP&qL=C4?9^^xC1`t0)<S+J}*dfASi_M2G0U~(OV2BR-1M3ZVCkaQA}er^mZp)idakpa%{_TW`HE4ZQy$ZZ7O@)T8|rt_Qh0^qDNu%J;xG<1M4F-w|AT@>F^QJiId?*+1JM9L~3;W-&t1|WESF_a2hWCuhuO?#n9ynYXZ`bJhqyAhfVgx7dfOocy_2!jua75)R`MlofISQEC?&V{37tPzJP*UDMz<A@srX15}Jt<@O{LBXi!9g68p>@Ws<s~$6yE#*~4Na#%%ARY<+rCqov@#}ZV1Dv#zAE4E$v>Zr`x36TQ6>NXy@tcs+VRSBG4S~G=b?3PJj<>aqb&TTMnQ{qCJUU?T7uZWYC&$CxGnuF*&g%`EWtR@R@n_vKNcJ+LobQ2)y(FV@CxP-|PpgvlwW<S50{H46CG{vU!3-D3X@lsHO0PrFi9xvWH;u4=-2g{E|8<D^=fa~MGmn4%R#1bbW65y51z3S_WF)ZMU{kJr70p6_an|ktRK=vth?G1eu?LW-Oe<++PRD2tj{3Rk{Z}e_vOv(hMyMCiDlcQ9ZrC`anr+5l2w)2{%KQul#~V+?kx<w+KF_$?LVZ?0lF%HeqVhMiOaLGb?)>i)VUGAw$<DyVK{4l&avR`x_lwxY4O{))Te^E|lK>y`HsF(3dNFL$dmzGu7N>>R3rGPKMV{`^@FJEj>zPb<0@qoq$=DU@=3P%KB^^QhWy-`ILgV;$YH41~gys$SN&-+4DzmG4sBKWnprD-nb&YCl^dL7ls&OF3183G?6Y%)^Uh-`m)L`(%{0g|8&nG!SgyJP1Eb2f<c)kCSh|7gq2qD+Y#ak*}UL59sOl%p936mXDc##-~iP&4;en(>kqG4@n1%sgZ8Rbu`xflw=bx0u5b(sa{$M78nR|^rEZ~(0Ry=1MYSZpkf_!>l863SN41JsVT1>2d1j!c2TckCV%(X6s5*}Cd1yiSX=RBs$H*zE6A9E<FTLyE&<<u7O;s=|j8vH>Ae->rj-olzcgW(@+O$nhO&a>W6mEzZJyWXg<n9(`Qb7{DZNhGp!8Nb24cbZ&`Y>GrelXoYpttrng-|C(nccD-d_V^vXQR>ffI0GKMika_7w!u8EIKJ}P1D*~#LSQ>b)L~iZQ_<+AZ0u~uIZ~WS|H4^kEG|sh%nOG<M%2il4T$*47woCbBpQ)Zr?ytZ1mvuDrmqpo(XsXlpwBPNI8Wj|hY19euVa6%dr0waO!)jV*zV<N8l0!%(*&gz!qg>AiYG11bAafo1Qd!vV%Q;2L5W_`w=>>k4f_=&k7M!fV`1B#1_jSy{T<pcLu*{xlFn6QY!>TUGwjXGk5_vH?8wE`qgu|0H7>*%eq$UhCduw@EOe+jXL)OHGr)d_6as(-*I9Y_$8R9q2MROzfJFi+QcM1}$lTxpvq<g5LrG5ol46YbZZaeILQ%Po>*w?HN=V*#4H1QvhM<L~u*wYM*fVD62IMMAM8WChjAA!?b$tAZ1*eMb7KG07#R3QLUcMoG5T2s{j3U-w`4l6P^RQP>X!Lih>GJk{+c&%`R$d$zdLH2F2>Tu$ju{=>6zQ?cnb%VGzlLhZ`-_vY@4_PR5Jewk;I}7nWq)GWG{zyI_1kA`)b8<>^&x}lo2B*T36TBT6X?Y!vjsb-6DC~3&O~h=h<tM3q6iG-~H_Woaz!5Y!I?b;)>R^3qU;d@EbV*YfH^*e9#TJvpyqWK(H6wkT=3UuCBun)Vmcx?2#xX1;RAy=jogIdGU328l2fuMbEGI9moG8ZM|MF8@&P=4~b>ol03HpxSF#e%hFz8&k=qbQjkDxD6hHJf30X+2rLvR+cmQ8<r;{{3z2pP-is2Y;FrqyK=8#PLR%dy3H_w7wrdiYw`3JpHDdZd_Zg3KIKN?G8D&+o;TIo>~Ofi6)0oH1QVuM431Ppa2Rv!i@xeJ4owN`yZEN(WCtDgQ}N(v>@M$`p+_`oO8Z`fc!(f1{GbF|iM_aqWi)B35!$L+XgtE_m^P=uwXrE}$xCiTqrgcZ`u*6|X%jl)g&?4yjgt-muTiORN~Xn0ghKY!H^n^F8}ONVVraAZlgAIqpI0Nnf^5UO-GDZB^J&mFJ&F66^;+!yAYx#+2up4JLJUYI3$~?3?}%=)P{vN0U^}%nnTY3N_;^6y;ljO80LHa5?nOyLA|R3w6XbpSz2`F!kRMaPQ4H^05L%9Q?I^XWPqU1Dr@jfoN{#F~s4ul<j6ZXOd;^ffD~bG&-VpR#|-{;dW-EeA4#WAz?&@z`sW=p`@Q(F;UtW1!!h4^;Bj#4@Wl=mi}rzV&6BjCkUF-7;V+a128H*w6!c3&ZNV!%hoKz&n3mW46SNEsGwA=G(A8F1||EE4JIIsTYy!HhvsS@XNeDQTJ-O`D;neV>Q#9yOKIi}&_PB&s+G8uXrizuMqaz5!5v&YjfMkc?fX?I1&1iFMbX{UOjwvUXN=iD4dYM_{S3r=6#@?KFo868z7HVyq57?3^L$5<8)-29`z6y^kKz2JW=xU-)xKo*p=t&Wyu%}(z(P^U!+Wtd`N1!hj~C=qDpAGZ3WZV|Ag-7X)-{v~h9R?PxFRZmH04g!f6diIQUr}R^iiK1#Rv<+7i;eNo<>M>Ak5CQg}xFvRC}vw8yGi8taKsZChpA--|0+#KZS;YHFLSaXldwY9kDSsA7<sp5@TUS#*}UDc|3aTp8{Vq9YdxK(ETgn!RNS(uy_A=OmV(9&9uI8BP);a8v}9Ib;&p?UY1H17+c(6$?Ph6kDGRz&_0dP(pM>lr58IEOtF%0!}jBIq{d|H)0ti*1|o|u8#oN!0TGIg{KD*>k&JBNXkf1<pLEIN&e8EigKZwgKBtU;_NQA=MqW-Y>N&#yHI{vt7T6e92$;aXXN$>_&$2L&pV^{!kd+Jq!u&wD9Q*)BAcH3)03|>0&jT?cFOa#Vqs1x|0@xpjamQaa>b^mQVGch~Brx!_{@AT!phNb3P(Q&HG~<$4WG*9y*8eQn2&28utx4Yz{|pm?mU_O4v=)5KIeZ)G0G7gGS>O%skP1bd!NUqb9y~lu>05-rCbKB5S&YCWEU+vd2{o{RA{wsPvwp&Ku~@`yc2qq1By_GOg#68xfgd7&=>f7vVevA~tL#vY?fm{J)Bimm>kS629!LR3Rg;GHv`yezjSJF@j47&5zl6fR8D7e|bym%*&u3a{{($iw7%aJ7Z6Q@~aRSTgaGStXd=BQAz#=nofThZ-9!sxu;>*`{DqDQe6~F@^ar$4wF8Op<8L_P3e4iGYv&x-!=g%cfRNe!s%S;TLp%FVo*X!5Z20o0=XDA&UP1W~i*>KDG;qNdYh`pgljK0_gzWnGE(cvs&wy0mj?LFnV73iSwl0&8wQ1#}09d3fdVUOYOvs;$Ygk`NwMOR{P7_Vpev2$2~mgF~7EPz7>B+&Z6n1<gmlh!*Ams`wav$?`^^&%sI5BV=|yX^<6L)=5akUYMUFmr%+T1oO9Q5AzzgH$=lMg1?0)_1W_#EGqAo@fY?8SS)e48kqTLOs~xQRV4Pq<^~eyxGLppAyIRFmNT5NyQG1e5lHmSF#}=#ssM6=ejOLBo)3txdwiF>CWjB$1KUzo=_#4+E~Nc7+(It>xD>@_scP(Ab~2?aMOA$r9r_^Bx|Qq@Yd9t?_tRQ=dq)6^N^;?ut<j#KacC+y#)s8S{;-!2fW~eo`#PoDR2~oLitAFx~NK4`WY=V08rEaVF6%-s6GHYUZJIgq=Oj{(2R%Bo&HHASj(f@-gF7S9ggHc4oKbDE=KDWR_|5h=Z{fh;Lgyjkmh(-hE$qvRJ6{El|(s;l<YQJ$FJKEvLfXQe-cvwfPq;V07M9lIsgG4*j=077#3adN*GSj50{60CIGMls}-j+Qsa%y%RW>y0Tk;)(-RA!Yu*EFg2Fz5&>5y1sbUpM=sDV!O7qnc7|&8PcA-zUoxW-jgWOX?){I;df{E}l%<w#On?ZOqa*TxMGJbT%Si3<?C}@{uI_BR`(7O{(58wA2JT*O=Fga{yFpBN2vrw<HB}~JGL@K2CvxzLE3;l^cTciY}zlb|f0bTGYz6e?^R!NwkMLoYgc}f)PZaVcJ#fB#PnhGT{wiQx)PKS_EhMGgT(yGUawl?fW$99}UPF|omnB(+e1vB>%N#5$*!tRn&7kBNcw{yO1*7h2zie84HT(N}8)!zwt3=@5~9)2W?US9buEg8{%YC{uBNNxg7Eh5I~15RiPoEW$YVc`Z79u7?J=FH3#M-NT#0q|6d_nP7UV<HX043yJrlv*xG!R}c>=0O{%K(!H<(=hlY-mTi&u|u#Ga(-fx4K_4RGr?5r<#v{xRQPa%lE_lxy9B=I4b4d{v`EbD=V(JBA;(Fs==CA*NgB#@o*t(Q^~K}I1T+G*fXr(O8Gj-t4CUoUKUJ%?5!#6H5r(azW#^vEJ2zj|`RnTtwQAOORe+pkA#o7!G<NM$U}{0sLvXG81o28W@|_`*>0?)G#$aG&bShZB+K%cmWyRKUZ_Q`yu;y1Y>Iaj;2xawf+8ctkgoMu`%RS{Uml2=F;L>9x+l0QUoyK(r3o#r?CZ>q{Ih}9_m<>PNLjigM2L3n~enr+Je=w5*n4u}g*Cd&29F4LEkmae%KB1PYcGA^WLf_w7P>GMCW8>~lqe|ld0A!C2RH7YG6?rloM7?c<S|!Q0-+QQ*KDmZ2{NI&~MkW+pI0uJtVCWaY2o2Ob;0Vx|xjvD0T6mm6%8x81>aSQ9yfL5t0*0539FgOYMAIlL8E~pqZL9-DKCP^Z8`ES3)9=Lx0t$Dds)=h)sf-$8il``Xt+L?rtSXu8te-6HO!1X%%ro>2aD3c$tRsKAc<;BY9$-5Iyjt=$|GM2?#8xV%NE)hhKt56YIOp(s##+v||DHLkt1}~DdO(@Zd_%9esj}Tz3<$`IMuav1ZhBLw>Gs_Y0x(jzS;*O2NkPde?)<dOIzo9<XR2<0EQc0qD?1DUV=`D2HcEdD8(n_A{DRl<spVWBieKj?4x@E}sM7L6J`aW(zb<OKm*;<d*_X4sNO$&!O0C%!&wvGz)*7o){nQMCZTSV^p7EfOX8BUb_&FeJUT0dU=_@Q}GGt3oVquCz+`#yQ(<!9Er!$G+H7Hi4F6Ff~iWN*(ejV5XY(Wr7!$i0ju^=WO!RZ<lf&!Snw^;ucL#q^JtyM={tj&Gcm9Ro7s7)*UJ29wsA+A50z8_@+B$ZoC1U_vEGLXRZRQtnE{&;~sE6oJyP2?hNW-KLH!;=C8AKxaHx>|jv?95W)jmr{BCQcv=f?$(JV#b%WmJ1~|2o@bVwet=4s*ouoh1v@`RqPHP)s|CQl>@W<E>BXzuqh1}2>2pHWyT7h9oSjjxfSXyGePz-j0kUJ2EMvLWpk`3Tq)j0QfrzUi4*fr?50QsAvQBGCe&eEo}P|c?x&X;5E&{j_Tp`lR}9zwvvp>|e#J-K?4Rg~8|FK9Byodv(fke7wW^X;`j(GP<vDn!Lx{rdQb^8=Y;b_qxb5VSq$6iW(}(e7(A@JF$akDb2Kh4sZv789P+DaD8uavxAXAc&hE0S#(vtErdC{|8n5VRI{-(0aCP7Ku_0}PhuW*H^iHECd_9^L01u^@7Yc;DRd}=Jg4#IMl;w=_>;#J$j__LKcMI~KWfNOnn=#KF}ImTsYLD`M1Q05eRKy9Pw%g^>SqlE(`gaSJ4kSavbl4?2tUp%NvqIMdT4wRU=+l)YEH?t<TxenK2Wu#V{u=_;toyTOkIA9auCtDd(%9K({kx}m4#1T)@Up&A+9>yTl0&N0|0v9SW9}(!4x?mhW%or+6L{sK-@=7=}F=dLwphBUK6QRqddcqblqNZs9m>xn*(l3tW;Ysxt3Sr!(B4iXTSE;1Q2+Aij*M(74yVwlI<s%~^nyZ0N3rof_RVLNLL`&x~9}?HG<axpi+qnIJrG<4qV;V=(v;&$571D-AV`FuTm*;~C6C(;}5E>mofEcmC!J*O7A%t7M2;j7wXuAIEgsun-Tp&ga&@cd$lr&fMh(XTu6f!Xir0F<qKNy|n2NS@C39Fg0=}pwMI;+C%lFzqVpa1PBoG43$%4ncSFwg7z=Jan7;G6LGLC$Sw&E5R63Knd}*YN~Qrdw^1=qJ7yhY;K~!3tBmL@tpwa!$H3B5ZScczB37cD>VdjYLKWw18NsTp|q>Y}WM|{l|7|Pd~@AftzjC?3RR>h0_r8<Yn=-WzL%3c&Ei#xV_HX)-{QF*!gQE<@2{^#bm{#L`oJ6XJW0HFp<Piq{c7|h3aH50Y{oLP@FJ92{Ey&sRtmO_*_>LkpPMG2|+@^a!u^Y1WFQ<C+u^gMP*cyE1bYV25`fX^PF3qGJ+4R4UY#-2M>^=2d=Qe1tK^$G%{SBgB#C~U`3{oK?f^HNZ|$eofsuCZImD&gvUgSGdW2&0*SbU2+{51Lb&RRbrqsALIxaEK$Z&VQUOgJEf5c_p)5bIgX!WZHyL&&8Cy?vBkxUaD5d<|1dV8LpnOm%sgx20%4qUSW&dKCqT2{GKy`do9uxdeyAxsG7Raizh|2F}BayvqBVUtNUCk)n(~a8Xz>4JHJ~PaDI@h`?f5J%-$e`;7#6m<ETvv#-|H&$n1tVofzFAw4)rDS8Mwzr?C6!vN!~=zGv{v&IDqvYpFbx~1O0R2_C0B_C1U#;a#WA7Kh$Arx^#T=Kc-{+23t@o?9(ee6s*o@i7M8yV@n|8kHOb<?J1^9>jd`@+l^QzZ$gO$n^y0H}8UC|vx1e{%(7y&c<<4%rH*XUyy)Mp|!cr!xQh2k+wR<yG^Oms;Z4BuZV*H$pb?GP-8BpfKR8j>AgkO8lJGgsYu6M)Ad#KQNGcuA_*={p-4910;>}5pOXI$6|-9@qUI?N{MqOUgAbcXWw#_s1&ujceL+ZLXv+O2P3%wdqIN<<;RS~!FGVa9HtCc``03%ldyLif&oT^rZzwf1k!n)S4{-CwsGT@LFF-_XJ%Bl55w%*cS8-`UQ_d1QXTWD)Xy$AyE2Z`0jVPEkRn+$!8{*BD<d_L6Cbc0Ajz9a|Xk4P-4qs^#gzJ^M0oTR+cW&cDN`D#^{l?KMpw;jco67|erDbp^(i=q}Ey`U)A0&&|)6Mt<+`zy~>x8;cy~IBdpVEkGK*qxQFb`PR9|!)Z~Sm6h`yp+;L~H?R~{2(^v!6jZ0MQe<#C90=oQU)z1(%ME%gA?CN{K<#bL(@EwGsQSchufe!)^O|eDK-*djGg*@fQ>R0TX@mLC7#sIX_Q~hK4!5gL+aM!t+wCOBeBDca;7GQOfqYmR2ZwI;zdiZB+e)?KOVy8mwOQM7x5soXc*$?i6_2erR}$0JisR^1Irpgy2|}ms{FYZ-Rg{&b7P3%jA#0_Ds&()9pSFa|Agf@fFxR^iHs99Jy|b?ZZjo87x;?LWj7-`G?dG6E>oqhsE!&sMy7lRGf4H!JxL!2s&xa*QCPo|_GK^C8Eb6ML>&gZ)B}XIuWD5w26qXOSzOE6J&FSiQmZLHmR<Tm9G*A#Kbl<T5n?0C}b6+zjmCKx1`*?#QVJsI6mq9@yY9tE|i_Df>A`T1D=ww3!1SdqW!UKNpcXw^Iu)@?Vc!T@T@=dqjR;<VfI+vZc<r>EQ?nfb6upXEJh6*MbTAVfgThraTLQ<~aFv6RROiV&VT4QwHT(`Q9xzSmz6|g;Zk6rT{387#T0EHMNSfMSSY`OQ0@Qu9jwrf`qL3>|TjB5_>qPx!)ml4y#T>HM&w;auf5YvA9YhwhJl39x>5fwu6!8vB41W8841S`R=5><)IwNgs1Ryp7VQ_p_<GC~M3Tm)Ojav6-v^!&Bhl2N5nDdjRDQpJmvWf!bOLPE1dk}J&^q9^GEqdvNqV-78hcyU=tu`Uzq1*0-0B^pdkt&37hf0t6Ml@vy~D>E}GS4m__$(8Hko??_-WQ-Net42_`D`Cr*oUPQiD<xA>)Vop{0Zk$#w%s&iff`#YBWfTJX(BZbB+E08wWy}oNv<SAp%4QaFfuAK`Luzi5eo<#<kn0X`?jx@I1q-!ST;}tfjCL__vAw|O)c(&`z*<LQ8Ia7>{u~SMj;nhv3jla>g~rZHBaS#`tF`PbYF&U-S=s9-x*^!_&iy3kaaJ;ky$U*$DEXyKZeZ8>^E0AB!k&~(~iR)O@2MS3oyO!-dG*$DoKhm?eXEVH-)UJ#-X#jOdRW@*5hlstDBZ@GM=*@J<s#GK3l2od95=#9LT*B>*HoDu3;;jQe-pp=XX3C&okuwCVRj9sxG!?qqhgW<2rvWZ(xa>EIBQ_SYk40o4-SHUz~b<U;iy**t#d^ja&C^3&ttrsLNshjbl`U$^TXOR(UzvN}7E90ttj5P{2usv|L)8KC3ePUe{G-{p9yh|H0+=RN-#NhyGxD@cDDx-3OsRb-(Kx#m5IqNi~w5)0v*eW@E(k8I$8_!vlgNL}x<-L~OSW`8kFTzJCXu#|K$||9PW>G5)S|2xDtJ-|^@Bk(+t{-D}V6?)VeanhA15Z2SEY86Axd2@oYdd|ZD2-FNMNuQkSo`y8P<bpBU`YVoe~ez2FLuX97*c=S1ZFP--_{1|~WiZ#F^V)_l(F}c<p0~DaKq3O_UI67=LG%ga-<*(Yjnb&vWy2h<=qrV5Ay7#f+s*8~ybcV6{eQW>i_V1LH8|01ic7ZOv^2z?T>9l1PI*J`}4KE2@Q&K*@5~gz$FnQ;I433VDsXM$*8jcPe%w+<E1_7E44o}C4UX^Pj=5#R<$O|K6nsUku!!V>v%XD2PH)^?b)JUca=Hjl4YR`15{+k7}RD|clh>b}D#KghFhDM3$01t?Z1_Z7KS_8|<<-$HLB$|6x5u?=KF?8(};{oKQF#YDSwR6sK`(4=JCi}J=NIGUQQm<8+0+Ip(FPt~WIH9Uagp-8i<RtULtjX0q)xoyGcBcW!6OBV>6bJ3iRub745tSc|omkXmo01$giTJ`YxxgU7N_;*}#IK&Rk}8$r02D^H6Wbgr)qqRtqT0kr?So|qW10sdvZ{;sR_(ezsEZqgauoU?xr{;}ZQx@hKk|h7$TrG0nnb!2hCtXQg(T%l3F+v+#C>&_iV@M6x6A&o?P56n@=sPrLPSazIJNk>&bI}6ZX-4Gw~N|VY`WY{Ia;vwX<M^<gWmd68@7dYLNRO`VXQ_LC&{AgYyR%ls7I{dqPlY1Q3afFtb|r8wkral1Jh6d92k)Z1TuL@9H*fu@4856ii}@kL7Yy4x0CB)wsvV`&Dpl6DAC7Ts4iw^x((%#T}B~IWh7pAK|KWUdDrNRw42mgX!H^t2D`}IM{fi%jxr>JjwVp-1}i8vup7JU1SX4B3uPG%;5fjFOo1l7KOG$|YAO4-%+-&cErHX6UtS+*eBniy_&X)kUF1sw!TuEKZCJaZ4dEB|@iN6R%P&X(?;`Y_l>i=(P<yg1M`d$C&v@+DEVj+G+!bR7O7rzJaJ6!cUAd(t^OwxMuUsYDKMpby@WCa%m+=XhK#o!J)VP@G{h(qKnZeu`Z{tuor;7rn^j|x8M3@l9O;jCvj++65H(Q<S4S92PikY%A3?gWngUwA)tT?TvZXKx0J00`z5N(k=O;v-TbB{_oHPMIjEJhZ+`NMc0HINAhBh4V+DNzVK1Xn;o5<MypLYS03GiMTgZjr8H>n`SZWxT>?+iIgAOudEqHBeQMDx@TEVm6Jpz{_=@p<3|7qIcIPF>@lYp1+~S+PX>%W>^g}dfPF|g{hpmC+A?-E`muyVL=C;E~~$xpLXsX`ceqn#Ex;9)VhO1t*umb;lP%^FzC0ym14>F18~{kUVL|SR+5wc&ol6{-=XDE)PN-84P4K(6AtDImTf(V#x)y4trzU38O!z#!(pqX#c2004z{gNRH5bzmlxz>2*eQpjJgM=azo!t6*Zzb=@ZADF!nITq&e9Zaf7DquuGSszKsAe=&o~yIi7Odxn#vI`ILmmqyVbivqEklfP3y*0FhIjHX#N%92loSKF+iT#;A&GY)TF|+Cyz}x&-5{K3QxX=yv6j%=Ut(aAUu0ZOng2$i$@aRf!5>OnwbSYv~;`((BEag{%-maNB;v-6pvjEbWmn!VgsDki+j7A0?1_d1u6X7?{t)O4)vLHCbs03G7eKg35H;=@^(S5tBSyNKQ0^B5w1^X7bf8Ufqaz+r$s?y!)LRWWO|U0uc=+1{kbT_yla!`W(sFP;30N)52zt?8Z-&qAH%c{L~d=y9Y>)o5+#`%MfkE^{E4yzoYoUaP^`gnEd6yAo(N!_>NzrC3-Astegg6c5%2`{@152ANH?mKj_T-;T{nByO_{tY=Tt)F!7umnklDO0P^MM%FdRCY)Dw=2GiY9`vV{#m3f)or$q>kW&EO!lzp=%>yq|Om<!|O=OE3s!06Bm%qs((+(-N@5}dP&G_6kDh#=P1XV6Y~Z^_a4rjCmVO}0+mU=)-D?Ebh0Vvl9_bRq<&J;2)g(c?*J`xeGOKX=eLm!0)))x}V>Trb-&`bG}_%C)6Pk*;c&`49Tr4%D6wo!OHscLDAQ!ky9_C_&?CI@_>{f2Ld^ejOY!kpmy;<LDAmbCtX(!n6~XiB%ak&Qv`%=g?0dTF$K+4H4`i6wSKy3@k%r2lb%_IX$(rA~Gh4M3u_|AWF=N3{FT<)8*+}Pz^cuiu$wIFLUuq<AbjxiN4^1JP<~6_!;S6n`O^)KAFW=X<U_)6NMCf%OVUcDD&<SD6sV_gc(quqms52YE7N!e43~dK;DA1SaO_kY48$Ji|R+Ot&2u{V0-6L#$^_H2qrzdEX}9g{AU^p&x^|8^G^9Y5jV?N-FeXsNt5P}Pl*{q0A@%)gv?|t{A&__fhugSWd`SxTQ9gTeL1k&w_;azzY1>F2W`g!beMr?^+H}_3q^gnxOxH0CvyklK}drhnVbfUW`*5LT!CMl_F3D6nUYLhT`Sliw6g`6+mCYTh59P=p=tor(0hwxpCL$UP2*He13zmoFf7nO+J$fz{&Iqk1O=m402qn|-gMUan-DXKsQE!8@rGQjH)5j0Hy|8p2(Bw12U5ZPI2OhhNt+pjMP?#2E4l`127S_o$qBCag#9@HW2XsA0)7Y;OP`G%ibCz_fR>I!Ndq~CbwgLoA555Pmy^Z|Ow9Xx84dXVsk}8^GA3lM)nE<mn8)^Ue)x$(z6|;X{*i*lUP-KLQ7Z}vWY_xXYR&mso@|C2fP`*C!#O*>T>s6nLN&nN;Ld#z2pD(?j6!>CF{Sa67P@~>39Fj|zzf7=z*jrlw%m2rEZ{JXm+UeJ_+6nVY4yZSG!DF^vhuc_ni7(P4#p8Vy6_E5Js%WdpC>3`d89pKczzRrd5ryiL^X?lHF{}{Gn_*YiCUZp`<j}!Htd^vK*8Orip;K*a{_rB`wn1xZJ|i1smCbpke}_Z9MadGB02b;<mO6OX_g<5KU$6bB1mDj?q@lUhCR7GXEO)zJnxc(;XV+R^$mkd6DQ@RfE>-O_6W?ZUP^bl&bi<3&+R;K&T1*v*T2fK&w@uvK?Oow_?M&gvBCGGi|;u82H6SqmR_2HJAZ8Ce`}nkmy{D}P@Os<C^2{dMTR@TEo<43=*_D*7?P*L@C*{BUYZeh!%Vplq5=}ge2pfGLm4%#+hfMRDfVL~q}AIf$DAjxu?*2md2V|xTWT;GgpwwSYI8^lunkS*poodZ#`L%dtW1n7BwfS0vCBUM4#FFM5CVlj+`yBnCjyR`hIgZm^}OsA*mVeu5?aL@-D~RgYX^YGzT8tKQMZ}eM%Ua{Jg1CMnO`3`t_~rulB87c@u4a~v6s7LVg8HAipzHRhr|)w@l$L9UG*v}B9y>)Ck;W{x@}1Vj1kteX!C1?Y7aSgFcz$V-p(4~!f7%c(MNd2Gj(wh1Pveo>R0KSV%U*`!rzD~)e)B#n<ph?#BN=C^K<PEol8*Qn=PsajckyM{9<GV-a*Q^X1`E8##X|ADxB2klHi2@%9=WbZ!q7@Z^_Ogm!BR~r6-RbEnnChrx=Uh<S4iULLYOX4U}AUq-;R;R?wr*)T5KhfOYZu^vk~PyU?qh*_++IYxVK18I;)DrdFuHOr-1EU-_lo!j-8uIi>X6St7k7rvyYgmY`NztpI?u-H24A_%Lj@#x*;h{n*5MGEC^PYP#jBuURx|7)qeMwv7HwWY=vN9qtZ+mGBT|goKddoiiw>4aA@`dTt^HX%?qdQi-8sQJcgSf7H1%4aNDzb*W)`KFx2};VYevEU+X^`-NMol$M{}hTCY1<p<qrh7Y~Hzo2}!29D>9{Pv6EzUNr$oKFsMAB;s$KJG*GnyL70pS)3{pMsC4=qoTytkoQVs!y4)LV|073~wU;6W&K;l)U)XIC7JO8MS(~h%>0r>mNxxz-ba4ng#gB6g4G$2R%&6ZWqdQY{%WX_44{OP*V0G%ge<zxTJ6KWME3=s1ANQ`wI`c%yIv)q-4Nll60`(KnKzveqi~foGuMH-xa3XenfCDJFJPU^2%)-0NU<^KE7HI%(!Zi*(F*Qq^XbgxTUNx&pwG<+TwquQ@hgagYrp}VNF56i2x1$*~?vF&b1};e?P>S)O0R|mGlDXS8l(;u%v~~nnkr@y4@VH7b9DbL&a=QN|UK4pnmu}5BTo52{8xIS2<At>|FhRgynL@cIcTn`{(O*=db}29_v_=3~wvKgPgxm_AstP0lsHa@F$>Mo4SO|VIt~|N%-~CT?x||=AWi3Eyh6RtULm$#07atW|5EJvF|ptI|Tc2$I#`6AhzpBcd2u^cCHBq?o%4Fh6m$$I6H2rFpiJ10=&w7N4QP(&6Ko8QcbvvW==_8GeVShP)@(R#tu970s#O(h7o-|fN^q5bh<E*Xt<Rg%C!$|5d4wlDnHM@0hF@hl5p+;>+Lk<1r@giOK~@RpQg|qj=ibm)sqnyc6KCN=)kTd<t#}mT{TY%PUB!Ijh2SojB0=i2Q3=btvF#if4CuM>BEDyMtcuWCH}){jif`t{m$RG$`lV5C-nP0$FQTb5Bq3LU>{-(-;Z$gGcTI$l2~AHOmw7IT=T*Mlk2sJiY0eX*M=Mg0dr{i4D~n?X`qdocJH^mDwRG#37ye38306BN&V_;sq>*ci!u8Frr&tbRLGQMTmqv1E`8BZy5M3sBNXV%0uq$}P633k+9fFzQ51j;DahfDOveGVP(ue+%LImD?qvKvWVhAt3mmTFa6{T>GRA5YM8qo@>P`p1N*=v<M%*}rn9vz|3fQhWQB|oD%PPl62d#*tCDKZ{>~xlhwTs`3*CN6svDGDOETrc`mwN#1k-;-@H`J|0*L}9Lp{e4Eu7s!>_o;srbRrRR5APyP-8ErOi%VC>?PtY6WQjjF#zkaoGS{|1?1)M$diZIg34XmglI8Kwk^ZEqqy47P)loQ(A_k~v9N1y7^E*<oNZq1tU=f}%3a|(zM1K8>j3KV<E27o12mo!h2rIS7tVoARi_C*sMA%hBa7};mVp^R<ric+Dl__U<Dy32Nb?Raz+Z8z6v?3#)&R2AWpOmmwXDDY9%jLE!+PHY9!>6i!p;>;fH_d;c`vuY?VO08eudnm?8w_>|9m*ozkYXrEdBaf+!nbMi(T~aE&_mkf<Vk7_7M@hMebqm)zEG5a0zcMhbVs^nwk*l*Vi#uayN-yt;6o|mr)rC47;N8YF-}{k@(n^3lC&(Lv|(rwoZG#E#}+h*MtNeQgfLuFi(nX{Ua|XxO>LL8@Z<Od;4_0h$_N^Mtj0U@kZhD$Mb_r}voH*5%Z(=T?4^-f>A8P(DEZ72V@JWMnWY80_f{*B_5uUDBdKn|dvIFFhP!v*`ReE}ClVCP;bQY12`?Tc;RNM9{Jpg{Y+A{`1fLHJG3O(r@5V8>)^R8P(74m!AUUyh8FGroE3Z5Z(S0;8W++(gsS^V1j1C`6H|E*5+7Cu1v<eQ$0_u0lqN?R{=xfj*Mo!oZ2pPYbEKGAT3sa-K(L<uP$4`KVR*A)e)zZt-My25MolFD_1*@XxkbRk&bh6Yiy6zwh)lH}Dn{q~X@Ijs#XQA*z$>b*z3~`mCDix-~EW+yfNSWnAf_}RL0)++oONn&j%2GgMR#XP@gixS4eLO(u2hzeU4S~YI_#nRx*7F7uoa7u)i2sQqsMn-I#<w$ncuZjWr0^8tlb|cB5CJ!pc#~YuP#F+IQ~tmpFPx^xU~uLPY61zUfsvboS-XGT_@IJ|PqwN;H`*%>GGORaNGBMWPT##c<X3vrKkkAnz+Oz*GKxCB4wn{p&{-W1?ql)*rM*G?13c*l?c-HP;g+rEg=QOL{Lb3Jg|ae~knt4`;WE0!xj}ep6e9{fW#$V2df~Dcv#Wx<+h)UthJvML#ZS2Ya}dFmqM?SP4Hc&feWV&}5X+$q;S{L2hv@znMb<U=G4rgIZxSDU9HM-gV)0wkbC_=1nJJbtiWB6{jZe4>?gwY`LQRYJ%5p3y^({1Oqp(}mZA9`Ry=h>V6LOiTo3Pby#y+LfZ$Irt&GbCk7k}6Jj!)^E0#&@U_(9gbj^@J-PDWH|{}u`-M}?rzqJRrR`LePEj}r=XzKA47>4NY9txcxPyB}e#(M#E30k=^Z4AeIYnN&RxACfRenlRlV6Y)49Q(F_;UnOTh44i5MX_0&wlscGcy$eetlLi~<miiLp_^pN{&;V@js!pR9lfXGGu2NSO6<a@}FD;koWjTnK;Sj?{?1qaIm49r(@9cC^Ck5h9g`XgKug3R`r{Yr<24ZZVea5J$7g0`{X3PVv8KgnY7`33@v7<%YK5pU#=f$(!II`-@SoadmwjXjitUJClBWTnNPcU8b`BHf+armud7<74;^DQtymE%v{k)j{>QbBO{mm(WdN}=-N#et${Z0*b($J0@D7HBV>EMOOyjb;~+#}g!8>=@i?CUUpq=ft^y&I|j#=;4ubBcSk1|A<?v*)Ds{|KFds_()6Dw3Kbs>Gby6<W|@<f?_w(K;Dor>tXfGTb<d>8&T5t3pScTe$+cRk&{URMl;!PGZ`^Z!S@X9oE)7-iW@c&XjSlcSGaF!QTMai+EXf23BQL0$oVFu`t4#BZWnzZWeC9|BUR`+G0|dJk5iVQD!ua3#&g`D(mfu<inQ~Eh_{T|vkY=7K)chY7%2rYkJ~|EJhDPLR(s5<Q-Ut0&zHZ9<>71xDduIuo5?|2nf9d`AGv|=_R}8Jqoli#oxL7H!T(>FqG3(tRwio1Gn_F(GSSEf1QIABmn_B2Bb=p=w#f}1x7#rRsWmd21Y}^}Y!GMG<`r-vzD=l(c;yAXLAL!(o8h)SOek3O5vHYi*EAT8nxfqzDw<B{g=Yi;=k}ssS&RqxMF5`$f%ekZWKcmzQCnwpgsGZ14tH6@#93A*LR530>r?_VmX35=m_;0JWCEq8<FIV&Pr`Rinh9tiI7JO?kYQhlf(Ifs3ZcrO2TYtM7RQbq{TB*k_IJ}#=tS|Ru;$Q>5J}9!*aOOhiSw24;K5)n5)*n6vFLru1=ME1o<TJE4nH*~I3vS=jVdY&ed@WXtB|}_<l-?qF^?vu`iZRBa&W#VkA4<F*+VnO5<H;Ov(pgp962OK|NU1XLYi5`6AAm{9R({dc#M+}pFSd0pXZ6_#b93NTi}q{a#=n+SVL8gcKnz}nnI#tQR%>UGRyrsuyQGSbntJ946F=uz-8_RW4fQSC}TVnv{EI)GK2%60Sx9imQF(9!pXB^Tcju`86d1jznReY*OF_GH&AR!MPw}^6U)KjEMP2;FV7x{&o1sdk#0akP%xjSi^dE4=fa@{loU`Fq)EG3jTHv?Q}yX7vhUau&lGp^0GP#&o~J-M0<ug5!IfhjeOU-=4v3OCVUEs~vZ=e+j=H7Wc;L{w8Vm=q1kNhgHc03YRZx=<`Jg)g3#TD>0IbpL=%zH^hzN6oBDv~-pIj9guh*LNVo<@e7OViL2*6GtO1X%lrO~{_U7R<~`1^p+`Nz_Ku5(T^7Gk!0b^2(=5fW>C-p@HlM-mR}f-2_9*G<vJFq+il6y>{^1Vf$Jf}oN>Tyv%9l1(KQG*Zvh3=6c75{bkj=TYam@w3Rpo))Nuq2dF{@loyHtK$OH`XE*{?|?u*RR8Kmuod#*930Es!bYkoL_#=WD}_Q9ih9oF<Za9>{Krf{qC^8O)mbDnD`-~RJ2+^{$Nv?h8uC3J<{fnO&c;RNU`FB&?5Zb{egkf=ZTOc<Z$BW%7=O*%yqMcqRh99Plp;;meCY%9o~qRq8<S5pQDo)uW*6HokPh4tw9`-s)R5m$^<T*w7}#*;dqPp6`Iv4Fycc{vlPe88;&T>lyB7z+dN!`-#zY?5kVltcSnxiYv?bHzEZl*Uja&n{TjC0I@`MoJP)k7Al@Jsxzm9OHp0`?lZDErSQGaK$1B!$P#YMtg7A{BU!Ex#9BeI2n1eywmL~y=F=0YXqC|Gp5M0g?X6?n-4aA0yG7#MDYh4Fn|@LQ4ve;qYdV{K0de2~XVp*)1cPWgq^Sbn{Z7IsZ4<=!7*pN#9N{@x`88ohPrI&2cg;gGp3P=yaMb)vQ7?kYOFr_@4*S~IM-BCh$7+e0m1$AALHD-S@3OtHfb4~6hkQwSLz!RK!`U5=xRX`(idzKepebFmK=XoJO74Y2F*?;Bz+Wet#Pe8P1XJrCZ_N=w;&738h@JJ}5Kt8b3J1Rv3tW_)$A@H>R_=KvRdXW|f8d8QS9+M(=GwUGTda%yuig4ED?%ne@O6h^elR0u6O#hjBEg8gCm$hgt)HMRg7Kym){d10^tt-NRobl|X%-xU{Ba@vm2IdDN}jxl%z)a6r!2J}*A-&N^4xq&lLF*}rN8Fy4cTpDh(XFP-|>)mtmc5&GesvFD;zkG;*c~Snv+pcGtb$DB@(3fwogB%MWO%?u`Vn#!5ngXO0i+Nj!BjH(U+#UN}3WgE=ii+4<&Jrq1pnl~tcSOa_T^b=)4XEGwhP^iw0}B@_!|mvs`|~>!1iXnS$ifl?=BXjSjqiqG0`Z|%y2<nT=+7{A4dz1NIdn2s{Kegf1jdcoEC!kCvTR75#r5EW|J<@f2RZ@1?_W}G!W1IoLc>zUr=DCsV9rb5k?^gS2zgQa?X(ji{9|?3CA0tvD00Yzz#|ly)Sd~z(!OZi;<<3h+xLS(yRO9dwV+P!-B7v-OOfaf#eP!C=xb(irTZB1-K%Kb?cJFc_a<+NkXxF(>B-fP=^UL(l4+aKKUI*p2(fwvq3ss3%D~j6;gy%6m^mydi`Rgug5Jaxy19Z6ZPa9_qXWwAMD!1?P-8yQnF@u0quSe$z9FeG)DfLnxx|krl_1U}|BFKrI<&7uV%Xm{lQrYO``!C!9dX)H*WL0;txaY&j@v_vF_@095~Hgw-cE=&K0fG-)(=OB9gX-YD7{nE&;<E7n73>Yx-DN2Oo8*AB&w1#UZnCUel`j|@o7H(_F}c6l^To@$-C{bKR$9%wM9<?!5Z<Nv-}0`=Xd{6kS~tNc;Q85i3&}@M#3Hv2i}!b9q!2J4_DD28tYY?fR$40lfg5+Lf@&@J)Z2y`-CfdQ{~y#Rei|SWdnhWnVF}>AzY@C_XZSb7A<1dm|eMKY84lNvyBy26TOy}q-3<=L;^fSQLTSFI>qoY&xcQ3crzaUcJ`}K**iyRn-V5o8@%=<I9@n|w{@(a|KdO#$eD<p4>V3yHm@c*Gcv{sP$8qVHMT_I_nRw9I4>>%5U0V-#^l#+anj2^nif1Z{8P#z5?FGq10huSF(Kg~>@W}m4UK&7&+FCD%LS>uP6w$<$uUML!ys8ja7O7?8K}vbAXob9_N8YfB1wRem;6g21<+j&98}~sS01M@aJs|jomplMzyQfejX7DP8z5J^j=`v=j{3id^ajcVXbAlCbU8aZxjfkHHmTNeZ%6y(R{H%)IA5t^?;U|)e?R+`(^7w2e>l@y*i*3V0}yhNFAjikqPmZwzNX`Lis1SYjf4b0Lp*%D54}JnQc8WBN<YDa*Fy1M$y|Lv$JDVh)T=HjSIOFd9pC^F6*3JlZxN5jr%`oA5Kpf1>tyIOCYU@*d6DH9OX14Zq_b2rX`8XP83Wtf2lmx>jl%M|c8*y!0w|WmE2OLvmhLaTqJvCyQ4m7gR25Gi`iuro<wZ;ej0~i7g3%39?-6b7Q?Btp7TXTq*hiuQ>x96~D;Ka*RiES=wa4`zwC|Hh61#kyCcjR!Pe}R2Vu1wB84{@Yz^C21H;yjCQ-*f2yMQO=IHsehL8yM;Aa;MtzQK;~-47zAPcHEd&$Pt<%S`}^77lf>cx(WzND9&(cpf7}2Omhd4$$g>gY7`0A<!p6u&M}QLWwkL-)`Dwtdr)pd75PR_PL-Dy0?tb<)C8yR=v}3pGJ9b-*tf$Eo<)honEo0NQ0;Fz^Ngnrr8_AhAUz&Q!f)iEh4Hp^8`$ojC9-^h4)w?)QbJm#1DnvudTIyZ3iFO;B_O~?hT?YQKjxT&7|)5N__upa&Z;qDbJvL*}xkwT~kty1~P5`E~-{yj0`le*m5-lNwuBdrDJR(Ci2ku*qYecLIT`&%DR0OMpC#GZpWCu5Ehy`$SNc`hf$$9Ou1PTLMZ8Abmrd4Y@fy~D^1M~MSN(`c~+rYeqDx{P)=Zhou}-5$V){wI7LnAy_I#Y21*a*+&Mqp$9?lmtT*n!1L<ovTAave&E{!0F0(is8&MjK>!#*_?oZ^rvZ<2g-DDpNX)l`Ggm9hj`nQo#r*VVC$!_3}S}%^_4ujm|eIcr&Jr~>t<qClO87{lDpmHWPwRdrPyeK@ClBi#U+6ZxGfj?fG=`Z|K{mn<+OplI3Qbz%P<*SMYwQ6ncQAX4*@Rocm_d{_(FQ;J1m5ap~e2htw^;4>$qDJ*}?;G^>u2r=$Pk{fX6jT5M`g*&>FoH@lELm0IRehiu@8}nbXQ_F>cV`^_f&RE$@$JH)0Jv49lEJMgr38tGq5nPC+JiEntZ5Y}Cz*kwvjr8)c0b^Il}F>G)=LMDmqAsC=Im-(Z3HnUvjvq=8Es4pH%;4YTRonwMPpzZ3&Yp5b0I^}lTmEkwxVx2s~Pb;Z1?(zKo?RoxLg!;lJWOzG<?whRA#izS*cuM*~j2Asqpy#MKR&i!^Xp5u~C=OVpCSCa!lupqXNK-j>&}0x(OGB+74*%An3_crv!imSu#Sm{@0=JV6;iuo*)vdcl}_#nX}gr&d_UW=%(d#g<nfiIlFF5+nmvdC3<kF$1Gl7!HQW7fu7nF8;|<%iwTorB2)YE1IOnY%c&Ql|KT6|=l!t%(fuf>O;nDP|KmI|p)=ak5F-yaqQJvW#W`wNCK3|TsM1Jl6^unu+D+tx<iRbJkC4%Z^cqO5e>N=3BQh%fF1XnXs5x?}HNlk<wKxxU-5b|^raO2_$p|`H&O^oL3J*r{F(PbOYqF_#ri(GPe!;}~jm?B$;fsi2T-9_HDi-yULnUnTD^d9{$fZ%m*~QXNgHSWX-t<t+Oh@6F!$9qa2}y8Jv>ib7PY$KS7>HBAnKHL1RreoPvA0E91gd2R354HmCJL}6m{2CzKs=w43639n=>K~=PA{LDDFK1dRWd+jQe8Numev3gB7nnfP|cqj)cMrV(93<i>SMv4q&4bxxZWyj(}M>oKVwi0U;)p?K$8^d%#U92&3zcxEVu?z70Jq$VcFheBB;k(i&c)uHHn2oe8wJRp-jM<*T#_>?@v~s4s{1$d?bIq&kH!4z_1sap-~z8ThsS{cTt7njHj>K$|54xuyPoCx(Dv2uc`z7h`y83@pQLWvAuwO0GF$k5JRWH)=RSxCaor`H)rQzMRGd-4wD>CKI4AZ#sGf_<n#neS{2>hK)<$S7r2Pmsu2l<Xwb){xKy(9#h4d*g*)t{N%imF)%u9aU=0Mzb0{=mS-ugnRYE?<o!5@4PWg6Pr!6gT@lz(;g*Hl9R_cA=cA%U;X%n-lwMm-&k7?JZe2bQ2PHeSg)u+WrHCndH6l!Acoen2tidJYT;#|9&>@58S;?dV(CM;;#8gsy;sv<yFQ%Nu`JB({%(aFvC1&yL{G^gPU&4--qDYD2?j0Mp^z$8dVB}YocYI}_8349GcJfsG7wsRJr;w^6cg{@ZUYek*jk#9mJDH_%UbW7aZqTtHZ9FW0;&VrZafflL;6P{vPv8yiM;^EdJo?Iex?H+_tMC7oqusgUrFj0q!=Zna5S-dP0mWHLWBbp)H5S4F`E?n=8<UAw0sJy635D@qN#B}xo57e}Q2MOTlpdBcm7F()j!yNN4i5AYMk$Ie=>eaMs?nvzthjAnA9#|@qD>t%cgz40SJVHf6lK1HC2!hjVfImR`!dL%wy0Yi|BfdnR(%y$FDPFA>!xbrQeb_^LMU8=bHd*EeE-Y71gx~QA*iz_Q7gVP3;?3nNDps;ush)sZXld^i$d(yCNnFa2KxH+^EN|IB1BZkst%#dIzgnyhWJ51yz_PEfUaU>H9_)!zolOdgk$~5}QlT|Y?xLdB)t_09r}RiRF}zcJ_x&hD&AX+Ei%sW=V1^g0a8RCeu3~&)n<BW+9%(KbV-=B>L?gl)MEpvoqCbxzW<ASQFypfEXgoZ1DGBEBjzE8vx3^su<`sMFg3A}b+qo%wWm)dEE`bzfZsV+U!@kGJ!hb8TeqAhJ*w#vnZt#vfzw7j)&NZ?cv%uQAIfd5b*Dhi1{%M?q2AsgfY<T1D0d54qD(atar{Qx0<Fis=sUp`ReZY6{_2gOJ_QlvwplI8AJsl;2{0F30Mn_SKj0f8g;A&bd?imR<b=W+Z+v;HynbZpAG2M=)D2rmLh*7~KRhMCM)?SfHb5)sjagcuFdn%M+fsPCt-r-XKxE34&syK4e3dUg-;;h`OzN`|a#xAaw1GbL-h7(P%lKMnNGL$==(?heI0w=i2c+LIz)sWN29|va^Kq_LKl){ZL0iB}bD&eWBrgI%0*&TDJIS(f#@$rTVZgge?)t90i0Kj(1WUC3|P;7o&yJ%$pgMSGe?IsqP|3owYw@{OMBbTVtu_~Aqo3F=&l~K;wsH8ZWxFMP2l^wfdao0li@L0<(5*$&f^@{1`zIA_Ga;a=57{m%~EdXM3X#y5i$FRQYrY_>><EEGbxSgt@P}3_r9096dI*Tc-&)TQ9lQ;a@I<0i`!AO8&4ATgr6mAk7XlkY9b188qk*jgE0)%IebK$%Xtmj7i@^=rmZT`q;=0&<0{`tlu*pP$<{D5{o<rL|x7EM@L%fv@8XZv6w#&!t8$Wg-n`hH_?lu=_yS0A9u1t^@=%lK6vI)aMBbOqNyMx*6r`4YMpVh>1(e6`fsE#+E4#FR1xqY39Lv)HVFX)A3BSXa(g6gHM~Leysi7{W_)wgnR^#7l-ahr<*xbXF8PTFm3#C}JNih&4~H@<Xw48%Dj5-5kU+I5<a%r5RjX8oewsk7K5(_Y+ue?8N0>8(J{MAW}w)L{+I&Mmp4IsbPldX(&;PJfgRxF!H?$^qDt=b+g_U&nlx`+*lUhX9u~TG*pJ(J5!uCviAH1D)S5PDL5hO0tPI*b*fU1|8Wtm9(|{7!&yU6E_(d~Tn%AyMFyBMkO+Q*PN(orS0`S<#etPEuL#nIQ-^zt`E*CLI>EaMc|J7Sz+hAEnM3OiG)IBmhl8Rl2fJyJ-fALY_r3p-^qN!7Pk%M?!62pNG#fXvGEk7F1WpgjYky80n9e--{+)SHH-L5)8KCbhSZCdXf3q-vd5YWN1<jcRSV#(R8%U2j1vcXVYb|a8lZ~0;fPX^&kasDVyUN1a73QMfMa)0>j4yId*y$f+LdT`M6ITXPZ4~<dg5AP9PtKP6qun%{`=ViBX1%@zZk@D^Qsqni*F3P!zTvg8CTy8r^ODsy4~y>kg_MyNv2}%=S>^ia-FmI9NwpqW&cg-(a?e)9{v2cB+^})%KlGhPS3(1zVbAby=$+~~N{5$nZ*fJ|np0$*ZH5x3FGQd_NOFUECL`7lYL+CLlt_>Zkbm~;7!A&)=rWZ`Q@KTc6ivE+QyhyMK=CV4{aBx_N8i(N{e<IskJ7PmQS5ucq<%D(DDCWzM34p_Q{P;8|3EoW_jh#06b4!dam-TFPB_M8cEGEPa$A<rP_F(8X?tD?6(^`hQl9&S4Jacy;R;}-^BSG<I9kD#JMBt#`fGno<*HEJB<|%}4z)Aw`;;n7mkDUoqlaQm0GIeg(EBGaBWeZZapnuX<rWfmK2<XM!ll~><scKp68A#*&!j%g(`y=I+%6Ug+`QSMQQ+F|E_5o(?~<h+d(So;I}go%c6E`5lDseLE5sfzYxqlP(o{TBEJ%<}P1d|0&qF^hE<<i@{UVjRj}tk+1KNq$x@0@ns3n1ukrV@-a-&p}!5ERt>;3P|YK+9f`OSYQ)o|yqL|j4sF(&p{y6sx5r~+jdC2J5jw~wQsg(QGRXxK0S^s^EH_-_IG9ss!vRSl5q0c3AusRBIny!<z?4<%{+37j4J_NYX!>EE{eofamoLp#unDj($?khm_NG@xL`2n9_y^{_e%=!nr9Fj1cmG;hX2)%TuYL)-GUH%6oj@<UTKa@r3(u=75RY8(`>vi|d6w!}B_1EoB0k+L#TT7i9P#}iDk8$3^Nxy9zuPbfstqvT(5syz-u{O)!Bv;27&YHkO@99MMCSk&n}HFFw54bQVq<{hDN7mE}x2^BXYpm5kHmzaIp8`C}iee+m{l|j%@^$DHd<ld_<fw`CEppl0mkkY-=Fn_GA_6HD;@>5-yT08to@Sn_5zsE?8qM=*z+5g6(77`!g++B#p(Np-M*7f54)CYG!)hYL(+btWP4s>H)*z$K4pipnhT~k{)#t6br`=>0nit(=vZd6M=gxEIOS%GhIeoj4__jtLwRa5iqTWiPUn6J7a1+)z%ExyWIYz=Ce2e`l*)uV3I`%&PtI&jhxi;Dvk12cM4un~ITg#x4i1Yj5<FU2GY;Q+;d$6NBF*}lPmeJ%As|Mc)80fHa|ch7(VbN!ExL<F1aykNa=n>H?Effn3RI3~f(R}DpUd80U9e7o<(HWkc~9cpw3W+dAi$TmFURJHc}4nv-=1b+~VHZ*1Z;j>EDv;occ8IF@b>P$71woGEDp06;khL5r_EsLf7`u8kM4gW;sN1j9ZEsUFDoLJuE&PhD1jv0BOR#3;3V{M%PNS<k2x<p1B)l|nsRoiMmh+oRfEMEYcVZ!7f^MKGl=YmHKS3GDkqq7Oa1!#C%b9&qvZ<b!Ic^9D`l{hoZr{}-{8hWaN1QFF?Z*(E20I3Q$v#UfKGYZ55LbdS%L4K`5;<Cu30aCrt6XGf^4OEzP?TSfvXR$VIF@7?xx%;mi!uiLpv*~(_2)lQ43M3MI62x|(bx1MH(MvbqV9$5bQb>#`6u@JT!<>Fa?)#rw4-%$G2`~*|D3R=bq6yP;h1iV5hDgB9{76~GaVJQv08?QF(Q&1VHn|(#;hGg&h}q+=nj>Tf&pL~l&r2ceRM%**8Ay{Z-vPRDeg?PU%mbZkppM<Z7raf~4ftpJ;*Ar8)R;8K3C+NKrPm&!1&?Pfyl9M^kh)(V9lTR(oe<D)r8@Y4Mq5+0DV=JnHFHI46zfl;FCxm&TfZXPIZ|Fk)QLlA*cwZqtB@8PwwWAQv7&R=M0l1RzLHd$_73D)=?`mJ7;jT7QXa11Ehc&V{K&s!Rj@)-o(M#`4motHEYeCO3}6VnOX1r|p@wp9fohf~%22|AsSiR{1}als0S*S6yYMISvcSJ%Y+2~qM}rvU&^xT`U1~8KWC=sShPY^SFQJl<s?|d055_eZX0Ye||E9$O+Tfto?{=Rxc`Dzl0;L$A%mazdI2eeb?>iZh*HJXg`t|X=P08MsRSCa}S{%Qm-G~8B1CiD!SN_k0{zUa@k?&{YEIu{22rMi3s^Q^mcAIk~IwYK=sU~#21-00I!_mIt#jIz^Ah{mL#lZgu?qLuEJdJ=vozgtuXN4=|kufr*6+!(!OVZ6C$0^7!;vEedx<crn$=?kF{X>N=A<E2>x{H*^TD@n<==o^lF}YOe5lbqX2VjIvTO9rM!ut7aUu&A|(c*;J+`6<hZd*<rC)Uu2pOe)D&e7LAlcbLMkH_pnRP(N@ue>1@)pidW)uYX#<SmVA(1lR%OBfNB821#|FXgv5T-t2UGU&Ad_R+Y&!yh3H{fx`FT6kmzzpE*XVHTC)OcNX8Nu}4w+^6ZaD=L+f<XUXw=N9xSxtz=(kA3UC!YR6A_?P?@q?t@&Gst@1oL;R8^T}^0T5xz|#i{}iu6T}+#0U9Y_Fy3@<8V%_NE1u7st#1E7^9$-7h?nG)hJG}AB<hekh%#P6&fdVZX@U-Fb#!<(tAhovp?;fO#8f&p{CXXB^M)x<JVKR-}Ub<1U`x?oOomqp5YLbJOVQs`hAqZK?56Mv+i2GHOwCmmQiO190=-XDt2=gRv+50zccZO&|N_9=TLelHm6Yq+kY~Av`(gn(l<Q_fHc?dgPZGMD`X)dAOjy16dHHu(S`+lY_$BAqR0QIa=--FgfC4bK~NaYAqCGy9Fl?rYO?bgCXn+|mRP&7s!?>0my?W)X34~>=^Mvrxi&AxEB(z;>f+t=1NCj+5FyYB{U{OjnZMgrFhI~3lCJc6=SM6PuydFQjE6Ogn5|c9)|(f5cS;Ea_)BX;m^c)a%r<pT)(nK|oR(9Hag3snZ~3gsFP~B#WT#7IsANSzgV7~>UFD(choUq((W}%45&Emz(q971*U8L4?ox98iSvXYO%mJpeVP`Dbjz9GK$Qm^=<v;<0yd#%lMgniT#oC0l}f0TZDoSIbz9-!3Rw<WyWNBH6(w!Kc+Lp*^}`AnE$4HgWc|oqFq&f#$rbbvOdZ1DWh{JG5?T6Zzn+H$8uv~T)I4X~JaSq|jGWTU4ljLR!07}F=SfmB_eyVCA-iKIoVmvndpkPUr9N^zI~lVd6UT&<qIHP3JLmj(k2eVU|Ij&s#^y=kNmhJs_2|Ua@_9+xCPV6y$5SFD&Z`Nzt(i8`YwJY^jRlS_fLJ>8<zy$gbdyCDpq%ISIQcgvAqyngPDIECdzNKNfTW58T}+XzCe0YqWCVut=e*$T3p{MmnK6=krtgSXua8t-xSWr2?)=B;x`bL-jyb-8^7mnMl`LZYPhb`d&9MrF#ztLxnAi$sOOfh!O+mezxg9YnqP0g=PI)%soW1=z{MdpYv^&%qQiH5+a3TXfshUZxW?e%_84byDFCv*wIbpoGV1+&vDHU7Vd~`G+zW~78xgkr#gr_?clwn=V8Q*=`bje*=Cl~hSSx|}>o&3(;y=dyme^c?YbX{WvypyXZV_cEv$QxlKBj|Yco=h#8et4J9W>PNQcSZ2fRdAG$@0KktBQVy<3AU1*me-rza?P8EtWDUy(rJq7brF3hlL&4;J(-o3BU>&l=J>Im1!7-LiY|Y^f<3ENL}f_ueSzw@F%Vk6kCH=xg70#>3e!diX_Uad^CQ9QYLry^Q%{_bUOPL_Qy4FK<hV8<6$}7K4;(7Eg#3~Nrz0e350)y;Si_x=XEfQiV#uDIklp@sR(hAoYDEuvTvlSDD8rYR6*pw%ZbGD)gi3L!Ax<bF4?x|RVRG{q-a>KUbETL~&|1PbcISk=fPh=W`@|A@0y_1}&drYZ1-7?rO9PGBJa-KS{8;q1Xk}frwJfVGa}xltgdneNJwY+Cp{$@$MocsGKr{71YV;Lyvmi4pX`sKa&(vyL7Gxk%sJ<Xro^0|fAa1rCNqQ3cZ8mPL{bma`C{`dJDAmi8RVbHX`Dv7qlL(`DI3<|mLHIaF!aA!aOY3^_dpA|Xg-83KM^!Bj;KuqXh@F*yI~MCN`pGWv@4Zf2iN6ROzlb^!!Y7H6&dD7<QxG3dC(o5jc9d86+~yNa{j<VZ%)8$Jyn3{dOqkkEbEiqL{`>~uvmE@V8DZU0`2C<74*JgtP^Sf%F*;Yi(<fEZ%;8M+>(W(Z=RQ>f@1+|O6W_~@uKs}#DgYkgIL@davpIo9BPu5<9|?xFZkRzjoFSC|9aeH35RT|z9V+QalzY?0bD?2@+-w|)`_KBUTDb(Sxo})%ToMJ2KSaGHHps*3fc2~FQ|;@XKSX-<sF?w>&Q-ZzJCW~(DAZW3$I9hK`g=C0!P^e7WyGO(aItvciO@SD0lEglKZy`i#)AAz6Sem6$n%cmGT;t9v`RT*sfA+pv)xCBa=YJ|ZwR6qyQ|eS=T|m~UZ?Pk?O`C4(JfQ$>1BFHkin7ha&2`dKouyHV&(oeR~X&G>~vysB(g1W5jNl{+>DzaU25PN#?Tw)GBLRRvfWW(JJZ3+AAd#^^}aAuuYda&zu)GZ-_#IqTeqWww;g#OVgLetU2sjA*NvBs93xH?vG?*nE`N<cYuN0{;CqVJOn|tB<Md%*iNSQ(6#qy%k#Y%T>hS^kk*0uVr>Gmh9ocoeWXq}$|KURw^k_EElQT)bw>BA4FE^!!KWLuTm=6^AOXk8+jk^=aixaD@7Y{3~p#u1olrBb>TWDL^OPj#A67kdg3qs1PK#J7;fv087L__vr<D97IA&gS>9<78i$xT_CGSe)k0twxI*a{5GMs2@)(5f8^O&mKd8yzK;CK`OM*lds2+7wqb_E!dAyQvW~l3vAo*nPjdWss;(QF%_(B#O1b)t=33y!XB;>5J-$PE4A6qLN$J!k*}R{6+ni+^*YpJ9MRfIk;VXZMq%f5s<`~942g!*#nO~C6b!5->y)>-A7Q`JpYn~Aa%plwe4nK2C-YufLaJ(|EzEjh3AEO)bdNekk5BlBLfT&J(%mhh^HR&D<h7^1062m;mm0Wh$jxnWSSUx6V1XeH+BARP<m>j;-n4BI;{7R;t^UOB2KzF$U<trYPzC!z9XeTRxFad^!rfV9yrI4@olaHFZXR-*RvxbKXOdN%ka&%$I6!53$$}607_i1;a8kI7?QLG>_{yrA-4Ih*Ofv9J*8M+IerQQqVlrKvsC8#c8nk1msT_7gMop%$=IG3Klz;C`scK^vag3a9GLK)h4v;<GEbH>*Hr4CumadRJ~c5>7$`DVYM4Y`!srcGOF4Bv<9)z=?!a63=zS#Bw<MdB`w8ef*w^#<s+9P+DEP!qtwfTW=3ExsA^x#5yxE{MnE7xpSx^Oj+)$;#bSz=%i94T}bvip$lAIIvgbN2=WcJw*)TbzA!g1=Fx=4r?Qb%hnzQ{lSp5pf!VEi6(lAk)<M=BgTKs$5Cjm)i6@VqjSrIN=`O#!fFkP=;ig+t33XUmoV9V85rCY~+?^v8~;g5t%m4Pbw?0f1T`%U)qDLE|VnGO^`JFr`Zp#CWz)vFg**3J5HC!oIKx%&JuLtgDn+D`?hR(gMlTkwJ^?-^KtYQ?(3#2o5@T4I<vbw1~yu9q2M?nwIb$n$TWT5#-(Iz)899?=wWFktONHmd?0m&l?A6VWc>bB8Ik}zt<4Mp%i+UQtyE}3wjJ;PJpXq@Diam_>FNFZwQ;!udn8LLw>6?rHdUj*ytzmcaVeqCp_X3b+KCK7_M+3P(y#zQK4`<!o+QM;n-ri2Yd;N>`{NL{jA8|{$?7``{Gt$%$_eS0J7y@WKY2opf1dtY^f^Qr03Y(CVGD*Yls8E8I~+6F^%wQ9az}8NJ9XF>?@u&^BmvfJg-F`xrE?&ly2O^s1!yD4YS@fhHe)QL%Z>v#Jo*ftW#cy<$1Hv2jy?+n8tT=cG!IKB06?UDb0yW;NJBP6<BabQxPEo&Yw|&Pc%k7!*DATq_#l^PWi9#^fUw7>Fhd)?IAq@rIi8(zB%^yhSv%NC5ng6^9KJ5IF9mrac2uyXbPV@;PW*GSgi@{Cmjmmc-p+(K^hZF`V$FQYtBaEb{Ln*Ee2TVWzIIu%7yN@1ypv4){+-oC|nHO5G?liBxF{{UrN<}cAs5{m-Fn?2^cSSt}}-zt-c$Kz_mL8SdV{YFNI!EVnBQrV=gAG0ooN0wYTi9M10J`h}BA3=4oTA|J2wq@Rt~72W4-R9>l>vMHyEBTFOD{@5E(Z$(sb;?h9Q5V*36cykh$6RLwszioJybexPdXTM~o*`U*j9T%iNYHgTJAHFpe;BFv6Prm9&#3JGLY02~>4z9&@fA?sWExRcpZwKt{ktM-eqjtF2~Us{=E3ej!wVj+{$1Qx=$HTz9=w4-{XHgcsj-q+aZgDiHE1`5*$!}6_3Z*4mvHOu?W_)W3*_4XE#F?u+f`e_qgt{>0ZEmuP(6uV+rp+afkoh5E$MR8i1MzwPTQudk^O>--^cn>P>;GF%H06j5{0BSU?H!|P}-N1#P5e*0+lvHp;O@(^*#ex!(3u;bW1)uLhb7PNV$t&0Bk&6I0d7r0zgG)*@yJBwR5hrp<Wl5=9c~d;kt&LSTUG!co6&%~l%I*wAXNnIaf16I|(8TjAQnJuScq$|c<k&D7;(5aRx|Lb$sACmUw-kctY?YtK>7;!Nv!(cd6k0C3$1Cipyt@b?$h$oesF@90I!`UKl7<IH+iT2O)58Y}uIg<kAZj=9lF&!W&V10xT=O9bB%OACjUwHdZ@QXeaJ$O)+xIp>MExV-lhM2W@r07W;aLvjK9*=-LJ}iZB!<O`y^K|L)sB^J%>1w=9_!VoXUYotm|0e(^60No!Sa`nhd@t?sXn{Bw-nPdyvu)<W<0MOlF~6vj=wr%HT1RZvm6%h8}^<U`_RbPB#ee`@UeF#OV7swkLq@;rk}r+>j&Ef{?gnTWI=fGs1bCifo}52^rSD}1%Fn9C;utPgPpkC0SF6B6P{}+z%9z>fDbFrHF|yf44EI)VGv1+`DehW%Ua$UAv?8}mkv3rzi2U0A*bvODJ3$SSmQ1B@Y6ln8|&F*C!v^Z8u~0T0LIqnd7CUtEYo9oGH3E2PI-GwIu;82dKD7SyMr@QSl_<bUk}F{0a3f_-^PL4j=u@O60+hVAaUwRBA5hgu=zlEtb`2RsCqD>K)RWIIWI7q5&9HLM9jw=0khrOLi4jy;r%Ziy0i7{XDsrCnJMgv>kxWktR60wyD97{*Hw?>WPiTeX~2-#y8tF+(o--3dTA()V~Ya(jl%%XJRaT;T@kIoat3#>96J<DA9l~|AJl*!mIKqX5Af|VP(1S#2#^8Z5EkD2c%mLAklLk##KT43a77%{(Eqt8j;9?G_lhup6fYvNmm%=YcdBUVk9!hNhT+C=O9sc%wdfK^rtIg{7SDE<J#kb|RVA7>9r8)tx(k5`+ay~Av-A~E5<x5tuySJVF$9&wQM^R!jK-FO97`Ph#Q=lH<U1QPRkkAjbM6J*=OCWYTccT9#X~%S1FM|nEyqp)h4wa}<sMpM>|65@YAF*Rq~rFq6+5SFLg*>v<w@osq%B%fF6jl7yaFp@**Q|e-k>w%a?)C-VYswXZUzIy0u~4wFJ4+n1%P#x{s45Oim|kvVet*v5)qa@md38xJoQ(BRdXzQ=O(X2l5tfp5LPVPUWsfirsW3f*Hto8>u7CNE(m$TUe|><`fOOsb|-tmn3S`f5r8+TB8GQ3VruJ9mrc86IKqIw?s)et>v!iiaA)O#V79wzZB+iHMDVG$sE1L!wtz_57hes$hHs7E!P65%7RWaRC<jE08({9D^qWwkhvX_4GMO1;k0eHZMI>T{2Bn8624G^4rG@bT{tMSf$*vfwgE#@cG<as2iFAtaJOQ0R<(F0*i@a^CP0j1Sj4CWJ;rtm0u2G&=SD@^!<eiUm$QBe<nMd)Mi_!>SEJ;%=^oa}!7xyS+Q7#KO#<-H`??$kG9y~u=Jd|HrP3u!(J_(~^4kz9qS}Hys@=P#D0sStl0iR()E+>TBEyipXmcd6(k@MH!AWhCi!0s>AI;@?}n~uHlL9b0ecb#1+fS>8x>nM1fpS&32KHi3A8Zj@I!tWh6B}7iyNb<mj!N?ZKc%4H);Cp9;gcQQs^x@7O#)!p!*~-)XbhU}A*bAoL@j@d9R$<?JITH{>E2x8tlyT>%SL2(wAX=0Kg6o_Y5Q3=3y(GzvD-wYF29(8#iVHfEljEAo1v#=SfD1^UgDIZ;W#P_-*l$A{^gS*aTMm(+-YPbhla8J~B1){6$uc!4*kj~Y;D%xiIo{>rX>7A^zpA&wM)+&l=Z*5`9#DStEmgCt3f`>h^O;z<-_E@9=Qg2VV4cmd?6iQJb$9(Gy0-7^#bIrluAuAdczBt(XCS;<UW@|_s{m*<t2{HHM5G^*eQGV(`arC9)Whz?e=!s7lP$WsqwkRSU%1Qf>8xa`OhPEN*iq+{6z{IXkke%@k|G4yXw;`VzjojVqSEgHC^A`&(y+~vkAuirirZ=mO$vfSmSJ>aRnV%~QBmysEBZSS8O^~O@Ua5z8`;TGv4?2GItR|B_Hbvn`i5a93WwKxLvv8Pb+qI$pi4N(3s1fh-wt^#S}W9(GrSV^Ij+5us-32^#q8>~WOA1uOD<gZtDg37rA*I(07PD0ETFbjqp%a6c5ttQdNgoK5?so_fXf)HchMoCX>3C%&AU{slNO-f^$m^)j?-1I(<}c%)+9mhsDUvG)SpSA;2(h_!P2Nt@cAhG#ArR32zPZ-d5d5~TXL88nb=byg{y`npS{PyF#I(mn1FCPo2*W)%p{Zhw^?0vBXbfdV2{n)O)!3Fmti>wVrdgB@D&U~hwY;gR5Xma+i54ag3mXg+PI&NzIAGLmY>Z1dYV9806$l%N6x#|gUC`wIOH3~=G#tDL?Z#5gHTVGWKE(x1(c)I0#RKa&`tEm=4CbM+bDw_GEonDj|>Y8QOZXiWJAG&Mj#$A;|o1*vKZ2FsW7<D$m{be(iocUFMoTYwY(;u{wvV-a>@sX?>w%T;IRVxfxCmat9VOX(sn{t#0Eish00H}D068WA65@W4<WK`u*otCdFY>n{Ir|ySv}a%RzC7OY)83TzoetEc7~(Rn;i>!n1ziN-pgG|0$Fw<Qf&EHa{z5$J#&5{K(k~{{oCj36wtnCt>p>{kz10`qd%rrLx#}4V^AaWD%-KDBTQlAzzGD}gXLtcA*2wD-Wd9GI3BOdO)7|~o#)yetvI(UWf7M#)M3CHlm;=@otA(4b>jA5&;K{1Luh{K(fvnM1^FM^eOW|Bg;A8>43-GQPZ@<fgCq^@Gig;X&+3+zq+c<{VvkQtNU?h8a2(}*$Fo-<^Qjn^N)~#W6ph=i0oszbnqpGJ?P}!ypOOjzy;jxLbSoGV-ztPSWe)m#<Wg_M>Ba(08s<D}i$bTyL63XhcIkKDnb(pmM6>rD673w~?qH#NDmgG8)5E+y;A%&TiSjiq2*_tLz~&p{p7(&lu55@YS3F{F6SAG+VDl6O|A!^~cG1<k!~<t#4MQ3--ZUGc?p%*}1+0idOQuM5h^axv=`%`kFfQzn?;dzkqMca=lta+U(H$G-Hi9{Z0Eje$Q`#zNN@a*ftwQ&r9diV-UY1aeUVS$^fK9IoLODt3Fe3D^Uo`KCRw;Er2iztpQZ~z%_Dv7ub<uH)$i(k|?zqRRz#Y-84R(%(S3soDXn$8eSBk`o`4`H|9qPC6aWk4`9~lmB5E))o!-*LMs42XRWNt#lDgmwKl9{iJlCYPov}xu0lS6=z>f>XMO%IS?8|<cDOkf-k*P#Gg9jUl(`Jk6$icxT}>{FoqivberuU^UyK}WQO*;LD!qY5l+jpRxS`lrtq8Iz`RyjvVaBDdV5SltC{noufi53(s#N})d~JFD6hx=XNhenmDC&EWSbL;=<eS|(ni$Wqc0gd_Nb<3KT>*G@ug<Vyo{DKcuxnOhJ6xo_2d$|Mj~l&MP%xrxLEb|CbcZVbkf>cZS5UYCeeGNlfkL|8*~B>evb0uZz;8n0mVqkksEgZ((%B5CIy`+P0AorxSnkUobmT8^QRUkvN5G|oydMbuKC>xQa^@v=&X`*s5&0pf5sbS}TS2$%jel3!7M+O?6<3VPF5puD;8KtlQ7^I(x<P`pXs5~GNGuO%Fwm}9b_1jdCmVV?AI>s5#rEag^{ksy*6|EGrAu&bNcPrNstP;LEcxnG13bOZE(TX1fb8S5MDyw9jmt>+1<WEBFHIhl<Re!=KiRSNdj2Tr*EN4D54lNPVkemm-tUPN0FOqdQc^~af_GW#%eA8{^+c9(pQ@Upn-bA>;JCQz`4Qu2{TL-QG+iLJDLSnX190kd9extteqm3t7@OG}GFw}snIDEGaSoeX>{0ouH1AwM8#iaG#hAYfb!BS&_P91t=BG{3n30}X3m#9I-`gE__mwY0q-WUZQ8!aTlPWs)hSl#+Z?kn@!23V>;`3Fra(0Sp2QY_5l~DqcUQNmXCfUEXy6n(fzJ5KRDKoMNMSm-Wrpe_x&7n?h*B`G>-aur7JYy`(Oy=l^QDa<`X3f8Uf{>t)RD{JptU&*ZVVIunn>emNboYt2R1JXar+!~$qi>VXO<RA){9;aC@!_1fRDx^;JU-DPzU44EI#g%xpiJ{0fbGndz}YhyR}#@2>UVf%i4PJn`m;$55fRQE3p*EL^l&fKc<I#Li-D7B^%L~JA=Bxf|=GF_X$v3=+6U(R>Vgu6`>osY*NgW_Q{pTnfs+v~n#XIB3AZriBd38Ql{=6luszt?5<t7l_X(TK=HqnXacb!{48MlI*wc(=PB`5EG??z1w3lu95Z?rwV4hx0lRAap*CahY%Tj_3}*HD5(aH4;<Cv-x<QvL-p>-c*z2Gwt@x>Z+|t-5rUkn>Q3zN221TUbJzUHg!+MP51hp=nC2Zjo2TyYv5fT?`z)Qx;4+|=1qAi-(S&kbMDgOybFwSztyaa{_gLZ>vmk%e=+^<^yyr@Yg1v-!Kh`qhKcQ*`(^Czjjc|Xf+z$sYMK{M!ZUF;9!y3jWASXRiy~rUUDid%Q>mQjW1Km++S++jzga&cH*^byC^YxhCj=;<upn3*D}pVXpsI!zMY}eJ+@6<7L>PCm-lFB=v!Qr&=FT|^RYe%Z?aMpoZCYJ6ersBj+>O08btV-;EKgr`lSIX3F`<j<wnrim(Z6Q-1J0(y*}QhIH)sDr-_&Oikg}qFn>d}<4jVdeEy5R`Dl94}77i#n?j2xSL#EFAH!zE<{S!anj7;b9>AyIKo$QZ6N<XX_njdTUCyGwQ!@%%oOnedx6sG#pYW(S064&NwJ{;!6R$*Z-i_^J2uj1D|r@ohfP(BtI>w&eIcoCh~=IqvijFg1@xprYnr;N-e!|6yo=v<UrQ_a#lDNRLO{BORmgV=@gR8ADugawC^S>{?gPngRG#ac0BmlZ>&S!H#A2c=?_YAcYD<ti(aiJCasifuK*yvMM1x@F9Mkda8&%>QK9`y-(4O@(K=C|;UE3pysc>O0rn>#+67Mg@=%3CYMp2|Jn4p#8;#4{F*72ziGDWfbL54(5=M$kALJP%4@mJGZU>*u8nG%)v2|u#Va3QwM`d#b7r3`sTZHC-<{|NC{Fqy^J?uT@@C(n9Rjp(lu<?=B)mi@6i+uEJjy<=aSvYFRJ@)Yc8n5=1F|}=Q8Zv6p_6lwvL_yK3&$o%{Z$mOJm2+jj<KEZDZ{IW&-+{I1y8Z^Dr{rgtM@!OHXu1O?K1}%nnRoAvvJBDis6Hb#bOkLpfIrMx>9C3sp$S3#mX26%`s6Cqk#h!3YRMM*t-Ocp^wB3813Exguy>ng|XU1ymfAO;!*M6Ic$wJ~Sd!K1K~EAJ@nQR^bqhSWq4g2hqp~1PTFFa?*HADLa1jXaDA@?(g397}+shS4LiR%x}VEV0w0vtBB9cFj@JxDX%*A#CVHmT`Cn3OQW7jbw)?IQt4WLpP;)Q(BRflxT;Na<MTCr8}ko-GeV+O=F*^{%|R`q;aH@3i&RQ1_5HT)t`!|~dq(Z)!omf?5aNqFr+fDH-kfUhse$DYYW~*evh#PQk~NuELt&x${^wuT=8T!IzVoEfSWGdFd3?=We;GS7_eI@_)A4+9807Z<=Vq$xi>uSb#QS*N)XD2JR>r!#u9KHi_B^&8R=Vz|<8A7sz0*)C8gM!pQV|gm`4ABip+qPV{9o-0XG~mgq{*ki+xy+v9rNBs_4aHrh&UY+TuC1f=RwH&d?*Rbfgy82<*3wX8m{q;8pt$SgE5(VaTnEne={eS9}YurSuuwFS!Km4c7TRzEC<JghY)^u12{O^dA>GhVK$sjMK|k4!ts~}m}%myDlSI<T^8q`eRE1tER<|~AjOm5SX?GF*E65`gn3TcwbS(@q_xSKsCW{*ti6+fPzYUkZ6)WTyv?T*5zhU;wrp+8?VLRqoqnssU-iX*XZCEln(x1#iP%_^HMx0H`mOF(lPP}FREPME$lAEL>dwvDoO-_UH+0S4*c;PU9u<QHA`bX%L5BnDW)ac077>WXWg?Xh3+oVJs3evU5h$?eTxnX#Wt5DEk$Ii#Qh_7%+D#w5sy?q`!s5N2g#*u~9|TQ@S#wo^GS^1p!;iYjyovk=6oy$f<qRd246Fnx7;P;kiH~N3>zOJp%xeaQglGDAER59#%EvP)e=?g1&rDZFlR0f3MdzYBt+vgrsE3C`m4TybX01CxAQ>5!RUueuY-Ms`dB0_AHn&X2j?HedsY^uWY}b6}wq0&}YtYPhxvs00-py5Q|85(+HO%f*RZs6`6GV2F>ZD>7MuI4n*h8tq@&HjPk!(~*1gKahQB^G%QKAYEq6!Ntu&Nrd5rinDV#&1lI#gAOktSFwR*fi=QdN;C1{!Em5>;!$Dq3=wP?0JYhllNW;D@$6D9A$c&=iCK2B2!SK%}~1ai}yQSS2l02jgJV$!ZA(i$0WC01$0ed5k(LjCFjJKpsjU5G0TX5(Y+MDXD}oP@#vC5*4zLLdZHpS-QYT7Z@|31VI9^$~Q}e<PZWN0(E&*87d|wrK;4y1RzzUj?hC1g7iQtm8gvog%Sj!rvM}i8*RL5Bq2PM0Z=p*kim61fIb#L6qrMZ#kEm#VKmBg3G#rTfd>MN@Tg=_&et(?0ssU6)1m+<9*sw%5}BxJp{4Y+M9NUe5XU9q97ZydLkuYbKmafRKtccj5C9MiIA&uwqFBJ?dQD|Y8%D&z6AYh`1PBXYD4VL)Hyc3r8f7rHiXqDqV+3OXFuGXAEA<XZ!JZxz-WEqMXgsE6Cc74}U(6iso90u-rSjS?FsAGfgKIYd+24iM7BF--udd#F1D02Q80mrg!p*%+xy@O(FIg%5aS$LjH;*@fZPNtWaffugVPc@>8}Oh25NprWm4}D>;+{9Y?arkPnmG<gQ}$y_n~eZqTBYrk=PA}urDxFeCyd3X$9;9ErjJK5U6zz)H>qH!%J$kP=@_KNqp~xNRPXN=##cHr<CY?TPb~GNpaG3#a7eS?ctf6c&$6;*x>(h~NSOozntj(<vPr3#zvw2N;9dTdrc{*2Db6k)y~$<Q3`Q~Om1Xx(-kZbuO0SdQHB$WWwEGCNrJCBhmcIW&tvY|pS1d?fc7AHDy2tg5brJ{Cz&w8eFbORPA?V%PB*h>!bL|wt2ZXHRPU#-ZlprWHAjI(seMJMzkPOrN`%E@x25l~FNV95Us~kJ!$~!je-LI}EEc*f%qhrNC3Jy&-IJ)iHG;p=QAnSbJKBb@&^YCb%D31QT!2*hp8ELVVz(AImQOF-Vn1z`II%HU$DM3)&GEMyNy`0?^AE06YvyP2qI6jr~ov$ccw$y810*7TPzs~`X?amN=X9rnQ0<i0JNj-RDpjP1!@5Jp!2zOAi?Nw`j>nQ}H{S#)E{$d=B9?|@I(N4XRt<?IKvnlX?3i1Y#TZad*#T9n>Qb$RC9jOU}(|c4>AD2DAnU^<^cGzf=f+jFGJCfbVgVp30o>mA8JXI&3oG!1b^uI-RhrED3gI)si?ej&-{ez-Bt4*k7rVaZyEdm2?i12Tus#n8r@f69bX)x`P^2vcu^Y;Xb*sQq?UVGKG=@)ku>vpjcG~$Ox7?I5~OZK!D59y{-%9+rS0a7fovx}zPE=l9<-wCp#vH@4pkcz<Nt}q+E<85=p?{BDdkBXnB&tOlGyW2ZI+h=r51s%@_akg})rZ~`;QBHIXhpP!zWv;w@e7%lBr=O=q!UZVyA@SJ8?45~bsJRsZ-bP)<d%*I>>45`PP;prb*MN2d(6y*^X}P;3KJN|&%DAH<`LL|}Gs^+DU{2ZPxxotu^=(1%d|nRqn-PpetqDPcRkGIWGOjdu56uHu4*k2<$v|PncO;GBZ$m*WeipF7PfXDrj%5wtSjAm@lcHmRMIIEk7_U>1fdLjR+Yjx#Y!F9>vssXhdwqtE*7laQ6biV8%Nq+8dc%SbjZ=4SYI?IgV*T<D09tpJf2l|U2@&lmhVXf%d8r7NIOJ9`3X^N?q5Ry6Xh^%*-;z1;UMoBe3ev<;_*g*fufxuUfBuD}0r*SvL5f>K((w9^g^j44X<wd(MbGWt-y~(WxixG{@L>WzWwxD^t}m?rq8&j}qz}1LYKA&t1(kYsl^<#VyXf);|M;@6S*98obfE1f85)!V3-XWx;VZ$n*O5x`aH~N;fF5I|B3Y6N!M-a_TG#b6k2Ni}Z3vU$;lWNbCXKAlF}*9a!tzRB3ej|sUm*PHVq#B5p*nc*j0F6%c}|rwCh_u2?s}h+s%hc3AHxTt3e_SEw9u&QuW|iMSQl19C~N)KhVw(L4I2Q@e@KD)3iK1biRH)Tnn^XyYDX(gGtmELOwOjGetpC#Ti!E3nR>@$&|eCkRsT@RlhKh?df5zNvC8SsMrnHYR}T`i&ai7Fy*gw>|IH|FY!~IdgD$Py?Yvms{!>Hu%+d!*WUTOU6hKN=H{IIbW<o35X))V?6`g}{7x;lY^P_10sLCo@>-hT&SK1)M+9^_vO;$#wD81y18qtUjlBhFsCYG7=PeaD0dwe}`zCts+y*KLGSOM_*uAOoyhcQE#vFoytM`@{i{~aR?V%LUItV4iVh;R9IQfnNNwoJu3tO$6~gm%X$ox#XkWuZzLZb?Hx0TWD4>_sp??sn9jZlD;D{^ihVLSm(87r^CoAxtVE;N7YUu)aT|mIGfWaBZ!74SdH=z%4oyl?<&B+j((8ep|WY5#LQxq^Tvc@+`=i;>IG-aZsS2(62HmE<v#P4MYZFSES?9Cm1aM&k{!?N<cQ|3@GP9i*qAb7K>*wV8l7U5z+R86cT|G#+NXi#IUevv5CyVFo}9GTm&3)+!?{*-=N%;N=UE5Qu3ikj^YWNp(9TXg1IvH&I*_o5pfJq<D8}%_>ci4mVg7RLyBu{Xht|Qjw>s3MSoV*89mPJAw@PB{kg5uOVpm0qJ5Kl2aX(I5dIj335p%Aw9_fmO=DKx|0@jKRI#^f#M$MXo+nx9dxKC4UV*#_kWQWY6{eh@SvQnUE02&DLWZyjbFrdcQZuVrfPcla?SQi@8+`OA9x^qIf(7pIR;zTsiDzq?B`juLK-@KB(RXf6GVsy0z051GRte2ComAnRW8C(Vh+gw=w3w^x<CMK{b)@abReBggd{ej^(M6lPb>$>se;IdS0@az6>}RIdE&K)yWfxn2PoeJ?Q#K};1Mgnc6%-MTlzy6_7Qe+;XsrnltQ-A>stsVKI7m}TQg8%PlSey`ozzc*MQz;R#iWS4@ihG<IScrn6y82QM@}zW<ehMK-?jkWV{4DAXNeR`^gt9%0E37xalv)2dH}mQE0<HjZH1*qr=;G*&WWCg3?`r!fD;06uvP^Tg}`;au|&vNE@vO;g;Q0P1R<_>XaTd9!mwDfVANpSt0^r!B%ic5-V{5Qn8alXWVFU4mpR#&+!~@nlpl1hM;u7BF49CKf1)V+^E(lE=J@Yb2RX4S00IxT?+Cf2V6DgtpnGRhks9K+E}!t^N!hZ;w*N_Q;n*82_5zeH|C*^Ltklv9m<u~&Yql$h6It}<T0!x~4WqPClKS=L6z<0<@oLW!3-7V|G*-VtiJuG8R6=Z8Io;ZVXU<uSh_R3!Bu{#6ekPh<ObGL%&%N!7W9SoBm+7FAK^f5s)=P2Eh3p<AhE&*yWS*Pr7V?JHq_WyY_Pq&XghwXQ)a`!-R!%nm#d|hM${l&6*bMm$wu)bJFR9tmN`qZh&5$iGFZ_Whwu8l1$U0Xz@j)zE;vAx|`H*0AEu^rY_O?e$dqZL`a5#jslVmLXbaw&zgN9&s^~||fx&8CF-BdmJLQZ!_V3M|={C(+=Q-@}zH#dE9|I^Xx_X=M;qyZ4l&F55e(IHU4qf10%RBNz!zH~UNWEE;5wyC5HIoId2x7yXaA(Qn@o0(_2L-oJmIDo#GYRLca_BM=P-txIW<zQt=)1D_jKo<qqg6EW;*uSU_^mRODw+-HMaHh8M-ck(|i}WY)#E*C_>%tU#LIaSIgD{S35gBICx`~6X|IBU#u<FXGJKtO^_w@;7&pFAwS>HU*C~>8`b0W5PBfQgTCB`t8&ZuAkGfcfceeN84Ycmc~zq2KtGo5)zXg}w!gi+9J|K4islY?GCkv;Yqkaj2O`+PaMg1!W{6XL!pCA##3G(0f1!R_jG5aKw2`!6H_4|b+Q4jOHpywn>2ejAR?0YEn;AQB*m>3_A2deo(tlAKY3-G14I?*0P+dmaY;@9gSyPiaoL#&mJAO%qZ6(sfIj7VxNNGK@Us1~mNS!CWJ#Ok$_sPpvt~%CnsZE@&m;k%vEweFzCM^+fLvuZBT>LB1R@IZbzsS&^mxRYNC!e(5<-eY{ZyTE7y88^6ivVIujqL1!n(X3%gp%t|YOY_>~IDf(HFaV=Lag>Er&KArG&KHU!dcS^{^6M0<ME0=_0hs>WEWmm@k=b>`~XMZa>P`-3v5-^pDG%^{o5KL-y>AbZ7f;~--GfnS^oxee)2O@E~&aI54(3^`H!vukO&`Lw8h7zgzCLW#TEaT9fGsXO7rOlCy>SP*8XW}%`^5;aAJ%7L(;2toT2pX$WHgy=Y3`|~tuA%Pv7hnedy{;~G-`(<}$h#vKm%<yD++qiqewIa)vZ-HbNNuz!h)#7ezR}M*-cGgz@lmTr#dPG9f$X}8{|VkT{y1o&{rJ{K=Ec|uRrJ@;ffGw@Cnd_ufLbsjiP1dEPZPORC+S8kZ5xupm^jl39#4t;>V?}-DB5Zs<6Eih1xJ_NbE#|>K&9qdIwEb&3{2yq;rc1YwN~$8rvuRa=pN1=Vx{{HaRU?6!eo}odnq6$)v%CWoK05-3;AEj+!45(M%sPC$jP|!H-i3IX*i=%)m{8;q@fiqDl(8HB?lcbE-^>M$%E>Kr~bC?hcv~orD*&)F-AaQydd6Pf)Bxva<8mrSqpO0rGQ$&hFl7bV1XH*2z(jM!{jt*++`P!Ok@oo5Ryi-nXW=Z5yu3)p5d#LD}+Y_EX%Y0V3OX1)Ulgfi%ID>ym6zbU|Bc(i)M{;qtnrbUmIirGl!~Xlh*L7dDZY|-Ekk6YPr<XQ}$hL+tAMDG{=OqLD!ddCME`3*>|KS+?wTlM&unPQobhU8K)6GHf|<=Emw$!fc6?GkwxgL#(t(%Lm~Yk(U#%DSqy}Hg8c!x_su*TPS|ap@(@DuE<hYojPgUgS!l)w3!3hdBWbwL{a@-T;|IJ*c(KzXu#vb0{Ey=bB|)qLAzlw&$2sv0`&rt*EP8&?@H%WBMe|B>BhUMZc9nV~Z5zI%o|2j&2it+CNV3?@Kn~f25_oGU{S3}ppID5*7|v8#kaS*d6lvwtT?r%h>P{2prJ@YslMgkZb163pYqQqveVaHj{B3z|gFjG;G%-H@&Xf(Dd>@F^;+?!N8||}q8cOtwMSk`NMG7Lo(j$e2IeBM{@V8q1{vpMp7U%EL$D`RyMs2?4FIQeVik2C^Pc1K!B0&`z$(_>ZC{<FuaBou%;`ud<1b?K1mMHvhpXm`$LK`^uY%Mwtxqka*c0Ek^xAW>`(2q<16SEgxoea-Y2J)Q4QmfA>$hP4??bl9UZ(`lUaP#ZUh0B2$&`9>SkC}@J*^S?-z}|ZG09Nf`3a5A#lSQs`BD#FM(G8;04M5ms(4e;z$*-6rEQ*&XheWuNUkF_|wqD5pVv*VMB(9;g)QreT8}ymV14Mgn3ljEmOnbWEAY4RW;hi+U)a09Mcfknvc!n29X2Q7<p2)viaku23UMvO_gu%88W7hNww!kMMts#<DY2l~Zi-4BrC*yrqXVp8yZtXgTCM3O+Z*^^Ow2Cd#AJCa%^_CoV<GQ<59Z9LHp5>u1l&kWXXz<c#$uI}9YS?4hW6_Ql3mLn@qFxGw4lEdMBq#C{Tq%(@z8!adG0>MJyf|0g5PLFxeRN&IP#*@B{)bVpEoYMp2R1viNlT0uTOb1sJimpDc$K9XEU6`1-%Pu?Hg<*{E1c}*esiPfDn6LQhjwAaus<fXm&FiY$mBZ2xN`GqzDeFqb7$W}+38dQXfDeAjMjWk7CG_*mc)a2dq-fEDqgKtq7cIZxMr64;aVzy-{K*tu@Y{LZ!kddf6YU{4xT=x;X|&&$v1Xbj$Y#1Xd!aV9WGkfCNv)pC03S3@?b{{u!JoYV&^fHyT3P8aqtN4mVu$Z*$sww|GU>?f?MIRdwFaza@mK=!C2`8J6q;{(iHkk-!WZWz^RP1(0$?(`esXuAZd-y2a~;`650;~oQjy*?VC~g?V2j>n-=Rp&mrnnk>)N2^lSNYO;}yij|@6aQ7#<K+t+CAE;rcXd~FL`1FUCuS$`1QV8-rlEj8>5mK3pyClQ#rKjz2D!gVO|^O8PdsgodgCMdz$JELQyf2g{|&k*Sa-0KHKh+8}CN}KjMi<jxAQl&Y2JNLo<Wkj$ebus(o9K6IN&nX}q8pT|mQTu@|ei~q{KZ8T*m?Z5-a@+TN(4;i20mDr<o`AD)*!{H+htax#D##LA0Sb!Tyv)c-(dsV<y;au6D7TFk4`rBZMj@q2qOW;`=224zWTDr=L&`VVrCAnFQNm<;@=K?5w`Y`)bxx%X-%ya@dqx82r%dG!2k%q;OIoVT7KJ2P*NTx&2Ure*t?NL_x3A`vQNdjC7Kn*!wqBp?{Opqz&s1t3SSDmx7L|O_>4gM3U$#&bJ!`AmVwq)yFUY$T0doeu{dD_<gZQe+={Kgwzjlom#=k74gp@}uj&ANYAl5*)U+x!iQ-p9H#D1Bv<*lOtqn|v|0!l`1m7^9dYDoJxJ|?2#!rl$|AKMquPEljrdI2gSkU~V;Y;aSIIYJPz<im9ub4CpTuqbo@w(${#q??{YdYx5T?@*+Ki`kW5&;YkyDRnznWIcrI<9EQS>SLPX@iWYj>5G+yvS^ZHsHrP^lDSst!2y>s=>^i7ya{Fy%3aVN=DhO!F;_f}vgp^4p}l2G$8IH#669*GB>-^uf$_}$lk)B)o0HA37uu${z}?)04P4*Nvshm4al0pu;N35Xa0Ad8!M1FiR%K}n0@&s6O|i{NRyZ3FSnc>|OAVOBu!Xs~%zxb<fa}UY%d~FK?q_9u%#ty$-7FsZf@)G4xWFit!r$!oFK18~ljO)9&oWS7;v`@<r{Iw;9H@rX=p)lH+uxI$SK&_^3N8ch`o93FiK3XulL3zjtQhV{I~M}8e8X}Nn^+_{i)v#2f5}r^8vi(Pnxw1Al2T{>RToOJsX&xFlapCZHE}QJ$n(CIKw4rm&2nK&8UjIgcdSIr7T?l*V%jnZywZfy`A%wMxlNEmkXAfJh9BzSY@yj6a5QbTt{VpNo{d>~Lu#0kRQs6p<o=@Pt@Od95rZC|$O}4e${eL@@z;86M7|1=<(l&|4E1BYda-wuMv4WP+X1zOaEt2-XaHKFs2L1qgIox~A(ezq2y4pA(GRRx{;Z2d|1L;MFK@g;{+#-8@H_&xz8`raaqBknF^!aW+Sv=z`V4v|M{*gk-v7w=^k@hH2SZ66%NLPLh_5!uc4IhyXH`kVqk$z8;Vs0P>(4`}Wb98j>6X?Q2PAh+q-sH=KqR}gbB&)rcY>*inRgaV9<Z(bqmrN2NC>alMI?hRUwq+)!WoStA*D?hDoEO}oQ6y4^9@sc90Qz@?-X4$R7hHL;(u@u*c};huf>}!2!$a8B@~)Wa?!^4)`BMlY{Hg`{M|X$i;bu+bo7eUSe0KZD9Uz-$_(MmiA%S#BGHZdm*Rd?v^$Xv2MZ-`QOm%K&f)agLdN~Q2)@s3pAMx&k9K0o={djaFwT*4uX_(UF!!fw-|6EU2a}$5y3j$`7^>Dm3ov2(m^iwBf>bFd7{DS-fc1`P0&<5nJns8<@BpGfq?G*_3#89I&q5{rW1SXsV}_*#ptYpq(<LdBhiCQ*db|P(`d!ULMy9fC$c<ohTGfdgzMM||oF-MKV3}2C0jWpK4@WYgwJbt`M3-3{u-`M^hG3w+LD&~H)UyJX4UqbVC`Ps)Qa?M|i?vLot(M}lKT*KVh#b>-L)b>a_@aB|ZBh*|+q6jZvap}T{?i=r=b4Z+q!<yx*IuiVrw+=~HJsO%ciiAn5<#40D9so0pBBt<<pP;BYniRjXFgl3*e@|`EoT$s2wi08Ew=A{!4jM3WZ#D;`j#o0L8f#RW`t2haj=YcXbCd+^0E%znN>>jf=N#yEJ1inS2&Gx@Ji1U6#WkEJ4E<lCAu#vQ7_!fDHwgrf$d*O=yua(Dk=OO8l&Sd*c~$Xy`9jGkcxmeUR=kJt7sfZ>QAOJsoBrKDH=AwM)`x+5aRyLkG8^%yH47`ZLz(J^0>*Ttvjw0jd7<`f8Yy2<buwyp!4>9lqr?9RIcrGA3sGYngCyT#ake8lJVSa;2rzd7XTC9g%`KZlQu9klA89UU<0&m8&RTqSzWHM*I*4tcH@|=Fs~x$nY*msYHo(MuX;TW;zqZ|0mG9a{Mf5ah~dJS)up$TZ*Msh$!+X5CNLl%pou*32Nyw<;icns1qv(m&}ewGKoQ9zYG$FqUf=~t4}C=-VI${|*!9|z8%Yw;w${y~mVCuLB{@&WKmLVYTS_%ah8>-ZH&@}hISPu|HBqb>)^-FUZNst4u{rdDOx%qfQaB4+<ID=E0!o=|1up4RA&_Cb_AaImHH=SWSk_^V!;aY8MhKUCnch+4YI~V7sUcg@IvdI|{(<&_hY|Z&2nk3{<>G`zcvIkG?h-CrVEWJvS-q!8XKf9oMTw}}<defdg>FcGBgnQJ>Z|yJKhg`FDWqG=+D37_n{|HV?u%-G8P1g$rshN&D)HOzH*i7hFlCne{lbqu_?FSgp&9dOyJRmUFg&hpKV-u;%@g#ynGIp?V_Zp2XmYm{KLLkR*EOe5$!>`vNfn6uCUGR9%xcMvE@SU}W^)VY82BRV@2LUCa4FS4(0++~OVDY^G<PD9vR(~(j7}DxF2Xy_<$Jl@qC~tvQ#VIJXVNUkOa&%qq{Wsy%!`qWj5pq3g<{tE46dApEEI7Oujs0Qh<_QK-qqfD@zOHDcNOO!l>(<tW0<OM^x>}zNa=o31g{<Mp+J@WD-i+Oodvj7GmVi9zW0ZD){1UswU1XGx2CDING=R~-O*QKb=zu<`^u&;CeLwkcQMu?-+|ED1M?fMuX!XGq2`HVbJ*HgHUzA$EQ59|1B*W4K{IaRjdnx4U9TIi=(LOQ=K{02yC3ni&+;i?)W2&R0sMb96{48swr5uWr>uQGBo`hnD$8r4uayDP>+j)Klo=2p?#(`YDZ}R=#S52&8DXVW1-5Dg(xmDR1+4^pxo|2;(FqYtnh%mC$GuKd;X?8%qek`*mmXEPSfZzEUf5f^L|<{3^;M%emjHw<L@sKGJ{^$IR_MwWsrDlvU<rj2ku?q~r*5`_g_~IShb33G*BvVww8s?YoN!nrBP{m)z?r*}>j7xMxBgTBy7oKqDzT{-9}ue#re*;ww0yRnORP%Xi!;1YSGg6g+(_&yQQ9iEBI2kT^evoa?a7a#dZCRrmor>MKxe}9;<g4bip$b1d{y`*VlzkaBD(km@H<4=<odk;wq6uUf{A7~2)L^a)$P~M0<B-VA=3s=OJUE&Bw7+IftW|Z3ZG_W2ZR@@*Kax%AC|ySKxmh;ChNvnR>%SP;;GHc?_eODPD`);PQ<y#zBCr8dX>=QI?1xsG1^I6rVYLfJ128_9flWYqIk#g+q7>eQxh2})X|r=@)ME%W%WQWd3z!o2v!iF2S*w@1v0yI;k&e>v5UYcJRQx>^_Y|M#N!vSfyk=bH_t1b$3oy>bwNUv8X@4p;bNA+?uu6v+ZPev<p{`IUmmlkSRDLfpUAYqf~Ki|H19EuDuS{TAo;ukU@*7Q-~b@Wp=DTay68>(F@aue<lxZ^L+2$tpAM`7d5@s1*UIHt1)!T7(>fFkgiW~Q7m>0YUP>fCizHBszWM~Jsx$WqYvXcp5=bnfy>oX%^%jwMWNg|xSQDPoAzr&8<edmFw)xRDIN^K)R~kWP*h2iLfA90CkCsGyA>~NRl4kas9-|1dnspd+1DX~V|B%s$T`y&%n!tg@0nu-G_^33@Bh8*)HVB_;kA_9IH^W2g9!KFF#qDHb>t`tiPz;5!3Zcn8DA!>X>e-n~nb!U?><I!+{i!$4kPxqHK=YCTn`GCTYWv2v6_}0f{o9AZO?0w7=yMzaWM%*cI%N%@rLY5`Wn@$SR#oBzVE|wNU;tr-cUeS3T?pYx^2gk<_^kA(h{ZgIjCD|@#%P4V_%o0VGigiSmI0NvI;Xs5a&k{tmfIDvQevBZ`R493&fD?m7KwK)3+qNU`gJe)*u+LS+1dNT2rSw#n_i3y@s%6pCowCmeFz0>GyP2N>S|cTLt2-!FQL;{oiFUz?Hz}_&_}3utL-MWJt(=faV?zm66%V@ZF>zpqC38yi(!t2(RU@!BXjatn5tQ#F6GH9Pxxga@4;R~4NskkFR<|<tlYbojl9t}CT=3K$X}UMs!B)Um0BcrC)6gyldx|o-R$k$XxbhNnj2FnZAoyPWsURR-tgA$#9UvY?YZyoE57|UIvP^N*Y6+m7r_E8RH2YQ!RH?js`mO}I*&85hqxEd)QGxrFEOGEn#Je3GP3Tj;kO_KU);?%L>mk`f}2pzEypY25SpoAI_&blP4>~p^|<|IEYjVsWb>|~MlH*G8}GfdY{%?UYx=9hELzyc5*O}8)ufU8S=@$rs1r-hyaAK)2w>2`cp|5H)U9;0ph8*z5tF%!kcfzgNx?Z}Q|{*J0Fdzdu6$9rAM?z^frER{Y1aX#t)2p2>k*)!L`X;xM`_ruyjSi&0CUV1-_rTK6aT=s`FUjZ*ahpzDOo$&DA@KS$iqn$KO5oyEI!asL8}3Ub^{Dbdk`E9rIE$ac&ICtl{=IP2gCvq_)EAU!iakUEK=^aCJskaOU*QL@w4&^g@r^E4!H&&s<T|S>BBp^-N(=*73jZ^+qKh#5X*)0VOJzhhgli1Vfd`ER13SnF2>)(a9GY!N)&`a9I)0mB-i6GP=FSG7##fjjIf9m4pqcuphT3HLBwc)!9)D?JJAmBpY1LG1$Xw}{cinFcenl@9^6deTGvCGq34IHM~i}&dW-QIgGbQ4q%gPMhW}anp(tL9JtCg7&-=9}fL<sr^zLg#Pe|WtCgYlcrRY6Z1G!ezTCDY(#UuQd;-dR@$`aAHnXk$>a}=_^Gt=kS!s6idE4x88jbj@G0dAJ|MP)tv$Q!a=K1=J(_u2K-@Zjqeaj}9u_f@sG??9f_K5Oc5vguO~w=6;$yhzMuu@@}ORu<m%$C>fISb!m?S|50=_kh#d#Xx6W%!RTxUv3u|{KG=|b|cfAw!CF@Ta31jTJD*xusNR(S4x+X_@R?aZ^=)5tk$P%o_bLW2c)7mn*(_4XZ5?}E2ldGu;jK**)L+ys{=$1o~|lL>E)jGkV!=gpF!-ZE}~8arR;x)mYRz@z`X};!9JKy-;r>dW2gQqIsYwJq)mSkfo^W1bS`^ixcFKnvF84I=BeA-nFYlgPrMg`uxq!%IcZ|7r6Y<IA9f0-4R(5#`7{}{(L1j8gw28haj@j~9s(^tI$1m*SR#MrSwyhEoxYgd)!n(fEX}r1dn)A?V|_8<%;#sFIjD|G+qfEjed~B6$<?Pjw2~F^uWWaSfyBhCm*#XU_k@>MuN~N!+YM1CSum`=?@2^BFrviw!{8<nUKzblQT#dgGqclZc2)G=!1*FS{`D5JyHYeld#!gOtts&VCU52}#FH;QZ#!s+kS%yc>8ZU0f$|^14G6^pJ8mUX0T%L+2BE0|o+C(i_nW?~U2jK?01c;2t!mVjkOJG)$-I7b#K6A2&X{)+>=~xV#I%vNU~9hl!1~9sKT2_yZV;F#aF0}g_u&>3MM^$>s_>aVBj2%WNpwp=%Jd+Kk^FQ0n(BfNl1#dfDnEX#jB+Bxt2<yVg-8hv^~Yxk6A&8SGg#qoBKqF%dtx}h)mqILEyx7+Hxs3@2#ZjJ@bq-*Q42z0l2)YEm;fV60x@;KsSZIzAkCT$5pC$XcgIM{G5AvEXXIEb>I#&8iZ=h9{`raK3Wm`Djc*NYRe8)?j2uRW*5#mp1paM*-I@>myN+l@wdDr;H2oGZGihwjM%T|J?5`ISUg_$E`5Z(rA+R~JGhlxV-XNulXOaQ*PTE_x?w)4qk>O}j3rdf4mRE~;ja*NbH`ShM3~{=?){ic~^E6pE9i!^I#wC)`&FL%bl2@}E;ywW!O3>0;y#6;LPUyKC6H#l_@`fk;!MR}sT<1xX*f}8-KS|hXvus359tzGXz+Gi22~j3eS9jZA1Zw7j^M`$Je3H#)Zdg%t{pCGk=mZ$X`jSZArhVmD0u8Vwm=#}sRI=F7ni{M)wG0H0;n$+P_oRrzjo#rj7vFKah2zp?Aey{bws-BGzT?x>%s59Q4*DII;v3+0Dvzzvl#w>DCNFUuCgb+&_!ZyLKmQ!dX=t`VSsERef^v`|%7G@P+(}T4PAZLs$6`AN!p>O6{=J)H=k0xK*c_~&z<N}HNqZj&6L+?FEZG6nsSVbH?7&(2VBV3WjTVqotvz5<K_W*?%B9J{IC~NSZ<-+rv(01OnejPGKy3g{mU<jE{v+&CTq08b9<&;r+^WrUw{8~ht(ttP3^C=a{inhnYnaCpjqtFA-r?QQ0j_F!G*TcUOWNOjO`mmq-`lkZ=eD+FhFfjeIN)btWx?k^)?;TcREj<hBXUmRNN?0wCF-9t%k;~sJd<mxA`>w1+`nOIIbQ_2+CzM5XV;XevWR@OnQWF4?1vLgPc5h4b#*A>2k)Y%j)zIq&AVwpKfP}RzMC7y1Xs&-F3uBOZ)Q(NFGiDTa7&l%7yU51e#cMJQrim{(n6trhJf52Kce-;6hj#1$>;uzTyWK~Q-I;&RYNlVbzUKoP<HK+7FtE8?qb)E|L7bRCQ@J!LPnL2c7~2W1fp&O(QyMBAFklGgZiYv@_!N{Or)#J%LlOZ1U#jyp78Rm4he1J2}YFHe`wSx7_QAp`tb<6wA|G7&3aKocbhWllm{UQIk_?{K@Z11U$rK)Jid{0(C1X40#Kgn(JHy);x4*I5T<`anPsc$L)FZQMM7Jl4{xQ+bl!|4$<~h(OrzriGu6BUU4D`n=ScMuLTqEx=VYQ*7AKpkPFps-Sxk2q(+)#nAs{3+m`T6&Oki2_3%&dzgKTHlq>>oKCL<=hl$fk0DVAK|dv-;=*ND9*C=R*gRT$+@Dvp6AtX;ul>MlOXc%`jz2)<ng>`Qvohuz=y4lboW2*d3(Ayf@J=j-{S!#EM6RdEa9IA0hR0=(-+eA&C`4M}gWB%rQKt(US7=@$KcyD<&}F(ZlkTXmcvVwnz6LmJGy7-~+j2@ArPlbPqclOvxkM7eY2#V&9S92^bV7kPNNEW1iMqQzu2IlgW^3F;~dB^+|j9RTqgPKVd(o{GuSicVvMkU&9w()TP|U&NnhP#!})J=w+K^f+i(dT$uS3`J%@Iczc8(4Xdf8O2g3wky*$AHErCf>{dYvJ-T#P21-h`^X8Bb8CKxYubPa?j4^(7L*SwE6fTmbULqr1qS(FRWDZLCr`8uyf}Kk-;BeCxH3$3uUqSRuBG7~6Zf?QJ3V35s5;rz+;xN)cO}3;6n4}4M59#3R2fR9@Ve*cWVY1DWnyK<9#OM#h?0vH&zR))cit*Yn7#cN6G8qFP4-4<M&Jd~j%_ZnNen>v3Vp@ZwMi3&zrWO_iRmv3fW@v6?20vYm%=E&-G$xLF?!Vu3GUZbacYbvjpoklvE?DDv}Pc^-ck#V2=-ek*2T(&(k{J1=6L?(?Pyq_iMr`@<cB7W1;njDm$6nJYC8pb%Ua<}@2(jDxU5V@s<8TqK%8Zy(D9+TlmIJG=ds-W`!kG<PC+yrJ+TQOuNnd%-EqL7;zta}yVd=53d|v-mmrnI#>PW#wxPgpJkeU_@UsIUv(do2>sfkd=INKb-aA=houq!y+-7O5y$0s&{}HtA#rqawKxFrzU4=#6<Rb<4nxny5mgptPXtgwS9rg_+5Ye%w18P*m0Dq?}Z@R&#B?c^7?%5k(#Vo}zEGZa-1uA}do*$WzTm^=n87XKqBkio}b!0~HJ}?W%%JyE-Lql5aJopAQ*1%mtbXTWg2O|uQ&1M`}%e!drD*S9_?wS?65MVD=W!4SU+b@)Yi00^&)@?e_zSL+KL9R1kkPdP^`z+!DNL0{xQ0&}-4noarc1hP9S2i}BBR&jN%{&K;mSXS+G>|c3ROPW-?6Sx5b?(cWo=wPO2<%COg*3}?70+7Oy?RRk;e?{mQRNN#XabJJ=H`flqDmZE^dUWiT=@)|mpY&-*C7bX+f>T^0T~8(ci(gXz{s~3%1g%>_Vd|eMTw&eMWO}*en$Z;e*k)5><SE^r5&NAa5Z2D0L}@l0I2|}027??!*EN)%JTH+GV;D75=@<vU9SXYatS)nvN0crvneqd^q8!J=RYSJdxjzrY#f+i5Rwf+@v0?^tN1Xr&sNq*EozctTAGN%9~rv6^Tv4EtZodX(uiG&HpYdc6x1@Ygp5&tjm7D>wN*(3=cbYgZvROgI1<utYBMCfoWk${a0+o+9V($%tCH1<!N-E^Qb(y?Nf41hHB$IE%ntVJ9r;jIlZXtESDVsnUn`Mu$%b#d`n8k_?1|Tql26~DvG%3uD-uKmIN~Rc?ow-Gc=eZtS}BK<ct6)jvjR$gkD7_D<U*;aibV3%+G{6!0p-j(DVw?ynMM_}XY(3OgiJTggUb-|e34R+J+zcE&Yh}6d9CBq&|XDI$e5#KNTas#JXNzziTep6QxS}M_L0&B7&m60=vfzD<v^b15mLrm56SSBkBAkZKj)%<8w&CY(Yz#SY{knpJmLut%37?GR?;~MY51}DKFHnO@I51mjzx0BJpB^oxV`3{#Ha|deNa(~r^I_F#1PrYN9)8%lKm!f?5j~hV~ySOk14rriu8;)3Np00KUFGGXe!!dGp<osNmra<$*b#(YbYg!F?Hj_K_p~MoT5e;AulOWN#ZaTA;vylbw;j`bibYw56Nfj*w!$NPS9(}IV_~vDkQ8%(}n>8P}O20t>g?9=o|!^HGw8H#~$Xqi<6Pe$`fd%02X;sObbA2m^6zMmNt24z7~zVG<MXo11mseJfg)=SaxDwuKTmT7jjfgmxvf=B};gOA;NiL<}&=o6jMJZUn+cwo_sEQ{c;Bh$wWC<=Ym5^(R8C3#F%osst?Sa&Gw|^1sl}(RUbz)QCuWqRQ(pch%@svbFxQjq%;ebl<W0zW}77J4{s!V1crF1^XEJ7>64NOK&UJxmQIMX9#T33(E^LakcoIoNh94%lQajg&Z;n(J)PYSuE7eNE;NU(!ut=~%B+Ku>>#*bi_V5dqv!JGpas1m7xhkZ7wU`;jM)FWs@c_`UyiH3xr}*b!hqieT(z2cUBNkFC4N^F3w^w4i26;|tBL~>K%XTT%98Si91R$Cm%3p1IKw2wvlJiBQ%M<kn6eq<zBRaywuHAjM|l%SGf4M+rzJoS!vRG~hIlI6`h}^$LDqY{)&pBX<UV^0WE5-u-hJ#1LF<IMntl1sXM}4rp$$QV7`}lP8X0jR5FpwN=Jax9;K*KU?$%Iv8mBn+p5|NZ6Mfy)92^(3_KW&^VU9e~LaBPF$Tj11vGi=@YfA<AJfzvIIN<AfJm{!zG=(%MAMz-#xI(5m9?J+s5q^e4;e&%zDL2E--IFk3$)!rRO@qE%C1gx67Zaw&8jpxUO8w7RO*$^Y&F};`)8gj&+CR(yo{fb1z@Ad4_CSq44B86<CNeIc^DXPHh*bQ$%fT(ZSqx@7eZe0F88*K!fnllR-%h@W9zDZ3KVq>w6dq7dG^;WBH{dz`=lP})mMTq~!42eYmhQ;P1ZCCkz-snpBz%`F<rb09e4&I<Q4Za4PjT~-<jkFRuegXH=1w}BGxncwxSZ+(3q{!Klh&dr<-6QbrqvB=M+4%$l6lzmbl1y4&HC6FaMW<FXbdlwutdC;hdrM<i7g1}%!PewyH2#lZnoP~*8Y{@Ea_VVZQdRV$N>7=k6ORbo<))=4@8~7GXV^b+AWn4fPaHdb$X~^jYoyaz*IUu7_w_}g+v7QSZYh-h-wmwwX*EXRnt;)sbI9w)DsT~vfmiA{Synr4OVwqJO<S>?10p_B{(Toj2M}a4%7?c=)cZHMuD3>4=$L7W3f8Q7vNf}xpI_yS&MhpH<vjNm!vT?um9&^1$KS5OKuE9ovitHK&Dde?M1t2-%Clf?{3J6U!A#nucXE<h_io39ZHtm-u|$CXsvb}>?y#^39uCKfOS2$lf5YG6qd0FCV^<>KeY11|MixTBI%C=x3O>wkLxjZM4n)|()(XKSzi2b%I;p;9u%{%FiJ<Y;ZLF}HTxDuYuf09xY~$2UHTCQyu`JAfRgmk`))qf!>Ym;;pw26KCohPevfU_QlDQ!r<C9f;u5>a1du$7VbOuc&H(#NGP1%X`Rd&6nUb{t_a5U(3zU(zaRaTZS!m~FdGhuxBwmd<A$7Gvp^CT>0eqwIoCcAMP6=;Q{T1K7LZH-J{kgj$Q2sj{rs1*IGQHq5o86krLoEChzLDo)_>ELVm?*aLc=Y6OoHdLwBvicQqm7%3w2Vy~DGy>jwh+tM3b6&JR9efjn-DI^h`6rE>)fnZj5x{`iQ#~Ph-#=n9SJw_cDV;(M(OP3+klbKB$`{AlxPz$#WxNRnDE-NYBJ;onG3OeXX`m^u@KxzS+c-qkHM8saEI3zWFpyg>>&lKo$tB6MMV{RxR9Bj|ItSv3Qv1}jwCSd&XfXeiM=x`<)AaMKu?qmmQ+)jV_lieb@pcY85Ww4B_54|bH(+5((hS((>W1E+PlC}TFqiwc_cB(<ZsIFl4z3Qbn(NcrICt-)Ib1-g<G((!HqqnE5CiM5C5iy{Y9$Jy`x<6-c5!6y9*&_U}&#9p6EF1JQnW|cqE4F633%`33G#TDj}Dl$4G|C;q;_w3caoqN0*Zu8}@@y>=ps*GR^ONICv9isJ+&$8~(Nl()^3?x2H~UN-zg6twF(Nx83P}>gjtSe}m&KWzxCU#x<d<;&PolSOu3WUfU_UDh<1?Q}*nyq?)3E%g&*B17-l%$a$VCuC8#!taDW>Um!eh8aC0Fc<!NTgfGmq)|zt~$%+n3bJ*j83c8N#dBTV*4fcE6E*Z)`DZLk~kOR(*tB}C7Wi^!i8l#xE+EC}1YZRAmckPKzpJlONZ1ESV)1`mi{m4vkkU8|e`UHR%2=m~{KVME$iz`zjq~t~tunu-AjbSQPcTKk0t3=SbsjxSy=~PiYn^R3r0#Sb9HwRW-mGljP7+GPIXZ5g(0C`1tM?G&=3ah1THmoX$#vRgZz&uNn9V`)KgzsKwTxpmhmczL1G;;>X(6C^e;&wLCr1BgtbC?y9NXH0$kxdK-C`6e!_c*vUn}#kh9+GTx1RJb9ke8TH!n8B4-}pL8Ra(`uw(^;SEDbY|1I>a#y^!va?eJ2(5)iz<*maN))YgXRYrb(Zs26c<P1rrV?5LazW$3HF6-L;8{OeVo<izz!NeaT?HlTijtJ6(bVWuV$b}kA>N4IQ+QZ$b1A^pF;D0TbVK4eph43!#zo;E-w&f#A%4eLb~1a3Nvz>@pCVkl@`j?3rXBmiuU(6>yXYNReP;UF-@+;9b-C}A_3W^GKfNJgWiwW5aOp^NyA5`Pb`;C3o)?9>80V3s7!#K>O9X2DHe0pQgdD=3dG8$sh|m;UOk0S!>~)D#T^<)h+cN2YLCwDe_Rlv*GILU)a{K70}<Y9se@7Gf*NQ1>`$_YrM!SPb7*AlzxvX2O8U9`{&}jyTc@R`|FdSCO}f)#HYV<g1JD3onWlMM6#{Q~vo6?R8-mFNHYRsXk(JRmQahGh6#5Cw*95j-s{cVPjGur9~mMK|R@<Hc_t?+x#{G0@iExCU-1ii$!}ON4uYYh7S8@MGk1SLkJ)yw(?7I8f~|D9zl8>XK*_%9p{|B_=xzYc)C>qC-{1bkMIb?DB^q^bdIqnM&s`4M>%@A-8_2hg{m6HrL5%RUJ-GDp^dBcUOWbZC}5X1n<1}Q^#jX!aVRe7#4ZLa*0$j`#iddq&k6k!wB5n5CM!RUJGPWTM%*Z2+}&g_Q&AdAa57%a=XBk~>-|6JFl!M`T0XS{aU}_C-9)IwKozVDD2~InJ(=7ULM~nq@q?qGWzd1j!I=pgw~NzJjg{X;nd5HN<P+}~318)(i6fz!4pVB(RVp8jN8~f5ieA!j33Sv|Ao$Pb>s9sxUk9X)TI<Qkw-25DTO5%iUATrkBE*8aQN=30OOFD?^)0RnHO6i7Mc-R!I#r|TQ`O<YPo&|9Xuv8p2J{sL(H;&Inp;@+FcD<kDt-wdub---9Q1tu_(|305jE+cdG}&Sl<eO*`W2j~lJpy!)stGrz~DnR&w(yFR&OBiIy@dAv7ydmIPmVC&?JJ8yjPkeS$-x+vJEu^uf$x2mg3JVyLc(X0xhUj6gt2xnSi8_9&100WCsIVFOMr|zp}mjT>@(jfp3T=+5WtJC1@*+eVq-uZ5~^`07O?{qMPm{lZrkdklENUgz?ZHW|=O28MU&Bs(tV050E2IN)emutcg(wBJ+J8<+VI13PKh+?$^#kF7P$K?IVciFJ!9mUd%fUqkpA)`6!8Uz6n8MuX3&oIqH^XBH8PoN%x&(R?Gk3w-nNJTF&p&52I1iIc2zHAt3!9ly&@eC0KZ9aD6I;_fwjLeeE4Jc^hndi@Cf{7=!7!Q%c9j0#9zN;?s|3ubccRapqVLAMo5H>VO!F(^gKpig+iB=MfbOU*K;f&N$M8pVVH0#2?E=S^|Oam|3r!s|W!F<e>&q+4YR9NsA!6r`4qQ;i+6uy7{0g+>&=;V_0Pw80>%SWKf3F#MpLMw~T7O1D0@bY>ZFkviv7PZ1goJ{v`(HlswspP#(xfI8)>EpcH84BK7j(sRA?Vkc#NSWmX$u?hE7rq#dn)xh{>0GzV1ft)MhT{-k_W0(#SgdwE0=t|2kD|3s(<63@e{Cp@q7j|og1gM+lg`47eHL~p`@5xL9YSEU-vS3Jj+j6Yq<H#H}e0*@Wb0r?X!8movWhK?3P+u;U<%r+AkRLUYE;HJNTn3YtRZbKPdGOu7;&=!CyDQxP=s`(as>;7+NO0?D~6F2`VIVGh;G;fg@Y&eijIZQXD<2jlGx;dNA%myd)=mI%&=mLu8Hqq<e1jT+b%lglzQ$+diGy6ndeQr5eMuGKZOxYT3qaw)(y7cGLwU7a9;BkN_hkxSvWM;S4GXybFF9^lB%%tCpseWN5Brl}9$9g@`wzI8e>RwtWyjRj?AkPBe{F60a0w01=+?<LGTu~p+3iyZ-0ts8s5Q?q?O0sT04Po7F3hSPy+Ck>3b;}CSdhSPaEqu;$LLu;8!rR#X#MC0H-xwg}pQ8qrblwFJm|MGrKP@i?PuWd-HRi0XA96ZLxdhRf-sCOI%u??Ocf*aTnV<Q(S$E^d`<2WG`m9p8?^y2t0{_EPUkyFpeNLE)UIsgJcu(`@(}ER@N&ZwSWoArnPc)|@EBrm*<<a{cPw8Wki{NJuR}A$pSMxlzL#_BcxdOUJO*=;bONi43{Qu7%|1W!seO4rB_Xn{58jm{?WVKJ^_SG=o*xeeI*B={WJrLB!Sg<i3I~dx!c6WF0OzADTvfg@o=>LEHhZ3p-nFFB%)P};QH#B8)0p;Amkl`-Z9~KuzcV4zIp!VcWTXd+#JZ@?%TU3Cu!cL_-{w7hnoMl~`XKgGX6tMa}ktWW|hwx>II{ZW&v3wAxz+fIxQ;N969%d=$Pqtvu6{bQVTlZ49TpTc6AOV3LARsURaHX&s=?DqyP!~L)vWP^bSR%p!!Xu>{0t+mFGUadhhaYMtU4%JA+L$?=;dp2;IL^7Yy#7EMYUp<sSKYafvnrP7@jlP0wB;oq%HqOc+)?V9`kS)9Jw`k)#I!MuHDcnzr1e<wQw#s+#6*Jy6}rzTrwx-7zl?F#2$_JGpn*mH%l}AS0$Xu>2?-BoC9=VO$A|<65D<r8ARpPEg1Xxy=bUqnwSGPxoAzi6<?&#@H`KPbQVKeqA|oQj7h0duA5274BGa#((Ym{j{E|4kv6dT?(VR=JIvO%MB7Y$jfE4#$@DI{~QdmqQ<^sClD;z*XOe~17?O+|I1H}XfJSn{t4-g0sBHsIzm);9laFC!YjV<wbLPW5@y&o#J))7#_fx@q>xbZ_w`S2iO0ttwP_P@Amz0>8y1P<?8%1ALbfP`CZywXbMM;=g+5TWa5WD0#(fyf0U=bYU+&^jW>1CPdJtq-#yV_G{rI3D6tV8R&?0clVp2JkpwG9>EH2tXn%{-*#A2LBfdNQKV~RDhXi2n8HK0pY;Fv$VpYL3PQwAw@+NA~YwVI|z4u9wg5Cl|E&%$wnuC-W7FZx=>uugVre}{s|Ee6I*bYxY6a)evcrbqM}ZCPJBA^%OB?;APYzZxXBPidl<bRWk<}gDIL@LG|H#-_OmG4(pbx26u+dcNC!u)Gv~^QHcRX&KVP<VMuwD(k2x^}2e4Jj3=p7#2nt9=1PKr(A|M{b|A!Pn0}zlv1ri`YDnv-&@ZJ%Dz!)JQzy>BzfdVFQfZQqG_qWuge2U}GDC?C!|8JaiPAuc4)vLAh@3mj&wAN#_ms0HS(dkQBeO~-?%1UFr*XLvTH~wEc9oN4%#*bKDxBnHt>D8THjO|nZ8tHXB>3ln-Q#|9#OXa`+t#nrTkNyAs<E`&hzQ3H<+Q+n3I<ItkEB=Y6w3I%T?l#Ih-QxRrMvv0pWu3Hs#rWq-uhz~w|Krm*{js#SQfcSEoprjsj{7I=SS9@^Bc0K2%PZYw{adNLGR`}1bXn>Dt+GCz(_WWdDV-iGwjSfl$5z(s)}LBwrw0$;<da>dU5N8znF^=IlqU`8gUQh8cub>vEUY~i%?5*YOXVW-GA<KQocYpcyVT9WfY_NOfJ~eH#>XPDJ?WC@5Sk~2*GZSe^JNQ&xLH7%d9z{L)qByNijV0MdjcZuej^Ql^v7R1{=ep8f1@{#zma8evr))iw!V2>?Rtb6rqKO`thM^k$?NFl-chv+oz>)h4Tr*4?-ezQ)L1Hpw9z=ZKGV`r)~ow>3;#6>T{xTj#-@yB{ORbsOZ-`)nA)5xU6CfEHOiUYf6tP038UsN=3%hI3k6Mn3Ns~g7Z!+)nywx`7}U8jIp+<T`a?|JK}sFc%dnLYPbh7WI5zw6!F3k4i(#9xDU~wHh37RoVe9DeNQBw=Xnhjqx!D*OA39p2`zxQ6cf#h-w70q0<}x@wbG*+uJuog2ZJwttVbUcGgvk<aChR_HKQtMi*in6K=&*Fm?YTJ2893Ai>ev|@3Sur>PiL)493ymYp^Pv)rfCYk{9yCS>JL;?2Gy})My_NC;o<R<X<2bjFhs6G>l{a+6<v{AKniuU(MeYznw1dCNEj!QcyrQ&G)pAWNTSy9r*X`q<{%|8i6+XOejI3NNTxZCOQdYith6~t5{}04nJ^C{b{nQym}25}iD&52n6@$mQjx?hY&de9)-I_LN2@R)Lv_N~oRUSv@sfXRYP^l!z~GKiDWju|w!)XRHsfrlSI%aRAAZzmhJ?ZI-&q}+&T40T_pr#CHCoe`3N=wMG^}9g3{BOQ%7hFdT82SPP{>m{d)a2>k1{E;()3^dqf<5(MGnFws}dN+o^Rp2@Xbl4Wsi4n9uMj{d@oB5^7!XL0aU%2a}_-@(d(9TW0DH}icrpPqr)QItj$`Xw|1ul6>0-L5ycozT(f@tDAzolpHNel^je>HeX2^nKCW3Gmmwx$m0HQ=?Gnps_S511+8Ht)(s#M4(ryMxl(4bu^SLYy*BIN_=-SL>s;^6)SeJKQ+M=7rkUfu0NOW{64?c(|=jhQr9tb^ErY|1N=CY*A(=JbA9+add&7)A#Seivq6xIEDa-HaPRF#b?YEDDz#L#(k{IvCHR#lpU0^>{@lc~xqfkOleNP(g*3f-0PWeeGYy_B2`s54TgGL6Pwlrs=TMehf|B-0f+3xh=&ikdJ;FaE68Y0u?4@PeCX^(L}VfkOEUk7^TPHk(bE0w^ur8Yl#yF;x{uLMRhyHe?16?eStCO#Xa;7<9)b?8><~w#}EY_Kh*WFyd6CjSUIQ6vZM*{y0F9)E}NP5-ZA#R_wAw;Q$(ISHG{EGyGgvc06#BFh)CHVi9{*CqGoK(v^)T$FA@z79fi)XY}XO7sO1{G%-3QY#%|?Izu#NH1*&f9v&cOVLlh;S(ul*FO0*$8bhlZRaLLk>2#`|Dh>{+qfs3$W9n#A$AiRO2IwI1s4?eJ#z0M(`j<R(HBUC2wec*=UDxE`sP^%|hkQLe=<pueA)?x%JDB7_1IdOYN*)jN7stKjoK=~y%B$RjgX6Eq(H5<N<0@=)L!><EbceqdEmCZ5dC?+a(ehg4mKdK~a_nUHcsw4@)a+ueN*2iCRd{b*Q>&(mCxfR|fAw44)0Dx}J+-H^WU;VI<17utD2k#guhLA8Ra3h<t}-?2Be5)PkzAHXO-fd#*VR{3&R3_cjz#mX=$hX2EQ*?_uBfg|U0o>ZGP%ptpA1o#iHb5Xt>Ui6u$M8Ft|0Fc_MpKx3Jszte+1N{4imM7mdVnS<z<d;8o8;b31xoJpeZzvkjgw^GI5>j>U>)DERH0(I1|a$n7=tMlu?_iI=#>9bm#M#no6FIjvioAX58d5<Uj9=@&vs-hK<!4J)X`{j~>Q|C3Gj<Kf<V;bJ5$Ywz0n0a$uLey?YybY|>hzZ2NV`^`eW!iE&CaG8&S0Sf_?-&9X4*-Yi8@N!y0nV=Zc#>^#z+(&cnbLhP(NRwaw}-9^lC)NC|omhk6F2foj9b15|(Uu7dYy^_}7#3gqa6pV|ia$tgyACzZpl6{3y<Qki=VHQSb{o1-buQm^Z$ut+a>-t+$OslB1SV7%0n{Hu8?M8<UVqG0_&136i$V}Fj&aueB+`03HD0g1NG<v<CVz(4V4YK=^$YJMjyg^JxIBAz9KlY7vwJlR+2=j}{W|4)33Y~~e1q6)63sKA#x-=Q&0ljeY`A8^r$XqX!nA?u5FACdg7EeMrC6ubasA=SblX>m2H(he>v7P{tnS}CLpX$=aLfcWS5|46+#lzQ_g$vO2+?6S?D#qRd^%%P@#~9Tfjr_41>WEPcGc=G3AA`D8H^V*OVb_+QWnS*6Jdli!4Gjw_TlumY%8_Cl%Hz49Y}t6)#XbCvzOv=n5It!EkzZ6bq~K(9u<JpXENPrD8|yhzorwx59g`SLeSsh>h$4{;;eZn#X2|7oap{P8f}Yty$6QgNBj^bsFW8VHL_{>8s1Q-%EINR=@PL73Ld_Foh-0a8H%Ed6k88@3WufymVJa1V{o1c{T1;hw1r-#r*65bT8u5J_@sBkAtdv?iufv6j1rf&|F})N^TxEQa@Zf<~aBv-hN9hp#K1@hRP$+^ZH{=CABkqKk2mo~7!6gGoLq<9~5UH@y5eXs?qPoC34@CXJDvtIsG4ViRLLyhlKtU9*)fr|z5M78q@Rjx_tr7pEm*Ux$ji%metyiC3Wqo@uz7|Uwr%y@kPmAk}*d?}iP8+>m?9)nGTgsobt$aw`<Mekq>%4MSuO2rTE-#cm<)k;xI=#w@-K)p?)n(gjrKQ-`DeZh1{U@asUi>~Q#cr>y@JeVUrPsQ=KVg&>_uDxC<Bd|r==XY+8LmIH?eV&e?NY+{8rylJ!wD;__UezX6K0PaY2{#oL8hp15CH>sZBnz8r3n(_yGY8_=Kk9#YhV|T@69^?LubxucbzXf<1=X(x*1{q>Fu_QnI#(U<R?s4Dj<xWP%hkUJOE|+(W^E#F~iv5a5xbZ;a}qT^Q)z^N_pKOP+W*0AtC~U3t#V@UgfP*&d2t@N{d^5rPDUO^)dBYue}tarK9;!-Kd3)!Tq~LRl@88j5aL)ZM<WZqhn+i4JV;n$eLv^=Ci85GACg8mo&JB=qY_nR%(+mZ(P|elV{Ia>3LhGIqYuMwKCSs#@T6^Ou5K3j7+0UihPLiO+(G($v!Zxby8_%omHb@kE&)HCBykeZimiLX~p<TJf;y(*q7pK9i{}mGeXE|zv4@sdaM@XId643Z>5i?z4t+WUGSD-TkU+H^h!E0mNJ6UY2k#hw_+(NmX}&wXVr8n)2D)D4aM^X+i1EW4~)h}REaXA>x`RCxU9>9M_ZJ4m#zMHfnbS%fK3z#BNdSghiot~5Ogo(bjEPtV$(q*w20KJMFPUWOqR-fm1nG3TN4Cl4Yf+spTr8IHnLapMh7x=C9?{nrcYCqu23CaVbAG!&NK&#NQlkaVTR1f8CZmYpyp%;E^^*1s3w%$Im{3RkeoCGK@m>Q8x<Vgu6h<0oUF-|OhFVXQyLc#46fohTSnFZaU2>jo<5mam{>T-AOnIhP*LXDZW3jwJ;FSZSac}ipF|dkBzMJ`SRhfA1D>>~gj9@mr5XVU00Hw*04O37PDLV_I1Q61aX#e3N|g%HB*fS#%2Ft1m|<XG0AK(B00000pG?3}Cg!PDyc?EL-oCGV2~Nrnp9+)d5W3<Yvdlj9)gv#XvEDmN`wU1dM)^tmgo?Ej@wtE-iFlYG9(oKMF<d4I97V70>>ryx<qn9KD2GZS-REhu=MpGl>z@F0N?ihl*e$jFhNyyo*RO_#)+>%-(M*Qnm9uS?mG87ezXb>xN2#r?E5&A@X3eu|yC&Uh6Ugfxe|X*PzB@#Fw!SWVh|V+_KPvABBJ!}R(8Y+x;AKL(Mz;1h!~ua3;kocjR(y_R!ln|sSV{`eTS@p{d@;I~pICdNa&#FgLXG@mcn>{L4m(9b2^T@6;^-gilhJ%Ovgxp)17dKAWXTLTAdoIJgU<pFZ3l&auozH-l#+w<TX<fLYiPt(6tbwjNb)pPx-{nr@~y`ejrxJjmBXo??E|7IuBOLeSGrgYk-(G#JQH>$C-~8s#L_}8fddGrlOtR@EEx%QB1L!Ec!MI5jJ5t`D~A|{qK@1pNjNRh#897nBZjFvol+6|&dcQ`vU;v<kP6Dp|Iz~Dpt2@vBeyO|lidp(#K9E2wmSHGjBiSrX$#i9UqpMF&cd@i)pi;7z)eNI)~AId14XS9jzo`S7tk8B7FEGWdmJgFmM3mYi{2cOYsMpF!`Dv|87@XqD(i@F?w&kb9IlD#G~+@~Hn<q-rfImpV)+FhbzeJJy4TR3m(C<RFvfqAtHwRy2kVSui`qa3C^ID?BdmSSy6zGbB#{Co&6||{g0O!yg)S8KjdJKI@BK5~Ny&1qTV535AERQcf1YO9`FzXZU|ML>#&TBKuZn1DILgD3l}tIO@OcRB_&5yKuMq#Cj#gfXbvzI!S<R%RU&l2gE*472=pBd;Is;bl5`iv`@-?U41QZjjk{e_w%WFm}Y&>T4UVPd`TE$jwQ0KhJFIGqU!}IdCaB6cU$ZckutEHJF*c$BUpeijW-4FHS(OAyOF^67l%E9UD7%T{65!&p)yTBE}2h=`ETP!{_$Kt={LSCnGKt=jed-Vgq#AqCy<Zp}u{J+b1Lx%uqk%;YWxbxN|^&2(S^v#vXOq3NI`wh1|kyRit4USJr#gPWbKMSZGn^I1X$gOl%m9z&T^d&-^44+0b;hHt8G;<6DwWnvPy!&WfcWa4RM7C{fx<T0;F`4U`do+TNX>NmrpCb9RaNU8{?4Z=xG7y=0r2Zd}5qi|S031QKVe0DVZ?+kl(mNxFSZ@UgctaaY@b~o}h(eBo;I~T%LS80#M+_0^i*5{=Ht_i&CQQzDW8i4cWqWzf#Q(i_rX3E1pJB2%B?HF$tC^ti8TJK>X`k}X<&8$7K<_uzUQhdVE(CUbet5=^g0r?rB9@;bRY%)E@V9gH+@xJI{4(^%`>uhQ3AqnpEcQFbC`qNT506Jnrc6=<4OE!9P$SuKhAvS8=h8Z87UJE>7*XCawFfx@qJ*Rdj<G3XL#dH?szFh(&8r^4TXv!OEz7b`Tz*5Zed~wcnsPBi$qgfv+$|V5j1ehob{iHNoOy0!B3wD7_RnTLWNB~Vy>)LQPf4BHnkJ+~?szj$-V4lVurnxv;A#hU1d#LbBbp~wbdsm>?&#*M4MLP7kg7#<AoZCC+oO<ra&#P%1Bwi~-QgZF&1x<F28m)cq@Fa<uk2WInv<o@adjmke`r)+Xi5$A)w#vy4ilM~AFKnf*VHwr8!rr-guSwqC*8Rpdb&B7hPVPNgPR-yI~Aw@Bhe2Rh<2#_9>6*Bz-WvyAZJLzHc%vuxOtjHRtAtpHG3h3&CN+LOC$@TJ)j5cujBBI^E$M13}V+v?)*N^2s_4XGr=@EKly};u;5K#^NZ;!+p2I_-YF(UFQ>{2wz^3yjNN0h@S=TYx3~`13~5R!>II8aToQ;ZlmmHWPUcLSHoP^?5fa!1K@%I~CW<BYIg}^f8z@A`+`wYUD}X_U)9K6?-(?qSu|pa4(e8_sGLQ<6lckDumP<}fccG#jJP>x?cYSjIZMo`(Y-Gj+)L-3H;pbluPrm=C$fIX&^zw~<kOu^=qy&#5S`$-UHZ~r6$Ti_<YxSDi$NO(86{goo3E;Q`%*i2vOox<bfLoJzWAn}e%Nal{L8&y?kImL7&@uaAO81?|DYYdGeuK#`*#<t(B3=LE3qHB}JMdWPFHKb(`2(K>T<0%ROz@2&4rYrV!0YJqyIgPM<3{^msMV}A^;5O}$O__E>X8K{DZc2jC)W%0Wyg5pc=I$m1g?bVmvpwmMmcr43sOG7wAcC_J8eB_eXBCIduFy+r2O3+b5Y3AvVg}xeaq~uvZ5;&K#sZ0_^$;ujRFiv6gv64nR0}QNC@~#mL$MlK9P^Cu>q~+_SpixW%@oRb(d|15a^SVG(z-kUMqN|pvA`7U_nI1k>@p0o189F?&0s@OT#HZ34N9ecnK9hmoiXCP>shZ%{_<as8^z6&8MdOqUKmD?iG%jBEI6O*eME!E`Js7WRcBDqK9ibY$-6|PT6bVZ^f@QrkYc5RxhZ!7ru0A46g*ki-^d#n_Z6p-C0=qtGk9wtFh2gau8LfV9}zLRva}Tk3gOuJ8+TP0L-9(h@&5|NVL%^If@ay8Xn&=CvR4eMXScR@J>e=?TnH`{2Cv(B$sEOkD_XTIYUeE=}>q}&Rh7B@!nucg}E0P8G07%c>W+>W@T}Hfvj)%MuVXDe*)!KTm6G191J|sdn~h4zTfLmlar9mrs!pXbWEou`bvz*JK(|SU=f!D=;kkgIgEY~Ic^w}<$6$c!68{t(wT9nHiEq5t~@(?!gZ<4CQNz9dH8p<3eh~{gGUUb{YdBq+{OKLi_ACz7`OC+zILc_vUgxNFTsOPQG=wmJsG@o3`S077J}E}?@K;xS&u@j^|>}wjzIr_;sZkaeEjz;TWayi0g>Ii%@2$Jbexb`B14H@M6O<G!f0dVAdJXZtXy>kgxd+4!qr6(c#v2|=#JlTG*RU%fr`5O1>&)!Udi5+w*=3Yjv<gACeWB1HBfuUkio5!w|bmUZszMoKio2hS>18NbhwT9T{%U22TTJI#q-oy@4L=b7UT-xv|hJY72-F7J@LyI=v+mZ`!~LWkb;nU`AX<6vhI&oB1+re2|xBPW$O0=0F<=}HHe;Oko^V^E1bboJ6XH0`>^%|MZ4}jvW!a`wTm7HzRw?-_ppHfqe#)j)B`hZiLD_$!7?~q$h;+lJs%UDT`$uUJ<^!FfNPsz$-lq-zUAq1dGWW>5=zX`AO;`$<zq-rsd;rFRcVzd(MLbRAlU~Ej|9>Y#Q^j5k}uEq_Biz*;>?X=C%s~)Accg+3CW`1iXqo_SWFdXTI!6mt-|Q!v80dHPxP6S|B(8w@LLzpg@J2hxofQoK8yhN4MA`aBBUyVhf!fp&p+C4QHMk0LJAGy&#)vD^=<+KbEzHg&aweyS+SJj*>+bcRJjV%*#d?L`XG)u2z7FbqsjFGLtco|Yoy?1vjDo_SVAif%lUXH36}CVAqdkcbHM~?donJ%vZBQ{N8=kI2zw?}xd6*q?!_dcwbJ6DcC$4GSp@-pT9`a&3-`EP)2w<8h-|(J5KAJG-Qzd)`5T(M`idJa?7Z{goC1%(egWoA`*%yjg0^JHRCQ_;*Fd~c+^nDbu`)j+2M+QH_aX@`<O-m`JRnANFvY0jnSPMbfdHhrh1fx{3a>^l<^=zxygz8dO|A(y#6J4q5B&*}$Ee5Z`3G&6u+iQWsy+R3tXRdX21jN*iz1N9y`u2O!v)YfY$Qb?O`h#VQ*ka*fzZYr#vTXXwMKp@CN-*pOyv+lJkqX(|I_BDZ)(6afleAe&80)aBpXB=7x$iMZa$>)+wMd1!K{vtw{3SAzxxl9z`gDMmck9)M=kvv`<lq$cOsmb$7NjN3S02+&WWz+)_#XK>470tLY%+L;}x6Rm~G{O#ks`o@-G+7<<@2u(hAW&tEP8^nKCOo4KcwF-w4szA2Yu?9q~XSNakfrz-!o29bZdVWv}0+z%d5$%9q_n%^Qo$YE8X30+uaPoNsZO%93AHdk8<n@GPtqgCp@LflO(5>7}`rVn{)cc}{dTV>rUU$#;4{@`<}kBHBvsxDK{js?4d#3_$IrsmE8grz;@7^fJh=xCX}LU4UI3{YnhSD@*?>G$r?5S{sS#{m2;zbI%%)APqHO!V|tZoC+dI!K0ns{9-gkszu;IQ63TR`PSHDnU(JEd~u>_>BUpks8~5wOOXp+2FB7+6g36Nq6zzhIVO3BwOQ)DzFE3T@6gM*M@zgJpW7jxT0H3E$iY*-Wu=p1EB>C*t-ofTKLjjwkV_KohZ=TAb$nT2kcCUIG-9zvacg1t<_Cxn9)0GEwrw^q{d^aPq4e|O()l9gvBD@!IzG-|IXCz4_Boiy@Cw(0I|ZA;BLDr-v>EPK=Tn<CnGkSTJS~hVii*QzZ|v5zea6TgZo31>>)q72h4!0hSGSmYweXDLp$*q!U{dYSx)Pq@j{&DTz;uz|ZzY4hi<0VboAAkT)d=hYQ;jZsk-t)*pe{5zzv}=u+KS^XvLj2F#@hzn4Of4td6Ns%eHI+1&!$CwlNP^e(G@i-RXqg7mG-bF7fzb-)h6k-p5zjuLm<|{22Z1i8GPv*b1a2<hs}<_Up@uGj_+iYA6x8*q5EFwLx`fQ!haHcfK}(!9o&J8@6>4818KqO#6@aFMbK>Dp}o@On0HON7JuvE51gxOeQH-FK<}s;&J-gbQe)cVAxNc5miz0Nf-1~4W>%-n;nz|g20NS<r%h@xK7n#!(d_XJ1GNm(v%z?!xPidJFs80pg{%t&<mKjNcn%uQWd%)WSjfEh_X03_d;@46@NrS;q=0pU)4E&1qrE2{QgnqoEea_QUK3$O03e{QBeXzpt-$xbSSyUQGnDNQSz=3gaZ*hNRy%Y!nTx<LGWBG+L%eaC7=C>SA#uO*fhEGfNfR^nUcX23U<!lh>7jsIJTN>H`8PlmjYkYd;TmVV*JilyJr5qKfaWlqBQ*YwKeRHM#8pGAr#pt`3Qu#LLixi~r}1ooNJ(wT)x4T{t5YCuh-d{)Y9IN%=uZl<M~nPbrziNAW|OHrQ#xZtBXjLhl=R8Cc|85-4flvTdS8VHX>l7HKV{qxumGL*6}uK0X-uQfIfq;UT;|-$_fbtN9Hkf%)8y;LSnYY1`R`f!qPZq+6jwSYHHjfUI}S^hC?TKYO-7p;5UQ?YvOHMqXxW0}rXnpfJ=O65Qa9>3l{PqoN!b=?rX9U<3(Vf2q_c(ns>kb<%c;Z)D>f0sl@S;)G@GpF7uvdV3{0`jPY>`s!o5`lJZfBx?7$x`P@B|D0l4;tsU$h%uGFs5=0?~>T|yl%F2X|~dm!WYa`w<j38<f76`(ojk(c`>4ig^Fas_!-6OrdQ2?PnVyO6%}l6i@m0#4M!xbWIx*GENSd*j{7lyL7@Xji#|TyD<XCMF*PktDayz$%_w{2bBkK@tp+P*v8&;{@d_>hEam+wqio;&N<Mnq;!s1LHok3r7XMgXDB2G;B1_&+#<WszESFQIX;ZcE+Jr!Deh>{E-}2Bx+^vi|k3QKxcIvqv#c@lTg33BRZquv|4MtuGpLMl#rJm2Jc6@mU65Bt4ySEPq%oMM%pFcNFO{wn5T&c$AUDllQvRBr3Ex-akOfVCCh^K1fa`TnMx~xyRxA*X4FpHGi{Os_!l4EQIhf(QjT=<vU@7G30!u2O2YJ3Aw-VBp*-LFRl$i_!>EYOW??|)WTOMmH-*oaV;D?Kf3-6=;9Y@GIQbmaS9do6Y<`}^IDwl95(s}5ut?VvXHuV<$`9+jag%bF=~MfWlOiT*0@PuJ^B9Yn|8*Ds44s|TSNuxq=V&(CTr8}YSFt^wWdIu~IU;U;5S5Q3a>+nOr<)PKm@PV2fkXTf)zNz<7%3bn>MT|QGuMgRF(Nn5MQR1@2lN_6l@z}0AC|r!z9eFD2Lv8lLL3W)E_7QeB>Ms;KMRd!m34GwsIO=KI5VEjKU>i|8)){DS#RJb8IQ7w<f_{hC-^o$5}UX3cO;2fc|I!wTyQlRU=-;MB%dxM|8Y({Z_Y|lAeOBR=#i8ozF5Z+T6%_%wOVmWnH&mG5UBGHD%DA21HZ+b1vsX#Hw1->?)>KgGtuy`;5r?nvIfL{&d^pH$FueSEnMX7_o=r1L4)-!6M}C)O$>MhqtzjNwh6NL4g?O@$*`z@K?Utt1*v0)rGSVThpvkju|9VC(_l%odX^QdsNpbnp_~5l?q7#&N_&{a>1J+amu{I*3^4ozz`!V#{^nn%F%D%KW14AHSgN>b@f`Z~yoFQ8J~N@$H{`g(H!;7Olh!~e5mRTzFBo`poZ>e&m|Dpu3&EF$mli~P$6dTTd8wjIkOO&ki82c_VTCJ*C91^E96jXoTY!(^1U7|v!UGEjyIF6Sh0TDb`r^hN=$#t4K<YK0cbLQY=@b{%z#*FKhArwDqjYrQ!u;31<U>f15wGjAl394CglE61R{^wBJH_nD^r&lC$pnd2oIU0`=m$;h>#Obhybw=4fJ}Ydk1!PBdPo({&4L;#EX+gP(=s-GRV$f%X?Z#Zbwf`rOX;_ak1LPe#udd)ixjBtdjz+{llZo<F*O6EA*YnNYR(ymmfR%UWWp>XKeWquYE@CGJV;eJj5}pvfML>9nUuy2i9OV-WYbo7%$sq4F{D?ym?FO=w1u2k=VYvSm09U5N-(wV8zv0XZw&VrcfT&6grmoRq{WI!^!|=>k^{&ud2Y|p1sOjGA;4C6CL`8GvLXon`x7o2?RSSqy|{gKxOCY}@%g~`2wfP=xYTgAw<L}(gH^qeh%ReWw9zbssF<$)m=8axM=;eb0Z3cdB--5?Ep>)kigKjb?FAh5fw6`&VxECr2UpV}BC-407B-96U#U~CFeN3id(x*9wFWaxVcTo>T3q2oEJ%(CQ=Ng*jvym)I?zd(&q`~$ejbkzS2z}D+Hg`AY6gb%8ye`v6U0Vtly*IVC#^2|_g1`v(i*Cy1_KVfKK5x(|1~iPK7w93_^X98Qiq-UcWdplD4EG1guV=w?_C{6@6`Z6AUzJ+*@4oYPj|7CPW(|OGo$@B6|@^Y<8&nYVWm^iYaH&fUOkMT{b}qB+7(IBL*RjT?aeK{ptQk`r!nVV;yrl$!=n4#`{=Hd6F_!i<(7fZzJDlqVSN;1L4Y8Se)Q)WWn<{zUwN{)@J3QI5n%foDIEWcrT!*2O>CtBL9EbZ91zTa5F}ng8I(|QsS607VIGWSzNUp`e>Gua;>gxD15T;!i%o!+D>StFvwh%!w=!;}s#thb{^jO86BDQ;)#-C1DZL+nMFX|E0*FAv|HMxs+OS$lX#?mPrQ@=e(X%KHSQT3pZ-<G}WD(hiqMcg32Vd&QPe%xeD~lhTN44GV-s~S2@KD5?vQYDYNlx2ESnST>0lCB?6w~7bA$q}+?B1=!LG#^@H5(u&`5IZ@_)QR8n}$2ZvKEP)HR5|=A&P<F|L5u4(`5!ljS1Q|@<UH`i}7;#^UDKQq;=99E%G>zS4UhY7D_vk*v0Yv>E3P(g?(Ms(FF|xNlv)>s2Tam+OKc?f-?>P!1r-(QoaPwe1-x2)aGl+Rq8PX60wh{xZI1_i-~mugG?{rKbhVmTo>uS82ZBug$a#ZonklS6nTyF4uBU^s0-Bp)_T@)Z&*mDO?AX<dd}1Dct~cHvT{WnKkIS&B0^tcyFKspWxqc|`l=iZ4SAa@|JRV{6|apfSa9QhyC%N;Br0XUiiKr@a;0Utc)#n}k8r`k_b)Y4B%w?|SD;wxmU=q9N~QZv!KP?gbg1{JGFGs$1)>vzrjvDcCy$pteABVP;(O@DF4ft;P=2`n!*^=&TI+T<YnzH}C9Be9U{G9jGCzC;!B_N$$FzS_DN%TYi?&NRbh_rm73!aWV_47xIE7(~4nf~U0uR<iyjT>&SR4Z5nHgtT2NPJae1=+qSrHr~NC8Fj@W9$>%2)392AYm7D=T!;L@AYcU*bY5vQm_D2rWpv>71F$>3tUux#eL|^4n|UmOww(4n{pBL^FJj1)?Wl`7foR#^_o-OncWV47gegFh#5s=;3(QkdHY>i8&kQPpl78Ow5cj%Aa-iskmHSAoI~)`jd~SB+yg?D8$=Ky~i}8epM@>-tj);g&)Wm2817IC)RUO3eXK!T^xkl+~1|0Mg$$i{4FC0E%t-MagZd!)Ja5`wuq4s`}zTSEeG>?QQ#-c`eMGD<z*{Zzy_!!(BMuj0(3(QCpNYQ`48GV5x%iSf}x;(j`?t^Oo>9&+4vNAmA`0??i2dM?Y|&1G<y!^p8uWy<BaH3XOVdtE2rrnXW%pQYhgBmNp9i>5|?(27rQNn3HM=%41Gr={a%bSuX1n?O-{L<Zv{gCkc9WIEa?wi>t0)JAK`Ozk&(QLHQL!X>|7P)WTd5CnUGLStvP~!P}Av9pBDtWpI`_0g1kEPgsNEJ9|2d^t5sB2RwkB}LQj%-S?KBL>itNXrzg$-qI#DC|J2GB2O*uFS;XFyAFPsd_#!O|Yu<*mnjc6%Tl89k_1qR1OgE@MJR^P?HAWS3Q#<zxvUD2*W2DgAiNGix<GjD}d7BXJgp;!;Q)53D;6;^bC2ENz<l#?e#fuLeHf}dYwhZeW&DUXeZpd-Nm?S<#)NB1!xX`Jy8YPer+a9TDo7BO=nkNfA$^|3?yIGy5RjbzRCQm8m%e!T^ba(DHw1s-QdnU43e0_hPzOzCVbdL5JudW6i;5oB5r{x@`hqAIz{u-a2Uu&9CDjb1CpyM-64yq>D<W_zHaa@H@*k({Q4_8J>u#Y)gf=QZS$JE58QPO#y7{1VRo!QUsFfTH3FjQR}6Emc3*mHL)9-s_Hihu>hAH8<Q@WqlsD^-9g^v~^ewgAI3f0~vDOI>-;$l45ans<=^a@l9D(@O0J=oiUoK{fhNFg-utuq<r*>cXc++)vK%Y)4Y_zRA}j#feR8)s^Wy`fqX80f(QZE17@=_Y6Li^f{v;<HsLruVaZ+LEr#a*FkGvESs2aOZ{;o^d^1T?L8&%x`u;QTK|h#YgKLK0GnLeiH;*tb;*VVF$w*voW??ANbsW_k6`K)GXT7X6dZw3wW`)gRW6}e0YHU51?I%l6eGILa<NnMuXr>OUF@vP(StxiEt&bav{b%FG&$e-M9SU(v@S+)drw8Xm_eMB)Q^4)3r}NurZ;lg{g}+^Ag@R=Rqbfja4MZse2PLo4xaRWL#S>EWk+0f$RAYB@WE-fz|94iY;^UogD2%R&_y1uAbOw{E+n0iM_U4Qxr+$jQP0a^I;OD{1d-6(t=R|g!PGaozL|mVCZJ|q!;M1rU>TZEVK<<HWtW7Oba?I*g6LUWB&DmnKBltdkzT9*TeKh}KP&i(VS-3yHfd)&J9Eg2C2Jjucxc4fv9;d!H@wo1L?Lj33j0zO%~LoKQ4bdkcq1`7<tQGEferXM!^azqhgw;t%Hov!-D{cGfPv$w%+s@3X;br(urD}2N~1(8BbJXSx@gv5X2(^6hF^?)C#yh^XF$79gGy+AQVFcYYRY{vs`Qn4n{AFbO(671Pn8snVb!}go^$r0P*aIUW0E1xsuRq}*ii*rHm%o+sgD3OSCeIJ<Dp{QV$%qW*zmd|hI%5E5d+;t(Gi!Bx}0!UM$@rpH&=X7GFF}@2>DDH@n~;h#T`b6Gqwm#vwRx(1lmLruyOG$)@lZ5eo!7`$y3FK5lXa0Cw`)y<*PN~$unWuSXNuk3L@Xn4d<gR%an?65H+IHtWs3MhWi4wT)X}p-v3fGx-0@LA`3KJqg`WcrI$(&S4;>st_<S=q^E-M3q38dg-igB&A}=^-iXSPSZs(5W}Ccl^CD{Uc=s;iAk9&`Xy;yf2&>vPtM51<5FLS@%720dHxt0PiopR<CrYjad~2hF?_g}=Zvc_5Fv5TnT`3n`Er(L}_b$GdDoK3hG;v6T7sKBmr1n*+RE>{=EeMfa4m$)N(0cy@2=Zx)@fV<-7}J-kPHCA5U(RclI%dQ6x4;f85{+m8`R%`(MaiNC+=B`WRV{iG8u&j7Nhd)t?ijSye>`xzAjOOy0oG}b@Sgz*p*ewh=P!ewq`dA<j4|hTfc%W-v5(4CU0cO^+R7cOhcFi)IBZEd_f#%kZIHEtaTj}tge*tfRc464X@K@sPU`p7d)6Qne|tm*k3o4kz*byWHBs+1Gdx0g{fLbmi;Ay<T7Hi(fHhX|Xbj7RuX%u^TVs*%$7!hJ`t}hZge7l)Zyu*`#Ed_3d*O2;Xd*S5NubV(a0L)3<D5slUk`7;vWSMP^EZnXUWIwohQKz8z%k~f)tk&kE{=$ULS#S{du;Gnt6E|i!{6|L-J$v<?ln3!S#+hrs5?zk-V%vl%U5(p88BXEYeVA;o&an>t#)yB>8Nz(c=9K-#&4^q2pv`gM7Kt<r+oGVmmrRo>GL3cfF(K6!55Wpd%Uh+1orsAs-8SNogHlAY}MQOG+%;npJ&+2qfzBm|1-5phcboYy*vOU31@BA+|3n_eM^lxR<0K--5eF9i+-?W$m2ULW86L<a3+y$%i^%VS_K+M=pApqUk^(XopgEb8WH)G*0T^e#>&LZhUE1Y0QxExa&#>0*`g+Jbxk?u&}=SUGB<jxk=2+A3^cv5PI*XDD3+x9cf5Vpx?&gW6m~(p?$1X`Ge1KBw_REDJGte~(e}VW3(=GHkk0rGPY;CHGo>tOMr}+?9hHq_?s3o4;SEk2wM^F6&PRjhghG8d&s_-Qj+SF$k@^zwSw`>wPiT1>!@eAR9Rqv;FTq=Ny1d}F{|YDz3b^1H8H8t$krI6Ex9yOiKpbf)GmhduMX?3>oRiF}t5b_7WTqVeIXwQA4}G5vQ1-VqgKf!QdLh0n=zu4g8|zbz_7!h$Qa8yIh-e>Y_`bKLyIh3c4&ij^s{6H={iZeRN+_`zz<pZhspT(!PQ0sX?eb1DO^1#mW*BM~)v2(i0xlmcTTguyo$Rj8C)Hg0uD4se0#*h~Veituam9N|JHI4uoOdMHR5tB)7(6Aa?!n=#O4z%;?9;u-HMaT;s^DPd>pC_Cvz2#Vg$DkRVE*n>3|^qI_$)GE7xVC@IOf3XDTox>Da6sXy!D@q$NcZHyzLcf0h}p;-IH(8)@O|1=BcFU?t|d*VDQ*hiukd0?AokXCS#N_`P^F6;+?acpUaLG>!$WzPHbc!3-c*hOH7qGbi|0G>Xc9ZDO%Dsmkt82Rc5-vSHc$Oi<EIZV8#KUYWcbsUXSPE?3`ZIh<Ie&_jFCnyhLiRiJ5no>hm_veDOSCh3{6mhNJ1m>H3PUB8e=BKX!ugfhrvrT+lSW&e+R8X!y={y8v1s#p6TEra$;X0)t1tL&CP3k4Fqnam7#@v1E*c#WZ<>A0}y3HQl<Jri{S+I)Yb!N;e3QMHrx$UFs<R1EPxLy0<QGY^^IbPMC{}!Z5CZtGlkZ4z(0xiO804BKSV3OFvZgUNboyr;W{{4Fnf8aXh!-aRAt-8a)x_$gBuXfmF3{QZGz7*{WG%!|CwGKhmsvv<C#VfCGU!Op=0n9^AT`vIJ2%ZKRq@(^i+(-ku2|q00DzI7>Gvr(u-JgQqA;#1spYPawH~EL;e+shH`<(Nvw0Na&(N)$k6{1$`p>CyLuDJ=1GClxbtTh<f%YEnM{>j%-$mtrZ<mSOaP!4gFnIpnV!2jzPo{`1J%;rRwmW$F7cR;1TU2sNx7zJHH=Ea3LJqN4u`DG{&s^%a|;L-Nh5$Z(Jog<JJ;GCf#3JIX|#Nt57$X(=~}=C&3!PD(P<<(!9L^Nz3w5-{xi*#EW!kIaJEV4njuT!t8~2*6^5U>5z*QVvB@<Ti=O;C0gW5m-SKqx=(|gLgOk~qs)9~!vD88)TD}!;xLfzE{IZ+E7Er!Y3f=-Ap>}`Yl0zD4eCNUk<;J|Y~%&V<BxfmV0YnFTICd3A_GLgiXxj___Wsn<7OrQ*6*uPUepS?8IyOYx5d|o8N&$fNo%g?@>e|Ej6DzG2@!GdI)wMz`WPF^@KUpSI&dC+ydygR{jijAkq}_u$E?q!<-@rRC5tKev%a;vT*wJOsMteDJ;kwzy>zhCzjx9g4x1ooQ=q|$xdxDcKQWiLIDlmt1}#bkg3>YRCCu4+%&@@9D}J(zL(h!7GbtlyJd!ZMnF`lW85*ln^Q@H73FLM+Y{|5&c*mEU<}>!JGx_ec>~NVN@`h+qeiZXuyb^X=yMus4Eei{UhdITF7ks&7gkkDFh^6UQ`x3fxw<GeG)mT&bjdw$XVf@ea#Bt4E8Px{f(OC*&!8VMhbOD09Wx35new0t1a5r-SsfTl_fWGOI-tRnsh^wan=?ObvSgCkLHVI@0DKHjPeF6iSTo_m<13_Vwe(rZO2_SCAh=|xF(cU<N$KteM*7ymomvKTcI;fn=I~`)k?f=$k+hW|E-?49p@iPQ^RX$gEW=|k?xb$=#4V#LfEm!CxtB8CFbUCLLC}4SU`Y!a3?LVEjHG=juH%uamRT)dRcw#*lhi~JCR-?WC24b)$9Px=lGmkr_Iv6fq;<^Tj?H!JX*WBm@YSL(V>!axtnzZ7S4aqkviB#ITv54@UX-dEskqX3W9A8yjC$w2szUj0Ar*(dVCQ0+Kx6?AnZAVx{ukAVQQ*htJ%%fer_Q29~aC}>*Vikb2V9maOAS@HaN5^_YJv=bJE$F^&TT@p(eNlvON=pR#enu9Q^C<yC3W1&zd+M&b@V&z}Re4e9>pd!z8e3XLl^zfWDHEb^5d9|!Rp7BivIJIeP$1RVimM$y!C&NMThrYWcCaPHA>;SSQh-GH#G3OIjHRcIXA$MiRhvho*!%-w=tBNK)oGfRNhBXc=By>AF2j-r=00LS*CI3P<%Q&El-y9CxrZ!XZjDnFcN;-z2h!<d1JPFlR&v~vE<W~(9>mr2HT6>Xq9SJhY&#v~@^wxsxpgq-01$mK*t+4UW*JH<R;m!O2h1;%D&ZMyRT9;zER6^Ts67ACyP=s`1B9!@aS)t<Ag<*<^6y%}^l)z39*)6YzrwOB+qO$L$+FBA`Yy$5^g9l9ZiUiI%B|Qrwqgn(+}+;IXyJruC9E)E>_Y~4o!XPusx?eG3P5*oCtgn7H`g|1ont;g+LFFadYNFrXG&$`bx0oC61jM=g|WC)AH~Up(+cb)RZgHjV_Ls%DnaXOLtlp)$Gs+c+BEFV7G`xTn)&4(f8J4G#zNyiN~k5?xP*(l)j)A??#7OjpOSf@U=o>gU<$nl`$%g(P@`@epFxwFhUlmFr2s=voUrZ7^z+^@(jA7fyFSK*FFy3`C8^p5Br=dQoa9vAD(6Eo$h^5kShN!el5rfip(upRm&7&3pgUe&e}J<cQGr7$i3m_mB37`_<)%D^fwTTg*IZzPT5aBK^L0KebGccf24a<N`4W>c23IPrlxQfFObwkY5=Q$={uz!uDm0eC#!Z9+cRg~$=B6^8Y8t|X!x+<EkrD@nKRW=<=uy{qxG!hMUJ4o<>Jiy)Wv<f#cKMgYZC2}kGJe$@Z7_r~$H$Fc1*KT`AU)VD+!`Y?Igh)@fJ!onXjdyjAOaP3`zzHYpc{8of==j1<d?|sx0r(V=j1S;)S78eKY|Yu_UELkzc+7yPbAyP$-=>+RSQPvbtp++IT8aX?`5d+NWSmEc!Aon!%Dz~;+Fw@Y+0QhzhagQDcE$19dAwOo3fESk}|$HG8}_&%W6ZOHO92C#lDbC05uAhCg4>~N2ShJiJH3Wn~lub&$y#xqZmAVLW%f|s64fSll!;*bK4MCq3iP2%%yUGI<JCWyOxN~8=Zw!Mf$G<2|z?0-<`3%HKp#$2{ek>x#cIVMK8llEg~@V2=7^8L=70j9)Rx^#tjiiMT3!=$U7}n@RVLCP}w;9eA!K)BnnM+7QMJd?rMPU^7(FLN)O`Yp4wdsl9|4fv5elOH&G*x6mMiKBme4(YwaI;V@8sDktb!<U=F={?XN*Jo8j8+WrK4$Lg!#3*hE2n6LRpy2Aes9Tl*dPljK=BDXxqJlm(=WNB>TXcmtoWfv-eD`DX|Te%QTnlu&Y@V%4F86@NvZ@Cd(Geuwk`r1gJXf+H=1D55somD|i$>&NF_r7&fdR3e9dew~XYcN~SMZHRKP-Gy34Og-n_&Tv(Ww^Xc=UrVIZXiY8YjW9M=Yj6Eu{0$zwaqJiWMkt2UkjJ|yo@QPN5OSO{`RptRrW8uqpx*v8(K-{Gh3pNR#xO$4OxetxzG)@s#dC-LppdhHapsx$gLqL{dVt)=b)P>z0D}6bw*1Kjm`9CR8|k3?CB%fdILbyW?4K~NncWhf+i3MduHI$R^ub_X-Spa0L~2707z6lvE#L3iTA_*nF{o*-1BSec4uE1tw;{R_OFHfTc4yp|0;*0IetEmgTe<YZJESnuTgFU7)e_Wfo)4B#n6}}z6-m@*SIozyYrso*q+#HkAkjw4?Of~=wY0bp4L8OQ&~y^6WUPBy&hOgv7UvE}aW;+#79wVuxuOAfsNcEF>v2|qa=H9u&{{LT(A3D6MMXhav5t7hiktls<<yaE9mS|!#eaIa?Qx=1N-b}mlrR96c>cQ{Yq0mW8Gngm1k*Q%{sRsMAoVR0l6nq!AhawQ%A%5pU75?8=KrF5kTqy}OqZncVoi!(T9MQ2pAx~{-MUk5!a|;FDu%QxX=o9~S$v$!k>^M$ECSAH1oFhsZw0M7YW@$BnE~Sgs${AgaXPQlWxlhH#m!YLdPW~Z)sM`udWf1D=PH9nBO0<+uhVRMD!Z!5BDU|<wrFcNSz`jB)uR{>_`L1G;Sn+>5hDElmbiU-p->6nVcP!rL2#nl^RW#|$}w2ph5`TKBux4OcORoA8q38LBS=L@4{3tJcQ2}3W#d)y!eFjrnjHAUMHt^2v6XZIat0Z$3lJCA4#$GA<QLLUwL=T~%%%CXd^r$na}jc&VGI=TMc-n>q}=2N&d|nst?7{IaKN}cwxcy&B<h=ys@JI6itNlOT=i!SWIwe0lpO3tB%T(+^6pLxql9<lncf`P4t3V}dt3jy>KLLx3piw?5Kxg5Q<$jlIN;pN&1UJZIP#a*$yJt10tNz&k4)3;VSLs*BrdVqnq_jB09-}D4u=-Zt0YIt0#OVsO6SV#o&4Z%?BqlYDPD(+X>3%!iECIrNj5>v3t}Z9+y%Hwwl!qAddm5PRR{2&lR+U1-wRUiG<TQ;B|6~ZOq?~jJX_3=05!CvZ5Y~JqrG7eO9L0e0>fv5!n*Qg(dT^=lcK=kYL4=7Ur&J{Ko+P_l*O}a1FZ(_KkbFi5F@~E`Hswg2%=h-;<xZdThqd)1IZ+Wlj~c$_Jmgz^IMVt`9%}$C|x)*X)4LJ*^kcuS=LG*sP^E9Y{{S~!jH*Rs6l}*xiVUlL@N}(=Nt>ACPD<S5;gP^bvGuus`KHW*ilOGQ<|kCTo-Ub01dG+93g-lF$ePu)}2N=Pd37f0-r@AJdXoK+gPJ%IK2qjN#r)4!g9u-?Zn%q#L{ACnGGcOqd`Rmb6_Po>4j`j7ZxNDP~x}rwXFx%wM(}o1{)&qjVwX`s6ZC&*PKgHnG_-&oz@T4A?#p*H*WQdBpiMmmAE)JRHwFT?n{bS^i)#JagmU5(94D(A~5ibQ{<tyci!`&mye=2L{W~n)2M170^N0!f#iNM4r;mWjZ=)FgLbS7FR<|@N0{AdLq^x#&Sz<lAj{I~$u$mNU6+PX>5j2+A@2tV4Py<`uv3K`In{OwQH}?+1^^4Q>=vpIDwmn4Y9<5()nO9#d@JEmp2e$wUKYkp0Q&n-)zoR6juQol@y8|*WvIx`>&+gmp9E@-eI%$P)M<i~G;S+HT~GGsCTq#1c6Xe*X(lpsEcG8s#d|_9B8g>sLm5F42WO~!Heghxd?7Whm&9$u>MjUX(|{5E_7j%XLk1-&S)$UY0&g_0qQ;hS)EZU1t)GLssLHnk_s@;FeVwa#Le`w3OXI&}-ev|SP%0f!TC8FdW)0o1!~Lxiw0+?L8$0p1LuhhDcG1CbtMj;0<#PO&6nkB`*_R{Dh8ls6?p{XRDy6~o24JNm81}VXQk<iOrC*zH-MzDN8bBl&4LqMoXOl+6@WO86zB=KJ#PP+TDpeMlHl}YZI0^3s$h>e;>>eYPCmeyz)`ZJcZhM3w7gR0GPLb8HLY$&oKSG@ah7;|A@+Peg7DfNbNOd=}45!O#1yjRqcIf<)ObsK{_1Y~4yzh9drGTfRZ|Lk8MMFqA{km-2CK?PW76mNrWr)wwDdV@HIl=t}hR?8Rp&f(P#gyLE-R32m4Uti|0TOjpKf;nrWR1@iqDwnAX<WO2)x|{}#)4oD?=o0!<l6I&8vwJ!Q34p)A>W`u3=k7Pyl_b}!-&xMo?=j`gLAXE)1AVKLzwR<B^|aeOOIh@0T?NpiZ38zqm`p1IoeB&2ushGxwM?F25}$dIj!3yCmOU;v*IW$1rq~$T>13OyNy{HqdYLG7qb4Wtf^JFFxbW-a*%kC|8a9qfJO-G@9UHVV8w3z8g7^Mj^>)!qgt@dx8fwQO8#=flieHvZx_cnP{1Zla>c<9$pZ>XoktK?X_kFiYywNp5x<3OGZq?gLou!{Z%n8+Z0XPA`AS5@Yhv24A<bVC?)()YpTI>p2LdC^(P7aIhRnm0m4LPa{bQilU(0&mWXQ?}(71XYfpg{pAhj)3Knl-^?q<<!W3p;dT$G1T6mCK#081hDt%G{jpm_D{N(l}aRE7yx2Q}{45vW=CVAgoq+>0dv30m_={$q0;=a4J^cvl8q2`S$=v^L8`dAfK9q=EStm3`nXE*v(u&h2}XMk?>zM)a5=q=0nGF~&L;?!MC5FxVE=Fg`gdjGkpHDoiHpG%e4CQ{1XGBT&#+4X%qzO_MVAl$Om4gI1Fd(mge+IQ|8u&rfLeG+>!pum~WZRki{*?n^FY215ju&)Tq&$EN4rz>Ap4iYi(mG6$rG+r-ce8Jss51UOUgNMtq{B-E<bdacS$QjQH!;ZX|4UqBy0=~)8yPUT#eM!bZNAE)EM7O-PMP$q~z9A7<x8d7O7_OQUFv#z0fk%aT}bfq~t5VV3Bd=LTf#04;g0^DshYm_i`j*~}lrN9A12_d7!VDO)OsQI#8$$`1^JK8x#!#C-A)k-E8ls=VUx%Ot1t{*e%^szJ6cnRhbUs3Y+wBO5S(6hfgtQ?F>lTrSK@GIh+T{h>VB_y8^jwe3=-a0xfiK3|3X?Xj+2KyN$IAn!tbW4S(nrctgIwCnu<T%eFSWIM&RE&^09$MrDzc-NM=Rp%(r~~#|xxA13U^DAz?B<Z8Vumsv7g56v@{SL$)tlU<K#Rx#1c@@RL>EYQF2=0!0Y&m<v!lS@-&K7zpL?%t-w(wty-4(@?Q7G<L}VX7{I#O98z%4XwXu8Bqfv#=!g&p>dzqYxGJt^vM`wH{Q$DeS1WXNtgFDp@N~0)W#4-$D1CQKd92fyTQXvAKpoLWgR>4_?*AZ|Ia3L=l(y}SguRrS_9TBuUzhD1QSqgIBP@*0I%@$8Y730=UNV-~*Ij>kKH8WvP`ZD!-s{Rd?BHs24!fSHBU$@{>>`yJ@QK{9{#yDHX>M%?8P$h&3A3k-iM*2|=EuX4V_xAdb!kHrtys67K4p64Ku&|9m;hy(>VLM1M0-pi1?a)loG~u%Wk8j)$U3ShQ^gz%4oQ$PVPW6#E&UfMP>_cUwnB&9h{%3sr7%5f&$s*)9m@yOg5ip`wVqat(FaKHCQg_VSP#~DuD{@hKtFULx2e`PT1$dgqEan%Eb{VFcEgI%(>c@wC!vwpmxxC@&>w7Q8Xr6w$qfY!>i7e`f#<GN;Wf^-?D9dtxijrzq>8N?Gp<?UZ)oy?<tXM<WpDu&?uWMDG{8>{YHW*xA*{Ex=gHIlXaXE2khXL!s$2jd`V9@{ZbSk0QFul>@lSn}zQ4Gk+2bb2|*nz~uWU}%wZ4v?=3%R>#6qxV~RX;I~k^MdmSm}DX5W;9!Vm90&@p$8Elw<tR>5$0>r7>!7aMUC>OMM8(6le(gwSN&!Hw6p0nz-Q2#K#ghU7W;FUbt6M4}1cY(UYCEIC>J{(dDbOeeW13K!EvpX%NFggG<>LJPHK2Pkat0(%r)c>J*+s9&loQO7jGP>(%EzNG62H6q{Prtc){#w{?wP_7fNLz7q)q&e40V`b7r^+;ptp50HD-(j|r+GEbBX!_#%VWM;w?(9O6ic*7?L$N8*fgQ+=eEutafpC)1YVk7CmDmF8ePK5-f-Y56tlE4sfcVxH~4J<ld^+U5_k|UEIPbwZHIv<<%$B)RZgyZ;rhKxZ|p~Au@qW}*@XGrKV{v?at`X4!~1Y{7m{}6<hcKc%cvV#f?04l}=D^O6j%fN(#$3F@AfiMr;EbY9eVk)o7%t^&Mzw@%|S#j>`bYv|fD5rptLHjvMGhe_WY|n<D49@;vzI!_{1Xbcef&6ZW1Q7xiEa!UMXqDB~#}3b7uc%qOlb1}gFe&><4z#0i*9KZ!FPmZ@4JFmsWp(;jn%;}d4`7@kW~dmIfhrWh<8_-$LJ_rI6+80=&|h+zsa_5qF@U)fcGL6vD>^s&Q`;@R+w!7?C-glBF&bf|@T^$Y=Lw320`OJw7|&SV62eHvjtcDOB~YKPX3wpKHK+`@E<R|TLAEDH`geF1#eb2P@HtXJE|uqz$PrmeD7Eya*b>>G%X1>LX-xl|L6gW#D$dq{R~vG$yQc}tRvDBXPS9^dvLZT+G!jTjq&uDys+z=lAJKLGD4xB@#VL->JYC0p1jW)g3Iopxhv51%>J*UK*(lK`oee|;im^qPfyi(ny=m;U+^i)>YBQC{LRUIph82jN=GcMunhj?YXTT&yG;ee>+fG2*UcEsCGvH87y5q6h+4#n;k2+FyA8MW=6mdmKnP<yCi-;^LRI-LfpC2>g>F5?kCMXeb0iGX@cwSZSSD)ydlvv(Wn^=>cxKE>ulJD8FFLl<El7lo0jGR}$p0u@MR-n|Z8P_fjrl!>9OR1&U8^*!EVp^HF*chsJyzQHyvaVdTm_zKR5Gfp~oW!sIxnU6sbo9k26s;iWDl@(*jqyk<Q(FGcV}6y4+Yf)<*mrDXp_4Yv=8DE6&XEFp3xj+Q6TY2Itm&EV%+fMqjT2@%sECEKz9VH$gRIYK!7?@s%Fhk-jjn=_HPznB0$JH$XRIb+=w~bs%DnvE#5<}NGs-2Ull{R6m!N$O>Wd^gTsX!l^2!CV&s9i$c7>lI>`RKLAV%PtqT_c<lfcBw-qKLla(<xlJpZY%=eTuwz{@WIfpgijxf%99nS)CRZ)YX&ip-U?BFvJ1<Sys$k64h`pdQ90M44BFDiyn|xmL=GzA?a^?!Q!5&}W^=35d!$w+YNcT57zTO7mm@8ZXbGFGsYKPZL^@pRc~r&<H`kJQQB+2XM%EMVEg*f6IFHoP2=gJ@A1o<tkkjcmhcKTra{T4e9?pHHQ+H-NP7EcB*t5xbd4a`jcsJE&Q^GhGI7-FCU#>(P3-QzAzSt5zWD|aTtQQ;+T;g)O%-w5Ac&#xq|`S=~eg?5muH*6$o_P)+4E)$lsC_<H$LJAx>xf$Vxi%^bF30J!GGEj0omXgdN2Dk5!+PPGw4(i+$=alyzY$J^-6a*xXx*wmgw4o4un|-E7%;o$lWrHW@31pxujxDhfw?d*#_&ZtS5RaH2z(xJF1QJ887VBQNXG`Jhf1V`A4-?T<#q*?@0ymLV6`3m!bh_yiZ;9s}!$vf7likr*LQ_has)d=S)W|Byt*5=4u!jNvVw@s2%1`%D#uQ01<4Uz;^g)28(L64il1p=$@|k7HnUXPYt=(tB<~8VILuLBtmpfq`1Q!d@mp5A`1=N_Aux5QCr0pin|un3aFMkyhv$tH$w9lisJv@g>0MgPn=5x>5D3>IF99zct})@D?@`ip_)s#G)(Qr(`Oy8c<=E22d!CbsCPf^@CG4ldUsCm@=Efn+m|@UV~{B6qc?U<CM2?K09k}25#BuPMz8KBs7;eX+Q8skq2w;uA#6g5>^!ms}KM-|4c*nwXeN0b7x2xJ^2v)3K6rmL-2Nmzg7nq;fnp*#UQAA_(YejBIQvy5aF8%j0t~T%x!g|j~EN7bD&Gpy%Yc*YaqEQ68Fg>2?n}Zb!ZIbzm8x|MW&XGvbew}`6yigN!Jm{I6ItoQn!0KB=by);I-*uDi;_mG1ZjB^?y1UT%4H<&M<mlYhiX%r=93ezM(RIXr*fch+ry@){^Zz0tCRxU1~e;+ZJ+#zP$wBwM}y+q`WJYphc;OV)qy!tAq`ahHAo@bw9ouAuml9%$#VeCS*bCv5t5Hye&Wn3gZ-)x-qDK^${d%!KJREU-JrgjLj$MZcQ0ov`mke7F_bRq3XY8!D`l*UJr1?FRpaoMkC21{+W!RJqlDJ2JDX+b=T^ew(*;{+{~<;E47024SCyuX*2u!F0P7n!-THEP1B<zw`nCWi)N*gm|L6cLt{b14B=Ix!kp|2jFLI(*Y?NwKEPXbuZ|&$kMTEQ7VF8X^(QIV)+D8bgcZFM2_b#I3FCKaduh&j^1Nn!3qt$B_$P3Yy5KELrnenzE8i-zXp0Rg9tck9S(#J&!#)MwmSC}Uz=j^YlA0MCd5Xg;aB6a8#pwfb3-4+8>{qWq2I32@`~|*vKsMGZEhq;3%GPt(!Wd}e=@rVQ<J1`@jFePI?mPh%ltHhn%D&R5=b+GPM9ZqA+Udp+8GN49L&S9f58}9NFYKHp$-0{yY-`<{VaP;L$XjcrWyKQE$@h4HMFBzm=AlYbrrM&B)y^*rKN6ZnejPFCG}+4cq<ieuGHgkLq(zm9vXK+MyBEX3riGYTXTHhoT~OPc2o(i8;yb|;(2gbk`(cZ<68AN~)zTM)hEzo>OOqTxiwKi;tGgXo@;)Y*oHndXgh%MCjGiAv9t<cs@15d2QkaQ{9<$j@sbM~QiFo5_zel8-;BST=_JNmG)9gxm#38^gah>UIQKDspnHEr?KNJNUGQ0aq(_B=>DW&ETvIFJ;bI2ek`0E~eQq1v6ny1-m4h!8s2jLR+VK7T#D4_LPeWki1N7xL2HS|EGf^!9v$Rv+{09{vosX|E-0-{w-4Oo(=sXvlAW_OjfCInb-<#j+~N;%y>pgsvCERT#l;S!&V#nq?`ken2orZuOxwnKZvq3lY%ZGClemh6l|XwVBR#UU7z1GKW{Q$!>JS7%6DFdzaZO6UWvpys`T`IxUCk1B5zCw7cy98XKLZ^IN<1O~Sg!8%K=1)pxRJQ$<Q7_6{HH0YX5l8GpniHE4p_0^`<d^M@(3_+6Q7={cd2)&tla`7<uN-7QM>5rER+BD#=r8ADD2L<rdf8ZQB?rvASCEso-I>I21hvHGjxl{;v#~<O&7Gtz`YtBW0V;mrDV^r(7%==qYt5BJioGD1DE&-=Aly#ElvlNH;xL7i|mw&D$VMeL|iX!lUSV4DN?tFdn+b_*_CMjR4D`p9n--z$+>^x+(+9bvkf`Z+uzDXy1ZZ9KQ7?L4`_bc>#@K(gIUMy@{KXejl+l~?K3BD;)N(aI?Z}EJQDsJq-<G!-&Kb>ycPd1Q>JAI6_<xp+D@fx!Ujgd#RiAGdDYO#2!a%EAtC~?KFE28>{It1DWErLg(xHo}iNvJW9wxl0Sd+>w*^IB0^K3#g1%|*EflP$WV&zd3w=cN;?F;@UoAn&K0)AgUmB?QnOoqy|Oo%cKCNs}PnW}8rQK}XBgK$GS@;XY!rm)>G1NwjFY*!{z|XYr1SG<Nl)FJ4qpU_&iqzRiU(MwGPQPQRB6Sf$e0ygWjQuqABZfu1#P)1Y9cjiOCB$xv8KGS?O=C){dqoitS4mfJJ6nx||{3ThG->ob+5yboQ7I#*?+9v1rikg)U`RD_9xJHsO@j&Sm9%rG7uXRdnjaO$~R4DPWxOvpj8^zrSM$k<W6%xbw_FQYnaq?3yZzR4l*37&Fj3S>cG1z{RrtORLzOg080JBYmEn=hg2d6ieaSF(gKUd{*E8iUSbK$Fn`TO%tj*e3hPQJ&o<Z}4=Uh#A<R?pbaZ0QcIXnGX`zejNO@Q#1vo?mHy`o30nie(dq>01$pFT_ej{RX^C(;<7)+0lkg5$qMgc8MO2UwErkj04P+2$wzp<Q?3=oERY4hSx%-raH=*}jfidiUP1l0i1B;F8hzz$*|1!(DKy<)T}jzJVIg3c8b15Cv+DmnO=7L&pRSfjxn-aT0};GZEyCJz0biAIxQ-YNr&6i>M5SJ)Y-q>-0WRsYle~gi_)&2T%ur+}j>&=2q!9%Hq|zeOs*Rihhw$D&fo@4|9a@J9x?w`PVRjSwD5S@6`rx^s0THnR-+qKlD7USUjZ8t1<|PdPS7Q(J`Uh>qPs}h7!35Z|(RvV-Hf@^p9<*MwIsj~BkfGnGpe%I5dr+R&N8Md7`W_T|qheO+GP0GDD(>TUEE9$NLyAl4>UStKOI@@6JO6cyS=zeK^Dj;RRVd+{A}26|cChY2l3n|S|Gti*;7zZDw|B;OdR5zC`-mqF6eIg@hSby1rhT^uc}MmH625${F*C84{e`D0qKi_2{ka|<8$Jc$7~dhr%$E{lFc-K~k3f1`skTQUI=$<yHl!>y!eDO)DFRJveIad~`@_9EMZr*yYK|r~t-M1ac69>RHu`X{P-5qxIZ-d1f%Lf^*sxk;@ByCqT78{6Tl54QE9NK8Y#u{R^Mi*bT=9-m#_HFZ=ipK0>jbt{D<_t0C6xf^x2FeK;s17p5%;X;O8LSS85n$;Ln5+=_~g(tI86nRy}qfv+X0<^(>kUReLhh_yqF`QmEQ^?!Stn#3#ITA%`s+eUUci}G=Gts!pKZMQL;S42qVDw<oQ~7uix;iG|;NHoazg&zxQs_Ilf|};?tkyDMBrL-%wMkhc#h~Ure*+iK65p7IG3}@+Kjw790KZY3vo2vfA&A=Y?w(?uNa40`Z|#n2~AP7)+gGd>wQuTSP4b=yGl!<z{yR+}|8kt?y6vJ$XS*PW^^dkc4|BAS-LeN%lgk)_yK1tYh}w@J)GNj59j6!{<<8>ZXy{hwT@bh@z8nMGjO1yv<rJA;q3<o9yerA|hdRv1rC{1SxFfX=d1*2LUhiT}OpK)!7C5j?<<c0JpSVrz55`F|CkE|L@(jvr^x1mN#%2wdV6Ldigeu(-}|Px2Xw%T@q8X>Z#w09*FP(ot3~?@2r8QNVjxL?Bk^*svlJxi{<;k^+Dj;Wwikt63~~K$7bq>uLR!%H~W$lf|#C&Bj9lV8h1_x(xRkH!@9S^n<w)->Ui_mvEdf*4+aOjx|rm2K7SeD3VH<ZUyc7}rsk7eU}px<_$olaGCw&#T)QHkBhypNFa>$QnBi-F$kow+z2$Lvk7GJByGW>dDjWOmvW`<^&Okjpz|^?u$9Ui(OLePYCnG`zAPBxUvMcM3QlrM_Htwd9hd@YFuGNg7+!_5eRg;wHZD^w!>svch<Yu5s0#MHMI!T?|X9!_sTfC6j9bTgRM{B&#bm*COBC_9Dw4+5#_7Y+Qp?7Mdz2ZC=@AnY;*rnMswNW{P^G3m90|$y5&d;^Ql>nycMf)V*N*w0Z@8C!6d>Fk&n87HqD($SEn3(d*YJqMqy|m=XVv?L7M`<MX4Gw@MXaM@OVe5$Kqs(cAg+dLn`dE$wbnhu0rt6Vdky2vQ`d<l@@O}K^0UR#x72ER)-Jvw811u490N^$4Y7DsE3S3sk3RM39`&85q2mt~C>i~1k2QdPV_a$|3uv99z;uGT)rz(x}Ql~Sz*9G!pN985BPJd2Nv17}X@ydzk13U482h+O6RJmZmPh07`*9b~d>GoY#aEMe4<}v+9r}PNuoRwLr(*;=if(7(r$A!Na?9*G!obqYJb1qm==Y>9=c0RCQBODyuxM0D8j#y|#zWbH&$_f=KL{x}~vBJv-6c8%qyi=SmxW@WXf-CJiI6xB<6A?^QOde;oT#S|WI`!(--7PYH^mqY61P>%AK&q@j0dYA2op=cx#|S7OH9DYxOd1gvP(%<x1w?}h2_$$B!2$^)aIj!v0tq5m@IV42I;fZs00tW*kQ)jja8Tn@olMY2JM@wa$q=QVO&6+zW25uYFM;~KvHrO1*%0rWl}ZH@=?&0^1BgP;oW>vxjo2C*`8D<Ts>)?ghNZ)jFG!{@1{NOFXb1wUW?e;`4h6HIFtQ-A0BSU-QAzMIJ<+WXAU-0ffM~EGOFTG42qW>(DUbj?fNX3QWPm1$j0hkf9Wd6B7@;XKbd1gf9Uw;sypjP&MFbTwL&gLIDleG@l?r=_au|+&V^n~-;t+^M90_+$K&OLCa4S@>@e(O@r`2MK^+GRH$|`@}`yQnP_}}S_*3PHVBbbxU`flGBSX(7!nXps8TpHz_l2&k~(kb7{hz0W9ebT23DpaTenO=Ca{~KkAVwj}}$}m?KK6HG!AT65_DYLGycHsHr@bG)O)amqnn)qdPZ2ezOEHC!U!8ke(8@<t<|3o7@4#~3Pa5SfxTf|J1ff_k~G$<Ds2~R=wM(F#aeM46^d9#6B$3(x8o*2X^R2i0oM@!0Nd9rjxy*>S*OP{d4<A&N&c7-TJZ^sBh5vW7fX6(8@caC*+9n-^y?)yi}Xun5?8JS5ZJqwemxztU+xfyw6Dn@6eQi<;+?>kOrfh!QC#pq>3l}ZJ|m~52qW{i5&Bt0V%R4S4pbNtu<IR)zoi&Q`|3s@DLOl?SPY;0uCh6en6bXSsED{s@mASxk+FJk(_e<<6upj}(Su2dZR2-&_KAt`1J<>ErGR4SDUdse88B+7;SN+hLMff^cfijY~T_V78Lg$0fXK?Dch?7EMARNWKs(k>EYWGGIaA`PmJlpdJDA{t2bk>Ro-!)1ajAsu?|rt${L-{oOhK0XkD>*~wHqdhEWQJF%6&Y0mQ%#avogl@(eC%TCd6#p{z9dCEU)ip%zy@V2mMV^izQ$py2dMF(fiGVz&hg^wM%(1&Kj6?BY*>q%xbbEi#j=G5$Xl|b52t9E=HXO8lk7wkQNIz_k)hKf^0gJ<^RQLMXZO{NiVi+JA4@YD&kvI;sEbM(`BFYa(65}JGLMS4JMIjD?8E2$100A;GBU6(m2-{kkoKCYERp=`>&8+T4fNU~g%$4QG!S+@VMyCwWIz|_Iu_8nXqkko#m=;ElY2hm34S&%QljD$riKQ%PuC?xMsOoGFUuQZc|0Baz{q|TUz#YjlOGW@X&2-It4gal-1&H18;EF+SycOjyw&p+)xj0-4$N*Ra>a9)XmP6=<?MaW{DQL)MVl1CFxTat~^5uBP3R56y(!<i$CQz)c$ni;wU`!VXiurJnCqOyEm2OxeRHEY{Hz}E%=pd@iPjEe~ON^Ir!VelB7CmE5q*6H+J9%5DHpR?LI@3|XfI=F1y;Xz`R543ZtJv?J5=}r%xVQedQ;NS9d}Ru@n^V!zJY8y82iARIyoJe*>r?M{iiwnHw5igH2+;!;7$>sgGCfq*8cI4tZ0>B#C;_lwC{53ua5gF^p<dD&9gj`6H}NymhbIdc0s*qP9U{{RD{$m)J$kSf1P70C>Ll|aRMYx%qx2DbDdcE#3u;$oNp*G89|^&J{C7gf22iw4D5I^@0INC1<X5ELB$=PQU$w9<_7&%fFasYIKf0v=lC9PQV9gP9R@67RZC&!><DiV36-w`tWZ8;#h(0ATS9r^@rymKbd+*L#{gV$K90+_MA<@C~neB|Rf-$DgE&F~vmOT!N%R-zGKDJLWCJcQzZOK4ZG6v2B9WREQyNqs0?^cy!9yvEbH4&k{-A#my!?a~IA7FPSflE}#*l4c`xXl(4K1}3~E1*V$wd&6HqOuo_z%&b?@S*G~%|8)!LWM|Eba@1>w?v_oY|LP!%N<Rovt-mOO`hy0$=q#v4+=p3)bw^E{J9Hc>9G)x?EW`o!<uWHiixRwX%_$|A{vKL)i=ACq5$V3h1#mHhEu@E5oq3$KdsP#?LSJ>uwjrWNSL*?Kw0>JMW9o5a<0lkMY+bR`cti9hRSQOc7>)!VXzz@0C3x+CHFfhm^vcla*;rqm^Erd0W)i*jtbO5FY758DPxZY@C_z({)Q_LaIjEMFCrB`Nr9xZ7q^K9?`adi?qEx#5s4yq06_2~&u$+*CA|;M-qdnvusZv`dHrlkw&;gr43wWrv?OJFY?8A(o7As-!TM9lZy*lTMJuKC?$j(8K7L>1YEC%mkc=tGB5_<%a?r)DSwcd9xBmwi<YSD#1GS`|A_no+>rcg`EhnS<RStO=ip6Qo$_*HAxJZ&mTI+~WPm~>N3qzt+>_{W)VUcG=tXm8j1By2QT*(c=cmyJ?z}dj{PQr5}IQ;%W(B{pF)1SP{gp0A$C0#-qg+($u9<dVU8Vx#S^4PpvSUJq>9%YYpp!}fc0BZ~%q(e7kAz70+6JNRIvOG6{-hqE_={q4HpdpBm|CLrz6zM1foao8_=ev;3Xt|&x5*urlYZR~!G(3Rx{$l+C1g_`E!!=i_xVW8N?WGEFc8M;GS;sOZhR{(V<lR&6j8};P$ap}+;L8H%O}=>46)d7BcjgL0f>q9n{UN>OyP6s>&$d2bs23WafQ9d7kTi(}7B#<o0dg;vhW`jA!s(B+S_~r}w*F{V0Ny{<Sr24`93s~PfLSd9yCY0vEeF)r_|QQnP$@pzrA#!E$N<sA*ut=&*uC`uA|$3qR>XFb-f56?hc5#0we8G?IgXI7ql<>@1_UZme>HC4?r+h966&+UHa%(s@0wvDmj(Ny4P4$a0HiD~+IPMcq7ADI^mB6FR+~}3q+JDaXQ^<U!{N4>;=#V=X33CFF?vVWfK2`=))Dmtubv2mAN7lW9kCP<3r#MzRl^v?`-^tOXV6{Mv2JRmJys9M(-rQUE?Sw~VGr&A`)Vlx^~Nyg7empN5ef;{I}*BTKFLK|5^)x@g9^aA>gLf&A~;?7U1?`DkrA3BLN{+|j_T^@LaN%$4Z)me{yv3}{kL4c^2J5Rq~nkrV3NRGtWtG6i!N5=Gne&cZD}r#<j;AjI)gqXschO+{Gz!@TJ2k^gj{Ye8cD?*j?OXTNK+qbUl<*F|Jic9=BS`6ItF(fz1^vfW``y}9t(E3yq>$R!n&Sbx*R8uMM4fw1NL0|G2n0~*dmEUFt377=j+yGY|!JhTw&qfz>Y#T+iBym7qC@hzc`M-`Nk9jwtR;;6%)TI$pyxGjnV%!?K+*>GGc3`a5tbO#BjUdI*CrMkEAO@C60h#8e}>ZvY^dp<GWZ$@%NPSWh;h<4xkXVjc{YCk1$e5p5o*JkpXEWH+KW#guQ9^2`q?R4CGhF(Fo-lClfhKgRU6`k$F%HJdUPP3atezwwV^a492nmA^=#c_(6sCysCgG!C@KZB|Ju(&F2ArXxMaQNy?mUA7`QQdD-l7wGNRf&2R_CdwgWiD9LK#$z&-nqN+zPg9#!lIT0QL(-M|201+_2nwL=|ox12_x-^94GB^Rb3scG!Q-pC8J(Caps`BJFJ4x$S^hvqs?meC(Qx=K@5jzBLv-l<&N2JhVi{|JlETxXhYx5DCF+1<^7yFMhMj1b&(h<=Pd;v&}b6c<h3Ss7{1x#uMwkb;C_A1t;S54(5l-86zWwFB4qjYekG^9S1bcf{&xN;);P*)QV0YA8PdbwCTBkAzlUAh)mF6X>do`?p&tY`Mk`LV0g0)yJ6A&f7-MshB_b}PON=C=^uOs?;@Z`CaA?=O-28sKD69)vRo#|of9^FALidW-xi)ff?eJ@gZVQcL(l|2eYBXxSXu?{&$u*ta{D>AsW3CvKM#ref3W%^?`{i?i+eR+ngEb!yCP^I&@200dy|C4L?eP$)@(6W5l5O_Dx{o%!HAo`tXJ!b8};dMNSXVNdqkO+W97=P_HNF$@q(k60H!QG$!(`sBUfBOHAQB=fPp6bp20LDU0wUK}2r+-8wci7$EP$&NQS&K1S!%<FpPlI;OaFYWx%V>}H`(~ko{I7Zo8A|YVq$msHObxJWP^j2ZUrHfqpU!V%}72%iw^{PNJsCCVQ6S5;z@cOs|Ra6WEmuOZO(cUgVh|k~_9_&ki3Tvc4qAuwqmhfdmvM1B}yR<#0*^I_IWv>UvO;<eA9OI%#>aX}Mk`mPPk{KIj6BV9TnD)(1@JWvoah!P)4)U@=7lEHaEyOBSAyUW=vlcR*6xEimjOrI*F?QwR<>j#?Rf#SMCD+O?^*({2FIL|$2T;;@zV+AwFr8e^qwGf*a?*rK?3`231$)sD?gl_g__q^y`(y+Sk>akP`2mj}F)=%2t}+${h2>>Kq&Dp<YPZ0I6BHUm8V`jz`n%U>ycOZhi8=$SF``1|dNappQ87m(OkWy<80m+PARFCohIm9Muvd!QAwb1Ye;FilUB29gG`XX42`Oj5?Xn%Dn2hPkLtR_aN2#)5@(InD7MBJU9*`fAMq~x(QLPkIGJUezfm=HTaigbn>NoaUSp?I_qjz`P)&ZCePu4;sL0ao@pliK8bI|A2`QNV(lRvT!OxdV$SrR8VFI=Aa#%AngBnDYAPNLvENY{rL(AM}2bwj4OH(M4GFG?>DaPFu8728+2br0Zc!(pU$!Qf3h+J#5r@UHw@y05>@$Up*Aw9ifd)1o^a!^A7YF)1pfD{1lvMeL<)&_W%POX|Q7NinlY&by?n<DGm>vJvFf0Dfad{{&J9Vrp5-p=)PKW2?$cM)W-BQMv(@YyuK3mAq*G9vWfni1<=su6PgItsTVwG^KM1>yn)&#aALiB)a@3FvV4}Qt~;k_6?~Bgunn{(jF)OC)&r+SXV*>M`T+mm~8ifQz0WD&fIu`W?5Mz2~HV{-N;>i<q!o_5sG{sT4itaI6z3B<2+zSMs7cn2Jv9A`4$2TJu`Yj`P@h?b+0vmUfaA(?fQ+O=9gMEz8&e?lP`ud>UbLrTa<gu)I?JPN+44l9NLgVUlu-sO;jcJN97?GYT`e?fnLI386G8u3J2%AG9^4DIf)EBD9AP;ukyo~Ny!>AZYuLB01%-7{8rQZ`2^<FPSyW}p|6R?dohjngPw@6X``XG0DX_-kRv+6`i&hf&gC!o@)7IG0b67TbHr3?(hVzt;)yeBMnG(2z5a{UHFV#1IqdOK|NmPCOq~2_yHttAcV4CHgk$7R6Dgn$5DRcfu~N+}0(@?Vrzc*I4qC%u{3txLhe06PR`fq0GSp8dIiMfstqMPBf~|~pg%yzxuF%+4tl~p9!);NmxNEJH0~H_E9S{2YxIDge%FV?P-%kMrx8;*}o&|TNdx)#<{ovAmXoW8kW*osZxc}Ond1kD9WjrV6uR?%ucX`%T&HO5fPdo%J>zx>ZjbuWEepC4Ow)*SHjfZ0k1cWH?GdF!Hj6o~ZPodGyItZE?^|8FgM2Ht<r9?v3cypqu{!&UvS>GO${@-`6;qDU<^@0TQo(zuH$dmsBU3sPkHB2ME<GyJ3qfw98tmDCRdnf+yk@+MLJ{BMMr?lc&dF)hDSH?&kInZBc6kXxa&6&2arUEJ~K@F6{DjO(F2@aIKAE50UC{kR3&`;6_v%WffWTS`MeyCblb01CX{RG9*?kAq}xNt^>p<)>ogD#0vNw~gh?P8X_B4u-FKxU>-CC0~*7z|-DoK*>ros3N&ycKP(U`1akM~z!zCTeN9peirRS*2BSAMHVURZAdj!v0^sA>ivU6+y-ec^%#$ITW2b<E-l1IFdRXXm1DH!>Ev-Lp<&V181j@#xSObz`p11*N{D(Q+>SA-Um@~WP7BoLJVa!#j6%Qbj8N~rGXo2F-mi-^U=CvBgB7)Cg(It<DDV^c;mo}`!1R+t6<e5J&?GHyT!7+NsfiS&vq`&4bc?}AHUZ^XD~DGkWhp?Zq9S<bY814Y;+?3OpQVM$nK}wGC;jVj3mt>QNno=qZdkXz(sjYGkleqTF|ZqDE(N%C2d45^m?NJGAP~^pny6Hl<1m-#oAkJ?(JPm^JQhb1(}M1S@j@$*tkh2mlWugMCC6iOgYp8P@Lwt8F4f>g;IF!;f|LlrB17q7N}KHPzSf-h^x>h9myl)W%G;5dctqF&1pt5@z&XCdKjQX#1}Mhw+cqvJvp7x(L={&KT#fO0eCt-QXblYj3%jPK|D{$t851Hj5>J4yh(=@k#+dETqul|cn=u3SaIe~v10G(nau1*6c|5+cv@Iz%yv!K;l;7R!;!!Gtv(j|*D3>P?+E)<Ta+r-uV@Pp6{(`dz<hTtA_70^5Ef=}K<r%andpl>L@7AmP_9dV>VZ*u$hDpo&$H^UKkP#%mclwZCmsPzId6uU<w0m^hQ5s$Xdk(*_<xz7bJ~Wg5y;Hhg^KrD8IG%8s3@oF$Wf@IoOvZ{b<<r#d-zC2NHAZ88@2F|#cr+<#f%=5F(*)In;k4!t4R92KV14Tj#e4wW#T!PvT>auRw(pN!ZHkS5&<H%g4Q!bW~T7=Ddf{^1T-BnQj&_~Z$?&RE)!)nh3{xeb2PsPs^5@e5qkG`;G{FPABs-_>=<IoCsMSU^q}IL$mQZEQ8x=ky)Y|4e*I_s>w{9^S-o-p0ViP%rQY>MTGkP(lCfU*NG5*f80JjIl%$-B6bjN-eoJEod2k=$_n?PEG=4A$(=^il6tmwmWa@5AQn(D7pr+(U0+WW6{IPd=9^NlKH@Y!(`1z6-LxY#Fj?r|!w7Lxm5f!Y0h)R0`fAVq*de(S)+VMPF*zDC)DjV-EY(r@eBxeIA%an}vgxC94{Wzvizpl#)vEtHv+Sem==xQ$Jt{0V6Rm!2_!(F!&<f3&oS+aB~NGv_ARvSD}28{kTE^%>+;@&>d21T`f0=ot;(dxp@(Wo$zWo-`R=6cA3uq~8hGbZJ#dn{GQUZRki%KD0MfP+iTv!<}e$LX$dQN&52pQLiG8~!#ZAX+)hO8<wi-z^PfV~qh9#)o*jJUb-M>FVGBMWWdkLL_+ysF^=Fr1ED)MFTo>#tC|<@T!qJPMhtwMOEzbRK?zFS2yU`YddU8&xYSBHbhK52}SqmKBsM^(#u(RJZwH<F$S$PLZmu$jZ4!S4rfl12XQh7DN`pH3l$C?*;oNB@KG^VFIzAl+OqL1egccIgn^|K3fEsmQ&19Npsw>h=OQ4Tat~MB`z=yPx+~-15ZxE1i2~Rf=`66*zx)(z3G#rn-a)=dyPaKYQUQE(_ob9;LW5LN)?CLeW1srMi#eFrweV9sHx@`!4c1jGV;*I<FYyvj9c{9{rp6-eJEqNf>j3XGNg1qVc0%s-<sHroQP8u!$pTkj2iKqeScpiOu8FYoIO+#?<EWC_DK}5*9k43)W4*iw5p>W7tPr-R&QY(L%=gacIr6+mCmBJohFxz}qjj<Y6qyoC<4O(Ps&-iAu<WGZUUMW1&Q$_NsjYac+oY7-{C=Q@*se`eD)6#Xy^oG)Lip$dK<^gpo{bPk_^vyOPWAGhjTr6rHW@7Y1XoOx4@_F2>x@V~P6WqAJvarS-SysnXu)f^Qa#_$HOTMyZYT-AI&#RwN4z^btO9|`b%!{27~f)z@he+63CBp&3%`1U5Zj_tx6@lokrCZ1eQi=6(M6UY^i(YNxa@U?oy3H!k{D>3qk|k_fEjXBBng~xKvs!gCTQFym!gKUL+@(?WC-vy&+QYJ9~e9T>aXiNoXGys-bJab7l7Ao{H-OKXj82{Taw?NIeR!56eZ8AI5%t6&vOjADBkW0$A=Ek6c8RfAxn!YXI-^oYYB*Pb_^=la_${8FtU!xuQ*`6!4;)&XTBw!TEfPdGtA70zWyRRK4OU7hLcmST*kDe^b=y0M4^5L8UiVyz7+=_Bh1E%GT-=r_Ky$=851;-MBdm^7{PX+J-gyk9{8;~S9`z+hTpcSHFwJwi{^-G=t(Oy+&)smeg$f1l`Nv;OBTErIM(@<TPituBIlJiBy!)j-+CvGQ0z!*oTi<f%vAPvX17|kQd6tI_t_gNBjiWspqio%NX)`<b%#!EeGsI4o~bA(n>}4dNt%qMLbvA(-=v2jF1gqpxm_Tbje=-*^N4}lsRbH$aauta-{uM{v3nU0nTKAHu_>M-$&~?35@g%mDN{rS8`jjTK0JuGJ;y?UYxrZ9S{Jh-$tWeR_q^apim+53sf2iuf|iUB;6GF8(1434ze0jE@*FhfhC72!-Qvzg%Gz0*%}C41o{{?aQm#L5U%$bAJqEHhVpTpOBF*LK)B!RqqXh(dCVn<rxH?aUqu)w`=9gd$R^Q=`anL`m&0-Sw#sd2N(!W0%Y!!pV)Jn+dEst_Gy;mkZx|{~f5~OuXX}s$nT}l8YSne*C6HTIp^Kcs>Uw`S<s>3%x9P~(|JK$XU+Xr*FlN#?2ZapPVl|YVu!?*w|GAc;1s;4@`SXu^wM8v)Q89+OhJn)G+0+Xkz9DNj<S*JMRGA@Rh)@QlW((-J-O%%jeca2zjrRc!Ko--+pPQiM5@r&cjlia9lym!8yTm<B^K*?AS5T_jq_Wf>~FX&*RxnPQ02<xM2(uV7&1BTgAL9x!(K*$V~n34z@ue3TK1;47gauPL3MtmczAl1e(x9oA~{p%1CyrsDr!Ke^!oV&!c14Zc#F1ZED*{WQ<DBFkzOw?u%v%yozXE`9=y~I!v)42M~gUdDiA>g#RD`Q?nB>6}&#9EmBI#=%NSbiHw3^y>+dQ1lU5Pj=aDqhHT2~U%@bZyE-gMy7psX+{Wk5S9BmCcmJ03@1YtW3|63n{x|LM(wd8eo-UsUM0EE&&SBzJw>>toSllh+)Af-aQ8zzYk!2UN!rTcpnFd&FPnUA}#07mi&DQHP(&tHCnme#GI(qOVx1ZVALfk25Y&mz);oOn?H5bU*09`D=u3VUn1eTVXnkocZQ2p^AMtCv8k%(aOiap*Y$uEWqOCdR@>m6xPZr#ExvE*h@32)+&aps8ZU@(g_7p{qdHTuTp-hh8qvH)76>e$wp(Q9LsbBjT+xUanJ9*jnDxvIDv$XbvP6+=>yk;$rtPhgvEj;W_vCcQ12H7>)Z2GjwK3ZIDEW5<g6nP&?v`0EkwyhK4ew0n4jtPPx>x44!J>0Y1wV$Cyfd`SU5yast%+JywN{t<hHFApifK35zhs0gw*1fiEL$l#3V<!h%~{<{O0y-tHz|xNDdq&2A;E<LFz}Z6M$Tgb?j@k~!4W5>Fj7+ymvBt@IG`5YW$VIC`y~md6==|&@S>M4yU8dlkmO;hOuyR_j)AOisGL6HVfN)B$f3wJlw}aKHnNF(IOo&qOFN^SmiWr5`yxS(CyS6aP&`pemE+Cb8y{RG+x+_P$fnvxfv?r8V^<j^N-Vs5z2DR9*LVnx3c|fAE<MH63NES(Ol1FeuVUZrE2`Bzp5%dU$^5X7of^LBtt~^p+N-PB2_%G>+f|}294LM=@O|$$gk(@v8u|#5ZeF5@H076guOXcop}+`<_>jvyw7(3CShPOeI6!zi<za;46QJehQ~du!-)pJ<G0b4kt+1*7yg3-8;=JFXJWiYogYrew2Q0}Mwo@;q6KZ%Psim?JDSXd-#%TRmv3@^VDue_QPr-Yaa7_E31mh)%TsQ>Gs&Fzp0N(mc5E}GKgf}goJ8YnZ9@(4>gsJ_yZMv2KjeDLwH*bEP+3;=Ob_KcaO%KlF+}0cd=~sNQ@W2nn*(o{Rl@xW042-2YU36i8&nOB1@76wsRh*vTni&YoOP27nAAW6pjOxn#h4>TU)ZD3NP96<}LQ6`J{W1{}h4<qiv$ihbAR^*yHdR4`9)+>kYB#=bL7oYf#1sN|K4Foh51<e%cl_fa0EU18W<0=+08EC=#`%v}d22rrJrl|U5gyQL$^^ocC6xu%aDKvzF8XM+CGffC*;&4Mun1wis%E!%xoX-&?`sT>3?->vxw}tNgy5Lk_*Af|0{9#v<2VHHLRtDa&Fj;Qf>+6VR>cz#n^;br(NJ%h6s(n4$obfn{D~^D7~U?1_hq<w397FH({N|$E$R*V5^o-}6(=JTL4{!6DS+yUe~i~Lp(V{f=2f1&4Wz1yrZ@JUdb4g^ssHkO1B>j!UqSac{}##rM$z1^$pEV@T7y}FQWDeBh;J18Ue^6|M6Csqwbc+bOokB|Q?6;o`Njf*<<@V|GMiO%b;*7=_MimmKvM&>sUIY4q*L69CW0KX`8FbYsU%I82`>2JD0f{*9kDY)$+qRI8I}2*@MY!HSL0$$RAhe0Lc$+LQaO}z!(}cbnM+jn>6Kv-3N7FaSwzf<0G58OB;Z)(koKqvl0&=LDTeTC5E{dW+myK}Y1%e@iw6+K7!EP~0=)pZ0FVHzl3|{8VjfQwkOA<(uwmG&%fp6YT{aI4EEq<yxm-%662&qy1{@nBEsSEc-iTtof|3yHM#i?@F@E-|$qfC%_^qsF?WwRlf0nwMC(B&C%64fw=2+gk^yWbOe*uB&#9a8*vg{C0n{?99a#I^&bb>&!yq1cWX01`RmImYEy$eH%I&YO22nAAlrUzoGDnx;S#i2^2Ql`>iG8FUpR2Uc+7t4Z)EFE|hi68`0K@gOxj?m|sKB^x9s_Oo`*BROUCKd7J%5vJdveNy5rKN=(w?+4K$#6g2v$q{?>wa}_**sA=w!*X^G8Ybpv5RTFYGFK&n{w9aRkhHx4kXs8I@ml^>vFNkR3sE{8(~PK3iCuRQ#}D{;B>+CG;mT41#mi%FeVJ)1He2D5+xFma0^8}jT8tFnLt%&y(j9t5|Yk|Q;jfUgkp_IG?~(SAPQtUnE(J7t*QzMm5{8$1;SYhU@#0$#V9fr$wZ$Fjqm8toz*k*6V)ZQW9wIAx2xmb?{r)T1Zp4!ad$lK(K)WEAkU{ijj@4)%#EA(TU*7}-n}OGa<02y8?P?6w#KZy$(ifUu65h$_vUI-=55XW*c|(H)#>Nssxv!pb2tC>#!O{obf8XRzGox)<^161IkIH6rUR~OvMX0}blFHk$K4K==KbEz#JBwi4Hexw=KNRewy(QR+wO8}Pi^JZ?S0pF`+G549lO!3Yh1TYZ$w?pWUtHmne5!&{foNo@f(}-)P|0~i0PX1YR!$qVoYRAK~BO4b@_cAZZChsUS4$0%jvioThr<Cf41xOZQ0ISw|?JU&c^n3$nCprb8r6aHd7OwbIxVIbB@VwJB8xBlj@?HZJ{*`D36o~5UK4DIseUJC+txNVASSBE4LdmJpc8?G-xVU2IXe}^vi$I`7hmXr&ioZjO#@)M(%VAC^bj&u%yg$gRT3h5Ns^yO(v#?J-8GIJBEETL`eKUUs|-g^b{oFw0ZiwvLltcZ2Xt)VThIVizPbc^!@ebYNq4Ay1+g=JLPH(rO4b7(4r!c*{Fd)8#rpOkvhNeke}R&B!mQefDp<O->|!E_$9qN^HbKd^%hwb5@A8tiqNE@dkN9We8Xhl5*L^^UkeE#M2xo>v6dh{q!q`}tGB(0G(hq!x)J(TEBXH!JK9(a6gvvk!oF>~1{O5kdP2I0>G<;LJH3AJpmYg%d^Szu-mK+B58}hRI2*PT4T4%;(X=+LC;~%h2tl_(hLaq-t1=#S8mhor6rBiRx`=}8;gy7?{#E{}Z2^?YO=!~JQdattqJ9Pln=`}NGEt_9KnGzdL{Zabb>QH8KaqBUP|dkdM;(L=SvU*8VR?8n!r28Ce?}xy_>Dpdme{<EUF>&9UAR2IKE4){aE0$s7ZfnBgD;AMmAe6%rv{WmS27;Ct7MoWGx@-J+hrg>^4;`Ji^Y-}d@Y_>OX5@fXC2;qXN$H9eQBlB9Q%cm)*$KD&C(z=8K-Kx{PUD)IZxJh1aMxc?|`-qY4i+}*P>IRRXlrmiWCkBs%3QooI%$IGu@nFN@jNG$`F(CEmL}1glJGawe7So?H$jN*-{6Rr|p1kxKr9a#10O1<pia8%bg^_&_5pOkq}4x4Y_ZNm0OB0Ct>VR;bDvWiecJ^E#!S-c95e|h{`Q)HUA$DNXP<|qfsL}G~=-Zh=c5U@5)okIfnWS?u0~)Tr4@<<et}(X~Fh~6N3;19urbKMQD|LGB~;7Li^zEwXtUjuKVy}2o7QDH0@g))@%Db>?QuaIZPbTQm>4h>RnG+sTgn+UeY+IwY?!EG1aGJhqJ+ZcZom82kskZ0s@0SCl3N<NX1Xj8Ipylu<KlPj_PYdK&-$y2`&Bu;zOINUb=JOomN!_gkFSGw#yhzM_N{VrSMO~Z#l>(ypgxq4qPn5y+2lz(s>c5N~y^>jDC3KL8U;i>9xMmr{wuw+@R^{#3)Y5;r++v^@vS+QcVgQTF$C0Bi*7Ke7=Qq0x~&74a0iP4}cM5kyAA7EOzziPw!+~wx32j^&S#pg5eN)fq~K+PdM)z9$2V3r5wx_q~}thg20e)u}hG;odL1rxwBrNEV&!H1||FgY<wuEgrsvs(4}NwT3CvNu-am{0*!w?m7%SR865ha{D_xA8<mg-;IyQ#j!+UpxKk<%%Sh~5GmsuA;~C*~H%!B3Ca2uR#_tTqu<uy+@jsr?e@r<G6D736!GsJ3ykD!v!RA<vHHvC3pTD6!+Z_TWpT4Ssh5UqU2qb7tQ+?I#swBSwU5YY^y&=xazdQymtz4qg?O~inu0m^+9g#waShE>Qy+DuMD3e*4k(^7zj|RHVF#9A#n~6fN)LVAgq#piP6kw8?U+q|ZhbH};*{XM;Z{eKbet~?~&g5W9X9l0-)raiR*1FCicay9WD#LQEoaDtDWml3aT4NI*9$kg`TJrV)GDXy>UKW59HbtK!hc%ja{2*me7zdUxP|@{p>lV`{0x(5agFaUPC8IQ;6-(*|@3f^X6YR4&O&c+SmH0jrUJb`GN1GP(+9`;S1j+oJ!UT*1Q$6XaNfR1n71Z?V5J)1d>#fKSfs|vKqXS-Z#|9fxC>LMNaNXO0Q#99S`w+XN@G(f$1yhz)G8n<C!5s4fk|v}FCdlcf*%PfX-yo|+46Ae=Yxyor{P|q0AAX*U4Fz#PEcia;i&Ysa*oALy1gXnv7RY8*)ywW~T;vDG8yFb!cFgl)S`K7)j<;fKH4t6U?Vthi)qhA!C5llhe>_-^^Tx?|;XoqFh6OuW-nuqGi0k=(LS-f`uPNTq396PBh6NI03IEYwMdqU$hzmHNN-k=c+NTgs#_*>fPn$h~^x51FIr!)5+vJr7VgmjIRo6Ch6wBLH+4+Tn8K~sLMIXn9b@ZAoj}{}`ZKWpgpe9E|Nfy@0UBfp??ZsTm!$EP)&8WM0YyyxkeMd6@`&CO~#dDach+4r0sNmompw<RH3>9jwy`}5(dPMO^lu_4xnQ@inbtGW}j-huaSJhVuDsxnDRtbwPAfZ_DruaIWg$oZx&UXlx3-K=G>zoVJF0nJ)P6q$)i<&hc{bRzRiON~iZBOn6uqhIR)B+3Djt97#+UJIq|Jrz?=a<N3qC`J;<taEDePc}z!>UxY4HH5FI~z%h!aWQd`$vy^sB7!H$h8&zRA1i%FD1S`#_$m!Fm`O}%uA?@&FSqKqNWx3eQ;ur;gUO574Tw0Vn>@og6L4niO^<4iiAtXb&-N)(w_-zK38Hsw+QqC;9z!$SA<i<n2?CzjvF(Z?>~m%!&oF0P-PN)qSr6^<$o_g;sL!ub@kyPhd{)^y|LsRMe(AUiquJ5MM4_i3Uz?jD7YKn0iMu9h`kQ5$&(bDAY!wS@^1ujd2B~K0}2zRJwFTk5!WWZtz>0*9XHQamumX5363Y!fP#mm<>xtef71kH@?*j$)l+F^kyD@VcH$Pz(;;V&PG(<FZ!Cej-|PT3AeEeR%4*MN9whxD;a{!yC}6ZmerrSp=c?PPu0j{{J>`hCTm~x^_P2*((z@wakl92SK}$qyjez3+JL5JAlRzwNqldQ4-(!&IE1{o|C`U06>1JP?6ff+Tu^E03paktlOgI6WMkKjDRf`RC^cd^6<S7+IU=E?FeaLy|jufZ;ZWR3`D;`CpFir^4-e{k?mSo645UT31=A6g)A2;oF(s9@p2<8q@y0)uHWTx)1?V`OSQpgRS@G951#%EV`BC1rY#4abR3eZB?Sb$-3qu^*JvtRnebvAsEPWWf5HK_?l%rJ-!Hdq8&rOrn<Nmi<cfZ`{bTa2ALkrHc%wVJU^QhFfF;w)`i&1DQ-<4DZNBSb&OOxkh>T=uYK+yQ+tpmj#(0aNsr@LI(3ByH;1r*&#5hcti`B5X8X*s>8I4Eey!Ezj2#aMzJcXnNRS`U0B^FgU4G2-0pWk<a+q=n>8|<N3q$^lS_gbWI3;fp^77;fu_k43nGB4RcQ9R5+~X9<h;e*`fuUCCaH#4~*{!Bun1FFg0ePbwBXF9C;-krn*V!42)D+0$8l|_foH^w+f(7IsKxpX~2>-39a4VL0p_?ReDe_4d7V!i>tQsKceDh=+fBZ-5bI_q4`c*y|d@UMyEX`Kx#dxBAn@Oe2wWS_VL9$(yQ8~?Cf2Q#im#x$tA;_=a?qUB+-o{nz=N6%R~H|ue-RWj83H;vkP;@Uo<MJTU9`Z<m2G#{sJN%Y5@Sp?CVHc2m+L*UKvpr$1=*(p5ZSJxf2=WmiunahvHfsm2k}%9hy0UCa1=`%-fNmbkI~VQ+vs~cvzvpl!scg?mKnhZT7bw4;q8&hrxO=>B66&#=BN*M&NFo<uVkza3p#p#!2weN1;(OcD=|gW|y(JLBkUWZmaV5EOmtf(y=vF<-~)E1EMT`f<M)#Qz7uxkXPb?SZM>pR}Wug|Kxt?OyFddusz+!1Z|FpvhuE(%iqF=G9b^(a<Lt`5npl{p;NH2^ZA@aEjYRX<3r`>T(^roQwH8%`5)kcR+@)g7N$E;r?#zSi|>uVt~3C`A*il4Wnzzu?Hb9Q^>%~i!=dmACbpC=(S3rOPhoJ{+fI>0&8M&Z<7hW|g<jXO`X)|n4;+}@+Ai)DvNO4>xv#)UYqrsV1+_yDmB?;=@aP4cqg3XJrle9+jS%S(PC_N?eRVi5cXoCzsT4}goBf==lWy~)4T>BF<v~cu2-E0NxdEE^Pb|f*sf+2?y9%O$ml#knrHCw820B&H#jc*8*X0pQ60<hRE?=lvCT`^O{S?i`%U{fL6P`3!XvP4P_LSG?ru46Jxrt+>7d4utH@6Og`#OcFF)zVkVmn?ruTh5NMBH(UZ@z_{gC7DNA2fhKF^N+>HpCYD-mwFP0)GS65(^`+wnJkE?rMre!IS0!RqbnAMtzzTus1~T_{1DT|AaGc)veJQ@o@65uPiBT{kF>ii#Ni6a8krvz}aDrb%9D0aKn87u4~yYod+f-`NTCkFN>lr&<&oV_jyoBK^sxP>>3};C4d*i%ik6~o!AZFNC-f`cTqW=wA41u6I2|W^sS>blH1cq5p}60o+#MJX6qzyaBs^+Vz4VoU2+MG6Xu=<;K|6Jv!>y+w5A6-hk#4A^by%1oxgG-GNfX>b4OeHc>}?k@1>vQ)dC{utJA3_!atiiiM3l6!G+kZ7~P3_P%HzRL&36vNKru&rK*&Q2*>YC`c2HJ7NgEK{tA%=N0osZdm}<=Kukuq`1O5ymqKWj15GQM$^m6|E9Oxe_4cs4^zke(;mXKc;6#F#Q!k6Un>A-=Juhf7Wi@_x`&ZoNGBcJzK9iH&9BLwbKU^7t#IJl9Fs8T%VIhZha*i#7_zrbCkQqSVru@sd29zp0L2bzhvZb)6>%!Yr9*WOGGDT<%=(a~DiIuG56&L5+csF2{uCcw(i#4sQ(n~IUUGcUeEn_1E1tB@W^`QAc`)EB+TA*APlzQ^Y276nMXgW&6<?d*Xve25k%~QVw=Zm6$!kqQ@8A;L#ar_J=ODIg-0NkHJV2XO)->805DE?eT1z-^PWx85<b=L%s8NHl20U9Me;sxKvfdcE;<C3^$85TDf*)&b2RfyIdTHpnoT_2EAcB0>anNe8~;@l8ny0q_;SprmY0P1Q)3>SbaN)B8Jk|=PfH3SpR-W3s%h>C%k(!l`00J;F;i%4%C4FHT1d<bqnwP1%;!s<s@WU+|vGv4G9NQ6!s3ZCJt@QXo)k1)lgy-Xv_5Oc8e=u$#(o5y%|Il=*G2yVz7hwD|KqsH7HRknc(g;3>z7#3lUV2ur}0N_B;*~0L#UK4swPf8FikuQse>K<LJ<IvAUM@qR15^M%PV4$_q%|gUFPDapo@hGYrEDwjsC?-r~Phgx6fsegn6_brjB&bpj-zEq~SloFw3^6+h86>CxJg{T_6qz6alyHqGnw@KF<cdG|<wNLIvg^iO!qpyOD5E$fti|*XQK`9^`IKA1X4P%tANygRB?=ghDkO~71_972O!?{_zb$mJkP9Vw7){U>aI&pS%rmkGyF<k^kktTe2%rE0u8{#D0h&M&peA9kETO{dq4PnXLi0>tkL~EgY(U)p33lwAqT$VD<lZWI@ML7PN24L}DfDxZ5rw`L7iN6N#SZ-p2LkX1QIG@?!ibi9vBzv&p?gnre=4?{Yp2*DkA=Aec|=(w5#<;gUjzl`T_|f!JB6S)3=892zxZn(8_hM6P@E(LEg_U%K~NGXhWQ^97S3EGc2IEJ#~lQ6rcR;;Mrm7Qz3%`6o_B;Y2VS8v8!l^qTN-Xqraqj|Tt*BFHp(stkuaSW*?Rrc9F>J;^0LBF2xD<~7jHN)ghPRAa1nMW6=AOID;JX%FJ0*T^00B<0dg)-F7}mtwxdY8pk92K2$hd2HxC!A#aKeAwu_K(UK0xh4~%+gZz?Y+*bY93wsYj43k^;w>SsT^yV+DZrV$ftJyTSsYpvm#&NK2@m^nl%6|+jT5)@8#q2Tlr%7t`p3H9vPtT73a6e(L7(;=bJCs-i4Xu%{1m0_e!c=wr>aP%mp(<ndL!B(iy?udkNuaUnIIO&9t#SW)k^qKR`9CvV-ZNX_G525i+7#o^;q|N<>iHUDSWzNX;YJ?4^o84ypFxv*J%dAjG3Ck+W*{UE&V-$trsFS9%=`{zFg$YnlBnk!xMOjo5)C0pYgOXel22lpW7?2@lkcfzgNFXB8q@a*t46ewYel}2kIg}9<dZmKkx&RNG{>V2d#j+5sV)~gXrJb{MqMLdL7W)hXL?(HW`VTH(q%go;cR3ww_<W=dP9~C8$1bfs%rL+urk!^RBLi?q&9)7|2i4%wko-dfIA|E)Y9Bt#{sT0~xAg7@(snnC`)Phijq-(3Q$NTKd6JlJ3ai@}9Zdy|cWS%QIfHfOJ`SR$B$$t`K@097AN!^tiT*%?QREM(2-wldoPv3hTwk+H#!w<f6J|QfGeZ$P)OTaqa36hELpuhDSZN|E!497C=d6G|@y>h1)~==@U=l0oL0kp`t6<!*GafTC&O;ge#BY7@p1pv9mBNk%#G(t7<Y`}Ys&5GYYvZC|pAZ{<?aNP=CA!zB$eP6c#lATPZstp4MZQ8aI!Y_+iRt@Xelo1U;4D5J9Erg4E)huOn(35vN{6t4;!k7dx~}TAE&@zpPEHPcyC3G{5OwCF+8_iua<~F})?K&7PI5779T7-$K<>S=*u0c&`nE7~?{(raE`zQCzEojeaTxU8C@GLURHsnbKY(J{!h3R>r%GgMLam+<=Wf$@SfNaLK)JaXLj0vG5>+$1ecU2o-8FD8M7QEH<1gB^L$$SV2amSU54+!cS%6{FJ3mTK{IZ)d%(rk`#ia@f7eTk2X7-+7M&8TY72q`PswyWcnMBwS^o0FxeTLb+?!Ef58^9B_N@Wxytz)dxF5;BmOd+VA=Mv0SmY+J=xU0kn*|4cmmY5255a_Th8Gu8a1MtiOKN}TVoLfD~5k$g1AuuSEc%;2|8qdZP;|Z?mW*<7SYnltF7}4aCHJPPG9qZ#@{vqeW>9%@20LIEzywn#Z!0I&{Ox3Cin6r7ffQafm<_ary)lT<{N&Tg=4~`Fya~tSqBTCGNq~j;E8d~+spwfSYm@AksamF>vL&do+lR_Zhf@DGk`rEsA_osJqd=~9eJUgiA8l7tDsMc^l9(H4(O>Z`<1UDPX!7%Stb@I*Es#y$hm1kzybg_Y3#IuJlyPleH^LQtLhf@=K!q}VuouY<k*7+PHcpyh$#4G>bKb%g04KGp(m{+`YK#|iw&o#Pv$fS~O6&Vf_+ksT)Sz$K9mh)mO&(a1;&Ig0T7GuU(VsVW+x(9w<@k}VlOdPIfTRhNRT$nou3(JjrU<PNO?eMfTY!rH#zUg@YqNIFoJ_-t7Ci8R`7dON<UTWAp=Namm=xhLx*0YX190!YOHm(w&nCUYs$bg!12Za9zfXrQ~f12nAdj<%G(7N)>2(S0*F;kaK$o1j!6mU8n9qO7-wN$0!o*AOPscE`Hkg~;kG%W8%waf;@f8AoIv%gL$#`Yw<uyyzBbUPe88ZcAe_kae+mavh*eLq?6P^xVl=BjMNR?i0_=<+nt#QfKQ`RWOlnso}w6O`8rYgT9!tbF+R&iq(DE+a<&MEnvMSqkM?Mx8kk1)B09YY&uiofO)gF0EYb6MmvGcDet!Y0#9pS*KYBEaoh8QH0B}78dzzvM#-uy5-->M7it@L`{0rgv-1#`ZUxKF9?$p8C2Xy-r9Hm*Hfgki{w|0<TJ@2;GF$-CtMU|U!g9T*sCBAzxl`PL*VXLm2g=XE5C2(8@SCo$Q>qzuJ4O^0(mpX$CRKoZ5|Gn1kJ_W$Nw!_i!462R!7zc%WBu{5)QkiW<`ia&?BeM;=~+h(~O;Vvv(CoTgzJyeMk7}ji%Uo6{@pUHLZ27sd+F2#@hy1;D;!S2YGW|7LTGokmjcWSs9lOp+rofv!*Aoj0^1}p4Y0Kcb?zJ&25yHI8x_iiw3eLS9tBCK^s0vRiKwPJKpA+b1$7Y%8bnPHZb-ZVxzm3@MscjG~*(Xx;|U&qYJ+;KwZ1YiLtUQn9__!_Wr}=XT4`xBog={UsS1xFuKiR^U$y$INHeGUR)U6^1(P$7lnBPC<NvVT)P%tjmK{;V_Hn{PuKu1GfU+n>T{_5c_7)|&Itluuwa((x$i1L%Sx2~0}?S4k-HV>oT1@jIK8Wdi@vphgg?FvA2bgn8hKVB-zwLIQS*No2Yt7fdg4aycRrJAECipRaUmb~L;1$$-jMc&WHsjyBoO8jZZjs*ec)nLJE`!AzNz-392xjWo&+8)iVcNnv*utWqW)2*6_yedz_v?oW|X02vIEA;^MeQ;FM5TRcun{ogX$<%H7Ta%p_Cz6>B8>_dAkWtq>?^&%v(Uy9qj${UMz2|4(WCL8`ft4k?&2`_R$iNHqR%<qu^=k=pYK-DY4MaY7gsYt61xfeWf~E3(KV_5KD7%x@Zp{bD%RLIFaQ7n>5)m+7?Xkh#@McXPz%;aWYN5GS+QmSiuASwGb&ayS(rvfqByk_6HbC`5%-g3SA4ZD%&{a>H<c776oJ)$_LgQ?C4qa)*;IlJ)>=M40WNu?A83;w=x~7%YKJ|W)oo5%_0bX2B<u>a|Sh`Pf-KRJ;Ls9p_-p@=Os{1yBTQr@MJ|5uVn3hk=Mb_xHdq}rF8%{m9IfTR+%Jmg~*8R2##F<)QhSD*#LqzqAv@V|96-ZqwH+G3fneGU6(~|ZB72JSRjp%XCQ>9Z*LuH#?0P(QK;%lZG=IQr)I6>z8wdQ^;NWmN93j~dc`pzEl2gn?^yZD)FlwRpMvzim#}Ek;EU%J!&6p}stB>A#hhBs6j}TqRhcp`m*ILzYgbRMr)cZcbbWx!k~+~&uLsXf%fuAV)^Ic+I^uqM&AH_(MjS5cua5nZ4J8mt*b!L2$Nl~{Whk5@2>>=ue$ByhePLIf^LDpEzvZoA(*BLLlmim;0;`;S>O^L!!ih@%cPbFi_&I@nK@Jx!t0<+5D*nk{6Ur<bq|Rfj&q(ir;17ROG9h_C1qAQdDddM*TaT~ftjM~?z@WR?m!w(c*Pp`?!gu^=P-;r)k6o~O+`gFU)n1N9K^<pI&5@HH)~4;44ZuI4YZ}6KLx?r9zPu%}Abc?K(s^h7c0KFII)1XDn9I?hjnWTw7i(Z8Hdzrf=;*yL_(6X8b48Eu>r-BZ6)wW67=OPSZfF>4y&$-L?E9gg9g1Qfut{;8%)-Col(5d9gNo*|747)Czp?>|$C0~OLECx2<`HButspy$4A&_{AHFi8F8MEw+f#8z^|#CJycK%?*0oCDk0J~K`vQNE-<4-CETbuRmWZ0M?}py2ja7rc0U}NlfZT<|CVthjoCF|lh8AWfG0yw3CeR~e^vkxuDK8mdf+0Tw20{<9Nno(3-#mM--7#j0jN$E1#3px%!A1}xFrsRh-WV9tHJjCDB1{HMKzO}rjE*<J*5Q3=z+)H<b?llUa?GB7(n_;FtN=9w1Kr*te;4eT-&mTvsBBssmoY$wlZ{U#2Ld7x09An(f?2>sC^v@)H)^WHs{b|Pq75Wmk_P3a9g8L#RR~1;)_NXE0Fw`{|70OLL;~DEQc%o&A&0jvG;wot@w!<*Fe|Kz)2A{5L)CMpyZRmwU9$c`Jj9$t0M!S|2-x7Ugu$Bj0Zt1rM)#JO2f#!4ZzfOx*%40!6Fb=u)BVQ}v4)}o($K{<{GYgY6HO*X7CV{vi+I4!!g*qp%gSnPI@P^Vv*p`B<3^Arex}>~v^IMJ)keW1uXz9eDcFUtm*fQ1kQgAT|I_vdo!x#C2pNfmX)zrHp8$H8OcEhLkFp$()1t<xsB6E9Cp5W;n8nE?Q<5o>l7{SJj-qP<3jqrO4*~b79bNPmWTLT1`b<lI9sju63MZ@yPUJF-xm_}Gu{2sqhEy^+SoNIR-EoR(l!|LoYOFdU5kVr7g*o-vrYLR^jiES*6&E{J^iY|Q&LNA`C8BWVbv`v-UOPykbxixCpAV~ogc36$f2rbCFA;YiDQy?3jzkp{B_mJii%cFtqe{_7R>X!rKayE#%<wQ=iMl1?aYRD<A=63?jp$WF=Ik(To?emAllA2oMIDLbXGxNeg@mHRDG3oxxEoVxIO4~!Qc)x_;)@P4h01egB!)~>>XGRma@p2uh<C_XZxvOePDqD{7b!Ztd{&1gM7(LC>7fzlrboHtS7-i-#^$^XBAS@20pXbAW2w#+eg8MyCWNY!&8p;7Hit3h6Qfz?)pA#m?Tg~VQ3c5?t4vU}Y9%o#PU%ubh*3nc;7X(z1+DbtoZrod*jZ1A42x*h(IebJ?($ihmxo=c8-YeTr*vIIJRFsUJ3Ol>s$Hz2)m9`mk(E$Mr(4BkD~hwA=bwhkC8Sz@A(?Q{M4<_iH5Xl3M><h7FX`2Zp$9Q!_o`ePM~Z@Gh^)Ch+w@GyPZ70uwiYQEM3sFmyQZ#~$&y6*5Hdf0+Iwc(+Qx$TS*TAnS2k!t)0N}=%Vg}TX>qnvkBu9jbBZcl5@h1UxGuk)<Cm~zRn4jMimbEKT5qnGSU!my*8R<P$;v<h<p~uia*&q8n(4?$88NrC^{En~O--qb^UshN)PL$zjQ%noRf+P)Mu?UgKV+1op;RGL%Bg~a5~auGRb@jst#tYcR)YKs1$AptHU`bbHtC)?-X6P*Whn1Xx7`HmnsYX+)8-QOA3S<UaYI}(^pW^6t#Ob@cL{lyB}Xw0BTJ3*v!1Bvs5PDWA<bNJ2B)OxzOyJQDZe?RqR#9>#VJyC4DN^X`E5_<^kn2Bj5@q3nzgSuXSKTR&o~WoR43(E_E<)|1`=<^1QjKSrPSQxiycE88zR1(p~La_L}gAS9hnM+*P6Llgck8#AD=<nlk#`B|A*70N;AvQHp4)*5;56P^=(AU5D5hpET9l!5~RU{1^{rKO1o49g%p4Q0}vEwpaBF258fCBVW9vB4IDhUFu^07C_%W9aFFl`1qTp7K<7c2K`a>PaDq?(;Q$OML|}k}1Ryjxpn?S|ILv_pIKT-Ghdr=E00UfbfdHIPL4pg_D8?|@6tdw$jij~BB(idq@sCt8gkx9e^VyJOG8ulU<WAi~5&d694@dkV-^C!2VLdF)`_X<PS@fy0W|OnX?IO|;OBG!d0WE2j%F;lu5z}d+I<K8dhM82&U-FDJOd>;ya2kd}CZnLQJlQeL&?>5i;qGH(Dwe9W6-UT!Y~)aqPWReSYAm60dfUD*DvO<A*6@F9F-UbGlNBAPX4fAoc|E?Q%40>|N0jphD<p~~hCvkFde$?+*^~{W?nRjid8FnTb53qO<w=dt@K<g^Sk%v>&WG=)1NO7!llC)%RuK#mh@yZL#epbh<O8$uGNM?PrcegL7#>8>AVWk%L;@L+kt794I{WU$Z~*u06J);nU`I3E*%B$X*Jb8G#}`L^xAFujfqD&J<`W4*&4P@qYlxI>+t6KR8Pa?Ve?FM4oW=MWxceJnY=}u7P7Iz1{ltD{=Eq?I!dKt+g@H}3fr~*ogu)B#6JZuA2g)SDencgUc+Do_1^Uv&Y5FWWNEivat)7cJEBQT(5EsyRk9u(W6h6XZiC~Q-^G6~L2Acr*!i|&<StnPa;u!I32bT6lG!LVkX1s%_Ii1>QB2S>W#k_mvRu>?0Lvle#aom5Z4|hxKiR5z7)Wu*s^RB4R>CPd-{5a&$4cQLru(;y|at@laf)ULb%vt!kcJu7NTSp@3+4iCXl7f3d$flARbTXYDuV6THnv>Ug3$84E)Jp9*s0qxQFcdW=!T-CEx~ne}3hC|^$%G2PfLUgRAZYf-uF+~0^K;o$7x8e#cNaV}!q7!1DlQd~#0vnhNh4R+8!rW8)A$xft_>~GpuXF6T2OhnD(fo+M$4kzM;Bn09m<iziHfVvnv>=lIfV97F#$r?na^-jj?GD+y00yRF?Doaz>0)$n-Sa7B7fxEM?_K$XsyBxLPyJ8Ke`VZFlf5)$pfZ<Y`$H^4o??-SZT=F+8m1=AT9O66-l-o%vbFmZa<gw<0*JI)UNN?Y1xV$vI5l=)YUUw&aSL`O-|P`cvPCpOV&?0#p{T7?Rj2Ry1gpeTv~Q8=!vNe5l001(L|g>KhUbZvBHcy?^Bou4e443jZG~Xu3Tu!n%0+xIk>gSA6d28mcd$~v3Q4Qkzf<dxe@^w+DPWC?hj+qPwCSjo50#8dPRWf5Bs2a8ryk6>`OP=K=z`w9SoScJlCro!unOPQx%Bg%Kp@Jcwf%co)jMDNhbIt?LF59HiiMu_gB?RjR7GiqPR}hwTW&_Y`@%R%PC}lJvCyZY<{#U$&X9LHPA1bWr1`m5}29yTrc9~co;=qtMR|Xzro*a$g}{<C(v3Ur#!GL+U`o^kTkUor?7oD21<@|ayFVlZYAcAtF`nI9l$Q{_R?}#b-@>ZjZOX@keQ3|^8pC}fyi;`3`)n>s)HS_h^=(v|Kaaokhz$vcd6VFE`i&z1cU7q5%gjKU2hA=oBY1!TLt{-lac4nlh2IHfCy^JpAeK_nY64<smSq<;NCB?gIg@H$*16hfA`-^OBY~KRmLS_=!EhgsJ}u#eGV3x!mQjfjwwhJC!(!UY5r15>a*FUd18kDT<uUu9)@al)J|U52!U+y@VpOvH+6QCid;)5Ny2S~ej3InnV3WwvFX%sKRtICG*VJ&_q=>{Wi}vz1opV?GRmSeh-ValklO*Ra)AV%x~gVH@%vL4pIId=_N&D68CKA&#NYyQ{rUO-9l3MKtCt@O{7td0`)7rkhLfe37;Cal$dU5pa$ki^h{!6E)<`X;R_{@YT9vxh=p$z}yMY#bUIk(UXVkNs<eqf4?@r~l07m|<A(NC?FUEe9qZV-$fIlNL0MD1sjp<>MdP6$M!--kLCmLpJ(!$QwX|AdEN+<Eh%LxvN$oh30Nk5Smt&laDY22yHkMAkh4FO*D<-FOfI9$-37yE*!qj~MCa6&N0u?S7Nbi=}fm~|XD4B}u5b<@yJ$ich;<1rirUtqEvf!Ea!3nSIr_bmV_pK((#{pW2yCc&Nq)X7zGV%DbrXkg`3VVJ$9H#4-5H*2LPWEk_@rABYMjtj3C<1Lxi3(B{Y2_RcfJ4It2pC8ib?)oC#X;{Pe^7YjoIsCme;7TMFhI6idhs`sUL-}Md^|_RWU2K0BlsSIgAaJ70_bV(>B~8pgMthn1D-d#(DY@n=5^J3Dgqp5Sgh2y77(oTz;AE6Zh;8#Y(QFqli$Sw1nHdl?_0AC7Yne2xIEK3qLzr93Z|U<SxdY&zFDaB{tVC~PLV7y``E2oJ%_Fs;`(t!X0!#B49~qyS`*+OtMn&;_NJo}*ibycYmkAqsE&Lsy`9QMQ408$QjL)yBJsI7bpFGzVaHh*+XyD0}+a(f;7WnUx-?>RWaQhUOzW`P%v{3wMjFoAxj7%i0JK#kyc77sp<rqqm-S6d!I#UF;&Ot5mt(eTo+yOO<bx$fozzNOxXCq7kE0MxVha@N&76yI{)(a`g3^R_A3=m0%BJ>CSQghB{+2WEh@a&$*yrC8jTzFpqg7$6$_=?m=m(TLP0H`>^c?2H-6K{sr0FDttMj8=40LVtjme-BAp<Bz>9kYg*q%avcWONCy-0i2Iv@mpE^GJ$F#~kBt`Tm^$iU2e@hakW)IqSZD7X2xsJu<?Tav1kwo$}q3dgiM2qKrWueQG&f?QLxTs|ih0ylf88-TAB>P*jU6V_uo6T#^zm&k~b35$G*;ThfPvyRiwa4^}0Ur_xodM0H8e<v~j%YFR7Q{z39eNF7g>ML>=6M9!QB=pq<YIj_xhu0ifrf1|5zSf6F!@h>T>gMjf+>}frSnNFqS%ZYRwnn%o<x3lLAt*`gEw}|0GLv5*DmX)R%&(pe_8Syf}rZ}Jl5zh_HOAVe#0Iq0itPX$i>SGZlrViQ5^{5aQM$pq@o@ghgi-0}^=(LtP$P&;bFZSQqDRSAqInnJQqQ*RUmnNOiz3_m$@E{O1g%jRMg5qP$gUKJuv7TFi(6JVcwU&t<yN`w3Jx0&*@K}h4TiY0^T8^=%5v6H_7GNm#3l}%P5Y?;5w)fuQHTbr^d|douxHC^hlbzxnhxNl{a>-_hF3K)!D@ox*dIQvEN}BA`u*cuMmUYnmA3a&|T*-Q**}7azLsYc_-207Pwt&!?4z8pXj=M&OYqv*{SStn8ei#6ZrOmsv<4!@$Crs8{&Jyf*LSmLIWpc7Z(5)#HFjcV{XB4xRBD*g~EDD^a9RXF{8~n^sv=O<{utnp!%F{YAU|Toym@^NYH4GMMPNYaF_3MAm?QbWl+eagGMqw|5DOMU-!X{F08%=;vde)`0t?~V<xk@YS)Bv627f2JG9J~VS9;-~EanS{0W9Ghab+rSk&K!6rF7vd%rI+T+;Cg?FQ@bq;jbru7qSt~Ju!E?z^hOf=IXFK(7?cEM@Tmp0c?j3Fg(@+YS1x;r-12ZYIkUIrtsp|KoOvXAqPv(3At+YBWx?Nxev~yVcNTjA>91V;)6sm%!Y}I}4Pw+E3oIAzX1eJBm%hmU{iCxCKs~ksXo=qTIm->)wA9)$-$G3kR2pi*g;|ceGR$pL1#M!M-=}NlbTav8KHr>yLGoUsN(Ay<i_~VdgQ!_#YAHNP1*~VYa~sfLg5Xep%#rq4Gn6@2C@-wTJ5s$`lBBhgEtM0n8m+Ckgk>W7MPy`jvW-s`Er40M)ZTh{Br5O;w>LWC0C<iMm5RG>3<*U~owQAoHV#oZGc9>f2jxr@Vc8zh3o0>23V^{*82r))ht>I`?-f9?mQ||s12XF0A-q}V<od9&rpsA$F~4yj3EKjlDVVM4O_PPcGIeX%jJ^}<7=$XGo@W-146L>Z0J<n<wdD;fpGpGKva?J+Y|ZDKtw@H7yeupjE29Tl*{xQoZ0LgF59rkOP_zhKGt__Cy#vBJOKFp*UIK5|q%=3HT7}@HH)1j?e#%#snHV(vQQ~1D;(f~k?RhMCN4PyF0X`RK8J}d&nLSIivMA#^MzrQgE9dOaoMstXz9Nazy38L5>?OJhGry>FS$g>n-4p=-8j9p=-QNrW<mU@zWwE?}eKk0W4gBs@C1IK1nwc%5{rki?$b%BBVRuV=p@#OZwsoetbw94AYMbgFZ}X@@%**9H^6%I0h)E<EF6`$j7m<@0KOz&P?sQwKwojogmY8ibd*?(?4zRBW*>tD`sgpR4y;wm7{Lz~m1P*=PE|e!xTvsn(cI0K&Jq;`|Db_)<$?+#U{F&Xcy&P>%5eVUv3m^qp6V89>)|4dpR{F`^m*QVt|8(VuH~_h_D=LA9cV&DTryo8#BzRv<YNt03@xV41e)267_Sz3FGQ$n-#L%Ca_4sV_WM}y*R9ZZpm05{mOtZH;DbzBa+1qA#fMq76b@m1C87Oa)dmmZ-x&*h?Z&m0*pxy1lH$X%^f)wcQ$J+Rq`z091gwpIENaro5!g8VQMJPCdR}*Ih`7CD`$wIw`8ZZ$;oIiQ;>LkfSeK0mI{zdTitooF!N#B?~H{;!XgKKK&^B+2(Ai&-Z3HCO-=$SQ2+(SM{*uyN#)5ThSDJ7*z72ln%Wnp{A1_1FQh<1mOl=@G_VmLDXELC7TSOvp=%lUo008jJmrTUs#?=ypdZfD3f>pyl)TFb)FtTLu7ET1ph%D=o6NuWqpKIikR&FW?+2I}u8wVQsLzy#XqqjJ2ozmQg<EiVol62AFu_rfvz@Qa4M{P9QGvhWWM>nW`l4*MkorR2cRhkeJTgI*SY`^fgCFSst49)HhU_w|Mg@Hb~usX*#&RH*L6wV;*^U-lSV#@$Y6(P^GT9_5bQQ9aRH=B-QOAD<@h8NZZheyH%x$3_zykNQHpwA8%@PDtjCR=%y~>x&QI`hBgK&t3cD8%N4!{Tj8^Cof1W5Iza0MMFy>MXQ#!o7wo~U5&Sw1ApBLt=3ho?GUfNl4@Mk7}-$4I<xB2Tc((<mIMmu)t^ZF_hXxKXVv)WjHcD*3Dch=><+Wp2eGN`{$m0w$fmu5Pr*4%qY~_BL_Z8|zgZm!CcZ3e2w7H@9CV3~E%+a!`xN;(Ze@Y8G7Tn5hyT+?O!TMvSYNpi4Pd03-zL!@Kh6C<{=(mG)A+tQ3YvSKzRgS_M%q`+Gv@(>9Gyd!WIs+PsH#OgND`m^4ulFPVHgI;UKt#&BFzHWxSyH=_E`>iHpBo3o$bYL914}`1?g={{v(}|X=cp`VCGoxWrV|3l+M}|fakZ0`w~W=R?riVxtqzItavLdp=&~M*Kz%T!W_mzHIYJh)h}Bh_%ALBfDw%0QGibd^Rk9l;e+$Q2au|t`Pjcjz*jas!}Jdc{Kc%L69adVHp74$0C~+x$W2sw1Bx_FHZ}lhjM_ZirT-&+=->Eu;{uxvjAuiH^~zVZm0$1`ekkyp!w7bF@02n!HYFi-4I2OdFa5s~kpm(FF#{f5Y9yV*bllrf#5>#hd?#V#hb)~^Zq>99k%;Pa0fBI*uo=|H#2)0j(CO5Obvjh1b~p*l!G&j2|5Xk%ZLDe?E}N*<N`{72oU2vq6|lfvOjRU(bnGHQx~LbcX%!R{p~YwxjLK3gle!qI;DywvB2~DqBv=*UFkB>cL^>)6ligZ5U;vk(E(6M>RX8L88veOgDYT*YqLtWJ9bxh?u@e`IXuyC8ww9zoeDEncz@wWQ<zEzPIlsT<hFo6P(vXmP)dehK61|a#SRfJ6>2|F-%(bg1-Y$abh(c>c5uT5>H`D3f%#vjFOHm|(gNZf?+%0QOfzvU6)cNh?$Wp%P*467$DZAZ`>p@2JT;bthiVH-R8ulQA?o)5f8>uQ{okxT)kt(GQbD`EL<h$nY;A9U<$T~hgx-cz3=uxl7($@!3Yz~JL+m|oCu1k9C=eA$bb#)bqpp%>sy>LjiT&xQdDm>Va4A*$~yC{gb#YV8TqvN_<Qw;>JXFc<|OX)l>pEvFJ^rbULm?QK^r)0<!0Rb3RB7(hV2H4y^`9WsD7EYcfiI3CWZ0XhLU-HI<ElKa>cjQOFY<31{!1uA<jB@(EORT$>r>G&pf`sE3Fu{pLwnC!-#WGF>g;h-#jJg!dDk#<gCz80|d!nEz*oum(Qq&69crQ;9s1itEY6&RNB*4o+7z(PXJ<z8W5Izi=U|=As$MW$}>2$1VqAo|Vw2TR*(lQf@1rb>)7Ra+16rYdH)K0ZraVTK;L$eTDU4oT3I;;WZX)ra2JRXmyHmIB6q1aa!o;(-M1Nyki1Oj3Kn;HQK^TB{%DvVJ;m<i~!6A<Y00l`RhQ&9n;p!h7S8_;e(y8*!<OxTB|nm`_AGlf8)N@Lbu^|~ekt_rHCprEJ<mdb-IY~3u^6|v3Oz3gYL%0gh%UI-E{1Q&^fh;x;3S&@Q7#5A!N7Z-HOSSy!0sgj9Ff_a~c1bhk10o>Y?C=#Us1||&D>Y1$P5-}FBiPNbO01^=_!hnED+G)X3OfVLfdc9r$aMc<3gG{OP*ODo*pCg5HLYdI_7*c)_&KVz!F}?@sbQtA?GUt=;z1h#bA5SRI`I{%Vl>N;U1_cQ0Mig2OiD;?wg*GWFiiH*(D^xTMg;b-C18ISZ3ZXuLc;MO&aF@CfVHlYnI39K)gt3@1LXY>azZo|C1kBX@9~J#I^K(MnxW6qK&e|YSZwiKv1-MALnu@8=_$rWJJIE~^y2@j_=^5xy&96hr1WYtH9nKXYyMO-rJ;Oe`ndiJJ%9tqfKj-IX=Vg)yXPz*--Lq?VO-3{f9v!)sEF~B>M=7cM!;hIvjP%)^x#{DFap7}gexHo7w_!V7ey{zbN5+&+mXLCU)8#Xi?H!-P7u_YSXq?{^1j2`pFDFkbsW&@Ij*+*Q9iG0|j@hlNGE|GRfg%Gj|1;?ozrRUe)RIlLqV8AHPL<ArOZ!L2&O+6OFjUxE7BOy_X=ja<MJA?X7(23ijMN((7@UiEcl6mW#)dBGdqW1<9i6c`vitnWKI#99@iCjyDSWRBK<d*YMwSj8yW2Q<HuSkte&GB);JwJc_lM3kO2@OAPdMjXNFR+V>L+%jnzmyNU(Xof>u)(BWZ)K<fbn@bgw8LwZpKa;@1_}5t!x7sYR>2yogNqV?*M7@KYbpb@r2G#sb97M+6@B~bog(~_PP-#b!P4V7CM&IbNvtlwEX;Cf7kcH0KGe`{0vG5tN61`4949jeFdNCg9#XlQRtSLo5ktOn@#AdDGGJe4Q)ooN5@kDZO7KiB8;<{e3~4>q;hss5txR)Yh8^(wN}P)&q6iYu=b;ItpsBt@?**SDPP9@Q5ois9qh(T49{kSvn7@7_-W*32}1+pZu;{{e`lYxEtXL!Cv+VYbPEOtcVLis!}n}pfPimC3K>eI<Vh|JFd;)Vdv%*--|bAs{-!dN<<sfXA<p<SF3q6-EM0nJZ<jQkQ)X;z*ibfxj&PkVDp115KAD@**RI;fs9q3DwV3^)+thc-3=j_v&Q#L*5_gaN!1USS(Tc{$@>z+oh=-M+{&Os{<JN99d?Y(Y=pG&#TRku^R$~)P8?m=jjVvaY{i9ouOUwUA$FJh4fk2Ztu81OSY=jW%ZuYC{UMC5A$DEL5m-XPlf@6T4CKgoA!~)5};*RC>jxa=)s-ih6%SIgA)HRTcaMQwukhuG(@GR<s3B{<#Ev-Ee233F}{!n}(t9|x;9A{!-VKMc~=^(py7vt=OkiwU8euqV8!=!`HdHj9X?wY-8_Kj#+WMf*2#$^MD1C9YA1idV<@d4wo4E!%T$0cIDCo_Y*ka|TTBGC(NNW^w(Xb?cJKkVlC<;JYVP`}gcY`BNTiU}A@{cNlR>Ga5xrBj(UR^05wQ=83OL9QgHA-jxIVg&8Kxv3VLYLeM0^`StTbf!Ly<s*0mAdP^18hg)0rg6x+i|<+|$#s#KA`(;0ctV@N<~DH`2p2U9ZK^~9iG~IWK9&P#!kd?p;oQWzoi>&U*Iz|lRQq00Rk79!pzES2|8+6uDx^+#(OqpGX+6^8VJyaqYNscvnDaPK#Es3kK;6OuPo6?eS>jnDzOE7by6e8T01?*ayOPVs!IZUf)XKsBY%`jloyJoXEXu~HX`*VUV}fE!wRc@(#jJ^<bgQgxjm6Y7Qq_FyN;Q&dM#S1&=22-n46;`XG>ZMJpN)-ry_6MhYSPyWRk=E$v5UxEOcxji7z!v31<a|6+R3t@|K2?Nabw$$;@ebL69u93^xhP1(gvVm8m=4&RE|jRYs?yw-3?ji%&X~g(P(JdvHLr^ilbdxvvgDoV>vi9oed2OrrPM50)<qWW|_n`!Ma<lK5&};e)`_tU&YO_n;&zgu_t`(A9Wey&guUC<n!+NJf)oU=gKLaKezOjtYgEa)G1>`$Q+DiH2U)kgH!yqL)i`7%nvbA%HZV4+}(_>T6T|==Y%lI@1~Jqd`&&hcK9;RjvXIHDj{{yc|hwim%-=~`SyQ8kMe)YIb}y@3Z=iE?bCTi$l&YAHVYfJ{3uCD|4GS=E1ql3XsN)5lcRhpJ5Krh$uONX`lK+*hJTX&YvzaXHH&XT{-+U0v&cB^+>$!w#_p&}qtQ_;xgo1e4K^r!qR~*eEhY2Y+p?uYgz{gc?U5b6KacQ5&{^~<2$l0aD*3r~St=Im2|H4sGCFmh^qc;BY$>H=kC8rh7^hRGlD2o#4CRoSC&R}+(wEQlC+u$T*uCG;Ea<bQJUl#poRT_?Q3eh)6@r1qpxIDsvI1Zg1%yeJ7HD=u_Q4oUXe8ijS*pZ#7m(CVRkf%w+^5hg?f8~4wpDyl_N>~R6l*aU7#p1p%th7MDw^7Z%dic#8>%Ucm0~HgijPiWxto%cYSrW2)~Kp>EEuXaRkh`6G1sel!Bo34o2ZGhl!$YaO!chGti%{KJ)TbCEm&2mtW_n8VH6GJQ7@_<MtK^SsTm403p2aAsa1$~Basw^R`Z_ZsS<^kc|yFvu{IesLvwkoP_e94pS4`6L>mQc2B>i5S(PjMDqGpwXGtMui)EQLTi@hODogKxko4*UhcRWSXK|S*GlinahBhL(R1!>9?OZ||su-10E$S426+Ni1A!N!EGV7lhC|;jc-PFlk3<1EdSbgBES}7CfK%;>zUG+Hjv&LW4v7ceL0(Ly5bM8V?a&$b_pXAx`!LG5Vl%9?LVMzh7rojl{Fffs(avm_E=t(bPG(s7g(4&0+yv@@+PC6a-^y)6gLi{3scii0&j+>Lg7agM89r`~<KoGG=WFu)bnkZ5H-+MHAj4Xst*w9T~<Y~YB`H^iIDV4;15`rTFSt2s$j2>y=&#?y?T+$bphz*aQk%2m_#L8TxwJ>W^nNz?t9v>Rk1c<}1OjOTRA>i0xJ}^EE7#B?C5@53l&DcQWloH5L(f}p?{0$FIDE%FvWY`a9bOr_n$v*f)I%jm44wE)S&Mjh>O|%z_z%8<>#Vi#D3P>ze3E635sVv39U@#06_~?90m8N3ZzI`krMRqUNq5)P>P^c`kYQznAIKW&i;()}s?QY~O5EiC-@w`Qm)D4o;I8<xwow}143d05V-!Mwb?yfN!AH-s|Q()c>?LQ~w*bIHMxxojqC{6%<6(6NbIk;8U(*kAkfD~CoAvW<9!lvd%sZ+J6K<g~5wY1bKtEP!oid9i65F~X4qFxhK(Q^d~i?Iim%V*D2@q`72qk!heXuAdyEw<9sKm5vbwNq0<HxHAOhKKUqKq%>JQ83*;)jC7gzaZw)MF(Nm3DpB<5X#@F&p&k*^^vkPCf8HaoySL+8k-nbY-V^U&lDp_tvocQ%jAL;a8}L5TCnDQ3sj84EwCS*kIFUGkE^mYO~*U_)!y@d%F|I#!7JGpSum}ss#>5Hr;ez^b}Ggi0RR91(?9?m9ux^A0(n3lXHmY`2Q)%TQp$~l)IcpBQBfTO8EF(zfPerDj0gsk1OQa@TgPRbeh8~mtKnZF+rfb2C|0MR<05N?tf>ek-!1Ky8qFTyS$isc3s?H}(O~-VzRsYSY%Pd{36br5O%PXF0KEE;tU_AC2e@t${~lNr1*IhBnv~}SSI?-zr+*gro?{5A1PQS6)uFzp=J`to!zwBM>n_{Evo-XjTaT_;`*b#(wHwq)A&J&~zu1Kb_j*P>3mq$&m^KBIO>leh*RHWb@NoASDZefNOuL1O+LoT*6d!Xxo!vgOW%C$yTQQz#WvLbjVp;b``(Hr3kap__slYZNE>~TAE6%4g3R?0p!kUR3D{1HEE1&S?J}7sn9eqBjP-MNxkcgi=0*Yp0$*kbesl%kAnriQzYy}5O*GN*!MFnj0asjQtnUqiv!a=o7slA{VZmFK9Vtd}}LkBV_AXYwvo%Ka_#*4*jPj$kH_RuG@mluwRb3Th*e4q$<vf4kmKv(MQuT}6%vD>oOQ|5@F$<W%dZC;<MU?9*=31RhAE!7T=Hs;XksBJSr)hi{zB@eB}L_nH!fY~;XZT>R0Ih462F7NdAI7z}#pY`l_$^q^5pipz0%A`n~dE{q5pA*05L9}f%z~SLZR<f1OqGCEr{lmhhru~vhlTrAR(VY#`OU4meG(k1@c<D$tL)iH0t|-1OcyjMsVX-k9A=7iyJ@y9Oqx!;JOkGi01>?3!zy2c}J4QJSyb_~Cg7x{%P4Nvg#p>;v1IIjPNN!y9?2<fcrN<mlZmisQh4%q$$6i)pW2Lr_+a`Vr>d!W$%z36b7j*X>-Q@Noin}ztvktwWa*$#er~1i8Y*FBt=NVUS=@;R*Bc64UniFbX<bQY^$Qih%oz3#8h}{x8R6(t923#wpR}jG43>k|2jdgbmMi9YabbMw1ZNT@V&JE2oY0pDkQ5%D1RzreThA4pL5#R^?_F5e^-qDq8W1U`0(fcES>bjCj!+<5Ru3cE~bJAz>pkutv0gbPBnIba#i?U(>ig138Xw1ZSd|V)$fmDD{Uz}g0z~bm7w#fN~>Tr)1DS8mBU3ZU3!qoyQV7&uwozo01!{Ypg>805EysuJ#Ne8UiOdNEHfPSNUfK-&^$QITJA)*rpc{$P!FmiPZ4N!89s`=A#AdaECa??xzUnL)-%Fc%A&|@>ogxqFTG0WJ)ADkPmv7#Mo#s&v^$VDa`88R6b^tnoOi)j-m_IMuWKE6oSbt?})aHZVMly7P@QC6ftYMD`4`N=B8Qvtl+T4=T@GNS|?{LXHHdL{Np`xlT=R3!l>U=07EQImtr={?CkxPw<G!c4r6pBl_gBb6P$>r*FlUXLj$iCSDG+o>8leyv~ua;(gb_MvXt(l7LrgWvk08kcAo5slN6{&}P?8Nvj~x*oz>Q>4ifSp)_D8?clFLLC;=Thb2DZsf3G&RYs)@*hdd0|5jM1tp-I7!bW_zH(i9U_TcF?Mz`lu7_kkH)n@TulpJv_hbktA(y#<FgXfbQR1S4sN(yevPL^VTn+VNdFD=I*Gts5tfA4Fx(i#cwT5yh_m=mD>fC(+HnQkQdts#lvFu#iY}<&PcOVMuwrl_Fs<x`xM_Ebn@89=0D4eq6#!*X!7;<1<0uH~`HrB{3YK_K%D49DyR1flb8Rd^m;D`D6Ai7u^22WN0^$#zbD)B5mj%Hkkc3%#`s_6K*rHu#46F-|@O=i13h9<p6P>Umpdr<)HM)H>R-wTsKbCAk1bO?yE=S4`9MM4Dx8Uz0oxuGz?5ewoih^~6oIK#>QTL-$|aWQi`8Jjc_;wE8D?oC_r5S{6G*}&7lM+bjCNJ@E|ye-&$UoOX_R9VttM2n)jlP-G_OCU0fd?Sq+B1uBHmT(uJ1gp6h<Hv+ch(8fI&9gAazUo^F3Lj_k#GzopYz0A>Ey$HLiHcUblC9{`BhCgEa%>4?1c%WM-rnM2H8=vi^@g-p;dwxO(S#0EtZMUOObZeG+Q=d0GZ<lfVTyY|gpNJlbsjav{9|fiSM}Wh1y&x3{gfBwMT|)VdiQ$J$u-&OPp4U0r4qZ(^o;sVd}!5DU$T^om6@0YK@>WiDm0ga=gZ&;|9&TC&#jn7k6#QmBWs@8gTLC_Ir#RVh^1NN_EKX?TSf2W5U*(*GNlELx@;q|iPB5fDL3o694BWK<-1Vt?MiznR{;ss&-oo<^f2fRZg>qiNMQE8$kjcRqB;AcQLHJ<@*ejtsmyFDw0y2FU}cs=IO{4ehkSK3#swZ((w1bBDJjV&bvD6b5|>{z=2uooOuUH_gNVIAfcatS@U5EVX*-KnoO<(jLBm>7?O)_qgz85h%}BX4c?g%*9lHV?Ica?=Vjk1d)8%Um)rfl&qTz_*eUG{8{VPDLGb%8|HMW<#xJHEJ;mT<M{rW9kf#Jp(z~c$UN;#lu$r?@JY|UHfT+7Jim?~X9(6Qh<VWzr5##(>`q($B0$t<gZ(0cvBl`kv-nQSDehbDwavZo?z0v-KA_0Tqv4?rC2F}9+IkB0GW8lydZ*ZnFrZC5Tfy_SW}rq*JzE9K@0emfOvK8#y@?X<owqZcda;h(uJ?F!|PJ5<iGo<x_8eT9`odx;H_o`954r`C`>@kg_iuvSjY{3r>y3RKXh$tWQP>>Dq+GSf=F`a`bBg(uz47)q(Wgq&f`Sh=c){QwTlgj5;|7eK-7x)u-&3;;^FeP;68I3`TX4YLBqVPhuX^-^b(xWhFNR;*fO5T^B=jd$=n(T)7R%>6tdeE*M&8n2GdPsODd9=lOfLf#C>+Yy;P)QOFOgr|RninQ{P2<^4icG?lj!YFytXZ=uvIR5uMrwr9x%I`UpfvD?efe@@fLzGnMwLP{}I8-hQ8o;)RjbB@D3Ngf>b1AN<z9Lc?4TP5}Az4MV7VUG7Y@)Q8kP(1tPGDez-i08|d+)&~>G#C=UAVr{f@Xu5VQdWdR(bM?0@DTME&T6hYDu%eID*RZQ-mx%lcK(2NQb|7w$<<B*;ef^OlS2;jj7b*OVK56v*)fb2TN`%NwWt8>Pni5gOJ>{h3i&Tno!yk8fK=@Q<5S!##-%<ukU%9+@`FAFUg$OA1DVy^)!lAxx(4Kyr6eumIj-(r7$>E?bScb0nYrui0kUs#&1B~%B{;LG5syI0Wxj0bXJXK2^NC%CJyA+k54O?#`||YjeoGG*cJZqbh>TAL9af<ZB1I+=QQP3s5T#KeOzsGQCn6e-dVPtZe?+-(ao$(>~Mfo%6T@dAd71|=zr<!FQO4BJN;<X4;^Bo1Q>6E<KgbIasWkdCli=0*I8e~&sI%;9O~uBJE%>CTN2@Cl0=DLoHHfrj0B#1l5+OBuCHXuM5UcwJKcGZDjz(}i04mPj!Jfb)Z+(m-i&77=)UCuF>~MS<Ute;!7U3Lr)$auT}_%W`Gu)VlGmEKaA<Spb3c7TEp^AATS0!OkFG>B?=wq2%;`N7=6(sY$=E5NkKGPHhu?f7UEc9n4|v<Y=4`OL_z(1%VoLZagNw+7M%@it!u7%gRyKObC9x9uCOTiFp#qJEVf2%YwaH`k;T_u?_m14_-i)<Zy7)4hkk7vthtKPN{V&RBclbgsckR(hGOb)LYCB|K!6fNDo|#(WHp@davjT5&v&G5gCT?O1LoxmAWCs;ECGwZ8)~F^J)>1Y<S<X!E(;(@uY{j#=sFnSmu@uJC=A)EQ3U*p!A}VB3s?e?_x(Kuwi|`(_lIKbCxvI|*6`hREZ57z6)E%?lQ7As!NVGZ-Xd{(a3Dl&sA;fvsZ(RuYB78I=822A{>LzQ6*~Qmu!gn<3<R_5*x`At(&18T`*mOs;bZ=k)7cnG&eSnyN24JuEURD6r@k>{*uUH{u8KPWWO}}vA$xN!fq+s7j>Dd)KJny`7s7wIk-A_FmHwusU6KLxwhY`kY(`^Pytc!`6jc%Qk@z!+VoVR68=|0R$+8UU3dyJ8FMOS%HXd(`|6@B-kdjc-wR?S}$acl;_XmnNB#ox%~?3NYBk`!hDu)1;Z@D9Fs%{RwAreN@mhJB9TiJ)2tLJu8xKG{=xrA!c|deRPEFGO98ll1AHcO(!Ufq6@wdVd0fD#_FROC|$b^*ZRTo|IZaTnLl3^&%H_G>LFm_{34Ow{1>lV`Hn3CU}3B?r~*dw(o>>qAXS4h+nVT6(<;Le6j-7{oVs!>TTaT+>~36`ci`>7s?rntSo!N*0$}DSv&jTs;f>aT*7{K1Pg?on<4V|MuVTZN3QYq2Io_($8jnusw@NhSsHbSH~?12;io4)FdMXnBoCKOlbahv7;=C4(#z>oA;C-3>z-B|C*>?rR`tl_`WdB6l(pwF)*K(5WYQ4Bz|Bkb)mG_`V0kV|%<nWp1ndD~26I4;QlqW@2&tN4zb9I&jby-pC-J)C)2I)DGj9@_Q5mz5YC~S`A8ANOY3l?XL;}~o3NKu228xJQEVdpJH5(G(g#)A%ctNr`Ii+(AlDDkGrcjHbj;)v8?4YH59ATK9u!00$m&$Sdg?eUcFqktcs2(etSKzv)>s3e;xYkG~#OZQM%u&;}L37@(94%-8gm*2W8&^Ob3*>tM?M&=qTgNdAsEVgB+Nwl2uN_Cx_$j!^;6n;x?y=-hdsHsS)2#t;dim{TXne6zyY#V?K68Ny{zC334|*e{wp8H<mrhuKY`<wN@p=_eT~!wPtPO%0&2&S-I^E;@h7blG?QNrTV&dWfyISb1;G-6*7l&M+$WO;5JFS;~E<=JgmkX@v{+rO-i)nh>H&B+n3AHuV@@v(i%JZ47k$em&&4j-NO=j4oIQ}wqz^jA`bKFf+X$Xf6d-nT@%s<O^TQ7mQ9jf1*KS=txsmnN9E+2OeK?sUvSfhnfZT~8`s?+;qqA%6lM69%T4b+ca2pwFkDRTZWkm}2>ee#Q%PY9Jg9kAM)j|X{=DI;8l3WqQ<r8+#9A&19Y?VXps!fYyZ9VIB^K=ltzr#tmMr+a%H#E5O;(f?0v5oqwr08ZFA3BUr9gSYx33Vuo6{9jv4bw(puVk#)*%%uoUl_x_=ec7itMV;Ec-x)TwKVrHBP)SZ+0V;{|K4`DVXa#tS=W2*yv+rSv%nB+18U;baG1`KDQn1j3owjgLTF7{mWpJ&jQU5*AYF#eeu@)7x{U}!GoNY846lVQQB&?OTXsOQ$=qU*+a`$XEijy7CCDS8rsJZK;rw11W-Eyi4zyr2e7+0v+lSy>?fYIS9uh5kO(ioHNEy>dvHq_8f(&i_;0#sA$>Y6C~bMrR|bFJWsCmAm;!V1v`J)6Vai+574mO<yGsv@i%4XsP<o6mgUoXBX5(-=??R$b)2XXb%XR73htX!uFmsFDaT-#ZjE8*+yXuH2^L5^^@w+VxelKBD<v8@aXXX({XjA}q6V>}bHyTCz$_Rwjbj9b{y!610j6u74V^@O01Hy<SW9_dn2Cng<H~7kgI1Z?iMt(6W$*>SYGt84$73kK`C%#IGVgWAH)_pAmTcVsinlHV)&de?F;%xw@JelM9|SDuy59l4h|4b?BSbSuz-F2$zOzXNpcVeCuv{^T>gzzxRYAamN_Eoa(Yhp!}_+k^ek&%_##yE$JX`rnbeMK3&@k$0Tb$tiF=XJpd|qX+l(=PH-@fM9obNKFe9)KnGmgA?Bz>Zb!TKmfZ*7)(MzF63-r+unDCD#|9j^ibQpFp$w>(aQ`agjF1jN2C50vm9JKZ`+93-$r#jBIoBqodtxl}>QggOSJbmJhi#N2W$jXFmmb4FyFYC(t?OG)yHO~V_PGk=B#N5a7h_g#Z^X<00_*phCIz$Ea~*<$wdgDeaM!fGL0O}-E>WeRB{kCDP}_%2GavRL0+j`phs!*ZYL7cH+(dDa%H$QY4qh|h3Opj|E@gf81DRqfmyaBMG|o+sb1i<15U805_O|M=Lq(i{a{#7>nRSVWTXZx|^*O1pZ@T`+-jku^$`}h43Za7rOn#RnGnSF_0g*IqZaZaX2e1g)^EnU4{E=;$_ULL&^#(5`n6&L#V+8-uEXcj`AbkJ%=Nv)3Ru<$48N2uxD2sXmGV|fA>MZYOQOmJMRZvQ}DC$*<*`ua!tlYct>_s*u9!!>>sAki7q92A>Kv&Xi>R3l+FZ>V2L>IcWQU`j-qddU}A^4&*R8Cfxjpz!h-?eo$61H3y)O%=|J(eT0`E6g_oI2e?u(h5tScnm#4D|~}uLX6dA>)V!DVIOoPgJE)y}UGK@V-XuTBd~^f{?dv!E2jZRA2s1IF5jF{G)Bdihz_z6btaFB7sZq4jay)<hDm+3C#$_m+rM~BOt()too@?U=*FoCXV&<C8_W9!mYNw#8KO(C~yX~KQ@P29<(_VebB^mo~mY94P#ajW6=8iUq~4zIPeOlUj_G4ckO9Un=rR~hopB_EDI2r8NFIJN<^a3BY*%A60u*cw`L@WP6*)q2{ix&d5)!{!=Y{OPf>LQut0tas(=jI)NRuQn1^*9PQ3GVkOYO$Fb1)FZs|ky)5dK89u7vN9c4v>l-XK)T&)((ZOcu|CIljXhJBtlot}e=v-VPFpdRPn3!*%R&`kgv>aT%`^EqtIVnEI<*Q-{&ygnq>r<)8}KC~xgTdZ`#R7GL-+fJ*q5T$5S6g>*6k&5z_U{s3Np?53rRoKzb1By*THmLe0ET^F$M~6@Irp<owDQmBRHPX3Df@dckW^Ob4VCo9(4~km)epa9koXwakEygNL8*f=G#ey4pqKksCnU-5yXjpnwZ+4<-%9C3nfD=Hc28`N-ol<GW=S`oOGyCNeBh~H8c14*&Jtm!~DA^wDKouNepCueBV+)Ld!)TBfLc28W-+h1lXkZyjTnBKE9KepgK^BeLp_fq+76u|Ph+!7$r7f|MSYN1NJ0llB46)BnRPkl8x#9onFwKABM_!ob%NS%nai$GoS}Aj4&zOP$r>Ukr$*2UhY?FG`ON^<c!O+q}<sLO4gp?OX7HrUXj)pf?^{5&%*;7%47-8UN^m?&|HuBT2*lJhZBl&3L7-`;^#y4V&!_e15N%r{d;cG@=p^ioa{2)QeBTFP@KV4QT9s$hjF>s0GRwV9YgJoSW829QKZEQgwPMqIxcY{Wx6QNQTp(`bc!vqe?e%b|@UmijM)`TxQfV9Q#SBymLSKut;e;P&TZqO_C8!K)FbXA*Sf`QzN&;ZQ*$3ZDgb2ZO=Y0xlclf|b8Qnf7R7k=g$X93IMQ1S0MG>?^jqRx>(>j*%)13fE4c;~A3cC-zlr<?7Ku+MaVUat674uWPuuybycAQK|Okk<B=LcCfOH!anAJ{CQ1Y=*@lynCS*&a^y$S#PzAB46@+5nM~N6ixs%ht`~>k^{^+o3l6}!x|E&FGif*+&Rr}+5A&m5<NaOO~k(7+8Ir7%6pX4EO6BQRD96cHk?^+rusCl(Fwt=Y-;C#UxyCMXS>f=UvN4ZQ+<yeht7p`&a!pQa2~?ttoPH;;di_D*!hv5ZGQghMVST%G{@pk8CG5;-{x`RN=p|D$)A*pk-f!qo>%ZFV}5+7F6H))q%u7}a~Tfj)%N2bSi*8-Z2ChM%Fncd%e<ji=iz7o_v9F#Qbm{#<34y+&7;_=x7a_5nBqKGdKKpqfmX=D^ihU#AN9px)7A01pcEBx8GN47OxS#KF1|Hy+Gp4rEDdj5D3O&dzkQQGi55nhRiHp8pBw$?Ocr&!#F^kS0+ll-IPC)vFaGNu@I`94ux!>D!n^}yrQldVzdBz512mD&i{Ut+@BNb~EQND{iR=bAi$}C&Y+@KC17?WH2)@kg2rBn_%%QyVQd?h8`h~p03&!t&y^QF%;aojkr@`>Z9{Kv(_O8|fF>u{r(hK<C2U*R})k?f9PIq>;1*AMJ^lok;0y5*!aevIBr}=<X%A|P%86I{&UUe57uZtM8$tl&A&p=x24R?8Qe4kbSV8<BF5y)Vj>p!&^v{k~KyX~IHmXm?=#rK?JS-{4e?-pBlV@=Gb2ar=mawI4<K2YDymh)u($D*71Kp1`~z^9aCwFWWy=utreFJUcw`kHP|;o|EN6$^U`MAP`Sra*Gzqs>gGNCdn2O0Z|3IT$JW!L!AR%b>pxS?DuI!lklh+|tOBR>XIjTf@qmt$P-M`5&JN>$1>VAQNM}bP!`bH9)fw`ZBMS6jVY<Cs^^$-+Oc3ZM{sn7Ccs-MPaYfunhFOUX=CoAAUO$#7vqHi*gPE$x{&ihYvmZ;Vl)w(itT8@Y>bcVofDWvv|#kfik~4FVN3!&7ATiWl9A%@nO0@52aYE5w6>TQvu5A%|<S_lguf2<V%BPafQ0RN?Rkdt|?&DTqd)SgeIkFID+9&llzZi7Hj{NIlDY*Z_t<AXO6j57&nqM?_m4H#vs{`2|fF^TsAHMDYND{)C>uqT}x`K>9b*5?`fbtWoD@g(FD9X^xAEpi1s5MRke5v1Js7TaF8to`M8F~?UZE!M~uUd#;7O}a@=cF@?g|Q07Zqb>*K!ynF6qu@4GyqlG~<xCe<wJJWQhu_@-Hb(N$l7T~1L;C<1GsFfx^Byv9>*!pRN6w-ykTq|<G+dGt)V<G$GOH>N{_Jk1sT|HsRsEF$?B(ve!HA86_(S5IEG4l7k)R*e^RmgbM@H0A`oH01LA9h&^Mg3#m#Bw}*r@zwBKv~~(O7iu$_=`J?0GDk|#Jv<Brw>PCK5+~dO$fzxZLVqPSiZd6wlxyl$?u;PFk*pjuml%&WPx0t=GMA<;(--z4rZ#(~@cvnSy+`AY{cHahZ2JWMV*6axJ(Y$Q#J?4coLo&~)(c<MS<W+ao9X4e4Mz_0xp&Bfr8Frej;IAO+?z@R4KxqML(+0VRw3venk`V)he+@cFOXwFCB=i~%h==57?7WP@|+ySP)+rFY(&E(;j&Iir}0z7Ro`slD7J<^qK(NBWf8XQ7DCXmhNc;@rd7Wn-jyj!SI!3n0%rO)NU^C8xNnb?*bYYyh0qT?xgmN<g&we7N?)SU1!%?NfPK}8XKA@@N*``1`b;r8N;g&C@U0#yr<FBuAJdm*hZ{1y1Gv6J7YS3Mc%B;3J^_j3QyRS?jPnGS)!9tinohPq>4r<Q3`!>1NbnB1u)FsxP1295n<Cs3u-g%b4Vc>lm=61nA(x|jxzJ6VE=2|~FVE@$2q@$ss`Qkz4FEN?!S%s81(mC0@L|Ei-9<DqPF!RWSv%}4bvp<^5WpHhgPS%Lw?2{Av8^Cmvt}%=KNV@-<n#EE<y9ZRfFh4^h8ctylR+S9eC$z@f6*_2TbZ-RK1<H90(rxfjyh3<avKT&ik(*iVFG2SG77?udDP3ZDk1V%9AqPGGS&tFlZbD5FU={K7aMb+L&cTuSn;)mBch{qSfpoBpL`Ror&V!5g||C#|Eimk|EnbKp7Hvb>ZAA4@X`$yM+Z|2q{AlzrTWB1a@n%SX!u22ZfNjVz%<aoCdhr<ZX=$@TC-$Bi@f{ZL9n#~8d(T)y^!c%sFD)8N<<sw;Z28Z<YRrn*Is}Iz5dD~C!LOZcLUEW$!xB>V8K3u0^i6&3VA7d`d{xiP;<{HX+h`bv&)`|gP@IzhOE3w!m)$%kD|l}Ox3UpwR=QWn0o`sR>I{*D+)MA<Ulw2ehP<Ys9d!d!FzS1CBh<M%bRu#<cb3Vwd$%Wdl)_9c*EAZlV&j~(ZDBDYfO)gYvAqMCJ&P51OJ9x_!F!cb>VbVds%q}EcYUl`-~<176W>(GfGg%=mf_P4L-5F?DEua%a1IXqxkI)1eOIg(TtT5B`S{@SbG+f2=cI0<Nxk}(;T2)LxqQxpql+a6}Dil1T|aO3ogGrj3`|TTm%3LxHK1jNM|xRaIPocC|o{{vl5_C$BCyi86Zk5(jsUEMG5%WKu;S2#ssx$%cwsvYjbu;ewFMzEt__~>#-fXmh-CL)6N=QL-S-K{<ffG!TMUWv+iaPg0Z_{KoT*=s$@%wJ;vnPhOv4$)?o&JiK}B}vuvuQxx}^alsfLM;R7W?*!?A8MEBDB|1yF#1VXb9PQ4-H5uR-Bs<$x0;v6!abk#dnE#zAPH4-Gk)xx661`u#ugIkrJE(e$V(dP3Dw47MiL)jt$pH}wD%sXqttqu`XVQW>h)abdBco1WaU&1njhPsqY3n@9s6(q<)P_?h+y0Xweb$)5eOvsZUFK$ZY41hc|2Fd~V+b=%EL>?k41IPxM+!;*e?q<9M0$%>tqY$KecO6&e(D+{<KM1J(Jtx*v&P#}0a}E)-&V^HC)l!+jgYaNyLV5-VC)dT98Ws&zlJJ+UXb?mLWQqm|gD*$XaOFdwB0AKd47j?hzCNMdqQs>kvMWA3B9%29!j7DnTH}D9Oo*FGPaWEz=My2d<`9d=fmKFXmGT_6xMXGIL!F0D8a%9!LljApBB17qgjBR6B6jq|6G`+#+P^C}J4uQjgB#wZbl5mt)*PmfFdGBA#hJPN@Spr#aOz7+sx_lMTm+$<4y0HR@YM9ARHB`>S@?(x+VUj9*g?aw{B|a|HEqi<-Wz-`?yuTrAX1=t&PB7mq|dYhourbewNTxUQu*fwLO>1U)E3xfI^d?ZLVgq+Fb7B#@jyif^niQ_K-<7UBL&F&tF9!Np~89v4!ooyA^Y);%g$Z&WTCI+B4T(}%O>Y1T)lp$xo?GxQBh{5C`|Tu-|JCJ5u>_FppAn;sbt%HBsnL%Fujtwz~}?+I*tQ_6kF>iT<px>u={G4%YdOfB`%93SY;8)Zq6I)N|Tv2m$c}ioATkY*q#HO;;&vd8WDL1iqJic?e-73j&Z^C=lpLO{dF!?jrssCXiET^*=!5Q|Ch=@<k>6TaY9!pdqA(+*&=2rNNGDB*pnpgj`w{F;>E9@$4u!a>JEwWLWKyX8}Y&*E3{>*ZPHzNUD62zqB33r4c9T&(y^Po_zH5(>7_;x5Ol)%zIfg$1>GR`2Dkn?stcOZl41js6|KrqiU-Z=!>6cy3DmG3ZKg9`8XD8F18Bf)$_p}>-_B0Ywf(srpGAxMP=wHcLm~MPcRc{w=5ryBlUgIb3(}j~4FjIf%~<obAxp8-|1P6y*E{)FNQ61tro^r}0H*^a9)e->TsT{0eSY_=S-esI21|7F0B&wGx==s0@aaj?#}f9solc`4PGw~|VxjwD2IMDt_d=ognVRqz<^Tudm5!oUpvyySZ3#xk)KCR*xd~wfx~y^48;4k-9ZuhFE9Q}!HncoKBm)iLXNnkE1-a(dGeI$<DGIC!`K<|S4OHl`{E#K6>bGhz)HYqsT1-g4o({^@Y5)n=_n1!zrEef_r}yr>V#KcI`{&rvvJw^BZc1wsC<{QrE^DuaiPv8T|9$3|oFl|}kkv5Z5NjWvss;fRBt(x>k9Bi1z=RZ7K-po~om3dApiooL0#+tuOFnf5&`r<x0?s#KmlvECh=_w}m=3>i_7gL-PZNdjJB&l!2LLX#E@FcAA#Da6k^7K@fbMW-$Y<AK#1!3!vm@4#k9<lo743Y47|b0v=pgI0!o2FHWhe0;t1gyyK`2G?ypY#%Oi;#e^)QzDYl#WZKZJg0Cn{xAi!WD*j$J$<^GEHtKdz5%c1PuA7HA~Cx)fYyk$EmZ5(jDGt>I{T(M2`MJ&EZX=;o#%!YMKjr0&$Mx~9m1+gE&YHy=gF0~ies=N$X}Mr@X{Lr@*?#~RfiDXp5u$9$LtqbIB%!<qxWsO~7@%g{F{EB8t>tw8uM5)BrO@BF_5SeQC9sVCeai`&fp`yL7#Z6nh$79xHB0X`TW!;UtBa&#6}E{@n;9-M_5p`;C+0a5l()Ym(v;P3H;&filM1^_FSaN>Jbc&RCQf1%vlRC#cF5{a13C)h+>NgAIgE-aS~F)teFNEL*QIHr-qfeUiz;{}2lcE&0pmClwY$UasKNI%~yx5?Fw3z0%lG4<s%uj=f*ZTaT~?~n$VBzJtWw|(z7ZGWrPPt=xYdO$vdX0Q=FfUu<ES($l~Byx2Vy6i2GI7Uhl6=aVU2M_FS&<SrQ2*25W;D|l;M5Vo}n-G<XN690q*~Tq)Sl1J^;xc|k@y-34t(y<DM>PwWkf*Ug;RgUt7Q27jX7m3V9mxwbB$c>PqIhmWR9h@>E>F!KnO_h8{rXj_#l6+!xYzFf)hK|sfGQIM?98NL*I4HKiu5FHL{<}<>#5^Di>dFQXfk00W37{mY~fsv;R$FKM-_uKD2#4wbYLs1d$UK6MPIhJ56d6?v`)>VWD+P)S8{2m(e2RWNDr``N3R|e|Hyrm@mh~13Ix%_OferAV2$nW7{$T5IelrKL$63SVR1<qEwzBa>LU5_=EyLF8c|xXM6!ik((tUQaA{3KStS#*SSCD+3kE?sf1F$?uslmDi6M@u1z1np3J9>pnUiJ!+Zr}59SJj;eUkWJvyd7Dx@Q<i4h^EC`a<tE!lz@6k@|csPBz^SUO4%tw6-@5O2;z!_!h61)TX!@sQ;iUtA!-XOqyXHjYC34?i9A1u9kb4ciAlJrwCeUIW$jZ_OZ6qknK+jMMK6ik$(VwlyMNzV*Wi`^E?55HZ`5}@a@QpiVJ^R=&QI<5>)y=2AOyLGNJ8InLY9?eALu7{VVN12Nh9r2ZJk^@Hir6cu;8GaSsn(1BENd6sGXoJ8;Q}&Pz~e(lvu-@%Em3CNuhT@~pf?0^wsV*0aDYNwPTf3(&Gu2Nnk^{Pg@#p;10fe2&k|&`&^0dN5bp-2h1s%Vt5ycxWXnmi*(C2Cs)(4KqTB8*l^{uY-Yh-&y&`Dbe*EzZi)_F5<l~2bLZ7%UvQA7xU7BlvGb{0v&f|Zu@!8Eg_4oHGa>1lDMm@*o$-S=)beWLGGZuStSsymz%Mc8yJHK$G}yPtOp|j;O7k)s|S8hABYgl4#E!09~XHYaVGX3c7s}K9MZ{Ktgd*`JnQBG*@@;c9Cq^HEWZt7TM=%xGr-$FU)62c=n`VP;YoxPev5+{gK1*#U!9C{+2Vx>XWZ{{0>!6lE~>6NLk(M*6b#54V;otAvh_?*eZQ8x$@HD5yNoT|-b8wo9r*3g@TdRQ#TuFB^P18ge%l%C;SX9i&GuLn=q+g0P1a@b(CI#Hgjn)yqN}A$dW$d>xF$uHco~vQWIwzerlH%>gGxFZc&J+2TLb)0XU=L4%*E%zL=VgV8VZAU&LbPsWv(oXp)D{PRXF{$-VVipBs@n}eUqGc4(>;^(o>9*$vM&g>!Z#SV$&E<iFr&<gi(|msPg&JB()E4#+x0<ZUotX`Y)Gz&F8nsB|EU-O-sQaqjtmkVs=^wKm;K~K+xgwF{~Qv2gK3v^l5zb{p7GZh_IHlP2;k{&V>Zfz;`4_-L)$ONZ0ESP&S990@%7d-_fHRVi$pV%V6(s+vQfd3jrOpfXnwFgPXo}I?|JB)&`9+4Y<w{wIKO5rjweS-@QRcJ%F#ng=Or7w}Tc#Tk@P2F-+&_yG6UQSf~EY<z^(XZUDp-3aJUEN!nykJgxE8`sFPPhM@fBU=_Svc4Y_uH9K$aZE(go3cbZ!b#H6bjm4KQA5q~`B=qQ6CxwBz5)hyL#g=XOOBHq<wNHI|3gzIs__w3b)uLMT@JFGS=yR3Dpo(M*Nw(<iRUA3tb7~K^1$}yNvE9yWO4+f&{iH^=>s4yc4d{V@UM)GLQ5B!G;<xr>^C%aIwhOF`1J5wtu%UJ%{Q&HpRSl)YDSVCL#>WJMoV0%_Tp1%MebcKio%&T=J?;*k@OR+g+^z2bm4pHwu1JPk-<VHu)CT+N!CsmeLKX5rl&g3oc|c<1BnjNDRXvj?<zd^Bu69S<gB{!s@x$kG&SJxSEbSJ0uq-=fc5VerWy_wEZ8<`0DKBp?W8kHL@6*D;L#6J|NA!n*b0)FM<X4DN#lEi(AVJD|+5L{u*<;`uv7$V!udoLGCNVo0+86aoqn+!lf_WW~nAE+)iA*#kxX{wz<10KGf|`=7qFkwBR9G13s{{;=o)f1X!gi77Oq~7iSI{or2_CB8xV}nhqz}XBf@~P@I1;heq`SJ%rin|;c{C@>=i`)=#2cZqu(Bl-lZI(T&DkK=D(IK3vr4w@iQ4fwZh0!cYBytYwTo05P`eR<O#>!&HB7(r3PEZ;>KN5SfCb7xq9&kNp|!Tc8Rr+!KK0dbx2LbCiKw`PvRLP9Hky`lrn8*vn<KamF7q{0=T;UYVQ9hx=i&NM9$g?alsIvf2D!p9X)r=wDL&G*?S}{u5}R(Tl2@Z)PF;>r%nOUPqC>I$(cejE)NPRPszT(9LepaACf}5u2Ilqx?LQ~<IH+qokX>)`ysK#8nV8O1I5WnjE4J^SnPG#Me5JaB@V@=}j4t_@_?<F<^-&RbRS3f<hq{VlE@f!+xuozv#)Aoy0y;gc?baN_6P#%8ef{Dzz<5~YVDA1_B1Z+<YY;wf*(m8a2)3+)m|cY<ceUa$P)W~qKET61;Cjy+K_lsfxW6`T_JgD@m5$bnvXvUncw9NT=LaI%K`FF-RFW?~{g%;K*7HE-$<5$b0f--T8{`S9j@nMWihVud+6Vzq6&L{U6J$lt&)P8s2<eUa6YJk9Cju(bsc*juA@#{Z`WvP0Tl4}7c(bueQMsX5i%p-8vSE#UYT4FpL6oG$fs<q~Q5M~TUCkZO782Ngj%XQx>LV}vqz{RKkNq|VC^w;-I;|nxx!rlPbe=z}VN6gxQ7F1lz}%_ah*Ax8A>gQ&)&IDjVxn7+@%2>PlRP_6+W3}=AK)2N0H(c<=N8;)O^o9Yc+fl{KK)E136B;kJlm-0j>xq|#V5K*q7Ok>gS4zg+h9~-vXE~bTb+zq?>uxU6l>0!Swr2En~;)qhE64hT`_Z?!gTF7lyN_w0xBLz!0S9EK;2Dl!^Uq?OF@n(h_e%u<uwOMAy#<~!l)#|fho!2{a_`B!1`&0*yEnpUeskn1VdoJR@F5#hu8)&2IjjOj)!3V1fyiO$r5->K8?&E@2{D%5>V|3HW&eKL$zD!5L$F)_d^&DG>8T4y|*M%%%<ejY}C926OpPusHG5hRmXUjW6L3F2eQiV8xWN@DwCM9zUA-6)(f<MyK|4WA|6^tiV}TAU|GXzMIODVn$P}1NxL({&OyM+i~@A&_x##4Ip=8z{7cxYNq%<7hK<GHeaHpSR$YQE3P>W%8V1AKj54`swBtp2;VfCGC>$yuwot$(%tmF$b9fw;vMdsu5vN%K8Iav;3#4#F=Xi10>cybMs~avQ)x9OMw3DU>H1>Hfz6KwZQ6Hlcasu6}qL?vEJi;w>j71&--ltG*xZmDRtsFzZwvGET#I9A&;~cn;rrHjBlub;B=1Q^~AXOODe;7>PXa;B?wUzKg9w&a=`VWcCfxz*>nRKbT`~R@qmU_=8do#Si+Wjmd{h(<)v4u+qFz7!$AloHHdPd#C{SwT#BFpMF$aN8pc{qb_7t$`jOb44J1_!I78Ix{R2(S6=Y}LU|TVRzsS;M&_=YsemR9Lh5+Y~#)3~30+`!z$2Vu;*IQo?ywbajWDr%8$`2)F35w!6-BghhII%^YL&!Mg|h`6w@T#LC!MNuT~rvM2|O@+h;w0)td<s4*MN13M*g=dwP))kRvbfM{9EBVi<(M)WR0rQ$`Cza@S$R;Y$RqzifVi;MGj>k(JqGyxqAzGTMoJS`m3g(C8q#=8V?$qk742w07m%=;156(ws_^n6t1ZTM3JkatSrd%cwxHyqiE%HXUM?^AY6l93PD?{;s^7-URC_(--x;<{d?Kfz615#O#O@q?pbVxwY3$VJZ&a+U=hT9oyW{O8^QoQgnmIUzerD&Erhvcrp9Cu|n)z~8MBW<VBxA}J%`Yoyh`oW@*p26pzV-&Vh=4(R%frn*I!#i=R=^`k!6&0c($El{wTx`bqFD>kUij)L&(xkLpSj2tEEVC>ZCg=>_^McKa4U+Vc>x7koa6w`6qv%7^;CbgG~_wz(gc9TG`a`_r)tycN+e6pf-Iude|a-fa7?ViG8%ym5ZYDY!(l%>+t-cJ4D4G1rrP6Wy(3LHq7iUM*EI==|gY<u960utYeVL#D3zD#8UUXYS{6;NTV5LX;~T}Hx|C-w!p)T+Xu$2w1LoYVNNLBdAn-hw;V0cwm$7b5yKH>17a|C`-Ueyu(}ALKR=2*&a%8P#tXszv;6C4ybCQ1io8SF$_1e?OM3j%}l{{d7%I840loL3&7y_A&QbuK9x?4`Cb28;^Pbit=iYsaD648&-`Qxg*u7jOKC_(Wf>z2vW?Z+JW1S`EM#z*)^D7Ot<Xd`!_rfxL)Qi`^a)<+0cax?a9EcS=`)MNQgjN%iJ7gcxHe!)*e~Oz`~4n41Y-t!C88u>X$&YxNtFOTloCp<&uo7f0S{mIE5g{N3_M4Q7Ehc57FB0e9KCu*fe@!nRkutZy5G;)C1CKX9!z^#Sy#hcmuAG%*&<Fc~$Hdj)FFXy$O+1kuP#omWWfJbg93#$KbIQRbDrwnH42)!+8BUDB|jc^GlBdPKw_dhTnfTrQv-W>|*h#eD?OAS&#F6N{z1Tm)yhzFDDCXAhrMXPRbT3Jn*Ym*mv#gYlgQbiLO)Aqd(hrv?-}Jj!#-T)}cd$2jLxEdA^ThsuRr<B~N53>iaU1Dz}nWY(K4MEd8JWS#plqg{~B1wG<nXCHoqIg>|Wiaug01awoeFhFprJ#7zDbv*i)Tk2UFbMYW#E#U}Y9in|<4<F5vZVkPM>83ZG!&UatMi)PBd9%6$5qi5hZnN4`&!Jl1ZAF}0Fds0&|MpvNil}-%%$dEh^zI~u%y1~Vy0hoC4ID<m&Q-<OzGM66(Dw4$3Kg~t~X6~eYS)fbasxllSd{*k64;ld*682)kC8&A%G4iefXe`?WS7mW&{%T5LMqxXLFZS1uE2824z9)o6B%nBue^A<}3pJ0tZpygetxSh`H!Bc#Vpxenvma7z^-lxPw?ybtJLH1-*I-)|J8iJsgg;sR@C49R65TP2X`!esrqHq6MMJNCnZ8<#<%kzq=YwKq(+C>ZYwZMBsaEPR1?c&M2L7`B9^LEMZ|q-fsgN2B`pM7Nm`5n72mAgkp}5sI_s#1(EJAi_v}e)Oj^M@JwnH*BzXPN$dM9ztFi5(ly#cDVIF&L&K8s~1bK>U35=M2N5eu`~4}c)nNn<=qJfc^;QF@z^pzMY?1|h--0Cj9*p34Oi(JHj*6=~t$&L!b$P(rCB`@>*TYa%WXzOU@`O{f5QWI{#^jOk4y`wM7iWa`R!-p+xqcj&fp(4ggwbCe1r){(XQ8+12BknE~Wg{|8ROr*zAj*hlhpAW?*ro_%7Z^gYOv=c=ZaSqN<5Ts9WOy7@))pkVB&ngNY0_}EC*3Lw-Bm<XW>WwK)&0cq7$au&G$MME3l@tN6C~!hhr~z$xmBuoOoJTa^l?f@W3$9+ZjC?$z&&6aH1S>Ld;C&$%%i|G2E4gztkRw?jn@;G7Qy>n;dpKF2-qm%AnuX1Ut%I15Ec&x?2Y1)e1t5<74hih?)g3gu_MFypcdvGlYd*Uh2T^%v{76DtYy|&Nco&uEONt@*Vd0cRQmhlq=&^e6U``&X9-YgqEURf7m@DE=DqK;TJ39T)bVArO7SZ_>7$OW-E0jZ5=!qpEnFrtAP%1WHz0KwdJ3iHWzp-osikFjpXGPo+V@;tFL3>F67yrQgKBsW`C-h0H^9P6uSg6#W(^1*($;8m=;ntS|(gPB{1C=S3hxDJYgZ2GG*Vm0G1j(+M{Z05K;S(F+Op)NAeiGw706!&CWeJA^XoT^9F#XiH7?~rKC#CI&6$x_>_t&R0K5r!&V@WCGh74$G=t~X9lUB~#Qd8qAp*n0+=zQOG2F?{Pv&Ux)B6KJ@rVXk;iKoJ08=$M(&oB0}1x8R7VAe8W7wiQv2}nXNa?2TSir(u_>qJsTWNbutX1GULcy4ilTR!3fMe)t7RT&<Y(o&)&=^>=TG=^Nuc?{Dny_)6qp#@~6;i{2rmXMhsrt7t8TH;wzHNTf*Y^XZ=4>_m5UjXN@Wg3xRF<aJ5FNZJU^U|B}=4j;M2@<E`#YTGmwG!&m2{yo>%zDY-Et?=nEpmb&i(HQ^btN~K$B$4qAjP>VrC2;uEAmA(^aDw!vDP~Hb*y)OG0Ap6Lt>xuP6KTwE?B<wI1NG9!a`)F@I>Qa<R?z*sOO&9V^;hEo=Dgzn~O^ulELsM5F=WWSOx$FrCNG$cZLQc@;2L&tqLS#v)!H22G#JN*H%&+bsSQK3AlYVSQyx%wHCtlxot<61jNA68$z3mJ%o5jpYrm-VrzhGB{WDtx}RN^^+seW)W<FAtwy!4+sHhSCXYgv=GlRnPYwd)L^)0@V}?YvTW0)OLK|OX+&({`6@J{W0m<wd<-O-`SxujT5rN60?S)<=e!?T#5kIpyP{Oe_&!BP@@67R^nq5|Y`pjF+%XgX-Uk861^(Si#B1luW>?p;i)m%)iF##J9nOK5GJPi{n8tf0BT`|Uk3%XWjD_RxwX*V6QmQpaB2Jte;eFx0|H+~IC3Cejl9GMSq{1uO3*_bxc&mS*)p!4Xmp-b-HYQSEe=q#8oeNW$3V`aRbH3-PdID7xuf@>qy?E7`((dhn{N|}`yLOO8t?<qx^0P*gzDv=sFOq3$a46Dvf)p*^(*N7AqFvLC&B9Xq(H*_?z=<Rp9hg1TlWbPvi#Hd)fBZpWlA4+FNqeH&tR@ZJ{4+Y5aBnazEZ4Lin#cn5<ovh1klCF>{?RY$?3Sh2pV?)>O?0J)x#=0&u%sxmVs1MCbU1C$<(hm8VO|OO%X?R$o=mlYiC5E%~9AXbQblO+bQN}IcCcV0aNASuDEMZ(RVq6sSa)4q44CPbkK|Q!uhFS}{GJcn+%H080Y^3XDp4ivu@4+fLk|}(tSUj^vbrkFF@|*)`KT@2eb8f=VZx<Vl!b%Fd#r=g|4X(DXl;-xhjD0vkuOz<mNWnCwED|NmU|al9%hhHtcM2uj$8Xxy<q?BItH9rJKebl_kdfgwQX2rQbAE8gwryt4NU4wZCgd)_T^WP#vYqcN4%McW*9v*7N_qihizO?Nq^4}VG|M7blb${eaIVIdi%?_UQN<n=fo{^#q%Q8VVQ-NX1s&EiZ0nu@tRf~mAV8=gXn#w+q@qkYjm!Z0xg;MI^m&Ywb)}vbK>s64smI`a5CQhrD^+$9harVET{hkF@aLF!fyy|k4^7g=)g_oSu3aZ0U_Rp8O_xUcj20$D8Z#q5376hHyrTOH^(~D^UMWPKwU?mui+xDTp5$F7S~S($hm|bqT5rm>S|~PsD<n!h%MH}@)s;K<o0O6ytJeqeCQde7#658k4iK&NXt4uX@Dt#{oM4t?G7Me}@K~65e-OkA_m979h6kXswQER1thmcGo!vLf2XuOE&$HlNNlb#?WU3vg(C@7kTZ9jB!?+@$Quj`#q)xpi9NIOaP{43bBkxj6G~1G8b-eV-42W&Hc#68Z#0L`HyJOxQkD(^5gFNzl*}4>=sx7DC)J&Rs3~fZu9!M{>i6Q5xH}YBps-$wRBQADFwmw-Y$v`KJd{9KTtQ|y}^l;4bd_~>`Em|LnoZX$|r8C<gK1~yZ8H$s|*VM~pJCwu5OV3twCr>S<+j$+v5R>`bMps9F`5u^oz{f9TE7DH<4s|U(FPcmeRYLA{kQz&difBxRx^GRYJvx~1k1EPjoSp!%sX1jl%-_15wJPrVwYJn_4o5q!#&oZM;_Q@_n%fe^uZgLu(9+DN=RqTMVQZ+)r3QEY)B2|%%w(qxton9GceG51c4k>7nV63goq$5~OyvfC`u51qzyIFH>F8FGLnzF>e2ow>+f>VNTl&mNc@8JKhhp^hz>XZlrh)0PBx>N6AvU!fYbgeG^xj9;hl<OCh9II*XTQkbsS}u8E;$*W6xJJ)TTp2VIo5iGqCOY9q<*df8avw_Mp)aq_6keDGF{r@o6mVZeYy~Bz_&pOa5_^0tor_OPT_;riiIq?BSBaQgEiezshEg;wt8%ZTQ&0gCLuIYSnbiXK$<EKI~`8D_#90PS;rE3ZST*v(SzeP%QADVSfHaMgb-+G9g1ege~=b&g}f+s9*uvY^uE70BAUpFl{u_!jycHH1;wNapq$|UyFhd!a`@A0Z@8h+Kj4CNUAO+Z)`X9w_3<ZV_)}gHTT61oC;$*>9O<m|9c1aJIQdwCyG>5{<0~ba;1VYq&G_WjHwh?7UWWSp$_2g55%CCOo6PEso`5D8kELky!<+$~89QAiNlgOoI;>UpUP6KMJNiuP-yE57=bO$riSS?-0uH)*P-uC@c;EUIdV)PS7*8NK;0JT-c=&!?soiP%S@WdJ$iM=#jNVnN-%Bw|>h-wd`g^ZEUPaM>&roB<GUrT$G+sUi67A|0;VruB?-6IwaaI#Euf@cZl8a)my2DM4l+?cvmf%AZIkOlzi#82<XF{Zi-afs;VnEdUL|pDss<^x^$07!-RvYI(G(ZZHk4FyAv-hVFj-#09=s?M&6#edH!uhNJNA?__W<nu*jkUrT;%B12^@EO_FlWnRF7G|}I7US((tVGrm{w_uAhb;&@As}ds-X!_`pnNPGbpD%*9U62_8qXL&|JOq<O&<FT%LmZ0XV*O6t&OCE55e~@9PX02@;;W%%l;Pw0IUL^m><Uw917h{#=*aFE6(wKmEIv3lX4(YIt&$C(c}dm-4{?as+>vG`ebGuIUc?>i8*0fTnL7wC0m2*Ri$?owm{70c1&*43}ZM&rM!j)Lt-if7J$RY5<1U6^j*fc4LB8R~*=@ywkt`%~2sGWxpAFbzR$POL=zs`#XG|_RWmilc)4K23!ufqN9*8AK{P^lnGeAx{lvO(Q26*G#JLs3DDUb5O>?`0_*kBwZL*jKfKN$AR~|*mG1%Hf|?UY9=GEwi6&T5)ZD9k$>r{3e8#IX=#0oGlERw&AUa_)IYA!axKf-CWEzqdB)n4NVyN?k;6jCDs7A)Xm@k)Z8fX${1Sci`P3E_Fm}qpf9@i^le`IeXi!qCcHk~irc}J;Ykr*!~)o~w1%>KAD0C&G}d;(yxdmVizdn}O^5uslul3g==^hUyb(|B9Y4u`zt85*uKe@n$_hXGBhB<@Cy-I=2tZ>(KE!XY3`Tg3SsT$0;&cZ`-UR_6XW!TO5ipxUpF5cdY2yk-GDdgBSZ4`e(c!YQ4e8lhzu!F(JC^q#kR6?6fNo@>5i!2$SQ<7Qg!x4As%10^_<XLK=w7*57P(P#@^nQnuto2JU|{Ee7cXNmZ71XzzUlJp1Q@d|V-!eG@N{kQ;_3gnR5cG?4m9OC?Er`;N`OJP<(h@s?C2+mo(=}fk-+qOT-2te_6X3ZCz&Fp4i3Au5VtMgDv)Mp0I7D?rdBng%JxoQa#N^lG$=aIEozH;hgg*Q>vO(+;bBHa_IyXSc!h1gceu`hv94-8!nF>E@{{5mcKObrbEMnu;9KrJwIW9TbnuCs*v^Xb9NdQPTkv0kL1K@9gZwu9YFOc`~t)1iL2MNk@___DY=MgefN&LNE73!ld^FgFS>q07+{m~rwwE^058!IcC=ley$7;xQZeJkmp1Zv>8OR!;V@4Bl*&*_#uew1_N;yt+&Xe>;&#_~cOv=nLUaEH()(lN}1jrJxTC=@6!m3%eLo7NfN-(&t>9{UNdWlA55<7QIjJN&AyK>{&xj$`NL5SuJ{09Lk}AZyzqkVzQVWRhHBOavD;hUO=FX+o_n)mP>hEnDbvZJL)g9Tz+h?0f#5peuCWJ3HQ~ApEfMWDSpv{E}MmY{N0fjpn1f*)+8WAO(uA9`pGbZ5ik_+)fb!mUo0LlmXhtrB)UQX5?e8KZ8BCS{u8St2_+0;Um$?ZLV8D@sqXDPfQ*Q-tg+j$Qr%DzRpjJdU$iEX@eGN(_Fo~ND$@iH<Var_xi4gWg2hq_g+yesHuawI9-SYeY3g6nBH98BJ((7FtD*35LGE!;B9c5H*BRHv$=49lqe_Zvfkbx<mr#~t!7_vfJ_c``g}^T!@el~?j0=M~8C6ULef}trAX{*m6HHqsUF@MvE7pEd$_iL{y^`P^54tRmsX>mR%dff4)Xfh{idYXsDU)BM0iw(T!o4;EK49t?J5!{oy4EY~7}U&Yv~Ud7B4u6A;;cm!?&gk$5FpA=DGTyoy6Np)uc>{2-bSC6g)kn(_DP6tGyZQ1zuNTo1oU`L1QHJPeUjpxNgJN>+BOL#FEtY-z@ao^mlTsjG?DlSTnqWJN&6BHNN}33Vps&pPf><x50T^^1J?`YXE^sQew|6ilIP<#_~a*Uh(l#RA;<xhU1gITQt@oBFtmYkZ*-uDi?I&fF~%EiSeJ}3z3|BrcXbVbDsY5@N}k6AZ-caC+hs=uuX`1rYM-?V0V^ACajC3e_yp=3uAD{&RNgy9UZOH9*=9m|RufcjihDn=^0Nocef~rnyDSsGyv`nc_;4bMm1d+=zZ9JD`WR7WT|$}|Cr5(Nhe9A)**vsCE5ho%9(g@iZZ2mM@a?Xj5?(#kyLyDkx0jYmp`jwn1M=NdD_BpgX5tSRB+--YBYNVqauZ)tZLGu{|6aw4E56h~ZJ6QU=$o=4W7;<e{0}HlsD29J`h1?jFVYO>vl%)tOT1+UGisxoLbS`7$VNZZxCH_G7vobeK;%hbSj_LX(!8`)dUV4;T}eh=*|V`1*rw+VmD1!W78ZrIq`LAHX3E+;EE5)itkm4rbEZJ(4np0*p7WLAl7vonq2f7%X}k#dPP#p07*c+Pks*ME{~UDCltkbLL5_1i0KpgKzbyW9AD)=zG7A3JI2ZBwKVeBvjQ`n~a+!^t{8LJ8hz?-u1kehWEG9eC0|C-Kc<)&xW<y!q2Bv~*Gh_R#`oGA)2-@}@qy2Y@A2cZco#M%V&q=RruXVcEPSaEnD7X{f<&jYEIKGH!=`jiNX^%~SZFOr@Xp#pn0)y#nbi!FNbj?ry*F(WeiyEQO$k2G2y6z^dK|!dx%oJeo#E(vv4u47vdvcx)LlIiK6J0^V)P?>sX1cLB!a`0k!Ub-k69By?)tWQd^qq3D{a}ObCa?_ZmVrUuB8DW(XCus;sWCTL)2V!bu7?Oaug0GU9NK8ALeeYpkzO_(EgCyhFeLgfUX1}5()Uv8Nt>2jGaobPZi58gm#iy9n+{@EPU>Jt_|`bs6Y;N0kRE)SF!9?HpQ}V%Lb)?5x5uNH08JIswv13rRz9<Ez&u=8kSbG2hy{)YR{o)q)V~gqYtS^llxO9I?4?x6#tnht%iIqsG0_wfEJu0}P7BT<;xpjd*XDz)R)IM|dr3XKivrEI%IO-LWR>c~P+TO_&w#j#*jBOZIX_cSysf8zAvPlE;=#KVkAI-RCe2Xxi`Ka|zbJkgOyBF9i%g86##rARg6uYQCA<N}xSq!nu+TYk{gn4ct9IvD`f=<O>}2_br^M6@+#xFCqJ1X=#47oxIXK4>*AN-Lr^cYqla*(eV7PG6b|2T~rD=+YZjIaMdGNmF%6WJ8GugLt^tm$IKPvbFmJg#QzL4=BC+$k)gMV;fc&^c30^@s}`h;KWw!xGIjoDADfE<3+(zKX3?toSwmc=Q!KY$hiAtE#oJDWn`E-8Ak(~?mUL^=V*(Y3sb;DXHuQ(r#_i~y>{hG>3zci)#)0jSIfB-=|F33WB5)#1wCSY_^*;$ps_l3x;!fMTpTVU7%eN?5NvYY?fE=ATA^a9u!=bX#6(gk<%vjYSv>CXYeFNKtt~qXXFxdNfqq@~j@(+!v-6S^|B)pc!dAeFPiACg_4i;G2bAD6toVImsax0ivI50U$8#OsE&dLD9cS_8A74Y#(ZLO_Og8AXwpFXizKC7Z%wmKSr9)kdE=!ia3u5Kp>o>3?-XF<(J~Py5a@(SiiAmn8!4EgBpZl_i!2hNUG}q4nJTuJnXo_vRfbdSMuU;;Dk>Ai5ZnR70HBVMVoXZID_Xd>QcZ4;5(;!H#Zi@Y22~B<Cr{F)UQx^ZE=uDGIZK3vNN!w?gmfqPNeZH889Y--i#WtZNBmY@_3Wy``01+(H7N*MkEQs3<5gm_~*=LD=Xgo=5^_jMuNqm&x7UyNrQEpA}s=FCt3@x<$y+KUTFppLvbmZwe`(H!NMbZ{87OfZQk*RZRVXrHRh7w4fjf$u}f8I{IwWHuaIbOiLlUGnZwkhuH1GFhx6nWtajHQMdP<V)o+0pgnv)em4QB!wCEj>v7?q6M~it^j*jKwieQ^RV6GH;mH@`a!|et#C0Imns$GBDA^@TU(hc+!SOcY1ts@Im<pv$#w}#+OEKl2Op_6Cd(|ptz0ZnXwY9M3DMf4zLF|>fyo~YEpv`t^bMYdf#|Af>;?~&x1P=RSOs5XF_LQ<<ZBK!`He;J_}WijF#gYMEvQ{NdC(U@a|e`Xvpa{4QlC;fhsGEI%YfZ2!L%AJfb$RriRWzjs~Gndm2c-eV)=GA%I2&S7U^CU7%l8K2%!d;j{2#kTlr_!0q1xhf2M{x@jv4__0|F)JqpDbnKX)9-bHu(5P?;`F?&94vam&e=^?q<_kbuTcnsv#A-2RQbc;TL#L5}DMol?xQe)o=BY-K-kw3G(%9wF(WKS324CHi@rFvez@Bq%veNKVu2`umD@Eb3stO<{w5B12APMcPrHQ0uO_ayF^`e9A>op1CK?EX<G`m4zI0izpz9N18avTTHugm@MpT-9(EaLs&D@O(XKRhwu??f*y`y_r1s6iD_qB~Q{6<EjZ9g*@`l8LG-#qXShqYPUE`)Puh;M%d?clkgG#O|tEffgT2e$~!e7S?E_DIzPSJZb=LYexz@F<T875%~iR2qH7QI(e%UWmgom%e9gerClXw#fApVZSb7fi#$VMfK;_@Jc8g2dj_A0Ely%dfTi8Q?wntcT(}08Mx$1s+pLk7B97ONLmWTpu)wlJlYRYgTkAm%0X|ZAc$kTOOAcA-MaXy}~-~Wk-`cxnkj&K*pBjj6d$$Y$Bc#YbXW;ks^JNUnC~iNE<ak)Qgll3Y(6Y)AVU()=8D*DCdgRC*Fg*iCE}_msZ}8l^nBRp{Pwxj|r_;O5Y^i7K!5M92H#S^LmNMx0T}qjcBMar#<j3m=^=fv)!y?EO7Q+qy{$_>^(3>urOiZjetb(JH~=XR|5C<6Zdf`Qyv!C2p=nc3NAHG&*1H);QY!U#2n$f)>~VM?W^Cj+5fi(Y0n35LZC0b)NtgX3}mxs-Ylm;rR+(S_LPql(J@eXDydMc>#ldGC#<>@-K*>g9p1U(kauV{1!?4BVM*doX5)bM9dX0Oz=w=Fy)NurPu2pR7NHGj{CpV>K>`H;k@N^r@~%YT?16TL^BpolHj?xgsBZr)a3)Fs8ZN!nSQ*FlWOp(!%8m}Li!Squ{W{DhQoWDk_Zr6UDBr~MHf`l^lcsSd6bbp{ANC!vWvi(+0xE0#5s3lP#8=o7zfhJ>S_^vPLi*$|Gjvr3c+3(ZirZL$1WW*GbplKg$(hN57otAN0}L4)h9m$e7<dCbg0Qfw!D~~||GA5(iY=b-!CX7H&44ZcSMw0EvI!H|i@bRH2h;q0gW|9zVFx2uUhaCwP@aC=U>>or=w3~3l6Xmx1c|e2sveo4X<su*;=jfg9Koiz*074^<i0_7a>AT5jHoJm{MfCOYjk<xl!(Y_4ra`;96Ar>jI=}O19n^$*G%M17P8C<99_=Xaye0(3j+Wf{t%*J^v)e|hEcYi(erDAre?PdW?C7h1V=a<IiLsbq?#CVR^#`jw`3v+6m+*|z<EQL+EDxG{T;v8{tg<VKIUBuE$(O-4!vDBg>OF4aMJr^ENhth;VkeRgNYQ+kPha&t<66`?b~o+nOe%Ri=`=!Zhvbh7)k?6odubO>N+BO(6%Rj9Fm~>meIL3AU?DD4#wAO@Z75hJ8ViqUUA;OxD$-oq(x4IXf{3~+{YBaaKVXK^?SY|i)kO9N6j>!(zzzY&l4d<y`;J()4xQmRpG6#$k(i(k-?gZ-@Fay9F~$;F}f4HYCZ6<m^y7PSJZswd34H+dXHHu8fsYb3bDk$J3q(qS1|zf$;X?^zS^lk-oIw01thG;X+0mG72jh`b?sI@dQ=kojK9ES_6(oOkNc|h>y!t?#xP-dcSwyQ61-sPF;2s-0+stzg%`QA3z)!NcgCH_xzv(K%|Emh1gX|KN(AtsitFlB>5A;?CiyXQ#rlD9S_O;Z?CQr$@OU{OK&BiUaV|)+a>CKyNz}Z!Kv^d9B6H8mMBLeXT;d8gSQ;kN{a?(-g1t2*UY_}oHa_sWJIVEXh)B*lT}i=saX6E+7*pH1S@OrEyWfBk;zcr))d#;%KM%_`*6jog;g!9}pwB3&bAAz?^y>!5{(Ci=PMwPl(;3U#D~R#EtCNv2HdAjM_;|MPESsqQi3kV@)`)n%<h=md)yXuXFSY^27omu>FoWSgpR64$m^6~(-Xv1DVVbF&U;uJqVyrC`C`mHl$?fBn%M0U-TPzcSRd~L^FmntDMQBP97Nksbp>;`nJOZrJaopl$w>YkdD$Mn7ry(%|WH)-Q1kbpVLBxZq0xS@C6(ZRw!KAm?G9?~BXlP-sx8TaU3ZUZDPgQ>ih!1B~<yu#x7WaD*sP6-_tE$QZ-40B+qMZXTIMVNOjzlcKLpof1mPX0}xQLS~$iC{#P`c|9c=z>g3Emy{jaD+GA9tayCW_IibP$FN7PG#M#`3z{!AQQBQydU3M>~?}k4Y<8K;Y=l`dBGx@$TM+*;?93OUxW>$z$!jJ8RxPyduc8blOoYpWdmL|6K5^W63`Z#Yi|q<Kgbrw#cAKIlk_e@l6nnoruX-9R|EjLckxuYM!RJ&Mm+W$HEwaRsxvxI6>vlc|kpMmYfx+9vLvFyd-(-Kpu)JDP)?pn>B7@+3kd@&&mWJKhvjUa84RKww<<>b4^ea0;+?p)j@EyQ5n8V!0-0ub-6+{EFA2-IWD<nf_l(P4eIh2V0sDCYO=%qkSs8#$95`2Kr3YU&KDonwwH?&#Xs|+0h^Gz824gRRe{gbz^Fa4_pa^$YzJrvY<eNvgPDTcqOSH%^2-Ro0h*HKK!P3eHkQnH&TLdw@o@AM?Dw|l4A5G3=zo#}tO;Qq?QWB2X>dqF)Jz{Ew0Yi1gxiP7k7&Rd8gR_EztV&i9QMME9U?d>$NYUo$-InZgqfemEKB$^s}y7Yj}w^4j>qdpLyM`4_v3X>RW}{Tum42`TS26EjiIx~KLBO2<%=D$l2H0AQ;K|P%0x%e%jH=j=k<R(wBbV|3=h#<d^hrwt0h^H{Gdya_^GoP>+t}2k@@W766vyY9t~pq0EQ3C$J!%#ovsnK;1PQq#*I!jKC72%sc4_0gy|;}0j5Zgfe!)y%0S1MC+<ghi0U=>^Bq?AbN##@Pdt45@#YH|_zczhk-bo?A5j`d>v}`aI;8`lXe0urvsMgi9vX}QkIv#og24rzx<Dm3<KsDPNdmz7<)~QbLX;3_Pb<wAha}tTCZ|Bzw-$_b-1IpWac?<oGgl&$%@L+&GahVTT!P^q(I@6-Pbf(}&&9ZBkz#O`@dsXQQW)OjJGbgPWFz=m$wG`(gM;yaP6QCJgb2A66JU==`?^6hMh`L@TTSB8E^tTAf7s|3GQ2)yQ-K;RsAp=1r{MnxbArV+yELpPmUE->wM4if4d%2kO2*pN1MZm4IGI_@9cw{=Wa}6sYOF;T@*XN71tYg&#YA5?z~`pOq*VMss@Kcfi_IA8klMk6TH~t?=&L;aTr6%J@To|xnVNp??<yi4?rJz|{OuX>74|LqEPj<v9Bs(5i>8dKE>J&dY4p7Gppi8pX>Ee0%Ejx)$T5gC&Q7CDPD;|XNOKP01tZG|Z~jv|S`8suVVq|8sWq`e!1fd=SJAj_dX%!aY=*umltwwPEhmmvGadD2ryXsk$yL?Oq4YAu!T;Lln;C^dp-tVlK|Sk+$Jo;<5@>DhKUtsJF)DP7gsRo403)i#w7t~v!^A|Gl&BCyn37iDh@$E1Y#dD=QA4zWng!j`qmx(Aiz$Kx9o?*lZf7WnnSrB&C}`p}p%+;Av>p39QRyL7%pRRE$wyvD6A^Yat3;#eaw7ceIxSX>tj<NUF7cZs!9X!kndcO}9VIw%j|whS*CYe*R<;3!m}EqBAy^PYvfNyRBAN&l4L+NSbojqH9?9kbZfL#6@u5{_(-i8U-E9#v-SyIPGe}P<v=<E_YFaTNO4+h6F-(iM?JR*%RvuX0a=-ol|7vB&+lb}prwVbl$Em~qc7h%Rw{y_-AhUG+b|m;fHgO4q{>WuqYz**W!%$r%GO`p_1IB^{Rekm6L7zVzozCJL=;&}$wi@#{dVjL%TbMIWg$OiVH-&-c{{Af=LM)b^#Dr=T&~y;aFXQv5&-^K9lQDDyJBzSlab~#j?g{9+>>ZZ6_?l-Q$XzzAgDU)j1JC=|4vdp_Wu6=*)bP78>1Xo@^4C1D(RdwaSBdeRBwJFRo_dtzg&RAJhtUtz(LJzCD4%#vWcbP<6gSd`%)YB6Ix}60I{nU=2{;xRmhFDZbbR~}aUr%Yz_^X8?yH9$=8gKQ<7YGUR()Y7!3MNvCqr}F&KUrtF(<23;=QK$1EllBj4hle<#<7DJ8R=PzjmdwJ%O3_^edQs<WapzUs&KeD1+@z@#T=VDH<HkrC)A36=6fBr}I4Xc~SLv6hK{HobouMev9sKDCQ`&U>nTHHH1@C==El40>Sw|^+m`B$H+-F=}O>uk6S|{kC#GwQmMG(BJ2S%XfoL8N_o&nT<|gT3i5a?72$;c-o@F>{%-N}<g7iXxPeP@HU?maMTU@_8A(r#q|?AS$P>yKC=)Jt>xBMD9}^}TghXZVf9p6+bRnR2S4O(Tb7_V4CBVKGLysGozQbYJ%|L!^H~#lE+!++p)OKoB2=V!)iQVcJ)P(TKUA*rny7`p~6&8dYP33M-C9207nJufqwo%<0FCHE=v*6q)7hai(eHeFHUMwiOy#z+4GNaDOYG>Hr4a?j1`0e~(U>%!JG92rCRfr+j0DRT$@bi>SjZru_2|FG9GN@g_$SsIvkJ}R~dkm%EgMow37kCP4p&EI{6nStkeJ8?Jc_hLkUrbaxVPY~8Ci>g6_$!-zrj^9t;IL|wZx$A57&tpV3gKI4A7ncy81H@}9NTMehWAJeJQ~0(Z)xLx;u#Mq9cn&5#j+k*P)ujsuuvw_lkya<$5A4N1VE}fMHOV{&%<Mx@dJ<~gB(I|fYl?s56+HCz(;<X{-vlid_$T!L>hY+*bTu^(9F+61Y|hdA$p{r#|O^VDp-P9Hpex}Q%z9RY~%T<e-M)OKZt$;^2qW>2M>r}bVnOZDJ>D)H4RC)m~lwJ;8*y{3spO#j-c_=c!!tybFpz=mvVKlZR$ew7x$cq`{4kUsreBYyiGhL)uG8C<za5#ER4a4nI@5izP<1C!<NAmyw44R&NbgmHANp4aQ1~ecT~G0BR-a@1bOPI>S^?FnE9SDLq^~MX=&}rpZS#QFR2kk?V+o4#}3mCg>pfxAbVaH-wEQn8Ya=aV2E!RuY&-?UPk)XsMEGFe}VtW`t{RBGiR^`w*R<UV39Rr838cK-+y_pshaJ2k61YLELG6r03#%a9%!X&&VoLKbbGU_dahs%;cYbD;KD-_(vC&Xcc9bFIMpD0F2o~LG+!qM`uEwj^kQ46j^7$P>I(js;TOk<Lq7j8)kY?%ep{yvUY;2fh~R7gP-v~d<9f@5poM?%WjheY1|71}>t1y3tS|%Ta|J-8`}vBjrS6Taw)w+}D-RYCx<wS3?qlm%tb~zbInaI=O|X8(({P+#hIy~g&vB6Q5t8BUF~v-~3@|XSdSuW80M!;SkMDdn^eE-dx2`8@f+@f7*8_Nd*<gLjwBmP*kY8Dbv)R~B0>QYP1)WxpGPv}H5dR9k<WbU1E%Su1XazG{9dQIYea+)JwebG~6W9pb(g?4G<}gIWNjRd36?A0m@c#X<70<c*!?aI<q`<KU%*|<EWLRP`0iKiZ3$srnq&O&3@fLb50tU7TBPt5trd!QdfwBGpd;;e(LSUNyP?KdwrgXZmWL<ZRMuvUon~z0Z3V)E`iNQ@A-1BONxz2X(PtD*TI6?}`BAZvaGF+V26^m;A-=#RF_h@kexW#z)J8_<QA>@!{_fV$YLw)rR&al3qo!veULFXSckqoMBh&5u(SczahMOih^!JT=Gr9dh(1xj_!RI_)Ceqfb=PMa1C8U7)^1<n#n>Szgiv{~fCZNn#X2LIJHGZUK4Yhq2y{@)E($Ef;ky?NN1=3%KqX})d{#g1@_2yCPbS$XO-O}_2(qh*4sO&eHhp@#IJ2UR*|wKX5N-AZs}XKl~Ne!Q5(ymDb3`cEee?DilQ5s(vxv>#;0PIa_<`&1v!Tf&Q{(v${a^cGXHdP$C*MJ5%(EhiSJUJ0LuyBf;ao}{?o3%p9m15*^uM=ZTPYHu8Gnm}NP#@Kdnt%ITiBBXL2$7aF#j8!9--gA&@w>)jo8r|G1PD*}Wyk>OvJ|HI#+H<;<jqR)R_UA~5chE39Jk`ccGy%c8@mIL^&`9EYMmB?WrX@O`VZ8Q#4Ee|cLYxtYLWD)3ifXT)MqZ+zhiun+)Oa<X-X8!_`kz<!T%LnXefFYJsk714z3N^5yAFGrFLdjOpziF=UsCA^7nWw~0d-KkEmJfDkV&OFfJCL6Ikk^iDRMq8cMO$HP^&Xjqcg9h6>7QQLwc4J=8wxVSqIZVG7n`5qJ}P%15$0MzUVf)#_0sRcJ<QQKYO?Cy#d?H@oCe+{{<FU&eK5fWJAbtT%4|mAh)Lw+wH`>F(*{yZPLSNVo?UuU@CV9?4PJwdt1xbnoF`m2^2szg{eGmALJzzx1%eKayj?oVfs=XVxoZhNZK7aQWeh$&z0NX#q;E^X$u6vbfhMYKr4fcbyRbKodJuyNZ=we!FA@r4$V#PMj`2!vb=B;*+3i7gZ`m49PBQX%M>oP&+KHY$}xT*dp_hqf))S05J-KSoum7ZRv~KZnkwXVC!FKYi5l)isbpD@*r#gZ4}U8vmpByW8IU;1c6H#hc>^xihqwQskgBkEZj5+PqT8Qz!d8A;slKET^SSSy#1)hZIEYB+kXAB6Zpt7GS4qc1jYZ6Y?-Y@5I?OdNXAQ&p7N{>Sq4M{X_F%Y+A#V?BU2v=%9PEO*koxKY4H}s~FUCx;I@n-)DQr~EFY98!b6BSU4mHmx3=iG+YO~)*d-sK|GvM_!kr9Uo#ZeVrWqeLd*c-y@E78Mi>air^ml<7&sHo5|IxnZP`@*_6@5z};D#^>RrYT)c-Vs#L9y-uoXcFz^Zag>y_W#GC(3YAg1wIvIVh?TuHr=cwKF-MINo(^lghR%n4Umb^lL#K4!2WPaV!kG?nH4PgBPVOFwT5}pD)nb!3Pb9o6Ozc}QMjUPQ2X;RIsX!Y8sPzB5fqH}2H9R$S5RjW-njdgrNb!NJY>ktg9dFvlwlvtJU2t%yl+=2Q+Cc|DK2oFG)OE=WD@guee$8OOc1jm<m-kC(opqOpj#uc+C`B}%mW-ivDiPLavEGLAp}BR(mQKm@}TLg>@yS*L3GO(F=aLDyNta(vZ6(m%|r7fbpHMS{VYMXpQQj<;KOk7yZKx@VsO5y=WH37_D8`xs<#kLp@2E{%sXQOrqa6a^#n@gi-%P}P<=oBWtj<lI5!@A3Ft)wS%cBkFY6FX?ivte_#9j9(|b3HeO%F8O$>^@KvZKwyuK6XkM$RZ_*ni(kEz(0!(sN}K^;7-=InF~Gt}JmY3{6;yXFX#ZJeReuzK{j!(Ol*WE8#qrzp!`u6H(0yo6Qr*eyxsfL}Dd<f8wCW-g<Xf8uIws@u;*0TmG2G%8L-2Yo0=D_kyDUvq*j;I4@JXiqMikR-_AMD%F=W*bf;Qf{RBPDPV!>$7zK-F~XBz*3>aCE@HMmeMf2!vf_A(_5oePBjqMHq&IP>1hyvT1=KHFyT|Yh|s5vGs?F3%kvLN_MGD#!vEa;e{bLs&W!gI)s!!n?k(QW;}7!mhSWYn`0>my)jCMx$TWmy)01&)Encrk6}=eMVK-nD#g#c`>;W~c&)Ly>=G<ZjYx5Pbq30kVKjqv|ivs+XkJC=(+v1Zx2S@EHKCwFiF?0fKwgGC0v=~7!Yn%?iz`(#&ZE^TBD-OCahVXv{KI!PMs){AXBZh+Cz;V^9!4p4Kh(rj3QVc1jlu4$PMD8Sa@K@G97|K8ud;x?3V*x#TJ$7c<jN_7w4=Vo$^N)PI=FaVFuk~~Zqc=NmZtd;<LDY|cw8=~XfsvV`b5C-}^4kBOL>}p*AuZ1Y1Y}~mN`{lCd?1V-Q%$`m8z$N;c|WXK`9QxU<s*HTI_rx*QuF9zHM%2f*sKyMPZmAUk15fUI9i7vH&Lm%ZSFxm;w%owv<;bx7DMmhfeIcCQ~mpgE*~~jiHtDl!*QVk2YOJ4HDu5r5j(cD!1Mz;o}rIK0q)?A&PTGHPN&nD1HK$0Ff2gxE7OHf#;VeAR9PfM<fDRueSARw89qWF)o>t<3ffj#r(X!BjYMC<YRNsa$bzaREsd?cM?-PlEZtYWO&)P7sReQLE2`Po?xia2(LkMV+Uz;o(2Z4&a}^!R^I0`Tk2PzLY{PHhwHn2g@f{gcKGQ>!MC7?-&2J@cSDP6>M1%vBV`V=?qaav7Q`>Fcxp18kkPu;D<VQyKBUK)agF}nJzxXBf6{7|DEBeYBB?<15JDU=QYL7nB>Zg?_7!R@wXkS-Nczq91t@oHIvni%f_M?kemejOA(khm1y(ASA{fzaWg{(iUwzWzFsw&GWBndQe+mGkM{z6|-t*DTsiAriG`yYzrQIW{F@L22yg2iih4@MSISU13-+u>lu3cPeo;wfskFQhdyOW*tpvWbF#NVLO2vX#{Ee3rbh_=k<ZaFEQ@Pss)8cJ}%OON;9c(Um4cM8W_TY~Vo!7XZ+~0sv7kr=*a=psLbZOO<c)oBT%em`r!YG6AtGft2ot)WT4Z3f3x*c||HdLOdGGzhr~?{g9t<)*%(C<ngqZ@FNoz?b1@X*iZpO(hyjQ?#5#~AI*O@o&V1I0Qpdvu|Q|D9nE4$AXt3I;yKG<5G-D`mr_u*=fDX^c|V3uw0Tn=t9X=SD0w8w+M_%i@6LEpl)_6NiZV@;xA)pe9(~a-yScgD88+wd7<&y!x7tY8hQh$5isHVb=1_FCHY*^E0EJV!;1ylFlrD4GorJ6t%>|va7g=MpVB&=tw4F%0v-4({IM?}(TJOz^<BrWIn=4;rj+vRg$S|^I#_g;*>p9sM5039dO}gJhwrkkTo6Vk=Oz-Ol0RfkzRM+dZe3r;j77HI>i4(DVP>xbAnK>rY%(kO!kQ?i+X~m7>5OEeL<%1XtM~@fx7ty>yI4_uXDJAa`G5KP-I2j@`GY~Un<`OcgLMeM+Gmkh5vgmQ0nVc5Oykw??8R(+(2PejaAp^s-9Est{5cH<QdW78T``O+3T5bL@=-gf8?l>{iaeU7sYx2Eyj-AbxE%EE_o$cC-9UpYNuJ^G>9V8$o5|}`4r@MunP2ae&*|CGY&7Z>P5Bj!jZphk{^1>QR){+PNM5Ql}&2!RoYon8<Ns39-&d>sZX%;r72^AfI>RT&h)2T|WR>x4KP{CS3k4crjJDt8b;U$u`uT-cBva!U`n159iB^Wdk8#YWiHal%cj`E<C?X~pB&EsT%!$gE<W75FUhyVk@xey@vd6^i`uumudC95748YV82!gyoRV%niJ8qGKZ3-}7jAU_3$CIbh70u+cK5h20>h>QheiC`2G5=&%;h=6#n&9_+!33ZS<*&3`+uy^1q+HOH6BMR&#iU9Q*1TZ-Su<Fo_WrJ>;Y`g#l6g<y>1D6t1X-}!>w=2DdhED6+Q<;!dd!-S0w7oYLLDP+dF$v$+LPqAX#7W&SJJ(R6Q1aQA%v#l>)f%-VQ?$Vc0Wd0WVR8oTBo#xF%#&scMr6sO>v@e5*<X#M`Zh&a4@Q&lJ&}bl`LU<+#iy9)ED)|)xnCeMZ?zqB&}Y=nTlV(x{PA347F%?%BX{$bPvNng8!Llr*W7Y212fnhl(A=bKQ~!fdiy@;m<$Hf5UT6;M0(riMLwB{{-mWX7mIvwM)tb3FH$~st``f0GiK+RhRy8IJ%I!tz-GxLaDXKO<k0NaNjw9SPpIUV`MuhpBLQ<T02mx5lSyO}c{mKSG!Fi>p^20V4<*!4EhJE39VCeZ2q;h>00J@t06+i-;*;{7X+)b-K{P^43s+5*$U>W{L!azcsF^83^>DxwLo0!0-@G=c6Y?H|knDQ+;0zl>PilDNOI`1jPm*8y@(>nn3K}kK;4~K$1|X}e>x(#Fa&7OO>!4d#jj8YsCQwRaO6>3IA&bx&mwP(E(q|O{MxNXF;C#)ORUW{``>(@!8+D?ICkF7|3$PdU0NX5GH|3J}!{?~R<QOSOoB!{mIIU0@0COO;jis{A!(I>;TZ@;UDQ4wA!9h~4<~D-jN3NQ3Cqh9Vwmv|JLAfy!>R7sf*wR&p+^HP9UxUA1=t>o~Y46LCucdV-zh0}R6-Hz0kqIW-><vW!0KvgIdNJ~kq}%l0E`MYvzg`iR*(;!mOvUMl!LEV^*+!I)c4_)Z0F5gRF5GpvhYYlr?l(VP9^ikShb@WzO0pHWI-}fCL0iu-!^|91xt~uxd?12VE-67SlReI$lONn*!G;q#Fk?ht0CZVBlK@>BF6h(n+P1ze4j@)f^XE6eryWtEuh<i-hnnnn#rks9gCe%ZCu4JSEedNe$Ca<-I)W{vXyeM{cfAD%!V~EKv2P$sPLE7<1|(k}PtqY(%)SyelxhCB2Z$Xkw3mC_aLU3l!4;m{02~Ms$hx!=pw)0EKXhFM%3z{wazXmt`Oc`HBqmasTOuxlZMyOMQEo_4Zlq_efpd{q7|6;p97saa=8&Oeu`?cSVx`E&XFYL>l!Kt}wV^1c>T4KtKajl;q!*k8=V=4KB%*iF))*0M-Y>FN3&-z7CNNrNshC6EXGO=T(KUk@$*Yah=XJk_A?`%)Vf*MzR#FU`wij7B5nC$nC?~W`$wS7d>1kXhq8txpHE;4ga|bN^urYtjXAb-!y2l+3ng#y#@vB-o5!=N%!!BBs2D-|@H!970AX8ZzCEijzo*Cozs7M5}&w4(XFOeS1Vb-5b<RDndsMJ$|gF^3S^CGBS`c{o6^^;=g3V{RHvml+7jj~G_lQf;72omRY!DN871Xx=LQj*3ad8+p2byJ!h&?C-<U2B)PVGq%iSeg>gA5SHHZ7ssW?~lIKIOE!OGHr<G+!~l%LG6eqsvJ*OVNuXnjXx9>J;Z__aZXO4$IDl`PBP$cg=dn4efsxdM*jzx2haayM5`89zfN}RJrA$z1oIsLl*S#JkP7W#^tbx>%A$sk(+}Q>TZ)FNo?i*N62&Co%cK{gdo{4sKKP$WIg@`0Cj&D{^rhjx9H%P<vIZF7Vc!U@xG2~S@Q!>^x%Uw7=4Jf~n2iT5qOt<3^p(uB%1T5O6n+>xoC8iT!Y@N{LDaN_BTIw)2L4BjEzjX_p3WY<wT{%OI^gkf6}fb_+8X$>ipkMVCIL;|tC8dDhQv3vR!jiv3h?$kY0r;C)+!|Cl!8R4sX+5hBc_U#q2uf>(2Y2e;Bc9f+#Wz=+v}&WTLK5MvF$G*(&VS0@UQo#(pi33nd+UHeYDGKZs$Q<l^-Bi%U)<rNTe=kSrCh-EHkbf64^s0@8vJS7&AbZ!XdbwPb)3nLV_>xr-;#--WVqjRM1kKBP!fWt7Sv<qtIm1CbW?o#xh)W{2{}Yc5W6rZ6o4d#%)|My+HVId0#u^?0`%Y(vVw2ew^qTxQ*JXzr2@8iGB_g^eg)o@KcPl+=NEEX(H*I+cY?XV$r8??Z6R7U@l)e@Lfx*^1;T=EWUNuF*%e7Y!JER&5y1TZ|Au;iGxzArl=l!CO}eZRgVX0h9QEf!)yF6HNSwq0oCD8T$97EtL0epIRHVZVxNTnbZu7@9HB{K60bL-;ee$00tdm_pCotvfvmkA{terIip(w6LuaSwPP@(oSX7XKUk;<36m`B$XegRc4wV<)p-m?XP@>B$Az#rAB8l!|)CN#Y46+;dHU|Rb+iAj*nv!XR=p7+bsE*)s?uUOD)F&+81kCFn+UH-K!EtBf`O7(3O~&yIg!z{~@KKt|6D=c|V2Ie$(?EdBN^#1`zt4a_;~MtW_k~+>Cj<-iWlf)Cw3+)5&+0D;zyVpcT??mTFo~HJ=rjz>keO{v&htR<!#5nZRm$z^-#k7+nKnC^yyDV3{9rg4m*!Bt)1mR#JFM%U$@XDPMN0Kp9O#6yy96}j@gMUndLqnNxY4W;G6|gYm3cP)lF910Pq8`ws3hf-z(-U1H&a9b^?*Z#aVeMS;ed$1Rue9_Hoa&p1S0p0ke%_Mvxe=1NAO+6_YAftH|3TccWY%*(~-GlX*&s;+30KQ!a}4D;=$35%x0xqCuE_1Bywe@41TV^p2tE7+5-}X60X#BW6J2FMu{60xP)PnfQ}RKaE+}7>%xG8MvW2#h8T<hDEnzljBIo@)pr9_{ng}j<D)#cl0$d7g$=k{wZepBYn*=cf5EFYRRk80V|ol9$k2soT1PdNL5FzQH`9C_{|mZ|!~1Xk!7W$^ne3UlZ>}&@HerL!Q|f-_6ZVGj+q94cld}#2T_+b4daEvAf!ny>3pdd@V=lcL=0fh*->EBfy_U|YW~z!Em1>r@5$AWI!_rlnV@h_WD&=;JHI|bI``|rc1*uxKzcb^{+-P9q`8=LrCv<pkl|utV-xMM5^#h}4j##v)fV%NT>rRtayT{>dK^lgjgi2=@EyZfbPrjI;aPYWN*MmaS&{B}?3be*Q@qsQWg$yNTg1gHpjYO^*o@Qr?TT<buxO8t`C?3xhS1P$ePEQM&SV5F?E3SKa-T}-y;=LuwPirL}mzp4hEfAa24GTa<xJj6sP8vyh6jRLy9v+K;m$cKS{Yapg5^1>b;_%YCL6@AeTOLB%Ea;|^Aby=Osrz?BkgZZc9KSpbE9BkHIK~HX3NDbcs)Euekj~Py)F%X&SFw%k^1(nlePqV^CCcJGwp|_Wha}{J&;*BYZGU2&Bxfj9FC$j(6L-kISMsv)Vw;o6R?&|VEYItcsF!0~jpsg3#a2jP$>=+G+1Iw4D-5O}ibef6r4FtP=ig>g+(Zr(K9zoI(S^_P!q}QzZs$rW@y`k8HZB;m^!<_=b#|>1d@$9ghNUQQiv#asf9lhMu@#|<%~l)ENxMkSd@TvrY7<$x8==k6u^9s>u|IdG<Z3FNrwTMBz@z|m{#S_k2&SD@CMUshQ78nt`QfCoq$DU_QADbQxyjC&m|Q?5j*9Z_OM<2sk5B&r6Hcet-IF?eQEH=oyd4$ffk8B@24Tr_*0RtackJI467Y5W$;fXehr|XQv$L&;k9k&c&R=9RSGfTz!j_EXN$Dm>dL-zC`$|ZFy%YB7&%u)lkl5%z?TUt-7>5dmuH$>Sd?6vAI`V@}9AJV`>B4pA?^WDsOP0v0(4uKpADUh(bZQKi6W);~Ot3O$Y|qJ{&L(L*MQa;Z-Jg=XZ5R$|+cGBN=m(Ai5Q;F1upFo3Qu^h3r|Rv*^n;fR0VT)_QM{u!IROKCOfzqw-9$^uRHO<f=rAF$2%R+(;$SHM|L8$;eG~vXZQB%&knlwitn=qj6L1eK+)Q^jVnTGKma>b5%O3DE(B_Okb!r@FJq0Q+qljr`Ca{`4hTX&<=&R)vcHKQBrbvuOLEc&+Q3e?II1f3JGdeH2siHr&A{7$L6bPfW-Tsr1#rAU2fRe2J3D*ZM@7$}$gk;0c`XZk{$zmG>Kc-Zgn88}&bJi;aiLM0rB3)RFq9wd?IeSwI6QZbDB&78E_<y?YKFXG9m0)EiIUMkxQFVVlt|NG?1kH6%mv`L21C0$52DA~PxD*Hx;)+KGa|+3XCCh^$LXJEp%662wzqMt)KSL*>E^%OzsOJ2zDp#e31{WO?adlaDL6V%D;F_YS1w$x4;9}jdN&@?^k{!prmY&&kC*#BnY(-&8B8wV*oBg6(rJh$g6K`fPp5x+<m!Ug9rkn$NlKT#Xu8xj`CpL|e9C#6N$7Wt>zCHRZWrXW)VR|C<QkCw6PoWy^tkV)oH654RKprhI7Sc5Ge2tUqwGS>WN}$2B>Kr<boECD*9KIJGQ&LAU`EBGy1m#!RZAFcn^Ln3Ye|N~+RWC7&+o)q9fZFG<%ti@|L9e?WsYbv3CliiEddoi1w`Fn^!$1vJ+>;H61Plo$uB&#gjVY#Qeh?7SA(cxMx~Sa@;~H!*jY_(W0*Z>e*OJV%V=yq>Eo50?5+A=OA(EfCjvt<WA@G$0f3jqYp4{(e7K@2Fr>Fx3(qY)oZ&la8xi$)GLDnyTuIkJBGs*r7`n3+ye2|Emnftu`E3U#!nnq93`S~KINJ7eJvJoHbBOsd)L;qYhFsD!R20{GO3J5$nYsWE@)#B7pzk(OMtR<q&0jKQ74;{Yb$)2u=HD~rLu2RKFfeOp=gDnbfwT(;~YT;@P6^?8{fu>@1$2_*teJJ}JI@jM|Q7A31WpO6fFXA04q61%iVS-ti&+&LSJ)i*6O-2?8mYj}cTA}Pb{CRg?*gjIrh==xDa_ki2Y?bO|wGld$k!w&C%}LoBem#E&rdrt=lDsHVS}irIt!)Iw16JDtsq8C8+o&aL(G9MRNbChuH4K9^w$NvtIa7N@5`2`XV1VWYUc`q0`w?_{05{UO{Z_~kz6fSv;IOs38XUJSGz=<g;>?wcqhTI|!=Ptw+CxG}y^Ez}kE!5TKJA;ttnEWT<PkWNS0r{$_?-K=KF<bAM_MsPbPJNe59%Kg>em$QA9#f8kEh#w#_W91yM8PaKt<V6Fc)eByjGb2`(V(~p#C##v<eMsAxnt<RH|;6-FUFQxTAup%zBMzPtXl}cGF157kkuE)(tb#w<LRkH9gBUAERnLFiSvwE9i>X>h=oE1ffYe2Y9LVFS!76BF44iJHJerfRkew9d!c`H?94<DmQgejV^$(M>06OihMgbutO$go1!+KM4*r;K(^}bC>)MKJS93@64V9<&}-tL&9;nBul?2xlf8hb$`*o8YTUjvMg1J=)5Z&}L%eCN*cfd_o+sY7lme8_Myw>7{KEyadyV=AoNQx$Vx-t;R;eS0M~$rd76Da=`^NmAlN!v^fwac=7Q9gYXIPC%rN`6(2^iQG%8)TgY{bcB_k(-Axj*HFzAarHOw7Sz7wsXwUC_*7-%ZPn@&jWv6Psd^Z>L=M{-)|>&kIO~J?j|M(@LSJvI-0WKqs){)eiNW3?SD)=-j0YNCu9XCGn~~XtE?in7WM{;v~8)z}lvBB)V=_sQ#3;nc*`ns5o&io*O_u`2>_?v#Yq+O~DrP`a#a^I_23nj^G0g>zP`|BZIqckrHbt{_>(|YX^(R!(`$qYU<N{g4d3(&Du@5aeLpPPBik1aSf1*%`tROhpTL!I!^@<oeiumq;M*lcW%Z-MvpIs4zR2Bi@5Xcfb#d8Xz90y_ZJ`yOrYuct1oc@60d)rpT@#C%bY%8H>Zwj4je(BX?{RH#^%-q#1;SnmK4suRY6W7Ga+pySbmFTL*3`>p}QuqP0yNK1LIc(CyV+ssDR6KeUA?@Kn2tz;fZ8XuYm+7AawI)ts7vikjfvo`W5Vu4r@coYg2Z(EE^#Rx{7_t<TK>%?<(U1%ruS!9@D1S(~#Kk0F+G}2Fd3UfDXKP3sl9p1^oYXtK{9RdI6HxG+_iz@{f$%tWkF*DPo>6@NjY22n_w6Wga>%@l;O;zm6J2mK)jA8RrhLG79tbq0JxWl9ZGyzGYq{$Q+ZYB!kX0Qh72KZgMo-;67n>N~6N`TAjzX;|v+<YD}DUGF2)eC8d1T7T0r`F{O$GpkHI90~?&(&}aHph9&`RSM1^3pAk|<6pj?Y%NqsqHUGtvc0sLnr-h;sPbk)B<i6mOA$^Q8$k`6&KRHr;)Q&MIkQ2ctSe2#G{V54GUUe~nGQMU82DhE{2yN%Q>z8B_sK~nYm&JW$(hfjIPGtOPekYW$sCHy8S84NBhRO#|;Nxl1B%CTIHh;g-XH4WwDkvWF2*uspgPDp0)+{cZvKV?#L=JVzDt$I?2|5-hyzvbQ>xZ|^Uc@Vg)(5>zVW3Hspp0RAEX<)kJ4`w3<H5|`9}iHqY&==vn<naLUsslVrIW+%@un*+(cdOq)%ci3ZSvrY4I9p`(ylEim0oX??viH7Nz@hk&*rEvgylcmr?$Q#6VrrN1!igk$a-bO7vOMFic%a0EL*sEn_2MWVw<Wm3aQd8I)&xtZ9!iG7qJ`swSts-`s*fOw0tL6I!aLtW_j?5=3FNHBgLzylM>!m&wyv6x}#Rl*Ode=;Dk%Xc5*O1=AkL&VTn>v&cAw_dt{HWGjsxtAFvxm)D~xg1EdKQN%okx`itB{_9=U`m<nX8ZHP8uXDp4f-<4#m3oTZ2sUSAc(b}kpvjMiI%!SCL+4v9J@^%WL^qo=BVvD0OE^S&6C0h(Q=(})lKsr(B3oU|Dj8aGgAd2w7K`bk)!%cGX98J#;)nhfpkB+{)fd{*q(aWsD$#?O|eMVHRfN_g7Ph3oN3MMhm;93Vfa}l3Ht+)=Q#LB`Z+fs#?rV10ZN~iwg=MKy+VsDvydCeA-FPdLM0~m|7c=Ajl@&~Tc#WG@lDfg5<8Dk#xDsW^#;HIKfbV7w4e3jI(%OUT>ntdkq{IWljmgfF?xU--O@p50Y75RqlkM!qqz6o{5tEE1?fJwX2cIGB38UZ_djr2fRbq-=~H!SIrb4B=j6>(pLI22N|udp;NzFA;!*a_KUdF+uqrnKdQ<ng4&qyBKwZq8csEqdx{?P|>qeR&_M4RNZ+b}4iWGZF*HL+Z&7k8dARRtGk6<Xh!6UX~@Mo2oNzXuSyg5rUGtpfVxThX^jO=qx9Q?-gat5O14c9Mo9WunPUh_RMzC@UYf6X3vZDCPZdfrP*5IM-{nuLUdqBE(<Hfknm^jF_a*Asj8DAUBXwFh^2>K;bD7`Ejo)|i5ez49B0K*@V*n&Vp-@YGf!c$Q`$uB6>%r@1Wq^bxW=?o%a@FJgp|Yq1<V&=E>%7fm_mW2aR<z@6k=M%v%oLm2zm~axhxE6-E?pQoyUiR-!jyjlpR2uQ!zj6`FG*-r!MBUQA+l@v(8@xpkPoXB`hY3P#-TqC<w+qHrNFo9wI%!n$0KjW(<zuryEamIR87hptb-~h*$g->C0-Z2cW@aSXNQxWukqna?=!4?g(NOGt;O`jb(<MF$rleGUTdCW<OQmg|6e1J+w``4XMmH=X)h+|H&rBaFK*7P%{X(c2<@@{<s7rJ)Qt8f;n7$QP<$W^+5=DZ9a-q#;8v$hSH-jo&fn%p2XX0aro=$F$8SprFfCXZ3$zx5{*OwV28cz1y2!m3${2^JYqr|3_5yRiWJ*n6@5d}^bT<sgRgl(O0xe^f(?Ln7>NqXHY~?xJ@T@dh4mA1Ny!HG;T-_XS=dzF_wm0|F@GFWajB>l(Ub0f7TUX(fWb=RVN>}np>11;gfA<Ne<IsIz|#lT5AT#EB6Kj%_=E5lg2d>03J%%e>-++7zT2@<4x^su$)n+5Bq8B>;pk$6prEwc@A)K387(T5V<dcIrCf0Utv+N!zt<=-odib==1t(-K2+~VaKN?V1_m<Gh?hsU;Im7BV4QuITJ?iIZ?10BM&yeZFGgAsK5dUb&jEwF)@!q1OVRcGtR;SZ{%>5y1;2a-w+zRS5|pmSGr8`af$3fvy@7|HxuGpTKGh&a5A`GjQHQhScbv2OYKpBj&t+o9=y%shQ^)Vcl4ozF08~!RAyBp!J2>*SrZj{#Bd$ahBJBu`ooM`si5tQ73=Jo!u0Kn}JZsF!FvsA{;>>xT(6uYe5`bO>EV+v}Qriu`Cz|ew*5|me4lZ%@_E@4S?4xIj-k6N}wmY$QyX9gE=}sKSD+F1npBN{CUEjs(^;|JQ{o4K@NCb(4@tb#}DZ(igQ5w)$R&6jIf;;$f+rqpplhyZ6JH{BU1+dqoI%Gh<ICp-={^9XmLT9BPY{5S5ske#yrZ09oNvEoCTy_{^UCQaW7F@@5A-C2{l>vX;eq2XA^AYGOnHN?_LG(gS4`7g~5Fy=4_c&f22e5FIXecy~28Y6F3!;a_?ZA(-;0J3PaBF;(tK-IV9EfmDLEFWsmAgWwkvJC12eCThydUJ?PAf9{oDd9TOdQh>Z9r2rr0R_lA|7&BD*IbfEIjXeaO$w}Lzs!+5RA2pz-lEpf)H@~8XD}d0x-b}1Fd6BCm<%=!b34x(M}T8s6^>Cz2<+!B+l@WBO(wSzX%JO|282@LG!1s(j=`2-N~R%pE~Pu26X*4D~*V|EDN41$5D^LKaZMq?~C+-&6&<KSc;IRS~A7W8Db+>_+_aKQY5XkA_dVq5&n~nC80@EVk9-ilLsKdn1dq%#BiA;of)nS_(%XU$Bkv&?hn<$y#4bb>moap3Qw_Y#Eli(nY|@4^gB@G?K<cvF|vF(5Rd31X(ZKlju|RRZiu!P<jV_E0f@>}uf2y;9B$2!l$M)pa-0z5Sv+$3Ri($i`qZP%q0YfNV1zGJ4?rY?$3=MEE3+MfsS;#QcVHd*Q1))<nu|zCvj<lcn|~D_5J28cq<xnsMD0Kz)i+Hj=`0_bjX7#jct$$v0CF(^Tr8@7P=`GO`P$yAO5OViJg+v)`h~(9o)~l%o&1R9zH6D3JTtO3mY{3Hv^}8#f&DgmURI#?@(N*E(Yqd`uLEX<i>!gx$7r%-?x$rVs|7?K1F$zNaI3OiGkzF<<cv7C#qW-@jrg-+2<o-Yb?Q|pRd#_4jA0vsr)^bjk#L2u&&Ai&fdcnJuS;-~B5IuTAJne2tkQZC!kUT$NwT#fbS_Fx`O2@kHcz$#^t0Rr7B7+8&h{eZc6HD2LA1Bel!@}P1}hDO9cC8n&W`-%?g+K|#dlB}W+p6i8qIEmHAD^y6_q_xOi+aef7~O5M!}&XmUswQ7?)-}6!dgv-uDehvWVHKu4Gz&--w$~m_|$FYp+74fi|2UFj7wJHk!m=FL+Y(5$ETVpT0{Wh2>;@`B2WT*h08dFv?a$tjBPyKPUSec*3RxVg{G6G^b0A!(q-5{&eh;LqxxaOOEA*8vp;ddR3)PD5WJ=DtLY-kbTxBH(#a3yur5R6EH2|b4at4-ADCKS;NFus^G*4(`g_GJEV#GVz3ZnQ0s^%{11|LE>S_*2rAgxW|4I2Aa1r_%r7zH3+E{^jcDPFXUuHXj05^g%q?OncB&R48P(Io?Np>bTDNjz*e(S=M{g&Fx`;z0@?|G_lqXtIOda~<L$QFxAwd{S{#;Pef5U=J@^UZfCBJSC#%Z>MNMRH@d1lLO?r|{P0sZSbBlP4T*#Rql5MsnG3Lk(UC=;wenh3*zHibEC_dD!MIyUG4y^<ZH>A~!7#DnS&@c2bZa84t05|!~Vg14%q8!nDfSO$2hHD2>+{OeIv7+;uvJ1{j^(|P1k$fGFor|&%|C&;Uik)C{zf0B_G<T&L)h)nJE{VE~D067P;_lLZT4P@yyv)$x@Lza;<aIsY?l`M^JhfP?TX+lqV35E|9)Z74$qq7~P&%e3qP7Ju9ZqBME(R{mXd53yD-PT4-5K)zI_JcWE-jB}#SfbH!ai#{C8KxW^v6b26(+*Tpng@zQ1S=|-OcSf@{vl6lP)K8s{Kkw!FaWsOablPOPlZ1&8EBt+tn*mH6hO_>8DD}g#6|}UdE#?~)@@Y=14KT%$@{B-A91l@>~u*6O2!zVpsn)^sh5At=1sBt)Gew*6j?+=$vr~@Bl~TG@UdY)ZCwPTt_11xMSSG&&J5aQ^Ks0J;<UVk?k|PSo*_D9#Zx|~*-YZy?9~`7_yXAJouXOSv-w9s^>^ZUaKJniD(II1qR^=}j}t+?J?bCgF-lv#15vxBI_shpIc52s02)V^#C0UN0Pwb#XzEeXTR*m#_6;4WM`!<h^~r7RbCSS!@H;99RJ&kE{6Pe`&5V;H1PC^tk{xYm_Om=YW#d#aXTRWRlXO=sE+mlPZg?LtvQl^E*^7N6q6Fv-foZ8Y?je_DjjMZe(H9rHzAQTFD~_g11V36+EFR}Ksru}S{)Ut3EO3b6;J-Y>8WsJ6G+E~DnXvYInui^TtZI^`_D?(If~~}CUyB=5!qlJxoH5-MDHlnAj46=0DvVYdC`88+@g=B6G(1u~CXI9b%>*30GV%TnBB0M_5$y{z@wQq&taxIk(riJ_sR~Cif6R+H!8Pg*<}2MFdS17_P$1wb`)WSqs!x*ym%u}A+e_%`x+UO#HM`+YC@)cZCEqiM3ONa8#QeT0Nd6{nvM~!xQk#>HIL;<{FUClFdTzSka`MBrl&eaKuG(x>e;t4|O0{>l@!TKJp<1xOJjd$BF6?DycNG8j(2}EI>^l`QLb%IGru-yW#{vkkc?-zSWnOAj+K1Bn0c=khF>8%uc>-1-*%SlbDVjVPDL$&Ns~NO?!4TpVgdyt0)OYbK{8*wc)`hFtc|WJxV;#1j^5d}-&;~2k$206u^eI?dn_cdT<`dT)t9AW`K+F?iWJy>HYJ`fNYuJO$0^Wlc)>}0T9=wS?#Jg%HQ&1y81kQVY_vuQf4i3n$DNqnEhWrUm{Q(HUF(dv-2sOBKh2QA33`;RXTJbIMUUK&JkUSL9hDK3fxt>XDJ~AQayF@y(21?*pDwz#5Xe*QByE4Pr0P*V}-$6ogO5_?fpHH7>m>Sg@XUb8324MCVQ#zm$H5^dd)}qnjgWO+a85QTh4n2|{fxY&OLt~{KZ`{0e-L?uMD*kCjgmN4&u|Qi8U&_5m&w8Oj+lx@Ym%{zU;T-6SGTkc(h}~uc5!z?qtuYIr8oc;oxE@p?xi-yi=^_}hK4y%CT1C6^yf_5L2que{p_Yso(JX%43YW_X&S#FK5byk(SQRnPTf_i6367s9XERqe<nm}j*zIN$BI<PKG5*2KV$yLa&-=KgVQmE#J$*fM+=CC&kU(%Yh91L`dfX@woP=^Dm0qYfCc`%e)5!LeptY~ba~*&SS!00DCg?*)a7j1YAaCaAbZ&OP<_qlOS-SL0d2QqEc3f+e0|sM6<T^e@Pm~73F+7H}E3(^xKs$q`g1$II2M@Y3{)PlbciYqH{7&Ah(*4vx>v1+@BW6iQ5Zln=fmQy*gxS7xX1p4)7OXOpj#xNsSu#mICy%7M%8S+L<R)7&Ez-&4<L`po+MeqiiF@v+WNQrwTfs1}g{RtHu+<WE3lYf>ubh{<Dtx*f(i{^PpaMJzXO>OAe1GGDtPO)}Y%Wk(W>rJ~IhWaG&i_BvQuUk=0+OAjK3iw)Ok@lUrWv&r5Xl6FQ%<}2UP?KIv@3sdNCK3QM!ajibe?*;>)(xC?htORmH);~D*~vMbj1tm)k*=z@_5&eq4w-0zdgzKbN4t#gGq)99{eY2L-~J7)Iw|mg+->93X!nLB`htshp$3oVC1mE%qH=t9-LJ_w#+XL)p=t>uXP(`b;mhC{XBM9@L5<9@F8NlBUsh;Qr#%Bm?>D=wUFlJW>QWaRLCTg)GOjH`n}AHHXz~pUKqOxFvPd+g%Hm{SU*(oo~?YN=l&*42~~8M*%gB}8`cX=^oUh`doLmOfNbB(Y!JM|T6(J)#`97b>Do<5AZRAgMG)+E|C6b*R2{8<=9}06sa2%3LV+b5+x>?%F5U9|63mi{PPUXlR7OY9gu+@fRCo;$kNpE~G!=~FZR~(6@W3s#0Ez%*vxj?`T{<Rh9m;^=M3nECP_4Lg04*q4MMl>YlSNfx=?I}1n~gb@10!x0EdiHkeXJ7b!bPIIx(Q=>(i3jWe3yiqhmHE`F%rEK31Y<}B(8lT89RWoDFc$v8HSf`vMlED_=+@|41yr`R<LOw*SI!lFSJxV@P3eXIPa)t{I^19x!IRfzX>3rc;_(@ROunW<XF6_0KyGP=BAmUJ2L$xP?p(YvbnxLlv@r{J$GI>-EqI$Qc6Mel?_#d0V!dHOI<@1v-<lmjC}*lZ}oxhkB}t@XT}<NHve<2JMG=EgL}s&_t->(05M{oD1q0(H~-ldq$fy7D+NxtgjG9Himbxs4Ts6e&|d(Wq~c>?T+in+(ki;BLVKH#tM?%SIU3Bu5Mk<YAXv@#Csd2Alu;oJ-=)1qr?HEI$(W<~)2bi?LNJF<MLu8<&<^@c2N{)3W02E++VrjA*vizb^llF^>(O9F-pJ0Sz!S-17?@@uP)L@&MFOx=k%_4ax2&H>#EMas?3fm|-*1QaZTR0C`v-?m0~|qwZPYTxZHReSM<+TcNQOg~6(dAeU3Zv)ySqfks$|<p5YrswiK?Z`udS&;bb4<jWjg^uEX1A!aq;9u_~-nOKi_`*fX$zIO4XAfMMTF4DeSE@K5rInH)NC4khT-Pw!C6GE{}LzQ6zV0_<4$DTSp{Yxo^4FKM_(Qeq9BGun>M36b7N|E4z>Z;fylzMp33&ql~zvvgY_M7ouz+ZB<F@_>H&)M`ZyL05HkynS~w{Xfna0R1%$_SZn<rP9J1ApBQihYHnA*EQ_~C&x;w+_|o~jEmB=E$6JC<^h%>nn)sVE8<<9fLyfC5&^R=#BOU@jRsj-LKmOo-<nXHEzT0#WB`_^%2_3socOKuYJ@?wpcs_pf6Kz69XTi_hj09&m9#T0_W~Zn^2VhNXPBl7pbxyIcp^Em4Gi7L?<AtB|_F^d@R&(z*1}O;m^k*XD`nmt$2^56X^^`|heS>D!Q=)R~>W&}>&y;?d0iIhmbtVBm0qX{<GO;)U;#tpR+Eh0nPF_g=bPzcGzt6vmnVAjJ43F`f6ha$y%e&KKgi(~MB#PX&mYTTcvK(EigcL#DZCqzIy@3MZF7%jDNl$<mya-!gtj<BMJrdQ%pi{i#pvv7>2o7P|Ilwq<s=!A!{8NK^RurT(b*tp^R(9L;RwNLI<QQT#-xxpuegN>h$C8*P!-)x9klX{7%}OkFTVnz^_l!qw>p;!wuz98W>x3vQwt+UnxEO|q)7bP3XSMSgqh^yx?+o=cu~geDlL~9&f_Ba};zak_a4vcpkni+^9eZWGQWmj>^^U~e=pkJXMKKh5YfT`(<BMO#TcLsn?p2Q?#@y)(;Q8p@o#TmH{9K}2l5PwFRZ`x%M_CYMshtTs22#q&Jhj`w1g2IvjeDO?oyax$R3eF_<<5ncsil&B3yMrC(R)Z)fRXRN9$|+RHF^W)uP7Vn3%RU8Q&*xT9-J>s`L&Npe8hlZSGX&bFclBc*V%Q+Lc<DjxHres;YOs_u0^%}mP^*jZG_%4fZ1!|46~xqL}u+|z-oNWi^V-{ipR~?oDyVsC8?uO_d*-sxz@?2An+Y^l(u20!fO#u&+_Sn)rj*`J6Ez83?Ui;P;~tf0g<UHPgeDxUXrM2!mg$RgL|KdXqDfhOXyYS8B5bYB9>v9zKuf=9$O6n%zzrW5llB3;2JbGZks!Wns}f1hIxPw1&_^+3}=Sk82*P~7fg4G&;@PQrhni8fzZ+0D80HpHOZ2IoiZjiAppFUX(o{V_VadMV^9qP6@FnKZH15n5Jo=~iMH>0pJ7=HAyrW`qTGjxZzg`pa>h@if9RBxijP6)I}8#cv|Z*lJTMq@U;MHQtbtd+Bm5Ac(mdg^qFKPdaFh*XhOB2Fj>w~XSDPpHfrNF~ux?lEp)B)-aVC7x8PpZ7Lnxo_)pH!FDha*KvBMCet{0~%RUDh8Uiz^(2EjK%ovO7VZTHb8u@YmK2W=?(5TX-CN4PXVss6)r1veuQfyiaisE+F<=az{fv|_HBJk$pyQUwVd=SjZ8`xkDI9Q@z_8U$lEf|K=Ka~aoMR?w3PUPaK&O!EROv~S;cQaBxqi~Yyga<I%20GPJtzuECJ8L~?1JZTe!jp}~JtFn?{<p<zGqAuGgstea%9Z5~0^}-6#?NMzAGwEI8<JHL#&o1zKh|eJm&5{I=)THHcH(e5qTceLMT?|(8oc*ja;<gPWXb|{%d9y6K367p^j^CBuI(!Z*sQl&@`1qyj_C5R!LHg1VTS^pJdCMD!g6;B|$euy=a<=snf~@LX`RC*xnhbn3V(x8=<~0un*l6>gAW(sLiU45Z3P!7+@ry^*SMGjbXa2MiqQVk<X#)N0cRU_Cnjd54{fsUam4IFd)zJJv6+6%VAo@cgUuL|m1n<-%Yo63Pk;L?{9PQKY3qWR!un9_}tB2vjcPJ`ddBwc?+ld|^tlK}8ME^@)N?^jf;vZ4RJ+35ZIq{ec%isYt1>X57*+O>u);L;=`On4bZ2A{RrXxCu8m$M-2^=lm;H#P?*gSI^PMMB|oZ4J(U+^!h=jd55VgT|Uu7C^*78$8Y=urrM?m~{u!!+GjSN_WHAr3zA5BCK8z~#F?^MRq=1cP-brxz?;3<?-+Uirco&EOiRqQM(UtPKDF@N%1Blfa+B*eq1$XvNhEO-p*E`qJW&eQp#6e38+xh&DXpdr<9zCvX7ruIcTHEd5W9`TK215Nrgdf7>E{lLfbt5muCOtdBEtQ$9n4fNfZj;8dWa8KC2(EUZcCoI)bv@EvjWfIAQM4gSv3r({C!)z2K4)bQ}Ox`mt9xJDBIy4bklplVC2pw);=7a2fwYp|v{%Ol{HEem=B89U3)P}an~;T);eaGz7hw$4(}4@L*lsh6ut0tFnX$)1yv^gKG?cv+p$F8^!@<c{7{snof5z)K`cGFRv`(4GM-<l*v#T5<8WW?S@1J!Jsqw~rK;{q6q`fR_Ve68~t<B^OGCN$3;R9glE?^vnr0Rd}L3p|DMuGTsYo*b@_3?^=W&bgfzmT%xQKMDZT?Ro%$mwf0cYoEA**Sv1QNhdu-YXbrK$sHg})fuhU;8#5uMhO8FaS4*4ib4f*iNN^Nc$wp6;ST&71<ggm3#ttH`167|JB!7ot3KDFv^}5*&re=lg0@SVgo*bf4ih43VXnJ4<OzG6tq+<O31<c_h-HZmv`xu50(EjX0!Cj%{7@G=AG!`yQXk0VBQu5IJK^KA1h=4FEX8kmZ1`IcLtejxsU)s_|9Wtde36h1$LuMwusG*{OP}skUENviveQLIA+xFx4+`C_-pq?HzlT#%~uohUPPT2GR_e+b8*<I;PML~XgUJt^!me_qbMe&>`4@(j=gU?r1$n%*Ns&)vIL<~C7tFCDZQscf$s(7EB^z!#N{!<E_ebv^**PZ*%G-UeJ8{41CCq}WO<<JveWW39i8Qk4aY@E#{xXShVJ>>R*4B#0i#wdenE_g)jXYlN`a_1*B=`sY2&|tPfFC8M$hglHKi|bq?-i~z<26%JHI1I@bHquHL3{&rEUu#6Toz{0GH^pUvuu|dy;<qtO(>R+4D$u4q>+Ito@OixVN`PBfkVzfSX4E>9?U`%(a1an`xHOp}1Ri(lW;2dr3SdCsdEJ0UXJywcNe?WCu^%C|bzg-43pnDDvzN+{w?66_l1C(F%HLCe>5(`?-W+~oz#bJVwRV1U9}#_uSJX&r&hR7O@Q%b$Tp*D-v?4JpJ_A`wj9TT=qr0@$)I<?iLhWjalU8bCb{Athgd;DuInRj=<mrW4+CS2wyifN&8#_u-y+V<EM8U9p>m@)4@H7~_1L(75>v}(9&33}~`Yic}#A$#5S9naiFcmgUizn$~3GsA#y$LX|ku;%En)#>6pt2mmS5)Ih$6fjd`iz?=&SqqlZ{nh<!zz|5h8rb~fFVQq6flECH(PM)@!qyGyel^KL>j=)d`nI#i+xHZ^nH}Uf{nj`H}{ku6i4J23i+Jv=nxNboqEea8qpU3V(W}=89#pDJ|EiaADn`Qqsx?<#PV2<jnh;TmMgas==oqa3q7DnYJM>h`jA<q>e^+v$cFSI8L@`JwKTKG3mQY57Z2JETETsHQRhn|efa8QI<@ccnSLbTVShkmdJ<YETkX2h%w2Bc;#6q0(<!ed6+IDfw6fzw(ziBZ!d$K&&1&V`!at^n;ab~Zy7t1OO+B4<7J16m<gtiNB1ER0Mek5>f@LCcw+X(Uy3wFs!8kTtbgev{pGu8^`pw(OX2+TJyI)`5Cn#u-;ncoHSKG%Nw%kJ{;-2t<!u>f^NVaBVs)-T=8v}ZK**rZUXNZym!AJ-|2tWt|L<a%<uMDX4ueJTJvBn9H!r^mp;%bInp?zzOkYGe*W@cu}{zMWX`%dfy0JZ?H(*xN9kOMYBgJJ_Whsxlgc9*BYepRTTpq1U`=aWz*IIXKBFA9JZz=3nM^faC&=DcP<b+9zZXLkuK&7mp0cJ3`oUrjI17Y8=hHRmMmMB}eK^=OiG!sd1&sYE5W7B3$vTWTEXi{P;KXr1s-t=KN}KM*#>DNZsPmZtO3P{*h*_Y?7a*7EL`Z;yNbdLrpnNNeH=FBeo(ce&_KzM{?~HL-PlV=E1o-hKQ~pLRCul`~EH%1?>4@+K}AT-Yqu$KyTkZFNl5C4QM09h+a6#auYhg-fgMrZFV(egC!I(Kp&R<uoZV`SP%r=S9TK>e%8x=E7kgMD7OqVB@fKJU$?*!YT+!KpQmhF0XTah~PXdjpxAtfdfQAF`>)?ITI7ku~-_&A|WvWCqSm5K>;glfG8p^SEsA-0J0nuK8>Tm-8l~y)`G0W;w6QJ*~9ngE@t00)S!S!fkB|;y1WXr7N#73-0+L$8^j4skr^TfoNCre1%d}43y{X{<MpYOlCIBFy9q39Zc5+riQ6^Bx6nZ`Z{t<c7%;FXLk8v|C<qvZ5Xg`LiU5J&;d;4t;<l?l4hlkp(KBRN=JGYsGpwhvh-f0D8K%L&D=(B_tM)>zHoWEy?-unzrE5#I;#eC;Dtz>bsAsYvo3EQPcJ1fE=ho#tr_bZ#!7Snv(Reod@G_*RVEkN@Vap_Hql;~gp^3J4rk}YC37LTz5!49@h$=G-Gwd>~qN1Wg={uZaIJvryZ>KWqub)ol(q!V}&3rWeCqV%_2QV%`kOT+^hzA)IG(?oLh~Qw>W`xQ3Y;<gFko1~q^ddAiTr&YRR8oV%U}lZ8JStA)JRD`woJVANpkuMnv6#?C!b8JDVH5y@GBOT;BCrV?ER+Ed6b>6Ss0<d!{6GOj0RsZ&qfi<=aPcId0HUFxuoqGcIG`}ciUo;_3TOkw!C`7CH)1vm?^eFk5wVYti%JJ#^A_L{!G*<QsN+!)jRH1sUh5wEqMx?A`sw8_;w@D7WzV+~m#=@GJK|c0{nv|2|M)chcKuiDn)9YVyRTHt#7kChUfPU*hwq*43-fW=^VTl^#r}NmjBD307qL@y`CT15e`){fL{02<sJt38-SPU<{T#Eo`Px$#FLlhrJY4;YcNy`0F%kdrE-zi1Q&*}dGUB0ozarz><~-J2yOQ5?W&1);^xaGS{%3W}PR8Uuy=47Y_QXc^#JfB6Q%7V>MqkUlsjC7;1Pwso5Ge;m*W}fA4yGP*wN-C*BOm0T;T#77f*>j^1lO9&dfJP-tDV{)#yV8Y-y=|be(S8MA#>`|#pgaRm|8LD!k4yv`83cRx`PZva}WlIGvPSk0L1mHuT#C;QM%qr^mus<YCYAHfGSW0^HC95&Bv)oV1AthMyO?X%^unwJFm(fXI8MU>t>#%QomHqy0CnLa`km&ASfOfKoWp7fIu){0+B#?unElzO;9}w4H2cL58nnyMO37mW|R}8V1$!o?8Dr2#t2n0Oq}96Nlt5Q98d4T!bhZTchAx>SJJcLocV)Y#Az%d5JI?+SvcHL+ysgQ2S5-IG~wwdXZDR$ox;nz7rR86CXJTl(f7nLx<6@gQgXskceKwd(#R(|*?kC#)hV$P9}6WQ4(;Fm45^5QdXywl`u$BJpKKSJntzk4s63lC4LxTx9JHW><vx4(WFn%i+OFOS3r~d*0z7<1DEx~^4`yTK_>aH3QKxRcr3%5e)O5srRDE^5T4rH14cC+RC$02MJ_#q|1N^x?AycJYR7ELQqfT_X@T9P07*#5wOfuMHB%)Ax!ab-eiWr#wN!HXTBb;Qkug@y#HJm`@E{u?9E|l+{o3@$9;U^*LBU){aSS9~yB|h0GCH&D!QzT6mvp+uNd+HUvl+nbKh&lQxmC}o{?<)O!N0D?%f6~d*Y%H3H{mNy>biIZ*?Gx4F`&(DdRW<r9HWsYsPCnzG<CyNs$h~f16<d0H&i^5@Ki6omjlaj#yX2+L4C$kza-kA!9fc0kkf=<2Gs@XQJ<o=8eTnYtDt~+TBC0Ex7%ZSn9!v`gSnwd4OdLFL;9vq_S^&X;0|f^tm<*7B06-woB*Fp(lY>YA4H`%c9u_EgfWQNY02nNA0ErevfG7}Q0R#t;0#l^m00#+7rUj8CG5|7xU<W_|g9io<8Z?j$m>>mAo(2;H01pvl!2?JHnLuEmKz|?oc1LElikfOFV_BU1@Y^m^xb->rnTtEO%XU5ITi0#Y2(_41ucLPjI*@H-s6!!iXZ78lC0=*C`fJS1k6wbv&Q(&9yz3gz(_YMcd@(}?$d*sPXBn*T0S$EJ`gphGxcYk;;~g^ZC_)~Ou68qwfw2WqN*j0@IkCF|DV?3)xu!GH#ojonFY+zM0xhpQy$iRz5%pHDT|lL<n?@~7q}P-9T-Dn<enZV_#&d8?nf7)d1!gOtObHAtfeYpuh}mLHjfHG`r;xTOm8+VF?COArKWiNO{PhUtvPz)?U7&a%ClrZ9;hoZp@Th@nlk?Gj>^Adh%xBrR<5IGl6ET`dsMq;SxM+tB_sS{qwoEi;b$s=*?KX39@s1ICBRaCSv=^s}ecx=iqx-YetCI11R`oWN;$oA$&zgu-P>4jhR68e+9cx}^jCro%`DxaC@2uI>R2?%TDg3TPIfNV}SKTwBNYS#RNr9<=IP0r=LyI*}iO!UTS#0hpP_PX~vDsi0NBljGM;L8xgCj275p?x+-&V734^qrukhhh0oJ@&w@`?4ABg4BiW<T!4$<x(T>a^XZme$9gx!3L;>8bTU>2!<^AP7t%hyf4wcF*lBc5V|doLB0*E|^<aPe=5R?$PzeC(_=5ff*Ik+gSB@_t{4iC4ANh*O{YRxYA-VEfGt@I#F;X=Gw%~uV6r6USZ@_&fX3j4vh!o;nGQXFP;)rjImg{co|I+3HMGK>6Dz$`O(|4$9gmo?0j91`*(NAW5_%4bl49io-qAMjBxg8&cR6SY(zZu#S8nnjwDi(52NloFdPep=3+XjBp)rE?j|Q3$0C(l3=s?%%%Xmy`%~(X2->7~`>|eQelARORI@!=ie|<+85YKAk~klm^W|qQjyuFx`7E0aUJjn7(`4jAHM_3C2xUtre8btWn22oXTBr!;3x~yHgvpEneffEsKe~)%_gHe4s=f&Gm4}N{Kbi{_u#b^haw+?FwZkrt3)Sy4hQ{HVm5NJ|KQA-=-#KShm1=fA_D-TBZ_oRlm-@nUFmEAxGB=sG#{XdI^cW>;rajsr-(M1&M(y3kVY^z1GoQ4?%=;3_a_x~oU8=r^USqN4cxaYx>@Rs2^&*YZGiAED#!(pzw*KaMm(`J58}l~0@=@LPP%V1k^E3)_RK&4>63)a&#XKT79D)FX(tUC_B_#C1)sL?0kKf{Uvr#f8x?`=}k2<?P`l8}i<{ZpkGA<@cdKEsFc(vN1+T{E8p46F#hqHT)N2DF*^*TwIuXnL~#(T0a5j$(vKKoBXRJ@Q`twef>P9DF+<!D#;^m|E|6wJowQJ>dsOwH7NWz|O$ovBz>lBtUc@l=cR>uk?ec?Dw{q8_ySygjjnaqC^@kKXlKM_HI|F3j=eh0%L#Aotc`>DcDxryuuMmD=hT=C)6rJ9X`fRMOk&x{j-bth>DJE~$k5F4SJ@FYfoHMSq@I8XJ4L<os@~9l2biBBIiW_H&38{7lvDBNV}B^nMTK-9>!5A3ly*1=H(MALn0Bot}H_yU^QF(f#%s^|TlJ_zu@$0iEDtm$}*0`4Uz2Hg|8?%~h(Yy3h%Ad0`hJ6N{=SaocD&68Hg3P+^*mjI7YMB5(=FtH=!vvT$AMNt&Y5d@K>mK@B7US+KTXEGkb$>(8R~Vt-b5?e02iv+^I$35UhUpIa8rXT-W)Xd9IU$O1%!g-N|k2|M}lvT^Zn+TY#OrT!S{!;sg%Y*b3khzpE`U%&~4izVqOsgI)=*D)c8<M9-Qr=qzBnO%+pzzK<lW5enAU^+f1Jc>}>Mj(p{3K6EG`S55w7>_1Wu{dmbNqp+$PDkDH)3lu*>O>D6A6ZW&>AZTt;-%gh-oj1EegaEl!Dte#H1X(Hbg_1QJ*P4u=W_K2eY(a^OA9`X8h7^r0mI{GAN|l?A4Obeo0LS?M%$%}G0z><2}RIwtX&SX*v8Ws!N5=#VelHy@9T4>jW*Zsb6-`lc{grUF&Kv7Ko*`{cQG@FMNy_#=Hh=bQsfl9n7SwNn#c6$?jt?c2asM!0uQ?q6^&6HJ`;4OWU9!5J}4X%A(XfG8>X8tqj%aaH6db(3V{=HQitwXsV#I@N50ne&n<|=#NF~s>l4>p9bV8$*x!;FB|Z7)=LawH_~`4-eeO2rnfjdOof+;emHrB~S(6#n6_us=(X;nkM)PaL<jhV97lvK7W7hT<ntdCX{`A?Qp(%yIFd&370fw1{dc|nG=A*e#X6O5`cm0%J`}${R!XcNZI-|)x%>=o2tW-zPLAl=9yP7vAcYYo^VCUy6r_%lDQYAnl2&d8XzsBlxV`;wO(5<*IMU%Jo^16UHB-VyLENra3V#M>r);>I3i>KCWeho0L&FVGaG$2VSk=$8+_qDRVI(L4BIp(Y6qHcCyRIvAkdK-2}FX2>42^INxwe>o7aEt{YU@S1fSRew%0t+w}xIh}KlkC%6)H7yROFTz018`f;s7q!Y_#h}Qq=ZFX7^rZXPg8<<hD*XX@kHYPEd5SYm-Di<b(czznE?xv*g%eQ`kHp~ZbeemlDX!??2dSTd=zb+YPZOSttvBIPLC(stoNxE=C7jo8dJK+j)#kB$PE=>kuOYMbBfQ*()>`Uy#7EDaD>vxa{-}|tQdlV7b6UB8&tRt&G?Otp1f=6^?PJefMP&{1`r5?1`QNIc#se%V1hsd@Bje`ga?rW2qc<rRalJ*F#<)>XzaHtQ3eYPfJhprpZq!jp<bxuluD(oD*ylibO6&p02mgMN#yZ(G$2wGHLN?-0g4q255%)LB_a=j9Yl>I3KSp^009I500Ms~6N;5HVe2T1h%)=I({F9j*VxN3)G5WUPr4u{&<2a&*bWo+o6G8i>ic_$_(4sO2qo4~y*V66sc0v%j@@2CYDFPf2BE#^C5348`*T*vOvb%x!F+`=#6v9gcbH3%Ve-WJh%oJMLW<||fS)?3UD_OvA{>^eM-0b4EmH|B#^59yYZ@F>Dzq5*A3W$!{bZwnsTd0r53~L4Hwp22zzPh)Sd<}u!0`;59u}sCC6K*f4Rg$Jiq2#k`~eF9G>=V8-FPF7Si&wMPGk&ht@(r?#~!m0Rxs+&tmRD<i0t7uI22QWi%`&~X?A#_D^ry$L{HK~a{-IAy7W5eQE|wcfhp#>M@>X0iz*3X<4KoS4^x`Mt|lU!x|t)yy|yQH=x4fwpTh}P12P0to4JZL#5oEqK*MHB-NHn(>@1QYI_K1A(a@pUX1k!@#g9LRWmuWaOCxB5r9dFi(*)id7lkuHCpIT?W(iP4&<$|C=z)jH-lZyhu;*%P+8eUoeR)Q0dE!K6J{j#s=<znXil!9PZcUr?s74q*utyI~F@qMConw9qmTinkg8WyHSxvA#V<XVmen1lv=$GFe@D=nOXA(3MN<}Ttl;Km(MGMPvSeFJI@tF9N|6uE;UFELqcrqWeOS*ys`xkH=l)(P)3+rr;cdtO#UxBD>MBx?+cQW#AuHJ~~2)F1)_kgsp-6BoDZ!v{%q)tIMVdloeU}lL&X*0zF%b)Yie4<)6oO3eDqrvxYd0gJioWJ~M@>fN(yEMzC>O*nPUl8QK5(!M+;;u+OWmozD1aOyU49lirObZ{dx8sUxw(FlIYh~<`89%g;B77{46#G2G(zS@p3q7A-R2ao5-}{&d`M&49zOwNIOR9&kD2Xs;kSr-@{36N(7tEfmbh=Lk`Zvg<#p<SRJanar_Oge;@rQH1m4X3Hd+(!Cx!bM94lv<6=L>`Kh0nd55TFJ|^et;LgO6ZuQ1wsDa2E#&(2>4&&||;jxcQ1(CZYc{%`!LY{Cx^?#J1EFnfCsV4F)&IF`4Nx&qQlK{_#E$)(wap{eH5wdq)srXwdODasTwNlE;AS5T?(1m~3_Ri*#Do&1(P^f(t^j8kt1Q`e-`0)xN|nmf059NEob@YCQN?fnm&#?)KkarrY%+%Iq>@={WLT+z>{Vgt37sCHPX)tCDle#ijO|6*<V-AqB<35UWDELL=3Mpc4B#^(fI#H!UgbQXru{_Wq%F(4tvT3<OaGbj%EFKBze)x`n^i*0Z43C`|R^u$3+A>sd@;QSS6G<sDx>0|$Xv(zXh-^XN~>;<VE8MyUpwFSyYZOM$V#oJ-X(!g1$}G;KS4Eu8d4jxjOUGapRCj7+LW*a9I(A}^%g>=@64aUG!*eZEMi9tiL~U~J)d!9(XLh1vLURNA82aek5%+Dn68fT5yaF2#H!&8%?wA9-1X8C2u|p@@o$)bQ$@W!Gv5C5T5lwrxF;4DtjE3HTAA-$2#qdlgOpIR$6XGQ{Ap!p_Sup_%X2L-xo2ld4y7@50AG%rZo}uF}B9&MU_o92N}2g=MjyD3?UM5T)%K+Mpt{&bBIUTeeS)nXwR)JG*txsBX{eWN^NiB(=qwq$YbrS^F%%j5ruhDOf$ES}nbT?bpG~!CKTn3Si~5FZjnJr}-t57|Lpo>R(M1R;6|nO@gu}0jSJ1?mGu|gAY2+u;wV4d!C(wW)49FZK=U6r4puu^nN_WW|w(x0H{jqTkq2D0-+(^*97wy2e3D_{zf>Cy4TxTH^nU{q0VQjBNj3s5M(Rh3%vMAo2N8{!funG7|g}T%0W_1*w`q|eVyZjZAK-+IK5&iEP&dZT~3csS?Olcq57@?5DraHZI90VC%kNsy^-8Y)QCC*!+~MsUEweWVrErcgU)>@_7R+FqaAS7QjEEp!!>|1`1%n6T1lA~A=HRaC%xMpy7Dqoh@ep$h_F{%j}hOA<ZVor;@7zt1PAO;13>_^%TL@}CLE(qiY6lJG}0@X)ymF`XH;j^#mYn9na(Pkzdtz2&e;o_3^7d%gzgJ|*}e+khJ&=N*H$#k8@WNL<LPf{L@X661-$>bk-(S65l5&#Eps{63bmG*au*c$>Uj@N!3`#9EwkA>O2B_W>6bGk`Wu9bn!W4yDceh42L)(m%k?7}9D4Rr-5=P_tI^A@zOl~@!h^9ZC-u+m8q6_%SzN@oRYZiJwK@KD0smi+eR8F=RlhnQUEyLEQo?#(9kuWy53@L^zRa8MVATXg9HckQSxL~!4vi_2jV58_cB6IVDjFYNPosl}1|YitM)LdK-kH}#2wasn+6Xz%<*{$ma|_-R1n8*-?F(ZpYf+SrR(5Pw)~h$Ah`b7ZO|BRD1NsLmDihXBDeg1M-BptbiVy>QfP1K>Qz0VLn1@=S!TZ_g-6))#`w*S`Xe{b{#7_US5VFXfN?9^`r^@>+eMWC-%8mQG0M+royK=YEQ_t!Jh0_0D991Cx;-Z(Bu_DlWUvv@yV~FgxGR7g#SjBUDQ4-6&-x$6i@JhEXW($KGld*rk0p?d}qwOvNVp8_<p92a-7r>gbIMx2UCnDPnFsTI+b(e-^!nEE=5EDW!svZecmp--GiDq@U@D3nxA+Gb$FM=6SK9@+x2Y@KDiZB$b)9T_}q7EB)_>KyGjKZGdFiqRL7t^4;03cd&TZa?a@to64I3#quBQenhwabqs!c)B%Mqvi8NW((C5)$piU-jm2J%V%!O79$xK^>|Ht>H|1^Lr)RRQe#uf!2gIi}>j)G~(c?X8yBM*<bXg3<{owR@{9!(+ECAwPi?>&{P==s2Bn<ZXwizK!GkR@c2+c<N+T<zWFVtv<t{Jkx0&$Fj3pA)pca!1$dzr<NZ(Zm5UYVd2TA-p?(a6o=4DcSi@#t{Z1>hp&I2<ZV3NC8m*bJ_Ho5`W4~jB#t6SC97%%Tyer4uAkm4&5!}AY&c*=@vQ`mZ)YfBxkN|BU9svL0s2(Z-z6nB^b{>DDFUEUsS&vYzqfAb3+GUPO9E$k}r3)T+Qt*UYSf}Tn_R8Ly%@b6Up>0%EdKd2Y9a378`a*;PThO`t>7{Z?1Q7=Em5z0@*yz~D!X=zjB6m(PSb2|5VWf74NTmA}Ps*N#ud^nTuxGf1V5=p2U!4vcNj;}_I-3SwdLVkHO!ae3a$M_1=NDFI&b`R0U`07UHTK!KAC}IGH<X2uL{%@=N(Y$!p28A<?=)lvvZ1U(l8g<@tQ}AeLAFRYVBb3ofK>xo`s>uE>CPUyN32$EN&Xte&KogUGJt*`QQ+JpzX~)z3${xa#7X39Lv1@XaDE&zq<jz`6DyHf8yTx9Y8BlFN>2w>r^^wbqH^andCU>zvNeuf{Rryf4v1upUWfb`Sr9(k_A12H!TBk0{yB48e~S<a|CGm!p&Kgv%nN)=m$pi$P>=RSo!PV#QWWFOy#NxlvvKe0Bjbm0#=)0+c4B$`b+Oo}$fJrIC(6HKm&sGn_+|zBI8U554l;qfdo@Pt`BqwZi25-|&JwXde6Xt>^u`1FAuZAA`|n6PalB3ns3Gc8s7$z{gZ0<b+M5TY(qJjLxl#+e4)+l32VuUka3wrHlcduOt8CO9Nra^B{~eeVF!IT~6C+!tl=EyASEGm}tnwZF0Z*cw>BnL$1<NI^79}O!#cy(7Smu)>O_2ub@G9^SdB(zdpr{(BZzM4C{N<`S*L(zs=%9@C(ti(3NuA{6w+gn<(}vMXrfI#zsUp(RS8T*PUSMVee89VKd3w^T-VDRE8k)Zq@mC-+tehAA$*X_vRW(8FSGCjvY7$rf_-2GIP0Xrf;$F!n2H)tsR9VddD$_^dv4DPv%_np_m&(@$2}8NEBa-Zn$DJN1^;bW<?!cRUOv=$exFGnWC2F;%hR?~E)8Ip(yt-4?`2EY7k?okVl3)d@pcHdWDBZ*vy4=%#02t2-Ou+GF>1e%g1Fe=!PfGNk5TfpPPO_DT&tFO(`f7CuMw9jQv(c%Vv|u=m+af}uOBQ(;is{L(oqwZ&P%wWve{4e@vacXGwFdPJuKfXbkeMjrO`K*GV|hP!(F0;V%h9VAYn0df!pIPqNT?*kIw&Rz{NJ+hlnGU+nbmH~vWiP=Rpzfdn{WtC9Y*%hBdJn}O)-+_qHdThxPrqLaaSAi5v!_bx6V0s(QiDDMm9!V+aVRZ4L1A%S<X66(bAXw1#A~niKtxg<r_4)qveWK*IRpdIa_bV5v_*3#2NM+r296fntfHlhcqcYn^n;F&vib>wtOq@nrF`CZ<{Qz=)7a+!dZ-q65H8j^J}kApuwrp1M0-ybELPdJbODA(pmk&sBgMIcO9{q&zFk;UO@nVKGRI{0iw5p8O{Bf)d`k3j$&@l|5nm`nlztP%jA~y2+y!fF?!5e9&*RVgb%uT43JGh9ZfH*rCftNqWjp9GA>KmGBr!A`*Eqsk_aH+v53%i<yOe$nr=Z}f%J%aXrj6cSobqHaX$*aImTGvHXpBW%+cdLuy{F*LzW6mGQ??mZ>KqmGdKx(Uz~mO=!$(emyeSq)pK6S$~ulCES1Gwf}D1$Z&}InD-V{w%S_Ec0aBEOtbaHD%M?l3dJb(=_Vq?;hv}47{h?;xm!8+X+zv#I8QmNFylLm@;Kj2^L#ixf%}YR3DH<b?{ffUHS@&@eD49sD-4f|CKfFvTi?a>3%8vZxt-pqu_|P{IGhS<&OM&IE5+E|TaNs_bqjp&48eaB6rCF!D*w(dmHF>F#^CO9~3z&b^$w-Cw!_B4XMiJArhjh5;u1-bepr<}muh^YM$nLx85MAfj3k3dVd|h?Xh7veMU~OH2B>@BNj7Y5P<RG<UO3wuT9f-04=-%Z_RRH_c`NB8>B_Rn;l@VSePvDL}1`3_>rbR3XfVL-H)d3yU?5dRgnWO)d<bVTXMch#n{s$+x7>nSwo-flL6h7_y#ROys6Fb|Ll0Zf5dJ4p~obHEwIOitzDrGl0hE?R4JoQWVcCd3zuh|&{NJ+Ao5W@29OQ1F@AH2s5;gLx%94e;B*6T21A|PZcU(Dv@U7}(|RvP|G*1<1`po+R{TLZuqcpnb#YP<fZbC<9qo>%wjv6fz~36Y^3*6DNj<Ccidj&WV;_$4HcgunyVXjAB8)}hI98w$crM1cTdlz$Br@e3hyC_(mXBNYr=UEVtn6oNd0BdOx`3_Hh)2WL2bdMtr!Ej1KbOpovtaDfW9P(k;vY@KuSeRqJj2zbaGkwV~gUg-qGb5fdX;R%_0CLo0QMihg?u$0<^+oAbjU@6pl-+LRMp8iWvLb3Zf{|Z^_o~ZtBAiSv$N7Vb#9A7?fx={c1>BA19(q3Yq41G!^s`S|{5D7tiHL4F?qp*k1m{ct`iphHhr2<*bkY+VL>Y`){WFa}{RFclpfK%NK2G(qGR8yBL(VAthQW<G7AeBOS9{|&d{feS13%p5uwcyQ_al{?w?J|hUC?8ooIJ)_j0Xu9GfNMJX%RQL?5_Gvrf-SN{Sq+|B^*_vO%wk1tuu!_`-xT66RZtbdkt><N_MC{atBfybP5W@**HV%<Mgl#}K^EF{4_4HpGq(%UAksxXF5!!P#J&8}L^8B%v;|>U6x-K`mD@r9l$YCMU=CLVC9<FD;{wV=a4?!cpM6elZ-+J67ibRpQj75IS5N{wi7y(QVI4PC$*l9T)eTuaqVPB6J1M{DoD$k^#XO=i0gvx%BjP})iXL06O%xz|MxN$S>bXn$h27!?8M$~nn8iNGD@=fgv$rbG;MQ8CT;Q$~s$ng%o*czAIEL2>=0iQ(7#(YM2pj+u>fj^53Yr2VC!wgXVVwz)%E4fb*F;BXmQyuR(1d`f$Lx+W&Zf+qVF?AS{Jb~dF(-j9>t0QRY#MrTt^efnByBr%`*FQW*z3=*s>z!TK(}<~E6~M`T^X@7b&B)X4)+OuVF#mxB2X{Tx%sua$yIqF#~I$e?3~_Q5Gu5{U(>hf8zAl&41QC<%~38HaPT~+aXBFmc_6k^r~>kMlT|~Pb)2X+6Fk-Gu|?Y{ugYSc(@aGp7@N@}%W4Fmcx7=+!4BedrFrCFa+eJ4j{P90Uc9>3u-i}*@|j#hi8GoOAj$!wtSN)LScZeogSJ;ty{MGia@+`2&ncqH&Uu`$iForwt*e|cY;5u8`ZCKL7Mb;O5(@gQfG4mdHC>+N*W>63R7!UZIF8F&@{I>o!N8&GD_a;nh%C{HhDa5M!4W!0d9~sBgg=_RYzWyId2`AN5gs-ir031sv+4L=jv!LJ$Q|UWKX<`dcf+m{@skCV!CMouz0)F>szE-@%<danV$uLW2D@qg0kV%G-Zi9q#Oy03F|nb)nh08gE(gsC7F`^Dwea+90~M|r0wckWf~C>-ET)bV@(Zs<n%#tEY@0XC><k+MtXsbbZzy(ueKwT~l&g(N4d~QQHGrXM2KxS)J1T~ME70U40YKa}q}Us{sAi`w2l27+hm19Y!(L_Or8Xo<dw49RO5^U>9&kkXZ!Uk7jU*gLsBmai5Sj+7t7!!roKm83n5xhd5Be?-YH|lsBAU%^lM)O2nDBY5_2c~Ryl`1XN`XJ})qOQ#tjukwy^FUWn$a+&*B3H6yF3(VQS^vh<~m;~))#2m(um`rOK{>e;<s0SeloKayVylbdH@Uq&=TT@Oh8)lzsis_Lkq0Egf0H{w9eT?kC{NU*nWCk5nkcePeW}*d+8awP~?q8N-2U?n|eokn?srMxxyg0MvxRew+UrSuO+m>yg11O2Q;gS)p*LC-L;pNWm?pK3wM6Z`hB#_LmlK;OzksyWHl#8lGczqeOtXWoh-e^h_nj9JZ39M8JzAnhY@T7XQ|Zo{}bFqU|;r?*sN_-SdMFHWe-|!>eKYJlbCUiPYyE2vviIzt-)%FA~#jud83yT#~`POz%FQC`%5RIttE}X)j6%lsc#J@8Whh*0^>|CQRLe$--HnsnHQQ0LQCgYAg(S1@d*R?HNn^E!dmF6&c^a1Ntpp9%^bTU6EsVgP+WspKIE-axgfZ=9{{CKm&i0V)9(|ZGMr>th&Z4h_;8w9(KMM+oz<o}k&7Wo@ZNe#B|);Aa5W5B3iaJ#+QO)CxGTa_i4>MU>p;?vQzR)$NFRt<fuED-<hG%>kz4f%1^q<{BnXz;(l(j~$LzQXx<F61hCNX+_Fp?)%Hz^1j?!H215!^yP1tRkj!T5a7#4EwG5v2TWI1z@zLmlY6U}0k7rz=XV+aHSbP5ZAw=5ZVqLl7MhMCW3m<%Tr{v&zus|!K(=DC?w%k5|S(3l4hmH`YL4adnEkQz>=MQp}jjru%)r{iJ|8U!pi+8T?ujjeVObeCG$Lz|b;4qz4}q&1o8(c9PRaX^-FmYOE6il6g7pybYh58nF>=>z(Nb=7g?Ag@(46hz7ts(UIS+aLHx-bdpQknoA52^7^9E=LejBFzemxetQZa3eG_86z+YRm_=FDRPHKhk5%_ID{y#rmW;1M3(|$ZUO_j-Kg7amP&@{6FHl$FaG0$pf@a3DmcSX4f!LhFy$PC+*CGf>(UocZWuw?92g-aEJwjwgy*wH2P>Wq1jrmBcAF128NSBk_k`Qe?PLcTK8}kU$)Oqs7m4VOa60-2mwe-sSOvS*0ml?eg=~ILyQ%BJ8-a5%x#7`;sS+2248<I;{HfNDOe(*8oF#Y&?O@ip64jgN251<8U->vd{DCamM$zB_78JxpBo?xScR3`#(I5W1?|d3a4nQfuRrNNCwJWuG)VZ%omFwbYjx3BCOJ}@Mv;dGV!~xTA%kx9M6_%5GSq&iQ>zK4e^h0lSA&z+mEnr4geWeE?EPfX25aPHPF2u(GU8q1bYqFt0P<wF7=t%>kEjYjRajyhUf5XBuw;|Q!V<iOvK5GOBL0&gdf#phZ^=&yQ)fbt9!H#nt@KxiYwxo%%*mzg687V8_LGn@0PTh^hrf+6pk73)C9>bm@PQOM>T)@=Rk$Jk<nK|@!D*;O#rIY-KkxqA5RYQOU3C%8=5%HSa12GaPO05buOqA%dQ)T{LN*Np${>W6@fry1=T!O1^*oi=*c)evWQt<d%3|RRy8W|+Q!39=DZv5d1Q@dz^@$X>Rb|*4^T@OtNtRXt#s!I+6+GL=(Au7q23~NR$PcvV75L&+Nnxpn|tYEms1N6V%c{H@_(XeocH#K}s-N?W_62zac?%qWnY@R^7s;$WIYPVQ<{3*ZU!53nYcu`F+a5;FlfxMidc0S0WF`<E_+FGt{T{X;Ext7$@WoaKUY!3bgxeaRM)PJnFOM5F89=dZK>`2=TP^b)Qfd&Y@CnA;yoiLDQK-6>arlyOrBtGKOPiKUo_@|j8MQ|gVHalP+727%CTw#7b1enZe-LFt0?_H`dLnWyrj0*U?VE)oU_loZ4lai7;pqh_}o{Cwh*mfR@Kk(tiS66y)oMkW4nU3CITUeIyYFmF<ms9BC9TCAvPA%4o+5qDIgYKztG}*VZ<cW57))j*i`8knBnF-_DLKb?wTlEx?VCteg)6(W@0Iyu2gy3W!I(~>v80tbML|mGJt3!;Ou_Cf1yDM19K>{v7mz`~hB{MKfiiQidI=~2_se)BtX`VExOTvy8^Nx{yO6_4tp+`MRvCYlx@Rks>6s9vu9Vb~<d33Z3pU^N<u4m_+*IfcXv_v!;7!<3CNxk2n?W5J%3=xgygqSG%%wzyVCLeOvXQNczxT?m2l~{;TXpuuo-q_$%<tpO-WvdHJ{~8rwAP&&9f+9{DHNR)A?{)EL$KWYIxFb3^h8d<BT1wAbMy3yWpHyfFoM3kBe`nCFJyU73iFr!4<;KlGaqijN?NV7VPEdZ3O%iTFv<tm*lYE*}Xi)uVbKMSv@XQ_2>Z{bD$bhlZ4;B!^1j&J*DnG7V=Y>>5j;*@gK+>%Y=TR!ojW#LRh7RCq@|T9AwV9C58F{c4oVQR;d$tHcSHz5!O5zdDZrM+l7at(n_Ndo1P9-6w8p1A<GZ4>f$sLw5l0mmSFAfHzGG9LtFi|8l>#@^m{K;nlR@x;C#VYRw$29AvcgegS%ZDZxZ@*Ln^!8f?{iV&Rx|sd^d|X58Ic>TV1+vw#Mg6j8`oZG<2L4L<qdtrcXFNieOwjBG6%NPqJA@G>1B`Mhq!mV;T&%0qX8=7n$&8u!sL%p;<CI4VJ$3-;ga>ouj3xT#4;zw=aDGQ;AUt3UV37>A9`ghH$dv&BdAlJoKKjgY1c5sw7Q)dO&M1{o#r>~(A}%1Gs}(=&xv8^h3~PEZ$ytSWg~M{8y`sv9nC885!ll4np|oA40)rvTOpuFYk8e*dRv7I4wf)XY;XE!L?v18hwlB3{Xz`va96$S2qUvOSn6LhG$fn1FwkB1`){-+1zYB03;uEr#f7}C@MdrNHOVgoG?G-U3Fxjo!_I*kR3?yKl=6?ZLhFdZ3{-6|Y{cTvH#jvxgV1WQW^tN114ui<6rvY8X>`h7^=q2dj1Q0%W_)YX{sZyDO@0ORE)>pIA(#-rh(0v__7J9sZ=!Uvvnu&y<JJe>;TVuEY$D`;)-9XgWJ%;?Uf{cC(z1oLb;9%^@>tfx~siFKSCfSq&zZ?wJ>7zGefnn+pzyMDnZ80cfmz`62d!<bupg+4N*b>PHdQ@%bnIE$+FX2f{Eh{?m@4yWfz=wi*z!cf+momS<we74s$Q%0!b;@S8SIHGCdURo*S36Ow?D|Vc!&(yGjr||@^s5HdK;xrYId`tmy-gUUs7bh$LMT!i%t=+bsDB{Gju+<TJUk#N;WN?t;gFbFxjc3QN}psw>x_vYWeAcbeSqNSNy7pQ%fN{F*}ypup8q%z3B>pyN7Yyn_>=1W-^n}j#V+#@-Pr(c1vNdVup;SjQj)QmUXWGsHR6?WF2Lx*u2BNipU(Ib*4>eH;=h*_;H#JRrh<{H34uT@c!YfnOmpnYUn1CiSj87&Kly>Nd~D7nl8TVPfk%EOgifk_WTE_Uvuz~i2Wn<|xc)~SFrtqsu@XeMF>t<w;FM=tQkU~)LVv)PS_*o4)ksbE3;`r@2rCztJ8Zg$t6QT{6?1+RN*BD<m=R?QrapGo5HHaKtoEZKm$p}QQ2LEhgLE-EEDp?P-#8phZ3ZT~Y&j@u<DF8iCq`d5;^S^-xr}9LTLsKti98FuKHMyd^uptno1Hj|M7^@AY5np%=ZNJ=W-baIn6Hl}bye?Q8FFE3E_wvT_gcxCMClR_;FF^K(mD1zO3D14^J!IARPlGBYzy3Czl%sBqrv|+5*}ke)+kvEgcR(Tr({CfYXd}9c)vcZ<6^|xG&xNW7PMk7&H-450*`Srf3r`F2r6ffx;>(q7F4rTwCf0S^%vW>;V!CN_RIf91EVfP$cMoaK!-MS^QpwX3heqcc`RUv{pAje*~R}y(9m%eQ23E8677dQU>$Kt!^04Ls*of9qQUFYe<4cIb+38jIfmpCuvE3P9$rrd`yx|Z632l&{IqgF<Xa(5C>rQRxS0fvsY%SH(d#`sAh)QT{-8MWOfzPb9zvVXh<z3T@S=60?xRAa6K|AYAJY(+8b##*97FnoojkVLDyB0pYN-yfO6eApJVrMoo_RPCU1n1rLc?YIw<&icY2fh+(<(DaIgF6nN&xw|C&aB_=B$L2EXR_@I-dxNOXb%S=R;cxaa9|#W|?}%^e~XmLCVIcq(;?zAv2;64AZ7{22Ow@`dkXJqKDexJ86VG4%Ep%MFZYO4_PllBS4--5Mt0e>05pN#m77m{BP#1DvEQ2la5x>R1)k(z?WMGezhEC#iM+aS{&;1;&)xIrleEs=1^UU^H1_}aM&I@U~i3D-RmO^F*EbjnjIBI<VNhvv(4TjC=)zBh+8AMR&R0>MbQO6{kV>)(zHG>Eb9;C!j)LCQ5|62Meryzm#j?c+^c5ek*R4Q@#ZU}Lbt(Y3ffVN%IgLX9{?-jU=9E;kdt+;oA?NwQUAkwCKb><tZGg+P}%sP{ALjN5E;c9%@`NNYyU9|gA$Rk`y}9;w-yuT7OSt6*>BovHu2mdTE)q1Ist)Od)uVfxtnVH2#+%G3g1r|vfn~7kX>i{L*jM#j4@48Pabua-aL@WVH6q+BJ{d$O)kQo!!gz$xzsIh-IblXa=Jbwl#dIblSa%)8>L_hYtqxg9nt+z<;_L+lKu>>bxDvYb{moIb47BbGuDLwHoO>zBoQ1177>+^tm)!%Q!Fj38FsV}w%FLF`X(@HP_sHO=(5P*gaiF4D^&bc5_;-Cs+Cl5m>toIQuD9nL88<>Ov(cFIr2ntI&PU&3+Cqz!oZ_x3n9un@JZuVG*$9WxCG6XKIx-3T}e+W#z$uciKgW6ga=p|D9JYu|4se&BIFk|N-21kFV)wG$?#;6KYIcTxiW4<MaO!LvRvy4SQQ1>&DUF$=7fG!lfhhO3hoVzl{+UM07GOl9gDhh6K9iaCpl}STrj3stI@A_@%<vmT~bAB;6NNz<Wikv5tMNG-{z{DNvpwRP@yjeZ!1c%S&*s$x_$5>3+d#t@*y%Sp7|~ZtHrRoLGo~KzncamC<9=@$2n-4+;CZKQ1pqwYM8?~4@P7`YFotE)5hxs4J4=5rmmeJ?L3tI1bSCsv7qkG>P<&{T+R<rW(mO{l{dJGC7KEt<}EAPY5)Ms^-lIGu4l={zrb-8(kM1x{NqB536VZ$Es&-S;1T$yXc9Q0k|qks;q@CcHJp|18UjgMns1R_$uF&k5U2`-JQ^E2@YUR`EL(4`#yyCSFp-tqRB1HtxLFHWVl>B1@4p6mZ~B*lWnpwcPJoLhEMW=&hUu>Q1GNmN@%^2K8zHynkUApG5I?1uc|cUMTyiD7KS=h(gn!^bJL-EInsIt!Hve(ALKe9hamYo{$I~ab__VoV0kt{{A_>wWdR3o8`vyH!F`Q-EYFQQ+T56I-^?q^QXpyh-?&|BOF{foyz@^i2b<7b;yEFH9*;(Y7J3#waEK|hk-4xisq#L`^2kpK=se6N_cZm^#+Lz)lAFoo20wM6nIIb87OErhVMT37o0e$z0hx8pBa@3{dH~qpbh9L{v#xuA6TT~d5xC@1L8VX=s;yj|RS_bRQU$*i-CA)QKX6y4LHKfM<2WK0-G*O&izXVx;-32(ng=ah*Nen@iyr9S#m&gV$&=k1vJF971KE@WVUdz)?x5xFIBpE*LA=S3*AcCOmwtyGO1{6EpHevINu16ONCNj4obV7NXyQ(0(ha5*&cMfBXwm{|;9|_d|CE)YI_f=qG{5xP}kgWEyF5XIew*<uclC?V*n>q!u>iV2Ww&Bu~<S>fF0QPQ@^z|-2Z1~vHCB9u5mboFSVKg88h-n*dGaKtrVXKymOPMjRge-n7(&FSbhG4gtLp!lJ7&N=3WhHnA&np(1_)4|Tt|a`&8L+^oyhVjS4$Zm$kjyS>%~4Ytg<P9hxHJ+~b!#A%^Jw80U!5ALMqxuq>w-aWO>i)z14GhKZS1YoZI1v5;Fu`GDs&rRi5Vd`(CI{2TfUVm!h_Z5zuK|B850%Dim?)O*R3W8_aZ*UI;-IDQVTzgc+4I$r(Qeuegv*HydhZ8ZkG09n!bx^5A$+33`9Ut9K{V0^uBT20jKy5XL324@jAo#`<@;JJ+q=QlSnp7G}XhP#&XE?t$n0FX*+L_>7&p~FiFDS4Ud3JJ_^&}Bg@*@zY<2qp@UaNglAE2`A4NU0Ks8^1Buvy=0%T0K2z_<L{ANnU0_D7f>-da_13TRev-9}>rm#DCLhy^<MD2`#@@?Tz)>LCyfI+p6<Fw2s~xmL7}#a*_gxz{J{-d&O_v>B8x|b#+>VKYR^KIRV(CG-OAi-}NOl==IEm|dm1SeR6xd$8#WyJe<V98y+7Oj+n|h&<K4aG8RjsZW^4%1L(rx!Ei(zX5(MuH8M19sZ4)g^*6RG%Up86VyI+8-pVNFdu9LZ<G$D}a28-Uiy!w8RQO=ZdQiYCpe1y0VtW)4R@V+n@A9pJlSAwNA=xC^CeXPqjg9)6&S4DLZP-P>JSl+P#Mu$z>0TVRd@{7HH(@7P4l-~#OH|GX10^v^XEp-oi44;6+&97aZXyBg6}2c%qfxKk>V(6J%32E9@YgXG<(4wG6G=>3z8F(56~j)r|lg)>FZ3T8&Ev2e+N_G>69>ChrtM5PTOA%IGOX&f~pXZsKZq`4VKS>B}EQ)M3{eY_~hsHc#)eS6&u36AiCo{S$-q0N0(3qa>sVKM!Mq#btFb;$@dp|X*CDPk3|Z2K|~WL)@+q7T3X@vQSfC1%#eYIM=&bzx&gFw8DRn`J3A5^zFJRO)0Ot$b#~28gWw!i79OFXF{UP7IK+l#%!dI$!efm*0A^S6wZQecx&NDrPL+uUrQ=@1<(JV3WwC%X02DoL~T_5({bQ<8UB<;|%?bxDA4(TlsA=KT;Qx2>(Ebr215Dw$J&D<G<c1Yor7`ay_&M`-Hc>0&=i6um*><qioK*N{@67<pX);kw>nw2^XgF;MDD~3nPjY_dXgsQk%En=-zpu=y1>GeKjwQHYRh_J8HCn+wRa}0(ji*t@R);gO6^r?ADOZLVbJVMkh;0LBAn65d03`%6oO#h0r6?#cXIw*<fgE9H1%IIMP^&nv*mp-y;ogyMT=)`*(CPe`+}te9yM)WxAb4<>6$VW6x5DW|aAYW+cD{^o<LZx(c7vqYZODy12HDtMn-3tOlfB4^Il=RdJfRtAu!rpZcukTH{s-TtqjI9%#C4E1X#2st7=mgDAxv1vvEzLD4j5w2fb_S}~0=<k+ifJt#>4w7GO|edItr4*3v-4vQ@`$IH%`rJb6O1<A<4+lIM!il|7@n6`6*r>jec@8oxOdTtoQ{P=rFmH_r74FwPo;O)Lnhu56@kQD!Fv<Aj;;Od{v%(3#X+~4FXRpBPy6(4lAf{=>Y-101uD(h#lc{mwRdqjdO#SESYKRjF5(FiVJ1~pD1_v9u>-N+j1z2=VQzLSy~dv>4&>tOCl%2mHcP#)9?VY?Aa`t&QBkb3@Q%6DF!j`7I3cTD6FVZ?O7lkGE7=M|WcQza}LJn$4WvUN!pRs}pz33y3E6*KxnP4x@SH#aa}ZOlcs14bM}W1KMi33j6*ItdkMon~jw5;an6ByHW%!*ymH9xYzM=bkiAfPv>(RNs!4rmg-lh8V47^gHOMj5};X{hVxa#;j)$5!i<U;c#?LDa?G}@1{1P`B%97i*O8EdQ_gZqT`+#xkphue3zYbeV%AQa8q9hz4xOYi+Q$-5R^bfb}cWGn-bWHx)sUFeI8ljt;l>swG{VXnLZkDNJ~u{40+?qK|y6#2l{)kC7SdJ<!%Us!Xsg8oSjmMc6U4)UpC$Dk5~B_ZGVEKOCIP&&(PKP7;G|yU(?Cj<iTpp@^6Vvd+UN+6`PjQYi*S<f4X623X8!ae!{JS{mEi2;Nlo#Qn4W1ALH>kfBC%^Qidv&*jOpP&4`xa++e`x=U*pHGOxdBR|d6|;Ob#wa(R-Zm>v{2%)AZL51^CprFdr9Mu>~|fS7SBX@<filaeoKyNU?PY|N$uKtFcmW4mj5Rs7xuUrd70ex`auv|mHd|D*)g);u^f1(t_NY6o|_9CaTg{K|nT0W6%>Q6vAZ{Fw#Qr3_gFJ{ba|Vg;Mn#rw&5o9@{xqk}sj8QSQ(9j}%AK}>~@p@%#{Lk-rQas0ZGE|y&8w|x~9O+r9{eMQrur4Bg+&B`E5t7RsT{68F&EdQEeYZjD%Au|0eq~IuGJdr-8ASV|^0k&SE842X!o-uq64$#_!Xo3=H_QK2}fHNETW_EzA#@YvhlDn5~Y<CT$Mh1`x%C68y4Nb->m@O|=E%h=T0-}Y8iWsX~NJ+b_wyl+mLbi91T(X;ni0*$8Ow8O)&TNPmd@M?NYJs8e*^RRLJ&(#loZR(<U^<Y2hf?yT<w3)8Mc5`24Ik7_C@0<<Ml6jd@m7j$c|!$BIt`zME__YQnl?5`hJ1wjut#9#rpKAoMl=cOUCz^(nRVS_-Q|ifmmj&JDgdea5pPUd(EK<ziTjfpGU7-)K!}MRPCv?NNS0nY!I2E6vH1}Q{->Lp%)OSnQbuKk{q*WcL1lY82Y35{jdKrl%{z*vlSm(sVBCH5%+;sOm3o?@&vh4{#rK>>M@iCLRpATIM{t66NH_O5Mu*6uS|r#xSiAJ@;;RRo+KtiJR7XEeNihTcC!&(Wq4_?+y}|fvf~rsk*N<vbGnH{f?F7+H+onl%_k={bHP9upH%xuN92z|g36O`M5ups^RZ>H3qni<yjsfsCFXoF(9KpmKoBFEslt5&olmk$WNyo!gGg2Es<RmN<XZ#{TNI{Vr=PJw@Eqm>{UrD#l;Ih+do1xtC!>V8O5>Xx1@J&mjqaJLKtp~&c2H^hL!^%Pae`rqiw7^!T-1lMs4=737(Q$)dRjtobbv<hlyw%`?%f%J0QWdd0*rk{6(sz4_s*WrEvVpXV8CCw0H8kwox^w0n-B>_FI0gZ-8kvnQLnaC3tANwH=cR>)(9G`ZH6S4qg`P|A+M%qv4{p8*nb7Z^TJcpJ3@r2#oRf!_AWi^ysrd}#mNJdM2p2|6jFhwxR-6hFYc&o$EeY-)p^Oc#bb72u<l|<xsH*@;x$BS|ROSS@ac{MfH9>c$eKX+XUIuUF*roA+LNKj86JyG09>($o2yN03jX6tKO3krekhfsH$N_blfCFKrTbjktWB`U1QcvKCK$;eL-K`x{!UTI3wnq=i2&g3?(Hljvt%Ld2#<{*=Yvc9|?aNED!U8QAuxeZ&q2_>XIiOpc*ghV{vL!KP+ZaK^MO5IrqYX|XZHBAreAv!=F*VZsv}RM_t%CrAU=k(7M4J`qgQI@YSp%)=CiBaIxYi(sB^OHiF-!;}d_K>N-{5%;c%5#Giowmlu|5VK$X>4(>!!KRB5?%O;`Pg<YdIs{-;Vc1AH=UMD6SbmQKrwW9cQIofTp?ls9;gt-4W522=5{cen-fT3ie14K2@xCugQUn!49#$NVvaR^-!J)mBr(>dmSMgXaP;{2#+8K-*VhV@}h(GMalO6de5E>=neO4(&m_<2xfyS_6J->NsOqEoHv#s+nItSx|In1zs&xv^5}mceI&FkE38W4kpqUu+ji>AK_-hsV5gI;)}*nB+sy<^gQ9=D);m@p%qN^LCsJA1!>P22kO$Xr>^7A2m>7r@&R3vPtbo8&5b~4M1xT<|-upf^9%;EC!^*Ih=UNFwI3cxJK|9gU^#&0U$h)FXKRWXUlz6Do|2=xGXJ0B*x8g-@52E{Nemv5ZMYxWJA&V{`GK+3>f?~_xAdlpD?mz!%G_PbY_Rx3V{&QJpjIIUXj8o8_sf2X{uHZky6II{5I!%^w^c<B<wR#_k5Kz9PU(ilHK-4PRQQP?UY695U<<S=)@%Nh2N{9QS7VKg8#s7p+I=E+2jLHNl6-$kqmJudKk_#<WJkZYzsogC?zajOdDs<u*O+7l<W<!@<k<s3Hkdp*l?Dj7fM=a-#tcy~;Kc7HC&En=*ZIylA!Y<Ut*|FBuAE&QW!amzR*4eG=A;3f~C^a_Aq6u430!pR24d>nPx62c|xq}+2B?>rOZUcfOy`vsjj$ZRB!5&qNUI{j$AT|pP_e>TqErW!ECm|H=7aK=xqmL`4Ycy@M&^>Y<2xJ+HbtN4ZwSzboJp*ZpaHQ>DM^is!P?xQ=nx1I>RUMVxEnozn!+!V(#HQ;9m%n2Wr?A8uZK&kK=DNI_(Hn=aFTfpZfLa|(+=0Qsq!5}wGF17vl2QY5Abj*do@e(OYUi<;0w~}`x*Ny)IQLz-8VyaP!6kq-b?sU^72~TH;Yrl^jEI`B@8o@+MW=|F)qi>@q`o{{IO^hF{HNa+1yKVALC((aJImm{2$VR8m2Ov$3`>>nndPL_TB<;<V>#ajVrz3EoU-aD10S>=XKd5ROSJP#)6+278J|hwLk!s&qsnT*;avxfZIgNeV?Dml6a37<gT{@yeS(CMOqYoO&mcrY2?Uri#B^#wgQyS8rcaB{T&H0^p~RLE6w&~EwLpO(=zb+33;aa2d~R7;fbhA-JetKZik_Ge1Cj)7Sg6}PnAxV?T)?Xhy=Z9Fh`j!Zk262@IFY6_p$Yg~$*1vxwzW~i!QDFLIC8`e4C3+DQZ;~nv0gna(inBp!-7b<<HPkuNq%@HYjgPNd!>v$uNNSRCj}@IeS{4hOpw5bHZeX(HjDmb5fnBpbB8raPq0TTw%o%B@u5s`sEAzc;UwzxsQf+xTt57utz5O~WS?vF6aMXs2%#u@jReq5kepxJt&2T-Zz&vi0b}IS?I!F3w|2aRRf^ilgFG__KP~XNVpClHYaeEPS~NPbq`$m(O=j^Ay$@R~W6=p-a&gSXxwb3u=+LzaIVu*VXv?yR-I*F8fSwEQ?b@&{0ddr54W+ehi<_Y5-ZQdjs5d{e*M~=@KhT!Czd*u-7aC)5iS@%ECX;ur$p?vs6N8$8vPhuojM$_+C#z-GJk~T<Tj*ZcmV3#yFd8H?fJ(q~gH#LQADT61@m3hdA;7L4DI<@O&gyz8Y0A+|TsOY!TB{L)L`nr6OEW4b(8`LJH;romtK%lGZkN$4_cJ9Lcx=a^pz<%zMs8+hwo)Qxjo=I^(DalD2%aZBY5Kd~A=<5<?|`HYjvhKu!kbem-G@7u96b@9fm23zXibSa#td;_0tlh$AUV2gud-9wdf-P0JQNsJB>v5J6ic&`giU`R5tVq$3%=FwyeTkH{}Ni%q+pf%3y^VgD@zbuu%Yd3&{=LaFaz{1#;HKNVcjb0pwV*RKbG__rD7Laqck{Cnc7(n<@?vsjx<{73VxE>%Qx(4fU$tb|Hj}YaNiqhjPhy&pt_30X~cc1!DmwJYk(ME^vskCDheaIp@)-YH5gZVtAehKeYJ3AF$Q%Vf78wqfIsNq%92&I+&CrM>;i&~w~l>pHERto6Fz!Qz;5sfz+Ck!*{^+^rM$;USw1^c%|Ny5FCNj#39b9EtVZA&IlKWzY8>Evaez%W7Sfuzh68M11*lwxwF)l8fTC7lngrJC4B+kB?{sot*w5vOpsEGd!#LMHSJ}-USK)=FFukHh=jZgAd((X-0-v0htu53Nd}MqL*XhIyo}7U#Uf?RKCG$r9l9B)CF8dYBgmuNlC<F(ASspAPw-I7*nC(A=;<1j>vr;)3n};N9%Hu7=MekPOg%21JT9}>kp~)m`)R`^Wi#PRKFNAfQ3IPiDd#N5pWElZSCP)_3DD)F90|W!GK~`&pC6LCOwS^Rp$_1~J;V_}EP8wxSu6-wsu~7I+vh^WdF8B5662ev!5$V2WL4Q@XLWv4gNTN5>Y^!OPRg|p}jUW4L_-Kf&9o=+nkl^_Vu*raOFYq)CaY14r?1RLn?5x#YmKJ6wHg3&IX4N_MzLjjVvs)sMP)m^#y4}}1`PDF=TJy8b&t!*&RJ2z$EKD_bgNVC)84Drs;k!|9pgznc1TfpZc!$iE!46W?b%&Nb!t4qGl_jw0{%k|~Xl4x8Jm(}OQ!Y<<-z5VYmx6GE(jNp%ETF}xg9AoDRcYv^*7dQRr6jpQGzOwa0&B92!q#KWQm#-~oYht(Zj+>pE^KI>p4sAT@ZuaH#}BEGAj^w#G#Id=BAhdpTs~*s(AmK2Dwi0ICxz|K9|Ow{E4nL9C?0dg(x-<$25}IuA}7QIRq;Oxh>k`{2V!ZC!1vxY4=}7hP)6G^5k5s7ydtcudMYJpM24)9i6uESKI=oue0)@Y1N!;dri}ePs$LL&AP`*r;}fJr^I{h`(8$KV(O{r=)aNRN@-p>^KiBR9yBo!1Xip3;W`6x*la`3X5ULoernSsUgwKI<rdl#s08jxSmX=p2P%Ly@%G`|TZ9r3M%Rj*!C&q~B6cQnSIJ$-0V-irWMXHj@3lRU_68P<?vhD>w<b(POO9*}596S_ZC1wqPYW3n2T@`GC)KRFYd*&u1)ZjT5U8?I{f^XvHse#0Q0Kb`Y8}qd!6N|9w)JR|eKbf*5l#0zho%`Ux1k9`P>wTa%JZRl<33wn?{gJ1U)VJvg9^yP|1?BK``JlbdjCec(2mOR#CP9(&w!Qg@xI~0T7^4H3gn-3`RVbC(!p*dX^q8{+*k*x~E{pL9NUhq22&v@BBBP7}t8GN)J$-)=UhBV=B$!0@IggcEL~l2s5pyFx&0D&VY<_SJkLZ*z_Q8c`H@sF3)Dwyb{@%tCp-9cw;1~_t{AGApW;8zf1E6mNTr5nc-*;h4q0k=?5lKk5CKvV^Z;a_XT^n9plq3leRIw)bv4r)XfvLdVy9jMy?Hy4FN|(^-Ox674{Gyj|Bo%N-usQ;^%=OcTG&%$yW6K3hvv4&Kc8@#OIMu7U(MOQ4dsDHW@pES6C|AhDf0~u)t^T-+#nJrW8Q3?xNHwM07jm@r>px=}&iE`1NXjIGv)tkXWMaXRpm(3PMNNA|i9Nib)#0MI!*uEbZmQey(B#-O_!-0^uX#(pLS6ISTWl`64w=o>>NKbPPdQa#EFrg)PSlSB5=4=vZ|Zazs@B>s>{Z@99a`w=Bhu#lg;jCS?LgLy4p@U@q(Z*4OC%kM)YNYqEsj|M76mlge?4Tv18@wS%^Qv(p8THXOHV)&Pd|~><9>Q3;teHjLQ#q$9>KjsbdS~d(U5C*aVxZr)PUUf*gRWIVETvk(1ZDUYEu$6-pV`jiS<pKX%QJ1c}efjF^-df_B38*H!ytDmtVCLf~d5c#-4;idWIcKFn5YL(p56eF?>&dT1Uo0wm<ZAgg_Mhf=s8bi|VdqFp3e~f=#9VcrJzJIxMYwDHW8Koap{P&17M0ZukfKuF-8mj+z0M7-+K{8z#+4-I;u&AF6KPN3ySHGK9<t5ZMC4epr_OPIG9uMb;QUoUj>G3PUWe(E?o-ybzp{MKL~yLr;Hhmp#L)7-6$F;!h}(4?)aCQp9s&gm3nR7<uluJxv7d4WEeMxW)h8(1dh)y^kDET&iyZAP9nIfHW_s>*1?%?BPOB$cXjL3Jcw`sODvavq7>oxE<oR&JqEL-1kM5h3%Le5?pzhqA{5BZG}F&D^v&D&G%Wf%;pi(DQ^nBM4;r#6*A99T12ld^?*EP!{9Kpt3ezv+_qjhI8*l_1N#E;0zZ!uSMaAHg<`j~5WJ3GDob-u(c<Msso{9UVW+T4<Muc$T%WkQ0}Z>L1deqVu6M~f{RhxL>#)Uqfk8Hqk6JE#uQ-dS>&ZZy$P{O#ndEHWvqe^kjWelR%xy2+U%;ex=5b(Sb8|8?&CH3+GP>k%qzmNns0lrwhvBi48t@|_7FeB`e<o56`RN(LHU8B*-LBq#DbX<Glqy>>wS*oRRVK2=;+2kV;4hI?;whNSZ}g68%0Z&vi|Gg15&thp;q-<G`}O`|7BnI9XO==s1%y4r2|-+DA60tn#>2)@Zd?N3VvD%8kM!CO1a&JsI^4yBWX#~sB9@W=sRzHWJfcb_5aq_+<RV_3?cI!6lSn3)D0-qtVZF-rvVrLAJg{7Mvf|9uCe@u|vq8Cp(6s~-FMp@Kc7Hx_v<gf)-w%S~_+>&=T?s*9-1{{vawrEM?#XK|5{supl^{}LZJb-qE~V}d!ONJ^vn&fcGh#nA@G6q)vC5<fgRKIX8eAw}b+H>MTiysgj$q<atcqN#VF4cm3`=dvUirzDbOV7mZ92f0cBP$^Gj)LbsXEG3E2AH`CDMIqzRBVcit2P-e>Fn+XzU$~z+Rha&8~_T?!q`+$a#&}6vb)6Q-G-_wjH`~Pt%N5qTGa?%*3R{l0Mg&_OWZfr1|#0hkJZSq_J9VT=ee%bY_{N4??9!(H;|zE?Tyb3xg4njL#JXc>JeYK}^!on?H8|@rgp6viD*g??K$1J2OxKb`uQj5!Q}!tGs8N+HsRtTO7Jwe6cMk64?E$ImnHWaXeu6^6IutNnHYGFhsl11C$18p`jdPvK&<FfnUQf2ner*#DIyRO2Y}@NZjPKhAj9hf+8K70d<_g6NUi@CV)rU=@+0CY9*jJhlTDZ0|(tfiz<4+q@OpP;_(erE%kR#32uz!9pws1<ETl22d;bMhNfmd%S`dK%ZciazHxN^h#Gz@`4f})t?WHy`A*sb8FxCz8?enkF~VMgWHkJ4;me-gSs{2uy%`+S>@B$({_rex>p26id?|^iED}Nw%sWD;8VB*>JD}vQV*HM;pj$dz;tec~kaHYo4t!o8Upe7y7#=<gdu_?UY)Vq@O_4*RfQDEw)2u{>w^(hDJNV(}z!Rmgy$Q%)xI%!du4Vwj{rCcu5*~X%@deJ;3lXeb5D=%2rSUlkeQ&Vc!xz=sElqttndsw~fL*=edak*jEW?|NoB7#Fw^fqK$BR%`+v=lcvU(N;t8+yE|8L7LUWa<Fj=|f+tW-=*FB~VuG&QP&wYs7>PA6%Z`D!A9M9n+zg7ozKaKDokcqtl8T7V^2qy8*Ztp|`mY@X@1`Qot^+Ii-O>QED!wc%m6z}j*+FoX(xY1fuS8;B?V$n{~h_TPMPPp-<9q6!`>O*ecsV1tD|TZiiuU{n#=Hnno8?&Of}3@#7fZr=7T0-$Lqrn|(ul8b}bjMGx|^jc^5ilNY#hN&{9JF>Bj%10gaGvx?Gy!viR%@zX4^A!->txi~;!7L5=y-{E$bnyVgvAs(S96sD2f?f=tK<LwKGn@}JoFz`&4TF?0plkQT4mrH`M4xRA2bBTZ*7d~9i;SNtcwTCWOFMKxwqu6JY-T~Hon)@wLq*;yd0Asw>y=U49~FhBaa2Rf`3$71ZlCb(YAAUTlU(e<2;<lM!lD&)#<_M5ks^#n#deOJ5u-$l!4*nZe9NI<`&PBNEexb;rJJS96|BnQ>>o4;VI9hYaI2lT%SEiWOYPBQ;$2bG;jb(A`6*LN5Ihr+@px6`iRBm<B!)gM#O(9o;m_HqOYifw8j>H5%o!ykF=@hEX9rA({Hh{!L(-(mCN#CEV@fK#$+XO-B-_JRo1O8yQ-%LKRZ|7~Q#xWe2%|ODj$%sx!ABPb6sQdco<j5<R&>;cHlZ{3`*B&kLH2Ljf2hSz6VdvjT)}*ZQkWcLGg9z*&k`J_Q%32iUzVwoX1`~ptC=heqBSA>NsN#Z4b_bexmK;O+*-BD9*9b_|D)oTBf)`+$DfT!!xg3sJ1MuvV^TIqjqo<9TVXvW0YtTQ&Lk6oD8?i#7<64l>eg$^gyZSyQ^sY2vc+J#cv<~N##%u2*&7?c(w{%UMUWUddc>S<Mo@t!7#%FVc0_6ub<i30RNBx=^bKn2%z`pDB<X2cUMG~dD{dGV+z<!kyS*udiR0)1$Mflh7A0=g%_Szoiq$r3-<3qy`6x;RA3AoZGyyJ)S|j&ebO=OI_$3owbM&OPTo|YEtlH^a_;`=2KD>2G|JKcY7!TGFfh8e(g(TK~y05roHuTLT15h7VCw2Vci^n^DLR8%2EHvfN!gg=kuLYAVjX@<}A4dU+<ics&GA^PA9po^jr58k0@S$ioC`XrD0ZoJP;Y&?LRm{e`+nn_UHLgs>GuLND+{*4q@bh2xC7`<)^~5?ICfG{TJ{~tgb=z&431c_bUPS4Prq-e6u@IomT+UC78By%=+jf)(qAi}(S%->^KyTArK@9Jaj$ZCjsCk*2Lf1*kBCbuzCAu~=5)jpNDZ>r$i2=#Sru;Qv^1Laxg<DQ@1%CRUa_OjN{wpO2mFb9M2X}~)fpFDMT>zwXIEHha7-5N$Z06LRke^35Ir?Av)k*w^QGBj=&RSB!n%_enx-C=T;vlz8hp?ZF7-LW7Xx^gObQLgN+Sj#1X&C@FP6QlGAckL1R)OVNmtWtHf;=jED?|q}Hwb@fZYZIe#G`3k$X++m<0G6CYj{*i)yvcY)D5=)(I}E<mOmChga0D7$b*&u+2KacXh<S~nGL9N#1IQ?Z@z4(P5tCABa#su>NG#~8Ii(YLnopXsZrqa@?WK}p@$7=srr%|Kl7H@+I)8h=xfUJPAo%YHbZ<cL#lm#tn^MqafzlcgV(6uSizC@m=nZac1=sM0yPr+-*1*K@MBedk5I?Q6Kf!rMu}9Cc}o!Z^f3FXOc4J&$wh^n9$pz(hcEh(cALV>QR47UNq3w(Yf7`H=esksEv`%`G-H(QY~*u0YbYfoCl3B#(pWNxS_o&>xx}{c9MG@Do{08V-z=v}o0Mmv>VFu+Cj;`KO|>{&BK(H%h-7L<UPnL|(R)rlaW7D<0Pd;-t-O)bz-Z2MbNp%KLJ*>e-;N*639LfUUJ9r5hf}EJ2$5%B^Bx=u(Pth3c1A{Z!`GC40D1V5^Rg{65-xl0-sXh_0-!v}q|Z?H=9;i}1}?lX@ZL0BhM5LugdF62UX>vf)bdO1%WbZv{tL<8UZ<Qv?ppMVi3lA1_!ACbaV!)G<KST!{o6!A=(`Sd+F)g;_+V_!cYQbMH=0W1rs`06R(pq9vF6?YMMe&q{YgEEf1;l(t8LE^Ybn=JBqIa@1Q>3(;?4|(*=pylJZ$R&lOpdc!^e%hJ2WTtFBy^`{?&;rg0R%>!|-9Lv&ycra!vo7B<TZ8YHw$+aworZwy*MlR4}SJAZmF&df{H6^%^E||8ObPdohj%|4&P7A*I#qq6<s)5qL#rwve`f(573xy=%X#)k3Ux1{!VEoc6+A^lsOS`~@IC;lKq?5F8Z;zQo0=-NtdOwoX5;JWFjAafeP#1ktY7p|gjonpEu&o)Jo%(7rbDS^_>Ab~gFheDGxIjclEcc%r~G)_G#eUVWNbGuH~uGg;{QO4?ILlF1Bs6HZzTOqm7FO*=00Np~6AIu&`Tp;8Q23lZ5b8arpx|4Q<iS<a0Ok|^jS8)izBO*rC{9kV-GMeR6yY{}ahU*#eT#gPj*`u69>A75L;LZQdW-&&Z>CFfb0zVVREVoY*Qf8f~^lsRXJDLz+#gz$G?lYlMcKf%+~!8K!TJR4z@8+u?@URu!(ti(^cPYSY_v4Xouhsslq(-c$;>9{Y)xp-Fn18&>v%QGY)_-?NFYgy^PdN@Y#S>O@%XZn9r`>eg0aIww`mH#Pl7P(^~81W;|f07)tlfThMCfAu{?h3T(V;2PtwOzA<5n;trlYg53PZjFoC82gm2u!I)qH|834!_e8j~I_15OHckC0wOjTmeV<IUlY=Bvp^`oGADVf+azT>AA;MRXK_lSi$2ilxS^i$c&3_e`v8Ji_rzebpkURjfu8-dXw8}vAT|t6@{d6FHa&3YWPlwWZs9!sb*5y9p_u!)eDD-C}bo!U8;iVIa6^AmO=AqJO_r%2~E-(a&pmw+)JbJ%E8-)%4pEGzby&0nprbxZk32uD>t6rgn6jJN31JUx{clK1?ut=KMN!sclVJv`>C9bR;*%6!Ub<aC5xDZqW}J>zgdg;i6F4W1c7TR2uPwR1PaF?1Gpdui$UGxW$)@KkN^?4Q(}g7LOzva7`U9X37f=m0YxBCZ~gZ^7)!b?-*6{~$;MVvq=LY5H5n6%9TuXY%c9+$a!VcU!5|@r%n_uBGG_!CN|Jt!c+ICpni9wdb;^DXnartU|3mtX%}UThV3(W0dxK@&;^S?|nT12QDA5bAEVk~8Alk{eiPOhH1h9vnKFvTg;FMIxu60RGbCZsXdu`9DxqRiHcYEnvxfiBhk?y5L=#uw6O)$AaRf41Mr0ze$Szr;YLLcrjXLEgxQ?r;(XYY?Z>$Xjast(M=K}U5UNm-caJ&~6y+K3&n1Re5;7D;uTzUirgcOuXr{Fdazl#h`LR6@1_+RbR?H1Fb;2p}3{S@;n$?mit*v-&g_D-}G#HAX0s^SaXP@cDaM@(JK!=VMp&UT+|qv6`Xc<hSM2Z(6C4Z%)AcB3f@|2m35>%jtxsq`U;3-FRw~XUKu6*(6+{J_L~`D`S5l(2AL9b}Db5{z}oF0r3Su%uepTrf8}N0DG-KYiI#@lL$bUqXLKfqKLm_=ifQ2CRwz9t9pXzwI-QD+vP~j!5JoMLm2hd@6;cXGKVXRFYBtfg5(baYYqr&Oj^!iLX|$m?UMVJWvg>h0h?O6@qz45i%?$fNP~e0(l{z;?9ya(O_u~HkSH3ro7r^QF73iz@+94mmKlWTvS`59iYxNxtX$3oTy0O21oiVomLl}-tr!}U)e;@o86|D7K6fF2N9;kPzV&5HGh`JTWQzv%iqX3nbi)-rC6U=?D*1V)!gKHibKl7SEP&?sm{GK(jhGPpELeU`sS3z2#U<klJWXVI>TGnUz5Zm_qk&PHjVES9K$dv+wpYhX*Qox3q$P;l_0oBVHf%s&%Cx<K{qtuI$V(&MyNKqy^pHP4wL~=+R9qYht^Phb8UCwTG?DJ&4&17|1~wWHVIr-m)0T=w`~V#O)5T_z)|y}tkgD}Qh%OTsWHb9i#lst6G3S3CbPjbZ$5)|&4w8Rrcr(y7Qsc&h>zBn`CvwF928gRx^*Ckcj_2M0hEam0yNFp)fA)w_=l=NJC;i{ka0%gyL)<I?g9$F@0=GLFTs=roc|O7zvT}h8uuzxbjsqzktV0peYs-KXbH{heCdPoi4&K!gHY}m2K;QX=2W~jTCuT@|o(40atNMIVN+kOrS+RnFD{p}VYED<9u;{sbY^g%4=0Ag#v4BlIImMwPzPUgL)bt@aZ22ldWD=nq0p$3(ViYyqvVQf|kgP2s>rb}_chRHmeP3v}0)ATK{Ua{2WIIBKK08MCMdfUj^HFh1w9}EAU|nok{Sx?vv$8`Y7i(6VkHjj^KVbZ7l!>VAj^d`iQ2uaq(@-M=*{L=fNbc#AN4=k$pODb-Rz%9`WNaA=qrUTZ;NGf{b}nROPU{C{oV{Xgg({Z9nzED0gb&-od|d)K@@9}U9Hjuh9jP<#!6!6)(ffiVlh6uN0Q??qfmf>kz^TTT7VrWmDn$e;6Y1DtVg%=I%KvnL6qKr&L&_?F-=IN#jummPh{6SC1&zU`XxP;(&6lEVQ?gfFdsPmH(t$k!@OEk;(3~Ii&(dok{WRt@A-9_n7u3ZhIf?S+|Ba)WWNK_HE8?S(J9((HEvNwS>Tsc*g<`JjZUUs)NtND9T)Dw44zCmwc<wNN)_gK4z!hw|ngsKO2u}8DiOF~uj%;SwI{_oNTIyPW7q`X<P-RCc-UjBE$L`1?>&P5(LXD9Ar_~tL!|8^fSrS<^BKZBkya3*vc6!u3GTK8wB%tp>#|Fcme{gIRY>m*F=gW@5q_KsA-l_+2el!<?W!4-a&Qipov(KNBJKB&pN6Ai}mgNzmu)nI<WqzhOXqF>1psy8T;zr?ZJ)rk8qi60~Qy^4nVF_K(e1_hwLp~-BVx50x;qJ^DJS=y+$RFZ8geKl52*8H%^<l`OpPy%i2)JTK<pN#&I~he~$O3?Hb&_;>41-IPCwvAO^Py;amVvET^Ay%IgJm`ZKBy$=Enp(^J`*s2bqQ|IIAQr4MywP_`OVb=MkL9`0h!Y<57_?*=a%+~G>~(H*$i<$q(E<TP!y`;oJ8^*(#*$~rgO;B-}%$SC<0Hqc(S}G?`S27qqpn#m(ERBF_&`KvIS`>X2$z|Yk5Y*gDF^{$YR3jSu(f^Jv;$*R~%4mhd}oJ+h1Rgvk#5jn78S7x@g-7E=ZT5_5_$(-7F_lb|cQVL1Jvc5u^GO8p>-Zq@ZTe?)oXNX=UfJ?1A0E_OH>2^cO@7^?VV|BqPdAze!(Lu9B=t^*|k1HX>C!*izOaHhDqTPm6AOwH3rx0OQzyYyrqh$h98Lp{xVW?|XtX02*R;4969SB=H|~t*fts5YHH_$ISAYlri!}53%2ki3fr;2v{WNQmwO@BR|0DGo@lSxnLTNo|NMuwtYQfeK7Mwe~#x}<DKQif>$S*&J>sfx0XOK1KZhfoIy31>{8kpJ+%S}goNJw2@A*~OQXmDw>6FL8_k3CQs)$u&a?`$I~92cOQ(sOO?J8)G=V=y@Q}=)F%DJFzu63Q*!%`m(B*uN1-7>X&Lo1(BEja_3LLm!9|cu5o(<DS@SP6a8gQ>n!MYs7J~`vK_6e<e*Xe`s9wxWgCdeM@#u6Sir?+XvHbm@Cj=cy+G4WN;<TSSjRq}6UT9ozr)la3+U%_ZYXnk<u#-ju`cCZ;e1U3NOx=@60G@y|Uau*C&h8nM|8G0ntn!Ak~BhBJZIi<M^A+LAA(nC~kXa~8x3SRu7F$gDVuw6o|7~g;Q_Zv>wd*_Vajcea0%LpJ>mW7BI9||#vhT6VX0m@|(ye56cJ6u2`Cx3cJ$PX&U2@%b)JTuIvd!P_#(C4B;8~@BKR%Jn{=+vcY<1-PEmQ!GiG?unG34(px!bo>bP*IJl&Zg8vd<kVgLQT(Bu%gUFbRI3voptHp8Dr<=VH@Z{gL)x`F#?|?Qm#9)4Ev-sLl)IxpvKVwQVC<5#-wTlQLqZ4FH=MLCmAk4QXBkKzEgp4=$9HBtZdILLwRBF45ATpKq^P&b_PoA0Ee1Gor{A$@64!7lq2FH``qFB$;+0YM&kHLd;Z5|TX=@7x*h;oy^|=*yGSB<6Lr*J=Honsg4@Zr90ke9wiM`_hPuDe7WtP5xonQ6D}LljW*kn}Q$;ms+-C6x(D%{bSX+LDRjGp!cVujM&nB8`ZWjl@#ls(FHeAqiU2V<fv{DzH1eHe@zZ$DJ)GEXhZYq2<0@}YgAvrK<NFBhyMnjm46tRaBqeK76Fu)ACZ)n*H^TMv8I&+sQ+2*I=s#407Qc96u?zFcXrw1A;>KF$V0tEu&0qi1q6H}@1UOZ1lY^`Eio2eo<OOlqPkP;awRvs#esd7LH#OGmfu+Z?JBSwH{WyGieYObtq2g^i+wARJNMP*T0K&jE_#015O3Tjv#C}OKhHbfgifbbwL*Ce|&t%^oPLfr^NbhWThIIOBv;%c20NCL+Jk*hTbg(NBC^E{r1gEvOUqk?g~UZ%?T-QBu}!Qq)=0|(J+PaQEnVnuuX2rTF^LQ8xjXMz@llkEtEH)bYQ9ZZ5?gTMNS4~C~>iE(pPRj$U$6(1-@$?^2DAZ#QCNq~$ipR6*H!6B}!8d3A)v{=Gm9FnDDsUS%mXsrcBCRCL}gTW!vSRRg!J{%2g4jKcAkqT9@ldGYV4@Og6Al^4th!q%TqJj|EBya#{HS}%k%iDG#pThPakp0#7&n5fp%N^m@PS;17<z29~w@pd(`Ll283*oY}Q|A)YayR$ul$$?xy{s{;N>P~KbHBBeX`Y<K?OWJ%K}UISS`-N6>4WTk9lw98nQf%aItEp81`)>Y!)NVVnbXy$*<y*@2)Ad*G_8aDOA>?io~vQLY2{094eAIl07d=`mO;kL0vR6?{!uUT`YFmO$!a%6`D=%)fA;-Sr^z3;g!CjNzbH$NpIMzlG<fdYWi_L4bMbX|ALd*ARF|1TATFZNHGp&{-N$p!{dAck98bg};x(Hdj5Gn7PzeS=yfxHcd)UgJ3*F^|PPKWpUG6hKo*w&q@4WoEbjQBhBLjUkZSPTr6WEGGN*uqd`+n%JlGEQbH$Bdhv50mtFcfPwo2N|nPKk-0Arljjm$h5&ptJwx%1p|S>F#cRR58J}30ad9DJLf*^iv9(RT5l3ri_f2m=X?ziH#hN<-)-sbDqcfdW*mbrBNtNfeZh^W(W$_T22nOR|Aj&Yx%RO{Ulvn^snDQ4$S5uu}yrWThVTWXFbbvuf6AVWn;=dOT7{feXA57AlBM0b8YIb2}-p3p#_<XH2RbLC}gyxewYODqzqm2k<>JjUY0#L`jCj6viR$<!i!%n7YS!Mj`O+C;cz$$5bcE!;&!60#mK&0Uq>x(zQrF|i8G!2B^gnHq%y()Wl2a#K#!d=8BC<`5LY!_b-i!?L#tAsO2vadk1Z<_8qQ6vw8sn!1xtRfw{00!U(!F=@$}U<F)|B^6v<&oh2(;@KzG5EQbL}{0kepfAqfqZ1qq3ksIIJPtIe*lR+h>;K-9)EVZDTZ@IjIUeUY{nCpe&4EhU^Djhu~+j#HTZp5*YMyQewQefOY-Dn4F@ryv<oRtRrJGnd<TWMN{mfQiWGc@|VvywAgf42a9hct9cJgZP>*3W`Z0(m>MYu{6}A$p<1)F(FA^62c8;fR#{?o9}x}-(6!7nAZw)L9(!~3ZMIh{IBUkTrg3wN?pS9w=L(tP1o1Vn%l_@>ckK8<A%SvYlDC`>9=oFFu+98U|>Kb0;ud>)xmYo8~h&c)1SN@I&byJ1k#+B>9cIN4n?}}y<<zAy(Xdb)1K1X{h2`$bm-PvFq138L1(Hd=XU;bWwzNHYvyXtz1JUjnj{O024TL%YTVkuiE$<1><RZ5^n}?jmz~nh`TO7H^<F8TH}i)+(S^nYjqH3`0ZGeYV~<a`@1RIULT7BLo>MD}oJ^ME2vGE`fxCgBqv*GVl8B2$_Klf;bqeybUy}A$W7Y`iX4(xDNs!*MxNA3(ZYoRMP3oqpuA{LwTUF`a|H9_h$$1Ad_mB5fYREi6_tWC#Ak=*I$ntP{uc(N&rPuqMrmOaZ0wK3A?}Wd3#d3z(i82|f`9UCsq6rsz!pBoX<rhgn{4AxYDoga*f=yxLmR9d3zoc&cFX#{lnHgtVo70Ds_Zmj)l``#hgxRLb6l%6=#BxIh;wa^(>$)<ig)rhE3{h&e*Q7|ABHBG}_vP+&kCR<n)@BYe>6^8p15k-K<3Zke_XIZVmm!fT#rYqEY7;6ldCuXx_C9=e*REf484IfkECkRLIhrX(2qG}Bu+6eelcf^?CmU<I_Pq<iftv530fKyBOb|p55HvcABc_q2DnnZ`IK*gyfS_P4#<)=7Qe^VF)TEHyP-!*H24^8g1_#VqfN*JeU^cnQNIsa&lxtb4RaqcuwbGjy7>~Or@n`f-xfX=w-~}<$&EvojE954h1A-pvSW}Bqqj>~|)}tBZfQ?lNmQLq2HlfleX*N&8SP#^;C5(k-17R9u1yMjyRh2Ud)`P)#GUIj}>?%f#vD4|KHY`Re24*#VG)Jt^c@X-*K<Z#q8E6qhz=HM~$p#P$iq;+o7NIUn6oV?499v85<j3d^IVJ{&)GPqF65+zZfrW&kgGQquMlPwLI1rgGfcGl8qGGeLY#`+7O8BpJ^CtH@rY<)Vs;-tAyb|qxs%<GrE2Z0EDlNA!HQ{ykb`D0d!%1p&DX8k)DP@;oTbR9@<=u>-)2AY0Ws?MbzNx2NXa3I*A6td6+eY<Sb!t?2E4!4H*<_J`%B1gp_HB7r;gl1F)yll>ue<$$eJdmI^E-2{v3Ftd7fc&~foC;p!U{7Os=lL!A^2j27!@=SDS)Cp+kU1B3NYYFD8zNj`jk64KYJU1aNdQ_J$%|<#VdiM>aeg7E6rgtX^2vovM}N({&w6Qk+@_+wRML5)NyNn?VCP&fgGwV5e}wWw%t!3HpT&%&!}X#8OGy)9<wk2ARZLT#L;jt7K##4-F>7X$rMbG<-<rNBu+sUL>UMaC_pd(00RI35CDJ+H+>V!*y|fg=%iAFloE&g!m#Apo>WmRvpYScIyJMUSnM$^a0@GOfQ&GT>@YXnYti-u-tIAFo7QTI_cMYz72tX08YKsuth+jPElg+5$U(YO6549eadYzs!frTBesF9CqK`P|MH~isu1{EbNDtU}kTx_IvEvpL3q>4Buvp$R@2}BNW7OWJN50+SHp)0oqxBp?59W0OCx|}3N`kWObMk;VTf1RS?~!06fX#Y2#R>1NZ!04Oo#L5uiFwQ-quFAP7aaI4o#6l-2HHu<)<|yTlVf;#s}(k}b>6+|kBFBn25|qzYb+|q{|t1?7h{ty`+0-jM>x^NU@IY8UC$3uzUfiaOJ<P3RP;C7b<1X!ANgmr3J*9$%tY`(+EM~j3))b*c0(pjI9&jwcap<4{XJe7PKwJQTD`e!u;yeU2g((7duBI<@s|F>amfwR*ZSC0=VjT}vU8YFV#m+;i`!Y4WP52AqU|JW(;-U_axMVO#Wl{3BD-J#cuQOJd!b9|Vea4<&2kzTrGeRZAQ|bt!#(ozP&9o?lKrA$bHyV;nhU9F^VhBnrllbJpEY&>ab5?IFxb+Qdu5mZeS-77mX?JGxA+m4_(y}g?D$Yv)$pr@I9PtbRRw$2QqFgj;=AM^AlKQ=FQK*#?gc+NB)>r+T@d?dqo{|LLwo2|qM<5Id*p1@TdnnUj&xC{xpb${e8`NM?4vG`Y_88@d;@AA2ve&?F53<NY0@GloP_kf)F?SHJ5ZBA>GaW>yB$w3W)bs5K=qr%&MczQW;^N?&zO_l8^}a>n1HqEA;%U=kE=VEF|MP|U6=Qn(R`LfPD1J4C`wJPlKJMO2>If`#EIkDB$hX7a@V>&^-8%OG+SnT+NLMp2wBEIOLRpQ(1Q{811R9YZT!26<DQuFdY)l9Xa*;s00KK|dw5#GB$e}nqL-l}DkZ>Q46za_^r>cqk_xZ1Wb<6#a>L5w59^nItNS&|AAm&*0{6=2=FE89pH%1B5ID&&uhc^^6ZbG2YUAl%YaXWb5G48hA~h9J9W=#u{`;ipdZhBL0g_Fzzii`^S6a9I-BcKns5C(6|Frj*>_{mTR1@w2`BCN~oY%z^7orE*-;>u8FVin<_=b4uNc6mxitu8NH^mC?^FdhGl)|7mxHQ|+yS800Y5CG^Sl(dmS)*y9@L**K`N*Q%*3x8a0$R3yBaYj{_wp((;w&u7tA(3bi(Kno#CUpDW9Nr#r_=f`p_MiY(dmA20k_*0p>9<WsPG}L<*C?DIqdyT+2<S>oVh=QT4E?DXQzx0Mo0G~P1;hm2ce13?z!qa%KnDOeDGag<lTj*J0=+2|8^4)xxPP^C%bLavU<*3$Th?aMm_)wPLhIp&DMR|)>)<iUKajZGQBMSt)i{{%ZcGpw;`>I;(>6rf!SsWC(z=KruSF*Wim5`W6Mw!kM5v>%gw~PTaa)-9=)QtkBJc`E1}~!gCqQ3>Bx$efCJdb$)MUU1o?pn`vFg|RG%Bc#3kUhV=e0LS94^lpGt$0?0X4Cmqs~r7NG%S#i=Tc>}3`MEPi6aRSkz)oQ2u((ustu2~({0&lW4SDZkZG#^@nFqbt0BMsl5~m|`|cr|nM$rKKDMBY_I21LU71V>){PtiZV<OesmsBW7qS&G7azObu&vQ;G^?e@~&2tlba&J<e?7jLVruIx-l_;lwldkaGhPo2TC8xJ__LF?-;TIV&LKey9Zk?>yy;5%9u0+SQ4~IqeVKz)2c`+0ZP4(}MuU^;uKXOvd%GH5c}9W@pJv?5zOoKan=dAm!0SBRXK3#2vY2r75qXeNDAJmIL*b*%h)}+htnc7ihk3MWid{cGNWBgZb3%4<GEYa%>2;<f>M1X#C}{KqN1fyc{d?YM|OJkE-pmYk%q>Dc3n?nB}!x_s+g=4mZ9f$~yyqydQThQHY)fF|diDjQlcJrl@JK1HRg1dGG@*1AQJ(n9&<60@M-(1q4Na>~XRM+iX`V@M%-7l)=6;QRU5%Hht3$xUB%uL@_+VG`{+3a^QgYyS1RT+5E2lQ??8|cyp({7}&d%=po0jPkB)@Iie-Ld;YqCV=wHUVaa#W(om!`*=;q{Qrf1lPt|=KR94x5l5(`EW<(n->zx2XT_ETQ#S4$-S)h_~L+rwNlXvdhr5ZAV@6^;BK7j&N6H0~4b<HI7e1e~&w$p<@8vf|dh@N&Do+T|4=qQjIu);sf7&QJg0SdDj&sym}`9R?pyoz@G*;BU505qrJU0F+qXAtASb*G0r5AS_@V^kioJbW-L`kZ@vQ!yay76tv+hBj#|cROsN5X=KghO94F%H9v^I4Z2}og12hwuGSb?1aQmG31Gt=NydWc+b>JQq?zdhpnNt6T|=44a1z-btr*j_b&|$JN=H~PAUl2$jJHNu~Z~6QI-l{(E8jfVe4l0vi0%uawD^~t73WMOOL>K$V^7q%@el0BmqAE35$(De75=~7f=asiP1c|uX{-@u4MD*5P^MGpxMd5H@OCIq8CW%6i)rmCf2ZP+T`d4xW5z}!77{u|Cwts5kIKnCC7XuiXI4x%jh9y9HY7aUktZBGu}IrzA3v}Hx6GpF=6D&kv}G9Msv`P0?qw*@!fUE_P?QyDn0@l9<59UR%2xkAKqMDK4R`lZ<=bTtTC_|%I@!3#0oxp4+#r3QGe=yU6p{&s>?esq8ZCkr0HtNJOMZ=uzA(w4LB}NXV3d^2a&FiK+y^YVE`$&Kx|-+>YK>f_6Iu3%5p1kXr9iZ1O_0AIwCVVkcOf#L@gR5@w7iM8*|SH=ck$ycN2k(`1=WAt;T#+O+f|U6$d0**jea-lQts844%F<6Y#JnMfvsCc(d9K2!<3|&!Yo5WYU?OAgYG|ko*wI%bWxV0r81(PA>n|v9zzL!lAdxz_>gTKkEgrR8``B$n@_OVR(;hPzpHi+#&rlA)njwB|{Ty<&N3&)yh|K^#V&Lq~wIYL8AtfZoU13$+z8t(Th4JM?OgViFJ{c7AnaKTl=Ct0e%b>5@0ZZgZegrWC?{M>sHGj_3Epv=6<q!bk-$JHDgrDa2d#?%$-t`MRKQ7qjo%I3Bj?ju~jTe7a&D0#?{XymqqG@k`E3E1{$9*42WXnpEFZpoh6RyL<da-cA-uxY0i7EEwydyK3_vV0Sr<FWM7;f@L}q;*S)M3SFjE?!!Oo?+!Y4*s{&wyfjL9=_xBqEsEdjBLKOmj#D8>k?ge=hM7ltlUgu&L)Y!)7N>Y0kBzqH@!zi{b;8r!HN4NCEM0h_4wVYZ3lY$6$i|8mKoTKK7Aw-n_#MHq>)}%v3E!yv`*mzei3K&=Ee;Rt-Jy|6H-1>}B!ruh;sL?m@?K8MAPrjk5EMl%<{!he~cIQQh$#5~C37D+JgwxmSwze$|$^yeR1?bGyZ`fkEjHjk+XF;Y^!{V{^>GM`rdemgrd!PgxgV&EOs%MZ8I5sltRV_seAt&VR99fDQev<tz3Jm!)I3^n2!8ssExqunV2i5zkh?OoWt4>A1Luc+1A;nXGVnju&^36OeYO-7_kru1MyJG2KtlsF#^%f+oRKW)5!I7>B-?yYm1<gWLSadj4_I|)}4gJ$WuahT?=!NNzMS!*JN)b!+UQ2f@jyNEqvO8mY42I5jjHibY!tm4BH3rd8Cv-M(UqoChXyAM(J`0Z;3X6?M3*v(JeJA}u6>}6vPC5awa}2yH$$+2B3n*M%Zdirln|{y|oFwIIc3S;vW!KuS`cU}k0jc_TsCg<^ZRcuglLk;3;&xbS%kSlO$PWcAH}mtKZxoUVPmb8|m(l%j_iHO3zwACVu2+O5`was#ve~dQOsT5<(~%EaAU#RcV>m~T7lKN1&&etHZF@z%P|8P3;}k;kp5%f^yUxbedB@7LCE;gS6rYS9?&Omx5xCI`wR_Ihq$Dkkr6j#l75;`e#6R^}XHK)oGy8-@w}Qx!T{)6&scbpbK=AAwhbU1@i$Vf`1u_0P00ly97j|<ejFA-Cso)ZVGR-?eK%vNpZKI9uhHlwt1zJ<q!^n@5-KmEa_Uk_#I7=lQW9R%zc(j)f@H5xL?n`1Dx<9<er!mOLnC~6ewY5-`bcWnVBp?!q;6D)8|C|Y#OtmJ~tU2E_5|XtU7)Q}zLnD)9*a*c{@eGZ=2vJOiRT0Ksn!At5sEjh!bS~`#tA#yA>aDwuACeNIT*9lTYEdfR3h4Y_m-|m66*4<j%}q}upUz(fLrdbV0ot)ZsHih1lMy7;0Y2q}Au9uc_&>y|r~FZ?AL>8^Fj&X0-ES&lP&|`~u#~HH?OAHJYUByPh@E{n4+R~(8uyJDV?U=rm=Qc6sxfLEJ;(pc0`c<E3a6ujjj2BoJko6G9%3!s@Zx*~p9qx`-+ntN4*ybDU?^K^+BwR02rMW4#B5HA3i`TZGF9*|u>v;ZFbNLG*J&V{^oTP%YO}H&Q$q9n*yhm8X@<rhgfVqTNWbb&`e~do*WBj{>xz(EPl|1&g$E(iez;HKc|1XOeDb6_>)5ZcE}i4@gVxof(U^}?DNMjiWGTFju?g+7QoTM+pU~*VbpJ7trLk~Dse4mYIA$J4hKcD2R7cb2_?x6s6Mn4IMy(2rkQPCS%P{*iPWmFJ<VHEHLZcDa38=-uC%QQxRDGIg=b7IKb+5)>fE!u1ZIGw|Vb^>R;(Lt$*0s#Y6*0EV$dWWD*aCV7v)#{z{63qvh=1&Wy2`=bm0@9b8d>oNc%+R!bM8~I&jlY?OB#WOM8zkQmih^TM%T4q2tc#_DWNn+8;T{jLL159=TBMh2KNz;;(pC@dXREE=&GpAe<w(S>b^PsbxxzD&I7DhfZI)pAi7ISXs0FijF~veaMZ+oxF}Z6QDE_W7?mU)y-6qdJ5Xm41SZ^9`wK*;JaEZnT%l>7@If~W0SJw9IqwM}iPP9ZMZP!!Wna|BKDF!SLASGK*>y5X?}Tx-*mU2~5nEMx2`ao3#;y_Z)}Kh+l;vJIxaqwKr%&Gc)nhw`X>NE*AAF-zGbq8Hvw5fYC;H>JpM)#y#Q1xpn3#0UWw!wf!)OY!@x%^DH4&*ifE`R^c94WbKjs{}t>jO_r@6rEqfmCN^<myQKrGq;03_G@%fr!jYePeufx6~4Xa!bcn1u7=T9(=ni3{}>=;f?6#WFuBOv3`&Rz{s{9)-Evw~~-`%~;IhlMH-%cotnZiE?}zwGhx=ooFN-Lsk-SBhDfo{}>M~^gtC(?$*5_VRw{c<=VSvUTo!d$w}dYULqq3<R$(ksIHYuQAR!3)WX8OLPX{VcfU?;!m|a==bq=jK$uKT*sJ@A0WPE1{92@xCYmZv+1`Akd`%Tde0GWB(+c>fUEzVLGyZ4+d&M}uWj53AHh+Tad_#l)8t2(a$5N4p3_PC*_&+w%H664fbRjkZ8;n&j-3Pzmsm-Qg4`(*>@$86mP3J~4`p)`<%oZp>C${Xa1g>3)$cTl7wxP%wm^X2$WInh`X2hmJ>9pTmr&ET^O+^oEo_r8ITk+F`JvH8gJ@YKJF6C??FO=gKG=?FY6+4D}qH(?<BK|p~nqxWomFVCO+mve*T|NFzOsdQIF}Y+9gNq=~C;psSFT@hDq<$Xa2QD$V67g#l&*PB8F<QtH!XR;91&@S7lD~?#s?(E9P-gmbtb{0GQHCyY+7wPQe@vcQWOcckOd*zHtVoa4&zi-Po<w|z>nx$$X~;#_Uv>g2CXA8sI2newU^@)90`D}YjIE)QjcS_t0Tsb^k<+()bZ#|)Kj+A1CS__3DK9STWd14ag(?n#7#QJ!qGKvPuhT$CbWG?`2q4r8$~a|s9~VQm)zlC44sMbp>$(Vhf^|@cN);aXu8ul8wo=0d%jHHQN-KeV^>x7FNm2x5Awn^z535Cfy!={~h|zOB2m+8NTchr%6HwhI#Y#*|O4)(mXfa5R<fo#IQ|QVH3NHf2bCt93SjM9e$w?3N5**U&dI-e1auT2pInMGdZOOZ@iPLswUY>in_ZUw??p&<Y%m)`wSQR>|TY!vd5P0R*pg$^AF|zDMb`X8X9HA73uYt1xGnf77{{U^hv9U<^99trgv?!FEgx)y08KkP>9Qthsp#wO;bd-?yr=}m$kdIjjAJ|St?pd3LwEt0jlioWZm#F%EO^|^fC+ku|ULCuX$Z0u$ft_szA2z!CXg*!N2r9IEG9G#=eppJ-ncQYfLg;B2*UQ~3!3IT?dEvXrLK{5G<$FU=dj(<F36oY{UEpk*0)S@m(sC@R(C$g=GmOdIj-cWNe**tG_MfHcNg7?U3_9HgCWc!WJ_~fcAZ^WUzHOWYrI?ywfYidziN&TL4P{07ZJNW6$hioemvqxDr2JG{dP$WvaQB+N4@ARS&yy7zI|Q@?sVTj^K)f_}Ufv>WGSR!oHVyOu$b?jsz5;^H$orCWP?`W11+>c^BXR8~I8?1-sjczW6?~Vm=&TS=Uxu!Q;3^*yDHjuqR1I_3|C!>00N-OYW5U3Wk0ljVhgnhK5`u`H>wnMwcFVj>A%zWZOx)q9HMo(n=s9|u{vE4I4a=4hqL<bKq_XZV|NK<X)u6@<Y_gK%vzE?dJoR%DFFGD-P(eIGPzx4)d`meJL-O|pqx6eGTM$k))j6)aV^<715|4KVQ?bt6h4Ar-vr(nr(NDUz`!mHrn>=SCNT1j#r6&2HK<~?m@|;9aJ@pRUT$LhVy!9X`-c~E^Hk=S4Oa$sjSJma@v$F|tSHyK1ARIwN<rV3^b;tY0)Yx!~ERQ<9<KHBYarvmAGn~Gf``U`qo+{oZuw$7(U;trPl0?<9q}t<6s6}v}Lero>9)*;=HCp@3V-1_v<LXqh6-)oUJnTuR?uL$~h;1C8jHxiosg@|b@vg2dHTq7(0^T2@_)^w_n(C{aSi#44)BjKxv(?I?j7J^?7AQ_P7U~#n#+sq|O`Ag2P~3=sEB<MP{$}~Bmk9tiR5YAdMb^ZFqat&dZ!?R|&nTKbqbo;Nfo#Ue(qAKlabBx3Sy6D=2{R%bmRN2t;XpJOxy)A8#glBjp^ZOx+bj$)L^3eupVsay1inJdr>TXGI|sh&W_^n_O<9P>ld^*?*0u`)E>;UoWUaSH0WVM%IYduvSADNa?@)_EqYG={irUn%Q0hX3Y&IM4GPj!Y#`l8uZ8-I&kBaL>cgtryO=?~58drG0OBFIcZKTMODoE2uMneYs9{-=c1e#H4rD#^(hq}uR57<&{p9Pl5?K5oY&X?)w3}tzs-1$p}DK$CYO%}W5q}w>cszx1ss%K5!qUeJfZjOil#UIo|ip;bEvg!|q_`5885QT~p$@*#2y5B>Q7wr&vuHAzo=;>P6t$>%b;F*!N4R}!-J6@x8t}CV*8(R1`CPG4WgQ?0PfJgmm_2h4X)-_lQ=@H{&3`8>3u0bWBdH;b3LQyCo+dRjIY!*NmZpYE3AyrZg9ID1`ZsRQKexb`aIy3o6AWsvk4gHjP`EQBmf6MbL`jrSt8`kQ_q+ekyry49m@h%#50%X1TAf2)r!@f2U$Nyp+^LK=W@0(epI>?x18r@$BJq?2mluIZ>L5BK_7C#UKch-~ufN^GaLuj1S55&NO<J?*qunc78u&Jv|+!vDdQIp&FYa=3+$m}1PZB0@Wud@mdok1#0N2Z|`{Tn<0KCz;}yHSsd#`I+|m};efq9_>{SENN1u(ugR8oB%xvf--uX3faUo25;XZ5gB5;%a=;9cka^13%naD1x(sL^v}xY~U8@X9Hh9GxVf`hWm-DB^l=yHw`W<|HR`K@23jxIuJ-RsDPp`ulKHbl4Lx}%&sc_0^%t}fTrby4UNUM@~E}vKp#ouz9<^pQ=xH@BJUDmTt71)ETNBOKDp`vP`j}wdd95I-Lof1@-CJ$PUT5?4AoaU;dNsG)`K<|ADUMoIHx@#;M7FVJm3NG%j|5?W<t3=v4(rL9GBYMSx7Em<}V-{An0?P!5unntOg&ruA_Rs{g@L0>$6iq34>3cfFgkgWPH$3u^|R}slZQjA^w39Acfq35`FT7rYRNEC!u)WWu%*kt8B$B;J=oPg6Y2`Z<F(6W<)}(18N~s{0a5qtIV2lfBh$z@>n^$dM`CqHxFWM*9Kw!KXDgdlxrdku<LM2>|Gfu5T?WV-Y1|{6}2F>3kkyV7l%mIVL%OXL#>2Zq$tGIcb*vEzk{TL{|&ix$0I-(aw#JS^mgEpEc8gJs1&MTMDwCsJipm!#RL`Fe@xN*w$&d+<c*UTgCv7vHEJs@>ZB{|?cgA)Ai4O){|fx#yU)s+;b(cB#Gf&&<oL4<X47M_#8B@eZx6K#YU73v^#jlM^-N<}1L)(-o(pZt(BO4VTsB3VYVq=6K0_g;p(SMb*||jN@r5_b5oTO+q9*dz_e4l;Zrc^GlZ~k0IJ{p2FLff5QN9sON4I%l{H+jw1Z%=n(V2Z>-Xz|Uijgj{5;g=02vI>^*9PQ5nbi_@VZsQ4e4<j!MBi3<ig(2Dpy<fKN89nFS@Q?t`jpnLmi<hhIkyr!wZ%Sl6nA|Uo`vQ6_(<)3{G1`3mNr-Im7L4SHJO!|1DlHl-zb0WOV4G^;R<e>Ct!3UE7Zx)&Gx$~^?&)!&B+V;?iWm~1!bfyC=?Lkm90SYKM2tvBD;9V`Ddz-eD@3oP_z1fY1O-ONiki1Q!Mg9SMY<noH2SZo^|v*GvV1F<V00631;oNY3r_BavI};H6e&Mv2E8T_T$>lP_uStfh5_3@l(n$g`9wTZQ@h8_{^)7fJ2bwP>nhR+|9JHu{_^N*CpVrJHm<hZ32)-kP6bVCj|`WnG?I5(uiujn)4*9t-%@cv{p<mXqF*~0yMN3w~Jg7^EUZd#Ojo^ijx{he0?9Gv&0U*Z`*SYcvdG4G%qN#Bysq@Uvf|Ust)bjq&&tg0bdYI)RtG~{AfcCZ|Hl<r2RD5bpb#;{Z9D2T6C*1vRAwjlh~X#_U~11Wu^cx;1~<+8L;e9hPDR-)~$i*iXc*<QXlUbU{C<NI9(zdj)00hWdIt6af_Z5{+BOFU<Rc%oQnx{%t)dX03kGY1$qV~FEh53^r8U`$>JjK3(JG9z?G8HZ!7{p)f>)c%%|p~YrHYYbpRi_0=|_Ba%f)F7Jy}&QS%VvvjD#5Py3ChN9K{+bkRW&@Q2yHzkv<Zl6rwI`kWfw5#5X);c47`7`vP2+#Z-!LMT4Zr*H3!hdYn)w?ezQQEJ8(+TYY98)(19)~k5ePW8kFQ?!=pKH~RY<(oc1MwOFDk`gLh=x&FmA{*!AhA9d@Q7%`bebve86!S8~zAo=J#kkkJWZMZnz7eD}xBQdszt?1_uZ3}cwb9)k(~|ULu03W>+1UI0LHZ3t7Ld_%P+O1{6x5xRB%Xh!^~O6}8Z>uy5ODB^QqO~r8iKZvkrg2Hf?!U{BY4oD)zDRMX63u1t%~P+s2!&$sErnUie80IIPPg&mT9wmYsY%pFzC5>$8ZD7Ha1W^MR1De(?|(`Y=9-m_ikJtzQjuq6*Qxy?rzpc>iQSkv(4dWKW?F-GXZYCx|Jak!>!yhY$QN`^Kd5DQjB%6sNg7X7aC+8$Y%L#t=_KrsUPjr;G_wa)}NRKtk!vfUX3QXAPa+j_Du%kwm%0BR-i|;=L{+^vYbnRZtweQ)&MvWR%Cyv1w({$m_>E-0dQJh?~Kb(SsNji6PBPFW#D8+GcB-Vw<_~1h!2N_cmnFBuj5ErJ^6V}dF5Ow4+?-och9xEtiZrfV@h@PYP&e?qvN`F7FqngOl_fn4yTWL<Ood`g)x!MMsL4d%($fR6OcD;f%22@NmIM96I<ceD9zp?m}vo)cbN@GKi=1{m75qK<leRc!80u(T=D;$rr`&J;hsnG7MoaZO1*V59DT$QA5qJvz?PFsSU^KJh470G2l8e7=zFfbd>ln7e7nw(F~4<*Zg%1c24IlKcs{U0m5;yX$29YgeskRabE;JM$jR~A)7h>00zr;K|KURvVK)3f`MdvS-(Wn#Y|zZCg45s8nn7?ziM!*`kgEkwD@2%5=HgR!wvG%YZxd*xfH_{zpOyc@XfoX;AVRb>6`M0v!W+efZiq4gxu6mf*C-}7bbUQIaq2jKH~iY(+-3U<7!HA2x=k+|ffh_wST0eBOC#Z$5Xf&!0(K|_*-h|<&sBDGK;E06c<6=VO&d7ONpax#WTI55cM;i+UJ%r*yafkW$@;}j;3lE=jLAAwjHy!X73hT#(Qbn4_K(ss|LAATa*y^%e_Md#@P(A{1K^OteuJp-Z`y_-FAZdT+qEvRBfx=+K~v4G?93Rq)IIalYhpRz7rAO})GCO&0jZ%d%`_N&Ey+#cgM%>QD&=1(1{M&0(;m)1c#RXP0YO9Gp^d25>;Lu5nF!utM=sR-gNU^%aCl{D=T_LZZeJl$^$7T?+C%WN_8r&A5>umRm*+tUvG_<mG2Q>iLbI5&l|ZWPJoVg16Wxhv7#CF^xmOwtr4YQq;EuSgF;trpV+K-ye2p94Y8J3ISt@*Vu5VGX0Yshm#@Waq$E{3@+PuMU@jRXed7Ax!r!XR;{Co%`J{p9xGBKGUJ;zDEUlUt-lpQ?Eu+PR6cz2k|k^;vb;uI!n6l<_vW9*MK_A>Pk{ydizx|2xq>=vTi!NwTvdll&0<`LwSy1*zR0-w8!dfXnbSo=8AD7@Je;F<^$Nq4uZZH0&ce=46rP==|f%Z>vMTl&hng8Wy8@3jNxQdZn7m#6@al*%1JfFW2HNMIuBO%oST!Q&B9DPMdObUX8h|D|-?0go1e6y+Pgv<IPqcgWdF8UNv<Rm{0?!+_BJ<<gpVHyViKy5P4NF?u59p%$b>m3ym!6kw~@y)xMtAO@&4&Lgqf&C;wgI!N59QlCKqDc5Wedmyh|?t%`%4ZD`xX4e{s*F@lK(O7><n`}*f#oW>!&=|EGA;)XP>oy+154|_P&Y2FU$_Ci7XX7Vc%^TyccI`$eujYreQugErvqtlXU=avr7B0)#usIV43Du|pvQD{sEq)u01s~>Y>I~SX3yF8b%QdTC75I<=G|^sddNGoo?(y&;VSj@}>kJ9>aRTu&oZw<q9F*5o%!`!onDLP8=Or;114(6yB6T~Ky35DcygEBtWgV1jwE*{2+w!GtIn%5oj*|s4p{(4xXLh)9bZY1IOqyA&x+XXvn@jg*dsn#K=nZRqszIXwXyWdVDqsgQCkXAa|J|wIwq49Wi%^R@dKjw*I9t+>X2f3|?*9Vuw9E_?{=_k#LFD2q+(Y|QZy9QqH>y$+q)XBR;{H(of;j8O2M~|Hg}AH2xz2(zPPV%puP8{ia>m@pWW9*tJY(tq={F1rLFv<1dRrxvbIrxHYaxdcASh6Jz={48uZTY@V{H1`X%Xy(N)vw&G_}!^o$#%Y2^;jZD%5NpPlB+`WLvG^O(gE4Bj<=gB6S(46kdjh-7*%OTA+L0FHQ}qp*G%v<7R9bD?{-Ztq*;yz5&soLRyzI4^;Z>M9SsCo)$A<to3Gz->6V7(Q)c&qTh$k%sha()B&WjNt1(Oz#?y;B~&&wDy{M%Vbv$Ea4|d9Xy_`=Pla=6obY04Z4LYrhGyPYT$vHY|8Yq$%2*&=Z64`k9SIiGG~Lch=0JiO^m=O_ES=(sw;woRN9PJ2ZRYlh5Nkg-^FqdE7vN&56)q6s6KQszH)#h+-k+^g<PzH{Yi*`>8i%1YlkPXX{v~|O(-2@1BP<(fwgNRTf!7>1BE3#o*N}fT)XIQXaLE+MwM~E4m~o(w=DuDDB*G+d-qU!ze`kjfK=F0=RbIV0e1=Bi%@txkr3Zue!~v>;h}aVFT$9~4lx}FHFpWS}M68&hwy=LhZ69X$txYZ<eMMPab>qDM-UDv@MX#IuA^e+ZFE#`6J9cv62|W(atZ(KDKvniCm_c${V0oRhVo?uM0`i0|$Xj6Lpa<SMbxtYwh#;lMGEz_pRs|zI4XRcZ-$z?YW@O_A=>mAsFaNukirOm@8>cj64|DFDR|wpJo0^Pr`Jfp^sC_TU9s@H=pt`ShnM3yI<lZmcb7lgrIuuGRxWyS#8KBu8*jI*#KT@W#xSL<OkLC*-<nqb(>+0b_@3brkR0!RJm0Y{L{4y1&L?UbSLJ0;vA_m1>MSEkCN0ul2lX+og&cU5};i^qw>xH0Gw)VxOR=&d5{xqEhfGvhEI#EqAlK9>R-$V?zu&^P#&5Ps8s^}}zxGx(M-Q3s5Km~O*8oTc+<Iw(}#R-7TrSi%QwLK4td6CiB){rEdA>PQX^x;+2vD=L}^3AS~Cyl5dkYR-h)_`xs#~OR5@GHQiYFO^DwN9km#{n%ALtVXz6_bTstiy}yY4w-jLqzt~yfD5><IT8)4!Fw@w-wJ?_>3QIHipNS@2*+Q$@|^pBQ-YW7Wxx*qCAcojPN_ff+IGYH<sUBr%4k4I{tzc{*7Y`_c%6`{3*w(x!WZ2fZunmapGtYEhR}g_PtNf^jiL^n%gXJEM()!GR{34!D2U&y2`gXPu^=r@jN{nki?&o2`;`<w8BPk8iEZl!Gwl@5It~k(%}r(!W6qR_>VHeQImNJ7>{?t4rYt?4pFyoR1T*WeQ)qo)hY_Q6*5s)XuhZW;KXEQdhWkEd65gr0pmOB(s=u-^F(ClX%5_KrZ5J!nr{~07_eugm(5Q>&k?%*5*`vWFW$HFD!FFN7BI>6)%^8``U5DAy6IFRCWnczAd{1Rs)Y7_VH>os;khY=*d^X!!>lh}Ky5eD61&Jt{gSTjRzYjKj1B)prz|pNwMVbLJHXq1KN&p-jFKgl`3@{7aw4->T1f9QD|$xI`?V@{m%I3>bp)*>L|3MY-as?F&f^uW9U|MX#UMwosEhu^H1PN^8t=Q0g@8J7#c|hzJx(>M4gd(1V=%Sphp4A3J)Ztca(JEB7mA@&f{#YB;ywY<=0(@_u7nU<ex4vulh<&vz~7a8X!sUoM1xxGWBsS|%Cx8|4gM{7(JaT;2YWgIk-u4D%GJ11Dv&S;q9-IqS?KRk?8P^`>DECvQ6WVR2Y0I%Px`@UICe?LBVLn|j6ijBZQyBY3N?%7y>=ePq;9xKE+odw^`1mA{aPWw((b$?!!|dFM6cKDm;`kCLn<En|EtvPe&T>=J#oubtF!!}Ykpo_R>47#f~_LLmbqiN5N}8<PrA?)kPuo%kZSwOgmFbv1Redc;)4_1?xEik5c5{Haay{K>zoiDVmUd!@o%(W$YxcdGP`nI%+`3~C0GhcxZ01CfuLM0EWU5?OgJ7x)?eAR0R(qYVWM6)(7+1Z|KjL1UH^?vWIpjp(kfqo&&=B04v?lNK_K2wfw~%uk&4I6sWIRYi(V*5k))&08Mtsu#}ldoRvjgSYFA&T_c4X!6ui7;z%-Vi2cmz<Z$LJEp+kB#C7xjsD*{oEz1~vbpFMJ{Ja+)6Q>!O%5Z)=3BI?Q11%oC=EGm*!S+<x;2rmb&g3`pmiDVVXMMRQVm|I>)aD2SXL>wNuZJKCf7l!T2GxOLqSZYyszD8L3#S15E`F^-{a;=e<XXtySde-~zs<nOeVLVhFBoOCwHk)=1F$2)bP|YrC_GD@^jf(A**NRnC5Qx3xi5$c56hR82rPtwApQJEZMm8Q=?Em0?fo}nMH(Zf`MlwxV5?ufwU`LUT1nB|vVwX&mvR}spkT=pwn{(;XK0#|b?hmAf+2<g_J%9;>W9Pts=LbU%S<!iQ-P^7!M$m(QfjR}w`h3WvSZYS0yEfc?d5s6#)4uV>Iz~iPmD;;!Acf;%D?bmHUrnhv$+u&$`F`fKLouJiX(ObUga`}@K&5wb*fN@Za`It|H}W7DS`flwe<fvm7P{Ln0TUQvR}hjYJ@>XoqTi@sC|dLsD6AV9V6;h`zZqFhh?FXZ>Oauut|%TYj5B`4LRM2)wCn}515>DM1{q)|r_xmCFi|vQtOa<}pzVW!HtJXqA=eC=Qb();C1_gf%H_DVNT_<LAruhF?)MCQsS{Ju=uT97Coi`#&Q$&=SMfhng@HgMhtZHyQA|_}-LT~9J2P))7csxoFXh*88UE7QN}FNf_GM{QS(k6BrzA*MgldbUiBH910|wnxD7%;ixli?cg0>fCOD!=zzw)u$<e(zuI(mGg>rGT!2`sCngmhYL3U`Trk}UmUle2rHKOhM4>(rLV)uGTli2^I-%JqZDa>w-q@})9@VI(5Tu?gMJK>j$WtT;t{oS^I?id{MmhRaj07g1}S0>w?EqES_egN>Se{hIS9S4G)I0#y*}nCE!ZSDtR8p0Ox|es|O;+oT|LtBeQoEIjA!DoGyM2qyIdgNv3gsd#C!x36qC#&ZRGoVPE0;tSjb5pAuE>B=IOYagPuE{w_qgkD|!%{kk1e6*93ej`XnQDiiPk{=&KOfoEhox6@Jfg@gkL-v7hA??3{7bb5ldsnQ5Xl^nUs4i}j$+RXOB3V(cBI$F4H<@cGMW~?*p-iz&;KMR4NerBpKA-o6qV}m;-8>ty2A2nz*HD53!x5BACnQV%?jwkIP*mvzMvq2O?MsRp<WiI-rzp<~i*Fh3@C??<tN*7!=}G^l6t(CegXQ8uP16tCt_KwEc57Ma^B2i{)!Z1~UTdR@_jrk}M(ykM+{u0LsH=#e+h}?W6b-e9*D^~Z*pHLb)q?j$G(Q3-{(|^bQ=|=feYWB|o-7Cx4+6U;4I}}KP(0%g%<GxB1`nJKU!3%i4n^KaMRy?RbQC5{I=(@y;&Zf3@03ctUks;nYtJdxl^Pep+J?tT!BKpb=-i=A>OphVQFd)jCYdQ#HoBvXI$g?I0NnA$;+oEy9IuS*05pgJ4sP!)ca5tHxrWKV|JhxsVOjEb8mdap#NYr!l}x9I(!ryY4@<kyPMjlo!4YQ45G>@e+gf>*Nstl^=`eXlAsSU<2zM40Hj@d40Qj)zyCjGz*_Ij4&96+Jx6F&Ui-6FHGFc*r*9_Yd3B9_LUopnH|HJPp=eBZ87%aHuHN+x0(>Ws3jBNyZD2Y;A`G4Zb96khR9YI-HsH@fPZfRy<p{VJEj})sp2eq>&4K{Xxu7Kn#$ApbI>Q(YGJjDXh^bZF_C&q3XkYztNp-Ho!?lC2yTr+IKsm&umY_b~4jAzhi!T}<)z!ep)QO(|Sxo*)qepdHbl<;(Nl0u8@o~u$0>RoyFSA&7{8%8;%_8{nf+)Cs%bIKTO$}w2w<W%h{K_4+$_*1j<M!yDSUJar4wYNNw7}iRwGQY%OHT-ulB8=yQECnsqa;ptbBpk;7+c(zC5(X#^r%%4Xl4Qs{uowyl>(T^U1|;~p=*Wrd<)s2oDfiHw?}@>s-7ww%k6NYV%r__qabK`-lp8{H_sN8JLQvSfWwxwJR+9FIZ;RSYn_#(VGz$O63RN12|G!M)t5dyK?#4NCTZ6Ue;;9;q_b684c?0G>=0nF|MD%{Su=lvl*{Kfe)q;^QM{hKM;B&-{naQ|NEW~E1$a=I|W6BGPUKOua>`x!yh@J%681esVbIW>(AW}x!c)DRa#Z6jz{eWml2_U3D_s6StpjC^I^Yc?5pNiu*vL6~c-w&I6(;sS8pBsHzv)f}iGSagjHd_PhPb1PSye)$QeiT6k6sI7C$JsJ+R#66rso-I7ZVXOOKs%?lT`)8$sL;kZm12h>+A@{`gbj9PZ#ZGo>7MTWn9Z0XMVNQ3fe#&;NE;OIc9sndo21#r1T>6%up(EdN!zHmAvcK|Vg|$-8jOBJI0KN{A72}F*o6K-8dU%;R`NRxPFi6V$}j3@g^sN$p&AMQz9(Nsje?`e+youwAYEBcJe}Chjm=6ZmAel~)*D7o%%yz+(2L)Kkgz~WM*Z>_tP)G4fsmMv<2|Tj<$*3BRU@|=hFP9^u34G7*3QCjH#A#C7^xC#xEJp>7jQb%#3o^Q@kd1wD;2XyoJkEPR#JAj%IY5a8n;l^?&&rWQ4LSAN)AfEc`8>2&Opr~M`<I%o@mvva`dq$9YIWnD$<nKweYxT2C?S#h1IVr)PXD+#UlMLfoXfbJ6Ht*Xwtw$mOdatYzF?Y%K>B0x*q&B!kwn?@y8ZH3H5KQOCC^<((&wi^V!j?%f2k60mwA{rA9<b5>~v)lxG6+2cal+C8|W>952L+^R0;JL}s8-;S^x5NG8GwSK~N5xeC1p^r;&xcfr2;Cw*%Wiaf7h!ICGIUep|MclnVpU_tlrgG`Os!$v7;z-~{i1IgXi+WPVU9LG9myU-HdAm$fejPZCR;n5TAo_Ip;nRlvk-9q!3vkzg&H@L-Bcx0ie+75|5KTFNa4`(;DRbmRUwOv>Ow*4?iSv@^l@HBgT(Q%Q(lH{@WRV41*e8&Q2Sl_WjpLc51tT$bN7OE*Qs5}O#)!YR1kRlWN?&!v9`6=+){(P(|8SD(sz(+?E1>2Ta)i}ddjlD%SAK$IPc4G{-PiSccWwqgf@t4NXx1%9HT>LcQi0SGjJ4{c=1~mKfql83gdSbu~k!rf7^P7mN1DghFqUB~55&Te0zDWlawnr`cc@gJf4N<IRN9P%M{)tD*&7J>2!s7{OkpCWzFJzgJG;N^5tM0BB%@mg}GMvT_oPUM}JmTEic|w*vMNG+QH?J2d(OiR~Y=L#sub9adO*y!*C}eujI2<#gKiTjb`F9(&q@nZKE#d|A(F6)vJ$jAhQOm9AB4%I(GeSucy`iMU6&!*M3y6Y(Ba{B4T7_{#0D5}X(9f3;PVZwN`}dmpBL%Ev2SjctI*Yx#57?KV5(|9rwMVNgs$2af{ni-)sfN5q(bYdK>_tS?@=TWMRBUj?*T1I6<Yfbc$HlNYJ-va#Oa<%DZcG(5Y8aSIZ?m)WfAtS;fVlJdy417KWpqveVg71pJ+Q%-X=gH^m6)Jf?Ei}JkLL}&(kNb#B@E~h3l3?bqu{c{B!dS4LUWPE357PKo(p~)tQZ#?WQ}Z?9mza$dNQ2I_nwl)y-Li(*Wo7W33^$zbQ;o{zd)RpHtsS)K=L>s2Ak*ia-pj7qc(dw7e*M1KhxuIN@*^gv0{A<z3azekp;Ec5(Q=36{B$E%LoCbK##G9g|&^B<zv?hgxzOZhCefKwOj0CPSOUfe2J4ZsL?m@!{o)ahy7efr*GT*@GcQ?vh(~}3iMbhyf2%?-!+n7XG3<PO#`_g7v{+yi%_c+;(9<~vZ`k`w~J$9NkA4OamBVH6WpwfQl%oAASac&gaV6J`m@Ag0DML699hjr=<nGy!)YK}NIywm_ExDs*0FKQBW+bERl_|jpp|cYIRiG(B3I-%R&Ujhqug1UO=kcg=-#7OwL-lFhDVpCnFDhO-7Dv)L5kVD)eENXsj3iPNw_q8!v9?7C{i4|`#0^4R`$YdxR*we6OP>sUb2rk|3jG;t=vBG7!?--_q=mq)V`(RZV7hz$HdL+_C`Gn#g6UW5;2VYeLZ%Mk3JVRlkd>r*JELDdbvR=88Hul(vQzGPP&zzwM=TnRJeE2k3&haoe2?D1uD#%{c2qywsa#R@N3atQc!Hf7%B(D?n@xY(Yw`EtPD8SW!(vtEBn`Y_{Ua!O&59sSR_|r-BX173l?GwR;U}Y0hGmk7OrnZPch74$30;9tU|-mv|vQ&RqX6Fi#0<38}4pdudKRHQDFL<(MA_2^*vQ422`@4MISpX-jrz)08@H5IQY;<0ZXdWYt|9AZYr5O(5lj#9{xNSObnv%&$;S~=aR0d2C?@*=ywl&%O+p<n@0RaAh7z(=ER0$b0MtrkQVY(ON3P5>zg*bo2yOBXJV;+%gttAuq4cxksN(nD0PegnxiQd2e@5L15jiVg{$(<4!_2VFc*^fwJq`l@ef}DtP*Z9&fMtZ^aXp`d~}m=&x<k8<gb1hL$L;~8PqGl!)c^HvGUX@SIny4ik*^f-P%O%Th81ejaFlrK|!J<S*^}tomQo%POUbe35-YHj{a8Dza;8@rDL<(tzb19TiCTw9)NqeLVMf5A}h+^r&>@7pX2$_DIzpyugxhR{O5Ot4;m8?avrz2=<-R_l=%QAPUal}B54A(4ZfOrgSI2_;hz-SB%0&S|G>wYWM8?#s<+u7;Aa?5v;hRjFV0p~+8>H&dRUlK(LX(2KCfAZaoWzcLRgoX2@g5-IV?iXK=sY#HeeS$mq{y&`dcx!hn?3VkFo+@AxJZ`q)7!tnJ&uB*UM@!=&S9%YT73x=>M^N<?p-B0e;u4JVFTUjW2%iY!5TMA>^S<d%lF<FyRBK5Cl9)Q$AUXG&xn;UzIXpENPmOu}kO!btYsOVBuStD|jy5v7M%y;9_rA(SlF9Jpx9KqkA*p!YC;N$htX{05za^4zT!s%2hU2c28|#HdioPPJ^;X_-OVQsLD<#u~%M)#0~@KV0>m2?D{l}GN680xYa-_qNwAD*}>7dKigRq%Ve@1ns0DkYB-3I_f%5ZZg|cMF(r&YuB4PR+wGE5R2M9AU2nM}L&h=RjQop`m2a0gmMFa(xoM8^+feG52O^0qLjAYkc#L@iz4uS((W^?Hb>sek3j~=_`FtO2y-Rv%m<$KiDJsQTlHG@vMp}vgxKNNP{59fFsow>gl;vMlObo1YHSvLfo#3VRl@s5&j{u+L*xK!z^>7$3&nEhy`X`BD-_ac?b-(yeqB&tfcMg~{5PLj9mj(xKfj%_@O#=1zbPSTBFF}|$$|39w{xRg6ZP)BF;A||2-#rIQ1VRV6+ZSl|jv*N|qL(;E(g`zvuSEph=WX#+TE33`_wxHixNM|fs<cbkvmK(bNSxnP*sckw1i*xH_5!Rr=^;?dJVD`bZg6dP*C%j$O!7u$&A9<(KSR@hezrciN?5m<8wJR-USVcpPq&^Uy>SKb(4DscB%hOh@zmLXz2s<j3Fufk7Z10J+?5dOumSLizk1t?yK!i0KI4{o=Y|4ZHMr-dz3W7tH~d<=#9N)n5{U(zqddTpAKVO@kq)VnFp?j!x{(qZ%X4D)9L5CO@U`Hek$D=?u8W5iTy+3D+oNsLi6&vMkiuDuwaWCfX_I~GX58O3k=WM^wl#Rp^*XRhnFtPP+i3d*mT}NvA50B!d0tsYCj@ayRo}=p;D2`gVpe*s?1|$V;w;`^7|EFE6MYgAiz7aA<H5nMzND%tzoygqtq&e#hhakOm$z^;uG0dV;#Wa<9<r2;j^p6=mWY;}qvBq1o;|cg`(e{!O2MJffM$(TeE#c@sL&s>{iI0K?Z#5>`6@||$o<OZ|HWLPtRY2N#=TAD2+6lEPc$gtNzT(`0s#85+po0?&fg&G`TUX~lq1(=Vgli2F9+YlM=JvUUcmuITMi{LxzBKTwxJ?dqviY%&!91~$bJf;qqX~iGLd$DJY+Hxn8ENkj?c#EfkX+#oGjyBUx^W8#MH@<qv7LnQ7)hAW`EOBy8v-)%pS4U*4&KtnMkA6Yzxw3ND6QmkfNcVNQgb2%IBzmK1rw{j=NB5i(<V2at5et^U!ey>e?~k_hPeD+DVveRoq)2!U%B&FuOP}%7giL-O$(G;25{U|7wF1iH!Qh!S?x#ZXdd;z>1Jlt-M9Oi7JK+&KLQ|!~1X4FMJOweh{c^{O<-r!JcH&ofccH!Cf$a<Te0KAVIhZ=pGSVDsh0YR68O0Ft^j+0Fd19TCz`7iQoF1c(F5p!Of4;-&g|G2eee98cacJV08E`=Qy^-wYso$wH1}oe8&(25>Ea!Z0gbzY60Rk;GWlB28$(VWg>Q6tN+Qd8F!gZDgmH!Pcn!^r$C?0#&aux)&QSe6@$j|_|wWELQKWKt=L)jU!Oh}3Y8l|%Re;B4T5PV%ej%}`-pR%6<G(Ca)lzX3x0v#&n!BD@-bq~jO#Yz*^N#&&l5uuwNnx+E%b~wF+#rik(-U<jy87Tp#aUdkxV04qjg%+vNaJye)V80LN_Vt^H<dibYt;LKnan4s5ea@H}rr%@H7C@F#X!vqJCc>9yNfUxLuhkWM#qs{3&K`;BV7QE}n;BCiMj&o+V9TToKf{TFj^O!R7x9b{72<k{L)ZuZ1Hd#@SGHJOO4n;v9?}+{9T;o(#uy6xWs`g+C$P2-!PM*na$=8^n)tN&gK9HDrus8I_G8mfH5|jw6cGV}wslzR4dFC^iWCMZM@*O10qK`NiZvgF!Nscwo{z(y!?NTl)LJTPhJICu0hcPuZ@iVRG#)0lpRNjS7S|xlAt|rko-6E_V>s_l5DND_f@(bsd-~jJ6h%l^L?HrjA?Y*yFhF^tNk{N8hqLeEDklSe4|tw1RE%D@BG-<puR5KAjL;f~;w*wc77+v>-PtKJF9Jr_%`n7Ad?0EjTm83tJ$|JLa6o3QRd-Mn;bvAgpq1Vi7qJRq%71uCK83?{ZJ3jNUG{Lx6i)#1X{PKBas+R7?qQ{}JlOlMV5ptKU1HI>cn?tW;tx(_<=Q+Xp6Xt6Guh_1Fv7nGDDR=(_;ncW%Q1w)dFHvoJOUgeC%dl~@`q;BJZ@0~!hd2tJD=h(oLY8wI`Vnl9iYQMU2+x7-p!ZpbzQUl?YXqX`ZHrU94%lmV9E&>FOFFH!MC2FD#BU<up-QFOo&IP_Em5tZHeM~C0g5ehus722Wpl3^C<KUoT$0|w9<3Irpv90^&eirif{SsGF7`OFzfl)(%RZ`%n#T|PH+Pmdlt+JAUZJfNT4A@rg{EiWR_36@fmN3m#G<|Sy6#dkCeqv!${w9)SZ(hO;cy2yG`f7ydg{Ek~Jufk<08Vukcw5BvAHhdGZ(6Yls9A{Q4xlQ?u@=w-SRN-%RYoQ67=!u?L_SiwJ7u-~&iL@9RuT<KC_zzH_PyrYW4iGS^&4As{d>*fn|8&QZ9^d*CO~V4LPDg$*5lmz<Z4ehK6xT5OlrGLmM(ZQAx?#niD(oUsg27O;EX%rLuU3#^k5<sJ=hd54qgkX`#uTz+ky2Qj0_D}N)T(I}9r6X_DL_6ku+|4wYjyvq6bhwcx@KJ;&NwlWgWMb=3&?Zy-v#Ul8B&5F^F7I+1A;;+Klix48&&7o>bUmsx5_u(KQbzfh=|z{jYJFpClkk@9if_<kRH2aF5MB&7Yqj~T|QUoG)4)MQ^Obx&dIN$XdT{1s_txsQiS<BF!GMBRI<3q8c1WeV2C6(nnj(hj!WwOtxrv(X*dE*q^J9Ltc8NqC(6wToYz#*Xe>1%YnLKifeRJA4@#p5RCtu5vsm8Kh9;h-<Io|q^CsqmT$-?z6Zf60tRz<zbnhuJtDxAi%B*TqH8XVZRygTrS+OVYv^C9)MOqiteO+(0>$<Mk*#q`)<>O3+We*T&0Y<Q5aIlg(4pUi)GlLkviwqHw|JmbV66m-zZe~Y>aPK}IZ$7NJ=1TN$*L7X((oLPQ;1^tZW#vpw<146@C=+D^)C1Kr(8I~Y2MVRib}UECQ}%?N`$!Lwtz2A(kX<xXxg~9!W|EX-LJmMOL-x%I+g*;8_)0gmujs0Qw%%JkLegT7XIN&d^w1pXBQe_3nsd(Syo98zQlUsMVqH|dOJ^hIAe{7x?^0<-ZOB!OR96+Ds%l(~dUR#v{*e<y`BXkqhD{H$X&x1gLr*)c)C_hBIhqa~r|w%*00el1_H|3HwPx)jBM1G;$D#6eQ^rZ@Dyd7S{Nxf-W5E&-k4fT!WMkv<p6`^N6bbu6(U}XENKsW8i)u`iKv7w2EZ#>xu5wQ$R9!l8ymo59Ts67)y5JyFi7}W95Q+x*3P=XhKp>DtofOGj-Pv_9M>&9keR^c4tM~IV40WAo_<Cd<1=vsQJFPg0*Co9rm*rb)4b#QKJ^Mt4{1-P|nu{oyoUwhuD41J<Y^38`_U+Pt>Bd>+aF0b8kxI9yO?M61|8CCkNk`Km10(~1v<Uz}`%mt<cgdL&*{L!%L+E+^uSa9rje|kMT-`Rv?R1GwZ9?tgIlW5Jb&|W3(o;5ah)$GR8K)MZ+N_n2#Pm*ydhDhYk`y{S&UC*efShNFnpwF4lkL@B=}~Ih^L!r9I;F?ay~m;Jch>1l)VVGvt1Szp9~#}e5?)Ah{E5u$^mNJ4MGGw+$Ic$E0asPD#*yo1A*a<BFoIEYo0X2WQ$!th%gGfa>xFF7M`8z(I6gHxC{?H;L(=i-E<XIDaKD18p!ZqUw=13c#MM0%5^YWurZna7^(&r~{E>?#!&Eu%GeOdOcGiHA@a8+-ERkGHVH^b<-Q6x13?|DUM=Zbv|8ij<_4jcgJKZ^`FYVd?71VvCRd&pdG)b+|Iwfe1dUnAq%Pz={LJ_s@zJcmLj~=_5dK^9m$>&IaR#K)EqA&WJPh@s}N-v7d{rHuRn=ENb?4~RArtbOC3qkkBj*#DM9C<fB^dnQ8vWSR5Gm2=#xoNLYS6}zCzRho0HoGw#z8zjA%8{;FZ!L!Q%{0)NM(@PL1Z81ryRj`p@e@t`#GKKrHFmRHDa}cNqO8xSEtci@g0e1I8oP9UCcbiVt<lGExCYsM!-=;`id{C<K$Yr>LRNZZJ(IPKTy+nKkvkmCncfsa(5$|&mJYBnHg$+Ot&F8F!r{mwE+Wew5bMW#rViOw`zD3XrR$nl{NS4~ZW3a**buuhfX*~5Ce?18&vcF>n;X92Bkf*+a&vw*A7hFkKg2}Ly%LE8dJ+kR*NgLs?qM5n^m9Y1sw)U&b_UW^6PVAav{<?=N<a^jFaRJP5J}_#fjA=3_9$l`bis#FO3%bdB*vgTjI0=#p@<_4ATlrmC4e*t0Ol5y`{hkA_y*xU*9K@SGIH^fL{y_<se&dwlAl?B=J!%Zqe2RZq-EJ2N8Ga{o+iT>Trs|_N`VlDbTLOm8f6H1R9dr{4KeRHsgN~jBK*B2I)+>byqum6&@jtttfuVbC)->TG4Bp<{e^(g4LD*3F3+J34kZdbmewQIunNEpM&?nFWtsph*ONu7P2%p6%2%1FD(0RDsYyA#m*7RUMV+7Zt3Xfh0x!B$Y}eAYeq<pF-kG4&Z(|aNJOb6jk>FhD^DU}bL5Dg)1rZTfFxJfSr`*(PNT>8Tl7CAPCT;%WNQ3}Z;B-W4O3*Z9`_R{`#$&K>_zK6Tr{~439{t~zR@_XxC>BMSKMg6K^yO64nu6hBFb<~}m>efF2wX;YxYp#+w^3zuv8_XgLJNDH`kD@3JL^rzZkUGM5K;@uhIe>FS4UNJ&ZazZG9;%p9@0%{*cg-!gN-onB1j5I^X=Y7I9Ge{I;opUX3d2WQrfV&F!jq#T*vvL$<FrQ&!Z6q(3$+sj_`lz_>EVhs)pMkFA*uZ``+;>n0wALu}Vq5Z2$okg0SB0Q$7Cd*OV8_@$fiOF3$Um4GbFfocE(K*b(a-^@&q(5yF+V-ws{;Yn6cd-DxgV0z(Iw0E+I>ZAZ$Kv=%>1PAkyL@h$=D-QdPfs4Sg6MwV&PHs)-e<@OGDlmoCqatF_41NA=nIG~$JBpPk5heBWXNljU#QHjWqB@B4xp5N!WbjM|MMMX#$i?mY)`E@4($NO%)-Sp-<xsJ+cbFl0ZvTHrk<P<6%i5X=<tQZ=TIzoXB;V;0^_Qr18v+7h6#Pe7r(O`v9R-ExS`YNWPn5-4eFTYw>6Gf;CpCiHTL9G1Rj?_mbA0?A5e0q2PgH`7}RNO4(hKx|yr2gjWhP<M7?!g@uFFYANyGK=HSF*doxIelFL0N&}sa2_ds@1u)IJyZo;wO;FwuI$4=72m3sjC%0D7qg5ExH0vi-7S>JU<-`(IN>EQg62_tH6N2bwvw}sXh~RcqGiaS7humEn(O<am~!+F3w%@Wo+CbWPL*pSW8LBRp3&k=5}xP)L|c<BMO$F<zgdE*<WPf3Sj}{yCRW^SSEFN$(TTiLYe$x^xGr&ps?o&)fOnRCxHqP2|z4JyT{LhM0KC^mVHN-jok|FDBsE6nFn!i5*3Ruk<bzJQu>5>o%umK>47cV%|ct=+eR+2qf6GJ%V5z)4f5eVg%<T8(rQUcq=rGGBV}Vw<B8E(6x(CzTNW6?N9{|93>d5@tic^*pnAk^LVb_Xc<Ah3En}1crE=`zY@x=U3c}$VwmO%mVupoR*>G7>v=yC7yoTyZYuB67q!Pct4S&<8;PxdxyZT&SK@wPWhM0K8+jv9?mr`0c)U4tQjDPP~xdiUXspla@xjCV0<D*N?y*@Z#Lsbp%1c8|6?c-HG7BGG(o*HMK4i;^Y^ex<zZWPm8`H1iUzl5{(KhN9s`&cmg#PV9VY_(MKUTG(ldv>A~iI&0iitYva!=J3#6C}kGet`*yK?inG5#GkR;F7XEl=^XohVYb>nsARe*mT9Qf``%fYliewx!Qr(>NDCgpvA5nL|Y{^Ha0%zXSE--dm|eRHU!$QQ3Dn@5sDS1-~aIA>}R@>zmq@C&IBvEwDAW66^1Eqfh}0tUhr>H6|U*?H%_w!C`%7qXN~zDVM`)%G)zUGsJUz+M%b57G`GCaO0n8U=5m_%ub~4pQZi3m;m1WfNf?uPeK!{2B8*G-6${BC)g1<XgovBi5~r@WhWTY8JWu{Wzdu)$q7l^;)5Zed7|%_KPYqQ9CN3QU0~p^(@nKg7pjjA!y-L{@L6GgMWEz)X1Q<LjHFh3lVEJ=R(vvEJzsMbc1ZY%|@N1w5Zk=nSiAW<iB}#V7J!)~Cd^Nb>YV9@P@B@%^6&|!=2CZ8s)Ur?~icXVZhY*Q!!FYtwKpP~v(rVlO>VkYE;V8E`H#67}-mU2~oR5`Aop5(JR@p^v-Ng&qrC3Eso3LY$fTn)cSjg=LZ@T@-XPI5vwOF-gNbSrVgX1`p(_3?KFqtvs{4k6rTTCcEs&^#cxCPc5$}xoky;7%nk#V&rf84|X0v|Z2*?a-d{Gy`Ss3Tst@pjxZ!*V3;@X~?Dc5dqUkddjhjxVT$5d)|$we0c4VPx++|E5LLQ6=y^`@IdQ>1$-SfLl=h3A=75$Ghm9d_@x+bNVwOp+i^BY1dppdofnVA%O5dfZ$!nf@Y`JE)Jmm<@#lW1Wbc(hEQ-0_yEv8*;eSOac@!tL>JKNJ&$-;czSCNfw+Lr*VGx-e32BJ(TE+#(!6(p(Fu{oBL`|7*q0kx)cPf?Hb(zwh*q<T#179A3LW@CNdferdx&#KP0&D{nq${BBZjla_2M{Fm$XFUR&(+F^?O}9{ar;BQD1C-^?TI4{GoI=Rm*@2)8UoCrP~RUbbhNW!P}Koc0qHf#g{(v0y^@cz@vKR-Ysjc2zrZc{-vrf($#R7#}RaYRF!|Br6`elL;#j#qw?w!(x5@@o2D9iBmV#0%e`HmUc0RaH6$6q-RKA2Xe<zo2ZZ{$OZ!algl0~N=zOduvz%rPDk8xI-NW{l4@x><pI?fZGe!%N@v&o&+jVBWHeXLlE>d0C#|}O$tGA4N#oYtSN3t+HGB3!(TPQJB{s*J*B;L|eaQ*Dy1=DO;d`(L-D$-yhkF+k9TojF7Iw+tHdMl9VVQ2!tSa9$hld_zX&!#__{oQoH0kTnQmVfSogx(t!Dd%vdMio%fvU(Pd&$iN`AVZJ&Ymm9d0K2Zx;$7Nyk()a)(KJ3Kp^6?hWXX)cWG$9e-+ZrutOmp;ZshKyr5o{+i~8!grceS*qiS`RH!-Qy3v56Q6c89WCwQYwFrr<lp0s3$^a$(v;X5DzW7Zwg&5{hJP8$_3D1n>Bi_nDTbHPs5vY`)Din0t;dg}Mxq+O0OC6@K8a<H@z1-i>7VN;>#09#u{rH6o)QxIO7!vXZs0~@4{t32P*xXpP7rM^xY{lvtPVWD|mh_gEn;q~A{8?>6G7YS1q*V{0A4ju!4^Lv?0x2gC$Ru}Ph?W{1;b(Z}(>8+Q>Po7nQo)N^T8t|s6y@?2F5oRJEmb@jpJC%&Roe<EzZ(qt_-t41@`^gXB-Xet`VYnetYO-rLI`({9M9MjI5A9+OQD;!iW$nudcXX)=4?nirtLG*3yvX--jRGrgsr7}NA;z-EJfLs~@+gOW&mMGq@l83M{fbG+gdziwO*F>tEmhd$AabhV-jexWh8sxuIKj96qx0Ka?r4nf%Q5UOrY@twOudiYy4by4Hx7Io%();<Ut2m0`#QVlnW$crG9;7UEJ9MhRpAStPHs#cM8sQaT~h+l#bHt9j;T4}l@Q?ropJ|yHYBfa6fh62_YAJx9Ghpp2qJea|8u@|7xt4OQ4}wQp<>fn^o$r_y<|Ab8V!asrd4tiuF*JSy6gLIi^$SO+7Br6MpuhC1`mY32zNB(k7}0sHo0#SB2GzE*fwdyM{S=x3=^1wGZ_8zt1SXq+2$y#P|J|VC5(E2!d-SKD9j?0;VWT^B4KdT+8K}RZ19e{aiT`kA`vv1O=3{LsaM+Xf19}euU|w|wRxqm&+w+#0BtDD>ea!=2QPX}dndezw%3dth!>g+q@AkccD8khN|Jm26#OJU(T;=%dgGV8hk-FaVP6A@(BF`j+c+0Web8Aw95m%XdMr|nE9%HNnUfXpCb3|pox`E7a*Kf&(Z^*c`7#T)LG4f=u-evp0-8q9Vm;2T6HRjiG1?}U!)Nf(bs$W)Wk0Ix;FjASNGexa=&BZFq7Btfxb&AiQI1|H>J5VtQ)oJVb(C=*b(p!5qJGCI2in)p^4+h7z-5Wnxg$29BsZF4+O8Y++Kn_V*e~KIK7>(8{O<ZQ%4|iLtOektwU!0g;ype;!CLVBJKU4}CU;#WQC1QQOk}1>A4AJC<!S>{=Df$bJkyuyH>9IfEF<^}Br>*h=0wQD)G`~oLydSM8yM)jA_vfYCy$Y4GM=jUk+7pub~!v0zp$!fq7*@#lbC=+!$O?Dqs9!|zd9-;#ZJ`>F<q*zt05e0RsVRES{aUX;L%~0?B$MMl3C74FN{Vb)`f^C8i8+PqOt=8%0gSXjo@JLd~l+(b+i;dttfui-S$M!fnmsr#K^j$T%J|?SJnQ0NDP!*WlA9y3sd&S3%Qo<?}hRA=*riGjo;Qd3Iw?VIzZ4V8dSlvv5o^~nIZeDKziDk|82=utv(H0j1~)(nXV1XZA{W87jnaLz0cu>F;msW%?*YJ>SlbafFRaf`Dc}AO)mIPxd6n#Gflo4d_54?qx+OCgxl2SY6<}*_KzMroH%CJMcckqy=Ccq_Osd6s?%RW?(mZbTOyWDS56N&nj#~C;K6b`+E<M7hNaZq18xVuxw6p#TZ-h)sUXsJ02rZGw3YLWfz$V}Jb}~g0`=m@B@fj>sKT|$eT*kwKRs&d-yFoSMGCZ>1+Wgm-zZR~;VP&^geoJsDIO|FBjz24Hq5F(NS~@<#Z^B_kN7yr+#0?NK;i>Ip78jzYA-$5;ttTZ@gwe51k)h{yKH`j=>4pm20B($;`~`{(t@dxfu%cvfx+_{-djW&K(HDZ9a8Q(sU{Xzgig>T9ZsNLv>t&0z$sAh1KPW(?+>a(d#+;FCtT|WgBZcBX6*${=(6dmcVAWx;snS-`Sya@=j8Alg*UKauMfBr&gB-G*16%MYG{|YKNCOD5BRsB(Nr<|mzMd`uZc@&mu9sNfdMhG!1GzNP`8QGQU})#YOkNGttJQW9DLMuzK2;cZm|JXjFSnJO3retJIPr}kW7*@cuXhY`bYR8Walr7m?ju9=V&@&nrl+<4m^<lvhyY6mUwdZF7Wh%Zb!IX!}f^h?8k_5*C>Z|fW=e}EkS~>GLsYE!)s>T<UuyO&a=)og4G;D$6~kK8znPY!p4-W#UJh&x{|4kQIgw<D(6xn<ONZjm5D=GU;~|W9@u*WbF?<$oInHEB+gN6oF%7IL{1gtXzhV&_>?GX9QOZ<m(F^}(rP+Svuj(mGZ9s_v(Zxag-YjZdd8-h_85EvK7|`ebUr<HT3qkkkr*$fGcRD6?^MrpvMASCSZvoo&~Kf?Lw$_gTbZJn4Ml)k)2@f5G{2=h3u=MwM0u7udzJ;PET7`Eoz0k=Yg~DMeS~Sd02jEc2borl2LPtSq_IF=6)y;~8y0&{deHWHAD#}xJvtkWY{gJ%YA`sQ&`gaEaJ-&j&ANA)bfr`_^Mh2$KUT$}O3O(r(c*kJAvEx<U8ZWe3=s7_8V*V`Aj_Bs^XT>&=g9Hsn{}xV8?1$8CFV1n6)<NuuoRNYl5o}6_PMD94*BtEiJcf?5x7XK)H;fQhkGSt(?MF4dZ_DK7X7Yb&m7ckH~8IH?^~6z#9|B!i98xUahsqFHwdr_0&u`ttr>&8O&G0IQWk?@0r1!`JR<M#{U;K@x?L<rIcA6`!U{|1O;^P?e{OATNag~d+7d^Yobsr4TXNh9gy5B9r59FNVLYtTuM37YpY>9&KHGRm8Lc&0jEO9mNA@0H_kqEH&?u@|#=VA{S&zcBnt$suq)`C94WuxS4EBO+#B$31l1Mw5w1yKIEm|!|gE}*`coEXJ5UskPi3MT)3#AB&$w`4`!}27Ws&D+!mfkUI1RF%%Ek%;XDydy`?jnWAB)Dz%v<FG>J(Dn4%;?z)ODj|C+tcy04$hx=)E7yKm9nd3k8xfvJA4jnPh(@ks)twvbLe1XCxH2d&EY*Ly9fgigG(bMVIhfzrF<tD+%UL=ZYf@fLb7XbyRqmUv1TKLG_=TbAzlo->xnMB+Q&R7pYav~KwY}Z`ZLU%*Ox0<_O_aF*YXgI37nXe-w@Qj7PebXvdV)6h{+NcMy!T~)p9%545=#BK2G6r9!7ehRUsgda3PyeF#O1B!F_@?-o%9<NhHoX4VPsBv@6pxs3hqA(5_WYKGJ85_U@OtW@XJT<FNyDN%Uw*71crU_9v;Wd_30sd2%(`V$ZfEjVCA;5}HdMrPn^wgoDp4$hJpN1*xo@11^@hD(tKvo7pfFic_(M5#{B0;$4`}5{Y69u*`r0iNh$eLZAI3S(>6_E(`dQYi56Ck7j@^umgzssLsLYkj0dZ+Fh8)5|U6>_<`J;L(5}q(n_Zq^3z(zU~83yjsepsDA!>Lsj<CABe%B@7Q<u20{MSH<xQGB#Jn4@mt3?(w+!<u7QYBz4PW1-OwI3svh?0cV>vP644v^sek#1ov2)cKi~w6WgHKB(U0lmMaC@FnIMLHkQN}g_@zoryWvg<37l{OpdCu7C4iMu`A5$`U_em7QG;6pL3hruhkxlLitnuBnQ<O0gF?)SIMX@mPObGua8qjV_BlvGwrA9&|R5n)>$!gG`h&}kprA@6DX3lpbb>V?RsJW&=^m<~~TT1D4kPTcLHyLGVGz%gbHD!A~D~_sPW0WoWXJ1kJODjv}fz-Cw@yfYvN~MaMcBc$pGv57t^$6SBcgGd9;^_vO6oE$)pGVVyzOscnw*u|hxW|yG+L4-CAW3F6@E41K5H~IB0J$~wbeFpp%cu1;)SZsjW2%l3#hovtH$Dc^)sQ<(nGmHN$9xow1}`!Y{CO~YfwW%)hHA|MTZo3Rf#&gasua5TTnD{0^EsxLH8fE)_RP?idcn{-nrpu(_^svVWOWda@tBc4598HnonJa!JnUz9J+@|Y9~7h6hNN7LAIOD2&rjACJMs~+;}nIQdA5n<`8i?T8qJizHok^T7xJN`7fHpPgqBV1?So)ofywOiM@@kmxP^rnTzC#6?6xC?Ia3@h)aTh`hYXS9H}vL|QPI?4b{V=(IoRF)^d?0ln7%6kR)Uf2uq`|2-o9@xMVzgy;1%;Zh?kVSyU3P3DUlRK1VA(cCPqV_Z7`Nab~3(3`asf2M?skR8kEWu0s)p(mYWF;hDj>3f=1=tUS17TVJ&tStI(^Vh*C;{CA}OV6$`n-)&*}=#hdnhQd2x-L}t^1dNwJcRnT{Ak1fSKgc=(uCQkOdWw8*8033nFjr}08y`4q6DnQ=#;)Y2`YpI|FGU6j1J4bj?&2D#&jrCfcBUq@Ce9HK?sg!Y(V4>i8>n7R(_(9;HzwJeEubZESQ4kgQ0rVSAI`1C%k?vHXg2$D5)ucx8QCu@c3&6^~yX(V#$e+Nl$)QvPLxI6Ixf<|1sBEBbzc4rtuf<D!B+EYMJDxNv5oa;KVaZU$z`BdR6YN|Z4$O7bJT;+6kfUju*dc+rhK4Q-(ORSXu^CwPU;5^MUKPhvm9t*VcdoVS{*p<iUSFStC>@Zzc*F;Vyn(6{DmQnDZ|ejm<Y_O=E|3?`HV2P>OnS<4gOmCZyW`4KMC$&4eB_;hEYB-AB*P-li`x-uxg{v*`&CQrOY_INWKd!2K{s@{!L|1;VVN>6l{eN~`z-R{A3<n~rKq>hqBUM1b4lD}dNNs@vku&yY0^qpM!4C+gJ$`HE3IfI$#17rRJv$N|F%+h@r)M={&rotktbH<fh6H9Ub8F(<iLx&u;=ga!AhBBadLmtu1?pOQxyvDHr+x<<@=%=vwUo~p}E`i_mALNDTTvPQJ)#5E|@O2gRt%|Q4#J6ki8Gu`*7Bl#?ASZKgX6)qS?hIA+G({ash4h0FXgFNMuC>!#9LF_e0kw&9c-qMU<ImbujCKL+fqcJOetw02+|DyfLeFF<QbKPJq}`1IN+_)$3yKh<s@!qkK<`kxV5qZy8Ing2}eh*g0|lK&1dcz9w`hR31`^tn+(18jtw{e$2Py>|mou2rha{4sc2_Hc&6W$H4g*CU~i!TbPOe1aui8inG~9<aLXeNW&YnGCD(SbLtRtSXPPZ3`^!kvdn=54?h&b505GF)!+W$ft>O`4A$ojV~I-KWQl06O<L&~KdOg0S&#A!6P;sCm^y}1cGC3SokI2=ALR-Z<7d0c=?r|Tf`}ziduf;M_oj9uBqp8{gal%ZsY5awB2(z8-x(X)pzmdeGtHTH9`3`a3%*YgUET51n#h9`r_kN$7nnkGWr_9zH=x_L_}H?sDvq1@8-3*9b(aLd7UX%Eqd9jxoQ@TvU5@VeUIB#2J6DBFl7Y&9$B~|0cJ)G&{c9aLG2aI8Gx6fG3TzMCMD2qhWb3fQ>gct!#1TC`j)(zqkl;P6_VXGtIH!_Qy>k9pKRxw-b`N+ol~XFs#hES}h1Q;%{)v!yf^yX$af~ghUPyCase3n*lz^6$D>GobJiJIn9M>|BYV5^v?B39E>gsy0r(e*{%QImD^j`RXQ7QTr`;qy??cKDu$dzhLBYStpB%YkFmV7DSSi2p*LOz?PiVhZ^GBp~SLE{8<@>0hsIra0>85n)24Vv?@mVG)HTi0jk<{2y?R9yXuPnDVV8mVy_A4rp~wzRXJa4Vrlh_N$2G*0#n7}bzpFkTwVzTt@g=6WmF|EpmMoI|<q_*8h{q!gr_O@CMYB@;A%&0_n$#uYFU%XUKA`k!vdm|8nIOEJky@VM|w1=cHd^d$TN2tm{yeMr7wxof#P!l0uh_^WMa@?}M8rD8`gGyVKq#x1&1zJrVGRxzNox{oppOG!erF>x-A{MeI_QO;XXW=I~N26Q!I(nz^u+o>x8VG^sIlw6Q2H!kg(d#aU<qZpEgrUNUwi!ZNuTNWpF^q>l;XKqcAMnooDS9~s*ZOV6cWRtJg;8?G0@$+T2@6814*#fAXuU283p2a)`x+SSZWQIl){ySvvZ`ugahBgh^*JMSW^uv;4!db_HHUoT-oVR~zg2^(Gygt>P57I+GnBNZx9(f%_oBl$oqLFRFWOw!4>G$Jf2=Y9Eow5K9^s-VoegJmSLC@qP4ArsFVKosNtOX^qvUO4+<vdcSGHb!a?dqD>U%G*AFCXKx59kw4iQP>L;d1s!)y(nq9`YCM7GP6Fy@cPuPi;^+w0FeNW*RAN@@ghhmgJe<#(IC4lUa?PNnpXZ2S|vx0b%8?m*lS^nn495xG*ea|LNxy1V4s6s%ru(<8#p!L>TSXv-5I4hUG;U;lz64WDCBF`xqE!$FJ1Vn>eBOGw&L)wGdHMKXXVhphrGrbjT1mZU|HYXM=WT;K$+1UgG`@kt)vzXYL)#z>vu|$&dLLsV4w-kWP(fOt+Hb^j-ju^jK_&S7ie0Pu1MIO=tnmHkO6+G_T;S*zNyKznRTIb*W+ABGGE5jSle*kG6>Ij`Y%fu_BMZ&g8L4)mn6^qpaapfq_sS57UDwGAQa6YMZr`0N7?zwSjZAy7dN#V5&V(SuKa`5Q$5uC3SLE2jd5?ikFq22x6U$+L8+__^h6kqQv6QM{kq00s-SE(2*X!1@}w&DJo%dm1NkQSztSsqp5JHliu6q@~*BQdh3!={|tH}9DUeyW<^m5@Y6BPo0vn#IV-De?lF}r7i9#KpC+K;DjHP9s}htS2^8$Cu^;0i?vS6Fm)=l|Z5#lqZcpfQJX&Fs5@^PZgv23qKu(_Qh&}4;m8@kwx!FM|Lk4);59isIvS-FES`oy42-Vw4)a%VFj1A<dSL*+i!8uIb1+rZ(9Nh(!R?FLuv7HzJZsy+CBLs$XZ-c_LD%I$d|DAC{7zCP=vV(g2i);^!_62T9@br;~hybR~RgL-Nr^Mh`Zkwd@^u`f?uqSh-&K=2<576%;;6^hY{C50271V;<zhbQBQ=qegjp&!oJ=k!Pq@M^?2Z2U>NK!E*D|U95*^`sTjO!4)Ne@lzOYiXKqRvFHycjkf^Ok{?*d8pHXsb$ax6)T`pQr9oMh4z!9MxSg%q!abOfKZc0k!-SQ)|ni7LPE}nmmhz!MS-@kD8DJACQonV!^>Aeq?h0JP`edOTa@xp^9dW9Nz5C>lR1jM8Kzdu>J~@C8+A2OexW^a03l14be~a;)%;`NyIK*tpuNOtMdZC7G2hm$!qDNyR~60D%v)7K$5IWzH)PVNdgB@3UjO!acSVxyd=@`dM)_1nOYCS6{%=uIxVMT0MOUZujgOF^&4VPzw?#X!EW$lPF^r1^mUi7snPEluSNVL2c9M6P+U9&v#VN^pPnk28v}Qn61kv12B&m|$f9wTIv-@k7DGqiMXjdhA5g<{lmBm4xbKuLT!t4|l}!!a5f0{#QFd0GrdV4z0t&QL9o%1Ae{~SUT3#GuJ0&FF26~5OzF3+TvhE1hYMPNsa|-a4EZ<@olbbyYfedXtojDhht=J7(yN<}0w0K2M5x{mFGy;iP40j|VJ^p8KRyElpaXYwbG=H)_WT+{*%r?s$Bs7%dbCkLoQ4vy!dma`4Wh#wfQ;sVSYsfJ(ah>X~Cgbb}YUder>Jz<iz^1C1TuILRMM;Q_q}S;)XI_4F^XG148nec8+J~~K(aH<h(bWG77&>i1=$04OTvnB~*+(Il%-NZG;+I<eb7pJl1Ih>!Kiv3_u~zTX*XKu(OJCNdBV49us&6`pjMG|e#r+JN&!aq#zdG>%?{Z0VZjBwGUu$T1k68DK9+2eG-LITxM~HX@&Ubm7ykRzkzDbT!St5v+seH<m55f+M)JvJ>s!U@;;&yZX&5|oej9y@ax8D*>N&+eE5IL#0yG)8n8)yKZfD74ixl1Y&kxF+;yDj(0$5CNl^YpQu4SJ8z9j7me(b;hUmo|%;_=NtWB=T!P47s9Fdg?%zZTYU<DOZ)Dm!JwU%|&SjIN~k=$6*QWJ^Ov$1!JA&r7W&3HVlsdSC&7N^XHXM8(mv=x;o+~;F}&nc*S#c>BNUdB=n|#7dWPv4nSjIjjUH%gqurU6i1+A0yPBt5p`(T$P0^d2H=1JL;GFswI8lM!ZL{nr+BXJDEVaJ+&Mqmr8v58w4u5Z&AWP>X$zwL!{`0wX_b=P1Df##9tiEE&8GihxsoUW!-eGX?63v6Jbd$7<5~!tcR(8bbBT^1HIb)JLKXQE14>VG6@TW}olaK1_R+pVJwGOAFa7ydrL(_pCi7PF%~j$&t>i>5v&IooF90qV0)Mi{wqQDm9ePbhCOJ=ojl_lIs)FtiFaJpm43`Tn12Hxqn4X3`ne;p0`@N!_pU8u`e9O@wi!+L+!+vufANYpJsBFsU?%ZA;_vA$*>!TtIlNT9AP^{Gr@n^sO``2q9zg(;P+s}DUigsI4K~+I^J`~`8RpX=HI|S8sV0Kl`+G>P)ik$ETfx8@_**|`$#&nvxoMYaa(b#2m6h~Yr5(CBP3TyJbQnu<GeoHR(g|~L#sje~%8kqg@$Ruh?tQHPrG_9QhL>*WUg(miH{jyU!K){KMOQcy0`=AK2OE`&6{<+i)$CzzA<%G*fjoEJ;@3RdS63i2Qv$dK&oG1&5Z)n<XYEGPBSS1y3q*&cR@i1+s6=LI(|APqK*cjug(~Wc_vAw)XC)d67u3K4@yK16ta=&?B1t_%oV@qZAIz5**sReMnf48yoYx$f<NSi?}>Y-?GkQ7VWQL${pAty)xhUHvzVc=;oHh??>CDIYls~dTkjFw!_oIgF1AkvQ5e`K*@ke?*-STY*J2N?M)6_#x8Ni61iVGq{kl4o&pCqn5#e|W<0o-<%J8ti-t3z-^OVoY>lAKi`U2o8#yDR)Drnvx|UgS)^37gAgiVWc>SyHu-9pNGe}Kjk9d5rfFbCousC43I>U>)N-oKiIe$3xVg&+`BIb@yGiVqn?-R9c5n@SWsgu8#R$Y5Zn8Io6TeArjz>I5bGi1OZiT+hr4PmIO_Sa!D$THa3TEvfRH{G3)?-a0N*WVz=1VEh}K#>AfW=i$+`Z?^Rt4KGYK52U~Bk-FmRsHm&noBirLOAIR#Kz7)1^DWLcaHDdZtdH}f3jCrw=pM*?v5$e~2@(Brm*EgnCdwd7x~mS-ehPrZp#j2zUYFyMzoP4OPHtUSJy@qDyNJ%8h=s4T6$|2dxsvqNdNrs~R|j~kn=BJe<pH1}fzd((wX%H3AUqUiGx*{4xIl>3i#PmpOxnc`#cU*2yz&&N^<U+Ajb0RZJ2eKQG~SPj&x$*upiUe0D(i7hayh(>=?rfu_%>T?xG>oQtH0>Rd{p!ouROT`PifeftD*TTMpS4{c-mNc@B%pgWXQc5VhSk+A>oyKAhVk<c<YalPfg`G-?OvDL>$`jY`aj<8>j9TWX7$}rF?#<X#@^K4={ZUM)+nP71RTWN=yYK}&#-;((eC3)<xN5W+9}1!zc4Aa_OWJ%F;mZNP*1YgW0z2?pqRa_94M-N(k3F_*GvI_3SfFngt6^NXN%;rh``}6^S#+pFM|CQUe7^uD*;yLh>d-e+!>bvMi88uMF3^ddnAbX+zFC#bNw;?qX)l2}0rZ^!soy(t_KR18T8W9l_8Uv7)Z(~{o@F58UH}3UR`*J4t>vh*<SWNAzg1qIt<<c%gglxmoMAR)W{n|ZMO4*^S4<OU8_`MaipXAXW#ve|g=V?t3#UpfR}uEu?kqMemtkBKlg9%5dDQ9=6y~t}<THF1GTqW^fBS}~#j0+=WLvSF!5Z&h954|Jd;o-&nhqTJcB(-@CKPP2)C$qHVP(28!@?r%!^Rvf?A3%5v2nqB*-B$YU$xr&f$V=(SI)W04{W_Qo@DEa`{HlS2pDuJR190tlHHkcU$;W2Don*c-BVtl0yFvdlwgp8=$+)}B-Dw8T|p0wn+g-;diE1uErGCZ*`gafKqZ+cWkZI(?dnpew6{FD#-}v8v>fYQ&4aO(7Gi-SQ;MINDo};f%T)Oi$+(5ALKc!I`NJTlSR72HP>A$A#A2;`U9Wj1)^yxsiVLIi;NzfqKzxoaQ(7}I6Y^eGP!|4?Vsiu#REgbI2N+;96#}D0xaoX+)fmA1FKTA}@^8yCH`0G%HgQ*LbJy${^d`zCfu`QI#afb)dvoj9C$M^*LUvdp<Gv=GDM9}j`Rs5AVQ3s8-wjy>k^W&L9nNu1ye;{^B<FKDiRy%rJBj@WKOPSEipDpXz3riXxCHB1GcV4@c;!7sSB7m6Dtjf*|IYS;^+8{#DjC49AJmDp7KF6&Za=b-!~P;Jx?tch5_*~JG0zkID9D)Z8!`knF+Y1%%-Nm!xB>ut7<x76C+g!96J;xrI}8-zN>D_sP4>@$fZmrays;M~(^I-m4cW$slsWn{`@-a7P9-G1hH|3!l(}s3=QaEODI}oKB@reOv*|}fRCFjXWg=)6zJg7KIV6~w=o5SK&G!)}B2*cC=;1C@;XuzT>=*^Y2xYl>ee2&e`O8y&EUUn1r;yY@C(T~s6odA`^xIs8ffmY@elbLbG3kkq{hPzimCyi#`94D}IH%6S;?_>4nD8bLg#4>||EK?;P9_?o>eEpOWGMUX#2}ST$K%7Gz0&r0eE9Nj%i#J)P}ct0S_Gk+OYx6caTNfT7XHT-^C_aD0A2-9T%@evnvi^TkXD+aJg);i1RstcC3mf}i!dqp!3VZSc2lpla%#*Uzr4l%&`hw9dg`SiZ%(xbFPhWA76&saMa$n61SX4bZtKCn!S`@`kJtDjc{KFdkU&%+pX7nN>R!_OfAIUr<!i;J7clkgZevq+0jE}%sWoM)Jio-s5Xwj+G{`oh@jnGP{tSDZ5P=C_#GmBIrgG{qL6G=EP0>_GW^EFp0|`_EJu7L{An$YX3V55<!)#n?pfqxUqmb@Ae}Y0nU65;d%DsqDX~a&ao%YsnN1>k$-jJ}PPUvcn{LcMAuFSFY3EBILVSox+^>d>(;1Yn=cPH1BvpyD(kk$$1w~b`5nIW7-28{dk`BA;#un4~pP%(*Zs3r<{hUni8VNt~2B$enpu@YxV6Yu<3uoLFwaS@6Ax*|A`c2FYHRF-9`L<V1|RT>utaHvL#<L9bPLaz8Z7kpDOsAXD5AL2ThH>tR0rIyUUFSFpkjM2e2i+sUzzCp~30W}qAk+7~{Z%GziqRqi^_%yCfuNbPOZJYNT)lExNsiZM<J96=$0$U(|76e*z#-WEi<(M6vIHGIhzQD2r-1E5$uRQ994(~6s{os$&fui%4^}D}(qD&)pl98wVD%ab9^Sk~NUA?2JVrOtyL_Z$cO#6%ua0`Nj;tR-gdIIIS{aP7Gk+kX#@UFX}?+W_K#~=mc<w?Fdp+;c;jjS$-5p>~)EDP<=R6fZPeFBC#zyM7v4@u@)9<wBXAl2Fcxwup}`A9tAXnxfpb_>uI?#B0-5lHo}J}V_}9zvRcX?;WD@|KF&3BU=sMZeI(Y5_mvKzRc!otD83H`V%1&(P>I&Bk8F+o3?1x58wkiDrL04v7IF55@bQ?F;9N`^n<b56<(T!yyxP58VA7Ap>k0vE)m<17#A;2BOrD$4PR4rpvJ@aei1CbQx$F3?F&p$W<l*^u!?+_PZAXWg>!4RCC=DSXjhBWN$@q<XoMZz5=9~6q@L_XuUIcX`6ilq0-_O3(iy1mvwk&LAy13pL3%33pM5b<<AP*to62$V?MvyAd;wKL-HOT0-0snKS+O3Q&vv{NiPr1>zGY+vprR9)pvp%c!0=Ze=8i-JIy1faPCBVp@k9BOnG}yO@F-HzY=qwRnsR#{&pSw#x+qWJdQm7mWB**mLii5ZWj$wt#S?D^9L`gEsU~$i8XqpZRm)>X;vuvNO{tykE2DPFe}_P`lJb|SXORCl`&Zfz;*BQgmndaie~i@8kR*aXp*9&7>Bz>`GiebPBf6Hw6Z>Vwp?8RcABh8kA>RPYVr91gYfM-9X6usZ(qJGJ(OR-kwJ!~Vk`)&iAc?q?qLjvYqea9){k+Bw4BAQD>F$^!9ZTtf?#(B1emU-3$@!;ax)0}2kfR0c?@i_H};|ib1Na%eGrizau{<5AsRT`Kw2sngk7DIhJgRj?b}70@l062D+INHNR^(7!UaDlNe<GYIn#&EIjQoTODA`>h*2E$rk3fOZzZDcg(k~s!ed+=hn|VE#u@`L?;$R#nl9zL>C6#tR7oXA)&fSKE)FYWU((|#W=OkFi@(&}O@8$%8>TE;U>x^ZWMVV2w}#9Xk}#5!l>8cFw<fYM4m%6-i-7&Z=N0A8$vFrwE?jC6Ss=D4`%>df<@;MeL6!unM#+q@Kr<HtWK>(a07*j&i{wq0e3HH2r_tm!=#wyi5@219I;VE<5Gb2^<ryhKYI1AH)%>uAV1>)KD<Qb~@OK9v)=T`1j^F{nWey0~I-t$roI6m^RP8^=ibqcpIRNTBn47?wHI|~a*Y3L+e~~5ZDMG2?<d}vAB^5FVJi5U(C<>PVyjFW`wVh>Q^oE`V(QO?9npl@-OVirF=#L@!73#XS;drYHInh7a)-qc!A(az9)+|=g&WmvkHzK(v8;F`0fgg+OS7GhQh*j*ljiHsW@I-&8>I>dD-b7$P`YEyo%kd??B`RznI?M@!>`K8Nmol`i%XdHgv-gsL>0L2^*j7ph(p^<?2V~K^HfB7#-AEPEkxTagJljIrtK~ZI{>;BYfce>j?%|p=53#k_C421wBg;uGzU3K)M6=U{9)Mdo;@3Z^_GLvBi;l>2)*Ol5i!p^298WVfFA@n^fEU}L`c()3b%Oo*sj4_VnV&|U!W|ca=jDIZ1%<_fw<tJKoT+3oP5X5^f^6)MKt*s;SgM5x398ND2gXdiju2BH7^(-CD7&Q1f&%217YV{t97zd<GO)Q}$Ut2<wKX~tn=~s6eL{M#c>a$u4&mlP`h;W50vUSun^j{ljmREa$*qGA(<vW`#k0eS*8N88))YyIS*-I4qk2Dc>=s>E*c2BD0v0_i{GXPdG^VPC^6Q>@D$^t>A@(CduZV<N$q5y3UQlA9nS<ETMz+Ni!rZXP%k&?gL!d&me$O(ol|Vjl$pX&h2T!L&gcth%V^(UHJafUJ*bL0rh)F|!l?@%F59^@J)4^QQqsef@T+~e#uEY)bSC6r%(TEwfK=L9}$Y{!ID&7vSr*-=E?UiYiNXDK%CRNcoBj=ihCRIKC&C%>Spb(klqV?m2@Z4fsXwi|*Z%fsH=@t&7Ds}`^e-Yz-^x6aZ4+#RP455sW2trq6TB!apkdJ4ai%p}=8|wpRDioW&xStoGlF3||`}dg&$vWF-G5EuROeDN3UuUc>g`F~dw2R=nv`x33Vv~!6Z3oRR6{}j|l9A)I^TN&x4|88gXa<WLAiHgQI2A;x!k3WnDR}{m$HvdYcL0>dL~;qo^*}}$1bJjWjEWM&c+TVH{F2*Vq}VP+D&BJ2>$c9N8X{48&i+^I@LG16-U>*_kCaRJC1RM$l)_c*mS5W|G<k)a8JU9epu_!cnP-<sW(j6Ifrz#t!A1}5ONu3<ChmQRqCLeFv{lv<pz<#MqX)UVqr+<k2B;NU(Sgy9j?5M77=qTzL{BowBq}6Da;^TBE)Fj$_c*nwjNanq7T?-fZQ6g6lXb#CyMC^377;GKKP}iwcYbaqRGCNEu<+1t%wEoHc5;~dAh<>UA(GYkC6Zz^sUd_sYt$nRCUe!ZNiEdDM+dNiz|$DBBt*%`2IMH<Y*!XYQ0^f{$lp>$a4R(N;v67SSE3G_$C}(N-o;}NMb41&pMYdDN&Li~=mq5)BMCtD!$|MnBC;W%1v(B(8^E_^7)=fob9Pv+x{Od`Xd)|ivH0Bmh%28dS1j-hk3R={0<?Dm(ah*&u0U5i^p5^+)C!*$<p9vX0vq(CF6~;O9Te%9ygj;;ez0^2EXb$+H!=#5gI`wIV1oxLO?Y?VN3-Z(C^=Z2BhUm4U5@K{Iu8%SmohX^HFgrsv-oR)kZb{OTLSjskLm}a<~9gPZVvq9NkSA{QkuMYu&ZJ7^o3L?!YpfK!rfRhvk48vm}&G!D*|NfL!~R-QtY`AxE1ESn=)@<RcY@Ii;OS~`~^jWS1kb17I(g(R}hLMX)yA4x4Vbe*j2TR2PN+AY~gUO#%ykbB^qZwWALTo=p~D3e=w<1FI~&N#O0sH32O42tqsM{R74_hNJ{btEb5Vl9!UipM)4Z0?P}(I##jp1%!qq{EZQ9kWQn*;@}V8;@Oivi2Op7F&^_&xO0P$cyKe|Sj<4<EZ40sz!s|I8K-nmMZdisiE#e9kj~599YQwRm1vLG^KCR{gVQCuL71Q4AORw}ctT{u0jE+@vaqZkO<j<R$t%X+4EQ44Jq3i?;j=rvmC&JW5xlX7k9Ne5j0HsY6HJx3&6j~PWXn7==Pu%z5R2NCu5O*oWR)@Z4Wk1hsZOW1rKy;3dRRwBD5#F%8f6*GNXE$Ft;6!&tAk_{cDEdFXh(9Z1NMVGafrXb}sY}`uYay1r*c5L<7h`6yQyR3%H{7R=!G5jzcxeoHan}Sou(9p=W7Hi?m{~dJ3);S_Gtg~=^<DrUrm0M2^-FmF$={Cu>tzc81CH=4nN-Z?(kNrHpbcwu$c3v)o2ls|+tjijHt7iLg=A-;Da{B&DqC4eWlRa2^$t~&Ix6$H$18N8TWgpR6H)?aR)(JRv@m1jiA+Pon5ZFj(qWzi`{F=-;LLD574jvok3}wYP8Re%A_JHnzgfK+_66K+1|Wz&`A#&U%!8=4U>>qmj)J}{P9!9O!PhylSaF*YQz@SCXU``<lt@l497(20{cF8s-enE2IY2Du%JxOle(`jdJ%|T(m&Or&QSS%TpwoI8a~BMe(+3*b2P~8oL3^;(radyFt-44GE+K=Lz1R9#1{oR>QNh?+HaD>Ir|e$7`hO_ipXiRVJMo)j&E~rhZWzS<TPHAsr4N8BEV0IgMtOxW>_4MYvDe@LxwPiz)T>-8(;>fiq*(5%z=DJ!BSv)ErP|sGueLtx30&6u`9T=?LYjiQVdopP>=G1=Y|nqaP)2_RT$lku&YDijbJ`xRkId^JjZ4!vyddS|`lNGKZs$|8ovwCO`%R2+9UwX<tbx7vRqL302M_>9slpt&w#G8%#Ue2YG_uNY1wy=c_6?8*t>{La>!pWf#FzXC_sSOGy|Ww=cva&`XUUYb3Giku*Q~+OjL6$QhDwBBnI19=3ZxnJ#FbVuQ*|$YN6$6`w8bD_8=sviVTG!Pd%iEnQ_Tk!4H5|k&`FuLybiR_m$>w8IRUk@WLzSPD^ox{Lrcdgl^QLD88m|Exm7Y4waIP{{P-?{DLEtWfmtsytULwN4oc;RMTk{-B*RLC84>!`;GB0SIc<ECC>7jyNr{pDTq+6QiScH|N-12Jm?>@*Cl^WJQ_Da!M096o)d@N|ouck$z}j51!CYt7M@rg8jL;`galrrVkW{=sVLt4S_$6Nt<i^HR{#5m+`Z%@2ON>;JFS9$E5EQMKntV`kFD~!A3WylO#1z%FfRuNFIoiPsf|nq;)b1p?37)tTq>dnQK?-RmByk@}CrZ!)!=+ek+IFoo?T-Iw^V2wYz3S}Vp?W)%fGY|6!+>6qzaqVN*ybJdh{NsZfiXI+T{T!s0R;4^4;)+rG@ZWLVvgUH^e0y@jW)%A)2t%`l4bRsE~pb2CFdE{4w#Xh5ZZtlbkXhw!?q-39IUBgB~EaGTcI*5Y)L@GJJoPL9eP5lTUErlhJzM_ya6J${vh<R*9X(^xV}pwrPKGeBc@XYl;J}qcRGd(1VAZvhz?+AYjQleS52x^ZGW_a?}97Bt%p(V4;c}$vf`+XmDOXGPMfTX`h-4kW3tDa2PFxTtz`6RR9RWRh$BXZk{;B0uD2=1MvH$Z32tJ-=P}P3^jp1aVckZ8`=rLy=2^611t}eg2(!yB0LQtK2iH|Y@`JIr>q_j2q~*}gsr9F$pNE%Er5YKg(UGkVWkTE!M%woC$S$zmSG8jafuZt}q7%^B%l!AWG1P9=IG>I}rf;IR5=8@J)jYY{`{G{%=mj=YR2n?7+&FP2ADw9p^a~|_p~0aq`|fYaG)A!zoEhR6uo&vq0VeM}bPn)>og^wMKFt-ifCKP}^t{db1rX;wk_Rzj^A=&#m^i7aO<Fg?x%h#d3%I+~bvvO&#%89@fOc24_uN<e@d6#Macd64<0(<Yw#DnVnlWV#`$IURQqZJI7_?q@HszAK@QqGofpCBo2i#h>18Js^o7lp$cu=VklU#zAH$+eXU=S;8(2ucQtKfVhpccy(pmdm0jZD8h2g`1uN2L<FaM@MwVU;{iz8GmJ;dDoXnrq?xQ!n}wOk<mQkHS*zIVBoo;VF+6Y@$PIUtvy>hqIdJEbWBWKIkE6DuIYmkkKg*<VALN2Y9T0Lvi1bv{oHCj8dsVRShDv)E=v}AbR5kI#~Zzc#IkTWVnNvReDL{IFo_E+yk8gg)1f-0%4uhG}BfTs+JQM{GU~!7V;~2@`*nLWpa_9ap$lh9n`R;#4BaI_xCdz<c$RLO?x}b)1U5`{oNIoT>8$DiE*doMhTn;^#^FUJCjSK=Ja(ljh7b*B$+Qd3(^2$B#}aJX`anT<;{s|8nT~o`?Mc`6_=$U^|XseL9TP^?8`|cSKuiFP)(*Z!kv25wt_zbvE~|i#8d*>GWeFnO3<3M91mdJk$yOXkf#4wmsNdPW-7N?%ab>YAE3NfL1_6G6OO&RJqWr^Px6N(ywF?_i~$0c;2oT~DeQoJ6&@9OTdag3(m2m5F;Uci2~&uNPGje~kuvYd3bbcFb)bV-^#(|tbg78O0SU?bZ8?JubK09=O*7Asn1F_CJb)^?l6q(5`1arm4rED)sFK&`O`u`?Wt3rf43<DKZ2DW35h@8rKpF0<Ld7NX%+E^{)}h>;x=~t5$o-{eWZBZ2toYV&y~c!?C?+GSz*bohl8gF1bPs+l)US^c^tSpywETepQIGYAcQ}LeK~sS2ZE{ttm!!0c>5NsFRKkv>A5_975QW!+IKcp7pTv^>{q_xju~xr6q@isR*1Xxad7I$^2w!#ivtEn?PFUsQ|Gv<Tn7=7f3fv~uKWGx1N4;1*R*H9;UB-k0qn0Yb?8^6AZJ6DY3S37O0Naf5f*BnLH|A(=0_!q`fhk6axPB_oHrM0Pe<#!9c}C*;T(e^4?y$Ox>j{ROLvjR`Hg{U}w88J=2HwM4q|v7=ALb~kRFOrN<6xYn_ooX+s1CIrkwc8GmEB?QOC!2L-QJawo`#Rt62w-zi&EtXxP;i==0oWC|ET(Q@H4Q)5xjWwHKX1zka@h_aIO(spodQZ>oHaS0H^_VoRGtT9SiI4P7_6b$+TY(N+9&TE~74C0v)s^inabngbv#a6psEG@uJ_iko@7ee&F^0ra~-o8WYg1cL=+UEicLhFbGo9-&C$K%-k!5)?)NLM|Ao`g@vuRh0@p&y`426vnWP=6<dEKyH%e5PsLDsxJ2DU_iyQ33migCV=vykXH5aO=cy_MidqMsOHE{QUxKQJd-zLQrBWpF4Y(lBY{`hT$_mLJ)Ir?=d3_eGK}y%&pBl8A*&>BZ+2zQ8qoIK2Kr|c3fEz==n)7#`7)&Ek!Qqr>m{8uZ>NyFPjW*ah)sm*mfvf~3^SAc2O){`^tVgO!1H}~X)&DBAvBMWca0Dt*F+4}$PN=2>aI;~G_`+ZB_5+Y`P=kY~5eNp2^wN+(jMic8P{RLcRBa@DBhyt^obdClLJTRTOev+vD0kZ1-4^1*7-PdTgb;iK=mWR|klRaU_Nw=%H-><%WiZCC)o-dGG`Lmo#V19kNMeFumc}Ginh1^6Xc!GHCPm|?sWGDon;B#<t*M%kWYDQ@Ft(Y&tPr`0iiDlj6mrcBC?<qpz>7JTa@2+5HboO<v8acUuZQ)*yiFD=X>QJo1!N;a#kOyo1*Zz*t%dQ7scKRz!?76|Ru@-{3Yi%7WGwK^jO}O*tuyhiwazBvl6jMb&X~v8G=yr4G(jLV4$|y^w2jHdg$%4UBO@cyP%C}Q(7ee9KmLvTyfK%pv8j7-zsJ?rFFAU~JWHxu<r^@PUTo(aOg~uX=gUTQ%O-haCmIvNGb^7ctu?s#5E3y%rUwlv22U(<IDQ7vtt_F?<A$vcVUr!(!IjU+ZZ4U(-@a@ScH?dLzRBp?m)}F@k7t*yO(!vo2D%_s4LQkOQmEPSIvKqmbS}F4ca{%2)OCkZ#@)y&Uqa{X(E{&F2i>Jc_!_>qD<>>$2*GEU|GZJ3g!`WRcMq~_!+*}5H>^}lJjlps7a%x}`}lm6V6=PdVVe@DT_&2=B#aBsS{oZ14<4;a^Pa5a7nj+gd`@O?OWOqzIv@=iD!I&v5M`N=1{WR|9%N*wR#+GuL4m?GLBjKiLUYa!nK?0<3KB#<K<H#hAc#x|2GNOBGb>HR&Z(V=z2hqS<Q$~jM@~nt2m^p1+q6{!2MsV-WUyTqYsHVcETQBly^9`cKKOW>J2K79+yBvpxM%a&{<V8!Y_)hHDpsAl56MW^5r*tLcm6c{-dRK4k>vLw|F%5-f46Mhw&&&&+83KnCKK006E5_>_?|m<Zl$)mF$7&UzquZH*&A<Y|FvO^5AI8U3zwTeLfvM$?tA3p5hc`T8TI?Qx9pD}J4=5b-;>+@mN#T2w^Q%vqHa5P?cjUxWn}mF&g=U$%<l~SbtUsZkL=Oi+Zd&DkRdxLM>H3N%=`Y^dp{>1{@dpqe0FykpFfQ<%I|*b+FN`5Imqr<VSMP!9v@tGE*Cn<o{{l&<;rcbWyjz4nA@$du0sf;E`;q$)E`FJz5O0?ygnt9qxXB<%V7^!<iQ$x9x#Ns`Nj3#ZvB#D+qn}&sz}J@XW7xYWlIS@_|Lo9bzC?{G?qDaT9ZOd5t7fO6Q&cUlP1DMCX5ECGdZ7Li$h?fhIms%8!A9R=p+M%2y?56nMO91t7D@qrwYW00D-Cz&Io5xMmm6|YD9xW0|KN|W%6fs?0>r*l<U}IOZ)BY95bdZTOn6~EHNorzwWa&ZII4oPav1svFB1g#$eoMxtk~p9AwBZ%5~Cm3_hHIT}K)*jo54Wb~)mM5Q&(|%rPg2$edBM?=oFlxnh*a6j_4{Rqc(-IG6^6yR;jSg#wdc69goHX-IWLBjEr^0L)3yXvfAy(vAkJ!bgUK<FQeXj0Q<PFd-C3nGYqYKnXxP9Vh{ZPv_!T2R}NX5fY2$xsHwH60u-9I-Cg;CR~vDY-BntAdn2lQn9fd7<gnj8IKA&EEhhV3IiBGhY8lf-Qcl+LM#~Y`laCmkN~n^0tzB{e0+R3Mm8491p?V<0BJaYCUaF_frEy#aZ5*MbGa}UGA;}Urae9qT1bo@na^{8Fd<TUI546a=}d6kWyjDP&W6If2M!ewIu#2^N7K?nWaRT<3E6a5J{2Z(KAg{m$$&7u0n(x9(0pt<9t#sFAX_?|3KbV3ND~wwmJSaY4wBbyrPG9LGA<yG4~eA%gANZ7Pv_!c>2zc)SU4Y!#lkuHvFYe&U_PJ`3x|e6#-qXD!H$Oe=dgTaIyN95jmN@+f@G8NvAIMb@w8=V$&ZEOF}QR$YceA2C^8+MiPR(&fj$U<o0yPT2MK9nVv=0*4=F0?5G@Xk>KxeZb^HKtRW~`e-kb1)HWlQ7h>NPO#J2*>QMaEuhS8C8)`|Pm*9$lH#OVm&F8fz0IbXP17lke*9MI*G5j`euC&R7%8Wj*>Gp{e~Rp(maE3bUp`h1!D$!JOUR^6X>gr<`Es@-=jvx{(5KGq2<j2Kv-@Ow`qN37BtJ;Ne|Mk+&=7to0OpA?O*tXeav=v>W>42Hc3?%VDcTg$*+lFceP7LR*vK+?bix*0mh<?Zi}-um!k^zS{WO0jTRGP}nGelo$i_+WE)JeTB!?G$5*l|!WAuJ2?59p%b(zHfo}TuBlHnm1yTxBIZI48&aqxLsC#?-KGt-{-HdxgEqKp&FgDE0my#0w#!9#-!C-=emS&?v&Ikq#W3Gg#TW3Ukem{WFh#h`@QZARZ6IA={vW&H#ty96-X7*1*wB1Nfu0WTm7*<dtCae>QxNBSE<pVw{=l3j5Z3Fts}WWJZz(lM|HEwm^K?u#3C0(7PLYov<Vv=xaWX1(1>oB8Z2ChAmI=FAy7<ENJvDe=*C3D*ddk)8%F*uHbqWyZv^FP{TsJU-1IR<DF$5XQBzex)Nb!?MtlTQ7Daynk5#9o9UzQ8mc<rppU>kL!7NaN3(JB8q$AD6Pe+JSs8UR~v2(c2Q98#TgUvL$i1WDpYaX3$+ZLJnlgr*~M}6>PFAdF)?Ha<k&OL<suRUVQI3MYw$oz3HFnZ@WULTQ8|FAK=<qxLU#rXAcEEAX67iH0f6f#$0AqqDnggu8uI#uVKCbXqOsQ)-2*Jk>EaYNV^TsArrWfjvzB+aN|PSuKwi+w&JjV6;>W;FGgv5DfDPB9(}SNICGb|Pg~`V?c%*u*T0h`p>LhpJM^{H5C|v1J|ptp(-Uy{6dYQ5id$%Csg9{ch1zsR-pW>9iuKYF;26<sbB5I@Fw&sY5-<!~wIhTz=P@)*P9X5q0qCzh+Ni79*}VpJ}>>%P5(MX+%35ttLf3IwKyOsLG<uVs-m`CKHU-KG$PPo0L|4KA*-oZK5WN;xl4$+D}<nCmr3bqBSv=>6#)uFS8(1q~mg`qKS$)Kuin$iGzhwI+RRKD^zF0p`3}bI3>zqpv%N!g*1BU*5X7QQJOm|4LQf6&uQ{Zm981OCOk!%DSGKTrjN#C=ulG?O;rcB%1vroh~Kvu>bWyDsu7zos*`CV_GumJ5i#9#Fr16NGWJ4uF8{e0B`@?R<-c@}9#^V|_~7GR{(dp`uas{czg>yv-n&=WMdvI{NW6y-cA|Z|;_b2bCEWSMzkeOUD=tBk*Nj5=y{)4brlZw#(LA$xv@=5;W|<uqt$}ndrpV!Y5HegDc}r##N&pBR{AB4Z-(y=CqlStF86?*iJHqGxAPBTwK8D=U!Pgk>c1wPbBe!oE{%fvzUQvwg9F_FJP8v@l4V6SJ)aw{7yY%Mf5$Ws7Zu~B)YX`j~w2l{pZQka)r9dA~%}1T;M}$xyN#Gz!6d5WONJtk*8YmaB$j)hSV;I0Z4-%j_Ge$z<ks{B<CH+?ZW(0GRVjm|ocqSPn)@=nS>>@GY6f#yQ)=98exG6X~Y?KkI0)~iL*ocjG9(uinS{#my5tGW1<eBUvGjUpz&^|Q3tL)90tYU)bhNHp7hp3Y5UR#eV)<NC7yTn|ClZy?5MW91Pf*?sCl0X3<UV_vBoqT}zqPoBYWWitu&h1AB{`fVfnNzcgsEr#E5~+#)L#PKnFkt~`Z@`#~6tmc~CJ4)c1Lqb~MGKgqD^jf>F%F)+SV_jFL9vTAqG?1d1Iv7LE*w=0!%T1#7bsLnU;rV&<sjs8UcneFL}5dP&r?H$l1Tvp0)`AfA#|uzV8{TWLY;F8-Vi)O#1u_6GnlHl|5L+xQAA|yHdLakQ{%^ErjnBqb5hk(B009Aso}T?yVGIpFPk5)hI0*)jud(&8UXm+=4<iwgRM3H{h(4%*ynD`?f)Tcmyb}LH~rU4qg?qI_7-_3hCN?@&AaU}j!r5V+$R-C7Nm-H{8h;n2;oAALB;OrepQEKD&yN%`LFUMML%uOqc20bD)+HE$*m*UkI6|s86CUG>YRFKsdA&cUFE+_4(@YjOjA?5tjKQ(VgY4jXe!sFB_52bhn@Q>kNb9KzmWp%)O7+3jtRNabi4-3?JYyk>PC6{fH570@muVy&$7WqY_dTXefO>Mw?60r!O${nOf+JX@{J*+Y>a|iM1Xl(#2izT7^xL8S#qn&QDt*ZktA7DWr49GKXYBC6VB9&M!V3D%(THUvKVBK+~!Ckg1V`#Dd&Q5u1NA!E)QD*qdxqS==w3lCC+up6~ask#6wsv6H}&2V@~YQ74ox6W`#p&HLfLJVT3R4?)8z*z1{CTH=Y?bShyfDK|=+@M1&SO4V;Lp0mjv!fqK;G#a1tViZ!vAAdv(q7898a0^;F^h<%u|V&bhd18duJWgKSZxcxRx6iJd}j*2BG<x;ggs><20Z|kNcRV~G0^Lob!ByM1&@<M%zg#Ygx!Hu8BNQqR#Vscv*zfDw}qJN8A3gw$yj+vWfeuwBkX9;PvEve&fqk^3zeJK=4v6%CU^n%MX&1qt~E99nSBmRX<4XHvbn1!3Dk&9&Hicq7&ZEfLjB!{tJu)32h7vn;r00|5LfD(!d{m>siOjh+F;>E@iW1iKtv2d0JhGG{)PBp5UmZj+marBDbKL=m7YZsxr?fCs2n;A;?yK#G0SAUtcv$~j{3@!8^iv>zSrGzDkF%ptVk#D!X=Ap2NGBr$#S(kb~S7+*UI+E0>et2+NUps=<qnK0g3oM{=JQd}Hrd0L~Dw}k|CTu5&uV{+Vlw@cw5C?__ktu4z1Lpj4i7uC2-sokkzy4ll4JEUKw5vvLCx`SQ+j}G1M3aeIc6?3Fq)cpQ1~UWQD5SjcH1f7}!~}VJywfC!C`?_Z$}(B3M=g`8wBIxJwo>jEK|;c|imy>XY%P+JsYSH64nADW%qIOdKO$xr3q9&=*mN-`d%CJ18*Zyow<7l9PQMYOCdMSp%?z>!s5H3fwHg5c005If02m%9lnBJ}Xf&E7S(@nw<e>=E3lK%rKq(|m5fue9&M?5hKmh=Z0D=Sn2q#gR<q7P`&)8E1^h^w+1Oi`E0&vXl*-7&B7w|E0_>@bm2^7uTBK%P@U9bJkm=JR=yBUuyU~$Ib(mff0K!>0!YU_xc@rVR3hn^9aRHjia!%wczx8j_+R0=bhpgC$1>_K%C%}Ww82jCQVv9nNl)6No5m`N`5(yDfzE=cosbu{)(Nn;|v%aSIrCd(5PXLaB_$5&uaJ#+{bu{h)Uhi8aj$)v|V>I0!{NMnase%+^h6r^S3OxDW>CQ??z)&R=!CYVK!msef9l<&(uJj%oDX%xV?f{QF9@NCJBI`+RN6^;Q6Gq_qPK{dqQJIyJwqi+4;L~P#eJ1-JQpNs)De)H0Y(458rRtKYLsgRHW$`wpo3uyW$_sv{Dot%RWcx-2*uc3^B^$fRS!yX=#Rs_ruu_V%f$(2Z>I;S`0V7oNIxw2Xs**yXy9cwCc+R8-T+}x0r%APt7RYHSWkR_y}duYAzwzOEtq)hWH{lIBN(>aR-O*cmjxJ({i3~%ZJqC$N1OPTm<DY+EL7R^dgdwf`CU1^67uJsi@E}r3oX_Li+yG5M<sjYMtJO5m%>zqi0C@KLT5{cE)WI!C5nosXfK@6~>0>6$`sw-quffMl=qNuTPDva&b=nc61HzCS|@aTXlKkBJXXn4(d^(7Bi)D@Z9g&0v%Q>L4WQ`%l6;y3u6#}cB6Y0<?==e}ntiex?d2M^!jLc9pe$%H-|GiT}BSlpbsb7kphn#Q)jCVD{iTKrPT#2Ig^xMcGk&)<PhbQbpkN@JFR*5)lx7x1wfxJ-A67IdH$r$`Ov@`>5bV?(4PN5>#TU4ITD_l@5?<)})f@V^;2gBG`rwW}i!Y=qxmzOSfEP-f#1iQzkig2lTR4PHZ*3`f!l!(dJVXG70_3ik!b*+|{d&ib{yD=c1qsx&M8^QV8wo|TkC@G^yHwO9#w#i<gCr)tB@qx5T)F?7ht7fA`%(MV6Eg&N%|cAqSm$nu1H!-!_Z=GWFua`|N=X~N7^At*gIRaeqk<(qC5Gx%i(>DMnLZ_003wuE4^tfjF>w`|{C?Y;2W(2c=xiK3|a{VpaOlzZ|&BOfobReT>n>r^66hcTPRd+Pq=miTGW>(@ZsN(0|mV;4dAcX8ZNBEUTk;OBuwJJrxiFIDQCx_$-`a#7a}C!+K(`^10&(vc`U2bVrGpk-iG@1#z}AY`u4&!7!ArAKlcx-n<+YkM^_aKPHZ=c&YRp8PCQ=eE~BCv1>2xzd>Ep-L+)C8{7QO65pYqJCEiv=ULFiBzm_d}c`nv#I(XWvfv@yAaliW238&TJcqi3VlTIyjnHEwt2l#<I!Zp_DFa2o=5g5n|b4rY0aXwj#YD|%j<?fA3jrypn@zRl&$a8*%+>f8H(lpCvKj@q^U?(6f}~Q$mN?UDGVbb;*C}QD>6WJ2#6wCk?>#Di>+&BUbvq74Ko1C!xi+ju<#DW?eK4mAwa2@(d$r&FlsWt?<nAAY1l;@ncu5I|0rVc4&QPIFy0ESk+@#9uA}cky?xU*qyVk~xa=mIs<O3`s@s@$DG(JL$+q~{!963NnEi)zooo5I5{V=YAC!nD*j<+YsuYR|4tUtx{C%lbYQnowgx95tVI4vSKaN-_Cf5BuB##y;5QSG7qZwIsZX{(-^e2!JjwGs-H@2{(ha`!<i>1o$$MFTzSJruxMk#eo94^f>;1(i9Mj&y3#q;9J!PI!01^Flq_w=XETWB2{{_E7jrE~-*5qwnGTH2%)4Ok+!N*Q)x0ibr)p=q6rC#F&qXPcnMNZdfQUM3z{4M2mTUX=R`0J;h3n=jRJlEnc?g$fQ=JC}i{4=4@~6oC{Ocguu0v&P5DZUqe>U;U8;Jr?Q0dR9pSPXbasrY6Su>zx+d7!eQtw@R!}%nC+pl&{4`je5xP&Va}Z>wY#CScu6B$=U*uXWtW{b}F&rZpVZKOp9s&9uZ)85YwTw4%QBsTjC*Ub!C^;Ya-9|F#hEN6QL`Uy_v%>H6)?ss5&j=fN5@pX|{k)+_TqoqQhOCbHx1w-mL!t1?P&z!VFdA)cu1`!eK#(8>K%kde5<0R1Xfc(yTu(l?3tl=-jw-*7uc9BT9hQB4S;f_U{xP0CCkDBXh%BIruY#hs$!1X3YO$T;-koWWt6nnHt9K+(#1*2%RRq5vj7yo@D8&xpCAf|Jv9V7v?xlMO(skh7{&Ge>`v6wsA?#Cw&63R(<f})KKT!*lHo%lWX^xQZPYQQ@wnnl;|Zl9nkw@|BIh2)&p+jD^auxJ_&Yg)0n+r_G2K4d%u+rFcRo1ow+v;K3`W-ud)6sI>sXcnz;OCf6B@a?1RPFStW4Jr-_}_Vx94!{sLS<%!*@o&RqiBvg0n%fdF?;tRBWiAm=yB2==>nQ=UFp5_q5R?Ab;k>Nxl_#>fN+rH>>aTP)2Cp1Qub0@a`bs{fH_aWEe<VJDRBFBD2od$wLv{}0FujhgViH`Ff0#l%GDrq2Rf5iB#ECUIDvV)}U5W>RYbBms#&PnV|Y;ZX!G3ScqKO2sG;;W|a75cF-ERX~2(1vFWOj&U!hu$Gm$G|$b;i9Ab<>@AISXELUK_Pt)H_ubzv_!gbH>iIw`_A#8x&B|D2mm<jqI%2y<SX;HycD?$(rPL*`ox8oYG5qcU+upQ8P6iNN5h{=qnBrgV^B`JAiX><dDw+J1AXG4dWr0wuxTX?TaM1(7UJ9lUofDzn>{U`3stO|i5i5{Do(ht8Y6`NWm|{!rRxFczVJVnyucd+Xg9Ib#w7ISG?;;)H07|_dnGH_Kw#a{-<KBnoj&*_qRLU1zkD#Ps;#qwJp;R7thz5gFk61ZVLRPs|7nt)Ch%^psQWC)}7LHu2d6#<IT6t*u+7_|*F-mAfGlQ!(@r6a1#_iIbuBkBrH!@3_*KedYsV{7qY<kC@)BDD*t4)6aam&<)MlBGw)p7=*;?jFH)&Ip?1ub5+?#9@5w~9dSNmrxwp}UnI3=n;T)<QLo?Nq7yc9i&uLe1~{3cTKfseX!khF@tJfH*`WePHx^i3&6l1I*y)7my69S0HF!MOxh*Wl@M)dV?}nWZA<GY|y7nWtj+n3$f5jHi$^)pkl$*Dx_2h=*m#S`tT7TMGja4UC41|2`m^<L=zggh4M2QyA$SFqRN}G7A|Yuw<pKxYJM&ko0@&NpREx#R#u^g{F{&n-bi?U{5jsT_~~nF0WUwq{~}a!&6?3+H!IPSrJFLE%mz0|ybVNid_9pRQN?2Cup@Gae$A6RCb_G$HH8lPSKRJ<RHP*TGk2NKcRpnsTl%#o2zX{7nhHfG-<lGg{!Pe+2^G9Lg_cV0k*24hg>mkf2j_>zWr$j4%s4Z<6ON-&`q!z)MD_-<%mCOrOr8jE0-Ke-GdeBsE2v?b<S=k5)p)6CbzZ5r0CvBC0Zjhrl|b~qwy<N!_l4BZI%LMiU;wX{@~+8@GF8h+!=ZCnF`9TIg;K^dj1z3TQKpO@r>&slNYEM_A$r^&uCo!jQaqfAf>p81=z0PtKN_ND10(}5OV`%w#Ap!v0nX4z4yQyn=`ah+i`~uRqmH(=(}Nw+>V_@;O{5#5j}$@fiA=^XL>Dc`0e+eS1#=6ccmt<f7}^w{ce?pGP~|*;{E9$obtXsLile>`7cF_7*KLY5`4>V#n;I5~|6gX4_~nA9lXGmy@PNGF{BMjl%tLHyDN5e$L^70~)6SOnA+CbNfyK`#GdOKDrx-@unGWroh7zQUxK;J|y0RQRd93jT>S2(iuFLN8D#IL=zKOVms?V9THcPK=l!K6<qEH@BQAPjr8$L{pc&}mg7)5C@AyNNcKn&lao1mjaW4oj<$31)|i*&;q4SXdCTX!F$94F|<ka+M4`h$hUe=_^KR181%7sN<u?6LYB1+yXwc;J0uGr+M_L%nN0f?@t8IgG<|ozcQ`)_hW)t?4A_W`QNh?TsD6L$xWHY#sGqw<XE1BT2`-Hj=rHRS{J$*jEh=zHg>(qoregQA-`moRjuFP8e{Ye55ta{OX02;>Ea1+iktB0yk)+q6qS^tK-Q6vW&<qyuDZABuF&o*h1`_UqSGiJ&*7CHALL<$#`TsCr1uDWMs*nj-a>V_V==kC!J2YiWL{bsUW+hwvKiD0em3z=JoOQ%!w!qM|$%w9Bgn{I+RPQ=r?01DyvuGe|V|3enq8u<HfTsbc&3G;DTV2xm-Uo)ek>w*uT5gV{cn}|NHFo!(1spy4XX!0F<?DF?OAtuyPQH9Br#W<ZX@6rr?O3lRC<ZJ%1DDr#hS-v4Gz)$o^@V2idsiP=$ku7azK6!~*K%8;3b4(<4{5CF0fYBK2iLMdIg`UGSWBEMc-+bgJ*P0S@@rhfFp`o}~goQ$B2uwDU+Kus)G^2&E+3r{KX7v?hY10u!l=dK~c^D`|$lHLj}}4yEH<hk`9#4I^DYu(C4f)x<rvXR-(~o*qSN64LQuZq7QLa8gPvC>U3?`off#Q<+(F^gw|X89pxtj7r%$ZJlEa&f8E_mlviY<*9-W>Ce?egw}%j2a`MNp|%(4+yY|XSa<_fb7^=!kuWt-Q&SrXE0`4IY`)NCPU&lIGpeJ&YGPVVZo+_s22Wxq|3e6D9asy$hrxf)y2OYooXfw0BTGcVVMgfd9M@z1R_k2Y$Pc#icyE64$A*$z9nkY*RW<(>KC7h(ya+vj3q9l@|4o0QcAMO1Q3h<QUj_=|jEPwrrx=tG!j!xY@#9Ehbaf6A%*r~xePNyzE<u5NW<U)nN&;S_esnNIgO;ty_m*|~{0F8ESQ$#eky)j3h#B$$1*+P;q<y(hz7P}*JVSTll#LSh8q*N4ZK_6IOYwG)7B)md?rGDUq*I`}YvtOpQoKkV6)vw-HR71)1RDW&MMOL_{;4WM6qF)kE1(nG-^bnH&CRoZa4-3kk9#d4$jdcnC1f9nG|LR4S8?JK=&AZ~)xS=N;KgO04shn)4)SCGVA76@R0IHGnkTTrt%^Q4!;GXYTUmOr*<m(xD3!3S=Yw_I?i|bO5TZq0(wA(F9z5p?icB855~TLi`O>=zSJa{ZFbbs<x!uOJi!$VdK!@|5*h<s{{xt%!aTm1t_JN{l<zvJy3CG?fOJ<W7yVv{S>9$h@{Ap)H-wvzBEC_~TyJ7n@NA8-he2KwN{W}r#aO@)0C>@i@EmjCI=9C+^<kz6XDue_bMn|BI@jrS8tde$qW4E(Op(#UCKdzLeM!eBpy|4B=Gt1D(otYvNg8RkJ%od0dC?@a4KRNpxT4O@p&r!6-gK(M%8G2F0l#jp|dEKn>N?*;yXx6yvApb{NW{tftz8i`N2My*-_%}%@D?lOo<k41+oV)dm2s$3MT?FXxJ%OBXZ1~m|OBoGcYPtMgsjZzo^vVdxV5Hrv?8tv0VMa~J|8@I8pMc$q$G7IAd;UsjzzR*!0%G6VOBF(gum|(*&DNmuFP89WaJN&Fn<6P2=Gs6VD`#aeV?M6+9Z>60Bo(7fBjUQs7>uB>k6r-XtEbH2+~ZSB*aXq&uSH2W{04=+0GMRWuCpoP8fKf@Q)vOk`k*Uwt0~S8m0Y$!hP}xs#jnCApZljpEQV5mL>;?nmb^E~x?+;7byW13@KbR+E7z?0S~5->n0yiH6wgKC_!zJ)3kSn18jQ$QQ<1V4m6pST_nGf7hyCb|Mw50{N0`l}?ys_`<m%Ie_OEX$m`rj&VqfDTjy~=%t`j6rS4ye+<*Z!=y|aT@xkv*xK*T;1AI`9$1;<>DVs3ZMQ&elsjf3FwJXnq%IK=lrL;y~w$IWNY`!ha}t36#1Qkpjw=E!H$B{y<>OtMwwSScS@#cGbj#o^dJiD6)u@bFnm89htJeorXZpgku@!7yEQ%DciKtd_hnX}EsHUa03%O!*Ak-2zdF=T=Bd1Cy0pqQOM&k2L6v?OjlZ^k?`~I1agMxer}ZqjdC6{$c`eeYaf3mbKb^8qV$Ur0|in0`6}H(?j%*4f#s~hK<OUb%=*muyS5vklsvDk)!T+F#unZZ$c~PD7uUn%fDd)9t{K{Kk1>fHr5}6SdQpf!5#k$LQ$gx({0Vm!nG<MYt??gmz5<YI3|w`t(XeNYlkxPm$TM(iPir<x;RkYaykZ0Up_Yc%<q&#5mzc^${)F!q4I{=F4h!Pr0@Z2XK7e~lkbql_o88<sLTvs3ToLe5&U%eaRe9J%%fj6_`kYX$85=^!h>@+CX~OWsenwjr&LS{XgfBRjbX<CinU-Yw%ku?UF?7!4%eJYo`e~eI9gm<-iLEcS3@DOJ^Oj0zMg}gx`j2%a$qQ8K5qpla6o<!MAP|>CHrux*v$=>jtkA-fi(`k8-nVd8%C9apli@q%+Csxx5!)I`^eeF7h22lIw#F^PtB0l>@*!^?*XxIP66TQ1fMeDJ~yMcl;f5L&wV{dNV|TAfG&)VHQpM&CRe=7Kw~igP1AC{f3rlw(Mk`!KBYF78iK`}u0+WL*GtX9ln=0ZA%3FCpIR8}ujgKh!k|*Gg=N!;R>6jxS-K|^ianXG!`pWaX5Xfpc{hOMJa51@tJbU=+bvg=j2C&Ab_7wv8@ywOF50F9Ccj_DId76jLZL2~L$52CLt0a_l34pPEM(U~+!YxDOF|wscndC;9Hu$O&!HgRs6p{_6$((%^AJDZ5*U!vLSRwVsjW2dg7fT>!_q*K?uswZRz)}>1Da{h&YcpWUPaYR?QOF!no~d$EP&cx=uYi5tLM4Y^5zQa!%jujbKJfn3&E``s8JlD#}8x*iJ}ANV>Tz!W9IU4G_yKDS>S4vj|HEtXm6uaM^_x}K1SnlzCqb64MuD{fv;%#XX0nHf>bcXa{zvR8N@H~6k`8_U@S`))+V`{V>XQmi<Ua!{)kdY17A~aT$>0@G^zYP>UQy0pp12EV@q#as2-IJu#eYI|GPJLlR+`Fg_9pJy0A_d4xP|Tj^ioAP>YjTZ7+V{N0z=FBKZG}wg2_>tvRgk`}`2a<npHQhtGix__f$rb{~m)GxrV3yg^O*Ud@Bp4U1g%@}e=tzLY-*01^Tk%}_j;-wZ_iY~$T~!ObfwZ*($Q2B-TAl1*=D+Td4QL7h=iuA?cI6@<Yn==6LAoqUNxc0>2d{4sRc2+tegpKkzGK@Ph3x&mEHFfEHU9F6)5H;K|Cgo@5S5plG}0%3@Wqo+)y#y27R0BD7G8Bs#Aj<jpJ(H&bnE&Q}gq1527r)$j97TAkvnO!n?%p+Hl!YRErnQ<NDreKV4xX|J@JoJ#4<SkcS(i{*TPU|pub5X>jN(38DJq`=w4x3WH+>;GX^))mFH?ND~de=<pq!=rUSIUQtl55N7kDT;ECzl;Nu{u@`q&~;Tf4bAMm}F9fvh{RSrZl@7AfPxvn9ormI|3XvTa@Z;BEfB1MS<q7`zsy)5f`b66<7+>S*<5X594$ltbzw0u-5g??<b+?z}#RxMKyk#@?)Y6h>fEO2-+U?&37OqJ`pUjRbF*Bb}5jl18of#&0>lI9+}e&9yL52Fz;^Cy7tQ61?ZVhO@>IRo)0W9N!$Y2>M_ouy9P!+Lu*7oLN8Qg_=hMgkD&RIA()qjFe6JkbVQ4t{-{XLclWK&`Hs)pomiFczb`$V+~G;7jGY$wY+UKHQoXeDeK{#mE%}`h2(4yq#QN-9!Jsf<N!3l?n{kJh0vn35^L_?3Z|i)%2~m}=EOj;|dHh>qS9EB>wBN*V>;rO(pq-No{myCM3@JwKFPy58vo?l!&PWx|uFg1Cz(G#P2fG>?bXxa9<>S$oDpyS3dxC6q5zWsWN+KxVQdNvdcJ3{{HF^EjKAX_?_trON+aY=mRj%x|vLOtpQ%Z+VDAw#Y8GWT|d4{e7=ajzFVdEE%EmK=31MIWldj@XZ!EN(NzZUG3h8$dK%+N*v_QPLM2rnVe4#WIj`InO}4}dTa|L(Y^kXT`0<dFFSa~bx!#IM>}{xGbdMjJc*M1OlT-3i4e1e~cXm+4`Td@1{Qr=nrN_X4>&p?@t<fV<%|e8-voPwryYk><?6d`&vAX>e;v9wTglrP@ArXP4)9$2^Yxsm()3OoYj^;tK;r&aARMk^-KYfyA&2eu?VeS=^ljq-6AK<e~mp8}vFGg1)m}v_Y?(cBsugza*SS=r#%os>!i^&UleJk=Z9)^$le{XdD(VGj(^~+QkC(Zi4oyI}?GnbC&Kq7$2KKENc4$P&#o!R_DDyP+tr3WT8c?$!FY$biCRtG4k-iyx6Ne#)+Qnkl6a7UFEpwqeBu>#W5bbonAdr)`=9*a7V7m!{&AjhnZ53(Ri7rsna#)#!p{c{|Vu3$bZ}z{?Lt{sss!7Ui-cElHN|rY55J`!Sa>H3r}!qVT(KbPJoO#%L{=xdS)kMh#PBP5n65j!D>0sk`PM}l5LwQfaN21AtTZO^4t@D@0xk_soq|oD_lOQK+6+R(a;nDd^^l#T#oGD@NX-5P{uP-Z?LdB%p}JF!u1wz%uuuq6s`ry)_~*3;t3>PXob&BqCX_&onP$p!mqr)Qc5h=XMo`cD$pv>h@R!0nK5vd0gxl*sUbuqjuuLV5?cjyD9fyFM<^DnbyXh#p-uOIEU7D)kwj@0orw20F`XCJc)rQpnQ@G&Bf|<vc0j2=%*&kUP=9$<RS|$^Gm057e;<%FgG(-EPmNZNAMzqN>T=D3H^9~<_g4~_U{DQg!>l6YswbBL4{@-$9>g65%EYh0_GOY1FT=3LM=%N49n+5Nb9<5w1l}{Q)r%>_x#1%FoS6axe99JUzfx6<BN%t$i7|12Ym?%YM83i5g4X6|V-oz;z!D;$i+J*!ApqcY){6`PP(7EQD~m6g+1VlU7fGliBNbg^s3MzNapSNhHB*kjZs(6N<s|HBTcLY_g{)Rwh#O?PVVWVWQm0dBd+u%uRWb4XiA<HwpS)$|?eNd0fUv2(X(g>Y!r1}0NaUPdbq(g>uA#Mzu(a72_f>(C?3!pUwUK(nRA*3Cg>E#~;POoUqfmg!llc<#M0iWD`1nyj54kXOC3^ajFn34iyx96?SvlmLgGYj2+cA`nbN}Z;@v`d(S#q*1H&u?_lyC7nZsq&5Q3L@fF%vy{0%a$lu*rRCDO@C3*4_!cAh=@wjduyQTn?sM+CyzWgqwA0K+vS|RX2pzYw-Hxk!K7|;0%y)uFLwQ1()o?vY&R-XM>&D7QK0H2?P>WYcpMWu|@iZ#fF9$2;08dYk^L~9j5N{-S~MTK(J?wIooX^^p2@QD&R0pEj>r^yNLr>;>ZA-bu8Jt%!~$1H$0FLJfV}ufr1-6)~3ivo0!+;F8P*DZJfEeb{;me+YCD}!WP(zC7TKAkivF3J*5$0XAx7Elc38Uhr+}#NEHFiK{GG3Q~}k@S~^GNsFRQFZ+T1I^Ntw|Yy(xjycA$ga8q<kQZcTK36uwwBJYrGSbGEYeZ=^T3lZtEWn~dZ%s>WrG5!iGEjHpV<``C*GJGM#Yt&3$gA`K4!cFpf5ev0Ah%<ILYNhZe&50Re!I4FPG4LGs_Uu>K6Y(O^bGe?1mXRn}ry{=g(SrmPFtS`FGovX9i<#l=Z}4VBgma=p3^UES7KkN&Y;MR^Pwxd{01ceW@Szyxw6p;JEi7Ios3$(Kl5!OYP8rHdqN6yX8hIzKXjjRBOP)!Zej`fhSg;miY*1j)T40cLv5de5jD`PU)bwe-Lj+$+h!!Yo0S~n1<D@Tiob9N~K*f3#?VS)BBhh?gt)x;SfgvW~qg0xHVJN3}oRXlXumq=1bby(Z_cmTILTEDWDvyUE{S6#VF53NaX(BYVjBdO^pLpfNEYy0~9?O4%$S_Kp^<QiUtOXgf>z?{U5X@@ecrsPV1)Tg|j~F><Q;sH+r?58m9`VV34rSB=5dwe(WNonsHE2UAi|c24a&)WB-qQ1XRZx@Vyu2nrG?vI6xl<TDUZ27!cJ6Vb=dz@jTyB_6k}Oti?R4dB_1`q7Si62k(TPaMJm0fL>ep2!DDUd#s%jxIVd<huTW8Xma4aj-VS~AMwTxUCd<N(b$F0)}tYm`8R_#!8H+S@VmF*RxZLQ!5FJ85PEusDwo-f{Eq@a0Zuz%i=5cwrQjX(>Iz&CpK1oG3?p(QQ2K&f9KD+UBs_A*ntOF3m8%H#H0{Ce<Vt3@jNWz8uasaUyP6PmqzV1f}=Nh<GZcLX?5^)*-ARe+$|2OlgARS;$-7<k@u4H$YlQI#hK1|TeO*)0bqjFPIz;daI4rNR9!zg#&Oz%xIVVsHQn`a+UXm=dkdXSS3z)JI^EL8>`*6bf2CO~p@vXsgNAJfwMGjay8ZvLElkjw9yFnj#>g5;^r%j@GwL%MM%+0~FM=s76&(pSV1etq<<bX(sA_#7uV$vwhoT_`^9~Vv^{7C&5yuI!FK&t;=G(Cg>87JxZlXw*qaXSc%;v@OQP${PJ#CccyMRnE+gw1nNkdcz(vo0EwDIT{Ha(21&dE%r+vKF_V;Wa9T{eaDyFh&u{eXbCi9bh3d1~g;Qj7sm#L&C4FXv?g5R9i{ts=HDd)@m7k=?leoCi&!X49l{>9LX?nLKN12UE5NpVI)1dj+I#k+69Zz9STa@uEvu-H*07YNV+{vskQ_U>2`ZLz_T9t-gNmYOWyA`2ad!dfL(oF;xiW49J<qYS7_iQKP^h4+^{ZKkWoeizl%yLrA)az7hV^o;iAAl}6pv&x!gARX<cvZeBd2%{Z!s@C(2ydmL&5-ZEla)89gA1x-$shCs5ope<V&X6}Y7XEY<5>AZE!cqufC4CUw-C1ksCXDnTSrI-9rbY#D~`C8&jU9}G;N5~K&g#s+~HSg+Wk2yl6M*FeWNSGV6MX)4Y6p(CvW9M@9z6{T^{|yz0BAF+{-QMC&r}eG^w9#v`cP26#isxBUm5K@a5t|d>JaRP<==Uf%2CT+lhgAZ0sR+_LUQx+k?`6;3m_{0CR8au-6JX0qLTVw`+44MnvBPNJ!mt4Gi%2`YtG8af3gR7ru>(5}?Gqu<UntITb1c-pT3d)+w6miaOK44{8lV2*7pa*0V3Srn_b0HhrClnP3liRxO9(6v||+TN;N1U=qnp*OKj8Cz(W9@mHE)gH;m|AZD3OQRh+rxA(JHv&Fo!iSSwX*Fm)EMr*?a$>l-{c2D>9)Lvna3C-cjJO@FuTJLT-!zrU1cc6J(DgCKXf+~!)Nb_~!4RF>-Bo9TBg6WZUg1M@x&o1*t-<mT>M9{8-Oq?TWd(h_XkU(J98Jh|EXxq^N6V5OgLWz@v+%838uipI-XkjS;tkuq3aj+r4wz>i1@Wtb$X^mbaB%EMQ`{|W(!k`=9s{-o>tlYI$kor`E;Cw76=0|H(Ng3O$;ToAo9H}Jp1%rXThkb68WEgU!@<!ZZzHoov7jYIRFg6<Zfqzdh-v9=w=L0@%Gk04LcXW(53RNrZ%^P%#H2I`G1orPZP3=l>TD7ZeA}^@5>+ZHGugKu_hv9v%8eN$1%MJO|m7$7U7wpolrAL<p0^0wcIeAUu_xM4`Mjv@q1Ha{6Lc67!t1G6k>noUEv`7@+=et&Je9RMS+nT-#eVL2<P>Ln{|1UnS<{dv-Hk%f}xWV!puRmMB(J?_BMN{APyqU|LIJo)~pU#NRmsNm+tIdI!P^uo@Ilu5z_u!RxBoF?G0L{FYU;-UhUL&ZH!k&?G%yppM9A<)818ZrRWt2rvb0Wz%1uu<y+2=5)k#NZNjVk+A%5i1eV3D>kTJC7Xb=6OiMFCF*VE#LwWC5{JWgNyonJ)>sw!i9TfxmS!akeV7SOFCd=um0c2IKI_c%RuPYjxao6LF@SR5%+bu6>bfh<XD}@bq&+mJy=!3YWZXzSxXFZ)gp2fZ)z5Nf-tc842$4SkFpE)u%~X)sst!>EP*8FAQ<5GX6^oyD%oW=SJ2frV$k#TO;KAbN)nuYPttd+4erQr!F?otyRjv2!{u7Sm;&R(+=?vvz<^5fKSRJ@M%z`qUyFMJ1IzK@JWhWUhJA)UaSRN_*4+7r1(KSHmT8zb=P?sKF|7|uz{@?5H)3qwZ^BebA0lJ%GC(h2Esa^57hF?uO;K^(U}i0P<IIW29pQjd3Cp1Js$ahO0%&-p?AR7p9NBZJg%ld_^|NAmibu1W{_l}?@jWi*J52ObQ?i*t91Pw=tJk6f!m1UZakMJy6a#)9^J$K=zjLW(C7_#ZAsPkRX|F9?^L!{Z@ZNGQzf;=js**TdW1XgjL?Qy$S|CpJPd>*E)A@}Ff!6lMWQ>$_6EW(3SAPeO(^VLIgtI(D!Ba5T0kNALnmEJ5X=k`)_OR`ZzRnq-c)Ur$Ifz=z^ifVm0%%J0~sjy2QlRw&NN?y>YBU8aq|=blcBy*&4PGDWKZ8UU^1f_CL)wB+eqkr*^q3A2w8ndLJB%F*|Mz)3kJJbl4mBC_gieBVEqs>5ssE&aKqQZ<O|FDM}AZ&xQU=dwsHBSnT6JJ;~oS`5LxBn(PY*!@x)!kQ-2mB8u{bw-C5Aepw|iC=pH2cXS>><=EF0!3^BpZ|LhOB1kppkK_fbK;l5v>y;MP+-EFLn&U_u8$e3<R#wK#p>E`WWo5~B|wLf8cr&g)ni!J#X!)EMNVsIE;Ts4zsjigAzI3#PGSa&;7qFo`$L}8|=+w;jD(?Xf!r<e$S_j$m%gOXR%4>t%6V2gK=?C*X%3g~$tQvInHtwlv&d31ZPOo%1yYa&U7O&b5bWZudHAM0%^JU4Y7Yx&^#i<Oh9wqrt0IhQ6Y4K@nN0x>o|*2#()-aTUXGSpIrBxG@zK+L6(FGT7-#D@)7h3F<hB)<{jj0OgzDx=pSi~!WuO{C#JzJROgSd9_}R1=#b?@L@W2P`uARdevcgoAjq@Y^`Y)dJ4vEfz@vomH<GhaqgcH0sNZdo_HCz3TO3q<Y1A+3Df1i?Ps*wX`PI*i$i_hn$Zrof{_B*Xf9WO#iV55?90~cVY(Wp}eY_^!b=)K8-zHO+wpcrS>j6vci|EYSf-iBgBcbhg7`TU$EHzKlX^GQyL1rCS)Qdm8Trmyo#Hi1xlt%Gzz<FuFRb#UeW%*4GPA%dUOTCjmtKngi;59+7Y!<Pq5>;rT<LKet6}_TGD#)Z3$`tgr1gwE}V<^pI;=5uZpOf8R5L-0XKX{C{}R`yudv}W%-uq87;vi4rQtsk5{Ym_$^E6(PSL{q(>gT7*Nop$EMp1ES6(<n%5sO(Au~uosh4r*xohr*!96hmq;Q-lQr*ZXdlsnPev~LhqcfaBd>V(CD9vy0^nVIP(1+rS{)qUR55}X4+^Gm1NuA@XmzOte-N-SIgWY-<i$tq*w*zh>=UOSQ#)@e=1;CONt@_Ir<7;EZdzbg@|$|$Sd*tbi7&p}R!FBn3C0#yF`GqZh9?shn?~jQ!Oa(02g%}s4c;Cq)OVap;Cs?(oXU<zdT4JfU``_FOguZ0wH!m(hYXMepS>YJu`ED>^*nIro`0l@Wp+!sp7wigJ?lfHa=`PmE@5`LukyVk26KGKN+LUC#HC1^3eRLWmlg4KOH1qE>brQKNpSdsM6u5i&BDXHO-r!KvBTz78)7@j_+SPJ#nyvn*Ez3-1*p`sr|$>LEz_kNR?1LiuM}h!H33{{dM!;&YFa9Rd%G9FN-Ky<%4S+tE_>t`m8~gc1E<UcQCb59srR=sL+FS9IX&PJ&$a~ojM?Uc9!2g1oF;J$8K5L=p*Bt-JI*%&ADo2)fuW_>nT?m>%MklV2xjpZIH73^ouiI(1FAw2PL#iL!C`NrP-aOux4@5a+8}9vB2p}s{<$<J#gl3bIOJH{0SD=Ev4T0rn%!vzq#6rR+$~b1&=1I;c*pamdxxW;z!T{vg7h8|91V281q)0N_jj9XD1OhgeN8)Ooogt#f1U<~4HDl<l(oYMQ3h^D5ktpNBU_b~w(Sxv?Pm_cZ6OIMoWx+uW1h6&WTxqeCC)7>J@n3!qJj3{SI;nQDza@eh*j~Zm$c?l&)5(Bs<>o|4F)4mDNvcOM9pYxELm3;^++sqxc!Z&L+2SP+luY$flGW%R>TmTY7Q$__m(0L&-S+}oFwZ-75Nr5p)-j%X|y6y12leq)#2ET;ANQr|L#)YHBSP8MsjpA)Q)|j_7Z^h4$Imd%mI}C>@K@QU0beY=P8N!tgOEmHcd{y7NG9*kZeMx4bONzzVRZTddn+>Ok2u};=AY-3tv}aR+RB?+=BmL{dN}=6$)lXRyjf)lmnD3zU2t#5QyGl(A`+Zp|`5RJ%WggMsvVt4`nVe_W=4K7uBDrGz3nIY=L#5TRrrz=3z8WMlBSFe=_84pT#L4><pnx98bNWVF0!6${)98EyFNbOx&Q8o#E;xLYOl;18<>U36si`vs=8rXb6i@H8XhCQ*XvorMWH7uVa-$If}rX)G@Kt-E@2+#mPMeGYld;`jux<>2GH#<5Ei*Pp`Cnc@Sc;PtjzOOE_t4pF%+am4&k8(=Oj0wJQdw#{*!iD5BF48a+14*5d5d&xhSNpaL$Pn#U1BO#AOxqQOxsy&#{Rg#xDCH>f#}h@kf0s(-%7cHjLiU#r5fML_RgxeanQRG9niLdGBEE1fZJO|2}J$?Ksw4T{`18OF3Vo1UIh#gj*6O0j<KihAE^G?Z4GbVClp_C=PZ=Qx*EVoiHP&P4<%!Z=pW)z488%cYIU|EU#Tm7$&e$6WW66OPis`x0YJ^YTfIoW6ltVz90^m=J&-3u9Vld!HWBQ^x)#tc4bV!+Z!yZ+|olVOwafUg07GooMx<QH06jfxXI13g^RC<~hJYmh68Bt4ku8gQ}@d)ij>I-zc&9*wTpgf@|i&@x~?{Zp)G5dLK-zTzfGyVoOpt-Plj2oBeKoL_Y>l;3`({tZhjNT?I*iqPP71lCzH&ivs=p=3)Y%yA>z4`q!zdX1mBV?XY_3fTU_ryvO}#uClnZ#VM3b26k6EB-&fV*wcQ4-uRYD+Q#axmp7HE?-(qI)5>k5Y2Kohyef7&TD<9_L1x;Pm<d`yXUlhkO<iv>!coA}BohSXe|OZ*!aBxRD0T1hyYqpFr`)h8?kL=U7rnZ?G*QS1=|ToQ%udFXE|<N5_9To(wm{}pCb6e^tdd7LoIy`Tzal(5Nl3XWWb71n<q{$w4l+zk52#F-;Jmd4dZGGK7$ZY&&99i_C$H>8{t(;v6yEHIYZiTSi%m?e_E7wNM)xB0bF1eH7scZ^SL(1P)20ZQk?AXs+s=Tb_fNc^533krfE)a#5tg>vJQM4^3FLWrn*_jC6;3E=7owSKx>{*{yERR5;hi__G>cPsli-}UhtKWEimMSn=_O@y+LoGYxHeUV@ANuB+EPy+HEIf*pPN^kgT9tp0k)-14sl%?m-<Fy?M{KyXbalM(W;t*ZUp$k1BOR~DHWR{1u9o_dZ$Du;5}?g$dr&+r_5F1{`zhL&AsYdu_=xVv`0@AX3x-Ftv(`@^-Xlr%d_g<l_s=rfX_+O<R8!tp|mhgQ{oD%O_?+eN))f3-Uc1M?n}%I>YaI^-Vo=f4v7<+pwAI|;&7tst=e>$sZ+Fxcn0jpv|LKSG@*Ybg98=UVacKUrdh??$GXO|tZ!H;fPY2UNLV`s+1LXBq|W&Bj`K*V!GZ6i1yrBgtr?MvfhwL*gNMI;<eLZ;`xrlpsW=V@)3y<<j$?(m<+|Z9mVI14WE6_|Dm;JLa9b{2FDn<_h??aER7D=QjuUMph&oFndJ7cfFo9BJ5D_q{{HM_A5>78I;-~X>f!)xr+&(hFQbn%{JeI4>6*ahB^C=A!{*n0A$|vVh!E_D65sgIY<FwuO(8|zOwr94(W24kQmb6l=zof~PtmfeN4>S*CU`qJ5OD$?o2E%7ZJ*<%<@504=ZPi4o0mtQ3s{(e1Rv4t&x1~nk9bo(&Cg7Ng&OsPM#5A(9Vz39`{lPzE(TcX+tS+m~+>2?$z)4kLVmH-Z0mQ78apa&<U}aB+{ASQxT0Q8Xa)7^TNp9+C)N;3qYJKoC?wM*SC{a`{wG>mCh~|;bp#Et;561H&F~tThY(VDL_Z!b7q%T=wP_H%+bPh40aa={k4<=WMn+NJwxHnbURs?DG);YeHoC~@Wub7YtoU8NlMZaIDG)kel<l*X<+OYC)wWQRD%5a0of=zZ}oeQ_vQK72tq~r#TbRto!vmif0Xi4oVW%^Ko{r>;0U)@;Q7X}`Ry|#B21g%*0<kdsL%25GAD>+9cl0lVAA9_@w$;HxD+9@0+7Yw)<Y5Ci*Q0BN<8dQueInp0hR}cQshc6cnLm)z8>bJA(4Hh}d%m{k%%k-W1<j6n)#f@Ze$Y3;vRi$^@dF9p=DGz0=(bJjQoH$+V!2COazuNvPj4~>S`@-qno-*@InZ3gd;f#hQ+CfJ+hmQq_w^PMrZD8cc7!_hZc|<}D+;%sC{P+-*1{vRz-z}m85YBO2Hm_%bocnS=wWOJ%OS(JGv3k@!6hs{b(-!BmIpm&C0ylb=e=jS(uX~wEgjRIW?KAdRc8d~>jPu}E@Q!<8pOHc@;1=m5E;CN#<ao^S5O!?cDNQuZP%N7{sOCp2!e@{SY%MO8-<}nXBr;1fp8O;G1M;8(?Aez!gezKOY1?d+l*u`!6l;n%vxH9PAj(Bt5Kg18wAIGw1=@^-K#o<X2MBKNB5Lr|neM9&G7eXMh{^Z)a=B!;v(U8PGaECYb3>h8E7u_~UPe&&KRpk9K8lDQrnN`HKM8?Oh|hvxu{uZx+H=Fv+mtB|%0SM0hVEbLgtu4@&(Z;4?x2V+DCF&h(b|kSvy!mvZeRTpq*yvvSx<J_(tCgT{7>C8Al<YCFWm$qB7oRmXbpA|tmk!rsqNcJ(E}{dGJ_w9N47#-OaDa&hO(LX5Sgom;YN(G3s&1JefLo8t396J{mRwpc%zTIht<T~8D2SXMqIUgKR!dm@k<4OL~ob;1(CrMS%Zgn22v6+>SPHVa;agVLlALe<uKDAPhP4bkh_hton$&YFc}GF_urQBwCBp;$Lv7zY8uSO!hE&R&pv9eBR!-0@H&JLK`I++%}>PiLx1KO{tpA!lrK4S#6e$DzKB2wIat0^5Mye}6@ZCRy9`uNM6*IA9tQol%9XMTL`7&k2R*;lD@`rCVlB@Abr$o->ZP6Iqg6fU{K`Db?=jUS1G4R<wO3x_8hHC;oA$>mXV)G>C~$?D2`32m=ShGo;^H7)m|3uDD}YH5N5ClYBZ`dJ_X=W7hb(!h{sE)2$*gsh9Ow-LL7A><lyQ@0io`<)`yGmkjhB`5@+xAY`Iss_g69KSWNtQN5E`i*Q&aLZ9XkO*lbF+VAth=n){vxQuI<I+P)bh58YXntdC#nyBzAR6qBc+hLP-Y6EIU(8Dk_o$8QxeZZ|s&sFSf#GG**lOAMRr%*rf_1iTeh#JcBEiT9GuRqieyT&Kce=uVL!99IN{-bMa2FLhD^Xc?_F5;fEXF29t65=`Di3#y&D_3;^|qF--Iip|sjM(rv_RV5o4HO(6TOAD$!8>lWElFK#uvCOEMA<yq${pIB;NOZ2MCHhQmnpq&k*aAPM~ZDaqp#5ZfQSil2SVXt7;XrDdA0>D{()#>3{8v6+o{NG8?UF$prHP({Rci7LQa~`MS1itM@He*8+=(Frs!acBAvOOgTDSpRUbJK2CztIRx(=_2EW1HvS`o08N*MUV;5|0oGQf+f8`gqVCp+8<Puw3nrH^)qA2lo8li4#x|(@{|fIXUk_)2qatr9C_Ln4s&>X&|LYR=ynOjFm6A9<VaHll!l<R_&PY19Urgi!9QHt!J^iT~M2S6o9ejmA!M?mO{bCJ1h{+@rO-y*IR55bzR&c%s32~Cd7-iPD|*~Ld1zJW+-jeaxQbj%yz=y@bWC3IGY(KssATMo*OnF5!Gsgm+9pgME?0DS_SR<lpQ)2?`4Gi<q%ugG8a$4-Kwol<Y+i`B>-?r9pVRC{0%?I7ksWw*EX7k--S7F+!%Za(OC>bOSf`Yn|lRguK1=^C75}SQk702qy`wzTIUge-(d?PWrl8KOw(Hml9Wt9!&y*{sxs*cKHw;)Vt#0n)=n4%N~G(r3G1ma;-#d4tepzhSxobu$cOY6=2*Cp*(#9_73L3N<HILXDLP3X3iFCCu9#Drj_v%DrfIPQ;rN&}b_8(dX!$&PnpD4qj2IFO1^(X5*Se;KuPG&l68<<NCmb4-LEvYRCg|yO9H|CU4Oa%qTa?5|(Mpv2Z=G^M_R`iUSAZXMWGw8$YSCh47q3KqM2A=-T#FLOAoKE(4iwQn9c~9qcQzrW-6Ou{X=SZp1-+UC{oopr0@AAdCo*UWGGZuRw1Zjx!t=Ysl5i~bYjWdk`Z<5AsRQjLr&zi|gMpnC$dvCQ&@YlsktBRdpsTan>GHAU$n!Qyk&KwbRArvsKuQzd{rBm{Rsm+dAj^9K{VUg?U?c6G1##a<VIY{>-vQ2I2e%4q(OcT24oG6JiWtEG595*&nA|hTuM=cAtgo70Af-Q?31i|Q>J_9*Qbtx|lPn2(K!de~(Fw*g<W3^EMo1$jBj=!43}~V07W9QwGIwMweXu`1L&f9;uR9~5*r3q0E-7Hl1WmNPuwuqdBtoxNO`$y0*j!L_k-j){9|+~NnQ84V9-uibV@P9>GSZYaP%<tF`$VVt*Ql97FdZE(RgMnRC~FVF7N;r$WOvBGWvQ62difEnmR0P|nou)L!!6sb$NkAgZ3hoD{+XDkv*nX7>>(X+2dM>qsF_0OkDwYLoNBPS=CsL)znzfX3`0F`LM5Thtbc*DlSWBx`N5xQZ+8(HY`|cbct(lz-q<owl?Ax!2TzEnGWQrAF4)>SKycsO!FY)6rgt*9TaaR|E})fU`R6i|=Sy9w(QsTo^*HHUgYq5jQYbkogUoKBgePyfWj+V1=CbWd$N<|7IcYQzAQ~x1_TVFhS}6~Ob)Y}wPIXJp8b0RcvODDk9K79~1DuEhT^wdMq`TKSorJe@QOmo-B>3`y>e7I0^CqB9>^uv~cqx@BN6AoC@e>S<ddgmbME8&Paj4AFk;n=L4r*M`nV_3JH|Hc#751XQApv@8HO+BglnIF_LK95}f!ioS&4)P7@frh@O{VFH&Pich7qN}CEVD#qDPLL0eoq$IDlY2;t9{Pg%`6pz<Ulc0fZ>-11yXHQVLc8g%YqFvB{slBlvUT-pq&@dr1_IpkTSYS)>#Ac5T@4_aEy$nQGL5OVZNU2Z@0>q-Hx8P7Bm}`a%TGZ1RELc6QfX3eF%dWmPCvevJXw``1|Uf%3~1ZIOIs*)OZhDd^1h;wmTMix%8wqk!uz28T4C#I)~{w8$Dj2L?J&wklYxO$$MZ792v=_m(4uKz0<E@cjUtv$dIF-^}0v+ML8~lVzn>tQd>H2H7Q1(8C_x^p?sFCgHq|6>QjXHLugbZd}fx8z)l0<ol%RPq}0E+;=3W5T@Zq|1uO}aY|C4J(9H~ga~r!nN=|o#e`_XYQ371Wq?6dFMsJKe*-|Jyo8j49f-d`@E=SjV+3WL&JwHxL0-+5_C>J058@ct@p7T{94AgQ`&udE;L{~Ze9fV@Eb{R2c6)SLvlN6iS2m!~cMY%JHrL4$SLKHoeD$HV#o0vga;?lH;t3tH@>Fxudia{LruWKDX$WWg@h~&^0R^oOJJiFZfT6;<9)(EksFe<FXCo}%*mHn31Eh7PX0PRt~+tPBn82-O2IZT?5p&dB>q}Rft#bvZQuLFVQ#t?CEf16Rra_SpZaue+oj!EGlE|+!@PJv)%9=BuaUJcvMx<CO2q9bQH`}}15!v({NO9ZDbqVsoMMBf(RjrM{vXGBl(E?J`R>(#Uay3W-Fv{Xszk+zF28qW8~vl2u$u#1A^?heE?keKdaw#ah+<cweldU5iA<vE5oEI;ngNynOMA_}MjQzpVtQShq~v87)Eh~&XdNuAe;Uh=D)#&T%7T#~G35P0#kIH?Dd>8uo8A(8PB&7qM)hSPKT*R-X<83cV5)O=?5#zDU^Gqa3UL0xo%Si8|pq^oh1@FoF|q~(s$K}1?2y!e8<Q3x3hyhj1J?_6|zHi68@_)QsS%0bUvuo01d+$I!%h-#`{lH~)YpOl|QP{f#cdU!$gY{~ktH^9<?X%u1Gq;Zo!hBYbQ7nKeLJP6D?)5wN`I%h+OjKB!DMhV&>j7CdtlN7%yY^l%ot%j?8NTP6`PD=}mwB!2_N;R~72CM925_yRu#LOaRaXhsRbz=~7Z9Nj*W3QyKhk-d#O60TotIrI6lCr1-(?c#3fQ5;SudHS3!8--DT`#i@NF?`$*Ett>tzc-e2%3)lT=*c`q26n_#YLpIPIRZ>x1AJocMxRK(4&-yImaYedd{`^V75D49QW=epTTiE5<vArBTY%V;}J+kYw4YXSRRZ`+qZVTBEGFP*$4%Zd*Z^oc2iM>QbnyPEE0C&#<%$yZq${(h;r5{>0M$m&fBNH&FLuzKt61AinUMY_Z)d<hlZ#RhdM@+48kF*=A=1~uWw%7eIVC?igU@NNaTbZ5#$2v@+?XrYJKf_(nvQ%1{;TWjEQgQXoAHG0@uV>EXeT{H=g>dP)A0Z3?*b!&PlqwBn!ijMBtQD>F4?qqn-TYlXVc1IVS*(sEyI6@rTG4seucF&)hB@avPT9coT-^%%!LosAo^3yue?f6d0K=|H%HYouRqaJ-A%7Z#&pFxj_N}eZGELwa(l#9skRYgw5QHylyjto>2|jhLzFMa^#(^Qlchyr+d9KUE@T3W#u_=Ft?k2iSQUtg>Ke$GT4Rr^0^Z05E@``bE2yH-}Qq$oZ=w9$?{XbAv8$xRWG&TH5dJ3t?`vYehTL@3ba+Sh>(FGvmmG-M_yf>L@sLT60ZqzCM^WnTttHub2j3AX>L>7k@M(~s293=L27(y)Fr8*``D*8%Hsi))!XDQSON;|I5eJ*94*P?l5=x835;lia3=%7%aK~ULV8MU|IHsZRVA~y-wFC$mmo;SSYG`x+x&_`SZsj>3YQAexK88Dav9SFCX6@pB4Mf<6M;QwxE{RdFQ1URjwLm2CvD#5q`|`Gcnu)Cs*prGWY&}pYM`QoqLfgq4Th#1vcwr^_~6P4++2Fao}?Yw(|S@!#_wVm^AHJKH7n7W;NSFAPx-t_G{WH`PJpWMZ1TS9Rt!Vu0IT}#*IR+1jgHl)o=6^adguffvmO>6dC@{F3E$2Kzl{&W%`n7DP*lhhy%G>uktNq`%`2V{fo@g`Wyti6;(Tn<hIjh+R=<1kiNYB`CLoYv!4-Rbt#KK(p;+S>Lz;O!Eb|<eCjHlw!NM{GCosYT{=Km$QuKZ+&pbrk_$tsY*-@)qd8GR8^QyvLR(GYCMVtLQ4d6P2xYjxAiSrX$PmnOA%e;U42jM`o4V7MyRZW_Ck>HqKc)JVo+0>SN%5&z{eFP@^ZXgrNWPt!eoapkJG`p(fIOaOM5|-3C>qJx)`QR44Ms9t*s(U>c;Z+69K-mwA4tR@bPuKP79b?neenu>K5o9%7D6NE3psEh7NV?a|{h0eeJsKA#Qx{Y2)@Z65m)MJ=Jb5hURc{j`7uKO|38QUjiZVNqNKPYz!<1)TJrJ>&AE;x%435+Hf%$PCrqKp!qj<QFACd!qSQbBwE|7C{U}SIG!LYxVQXC-S_E8-KST6v*0Q3S;NKx}+D7BlPF&mG`WW+#~3@snM6HK}cwkoiSR%hRd@cZ$H4MeGKP$u$Cs^<q`0w<&-<)*rpE|@sdK<9*88-(rAR0tmZE{Fx98!`<fs}-U3Tm{LW#5zXWv!_aQPeGGfeyMY+RJwZ$cn4Mpu5X*$sBZNe*g{8#@F<M~I4ljRD}WuW7n~~xm%1^k;5Dy0h5IT>H+YkT2yWpM*fbZHL*<S;)#EuzNgYZ{azNmW6b`gV;?wXSyE!SEhT3kS%gO1%kHa^o#2})~lheAk=}(D)BD?nVb_ZSRHN3`&!|Oz;1c}Rz?3Qq?_=H+2`&;s#PDkiepqhv8Y>&k!B)<O-FZXffcag)7S|S>Nis6$th~B)ICh2wljsa~%up(mC>cT33-kFD~aY{~NwW3;JyaZ+Uwf~P2IoDwx^Yz|DOfHI7Ih`Ae&W4AI{%3Uxvrrihh*ylpTrnm0it#koBM6{1cgmC4oskAw2~P5eCw;Tg*Wf5ILv<VtOY~u6_YzUhBV|9Kqv+P4<b|FxqFz)Z!DOp2;4=R$pP=Qb?bOiLbPU`>i^dXUId53?X12DoiB6`9G*&aKmv!tl8NBNjQgu4!6j!J-GI=gAC^m@9R2n{enn=ItDBVDxI+bvxH&R)iWF*Xrt644JvSWRyIv811Sr;+5XW`9%u{uvF3r&%BJ93KIH4QKRIdalU-so*5i((;Ot1&cJn{Bs3FS#cfZ@^0`w&hVJFaC=P&0#{;1maXcIAsnFYsuYnVb2nu6b>c7EYhF4kFsToOCmXe1e1Y#zhHvob_zIb=T^FEx{Zr1$d_q7TXArg=Zi?uwDF5&zG~-4Ua_;Nt|=Z1GSkh1eCVbz++%pnx7fb1w`qc&>ff>}@mA`ba3er|%a1co#wt~On6MviEPo2?MFQS*n~|e|&ytj>+LNd?#pkU6-jz;)ULY7A%=Pa68kaBHkM`?3i5a8PBnB@<c-Oh-8-kJyMdDa1s$9w^3~(#es@B&;7@feG1$3t$R;XT2WJ=lV8TiKA)^5fz)EXi`i8&el+nC?Y&JKWC)=r1<MD(N!Q-2_0TX!Wa!TFi*Omo8G(}tF!0KO}kW`EDcGCj8o+xpNfO7ON2b5~~^mIk4%Xk=tZ2{u`JY(sYW;87J5^K--HF>{l-t+M#+Jt+BrKPmCWp&y$5Dz;*orQoRw3IgI)g}`ccyxkerRW5T_%jrvKf65n^)Ld;QkvSN$RMEq0a6MFuu|q0A2V|ABnvo#bqP`hU+eX0!ZV9TjV3jh^U9bs80AdC->^zyND&|J6j+BbLZS@k{D=8siI;+69Wui>vT@mJbq}YyZ>?kowG^Illt0AdBtp_|N{`lD)#LLjPr!(N5n)q`dT*m1dTJ*cq(%|AY+I%&<%Tk}=PI%u#5XN%k1(EP&iV>=S6x^`zFm&-wq&xvrLH$hUU62#KC9kYpLNN*r1HY*4hyI!I;>qrJ-TvRq8)@(_P}cm9udqGoLcSHK^s%l%mU8B28Q6&PvvF-zo`$k!04b;e`K3_72&Vj9^3DWI`Nf<Ai8T)?Ynpe$**0+hON*D<=ayHTKh#5_sl*1A^SWIkD`A=)sP76wxpQV@0up>oa&!Kglbny>=~F_{AIW;i*Psa4p2y$dyZ~zR4+u-_cQ)H@4JLj$0y)*2o7hBZa5NHtDwJ}naCBU4kFXJf*>s_rg>=WOi#Di;&+#Fnk&-=h;pVU=5F#J%uK&iH%*<>P06fW@C5gTb0X(ee1Syu2hLnbblY&-#P>s*r!T^we+3t)z;20&M{D!-4Y%^amoh8Re8=wGO#914aa-5U^u2p3!_@ma94bvB&L%io%wD>DGh&C9hQ_Rmy?)|1~wT3T;Zj=&g4m9nohEUZOq5L56q!M^VkH@jAW0>{NA%-K>9jWs?b$dI%RwnP)OU@HsBc#HAd*bQ5)hY95R3}valwbDMl!AZB`A{(cVxDqK*AYe9KBU~@wl!1H>Iwf3@BnT?+<e|#J8HY?YtBt$yMS?esqt`MsB7pTl=eTIDs!tojj9!r7$Kd`SiZ+i&R8%$rctK1mTo)A=MEqyMPg$kJ#{_$K;%(KGjjkIRze=Xb6YV1$;w2FDe5@a6Z3+#b;76xCN%i-*3PL6x$~LTC>l{H4fPt##K(ao$q3MSLf+ol4w}B&sg*#3D<ProFvRc;OyMWT(T`xS1wkq~0WsrSF^Jk;iA~z5<Q3OM9{ErK_9y}q`im=&31~T+z5l@5kWTp@gS?UELOH^^0oz<ngpnbZ6xZk_g7|wf!E2K~uT5U`pmX*4KHVIe?hpQ%J&EDe4+`7_oN6ez0N<>#ac2sE)Zf@0kbK{4iaW+_V)K9l4Idy7fjX^3bt|`o!0*OTmo)*E^=cC%-P4H?J~vN&B!T1_-Erb;eY*)V)1%UH){9mieBfs(DW^?Y93}x9(nT^UGTAzQ^SDcAJy^sxsZIU~!qX9mO;FCA#%0me^nX)gP%P0QkVYzRMlQ2h=<w#IAX@RROT)Y(L760!WkmeZWl1rdYM6Cy)7dc(K<I@Zg<fi<J9eE@eTWvkbl}R04|yd-)=S0`>EhW0)tGv3@uXUwK@Dg`rUW+g>j;x$74lb=UVR2_L?=pQa&3?<02yO5`NZ8;YO0wXv_!Y;7X@QbkdoXu0!KG^j`rsE_HuFV&_3RSp_AK%8nq$A15}_^wn<b-qc@|z81X8pPk`}?#fyAuT_FG(T5ee(nh6G>wyiNJ$Ujw@l6P0SIM+?N9M6HkD)YLE@?y&!FOzmV0tt~>DLwgpd$e@Hb9f{Z^-f*hE4N;e5NStnl8qxPIT$SSX|m!aYZuCC6H6S)M+`b1*#J-g#S%CaiCv3?JHEDtTH&eS#MX2o$5L1p3ySbt=@$iT$bWEVHnDcrVB1mW%%=nhHGJl5Rh(&WE{PGTFe)^CMsv^B!OxcAh=yT<9-I)t{ELog56-Z{3V^}NiVI%;@TN7+9}O5QKbDr?zGj>PmoW1zLd!9EO6p&acrtRNcX1Dx#9i8_wmB!ng@hWycw~My#IJ)sQ1t$XwoBWM1wet>Lm}`otT{CZvmYRZ(<r1&OQcG=@q5<zHOfqWaT2*HrwG}^0Bf)4n2ITT1!>qiR{N19nzh(SSiBxR4b(!-3qIio?c{iUTetb4svm)3oG`&<=-#>&^`k8}k+9kdX|u(MN6BGWYC$|kjRhKYO$C#LfO9zSx_hhR0ysWF?jLe|hq!{mA5nZaBf)G<*o&QGEEKqg!e%eXUQ&Q+x&^m@a{Q8p5-gUpeAsQqADXdo05o@uG!)XO;M%DI(UgPFCD#<oSN}2!aboc1LNEe0185C!fA#Vx??-*(<4O-oCnVqHk&+J)9o>QK2i+2unHdcdiA-Ce972OY>Hy`sGe~!%L#~P4#m#n<8;Ihc=b@Wv4qFjnIo%V7A)6No1}1T!*f(p`{L(8z90lI=h*$`v4$Yxl-*N1EN*Fi?jp}_0M}mR4K0F`tN*XDk3U*t%HvNyZ&Vt4-Sadafk%>G7rmT`98Hq)kWr|*i3_Uu4ZxK3s&#ZKk4L&P%eyIChOO89C{0))@)o1CGh>dB(Zyp+bPnxD4$J^M5c^>x4g%>15EYk{DBrA6aM}Y1f5<dUL{>Q+PDNR?EDpVkU+iD-97{W3%5A}L#)s^&vnQ^M7TD)=a7bDk1X&UCo9~0Vvl%!A+43dL5DnzOxSJi-2uJ;VwmpKwpwdkP!WJ{;FKowI#&7;d^sz>`dRJ_EI=fSI=&j|fJ*q2SfC4L$s<yhp*7{JXm<{${+5|(8V2kQ3h>-09_RQxv~7jOSndRP<<pl5ppr<!dj7HP<0aLs!k`6op^4#|9Xei9w%(+;o-4EfL_VB#o+e@t)_APOcDa*Iu;pcH9sfT}2PT92cXRDkg<;tb<;K#%$LSkAQ-oKM=7rNw`DKTH70Qxh=<5oh!pql)LG`z2vI;Uz*E5CA!)hjE+52B9e3U_rlpmNbq$qozdoI2s~7-S%L_ZwFe%vJadLWH}>5V3s{|S2XXV7wf_$>DU<901u{rv+Zgc6J%>R(%W*~cD%z`S)rXTIDT%(nT^VIeV3l8f62=jU$|Wt%8h73Bh)8ZoScu#g}b9C9Do|y<b@eCL{CuHJrCa%1KP|S;X`n9S1W-M^+9}K8;wxlXe=GY(nTm5r~gT@nvPP(IN=N~&~xYhK$;?s{*9^6)&{s1292n!k+N)%#|nj6#Ii4h!cv-77Lu!h7WD)j0PiiPX?>+80G!}d#>nwBT1nk){(=|4FjPDm>gr>vnd;&aEvmOcsj;CG;{`6;yzQc$8XjN5t}#d(`k?y%7(O2pwcNQiDvT+6t%-a~Eox)TdXx=CBH_mOv2iJAvRypj8C{2g3ZKpvOaf}da+v5Z0vF8D0N8KL46VBu3~fOGkZq9SNqH&Csg%6T-;y66IKef8z*9IeE(6yt8%icApf|z%Q6F2AQ&AR1Sy4P`O;9>e5-pg6+3)JDwnI`8`4|>7f6eljF8u%vwIN!~r5o;#4d^A;7PldwLZc{a(eKx6+PXCJshf%oY&(<3P4tM3)!{;RS+%8?Mc6gUFz-4#0KGd4;tZ9;T8p9KGI>j=Ol!`0$OuvzT)Ei)PeDO}GjZ9WE#uY_Cj^WP%tn(+2ejfk(}ib&Gb5wHsfSD;FtDf|5mRI^=P;^BUT#Z4#0%m^Mr?^@&G~u5FSPUZDP)s2!&}-dX$fOVO>TN2#_%cwD6TpOosb{}E12)<{ecQvHOoBm)HEPW4D2;>A!N>>@uS64;qyrmB^#!)u3txqHsF?4eg#2!SY*6gfa%pt@nGx^tHFTh#bIZHP^k^!bJMpvqoD!YjS71A1b$v{Q|kZP8Xrak>TsTUfb?Rmb)TyCHMS4V0**Amx9=Xc&tydXSCEEK4sh))HOH0Sm(&i0NB03)9Y}96Ba}<moay`W`&GhvStbb_3%X-v*M{Hw67mXB{F@qgO2JYg?oB1!iSS+T3GW%K9FpDHO<hwK#(E_j?K{ynuHah8g@@uB;1!_FLP)$Jci2-`%F-2Fa?G`<xKK6>6~(;Gwqa{VbAdcpRS5&(L6PD_uS*+3@1*vIvjs9P7g^>@i3pK3O;uth@<qfmB80xSxyV{#PEEtW`fHMoBe<Yooa7!<#1p9;4FNE$NxMHBhoWbrbn+?sP{*4u$)bK1(#+R$;o1b(>c~7xWE4y>d_63N$(s==MGzK~i2X_AYc6C2k0ef*;a;>UAM-PSUIH4CR0W_g!a)l32DA`pjQp3DB2z$%afpixKIr512v)>SAZy8VsivFy-?ImXcD^8A6?3bkf}v3Tx~zHpiAMw*`#@ll_r=Q8m*d<3IF!1WOlief<09mrj7_kGrEuIFsvgu_&q`(=K7HPVN&tCpMdXKUBt-6JiS2ls=pN47B1YNZGjvq*jB&^4fBWyD)s=x3_N^d{fKgn4f`&lk5-Cy_FBybYJ|zCJ4EVKre<n8Phmb&fOlN9btijC9{Na+b`*sOkMM(a7wI^{FM_qi!j0Tc_$Av)=NP};aU0>H$May8o2Rv`tr2P8;>p9szWGQe&e0!fMh!2V1XZ$AHqy>}}%19-5hC>Yqm$rSbgwagqwDaKD_JPl3w)?#Ny#cs<Jq0g<ST9R$B1Em|_HI&XZc?QTbCUu5T2`OpfzK4jl`1R#&C>8)5B&FtA}*Xarbkn+Qu3=$kAIPPZKHvRBj34x<p}cQ6mG#aNhjxr4xxlux@-<0WKr*kR3dm_gi+h{+C#i#LdVcOhsH<_FQK@q6|Zv@&`t(=JHt)=j*<Xzrw0YDEeAM-fDlsD=8wPK{>u6+7OLL`N!PHPg=(&HMCFkY&7WZdEu$eMq9e&o8Z)Oka!c(@B=wD+stE^P!&s8=6ZF(^dbc(+`A76A8xU6UOWPjlobC8`<ETMC32Xs!K>xtVzEnyi)|c`Ha6?`C(Sl~(%m5JA$#&6LeBp$)QrmO@sB~84KX38=R(<=BB`RlP(@2JuD<khmODvExQ^eFKhgXnI;-bEBPMJTT`K<6jT~Mz*y!D9U@6lrQZ?{83-5<UKk*ydKfXF$3Z*!NTHVANpgOb@2^4z$A5|<Gzye*Xs%8g0yVSRT_z6!uVXf9OsfeAsgI)iTPgeF!0{&?{dX!Zws?G#k4p#wjjju1{t{+u)!sT{amNfR-XK+fCM>G!3Wv6Sk#A0NJNZN-b}#|rnM5BI#oX}_R~VBGN%<)Pwl7UbGtHF)}59;azQiJQ4`W%AD{i5{My=~{P7V+#=?ZiF`~Lufmf=!r=uEJ4Uhn1POrHQx+L+$Y{9AWndh+B5oeWoafxiAApuo`g+fGQxD-kK5~h$n+LG_cT+t<(CzUFM3IU!AJlab8W=SdQv%2tOk(G^ax5EhaNW|2rPfzgU-hM^jwu}?yd;Uzg-Be;z{=bN4I|1yQ7jfmW0+qfOCMF0D*8Cg1w5HQNSgB?Q=kn?*t1@F)#1Kuq7z!GxX%&U+5*$yy(XzzBY}*{*w|>=_n*-Ubjx4dW7c@Wi}5t)*k@|FW$gUw0GQbQEgJ3Bxa3jIfm{Ek(?(C&7BHfQG_CCtmw(#=U*%rCN6rKjIv@t`2vFUp+@+@&I%pq;hhvXCy#GPQ9*K_6WauV6E6qD`5G=76F{^A3V%Q^K7AR`N22`#vDa}MY)goHl${Cb4fG-aNE197WiJK8Jf@9s1{O`@1TdTWl)}0V(aGHK3pRWW6e~J3KFGS)p!CN$O+~6v?p<KP?HqAnkz>N!CqVviSNVfSBFqW6Hi58$G#W@$T(~I;b7U&I1-fSlqk36SDh91N2_F{ir#rmlce;AOQV7M-r!a0xTKjgp1_w5Uk(8J4685y;JW{X&ZS*1~<D>Pjy4)%2BtR^zVyx62nF196$4}THCh5NruXw&}UT2lY`|cFWyv-`fMM1Jy1OWc29Lw&d9r!b(s96-0nH)+EL@zlZ?kx1A%xc$D#Q2+Z520X8V^{oEG>+b-=v6k*)T@}1H&FXft&qxJb*G6p^Bs;x_B5_R(Hwyda+8+oRv12!h-wjD7-F-zBmjw>(O9IH9A0qZg_~eUNOsG<IFk=!5lxD@T7!__mY^s;D;U=f2N?Jt-w#Ocx##4F{Kx$N(%b(hJs9RHE8Yi3<fdVf<{m73>?GKUg#*I)J<!Cfn911^Amxl-su%8`Fhd#hc9TY{-e_M_YrRMLV#ZIFF1&a4bYKv5vEiw3Xg>~jW&2<dNwe~Rm;_`|>_6U=mc*w&OW<f6bPlMmpYmk``HiGcS@XrZba1n6Tv*1D3hub<mMBWCpdMPe5y+y>JqLT686|O->2@N1d-GGfOuO7Oi_CMkz)t}JF(_KPbdGd*{!wK@N~R#wuvX9NF!+>W0zl?x(7?oHCN&|Vh+qtQ`h4(oc%ul<KeMTb;w|J<Z?XD`(Z|P4B=PD1mzcoonI)SZi3F(@T0g}IOn&U4I;doorcs1ioZ%DZ2VxwFcmC0jnGJquWh%FodHEBCJCRHrXA=8UawI498U(p-+jJf{BH9qx?J7LLuxf;Z-pk1XgH({vp@3EvMx};O@`i4`0DjOWJa8C_j3hiXr+ygF<we`Tsb5XJMcHs#U_)=Ld06ETWCup1<L!U@CCg;7nA@*wCznw&G6HsG33IYGf%FeiACwm5L&?(-pumG%XNn{P<qM>vo>bEDRWQfdIyWWH&}Rm*NxJ@u&<Xe4ZYsnC?W(TkD=XvqS}zLud8qkH4Qzmh5S3DqUR^1#q3Qq+?FRD96@ZKCJYv5^I}eu#&W5+oB%l(H*!RK#S*9-v4Ssi2e}_NEw-3pbB;xl@!$MMuGrDBHbG%&j2EN1b*0QGae@VvoLxGvcv#rxypBn~FlkyF1V_|0#N{4Pk_yJ&l#h4su8wP8J38@aY>(8`tUsBQ70w4toeCuhJ_8|5QhpoqSHh7@(9h-E*f*?)-WJR%aAq&?EncFwKoeqDIXc};V(Lwb}7Ljf10^C#ukC-L0hTor7xWcs^ljm@-v%0Aet=N#4o6;69M~QA1x5~~)s&-5J!WB1SDSM*C%zFQ5uS1p7J-B%~g+~mwEjYvkTZnV%jM>^yyi~A`(E;Ta)DHC_8o<$rs}LJF)QPG}<}>IlYd-}`7SZ(X=oJUtgqJ-zQO=kc(|;<KYB)9_$)91cV;Z;d!XtxoK_Ts}H5je<8q4UoGQ%m(Yue5FcGIXHtq1#R(KOW``sE4KLu)IVhku4LfW=Q#s}WcSDlImjVo!E5;L$z42;Y^qtyKSgdzfD@wVcjc2+Hl3_5aLF!kYWT4uryDTi0F*NGt>?KBBk(NvbA=O!-L_Z1oxl^*!-wegt0<<-Z~&c<1V10AvXHcg~cr(CBQ-J~ERhFe?%guQD{)1x_1dWe8tM=}ur?573LE2CGmY!ubq{5u{@#@_S18kN$kancwThw(>VdA?Ibd$qj3X-s%D@J);URP@|SiFtk*-SuTy1ej6kff=g$osfACw&kR44*-USL-KYyqkbWH5aiD7#S8r8nXoYtl1=N9LssUhYRK{=<_%uZ{fc1s1GZMUvB+qMWiR+;Peh}}Pako@#x0pP&TC?+ySQqY~xHrQOADp--!ddjl43uC#c&AtX`^Yp(VVOJ;aAkKJX+U>mj$>yerJaB~@N~|)4hs9qKx}5-^>i7}PdFdKeQDwqXk9!p#lppwmE1!dHPnlNvoZ!=CAn##wkwoKi~>7Ped`Gdz?wZkw@hT*eGP&ucpd4a!hTC%_^vfX<X8`YH|_Gy%Jh7CUdrkC5Qm+BaCpfm0@AYucCj!OfD+!s*?32c@owvuK7Gf8+vg2K<^JZ7SK>ASY1Kg62&*_F{;nx=x2|Sru0Yude|3$_B#lo{i7gV2S4_!)Jk6QNC(Q^Ril0RKIwAD$S$22G{taF_cW^&(p2F+S^I6Ooa2(}bvS(5-VR`M|)NiXRY$C3|nFP!6NelZp5o&3bPOmJ7n)Tw-m#H*cawz`irsrG}$wBW*%mV#yDCjh8qZEu#kU6SQWx@}es~+alcvPtLmFKe#x~a9R+O%2=f}In8g{!4-3vVm(>x#^-)Ilkt;AG`_dk1U%E<`!fxq4M&6~Ce+7!u+D7D^0q3$^d!Xth*o=94)IqP4_@w}xljo3XegGcT=A=j%-7G2>xMtqqBSi1m2)u&;1BwtVT6%L0$QVKS2cHw0_R^%tD41w4P&Y`jzfPt2wtIV*n51CCyBMexKg1E=y&x!BVSu0YG@-+YX?#!#JWaKv&$li2yG^muqh8tnykSMN_f6n$>i$NU=M47H(tEXov)_YM`wMJcRmN(_|@!HYgX1IWKbkR!x3&%|1UGcqWBsu7bEr<%g5{658znFu_^OWk9hEvdQi2g5;>JhEZ=WcANCBPVHoA@p!qS*3k1kMm%5#e7xpP9ficL|(;_)px$_sjwPr`KOulu_Db?5D|6gV;9(TR6!hf1+%@km6~vZm)0bzr4IA-;+wV6RrnxHBKXz#1+@HMmSfSg5+ISIz=Ds4R{Uo1iMcR?0s_IyI}vyo3Bmc2r9ky69ijg^EK^aML8yp*3t3W`ns}AsR>NUGsfXPKyhEgSM{;K_m#PCb=CCltsbwm8oXxAS(*o2VZ+}vmM4c!sEzDF`Bo0)nKrIbgQaP@It!H03M$&$zN_|fri!bc3P<rlw9bobBmCVE6!vS!dYk3E|62F;|DUeiGPq_*dQsp`F`e8)p3^QgQBl&_4vQFAyZM)5t(N*P#UBPE9NM0_T&ZT~hnkmc9&8y;dln5dtTnm{kX(Vh19!CD*okEos1~=`z0HI|N8m+7dqVGAJAD2FvyV0y}l9p9P)^ba7u@A3aED(}UVt0(3t~z0~k&l!{sO(xzs6h}g0NmV6ZC}g1+wIbUxRYq|NjfJyq7YEXW_&u1&_Xg9s7O;AH+2w|280u>%%@!L-T;j(`4V_NtY&IJEdL}*wshi(K4bDZ64L;wdmor4C!UHgB7<F$L%>hThtdSpW+w*mfy(F{L%|?vdmE&c)U93~g`*I2wBts)b9B)35^Jw+=dOM0xET@5O38aM$~X@9t#vg_zVHe%L$t|}Sa=%@ziP(>fMg&Lm`AZ}sS9mfYy<FibVNaCgF@k+i;*Fx_?Q~j6b!LEWI)}p6rtt*QdNBBmjQw-WCw=2cJrhe-g*Kh*^LYEI#+@U2i?g0Y8EPNzB!7o#Se#F5sXZPqJ;`>voSm?AzAh9_di#A|BWI3M#!Rt<oQdLyK9iAn2~V=Dm88LZDF@pnpGYN0KDnAabpPe1;SX2&`P%bce%$HT)@}n6Y5CeOIP%H-&qz_676deZ>p<lu)*m(<K}m55BDc@{Hw5dd=41Jn{zz`KoO__(SX4y&k5Bf4|z61lDG2;snXUX)8QFunh(Iw%rOBB#1#>wsLXAiix7~Q^yE=i{MNGVEhr&p5gJ5-1<S3TufYJuij|4`Y@<F8$^p&^kn*Yf<-`X3YuQYYebLap#H`=#G(e!UZD?^_)jA{S2duL|WJ1N|7M;GM9x0&2m79N#c(OTSCjKjuj#3o^i^|HY@}_DSF)x`!=o|4nE`5o~Ez+FGsS-D*ek&WoA@vHKVio<dg(ZH#Ee)Bn)niT-0e+fb*BeHo5U!$<6H;~;2HF#4RqnIH!m{smoclddTz}7l8aVG>wXk<igbf2*3!?<L7K@t9=89pze6s&jpLdhcI87cI5-#~nV2Y3jPJ#!<OeX4B@BNs;Jag3zAz4m7)F2=5gkuq#oyE%6fBj_GEfkZ%$^NZi6WE5qRE3=}D%O6>R>ElX7H+COCCjlJM^BFqSl}x~0+TcyHc3{9ZN>aXXF2Tm?bvhEM+rg(RFNZ#`x*K|3E+01bt8`0o02t<E|g-Czk2D@(IYj1RxT6P$AnzRrUd(GxjUeNgtUb_aD8AzM!WCLo~e8uc_~w7Av;3peUcE{X@w>>EMEr-Q$UTngki#u_NI9wwvY)W66`AxWTXwU=8%zJ1Y)3BaXe}|BH4UlY!zcde+IeuL3qMo2N<`C8-Y=5HWcMb2m-@a&BuICg<jdh5<*klO^d}5X3s@Q)e{>z^JU<i0&9vEK0oAhl|ty*-|h{v>ycc&?er)~+C6n!Y1~o0;5;0~z_Qjz$f6klTDi7@Jw2ehz8ODzf4aCG$D>ay3~b|!w&lt#ZbwnMtGL~54iLA4vVD-fhUMuE7;U-os1>w;xk)5ZMuS+0J^FbRZ}14p1OOSX!kVUyn*$SE5|<EHuO!7WP)n$QY(M<wOB|yLzpMa|;AoR{4{yC(U(q5VaZ~<GrOr)DH-s@S-hm5WJ}1lhEkr_lXaLd*KoZzlb`3sSb{=NgT@mD-xCMGFP+;tLVPz)m&85?>XK>jO%;JFPoJZX30l}v$4`t=~U`(dv!CUOy^Zu@4UH3{KJ$Ic`BfbbW7batY2QFC<|7sNt+tMWCcE07HvP3Mv%cF)1fz}1=7t`Xt1Omi9*L?{uXvt=>j|~S0Wq9TJvCX`4jLitM<Mp;V+yZhm%e_h$(kDxh$M307UXhp|mNNf+R6Gjph9&<BRNw}gjxcnfQIc!nIDI^wIOHh<;{Du%mBy%Y5hylO1FeHA*Rfe&kWXihvrTz@Rr|s@qmKSLzOJxakXz2OQuWc|TjXg*rpc9G&i&K^mLjZieL<&u;*|bB!j=778i3Ne^~|MW*KMYW*9hP#ZYm;{&Wi-D^q?B)_}v=eh+s=rLg6nR)NxF$Lr}^e=^d=D11YmiB2z1t9*w((+m)8hp<gq}R~pL5v@p7<vK}_;_S0J_ivX;hhb}ePF{te%=M>_i0q3S+3#Txg_i#wDk6VtTeM^@nt5T@w;#J+Dv!PZ~CMrQDMRvd?U78FB+IF{pH%A%WSM}3!v0<14$E!yFtR&<@BZv}6w&bHCj1aw}O7px4vJ;lTo@f2&u__C*iA<O_5NWI*@bL+U^$QDfa&aE+S2%NGqLNLs#FGTEGZKLQi5{9ZTX91sF)x0*2hXryiWfwzDU6<N8l_M;cQ09zQ_M<^2x{%uB|WI>0D!_dWKX-7B=kXP`2nQQiI27N3`4}L1ml@TFo9twb$e5Qh9CQ3$ukiiT&@S$yRSDKwKEnA{@x*e!%PtkcX4N4Gjd6?mj74@aVxprA_2hC@CJHcyKW&y+)tVUoh!14LbK#vf-xY!@XQ(nqz{ipXwB>Y&6=hQvIq%7dz1-Kapk!)4&)uyJeF%l5>R!21MRu&V6fmCihv2kfceF}2S_XlGCkMhNL@pl!eHx&))vsV0Q#&v8w#|iy^5qD4eMDApGL)vCVN;p<+dviffVTdAnTG|Q$!C!V&|Bs#0W8f16|q%c->MR2tfYtiqdyx`L;&g;sqqA$#+SPTvypP8g3Dmpe+WqCG6}@HCsQU-#`1;So%V`ez3HW+LK}o9Ue5&$22YLwjMW=%N^$_1Ip_vF5V!@s(_4(GG+95kjv_2p9UKP`<5b)K0E8J&m3kNAQc7n>@Zlcc)pKez`SRoPi%aH;3V-a8BBP|#%}fB5j5Cx+o08(i?6MlFv*B$?=ph#J#cWEz*ncxCWjx&P`(*F2f#&}Zy5=V@dT9?{Wvi^*+Y7{R8N^}Z{IYcbWTwG&?4)uHxz_qQ21}E91te#FCy9q2DV64Y#2(&Zs(VCA9$f1f^F9#jm`*?_4>^V?yo{K4%4B^Vu&6R+H_!erkbqW)7bQhvlI{soChnRWOQS5pFk4X?<6X#XD|~E8L0NLklWq#h_ViEa?NR7@iD#)^BmawHhOF&2aDnsJ9*jf=RgWn+GMQ&(eQZ8(fO)e-_lHIav7l~FK|^Uj<nd2=PMv|;8T3r`KT3DmOKA+mI)BVA1JWG54^xBw_X8M__9DXzxcC{`Bjk_>dKYXN5E=L37uTo$%)!6XwS#Jbwv6)u^dH@b&nXJr~`wN=UGkMfM5;XQ1=baX}|`0B35KBI<kGr9C=9|gl6ln3>Q*rCXx{*WSJ=@dq69E_a&EH7ksuhmo#N^RccYlK*$Qq(V(1FN&gA-WdS+`*!Y$|&$sL3_TBkh+ZhJ}?pPpm0O<?N?WF-A_n?m>fKu<o&QQ6BKIh+p-;3s^7+)2H^`KonE}2OmymgZ{{V>lhxd_`yiaLFS`ADG+AM;TPu3}pu@Ufx8sm3Y5xuyJd6dqA@TA048EL=~$n{?z=Y3^jVvehDEdIhy>hcM~VT}-XgC1k8<ZbaGn>}G@B#!5O)0EPPFzJ_X4y<xLylAQ?cp<nh0Q8L$ksJfcaWK$$(8K#&7u@1bjH)qIC`n1vtwM6odysg?4ar)E=ZM+G`ZZ|w8pxIUzs$f;x!Y9ebS#f~tp(KG7#A#Fg2S3R@f$d<4h?4M#ifX`1C^h6s%)H7t<1*^Jdht-=JUU95;9?ZtA}z&n>mq(IPY6q_G~v?VjtWlreIRFpO`3pB-G$$K_Rw0m>DwZD>)E4B9queE73;O0He?ebVpapGJ%ez8vCdaFK-aSnm$c-2%>#?|_=nqkrPBO|v+PI2&z2oC`HJ@>KhXIHuv$?m_F)jUSpMynu}~m+nty=oCpK&WMHE)V)`bn#yvyBP6J~+)B=>#D^>mU@wFXXSGH_7~bi|cWJvf~NrD4K~5t672-1+#YKoIFA*0!Kev={gnxE1m#h#vJ?gc1kRG8yLag|q|R(i@wZB#Ky{6T=OVv^d3nnRAg!a@EQByIgUID?bc9T{c=XxVHzx=|K>*j?*2fjJ`Y;<W`JU?L38>rx{duIk<3)B}H+Alzd(k8K$rf$*oDKfLWleITfGM+|NNbKxInDITl!3!3RO=m0W?x0YbLn9L7)PmsTTfT~u2VzB$;JLY3@@-MK(r3w&shV4#<UzE#J@%udP$$-WJL(hS2yBH6U>`H3SL!JE0YWtazqaK)0OTD6k*eKRkzorES|TMiVd04La94wbz!7<-0sZL3sKK{^PXs8bLYoFp}Pl0+i|#OWJh2R_Yob%S2e6$xLU1MIYx8fr{VFJ3dw<HW*2R>WOBuihsJnF%z{_yt+N)&u<OIi<GsmM-tEKy1N-P_lHwz}8y;CW&2p1L4<_lB$>IaX<V!6hFF0bWUd!IOMPkE>p1_f0BmVWXia_l4fd2*~!!8Q`X~~K^c9}x@!nAW>Ec)-6Ua9p7CKR7mo^vZz;!5Gost;#EHE<#hjunp3x*0a<^uq%wJFJ`w^u>j4s5|^`O*OT*(B;xrO7{$=J>~AMRWoYV{DLyj8Dom{3bV5K6HA#u|l)Rrsp0T~p4{24A!}nXu)Ybk=pm*FysAill?aB>WJDXpJz3EX_Q6P)UKMo!mv0Bq4M+Vo?AW7jziolTI0S^{(JD3o$jZ8S6t)nB_d|n1cG?CI0)8k@4Y%AHIG?8uCm6-JxOPRG+@f4l+<$&REFglN5txYgj2lO-E4}&L%}_<bpE_+e)|{%C&j^wlTK16CUarbHC?}uHCSmN>HI$UdFEbhk|@+`g@T|rx?(0fo+_6vQj<FqMMnN;9%l3ox_-~U*wUTrlEhcIDqR$EJ7$Zx^1Q5RS4!pBl=?w??lOjG1QIF+cX+CnD!$W?{;TztQ!6Y2Uc6MLDyceP=7iOSU)4S?gvjho{gEkeYYu01$7DG+vFY_^S6qziI0j+sKcw3>7x0!45(I7%AMRC^{Dhp{xG<kra6qKt(wTlRLgQR6D!3OA@Xr?X2R43&Fz2&g&YMb$v&fe@i;>hYQYCeYb#&3Ki(%MsSK#@nXDj15b$DAE|STIwr4&D(GeA{B<tP!u-F;L1xPToIY*Vi6y+bL{+U!0iv%&D_P%%H>aagNPvqc->+yi}KHN=E!baM{d#DiXG=yi&G@L>BR$}Ym-ns_6PD;xRb^?TbzVnFQ(5VKVIcm{WUmaak88S6@0Md*Rc~0=uA4OA*RkOwTbUCX+4ueM$ZiHV3VI_i6{vzfa%@G<G9C;I!rYzt!A;GKlAuT;HPB1lodqs-Y4Jryj?_qv(j+xA`gU9v-xnyo`OmcN>)mV%^-8749eR2AGT;p=CiS<;_r}3v`9$dIK7o%LTCF4gl9TaoihLHAgfJ01InOVxDHrmkzMfPQ{zDb_UJv%1Y<U)C#(mo)c;I$HVhd>(0V#p&eb8}5-{e}?L8%MejuE2e7rk2LM_-OpWE<o`Y)oG4Ba`254rwRUUWQ4i)V-?R-0&Ggsv-;sJ9V5-N`9cnpk_ee~X{_Bjt*SV#YW6$YGgbjYZAKbP!XOt-78nZy4!)Oq3DAx~UZ%#ct$CE;1ss+-Pv(;A=TiFaYg0B;FoMe*Cih#kpPpNOvx|cK@s`&p993flyf1Kin;X-9lKvi>Ul2n~watj~znJ=%_*0;Ey;HQ8_I0<qoO3HM7}>h|2XIKVX&t@xM4PhW-OMoZ-SzM(f|-tzY;((ds7<ZR*wjL)D-c1W^wvFoAcHPf37fekhhqj9Ua<UPxCY+B-mtj>Fg?;8RT3}Z+zPz6g}|hbY3`wJ?q&HCDJXY!omodVR{%}(!SpnBj<Ic1$Hd?;@A;STvro&`p(Ix#yXeKGVnu6;{1NqD69nJ!20ikn%;txs=;-{Ch<|r28=2vAP{7<$vJHq`2;8xGibi4Pd}Dy!7_-PirMMy&lQ*fz_q{bKG6GTBnPlps@NIL~FHYZ8%QG>qV<&5^KJ?J>%*hBwwhf0BnW}xqn%0f6DP0wM_vy#xaa8>G`{f^+<@qV7?BFFly6=@PETvY7j`V+eZcJhv>8#*q13>EP+UDw4TeqwMs-X5Z7<pK}8>E$aBAv1CU#_aJ-aIll@GRk%Gdg;FljM81X!a7Kq4sVEr6t&a6e$Q-ZLtYp#g-r19JALn4$D6zT$iHQe#%VW&oBfTFl_aqY_N}D0O6Z%{qDzf?$of#CckD<Q9;SStHhZOfN{Igg@jDB8V6f~TlQ(!7XZC*YDXCFAUQNf=k&!mIG$TrC<;Z4YX<Jp`5_~(d+IDrGLc~dml%jsKr)g|^s0ChIC6F#Qr+++2e0wDZ;V3hmX@7vxIf{JL+qnXT~4xv+vqY|IB<+IBA|(g#8PZS-EX?!3=l$4ss;f8Sz0MN&&}pEqRf#4Wpl2}V5XZ3aQB9lJB+6-p4h1|>m2UE(x%uT6M?K=&HRrq&v+%<+iS=xRBlxOH``l1sPDj(c=|gQPogxMc-~J+*AF4xY|<QAw2WNE{I=e{UI#@m2bUow##xKZ1F#!H$aDX5xEs&x_^zflN`>HB+ioW@lWwOBKlrx0x@8zb0j#N>w&K?u`?GT@_$2>Ye~AYZdPDdzqvU5u3pfDrqNgikN^aPN6f>_hE6;;5xfpGlpd%23dhCpKBkCKf(-_E%%uQ$4#ujq|w{Wi+eMrv-*&B&)*G1PY%~i10c|ZEVFp2ll@q+xEY|a_qY`{n=jjXQV>=rxeDYI5C7K9IhR@KlNWr$LE#ya_GRy@9}^It6QKc|A$@ipY<eoQbltzFldJ(>aYRBvX)P5)l}?FljP=lxp5-S(P1RTbz6LXk+R@_F`Cw5h{Ep@rBHf-YlAZ$d&YQ*p(7#{nuzO1a)i8JBH>YK53%)~)%WpGY69M`df^{^sQ(>k0_R)<a!;{PkWeMtjeCJeGgL$<7rx0E3opVJrY{3t4eL1;j5*hFARHN8f{&vISAUB&=c$27E94AHmFa7_Q5kV1Vbw)D^4>6`65KrrrztPG1F1e|J#XxPqX66SeKkC-no%%4*mUp?sd>58|t>=Af_hDWsFbHP9|U7>F~8r7ZJ%lkX~j-e}sc$>ejfk=9y}A&VzWBR={_!`6sm7T`jawK^08N^cg<U)B>3rE11IkV*NX=;%+Sd5hana;=2tcQvuoa}b&dYch`xkPHR#oxtM*<8BAXKh?1!_pLf8pTshnifBOR0p|VjL2aj6yVXU-oQI|Ion+=_iYQvsP8_Kg6TLBLEv24YO<pZk@ehUxkbu$2(|xbh$xJTJu6Y$pv)&}JW_YX@4Zj&bpo2S5#UiKyMu+;CSl!_x$73ySY4~6;@8}&kn`OFyM>W1__jC6}Arp@Yx9$OOpw%H0a_C7&>k-*<_3Gn2d|VT7h>Rn}@x6*oIA8vt$9FutlFYT*YVJ~3q0^(ErfiDC+>Kh`4$nWX*^qSi_yAgt>Q<f=AkNl46hT#eTK;e|;;t1dXI_$cpAVVV^2O3<sV!VoW!5*<R#YqNRs8IZM=)&p-yY#YP!<c=1vuY`JDu3+CcoU-G8{$-#jQK5Cl+hZy)cvt1Ph>J6v$m6!IL6;F-noCDdn!12oAgy<$QbtKejJH-o`gRlWZYrPh!0P_<Qw`86S>CzPukmdD=&hsW>nXx*JqWtV-PfROnJwSo~dZw7-zfkc2Oz(u`#dKWHmE4Zqs3eRQ3)ZxQ%+Q+`d{!TCeA6HI#VOZ*y|sB{h4F1^TgtLs66I3;(TpDvy%b-7)!w)cRF<EtVYONHpFcz%QTIY$#Le;1<UBCA~C^@jYOtzL3IXOSb>W{3X`XFK=Q5@qS{y_5u&QN6`p{VTBqewyl*j|2)s2(Vm-d_mBRL@P^qA~cF5fDi20bd^%yJ&rgmE$lrm!1NLe-iD-=;V#`~51j^K!;L(WfvxD|tq?3<@FsMGlL<?;2&y(>rA7=a!mG}Xihd*O6DTxv+L*F^HMHdCyYOfNdwdtO5NHnJrG!Q@2-i^#j!Z)-ZBdJ8&cjWSW~7xWInrzP8Q7DHwo7%%GBMiVOR{%H05qYeb1*iCA`XX1c*pY>Jx8cZ;&`Gix!vI7Sr`k_Vw!YpA!h?r>q(yF%6EMK1~MbyWMJA=5!S<lq5F5Z(rZ5Xq~QvjMVD-7K=h0sfuIfRD47;>g$JC0^QuQPXkQ3(pjZ+SIJ+77@j3Xf&6vP{{rHhAD$+s}AhyV{rx&uv!Fz~jKfGQL5ptG?Lx*H4@{`KH{N!U4a3;0+&w}|0l05c0Om9x<kv&BV{<*5e<!l-#FQP{>Ff&(ujhawraoA<Tt9(s}pz{UpDPWNi5H`(<?x$qyy%Y723CH#IQ^E^Xp_RlIA&V+lV7`MWsuQOekP-TY1@d}GHfI;Mr@1~x!4{O8vDmUFS@;&9$Cyj4mSwdY)EA2qT8Rkqh1RcS_^)mGFelNRx?ncQ?vlcqu>9*Rm#2uQLMXOYBglSc?gou4s0XYGIhYMF1?Hl1fO`YJ%7i0O1ra5JH5sD8ilh6XA}M>d_=Jr^SHb}0QHI>#fPlIVXcdNR_@gg+zEY>K8Gdi!71uVQZtgbws)&6Q0@a)ey*r>dDA^8I2suMRL9cIL%thE25$myBqLrjVa_$?RuUACFiREfwI%L$y6<#a_4i0&;BW}NC{r{bGK$gUH|5(Zp^KM0f7K>Q|0JIqm0`Qb1Gj`RN69-QCXo8QF38#80K1lqtceSL(B4kT7rs0r81;<XxpSSWMkSUANVVgG+;tSAWNX@AvKRyre60RA(qS{kz;Yh>peuXcrb);z?tBc<bwBiFC#2trs{4TpF-XN+dt2^o5{cVWCevFX;?=WHr0RsHcoD$E4L<V8?cVHq!1+QFrs@mYWsN~ZZHipR_(+_`3KA`0XV?{-@_Bze=Va17+;pVt>xLB)J6374^`G^ik>cA)vL*5c<zX8%n-tsZB@hmOrz(ieZ#<S%07%<{IXtR6=VS5D?+!6|KmCzR_>#chl-hEm-$k>wakV=hVWCE(Skyt<yW{lk8zj$sjLHBm3S{0bVj(JtbqK`h{ivk5MyQITNIj#7uw4oBc02NSn8~?p(Kd!UY;3P1RjTs3`1>NZgsFEr4sFR5kY(W($1ap6M9bkjoJFTdHIOrO)@@vu{wtgZV0;C^UqrDEQm5%I*Ac6NOsV0^F5%|hB9x{;fhC{r8kLyDb$_nEbM?@AY2voxv#SH!7ufNiQJN$bt9vI_}s@@5?1MK`xI^}LdZB&DPYc3Z`fX8Hv;qInP8w_9-Da;uS;F}2o5`~X3B9^`N!ME7A5Wv>|tkB}1M)D>hHo!uDtQf-o#I(BHY|>?T@~#nLryk)5ouMu&TJu5Q>Xp$-BcN{auBL}R!Q4m%TR;UR0rU#%>&`Ejc!Evwy3*n^beFfEEYG9MR+jJ=-%IT^0_G|(vuLpB<l$gTQgM+$D?ejlM3C{VtXAkLeGPIC)xRjDaJs3Gx9s4B>|$3B7W6p(mrG=N7Xzq$6qrK}hEA~Mbim`^$RKTQ0D9ju?iD-%WK<R9AB*aVLcJJ@oTmrt+O*V*qF(^}0oPVywOY{$WDR?4OZz|bA|87Y)(m*rSV>hWxgV(UhBHAoLy%E`XhY}9MqI<#U58=Yp7@*0)}IT;fnKlw6lzH2^XXs+pSU{#*f?qB@iFPTO>s@!6X4FXBAczH7APfePKZ-YQ|5WI=?4bJ0!pJ}JmLjDcIwSZ4ZyN}09w-mr$Jtu_o_teU~qwvTey2Ceu|@58K$jv8g6Tod(H#ONb6r@7y3J>&%JO?${sbDi_GZxls=mx>sznUm@sQ1^M_QHT6%!x0V)Lh)K8BZUTP`14q?MT09C9W1C*v{3Ex~P_B;=LxCjl<;}ZDeKxrb9A2H8}G7<M$I5NYfH=cfWO|wX6{(}}tXq5xV6F!+T+S*$|IWr;3okR<*_YEhxI`r1_gw2ISQz?U|nX(cWi_;xjSG2&wXoeo)x})bNnU#!m)?lGviQxVB;H-mtd_(<>81z#S1RlQftSutS|L^B)H%2>#$Zez2Q)nqGn-~xPzYqByVx*}avt4TEmaL&)s#O}zPNbPVd&*i%pg|5;{Zjl}NX0#c+MNi2`J0hPyZ~*g*|+R<%B8p3Vb9O>veCujoyZ-{at5qp&i^r1Pt@llt(rE<G%KOP8X>$$O1Bd?7}ed{>D$0S7MX9c$@h)<z(<Me$$&)u;Pq)Jp#27$6nRC-`Q$8}Aa8qM?(*EsQmnd65-uh<Fk?EQK2jmlch4groV}xY3hm?w!>6Jahjmq}^S(t~;kYjI3_SET<SI7LdMlc3#FFLrzROf{>59Af@G5=^Ca*LGmv<eL&6X+&Bt8Mj1kp~`u6Zo%YRJsY!UjM5pov6M#8^R9?#mr$4+~7Q0!pN4A5GA(Mr{CJncxa9xWbQIpew^No4S7v%CvXiBal7JdJj$OH{owoMEkM$c#6H0;wny~f1x_)5wpo#Xl3t={N9O(WI>Tuc)?ZiFa`no0nh>90k>lTn?u=Nh$Q6UK*B-br8=ta&fU4{ZV<UdcSkM&Rk=z!la$-wo<~T#yoDYKoNYxALk8<AW$VN-@jPHjj!yzlN~Kil)b4>)6!hNCdTZrmrryt1D}4oL1hyYL2>5>gil(?mTe|$$kFE7zA6wSOzh(P>QrfcPX!ZG2pDd}xVWQ)C3(z1`hfKM}04aztI>|g5o@5+}Et%>6I`vP8dfY6_6-M|>CKTrXV~pP))~S_7LSBQq&|p?Wn>p&u*At=_bh4<_v1eb~HQ9GsPSSVQ-mdrkS1hVu!~Lm?@wx`Iv(7pn%dlRk-+KhWbzi?w_<0-87IwO}ylQf$aBm%v76ff==-bRws>6c<A~>|`mL`M<jSHauyCwq`GMESv;^Vxj8tozsD|CqAx=^!Spy8rxkc5zp@+f{#J;K#kp#`hjHuJYU%3FI9xGKj74tX)SGbor3lu&uVm4n3uG{b@gEj(Bb%>oT1#|KLzWdn_lfPo7WE`R|-1(^@Hg$5tYU?t!{2ADySej*hPZ|f?B%5SkJZ7SDYPOS1CiNqmw@<gJ_`*^Z#L+HeTY^jqI71?_s(kmk>Dksuu#8fdcJ(KB2BB!jsl67ii!-<ma1fF7lVI(liID}5f-azf0UZ48=y?)(0mC{_=@6VhY^+xJitnE+JU_UIw8&(JN@si+dpR;SmOl`wP`!6%vAzZVpjx6oF;o-0M^{x^=4%G{5&*`(Z`t1D=zj3`frL=ziH*1tO`x3{eboeKsC$Ei~nG=Jx4Q+$|+i>(T{~n<Kqj26CGE(N99TTn|?rT~OnUvZL<^xB)^YL{&Z$IbI+Fx%_N@M2_#ww1_{kN^3`*nroXy=Suwmj!ZvP(?9{r0G~mLn_@x*jVGbub&V3O^<FF2q^RwUXIomfo?GQaUjeb6x(s*N9|!QY5gAfYA6d3ceu>N(9Mhf<1MaA_RlbV(ZwOa8tp62lTj9JkKeDvWlx&q^<Sx^in}gf;KeKoleWysl3Vv@oX=t?{DU@wE^mqkGCnM(6CTf<y|Sv`EAisk}+3foli`%>;INqmWFzBMwuneX_=|^on~H&azeRdETKxeORCo&)jO2(y*j@lXSUf+xCdokj38IzMJ2N}K_!nX58_hdgA+S6zx1Qm@2|Ck2O0-y-Me7e$U$}Oq70fcS-c7qI2YZTKl}6f*gN}G=ia08!oF#g{NhKhGA=d(Bc4UV61AwK`^p{2fwS7GjY#C$VL;<u7_4zvilG5cdZpT`!DVAj;D(yOsxr~=Lc=G+`1#~2^|$B8@_Ck$q-4x$sFy9p7LSKWl%n20FD|20RBP@kofi*$B>6&;FK?T#!u=4!Y=QZ;{J4Bw;EA{KiY24ul20j0+Z&wlTv|Z>(&ia3T*ztxm8y1b*<L^Sx;O6i%kstIep{qmS=2JO=Jo4WE{&K+)_P^qeK{fOncyy<aalGz&sixyw1~2Uj6|C)a(X3aImOXS7LfoWrGv|7!h=;h`(LxN3BG%t<;;Ak8qYE*k*Gx)%?GclQVI}TsIAvs?M3Al>fD_}C|PSo#9j?x*mKNQ9_8S<?1yK=iBMneZK;xUBjoIELECD#1KhLgts3pO`Ww3s^0hkg{o0axI51M$OdZ`F*<*2P3{KTJ55&U)$BJ<y0_TI{K7KTDN)@N{I-LLauG=}1OkzQY7!4BRIgrhI7Ks`3{~|Rhi~4;ijq(c_CS({iLqk<%m#hDNSVW|1_+Y=V;p`R%B6@Af*_F0B!`Sj(%qsJOJKp<st#ByZyDS(fmlt(LOUMktUn!N^|9oldl+toI^=pME26Y~YeuW??mGmvhPHNjedmpZN)a!-vde55DxAQN3`>EudGfMU_0HRA=jJ*N%F>agEu;%!2m2NB5>hx(}OT7s%_f(IXHvLj;>+^I<^9JDvq-^F|TVJZ8+FCr@qEgxDbivVga%ZIeprq@OMlw=1vW%cyVUm?H<W&7kE)rv{TWaS=Dnm#ik5)o58Zxp~lFA9j%*M`42s-K0=>+=FBnbKkhyhSb(52~Df}j-LBbezDEke^8Yz5R{C7@Wv1L6Tz)(x$`OAmB|Bl8|1L>zz-(Hxx#AtFP<01%X;wPr(q#mNbcd4=|u2`!-3<kmh;&m$DDQIj>Xax`l?8`|GzqtV85mPaTs6ev)Lu&k6_02Qyl$Z7ff9`B})TFfX}x=6HL?S*NcN{Uj8RPL`eEc5H`d~`w|ohP~e$XNthiD4MFsSUiBT@0HiE+cSKuUxr3x#5EzPrnLJm-n3VGzmp5An7C$$Xd)q<akUY`PMJJxqGan%4Ur3;R}o#mLkE-twl5^NzbItv(S>Xg79yxaMu4@wbtM_oz_~Eg{O6kDV1OAYnUccK!qL`x9T}NGFcYqN>A-+F|3}oZ%NO8FvxQ>Ox^qM{Lbg|ZQ{|U*0KNb^O+zY&9Xdh{inNI^n-Rjm_}PacK-jv<CUap#z(52RGENOBU0U0JmpiKL#QMfizNlL0HZJf92}1b<l%TQ6pMy=9LOKUfr!-!kA#R3LsXn1Du`wra6l0R1_opVAP5Kmc=WgPise&CyO1Hzr>eR~VBw*}^Tph5pBtd404H|`afyNALE4dkS8K4O$pv7rJk53;+^Q<V7I3Ybd{yW~4@nGq*u|^@uu{uU4)fPX;F_$!F@)egh&Buo?ciewP}Bh6xX99#c`bgYBnc@9ijyWEFl<Xc-Z*cSt6#8wZ0kAk93f(M^!Z2ZLED!)C-}wI=o^&mix=iRpCr4{<&p%qHB~ApYKirMITx6l8R)qrPX{=2W^4W_Ut|2#HwvIe3buo%Be46ZF(~5^<H7~SKd5OEK7QwGxvGY)x0kQtfz+J$bU(|i-aFU&5ZZo4C}dZ1z)}D`tW4Mj)KN|bf}!%TgJJeb<l4PBaX({G#l~MQ%l!gPv5SM9?y$*%q*r1}fLy$jESr*Seb_BF)zb1qN_!Mo|ANgRmFqZ(9nc__b`D%&3tqL_dyXCqEEQgGi1zR}7m5FnnT`y^+enBAK6f@hik5e0QR<`KII<YA67~QB{4Bzz^uV0&e)ECqgMMa+OHT|TQHqQ@9vf!D@V^julI`?txFCrX#pT(L)IS^NYYm3MQpUD%ncPunbZV|cDqz(pvC>g&6U+Wo=>nm*0dt<1b^&MVBbzp*^^M96G2Lnm)_I&Ou{7n?i_^wb#}JFd`yX(M6M$;6Z*W49naei)@CnRaw!+Hl+UWK51i+W${(WM`Ahk3cUriAq5xv+S59+!gLWGr|R*nZ1xpA7-6^m^|Nqj2&nfU2)1pGp#eU26cLj9`Tzi)5scg+f~&W7ow7$yh5Jh_V4p31kc<U;PRCEQdFclf~8qJI5?{fZpav4OYkOjZnz$9IBOY0GWb(V{CY(!cWBcIL0FKfg?E__dg_t`bsU?Lm`$$APGGaN-G_4r&R{7`o5howi?-o!SP0ezTZ@6){LbY~4#`gQqD+MHY@^i43CWoV#w(MtH?wPe*2^4CsMj7{Gx)pna@GNd;@kyOJBq3gCR-lr_(pen`rBZ*~?cV$scmRt6SAhB7xRrXIojSgsfPn_rJYj+|q3v(%7T-7M2g{-|6kM!2{l!vN)vlxO=ZaV*4~N-7-6%t&BbP%<%U$!{QU$^b+wJ^w$HMKc}XyIB_3SjLReP%C8ET`l$;zIzfd7&^Y09P~?+VB*)_v|@WatrScs9ecySrZ!(b*T>3hz%n2M%d_d5yeP)43QKyH$jB9+v1staYN?9Mf!8ck$bNy9hd-#hW_W_2mWoW2C~-pS94S1y^$;qX%vj$~z3+LudCXW~KUuHf8$XI7p@^&eMP_rnl)TE>A|%8G&KN8_-)O(8;|1O(`wqM)_^b?tiO%%w0&h6N6->AivE4K-5VDQ|+_y>35mf`3)1DrV;_aIHvOJMMn}<A1&BoR0VFtaB==YW=Z)ux)r|+`NS+KNB7S@wk-5dwba9UXg?s?b2f)F6YPgodXt!DeK;6Y?$y5UnO%RMd*>g!18amXw;M3ErfG8tw&eGqu3mIb5@*W5^YKOq2mI$jN?D*>EjZ_#v=<*?Ej1~mo-MgkWc5S0U#AedG-1m|O@8A_ZdyH)k`$&o{herfTB)^9r)+MG^g`_6}ca{FIFyL8KfUmF8rA$wB_GnhiS4SI`riEgg7ADml8*YL#%CyHAY0dYk-5$(JuVQjq74&d`#7C_cj8I@)Zj3M9n>ry8)Q6<OzutXSL_*E<lF^s~hh4ix2V40_3i5n<@V}dlZLbY()TIf+#{Kaa(=>L-E`0my8klqh@VY1<1?#Ayv4q(7IH*z`vUpnd}Y5r>>LOt5DQ-D%D*(@56Kd0e=M_{B`zC4YuBFKVhU|YB^an!$G9KQwuz}^#m0IcGR6}8fJ)YGB~aEUJ<k$Kz!cZM16Swav26=y3Qr%ot&f+R{ghJ0AWqlg4aah#>-lWqJO0t!mFn9q=r^ai4zMetLB7dZS#%+vfw{|pD-J@IvtZ~_(Yq*cO9F#;v};(w?{(UkSrQ&z)(yMap4pJ4~@@6uN&W;BG?2Gb5regSmJU7B!!(pgcgDos1Dq;ZiMnq<o^m8m=!i{(VM91Bv;_X3(Nu>y<NV3A%}BULgJBEt+7j=bt@p<q=9Gy~1ubxTCp4PR+xaJV)lovpTjN*9QbqZ}6rlFQ?31jjr10mnO-AC85^oI^z2yF|sEqRG?Vb2Q@Auud6Pfq@7DIzCb&)*?2T-smv*sd3pMvew8+w-Huc=KhcADID?Az2Caxbrgx|$rsPwa7^YQ(WCY$Xm(+tboHQ49%liP;V*`Skh9{PQurDIDI;YANZR$q_?=2QHyhUMee0WVShnw(IhugXdqG46$}rM|3G2KkRb+1yG0q4?U5p*fsi|<>)THFu8&oxeP_&QV2>Rg4H-PsXNOnSNAOp4i&0%<Q4M@kJ^y#*0mSlK7?}0a|^p<p{tVEP*B7+7P7d4XT#^BBv(m8v26y(UID@SRMGD=ftS<R<tt>gDC)zdp+v1mSZG)9ovSD#gi&*Y+QQaMi5CcKL<<b9zKd1VJQy!PkX!Tif^*YSHi(0qyJ+^jI*nC(HUYhowB-!Hhu;O|Wp!E*+1e<b14-nyB}GHLok4Y{WMjae;m9n^JeIfAV0D&RkUSPAr6n{|&xL9Ch--Z{o8`jh*Hs-=OFj!zp>qKGy$5$dmeQksd01@ocP1BGmM5W0g>T)UUQq01B@FJp5Bp>xwq9*&Rc@~zZjd6{d2J}@5xwAp#!mS%TAhHdy++aX7$_U(|8Qu_QXa*w?j>GuMf>I*;}2WJ3;ZVXoM6a?Wc4%sxUDd(Ym7a9#qL6fsi9iHd>+2Pvq+TJVxK)1erp(vEqu$sGEH3|iX+m%O@SjUCr5UEaVV*d>hNE}kOa=cKfWE--wWVBG5UF|F0Abdf=B7s>O3i)MtH5ST{Z4;4n)WT$fq&ah*ZL-E8XxC7r{aUyIE02>{K@D)nrl*wB1oIuxgTNRpE8`YBU}B@VdY#9DLK-g1b*Kox_ySR@0?dF(n|mK>oZ#tFO;s5dbg`>dX|Uc}j&@h-fzvAx!e%yZBBP##YjQWgIJSUVFWhhIf;*A)=`e|oA-r7*K4TD(4C!lz0%LVKY^6_p3-;Oa7<mfW-u}kFt;yG_TzvfvU0v}{E-moEq!O$@d8E&_t&`~$ttI)dIDG*C`V(0)!M8g>XwXtvI$i}u#WGpAYmB95iW`HEiNNyhV|>$H@u776d2~|!9pBClydOXY2^NqN1T00^Su)<0ux?9&QI+``bgNhT`cn;p$BHF00!dXMJ`H(z%ReALH^H$xK^c#4y1V0#JG!?2>rEDk5LHyHU=1xcn^g$Lf#`r}^G`>f;#embg4J3kLJRgmgsrAD^9MRXIYJ#>@_slK$M1rjfnN~Bt=1ff<~-kmQ7UKRRdubEu~Zt;gAO4ts}aTo_Q|er+&N8C@U#{uPF8dQc~}&=2Kwi9wiiUp*1$2MB<aK0QAJokgEn2J$y2k!0IswlLyyO?uW9=?6o^|=-`i#Y)ud%`!<S&(ZqUH9qiP(a6cS>+l_cxx5E6xyLGCc&&+AMmR>BOzJ`p#_?_bnF^a}QjEtkmcsp4xM_Ai%jD(eO7jPC)mJpxWj%#F6uqj|7fm=)`_PaoW&y1N~A2luwC2$lCD*nmr)61z(R(l6vt=rJr=fC6}*Cl}Wn3sEM~!HB*o>TxT4EP<qRjEY3`&wTBK*;PC5Pa;c8t!RX-;Pt<dE6MK`x5mBTN=|Yp#8s^e<nN%64)|gC^WaCOn!?XF1$3X0m!nXl$L2>02bAWwGZPwopZ-G^4o=EuJ>&_bV9l34n};k>B^Xi==fhNjdr?rdRws}tIC=}2zt@<Xf^HT9MZ4SOCKO8zUhMsey4^^7gM`7f@MBU5-dR`kz)*g~-Vp3OKG*zUoX1t<GD%e*yB`J-Xi_)^@qh+`%$#FlWxftE_b9@Y3AO-KS3Qu|z9anS1wF|P1XPuDvj85Svatxh(ljzZvGbV9)~EkB_BjpSbfzD$jC)Jw8nE$zoYsR4mo+{$+v5|HiB#T6O=3D1NOKPXKc5}D4|2O>XG;>f#BBNzx%db=P(ken+vV%HW;gI@<A_;6ub{k5&(0%v2WpO9lz0xQg$z?KvpW$TwoD21u*V=11rt$E@lvKXgaab<&RQIs$LtEweG07l1@jF|co<%MoX)tD70-h4-2T_kO?5+m$@W&9ShViV1*b>&jdwEMo=hJnOM3-21pUP`Y05WME}^BCiUUW`IySs%XVJS6=dTzdP+x}s`WD)aOOu^~;~-*v-9zt$-h?{w7jsM1_Z(vga}rTFP31rd<tMt-7wPxxp(Tj|NJ%(F?j$E9s{%YlQoPI7kwbSUp!rLHYamsuY!BJdVv{mvz|^;(J+aJKTe8UWK(M4KgHgFj0pPG%Y&3T3jb2?et8}k)!=?WCLjC=|?L)}UND$qjhEMBm%Fy+*sW+YiGDv-MY+8p)CFD#>-p<tZa=pLF`pg0O@%EHEbpaQYFnumi+sMr{DssfZ%RPt>ln=^jhg5BJB@{OgH~e;DS->(QkspMEW$J?vU4|CY`YL)ZN~_Xr!rHb!`gRQaQ{q^l=@plK-z7SO@qgF6v(L&}e=kIDZTZ3n=x7Z@?J{0a3@(6YJ_gtY=c71pnR^v4bSd%+Ngn`1UkNZ}pB+x@42u^|Ekb{uz~B=Y5#fXw;loA3!!<5K%W)C>9TQ*?+B**IY2~Ac5+fw&OG$z4S6sN%(&}h~?tXN!so+!<PBOP%XK{ia&FFU}`AW$C^a`vEPgv@N1yDzyA-!*SP-;iaX2GV|!Y4JtB5F2EVXCprUX|7|D4;aIM#~!2w1T~rVx7J!P-9y9#R{v+twt(Bn_+`<Fd-Yeh$7qQ&_KMiQTyK0o^%51r(n-vxT3Q%#u4yU9Z9fjLJl~FU#GF?uv{o$(?TE9iv=+Y8v0lmc`bY+r=0^e4)Z^$VOPAVgJcIM3Fn3pgDqT{zFg`aQ2Bv~-I~!dH0g-k_p#n>a^+~X7&x299<_Y<`1-5)S7EE8AGP-aG}b?SvUdf@O5p{bT|s#qnHCA0Oj}s?j`kSUMjtIcq{><f)(}Z0B53&Z<iGO`W@3;ws2f<&SVb3mS{cAp6UL2KC=0LD*xw3@<`8?qqWsz5S*}A3KENQ{berIMGIxc7Al)bL-oOe>T?rtOBT*}#U{tZaveS5YVJDS{ruZ)MKUe&R$aIhG$RP~mX*622iNr^Dcb2&%7x)LE(W4!Eb2Q41ucu1C+Y~I|8vU~oVpVa3y-SZIU87P4Sm6y$cCNd{lq~Zx2(bJw(FWy>nNda6S6>=&Qf+JA3SR=`4MA*xt_Du1944Nn+`xvr|D91R)wk5}Y*|G3ki%B9R~<KJ1&cibI(|T13*_4QpeFcUG4tVQeE#1$q$13ZW|9g<=-~Eec7x|_k5g*;eaZH#82Fe%b8^$>BTaQy@tPw#jPHq*NYn_N141&eV|&wYLbgB}{Y)k`l}3Y!0$;i3b9*gTH)^;a+yfiJrMt}%`geF9ezEVX!fjQ3kaFrG{vf0z$t47WTx*x+zU-)L>7zT8IO!9q(~Y4wEzJa0<ub-<ASKaD;oTK?-RWZeBEN!KQxNZcV=Xp?`Vp(F^57(;{k#EULdS_7_VQ9)0Z35;5_tQkI|x?E!u@$>>q$11+$mlj*TI5cdF--VV-5A2E~`818_TN+a=v1i<qLabMp<kRkqZJAK8jPDe~P*me(kdo3qAgMB3$Q8q61a|PK4JO%DOU^cM^ay)Z^=$a{v9N!dxbb2!{0qt&mNDmP<C+-q63XsjncuaIWP4^)bUb*EqeZ$(Amoh<SWu_d1cEFztxI>jtcfUhWgq`4d7mug2W8WYFB;S4yN;Z7ljuz8Ut=W=8o<F=W6w-pl5)o6AuPKV5ka5yUCB_vz+QHH5|lJG7=Ga-<wktI;H;ww5&6#cRxNI%bGFjhG$p;R%~=LJN}R5?@0iIU<VrrFFJhvZRT9M1k^2+TQ#~Z8BG=xx`<F%}T1RnJQY=c_pjYHIgpzGW9S`UDkRQg$!%G8VUyKthwZK8zfoU<n)b}zRT^cVlF|%kCjJ=M9Zg80uQ0&mpM%}eyB8lRms_Zv)m2`!u?;m<b(L^RkCX#KL}{tw<04#lsg|CfSZT&@Uud>1itrDNN!lCd*De_Uv&=`f@;}>=e~WPk-md&a*$Ii)5#2dv}h91RK~CTD5z69$Mjk#veghot8u&)KDj;x&?+ct=~4lBkgAlV)pJkz9n4b}*T3ER4=ZzU_V!%MKbk@I92Wg7Tuok{j{6-U=yk(kLeKCp5b-T%@BTSW-{i3HU9<PxfiZ)=U`K<Q!~-ZfLP`l0U!7>D9Nux}(r*yxYKe#ul5a9_OFc7O#QOl>4i}tWFah`riz;Mz8>gm3y_#{dyA|eDh*rqf{<YFhW2-H5M~Tf&q^{pJqiCJEqP1d&3>QpEIJ2c5moEHl(r9Rl)S}1epK|LR1k~sqcE)6w(YFW}h;Zc~D@v7@=E{g!K8^KN@6^2V(%;sQDH8JaEIFYp&Ku()5wTx1@^Ui(_GMUMMaUr(!?efmSPe`P`_vME8<adC^o6P4T$g+kL`b~7!UtL@{7|0!ZGAd{c6v)=Z|R$w5AFSlk91V^P0`1@g-vRV02xE$)a)8>Xbz`|;zrabk97W;Z|ftIFz}}!{{98_)BeF<OK{v>=uFPeRf}f0sleMpNxu$fLQyzg<78|j$AQPY%e{{~c+G>^fqtHY2Z3ef7edb(mU5yDJ(Th3vtvw{qsXF{8cM5Gv^oo~>Gr2A@)GJL*o4^LrdPY|G=BkQ!AMTApLYl6I?G+*=o+(`O=(pF*3dk*VjIaxo^J{&PidG?o;XE-bWg;|dR$%GF-YM7Y!FTWXnY8&Tlq+bZVus0;~wA1QtRX7HqK0*d1=_B(z4^qFI7SM#j|rOLh|_y@Z4IP`Bv1x&p}mcMW2K#i?=9{BIqaRS1&<*+NFbZ3<$sp=#E`TiNcU{PL6Yyu>d?}c0hXA+!jiL&kqRttlAN7B|;NXySX9lmy7^RZ@<xOL#_#0@z2-!YGxueG!E2hL^DwQikUz<+Zf{P2N?($Hni<XyLYe_Gwa*cipDoG3eu#GVfvvM>NkguivQSl3lsd1{mbfhjV3|AkOHZ!J+Iyg5TSDuP0oeqhRex(C(&43gAm#W3}{+%{LdG^R~99-3xmKZS>@GXB4)u>HVnDxU>ip2=)&s9r&2PW4bUrqcIecO{n{LR8rs%|XEqJGdZ#fyHQybkZSM|Q=A%~T(zsXe-Nr14?_yl5`m?OeIm(C+9DVwuw2Rp-L0tQL@zU@8z(KhZksb@a)v3S`GRi)UN3@DIY+NYpOdWanBvH+ZFF)~)1hk+(0s;LnFB|_zy`Xd~(x_jQ5<;{dIh~T;O9nVH6aN>WMLf1nq;pEl*%ppUK#~qSx>O$74G*IOTU=q|;)jA$qQJ3+EW<fKotb%Jiwl&;DtBHUIMrb(m5Ht+>vgJ2gb<b*R?!Sz0J?bYrWf<K%maCxlq@H9CtLaN=c!>jC3M^4&DA552LG>km2&wObPfXze%p5md1QGHb90DFw+xRel0+H~?Bw|yAz_E3C(vHSPpv`L8edQzTUuuUHnp@i7e1^QKE2J>v;&>;bB$;iwmc(!tmtwpHj`zW$(T*S*S;$pF)Y=Y=qDmI<|I(vQ;3;^hY%-h5Pfn8P7X;4{pLeVkVH{(x@S#_2mrW^Lt4`-Zh-NAeru<<K*Q4!g?jp;eu4=i>-w_dA>29pWn55vgP;I2%2-D9zcgFn(BIYo?qg9u`7XHN_|E%|bjdUxojw{EujoBc%k%at<DkEBS&ZH@n(ab(#%h-6`x15texcJ<(9_C)p+<@dTvozDDZ%t$7jOKVJV%}e+%`J!vex9SDyJfK;kR?bd71<`=jzm{*)-Bu?K8uBNg6d3835yN^YR)NSPn9;u~0E>20YFkR#pKnoXvUG_YFn>8(j-;RY7z3$EZI^BY@dO+^nd7U#Ez)T!DS#n#6DxAHxEP3K16u%Wekvm^S2l+aAhi1*F!&!!{Mx0)XVMcE^ROo%W`|TV-cC2e%mk!#QAtMv#3p0qmDht6X46-ue0=$t;C)bUY`{14;sL@pk@7lEgh7pk@FxbK3@`3v>i?Whg64o)-MZ{Nc2JaITxWDJWMw<uF^LZgiVr^u$ENw~}QVSD9F{-19xYmCQclJtjnAji%uYy1a0e(jNn(_*n|O*cK#Ec__`x9&+D`H$7LLV#)h>zNbskIG}OIr-h!U|1KmD;%@fT^X>nF@#<c91d8FGFGnM>L|^|k**9Pp>wbSc&*mKYbS4oK5oJ>oN9q}2M5v?S6=@9-cFBrPFA7GqHuB5d{uCaj%L~JT{v`uBeJz1;sDa^`qA|<3z9U_h7`-xhto{xBI}jZ814`LLg|(rHozxfzLC$mz5G3B7!cGRVhfni@Z$|??u^+jYHbqOO!6=puDQQRO?2av(+4lF4sm*Fg^JnB^kdh_VLalA>4_lg;Bc5Puc>kHNsPCW$S5Xi4TNVG5TK1sybhAD)72{J>!-@2i^P*A}1WEp>D7B;+aYo%}0xp~t(xVHsq)q1jIWoPBUy_IY<Y23oqpOvB5`RR!DQ>rXaKnFIsiV+^6H2m8QxnT75lq$8;1zL!d*(X8Ve#?5pE0(?6YYB&Z$#<Wtz=KXd@K$XD5$!CB{*|>oQDnW)oXAoLel49h5_6#6%>K~f-v=b496Dn;LVa>evJAKFOa+oChstmzA?|>qN;y$EDE|@y=+H}T^O1uh4?qGrHAaeI%^Fw1(G^j)4}dNm13=SfBK_X?TB1OC9iFY263s;OUQnT%HCd_$gMQhBHY&L<<x7f_uV5<T>+z%jU%KunQCUL1+>wE@gXroo(ZzBYSBEy*Y@wKxTN$Uf4H2d(f+Mi+<813+`uQq4hH|Z6)l><C=zZ(E#;;h{>JVE1uBzCXe5wz&*)yO(jhUsvfj<S%Xp_+;5`IY%nKp14H$by;Q8$YhWnVb83err?mRnLen5qS=t711aT1&xDWT}Zg0x0+XH;TXgb1e@H5(&CdLS(CO4Qi$!m&p?;J5?GDr7@0owk4|@KZ@=CzuB4QqP6BbTII>+>}Q$>xFFMmW&E@>?1h36-dkjvV+zgleS|ESJ&1VS*{DJ4w_~??o(F5^;XLZ@<Z4c2K{wfpt0^;0(%r-mhZ)~H?juUY$vK~N=YDHsQf<6Rn83)_C1+(BW9X+dPoZun^S>{%OIS?-^5`}(k$<yZ+Y^a{QBd0vpaojqsiFhCRUtt=LCUhqnNq=REbNpQR7kZiKQBJ-A7XmTC`02z~aD>F-EUD9^&80<e}|zW?%lZ$JY>%%*LlCFEi=v`$;+#dhVZ%Qlew?jev7JVEt4$*)(Sbog&peEk%anGt^h+MNG%+)<<)ZuLvS;fsE;yDrxve0Qu<ceUmy2BOq?F=dRXP%bQ$s7d?vq2j~jMEvRh`8EtYXrVv@+Hmeaw;Y~?;8>W1-<XdO!GF*Kf`@~tff<|G|Leu_&<_JGXxfhOM!jA-Y!KZ$x>d945ywIT29GeN9tQ(S6qYd(R<3~)O2VO&}c#V~d{So6Y>0M_8vStWEZ_+OvO!Ezka~fTb66BsAO@9xm85%@cZ&n$Mdm1eHOHK@0axGAHoeuk<dZocUf;nBB<f4sLRUVxO4RPg$hnBjpe9mg2Qv(rTZHQXcDWy;BEyj&yQSYU}GSoww-X~jE`PgVz<XVDLqASY_sG}B$53@R(Qlen|fLKch0FHB|)+1AAu~Fml)NF@Ow8*AA?VNax*`#DU6x2Z~bb-eEp85n_&a;PXupY*3M9Cv>T^K*|i|x()j|HO>fNoT&L%4sf8mL;i;!*m}!DOaUvcYbkN|1x{)$>U<Ak%U4BL$+%1ZNNIxI98N;&R)@!Kyz#%vQ!jPeYwG-AJ7xWUQ%c`J;iLP?>=6I1RrBvBX-mLcHr|>_a`Kw5fY{h?aGU>@(!O13g&BQqBzL?(JpTS03q&>#N>Z1&Px`WOQ<-);+m+jB{|ZKM)6?mVCQq_MAxpCWszI52tsyBk$7km-66wV>E+iIjd-##9(`g!M!O3#QDK%<Cfzu3f$>lIs;?<7$368ycNsYYNfuCb+DHsUU5ogeW5RrdX3U1T}m#u23L{gabFh7JlG}9VU0?LTa0l9fF>%WKbj980_uvZhB1Md>-_u=1V^u!sF76-_Z%95(lQ_~>;HsaEP4oAoMo$xMl+MO`t=HCyy~|Mv*nUND*+_>0zql&GWDGdVS&o=lm5nVE4f#%yC`uOcsz4gGEZW|&7TfbKzOcB$I-J~U&mZV_|5n=|6js`4CjoR5680*5K(wf_;2cPvEBB1;~02kg;wLpdG9p9{y3>&?x7_ROV+Fn>=cUQn!j+lj73imk#p%cItz54ERXNkdm%@l=<-~a&L?LlXEzQodU5o4lMQ2P43n%f+xCdNOiw%bVI5|NLD;S-TH{3qwK49YLGNKF4Dr2A0dlM37}?DS7B<<kn5pGFV`ht32XpbOaNNqBg|A8dYFK8bv}l_Qgb`|f*SJ;<TF~5WMj2Xy*r2951?%|?MJ8tc#yYF;-I^J8mZ!Z1fxxt{W7_aW!^7;A%&vB4xfc9(aPCZBT&2Sb(6N4G#<iLN3R5~HY=GCXRp#4}CV58gttMDW+JAWU#%3wE!?)gv7Tn;AarWSvb3E{k`Y51|dz!umKZQ@xSdq{&CBAx%46@k1PXNpa^q4ww8GVIlfL|RD>&zSBG0}5A$Qf8Vq^P)+!GKf8uo&bXDpidX-UsbwKyyr_)Ph!lYgBC0BUx77kqDEKxI5vgH0Y@%AF>Hz_b-rh+UJ<dc9OyZ7wWns7`4-ARg3W4r@K2v?=d5Pk$qsSpHUjLzv++JZ6;2ul7t5Yhf|~_QAsgq*M7v;i(Gd1jp4HQEA`$$0uzyMO=b5a0Md%T)|?!Syy>4+=wOB%?=O(;0v;*XABViUpr^AUnPUwK=O+{qAwXWE01nhMjG!T+F*I%B32tGpa+z@6N2Ue)81Q+q<77yeMM9+fawnH6*_Rb&0D?552&uP&lPTo1BrGyPt&MB(>QCWegu=iTN)r4|Q5LENjA)``3aDM0WSWsTCrfCSh}90`=c&pBt8i#ACmzLfM&F|5{V~3UhUQxkTIf>DvM0*Ueu5DpOD9rOSSTXBS=50#iTU0*S(~5eHUaVi+M@XxezEw|bnv{Z;<B>)vV%DZJP+<@<u|@9ZRtRB@LEaovpe!n7SW8d@1J)U(?2pX3d_9QHrBe~*Ume*<0qu}WzYJmXZz=sbE}lX?ehRXwATF#u5ppSDRjVtZ7K9r23WCcXK~KIcFod&Wg3gO&p`GM9ZZOP7ggCb52E!`TI#>3G}!kt&}Cx>@)sR#4{JYN5fV&JExR__gOg5=cMGBGDu5S-eyWv`NXlgJ120nx0&UZ@w*@0{r7<gEExSnh9gE4x8AA)72UaKF%sd_#bPXvz35);)$1%18-C?4n*R3rb*_t|&37r5IId#az@{q%+kf_t+$-ufJk&=6X&+T+aLbYlz%rFDPCGS-j)!TXIZjP9<I3e7lU>S6O4ih7(H|qV|_FZdBdPMk)Rg*tGDA@}(Sp3CguXI^q(5YsTQjt@Vvx}id-1G$*_L=-%8w2E6P~l|GK6DRU{#Dti{*;9TJET~_)yAABS-14DUE9S)2RGx>zrmMH#DOcbtb~0{<&GZVQ1hNL9a8b?f#OYojl|W?##y+2fvgY41a(97FBjpi3Ia*Jz_Ucyl-x7)>&&1Qp8CbTdp&4K=~_YazW6mZ!L%#|Z*ihs`~Z9p1k1yd6@l;$f#Yu5(VYw~^9P{LOqRbB!%>N`q&pF8&60TelC!~oEEC7-9LvBDGoos_+P&^;<Nn%WOu0;zY8-(k7sh-sUTl5Cp&Y%WG7GIK1b>9Y<S;@@e;i2ZB_|Ntx~?5D^7Py<)m%7KmI{{NeF(==im2*8D4VAXRK?9`QSGUm|B2-KgiQ>W#30_(;(xsLG=L3!u{=wODO@H53$RUyg59cAq0X2`T?Q09B|H&7lfz_XI4j?>(5Nv`Rxl+Cx7x_XoZo3Z1B7>db2h$PkIoO)to&UJvw|GxZxLSVx_=^i-Esxm90m<JE}?x<i>5Bb!4X|je%!RCh>ui|B-p!Fl`<Y$P_*!*eBy%E_jy&Y=oE9{T6*2+a2nP=&`Z7VFQoWqm_6X`s~mmDFV>v0lYscTd}ziG8+_$&Bs|8nDkgy1N{FdWkOxxi>X!N@foA0+J9O%^al%Wa0w-{f0lq&^$NS~Hj1-Lzlx9CNH;JUE9hh*$pRZ8AQh#Ok#4|SexJA;>B<5F7&c(0`fj(Y8d8PK|1RvSggL%6E8wgod)$mZ)=o*j#C8ePqi;D!-CdiMDD0KC&5GE7@y!IQmkt$A<aQcL4TVH=b3qvcguxl$b?eZ>r{A}2Lww*laio(!xcyD7SpW8%V?@D<QP-DZM<N))>1!Q_8=Tf5Qo{8Iz?vsWXX_HAgv<gd~jqrt)&040SC6&(RWD4^g#YJIZ5H)U3!^#fkks6|Pk~mcLahz{#0Jfq%M{T5pfVlOjHhykZ$$Wd{4>uw<54>%zbN|it*ST%K!66=ki-<Z$?GyrdqjHYVQ`P6tgQM|pldF2fu%%ehRsCP-N9t}~)oNoh4DYGG;s*A#zJM5EiY+RU&zwY+1JujPoG-I+M4kppF<j|hzCGliK#?z#`--kok+Y(#$#Te`;^S|B?N-u$kEn^H52fJJDBGFLlw=N_Wd6n6j_XuZ!Dp5s2YcV*)-;*gc^YHI_p-M?;L0TrTr*YF66FLHlJc0&X(1J~PTS~Xw-nww#Z^_-<}jr}Ej~vWr-(_@O=>w5QIUzgw3?QYN3nR6unr3HV}ZtcB=bFF67?K{g%kOJ1(&$^9|^jYf%wV;sf&>}PI|r;%_X;yi9uge#Xr=gvyuiTm&@(6R_;ogfZ_@e{&yX@egBg@NIjk44Vbw<P=QpexG#iWwUh`8B+NM#<gL*Fp?c!YvTrYn%Bb3p5tk6gzcthky?M^GuJmG<0m`}`aH`W;bmzYRO{%$t8XqhO{^6D=3;12pFrvJk-NH)boK0_8d|Xf-w7lhi4ccva&hTdXP_0|u&S?H!j@YPv?8Ra(7<kbDabM#$j=PEaARkF9T}=?LiGp=<1L~Qu<90X+sZcBmTdC+|JoQqnDtYwQlVGMQ5bCnJi7v6^op~43Rg2!|db*f3)9?cBa@jqg-@M8-o(f>P1N<RFfmw;55be(T*XYK71utFeI3eyc9E(CBGM|;N{-=<A-~IrkPuXi0Y20r1FO0nfJo15-e`GA1YS(AxumI`R(L0E^)c=0LOBoXBSuc&$JIYO^zu=o7V-V-i$mz3VTw)lIq%u4$q9g4w_1q5#C!`P19kd<zrAVwXhSCm>ZGo=+SN@(XFIBPIv6Pq5q(V<){*GYlo$19i$2;oR^byIhHNsh@D2UKY9S%QKLfaU0l})|h($S`iyxavkz?uOXO9=2#C!QZwF`5x{2!*yTGzlRRha$+fnkd~Kk4DjSo$qm&{n@Foc-xV$O$;LyTdFBU7+tV%)|U_>3@m)_a(Mkn+u0Uob;14@!-;ONy#)f=++O!rs*;Z(!ctYlAiqw{Z8O_!3)%7v!8%Bpjt@Iund0@=_v(-B#_!RXF%Pk4h(xZ=`aIKH|4taloIXXYnN16hB{Otn6(9byL{$ld5QW6(f$Av9@I>X+WVpt_MiqA8;orFle#A3-b2I(j-?s<RXIX^}ja(?S_Ry$v{8D+f(l6Sas0TwRLd=Q+i3_>h9%cmi^J}V7^&=kJZ=biPj~$#b3S_6n4lsGuG>zRkiXDJ^uE)An;z_9@n|epbEb2;<$mlu~G!OSI^cJt02p&n^dk)wl(vpU>`MHVeX(KrLIqJf4M*p#a@K5l=n^)f}F_xq12tbIT6v^xdZB>W7Cl4ab22Pq_?<=}bs`2){Im5+$OLy;j2F|p9E+zoKrKt7$=q=*l3Jo_};sY%Hqon&zIpv4hmb4fe=)?89d^gO~<|F20;DKBpv|zwcUtU1epIS-VQ9{+-pQ)6#Z@CrxH$xb-{uj87Wu(U7Bf4;HUp*JW;>b^}8_Jyd#VJ{^e=@p_Po!BGjd*0mc9dZkH1CO0icwaeW~d^m8t(!oIcG;)zza`>GsN3ssy`-k6U0hb$+9;3DrgHSS@%Q)b74GH%56?8(KUi|74jM4+s2|N;nV5R@xMp@pJfD!E{29HmjB=8Gm--$6UdSbhz402sYef|>}TCXV4ljSy}D7DCJwu7Kbvp;bjtjqF4(QE-g!3z(B3FkNGVcL2a5|n(7mv3r7$QlzO07D2#I%T^`7A*+h3HwCDCB_O)A-WfcWEh`<Un0G}OW&kU*?EZLMfx3`8e>#M*zp!wr4ANk}~a!SW{xuRIVPzLB^&1k6VDF&i!WDK4VR$80Vv`i?W{9O|#)1%c6kZiGvvV#DWnY87uta68mcGbD%DAIfdMRWm8d4qXe}MYK@bYsk9B|No9qrf^y_|Jr&cg4MwPSf02E^FpoA0sVHBR`Mf4XZ5>$g(l!!#Yf<S#`OYW&v*=-1I*osR}J5?KxHCz?fAbe-<>)jD?}*i(#kS<dKSkfW~d#3HU%!-_E<=U_K()+3=Q8Aum}zQPH*)?_#psE+tmd3bX$kJE&h02j^X!%laSbhORffF<)d?w%V%dVoNQ$kzgWw)4u3`npMQ@)bJ(GyQ|MP+4%0XWRgI!!#^(+;hM&nPF!a1x`1p;7Yeb2mgr*G&f;;)I60$-!^@qOFykxDqr&uMVzj;5Lfe=Y8*dUg*^Mo0PX`vu!j$hm{$^7<~DE2W)YV{Ot?VZdtCZfBhI(iidEg^bI&wE%t7>~1^Q)59)Q`D9Y{WR3_#d|Q7<3=pj_L2;(;M(61TLZ(IxN?30S!hhozmCwje?t5<O;-Rqsp<lYw#=LGz%tbwF&)d1=U3@}vBa3GbNXjF;seJU!|OvX=Zp?c9Xa=0|B9IeXv}QRj9&ld5Hg5SNffk`ZsLI~*^9uUMGy4WI6yM19M@vZU?>2D>ijMX*^fd{*gBewvvUxj#&5%a3yM#i&+~SnXm$|J$^-?VWi}KcnDkLOJ5?{BFL{lCVpkNbUFjA@IxzARAoj)Nt_qz<h~nCG<$!+;Hvq`u1<Xt0OS4Mp4(3^rh(u~c7)0Mua{2x%wEedeKX1KgN4bkwA3lJ7I#Sihvrt2|MxYoxowT;$3F{PeW+4!C4T`5iSCHDaN5;tv>T`!b9EqbcE8^__gcwV|V3Z3Nm8j+BQ<IjeqXFob`M=+~Km_7R*-m|bO1y9UOM-*=xnPfCZD$H@yH53O)cW3b)DXFb&02a<&IyZ-XqiSi@~L+FKoXZYiq2@*O(sclWjG2A)E(=BZh(&780)!%+qWQ59ZqF<yCAHR9Id_(H9=}IHLKE1Z`(z=)JCaB8Sg?VgA7p9JbHH<`EL2HVyB}$%2`jm+#Az63Ji^%zl6O)#Q<ptqb4(U+?cz8u)<@berLkADWc#(GwqFk8NYJ)*_+|lr=7y1zD9kk9AsnZm{1hvP0$}E0dS)LS5FqwJvnU705ho1`sX=ZW)96-T3h^Z_N+cJ?4Buk)IsKKfdWmMVP^vGDlRx*VF%#C5<2k5Hjd;4_46bL3o_^=D(|K_Ru7roB+lETVmHBWeHCt-N2c_3@;CyN1B{|_P$Y(0t*ITe7oYl78U}L`YXC4q1r8g53rQV62e*49aqbFLoZ*fIVOJUxu($8<lAXKx@f7w&jNb-Q*4tO(ZxFkcVnWCntShRBsiWK@>Z<ygOm<^dm?`{kHn<6bCNj8nTI3zid8;p8WWtBN!WfDI31ZyxNxJNR<}W*2h4Cf!sBy%ROYa$*^St20BDwX=Sk^plhh{*Va|WyxY-P&B)3I!6C&gRqOe%-6#zN+<Xb-T;mV*jU!;Fgs=x6j3|E}eW8jqBv6x(F2M({$_amb&Q=Mw^h8#62V05S^cysYcXpT)vox&9?6L=AsM2PZvWOyxf}Y|lT#DAz8i!qaVoxuFF<k8gQ%?IB2JJA)%<;!>sOdT4P6o%YWFW=R5%Q=_{cp{>euZKA=gXwEZ8JhF2dY^<L+O<w*Nffqx~a1P6oWk)ez4_3#K1?_}@@v7jtMW-F4DJ6{Mu5MTYZZ{PS#NN#ou2R^s>zL>lNyU?;B&EOQ#Isv}8aQr^cL{&A(F<q_Sp<$`{B67zh}^q3c_Lgvd%XF+N8f~mx?d^VKC${xu%TJh31h|uR)vB65cFkAMM<D7_TSH|e(eL-4pAn%O7<Vs^ZPA#lXE5S;+oUGG}BrQ{Gm<Dt?a|0cJ``7FTQex)x}7xUzWYu!^Jg1`S^I~RnZq*brdY%G?a8(@gal6gl-C2UHNg}!jmSg+f3j)aNd_7?WEYn67@cA(^T>)9Hr(gxciU_TNsE=hm;a$M&S!ZXHcIe9p1cRZk7sy?q#(QM6zI`XsGOLAJ($Q<|tab-X=4&E5OjeIKZC8Gf&p*=;|LSq%=!R@jNQbDKLMN{%jXL#MD|eUo?WN;G|4n)yp3;ML@Rg%rpCx0*QX%n&7*gD<O*wMlZerpt&^I0&CM-vD>$v<GKrDxdie+Ode9GFJS0l>ol#zp6$a1;BL`qJ5#vF0IrDV*zWCN=5`4^&cw_FbAy8!hV<3rqQyK>0Oti9r7!f#@$g`IkFni~pdzW_;HJ(MfAu{AwNWXxb6s6{7azEw1#37P*uwIjO!<Tys-JXYt0+pp-1z)|x--#v;(rmM0T6<srDA8af&<5dH&AGS&ODt8u%cs4g}?LB!t(3(w6i{g9s_ndy8>U=fy|z)jS=-|oBgR(#u2Ey2*|P)J&3dxDEi$*{AKa$XpmhBx!+as$pP~uumP#kW}Nyq25yZz7+9M)!>PBHIC3gssrRTd=${<cIN5@{B9_9Kwa)<%_Q?bwMxR8wrWgFOs=&L_qRF@3Fv2<>vsIbd{HL<?uoePE0-dB*`!m~{t=4{ECJ4Hz<511yz>_iX;4|MC=pr!{pxVND&lyfY<tGYDeWNImKTkPWEG8b$W-+&OfK?oHG_wX}`CNyGua7Zp!gdM&VFfE@L`~bN_v<)%xfHzqXzL0m*yJ@Uj`ARs!%4jLQYGS0>N*<-YVZe5+{abE__*O$ca;r&&7EWjXF!b}_5ETwg(!Q#5UUwpAwGmsr(L*>{*m%yqa-+R7u0owJ(NEiRpZ(H47xBsqwE+2xYSFr;Cv5WybEX5NQ6wjFH0R>;9ex_I}QV*nSMMjVu@q}#<3{0%60L!^W=;30@B&cTPZxLgi2DnCTZT0*P5!f@ea<Xy=T9q+l)6c<%}086>FRgn}?(^bC^kuxD_E-JTgpkkXV8PanvwXB+6QQ@Nfuy%o0<`D5~@Zs)x~42yKSgx6Qabh;v)GN)4qJ7l|&t4W?n-H^E`&Y_XVi7?mQq5z~O~KAB$VZT~*mM@V=)Urp4M2Ok)-ZGxGHjkU)PGtpRhe$51m<iYE5sIRFE^+bR3PKmWuhtDf30n`8CmJi`E6DF<gS`Dfrjqhe5W4CMy@Px@j5Qbv+*tnbE<qQyBe69uIFfYd6Y1!l3lcB=kjK*?dTml?~0NV$yk8?>S_-T9Wiz_j2ck23V;WEcODfai7^}WU%W&UOwfF<vWrz@DDEg<F;h&6iH3XH{%aaFiH`IZssr@&29FaJcg5N9{MJ_DU7kAg2Z3hW3+ysUF9;ytLmbKZcMM;eolp-NM+)_y4o0*Ee#T}+`{ff0e~c{?W8eA44SB=Tm@u?!OVi95*-IxbUsU2;DFXAm+^cX7cR4y10YpF2{m>S1*4&jwBpFJ^TACu%m7FD!ONn#9<H>JB9_Hslz#cYR`rp<r-XA}8fluvTANCx`DZI!8K0@4%AY7&8ub3cIRGT8jdwX<;ugiYlH^28l}fwwbl|CsmD42BaJzAwyI+M-nAScar49j!qS_U7JD;Bjk-^yfb#1P^_zeU4;_rcmSREv|x`cx{+dM;lPpdu$*bq-zOK<D-krG^OZl?G^NQCM9o@bdTdf_Zl!5dO>XLJ;fwzec7uL1rvbEVDN%{enthKuQlnL?8rG8In*l%_7#69D&cr&)G>d*|KGS;euALdL2W@LgZFXhFL-8Z{1nqNeS0+TCk=f9r!V|x%E`OZGW)M;NQ5sd)Co`a_x&!(hWuRk!a2FRFn=VG2C;?&J0X6!>qpLr_+3&u42z*l01$q6<APA;ASSUGZ;5)(jqFU@^r8ON{jt(fKS>DaP#-3BD*SW=LlPP_1fW`x<P<NCZ=!mJjimSpVqZZCakZO=n0CP^44uJg8xZsdA>K3(R-svT+Xe9|ISS9~+XN9R=DXc=j(pB;OnGHZ=366so@FE$a7K!vg02`b|rXZ%jNGcCEOcjo;4&AgIJ<GTx0Y@jgf?$HVtQq5PQ+f=2`Uzr!7;3(UiE!W65t~z!Skj3vWjz756vF<>#Rbfqz0Rlm@og(SY2w)y{d+X<ewTEGDfy1{b1*+7a{cZ<qCD%8#>;%;Y{L&n!W@_!hT*}BLeAQ)fO~MlW3Zc_`(jSzj{JoB!gH%E(VKSbd;$)yOm48N^`JK4R*mHG?1EP^;!?k1p@`c^FOe#eLY*t%yhB`m+>4J!H^oJ{Og9+AKj|21Ie-du__Zl1T6xn!psGLorL^HnvI^&uE6ESJfI3HypU$>Q$N-Dj@<d56G_8f1d8}|&=|xC$P>=%nKN;oqyIj`B2-=bUyYsAuMll;!XeR}t$OdS!A*r;C?(R2KL6Pc13$ENw`64dTfmZ3JBCDMSh$#F38z(=xkF{E?VDHm$0I^}yZ-dwhC8N8?J3}Z(XC@@92)2Dazgc+?CE@JMv!)oqhe3wv;jmH+$FojAktz^Vc-F#aWEl~^38Imzq6PCD&vM9NVb8yU{uf>h`=VZ%1IoWBR>}Vpi7EFOgVhnJ5D4i?ILWy*FN~ZFYR^*4Y>clxRQUVcCl@aj8un4OH*P=`_kD<Exbxk{gV&}PAC@%Nel*oH=_=zdM%&;aQrQS?xbUTbd^Dh-7!pQrtR)Qlt^=wC)81<0=m2vx!i|$&g>W7I8R@!Id|D-|O*%ZWHW$Z^ruzfcCTu*)=!wQW<kSSV<@+6}f9#eAi8?Z}7@RMDEzFhaGA{~{*M;|eB<~O1YQ!Hi^B6P8xP;O37-|?1bO7bMmy|n_fF*GL1rRJhgo_Re<{jlQHBK8N{&aoo^pTD$A8;h276-`qMws61aEE6aU_SX)rY8q4tafF9X-!PMN;|*XX43@re}y%SKAy@?#P95Go?=5LefF(Y5`=q-I7iDls}BrxI+kGqN&8ovrAHFt^$v+1EICT4c9@^3`CF4be}^oMj=+k5F91p{E#@mo$2p<8Vj9!ib2x_*h+JjpAN8oac5@xi9JB4PL+<Z5J!H?~)##Myz6zf@2cC6MU!=e?^v$3Yl9sp45V1%->|vm<6!5nZK^?|+!jIS22(Z*?Sa{_Ry)!3HOoc${cIZjIr4u*_EVzp@X!SLKdbZ9CQPQwWSF{JW7l|Vcv~R?{jQiuspm1*HouFM}Wl~?}g#jiX?p-)b8Cr028XYOQF+?D7_2^f3d@wLW#m0wC-5CzjC}FRZ+rO|t+r?n@Qz1=cy+bP`(v8tK@M$1G&BYE(BHvtVL0?-4=|F7tLqthYPkxl-5a7R?NE|{Cth#&+Oi(jzaadeOp5T^PnDPV;XvNuIAX`*lVBeI+9}!rUnU(_mT|1Wu^&tK&ri`>fHoY=e6-8BCaew8t(A%VP%f^-acvX-GDjGl>#WE`A%9zQU2@vYfUr?~fdAptVg86Evk1N+sNAE*%R`=N$3K^I11o6^2mCywVnZB)Z;pe4`qL+SunU(6EktQeyy|+#9ZJ-yR$xD8&<zHLo{})cp(IGt5uQ{L`ppdjTb(hTKL<=Hmn|U;-B^~!Z)opLBr9z}GT@9`1Sl}k~^u<J^RJ0crJ_0?+UBpEZ@B}}B!o>m6=cHR^=LH8xp{9a=zppCRoM2V;?V|c|6Z{VCBWFm&C#ea#5b9SrVYYrxn%&-`68wRi1Ciyjb)3V4dIqz#Bo}u^d@x(i%})G2u4bOij{MFU&!h|^wBusUkLzxP)#KAK4l9vNZqCo!=jPE=o-)g(m(tZz7+xyX7m@lns-Z5<(NDko2+d$UCkF%F-Mhd*eB97j|B9%KQ4>g{mD!s%J?rZyRP{&j4%kEw1;fEBRR%Rf(F~SwxXz=q(7qa@;R)+LkKuN6LS=8Du~}1Xl7xN;O&yvOJq=mAe60})p?s}jQDK#S)nld`HFr7GzeBjY{g8E}(v6psqfU!2T4Q+;TlEi*$yOH}?%Ls-5^m2~L^T~mxKV6$w+n;X`NfM5t>Hpnnc%sCQm%0JZi)1wQ9XR5NpIu)u2@0Qa5GzfhyrQiwV50_l);2m*y#z#-jroU|CyT0Zi<FY(2n-su#7+B=(`TQ&T2`WcCN*SFZZ7|F1_mE05bJE9&kwhQ|r)5n1iT;acW9&z+>Dr)xkNsVYT6*l6LlPovYC46F4eGsBke{@(qfcMe(I<<}V|G6jHO1DWAjLSJyNkbc5KlS~z-3*)%fULI*l%LG!^4WY~COOFsfD&bKR=nF|uAck}EB#x_);>N6azABwPTjAAtd5#mBkM~X9Gjh~vJ<1Eh~5OVADngpwS>V-K&`$Q17WN0(7S%M*H;B4~F;@LYfE){xj54A~at9GrR;jhWzi=hAv)3ujX<5)`*D3Zu;U;mTxpE4;<u~|`~CEqM(E;AJ&67pF(8P0sG<Uw1dw%`>CA#MyLN-(iDY2fkzoz|R$jU%$1AG+PonF2Vmxvf`^5Xs9jY#`>Ac?t<eUwh7pG!JBpSny3E49OQsAq+4&Cwc2&ZAqz0PWZb8|M$3Y9TEP#NY&_5O|Nvw(n@*^REhGVU0U_X>)yZ_yLN8u*#Ec(sQ^>!*g<g0q-LHfqM-rXX<Up0wxebMfoHJ^F3Ck-z;X(8V+VgZ>pF)ky55TPp~bSEo-ig>$wZvAQ<y@4(qnydLANuS?~i?@OdlmYp9qXW&SVa3Ip$R!+LHTTZ5p$W*o1JBFidM10_|q5DOfcmPk3U@{dR!q3%xGH;g~~g1OX4MuI2x35h((k?{wU&at_5DI&B@L^9F(GDMgn1fa8xUALP*DaJ_lTm&YR!A*g#*Jv_U8yR({a0=>!`v&N))ecZ~E*oeu=EyX&%Y*FC2NVSEZyd=s@R(FcgVLbQGOLH=acrG$tm$tr!L1K<5kDk9M*(EjHIlL@at_kh^;bQm1D&`U8;p#Gj6N5*YR*5PG(T!m&`PZ6_0U20cw4bHrLNJZ>%bqa|I(xh6vIuOoiA}79fd8f>M&-qTUcJS_q48X4%VN1TF={a$5$HDR`@It#-&-@Ej9g<<B}sKP(~ZAF6UahjkDZrjubO7wMqW9m_GVTA%6MnTZ_#koJ{@<grM<u_=pOHHR@QG;?2a;_fDMcrWLnvK3eUhMR>bK!T1Yub)6`HIIBBDV47g71T3@eT)wIkr+AHm8i5i_8#ln~oHeVmeUZvqSc2AAHVyl3~UE~80dsQ45Fqv6V)(^RGB&z3yUSY2S>bt=e0vx^J!`1aF`}|h$`0olfLPnscoT}?J^I29=OT9)8L!MGmyR3%4I-6l?9)HP|0CpGmp#l5I=Kl~(ltx(Q$9oS0aluBx7jgK??w?b=NEcXbW7t{DsTmYq^UC{qh>?<9%eXd+L4m-z>mr0^+Hs9N?4+4#>i#nbgC9yE%+buceoIHfEw&?K!J`f9d{bJ6aV`8`2#@uTa<k}8$5eE{kPjw%5@5yqG$54!H`M^`7u0F`v<H247})<o76!o*FrOxes!P;{zFCOU)o%HtP(no?e(zK=&Z~j&Tb<4CIe#KD$E~$CT|S6;b{$f|(2~r})xR@-U#ZTIMm2(GaTnI&@-r~IoRHB1l2Cd^q9^VEjmw$<$?(ycM!;SSjB1f5V+l|!Xcn)aRB8hxV}{lBnJVkW>hsjc=#F5wfPtP&A3dZHSdq%{oIjkKQWjw~+7>^5kP$oU5;&@_G8+4)0BQx@HHGxhfUYz!dbZ3?8XNPTAq`2H>xpK-wn8}7ZyWXyuS|V>NF%~|1US>UeteW1ZEX6{_PPY$_?Cx2uk2*%pIC||JTGWW<7WNoiW+PJVpkJ*$I)_C4!#!(>ThsPHy7QGe4S*=YK!qO$mKP+$m2b-QM`Xf*uv~(ABDlq42+(4UMOUaP(34&q?476^}Lb1Hk`1l*~S?X>nsZP5t&Vl?!Z%HOm23aAg((juv_BjLP<2&O>&ECvNK2nCAV7V2jYRr9bDB#vM4w^g0`9#uMs*tuZo$|FklGh4j&lFw9~v^FecVm?K3<RH--j6P%+9al(NL|q*9#X%?pUhZuL-G(I8_#r~Tht3NYLyzz?(C9Vu75dZ-GS9$itBu;mSz5Qd;_d{xh^-1u7!VOAX3DTLej#E{AaMlrCxBVpnQgAZGENG65a6W<5J7*+u|mZ!Mz;qRSdHSwjO<{N}*0+sW}YMR_gH0M_0&|f*OpY#@rl39LqejQgN`v#e}GH8R|5SCfzURWT_LaI=}iPP$~hY&ax?t?tC83tmj$jkQ<h!7U9yp74d{sU}l+|gnHPdyi_7V99^x$z*{THvGH?16eaf+@jBCt<rlcx4Pybr**!cJYK_zD{<?GdwA_;F^K?VD+OxjMh=9`cCA)?ypW(2;{jT&nrYnJpn~{(v;5R#(K2BuFvu#tjm(5m`xmK(GexE-=-QmTGD`t0)L?9$4p7<P=)29GSSw!iKds*-^;g^>$Ikd1PptZCw2OSPd=3kym%oaJ@>1`X;5k}!hk>;F}hqnI}8Q@@DZ~l>dVj&50*?1a}t@a$W@lVqTDTtt73jNbcMzvr0z4r*5x`b<yRk(dmv4ax=tBbm(mZ!W(N2{SR}mQKu*&=AeAm4(O-wgsGj$<WFZT}7v>QKBwp{!&)DbiLyzeTNQU*#y$_x8kM>xd35!6!lNyVr3TWk0B-MkKXh?Ta$4L@Q=_;+Fu~M|Mf;i!8as_?Sc~Q$sp^7Vn+CNKD!2+dWvk%vH*`A8jF;TQ|raTpc0bAPmOkP537chGzn@XF>Eu$_@9XI5d!#`?>6tI*>l3Q)H#<$2PLddIGt8bDJQBVeg5zdQ2;MeWJ3_Y6ugpFR$G)&i$d4561c5QLoBxwt|A3|iDFc8g@A17*cbf!_^cO1;SJ7Zo~qB=84N#DXTQPByC-cd&&=_AT&$_)w3zcuDNqq6t4oHZA~ajKH;oFe)I*x<Uzqr0a2bxXb7B3VlCbDI$DPRq(~p^u_%fO!5&%DlVRYN2U7aSZ-87E=(~{AhBCiS$hBnck_7nd@qc{Y8NzTgRL?#Pj|!+alhB*w2%vzHjbMed+Qyr{Fl_M}x{Z22Zt)Z)=(+pmjWyt@X0<6Z#g@4IxARIG{c3Y%Vb96p&J<<;t7|r_oHE>B#;E$+8W@wJ&?e1#~-%w}lDIBJZwU*t}+^hG`@#oG;etYoC=4^mnO8XV}C4Jt`DlJr-GMI!Tq2)yX5@ubtkmSF(t%ezYbyWc(KQ(@K-s>`9d17%J*75p^U&Uu*^&1mJ4+PSiVb&y)88WYpCymVOBC^wK)Lq{fP)?)ut;+EXahAPhY;=m@ciO*gWLv~F~LFhTrRwJ1HINo#Kj1kly^77!GBYTVQ;a?@G}a==7sZX#w?eGY%H;bODtFwvV2D!U=u9GCG6UR$@_{T7Pv6-xx0|LtKNkSVKgedSx^3|NmN8Id|<g8Y9@#t#L%X|%;k4wf6PKAITgx;bF_aeNNNTV+YLXByJ;bQVivb?!LMH@*2a(Yi1@kQ;s;(qZMmUE=zA66-EiU&CzAbZ>$s0t<f4(+moC5prFhhmNCWqho_J7>RtSkjU16HT~X`fW+0E^5Pq2;y{q5DLvCmq{4)G0G0oFoc8nfrn$Fz!u%mh0!4{*RaLR46ECWCVo9*7vGP({<z1eegR6+@rgkfYMzh3-HNUV}E28AP1G~kV?C7Y`B3tHhP%xd9Q=X?Np10m6V0*ThrYv8*4L?b%E}<;nZl4f!;~PsRedfvdo)`#>j|r#BjKxbcQNV!AgG4XgVRd<#K&+2tRvY>a%+(C{7AR?QlOEovdofT)cNTLPEW5uO<pePe(<EDK?`J9MJh^i=i@w&D%(P_f)U<-%4^1@5oQj@!hg5Xsz)ryFw@Jbb-?aYfX(p4h8}Y$RXWL`t>dFKm>oeC7dByOyKKgxlSr!kFKJyG2v#iN|nLKmM(atn6PFWK>=js4hljoLXFk=X$iST^NyAiAH0bQ0}^g$hnTwx6sH=^Ed5^R;HPWMXPuO6~ZT!FFj^CDNR<ghdJ+38Y9o_z<LXu@kNh?9JPf?GrDj4g&LXCl1{QFboIl+h*-fSC(hZ0n}Pz#Bb&9Gw|Jrd`Rlu^6W%fK+*LA}=~AlRZUHVzej@%RG(@<Fo-57SK~>qLczsid56I;mc@?`E=2zX&`ika?yH+Qp}&)l7Y~iIWp*M<$0sSSpW|c;Xzkv5G%MyY1xYEY$hH&Qxu7dL(d8u!gD>+oD_>Ro&L_rZM$JIK6-Sd{^+@jRjOmP0kMu2+mj8RO56J42X7xazKR_@<B2x<CIlMomxZ7dasQjP4E0#SLT>^4iIOD`T+A3K_!TMXey&ka?~RB)Q&u2?OcA3CMjS5uR{nG^Pl{tIFIb`6PH{9_OF!O??Di)bKTI72-Qp#4oy<ruTuhpo7gleHdj%`KmiF-tEqH5z>>7aA=Wwt^_OlQ4yplV_O`O&H_D~}3944I*I<p`1_hxy(ZD<?(S_XjVblm-kUYQ{P^J%>r`v}@{0Y+B&o&8ngqN!Tg$l~N4BG&iUhQASEQRIQfVE$kZ;{Fco<rcW!VQJ__R7N_js*52Y@O1Ybz&j_TXtm#+MYq9$ssn3rD!J7Gdbx_4(sM~ZaU3Evz81eLg+~l_AXnO!(-SnIs_|cc&?H=9@gu7&OeuS^q_6^tO#Fw=ktJa&y+4FXo}4zJUTRJO#ezb~Cskf|Pq?-(5DG!XngXQYLO+aZa%TW|NKe6_MC&%u{bL0ZR>^rkj1o2PXy?5Rnu%_lLTYhdLtf39KrMm|RSe^+GHeF@^j+5)hOEYHxN+of=FCPZczI0`6tl1F(&8J++H50-7xN8gxjgg&JEXMx6kAxjrH%SPldidUFI7;DzkS+z*33VlCatJJkmK8%)B3&HieKPjIldHv336nL;uF#x9=gLe-?WO!Kq=h|{7@wd!JS)R_(7?EPIg<(`3cM=t+eabtv{(&VaPw@AL>SvQSpq8pqwv+s|WAPP3t5_ojKjxL(8e<7)%Pe3?o<RQEv5Fg1j&+q9Y=Gx(XCcj^fI>_6cuYp{L-mY8k@q^CaVgBHAKJnl!VcTpzKO=D)$SVqJqc9DHV>40fOUhPU~7iB_~J>0?(jOPa}|&ygln95ZjndhRff<j>uPH4PBQ{2i7HS}vxp&C^4I;cBh|$^wK;z;MHz;3%FV*~AsQMB~EMOuFrq64hx`qSG^GiXMNor~|*^FQXZF%nt?s_*=A0d;GF>FGP%I7kl+hA(5LJB!uGYb7WVVmFrz{;*7wXhtYsPi&UlZf73LNtET=$-L{He_*BOE!)9h@GYphr5*rxB7SXWWtopvL6W8yQ7b=vf1^tOeF9Xc30eYjr8#FL))B%8@frNp9fk^G4;;8x)|KqR>HS(iV3a-wt+`V<?>{7~<Qc5Y2l##|TPZ+4Hf&;PvumPt5u=)N&8lESPpwutHP#pp=d;*`kh6F?MvH@6#EDRSq=`Qe5j#HMXitHhP^UENRbPu(_R0N<6>#;c`LVea3B}nMY9T3r#4+nIs?|rJ&+FYzfJ<77#q~$_YE;`LR8_2TBjo4hU&P7%(lxav^nTXv83iBp9rECK^>J2xye>NB@jKf8i3n%?jN>x{blN|`^Y+N-{HbM#(k7h!r?Li09!T5N#5Ca#Bk>$vXvGx0?hp~NzrbR8?kY#!hPJF$^S5efBrRrSd#lzsC?&@u+%<rV8^1%NN%s{GCXEqw-9?+(fmk#d(3JBxCIY`Ig;Vd8v$XTd|kK^Y@Z2OTEquyk0l?z6J49Y+<l%bpdHr=<-@4OgMop)^RHtn><!6@cwqlNG8q9Z0GA&MzDxrx#b{lrat%IE!SyYBY{yWfcgOvT|%yX~`rkzJxNBFVIwaoS2CSth}FR3msJylq6YD%cMjd%9z6Y+;0JVr{?;ZCBh)U!RK~qxQdJcD_$zT-LT5t-M-$Y5Uh4M%(ND^nFkIpW7~9zcF<{L8~+PP!|<KvpZ{aRrRo~a`&w21-4C8%ED3MFpJ_;I96_OmW2a(sBj<)M_M>pkzQRvPKTR%qR%YBY(HOQOL=8wh@DngjlDV*l2urXYv<5*61uml@g<2EQJ8(q_Q%0-Xb)Gy-Gj}VTf(Z(5deyzdjQmePS;{QmR&kfXGxS|YF%AA%brF2QVOO9Xi1F1V16-}hMWH^3OZ!bz|e4KZoSR@DiXMJ8GE@l>_l(>tw`{qD&^LtKBZR|d2)#tQIs!}5V^qU-3SfaG_>JX(WF1y{~|X|?>DtyE+oWpAP}UGc1VlN<@IWo&rg9gor8zE2$l%Fk&E@W*rN2qmMX02f{_hXH}?AeM!Qau81&@|Qe4_M!GD*?avg~T0Z>M>H+S}uddUb8B=lampj5@Qn6RoeeAW1Xij@WB8txRo8-<5VVI4;eC0wVj^QZ7ozpa|G$C3wp2&48?UDwZDYj3l4J0mlfqJ&HEqx^dQ+n^?kNQVB^XOHb|EiMx#6sh&yWHM=0F$1%*S;j%v4kne8$q0ZY7Bb82avQy$x_<o(-L6B2y}qN}br?mjaYz%z$O8x>64>nR1X|GH@z5k63p(CIp3Qq9wFA_qj?P9`$0wmoX!B?~^Hc21>wbz8r|aGAoCNzFvMT*n<@SHu$-TTU4YbxLpMIP`xY)mjTM<D2`GWP^y7}WxHGhIFUE6^BbGRXMVdJ9d-ouET)}L%_|8g#QdRE__?p%KwvTORN=MYLv`cX|+Y#*h4Zr1nJOuWzyO8UCt?)02QacMh5e!2H@nqOTXZ8cps$}>L7HP{-f!JH5X@7!vEm9tPeMc6c;%eaFQzQt9l4~+&5$~Bm$!KhN)<e;v)C!<QWIY+NX3U>VtsTMd68=ju<#I?n5$_0S#F?@dYokrKxf@I2o{AXSL^R)-EKG(Rx=loEb=q}wF&8ueYuX|+!g=FvMwp#>+*0*^HA}kKZI2NQF$^aNC61*fN-yOu4OI~cQ+?IFK=}g&$?|PfXUnRiU8O?;}dXbd#rwQsq7`FAcwHsHP4z87i>_$de$PE)Rn#!U8MOOA)uA6t{(Dthrgx#Y4ce9SXTyMIuaYJs|+3BZnae6@!8aT*i?$S|v3HcmPFF|fsqsDl*u3p3n>#fgsS7!;xHn#4F-&<1d$Sty4?&uxyBfp({-Gdu#Ptq>qXO<i*w)bfIgb{r36Gj)kp>MyoQ+^snQ3IQZNUATvztIL@_l)AXtZi@;UK~4#2JP0qP#G)Zecd25VL3X(6Qi@cpSX1EPI(Qtm(}0C#x8XsP=?ps=G4X*f%=z`6o_^>4FMuE`gyDnMT!!;w?on6H$6xG%JN&irW<jEuzz2|UH6+nUwzE16Ycb<6app`niIQrtqIiufgx;yT(A)fAPRmEG|>`3c#r@?VFS@5RlJC@ZkM9Z<J+E;0)LYDDe70&c9VW2O%y+2I8EBT+fuqimzO6CC(?5CmZz1r`8$HEt+S)u1h=K>O`h~HVvPOnJ3x>|$~bLxqrKlvUt4M0YDn~<Hn{ILY!ZBZ6up+5-55XDXsAH-#<Zy>w%-SWCKMG<#aCEVsF%+-BlDS2E|tr`Kp>e72_{2EW@I{$1@yrZ0D?56hl2Y0xP>Ni<F-zyWNEWUQ^^dM8Bm6R3v;k8>`6(6b(UhBiwmVT5|ZnzRMic2wLt;%PyiSZk&Yx1kw_${Nsw`Uijk!Z3TERogcitc;RlhoOZ`Rian)W$wZ;LL<Byzyt2|_C*pY$$c6YbQe8^L3z8JHQVoxYw4tbUJH&v7OCw~H#UFhBbVD!G0LLHQeCEyMCc?uJWp|CN+M>KpK_g!#L6oc=@(;c+zsjh<^$5pS4D4MttujLpHtu$U~%tl`FxtJL+szEH5Q;C7ciSSc3{){i};Z8vFHh6jH4qDqd*D0&X^C`d)<&v1;=-7M5wz-RzOXzObUV58sRf8XCEeLCGY3>YW#!$*WLl)KQ2AHY5E`MubZpB$3;Y?2MOAPP&QwM?^PQ1AqJY*I<Eho@qE&2H*F{jpHw5z{E`GpI-nVNxml)6=6H40@$8a-*%950*Sfv7(UAP0C0BGd?5t0<?(#BN+D)3s7dLrFIvhbsSpEqp<fW>$kA@r{|Urx?7z;IV!V-lH#SJKp!gFO|fLeKG5#wU+ZGriv1jo--%0P7Do46$Owkg|R)5!d_M%t{hG;<G4mK7`0zOg5Z#Vqkloy55@_iafB#jO@aja_jOP`gmm@cvx&jhBi3&Z6}5R8(Xh1>BVQ*Z@;mk5MVr+s>y0?fn!f}085#2MpzQmgheE0G3Q*%BW-b`Ggu#M1gD%p(aMcR`aeBm;jRzn(-SQnVMA)XE4gTh(M2B5J0=+sPg2%S5_X^T_8dJo@>1Tw6>mWasgw%fzfGbeT=xr(4iq2u-g&JE&Q;;Cnf5{(hCMO1rDT4B?eZ`!4g9+}Lti1#a#oi$Wx>3$-Fn|lPlaoicmd`aC?^fA^2H~tH;~9;sdHwaI&jJ&0an}_(;n>+AvC|EV6rs-=-B&4eGZT;uzt##3%5X@62=>&i1Mt;}F!u-mKhHVU6MH#$h~EBPQ|lp!Lx3|hA4VbouS=s%+%J6E1kGsZn9kSO(*dr;*dTS|!{YT8ha<0uIiUs}dTlAa4_B+l(d*~2#p#f2W!Cif1k>*pZ)ReTx32@)ewGp~0yNP0Dlr~=-dQarseOh*Of~Acs&!>5iWYvvyM4v(V$4N3^kM|pUoW|s;ROsZV6pvZ2LvuT)TM0e`L)~NZqd%Xfmjb@X1m_9xNNfe3Qqlj)fH(YX%M4np*R}=YXJZs;+*?RMwhSl^Dsj?H1VcNoTbu9T?V--U-TYGwp`)fJr4RJc4>bOOb5s{yf1o4ycBW#--i95fdw(-10H-3MiYt=izQiM6c}u0)hCBZrWBsyDUSA1#y;`PT8l&%qnTHz{}X!rJhx8PMrhiI^>~$SjW4Aqr{Y%z2poB21FeC7swS4~og42j(V0l6a~P?VHo&mhQi_S!Sq*`Bv->b>wcRS278+P6fj`n+;L&m0=7f5<vO_QOZaQ3@0JK+Jz2%O121e3pGzu^qIW1r<J+U%^zZecu=1G3Go!IBr!-KlHL0|x>XR|+I($>$Sof5C@>6+t!Oj(RBi??ox)Mk?@Hm2Vs+>cGwPeC)g>fWnhN+jH7KXp9<l|N9R67B87H>IG4j#HG8?73xT=RV2)@{<M&7bnx%6N(1L?FR@~M}O9sPMdy4Kn}G~y)?q(Zvrvy6&kmXjFck^=740dc%PGuOauC!6#>k*P*oc=qg{T9rrcI~J)2dNk=Lq&hz4c0=v(0<xN=~iJ1&2yhas0Ou~6W*iYU(|0u)C_XFm`C1v}aNw##kaXRO@?AV#5i7x&VZ03thL`atIew*bt}7Ed^K_8U*IeevTTD#0*dA&$ylZOM%YVbY_T(%@QI_rI&c2H5tHr=VP2`Q*99V@idK&ri6xZYypsv9<sIbevp+3-IM!kR(zGfXu!T;a!{Xb>?sAsq)G=ahev3;@XzJfd*l?-D7I-=6z4qVGEFUyTMt&SDptEQLrq;2uI3Pl%7FuJuiA@Koix{gXCpzc6VElum9)o`DyS#7r{fxz|v50{xm|e7bXZ6k;lO4^5QeLTmyrGo{`<W)H|5#D*-9g=x7Y&8%5V69%4d3FV*#(-LCBy4fKD0$m^TU@i~Quecd9LWEYfwYG->u^(2spyJosGbk!4rD0IxjGd2hmL0<yYMz+RnltVuqlJ{m?CGd#Ko-*L-JM;H>R5LM?4Q}NyVzwS(!PG8cOR`7wqUS^zvH2Lt;Oy;xcsM<c{<KzSu4d5r=*5i|TxXtOmiA!~;4Ar)1u=4spGsw}{rTp)qmm1F*7<0`u%~rhj65>I9Sqj2SQAXJL<&t8H65#N3k6gKF#Q-OrWq$I7OnVU1sa>9X0nN=4uvG6A*KBjC6Tg_&hPNw#nmo_7A*vrcVkz)CP{5HcyxYse$+Tbt3V5<>$=&6^4OgK9EAficSxDg0@*3Z7)gQ|$D$?U@kQuKuv2;x^K4i}!MAb*OW5ZNP5qvy7Tu}gD9G?Z`}jH|%vO6-kgy*T8_Itqr+_*wH-EUg(Jd@D*rM02yo@E?-siY5$~71z292a*V_J%zps2_zq-lmj_p_H$XJmU;CaL+kP{x>(BpDpwQH~U%l0PjJ1mLNZSTqSO={<rKuf*Q^rapSSi3No|VGWz2r$YPnF96_bTk&HNjlp~1+0n`N{L%&}NuLkB9MfUAu}F`O?5XQ{o>!mBi}WeD8O4CU7wET9&<OU|#$E9Nj#%gukD?l@4Owq4ZU!eEyvRmB>qA&)aql9*cRhupSn8Q<4m1EQ(k;F#a})N58*z+NA(5mkZkN%5O#9`?@o>H~oW=kZFxVdIU^ZX~q0cxBu^m4X+Ki}K`cC*(Ptvt~(TaPGbz$~HwbaCL1+`3M1T3j^%QUUF{apDvO7N-{M11Z`PU)&D;_yFCu1A{yw_K&l#ah?<_`NNOxevWef&5n5ni~^TO9@vtsca^%c$J@t9YKH@G+4GA0xel7K1lLuYYIFM?g7F2K@eRqT4apvKj22TCBfUl5sKE8O5pn@MK1}2ZLt~+0kE?V@-!BUV@QR!OF3djT!L34K-@gvysMg>*Y5b=XZ2EvaQo&?I6`nlHRBP|7_tShkzNW~-N)>5PBZuAFcy!NGc)@;{{#=a08J7#58p#Ai86qRFC#B#kO2{9U=CBJ>|@O?5oQ4E7J%><D$+U62RCTLjV))eQnDDa$WI)bmNd&8sqDDt<KE=RMSbWTCu93l*Sr>58{KQ=?J38S3=m-%H1(pss$8}UoZ@ES|63SAx?{7UAWPpP5Gu_5P%F-2s@GH5_HD-*A}D2=yg*8H=*rx|X_fNh0wmFmWV<j;Jr;h6a}(*38%E9*j{xq8R3|1KPUIZ)Jb`&+Ps>mSU#beD+}(TFqo^!)QtTy(6!9>32a=tJll~{H^dWU8N+<C-y9iBN@NIS9<tnQ0HXdoP9dculTFQL<4Y7@P6=l{?%AY7vxBFa~?WZltb#{d7iiZ?fJcr!;W_;7|LD%esg2A@eIK?W|??LibM#{#=4<3r?oUV%KsHJbzJ#*5z=kjxI#te|kcKDz~**b}mc+B4U^urs0!#rFlRb35bRCu%o2E1E!^-nnwP`w)1Muz?=^IFlDw%PO#`xD=NO`@jylZ}l5Q2cvb2>p~hEk(51G=>H09PLSHmQv4W6x-9)5~e1>`%!=O`JrI}dElWQaws850pM>=1*|O-Iph`((uW@)p!x%kBaBLSh_N3(SIGM_VizP6vv_8m)s@*EUUnInepw~-Ft2J}#h1ipLr;f}2N^&cMoX)I4v$@gB$OdM_{^fWWhX}k>qa{$4|4>SKMzCeu@nveX*g-FHi>RYu$;wOt2*4MV3(f${c%&ywb1It8JpxLg9t=9s!|h{XU&b^1gp2He#~~Y>i~3e5J_V0U)h+9PIHMA8rPF7`_3{t*vGuKHa0F9>`ta(nCy*c?C-jwXZQH&EsC?O30WK!(+b4GudLPQ6DUj8Cs7N}37F}1(MU7CwSt&jrVVy#8hnXKAdZ`V#ENmix>1H`v)Z!k<KO{}!XFPd(pxbZc`PrDa7J4rvRvNRePba5Ot`3g@^V5Puckz~bK|Ii*G>4<ph<AzoS3MB;mzbj$?U+}xtsr&C+JwTJQk}e7JPlh;mxrfA(*M-&^FS)?p5(h{L8dKFWNL2I?V2uo&Dk<CW-|DbZcBEjaIOc%a6jnEydSAG2>EB(LQbkZ+@Ik0{$U^AHk?!$a5$(<3(q6;Su0svY~yBD&;7onVd(&qDesZv~3c74tSTh$xaNCODV0#AL;#Fjw>;n-XX)j>c0})v$~pK3!r-ZXTn?zXO`M=AB_Z4eI#4|pttGiP;wH_BQbFXb-E*C=R(le<Fu;nnRjg0nan@km(X{e{OGEhQ<q{|Yir^Mu{B5ukU>Rw1tZe>F5&}SpLy$y^eT6!%ib60cY8)7BxA8HT*b02U3e*jX|Aiq8FPFt_Xt)8x2@f((w+^{tB0(*{mMBbL(hpcYmk{yJy3F<QZjz2ds<j<sD{9zn~U3DA_!BK)9KWlfe8MUbU;Qvv)$|H$VDoW?Bud(JVEFdY$?c*D=zA`vayBM{`A#P`yXYCt_rh7=PFi|`Lw8cw&+fUwrKsi5Ciy-QkDi9gnItD-m4s(FX!Os-LwJ_EeP@Pq)prNnDqsy6>id<`%L0aUI`wJuRIW2?Pb?madW#jJtpah6D?bG6VHwBrqME~sJ@XtTuD)7`t$xWZ>DTo6j`<?qF3R@Ay_+#UcblT19kKaOZ<Hhvf-_c2^%=W{^_%$4BWBVvX2{Rv@hqES7J2A@zJlj_V6d;N*H)XV!oCt?`_Zgx_x`XE}LG&z!94um#csX0W{A*>!`6$4mv9wHz4A*h_LE&5gM=!*boR4fqp0$P}`wvxeJ>KoKn4k?@U!D&y5Tgl@Ry1RSyid&BjdF-UKJ0-4~5@poEk9HV7N?PLYFG%jmDZM~7h^3FsI0bGsAWZi^CaUPxunrdQv}Y0UJhOS2(P8(+M908lc73%LUR`kD#6oiQP%C`tTR0P_X~eMb%tDh@?Ze+lAZ%=FhGZet5i)t+Qmcxkh<*-N}fS&SMuabaup{fn!G-tl>o2RziBbT<<g!gr|O9GyJwwWNAMfo>3x&y-|QD0QLzRS@V!$6CvUs|t2WenX5(&CfGSlx$e;42CQ+H`=RL*bv%T8L_9Ok+n4Fu^czknwZmp*qv5x3#`#b<_v?h4Sj;gWrS>%&29lLO>giRpw^Kb(qcr2nsrq$Ts4y<idH8%0UAXWtf0uEdyLPqub{TqYQ@{gPbGuL9_06gaOBws%=(DrCNas8HP`33qYXd6IclFv^@ml5JB8l1cB-iEC_DkzH#3{arXA!K-@Up?JDeYgKUz}9G<Q8`NVb;`pvRKkThDmSiq7HsNBEySNDWsx)9S`!wWlVGR<A2b2q17GdK(Y`NSa%S%NpfSdq-`ZI|ne%Ka&eYsWVcZfV7XUCD9%Xgqr<CvGb*)0_KSUIQXMlJS9`~pJ@N&iS#43cJy|qr^%Q(e<Ie_r0SM4UZx&1X2m;g0>@DQ@z`c}{$A1zL}t)y+}nS#nk~+rQD_htl?!pZKtSsxKXBFo`KmisEHFkOsM%g`T*$x7t){^(SrNIG#zbJ{4O*1KKDJlc22^Qjsy#MYp%f2Kicdorl5wwPc(OtliTo2&_PRAP=2Z)X*I+q{e9nFFj5bP}3iXaiG8ECoBn3W2G%^Q<JXVzddQkMK3@(noo(c~F1M&!z&yB{(djOdz=V2{xfx0|ow;l`_wA$X>cn2tS$`TO+nP4>xw$P@9FcV5cHjw@KaEQ|1WwelLMzm0P7$Apq35d2B!bGsA*6K7j)<6q;)9eqP2Op#XWjhHRLE8EzB8Uqrr$4IoS=Z!N<oqvOB!fRlflqzFmo5<NpefKEBS~SNYn7+0yBONzbmAXT^XA&yyGP{6tja*r%OY}Fs}k-e0>~4B(y_Get3ZTxl<GIMJLlIoh^9UVF6M*t1IgAQJPHUsQ#hyi)#e_Kq7y9_C{`z{pk%xO4zY-*B|A+eR;uV!-I6Mz8tJJIZKHgi^d7RK_ZR=;9=+OW$>d1aE>xw_VI2({*Mm@ABKs{YCb*5m;XUfWX29TbvoWqsndV43N$Q8|IVJS-9S1{ROxX70d-Woy#bCIu5Ew7?H*U;J+0v!frz{IHUa}O=I{rToFk)#RaF6o`qF179Xo%7gkp<|Pe7WN#GTnK4QBxC@Q75})P?FchZ8E&4A=X*IrC=5fM$2WGLFbMD1|%ZL>*$Jp1=9c4f2ZvBbG2+}mdUWX8tGa!f>ZsT*Z=hO;Kz(>^1^!<IY_HLi3KkLD#uSqmE_JHo$>Un5oACxUd$j|0%`jYpD59nW)(pvJ=_Y{O1CRp5M<-@rUMXd9fXiG$Vr^$-}?Xl2DCQ--;vmwWaw38WFswuY1S=%vvr~dL>?_TvScx*7Yc~!2r#0F_*?%ZHMJ*hg1yFj0tq*ua3^B5WKR`~N&H;1PR@&i3JHg}s3S`u#K$WOU9y7p12tsDti98hb&VLwn@n~0@@1`A!@r+Uin-(|GT>c>c^a4suw$DQhC$3qhFYJeNinGN^N!2{n9dFhMx7QMWN`fj?|Y4U2t!FH#uJ@899E$>HUPI}^O`-Y9XLEui&zSOu_4B$PRj!nng!*brOToui}+qT`V_$_*BB*laY_P1RePc3eiHSqj&=-#PLRJOIUyWqaqt78@6)*0x!M<!yuzp!0t?}afT2Yl)E#<7ESL*Jkiew!?WSKPZ!K0jfkg|*g`x}j)v?C%^b@a+8fARumUZdHIDhQH#y+?G`%1@V`tU?Y_%8#+hx0EFKl4m=pDY^Fl;@5jjxBV$7YZpwku6vbXt&t6kPx(dXE10uAA7k~s&_J)F9}vqop`|TF$wKSsB}TVj*B~_mFeOc%T+KX-J{Rh303tebob9@V!~qy6^fZbsD>JrGUbaaIC)|%!yB;7*5N+O)j>#&9EK;B|B65$A3gymp)$mcswoK-|F9Nb73SlGBdTGGC={RYeOf#LaMaiL-Tlo!@G4!`9+x3VLW-S7pjw?xuwK;*k*9CTiOruyj@qRci11gK9!I@69Z7R*@tYIb2N5-Ryt$}t-HX1>cw`(~d0f3!c|TzHVN^G33HlJxIsR*m(kp<v<q8bZPV!)860*U*%;vI%*{AN7#k1kyI#|@Ccrglvgiut1l1Yl_FaUM~W}AE<SQmw-$xBdKPOUybdmk6zb}ONndOc}kLj39F{1E_-HQ81Am3z&;*aUH-UNtNbVMc$a+&jvzm>JjcvuJ|5XM57r&b20k3m8m&YcBb^eJ?ozE&byYmtAX1dKI;o1hwaYChgeDY$;kF1^`1R1L7ktt0=(YER+iPzZ%%TNKeL;eaikRZThJ+9@X<fI!_4yy3;0+k{6Ce0L)zW)!17(-teDD&;t@7>(;_@b0#J-^rn_w0c~#^(qF`ardEWm*C~dnH=f`T?_x0$#B-d4IpNWUL3o854QH<N`-ENr5<^i74H$9%zltW1nLXYF1(q(6hrMjroC}I&dU888msf##JI)<86<BSHFnQ)Q^wv0Z_YE9Eq+&`+Ky2O@LL?$;e4Ys{o{1WP0r7$U0>Jd+2uTeDVUwQfo%-z5(+h5@K|Qj>Hs3#qSqEisc6{hO>{>Y)b^z2;vpoQAl`F`S`C3tIG>B6I%uO8|_%a2^ki!cJvD*zvw0x;}H+DJGk`Da(d;aig)cs{f5xt<08Q`MuDnJwF!#;_Gaa{tH@C(hW=mi^mV2BmHe|=52#v-K0lYMGJcT<U7O74piWGl4Fduz)ef)m$2%m#PxmXjVHBH>4?EhHY~a|@N=qlNWcc;=<&R?nQ#b=l<C`~C?C=uW|J_Dy8}5<`s*7mtUwU9>2KuvfgtT~1Mh0(*0Zu9TFjAH}RfLasDWb9*$E(YW4EjPWd56*-Rq;uz3;$b=wubsytVZb5V!p=*<youy3FSw{!=Pp8O|`Z+kJjL^Q(rQzy=1T4`^!HDxiKp>@~FJQzd!a+wzY0DWr#(S(Q7|}H%kcL<H6*fU%CV>F^`Y(_)C*=!72+5~RLt3k)@luOr77LCfSLvvPMG&NO2ltrMWu%dUsCBEPS%}o*7=z@M`ZIWA6`5wm+b%|7LaYH%NUmIyW4K*DSVOum%1nmfkn%np%x#GcgQ0rNPZUxn1tbXO8P>MP?B)f*w|J;=E~D&qhxjygKbTm!FE&G_kaS^aK(ikqopGr@iwvT!K~WUtzk$b8+IcD!kArm;wEn3Q*ZJ>P`XY$#XbcG>WB@6O8A0|d0W@M3l8mTU3FAL?FFUYy6ij^s@RGBoa|p^l75D$ZfNr=Nwy!jd*8Xx~9WY2hI#=s-s*tyrsGH03G3gd1(h;kZ8jz_Q)0uBy)nD>!HC+c^X(|@Ir@bdznTO_7gomNdg#mN!R_IjGZ5v=kbO$BO<*pRislcK#jJTs?ni>bT#aVcVC2mtU+T@a?6DjuqX?y#n0}+v5{62UnXlXO~kRI7+!K|09mQ|>Vo2tWnIGlSVzIHdYmt#*1)@$MQUZmG4I3*)4E?AWK>;J{+Y)TlP`L{-g(h1WqSs{HXdM+HFU>C?E(jei!wg;2B$y<Qs2ww%{2@1T}l)Z|S^%5G8-L_fVmDUtyuAM5Zu%DY%d~!&$2+*CzQ2`89G10pB`Ah}@3gS|?xknRLKDl*E!aEfkRb(*jXZsNf-XG#P{}iiclP-sai}<A02QGq=)W4n&>-Z8(Y{Wo)q7v|dStixg4441)E2@;Sl@5p=e{cAsTY4pxr(IsBM^`keVPCOH$pT0&Jdj!wlYMS@8io>v^)b9qz6ktemP>wgQXqi9g;H|AWSTI72-($qfe{9Q@ev@3^oi5t;13MeuK5gRpR0;W`L|qCEQ9kY`1<A0kb^Q0V-^f|Euv^FIE?3^40mIAGu(4kLPU_UF~2->U2sAqrcGS0*6vKSMNITlODm8$ezA9C%k9lnj>o3{;f4z_3_C^RqZa8_dX66wwCy@AWZ0iS&3_K)SO>QsnH3hSzxury0@0GYo1Y(=5w>%&LD!1tFh@1_Ae+Lic^HLOEm?Y2$IDno^7_!3=yq8hv%-)<$m+o-ZK?X=Rb$aY`Gp6MZM9G5dq|L)4YdZ^*Fg8KurqSq-t7oAzA>x@u(;1EFwWukfhbb&*AYO`f@VfLR4*5Ft^KSN`<xb>Hc71lpHV~H`CQe64AGGN2_f4B;{d)kw2AsY+^i$SbKwhR;j47pQALLrnY-}g6+L39er;n!l~?5=!qLzgnQ=)-!bMWW4Cqq_u+uNT^nH#;WQ+fO2mrY>jgeFYVd2+l!BJ7Mqi2^<SaU+DzZQC1_6S(3$zj<K6EycjHHUhd$ri94*4qZBXJPF&+{v_ZA{R#-zTOGq@r51YA~hEKzBf0huaBxg<~c!yL6Du++i<~ucboS<x#9lgFy}{g|G%}_>^V_&N)e%w92cNV=FHp-7tivl@?Jv1g98C_Fd5sdq=RHyXPwq1T$2&9ACK2Uzvt{ckURoUrq{Skscji|{9-0|XB;dLLpT<q$+3sXc<2XTINB$!m)GGw=)l-CYBaUVsQk<f-9);6Qg7GObS!rYyW|xguiwJ8#GLq2AlG;vLJjS+JO}oucTjzsEA9HvcN``Nh1d^(?~ITV4H(@Ee)FH?qy{G^Zz0bSOE3sMS@30R^`DBvj>fv~QIGbap-VGRC?R;kZ61Lf^j5coda1!^%k?Q^5&neKK?g15MJZYSm5%(lxp}(w)<Aq;y!i7*<_YQ<C3ihSA}1h@A?ii>s~-#U=E7@=D;UH%x2XuYw;VqHQgZAaa+GVFUq<Eqsqel|LXWdS7g?H2&jDl3Ur0R?9HNq(4BNmMHwNtFNKZ40jIe3aZ@?UbY_{j4+zO{7BV?*f4UM29)f&yyiZS@f1u>Y11$bBHCH+Y=#zk{bvYjG(Zx&^YQOSB@49O`y8%_y6HU4*`mREMbMqh22mhn<Bo4V_iemEAxnH+Of!n`GY^B9gUa6ox;%yn!<Hi_R2yDZ@<ky|Co(5%H@uZ;m_!CkBOlqWxTNgcguba>?>)?qd=R)|5c<Spg4%Z832u@FLLLGvG<2+}W*z-qBjWB3?<qy<5So@t2)*C9ltk3yf{jA%0C#ZNx=))w9I0o>dbtc$m}$0YjbI88qn4?0Q3=Cn3NT(ATz>?d_Xwmc-rAE*Xt{zeQrqsXBwqzCjs<}??GlF}dgXLZ16A;M9xtD%BH?9KpeQ4a?X@XW>o6>{Dol^43O5Cr4R$PrRuF`dp~+mF+{-0?I`BFECmgg5fBMblRft*%X!c%urhHpx^tPk4iEV$A0@-J2@}QXBDKPF~#FG~NQ3-y2NuywgQ3;6EFl%iz8?kSt|58YR+DElrbMB6jaih=;g;Vb0*Q>0#819&LaxpS9^F^3bv-Zt%*$(uoKCW+IR@0{Npn;+nFO8=JAC>e0HjM6J4`Cdf~-kUh>bgueyI>-^CzRD?z)-<LqC5yn}+LeO4CND<IOwS`^FOh~Ws1)?3e`yvoI5;d*?T36&=gU1_<D-MXI98z?UO53v4i4o-dm+)#-xcu{S;U-Uq^^5hD^C`Riy#tws74)vboM{VXA4*PC2=FJ&%LfIxNu>KNE3hD3lg&%OEuMwCl^zzd@F=q~V{KuHLxZ~R_@GwlbalH8$ns2YzUWhUw6Tw-U|;!)36ScJ8W&4kWJ~=l;9ynLG?SQX)ci)I-Ri{Nlxqn<&^}Q|(d#8&AH~ut7Af7Dj725hO>S@?k!6?;coYa+hx>7STXr-f!N!OO_eTlDy|{%>rN#N@p%{)is<CW+r71U4uokx*MjLeM*3m9iT?y@xXHdL)3%4ns1)lR`dy*YagHI!HbeQc&@wtnn{V!K!p1>mzG%KU`h<B6r`_K3|6ja$=+B}#6VB>mX*0fmb+}6-kIs0XYj_zl6+Y=+&FB|I5Zqw{yWOX*rk?IQzvN1s=dQhDS*68L{AV`~B-tO^yc~%kppuu=s<#|LHIdfewqoal4hge&#RMGGwJIq%+p^+yNZYe{FwrZw_soX4npniym4(H$vXD}Fyr@%wij-J4^yNGXhga4LqJKqYzq9+8s+IH>Uaia%RULBG#<y=+x`0wzWa$e|N<P%Z48EgPVp60U-`)}=rE=;7&3HSW{A_%5AC)vPOG{(R1g<e*GWvqbxg&Bhy1#}2LHqp8ts2TFj%CL=&oR%=}-Na0vw{WN`ca?syNYHXr7vFn6W(z33eM7+|zxTr61QYHXVnXP1V>6vOY~8+~$EtU`p}QS#5YKrA8%<E&WX60aToZCI$jHkyn$Wg!Z!zRMKYa>ZKvIRNWz?lcg&hD|eg14k5Pdi%Tcd}=yl^`}x~a5@=Mt5!qR0)0)QAWmNBO-bF`j~TL)NXZ=8l}=C<5)1Uls?Gg}aDdmR0qP6>`deR>tJX8dmieiUuNv_NEjh*R>ZbiC%hBYV77US+yq@tI-LXNoeyzJG95loT=^}Pcf=5xn<8(Ar{BB$V3da)Ms?lxBGtu%mN&Y6X^%34p?m66*sQ)`eyY3RUb%I9nZquBv<wEncPym_?P>3Sa?OyTo6qsJL;7Tx#A{U`aGV@;q>($?OP-*0kCKc@WSQ60fz%A9^s#e*SgbMn8!~{$$=Z9EuAu&@!Hkmlz3m_+0Z1#s;JFKfD1RP^c;7IB&^j>FLmWHE6r!<uw}?-X!Tg?@rGL8vgbJ*=j`}{5Oipm8M04i8icUEKLnsSFX>dzv){o{k8b>sRz!^8|MX_}opQDmwiu@*u5>k^@Q+Sa<MdO&?+Fj(h^igGXvIcufd<wnbq=7m8-8%zldx$d$v8s`VILM{HvWxXU_FQwrn`i#!en>=)rGz=hiB1L35q`q76|u{CJMH((uaKE1D&?g^u-3;V(F07a96GhR%b3XF@N;kFu<g?m8y_W-kpQF*Oe@DQaC&GEiGh^EHeMDnw(4ft=FI@OYBEU^KiNJ)e-0W`%!5VaPfD1T{kl)(TyO>d;W~FO1OTn6wP;OXC*8JH{r{vVKRiCbLt{P?9zXPqxTnGR|Sz{vC65kXr)yiDo3PGQBnIY-1@RUG6J1KCtJgeDnSm_+P5N{4ma;Y@ael)WxKgN5OiRV15zc0-58sg>Yi>}iDJNZA%S)AVkD5jOKcp~XmpQ4RH@ym;}hb(5nkE4Jk`ib0z+QJHSyK=;19ZZi-YKa0xq{|i$r(YkmRH0a;sX@*%gf*?HjO>Wb;0w^P;zx(j<BeZQ}0CirYnbi9oTItrqDLpMIj@ON~WnYXswoc$vgVfi9Rf^VI)ETKX3E%a=&m6twxn5gKRoN;}2P6nyYF$kW7%#Ydk7SdzDV?N29uVNsf?2<&p0pK>(SE|f`ZcrXa5-nP4xiU4|1Hbc{+#Rg91HCWYz=xqqIYm7;;*yIr)Z__~iMz%;*bdF^;)AJ&q&6EPG7S#<VD!TQuW+a~EMn=6VFZ&GdR?*q|j?Wu}`|?{)QbwBzFC~q!BGey<OPxy(h0N6>Ct;brLkU*|yq`K&ljjK_u4UQX1HYlqS(G$5ZdqUail}>PJlym-qe#ZfiAq}Wa$3ZO#3EVUuj|@6kkJ=AuQvtDv}%1w8%DJ6@^gx0vRyYABqjwo4ae_&Td72c#B||rBnF=ucfSyvN8XFfbzl{PM7o~zEV$Z<HMxaA`-x60fs7fD`j&?0PMbxvfqc6p(5W^N83K;x#6!<u_1cuQYgP^GY{01fd@b!ZI&lE|B{1*HJu}9Z#JhfA;}!XA<>mX^MSN{UB8eBJ@`?JhkZ9sZleAq@MRW;x#f@mSx$TsVwOK-k&s_<AQ%!rbbdoocAyR){*_8-M49use1f$7tOyym;c%_t_7;EMVLBxQEI0{+SfIutoWP8XoO1V>Msu_FAeMsE`eQnH7syCMnXk&rG;hB!;>NW73e74tJcIV(hkET1oX0a(q8>c`h>Cq(|(|K9BHFEA$#35`*$HPuj+Jl`_Q^x=@kN8a%8~NLr72%Or?X?QjJ2+7UPyc#lUR&8>e&U4E82cq=?uB%!f64Jsx`ISzai#fT-{-g5DeR>!y^t$wvR3v&-vLDsaVOgoCV+@x5fNkP0BRXW5RN>50C7o@Zl*b?N~_W^JalY`fgBpC>CyLh7f=Pfs)J6D28EZ4s12G)hq$pwRSu$^J=-~ioalg*4JTl(%v%yM^Y{kq5mm+X%8PJp@mVXpT=#qCu{G_GBw?ackcV9R;){GzA1KFCkph~q?g!mQOghk6mA%fJt8r{wfeJCd78F~N!uiW@um83ROs5ULUgj2a9|l>zU84ta?@qvfcG{wC{g%lP1TPzd!h7LP+nHc(^s9nP2?F#;L&(+?iv1r_reM<Qn2x<FZB}ynM_1OeqbbymODIL4iQovtVM`G_LcWUVSJe~n?#lQkh#t`?vd?6xEziy)G&xWlwc}}WNc5@GnWdLm3av*y9@ppvR=6d$hN2r>jSaMgi9DZ(azZJPw~66Vfper0Dusmcc-QdJznm^=uR<-`wG3*H*x(IEr<Sj+ywftX5>t<z2O!Q)H>y9vhWe=yqSN7MKgC$kQOKo-GejcNx<Hw3zsNBIh4VlYX0w?Ly%dT;cn%qkFLz_foLhE@WeO;YLo^-2Ne<Jvq(!w72}V+#$i)J@F)8f%dv<0myA2)3Rl9$H!S_0lux`sPH5ZQWQUGOUacxetPMrf`JlZ@6Xbrwap?2Jp9Hx+vvggG1NCF0czDhvlm%rE<u<aEs@MCg(Fa@sW;Q6ex^mGl$N>uJPg*`RDHVs=KE=|-vfnDBPAM)mMsS~%Rq8y~UWE8xMMvGbs5&rNkyv)VUi<-<Yc1cy4$<k%7!J;1areT8PLrdRh@aL|tMCD6q_3O4nB!l^Ni)%Q15LHaiFc7$__3(wR3#y?3R?38=I8iJ0VqQjA%MX%==`Hvtp)>ZNx;(^e2#(UxLXIm|I~x?+ZpYQ?O?@X14zi%=>d?KnuRH9+XImpIkAah-#&aX2YU8A@!7a;1O*s>0MAW_2lb)k@+<iL}M3GV7uT(Bxf$~Dx#Jl|wmnO))&wOFdp&UWihp9-Y{^7AFbh*`dH&m1kD}%nQAmR!eNZWiF960JS^h*)SAI+T;Hw)vML;cjFBqT~@s7($ia>S2mFn_$+EKIFr#?6m>E4SV0f-&<Gs15E67rAWH&4l&DoY7F8G#GdrAcqcyYTagcM}p$&B<XL=?rg{NP-z)+7gPzv^#h4F7b5U-_Ugz;gj*qsk$-Xq+yOyT3Y`7JA~!I*OUK+(m$a|LrXcmu5eY@;z}n9OCJ2%&0%p+90CiPV>{u*Y(V#m3pa41`zK5H1QGG49Dm;0L!Q?cS*#Jm6QkRVt@J^O1&|&8ro(+(}sN<z&nFud~HGK>z_W9uCm;Kb1LHcD&$9YtiKTk;o@oFQ#B{JvY{$yw3@=D#+_Qf#lV;5jMLz}uR9EDsUg^gR0z^0)nAgz9tG>E(Sz$-+MqKS57?OvZ9E*(hLggUjF{;q}7OXhc~={<3ouUKqv^C{kHOAt@7p;EOgeRmv}Uvfo^eWzF&9nm}IMLmDRR{xCb7&HoEOGhEpT4>!b0Lt5>BDq-HYg*tk0;3AU!M$Gf?oC#7j5SS0Gx5>uNT4{bCR#Io;Gt=|@;G~%VJcaC^Za4s0a-u)JZp_;FP!LYYKLs)PY_9Lhy9nhyUjT3X8$UF)fjud#4li#v19}_$_Pl7t6ycHl{DWN&FM2jzi;wFQJ;N;3eoQ+?{`dX`17=2G~(k8I<|EKqv-n*zQjah<q>UAnPWIMHH-p9KW*DglWY}*=wuOkc+9&Q9gVj&BnJ9s^Jf>d$*>_6%=;HvWYLjAIh`9A_;bO7pxs&WL@?^phS(%Bf{w<(<8I5bYRlB|(6ph=5Sn7_v>G)y?gaTJNtR+_<zu}TTpAkX$GJs-B^@%NjI&_?5ID|LFPzu2p)T$JUV$gJ{E&uu@c8JsbOQfnAT%xfQXY9h267rn@QxLou*7Cj0Y#?*Aj~gJkU1Ufi~9fu6B%#i`e{gq4(*Fv$q0gzQwXDK;@HuAui@QUQ8tPD1Y++XQrR|z6^&wAmm%%*3xLpnb*@Amp{<p5WSm37dvy(pMfT@+$eA6&0IsP4zzxmSG0S@c0qY|61&Sc$Bo`gjrANUO=q}0x(AUD6wZ@{>Mu7&tW4gl}7qK32yo|HPCwI)$xHmFH*2k=HS+NbCg<;wV%$_OzYN}ji)P&^}YDlv-D=P-2aG4b|_CMSFpWz^7+csLnU6ARe*UlI1@XzGD&Y%Lq%pO9|`WC0zUJ?g1hzff!5@_U!?UfAZp0}tWs3llHpYkR&;7Z4b{g9%UeDQgq**J7hMv^~KJ!)=s%PyZ`QLHi19Rka>AY+bZb3Q^rZj8GHtag}Nyk3Zrsn9hpwvp9qIfOYw7e0HNj4%j3h~FLCwUHfJ56b|rbwplaMy)MNwN}tg*#n$O0qS@}6fY35BnJQ(0RSKs`yHeF@6R5=X#f8M<x`<S2qBtB?9NR|Nv@WAWW|j(0Du$#E-(Q^0V@IOEt#@!G8d4A#oJ&jz$2PWCJa6~qvq%7&Qp<}uP1|nBGogUa_&opmCJzDmJG~?$;30kXmwET8quYZcWdXbgS16vKvZ!z`8EB0`s6|mlmFtURkUb_i-u~e;==LB!SR^uX;Y1GJAY7)WKreNtENtp(~QndH;%5=!m%~9A#b?A!B~WFs5E{u8N^m0C)FW#&u3TP$Lbqu{JG<*8~x*W<T&3E|Lc7$(zdNC(BsOh*CPp@Qc6v9r&Zh8Dl}_as*MY&m!@A86suGNFdG-5=$q{ToUQjeY7E_tqlm5fkwYwT(<-ZSy!Kj?Y__teHH~IMk8@mpv*Pp;+B#UpW|#1~hRkvqJGJ~GA+O)_@MCVX3R&_sq)uHs6WM7A-c7ztf8S}(sp2lW=ujn2j&Z-!aobcoVLl#Q<f4qQ)Q!=iWM3C6Q{HkY=cs^i6OeC5d3C2Tvj#_IS~oxYW7@?E5^nDulq-6H^h!};+2w;oCSQ`T_XldUz%JI%T};Xxef6eoT~*tWOTJNGIkh>-mZ;dTYM<TKYJVh<MjfzJq)Mt?l0=iFQ!!TTOoak@6vGQ_nN(f&XLR2!8A`XVG{=nw&mG5~#y*NzXLG%~(Q0aQbN5S!nUjB2U(-15{5BEmZH-3G)6j#wMUjj4m)B{})tzm#5O?docMfyszj^1^y(QGD);$BlX`16iR_&4`COkYmJdy_v4uzx1z`)4BSegZrKzEeEj)TIum@LbZVP#}sU`VJ843G%QEu;mCvnUiMQ3Q}s(lQc&Vk4q#bO>NfVJK;W(m`R8h=m3p&IAPKvs(w*+}O5-QQvX>s4-r2IVC7xtMq(Tu^VpcYOM}ZQh{0eTyUgC#qu4-Fa)s)tG_<TLC&*}N6$)lmWcFX8A}(7u$Ep}#-eMjMKdETECR)(WvWyQlNpL-sEn|blq9CiOs2$)WaMeB;_!Pe7KdZ%VxGqoD?dBCqqpPa^n7i#eS3Cq&DyhZu1p=PDIis{sI54}7>6vP8d(=+BeP^7sj$IHK0NPno@MXGpb#sz=1iSJspdbr)>><}boXwG%6Pfv=(;=d`;E>l)!Wm=F=)eg$42KcmjH$i4OL=EWlSRFBB`L?coTg~rku>nRjn>(PVMFmcLK3gttDmcomXX5hwrIV)9<P`zDo@WxwK)db|;?8FuQSE^ovVoHkDd`l{SBTwtXHrqzWV9g=`2(91N2}C=e`QDkLZ{6x4=^gd8Fj4VsJs2n!ZCj4gA);DLez8y6Ok0|Sbylwb7Dcdok!f|`e)dw$Av8`hOd)%ii~ol>;Lkse`u#TZvr)it^KD(8+l<gYo}l#^+1bNy{y_r!h7nvT5EoA%y)^l9VFuF#pRtUA%prTxgv3_Z-XMlPM|iM^9sQ=^Bm?RHj{E1y=Y!QWY88nV>{ikOUe5-C+SbT6*^`cNMXig;)Mknpjo`V!41ASxi34u)}(d9Ow8X3W2Bn83dilL@6<qu4oz4a&%q(_PrA<hUy*E;#W<_Eq7i++%<1^1nKsA$}YeGX#nOxv27mm&!&(;z2{jqaa{DDj`%b_a=hc(+xondaEo|QC;w+EpkYiQ{jkNR1&KSk*;nzI|Gg;tTfhJIx7-%BqLz}5Dtxs#KCYl8Whh`hxq|h=xtX@r1g@uaJVYuT8{NwS6stQ@ciOQQCa*epz3-nf?U-2^KgLipteybIJG)=wPMvsD|E1`m?BneFD@w#^qvf=&MFsQAHkXZq*$etK>`DwCQ4zR;2bD)s!Fe$yy&nROFg?(^w$W0TiUOa?S1{e?e&ZOCfKzLZ$L=HKE~&*@%;#C1R*B<GI{9<Lw8Y`p*~sXB2hfBA)=TiKJYMXpDFbKaSg*P2vKPS7u0W^QC2$@*wbyY1|hxVi3T<@$SzPibuNsqOhL=B-kA5sclw4uRE~&2%f{u~jF7IV)(?~1-kaGAguyzMOTP={?dRnhQ+HEZ44l5;+dm!~VT-6kzLs#%^kAY6-yJ}Wk}Jj0fi5q|Q(vZ_!uhhyl!=4lu-1X>>@uvb9($qGaEQ+pog?ZMG#_j6XRv?8Q_kKfR--!MxTFlPW9EOQR-UF1i;;y%^Cw03(vcZ|QsGj_i6<}>tZ4;Z3*))ZneRHTH%A!o_5+h~Y@LX%XTDJhATWn0VN&5HE0B{h(@4jGqRB+1sO+eyWG5rb_{W9jBJ0X5ka3`Bwj0RYW85(*_UNIH96-Fm2-YY5;}LInH$_A2L?su3{)`mvt89uJ8N(u%+qI!Erw{(gZU3yqJ+Qlc)M=?`{~~y9Cb{MmP6cOiMjPhNf3KRl9MPMJFDPc5uAQSXpQYyH>$K@s=8L$gaGsL!nf~rA>;6vHZwHokhv7ApOc~9P*-?I4ORG4%2)#hAfFQ9If<V>%J{z)5ny%J^f|f=|cj&K_oZ<{ZQ*wYggb)=;p#k!|fN2zuw<=x;<J7yo%#IegBY1jni0k6bkvVj&`w(7q($dOc`_g+Ysg;8I&XSm*Jglgw@8bj`QQ1G~e7B&U_$dcx`-Fg~z0yLzisH7Y&%V<$ZKAK4t<Q*CBm*EqJ+yfTcoOe5++v7WexNpa6@?NveZTaNBj&&xf=((sk8kok(43hFYHIHS=YjcU#VamE2I%k2c?`4co_x4D;I+IDh1=`J4nV7OYv;1`c8*^K_3qiBX^F<hp*c*2eErr}1!92fy_XC(#U>bx{OmHdJu+*H9f<#LZM2b=sU@tV;*35muJ>pK*QQIC#`T)lk_J`#3$M7obh&RWiquJQeXKH{U<0|{o4#o$kks1@s=|I)KT}&jo)H>roVE^5J6D%!NyO>v*sMeya)UBUorI)mMthV(6li*G$GSU(&$fn!OHTDHpkTUFik9xU*l$r+F~nph5ZI5nf8_DK+P%<bR{@#rY>dmZof0kjAI{OpEr$NSWB=Q3aqErB{%>l&@X(ca1YGJF!fb!IYs;q_ypgDRw_F}J_AStEoz!>d7n_F70#-eEkJYxq{&qV)P8|*f{I<QHtGWxy<<-`=w5oYudMlXp(f$ccj)p){5m<s49|aqyD~y8QC^p-!cy7Bo#a0?xuJ!B4yMrONh&sMJ;}^`3IkEfrDz7}z_CU~(<ztuaAC|w=AS71M)9XG%Jn7E>sj1Iq)YK4R1W@@PWqRXn#PgMDss=q&H+T!}A@qh8l1ctVw4eX?V~PX0usMGH8uW7@A$TaOn~2Ho;b~DI0eddXXRF3@B3Y#VZPygPfQjduO94;0H+}heTj7!29`*-nBqXF(I9&t2N?e}OlOknqR{G1dSww$4Q8$+<oSTWq;0)a0j&Aj&7cdzBNXYn7!D{iS3mFPB0;4x*$QP!#fzAj&IfFst<l9+Dg(g2wx+s&3<4oR;6u5F*zNU`55%X$x^a~(}C%KN1tebZW+Q79)O>{AmuT+#NcJm<jN-~->tUO=XU*EfSV3kl)70GVUtgc36*OA~?G7z%KNB{CF5&^`}6WO))IR)*aTnp*KaJYkFQ_jKl_`=}I<N}}vau^|6IQMNz3$8~E<V)inI>|Kt>O#iKWx9AJQq#Aqm;E`V5&CqwdI26PY0Y7zT9*lRHwunC9u)uO?01YpLrT06#tXZDUsCdANJaj^il=Eve94)DNcBmNQEM)GzixmPXLphu1?-sIfltppZ|^x{n(vIP2}i;n4^$zru|8ET#T2~r@~ECAB)3Z9AI@yiDYL|0!rQ3&RD+^+F`jW^Bib-D8c^v*wUrC8!Y)TED?te6X%1~O*M(Q0h^4lfMjBlS;oiwSn(7yCT@%`$dQUyY8*Crti@yldS<MO$9P*hq+l*ikoz?v~PR9dvaj}fcpk<wL^zOfh;5w{@31{&6Fy7;P`9HhBl=Jgh5Kw#|yniLYot}Fi&nQIyE?7#9ng^kJN`j)1m`5FNSgfxbcck=v9O#)_zW-s`7MW*=xF+xQ0A%B&|LK0%{NJ5P@cU4Oz~~S+QM6wR3j&VtY7(rGLf2G+bh1rO&4ZB<fUBHCEv~1y#9zBB`T~>ci<F1MJpHwOHb4`V;F*sBbtj=`510BQy`SR6N;v%q2~Rfw)T~$m?l>?91gk}kO7Q09X~0YT3Sveqxk;~|7Znafl>iS2az{i`-jUp@0+Y&9A3{JsLp!eMGo(6BqSzL&YIX?V)>IpGqB~^C6o{?R2x?a9Gt5FH5(aoA(*5|WkRJ=UU^>=92!c+V2KYfKLY_t2%TPhv_y&m&N<(mSkEQfd`7I0x<B~5P?5UCY5Ae4MIByhgK-j{Ai~$l5!7lZ|ziHHRLj^(fp&NH<PDRt+EYg7fF02|I3+*CnZj%1Uz6oCVV8rM_dQ<KZ&_U=2KE(*v!-kMPhy9=-wkc<T;f{EE0bR-LZ27shi}Ts<u4S)$=>I~Y0ziFU%@ES(F)Ctrj=n}%S=WjgHcmgQ<Lv{xHMl{5&&5+nd+v&O$>7r`#*qZ!hP*BPQS#qzi&Zlh1$ZT=1BxY=pQnvA;~9S<xYD19MIH2-Z~Z4!ANz+R0z6Fpb$)1J`7V8nN8IQ`;iVGB%KzTESX&-~rQP}S?qcJGkpb`A;>XRz7wEO#Tu!L{UzTmuzn)z8^L^d|eK!?x7+$l6s#`y$cuQmjdMk&4U%7OWLtiqXcl_X>aYDs4t%U@KU#o^djX>NCTIzvmHVbS8>?!aDZ2yg${X^t|kzdKcP;xB?9EdGCA6#(Ukyv0M*mpgf=<T#TrnF3-fcD$_<X>N2&=yK(CMNQyA{=S=ddq}c5!oX`AsRGD5n8%&)a6rbIxjn}+~R0q-orgPT<8^=HJyUQn1!3N+R9e)!7Fk>i%ByHyt!yy2Q#uG8yd31O#cvWS-j8;{VX%-05F=_{ysyTsUUtjb`YAlO>6!`qnx(5Uft-k=5Qx63rr`~uPXI6qxY={%W(Bf+<1?kVmFH!$Bqd<-|a70Da+gpdaLdej?@phlh^|8PJD->R{Xz%21MnJuJLr?>|I*)`0+lzqUENsu>u-P7q^zHdEuAN{WN_*2xxZfCq$kK*CfujJ0>{i-7WH4q?v^utr0VNnLuO;<SdWp82lK$?t+4#VXlg0`O`{R{m2-jP_q(9#0c=Z!X0gGGQa&YX@(&<M<k$cR%yJ<HyuQC!b{r-$qC)`HVFV4DnINzh>d<|<+7dip<iebDk5L{Yt(c7`ToD8mnAB}aqH;luROpj1<YKhy_`%wrD+JXXfIDm@%TO-fl+I(KK&Xh_MP$yk*j-gHKf(`I(%O!sSf;<1h||k-|{Ee8lG<Gx||u5^0S|~BVJt65uyko3WCJCvcndR6K}au*<u=2AGg}uCrl#W@h!h^Smox$P#p*at3szSn6{ejslvix<yyQ#8GX<=ihyW!8j2h~IcH=^7jf<Ymqu$oxDVy)+3XuG_0rkEH#!12Qm6QI<j{Z>H?>^kn(rT1kY3_i#zTMGyq<~IfTyd<D^-B2v=P|YBeIq(u&>S!(7S>$8ddUOM~~Nz#jXS7i^lmar2ur=xo7U_(du(lto*DS7<30@e4LRfb`hxJYkXNpa)1=i!y3&>51+gr1r(ny-jR*lz*V0yiGiuveh?=0to}>{n$m1JX@8=;1(;_HRRo?1{1Bc^H7q@s3L^15gV|xA9AMLMg-^W4Uh-u~>&SmIUeQY>hw<EV>+>>SnzZrzuApdo?3Eav$iTM{np!lGJZ<gL{sF20BaP^Yrj{piJ+ZD_+lylx{fk`kK^qVc5=YuXBOn-vc!8Pl;Z)G%o5)DoWSQB+y){s=0<Vgu#~|^0AWTy!O{ULivky1_U_7PK(=$2R1!1?^kVu{TZ@Bmj(wsh?tCMkO<Gn$Q@o+7xZ^5@NQ}+$Dc-44`Nf9c-h>PJ$((GBDUh5NnKi_ZC=dedvogedli~sAjDo5CY4*v&z_-hUrFC7tEmb*iE#<vK2x2nt;0fA8wRt;xWp_guF$7k;NyH`6uecvifmbv{Urm{1GhF&e#aJJ7W+9BC3`Xwu-MQ}8(0i)!bnpS$t5{TsGh<I&leRKrGmbmtkw3~6<M!48rLB;KB2`kMGf@dqu0BIwmZQ2din;vsn{dr=E0NJh%n12QNY6T}Zxr2`kaYxHb%P^$2oak!6b#pa%1M<2~jdNmv7vlqr98DhTm~4xmMK#Diz#ooOgWAT#Y6C0*5@oP9mu8noehQoDOqrVSGwSGzMQE`7EcE7AfZkHVl?4L648dmmZ$I4(T`HQ#ii9`opbt-E!W{GEa`z6`8^TGDj<yMOd;(tG0GVgYpIRS<u>X6s&kP}O|3=d^LI}?yZVVv&FIDkdPf;!wBVgPb4Z0a~uvHUBq7$CJkk8zeHXsXxb^8qz1&ELW9u2pkMHuBDf2)8MviHe{=fq#&+pkf005IoT#aN^i*?YL!46<b_W*3gXa{IQ~=DlcQA9djFMRP{NtT9gccg7xI!z<orYV68Rj2F0SXh_<`nyo6gi}tj`rLqJX{B19N{ihvpa(LcF@X0yPJ0+`HxQYk01Z}5bMkJDUDF{eC6rS^`F^`<PlIu}2hU4Ze0G&|qxfNHGY=gGyI`dniT%^O`vEAySvyBc-|IqIpi`-{}hJ(GK*05211zm@o6)V|2qOK?*%<0YXx-&_sz658XBuO<H;Gq#OHFB=ta*PM9z2okA9nb>@l9ePbR=L2!;-F(&!5oUNLUg#b*(`z(Q`wXiOt=-7ilMx-x261mE;T>M4lA}77Z`>yx&bNw-jJyneW~WbE#gei@t!3qg?+;&_;I1W$L#b0VKnPLcm+PGt!~@c9_~aMR=_|EC{FIW(k_1qoW@YcemCuXrM>XvXWw<zaHIZk3ej;BNU4^)9b}M0h9C?uKy4i8#1NL@PPt0K!8b$?D?$nSQd{dbTO<WcA27f+Om;oCB2K0HFVbo@1?|kJXGwl#l^MEr1frYDgUi0)pK|Y1OB>duXE4~ok~rjeZ&<9g3Lu&>{Pck&(A=(2_DMw&$*HI8Br7|(G#0kB9^_1UIVraD2t;(1n$Vf7#&W9$p^GiPf=RiB_VSN-T1)QPGpmKu(SnSdLYlLS(2PtHPFp)}W}#xy9zQHpr1M!zE?Z{Wx=JqYoTuIoji1|r#^l?CdaE}vV%LvixU^r3DgG+*Np;F&6qntw{H2-rBGM!HCbB&{#PUu4)g$;-ef1<s+9}en4w+{biG3xpB|(ETVLcxc=F0?poYUN2A8X8J^o8g~U}65#B7RFrpn*8#St?*eS6rWh=*(6#eZr-ssSM~LeYx*o2c8beE7*nv&LQdHfI)`@+zGCzk^0+5IvvUfzaf&HpvbK1a~tk_86@WQw(g7+g-W%rSuG8twRYk3K-%~cp6pEG2w9C`W$JuUj~<~yjvX31rUbi>Z@rN)i(;>X<k44aXaFsQ%YUUv<O&C${#LYD`P_ST80)ZTlEmE0;*iBMC$DBIEIxU8YSQ6J@2vn!&BPalNX_L~(sS(gjtm$xNAWg1iYue+Aq&ho7HH!ZI>v+*4L9R=D6kY9&)>LR8bTn|8dE2cKYub8)S3yv4Zl!JQ{KhK*q9H*=AfWsf|8&gjgr_<1XdZ9;&_DdVzi7h`GM615|C4mlvMvYX%N#QOofpg6*~0~fQzpH_@j?*6VJ$JTGo|tCIvkyOmaC2GNDUV&_Yvk{XY!kHjA4VTk%p(7K`M-cdEw;vd^c<KoTiHjF5&hT&X5{+nQ2*)Drq8Js9wO+wWpJp}T+HmBn2B@7TVbPuiNTguo~;Q{x0_CM``Zw1V<jeRyCVKC7c(cxXFakPI1Ncn$sMdQ}d27Zv;?_z4alo@diSy<B0SL084#_;_0VNAvJg&8!|Q3n_Awpv1c_UPDK5&K<A{a}GGF{ca44DnWwa#5w*|$}QSa4)VVi7S4?OvM858LENL(^Ay%Ko!)}atGNNe0mdbXzS#k()Z~D$T2%&~0I|+}{6f`c#g6e1F%=n4@&|{qvq-fH7caIXeo@x-Hxw;mf!(yd<r0H!WB^8FT@oL9%{XQPPV@rvlj)_>Vz2uUJ2SAPSJ$u*lcB_cKqcVHdd3q}38=+?I5?U+i)?Qj<<P&h%^PxzHBmIHV({9QLzCU(v~+1>93Ngs(hl5cggR>UdM^BPZjXh&-Y<_q`a{6%JjIA@fF?sIaGe*HygXP}U+KWjFmj-&Lm}M)O2vs=A=IMfymNc;EWlvW&M$G!XwH4*aYhZflC1z2ba@={=kL~gPvaWUr2)#rLrLBTgATQb9?EafL#fq>PO$Vd!gx!s{u02g!Gdm}SNwjXVprY7y^^x|ZwE`ymh|j?SW5|lY=aELptQm^cUE=t5bu@ZH?oz@9)q0^G38{MUTklBdBox*2*?3g$9C-Sv%>|e?&A!;grW1_vTI;EfumBO%5AE>3At#96F<9%|G&Y09~E4Pzy73isieBTvN)BKXn&yypzpJA$@deQ>shtFSnuwqNO*18kP>X*tD>)R85J4xif)91cpR=<Owqrm(l-*SA@^U>bRSrhht%^45I!83%yKPFzSKmNoyDdH*fczd7&6{QHPN|Mt66qc@Lkk<00EE}64FPP=+2=Bg;#FXYyfIuc_g8z4&l;m(;rL~UpFhlgl6<#Fo<EV&xElfX0eZ?3v9g%_!opivv6q4i^ED}YVpb=eBNbD&9BvRF&60$va>1yGfk>P4qd~K!o{GuvW3#%gw8tJs?^&uLnl+@Mn&MP>Uk_kT^YYxLpR})I&KX9=0UBgL4(moZtN6ku3K^d-+h6nDOzEm2ojI-ra4N)k`<VIcb$$Cs|`;9Zlhr*VrL~nTtdh{jhkkaNzkx)^u4r$TK+IxQ>&(5Lp#8`WE4Yx-U|J32;C{atpzZ=PRP*-`zdv&uS)Tv7AfQz@-W=)g+ie6&x(Rd&LitU?qr0zfH74`4+MJRuO6(pw*SCJrn#f2<j_|MQL6w2mHA|ruz?w_B0Npv<iJnffthv*MP|VQ5nmNKs4(FC#d!~Ogn|KC$BZm7<l_{l3*0jASRS>oUgUvD0il9k>vSZO=bD_^TSHVrG7&{j^yotW5hgcNic|_f6vL<!I%JO?tLr9Ls_0oIhZXZQy3|&@HYrZXxCF>`zM9~(c4*ndg=|O~5xYTC<HCY~I|sIgBGkC&V3q&rbSKNqZX!EkP#H4%67JENuyObHh?hW}qRJ)d0Hy{`*uM$Wu7{UO(<n^-zF-_LXm@m4aG<Kdh#DX_p|2|Lm=5xRL9)-REMOEpmk``_mFX_W1&XT($y(%FWv%%`(P<v!g4XBCXVF?PzUqSOsPPOX{#5qf#tN<i!BnBwVGi8g`z688@8j#zx2pOyBoi)+fqCkeSXiJX8`ZKI6?JtaEJcygA<5e5+oqimbhTt_i=b<eP>c{I0FphI$U<^C`rdI2J!L6m#cIF+Lyjm;3}4g$ko?|ffq|P+77%zZl=YGRP-P3xi}*2zr-f@Da_!7a-^&|-ssUiYUa;YOj|aVWA(<!SfhUV$CL7Qm51@5T0HP|&WU-%;M4m6FsyuDpW9xdf=|aGQ#D3T)eCmUk^;$$paU>sh!72ZC122sl)vi9&&{^E2feIty=BA4!AktQJ<iG&p>hBgHAXk+p2=8Vx)dp~-FJ2RX?QpPCInd<Khf?fFx0?1XqBV-bxd|R*l&X7d@yC|67y45zBV=b%q4~~~PC$dHHD9}N0({*fWneLHzmyb#-(h`C<zr-^&sseQLH#>s3hMWFA+NzZ2mqp}ouoFKR`$kZvq-AagX<LW%_6>(nJMHbi{x>^{rRWXc$m&k=eiylWd5Z;T4BwHZTv$T8&T`}!s}ZZEVSD6r;%2k0h9GS9aH_0=8`FWQFUW%^k<y*wa-#!itG@l`KiuD+4hnAXh-lXY=EGZ$Yqz8@=iBC_XR|^_Wx;)?16_asdhcLMss04jNlKD_@}bZD#758qjoiNfN^%T%nd!XU-b7v1iYi)Pi9JtM#pEx%B7b?8VqwE9YACpR+Ii4DUVwo(J$H$e&#TC^*B!Z4`(#+5rWD=k5kT!MxpwNaJQGpdKvw(O>Wc}Vj~%ONgMBe$%(o`I8hQ|vP=g>9%`zk2sk4UnUvClG9fF@-gwttF7>TMv%*aDkM6GOZX$c?xWD9A+-5J#=+y4NwcazJW>`B#hBh6s=U^p%hXZ`vSoJM~t7SQd%n?EeQG$UKiC=7Sd1=%pyTlH9XitaNkg7q?RmJvdp)B*Me{&K?_Fi@qX{)<!bN8_3k<(MO3~_>jc*!<Ja-I34Ive~_nwn2Dsh?dDS<Wh#+BZp?=9yj{O}?EB-x_AZ_f^yr*t{Bch6i@7z}~h%O{>A~OZ3&``?~p^f0)eh#1vPhvxOv`4o4pGl6&y$6g&t*TyJ{@LWoLLas)zHhky_^@KR&3evN545Kd*LR;-hw3EaYm)4yfuAv%h527&{{s^tax*TV5uULeRZA^u2yvxC$;&DG8!j1H?EJlG@-0vwxsmU*%N@c&Lqtq=W6*woR*Zm#Knuq4oDGfz;zpD`75q^UsU%TWXD8uSp2nEB%s$3|^Ryy35UdC~k|H7XaZhOtB}Re$29NXu0OmA2v^ed_j+B0%BBeeMR9-jp;BRV%@|>HZbCDG><RCf2^|^j&4)?k9}`o*yO3Fp>ESY!2hrR_JbI50Dnht_3^^+rW0N!uWa70Zy^+jIy%e?8qJDeLgMH-MLv)$FuOO66s4PPvNf&M#^W7A5w%rsYCb?oE`K*_7cJoF`Ys;cG^%}<~{GyL-=krGhT+Qkb8f*ISz4!JD1I_ow(Br?4#JOoRbMKlMXk<v}Cq8QTC=^-aYaq6+!}Q;e(5!ZNoO4Wxr}+7K1?QbFFNAA_zbp&9gbLS8%p+R+@LAYICYFOccJOV(mZ`$;nx(3lzOEsxNugDv--VWa-K|B(#MXttdjWq8T8c1j-<ahHYChhwd!3Aszdy^3$KOGAqsLy`va~E_dyk^oKscyAT6|UM?=~dCVc_x@PN^aa!=}yQ*6mL8s8@av3ttxN^jd6;9e7!%e}QB#^-&n^UUMJFArgb^6URC!baBOS`5g;+5Z7O5&i*UCs|VBJ+NoMNrLmp-ZZe*CX%{GART*HY^aQ+V)n<V12kEG+35Xd<>HZYjT^InB$s8ADgWUDi+I(TMMmjQY?n<9n!*f0h6FczrWRGAs4Xv(FLr5l}n4-QZ*wj?$)>qw#ZbAZxTqVbv>5Fvg`W_hX8$C)^ME~66IF%Z)$A!j2rE~<QgE1b1y+r4T4FbVk@?(m5SahFW#>U(rWW&N2(Ex9!xfP(VM%NHeD^p@2Vl~D%C)L0E>4{VsR;TJX$Ftj8z9>LBZnj8cEKIozya2!Og&lkiaN2nzcJH*nuBk=O7e4_=gh9qvONe=Mahv);?!SO7UZ3O-W>cji$vM+N_(u1_Qltcvak8%lSoxg-)n0n$4zK1k(5(fSM($n$`63ikms!KduJ>!g*fCoDA9jP&L+dh1S0&@&1t;LN$kH^oJcbl`T~qON+h1Oy{ZrGOjjf16EOKJZJs}RNE2Sc+5rjE`G%lfhM@gPxCziEs0~r!^`jHqm$cfKeCi(d-5VZ>3LY+Kf<UiOA<dZNhW?9x$no>5~?+alqkqBA>^hem6{n%*C8i0i+_mQAbX^LMeWNs)<70d9o|7;J2?0B5*2u=%_wRNhp8DTLLzOx=F+co4AGS+K&;qq)B2Zvib|!_D5AsC*pZ+G%5`!oQ0kXE&9ps3fT*xwTeyDSrtaRFc#^s|_2DA<_Mw*<jY4$wzD9k{L{0lt-aPmtSvuC`R92DJP0bxmV~Oe3g52e$VU%hxKDo+qBS$o`Vo(PtWbno;s~*8oANj7__l-to-iKoOB!@9>ZRAyndNlsD261P#OfO?YEM7<&hp}oAn*9NCOKji^KjkTqpCzupXQx|{_aT}4`Z=T&`EWnC(#h_C`P_aG*_MuaJjlZ|q$_60CK5h@gC@Sp6azv`rPA2VJ{x4d)CTB8DH%p?A<0|x-B9IP1IyGEQ*Q2!=ZAFy<^Lm(XStK*A1m4=-ix0oexb1PQc9L}=|+tF)z{FYO?Z7*`e#tR*}OsKKCRxkfr**8iJv0omBPuSYJ->Oun)co#A*gnoX9QCPIi%4?KWY?Fr6>xDh*n&G*OwDK0%T&SqEgJir-3fI5wQty(_NF{0zSWL*I4!eRs?Ku_IaVW;yld-FL<gSe)OHPV@2U^?1v)9hY};^O$74Jid%}rtk_+i5I`w)GP}9Ri6)9A47>pL~28ws2t+ITG&*~%t-ta)?qeLw_n0RNL%wmsY~|$8yU~Z`PCZW)zVcZ260I55HbLR^VkK%1`{S(5w-F*7LS;jQR4*-7Xp-S7w)Vs?%xaIgOp&>hrwJ4TrS7bq`d2Q$zfSQi>H<aK7XSN1F3cfT6Fv})j~;$^`pT%g-6c<2xqX%*<Is^!6qndn7a;Sj}e-Xe5#`}OjC(ykOa&-8D|of%Ix#=4lb>IBgUw&fW)%o8%e;#C&LAnh+(ygOl*$E1=Q+!ppNaX-oQII!k=x>oXI=WG0FP_ucpq`R)ruIE&vj$Y^$mMjjiN`e#5g!SHlWH;;C>O!7z7Q^{nw@m-^RD^^^&=uWO2*6%zpTM(K1Gy)nywV;c-?ooP!w;CkjBZdd#C?b@PuW2Rf;#8{&zyUi7)Q7Cx!tW_!bj0r!kHU_$k9Y7Er#tGbPIh-TSWevEUTh_AQ^3}xmtBim0p@1p^QN&H%PUbVPv#(<~a_3vw6drTcLLP9p$@SKaNx_y=LUwhWhmrB+F$x2s;92&baeyXG1a2e^c}`3sxx%$)T>c_&H?Fg;+IbdOp_Im#Z*c*C(wD314$3-y6ABDwRp|j6YGe^j#F4ECEY&^)4ZNrU!b+D6830`zBP;ApSF9$4!cwT_&WlZGCX95f6lF+RBL7_7PpKtIhkjiBe6rhN(Ychy&Q77|kCiFiQeg^v3^Q^%@(;sLgCly!Ie}sX%T^l5m<hZWWJxrCfuN?DxJh7a(*%ylTjtE9Z)=aw8IWma4p8vLU9r4#v66F^xaqeE{kB-0BXKECVENi}2k6F*E<bx$h|fAE59P8&fuQqVxrIkz?0KCOc?Zh^gi<`??FwJ?z5nHZ1EAGs9A=<E04#ApRC?qIM%ya8(H=IYcg};*9Y*v)5FquSpczGHyAO|2ktpOCVloTN5ErdBE&GEQ#@UBjOddF=Xo!Tq5zn??1{uq3WsRV=guC1%551-)83Vqp1zHWO=ioq6qEd_L=VFE1?CA6!;a^q3LDQ&#s~AiZ30PSfib?C+N>dDc(utg)Kt+gH$Cq6PJqm_cO9(0tOKLn=8$&_G=lxnHERdG7XuIil!1Ldri0*PDa4Cl-5Hfz5UYYrHwHUP4S><|e=Hhx_E0Xe-D_}nmnH64c?e(;OaR;wERPsTLkBg+gv;p;eD#9$?RK^Yefv1cIv<51Vj)NG=wl#CBUiBCfSqBA+QH_JuaH9^uohRDBH9)pTIHjsZ73*di#pW;{d|3ge^P@B%lXC#9zyL)IOi5H(gYeypomb1A<zyR`-cGtPs+Bw=y1&xCt?VuK<=0Ssl@t&-6cz}R0GI%k04V=4k5XQ69V?QzDBNx>{r&x=A1FwOMBe&*K~~jOH7|b9Yxln~?0O!<IM2B_<Y(>E|1~+-Ce?X$M}Av#5WELU)h1(>rO_2Q{r%m))lFqnbp0rO5CL`Sgw3n3HWziH(L;cXSE*b)C!o_M%)^G#|FPSvLdG58zjqyZj7iMO{1CSx0R@b6r3K|ht5k_2)EkYw8HjIo9nJB@uOp~{P#9|8n>~{K{kiC^7ya{C4&e_<&XZlo0i?LplxTbz+kXuwXiapaoU|QqbfoQJrsa^QGxA)O@gUbCF;Z+yo<Q&eDb09PO)xa#w{Fq@!nXy=m<_-4y{goQbVC<JT1B|#bs!D<o{Nq#4ZkSmYBojc7a}Z$MoP|8|A(mVsGN$;<$&M^l{GDk)vU@;0>5trf*pry4}c4eh=*0`vfGQL+@(n~qLnH)r{$)~2Nu5mPf{y$GV_!B5Vv72MR#v#r`=6ySDU{pLZ_2u?1OKn)W7p&S<X72kFG0y<Sn~~74&BCIkgEpWtqXvSIaQQS2XAU$hm}QEE8N$sf*X;-ry-pKg$?jSZ0swGwlZ87yCs$huGS-Ef{BD0gbZ>{rK10KqNV`LqGb3{mS3XH2JE|+J>x`w(07)eF<xRS9NB1IKyzYnz*tX?eUtC8f&HtvoML7X2Ad!OSGV;LonP!0bIyVwL#8S^bQAVrHHRPE9m-6vGpFgvAL3>Y#e$hyQ|BYcMw>*J(z~cF%w946*W;)qCN~ocj?}3FUE1@VR*2y52CXwE039|L_7B?0CO+^95g%}kckBHXgrpLp_=?;!9`C9lElcO=3rqQFvQUa4ABfEia>zCKrm3VO#xZWucBB3n*RkX<-qaeZd8Sag8EkSS@{T_(52t#<xS^#?l?-*Ar3Z@%4{nZ&4M9V7P_=OZ9jMvMHM7Yw$V3Wh^)?h5CVzj8uVNEJ$ya@uj{~o5pqZ{=yWIAJof}4Ako@oDhRa;M3RI?9#8iGs)EqEMlmExKX{>rSa+@U^;|;8hncf(hIyl?G3fNzOf+-VaXT`w&S$O2(4)olRaoUO^x;7r5(LH8?pGW+!4!9N`O#}c7+Yd9V;3y>9V<gw1-QG))q@UB>CRLtttBAUu-j~IsY(P6!;NRebDr@*yH`>Uu&Dp8>GB2hE@6~EeWQxFTTv)4+<hpN#HLBmQN$R1Ch@Gx)rpp0?W=%MToHZLUWJt~aP{7rxkUf1{73ntzwgiMDFfG3%B8k$#zE`7;c=#lr#uW2MRuQK89^qPCtL9W%{t}}X6NXg&LVtdIZ10)WqpG_SvC&wM$5QFz*V>m^}@VmNrhlxwve8Cr$(Y=go>($F%YA9x&~`g`3Gw8t~bS!VKq(oij2N#3DSWcaBEjDFpxg<_O%@Bk%Iv>AVmASOrgwJCXi)>L(MS9APBsT&!mkHTc3w$J}P%Oes!LtXroBSF)CCVYEp58H{Ee&${4&ai}AwwVGP~(dlGSx`9%8f;0R5S_sQgcLe8I+V^(m{VKvB6w?Rg7J+PHK;FXXgB4Gj319VlB`^e>$b@fi@_n&(ykorJKX{sTBmF|ZWknPkIrrGhI7|I_#BUI7&Db{8Ma}2BYC))?nAqmT;;}2C$`DKr#%S#sXLwac*X?F1`G|lun=JJbRBvx~K#O~;$x6xW9=6dC$8yBdvw=y12bQk&DJ5X53pV&dbPE7y=AU>pA2--;zWIsix_;G(|#FBBjI8E8$iWZbesIDEC4(7&3hDVs+AvsYGg|%=o-R|s+_9V*EZLMvy95OB#9{~j1ATgv5I-&zB^h>8(-)rUBXa7aU&!vJnGetfEKdVyVvo+i6Pl_|B?M7qZ{|aX}Dd@{*#&<E4_LL0S_g^&`TreN=fh?2UM$(ScF03I}!)ENjX;rj7K#y7RWzYzv>%CLOKQ-r|z(Yf^m>T$Q^Nvg=P?D?0!s?FxafPVL?qHdXBc{ETH78T+261!B)HMSLo54N$%6woSr@-wRG}rW`Y!MgTXH%KG+JjH#jyKN6XW6N6=@0_~(Xh?<_atv5sz0P-fCAo?5{Gic@aGrTX1)^ncfgk5hI1XzaA;QYf7d2~(q32q+Yfxgf!-6f4bC){rn;~6zG)86)Ssp|M~9#z{GUcUo0(`89o3(THjg}AWawu^-no1p;HimbN@AN*8{h+t$s=zdgBL)9Jykbo+D3xdyu{O-E1B=>i6Dcs*AnmuYu-4-yVIciQLUV|6Mo5*GLFagz;;+eri%OQj1ZDYiU-4iN)ylxz$rNuoEuf_d!QbjLd^z~MSn9mOuwu#ghFmZ*w-TwM3~NYpx_i9x9VqRt*e!x2>!>#V<yLA)}VzD7&VZ*mgu3gn@5{NTBBfIKTv-+!|;i)&4jxIAoxU4$TI`f*6T3QF?0W?ZgCHV9`la#oT4UVH{#j9szsGX$Pf$lVp$H+n=jz#?~p~e7tJr+39YTRgU$WgHkosSz$jOHIoCm`dP(;>T$xdkFIx0?KMb>OxR`ul-G+`Bt{r7kTrS>3C35={9<k;zo68%7p6nB?dwlq}r#@&EBo%Ef0o(9}XhYj%rLszwsMw;5usJ_0o<SW~9a}efYUyKeW=c-LT{`QLLy1n5qL~COpA$OJKU^W&H&E94B&X|PMv_P}^VKWpK{K+%#*~Lh`_k4>oU+mZFf#8?Q2J><k!EgM6eJ{i0%Ib^K2!6%QPkwxiJwHV;s8H89OPaQfqqkJ-{rrEh3fC%`*{J2F}kN`>9+!iv|xbHKQPhdj%&|d6M^1v;jec&Th=TalHuDAvXgMAEh=Rf^_#}HKn>Gg1d^$_b0QmVp=dpt&eww1>7$XHn-)r7CGb$cvx;2)u`C^e%>sjaj}csj>mMU>y9q8gzII>uDaHM9oZlT+9>T;iFCg7Qc#O}426B?8nKJj#aRRWsH##3JU4S<e$cgVUN%ftQq8hXOw2?K^#mf_%dWH;zo6JYtBAU1ma%`m?m^%(N`S=f)X$x@nD#pb3;Cp=>3Pbvq;Y$p7J~-O%HT*$^z1KiFrxLWOF+uBxf^b~p(n#VWlC`v~T~tV5W(!yFBd2^~AF`hH(^R7)@ELGd55;EafUo_q3o*4sTYoqQcv4gm-VhG)xL8Yw05>fuX$GiG9BJp@7M4^Miv3?U`J@`FuWsCZ=!{LH>VKdmEaL=@vHW_tTu*f$`y<Q&9{RbfbQ4s!aH<Ct1Q_;f<FvPE(#gyig^8$BiCOik>?$*w?$=n8JfY1*(s5#Bo7^Od`hQ}J4i9ryg9HW6P|&wD<s|RsTOV_*50>r>G6ie|&d!WVzPUFke`bwrhu>ijk6a5)Z`z6YR4g%ZuJ%>Efq;i#hs4VdHpOtp9`T+atyvgRF%!-J+@KT^I_B?~yV}uN5s=nyy{N>6I^L^DLmfZ11@0HbM#D9aQ5~5=6kKHD%UU2AHcfwxejPdu)gt+JsO<R$=S!&@GsKTwR|QbrFH`=Xv%^@oa}l6J5#?1qe7P0-tE*ADm6!rwLo$|ow73{YvQKsont6yNW<hQ&lD8uKx*^5WJxJy)C~7OQ+yEP4_T=nvo~wd<Bg-PcIfcFB-poWCrWW@w;Jac)@Cq6h841X#K@X*G_Z|6X0%B8yfHc}uac=<0XeUBH*0yXr)L=6Ov;zqu?NjhfKE{U$i~yJoll0!n<D~<3=j@v3+6Fx{mJ|M;oGrg2ZFUYSD@I`=n6sRNld_L<kY~|J>vr^Ts(zNWuj$Nc-=L*trfE1)qvYsCs&6AS5hgEv%(mc!tO?MTdlC&E>^?9e9qIY7CFRp{VQ5*LWy1P?!`Mcm5v!YvG7%T)EDvt6JXArZ<sip{St3#&*7-6bE}BY7DZYX8jlGMMvke>8=d1hO9Li{I_t~V){5T;W9c6xgmbfwpaPl>490v!)b_!idb~MLACTWfpT4`zzSxzzUahB>Sx&ni*stavD1vJXb7V%gEBoz&JCtCzceK+0eFeVxB?blx6HHgIi52YZA$Sf0ri26+8=7Sq`;ip5k*F}G#z`nWUkcEC6>IVXeHLZF0H#4lUKvE2itql0#eSqRsR?3mqxOrfW8=NUv_%U;3b5+wzanyM!MZB1Y1)Up91xy_q2&T@s+H=l(Y{e{w3AET6IWj&h<gQ5%7aup20LOw`Op1Xjzpv5f=C_E;4Yfhz916r~3vzgecj2M88GLZti}P>-C5h*ioqUsHtQ`H~C+8Pg;FzvrzoPw*yHQrCy(MI{E}+vmQp^D0(Xy7OKZPMpG(fp%E&)cr;08O61syg-@C7Y^GZ|4jP=GSpeXP_NH+RO%$JkG|Za{yh%ke`YFOhTLfg3RFI|_hqeBNk#S|MK8bDX#bw6X9|4T^X0$Ubukw9xK7P;Cgt8Jmo>pJ-_a^4kTj2<#@_L^{jc#B5D3gueZ&WzviU^YNbp4ZLcOawQQ>K5D!=aqfltYnxE2H9|J9S`)(5Sp!+=xr`~O77|r}c#@!z^m1na?}P6uSW-<c;tilBQhFr+p9ejPNV@qdbL@v@u!mEIT;t(X(y&1DV!-0SoaZdo=<0JdLi1PczsVEZDF;O!X2ROlwoRWRTC9;*+zJTQS`e6!bS`77fD5#nb=AE1wfoZshMAO?T3Onrrr|b){OZrK<~FQEkNn$6Z*;FI?xIdsjh6)3hxMW@R$c*_lnocZvjQ1O2Ks6D+ynui3Aj~J^jJ@aynPQdxriNUvLp?O=V1M{DR+~G?6dGX1HLwp=IAS>4kJ()F33cMR|I!BqL@04K6i^pfVB*y4NRSwcavwVdjnC*NyTgevW%q*payHn1HJ%uJT3@vHdQ9%2-K{~Ed@JW(x?rL%-ZrgIrAmSY-QAVj@dYM7eCPBh&78I&GT;ltp8kyEgs}G7EHJWu(1LoeA8&xSzt_=s5o6ev8n*}vn)>ra(PV{6Is%CBf-ldm7Jl3?sCyHBghm9b-+>I+%kP&Fa{Rv51?TZg_4{Z%F7E<rJoUM!S4^Xw2yEhR6#X8`KqAGvm@03Ianpm<1~6S)cNR&;*JJIZ^z-XsUo8tlT}E9OcGr-W*v~S5n-UCp0&u*&xS|W=iT;Lq#ic6Pu)c6_~mCuklGc&{jQ%eG4`Djrmyo9BLaG^LUM9wsC&d<FUM;g&?Hnh5|-SBvZGvfI149+GXGeSEI=t3P34p~O}cDGozlMt*SDz&&cv|=s*)0qB0}ise5_FQpb7@mh(&avR@nr_C@VqF+Yp`8<83IqESp^1-XG2$&9ucA@R;4b>NwJs@MX_jBijiogU=05;r+tyxjs%J%*;MPBB;w#N=&f2`_)6M7#TEN!x9^~oAT9YjUd4pE;yqcLLk*1<RF4Vk{R^bI!|$L4;Eb(k+=maOk+qm_?-&)SI9Via)o5;R$uglL2Dz%(y2xlK)D^J_rU*aUvGmPBSp_*jD*v!Wjuwuql5af4nE%O0rzP4Kr-z<N-$@;wIw~60~i^DO+=5ocoM~6cd^+Hq~gNJBlNZE%8Gslj`J|6jcbrIN&MEL9|e(Y8A$0hEH)6bYjGpdrywL>Pt;Gv1JAns$Cbp9MiC_hPEb4x{*D65Nm@BzjfXM=WYs3U%!>gbFMj5t+HX7xo%a89_>0WzW}qWKX+hhC`Zg38xbyj2w{B3+-*;Z&+e^OQ;DosPI?O&F-qBxaA#!iGB2GV4X=~h<N?B<KEQ!1!u9dEaP<S+<A55C-vnNg1dP87MEZBshwsu4=#H3c}EkopKak^7Uaw5Tz<JTGAeDe_AH9VvPZu}W6?M1$khSMP!qKr&GW0JO{YoaYQd6G2toFUat823*OwF-DH<)O=iBBG|oN>QQvr*Vtj35BhNcW}1*#0D19R^d>vjqvM5jKr>raU)u_CR+0d@?oek3{&<)-1Q#faC%MoK<Dh^<g7E8?KRF8s2<TH{0tR7pUiPQEux$&Hk%TY2}^W~(8hBz`o_1NM>xae`+qeIc?WYsLqz71su$W5uZDA}Qu5Gv7DWxKJo&^DI^E#}F&8-?JW?l(z~)2vX71O*+*N6MXDXG{24w`oSv^0WFNT*GkR6Wk=>l?IolZXspC<B6p<loReXP5DD->ji9t3oTNx}pCRwrlIk>s@CfEG!<M{%Y!B*=7{7P%kvx>&e?d0iY)njT`QPVmy!#6Bg8#d^C>iL0yICE%z4Hv;<MF1%`)Kmh|9G;5j97$0N)lo-GyBFPC0EK+cLCvlriQUq}{{_av0!&q|2>y;Cpp5)|v6-(#>?jw>CFp?&7Z#E!BAv>p<xwNcBqUwVX(TtMoQ6gVyT@JYuJ%ju$%wwMbhxR`9cxNCqL524|*>ZD$v6+~Wn4=;R(_+$`!&159IX0C!R;Z;H0?hV@#}WTwDm2}3X}p9^sAn>N0wwqnZWzK0K+WkF^5UtE?s@*5huXKCJIZ~<u`i^>PJozUfN+CbOjwfu6~l9sXdu^j6MtXtq~u9xqwDrvm#*|58M%iRcOnuY-9c9#{iNDpZ)qs@Wx{RP{nWSp<==u7=T{?iOaBUT4&b!s0tf(7O?7AMV&HQYe$X*V;vtXJpcX(3I3iZYoxoe5JA!MD7<=QTsy85DgOPhj)Szol?<t=dUsAzilH*PtB=b`9t$<eZ8h(Pj?ua2%t8HOWM3beL#3xXS6yMZ*guv6p53?UEG9`>16H>aPVqO`upxT|SJ2yv21X_$Mp8n|smFNIj5b7E7V30hhMqg`#z7w1|S;q)&)esToPB}aASrPRXYMJnTG0#%-@*@$>QNAR39J|@WWSwzos7fE=rQ|piK?XQ;ZD#R`X}<S(8JV&;N*^K3%ng+<xW6TXs5c>PtS?<b81%#kT&i#~=L>XZ5oFUz7UjAhMV2M*HofQ%>Occ=Xc3#k7^mYX7R-U$b<D}zeJoNF23@z;OO^#^E@%iH;?=_}V@Zh6LWQ;eS#)_AW+h1O-cUXisF@*O<5AX^amdWlJIJ3lavT{9O!6blcvwscssb^cEN<+dcqcR*@d+kQmG%!J99D|pcBIs}7GCX4WO2EInw~yUDPHQY>H^v^cjiRbs|&Knj`<#8tRA!!pP1Ho{rSp8^$^K$)x+#gwQ}TEw{pfYziS8p7v~$*0BnBpVfTcXA0z2B<V_xZ@nR5dKrQrdNtn_kiQkyD-Dmv*5H1RpL7$TGgVW>&l<8&Bs(1bZF`n=D>c?HA@OA2PxafZ()a;<f4?y3XKWY%ueYmFr_rZv_AFe#T<3~EEp7e(6HnDq@BSLBvxJYC9O=7pUmC}7y{WE9SQx(Qmu5}sdPre7Ppd<-g6#s$yle%cwu(inpmwedJ<TfIsmXxGzOt|mD#370kJ5i_ldl!HtW?tmBv>WV?ZedV>$BT#qTz*wdlswUq;f^1>BHrjf42lDL^v37~C_oX`NKgTLXO-%fxN1^0lx9<ksugmj4>$BVu(>2|(cdtfl&wHZlUpmZ41Jp`K6V(6+eI;^4@acK@LI|9{rN8Y)oBiun;thM_yyLu1lO{J9jF!)bNI)!{{ponmpms6f4ou4UtK}LtC`?Di!aER{mEFwqkmN5O9S|zJCvXzj@pvxDf-qw{!G_-F<HXd^!LMn<}8t$Aq(psuC#_wFW~-zJ}cgDyw)CeD}qFA%yEB*AOm}BO~<Aj5i0OuuE1R-`V*Xs9+31-RA|lVG#Tz;W~Iu3zYtz^ZF=D_f<<sW1u%Y+ZH$gmq*7ELIa-Q6LG#Qt9_7n?8PvhFTTQ#)U6;P2T(+Tj+91`@pvB2Q^|KjkvJa5mj39U#b|k;>>xuDLOXA70C+jpGfnH!D)b_!4IRz^KW>2=a0+EbPP9X^^3GH<$6Bq4QAE!bCh%^Fl-_ue9CUXub{y!D82jbRtE2B76(jz90kV{D^wJYKcJDHpS#_yFIz*##D@RQR$$j*1IV)dSC>fB8!vb=EsIb<gWOfz>oQ~d-CUT`GP=T4|JYbtx25J(|TwSOILYdP_bson|p=&l?B-0@~hZYjYBWF5f+I&eI`$>y_Wd>+|6!ib2A6Vjkz2Z!<`UmM5aYHyCG@9<{Fs9SVu4Ois_>0~V2<7a77+K_dgc^^JQtNhS>E_xw@eCWx|%ejpXl(JCYaP{MYz{;DClU*Y`Azx3bqmX<m)ZSiz(Jo57eU?gbX~W|cQL-F74%}|HNXmv&5vz$9RGEXkE-uY%PP??i6@lHi<j$-ibWp&K<(z8_|FxG7f_|3KgB(2DI9?4$eSx(}E0SY#>ew~<VmEu*83l=ZS|-AW^zo_>XLjp#U4fY8qr|R)$R+hk6!he8Hx_`O9i9xYRN|h7AJCjG$4CfxM*oeP7ry5-1(RX}JtjnwFQDQ_Jq{WN6}(_+2qa`KciRG~u0WAI%q0uhVRPDE5kG|JwSQR6g6DOY27SR9gM?+1Nb6erndv@H7e4LCNP><mi{mBSDnyN(Ip{rf+z?|ytc{L|BgQmj2B-Dnd|1Ku7h>g(H99e<H^)Cb*AFD4LruJ*bhkigq~uWO%Mg&!mM<lDI`z_kAU`-<vVP0;XDZLzpc-`Pvp#+G?6|wv+huH6xc-IlPAlF_={LAK=CF-v<lH$S<*TmQ@fr9w9xH{7g8KHLO$gj)9Qmt;9YunUux)Yrp^h^%iVeQ)!l@^scBpUsCYYaO!>(-Y?O0%Ni)n~Q+cphY@yY3HZ)S|kAYgOc4Yh~oxE$lom^Cz*-WB?!6txV57|~gmMHjz%QRgnu0c$<fD18a!f>G#UvSyCFlp9jaN!9L5KqJaB_V;4MQi*r`l)=OI(!L%8xY0M<(%yR+`9w6d8QAm&7erAI(5un@3yO~P$K?GFFt;-x>gwGp-3Ksx5oiCjO!NcEvOsu4_&BNnkY)!GZQ>(vt-8F211cwk$O+~D%o=%i`n`e53wX-{QI;NnmgBO0=?yQPQ|&3GPFj7dni~op0PVq^AlytWzTU6muXjWGnsBzfZ$>yhs=Vz5=vcT5%b>-OWZY=xn_Hq}SaL}<R*&ImXBzP^3Bh-{eEAS4>xev78=pa+%<w0<!@i-2Bn@!RO-vu;4tdcrYr^EGpJ1muJC77qYYl6UnoJvjSbH|PY#A+1*9dn%QDROk@STyW2W7EqF%wUjWV8j)PCXb1$Z7KrGk>He75GV*2mg^1^EP6?Hn5bos>G*2x6cr<;}BIk${-P3X!!>Q`Ld1DZ=wDZ>^4BE|C4jn3rQJ(e`x#(RYd(|U$s6x9Mxf9%O#!c-)ZymeYlOA_x}GZd?M}7GUT(5Bpw3l0WA1geDZNd5MBPO7;w(zXCK*irkL#1dw+&#La_HqE~Li5u}H|x_TBrUK||5>;`#dX9C?)`ju3)>CQkbW0VAi=Zvv~Wd``+T{!Q)mD%5+IhiPQLq{dH~df#Y?{oKxI?)>Uh9SgI>)L+Z`?f4s{iKDE`nr(xc59&h)-0CAtE{2|6>Ms=%tN|OrUXv`=0!b_xV5_in<xY7=6Z3=M__YX#*2}K2QBxQ~Yz6Tg$R40&3sk26Gg2u9J<(MMltW%dw?;N#?EFY@GRK#Xj^Q=J7;1T<;{jl}=@J_WlzTBzu1uum0jtT$E1&`&I|FM_TFu8%Qn0m+@fA^tHWw`6e+2^<plH3#%v#uq-2(o5f<oUX$J%n7Ix_^*Mr>r95Iz4@=!A5Z9bS#mfzYzZN)S)*L;pNuO$=O-(~kvGsK)M~7r~r25ActH4sVE{e9drXkCa(y;s{E-*!6pV!Qsz0|3C;NG|u&B%fnc)G|u;d%(v5&=@kt_IRC<tjV6T{DUg*V+8!mO*L#0f><twj_x4u^ScIDjNsCO#wO9rtGUc)5;LkZzZ2#KgbLD%*lh&Ke9ID$mcEbP(r5?UG#$g6VA@T|(Jf?ta*`^efYj!|3R9Gn`wP)7Pqq2+F8)K94I}L7%FbhaOk9L8ron2ceSobs`2sZJJ6uvTgv1oV#5x?5&148Y;7g|ME2fij`(#MJa)$=xu2!g;S+%{pgDDHlnQh(G_7c>ZusS<W{!Ycb%5aBCHeEMCF3&-7?>1|-_p3y*2#rhs)^znfyDrR@MvGFwKjX}PFpr@I+7BOo7d+TxyMBbwhuF`Y9dJ?nd086O~A|1FV;%OnsQW1ph-S<dfY7Wy$@<EE67nNIbn^6H*ZI0Vveov5SuCQ-?-ma}%ReFav!Q07^PtC^>031IzAV`i%Z*+WmR&6OwUl{c0h5+bR>qRF(G!(4z2_RtpM$38l>;<|gVMw9G>bXh6&rAd;y8iScWCPhW0~a=Eg`&)B_WUP5;6MeML5_r-N;g9ltL?t=Y~+gh!cxkdcGUkcb<1YX2O>p=DIp@mi)WOJzZkz|EPsY}QiY_O(?XoK*+vmtXAnSg`@1H(ILA^Dk8ps)_M!kCsi8Knt)Q8%EHHarMNqg#kk%ClUZA8?p@+CZ!Gbe{cB!27FKlbJV{-|pLo&YS2T|3Tf3goby>V#ajz*0aF_e5ip{<Y8Pbp>91ZjX_(<mHi?Bu-uA6u=C-wWVZ{XVdSN5#9)a{dMTjlDZ?9|9)uzp;Rbwww!tU}XKIzkc{0(YU-e6#X>ju~{=1YE54&Vzdgc5%RZuYqFTc_2<`?a{=LciX)rZt_jc)FFf@7&;*+g=h+C_VL3LAaLZ7+e5%!KWl#xKWVG6@n>VtsW6ZL_>zuc!{MbXD3Z^3z%cYQzS}ledtE1>riLi-Zklnb59J1}yJ<g5(NP4is6RjH1we9Jxx;x%10Who{BeB!xsqe0-%*ERwK&X+)XGnx&CkL8z3J!Yq03)ECGm1m#nO_4WKUZZJZaSfM>FcXl?0<HfB^7B9t8lz1<A!;>f;QS<o;@h6FC%q0?S!(;fCFKtg60&Ybn$H2_+7`}W`(Dk`k2V$y#a-F5R{<Z(xl<*GIu)YRbY&y%?EQ!S2j#(nx{waH5A$9sPw^>UMAS>-Rl)FImMg30-R4R6GfNPgLUtzEY8WA7ETOeTmweD!pb|H*eR_a>mpcdT(%lNst{y#wG56~jehMqxRE03N|s|vyT>tgwPfwd=)7Y%?&MIy3A&@iug@GYSx0wRrFAda(r4zulc`YD*Vs}iAj#>3bBp8k5yIiU_-waRjaQHGiRBz2_f+Qoxc0ZejuPk<wOpMDxT^1QG_c$FYA-;dMkS>=Q9pl3`I8nkSBgV{jDD(BXuWoiR35$poSGpQ{X18TjngVH>K4TSyCuM*3mmX6f}s}F%Urx3;0Gcs{p~AbFT0pPz!((}JhvJTL#iq_7dg58O+%Zx{!G=ax3&SkU$G5M<k#_?U+ll<mJg@@DA#gS4>%>17}ZoVY{bt5z#k0d<xy-`cAJ|=?%D^~op6oFzMiwZ679yh961cYG)Jzv`LqeN>=tr4bal%1!Y=d-e+g&$1MYYH;4!Nr{KTeX{(5B0Q^d1VrGzag@3T9iIb-*3T1g<yvmx)wsq2^2!#W*En{<mHFO>{kM!eQ73Jq?dS^c^SADp2355dt)8y?JPAC3CQMjXXIn||nP&p;T>ZE7&N(q4`N3{_g<G<V3%!XC@mxZ+PU^A`T*mF|KWb<tiuw*&zKmdMO0e!2fm_6a04;(ESD|7AB~2Q>2SvS4psO53gtn2#$)gQ-(G@%@bYwk8DU69Z765fYN5yw@8@>7gUtU!jftB><QhjMmJcenTZvM`d27@3W9}l@Fu_n^%h?Fjv|!9}DQIx-n?vG&$%soq7yU4->h#MiFr6#&<(kSxSDGgahmJO=dd?ausWgF8FpC4z2RNa{`1`JEHDlgL+70kq-^^^ju=~m_q2dC4u7|CT(mY^{jAqAR_Dnhk@_U40Lq(g2loOiqa4=#fCbY6w%a=b0n}{iJ4}&tgmfqt5N8-jq*l)`gDWUV+Ef}BZU~<fJN7B1rd=X$;_nJtMb1$Ir~X0J<}LDWR`V`&yxtl@V);sFE{Q2%B30%Zc0D$`Bl)s1v^-WVOKgKF!b!TL%GbAAF9Ax<DD7+w2_Y*Uq*U*;3=d;uhJjA@0b=!86=k55EWq>sMJ?){Ew`wvkXZ=wSdm>(P^gI{|pW;p&A(!8)d5Vb|D{oIxXEeXu=e2(AbVd^*J@abELlirBTezku9}o`Q(L{;c%b5_ha7Isoh5KiJ8L7K5r-%>r}C9!f=|fP}IcmhID7*dHq)A^+K=V6u-4G&6p0*)?C)`aywr22%FQvKA_l2e@d{r65}hv`jFXtlY^;lD&b)oz#X2DN2)Mr^{ntJxhCD{EKWVmS?xJ#(6qlqBEPL7F<%i{SZ*Wjr4afAJ)p0Kt)orSUgyRH-*;W_KXa$B+(jB#<$2d|iy^zsSW_3mDnbyRgk(hMOtAqrDk!LP3uVhLq4e9a3^<3tMg`|q12~vjz|ePzC!eENK`p^_ZvP?AXy<W>{QewW-7>NEv%VqneCPTK#<k`2#ZAT%<4b5vO0p&q?$&zU1AGxdKc5Uf%IBpH>7b#p9pj{Ab62i|bWYIdu*?fLhxe16Lv;mj8Bn61%oeAzH1o8l{G8(YOG&2;jgY<z^5KU%_NJNvXaX!z07zB<FHVR+z&l^EFpa$goPvu<8s9#@wBMezB-TBC2(1+BXGx?3i!A|Cw4Q2<d;UHO;v=yx|7(`xu!zf%#?>U;1wHt+o{;;%V*TdIcTC`$QKRw~$F42^&I}sssfD{mo9#%vqQ~UMOp@I}QjD9~f@I}OcK@lydnRf<1<|JZNj>opUY|%?2_1EeGYPeF?>kuuxT_@pNXXC@4PjEy#jB7-{it(D(V94Z$fz4vFD?!7Tz*!ppB^n}8-YKfmYVg)1ttENI^mYo+lll&?`pHKL#&8dw()MKkW3d|C=EAzrxnUVeOi@F_~jmrqW=EkzuVzXEz3MX-F2Tf{rSuOwR*QV`;b7-^wB;*Yd_z`@z%v0iZD7uoI5ncncYx+m$PJ6e7F<zEXpolktgrv^u>1p1C&2}snLtcEtGPybcrbJOX-l9^7y?sies;HLK<iz>Jh3d&&sje^agcs>{#7IZDv*0(PFKrYP0i%vm*+zh3Mj<P1#E3Nwd#lYG}A=UW6;J$0S;5nPZ@@DYmXm#{p}yll@Zk)l-`xBz4PI<Fp;->6RxeL>7Yjfak`lu+Z%lyp<HfN~H74QM}zfY4VZUQGvf9Q8MM*pq1!M3X%gH;ykx}d}wr%l|E{rTIDz<94U-r1@!s}0dBRSq;_0brvK|I{nw8D6W(x!&wzpNdFGXmQPS%)rA!UCqsO}M$%-b-PC8HCxj@_mI^ljVz=?z^YH!w?j6R`Xg?Iu16L1N|&l8m3Gai!R(PT)EG2`h*P~UHZTX;<YtGaV(Ja5OpoaI~kn)%_|+m6wMqy$`JY$cZElpBeoP2D}1F=CBiT`ZX4FB@#Z{By`XI-@?=)l*D)BGCzi{Y>eDFtDC}7b&s;U}ZVl7t@OOEDw{xGp(ZQ_hQ+;B?xLKN61#h=7^3qP=gE6RO^~32WTj~&wu#1Of*fnU3h3#98OP<RrkX~g)>E@Y)(P!ab}ZDfO5IS;b64oUPrsP?!@<NB+-P`-%$+O8UTVO2^eR%5dpo?pb_~ve{p$5E|AV2b0R_Is~}<C`7IZ|HmC&a<$(<Y1E)?f+P?u8vP^&#HBPsI$OyFisjUqVuaK2-9Af`B+-w_Ball_BU45LH^mNKP7GS~>no#3r3vL_04zO~{sa}`Iw?9mFq>;+~gEnaYMQ3<^LHlJ;9)P>AAP5hCPibY~a%`k6xx{f-T-bi|jmRI|AY7*U!!Ka!uye>>#xlyv!)*2`DuTNcWX&^P<uPuC3UN}o<*01Kru6W}9|#~?m}}8kMJ92SSpcTQMa-vU^TLKf1F`2Pr)RPV4yMgP$sirTvV=BY885^746J<iXDPy3f&r7{Bq85oRoLAQ@T<|5bLnMyA3=bcTM#A7@NHPqPd1?xMCaU|^&@ER1Hk70BXdaRSE+mIG_@-2D<pycd7gFMEdFabe4m*-kQK)qz0lh8L}T|ZMz-CY0_?P#6>!yyO}gZk{YdbV%g_WW)k3EgXWYJ(-0M{qLp(ma0^QHLPjm2|ivrH#VOjc7f0tQV5}kiGvWne;<H41a+!cz1Ba}J=jNii_(4i5dN-uhD@Swm6Jwf8`7MXt&+yzHcZc2JZw_J26BKC$Z>b0-({jiu_S?oQ$&q82tGXUMndF*dU>_)U}0a}IB7eBBR5#@ph4NyrYILzjl<GIi)?-X-z8m%f?L6O4XhMF@VdhsTYRjqyv8<vz65fPCiwhbnt$%H?pKh^GZI6wi20apPa5=pNEFr4>R<m_MFKV0SGKh_=>T>%9!1e~0F9(YV=?`!JMEqk+3d9%IVd4DVS?QddheA6K~mySjXM0UMv*}A>&GsMk(JkNE^xPkFdy_0=gKihV?$@$yseEO|jH*eh3YrL3V4XX$dn9L-=v@yby0SYmpy1Ca4TkH03d;Zw^@6O+<kI(qqG4E?Tb1M7hXF4X6&Gi0Oo7bE3)R`w<{$b-)#l|v;`O5_y9S|3e5FkcEAi4XC-@0+$;bLxIvubO1`^bEaxvo2&pC@MK{yQ&U``+ShGP@cHVAvdhA<^-4Y&^canTWXO>;H}D@2;4*tGkM<Iq|Rct7kW+`>Oq~-T8_vxzm@mu`|q`9(%z8ss+UgZLZ2%vRTXYZW{7|m22Y)b4?(aye+&P*wU@?peR#yRXm^V@tY!FL(ctF<o0p=P2|kSZEbV8@#&8A@Aoq2VJ7l!_6gBuL*)I;b8r8N_=vmddufa%Cn`i8jsYR8jm!E_m6SLzc3p@-M<dhmOfDuAs%jrE1MKB32BH>51>%w<E+&=Cv{V&H0@erC@<Z2^VzKO2$*Mx1_A+01SpkDnmYA8ADp_0=XK%4DEGXWVdHtHE4ilqP%NG(9tCUza(BJ_?N2k-V8KIF0Ss-Kq%Y}&@v(2?eo}-Y?MO7IgD${5*8nL4wQ1Nj*ZOpu=GUiHFu4|_$gyT?M7iq*u)<%V_)B*sE(de2c5!?3b4joom!%Wo8eooB87h~GXJ(8>qDh3W*gz({TGJ~_APldn;44WvWfns49HfB{Z&txvUK+|Y6;>=#Sl*yD@RaI!hn^+afl8F#WRk^67Y*0!ncX&w>immuis!V`B1BgPb(E%Lb^I7rv_yAxb3E*>mC>H}2mXI*4WI6C|SRfUY5vE#7vn&@6BdVep@CZP3iL48K%)E@6U<3_^;#eC-m<dcj82NgLz=X(12y}M?2q!+i-LVxdtY>pOH4v#F{g!~cENtK&B+u|7LSiX$rU;2rr|!$_eSyM<6Czy!h=&6moy`Owm%<C*Ro3xrunFos8=i?IBC&U}FuB+OMTv=S#}D%1uIz;i5$&3hMTbLm*C|*HNI)aq@{xoLGJeb5x)+SXq$p9;3{=MkE+!8|N|&katqt32XZp6T|2f|w>i0J)XE!tIdgI3Y>}~NHKOI{$?ql+5W^%UrHO}qkUKF49nT+`FzuPpwY2WExCq8aw%f92(r24tNZ&9%|ylh<ce9X;m=#2X2+;`^X@7==&o=;3IE{#n_XX9clHTITp-nVull8cvoh`)cK6BT*i$=Q}Qo!b{VpBHyEc~ialH`f2SsGq-c?`-(ms)~tuBE<fhF<Z;_-cA%B=GmQ`j{(RqEj4X<)jX@~Pd25fDsQ)0X<FYIWR{uA6c-yVYLfM+48}*d6Oa|mWCbh1Fk_n2mh+h_bB%;(Q1Ss~Kv7f-6lKGOLnLCL#KbC$d5~0yJUmW59t#2u4+zRbQUG-yk}DmX`1)KbovX@xVAThP2gBmc`e2z7Rta`Y0jqMMbUxNKVP%b|i<Lq?%z>+7%d>@HQ41pk!`WOfPjcH0Zkxu4=+IzX*T~3+;dNP4#bSAPi))j>ro<($MR2&4X%<t<r%R;rQ1H4wB|_{(Pgo?2PzY3dZH#U8O6+WH4B$SrE*g4yXQ7oAA0`tb5?v^+b*lr$g<*oC*)o|d6AClALMRU+A|IWP>!U)B3(-PEhRt$oLt-Qnp{&Gx`Lh-kE3pwCsu@LL*a+kUlPOUYMNw2o2o6QHxJGywiDM#>N@zB9^Fl)Arp8A!85yp@gA@WeVsg_jWNXGlFy0wg3^yic#HPhC+Ci$7C%6mIp~W_x+Y)gGkY;QAWjF~T@n&$d2qN0+nh%efsFb(ats)Wt00IF)0@F|c7#I%;sPcF$jiMX}_3i_NVoFvDPzBT=9Z^C&gB)>&0R;vI0AMf}gaCN;Sws5JzbP9qox=ovU88kBP;j6@l_tH}RK%IH4PcTjC>C<T+cp@<qcF=L%z%%dTsZgWMD-;^z(Scx<<VO_^3DeN&X>ED9fEN3r+n0mEi;V~eW#1P-8Hr}t^X=r80wtaf--T8V+;|2fR&3h)}IIX{SNj5R>>yD!=?|UQPn;3FpEJ$#y+{oup~ZPauWHKM{UQqtD4qG0|b307_`FTE4Ga0R)SJF2FyKzfKhqHHl8p5V4eFD;=ik9ih~`bgw_kFVt!h;bOmf6i?^2QnF`Oq?#?sNt+*h+7OB9;Z!1`CE6_OLo@<_b{d8$@F;>g*F$<8WSRA+^fHac#A?nf(-CFm%QHS|}#4F}AYHh&kXG2JJb!@v=v?}C9&N!37mU2NSF-IpjUK2GGJ>ql<@G<~$;57VTEjJG`GYh3`pU;oa&~1j6wqCS*@$1|KKMZ`cdNf!NjlN&tomzI_++4we3?GB$P-0-J$DlLbRwh(MZWR})AIM^$mj8>OoUe_NFXI7^s`!U>i7(aw00a32He|5tH-+VkW>~cS!tExM<e$&8%zC8!&g6_bpLNN0WeP-Ua|3WALzH`KK$V$7Z$itnEQaa0%1sfL7OrehOgU5N+tj@+s>{(x&iidg`5TM+jWU4bbj&Wu1OeCJb@m?|8StyDbAJ80Z8j3xah{cOK7dRLrlDP)P!v3dbV5E7xXT0>ubs|Fj~M3)wJ8Zy#<98&GY5)Y#%5W~nQZh&T|eaUBzyynn_eySsV-LHd;~e?B6meut`_=mg+s^mQK+k)gtTs)60DL#Z^M7?%qpBi=un&;E@2+gg^CMx+WnHPWv4y{CC@@lm%VnuytMjfErdS*d^24grI`u42_7i34{3hmF3i?hZMfW&texquXZqn?*hP`n-pj*>b<spCMjA=igB*MeU6Gi3`W)Vs;2TEWg;R#bfZS&~flOiiPvlb%U$nkMO832Bu4o7Ws7D`wYA6_sw{vxlCZ--<7dctKGUpGL&Qg``OX$H7nb%cm>~@?uR_2yUs)(^R7aq(p7)1eAXT>KgOK~TV*9O;{xUN>p-~Bm16p(Kr;d8J;(bbK_8<wFh<my8XCOowb{Bghr>CtOBygw#E)lA6pc@}e8U*m~d1WUzPZ1CkQXU6Ig7u#-WkA18W@ztH`iI_1TjQ84d3qCR&%p<CqG*r1UWa2#$LMA6#-5fi9wqavyC&J!Z90TI}#qz1C6g8cH`2<NDVJNSFSbWS4t~N$_q&H((T07|A;3a8LaJYKHwMQK<@X+hAT3tG$bABQQhpAM|8t`Y3JaxLsXc-r;<R(J`C{4fT;>clgBi3}J6e|L$(axzdhA@-Da#0559a$7aSqUcYjlweGKM{y__Ac-?*_7c%Kt|{yd0t<fsY_F;9z<xgFB@@LB7^54+!l41X|rqt(_P`mJz*_94pCvM>j@QBR*1(RP0A6GmmVH&B=vSJ*~Q`w>atf$*X!X<?URP}8?Nc8Q~ksG7)yvsJ1Eb~vp%hyf;?WB0g*9AO~=l~Wr|D?32ifMi1U8{{)=v^pMq8_zj#;?SP5tInnzRE1v$+0C~67^U=_%mZ?44=UW*XMRjwHhb5be#ym(Z|XCs9H2TqI;sBVE#P<SfLwqW75Cw!62Gv9Wss$BHAV(<lcl|1A;dNhk`_fmKWh=rByk{3**$t>uu>ig5qtl)zK&!B2(d`|5dbHo2=-%f*pSIc)An;Jlr2^R}YWuqc}*+p2Z{(6`@f1QHY6|;3I7>KS19BNwQjU!qI4gT+n;~<u)KnZPZHc<}1PoNoaq(Urenh_(RZ_dn_v$cZQpv^%=V*1kiAMJzH8Yj$$W28l;_<_mc#7oeDC=1iq`EGxN8zPafv~9HHqstg{kG`<or7n`?=hA}7H%4|WXqJF_pZ=Mn7}nL}Qt1P#eU3Al{>iZJSDgF!Tlg!jH7uK@B2fxfugU>oT>&09_SfjtliC~tCDwgSG8-mF2Ld67dgY9n+}x;Vz^N}ew~Y2$gkzU+@G7f$9^emJRzuU^6w13!w^NJHbBf`7T5-m<mt*v!7IVST`d%R@ieUX4xr@OHnv-hW8o0e+MIW4E<JI=R?Ztq^mUDOz&$2Dae-T}~Jjnc-;pTVjG8@h*kXC%<ExG=>n%wr~$h=<L{f`*8upXl&vpp+5%jcq4UqdfLDcp?klNF41cmGd81(2Ik0g$wCK+rdp++33ltGl3fK^+hvW{^<O7^!Adidl6T$`@?Ih?1^rf9Vg{BJc!&5Y@q7dry+Y$m$8*-O@5F@8JgpxL+J{ck+h%$HD*Z*$YL~fne{`zI|V#V{KrjbhT2??(2l@s|_liO19}h^m2#0hiO}2q>fri<9c}iGNS%BzQm=!F4+^y?Ow#!^(CT_IIw3twJNCh=c(Ekm_*bPwEU>jIIbXX2Z|Ml=zO}<<jVKx)>eamDu51ZzcSzckUu<GFl7U>DF{OgX$7E&BG{|RUQ0fC+K!vSh0*g;dU9}Hc%PmcUzIGxcNt1?E#P)~?P3tDe?b)8quG7*cUDmeLDqFc0TB?wtOS$&1d~puvG3#4nQ?>&8_%)<l?0hnCOe?Re1R9PkU~KcWQ=Ozc8enL1VAN<2o}w;doV3P>)QTZ(##P;t-Zoqb7AajXHy?CO7CV_+&B$1?O0iHQ!ooo%_=?-WU<#Az?2z-QFijhk06T*w#}@5!tf{7a=fi_fejwB$anXbW}H=GK*RJ#8`jicwBh4f^}_QdQ?5NwEe)i58oz>9-qsa_a)>G0gW>^$xBbBxS?%j~m7p2aF^QN`a*UpJ!E<<M^-<hXZGn?n)siD};h9&GhA}rQk&PNf@e>5HMKZLswsx-NfiW7r*|x{Hshpe)LKK8JU|a?$96@s;Nb<b|yW0n{Rtnwy*9_MQ&NKFWWa^1%9R51-XTbeC2x|5CMWLgt0AAo|0M9zd<-3jRyKaDxFs@1I$@4ntO48digL^fL26BG)DLR?}BAoykJ@i{VHY(1bb{>ZkBmd5k^TWt7-=(s$+<EeM=NZ|v)<7!UlX}uaV)R=d4O)onyH)UNA+!dm6K5TMTCycQpa)Ju&}A%ZmC7@{^)GN{R1TWeF10xU`lhR%R()gW>T}49#~sTRA64U)eId?lOrf`jcdz(mVpmuJmUoPSexcb|ye385FUFGvLjlusP=&wDp?+ncq=nB|R~n_Y`@^q#GcOS1pJDA^Xc{If9L)F`0VQyM{RVLx{r12!I*8g_qbB1E7VvLuA+xwC63sl&d4`a)IAj5PV21pI|0#zC7!Vr-fY4?4w1JgqbH($+F|o17!rgYJr69ri?!9TCxy{8|y3BhQYmXj8)foibJS+_nx$JIhlqLzC^3~7GC*8mc0dGKKT1B_6j8wXK3|xVwSingckhUreQ6_)d9-A;4_Om^Pu^e5LM)8y^00wKkXalc*eH2WGJS>Y?o5V&wz{&?UF7)tY(h6O`VpENMfp(+W7Tu=eGF4TFI1ljsXn``T*@*==R)g)9Af*Hhl;*4Zj081{=Nk`~9GwqsYHC3rWxSWA76}s3_S2APk7@`Gr#&>jA^eta8#h}D;pDat_W0mSjzK5AfRp4Jh>ix)J3!!cs#zKUcV@Y9w9p6_s8qG}1!a$bq`6vV#73lGg9n1XY0=;k^!*tVbl^Zf3U`H@kM6t@KYQrOb3dL7azaF%OXcIT%NbATcdtnK0G}2X(AQ0i#*TB3IO3zDm60*Uzq7d@$=o5nC}ytH*YQr0af9$Om3~(NcT1GJQ%pjeU{PQYXqt;!Xy-uB8-JAaWE*$hmf!H_>M9ou$pxu}FeWW_6Tp&0r$nE2n`@c@@5$8cbd32ZJx(E9Ccy1YJZddAV64wTkP5`BhcH240JzrBbZLbx14iVa^+?bhfvW1!rkgw9QkySVoLNT2SoCwHwJ)Bdff=3P{R$h_(p8Yr5}@vzE`YnB9jk4J1yC*S2Q-&NAx&^04Ef@|GV4o8vc6lwD>5xnKr{4<;BoCTfsCXe+18n1IpUHA+9Z^ihDd#?0rbB%3xvlU<Gr-=q?RT)u}>|Pv%bhwi}gW_W^(P+NXMsx(8Zo*NIqD(Is4OwK|TFv`y1B8kkO2V5N2$wlWxeU4w&x624%eQYNY(@RtCU}Mj!{8-YKx5B>)uU)l78pftV(eWcDu2Zr;Hn7iW9#=(1#zH6WFsQ>(NO7k=PI^7Ou)Ngm{f<}>)qjilg{4oRr<JZ;zPD-lCsmuty@@pVb~x6JdlAlT@~7Eif$$f3qSJWe+ikpCkXnH*v|;;tLV&Pl)<A;=1l4+a<yRt_(h<-8}Vz%`_-Ba^6*^W1HUVb$jq`qV3Q_=B2hO`69C7wi(S?&?9{2i)Ag^LSWJkqCzmP`*J6gLbz#pd#G$Ts-7;n4(Jofr<d_pu{5ji?BN1@X%nL+0E(=S~dilgEp`ea1}2di8I-$?8H1=Z*M~Yr(>v&R;8vb%EPFs4*#{Dt=c5Hy?FmricFAtwDt<J%2Bu+t73TrDhVsP`X@-8)u2E`qJ93Wdx<S(AA|P0A%5qmO2mH<6zsl7z;prD^U^M}7ioLW(}o?Rzt)`iCa?+!4En*g`$zt8Meai3(lb9i1m9lE+?YnXq;Dz%h!1WTJe_wT2fP=xuA8tG8~J>IH&yQqo!9E&nnb@Ocum+0&-&|{oTZ|}qaDeo7>P-|Q5TM1tkDpjxh~6JlHuSn&+mX1(v&~2m5A+uKZceRe-EhY9-;l}8ON&KBXtSvV>yPJFvFZ*yDxvve5YQjdnnia5dyG4(LRdcM+9&wt2Fau#=}(|usiU_tdWQWQKn=vlN|wLgnl|SS*Nt7ol4^7Rf`9Mq9S(7Nk-w`z6<Cj@)m=YWPAC&J3x0jh8fB9*840jI|C*1BWd6{?*BDvbCyTY#%Qn`lbek*F6<faZ3_me&e#*cYisI(fLt2>{%$@C(Di8$OuhE$6D)K9DVpqT1*wStF*2mO^u(!1s>d<RyJAa}>{C7xhg9A-!bQer*7(fE65L3PvuKi+mJ6RIFZ82>7`IBCdy92P>iH(Arv>$K{zPEpPb)i_fW);7Vz$_y9gJ^tqr;pi?Hwv`MNbcKbh7L|jK*c}RNS=D{)U;5&%e#I#5NUd>4Epj@tUq7d;THYKVeMODw>8*Sukh*`|H4Xpt(*4&%z=ivlYsarGYyKVRMg%mM!19_U`|bEj^Rc0!J)W^1%*LA(;vpwrELeeH0_O2@Emr)F30>CZv==q)gg_aN_@!eIkL`jMX0j{X1I-JbSEeYC!5?JsefTc@Tgl+zFb8(%vh64khmCzyL?4dIrQrQYj2;7EVqcVyhRvWvDXa?39a*V?_HF-A;%Njz}DkCDq0}a~r)Qb)$F)-j*P_`?=O4rI8S--c_&)0In|i-nV-xM=KM6@@D5)6+s8>=n-CCT|vd9=c4I&A5DS-!+=<R31R?b|4mLliDeDF&+2u3fJbs~`ICtVm+PR<w@?N6{!68>*xx%IhGZx6e<vm9pK*GcI=grX4hI(;*eqCYMQOD=?@Iq66kJjUo?9YF2W1<=0|YLdP4qq)f3@-(X0ph*igA-9Fe*np+<K~&V^+ENX^;qt78R@w9H`A--f7X`t3{VTNq9~~*p~;jO8YD~xWvRj>m2%q`fwl*1fp460{#f@M4g>{C3>KMG1RLOKR@AFd3=cQoQco9hYI)wu>aJg?D-Rx*60#gNndfw09|s=j#%+lyN+()V?+${fDuUa?H@!vQzSk~j0f-h9I9L$qISnz9iDBCrn$-CU;(9EEydM?(b^xEty{Lajqcb^^hd9Y_+K-N<FUN&dD4uZy3~Z$7i53unp1>CBj2_gN8DiY_sTGsKHTKd8BIICW3jl4I(T(<mQW4rav<BsrTQ8sTbqQ;>44<=Yn7B7neIVTx}^~5$Lb#7XroxR5gfD5u0Qonjj{jWEHffHKk2lp>JZjxrjC2b`36<QsPm)&<86qe(dA5Lf;N?^HMLT%1HZ&60&Q4+wh@^*fRk*soKLtNi;ub?e&#>ox{9NE2BDwigce?^s@st}fB3Gif_Ad$*U37CKp>mg5tlY+4~M<FE}~Jb__Nyez49z)D>|AI92qzeQSy8y+mW+zN@$YkQRi#$>Lm{I&LMzmb-E4`K+f=YEa5)PR7x~Zl&9p$N@ui*#fY}RnRsRrP#sJD%3)`Qqw~BE{tdv_pD-1#!SW0XLP<NA;FSXM(~3p@9SD&SSAOv&9w9qRyvaWDEG`e8R|_99EV_vCRA^HLy^96Hiv}dPiD_e5+Kaswmn4LRlKJ8Fna@F>H?54l^+K(Wr)LI}Cc>NnyMSkn2F8W-B(RaRGbO|8O<4QGn$FVx(JtszzleJyMJn4Wq1pJrVob{yuLGTSGa(q_lyo{d6dt^x;9oI9v&9K=87XI>uCdUw@i_Hm8U!7dLA1^Et<PTUoKc}+C6w^<rfHPk7)-6q3SIIHP9ZsTt)=V+L66V~O<EeEUm&>q)wRW9xTcNu5j^&><vdax=NnK$9vD1Vdu!Sk;mJiosOhvj<iA3m{XfTVG=%xE9IGW>JxpC1)w)312fs9gY8$G_$-;+xWIs%HfkUf3`|LlFfy9BEuNxOd;nfsj-y<t!03?v_yEUg@3LhOFrPmt<CL~A0U*QDsdO+NQQCq_SDOVX9%~^rMp#~y1>;4x*DVz9i&>HV5PDSXbR^$MbC+Q&ip<W6C?bS35%TrbdrD_4$@v6-iw99$!%C%3g>BHJxkB0^c?QnF|ZXdI`DoB9(89?zNSb|>wU@fco7M63=ItW<r!AXUAr=y5+MV^1G`z-zzYCmdpEm_Hq_T^ujj`#&1s(NE7Nx;Uz6EBIk#cNo8#<j#>2V;;0rBTKD*pAxGl~5nMCj_I&FfZ1nYRB)u=bB%96wM65s`_=Ut@$WeEZ8@0YRacV-U&4G8E%TOU0E=$_m!KfM2sT$swK>y7a+1Nku2n4A4CKPD0mn(e6$u0J+FNK0++#Xqh8BA0TDzV5v`V|?XmamTny_~kF>@5-H%AOatlAa)sPfA4R_t03U?6v8zjeJ@muKaGPx)zU`Pw0H??jUYaj~Xlrstu>e*FGr7{kHHAN7up<&@20|CopOd{M4oUDgXPG4%r6)e!|`E3TkVjzbt5HJ@bG~%d3EZ{-xo+AY`wqu#IYBO_KMokkt@T7Hmz7F(^m1i-EBqBPqct(qi9wH)0D@FNYjhV@XWWiN)xIMVvtrEF=FH+H-0cWHGQ;W;)zK`?eD&!+E?`m1hpl{2h_!R)gw@_mFvynr}rpiY*bO>(oWB(9^@1(q`)8510MULS^s|7Z4yct=&wm0adz8sEgJ8tUi)*M_D*KkU|%{{6mHUE1hydY3(3#`@4Xa&%7+7o``(LQx3(P}_(yw?b9gCiVqQ`H?Sc$D{2B-IgJ9cf1&O9>Z~b6%&8emrv+sIv^yD+O9r<&oHuxm~~$$j5E@7dL~dVnD7ez(3;NNIYNM-WJ=98}=w6B!auhOWFi=I^u_FN(ccS(O+vK%G_tT@n4TmKx0NHzBsxhVf=d2T>92`0n6*r)6Srpt|l2V8ZlhgsGH!OC(bIy4wF_bE6m!bMlyG40RpjI@zEr_B1j`SB-0=ol%^h*7opwo$`4yXB0>E-OL$I6Aml(NKI!^gD}xqX!k>Qu0^NTY*BN9{S(VHY&}bouqY?CK-4wkx6adye-{eH^CCY4+CA`-)14kPNE!PbXPzCSw3lD`>e}6g?V#r7BhR@MxL2Ti6W45%Rk@#Z2D6)8jJ68Zf5^Xg@k+S7Zg-lT5+Pj-W>{R%7r*UKqDZuXEn3>1s*>>8f)p7r12T$CC*^6gWfgwnzb^tDYC~VJ6D>1-BjnIL$YFGW4|DK(dpm0F5)eCUJh(kGhSQ|`=oaOao$zpYeA@GAo4wVhkk>(UXYMyKAu<cc`L%M4+0m~4Hc~)rs<O*f>VQU<qaX9tmTCu9F4B+ZP3LzV$m3#->^~5Qg2P6l0nB<Yt;qf1)AIC0AyutB|NDLvlFL2!axTzoM0rQ3F8_B*G4h9&-*f2Fv4q@bl=QEfvQwTRr<3uCU3|Y9`yCZ8n2NSyNpD5E`h>Ku)DqP(~Y>0}UhxB;JwrV|-=ZK9UPhF9&wCPLDYF)mqQK!);6&#L@hc2~+iGdni5>g;^<6_GQdBtwM0Pc#~?V0EnU?|X?F3P#%oFLHQPiSz$gm-Q|KrW{+2rCi?AecCR!ZBys%x^D^JOte=-6wm7ZiUX0xLhHC=J!&GNhSnDL_r+-dRhv9a*K-Zx)IiS#0>A4jnYju_N)XohCTtFiLKRl=SXdm(RFDH-4$5rL?$4wAfT#&zHBwn*o0~m?(X*zDf|~phB7jALd@0A2{0@&{N2AZUUK!mXFaQwRwgJ&WdmAFIkRB5FF9?FHHJM&`6QXdI}3s?1%pNZhH2lIG8G1b3-MKV-hg=egu63tFpwDcIrren#47d2ASh9pK=t29{R)RU^t6?mYz-|xE}7^c2O(|ql(|^ozLvS>g*T9irq6McuQH>0wRfV2AO}?wL#UZk*!VArJsXDlt<SI<ar^Y4UBs~_H4-;qI=?Z<O+lo-Am>i^d&tm>laKQp0D3_xC3kEl*a*cm9r5Bviwm9~p2!@_P6@eE()ng;wXeT7Y7m>im&p%~=HbY3W|LWva$ZpYIcJu3e}q_X@8E;2WHm)vqnmKBZ#qPPgt|UG{^h$1qA3iYKZ~Mn{^u7vvsan-a3a4fn||y6kkTDI5+xTbF`UACI-`5?XzNOoLg6Jh2%yDp;M`ZYlbR9lzsP=kkeRv1_!)xDF`hhyn_tX)-Y}$s?`3C)SHHEyT->@;jlj~;T`)o%E14^~>_O-2cKWH2tO<+?U;2%KmVz9Ej~}!1Snk>L2GjfrP0N%R0>Q;n^dM9s8GuD=xmsjciHdg#5*!MR??P1Q*DyefTCp<7x$~B-j0-5c<*M`b1o4OE`J!76@VakkN9<o0Wkhvzp7l~C1yF#_9CIh#l83&`J2c>Z6M;q0g<Mgyh_OFaVx|C_OXU3t93Fy(m73V&Xeqp>BIHUnrB^*^t0qksRzAY!gm51XA)^j++egf(qvH&4z?}gNb=YRNPN@?C0i!Hoz4TtbEWwo8fnlT7pk%hW?@<FT)$qRlLHZs#$erHD-qGHOX^{0Ue@TPAK=@6|tW-uVaI5%sad%y6*{bsvRdAofEB5igxUFZM_SK+um%6-DW*gw?(*dVrxL-kACje@`!~c^SrSf1T=mM)^(&KMzvFZu`467#B;)@=1m5kP9wSBp;QE;7waMT}1(nYMRx0~p?kxFmbLubm}*a26!T!9H_>k$3DdMVB{tNW5Fz=mnVc&UW#`!{G1(m19X*fv|8QV>Y^aW$c5ef9NCDit8VgwP}~7&Uhl97P5K>Er$!7{^#KG4|5WmX<7&r(4e`^mW4@k*aB|uEQ`)_`M;HrJo0rB+{0F_rnlWLbIxIvjbyDNWf_*;I=01YwgRFbkc*oVasIY#bLK~TB($%aL!tHxKar=Ne<UjV>K{=YA@|7b>j6&OD=!WlOI?NV<Ju6BEg}oBywKbmkN%kasJU0xPF5&_hZ2_py%Iu)+ws5CCCf3%^#^eLmxZZTlhny1<CFK@<TOCe19hV4_;i47zuHro7uMZw>Cc_GA2-dmlV#jS{;jUY<m{%JtYU)YVLzr+8og6`V*bZ5$D_m%1CW%MQ5+W;!w#g;Bvzo$gbO7pb*)b8IM4v7=;eu0d&RQ5g;CfjVuNo^3x|)g@j#;((MR1trgUDg$+-GdLC*ZQsvIw$t2mSm<r-*==#l5aK-+CZIrz&`)>e@3bLKXHwyq=_lS-fA%z9B^MLvk%pgl4#^}q|BP_vSSF7?jX|AGVCS<J)DVdX=&SN6ch#<JhDUj3^(b=1u#FiAdt3!o!;qM@tboGLVTXJZ#yQuWiQkEpIhzJzU&_b`)$}l=_SxZZw#(d-4tt1oCtFvQgr-bMP;12_VFdH6guHDAK8c%({(j=s}5Wl=c-t8|UDDmVznTQbFl`z}HOAx#*ma}Urts&6w(~Fev>*qhF?`Sc7y%Z;Q|Lg>*lPc6rsYJJ0`OQB!Td?1ns&KS|u8Ljts8Hl5z!>tFUykuBXC#WWwd1(CEK&2YoJm=qi%nFm7ySAbw^o4Lad2MM{t?g=`E)>M6@cg+R6DOavdaCpMthiSn1IJcGmiD465ZBTD5XGi^HV3aX2nv2t*u<M7H2U@e$^27CUivMbD5G`e=Ai3t$5+fRhe>`gp9OdRGj2TTzU<N)rt{fS+|zG33q5^a*><SMXR8133<r#r-r2me^y+H0Im67ahX#D*Au*SShmjfSrLCdaNYBl(AxGawA#KmwBj4cfqm6<#-}>23zO79RV0fLKp#52^X0T^`StX}?g2g!omgm<UNyu6U-`N?aaX<96!@aPY{qlGB(?8|C;~NAe_6vPC+zMkn_Tr8cYY{0KFys$U6(3fw0&vpqek(RD1DH3P|qgYg`~`YY(X;&X@6p$#u{^Nhke9b<aekFTUEi@Ob}+WiPj4@!ZcjO#q`nSd>mfWdl}p-G{eU=b3a(pU{T960OpV*<k4q6c@U63KIwIV?{zd~_X}4W0p08b`v(bfg~oySx2sVCMH|Xf%Wwmi<^dnQDWNo{bWvtVJjNi0SrTH#0|9S{LST+td%{7h(<lbimUf*7b!&T4e_ZGbR#uj{4wa!%QCD)Rp~<cPW<3jYy%Z$UwCS1kFHVb62W>6|7rJLK*%l`{-lgh47X!DBME%p6TNMcuV8b?Qww(g*7iqV-;{bE`1Z=x$MUy3x^-PxAKjMnNU=NvWNbZ8>hArLz*vF)F#mE$r=FW~cPDgM+htZo`WDG0qVti?aZRwXE9myZE@P%V97g1ojES_V77H5RN8m00#8*+*;miE0IUvN*82F{2xL1Mw;(%^*imk^>8))qUI^ey9tR2k&Foh0eO_CX@4mk}40Q6-+P0O&s1k3<u?r@lhzj9@K)t03-sD#F)5_vNScjUESSSNp(;KZ_(Fexfwox~+ra)Lgf&fEv9VpimAL+8`$Ro-KL-1M$r=^G+4|HsR>|i`~<6)fJ;JnE*dI&f675;-#Z0MD(85rBdePm?5$9z}us>RmfzZ6lrY+OQe=3f5>Kq4zVVutq7On-b5*i+AQ-S<e<TXNc%xFVF<QrS=P{BYU%bx^Ln7&%Y@@o&BEY78|IdyruLD!(1Qn%-Y83GTGEN)@ndPQ+Q$N^@6HW>|Dq;A7{CdKJyc{3dxyjrO0n1>3VPXkwrf#|aDaxe;#lc&zRqc*@oGSJKWVD5o-g3rEd1GYmD+^neJ7G{T+7N?o+*Bio2t$#;)sK;xcb=>J6v}jqrqj7t?jKKptr+6ZJ;%dO%v;Y@7u*e_P2^;EZv@(ICy(y9MKrS_Jg9@cx9XsT=kmMPBxPWy6C|Kc8LK9W+1Eu$c=knigp&p`ZFC)Ks6G80c9vF-NJCrE3B4`!v(154{SMekrw}8zIXNRApO*i(TOC>YgYevUH<O_du0d5xz2O0m0qDtKctrD`(S6h*y-K>mtFHPm43y>!GbRm;a8q4M+$M{f954U56U&F-*aU(9-CGq(5EF6%Yo7qF*|_M=2#(Y05twHk{~|U@W5N<Gl<kO;VSpIS2?#D<}H|ilCioR^k2-b4YtVe0p`>-&0^ioga6Qg4+H0`KcWHR-FV_&3NNC{B}K>3IEs_jG<tDJp1+Q*R+Oc%(gAh+78<%{f^E%WVYFaAum8XD=cx64$b;3$qe&K6U3JJNLZi^xy`mK{wQ!wU-OeQ0fzSB&8r=TMzef0`P*5ED|NdoFyXHj=OWQJTAXC#Yk~q@Qu__3`-FE`?+spK3?(*Q82&KqJSgsF9qVHKaSMXbYeVwFQVe24SPnN3aj~ZYeaqzp!bVYtw(JDtsd}9V^Um1~w?$A1w>Iwika3Z!&%|i30$3#@97gB50I~EC?oU8F^n4{iviSIhAc2BGi9iO(gE$3BwrpIK5gNGSN{osTk;Hc|3(FDW}57M%p9PS?~ab`~@F~Gm(k?M4;&~`;xo^UEs69%`0OHLI=NZ20x%L+u0U+e%zYhvZZ0ekM{lq7$($!ER{r6st(MOW!~b_<@h2K3mXT9DoZ#H&G72R+pfyP%5ZO;Dzj*^RsMrWn)SELtV_l&>vxN5~}9VzHIep*N*vLT#f9%3}1Nh6)qwCv)7@w~k`!lyXOfb%po{s2<ega7hi`!8cT2O;abCp87iPSCSF9L9P91A#^I`<rl`~0<_?EjSoN1=aMPy%cruPiF7Zq+Jat{<d@7Z2ybV$HDNx1>k~U6HvuSdvKMvaygdty8fK2mO(Bk=alNRBM{iP2s3(8vGp;@pHa*)cM-)gJI~LID?SQV`p~-sIuUw$pf8ew+nUMf%Dm}{mZHI@JOYF7SDt{OmB6d{R@7w{zxv<U^$~g<DbSYoYI{rCY5dru*1F3#4t}YI)%pP6)a}{epjJ4`isI)K%-}jd-T399FV_vZ5?<dRX^Q<T;RW<c9T;}l2*v#oBQ)l)Tf3#V_=b6s9M_@ogv0ARd2dF;41jDd`v|XNWB*S3UJfp%wWxnQetT{cf*z0sx{Vz3=86-y`2nZ`#QaxbN6;jWRC6L%bPdN1FRB+XcXAfDdwe6o3baLz1`z|>IpJ`%G+SfYTXM=Q5=!s|fOe5CCb0NKRdFF2FZDn@rfqZhK^7=Gf59~|exG~A}t@0}-&0~QBp4IbYc6l-x<OaHg$Oq%JzC~e_g)EXmLKwOm@-d+NOj1I&d|pwSD$XdmiODRpe7zzErlLwjmbKe@leefB)P~q+_^N!A>Pys_OM~^Bf0{G?MlN2VmtoB>j>lUtO(iCj&=wQ=W%bwA9PDyrN&_n1;3z=wiiq1R&ncK{dcv*eK3%d%<e6xXd9<If-=YS4_HW!A0sd9wU8@qz^et=yVfNC>-dw>gxhZ30&O|nkCNu<e0&@b70`z5UZ6PFW-x*;sy^sBIY^>?D*X?aOO%wH#zF_0@soAE|`>A%w1Bi!ao9!*Dr&=BDTD7*ituQokZP<gYjLL)Punh*zhl;P5jte?$shOs=l6FrAlR_EEr%^LB+&hUxBg9WQ9Zb?^kY?{Amvmhc%szWFi)0v>Nu235N}pvqv-}Mc;dDr!Cw1R)p%A4MHO>3iPCUs=)jRK0=frOBl+|L1DMcshe^S%^`FOJSakbdqiAqXRYB8N52%YxQryfsyE!S3hr=--^>B?y>hETOmj3=EmM3YH3>NO6uB8qiJDCa!s4>y^-BtwB5`7<L!lr1OSr#EZT;)eVop*V!kNw~H3Rr$)BDH=YK-hCx?)lsZ*+QAHb&(XFqOBXg7aYI&xIyzeJh@L}o;CD$~$RIIU0HSG*tA)VsCoJow?vbIVYWXxbdnN^t2k3myfy*BNY(OBxJ45&f39Q~;eR_RVov-V|4o3Rre9mvhCx|&1ELG@H!Rqq{nwyro2gftL7J4`yt-i<OY1Lydb?LFV|6{-Y6z1wf547!T_FVPnyTlXH%4AY>Jk#;|7OVno`!XGOExfqinlrg$fwOYvWYBzZ8!i~_DqtC8p-IM9?h;F<%AKmZz`%lxWgj}c=R5F#ed=}Ir>Nrz{TSkUaU?krL?e5mXh$;EgCs+txaDv<cU<Vn<N-)_kd`M93zp-=+EBrx5REWkt9%EslZ!ygDL(>dMBa(c$ZT1sj1UA`PBQ|T5)Wr%HM0jt^qiT*$;*5wkh1Y<ZwJN9$2UHZ$wzC*22a3c4dWbIyR;kIS;#F`2++M{M_L-O2!;#?XdR@Aiq}z5@jwkyoCa9&v(g*qM+i$ZFl!q04gmpVq=>T~a+@;NSY-Ms@#}exEpZ<W1hPQ4fGnD3NmW-~L9aSsC1tF8fC2LJU=7fq)b4e>j>@|hr$m;jyFvyI3CoU-%;R~0ABge#IPq$bg$0G;Bn>&svX(ORs9;AP=o2fEX^}N#B!7+5VTl!7Cra5mC(2rhJF;P?t*n%E$?R#6TcG6OppScyHkQ{eOPi3i)IvfAQ6xwjB*@qo*!683Y-)<va`Rn&wvgZy39dmxdur1%sp9Q!Mw;GE!btniGud5E8gNF7BLXvSFc=r$qLQnRHoAR`z1~)*Yky|dC4bbGDwhYBf48EsQ6q^PF=8HRKK`!R=xIr-!?N0x7KVk**1t4sKF~E}NaF)_JEvb)TM!L14Q_aM1h#yM(I5EJ(DVocPZxDYR&`~6t*lSoIo(#8<2!}?tS>1hnMO@%{Wt4W=bKl0HPUm&NxcmY9HjQkMMA1j+ZOH`qWtP4+Y}=i3{AEAV;G*`Il*n?#loS!i)N+V#;2}ViHKS4%S*+0ErgQ%`Y-bwHJorloX@H%X{BuSw-ZZY<#hcm#ksC^RI~q+3pp%TRDw$233EHAb=nehVqSW3+80h^SuvON=ZqK)z(wpyXG=<_ypcvcXQVe)Ngw{nE2XToPbo>`WvQq?{)`w!^^{MYgz-VP>&=~w${XFwp4)q1Nu5`EXS4Lq`e@X(X~eZ)J$)nN5@RJ)sa(i+AZeaP)2?N;$Pqb0@P3pL$|AgGO}5dtKVm`xdu8=RVq&Kob;3^6#Q#nxjHypkQVJ@sSNa!AiDg?$Q4>so<=g<^qH$16{KO<tVbcr@CM%xUllc0;(y8J*J+}UnTPi`}w{BE)MpoQx8WTlK#`uL;$uPjDgHS<$00KcMha-B_G{P=ScjanV&(1?gXqI{l(egfoKul%{l_jukg>W88EvX6diZpE4a)PAS;tA%eNe{;)#)Slu%KuAkym8Kq)q3GW&g4!ele4yw<qb~Mx-}iIF)rM-^erw67BZxPK5C!aN-#jPL-hmAl2C*P-Z_Fl@VpWI^$W`ds2Ct&&@q@XsbBX4)lbe`+Bp};mF3We(^2IjeK>|kl4=oI56`@FzBHQ<2jURPgUB7<plE0geud)Zy0|<jGE_wPkV6(r|7Uu<n|?r{n*o6?j>hM6aXR>?!*d|Ub#X2xvPa_+8V~f*xW~#M&%_7j86iF(OKu#IESWvs{GUnoY1UJMpO*4c(#mQZemo@lB+Ig{PkcHCJ0S(p@6b4AhnFzbgtn3uVcz8qh<MzU^7~*U>3uR1MyepliYB;^b3(pAsUc{>rGGweDrqw9;NQV#hnqhhFYA9`Y#Jear2mT#CVxI1JT-n()kQF_fiQSiDise#@?h|aNIQ5y#7S~SI-tjaCj2wuo{1cRJ{SN1nD_(G$1}*PNT_T><9laLJs%JrPj)%eO1@lO+tZtJDD{I?lwq1tdadMD%vz{Mh)XUxL^F1Pgn_aLR5Lk}c`(s4){M)=<MFgdPEnLwgTq7UV2*FTe0fwkeqS4GgJF$xdAm(?U79_z^oRi&gA?*f-c+bqK?#PrT2)zHl0<G>udDUu=WDzxSZO})dY66aau0TgLz4m2f+$ddpn|q67r)?bL?ID=Df!Szm{Jh(#!Zv%nEaZ;t_@v>{Nv}3Xhp4?UNY|Iwy!k`o6V-(y9^P<2uew7^2w>u*m<TSNA46HqrKYbXc4EA`MAo`Do4RXd2$)!pB5VTbq?=(9b6o&*TIKPCvSSQ33c^sRayRs1a`7lC{z;OmV*P?Y+8u=&^S8B%|&xy3fl$(iM+znuItKfWi)0HneVdV1z|<^yszn@rjb8H_0s4;%8+|jl=o60@SPlzOj$YHDP(A}&QReV^@ffI#*#|QYqi*M9IT49Up0<jRW-rom!y)9NaMPwY;79J1@oohu&|&|TFxHa0S~atU2*b{N=|aOCc`gDUtIOCNFjSzuIsw4(1j=SleA5S8`#cj57FAa&a6nzG_#_?_<2JagUcFRQ6a(v3Wf?4C@dV{7$y{Gige^%zpHmo_P@I|=wrPl&0V>e1=aR^d|FVHsk>gccV>8{Ki{V1cIq26eQdX<<MgTdl-7Ikc_&EHyvQdaC?G_DuAw1Cq{u|Az4^`verE>xtekCrv>2nUwan7dTC=!vD~Hw^Ma6wdDJ5b8#f1ON77(JvWd{+}Z!_nN#t<1TCrP?T-$x9keM-iBC!|j7bAtDD|9Gl#gcO0F?d|YM_aa<`X_rYTU_#OIhXsnpFn#I%!2FRM#7Fv2DE%PJ<3x*y8f;*J1(U5;Qv7r3w|}d9T_=6m8gJ>WHoCZFrLM(9%rql-I<uN1CW6?krq<+_&X{pA->s7SN$YPS=5{{%L`ul-%sTIss7=ubN?qKQ!V~oo|1U8qETzZa`ChhdjAyOW{fMMks6^PgDG~q#0CWJeFaQ`F5eVe*XgC;)WJw%qepJH963UN-h@nbAltLnkg&cu~5kwdO0D{3lfB@TbaI-Z#POQl>Y?2KUzX8q|2ayjmy`qP9QwJ0n243`t7Ad?)G62O@nN_)(6<4xQR}4PPMvhe>`gjO)4?{m3ILLr4x}uQbmn@F_8kAHPmIU1P=;pV8odbkes?!}3kAN8=v5`udoe%oCHSUZ>vm1^^cl-Ra|B@f)PfAC4Sj~tup{)l3m+k!=_~D7Tffdc=dQdTL^___utN>ro`iG3@(+l&dcU*%`<$(H4-W6$#Ajs`GOi}>%DLG7F{9yX|TV}*;CL^Xg#rA9%Qk)xxk@6e`DaGpCD=x{IL=AeSu09EkN`5gm`d}Qm=A4(<UMMwveS@ctKbpmbRa_9%!Y46OuBC|OlNP`OrU;zMhWG7`qje9klVS>$I1HNc>(*VyxkC>=VoJ_W<{xZ@1!F5{bfLN?h)@&Yrjcp@nqMg<05jYNVHWV#U`q&zEH}TkQmO|f^M`;$t~OT!dv0!UcVQ+FG&68*W}%`8)8J{j8VIz|j@KOeqdg`p2*M))UbmSU;~6Cr`uu}TLdg{9Fc?gqZqQ_cvJ%~H1od7vo=Do8Lb^Y#ba%pt&|1MO`D~sAEFUao(shNRu7|{4z$eqlwcjZeKkY%-b_8VC_-@b=Qfzl_!zigTPsmr~74_yF1!6TMpt>Cdoh)E5M-lk3cR~{t3PQ%wAaKSz2T3DmNHqx?%~HlOK{Jk`Q*YxlH3DC$E*5Sk#1ew4Ro3C-3yMtkN*ioR@mH^t4PqKFMPqHT743XM|Hx-mxXy-HD;=Uwi@nyB=GFom(B5tUxx)Ws7*%O_3nnU$s5u<hr{hpm5j@uYOEH_moxARx`=!CM3Q%EgbQ%pA2N>2&rzTQ+b~skB<wC*dD!>WkCJa!kl3~LLtDPgS3X!C}*crWD$Y!bEX3Ik|#B+2Ps|mBe0ZF0-ark!{6Lhu#T|<T0eh@We4i)#GFYQ)Ct)Q5CYv@IP009Z%!?xXMALaobh39Z7wdF79mzRSd;yKatOua+H2HwA5CYcVWO=wnV%VE3`eOC8`3l4Cc9>_Q5E!;P5rh63mTO)$h&GgrVK*FZ$H0|5Gf><;G%ypv43_nSYq-p^HQR`bk$<ruGbAv^iT_%@*%6A3%%Y4<t6Ds&$NJqX2zGZNs7=r0;RzY;9Gu6<&snPh#9S~|U*C0WeYZ;Ans?aYjs94>}%R*~~1c|=j8|g1aPBNMcaxp*9Gy_Q^EeFw8{Ji8BYmzR2e8-D!OXj2NrJ&Ec3Fp^YV;E!b5&?xJTcm$rRv}$Vs*WZ%Ke?QLPEo!8c^(}xmi@)amUgP&fzeeYv{_llODuY1A5LcYQm+Zbq3?K{4GWBIf?odqHcENcD#hFp6wQaa`LXsmmgg4reDagtu#A0Fvmztvw2dF)t(%5WM*^H_+)m;iev}S)R@hpgB#>@06g&m5!^ciK+crYymh3>>!)qZMa~oKiNT1~#1sd}>z{B2E@h^ZD7+D}?8CFEt@#YkPS)mDy6sk%Q5<aj;zn`}06l-dqYKeq<07P9QZ!|1vSB$mPi6A0G(GB}Zy_!@MQ6nee=+Pp;py7G;n++>ZQ*sA-r6ROQk@1u{qiP51T4x$zAP^~C(#&HLu<-2JbPv`fUBD`+Yp8O5md`uQ9-aNoc;@w0`y>3YLI1EqQXQ{Jp6=H}Ph;yJ(X)nZ?4%n}Qq;HlXcyku2MHSQ1$Y$VN5BNFGyfaPa0GFB{@^uKs|mibW105Hj`;t|fG#nOhqvNQRS*%-Zvfj|<;Z>-+((<2rRk+Gky$FbQJ33hP^}4l%VyOw5|oZkRO`QhhX81Q@)DM0alDS7F$~5Iv{GY`JwnJ0V+*>#T}YO>(Y_e-@FjNPYX#T?o(@c6Q(@+$MkazZ#BfTvPmqsxU!*~s*<yN$Vgq$8f2#wG7M)ZF!&>R<_{3^Cd6UusDQ6f#d9`DdMo&+XJOZ?&ai+uD0a#U24zT=y?9h6`FkrkD##C!kZp1!vw8=4^TdZ*qrW5<h^1q|$Xl;5)e{shJ<VdjnXP6?rSATY2qE`5XCz%pDE(PvY1LFk6_z>HzMNGh~(A0cKJ+>b@YXS<|TmURtv{CL9l2|+AS>=YiXz<u$V%Ph5!(&ZfT+qccRV|80%+`sZ^x{nVU8I4~5|yU*!!VH^Ptc=K+L-d0TL@m~gctEQH6_r*kru2=hTG)!x{?;0psE~;(bymX!42d4*FY=!&mDJgWiGLs0ZfU!y&>oCQ}|rCL^4u_MFK0JI<Hu546*)FuBaVW0#Fecs0Yy$Vv^Z!ptkBmin*Evoet{fI=}{>MI>q(V4-5xF(_%oB*^n*+vyePf7W7D9@}K99E!}4&~d6BWk{`l7LpcnG0^mHsb^q&UJ#R;1VVk1ZGe$a?_DZNv2u_nnsG_&AuY5WFZ~Axunie^4&(GN8ynV_cpwGK5)et`|A*?P_%1*Ixo{EVXc6t(btH%@7)Nk(<$OG@B@~y#9i?4j<eVC01+YiJ+K)te?uS~7js~mCJOH8+xj0J;H2Wz%jWQ-%{X;>VU6n^i1bMxsOv<J;d`e6njJP<V{pta=%V=#9I!=MX+#B_C+(6(M=^CIEUq6tneZuQ!4jmG*)g^GVf&&tSn~u#}E0=DA5Gi4S+s`PBIzYAN<FX0{=B<%m@>I2m&H#b%o@?@CUYmz}r&GKIQy1wJP_fziT@YXcGU66w^oVVZ1(t?W0gwc?PY_fKSA|VkLG0(Zg1n%6y58`<FI*8UGy8@=&-5aZH(xfp^xk(`U>ESh5kSj_m5l6sB@<l6>Cjuj)O{e?0`6fvONSZ|h6&ieJSYz~?0;dZ5#hbDz{HNqliPub=d?1TU=^lo7iA+_hxfphojS)f31X=iqC0dKvpOxAx7$(lTH!S@re-*Ps!mGHz78x<lG7j2AepNN$<X=NQbk(nyqDwK3eT4afrSjyQ6<?wiy#Gly$`yYr|ljO<P=~3K<pvlSGvfY9)!{F&4G-vuvlJN*Tp2afd>Eg8Pq7p%oc;T!>f9Dgo9~#J2CxQ?8_q4FWf(c!ELDv@_L|YI~1W(+eTTXIF3?9{^Pf(Et*%*L@3V{oIG5W+)W>G7<%4CoOLJ#8%ALMiY?ZtS~;t5cs9{G$j4Jd#GaOoIS6V$H&h~10QimAh0BMK4?*@TOC6^J6)n21iiw7)V-KDLx7BPHnubEZxoXoweuJ-?_0So-mMHhiyKV`wxWcGlXKOG2Iv+{BuL1``c~|g+W6H;lY#X8YpWRfEH8;AlMk92=8ZvR5Po1O|*jWOK`9+-7<<&XsD|-Zc$~Z@*LXwZhf_#L&GIPJ2K<p7vct8pAUbxFm(keMPX6@=q*JGX>wvD)C<wG#T*0+j!enWTMC;0&m`5>%?-Ax?n;_KZ07al%#hU(VoQjqUeRaB}p$1$^ejM@O!#0iY%YUOl{hgGZ}%$FPEiIByM8?E{O<vH&Xc#`}o2!aNf<^A#3s?%z-#j$3<1lY-k<*befXZRk}D{|^ds`tM-g}9uWA&$^XAamP$eH+MwVDAE=p@dib{;w}Vg=PY{?l)k#j`Lm#o@hGqpr^MV@}dC~LN%9U*#~M7q%<GUmQxCCa&%0gLm0Xnsdi-zAOz~G5bY<FN1DG<;wRJFp+t~TkF4e}@-<YlR6I6a9IBTw#kh@xzlroSTo4`lrJa9=3vF;H8NhVfbzK3ed)Tk0-8bFWiZR&0vec$WrZu;Z1+T?`c4N0sCp_loXJ^s^(R*fsp)?B_6C^+%I_cL)@reA@G0m2vQdxV3TvbbnvkZW_DmFohZVvaV+;RT~Z|tJr@{<@sh<o`@&eV8sW_?-)jB@}_PfMxHnO^i|-XnEwrDEs9*7R!>XSH#cGdi?(LliMD8?;J${I;}ET7iUiz@FNk2Yj*$y2?hr2opQu6?pMZTc%ctgyJzxvSS1$_!nB9Ce<n|p@`5>_23Y9lLn`u4$Q9*K}hIuZMBc&9IfzN$4iycWU}6mKxWJ*jV}JN0hK^!=cK)nCcldwB8(m`<fHvxu11f?cUd=Lj2)-NMGx(Z(6L9kJej7qYEl#PPi`|R?yu6;OS6p-?=#V<rcxI+{}k-$5$0Z$GQ9vO6Q9{DJi?iO&NTF?<w7b?3L7$v{bX2s$AG3l1uKe`5UGbLZN7TgnE)x$fxL^3b4KLfLs>g_A~`7zTS#OdD-K*Z8Q}aYnF)Y~Ii7@tv-5IZD0$|JM0YI{{(YkZ^J{iuNaFMO1`ad!M`c2vlTHkQ1-9j`xJv&fz)BVd9qkkrE|Y|rS!aQ;TB!k2+U5EmoWRtf<|9B@GeN%Xa3TE_VH5D<3qL>lpvD9Qr$`|NzVntRXJDO1>QR%=R=kN12HTSD7I`+ad+eyGZ(3c>b5(8^ft}a(g%0Nk1^7P);@6Q|R!nx{+;=bmV*H}gvXb07hU1m#(mGJ$=J4T5-JBX&EvZ2`G?dB-r=<_k_cJvk>wNMHBZHJ%A8+ZWZVCfE=_li+laV^ZfMAUTV`{Yq(KnnkW(_SgH|6}6qx^`_ZfwYl{SrMBNAVb$6jNK9kjtMw%gyFH8fM>RtbXJMdYv<$dh~F13r1}5%-Bp=A1;JrEUSC*l7_<kfJ#yiMn~GjLRoywh_8uN8Lw^<1|I}*xdiIvgNyzs{uSlRgGJK0tueo$cY_fJk?rMtgW=Hf&SX5ZKcUFjfXsRCVlYp@m65~G!Kh$QW^(si4`=xO=^eui-Nj`F$(s3dMnVM8i9GCv?Eb@xMOWdnC7d+^ooz3IP-tl4or@dIV1~xyhfJ?28yhXc<;BAm?Xh#KS8)xNTBomCQbC@2lbxt=(ovGhO)T(e8W>|I8!roW=+uW1ns^!EHjqY2^^ptrn1n)l>kR^4Hk`kyF=H8(JUl*|AbW3#Xa!I(S@f3YP}7nrBrCgd>F7);YJe9$^GYz=e@X_jBM`636e8$cN)zL2iSBofM&_g$RIU@9bYF0=PUXywZXLOsz}yN$Z?F*;+uWi02l@d<oU)?<T;RFArefpAEh9q;&`NY`m~%EUNeI9mshaJs=sYyx0Oh_@nEVu@5fU{EoeoY@20)M%g|h2ZkrQ3jnlKb&k0ZUkq5r61f?&C_F}_eD&tqw?9ffUN;W&01u|1~GmCOsHh5Y0J`FHiGdb~(EAu0OHO>=k@Mksat+#-4mefJq9FJ?*I7}BACC-b0z=ajk~PbA1G0L{_^fH&+O%Usde0{meTd6r%{0p+;wx(r!D+?QG<q*7&uPfrM<<EA<2AVCn?<tWC&PzExq$E(pO+RZGBXPtsi#?wYBvA6Gj$l&VX5{azB#vdOb9Et<4nMe@=#SQpaXrfzm%9hS7(DGMM=b6WokN`<Q|Dv@uv}EZ!pl%GFw%;@*6m!-cl_bO?r$O1@PMracDH8#_-&9Z{M@f$%A=0tfBdw9yeAey82-Bj8ECV<TCX7Oon{(uSAIB_Z<{fHKIMy|a9#1fe?fx-3t1hg~7CKesdK1Qeg{gRJ$)yKI$-?Q^H4O|1T28`D2QTXiOvU(-X@vxjTrbXWFy0+1e!st+b@gEPTA_FNLxoD1HbNh7;W$y$mKuE+Ta8OY$Av+2(w45bjI*!R&`bl1qgORzXj6SJ5EhPqy|+dWR*2sKMf%(`{=K%L(>pu_Cf(?~M=`z!>Z!`!G$YArUl51LZ<91S{X`tJI27lDB6rPKY1rF2fDAx_2Vlqec+B{L<A}Ki0R$#lxVQL1#Q|RZM|8~3cUr&sbiAlGV8zwX6R1-Zwz-IL-*8P*@sU4*XI4NHuVk;b-ByCvRMHA(wI;Ilj{@a#`0Gd^D^A28YO_zwc7r#j60)nvF@bHX{*R6$ot!$RE=TDzRrb?!u2>Y(q^2&*a1De>fgJ*&tY4mm?`!zCVMvQ-XD!p^@hvl7N`6zW)Zw2$96@@RGHr<1JB3o7ComEaf9oLPy;1z6*F!bnJL(nK|9nkdC~GVhe3*tUV~1q7?jf-TwnTdAvpk-eUX5dk`0p_!`A1x3vuxo>gd&%#ft#7dzlL8#M`!Ti<7j`t>+};h0MFV>Pls)p-931qCr3rTzTH-TNGXGEt4qqdvLFyz2L7WV-$=q#gAn$0CK#`Pg}}6>K(h0emmuJ8%pGK9OJ=!y{rSZeWCHLCt)FlqCnc`Faa9LJcxmcZ7>4<ypcIZV)g|SfkVPHv3e+<z1Fn|UwhAl+X*#h;w4yEyx53;17`qLZokdV~)1m(UT>~TWe;VHFQ*wIxc@2zsf`=c-(7gV2(i1Y#2lEc{PkX`L#cne8AR=5Zmcl{Seb`Nz@fzOpAmE7dhA#Pgg`ggwK#j8bP$;A_yt3>e!<8nhkMq`}Q(`QJT@)!>Es!lk9@an1simYlTC6~e&OHRocMK3J1}@(UNK3ghAn*oTxsB);6sdh`PMr`{v@%|+P~m+l`W9oMBQBx+BwfX0|27ebBcJtHA;XWHv&`(DLC7nO<c-yYJI&~jM;0S)H+bCt!$KNoxc#zpcMlJxF|HNhJCiZlm#>@n=v~KCA3e|ErfQD#+T4JV3Cmf9`sM6tI-(nVI><qu@2)iiF8rS50_%u1LO@6_ISn9&n{n56@$G$=7>5fHhsB)aMhh13DUBd(e(5TGO&K>{lt3qB>z*3dSJMH*-6JBuYq@Q5Mq|IovtS<-zQ%Ra>W?u9b&P%QIHD<9jn^eX7j)@gfl*oXTKqxyE3se(K&M|d4SgjA)i5@2=>?xAF@x+lVp8cBj@|Qogyct2i>dZXwiws!!P@AB^6tKF_%ou1Zpdxnz07k<sGbmtpuVnIxxbSzQVjYVG{dtQ8orVi{+ktT(9owS*56#>&R<0Zj3tq>yY6VEJ+f5*UqXYw<xHvud=JA70d?L{w_fV0(BaanHFEF_uaX>yLk?~2dW<rI<l`4Y4J%9u60kuYhf=F--r);sthkDlIizTkmWr<C!krNPT<W#-$Z34^?$AmhSzt!<6NtKA9<j7gp7UcU5b?)HB!-4>7k=lXF&U5Ub?5@HLyu_2cCR`>3cWhK+NdnOAnhY8#hCv{x}C1vokSEm;3G5!LMJTYTiwXvyXj=mMyIIvcMocZgyz+04^xo>{Mgd_HSA;3RuXQV!pJ+EV=Bh^Iu{`4iAs16$3qn16KqjQOpgzxDCOAt7IW$*1a#AS8J77lA&cm00`rA3A~Xz;;KOuGon_LCPO}JUrO82cINon0`9qW4f&!<8SBJQC5BfUMxryAa#bMbxVMuLcdNWB;=i*TN8ND#g&OVa?gA<xU*nxLdjiz1>fs-m<1VcQ3DR6q#mN(x4Pgq;O4Fo%s5uP6<W1JA|tRUcfm5a$+_$t-eS`|TaxZQ9LTrv@>d2kVpr7~pUkR#)LXS?YDA3jj<w8LTLX&N0+fS@+e%++QuJZKaVaFrghtk9nz44Fjh!a(uahjf#YDgB9<@=yY0Losnmm5~{-J}X8G6pb7dR)$)HH&>8TXhAJc7P%L~QmX@y4!oC6p`sN-krd4A#Y=J-9JAckI-hz{vt<Kz49qc{MWo9}P-18%qY`qO0FTyFLsM7aWw%Dc9A0b37Uh8bGCSN}JU>}#;Z<H~<4>9uzbDjgy~cS9c2#7|8NLt<T`K2<`sXxE_CV-%!p?1G$bz^S<J^ufdu1xwb{eY)i})utwBP$&=bat}@B-AOHYg95B30>PeL~mbgoc6d7RaskKK1Z<3z2K*HNfM=AZyMQ^nlf|!TfQWIXf<B)nmfts#W+O$^I8G0`95jz-3m%jeKR9!n5Gh5LKdu&0;_iy7H6`zm{rBT=n4k5gEq4sjVB37@K0V7ZTAdySkiZ*>bSKs%|a5P}<$ymI>&WZ4xB{R23GD>A-J<_AoSZb_}7u#|KtpI!}YV?$kWtDjwc@%8Mvtvv;x7<s!-mi+qcyi!cs8FfmaTz~3XuOqr-mW9SkOx<F`nNWxfK6BxN;hJyx~(M`doyoy4WBL(4uzY;>@6rseLW^&O!rEj~5-Po@!2y=C0aj3Kb`{_;d6!`2F&at8r<fL;>H+|hPsWD@U{I0gBx<BpxEkGUP*DgQ?0%zR@sPN`*8mHVwx;>ykrWect-?jn~#nH`3RV~T^BI4L6tTXHZ<ug~AO8r(*2|PF!=;2{y!7NmjM2KI5415Sw;^N6>Xd_}ldR74GF^naX6dfB}IapHr@#sh7D;|3$zOwG!4AIfRP>__SuRr)g_;=<}3`7kGvkB3RzST}mtM;!otj(vgp)S&vvYhs?R1D%#rCN|u(Kk&|t_tvpzQX6I^G07mM$VF%{<cjO+~E_<A1HvNN2C{zR4DdYXG#dB|AD5I<x@=1^h^VtZ4`N1o(A9tnj1U4&t;W1-i`fNSSk6_<T;mrSyQ8^Mt3o@E4!%2EZnH7*(f-96A`;3O4ZRLO!wQgq^`hC1|TcbWP5*EbqEysJb02QX!rK{R#*mc`?>j0habdR(FdHJc`g=aMQQcO1A`&K`;2<i2$6rry<%g1?G(k6GyN&T5csOSZ<`2o$jYneJj2EEu|9TJtEHT9;}P-)%RCR0-s(J_Gv-xSS(ihx$nf9MjO+6cfe;45mYNN84Z{P<_M#@@ZHDFk3t=EYOxKs8H5G6?IYR5&UXU@ckeLGIc=Tf;Bu^&t<${V|f^dA(3)rEJQ|b8>RPV<og<pW*91W?G_NHbyoN8;WS4(2QN!%#mSW7(bRZCXDYRR3rsSAa0@#=ZCq|#)EA6kO^zaD-=U~(z7WFyQ`^iu)@G#S1&?@wnnXcpmPT4aQ@Y%LAH9H2_2zB3{|8yuz3i59v9t5^3z(|qwn%dc-%G;|^ODcS*5R)}ziCIAuHE|`1vg{j*YJS9|ow+#>t)ry017s6KgSK{jBalg+K&>kUIs5Cb<%^EJ3vcw;Bi-P3|@r6SyD|^c{R_chGF+ctf^#$=sbdL<htHn2&J!1&F4W})D6g#kN9@77PRFowLZ=`#$G1Jcy`7vHkL@ss_^ldH1@tHU-2c=|_2m;dxEMjai)~#^L1Z=7Kum1zW91_+Sr&(a9Jn=$+o6cZBW3;Q<Lg@J$D<@cf^>e((B?A$qXe~@NoW4{O2>3F4y`|qJ!AD2Zhf+3Pp7^dm(;izCauHY2nz^@>xfwX)+{fLwn7z>CYlB_TwtGRRQn7g89QmQc^~58}a<M3c4Dcws4Yw?LSio2s9}8xY_u9mTYgk`U32Q##=)xPCXD8ELMffl7rk)rNeAEiDW3LMop>Jc`_7Nhpu=hIVDDY14P#d&-1d`TnZ3^{w(%b6Qi6j%Hf~oa8|1L{JN2C?gm9wL8$FS8sPEitX{J~v8Y4CT^bsno_6p28Dn6@JaAZ2RwVR<)66zSNQ@r;@jVTco$4HCHCxkSU^EM%FV>Fsg>@wYeKo_%y8hVTtgkq!e70uqqxFq%_{uZH6$%IRAjfW`q(LbuiE=TG76JcYd!G$o4DJSAP?$P7TH9=EhZDV`2?G99n~IR;TTi7~LWo75hCVb=|=$;0d~OT){HW{9UemuY#Iw%35|Rb@!c(mS@CB{uS>UgeQ?24oqcRl<aH3JC(XjlTx~B!io_-*49W&9bXb{-Cs5b*$&egZhcq^-W7{A)Ai1qyH$0vK~EPisE}UIxGKsP_I3&%!W_51la$2LbtXWI^W$>y=lyj_?=sw&m2wv`THRf$qK9Qv3-QSY&ew3su^j-0F)Q&exM#z9tvhoiN|ghlUf1Z5V}IA60sh810Ryr<$+v;K1bsAvV6j>?XHXH_1#<~v<#3ss(GmCOy!Sux6piy13WT*Cld8h<U}fj5IiKN9;GKYN(I(Y63{FMk5v%My5(CN6q;<tq1_a#eQc}%bo5F^RFzTj6`jsyl~$o7q3GsOTwc%6j^i`4*ySB7Hi66}7)L!wFuWh_5pdW2!sI+l%(5-U#2=`BeassT4O1sL{(n7r7ES{&VqlHD|L^kLhAstex;9sC7sYW)u;=9^nr5G+?B*!OS%e8R5%B56H^Cc2d>d(KQS7m|o8_XuEZz{iBm~`hVf+y)UJJE-!1Ii2r%$xU`{_+Yvn)OHg-trTif|toU-DlhzZ7H1a`<tpj#v+n5Do{WI?<1|OYp+XhU5w5F-&xoNE4o1sA2;#we?gQ1-oxe3=W~<GDNIGasSjM?0+c}kG_<t8X^^*0<lff6Ne}M7vjDJI`{9el+kIuIpbt(B=Wc0T|dCcK*jsSRktHX@y3&p0@|G2Be&+!<40nLV>D9Fyq7du=7Cg887uzJg`oBH+B^r3KVWqW(UR7Z*p|B)M2ib-1<|tVXSqyp_)O74%fC#>{P#z)*bm2oedZa?VG4%v)yhx!&!-Zv>0i&pr&YBaKx74p>!dTMY@<Xmh+-}Jx?L!Sh_OW-2NgVVopehA)!`hq8quuT|3?Lve^j9?L2L)|;Ogoa)c9c}y5Cb8@`3dT7JJu`uj-40=F72K5WdT5VWR8xQjUiO+aC{rqxI+-@}E}FHH7Tvyv}WFvVY=w#|Wif1TfQM2)~p6w?CiRXyQf^t{w&#0{H>DCnIjFTbvfbG$=jypGuS}kbfP-=5Ie4=UO@$YcVwHqz%Rq#A`Al6{vKD#~u-#*B1UkVQ%=HH;b4sk0Sa_w=^8DQ3)J?z+g3_aXd!}86kq^Gk9=K*8rzxlCW@M&Mxc_OnEQZ^@gbC0z~Vpf#PENrj8+4qpLWXQTJWO5*zyhAM-tSb{OWIB`dpZTx0#p)Xq@D6Fr0|Wmu}yxLn*ky{2MlFk%=fdsrMVK51xUM!(Bc50!mY^}Bl?yn%!=joxlg{0h!OD)H*wU^A^5!Inx<l!|C1qpQV;#vk3VTuK>4-8N#I+|+KcPknCTHVrVB$I_KTVaSB>2G`LA*B7}WGPoiiIpHG&zil&gX3^M$Mk<s-DfZFc_%`N@5dZ}4>4krFDv;@x?aSjQ^K9bZCb<zfi%q>h#ZvNQI;IE&=em}OEqG8dd_Kg2cfIQ7GYKJa9(=h<;I1?RyW>-xi<Zke#=%)3S8Lii_Ygbw^+7UN;02q<j2d8Xq6BH&BAoBXw)?SA3daYflyV#;OD7epX!*o_cMu5GhhTK`i8cRY9CDII4_k1m=w6_V*=+cXVHvm;`O!cG0WLe)iuKOFe4JGqJ%l-hMeA7mKt@yBLoz1G<anA8ZHC`%3>eOp{|$cf@(fbSvTEUNGb)jWhYWd0<W7?321uQ`>|nov^1Jy{L>jv$WYeE4i~Jt!lGghtN>cZ!J%qeD&zC?i)jhii*#3sQ@g;^PGT3jysQ?m}JZ1k$dJiBUa?>}K{iWaRFO^&H{t)WQY9zw}4H~|RFGKhKyQBK6%rW)<wlr|X7hZsw#h;B>X5x0BbvG%)+e`Pdt%pO$VD41L7_-YTadXGs!VhZmpGH$bRGSg^0zVFA7sXcLi%Em;P6)`goydyi_B{fY7ShH*k#$-2bp}?HE9|ncuv#J<1#2IgE=IObQ;ej#H)iwxfE#G)t2dK#$@wukwC(s{Q_Ff?<lEY0AlbOy!Lo9CDQ#R5i(9QfFyXBsRRGJA%VLiw;H{|Qa~*pAb|Ss;Ax`asxTlkBY@5r6DRw4ZSPVsHQc2pvJzteMJ*pnI!Y|0)_)YNZl;GFFrr|pb^nVRi7VvI9ETez(`1{Ige1I8%`9an13&C6hkUho@%c2|y$Q%~w11`El3GWNo`K)OtL_GC7ZS$JW2K0ynh1gdP@UHp{h_D;hEM77gTq;$|KJ^_mFD^Yg3U;J}66~$9P5=HvNXYk1m@lRSdKs)TSm`EUoKe9AwgNK2LB!u$>9e+Z1jR}8XyN=FTWbuOwu12`!@PBD>I$kAHN!D_Mb;6Ak#&A!0{~eGz=f{xPkow^_0n);t*b{?7**~W`^ajS(n695kjMjp{{HnYX9WSTn1DA+PGqkzMe~nUIwEf`EZ3kf8rP|M{WT!fyr|&~8P1np(39~3ul~%Uk-m%Rp`ml?(g_+2XX%6CJkNsUvF~75FbdcUbhfK#Kb&M?iY>AQJP;$USu3grw=el?3xOdxls7sFhOf3oTIi_ZVM@;`Wgu)X)~f<-O5LxA{>uL47v46zH^sWDD!!wDG{%!;m*N+=zMtg;V93J=JlW3X9<B`tjVlF5PPAuRgSH8U-OPT=TFO;Gi_1FL#mg)NU%_t`#+SfT8(75-p;^=UEgdE!+Wz@iH<yqK=w7-sJ#j50a+O)VIwR1ni-i^0#m}keN7>@*Ey}}Sdc}dO@SVg7yGyz{Ru+QyRLJ7o33ky-(x+P%(mC4@Se)<(nQWuR4P4vJUMT)v)}m&|_Q$s{X{Rxdux_t5=)AQfCAYom3#dawX%n`Ob7?qqqmSc<l!MCZ2R)(nOZHil?KhZ7bP^Y85^-eus?y2gCvgF=Ux45<{MmOcMj&%{=LvhOV~S%^hEd%=l;wIJrY8Gvyb;3`DdT>vwLRwAt&HCOlSc1ACy{!WcF-gF#-w^S2Yg-%X`m4np295>@n5|^p4PYAF39DJ+lqg!|DYU9^4=bYCu-0-aUgGeOm=YTo)GIER#go(7X7aPBMOH{vAmo}ibZXU*LjZ2RtR2C$oarE#Y-cf#D<I$4{0&6kit~%0R=+(4>cV=ZXt^P3LkWM>pN-N(|Mqn0s$BXxh_8SPg3JM_e%JwuC304VqWtA1~r>81;s-T0F@DVwc!a6;I#N{CY##{F>y2EH(5V8T%K0WOZO(UmoVQypqwDw_WbZc5v@_};=%+oAQBPSB<lqi(dg8bE4Ae+k(@3i3GhIN?1SRiC_5%rLS6oTOxQAILj`f0j+tG;yNlQ5Q@Dq@1B9`0cQVhFj{W9?|M`(mxeF}BkfO#~AbOp_&o%Go#Aw}eQ&Xc%qK#sZ%i)}EkaSF2Y1ZcqXLpPuvF<_0>B^8(_57($JGTi~Yij9;alekRjNn6^TH>{=lTH^K$nqosp@g)s(&G-iOmR-<XZUsLxcmlbHM1!e++&eXs57p6G?Cn-`SjnUT#z#*4ZlY*)A)I!dsE7s0ION%o94hGWdxp#P-0`!Kff-8g}FAuJmlJEuPwr4IRk;+1+t|*=j?7MTJ1%d2d$lSwpc5ObGExFv8-GJQoThKJe=&(v-uc}a0POFumPa0_)8+3Z8J4XUUZvT(j7>L*GR9nTe<C2={Ro)+MI#PD(<uR##>oi%ow4V9PS63#hzf|?ZY>M_KQ(6QfOUzT|jdKH4-%2Eps;Qy~u7CZkHg?Q?9L48JDr4d$3dqXidX6<4tjsk>n4M{7BO;H_*pkC;9{41;0m1n{P=Iyay-(GZ)uy2Gq?)yl26(Z!<&qHZpuY&|D*%nF35gzo4t;jUYQ;NFEevv+cg3LcXE2oub_p&;=6c9-@kdCN-@r+PGr^F4Cf<)N%S(wi>j3ljXe)>(SqPejH)D`^X9PZJ{cHo%2k-mG(y<j8oz_Eg{VXXd?3egMPUt(4gEd*{rQtUoY0Cw%Tdip0u^%OEd37;#YPyvuij;vvx){8Qo7KS|H-<xq(M4s7Pz9G1d%eHz;ZZXtmA<Ys!V5)tQdLUuzB62-cB$@v*kTCpSWVu!F!U3K#KI+^2^${!dx=66+ZmdB5{viMdt@tw}FB76}Yd%40*QCOiSs0a8MKG$bmM!v>EiiL?NqW=$)_?$z5=GMu-nF(pO8Pm1}%oH=v2^rTjc_@1|O1=c_oOl<sJTWKq|q1L#!_AJjn^4;3eD4}iDXsE07fXmB*sn1eBZ<Kue?K%^d_Qsf&J8UdFffyD2b4iWpN_GK{(wxy-H{G<GN$5>q3#xUMS1}P~64gMz11phAVF0VVd>&zczwb*pK2B8v1pysk`y5KcT1HTe#v2S=Cji%B<BDu%3T*cdg4}hY|36Bg#z@YdnQh>#ZLa;kKzKE1o2jfAI^ScKd2?i`GqP6%Z9Y};txm2%Q6%4J9%*Enzo6Kg(Da2>BtlHvypoe^hWs*v0&3_nQ5?Fxhlm@a`z#a!^zc(cNU5X*RyV&8;br0YPx%59^;8MG+f0HO*Zhs>Us>JRNgAkULfmgmd+KT6wxKGa&N0J#dz>MonJcD^2NFBVb%enr_tfzczr7a1T?5);ol~T-c<0Ex-cfyy6L9y44@{^WOE42mXa=eFflln0NV~j@gY<y;Vz8V8rh{^7*x8LL@<zaJ({@hdeJIkOurqU<*uw9n>wt$)y2C3&FPEB`hTI$|o=kc4-<hIA6?H}ZG4X+=vP#-KK7o{9G+3<r^kjV{a6s0q>8x5IaO73;Z8_N$oeN2l*kq1*@4y})S4V=Cv&s_zrZeHDUQ+F-BLAvAQU+1zwOF7Z^Gj6q6-K?j*`GYy*D4{u>e)}8dwQ-(SWf!;V8p-7MhztJv`c=AiY57e(Cs2u6yS0V4-)7JR49YW2hN?nP?4yPr10p=FXj5zPS2~~9+@4SBzOmhT~V7!DjS?~gsXhMrF17zdQc=4^AJ#i4ypq>e5BP-ADbd`N3vS7h3~st{Dp2LlXvfmK$l}IspK3f3ZdDaJ_EMNu9{Lkq+nC-vXfe4sn$S)Ikj{gZ?yT#CRZGOLQSB0xICFu^!2kD`QzvPxPN#Q4hY}P0MVJowH(FgZMP=mb7J8F`_^OEuJfnVV6D6z2ZF}l8~{9X$pG0Isz0E(X+_c<)jXx9f9Y~jxPJ6~qepnhRLb(pX%}KjpLGDbOv(0}5g$_8yYXg_LJ<xiEzB7u=$qEUQeNNVqzH-?O@AZAxKxC~Mp^(oZRh9+?Q`7cL?7c2k*`m-c+$|gs1)b|u=q{qCagdykhs44;UQ0p{fl8rpG-?$xJ#v(r>SkAnm4J%Di6HQUzCjEd4ahbKH5)MUp1}RpURyA#lY%@Cur%VIv>;opa>`bvsl?;%=AA(Zd2+9gI|2;bhzk4m(!9tfyXShYs64dU$mm>JIV|S=X5VQl_9gkgFa0>^K{@fJaj%TI^;nuyo+WE9JoP@M8gg0mY$VVEqr63nPh&mQP4ppYw>?Vl0u)=qqpqbIne)lAjAYV1i!y$9^ucER0AOSwB_fi1p9x-rvIA~4!^3?!{>03kTOeQ04&y8=;$7BHOsUrZ&b0*S5ZXW-rXPT|LzY+;3;-;(7OE^^BHC|H^ck1T!JT+;qx0^H;AsmvlzHVJBB(cLV7xg8k(S^NnSZgoO0yXQ-mHqIc9>ZOXad1h7TK|*9Sp(?m&93zT<M1Wu=j^G0ax0x$+c!1&5?re8875S8l`IG9gpY?ot%vDov<z88??dSZK=ox+oiwi!yBWATP>@@n|FB7RB2&AfxnO&~1TJmwl!opOO9;YEJ0s!(;N2;5B_^E5+-aU_t~x86bz7)MQ(dzc2&YnYf9Y1)2R=;{=pwBs$Fy2;jp@ar!eWI1b7~4KPki;?H)Ndc0|g(o<ylUJoZkq525akX(2Qbv@LJw?@9yYlPff2GD>4)e-M0f>@&L6-yNI9sDnbjm#6jKZfb&(4M+1*r3ZUl?z>#R+XvYHOqgtF=z!dWTFvbDzi1vX!h_#rVpJ+78!Lqzb(iJEgrKh>@n<lRmtFWo-(Kg83fV!Eo3=Qo|XSA_aUdY8X8XI)##bYc0ViyH8fmMqemgwR4@q!3_(!`>*?BK+06B17T|cjICP<xHDPS%cQA)(UNkN??J*?UrKU6gCp9}(ScjC47HEB|M%I6P?0n{TxgbHHA21Cw*nYXL-7x$ybd$&7HvKitOS<LYO-4t(NEj9SXi#PcInj8D8l)?`l&c@R>q93KwV4<^tO7ml`kz{=4z?X_4xqke?qn0g7YHR3_7*pNvKGtZWHaw11~~(g3f98b`1+Y3Zyg(CkR1sGJ%z5~%x<j-%C>@{8ha4G2*A_N>bR^CIf)Rbh)nZkLKKC|T#%Zr5BLJcpDhxBKSf#^Okm$tl|dg=EmFhs%V-|LlYa*PONbWilLBKO$g2|E?N1xzv5I)H^ib@G3iXSbF*qn!B1XMLOWOl8-idUN58e9&;t+gr9rZ-~C=pov)8EABEp@iCL4edAaYy&k%N<!2kzs<(7TO@O$5c3QA>5^CKEXq{HSo)1tdrjS5j4=%POvOb4J+0N;214gDmsB&RAZ4VxjeL-b5q*xvs*8oh|+$&i5M@e&Dg~^RwhMZK%7&4V-s&nI|AgC)U?5X=_!o(_I9%J%?*2Cgg1|7^m>jVhVJ}k6uS7TYlKilZGYxK>uE_s@`VQ|Vu&B)_}pYL3RUo>_iHv_a*jp?BwhHrm!0~zb>#h|fS{A#$wf6ns-B)CNd%)CkcrIq<PL+yEV~Uu+AwdcpH-Rcskv1J`1DYdBx=l1v%lF}zZ{~#a|jym00+;?u_G6G%ysMHy4=H3zauafh(xDLB9t4oW<)D3PNKL*)NLgDv6pCMQb+wjmI<tC4mPVsbX&iW>Emhy+7x>N>Py^9S{$xrpiU*);XVkh|AXGRZnjQ=@WL{1)fGb7X<CXSTm-{_a+sQ0O+;6fXk$C3R^>acQot_2ji{RcQ8Nb956IS#>zf*oR(jAO)w8xkO3ieKH?^o#`$JfTbAPZj(-8u|Tlj<0rqLDw+MH1cI=mr-Sn(3`pJJ2$`m`<Rqeh)$RV(NKJsT5i)%wmMCu2be*clOAs|b(!u8&XSW(nz4i>bH$W?vJ;V7nD2!9m0ckBppj6uexmZ+ZFJU4XpP{fle0TWSOd&X=3;?SXKLFd}=vz~=WT-(-3?XEdJgC0k`iGFh)a$EtBQ0?E`~KD73Gd2?ex`pO{<danZJXIe@Xtqb2rC>COu8E;`7J&E^!H9a`1=792AEPkzEM6fouC6NwERu-@R0IPs!HMxMOEDI57Ht%1ab`vGyMeu#nSiFzV_su7)l8mcxJcLlMJ%t;GA8(wD`s`}zCmW^vp|pLIgv^<$d2Xs1KzYrhjcNURwERrK@RC=tcxqDO`Bcp4*W;SS*onq4wa|gUIHkoS^QTwE{=AF!{?0yAjO?JH546r}<4b#OJSlmn;wC75LGJsL_(waK2ct=qq9KH)1zmjftlEdcLQ}*P2;y1id{kl)wFW>8+W2bOg$`CYj@Wsj-}rz+XaaxHHJoomF6!MQXbfn*_7NP13ETF>NYMP%FAl*{!}a1Oo~br;fA2$Vah%97n(4RF=jl2<m99Fd)+(Eh5TIS?x%Xoh<+7Dq1a@&h<pvN>X5e$mS#;2ct~0&mdK)t2ZA)wojDu05yE%YBex+G1IkwJnpR^N8S`ar;wZz5Q4TGeiE8xheJhhLIPhT||G+v;D`%jiaTyj<i%S~Fsj255i=U2L;mq1~u@}4ppi6p?bISw=g^K`)#%koT!`Hf6B$(-Zf_JLn?zV_%hk{gOYysE>4V~PgL<`5n=`3YuIqf$l%x27C?^9b2yc1^_l$u;N<>d52>1hJx3xu(BgW2jeHNEyXt{uaZ65IvbTL?(YX$@8vh*7+w+8#rUe4wCl%0mBaF&Uaj`w$>@|7ogYp7#9zq1fblPg@eZGM?p-CvnhCjN*a)y5R5UW>_!s%Xlcg8@UhpHxH1uGqXsiVwgb-z2;vb2<^pXA>n$Z|CS4HxOkf%-N?7S?ka5`e%Yk>I&&%p@9f;c|p7D!)N~B};`wd3Zr|Ds!oN+x81lY%fzjj?W_F7{;(DKQet9M?*8m{zP(LV%u0K|+2Bp#R;3<eq=8*zK+N8&C(F?9Huh2+sE>dK_{;b8Cs<dEK&?12A~tYJ5SJf+~7O!Z^_yC^-GLRBjQE0JG}4%Lj;EH5VHdu6i8vht7GpJ~{!iuxo|+(zvR_#P~X<&Gf>$v7oo;~l0+7JGBxB?ad>+FtzZZPL!u4rvKhf)|7_h0VkLH--j~ewsIKd>~&tl_-g8=;CdfXh9}{$HxR{MD%Phu9nKNkNu-?&cc9=mUx$7S3DY3ydHjk#eP0af#<&=UCQ~J(&`1=QI>i%ULp*kAJeN?@2=%n_#H^vUF%e0@3HJ?!b0jq@}znH3zX!}BWT??xddKtb)8nAkF6Rk<jd-)LNx}V6%Ii8RCjXA8Jdrt5NWJpu2C_{jslBc%>US%qL$%!vehsf3Thf)>)yf;i@Y(pd>|hl@sVBF)6WaW9NfEbPOQAu44PVJxf`-xq=|Fc3dD5$r+Hd~l$g6G|JN$YLH!`Ovo-m#<1EPduOU-NYgh$4JsA+@Fd$MR9G{0+EXL-rAkF%os%i)>Q8~UKzflWqEq)UR{UB+@ET3q&S_BP)I{wrOXf`g1c3m)o>=>>9CZa8%#W7g!r`^k5tJ(`R^2-p^DPa3RkQ@*K6i1>=G&cbWoHu9xm(ht#m!|@bK=$mYm7IPkUsQ5<Po$n?sxZeasmWS+P}ZzU9#KhQJ>9rSZHC;;@<y1y{f2~FDFi#vdT+IFVkw-c=Vm)+9v)KHmf8qsepjNt2rYT=ZAoUwFvlQy0)p_ifecYYk>VK<JO?eVSHP^2XZ+#VWuDUr9<sgh6W3M<R_CR-J`=O0bYVwXDwFO4&*i4SXaKPme<d-cTOl|n{+cBW-TOGzXg-@&s=$S8z5EzR7>sk-&1Ju*CxlL+OFq?kOiGF~?Yc^4#3$%MS0Dd~5Cp8h0LMcu3Z7o&SAvT!O=4<*zh(E*2Qy6H&b8GmelaC>+a@FRLlV!ql`eq7Xz!td)4U&v&5idm{6ENAv($HvRMUh{{35NKb>6K|b4J1pXQ3#BtMeDJ;KqpmN-t48d72k-4_6uujFqWI;-EVg>JPWX-nhHWf|Ve0*w}{c<)qg;PQ~8`qWEC3t8sDB?WQLfSliUk6Qr;i6>z3B_CFeIj;<Ff2_-PRet)9;iCXQ1cvD=&|9_DRD@4!+UZdRnXe@oJ0P#A4T4`TCZuT)4WUEx~fOVrG3n9|Zp#|S*IynB(;V}MM3H`abFK*n8?TaeKqi}Ba#H`>hNGF>Owh$X{_&;i*L{1sNLyJ$cFmLF1B~(<$T#0E2#13O(Pa9zJAJwviU`>%iW$<v$p0?V-^d5<~Dlf^gz1d2Qtqn4w139~C$9rV7P2IhvXtk&Q^wze<j_#n!@Ld=w#Fr$K=vcb9K+2&jVn2w5UZNLP&`6$Nw4tLAaLI;<Ecl<Uz>_vuFMGCHI60!xblU~JK|)prm-rg<O?UnRMfSK{!5PnQ?asco^>imZAju{K8JRQuVjMU{TRT|J7<xeQ{L{J6NZ&hkfMH8?iT5m6YUgAS#Bcx{L8&InALb{j_8xfEMk8~Htor3%bm!2Wl*M<*jCF_V=mBKM#Tmbt9fIt9K}isU2idcF$o)oT+Yc1rNZDNqsfL9F#T$5FnJpd~$4crUL%==&M?HZ-<}_BuFMk5}3Hr5%3vQ3xOoi6PG7m~mAlsl`gm0~!)w|)1lG^9q_A+-;P1DqSg_uZ10i9OeJxl6#9UpgG5hXsh&onCUkU?|{LH1x7OhT+$%uFOVA*Bk;??gt@fxi3(*$;%RC<2FL`|6-~YIh3>nK0kDaYF+ghCLZC(jJ%5q5Vh~{;`dP$n_M0A<PSxKl8*q7@wVS4^4|zSK2C55-P>Zy!I;>?GI$#p3C%!vv3~k_&Nk!rKF`gWiowng|+X!exU)YVw~mWt;}KRjWrD3WU>f!M9I5Ot1=N}s1Q>(C70fs2}4pn4slr7qg4YU+7#0#HP^bN0li~)V3$Xxlfu)4EPS=w^ZwQhminh1?P$}*a|K;CQrQ}FEO+!P@j3d66Yc+Xaq^T}t+Y-*W~D$d=uG)1V^Ah}g5JXtdX$tkqv_V$K$H?1o9=j0!a9)_O&%848n$&|m4KF8#>P_$s+vRhN%DZ!JjAhl`ncmcc~Kzl;H7wuEqMU!U?8Ze>#(13yhFY_vR?-eDRhf64V3pJI0FxK%2gji)D5ML5%><Z;AMRx&F?KwPLX(wZQRAE)(2x1w?VAJ(?5)NMry6iw#g6KB-zkBT*-7Qst2iwntVm?r86h0S_%xhNkNN~I22(Nqjq@`E15fvGIzbH4~8=^|0~3ii-MX|J4W&P8e1OiwYA;@&6*s%wl}p+EemE)zv(<1CJ!m>_`vI0<YQmc;lcE<K~u}Iuj6@RBmtp_Eh9v9kW_ItpVJiD*cuMx`m^T1<#m`(8#<zW3U>BxaSR(F`g@e?uHhntQ4CWYpsal;Q#-%s7rAm4TE2h)<xCAy&SEEe;y<4YlYkg*_CbEv2mZZQB)7C#U=1$Sa%h!lbTybsT^#QRcHmPVh}UAq>Qvh7WJ-)7p~%@A4!f5?53^ut^*ltQ-JT3XYv=UHWbRX8m8Uz<s0LAj3-o|(%d>bTR@ni_jJ=L{m58<@sD%(ysHK3bxYCnYwzNRGhE!fgX1yE7f16xdl>;Z&YM=>PizqFP(MMAR3yyAp!>kG~0IVW7(0sUbt+IH1;A!l%CT5bHv6G@#VB1HQRW&x^;;v=|*8(R=2Of??$-q@(dlEV$L!TCR4mfe!g0sLH&hSo0f%DNC(bkY&BBO4sGm#^%8w>1WY8w$Wb7*49E8T!}LvUs{U~w#BzIK+E2fY<h<AQfgd0g;q_6;1S!eM(WtPWro?XA-fNtmd8RSG!)Xt|XY9??4385xNA5vSA_47?}3r5@<t1F3iG-d|w>h}K!*Ey*5Klu}$1{8reC6%Vz=Rx>KI)@zuPj7=3ciGP?b^%@jR86J>CaBG*gzJC$oUQ11}YvCjGS~FRy!CZ^tXYX2X!2%K*=-ah%zaOGBZv`)1OZ^*oE!;%4mSwz&(&#Z-M^C37+%;CS_QM^B%22pIzCNt*0%nQ-*IgPYaG#556H=bIx@^&ze1&O(Z5(;S^5dyP@~8kz<ayWNkYaLe#EnE`59=_gq=qdB4X3U3Wb>D*z-6F9PB40XNtUN~aUhr6Cy$;I#$hE?X7-+A3XlQE)%Cm<V;36JX&cZH`V|TQa$0Re^rjM4ZQ<rf#_4ltgy3%-$JIYF=QF!-bMFS-_FBKN09{=MkU~gZpRJVdcQRH_heTR&Cziw_-e`exZ~NjRD{!?^sRD6)%Sh9&K1XVZ58xA(c?)dScSl$+;(ZgwOYPvwCD9||=;3?UO^4dbknv$XFfXPGgd$Ts{OdSg_moEcYEqlTw>pU>*#H<SsEgk@obg_mS>8wxN(c|iJcbutr~hTW@2u6%@WdH!Ms8d`8f<RLz-cKT<fgkZi`<0;(3w*BTXte`^xomMA9ENEcvYw8zJz<vU31qC{hJiwi!}$CeafDMJvTvI$7nxf0wpp14~|TFabk;>==nR;_JsvALDzM>UQ^s;Q-nR_CG$%`hO2-<+h=<9IU&^)y{J$ynEmVQ&Cx@z`K270C*?}Zz192%SK}5j#0jtPZg*9k{b#`xq^w_`6Y(9n<iV4|LyFCkSO%%Z72cs@j}4NaakDS=Ieu9?=Ca?Vyp*#~!=BxEaamZjoyCqohgimCK7-7~h1|ZiOEyv;^`uL@kZre)^5`fBa26%3wXW)d{Y+9m&v3LKB#VB<-r%7{E-Ebwim|JirZ_edvjqG8`xd_8m>(%%jC$!ALXsrDXi6xUo}~r<8UCET5PcacOeV?fOI22%bByWdof2@LmOki1C_Nc#`05OLg{lGf0!R=m?O}!%MFW*cPc66vkUUjBQ567us=XuU4ju_xwmA&JqBOM3SXVYLn#p=VyQn^IB3XU2mS1u%gDC>6FKSy;k7h9MfHzznJtUBkvbj9T^7A+mgzh)o)D!VV3+6($SFA%AdFWi#LZShj@S~>~4HZw-5&@fm{IE&J3@^VH%EwFF7c`y)w%zYmfdt`x2`kEABSZFJ-wL6n$^M~m1pA>*U%1T7HxOeudDHYbOzT_7?&!Uj1Ry5oxG6o=2TRqX@La+&VA}bLis9GUp!z`Hfa#Q~#L*a2#Z{lYPa14eD7ivI{t3Flb9;&d>mnhrLdV2CVgbn^SX_B<y>o_Ka2Rs?ng#F!>9TNZsc*k&rQ<EkOtc9Iiy5zeioAI8c?3<%tnV}a+qPsq?xXmjy3=~lEd|u&-1KA9QS5Zy<er3VR63D{#B*wL@-2J1F&hMa(<b{G5GHwRyLAm69$;}n-Xt&;+Va;qrFDx{VfFuauzM7^1w(J6kF(3yQMxGF$Sm?YNKI7~xppWd_dx@WeYVbFV1{-OZw>>Q`aXj9amY=-$;yEVu4HS3DMP1iq5y>?DQrAYJ_{c84ykw%S?QCYW9WQv<EgLOwF2_{%@RY$`W>BL35=VR_(Y182ootE-I8RZb;of=grVuL<Q5@03ig?lsu^UD))6oq!&h&}d+trN-AJbs4N}UiLeV!CTm_O7mrl5_qd|{uKz&e$SKUty79t%)N1^yE5dO#(M>dxjIgPBrR^XB_e9oT@vH4#T69Iy8B~NNpP=UUB^q|P&xhq~{2bE=^u${uA*ISe6pJk#7_h`0(mMLj0XqkK)vSAa^GU9?eyG#{&Oyr|r*7WRpx@Q^qe{6piJdQh(c&45SJPXaUs0i5GMsVR)fKn~BUO5QB*@Ta?5!VmG#GGG3CIFC0R3gzVs}d^QW7YlQ<AC^N9cjlH^ac2DrCu_a=Vy84)Qbf$-@L2XvEaX{xRkP^3V0IW9;Wz(v4@&jJ-qEZVrrfbbsMhXhD3o6pwXObTc6(+%P!U}>Q*ek#M7eEgFwda)cazxmsf!*h=igK$OB3d_<&wC>-3)Eq3H<aW&wr%VVJ$VU=Je)nH$1JSSgrM1v8BUdB<dbAi)uvg%C^05+ukUnJO}^8%E%Z%LJ9yJ|UuZSk-goz1I-C_;_dTc%(szR9TJrWw=bw$m5>pDMaur@&xoV(e|5k6cUp!8$|VNkmKJ$Oubnt1<5a$fu1vW&>|g$xu1TH<uqwF)Fq8No<Hi-MA^xAfEB`F7*s&-^Zt*5V9G`x3O4oP<qSxm<jN9U)6q6;_g_~qulfGnpiIXZ&19Yb!&yyAq5^&;BG<9C%yyx{?awRb$}EQHX*8H~LOg+KXK~r7Ns7J<wT~l5EF?dyV!t}1ssZHETjk_SPJj)dB;nYLqcQb3pxZ{>*uh_}AvMJkiPJyeaf@9%Rh3ug$;RdN(AiimJ>5wQX5Vq0-`TXv$HulZ^=%LEWoqUO!m!6}bWgMaI>)&fKN88$LaNnf|LY>a_VnN0jj2{vJ+xl<2flTVAydgo1>EdV??2pfqx@F~F9y~+z-RNpT7Cv_#j7jd;g+yHPsl+t9AVPLNI(yrkalRN{@fMdWaiR`oKmb-8ag(G=D%6!^gTyV+DZq(5}L#z)9+0;1?vM7vo`J)_I_>f^H*Gi{xK%v)7lINB9?H@YdJ%^xeCD94q?MwcnXH_3Euxe?-We<e6Su6jfOe^1XA<RFP${>#9KPcem*(?VR4gH8A57)$0G!&Z8ex+9WL?z4m3E?!L>U?oe}bJj=9mjr2IE@{IR=<R|U3f1zM#Uy(J`ruWg_SZw>74j36han|`(f;T4^$B-(Kx?5WZWxOX8p%4U#H=~V%o2LF|bt%wHC?Ue@coEo84Er~I&`drzQ=`xlEoxa6-PJU7kjR3X~-!f=JVgsse$h=;9)q)KhCh8PZYjU{$GYeP{_vL#;Ys^+Ks_QDK+E|i$gmPKtz}@f&zci}*g#mTB68~ZnZPg_*JhCs%NLO+)3`+*W0Sni?QCqtC*+iqLAXj|qbm67YZj=;Hp+_8W`Biyzl$F=lxp$QbQ$}j64z5@q1ra0X=$4$m49*r1vOY=xXAgyYB1(^U?dPeuhyXP!Ai}&X$q<e}Zs7Lnc%|ujo!<*4{y5;klL>O9!FmxQ$jLh$kx_$Vn%Jx2T6$mxUb@`kM^ZOm4v|%3=X088R8QiBy({!z`<7C=Hicv19b|Y$aR_GZ1axFSoy&43S(Bw89InpOz5clpmBx=qI?5tu0CataKk54@>8kY0BC}BxJ3Ut2MHhz*C%p-F7ekqvQkfdBA>$W5k4LAql}XUl5^8x|6CE+_yZJNq615S0U<;Y>23v&~3IddSj+rn}zYVH>T%C<sS6GO~2*MK#k=K_W&>MV0xC|VW3|cVRaNjm_tAW)+xzNbs-<?Z0*j@2jYTw}vV7*21r(l+P6u9p%f&HA$CK$8^M~$PSkwHtP*scK%ty0sjTF-X7aCjP~txJ~$)uMC8_DK3{kXhraKn&}S<5_b*usXfyHyu+b1fvI21wZdV-ur}I&*Tw1>cq>l?Z_J%<MW}wZ3b*W0)bkr-#h_6q*(Z!!HzUo!wn0aUvX#sy6DjzDBkbQu;@+g6hxReU}sw8bLcU7cQ$Kis|a=A+vH<P_z+>h-R1maRIzzEWKYGCtYYeOFt*N!|G-ftARF?NXLLUnmz%6NhoRsM>7D4^<}+Q)x-D(HYx#S*Ku31K7qkvlXZlQ~Bp6HMT?~H_yx8t)r*J|-4I8x3>$JBl@EOgPdCB%ZFa)DnN>#V8Y%?@6+Z2%;Q{;R0=7A8sj)TR(hZqAn&phI;jD=*TSK#GN^>C6*yZI1>G7sAW0AtOVSiCl(Rw_6k226v=z&FYcVe@=u)uNul8{NGnYFK<w0HP!o!$(mX-vTM`QaWvQWDUVm3~Ym5OS$vGg<)81#HmGAOB_=sIRoeXNy+#;T|1AO`E4+$eYrOT)WjDA<WuB3d}rRgB~mD)#Sb0`G^5`Zu<|a2ssOuR;ZV*7=*IC&Rm3MS4cU9!X*q;>+KrN^&U$wiBIN9i<%k$|xySrVbyXbH^E)PdMi~+?WCXGFAP6|?nnD9%vG?A!;Wfk~plo4gVe#edyJy7~KYs1(HexPTlx-Tpjw9%NeZ<cIQ*WJvdH4PIdFHHU!?Re~>JR1Zc}l`1F%-3A^m+}RlEIN%@y@;tP{g3Xct*vocnhdf9G8N$e~YZZ0R<SX(9I2hB&YxB=uZ`(%#QxBms+Y?Tf51U%i6#y8oQ|eLmivc9-akfGitXdJYA{ugOkj0#tcQo?D;2(b~w+X$G{j@ROB~lW9o6#1o9TSYKAUdu%{e>N><hPg^ab;q%xcC7h?QLNQ>w~>$P`d72l!?*U8w_d^c8NdUcMLI+0LCT2N!NO!azHqH`@ba=VST?K|`Z7g+!uDl7~3oOv`=ujZUi1B{8NJG50)oA@L}Wyxw>ovy$glmYn2Bf1CgXwR6^3y0^vk)In7Dk4#~5m7vF1o9zX7NfBX8DM?wU{*q2(+1E7nw)wOyI@FxJ!;P|gKQVGSh$ISnw1CusvXz^AR3Qx+(wSIS%Ce*Ji+hlq}D?<nDop2h4XN30p-?Kil5-!S<f~0U`Jkay@}|QI&z?vQt}a!_-!FBgE_SxI;%(dQ9Z@5fFX_gLiZBL!Z9c+gc!KJoC?d(VI^v)th}HtB-EgP-ysg^<zRH13lbuwm%E)}be^j<rcknhl3u+Cr|Wo0;;O%jOhgWp11F+)J}{fS6*gXKI<an@cIyM-CR^vMy;^FLpBJSU+ax*1ii0(szh>xcDe(x~zOtCVOSPPUChMe(^2z&$K94Od5qrtOePO{C0mz(9lRI?a&{_P;Cfvdek=pdcLg~Ji4g=lOX<VZYUKD>>)fo|Wp2uLBX=P#6K_`KW0)Z-nj9!y5J5Z^<KY#YM<?{=;kc`AqjC+X>wL-q1&YKB_OJqQ~MO$;bWuCaZR}@_Av~l%M13+55Rirx>cYM`2{l{M_Z@y+))g#~6<Dv_Ya|p+cD=U3XQcb!^=D4YZ)kCl8>OztDc(8%>I`2fUKAaSt!sN7vno?)lo$oE)Nx^puG+HgZK!*{*4Qo(am|Fmd2>jrwM6m11;2EpFXZa2esz0T!34n!;N)a`|1}WbBX+lj+Q0zZG#^PSBN_}HvRwYpHRA*~hL7L(LC&n-y;hl+1kd{~n6fQE~;S$mqF1k`&<GzD`j1TY|J9g2u&ZZQUYZZcCAsQKFRs*EzWL=UjaC|9EXV$?QD~2Vr0x&zlBWth!t)U^!8iV%P<YU+GkUA_RPScI{9vxt-!DXRuDN#YRfH;_?sol)!sDx5(Fn4i7ee-fByPh>|9{ywQT4?%D1-oi61O0O|3$mbJrDY;Dhn_eF!H89@2=T<BdQT`J84xICHtIA-5WQolB(ee0Qx)&70ME4+IfI;!@deF*IK~v*VaM`g?u>FeiziwLked*?^;EZonQ)0vtFM(!?SkL}d$*y|V!v?}$yHtV{pK-b$cRojn>7#cmMfFtDUx_hJ{J}?%E-&`*}vWE)$~})gBY{M0jIr@Jy@Dh34RtIKg<8oD)<pRduPa$>4H0^LFn&G&CEYP#$VAXOxx52C8o_$CD($VOXbwa;UvJBdP7I?QgZx~(y`&7i6IE_J_V%T-c-k~YtjYA7d1`N`csvWOt=8OifejDr}0u3e3wwOt>YiiOqXB3Pr0||q+LKq#JIO*Mk#1`7c3zRXd`WR2Lhbx*O`+_%GZ%%0tl|pP|lr;zC%^kX?j}6h`}OEM7m%Z!ef{bjCA4bB3-N&Q&AT`NpzjhnQNsu{3|354hY;p2iFfZk}lT$_{x<;-pAHc9dnFX5j1&97psG7$87VH1e2x3^|FMM&L4uk>t$KlVHM>Gbd)F$82h2>r(_<T7y~Exp;-rqPd@IZq>xQ_kz}yWPl7TAeOQv^I{G98(vw~$(Sv1*_aF;$D;S>yGe-z>4)#@sXaBj4ezi4g7m9>VYRMd{0i{5uO!Fd3o-@Q8)|9F2w@?J<%wzg$8!;wI#pp7zjmZhyv=B2lVm3PDnutb43_{`c@)enepnQJd6?EGc7fF&|*|NppHZo42;2yOqoc(dYwW9OFeCjo{I}5m4<V3YDij7AOw~4N3Ea#6N6hEJ_xQe|JXiI))klN9|D+?QODEes@9;?Y+W)Zw(<+6|=Y*u5Tm=9d{Qvf(Aaa^K$3RIi0>W6G+g<|B71bWK+3YA<TNrcB~%hh~>J~nd_7bg$l5MFP@N<<=y-qF-ao(B=u^WbRD9;0y(<f;fcsa`!ynR7VHCAL)rY-yJsCk*J@MIf5A+j_wOYzq|{BMn-Ta17&UX8n<n%=Y-fI}<>8VS!4%$pOgB`_N|>0K5*Ee~{Ix#cQ!P6{L|fizcl2d_}>q|5^q+R2<{wN$10>3|t@C(mEOBgrT8s7=t|}=R_~$Mo48&!==!Ec3~<pG=EPSLjZPQ1js8+HKtTU%Wlu_pNUJG1Mm(MtiLCxi1PD#zf!(2X1&>^LtK4Ff(?F&9oFwIA$E|ZKhW2gVjW3@4Uw!z=gtQFL@h@?C_-%B8cz2-MRgl^dcx*Ch)z-@{mp27mSZ&p3Tvq=RDF7&^2RJnpC+daNAELhrO{-9F8$sL0ZK(aMFTeG0%icL)k6xIQnBYCH&R-^0OyO*X=LqUHA@^I7s`(C;u`FqzJnJm-<4~%sJK>t?WUiRZTqTi=#Tj!>->^H1c_Q?$rkeCU9wkBOLF)#Op3hB_nwn2PNFBsqe-ty5we{RJ)@-wv_YK<;w?zjL>7<S<E}sJ=S>I067{N^3*1Cj(`v2u;xKj(hBJ6#<h*qFb{|9mW+VkYmqIx;`i}VLekpu^<ezo(WlDAWwi39*oQn)$>`ADYGVu*de@xE>IqYqJ4U=>y8ENMMddl+|HfXdhqfJv*k#lc)sKM}0p!rC~&6uDFjxg(44BUq__(bT)5asT2F|mO^g+7#ADi@{JAKt5;-EkooyUb@)skSI)2GIoZ6koIX!RZGhxEXWAE6W`g^OIT3Ew2t-h*-^tI{4_bDT3hp8S%Khq*ORt*KIUcZURJ#|CM$J0Cl~53bx11L9mbFP!TzyO@SaK2L+1!2PV6)J^pso&PbUr1O`zj!eczq-7zWZl!K#^lEHI*>d2rQleJ5AP>PrnLe(RN0e0Yx#k`t91aohxblqk;urpET?w;Kg+!BXHc!X9`_#{5H*n91B_zcJw)j<G(NOq;T(1JT-4<E~3kTNW03L^qiAoZlN0ZWw%bx0*&xL3C)JXr&}$1FP>4xR%;MT#ZMcCg33ls&fjdn4lS$O6oa)=hfqQd{KTuOG|O;m38Uv90806__F>f`}wI199Qo@f=e!xH-@+jHoDn5{{vw2OIi0(2o}OG?G-A1cYNH757@ek{eBy2-G8h%2y?JEuPV4d@4{Q&Q$r4g85`LA&?$0XiTjsBlgvEe@nEqa)CNL4!l6G-lJG4ZoQwqpAXd+%E{-HjP7hKe<H%K#d#Foo8#Vgv&tXoUf^xFzVi3_Z@T(kfDS&$g4l=ER94bhz+S8=U{faxdUvOV5@n3n#P$hy2li0tf0)OGuj+RWTGJQ?vdT?Q0>%iXKM~I^SkE1L1e1uKVuBp-8aeBynAz&;?BVZ%J`&qLD^;(EpJLSD6GD@0fDXZUQn8_6=_>JxXLxI04e5oo)n%>NV4Kq)9YfAAitzzi8#8WrR)P)q4*aF;!d8zO<N;7Og}8vaG8}GrEq8&7H85D&^8iJLl3~ltT)QeC`p}{lIw)2G9)tKi)dJ=6R7RYTks$U{M53KV$_JSo57P!&55pOU)T~;qY}*?xs15!&oo=00-G(Dd|1k-IUG<P0?*;_UMyvl%2b5TZV1MlfW7{?ji&8i@dL2-y6B|%u`#B9U%+N+zoeo;jy=DspnS4>^2Ix$?C?L?L$_U`;ynKQ~CU@cB2?CTd^SzV8@k)@U<Un@<y7d~^`H!W*lfJRgr3R~!G3k|UTE$d$^+=zo$YjF!+g_>Ut2&4m(v;PcQ*=C3APjrsg=HC4ewD4fNewsk`gJwMD{Y``52t#rY<OVCIm){#S!HP^WIp1iy<%}E$oQ5-XT4={j1rl4fPk@&WDblNWT(Y~D*Z#rpRpHdARW!dDGL0ahi=q)ku-Ad{csl`QwrBFI({LEmiZ~6axZbS{3LA9m!dE8@1aJdk?aulD7qG*09*=eymH>BUZvnzzo#TbzB<qZOXJVFAtZI7+>)171#%EI$oC~?AGVW=V~-ByGD<e`Pe}z@15n?k4Nc)5Yf&i2!uKQ>AS@*=e*Y>{a*i8x3mwsp?pFOJiw`*KZn+fXA$3jqa*WRouttnLTukz@92&AKbVC&x91+y1cBFHHH*sT8;Cu15iTZBC8wvp(g$5Nf-I5{B?qarVUp^w9N1Bd8ArG|d=5-b)hv}G|<6_^0(^Oe4hKZ7vHsZ_maiBvrjAA{2Xap%!pEs{5e}>eF1Q?$Kd>$<DOrf{`baR9TIH(zkn!tkU1HqDdx&U~LuAO2Z2cPprx1Z<t60|Kbbz!py?cMP_r0P$*hL*KGj{+b#V<1f1?Q0Q<cPOHa+iQt&cgyEwaIRIAh5v_B5kAO$uLJ_|_H|h~Y^9)9ORPHlV@Th9a9CeH5e+<)t)}%eVPLx{__|o(`{!pBqSPZu_c!f#bL6hIbT8N9?awqH<?hW4$f@z=8r?NB9cBRkT4P{LiGNj}o_qXiy#BNWbW}Xlm#NX_GBR`c8>xcbf99rzbUAyW|CA~ffG4%O{A8{pOktk<@q_2GFnur0Vy8o)5CH6wrb<fih_Ss})Jp6brakR_fR*r8M6M>QYcaG69+fLx{RT2MuL@fB@PKU2uz}E3$fDe0u_b6qhleJg)0>@8bTop-h{+^?4p3%RIK2ONK=IO~5Gbn8gaXA|5e2*>xWX>b*1ds4|06d%hb;Mt;0M=-K1;$dts~PU1#r>BQ||eC8dD;tCZPfB+u9SX&TxsGSJ?2Isq}1#sSC?~HE%#U6_`KQA3KzKI}m&kC3gLBZA|$+LX4~ETXA-L4eIp&X}APQy(Du(%#-56(TFyG-hBb$94iOOki#9QTE%Y2buDLrDoh10P2oJLxXMR8fF_#DbmHXC=#z?XM5Ilh3my=@Ct#a^t7dxlqOEr&J1vM~G@clOt27U<DunADf(+g4Q1|4PII}eSU=dP#IaT?<m^ofcDUcu<SnS-duYD(&%Rhwc&rM4Me?0o5Z_->T!!vy7+>L^=<6&uhLA|x}AW{v3^mkW1#g~EjYXmba-fBTtkv`=Js<YgmhNGBC6Ve$>e5xq_XV|NR!uTD}&6!VuiH>So5iCDL?W&7s1>f*#*?f$Y3V~H0!40bgHa6HL{)ZrY<;O@>JWRk930|9ktiScgAP%Q(4$?~e%!p?F-FXFUEI+6MiF!u+9ropgh%rRs0CTt9p;C?Bkz3NpYltxV>06e!t^i>(c6DxP1dwc|;~gVsINvQL{`rRx_3DyrVF}{;b_OXDq2{#PB~Rw9j6dpcYeBT9{>X+w;8(Eas_MGqwfPY+O#q<HjLzW&;pA7CrCLJfdBG~u7Emk*m^|$}FXAG*1TBk|NlKa}&%nD~*$?Y)NjRX)%~C1Sts?d>z)3ui@rNLf1xR^Mxz~JOK!N~Sg`SQg1S`y{;mD5w8$ip<X_7Uy?fTqrHa#X`1lwOm<U)x*{+k)+i#?s=0Zpn}gR)9i$>UM=_}U`f3oN~1Br-86{gTgIV-k>46ZG%QqA{M7nn9-jf3=`&0T3{0#5<f!#|_M+iobtBl<+O>B^{*x-9A9Vhxfo?^o@3mTN<fbX<G$4xhVclR<~$EVsywGtWeo7wjq%D0>;T+ew(!WftZm3uS1nKV#d$Mkqn1YA>c3!bGUHJ)KcZ6dMRJcmTf&s)E<Zd;9u|662QQq;hWyKLyaK-+mc^75@MShvz&wBI8d*J(+j{&in<MP;xIH(RX=qBkVnJkcS79T8aU7tiLFBNF;mPLd_><bW);>p2It@zH8*FUKG7V8lun~9{*{A>7*37&wU@;pFeOnwyzR5xy$Q)j5u?T@{j;NmOj7_?<bpF9T+qa;Q02H#65NiC#TLSSmqoK51qL`u$yXuIOk1O;l~0q6BSAA>vnh}QW5}eKVh5aT^~GTKDzg~cSL$4ey})jBs5}2XVjhkwIx#xQ3`SkU_Bvtk3v2K^;J9z7j2izRIV?S+BfA-)8F-dRBmLpg;BZ}vB+@?ubukeiQ}tLmJV%qz%305NDDT5~lYS}j6cuZR@mtu>lOo|r9A40>|BK``JUAw7a{RYz1gh?IM0DzzKloXb_hc0N*lqgU_|W>2RFkp+c;1>F+)q+vs`E@=-e94a$u50Kavji@g8{%zx&*%4Hkt}4rL><=yO66a`#2)nNMAgo-Qc!#HI-4v7tSiES54nRPaNgVH4*fz&1@syuQ3?!W}P=|ysxeB$Cp{ueyUk%%4J!6sSfVO)v}Q@WL0spB&+kbyo~%HFGSBdiFR<D0YLUzzfV(LAPX}ZH!O&1CyZx^h!^@8V`wT}RBw)JqBBMHizcqMf3>5KKehSlM`_u4!HK7U5~UWaK?;s2)D)!;6bW(aGk)huQ#c5k;Mt<C{DK{BNay>=aT{r(9BKMmq5l1$&;cZd0M;#vEg)Gsl5istC_@$wm^9($GOSkF5NazKIyNB$o8FK~%9K)?BvskG)dB(uqycCEZ~%<}(ciYVW2hgy9dkGHdsTifVY2?h^mOl=$*-Dew%WSRIowZWx7xqGPgC1vrt=rF>;KSs_5FM2<{rLtxB33%gJjUN_a*;SUoLci_J{3Ix8EW3-1LX-J{7`tW$e_wd*5*~HIha{&rvEBs#A<Ixm&Rb!nW|CobvQcuHQSD-kG|v^wu>hL_nN)!*!leUrks$U#q%IX6Dz~iHJvAJ!c4CYFqZ-cirUh_;~2c>DsE<H=$#=(4>&^Z0D}7)46<+U%Ov3jQh`j(_MTD8+zxb^L5M`FE}%<YHDclyq5`Df9-;>*d0x)@zLd=Avb_A>4?F6wdg2lquJ$#pfy+%4IW`VOpkRnEGeu-!I6xILOH4wY)0+vYB(7c&~jFZAgxLukc|Yub~AGL)`$$O5R?Vft_$Fbtu+Ua?4{l<;9@1EshnbKY79fUl($y#Fvd;}l{)naOFdM5|3k%u1{Vny>B`<jW9D*o#WUL=t&>(#3O1TaTt$}B$cRPqPJ#ge0FnTfvBZdRU3`?3S}=<R2LX-~YryIlAR)OBNGwVvjElJ7z|c^b#ff4gXNd(eN?L0zF}92j0FuKMDNr#UltioJAP-t<#S&8|$Inl&f7UhYhWygllzJ+Z&bHO6tAl9lL)<(1+_Oaig|V#Tn=YG4K|vuMgFp}z8Xy+XB*Ks!hjCPnR3Brd234*VfA}II+GKkc*9!per15@afWCq4A}e(K&Z?eMFHzfS{Dhk0HV%K{;5qH^I33QRcRn#uzYQp{c2GnF)#8{b@F@v)5JlB&*@97VYil`Ve!OoaKRVT+;n?fT$qUD`VHlk~{T4UfRJX84%bPCUkJ4+qz1kG?+Ei|9tvBxVjtP}K#3(;|<u8Pkqo*Lo<QRFIpAgN+fCINn+S)i8j;bjXNi8f(>p9toy5WRNbl3Eh+Q^(^Tra{B7eP55cKW9BusA}{ijW-~WO{RBmSMn3&e55$NUyYj`gq|K+9l3<RYj>HtGJvl2@Htvv<Kjj;E+;re2>p(#(~DW;|DUrWtccZv9zAW2pv6wz3bfk@MjHl&X2|fD=o)px45~N<Xhe&0+sH!*0fb(@CgX;5LXag>K2Kq7?#o5#0TwCyXi>No&Y{3V)||jFK)I>xqqbJZ}9L&8^tI?e6+)DWT7G2l6Xj<PLjGf%dSCe+b8j8*<@t-DY{2cx1!2RQaX-%OwAS<P;Znu!&s^`)yqNaHe*5~B%rKzo7p4H22knz5wq|Jqrs=VMWkg+BTV_RW#icyZRZgY4sd&L7}z$Dzec7;8uVLiXBV6BM~O-s2Rom6sgK~ny`3(&;trqr3x0}VTS_#OLa37x$ju->mS^7Y*DY^tu8eh>)PBsLFM`vbyu2`#WS=VS!l8k+WQ7(vhXDk(6pdNIURV5~5<|Z7b!B-Fg1Qm3LO**a+w@;dp(8ul8v1;A3{-Y34bH%XvaA^|gO;*YcnfL6Q%AFV<OVI6$!y7XD@a$z=)Tmwoeb_~Y?!_{UNlF$MhYfj`*6J##o}nft=0mkzV6z@GLvS-EW&5L;=Tt}ga8JQkn`UB$Xy~W!&3&VkFMQdI@Ujc<wm+-Y64hqJp-DjK+DiTg^G%fu`~b{$f5D`8rc@7?B)a+UL$C!_3^qnpNeyss(>paaSL2_j*%iN%OA{v33B6z2MQw|D@;@jfg@|(Z%V*q9o&~8Xq68ORT)w13YkQ4gq@Fm&WQx;!m$|KV&^|QAN_VH5aax|03oPS;7Ye*79HhIfv^`<xG>@690+J=Od4y<8uo9bg9&Z)a+9(@AQI`csps)98=6A~W6y2qS*>w5f*O>|;Pl|wEv4&%s^8x>)G8YWW2-9!>;iRkgs14e1#>IYwH}EUe}g&|9;Z7Bjgk=hN6Jut47Xh6+REm{LNUt(0h{p$rKrJ*82B2`o7CEhtino%o@*vrtAP~2SQ&X$N3*7aV3a`&uhj*@p@(cdY#J2bZ`ytwx4zqh5Sgc730IKalH?%;)JG@0AStFy+wzV~2(Z0RRzh+qkSEPKZ~{)v1lU?|DF(o&z*3c3wQkZ^)G++;DAPN#7{IC&_;zKRYQF?C)Onf&O?}ykrF%loxd$&s?^~^0!rnGXt~jbj&uPAe;`8K?Of=?F&i<-SZhRYIHj@T9B`RGO23KYR8Hl)-AMdKL#O5(mV<hlI6;Wod3BkZhWW+)3ClBVc`x`{T)@OVA$xlcgG0hLW5qy0w1;AR`;c%e~Y@Y+}DDau+G}h?SM8M&P&XXO?f^Yc?E3&Tot`n{u+D(2)-_I_9_RWY;Kw<00Uza}so-vmxnZKS6W?Np+=6K<VQ>sMcybkE;vl8(7&@TA?Ypl5)KzmB3C4%+_hC|CsDC(n!UhfglM4Ks!XbjI57WK?8$yayaN)V0=*pv~Muih;@*1Oe=hX$m~JZ(E~(DX9=f29N3)c4V$_3g((>X_mr8A)^GMHgH+XZ|QMs$wT=mdD$+<i{{A&>N+93mjOd<)oIyfToZWqbi+9HeZ2Q)O(U<D~1!>z`%ZqyQrs+auW$9%;Em>#8l(6IW*go77c^mh7_N%bxbay?=iJKfo4%`op9l#`80H4Onzk_hMi}XFgr~6oFM>tiQ*<x8#g~2bWnoxiHA<K;zOa(ysP^s_m-U|C-`@Rs{2B6ltj!DR{fD-gQu+0Vg<ZTp>`{YGmP&d6%qwM1UTM0n>JX}MhR1j*4;gp0vEPAjg*A>Nz=QX&7%DP06Cae=#;Dhz$F{MjkR(hS_`4nTElP(GazY3bxpLYx{)<mNZ1Xd#tHATk}KD51L2v@zwZFddW%5VXF${*Eje((@W`vJF;`gI%tE^I*xG8A^v(wDimGy-^iY|F@CWlDd+~R;e%M+X8s2kVsn({(^y(uSc^Z79Sl9>BO@3;-KIDinFUY>}6Q8MH7-dPpud+pw;qJu9>S6?V5pFHUq0o5}WX8o5A3ir9jg^yI?KjC*n-gGfJ851bj35wsCK#H&*pVvb-=GX3Qf^I8qVkbll+qT55YrXQNcpZ1J4lVIE67v;>S89LzWAkpUmB&IEX9bSfP+|s^e3<m$*n)Gn<y4w<t3H86v6BQ9n(|KM}h4ql?-(~s0qlRJs0noApQi8iz@<F?1|-JoFG0Esf2E#HiWyd6jwWC7|1=t#gJ0E-Cxt{w2Etssmv~Unz@0*t67mkC{vE-QxkOKO}4xyyd^57Ip9dHO>%Zch2QmeoB3UxK$2yI$_XL#)@`^b(z_r`bg!79BuftlK_Wzp!3eFCQeH!F3B{UZuAF!Svj%aVYi&&Qe+egr@bkNnOZTXxT{#K22MxM%7n}g?JgJk5;?oTN9e0Ev1Tcdr_Q#q|Bv}OnsU-BH1P~v9%dnv*Ek<f+A(v+TipNC*d^CS*W9ZrP%&Y%X$dpb|i4cOEEdL4pdD(Vu$8TT40GUs5>cNVN*oMj_B{8Ge{Yu9<8WOom;dc3jJ`hU7rGcvHsU%MiFX=s4Hk4B`0<;lTnDyuC07cL6@5HGXf&GlW28aO@-74we^_d`@#rU`^q`{F;#dnZIN#Duyp!*>QN@PZwb-tn+hMRN!(i(_nGULEYfLWTR6K=0wq_2#}z(akT1mN!OpZf|MLj@^(h9q+QTdQ<7ZS{#}^)Ov}LJq_wXZ;mgPr|;jf_FqMxYX3WH!I+4Aja^R=D8X`g3l&0;S;WQdn@KboBfCD>rNkW#!ySMJ~ntS8DgNnY$k=v)$tekRI;|2e~-Z0WZVNN^QT6_HQgPi+_4OWQ_cvjK9&+ed^(?dx5403Duxs-5k>9=X#oSB-{QXSbOIFrFY#^xRmi60gf1>$d(kV+<l9+_M}xFO0-1Wmx@|*x>-pU6;m0lP#XtlDak{SoH@^yceGD@l2MhEVhZAdl`BS09AWF0k>!TTKsbPuEbeRE7eDuW$m3Oum&slns)tm|gYWF8uIRd^c#2H!E>yu<-o)-(`7qj_CJ<^_;aP4{Ry7rrBP5;n>gUP=4P$ZON*q7GpH}KtkRg`sCIg!_xkP?PT*V3uJiimA;R&olDAD#DqYr#pql~due-7oQcMoe~@`!v3&B-QMHm|#Cgc_39<!+eHAhwzphkuA!%dK7re!k?kn`wLnE_ELyyDGaiM$S9X3gNB1INYA|#k19HJcZp1=v0kPR18Og)3jk8K`7uqqs##zG1If`4g0&5)sAF)MumW6_-sk;ShR8;PUO%AV0DH2MD}6uyT|eariwxPGTY(+U!CRkJ#TrCGAN=80ctWm^WLEa@fDIY47dw8~t%;%Oe5OD_PpH&njZI}M<9i(oE9Qx9LhL?G{`ZJKZsQ0ZgZY-*1->Pm$TE5}ckKn4M%046p~W1R@4#SXy8_P)(%o2kML-_gMR{SnU}*FTyJEXsm~@Ll_N&_^{wu+xLd?H^8HWba!a>9^VmMA<iC0X~#>rcwA`Q59naU?3hG<iu<b1(-JPn`!z7Xt9fg6-5AgN;5_c~LsueaXI#m0PBxg<qSt9DO7r&&2N5+kMZRxBAT+L*P;5w?sa55`bxr*EM-zVcLnnPO#{lpv}<x{y)L-uIqB0~lnW_n)s1B-{jETGOtMa;7iwiq8Wd-B$3rQ%|uv23_Uj+5g)zQELcdh4>);jk20*hYIm9r^pv2t>=b0E-P1#eTaYUDI~+;^^6{R-|ZTNM~xJ|oh8E&38cS>EUbCz>4P4SFo1d|jl+s_3E0F!{{?u^YY%kAux_-Pf6kC28%5tvI8}e}Xl!5g^lTl0fax)J^Gy!xb-^m(K$xt0rAVvxJ0uZhK{kfjW4^2;sNHBM2o#fjyVae*AwY^`HQ>B}OSJ;eVt`W#)kpIf7W_qjnj#YfRn6M1ydex|L5)t-UW=V{*@#hYu5iH*AY>dg2P#9+3QEkN7lc#;LBfeC3NGv3E0G~kn8ueBWI+UQXRQlleIRb{$dIJTIY-sPa%b@CHDsMEO3a~=ljjTBF_B6-{7ETqn65e_jskyXJzJ?x_ugqfa;`yUG(Vd&HO;KXI-VgscRpa2c{3)WoG-7^1PiR=CI|L;g13+>INUUB!O$j8LUPtd3${LFd}^|TQm1NOJ3onv7UIG3ZDE9xHnw$BVVA91l>Cc{6)is4N>BA$@X8|#Mz}T>2Ad@rFkurSx`{v_Xe0`Oe{4#sq5BcdjW2jiC9HnyhU0P1Xc!A)It$oh_N8E*W!}%M7nte8(^UcLQVnw7+G+7%55m!!V|ERWHz9PZE4~MsC8-<zZ_J(H$h4B<!EX)}e*c|$Q^H=SIiuAQu90rv7La0V2>#TI?;(V8Bly*6bDSYAE{F%m^PK&!@xKr;Rbi=^YJ4Ftv`o>mZ$r0*j~b>t2a>Z}%iH4`$-KNkDYNGK`2vD{DQ&>I+re{O&}n*BBAO6c7aXZeS#`k;&B2KqzaMg)G}J%cdt4Knfy0k-a>-)M91!b?o6V8Q4%|gUzs;5@H3WSChEO*k@K|-kpohwSKF~qh1;qN|>Xn5Rb?Y65CQcj{-x&rPEdVV5F94az(eUr!mgqa2#t#nA&;R;l=4;whIsrR~$9ZkK-2Zj7>$>ivO#`JQwK4)7>Xto*cagobJp5lmLB7DvBL)jmkM@1t*`)0RI{NF6#jruv3LNYU6zY)Z>~WrGtCc=(xvsPykn16fFd|z7!_1P3dbDiG%Q|EV8e)V&_tznV)ktV>9{T|T-n1ABS_VFVD!j<FLCUZT`{_z0t|&d*+fyo+OQplvk6kOrl>j!&`H$BIg|e*Et=XglQ&14VV1o0AJR*(8gIN+Kg6IPz!EL~u)O7Iklywr=r7p?JRHUIX;R?7)6#@QoPRr<l`c!sVGvj&@Ib|0mj7s|x-`5wMm%Z%fUj%gKOfr^oRggPTHh@5QBKN`5a<r8dn6?RkcpI+ycH7_IMi%`#q!Aqp1g(#}9|SH?VYw=a8@8N^xS>tp0i6lw-taqQ#R5QC=etwRT$Ng(SDj|9vBtBAitJ;g`jM=i5a<V83tAJ9D3AfPS3XCSDKzJ%EcDmvNda37M9<L-XRffkyq5KpSfQ>H7HoQgPDj_Ued~N5JbTdGp$o*YNB^|09_YFWl$Qqlbso4)7FeZ?*>!aA4k~vlQjWvt>ahC)TAq<uJu_5ZDR|@b*Wk7wQI}}LZOXZD;c}Bb*&HFyfE`Aln5HQ_+z3-V$VHOF&ti;m^qSxlD}5a!cLJS5!mSM6K`uq1ACj<B`awyUn!A$vGd2dYk1MY%$R~y8SwauU!BiwW9J*&1ecqr@gu+R9c%2x#CDIs>#83Bu?1GR9!Oo_K)4UOI_0K-4!$cjl8%G(_I9XLk#Yuyyh`C6?$II{;v>UFQ?m`GCWeiN5H7jPpzu?0o)6*BWQH$?zD!&jK-{Uqi3?40T?lNtHBkfCI0cxN$xQ*3cU<{3Z9yTk}7zsp<WVPT!%M}tW&T-rI%x`j3vmir@8|O;m7FJubP;Fo)(kvk2{7~%z;1gIrfnr%uw{U#YL%|7aot+u$&zp$0TB@`n_fJTT%G;5bsuzBPP887iFW3}}(fj%}unWWOjgWp`iYdN@W9SIkU(78DUkbM)K~$Ibe}c-aS-(bNTA`+7R0_pGD#+m-Z}+_p8fKS1=dp6!95CWaf6uqHOc&88X!5ZE2?kSvR@0q#byAK5C*NxM#_g(J045^wj`<jo_uug^96()67@y*s8Zy`#LBIqdvirmX%huAcKC&|1DCbRVpF9CXa0~jCo5q@Q7Mgrv+Y!7_Kn#4P@KKQ-(7U5dsz9V#BzB|^@f#*T<KUGgt0PZDro%f!u=oBdfn}nYr4WU=z4;WR9gX@-hVf`vY0C=SQ2B{&ft3I1MpBf2sUT<Kj~RT9iYYLQLz>)&lLG81ui#uQT?hp}NEqJx^*+dI31VfT+8#y7&qu^)aq)s!!e9$Y8ij5;(Oo0oFVC_2qWaO;{*}Ob2I7Y-zduRMc^rr9|97dN5c4uJTejCF9Wh{+ZsOgF%|e!o`|FVGNr*#7afS$uYzC_ZANu5%_=ximrW|~%z<L9sUxqfn^tR`deGkn>@EkwfoC+=VYaO|Bk>e(K5=u}T=e^w4cFaA0BWE;bMA>xs>#GP1E-^t(Glowb+er+bvn4%v-)H>deuKr>I2|PT_tU<K$cDhQF9y1^6-W|$4r>^uF+<M6B7Jv_-r2g2PPy@I7l{w#)7*keTuk0m`U?4rReLI!&l$>mjr*y_-}8N~>Hv&6awG%R(`lLQ;X9PQ+Xld!%7HrQd+-E1i|8387a%p&l!|Hdxw^G!Wog6}6F?516P%#%mPQk37fW!6Prn_zZNaZUWwdquEAmbRRe&a_w;~6Od|=u!Q66N!su9wCP*EPTgHc{yEZSp6<CrL;#;jDnNn)bM7O{SdFJzO82F+*ND8{EW{gf`V)&=dLEaH`8Rw{vvY(zE#H~*PC5svhFK)ja&A3z1ww$?Sy(XhT<^6(nl29WQk$r7OH+f5}5r&)&rnkdUr3Sn53SmlC=YeehV5xDC*=i0PhhiXq2j{X|V$i99B;jhhqaka|;@QY}<D6PpsNjEZT9z2Ob@rSSoFzkXuSSu_7DQ{2kF<PO8U;|C^8luKD8VX2ihEKbt+-y3Fm}Bku<BdpWCk}3JRJczWy?@HvDFr3--p<?Y6K>`PrvnT!2XP<b2Jc8RVnnlZhdTt{r5%OfuJ|YwX~S4av|I;S!k3VHipX)v8PT|_n1{9&bkPIxK*<+E%A#iVBX1hbf1qjhx5TANY0xI@RoZ+|L5{janBR$rYd;z<9B)kOB~(ViB3%kSNM2%DLYq}WKsG2K8$F*W+nNTl`EBcVYn(Xz0$^8W=dfi^6YIXuFNdtJp5C@?4yXYhwYDUB9N1V5L0NX{1_qROG2wS|1Gf~zmd7FBXg3DZsI9--cAIzbBJYnzs2i#mXTX8aQSU<w_3}~q;V?o!mDXB;FTkigx5HMQXfeC#7%JyV2-$u{a!XzLDyqY16*nV6*;sqQuRq9h>kW3|IKVM7b4n&+YR_#2#wEC3-Hc=jB8D4fEB}tdUIV$eeqvKa8lWX>`-9w;eB_2DKPR7lw)v7K(JC2<%iypSCnLEcd*DxFo2J$Q^S^XXTB}&+5uFohKe(J83n?ugkFKjn!^tF5^C~s20drSJ;l(4}NK=8go+kH{Vxj{bo?0RnnNAimRuhg*m24}Je;W~+o_zg{KOwPl5m_m;trC3o`k~|sftdi&^mzm`5~WdpQlqzm_vQ~i@5VZTwuTy6fI-s)-N46kn$j*5x-0{)jJu5Vq_94l&Ccu)mEY^7?rTglj2m=^));|#XXJl4OUU|sMko{8MS>2bB%_@wSdsv>s*_i>oo3Jd|E*fzw3`GsV>}lFW<MQs(7O2tKMhpmYeA6(P!+_f%cNxhRyo9pqn5maPL50K1vQrU=WUATchR5s+bGUivnAyPu+#}@Un9MR(^wGxS~#1whBG!rc6w0DMU4l{u^#;IdPFFOzej@TXBc`hY1ki_hG;p}Tfs7At@sO3uaJzZQO?n&p-UC<{Lrdu9>gHA89s9%JzGw(wuU)d<Rx|99qyb7YY@%5(vamS<-;k-DDXArn;tG`+bzK`M3no9!&h1TVPkAg-FU+;bw6sCLQ>`UjVzO@IC+-gIU7!|;FlKwOYoAr<9PQgA=g{ca~P`cfhYDXJF$j=ZWtAphJ$MIRD<Zl)&-sFup%-XL78oN7z#fpYmijlSJHq*za*aRP=5;X$tLnP1aW3cblVH56S_o_-GPreWGia@R<q|P8<&B*j?Yp)9&<V_>f2G^X!`emW<{0ptX^ha?CZub_s#Pqw~^Oj#?<!iM--Vd{_R(+VWM}0yw9Cm=wo3Z#g^c!5z(i&sC=P^#7tJpLv<^)U^3jGCc))FF86fG$1j@ASZF66Od5S0t(j`otxq&qz6eQS5~vbF)ues23|HiZQtIXz?QN5+k+k2(!c!V9qna`W<zpiaA>W1-@-A5drB*sR1Z2sal>5273h~VES~1;$yfOp&#o}pMWb%se-4dYI39Tv(7`o~$w8X}D6T<0Z=bhWgzMSzC$-^C~Xc@?VwIob5dc-c8i`AGhfPopa&0FPXfPVwQLJiR(c7|Xam_3($CLlQa8$ph1t1)(;6_iJATEW2ZRhtkDC!3ovC!jA|CKQFlerJMj>zsle0_YMJvFyl!##2(uL{6&AtqXx1m#aQzzh5%U4y9+i-2DgdFKHGiJ%?wuWnDVyz0GZZ2bIZ6ThdCxChA@O{|TM8E#0Is5TrJdlKEn!fVEG>vwFgTIUQM|p#o<a3@c}7y2Ij+f(Mk^lK(cF=4_&wQJKF%<kU2U&WYi<mkrck_||P>G#@rpdO)~`kyNlCX7!}ux=JTjN9xg<K8H!YfW+B)ub)1MJYWJbDwz;UXBEiJTzQ|UQbYQlz|Gv4OG`9l;~5qk0xlSzdaJmPHdLCnxt)@sI^v3}Bg;*bQ>z^YWl0$KWm~>Xkp$L4fmnzL8euNe9ih>FMXr#<5D`*jo|zQd^1UuN-V*>-I6d_YpZdyJ16Am*U=mC}4==@g@aAprzg7RKL(2t}NE25k603wh7&h7{h}B4itIt!zcP75aV%m`sqkP9bu=CQJ6^Lk380kmhTAa_rq%^X;>Ov7=C#6F~>GV?@$aJGRF^?1q8~6--@WL`M==qU4p}d{lmw=1k8MA0w@+8^kc|QT<kXpAv){=6ewwtKmNU!my5M=QW3i~}n-fA<tGq3TqlftttOMM0~q6=@!o;Ink1vyU1V|1ivuCPjmN&oUi-A6D2Ep#-GU9UJ>DGb)BnGLEz*p$H1a%#y1@uUc{o1;OACT~I6()Wu=++XM0_BTu7_-&8BeE?<+4fjLbWqlCqnx&W2sTsXv_KpF+!-jgAL|haP4<~z4Vw6nqAq+0rrkaZ33PS`w8_m6>0{{GKj9r5bN5`FLES1P85~YT^G*5*|B_QQ55G-W|Ja2DPmvJvgbwtQPfu{rV%7olsiaF$$;1)zf?CAXe{gfY7FFPSh$$M<0?TKSh;JG^phCsNQ^U=_N*g|;(ik2J-elN>a$boi`+ttf)Lt>JRS*iHA87gA}RI_v97OGTl?0lcxzdbvCsZx4@lS6MQM0y#jhRgRbq2@9V9jZKn)#g(RV=yO$q#1=f^n$lywT5&tSXXs29|aFaiHYJHo=^km=A8$Vnv=yL*^N8C?a!9bMVq6c!N}uu-@hS-d;EG&ksR}Yp5hZ!Gp4H%Htj!078t`8338RkS}#;wF4%*L4g4fy5E}GyULX)uR23uf8Iht>h*rf1>)ARP5B%Dt6qi@_;l?ssg3DnAA-8jmMS+v}BvF9V17S9}9;d2V=^<vrt<esTk`SEMe3QCja<;@?JWa<e+fxni=$ahj)3}Z0_KV9)IYtBu?WBs-8cGpRE1Z>uGQSMFlE^!k7`U=Iq0&I^!}9X1D#e+Dv~e0?cN2eyU>=k(Fgy!Oj*dmzRKGTIAtg8@YTvtXx9%=O^Qa`iR0kzKY`VxN*L@;OX$8U`NzWj4)Ub$wVVN|0z<ib!bs1ZFPC>638jwB06EHg<YG0JSiN+&+C7gu9l%wRKIsGOTSFFnas`fysa$`~mBsc^r7mYDJ5Nn9q07U@q?h01iO@J!ep8H_+3;jY>*WwlYMbkO17oH8ycmey`nmi2b?(W_x`6Wq&^3Nm&000mG2nPcK0}}&IdH#ftO6Pu+`BAa{+e_J(LWkWV$rucE%zG@KBdpK#mwZ1_r@N!sY@S*OEv{PV>csIrr4^Tbeu@dt`NXHB<wx24^#sLcGMS8YG3TAh&(Th&(@j+s;=Xy{z$|wbR*Z!$V@9=&n(L-+r1%VFn-H<p*hra7l<<v30!m2Vk;O7OJ74{<<n_Bns5x*FCy~8o!-)`$4UoC_l@n1oDDPXlWhVg%pBF$4eLfrdn*TYxz%bIvCE*8$10rky0S^cq;NW@?imqjco@@DB!}oqhDqSWdBX#IvoKHGBp@i;q%8&1qXQWX|=@9mOZ~%n!sf<&$&!-OKj8A9(bWX~D5W4sg_PaP8r0!)u>K^<_|KF65c6{HH$|tFO_u^~nFGlI_9Lh<bPnXVPkt}@Gj-8-ksa5_f>tR=wJRZ)rYf~>KNT?N!)1s~w7~DX>1Ad@P9HK}@n8h$kX@l^o9hCw;SA!}TA17||;FCOSR}RKGFc+Syp;4ePCId#Zhx&Y^=4LJdO9Hz47?(Z9Nq7u~L(=)nh7(eL7yapTv%O>K(X|T{RzW7Km5jNC^})7MRdaD+<|%nV!1Vxu4L~3Q7vOLy5G%*ZkYCmCGj#t1K)4WLfQJw>v&J$_)5Oz-+M<^*MZ%u|yNHHynCsThQrL7<_l&fh4JK4jJEkZ^xkj~C=85(9-`X<IwLDc8epMwJ-h2?!?v>Qg;BNm%6k*@<blCYGT9OGk|9z@kCW$hi$Ln}w=ypa(_uX?3FqS>1V4B`ji??b_s&FX%cdZ!>DGcs)8Pz@K$FgWuc>d}KaA)UjQ5|%d@Kqq`Q-Qo@Kp@a^g}EbP|0C4fy#zezwDI|C1oVgK-UE9WVB$!M3RJMz_rSi>MMF`b5M?UJ#}6^z(mdySwv!L;Zb-GAF3dYk8bDBqTo15;QWt@g21uim7bPNT=t%?phIj7yzb7N{lKmp@dUw>nD-wmf%!CCO;YfqK8t4Tn4ziO(|7FavJWNZ0JOLCIbN(R8hYzb?j9-CT`Sua2HiL4@VSs4k!pFFwq}ZhitEVu7Wn@4Kp>MkxTW<6U=)#hrJw6-WWCp+f>DE&aPS?AZsGEusvP;rzRm=QoZw@1L&8aiAP!D1d<*8WZ;ERrrXFh*CRf*{OVgC!eTwE^d=fZ0-Me>0=z+|2rra$bhq;C_>=o@X0Ld+ko5fuNd#&v+Z_{?cL{!VZ^;W^|2dj;CvqJQ=&-%SW*uT(WQ!awAZ&Dg6Aq<?wMV%~i(uegsbSO7qRh0q25FnvJSkyZ?At=NB(M!ha(^>*Vk_Epy^@tl)G@V#Q_9>e!*)r7EJcr3IeW=D$lGq@%HOZ3a&$Fgmnj*{T&$%H@{5|#61*>W@-u~!6dSOPjoU-husStl)g70XstAkId`&UvRdXXE$rgnhQn^zCY3YbFRgaW**Oy;!%HA(e>D@G}2{jd^zRNb5Wht>Wp}!m3JegtMp9#!-iJWrI;&o!TnjCT5KqUDPg(h>64GLFEi-1Hz~h7Rgnu<*AS-@h%VuqB1m3s3XJ`mWDW|TlwR@yx1Q<kFl^(*0|*ECu1-Zl$!f7Q;%wSW}~7rKr)_(k6nJ=3a|l?5E0eZsYD;CtER9Ps}{}&eX1P-qA64n0}#xB1qcvCrdK`*jA_d7@Uolmk7xS0#oYYtM}mietbbS>%>fI8xzu{u*fdMDEzLd$b*zk)k*Lehl3o=>8(-DY{meuU)(Y|=T@dfPMcs<;epc_)J9@1h3Z2lCXs@7iPj*A7V+Fm(@%-aXZ*hm<jz+^8O-H9z3!1923#vL4vohSFtO^pD&Pz9Agk*R*rc1i&bU8(}sLV%YEMy7_DW^rn0|*G%7Kk1uzJ0*Q2OBoR`Q7{0MpsSt-fGuY<_qnLT0X3E6vo%EP@qTutA9g5*=OfGHl;85&n;QLg>Odixrff8GWgOSKl(PC%LTT-OP?^-48CYw-s9~ElKtqQ<QvXfFE1hS@=bS;zT*iukj{@zKfcL~?T!+8^lG57W6SsW;C%PK{Ud)(I+0urKY2~L8osCU=Ti!7fD`K4j4ryj>+bdtws}e7H6=}fG)~~lmhRDsobrMXA@ukyPOf>)hW>uv($N?tFe0J!a+eKXN3J=U{q)HzPWW%)y7_Z(zSkayuKJnNpSyNnFTUC}Nd#kqCD2{4YvzKca$OS3H-j1hhom~~{?wLB9{?|8=4c^cq?Wi!9Xnx5sdtxEjJnUwj(T!ai&bk$#-ca1tT|?I$inFsEoZz7|7CO5Ymzae{HPXwrgFtpI1ES+x_HoNT{Or=ZD1=thXpnUFe)C@Rsm@$-O6g^7PD%FwH6NbngpXJlo*gUQE$Z_mVa2pr?zOhpN0li?R%}D%0A_gciw&x6xQX{2#SqWCHe=yu9^#rSv9byPg8|4jM;+M;xbLkrZxd&7h_`PcHf9<VJLhzau$CeABN9|ce!~ZBsL)AaN0Dn@1roPeyoK7sd(7}s0%@=QnYS80C`nf2AJbzQ*V6>yJcULB&HxXH;w&jM$OoXr)jMK7ChSJFBiCDAaH$dT^#aWc$zMiV*ztEE?arp)sZI*=tx|!c1~t-Of6e1)+dTua!h&3IVnRIA8KvVLbza_J~MGPCguswkL@X{Mv?=P18t&O)xy<*j7<&k1#=+uv$=z%vq2i|V~RzjEs{_a?`jy;kh&+M3L2*AUyWO!x-kX!-B~*)yCh7(`w_!hkLMAq%sXLn&=G`5m9$Ay5#5AE1h?kts;P*ab+xis8tl@Q3wtojDUgLW=g7vXP(!uCW>`|=su3InG|j6^`|&7&1)LO-SPmYM7Kq^R2uMU)0n0uVEAUhC>W1RJ!b1TPs+Ag|`-jBOScsJmYCeW)TgGO?+9pGyIF`_|h*~42(M*}j0D{oaY^=KJNPv%L4vFPus5I5G7$ntg5WK*8+V#+`)+`%{Q8A=jcJb+Uq5Zz_tCtRkh^R7(5@DJ?4Fp`6qX_FO7q--5V3o+BulomIga*2V_Nz@5l{Vopnkv&rF3X9b;H|c*zV~0Hui(cORlF=LEGWx080uXB*e!+%@d~y~JPU83Vt`1IYf`SI)HRQ%0U*JrXZQN{j`03F=ka(v(nXR%t)ptkQXEXR|L#_~Hzj#kqbm!Gwr0U;A=o<1&MYG5ss#p96UxS{`0XJ@MTgp{NxMC^M{|n;V>AjF_<lzDo^3ydOvTixcc|U=YN1;bRAkgHgS_!X%Uea1MzyShMXgnVVg<-E%5sY1+pAVnRr_Xx?OndMjLC}1bfTrGx4t<Sozia?C{5J>#i|Hem4opgEt&dIO|#b4%JO+(vC1`WTuWl0Fx1+Y)kkyTDh9!&VsvM<TUJ#~i1q5OvpP~262#hPZG0COkX;MaZo6O>N7Z;X51);Ac|Q|8s?;_}rA7;4%)#9u?RQia18p|#0R#&~#YRKLMnijlhw(2Yl+8UhcM1RAs>39K&32?bfbC$=V9j8>r?_{zf9*3J7<WpJQF;_zW=V0n)2Shha!|c?d~DI(GDx8}Nm_PkBPo(3k0;7>)Q&3Ehy$ijC=-74o~3@aO7XUC(i^U8@05bl`nBf#L=r~uyMnG4v)Of(auC%@t1x?oQl<9+R911ZO2g*e{h(_*zg51y)J`sRFo4uid!<E(*;IV`0j_2BY$hb8IY7f|)G<nJBAS5O(ki`?-CS#p_+U&NG`HD2z-Ztg&>~<QG!Y7=QZ$hO`Fg?t3BLDGS`=Xph=8$CiA*HCn~SPJvDH2mdFZlH4w{BBOkprlyDWQ^fn*%21M^rSZ_ptbX5s2`ajVW&Ia>L1|B}Ay84bm;927PzDr(5l2Rru1cJetlCuf7dT~q3!ix9dy<$dg*l-UlUKPYk2^_!8Ge4`TjXiw(r_xVphQm!d^l%_=Hqw(W=a5jzaXFr7!I_E{1#D;xIX3NR-CJ#0zn~X@@_sjRLIr~wHdxKBelG*f<Pr~@}XNx^?@Ewd?lyXU;luW4nr!%(4ZV*x=&&98(s6?2#tq}kK006T<02~|~Nd)3xG!~_49LdoKBw~mXO3nq!qJ@|&1yvBsIOB*j2pA9n0>Nki0CNi=9$imPEJQqR4&niK>qw<S`G(AGR4P!wI@1egXY~0k2%9OiK?@xs4=wbde>)nlQJtZxc>b0weJ}dA=TN;`>Q_jKl!~1SpAn(WzsNnVZPTjDKX8P_xL_rjqsL;w_i-K3l&?55BHd$-i^bWLZqd%t_1==><_-Onf*D@OWYHSQcllDeA#S%1)mEdU&!5upN0W*CXd2fofDrSK0CbjBvJB4XL)YO2Gw`rb#uNliPk$=ZmJ`SpF=g>(?Lwxj_L`MD7}y_){blXKtszMf<Hd?)1Lp%nq62evKbu1mrEbkW3s-3k^Z^0W0LAr5%r-(59Jgh_Q-~su)WAc6M!(75&3P7f4bCMWTY+_scL1nl$t6!;LOLk2t=AMb1<K5r3kOpxs1#dBGd%lF4iRaR)B;ZxcA_+_2*ubi57~8A4=8Fn=PDsYg^b5u#!E!Op$3n^*sku#+5NxnOlBNPOy0)cVRD;J?l!2dgR9`Szf-w%%!sSvT!vyp^S+h(V=-(k1xBwRS9(dbwj;=)$}K8pi3%BGsc^$ewERIAjZm-?><Bq_MnKR+fvjRs)<UoPs?-ZW!1AVAr%{I_iH!Od*y+LZVL<M{Et4SnZO#$npSDUus4w7(0EoI`VH4gg0%CWq$yz@NPGZFRHb#uaRh?YVKWOs!UWkgpnj>d5brfqGl!cq7F!Xk$Yhvi8jqg9D&$wWRc9dv`Hb+uh%uK7NUi9e^NIsNwdUi>8haVQkis!De3vVNzB0hmlxz|$^Crp?fs6w`F5fVyvT8OZ*Wood`N>MIT+{^h_PSxx97vQ!9<uDa=5#h_p*F0aqG05}45~vyYI``wpydOaqzpUP9V(GNPLU{RG?GxZA=XB_JnL2+be1{g8Ma%U*G!hamCYi8Q#x+%(&3fxVkR@EQ9#?4!4syPpRgx)OacIR!>A-G3McLk$?u0bd6&+rj`$A`l!hsH_K2wF{2D_z#SU8)<vMRi6or+@`yQ$yI^d;7JG*{>kPgnwX@v-}}j32~*u+Z`>8hWy&%koq}LdObSD2|?O+b(J<HyS(Rn1@k>IaLURuRX|>t|S}#NQ00V+u56^4ZimC+p?pX6e00nM<U3IDU{*yvGRA?h_<r%WjbbN2s+m$7v!W)8!`5I-5taPpeH|D2(WEGvHfbqty6!X2_bfwEB#7CkFLoCK8KJkF71f~C%yiyjzSlY<WjUt*~fbN`^*&O$yqtQLlIhNQDc03u;PGPxcbIA>yrsYppU~IFmL56aZ<A`q1L%M$KKhSd3ZbbvO3D72T50)mrjvBZf5Nyk)RW+Qp}lg93~!Ajjzu7?I8G%vqZtv@2WxSqeD2JU2Se{`|D=HV~TIX)Ze7)mM5t&KLCoA5Yo6g5q7?@9^x<vRUptjN??Qev*Mc@J(kp-Tt)fP?Ckx}J@(3B2(vpo20<7H;a$839`E})+5`Y!$_a;qwvL;TPFfShn<{+}ZeX=1=>MAeK-5Fi;R_uDe1qd@zWasT)n9-R{5H^FiA*RlJ@=_e4wya{jZf)m9yfwyCZZi`0|4r?8v&ehzU5g%g3s)x4_3JV7{ZbARaL_p_<LMA!aOEHP~mdBKhVbqTp($XrKs9gTwqv&O*y~4kqH=foz=xH!#Zt>CkH~KvR_DnOK2LHbb%zrIDG=v2Wl{FVto*o)Q|(%K{DM`U0wQgAlqZe*e$3X0kpyT?d@lrH@TlI@bu&oR$x*J6#SMybW&8>O%XZ1MI}FCWfEZa3q%tiCLR-kNq3Jqk#WWtDJaWw>)9IAS~Il5am#3ehp(=T)<7@P_dT@;=}hpC!6E4!U*ShCVFh>;;|kzv1S~JKjwB@=THKFqFpObp28DqU65v)aVNTpW#SGioz8a`!ti`sDDphPj++<?060~9u<}||@ni$Gu|9I;4PXQ)leg0o#zD(X$x&=t%aMeOH?#E32t9>%_$t^Q4f=wI=gI74*Hzp=FYLP>bj;TQCBPh<;=We-NfUQ>xHqLCsKR6oDcnF!Gt9PF<K|yjj+*IAADGCmHl&~>t)^Ri;Xbt**dB10bH==B~c{IH^C=6%0oQuO*KY7cDqnz@JjZ$RH3|Y#H#*!yA3kc=(&PdfeH`-XnJuxn?TugSG<|7H@DS*gMC02~k@}d@|N`muvEd6*OnJz>D58CeSQ)`mW%OWdB>0^I`-fQo|G0$x$Jj{FIeGHTYEqq=&kGC&S=deP$h-(@R)&5+Vt>yCz<fzqJD~nhmagf|_LlDO{*elTb2G&XMSh>r;FQ6hQr#H~?zdD;Du>q48G_vXyo#lL>GP$EOXgF@dGnEm)B=nx!UcHoiCqHPOs3fbWlcLKn{=pl=&Gwd{^&{boZpmg=5wl3oDUGX3j?T^7NZfrl*3x{86?cw=Ju-^iONnav@Rzcs1dEIfh{8xukAeOgwUlt6o9gcX?J4MtHl}l?^@a(M4h<&lQq?GP{*6+Ldg5{LCJ~tzR3^*+x}{OCTTm$6Jpqy&IB+YAAD6IF_RAcuoFOc|H%lAl)_)%`(2o(V`a9X*;ym(Ptz+`MemaUo>ytaEgjzBUhN6W#ilAf+`TYOo?9`}<?AbMi2q?mH72OKJy6%9j)#$qcKBW7_X!+q*GpMhWp6frbZq<Dg5otELevTp`#o+|g9`?-CcApkOkCP&Kxc7-Lod3ulIut3);?~?5pCzrErqWm|c;?&{YR$A2`ejBmPQ3;y^U3__V@Y4cQ23a`EP~RNyl>r>ksb2BW&ADpsM+^eW1`l}K}<DoJbYZ1-2yRrIKMY<xp8o32<OliV9wX;v<tEU9{^oygT)zagG?|Vh(aIF^c*2-8jAmK9arTDRdQi5;Bf(akRB@KZv<K4;9Wf>B4Q?w_)e<eVEJ)SEx!cbCz<H7nVBef8s)QbBBBb=2hf=@kjv}kE@UyhGgzX^hHMPxpp63xi}n0qQ6?zk>3RTr@FxW36JE7hNSF)!CQSIz)r$4j*@-_S-+9mXFa!^TUf87jy2<sD^q`*&6^E1NE;nX!6SGSt2NSC`7n!$U3{N*<595^1->Bpp=-#Cj<1@+gNxVVLEw3Pp&iEWA&e9lcBqRh)ny;)&X>xiWYBxAo1H@9{ky4Nere=lU{Nf_HtMw)k<P$*Ssy@$-!~C8WTzxqq2ZbNax?bOzCn$;s0jL}t3KgKBsE?k3psk^#yF4Ua)%}yMAe`K=#qnY+6Fhsc8bI(Ya<U6IX8=Ksc|C1-&uwV2hJQ3X-wb_r84w9XsChEl-bQ?|T>w2btx|`N=dKjaTC+QRoht>GP2qO1!f{Qk`GR@?>&s~=%D2oS%*K2PH0nWK(fJhAlw%3wzq^7dP2Jc1Lg5A5awU8FU%Bqm73oR|ZjrkY=>%TO72tcLqP2^*7U(GZsv)jmaQ*BQ+l>xaD<?y|9bsq~Mtg7pF?g_6;?$dptfym|N%>+9CIK7D#au<CN9xh#V*#5|R^>wjd<EVF0BxWOlxUg-3v+rb2^w$!EtGT~k+lwqs=(2N7=wx9v~z-hQ3zJxbU0}5u2DY^6jq-z#;?FbKU1Uxonpl0{+rv=?r)Usd!JGB<=_FgVui`qp~j`gGrJ!#`=wzv_#!VGrd50LKKfDuZo`-;%&A80RzseftRT8JUXBo{u<EM&dkIUBQ9zXqi)dPFv!DvwRz1>fQiy}1$lp{|{`*6vQgn@D<Aiu%yrhD>FNO<)uTQnBPX#tBw2zd&K!dhg=w^G(&^A<fcDLDAJWsm?wP8pCSHMAf9@6w(=k&F(XgGhHU*80@x55)3c?o@frckw*5aEpO$)@8yssHxLw8@DHm#<TadRsZfB38Osq`f;9p(0sC=5i1n3{^(lkZ(DY4iB3x0SYeMM;s~cXi}rBT--J;`Zf_Rw6usW0uF~<2Mn1lc~M&a1RsrBo8B)6D%=Dkt=e{wc<&y$B$+M{o1cLVmYM@oMKGX3c|bHM9I8J?qzz8vSBpri@Mbn^5}fWq(}q!|Tr^3S#lxG_)y-g3%-%E(puzB2kY=pO{Pb>=oM}f<41Zl(oer80-BM1bC$zcSs9jV=OPLmos-%x;zw0sS_EkGs*xj2EXP@8uE0eOm2NYS%ib5P!J~#}ALKaXc*`kLBW8Mlk0jh^A#~Ke2VTbvNezs(%zXT?ynU1p)?DEVG)$+{t1M!iPju&I%rdRiRzy4Ai5RlD*2M0C>QTILn9z%AXW3}B{%br$bH0jvihT$K5MkbH!0&Gjy8sRDjZaxC3y;nD+%RF)7kVDiLAm!mbl9{Vs>od7{6&FoV6jF}LVVx&$9ngvPqO$vSkr|{Q)l$2p?)QQegD)U#6B3Q6V%tj$162%FdEXLCDMjS*=yOIw(a6Vepl(;_M5^wTxn@Zaw!M_z+H7`@P^QK9xj*adO0gm%cI$xImrh+NlVALfFjTSkm}WaivvexItOWVc3<I|c`)H>`s!W0e!G`NnFYF`)C~;K60kWvcj**GRYdAISC4b6|UPM@FDdc@^ghd{blHStF)GXCrNFphE49}4rB9fI$`t~y)eNk_*Syz|o1EZE(hPWwZJtlJ3N(S|&Z)?wS9oq^9o--pZ-e%%yqR5J4^5{Ui2#w#WwEKdZ0~ph}3oJxZn5wG1z&v}EWC-sz(vjh=IUnUuLOVL6zz8H^-XHmZ56a~SyP*eJ(H8PB(qdpCTlh3^xksjv@n^qT%u-JCJS&|;Jj<E;ph%<2b7-WH>V_ug=dqI6gT_~h8bS|8m48N+M05iczL!lpRZKspirOD$I7VuZNpnYZ&yf)(-N$`3q9Fm}izzc($t_LV*Of?5Z~rNILJOw46n@W{3wn}AE{vumW2>R0`v?L{z6Th^ymV}7@J*-Sm!GGgYl=JBFW1%6u}Ml$tQ0CoJ|l>xL~N&%p@1uiTM%(Olj@02&~L1;=ypXL*$|^E5klI8rYx+e0u2OT=tGT)gy8#57ogNG%JyV@r;>EM#fcZmK?q(iDIbz9eY=V3qB}JJV;aFYLWV<opQgJ088+=-`3=5ZsvR_8;0Mw>s+jKtu7x7aT2t;KaIfeS--4(N4qTzkui-RgS><?u&vImP$j9L=o%MiAuKC<=n);2wNW==6EovzOk|Ia}pkhJNSR7YG#PM@Tsb+|=^tl?J0UP4V$6@!O4yK!~%va)%$Z*UewV^=S=G4nE;obzoo1SqepHvcOVEo!tH9cmzx0f8&B`NC4uvyIpudZedG5X$t*HMhQibE=4LWJ6AT7^lQzCc#VVe`xnIlI9OG^gpZ^ooShSjI3Vze6|WF$y<$0*w(D!u*`)1`%-XvNnp&WR-6|A~S$-q495g_=i2VIV$jIX5~A0V6upov7RMPyF2a7^HG_m*<zS^b=X3<D=M^y`zG&1^+}TJw1-OgE9u7?u*s+huHx`9{X5+`I0&0JHsKTJEe7t+0;UB_9pYS+>yHbu#D+<UE2}oWBF-U$_JQ-5(WEeQ^nL+`W}wBspD|v_pO1yw+G8?}#>Weo1B~17NajDh({=Zh_Z}fwtp3L6U9v8brYagLNJ`({^otyK8!$CJ1;}bd$<{e%UGEWRQ!nMZIufRw=V~*1o$|jtjMyGl)5J|J1KVh*b^hZ}80Tav6?D*jxk7QG8UVyTs#(R1-s+a{4u?=o+pIptOOCq3M>|q6;YBaxogZC7jHd=XRWvX7t&|9l*47XQxH}OmB89jhJfb#;3YNs7B*g|RW<}ydLuX77^x}<K=oq4?-Z&CXc!0m(xL3THcu_<sR$1vL7y%aJ6IL8Ma4P!~|6Y;DD?cUEs{8M*p$Xrvpz8`SndzE9!uM&ee$5a*BN<yb4^M0P>}}*0RyC6oYD#NvBq|L&AW1&uIV>{E5c^-HkG?FIF1??#MgNak)=Y9t{P{bM6l+{QY2ky|T+B9N;whoW-ssNv!NJ$4ngczr;E0ryHLA{1S)>8eCW)7-VA9SK152<BjAVu1fE#v7=m-Eg6l^vB&o{u!{somFeY|9)$jce=GUL%@fn%Kw!pW~Z771+uXEI<pyfPPndvSn>i9!mO>*?7@FleIR>wbs@UpSV`=phnfc!&g04{ta?8}18s5YOxG#+-YfNmmzn#wag>yf7=_hgBs=0W%1e0e?><r!RNgKaKR<W_ufYtTPF-VyGT(tQV|8KfTQs+6L0q{*Xt#9aMv977gGRjN-nbtd$o#_<Pw-wtDop!p!A{?o@)U>nDC1iSW5Hb(bhQ$dLO#t}DkgRCeo8q1jI3JjXmZK>Va=H5b2SSrC>s&}M?GmkW64{Y=?j+R^LD?MnLI^!1JJSAj}l1!Z${1V5Zcmz&hz7j7vi<UxwER_rO<Suzek9OT;2W#l|5h;=C`&bO0m8B~|mV;>`iAR>`mBw#;vf;^}p&>drJD;x_6b)dUqdOwfo{((AkYIxnAx@@&vy+-Y5Fvbl_d{fT(uX$x;kqtdyH4Sj$XRM<h?Cb>tpll4Sze}lSS&X-t;j}SRYcl(<t&(V*05x^;4SOC3U$utOMj4Ki#)CYKX1>D<&CZUU&-5x%mY{G`73&)-vQYzsRgJL{E+!HVecUoeSJWXav>hL~ce{~;<tX<>e)U_1`()%8tVt7xl%=SUg%t&L2pYOYWSriGmZ_v<;F=K{4L<azM0it(>i9pOD#cPL3;~|A2NU>z@Up@x-gpZ#vN>9Cj7PF2rjoc}gu^l*Oxubrh3rnwu19l<|H<=eCb|)l!L1`OMg(9OQjrS%vSEl&>Y5tFaTnG0#jD4_JdJrofhlawD+0*a6htwRt{8$VlSDws(x@}!qvQXUA;C`{*gL%{xw1mk8Ww!|tW3h2>OdeYe3B9Opwb7Jj3bNwL&dYN#6<jC`NYTheN$EF%j|{pbqz3{S~`%$@#qSV>j$~YxvurKn!1hN<~O%n?h^@=lJpg@==fi%`iq~5&;XH1#v2a<oXXu*^<~c+Lyx*n^aW$fU8Fk{8fwrkedt{uxF{_xs7{bC7+=2J#3u(duuqC{t1^FGdL_-oZ1c0H{*ib({mX0D^-Rocaze@1g^u<=FN&6JG&7|%XNj!EV1lch1P$EKIQ}C|yEmWV?pZu6FUr?L)JG6q>uqA%?4!+1k^BA{Bmv+Y3_$j5EoYQt-Ltd(7LK|wY#jk-c5*T5461@q)P23PXI1ngb&DK>B?F5(DgMR}9V15>S^gSgMgDEja2|FOK>SR?1J!`}5Rz`vvw3RGZGD?-gDXipDyX|jR2~aK84UkS8^FD5MiZX-J}Y%1o=^TTwZU@rmR{{l+CLO-&;ZaFl@ycRwD(bMM8N$0hj*9R_L<|ANLf6M9DnGAiZJ3%Du5Zwx{Gdzq85Tjmw_0DpnO2G?i~55ag=wnNCN{Z1N|5Kql2yd3j@P5B1nFa#yb-OXpu39$y4SS5?~Zr&EFtrliuyX<nfzo7jxp!5gHvj{zeA>LFcu!!O(MIKu4{|Dl9lBpEF^R{X;X>!e;>&;o0|wVp;o+w^pKP+bH9&f}}!k56q;E>#m6MVxR~28YkmQbTH0C)gBOhl=$|ZmN1tOx@7A;Hh0A6!F>o9BYnRNM*&Qe!}yAP_WNP--}($)e=V^uCY~5YyPs_^N_PE?TyM00hmc5IVX@sw5aZI^O+Vsl9d`j<iTMlEIP~BAU~R{-c><(dm2#wg0(M$rTw?cN{5Z>;WFF!9HRSoGG*ue>hMZxvj3~gEe=?fE1a)XcS>^HFITqvZ;I9WJiAaj{-sOP*Prv(MtMq(99h~25mo%gAWa%*J4D+WF%9?f{_u6UW3OouE8TEFuGQ1jY;{&xF`)~9EcKoihQO#(xm9qCgy^W?tUfxJW8$~7)SB&+(8ak;)(LJALk1uF>f&^`1a-AS`+LvO1Wo!dbSH!%^{j0I5pbW33VVpd4L`*osvv@YP=fSUMkJyHzDbkGbhypnPv_zT;53?#drv*Yu2>AeTG4;pt2!JzrUWGS+O2qX0+C$2<AG|&IzbT>6q5xkBceU+ZF<q?{+Ou3U$ity4UT>vx4AEs})WZ`@)fEYOK&r*Q|824byd7<Ib?idbMb%JlRmB=)l-A^$DY(P3;N%G#0eY+g&*!Gs<S?M<KbJO9a~3>hy0~9QDmo&R26LZ6+U~Sv)vFrjnDp{=o!CUAplzH79{b@gurwyPB{niwE#gNLph>L_@Ed=CFt(?LAnLnGf%x7*Fg7T7p(coRQ<V#b{&p|MKYpNXbXZWw$t>jIZFHHVZr8@#U^O4}tr~6wKJzmKLKiD|n>y@&K|${Kc5AsKQiM%4>xF|F^4?RvvwhjbYHxdQ4da}^@jd!BGO;C~KJ#AD^G#F3_4(73lQtG#d?2pGjbl2Q3i((8!M;s09e+M_7bYTi<IvRm!7?rw2NQ$Gc;zG&GK<8M291W@``J;qJL27(0kTW6kGO@psEy;Fv4bmaSX_^fs_UDC24_=VfPoS_4ttM6FbHBM07;MtAb#cogv>LIB-yl#DtZy!o($>ZbPjmkAkWc*HMtk2W#`9PKZ7M(`hA;&-4C#}(=jB}wO}m)96J4vM-YtP!%PYxMS%xMS&Isn6yI^^3MUp2A-k(A5cDJrkVUOM;3sR7yH+$yJLe#feb=4JIBOYoI6gA!JmVHZ0i<Xs)16L_6V-hdxNv$D$Sdw3$2WA~a})9kuCGAX#u?<@LG7e3t_~c49)bU;YrF1MV8jh>Nibe3sISWF?sG-aNF1x({wKgfM`)Qce>0Rvf_mD5n6{3OBy(Alwu1ZK6L_<GrE|AGMLO9*eJnw@(#$BjbV;t-`Ar+a{bGQ<q7Of}g&7Xn_Z%-?kkYQcRi+3RJNX)UxeOt6#CDY8yBica4n9?Sm?T7;!i28CDtQSfK;uGAUq&y%7TfL2D+x9)BgFokt-+UT?!ny+r-oJjiGseD=@D(&(6cZa0+`g#UuKxC&44Vdc@sg->l>L%p$std;UfA<X{pc~Xs;D^*`i~E$`m9*`KHyU|C0R+>Ul|2r^<;X_YC4HCw58mYxEO{D07TmK&H?Wkf3QrG%1ju1j{PR-;$?&Ts&CP2ZF8oc#cL)c)7(*ffvY954RxGFceaDI^))5d{Yl@$17V+qlW~mEzV2t#GAT_^yM}JhXPquroHS{r`MONk+OPD{bLqHY<(9Q)e0TMZT@%rdtLMtIs~5S*tMRkU^9=CqS-+Rr}Ai=JPogZUqC_O@W31Qo^1{Iz1kGE>`wqEDSmP#KCU4c?~6|0j&J4BzGa&q%S5k0NX<bRmeD%;_3b$zi*%=hY9mRTddxKeIJbn7&m!1{#O2F)Q#TrU$j`L*NP;>qrP~MYIy~<n!FY}xad5Q;lu)5yhp2`nV<U3F!wpL!+&|;MY1;zccZ9K4nY3o_`g5G)k7>aAR?uvK&2n6IzB8Dw7rr5hkUCvgT}!;bAN6U(ktBKSQT(@|AzBA9cL^U(Oq@_jsbM|YcWOgrtNT+h00eVw1CFf$AT$(#oGtT8enN}>9LBf;75o|8p@<^Nok19&D@s7)+k4Hv>XllNORb=m539x&Ol)&C$(Nrw%H-0UFLFqXG(D|zfTlhz>Q>&p5K`j_q(lLUS5kHL7wq@CgVw4^qWOA$EvI9~iw{xJZb=I=G5qaP+AS+5IPJ^ZP9MKE)L>VLd~?7M>UmQLj7SK=Ev+P>=L|lYUo;8v1>UE;Q!IEs^%iq!7pp$fQ^qSGQ7zgoGs%KiwGcKiN3)hhgg%j7q0d(=P2g8UJ%MVxG@+|@GF3TqzUik7>JRbw$^OO6rAnSkk}n>N(BFk@ix|eeOtTQWG=q@14`|N~+RPDq2bo27R`JdyJ368*jL$FDDA<82V?#<mJMEuQBwp)%%Ekl=iEtO#?Hv#3u|W-Yf%I&A7XSCMQsn+Z{2|bPf};0VhacC>(DS2OuO(@i)=<U*669M-2T7aC{Ho~OZw*9So-{d?>H?c7y0{2a$wdO<NyK{=+3l5_ufwH$O&`F>)!HL!z>mr&ou*x2XyVAAe%hYZ?7am0U>gV&{N^dudcZ~I4Qa!6U;U&O?E1>L8?sQ$(-*ThaZg<Wm!@OX1Z?!XA+^T#%2iN*hKAFFhg+>WK=YGfGGNG@l9@o@OeXT;Pyiy!#%=CqS#v_8>LviJ2Pe*HVBj7zRcm&d9p*=mHF4-8+A{Ha1U$({VR9ZDKG^c;ABM!?l^q#_7#Lo+7h?z7>Yr_zVHVsXE^v?SyVEja;92V5q+x;?Of&>Eo)RqPrP<O;#y0wo0fVEYuw<Q3LqksNOe$d;Kb<RX6Y`Cd_jC`_RO(BlN29c)hJ_63Ex#RIec%ZeUSWoquOuxX?N!OugKE=^V$o7Kd<Ix1qY_D|+u#kNP~I0eG~i^zs6y=QU%p|r@*bm53*Aa;pDJuLaW=&-w1`~Gf_<K}QBqhjsqD}eIKCyk^|z^sLzUz-HWEGHMvs4Zqi0vAy+*<MLRg{WE<7)xz)dLs_|{My94>6ivu1Tr4kaO9qjJomEP+3AT>$=xbP08inldCEq#j`pV#Krqqc<9(&o}=b-?m{zfv8zVWQiNdre{S>O_6R&(mpP(kc3Z%Si4=bCV!Eg8TKL!UbzC}*u&CPiReaW3blpo^4UlR;pKw;ml|9$*<4hEe5+y(Th;dTpzrt+H&S3KMpaxY@L5i~-9j)|PK7RIUDmvgg&+|uh`GV>QYVCJ^iR>r+D3NEK9`QQ6#y45a@%+DObeI6x*qx{;kIR?PRVTFW(^bfwA9|bX^}MmTbU}q@5DSGxcFZU<^5NGfMV1gF_zGzRwCvPim9Xq2<~mG`duD{L$}lw(E}8Qh^6mZUImf-GnwLeC>;#m<+3=S6ESZ$Ru|OKTC@l?eyT^pNtce^2)yY;pN~LS+!2v-cHa}*zfRix0Wi|_-2^13SeDQe6m82jfRxsi4cgTp&h8BTaPVCHDo0~9+Rn(O?&S95$n3&PP8XC0cZ8pLm8ZQ@>f&OLslT8|9nT&I9=?Qp_9ggl6KUopNVcjlJ66>*P-mXh>QvT#J!%BcXx1RUUiK>^oX$c*fn`CQ?dOY>S3W{8BWj~{*Z#gM%Ne$dKr&f@{csc?KA30uVwfVj$ukTSCCIX97{1)EIyT`gucNbORKoI7?L$CMeXCx_pAadRYQ|ZBE!VhzbN_^JvN7DpIsT!6Ptb9~<tSo~SCl4=8<+begnI%;9*jTP%;>Og&~q=Y2m9+{;9C*Hsx$mL!sc=~)Q1zr=3Q7)$&w~~Rq6#_AtH~N48~q~oy#*X+LiJ@`C+}H>!T0>re?EhL?9u4efCR!uV96dyt|D-?zpZ}LcHwU$AB6`%b9C0gDf6#IE^Jkb^eIJ3a6`~Ncg^%b<X+LZWz@<#Lun}PE{DcDlG;Xc;fhVgGLZnH>9=*>556CJfj?7%uy4U%9$7t0MLCdnb!cZ%IY>&V%JdVKLT?E4BCq61p6TE#Mms;3{V>Mr&}8t>&j_llRA><lhzcA56Y3GP7W7Pa1H%KCDT1stW|u{kFcyh03H%+sr?=icqB5Lw}^Y5{ZC0a%Sm(e&VLM=G{TZ|+}}#8%ABzG?B}@o-fVf5ILgRTi@wxP+W9l+THVL&cVFL*gu|BR%O;|{fuy@3H5PX#!ROstt)+wk3h2#$P9Hh+kDRqm_tfqy^}TRAZvWl`efU?P6n2a3*k>^VTnCSuRvBu<9`1U=E4O+$&jg}l^4&N{stIkL#&vS)5h-LtH3?Nl7pa(e=fQ;!p`|$Pg;?${<TJT6@o0VGgllF(r)yaABt53O>p}?`@J^Jn;pgtK$Mdj(V*GHe@ZtDmw;zlLLtHT`giFY;%{Bl{$=YMVD%0%UD;v0kfzO_*z7siNsE7o%U@@D6Sl++k8R%;`MjP<5*KkFY%Hw3sLmnRSF~oDJ6y4!6p#)Jl4^0@OP^YkVQC9G`*u-RLz~Quzb5w5*@-ly1s2GhPbJ}uA!dY_01MIG-ssl~ls!L2uc;#tqDDgI2a}FK?1gNzFPl0nZrpLxMe*$wxvSxbs_*h!b++WIscK1v@kxm!aQ3RK}RrmvOeN;GmL?F2IzUU`L1U0kl?r&(a3(~3dgK2HmptA%hMVy(T)D63X4gH4DAIMHx@>4f3Q6zr5HBR(8x(L9_4ude7xy=iGfq%a$xapqex%`1$VAmuYpn5Y5Q-8h+kcH%U`wKa^2kGO@LQN~okaZhBiTpU&fo*>{;{>yw8?K*UEoW~3P7%gO@888RooyF5dqg=&`a5lEqV+QnN7!ET9F0Vye`^LoA-(%zHG~%Rd3y+XVFR~gi{5Z37?Q-2JwXuguiepw<qRUHf*Eq@-ZIagejr?pXU?3leZm3(6d*Yk5aWRm2E`ihsY35vc=m?xbI@irKzcHA_?xOON^}R2xC9BPoJ+o1^U|w_OTuxRz2p*6-3WqC*Y3-Ei5GC*icHJG3%2Wg^WYp!#j5XaykJGo)>G#(UMa8%gkw%)S4TluMR~Yy`S_WYVV$mR-y9_1S+79(iA`N7@-y$K#7Rmmt)BujV5AV(RuRr1*n^UU*Xlj3<O2jM{~>~8-K7y3kkj)!nVa`-64k+CXoz5_r1@gWR1@z==T9s3ofPrA<mIs6qV5^|@jFZFYQV$c_N=t1+vUL49z@);-tO)M1g8Kq*cY{DE<Fp>QfN<i-RRR-v5uCN|MIT&(mgsvwy^dwVO7LReVIK`;5Ss|4;an8aBI#!O}Jrw&+tx?Xv4tPwvkiC!7a!;(LbT*nz*HSCZIb7JgsBH09`(RU{H|P#mwD*;-v5s%9^E$XRLE5dU#lYiO@BbwSLKy5<0VEfLDs<6AaN0hsHB8tKf+RPUWKjn91SjbRzHtb<z0&4RTeNzOJT_-+*L>GrD4FY^Uyd8XjnxKfrK{x(zvAyiMh7^;&p5Wfjk)0`SP-4a2L|)!KEdKKG7(_YgD_+^>7Qh2`y$HPv!<Fi0oD+v}FF96$9sQ6p0CrlawVKy$68VBjZ<>M+RepQMyZaUM^HcTd5Yz^f2NYkrffZMZ`#65`_EnE-%CrGd<}@p>`pDE4=YA~>h5Uf&|HYH1k{G_^|oar>;|!O+X-``HMV7P&-dLN;Akh^K_Y`QMoEjeE2Xos_EKO)WSUs<N-K!1v-=58Hm|Qm;s(n%0ZRmV@TQ9Gxqdwqsh%;AlgF6+3&bbOCQbLZeYxOEs?v_~^>zt^BDz@GqAwcw?8U=jE(DUDos3Q_e+=ol2b$UUr`a$B9E&yCL0ej3Aqo<kb0>@9iZ#?W}7x$TUy(ks>;@Ynqq|*aNINE-Ybjqv@T^3J-Jk0k8+*<x<?1B6c;L1cG2y4hn%f+Gm_rSB#Ul<-4Zo)JjWk*q;!xy3lt0ynX%<Ed6NbwHtn6x}B`>>nb@4B=T4uB+h2<N;T`?u@x|z+<*5+HduHZtd0Dn=7>5=K#(mbmg5LC)uE6pp<K-oQdf5GsJv_$`M&f8qE()1Y~=`LYbvUV!-Q(LFkmwu=QyLCOLLytfdCWu@hINhpoBWzGC;o!jC_S~-neFA;y8h%0K*Dmzn<T^)NS&Bn=DHcH^zIl^!MG2WJSOPD=b>?=umE`TKy2%mJqzrCIY}pjh)Kd*co&m!>EA}URcW|=ki0U$C48V39_+W+Dr9padeAqky=ozns1b+7MD&KiZY8Vk&&Xbs)f@!u2&k(@gppfpV}LU=V7Z3)m+5H2g0uPPt?0yF=Sg~yKvr)Pr`1B34`4aSYgtWGEJuH<XH+PFN!dId#H_F>oPP9Z5gBT&5SJvF5A9*9#B@-xYk6gx4|IkMRZUjqh$c0y<yC-gBRe#=L+NQO~~QgSnYBE`&>m}Gkh<NKF|P+F7w1_uWJXVR=WiAED~#o2_D+mjvP}2ts~<&C%8?~`ivrD79-lDlFn5g!5KRe;Ekdyk<OVlu@;3mD3^t(#j7#JTBpp7$OgD>I$v~Q@)8K;0#W8_d}`2;%S6D-uD1?E@5ohi)l@L58b}k|+_H|156DfHY;##Z*_w9B0isrJLUveQoS*0=IM+uU5r!@`O!gRw7Uz@lu38`(7vW<V*n?PC1`SsBbHG~&_8oQ?D04Rq*}=&qqN)@_B`&+E@8cxc`?y|Pl^6Q&dV>yzKcM^)lD~DDbqE;y&tCeKjPJg6aWOa%;eO;;@&9#Ig}Qw)JVB(bYWR+jO;e+`Vq=S*&X-WW#(nBMkBW9P4VYzhCw3fpt)-_T2o1crB5{z0eGlYO33q3`JR#P(%$tte+5|Cn@Ocny1gIqbwm~x8_`<smt}XkDA#hDKbJ-Y(<)%-0n6|3A$@N|w?rp(8aW5#4YtpV_Ir`(8b~l~H5#zyJD0E_ZUT`)YhvcVbK{0~F7}xJ`hB%r6s6Vy9u{ahe)B;5Je4Dss%wlKXOi+84%8^nvZ$6so1McN<|41V1tAr^Ky>8d>VA)9ZZOb84W=orVX&nQG6yY{IUEFb>3aO<?8l7qcX~c*x2c4r%8TD#&i)Q`@r{d#{p|FOMKr-~r64)dNw|>(9pZ}cOnVzbO`=9U0g+aLNKcA8+8Rq6v9S2c%YJ0L%^A-m@AR?K?LN@W1x-LHlqYeNB1bcIDgcAi9uJ;^hy}Hd|3XWs+nYa}=H><>PxlRReJygZ#M4Lb+w4)vhVv!>0ROtj=p~wskuKZGDamrWt5f`V?V8bOdYweqb0P!uzVri$h2(hpe&&q3HERmu-q1D|74G5+;@G6%9xrr{28D})OnjjU21vqLbMCVW5aABuCGh4t=V;knJ8VMBVtCSOe>pq_2Gd@h@x%nA|nJK<LlAqUI0*jYYq1`mZ8r(zp<pNt?c)HXJ<nx6CpSYmICgJ&Ell&>?9~12B+?0!Qvg0mG35h|uszx8Ls-RpwU>+D`lN+ivdX~^C5z-oZp!f)_%<F=U&}@}zs8u}K6|AXNt2MNTM}@NF+TT5gX9yFYAuj6B3iUM{YFpQNXy#>iaHf}Xn*~>yrvmP98T;^bw5GFn@Ibg)e7x)=U`K1BNVGV~9gsvpM{AnQ#WO!zQ++p%GGcJ{$@W3qz9L{nd**ONd@f)QEP6}TI7E>{i|&G~CoX`E<=c!44bz(?N!BIco#5e-!|e)Ysd8u{7D8BxS!r%GRSp;wbqm)7dQa`vGmrCqU&P#qNVRCh5B<#+T!rFHTxgZl%A#A@imdc(+1CW<cWQSxj#okJ_>Az*Qt{qmeyp;TvW%PO<^}PbM^<oUHUiY|s!)@B2T(x7O$^`oIJqUFJk{)MpnIxH(uijWDAq$92p4M#8BAu7e{H(py#Vuau1%?JcetC9Lt*sbt{ea@u$%-07*AC^-zEp(1@`D`L@Tb}-j_ogi=N7i0CAB07GqS%W6zn9!T9}qbRvnukhkC(Vg6<@zJCk8&<=+&uK4Tu2~0ekiDjI4Eg7AdDxKhigwWY@rnU{;P`0F!9o&r2=X5Z5rV$>h8+cfOCj=@P=T5Pr#a`YqCLt-Gr&&1U^Gc8^<guUWST56GD0J_*{0%(^)g;D&_8E4={rp@thuH!L_Uq5YO9R&0%G!6w*Ifp-z`UrZrc#EL0|^Vq)*%@MKK<MG%{^bOGuRAK_x1{~$O}_Mt;IeeGr-1DCt?2at~z<XK50;La5x30#PsMaEdCIX2r;ofR5d~Tj5~`qW;+lw4L5p*>WRMl#23IYlbI!qU?HIvg{mOCVht+iHoRxN9CX3(u_T|9!H?y)Kq_fwI`u{h2P1;Ocz_ou>)gqsE@>W*53lv-A`4nRnnj@;Qgkv(-P~5j@ps*fdoO$@5h`frH}|^!+7{7>KCorcU@ueB(A!fQ^;ju~t8MW*uLFj3{j~k!oLS_xt$j#86Y%62gL0d%LXI+i7k|`eCR0<&|7(eK0S4}tzIm7@PEl(f9qhq_L|Cc&7e7&~4HoQC2G$)>rRX;<l=!XdFN@MccQ<D@x(vpPjzfHjcz@FC6&wYv8IJvGj*5OaHQ_zjBwBUP@RG)8gdV%yDqZrb>FQRMfDa27EX#%2chxEEn1kxTU|o^9w7_d_r<LWAS$x*DHfASbM`33LhF%W3<`*KuDtkbwt?P%C-_AR#L(c)!NF)u_cvMEKz{tmJzQT8_t$KzmWP$G;+wZ2G1FgNpc8<`I)%1@q2hgtW-i1B<h%^DD#eO@rz;2#N96*a);WDYb&a^`9q+MC{6qpdU0<2bMAjTOfg_77sdpxWkUR)mAHFR2mHU)4s>f-ML#~lcxyC!)M+KFT9YrM5ymeJwJAeTt<J{=(!mP}aXL+HS|1vpz!I@oDam=2DhY~9AB;lABf9q?fLf47*y^By{$%W>iyf6=_oT+@6tN;Bul%ekaUYvXWF!PwH^(?}F%Dg18~Z~V4^@|7`sv1ukCdCeD4*9=`%aDMb3N-t>IBTX>P5eF32W1blBc}HKSPVZP5$>**S=~GmUL^4;v35ss8OZdz^cP%{&&-SlwV#iHGhuADN$jl;`+8uX-=XXM-Vm=rM!;BbEVb<Vd-367OpKv%nahQviI3_hT8PZ-SYsmbnBFE6B%DP4kd9L#wA`lROA*cQ16;7sMzm&-F6kK~F*chvuX!r~}>i)n7w2D@S3yFP7!nU4HGHA*Itc(r{1e5oL{55d?hit4@hAJgj)m@RhztdCgKB9p-$TJD^VknNfTFpDDGEEQ%F4?FAGT8pPU9*2jSFi|9;P7(x5=hHTu{w?eQMd*0#B^&Rx8aOVEj#*Q>HNlkzUqm<9;S<RI47B$=C@M<!UUd><#n@9PP;(3wsHS77CQU|ZXNFA+3Nbb^-mMb3k%T$sD3Fs=1Fe=quEDkPF7aa1mlx(hLTCvb*hhxDlr9rEwoAHf6Hfn7xH*!kMmxA4gnMmd<67Xu&1EX283Q_rOO^V2VMtK$)I-xig^|iS0?^r;jWgs*4~3a(*wNyvOB;CIVRQ$Ya*>=k)YvseiPDPGgB*ujR&Pk`Q!G0>QM-kr6n2_x=a>qMY(YLXInYaf7vm{hD)e23|WW$=zAz<H;8~I<UqZ=r2#V(QP(Rmy-Sf4OV(z*teBAb+^O$h7&b(;r7}zV&?mcUp^u{5r!X<BumpX#O-}}amLv+8#(0=jh!%#nE9clvA2M*l{tEl3vS%w@Hq^+hTsd%poQG~Z73@W1*BBb4+g+JJn=t$nT7a7Vgqv-mADG$<<GTXo+6jU}Oq5lj$KFJ`20gJ-)iJ!XS#~RnVo-T<#^{u_%@$DyzzSioyh}6a{QXV+TMf=(t08p_5lE^&KPqjjOE$0T)u_v}yV`uF+C#Q=4O#Bx^(84kSEm0$JG#A%T16Zp?|+!lP%(~}jg_qF6sl|zp8jineQe%23Dyv)AbQ$9lxf=2I3eG`oTHLdSk*eH_tI6a6ODA1Vk4zzE-p?x{GDnl`Cyki|Cq09>H&e_fwE3FRlXOWNSuDiH1i(4|0Qs5paU`}(lBR>v*Mly=hEl(8eT*2-1NlT*N}|umM#2`VS{r{WDba+7tI+e|6&^Smt#OR%(@F$13d=cfEvI0mw6pE{J<Y<EPYl>T>S7c)c1*E>fTI27JeAeWy_qcYHk1YZ!7r~&>V8|g@Kw@?yG4_>}2|6sjI-U8OFtS-bT%!<ebAktuU|2cWsf^nj>CBE}{mO<9+=PE}l{{T`zNBxoB#B@y-|yI_?8OxHHYlkhF0;ew#kT3B+ln@)iRm;`-~Arqm~F{$qfguVjI+ay%+7<5Ds}ROdQH{^0_56rW+E(HQeEC<aB?0M*wYfPfZ6nXlj71KeHK{j{w*3m34Gtd1`;#1*h1Uy%VsI0esk@g{o0ShH<VV7S}TOdm)kll#Ns17d)5{5$OBl=YA;eHfH@@XSNjf>QPnnCyO58g(zd8yIYDr7oa}l6cZ3hFADV0cb&lPNwYl&#E_!4kD(L&gFCaJJq9ECpwA{hf<ih`53L)$0Pwem2T!v^Xc?z4@h$Oy6KH9bSejQ4jPGdCVZ^RsaSh7ld2h!rGK;zG?2JNr6-@<_;*e>O%VQI&SDxOTiNBHxrqS|g~iyK-sT9}DakFemCv%6G<4dFYOr2_j%>%eCa7y3*L#T7;l!nwEXbD-Oo{kpq{}^EJBL!Cvt=lgr@7_^3wi{23hw=MpIe5%F_MK>$pEU%yi!;#tP*}{QJ?~7;o-ffDBflyQRL%M;%_HbhoRmIH;RujN4B!IQvAP&=q^oud5Wlbx?_2(j-6vDjKliXQYm_~GqQsd%KH9HJa&J-b8=+@<``V1eUxqg5}e`btDkNx{Rp}DUj=Tc^J(0S4PUvk2%t0=nwm-DNS0sjQMZPl{tM8LxAv!|r5WZ1gwph^i%&{rH5k`UZ-pqdtuBh~JdczfMH{l*vt?V=zaQjVYvo}q7LY|Qa${)9kXATJ$=_dI^>hnzE0*O<tOsoJm-!FSIO_5ACO2o5V<9p$5~axcRRi<}kDJJSJ*D@4F&i)ttpw;+m2<{8*Q62-Q|rP%iA3w)Y@AG%Fhr?iV@}<U=9)JDR^aG_a5_gS6KYCMqywx3#InrF@aduWe6E4>tdNKyzF|^ynU1ae$|Hf%LdqC##Ihp(BGqfKklaA|<6)0nzCPKrXnnvu&bLKOQ$}-43;l9*b`icT;dJA%8e!wT70AM`(jg8~Ga7(HDp^aaB^ri++s}pz#D?mlr3XNOV9hOYFqX9I;iW_=P6B!5!jV>F@%>cTY$U-cDfHDg=8aIDN2p8^EX-Uay_TEWK?(?pfl^2xP-ZY)OBm%xQRQ@COKu$lxFye}$FFqYeaPS!_MGvxM*)bS#C#o~2q5w4T@2n>2t4!14GaOu*oUbbT^oAMaAAWuxu=@TwA5^;uPW@FOd&-o`oryYkSX0#ndhp#TD)qfS!FlC7J)jCWp|aUm4`(MOl<puq)MK_6G&i?zLcU&Gk4%Yb$~mlmTF}xCe#E2>5nQOTKFvN{iXY!)h#jZ`>5EP-N((<u=0-%fDu_>UNHjJdKwTr#m}ilM?hjc??M!>YOJ~<<VaP*vC9iE!HocLxCBy2I!|I;0rf<6&<o!kB`AkDT}-Zv%Eo>2KN9dIm|T<b*A(U_kxGj)ScX~85X@)3#nNVmSYo{a#uK4+HWCu%{Ph^6IRmNnuo$#tGF2l-k7^)YipyAispthr%OH5K78<3@6Kf9qQlLvP287jU0MtCS*uVd%CRSAiTv^-k_~J+zr|jNtE<=g0%#E9$t`q$aHLER)Pbnbq`Z*g+zUoAfjp(5Z8vH4PvF`csCI-?KnklbIy6GG2eLyBPT@CSK5Vz`3Dd#~IU_VLqAvP}S?CB>A<bkj=iHD`>K(KOzb(_edHH`d$F9H6rVvh4%8WU~}w>_nre!qPk-5^hKL-aA4UuiNr3LzSIWHJx}_pnw^3C#w-A~=8?4W3UWhmk1JTM$vJ$>16H;9dS1)}`Ek?j55trlIHoY61V3qDgJDiL6j9C$M~Ng5cuyE=Mb$8aFbZE*1Wd2Ke7cxBdvRkF33!j7E>sKWYljh<Y#M-3m~g)XkNV;kNJ~1vWi$SGs;ShLzz-@uR<ajxR#+wD;5L5gWJ)MiPOEDfGuZ1BU%8a$c54)pNtvof+;*cptYojm!vHJ&z=K0{ijMz0(L5a!h9;DUTedLmi7d{iQ`q5&OG|T<IDS29}*c1csC)-^5A`cX#E$dv9}WrcX8J=nJ&BrW!z?+4Vy#k-t7e4&CGyk4CVFZ}k6sz`BcuOq~gEG0%JBvN2@^i5;$~_#4|5x2}0pMtdZnVr+QsNb;d9944F8?I;t2F3A$v{`SHA-<7u)ois^ymBt4o7(s?Oy{NajPMC4{X{`%e<KC)+ro(nwrIQM@3P67~Nbg>D-Uh~KK&&n>(#3oN%!qls?infVfSet{1n|ocTTCGAdW+w8ij>9YWgwxyg!#V9QgFex8Q1LBsJ}M$)fd5R0AhCG;{r$yPkzvzEJNsW5bix3@7568G4!MCUDm|OW-h_D66@um9kSpD*|-q5@_TjjiyfHS?Ztyj2u&c2_Ho4m17q6zb{Ik2h^}Np5~ibc%K?E^{c5al_`+$q3MH+N`2Q}Tqo{^9V|><R?hB%ac3oD}BCp;;cQd?rplx>eD)#x*r9fsnl_)5W1NFPa0(62CiumFpx@06raS6$O7|{{@0c_&Xo?sg-$aAtBK<LM#c_*bx@1!-M^V&)d6Q*1RA8-Pj#}*}sMJlmt5H~_(piR0X6H5gzitC~$Hbmf-akC~B_P@YNGeTsFT4G9l)U}|X`*fI*X4nUmEdA0^6pW(;54L%HXveVvF0Z490R<x&z+IL$>hIikGE7ETpOjOPubO*Z!o$iK;QZ?vW&pT^GfeaZoN5NQI5{vB4>u!I5Kesn1o}X7OX-Tun5l(u;R@+WOlfg$aC&K;;$6hH@Gb?!Mz!7I-3`$|_KJ%97Z(b3<-8uSiGwy79WW!oXp>;}DtY^M18Q&l1#Xg07?C790Kg03!8fdAqrPqb=B7qmI`cFxH!~FA&*<S<xuNEYNVP9ExQJ;j<86EzO%0o7!Hs}f(0n;$%3p31ApJR5E6l$Aq^mt4NkYOn-j~4}NkPVy8n=lmkb!GK7;Gkm#Ug#1r;d)NF<}vEwft3QDpvPJ!-vTQ2L-3oR3PVTr@+9dezJW(QqUHqG8G7Ll|Oei6Y&A}s_7}E;1f?!j#J<*?bHN&&>TQU4PhQcWH5InFfY|?QXK=&gui)$rcDPeNcCe7BXeF%?)J_i>z*4>2bqe6d6$!zC=s_B&rk@TEsQ9w6tuFV)J;7|vb{W7c{2r#|J`nGKv!*Vulg>3%X4}U8?xM*K{`bRD9oQuDQxsGumWdK0bD+94Nhmf=|stv)IqEC{H(bGhJo*XH!y$=)jO>w&?K82uCM)lO)p~%$@XXDGAhb>$yM3gE7Xf!pa-5S(6E(9am{J@^;0xBvVzb`ti5^obkr<K!)J>LnGJxKeG2Ic)(!iXzt#vSG~L2!;9uG}5XBmar}H^4$6@0{EGPjpKKLaS40TpVKQKpe7o5b$PC>B^B+0&Q!I2KZczy6D_OLnOK%=(=tCW@0t!TwSzmn1vpzeZ+LVANip2Yn`*XL3;jmRK~5VDU(FU}_is9;dW#n+()V5cGQGu?8xd8B^hjTxZx8GG0H41VXI*`{AYQvM)&cnu8bv>_CTdKEQP%1gJb1^dPkuy}!3^_<L5W=WpXy<}%+EXcAEvU>zAqC*JszwWEml6YPb>ejFw)=)dlmJ8sC!vYPaWuzw1?68=X+W8?<@@B_EXT0ilBy*x6_|>V@GZ~IF{MNV>hOC#aXEP*!oqjoHho(1&csZk~0jV{NH*q}AbQ*4cx$W~CRl4xC-KK>}RG`0<N@)#+|Il{FnmBe_#(dNNlHpXRj?5BKQ>VI*T=cn}DOGddKBX=D)ly)4lz8oPLb}@DaTG~>a`OTA+st4tUYZ)QE+n+p$H)ciH3^t1V5w04Q80U7no2p={X$g*LRq@NhJlB63j-6?S`QN3$cXZtT{j!)r!1L68-)C#g{0=yjH0yzrV>ihUUM^29^bpxyxS1Oi7fIhI)tnt@7yIV<VY$qyGi3|Y6Nc3@Gr1G8zc)exW5V8_9usybPQ!Vi6M`AK#V@9OtgHaTmu`R?sp(3G{n9MD#%oiT@1j3yS-{Q8-ob!`a>*j9_I7ps@|e-2&x2+h86DmSry+ENdU|S3sk{a_UrD%f#)wavnQ$`o$9w8hsF8mQt$E9!|c*m_@m>K#2%(jc~mH#%t=yi3uTCR6g5FP*r}cpapH8PoZym-z|umrF*Y6$7RJ>@a#smZ5Lw-Us?W^!$S6`N^nSkf4Y|--)C>$hf;wu3Lws7bXaLP8yb~3eX*zDy;x*;kpd?{@dW7>=tlP}GF^B-6{@xFY-tlha#@y|=x#>6<k^U3~JPxJX>lJW8LLeHma;vMPu2CnkD#QVf+nIZ4t6;?&X`}%@z<C|}$Wh(%Ajv;DhVc4psK5eJwi}WrT(UOP(cOV&s&iw;5zLcKz;9$H0Tcy;RQzp^R##g{E@1#(2q6h#0#+>=46Y#q`5|cm)^daBw-I;!ET)SmQ*R;K;)(7T<CP6UcngA~^~K5xY+FgHRWJ1tv&Pc^-)Yx95*BnIE|+pSRPq!QVYz)E6CnqEkejbd&lDN=W6`_~Lcz?Y0Oe`<sK=tT@Uo`t#JpGy2G*3zv7=$Jm;{p`MMGK=#++HN>*AN@Qa<vk67?8$*)Fp{VC&86jU#7yzsD~}j7_n@hguZ~Rni-r=IuKL^-O8zLuUfH^L@Y(OEHjL{8S>9x^K9Z)EL*-oPIt%5bmlvO-h>n%s`hyR2G?I8?M%D%%sfrUy*rs!#oF5G(!`x@;aJi4h=$4=%fWWI4>ZKFN2jY8@-L@RVbb^VNOI*T<RpF#(BfxgEN5<wgBzyxy<O%XgNk5y>kr~M9H1k2RpjjCVWdvDwo|Pl4MRXar|452#O(I(M*h&=r5`SpQQYWv4c4;Qv%n>Y!flVQwVfE8QgzfkFK85*pWGX73?m}P6;%>^t<#aoDh(F7jc{O>KYBE*7^3<H`<=jyLCW2Wy}w+$J6I<#AyPoJpOf}2mYrNRLmnH<%Rf^DHK;IgMmvS$)HKg&WMa4OT@wM>2H!$?K=0PLJjK_^m2asTK=q7#;b;}m5R$yj`h-Dza!;8@U@$ia<M9gVw9j80&SM-OPd%~XkZ53#*Bk&eshyT(87#-zUrA*mBUpD_Y-nv>IIuFLKG;AzI14MtJ-R2m$P6Fbol>N1ge_HEMe9+d|fE_Izic7$}}i*_Gq!=wgQe$v;tjYr`|^PT*?UR7R;_sOSRY8>PA94Dt3{cl?W1NnC8rfA+k?^wLRTvk)9<MHa`5Dc(<qEL~hN6o(U^Yn9Zlo=9$X4SU1jG{Q|Vs=f#T9EJr+o>dTo{_{p!|G1Y7BuX8RQkiTaB)Px$;sd7)|f7gFzIpUv#bc5ZD_pyI@pexx#RqhzDTN&zJplW<+9uiGAk7`9K%)K-7l2Myh10+#$F}rfyMlicCOb)<t<yj~TxnVB-Q@o5(czk0Q*rETZPcI`&_&>thWok8I_L(bsJ~t(AAuMzetge-yq-w>9ljwbfU0Bq&DgLtw74;Kg3&+9Q&dx@AVFnkweg{s|KE$lKFfQaxIVsn3nSfKB(W%Uas+pd7j*3cJMIU3T?1F)waOUXO{HotrV?><<Ezbt-V~K8qArKQ&M*)CM4HSck<|{!`QUrt5AGgz`F0H0`Xr%F5!TRBS(@{I3TONKTX9J+o^;uVCIhiamfB)#3MJ~=99=vNS2o@X0JX7+xLg-d5k3wqSF8Cye;U+vRNb!YSlG6jKTo?JTxJ1067NJR}d%#ugNQvmiHiQNU^PY6TRWaoqnVA7nX_NSm&9c8{d&4aA4}p2biJd{8gC3MdL)EcQA=^I~qS>$iLYE)*3<K-cuZ@#yNd#b;FCvaXV^R(6<Y+&DWVCIKwGeSZbFDKiCt3WHrxA)&f_T5R^r|AosHaxJmAQ>(Edn#;sT+!=+l?@~_q<nhVV3b|xoM_$<Q;r7=dbkgKl{PBh>s=A@pP9u{*5AP7ET!zGGalm*6o&7a=#LYI`v^^bT(XjS8Q6sJ7-5TyM=J3xw=W1y#e==SWy!9X*4vKI&DVFQI3s`{CP$+{=j54v0ieU(-Y>Yy?6vX1+W29eK3XNokUxGe`s9a#pT0+_!SbjB4T-BrMSOpNh9YmJ}SEspcl9t_+^BJHXdO|L0wo&v|WGl=$_Fnpx_jeGZp8|jq{cM8w=emy31Y%y+$x-7|p+9c{ccU?LoldpNiWzscc~Wk(fz`akQ|9Uh#MTRPL_LM5-b*E@26b9&(i+{HMhDp!kTqNJ#qPV9V{oGXT<Ek{Kt-eTG4MGZkCi>-OR9f6BE@swY0_0;AX%K0Pso5?yJD=zKEJ)|r*viwXesie8u@f3Ppsc7~j-j`UZ@bI2w}e73;a#ax@i*WE~xw>c@%yM%8^#3Vs^9@Z86Kk$@=9C2_<dS!<mYyw=7J3NIsnts;@Hw5id@UQRas!&Yw#zgdHUrQ^UU;$#??MY{*6aW$*!3}6kvs{$bVqox_>XcW@S&pqZaOv1TQE+EVAxcl1bD1AGH?*GOui}rf4j~{8(syek+JB?+=sf((Y$g}VUfGs8jHJ~dP;VK&7B7?=HtJd5;aV~?1yoYGfGZUc^-!oV={|0^6wKm~b(I6!i<7S7F<&rdGAl?Bu<3QrHD-bjT!bYZG-yo6W=a9P<$J(vt<@4eC~0YN4xzn!5{dvxNiaUHN+M_X1XhvD0zQ{?*Z$NbFVv1T<;E5|S`Zd;+Kx!;Elg{45ZbKiO`PvDwl&Y=LZPMeENACL(39jqW8I|AX1^v1G?-_({CkL`j>><Xvb<8+IIbLO<^Mdhh@M+OdW;&*36zr215NniRxqj<#vaD1h-!e4XHcHZWqeIP*e~chM39xRX6&Ab(|N-Q(inhD@m8x;tJ4Eolwnx{9v_r4I@6s5CkR8u3G|JQ8%<VjKs;`<)XT<JS<|_qDCduHDLBm@8rg=}nsy5Z)(~H#*4k}}3HE(kD0q~U+R-xQn5%lE@(=m^y{Z_I1Ykc~R4*VVAefxo5iQoQCXWbh_A~ZKuDT^Ng%EN=5;a46i)@NFFVBxWz)Sgtm)UnGqRJn|M?s~;Y$wnXOZpDO&D4=eT1ac^5RMB7XAblN65{^$%D*XIBHOxTz0UTb1d{DX4Gk~VUey`bcGk`(0*=}?A_b@5lf0<MPyy#WDzAgx%4_Ne$0{1K_IrY^Sx_t;3)asID{Ld>ZzNKB`!s?z2kwKBCBm*y>d%cuOrY|L=gc7FYe0n>-cul3Baz%jBFwj6FdKaKK^ygZaGCnljrAU5%Wp4i*DDE1PyDTjHeIrDdVboTV$dB@H-NOps?R#1mA+m}mwP?hso9DHh@X`;kp>t{_K*@Y>BgoeZo$V|&;nv<xQ7h*9C$<zSW%COP9%^fNzoj87{dRf02(y)&Zf~lLjerYNw6_7Y}B8<^^XFcHwi{SZCGLffkw0agc_F%B(=TQ!IMS~$s<5dtthoW^UC`|j64M+N&Hg`ro+0Cdy0ARyiWa>7VClvh^cqoy}l4W)it4cUbAv|`s77g<MQ-n8=2xyUsr9rizjmd)X;Pg>Ja}IrXQe?9a7xwr#mME>)Rk!kQ^nYb6>cr)Hw3p%<#sL?w-Rh`twRS+B2m4mO|=qS&YZ@jHMnF{NP|{dCp;sU*V}&WD^A@+PwCH@6`nH^DE^RlTI*4f{p4G(vjtLaD<T#%wol8dC=4JPHm>5G6ExIC8&T=X(Htnw^hBy&<p5rnv9)0j=lCjht_syRrSrfc){*zdj&4*`TF8;%7_0E11Cc>!2N|DCpaCw+c%<Fpplx)lbf0lQbI$;Q&v3aV7IE(f!F|A7zhz`8nQu(Pki!uGBLW)HAw9<KCa|S%hHwGAz02*rMO6(txKJv?IAGu_ZKljFMeLQUuU3?F+M7yBiy*I&)`*W^`n{ue-tLc{7aL|EvM#TJtsj36XnFG#ivH#>qxJ~qe1j+NHt>*k2Uhskg}&3-bo>uC*6vjJdi654E2U&sH!ZX0KSH$11F1ummeqF)L3ZLY3WxPrgW^>;&crqR0_$67S=Xh;cLvq&rj%qrc9~FwsRwe#c5k@D_8;}pe?9<+OfD)iXhPX7y_Anhq{RFs~JvAp2*o8Vl*-=cn}hUJ@GO+helTxuh(8fct8XeF=_o`<|d9*xf@Qh=zp&W;GfA)(uuzy?#AmR1ofo=BhgZy7De4IQzaKbq(#F#AIrVFkfn{~Z`F^ZvOBIes!1H`w~W2ml`wn<;G%@zKGa2HWnbj@)7p}BvOj?iF6Z`08dmh~6R3rnZKf512XDTPIW>bQ0~pI!W8$DAc9!4rMF1H7Y3>)ui<soCnYYcQvn<@{LZ5Lzn+(x2h6*bLCr*lY{pjb`3Cnx*Z7!S^hzGPvZrCK5n8$R(!O1*`ClrjlR&?51L=ypR)zjdx$6QrBIy7MIfLp-o<dXCnOzu-!VS<!dLn8q^*D!#_C&YkMKKCyy3NMRdz@Bgy*XOsldyXuJzqj3a^d>JRcx(eYh7#Cl$5zA)k7o{;`TllYIt{3&DE)}sJ94kSb*|ry%cZlcd=%i1U^@qlLNcX_cbz!lJlATARW7MT4#nPh?z;u(rh~4{{Bx-4dpfBPbqN{r@X5)@!k2TPP`OMc3V`rmWm5XS)1prSFWj9-!P#5;{7fm<=mc9nw4}9(P`e{1=a9NeC4oC;?6KXiUU6@fEodm?RN{#AvY+f=EJMU`T|!ra*mF^Sg~08A(KpNW{T^O`#ejefOI7o1^n_JW&*k|<$L@3?fCUtAwKF5IgWXz5L3_@5F9h<2RZoNGWGh^7*XpPtTXZenEFW;B6TvWPaP64&AN*xdXMZq3a6jf2AJ~sA%T1>}33J(rK2Doy-6Zm7zb6)-z`e%?vh$j>fUv3si!8#8aZPaPv=m?d5*d45iY{(DI)Of0l<su;xJL?=^!1PKd@X)EpAo-WKicpXsOLvRdGD5EH@>7fM>`Zx*Icq?RLv}k=35xcDF#z`f>A<{Dkj|JJrd7z2qNRg&<VY8=rA|LO<=N~hag(k8HgQn!4xZl2Kq)<8ij}&G<^MK4rpF=GR78w<0Yj-UUPtEVv@6J%*p9*t1zyA_Vn|5-L=S#rbU7Z-ruEQrb($6UtZ}$G}Pu!r`rS_r@7@{m+_+-<iS(EQiN_JIT%&L-{FBSeq$`^kE`y*wvi{`Dp&(|fw$<n1>rzVsX-2N9RkP?nK%cm3tPSg81vHvZ$Wwv<6+s`1fNt$Ni7-!rs%)|@51Un$?Se<!GEifj)i^lv5sAyjS!8lwqx7Qup9Xw8Hm@}8RUs|A;Ca2>bh%=FdjaJrd8|ry8dYHX;K1pa*Dh_6xAnAFHnU<AqdbY3S{r|DAvi2NK4a%yI)t_PJ?3#R-chx6*U6N^qy@Mezp}>0)A%~vngC4QhsFtOzmRuthya&XSQALRSb4SZQyeS%VS2>UVv|Km_k3qmQjJ1P(uky22yLFRy`L-vsw2$(Vj@-);>OJn19blv7Ev1uST<`n7PmrfsAhZ=L3^@|FXdHVEBHu4*-wPUDN8`n*SIYZZZrov(ik%l*%j%igh5)(K#%^+1QWjvb77~uY!u5G%5=H;&P><)~JCZmk|QMf+M%?P<0+kVscEfV$KM*aX0?(f*wX=g4(WH=gnN)f}^WxY~RMV)ysyhj)_7ePoLd>kLcV^tP&jj#9FqP4D6HrXHXJF3(A3X3n+)59JT))0P?8~cT|*dkFZ|~z*Q}Vp9)9WSf#<A`Lyv^nHB3^^A@V=!ZHRSY!EAd;a{TmXviIT1TE_a_HTql*Fl3F5O|F7^C(r@h3pCf{gW&Rf?S9WQ4!-zt#PV#XxKtqN7MBDL&V5J8q5IS!!NvcHH+`@RARvS23K&@T@xV-e5byyhTX<<Q&m{lfO8$&EVz0!hg6CTA!;T^)QYR7J+Yr>MTtB|ly}ZJBhQu+R2^%_jGi(U4~JfIAz!M$7CNxMy|wJd{`inQZwB!uf{6kcbNm%LQJX=W>Z~3Tz}-;LrSo50hYycaU0C~{c!CdhhE_?x?QN*RQA>7U2st5m)pm+h^|}Z&L*&(}%QR+9s|d7jkL<KJlKbUrQO?O4>kI*)6}Of@3V<en^q{F;??UrF>rGE|F~2?FK!nA3^(pK}qt@>jKYhXIyI7NxWDJ64$zMu~18(Y7yi|r1B(Y&f8$;?KOXO$5z)M!$1lN~@i-Qe!p%2_cKaQy)lXtcg(xVy-2N=f6$J)w%{ZCc!236fd1eCRWJklDsO2uD-a*g{NYq<`w8;F3ZoGdy9<N${aL|xRX1eHoo3cxnkaz>!M43z5rz(!J_0fajldev$u8b7Ge1*rE>uw!W2EMWEaND&jEi#tNl(FxlNt$%}gyP*s8U~DgE7e}zHz<>&F*2UXE>$CJaWA7S+445MdtFYNZkhn90xa~+7!VPDU3WB3?`{%)I^WpY<j^YUi>Okq5bDs_}bH<<vvuSHHzB<<6)d2L|JQZ_Eg)Rjt4wL&BFWkO&1hWkUB~MmNfnti)swx(?HQ?Y%9iE0`2Zh$5Kp12`b0e4;yVZ`G^ty?$JfD;K^?9?qiHt5C=9jSkqX)>W1AqCqdVNYgKgg*KcF(+o97(S`Ql6(IoFhX>`ffwO1Qy+xO+kPxMCTX-VF5fSJ_w$-k~kXZ6|pGw1L{!1X6~^r1_S#6QZa({%ExC{87eW>ruLaCR(oLq6BEXolQmLL^~NmQHDYaxW>i1ADv|a+SM0JUYN#@V1oDF58FCN(FzD~@?1yVNM)0QvniCbZ+Jqqmm&YRNela>l`vrjj|MxrSUlcy4S>7RXs^Wl-%dyadnD|V>Bf}9LgNG1bmn5a-*?w5>v8+Q3&uMg?rmup^XA$T)f8hq%U@Q>r*&$gLn_ZM!FP)Vj+Bm@Pb+`G8P1ZP<lY=rR9r_ZRq5&Xv^T&$Xypmn(>Bz(k&q!6`KfY(|=5BC(I!@(QPU)WG7V&H;VS+;BAAvp3Xo%V<8OH9#_y^8nH4g8{l&8CDYLi-j%M6ALJ}p#<Qh(C_;?iYf`bMeg79zJXF&k@d9{`PvlF)~a97X_Ple_><R|_TMXkv4-v)VCU)!fK0R@yf!uHDKbk@<i2qb@|vx!g4lt0i%_GCU*IQk5E)9TYN^OnoK{e9d0PA4DfX-11;pA2agD+T0$H7M}D9Mo*!6jsz}`x<rFu^abragCt~<)7AUI@(FIPWRRN7r9B6>GptSU>~)N4)DBEWryadExtvH^k=P6~Ek-EQ0JrPZF@}NhToN@xxB&Q=6e=y%gRj$2fpzj_-P5-nkT{~SDqW8-WPVIbq6#kq?t9g#Awg#q07rY&f-1#x^F3GG3|`&cXm^xfN`9aA*Z<55naX@@^eF3Q%Nh8R(jnl!?hFp_f^&$JS;l|zv?v&?{tv(j^D*#lgpHvXcfQ=~0r!kV6eWI%iTaS!;gDm2NA@nA%aUl(e`^hayHg_c5KD>YK}XH*FxS_V@KE$elZ_?5jm8rA6624t8)in$)b%f&szx!eFWBYW#E@U|G<uT7!ODi=+9J{Rhq+IGsd#WrL`hKy)(3c`T}HEc*P}=cP)ynnOqqR?h2w)ed2{{LjT!k`Un%)J`P60W6h4mXoED|LJRi~ezqQcDUSaf*Bwe*{_(Oy|3Rd3;(MpLf#~Xv%ik`(%L(_%WPgIYEgHIedPLM-Z_iV%mzj@XOK~J_&7uSz|srEu<Xg(|~ld3giZogzOG=F8r6S)kx5S&?;u*nW-F=vS7ClGlT%ftVgvW^!pS|+rTOLH6_8Jzc!O~~A&6gsQFseq}y5EA-=5evV^$2|7|N50~vF9kZ2<#%2drUbBgjB$iv>1d<d_|`!fgpbnLOZW|#s_32nd?yEbN1p`RAPb?=jBEWjr2A6e=W3zC2Q5x~_}^}3Kz9TyfjsFU<KXP}lyqr9f?pR)WK}yS!vFaxdaCkvp!ejRv>=Q}((d~Bu1#+{RkS!2>G=^+Z3i6gb|7bU4sIQs>Z~ub*_A&?qK>0Dxi{pZeEnXyQx~sjL=h8CX=%c-1bz=2-)<d=gr>-WG%9C78c+={dSgrQa93qglGPVEDmKLx9%%?{!{tbZs_bisqHZEH>eoOCVlC?=L&k79ooh?9V6x@pS$0B}TAy`Am7vG+X~LzZwBv^L_ow*|_<-1sfYiu?L^P##_O6Rk=~L`v%JMbdYUdeDPG*i}&>>76#3WjSXv=E32@MS;bkj$L^OP==z|J=e^YK2UTLr26>gcn;6m9&gWnu-*lqo5}f|v$sz6iA#q{q1m@=Up*mnLg6vMLIj85YXQ(HdMSj3!tS6*vl!wF>@9-<AXy<RrMEWsF;%4TOe6zbH58Lbrl`2b4vHmmsDi0O7XV^G5KQg~FXRET>Ta8;4+S#({EncYD$k3qUp)%M>!5U5Ad${dq`>vRjOtBGT-Syw@N$YOEtePAUIeW(LIAzzK%bmM9woV@FDKkqQ?LH>xPpAcDwwq%et3LSbHOwIlCGgG^o%jsj2pfH>l`Fs?W|bIg%3uoxlqDS{HB`1SG5(osW<@?WLvNrS5hAC#CW77d4au$yviTEWcYr6)AYcE#Ql3@Fgl^a1wy6cSQ3$z_w2f$P`<OKw);DA-r%m)nv<OUc`=k=3D&#jIVo;gNZZVaXN$QUJy`Vz$NaJ6ibwpIUv__1(sD$fW8KhmPmMRndACgl)~#!9dvL3szN{JV1R0lJwWy8$ZO_(C;VFqFJXrm{%1)m{X8aA6$cnH6&Aui9nz`{H@(l;6@rY+7V8#)cn0Da};X*=zg4^1m;gl{(D_)nK)L0Gc5J1&&<DXy%4dCNB$9L$vlIZQCfM)Qv=7tBehoB#4{-~=%bdGfNz~@BEh%MzXDFt`-x;p!6g~4T0Mm_h^5MuGP%=a$wal)b%2(y$Q*rR*PKY0?C>@SC*v&KMx^q{8;5zbFq2Wsg)kNqV{(WA>7&-hLE0dWa0^$p2$FALta9Hfzqrinp8A!7$N}|rNb&<P7lkf*zkL;&g_b(*ZxB!?(FY*5s=kCAP|a^<?|P>^@wuW5qP~J5chh(aL2@zbUZ#g2s4Yrnp0LYi8pJ*)0gLz@265tG1HKi*P_8!>?iY{^BHMroWb~lmuS29My-KS8#{kWHb}rXI3D6}i01*7uc}ZPnh~4uj_MgYi&^UGjq->ZKCSjt$mQ)mca(VEp8|Ly90Pg8yrnAU`frLMk%cM&HyJHH;Bym%OGF|=%OxFkt0y7ee@NQBxfi#d9HXx_+Tz%^a2N=G2o5fV!iw9%j)t_!Ww!WG%9%Cw1ew<{F)NR)hIys_;RHO7+0m#1!r>?dL0kpB@!tB4tZgD)ymQD>Tai&4D#=?;Yf%GZI92#sWf;aDuS^(lZ_Jup=C7b^85CxRFLj59h{hAX9+=9S$a@CUEP||f%`F4av0tRI#gW)gaKMW?te=t`H_!cqnvxY84=iy3FPvz2!-or@;G{n**A|Qd#H9%O~YYe<opvL<1QG^UYI%TE);Ws3m%rWi%$FOJW+iWeN?XdOV*rPSxTthSUi&)&^c?jPT!Tf}lwzE#x`&*qU14<+HWjvT?v_t@JlO$fUxV@J1ahUYZCzQl%J#lHa2i(go7>L@5?>ny@#SdYmgC_rV)E0LuM}g%g2itMtv<Cx=;l9v%rz|REK18(L&}m}pL}(X6AJS2o*9uM-aqAIb0Fwyp&HoE0WornhS3?!!;g4Q3<}xnN!%swK@co@EPs$^Q(rv&-@)zL599Unx&f=(F<l4*<cc-yO?Awyy#<LPmRx9f0hI{s`)87ZdK2-J3LDodwh-5e`TA#~U7(;;w?M_NE8;B-SlPI+cU{8EG9SJmbe@RNEO=%j9|I}QH)H}hsC2lQ4pfD(WhZIcG3$jE_YB_SahGhKv_NphTE+MTXST$6NFTT*1wAxpYGqeX13lu|;@!BqE44%Kp9}qRCrv8k79xv$H5y5gaSr7>F$D1>v#kI>rHs>Sztmm^PV<+$3tlg@&$PB|ySR{0#LM6=w%><%)IrLu>W_@cLx0VCR2USN{iFJy*BJz`99!Z|%QD}?5&a^@Np>_*hLDU^vOtea3)I+9_zPWKI4Uol*%JRSecR)3vUDdsbOkQ7%U$&l=vFpr${;ES+{6sZl(c>1R&06Rm&}K$105~r}m`H!ewXIlt0Knu&<s5s<MqdJ_$_G)2ExT&ml_K=9<R3IC$5VHg{N4B_b)$+V=H*(8#-JrsGpSIA7f9hOZG?c8u^A!=jO!Y(G_%35clk+*!P_?c$d1zcr#~4uBS&q!`WI16{1*M0FRH5po;+j&#N3D|@i~oMCVYI95a;<E29pjFHmPtNC?*5f#y|p1*PGqXxkqiaXMRv`7Rd635F3L&&Pp`+uMnX-cfO#1{zLu2)~OZ@9o0gyLo)`CWja_Hl1))(Tj_1fNCz?{R0WX+0Yd?!5`&v~Gg@Mw$pOuXKCH}-!V3eJ&Cov%e!0A!F&_=vQN@#`Al7$8@nT%EV-}fmv&<^V2o$4W!o$6|4A8=EqB0{#U~?vO6Pghn@|x>NQVTYKrh~5;iE1xFDncfV-tTSHPg3K}<9`9`tl#)r=q!2}pp-Wy$xB=W3n8P*g!Gv?d(i;H5;bz>EzZd5Tg2FSNQMtYbh4y)jb1kwg&pt61cU5VL@8w%480%uhfe!n_H;N`rp)ULqZUT1iX!$@+&e8?I@1o01e;@Rg*YK7gl^NMA)D*)XA`L9Gg5VV+viQ@AY_?)2v?hG7I#vd*edVp+QuEb7oimbUn5W;%@1qfzxrGiiaB$sW2}t1I`flV6CD%H>lPHe4)IGlFwlg`x50MP08Fs8C}Q(~O3B+pB&J;*aMJL^R2)ZD&qbz*nj*&0zdbWn>0<KDO|K5s(G_01u&YXE+5xqwR0&a^m@~1YT1-rrw`l3rQy>Wfz*4*T(59e88~M4PFT})duz!V>U)Ha`aalbed$!If$`c3b9ITaXwJQ<8mvW1sgLzcquZ6Nc&jyGP@}^cHue{Cwq65y$6ur)>h#23BqG-}DK@Jm+49%9x6+(ry&IMw~xe+;p3pIr`vY$GxL7<9@DGw#I45MTv+aRNAWE_pZdZP#JY^o8QRJ|pVBmQL;?5n%!2&uwzdcg%YR_FSjnNJfDN+$r^mWoz~gjJj?k5esBuIqvICKX)iXfxDjzBRRUBDx41U14C~<<Z{#v1cFg=4mzI5*NsM`SV3WjA=ujJ39l<49hmxYNnTWV=q=z@m(~3NgRiDf*$G|y>J4R0E3rS_(&1Y)R+``ydn62j=oO0l%tu(V+L1K>zJiAqEV>qcU?<IJn!T(YwQ71f&)1ncXcX)x1!L0b@&^~K%YLlplT~z^!(M7OLR->BZ=AusoC7a`^{+hG1XfYKWSptI#(2{nmEAwe}xHJQR1GD-R)bJ1Ayg*Pf^y+ni>3{2|$&V^qCo@YCszO?O3ddov(_WL_2SP*$`z5K#s!;LZEf{GYKWQc9^$EYvrCstx8{sdjzR&OCF(cZwNI1yy~_!mI@#~r0m2g(L71RU?2s2r(*iawQ?;Od`zinOQ-tpH*v^%({bL<XYlYRcfi0Y*|u*?vpNklNw1KAN-l_|0@rhS%F^Ms)`A7%(^T5K_BU`uED!V=(|QY1EII*O5;qkJ`P7}1gbSHpT}u1KLUjBu0b)E8fa33odcS)Udl8N9fX2KxHLJt1H{5F!H*KC^EYw4yN601n<;Ns;iYM*mLgxhTsaN9}w=GVvf&i%@Zn@6x_qmFS*ihv}ULmkK=SG`Sx#hNtvEB<{cuy~HmAeLldz6Dd{oFF*O9N6SE^r0{(`+b~fUe#-MmzGyRRk2W*zrhn<Tt-dSeAp`yT?o$3BBIi(hCA9EH&|lvB@LD-30)>{&m<&0$Ue=O|)$h0$uR(j#gmEpu(O)2GsvU2IR8jVuFzZ%!U($%=p`|50u^UP;%|d2QQ*<o`MYNiiDFa-DqkPa6+enp@mZcI+2Yloj{e@s|LLjCdG^34lR*1oNk){K{oElF*_MtrEHNZZx8f;D1yI?k*;JZ2sAoEt(%;VBMMRM*uO&=rqY%t29a%PJDG*WC!|KLTP%Od@V{c@S9JiXgY>7R6`}>^VZz|6Y|&o=LC9M@ewz&F$FEZe-!Xs)rV2uGB(QhJ#$J1z%UV@-l2$woPB0+rOK9!7a?kn-D~an&SN($bnyN?KrcjFf{2gG-UvgQluA#M~RW1S$94L9z2JVZ_#-<;wuN~+CU?mh$p<o6|L+1BP1bHxn9L^Abfk%Hx0{LYmeyRCrwO*xFHVt_KLXz1_OCFS(qAWO~f-lhO;a_OV6HWxvlnWGxZ_#9{0yEjo`ayckqGy-2w-g}F#*Wr7OO)~^)9fTogl|e%p*I;rq^MT)s`RU-saJ`@Htvo&n(+LpTUptZlc@&6hb9QQjm#35+2t<ZsFIQjY9=KpRuZIvO8g$+93`w*m6Z8PYgh?z4Xm==d2L4`!I*0n89Tlf4X)zT-?b?9u8KYWVdNi?n=aJ$rnZ?~T5pPFBcwo%EFF09UzhQ!03c8G;xh_NU6^Fhv_(%x6T3(2N158;pkh8k)OX;Afz~>+k>VC$`6ebfs}^GKjxV@F_QilIfVTKoU=yM-(5_w&?)<qo9i%D%CWd#Qti}^o_XaPth|w<<F%s=3ux$8zgC*XZhT@PAvwu}u0eju~kfnbk%y5oyE+Av>@)*EZMLM+cTbRRAjenuaQYA$*tDP!jTPifS=D~_ugD;n_PB&v}L%|=a0ZWPw_O9SUv5m&T)>6_QXtZ2KXx6@-*0Asp7iOX<NQmyVxhIDg)7wic^3=j*+|2w>%3P@vTDt-_P?XXwr6kEVvCx2>I5_V31Jf!!GY4iRZuL2A47%PD9U=832B?=yzsLyiaFu>g-MH9IKgDf4?h|UT!$>IAiK4mqvILAd$?JlKof#mo8|--My0u@j;(`Ybb-aLy_IIB(Z)F1{n8Q^?E|n<pO15x)klQUpx%Qa|ARLf@!<K>p{X6|9ni2G<FmCY?Kkzs8ohSc+L~eK0Nwy!jf-Je}#ZDYJlTHjpmY+>CX_0uxdtv@|O1Q|?@k%2ygck!YqWJG#T9%jL($5e#1nj{Lfn<Zbg<GQJ*A&30Y@y~8wM$)U{4S|EZc=NQ_MKW78@TK3zXGBbXE%t76EMW0(h~u^n06rIkPa}SwRS&irW`!Ctzg#d6Z%OG(f3K}qKm{OBSos95b%&g<xBbzSZl8cEcYjv3;2~*94$3y2v2w>Xy{16!qg4saGKKH=o%%*(DfjK;7en`0`?7ua8Xe~+M_n0l9EIl=*sf&g)UXX#S&rvBM3D6JR;OdW(1lfCykNhV3-{AB*`qX_S#v!H?a0d?dvvb?XNAU)RfvpuKESY+A~K~=t+4<yS7b>7~%?v3}6E`KB%X@9!tuGx;N<#!pJ*o8s`d~8R!5Hvo##fz^^UE+0oX8NOvyte(ut$HD7SaP4}L{`!AtcT?Hnu?d>(P3S$*PHbd58bd_X<tfn{XtK`Okl_D6YTO-N{x(F_PuzC930V^^*tA2~k&2{O;5x$m6#%jGh%)ZTsY0m@@p%e=wUFV)oL}(-W;^oE767pn(>g_G|U7WtW^35M&<ZtF$chqCx9WDCuGLd;DcGNTL*6VxPFzW^|2<TpHVQK-E5zxf+8N7hceg7NXpXPA$9=Sq}JL!<z;0uU5>R-^ADiPjhX4NeQ*IJ1cqq2^$mQ39ds$s|51v_Gc1X!E<8HKh*Crk*yPCMVwOAXDW`b5DJdPxg7%^T8K5$pHF8YvqO@u3(gL_vTbIJPV_lbmJA?Q43*@M(!s$FUpYQ;OIg0I=Lp5TyRYmm)upD8<x9xAW<@beusS#Ocwnbj;R{sV^xCuzus7*FcbBUEdp2xy7ki%P#(IcpvQJNJ%eq6ak3Or!z|FY${;R?-E2wq1BR4-LkoRGY5DOP@VMA!f`a1f_DaK8%-dC=iJdv?ug9qVo+efb+prGX0tn6itc+EfXTE+2(}vV9m_1=G$hRnhorhBVhnCHgB$wx>)qTiiTA5~jAlP7oj+<sj7F_e<vKvEDAl~N1g||@<M5)UDZWnl!_f#uJaK`Z<!<MB;QYr%mow)wnO01m4M|o{333@%dhRhJ=&_BY|6xv@SWEt5WJ|OVicV;^WZWin7{BDDHu7`lPNl5VMOTio4L}&Ha&aYpYPK5)o^%s%Lt5I4C~h%n{jytdMg3&P4-19re|45$(9naf2U|@C*%+o2&_{4}%>`0(l_(W8(*yiV4I`Y;`2Sj^$h6+_cW6NoryO}1^179=UsFy^>7~#d>6qE+Oi!dWQM?6_7I~NJJylE-@jxICuc8|pR5Y!_h5+@a+Wr9yFGc5Bklr4e+J*ue9RaDziOAT<lTl?R1fI^oJb3U}`)gdWx)_Qtq_UlF!;<mEm>fW|fOi(LYD5&3%pb~ev^&(!dlkmqG0xBQdN`hW5G&u||HaX0hPJOi-8!P1LIz#aHG{y(rMyqid7|^)@v6_v7n;L#eF41{9*4g4K=)$CXrVvsp3sA?!CRRLw=ll@vjv{8zdFU5Am@Ygb4>knv&q^<Q2(Jm{SS4_59xNmTa551F=C7W62}1~eS5$pBAK@C^L!(V_$xW#XX0$T=&C^c=^Fe@>NVO$S8v|6EeN)g)e}tqJ?XJFYG4#L8JUMJOmR3**;pRuPFDrKc_Ad8k6Rw&e^I+iy`TA?ar3iP3BI9SURfaqJ{Nf6fPZDXz7wDzBO`g!OfBB_JK{5p6=#5U&O~aQ!LWKnrX(A32|SDU#2|R);3EB}tF-`I$(*74e;D{8vsa3St@lBuNJx-XG^5{%&@#Wl<$MgW>#K%`i<X&ph9yuVG(##^zI{xF{a29RTk*7%xHX*^-V9|mIagy1vpc3VK3>N_!7?7yypVJ`FNI2%J+WGdB_B<u4EP=aKD+Q|#YqlX?Zbxt1kk!qnfN)b_51N3G`^_oKJ~L=Oq#qxc9ukX@F>mK&(V4m9!y`{pzUCw+UE2m$%iNUnNw9IB0k1Q+#2|a&%56~CotGnH0q5DglxydVwP#}jBzTsWeXQlX-uX#rt2yH`$K`pC|Q&r`4=O_<*C_oCnz8n%`Gb}9!{jgTnFqm=A&hE@!2I~qy8-NpqmA+W>;B|KWrJApR260J~WTynD-jlwlKxd>HVXvQ*ri;i25!)0ew)+!(csaICm0%(Nz{JiL3jkW_UtOEHF8R8(%`GbGfmUBDMi{#91G`D@Y6e9^?7td_Cy`ot{#G4;=+I*G;AyaYFUI49t(JHLxxxyba^DO%%dA=%63%KqpCk2j;9X>zO)nL%cKfx*UPhm39!|&O;g?78D}K>Kd2KiM?~21y?(}08^ncJj*|IxdOJlzFvr!!=XP#CiwK22|@a><YQv`n)4Uo+2y<M{Bots#rD2Gaa(64Pra(_AdAP5Vl}g=93nzYKqvY39MymEZVV;S)woO_6LqS>-IJj;EYC$iZ%Y8IT0F2Tuw&6~D0XdM8vtf<Gu5uN-aDwB_?B8qfJSgj*S%4|S07qk)T~L9_;fZlMT1<Np1WF3R(hkpu@e0=AidTIuF9SDT&1=h)CD^o#Zu=#NF@Dn86pToklK@)%TnjjXWH;DJxU8`16&9s#HH`SJTAn0Ll!i-p&A-Y1x<1{k|WBut6KBK;c7y}3?SUYNEEm_8gr2ZRVh3WXy;YwyY87#vi~Q??F?O*7U;1CPf3_%Kc1<=R7>z-AO8glmsq%y1;i6rl2?XTj>XX8`5ccf`JU0~uiT4QgFH$Dn4@6zva)eoE0XOc3$tfK0q@|h-fhb-Qca~`S?WNx7TS_}1tij%0PI4jzVM11cAEi5tb#;Yq-$gQI2N{}cvaf{MHEOf7JUtutyyjQ$|yCqI_-{T5_%3zgZrMdSIUdE96-O87ZvHoRmJc!HGF1#af&Uom1lJPqDAV<oEI)&mhI{=p|%70sGywc9(DaZi5%jw*Vw_r#C;VSg6wc~%@o>3ZAO`8S|Gw|0XGYEIe>vbMRQ?<K*Gu+6Cv9vgy#IN*`lYxp{=69IOUh2QR4k6*A}CK#g)4WYqv1#B-NlSYHRRXR_TMtS7wU)6VZhnVaX&+^4(SW5}Ece&F;!qG^+(p1B=OwDhFapM^vbXjXVYT5}na5lIhS8+GV8l&5m0As%G4l8$};!PyKZt2$I%0l+RbHoOX$yudqNt1<G*7xsX^zG^xU+U=A^CaAdfFtvZ_*Vq$&N3AQdAIQ9;`>i&*u(jd;JbmigqvP1X~?dLfwXaxnugmo;Wsu;tvUDf;XY4#*W=1aR%@ma6N;cT_wH<%S*QkK{pi1TmCe0e#c9aEQ-6U4PR*A*ZVeelei$S<}c$WY`fbNhby?~CVgzs)Hm^{_MMJ=WE$Wx)Zdl;cx>XF842%r3rs*KPTMumV!)cH0Y*(Va?E+uyj}XJl<6>XlY;^HP1(T0fxP$n$TiS}DO}^KO%uV)z(d{Zq@nu_-%$;b#{JXZJqeb!|b6GS6$!*_kmKsyN13@M}tKC*W;ti|DkywzDm=m&n%7A}e^bKo_qO^6=%qM-zH@upQ)4RNy(ugBw8KvAfb@g!>5=#&uWf?lrw=!p0Q}<gU<ld|^i(w2!p?_*h32N8{3Q0>FJt;bT8iN?)d_5SfD_x~J&klTy1fvH01yE;y%}6M`_BIq^*>;j>}=;A~w?$WnNq@j7rJ{r0LKOyCH}Vp#UvK{`m-aX4Tq&BZ#j(RJlZg<q+R1N$?R<P~U3^Ui*rxH4G>uC*DJ1^xI3s=yHvDa7W@dc^)ZOaP8-#cPsAD{dbCs}XYO1&B4bFZV`M)-~mGE<=>sk^XrDMmIr)96=Rp7B(GWN4C)6Q`*uz9Yx58Y|yN=hM0;3Me%?>6?ty|d}oU;I{qpRj{?spOep!3k?6a(@u{qc7X}W5CV7YqQg-5%V_V{%O7JfzRc<PFn~UAY{|Nb0@vWQ=q4aRRxEVUALBb%aUk{lEDn>$NQMpYY9H5RqzvdYDfIV<Qz1OXv3HSPeMB6Io%9+1Yc7uKHz`(h!%$CnPjT+fjS2eVw=oSNJai_E?@-9;kBhT$-D5C@}746qiUU^SwlU8s1=N=XaZ8iM~vjb7G>QGH2pAs>BRH15(1#p9M35ikVqf0_S&?w$69pK*t8hAw`y}1l*I<dWnZ%m&*Xm!^;y0?vQ_!`jLr=s*mPjG6ACv{k1Euh<QmlSl;2<_l%<^hs_M7LC&9*r>6N((PvAU7Ihblmd;*?qsu3=TKM6WP9yv~YPg9rn4`0J42y%IUGWcd*5PF1m<OQi3e_Sk)!0v+m+Cu!r==K!t(i<``t+09HGB20mX^_Sl1|Glc?R5|?FwU6kd&Q@~n1*#%}j*6!YDEcA7PdMG^0fcsM)=9USbe`OrZD<Lz9Am!U;?GXf?$l(d=bXxuKX`9@SBIw+v&<qMWvbzwqXsOC^N*s!i4{!pTa{q9-rm02A(IsGvc`<&w;YxcBUrtkBN6M5TfuSkv4S|vAb#M#nlf;B7T4?S^Td}w|+Mj+xikp69CsKIH%6_X<0chZ@1*TPVW2Qu_FZ_;^Z+d`lY~Du%+KhZ4?Hxjw&WPbbMF8~=Saj&2dIF|k;yct#F_k;g&I#TPF@mSvvr$~+_6eNvf&pgA#!hE}J5sQrbKL(KkffSsJ4ae;Ss2;Qcd{^@u*d{3E5s+IHxi{)V(zf^>lJI<`~K%nq#ox(rPK=JWE0F0wO5h4ABjX)U>{(9M<VtL8a7s-B(iDeptAgvzYwUJNFV~IKA-eKVDzjgf@W9G1HPc=Ts$jOXG0uq^4wWzXs0XkiB@y=gW$2c>AJ(qlj{x{FHV2!4vP;@(}Aj<vr?&Vop3l*w`1mM2~v+dd1nd4|0L)cOhOEG47;PtNIGW>#I2tOsn;PIG6x(Xdbn^@<Ypxh+KL*mrUXGylEUP52S+QsZKGfh!rNcrL=FXKd;;aO%6FA=xhHy|q~)Sr$Jd=TZ1Xn)6e@KyEbh!d1gx~m5p;j2)@h1fT9-W8FrmaP&k`yoZ>qBb`H5gKDk?{O80q-dv5G(uj72$0oaLP|HKbZzh|Qz&({fCNsxC4aq^rk`Pv5H?L?bQc1%T115E85I%HN@K2(-HgE&>Py70D0#gtru*p$XeGnw1?p%qvybRV}7o@2qGU`_!A83W)!>dCj0G@-0xb)AE>rf~;kCVD#Cq`=7V+X~N~tgyqP@PWB`p(T{yY8iAUlk{Dhg>O)qu6)Sy&HwsQoLYKd)VUi9c`7+hyQ$*)m5y-4QE{*XvRWW`pEr9Vg>ILw;mu|*I^>W9_^hipme_uspBCYCpsG2E(?b_AG#{c@){~XD_@q*q=SmygD=GXqb5RA2?2C*8AZbvwdK_fUVkdkTGW%ZXN5Z%jH5L>o94*K4Dcrg2xq?*q^^|X2UMrx$d721r`Q)c0;0qEf8K?Pc><R#Jxa#I&%O;N*DZZM$&DkW-CfzMrQx${|F`S3X4T9{4j5xC-)mKjT|0+EH}=20nL9-<LI_|wo)l?iF`Sdh_wEiYiD6OdCcCf$_1yQ#qwXQUv7|Ho?tPLSN~$~dv<P&WJgP?})J5l*03{Eh=4-Tr9mME~KQ)z4P0{yQT<B|v7WNb6>fPp268ZW9P99Pq1qG0%YxKHxQ9)KHG0AxgkR@@yraqWjq0ev7}Fkhp{ZzwnG~0?Ay;fg!+LARGit#sR8nh!Z~WY>3+|l0}0uq0Hg*HgLMg5VzaRPy)Vf%$S5822`cI$fpnb9Hi(o4#q(Uy|g9mjQrl*6!eJ(o`E09RVe`^0Wbj@Ka^G-HWbe})DOx|57Cq$;teifo=hqgqG=Mr4dptfQ26Lat)me1DANYxY_JMZoI-Jw{pexnPD&20uGN=S?c$<dS2SfGQ)h5cHW>tOHUpz->c^v2Y~xMb#Ubu5?37z}*xY5=xvK?>2B%N78z*x&>5P?}md_a-G#^&Kz7|=@en>CSiqEk)aO&kv7@~+%g`Em45`WO45oF$^!Qyh;=}esruV4Est>}Hd%1#m@3RCCZRKo<6Z!dt~@$FNF-q%CPGs0-P&zCHp#$M=BolTvEa`^7@bpLWdqt9W2_=6T-n5JwWzKI6AVZksAgUPrs?4PpL84!9#zqjlQBE=y8wO4OCtopMar-uamnE+1s)GZy$$M_P)EMenBS+Bt&?jaezfC)=Q`Kq>}k67*Ax8>1QB=`{0mGfvKC^Kj>Xr`kMU5Xqx*bV7?uYd(`_OzaJnAyvgwg&Bg(b@?s`TD6v=JJfzL^0$ER&VZ+)ebY#fff7<Z>)!T)9|k$>Vjx|4cE`->qU8HSvFsUF_KN6b!k6`Gd&3*nbV4RhLDg@s1<^m!!`w847^lI(MJn|!E6@3<=M%wtIEClcPd?W!+*aY%ctzNsH~!lvYH=bl(h1;AYDo`K`IklpzddX?c%JLU7!@Fw$3^~OE+n!Lzl8Y1x1YA9iLt9342yQKhl+82T|m~2M_FHK#~`6g`<Tw08Ao-GC<E80R)l+zy-<$Ntz^{-2^U_`jN4GE212twtY|zpsJ-(>zc$;G0Ir_A{daZuq+CX$$YLit|J@J21a8d|Fwhxyosz}^(g1Cix+WVFqr5q%dp{R?pc;;D2*oCx0#7!z1hBMZopVTQmu8W9~&nQSFM@priq3*I6hJa4zR?*0xU7mKm`XNs0=|ORSAVuDR`o34gh2xKHbx0UoxYVPP$94{n^-r+>%69Yg9owBXIS=-yRfTu<&0-D(D5#=pr8vc6LYI0LVITyc$lUy>hnjfB9E&t9_U6I%u1aXq}c7g>&gkY&cumcvdP?0|GBbq%aBcS(f|zxt~ZWg(2GRaL$!;)e(NVY#zQUK^TrTFwL=38XV4xGL&0qo#_s@il^c*D(vCs-PYRi#|a~#(!oz%wCS*jr=xOF@mO@bs8rY=vhT8tt#7V9q&~F)GeYI0k;+7E$JGh8QMC?;g#9+VP=#D)FGpRtb?`xvbhnaa4s+TyT@GV2nTc01F@Zn2?B(dygOr-9IJ@$dJRf$`DWQMjKlvUKk66om{Tm26L$D=^-W38%u%-f~9IZ<6z!MLYH-ZFOk|w}<%><x)qntlo{>P4((86r|(<9Xq8wP=j+QATkRsrcuQOl-MI!kC%SVc<bgdf3*|4{kUh>w@I#<6iuiF}AK&iD~U8)a+j5ZfFfdZho5v<*8JR=BQkJuyw%)d$iVU2V;T;M3fY?36PvWQ%j{{jlcG(%X!!LSgRZ&Xu;l4(l}w9hY?=&UG@=rg>cTY}CO6uumuze@=IYv8h?Zi6sOf2*a3yVHm8iOo+?)lcKCNdAcb95CD@v02~~Y38djzC=!ZAX`l-JfK(vQ=YneUz5KEnpSvtRurigy^A&C8#aC}<2Of-$8JDUV4ndK2+-TIXONh~Ihu<kyg;MKz%sOefmGKHiTbQ*GBI$$~gab!f7?VqTcL_%_Bc}jzg7EZMs#)~79-ws%4%QX!lblpw4CyK>W<_&vmTWOj*<{NE7-uGIh+lR|8rA6#d(48@WhJ}0xde+pg@;OYv_kt3kyXM?9fYOk8?&NCUGuDpR&0ZgFEKvQ7Gz>3!0$Kc>UtnWqIPtEO=5yIzZm%r2^L{D$-!9wQH{2&0{f*Ys#TBK#qZI4a0_9#rUvST6}g^MEa^%n!T6ul>Lgxq{6`#H<YXqOYT5lgtwhvK)(9ITKwqrI_AwP^$6E99A;Px;4OP%lW7IE|N`q|#fXN;GwV*zOh5DDsg)F4v@pTRSC5a-$3%O3!)6^dJEu*{^8G@N5yO)Cqiju!IWAHvj5h*%ixig)Wlw^`%cvNZJAL2*($2Su|U`Wgw17T~vM@ng@aT#oMk?%Syo1*5Nm@*;4Uk|3S*(N!|sh#cUh#u<>rzTuWFvnm^MXv>P#q=}i3*fy&NjNgfI)D3tG#2mI20^z;n~+szr~#DWYa?_@69l@<Xm6S@!NG;_yEiYOX#k9|z3#Sz&T=Li7NW;gs^<Pu1;1O|T?GjRlv147BerNe#+O%0CPHYjo+I!Qg(?I^k=WTD=`P^4jn1YyG(qV6<!l(Lnw`gY0`q<3M+NgR*WPCih+^46D>-SqP!las-chuo-4;Q54_b1}NgPm<02NTAm-;*M=Pk8h(sH;_&)nu1OXn~l>x;MA0ttv@SW9ODln(SMfD6IU?a`YJm|2xUr6Ll7uJB2ReO?YBK>|SOUR<0E^cUqYa*!ZO9$J09Em{-1NAgS}5MJXdMoQtB6d}eh)AFvFp7SVSfdBgvXHpSU2I~<16fX<ODM+4`)O1g7binC9fhHka`#_!|_E9PVICrSgw*QPuo^vZ{QKP4f7JWn0oM+>hm$iqK%?R`=I2Z!)5a{Hj7~2PHU$ME~mK(a|p;Ty`72zp4fB*y%CzhmUe~0_5u~>sN3XsZ>=Wc<mG>XwvSkghE0-i$l6D^#yU9hHp&IB)3>HNhE?{Lo20ojtYN2zA1(v2<H3e_!DV!vZTIXaYQDFJv?o%C%!Q-*L)MDn-pi65&swX+TB!W4?03VmfgI>k=~5}S$sH>*$(@v5Kz&)>CMIH72EeK-mwS~bod6@}--M~r$Uao8dDp)oj=&kUi!_`jl%1OFtB1+Hnz3PHXgS!`X8No&kynqxK7LqkyDggr~du*}ox2lnt}Q(@UL)2mKqI_xGh?T2CDJg^0KhWCu)u^fJQza=x`q&L~Zv67gbireQ&$w<m)><$BhnZT7MaO7LIB0+=7?Qn+Pv`;6Ly8Wngaql-pSgn@zEQ#xoXxKPi3Tc@~aWRwjf$b$SEF8Oy#x1xY#+1UN^V&hdWqAY+tH;0qrf38ac&~Ty=!2LwfKH|3fiV)tZbW)SO0_(YxV7MIIm{dTpkbW0CnOysIq*{=r63~NT3q6$JHXk<lny~flv)Nvd4x8|`xn%!R>&O`-*OB@;{^8jwZPH_bQx4js)Y8#T+M$?gQ89jX|cG??V@04RJMFfnh*vuMgJgv7P83Yo{HfR0zT9s*5~CnXG!*^Yv>DGYvkA9ZbdMK=j<iy?A(NLa9$%8u>;K{+G3fmPN;I7gCuLyDu14cnXY=9b7EqHF#}2b9F6lF<8FX+k+^Y2vF=Wo`h1j3mK{WQ+4-1KA5KJxahl9(xTPzdTRqg=KS$(Sp&$|43fwxoGVMo~9#ms^OqRyoy+Z!|?wtW0e}V<|O1IA5Iqm&9IQp#p<T2-Hyed2Y&6@+0%sHHgH)PJKC^Y9lNt$!$n*YOkCBq%$Uiw*U?XCY{fod@I(Vz%AQ)uj*leV=hnWVe{CLPfTG9P9!aA(q%8lfDgg3M9q+JUwirI39kmtFmys*-eiEH3CM3HqVnY$g8}=4qwofl$RJku#h)JwqI1l2k8i4B(Y|@j0O`GGKGrUbrrS-ey6ZFTA1hvV^jE^ax{&;n2B$`H57QfF9GVc~s$)+PSVKhb(|(<x%F}DJbZGjbFig#tzK{oFIS3U(N`BrI(6bgSghDN@~lp6W&aUg34tG#MrVJ-uS7PX;;cm(x_kdrVcv|zXEN#1iFTh^ozX(y#L98%CURYOdc}pFV!=(8GLE!a<jx<jSD#x`9~GpDg&Tf8#I-60qgM4lH@3NbZF7wc|^cZEXjyw0*lgsPOy$;D9EINAo56???iL&eWgkCx|^3=oF7K#hQ?^|OwPbQtsZ&|{Dq&$F@RWOT_t^4ABu8TM!|4O#grGg<>h(vqeKN5#Wx7UY=Q}n>Z5iLYLLn6SxINRm!HzOY08*~kPbP5zLV4K9N`bWr)FaQ<@<R&+V{jne-wizQLlIpU0R%IcrN6RFQhRLd6ICGkN>B+-3z9VyC-4imy}KeH-x#cxDj%`+I=kci4-bX>(~Gm@R+Rw?n_`i7+k>=RcV}8`RLLVVk1#b6eaWKoD4-cuo0XBaNCMxsJJ^A+=*48bYyfqY8VnHZmH4*vw=iH6-Zmcf!G3k7n_dxCF0@A@#ayU16){V4+s)Hu>oJX7)(bBoWQKAhX(Tb>QNWpwZ-s7fw>AzLCA}Fat^%!N(h1cC5rLP@v`@|u_UAHMF3@~EF>)Fz-}n~1pyX>ggLO-n6KeV*%Y&a{;@N{sDY7o5v9Ly+Z=0&o6gXRjf6C~$}Ad^B82TU`Gy9jk+m$5z|dJTg$q4-1N@as&!k}zi=_8Bauxp&*i1ugp(=ZeIgp=eue?|438gdYFuc5J1@>a0iNu^H6r_S64>{7efbOy&OJ_s(BT5vS9Pv{p(DYhBz>|&BqDW}m4#;ly706=AM7Sb%MALkr3WakSIn88XBdAGXtSc?X5oc+5a4f(*yV?V<%=CnwDaxJ#>X|P?@7WqEs(@nLrA_i?dvcpQF{A_@5DeXG&vV?n2`f@USSC?M-w8XAJebImXmo?QIX)-od+M4L7QP$y>{%Ufpx?H!vcUj|P5AJkj}pU|_|V@t>Tv9b>kSLoo%hXgQNjJLv-m+vNxSt#lLu*+<yOi=Jg)G?l^@RV0!&bprJ)`F_%O1D9Lrf3Pxf*ax>AD49|v|tgV~c9n2Y^u?zQWRv}SH>CQu#3m^oJ2!hMcSV_CDFD{#e5Vlz(O6lkgHcX?*UBUyMGHVk_9JX2I8`5EW%jR(#C<>ox{%nE0k(uJ|84yz*G)jh(xBv2g$rW#xLsTmq{x2DjzIE^>wW<F({-vXs(J<9{8X6l{=gT&}s*~Ik?XlUu|Lnt2%$+C{Cv&}E0L$V!^oXu3UC^y`XEeUV~!ypxgS}913a)RHx6xCGMT}O+e*UI$=OW8jB%2VNC4%5_U?5KDj3~XK<D5rzvp#!f%gR-R7F|%oYFJf@YyZDr-mc(PRz%mIG+svy<c)5{nDZTRP7$)7!IJSq4ogZ8vTg1MgHzZri(;jmqFw{QwU>#SoUGa$Iv#6|HazQprUC@+9;yKwGOZ`@g=P3qFc|yU$TL-=dw(K?02(Eag<Ahzq=rd>oYl}46(@Re+(<FQEa^kAw0m=%uVV8RABFbZu=*y1f7643)G^6%J6J`FuAWp;OHaJ7#n2U(djDYV(2vXRKT}%nbGT-xsZ2D$UVS{+^J;S&&&0DP}@R#dXRgH+d<Hf#$Bv}W!IdquGpQuA3Z4*E@zM@<3gW;S%5hl69sX(J=h+(RDC4kf~bsM6D7{V`>f;lsdUzV%h_5I*_F9^&*8bS){+fs^160xI>S+~-Elq#6zuv@6g2+$M$o^+U8L~?=_@^+e>p&L5Lt45Vk(=X{~5_bjXd!!!<Wyi~>0Y!=2fCX=Q2`if0(>-Fzg`g-N_)P>^+b}6mT1F!MMjq;hj?!M4m95I=Fd*`#-9&QOm1;F<@5*@vlF+OOJWaw-J+tIu<!u=s3dv6yp)e84)^VcU3e_i;T}Jq)k&vHGt5f=-JblSWyyWb(-I8A8B;>Sm7Ft4zDSX@BV6MS)5>N{6q;R)n>}S%0gV1-Kz9FFKxt$zA6c>FTXZ9kvc#;yS#JYu3{X1XUyVb4cO$(MjD3$W0qv_zh!Vt{~x1iy(@C;kVt8PUL-Tz`es4g2)s_>22LPoRT_x9+TTc>gt+b~>lD?_d!D?7ajxT^)6$OlpP9>BC)_w3Q#U5!DyGlRCCbE<i13Ri0VaNM^3Xss{?)-Bxfy<Vf({|$EConqvdWXAH~r(;nq1Va!1$qyap`%7a~2UO+=r9h)&31)>Sb=&5u$pZIdaky3URMvn|+K0cMwf!B<6#i)G8|<(3(ua^9u*#b~I#tZ~^t2b%%Tn8f$*Fer?I++G8B7nbv7JU`hD}^GJye*OuxX<FP;i`&#$wHE{h1;f9ss_&{c9ABjLSm%tRt<l)Eh0hIy*9iQec$n0LJmwk3pc%8|=3RF0feoAU+;eH-%aaq_lWC`;MnBn(e$*uxhC110IoK>$Cr3(yNjRmp;xxaZ1wX?69hu->`Q=Q_BgbRVbJi6>tGV`t7fPs>lNZZO4G&2S!T4XuxpjU{C>K!IZj3Ny+0)j|Nx121wV$;4ikZ)eX$*ng6Ld`_x?q&v%-z%GIE<IB|O~PVQYw0b=chgkHiM^N8r=hiXyxiDs&l4nrDy#}7ovVr~^pff$ZGpxqYG$S~E`Y!ue`0uJg><cE_R!R9g8H~7_d{IU^f=k&(=vNoCezH-lpZYV53RfX}49>2&!G=qvaa~F!jBGcjAsy~&LGNf3O+`drJ<`Eb79M?p^b3b#oAu~P#8)*zYiLkz2^K#5PEx7XJf0H3yC63EVl{dU4;s;9>0eV<~(pQ&hGf&Qw25T6U9!-k8rA=%8GR1Y$S+T~2>&M7&@0Ic^g7ucm;w&Qe9c2TTXoPIk*CHBwh6_)N{z56oY5lLHG~Cj}1HwTik3<hrND+4#K6^1=#RQjF*L`*kouX{J6xANSYjb%*8!4cGDRzgt+poI%lj4L1W)bdZ1uipP;v(HzoGp$~QMo<0+>Lj?)IiloD5O?ez)t+h;Fw5hZ=3$va%OH50HXo9qI6$0r{ravVtx6)!|mS}NJ7U6$oZ#BLA&bTCr}?k`yi<H$-i@MwL7l+9gt*sFF@J1R!<8{O}TI*!2OF{vI%W6zOM68G9|bOvj9cdw8gutoikqk{wt@%8wdlNs`p}b&3Y#~Ta$G~&rxBZk*&XeR<=NqO(8sLvD_0~0c1*F<($X7X{S{|n=q8=+Zyl@-sxQ;rS+|Ebr7nUP`b{q;)66}$G9NI&53<Nm@KZrEg%82auN`?1YiV|V>CqfBhEBsXm`6{w<E$=@l+fiE-}{IblBf(wv%SHOZqI&^#%Uq@P*3TRga!!#e4OKnKph&6w}fL2B%BDyaPep=iW1qcV6nrZiYYVqb}(Ju<l!4^FS}M0><(^@7No7+fSwk1#B{b0Zy((C=@J+Kri#XN5(wKszMi=9A8gNJlzdsfd5A6c~ZC&U0o3rdumahfY?aZi}@ZJU>|Fz;E|sq@nEm&l`YH1jL?JbQIzkj1bcPavfcJEendL-hN9l2-HQA2DT6QMdu%y5@E`45(2N$Ut)JvO^O82kp(6FQd3>&^tgI{+LUGJk12j%>KsiVUbWWw;bxZ}r91-nwBS^!sJZY{peAQC6$nFtGbX?LMV<4>tf6oC-G3}oVcOz%QukE<RPNo83nWd>hF^q*&DEVtA4Q7#C0zd%%XVnF~&jA{x(Z1NpoAxQLD@`(rP8Ce|rgrQ=!ARz&fgo7bLpE|U$bqyBE8o}aHh8oL$1wH_mXfLj2PmZ?O(VwgY!8I?-41<Yw51`?yJrK^mAlCh^;#8bWJB(F!6?}{4CAM+me#-~c;Q-AOD0aZT0?ru?3*r{$mIx%4cQv#X>e{PR%zcjb-(qpJ{{Yl7KH5EQDjJn2-+sAxFZL9EFgu@d9<8+B#2*;0Ex#V(7=OfBo^8XTVPcW{X&uXdh55&p28H4Rw1k}-N*<}=c=B`pcn}~``T{rBCXj9*4jv!MDSNs)_D=5ysx+4d0n!Cl##D3902dd+Vj0(GPiq)#-03{H=pN*`QbF<iA;ej@LA1VFwesp#9e2Nf?Ch%woDN31q7KNW7Em(NL$$$m_{Z)%dp`?4lYyRe<(}<fl0jisDW6x2(ugj^nWSGoofNy%YfP@Ln*F2tTOjwm625(BI53Jn0lwX_h3E|%j^L;KbU~yTD+zK$l%6MhZBh(t92yxnDJY6d{F+lq#Hv#V~<l<IV`2j#yihr#*bqLm9iJpPQ7)%kIPN;!#h!br#H&~iqWR>PYWQE)eoY%5u7Cuu$hB=3zUx(CA>$=J1931?w-tNW5{wDgm#hdD5;>_PFtin=@{a5c&eHR9{kyaFtY_lczJgI8nkxS1*Brh->9axTop6K`rAc!K0H7SEJRV`M~=U}l%vY;?E4BtfZHOMvd2+tBYf+^2S%_WCpE{vL?qb07c(E~!jEjD>f_&l3?mVK#B&=^1)dfA!IH+<&yXt9^655Q52=IZ%HaS?nmsF&j)DL=g~dPB(TNn6)p;4AbB=|a@)7^$`WsyYn3cO=N&?T&(#+L^%W=rSiHXH$ni~-Nz?#}BRj;yx-Ye42j8~=08(|;u-OMw%bTDmm2Ecp@J(6&SJyh3)Oh68uZMa|wo9{(=2De@~lFqV@$+4eQk9wD1O6T!ejF(W|k+2&fRG09I`Pf8;Zm11lMXb?Cg}55P*Rd#KAXvtz0)zt<Fn*8|RG^d;LP3tm9DLN^av$)DI0HZ3_8{H1ibMY?4D2lAEfUS)hQG}HBfd6&mhW1r4q{RxdAl9<3x%9xvazP=(WL=}ZF|{SkKtT80OFoCVK-wIu@M<PzMF?bB@r|3I0wNd9LnZWvQS439`gP?A&B0hXY+E%wO~S&xW1Yxt`};R<+sv&4;)?>fG`A8kn>5JTCA@EJM7dG$^T7o7UxpKIB#EX%*hED{)VylgJYOF*<w1B;Sgj`YFv$I*y8Q!>Ivb5nQ<v=SJ>>*o!(RI#Q&?O@j4FItG^F^S}W1`N(II#t4n7_K+ej5Q~%#+bRP}N5j^7P{&_2<LX7GPQ<bipyl*7(1aAdT>+1Le0zt1-lV#lho*y=tNHH|a0y`L^D!1tVl1qg4+J|5LGjKvut4JY}ENlrXCd2oP`~PwF_T%Zaa*$eshu{wnCtO~2>&G<O6Ox29)t+9a9eYmBUxjSKU&K^u-`{7`V!h379P*M8ou6=V-UJ>i8&p1X7owZ%9vKt|F5pc61#pc1C=i!>6{-`k&o2aIbVZndL33m<rsO}zOf%|wxNtlZ5sg&T%D7;)v5v8Xq9mmQSTjxhNeaW!38)A}Sdz=1RhFTC67HGh36|6V0a1Q7&;O>AFgL!G`|m1p>AB{JL>e&U6Zxdc`y^N#D`tJ%Q4);;DzS@6cPxe^q_A)*{>@I(T?VH8(wPxVoi3hV_L9J4C}4{JZBA2|JR)9<0p`L^3-S9{36>UpdA8S6DBLH=9gTnzH2I8Q!zY9a2?<gP=u!`h6aiuD#Qh|23*oW#M83oB&RI3d0sm&|PfiHg)CKfG-slLTAf|ix<We<n63(3-5?QzKnA{f=DVw`^AzLZ-OG_}@&4<$XKp<w*LY&)nvQx=%A)ZRJE1;nq20Ca-0z_^1@j)ypAoAf(1;x$(q}2y`f24<`7j;=k?_!{f<NFh<rpuDkdnlB>Vv>}Z+un8v&jzLjTDK7KWf#n=4lRRS1kM!LYQbjH=m`GgyI$#(N+={+I!|!3E$xB{Yn+Fs-)@`b555?1=fQus5cFZ!EbPI6N3$ySQnPB+Zlt!-3C@(Kaxv)*9J;A1<$!rBqyP*~5>t&{WX}i61T?{QCT7b2r;?jUk+X^p*Jc2Q?|0VdWF19o{O1M<FX0$M-UTphfj1h@wP<lUq#TD{CCOKL2f1tH-+X<Vj~#q1wv!d&6UxbcO!!{IW*i(-!eKcI+_DAH#Rw6jtu$Hey;U;FHKW*9+CLLY{gs^hD`^36CoJ|cPKX_0vF34zpC^68)W2m&ZQ*jm{u~3SOJHmiQ6^gzq}hl-rigcaN+##|x{XisMOkE*2vitE)GXa?+pA>8lfi_#SD+=SJEj!eDS_nmVIl&{>LD4<8{$ofaI|6|L}=0hj)uLr5*k*q<#jTJ(cWu|9iuUxl70lYz`D{6C)`dT3l!sg4|_F_I;EIDb5e04KS-@kY}H=qAlHlz$F;l0*aj_HymUlL->_LH1!3I_m)PCsL+9$irxK89PbX)lA~lhU3%0@xY+8eSV{_zGS+?CpNh^Yi;I<*=-Rj8imwaT97|lr}XL{S`AD>J)!gAZ|`^xXh$9n+M@taTIIi0d*B97NPB~D+-TM-fzGC#JIu${;@4K!J_nMCE6e|2>rm=k{{xz%!jw5i_H$@;NGweT)9TP@umoecq%tsnPsBQLOyeV#no#vP!EVp83o(sp!0=&Fhas)C;2!#sc3MwGY`UAQCnaipw3*7*|P8UUc~l?s!`xCONixR0b*4*)(71!oz@8I7F>gozhRb-|9cJDCnaFkDN}c=d@^30T!;<GdT5j3$iS4_f$gMs&X#ohY#cJ>IxXobMuE8*LXC)E%{`vfD2<98R3BLl)F^=*4GiE`;QuI$>>DDFKZD<`3FoM$Y&lXAf|3{)`?}MXuCvR^CsWOtSSx>SVyQ>EM?9B9Mpl>sIm|QdzrxG$R{huf}%ffT-SV&Eca-hWxpo+n}yLrdO|)eZqY|7#DcMO5ZDUitOJgiEO}=>MD{Nai_G(2!ccW(P&G&)(1wq96F$pGriDdb+`HC|K-GxP1X)(n4*NawaIZ!lb#Ir1_PVQFlIr0e>?hY$RQ^p9`XsMDFX{Cnl*CKP%@0B*`rZjZDsOi-MG*j0;YN=*FSH_QZ4xQZ)v7`!y_!`O%0{B8?0qgv;UN>?mveP`b$;tJxtGky1V4Bp;FFPLEc`ysTz;z9S$+IV5r6<1-!ddWXuf;X<p87z{adZ(a~86YqHxu9R;DvlQh6I(NW8f9H$@c9vJ26T=D>+3fBkFx0{o9I#Tv@Zusq2N<w)jG#+mcPKan^FVm)nIIWxL8JuQwj87PLE${{iHLCAFa~PHBsk95qDpt_P__~uw%v6|wU29&1a1B5pFpm^UC9vv5!F4sD$$(ZJIma|4c}PrWiu*$xpo&fPKP)qv_x`v`;M*v}zjhLvzxe@Us0jeF$dCUv8|Jcn@DO-s{9IHVJI+@yPOu8Vs5srNa5+T<y3qqRb7nZfDDf@m^Qg0Yn#API$$_?tBlaxbU~9#vmt{;bjnfCsqK*p$P|QqLkX}|IF#&jl%>rQ@4%7vk9LBuo6*WGZl?a}_23Ezz6E^sG$gX87u3Q*BLaESY6lQ9N3<l*&@#S_Zv7FFvi>igD0x|y5$fTo7${m(-2<+hZV$J?CAccn#6ob%e74ysRiQ5?<VxiX%o5!kKp}9aTF3mGIL)Xks`th6%<c8x8j4>2xQG$nLt8<e`4~yY_UT*QFMQQg=29hf9-aid!A*_tRt5#_oOs@#HH1L<Z2+HtElfMb}0f&yG+Am<(F@9u@XhAHCs<zZv<M%Fo%t>d|CBZkeRsoM+NFZCSAIas{V!ys`1q-kD4k!A`NR&GCTZL<AUqkJL$~sRw-38j`oO>sMgQvFv5L@jgc+j+WIMaV!5tbL=Y-&ny7*bxtE-t4^*(ar*4j<mmQl7sa-vj4w->`zY`C#M5z|9J;4-uz}W&TZT8a7cp`D9rDO`-7X{St9<e2MGl_tF&9#JL##IU*&3l3lUAV~`eATS5xYpr09NWpi1`c!NTO>6fc_C%iJ6<PAegP81@)URmWbBz;?ZWit2RK;iG4hu-71axlnX8+pROUiYuK6<cTvJuD1kL4ZmyxvByi0yJf|3O6f(EaPPNk*cmvr9J$+d<QgKs*y*-BE}Jd7pou@Qxl3suuhp@@9w~cyt=tCQ*96i8~+fS;CE9{dX7kV;_Q>K+3+v}*f>BV3>&;tP#L7&&telPVWrg+qB~oP+%CYo@hIp<Jq5h$n$Cu>;MTgE8IZ86M4d=dkZ(5|_W{arX9#opmatC&930uwuNV&7%jTVEo`~DKaYgMGWxy<NDguh4B$=M2*O)uVQ_~ysjTs?P`I6argMqO4r+kOQy3^mqTk8E+x4*A|@phCEOe!QHB-(!18_|tKPa*=l@NlWNlbm@Q)TstI1+&%jB2-Cv$+g90ph>=)6Y*~lctVdQARh(>!Y8Gzzky{GJ(2{%;rZ4yXS%pqy;w2*=S9<}tBRH!mxU>{RwSx|*NVWRoG{TW-P+!d2AnyHk`UVBR*|G+&URhz;c8-X@a1Bww_MMr%bA@5IN2c;p$*;VP<UstQ}hiuRhx03)D?w;(BRE-wc+=j+ihaN8T=jAfVij(PPLedfH0Ktfb*CtHt{i-LqPHyF%J5jR#?M0SrGwdxCqXUSXdGNVYnK(JDqeLnNBJ&m@YNkZsiF6>r0ch2@!q*jPVJ3Q}jLpmFH=<jTN~<!5->@?=7jqkA*I#^B@(T2)?ts8Nx<zr};;e>O)E_^Tb0;raAO6W$jH1E81SzkxY>kg-Orkv)KcB-}E#koSu5(VJzJ#>^)MjF#(1Sj~lE_F$UYhf8#@Oka|oYx3L)(;jdJXvpxc7Yq#B(>yAvC4e(~c3XmMnq3F`*A<>Wwnmv17SM|6<T*yj8E6o@S=G?O1)m?C0jPMlPP5gRKIlLoE53()k))TS06*syq*k<LQXH0pYrTsUBWh|ge{T|`w;VgL6c*|O2AiP3oKZS#X6*_pJ?kG~14Yqzo6czL^r{%goLah2>$B*;l>;<5bmp5=Hc<e2ccP+~Rg_y$o2in*u2|CQ<+}vP#eZg^Xt91Peug9l+)ie~LBg7vRClt0N<y&(cb%rSj&{7X3xi*J&w$l@)2{S%yLD(cF<T9-@%qh;m8>z!rz|#KJ8CGKcmMWQi5*PQhsEJY0LC0p8YVN1J65|pLIE*H=ZdS+XeW?<k&ZaMjeXVNkTQ`vZZWV6e6qgur80c*}`l_Fgx6Z9Q24w5FbL>iFu);@Y@rFx$Ifs(E@9Ku3d@72}rO>2=0}xsrv5?+BB*~0Uy%e0sU2@LoAeNs~mFg(GK?dBY<hlzpGms}74X7iWs%XgVfD9i*Xb~qCKQ&;FYG2ipkcf$}+8&4VZ(whYY-%z5$Aklx{;Km#)~}bdm_!!sVr7fC?`HPF&EtG5_E)QmH<`}6FBFUQEi5~&1nQEX1;8~3MFm-BPc^_^H^p-Yf)nY2B2_YEqLvK4w!Slf$#ZmBWH6`Q;yZ<r>hslB1QzvzmjuNdVHUv+egRGba)yy8&0LxfJHZ#)b_j*MFM!tfB~pS|MJFF2cUlzW+yvP`G*}KI?@M136rXD>;?hi826G=eEtU^<O9di%8~F@n)kb$g5dfUZKx@TK1fT^hYGI8wb7D1Aa^@Iid2kd%1X!p^#Topcfa4-9uCfN??758$VE=};yqs=M!|#|FOy9h<?2lNOtGfrN*O|-Iu}aak^%)Q^?-_&WrI35-m9!xwcGM6r)!Cw&mnUwm$d<Pk_C&l+q<>qY`Y_z=uAeRL;110`H^{l#%#DoiQOd9mxnoU6Of1S9mtO>@CtL<=U_NJ2PS|q9;`CJST~~l0$zS%;Z!fpuIY$|F?gcJ99Gae&dj?|ONu|@C3{>5)f~4piRY!|Sle8q8)oVvl_s-#a75b(>nKb`OzM*3QCM;*0sDG5TFuAqZDkNgl?wc{B5y94TqJ7o)1gpf$#s+*{AkhAve{$qoaGi3@Nc~mK)W@hCzl91^9ty5{oz<i>kZP0;fft~+gHqcCV+!<-4p}@tYXSs$L}LK&bOwBEzT*!$!^~;509YnvuVHXHvYpK@yP!T~{F->xMh;6qH(`JRQ9`;|%v`>nm2;}8?JWfXlVa8xOUN4A>;r!vN}19Ps`P4j1)tB=601W9jF8s~Jb;$WI%m~g&2ve?`Y2wbZm-r*xwfi_bE&T5@)5>q^EiOaU$_(-T>t>=Oa+%KF^zxUHQizh|C#!*le2w1c;CubDkUQtSmP%o(p>BD`sP)kOl%-AV$+K1u6I(kZj22<*zK9-1TSl~RBly6k%fSY^Aa?y<0KOXxqpNsq##J#u>!Wdi*PZsf^Hw4)5CxaN%JrAfbgWh<wq0yD5X6Fs3$p{OrIe!Xee1g7ixoK%HJHp#VXIuN|R&Wp%Pawhn`s)<I<LnB-$}3;bJY!yusgY#5IW6eMEznUm2pNNv=GW4sUdsXfJWXmz%D}Qf@DfT_ZUUOf1IjE~#wuHW1Y*Rd;kj7p*XD>|GCQM8LX8Dvn@n1^~R>Ab6a&%URX6=sbno`2Z-M^f<qdIcuY^@&-{@_}e`Y9l`wApX6D)waSGYrQJHEwWHV7n8Jpx`|V#m8)Ke~SM3n#rvf`*ALQ54oUwWX<GKYxro!`fyGHZVlt3t{Y2Iysg(SDYQ}B3;&k1wsp%J?^%GSQTktWR-8DG>KSa-+_t=-lg<A(|`;kjV<j9SW<d{l~5X0tx`B(~`lWK!hY(M?6vKPhw>8G19`CTUV+q-=^0R^TQXIzktS6~ft~ilvY^(>jxM=|sKiWVYULb$+&)MY2HR`W4jj2wzVoEhC^h_3wKG56cY}4v#3zn|6J_V#zrm#Q=VdmY$s*;&e#+<R_{d!HUSX25g?<#ZMM>?L-3f?a(?<@j2_6eWwy9qCew-1mAm;6l-oW-VeCy!?#Cf=4Rm2Y`kP)YYWL5(syA9Yi}f-DK`5s5xgEzGou$gpTwi9b9$7{g~}fTfO{sR`brjQ)`6$<yL)%<dA5O=p<0w&GS9HNr+npLR!yO7>W2tuL~Rn&Wu!+D0r`~JH%6gC?B!zzn_4;+!1R-3P9M;74s&p|rdUx%I!gV;L9?Vdv5*x5TMxwkOs|8P;!Vi3k6`lEj?x}cFC=%>!uD(f@2c0Wh04dT&osb!0w<LXy!ybUA08Fqy8qCYNe{D)@4un;$9&-rBrBe4K;aujDU;#Msz^jAC9U?uJ=!%Dx3iQ@*nMSY6jS%!oTLErD08>f6|Z-qnS?lQ`beiW6rF1V@|3$pBu-B=#1wb(HyA;uj`yyXX^Bc!+OKN?GwEl-xXQc@H2M9)?i3bw9c{3rT?_(x`XZ#<G8gw)ZsO^gunGV1^a!Qighrd3plL`WIG~9i>Ua=0VyPUnZMqV*I0xX>b>=H$o`VyA;t4@1bE2l1N;qDUx=WF!L9ipXudB(8gYs=;t3B5>Ze3PHVDNe<m}E2QkP*SIF2FC`e>o=8>#N{L9@%KO7&nPK{q6rZ#l!X5D7`}l&|T)s#1D{=(MYq3NzTd-b4a-iSsjm+KX6rGl6Oi^J>pyEV9-s;9d&QOnPo{e$jhb&O_w8F-1d77yuv7-DAWVXwL!!AOmw0HB%Qr($RB@#X^$jc-hLp%>O>?;%EXbOqy}=LE4OOTgk74b4x}a$X!{G_7i8fEXk)g$FWqZE19XoOwcu#W46A#;;`RoF|Gy*lMkaT#jG-q58OdDQumwe1!Y>Mo;bdo9iA?3n`4>|z4(Qdim@V<0`;$*OemBu<h=En)l3^mo{PhELhL0&K>16Vlo??$Yp)u*6zySg5<`2U_7EgfLWSM?6l%kjz4+P(cZrp-<o9ZgysxF(Uq-6ASP%2`FC+HGXMybcwrx_v@iSDZOXld335TjH7wcG+^sV!OJAVoMq1A8;@*)k613u02bWzaL5zf8pXjB_4LgH|`C52?{%48MDKKxK5&%O{aS!&9X;qZfB*yHAsr=gE637yuHON~FLwgYJR(Yiq&iy5TM7Rt%x%#JL9IF9{3w>inFVV|k{49CP{Q0hLw3uK)<Q+y~{H84o{82FIrIJtg$630|10Kh=UooTYZJL<qvjqR#P4g}I0r0uTDeo&ddDSw}?zYKww^6X+UTh()12xRV9`Oou7i6Hk~=%fxt5QnxIyt)$N^ftmdh&?gZdH5#oI4jAaaRuB#RHOArTXKF_@a~T^(rH5*N)D*gT`S+mFQfDI+SYx+}PA<b+S>3m8kZOiBRPC%We5JWHth)YEfYcT;qXyOxV%aK{VU36f&<_aTPXxYw<8gjZRCw^*sgUBo(HM~<r38_|ZfHJ~nRx)@YMZOK*iroM+XkwNQQpnEtpWP+kTyP$rirQ(1EV5_h`|}h8dx){nG_`R9|;!flw?Z&k9n04o9({J1uu(kmr5(>E_Oq$;)d=Ry%<t;bLjwMf#5~D8YnG<=b5DwkfAd!a@i3{gXnNsDy|U&!z>y%1UN$aCF`cR<Ya89W_p4Z1CSP7LukRcWV*8)59e=<_ae#C0F{DO=XKM89jNdztL^vNXN{vLcw$og*rMaKD=<x0L$uzK8Yfmkl~{+o|62v276>bH>%(8lb93NsvkC;7y(Z1dQv!5If5FBUR7w`BizQ)TplwdsVQlKIxkK!XY7pW=O?rZCNV)-2<i2nYbC1=!4PnOBS1*23loaNzF!sdVVS$#9c<{)pb8t#6f>BwulML}NN||;(YK6f`t@y_4#2BpXPVj;nmM*xBqE3wu@>)O2SI->|<jO6uCK#ARUk(6+DqgEgY_bF6d+DroNePp`V}(JdjcMPfS@BlhLgq&?8=3X6s0Lo_=lJQgZNY@ovsTJX=+kAOEczdNAF8&x;QHkrzQoLa=Q7R!H<*}JB(-)Uqo5isEvOaPXiPBwL<(+QkbE>kG^`e0k<Pw0l(5B5ga@Zu+8;liO+*lLhB_9hK8cxLFj$wNNZum)VHjKLkX%sc$eBdHC6GP&C<dJZxYJ5;Ve~31UjP9#WT7!{M^FI?MsWZ@YtbiEfQ<R$7E{F4dY@E4BQUp`D&=sXX4MNqIfG3KVbR5}c6cF>zBTE=Aka6`%_#)@R&6LC4z_2|6RWRiF-+~)=La9aT8Cq|w;ZfoU-`w=3-p4NdVRCl9^=`Ybd)(nLeF$I9>ec~i<YzKT1JGeo7AXzRVv8J(N*2?x6$%X-!_|KWT&Jzv0h6+2!*k#YoqnyM)M8#;aUvOne3O;`q?S6&*!-Uz`!n!J$@XBY~7bN@I942gQ}s^i_z1u9Yms@6Cd%IlZ8eEt#(}fQ({?-2`eZe8RRDSN6-@i8*#T-afC80ro7~mFmv+anHT9(H!LWNZa;YJRLL%d_UnlH8<V24DT3zA5C#zE6IE;-beduC{ou7hW=oHdR;al(%=it*E$od_a|xZOetSQ%;rnRvGTqR0R0uuXm^wzH7p_nvm4zA*V%<v(yDhZgl-l~Xf`1(Bd#v2ik{TM&)>1(HYP`U76RZKvWl;$`(jh5GFp;uT+<t|@>@XzrO;DBq8LgIZ9T@}vIk+V*UxlwGkkqIW^|O~-KLvDIi9h;N{3!Y$Liz>M?&-Pdm8J;3Jk^I<!9X91*^IR&YFe#eiHM$w<0qz$kPJ%*p?{k=I>y!@90M`o(xS~iG$y4Ge2eaal@xCDWnRrlbLZt;WktLM0ct+O5Yj1Wb@t=mD|ujmoVl`?4O+TZXhs3dmXae}Xl&5{9|JXtiL-=o)x3z8Q8X2&OSYV?r(|#t7L-}PQT7=mIBe!AyQ&;g^sWDdkB%0!v%jRab0HCTd-*?0BC`}{g4bvTrA~)==Un6m*z>X+Ozf2FXGI2lUv4y^KUM#G*Gr`v@AhqZ1(<i?qbiQ?i+ji-I{S`HKp4B)!m1wUvZ<STu39k5SAn1FMC6Bs)jEVXz+@T;?q|Bt2_i4e{x^+ROA5<v61Q&5Kvr>PaK%Swdb#(0s<|eJ1EIR-`gGeJbwR2~)he-v(4#@aLQYrCo64d$x;l^|&koTEFz=1#7VdR#JbxoC3jc51-&TjMrEC1Nd)N=fDfuXWjg8H()glRkQp}4QQb(26oPK6v7Go9B`^DCh47U;ouyliUs;Kk%ZbFPoCy=EM4r$>6)U0H439uZ}Ed4f#ODv$$hCs-qJRF#(Ll0kHE)ZCjm9DB%+%w}fzf5;jKFAT)<JdFk1{9DWn$@|0*zcwPst7N=$KHS&HlBq#<LqJDr`-3;ApZG9h*A2D1){AkH0UyL*rF7dAVTyq)Z!4i<me2yK>)UB)el}H#z9DPZtPK%kHm$c=|f+lYnm}MxtYCjQo4QK`3`n61IantLPJ*Xs%pjva9zCJ)rW}hu}}yRv2AotPK4TmGm145+;NbuD+4_FS1E$Y$XUjY%f8-=Rx5>>uj1(RFByBBVnMH(6g4+a4+&e0RRzB-XGE@KAoU8qy0STUJ#p2}V`g=rl5zRfGsKe5;;VE-&V5z#?L4MfYt6*IiQWCE$Uq30uMjgQ8oAO0Zt_6c3wz3*fgNrl>AeOeM3_Zq&N9nq`Gb;2sGqNodW2*`O8dQblU^91`ELDs5k$^E8<5}zSz|{p4h9Ck-kr`UD<0IrWF8E99o3BfJ?;Xc^of?_+(>JS-In`~7BC))P;zKQiSs)1<&Z22Zk(=G5$XCc1nBnTZa^F?PkJ%$(U7Gy=ywm{Dk`DlO5Uhx_a_6DR+^kx&-{{k`U=44LluS<&>g-Rf@946b78KcS3k}mz#~^iv3%(HI0I#pOa_v)jxU~ux(TD0=~E5aA8(ezg~oB*pyh5a>w{I;Go5hS>lG$<<QM~E$~AoHl4C-+3v7UM*0Th#Ay;KAQr8Vo_$ZmWSVYgZ_QvFU@WK)mP_Kvvv!ky?c_+OC)(1ReEvn(Cs8Fu&p=HRQ-aVNk7EsdcH%>tmz(o){rhR;`{Apx`U5O&y0W>*m_h$`Q?aUAzgZu2|I!3bhfwLXfH&R@&sW{%Wf<*`rGKc`SR4WTMI<qkcHL2H{n<q|Z!0Xw&0P>@`(-W`62`DuEp2R;?<rZTm$`&l5NQdZqcUgAeV&_=4*$pU(N)E(b)|5zx1GaQPwhszjw`(*W9#n6&1AxIc63rd~#x6yi2mG%Ea%9c9fntI*5!f(X<pBzM2{0${wlW=1ctK`4E!Mfq*pJ~`wf-w=N-0xHG9|_4Mr8Cjw>YdQOiTR&o&uf%M!^T<HM1nXD{(p*8n&mo5kh2faa_)9VudJOYxC_V<4_;RhNd<onFCVLIv&Z$QTj8vOhndKTB>Yn>O<eyvmK5jRa`UmvXa-tfkwz!gJ(z`7(U*JXNFyUq-rQW$&r?K-J1X2t40p)Bv(wtNKC>bXW(DT!!tICHFc&_Pf;>0nI$~q(R5aeLa1TZlq#$CjU+RgQ)}fbmqRO1O^IMV+Kh`nmkuLIqgGy3SyqU!E*{I;IwpLR%jtjzBUK#sqg*=ev%EW`qElYYa20LZ2ct%#8g<6Af|SVdDr(hbBpo~nR>i|2BIp38vzZxb7j~H8gQ#3S&6{rHu<juf*DI>RAG;*AAL6t@H6%e(mV*+rn1ghzSHAbGU+pHU?#0cdjF-2XQ&?&>>f}KV3=oh&S<VwZNHI*RT1LKe`j-%?Cfdp(MZ8wC;Z3G~=|-25z4DsiAn*W&&55CekCfGcI}~YA$ajp{QHkDYnVs<oB|f%ynu|)J#XO`KI<k+^k=`#7s_{h0e{bbbCh^Ivx>)++CZ-}~_b!pKb;*$Gr!fi5Qs<iXM276b6`2?ouC+ZxI+My{o-Bfl%}Fda#ZZ_R6O=%N)grEGM<4Q;$8UFCW}31^OMU-dr<TN1`*FTni`jt;9STjr0nH>sbTTL7+n2*kJWcTR1?AmaqFbyuQAsj$k8AWoR-{yo;e{|TO#dJZB{UI}rOzUL8Q09EQxjhhJyg*#)hwe;WSl*0Tq&_k(IZ^JDrZzht3w$!z>@iV8f?&0)i2^hMJS;pCx;oS#e1siI07>Dw<aDh&nmP+G6?ZVrbG@KZkt2BTO%IA!Uss8qu>Pfiy0IFnM;Ebw0wwC2mu9e!T}C|fdvpyVFD8<z=a50hyVrzXs7@JDr7Lh!9v3a4<O7YU{GBFP%s#rzyk|P0tpTwl#qf81t0-6z;XBr#^C}Z2mk{QBXlsq0RrftBXGb5tpVEb!37N#1OOXs&>-YM0iF6#O*7+`O|<J&EEBEjp`9|-A*p>+e5+K;>_HCWdgq}<qDG}$lBJ|O-~Jw+Lqnc!nGpT+mZF}Pi|>;iVT??K!IhbD6rFZz{4LJAqSP&WWc@hOhWJF1T>Yzj)0YzYkcb}Ky=ZuPI7ezsB8}XUQq6p0zTFyYZ`0iI3Myyr)ODer4|fo%l*}w)cc)BGGV555-j{CMC*wfjWM-U1v~43YhRKM;t;wXe#r-8+YbIHUzD!OWS(;9&SQIX0V-O*?6;rAq{mR_`E$C8ZqHr_Ax3r)~b1M;3hO`i@oXW)It5a28#wOYGGs>7p8{$x@rbL=`UJ-c{GIlSOqRlY~aYl-tnGxcI;b|FXsheWk*NG^nt7f^L&m>;kLo@X-j0|an=5<Kaw+hh}vO30VQRr08XI2+tiA)mGbHc-*MpeD9(}JrN!>C?sd`^rX+T9{oismobzG-NtJRwJ7;!?Tr6dc#D&v!Bk2D(b+VfZDYYHJ^wM|p`yh*%|kuu&qGuA#_`{A?{DV=|PEvLmh}=OkX3T=#?FP(g@7_GqKTJ%_&tyDX6;Vr=&+n#EI1@tGKn>-B5ypa>l*RO<@i%JB-Euwtz!y{05bO0o&coH3&U2YMxu%rA?anbq?qpO$@u9;E+7-a%HK6xE2BXeHtsLeHG?R)~kTC|yCRhpkK-qhwm;P{?O%xqf-eq?SBli)m~r3-@4WCc+9*ttV5Tr&V0XUd>{*JN8bIfgbXSay`*Y#d0ZEb4K+HrA$OpByNyc6XbDNjbzbRNZs@xTu9aYlSx6Ve!s~dRq8>dI}&F;bfJtbr&zAX2}#7&`g8?(=9#KnB8|?JUUpc8RY*$yw9mZ!TA50r&dOm@^*E&y$=}n6#x~8oD2d!t6QkpTp*D>!)8sYN(3nKyOT{c^x89+dUPUu9rl`nd%3)WjUY<O`p~Ts_%DR=uM0%n{O(sV-WyzH8acf4%m!goxi2IsCrq%fj`4Cm@<tr6YiKHoc9+^Z)Y1tivsyvx{GD6FcH8LS}K2(ZJCDUrVA+d~N8da``VTLW5lD+e&RB4{moVHGtgk#V2lh<4x<7dPk)-ewnjdDLK)|rkI3fT;rRxh1jU7~hfpE+W_Vi}33I`NED*`v-B8-6-^^4F=Re6l@K99f^yKjX%(2xr!_w%P2E;@nqVX+9??7#!!sh%iX>ns>wc@fsnzRwWdY5viN1kfEx>DQcX0ms7t@lfybKS$P~*(?c5NC=u_J)kg+Kb)8S-gIY6XXog4;kr&OC&xHMKM8Pv~Y9AuCB9l?Rp<#8ZJbEm2c_wDWNnd(+9GA;Rkcb&>F9wlFFH;uM&X+E9(G@|FDu$4zoAnf~GHqTF{i>(rla+7D)XBK?k!V#Ct|tnPV?@{}x;eGZsbA|C@1Fckc{QDyl9-`XWE)4g89hk;7*E$Kq+}{{={Q85v}W5a!e1tet8II+?;If$oMJrKq=6|b*B9g0Epz)O%}A{%647)P5hq<yrHV)*MP0eVj!9kQuFn+JXCrb?+cjE6g=QwjQRu~y1ae7x(Zl-9kY_%(h)l-HWm-t>LFR!JqS-c6oJTfEICB(|5VK^eJQf3Ee_Jsn(d*f`+z}7owPQ~US?Z7<$5S%ULUxBXQ;17#W&R?P(oLf9%G0??6)&EuEG#39LHJfE?H!p-xu%eYgs&-rq;s~jb2$C1tN#)t^m^GvcCck0Viu?UmGK^2i96T~^9WEt0}!Bq2v|S^2Pj|y47D%;0}B@9g7;wnQ3RlQu+R|o6TkogTlheP1~xD>G&oRj(4d6$Lxe*EW$wN~pi`a**MCaTYf1pQ<-h|b;Gm%)O5p;U)58k<P+|O1l*BXG(Esxw_rTFWp|lE|!v~Lc6VV}w6^e;j3AFKWVyk_(!{c^{1|6c|LTRWtl;BVYj)e>k5JCtcgfPK%f($-rr9ymg!QuCSJOH5q2q1+E4Gd$*fCm-~j6e*GP@w`4pkU#G0{|X20AW>spfJ&N{KbPrFKYn<`T`FeBQykim_UJuRtgOy5W#{^T6^Ox0|`W+#(YYKtb)U30UN}Gu?-x45;iR0Gx@~ALk1scc*sBi7|6hah6XoQ@Z;lAA0muUDWL)h4vq^hlt6R{3l=QAB!B||8ayDOe6X+;gcAUO05(B`2qA1>VFe*Hlm!bRB!B=84h|O(puvX<8;0i5Vm6jZTOqMk$jbs40>E%F8>m7>NCWvWfyP<{2Zv?Q-~k5_Jm5hF4k9#!U_uCXLBj_W8bVNNm{5Y)z(PDUu-*p>EeH+d!v~_lLP8%Hp2JxUbI8LkxZuEnw}(+E3NCPP5Qhg78YCRrK;c4#5iVHp0Kx?do4|nz3l6*(TmS(C6DUMISYXmX9Ohth-~j}iLRfaV9eRFsV1R=N79au<h@gWx%;7=<g}}gq4lEeKAzlj=V6e<7rbG!)AOQ~+l+XbO8+1T}2q2)<!4L<v!F1pnm;)YMs0W9UKn4d90R?5CPdtbqLI(^MSb)RSWvM$jkCF<LrTZDShA*oxSsNtgD9CJ#jLNSXXK!wil;;&?O|#1Q9YeoS^&gwa=BkWWYkbXio#w8@7d_)y>Gw?2^hB3&R8yo(oE?(krjm&)E`5XEnbtI@--xk_@E;GW14BtK^6|&=41-Rq3O{|g;^V%XdZcKnBA$>@ybDw{Gq3tFqN43DSCuMaIguGVEgu<U5_2)m$|y@(GZO7aDRZVI&ackDo{Hla`9^hrSekIVuCB0fotewf4ar-X`jm+D_fPU(swyY>Du!#wSfpqzM{R1PScz9X2*ZRd54JUo6On40)Ef+R)yb#UQ;YFS8<OF?_30FaXhjlSXQ%QS-Av7=q%M|6Vt6Y1eqjrv9x`L<r)nwY{D`RD8h6G-9+J@56~k1KBpc%PGt|=_k)CSxb$R_1mE5QV4~>eq2?!%p0T31lN+N-2o~B8q6vGEpL5LQgm<XqlF*F<mr7#|17#gw&0ulg#0RVuinFsSQv%vcmhn2d_8wlZ1d0>Vx(2(zQoNY`;cY{#i%n&!g>dh{@ChkTfSR|f#BQJU7b+L_V!lflT9hROf>Cdui<`EZ=kP2qC?%Y2_vKPm>H4~F9!~c{}xiig7-4|!76)Rzt(hV@1jTMT$Zx%4wPH09d(yv)=qIE+T&$@Bjp7MDc+G!V?P7CLl@Pjsm5_EtZHtzpw^WUI#2ClRB#yQ#;%#MA><V|A6V`1K)A-OmmqyQunLa?eeJSM+E`#j9J{m9U}HO)|ez~l^mT*d}WISstbQV<cdZ>a<G)MwOxba$OPXNIN5O&Lf5)g``lHJ|9U$|5Q!hh-V4pP6-r0g$0=3$_d~=6HYMe7lXO$fPIqvUd$Eh@)}mef51{a%W|i9r4Bmp2c5zEbi%vmRIfe;W}<QzS;&<O$9n-us1;XhKnf#)37TMuJi$yCJ{a`T5ELCGm2T2)~WCB#28%e`5h`yNQ#3Z*|}Ei<BAzHFLWR>K5`em^U@mm^6iC*`32AAAf;E>0^8pv_c9aGD@a*jEI=`tq2og_{8zaPq6(~IW26_~W+t>K<uj8nI07G9QoX~tabDMIt97950<RC~<)~B=DAl^7C)N{NRyDuV+APB5$E7^ap1MjE`7L>EgMgJQRzIH|tS@50R*T1=LHKUz7b|zJagyH=aXe^)hNbxt*-l}<86@isB1eU2(oGZrC`@`oorCm3Tl90KqHhHHV~6bZqJ8I(kIdn&cnuU2q$h*SDMVb1&%aU9BUBq%NrW+R@^hF`gyyMO&8~5JJF{szC*9CXIsT`uV92C=uFTDg??D24#6v<JMuK#kXZKMB@s|dgG71b|%dQ4uX)nQbj*8(R{nu%DC<EV66RE2)Z3sbf;Jh^22RxXEAG0<W(F&9>Kd((UxH7<U7*a?2W~9AOzCvv1Vr)ZFi~``Vn!{ADo##wi=d#pgO2rPzOc}d&Paj8W$^w#v>&PL}7I$w5*I{RZ9uJuj5A!atEP=0#kN;?XDgRqC1H7k(TuDbIcXVZA6dD+2hedEe>fB9TaDm|#5Dhg;z8n>a6A>7`ax}D^j>^2U<GtrP!vpH2;47c`I3Hx2LIir?zqA0o!O=v3K(7Vcu3RFeom|{{+{=0L(tp>(RK+PILv6rlHAGUU0(RfP7t0cUj~p$#*YhA#|9$6%>;1<8XQ7aQ-7c@FSHs1{nyf}aSfvsgZ#1=$tOpE5ppr!7c!e3y6Y#2uZdAI(7Tk}P-)gE;cmhKFvSxkK*tKp^!Go{j$RXbFAW#n`z(vgkg&K5|6ukNJe5`aM>8K%dLIr7a$vm~abO(p*RL3SFPNi(AqZKMVrnGYwOrI-8_T*#i75)(A<jEQ43rUe6Cz%g7nJjt%$QSAW&D96?RLO>TU{}nipe?ncL}#1rW2M-oBmXbwlPHr8Z{kEH5${9<(4#M4?~7hnIwAc>j>|F%ptVtKR=!wcG6enTmL0FMsS}TWrhTlIW5A8L3?YD<m*kDahk9Y~jqrhB!qxFUqrUrvws=iC{29ABam2X%K|6+hQ9wrbSmx^@c(DX{=Wm|-hZukd@K`_zZ>W}cl6&Kwf_*@&*uen)Y-wb8_20nKHgul|z&~<eTglM~nxd^JV@@9WCw~*YDGVn|Sd37Vz&ovqy^eU7Ck>xyPU)wEm9&%+iyLYYqZ<==Y}0H8nv9vi<S0r;gr*EA<i`zByz$jop3bW?N+J_b`d}^P`v*}_=8`Zic;>pP@P9beoT5ZeE#(5n{D=|g0?PZvfl?Z0p_rI^N5Xi^1!jf5H*;JB3cFX&8P$wLZ!V9G9Yr3+c&Vnt03Lc9V-BZT8h7;#wfOY5?30&F9;94>qY=aCl<QiAb06yOq?pnAj_jAPumSxZ4JcRK|3&vrSEF8=_27^HPO_`mTM6O1yxwdJajU{{q&K3I0#V>oL#)AGTD_P|3QYC<iZu|>0;VdLB4HjJY1t{pp|Y}gw6(DTXhh&`sbgJ`(3-8PHib1So9nPIOO0#?5g%yV49>=;V1V`;aPyoH7Y~AKt8=#U_3gLVFeByu_B%{tz1cZAl)=#H@i@z>&XS9bPgGjlNM-d6JdV{Ls0({Zn4)~T7dIoDqD+39K}kg-^s2n(-=w0Kh>P6!laJSyraI2xH_8NZkKIk9)9&;9>@yoJa4$$;y%w=PG3nX53$~tH;%=_xf15B%7|UA>z-ieWeUt<n;?j;6OFob~(*AfqAu5NI{m*bHFi$*pvm(nuz;Lfp&~NC8TDH7qcGVy7&1*c9hdtsUxVKLF+N4l(Q6?CdWs)iFGCr^t756hF2;77)k>CDW?4!6{;%|O&?6Xv?)x1=K>)GRTr)4g%@WtdUTC?Q0Gv2pqi)E2c(B3t}w3d1DHEyEdCCWvH_Tb56K&<;=+{WjDT4`&hi~nOj`3kv&k~cJJ6|N!yD~3!ZWHLyVMv(I3d!SAwn<_BZXB;0pnxj$ewk*4Gn=VWy-=E-N)XZRC5H1IpkfA1?*eFbzynVi$iX_;&kZyPw*BFL)3;(+Q7G1kT<iR1x6Bum4=<8=4_pEqLa3{0X%)1dEH9m^g49o}P6``AX+wY^=8&`$gC0CS#G+()M=R1!UHb25VrU?)__F80g0+6LHineAdQy0|WjWy5@5-B9r;HfQiQ_}uE=s}G*`?*j6hv5h+#Yp1i0Q+JvWYKgQ>@2(sBSrdo%w6jS0P{eQ?4uJ8emlFmNmh!p4Bi{I^Ct#^mpaK`FbV+HvcO=4aci89$wtC6X5cZnXC$yeZ&pemWozP8!5MX3K4Z?7b9V$1$YRlh(W;})`U5mIPXVx23uyE64Or2`(S=F=Fv7z_>SC(54p4#Ao6761D@d4Ko6dFo65?jcf35X!-&Y$0uI{(yHD!t!L`7Ef=533VK^Kc1iH&Bkx+`)<>U2zWQ9iym^?Z4yYgN0<gZb%!&H4v(fLSQ|8qP3g+5-E&f5a3bIl<Z!s7Q=@ro7*$L?^{aQkX)CzkrH}&-$N=F33~T&+4h~On|-VUxK#eKnOAa$v`e$tIEJ3l?a*ypqNXG+qR9X!%*7*RD|{D%DCbCu&Om+MgsF#s8Tw1iI!Q}P&Rd?bcX-MoRZ2=#P=hTpYjD=#SNSdH@NCnK4MQY+ZXt}Z7VZyiDwd)mmJKFcFT1PEq6U3iJ80g8!L0uQGyy+^gSd+7h<>2K~v&__>Sol+cnVIL2UG5(a!^eKx)yLTU2}Cru^nK(KQ?qsM-*)Qe`PIm7%jQ!s6k3r!6CQP4kZ|#FJ~VTTJaqS+^}`iRH9HUO0#R;VjR)bPp{k>`F7~BD!a~AJbxrsd$!1<J2|i4+KI=)rd`aZsN(oas%GQPnVSg7=U7vm+)-vjNvgxM)!-9)dVj&%V+D&mT@Qs6Q=$nfxt<q#^TA)0n~q0!(L4;h<K(AMj|*Ht0)(qzK@g1oP2%LIsDR%t5Q$@qGK5Yo83P_X|fgX-vSF5a7IX#7e4~z6TG4p8vXN&szzJtF#z_QC8m<dmdGrsR03Orwo|C;W-M15zdqu1`^Vh)vYkmC{kuAH^Rxgz66D=(ZwLseQpCc;6@^XE0n$K*%{Lp#x$o<n-Bd`<(rnCO1_=IP8!xVO$KBIGtO}^puWb<Rd!a-<M^>3F+S?u~usviqs+3qT(2TE0s<8lF)-Z6yYb;AjPk-*j2uLQncoOcD^}KMXaVw)Y^@OLInJupJ8KKg=k@KnOc+CjGP-;+Jr|^w}>+zj*|8)imYax|KtP6JP)}9q3xg-_%Sk!Req;qnE@`bcO1`!7$w)4>)kO5A&Coz&Or35}Av2OWPt68+9nRtHsiq<%0S<^5H++fUNs7ylNv3f^Y!#WaY;C};>(}-@BBd1knpmWzViuv@1#%)*$bCOf>;QCWMAimI@?XR{$zI_iHl?KU17*~p<jOEhCn$M<Ve3#_UJlT$IjIkG#i$!DuPd0<q8sFA~>M*WBJ&Y-Vl2$jfCOiTqC1}G+(qfa$Cr2UOlp<E^F;3S%pzZ_x3;NOye;nXoLz^ZduQ}0jPwj9OJ@&7X=A>OshqNAkF1BfclS<4As^GYca)}`ugEmuPNPF7a(3|@?xR?)>c;Z0E;Cf$$Ms6L&g;(e}s#W5OyRv~p<nerJGHJJ=iZsBrJp7bGkV9f^L7Xuf8QlX6^}uvegfV&QLrNer*f$*hCjyECgY#QPpbM^&a6`iO84!%_zmZ3_%p7nZ3pj0dmTu}n!rQ#&A`VP;&!S$&5BAB-*<%L=fisr}W1SLc?7IWI&CUWilnFFuX#ch)t85^p4d!VL7@B}H$q!NRp$>gL53B`g47*c5LGk<%wyEgycf5lT;=)ebt=ND$w^0vCqpu^%l-;^Ll)elCm8udWWkBbI(NOJmEF0!|;V9eR8d?$vK`@8Ha(46`zyEgeZ?GuE+-zE0c5E__5Lns<`#J*(HVT2(r=X#m0M=U)jY;<?`k=^0rYT$iE70bVD=W)KuGWGk+O?Mzu;Q7s=g!^lGv?^ii$VMu0M?Q{mTdmQ3k!zYhsRvQ4-0ZP?7KFxdN|URr0R&4IzK|pa3ug@rBM!?@@NyZKx6j5Yr%mFo7e*KUAn9&-T-{&s_E5<Ub-F8v^FdE_H*d*B8Qp>%CKC=6+HqotXAd`O5mb8O3Q*CrYAV3npEbH8&?B6vp<c=h6LoUy_}86zM*o^(&e93)?5SX_3HrQT?Xu=MD`C_b$|_Vx#bH4J7Nj#NzKYTc=U%(T!3AmFx>d}OOy9#__<hO_)?PQ91Rze>}?n6%;~KQr1V=NAMPzdvb>9BcZ-P@LF=2z<u%$eN8~GTq;_p`m|;V4HztE=S2}ef$p7pV_4lj7mKKDY`3UEz!hn{sJM{ggtkah>2iaJTc`lO5Da*vfNdw__3~4=6R6M377MeGD4njo8Ek{JPsv|fZLT~N_)7x9uSoprV(SUVSdCRDdb!o1d9&o`(?RuDC0)3DYG$w-@yZ58JFz2-Zm~jh}%z$0a-;O7X?7W#J_tR_^eslaHZi$$Of5@Okc+{f;VZ??Cj9mm*5~Q>;w~k?%5D)<py6CH5bQ|l|C}Ky&tx!R2ic}5T`N%dRp2AmyL&Qn>1y#u_bSYCkVIV_^zaOj5xgNzX$HojrY{1xqGkG+?%mF+MlQFP6!<Qq`qw@bf_<t3LC|qS8LH_}bYn$b<P(h!vZl?U};etM4u)eWM*nXOH=*h<#Nj{@ilv3)c4WUXA!D;mhGR7I6xh+SkMhmy)ptS3Hk;`evh4V9`3+vdxCfxNMFAru`{cGRabnoq03%}?H(M_~?B=h3qMaeL1UX63R!a*tl8Vwpcxg?5{9Qd-yP1=R_h8*ysTM&8pRufKtE!S!kF6M(19;FHFde%^cZ1#54NTZuKfe&M*yjJ9{FH-QpXD1~&Tm<DCXwz0*ZnO0Fr>2?Dk0uW2HfuQuvxS-ZjKl_U6=<R67J%%@-hZF`WIw9Wov-+FVG~V>tVSU4r5a=^qjklSmI)GH^eC>jsr2N>D7B+`t&0g^sv7C+Z)%+BAzcAy{fq&(R>LAgqd_b;(tEe=ql9xgzowCyZvAydm-m4*kK$%@INZ$P5I>#cO)vdzLqhKPgb{{d8|84cw&dhAGdxZ{(WtNs2oCmVaMSBT1XH7FpL|lOvA~+soc*o>a#5X#%E*I1nOnhDg{nCCf%j>ttYC9ZU1-XmiR|?%_0YYn3oF<)({?}ylgBkc#Zbfj@1Ur4ulqcT$QtgC?NfapaU|(8^!zjSuwZD&2!t}?@}pToLm8YCP6xxQutNKPUATL!#dMt6D>S56HBj=7PM$|~`jF`q5-Axfx`NKBnfz}lAWBDhwG?@&G@mElj~}A25ttVMf!K}4D+opOe1M_VL77-`QTJAc#mRSlTgnn%#>n!zGIf%xL41i`C@QPj366tRDb7C^Pq`N+oZ59*(V<Aw`a>d=cF-218%7kz|0S}aG6l`}Q4D~bpiYy*vdzCATYW4r+b3uA*vEqf^ZErp^?%EyVfO&GAK5_U#F2-%{~<i~LenLZDX2YW@!~<eas_h3%4z6D2xo)VL|taz{Ltox@&`xv5KoUz#z$hTi5TO@!w*NR=`M@<)YaWQ1o-YWY5{)u+>_6>nD|NHM$arquZ?XK9KZk@QFTXb$f{ulf0d6kH$E~Da#$7Xq$(Jjc?{rGI(I?M&wdtT&%BkDid4La@*25s2d}t;B(JP3fSRO%8Im&=C9NzJTgk^u)@#ZJDBAt*_$&JRnVa{6TeR?q^7Xkljx6*17K*{K<kE*E#x+utq?e>$AR#S2E?UC>l`k6?hzk<KblabNxPsoq(0}5^kEOg=BHP?fD^)U9Gsukw_ChA1*<KuYzygWhhF4X8uUEw*0~-<>EIWV{7EvVOlUm%2D#R?_!_{hz)j9bY0I+~=$D}aofo6_y@K!lXdzEd;5WNnXH<wyqrG%)ec>RwJWIQFS#GvUTs6rJR%KR4-+6L)l6axW9e-*&V$$=u?MeS(he7~S)is9PH<3#}#Hl~d)0QZP^+R?#w*pg+$&Y{%)r2tw~Isgp&i)tfiQX%R9BEu(s2N6?})o=jkFwqEAS12#Z3S-wb_B`SptgUnnTPk2k<PKxQfg0lbX5z1lEc~EP*2Yfdbn?bFhKV>ti;im{J&F>9+l5;lWcO0t)ct^aA3-kjvk7_!4@jkd#taV>A-c9uuSHn}#$!oPtBijbz%m#`pq|x6{fb2DE=Xxeny}Tx@L1)Gy|(?<3ZhA(Ck;k4^)Qb@J-p~584ihoCN}EB$@xNSb?!%tT<<H1jHQBw=8O%;<Sz&Z7$FqJOacH;HZ0|f8|f+C0a|ibt0Q`xro-ZQaXqBATYiC)Q4se0dBh##pkQ0xaT`PXX%ustlpKRF8ZVurqhSUJNDR6~4sMGE-I|=_12&k~kPlhKfG{c{xN=bn6marFF?M#a&yNzJ3o4qOedUXr0BTLCH7FhJ#&KW$Rbw*UzG?PE13h;RfdDOM-d9v<p9|1?K$&bYH|RiAIyXX-WFQErHPW$rPwm6f^ujSGO{-UA+#%=O*&**9$as_^a~r4I(}%77rWf&~i^sVrF5Cvq{(`afwK?+cC9QH{MXFJITR(WS&w@FtNfTBp5Vm8Ivie(R$t}Y>a6;U;3Fj5++n`5W%HF3V)Sn{XTZ(BH>G$wX@704Y2X9bYWsQI`2AnE27S))fy#&aEPN?d6^$s`i-?u;t0E&vtJ*={oN?e#Tsz*=t19{XiRp^|Y5l0(1yEj-q3RC9+eyUvx*jpJk3({-jv;s%8*>;#<=O2BeNxsFE!@pcV`(3^3+T3GMmc(P*9x~}ImqMPdYO==>QvZ8Bg=`<UP;d%J;?Y`JQ{Un?RZh7&#4-T&Vd{*7Q91ptz(Gby%>aP}kvG<`mwx?S0N*=0cct5k#1Gi2&0o5H=Oq98HC5g0TcJeVS-FWWD+QkNTfOYAqI}M{MsyM2Z0X=Kv1~z;0u>N|na4tOPqS}!Dw1DFn-cQ@LZ1B#z8RkKlTi5k<tKwibK-Ipw9Vvy9l!{OVMXO;^)lr4>-XLVs6J|rug#uI=fPH^DB$u?E$P`<4J33Yxx=xpkZ(s)c_>qnwb%mLYaRpZ<JJpV+~Q}rj^h<b7)^ZXJTRUxuF|6WMFlA|uy}02ckJFI^UWaHa@=L(-?fw{YkIEdfxoaNbVLiZ_PpEFOd6P-jtYQWNyDA&SarM1A?B1+hX7=UZ5s`Q*vJpS9v7P=%;;eA2%W`P8K#*_2W#n8MM6qQ{`A?8tw@jR{ZFZ_-g~jAf4ygbI*qwZZm$o#Q&r*@4F~qqRN0_NPx*ZSh-3xK&RlaQeY4mMXA(+yTmzWUoIU_X_Lh5(O{ZqZ57xQI7;ld@<3HtI<hE1K=Qv^>pA*GEkf-oks45>`Xv4SkiSznc!BUmtUKlp>z@`q*5i)M1cxsvUC|;Gcek7|kQtpqB!P$&48jVHm+d2ibxJb~~lsQFd!VZ1r*6`1qkVf8WO%yJaY~WB>Jri^gRqPk@8uigFrQvfdTQkZCm|R+wZ_Bf86T{-P&1{et9iQ6T94$k53oGHH5k{fxs4|ddWZ_1Msxrk9b$|)-H=&15dujYwv^H!{D36Jvn2q7k3`p}Ojs<Jz8p8E?0Q>#!-n+u6z9<Z-U~LF-qL_^)+pLNIcOL)HT-hhY)Sieri(fKOoLB~bILY#rc3&CJsTsw#lPK};XS@qIr+jJ)#+vB8QHOi~`vEU}NHD{Dru6{4=V)Tk&AmF9H>Rb8V!0S4-6meh6T5xfJNS1%Bdi5bWYe`cPTYYfWYOQX9Na#M3wWV<x!UtabiEcMwghDGvHEvvzbKqgzx8;L_KrUdi~O%5X_6%hxnn9F#r4zq^+s>|Biuj-i*;q?z;Iffto&M|i+0K=77nZA`wy^qj5mFv)7dZbUl=+1@V@ehey^MxI?gb;=h5{TmANF!AldsKHAdWahrGj}+S>}tzZl8uU}{13oDG1$ct18r?m}Pvq4l>rAO?^@6FOL{lBZtP`+nWF&hP5%72e|Cg~uu`khQ<iDIn6NRb5$aLIvb@S#b~CbP$FvL=eoHL=;4S^Yw_2@GEjk$ru|@`d@=E-2&{<^fee2X42_myTD#d<bmSmRbYT_j?@B>%@!AZ4u?RH(3=Vz)O;g2M8e-+k=>`w0x1Y9DEzk`%TkAq0rU;A16P5F&1uJjQz5)kq;VOdq}8U~I*^40PSzKh1j<XSR^4@lS$7|{MhD|Wd~!flp58v3U?_}BpMsuA`l(b{k?2C3%_)i7ZngcAJvro0)N)6g3bZdz3xm~QAy@U5m^Ypy;Now}@KP~a{KDUYpdP;NLNG{WnkwIBmsGxqhS~n*1z?iLcJ0qbLM>M=qVn3MI06}D(M4ulu!Z_q+oA}@Mu~N9EupTkaZ3Tp!6<tb$X{Jj4cO@(Id)Ln6w>d2ms8v4vQ{eU{DNVym#S|L{axrvSl(ABfNK#cW-Pt5*A{=diUMfPd;zkUT@cpGpiCD+f+Zx-a^46;XNCC?uAv7iRbnX$RFp+L9KV>}E+<Q^ARW7@W&L<$sns1Y;R&k;OTei42sUk^hcUHx&MeJNzzt8pDms&|%|geuGOXshqT9YQ*j~<qAU)A~kuIa3I=)RcqC*^5jPwXNUijx=G@Q<(UCrz<aUakIr^Ze1UQ9HMZ_#-EMkryU<5iW|QItC?y$+`%Y8Oi1@I$~qH}v2y#BQ5sD--CtVKWC93X{!%Uo>m&9d7RLI>sLrBmc}7S_5T=3ZMEF0oim=_*41x%q4K+`90f4-%_oEGBipnR+_bX*Cq~Xc;|*Wrw}yhkbJlq&DhDCWQcv97DWOaW^Xj82aAYco#+!>IM%FRRQUC1?VkHM8t0v)()z0C5abWvz&@qrPHsOuniog&Fo@2DZsO7=u}A-|-$VbHsib@*tf9c~yk7j>0x%l<UM4sYFPJ6L*~Ekp@IT+oA6_4<22$|C?@danaafVl7~;U?KrMrG1%*LP@u<5H?LtfJama9IB~<j-w)q{12#Z!|C5-|#V3q4F1rfaZS%@jMAA86ZcZBY5^KwdY=L%8tE5un|^KyU-n!6U??iDbTkQ64~KtW{wUjgMaL@t{HXliOD*A9MGA=&~#9SlH-CV~HUgg(g&AYJ{JxMNNj{qcm9z$jW$6jBo;o8<OQBdM+Gx<nc3YW7V7|Jq#99pR5D9~>uQ>>jgGk*v@x;p#&Z=NUiwGEud&(BnZh`CFvzR-s@x*^0D4r(G?Ks2)Kmr|3B6Yx~ANId!ea;>`3$b=Ga?9x61_82g-NP^oAnUtEgtMBBhB#gBNpqC8e2lM505W&tAn_B=Z0MemM7AR-A`LtYwPsSkeNC(zdD2bAt(@Hr-N&tuvoRZ<5YuUHmc-tbWGp41vvEq%G2mGVj;y#kOH*8#%OxiFME3CuG7U}$;ajzaie=+H%|#ES`7Cm0NKzUb(w`epdR1_z|i1-6)al1>|{AQv^nBgPDu5KXdvi}v`VNkslj2A{9)mnQ`LtjRoT0J=H{jod%9PqJUT8SiU0uef~mqiA?nL3)##=v)Hze~dbsn9HN+eY63w9!C8dCtLIm9|N(y)9|4yfHY6Z?D=6KKwQxV9Mq>9-U+%5wX^&S`j-bPj2^DgPffnceLZ7%q=+S823P=KFaOtvsrs}(-}?rz!UcREHiKWP)gba0jEUhDvhxF3H+2GQ2~SnDJOWWM9M5aaR=#995G|!A^`rIkF?;@f)QGl(*}HGI61at8t04`%FV$6@9r<649MfCpSZ!PzkPow0SpYJ%&pKOj>ZDz){0<S`Ax!>Rlgew-!T=o!T?L5#{rt5Lq<J<~;zxsrC4BhiLt_P^Xmir@anQ4PW)Q^ouB{Ke8dQ<NK}>rDwzrm?0M7cNsKir<c`hj!)yKoKLlJ!+Sv>x`=M4Jd0KX-uWZE0MNWA4UwN|rRQ8%qBxJFl(vizCUM{uLAR#moV8tw=6w=1rLJkEYIdW%_ayIvqFPzCC2lRs6=z6hd5=_ObyJIV7;8)uy-{g?hutG{!PSePZl0&?0xB-r_VK-Uz06kLcX^8o)=v36J+jpNI16w51I_JhG5@EPqxI2p>O=Rv08#YWfLn%#LbTiFeZQ!Bj##JWBulrR}or`k%M{(}Xo#@Pm<cGPoj_Y$aWUlRm^(P{l=)wS0ydC#AAJohhA^kEmPyfztrM6S6u(5C?iLsiI&>WiEnu5?Gv;6DPkIpo&)W%q5DOxWH=%Jki6bTCNY%rZF;2yRp$EQe3!=i?vda#@;T$v8bK_z8dRuYuN1XeZW<Rv8t*pcVW7+G4|Nl$Xp8&{5I{qRq}9;C2Q7aKAp5Fv0Jg6IhSsb8G@OTd?!t!cOChnQOp%3TYI`3!lTX0fJHHPKgUqGWfv)vh06CgVF9>GFVywj_Vt+h*ILvT(aH;3M?7l!K+{Z6a_J(*e-E=>j91Yq6kAiTE?QK1E5&=nH6Z*f4Sf~OlkcgDM}@&ucoMXiby$-rcG9IfCiTfdm*ztGern7BL)mzR<hA<1p;XBi4~>I#5Xq8lTl}nkOI+Oh~FDrXC(sQrHN}VP|zLmw*HM<rP$y%z#;sgtf`D1nI{zET|pfi!e2som@z?|E1>%BzycKVoq}|ZCS1vtOt`28J~;mib9ePSnHpHYCgS9qW;8Dolol{X+B}Frmw!b~nAfSSmLPa7GTb9wAID#D0w%DsA;~1L9F)B@sO(BSq~CAWjB&fUfgwN<AC`FguYA~#iiAo&<O&S!!51~xM_cx_HPB1Ub$;-cexJ_|Fcyf?9EdT6t01qON?a{5h?tG=1^=@kj5CHf6S9p*A_WtpjF8)|v^xaF{DMB<DN%P4+ec?dgk#}!Qw?XRdObRAq<;5ac<UYNkHtb6C`H5ag1+{w7u%D}wF%@HVaNWyY}gt!w(xY4#Wm`}*cKfJ-Td>t-*^f!=NbazERSXbgzeXf;>VSbva!HB)viDe7*KhQZ&mEQfU1Hic8k6vXqDP~lWUi_$Fk8F_=MiwV~byR0>NT0evZfcHHRV4ArkL%r?oP9#=cQ2>0~s$^)NxdNId|y`57@YNzr(E4Ni@1MD~F<M7Ipb&?7d{+FMOq+`3UJCU4n7Uw}J9lIlI*fXi9Uy7p~BzfX`#)`3nFz1m272SnWDF(w-6<K@2xG(tm01zN%RtFVNFW^1}{e^P<iCv%RhWF`%_I!e4sPlf!hI8-}hVbMGKkJ8Ye@(w!47EzM``~4k@c$~JCEbyv~{OhQ!IqU_r1ttKq1b{U^eRjj)Iw~==PSHwUL?<)p03JXh{3la+X9bp-hcYJ4gc6e#fQF8bvNNg<D=)O%B|6hO7ZQ^7<`t&xQDBkk*VEvrsd2zcMj>9@aR&@qwBv19CS3Lci|oRiw5y-5lU<A{RPB+{+)dg-<m=>ZwoIBkLQhHi;-&ThlMGN#`a=x6tVB;OPGKl-^LI<!LW4m~4c3yO9mSON!pWmZl$vEt6!e1H|FC5nk)GV9XaeOGir`8%ulD{XP}8y0hG}{W(wE%x<P1_(Yhv9oM5gV--y=}T9LwR~7$^{lje9g<5O%fNkdbo)aC;UOYZJaqY|8k1gpT~%l>9x97yDM;ZwZ1_Sxj^*GJ59eFUkLsPP5K=7TI&uNC8Qo1-e1rtwKgy!#g72R49+QUR+wo>j>eD1bn=fy0od|6a{Nak%RA7D(061Zs5#9q!j}2WID*bZFWQ%1!hMe-`vzxP>Rs!3#P#~uPPGga-Hm+E&a;b)f(eL!%X_y6qg@Z6T}>6qj%Mox{{|S`VFFcfEdz*=tuhE0DDBk<Z-m|gobl+?aQs@c3Om2o*0#8@*3uB<hARATN6=-wTN07X=-1~@NWkH$B1h%rJbsbYlT?jSC4i{Ax7GfCd-H;UC_Y{R7LJDQNL>}%sQF<npr5m_J|-&C}NuSUaO!D&PRbBhnd2}TK*L2;8~iZMC(78RU<Vx38pW$xTe8;$Ln0cjYivkMDJ&11_$rzaX|Y2X1vZL@Fo6yp%x^>z(&&-&W3jvqjsqZ_UEMJmp~nmq83Ns2?k~yU$Vj;uo5lVXoA=0qDRI&kr-Fo6w4PUnED3kDaQ93odkkooHCA4$4|Tf7cGaSd(|%IGflzYM&J>=g7zX_OMT-t^NOB8C_G;45d#w$h0)(Ug>~GA$$k}S^<9ujG+#_?U=q`e`Aio4-5CuRhcWHugDqJ=U&8DS@f;@viGG>q0FPkG9Nh}IrMb?02*eg=CjdZ%&>LSz))5iZ*8yL5BBfbp4la)-Tnm>Q$>bM&({E`+OayAD;Gx5TRK>>#3Kc4@RQ^73qwjV&o!iiiPU*&(!8~~cU;{>Wgfcw++~`ki?;?e;l_*ciG_ZErA?@)6IM(Z$5?oS`bq|o?QQYV?Gp$m6B=C^DavgP#sv&P<uc<$1qmU9cSA0wKNKRB1Gp%XwKJCDF=~m5$)kq*|3KfyT3N`>e-PA{Z^_$kdnZyQVM`~<;Gwj<>ac}C{x?Chc6B8+p4IEYU8{OcA>jf_&ZapJcfjPhVApSA{FmY<^Y?Y1*RNRpM;k|UNEacFXOYu)aFd2Z$Vgej&ZOiHipeGNLNI`u!ChH>NdfP~Wy(#;CR;9TOKLx$0Q<4zbzBRP5s<r@OiG$OSnef8P-W<fsi5fi0r^+GdZnK+!9r^0ZK3j>%4UP4i*@Q!YrAYSwNI?SpS<7JDW%cluORoKc{S-iwoY%LpagUm0v*5}74UFv;eCrAd<mIZ~7pOW4bc=#;oE3a@fe&g5s^Y!5nOKmbI-3R)?wkp@jA$*RFoD=hm_7|s_blRhdc-ZM$Rmci6Y>b3x2vAG)WWwD-E`p+(;HQKY0b4kyJ5NaceOSJ)z^+uHH`cCK<TSeS*;xfdl1TYe;?hH@!q9O6^~-W8_GK%GiF@v<4?_#>!Q(nM3D0yf|>CNeGYAF2F#_BBt*SLe4>LXiP^QOhQe6{ctQliN-+SE;g1^|=(<Km2su|O`U$=eHPATv4#t-lHeU5>2!qn9gUtv7hc0ra)!@%ZCq1P@aK{u@>|5LR*Ld<0(sd^AAR4rI*}r!XPIqkUe5gqTs{*L_`P@;9V5uTuo2N%Ou8+N|A3y=#L3B8_naX3v2mn}T)H<5=)27ltdqNxW@SGu@rQWH+m&XVQY4Hhd`TjispKW1>sE9FWffbnjR1=j3w5Z5eONG^|+MHJ7g{1a2lsa{>uL;JEKG>vIhvzI&leLMxz5EZ{j2f5ScIlV(sNl3r>Ad20^0(36RiN?uVqHPo=+|U|Ko8;utuOw=1(J87(dMFw7s_Mel3~M|58kaZ^1c~b9=LJE;cl%{=-eUIv_zpka25v3K-c01&0;ocrQ%pRHVToWqQkji4O~*U$jYmcQh)$puhyN*_~5cTviO@W+)Ub^2I=Cca;4~Mg3qwYtUr4iQYqS)_e|Mz-!&k^qBC!>Z(IgDM9i{`@$-QXj;*9h;?%ZE-Ai6#oSy)Zv5<?>{O+^|n_8DNj8WPDf05_jcM9utqR2LuyR5)vEh+pV_Ao0MJ-!FTu%AM;D5}+<jc6{ukD|FIeNEyyo0C&iC@g#E0g@nFv+b&@aZlSZ1ze!eE9!X)iSkj+(Hce{4NOVjMPR~HmAv@x=fxIW#6#;zJ;K>NclsZ!cLVeuBL=`cKc8uPt%~NZGbT0N5Ri!H4Nz;11eL3iR3NemQuMTtBb#9~N4*O(fvOvX%TwafQZPw|oAO{&@Jrhsmml)y{ASRWF%!6scd7N*O>J4?{|^RhHNF22W!W~pw6AgZrLA;a21F%Vn03cO7}#yVHhiLuM~@RWLBtH;k-{ZCoGU3K|AXCP$0#Ir;`Jf%DRJ-B-$1L#_@0dH3g}aGig$>sTe1``K4#Z=h|O6~kc#8dPNMC13o-Q_wauA)=l#yKpmR{1F0JCj^AkGZ;FGVBJ3l1#x@sBxVlam7gweuTVamGhgeksGCS=`N?J5*OtH+Npor`NJC`s4wM|%i8w@*oQpkmwE(P)VaXeJ_2@Szs$QMEkF_xGvUwL`^~8NNL!QfsmBr}xRR$_ZY3su;0E2!_e?PWkfb=JfrSf;XcDMs2SGDUi1rsZBkiOI6hRKllFN5tOQ0_c}}M!L{&#T4N2!RZfgbrI>Y)!`w_b^Tu1)Z)}(}YAkqi^QY9-T)nAPBS&7aUXU^@^{yJE7n%=+jq*!ktW_rK&{cjS<clEa<()AVgq+OF6IxsJzk$hNkLAcYV`UjUKsZl&)h@)U?_c8#SKQyvRv&%nPumNAf;VfIX~Sb5ICSS9`-MEAVw?Joy;b!~dmoFPRD}#-FV%L0bSVNenpU&IYreZpv;%FxXsb5%6;6P4A|+wv$z_i^*tV*(s>h?p`T7(nYZg+1gV{$2-qaG^Xp_b9LGDzhvPe_G6<9>p*iCQwA-aKGR<ov>^vEr1g26q2cZ*16bfqu*&2aZt@9njYwD7MI2B5i}TUbd(Gy7g1WCD7#y$<u$-+80wEc~pLrvi73rdc4C%zo3h70vDd)KnHfiZmc0aw|a8S9w9*l~Z|nIQ=)#BqOnvl$EmtmEb@mCq%SPSQ`ZP?R)dghRc<jb~+hp>abC(&^gh5a(Ww<W7%gofj4IVjSKGE%(HP;JVdd*-*bF+`rjbjaPtnGig=Ca+gdYmeR@5WeRyyWpNQ<?!x1WifBbv0W#&JU^uUvCGHI3>T^Xy8HA%?~mW)EB$S#TArO+>sCaqaE=8MZiNc3Pm$d2k2xTw|LLw5;=hhVELy#a=a{D-gm)xo=BtlQ)vG)wS0I3u$L2&Y485t`a!$B*u=I#vw*;A_jp!yvk>>jyad6gPk%pHYWqXcAn<p0XkpK$K>HE$3?yGNd*B*4Pn@Ja-*nXSB>A1-R@@tPDNjknvrM0;$|1QeFjRSQ0~^uXX(JyHSEZC{r)7aJLM4d+3Gs=`jI^h_tD3QR(e{$J0~-N&%slsRI3@Yma`*jeV*i9#=U91#WD8BN5L`%?kfWu0mkrN^OIdvI_UtB4I71SR~g`m9gn)DWs(M$M*BBn$h>_5FNVc2K=YZGI1@-(#)p4-8koDh2vcW7S^h`BF-A7qUg;&fcp`wAetR^taT45D55@4u`ya1a6`SG9LyH^L~LXE4%5`I#V9_)+R4JO)8qCwx{pbPQoDra{eKavoUB<KCg3=Si&xc`H!LI}OKc-gR0?gQ*a5DdX3RH3a3!yXV0i9?w%xbwjoSd4q_yqLAh|@@<!=m!y2nc(#fs!23<3PaK_XBf<p7$T%nWXF<qHc1z6e?9=ilKc%06`CX?}9XpWn#$6HsyZ@k2yC^c{_Qd+vDd6D_e|Lp>a0)!L_lH_fqcR(GT90F2`tZ_=QXCKz1H_RQdyHl7?XA3A8$-ZX#cjhdBM!F2hcHhV<)HtYh%sGqW+Wd{{`nc(#~i=@K>deI;yH{fiF+u$@P#u)jlNR%ncKWaHlQP~fcscUDq>KEyxpzc{ZL}#z;?wyh^Hybs%uEZE)Lm1%&90G6xHv$YCaFDReqn+1|^~Vg$tl{2FRF>5B=YQ@ZbPNJ4lQF*89=-RC&N2Fg|C~{<2?>S&?4J*_9+y`+)I`^Yx2_GVUca$!qS-g%IjU9yYBk_#93_dc6~+mj(v2Lxxt8~L3L%s+azvTJ7&XU#rn2Xg?>T%?PWcZ~cS_?&A0z4?^^2y<rys@nqI|Mve^W>!l@iMKR(le~_|Fo)?_W6KPe@_Ye^F+jdwd=h0D(Bbom;+)|Bt@t9WqSn_@Bpi@%?+Gb7#f&f`B+5wtUy$vz;UK7dic&^Buy3C_epff3!cE9;L^AFY2aqN{^C8GK!Ew=n?vT^X~tmoGy}bzDV*$<8Z$BqW2OSU|@*xC+%+9F_P3lgb6=9q|@DIa+G)Q;hervR%=;XRTHjhM6Abh7uLFS%3VOBo6kkPph)=65ITKuCrjA!EAZVN3duMb`gn6T?{$1;Iax;B|8h$BZ?`dYw<t^VurzLaKBtjCwT%bUAlZeOSMd<D(MCnv3I_jwUV!$U0b`&4^1b7V3eG$h+IoijJr>h<r}KyH?z;c?e{}hgeug6%Gf-QtYt!0sANd|(%e8oD$M=u1A^az!cWVlL#nT7nd-?u>g8}FOm+IGoS}|h(i{NyJkuyn-B18DGyXTvgVxm#c4W9C!bI8#VK9vtn2&0_O@pDJ=pE+i5L|=UV=F1EVM0=z_#Sqf=`?gHBnrRt|QCKLLBEuDepa*MJn^<q2s2E}wM_4>m3uX{6f8$+VNM)zV#Pp$m@aysn)Rvp9>A|U(g<L8Re$}hiwzzUgSP2rC7osnrQK|+}BD`TF4w4AVTDztR+Uj6Ifx?6d5u}|O;KN`vI0M4xI5bEcEVpjKfw?ItLID&mBomrB0vE914aa+?T@smQNiYniX)}cwi&WJ$ZRK*ABCM6&>6%R5YS&~<PrJBT&l^W@hf7d~LIQ(f3C!i<Op{59*jh~yip1lRXzd^BioaD7%aH_?p;%qWfK?6p&;wB!5*Zn6ks)O;1y7HOqo|ciOxACMDK@+rX){^|U+N{JGf=&*#Za%R2+y?2V&Otn8FB~$qG3o74IJz(BM=Y}l}FVTPh2O=4!ujRlEJVAs;-Nx3kJeucrg;DMKTxZ(kgJvT4A`lTo|$$Y+YJItqx5pOc$O=TVYg;A=x+tpTpQR^QJkV4NFLz4aK!V!tG#v5Y>kU4>UrEDvoqh38o^{MZ|@4&($pX(nPx|qPwmgE<PupYaIok0=(=7?Ev;yw$dOSp)M-Oc`#TgFdPO0V3)<N%)n3)@c76pi#S8x=v;d<{u5c1u|daLzJnU-+3Gl~!_=y23oe4cImF<qxv=jZpj%0*NF@pE0_^cLj)4IPK%i>C3UD+`#K%j!3cw8}lcn&0vn<PcSXQM0p{``7DC$y<k}!wjQBlFWyK#MjtBR|*3GYOLHK-b~aeyn>0Y-Gp!GQ#V0S_D|m|_BICbouz0UAJu2NBi%kg_+jP!<_R*}s0{t)<cf(g=~er#clCPDNb`SqNDRWv?mfZaA@R8yfl3^w_CZDRK*AlACBcQkHppwteh2!Y45nfl*{x^Y)0M1ZmRy>&w=lN0>T(zG4=c%rd`-BZnlc(6~X*B2(<q9r5=23l<g5R!artoW)XQWT_|}sv?zCRSOGK)2YeQ=o(urZT`H=aKg^-N867ny_Yi5u(1bnptKM^VBHAws3UCDrA28Qbu>En$nvH4Fn#wnlrIu>dH6#Ywbx+e547=_wAG^__v4<?nZEZXwL{)0DrM`3-YSZO`b7|K<SnI+ss`cnPIuJaK5mZX#?+-LZ2P?<PSq@2T6M8Rmd?%DsY4G_$?a83nW=Xb^AN_T$k%pL39+-exO+YpAdp7JKQ*J`NJr(VWP=r|x+6=x>Oqhy)+!^TQk6>Ws8FGw+ljeJg<T%n!^2*%bFIytn;+y|F^03&)zc*zxhfUt7#OTw8cOSz(XcMY*>v}e)Q-GzOOC41P^xBwxq~04f47XAYB^D>EEWyqWNHdS1Quo0SWs%+#?PWw>d05>h-4@-oY~B7b3b2K%k)F-&lo&eigs}YS@o*0^^m1w7!Sr`P!d$7>_g#Yq+VoL@LD)sJBsQ=0+|a5iN{shRNkKbO`5Sm>pUm}A9PQGkaw~zCG~4BB4Jv_Ss)10I7_osfbL(DpoOnt9*6~mfg%aNOx$7R+?EXqrkt*ut}vKNQ50tT<Kv+w74phC6Zl*=o2t639d6RlILrfssVJ_NA#CETyXU<`-67lk-YphNVU)MiA2V{4$TQou3b{yKY!nE(Mrn{`9H#|Rxyibtu*MU9*Qy6xxd&B*uEOSp+=Ig|6S3RC51z&2a}7q$U9}7h9FTi>=*l9g4}pfYH|3O3qyRqkhyN_!1e*#ja8BLqG)-=*STj+nF!P4SRU_<#co{xSZKw*X9gHuRT5%@M#3Kk6b7du9fZ+ES`X{&nC}R}ABXoypGgp@EfFT?UP6%bgw@~k{L0#2trW{p4=WSg4!`a?&$aeE#`Mxp;4j3w=kq0JRfZl8$a~M61zW<Sd!xKTFHIM|5KmZE_@K|PGVD)J<&^>RpUS7g)-);CP+M9ZDF7O#Fn7alcF+P^B`y)g_cg>s#$@EROqwwLJ4SedN$jRvs8^Q-;-C+10iP7`Ab4G#ic2IQq&{BspLb*vo$=cNVpuMhpN*q}-gU{o0TOV^`yHm2lGT-phD>FNV372*%<6gGSB=J!*la-VX$7`(d892%XivYehZMfr{RH6zMCS-jA^=2|LR6Dxo8jT^8n2s<}1S1_rM(1*S_G2{iRAiM(1ydhv7!S7Su#jL-JUVX{d?HzxIQN5I<JJ;`kL|VL@H9>EYou-WteVSasxYey+1XrmgZJ8Ck5np^3B{u^h^IxCg0!pRTxcK#MZ}7eG5WoV!7gWcJdNwpG-n%E^>JOWE<p8Ps$6)k3y)RjcRZMzendw0s!g&k>hh&>o`<YrCgwu}p6964mw7rH&;Zjw03aZci39R@I2=ww7|!#3w4q0n4UL701f{4r1w<4KDdPwu1{46mfM9?D0JICpr<QD)mrVp2-~)*;UmGftr!V<2U<Ch9^>Y0Sn__R@mtuCob1oMgH(QGwnVJ6*H&1$_0o5z8j_WN%b*SjkBAQCo_8s9MC%Y{>iKUDAF5VGr+q#L%r_qJzcOc%l2*cz8K<bEG5}M*674|SiYf;f^GH8PO9au_LFBefopp*TK->PZ^XCxv{i!9&GL;>U@>$}Z7X^rpHi3N)G=M?&<ilKM?>vak7Nh=|Wf|}YyLUTt8qG3ToH2-xHWILs3CGsy1^(;RW$T*m_00WzmEGC!XCxWWN@-C`1&E$~f3$z}<{@Cgr5LIhNs8y5WudbLxv(EpZ;kujHw6}4WQj2A+OjdBpeoYNaji?VtcDL#L0a^n-U(cQmKt@A=I6KMshyz+9BwyDWga>@4t}Fw^)OB;^Vx5L8RFXQvH%78_^*AR%5Vq{vr)`m3{9T$TKP|Gde+>dE_~<tRtK@lfv4*Dr$9L3fkw@I1JHtKHxpZu{Q?~@#rP)=CGS?z-ZmrRt5!rAz69s>s!XF8)xZpNCL~2cVQD14kR}@9Wu47GvYVr>6M@wy~mPu3GilF`5yTR8;r)Z@?N<{6rQP~<q*(2$|5!9FEDH%@(@l#K281uU+lvp-7*v<8CA@}8jJ$DTRddbWq00D7lE>g9t9?0ATzOG84y)f97o|`&Lu#u1WH>3~%i~A5%imM7JToRi3#b{!}AGIY>hGUiO&an|qKb*i!YJ_is{;3nS$8RVH=T+*&lg7lw=wM+%l&ja8$8r%FPmD$Oc7MesKARE3$^0^(X?D-k4O1?~+LDSU;Vulz*rC<;O@S9Pa_JotSv!}Nc|-3YA*jJkW8?f%Yz5N1MWVAmy-N{1$6I6TGprjuBYM7MA?Tm1h7ReX<gsL<bZ!B5qga$Gi?i8}x31<L(uSOoIdUHIe1Etk!J0y$g$)8}9}D5LNU}2_(U=e^BnU{*1H5Tv<y2X`wABF&0~#q69#z~taOfOTgNWVs$OR<+qd4s8<ct@R6}g@KpL8J>mNWFF8fzKpM2->sqsNu~DX)kfX&c9kV)V_FD!Rrlu{<?WR*~%YBTGsO*M>FD3^3y-(vd6OEkKdco@>zr{}Q3?*9E%B1m%Bm#8s0HkUcDPepv$I)P(i%ta@uys_$b~ICN2rK9YR!tga!W%TEX`v-X#sQU1B}J~&!Z++bZ@Bch_eE8n)k#yv?pS+~`e2OAZMHaW!R`M3Qt2JdY|cp0V#A=rR23J8j-uWU<2$Hxg?!!fSr;M0bKb`8-y(CVBB<~d$JCc?mU5Q~C3b#QY^M2gr95c30cU}gBd>Gp!Tp}U1fX`@1<asE!H0!jwe1#z%nz$%o94jlRyX++Ni>Ro5R!@Ii1HNdMsg`(sVU+@2wm9#4CrURB6D<!(kAH>!|RIIrt#6+i~kyn)Oht+-)h8r4;HqG^vgNu+}?I0QER6D+j&Aca&#QAyx`1p7Qo*heN=7qP~B{*5S{7vo`wq!aH8WO1`#H0+ftG8uKljQ`?&^~i(&HiuM3r)6L62CixF32DGb;9g%w~kLHy;XmA0DGJ{v=TITsFzFAD1ur~ua<B6Ncj`}?+!n#c^ehj2&A0!C3{z`@w-zpb2UUrRg{`5(Wy&|(4Cu>kOuU3Bwa}RM$P7gI@CCfG%6P^$BR+CbI^Mgzj@6Ta<Oj;N3ZZ_tO!pG_D-8q@cLSPaAN3BQBpc1vI4~Ix0ZnuXFuggH}u`5Uv&+z!D%_cWBwszT@Mr~r{X3vOHNi3_H_ee;gR8LDw__7qt^&SG}8L+zd%0D2Bk=`IM^r$otSq=d_M~(xGI(gaDvkpHm78HRN#iI-8Rg|TX_B8F-bA-o2L^7(s%1hJJ>$^z3Vh-s|j19&rr$Gk~HC*RegzfaI-YNkB!M74L$df?Me09s20zp<@wFcb#-||(EZ*fe)?g-Ld;Tv?g8B-j_;8^A$ci@#ne?@QxLrj9<C=##0C-vG_!r-qFe3elc!`AYzl`49nq!{lC^^T@o=UF`RXOc)=)Xk)!PoE2W4gl5u=gQ7Y>|zYN$m!YwwpsY9d;NSxZNCjJV|_&ULzf)xnbWC;dv%y)uJPD$3(p;~9PjsB+OA-dw6~M>o`r;P$Dn9hA?uccRZ;I$2?yP3x(OXmgkq_E83*TeN2HhCuUL25`N0Fhf@VUoUMrY=-E&$F7JVbFb!>+K*ivRrG36MD|oRHew5weL1=+J4`V;VNE|mP;-4pexQ1rvQt!C17#^2;BYvA`Fa>$^}S2qGUe*V4hcaFGvM-DM>M;Kcm3WoCcIdjO=geX7MLCmpMrq+H`Zp+Ynu^Sjth~2&U9jqzu8Wya{<hBJuodA%CLEK0pA<oZFuc{`45;$+K4I!8A`aF6{0RbI`mTjO+ZU$T5%BrKu2fV6NKSHJ5$G#=qeJFWIsA~WVGP0)X-EK9N^2%^}HB&8Q7g$Ujs(HhiYCjXRRzlX;M~dCg;$iK2r^GH<6Ec8+4m|rCTmNVfNRBFcwsTs1Q?Sv?#9|Kqcm$zz;?-Z|S(Yb@tG5%=tx}gMSVMjvbSCQ?Hx%JKM#|?#lfxNExZZ!Ilm+|Bxt-j_S$j7PHHdbe-Pfc0;zyok2y@I&vK%>?%HcVw$CT-9z{AGS}^+aolpNAmaAP|Mut}GGQt_wKN9?kK&r{PXPAZ%QxACW|jKYHZaD`Ox$&zNoD&`BbAFQ_lBb?$#Xkh8`{y9KH72#va{opc+THztt$l>bIkU81Nbd{!j@9=Ftjl#?B`HlDEaq1mko^jq72VGVF<zS(ZjOeluCLSGPa4;sSav>LNTp;Pj$(E#_7b<%o##YpB!sSexSS0$KH3*hg%wQE}_mg<3tDjC^Eyq@3;MAt{`P{OIja|<+h=|%-D>|+sqAxzFLbg`eZySWGYN6rq8?%t_);&S4j91m^w)#k$`(k5QpM9oe6%U$}q%LkQ%8*RbQB@m=WB*`5-x}M$OO2g4ACVFK+C{Kqsw0I`Es#8--kZnaeG`X^Ru~1!}JOdAx*B!q9yOfNuZ<Pmb9g2~2RNp(whl0T4$M1(fK`Km->-4mw{z(dA8~E3;X7XNv%Ru>tkt<{U>(S>dt=7aC*QO;y{d1ur1K>*TSmh^*x@n|WH+0{Z&CA?vt}1Ewr*89U6x^%V>N1{j($?!D#J*3IS?X{c24nVe0zL5=zVkNLYub<;drP>AuU(xy`iK#nMBGRb;pt)${pQ5Y~Z3%cG9W*o-WSL@8(nH6&_gS<!DbR%AEj*!<Sj(>s2*)%;vXr%WY$pNZ^pBrqLPJ0IfN~SeN0qtrZ0(prw+m~M5P(>gqT_<jQw$0PFg#|3ey6W@Z^RA@+fjIjj5LDXb@HX25J`%=0YjD5X6ouy-g)Opsddi?jPS+fjtWw#7=DuN$h#_|7=JM8bc!lX2mQ)v<2$n`YQ?dq)TaZ>YTgi$Ic$&?FBaO+Pu)c=FKVQ->*AH#=_F~4tu>-7S!&rECmwM(k_)#q-fsKUk!5hy65|7xz45!-Crfi<)&En!`FYxXdkEagbidmq_e<$*fj(3E<-_VQEh6%1q<n-o16CR<BI9iPic*mBhL&0mo7PnnB)BH-EZo3L2x_L8MVbpdWW=k-6=tzagbF{v<h;)(Wg{CONB#xUJXu4i9w=mIxQlc9Qu}@#N?a-TaT%zNmApo^xM84IYSdF@<IQ)Tu`lCtJR2~I(fqAHv%uz&U02+T&<SW7Q;oM&`m-#4uLhrC%S(_&J58^N8Vlmt+4L>-)*4i`UB;kvX6Gfmx>rqcCy-@>n-&^|GLv2N+s2hZ1LT-3AN;@(=G&*S)9ICsazw=0sgF+L+ZH`>4*Wrp{Bac0lkMtwO>7e4Pi5#z{Z-MgbvLmu!*fi9F6_EveY%WM^ve#FB8jeZ+oEcG8t%+3U-~8uyhX{_0EbrU-xe9j8bedf}lz@l^WzJ6ej`>HAnq=X)pg!3h0NE$P64y(N7$(MVdnJ>3Fu|elWF6kf9kWLDBxvu%2H*z(WhDSm+t^XfjkYarTR*A(d`J2o`pClAIy)kO(iA|tHQ*Oh+wVO*z(@jh=?y_H*@i)47@CTGl<L?lK(M8D0Bbr*@nvNxet%cv)VH99d;8X@v!-17Dbm@8+obN6M=da`EP;;|PVq;roTA<nZ5B9JXH}9(EXWux=1;70vmdG3+s&_fXOyu%Drs!lmfuR{MV>4pj66TLE->-oI)YKT=IFwxnh=L=;7T>5E_*@|WGfd3KVod`{WW8eNB)G%WN<}6o6S%*By~@1n^clP9}T+d(n2-Z-CdzVPF-n^VTM8aqkXsl9fviro-(n5f}(`DPDR?@8Am9;+$q_54w9VqYxMUc`1WqP={MANesbXgYT@XR*HXhslx5iQAU7CdeVxPb^Kn4jLa6Xl*vWG!(<R|SRB0GNg4h%rqm5E5uhj0-qZltLg=}iyEDb42Gf7u35Qi=L!D?_GTPZ-lHOsLX4+uPf)%^j#Y*x)W>9V2Pf=c#03I=y4-wSw}6juV>7{Lq8arOfA+s>=`sU#ph9Y0hwfWcvr+EigG>d{|X8+xG8OqF^zFdkkyz2~$&n<2=mfKxm?eYu)hum~CD%Hz2LXt6zsoWvUOb|{F|X7>vtQRw&@;Xs%h=c^hH5*gFK4@Np2#QItLkJ;J0Ip0w_xYZ}a1P9&l6K$iGEPmI#ugfPoNdE2LbBURQBwH-e@6`>*YBw_9SF-!t!$!+isfc_Tnpj6O4qOQ^YP5hCG)m?;()eYMDS1P&kz0s)CO8dVC3ROsI<DrU-4yW+_yc4ATa2c<{ZTRw!iYjJ6Bbx6NwY921v1N>T+p!QcA|U8TxdNOvT6HkL5$K<UyoTp8dAHwzr=~~5ntShl(z{S@8j!DY{CfIUJ~FzsfZR*WXv5bnd86NYx*&U|2xjCeQ8fk4G4OThj@)B0SU{Jz?IsW1!rxGfZ0xprXoF|GqodD1sa^Ea8?Y9uE~j%<Z*qHf*nbF5p77>_Z&9kD7)Q^)r!a!5xOdIMkc;*f<mrNH0b(iFv6#Q)HV*cA!v2j*~|+LhP1QjY56LGzj{5^#P~0MbRVN59@dA0uzMmWBIX#^0mujOk)~Ax`+M&Z^!;-xZbYyNG(%{y5|fx0laa01^Q5%*+KT9(Z8(0wK7!p8qkxv!it@vA<?OAY+=`XWnXW*fP|ms`InE|BEJteF1&)zz0A;+jUL5`iwfRmC5dkI0dtV9mN3biQPIv#dv=#M&RQW&>L5M5*q&9-wj$$yD4rS52K6P}rM`*pD>uE=YPZ46?y5c4=dT&oLXiUTZ>yaRx7Q-sLp0gE%v0)S$PDfSi^O3v%EYj_6%IKHz{EIt#w7>9(!iw%ArRE`S$j6V)-q1aNf#P)7c-HkuhcsK4o(ALm?7eB0J=(CC<%-Hfd&f_U&DjfNK9pEw%)(QMGJ0$3tNzm>VY-7|KMkpx3-~;BY0*w;{=vC*(Qx}RXynq%I<@#V8{k)^DR6wJprP{vY53wuL7VPsBydk!_JakD@^g(MP|C)cYQRW-*|FN$*m@Bx1q@-~(*3!R+s@V`L;D3mD_C(E?=|!%i~t?nxgM>(Kc^NL=ryT(K9akGkzH^h<az4$#(FFmT3qyXMzK6}&45KERl1T&7)K$>=n3EAbw*;U1v7Po3+CeJjpoP<YkroSiQdP9Gz|sO14iP8biI93qE|m?i#E8H1Rr2p<<+Gt9ymWcLDlClAgJSh7C+Sle^JNSJMS@;Pu_Y7v^7j8pm^APD7dNl&Qm;~2FoHn^Fh1zy3vpxz%n}HWxAJ&4;J**=l2{Bx}|>xCdJbCfy@R!*9qqd)YCW)wL3z8JDQm&=7+tIZaQ!5Bj~4hJ?n4oX7i&OHECq+Xcwx?rGO6B(yVR0IO112o;GwX!~=E<T%u=V5dfkW9~`HcGtK1mH1guu15JI{7d~!mNO-XwZUPr#EstOaXu_wSB}QF>q1V%vV4n41K1)q@tzn-Tb!?K2o2{0!6yfv(($In>{-VwEp?;k>j)Ved8*2uUQ2ufM4|nxZHYne?JNwY&1Ce|yn4=Cvn)S4&{m<J#B;7^k$r~aP>hiG=kq)hw>t1{4PYD0G8v@m@q@L!p!yoiWM9QmFtKvfSz?8#Kl1I^_17@J(cKe#tr}>{MdLtP(%H>@Xgkjd7pK2O1aCB<hm3RZ5r;MUkzlFnUr&pK9R#FaJT*<bJqZE~pG%wT0IFCx)C#V-`9Zul=B71A`6{80f)QB4ea8{1xwt7o2oF_V4Gk3^08|#qz;i1)aL8z)P?L~mtsMC)7HdwYxA5h_?t64o6MPHiePGm&*8A6V6%;|_?dO%4`7H{TD1$8u&N0<}4K551E$jZwTZt4L1DH!N}sGO-k8WV(5&5VA0_IygyF(dY%H5Tn2F#9m&b9QUW=CoR?b#y#^%T$=lH!4F8XVwi_htO(pkW@Uf)_>~9-d%OgHyrJj7toVf^hj;25Kz?11!~b7#ELMOF;J_#`G*IPyRfUsxWU}$t%$UZFdC7!11=MkvM)&{sI!;cmBwqcdI$1rGrh(U6o`Gl7<yTl&{b*7^%_L)h{sCSb(7Z3-rycTWG4Ki6<n6=Q}K)eE2>}g?xC-IM~UAEO%}TT8{j@Nznz(Lp_!kFecOwa8xjx&-*Jke@t~sq=P@0JuPA~_$>Za?esp0t@`nc*qkn5u7_Zu5p@~z<Von(go$b5yfh|*oIcu(|<;k9wvi`u0GQ>kWThGjfaxhI-%(V~qRBR;D2|gmZ<MfK!`kIslsqCaXV`afFTs<q0F(WmJnBx;BFE(rBlbxr-71?Xt(4fl;^U+K;V?@{f?Mj_lhWy^Qa!^xLWCg-^GlqUQTwCFZ)-p4Wd7^bN9tUzPJq7~>bTW%>6jjM1`V7DKK#Wk2L<hGx2(~RVmGo6jo0CkCU5ZO_hlDVOIq$V!nI`G7aQiq5r|X=#;yCh7?HV+SEIW{8K8W(v8zV-1k<$ftgUUe?_u%RK2k$}b)_lr1s*=p<?2$yRwB`q|ZG&DAV(oJA%8}IFEK!N#NWFKcx{&W`$f%X(%V<OxF5wQ{GIbVf$rY}kU3>!VyT1f67R0hy+7o3?HmsDEc736seq(r5-f2@@Z#`f>6k)odDIX44dz>2bY?l1lw!E;_S;B<1(}%kgPL4AlHE}9U=A$wXkoB?hT|NNW5JLqw85qe^x}E5XpfUs**K4t}XJ%hv?!h`=@rW!y^oYKYL-0On6UnVFu9~l|1D2T<CMOB7RWb1mSf%fUvGde3X9(aB7V_vI755_o{2Cdo&j46-K+VHxY)a^0H%><Z^>ox>j?6nX^{df5N86fP>HSMQj+o4bfQ1GlM0?@)L@*^RQu;^>7AfF<dti}T&JmoI=Nk>ro8gjl0)a#ZDgZ0evxH9;X@`&;i?ph^Te6=b1r?O0;>O(wi?r!jq%?CN?t}33mgLc@CE_m-8fo+r`HykE5|@#lgjJ;Vg)h?8C?n<h>OF5&K!Nbln3jH32{R<Dah*P}>L`6N22T3k!vt!FUATy!>b44gundguiYal}Sspq`-0^;zPNn#f$bJyG5{P0Z9ScR#wu28t1iN_bQW}MdfoPqBie}ZSt0H}TMu2igM-4?>r1=_o7jCS?LF1L#F>A1!0uG4IWZ+4-<Zv1u64!7Bkkwf!Cb|$=5D@OP#%<cwi-nc_4DfZR^`{6@YxPzRRJ95r(N%C^LLfPcZU`Sq%{A8d7Ag3}=hV}xtf<Q#q`+vb4p<~VMko{o33nr-0i02ELL95&Lj-WJCKK0jw`*c1rvKjZ=Uh-?F;lm#es}`*;5$xWfcOQEK)?fL+|y@n)PQk*!-O9@S4Ez;G)f*&j<RZ0VHr6~Y#u;8r0Kyl=pk~0OeV;<`~s&*5&Ybw!i`k>=D)Qmih9M=SOi=umx{S#h~f*(M<>u{AJQA6D#<0(ok;CUo=dj!Jvg9(okcBfS~a~wpFVCoaS|wt8m*#bjD9F_ekk?r8ZBW-VzdJc>lad1y_u8-rAe9QKKdsIT^|I?Duq`+p?^W^GQ#6`8Z_{z?VpLAddFevsryw%^M;X@E@!oQLrIETH-Nv|8NAb8g1&{BJ(NjFGPDK(JuE(<XHmS4oKw#XaD|+d-3(-VQdZ4LS7>|jxe6NhQjxnm{RvR;;<Q6oNDo2sln9q+N!WW76&=61)+qX8nT$@hcIn<MUc9wA@3fLHt58LMe0975{jcLyK|ZjJ*hoiYKX*ik1~=DV8pdIpYN4qN>re=kA2}<jE}1qYwSdegx@wo39meG#g$Cewve8Am7B)mTs#e|<6ajGdK^B`p0k6(Y@v41lnASP(1PKE~{T)?<KE~Y_cZP9|U>oLPi`g*=JJCE`z~^oxB6CRgx3k0kFoi9a_(cpRvfO_3u;4wPhO-}_sNKP8;sNYe2~EZGuq>JKRt<c-<fO{UIQa6VGDNy}8<eOkp1OvC2(c(MPy^ooqfN`c53yM(zDrV$XGjs`vuKy#9VrSGPyBqKLx62L2q)xxA^h?@CoM_$Jq%mW);Xi^;4w)}4*ki5o1|Z8_*;$$<tNrGk|Qd>(UU4KRdk#RKn!-5j5NBQAS~&;&>{&iVJxwfY&7x=L6ujeUj-&K=d5$jTzwrQFbi9%wJ}gOF5`gPE`m>sU}9Q?^m(I;qt)`DD1a__nc+C=B}}JIfzLiruD;%hNxA4P2t0Op+If}JSKTFB_6HqOC5pC^#x9wH8+XvA=uth8z}xQp{@nZzvHV*8*MCKBt}fJx5F)Tf*aM)L)N)1+wi`C&zi!xHYkngSO(3_&x$BnUv!UY+B9X}ArFgg5V;yu<Tp?^|o6+`=!5Ky(Zwerz_$qxr5=A7U!Q0vxJY|ifI0;OElK~;SK2`)kED{L5zT;8lhu*e@VsHH=?{m;mNce0;3|FI__~;<=Iy9g<ZzQH@AHq!L;yHh8ELn#LdyVPqw;COA%Jkg~AG;_7RTl)g+?%*tFo!Xi_oiFZj0+x5Wl?a>cGA4T2F2Ww4ZuWvWZN|DDgkAxlAO^RyL~w+@F2Q`p0c<$8{OUFR|ScWvxE@Ss9>ra9vSsXyU75@R($GG0-{D`Ht*JB^cRc^kL1^Re^*8HBe!tvf-@ghdT-H!jj5Z5Lbaav=|sI0Y086KTxlhWMp+QXu-<iB;gENdX4xp=qwjI6Z_Iu$mc31Z&8wBSFc~5sS|=`4mG4n>Y-ZdC+>~M1e7JyM?8Nt-5}1NMdfSQP0rM^P04b=g=JG6n6S67D@WfwH!A4SKq7fzv$&e~U!Ng>#x0}IWgim-zp)MId`rNgqYXt98b1zoYnnX4s26ucU0E5JQ+z|?`<+8r{{=9Iy;EQL>K}+XYia@X7&L555|2$QF;S5ZWSVOK;+W6|(HNgo~MOeO#Um#~o78UAEct(J8E@&3jyhU*p9$vlBD+2%bqsWTSD8@a~<f#?r`Cj{N4l!g<=US*^&cQ$7?_GjhMClT~>qyWvOWvEImo!GK_r|8XD~McMf54q_)*+!44+K^ZSnXE59pXZIoS$8bEG2`S2!D1du>(cB*WADfIv4uVRjzuilLEP*BOsD>cs;55JV#Jmg={gFH4!Y<QoXAbF1lHr%KE}_7&O;I%|@)QLdW_5V8DcX7|wzlRg<qt6Dk)Kx01j5%qotRUgP(GD=^6#!Eiw_XIHb9RlWHym9Zd`NaivaDI3Pj+)(k1465Lq!sMYe-5l9(dofXmjnK{C67k`LQ>@3TMS1}6B&#LL!I_j~jtAwAp!w#ePVK`6`_{zeQ7)EzM_0R8_keg?rAyd7dNq4S#a2qJezN*83pI2KA-_oj2wCaGFWI^W29UAL(l~<GVJ{m3S!;`$xDT8nDGHrFsN{%PINoJ}@(%L?LZoM@+Uk<XjKyKo`Xk0PTAkOoB4OH4?9m|Fd!FqIS)&uShPb_-Re@v8kZp)&hY)!|2Ka|Z5B+Ts|GHnsQd2VPM0fr;C{&_7<S;^m`$<8zuFb@U_~<*Qfp2=vXspNeLp6Fr85JP<FoF$Ht8-Eb%$5qkCUN{?lw_dB5Z!xu`2@}D-uAYV4*3xJGxucU75`bitOwnz;c9WT6D7quZV30V_qnr`vcLzkc?%sn*Vpy2%23%|NA0mKuGY)Fy61>IbyG%v8M4%tXX)JIrS?UbhbEh*Wb!^_&`9Vn7T^6(T^7Pb?EW@~FK6Rt8rtY_AQ2bm_=3}$EI;$a3yNE3!l}cs7tO`wtadOoz;6x;&^Co+b+cUHw^%@={6Q3_up;hGY!4!heRtaQk0vW>Mi%+>kMdv}uue<f+7Mu1`+p%?mv-%|hsy1biM)m3i2l&>73+G<y!s4F2yS?wHl|+Dmc#Jvkb~1pWtgWmdR@Ae{a!xW{7JC$%d(99942ibwk1<D-i-wf*D-nKl!%jy^a1@1t$+FI5q04Bw4yAAAes4~7X>3v@YhA5r}&se54kADT?|8Fb>;Hr@AouRBS+3G%L13jH~&-0`%8@oR92MfAWs9czv1>K%UI)_9$5y=;ynRw-i7u7daU@bt&y)P<!tO7N5R6MIjAvHlcqHGa0G~Cb<&LN8r9{IB7dpjj77*#*cUF5W#~dxYdK+2eL{L)R7L)`fy<Z4d|`>g#Gg4|EmV6z^j{J*Gd7&0dTY0W*_&V_8Op9R(Viow`p*6A+=L_Sfro8}kmD`eFKaQ@)sN<^J+P1~{Kkqc%?K1loFVlkLSU~nv@CaoWDhy63u23DGe~1GZ>S~~ExYtQY(!f!J0&Ms4^fsZFi|gQTOp90(Xw*;GAInhb2Xi_uL-8--j@~+s<fHN`_1l5C8k$jXq3Y>`Cl4iv#Vha4r6^hK~b^~o>k7>7gxtXip|DdAv>j3DM75B*R>mN7t&VSTo(zZN#$Dx=hhG{{Cn!(uV1zzc3&(&L2}dk;5wUaoS4SirBlK`z-4%m(IG^H=mZneSE0kR)BjW4&XM4q-<XF0c}xBx@xHzryBkL(m{RYNQ}=wNo>vwr6nL<_wudO<nw#++gHtGrn-Y3jVl6F6OGP2VA0O6)br~tH5ObdIE})vfT!O)US{sy`KD9j5V3sA6$jes46s2@eJcsZ$+SW%l)`m!Bi*SKzxTg@cc%v~jDX>WOEI3hZ&y5O<o-@x>*4+^?X}_$V#9UHmV*Cvwxh_c#Fm`0mAj((Yp`861evE7fEjs~#ko7?$6zU-eq_M-Q<w)yN|1!>v_piLMK9s+C##Zn5m;09DB_+E-DfEu<hQ_qtyZW6hMx&@n=n-j7Hr{8C7e()Ig!~>z+AVGIu~;5Yo#YoAHqwo3)iI!vW?&W_9FBUMWtFszxI~Rfu_Q`XCA@mrV!5+Ct1UzQju=4|qrLGK-tZ9gIt^Q5BSrkeydPM>ld@v+r3}Fa!}njoRBHzcHu@3?V3=_dj_rX}k3|QOJ@Q^`TXKmMel~4(LAGv{Rgc-fS<rWPz~N;MxJcqN$rzXsKu;O|_azMRxp_gLYasqq|B(fLc!TQnW|?9TM3xHOzb`~b<`#Uz1=oUA0+n|>5Ke_6$@;uE=f#%#Ade`<EAzcQp2^IoqKR({^^Zti$U5NeZ6+s?C=I9?u_{5S0>Yks=4lPqwnLS{I6X))3HkLXn8sar?t%4sa9<!qve?caqKbx_xDKmo@_vK9ipSi<OG@croTzbPbh|UtFEEPF<Nw>6zpyvucar<W6yQ$4bYEeIc5l{(POYj!@<ua+ojYmBA5s4Z8nOqe%4GUREenq4VC&c_Q3fQi8tNyht8(e@+{8D+owi9A;o#vrYyZKPrLY;G*a5E)baD8ehLQs}%&*&v%M$GYqW8nC7?euzl7*n@o-M8qz<EDCj}BgFh?7=6t`Ia3P(&Ybj<G1e8R(y#KyU(|g)%0%Cz<LGfWov+{Ya6TP^}sCnEo9RvD0F;Ior%JaHn;f(THs)2H9S-q{$S<ryyUdX}W%dSYLX2)0Vf3Pq!jH&KCjqfDprYJI_(CHZ1D*BG@x?q&Fn{to(?EtFhy=>F~#=5n=I7N$`B~|J{t>T#K`BUtlW3d-J<r`wK)`2k<p*v~xCGrR*V(Ns%KP*-iuf$JvVzNm0w#+>k^2f10y(`iGnE;X!>s_SnN>Yj-z@0J@650d-qH!U~y|VTLT5pEY42e}5K0>-)UDAsqv3IteHx%CHOc;)!W>mXHuX|4sRJD&+;rywi>44i~?IKC->vxteOA=xNhWV4Fr@ju$8Cn$!M<omJ--=vKy>YT1a9sq@s(VUV*9_P<%K<&-Vz`H!%6cwjDy3aIj^J&+MMyp9T5OUxdP55K|zk}(ysk+job%4gREtpYCEZE8FY48I%>ieRF)9}YD5H8xVbgK0H!Mg@*v3r_&|;XKG;!{pvj^~D?RH)8o8LOl4oHHhEIwD8Sav+8mNJnW|d1`-x_aPrKTp{H)uPfl8{s&4}bfcCOg%101+Doip?mTRw!J?Q$KcXTcGD@k`4v_9S=1U_!}B-7zi10j>N#%oO?Kp#{k3>Ms5XB|X|srH`A2U(BWeX*uB&sXZNuDGXERPA@eg;A|wD0a{humyL=0yN9Wsg4l+fKwWW7=-?G>OAy^!yM!t0~s{5wPUe}r!ofNc^s+fNPx2q7S|d3Su{?UryVJ|u-H94=mF_+6}^QR6G#(cu@d<{X1gorGDK<#oOYH<!&RUGJlNV2<C0Hj1+WVp={fEv2LT3K3TpwMpzY5zQ}l*&-aUKz$-75T0n>AZeTPhpzxvBGGh9H`87Xk?j9s8e-%SKTm~+-SY3f4m4I7s#d!S^TOn3^3^Wsh*N|%mg9CW1tx@b?uDha-yj_?{Vyw3eep9?m7!m$e$qlF}0!!b->uV%zOQx`Poc<Y4_gb=rt9-69xlv_o|-BEdaq+9jH@L3WQwFDJ`A7Uk8Sw|t#lT|`56cl>lDy951I_e}&E=p_2gfOWnCn(NQb&;%<9kYE=Mq_R!yu>zS{yBz_#Rrgupt7`gp*Dvigdl7Bvp|g5SeGe=og;(QXCd%5Rk#siUgD@&s<_v>$p^0F>9&02=cDoh2}+x1g)XRDpO8QgHnaqioo%91+A5E6=JgJ#$;2l&`xb6@c6VxEd6xrdX`E1LVP1aNyN8<c(48upZUR;qRS>v>!WBJ5?^4-QsUcQW?9?|KG@>R-GV;~ChfH(1oEc)RJ;(bu7EBKBsGeaL2!xj?Mf5_0!szE5m^oL9Ar28Ely~y(^UH3{J6Wt>)_dg`np4(I+Y_)7MyWWHAp@L_MH^--Vr*L&)(H(|7^J>&A)91Bb71d(lu2^Ii^Os{g3^oWd>ayupF3y=xlfOs?_1GgWjl%PE2+XgHc)u%1KIvLQQP~5O!!WBhpZ8H683o}5s>+)r#l$xJYlXB*@MAH)e~}NLTzAI+H%L3T;>#mY!`VD61o25g*-ZSHq|t<woR60^7axp6Lko+3LDr2oOf>sfMfZ#VPDieS8voBg!8tx^v7rqb9O|=lKg(L6jt|6s3v?0qJ-B4aRsI*^0U^uRcUE>qMfG83Q<5*e@@VcDXIa*W2K~tq`)U4@^0ox7?#oWM!rIu7{BeQ0*bKca}k%CtNC=FvS`8eI=)Ec>t+W;L1WnA7nk!3Wxc;*zrH6IO2P(<IZGQNanQlcjGfAD8PtUIn~n%sRMui)?ZY<Ip1fwiCAJ0v@iAl{N4~h)aR`cm9RbACS0^MTcs1M*kMO=gx2ZXRdT~V$&Zhx;hkDC?KsvO(O8x1Q8{$<XAOQu$O4&%$uC}yxWOx3E_vMC6b2s=x^Y(hZZLStcN0keQnjq?_{nG-Jpnuq%dP~N4yOWjmZ98{}TBp7?Xg*9uVZtI`Cig4~I=MM>dC34^(qbu0t*}pD(sI4_r#JRBtUm30;~{^k+2Pl1!+&-;Sd1^%X6q%RqKH;TXgNjj2Gx&`+A`Ov{uBW1Sg|l&Om=qn0^cD&Y5a6G1W<2o0-ru2sPF5ErXqgaL522T0#y_jE8+^P{5E~LJ8=|{j_~kUgdq3wBpJ7}fs_Y0K<pFZpO$w}rDnYv+ph@lN|}#|krvnX5irILB)#=c9juA58JUMXI&v$k;Oh?q43XOLu6_79OPCY2luP{MgVw0!J*YbnB3rcAo1+|7YZEJ~v`O<xq4K+JBXdFRB~DG*x(GG0^XqQLqYdc?^A?ECReMJS_y*(*GD7b;FVv9c?jG#+$%EyBA`A>OjQr~sQSx_vJmH>MMtbC}yAPs6I{kNiR+7;vgr2JiSbcViD&rMWc%9Sq$^*LRfT`E^yElYT<n<VGcxw1w^zAx+!YY<i5IRY4!yIum`lcSsq8vYS48O4>VnJe9nA{mIn=f4mTZ`hyfr*WR0G6Iq95)0#yJ#K^*vJUtN}7@hzq&~f#zBtn=pDJl?0ApXcyp3818S+jUq(aB5^7Q%y!7jS<>w^Puz+sfdTf3C><8qEL&9lrynyY-=1=)5$ye)t!dk6G1R|ZD(89n1_s!vVW|h?qgg2R;c3ReKkPynhX!BE}E#Q7XN%-<3RkYeL;fUdbj^oMG)koQWK+5uYp2G|}W&e(?Hl4X#q-yK^PzGfJT;@X1Wsiadp=t4nWsN2>mU(REi(gwRc>h1GpSl>(Q44WIO&z!BT@Y=*NX7+bBV3+I<uu9YAJ8jp)+vOhvl+XbKmcV3bP&b)%BgQr9aUtuTRWD=s9)+H<@uyPtNjg`!YLAE=3<MD>3-xoG0kk-a|;>);1+FE;F8V{w3AKTA>jrps3t>^gH=1t$1n^uslo+=V9q3FX)|h_#<SF}b7=lyjY9muj_AMGzBbn$gG2yaj0XYDsZ=I%AyLYN%4=mL67m*J2)fSxh}Kd8T9q3|njuWLC%)6^KXT$I$dNxWI2cq1!T_g)_mywH66#-$y!|}b=@?nR8d6NK^xToH6HyN(yv5Wep%MUL-&zLhb35{}u2`5ANOr|T^}@cY$_;h*u0RTs#A^ItJ~I@7L0mY+k~Jj97z%$3hzUfMA-6fgkbl(#{QN)nNLZ!hGSVmymcXHMVM_p120P`?D7i(^jRra<cd8Ff13#{;)lAqS%J_WfCg}~4o(zyN^S0z+MOLwuA~M2)co|PF59Q#A*X7BU7mhiatY96Sr$|MDF$FSqWemf!DCC+6T@gQmQ9QRvO*(&k163{@s4JzlGaV9Np-dM^(wVmtH7y^PztG_xHZ2D|Hyr>^oVKMBK~<*0-pIa5DYsD~=3W28^$ph|CjCMY*T7spG1eK4X$ZuoGY4L+nD756j6<&CuY+f0Hwsh6O4~5|gHZ4ru@6}w)!fuy<(N%0lf@LYD%g>7%la!yoF#bdlO+6o^{=`^gV<+JZ-q_Gb-H6l(2=551iFkauyBFkupmYx_gd<4DMO6Wkh@{vXZa6L!FkmFyhi~T>@eKf%OXOGlu3&igo=U&&3}sGkn(zxF*V@+JVzH7bfi;Qb@oUZMjJ`FkTrGm?pd~RUK*za$!duuY|N|p;R^Uyit%L}F}Qag0#O&}OX)I_Gt*IAiJhlr4^G{(z=E2n=A=NB)$IdNX0JUpfzR<^nnoxrmR`IrH^_J0@m`LEk0+HDGP2ilp{oPiH{n5<i-LWk29H&hg3f!g(E<Ih<_`(q49&}{P4@y_dHZ5W;DQ(u!l5e6@O1mX(m?waXBbRYZV6XRluNL%WIBhj8QY;^;XCj88n=mIYkiEZ+<~tV^mo8o{A0X`ypm6pUy<Yojc9o^WGK`r2nhF|3%BZ+z=X4+HZvpi7;i~TB7<7{uaW&L<M<3dGJLb{otARnh*#!fo7I8{H5F<r6gI1`!@8}E%;E|uV*)8?*(MXTMM0!b+fa@0W%Xz<7$R8Ptui8ty26E|;U;tjbt>B0q)O|67Ajetge->25gK3p(32(Pd?Pi+LP1tBnTE#RuyK02$5Kzgz?wy|T`mdCu_42-Q!faF9Ftzeld$%OarHTNiKTnG01WK;&aZO*zcd_y883Fif#;s;V|BLVB&7m0LL|JfrQf(7^kRV{;rG%5V@0A6n8zMbOBs%dnZZ4u0jf3XsNDj;@XMG-8AO#>#;POy1iyl|6ES0Aw=y8G(3{EZ6@WO5f!w!`>+xceWy0C>zUDG$D$^KYj2Mv;y2%y6UGR?`@FjxPrAeX+P&R{ug~!tp6-d7N*>WmnI13Glkx>ekQWq#nW_IQzG2VA|GWzL&l9ZntCO6*s2?gLYq>lkCBNeS48t|~h9Q3$?b>r^k3$lj4W`MB`B6z<tU>t?Q#=rcQiCQ1PupavhlSy$W_<C|dZ+vd%uirED(YQG+Xj)KaFS~)d50>&aQx{l{KZ7gf$I@LlMa34F?L<(&N8L3Ms|d@{5gVKOzz?qnxX12c@)3<?#}};Q`U7wu!^(1lq^6-zVRPjSH3l4lF>6O(28~hvCGi_TbJtKtawIm2wm{db3>+9%@QPCVkn&PxXF!K-OheR)2X+cQmy$>#ZNqSi9^5|R|3X8<z#2lKYPq@w8<o+_Qk`GG{)cHVIJr=CLJD~~eR6}}Z4zGE(<k4Fd+yf{)F<^=!-^FomrV`_%ZZ)?00qxaqeytEZoQ^LA=?-GQHHA?7fibTVz(2OQ123+e=gHh%`#8pdidGkgDUIQHpCyO-KF6YJ+=IN1;_Vw5+f|nM1a$HS;GYve{-!WIB*7)fF+pHmcbb=B>+pJPzNrtnw&~ROc}yEeOX*g7jhsG$&i7~BY-ExstQM^)_F%g6rp<rw`!NEcdr+H$n4CdUvFiECddZO=VJJe%TASvTqeqoq}+aozygy-9GT#$UC$C*jNyfm_3=_d090E7ph~FSN)Ku0hV75^*I3%xwc#LftvBKLL&FtBdL)*gu*k=>WE_^`A|TD4tdI1;jV2fYQkdM3gl{^UCS0;d5^zUacC)d^w(MR&9}$_BMRIy}FT7Wmi3AM$9071jM|)~s=5ugy8%~7RT3q7XK-Rxnx%tH!<yf(vVG@3995@RyKN0Gj50s1!ZSVRtB5Kpp>6_Rw@^qKIzX=Z`gGJ#hKA7=QuN8F4s)>m_uhNK#kioi+q@+e5?c;-XUZ7BRFoR1}D}z;9g|v?$tq|lIIN)FA8c*#a3<)R~dzIXB7Q|i3Oi!j&LHt;83FhKbJL=aOwj8SK{b`Jl-SA{)f%NYa(Ae}M<`Qqlhb<{dtl@*UCuVt*4fAvas+;O!bs@{i{rqmyrugbwm00W@t!7M7Zn95)M8LFJz!_Ymr-ltVhBy=~hTbbBSih9cGr`al_5zcF2V&1St*jP>)Wsd7V2hdnR{LPUXc!F(LqkHp0dJ3xXR6{v&3tD&s2d)k*C!?m!)CMq-(CU;(YTAGHZYs`vCRY>`3|w&)qG%?wF%2XYnyhf7LiIhv||<E4~WZpO&?iCP4Y&&N9W^MPxNOfbtj}2ia~nMMS)02t5(=r|NDEbOfD)5j=5I7O{Yvfnbu-Z5G^dYP*GgAsK%#(Wr69uXN!1tUx5Y%C_0iLIg|>mfL{<<MPEKx^)Qu=?!p^!?;l(S?hD}bLeA$!!$HyM93>y?3s|+pY69C;!Sojfm(I|5^I!lOr(mr*x{J#p8~v$(9EEG?r?fs%#1OYC+E(Q#D1>k~MJVanJ73$4^-AGA4pq^T5CKz*t;kitUFKtKgmk(F-4w@~X}LTQ(F{gk1=w|yhF~#11~c^g*I*_D=uT6)FP<n(pD{2Ixyc<(nNdt4Jz>tRunmo^E`6c3%99Y%bGQ{|kR-74bCT%w*obgRyb}ho30N!pj|0snd~vXB`y5;eehc(CxoE@0mc4>+l_&esr^;hTnnEN2z#ycCq7>*I0rnW<!I*=J0`W#1@EafaA?$!tYe_TZ=UJKq$g}xABEe<lGLtoquvS(%$(ky%HqFg_%Vcp;|Hiw3A5zFKUHMT5SA?o(!|UxTElbtAEU?Wp0!W0U>ip0_WBuTr7@fPIy#moC!Gd@pPG>*8m_z?S4Z2L&m4|fuTO9CMOW*o4pv1(5$eK2VM2G1!7OBu}7=ENzLF&+ol*(MpWf)4cz=0!wO9Y66ikyZggQPR{VM0UjV9YA6OJbW?p3?vC>TVWPO3fj#ryhZMpf!_23u$xIjEJNQ6hVFo&Thyn4EIk<MWTRabg=`=ifOQHCC-qeTj`R{Ya=(+IPrhHOxhUJbByD0X&P(GZmwMSPGy{qi&#$qPkvw-T^7s57;m`!bUxHp9(YL^0AiVP4zjBKw)b5{pE5gj$#*JkH|*0QOCgp|pic~i29eDSxfRa;WIWnFUXfxy)fU#$b<6_~u9YA<o<AukGpgc~WDmQ$RqnMC=@cs*JIH5z)F_8MhEJCFTD&H*;FlZ$9eqU=q8O3ynCLP`)PCe#)d55`BPEragxKT*o>C$JF2EFWC#ehz8C)PLiM233dm5FNwH-WAaaj%ubX|{m@SOqbx@}0cqO!g}(d|Tf6KuN$4Z7Smm3M%KcjcpExvp~5C0wHw0YG1T7XYFQN;x$Q?#Z)DxDB;hEX3|AP$+T$$J~b&$g6$1JHYhIB0qBy;CsFscxllh+XmXH4sBDj-7W(3T?S`s)=U{Br)G%NW4=Ai&oX*^6nCRBl3gGyx~#C2a``6yU59rA&&bk6kzfY6s=~0E?+O%G;&GIWy8}CFl18n6u$3j0067EB>O6c9V1~0!k4n`Rvf4~yF#r!|zoFAqy;iJS@x!E!wc=fd&xjB7tjD8xzbH6xnS`}SX{d-WC@)-lW4vg@0m31r^mBsi>S}0<^lT2mE8@Q<x_)&#j8mMWXqV<_i52Zu<H50?^$3kYsRiP4;(e&oRdQbt)|1mm1H*m?L4iwLbTG7Ig$IRVAJ%*-DxuMoZ09C-1OzpzBC9a#8DOZJFxx0RSbo-)1B%9=1g!?o#4V@y6=HdUxX?3BX5-`eJ;bl;m84eR;o3h3tIr&ecH`yR%(x+gG$A^_hBHLpLm3>!4Xrngs)ZHdux3^bm-DRop|udXM(0*s&OqApnkzXR(5ZLXZ-ziPOc|TVP67dM)Fe_QfjHgLlZFJM-o(s`Up_n|YW~_5R$%6e5Vyv_K;->F8zFP04~Zg7Okc6gzs-PfmJ;EDdRi95ME&*QEH-(E`?DAPL*$+r0hEiJdW?A}SZz4$m+LX4O)^Q@PQK96%^~TFA9CnE?<b%&r<@~(S>3ol1tMS_{h6uowuNyS144!x$ZWj9HB_)@L4noa(PY47=($*4I;TbqOLL1c`!vjXhODjIf}T)$QG+fNi7!2v^q;6(qN(c25iU>-Ig-7e<`JT_lH?q?SPP|z{#80$k^D%EmdMZm*TEm;rk#hQ<{sZ|ydPgmbfcz?1A=m)xl!ye=t-hDN(g4^-zgy%6bwg`)e_^?_{$sM4Lt3_=odg0WmCvgFz!1IS*HM?PmHpaQmMR%!#Pk_q%Jy);p__H;KxJ6S#J-8^?5hXP%1o`c~j8kFN!Mo!5Y+YcBspuJEa(PoMwcv-&oJuAmtO?1wE_%_vLV`(F>4Y9Nr)dyCw+P6h_mTYB^oCi(yqBX3f{SH=}u}TGtj8|M=0b_ICo~a`TuntjP-YjNJGPfX+wfS5M@SJ`SHlTj<*3P%`FmjNJ6{6tCWdxZ&&f{o)hEt!_Av?Uz+|(KlleLG<xhHe<lTVUqr|J&G<LFO?l!`GU3!tA0TOM78BoZ5S=O3N#n%(T!iq62R!QQ?;Qm2&SXFW`mh`khu>^37UJe4WDw~chbbHB)@!P2yIHk&>MoWmp%&=z6AM1==W9L8)C)}ZrB(OZWzWanDj~(tUEXio+7~~w56W^D%J0jHjszT6hVvum?S;yv0~78hy&)-HoM>)He*|rOfUj{zfI!Gdl#FBPLa&X+?)~XY=<XK>NkHaPUysI@P;s+Qt_YM&xWqK!9)77U^qY45v|W<T&4JDJ|<92(cdQ{s|o&WJuu_SB{p<UBw*+5dG+v1X7$+-)iID%0J#w154EXBbhfl9H5A>@M#SgxrqvKYO0$A4iw7-s+i3@jkq}uIkxbzc22$+NZvd|<j+<dsp8=U-8g8r_#rR;03HLCd>Ym)xhek74gQPa$T~x*qFJ21T=j+4)7G`%;GD8ToF;~-{Cih>as@vH?m?NynL1!}o;HwG_Sm8b2?)k5>-j!=O05*Y5dBS4he!7Cbbun*{Jk*tSE#?TyoUf1^wjZAN=OkIrbi)p_(vY-|Z2APa7v{Z>b7K60EG>mt|2Nm^2LY~`YlfFil0r=ZEq(w_{}o2rh%QwJQOK<{Yce?yyBM@g0+n=i^2-9sH1}zI?v>9i>@;|N>I9Ro<Adu`5VW-`$aS@>Q!^VS7TU}Roxmboi+&=Z02fdsF7J`okL*FG7ca$QNyJT-ZDm{qI{qYhLfvJ8Fl=piEVvkEk^k%ZB-r&lhuzL1zx-lAnRPGStj8y5SMH+BgH*Uz-J-TyrKuVNtIz+J+YV(^QP(t^hpeS<w(=OH{-S+9lZG<l{%BAUTE{98yb5K-!12|aC{s6;MZwYav<`cspJFIiXq`s!8K#08Z_dT9T2J><B02bY19f6IgdsY^<Zninne66O4d|7UOtDvuNb$Xit02V?3OCVJgqXqx_7a{^eKhF;%?lEX+$}MhgcL%4dgM4Or9)NcM<%-^Ua=3+!Wzps@u0#QdGIBW9LeO>fCIJx6y3B%i%2iP_aO`l*5E6Z=7!AS4e6s!wVfT16ckv(#vau%4ia#~Bcp>hP+d`OtRtlCy0zKjNawuUs)Jc;)Hq^I@DCkq-6tvjfe^A3f2<c!kuWr*7l3}WrRaEkzN>ArOWnpOllp9^_SJ;^-*rm0W>p&gv_dgoF9#hE7@sO4u2~E?q#Tpj8OX{wo<Xc2o79J6>rrlEn{F+*BFVRQ;Jz;?$L0=Y&Dv@fFj<M!HjTLl-xu<meGh|)dR9E`LN>xgFE{%OM`ftcU^Vh2kM<jv(?w>WF!(mD;(Hf|@c^C9!OSX)j0iK9E>_WV5Utr{BYMrxFWL9QP38D(fa3Yt$WKd#4VI>`?Rn+1$n`gK7d6!%6}7n$->6q!eqn*^!@|H}s4MVyJpYeNG9;uER-UW2-*C-x%11!?@33cnm;AiJ!GtinF-fP|rIS57SJ54I@(M%LNuD(Y)LO%_5`;~>=|guR!#pk~76sq~j4g7nxCWKic-~8lfP{2GET5sQe+TN<CkHNs;TTRrEZ9Zo+c#t^2e=zaC_!|I7i%ULgXxFbMnfV|8A3QGq7i3?3Q`e=Db;;~Ww=vmkvZ{crA258Hzs!Fq1&R{Y_DUHPbwoU_5=iDB8q)%rj$lH8UF-F$#0i$MX&CA3wJBzSmZ6t>1<hT6h*5^(`(tn6OVB`f!0PsWinP+0m|4?(@*oI%6*>neCON>Q2!p`uynW-grg};#>7kYAm%$CFpg*~9`V2jgrM+-ffz+}bgRb3YuNwX9M2Sdq+A{;i4^=|!8XnzZk5zac7~4lhi?!9$1R{_mYI%OBHiiZQ9+K#;iLi16=c&HGth7V<Qf{{(p?(;KCkgnk#rb87L!oDc14f|OjG6ccNlO*LT)fhhus-C6m_NZ8dvJPe7o3?m>)|zbl&r&V>Es{lIs`%Cq|1J_5gQ+cN96uY-jP?rRbBB+=hSS`Yk6%S&l$rru$wTnHMg*Bz~!kt7gI?WTamOVbhF?k;r35yo|;4?KR{w)ZIhpe75k6z(B+mQMDUjZOpf{dnOi@Z#mU48wO&9mSn*j?P(1f6dV~HGNcWztetPU4~}U1BXI3kO9Sy;S7koez|6;G9kO%IWid*Ej3KeW#6WO4k(Roga=*Ty-WY|WL*brME2)^8RCEZ%c%7QBc);8>P4$b_R$cKyHL<nIz1W$c@8Y}^{Ff>87#DR5(-~s(gGMafmiPpN_F%MkE5Dw^T!`7j#}h83K@4NE;mP}f6nI`t{R<DWk+$Jw^Aua%SeA^<23+BqeQn}EPO1Tc_G<Ox!n{w=88o-ewj$T#5V#YAPwdUOKs0daWms?+TNPhZ|6HqbtCQ8XpI&u1jW(SGAbjah&hVBV3<!Q1MT~26&JcCwg%GLVBZ7{kS?0xTRXHRh(sY@kf&fq^SSO!k#ZCY`wNU}y=CGx)^F|Tzby|fdyJ4S?32-y0m_>HmffvyCZoXE}wlUeO^OcjhA=F*aqZ*K2O>3q$eXM%;epi|AyiK|ol=%7exRYLwrmb+vnzeuyYPMoSeDFx>t!(-L`hqESwc>RNBq@XwjTn491Y$Wk8{h$_XEPT@)Rn`uiz>G;%TM+A?29cxEAjGyDLvH};5qG<01!Q6ugzYyU9VYQJct;zwc6bZzr0IT;S>V`ubew@rOaLua)goe&tRbL;TfWV27}<nPte4zvx2PP3zXpC!m<T4q2vESY3oW#!|##D(<!)r#EeK>Ce)7zAY*)-Rz}y79d~iF^>{RJuR{{XD2N@3QC!|6-4F`g_gbJ>^j{phs~CY{iHCe1xvDBy#x}|s;ta39$ZZ`Y$&KjY*>W7KQ8(+3MxZSMbt@YZ=cxF{^Qj;n9}M8rf6s}=>1Ds_G`J=fSMb)_@kZ{^#)9I5OOcDaRB3v}xL>g{Xg4NX!_aEhiF>A*(2uNGmZlIY^bjpgSGXKfw*M?Gn&K}4HADbXLS;p_W7(9Td$u(^i1|4WRuWhXW2W=RGbU^+o|txQAcI~Un7*Mn#b<c*Uk2-PPt);=+$Bo4B^y6cjeKeJl6+?xk3b(Fb{wbWk02uy(oU^a{fL4;d-|;ngusIyKkV?fJs<Ze>?sDSBjb1uiEwphwe!f^YQ*NsGHx56t#skysB*}#(>@yN9Cv)(F|r+NhC#E!)6XU2P9<Rquq5vQLtWAFs$^)>N7^m3!D-{m`glP&b{%+~-c`@kTF(9}Z=N*Rcw~8kytnR_DYKeq7$WA$6Gi6*vCF3m8zII6)=0a95$N!^DvfKWwza)97n|>(K-mwDAhZSWhRg&K7Pg>Ex8k+7;wP5$eJGOd=Pl{5cY4_zM{4|bwS@bjR})o-Jzwx!)?;w+OM*qnFdcfvp&w0U$afOtMRl>TUYXS|up}^(r+P=_{jsNF*XBI+#_@(QAmt+fhk~@zFzr|Dg$TYj!wSF>P<lw(1rkhp;v}fhZ#>+$r<9lo|5*9G*@7pnC2&I+y3NK7(;m&bZ%$Ze_=18d;=o-3WdxLn-58;35EmX<TKK0yax}{rB{W0C7GA{Vp9WG!)<Uu4PQ^l<VC!frjG3JFleh*2dbGG{V8(?(4M*;}jxj;LG@F~=`I6I&;HJV$@48b6?YKBBJ62#t4B=i1&{%Q{lEgf3;x}eLgJjHW#1s6?*^j%HN9FlIRcU$c1=C6@n$67`li!r?XX&XfGNqSUe9inUh`reu`qZeHZm7WPL`^Bj-z0FC)5-iYJv7;q@up}@OriIB7q51)HNE2D5q@g84dsXCszA%6MGOl@8uiU2sG8>>>}?1@V)&TXhQsW-7Uo`u_!q^p@f8zB)GrJs5D*Q8u<EJtwTnwo)?=O=oXmkZg|`o|WR6hqn2y^l^aZ^sB0t2zd8{iPNEMur;hpfodBTBH2=68T|0WwYH{*aMs$P2YBVO;W$AlR}+0AXEg&JhH2x}KokX(A^Jr1;CMv_ij%9Y;yG-)jhz@7^|v0AP+X$2Vjmb?)UZnb%@(mN2%zH@R+RlSJqi9=OTE}c#F|54+Zo<>O#NDi(Xx{^iEop9;BCfu_BEKW-1baqm;<yj!J3p21b0V1+K(Bs0@dENaR9s6$~o5rnI!<Y%OCS<hQ2UDGw2alGk;a(#x^%w3kX!f;4&{9wN?;IrGg&rz+rXumV`RF?7iV*>uv$Y(Q8F&io<_FEsubD2Ids4@$1U?EMdbpp1lNjH~b1MO|8c#Elq(IU}J(~>GP2Z?h%9H%f6*i8nlTm)8m+EL@Fmd5Pvja5<xeD$un&cLfQkT!&Cu6zWrZ1Q@Liun_m^C3|G2kL|;$ULvvYrKd0`JC{_niJJr^p_P)Bi2eG0qzvd3HIhf7mcZUEwmle8o^NTn@ZrUEUj67%D6`B}wt7GTiGA<yF+Wb-tol#QY_6|D}twzSKpNr5A4D6G4K^qX0pqE}yg1?6^zDQIJ52*-`?kYR~^HTrs9zQwR^j=}gzIPiwR%E03WdVmVi1nk*1hB~hZv_;C=hKCW#T1ire;mlD!kJFquwf_A;5H;Y;}F|m_BhlNBX`1~qlNE8@&hvI}SFRs;~&jzTIf@FtRES;;1EW5PiMtjLmmYEX;!LC7iL*7=%ZkOVY>WX6D0kUMSwXCFCr~!K0AyuTle39#UPIxeats*B{>@3_gNi4K<Mx^JaWFeCHM~DRp%w!C`7MF>v<01b^E|i0My^q8fPG}|J^Ee&sXL`FL$4OPx+JdTfK%5cGR>?>sFe0P6Lj)$qUBW8iEV;&r5-J;^k13y=RV8(Y`*4I4W1$Z70MNa*6BC9(4~9As+fBYv0Vs}ijIcDI-A|*i^ra7KIidkZT|`9R^%Q#`!0ck$Zd`SM2!#75#gZe>JMH5ls@y~;o@nFCJcX4Kl(dwAVaSxpvNh1Srz+oyl_b~giZ$H5RraDeY^Az_0tjSjLzr;sfm5*e#3xM2LNKss@->&BWt4%0i49C(DAUtuH?h~hLdP^cCV4WPt%E_rQ4e8@KLZ}kyrXmuIJH>&<@PnW7fDK(XYxs^O^wD1wvR*<$@JUl!vo)b@UvjV=Fj8E-$e3mgk4Q)FJw2-P#j`jYQ_#R=S?#H<?**;80`vmx0#Uwl%9_!ut*mq%pJ#8>AxbWZq2N4Fw>ERL2b-<q_%u=PzYb|h%H7{D$(TFXt5s@>6ZoJ2LT~^p$F~VC!aTP<l1+&!w-Ayf$PV4!?|i#<|MAAs>yKZPh;h+rTMDF2DMvWNNI31q(uLy{^jA@m#)>!127-#`=QHbO6Di8&_ceJkuLT{wBz-HQ!HjJM+{r7pJxlmh~^D532_i`hp^^`0T-$)X$^XKqHYqj@YQyKo)jk_dZ%Pls2%t^91uK>Jc0$YOW#kcYK}Yugy=5-wnrYkc>ut$@h!J=4^a-^@VC3gH$ii+Nnyz|*T4%5k7Vb&U(!yrKq+7#-#M8yr--pEggTaWDM&Eno&<N7s>dj|N6ka0Pm`c$@tn|+7L9B1E=JbrBR=YK-}5?eL<xai-QX61E^^OnYRTQS9n6gY0udGh)Sx9*ykfEuL(+@)`~3emMUgZ8Z!?m>3fv&VOdgTX#3|6@jz4(oFF(5`aF^qHn+F5{KT;OF6~mvqvfK~z1Id0N(vQs6P2+-l>ZG<!8j4T^X0V14zSk;UupcDu!?h>a{CbXVs{}xbo<GYXVaRI0k5<l-T{8DJS(5m#9Q1!S=`?d7C)NNr+Stpi+vb(^7a<~gKIm#9?o@{OZXxMJ?$*Yb(Oiw1)H{3t#M&tQxbjT`kJbY~Tv*%u@2Yk7nSep8NEs(M$|9#Qx4l=wYT)SaF5gNC3dyST0(OI*aFYset6(Z5i6k1(2C(iDjE(zy&5+nJAZsSK{!rP%`Z=0gAZ&&bY*?TlTu|q5?}0jSm?0>39^Z#=71BY;QoV(!PwM#B^bhwU)=-;&6{*m{bhZmIdw2P`|9w>lm6p;4Wz*CW+?2=gyZI}}yoflDQ}2=k=B1Vk3(*Zo>Ygy)(9h8zO<|LGYl|LZNc5G>?PySOhGtFv6;LE@9bYWujQomgga<rN?;K_|+<diQpCVyCDF3dO-q74P_jI<OaV%)bpSg>KcIS?L=5Ch^A{*0=6iJn-y7Jj(4w9RgM9HNc?YCp)RX@9LejPI^_3b)1=BiB?35)}Gf~^dCM<YWawr~i63=kLWMsj&NCC9n_Z0q(V!MacX=&lJ@m=r*;#%m{Xd+v(z<Pru%Pmp4*b2q>*9Z(fPBB=yQu$Su(Lr%}Z%WYs7+MTr=Bx=oTNKWPRDd`B|@fSixa3#S#wgz9aZE{zsp7*z#zpiUVoR18*ihP)f$UT5I5CP`Ej5JG1bARbtg9phFEI{{6D|P1rw9o-sQHT&g(9)^{0AKo`Vjcbty;vg>tVXYNcehvWETWno-}y2@8{0ZYArGh)z(C3Htn4kNlv1YBcC&HH&jr4CB=i^+_y7R`=m0btUTLsQ7dOB#*RWKWL38<Tds~hj-zv57PG7Nw*>s0L<lwr<GBL6XF!p)-cQkW%JhbhdBkGZEY2Ip7JoV|<(e*$=8l0~5kC0K7^Fdy%lUbr8d$WRa5R#DIPCDvR4f*=vv8Y%iDQ&Hn^dTqI9#p@i|Jvdt1x1<;@+Ilnka|J9($CZn*va!ekZVV@<w1eLL@WdEV1LLa)t;l46S{Q&Hb^&2y&qJTBBx}vQgM-K<z#%C7AgC@u`=2|?7hD&o={<V(m2eBOJ97W>2q|`2JDK7S}JgWE7svIIst7^%hA-Ef+8zVDbybGiCa87a3ie9v2FEm?qpAfIdQh<Og;Wth=ak1N&pi`7ERAUWeQO$)1yq__u-Bvde~@Phx<BQHz&w<mzvH84g4WSE?W3d)l`Q5OMCap+^7Z#Tdw<bY<yuSuE1%4%%3RZkIoqzjcK9>$4RrXO-Uu}b<^o+lwf8YT>q@Knr&6mlH-x%py46&xUbzDa4#(ugcldMqw&blah=InP>?aS4kjsLZv55cU~tbUaK4=AZ#`Z*^S||5z6q}Jw=<$!#!4qki<%W7YWK5*pAOGF>{Otij!RBPEqYX(nB!Z_Eli2bDp`Dqm}w%~4u%;u>O8yNJIJxq=vqFOF9v&ffBpobne&xDQA}aTu#*X0vF^pLppXENNatbEkLFmIz!RIwkpv~#GQ@S;dgV`>?)^Q+-lqLAX!jM2@kq7T`C6Q|^?uaKS!)?nn@+2K{oT?kn*Y;Zw1G+rE#Dt&^Us^C?JjRQt}@*5oh?1!P|)e6K*;S>Yq?#%Qg*z`?|#j-h`DL2sN~gJ>G>@%K(u`UVe`={?Q;;#4DHjSwC{A5gPMC2*8cvB2%M}{=bI};L}<*)!13+8eJnly<GxJiq^Y!Iyd|m9bI-Z<y{BPe7olQG-Tk^Z`R}dpxluc-NJJ-P2e4QIN<bPqp%}&PilI18u9zzp`d%LgVV?$}N&IlD)gtLoVBJgy#u8Qv$O1zl&<UF`2&TMfIFr9}8SLfi$;~n39fwe-ROmJYLtz-2!Z>TeLXwb<fnY4Ain&s=+rODU0+H@{>HY7f+|#?#7jaM&L8%j8PcP^qeGm+cUJ7i1AhQen?ucN7RR<Ld47p^YjSVK!d_18T%es*f6pwJo(~(+nfF{?Z5;OqCJ5uqr0!xW6Faj$?9ayPcq>utDqws_i%!ZjjDJz(oDFGWM5I_J1rch>D8MV_XL!QO=8ok$ry0kXFOPF~#DIuW1q{Kz_|7Z8t1C>aq)EXC!00M&`01yxghJ@0oP$*O~5QS8I)IbTAmm<kcqDD*%5si_=5CjSU20(%!00000IOiu)Oi8xBt@0bJjl|MTuEU0hAz#AV&)+ffa`b)Y2%dEIPH&jezU~i0ES^*5)~aeQyxcNlFkF)3PP4{fmERz?6xbSjz6}-dqMUs%8Q66Y+`!G!6O2n%5}TNhtzqYI5;`<O>$z;u4XCzrto)4(VHMKLml8(pUlH_|J8E|LsXuf{B=ou^c7zK)*Y~1e@|~IBOd4BQM-LVee~_4UX5^5c&#zHowdxCERqnZ{df(k0ntq_qduGHdCF2erMIr|AmT;*Kg0#XnDTGgConF)6-wuW=HCrbJ3Qgnq3ooe)hV>PkV;x-i(`fnvZ}Fh))<-WKtMbiVXGTZ2xYE>DN5u~Q$#BakF~qLofjcGqhA2T|dsO%>^z`7}v1fn~U$z>bF5@gSJf}$44(G`te2_(|^2wsp3P1>PT;+EM-P!5EVGjJ?>j`Z4EF5Da;3pi9#bZX}Tac?ThSVhpY|JuZc)-owLRwhTPETX9`;J=I&?^1d2J#_zlL>|8rsq4`dKAtW#o<6{jjZqahKK;Ed)i0gX*c&4)e!0uo=}i#bfzrS<edO34+N$K7-|vZcHE5NNgVA@AR<(f6!J<$Y-C|(tB9f92ds~4RPzs4$U2ILPQE@v`CX|w9TyBH6WSOQA?<nj2m~3SF(lM;=R{;$CyJl}+Y_~lBcO{yYO|YrbgTx8$(9i8JKFP<imWWOxFSRptbsn^0sKy^O!OxiPKhlTt%~v_P{Kc>A^6h0*VvDm(Y^;7Q&vDPBAWGenqxkfjO7I75RRxUlM@Ka0AVG<{o4O<M8P28k`PBM>%z#5ga?uFoThC98PHiqsbq`54VQE$^oG8+Rdy<qbAUw%dxs_qD})KDHM|H?B%bW+c}pK?N;$wG-|u);mpcq27kn8)BxG0nrgBJHC<^8=>n4&NMEgco%>MQ?A%`HXkIo+!T`3ByMQl~l@9VPAOR|${zt`vvpvqOLg;z8n@XH~42j+%P27gF`{jnzoF|IxM#xcJgkRcY4ISMfVNny0Y+#I4P#e}ea|6(i{BDfPnb7DX#ff**q#hG4ntZBl2H<zfcM^En>1+AEy@ocFQsw56Bek6~4cGcg-Y%X;I42!UV+{Js{Cg#fvH68d92owclb8sRRqGIN3LNg0E0uB|#0d?UXkVxbut`6hi>tlvH-mOKjRBc|#I<8i<;0hCV(}yM6h~dF5czD5^ycs?Wxgi%$m8P~t;VO8Q3nh$jy?wD;UV{Ig->H&Sy6Acq8jk9Npo$%jn`7|^lnBMS>2XI;skcpF{M$f<EXl(sDg=2rpO=azz}+03pLHgJr;Cb(DqG7LU&`rGEaEw(Td(rVa2bzjPFoKuSD)ZIbQ9&RKH-<PpP+J81u|DXT~$x^NtK{0OG;&*h(8TTl3Zm%$&N*JlXNX@FV<jq4K|AeItdoCai@W^;74FfDyR@#xB%dfq5i`XMnufcdz)|-E&m-D=3q+1D)T5;^7H|H3Zzn#$V}EbB|x>Bo@i+`>%X44k3DCB;@#`;mFOSopH)FTL2Xf2H=;vDDyS=J(H`uts%x(|!p;=v#C2bD@Gak0AzX^~X_wO6Dr23r?Lz<cp*8~1v+v-`+@Zk=-vMW*9mVXopiezWtLxvbQGFB8=P;afBZ$rxbI~RKa34Gb$huSEgsrHwm8VJ(n2RB5II|fPz)&@`%Rc$P%5-z>*AF%pi+SMpGpN{SG?X&ELt5`<iAMI$=}cmHkZE@=HZ2X9ap@N;22MX%qFUk?N|fapCiu`jqm`s9PS^Z~xWB{3-3UJX<WawXma1FcwLBKSw!#hm9xDeESJe{XND>YccT5L(st-Ty@0NYmxR(2PX5D>`lKYxV5B>%NlBR4iVsP=`Fct@)WiC6+rACw?tl#?r4D{cHXUM5v_C3hVX|iqNR{^ScMgtntOe9f4Xx!JxR(;@qMzb-s9d_ycc0{UEZXuq{+600}w4#t3&*Lp`X!ABqvqi~4@tJ{^=k@r3*~Xe1vue8bP`t2~-!uY<jW<d{5C=wPxKjX05bkil;J%|Cqri-vLH;vLy)Wpd7k0v!$ip5oyR-c_Sl`Kud6wZnf+U+0G}cqZv?nBUPQViU&?J$AkFltUDGnQH&s9P~_HNk?u)C41ON8k)gOB@!IYu%1sJa07k>S;chEX3^Y2H0Isl}{p9jY}N<+pQ&8LbM81z5767YZD`bU<132iZFUXQ1h^eD7%=yL7}BYC0^99GWVI`sYBzW0(=uCsL-k7Ou#r5By={@Mn@#92Sv9$164+KO7iwTx)!qOcyjJPW*RY$+<R~oTdPo!Vf1}ta3<((SBEmRa|m|4UDm6+4~a27uIEIdT4BF(GJ-6`yQN$RO2y-rGJxq%8`{|p5~W}p3|sx5>aH%g{nr6c2eg?Fr#-QSpKiyhR}>9X6O}L)Ieqhqw0EvOF5J8M9;unyS#BkdkzHyL{*k5QV`M$icH3GDCZ8b@Q113>PzxmaOd1Ig#QX`v%*EOm@T9vqX+b0iuD{1au}beqX?)AMVdk-a1hi5qF_1x8;LR+z?1>7te@?%0D*p(*Ekh;xlPu^N;+{2T!(5*e&l+L;C}Rs&;-uN-l|SPpdq0-Q>*@n)eiP~<{J9GD!(eT@?}cx>*B1i!{vbz(x75ihZD_Xe6H!h)&L0z>@H}qaDBmulfj-b(ho%GIb9EhPT6_=6dZ&~A&R0F0VE|oTd)j&+;)JVOBJ3z*?{Cz2+l4@te^mh;itJxWzLV#KLUI-!W|sHE(Q}FBSNCQa6cr=>%Pv_$Epk=-67lKdK`W=uF;i@3Kp(Sj0o-?$L;#+%tev#Ux^n8wgr_2uTV`4m+3mD4_pQFSKO@7$YcxMh&a?>aTt=svMeFMroB2i2T4+O)LL>PA{I;|5BB=L(Z!uuI)ZlMpk@Evkf@JvolGa*La)R+LyQVGj*&^5x_7sS`-?7P4GpmVqYb5dx^7|HdP$=uI7&3#grkj8x<RirCKFvjFp1hOp(xK>8}R{uPgSf?pk;sPglJIkD-DFvVWN##L>E)%Ck4W;3uonB_yWm^&JRjq3R@t;`#b{?ln?5(2&?Lkfl#SQZG{`-U`aCE)*qkEd(5OF@yYpxNiJ@J(uF+i<m23oi5RGsPidD<q|m8v)80QXpY%F|0b!tF0jB}EY2~H^d{PY_ErY|U@<2lc)TML$)u158wviQAlGKkQVd<#(7?nycdP8CUX2jjv;kXYe35MOS8OB3h;5lJq!OcdOj)Ts~`54@Df&*&7P2J`l3&20{^{U@3PThI!&K{_riEjlSPs2v<0bcTuemr9z#N>#{c$cg;5f_M~LPBmDGI3ph3Df3c7o7G&qyyW{Y+|17fuey>!)2?RNUnLO5f^Z&S0!55(xIdYxbj<R(bd+r3a+e#V4{X4J|+C_5=DZSyg{4;(Q~<*1?WezJT=#^L4DI)X6k1X9oP=BxpGCtp|g{<v$}z8h88kre)*hT);QQo^=a+(=`FqG9}7=77e@|vlD{1Nc8k<J^VPT`?gW_~>l20gg}{26W1%l{icK56N^_p;vF!|w0EpahWfcdg%r!d_<aXY4oKb26`NLAgfp9`RAu4JtJHjAkMqYCuGV*R5#;95}QH<s&PU7uWHW|UtQx9EJ1kV_Z=)|zQ#f_AD3}bmm-=1lS$j^rWxKSPMDmDpvU^rUC)>fztcYr_)#54ba3%p86DJ=v&=bb>JSUD@&Xm`;&eK<6>R@FQ2p9&^ldIr;=z0RCHmmf^Xvr>K}3=i;~_sbN3`j)nusN)Br5DEDYyip?qWR1NF^?PD><3AJ7)owjV4{j8u!<`iL$JaQKkHx%=%RF>WI}UyeWH;pEP2${N3!zvF^4Xax%-FFycZ5y~$>m6r>LfJ<tU33hsp0yn8E_5u$veSUw~B%~zEo7KDvXX+W3oBJQ<uK>o;@^zUzwT*CXWF_z>0;pum>8g9D_>_7J~Z2dxoPKwasM*x<m`A)QoNferJpHddtSFY8<r)ER6SbrFNj{X<O@9gw%3-OvbXTG~sF)mrX1J@`-i?84qQisQ&(I;2547qPZ*Hy@%>8_M@SSn9d@qD5$@jv%`f^q^!6wz{mwCK>`k!53inMu~>dhmj4<bQo`DSTp_4QQ&gRUjaapQ(`<FOVvx$utLj!MW`rDs<@`lO!~F=R`D`_tpox}-R*15`85*VU!;FV%Uprw1LM0gNMmc)+B89Tvl(j0(kq}Imqd2C1*Lx9@s=;D|HFC*;JUK#Uk^}U1^^5P@^S4^-qEBaLS_XIHY2X7bX$?deK7m}Ij3I-C0{TARc86RcXyHB(%ykWdqD2Tn3VzDXoxB^eni@P35k{=#4m-{Wy3(m&V`Ui|gI}oBy{L;zS08%uKFsiD+rG^J;khZ1KM~(inPHf)uW2@xs|Kd|WKU)Ez<zDoL4Cx{iiF^I8Y=HG1PKifj4X61QrC7%vhbUgx(6VWxevM;MRf`%WqN0i66c-OeIjIX54jJZ^h_vClF=28J97=-N2eGRgAQDT;N45I6Z&89-LlL2+N@oXh=wf6Y>m<B??dg%fi6lWEgR;D`BCCvYr*FAGP7tp4A-=kgxCyQn(}g{S)_x=itUokb#oYc<i{wgy(p_5iatZ<3K#@qdbe<MxsNSGKx1{BcF^T5?>G?YK{Mi7<m~vC47I3(vxCW*oM5X)rwL+QnSvG?xn^!&O%mp<gS|$jf5WcN^}=avNa!st56(fM3}J9bp>Y5qUw2rQhxqYM{!zp)V6%V=j?~E<Hr(8Ogmj!&w+hZv=vX%TVHRyDibbi#Og6ig+wSIr8Zv8J<Mb0!K?i#ty$*u-e;mn6(w?gsyA74ISvrWZ&)asgLhxmX|IDeJqUWAaC*xNDNt0j`e07v|S?lt-C;hM-pYQ!$!J<Ro#daP?9S8i`ZR->X;cXV9V~jAe);?HzV=WD~5X*tWoHkx1S&tNr=-o2^oA!^i_nmMmau0%Nc9w%PwdnJZa2<e35{|4z{<CevumopUBB*5T-9Vp;seBoi-%igg=$|?l@;p8h2al)OKLy<_TFutBqE;*3{&=<Vdk?N!<va2ex(xWuswRuUNEIM$_=1|q-Afh|`2thp5A8)2<&9{9A_={>mKZ0`OUMCA>sLZ`{ykdW^x_b+mkbmVEW{qeP7%nuc6e@E-C$d9+K&@LfcS)*!e+C@W?HvDN=nO9lz{~%DK7+aYQqGe#AH@{?!VQnBnFOpy&IG7P|Wb$(i+x@O+9${2Z2*_;i4wTuKbjB_F>!@m7q-h!`1W{1W-uZ-L}v4yR7q?`3}<ef$=Fl{1*5=>4Ax_uezww2SZ}XMqg>4ZKqr}0HYjQkkV(_E466Z=ar<udnjmvJF}{kLr#ay92@=AfJ%|B0F?q2r9kBW@nxhQ*mTWlHzAaZL&tDI6P@5<BIkfL{peh=j=zss3zwM>BI5-XLc5O-Lk1%vbwdVFTk$iYx0d{IaFH*$n>dviZmdVniRy7nb~=MBixrasI<-h-)Duu$xUtachoo6|qxMw)P*KnJRxO|~)4vXQUT&Nxx=*y#61f&bdvy~zxrC1m82^ZLUeQr+Ia9w9S8Jdf#07xCQks>gr|_&iAVwqs4YV<(^11P>e)ufI0}mYiFHF~rEGKBOP~Ma5NK^M5EED8X2Z@`SUlm(bw#tmhu&&HWgc@5^BzO6l)RXSuj>@pEtLs0)^e;(sqcU15<RcXP=T?i>s?H3_9Y}I-ZoDxQAutN|;+|zUX4ouDv8G1j()S36L2w1$!FER*%3#7LK$#iHjb!oA3>9O**URmv6VPL8ZxN7FxVZ3zgk=5+^>*Te{@pNrTI^Ek;%}QVO0!+4C?2u73x^a{dmT38y$Y@qX%gWHdphh#sS)X3D@;u4WKD}tRn!N2G=ZACr2n}cAODMwXUODJ58t6R1@qiY0-{hBnW5CU#5rof6#X^#Dicv^vwn@q*!1EFIhK+%az5hF2o1&6M@*tp*N-J=$`oqVtUn%-yE~r{0)^7B&N044Tsz1xJqhvJUGXa9|KeTTm-tMNjp12~a7d6HpHUfgv2!OBG%=s?mk<~mly@oWHi)Wl^5ab5)*7my7hm}Z4qNQiC{KY-hAx$*RcUW_>4~aquqwf%;GtW{q99a~V5~oF`OkXP@GDZf5>!m<IY3_%^5H?y-Pv1v;po*Adxnd?Hgbv`q9+6Aug(EA?Z0@R!HYhoRPYzRkWy<<!u--9E6`(#1ckj8n@I*wv5CN$IX58x;;vY7$5`BGHxN8TtDQ$<mJ>MP8OnQyG2)R_-qUi>6h#i(ebK4mcx;|u$3)=;v_~MshhskL0&wA9wo=7nG1xQt9b!k2Qc>7wi{1$FV(F8)2^@%nQ;LJ(<aKj|30$WQ@+BZ%Ni_0!2v?rZ{VG<u%5m56A0{8XAx8u<mLP08Bj)B7j5@iJVL&iQP{oZPV>%X%$Ur`2>@f9-Ydy=-Vj$KQ&uZquz&!@E2;Xz1Sy(zqu?B9v!^I0RV7zJFnJsxpZ&s1z2u;Pju$Y3@$<H=0?}70`K`N#eLMq^c4nPWL`8qX#w?Fgc<?F<l=c91g9o5^ZjtDOQme}ILyq1|TKUU=(Mtc>xFU<|4F-epTu~@U%Ds2M%lyGxjXLI{G9;yjVxU+{}3ujg*0>&ZFJ8XmXf{ewocK<62(GIh8q5Y|nq*PoM-%zTuB$d9DS?pH}0{E<VvVp)qn7g68W;vO->Q&R4M<@HqQ|1#Pk2eARtM&s9pd=CT`{7c5on@Kp2<&DVIr;QSJ1@^lbp8^Tc*G(DIzrVzD=f&&;2b<zLE%Q#P<t68gu`m?Rofd&mD_fB?Kbsn{$Xgo&2<rmjkMWnfWy1o?Ro5U5E)JuN{d5;v$NXUgfD|hq3ID`c0$i2D`z|gVB#9-%K8B67g-r2A%mtaoUAn@xi|`xH>Mah$p}*msrS#^AQ;9@d}oMuBO^4Iy!W%^kvqrYF^#NTNHsqwk*9y(EL!Ukt6m|?-z$hCiv;1!Qi4E**;sco`mt92AxV@JZdovw9j<NGE$;K+B{c*Bf1sg~)FqZlP8P6+%`i!fG%A^I8?qscRFI7oYZnWP1P4nfqdyH;ESM<ftK|~AYxi6=rY#sZ@-QK6^ctAhp+Xkn1Q$7zAsd*Hf!x7Ku9R96VP}n%4=>~SZ7r83g&$%;IQRxxyS@!^U}eYogqw((LwJYh4CCXAJ867lM4Mk1Ca@x<iGgo54$V?qBTIJgMydemPRpulRCheDYsO&D%(!q@-q7!5ct-YM?$q=GVm%Xa>4aNy8lTf}3_HSFqXZ8~|7HTV1vq1G_dsiY?_VQM@tyv?5`II>s57@xNn_kf0cXB0S8DpG2^Q(Cp-or-*3K@1oB{WT@yBx<^6;99Bj;1f#;T}aLoT-TmYvRD%a!ctDi<>=;CwOTDbdiaQz_B0Pn3iexdQHg;w|;W#%%zT1^jl<nz1(a=lQ>gcmotQGDyDACv{;T6G|42UlM@96AA2tdOlZnZGGo~zOCHV3Yx}HT{m_3jF7W6g68*{W+iThq>=7V?FoRXY9uTt_qUzFk3_HX`+3!MEedrIgEwMGNkkUNdb(Tcvk>Owx=m<zwPbO7i0p`9o$-7{dFN2}5$S$mXiCESh+zkgA>1$9j#v}ezjwaL0IeGDDAUH65b+Fj+#+(chV)q9CfmRQ^1Ic3bbI~edD)1X4r|FrWk3ZK42U|TQZ2ZNB$`<S$l$SGlsO+@r%&RTXXX5B=xr*v4+;ikKagAJSNGR(F3%pNa4opZ7=SAgN-XYddB5JotwTGI!r(s`2fVJYVzc)6;mU6}t5iS?HYzXtXN<O?3Qx~v@L?GgOhQYEO>RlAGfbcyMq-puSg;^j!TGzMs3`wSN-xTnqZZI!3}vVDCxjN*8JIx|us=BOt+=n2=`p|tB|`n$@nOt4*9T!Br&Y{S0_456^0??UOIgRMZkqy^$X?75V&-mP_tWqzJKN<e39A<s?T!foO#TDfl1NyJ8e_Au|F9D5zi2$SCi;W8vOtg3fZKq@jKXoKtN=@EgI2GkWP~yr;6QwMY5~$8V9azccN79lV@^gpaxBV`wa%{=a_qD<2_K}FY_|W?QH}hgdG*3#i(PW!?rggOp?uezui7eye||U5S;m9azzKS4SjWEFSd3g`#X1qPAI)|_q7}KPs<{C&<h>`O<u)R?)>vZXN_7qVuM5Ou3AI}W(0k;u_@Bhe@20XcdeM5{`U}V5a(9bj2#+5T5+<@z%ZQDdA|osW`3x@LVZB)E)s@0MrOk~Gm>mXc;#BvzvhUK*q8sbxs^Fxw<MS-#IJq0g3l^^0Bg6BqU!r`d39#5pdr`MKV1$sbk>+q>NcKTn&o3)8M3J&$Kgz01xW`G`B_)}8V@Y>#!=U4vp*o$Xs`+f#EZtUK<VkJq(Fg`$&d%ly$c36n{{m@M%8!E5(lA();G?q#i<z}irkxtPwPs(DYBWp28pL2fD)8eh<fvnY2CmMOxj>=W0-J&J#6&&XW*Htks=xn2Q9~j@f3n9ob8@y==48*3g^M6ccF@>+)1zVzm!g6-yNUf5QlBFuy7gIBTNAiSAK(wA4+fF}qnp)goGpM}w~rQ;4n}_^9iDzh8E5rV_jbgWa#x<431hnLSIKf^?pC1yIaloU)Jhe+fF`VZL@8(njIBrtYNmUfusWMXkOs>VR+~$(>_j)aGF5$+E~)@a`o;~1HKVVYK!&fN4+_X0^hC{rUt{--7U$JW7wW8D{=Bpv*57bK^EXilOSW4p(xZj!TR{TrF*!-wR|Xi4chvwIvW$TDi`42D3>ZOVN|QHKue%0tbJOtJ{oUTSR}kU8v7j-ryee{!&%@%RhuoTV%Lyrxu~sY0w~_*p{&I5j3w`z)wO5tXuBGOJYBd+-|4%=%k;SmBN*I7|<_M(h<JmeBt5zF3vyiC$O;WF@{hPT`1W#ZNJC9<98|S(no>69*zC*RYe1|ZyXYMFx<U=OD^=2gOon}gaz)s<lkxOwtofXoXid2&TB+%_y#ev6D(N5-Dj^ueO573>evK@wh#Cwwc$~{>Lu%GemFUe?m8XX1+(#yKScV;S_=XuLqPyqIyU#eFjHo01$;@gys0P^f~?0QO}3=aysbC&RsIac6(cgTS)eX{^ZmC*TpshTm~%@qwoJZEd8jOj|sDGyUNi0yspsF<6q)$uB;Ymxa-+gEwz)2iW5H|N)!Mkz()ACxrEV5Eq8B^EaO+hR7JaG=S>q=_M^QkR_Ynn29gr>D>sx|H0MtImpkFAo!VoM!|Ni<gB)NckN?Tw+whaPtfln*4SQZ_+z8lGEJs)oT}SLK@e(u2pmxU(<-4Wc<c9xf8$yEGrS!QejDsD#8!IWVLim1Ii?QhW~xC>HRmV4Z*8732JeuCB$8Ly9h^B)7``k>w)rm+N|(2F6Lsj-`rq{xwE%`JFw&mA3B=3{x=^L0L5xP?S_~WxVQ$666!aZDoL$>R9}xL^Lf7z^+c@j@Shw`%H%azdB^{~Tq3!#^}aHXNn4Db;bvJP2Nrr8I=e|4zDUT3|8pDnOup2u+)B$idn8u2EjIP?Q9=ymHyV?Q!d4q10$&?{WkQL*O2m_T4i_JeH41%#MEHK6!1?#Py!;x#a&Z54o@&C+1lJUZUM^1n{44h02GxLo8domqSflvyv-*}z;-aQgC85;sA5m@h0_PNpT-fpxcEPdken#*UL!Y1vOHi`daA-F;?lg$CDb(N*uT-4mZj6R7RSTN3El-)oDNCJEt%9~(MczWGmhynwZ6<iuQJ=gzU>e%Yn@wj*#y>oB@=)b=3RgpJ&i(ybjb^nvju=AT#P&3i&?Kn#*@fc5H^|D#3ZxJTgEyHcbSSbvP$el5H1Fz#*UZ>U826r#jw0eCK(wjc*Le!f&?as2l@QsW@u(ELgQif&ybEs4Q6j7aI!CL&e(Ufo?B#(pX#R$FH&N<+eOF=vY_5@2#E!%kBHIT#O|YMNlOmF%8t~7PJYv6Xm*<*>fXY7b#K&=vG-3F~xK-L1>Pr57En&dA(8j0z3krLsrrU`D8g|fkCwp2-o62ue<Ce*r=n;n(b9{A%`bx8Ej-+v_V|x8}*b)NrD9r162SGWt$}>N2MtH`{zZnZ0BQmoXr7lLMyq5df+Wk@Vim<xwcAEXEQ3l-1S6Bwn7d2JFW;p-8MNO|%FpFGl0j!Gy5@M#XpK__9RsAcSKKwKhN3LZRltbQ3K}RX0U@t%rkSq}Cu2o%4ZxVCXr~|>>pRpnb@Impo*>PAAgu9aqTSYT@(GvJM$c7{tI{>lB=p|0{B%BL;2m2g<v$M<J&`SB!*T<jJgwDYfK8pK*gUZKD(u%-D554Nk?0}QJZ*er1MNIZOyhhh_)I9rXDpVllp3<%hSBsX{@P(mD$xT4g&o?+re)?1sN!#}(1)2DtFc*b4=QYWl<IBPPPe1LXHcLhCj-JCWKpUETeeoSc<nzIqjcbmWnT)^(3uS?yNFQxSw_|YN<$IGH7%(g+L2Li|%GRdO9h8A8ko-ga^?4}?Dbd8J&D(}B+1#Lvup1v!2aCc?WC@QET{65tXh&<P1X+CNMmV4%L{F8ix%bwHN?A)i!UX#cM1R5b4Q~*?#X`wL4bA=Am+b;dm5}JbIoIkiAUht5Hl-BjAN=H0_4O{mgXgTXvb?LIfG+k#O`Z+?xaOms<mpnL2Xj7*ySmu~=N&FiU4{|JSa^hzi2Qvspd$O3atT6(Q;NaXxhB)?*`bPiRf;|Im-CBB^f5>mlVrh6xAF9c&SQ)}=`d1Ro8TH(3uwNGWsqmn4D%Y0exKw4K@;*#fg(eyIV<;^AZ#TDD5dN;pZpW^lYKD)=tnGw*T6WWZ!<kk#(JGom?vsh4w3Dn8(C4l)}!PE*RsRw7-T`a?gx}yo^{&w)mraS2-RS=^t^dsi4&6q9XFPXX6M<wVMcaxgUL>v6C^;|pv3?7UChk3oKx}O!j;(!V1o6+ZH5<azBt$XeG;n3W6t?Du^L)?(_>y#cl`DF(BET{jS%bw=mh4G!#BpRLr=RzwLrwpv$Mqm3QM72*$Iw%ezpiHUyLe@{al^RL~~MqUK5%s8`nly-_TW^##oy(Iv@N|?-GboPVYUbiZBnRz>t0aC~?i`H>HN9ydV*e*XI4r?hmiG4rWxM%rB#W9EtYHl4J`Nmi8ah)XY5?2CrlYdOoHw_253dssu2*>Y4y!uW(<@4x#yX1`Be@s1D1*ayDDHdI@f9W~h!33?9N7BaW@{*_tjZTQ%g3ZY@Loi-RWd4p$wsye03(xv^Rfl-V^!#64i-I?o*$gah8MMGCUGJJ5J5Zk~rA>ZzpT`m`{Rh4#C!n_xzJ!im_1^gep3VibR{@Iq4k0-~>dx#1B*@9;^&BmuThh~hE+rm*2-Ss&TqD|X^okeN4@AphOm;l-Ht;`70Z&erhm+!+~mOfM%DPLV`Od432^Id!{Wh8VG7!Q+ZPD5(pWM_#G+z9QHzh_+DGHiVXY_0@bR+Qt=(UyT?PlTqc~3T2WKt>$XTJITh@rHQ0nhz{WA5xaf2cMGka1YyXRO~A`giblN%h*!+(I#IgooxpG?fQ=+dP~Ukza<H8kb{c!KNmelMaQ38jHnE6{bX<%C4e{(=zrpj2Q*!ls4nZsJS0td>9*y+nnhQA>*v|QeZ;0<MU=107$@TtFQ1MYuNhuIqQ2j~?K-ZEb;5(Qmxcvg94l^*6FbnjX_az9B`|TB=naunAfq;lnte5~sB$nr=&sIRzM5{T2#BV8T;=1NEoACu$ik+1Sw|4=5dWZok%<`ZZk4%jrmPS0mOOOH{1Prd~-`VAZ3hcjtJ)$!1l(!W&X5I;}WgUa?%b4-p18-3oc2RVfgg?6Bl3^H+;0{tix%+}NOG*POwBy|4F6cXLhd3<^^BFZ(-DTf+qo2@vfgPdbwbkgZ3a5(U5Y57gVt;kwO{8naE@Hkir0Np~3w#KO(oSc^K#PX}Ief@%3!|$sC_Q(I$0(F7X2D$Xr<hZm)^s`tg9Ir2h&9>CX#8_zK<`wex0s#TD=_(<*V^r!ni?;qf+SOAB*0lh(XFCKTeo#C9&B9JN$mFbzQg~iK3|^%T%KPwYSqA#edi9YTcpIXZ#63%(5<(`1e#^J7NJviWl!IpB4s*2qQ)?X;Kmb#O9FaXsER-S8S%Jl)|rI(ha7eHHbR-;TFQ1oPx)~2t6|50?bLBw?WAJY%bdmrM`#sb8A4IXf+M{0E>)mgYh|`kH3Bwb#8<4O!DP54-GeQtJ0Byez%e9AzaibvI#Ts<Z<|wkDhNxvsS4@dxz6DadU)_-%tj`Rh3Tf|Od&w=fIBmdoJxUt!pz*42OU7SNSGfffkwb`QZ<i~s|`M9L~L(LK@{xhdj-MY9Un-|+&W|+8wxNZ8%LQ-c!%RBggLvF9k&mE_AEffgM(`SrY)y!DMCsv2cVpEsS!R&Dr0Y6dv%AF=OM~jb=OQEFmHaKrKhO9S=*$16T#Z=JH0N3E7?=_4o#sHGW113<+lC$HV4@qF@wJ_;<t8sszVpr3eSO>)Ku;nWHIq6K*;vGoTPF*!B6J&Sw)ib9;i$$@3=j6f0<IBWm6M$ZI#K$t=bse?L=bQFZcKr3nDtFAAJVA^x7j7-mCr1-TQ;@_YX*}u-`B_7;1nR64-O<b1=!JIY6x|>F{w4(3A}U$W<4amW_CjfI@hU&i;kBQUKSb9TOr{jpE&Kis?2?e-HGrs4J(8s|}9E1WB;Hree<+g_;P4EA&};$z~?tBh(S-=Bm$2DQdUJQxPhR`I#9L548XD(Za??WIB~~V;UlO63y5ysvrtJ@I%Jo?vr>hdppUeumi_`bQ-}Kb(+zQgX)BdU>jp>paTyKmr1cZbOjGzkCDV(4y(ZCz&Mh74X$5HQY~A_lafx~><#~hs?c&VV^Alg1v^<~Tro+|$;Ge@u!W3`$&PKl+tU<4@wyJv5h)q;tFoy?Wy~p>lOybjW$_T{4Xkc;?$yHsUzh$A!)&=QZWqe@fkVVOE+MN|A2@Vz?y<3(6%w#d)I2R=5IZ4_8!1q&iO*trn+qT0r)hM$sB3`dvSc1Rb*y<hg|QlWNCKDhkZ8SfK1L2<L^eRt6SX*<UgJyN)nyvn@NhdfbM#^dd6oKvp)_oSKfZ?2wJ?Phb1XD#DL+_845_cr^`#HLb*bY?YpM<-NRKw$#*OWGZ&hCgDL;KE>}6f`Y6}8M0NdJhO4JH;QHOSvLHdZbqw9s0;rXd838$G4y{i7VU}^;9{&qGUoiQRAI|iq<X3N-4Z;V0EPODj}wP4-*!bhZb-j}fQ?`neGImZ^BjlO7`@P6YMu%YT-UvLB8q(;3T@JUqHDxa?6;W%_75;)pjS)(bH=KU==HwGZNO)MiAisIWyq(n~R0?`ets1wG6pWS4j!SfH(J?o6NIp4Frzn|nkNi1|vcm}g4_aR8jP@5jp(^frH%`@ME&1Jqk{THAC5s4G~^&-J;5w;z<AdPniN!jsRo`ErMND%5AQ;?A>`!rE^Mv|8HKrxOonN3K)wx!o)^6bTkNc4&ZI%8u6g8M$8`cesq9q#Bjq;6r3?KonuGX`9UhbJa=6yUd@2{ueW2~pSnWw^Xd*c{1F+;m{65Q&nPu8uP<YCjg0KOpw-01+9|q4$SuRc#GXx^#P**p#)U1jdzHvhM`+D)-_*tl)Lxidlb*q*lQ343N+}?(@Rv%djrry)u^eOXZFQL?1cTJgPNvdK${rTyJ&{76KV}I`u2P3%ZHP3n#rCL2szrYU;Yk)nR`*C;#5m^<kRerO!vT1R)#~-~cRl5gC(CQsti!=CwT=uJGuUYS)@S12aYJX{FF+^?3Rr5U3{5V8f$2d`ry;zP<Y@W#QqRh@}(-o6Ce09;Eii0Em()*4euk7%rMdr?85G?0K6@WL2Z<51xDhGVJEUaEE3^;Y1QrmJovY<!ixGfgj;8t~y)4zEssI8@bOuBDC|6)GjC@OZZ_)E>(Glb8&@r+CBxIn&j>dWgjCPUVU*zI<^rtP&URsuaPCBBsRU|YQC~+dD10<(xUd~$4FH`)aF(7Wq8dF{W^~{bE=K|17l~!#5kW2B4rxt0ARmO*Go5~WnmXA1$W{WZLBX^Uk0&cJj67g9n}RQiIWFZunrNVOlSHzT_*HVkcIbKyYteqV`A}Y05v3M9f$d!LIc*rBCx>BvB<v*1XO9ba#BFnmX<RUC##{Q$_Vbkbxvm23Io4P7B0C<+*~=D*y$^2-W`J-#p>kGoa$U2frnmMAUZ<PL=M=9{km!?%EoHK(>i(oXe&%=<_;gr|5O>}#=UiOh2~`o>4?+Ex{cK_gceGgN_Y4OqC6u2)BKA!BIp>lUap4u<pfC6KJ6jc+|AIe%eF=^Iozi;E~dE{t?HELQ&n9Dh3R7ymX@vw9dd}tVA%SVe_6%D!{VlmS({{=s;p?YSL!S2xvx;8a*^?7;!+BIyB>Z}?G6k3qDEX~99_G(c&3e`kqa#K0`y8$Qh;UpfOYcUsi}yIehDeJvN<wMMd)`Ca1Y?pbA_7^np6@z_myIqHB<Kwx>#Z{df;WNh>beS+4>FyZ_V9F7^p025>Z^*hNIvI+@yu%^=<B|@1Z#3(>$Xn(!tIg?1cwm5p<T%HN|Y+L2&26@WF)8&1j~mbB_^1F4bin`VmvFIXVS8gvoRC2f3)JG{%{vJ9<m7;dGQw@{k|M&F>~i={I`8rA&MOms^$M!tlq%YtqIK+sJ2z4xjoApkzUn|1-gKGtC<VY|l<GsA@-ilN>!>%hOks!V&xtT;GaL@(_BIDcr#>lo78BDMsKt)XNIXwj7c|O!HG(z=8(AnnohYjq*|JA;{}ADqKtGCa!7kWd9)n?JV7q4BkniEx*BI--}nAoObn4C(C5>zszH!|K?B?heV5d>h3EX1h|O!OY*8KN_94nvk>D8*e`esR$rkP&W=dqjz6}XgAz}uL0027sk1h6Ha-E;rxRRWnV_H6*d3Khx@Fv7z8Evwav{VWABl~)kbhsz(R{{3*d-1Hc8EN*>Rff?`1a5aZIO*CreM7l^Ld^#ZwbwFX%2`O$SZa7>-}{nZdt{hzb^-9o^oKroJ(bpH%ql3K~P>Mzyn3RukJCNMB8TsR%+4q`)+0sG3yrbZOH8EiFrn@O<3sJGlL~_i&mM~UPBw;>6OV!U{P_142|qww-!`Mt!nn?1I)Y|h#Ve3ZrX><4~Kgxd<wYc^;AElk@cUIJg^#tKvjwcX8P=SnAx<NW?`j&0UDdy>c>dOM{)2?cl_nSMoQO>2e-hBE7^j-uE>89sLmV5{5a-BE^kk_Jk-P0{@0*uR?*u#IR;ud|E^er!gNb{b362S$5OXO*6T48c4<|~h5Jk8J0HgI&;kN}Y%D@sjT!U%B|uZ;Zg2s@7&o_Dmv3MQt;HuhmVn@)^$ocmjl2on;B0(<!=`TNA>9*>C#l?n#nT=j-<%HJX?DBVT}nH^(nU!$Wo6S%D96Vnk1C+vmeYmW2-??aW{fU9AJA%OZ=c)Xo?>6826_veEk|_>wo0`hdQ76qdwJHBJygvFRUJTHcKO%?BYlsQ0>RH81w{;t%f7#+8Ku;xS_<>!x0J*6I0d!vBe^c-sz2`F1AfEGR^I<{p-hAO+d5b_o9eqg-B}G%Slj1p%<<LvHqzl^A+{jk9t5tg!Ob2Sqf3SoKG4RtN#@@-)$_>>SU<xVzUKW(?=puOVs~hl0<(Q+V<Mr>REM^#E+TS4fvrXh{kB|T#}V2*%K6xuwz-8sf1<`&{27FHtvy`^d6Kx<nc|b?d?x$32PtMWu_TWUqtD=H4zbqh^fDSFW#BZ=Dajk7v2`r6Ehz>~bJ)Z<*clWgp-~Z{*l;YyrA&!z{8~WM9E1B3MY%817lG`meU+H>4@MGCUNs9Udt)g?_c}JAu<QvSDWvzh+l!w?`_J|p?H->Lde-7&vh?N;C0;*xTO)9yU_V^J-N(%Jm?KIAuf8glfaE`L$Dyj;r=i3TQ4^v=2&kcnk&??$tcIZUBtxS|sIBqCHAm~3js!yR1PRxs1JIm1NpwpmNo1=W54}Tngusv#(4LypI2;@rg!7rBL!|T4i(6EGcJH6sY@|Ze+K4a()jEXzlEOCiheA4DXD1+gME_$=dfm1;_KrYFVSc45p_d9HvLU&y)vHiHlGzn17WdLM@6Nm8j~Nb8Cvm1Q2r=@WO9L~yfz@8rvVQQFk=)a`x%dDpnI-dJ4$j5^QyeX14r!99&jDM}#sE~v-~07`$v__>y?HF&D*G%?afnoa-E+poK5fA`Q!gFYU^FiZ%`&~i8EviP4+2d^S*jE-0iT3?N}HZ_te6VGhcZi8j{H~`2CNFa`l^F&FdCW)U;)$x9t5a_(NEmTIP)r--S-&?&2|bhmm;qbniE1%<0C5yCK`I_V{jhGSA=;25xNioR&zBp#D@~dHmFuKqB!2+%_jw5GO+!vH6O5MwV#a+Pe{JMxN9&#A`*s$a3jf~^HbB}aR=dnO$L}Y{=|TVvVvm|N>U@=VFs%fBocE5RPPwd2Bd?oa!zq!5u1~p=~R@>jLE<fSV?#zW)9Kpf3cO^bxb|Jp0OR5Tfr5J><BayL_K<=H^!wN(+I>eMG*{oAn=7JOx^Bp)_y$abxR_*6c3bUc<&S=exRa$odYm<wR01t#|K!E1E+{#ed@<-UGMZ}A{$Fjz^o#ZB{?APx?G!A{_KiY9jMCu{oO5AFU_;r#@zQ{;P@<!HKVhOuLQT&!9$TdA2+_x{Uh_fwdBZsR)`aLHV&T##BC@Z;Y9A2_qO#ff~KmuNk9VeG3Wlc<g-CGn(A$D{qwv8`$tq9{COv2vIGz5-^!Leo(QWzoc}v|DQk-DEjZ^_o5ZNfwBUae3(H_8a(g<POi4bcRXN~iL%2|ni>h>*%glQ8M)gBweHnmS0E%rP{}c+qX*mRlEyGK#9k=)cpnDTZ8>2?&<au7@y0M*1$x`+V4w^ccz;ChH@BjVhR%nrH{7B*`NV}k!Wkf?UbAW9c4r~HXFFkuBwQLu*TAzhR=bfsQAymL#yTmpASVSS4h_p3fMS_=-pbAB4aYi8(YF4T;gyVRR1kG^glq=V!UR(xQ1;Uz3MmSXdxxRR%@NIrOy-<8tOXh}N1E*wUZBn<61iVm033W4-3Ijmylb2j0YARmqF_U&svcbk97$&`Fxus+~Kz5edi~j4dPsEs3eL_hc;kPT25>I951RE3+ZzY1u&_#cJOOcH4FbGbj>{%bJ%jw4yY?K&saYtVvg^<-1z|tpMkH|15U1hRmHgdw6i8(iVOn&X~$U<^`V+n~Uw?x#lCSk}Ff$<8nUtA55m+<1C!(dU$9u2^C2Z6}#Up`8rb@X~9TBsx2(mK~Dk_rD0GFFp6z17iF{XI8<a$YkfYGezKSe1z~K*wVmowLHnqUt9N^)1pQEWq3)%|XE6mSUfEfM65gl*G`?OY_dqlu819e{5%;`sK6nNI@~p!6{)~n8mW0z`A!0P_qiCQ@O>}Zwr!uH+vJHo*6r7<~xTj24iluMm}4(R9asn*ZG(5W3@!YhC>!^VOc-Fl8cTod@|Ef`{SX!epIgsrDd=XDQXQ~5`HfrLtNeDp2iX@{n8J+ErN8Z0F;H*qsVWjPcY{#ZS^Mh<z&1Ix(=6qH3a1cM4mg~1MK+%dX`ihMF4Tz9Q^;Ts&)B>R=5en*p~-2R&+(U!9%S<i;Lf%rM-SETJ2jHrl{%|lrr^|dYGnPxur}pWj3KC9f7+H0jdI3Q39s{o&k^noDh;oMbAL8=9qd*4Gl>~z7Z+MEw1cPBp;lj5W4w(?Qll^5u{K^?3Qs-!5I=l!muNO7kL-h_jU?Kx$WVALMZjG>r3y2+aV(Sm);MqXDxD=uu5E(%HAbso;|vh>aE!iO1{Gm=z<MJ`aP(SUvpmDCk_Q|a5OH<sVZ#3P|oTH)|?4@<2<iRyk%J$5X3?8W}_Xd>H*TRBA85v4iNg>^U;mXPYCt+Nyv&eM+{pIeddHR6O*B|_W-F#%T0lgQD9<z@;PF8AmafIjcKO{MfHSh8K;?<nc3o$0ozbE9SJCNKbXu##ah;c=6rOYY=VI3wHBE4%-!7&mkwVtEW4_MaHG-mtfE(;B$W5m%`_Ap9d0=oySm&GGeeU@Goubn$NMR1&kA&Ld?uJVU3~Rq1HI2DvrzZC%bW^-*OI8^GHn@lTF}H6P97MbW@THH@jS}tOf&1;_N+ut)+~=!xMEFMXI3Z$)0a$}l*-0#^r>@X8i8?#GA1{|VQjlD5LJ*7?MO2hM6+&2m`+nhb4|@+t<9a33`{NSQc)PwIf?dL_lMEA8yE<`e><Ja?d4jJ?$;&tcilD-6n<p^3s3oHh#Mc!%KvxxI$HnUBk2*wiInur%;O0R9P>k&=~Do+<d^ah!K>9Mb%cad2dPKDbVDv9KNX+ignRFWPr1sDe!=y{{Q0q6W;azKX|m9dI)L~lDz~En+61jj{NnQfq#1RuPZr9~`1MM5PUR;mn?CeazEKJZX?=fmJvtB-N<GQHo%(n-REBr}9TirR!U%4Xh(N)H#E**+5dWD8PPy3q9QRWie`SB5A+bDh9wt6akFL#dA~(wCKH_j9=N6;(+htlT%aG(1&bw7rutItmg;=mGyzs)*!T=NN$W1uzkxQbGT~{|{AgT4P9(+-{RPAs0ke1BL=<Z)T2aO-594q2jn~6%vg7LFjI8esIaVU|wV5W5e;oQuKz&IL&&2?^ytYu=C!vZj3*+n@bwzUYLsrobxwA->Q%d+h0Z0BX`*>*NTWXJd3vq{-hpl|qnT;+C(rGy|>tM5UWgsJC0(G4MC(HND^ZxzM;$m6Q4q*(~j)9s0*=?Sf9WGFVGg_fTn5U_N5KHAy9QkA2Z3=DRLDy!8h#P@^Oe}vqZUkYRVDN^&g)S>G?>HPBbuR~vMbqPtnR<x!^9XyEe;IHZc@$-9F5gwcfzu4`~F-q%o)fC6q`0f^^Gb``UrF@-r7EHwA;{TkTj=J>0a`n9>2l0dKTtSj%e1v=(=0?p(7ZmftqvV33Tie7wiSbpXS$V&J5yl0H4-;l7cU#HTi*l`cIZ7ACTY2q6jv`U=Pn}z5K@|^fHg=UQ-Tz~9>Z#xY6#Sh@*cBq&xXyjOrNlt{_+FFEvHiQGyE~MSql6Oa@0+wJ?Yj0wN`eQ31ETZEwCtP`P5NX1{eb)V_v0L6bn7s#j8W3=K7A-h|19{*#VS<&qlc2nAED&u5qkyKC6Ls1kMJId#ogZ9yE$~`oVzPBr41N6o%js<<@?WoM0b+}G5;C|6U5+8-)GJ)SdbCn1_rXL$A6aoOboj7gKcFrw44}BeM2>Jzs5|H5ZVN#Bq`|+qaMIuf_&eBlpus8tOg*wQ&W$Sfj`UV%(B~0QVA}~SWzC|dkG&)j#2~&$FHjj4hMWtz<|zHphp@Nw;=%gPmTbW02yXNLw4~<6Gt<OXlLia_&S>x=gF_@^1rU@+VD~~bZ*P!vDs`YR;FWqgjmGMxo`;oJHCGW(`%?XM`(j9p+VB|wkDh+DMo05dFH0+Vd5fl(b@<&@x>*B|DJ?#nVP0$=M$;!jo6bgi8mQ9{U~JLMO~NVn%6`VtF|2cyj3yDzsO&TQH5z%qjjVyg3%h8<p5?evEAK<O^az!iwP%Cd*%Z@BZ;or8_Bk~-B+!P1U;0<qX;B=4X8$fDpT`ttR96jln$2*yQETIB%z0@hs1~jd%hGA;@OcoO}G;-(4}nvF`i4trGv39lLA9|_dRMg$OB|Ufw5^L69J7!o(#*fI!}9=)uzqXWv|z{r#YrNdT5=goq8SK`)mM}K|;Bqy+VVQ$hc=<=v!Wopky=YWXd55=3&fpj1%?T<KY0nO?D2Bj|V=7;{mJbN$BA*WxU-^c9|wp$62B9Lohb;OV&XUj^Liz0--^u^qH6800aqxFaQu1A`eL8(Rer>PqQ2m`vLSo#}bnqh?fP<q2e$whT#xqAdmn710p~$7-$Fp3Z*x`CWfBxa9HH76d2-tZ56O2G_-+KZa_Hqx1mUsMWj*#@*4#%OU+_=Fxr_hY+_2;r!*X`BLA=ltNQ8Zv^s}UZ^Ili$-<?*<1C(a%6Ww!pMgu|0q`q{eQ>Mgkh1g*!ps{l3HVes7nmQ7A_&rd|K(84P2wR$@vN3NX#>He3S}QcdhjJJsuOLBIi{_DISx^xq+y=9;p06WPc}|>L9Kvqhz1?5<Ms2m)anf{1vqzV@jKt4MhJP_X@vm_F|bhCd(;iRfk7M|fr~~`m$zU`10s@1;^o|!Fg~4MFB=Gmh7JC5DABm_r;TuQ0LOD|i}fBREYsa~>saEe8iH%apztM^z>BEVvqe}IRtP|Ts=9yNNu!N;T~?2tBDg-Wu))>w4e-B@%Tw&(XoE9T^`-bW&Igg_d@!w2+_O1|2!(@^x?Gk+-yZxbk6-KbBlprl1#KGY#PU#_%dcP>b#!*~{7S1ZtLsOM!g_hn3EVsr5?#VR0YA~mCSfA|v8WbB;=YT7GxbMz4c2eq;k<*3)1)pY(vVg|!~{fhvb54R{-1z6Olm+?C_5s`2*1ql-xn2#Kq~?<ov9d$(1TARk)ku>gVm?kdxTz)KtQX@H(95AFT1%+Lgx)#KFaX;2R^rwmYi)xvg~Q8V1Q>A4g8hV6>7j*!F*KXs$vWZ+-zbL)_F_-WUy!4rqi>{f%3$Q@UOQhVe44MEii;P@S=aMkGF4O9XDh5Au=Z0au9a#>-ThxXwr0$N`9z4wRowmG2o~~Nt4%B4TuIIOk;w5{qpooQa;!?G=R2Y-SBvr(>LiqEh(R#SF8;WXN(p93xm!riTsmYlCpk-QAfX@Z9i3$HM$Cc(1Y*kxd5wIW+awu+Wf<h$~9q13>{GZzjF0;e?Nosn~=(6%&f;u&X`fvkv~5BEB`eCPH#aOdp~R)O2m1r0JmdR3}bO7MVMLDq|`M)r@3tD`HU?8Fe3ZQ%c01Xr}BIq0=%LOX1y8x&>4rYv<t*gIc}WMy|0*-HmQ+tl_GI_pwX^S`Z0FIzQ=C3;oRgKy%g@<aeGSN#7J<j!~zcsr}&+ugNS!I0jPoBQq=1V0!$jw6aqjt%WdD<_XqHfmH`fuj0muDKRqhUlQptr<ER<RaB5e9#tu=?Arg7Q0)*k948@)<0~NZ?Lt87p!HJ4s#(&s<4%-~dOV!x;2i{MoK^mJ&;@%^~(j+#>m@y?T!}-oZrvdp-T1?z30V@u%X(Zst=P`6}+R2l6&3YRE|52c_c*iTi@cviF(r7^a_L1pb%!Visizp3e0ZO6>LKMjWps_)EDwTep@@K8#KS89ESAYGXv_5QDh_i))%>-t$0}x!a6{~hc5_7gA7ZJNPTQEi7&=rInF+Rzjd4#(fQ4l;vOQ+e*>6*>+I6D$JHh9Qj(F+IVih7LB1KXZ!t7|M;kIc&2W_cNR27sd_rP=BvBwgxh<R}3bak0C=vhWSvTewe}Q@#p=&?6o~TdvsjwzR@RZq)^^7NungoiB+)JeX^i?#Jw$hS;QU-~g#Up+O1;dK|qmBflmUP$o{YgqfUXBApiV?FxJOz&*@N@VcFln(+{SDGi{<hDLu2Ju-JVz%Q|d{~(-4VN(sc_}{2_bVv9R0GOigoBA^nqfytl7yB1Z)A3v>UdAoXOr81bFJA;W0$4w$O}05xKbf{fz^vPY#hJxC;$dQ$TE-1*V^<H&sb+r_0-GD9@h{P@^2~7-^y4$!1J<z5#QjU}Dha>HEs+?BGM+0saaLbEu^<i=H(D}pj7UmvXE*-7#Nn8lvc^zvQe=<%kJ))HG*d)x_&~fc9M;b4!44Gl(N@gcXBy<&<8pJUTv%NJp0b}0J;OS{f&BsD1VOip@e$i7k)TjkSyEB&so_A^#C15J<W9ihIX1&iLJEy;`m26E2fAiU^qMSAq=2`0IQ)GcqL<Z!?-*p=@C9lHe$rq~Q?h-;+>z+`@p7I%b!HDyY%3yB`qHm57|ub0t=*dR7zMU>5aFG;W6@+5{p8QJ;DGNZOM8k&|Etio&P>>};I^4NyQN@LNSe}$@}Nn+*j;Ab2@LulOuc?$vX_rb7)FL-xRP!~bit7LJbq;1%K;TAFrz%82qg^(fI(o@8XrqEf(EF*NAD&feZ#QUK?<Q0dK0ZtQs~Ynn!kSv&+Q8Z$sLR|LCJGOHbXz_=_|sjOb+agFoho=)W}~xmJ~AIvSxR~N^gr4hHE=HZK~geHQG6A!6hi0M`+=RZ6!14^_!%Z37;El!PxPv&SpSSG1cw@iHVpzYuuzmNRaIt^=?U2@G%CbJ*WSl``%f&6av1+UUmq=&aZgJLw$JPq|f@7HlV3Iz#giQ>DPKdv3#ToyIlo=`+V0@gV3`}&+)?Attt>DaLvM8|LGNJh1h%QGtR=|uIVhi+o+%}$u{<K7Ml2a&_cLzK(tWnQ*R4P`!wd5JCu!UDGMMq_Azvy;MTao5W^47w2p#s$Z4iC7GB8EB(J&;XaCJ_-G}V~9+|g&$WRThm+eE+L)?cXc3BY6@UgTZn5B#LV|y1|oKr7+AI9(H$Dn(%M2jHSZCx#lyqjbI@pfVWaYOF~W$H$NFIwu$tHl6fR~yQ(VHQB-egzQAa!em0D<bN{?Zgiv;YA7tK1y{`7pPCfC4r`2d5{46u#HTiQkeIQ<kE`X7Z^((LsT8g^)dZU9E<d4pY%Rt{IY%6J|zIO#Ek3GZSApNKa685CoF|2!nh}xMZ?n(!#6*)c3iP)=Z7xZc6DUm9V;Hh2K#`Dbqfn+?nxGz6a~M#{@{;vpjW3zb6>gIF(Ac*HCMsrsv(1RM`8mNm2sYnf>S<Ms{3>uowS7VKTRb=1bd*N1JPG+Xe`cR$D<D-HB_1TOi!O;Vgv*sI6Y-+BMGKh{iYUr4h>3BxZ$DaWIw1X&hIANE%Mlg>2Eb$X|!96w_K8><f+Yc-R8s(3CJ5W=sYBrV&x`NiGO6$-W2%j)D?1Z1mSP96%irEOgnxa_avemgbRLv2qQRJM9H&?ETdQBJO!(;2U2^uR?GkCuo5a>W4unUUOhow9GyE`04{NJ9%Np_mH3!@diC=BPJuHH)bnd()yaq+>w<(<>1olBhAJZ<ctVo)LfeayjU!9sP$vd>GoX{cGD8iI#7TK+Q6#8P5Dna|^|R!<xMV=p4IjxKJwa@c$#Oxd&LXT369%^D%~N=V$7#yMt!hgGCit&O{wILkacG%4SgO{W>HH$9Zu1M&|L0`DW&K5^Xpb?L@b>|;gB-?pb%|K?68jPn?e)(#U^fm_NcNyrJ3vx=o<0_d9LbAIuu6oR-i8y$`ZTe@htCr~T?<Tv%qeF>^HPxK>Om*#vjhxSHv)s3e5%S6(E*jzuntHuJEvGMmnsPpT@suyp7{SY5Tz(ZBud;U^8jASakioI{%@jgjuG}|eVBV^UnVaNY^IOt8#>;Q8evB%H$stBtgC{oJv;6qOi|tA<?S<4cfy(_`v4=PM3fUd4J~EZ2Ss;FbTISr(#B$h_$L_L7YN*qpF-O`9k`{Pw+DX5ZD$%1CCNpkzrZ=|Hc&Ua>1;2oHQuBA*opN=^x|iQtc_e*;*D{it?*#2LmiY6T)CNI*#gcWlO<z-RhlT)jH?QV{NXL8b}0GmCnU8FzPH_0lrYuyRO8wSf6S0HQ5ozinL1mG*eRvVq`@S_h0-HxR4`SS9|EOGUWB#XyOf4X@`xIk=&YBW*m|yB(EWIw)v2hYPmLdJxfv0;@6O0H@&5k%^5&)Xhrmu^lekeC%lf$}n{O~$Oau4_#btQLRB#wLUk#6$ixSx9JvIiLS~$teuZEE=<dtvS??2A1+6=YIj{(j+lXe49TNkBaa+WmXks)TNc%#4BNm^$pmdrJLg^>1e<|tR?^iC;(3m6yIN%QB}YnhY4edrG-qsjD*4{);GBv*cj!-t9rDgrD`L;PMCq06d+3D{Xmcw)H$V(bYUWYMJc^7(=<|Kau@Kwg@@*Yzht+Qqj%Ix<ROFo-PV^h935YAvx0X#jy0Dh`D&DC)RM-ff$lKK{d6n!$c$gpV>XGT*$M5JmVd3*l6Y)fY6v&YYtwbUo3lfm8$w-++2UUOWnA%K{>><vcyJBb+EfHfemRAPL>)69%-hfA|Kx%SEomoSMRv|AjK#U0XA#7wV78WF7y)o?kDl8N+q&lRY#ihhFCE=0FVz0LB?NR4sob@T05<P~$mBP5gmq5NlZ?{j}1m&W;|pjlFLtnP|c;<uDkv$Ch`fG?Pg8lF%5mX<H`$nmk|wb%t|`!2sMY00NDnlk$IY3IGOP4ahx-Mt&(WX_TBY!iCX8r>JQ1=mOuLVMlJOwV9BpPs60j{)MV(IY5YObY`zWg2+<xW}?Q60l4V&KBbg{CnO+S#g{Au<V$sJ?Qfto=Q74aMc~kKNK{P4V<lCp0TwzRAEM>H#-S@h9+HL7kaefNdbSkKtpX{PhKk-sg|V65U19ck71D`h1*@#$l-R&v`}=h_%PSjFhkCanp_~ZLNF1mglrWY^;CGDi<#WE-L7$2T#oet&Ua9Mxhm8C#y(_1+;65+4ggpF0kAsHZAtpkW;uy?VUO|+hV)!<RBuIf;1Nu~6M<Hyi-(k7tF54$a)cJS_qVOpWMF>xAm5}mXEY8F*D;N*`#|2qYIqjkn{IA~;A2znB$8FdUf>Ms(wa}#QyS}%#B>Ayheb)q(l^FNTcUH><D$EhhhobBdw;BZXQ*IG|3@kYD@v;z=rc!1TfUG&;e%;`+%x1lZ$~P$%$Btqf&VtYPUV~@^el&cN9^@Rb&Z-W}jbjAOSCE>nQ+K-qLMXf8&@ure5M>D|r$nM~erdO~Xf!D|>9tG6;Wm-)x3Bzd65_>Ku;krYwGk|+AMyu`RxlAJSEv+-1@10=4U%QRQ>7u89vcc~Z$7kyE(BRpZ!s4%+9?F|U4(Ti>3#$-`Ki}%WUE~t;o>Pv48ymC6XNi>N<j<W=|ro7i{9;H2(xODAJ|7Vw#P+m+EnZ;!W?j<6szNFSL{IeqGEi^-3oop3o^|70NeFgyN(Dc&f=5<BM9MJCup5WnF#7Ha_B<Eq6~ke`4{o&pPQ!d(QK1b9*1-W5k09wp|zm_K>7=SG7{!!Jme`!xt$p_(h=4A{FO4o&@)_5e9pjokXr4OhXS!=L)MfFO4Hub+y52FOAZ3UtG|UgBQ!R!Q6ZTKJX1xiCrx-VegCl~=5>MEOI&&&1}Cc}*>Lc7Nn^rgaO*`fUtiZh2(s55<ntgXQ9Hord04K4sewKk9KjUAr{_^n0#aVzEbfqZeIRl=Rb%p4mjrB`ECFTt3nnj5912h+%JJnrgM}`=pcgo5dwpaz7o*e)teC^=x&H{V{vEOL6~-ENeql_yvDj8@j05am_*jW^Xmeh^x2~=xBQEcIimvuSR*Pd!P$}hL<ndz$$hKBo58VrY0;nHD+hs}1tU3;w)(s0s27m+LfCZaNOpkReq^m@rJ@U-soz>A<3{8j#jQHK{)7uQ<oG7aJA(ywCl@!(u`=c2XTj(?j1=$b@SjEqEBnSoV1x{rb$mn_H1X!+jfQA1sBHRa~ciA-ZxEv5Mc17Fm;Y3#-pFzP|NUUr97DQ@M15>`e2(YrY=2zD&X@7H1>u2jOZ1tzvtU}Ld&+TK4{K=Pc_*u<Bm6epJy34m-3acd|u!o2ggz7zICZiw6F&=QFbI^a2=a}whJ>!8^Sa#dg<|Sk?FCCjYW7!_AE{OE4sHi2=TJrF69ug63HUL8*iSkzpnhoCAE0IXNN-RQlj=o?~t-;e8;cH>iwyRWNSsm_gspdh{J*rqr9-VHR?>8omn7+wz=Zo%QxKDnTVpEt#>ne$k>4|xiF7zQQuG%(kit0!aV|_SJosmW8tCJcFD&vRsv_ml&WBw@ET&kP_Hqkkj_*k4F+uQ2uL7uCU2p|G-cN$tiSuQWL5{5@w2<g){Culd*cHABR)M0#w8>A)HaabC<r6c;O3^2Fmu+#=EtT|M(rgu9^73{V5_!6n$)<PXssI4GbVM<nTu-ppSeDW0J1E|}KXL1Th{XE-;%0}qrQ){Sm+s|%+Ze-OTDXG;ryZP0>+(s1Sq_4?F{sPD~ugxCJzLNv07G}|t=mc<}s#`3_v8hC;+O3;hI0SxhT{*5cjc33DYvK&e=5Ym>Je=@FuA3PY5J4VT6UJX2yJx;?l_z7JgQ{}I(JH8e%xlJ#^&pW*gg5%B8<B^Z12h`O^*fgP(9z3DR@>VFWn;$QI<%(9xR3fQVi}&#!{{GvZ1@)~w8*1Tu{u>YGS1^8W*2Gwyo9hFd?|xF^8i`yWVH|3PgIcgxSgNW#Bc|q)*h0)RRJ5!N0=3~?8;+PB7=GNa1b@d_nv5d!{b62kYn)o_>7J+WIf0;8a6%u0y>Be2b3{GrWyFW%fS%(jYQRXWDC6?2_&jXah9KID0L1%UrzoDjEjN=CN1dEcg*kLL3Rok@7<W-7HaCRK}HGH=XeR;eo(?$ct_o9u|Y!e1J9a{9tQ^hUhHkE`)a$1OvLlFUIA`oxIs|{XGyt=XGuQ#F4(TK338^CAQ;8cm98$FbYMTn!EqZ-mc>0o({v!;X{8)r!D4FzG9RigKO$lk&jMmI_xqo&pc@$pd+zC`*PKkQ>3(e!vB;y|9VZ1o=H@cq@>(~P>nh_U0^9-~W<3-_qi`XDA5eMx4`ET}CaFLpaYp%An#BF$_3O;w_gP8ONm{wT2StpyLBMyMGWD9`yv7YeAiG(5$LOq#g_r;u9Rhi&_>LQHDmcR<(q?67%Qf*-{tVkQHLRJep#=xXW)!vQs!JJ`Q3raOfHDZ945m=<v{*vo+xt^(NVJ(m)u%+mf&laP#lrCfL&2UZwm)7i&KZ0~E{U!{v&KlHW%`>Mz;DAtw%qH|;BxXt!>7aXpGc<%Mw~jl(MhVK_r9NN$?j<Msk~DITBjh)CGB?*Ec&?C5X@G8G;*^5I?ZRt%)-0THfPq3gjuXiyCQlR9K)agmQXKnUBHS)Bk0`-!Jyj}A0iUls(ymCzFwG;gsg}Uh08ZH1;YBPPUbt2U0l|_a>o%~{Re2yImu?s5P3D=#SLi1Bj0hsKf7rz!31os#4XO{N3|!_I)baGgm|8qhc>?iJ0bH5mh&yLGAHOlG_&(BdH4=YKjK;fby~Jdej}6Z3`vX>Q`Gt~J5o+>LUUyUwE+|%@`PB*0*h2p>G-%Z{->yV%3{ot;Q3l|^MynHrF1s6fQ`X3n{FPha@ByT^B^&0u+l;)1KCtyz&-k`>l(0|%8Nm;4h>#P&p?hF=uuHG7K-L?xkqr^6;$H5)yb9_puXnl!48|1buVM>7>~eDqb<_Thl{>j$^H8Qj;{NV@AHR{$Lo02(KHvRk2k`cl0On|)({jZ?K>X3kdU<+Yk@+*sxf5vz%~`HsJu*|%&@gSEjma2NQKM~jYxgbsE8v{^e;29#HvB#$5MJ}O75DtZ_;<9ey>Fufx~u7Im_8*_bcHcT0#GN)UsTr`!Y{Mg)}LbuJ#J@xW=1@6E5{38eKB;fixjFwTkk=vS?T_XF4@7m(p)kZr-DPgIVl@H0gA*M&Jpwtk2q~9P{@&IUGojC1Ul^Hp9tnKTy|SF`@#AUdOA$&XtIG5kg{|e9)D`xmuE{{rV3!+X8MLdH!aELsilViNoHS`xW?k@sHjw+0U?McIcxxj*13Bcaq+)SX>E*2x|Lo+x2w(cTnj%^VSI{Pcf%`9OGHQ4ZK4~7<5G`pp&SjqS*)0oeYRm-Xnah)mvax=Pw!6KE78$kqt7#Sgty$EI#CmIl^g*l4b!ImDJ!%aI<}*dl*D5VbT-;cdGB!k+6${3qY>SwYn?)hW!u|*m_G_)Kp7*Jecf}2C1u2QapT$PReMqL?oJSC_O$F^fO7eQ39AdGb#jVm$Y*>!Q{lH^3vB)v`sS1s!Be%&uyrrXio*9YQ21z=2uN9Epni3o*Z|pA~Fn61crRefe%EH_lRinfv+hnK!DT8f@Sqj#q@qWat4y!4SN7gZoto`4qvDz8^lzeZ>mMo9QDEm0}uKU3G(5JkS65>AHT0`q#XZ@rvt4hQn)auIOYL3GM;n&x?AgA0ZNXjSn*UV*oz{%SyqWZlH|lC9J353l=a7HOJPF$<KNI)&L^c7^Cy|-Bry|=(kWm$Bwxt{=8)`g%F9MjjYzCzx>eWt-%-?E3ziRyk6Ot7b}*j!wSj(|*jWyczi{puM6v@#BqnrRlWAf3w<Pf})i=aSl4m9QDl6>3_;c`^A*JCk?=ElfM~P&aL6@k}Xi)#2*B$U_gqFwbo~=LqKFOmg{(J~&FN+H@8U;r-?k5r$x{id<`vGtBKXTGqb=4Z66w~M;S+!<b!GG96>{|^58h1{mkE9J5XT$bLnkYW4j{l4HRJ8qj?l*LpgTa~%65pRz4{CeLCJ_YxFaQ@i5MUu8*bVwK<%16<ko6|%?6-__%MF@$i(ti<EWR9cghc|#q!r1JLZkN$!1$B6Im1?Qak_AS{L)R0=B~2{2|$LDW#L5?93B^*X^nz26j|vA%L|H5@3IUSfRs>ylMFF#9(l7)Q=-_GGgEvR_wn*!I+?^9rk59rMJ$qFpnDKd6y#;rNew&m1&r1nr8pE3K4OD^wd;LeF61C7j$j&T!k<CDq5C~SA>!lAU|jq%SxkS!^2A^{7+yR-BH*4fqA_ZnYRYKh9K`9kVwW<q&YGJW_3bF}Kr+HdK&Ik6<3uGrM9BUN(Kw}NWkj>=nS`i|3ZWKT>w^k)o3OKAs)?3C-R1_*Le?rVg4VDWBu$!Q(X+o`{cN1kUqh)4@_BE79BM`|8g<8RzjMR>YX6-mVX%lc*`lFvCFc;yES|@ic{wZYrJbp5yoxk!?`!e}k$2)rO(|WOnP9nMRTe^m^G_m-kpfk4K6ti6qHKs76$!De+Q|Fqpp#7Hy=SQ)%u?u+cxPIO<b@5Et`dmYRv#{eH9{qS4#h&hzNBBcp>|Wx)h}F8Tl{>&2l0qAo>!-dIM=r*{30pzNY<lp4ffnxRO#e&tVbyft_*tM)?~MsAY-Z)pTNm7G`U+BvdMYmx=5U+V5<BG;j}(JL(RVf;~E}1cEHd<UIvE2ml=FXofO^5z>w5{S!gS2nj7+>B7Bu@cQn8Xft^N$A5e4PW3Jk3hXYG@XbFghd@ar-R6)yA2Xb^wgr^;1mezRqt6xMI=kZbggMrvfgj)iP^G5ocHnUMP#!NUuS%z0bBPg;k^$D?!K&5`gnUlCHJGt8|ODW9eR_D<0tTwjk=n|&hbvQ5DrofHY|IuT{C%>L6p<1U!jAA)%r?9<(3tuR~w!*zZCW&G}aR%!xAy*<6TQ10~K?@bD?8xluhB&b@^c;UB8P3uq6Lx*Yz=GCXbvCX~so1SZBy$88V!!t}RKk%t>Js{=lDz9ihG=Z)_Lfjc{^MSn%gj~<801w6y~rYcI1!&GW59+r4pa1qQU1ASa09Z_axY`mXQ8@oiV1stYBsZ(-li2SMwU8Ij(gVqsO>h_?)8HV-KeMDivSECZW#L<s}K~VUg98W3WQ|nYIhZpiDJXve=U4XKRkH{8)uf}ZEmnEjCM}4hryf%`^nXwTTYdYfvpuUffN>!Q2xU+oNqNhO}1HUnyJCm{f_?!73)wl+|J)DIY9`{R=G@7YI-r+2yCYK7<8sg$j$^29ZVQ2pNLO|$-u1Rmwsav5Dn^Y5X}wao(eadA$bhXA>?>&J>nyVS6E`)a7yx>!?*I!R*xc<^;`czJLP1VW8#FYlv9ntFtG$3WFDx%twH(^+cJ~+ky}kC@(V#xe(9e*u+qCXm5cR$bCxWhVjb=H3d{Yd4s7BshP$aDjwo!>K4x_C?x#xlRRDk%xx~?r)ZzGGh@ddnU&DyP?~&E692XcODM4P3G3PXsfyeq&34z62hpulqZo5SMfdQ9o)LAM<de)}O1HWs7`x!F&+_|x6)OXY)uSX*EQ3NotdVY7@WVhTFWZbfuUp-{RSPv9G-LGJHl)SueEW`4wE7{?)fE=9)%8YW**9wVG&#mi^tL|U8G9Dgdj>bW#2Go09BcK+H6`?FTY$oAXkJ7pzKL03x!Cfa`b*T&~u_hA~c=L#cO`OxwYXiuJ*w2N%+tTP_EBrjg>hrBYURu@N)`0Ob1+gvYh66aY8@H7w&($;bi@_XEg0ZuVg^M`;9u#IiVRa!QORF;Ok>e5aB60(=(Oh~lqQC~%Rj9+jK@dx=v;>Z<<C_UQpnqj(j4>3jFvXnY<1tfjyCm?&y_xVxmHi&-y?v(RheXS;j0$-JMYh{ybp<F{j$+*Ru}meoEXuFJyy?*U5@BqF*kXb?V!xN75l5l%*v*l$5<O5IPEx+ryy;(hL{m18Q^n6O)%vV+9lkR8;WhNo8*4``-Mq%pJrho9XMb`5NV=4%BO({}0E#2fZ|vE5(LKm$iJesim3|6%*v_arFA|<)CUs7ynG3oAIcQ#Q`j{kH^|Fi5f==Th5(0=MRVR04Es<E9iwjEflSywTbFTtA(eb=@r0*LcO~wIy2n;TKss}zr;H_3*>+YESY$3Eqz0bL6kp}VxDMT2plCaW@^W>qRKB;U59Iu>{t@b=OGeINOkmG~Xs|CW43?IvJRy|$+g;b$F|GGDm=;wM?Pv$^v;`2<jH8BjlLm~P>$7(QVD~mAN<>P^YLz4J93EA?SF_PAGef_A1u9ha)x7Iklqp!a{noN-OL&F^%`eB`zw047w;u}_5%=3|u^C5h3dz!4)^|?;g1f4YHrrd`+!<NX4E_vsnq)F-4!~jg{Sf+B#GuGeTBB{~eewYVF>p%g;Hx&Oap7`C?Y=?{0{I27{OQr3`rmYCVr%MxR&epV`G1jUIHx5zdyLlBH>tDWc@q)1<c0OMNM~(_7TOYCsm)3ts9CpZUC!RG2lKxTdf}mx3j!3Wr`pzQx?4F)(Q#hVP8Mtj_=>@=YJyN;N720b^obIba`Bj}Aa3lQx!=0tG(aNL*3`I#Gp`ZL=qm&XG9i$%WtS}Pnr|bh)DxIoWiY_Su(Z||D&UigqbTnpQuGb_~mO)+<a6qdn4M1vCHB%#FSqkAnPDo%mkdX4?vo#)M)$ct(&St?_D9Yrza(dtV<4*T;K6Y9?Cu)%mP~G`{bF7wBMa5e{L%j@}v->yg`Z?jRJLmFv+7PHG_%?V2M2;x(I~Io!!Fu}h&g=@Mg4|wXHK+l|)7Q#cM5Ha#l<4;7dEpKrSds{Y#Fj^j$0!DD)@T){#L}j~(PTi15#Y<@08NQ7Z;~Rn-X}Q&3uelxWwBg7Bb-D3l-}Dnl1(PuIu9hR<8<J(i^)}56aTD@=>J!FT3VYvnuRxws8ZLr;dB~|1EVd$)Cw-Yw0fUgGFoY7+3fT=gR_bzV1dUR@#PDPK-80$)Cz@p$-$(_r=lS>KG1RenIBM9`Y0zXG<hm`IjIP~5D`V2i{Rlrj?k$nJ~31eRS!}!7->_&d9sdGlE?`lNP1)p@6Af$83b&GHDd=+3%GO00=TZLij{<<#b@d!x&cMDhjQS@QVy@uL}+FkEKARDG}CooVbyElumSVJ8R<w0cavxVzXTY=l#bD+t@FQr7P(=?`%1-3V1X?bZm=OPM@4=&{GXNT6HGJik6SClX5P~Pvz?_2q?<?D%aV^xs{aV1CxMf<V#lh&aJ>*^(Iwwav_ak9y>o+_mfMC6*ru-BDIgV&VTxthc4FBA2527QXXdoPpw_y(WvH89rEFil5V)DEnGahBoWJK`=j!tcF-v=H2F)wLh`S%(<lUa;KLjvJ%dXk)R(L(2kVaFA?W`?X_a|iX-2bvLkFDYY(MZR%dt%lR54~pOX*}J-2+!{6XE=18>5baDVkED3+9o5D;e*eSaLdgv=fc)VlT9GDl5Vl3x6IFj2lB!%kddo$554njt+ZUjU_S5qo~1&ZOZLsOO${tf5|bKB2-@!lf;?e~YyX2gT+hrI%1Uq2muT~F_7wXx4BAZt+1W<^nX^};@L^1z<^BU11tyBXq&ZL+R@6ploM;;gPoF<66YfO03CDpy!PebHqY?o;S4wQe-@5n)WEyQ-fY0Yo8Ynx=)+7CgWu^@88MU{>rm5=T$bFLZ<~pCYsl<E<;U!az=AEz|zg7T4)l)jQT$ikD3i_<}P~2Ve<H@c!o&!%J8}HL;;{=tF;t}|ft|bIgN7Jo6+{cga%u<ujWC$a|Eat8bocB&kW*ka=%6KrcX0%>Z46p>sh+E`ryBwbx1OI*m0n8AQg})snM?G2*Ya~V3*yd`v7{5{ywL_5~mSk2{GDKl?P_n~0Xrg$P<XAy!ghay9vi<ppJ^$yrrvPpIzZ317=Zggrj>TpUL+MAb9#=PI0`g{Hl1wK$H)GX&&6X(NT{j^d$e9&`wFre-ILhU-ro$E>bu=pq8B7Qp0p6ENHL_lbHA!-A$H}}xQ%^cLZ#4_CRP;Ve2a=~T8zOy2VbV$WHcFUy1e)Vn9Kn+p8}F*F<&F(fd7Rt|vv%rY4WtCHG5vFs1<ryA6g@T|BD6e|$|7RTtXYN}+YX)QC&#O6p$aM$MaCxF!O!Yet?|#Irj^d#ZbswBjcvv`H!|*10pr_1d0{G<hRhvR&CD^A<>J~}MD(LRvOHwP`cbX>CCRjaLX&)2D{L>4WHB=hO71W%qT`{W+)o5axCTTUYrJ7Xs^IGVFjAP+^YPV#TWz248G^6I;T8dEYsm4ANT!AzqS405T@y$#j##M^;<Hh@J-9nX@y(d<D^!{^<(e9sRTXrlH^y-n1U<poJ2rM38yx5zRz-=MM)xTVH2N(U$%(`?zv9`;@xFngj0C}*9z-UmZi!~jtyHRE$BqN1hvJo)T#=-9Xn9o$r}<HckjCdXRbW?BnA!sG;}km*eK;_l@*!2t_k3mC@<r>^F{9}Kz3}%~^BzLmGM>j7e)pA#Q%VARmTsFyUZFO2D=0i`Eh#f$5`imJ_?tEWB`a11LBi+|ACV8=Pnr?k*Sp@)=HNpCQnk<^jToaU1q5bf3!4Y!A3=c(xzgWgr-&0}5i2!#XKjZ!`fM>I2uCVcX=RhJHOtlsr-XnYb5py}B+jwtI0z$Y*ZdayB)IQfOHD0|#}&SH6_{w^R=3a}*&kGlT14oX(Re$!ViIwj;TeBsLuHD9yD`^@7m`4?ic=}3`KwDH!o9!zW3aC~^`&TfRTARKLs&GEy$owrEVU-m7OM5cM3|-#|E<7+IK{<<?5)AS8k%<<@f;zm!aT~)A|fi|l}?tCre85)rgh}2vx{#`V7mPS3IOb;EX&q9rmL6!a7qZJkV+iPgz9|wkgFRRJ8|(l5u2R)6~qKMHGzeKo~u1Flr)E7EAxQRxWzg_WfC}TmS!?>k@%G#*UdA;2IP3~^6|ZelyICVcv~O@wz?UAn6662yT)@e7>gyI0&Y_5oeaxeLl*y%?K*J&QNt3DkQ5`ox>rEu^_6+i6&0;wrgPlDJX2G8rIHen4)I^g-nhtB36qAzh@-&(SkVRUSXtv+c8+ftAR$)Atp;`D2LRxQ95Mm91c3uc^hMtKb6X{MduF#^aQP6xbG!Ug3%|PH-oOp>Bw!w?6<kxlV?zirGW-y~_fY<}DQD?6X@-yF&O1ky-;IV{<$1JXqHn@$7!jVxdv7&0;GB7$c9#RmHROA7ss+$IBxwV}D`l+G_TyB@B}*zK*790G6tH-c!|JA#ksaP|O41VI{Do2wh-{S<H!#~~yq5Cn6-tEqB|r3?<~cmhL&qc`n+(kG+K5u?7$HWmJ@z3>_VUQRGUBkfRiLRD{T{+9;5~Q6JK7Ogs6vMw!kk!V>?CBM`PdR%*?Wy1U^3L!c4~^IC{?!^W?Z-ea&c=~n1tkMHI&`i=LN%bE(j<fd@5@lbDReOCvzkNz+FXoEHSc)CwL$N<Qa$daOm>RjQlU@Yap=uyBIB|ruq}uT`a9w1N)|q5l$f?!8C&ea;S~7W99?vEVOP_>z%SN<&WTRUvuNiKK`hvGmHg@0m<KI!|V|uEskj3&yvFB%;v;iiF!U5cBeI><bq2=tHu}ia)RpUX4t%Ie&{XLp;f#VrPWV&AAOdZkQI7HnI2*|&?_)#=VJCp;{?^R;7*?}Xpo^EB2>~QezQR3GdiT(i$Ykl6HUxb4S-fI$sspmD^NU5l^;RX@d^l5Pg}`g_{Y<9Jg>8Rf&|bf>1bi286e#nH2`rN`5W1;pQm5v!#Y;Xn~w`}VQDuNz7S5H0d)yY#gY-Z0aEH{cTRO}tl=Tzz^>1Wv5zO`;Rc}gMS(BUcb~-qE`)b27;m)SSI3+Z*c}kgiNpdJIDrwzMn>EtA%V^@?9B<MUE~XWF{8bquoa~|(A8@Udk&o*95KLDU}VCSrAwZBr6Vul(uQ%ESgK@aB@xMc`1t>GytO327IY1;Cr!r_Xy|C_)gdiaa6y7m0AWl=1VoSEaw#&WVhAqlwWBm70?|?ToG2DlLB#?xF*z$Qiax`N@Ha(>5n^LN$wg%&OIoFSB7}761p;E>n0`8fO)dnsqA-(!(<-`uItKKA(p35C`J7G-_TXd=F6y{R%7?g;1HNTTSAy44MG>0!lSG0gKsyD=Do_g`fadll_1(Q?tZ|kg1x*n@F%zebuRP{wH1&y$(PhM3yUw811|8jI;VCo<<XmxaEcX?HPZlyhIts}OppuvHRwRKN=yivb)q%GlD}QUE$YCK%&DAw__^Y=rd!RuTbQdhxxw`~a`A!9Ms|SSPc33NxCg$TQ2zcyZhHV@PqGALFgP?sta#|ybn@zZ}0F^O**kl56(raBC)0BVcKOs@IMjiry1GM}f6MX0Y<uC6Hd&!N1^)bU%N33j6blYcaH$DQmDEVQm#*K~_Y){zBdmPo2!}6p18BTIvle36a?Xn6zs;ZDpI8I+D;kMER&>Lw*-eFA%%+p&D`Eg}F!_$Zw5j0lQ(7D=Q6k99K<U*FxATi8=qkuvkD>_>wMlgs?3JV9DU}oB)(grxg&FlmbecPi9khgLC9Z$;?Ei|;oPY)B$Br&5u9pQM2@0hm7s14D*J$kJzXq$=&VpdFHpkGHZD7C?}_W7cedb6I8DR5L)s8;Z3mG=9rHwgmntHnEmfVx_N6y$%mK`x87Wjv?2-u?{zBxXku_H&6EHbhUqg*%&+k`1(c>r4}O)7q08-j2Rlt$4w*dS;X@kWt%&>(AM4J^{}%ceankBi6E2;73-s0|A<+NF#iYE7oi!PpSYa6Vpv}4-z?WgPh;G(g>$_XKj2Ds&5-!WG<_Qz4<0qO~B%Q2ay4g9s8Sp{@uFT0Hq5WUr^5OwIoQwzX?8M)Vw=Ni{_eX#Fz{r%X)w`AFcFmJZJ1ru~|j_1DBw9&`5ysmiYl32L?M{1RHa~mDIhU@hFF5<2}tZ#W^SHWJTRd1jHuwwJ$6DLQ8}FS_Ymvq;oF#n>2iFIz74z3|bZ#zRnGCiVaW;=R|}mAaQVXKtaCzqE!XYqEIEqL0Pg|4?ZD3-ZX{<p*u)$3i&fxENrZbDFrkr%?KNopu`6=3wOl_jNibDcHPA|gP!|<GOQqfWOg=d65{bP=}Ic7|7g{_AU<FCA-Xs`uOspp5EK&<BSJ+Ax_x@zBYHrKr(FH8JCE1JVr4^-N9;~in4}ZmQ(ucZDiVd3aIJ|KW*YQoe$wYZbyYb%XdFi3fCiB@cP=?<diEhm)w$=?fF)1$dCHW&HMB13eKa>ZO2YYz@MSB63ScJUO(<-}NJz)B=y8#juSEv!PfeMkhg*otUH^X=tp}+p3D<T-l8V;fG!%dk`7v|SRNV)jK%#qd$K|_b8>+Vi%Zn_8Q3gKn%Jq{6Rbs?2Ng)~Ly^Kv{sWPpX(Meq!A_^~h3+P4End+7;XwyD~ev-)o@dgqTk`?jS1<woIiw?7=&aPfkPC%?_Hj!i3JXEv`%7zvcWF_LQn^L<W@Yt&0kYyG-<^h8eVN<_}TpndqpO71dCs7X`i`!a+EQAiAD261bAINw{Gpf;Gah@m8y@l}gH0V8<V0fbs3Z9K2V))ZqjVKz^i;N)8f+;GAB&{;IHcfA<Yho|8lo}PjtH=0=V{XR3k5Uxd_A&Ysz)-bhMdDCSdMVXP5;QaOBdDO1H`MUEiSTaW`|6W<-p7()nSW$;S#n#kEHbtYDiJay1R6w>2bvnAs&a%HWl2J@;w-Uk|6eY8R6!4z8gAHh(S|YxE51XWjis6;g+IXe6Fo1$Z%Bc#n@i6)IAu|fdw=yRvnI*R0FX+VivY~hDfA*Dm*~=JL@FLxeB#zj+mPg$+J=~A2Eu~E5W|Jx-FkzTst3^&zB(9jH+ItxqYPVmtxMUcSWqM>{||>|1`~x2LqW<+O=Dw-Jbh!@{ez$Q0vcfyhElDcr-3&)^l8u_0{lnxbEermBm29JQd2!DWdb)>ESxc5av}}|&l?x~e9#jtV2rKKrW{zoa4@4TvIGwI(=Yg#0T&%MA(8t!s=uwK3lRx?7yYAkoS&q%hZeXmK~mP9CHy$4ASJ+P@-Gzhx3jyXT{j}4H-a4>g@FuMn+y-6W5r>d!E4Q2nu0;8a+`l>!rr;HH?p9qs7E*+w)7Vlsj8GvHb6vkQ||{5gOhY=29g66<cdq?4_M;n>51!;%iuZ(dG-;Vl$=H|o-TmF;+W6fsOk^|+!+QTqqQZq1~lwFzOp4|xQUg5wbcnYrQ`bsq^M<zX-<xy4hn=KBLOT#`*|qTDN%1cHbuL@kyQ>VabLJQA0MKz`zLX@AwYMcNM1(tPXwAwm9pIj)*u9Z%$`$X*HLyz<{km^HhP>KYXy^Mhn{Yqz+0hxSrQ<t=*QaHdteg8%ZvfJMERI1{d4~GO?+v|I<LWTQ$vHMbE*QV7->&t+}j!lN#~#pG_$=xJ`KKt<1H|D_xS^%RJcWPUH?CqI^NER3$L9?#gF?L8Ozi)hfU!18D6S8sg$lm?HlzEf!M2bInr?2CHxj(k|=fwUY1v@rO!iEQmCig?-4gtcIz5&D9%=r+*~2ob{=bEEPM;O+Q=tQRj)B*S>^;J{!N-2<uu6Z-yvGjvt7@xvnSELVRV`1Lz*|XR_qcCU(LTV4Q^nl#g#phyBJd?!I?-I6B#vE@qBx{HSMyV6Hug^&7hu9j8Oi4D3LpScc~~B$66;7>2+oNMj}T+GY5vakI-HUp+J{Adf}I-Ubvg#iFh!UJx>7xi^9tW^Nxzb^2ptik|5wwQCURPOn-6BJ$}D3s8TVc3l|bd9;}?yacjyuNiHZP1v}19n6<&~QSnKki8sEse@Da`PRQMLF4`)=NZ9NAc^lDPJ^;%z2@#~E0(d`)$~KZ+LJka+4e)1(_<J%>8}v&hxz?u7vR%>LxVzx?pQnkfm+HVugXL@pX%rMFkU)q_U@W?TcpiKc_ntNjA4|2s-_B9rhg<lBrB*zkjRu()%ij{g9l)Jn*5zfyvq{e;duXT4v^1hP^+F38PY5xtxc^Z4dK}JC*ZLS?KPR7L9;%^@8%awFN+c|BTWf`WI~6)kE9H6DFvwvzLm3O!1Mv(Pi$a1RPaqw-r;Lu+VV0AJRS}}VU7%VwRbLl1Lb4T~mAM2`Pc4O<Ju(E@@HxHG^hhQgLGrFK68)fRfS}O|Pwj*kqq`YbiZYW_(L9Ix7EAc`mQf*<8M4zx>zZCwW3&UoH$>-Efy#H1hh|a+f<YDwZW4A*Sbh%{b}Sa#Puoz^2A+wN?qH7vfQX@u7oh|zVP=SnrP9hidHer&0z9mmCR_SDuC8NR-`Sz*uAUf%KI^t^jX<@ijgW5PWA?gEkC1xqGWT>{i|HKB<v5<MV@C8ly2}{Sye);)CoqtLqT=nY*n<J}4d|+?k9^3jv1rrL)QpFxbwu@gcI2f8>51j|-ow8fv=VLC(l87`*23#<cw`S(+|~&2AW1UBqB3={P@?369R)DrQ@9<Yg1a$XTL(0cE)Q4LWhm^Ee{2GZ(dit3+NzORKvXbWO#Rh|<c>8BT@p%G2OU+!x#~tnqrFt5ZAgBTS%~m@cgFTqZ!c?wXmf=ITJnYLy<ntm84Ce~Bwd(nY5ML)XWcRGWCE!w5-LJ$-E%noFAwzV^B%h0&u()Z$Yb|hx9YDw|1{o%le;8wk`fH!;mgQ6T#`bO>o58a1{b%6_fXNMfn}{IVl+vFnMuh-_xjenIrb48>#(JGcX=%eLa0vL;p99(4`eChHYK+=GFCY~WV2liul|Z;QZ00+Xx2x4-w!&7!+ldZ-_PPD5r>=yryHi5jaX?|&{5K*lNEC+GuwXg4R|bp3*r)n?M4LF{fkqIV_AODhz;6>QXY``>*b1}B6UZM&>+H?sKnQAZ%NE%BW2IP<u9F)DR(0zO+Q3t$UXlt5bRlek%$aW2uvZATW^Ir5)zA<1;1yAjBNh16btGvkv_x8yukx)AVgH_QLmqPPv4nfDYQ(dsaun5AK&3XOd&q;(p>uS+PFsN1-SG^n%2PUn(%A_h>++i3;+waC|Ib60!C<a2^_2ua$m70NF}6A(Iq;4(v&9)Qkn!Tk?VWM8wG17(=Y=7&yXh+)Itpdj4h?03dHz0ziiwlEOC~kP{LbK%2y7mwP;x)D3Ikw+8ZZY6KDV!kmTL9HepbdrB?SzSRnMC5p{?#R{M{1vOKQ>2N|OtVgY$U-j`p%-KVd(qcSu?*Wf<PH2-q*j7{NW-wt|SGhdT)tzPfFXT4cfTL-rFQvzoGU<rmft&n-o=GsR01GT$*k&?TRfHn#vc*Fr5Neij<;<~>ixF%FxSi3zMp{rAwOcevkR@fs|JEnxZyR5qZ1Cgg1Q4`e0G6nn~+Rxl|aIGdWF%Uk~*T-*!R8*9_!8lF2WQhZ%ASj1$!u0#EKqFCkra;__eMA{Eio<)CqCf`x2QHcqPh%oi%XJ56V*{fe>9`^fqr|i0RhKkV#HbCam)HDU3_^#5q&GHEc5f(@boS#ZNq7xQu6aGfB>oS1`kxPypsnfT0_-Dej;z3mF)XAnUK*e1lNNjyl%-45MS9*mRN2TfL&`Q))(Fld-zL0(5ZxD|j?Yrz*t{@*s>ieC6r^)x528hxR7Us**yNy>r{~NJVpKgqt{1m>GT_$Rr(6a};*MQHkS(KDWYZk#ODM=WeD6$2bW8zX$QJB!n(F}Qz+v8DAn=Sg6>`u;Z0xdIx_6x47yWSgBK8=J4s8fkp*7JjiCE4egdl?YHGmK*6A2;uFU2Lv(9;3R_Unsk9^c>2R!+mm?v3Nx&v-n10cnzs*6k#ANeqvSqn-e$rZK=p8WCo~nZ>=%eg!#71GU?n(!wcJ$HSb?tHj!3D=hjZLHG&AbCPUWo9HKkF*vEWmsdmDKSK#;Q#kP=tJON)cM*;zRD-%33f=Hf8FDdeh^=3{%%z7VCBPHPM&Chwgei(><Rb_+H=G-Y`Lq%g3u!esLHaTQDNhu&AsKqlItp?vJmI%iJf%{5yDg{RPdEjG(qY9TV$41}X?7v_Eun-aFM1I*<d+PCEbI59D&Wkwc_sr1H7fW9GHAEKVll6q2Z)9@m#rWw3t!EN!DCt}D5;wb`2?C0W}c@5gO4YVXh+UH<572k`<8^jMJRb4Lt1ui*fmz48UBA>;K-_F^b_A}Uj1QOz(dtghRz}l1kUi$gj`*HGX>Jylzv*_eb%p1GNS&^0%I+|g!ld5^pSF{NQgk7vbngv-AZPi!dR&5Mn(7(S>JpEZ0TrLt@klH?umf9A#AN3BvwK-jk-W#{6rAOg0J3HX?>T>Ar1E&;-y<UoA|qia-X4YDF%dz==k!^-H?+zR@asKH^uo(X8qY|57+O{DDOsTY52BTK0Q1YHI9o59~SwA6f_jS52*#m2_R|gp;J9=O`M6(6-{x-ADI!bWR#(S{o;hVZ)`AX5|Ic(Ubzd6%w;e~uV85L=^)Tkxdgzag%I`HYHi?){`L4Pgr7UepHbe8;b*F(25HxLTlk@ut!Y`oW24@vE>A)6$((#nB)Bk!dN?j;5?qsKLj5|0a#ARVsg{E24Hk2tf}23mR%tT2*+^=BNMm|*raTRw!99N`_)K`Xs|gz%+#XABRQ)Jw#&rBF8yLCYEuzCG`{qD<7)VUNf#j8Obbza)ite;f!AYjG{JvrwOnSfN9%D|sixkkiy<Jd|f>L)o5R{u^XW7n0DBNR@e8B(SD!>TgvOKe<VwYlmyyId<CEj>2^FW0<x?Fpy=$gbS!EC#-8%^&)2N$ta%19NURQ}}Gb_Yg6mWl;`dX@?l7PFGVu9<4E%3P_ujsr}eMwID%<!wnUS#2<FG5X=MXAo@|5d_EJ-7L8Bbz?oQrTLj_5Enbug>bR4Xir_e$|V#=d!CW&uM)ZxgJ5o&zPa$1b4v==$2`dgV2Qc04LK^%hk%W3nwY?MUHe&V5G#k!={Q~;*XD5bn)5ESm6SliG%%tjyqBZRswzaGPVmVwKxghB|Cw8BMOdM#^8bi9!wwrs*s=GrWo$6z-rg?$cN1vQ9G^M3Vs1M*$A~E9RNP2xDrAEdbrV2bEl6?)<=!41I!BnRPvpho!Qx30L=Ky8%R(*bM*Zwz8$4N5>nJ_#!?j@v0j*;W>SgAQ_82Ql9H&Q51erZo55C0@Srl~ToTGFhYpt8N4)hF7rl=NHL1IFpS>1Hv*EH)S1xN1*hhr|9X?tbqMl$?EiZarr>RmAyk<_~sdL{cwe3LJ;AUjo3#tJBtu=Syft<Xr_B?Gv!H8jN}a)MayKtzX%T4LKd<92<=z5`?f_j)Q*-0dP7v~(#Fh@bBv#Z(;cf@xP%UU#ryZ~S6w#RNTwONDn(F%*(7Ew5LQDEd$ink_w@%3^Ovsf?K=felf<78L|IZgE+ADw+vIE3Q^g%W0gLVH5TIq=%_PT8g??a%D5!MNjHmN@mg-$~HXfFemjN?C2ZzZ7F`3Cc3vx3jco*oGCL<#gq$keAU61j6|i@s4G;e)fMhcx<ZC`hzyxdYNj)qUKR}d2w)jquzmn$RaE3OmQJqce4<Vx1y`$+2Sh@;;!n!Z!9`goj|iBLJ49Qd423AR^7JUbm%QiqqgXenWTctpqvM9y7&p}ghe?As5LRhOR2$dAVO%NXEv}hxX2&M3{w6|P?J%$-xXR1G6&VLyJ%b3cAj=xG*%|`yx;W&(J$|IEBi3nk9C=XlP>R{Z+=t|{I8eQpwXkL5dZt=J{%ev1C#hFR-L&bB8k`z;imFZ810ZOP?TCVyB%iY1+i-#OcL!D$jN^w$taL6W&xq@S%AW$E1omb?wU5|TibsxDbLWdddJ8`z4<;Q(A<P6TkPMaswb&vlN4(;|;YQHiZC$;>le-sGtAw!<3>ZFQzeq`ccGPA5qU)#qR<|vn-mvKPdl^$i$i{(aYzV~}XAe^$DyOOoSe16yv5a~00e;En{atX<ICwDNYnJBuUcmJVApM7aPGcqz5598q!=eBI1P2B{`Db7rXN3R$1@}aDF)_rL^>5hF#8***%e0vZ@=Dya4=%LJ#oFrqu!#P9hzN$B5VIKYklvfG!Cr!1Cr}<T47ad55(l|y|3QKXm+teset+dlDYX~NRKFw;StF~~YAZut{5n&n*W4L`4^2&XQ^NlYEQdvIeAZqDs4qyw)WC`rQ`;+yLL6vq7nrojCW0BxRh_5G``#fj9cLf?Rz)n9c5oh>?wOTQ0jOraDPTLBx&<Sh8#1_tWt$1Kx&I1sG@+ev*_m@V<YBdI0!LOHE7-7kOk7@6i$4iiA8;SviGk4yZS&;#BodVzWDnLTFBintG865D+ttpEii=<PIv$dzgSQ6*A|kvUKY*f>LXh<P#erC~KZPALzOC3>@~8O_);AY10fuJf$(Hu%Nha&)RZ%`tme?ro<R}UOBU3sk8VpkO@5l+ALXT0vOoH}bE#r)(KWA(=fT+Uha$o}3XA8TH!Dd>g|Gjye#=a|ws1DF1ofZkSqX+EA*k=QKYU3&PSJe^<9R;wEoj@zd8*Botk;}Qgz@I->DOJ0$zD|yPsI^XwQ*WY5|Kf83@6&@ANQ~l3m-Ik2-iWASxA)A03ahp7ddktQi*gOSiwK4cjc>GVAkX+-4m@Hfi|{^L{f*6}kDMT3cX43oZX<V5MGf}9@4|M-1o&<F&@u_Qq+Zm{RWtE&QLz;+$~T9Ze`PqzBTvX`Hfo)+2RQ;E5AWSD2zZnoK47z@yrYYRq&2pl@@%SgjnM>+q}?Zrk<};hTd+m?U2$il^u?w*)Zr--#`we{(JSM$q%Zh&`z$%h;C|Y0;-u%|9AW<eilDBJTV=yP0Hu;WL<_HW5Gxcvl_hpncn;m5#Jv4l7!KY~TsAxsP?#U4z*_uLv(3@Z>ZYtZB(@ab4h`g(ns|$zCwj7B*oPDR7s{m=0fD*)n?17JeK)<v$eww<&6?->iQ#2c?9mi`!q@2QV5Ohty0qHkG&$iZK_F_|kFABwNNJg+UzLCrJ{r0;R|qQh<lN$i5r~dXE7OYyp{quF1nwPXj%di%$f#P87*qx|v)`j_yQgLi&2k4Ez-#zELJam9FzoFwT;(7gMM(kZ%J!E=T|>2HL2R9Xxg;GHbvZ&Lt*THk#AUCaC8!*XDv=*B=Bs^EknhHzPjkzH;ZAnleaM5jwh_j^6FoN9ImBCBEZ*$_A1F_!gY}4_VM*+edzvD%_R&-X{X6B(QL*n`AK_+u@gz)^Gt`Y_HJZ_sF^|t5nFsGlECv%~R2zGog^aqKo!Hvwo}7QpQ7aFbCev{=uD|T%uM7J^%En<3)xt{Q*tAPnoG*T}0XA%<6j!{!vd9^Ti^kP;=r!bUFjhpaB;bgT_6nNzcJ!-zU<)_dTKH64(`qnfy9d_<ZW-YCcLs;cOdkCn8n72YA#&_B-?H~ofRNxahb6nQAdx=IHT47*Bw|X&-u1Y{2Z?B+<E$P+GLRNuMwc0yz|23ENUaTd2mE@24{Hl*0+0y?gDu#)h@Z`1NR`@f1VhF(_uWB7hukz)POf^u48Y2AH$yWfOAF8q_VXua-H4`-Xwa^s<WB%%#a$Mw(^0B`;=I8vDQC9@o02($4Y7bvTh4hvgnUN<AJ(9^C+*BYyC>=PK)yHhPqCnrxco`S8T)n<uc{IS-dng~5~hh-PZo_iTDBHyNM#BOl6vDRFOW!DKzs<r0pb?axs5KP{+{sy@f(^?WQ;XqW9Pe~2{TF(b1Y292@P*fC1hm*nG-~VhsbFIJWlrY=b;xbxF(C5Iknc3|G3PWJfZ9*h=zam9a|<k=_<BkFm-9&-dZ?1Bg)ttw3AImL^MPSpI<}H(;Kud0*MGGTj-Ws;jRapQ>`Vs2lN0rWTasZMNu_pffdhm?f0rPQGP%M-`dD|jRG0gn^b>Bzj|Q!KZc<|>P!HVNqF9>eNK9FgvubF`O!i+(JS_^@1MR9QooHMq)sw~Ok1AEU|VZ2W3?5``*|yf8=AxrhCbgr1{9-wPtHF!?+sH5Ss$lvO7prgeIdzeUK0poeJsxEV||1gmi!Q_v*`NO$7`fEMN+-m8=>d#c!GQ3g5(ay0_~-NE62>mQD3DA%uc><ZN_23Mdg};2$G&r%5n)JNNZWep;UJBG3Bik1A$IKg>VxJ28f7@^w|{Ml6Vc7QTkm7i5;<R<<8`T-{;(}%VedGEE69&$O&N;2!)<=1@nQ-d_>A6vR^t|vqZ**=2sRu=&=m+1i|<JGFpj2SUL6zRy&dVJwIdFLjVPfour-M>x(*CM}t1Y5LjhuT{TBhWbS6j1+E|}rVeRfDc6T?%1LM{B-0Q={|}MJM@X8c=_3xkE1cuyK&lu8;<2GG1~cv6!shu}S4Pt1M>Y18^r~x4KQ|l;44yv1>$-G6$1h(<q3|P`hTrxAg)a)>n=YNxYc+n|1!v?L3q{&(C+FISaJtKwn(d7&Tkf+)UDJ2Jp9Q86fdAG#LMOpy%OaBw<Z=0rR-t!U4a=|EyRDq|!CtUpE(8&d*DFD^zivu<L33+&j`t+>Jh_~kgM7MtPO~C9UH}X96?WswwSyOO<9E6cl@y0}?6;?z1t>-9bRjwuXuQ*fL3A}S+Z5TQU?8E##hzWyiC=IKM7H7FKc#r|?)L?Nk7ZhK&w&BaathHY$Fk*+Fn6sY*^$zawSnAF3UPy&c0rOd<+3g`e*_JAfw&D<MrZq?T>)M*b2Jgr8B=>yu0CtCisGvoNRTKKX%+Da85yh`?c_o=$_v;h<?{qf;b^9(puEUxl<zzMn3iPoChZC*%Nw*S4@@2da85*FzpB1n3xM~zLhdPxvP(5fh6=9BrCBnZvkskPm|kjkuJ0>95Y;@PIf6br;&`Ms6nBc<Z|3vmSe<H)d~%p1d6hIV!9WZgzusS`im^eM>!_PuYx;}4hp_*lC#+)2E!G4#URDo8Ryhhh#Zo6r?Dcmi0qc!KgS&%on-Z4bs>J^S4wra}?|K2p05iv8H-2Q7C2$3I<oU)?FUewwHnY%N!b$_#ow5r*bel9F{dqiG<6WQM->>Fj7{4mq1+8{ifa64w_@KQeD(n)fe~t=>VL2Ic%0Me!Tmk9?o0!lK^ru#;6-0+OsG2YWzZfJUY+nv&7HtUC5rU6?VjSQBLTAI0A(ked>GY9eOjJX4=!W8%#vA;IlsiWV0DsuFyZe5wm1gK6(o_G%9`6}&LCE@$Wgikj((uUEc7n<xnj>r)LnGv_=9XdA^{t@LY=sY?NU}yhjxSccGd2+?EerhADL6&uwbXQdMG=(J(8;KrOWpN5i3}lr$bbhzDYvgxDP+$KIeFg9xzo+YAO+RF>p@|y0Yy=)rs$uabMXC<KV3+z8Wm~M6U(-%uyV>lJfLJKxhL)o!N6td5S{rY($T$E{xlnlNiW(GydDXV>Y3*M6r|<MGMJqJ+<eHCyp@RBZ~sq@ViaubrbYHlC1ua<;+|-a_fuzGZ;>RT?2n)kP?-17!b=))!Mwwz398fKhUJli09s^NAk|?9hN<Tpik<2*piF7M;H4|27Wf{BiVvJgz>Tv3hxrvm6$SCc0ALU#T~0;C7#D_etzIwIjkVFMBMs-gND$Qju3?hxyie|(LS3V6=gu|2=9%V;L_%U&09ENYZsDcahN2&raAD1u`7!1F3RVME;b2l;01wIIBzQf(*U^0?UtNS1q;{-y`!tRVS4(~kOsioPZGA|XxAcJ>C4qA#zU@ZMzx?3BX=A=uiAS0~m-Ts^b!0EzJ0MIR(Hzt8p>ivs_5nry`psjyb=H?5MOXK37qINx8PQC`IeBOmP}go*D|QU1Yys#dK?7R3Z_Z}GD8T2)bj+vS?W}3xi_FaAj_+&CIF7125qJyI0=9PqLD)|QEUJt|e34n+H3VR2ZtW!%Y3$<$MIb`ue3+$0@?@_fFSN&sElwmj4bK{SV|PEFY1SNxSbMJMrjhQaW_}^xIOkxfS<6;_0ru3_50JQwA3r4VFwh^qMR&F;uu6=d_tZ$(p{~ar0uYv0J{cSftcC0Sc(xju1<)5@`#o#On-;a^9H{ZR>3%`n5jzU6&&r(hU8C;kURKsCSAu1s@AMQ=3{`y1<u^oKoT&o4>$zpGwhilzAnE#^5Z<x2ZD9oBL_hx5qJR=q#u<T~3Of!)iipdc#2`p^>%n9fE%|fO1;^Y#(cHX_fd&nSdjFXPEa~Z>suDJzi7LRGPO-RowuQ=Yr@mL)1lUZ66tNNnFPfM;g#uD3u~gf6ho?QLRyA-@JM^D19njRoEgHKvUd~jy8|)r4N=HQ#R#ehp!ZHd`a#Pv(*sRRq#vCkO^3S`ba#ZB{gWY}x!US0PpR6E8AIYJ=GImL`6%I}mRK4lwnQXs+!3ssbD{u<Y2gZfxzK$zU3?fjrJTOZVR~{rK$bwxa^C5dIL}GNK6XoUH7VyX|5Sv$%5oyg9BH^UeCuigShImo3xUzNoiXsB|5Fcqk#Cc-?bleGwN7z{scTsgoivnn+P0n=_EJ8wR)Q?hfZN=$@)02p$$2*daT=@tF-V;OkPw+ull7L1uBaj1|#g>>((SKVRXr}P(acvVBAPkZH%p;ejFNAuNxyf*IP{Xc?zy-PjGM0Z($;=FVf<N<(gdzD1lg+z10=E>ZejlRHT=68e2#WKK*eq{6-}_mbVLd3KTov$F@}MCL0f?Nzw?LzI%C<?KV7Tb3c&rBh6@7>Q>sFOzCfqwmiAB!yDf>CkRgLIZwpK}g`RK~6SY34N8Q@k8=ztYj8UO9hFy$fYY1|fGHu!iNBK?^@)FCP<h#c;UhEAo?YGmfQ3`+Rt`aLMpm|dN^-)d44Tt~e(V(ln7cd{=kBnoHH3{36K9qeBiA6mZ3-if-zG@uIrcyiWkE)4-I@@jf78ylSWwX+t6|E~7sXfol{#@N%|A#Q?2s2<YCS(A8jTAZu%n_954@@UIkL63jyv=FQN!x<-qI;qvCI03bdahU&WCuHF+H)ROKDj+nolM>RX+R)PsVSf#<xxD-_4C^JR89h0J&LDYf*bG*<qrX7k6+GklMX4_Cc5BK__sU32=wHii<#<AmwcLSYiTJIPaH0~V*ZJ){jJAZ#oA$lFtTVs}6#SzOVi9+l_>{)9gOoc8qGvSajCNH?hQZjhQ<TMx{wEB|0gtT{kJ!;o1;^NS`;U2vW(7)NH3SHoq_VIWxGk#+CL8Wws?Z2C2%o~ufLH5@+6WvCk}Ic9C@F#X8@>#3OFeLAehq3<y+VqikNMr;<VSgsK*k}2r^Iq1LcBDZsrCPgdz)s7FR^)#rLDo>@-2Orc14%U_;AZL8T~&DcvlzzOUkrJs9~Xa^j-!2^4#in3QVuh3iJGG7&lC@JXFKBxok=ErovoOgk9ux+Mt=IC#cnkUpMLP-%poQ(I6vPzYcNzb4X{;4-We}b$?87QXy5-;ku{7by-Vwu3)a1p1WcC_R!jW@j*|iw|gT7#oU;{tJOPe%M-(}3A9Iy)DmWvr5O0I0H+}$DqM3e4OmZHHP?xfMNgF^MX)VKA4*~p_xpy8G?<s36igK3BPCRxAXL%nl!R<Lz(iUdVCS@>P%&ta4*lF&vez4(WzB%cthU%!X(@qk7hNNc9Y-R!$w^1BgiSpwpJ<X`uhD)CAs=3AOjtGV1XP84p<4#}Lac>FO$KCNTjl0vH)JQ{r6Wkz`sDHj$&xcbKS4V{Ua)c<-FvfT4xJ0MWF?n0#>`u&i`zAO<$$ri^mJ*te%I4KgQ%z5ngSuqbRu0H7T~f?ykKiE>T1}%(yFrSG{6=#q5&h}pam9A&p5+qj4E22v@A_NH%)oOD;g!Rk>0j8g$jL{ape|<)#0bF>t>`UM0A}!Lnr)aRG1*q2UUV0@J-jSA4#3*<jl`5Jh8se)bO?6d^>79kpM)4O0+Fo6|p!j&p!Gg#+n=+6St_sO9<i^DrPgH3;V`-cinFEsHeq67C~#dd^=fIll0fS;|SuZBydTD=RC6sJZbZ;|G4ay^%(5)TTsKw2{iyD3(JymG!Kf)p4U>E%E~wsp)6RSDu>W@)Ie3y{CFLj&6=LB_5@1#@ClBj(-<qxrZ&BKVtZjWfrJ|)v@}518O%_7eJG4|B^a3sZ8`s!lV7DoP;UJB!Gk}uXQXubyqham45l1<CsTPNK$7Wb#y%z`Nk_sdP`MV&^pVgpfqe|#K8r>09@d(qkU0<sT~BY09H-A+-0riLe(#<@I<52HOy~nV??s?~oo_7NLcPah!>UEqmoFpmbKwKC(L*w3mVL%wdlwU$`YuhVB}?UBroOE0%-NIKW?mjKqUv}o8&l&^`V{zn8R#;27;pfM{;YNaRg5Yzn-+SmPAncljMdmosT47u{qI-HD78j25gb#&*@Sfziw!L^6nrqW7>(4AC0jk8wVH;HHc(EG?FIu!D<2-2I;EwWt*n51bNsz`x(!e-%p0&^rZ?Y(L(_Gp!Hr|{^{XD$@8QVmS!kW}4X7<sv=Rq;ybif1V45RJG|2f*XbmnFAdUP{O!fb*)ttN3VX2sdqsAAsdQfpmzy@p0AzP0XXs&pbEggFT=0Hrvh=B>PxESoA8(<?kDq%fUwPxB_NRhXue2#{GNv>kNu9(iN^oc_To8!2{iWC~3p=X<!Vj%kHX><{WsVNp~h)|ug-5<W+^#{&A>|mD%k$iE09L=gG#)7%2#wfEypP$j0{9}s<ZjtqaQjc9|Ih^k8F~C%JMpo<Op)@Mk=OH;yoDrzedf=)hz55X;NIP}F6;4aqB2>Q+m4iWIj2f0MEo3He+jfhncnjAtHigq9s;zuS8?7$>L1c=xTr~#d{^-A70E^(D2664lfAwGH*X{qHNDfTBAL{3%kcWmgh*~jB%uu;j;Pdv`8~^taA!_%T;<`XpEj9|BRzl&?P3zznbTIWRzha9Xs1dVE(b6NL?cUovJrHP_MCgFP!l-X6Is?+GXlHULuDH)$X#AsWXs2(ySq2nqYGXlgqvvQE<q5Daa|5eqyj*A?$)!QwhQoFkan9bPVt4XE`T=FoGCbnF*zug?;W1>ZCL?L1EOBp57UP7+PxuH%IIgp7JB=Z7vnmA1RuO@o9?MW_PA={t6-?z4`S5*7h}Jtoi%g+F?>oAe{30LZB!#27q+$wpfp7MbHq#J+xe1PQWIvY>#*aECm6IVtGlyie?pbKRDkVdrjdQ-vjl1D6;Fb)qohGq=ky2A5Pv^JYMrc^Z5|sAZgDi0p|A@4bQ{!`lbeZIAzt>)1C$o#RZBSGqTeQq_hYpzY;3cK5=Iv5YL7}OFL2jfzU!ni51~}y=+M%nfh{|KGS3yQbkU?vrE2(jbIFK5_xhwgm9a+>hJg$@ff9oLue%37^ii~&{9+_{D5b+7KXtYp<JnWC}Uv7Q`FMNExijxOcj@vN&KDzI1!fcQF+!WDYWH7opCA$>ICPUzSl_vjna}@vsb&#5x16i<<vDAi>HHoY|I=O%#R$XC&I`b$oNfuFeAMU2=Au8FpXSmtk>`+$2Y@mBHYu-UPiopgi;?_Z6$6sq<9vs}5Umpvs;DSbX7tq#uvC$L5sbI`R*BTzk0HQ<p&MQ&eZ3e`9@p3EwR&Y3E9=2iS391L;bBh`Euy&R5B*karCC*xJgxvIG{?<EO!ocesO#dd?pJSRZkOxXesTBVJ7H^U-5O;HyPz?B&oBm^obeDn`^U_2Jk)Aw-`1qA)FBrC4N|{nhZWEHHItBm$2ml0#0EPgJ0Lv}OKw(Lx(SuJZUAp&u@&qwK`d_c!-M!3=5wR2qwPgXGfX{1}>>R;t*imBYOe3zyFpWem68>$-ag97ix~(K*c}upA<VUWZ#SM8+o1c0wdv)~rCg{wV+4C}!#o6*fk>4&<ra)|5vhWT})0wz6H#Bm}jK&#KSri!>o)c?6v36zV%)R@YG4#*P=w!+;L{d*(sf)%)8<VttJiIz$)3E`85YRx#wJ{k0KE=9~7%%CoB-oYX;(^#<V)E+uIh_uw5{cm<VH9zq5E1aUX*7POz4jcncFuy^LR)l;);^n`?enuo*|NFbp1#D$Fr1s*vt&+_+7_DJ{8$$q3>%(T9YmZ$1+m=~Y)d+{SfECa>VqNu;oz`Dtm?z0@<^pDfwiE8!cZs>$b_VRA_dZes8$O<ZKT>-Ywf)d`f1D9Ux^ApFvBjAh1qJ%C?|A(n8o&m5}XmjWYSd~wQE>dSrTC$1qBEQ7X)SjyV_|W?Bb$y@+zhG0C7O@k$*deWTYK`?uMz`*iQ0(>7YUO^!Ztn8;Xc{N&-R@2ncE|8VEAr)o>d00m1FMT2<90N9oM7c{*>1dX(Aadbaz;ets{Bz6$wX(I0!?`?uWxN!|NC5-;b?FMCszdG==;H?-T1G<$b%A?`>s?xF4<&T{8x>v_RjyNnHn;_R<lRo}M;z&O9-R--Zni<hjVT1QPID6>Ei6c&_8Wx{|slp{fwhOs{N$G1GP!Eyq#xpS7k%9t`h&s(W4dV!5rV7R#G&4o>+zJwbpS!T$`<um8Qr&Y$7G&z%P!Bv@r4|0HP&KM|QkFzRM?NgTE0oU!#LB1aYv#!INGaT{FyDRdW(2~0U>RBIdRRH75V(v4buW&9#*w1)7mxA~#{(fKBsqS<IvP2Uf<KBUVYt-)b`ARi{?Ip9pZ$zbI@B`j6gokK(P=P0Re$BaCFjs?nS>3~Y<sXu__;q!!v3SnTwXkKKi7T7{fFxN)Hy=V7LV$&T{->&|m}*_rpQoa}T9Fn4ePLpt>E@;<>7sgPZj5KyPc)`@7r$+R&-Ysw4$;cZ?FmYtAy;ay<*kU|an(5aGGiFly|M9pa)<<tM-99^Fj$Vc#9~5ua)76pfKibm)imlQiDD~=%2;{h%*(H`gakUAO$|xn>}047w<_N^gL`+nKq_o-9RXvSBEesaIBO%<vFeapaK)sGv?0xdm}iC>KuGM?Nq1Z>0tC1CR{r(kOg@-xR9cnbiH#i+44M|0$4DDb``a0t3=J8H83ah9e33QufFYDgR%F^$(KDJHJ(nQek#q+5I(=NtVtInR9gj`!J!>Y{bEhNM<)}rL3Oj9k-JB@CI8SgwIx?lEAfEt8hTy`0gNVw?ioy%P)8G|4zW8odZ%$yEuqOF}=*qG)E88i?X?3ipM69qzx|EC0f0BL<SP5XDZ7DY0+0hm;Juc5tR1)jS4z*GZ2gD@Md_fBHus0n5@D0?iYH(Jv)IB^)0fRz=nF&&ViP}g#jfa-n&)6#|L?+$PpQi7})v1A}!=H&x3ybFOZ@5Q2lsq>#=#@#l)buqP3t*Eron=S7&IiNubDUPpQGgJ`y<t|AP-#dNSg$Vf5;=ClQK-|+GHx9s8iw`*PFA{TT_Y)0vN~rgaL3HzVGM2QlUty**9pWmQmJs8oM_Gg`G_RBwhwb?!>}&uNB7Ip{zZw!@VnjDoO7?TG)8Plzgr?de!_idkcEg~rt~Ncll@R%Pi{_n(4GfXW^yGQx2JZNIGUEX<{fde-1)MsR2JF2w3zcu;>jX+QnTL;k2CvrV|DYNnL=Uvs?m?D&qj1hQ7QoVU~vmuXrXZy{42tgl4DX<Ty8Ii#&Mt+e@>?cI54IAkjqdYPKCwWXm^5}0aS1$sGvkeu}t9K(Ozi;P<1+4(CB)$Fcf{MWh?BjZQHryZ$4hMdoQQx;E*N^x5t}%zA>H%?bZ<N#9uQK%+!{=?lU0KHA`vC2m*l=gT+m#I-m+*--JM%K|+HEhftWFKV>gRi>AJrRjufz61I?JHRG;*qSosQ4B)BYSTf?|tq577uZihM`u>9bT}*;GZk^}uNCmDZxG{h)-Pcl+Ge3(P@coIxewDY@nl@zvJLk_L(6%7LF=-bB2o+H^F;ZVL8m^o63twf{Tf-0zXn@p5lgYd~Zpb0KZqbEs48HB1KKLyw)8qb?&{TwXBKVx<c~?^5t7q6LF}f4uNrguNe1~-=RaWX>xIBtDeLNW$iaM4y{2xwj1>V$`5QBCw(n1==eI$%8J{67=y}r5S^8_SkmCN`@Bn1xBF0sP`W|Tsiy#mvZ_gT+q5S`!6$y}hhSYizoimWR4+3lbsdlJt@=wx*uiV7KTL2Te;nQz8)I_PhJysq`<|6kq_!<6z|dVZ^u?y`tu??%r}52h!x@Btrm{q%YCephD>J1pk*6Ki|igvEAh7~($aSl1443|XF??`75n(N7PdJ)C{A8r^kQ%}!Hado}shu_m_Ha$xh=HC<Pc<Ey#SWlQipDQ!SYx)nDumvA_?0dk=_5HUQ<3{9dLa7B{JZrkB?d>V}=G2sDy8L-RjE~GSjmim)9gP8Qtz6x3c`unrpM8vy8=ILB`gPaNSo8RS<fZ~KS1@ry$r~%d5JJJ`Q<IcB6%wJ@-9N15r=1FFF&&_GR?S7NKA8ju_l@rhrw>E<Fklhtfy`5U!<Y(QyoSG_a*~Y{ByHuCi*l;z6p<9Z9oG|RUgZ!^%PEh+jAWoQ4qkQVRqt%tzrKZC>wO*YHx#xH;!ceKc&mJ!1=~&zj_mpTI%*v(2qvGtf0op+wGW_6wpX&0bFn(wvipUhh<F5ecafW<|CT-G&%|S;xQmUijv0U#o>FO&#_c$eVXbsFpP(abv*CqhLwDfe*T>pY$^Kq~`u8gLeKMFbRYZ<wC_^+m2K;nC6TwRlmYFZ+;f+k&>as?dfc^#fY9mdS|_m|W^$`Bogubcr~2<&@=F}v;Q1lj2g#vVW-;=>(_O=lz(fcq-d)y=Bbtz&rfQF>oRIy$;1V-vr>4r2!9sUU~6#EOxHmY3Ih;{Caa%<9-{i!=pf#;Ia2q1oZYwC!7vse<Dx3M(w277ixHv#SOKB@;q-W-UN4NZ!zy14wSB#kXUIP0{rMp7)}6daydulkR!c*L+kBX=gHKVm(lDdg>E@JpnTl1u8~ERq);1@y$^NoFpa)<c-gw)gY%!+Q@!=yX|IE_w5AbtMS`~ik?s$I7bNnzzVTnxx-}5Q4!Xgq6R42K#0YR^7g}j&{6Srk9^o-Oo$~p!XF1vM>KemeBt?Ec@=imVlDl6$Q-Pa$FSn9%{-Cpy9q2N15I?%u+5W{8oZPUUb05;E+&iET-Mk?*4e*TU`pOu;;X=<6HWc2(}hIvZ<VG%o2~^*J=33so#W;W1n<^2i=w_ykO}6v+m5+c(@9NSSUvA5ArRdSI!p;2&e-1PPmR{Etu|F9RnPmQr_XKA7rivIGj9V?wAt2hJxM}a5B&#Sr#%1*y19dMu}#2_^T>k)?ou&=Bu#U>G+zT=6Y0+#GorkCI-A1k0!gDLMZfQ13!p*PgM_&4vARpy)4}}BOs1cmwYO!&hDTxFc6D0th!+@fG3(Yrf9rcMLMGGaNq2}{w)=bzuuEM`mLlx#d2*ASeb=)L(R?HZI!6G3jb6yL#`-4YTK}3EVz$6Ox^>wh5cw4F6f(~*XRfL#!}R^>YpbB@ui<m6eUV0l(ZWnzcY4$x16<|nZ9llj2P)Nd75!@SqK=ZMqpA1oRdw;<s=*7(SI%MaxcDRW8x3(Q3=!Lf<K{|%rg@`YO8)y?_m;*Ay%@M8)mKhUMhDlig6#3&jP}n*T1SArCCc0d&ReDw7_VHRb@*ES$x_12AiQl1O2G707?hxQ1$bn1UBhcAz9mI)ZCumZH^uhqYSRRs19cdNbyb=7vx-p!_m!Xbr^>h*s_y6k5l#F1DyiWRxh|^Twr50AX|{z3Gp+ZPDr_oDucad$^*ziG8}_MnIuONSdkxLADt#n^A{Zj<%lTCw+5`XE8=@Xxi8Y$$Woag$Bg{(K{0!4&sYEYTi|T8hnHW8#>wH_Q5S@#AUMePF#(-H(PaBWi9I+S#IIe3riHW_UaXd|tE0~?7!uDAkbG@_c;1+S_mhKsWfLg{xbZ#@O5m7&8IIsc<=MCui=4zH@PUkvBI{TP`yr?2)Ailph7vteMCo7|Q<#CxrP&RDHr%K!DAqBMwqbeFxT)Jty_VC?U!&@m}#@AOt^oIqifX+_Z?U|<v{;1r`3uL0xtn&41cbXu17KUwqMFvWG1|?^IUq~(|CYm9Mi1A%)82jPZx?Hf=Y(&)97fCeVbdh<cAbQR7aw>#N1#I6p+G9t8+hHY<#QjCb93r$|nzxr3ST$C>RTpmdRD(~LRp^!f+_gXNNI@E()wRYRum;_1DVNe$=rTKqv0#@x1R9^SB<0^#O|<GbTTW-uLW-%S0oml8`3Z;F{d~g}|B?^fYRf|Gg(B>UqmnLV2keRlVtonF_ln#Bw3FMP(=AbSg<1?POdEqIAKRbPJh6N<Rt<aQ{7=+;Y+y$MNN@~8Z$OWLhy1#MlHXkXLI*l^xS))HDjZaa`>ZH^f>r>pNYCT`@$Ux-#wvIk(-on{01H3-!8!x5F#ypNQ$P!zf@g65_R@zdydl{{Q)@)?U-eHSSt2iVgNNWBkTC(rJ37j8p}0T+S6=6?^01uw7sBV9Oa#6qdVS{z!6S;3xi_i%mKvq)s4I4xMdcKTWyh~g%WwU5IXSP4B~W6kQm{$0FYGR~NH$IWZlDQ08>#e(ub~0%#T?z67#_nK0?9~qatQ-hDq`m&wR4J4|0eY_5eG<Wj(0o$!cPlw8k;!2V^fhPPEkEk(awvON$rd?7okKBL3FS6WJHD&-;UMev_!SF7<R#)r8H3eP%R0JCrXXLZ?J~ji)B^hss7sgYSHLOieF|Xh_Aa_`tJ6EGkcab_YJouP9Ooi{z_WTU`?yJ^O?l<967t@Xbw?GK2cJvu;lB<B=60&fwzvR_|<T_Bc}_bz+)R_@0BZ+?GcU@=$VsU0I$j@EMb37@GTITO2Na?a3cEmmywuuj(u|nX9}}&5dh}ks6zsXZ|*eEA!&_EO8@PGL2hDuvfvY}6>92SgS3(nNMdqWord`a;@K&k_L><AWm>*GuA3<*>%ug{8EFs?^7iSpzgjFDNDNjdYaq|{DYOq^!q0AiuT;tW>O=$ePrI^IFFB23Pa{&W*J>Bu^c1NeC~^dnx^Xy~&?}u5Cs@>!qk~w`o;08nCl(DTJO=<w!6_z&Sy6hL&Iolt4#-eFK!x3F4RiKj*P(6EuF5&_+-r67YyN>@`VdjP_#_%JZ=P)7%h=|1>RM1yF_mExbD3$I09nX&R^6tBM3LEU8laF4e>5u?V3E!a)Si-Y`}sQ8&cw&<OHUOlHZT7B;I1UgwDgTvR3eY$J!l5BR9WuWwRH&mDfvdjis%-d{i&m_Y$Ug^#`2d}uU9kX6kKvZIR?!@&%*yCdku{pe`iOwpALl+e3GhhF4I>+eGvqrC>X6W1mlZk2vJ3yPf(;UPD8n@;z_3x<WRxKB6nZdhSIJQ>RLse!k@qX(Dg01Ha+!F{x;Cna(ZRKlnc?hXIkSYE5QB>&4fcNX2;z;JE-j$NQ9sV2pndhXap58i})O7GPDQDCMaCmwOD6z8r$NoWy=?2o%~R+ob?I_X6_&!3F@c%;5gWAT*K`xWybU=v0CXY$bL_KxY;orbqnzOSBc|b1kME9dx8eQoll<|vNxsQg$j86DV%B$l+u*NxZ(m<CTAnSRzD#J=%-DH+TV>7*Ie^Z9FvzstS7}4D%JyfXw{8%{{n2UwU;Hu7pKg!E=EdKs9kfHdW3Xs#pm4`Ia|xD76@OYWdx|91e%f$*{We2?-nqWYm(#Tg^Z>@&2QEyt$j(#Uu*dCTl4UN=`H)MO@@v`CuFD!LmvKuw?N@A)77YX*=$^wcTgwtWaW4Rnken=*N{a81%poYk$@OW21Rz#X_#Gw7jv(z$?-_^3s-EAmjLota2zt?nb!{Dr22>NRvN@1U;f@d=uRlEN)2I&VP7!e@sKezXbZMszfNFlVVaA!Z(_}_Xb}P*VO=h2*D2!20LgfQ2Ca(#RLt|704j;1obSr6`fV3nZ|bd%rts0sgK3ov@(o&F3yv7(xnJ4^Qf+#X^tn;a_rgZng+CFWPJse!w?e$%6666TQM7_2o8P1y#&px)aHo@5Rw)x6O;d8Ge2IMzWRI>d3pOwa)vmQHJlk5DPdIgQILD=)&`P_iB|#mgy#7(ov8$iFn_^yFTBua7>gtq_%8(~Z*WM$^7Jvsx#A3AfdE1JKOdSYM%~1kIcA3i3FgcKqvGpfuW9+#F$9Thq2Eto&Yh;|YLPp^STkop(_rjnNE$W}BikZN9j}Kt~D>|#p&pc(Kk9k3JPm|l8UJjFb5h_}IfLw02q;L6CpqG&nPAFj-4SuZ1&6S%S2Db+^=V=6rnDT-l*Jcr~cEaTgdyqo58HGWv8?C(+$v3F!r;FQU$TK@4+zgJt^h9oIIsoMhm=u<i6P7oqWShfo)QVf)W`9jI6wat0!BdTaln-vt&bfw_QK;{M6Wx}&3W30Yh*lU#nH4=mULw}PHPBx4$6{pG|8N@tsVg+T=@~<}hG2X>x;-T1HGM$fv|-{d+$tYt>C;=hqlorAzhI95Is<a2swx5vz$Vo~LV}k$;|!5={>W-Ta_q4?AZyw#n6UO_1N3t>cWcmg!WIll(!7MJbedKvV5_1qZvNNFdTmw4qCKpOZtyoD_200{ZR<3ajqMo+I2<x%R#7e}Aps_sF`@(((1>nT1*&9-@GFM?J8Pw)Tp6+C=KLh89T+>26~4O@PIL?`=L2p>k?N*TB;CYXt2>eU>|DD8F|>u!3MDgM^g1qU(qEKd17J|HVkQSYSO8ox;pnhy$~lyOFJ8EN-JWSzVl4MKT@n3pqU`)&!AD?>Nq6+^nuH1d+ZwB$+JbE;W6g5*&@o&MM(Cu-VzCV7d8Um3pgOUn>F6?53`mG%W3Rz7i#}%O=Z;MpAHC`ouerPyXVkK~`z=;FgF{bw$z~V?0-$x^_m|~dvBq(vXf15JRj1<udcq^_3K$F2*udqctpYak%(8>~ZPU#oSX63E0nt+EIjotRj7y0?K<Rvt0A#4T%mQEnDM=Rv;6&M8mUg+y)KBE^>Xp^zqqds6+*9YpfI4!v)57*w%}U>Z;iGkEb|~Fi2tDFj)Um=01p=*3Dw6_oC{wDScZz{lG*egU6gdOOizw>q*PH4tV}fO{w0<`V>;<A%7=tGXC;e>fS1>~GAPKm{ooA;@4Jy*|zB%fYES|!{)i-iHd+307ASGE^XIH~;^TNbMeca5S!LMt~3P>p}2ctBU8sAmnNW;r7P-D`&>tmNXMy%p`jWMtv_CKrF6xr=f4@MJ})bP{xgcWHxe1nRZ6*E_!^{o%6(i+^FxJ7BaG@d~-Ka@@LyAwX6xQrI+k#3q_rg~oGAZqrLRp4noUqyo&iR+l6fj2mN*@mT!%pRqYQx95(J)h1^@PAEUG6-Vra-ArTQd@27vNLadoz2IQHp~}$1VcT|9RvLQOv=j5*hDN}S9$?(dbS+ccS1g!_HPh0@+2tK$e@P|eS3vl!LYAT)MRs!Sa7w&{846#;>PSkX&-z4uX$Wipj3!PVOW-l2F5SK5l8RUOGA!`JVN7kg6tr4EfnO|@i=#s@99xn;v!O_N!^ncfAg9+c&9gb8xlBMIC2!&JEqXeTeXKma}CzJcG3fQ!HpFU!7bW_f{KYECsd%2MY9M7-Sx8o^KRa0%%Qktmo^OkU_u=@z7R;LYknMAhP_CAY5D?^jM8zmcL1RVG+U8<NQ}D7>Xy9EGybv0cb^rqYbx9D3J+vCz(l1#dy!^Kj}Xy>X70=e=W*mmyDZvlvR)6gz_j;rlo&d_FD;>DE(9TeM7a==WwiDSfyDZSEI9XYnddFqldJHRuZlKn%H-PO#%6%hEySc59=A1g26{$&5pLrSlR(7_Q(NylDoR_=#AM@2@5R_{;#VE*(2~HQnNOUE9e-}^7~s+=m{6ESe{`L+LY>JtX?N493v<;BWqW3sJ~X`u6|Rsbzoh5Fl8{ygT<_+pxtQ_Fd9)cPk5Nj!+DSxY8h*QHa0!(lHt~PK=An?xuoWuUQ6%to1DI;To=;Gph&G^PNE^suc+U}$A|Q#v&`1dd_g2elKS17Tl~9&h%sD!fkx9Jw^q`><$TvJB4sg{<%BO=un4yE!08~>BKP;+Q;fIUmNG^zl%Q*tBkI)H0gj!IyUyD%A`b4I`>;nm(BzKT}8HqrUX{k8aEOIF*`wa!uM!hGwZ}(I**78eI(V1VyjUH3rX2Jr|rp|~eqPd59Mh3%vae*FdFf{^s(C(AH!_$7`ZnvYZG@-x3uxL*hg>M#JYk&g@S(qCw2qpx6Z!_Vgc?`~Jw}R~-)hMAS)e_nEV=<;)ri8j7u=PAo9sChjHlcePH#y3Y16n6zPHr1Q@|?n~m6=wUeAp?5OX*=+b*~iAAFmB|azIjmKELEK3KL#sQCnE~3!lN>a~O@{fum)l?Nk}|4(2HmQY0v&X8CV;utgH_@a8uM%05qSJ$r@IN{kAiB_DsQzJhSANrAnx^_B2oiA`XkTTdJ|=3Avoo;{hcBDl-2=BtF0iOh)F<=;(GD0HJp#Oz@AQERF@v_i@_#7sk7;eex=6yPz2*W>ql+Nq(7y7~zSD|y3flM#dku?1mm`Em}N%i@xBln1BebZ6?D8VVE?Wc)#J6H#;<HGw!|$IAsz=MJ>BKoI_sGC6-s1AYu@DBB)oFH2e=<9a~vgk;-Fe6+;~I%3ngC^FZ{h48v3h=_<HN(kyhiBcJATxE)z{m=|pAt%``5k6e<keKtsw+IfG#F}j9TAK{TkFAPYI}wk~h(-B!A=IgTg)3u6HnE_x?-i`3GV;GXgW1KySP(&reNq<m9P{jkxQX5knoQ&#3=domna0wba(Gmy)-d39@N37!h)M0bwwy{rIB<g#Z+RDQ6KDD-O(c?QCI2rQE|es0dv%#1240Nj0;DQ=dJUY{r(CuA;9kD7gApwtK4v(c9I52O(kch!ji89l{yDu_0P@lEE`>=tGiOr!$PcI#FtC^Dk{^;C1n%=JIjF>|Ks>&vl7l0OeIcC$q)+iHS_zbgwqZ@|{U;$NXe|TcP2!N5tXtFqklUIJNR1wYJKL_FN-Bj!qryQejpaq#%hJuaC==zl#HUd5LLlept+63sHrCL2=7$488;+W`X2Gx<1w6q<z%9)!{NwOaJ(+e33&8Gu^QJ{H4Ou4>pu!&U!^@h05p<+$!%!G`9%1O3MAnArt^G~<_fv2&_W4`a5&W5K?G1&z@0e>#I#A_d2eg^0sNdH%Lrm81UkE3D$)~US-pP_HtQGN%yUe_rTaaQ+VFBdPKYS#2m~QCn+^SN-2B{?D%<wiB5pjwP!B%ofrNw7Ge_nn%fs}Bx2244s%h8;bee^~M>fY`)@dP}f)10rWz^UyWcsfeOpB?|8qT9W34S*$@%oQyJV=z4Cf#G@h4Fn~;|Bk*6lPR1NV_rGNHF`#hikFr^G*STujY<wBrvo^aw9(d@wxkZUyAm8m7kPpQc0a9@tXjAwDxIhHY|Z;-HnpE-pdniJVuK_Yo+8>$Wr?V@S5qVX%DQ(9`FFTTnyAj%?cUHbHZ4%I^r`|BWTC7roIOvX#W*7>HK3v4=_7?P+)cbP9o%O}>zsI4RZr`(((}`x6udf=CpVwo#4<rKuf4i?S-W*ua(Gg^7>`(=hNzfsI3`cZ3VnuVe{rZfeA1uTJ&$i#1*f-1#6ego1mIQVYO|%8E4ewEAYJPAt``Wjrskr4AHb<*8FEK4Ow-G3T^=4gGvF0Xp!12*Q4b2Gd>`Et9UF#m`?dXc4N8B3RAsibfsCIDgf$L<7K52^R}0b0Xz5MH${j(_m*b&6e=81@>!cRVY-P=r0R6v&QO!R8<Lv}n^vcG0Ei5tR0aK;kivzd^vVmwt%!^V6Fn-#k9J|}pxpo+DP>}!sDvT^|AKv3**K=9x2ZaPo2-X(q3u6SgVF@8DtJBJ)j#le4V9O7>CTF-bF^_{)L8>S+=zcS$Aq-r+K!3$lFO<PM21vH?Csso3LkQqM(j({MT=K-C$`Snh{=eAvCD3v{ImKFAdP3EYNqhvMl8!3+prZf4P&Z)SNwm!<yBV%9P@p;v@{Xc6tJO4s*!oLHQ^E?aO)-x21P@7tAZsgY&ketpE=B+xvqjRPN5oV9w9t9SJ;sA_;wcwc`@kaVEb(k==EmpQ|1<z=FI{(dpy`Otw>Vp0HI{ITL6G&`*|poUn+k~GOl_J_?|XHFEe%hbi4xuaA$`l;OZivEPwx1ljw8%w`0oG)bSFI)0XBTAD?oKR2Tg%+XUDo>kGlyRyY&*JvB)WC4X6%Olu4$PQYwR-7V-C{sF5`;!vL88ivVmfPzcj}HVsjfVq6DKnmi0N4WctzO|v=~X<{%^oLJbzrWa|7Eun~#B1oh`W6X$Rv=|;VM%Yv>bZ{^#S|yC(LF6QcFa&Ap7;rj3JTNAQ22vJG)h7<L3>8^KK|x^yp%2EUP(u!ojF4cAT#O`m9ugK>hJlP!5uuKYEfcV)f|k)JA(6p8COBv&Dl!oi3C?AN$RKpWf=P5)OW<3yHX79lixK-U&nFZuk0-{(;t9t<D8vLFn0_LGHMLd{1MPL>IDPE0DXLrlc`rK$pFT}ZXHRvL<;!noxJ)V4z24ZLC1a<_w6j@%-!;=E=pinK@^KOkn6#Eav_6~YA|_@{O@O46GN~9mb8hdm`%Ly-)nxkVzPsVRhl{_LE_0FY7DW5KYk9t^^8gTNbu>&UKu9YRF2)bdnxwV)#aw!NXfjR%-xq<g7vD3hTVn(hV;dnXt|{GNr<`uE`(K|^amCpr+^61YW>=-CcMDtJH+*&Y@@2kkXXaGOS$gt&e)!OP(_TAN$o`G{x$A_>(DSOjuf4X-%g?Hw`_yq9Gsipc-0@UevH$$`TH!ud&WG8}+~y{w{LkFxYruW}>MQ5?x=r`){+kTrqPe)4^ffsBU~9K-zXu=O-F42^3`?M6W8<O0X%oN&Gi_A|M^#CZiyQ+n3l0qU&zo7NvpNz+0$fxvGm%MXZnf!tQWQlcwd?-e>;30+r=UjXbv!VaUt9ItJNwJ`j`j83-Q}uNZqxd1Io<zy|GPU&sOk?ox9zc0_>S2*lbuUm)tB%wx1KI3uAJxfFNBWWbGK6NzLe{y|LM<Hb)TklO@9S_0*tY&<oO$K00@czvtR%e78Z*nBB?YQ<v5sQ`5p)eZ~q;Mv(+Ct26`cgF0Yw~@Ko#YorARaFny4A{E&dmH|GpU$qH}(v3q1=Oh>W`MguCgX5FeI8#ldB4Ox8rCK_f~h=3)~HPEFKbhP%aB^o3hLa?H!LG1S12d(UzreP<`p&7WXuA%#uZ4OQX1OTl&M-l)SD<2pJfEGI}9}rJKr7LhilAs_qMt}pSETypF1E8KilftH!e`$TKzSO_<U_~naRI|c2J(4&HR6Wtw(78{;!zni`kr{Ie1s59Prkq}V4i=!sg^(>4IqfzxVk4UEAtbbn%iNQ}lRCrHnmOVIh>{m|qRoYb7$j@^Q;RSQp(ulTgA#j=p8j4_G)pXt)M7PxVInO>+ZQQ*C2YhP5R@{gZhJ}RJK(ZSL7%5S-v%Q$cFiy_9^i^?h)p}h!~ur485=Bbx0?yRZw;<q77q>EBU<YI_Kn1sSoh$yHE4z-KQ@RhPG-BuQEGXXspPoEQU#}XWl?2ED}O5(Fk8=+8uQtqozAEgbmyriEU&FBJ!qs~fcoWUimLM)1}J>Q=i3eDFV5R!F{QP%3YC$9nk)KWVZ^;~L_q@@5sNxOj5ot<!)|b8)q*nDs}zhr#7GbFwrQO(I{f1|4ou2LYw@arGk4ImeT(U?bt5|5>(rFq8O!XB-+X4W1gXN8dcX(qiCigu`62^JTDk8XN+lI6Mn06%TM&5%@t)CwG@5oAj}-FETf3mh=HYj5r;s%m89TDFRtQkW**L7#G~sqiq<O#<RQxZQrqv3lTlTjVjwn5FQ(OuuYmNc9QJl?vm_`@b$owy~0X_PWPIS<DV8xy(z0=tmIes<pMQz028l7;Uk2*qmD+sw^uHSjUeLv<V`;~yRoeToV4y4?jb8d7(t0JfQD{ydf@`2Xo&mJ~YIi<dC7F!cXRucL_@7X}yj<Iz8ra;8S%?uq$#w}ueSPq24LQPY_P(Dq1RE*C9tWRo^MQMIh+=P5f7*sM(;*Gt?(&%+qH^q^V_JV9_|CqpWlGd4HNAQ6Fwu#;j&D5i%^E;L;M>47LOzN49^(JqWDTU9Jt)Oez9!4E*Fx?o<Z=&sqvK&r+Fct{yNtnD}mPs%MX0I)fhZy|AvUxj~mblt({1g8cEe^A;KyZ|8%a4Nkx5WTwd84w_b=y#K!4z7}3=D<hN>>v#3lylrr~s2{;XInl#s`#TT1`;~WxlGv2%z-K<YqwjWHmGU@!!7#ZZqs*GCJqPqyAB~dbWf+3W#4>O-1_ZxgN;DjLm#iX9Ah)<5UMjdaKK`!?6o<?SVAFCXjC3G_yZBXZP5W!7E^5tcNHvXa{H4z}s@AvXBjV5pqudfx!mlVu;gd7(xt1c4J$NwwPwb``lKo0Zs)bTL3A<Qd*pkD`8oC(;FnI{!UI{-<V*|C(!iV#F=;XXmXFEh_LX6<%kaD;)DlJ&@$jrffG)co3LRpXxPaFMMAzlo_Of6UMU;c*1k#x$a3Kwk4%fw`<AdKHiWkh8PJOnoHKcv_wYINBNIh6e#53~?cJszFyI`%(kE_w!+tZZZxq&Uf_H9YQ%YLtbEMtKcKiu^17)4DV{^zg-_E5%D#|Km4h5;CiC@63Byfk}K<Qrenqd-T6LJ(z_)4*)7{}y1`TPS&tz4(fLExMWes$RHrjFy_Xs7B>@KDEteSs_E>7sYy@D)7VXw}6eIw8+$KZbwK0Ub%l=Ob<r_qc9g@}I|hC-&;?E9qgYCV{u5{5XCEmOHYoZvfkJ&@y2|IR2k`_6>EiK)VB%WG-Uv>zTrH*O_aUa^;Tgi5V!94&ATji48vE;SfAh)N+Lo(+~Gv17!m*J<9ElpDRvfS!Nuu8pLTMLH%17u8FM;e=NV+&zymnrC`toOh)RIeOO{o%&7usa=s<{ibrXzr^eVAxqao2Q7bZuY04#)Zhm`8etfJla!KeV7X^2`Yu-yF2opkNqwlHlChS&3t+gzx+0If1I;#j{5AU@M+)7+)#b&>0Sik?5wcIt9IWH#>;>=V=#PzyCj~;;<4(rJ1(v5h5Tn{Bn=Lt*)HNo2$<k|oE5K7reS5xae<A2MsFLx_KVY!zYE3(NG({dsTQ#}cscvU8cS0<LbOD;ML6@c@}+|myvB#L{)d}3V*7|1$T`c4+-R7F)3EM{kRk+^+ABt^)5YZ24=jM|wnlE+8OOOCgyf_-j@L4_Y`nCbY!E}(7L&AsJCy1bt(Zh5BsPD6FCUn!)-G2FTSG5$aC;4r$Z?1DQxvi<5<E`P)U3P;|$h~;&mwTw2TZuO0m*h|<_0iQK`hw4zE3z_(~0{U?b0>~^kb=uDZdW@#9-)S-$rYUbyqx0_JSPe3ZP<$x;_kv9LE8BekzNe)#ITuN7&K9FA^U-hbee7~WW)Y=dN|Bp0ik^%Z?-e3lkSwk?$6pVCK05FX`Wt{Y5)b8q37Lr%qq?Z82}x5&6bNI_NU398iqg7cWWbTK*A(>efsZ47HG{sgS6ayD4%wiR3~PQ$6|T%1)rO;BW760jMT}2C>~I8!v<4C`3PfSyCNF{Ga~ZwJyi_N?7t==bI<E5P-Dw`A^hKPrfWqztoV4WC9RhSQ28Q@6EzTR4$kh%PYV>4g*C12p?pp5#lmlLWykvea&hX7g&wR=S{v&2I(l97;xtG+~da?8V^b)r)?8nQ`lsZk2G>+YI$hc`35tPyEZs+iP48Lsu@x*M?7FB54rnL_QnTWCVX(r(=*WsQl2CIQH<0L|?oC~iS9IoczrUw1drQ|8+%s>f%GGvayY)@rBu~$c%+EWM?M;{#<Cc&_JV@eHnvbW1sW^O0d7k)U=gCV|94nA5_hT~y4T8Ps(tjv$C4g`EgxUEwSd*)ja;g*4zhs~vtxjw9WN1}X!N!}9dJT0d8f}ycyX!&yNzb)6CIp}z%F08N(wjA3J+?J{VrYDG==b>Bj*lW8DIes6RWJ8PsXYG}tT3<VdjDyGC&?~M?hGZoT|MGN>|NU%oPUNQ$xYy~aVoM(4rWnS{rmq*;(-wZ`;*1)c%s20SLVH`;o#R##lW~kAT_D*&Mv3T(|BLl7BOS;amy;!|2t;QLWytV?7dpBQDRj@X?mf#47}t<E>{9JAQ$a3S^`sEbI+HcvU5ogFGitu!?X$X(%}JjXdCwVbY{oKSQ)rlVfP+vzy`tg0UsQ8xHA5Fs(<%_=mwV#}pl!9{+|QDm(V3<gAO$qde42<O?Qu&_)*ADFKW*qUf=w(C&LJ-40hGGqLmjDco+q-Q9u0w?r<#X%BJ#P6dDL;NUe}U?#F;VkNl5>5)GIICO!Sa<8satP{-fAyPzu71`%5yxh5-BLDD~_S%{dQk<_$Tl%Zm>@k((wdA4cZId~)FC?otIyVEZpA4Q23aBCBUizEM*ES#)-W%#WQ!mIg*6a8HHqZWPG^9F>G@)E-WL+5RtoUN0ey0b)~++~72f((lr0SH^TOs2E+)IsGM=IOc&S*jLIFEYDvsaRIUz<<~4DcTn&5Lk_`d5>8^yBM@G4Rj1r+|6~gMZOFXMVw4sEa~AZ(itW+>V-rQC@12C}fYk!xJBBWS+1O%u6|KNm=au!d`l$<V4bCoFvygzXHrXi|z!-df;dJ?~iuTZiip1ua2U55z*R6FI;W*BH0omKBy5dy=6)k$$sLTd?L@O+cz$_$W2-o1iIX}N7cO4vdIO)Bh22s<Z(QiS=>LJctq)ywp5o<MnRHB*EI7m+r2Z}XU{^pmYCy9zJKr99TCQ0ZI!>N=U^oXy9lyj9sU?|vG+=rheYpPa3j|2<RYq1z;`&Bfr)fAgwRss{wr;R;7?QMWG2SZ33@^cRqmETr8wrKLaAhlOqh#xGdpEoNwA`ABwJE6RPf48%#Ip)dNC>b(P3DCW@yxY7yLM=U{1U3bjC2t`K7*R5GF|@f8tC9<wL`RCQ*i>Z*z2GPMd^efgl7hqL<-5<iR1B})&g*%h!OYeHv9R+2>f4U_v~X7^cZiM#cTn7lb8b0Q<LbLHYCCzP00L5+jrp^**;G-RjUqS=kb>_^tINtyvfZ&vc|sL4O;f^{tz7v_VF^pUNX1v&2HLYTJuy}>?xr9mlLc8*S-cLq-#@l;AG6bV-zQ@JhHjL0Z^SJ^7^Ldcp|B4<1E>Jq+21S9v!mO<dT`)Mxwx<WLnOHq$!IMD{L+^4q2{ivL8{_;xpgyp(GKUqmn*8YuT8q6ALWy|)5DKG3Sn@}!&by55=!x+UaU4Ev;xi4Jw+*>`cv%moK~zev2H=Z5(yL&{O}4#dv+rzEu@jti#8IgT!)JvBfT&v>I-Wy%uf8`WT-W$%<&bUrc@XAl0^>)9tIg>L&Nm&lqh`;vw7PUF~w{AAch8DYC1V5GtKgbVESW@d<|ebWS;jSI)Hd*L2HI0JD3=RW;GI|_fc86a=-_hbR6|*8C!r-v-xJ+&XOY1#GLIwOxa_@#GHmDG339@>X98YIO3+hoO1rTP<WheP!xe~nk%>4;_`o71FsQITQKZZen$Q{IV&lKf|EhHTj+hx2&-J5+mOIE=H2F6)1qs|oNPWR574Mh8ogmghnrf=NHs&0&&jm7=DkxDUqlA9EVHDE9JM;Ddqvwklw~IAvF0+TcKGt4ymZnmc*`k@_nyk-wu}xWYE9K!gnTYlu2koyjRKy@eid0-CZe60(jA$OfUCVMU+hmR$z@Hr3hq?|wZ<cSUz8$iQ1xNU;e*|<11%56;wuZ0IuoN62kyQH2>wQj{dNVQ14V?L=uXdK>Ug}HwS@-Ok*g%MqU3$;#+yuGY(w&FKqq8lz@EOvUXz>X5*g;>4Z)h~b=*Ayj$2wHaZjFvraK6DSqL34Z|I4x6*K+IPafss<z-(5i{SRVg;;9{+;8iw5+w}F9u)`x!v<(%T-RDa6y$q#UAq(FAjl8yYV?559tJl}@PR>yg#uuNRAM9?D!D}E0iqMQCWRv7YGdDaFDON_mUGpPm;B}<^S-CwQw%h6+`U`{K`?I{dkLHRB^KS}n`g>!w&DIIPM8e<WT0*BRd##&6H0qc_j)gSBY5JRvh*n*jP<xMMX%_VBXLj!4%*V7cS_>#hs1_guzwKu&OEtF?Vo(c9AX{Tl7YMo%AdoVv#>_m>)N2BDkGLE%=j^SBsd%+=KEYbNK&VMw52P-rm#JY<APPi7zU6CAJ_hZ7a2F?0AgN3_tN-wiEQ(&()KyM*75t|Kr|8806?4_v$mjoxk<*xdPLEnIZ=YwY7v4pu$xn1JmMY(W$iTSV}e-`ibB77fX`A0hH1+eqO8anyU=x}XsF4Z%N->bqPVeguxnzc#6V9y17!1!)x+EE(d6AYP6kjj0-nJeK$t_TTAdwIXq~6z$Zuz^$$Iw0D~w~L2jhg|U2M@_*i!zQ$^YFPWmGj2^HaFSv=yx;KDW>Qn11R8m}O#jA~QA*O@yi<2$RMN&T#LOuaHzqMG6x6gjD^F=+nVo$Bv#pMl3JSP~rbO;2DF=&xKlODzIm5v<`UjB-Y%TM;58O&7>#emxXgtS;m=B@pEC;31*eCjaJ6ZO<+dCWVC7{ZF-+<(blqqCd}ZTwp}-az>^UoP|z6NUwI!S+EKLDdz;%t)_05$4jHtX+_agmxw}1@mI!9D_`sLRd_O>+gQMf;fGlXf5Be=@lU>zjQ&jU%Kq{m5%wQP@>7Xs>Hc5XTVE*~>KGZ*>x0*+|i&%7UQ72$_E}^F>XuR2DN3<)lhvUqW?3RqN(?>Q9hp~g$4;%#cGvJ&(DDM)|Wnp-#jo_;%GL5vGEcmoJ<yL*}>DYcxX}s@Vb9%iiK+2TnD3zft1c905Du=L_z=04KCMLk|3)oi_X6x6Qa%*cdEA~JHP{Ako$y1L$RF<*OsQ1Z^zjN7GX?AUlkL8G=P`|&S!;J5N-kAw)l+z|=TEab5QAD@+@x>;%iOV+laZU=#qHZrc6?40_!>fds4^|V}_Qfg@$ABCfuBN73)7J~!(m;R?{4^&szd)_4Ub(1z8wU=*4D8vk=uEoB7TB`|7bb!cB^k44dkB`FYjyv4pkYzH3tcR(J=)0)5a{j}fYHPwxVexG4`AZv5Sz0Lqiw<qJSz}w@YFbf5_86Tnz355k6HA*k;_X5`4p6RsYtun%1<8Dzgiw9UQByfB$`GvQ5fFqwd@4qm_f2L+o4P`-5U%`;;4yNwO_i*JA@AU3RuTwgu;An$yf+0P1tYB8>ue4ngAqJIpnVUSf;>s??4^Tk}3nTVe2J<JfVjaReCik2~sIIuWzZ)#>?xWyOjx%^U?5;_n9&HMuKTN_*V-334OomJSuk@5f7y`VS9ZQdUeRbgh)fhsUVcI{2`R%=Wx#b`)oKWwsZTuV5P!W)$H~hI}S;4S)j8kUjxehSL;_lgUF(-Qv%h`4V*PlBDUrekLI>7%c$(9(PH@`0}LDWTiV0A<QxNLtV7!iOSqHSJjI3jhz?i-Y)+||Q4?N}grQNQfzw6_2)Gd1vp<wc@L_Pi%mT)r;0t#{+a+86P7H5wqXyCUU#Gog#IbX;-W&_k<eScYpfrvH0>GrU%Jwpu@_#5tHK}Dm1+Cjyl3>1KG{6^5Av?2<u1V!LuUQc*KKf7u;Z`S^SxxO2x^z)JrN94BpjQUlJV{`&?nNTs%#F)ddE<OBCWu!>Uq5?TC^@8ee=p{giiBZ>rOE8bSoAlUv`)Sybu&nc7VHqYt4EfiLNOI~346bP>7FBvLz0&z9jVB0H5=bw0bIK%XeDXkiPrU)H`Z@lJq5%UDkAk-8&APm=X-TorGeomDUS2^jI%;WeCo`$wj<X=K0oa4h|I*kY@@cAs!JrhJT#n!(?>>Y)cUoE9T_$+DQybW{tga{rGt#9RlzEhwwhcCp%@0z#>wYXxM$f0JCaPhwqS^wVS*K4%n!xe0GEi9UY6K7>6P9Egj^7dI#fb~SX>Fd+Qf>;f(L5jxM3n*PZVXL0S)hOf_O+{?{16f<=rJ(vQe;!{@$s6NJqYEl07wc0f6OL3nd)0(zbfh*5*KLrX8k<pw~e(w%0vubC!sMv`BB;%#2o?PD?lJ5jHhcx2zXJW!{G1q$)1J<P}qlfcB3#hfLPQt&MC<`y6{qGT$)wap7zC2zu+m>?o}{|8!aux+Xys2aEr|dt1O0M#@3q;L<`%oX!B%mBo9+mpdlyaddc|u8F%T1Nj8oXqOIZ2)hKc_%Php^obn4F1|VE%*LkY=158BZ&J^JZzjp-^8`<yj|&hu9mZEdA3Ge1#Fhth&?Mcfftw%V#A?~z%^wJmE{N=o?n;58{$UHIjt^1yzA%3#=r-hH`q~@8lF?$AYbE!e^u!oyUi5H^?cvL8!q*bwR%iqF7;W2mEGeTRo8&{buKbx)!;C^2f|Z{B8prDI@+=mr6&&j@Ym4ZM31@{$fV`G&FRcPHQR%sr?v+o;tNUC;>yFer9n^>9_@i~HcTwO9nSoaN;J0oT)OCrdAatCLUdsEIs~0Ub5)sTJL$fjG`KpJvGLLNCUCh+YDmL2d0S>4+m{mptwB{^WupYh+je+J7&tvwzn38YK<pKM(ZQ5Eqj{ov~UD1~b?l(Svk=S_d-txWgM<z;@SYxM+48eqM(z-aA8FC|myM`#xw&yvl!qFulIShLN)cAq$8pG2~htewBQxW*vh&8T~FOa8Hw`XUQCdn;BIfCYjXbpl<G7q4cGA(bNtyejrvPC(z7^4{L5%DYqEx{!cx~^THzg27rt4$EJ$LyJQ54b8Cw6I1~Po<e%d9^&FH?tpnVsOS>jXw;OLS=mPV<a-)lS|<$bf4r;ag^u*Ro?1EHn_*#stnGJ!@~p>9r;Y#tCx3JQOoao*|Z5i@r*)O=N!ZHmcBx?g2c=`NCQOd8@~b7!AG`ZvwXsG-*t}PXuH_T6|$*mW|YR4SKA&X53$(rg0Kc$GTF0)VX{D#p>7>HG8~C{MHGB>+W?am%WS?>y?(U97jBc{pIFOdFCi@epd5axG#f6nB)cU)olbU%B~T+p`b$-vNDnAzrvyu?vngz7F3f_>-cfp1z;uJgq;#w2w=!(P<0RO0{uwEMd0*37qu>=kXdPf3*BTqHYMnsgjczHgNCRO9H9Wh&GVG{pk*9@cwY{U^e-JN7N_;-t`!2A?0g>daR%RdYEWkOHiKCL0kwa~GZKMQsK?vVmCaPSQ@nYX>EOU@tzmmcKN+k$&+F)~E81#b<Krz*<uT~wqMdp1`J&RqsAc=*02eaUutfexj;=v+^TG)^AW$g+CsI&%)$<uF(J+{EQ#5?%0h$l<^wpc_4&};%RUiM*ZtZ|3$hAfvq5Ja0RU!e*E2Q~XcYjND04<vwSr~4VAA>tXo3lCEIP))w6o(o$wKUSs;rOzTRM!q~%G+bRMCCGuy3>-Stwv;~#I@5=hX?GFd`Q1gzhlJgLzIl+P=4|(|AkH9BPMz>KL9oA`ck@aQzl5uGZNezd>|cWX_%XQPtS+aJFmDpKSRrH1&AZW>qb=SES9U2H2x`KEcMv<hiG;5ftDCL~F0ANtw@{vs9gU=;*>U^Q)=Ve_q^A#s{Ms9WXgXXyQ^<vAM9pW$IvWZV6e`J*A)Bmio*oGJdl@nI`FQ`Qkz7ktQ|!k1VS*Qwb9Deem_R}`au4&KUz9=U(z?F=SpbH(C;)jHPr5n;il42GEgC8M&nQ4(s5vxze>~?rbI(W8ETh!n+Ig8a52+X`;TQs~t(DFw8v%9PBrP9=#=jOlEEPNP0+vExJ*^2NE5rHwFH}U+WA~bBk7FO|9Z7cf^7-)cVt&W9Ie)mo=`nf=_JS1#-0FL{b&IKu5rWk1`7lIAA+-3$wvw$D&z*^aDp&M52%O-1d~?n}F}ejDD3FiLxK7seK^^-`$++>gFV!SXmGeo@okJ)a>niXj8;_Hlsh+|RAVKAzb3dlin6QUORy4UT5dpa8<*FaB##g#Z4>2H*i3of^9n2Qndy7JmZN1ffO!%^qfdZNP6~1p7pz<-AMNjAR3uRw)O_;R9Z}k@800bYZYKbT7yQu|;LI`VcV9jG98WG=GTy<~5f}6-5LN`T`QvF}P#S2fzY3Fw|8BcMIJfd7d79)lxKe*eR$$v;W`j9G<ugFUh@+wa{zO&>91|Zfv=|FJ{4o_KBmEx_VZf+IV6LKjbvXUOK-M>v8fm_2^mY;t9F^x4c=THA!7&WO3n*h(p(_a6CNFZZ3^+h{q0^*S|K0$`nE(oTy>(}qdZ91TmXPBXx&5gW4XJ1r|diBFK|4lg^<}HWsBZSRuxeBTIgz~9{4Dg_qcpT3i4=21a)uTa)6Ls7<<Tn;FYYpK2D|`noTEZi@-KO4kEqmu^R{=QK+W~IkQ02GQHsj}w<F=78>y0W)2^V3edKWp94$u9R6bRZQ1}icO`_Pe@uCao7VGQa5(0D>mlY%(XSz#VY@h!DJCKZD^tWZ%$K-J3n9hmv7Gd*!ST(|n-_#Ve63#rCxZVmg*f3b^yZ^gkv*ZQ0<jk-vEG4&JJM)g-)&g{mH*i(q=ACQ}E^R8&NO-<{szEz&+XGO^~Jy^dOdfGoTJ{ua_@49{q=q}B|ZP_AS<DlK2T=OrJU|=4l+->|Y>-57Tf5s|FGb3`vfCZbaNWFTOJ_i*S|Icy}iiL6pCw~S+0&mc&JSHJ+P8G&zl(-))Ps~5hG?Q8P$#G=ZAAPh~I7}rk0H~ii0;NrlsprDO?~tJ(D;bIn>`PoK;qN?{FY7tSf$o~X)xpAv1Hp23bT8${^A4dU4B~{3?hBA6<YAFp4Kc)da@DeWJQtJK>?`Kw3dGFfT9-_gnzR!0qrMo^qHf4<>{LRaZI7$KlM4hFsZk8z2xPT2Ye199w^O@T_QKKGjRWdwcub^8+~9vBKJuuA-eBUIUiR#F5<=Xc6JyWcT7`Ru&~nsTsMsC<YZ;ewD6vRQpw(z)NFyBfsJ@mj`loW+eqes6RYVmI3mlui1ag9YY1bA*`$RUNp=OPGIEb(y1@0#aGDnxt5;wOz@Tbx~S2Q9&f<HCzfYrdfpNOujR)@H9U8yWqtZWRva@05+mH!avba2ngIfj!K4njXCLH<5|{Z@mI_79o1fv*s20X6Q8o`*S`YCG4;KGORd{_cUpH3kqVuipeN+eNq0bkZgIvSR!Z*dg)`;Y!s)sb5D&fdBWut+cc%vY@1BfkM~G#61Fv^wlD%mY3b(o;G?;OF+ABz&ihFD1HJzE-Wcns6WYXB3%RGJaA4d5?lJ?j8Ph%l=Gp0uGuJZLfgJil^a9s=R>5?_+|FM%p~cDS@kQP-~&e2Dokyc3cP=;cAdrC<tR_&RC04u)MJfUX^yN6R?C$nF+*U*6)RgfPYqi+JAJSjbMpyNK=K12BCn`<tO%3eGZS#WlNf9`F;iYgPl#^QJr_Mk?S}yEES<6V<(ra7zg}FzJTdj-#2Q_~aQKq06c7Qb__phxkE{M&k2+FdMWPhm-qt7ufQHYqUmt2q)0xf=yz?!KF~7<z2I%lA*b;D7*Tdn9B|<QCxbKXCC{?0|Ddku6B~ta|XNfwsU}#T^cSYGRU$?mq)fp3}pcw|ro-ExW",548408),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16701},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",12884},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27709},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89242},{"Mix",24138},{"Display",29357},{"Force",30386},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
for _,t in ipairs(c:GetDescendants())do if t:IsA("TextLabel")and t.Visible and t.Text~=""and not t.TextFits then error("text does not fit: "..t.Text)end end end
report("PERKS91 shop",q[1],"without a picture",table.concat(empty," "))assert(#empty==0,"empty pictures")K.close()assert(not street.menu and not player.PlayerGui:FindFirstChild("NYDPerks"))live_(.2)
end
local keep=player:GetAttribute("Perks")player:SetAttribute("Perks","")VIEW=Vector2.new(844,390)K.open("bolide")live_(1)shot("phone_perks_new")K.acts.bolide()live_(.3)assert(K.note=="Скоро в продаже")K.close()player:SetAttribute("Perks",keep)
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.2)G.career.open("today")live_(.8)shot(q[1].."_today91")local v_=G.career.test.view().root local a1,b1=v_:FindFirstChild("CarMarket",true),v_:FindFirstChild("Collection",true)assert(a1 and b1)local p1,s1,p2,s2=a1.AbsolutePosition,a1.AbsoluteSize,b1.AbsolutePosition,b1.AbsoluteSize assert(p1.X+s1.X<=p2.X or p2.X+s2.X<=p1.X,"on top of each other")assert(a1.TextFits and b1.TextFits,"text too long")G.career.close()end VIEW=Vector2.new(844,390)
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
