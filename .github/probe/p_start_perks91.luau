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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpy8z+032@tS~7h*OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxdU|O{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR=?G<j`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aSza7^VC?z)7p*cd|lXH9teP73@9<eak}<-J@jBh4m9l0g99&qDEaWfi|KVJQSictk`6nZP`CBEVvFrbv1>D}HBTij9U2lF2l6tmgZ_l70RkRMKSc0?0ta5;Py(VfS@42~$p;=vGn8;B-7rlEUO4dLf)_QErW{I>4y7DQJCtlFUGO3V%44Z#uGXk~#yY;{Vu;(akPAonTg*A2w^<jT3&E%Clz;&q9v2h68@aJlVXqH46AEblgZ`gi9`h%_4<jo{xqzyO4FN@N2u7rafE>8ND-<cWh2E;N!BrVsTtzjlxa#yV#Nonmyu8U%pDrt*zM4F%7S2@-07#ggSL%IPdT(H}60$B`uglU1agxOFW7v8bvM_Azb*IJHT8pl5Ia3*G=$wHSz4ZS7mz3V{v(-{s^H-Ju4GX82<_&uB?L;oy$v5(4H$>ycDWpmAC@j$=k>mCx8fT(>;h4dR9LZNx$Wm<xE<+V2q(hNc&bnS0N^zoWtd#DIFNR&4DYpNrHiJSQ3~T);Mj*_!98^QKX0J<gh6CehFwM2|?JKyoOi<|ayzDilIq$lwwinO93HtifhW(RukkUI`*JWP!XruUn6UakEP|0^VC`+ns%jWdp4e(CKOSFy`;=KdE4tCu5)YG0MGvOdEZrudeX|-Y*kQvWPA6q)Jl`LfOY|~6@z3R31^;NAEs&vLO)8BPkdsZx=N~nS-wn$v9(9=qkfx1YoMu=96G4fDHl+`FhoE;SEz7v<76_2BIItF-*nB1IHh!7bYmx(xG#|$6*zV0{fxh<5*&4cOlKafuHk@$2Wjtnlsh4fHrUG%t_joJ8l%!>R}q{WF}RbhCiiG+yS^r>haCIjTW0nj6M5>#~&J2F5it4tGn2K<xGcRJsTA2WoV@~Mr+gLitUV(XA=AtjDo6fYSCN{pLLhRi-Tu=lWkj9o+q@AMTX8LKU|B1ArN;79u~Z!;GRhKnQrae(|zTlaB*G7)q1zKyJ3tNvj@Tn2%sMu2n<#hP;&QAQ#}Re39BBp)r~0GV4ymx02s1o-jI9HDR_5nanVVd!H-)Wxi4<)YZVkb`F)vzs~zJ~iT#|J4an*t-#Cf^_hzz0>B^b7r28QM@!#C{RH$If$W*!X7%HgVh*jQ%6>A?ZvtJK*o=RGm#+zz^CG2rg0GfFg}(V!awqAja*GTV=+~uFAk1;?WSTf8IBA#dM6)A7IGkx?Bf}^EDRLqV1Lj1Fd4EN#Sn+;p$hrALwO4Hv6#dx6yXFJG?-3OpqQ0%Ed}P3=T+G(oD09!%JvzY=TlX%MP{J^A4taAs_UTGJx(;w)M+Bk9D#J)W`dy<LD?u~+9>njU?@K)l*dQ^Jm}(eP@hST;`Di5Yg+S44y@P;V|M60A-k;ufeAi~Cs`>h6f<NIN@`uOMH^pMi!>6=&QlZRe4}#9xIO1P9lfDJqL>B62DVUWh_bb8j4(@MbVA}H6VAbOYRrx$E$)>xsyg9w;DaOub3!>UEAivwk2nXJND&0|5XjI#4^{}_1rO#67=Yk{33P%sWTx!~30p?<`v$m%XY8_0!1skd&R1T^M;sFnGbm}WfeQ>Y>ct7t82iW^fj-UDB-OzO7fe$I7o`|VGN>?}Q2OA6(&WLY^9%qf6openLgd~*3US6S?4*7o%(};o7<C-bZ^lf_y2c4Esf}kq$AIq(F{2cb6=S5ZV8Nn;Ea-C`NudD4Pbf?rP@S3p2vISLTnA<)BA0k>l|_VaAD(BbD2gHg4C$cHGe1%&@LU9dkm<vrDM%=$^?fY(2l573$clwGf+qO<u%P&V3g2-YMV|UhdrJJs04bk1sSIk)jRPR$WZO)5)vy@bYGLeNOV<~%SJEt-&$rJ!CEr(a&iUZ?ed63!EfpsLN6(xd?v;EV?%^{8ClN5D^MzmtRwn#|8g-k{LqMa(UP4kN8c_EbyJtcSJNO<`<0#%kvyxg%){vtSu9k7D*g9(k#5G7H(d1+mAG5B*`RqX>y^|!;%hBkiNc7*xK~w-D6Jx^&8Nk{wDgmS=!>AabUaUMCr^IT@diYf5+D@Gq0&Exph!|8gOR~|%agE92+zW9Djz;cB&f_{97lF74C<L^1j5xdM4Al80-B`^=ndu4c(Qz@M@z9zVfYD^8_xcuQBflxGxn7g3b9SY+ju_KluaE;l{ZCG`ruV+Roj3|T+Mi@hO}M@IqpwR-j9u$};uiA!3C1jTVY`c=&jV&`$IjPvzGAihrS>n2EfYS9l;+AsbZ9V_YA=_KF&L&B4Yt7<jADu}ck@22i<-Li&Tw#H7mH!xgnPl62Rg7=1I?AO_5jP2a*;wQgR9mN9-x~H^+Cyn4Nfq-Z^kyh?5!H(YW2P>t@Y-+>xJ#L?^Ua=_hNlzjhRq4lzy1tMFlUu`#w;#^ix}Nr8?KD(Qte?&Qsr~i7M*uoY9AC3h3ZC$pMENW+>q>{R}%yIMk5Cgy2PvT&UEL?B-D|5zUMM00AHXBViaQ9vDj{a~W;+9fU>=5($n(gHXxAkVM8HW(EWR1ONaC01yD25JZQ>ND2#@-41!n&*sikUpt}!%7y2k(e6)7C>ChYZ$GxZ^r>84QeIqz;_xO^UCT<Yv)(!AP4NcJqv3JuvTFuC0>?p$Bv2rVzs!k2njHDwZV`30r*+aS>34kV3XKE*vKNwH(D2$aat*vx;5OhryFt=N!)>EGhtk`SvPOdxPh7A?TVAE|(uLJZe(f;w|LG!&MF=6o7)+29kga3|lmfxk8e)ks!O6@DzV-o#ZlT<^$D^m{`A`W*(bXCw5|qXLbg)9=M)uWYjwG7mn%37@qbuUQzs6t>$YL>yNd^me4FaQ^jA<Hxx4^BDT%M^ajm=xmRH{a+H-b{nfFH_C!*1(E**~8k`6=QkP!>#B?TfcMcn)YiNS}a_0vds7&og7Iveo6E$8a#fy#t{GH*0v91(uhEPu9T-)C6mSMe4YLphN|YF6b4C)fvVfW&|iPs$i-werpEf;x>`uQ|ppzhMYp0;#HWvlktXlo*wmPA1n14^{P;;al$sCA&LkOR)L5%8@wPV_BO+QVk1lu7P^b!CLcQ?$q!C>M*eamJhrK~+%WPb!bk953X!U1bJG*G45QnUX4W2A`JfRZfw$pW{+ffWF`Lc^irS)z%{Y;|9Xcab97q4>uEFX|2{)->n5i$H+ZmDOay_hou(vEM45|?=U$+DYC1^n)V{>4GyqdI5rM*eB*L0=QG;U4EW%3DXTBQEm*!};Yhw#RW9~vc&0c`EV?N!&Cz1xdKmT!#OD#hA@?Vd`H^C0GrxJJ^-`jgyK1qCV7agF3~HN3&`Q1R&npCmV(nGk~DdvMx1h5GCk+!euhLt%Ie^#btbC?QexS$anrh9zJewV!+rdHSAHOsz0_#NecP`xTh1Zf(hEb}+!6LDLIq^2MqtwA50#aa-=Z<T*%(tnGhvbcWL8`z;bCcMt^4H-3THIkpNbNfprZSuzim6vJb~wzB!Vn{Yo9`e?_P2^qued(Ir9_Ng6gBar8ctV4=e#ET9ZGS^VhL@k{~1znRwhw-Cw?1Fz6m!~~{1rLV49lI%#LQMG$Ya$OO5)AokLK0ryx23IEILTsM(_tQ)R?}cOYmUo<ZB!HAkaohG<_y!RA!a&~%3SU@H>nbMvMe|c5=yBl!t9_}?%9|K*vv?(&!LFl+p%{UvDA{+c$yA`h8+}vElII@5(Oqk6TamBo9uWa$tLtD55DJv%}Q}&=4i%tq5VWh6L1sKf;U&lH?HT+dmaojF6EO=x`R7tI6!p*+%H~Fvgy|ux|hS0-@FtLExtpfUrGDpmont+(P2H@C4a`)0F2O0e#G1Lisj3e!wbzyr`QM1AdcPQNo^5<?utJY8)&t4ls7XtYouyZ+qO}>=)f2ICMIko_WVBGTW#W|Aoo{_CS%DIK{X2#mfx8zv8RebkC8$30#nOru6|dl%bSWxX5h7+8Y=p<XIJNT;ja&i@)p9@2OEX9_Z7I3PEYd?uvas2h+Z8@5(ZlZPB40%8UWar0AQ{XRkT?LI5+9RUhB?4`<v^bLH>7RPD4{ajC-MIU-`FxLg>giEEy@Chf5x#s2SYu<7-259|#<@?{D-uK%_8|ggVeHnq9zh|3v(~B+i1S5ttU;CB2l6hh)w9&H`%PF_N_TWd4i}C`GPuJdunU8Dkf=v4OFbn7?TNUke$HFURt$@J%0I-V?yFdRll!gmyMB0%Xvi6W6OCtrcQU;HZC6E06xN+XDl_2{WV#ooUt*$o%rL$z<p!%^dyu%1sADU`$68#K+fcYutSGp4+l}v<JYADB-`h>8Gdy=cGXQb}nG6OnJaQk9X0>_`-5H0!-$a7;=Q;0=oIAn=yIspJ$!>_eVCbH&B3<bcceD^jV;dZE=GUVbaVj`PlySKA<_8rGWNdg<bNJ!cet$HXv?}*+9(EUuc}%J%lSCk3udKO_E5OPShTv0?-3T1u>6Z-VHT?npyltZ>fb%#@e(?+Ttcqct;AtR_V#FfO{Jsen6B{;<UQ3Rwhgw?9It(@qkHmpNx7<_{wXk#WO!jTty-=Fj!FOJDpsj=A+mq3jH>H(6wjRDGMO2Uj(;a{YZKHMIxYTv@YCRFZ7737PF<`!qQ+3n+#!)*`-fri6Zj<sM_O1X~+liluhkfJ+yr+b+T5Gh1fK{!S^@vrS9H=e6(fCz*HR}tvH5v$M45~GAFfhjfjmtnF{-nV%LaVI{ztK_cBc$u?1g~uENGbpmG;kFf0eY^>W%#bAZ<;ksQgvd-LSWyXTv34t^Lh*nD3y-J)jFSGd^t&O_VqZq+`+-}_6O8IIgXtxtNd20vZ$r!x*%oRQ+qjwdA}q%f)dnNKQmqA~uwB)d|wqezlz+@DZHo4j#XlXyJ9l>8rZT=KtXL>0iZk@d#5IJ|{0>v|&CiE)tgT%>dlybWJta+wI>>Jd+_-)-OJl)?<9d^p}Pr$jZ~N^=pLwKWV4<rNL7tnF#^9$wD_26n#}nH3ONtGzDdmEhS3EdYVQ^3ZIpW6DQiO;x3?;%j1D&>wf#OLMrPe9FlsdgsdJ|HsQ=P+3acG$%T77+fQe-$yvWT{x{VVzn22Ubg4>=i<%>Zb=E1<Bm<M|AZ{<1UU&}3$Rl&DuLZZ;M0`SiXy;91LiRApMdi5RSc^qYy2X_9kw_L!a{VxNGsgogJ1&Ah}KGF=m6qzL_d@~t}%<tG~`!B7KUtK3w9l+5C95{M~Xg$)YS&2V~q?;r*sZSX=@tkdJtg?r!NjgtWJ(%NJG;Rk`5~Q?0?K03ou6yUdTC<bt60f$N@eufLR|vtPOjj_N!2Dd@{Dk#C<C;hsbP~1ZPe)igt!~*Cq0J;jvE5w&)OgC9u5*rPWPHq@=`pw#lAhOx4GM*q1bL=MC|D7_eQ^zoWenHp0pj+zxtvlN0V=(Oe0;d&@Nu^~X{l(<%?&xdg4Y3jo6fgO9#Ef(KBF-!_~rp0mA!r}B<06e8YNom`?}-lk_EXd8yxy#p&@74_>!A<$M1Bcdh><6n6DleMtl$m?vt$+#<~jSNiicGx-9L`YWsv*e%?E|bSxo|OT*_E$@39R5LvD9VWJDjw`dcE$J_jVf4VWk@ZAaWSV1PlF-^&>1eiELoq~Sm|sotkceD<8%<+!A~z-Ke$3+A9<lAtUp}5A3`{S9KPMgn4+7Mub=JAU7{t54-NB{6Y{f6L!m=<81P%$1prVFhL*rURg+!B=v5>#AtQ|Xqa^&4g%oHqf}RLI;rK6p0ES-xgJrLiGQ?#;dP~4z0`njn)HsVAcr92oHy?Hz1ONE)vl)U(b|iga<2xB1KVz?u5~v<@fGm-tF>P|55Trfx+Qs4*()V9osJwSvFTn<}@Tunjvot9CW_ShVgo9*Oz#oGJBTX+-N%}zqf4^M6Qki)ct3FO`P9`qa&2o?e5rc+A%MORTaKMKBpioQrxecwcTU+rEvx_Yvo&kVOX*8$kemL(h5k)m8d8KI(X!0JFalOBEW>bjTz?xY|2~~Bv{;y64U9?W;5>u2k9*NM<Z=m&X!W4e$DXefhN*xVC+$NB)pQ`%ER36vDmK0vJbLmaS&ZRg!Z=Pb71x$GAp<`jtHcW~-!NA%+fCP=vhT>4bqhy_haK%>5#V*=;HYg1pjU*KYtcKKF+hgZRC1*J4mD!X3Uog18F;lr-L4&%7J>6VudJ8s_&N(t*X^%JxJ3PSVY>WbX-e;swR?H`wXQW)xgRA|jUD`!5MW_Tp+OTp!O6V3-BL+(Uk}3tP#!VL;3#egvJE1pVxT^{atA!Bjygzpd>d90K!SjPEReR#z!nar-q^Z_)hYf?yLc;w;#ivp*LfHu$o%U8ec!sDAF_msqjm2RqM-0H9Jtd&M*&;ieSpjc(O6{<`x>lKeR&4ndR^`sABK9Iw(gby9PmM6dvh$VO!9?I~bLbk$-CYHlUO9LUx?Nk^DQ>h;%hARGTBpa)Q8y0>B{C6qci%U{q4_;nC}4-86zDX@a$tj3z$DS9KQcn`j1<=$Knms_q89Kluczw`Lq59O!<;lx@{%7i(p+fvM~|IHedn>;h^?}YRgHQlvZ7##ySD9g{`x6)gG~W?b!Z<|ptn31w8J9EaI>$|-^nt}=u8&HNis`<J#s*sSm21oj-;d%m5pzrr8>U<<vLyF(#P%otqgmJ6L`Q({3k%6<Iu<BZ@Mz3j31_t=LvPBp^%dJYHWQ+F@8c7MA5>7!t*WOF;krXQw3-WsD3vL3m(KP$aBJ*G<hBJeNFIp9v<5U{(<+#;ck3gsdGzw)Y^OHOEv5BW{wXDIt4&2b#(GMj;U2pz=xeOqS{qM(D0GpI7BGpWs0YQEDd5t|CpHvCm0``nHLv!<JXnS^aeX1{(d)ZrJeUAtJ$W~U8G+e4uw!aEf`ZR9kMm2v+>IY9ak8enq%Z2+t01g3@F&4jpRH)-WYW7HMA~?=x#X*K%CD0-ms^f^_FDiyHg;Vlwqk%Jxm|EwJL)vCjzYZYK6(xy#k{So$ef$S8h95PHG_&5c!|8#vu@qtw-}FL)uA-IZ7iELZ7ju>cT(5wA}`9quxHpn0I_dTBqdii4|Y?D_~Ko#AO?6ZStW8xUm5|P`giP{F%>^GTSZ>uz>~v7+vSU?7b0+FUilxiLgrlQ`+KhqTKdL$;&+5?zDdH^gmJ5#vhbZ*qe5=3G{c0O$uakhOZslk$kOQiSVgwpD<j#Cz(ck6it^Q;@Q`bH8lJ<D&jYr><;)dN6Nttp-f9U%c45}ub0s=edsRHeKm&Gp4qrJ*-|ISXa!e|qg)dz0r`glz?p=Hv^MJjXH1B1)WlNF;?95JA~lBMr5uNEd^=kK71eaVJc*le@<ro+j`IM7JsEhGaBB#--9aC{=%=o1An;)%JUDd)ki+*O?1+Kma0youPd^1&IZw$#0uZL2)S3=v8jm#F<wpMOmRBQ6Yeog%{@F?;KIRN#^(z&+D^nHZlnmSyHWS}r?TEZ?H}i^OZi;ht+S6%*#Y0=&`ILC(k^*mr5sTL|r_p{EpxoqAhf@^<qV^H`*Teu;gC?Zp(Ql6HHZ$++*xZX>-g<U8-h#&TNBlmk&uGqD5xij`y2KH(tjt<jzsd{(k@vWBAuO=<jCxKUlA=6A$;pF(q<qo88(Sq@?m#w!0)5eMS7~F?u^eAld1XQ++hq)X({)C#f{P>z5&&)aPj>kMN%BVBQ8eY$i$nWfuJSPGkZu`gvUaqH9S^^6<iuH9(JMAys}n)wzP>0AMX=9fJWyzE%i#b5*(>%CmJFy#40TVBq4DD8nq)b+hP2Kg7Sib;ptq2r%UAn<E&i7jE_0NHDfb3Y=+{*{%Ix+$^YBSL!2u<P%(62D=AiL%__IiC<hUvFfG$XBj7pTvYz%C2rr^-kZhQ1K<)qDXrE~!(n|f40d^U6DNmxA3qOmB=MLV!#XeMSECVq7S=(T9dNqRvv`|+dl=aFt6)9(qoPZ1h1d|B&!CRxm1F2BeNs>CZ~1d(@ktdqnjn}CIr1n@t~C<^+R)V5XlSdMe9<!T1Gc%K*A2Co76ocatl<7>f*^|wrAu6=A;QAK~XW8q5eLymq!Zz$Qo^Olkc!nuL^2bm`>NT=Qb^sWOj#%FEwfuKjmV#yDU318)QBgBG;VG?A3&(_&VfL#x2OpdO)pW_WDul11HK9SNYS~x`5k*L?!GB}Vcv3VQCn95{B0kB+*JyOr9mN!$3C|~=GHq$t1O@w&^uHxiR4TAMK$WPAOujLR8&N712)-7U^sQY!zt<nY3b%NZ!7uS1}4;pu|%T8B;!;;s?^KC|MUsKl8R_dbk=a#yj<AOmS#&3Y7#i?h9gxT?ymUR0k)B3xU+t6)4+;7lsk!;WKWwm^7e1Ti2GGuVP@eCi^v5phJ*7#dS#JUBIts-5Wa?wuD)t{l`yL5~dkvC{Kn(;)lpU9u)hXc&Wryq?<+vVTo0#{xx$;ytxaq9)JjM@^BQU2fmK4@m@21#Yi2f~KbgoYFs$tj5vDCl!qGBm0^R_W%2#zuNe5&Hna4CRkD^8gkflASW%DetDbt*NYv1n@$Z^i3A_KC~gYamiOqWAM=wzW<RVeS%~1)cPz-v_5#h^ctYV;`feQ$8q(9VK#H1Iq_XrKNO@d*7J+KUT>aME!ZL=WAG%1g1*J9>7{kx1QW4to7P@&zw!DPt>@9A+j1J+0R6)HUR3qlxRWJ;Mh<5o=-DO>q-du*(i5bGl1+aT>$<MkhBT=o@xS`br&X2(<wOYrfsp!KjKjQ&5t`NDk4Pj$2hG8B>z&Ww`-w$*(7}N`RRIa9ojkb?DkJO1fy?#GI;jKY+FN>uYN$C=xsZy)Be&(ppybpb{Se*;L}k}qJsqPaT(E=fOCT&@5p9dJeA8Ah^F=g2r$ip<!0s6~#y*HnHYlZXwyhFAjd_iCQU0U0X;J~gD24z2o0SzK!0;P5MNRUq8q!}QO^dK?mVlfSA|DQjH2Dz-clO^rz9nsqmU6pjyNDHbGl`iu9A0$uCuiD%Kj3^<9_lJk&dB3t(PZse0^uNd7`D`sFOSpc9y-ds0Tv#g;2jDOQiG<kEy`S3k$nhvQs(*B0wCy7Zf>2jvkiP|etCXtzQZ67=Q<NO*T(#9>GWW~c~ai87NnX3mYkIpeu%*Rsx+<`XB^eNe#A~F@}oV$aXJ-$QJ0u(zLSZ}XIwTX>@m1A0U1#eE(d*&A$J@5%n8Hs-ZcOX5>&}&KrR>LdWmgk*=LY|uNI8o1CSJc65olunfhcJVhD*^eFpARF#d864X${(gdM8gn`znS4}YRBVloa%bLgbAdCyzPeJSFEf$EM>S#CJP{v5~rZs&=ICb&9dcMmL5`v_G$NXYlcx?1QRpg8yTBW!8tKTwv0DFLiHY1)O`V(WW$smxqVqGueQ(sP{Ro}rncl!giF3y*ei%r_HTA~9%}3?h$LT?b3;F_W5^%vH;o-UoGVROaFXqun53z<of-yR&p6_Jo_sRTi}KuZdVK>Cr2DVDGJ23;|SONh2{uUMrIcoval?YY|Fzdu58Hn3F48E?KxF57|~PWVjPJ^TvV+tiP%As36hH%W8Z1vN7rTa0NE~$&O$ov)8&Gs>wozx+*w~O8fl@%+`9*szO<(E0+u=SpZ<z?Q6@_f+uZj9ZL5X8vASwt3*SrzQ|mc2z$9hI;Tr<EKDKpS#(B7c)hu#2ghlO*#QY+#`RROGe-oVIcokw<wPh`_pWSh5wlbUUY%ADAVUUTt11w?FU3Z^qF0?O)I-+k+W8!~wJ3bG?~#w7l~H!Se5Tw7<Ph{Nxj0?Wlhgrjw<5e~m|r|UW2A0szUd&LBiP($S|`M_Th$FYWIH65yo9=w(kQQpb&*Y5Zoi>{SuZ57sWvZ=*yXm7hlV}@o^8HwDxNNK8Hrj=TLou6kyk_!!|hLWS_~|_r^Ez!h&HB>>$9dr-xn=RQNOu}h<z_;I0nTY4DBUwNrf}>J12Os6*#IB`2T#-NGZ(F{6Ar>ZxKxV>zI&QBu_fyTFJ`n=ZDD+bO^mlVvR^xr5;XSKP6?zsEz_2=Gpw~wpl5h?8}AOncamc!5ZQG05SE6viYqeKA1FGQ3~pLZ1~a90e9M1Pm{tunLVG5F}04zwKA3$k>E4wxCq@vDWN;mNKaM!?u(V4V(A0)q!zXA9D%xSjTFxq8Ng61U}GvTul!rZEy?~+glAkcH|Z=Vhjh1WM4^{KDMPlIQIF@~Dq=6kc77Khdr?J-c{Zp><EBKnKx8Xlgm4Vr&t;A|)YoBcV<qR1iUEz{zUtkGi91)twImjkv|_HbVG6H85CoY&_t8%qrn-&>%n1gVP)nXT*laJ#LnPfWuUJH=g_gy}taf#M-a&K0Rrx<0wDkEJGGC%uf--;KHmMvWz<lb*RK|jtp)4(n=KOBi1%ZPmX@E#$jW7jI#Leoc47aZtbq0n47wQI#PSx`$2BA3VWfOOXR#vUmKN+(>Gp<DaxT$#Bd5X=F0M^%}hP!!pp{z9*^8w^d*)TeA9JWymTKYO4A^c;|wWswwr5?yeWWx*sbWB0dpz|4PaTIwbPOr>husg>P^M}+Xdk<E3tctbStxX$|KvYR?a7sitV_w7e`QzH^Qh58sB@MMK`_Uaa&B=9u1E&NW?jrC0@7+`Egf;1s8R$7$nDj>G@sHuT!0MvT<e~cbgzp*@5p0lS0FyDz-6HykU@<6a&qS>&4?;lqIF{z=)6ZQTRp=rhxY5&9KpLRaowq$$59I2pCcXxp+7JAIyyW1n$Xb}YnRG(+`w@=;7k-V-&(!(=UH(X9$vfShAYb7lIq+KqBgVU;GdHB^(HW6GR!ZiSb@*fa`mePV*OTFdD~!L4-94|czaHie7MUtZ=&t+HV2@#pnRmD<o4pSu707i1BvQi%6S=g0LM?C-iUd~6UNb~w93!)_#02P@*R)K21sb^BNL6;?<oz?5n#gsJsB>gp@S0lKDI9}7VP*{Ny9~$+H_~u^(rLrV3P%q)$0+Q;wD9ChaNc)x<{{@-2Pt~?E~KfI)V_05&QMukJBRg*{a=XC0}&q4ff#zhfurT68E84ON}RxBP{M<XH+!xmWkr0T^u;b_=y~n6JwPh}YjvA$?G}4U*Q+S(yrFb4Hnm{NRMjd$cqP!tS2f`0V_v<(3TA~plzMRo`ATnUOfQ{0b>`dTvfU|F4gQ?MIzX>EAEMPe4-*8QSIK5(wxK-+t_@9pV;~^M!;U8<4dGhOvKrwNnraAl9m1?nfDzr%0*EGrwi?_?i?l#7fy2H4DT6v)R#^h;VPiHlagN7Vg-L`1n)k|tdKY7Rpnjw^2$Z2}*aGhHo9?ljQcj}&%1h&h<%nG4-<Yxr%W(V}l(QWRY48M36(22Yd=I`>#~d%^bD<Wq4k7%T%65WndN<Uq@PjQQWOi+DfF0U-%Qd7YxdY9XiTfmMlM!?j6buV0=19~>_?l%`ZPL1l-CRRj$y2u76q90^dR#!GN*L6~B`Gkx5t+N{uLA>5y%-{L2okAx`JwKrMIZUoTG$u<AA|$iPZZslk<_5hbXlB6CV!X4&<V!`&7HAT-u$q@+k?sHnDpCW!I=d<8u}T7G)`Q1feZE9jji7boN9GF{t_huhu7z=vB2mJ+^k(-l;nZz$5JA0;TZNy9cvfN`^sU`$e01M_W*3wQ`L?F{O0;b?Mp_@QFs!n>@i?Z;=ZQzBqngtM3g7oUB?)nxfU41-|)*@z)f{mDTwFhFU1~>i7y2RF4wsE5g{CtVcLi-5%fdmG15KTo)lXr=@pe#ta43CY$r{T0_E8gOZiiP3cBgn0BL5*i7{#-{i?K4HwQgRN*73Ld;1rn9YU+`hJ+gUE&=7#=sb_IafJ>-BR$sep3GQ~rsg2}(H*)+=An7aDLm_rvQt6lVyTm1q-DfT2DLNYe^F^6QOB^<;@)IMB&BeFwk4fIO1J_7GR|*iFdY96&+b%X{B;6Fg401*-KjPBlEAufMS<RU<5hDh)Emp96jtB24CwGMsB=l6sRA<5Rt##wz;TA)PR=pzg2gO!)ullA>+H4AujR+0*5Nanx*YY?AQzkr5K);hr<nJM3$1z7Ekc@>ENL#Z+!&SlkCx0NSDJ>_i3$v1(ULO_pdWl#Pc=lTb$iriUOGS8&r4N-r{y7;rV6_mI6QY@>)8*hhyVZ0+O48Bo<F1)>}Hv4rHN(PP^xyDguPFIZ$LZLxC?(urabr}<Q*9TpWC4}c+Xb=Fzs0iz2G3n`4BhXCydi6M$M@I3+*bsEb-N;ge#D5A6b`(5C3>#+MWXP4z}Dxaw`(#ilY^`xDlcggs?lvs_!aiq)}>?w^7#gO;e$k9Q#x;wfOTF4&LFT6+N=e!O5PrOzn2jt^3*42%IQQZusEepuLDME4Q{q4)x(o7au}v%KXVUKkf6k5fNf`=kX|fn4VzMP!preO$~q8Fx#6@uD_VD_lTyO@`H!e70Tmq`{!D(0M&~%DQG}jurcN9^&&i4FEXTm#rC$3gm&!iaH^b`NYozH)f9(G{?Rx;N_l&SBM^?IsC!P6gcXvIjpGfH<L=gvEQE8o&1(A>eSY=(Y(D6ewUSONxpuXEn^p3S+r0cCMx#vJLV?^-mbZQH!*B`CRF-oW(IwfQ&ghfpLwjwI18Y%UO}ui^TB5hqJKZ8VTl|J78ukMmMgh8?WFJcKj<!0?z%2tauo1l_Y})J!1DCHFbdU7ZW*ipy7EiW&h2KzmOX*KYZ-RoUj~l3(Q95D&3-58?Uy>$8#v~yNI`M%saHU0f0pS7P0oegsi`Vm++M}9|(EENTFXBO8$1XN%jV?<qm0kB95}s&LnwmT{h6Xp^HKA6dSTeN$k}i>5Y_ki?TfAQ_T5idv{5t2rle1BFoIUj(N&>;NGs4`P+|mbf!)%-A&nUCeg+IbKU!LBuMqrHwxpQZB-dWsx|4F*d;U|{vIXxQA5%AkEd%4=3?2Qat*y9}z*JWaES|hoa>mwO|*Y0&OtVrIVp}|4p(cuMnpQqSQ=C^^|+;ta?_lf5PUm0dS^-=HrsII>l7@S=i%qBj<Z!i$}rUp)|!2F_c{DOdhNEL7(fkYrwpP(0J*ejFz1L)&KbaJh0uV2rcPAC~?FqjO#=GI%+glbQ5doc&?4plpzVT$Y2joWTjJ+rFGE7dCX>#ADi;}ilr#@c7s@x`cy;Ve?@1YeIuT84~T))r-!Ha**y$z)bW!7y8KHC>9U%+0Vxh8m^oVqF>S!_NT~5sIuioR4n2OD9&4us{k@3I<SM;gUGmi_L&D%Qft)#oC32-M=ufhOh6)(Q0H6pz$=yje9@%GkInL*qD&spmBLJDo@OVAye}oLZD5K_J;I_m*BQ<PQnzmH*=;muM0vu?%DJ>j^pUrrnxV2XB@|I+#PQt1)ymtG^?&#qVgy})Ou&}ys!y#>x7%*9jH4lp3yjZgqVDVqzI^7)KHz<&LhO*LA)c=imWDT(r|1L7{cgQ5E!y89wAQFvQiM3L$-t5+jv>2EFB@BgWNQ=x0N1VYrm4tWtD`JaO>u!)ZA;3a>W9cUn?9D>9i_2Fncp)bMl^pL;OBUk4N%!8V@gFJPqIIz8!8JPxfp(5p>FA9Z3CoA6S;8xgkTN%k84`be#=(`CMj?f9$QZ!7m!IJZv19trt(;vM{g<WOE?K)h^{lvc}@q;fCrXm`E1C05(K2hz!k1Dc#h1?OLMjvkHi(9xiM8=ca6apd`Cr!4&%y{P)70OtYKv2W7F!UUwpXi3`K<*UUPrlG`ZlRy6ZVb=yQyTJ{yTo?Z)z@7Is%zC<#KACXT!H)sOew|rPkT}*vs38j-;DSivHt1LO1NNY|QlFHwA$=Tb88^tD()EqEup^MFB+-{i1FqbyN*=13*Yfaov9J44kyAzACW+~RqIy664lOXgb%=pje^VvKn;hS%ND4FG#g(=Uhl)*YUTEOS*!YZ}l#*XP%d$WpCT)Gm=skzyW<Llz0qobqxI+S{Ncy!1OV(%XvCnf(nKBBXB5!1_Hj&%W3xgj?qj|^fC9ZtI(>VUZJha)zVpj%sNP?U2QVvJ-rH<3&+o%CnZV20eegx)I3to>XiU9LR)``y9JSu*AkJF0m^*op9aiWr^SU%nlFf8oZ_7a1LHG3pF!hvWNQm#>B5YqFq~c1+j;+$DFRly{rW%SV49{3G;WI3xVlRMBz@ZRKwOKZ%5T&acxQoL(?4oZ$ox8z3+Vq&Q$jCc2!k0tuRkLvo5SE<+S!;SH{fv1^_xSSz%aODQI3L2^y=%i>#aw%#-D#4gRMeo=B`LOjLj<yU4m<+>y}<~Da6mvP)S&kKHz<G71(o2D6=rfG)TyBzzCKSOe3GHl-7M1AXsU}$sD=Au&yreP*dGdD9s44aV}rq<*RIT@Nz!_?B|J2~=(%;9;bbaxG>7=CVzl;Zo39ivXGS553w6@T4yCtqJt>{2#YvRj&6m13E4r6RNFIXRCAv#4BwaApaonrW!AnFXaRS;ZWym6|(3Au@&1CO=V8#%*8bvGRPRyzG*ZQtUN4xqFxbg?QCNJPPDdd30Ll5YIvRa%!Pj@1ed70evFuq0p2=4l19TM3BA{Me9`UY%`{OMSKn~-7|^W<e*sG!^2}zRp^)lDSiYM3Y4J21QjP%gdlPExOTZ9n>EE)R;y!=H_OTxu33j0=+?bC;~3-2;hei<UNR>EfMMi(ld2JJfQXXQ>GEF!Kym{lzZYnCVUi~9EIAnHq)80srkO-EiIR!mN|jJElbAM*?&nJFauj{eCLEA7{1nB$Dlc51fd?uqE{HnH!Z*0^016ZicovFMmFH$>pw=taGPf#|Ux#5KuD9wmb>QDf%u77=!arq-ug4Y%Fo@hjsoS!mCbzl!o<+7m0t>RNIi0ppr@VL3Csz82b#kX#amFkYj7_XBC6vQE-pQ5P%i?<OSTsmi!51z|HTRw}W=U=vk&sQTLx2HhxgY}(K!{L4kj?kbP<x)*iT*NhBnnVq@PP*^BJTi#2_o1M4kyeUX?H%jRC>seY7~vC*M&9hnoz{k!_KPLFDt{AT9L(A#U!`*bn0+<4J0y1*p=U;LpBnLS-OXWKA&+MN8fpiWEv9k5hezGYo$XP3xT01CAFtJYSGRH+`<tN&rYf5%b64>abk%l6j*Trxkpiy#4K7mIk;`kZ>nMRyhl79-<$rJO?2NlhOhyb1$sJ~5VH<{0~M!D7%I=-leo!FXQFU-K=Ub`NHK#U2aUNJ0HbCwqY(+<2z6X49g+EuX{rK_U8uxV%%l|7kRT`kvoH`OA`=QlGNDki3xDLK3)2V=1(e7rNkcG(jDiLc1PBHokby7&0N65*h8^QjA;E9BLFEM6rr2}?ZIF6O=+H4#26XDNjno*gBolW6`#-!9wmLcw@9g&p-*bnIDB9*3?Si-f!aAh_nob(g5A=4c^2L5KC*kcra!vHzV#{~Zsp$}|hLOCLh`8@Id`ZvF?|K$u(?aWIlMBWb6*&0DJqA@)j5zN{U<hYhP=cReOyBaYWd&ccClB_^^Le*;HWnE3^R7&yx-pE?K-2QGJD+oM%1lnE8sFisaRYHBvzYmv+LGq<0=xoC%Bl|RT3s@@DwG=25|ZRD58Bm|?sd?BG`XG}bP$Nm#H#XXQXqh%7%s?-6JcWXA12URU2zKWb1nC}bcdN=4_kNn7K{!wm})PLE}gxBSXTSfAb77oD8d^=V9Rfl?oAMe*ZI8LR=-;u69;<FJ=RZrsZDw2)~<Ev+C1$w%1W3I;hyu0b++5Hm@2b|2ugC0-`F%^=?TRXi;;(wt;cR|v;duKnJA%lnuNC>Up?C&Yj799h{8cC2Aw8!8PH$rP^mj}Fl=vIvaVI$+>8uG6^PhAY?%j1PTM|XaiN9a(BSThzx)5hRLfyh5SZQ8P4Ogbl<zBv`pO0t01^lYw9MrTHV7ypTB{KItS##W93L!7z!g(4K+zNIv;Vr_<VR;^gec{E;qUR@kDU|m%3)Y#l>W<(ebpGjsQRSH@?t2J@vML*)s9-NX1Y(GD<f~Y1%20^vmIxT``XP&Yw_Hg^~LcI<BpWsjkc1>3UBO!nrL3cM^g=Q&W)0BMk=AQcgdr1mNJ&dd$Zqf(%{T(^QJ(f9Yx&O6~-<#JTjEWT?nedJx-n*qH{Ney~>mlWRJI~bs>BcHd0z4eCK%VUs%<Q=2`mhC(kBW53)gPCcLTBUg)AVJ@_+<f15?*JNLGOXN9jd)}%B~!5XX5Qwcl|#Ck8nRLTNzG>sZFju%kzPPz0WMN%vas`QST3j<8Yf{j=$OL2ndqnaQEN1*?p{ot2e*$!k*Ocx`_cV()n<|#0bGUXpU?|3?4!br|tJwV&l?UwAqds~ZJNq7|25b<&1u0MwUgclMRS&5<QP^W~4dA|^1=vG7iGWNb`Di6Ejb=nD~>LRGC*Srf1WH2z$HAw$?L@yN56n0vaURqjo_KG@s+Np37ilT&(btzPIS1yh0uH5j{T(%k<`RkRcj7~v__g7d~a?3AGeTSM|`u#Kq8ZOU@C_JkYqPz#vTxR#A#RxtvqcR;RexX6}@$!MbwQEn)kqFD2t2oE@cW!!r$;HG>U3tLC&3Mp<h!M?@O6;dXjQSF`WT91T0S}CjjQSNmb*TT0PTc<V7f2d+#na0ySaQzKox#)Z+sOpdCR(!uktL-x0MR8RE9Y0waV)r^)VDM_k|^?@kmJrUiAiEGbBu`z<SLV=)X3pe>3gk}aQ(33?}il2q-697L9J9AQqo7Xv+Bc!wvty|EeSppS7v8D>{t*zW|yIa?6~K<=CNM)?(88{O2)H%-%7qLAmGZ&@YEgNjQ67l;&PvOxWBp*IMaOB3oH_x@yhW9Dg@J`+Hff)zj8>-#!BxV9`TL+so+|atRoj8+U2mK;)4G=+0f?jXXwxroux_o55ejY&?cSAT^JZuA4I?>0~iB&t=?Ep(>!p8X<-lgLYfp<XrMhzr5sp3ktLOmu!4oKxjb{?1NV!JDrM8u*&jd#9mnGkc7i@@-u$e<Jkr1aVCX@OTA>M`NnX-kB(D1h<=;p!BNw3mBctFX<30JLl_1uYtC7&$^=pfkaym}!BExeG%y6Itzf$Y5@e+PDdh3H<KLO8tcHV1=Cba{|`N){VoJTK7b|~h-gwRF?urNu<>q_J*rAnNKZv=jbC^1JUX-^_I7u*eU5#<H65nH4ls9}9fs<QNjdbqmxRtg+os#=CPlI9zTQFv37u!eN%;eRlZS|)OdrMf*C8@_Ve#UZ$`1<W(P@nvX=T+{CwwD5aya9a&>C&gV3?0taF&VDEW5XWewR=&W!35|So;NLKIjP%L}_*s*vORn+{Gt_mZN$PRuz^V}u0z&(O44RE!VPQuWrm3dvSX5zZ_pLOSgXt5lA#6`j3Kwh)2I@EC6H!5KwgTP@`w;E3hu%T}b=L+$eeTB+aDJn1W1);WL^x_wgK;CvhM0qHFBe9LLN}>5!Rm`|6EUp8C1-QiazHVZtA#XBg8imn?jG{%j3}JOz*RADknS-rik^kj1(hR$!-ZtE-T|Yz&Dfx^s6;XG0^lOtW#N`VW?jy&wh2Js`fe{x5Fo2?i%o9#=)cJ~N}C5da06huUifN;X4jJved`C_2u~KqV%PRw{q?Bvq~_7V*|Q2MHDU9v*i;=ru*X|_tN0pFNx<zuB@C;Fsuu<;MsmiZ5l#K~>L||SK1Z}Bj%Jt4RM$RaSUH;HByHQi%^>;MDs7)`MUya(D)bc_L^>lW6Np>H$LN{UUS9zfrO9(Ub~L&0j45w_){R*WRN%z6qyh`+WW_SxbTU6ZNPDoBWSt^nPK>23LF^U5OQhf{cQ3k(jf@X$4nQi^#G#W*Z#@YI@7q&Yb#t$^nTX3=>v*Y;_fDezu*ch^2Ff{J^i8O;dgscFSot!=pO&8$D*1wujjF@W%BqhP`AYi-Bz>Y<^S7L);slE<wwEbM^CVfMHY^_B8Y_^qW>E9p{`Jv(Sj>Pk-=>%<b;hC(ewYhSXj-p`(od?@g&J%R{BR(fC#O`zDoKHzIilIWr}FXlSnyWy$!XxdxtkVk*|f!fER!pGGjSYVKWd~4cwAuDp7fO#hv8++NkLew_^)e1NT}sJsuz)XlqDuU=ty-kd(*>7**k37G|Qio8>PM#ttS_}>cQaJDYLlfoTO%b@Cwehqbat$Ky{#b6VdBh3a)R1GuW?hsYMvWwZ6{Rb;|A=y&o<Wqib7$iBr#a%kkhK;xZvn)_T9>Qg3gt@KLdV>4e~o>9SB(lcg|9*{8(s4NPuwUAM}Y=?C&U#t6OrMd_Tdyak%FA?3*z7MN@tK@IWrY{o>L2W52Gr4vTG7ZI93$DRj14siHizLlW$3+0-Y*gdftbfz>E$8pP)n1jWXFat6NtqHR&HW9Y`gw_y0%CI2U9pg~<cFVOjCTq|537u@7qEg_qpuXM0CIUNcuZn^su!`gVExz8Vrig>Z4*?bQ!(|i{VqXv=mba{pO$bBse5484%b3;}&ZYsT`Os!5wf-u`F4+>y&e5@|m$!M%ocGL-0DS<y6$FhlYsl*|)*f_5xt*f|4f5p7n!-liJK7}7bnaBL%2!w!sXqFxn$YQU^b8DCQGVC08`g>TfPHxD{~|R8&PvT!(>H;IljNmexuKr%uZ9>$Ht=P2mLd0um%vSM{z#nR)^f14HdpMD&d}dL%%SzzI7qxKkN-))ZCv&Q5Uop9XmOegolBdc0HFeAnm~&`ASRl6|9K_e0IPhg)b_Mt90DCC+aph(waKY@L~apPv?38K=mpOxSBMB?&SU|_^tKry&+)nCWpMZfGl2!7=~mHJS?v@G_aJ;bqX1puWrSXqJQ>yKCp}A!<Mzwk6mv#UKVaE=(^Z0%c5#^lc^z3^ceJU&g&U-9QfpD}s{BZ5D!incwv&||WD%!m(#t723{^M5gcbSXqGz@-r;=CSt+rSt+yMtIi_ZjVJ47aa9?J7|D&T&4559e}J9idyjscBfPq?N#)j!yR={Q9#4Su>%0@P;gPcVl+2P$ji<W3#%+yHNAz}c*w-%<^5TdZVGN5&&82#rUT`q*#@vF~*8Dm7R5Z7ScOiqOkIRFo{E?<ef-A=#rs@g8I2b2XoR$6HHJA$q-RQ`{eih0VTIb&q-N8?v{67^i#nTrj3%@l(u7d<Y71fl(VC)bFrP<-Kw_K#v-i>%aR|bVAufW}l}A_N7i|_`+W6fc2qlN~a4Z_(T_kB&#b$x}oS5-`^Nk_TQjBIx-;1#x!}V)#X|Z1yQo;rc&97iV8l3C+ZOYzz<juU$7hm4MO5Q%V3oc$t_=t<zThsD1)`O8<Yx1KX9hQHY0}|HRy{E@U{o|1i0MZ<^j11+Xu_ggryCBk82kGet1@~;yPbj#{RhceP(#?Q&O*N$}tZoTdlfsuMYXQI+=(5UQk%)lYwe;kj{px$TzZ2^Ydm>5(5qZW*<hK&+eMlIRW)RrUsY~5#nOb;(|%&A52KlW7IG0S%qYEOS}!G`Z{!6YWvNY#aHEJZc?MHDbUTIN9H2yXdVKpStDxwKoTWL%ux-Vawz;b<FP`iv6-11Qh$h$vd}mKJTEUNfq)Vp9VR5lxvD^Z#z&>D_)`Gd4w!~;XOyNGYDB&i4%aMF_Y_1)qWz9Vkd65xBpJP#Fnn<O+w;^!vzIeonBH2B#Q`ZmG~|emx+#LWJ|o6H53>)>*WdrbuZ+d9gZWhnLX#Wrnv$@w|NsAWy?t2#3z{J7sxAL61UXX`Bw)~B@7?|&-KVpy!6MU}${UBionoW_TnhiS>byDcWKbl%b<yLyyA>}BG3(Afzukt60-y0T?a+tHvDg~Ty>$qo$8BAt>b71W=G((2)-UZ1nJWGe+JZ9d8a(OC*=5%47z9z`rrhqv=-x?VD4LMYXpRYflV~jM>54F3J8^YojXm+5%^DuwpLB0Jn_N0}&n7XhdlA&3inf2LE#OBmzH8`sdmj@}z|PIB{BcPmL9DsWTP^bA1V(C;Etn1*aU*<3Blzrx>@kIX(=ppXut%%m&O<aMuP{EuqE?w5{!M;B1Q?1RQkoBS)a_+9&83CNxJ1%c|0GcW0TQ@c53=&?iBvfe&lTcLB~Q|==~x;(kUdYCk|v;4@hV%)SNb+nh%NUu0@c&m;Qh#a66j-Ph;Nk#e71!*_i+0nvJz=0+<7Amp9YJGvmnTYKdfd6{E|5`X|ryNJ3L5-|85G%u-dt`1FIE9<8phAD5ub~i;gl(BO?$y(nq?LZPt0aoNSq*>bTYzFWNFrYe&LyL!6OmvxH!gK16nO*ze_}+u~@@7wE+HB)iIDHZ_1>qbqXc^|B|(i{1mhe}EI(21?RZwW#n^D0u!>I+K&mq-`M9rh&hr$<H41IR?>LJeFgHPac<4NxZaExF|%dALj2>sSwjIt2?2<Glp-wq~TC~o4YztD#ixj5%|~<)G1xr!YG07AbK4*OJyI2BO?>}K?WciJ9{l!BY(T50EwZ~vr8Z2hz74{Vh>ngjMelah}w7at&I$0c}5bc-q8L=Cu?XtPo~4)PA=(s>LeGrIzpPvY6%{WP2^lU@FArr?$F2~z49p^%h%Qi=72!HMvCUjM=zj#%9FrdRt!~$<eQRB)5<O<G8V%s^5;&Sl%YB5`Cs7jm)Mil$qKqHySnz6Qq$Ja;S7&}1CtQU0j}W&>E{i!;*T7B1OvxDJNQjQD{)jdQ$q<&M&6i)tAHXflI2;&a{pbY{Bjr3AaM`95f`MbHYpNFLh>w{GNVU->{dbdiaJd_S>zzfdvKuQ3Dau*<nr2DkXIq&*60L+i@pM1{Ag%4lT@b(xwVez!hw@=E#^6eQRywa!{M671BbzpKH+xoLl9v=p#*UqfF9nH5}v$|2c`2az3z@xPYrh2%z%g_l@FC4cN<u<A%Hkmdq2`;ftbLDsJlig##=wa%qAmX7wBJc1^8nm?O@0Y63Yfxb+-JI9%5wgp|mbx%z6_VUh@P(J{IzAyO>CfFj3T-VQ1CVMr+YDzsH+!I9@AU!r76F4#)dxp3KN&?e_pZm>rU{oq(}Spf6IG6D+1u#oVFV^9mU+NxHDcUd&xAG&x0cD~{3Rh&}HW;OIKggHF@O+?QY<|3%oHZ<rGg0BIU1Yzq}zWBIZ18ast5j{HrflAPZ{A`V3f{K;HfC2JkU=@d?tHba0DAor|P6r&%PIjix-ozSMdbg$UiT2>2_3J2>^)57YZBg7R63Hb!?$~i9~6@0Y$sp164q>-4@pH)OO47nTqCb@-yTE^Z8gokYi?G&B0>@?J&Ndi#?y`exk-W-T*zftfsO`8QXb`@++70X`L%{}OxfIFB_-V@-Gkt+vQ=&-IzwpvvcrY}CedZjj~pXyUfUw0-T2x}wAw4c%wQwkC8IC@Rx+<n(5xR0WzIdtdrx0YEhyF1lpzy6k-GYxHU5XyPRwcZ#llpsepWxt^1LB?6n6M$r9-%8%u()3Hp72@P{g{Hkyp$|?hT#0=yp$WH^t?r4lTIDEAhS;A>46KGQso-4{17Rtg<}865#L792q_ltuqjDZWb5SR*eMvS%0TK1Z?x3XNvn$b&U!J#hR6(ST0Gcrx==Pz4&g3;9p@uz>G(gTD2TQue=X{{1ug84GFB6^b{g(7-RVCn`rOgUeMPYnG!=`HlsV|Ki>#bH_-!co_zbScp8&XTI2_J%M{`=2uB!<GCOz0va3#ih<i0{Y!#Z5!7JrGsa?++x<34eBz(wHZ4yeL`m!RD-6e*<8CtJqnSTiO<6UQ&!*%K)1!DxoQ5kd>mb&_J-PzX9e&XuQS))dE+||AoY!BvH^aRgcXNX;mN^8Woc$&rCy)P*J%t&o+H<AKhXm{V4kAqbDRXCE#TpZGdhvxu+k>$cQ1sAggk1MSu%sBjFfO2ouxrG0~>;slT8|wd}U1PP>7~Oba%_zZXQ+V-|H;(yz->l7{~LkCMcq(3S^AbRFz;lz{@U`*ByK=$j${qO?5{jr7QplLi5Bkmb(nbmy=zJp8qvNtnVg-K|8+Ra@QIAt*PZ3Qi}X2l1Sd8(acJP>!uyAfDkMiK$*L#DNR913ZQJ36bDEH%BlGD{J><bLXS%de_Q@&=9hyWP+Lb=REmjdmbP?e|jfKGLgyFxX-(DCqN~Jy-hgGzJ<!PX7J$EjMY3;XVg7Fdz2^xqpKk9B_KiqkCs3VVAI_tAHh9XZ1c?YdB5_Uh@c8#y_9fANiz2loQ;eF*C{JIku&u#DWTJS3?PrqmSn>Sp_6LxUhL}*bB9u9Krg45T7N;zj;2N}NukAlPImKrHp>UFZz@>-Jk_i8n<ABu3Yx)vn5!+Nkl{vPN;#a(uTHsAS6p+jgD9tFaZDq|o`R*gcBH2lQB3Oe*^af)BV@Me${=o32?JHNB?w+C$tmxd!d-_%(+3a$-^YA~M&_g>$vF%rz{Q2b-G_$Jlp6>@D}SHYWq|K(**O~Gq3BXzdK~Cx7St=0V$}@*S0ixE&k<n52&WxcmZ(BIFJt1x&hBB`X(e%CT)3$^j#}NMS?M!EjO!EF7|5KDu+)`yb$stuW&>WhU|M%^YFbdOzHlE<zI!7xZRz|qgE%jTGQd+ZFyGD@B@3MeVWXbSr3q_Pp?`iZbBst3n25+K#l};3ZP|3IBWjwSrywt}F2Ofun+fz{t3#NA$Hf*A7(=Vny>zqjf_8nU=<T4%SyKI#2#CJ8;QanbawXg7X&b>I^O1wF9ub8_HzDf%QymT~^yU2Ax^DnmIZILGXa{q$z~EHP7NHms`JCP;8A<I`HG&JRs<J*{ya^RM-!p>%KjMB|Xbw=ki&~DU6pg`UW#y(|hG^^M6k#NQ#hSe?`#+D$v81*L2XrgzIw|?k2+$wR%F6c&9{4?hfG7i{&SQ)!=02fejEN<{;o;Kh-2|YzcVF|^*Fa-0x0V7?P*sL@j87x$V%$g$+oV!y7f~<};S|i5^w*CjB_fX;OP{5kZ$YJ5K=ruCrx5?j*KvM4@-qKLg+4|)v}SwRvB~e$0^>(Z;b^Q}uTfFWW_PI1u`7U%BjpO)+QqSI#~}eJL4^4q#|1^<-uoKZooGvJiYWNpRbk7?Y+h^3Mv`GLJ0CF8ndDwN6I&O+*?5wbHVux#n?fJ3OI=>7N*&~`J_iAotili;6Fmd+;IJI*0DDAn0ZTEaOHWn=uYsoQ1ZyGunL}nz18mD0LSG~`k7n9+awiS{3iH^|r_IkwJTDt1-nSc)f70yUwvx;c@&4R8Kb!Vh)r`YF9*zv4!w~`d#(k=Mck)!KkRw)zAb58bx@x%YTr3i=_@j2y4cekLCZoP;`nyY3@8ml6)k_&V)%uKWzX~n>S7K+#G$}}%O<>!Up6t>89#wM~Ekoj(35i~1j+^HsBKAHc4IUHtNZO3tHA%GqF(64U*0Dt99Q4lYG6rsA3|`eZ^q*t|kn<{xVH_W2w1{dC`s|emRL`$oQqfsKdAy+8BTmR8dRjy0#PTe{P&HC32)zmyxWN+AROr+ak=~=CSHC!HFGCbAMRy-JjKl%QGv`d9A2f<7Zx1Z{rWTG}uh+Pj38pYOqq4kXtmS~9P1n*-+lW3GEaFez<cFy>q-mr?2s?W@f^gH(S#{J-8P?}(scVZKt4&rN!9IWI4{G$#Nw-dchIoT5L>y2%rkMF68n&|-)-)=TyYSX0unJG{6QsySi9}5bWaj3#)@VoQjRpw_UM*G?_Y|>tq4U@scx}~4Yai|FkQN<{`GmZ4sj5MSRjn0&>CFP?3@vq7KmZ;%H1D|WB$ak|)IwkBX*R)wzEUKZ4Z`UOH~=<h(zY}|;~A*XLL4p;nrg^pDRl9!C{$t2aF+^jLo&C;Bk18)Li6)ng2XdnTfXS5x{W0&ve#t1O}(sug@6RZTJ<02@O9x?tld6Dxh1=F-jJKZ0#gA$oNmnIv>E-NG81#afiYVJbmsY~5X;n1->VeRr$GW$z3_EXZ!JIODZ%M6KRbB<;xK?@a`2clf0Bc+BKIX32-e#Ivkvp)lha7dDR#;puDMk}ZgVjgTN<~v=~fZNWJt+R*{=8A4r^Z4H!^;+1;NDX+#_c|rbA5<se2Hj?UQK(s-6Nz&nS?;J^!J~2+*7X4oa%u(NOuqbA#QDtbQEFF9@ipmI6;rY?NH@T9RZVe%+hdN@bYOKLS46s-0Kdky1L}N$V|Tu1K?nGDjn~VX#aY$KzJUq#t~w-BSGEH?opH+-5JTy2@-T8WrDjZ~)rI0HR4!BLFN$bRKt)YEQZX<hs^Fy4IX=5=ftn=vK7kDa7VGB~k=xQlcLCMi3Efxd<@R3Op>HT!dYj+HE3gXG~SCsc-v=OmPT1D>rHdHq&3n7#K?{^0d6K8eIv#wGA=hBx9ohy|<(h#B!Cduaz-@ssKm5M$|i*0}T>RWb)z88m)x*eqM{^$14lExle~OvdF{<Hg^il+A`;&y827ybf+I=M-~#GINQLdJR4wvoFiT2E#6Ym7VPe8s5qMPt-aDBq52o_+S5M*c|<1Gs{O>CixmW=PmnFvRVNXtNeOloI=ok3Bt^SQK*YyfafX^l{Z4M6Rahzo^T<1->a43>t%+>bc{B)s$Dax0(8r~<Z5b!cTgB6ox+BOm2xdfbmaf>SqhFx))rJ;-`e;Mz5Av8Umh`%W@X7tn=*{}?)kyf70$@~3WS~Q2OL`$EA6g*EAyLFdgX5@4cN!C%H#|`%Czui3okJ(F0&siKM3$}63m?ZA^9{mV!5xSti(qyvZs#ap)Vc7?=3@P<7>IA78EmQaX|336zlCkn6kNpp6YXrTR#MiDnh!e(L>WXUn{ieoE`!(#i~o6dTj^Tn<nwIIvBB;Y78lb3jaD%lLKaaPymc10UE!;Rrq!imqqU%@OXG+T9EYXY-3U2Z(D_tH&C)%=(I}2d=ENrstk>RzYr>gaqE=*~(HHoW5GkG4p-FuN_|?EboD`W25xb8&aY%arFQT`zPH6;3rxd3@EY8v=<yb{B9g|z8ahrqAY;O*U&-++KO-}){bhx!MMgBPflW)3|)W*`OWtL2x28OkF5Gm8b)}p|Oz_FFxXD%TxfiSB8RP<38>7@2nwql<I<HEdP6>p#5Y9mC17o~_be->@il)r4=V%Hc(G6WZ!dygGC6x)buGvHqq2*t)!9-0ogCZyNGUm#uwdG@HEkJw$Eb{DD;PJ89)>foMC4gFJ1fjGsF?!v?bjQ%?KAmqo~a**N7J+AA@cpjj?3jWNS?R66`uNgauv#e2PsT8zqyLTgnXa2s)c$Wq7Fbmp12L+c3^}2kWMC^6>mxK6lC-0nB9_hgWf>6R7I5;GG%*Z1#S<tC#Gqn;bq7>hkgAC9vNT9I3?OcnEurFL0NmTucY_3Wjp%~N<%vykaGBRHyz|K|Z0e-wTLfC4X)d;7W9<`>_`EBJP6N-Apo9GEJu!AiJYYl{=o-jsXw0u$C`_MZ<=LQ*c`b|kQv4U#6<(jfjyjc0})KP1!C1SNEepyK^q5>aFK8gIi^ngbGblLU^^iD4<ktWp_Gh?rn2npj_8mkHNrxBc`T>UVJL=Ua*vYg1qOd`a}7ce=q?Z&OMw3uwmJq230rjV<LwWS=ZE#=tYz5*KV!(QIIT~VWm$VV*Z)M-J;#3$2c7xIfaga?Uu#GjB1w@4FFAOcL@PCpCE=qX-?TY5aAfa7?_aK}bEUI3tU%^uXuyQA00uEI+auxv+rO?n^$EQ`^U8`(+W2}9z^8rD}ZjVr8m<(+pOBhO@{AhG<kIR!gE?f>7tR<Zs)sQg8<Fs$hrCr=&0X>;hlZQ_QXibdZOmHs@miI4hx_%}2Pv+F)926f)^jSWh(@s>K8t21asZ1q8Ykrozj^c<(D1|<u#|EfsV`pU4f*o74e36rzvo~!R^$#HnXH&ixKLrw&8^--ff`HL01+`qVT3W~&(y!_!{2t!bVEN`%QA-6WBz$3D3BEQB7gJ>bsDZuV8)!ph9;}iS~>Ev%hhXX+;7}kht%nw3MD)=dYj2D!zfVd8Mxkkp?bm%7OD9}v8|8StwV;vJzVNVCQuqPU|P#;!^Cy#OL`gh9eSl#=>W4-0QAuNYH(^h=k*YtfYSg&THse=smCa!#m0)l=x3FL(WdJsi5OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<2ntgOQ0>-Qn$5vTFq)3%ad%Xh^iy#OBfuI5bF#|aRLIa|S${-SnsA!|<upW~HGqkKb*XF3>c1~puR6`ZZ7QePzc71&#j!M{#e@4%rr56gz6rOBzww_5_$E<751`002X2y<8rN8hhT=^$UjB0iqGo85ut2aT)tZWs#Kx|bJk?Q~sXW7z)kh2wG4Q$Cy0ocHV7TAhJU%D^4iRewQIsqC>C-*dgyJn7Ij2fb|>rP_mbv&E-Gvwn~jboXD+Prg>YxI;CqjK({k>hL~|A!TZ@>Uf=VK2xaufWvxLZDorED(XLG8h}M<TuME<W%X8u65pl`1<vWz2qfIy_%5!S7RSy`N)*+rJo>+(#9$Ft1Ct{>>D<zLSDwl2v4om_E4BOb;`LJt5lKAh%U^rOH;MFOvn5jX*8UrRG7^-%anfg+jBSFt1m~M%Cyf+Z;se#!kNV?%*7JPu$Ey|6{TiaMY)d05`(d}m9YBL!=3fs@)%TxwTybw14&M}_r9ul8z0eaIa5HMoXb%}#B&-7Em*TqzLKMxFS~&lb$dK+dL_%tdW;{W?~YqcODNQqQmfEdS{}K#ix=H&JnC-3lGsc|^gwK<)|*YglUaGnQX$CegdMyuCW>1A?5VqXY-hR~{IU8f6FV$FFk|{mGXuNiO~`t;`_1JG==(g+J1&kHSI<qa+?3u4OS{QYGm)4LL1cyWOdcxBAd7H|qXzMp;|Ix`Oz*D+ZKWX3^vsNRF}Ac`sPz2)_V7c0cgw=d_lP7NrOkw>a>@`p_5c^_nckxbJs{?LA7+QzP-TW3OLm-+A^IUs?=p1nR3ibjnmis7)Oa*6ilSJNwCz)9Xq+g~yK!dd#Zkv}iY*x@ES+wc0*&SlNfaL@KHg4L2IRX^5=dHhS?zLfN^ex+g!z7Rc2TR#y!E_<Bk%f|d7wF^G}vH+6&?UEU_iIFn0wW84rs)|h#l6R@SiBu=%*TnMt^d7PnI6BL|BO+IlepH{|QfoUqk;?<v5z3s#L-<i!UywE;x7t1+u=V3Q(MDox0HFiwA_b;K99ba%!oqRI60hmLabf8Cx6|39+Q<nY^89pg1jf@Np^t140BC&9d1*Le?&rEd~-KvW4nEtpNIH29`}@hahb5QtmJr8kkHcLUANBLJUhL8g%5GpppgX(SSsc1@+lqX#B(x^(o2GBtfIk-lG$w!0^mrSdOG7Bza+IltAfiyb|P4<OzC6u+u3=;OC<}a6?hdwa;WwbYMzbce9r1EN2*|bsEc^*4w5rEpzvB8JBauI@36;+pw(5GR<XOw{h6jm%ClgSj*aWx0`8<VHw7>jMF%*>8r7ZZ<k@rZ5U&D(=OH<zBuD9hp~)doW`*2YK_af>>P)4w{@HDa<*msD=5Zv1V!$&mbZ&_n%*w{o3qYccCm~zt@{iC9T*c?vtaL`@nOL<rZ2{>-vANutHL_ngboTpje9=84e&swg)$%G!WC`3Xu#xUPG6u#SO5ctuRrm;Nt@2ndXyKc)d(<DJwoRmeeU&x79f-`LJJl;&;SE>I^u;8yoGQ7I4%q${7b<a#eyme0$p!`e^S-`{<{Q8V`#*`P2;)_lYwE$O}K2++QwO|VT*Z}udw>>O}u7I#E9MXa=Xjj?RHKtB9};shnyr94wfY2sM))-81`Oi@+6K|uPDb-LlrgJ5@YpnWI0OI1q|%S&_S<s4#nX$S8c<<xawxjryp8X_VHg=reRw<yC=_|pN2h7GM44<YKGf)-PGxZdbPo7_eh%L=*fU$XtXg*4_lU_s+3ex^(Pv{716(ltT?ubfQCBuDy!ICN30zGgslGm6TKSFS+`ju=eO$2b%m)&<K<E@>nu&~y4>W1o;{l0IF&>lf3X}tuN8ChM>pxFtOg8d4izZSLkG<eQQt?)(OA;jFU~XXTyGhSR*uH0IhB5bB+YE<cirZ8im@D)qq9B>ex;&-8?WqG&^oPWL5~sSAdrP$aI`Ub4$V~hF7Lt=YBVpA2$V68l4r**->#2LN2yfx%^b(HwlIL;rON3{<J!K5W(er;FhK&-|3N_M=Ij^4nrqqQKU8QC@R7m(8zoF^I7kNydsb=$wPJ);pO+<AHB521Qc)eF(n;$*eUj1Kgd7<J{;BatvNLuv_K2d2U1N-rYeGD-gl4xJHBTB3)5>A5)pdfdjo<Kl)>?`1o2prBbFp!HFMf=Tb2{i->uoAS5LTnY0v{GMTQlwbbnNUscJ}`_4nV;F#(rZ0+eu&!XPAU7zc{1>sn^A2>t@Z$`LZxfscXwMzDVZPIm!G0$;=BY=dGz4-x?0fs95QJnPO5@?N{#ZM!omKE|QY3&2v87&A^uY;Z(0W;AY}b8HZCd7ag-s>z<Wkl66T{{`0~oCcTI)d^#rYDZ=qKNe~hh#Xk{6ajH`(yZ5G_XU^NJ+OeuRr}<fl7oQpSQ5+S+(PJdPDeTNFQ~#{yfB$y>{xi{RjsEsGxr^BS+iEP`q_wTn?%|(2b#k(;`K=gvN_ruS;#Z7>|6$>YZ&AGGOP~LIr++BkmGS38)laAT6OPu|if9~-r?x6Ahx5UnuP*R&geMiGI<0*{8ZQ@7e)7|E)sTm-i%N2Rh2%-&bTf(w$Tv%IF4q&3t6^PTU|Hvko*qcW=jZb=H7sjvVrF&DQpN0;SX~Xv8pCLpF{d1q0Ky3<V3*6;0}j*R;<7AX-U0;=?%gg5f(0sw<yXGq*NkIHrs7S8APhZ#x-O6nPP3GajS7-=z8D4aAQ~k-4v~`UB2^@dG1s<E_+?pEMHd%WIom(6Q2}|=s>qmo!I0pzOkeWN9L5;)p^yZDqDO9kh<w9AP@vcz`u9yatQf3u+xOw7P7q02H0$}$Fo}D)yHjh1U3;ffmgs<#e!CN<_><789JAI5idXJgv&6&jlzf#E4}-*-7U`>ytZ7nJUyC{8wkax%C->*1&r5a+&r?e4ODG!a-!sXc9ba{XYc?+4V>$^fahrmoOo(`1$yNCY(p8mAK1GRNl7lrg5msTC!%C?fg$qEm?_9=J_NZ^e(8Od%-hO<<em>MT!wvYqD@xxfeW&#4)BhA58<~y9G%npmUoUxy1POid5=J6JW7EKJnuhk0CCivUO*TF{G)x#!K**&Oj=n;Nwy)3}3;jnvA(tt`$e^!=2^p4*i~=EUKp|(KF<1tP2&g5y89JblwFbvsw6>uG&T=z0Ee9GzD95eSxI7?43^z<5ghoaN2@7^FGXxk#VYnK`Feh^36T1<ZsGBhcl>rN%=b(|t0s-n9&uT76pjEU&qfNTdqVi37BxS=7B)~vnASfVuE87d>imelEuh&eoo8{Qljf<6P*~;u@QCh#OqC{RZhfAu;EvYa>HeAUUMo5O4-it6<QBDXHinUf05pUXEMH+l{M4tf&7mT~st1l|5zy>WuRS1;mZkMQ{@VH`y6bD~NtP;?#*01uWZ{PR*d0%}s9M6n%c8zKFa!es@*;=nUU(eUx3gcBIhu9Lwu*D_S0aFPH{%ewekcc=m91TUp0Yj%8WL3AfAx9h&k@HorqMd-%nDslqZv?UMwg_|FgdD$`M%g0YR^+0I{P#*GFLEgA)qh(uF+J0x-s2vPNQh+tvL3$yIis7GSTFv=r?~vrOHQ%nZ&mF6N;Utoj_<YCV^sVCdyI<GvejJY=dcWr@zG(zBLg#_<AWfs4C}zR4!fupobI&7G7PoDG|na)Tlb-H!o$Mx;fM?rRM0~6aKQ~VXqm#{ZVY4)@)EE?0wHFgDsbRlEo)#y3O<yOF%Kx@&_EBa0}nWOG8`HoCO$G69+>M7@$j%<JX6AQp-LKiM+!UrMy0COfmO4^laYmw#xH#~+4-ir&5<NI!ci+t6#>C=gt2B=wWoxb8;S~dZRPVMktp^0SlyraMx~+xLxm;Zv=}7yBB}fThCUQegcb5^#u4z3n_ddfAjnHd&k@ivTltfakd39nPNtJj)r;=mqZz~hX|f#k!#_-md&euMQbjrsG1wa*aG--BXa_)0)CLp_)D^K#T#%JtAV6ss4XmMIP(lk1uuH7B`i6z;MtD%Q7Lve{;%*JSa+OtHWENACKQ$DR=0kBOx#yqiywrPgRc&P%nUOOxOwOEA5Tw9U1N4jO5O%M=+O#1FEMr@KZJL!jXJyL8Bd7qbra)*RyIJ#5^e*?}H(MAbk5z=#Xm6b>Oc9=^{HIw~zRKs-`_jqJJ+qo1kYz;mP{=p<-i$9N5#6(w`Xb5K=6aGDDy@-hE;d%i<t8b$e7Q30r*Dt!K}JYy7j2<JER~hsWpme+v1^^Ja_nI0`4PZTwF+DLlG!H6;f!$<lsbo5CUCB?2b{X76c#JOWCQ>d6aa%T03<+2CX$GRa>1y|J5)qVlF3iyqu3}(Q#7X#Vn!JQ0|Njs5CjMSDJM!F@AO&o_KpNI1cSo}39u?M6?8pP(1+VIK_HTXgiXT0O@{*LvM84Cg3sd31;bcCXFF;i)}8GSxHeKE+K7(CM>HJ;|JYc~CRF~hmu7VSjD+PG<C6v(*;_|S@qZ`N7}Ieoxqv9>kvMDwBE2YS0L)E_0p!?B=*<Mvph6D!S!Ou7z_uNK^*gaF0%lJh(c-2<n{WzI!d?YQp=#YYY#@W!*<i2ET!K-*z@2A9m|d~bEiSfN!qCLPT3v**-mG$ilnj7x3kNpFPLki1e_~nH;>jCCKNV5=pv$8$(nq34c!`AM&1ntY(VJb@KQO&R({ha<+?L6(330j{`9dY2N~BPE3tUGgdneg^P2@H+ds@LG9T;(uIIHwPwVYn;gnl7xK+NQ37@5g1v(`BwR#Zp)Y?p$55B77z;9%py&t6uB9gtcsJx7eqpmEagwUwKLK=0U9J|J?1YuGRxCkeGt*@UDHl3bqJMr>PT`=+rxWExapmz+>60Iw_6ze`(Y0x=5QtgdfyMufmnQYajSQARooke5W8f3(HHAc{16C*&yIw#`1wnk-mRkq+e*F2Ph(-WnmvGFW5+*Gw3veJK9)2p%6I-@m*9G{(9HQcU4Ukzzv28gh8a^*EfxMj@>td{-WU<Kz?F9hsj7#q5fgY_CnC6A|!r)r991h_Rn({zA$FoW=mCl&IG!SfdFolIX<pa6qV0hUYfaS4Sw+;pxADiHZs)?766(XuUV?h33(JMk>ZcGi|ax>(r5hJcG?VLAzJb&K|Ajw~?R+?*vpF8PwuW$b~TAByV$=prw(&z(wx~J7ywWnX*)5#!y`gBa@}BD0K8!MF}ZyxNHi*XgMw?K$00KHxlCYrUbxdH$(f3VngsNac~)30t^(LjFMXnT(p6%lmt&TO8t6<*Btut6Jyei>h_#d#m_7#P$+Uo6Oz3#FRVH<bfxn;{;Bn0<4UYS9f?>x_%YH5T8PW$oKl@PGG7yk0G&Rd4o?Sj3WY$m?}>OyIUr#&zIMuFgyNBpdI$r`ETOx2Gj`QHRPUCN7D4-g7^;<+M6Daq3PD+IhlfnK4vPRFM89qpkKoERlHY3fOJTIjjqgj6SUL8Rj3EXJ)rGJ?=84W*m^xx}$)8+2JtJ^!7fopGFEw$HXhH_6Gn6@>h_`s^PSifs?Gy(d!Towdyclve0(bmTz<3lOtEIZQCqOUZl^^t5ky*3&zNmABicIyrs7b08kFtXbuCKGd(G!Xk*6BF$3yc-9W<X-s4J5qID37}z*zU;6vokOxnR?Emk=D=i)>G~&_{w~fq`Ug{R`$C7KR)dG87n`UV_(D#cLUayQm&-Hu?JWREdK+>nTIQY;kk(lkLHx4)e~>#Hw3{>LKSw7eN>swzykdMh^uVGlwIJ<qyV(ULKl)hIHUd8_vpHgLOj91Rchg3mTDU!xVVZrvaQ63^c9im<)#%pHi%5*IZk~DVC2)ODk)QN*xI>s3%$yZd}^H8`}F^uX>__4HU896jhjPpB!Ou=;^6XM7lKr^5pR9ZaAA)9xggrth?#oIntdJ(*Z65WkQarPA=c<xJfAc(O+%FPFL1TTFq{qila8qfnOT~>k1g;Bh;2EM7IJt7vhR9<0AShhc~iS;U*cv0IzFi_zNfHMMI&Q<3q9oO5&7|2o`x@pOeCB{sYPSsK_Z~C8Pbj0C9tupfS!RLrcES5@-YbU<oX0mCbTtkhdPav9m0(ItMojU(Mfy{XQ1fb0!=XsGFzG=2xBnyvKRjAow5ElQ`$!05Xk~Y9lx}`V-xZWB}ReAhP~DZenqYdP&s*JAmDGL)SH`L6cfVQ7e8YXmXN>SEV#`TL_GRYM}`_70*sA!(xoxed@-vkBg|t%ZgIr|MOxj^lmd<t(|I+D>brl$P0W?^)X4<f&8IIn>)7oA`0r>0;|E_j89Wd)@0&NJSu9-}fxG5Y14G2msDTA}W$a2Wl3l$PHvE=o)seUc+=uS|G>aiY2q2T^ga)%{lWQ)S)X$Uuidx|c1o^Jqz?aovlWacPMtbcX2Fc1#O`8Ju215)H%{CWwm+*w$Qx4i`8hQGZd<B6|v<&<IGAK(}!?f^>vMstET%rv^Rr7~F|1;@Xe{GTUqhT7!;0^p4PfN}l4~jpLVIX_~B5UIVqYJn;vl8@$oMX-$gNhpZeAM{?l9`X!$GH)3+d$7bTfeH6>7V#wP?f?3WTMWCt7W;_zDBlZRL1eka#sfV8Jx7}71OB2Pq}Aeque#P(_zw|IeF5Y&1gUoc0U?ac0USdrVtDe(y%kPRdU!#1`w(DZUBV9IFJFJA?<GjE;TbsEiGZEism*XLK|uiVJ4wCL`B!oDhnYntV%PnOdizDxnT5CCA>n`C3&H7>w>DqVQeT&zxIWGUk7a2xD`V66%J7dJ^6ALAgpzMNrOS&%9l|7@3uh1=|NNRzGl#;X59(1rCE&>!obxd;=ZRQ(W6G;9;ltA@IIA&Tj=p{R$z{0dcpdI_evgWe_{72P^es*PZ?KiU`Un{btoUK&;EuX!Wti-!H_g{pOc-06@<jL!dm{g$cG|XZ|s#)qHUjkIwDEcVG1(sYv02TjMOW=63kd7@e4-D*Y{vv$(4Xy)L*CWOQdG4zB{g#NzlJSfa&U{i)P`2p~jQpY}mSV?P=%KNs{Ort&$SP&LvMKAialk_<Qs?C54=Ku2aH(S0dpe9t^$ML3^0ijvaXul~o4>jx1?yV)(0UuJHBC<BO7u1fZ52d4QmkTAn0TeH9XxuO^;B*243K({GV4k7#t0kQQa++G&c?8YXtfXUGWtOXjw&+6|+;yc(yqK)L3nz!P*svNl$3V${MY8nY!qCj}r@;%Dr(;fd7Z742t44KQ-dG>bV-Sh46GI2*uik`M~IW8*|&i>h`FU6}xBZm?cG)oY9ZKeGKJB0o86OQ9ZnXCXnuVsj&$6j&>_eWWPz8}Odw%QUg^1bqv!g7Lw4?1VSNn0tLTMJ`NfZ7~Xc+r4h}K>7(5LExMKt}{qe#d`J}IJ+W3s9B4YoV_w>g`B)b?P${ja>d4sgu{sfEomnjPUEJ%!UQS0D4|vzF=24Z)8M&)sG$Q4Q8)9#P6m`R!FRlw85g4RX9sn6A)0M5OaKZA4k6v4i)ZSO{hC`}ZHlvI)P@yp`9o*6*!71G_Hf&mo6jA{O@FdObYge_5t&W*hD5c<B`)Msncu>fZ8rZ?qzj}O`S{)oq?H-^xJ{Dp=}`uWB7`yTRU86gGpgU>^~a6;t3>#g`o8J@m1l7w9Yy9NNC-i6H`~x&t5@)UAtib^L7Wk{Y?KrE+)HiZ9pp@_Nn{W3Muouu20({Hm@r4wt3%!Xu5DbFP$%`o)aB2liC86J(uCLGO*&@S1=-bs_bG5A+f<^j?GXxZI_w-WR4~TzV-n|2pl!FrOIO%R=oIDUoohh}t*TumhlJe%LJhZ}6-cwN3#$AU+DLw=y@OYe7@JZs_8nNy(+UG-*p{-EvcK$v;5YXC@ZJ$@1O=j1M4?k#o=wy^Az1Qo>nsE>s@i9qt3M7gQ%3{+v!ingKTLGWgunPlUItQe&&VCire;3nV!)Tv#A$nF3-%{MOAe@HwF|2I81_HJ@(`UvfRxszSS*6>yFkqEcQd6D1avAW{bO@R;3_fY9GH<ecl@MAHEOZOU+ZaVU_Vpziz35A#zrv(PcoFzB95XD!2(}=5I2}m4TfCi>EMLv0{tTObWEV#c4%&Y$5|Q%p)^DX_BDQPu?18`BPU(33&0-Hj{IL<^$Y(W=v9V#q)L-%njYZ<4w`yD3y;8&grGJ7FN@Ok$$^v*EOG`X+n0NZ`w*OLDN(X6XOBEcqH85jQ}3D>OP{x5cU~lP&@RYgl5?V#5Ln({%zSuXj@U*?$XOA*;KF(%vl(2oTwyzpGZPHEw_XKMrZDOo)g3hbH*SB{4+Xu{gcpHaWxhrd4%1U&)>_cfS=)%#wUmvq2<{+;6i;;!y0oshDqo|(F7;ZsYYOvB_HZ@KvA><=diX1p&oOHc<DDXROC7iB5>G54=xdx2PR1yC!75tz>kL6zs}X9XZwO77a~p4UZ(0Q#L7=NNbGi~Bv<ilzh`UMS#Shmu6WAalPQaAuwXqz~)|>^AR6E4RVrBe=Y6mc}*1U>{$Qsx!ma(=Zyj}qp;_^;;VZ>_OhZ>(nmhm{S%(G@P@Z4Q!5IVAh;($31F}Ejc-_lI(NTWZM>%=pp83A=UlcvT>cFq6<PFfeC3oNlBXrC!v$jO=8e}C21iaJ8d0KXg}18Dsf>2qvrH@N7~c$Y~17>?;<uGCb~fQy-T4r0mAd1WV4>ivh8>A%s<BnMykN3|wh&6G+-M{%)q@npOhQN{p)fna4=ir@vp1BEno%7wQJ*E;(mdO>`Y&t1s@A%h%lys#7lBB3G}7zU$Bw#FhYHr5wIE-=kI@=v+lA>zU)V_^WD#$3?#c%fG(4`>Qv?x*!@A_1jDgI4^N3Gl6)dSmkR=#M_M3!f3ReJ+(s5&%+LOC5u5b3LC$W7^;9LYhLjYeQVZ(4&x!4QeSizUFPZ2ylJXf)O$Mz{&Acm46PeU)ldq;witm4~?jMikDzWSrIsD<$NS^Syz0WsfZwlBa#l+1Cp;@x)`?+qWycvU<YZ_D&)L=-AIUoe)2WwahVy)u@U4YiCsdoK$@-|gFd4pi5E#@29D8$r7l5JTogDf9_UL?D3V}{-29ZY^Zn4mBxsp^EDxCwqd+1sd%UDG4@f!W3D#TIO6Vn*Y9<QgG;?9d1kcsa^-p_9E>Lz3n^G;GK;R`RpbGHk2-E?#;W{&vcwNrL%_yTG&R!&to9V14<+c&xj`hsqp*P4;m6UZ4(m=g-<vQE5)}Jf0<Bxcwuh_XWh(TD7Hz$|^Q$k_B`KjI&%p?v<zSkW&36=9%K4{f|=<lGKya~?KgYERVJEe<htoGY-$d&-MEXxGItIRCRsH=$B(IG(BgB5|N?N5{&=&qW%I7NLU<1ktkVtBg|5q3)d6Y&lD0zUTn7Hdm@Apbo^;6gQXyOo%ed@woWhJM{{SiW4%$oB;k+Vrf?2G~L!N$#U)maY`jTJA+1(@2db3zSpshPg#g9>pzTr>KBAE++Y6y+9G`n3(Zaqz^oKK4X2sXZ?k)Gap5oAI##OoJqeMc(6K4U{g+d<Tez{;~*_boXdeVyHj;Gx$U71NsHrJ8&vn-3`gZM@Q5n45i5Fz%RbY*0dXj@TIR*Z9}xaPJFZ?`xriHm0CSHUF{gw7oOl`oKGv$E%1XRGNDCG;7HNWaK)r5mp=nC6&Gbbqy2{ILmr3f%qn-srx0rXrff8zzw2&V={a&z`5R;tbpFAZtwQe05=|}%`)ZrpkzJ_}!q38oi4W<q>mKKVNWU+pXLoeOT$@WP?QAj-F2RieT$uA7y4Q&B{WbiEIDV(p_5Q@gQL3aowecQEQPoI<JcH};m%MhqC!{ut4a=l(h4<}>4{AeG8Y$ecx=7Y~Vr(;l*l?Lr|dQ2}e{&Q`_n=SAJ-{d6c#+oJTr#L<={~6&}k#2h6itK*($5?QOJ;sm)8T=uh2yZ)h3<M7sO#(~$mXZ5Bi&hG#MB-o8>G4ryYhwiwypw_Qw_1!g)gj-$^wRv-Vp(12)jet(XA_f+$n=dor9>F%AWWg~2PLNvymQ$_|AmJ&TyF}EyM*@TW!}9gvCLFT<=XxN9tGp)mA`PegQlMqY}RF}D{B#FklZ8^@*SJ#810j{*9+%)t$F)kroD`jyuGZi<DSwL9gAka$md$)=l;00F*elzMCO=6v)irpLDr^u(zsld&t_PuAsj`4#WZuNLCmyKm_5r*us4k2-4O4+Nhrc^H3%cWwE3S-s?`Gy@V+G79ke#qr~)_`oGHEtFR_w2#Z+vG4alpBfT|1zx!b=`l#A|Hm1GJQ=~fC;&~M&N=5`MtK?sQQm8rUQ6$$>RaQWgEGhxIkT>5K4sF*kg9QaICjQU8E1Dr;&wQ*NL<_qGN=TqpS<hcOg+pj17eH&-rLNfiI$`NHs#tM~V0-OkF-&cxpR*VetS(j@9{bebIS&Fm}+NYj~H(uK;>~ZeT8V$z(t5>>N{f0P~eMk}px{T{X;hwta+FNTJU{%V{tSfg2Pz5cS-AJSK@Iu?Wh0F3b40+hkCDa~wt84FP=a4HiL_;ugUL|hfH#{GM<3;GF7}*mK#w6Ofc;od$&d}o#NX$=T3X30^*YIW)<(LCBJ))1O4%$g2)uR%hutg?HisXMM)EM{`;2wUP4@($5B&0e*Tsze5#yUp_*{Pt8C>M#EyofZEf{R@wfolgH*I#}HO4bRq#a#P_F?QmxZK&>S(80{){FsSP&d0$IpHw|!$q-OZfEQ2UT^OeF<6z-CE;fWt@e<rz8LC{ECKB6XQrNN`E}WpANypvxg=xd)Cb~GwS?=ceU$ZIaB_%MCc0M*wi(=mZ2ehd$TZj_UdtZG6zQhc-R8}D~0lDd{&5#pznn;mtUOtgs%N004(Uc)(=;`}vQ%I5y`ke||a_F%6PJ1d}-QEtJ++m>Od&acX!645brmbcTGWtlTT6Q{aI)|o1_z16jKVoO+#M@z-Z0_!{NZ};N$Tknji86GHUgIU>$7~)`(0wpqYP=Ek<Qe~jrZN<tjSSc0z%pSqOY8bnzyx=uJAwqGKv)MAcSQ7w2+32G8!`uGit-ut5uaG#=X9xZL%FEi>AOKctbLKS<oZCoc40$0tHP|NI0_1~6cocqp~9ir68Kf*Fo;n_x3p8Hw|N@0ALIZGUYxM&ItcOeij>Rknp(lE0<jduws6)`xnYY=u5Ct1i`X4YijI>R?Lq`ifjFuaXu6txPHn|&jcJ+ffCcU7n;yiOP`hmTw%44igxZ|qJk2O)3IYPCj3cbFjjrqiVtftH>^AsYAfpFlL&PsL?Nt;6-q7tR;euz7G9IXxD0cp_!r??;Kz|zUk}m?ts@3}hsC69EFH%VPSEj@E5|MSq4BM}-15BvD_L#mJFlwLKAHbW>06v9{nW$3`^eeJIyX^amll(CXQ30w#rUjOD1V;<aRclZ1_(EXdoKLi5Qe&z#;N8tXNnY_|qtE}J;dy)m8`s|ifJq+OPTFvJ(enz|oUSjhGZ!?abP@62k_@gRM79&$e(ta5QB5xI(qlW>Q&dg~6x^rB*Z&12B|Q82I;{rl;a{#ta+zr+??<OdnrY_TP!jll-ZktOVEmR|^8hRp(HXN{oR)19I8NJ~yE(eiwOWn~buLivp)CgMrNT#`IW{?W@NXtzPkp8o8tB-je=)b*95K&GE-e5yWwcU_p(+&nQWdiLr`25mt2ci3^;$>QQ@RS*gGnWuQYy>W80E1l10Yg)$aQsi<FV9+-ZxX|Uf@gn5H$0g_?|W$oGw{GAp$7cgQCNl&Hr49ReCmJ)sX7-rqePd*^GX^F_8BrHg)(e!rq0_CHHCG`FUlYmXks^H#BW@QtJhcKvs{Al*&C#@<;K2&$n1%9>!o|#1P^r@7*k7>+mdBoph2kW1WVYQ_b%EOK3F8IK2>PM{V4HG(;srsIMp49*1e`)kF&3>9$pM^h0ZZ!fiXeDm)sOqMnQ7WtWS)p9VF6jMD1iiJk=$|DU*DF#tL;RE|(m5+1~&py_}t1aPfh2itjl+N~U2^PnhXfKZyjGZEXz@FyD_!+SVQr!^Ph`9A^}Go%<1P5#T#nQOBP2NAan#HGmm8Q(?2LF`ho?xVL|Kekt!k2VgS$Y1jFY)D&-0UmN{(tC{a*fqZ=DGqbbfs}K+%vetIAWsN_d|6IYvF4Qq0w}yG#Xm$Q2Pzm2<w7}m6i=+aQJSn<ghRolaTK42<yDG)gI~|GvE`~1YvDBpS})IOFP`z_Ge(6WiEDI|_<7H5Ry;M&f38P5ty#vxS&S+v=Gh2tFmv)Ix5GwKHYlBBNy?~Xx2WUSVOdLVvh?Ty#At>8zC{TOh6&<sR*Ip30EGt14IU*%5lna!jfsM{*oUordhN9S=pbtbvKk=EA&R+ejxoMY;rnISN+^iHZE08VB6LASL7+6A6YHRrb1M>YFd=XXjz457toT)L#SNLW$FHRd%kOK^^$DkdhifPzFaNJJ=~6g9`pAcNXUEwED`S~|-YXkI>EcBHx6w?XiV`vefm!B*V^jRxFP-7Runb0`yz5iDP#gUI0jssyYD|yl&<A@704#xLKaD^7JWFq?=L^tV1-L%yn5R*}q4>+K;?gCrwTnmxV=1-gJj3^F&og`B3p{--{=ZXC!(BX96PQtXVu15q*Sd}ZS~sn@BvWf~jZwmg%&qgUDX&2CB6tOfh5&uTFpR7-K87F^#iuwMR=c;*CO=dNr;huaZ{Q|Zy%ga;8+rVvFF)rZa>*NdH<8c8fc73{woQc`)&9j7HiW%?0n3Y=P*I543agr~llMu-5X0LIC>%heqbKExBuMUw=zlOuY-K<>YLu=%K7v1V#iE~u9<ypG3cwjHF%?}w7msrOYBh$3tT633p_lijldY05{0c!2as)4h2M-@jz0iazc7Y7o`!AVwCZpFF>Vqw6uWr)Jo-S@bYl#yuA9J?x>K!53)2#Bqd{al%FyZUwPgW?j^Fdp|Wv)$&8iN}<TB=h+9DF9%6At#3i6TIE`ceXTb<-uIWtr7uB*28g6l%aTI<igWH%1=p(wJDuyWq6(Iob0t7kquc8x_*le^AO#&tbM^Um;NX!Ue>a;@8|qH18O53=T}o^Olo4aEJiuZmWoHnGAV4Ln?>b>Dl<owkaPoGZk+Ui6*wAsZTl`Ek7lz(_s%S<|I52&{2=hJ05lsAUTmiBS)Dz{rM?3njgXRIy>2NNi^T+@$pJBXXZ%!Byi?32&jNO`5RBn<OlKC*ay@99o6tO;?UNjV4hqLn2ViAj~xS<nPK3b3*DB1?Y+|ZuzTCe$%o@*&oBIw0V<O!m0Y3=i)wNA2-U&}am{+d<C#PR(JdNWUkiXquOuMz&0x&d^34F<vm(+qbH#w@lM-N&E8cE&=PF*52Ix_5^3VvyX&_^HvaR|3s6Pt<IJ*!ij&^Xta$3M<Az+x~hDM{7>Y5SNL9>(xpgknrd0q_ZJH<%JYy*wWZ2P<5;m)1Kl&De{5FZO2lEiPvonMaNYNF4#67OlF`|;dj#S-k05JXke_ry<0?KT*QLA7$2L>zy``t2H9@?{|ikQi@iEIgPW%pl<^T{sS;ag~s4SQhtCKF`cPO03Wo8xPb?CDB8-LP`LDgcKv;4|_tdY=Wo^4JR2ynHa05&!?nok=_(jKllpkhE|tZbV*~jB@uqx9wtsvmyP4X|33+*`k<)8B_F+mM5wQimQ}gDU0J#Gfl%_JK*yJYfLrGR#;%Z=IYWaD%W5PLnrNGIkImyLHnA4IO$5GNiJ;a>c|k+wDKTkRD3D`|_vI67yUIIn@z>ifL6tgysE{0h8q<-~tC3-bfiO`5<?xDikn;fpiLE4y!A>K3Lo>jFdjLii<YdKc-eDwNrYDY%hB`FXg$6&l6CO080+}`)BPEp4Cx-2@9LuD(T#x-f9Q_i&*uhAPd{;?Iu8tvg6lXX`2KmpDjKs-mOj+;=UVT2|AwBF|F~cR%c&3aytmDG!*9}arIw-G&8%V(SGAG|~2)rGsq_50lP!+!4@@eeC?V5vi?VuMy`&evKCtjBi`eNlXI65uw>J-zfr;xG3h5;7KRs;U7q_L{iRA{7e23Lxe1dU1h<Qdy-re38wNk3vkxyDv02HF@ZRW+fRasSsf%eDs0<}+AEYJzKdf6BUG#87iZ>cR>3gsBW~7OroD4qlZ^QMAz!yDW(yfL_D#z!rh6D;4{Xx1iIN{she|5|KG(D7iArH-2mAC`EtZ{|iEWH%7PSb%CM}uoa5up|nXtp=`ri`gVh}f<OtB7!SNXAtnEVHFn{Cj+}<|(+!4_3+K?VCpK>q-5?lAUg}M~RFE1@EWA`lW3Efn_YP*vHJjn8i^F1r6L`%D%`jnvKUmRkL+nG#GA*v*sl0?1a2C-;_v&#zZeoCRph%WES1ubwp;a;L0|^Z8j6Vbr;M;G*tbgZ9xwoKp?mWcvg&Vw#1*!QW4iFV`h^`HTcRe(XVqTFPhll#np;~)=CjM)8Wb^s3k6tRuQ28JmTF7UtNM|3p<+cy83y2cHtn)|r`EY`B?v^l7g`yN!o1ZGa^<xPwXDrm7MmCVnx*y*_&2L1wV>of`U37DK7|Z2MX)n9V7Bmo^nCN_S`Z*d*Zi;c?khF?WSy&;jLP>*q0eyyY$UZMz;h3fMoOC__aD}10$KLYc?{WrLXMZ-3`|3CVj9hqc0mzuecxJiIWlcUFK=k3ZYq^4(oQD2{xtnlDsn3|Z+`!Vl%9(JGg4Lmw3=b*^8sM!Jj36f)U49^i%jCOz0Sdc-dUrQ9`v3$Cm<dG5ydCM%2gVeI`&Fqo#|0sSs1$rXNP|TbBkotr@~uL-%>bAh--sKTPTB;P5vH9ij;LYQZcRKvCk1Qr7@G17DSh;DSJm)WUEuB<%>gM-@*CqY2HCAze;5W@nBkKfD3hV6r*RKb_GwMB3D)OXz7_}Ronu;CV|cvmLs4r79zNa#(-rQ-2HQ^$Ux<KlEjPBZT%`Zly2ZJK&y$Hut%?hOij}nT%A3N-_yIcU#u8!*zxgyc_9`^!@?_vVs5zgfee>oAybNulJa=h})9Tn=>VU@tp(p1x13VeyRk*Z8m{R)iN54VxO}`0Uw2;2DAnZH_5UZIEOCsql-lm*;MILPIfHbAc5sU8V7gKxTNlh$oU7nM}*B;uKeDS(3z-6|E?=xr5oBJB{PuS!FjZmbGQVc=~=8My!XNIdqN)pPfS#fY0PQpOkiq409vv`w#=BJHo$37!0b9O4!+b{+fNdQ)$q1iiPp86xXuD!OO|8DSrjZRLSfME(%Thq1fKkgV|%Y}U$FGEkOIt6EjjKquJ^YvnAE%tp`-4dsnij1U14JLjz)e6|P1U$tl2tfF*<Y>jS<ufITh<*=@CKKHfpiKMcZxAXi_i^;RVI~`a{QaA(Z=qFZxSC}MiiUH;g8xwmN=3BpRCT9Lwg47D1R*DHQZ{~SpQ?orMBvC1yyK`r5E7n0KEp1B8pd?+^n<}$8?Gv1Dtl$60eIO6+pxi0De5*rwAZ3Q$f-O}^k}g=pg$WAkg@<T##%Q_5*DC7r^ptNEH+OR2$by2+rUCMaX9>^rfp9hP2Nzk=F@a4m&XR?QhL}_J|=be^1tS#el$@+2uLvn#+6d9iCoReb^B+P24mTF=qLuXk<%$8;aZSz*ZLR+62-y?8WI5iUO}`9RMBY;Q!V}I-&wDGMg!gdNqY@%<1D1auAC8P;15YnmaF<9U+BMf$ORC)Qz*-9D3F;husM2w?z;WS0ck!r5JWW~LdwhyyC=~YtSaX|PJwP4iob?|l^2@r9WS%)nK7~HB%>T?+n(*kpea{HbSy_=ci6G^7>>QE*U*w+kjZW{wFn3*1`%R+aul$Lln_=@p~28fh%3Wwqg^35wrDKS#R35CU>f<6(uq;dc7J(ga`By~ufI9YwNE5=M+E1zmWbqktixRS{3O}RHy=62VLGsK?I%AVZAw-`GfF1ewN4|X?nmW5vydy&TT7n!!0SHdBV~MShbw|9+QLaH>AK1L4O~#Z`<YMRc!Z8(1ndC&1;bb?>5&R{{FDsjb0w`ulIJ}Vv6X?FZ3?;U$N!u)ay^F9hrOI$2U-aBR8ug{Uh!?cCIjRfr<@`RPxV?rq<gBtGt`uVFz57D^}VMtKQvUNk$!9l=M40fN-8t252%tZo-z8!eGjJw4!u?p#Lsl%rfOgCZAg>gd{gKZyerIYZ1v(73e=K!d4}|n;-`dPyeTzCAq)X<_$z#Fqke-Vv?m|fXpaaW9V0qXV;ys<z>Rcq0L~FgRSLnd?y`c$Ex|TN^}h8i4@;qEx9$~U1sjj+_gF6a#a;^jIPy6Rf}e9)sPwt2eX!Ly+y4cuJ$V1du{b`ca$0)@ny)2wXtQ%s=xqJf!H{v6x2>1<MQ*rsn5?a_q*oh^!;4=@Ii5Hz;+(^+3g*FSFm#@{{?F>$|9Ipc$6k@Z4YN2hdl88zU{XeN&OF-X6A;Drb%%=4q|0*$`)?cW9x^*S?sb^Z7PJs8$<BQB1p4NM?R28CF)=nazqQSP!>3X$9?sanv$@Vka?FBRgr~Xqjn~?(qxNwYde19H^DQuU2@WdeoX&lhBa{CTA^iey#~)?D_UNjwS3e3d35Xo8-G<7oysp&mBg#)kRXU(yR#R>j)eQFwiea9wYZPMTIYu-so|8feh5Nn^?IO=_cf!|Oh(Z5+y8wf{PGu?CC=C_`9D!i{Fmt{VeIsYGAApEpm*;93CB@>!oHbt-KrK*7Wrq7tL8u53G!^1~{BMiygxHe3ir?nV`ZkInd>4V?y{(!d;sqxRRg=RcFP);&b`lHZ&i!iiotP5wh6q$+gOxm!RnqR_$<~yA$9qG}4m#r{r};{EoiReYR=u7AK{v3clA0}DVAlS22J|I*+kfGWHNgZhJO;vHCeWLt;FRH^Jb{Z9-$;zS+q6mAdM2F;>PnzP^xVO_3s4rrZ(C}zerwI012P7lh<oiTos*$#VHKd!|L~vrUp47oq}6<oh~UV7kAaCe_|rrW2PA*qlw%Y-DiVQM%bSSj#*zA*cpmO~5eW&<3x}Q~H)^JU0f1iG<-w@+6^s8a)zj1I!t6gWPLgdyUvV(#wN~)zF`-;KOHsXxbl@9ykd=909<CIGdldG_VhOTq;5Fa7QRFjutx|R>-1VZpKNS0mzmJ>O6C_D(Q;J6s4g%2h(?qUh2g$u4B`@UIwdW_IQZ`F3r*t0W%Z4}kK7^wNLJEBr-R!c)PY~cXqD!lQg4~WJH@2GZcn_|fM+>D{jrcW3*~Vw~{#6X+1`~xG6su7tI(d5_{%zv5oT4MC^72RpmxHPVN0~GjDS5;|`B|o;xeB%}&hpMEKw}k9Dch=ik1ZcV_v3@uGRLrXd|@MYqZb1)4^j9%d8%zJZNW3qi0)@L`M^dk7jyX#fe?1Qs`g-~G9$ohLK4*&0VoKj<%MWlTh42erNjrzCBSC*6;c=0*sM5RuRHY|PCG<$mF%J|mdKoof4X;dqA=QM&@ci{KlLqquhMY=dA0+1$EY)C=<d2Jq^AFLa;<9|aCq!aOCF3np)$j?GeSOW!t<yH(wldd8wR%>qbRRmoP>Q@fnIGB43B`rIy$0eEC_}cff+%KJaJ8Fev8h?FP}ivoS=wKmbr_&zVD3&jWX^($ZKPfWC$!wE~$>FkZgnCSa-qZojx4HKC#OAE9m+{O>92gy0g!EL$35mD2q@p7TWtt++m@*UNJ(R<Y$2UJ3ZH9X9P+oO|{n)md<k|&*usO;gCxDW-?S^knOChLHV@BHZCc2D`~XTKNQI((boh<SG1TGg<gxVlkX_)+cOQ^gT;fvgWWDbmo`aE@2%a;C;RMf8a`I*PZMh6OWZ}#xMWPsV(Pc3VW%W`2QEE|kjF`Kwcu~)S$C$>2F4F7&nE-ZSpNi>*`$^}NR^|16M@k!D8IjhU0g)MF@XVOFxXJ@pE2QwP(!bkkDr=ACww1JmF;y~lH22sErZ3?vIuQt{0R%MC0Gtdv?Tvl+dVC_&{dPDPK!4+gicC`PHD!aCq%yHMeNdmT}N>okBP{$e!uDqal-8UC0ZwGiD8j<l8JGBIw}-vmWoB|sI1UJy1FGoq{8V9qoG+~+$Ut*-h})l(Yq{S*iDe#r(uJpAGkNf_^qS&tA6Lxv2aC$hI2LvxLsflL7aZyH>RRqC+N!WhYFTK6Xkk#A(;C<LQ@v1Aur8Z=mPHglsj`XsR_OhkHb)QuU90eS%~H3bZ)#LK&AuGqP8H;SJYyGY*1*+@dhi}1X&gVI`9*{xr}A2fF*M}7lS%v`X?S%>j#~b=d6(^BuEB~+s~l;e2VVpuNNO89m|?s&eK<U<XO`G=Ou1sp0t<QJqzCI$JyB=a^)Xd7N|1SFMK3-qUV!*NkX((WW`p3<NA{L$n8mN+=D<Zqbw7DB|IC2xj8ijZL?9-q96hyu`f=X8mHVUtpZ)WaN0MeHauFy(hxPdh)A;b@S0t2WDLY@&E+*UVV-8D3Uwxsq<Yo-@Wp2m?JsgNIgFHcgxAm(GBC&Khv_-j%Yu+g_sxF0bHd^y4b7JbUstVb(I@Dl@az0@YNQ<InwqBKnvbGL-(wQ?MDi{B5Pyhg8)tGY`x#g^-LcsQhyBVb;y$-VIStY|<#7-l+!AH0J0?SD^g?^>(1BL<1Ur4gdbSiM@@cyU(i>-YxEHC~Z?X`@1+1ksDh<^|;;1X6-zU3)ko5>J(<$#K<^+rdNas5x##Rt>3G3%TOi?>WKL`lzS_P^+->0>=s@<`IvuZmrchtlOuYV?;hVd?Fr|~W<;$Ncr3JQm+FN_66nNHkI%A5cRSTEp9!$yDxal#0NFWT^k7D|{y>X6p}LZswyE)s=e8Jz-J000586b`$dn&EPvV$0tk*=Lhyrivkt4Qj~V*EC~zP^^q_-z2pZp<##skpYYZVDX6qgBWo82(9o)J9bbczm?l04O0Ub#Z}Leldjh&o=N1_lt3DZ2g__pOH0=y+t$7%#f$uA%x9jIx(-|TtRuSO571?>^Qq7)xHQ#gJf1B=f1`5L10xSagje$T*~<@P@70;!p=_{;P@y*G!FQ0G^ugv5Jcm6RP5F3<9Q)bZpru-ruT13r1H!Oi`I!M_?lY6LOsByEix^<HOH6wuX_=-Z%R${cvwpBU6`FxLhY7}rYp8!0To51eslI*L&>*MA-rit<pX{)9gV%IIv_IYybxOtq<I^omv(@+|Lt%fZfdG+S3sFK)3pukN_bNIJaFm3eivf$uK)17?xujNH(#=K_#pVfR0_mBEG0f2gnjLSti-2sz+gDt|e7DNL?CmR6F$^LzA04O1=jGS`fA<p+40(mqKO|yPjPbio*=IGZGqML{mkenghr#7jGKo>=Lqs}7AR4&g{C|M-xeo>o{A!H9f@7?x`s(F~kh&CK49h#HJaqojNhxV55vzsw$ev&7+Rj%_MgUwR>9`|S(!2vCkCueqaXHc*6_4tYJ27u8u|tvLZxQl{;xSLuS^}rv`e80)4u!IMg9{qzx1I`1Jpj`=%?sDHs-ICT`dX84s=UvI{k3k5DhNoSmp&@)vMk{3O}&zyA`xZ~NYJLwbjjEsI(wp*M^Uc`iH%u|ufJHp?5y>dnzG%JmXmEChXLnkJmOq_r~N==KYhMS6l28~0491*BRGr(seGsKPd7`2z+4d@M2Kthe?qdUF>!><CUO^<W&+Kw2?g#V71yMIU>ledX*yOV*Za2~_ot?@Ag;2Wk^fnbM;B{frY>!%Mur!N0~(pNC`h3_H0;B&3ubs(Pk122#h$5o`jXUBhlz-5i3G1j%lUDOW_LQg1O%KIg2_j@vGdPbI=q}tgHNVbDu^K12JpfZ9JU27SSO`vqlP+a5jq_4@iX(YaS^y*U3dq*L!7~7&<XLn0y#D|SR3~5<KE3I&6btxPGZo_fm^>0qPOT;EgVODr~i6lJXXOR$ZdBDpw&{1MrLPVut=2_BGgKaPj&H$UEqcyu3?*sFUXUwgi6xk-b9K@r{xlr16pnfi^4@Y5wfj>IOv!G+Pk(~h~WU?1lG&|oe{FZ8Tl<;DsiX5Tqpd@kt@YL1aju2)Et2q?I5XIiWmE*Yqm2Ylm0Zm>syTXEL*v9mS^ipstyu)bNxcLGzXdXvf0Xwwd_zjsx<a<2TqA~RE;S42qUTgw+qwCsM7TAh6=`&%`D~g&V9JmK165b#(sgjsRis))_ugL)6o3&%WPn_k3TK36p0R0G!e#rR=SUU%N2H;kxY8)D}aO>;6U#vO;P;+Y=(}V>CbTiwxPOe3x+L-EfdN(gNlmWS}J}lfM@RCyte*hHy&G~q%uHJCv#v`ls~6r9`QVpOtb2#MJWs>WX1doLl0SpSZ-7h0W#QoiO2KaxDIa;JimP*khC6X8y_lY{l8NH4s%ZWXd>~>IxrrNYt9D2M>hGQn+D8n3o3zxxNKMoLpiVnt2EOEXO1*C4yLylTq$ohPv@EiBtakpbt*Yz)&n)5^hWh9u{;XAD6qiDZR_ed>zM_gf72)|%)rDXp^Xs%XpheY8484X!o~U}zMrR5(^TvXLJy*vseprgTgO`3s8c0hEyh;&TDixV<T?vfBQjJz>{qEkdyoIR1RSITu3u490ru4K;re3Cw(4Vmt+haZl?5{fsmH)`rR%Sr0736~q6BWJ_D~(p1mwtOX8L1jcDoRc$TD)9Dc~6b94kBR7&!)zf5i1G9a42-m1k>n|La+$>Q$eyResRB?;YCYz;HPZu9gj%)oaR>p=dUi!`C9vT=F`W$Z;omDZr$Z+>&Kuxk}j(U@ZKgF2?@lkBC%<k7H={y<I3_AMLOX2KhQSY?iLswO_2H&idLwup=ijInWioyjT3;#u8{7oeAOR^+k!m53<t*gxpUrt}P1|@&^d*;Hb^pbA6fM!WL=?of;ILh3cP$xEsnv5QVX-ng6n^qdqw{V-hM6@7M9L01E(vz;%zg<qYWy7Cb=T=<!L6AA`QT8=c-cSJN#PoSwnN6G}pbhzeC<Lfv~V3REs2sI2nH=8ztyE3x;IRNpMBQANbH*#x3RYJv?~w=Qg+R|c|4>jdH%35@+HU6va|G)9a}6a&`oV|Zl9YrrOk_4~Lcqog)X98)v>l-d2rUXTyptE{p8wtk1?Byl2j$>7tnc(TzHhqI4FD(NKyi)#+KPj+7~HT@G9pTX)U2VBF}ZOD=)<;g$G!ab|b?HcHPHl9o$j=V%TdwSH#w6%kp<L;<Us}Dgg9F*M=4<o!>fzpOlEWmXx(LmrT#bDFJuWpD!S|qwKM!q_3%y2wbsjBCEyme;n%WxX9vhD&fK+xq?I#lh}HG=L#aapW)6;Zj}W&G!BnZsp~lkz`%8tiDc=#3H^#FDXnmTl0AbEHq@oLF8Od48sJuktcma<G@y#;fTV8^#41*p-VHr12A6Mg<fv(0H%qXD(PYE^f*jN12X2!r29TStbRu1+E$p>)dWpLVh7P18X3l0CKLps1ZPOeZat)Ojl?w+3pQYK<-$2M@Zjhv^g?;3E@a~&*K5;@bCWWK-*92a+#5GMIJ}vmdsx#o@F7nRve{hh`$l@5uik@aRhT`w8tG1iF8?y$P?Er;ozk11V|(QWek63=wxE1o@acloM}rMhj`vcCmQ9McS@$y*8N!xdr_^HCGNCMT3N0_mbS(;+u4BDO95Rb#{6p{*p@DWu)`!Wpj71R2<q4h)*pi%ZHedQpfXK9lK^!LUThyBoX2wz1n2!Z-MOtSedib$kid#y&;mVZyo`8Lyyb`8XohL!GIY64C4J<lo7}SDz62=5W<uIgN`g&0Z9#7+j(s^L`ik601uH!{GRqhFoD?n~T;^4$6cgS8Vs`{VIa?B4porB3`<SQz#a|qS{PdW!k#S$iPGJkNEh4pG)L4W78Nrbv^gfNCERoch)UdQYiqMpR2cxsNKKyr3KNj`FNOUTdr(V3;RvaYirwub&yDsxRp}X|#TbV!#G#H_=v(izt`uSZwln`<OUn)P10=k)F8$$Hnk8cc&49gc}gq>#v6bE^9QSLK-sE~h(@^r(e45400>jU9eC_WNa3VCVq3HRDyF9D?t_>0s*Nbp0NF*4jq8>@e?Z@kmmMDE$)h8SBI3=I76f7i|yzUQ>`ubZ;d5eX!}9za#qoY|mAG>BT3DJOsl;HU-Q;bxig!t8t0#326*s!9JO28xHXzlRAg)vJE#A5s=!_i=$9?S5lL+2Tu+EnzgnBjM_jf^@V>q{)5?7ul_=>geh3CC!eZ#Wx6W1;$#Tyx9iiR00Vt0x%Tnoz18IBc|VyO|tDqxufR$IY0Sg41n^BNCDmA-xXOwXFkFh%I7gYNw^J&^2|Jco-0S6uO$!0o@tFj%zEIdAPWJamHh@JO{!vDQ)-%s(^{UTUn?`s|8A59DR6;dr%FKiPivHG+xT&uP^`9*J`qt_if`jDc!e~W92j~)82m5?fOmGo0fAMdQqbq7kvTQ;W)0_>SssU3kIB@XB_q9e`kO_VkdN<zItfp4<{DAOKySL`_T%>$FgpWd@hs`GmGq~|g+EQ1W|*A`!W7S<`nIaMN|wy6Z8a(XH*BoO0%+_$>?bn{?2m^W2nsjIpps60UqTiGX1UynEJ?iy&R@eWzf^X~B>X22r#1B!)laVOVY@#AD2rpsB^ZS}v2+ta>bcrk<UMEsC$8?xbp70wf^&5E82BBAS!W#7AU>wnZq3p?u~(J3Pm(>4J7jlz!CLT}ozBx8#$dTy5!r^gg-}z7)XE1mPL6#?^#B?cKV(#WsI;E0Q=<xS>+FiBOdXS6YQ4NHDi2X@F2(Q*+dedQWrGl^QL1PvVM|E{MRiRapst^;y?BMq-czLot+X~pDcM0HOkg&*fPcj~Dd^`$Qoy9~E_f7`fH{%POf3j2yn#GgajU(@<$gYrI3Z&0_i$=xuBR{-hE=hHR_6o19gSC}xKaX8dDKXzqpw{+U;embK5n}q`9${xA(e2SFg;%$5|gctgoV_OS-`AD;9|3-$kF*Q;k@C*U5}x&L|Q&Ud^4Bjo|9cS1jhHERfeX0d}S&;_Ck83NBkIl#W^bTCdoS=Q0D<7k>lT=IrJSr1t6`j8hjRcAFZONQu8@p5j8syZlKpJQ$@`)VU1eCs`cbqw;YckQ7i~TlMlCpaw#5WT#ZqJW^cDksfX<5z@Qw*l=I#t5t8I#bL@4Sv)x=Fo!inPFeoY}NBNR^BkA)l{n*vGAYLQP>_tM35wSuLFb0{{?0HD7zoR+JMhoP-*jtf#c*P3?#0=yK+T<L{i%x2q>)z8h+X^WCDDB@&_B+w1M5glR>#<eXo_-jxx!9XTwP;?$5os5$EcO#XOIqx7#Ov(2PZ96LnSm10m1w=*2$QGMmyB5UHrp^^pdoB$7C14$LzLuE=d!^ehKZc~XYB+XHkx(%#yG;k3y;XfLy_)^;5^iSdI^=d9FSH&Eo50bPr1uctJey44}}R7;!<IxZ_HD*n&vS3$>{|z;0f1gmwLX%nfXj+DbDrcPgU*N$+@=@kD7tgS*YQ39l^=1Bj9E<GXcbgn`6>5uN_HTX+sU_@_3^{Zr83rm$mgIU_6+qjInd)4LpGR`Q*YC6gg?VjMKq;-f0;ndXghT4hw|*0?5<f8lS`&T=|S-GgLxK{RWclq1hNvWx<i<JV>Ibs@LdGAu(8FydAy|rZiEZL#OZzOp~jYs!*oDqi8rP5c-OvUXHAM6a~=uLc`M>u)X5jj-V!?mS!&0Y#3zLNL`ID&1+z${Y0>~f5r4n^uIEi=3)}4uB-yRUrVc06J}Z%6!omz_z?l3Y@Lv~oqYjhU^Gk4{Nc)A$Y^lO#;z)ht(Sel%8-Fp4raoU$Y0GhV1aB`6n(?jT%AE{W_etQ({w`SoM~Vh&N0U##xt=cic$(ma4o18p!k;{PC}^M(+Mo3Y}++8ZO*)7eZ^#kZlSf+9O6gCr~qUcreRWtd}cxZaa}l*g04Couvs;k|M{PGiJwbVw{fn3au7=jrX}!*UO8C-<^)lC>5wrp&e+OHj}me_938*!6yuDc$6G?vGZ?<_jzT^tb4N*YCkm{vmdeEH!Id-A@aK+oQP=xY9GIHU<Xf0dJ9_p}12-2VIH$o%^bc28TZH)|5Dm@8=1$WFE>2dw;~Fjgs=CY;@*QFHa}3Nw8E)gh|6qukIc!zS@(jsm`jt=#tLY0IOGjvZVE)cS<1(Oa;1=d)*{=bt&(Ab<vt3+KhC#El+;7hiyiXLoK+w8)1Wjtjk+5ZqID)crkdO&-c<|D=7b7qLOcl6kLBEF@!Ms^bsLs`VdrM{NtLFXKr}IK?0=dcnhJYAeQx=7kcHAElQA~?Rrr0R9(8wK;&$=8+lAgv__W2~1c}DFg^yFJFJ2E24w(epL_B;<z=3QE=FJ-b38c1O7n27jJe#(kg`1mGP(huOa)?kg0T6A^<a7B3~=Z;@0jlCLj^r*Ad>{_BzE0H=F*uhCrU?L1B4=auJUF!RG^cg@iK^pXU9?q0{Ay`BR_&(4;kEUTW1$X*1Tz1od;=qdyP!%<ZlNu%3yHBf(PBT}=WSh@e``6h?lp8H)(T*_ml$P!t_ytn&2rgMPh+@e#uwdoNehBB%w4N_<rQ&m)*zrgRZ?raNxgiRICoQXf?t7)XD&n>Y_cL(B@<Vg0t`#20cvO_!286p7pc>B(fe9``5=F+hpYlgvayw?H*#-Je{yIBG^La;4%ThE>KO74+mTd7aw-FR`=uy;fhbtBW?fmWX8nM5=MIO)^aQ+~&&{fS`ASL)b5I4*~a=H|9=0FSY>?|kgPdR$YU|e_quR-|{bmkMDvJt0slrPKm6tFHg)Be<kAp>rftHV!Hv|=*%m5L_$vT5X`5~ZOe>+9T*dHKtkfffw}9J)_+)c<)+s#EHjL`+~^tCQ$$HyU#=#8H2!PwHa^SWtp|)!&k={cl-fQtMu6;sZRTjTEBD2b#ps0pbK$C90p0GcgphsaP`uc0mo}bU4m25DWSW54H-t0UW0TV!jVsw?_EeeYUfPJzhBWBF>k^o^>Lf@%z`baMAuXdx9C@nttM9M_u7faxYeI!l&P4@BUpx`l&W!!V>)V2+BZtk-{1^2fpLHFkRt9U!!O?+D$~5bcQ$f+fB@^+xJ-YeRdj-KrmUfkB0^8Ky~ZMY1{TM3$Q8tc6ImVRL*$B4JS2tJ4c4xh7gwGeN|m&WyZ;$l$`(aOvY6rVR=bv{E^zUweNyM?I`t@xa1$S1tSKiGZ{a=7U3{sr_43uxvZE^K^<L?P6=gUuQO#1lL5qYfuQ+&-d_W>me)V%e3+WXB#xl;I@<EbKbh~t4e<DDgwfyf+{EFCR*K|K+|~_0*w8iVSqXk<m!VzInl)?%0cX)&7Og;SE|$ONkRR(IDPyrYl=`_rhScY&Im(q_8X#w%I`TT?_Bphi>BeBIO$r&_fh`Gar^mZg?U)7OhK4@$+h|2hMTfrG(P1SZk+hy+N;e+H9s4GHt!WnYjuX7dy(JAgbU&$u&OMW(3{cz=wvoRRHU;LUAk%`&JuykgAoyKHGMUMiM)7BWU)eTe0veP161YN*xYGLX;Qb_SD^0*_KENC*YVGTD1}{>|ZIdE4Ye>3rURtW9DV#k>@)IcXzoo~GuI?62@IOkv3E{YA+^c<eib;J2?cNok=0I5(C24s_ajqZ>z`o80-y7nc9b*KzG+Kt*x@;~LL$ktoY9cQUYPh8tk_+QTi8`hYwdEayJKtH8Jj9R&XOb^_U4)N9IQYj<x&ml;uwr!u8AUkNM^R{MXh;~ei{x9)T8Wn={GZFlj-g0RMHVHNq=VEZt@U5rNGxEm#S9#eN$+O=@#VJNqhp=qgIl89wC*@m$h=~jZzDh+2nIL+;ge&ChlvH+!z31!IRCTWM1l*mL%47nC$~gk0A4u=K8Oa}BN!7R$?uK(I$pKWwdO1oO&LCfl7l}VKiK&)f^`8h!Z(+1>w%sSXm#UbjaLd7*YTKONX>>W6Ct)dHfVtAC0*3NC2D4A69D&j?Q>!`bzknm(>+z0q=>;{&_bfHFUtV<*K(}{Os>_UV+28(4~(gV4)g-A5{75$+)yG;epq9Q<<|obQ7&rb0HE&~P)af|+vIzAOyiw{Jfs)s4}}7YM(3lxXdp<O)1llB4u)iI64NJL=zo>ERfuN<vUarr>BT}gj3>4QYe|z}I^#g9HM%UhJ76~;$za5;k1`JX{KQ9@pQ>|q3CXENi+?Mb<`)(^|M6j1<!)fBg1Q~K%BfwfN!bG4=nxUo2{i=x(1%9O$5{Jh)(tD}sV`UPn%bmz<a$P{dOyiJMTne~fJ!KX0;`!MRhQWHkeZnrI?mTp?pFs!ZigC$g*mO|4h4XHWbp#uj6f>Ug2C9omk&~kz&&&L9;^P+10x^UeS8s5iGN2v8VNpk?b?5<F<cQ~m9dFOr92YHa;}g9Ylh+CXQWuR6r%dw`(nHdNct3O#>1Ff{gb-Tpc;7ROe!8k8M1(8bc#UByR2<C=}y-9{Rv7=2Dw=5<ZT2xag9eypw>|5!0Ye|ycY0Qd<F&$QZSP)x-h<svmfItsPJBYcl-VS-uL~k6FzbEa1&K^wx`yynW#*JNGW9!Ig&zJ7s34|$IJ1eQ+TRs1Wg2F1i72G)X|*%wZjlWw1B-_gcPttM5GJ`&qjNsKXBnQlbE3d4Lie7ph06kAg|A-1!7=^abN`IqSL~ouE7avGt1^jEe?RM8Din|JIl*c?^0%^ha3Bi+SEqm9g%ZH{tiQ|#P*OtP!%GIm?;cJMjow|8mabr-OwV1X^MrIVbNG~A7?$fc@*F6XU+6~WoPPT0DSH|t^fLUo9k~M_tE#4Z(zcG&5gI`{Brpzy@XPCW)9qamM)(&*V)az1O*+2dCl3s!#I1_ISdJmc<p8U*EPlddi}t|4lrm0Gc?F_W##&O&H3jT@64ZSY`)2we9l?&PHC!yA%BxwlSa3R5Cc56&YP=q&fqTd1@Qm}46FnU%z?R!Y+Ed*`kmRQr_p?9{`<7u)Z8RBZEu#xG9+b4%G_{oRH$ED&%-{VqH9l?ix2r{wc9r2ws!n~v)*cX49s;Hf`_a{?p{@AkXiHe$Q~W1<J)&{6msv86`SQY$FWO`2(+0NO)BCh$Mh<_Y$ePiK}#GhX<;Txq2}D}k`zwTCD)7hm2yu@-3o2x@v>Xd#f`G!L|idD15T9KCXi>PyB*l$H*E2?d})myS6MC8W#!p*YL94FT=B+NU$iYR-(IoauJ(DI&iKBH6bhImfPlye6Cof6d=%ip*=RaGL{fwlpj)br%`vNXdh00db=-`H#oI=sC<Haw-p{>Y1`Zvl5CrBIVEpMU=Dy>;=f3+5?`EWl|NCh4mB?EnXNktCH>P*VoTpc<ZTrm<wJdtFLQ^Lknc;>RlAa+6$q-xNF~&fK42nH~9e*vXL}oG*rr2@eZ#l2K)w<dIkQVrE9*Ndw!0;U$D}iBj1D!edu;p6ZXa&iGn3-o;=3U0ST3fKX#`ZN{M)Z5Vug~JVrsdUYo7;f|Sk3sc64kTXe&=51{JWihzE7>aY_!7tJ0Z4QzM~cT<2*I%vu1`f%kgKg_3Q^CVr(!25!SmWU|4%<Rt)l5$=btsr*5U1YyRP*l_gUx*rq8gwNu`m*OF-#yql4r6tlB<r8({}5EQr&UOAAV-?7K7zVoho_n)MKGGMMO7_T<wN-y=7vDQ929dKs*`gXkc{vWoUsrGZqL-I@|Wb$l~A`YT4AVh<mw0eT0DAd6`<f4ve_7;&RQ4~c{ER}X?qiVcSA~6=MGlnEkhnFeHN2)9XXk~CFyPGJ*=_t@YU>H*R7^*Vebv4ry31vFXIp1=Zo>bxq?3mPpsb&4_u=(%+ga{)Kh6*2}P&9D{aw5}Fg2TJ!gd&j0{IDBzm@zT^Jgd7jFXxwjpJ%C{SdL>jS(u`yCJAb}NTNisgH*~Z-XG8u_r_YJ2pFkK*=>tRp83KB63Qok_Z-^R93LQxFoBZeN&g43mg==N&Xe%^KtT>Kuo9)(noGHcS!%s)DOnhe(#D>9d5aq3Y(@;4&2m#R1EPmawN)G%S85q^XyAPe2aYK2dP)o5>kw0&t@bRY*Ir1R&iJX#^!v=$`&=*f=*rvNuKTF&tSCb-?(}<n$L*Z;*-Jb7l*`!zci?Ql(_L6|m@8@lQd@cUqxbRa%-j4QXKCI_aK2@_wHMRcQSV;PTl;qBuVM~|W9`MBjZ!mDJG7*`n#0}(zrb2_;DOJMc0NliAN@@8Z#Ejv_ql$?(F51FmtJc->fxU+r}gc<mZ#reNY8n0xmxS#Rf{<{eXFyr>lfEnU7mHZv^l@CnL2St_e$;1WOT-4f8($IrEV!kZIEhbyLQ6_avcqOiZT5Ti<hSyxqX`Y)SkubG#j1q$N6_LneX_lXZ_3iB3it;nS0;*^se>_g)1d3p(Q@GT{1V=$4Pe|>F~_;ye`ve{x=`z{suW=KnN#=m$(UyZ#bT(Y4!+5b0TBW*sb21dMl>b?%${|QJ{9)2!o|G2WGhtbB}wLX`m1Y8lfog$WsC(Tb+~`h8d0FXWOOu(WZvYxmk!ru6mJP+9hm{MqaWT6`x+wEm*k8kPJs6EQdTF{ouT_^s-%M)zt11BpSibId5}n`j-?wFP9BW)4M6KU9`)8H$OJ&``nl&m-<mR(LSVOyg^s_6rlzhH9Q}_%S0@P-?JVXI3l~w8^_j8a}Tq?z0klBCeTpizMX%$R!7_%7B8zvPDfs*Wl2}=&2C$j8<&pDP)e}yLdT=c>$$V#KepCtQDZOD|JU<0?y}Ik)Kjg0{y3cKJeuY{>f`rhZNuLkVc*>n4Kb4)rp#KgCn>Y+6GdB4=7`*z)GYpKDQLZ*OcvRaGEeB!cX5*`PWzBfX~(fk9dV?AMstMKY1+^(zggcH)2DK1?2qP&D~)qb#m0HSeL3<nzgo`MXfiJuTTq$Yai1;OUTxls>0Dh-e!ASTGwXlX$BqVSnTZ-Z?k9h)16~JRCKrmd%_2{*O==i2lW~W)xtiZt4T#j9yZop2$d$VH(d_j%Qv3$@(m26JWl0JF4;JECVj-vE=L3p_J`}<>qyY6;jj_gFyBCp8I+n6jJDMOXNu^TMM{rj<BJDkTWh0sURol_GtEbn#rMb(uQp@?{6$_S)Bp+;!MmqSA!wPhixqw2V)1%&H1#LZG2;R*$E+h$h(oQ7k)KSkbeeW*Yh=)env{dufcyHWxCMl@L#OKFH=*M#n`f-waG)_s<kq-SG-6a8#0Yn5lY{%$~)|jH0Wkw7VG%#WV85!vu1U;Crfd&s?C2*j?LI4H?g&;;oF#uw$>=6_u9ZRQ^f`XnvrX02dVpbTZ;-gk8!CHN47tK*#;`Aorm_YH7>2J=7ObFI#s_p(L5#elHghR4fq%3obn9jLDDHbJ|BFRu-0;iK>ufnC>iQ;S);?_K%%?T7F2b9>G#R~L)`Y4QiO*=|v`E|ba`@UxHUVA;yYiFy@`73Dj$ey$I|Ndz#Ak)}kkN>JU6VKTvvrVJQS|@EX$DYP}&TBe2-er%K(fr$y`3JX^E+$;Q)7njSlFU*+pY^ks_Qd&aOipu*y}OZ8DO03WN<c`G=p|m?tIx75v#av*yusC8`O3CXy1kznm#L@Gcp9wfoHC~+nMgJ|%7}SLzE5C@b}*%m#tHrG&jz94IF<nEpgJ84!<GbvLbQa1LY1V>7<zfqJ`=yiSkSVnS4#qg(oEopBDGXB=W;Y%?(jIT>2T+vUBCT})#%M;g9>-%)SdFpcPrV4%$O@Pu2DA%HNA~;;^C7_r6|dC;X(!tV_7V%&NgRfy5&X&tj5_6tEKI|T`o(-EF}fp08kRqL(w>nmdTxf8OIAMNcl`E?hnaDAIubs)oS^(W|n3C@)c}?#+^EmURk!{mhMvN{?b&h?Xi?|pU7bd&}NcGp$Uf^Ea0f2%78!u7u1t&7NCuh9ToLh>Zouf3tcF%l$k^k+o`=lCofBn$IDU_MU4|oMP*Z3&QvM%Nph2q+vF>I6t^f&59t}XRUfa@$vr4{6lSr~EXPgaTCMuN-5w5QR(jc9Q|&_XY=;{DmLt>%J$z*)Pz8=yAkv6eC>kdkgW23z8uv&^G_({EG@}F(GH78&4;{SF;fEqJFd}n;RYC%h`_<}<)0@__JzmSwMZk~RC|9XG<s**Jgqhn<8?;%dQX}>uZIly~lNq8OOTtlmsygAQ0#7H9X`4vLHi-$OByLH3X0|n&Fqy!LwRhPf3UFQ&!|MKcQYfDt4hn+!M0twJR&fm#+9{3-IRYR$&H`RrWrHdoN-|fn>_npDSfZRbiM_tPSFXKY{MB8O$sm{jb08`OIEGg-9xUA)TW6fVis{CT+Q>8KylA8)r~KrpG8MXsliH}f=xxcBZVtzz-c6F?ZUrnG-~00`9fh{?x4-m~wk|U@l+RJB4Rtn%vSPcWmM6Kb*zm@EbgsBO-7K|QNZT-PMPA*DxS@D<Z}Le`ZOlt;vtBy8>Am6YX=nL1QVCo><z;sFGC!Kad|$7|!D-l3VX8D`r+ii=s54(aXP4>9rgiJf_5H(8pb1b%RbrVFYsc1<3W>Y*+N8x31k3|VE%rQ&JA6BodpS&7w&U~lGJpRu#-uLm`+h&%Wo{#F*^(e>TuN(V(X5+FKW9w6f3Cjw-OQyhiImbw$5WU&Q=4U$8z~^(NO=^DvG)7f?MmG#FE4Yo)+_tFoVJ&4T7&a%e9op2kDObrwMWk6v1-rLINAE2W}le09M_KP^4A)GMlBHX=*6{n$giz`tyd9SKie=uXvL!%r(7>w^!az$+V3K6nY+mz?{YbdZZaZHT4sk@AVrA*8j8XMM`j(i(-!~R5?ihWv)9uV-=V}siSmr~{X9#X6SKb8Pg^e5@#PkGEeW>akXZVz^X2AyOI1J_!r5pPCNNHj<^%$o+D>cjB(J;6k!aUHas9smmV*<aD$=QHTc%31fdeOiWG5h<jS8_Ui^XC+{>)-^_OZSnQs&pX=vg>2nf2YHqREA&n7TJvlL@7bqh<bQyw7XBrHpSVR5PAe$~V|sg~ICR8-(c#5KyFyxsxt!@654d8Qt5ZdGtM4VK{V3B?mR_Q_D?q7#<WV#CYT(jr{cVElUxHNFbNv1!|nkasZAE42l38m=hF7HUOmqWS9XoQUP5_Xs|$|PG^=fkOl3OLeXnpui9?VJ!7LfHP9zx?I#jt939bSq47DQAZ4a$(Sl`ip@SAI)P~GoWRBV{mzF65Q`?`>Rk&CVz$A?tr7>uvXYY_=7V4TV5KQD{H)?XFXCBmq?(KS|+~;1&^((#Vp|yUs!#{n+inelPbI)?rf6PQVL1~vuw~dy-w;GG9QL%NWn(KtBP(fGP3Uk*u!KYIP<G~mWYT2eeT6wAAqQ+J&28I^4gGQ8R8TDjW-6D}{R95e+_G&TCnqrUB{^GU<iIYvcXl1r8O*hoWwC-iN%h0uJzRa38c8SFj(Q%qcosOrdYlkbO6<G32b;{g=R38;kXPcUnY_&cnirU^7EnQS2>JiJmL9LOC9}-A*q+k#W5XEc+(LH;UHUu*@4D%9RFIM7W=J#<RQ7ma-#1LETK($2=sZ?Kx`fb{-fW-_I1QooPA`ir!0Sb&Ul!3X75HipQJc;(JBqN7XDMr~r8t0r<<7%mKB&CSOHM&GD7YWAkDrtzAlDJDEsT6C;A&Oh&yOtp*HA<0biagcf(V$LD&oGh<I~|dTl5{YbXm8O|B6msx0*!=7sFFxyv4?Xe?-GRF><h`@keO*R&CPfk{GM7NNC<&ca(!COk-*Wmy5tqOMUi{#Rr@sCr(3if*8IlXjL?~O%tRk;`Pb<o9fhx^Cig4t^azLj<>I~fFVI6Ek_3(voF9uTG|r4XVXk{!_%}o%&2>VKxbFV&$eHev5d=P7*nnEMZw^SNWJKQ%R3Z6Ut4VMHg6fA+{^IcO5LPNM%_a%SXi$XUj{mM^JnFZxUDaHCJ2YDJ886=tkDz$nu!0RPM!1277+4751kbg?Om0qRC4ll_=A@U=$IJ9?hcTm#73eZw>yWzI{VvrD`p`xYNzPK3Drfb$DVrYukmLNAWoQAX_F`_1&9i#jHWOU^(L<hFjT*)pJ$rRGYgDnKwpCPK-KF72_2qI}O2clRd(M?(78dxer#RQ5hLjVA(LC$7vp-WJQV0IG+gl%{+;eYwoX2%3jWL`j29YDve8)OQ5E@|4xp=i?i$9yI4bIZcMFmG>8aR+$TeanU{!b7L9j0S_PheQ3@-*5z4|1JRnS01RTC#`qko9saQ?=X5w6RRucGu)_Q{z5Hp6%nhx7qC@ldnv^$33;}@658d?y=FH^{||8>TSg;r{?a4mOoG1Rq3tLU#F7@Sw{vD7)rzIKB2s0--7>UA(`VY+j^~QoPA(I$FV0TA6GWQ6Bn|gsB||<E}H=$fB=&~02mq&NJR3GOd^u?;RiHB3lT`r!=wl$l8I;z!Z6Yx!wdogBQOFmzyJWZI|`V0DW+^HFgbCjHH%b$u8YVeUwVuO4_IBErrQQ2AhY{JCB+}iDvOYW7*lc@nTQr6ZWi+JnJFQloGtnhA(IF3`Og;zeG^G$e1LA>Az{i=iWceSRqY`_%5dS_&^1~gvbd>W9j{Rm3RF_eUMWeHD$7tDnXoH*C`s#6=NyYrNRmdm@Z1*_eMYIrqipUCoqMGCi9_Bg)c8o_(pAzVsi#XP<5(vLfx{L^Uu1$6>3BGwwHxKaG+QC*J<uop`3q>Ni|0wbK;0!(<z7TD1uIorw8dG<)+!`iGfw>&W)%3s6hfTn1J0KV0rf2YU4SQWrNRx`M~$en)3C&;f%puFr4b5@5YyBX{|%)nt{O=ZxNLEfkx;Ug9eJB5aP(>Oi<-=IG~D9aYz1SHwT2^09TFps<c2)J;WThB?J}GQOdI_k-w#Md=LH~4Cnq{X8k&5%@5E`w^yVbsqjt-)yWoGPIJm6Y<j2i!`F<h{voP|^0NbM|+D@J*d1we2dXm@6U_?$R2a^9I;NlRb!+*h&hY;E|20_!7ua$V~WZ4G@8e586hqgq6VQi3v){<35@Q_AS3N5ZN<)uXTqae#SQiRSAwX7*bq@_GW8VVo_85CytccgH^K306q%=h?pw5X2AC||q08wd&(y^V;E|F8W;q2Y{rwk_(Lf>IrOz>nOpU{E%NXG3)y+bV!n#~hr9$PGeb0J8ou#$v=bSpiP>-DGc&ML-NCVx&5sx1g@gSHn<g0pQOs!c*`9iaE!(qUFNIM{Y>XFB7%HEn_?<8LbU;ebW`wT8|=5Dc&f<`&yg%^FbL7ii94=dE}`{h-}4!DIou*pcR|K_}R~MC+}Rq(`d2JXfNYK-ENld3RnW%H3Q#s$trLa!URFC|5@hR73_0xu|1pO;_!B=_1Wq%QJ2BDZ4K%3AuyzvVX1_T^T{iU4HxM_dl0uaEtm%|pzSHLhAnvO@%{2V<>kkl*3q1LcI6ipkp4ez{zs_SEsF9IZUue~I6Qj8phtW5*C?II%S@KG|0&jM;c|bVL<dxX5|F<iFgrkK;`jGBh_^_o3t_g-9_6n+3HLl!Erlt(5uu$}^nHBW(o-4oRD-XjPqJP#<X{s_Vt2T?NZ&J7GnB^|FyU?8qj#PfWptA_rin7D)?5{EL(~3m^eZg}`9C60*a2xxuOj^^(Hpx<CIzwCQ2@gO8Ml<n->g4e>|xg%_^I=2LHtRxMID$xB>p#ZPyf0~On0_x?(b$vP<Hhfr~<W0y-SGuF-+wRI+6yf5dztG-Et(WosP((6`L8Do8;qWi!_oB9I_pVE(eDc6ON3G3LEUoHd16~18gp|yKcYmMxw>6oH7_fI8tS|p?$KoP<(3bIJ_^mh{N<*CiSb66;aF!cpJbLK}U*O4!1~RnS#FpfwKG`qtM2K@i6^M))fi2oV8lpo6UoYkgg?;&>p$Wi-ZOiro@!^_bDht-Ym2-<Xp8ZLp~<!LJ@mRDy(pZ>~uHpVHLUn;k?ZtEi#7D>!1y@K8i2HoKM;;v)!25AXCZASk?D!->oWJ!*$r!&LpkDz=4i<^u)=o3+2vjeLKC1qiA%aOaUH4vKpf*-Tq+mrRbq9EP@jcX6)!zzG4aN^ha6V_&_4R>q3%lYcE2x^qG=^=6pXCz1>a;gACvk7F9(dE*6wP&Y9zA|Eu*6Javo)?Q5v^UnGv^hjSkM+%=uS3c`HEtW9Ht@@ig>odqN`??>f4s;jQZclG1#(}!{q5ov|uRgY&;b9gBefx8`b0!=z-dM#I^@j?^fHQBUHc&3rNVu`eJMT$HiY8JfD@HnFNXr!^8OW2Uf)>KrtSY#T)HJ(=EGY3YVIW1G9ns7H;2m`;)6MW17cZr&N^e?jEk4x4rrROUu**4D!lFA4;EEk+t(nvSr#Sl%UtrLlh;RblqF(s6bL%Zv1#cT=q0TAK#!s9+Wsv>57a1{)EdVX%dGS4p@&L(y4{<M;@5D99Z(#EQRP0ovYiyW_ediQf^zp>H9GJSQ!d#-d5*V;?oON?6$V~kfwHxfcN(k>13hXF9}4FmZTQAg4u9qq3|cYK{s+4%?HW?*;!;CMA9;bn_yyG5N%g)|^$n<6b)dR+&W0cc8}c`U~$Sb`WKM6e|(`l;8F)AS3{YdB-aD@y}grmtPB>gB%wpUs2MlZ(_7)>r0QoTFhHT>9@e33;yhdGTI>0LEhG?Z?Ym9I(mB+luOEPY8y1@!9Rf0e71-hE43mW}42K#@=P{6TLE|ILR=-w*w1KMh&bQs1;+S9e0Xpp1R{By|-Fp<nFNYgMLiT;of12Tp4k{scc4LT*<QS#M>yAh^3rp4Vb)w)(8EHc!G_gQthKT6$6yvp|Duz&F`-ij9swa`w8|A{k4kQnomh+d|^P~u>5U<#iiDj3WF${d+Tz6)}VTATag;pHZ^~FZl7fjK<vLK99RWSaLW}SfTPz&U**<VpAY!X`nnLOGnj{~TFkvomheKZ!|H)rxTh3U`~+ZvE%!Wtx$)mfh_DJg^T9Cb&VhAzaciS3z)n!+Acp$iOT~wl(i5?^avwJ7V)~1DBVjKt*wiQ$M(h{z{**Ree+PbgynLE`D<3>}0ZixU?E))!f#+})@S;#4jKYh;^c%AT3}%>40D1Oc3YrcGL={=Z-#}>z*S|7xPk5T$w_I|DmXO~F9HPO(0W3}))aWq+`}5-1+d^if<awJi12;U4?2~24{U=(hmF_<3q+f5wnl!`^%8AeUXw<NjfGj&$zoz7oD{7ljm~kg>EDv5CZT%rFK)^p$9+=N@r}9sUkp4|-zt~smxGx-FNXQrBVk^h#EfNPq$qWpQ8}l27NB^=S1%WiYD*q3SA};g)!NnZffLciK{$W%x98Uz&hd?%GA2n3wTIV!^v%Mvf%w#P7sYy`HJjuBf-5<mP$o-4>MH@tZ)ft9dDAQoBjx;}*4A_AGBs<mY=q%m+Vp8@;G4v5huVgNYv5V-=>5C$S!PEkgr|_M)FM5EiS0#%3I5J{ADZT5}f-(ne3YSMstv{Zm%;E!TEH8IgP!yW2?2dKF&&X;8L(ISnaCGhV4hkeTaK?Jv^t{s#6Y`c8RE;VgdxpfA)&uKdY$~oG=?dtHp5g(#1dwZf1=+&WA)T|^=!v1#@9Ek~tG}*;U}<U;bj>5cT_nu>JR%ZGAzOIu>z`>gUq@&1bk|zI=W%`0P4Wp0K_TAJ=`w@=)H3E#sTs*bAY&LdtQg@U4imXi6c!$2+>?VT=EU#&zRt9xXauL9v59edc@D-Z*u5SRm%uZDg9b#m0mpfFzq7@7cAhk01VUTSFDc^1dsK+dGtu{x-%6JEeP8AibU2-4w+qeDjP|9*X-s7p&}Q`g7=_zsJH*yQwC%Jt8FZ*>NS$a=holq;p>hr|$L%5~4MF49=ZJgK)yBjJ(5lN-q&JcoP4yl?0Je%6aIC6Yme@cFwjba1Q%z^UAlnX358fE{Fs0I=l-LLuCAVFZFJY3vsn$V#C)|5uLx3<0G<K-=0Y!{c#^)GdmDAtM5IA07G`l)N-`uKHAb93;%Qt~pX(SgJk0O%KtO&XyZ*8D{tgfRPFcvDVDm~rOpw*iK(1HQzhah5_Ayjln;j}EVDg5S~(8vxqVYC;-<jU<Oy|)af)ubm5L4@l?CLjCY?m}pZ64ufomp0xw`&!ew;t|rsLUm}LVF;wIO8$Y(Fkf`jA4`aZzKsrRhzyaHkDB^2j*|>$hrd)6d|~uB6k=QTd@oHvB7bY<FBKo)uq;x}v-6NX3OA+UX7!?D?7nq&AhR*2vzl^X83*Gl2$Vj)e*n%P8=u<^u@){sF5;Hbr?ZWZ<G)#V-a9aJB+J{qY;PO*u+?-kp4+I|02#`tvt}ypfUM399HX@IWJ$vv-!q~pmcC(#UJ^=)eC<bqjFRH9g96?SHEeU#ObG-uA8a?2h}^@<j%rK^5<E%Wt(S>KvzxK7v)T{13TQwp`Tz~9lrn0HY;*|D{G)ptk`B_kcf{QD$;B%?z~LU6zmKt&M1SgyhC1`mvIRA#Wo)K_5|2ed|6?~yVmXLn18?9b#cls|cV{c?BSxk)$9jR144bR#%xKy6CzV`TK0Fn|EJ6*B@UN*OXz{O~UPu~R18zKiqOL3{4a4F0AK%gtxi1O829al+W7`&>ndcUO!-7c+em@C_9{S?}NO?sL1!Lmj(c-oEa;FAkgf^E3owpPpAI{Npn{D?aFy)QPR!5FyoS)iLBZaLJF$6O1Fg&fmil-%PfvhFj&m_*8u=DV=s3^umSuJ|p>sH`*y7}LDMZ@T~RPF7Zm|j;=C%KO1M_GZGUQv)6btih=dcQX*9J=4*3MuqPxFOwFb8r6xepNQRt?NWt&3A_W%^MaSV<I@sj-_SLCV-7S=~H~vTiw;a;M^SFy~xbo!}fXamFNBI`DF*+?pVAp6CFn_Blwn)%z1EUP6ae{)KA#boA0)DB%wvm0^Qo1^tpg>2BqiPOC7<w5ZxtOyEoVlQeKJ9tXS43WJ+4m^0wngFEQkjuF~Vl#Dm{ogwqLv=24OcA2mreLx+_DTjEmHU6u4Ey%#GDwM}HI?koplv3WYdxohhic7qBjYor=9#r;f8PI<57)hs{NkuDA$(7KGE5S??k2PRz5;lM#>9vQ?hmW@P<9Kb%UAFaDKDrT1cUR^i<*c?Ar=c00@_;(|54{7YOC$gi`8<&bFEn<l)lHVPygI#_}SGU7*exz%h(uYjxy-v^~$%xvv_AnQ96y`wyE;S8O!%x2+Xt%Bsw*XxT<TRkN3k0LKq}}HJHgUznpp&{HQj*)1o7%KGFH)M4M6B%g98SB1sNlfW)94E2fNQJaH%T`^L3MVYr@*mF=K3eUV@EP>NC^>ha1+gjJZA<-X~h_pd&Lwp*hh16a_TN-3r#GCX#W^Cm;gudHo9h;!_M()!?|XkZZn2$_H*6$z9-tB;j^m_@{O$JkWlXDL#d=Ew0y^p9SVhK7Jj544Z0E>V6>973|I*QrGhIznn5u&Rw9f|d+`1<j26<8jCoB`+@;5sZG~zwuHc7ZE<V_r%yCKRCQYP$r{(Fc;ULH=yL=45!5&}9SyBT`Bm%=yTX6nhawS~IGWdi1#fr(@E~4P<#>7J${o?xjJWjh-^li0JTK<3Sjp}lz?N9xoOroh?a4C^O*h?c*XIs*h!b%Fm9J59i8o$T>NT18X$hSz>iL8J&ssk$k*|2q2j)}Set<;_h35(<%2>^~PD#W#r<gEw?XcMHEsxI{S!KB)2<T8<RR00QiqnVucBp~#tYnXw#oeF{2WU75rPokBIcRUGiu$R0Bfk0A{T`+;Lda=EsaM*_`!o#YWQmhjMQVA^>DzNl-#~tCEWct~mbse~xqAk2A2@t*FvOkSM4qR&o#&31O-ri=u!!4?!2w&><6Tf8mFUGii4Ic%JWq6ns7|vph3ceyCL6C$>dE9{uN_3+QHL(dK{#TxMwW?A%pD(qTB5}SrXD+tv9f(SUWG#^!Y7CE7(toe+9%G9(;CO=`ZZ8wa#FaHq<CWX3hdv%gSzT5JFx&bQ?cmYD{Fd&2ovk|b`46x{yOi$9r1m6Db<gyIUXob-=YIB=AU_UI%8I3=MNp15MiO7dwH5$5RDrv?_K^RSdNPjvM07%f#{}y-`?7qU2KgCV4HMi)@A>N7tGp)cz*)j>WXjQYyZcB8k7^f_A_HfGRm(`V#pNs6T{wMh0v8eX=;Ka!5G*|x(O4tl{-PZZa(YsQ>=Gq?lp968Xf}JdRZZdC^j=oP$cV1L5?Dj9i!)^_M(dR}`Y$5|T0dh(qD4`DhyomnM&G7Czy&LM`P+-E4B-@{k`ywkN@beY)|_ghGi3NiO1Thj6TqkZ7H#s&%dhAdOEvgsWNz(#gzb*nQi<_=XC<H<e%-DFS}qV}c9+cn?gpkz_$`oU!SNGGUqgD9gFdbL*&^8gcYBDEZ1v%H3Y+lg*CTWYiPI85Y=6e$)40BUg$>-3mKgoaehFdR_q!3IQM8wgbu<0ZHp<D`A!IJ3xUUaY=Ou^o!^*4Ps8{R&qsl#+<IMrfa7%n@A5)_)yH*S>?CdZ4n3>y2WX(R&k}d$Hpy;Ujb<i<{ixOCP!m^-K$NN9{0m`4gRp{erZ{|TkLoFvs6Ojt;I5LTC&qCCS>7W#e3;}HwvtSD;_er&P19nLu)hE;ypVVe+%hG&~u*&oMxtm@bz{tiz?a7sYQX@a}P^@w+KjiT+FlSa3J(4|bN#ihLLf>;|r#axf=&QpX;J#K8$+t&P(%~6EU(JOP&grB_v*~zaKHKJJB&2=u?}iY*&;1sb=ZKR2Fw3XtGgiqrI_@7Rrs`x9C?iq?m#}hiwYhQKpaMsO(w92jk*PP%;$I@hK<kN+k3faS7gObJooSfd{FWLmXX;lz^E@blD?4^EXggl#vebLoFVKDNHsKNJ*uEie!a5Ca&9pIPX6j#gJ+#rpo{qAgd2F|z9S+8AC`(AT@LiT`@9%{BYrdeFoRRqDYj_mrZk<d+TI0bEQkbd>tnTSmr}f2&t>6UwKnaLbq#$;rvbt%L8uLaZOOU8Td8)Y}h>iE_^7OXCY8^~#O8STT(IPYM+XVSv)5*n1ZAWPj`NlscH}xSAoES7=R4Ojy+J*TOkPF9xeyqHk+wa%ChgX=O!Ysg#Z&FJSrW$ax%<44uaDpj~%uhPuEH=yJv1bam;#<5}H*>spD+X^9>shqZ8OnU5zGh8X-f??!H=~>aRce!K=_D9ZcmHrxIbpnNZW~RLKQf1e#7oD-M`N<!%@k7z%nf{gXKG=ClEX*(rRLx1N13eYkKeM2){H+-zgFbbG%jbtH)8o#01Rn`GYVHHdUzE*Kc)3F@F;>ZM>XCQEUT*35(K8wih8lNS|1?Iu)eu$%sOQ0rm3Js>)mO4ikS51HQy@*^oc#_XX*1whWhFA?YzN)Cdnj}N&)%|SKeaOUYl8j;LH73Ytb1GrLdVWOV^HAs`j=eiBw$<E=zMB59*XH5^3*?@(f(TMf3QYdfoc?^zA{??dC)D@l?B#<*0I_q%GX_{{m-~f22f*zu6MMwk40yI7Kf6tUXpe0Ve|tfi=JGQ$2@1`Mu=1Ow;j;dX&<<MzI3?hG5;gwtIcAwB<`IA9NG$O#1EfPKN8^lBe63RJxck`IEeVP1upyLR@N;w68~y894Z5dqZo|`CK2q-DDsxE4>C^@>pP5Zm+$jrFd!|kvk4;=Km29*NcM2o{7xqDIr%?Z!4{Lx(M66XtQU}0{o=Nq6{Ut?>c5x{VcBGt6Uyd<n$7{gi~ho68W$P0p)|%!$St%Yt)>1yVC#c{HfO$F#a{7nhgJ%y+=YN0t^}BTX>owEYXMjD*%%*e-#7{6pFTob{J*jM~U&|?t=HRB<OdB0XZ2Cq~iU9|1|csCLoUV#dS!bg{zw<<p|=kMlSpPLsp3fOpy@qLKJs7CSfIn6V1P9L;wRTgDf}24puDX4%cxV@r1<cgPkC`Q#*m%b%Oj<9whAB#_Fz=^ad+Efxx)aFj0wjh7%FK6SOl0pCY3G^ttYV(c!&t^wtsI>wIT)Qu1CMw9s~<8!6F;u<(NY_$u2Y4hkeBSSvP4C^J{N$MZ40dGDUzKoDWnq^F0L#t;gvOj}T7Oz}?NNqaXk>DO`p4=u4;_uNqWRU|<f03sulznKr}f^e=xO7-NN8Q}R&$5^(nkZ%aq4(IswL>CVT8huwsA7Sm=8)##D1R^9dc~;tbigz=9woYk>lQ^xXW{1$p9|{ygac2jCT(g$pe&5jdod8l}uxk6p0(E${h8$`<EOn$u=7=23;gU$T;7N@C#NUPg#if!E!}N*mH3*pQlV#}gNBWF~u(80EvIHRL=sowjC#$S+ZV}QpF|?jIlgX##QKci~Vt1@30&W%X>%P!dfD;paw&C-9k*26SWA;Rxe~5UC;rybhw#=Nam1xMOh>Kt^JU+uz#*^gtpS%F7(e*Ad0S`Vgc+@PII*VY6j2nP!?$VD58VtvVSA$N*F0@@;kWcJxv??9(2`RR(r0fEt%o6m+IHieXF-(~c7{(mi+mopRe>0cl&}ZF9N4tZOhh;LF5&eni3zl;}l8MPnOvV5LSWm-nINl1+gBsNc2v!jY2&sCh0A0F%P_)Wxi=GtV!860_K<Vbx?#@l{Z>@oC?RcjjhS*iX7yx>d<obNcwflhWJkmzCeuNS>D+Rj7!l!b)^TW<-5#HdQk}-ecG9IWi_z?r%5oTj;5`fqiXMcSTXk>0y$aaDfYxc0t4=>VNJeOt=mIT9&;RGlojmbOX?~;TJwI7AfM@pWSf<wH>V0H!l{mW>$RIqb`uXYs8#4|(R4m0e=s=+c0;-b6%BeOP~oGl=~D*o(Ik7qDrG=_Sj%pQ98sP*8{8!2USX?YaG2+!Z|P|!-==N#P*U8pmGI#Sg;mJBr4TA7sNE!KQoqg?1P^etR2?PQ9$k0xGs+lq`9O$9jxYMJVuVzEi@2gj&nvZD1B2wgr1D`MqV%9F*UQ<1dN)tlHn>{NVSxVG9m)(#a!ffl9XJf!nd-0}h?Cc?7!DJmuKQP%dw-n2ohvSUuP2&$HGPUBxcZ$!aIV2IW-Sd*rZi`z+>EuX#BK?!0_JrpG@DFuf~Krnq8Do+xGWJLdTy+f#;C}4R<ucTBRu;R#fNe;9+$982rU{Z2s-L125@1+NCxvTKWl)cdvnZd?}wLU$I%G>%|#M4O!Qc`5n?^d=<C0%MQP|-_y%9L<*j23-3^!TZvYxTAuWC3!yB1Lv0*)`1BSA7PuzB1zLrs@7X*;+YioCziT#`tRL>?2Ib^+@mdS3y?wAA3l3EC;ZtZ<z~ccQL>rPZ>wW=U;T6I>2HSD@ZZ-Mc{i7hCi2;H1!)lzc@z<z`JH9+pa;3wqzSb>`A+H66v-%F`v=0p7K~Yn^C5p>(JEn^V!98;iTXh?FKHnhQV@&ibWUjUMh+J62B;Ln+}_AaN|AJ352VQrsPszkup<~s2pMf9TCpk2M-%&fD)!V=bM1N<j5L0sjwD6jp}R&A0<FF|CMo&9=#{5GTQFxYj1PUP}cnRTsPq2XIRZ1ptcfwJn05Y&B{VzRf<3+a^z+n);yu3%Te-?4MBG)s(SsLH!#!@myC26#(`hRAY;-!P}+ILENByEy2)tX%1U~fkdM6=BE~7lTArZHE<-Z2K2U)jUpL*4OqY%&8eT#7!cYm&=@Sh569w=@v5ry9FaR8}?b2r;R4!X7AO(&*rM^HR=GuR%B$$I6hBTv)f*Q4K`>zdv(>J9YzBBCzGJSVb46<9D+wrtF&j+2>P!JMseKvl~rci)o-4PuP0z!(j%Ec*vse2}7hB7f{KZ{ijW)G!#>7+dB7e0wins2+3^9o$5l7{ivcV#Sm-K=XRu==?^uln!R+{#lp4!@AP-c{!_bAPjv>aW2d5^l{$R=qJmRYNt&gWd6Jh9(>8PMCKjriBHCt$$y!7F-2}R*-Wk*AsOcw;HwMyK&cfaUVi8awlR50a8wzg8Skc6v3eXX6WOBfCS4S$fZxggzTB=>8uunZCrx~xoPmZ#2_^M3zQ@v56_-gY+!Y~6zwZr>fW+U<N<eqs;j*K?@FSFf1xFFh*8+>9(%&*JP(A)zJt@~DV;)-DF`S!BVV~c|87syEmfh3fQgs9IdEZ6LbtEXFyXfxuppYDFsx%!DW&qLlhmqrOA-k5h|i9^z<ej36JnQyxVm0pZwR;rWbX7u2E8fvj)b-+={r}2D)u}3`{#t13U%Vf)VoS8xMOsey$@vLaN{a_VcnZMPSLy34A!T?gHQ2<hL|wEKLYM4s>qg%YT2KnB%hY+_1|b6#8DRWk85-{dHpKpSJtW?(@`z|J<Jg#X$OHUAhisMDK7&=ymAneMd%_5Z{W75W_eC2RVkJ}dgBodTj=0k09HP)Tk#c;sdYco_sZU9OdTfN!)V29;5w5NJW#r73ZND^x-iRg7NNq<4|=I&$%J=3cfEDR!d9NsJ8D8YD875GipE0ZLll8qw`n5j;J0&)LCTY#x>)G&fw(Yta5PGB4IbsO(}^zqIerIp0*B$TbtO(+i$n8AYeS^W2qEpQny-VK+1`aPZgqbyl(5&*o&)x4Nr-eKWK!X9Rg`_3W542=48|N)#`M!G3|D7aB5}){MetH9x^@fD|J2wiUo}z>XB#6EzRd7RCSSW@DCSjzkAXZfLpT`&MtVfi2?vVO0b-Xd{(pkJSnH!XQLGLrwpzT}d4>ZrmH_@|4!F>4@n<9uR$!vchVv3UqmX|NZE(=}&sC4RyJGAduK&hcrwU%lZMXolKs!);2bR|$#BEp!{}Chz@M@Sz{P;d|*ogK(ZS4t{8*aIV&koPOGC+LD87{nRcHMBGDXYBPDyP&+5AP}oZ~T@Xz5W#Tiz@{yF?v+i7ehU1uaIt_WGFs2WO&WU#{+j#*kQ-4DX<Z7ARF@1!8y3g{YqVU%^bV4o0%2XR*l9u#6IXoghurQ>5@L3C$0Za&urj}(?b@J9AN?m7@13;C!Vy7N3iLjJZx-ou8Nr#mSQzt{Q(6ZzxHe<&8vmRf^-L|nKGNSJK+%^(hn-jn0=WK3moNdRc}WEIK(YdO%&$a8^#rp*R5Mje?+rpmQAvHg<bEohR82A<X78m%mU>gWnfZXLJ$Ei@?`c#e?>ih$>O(^qlIEtD!UG9c*-6gUQG(r)seO;R<&LyWA1zAUGRZVTW{Wwmz>H6K>vluZNmCyH&A2Kc2Tk$TguZ+I$l!c+vWP!I$}&nFn`g?oQd}_oQ8`?T!b#Cn+0jy3?Su)76V>&uWe4SM36W0dtJ7M-N5NB@y`5+r=>{4<G*KmIKKk6kuDB4fon(&Esw6+Y?N>7pLT`oc!|fH?Q7y=c*MMtKriX5Sro(}7hlT&lV+d%x2!q?98z-}Ao|`{gNlnOnhV@)VWsrat&%a-O6EiP)BPz&Iw6A&?h!7z84=M01uWBzj>m0rhFBPasLyZ5s_c5aQbp<1db7iv*$JXol+Va&89m;5BtJEbQqPzNNs6k8jC1%rckjb4;t0P}js@itbCHu%T%1vu;9!eaXG|T`B)e|JliPOPGm{F)b27G8*=E?JBsTpzVK8XdYAzB&emL9QeOEZ;6KLJh7Em->Ol`!izP1r6*K~h!L;zZ6-ycxffp^_i)A`sITDM4;xK~%zcH}TnFSq=o+7Ansl|NXkle79lw35MG^5Kj~KB8_2+N%^lr?2tn8|WqYi3!>kGCXyi(>&91MdG@gDW?g-UcF3O>3Uk9CgsDN8;=OP3itEH<&B$NKDJUTFV0sxk;N;LU!<IS^?}=|zR~A+kh3MHW`~KRA>Zo73;2vJ%`VcuHE-!c^<a(GT3YnAL}#7SlZcrJBUT}UpC1fC*rzvug6UGC3)y&Bv|~!191-5IoMEaoN?D5`#9*#jf?EzQ151I1{xlOYOJy~ul`B!1QI1GcGaLBYgePI)ftEq947MJuVFwZBT}s~M7TOE)NpXv)a8w7}ZsEEWIUGPHXn9;1-SKWT((M3n&qS2%gAGV+sF7*S`B2@_srDF+#mCx*?5<?Z2ih5HGYP-#(Wy;$uC2)K2P|-+<$n!>;q<KB^DeFVhK5hzYslK7%(phh#2q~xgQljMIXcDVJXxk>om{I&Wam~>O$^V4idu6OL+u_JO<<<8zqWJXhS-8HtCfSE--1IBTgJ0JNwAp8cOg3l8(q*MA-QuUVzIMgkJ^(*hr)X>Y>X|nUiJs7p_MR=uFkKKvd^-G=9sT#cTFKPi%p}fOzQXZ?ex#3YVOgNGTnn26eQ3cdP6ziA!$VV1cacC1xqTts2*9a^Nxb-Y8IfdSN$SCs);}Q7@g0HtM(fbbA$7E0+k4rOfeIiyfq0`mraz6DhZ_KEsC$mfMfEC=2ZMJdicG_mF81(p3|i1Th6!~J8bDM(B&f!DzS57yEy9)+Q$IhG6M1gsc?(5MArG-Aq*o>@n3l$RD6CZepX@vUy@m#l1}b4)9Lins5H`zl$-rb*H{1~T+~>!Oi<CsC_8|BPK2=wH^B95S|Kpi+OPDW;U$@pO9{!17|}<--b3xvAj2-<UPN9KsFXh{zY7cj#sp2sVK4P?+exL~ogrn^8kitym)c@ABq&TxiZSCf!Ds(7Q8#)d;7Qn1ia?W5?_#n#4~4i&avx|Kqd6EUa#wQ}pqv1r3AIN~CjiUz+q)GH1kl~0;|XQ^7}86W$1rkI!KUY&)Z3e_BHZR|p+Q|_PUjKzJUGYt%}cVyCU~gFFho43Wsjcv)i6_|A8kuD2rfTRDqJnwqYR9!oNe4|8N&^^j>Xl`1!l+0b$Q!1I<%GibF&X`f!9F+t|yM)fo)a8l~_G3SHWw!U$BUbyMfk{lb(!z_AvAm;3>5<O|5U*z1dw}UeW-tNlcZ6SMXRIh6P_ezqYFWPui6o_pL5~UnH(2AO@w0pcuY+TTO>hI508IlzQv+Ep~(V;pZ2tW;z(o%ulGtEahX+xzyu?ugZt!az!R)E63uuUlSYNK%14`038N_zwX&2TPc$to~2$jlhB$U8=Ws*yICaaAfY@ZN7ioF-g^P=_q(x)HYUi=ff|H!UXZ#heo|xT4|Zd93@xVEp!k@|CQ4salwRj4x4ecHw?;7o<Rur&{>;=h{8_#k5ObzfJDe0cCV@a<NKV#+flV_>ASv$ijk5K#feBzNK15bg(cpmmXDd8CKFCZl#$>*6G8y(5qTHaNqtAB&d2PDh<U#!F0y@`tpe8OT<l2=jW3NuX!tg=oDH6?ze8!c>I;AmgF9=PN?{(4@guI?}W^TjXC)IrMKb<I)h54c(jYxPVeAOaMQ>0><S?_4yt}W2KMKROD)B%lEUkSO*^8@JOcl%E=&IBuH^J-M<@Q%b}*O3eMYBl21)^;T`Z_ZjK-N8ME^6P<UIQ|nR-OJ*{?a<)-2mVa{G0~RU1xn~l(X<POQZN*V>`2g#KC@w_e9R5lnqaU1GSvU_rA7r?<|v;q>!Q=_kQa)d_nBz0Wy?|zSEIX_WQ=nu;@oiS)3SROYwT3W?^e-^$$96e%5*bX86ASETP-Ry{0A>qjzsY9uLnB}89yGWJcfodn@B5S1CBw%In-d<{K-fnlJK|Da@sj``Tbht2pX;N9V<?omR`pMtj3`FrN&2nH(B0d<p>16c;Oq1&@M>J=1yf4!L0#wWY%1XC-{W>w*wleL{+rYKoSAX(CkkjRR#=aPim1y5KHJvd2f;UIYMu^NIo`cTm(KyC4VDkMNTrk|LLNw`69QQ9$(~W7p;XubG&?(oYKWO;T9uBR4opT(EgQ~(<@mCc6+AMlUuYnU4+v`NV|#zhbkIbB4rh~yWXZ*h|zb3iV9`xL_&ug1nXX%%zNn6TaTokC<|p9xy}>Cwos%D#>5qBJ>E;k^k-)Bujeg&BgroZ>E*K?gz;U)tU{idN+Wwz$_Qs>M<oduuoq(kXe%OSQ><m3yp@3AWrqS)7{w~(B1gMel<|{Fijs&?61HpT@ITfj@F#1uv11_l6uCliY|T%x)XN^ix<HcI<+&X-&C-$`iUqoiHlO!e1gHW4f?^C3{&2Iaug;kl9%A5X=BBw_0%pj-<<ohOufby_F%x)R_I#Q~UkFk$tAbO3t@}$RRv@_EIwsYoG$DE>r8FZ(d~}G?OpXfUh&wor0#Nk3{~fsr<veAy4+0y@_nGX&gPaa$<wI$Z8w{?)dw2-jq^p&AlHv*6SvrbHj{v`s93awv=LDk8#uFlhW#=X3db3&!AAXV*8BrJW^g4%&w}l$1QRMbYLWG3C;S}Esp91lr&q2F%5a4+5uGR5O=ClS2v^CkdIFUV|$-{#v2worEbsE=Guu-`hD%!8gT^Uv;uhKbf16Ax{g86DE@XvK&YJT_EYJn51FVGwwmql;6;tXz?O{Gd!p*llm-68ta3lYI9qvHK$J9`>N@ZSP>Tg_~<mO&+x?PnVQQsRa)by`>7T@(Ec^?gSN9tVfVLDRZ<W1smd{SusqA}CRv!rdTfgrWwym}?GrF!*aRS4wE@pr&8d?q!5(2p##X69jF~pGffAxNqesye2-TQ@;b)PD!IDtD$_<`Kbzz4OtzAlz-@nQ>2mNx=d6>Wp*bh)xEY)sDIV?<h9P})nW)mulHdOvDlm$du(SjVS4r&KW6$SdQ_Yc=p}AtBCnt*8`Q42I5utUV!g^TkX~%g62-uVZ-L*PP$kh`kw(;jdSuo|Ud8M{kb>EptOBf6+nPE&x=xC0nkQ++XYyMan1+9<#yQ>u;Mk(I;T@BI`Z`vy`5rnI#%?+|D0BF23*T!Z_^!;ppn?L(Sz8!UN2nOUiA67)_ttN1a)QydImkc2G_-w4mAX94Twkm!O--CtzT#eN_JXCHF5nH;98yphn#g{a2l;Xe-`q1WC>l5{Qqa%_Q}Rb5D<<3`E5}UHT#EBLrRZyJ>y~jo=xorCGIAZ7D7jiq^PWgF;p4-^VY&Yq=Mz1t@nBb_5+f1zem$R)l2jAUO(e>!=q$-G3Q?OT4|s8s-T%BXlY8;*d3Zx*^R;Bni8w{l{q;N@$sN;N|G*zPu6tN&4p8^hztC#4LwOQL#Bhhulm_oNCbbQW*A^}J4`5B0Z#h=XfITO-xwUglwUaI~hTSo7xnOccRHAKA7F~O~TB*X5fX51>hp~Lhu*hz%7WWH~_D{9O1g=Vz%#y_I4tEeHu=sW33zAxnRJN-YK8kt(wY@^6Vs}BpET7+s=(t{O26MT2s>JBl_?UMS^Yf0m3*x?WfJ3}7XOtYXAKf$@t8Dq2iktX#*5v`10>6EYp`|J++hDneYXlBSxXm0OYm6}~u+yex(ZkY%<{jk@GMeHz3#~=X*NW^@FXZfAs(FdIk<Z>(?||SQx3HLT+BWj!h(E}~Mn<K`>S@%SG_w&=9Sxb2h`kw7(;pOGRGsRlp||bQl*Kpz;%#zJps{$D<KY{+0=)6irsgY(Zm~=CaFga|f@&h0Sv<G~+#nfYka-AKmnMh7O1Uzv*^o6nj~T4vIHa1mT%&Z^zUf>@X6%bI!(@wDb1k*3$<DsdbCoaq-`+Hb)w*{w4<%w^x9d;LyE3Q`Mm|X;WJaC^4&7BsPP9gQqnKf^VW==!6k5=C3Xd>1twsRTZn$fDJ=T8;<qYe04Q~$GUm*ZwRL3isztz~DD1eUS{eqx4j!q&Vn>-UmTA?k@@yseJS{%R;pyUrMHA-tooo%6=Ob;ENtws`SYQH+zjS~o-$A)s+9LzI}Ol`VVRa=g=MNwNVH!`+Or7^bO_-{t2=ffPN1BrDc=?{*UL9o{Mc>uL?^fKXzv=@&sN(xFweO5**lfBSPoH-1W-kYrso<m_|FE#k<gP89FIs;_-zR!KBJI}g1;YP967MzQFxiTBZ`ybEexEd~9?e4g5sM(ikE1Gt20TDs^nvYjHa50Le7@(^A20HB#viBL4pSd6|(ngE^Rr$u>PCyEwd6_rwaiCJ$g4-0AuoaaqYVp>mLyHO#1$h4Z_Mea;=gW^AgF;fj_%i2obyx%?gU)m{R*NLo>O()09h=WlJ)DVbn!|02IkUNdZYa#INlZ_dINEZ0B=yu)i6XgN<*io_R(4ZdG%&004~_Ed*j+YB$)Xl$wSZ5^fynfx8U$90(Nwg@(r!~}brTRs0$&ajO+?uNccv+>DKVj_QGLnUY}6|~Z=13H5L&OfR?95JHNj9omD_B98}8z+VtsLuF4ybmdngHxb516Z1-GdjKh6TBNaJg4;2lIYB|^98dUazexH?0fk=0MJthBySh#rVwCe4Qj-yMO~SD<Wr1%1v)PU4a(<E)@kvV*?_z~sp!TmX?+)xP!6Km(}HM+UrdTn9EsQQD|n3V(74r^o3Y&vV_Ocw$;Wp&cx+oOD`Ed`E~Lp9NiJwBk@8MzjH+cKndl;fl#a_zqjU``>th0#VCueJ7ixwtia3z_2vLE482J<ws`F@IA$ICH#oI*BRy|#jtQ?Hrckkssh36ME1qc%DmfNx5tuE=R!Y0TGG|+4734{YZrVinO=sbQ6{!gJ)k<$ZDeaX*+M#iVH!|z#$rvM>q5*^t{f09oq8m+PeELVaLcWq2-3gc=<fM|a$yH!(TrAvZc*66@S0LM7_1A1q0}hL(M^nRE-<7q-N1NTvK5x<8Bv`Q)EM#BB79jGm}`4=g>|X_1wil(eSJ2v)gJ4V`YPbi;W?B_T5gGXiias1E%ZS?gIk&r1yt%CVNq&zy9%v@Iz|FJ<~PYpa+C^SgXmL0^;v#jFb+i?Z5(=UCVwjlhpxQHLdInFUMW0In{~BpJDL9e{Qoxd6e;5%5E(!heh<#<sLH~h6mZ!7RZXg+zI{I0pXP3KwKq^lWvwXk*2;V9LPh0TI?&C}L6(ZPxdQjumJO6mk6*7=NP@$qoN8`da=i)K(+7iC%Aj$)_S04zrm8yCoP}aL56@fmHAvNG1w0kTDTgT@aNstomHM!k)n`ejpv3Ch`$$OxgwdR^S&D48J+L#U{!8J*iR(wJLhhv928&By8>S=H+gqZfyl@NXL*Nf;_^JSvDtO?6*<eAU*F>kwB4+^19R;N(54?QR?fV?mtkF>pZ`m}+Bt!87(8C~2iJ$24bruA{IFtS*J&``lo?0UT8fW**(;Rrh0TR$D506u*DLWgEQf>%5^CfX((RWwPgmlVSpsS%3%Zm1gn-Qc5&&s{FX{(+4by2)a{Z_a2E|R*Nxy$K@&KmpS;dY`>OGJw0D`wAk&+v4&gv1m@cSt1s;Rm&hQW(^!hJuJfpgMsDevTU~*_-K#kva(pPB-CS-KfM|LF~Q$>E0L`q!{a`&yl<J!G*qfQR->NMpfmEIa|`9&FqL@z!pl!a{^wT<X!vR3%lp$!L5HBXPX+}NUTlTflQx7cN}bh^2A!a3UyFUHO!KTa%7qSlwu@7XVh(J&}SP13RDIN{YlNcWo*l3jkONmiSgp6Ft<=&V=6g<Nge<Xt@Bj6kjqE>Y%mXkWdCv}YUU>6L&kSPI8FR1B8#P2LV_$#U(fb8svbmHmQgNbH}L!KSx}Q@Hg{$S{4`2hyRQ%c!|V6(yfw^XMmN5QihNq~X$lQT5qR@EPQxzK3wbQxZ1FdX6dra00w^RUUKeylC2Qo_^;J>dA_Wle-EB*^J|sEkE%qx<i;<k9JC?inf%MB(!Q${02>=;+Y>{k7q`%FG3Z;w{3|HsNX{tPBdbHv#&4BnZ?`69n$(xRhOU`CbG43^IJ5oM=?$4P8MGK!F=keSB&gX(5O&jV(0?fXpk6I)?svuEdmDY?L{D2ZbNq21#<Vt9ugcH_a0LQOM48xkX+>V^+McRz(`e;+wglS8IW+%@EMGN%acrC1*#pYqJ|B6T<kLrYu^9fNxb}=04-BqT&J^ZFrl2p{xV1Ad51+Gvk`;1N>*8&8KW%_RiaSj+DVv_!|kRs+op^gjXAu$%8G%8aIG@D27c0iC2@(YS9@MyFXDYXNA3uNGj*ucm$1RDGt36-YR9K!*q(Zh@~Rx%_2FmtzKaRm}5$^p_>x<k=l<x6phqCmW=|5pTSPH~oiT5|&B8XG^~42DR<C5xX(3!pIG+(FTQtT5=4fIuy0pC7Gd{<OT+jDnR*|8p1pvm9dg#<*|vtruQ1Ks4a1+fpcqjv|K&uW`!o<H#i{Z&N_<S*bBC+S@Pn`vo$bB_gT_7cfutFJvR%!0jb9st>fvA{I_0+#G#9!0FRo4^623n=ouPwo4fDF^g!B82tFGauyS}{x<fMJ{U<Nbul_qQm@JeLqK&983vT_H=B6XEG6U69eG3m@?`veNe&mQX5cf{6+zD+EK+>BBZG!1_nT4yD-GwI<eXr(1v(3Hr5l2(HTy36nts4Rfxas1;7!)#R@fbev@+0kxEeWrKJoq(f9;++T-ywPwzAxs0DZxV<><DwLgZP=1I9v_yj#z-asD)`P8+gMY-;m1Aws<x_Krd&T2%ng1P07G6PX{#wz&Kyf4!Ng!e3N)75mKurD5QF9%aPjQHsO;Av^sZIn|^t)rM(@v~9zpvYSa6E^?JzfEsuk_BTI@kJDud%MYh^K_0|Fa<p6kf_k15v8P7@@BtoCy%9xinT;t1!-X6@HFh!mA$_NWE#cF%!)qkJ;x$#8NVhv7Z!_8V1l-TT3bUj{SW)wXpP}Mm5yvIb8DP9>F}|ws=?E^PR`!ASo)pD|6~UaH?F8078Dn2MYvIXN9KXVNb4Y$Sm&F&3$e4&4en^lD+|%sroz9J~<T)=AG9u|bOzQJ>GJGHduX(s5$#=e_l<S-r_cK|?GNPu$9XyKVOXi%H-RPs<QWmdL3J!w3Z*73~7S@)U=wfXInr?1Gia$*<!jX+5fOfp?-Qk>wJyHlaovosGdhiU*sO@sEf~TYcAl~{R!cnOTMA4M2y_NCMv-R&y*XbccR=mD(qOllIXs+~lwhv`Jn!2%nc(zrtmH1^QEYa9w3sXg2*KS^5?go;&K0hK+Zg)CQ50fOt%N>nUTbDJ&sQEZWF6y9}y~S9$gc@QZ2fAEyN09O(3NV`Pm{qIuaQ_+m{0?bX-|&jcxX&T~=`+g4B}YcKYd*kKt~XRv>8X@eZT*{J4|RRUF*zfr-l&}_P^s@x0+74Aw%%bVEm-3dbG_a0vfvsqVHDbI-8Q?W4EJLYZ*x**3I){gJpy+laaE)apuSY;DQJ1Po@^-sc*#GF*7!lsApughM00(GFBh{RRtbV;1Ut!qx`>LnJ4)sBt?5H{c=KwpC@)OReg3#Ha2mNZ!b=0GZNFVVnf(1`<WSjorw9$b8?5L_td1>e$?Z;GNi?($@Z`;?6N3?2qS&y>=bGUJwfF(@M3C`6c;}x}b6DZHo6@&f*<|4qb*u=^SncuqCUT<4Lz{<ytdYBnHIg>F>P1eb*KxyQ67>hTZ9IK@JE<VqNym4XUH;&)!*Eo=LaO@je-?@_{l%Q};d13HJaX>-J<;e(wP^$K-$2saUE@VLxjMo&IV>)?pb>C+&I;SGxkeY>jXzE<_Z$!VGvdZ6Zp1wC_yqM`1Ixp&Gteaf&_8g22+5kI5DBx{l(CNkGA&MYJ5<~XUnF+Q1(Q)!hRgU&lhlG`B;$+b!DMR{*3~y-nwRSqfd)b{SD`hn-a?5gKkH?#J7%j%&8N{qs@=6^f^DAwgkuUg{sSKOTUL{{i#{&w&*y_r%1~(iRz6IPM1ET&g%j*UPKeC)71C+e$w~I<hI2iYsaj^qjCpnD^Zv8M=ULxCi7<HIbcQh-m&w1BSt?vKiG9L+10?Me)dh~~lsuSA;=KSPjm?3cTgb_?{kGDJ;+@;|9aIsAh7?7BqK$Ok04JclKH7}ZJ!hg7FPmb!!z7I<QMLU4$<0+CKnk~UVt8lQV)AQ6zDr<%558dhe>3P?&cA!$;{=NZrbb)?o&Iy<v|`7utAc+U2}cTl5f34tC;5xa8x>EBa;)kimQE%ZhYms$tyhS+=1D-C`zIB~#e2HbYkXiFxI)_)Bh-M4A@b;ea{S9EYb&NB>Ki$<_lEkNuou~U;iw}aUFRLZ6bfWLV}vk;ww1-`in^3mY|un_#Eg)omz8iEsy{z(&*u(=<!`#$R<EZ6`n=H&AnWu=V+WO|hZJ+2OLZf~u@R{~_8fg~HUsrHZ__$n(G_o}7$|oj5?7GbcdKSdui<AQY(Vsva~HI{KZXg7S2|~193|&xD23Rzy?6jcZr#gT8y2mv`XgujLzU5}Jyw*aDd4JJLaPNtnq>Nv|Iz)(=OeErftNV5QEnuqLLV>$*wwx{AwqjG@3TvjMDR0;a2>K1X>f$VX9MSBpQ{oWmDmTz|D)v$*&bhhTeRo&`EKOqJ$nHVUA!Ch9%!ocMD9Wc2EecGW`gh2VWaks_g87#M<InLKL}xX012(Pv>|OOe{nVxg(D?qoFICvjAGzD6c06>3icK!kKB&fg>ArQKpAl;l&gZ^|G!H-M9M@SAm~F(FwtP%!}yNrH(MX^Gr_*E5X`y@Xn!rZ0A>+1Cz>Z-8iep<F7;U>Mb-{9wH|5y_>V&5V#n1p?u3_l-!q4RVoH*ViN!H1gKsjqt|G4wj|3+Zuwprf6&th}Wuyzp8KZ|q3Vu2SxLdCI^n>qm+f{BJut}B(Bwu`I2Z@r5qTPKtow_QK6|E_qIxRiNqfM&Pz-{+BUmE5rfNva|VrubMJS2DX{g3af&u|SRiliBWnuItSnud)Tm>yJK=?A_b6N-i3C14$BtK`_jtU|8fd?H{qKQ|k17TTr%KqFx<C1A^{r|M!crkWLIaJWja1AjA@SfYZFIu|fC(Y%u{`d}wr*!yOLR7<SLUDdtlR`(=$?QAiDC(6yT_ut<`7;f=yJ9sDPfl`?F^^DQ1QdUg^vd%M#!Y4MN9$<OVjKsD?bwLz>`D?*Da)8=#sI@unY$0`5WnB)28XwO^V9V~lR^-M5QlZhLEvEtFtve8R0lo^y{T1`wwA8QJu*ZuQFbpJ<5L9T}8XT?xC!*)r(0H@v^9;hs;liY?8jjDiVQ>3CQ8WP>8U9StR)SOs^a7`MimE8sRjrnrl})-5UEhI}t$e+7K6U37{#0Ag>bq116}@1ZH6lwXtd=hSR~Q?CsMFR&hZJtsiiU;9*$7ml?0rL=lh8`sP-ORy@=|*cQ#R9_S-R`m=mIWekWzm)Y_8C7HA`0yH={v=6zfvjhM<OOP*k%INwyx=1f(i#t)IaENDE)?Q|cGcVky&e_$OnjgRb0``7fKo{M8q^_-UG~)8nL7#!4vH98lw4a22nDf@keD*8J_xVEd!9LE>4LU`xApyR?d(^<)6^`mG=w%-XxMP7o*V`TEXz!HEi76-Dl6kN9S#M!_j*CM{_NhocxcS`Tb~H^kQW1et-^D)oO`qutqnYy&iksAp6FkZKP~+y!4~csczi1!12|uCd<TmluH?@h5e66-gp#74IoinJxTNC0-c5NbFILy7(fj<^Wk;r4VEd{AV(abMnw^;}Epr=x9@h@pWs#5ntYSLc8^+*G*&FROdoOF_?r#vWiZdTBAVS4GrnpgZb(vKZ5W?okQoXwEqYyfSXMT`iIzbtUI@yLx6xD1o(qzgr8x%AyqFBAXMhzN&tnuNI#ep;&jCTk4eE<EVS#s%IKRioJ<f2M~h!A;H{zvLs&!m1m}fKVeGi*2}ZO@urzd|F!Nrixk`6T`dld%OH$2PZuonDfr5816`&Zh&<+}|D;qf-l%J{+iLbueR3SRs66B8<5c?e+Ac8Fpt0&;Tsm=N1O&W^^Ug_Wwf@ctYQW$5o!b&=~+n!^qMe-g@ji*30$y~1PfT>utlf<Gd$8A#Ct1fTL7J39ww%GzsiS7UYaSHEI2JMX!MnhEKCK{n0q)Sh*np4%dR@-hir@k^cd`F=g757Un+%JP+$Y$<GSdJpjX{qGrCC7!@&Q>+YS<YyH@)D|@M=_&2-c=u3_fS_7;w7|=1dk(zH$^y~UTgohCFHe?T)$mYq!&WRq%O_~r~Sq{;E*~pQ|j3n>|I(9VbJ0E?j$;Q(W|pLPLYW^Bm_|NzIPgDJN`dCE1moVv$w9(PU(i4dYn4H@NeF}n^tK>X@aTcAMZ&@J+Dz^V$wZ%7}zl_)LEHL$+yg-HR?armOzscPTH?vn0jyHA{e#F>sEG@MHwAsaB(6QL4p$bEH&n`WJO>6?~c)%s0NNPyv7;Go}pB9a2%tbaZJU`IFo=JOv;yKPe)g&VnDQi;n3d8;NQ~gf7?tOi<|GL*E#O|SCrMt7j~;*vzJe2FZtM?IUBLc9=?CQ=hQx&KItxmQhn1WrQ+A>92|fSuL2s>eDh+e4%CeUQ0OZI%$OHB+;zhb!vi}?jr~pPbvpF5nW+}CG`uHO<06Vgg(P#3iWm;yGQz9CQ5ji#bKFk}Jgjlu_=5P7U?4(Cg`oOcUrxL#tCe5;wcy^y{u~KA**eZ8pQnlRLrj|nM<)&Bkd7s9D1KTbVve}&5slkiIpF-6T*7BV1?XWFFEzw>n^QJG@yb%G*jnimW2Rj|FcBPy+OeoB2ch>0*1q0(3m5>{lQo+@o!fCY*=WE=?1XkT^LMXeBoSMJUs-rGYcF2WAo)kWLM?%ypF-UogVQdf5R1iU-w_a!QQC2B@uQFuTmyS!*7dY<$*Cw>ZZ<vv7u2i~^7+Us-5K+!#yhke-k&+Oq0<9Z89A!5id*~I@_<l9q)mgA@`-}43B21K5n+zdlmlsbCpHF}AX`-^ddnVv;gBbR5<3`ue<;;K`$u~jYJO_w$^CXAC-4IxH)G2vYJN{b1R2xi???z%W}je_y0fddWfe%}WOL~k5#qXuq~6RA;3VCp%(ri?ew9@!V+T9E%X&w7p~oyv(8*40ElZ+I<w|R9mnq0ZA;!-xgEygE5q^srOOv2RJZFeG_wvpg524C`$o7wXh}H2`HRaXOk0}-vaW6>UCXz6;8=SO)P+YJ&_rl`X>RrPQMka(+PXiai*tsF@h1R6AaK@2I@34YlY+;P}-2)L!B1Y3oK#ll#)ca{Hw~#%Lt#tA3UgoZ(yz`<3XqlH1rIX^%c*FL1?nx|>v2RyZ{_*-ra{wh2R7HAoNR0Gq@5;<ne3B^%exLf)ES;~;R3>nlhBHQ)s$>O_wu}k8{-ub;xP8^TMC@+8brVHjD4V!j-*qcfi2@4dZKwD*O6cfP(*8XDx74T8gC^>S*5b~P%7;>^PeBHBgPUL!CRD0HnVaI#>KOKlN4qZ>oL}g_)x^jzND}*bayGexv2NBi>Tsi)XDx%)bIPgfY;sh*#z?E@O+O6A1CjfDxaMU@Q6PxliMHGy$fp9)_}$WLgSWK!d4luiT$G<3T(|r<=CX!*pWz>Su^3|hkvQ6vYGZ$>oYE+M)%VaySF!6%t;wntC!U%#-qp}_<K&C^YVYB-Sa*fU*_1*++{y-ap|;62CG(o|7;9Gq!Z9d1jwLua2d$mLc*Q?u{azq*OyD#)v>w$_t4u_cAtn2}Y*&1tAM3j7>~oGGw%Q8LgtYl$!S-R;H$a}a`8D+4Sk{5^Wf9WgKhu?BI7h+84v(759|e;QsK0tJM0!hHw4Q@{fwW~t>Eu+~f!9~#H~AHzk7+|GPcJs-oK2r3<7fGQeqg)a8|r++{sV>Bze2Az7xNBy5YaK9!a=_~N2TVg*pIr4xIekf<tW<Asn0k#$wON2?&?na_lZIGJa(xC>YVGf7HtZHLG2Su?eS#Ge|ALb`P<aG-kywHaIFbbqRGWZJ9v4lppb-?mfkXGLKIt2wHcPe2QOae5renvz345>qIC7=_P|jg4g<|M<m--ihJLRxx1=;2P9&F0w9RY&g?Hl}9|j*cceAr#d&fqS%2s|sc!1z~v{qZOj3^ZzHs#R3zZYqu`(iDp<jhNk(jf6tw9_qzXBIc*qg4l$>Y71L@P>1OA7D*ePbE-=ri?3Ei?($-&wcId`eLgfL9M#o!=$Wfu2JD&mJD(@UbGOuI!OSe)B#iBRMiZ^jzO!P7tJfLR?)p%>^C~oRkobD?4#BtHbeN-Q0uKZ!Bx4%LMt+kt?#2p2cgA9J6FfmCi{G4y*eEK>MerR5<T&kL7^=aU1%6kP_;H?%|{g5m*rmhTm?3Hz^W)s&@ys@Q=1miAm}2wh*FLt-e@MpPSNw+2rDN^z#)KHwp*dc8XJ{a&?l6mbglQ?QPO}B(T=HVQirU9VEA18VbP##RIi`M(yRu}1VTTt)>8UYwpc}LUJ}pOK$C%R3K4Ke5s@%-mm~wtQOUqeIA-a&WwDX7iBgA2wAw)D=@;zh7$W`-oA&>bhWwab^9Uq#D|S?M^+*u9T47kO#{y_mIt?_rw;QS!S{{4nIg~-rz5W5!HXStd66o~VU<waxW;Qz1KszbgEcuFitPM%3qpOXbqES0&v}|$4zm^g!i2FKMOGfwC89P;_j7n3G;`<;I;;W^~i3!XATh;qCk1|e8R3Dj8U4kL!1KFB&avNOmHmcgs4f2L#00;j=Y_5loG+`|Lp@$a3&XH_)mb_K7Lj9?e;=0Hag78rQM;emtO^;V<z1B1gSZZ!?`b7wxr1Sw4Jxv3_$KPjEP!-OGznk(8O@(SmCQY<~M~T0N!*c}f9N>1)(ZK4D08i>j_-N5HRW$Y?7`I1n{r2}d$Wg@LaZc+Rwgk9b!1lul%m};J$pmTwm=SZ%`z>tZ7pQ!tPUi@6fKP=T_fqZd#Jv{QZ;-(>nC>8HOtmDOE_W<4C5JK^*LW}Fr6K`-5Z)@zot|nK!1_hSkguHjZDOt_@qokWHwG7SRpUGo{wr^cGLn9PIiDJ|se*F`i*or)bAkwPv{YLiHi6{!UK)Lx(0qz%$5y-Ak_D}p6?kAqtY+48@&uLjk}g`uWO<+*ENmu-bdCZjI5Z*45d;X&QY~9~6_<guCR~eLw*MP?4$eN)_oH3hYpodRrv-RREOGTgx%#vv3}(>lX|RS?lbS($`IWJma-=!h<FtACAKI$)uniNY;Na^83)5_0oBkJy5WnMVyz`@oWwKq^5u6K)uRMPd$6BYa6XIh44$^-ibWH~f=Ce<`%X~K&Z1lU4!IXr=7ZTq-H~J%9|G3MG9XWZP1xVsG^^~iSF#6`EUnp7=z{`>XTT^H;);~O;I;>14ip0#{%0*_;{G_<e5=X6CMI;-=8B@-^`qIDfhrv7XLhp%{WAhw|l>BUK%m+E}G-ae>E`kaS_<CezB{}JXSZP^WT7|4)jl~<o2gmHN-s%mw$9dDzFni$ukF#uIeSGf8VQYXgB-Ogl7f%~z5ep-LyN`L=rH3O&jKuj@x6c2!SMfap?+5*(1R}A)SKT&59*+6E3N8xMLSf>`{b_oI3R!A>fGHvA85qC#e1Oaa?&+oye@TWWzCeC$YUwcsEpfAc8T;2Wafcseo#l&zgd9+>4aOYt9jwv@C)VA4WHn;mc5}pjY_qF#A)nN=otCuCuI=+qdwMD4a4{F>Kt6i3Y?kq)?f6f4c}uu2mBzbF)I*Hy8B(YzP`WOzsLf6Na<*P4$O-LTFKREsgh&e!DMpWdNs4+d0%q*zD}{pLU*N%`t!m=7<STT;mok7!&Kc0)(IF*v1yX$qUs~(7awJBhb)s~;yGYrwfS(ien@n{Oz_b$_2O?;ETSX!#!vJoO=2EG8>7M^%DIgTd5=jBCSo&dR0X-<Qr#GO}>d&YzyiyKZm<~d@=SFvdp*BPFEdK1*P3C!JOeS5E233sPs+&2EJ*S6}+Sj|Y%0Id17AC{#=i;uT&<vh?U#ve#mvhU*gp;72w)K3-Gc+|vv4%_;7oG~kiHduRU^!$_zXFGwWSNS@CLqyZQnesg^{&v-I@chk!mNTLwq4*qWofW$*5sYR1f<+hcESEaev1*Lt?j{%j<6maR*u?7xl4sfS|HIJKm^C0+g1N-HzLiue*+tG=06@lD0HQ`@iznUfKKyH8pUCU+eXp()}zo1l;b7fcLOOAO5}(ebX=~#ZjPZy379~8sR%($jkh3)wz|55nV8(^DylsI_@1V|7ZX)nE7s8=Ew27BzhU?(2?KhLpDVcF7z~xD1Uo$Z!jSJy5Ts$~qF2F1c@XR2y5*;l1`(O_2SjV&@CLaoDHnO`V?C%P@C0R>z1O9d1XW}yy{66T@DW=FETPkkZO>hjsQdQQQaaF;T>sl^K7j+tbFfE?_3T=pAI7Co{kET9-3J?qc!Lc`cG$bL{m^wo7O~<E^aztFhU_cCOdl`BpnU_W&X{dUc<eII7;}E&A~{km;6>vfK8xcEc_s*Sux=vc4~@@wtl0~vxR1eUNF~?W@bfU2+)o7Y|9_)2TYnhrLMAC<e9gc)m%*ALAEP#iTruuVDEA^XzjRmNHF(;+u$CSpxPj2ZbOS=cU;>M$K$dXQ>6!1V=JiA|!|v0!)5gm?9m(dD5Vk^?@DvXI=^@Y&BK-nq(0Dv9JS2cZg`A_7mnZOfPK-?`*7~7(g+C#Y#}&-MM%tD-*Xfd8`5<3`vu%^S^cwzw@6chJxs}ktJi!ihpfp!(K!HCHAPKzi{1!Hfy}@Dc;%l3rw)tY_G9zieM-YlK6ISm>aK>iv5wN3ljNwq8pHNA1czmR1a-|;ydS@aCHqec;7lZ=pYT6K~#i10eS%k-+Kqy^=UpN;*C?y4d^n+BKWC-wT)FQGTe^~i^Y|CT`48;ez69A-!YOTCrFJ8UfW|$-<#<#K8Y0?TY$z2KyYREdXvn|J>z$#2$wqTUVmK3?z0O<HG1|OKfsvip}V#9$u3Rj-a-^+Z{d##V$-}WK=m3V<S5$r?g-INBVqrie(uVpMm|B%)~@_$4~FAwyEp08VcwmlIH*0pDPp?WNye|IfXBOZY%21vG&{=^#h8|_P7lQVysL06$)ubL*6hfdI+I6iH!g2?~w)Irkn1wZ?x4kMA;t1_NWaZqZqCg3w0-p#}TzPoc;5y`*5&&3S$O@1=~?xizim@HaKR7WrnF+NoPD`1u7yb|8LA;MNjK_NVFpr5etV9T;8Wx<dR3O(=G-E7^8FKdh3*C&bVKjTPPGy98`Jh7ps4r7?zI8+>OD5J|yCM@aj+ylzc<xpqB+=qwCH8w&%COiz&UBL7>oAL&n=xp`yp9Eb}w?;3C?O-Gs0)d0-b8mqK1Dwv6vM#z@1uOSD{VG#X=OuyELEp53-D_0Pl}IdvI2j|&$a4^}Rv@ud{fLw=(VN`cVF}n_Z!53sC_Jf_E}FA<jagLthGBS)66N!rlF0kf$x{cr_R;vAWOr(7F5SGgz=>pl!0Vo<vGpW0p*8Y&ed?7@ueMVyX+}UyXqy44VffWB2;iGk*&YF(uaIu*O1-$4Xyvj{;8-C$ql4R#Z%J~u*B2e5Em;OLs{|ZV34&<@bl4a0+{`#2_dx=yg2$qx)BgR14dYMh{b;aJAm}}+99;|g*y$UB&GNh(l|WXe0YgErcqt=CRs^%ST7HXxa-ba*BIjB#R_5!pK2{}|^I5j$j-rW7W2Y4+g1VV;ZV3>GH9gsUj78PYgwq@vB`)Zxpe;2}T;rqo!PeioekRAI=||ej*KV#m_i3_o2{>;3acP2yRH2&F9m0jgb+UTJh9bIZ3N??zooaSKOuMsE06dUg%G0>*5Te@}5%~LIV#1nMP7k%B?dzx6fiNh({sw{HmwiIYEN=fwQ7fGnOWEzCBQl_UNBb)~+_8<-?Tx4x7tA%?%#bHCUsolqZo~i`r0E96yKUNgZvfXAK(-h2v9oA#6DW`Ny}<bjle{1cV^%t3CZ~>=EQ-{``tE5)L{<T=AsE^ZGg}_*NUw5#+3R(a>2A9r(2sMiAUoDfX#zlDF~kD5&YLr?xm7o2bp<^`dtTgQ_p8Cj<kGMrsI;^4=7Ak)Ra?SWxwE}Xcg$zxU;XI%C-MUcp;CKyaHmZ)bBxvFQRs)q_%U<v1~k-^0XTEl9LL+@%h6uNod(E+jY5G~WA5+!t$g}XdU2EAESgI3)40QQ16%@b?!9;_vgY~8y*Z%q{&@nrxDOx*mPd?7(xJ8c5D<&SOi^Zf=D%Eun{QA@CI4yZVb@>38n<O|7mIdI<qe~ETh;QK$*s;aJs`y_DfN|GaLuOFj}VuRII23P8N^o?@*@o$KQB<c{+vpW)(K3gIWGeU=FbX$lIZSt<Yo{R%0VSUaY{;l26|hqY^cT`JWZtUn=h+X=Esf=0iE4DN5MEKWzIF8)PL0xC+UiETk0STB$_yYXbg@yKv=~A{T^R4(jh|}cR?c%qh>##MG(L3y@twYjIW;NUHoy|%+oN_y=9Ric5(Ue2kRKL<u66$MG-T&Yx_S7Dg)-O;HXqAkWq_wK_1~&22Y3BJwR(9R0da#hIE!C!RtX@ugq84Vq9K>X}Kgicu+G(rAObzDN!01jQ2YgBmYYTsbD%2;)nJsfRyD)b7=Z-W+cUFlg%2dAr%9zpO6FAhDJR^`U7`FG+Oq{(cu_|VmNKLxX_bw`Uaqdkj0BlVR({Wc9U2tOlGUx*})7nM~A+Ngt?cH^DkRKd9I5Z2TKS@8LZN-un*_3z5$8bv-%}qS_6wG)&inxu-UDL>R>h!^u96uXVSMvgXa`6DC7TQ44~8kJy@!Jw95*WsI$VM&<S%PiTF^MAv*li#i-s@`)ZdUW^z=}Xbn@JYI$ib3mPbSMOshJp7(Ygps+GHX4ECn{)iJAqw|oS$1*{`9o;-b6O4uf4ppOrNWH`p8U*1}<q~Yh;lnb9Xg+0_@jkh0`j7TT9N-MggLy3+!Av3q??`%zxYsY}Dj{ZW0!w-A10il8`x)a6H*e6)z=6{};3#kV`nn5uhOk%IVd9Mf#?T9A7usnGSde#GkY?)xc`Mz{htdFVNH`ounR*|ZtN|@hQ2FztH<aWcFU4NN_@hI)C*%z?9zt{0qhu8fBp?=<s7Ik^b9C&Z0xGWYO1=oqzP9uQYa}v@gr0Gg2P0K?7O+o+(i0g(vO;$Z!Q_`{^as75Gz7dg_KMH&!lcP{KfWM;8XN!6bmd-Oo+itq^}}3%niko*P;bll^=+E?XE~`!pyohC>}UYZMs@$bKf(Xf5i6@+;@<a85B(wleCV-MJDnh7b)#!~0y{AS-lpmEZ{fm0xB8{N;|>gd$H`cKVqkpoFc+NQG4TO%%LdCHs^lIlx~Kqkr7xuUBll2Kw~qF`VFnNwM(jIdIT0~)g3b71yg4f}lCF}!&dloE0J1nGa@kNx!tj!c`y}PaWEzc?(_sY2C^o2|_h)@$1jp+Q3zr0{LCP^x;A;mHmx3vsaEZH#XVXMiPG>Woy~0WHUIPUz*%(dH<!U<)n^5`QZ750ku)1GN#CwSx1PLbqkva(|W1VcHliVwn0kosv{l%-xJG*D!+AJcPpeDG<<(apc)HM^Kq@wLy2>m`@x%{#$xIZQrAFgp|ytp+FzR7ltllfY!wbcA$4^Wy4LVh2%ewQw3s8CLt86f-zgPfebI$8IE&hbJtjUG3AwP<TD0UP$O{uknTmdT#+j#~-o03*lAfBMaIxe_zQF+So@>?At?by;P2NEs|J>j+~C$o;T6H%g>@3>?tNZuPnOt>clVOyw<Q5ICx`0n|}4q((bj{egm%kzF$Zcc7|6_}DbK<ynt){Y?3*e|yr6AX*h6eb$QcI2bltw`sggMDZEH#iaV|S5Ke8I{RUDwTU&d%D7`hyNuP9d1?(DUn-QwLsnwvTPl?IZqDXAt-WL%$VOlLDY1g*?@Pq>^_eu5CJ;z9B$HBO6D`iv@|+c8AC7Kfi@%GuDjv;>29Wb_@>lLn>L3N})n&%TL4#4W&#k{&J~7KA4O2}*O>|9?=A|zX?7m!JDikOaZB}Xq#TmwM7wB9Cl06c13TXM|pxcv$RE0V@^PbWB`+?K>3><qZ)=)&eFf3pT_2g@QdkqHV6;dkM<d9X_Wdy6zO+4UZ_pfOm+rA9mC5A5)y(h$?+yc-$xjzJw7|FFTB+sOC9fnK*u;wTTArnGwS>+cPiC>X0B3*6aar3f9rd>x~hUAD!5vU1RiOCPr5GvwdT;2I8f&#Z%In#}2rUR#_f6qWIY1t#Y7BKwkJU0<|fYYtT81R~)9*a0dd*7d1hh)7?qai;!t8@?rFxN<x=D7-E2d^*Xb+LaUwE2I1Nsz#dO<U1O)Uqu{y4F@z?r8tCwgZvq<->~z2WO@6y5M7r^t4TOS<o7mx2egGAx)z%A7hbVK*wd?S3MTsh+7ag{7K>?l_778_{aCZAO2DQ+={P5es=hy>>{h)F9M(p)G2%I`4#d+=&HqBE`2CYrNp2(90bwqdrXaRoE>O&{b8l$17$|8wR-s-mEABlj3hXf91!F^*llj*yo@sv^BP6qI@NGe$k&m=%IW7WgTavwh(V+l?vd%{B#K_D`@<};>QLK<fe;<TiNFl3yK2}=9=$s|P{V9g8_=NjHaX`KgY5yPOdCWOb^nLUxuSK{?fD+=+Vp<F`k^Kc>H4i>b%=K_M3co3P;$xyfs{(b3SR&`Ua+ISC-c5g&F%$xj@ppa|J>mS<O-q9nmx<$*tK?Kx3OV*_<?=<dHq;?X8co-KzqNwTIBR*l&(LEbM8J6Eyt|0U=>Rw=%bYy(P?JclorA?%A_7W9Z*=1JHTN<LX^F>)I*w-Z+&c}VfnQa&ak*Z|2=xFR}YejW+}D15OC;T0L!Ps8y)d$pZ2I!4fx<C1ACOph?|~Ox$ZQ3>`(=il9(vmq*D^?lp$h!wYJ9E--pVPc`1<+APjR@M0ic4>+;UsLTGnkpGexs#rQIgQr{98v0@!qo}p?Xu}7e)Az)Z58?$lY?;G4TqYz&YZyZ2r8g8+UQmFbkIBE1=(lyyMefH59C0VcI<Zmzd$^KovfV%AJ3PUjk`)JJQFxvvt0m^!;^oT0%Vy4>qeIIEQnJ)^{skoHI-GY8MO3gHlPEKzDyoC)5c2y`0L?WI7t8j)dfCn}(Gkdaayu_&Ra$#Z=1SZi|Z&u?6xzLDY#&H<m3^H8AF*S%g3&TQf;dmr-J%N>WStZ6yR0k^BtF&R|>X?=Ub}ek-Lw7o2Bx(Y@k@TFN<~1>f*r(jApNpu&*?&mvZ&<V$CN5PX^M!&BIh;6x-zeF^^6fRa;%v1}Ds;7+T0TsQJ#h_JLV!clm<6x_yF>dX5SapQ9pr>z)p-Gl$5HV#qIarLG+56s?iJFX8`qhLn`rur`gr={pDF%hTDwOaI*hp?i-62|gOTZx?eXGQ(1ma>{wt~&T)<@GJgl)T5<Vv^{9<+7#Ye1o?7%+pHB+GnrY)s>X{go_GaK0m5@%b5XWZ)w_du`k#D}2=3)jDqJ<=a6Ti`G5|D}^{#BHAxDKl~z@!pu_(z3&ku|5z1h!<h@OW5zUIeddm#jFV-0p82DNCBBDjTD+^^)!B#+bMGDiQU3e-15dm1+BsGYMQ4u8B|ZckKxQ4^RuFbl%M<6P*OTXW%#<D6)erCpra@jhN?gQT7-Qs7sE-MZ62jE6Zia#t^UIeIdPpmwAlcCe}?>Znfc0SA#_}slXPrr@z!|w1}6=WmtQV_iM5{;BvO(#k=g5jEigKJU1tr<>?QkkF}|V3Y%a&zWCz<QSaVcM8hDQuak*^;nO&ql&8EQL=!bCu1}y`Zc>?I-xtVbRe}%g=5!wls;Vpi1^o6W`m>mx@B%4$o(OhZ;wc)M#pW9!)Xp`xxF_s5+8^nB}j%jU<?f{zs4Lu;GyKe=>rn+q!@AkJZzUt$Am3`Ug8Qj~X`z;AdK(TKO0t-f+*CF584*>XG`f2mUZK_rL-pt*IUIioUmi=e#5`umM;8ka&5E*fEQ42m320!W<c>ASjgR9$kNa8h{v$)`|f{X6$t<CP5IcHJ(wt8Sy()0Rap%R&;A@T+YaRzeXW;FumcD3JJjs^4ITi~&ksc?PPmsEzq8Q{dID5iRVU@~ItFJ`VO3bd9_t<86)#pLs0^bX#Yj9fB0FKP$ChQ@gSviOfJ1iq=oR7G=7k9Sv;+((t^d7g3cCh`IvW*M<@lw=>>r|XRaa8Q<LNW~@mi1l;}`pu}UE3j#(QE^@|-BY{A1Zw~d!w4&{n?ouFeq@cv7bu=1#vdc7zhNbmlg(NRG^9&?Tvm-M;Uzvp(e!K1W#<laPCjs&UL*92<Az$vJMPf$F0C7u;S#p0ZdsQ6Yj_p%bA`X!fM!$q<cRL}znTRwR3@@RvnHxSX8!=bRhnf#lY|ezOcTf~69L`$KQ+89y(3L|d6C9?GJ@4+Zw5wJpswa&YI*$e$hyQ3Hu4|fanr-l1q`xs9Qp5Xa_P$3qwZC?yz!zAF%Zcp=OC?2w?XhGIVNgd?2Z31u#q!SX3S`nYPNsDQH8a`;tzarR}*Q@84(A0sgYoPL>TJW-;6V20p>UOC?MQwGdB?-U}_I{MQMc5Typpf7_?oZ7jh~GBEBKPJrsszGa80~7;eTQtwdd|CCd|nb%gSrMoOV^koUE;V?Kso3(!b^!&%E{vf0(yW1b{=zGP_6!5q*+_z7hZ4*cNT=>~qj7%+tm9%+5nR2v!sOski?=%5a635;B&IIj)FCh3JP71ZFQ)S~|;ktdC9?O)&h!<i(!e%!P5Hz+H$5cq<55lXrKsFa}nUtXKVW^nJI6YIeq9BFu-x40$Z5H0w_?AG*+10~ybsD)KQV;&xwRi!u3Yu5{5k#C}X8%>x?;cWJsiq9I?N-T}1$TO6-BpyvrNRWplz^4VwkhTOZe%!}&j6H}@B#B?Ppv-t~<8pwg3Mi%ou<f$w%`LlYz}T%nEui#@bJrMDs-<w21n?h>1T!pP`+0jPau*QN|8yNjAQv+Y#gIwGC{e;rS82!HVTiI6j(JYpWnA2~+_<}M%#nlEYKqJdwF;J9;Nx!4K&Q1dY~6YAb{NA|bAP8l>0j}6DGUwm-C*V~GWI1S)ZL_5slOr^^kkNrCZ!}oLc1B+8b>60rgkY40@roQitey%Rbj_5s=58FD~pv=EP%8>R#Sp2gvey5)~^8)ib!T@(Q$oF0E01b*gkbGgtY}uEUUKHT&*M-A726zjw%)jK!-7OdtS|X<oVe+_pRsEF`e1jd=-3~%dmK!;a9&|L1&$`*FhF?48+7n4ROxZ^(d7MLewAa-WA$y4979pm*l$3W))Gb-9T!Z!9Y>y6=rWDRMXm9=KI2M_j01ahQ=%<`lDl0<!=6-A8WJ@fieCD0nRrF&yVE5C*!dBwRCksaV&eswY<~xE#d|z4qPYiJ3SzR7dxXcIvM7{>e3Gf68Tcv5t0|2f1}f0%52g;pkpDAG3GGQ3mMpP5WOg4^VE`qMUeob8)eImw=6p|dUZ{!IC?P02=%bmJe;xH$O*ovgf*zNN8mW}{Pnf<w7PQX1=QNU$5gt|ISGk7ax5>6+>eyN-3)gQin-iIPj{BxV&RP5s$kC-5eqsRQ2;VF4Stmz`DXOJ_wyr%7jO|1-qx_9AhJF{BWa?GuL}#n3k28tye(U@t~#V==wyc`C2>!rvc)?zh{J^P553<}8fA+J?#2U`$BXVV8QJARgs-Szu>`N#w@ynsx)M;j<Q`adnQFhMv9g0rISx}GV%^l#Jn)AK|KnGwdUzO$Au)V5Pl_6gCHfBrT{}Jo!zW^EC~yL@_i{-h3q<fc{a+iw#<hP0>A;!(0#A+0ZHc*H00h~cE*paQCM0lPT;G}jwTKx5#!`TuXR6myUG5HZ!#4hRuDcM`A`y{+4U3vvWv))uK!99;*Dqf?dBj~&J&rM-;<i#}!4?i-h2mAZA5V#X_acH^3!JI$B6nMhXsXoeRSHM%MbT5kBfenH54Ve0d7@?hzzQPzmC<|=r^m8e)l6Hg7PV=l8_|v-BE3Koi@$+I5#-JCo82yrqN!_Jfl}n(znV?r_&9PM=)Cqvq49Rby`aJEF9_^I(225gB9oXWmjyMyr?@UM*mPlwXSxBJ8d)1KPqa|RM3Uc-7hEZLS_5VhDHg7v2sLp4S^d}3gd8g6A(f0#mOTv_P~6k=Sy9=4(G{$vLV%I_m}MCw4d|L+w#8So9Tai84gK-JNoNDGAn4FR0!p4%j*}qQfw2<WV@LS@%*~~f(XQ)JikO-nrKX!d>WH-I-K}3-s@Y7}tnB)-fs9>2^=)g#%)(8)sJ1{QokW}Gp#-+_vT506oBI)?5ORcNizqDwK}<{zy#;@qM#hDC;W0WP=|MBjg}CvT)IJVlFG9m;dmXx<0CbstGZqYJP`Y>1S>|<;V+chVn~rM1b738c@gNlgEi*JVM0~@Y0VFAn(JTKO<HXigt3<eTlmSB#!r3{A#ncx{B-(O6nt5>Sxh9wMNjjDz;egLs_(V&i@NgJD$%u~9D~(nFK7ipP6wplBzRibg?Q6LcbWhAV4R;1f(_Z`*FOqs$JnU6uhp#XFjiXo5;PP!zI8c-&i94MWfEOpzZ|UiF(eR3y84TnJ*^kSk`R5JJmTco~{7pXt^EeAAAttLVK!CeJb;C!#KbE}Q+8Cc$|4aJ&v=JgTFF&%rZOXIMhoRE`g*xw3lLgH=UezXC)da8WD85j`mDr1<!iHQd`@bBo%ZJM~j(%d^>=E*7AxMRODS|OiVK^%TJ(gLr?0mzy^D5N0ovFZwhxh>=g0n)l;PeA@W8*zX2Pm`;Mjen%;#g@%XfL#pOCf<9!p|@G0uUnhxjEtatniIRbg>SFMY=E%4r>e|RXbTd9zHo5vrsgl<D>>@v7A)LQ+K(SNqzDNq?}3;k(!J`X`iM>B_|=xQ=SZIq^I+)ENmk+pKGwBoT2>|E*S&V#H-d6jq1&2CDG6Xix2YfO(u&-`@EIJU<v{FD>@2twTZFB>3FB9k6N~s=Mz=abgLe!#7RJ(H<iZy9vSi)pLzFMnB=LLyn|r|?RZY6UczyFs~}}OuW9~sbvxTHNvtt?R+BR2>^v-7xZ`ml6j!1iDz5UOow!7>E{87mP>7#H%Qn^Il~4H)Gp<nw1uNxJB)-DmkQE>|$)sO|1~3_{HW+*!!Yh4-j4Y|QOhmW<=Pa`);gfKU2g+|{bQ70PD}lyf|Ji~3^8T|Agw<jbzE2y;pSmCHs3Ig8p_RD-vb{7^@)#_shlj?T(C{ip16}8N00|{=2>M{%u|<p#gW>0!v@6lAcZ|_-iiNhGB#K95zze1Z1^#sj*MO1+JYE5IYBKXRK*W)W$7zCx4ew3hltEj<wNY+L%N)NV$OjD5@zmUH-juY2CC1)i7Psiud8(bj%N4H^$hb<DKOXoE82n2!iy5LfUy_W897XQ)a->=1+w&M%V;kxc?9oz9Xao@Hsfr^dQI=OO;6<SJnoKQgv#Nh!q_8K(=oaj2S8ti*hDb7m7m128Gb_@*KEmw`8HDEKE(((<<t@Rgag6SKc$bALw6yiw(VEg+Ie`t!ZDZ1<{AvzNp`DnueU=IDoaaKd=d#9)&|DL7(Rd4Y#+KU<&JFSVPHH~%Q^z$&pfXP&B5-cV;KZEVq)~tO?5K9Cx_v?E3>!d#S=}IkSp`niF+vns(l$1>D7)JCf5u`~f*{d9$CzL9dP&qL=C4?9^^xC1`t0)<S+J}*dfASi_M2G0U~(OV2BR-1M3ZVCkaQA}er^mZp)idakpa%{_TW`HE4ZQy$ZZ7O@)T8|rt_Qh0^qDNu%J;xG<1M4F-w|AT@>F^QJiId?*+1JM9L~3;W-&t1|WESF_a2hWCuhuO?#n9ynYXZ`bJhqyAhfVgx7dfOocy_2!jua75)R`MlofISQEC?&V{37tPzJP*UDMz<A@srX15}Jt<@O{LBXi!9g68p>@Ws<s~$6yE#*~4Na#%%ARY<+rCqov@#}ZV1Dv#zAE4E$v>Zr`x36TQ6>NXy@tcs+VRSBG4S~G=b?3PJj<>aqb&TTMnQ{qCJUU?T7uZWYC&$CxGnuF*&g%`EWtR@R@n_vKNcJ+LobQ2)y(FV@CxP-|PpgvlwW<S50{H46CG{vU!3-D3X@lsHO0PrFi9xvWH;u4=-2g{E|8<D^=fa~MGmn4%R#1bbW65y51z3S_WF)ZMU{kJr70p6_an|ktRK=vth?G1eu?LW-Oe<++PRD2tj{3Rk{Z}e_vOv(hMyMCiDlcQ9ZrC`anr+5l2w)2{%KQul#~V+?kx<w+KF_$?LVZ?0lF%HeqVhMiOaLGb?)>i)VUGAw$<DyVK{4l&avR`x_lwxY4O{))Te^E|lK>y`HsF(3dNFL$dmzGu7N>>R3rGPKMV{`^@FJEj>zPb<0@qoq$=DU@=3P%KB^^QhWy-`ILgV;$YH41~gys$SN&-+4DzmG4sBKWnprD-nb&YCl^dL7ls&OF3183G?6Y%)^Uh-`m)L`(%{0g|8&nG!SgyJP1Eb2f<c)kCSh|7gq2qD+Y#ak*}UL59sOl%p936mXDc##-~iP&4;en(>kqG4@n1%sgZ8Rbu`xflw=bx0u5b(sa{$M78nR|^rEZ~(0Ry=1MYSZpkf_!>l863SN41JsVT1>2d1j!c2TckCV%(X6s5*}Cd1yiSX=RBs$H*zE6A9E<FTLyE&<<u7O;s=|j8vH>Ae->rj-olzcgW(@+O$nhO&a>W6mEzZJyWXg<n9(`Qb7{DZNhGp!8Nb24cbZ&`Y>GrelXoYpttrng-|C(nccD-d_V^vXQR>ffI0GKMika_7w!u8EIKJ}P1D*~#LSQ>b)L~iZQ_<+AZ0u~uIZ~WS|H4^kEG|sh%nOG<M%2il4T$*47woCbBpQ)Zr?ytZ1mvuDrmqpo(XsXlpwBPNI8Wj|hY19euVa6%dr0waO!)jV*zV<N8l0!%(*&gz!qg>AiYG11bAafo1Qd!vV%Q;2L5W_`w=>>k4f_=&k7M!fV`1B#1_jSy{T<pcLu*{xlFn6QY!>TUGwjXGk5_vH?8wE`qgu|0H7>*%eq$UhCduw@EOe+jXL)OHGr)d_6as(-*I9Y_$8R9q2MROzfJFi+QcM1}$lTxpvq<g5LrG5ol46YbZZaeILQ%Po>*w?HN=V*#4H1QvhM<L~u*wYM*fVD62IMMAM8WChjAA!?b$tAZ1*eMb7KG07#R3QLUcMoG5T2s{j3U-w`4l6P^RQP>X!Lih>GJk{+c&%`R$d$zdLH2F2>Tu$ju{=>6zQ?cnb%VGzlLhZ`-_vY@4_PR5Jewk;I}7nWq)GWG{zyI_1kA`)b8<>^&x}lo2B*T36TBT6X?Y!vjsb-6DC~3&O~h=h<tM3q6iG-~H_Woaz!5Y!I?b;)>R^3qU;d@EbV*YfH^*e9#TJvpyqWK(H6wkT=3UuCBun)Vmcx?2#xX1;RAy=jogIdGU328l2fuMbEGI9moG8ZM|MF8@&P=4~b>ol03HpxSF#e%hFz8&k=qbQjkDxD6hHJf30X+2rLvR+cmQ8<r;{{3z2pP-is2Y;FrqyK=8#PLR%dy3H_w7wrdiYw`3JpHDdZd_Zg3KIKN?G8D&+o;TIo>~Ofi6)0oH1QVuM431Ppa2Rv!i@xeJ4owN`yZEN(WCtDgQ}N(v>@M$`p+_`oO8Z`fc!(f1{GbF|iM_aqWi)B35!$L+XgtE_m^P=uwXrE}$xCiTqrgcZ`u*6|X%jl)g&?4yjgt-muTiORN~Xn0ghKY!H^n^F8}ONVVraAZlgAIqpI0Nnf^5UO-GDZB^J&mFJ&F66^;+!yAYx#+2up4JLJUYI3$~?3?}%=)P{vN0U^}%nnTY3N_;^6y;ljO80LHa5?nOyLA|R3w6XbpSz2`F!kRMaPQ4H^05L%9Q?I^XWPqU1Dr@jfoN{#F~s4ul<j6ZXOd;^ffD~bG&-VpR#|-{;dW-EeA4#WAz?&@z`sW=p`@Q(F;UtW1!!h4^;Bj#4@Wl=mi}rzV&6BjCkUF-7;V+a128H*w6!c3&ZNV!%hoKz&n3mW46SNEsGwA=G(A8F1||EE4JIIsTYy!HhvsS@XNeDQTJ-O`D;neV>Q#9yOKIi}&_PB&s+G8uXrizuMqaz5!5v&YjfMkc?fX?I1&1iFMbX{UOjwvUXN=iD4dYM_{S3r=6#@?KFo868z7HVyq57?3^L$5<8)-29`z6y^kKz2JW=xU-)xKo*p=t&Wyu%}(z(P^U!+Wtd`N1!hj~C=qDpAGZ3WZV|Ag-7X)-{v~h9R?PxFRZmH04g!f6diIQUr}R^iiK1#Rv<+7i;eNo<>M>Ak5CQg}xFvRC}vw8yGi8taKsZChpA--|0+#KZS;YHFLSaXldwY9kDSsA7<sp5@TUS#*}UDc|3aTp8{Vq9YdxK(ETgn!RNS(uy_A=OmV(9&9uI8BP);a8v}9Ib;&p?UY1H17+c(6$?Ph6kDGRz&_0dP(pM>lr58IEOtF%0!}jBIq{d|H)0ti*1|o|u8#oN!0TGIg{KD*>k&JBNXkf1<pLEIN&e8EigKZwgKBtU;_NQA=MqW-Y>N&#yHI{vt7T6e92$;aXXN$>_&$2L&pV^{!kd+Jq!u&wD9Q*)BAcH3)03|>0&jT?cFOa#Vqs1x|0@xpjamQaa>b^mQVGch~Brx!_{@AT!phNb3P(Q&HG~<$4WG*9y*8eQn2&28utx4Yz{|pm?mU_O4v=)5KIeZ)G0G7gGS>O%skP1bd!NUqb9y~lu>05-rCbKB5S&YCWEU+vd2{o{RA{wsPvwp&Ku~@`yc2qq1By_GOg#68xfgd7&=>f7vVevA~tL#vY?fm{J)Bimm>kS629!LR3Rg;GHv`yezjSJF@j47&5zl6fR8D7e|bym%*&u3a{{($iw7%aJ7Z6Q@~aRSTgaGStXd=BQAz#=nofThZ-9!sxu;>*`{DqDQe6~F@^ar$4wF8Op<8L_P3e4iGYv&x-!=g%cfRNe!s%S;TLp%FVo*X!5Z20o0=XDA&UP1W~i*>KDG;qNdYh`pgljK0_gzWnGE(cvs&wy0mj?LFnV73iSwl0&8wQ1#}09d3fdVUOYOvs;$Ygk`NwMOR{P7_Vpev2$2~mgF~7EPz7>B+&Z6n1<gmlh!*Ams`wav$?`^^&%sI5BV=|yX^<6L)=5akUYMUFmr%+T1oO9Q5AzzgH$=lMg1?0)_1W_#EGqAo@fY?8SS)e48kqTLOs~xQRV4Pq<^~eyxGLppAyIRFmNT5NyQG1e5lHmSF#}=#ssM6=ejOLBo)3txdwiF>CWjB$1KUzo=_#4+E~Nc7+(It>xD>@_scP(Ab~2?aMOA$r9r_^Bx|Qq@Yd9t?_tRQ=dq)6^N^;?ut<j#KacC+y#)s8S{;-!2fW~eo`#PoDR2~oLitAFx~NK4`WY=V08rEaVF6%-s6GHYUZJIgq=Oj{(2R%Bo&HHASj(f@-gF7S9ggHc4oKbDE=KDWR_|5h=Z{fh;Lgyjkmh(-hE$qvRJ6{El|(s;l<YQJ$FJKEvLfXQe-cvwfPq;V07M9lIsgG4*j=077#3adN*GSj50{60CIGMls}-j+Qsa%y%RW>y0Tk;)(-RA!Yu*EFg2Fz5&>5y1sbUpM=sDV!O7qnc7|&8PcA-zUoxW-jgWOX?){I;df{E}l%<w#On?ZOqa*TxMGJbT%Si3<?C}@{uI_BR`(7O{(58wA2JT*O=Fga{yFpBN2vrw<HB}~JGL@K2CvxzLE3;l^cTciY}zlb|f0bTGYz6e?^R!NwkMLoYgc}f)PZaVcJ#fB#PnhGT{wiQx)PKS_EhMGgT(yGUawl?fW$99}UPF|omnB(+e1vB>%N#5$*!tRn&7kBNcw{yO1*7h2zie84HT(N}8)!zwt3=@5~9)2W?US9buEg8{%YC{uBNNxg7Eh5I~15RiPoEW$YVc`Z79u7?J=FH3#M-NT#0q|6d_nP7UV<HX043yJrlv*xG!R}c>=0O{%K(!H<(=hlY-mTi&u|u#Ga(-fx4K_4RGr?5r<#v{xRQPa%lE_lxy9B=I4b4d{v`EbD=V(JBA;(Fs==CA*NgB#@o*t(Q^~K}I1T+G*fXr(O8Gj-t4CUoUKUJ%?5!#6H5r(azW#^vEJ2zj|`RnTtwQAOORe+pkA#o7!G<NM$U}{0sLvXG81o28W@|_`*>0?)G#$aG&bShZB+K%cmWyRKUZ_Q`yu;y1Y>Iaj;2xawf+8ctkgoMu`%RS{Uml2=F;L>9x+l0QUoyK(r3o#r?CZ>q{Ih}9_m<>PNLjigM2L3n~enr+Je=w5*n4u}g*Cd&29F4LEkmae%KB1PYcGA^WLf_w7P>GMCW8>~lqe|ld0A!C2RH7YG6?rloM7?c<S|!Q0-+QQ*KDmZ2{NI&~MkW+pI0uJtVCWaY2o2Ob;0Vx|xjvD0T6mm6%8x81>aSQ9yfL5t0*0539FgOYMAIlL8E~pqZL9-DKCP^Z8`ES3)9=Lx0t$Dds)=h)sf-$8il``Xt+L?rtSXu8te-6HO!1X%%ro>2aD3c$tRsKAc<;BY9$-5Iyjt=$|GM2?#8xV%NE)hhKt56YIOp(s##+v||DHLkt1}~DdO(@Zd_%9esj}Tz3<$`IMuav1ZhBLw>Gs_Y0x(jzS;*O2NkPde?)<dOIzo9<XR2<0EQc0qD?1DUV=`D2HcEdD8(n_A{DRl<spVWBieKj?4x@E}sM7L6J`aW(zb<OKm*;<d*_X4sNO$&!O0C%!&wvGz)*7o){nQMCZTSV^p7EfOX8BUb_&FeJUT0dU=_@Q}GGt3oVquCz+`#yQ(<!9Er!$G+H7Hi4F6Ff~iWN*(ejV5XY(Wr7!$i0ju^=WO!RZ<lf&!Snw^;ucL#q^JtyM={tj&Gcm9Ro7s7)*UJ29wsA+A50z8_@+B$ZoC1U_vEGLXRZRQtnE{&;~sE6oJyP2?hNW-KLH!;=C8AKxaHx>|jv?95W)jmr{BCQcv=f?$(JV#b%WmJ1~|2o@bVwet=4s*ouoh1v@`RqPHP)s|CQl>@W<E>BXzuqh1}2>2pHWyT7h9oSjjxfSXyGePz-j0kUJ2EMvLWpk`3Tq)j0QfrzUi4*fr?50QsAvQBGCe&eEo}P|c?x&X;5E&{j_Tp`lR}9zwvvp>|e#J-K?4Rg~8|FK9Byodv(fke7wW^X;`j(GP<vDn!Lx{rdQb^8=Y;b_qxb5VSq$6iW(}(e7(A@JF$akDb2Kh4sZv789P+DaD8uavxAXAc&hE0S#(vtErdC{|8n5VRI{-(0aCP7Ku_0}PhuW*H^iHECd_9^L01u^@7Yc;DRd}=Jg4#IMl;w=_>;#J$j__LKcMI~KWfNOnn=#KF}ImTsYLD`M1Q05eRKy9Pw%g^>SqlE)3gaVrEbSgy9l4?2tUp%NvqIMdT4wRU=+l)YEH?t<TxenK2Wu#V{u=_;toyTOkIA9auCtDd(%9K({kx}m4#1T)@Up&A+9>yTk0&4<_0v9SW9}(!4x?mhW%or+6L{sK-@=7=}F=dLwphBUK6QRqddcqblqNZs9m>xn*(l3tW;Ysxt3Sr!(B4iXTSE;1Q2+Aij*M(74yVwlI<s%~^nyZ0N3rof_RVLNLL`&x~9}?HG<axpi+qnIJrG<4qV;V=(v;&$571D-AV`FuTm*;~C6C(;}5E>mofEcmC!J*O7A%t7M2;j7wXuAIEgsun-Tp&ga&@cd$lr&fMh(XTu6f!Xir0F<qKNy|n2NS@C39Fg0=}pwM`mZW<C7*A#KL6WMI8l}gmC-<vV4m0a&HU-#BEUD{?}N;myLqRqf(4uL^$D0vx7s4nPkb>BA-HRT6{dEHTq14coOESG*yi%^@DOqAdZ+0ciHs0v0kKfIL>emCtm`xSkL}i;evW4YH`}b)EeSCTry=Ia%i?RxoHf1iPK&c}d!4tfYZCLY^Vdqs=Wox7$%;vdlq?v|#9A|9B8j0$jbRuH)yZH2jx=SUIAMYkVq#ZQ4?sBaxvnN60TSsGf`o$Qn%I>Ilq4ok*ylux%BUn)IDvx<;D#gTIk!4x1Rq!%9uJ%j9w0{#Tw#L?L~v|qWVkv9H=ZHEicBGc4pxwm!VB;_F-l_EC_z97kBJs%a*}QY5^)I;qT9!XaMcy-Dnw<33^=HOEEUkD0-8EnARbynS$<vz)5TG4GVDw;ww~%n-kaP|O8L178qwfD`Jhr#DJ2S&(d3uP{>3syw-IQ7>iDWWCitIrC&IohkX2_9mEX%oB750Jz9y}@no+u^8@0)S70JPUW|;GIu60%Zgp(qWLDvt6g@`b?t`KYglT{=OM#_wQv$i0s3%#6-GHJz1Dz#XN2MXJ0t>!0Gz_OlT8a7asUe_o~t`ZFhcw7~WV?v=3M`9A{1uD4kycd)f!U7XK@bK+aAz>^mEPoN=(L!Wv`S>M^|L(j{+cxIWephPfj3c+^t<#Io%4PV^w%vl>8AJaX=#)FV@!q^mwDh_-UkXc^s7m3@9@p;8Sj}6;GPE(ISBUX*GS;P|RAfMz4^v4MBoKb>J@4S|b-CUREAOE~-_6KKUS+$@*fAIvYO<FRS)XxXFLW2h&g(Fnpo_lRSkoEG+Z(%|KfRjM(`;LKqH4FkfiZ_cqAC%^8O#qeb^|pT-qBvz9XA)cclPVrxMr`le`D6Hr?u_=y4~n<Sa0}-79JUqhxK4a2ITzCb~er<^8+S}koP+-95j5J?w)dr3M%DR;cmOe_-e72OgpsW*>>&N!jNwuYXMR%PZ#dlmx<3anDg&2s!DRRaC=SDNBFDIAqMl{Q(b{^CAy3As=h)7<8$*frjg$}Jn%uz<HjO~IS!k#R|}9v@2LH4U%qwj@o-vHXJzGlN2t-3*$pg36+&&JJO$M$tP~lX4hO>c+1Ga8_i}?CONjZcIZ%6>^K_Cq1FAl8+iNiH+q~vlFVMCY!%Ws>!qn+dV%lK-GsedKl6~?yu*2=D(>BOR+jcw2F<<wRA2^b2V;~=v#=)Um{clgc@3vB{_)_)bUv1WQ-0d-43tsZubH!sT&XvS;wc<EBRnC1XLxRw0JHO=>R~2Ptsf8?5TF6>yp=#Yb{--S=Gsr5~Da`fmgw3}#bnon|fLml%t8ULL9wU?XLAyEV(0UDxP0RMBvTl8P-5)OOAFdaT`txB4l8F%qhYX{XJ&U?3>bkOlOv%wmKiL9;B8BC{t*>hYWpldvo#m)ZhE=STD-9GK6@&`iH|+mr4<_T>*UU-fGAGtP-k?Yr%LT(_P>_fk$%4Zovn7{^!$LGV+0X#N2@$ODfS>!_U0W@zFf|L_;Qq6G)9tqvD>8!4Wv6YqhH=09QAif72WEhwf=PxJXHEasbhoaMlq)!l@FpV@lMs>C7@arQt?pxPbXIExY){=|*Zf98D3}C5AqELnXv-&C?mZ)XBX7Lz+7(35-j@~Qn!~&3?z6>Z#I!KizHjv{NAn@XwBP>P7(u0E)?!LTg^+x3j+rPyl2I|iO0cU$RpN53l#;7e4miQovmd{V5JC(W!IrUH2IDe4e=W9TRH;--xlD*u@nU7!1uKz|&@7SUN;8J&NqWJkkM8A|LklBbTvk%7%fx!Ys7y(T22)e(qLk9#r4(x=g;DOx%uLEv5}8tR<+`}17$p}OV+Hf75ftu9*zzT3EA{P4$&?iJu2e=qlL(1zH_cd}#@5P+8VE$1NX-Mu^2}o`s_Au-E6GqO#DE5jjEYP?ZJ=qy0>TElHB-jE?Q10tgds7O4b(s&PLlmS`H)Ogi~Ha{OEO-ROx_neRt%I;$i-ExUMszN`*BOnQ~961yXOwwm!VtteHz_&#@G!$PZk|y-Aiv|)=Tv<Cne^OA+s|3%~cM`V0PcM<FH4QUr+A>Oz*olR>!(ZlA=s|e7NjQA#18}=<F^N$NH%C_?qtOrsbQA=d4H1^L(z)R;qhm>x>Qua__|YxEYIU*b1i<+06X;9nZ$|3^~8a-Y>tZi|yIy?LqIj&R@$LSRyA&P75!Vm<-zH?~vRVr(WOJf6ExQ?g@J1)_vQ8aSA!=a@c?47}a3%e-*w}UXHesCJBTfP{2usv|L)8KC3ePUe{G-{p9yh|H0+=RN-#NhyGxD@cDDx-3OsRb-(Kx#m5IqNi~w5)0v*eW@E(k8I$8_!vlgNL}x<-L~OSW`8kFTzJCXu#|K$||9PW>G5)S|2xDtJ-|^@Bk(+t{-D}V6?)VeanhA15Z2SEY86Axd2@oYdd|ZD2-FNMNuQkSo`y8P<bpBU`YVoe~ez2FLuX97*c=S1ZFP--_{1|~WiZ#F^V)_l(F}c<p0~DaKq3O_UI67=LG%ga-<*(Yjnb&vWy2h<=qrV5Ay7#f+s*8~ybcV6{eQW>i_V1LH8|01ic7ZOv^2z?T>9l1PI*J`}4KE2@Q&K*@5~gz$FnQ;I433VDsXM$*8jcPe%w+<E1_7E44o}C4UX^Pj=5#R<$O|K6nsUku!!V>v%XD2PH)^?b)JUca=Hjl4YR`15{+k7}RD|clh>b}D#KghFhDM3$01t?Z1_Z7KS_8|<<-$HLB$|6x5u?=KF?8(};{oKQF#YDSwR6sK`(4=JCi}J=NIGUQQm<8+0+Ip(FPt~WIH9Uagp-8i<RtSlxw@x1*f!YiG$47Rap;WVpuO2jBKsnu@`JGxi@I!6lA|UOUsxs=7$jJU&&P@Q)l*hdrBWP#!pL@Fn?t1<a7kTMn;5Bmunb{L^FTyab@AS+UDpS7aidU<LLVfTQ3#|Be2nBro=_jzM%hM_NO!^z2)m?^q+BT>9sQTMukKPYA{z5{+5fd&45wfI$?8amNa+Hn7C+bdwm{Eqq-OqhQQL}5m%AxP3${LOYj$tYTYqZ9wy;hphHWE^)yU!`S#*8P-@O|3i1k}kS8fBGbF6e$JGLtVpaauT02~;R2m~^DNSvmjsPDQ+Xo_sS%7XY$GHVCxUW#^Tc5NETrx@v@OSBd?tNI&e%Y35*4e)eba)M?Ouq@Z)MLsvFUuH!WJq)`Ic}H^yl3r6tfWBt{*d2EYLa-cm&<ai&)eI`PE`Tz?M~y(2ya%oyzHDimKgp#p&$u|X1YDjD+<cKzi2yf6rMt{a6v6)#>)W)ur5n;W_VZc3Yt}DVVDB>MJ1iNz8`1V=Er9B~sLP1(*I9I9blkn?26E-QH-Ob_3Y@xSDf5?%zN1_v+dmF53h=>&zL!x7m`IL+^3-rK)0?4UBQk^e8gFBvI;RT-jI_UYctnDbjD@HgdKNbu1aDTI*Bf|q9EvezXIMqd)C0{;T&x(aX5AX7=R19~@DOdWJ55!SVdox7+G^s5>sdq=dh^40KWdQ44kMXC-zlOHI7F|2K@xc+4?>ufJ~L+$eQpu1W9uwN@5;QwX4`I~AWXf5{xwonkSgRPaN;nHcht*us=-?D_Tq8ZFA;MhSkJ##W6ios1~aS<8om1v%c0}6IiPc~)-INbKxaV*mM*Kmp`Ui{9C}g=+r*}E8D>4eq1aZ6I^n>Gzp(vVV3dN%`~$em;NE?AI#ZHL|MxR++1;V_DB6G|^9C-@v<Zjh3f)PKEblZ8p|2Novl&Z!hr(gk(%wk+5eKuaA*!S11(yr5VhG|01Pr<dQ*)tjPBj`qoRkvBPZ)ccV$z&!i?Bh*cG#s0QC~-dm~+=T!`w|h?p(5BmwZa%V^Tm>zF8nQ5Wqe6Er1B9mX;6+IUJ5tz#q>v17lQ)Ydj?nINBj?a$JIOubymd5A1ezNoH@sq`0vkX>H6uBxKU0@kNOWG}gEVGHYp)8EN<C%R^R(Yq@Q|;ck<34VL!E7~usfbI9p;jDZqJ-Mcg5Jq^t1VX16AshX@bgbem4CqZqx#k34;mIz6nEtC_QVG-GUYBPN`7f&}L&TYc>cv=5`0lwZdWCI?JH-?*dC_jR*Yxu#W8<0xO@!rI#26y|VOMx<mx>@!WV=sr!E|<=dgb$Hvl<BDx@w+n=X;I~ZWJ%ZIz`%SGU~q9%?~@;k8p51rF}omKE&1!Mkq_5(wSRhM-f$1d-QAhc2Q&eD1{{4(j>gIf=o#7ab7i;72R0<GcZccjsQnQLNZFuF_tPS@?@~GHA?v<bt940R6XwEX_&KPjT3{UX0z;jFF76{Lj|7LzB8{sRHx}T{#WiTBy|*-!x~c0{qLZ!j?;!*q0lPfcz@Nv0dz}bDSI@C~KXh27+P=#1&+ZNy)@A41m3lE2mFrnM47~{9kGN)Nq^rG}%hE^uZ3k^mx6Z81mCKkrnsldx4-ugLG@Z4qVm(tth+hXpOyrPHIyk0OG+pIyiahO%<#JWFjq_9on-lq`0;lIDjfRbO3Prmvy#tXcvX1&t1HT^FS&?0nY@)+ufe@u;MFy{itZDajEm~t8YgPSO_RF+*q48l?l4xDHKpqIgIpB!&ug$XOIiH;3t2D04$%#S=zhw~y7L-}{2$Zn(6~Y9l&r!+Q3Z2GJc0ONJiXa~#t*$!GxHP#;)I>ER*VaxWKDf2>DeN+vJPx<sUzYFpZvHb3g=a<O@Oh{F-H4ZEtnR$%hNMaJ$EU;$VE{8Eph8A77VNe8zd$jz*EWN5%dHpum%bZV?OU;{zF!4b+k>{_0Xob;w0a?rV+%z+T)cV#>yx<#;vu9#9+{j5MzgZrOT0i|ob;(}!i<uvu8!4h5Zc)S&+SLK^g?}=`cO51cj&!Lu#X%hwWM*XrU9F^hZq*v5bQyiJAXLAM-c@hD*y_~0^M}heNChpL)QEdl6YgT)*Ca?;Ts|jHH7QRuS2PzeK;1zil&<(!YX&7bQPhyE~78g!>TCXdnErHMX}S!B4Iz|8cUK!35!C}bwI0*Lqq``!@8j>=5G?Fu**s1B_`(Ky^IF_|156~myCNd)M{1(`^ZE4I6r+vAuEHv0s2Tm`>!OjvnW>z7_@6ecD3rhT^?)a8=yqDqQbMCUatS`SfMh&%uvgH00b;N35=mVv@xZ4NeQ`sP=U3ZVz3KjGQd~6ZChw{)+lfo+pFxd1AeQaAhmkSW;71GbXj?`ohnJGgbu=pB)#x0tWFOVVVD!tuy~|}bAEm!pi#{JGDeW$pB;ONjTz3O50NTPl>M5zR~2lOJiy@HDkih5n**agta}-@K5e1G)MVl)?vT&+w;a-EPmwuzPvXv%UNlQDh###+`bBs#TWrsA0)`=Rdv7xb^LgeqLe4&j8v4nBOcy8bHGmxTt>O&K>0WmC%;#L*htI`0?@Vji)}O!1!S9R*Nr4nZeDq7#`e;D+%!PL>e}n7^^^9Jc!8w0q=6`FPp_i5uX;6(iA*?aj0YwdWfKx`upXlwXIUJIw!te|dre2yBcEfJD0HPum$gB)T3qxTwKii|?A8YrcCa%?Ml%t*{uUd}VOL^#dHCt*f7{rq1$ZB&&2|W!B<)9rAOU3lI3amtoEU8`1>bpyM2o}a0cMt*!fjEGZDkcCzJ&o){ef2!r6R>Ll3}>{eSKVvy^{WR!j6M8QYoacZ)kdGWpm=^6wKCT}a$Fq>UPV!<-u9s?akuBYrN;bMNR_Me_(#$gsAHkn#9s9ZD<VLN?>b=tT76D=2QfRWSJC2E2-`kFMlcq<1HG4Z!@rYdAM@d0MKHN`5d^V764|ZRO>x*GgVOJaUDZ`zt#(OA$;kivcIW5I9ca~{&oLX+4I0@X7x~19?!U8?c*Opoc!({8|6UlVk2OIF_Mm9~68d1jyWOIdMeaU5s7g;BEn2>?HclHBzsXTB2ZTQ6LK`T#>qyyvY^|V2n5jo5kpZjX^{JO#-FLxPJF+*keb?%<TN5a;w@s~3ftg76x4+U$yWz?TUb^hbm7d!Yv3FdhOQcf^)=R6Yp-kBgqly&r!*+&WfHCZkO|>TjI*oPKhp$q%RYO&v1e}7)=#>V;UV_o{KOyi29^wL)5W?v>1Hafn3<sm<h9*d}#29uckv<lCNnFiGi96G_l3%En8a~9w<8~bp=~$5k3SG2c+@>69`59ukjWDqMn5wSw(A)b9%4ciucoxWSzc>baj<wGD=n(hWSa#xZpGU8`ir)628#VkC{C*UCfqBI>n*qp*l<6uYxE{#xrsRLRdqhTw7vGFyZjw1syREdiqY8QbA&3i36VX9%fd5RRE`)c`i%A)Ffz6KZ*qvKnUQYuo%|32Xxu}*)dKoq`tWDX};Fo28iJ_Y`t{zLW9B{Fa1Gc|!Q2L|nC$C7?OLOzx;8cUhCGKN`T7fMu+>8UD-ktBq*Ajx2S1lsn<k5n3`q4YLlnmxsPmxP0{I6WJEA9SJJ}4PB6-1l}K+r$`+?D5CTQ~pbM+`|#=Tdk{FOvSs?N<y-y3nmzR8vgb%_;U`u=NPknD3;tDD{Ns!=L8?-;J9n699e75dz>()bB^BuTyLQpNZA~e6fBG4KBiA9aGZqHbeO6{551B#x@jSIhTUZ0u_s?%j6s;fgU&sOP}r<IE^9yH2sjp7|zb(F`$ZDkd?~p@Q6RoZ9~6?p+9#Tx__v!zdpP}H3w_wQtseB<v`qcFpv*t*FuGL@~Bn7%e?O>+eEj4QVT@9nY;MT3HfU#NNES<>DO!Q;EsKe0{~AL-`fKyXKsnE3kDK}TggMY^S}mzKUuEi=jj_jQdTYr=RRPKO;cQ=Vq35jcf<G76bj?mHI-aF8RNocM^XkI*p;N5B}t{L=1IY6TukL?>5!X|2B_qqMMK?+Q%vWF8}clDJg|1Ocj2kTADq^fbm-jA`HgFt@o;5@e!g=Idvx}pkH!e>LyY125so(IMYAn5W(>}VkMy1^+%RA=Jr_~ARL;e*p|d<-4lS#p7Dpltv{TdI{kC?c#3v@HGnys?fCwt7-+e8WK9pw>W<S8>8xNWanUai4K=t3{7wtqBEQV_YfxcJ(LHXV(KzLQVq(Tvj0<e*SINXuxIDi&v=)h{3z%b06jNgasw(5O>!*v{O$oovfSdD^+SS3T<=>S;C;}_3}8;1}RI#W*r+dL;~C{<Fj%7N)cFCw-qUQwz%{SskzQJTSCMwleC%9%B8^0{#89%wya@T}Yoz0}ZkpVe+?pg4gm391HsY8(Y!Bx2UXyGYTOOp3!Q($#VMS#c0q;?JdV5gxn5wJi`k($<R3eyVgrPtQlPB>FjmpB#6#-<1A!AdaIB04fqcb^`2dM+z3nTh|RNA~Q??7RiM8uV0Zg{MCI$vRD=|Fs>G1r55QG>mX^7Sy77+yK2bn>rZ}6s}p957+F@8at05-G*(}yMXbbCfn!Z8GV<wsK~vc25w_`!b0@K?&~~|x3&uKpRJAXF<@eGC@uPLWM0g~gO8@l!IuCq<VGf}Kn530b90e(#ILhJl1`R&{7%dJxt?f>}q=sSP$%(eF{3q7eMGY$OTaAV`q<hW4lH6MaVdh>JkTLgus73rrbIA;Y)HmABBMViyL&#2&7BnDj7$S!AccsX&r3TSZPfwH(foXIR43MZq><(oU+f^z21V0D(z(Ad{0}UC~_|Y0D56#xd+PeP)j6!U=jfp(CG}2Le?voBBlljHi@o-~iOW^N4)jFiT+`#Tg>Ra%hg%+~m{vCL}0zUK!1;ui>*u1C0i>Jh$pu8u)H>?etQTi`ovtc3Yf6r*T(Os@J-HAT{>NFW7CurS<oWk+Ss}EIlU+23S3R-*WkN|dO#|P7vd8S+UgHaiph8vj-^_?=LYV!`oGH{56rFLOJhChoX)7)&)tnq*3AW`M`3G&dYw^-v<^s=|X6nuV@i4LI9RrVadEuto!95qDOIfSFS=~P`)&e9z?$Zf_fB>XU${DcHUTys=Qg>{&Tusk0rX1Pev-|j%5c!7Q?k#1bs3TVuVx*(n~3N%U|4+wogT3FH$It&gEWVgY3Xn};2oI@1wKTQbgG^vmg`^+DN6`!9LJfV0Jgl!cfz^3wUgzFh917c{(pC9CorztZI&ZL3M69q>wcXKdk_b-kQD$xALT2=5ydxb()1bw1(E`!tQzE_|8O7Hu}U7!ls>nXO3kmF0!({cx~mE!?@BoDq+Z%{bcGu@y+UNuO#xqDvgY~z~W8G3M$Y=$wUd-+4SPk%f&*slhmhtShvJ^`Q?Ci8x_Du8#%Hf+$KVBK8&w9|VA5mZSuRB+l*ZB(J3s?A1cIg}AjffV-;-G8CTx`H1I&072>k<gbR(3dF=KWlm#X|_Ex#dD)Lz}&h18+ZNupbjtaXt7*bisj3F%gp8!c1Lv^Q7@z`4eVlKE)(N2Z1S6{kLWb-XTPAGvM0OqsTJP)blgr*#j6WBWa-a9e9Ykllq%|P;o`~Bz`9u|a1pF7E3QN^p%BLz$%9e4AqK$ONh$OA5sHg^IYwAOElL7|^hTj3RVreItcH<Rr*g<39!|(=%f$O@$=Qd2v)Vu^l8+Xp4m0i4!qQ~YVnezmUP3vd)g;LpK+h}E;pjz3aCQ?{$*rQ&+uz7bJB4~32l!GTgxG{TVNrtRUs%}tyH4t6fp}Z+(}muL`YVp9SZt>OyxnJ)F)Eq`l*6)_@E|k*X>c2(##ry((H?G(o9Kag-<BJLtZ_5;qC_*#vtAr-M{vyu7&OB(CYSUyByS}ReybV-SiZ}CH4b=jlvQ^mXve+mK;3;Mk%3gPkhysDz|t9QJ9EeP0N6SUxKF3ZvAaw&u?xcUw8R%X54XC>x!dzOab7?t#J(u>aLn8YD0!wo;+@t^#y-;j?Wb>il)7rR%C>1bZ1&pYZn%psu^Vilha}AUuzKcqXZEs3l+gJFi%pQ9^~Sx($%KHhnH=1Vj2I~JZH6`uN2f8x%^Cz+CHU7B?zOa_>uh%QC^bve-@_D|w-2cPyRo|Kq63mL2B4UcBzBz`su)%RDN9;Qubp(_1aCx54?(fAn)y=fD^Yu<gFgz;_xlt#qM**>)=(IgtW%EFpOI=cL6_9?1t(*faN9u|^Kx@JFm7ASeJN;PHt_BKx`TQ?)m^}5FG3;m{|mrqSh>07gco=QQ;g_IH2nc$2+GAJm~rD4&a$Hoaf9#gY?(r8jjfFV8F(`rWE-4$A5QpdbJlTJc{w-8w7(%|sI_+yYOX$#WPR_N1dF34xLah2rX#xWgn+==Ui4QM^8jBFz|$bbru3RjRM3Icwiz8W)fSG?EqjnS%a)0VY98pCN`Q=|k!}`d5yOo%qSW*p8d&>D+FjE$3L7Y<sM#4X_Ju%XK%{0ss3Q1)8mF0Z>>ztTqJSoUH%AIO65dp%IeZZ#5_K5-fHGrov?e@x7~Q&Pq8}0#J&t^_dPdqaswUrYhvq0}WGUE{ii(3zz3}QPF4u}gddx&-m!Vld5qGwno|mJeUxX<3(BLSU(-ihN3>j}DfKu9h|5ik3bBh=v;e5QUV4VdXYbG?$4<yx}DUrM|m`8mB7BU+z%ZC?hsLIifAM=`~NK{-@%J@!Za=#8%Qi|R@{w<M#l|~)7?A^q0_dM4%i~$AB)J0AV;Uqes6WzVCTL4@=d3J1z6a^&%h4tufCi>pB<m&OJ8oR1Us*Pk~8E`ls#`1{GQz!A=i@PA{hN=)0#?f^B@WS$3Dfxl20+c0rv^J~q!BGBWUN?*E94+B8#jTzIX0a;fDcIgZ-bjN{2`r>9jbP1_APFbTQMuwaH5b`Yw{#m199ma`;UNCNS>)OV2_3=;x)V}9R{wv&X~+$LW%L@|bjCL#Vs21Mt~&51S0&^1x+Yx=Q}D=wHPI;o=ma85E<#uu4F++S*QS{`9x_aaDej*u<}`zXn6<8QKbmnuVyndar_RwB!r>iKMY!^!DS8=35iL3;RECoPQ)jmDRT4-`ZWLWH>7|0kikX^kf!0$Zkyzw>`#cxkEHbkbBWj^od=fc6P#^N@H~`;12(;!MGtgh{Uu6WgVmzD$$1<CUT5E!k0;cFHA;v;c&$*nujp>Dtm<fm$!^EUHi)3O2&1id92VePk++$QszK6rS1CQQUxX1v^NZ5g0^+eKWl6^EA?s4g*6UdRaA9|Zd=Qc*gGd>k=gp)O|b#UHNwYg%$@(DIY_AcK0qS^&QfjdHU`U-&<_#0~fEAS2m9?pDC7%DVhq?-eeqR&TirGXcC&XR5S;viPv#?{=IfIC?7s51l$-j|b#W|C~`ci?fAokD09zCx8GAp{s|2}rw=2ZB$nBcv%Z_sUaT*!rRCFHCj-F3BW+=y8_?_2@h?TzvWlwvd)^Pu-vh)6dAbQ7H)u7EG4}DWqKjFBsqsOiB!c&TX(DzOM^-OS0gnqo#VS?d^aM@)#+Uhj8F2zpxt1uh-GSu1KZayCd|;xIERzrzAzAx9(ntO+q+qDyIc1ej=t%w06x}K`--^TFy{!hV@p2H9ul|s5R*rP{4TQ0SFN(c39z|5Dsn$Bf}&3{OzX8aCG_RYV_!LQ4n$|`oRKiu(-+r_FaB|L(HYn03i)XIPQYy!TVWhD7vqvyw!iF-+_MhjoFFd8~)OauO=6MuW<eV=IZZ^6atIRw8u|7kv;kzvK+@u9WDw;5uJ#<h1=VK0aJ?zktL^?b0UV|KMXq=HyXCa9$+OX&aXZ%3^t&Z7tMeU92N4r;(~Tg+YvekE(pyrhOU6Re5$~JUh3?xFWr+H_@yg`hjJ|gj!Fqz!)^8qhfrm`drsaiE;~YhgK^<^4)HLr%O7~#^-QA<Z_5?<^6hnyLjk1e!avjHH1ti=fSzJ8FAI4jd~1z6WtUsQFwn25j1A{3X|n{}S8nl+2)NwRAY$2o8Y|zF_n0zZ>H;zRkN0=~zH_078+i|TT4lg2o3Xd?Zy0zWe$+}gc|ITg8N#l?Tnqd|XU583+zgR`+?buk;Ib~u2C1{S4!-bz8%y+{C&0J<CFDw&LVR3kR#kjxlgk_Cgy=gI?`;XC18cvNI|IXCU5B-X3#0&Lj!X!61g6PNnE)sSmyI)?D+_t!KNz&_iuk@3>eRg(qMKnU4&`C?llHdNW)}Z+9|OL-RIR(aI}>?tnidYZrJXlDQ~#LH(diB*e>4445sAAYv{Mt>P9Ur7OkELQd0C3N!;-4J22>U3O|H=2EBt7uPl%lzAlfFxe_%y5=R=%yNf<iU-cIxlmK<Y^=+u%Ue0;P7a+3V_eHEd@d!-VEeXMP+83yimmq*xv(-t}1EvjstGG!yV9@>q8>8MMLs&)H24c_tlp%c13xFL2(#!nGbjnV#w$j70aWdqY~*@9pSoWCVeoSgCEkw@{fQSi=B_wl!r^@dh!I4nul?Td}^kqfFVaux`Vi1(Z2FL*z{`;X#$aYV!mCn`%+XbLtG{gAluuB7^KM@E0Siu%w<ui6BxBx>=Xp6ONkO0^F0WPjQx99bPN@24*HAyb((C|}G>JWY>cH<i4%pg=RZh?&DI>k`-1JOIvjCRoqtwpf-VV+<z}a3P#({oBzg#*cX@e}clB@%6SdT!jjqIm*wJF!93RwJ-7T!Wz7-XZ`#e2ckgEMDKi1ajK$mHOZNgF;;*I9i^?YB?!OPT&;lfehGjm2e&p#eqGB+ul_i<P}Sg@Mu<p=iDMlCSz$*B2@kQuPZ(%K<a=9QucBTqK<#x}XeuSpF-i>sh*bhNN>^2(CRZZ4Qe4}Y_9YQXK8!r)Uy2lf?mBRwBHvu`IK{x{HpXs7Idi}bq(;V=QyIMgz1s2^%(Zn?|3#z|Q6ob`$e%~++2KimgDvl0wN83V+9+eEKdglNl`6LX2n6&8vtKza)%Ns-m|lr{>el@MKOgy07%3+j_fg<#F1%AT=O5`xK=3x$L-+gS8w4UHl(%8&S3G!GDE=WCRcCNa6)Qut`ugQ6)?2fK9neuB*#Y?$ad`b4Rbw3SWG%C<mQF*$$;+uP@{6$)x>!wAL^Ts?GxoYMFu!$ZUv1AAY?*7{m^CYa3Q4?b$|~)N{?aQt$V3+fA+SwM&E%oY%rNR-#A?FG5S30UzIE!E)z)rxEdNVt+r=AmB&xMeUVM7{fEHCXL%v<`xK5MyQGz6$%f~wTcSZZS$ge9c5YvPqgT*sG+O7WP=z?B-^h&$SI4y@`8buAo>1Q3n?r+dG$oSs<CQ^##iEnsLOZ-1?0#It<D2c^O2M`HT07jqZ7@<1wf#h|7tR6Vf4jPStdLlGiMMw!rq>=l((Qd}IG>4m~U%R)-2aOQD$_Pyk6{}eNod)$W%Hw-o7eQ%Rb;sZ7H+w}Iz6uYN4k;y>y%-p-$a5uilL+b|q8ghgXoAV8V{cTwi4~%(>=!5eP=rO>SZ3EV@QnwrKBDbz5a|*@>V9h`>5f<8_s^}0t0|xI4Bd+czVVuslJYbm)An~!S{Gx4K!HUQS4_yN+xcG|?lv{a!@!5Fi4GSM<k~6Y#>*H?&Anke=9CO!rP)EYC7wHs%BEpTZA~aasjNn4e;aN4WHM}N8a~A3L!i!L75enoX_yJ;1sIGxW!ZzgRAhrxRF&Ra+2v}We<&y1^V5IaH^9_-BQ89UzGkDvi;PmXk9M1y#m}%2h0t8L>>TJcqR1&bD_DvHEOT-8qDfDP(b-Zz8gq4QKJYmIe(<Ql#j$EIoGZL9Pj#eo;hnM|Cdi(#WtTcwLUO0{u1=TtnCbEowe+AZAkOXZ%j=td%r8~G;7F&<(Y{0ql;E#yRnVYTtE)ZAh}s2Sf{)>TJSfMFsaR5VDa^vh5(l_(s1PbzhfmACfxiA)F}2|Y*sn-I4KP4oZz^mfs7;0?sj6P%1J(17zfk=wRS)>!%tb$tAJ;3MJses9w;C)N_!6apka!>Uzh|vYPy&iIt%7nQGmvy!P?y^72fVHFXijRq>A-OrRE5!;Tc*{@AjWE1P!lTyjeX&uwCyLW=h@nt23WCBL^(qjW{Es;iN>}zT9+BxApM6;Umpx~VI_l|i$YH_{C<Up4&MJoMvE~kiz}k~7$goACL6#YHhp^hd^jyO>Tp_6u1XcmbWCyCJKE@=B-pGo;ZmsF0c{-wpFHW5NKBBmL+G^sy89h$o|G+$BeC?ZALcuAb`9YldPRnAyPPTTwJ0eE?$mUflX@892N!vm-_a$kI*TLdNt>eaSRZVduvtuQG?#v$;9LVe=OX$a`r}Sso$P;H9|f{fH9zuyXq8O3L>n^f<oS$v_*_#xr-o=+f+LME8>vn4xTp)eo*bO~xWRHGOthi?2GaG<h2?ofM&I8Bc6$L~jGSxjb9V$R$iu9A!>Z3T51!H$Szn71sQ5-<#UL&s!X|XhH}%GKF{0Khm^iz!oq*VT5e<f`lvlCEmM#h8hJ}0$O8$jh1geM^Q2K7jtBkRmCKfsBC^Y6UTKzDKif={R1L*z9;pK1+;tL<M=8IBx{%BS6wn+<5wd@FiP`gb-0lfq{lnE7x-&YdB@gp9!es72C<!>>iAP~Ar2Chu13a7x+8eT$#^SBMG`BR!YUk%N9xsO+UEZCE@Qr!;MTVZWFco^kp2Bifo;JFxRk^;SX5i6{_&)|p^-N6guS=k~idwN<3^}B1d$QHS!aZrfQoMSDtDOmH`Idb9s$qv+^?f{OD<j?nbA!id9{o*h*s1$2!=Kb$1s@;Y0>UmrAh~O4h1j)YdrMda4V!$8T?!<AP-tASi7hoTN=V}pR=qYe_87hLMBawB?>^w*@IbFQRB!{M+(XVSKz+VDUJ%J*vis^2kTh}s8yu@qOXbvF)=p$2nD$)5w%nQ8&4*O`5`uFZ?Kce!n2Ep=<2pufT`-IslaToN!YlW&Py`9s!TVdb)#Dp8rjuXC-x{Tcmm-7#AqA#&BxdL~^`T9P$Ma8fY8!lP+wf<1;#$5A7S=jNWBLJzQJwl>#t{f*dL#Loh<m<J`3*>Z0o*+}IXvkHR1^|^c<Jw#ZvgL!0M%q1!)znG5Ij4UVU9cGMf+bL362wEv(c)m$9)tUY8G{BLQh}cByx*sI7dQOE(iQsk1E*)?H$hU06xD=sCXU^rcJpluWH7C}SjF;yik^abuNWz@TgNwAa1)8gCJ{JW7s60R<kctaE3P$6>{;3Q62iGEK!$<!;-z^@#}RJGNpGk+obE1ij>-N?Mzqo;h~<A`F84YIYR-U!7&s2d4uGfeEZW#Gf$}hg8qU<pJVLqRn!>d<B>FGs;1CTAS1Oy`jb3Yn>Gh*LaUxR4Q|R%m!0T1OKM;N8qxE$<v2p&vU!uPf@AI{ZS6_?aOp-P^?9^USV8C9UQIiRG_SLiCe!Lp&6ZCDQDwDW4@Ukowd$H40AAnlmwBHu!*9?(KK;~$nvRY)7zo_AZL)4QN#%-ZrG1N!$p<5Zynpa>i);3%ZamAy`AqB-qz-?cv&>}B)qNx4)z_G_ydaW24+bO2|au6cr-OcpHCh|l!BMMfMEzcoWBC$YS4V-6>G#8EWibzW$@nIVxeg*Tf-(!bmz2a)I=Cc0GE|R<y1N89@M}NuN(++dfx;-}Y!Go6M)s(s8Ecdl60gEzk^Q<&r-%Dg6zrj~GEf(f-h;Bnuc=esnIr&_tj-z^67+KxiZZXoTONL+nG+af44sbE++QfQ*Hv*uF`p>s(_}qc<tQ4?R(Y44ua69;FLYBAtBKDI|v~6BbjuJ)w1JWa-qbo(ihHVIN)h!lRj0A)nHUZ30dtjwZGJ$zYZbwndLa|h0RM3&CYnU8sucW5ATIRYqpx^jCHES4PM~;VgKqNq13#Nc79yw`+aj^<GE0<MYRS8qIi>vhkTSR|rM3V`mzM(=HtWM`Np;@lLDO_bdb3guSNa*p8!81!yMU2p-SP@GAr|fdoaH_0*Uw}ti#aw8v!%4|~yrqI0oykD;r6@-Luw62_Yr;5Go1beJjoI(uQvydDi3QAmp;`YeB&?p1N7U)Bie<&(>mgyKm2zfE$v#bMNY-#;*Y3BtYfv~m7GxK3f~aY|5_+X?T|O>tDtib95rUgb;P_m!07unf3`x1e-o5{_DAoX$QMDAh^vVJ&K>15VW18t%3+V#$MqK-+eK~wE2BDq99^sWDMWO~xwY1z^%FZOxX&kM9quUd1ou`57x#70_-s5bWJTjVGk#5F)&U}P7WU&c9QP0PmB0Zx;6;w7d@p1jxF<98K9E>n}Y_PGv-=G6!$O!f619bd@g0l7EzGH_+aPhHS!5U<AS2>)oitgo@0g;k_ojRLMxhPbU@_fN?;dIIDv=wvON~wU&inD-fV?RfXx>*3@ZRXFWFhGTTWr^qNfN~5jYlQ%dySNudghvgr{?FAv6a#F-iwjwggD{R8%UQ5DxocyK%@VG5B$mgKa_XH0>z8=qKGueI#W#qwv`8*ZDiwW)!dfa~P(9a4l&D9{E-9S6-GY{Rqq)Y`>Vn-l+JztM;(d0I_LHts(7hGKX}4>^U7)bN@E(E^qAp;@vUjJd@c17tq7~71>NcD;1m&XNKfu)xF0Nz<QwE8`Z}4;q-gR~2D_9(`vgMT^{c!5Ax0pwCL{BGpiIC@qMmr2P<vnw??m%-C*nK!C%JQ){4e4!7BzE8PKT@x8%K7wHLp}&nLY~%RMm7!wsY<{{VcG4^#Szob1K*!B19ih`XDI{t&f@E=d-yjM29T#XJ6zB?lZl0_@V0{KRdZlA4v5y`E->MkDmwH}>JM2b1^HFN)Vv`tT3lfMnUC?s!-t*!f^6ikwLN=fJJoif!7tbiywhaavLEgCvvXfK20p46R{*!0S}CiHrhl0S*6bUiHfw?{<2COoUGt#OJv~Sn(;{29urpPzcfDKJx;0tr1Is;ZAVBx5s@Tsl7WWMs&;CQ-c~m7d02=lT|AyYFj-zyVIrkQKWQ{pR+Sz6(aQZ?7vV&wdsAn=_{h)S9qDhGaxd8cQzlO2kT8bu9sWg>a<cFe3@;Ak?xB(QuBGrfW`Fiv{9oJ8|toJCL8yCgS7fk9$Vu{ku{zw#Q@G<eth35~H6LmK)XKZ00fe_aWRV{>LTw({ax~QK;2#w@AuY|VejZrbODoD!NPnduL1t+2aZaPoWERRDKTzT7;WT$_{k9n>N-P?e>yyY-=rrlS8hT|9jZT9qFCIj~=FHs%w0W*R5t`*G2nLqfJD~7o9R%Po8f89RFgG?Znm=}vb6L^?UuWyX;WwA(e^P*;r0%^ZH5U4C)pDe|Md$!@(d1&^tt2sP;<b7OUA@+D#!(U30rs9!eL4tH{vgZAG9{O=HS#oP@Q>k<voXB_`z)r%~1>2!c9RyB5r5Jw7P4b!y%|r@Q?=H9YGb#(dH}6TQ_MO8S=Zf`5oU(`TwyI)?6(~zASqE`*`Y;ErBmoRY%MJn9ACU+!e;fGs0M-TIW&j-yAp09n72t{I<-dVFC`s#2;Ox-1M<seq|F-4tv@mNO+JR@Re3a{e#JYT<0R;;q6g0IdhV?8!M~q&;#QA)n@;3%b-}3|v+m`p<7?D!Y56!5-X}{oso%d-}+oFIK`cJ6YD!zyxl=6TJ%1Vi91?p2fPcVhu@I0Z*Et*H4ULit{lK+NN?YI!~cdzT7<>w(tb2|v;xZ*j(qR#WwOwtfAJfC%#>j;HgEK;>3RNN5(g<+pu+U(PAOc(y|8^=mk0fC0qC+U2X`(C{S%)OL@jXWNalnzb9^<k~IA7p%#A9`U<-O(4p|74c>9wT)W4V}%W{5KX_NN^bEV<8rSp28Qktry2rU!DVQr=1V|u57#<=(gzs<8Lj1npab<ueJy%W+ZdkZ)M>Hynnr{yISI-#irSA2fp?BIq}%Mhs)KgNylZ`QX?k8r0RwQz&0sq@hof+HP~ee=7MNc45v}wMpa+dftjLNoE!iMSQ7i5jc^069bom~fN_Yr6cQwa3DoW#AIaZ-`w~O;NvQ|!r@spXAOs;8IV%*H8+S57BiL;31#7=;f-#s1QE*2gFbGyYXep$<8^-bC!$mLFsp5|CP_7AJC)qwwwjqJDwYAT84Ca|CxB|VjBT?30ytR8xn^L~aaGZQr=i8Pg%RVOMJcVI1oNTK}xlHWqzGt0O_$S;y@)+f}cD5|Vv0`#`$8cdeX3Q13ow}qsYIUk1@l3<f5*g&EW*QSky;l1peg#)%*#KyT36q1&14RFv3m!FG@qo#U&L#{OK*L{J5#q{nEBb25T?BP}i32^K76S(e;ZqeSh^Vf;(Q)wsq$<eFs0`ZNXkk3SrA?O+{Iv>)hn1ERnCb;xgsXUDAcdrBQ<!uwhPA1r`N^QxeZO)L&VTmKM5o6H``(QSAdc`!lePouA>U%Y650G?`@Km^PsW(y02svBXL^-#x&Ku8ATcAQ25HDe$;9q6Oq4uh#70bHNCNUq1!Wn^`oR|kaFP|Imn&a1OU~dOq3qd(O^<fgyeK<_xU-UcMw&LKJk`d}fxL9OJ;IHHXD}OQX2`h&HS7s|!5ivs#6Qy)Z=4{c#;`d~Xa>wHy`Cgmc)V`If@b7I)cf_@pg+CV0|5;e)j<zvw6&^@(p6JiGb>snvHlc&5m60&_cgQi<MJY+&KW|(*0BV-hP2>do5_KS6<v2t!e`mdm88;W??B#4e^|@Fa+_i$<>3l%L6Ya^j{F>}nkz)}L_s9$kfl@YB3&ZE00!V)GQXW%O0;zgEMLx0j0g%0J_xgAV3F#&@N8J_1$iY$Nd7s-%EHw?HHZ<1Uc+kdsum+bmNf)6#EVAv5EX<}trj|QFuuVslRfXhH!TX#1_!NvxBIM;XZc<$P=fhnCJ=0f!ypZP+sTN$kD_7LuaD<#O7@_vO6ZHI{qjq?1@7Qr5Oa<4=KGjXPpZ!?Iea(H>|1k-Lz2K(jSgosx4Dg?Bg08LX|jV^pqcI0jn<T2%<+s2Qp-~;2A1C^JtX<LV?;;9iQ>_IQruvln33tM3g&)Ml5R%0Zz-0s>QcbC9Y_b1+&gt<pDZ*fQO1^_i&0tD${9~aA4gM%;iWo<SW(d&3@vQh;@Gbj*3W0NR#PM|7cJ8M)=PzP%W{f2u?7wKIj<(LhPozmN$QlJK+LY8nm1qZ%G-&kHh<B89$_3AZ)s73F0^%D!nk0uQBT4ADZfSYl4pCC5v?k)kA@2#{s?L4XI#eB!ZS1YUCm((TU1hKn%E3LDxF5=K24upQR$o{*J49Ix1dkS<75VT?AzZJPSG91zvQtX&190BK~`|)^lC|%PkuwufWspzRup(}#dDh`7Rcu^0n1R?BynP4HL+Gzb)b@p7zM3hF>W|-E^&(V!Pr!W6iU!hq2Zcy7lSS`Qz$f)o_7>K`)Tha+RrN)Dzz3+a<MTwex0)P9Di?3pqr>7lSewk8J|GONid^Cznh5<Hn0~v>#pjp!Tfo!40U$kKu~_Bq?@yr`l0>)of1cc?ge~5&!YFT>4jR1|I@{zwK6@HzUe~%<XpdA++0Un0TyBb8T6o_xM6o0?ODjj;pMj!JpDg41IBnwxZ%VyD2mZJcJML8AqglzD?1-T0y&gr3Du3SHj3i7oU~YIKt{Y;o)Jd(vv*^fioZEpE#9R+Qg8dZ5;9$orxHca`n6p(0fl`bXr)&?&SbFwc87?8f2di+*?K!OUU{)$S4v=jzqcFuj8VDdG1GRkR!FGLw3Ma@XABF?)@Swp+KKYuTRK;VN~Q=j7}c8T#T?mwm?E>2UQzoXqF+^({E}ySorDZ>lOp9$lt%;!L}JU{=d_W?waf$`Qg=WB9m;MkSPMNk@_|F;O1$pXR6<I*tpMaLxfKFdh~~kn&v|-YQPLI|*^X^rdlbUZl0FM1>5uG%(cBl&ub_v*)DZ?JhJ}BU<dT2RwLB`&IPWAw=9$~(dH0o6WUltiaOndVoF-TppCpyJuk@Y?-5q<w%sp<{+o4&<^dsG~Op2{qK_*0stwXf#oN~u?+#uZhMCXb#Ha`VVQlh=pBPXtw>mhZE98!mTjs=Bq-Yn!+o~21|x?U7Hws_(J#85+D8oTU8n(R_>ah{jc$lsKTSs+L|5hpfSQ<f<OB()5T%1W|XDF%=xeHfG<qVnS}aI{53%n0V0H6l*De5LZ@a(<L!=O3oaQ);0(cK8PB--ppvvWWFRfmtv##|ji0o4N2Xb0d_kMXVbZCG~FM7GP84)*e|o<@tzn#`f#*Vyk~-cf36$12XskL=O0LbtZMW)Cp!}#6-ql<ivc+i*@0GE&NnOs2Ef8;n|G%1qkNOEg3CQJpCYWM{|)gfA8DcJ@3kDS@4->MHDYT^%H*grBzS9PsL%;b!8*(oxD!QV3fEcZv`Whq2tl@1X(rJ@Gg&?NxA9X72#p7f_Ea{Dz~_#V7MnUY%h0O9&fwlE7v@}o-_Lj#~@X&L;4;T5#0EM$W&TxYPqn?@W*-{#lDy%x*UKNd#+lE$|1q$1*&6XAhdoy3LF6izRT$p_KgtOD1mzSM*`RNs;tnbo>W45?_8dz3|jJ%<BC8k6dWLRaHudUWKIT7O_4+#EKo9I-EKlY&}4hc5WQ3)yUovE^<-vNdv2Ix*-OJ>hObsmd?*)V6H#R(V8$a2Goc7Q0P3FX$xYdL7mb_GO0gS3-5I{QyA$#b1lkUtCsODMb=EJqF>L%7XxD2y4K&W?`860Y$D+2PRp~<8Vn=P4O&owFy!p2E1d54_vI>ndG0m_Cn%N7frLWM<0?c8Ffo^_%20XGkA_M74wFSX4WRqV2aWhO2)05D9v$1H6H(Rg)Vg>R;t6qkzN4XuqpQMbO!x+WGsnT2z!pS)j(pmK^t<{six+z{ReA)*+s%murH`Y%<?4$(Tu~>f*Uvhze?{wQr{6*pT#Z*NIk5Ak<L+-*&q4;>6Jgr>WQJ%tQHcvF`7!qa`-~A@=Dv+hJFllz0D~*HR_ZtA8`LKUYg#C-e_oM1?(0ZrEIwxet=)8iiPr6LAhoA7T8&{FF`&1fwui6k#elI*aw+}><01!ymVMhI!&50I`$T?B#NF=QF(+rZ}459q*u#)S5a7qvBu%v^d!kavv3nPo<W@jbtV6U@k&LwcwiQ{VHlBh8K8MT&}EH|m_?ys^>w6A;g5DC|ZWCqMSS0#4sMAjRkRAaRcE0-JV@7bUNZ9B}D5vSh4#bSXcLhp<O=o$$BBtlFX3-U8f)Y``*#w%o(VRvZrD%FUkmWtWWb&m=q?0)CD<B2kLr&jx&Ut^}b&fqh)4?rlRn@qLli}W2|h&RT|wbhjXbx<Znmiyb=FuDb^)5PS+$hO2FY=Eb58=t>=sevbqAv!EdVsQOsf1|>FOeZUUgc)_v`{snS|Mg$}9-DK2Q-i#{+>Q>%b|icn0SGj8!4+s;H=a9kiab%Yv6ud)<~9PIow6_Ek5e?{1w<_br4NfG2G40z{6f+xl#8oVst?dZngWZRBHH-s$gasHTNQ=)3lUWiN3(gBok{lA+GI?<+=L$fCwN*@KBPcj(iTHC?n*RX{8+bM9IUj)2;f%|chS1sLTzO)-GbUm#9i|*2`R4vDN=U_o|d(j4c*6$DN$jUFiO>Xyb|UlM`ex5%(IvpBy{^=OE4@O{eJhLutqE>aZJ2ylvOHCVDPyzxBXsgQ*6~3Um2S3rbo<4dL{R;|NZWaL835CWhqh9DAWRPb1JVf-uD&AFVZzSankOI&D^XOdtxr*-}+bNcHi3V!kl_?;CAcF>2`%jfF#Cdm@sY39y<1wkyMd>yGIG`GC^tU_=}c6)(xTFw(ET|h}S(^wG+lZS>Yf$o(lEo<(Gb5Jl`)yMmr$)0M~sHOFj0ljQEWQBweD1GomFco)nk~G%<3enw4KdYX9Hh_tfOXK^ZpJq1<l@j}SdXOxVp?7O5Rp`$cW}jvNE|aFOKHe}n4e;yH%IXLAj_tZ$=Q&ju;-qay8Yj7!@Ju58|JlZX=nQ2h29u5t3j_3GMTN0p$2-sZbjR}W$Ilwg6)_$fq)%7a;+)iT|-Lw;DUv|5#K1_r7mW9wf0?sEd`ofF)Kc|F8|K*Db=v<pQE-ef7eregi64M5la)x=!kK&f3x!bxNlqa#=@C9H9?_XNh110U_Z?IYK>q+L&&ElkF>tDKKiDOty13vuksk}vmN6X&wy9bynW!@1R`!7Mok^Y<*UD24+KW(w6xPtx<5Yo^0&HN!b+CR}OZR%YJ~K@E&j_K#DO)y3YikUE-S@kRdm-;|%n0OR+Nll;`-K2q_}VcMB1Z)9zqQumb!EVVp_rW61-ft1F2EL>XBI$OO2Xz*c>IN@|5pg(pz6$CGSZ2-HY4FJ@-SoQ*A2@Xfe5s5EPf^OY%2qxJ8>eHAv2oOAKzOaI4Mf&rstIDjEXjWKhfXUO5p~d#^#sHS7h%Ej92A!FXBJV)5h=uPC^D<#hi@Bny{k7j0K3IrmH^S_sBoy}<-f3hA^eRg$ewn9;3sMCYDZXgyZy{P74oRUekb3&4^RdU^<^%{v1``o#liwJ3@s_b!{rYMrW2d2Ddvvj{S&Tk=e`o!{7Q*ABr!F=s$LR&%8G8DqjtV7O5hiZ44#yVDJ>g4JWP!S4>}N&R_BPX~-WM<eWA=Pu36L%SA`1?P0QKPBBuQ1t0zF6GWzg#@*+QHS-mqkUk7<P0>%hX!MLGm9XkYQPndkT(=W;Fi$mK`JV|3#dMx`)RXqfe`F?73d7}|~RB<5|>Vx90pEYF*TJ}7@n$27jvv%}_-7tygxN@-410Qatc7{G%2n~DgLaQ=*ve4;VxS%+JhptTJ;aLRv)r>7avPG|E$OfKmGD2*H-pqo>-H@j9GI8i)xo&ow_##z_ji#u+>LR0wM0iUliz-moqKj&-+N0jF64%!%4@}Ee+T2BTNmBYA8ZZF3`FEO@hUM|$<ZJ@GCthT(^LgC`zmSC{QCMB~vep0ITv-|AAyPRilCt%#zx%OV9wEo_p0M`!2@OAvVza9R96afLb7`seb2hgsV=-$FxCE_rJ5mQvszSqX5{-@}MfuF?CJ1BFb^rZ|QDayDa($Wf2-XJIQiaaIoxG!`a5dHgk@TwDEP&L1+Q1~eo@B>w5FI)_I*C(X3ajg#2w!=-vRopSZiZC!5KUdA_C?uFeL32c<`5sWYhb(XD^G;?#*WR+mFWxWEG9rj|ed%I{DMT>AuZ4^*6KMqI*6lUV(aY)w*vggCysxn-H`3TmS}0T>6kE3@ZRPEZ*&^;Y=MVK>&|6!>#^~W_>Zc8Kxqdupw_FX`Q0#)SLV;4=J4@V=6~(kP4b{#KqzpAyG|#Ktq8wD5U^)9U0b|891=MIj-N?ub-RK2BLo_OYP+qZ!8Yt>rmIdXK7SyQRhJ1<#=1M(|HCL|dD;H5X{XWlj2A9cbcEjAp>rUjTl_gNO@+EAZTN|ggpXg~>7C82hm3<6|&L|%vPj@=;qlw2WT(Zy%;Hhk?$g*K9$nwH_^i~GcQP*0?UMUPC-ISk6rjyQB*Ov5u)S6s=$18k^^42CqA@6o3u`-)9be@99NE-?mZPS{wat|LaxT>(-7}aj-CAp83o%TT|P{)TPkaXJlHI8&=zUgX?!R;#FZ{Pa`5#^7BPmcce{}ajuk7qf8`^chvNlK1bjTjay>}9OdRXbL`F>}P0c&t!Ao++#7GqbEr$>Tqxg6E$e50Ne@W_h-G(NfIJc$fHDhIn2nNlIdxJ^reV-OyLC&vIC~AMkr(ETE9FnlKu>!N=m2Cp{k<JlE_fO>zEKwjTr+%1d)+kOkr8qqfnZ2Kvb-)04h@7d}`GjO3>#4|d{mhafC4O?a-kK(}b013tVw*W&f<F(`geh(RPP=AQwhE^9ewgzVH>PI~05{-Q-hg*;_%tdz)XVvV=d(@%G2Z|!Fj7YS9QY3OH(0T>&h=Pj@#wd{{Y>70QFaR?hR>DX4F>s4ql?_Qjd!f^XyXFU{cEJW?T|27)jcBD-ROGt_f3W?Uw6Tug*8O_J=u{8wfa?zs^<<iWA%b9`MZ0J)^5m_HI2$(Hu3ysc7hnG%t@XoHY3uBRA=B9Q}9ESiCZ{-15?v8L*ycd2nF8ltgT?dBD%1beEBW-~bu*ah`hFt{kH!chQqVaIN&=uzbi#Bj)<ES7o{k8T?|DeYF!5P>-`yhVLAeEb^L<9_Y<G66+0~2*I#n3JRBpy=q?JMH^w*JpmaXjsi7*|9Crg#&NoeY6*zE4d{f83LJF$_13TWT<tRtuLvV#+?RZt=9c*^{ICR8?ZM=^&rz)?E>puqIhz@QANKk`ct>0F@Kt9z&?49K}goXVexrNHOBzD9krJrrWa7tJ@Iq=Tl$cI*0Rw#yy&=RXoHE9N<M+-qP$eShBZ)F8A;xWB(c-u}7J}Ks>gmnX+482b!K@UJfY-QQD;?{ZcO=#Wz?SyPYF7euKsok4evRnuMiob2BR-w$MP(5b5<xiV#?|bOz9qD%Pa+hQ)n=8H=!tacOeqbSXU*SU$(1wC?)Vk{nlcgJI>e@0G~RVtP!leqE(DwZ_(R=koBF{F+a|(`UoBY<IF3j7d4$GXnmTs%3Zwq^7nKbxF8e!XZ5L^^SMnvVM0?19w&)3}(BlR!$wiLgk+7s`?*8YYPvg^zpNSSNPVL96XJ3NB~*3faHJ(yTQ#a%Do9CamcsAprJQo)JtMiw}>R%X)yBOG65$7EITd-?!Op4isedEokJ7gk%MQ+m`Gy8iVvXUsQk)`eG&P#j;VQf%P7qP)4V^!;`+kVamDG5OZNRJhis8ym3a`4i71T#WxzBgqECF3Fe4v@Aj)k4!5DWkz1;}tV8!!w!~^zAYhist=94=*;t<puN=eJdL#_!9Eu=q`HQ+Ez2vb5pyM^6m!87=XD00FY9;HdT4%oq`TC26wz0$e2e)QV!=gzY$3E*c!y&nr6r<Xg2n8(?nnL_5}((pUQru4`uIY}SLFc?_^8Lx2&0DR|+ke5O@nm*jw#Te<>uiAMEpRV??EcWX3JHBY*z$(%AUdaT65FF~TB4yUQ>eaXd*G3g&fzUeS1%wRZL6;<P$BG14--ELFR82uuHc(tkmEcBp1^xl)aWF-*e=OYDko#|F!@kEQW6L2D)LX^Ia?+!xk4K61Vp$dr1$&H)4%|?z;pMw*cp7``-LKl#+6a4X+FYUhX$zGfeW7c6mC>8w`g~R{?l+lN&apt?7gA+2C_60hX5C#sQ<d#IYwEC_rYq+AIv!po@EHiNmN(-9h9m$ioz<NUC>hmHX`k8)wmuN69rds~@o&sT`(%r*=IFcR{Xp*WJ)Jd~Dw7aOEq2s7CB?hzFr;*ui=-F<HahjGj;|d!hN$#=0G3Raqckj|<kKK<lA@-XOq0@JkYyX4_%*c3?WhF7{!0IRL~e7ic6g*f`bM7QSmY<#tjvLVsXf@UTYbPF<Aw8UKBM^+Z=EPR4CoPBa>|p7fVE3riS7z@<P86eeGb%KS=SzE+GY#&wz1sr2P78`{i?G)Kr7z!LI9$#E_QGmD^b*G$S=76Pca&}(*&Popx~tpRvdN6&=}i1rSZ-i=dcA(uX+W?B*68m-D#J9fi$U*JKn$;0qW17P_T@^l)%!iCs=$byfRuDW`toosjx=|(T=QT`a<lhk;+v=g3iw4U^MvJ5llchUC&moS7?&S{o72gI+Zzz4A{r!ttJ>hw9Akj1hKS97U&9ta3l7y2r4#&xqGyeOTp&@px(GlM_)NT8_JK(`Fc;FE)73csvzdI)q}`UMi}H9X7}5+D54|=oW`i9k%T6(K82N|)DB@?-tbK{#^4n->DZJ37nvxA-Xon23{>SK3$p>>;4vHrobZJ<ZqgXid8;tk=jQkMD$*#;_OHJ^(eu29pZ@F6_EO~o#&^yykm0_<eZb8@+$F3bE@^mDR;&g=T-C}qvru#C864IwM~oEJHrNb7g^cu#guJws?pZR~ks2SVI&a6ix}T&|SUZ5C(VIOR+L@7!cJJk*BtcmgBl5R=ra1t0u6`3d5a5Gk?*8rQ>j+R?oz`-JgqSVK>CxX&t1UxF-!QC^c$MK=wGl#LBfwz<`ordw)({d9j6M$Kb2tF6%U?Rg)UsjNT~?f1l)?~~71klZ8q@|c)}5Ag`sKv!V9)<=K!<34)1%|3s0!pC+C5oBMTJqg-w&1u#7`K7lYmGX+B<1gAJ6KPmV{q1#$b;@Nl2x7;CdY8eaE9$A@ivih)NcIniS33ju6@cwuoX9!|iJ3{@;=cfx1>z)#xr5vfowExH1>|_t;Trh!e~L%rwkA+Y5y*%t42L-sZ{A@42TXEktAQI}+77<nCNW_bOR1FQ$jQ{ljV}iixr{EpU*}WPr^#;~w;$!tQN|DONn9@00eOVv%_YNB<Ee_wAyryL5AB^@f3r8qqW>uI_w~cm}M9t1(eTIz+EQ?deNOaU?A4knf*+cA}k`1QY|%%F!Jg=XQWOh5!gOgIC%rX-aK~RIEbxqP=khvR;-@jX-@jJ77((L_#@9=rAJmv0pUrK&vEmKnL6=DN+{8m-bB$<aN<86_MGWZ@y6ocfcL#uMHN4hSz~ep}GFkK39Uo3-d2jmpkjXka07zXA?3HzF;x@iPni3HL4)IjBsv6#IFJEq>`AgjF6(2tdvRR`!Y*_$m-*Bj!heo-y7_rUQ7TS5Z9puTb-!5Zuy`WVTw_3vFuZz{fiS)>#sga4?#<`k=a!1k*^AjY>h-)3JSN+78#2sbi7*}MIyJ{qgdG)Yno6hERU`!luDsLsXMFM6uL{abbduN7R})IDMkU-3|bCeqR3Lx5`-i8gyTRVpw~`9$mB}{bBQu)%9&dj0l9BgdCDL-Rg@}A4Y`Rl26q7Tn(jD^km_Q+g}g2iu_UDq97Om+bfo?N<O2|CSrq+1=tufYsDu5i+9Ju$J^Fk(xi}Shh9YeaQZybzA-PDFTWg$^C`Hmzx7Q8i4dZ#0g8FtHB5}mw3Un^B`H^V7G?G`-^Hggirxos}tU$R?;h99)-~C{VXHcAzzFnh;Y|<ngUNOh8a0$S>Rbi3z!rrSetjy(BB_lx}Yu--{r(wzWu%B3OJfYh9)pDl@A?OC^1GnJa>R_xdu=D0oVOq@-TFE{PRC+NRZTbzPOGPPoS|5Jlp1a9n_XaGoQTxp}N_v;HB0Fh1eCm$_iooW@*muOa2-+?3JtFJss@E0%97&+m9!k+i8UW2_K@(fv`oXnJfdXcIspWoN$5-x6ST89ro^A{FomlRBe{ULmD*@WPXdyo!X^J`kW*}f(3?oN&jT{g%0yMw500RwcU&LDx$%8q@0=2ZgA7rhXTf#iPTV;|drIeC<Q;_qN=n8;ou?gq_`T-0A3v8~3u_|6ar%6>`)m`3n|C;UBT@XzGVVq*4d6)Ig*MDD~-<v{c#QBH9im)zu$-Sg5tLOh}x^lOdL4V(rUF&7c?)<&ERL|tGxH=P$!+tp(vTMyn*F0Arlf(jOQtE*UC{$-n|KV5{m-X7;vAT74cHL!l5Db|g&xI9nbv_jD;xm`muxn#C_r}(SPhtCheNKRaiQ-+G_f+>U4c9eaZO+`P@;XuwRVcNl5=3kyAS7or-!fgBzp;Ji?qAM#&V;*76P=I8B7@>#G@rwy*xT#AV`o<W_io#$-U*{~G3I;K{lC{`_N!-ORndsZL!+6_#C2^NU`8$H-gvjWANd*LtM0QhgOo}jB<^l{)`#;t5Fm6uj&Yf9_m1cezcpV)N;MKw#<Tf&p0Xx6<K9%0<umQ}&FZSHN!=ZZshc+xR!5@ZrCzjgnKpG##ZCA6o#+bM0FBrmwrk*B9`9@3-?}x==jKg$Dc@hwa&zv|;=Buta=+EAjQ;NLn(KC4*MBkn@AT<hylYco(ZQ%?xrT}Docm?$?v1TZmx3q+GHRL^Pr@^CHXckyCu8w!u8SgKV_nuo$5W}C=wqBYx7ylyQ@>e1BR6ylg(x)l)+Yogps*lV94mq?o1m(O7Dc-@hTNW)NkkZTvEHKP;<KT6bmq=E3ROiI#qG;G=WSYDHhybbliZEHHFYKxLM%^Tb(2KJWig?P>b6HB5YfM8`2)_T!`ZxcuQzA^LEqG85RkH>ew#R**A5#xZ!N+Xo+>OVC>9PVI_@1{T0^GJ`!_I)tNjx{;EYV?^69@ghn?(?K}tWY8JZt!_$P`^#KXYwXH0w&3lygM(rWzaSrXUgX+9k0#8zQpE{oH-KCj}}J*U2xfKWab80&$xnRpSM*XHcjfsB-d{JC~vN~es>C&TGTJm_4MTT{)_J1I>?T>NjouY=fy@>EU~)`SIzl3C_jI!~C(2gO=3WS12~r&(onfCr^wm1--Hk>x5YlZl!**@|s7!o0_@cDiNEevpw!*UbN9*ZU)&?oEYfx+q?nLJK-3y6QXE-RrRR$wmc`5DCf1LJ2#W(4hUrg%4`l2nczH1Z5QEP!8shkjT+o98fBn8#}kH|Jc2Gs?5PLlCX~1=~D-TNyT6``}*d)b0_z+e@F>ZJH3oIVO<p#x|qzxUD7pd*XFGLneWjQ4J<}if9I0j$uFw=Zfh>6!sbbQ`{y$3+!T?$A-0a513q2Wzs)$SDNAF=&yBGaxou<Y{$>LDm^cwrhVw8o-h{KTs!LCFM@@Fr5X=rtU?Dl6x+)a|&UJC7OG7zV3`V4nkqcEw$P1}J4HXp{7bile#K8y%L`MK60eB)vC<&mV!MP%6T$%_D7zI=ulucF;4HH-nz&<o0R6a%xCm+|y1y<n@jaX0~4hPZ52m}fNRdUjJOes5l^k@I(sqXLI^%&VPT~|h4bj)wUWMF!BlB<Z%%rIH`w<)hW_QZILXI&~45lf?<N_9p@xl-v`exIPb9?;;{QMjs2bK~<heH-%+eltR%Rp!#5q0K=pqTyJid5cs^EcN}i?yeObb9+YZ>B7PV!4Tq$JEwd0_THRo@2P?15o-R{=d$y6rjj+8S3_Z;`Tpl$*5-_vufFr7(O66|j(L2|Tz?rmGxtT^iPQ0XaTw(G|L10^?2D_@#Kik}-PFnJGgijBysnd%QuaKy9#*>Ur{itvq`lKnDjIM)8B!4u5%~}i5urpV5&U263ujDRZ=}hmz}x%X*d6oUM)me=F^D)F6I@9j59dM1`g|w}%z+_uLFK5_Xd15ZjT*=_T7xl}dvO=leSb42mmdy8Z&@*h{aIzjDt3T|YAgrGgohA*cLO*$+IhY<XJIy+PDMBCM#Ax!2AFB$tST->|6La6pM7&mQ7n{fd?3Y>;8<KHG}kkq`h<B-*|pR4Bc!#-ny7dZysW*GfKUiscx@%;qP)$g6A{k+zqV{`%<Y^#7oC2q!(a8qe`oe=xtj04pNZI5lQp?{Q~Is$R+A}y(^QA}j>y`$xa!W$+MIg6@;7wN-`E?|Rvs0D1tJdkZ9#_v>t+$rwiXeH#$_Uv4h!oLVW=dQ5D_S_=v--9$z_y`hmm=m>r#Ou^x91yy{bO1V#4CRo`nO?rXK`Nhgow~fil-d;=_-+$-IgD2NZ@`HRTK?l?<!|DHv@nCW((`gX@_pF3f8NhJ<JOcr1+72Fk}XDStAX3C~PdMw2;h9!2M(JFT|Ot*D2GLzRJ}YG$oFK_D3!mQ^8GX>4V3VR^r0Yc{t`$BxZzv8hW$=4{t|=eAvLdu!0lce$>smfp=(ZU1f?yfw`3R8>#!W)nnqmg=Np6-I(6mDoe6!}0)8Dv@kdNCc=@CQ(%_7*V1M5TXhTDzK^=u@QtQq+-dm_&QWoiIFB)DprjslTuZYC<Yp6QW8~b!YW#Fm{5@_7KexJc;JV&JSfOQ^3W8700y9HwLql0VR5K5Ay_3XRR`l>)5&TH28%wFSO5@hRe6j$DvWh}lt3OzAP^*w2NDKGVkxPFFi@d~k`fiNkV42hLs`1ONEaA0paekzvC20~h2#(dAOdxHR2eEJCZ(#>!2}>xq>j)-34-)MDwU{>5rq;2qNe~P3ma{`Y9t{%lmSpQ6_CMoIe<PEKopomh{d&0a$z*ebP4i+pn(ShjPR&rQO?&fbOHbb0MnuXC?1VRqY{~@X`!X`v_#5K$PmXR;T%RXl0ytB0zd#T06;<j01yBW3^-<EIHFj<<$6tJN*hMR!4nLhkpu_}U?`ia)i)bJ_Znp|wu&Lk5@Q5o0Wi8)#w+y>Nx_~T6y6p`FK9fbWhT28uwTp^?VILP#-;MwE-<F-5QA$s0omV$))p{yH?OYVd;^wOei-S2`@+q=O}Wikw=Y>K{c#W=HaCwqfNj$R+Hr?;ykTOX<{R*!01#`>)Rl*a`{JHAzU|JX44OF(NK^J>Oq-1WU|OZ^mFFqeP^D+k^e2qPr^kJDsHTrcGF_IGW;dx|r^@!)C+QfZ#iOz_ja2XN7RFaPGUJvafKM#-rJw<gWpGHd-*`iwcF(f1Wx80^z(|<{0-Al-S+Yr~nZM{Jo#0*ml%`aa$0^P(9=*wB*9=B6>6K;oP~Mxv`AV;o;WbkH@U;5~v!$Bax|Y8GLajP~%U3K&U3PwIt-8ncjCB$R(!e}_0Wb+I2qEa*+a$#xG;{3~!3Tt_;!f!v%#<J~G$6$B3VlTb%#aMz`}<5bX9jI9ZAi0fVyhfG<;puY>)o%eCoKB{7o%gvKMD>_H#oZO+B9&rzaZ;;-#(?F6Z7zBo+ys~yukvBj~QvPmB2ujm{G_dJD7!;1v+F{o+&|4+%ir4@4cMe79XHu0JDybWH>&R@|~|JTej3|Ujm0^D!<PGknPS8eP;(*QUb8+bV)sUW1v>y5bwn8MhJIMvF%lBe(Na&qWu$Qmi}TKjULhbdeKh3lC9MGma{4FehTsikz0ocu*DU2`BFzoejTX^gVTFdQXiK+z?qjfkapN;l7c2MH#?Hu$b;477oJuK3p`aPpPVkQs`S4_c89!xK7(EY^6m3Q%Kd|)JgZHpWu^`LH!T7KZ;0@3q^eiLZ}Ak#s%bFok@CrbPxJQ#irB2V4PJZIwdogk73+4f5;Wq6M;MXKGE4Tf77yvBQp%aokpWUHva^e(-7ZPv?cWKqqp|^4(vXV4<*qOrzT<6k!|!jXbdQRkrq5tckh|MEKig+?O$8m#2ywP_r=~d2m{Cr24Tq}<R%Ncde0;r*LZ_dnMZyIr_95}u#_XMmW~jLp0p3Pk#(Ti>#_53rRZwwR3fF*k1JJdobZNP}BtGvB2FkdjBKfea`!mY{w_r}$<+;HN2lZ`1@qAtm^_vllM6C%ygH^KD>oTr1cn{43SPuQW*2zF&#djo);cr7hEPfWS!B0%l9gbxU;8?|7e3PPMfkhq^wivHdkbwafE!z+6yKE3ghqGCbjeC8Dj@I^;wG;}thRYiZ7J9>i4~<iIZfbh7JYxOw4**(smVc>80tpfAD2DKPrFp3cmN?{AG76Jx?V<eKifBl?*x!;l@m?!D4GPl4QTSLu?61SlhJXHrqyhL#^FfMRLelX1kA;n>ooQd5hDFcq-rpo;wz)NIOYmU=K4rF@l&&wV|Dqj1Qlt;LQfh`eVFi_Xc9kD$0K4e&2LJf7uUV!V7<8cRCK(!(0t@nx0^uvcx7U$M@o=j_K!6@&r6O693BkTAPFmOXGmkYbwrvQL;o-qfGbW9!&N00!w8HXAU<%Q6kY6DD>0)9}Mxi=*@Qeifvw2RHGA8lzOzwK0lB#Lpw;#g?q6*a_47AXw>#uSBOjs9ILnv$g*M{>$tPL9g&wogP`U><Dy@}<=<(f$~&1y$0O*7E{W=zheqketFDO=t%K$&{SWYAv<o>l))%9GKNReISBVX?~T&qir__g4=Rv(B(<B)vLhME}hwZfqCjy@M{T-0i$r-TqTU_sr4<No1_>aTGvGRyW<+-)2H9+i5Y|fEAsCa2NQ2JM*Jx|ES6;TI=}x3|HD9!`dlQjZIcYr6|4RiyG004w9%dawe9U^G`#@rh9xnaK1t_yuCN-+E@Yb`mUXFD2Fjan6c}!kw<B%eE%II3}V-YQLICNS%`1>by8~_lD166I;;qI(S&x#D4oH`TV<h28E#2KKmij>PV7Z6Kkjzaoo=8QkpAV+X+mP9XcxfcbRkSCA>iGr3b4LEqm~0-Cva`8dkuWYPQWcX6qO9E5!-ojL4I4g;}PFYQlzORvhpm*nc~JG&~Z?ppU|%|C@w*;_zgq`VppW&(<c}#|IZRfBT7Iv<_sw3LW^@FSQd+CF<`_wzY)>)gA@{h6ULV?oy4%PXt9aR!7zz>F<b;3a@-lg;@_a$l}bpj!cy{~M~>nNoS`F64T8Bc_s$BK77=j_P~)7Y8u*X_B$j{!t3!%wZD>X~Gma}Ob47nv)EPa_?IA@r8U4Af(o58ymZE)=dk2mjU=aQoh6#!tuC&uB(@kSm-v28M+*Gl*YsA^*oSr9H>3f4v3SNP{2#`*l`W2>}pIJAQPAiX)7ea=x33IWcUQ#owS%81Vv+aPhD;s?DC>}C3jDiL3@K&pIzlmpSnk6h|T|nG5W6^hRPBQS(wY|(MuT}}oG@Vr8oMYVfl89dOZ?u@J?BkTZaCM~Z$5nb5LVQ!W8_`9ZyLIIxVSgESVFJ~el<a4w)-C)73}qKve@~(B7E?ARm;>)#)D;vFjg)?xp%%ZzS7@yX5Ud;hg{lo;rZ`AbNm6hGQj<qJkDb&{gGFuJ;KihfyYV#rB{>WDo)q3bK1WV3TjZT^cHg!D-eYTzt7nN6OY}e#O#p+4FLA+ju6h8wIV+b_!EJ@5MyI6S#LkJHhzus67Jw51aIjVd5rx2Yy|F~dST1KD=!H{Nl>{NKcW42#mcp=DvS8F;+p8%pJS3mAH{KLGmYBq431qa!B$qkam)shnLX;nLtw$V4v@X&_B!8kP`|~>yc;@);RR=k-DgXixw(khJrC_bd3!r;vQjr?sw=SRX<Vo4G$F~1TZ{gS*EcODFF8`XTCal!b3YZH!V{5i6h!a`#=UPGW#toyiQIh)g<`nM7De-F05)1FK`ZQL*LW!RX(^NuiS~=a?f@jWIjEJ$29wbkCZGI-2UrY$|qtCtVi(}{$R+s6Zl0g~K3f4<;&xPzBB!*Pjh-99d>lX5c)}*r9MfSZ3V}wU0($wvL1y)Wr|HXSYNy;60q}UAk47Q42axbab(n^C}Rn3qsFE9LoD7J&eR>(S6IPpO&S>ha`u=$W+bS<Q?pZ2y#OM63NFK{@7vy)^j{B(B#`h$jGcJ<7;SGoQ3xZPAe_(D#1M_`h+p!|L5kW+_drZ+cza{trO>h}s?Jfr~-&dujkbI~DCz@tk<V^nLfc)oNvt7H{wA-1Wc3^~{5v$xvSyCIYHO`Dl#x<mE9;W&W4m}<!X@b)&0U*7V$KjmO$Nz<MuK0p@**MjGip4h*r4)k?AX15LAa&V@$^4?Mn6pQpH@x+gKE$hM*d_n_|k%KUfYY`b{(7K6(uK&z#1hDGLsXO0XEcf*ZWzRXuyjkBo&nR)FyK^G8cO$&hX(h%mmd>bP0W(a!K7H;SduuZeQopk$o->_!NN7Lju7pw0Z2#VB?306DL6JT78IX1->HB;+xq`j~wiDvMDJ8n}gETxawZZM`br9k>f%`8c01tMiLk=2koxIc=0Dc>e&H+F-B_I+Yi0OZ|je69jmy(=Og57@EhVK3Y0DB$={qOARbWdqcxW;sGvP~0F{?c_znHKP<XEKaD<pwnT<iT7cs7zv~-%qVM$jY;w2QFwO;gN?wjC}|RGWA6753hznenGw*F*!|ljaiYU|5ZaLetzjWP<^~n23o%oh8w@h>0u)Iwn1kn$Y#)RHq1&ZfNZu)PAU3Xk#Q|oE`@F}az35#bw1q={C7&o!xMR2*DIHVV~5P28f90;|L37|0%w0KIZ(cIU=lEuiZn7AvJgyab?Lmd0D?VDk26j0h@HPdr3WH$xz4SOrO=y;8N&pDdC*EjsfH4%`X(No<t*dSoioM!W~I%MjOt_>NoV3T(emd+l|6sJ8{i%=m<SrHQZ{uMvkXjLfUcqL`4?aY{=Kd)b>H3cqR6`=7ni~tm)v3pn0}T;l(MN`X-I9fDTq#WF}~5yI^IsU1o2U;M#XgGl!5HJiT?@SHU2ngqW$>RM&`xX2vzjg(18<6Z6_tl%Ya%iB8kyF%TE)zR43_1ENvT-!k9SI2_8?0`|5?;P$=4J9^+f7>;*@c-E*mI7eJ-vS~?<a%?wQAqT%`}#<f=OVW$Jo{pcRfA7Z8Z4RHe#)52ty$$KdvCe^TzUYt!=1`GLL$lMXQoJQJx!pO<E@;8G1S!p<<QPo}iZKR<UE-EsRBqawOF)lGj#L0u|hNu3v?uRtRu%&4HIWa~+V!R;UU4jq6kaDlAW?2hz)1`n~!G>H4jbMQpp9p*z&BNq0XxwENk4$6@9}tp8vze|!LlMUWyq@8!lPiQr11!t4{$P^cgw(N{T#HHRH@tD9s9;$){EKFdbEDJIhF=?G0W*iHW|P+Nt9jM%XWelhmuk7x(o^<bZQIb!<}}BIvq9IFb|xkUTiJJ{Cfu6kd`9FQCQ`m8<{76EJ~nP9e=S#thJf}ODUn6!s>Xh%RYM{DA<>rM!dVQ2e1iP}x%bUH8&245p7Ibv@-9FeQjGFLyjf_*2Me0+k|Sxj&;4KOD&q&dNO-Z+Be0RU1^kcW3ME0T0wG=xUdK7{4f|Qzzbtxw(eOHK9!2v?awE_CiFTEGBW)YLq@I$RAqU%mr%1Bc&Oi>?gc5jbDE$o1TAx^qz!=U{S&(#IZWL+d(_IN8_UcX(=B1(x;gb(FpmQlV3Tw00?R}d#G5l?LZi7EiiZn4k{?3#QoO~aM)Z(4IFB|Q%cN$9ci$#9+2So}Zz|tdyhB<j>jPSQw{r(}vq88`x(Z{3NOh#?K<}X)XI*OJVzE3SLk|IGB8p)l~=qOcEy>M?+4&wPWj0AtAgO(`#Z=dNAP(m9x_iQaX4!M5&W_CSH__y=wWYCXG{}ZzpU7ZZiQwH*!!&0lyD9E<qK<(E~UvFaF!*KKK&4tT>7|=-ewvU;M3E7R`s=(fQ^#E4wVG5^s6_Z7-b0WHYywMG!(+xn_Wze9v6v?lcBP@!SD2GJ2l3xg2IJREM|6-BZ@+7XIwbYErNE`H-$^%4uZVM9jaZG!<;2>N?U*VlJztrTLYj?p2_jraENM^#h5uV7uT5-4JpI$5m6okRH3uD&w3%0-~BCR2kR%zj<+KYge=O^QRR%g{a!*1<5h9)GvlW%oxaI}go(jU;7V)d3BcH_FcRUJvGtDfbdFqEtEm}v0QXvr`KvTE34*<;a;77H1>!lGUZgbpkiZX_r26I>~gHohHqelgIOB)m9R-4J^+eSLIY!cZRumHvlOuq|hk3kNnkvq?*g7h50$4LrYvi+Gi#7%ZtJTi;B(xi)r&9xI&e<$iOc=qf&#!-sZZ#IQdmwU@;ZU&!P-#JF<vYQ9O{O><}8L)qz60%$JE{fyRpP8K=x1D3>tczZ`+l`3AXR-zEY0=Q<D_~BYAfZyUFsId}mjc+hO@qf)jzz&{1rQt)a!^t;xSdL!e+h`$j%^faU*d{a|4<%NXM)F`s46uYP6=LTxmAk(;RdMhL?v{a}zS#|icmKQBV}e`ZuzPuIF>=|5%fVRb1Up;ie$o{BOy4nGT)?S}w9tLx68dIKiy&!@&j*veq7vE<1DuMO+U=WB`R$r2?VA?sK+hrSRgvZ{2J~zBa!puW(~k@~PEjr#&D+;#?JhUi;(TojTLY|Tc3FQA+hE4-ZY?$J3zihIiYF16xj*K|$-;Fg@$-^CVyTlLcP1#o+B>6Tq<^To#Lp1v1>EZgM2K5E>`I&VIg6L+r&6Ukdpq~R{$)h4BXu$R<Q%-jB+n@z8ydx2o>BXOE`Azdtv`c9>6j$#M{?Wud(fmbtpUSLH=cmAaoGK}4~NmZfGWrmS^)}*+`P=lO3~^s2)$L-#wfRq77t~ZYepfZN}{iMgyvCG2V|kw!9&V7*`-+)Pf@~Tdh$!Bbhl@ekabR_4c}0Z;d@2`=%-BO4+rm4{YzS^%oc?tS=Wk@P6t>Hg01U7%D1oPl~KW5@fL`QYqnmW?ELJL70*;^A6O=2SQeFh(dmT*I$yR>6g_LJ+hUnzg)hjv6ajMvz5R6ig@gF2$>}$y$G>)s7skIVri7G7Esk#PHXznOw_olTaZ`kF9>ji`vE{9!0HdEg(gI3GZk3}JEow;nH$En!;=<ky_#fLB&`wcf+<E~jA&^2u+iY-Cj5$IOvE;*b8goVs0k9}^0JiZFg`}IFLwcQ6TJKP#gp1jgU(f)zUMY1uS7bee>*II8s_J8!;_)-gkm-w+hO%gqW2mVsdy=_U>A?Y)G3f=;n!E{S5XxQ99_GCA{4rNNj<V?2kfFV0OUG^{juPZ*t|b6)_kr=u|C93WB%71Xuov2<xWL`qgbiHZ&9hiu?s2;(j^N!dh;ReY8Ns$}oK|IN3<B8Y?@h7IN>(@<5LoT_XiE*4#IS|Axy*mvAAsx1K+Cjl&+cbse9V$DuiY#j`hsdw8o0nHmBQcb_b+Eq7?b449nUgQU*aTSH>co{E*z+a)#xMBG27phn^)ma8wxH1@A|(0sfnVP$ddt&39K0INIMq-vwXvH51UvdIg4sy{(s3+TpIs4ahjy7$&ylM{#6%Bv8h0mJCl=HO*L^Z=g9NEmOxr!GtF{gOBw<}cXzBr%og9$d}7)%3B1yT()mtmW4TR`Ly%THMTQ^h;B2AU9&j{mwXPcm@t%!Yc|&TLl2rSc^yL1c=dJX?q!EK2pU4Y3Z^|5{Yw_25Y(%~alI5E7GYs`(yn3;BltzjLnA-uhg>Z}O3TOaYp{N-QW`kS^!6B7|P6%tt%h3<4SpKYwMgJ~HN-uA`LjIikaqv6>w!R;EB5~_B@-dB+ciPzt()tW~CP#7^u-^a3_w;B80S7}#9m^MyONg&F$#!Ene`i%m!=r&E6X7kyn(NO)sbuU=H|dtv7zZSGPNZr<q(CIQv~!K0KX-zuh?#d5O&+kV{iBkf)<_7i*+nFSE?<1%hQb+*BO#?t7b-~Fu$+cV>hld#d>jLuk?#~;G*n1hbK-w+5ZE0Vaj(UjEeM4n1SJ%jOmfl2_|}3a1Z={Viu~O<){Bj(FLd;Z)L4~YD=5l#h{_D%%!y04vLexq`j_H<Q?xsg4F?M)Zc)p?i_YQn*+Rzsy$HU~Y@ZILM2~i2$>}-2>oCrdbFX_3IWYI9YTxPO8wZn~cDm3(*chtTK?^Wp`<OVoe}YsgCm6sYOn~){X##SGH9YS7cklqBK%|uY7z?D&J<mcV{bQXLbYq641)#O0<I^Q6lZR*a3VOT(3i@5mL`J5vY{-pZbXwJk8@`-Q{hTIMreK*>X91~4%nwI0p|vbRfkc;C9I)Rr--ckIzCqX*HPo{LmJN{lhA2k1A5uR%+KaVJq^*|XvOiJ4&4?V+c|+Jn!T6$k<!w?8Fx#|9^s=y@#QxJ9@aLJ3G^7|2!q;A_lBW*J(>0vemv`LYQ4&F%Whl)T@}CyWapeM;G;5iy&u2bctk^FxY%OOK;|N`3=q<MIeZdl&=w#oAC;FBtnn9*?6lR1`L~*c;cW4PR_wuq1-kDWO^MXlFAuK_7OIJ9JbMQ*f6BPXp?K?#HVI{gRDp4=o%PAOr%Yp4*N$7UdWhyEB9U7zKFxVY3_`RLbj*yCgH(p%FkgI4MNa|0fGO5|mz$qFwz()Cl*AU|V&5yRijk`|Tz-_U;i}JY1r>#4#6OD1FRDa+LLF9tYu%PqyeUvGcwN$R{bRR!ODVhLZc*R>Fagy=eZQvdI*B1a2-h~&p&XYDUG?JS3q+kQIZ5vUddRbkru-9M>M|R_wtT3-4=$X5$-fC`!wy%0U4&p|)#sR~VA^g~@O^D&bnboDYly7f26UlAtHYPA2AfSmn@dp<{l;Nf0bp;A5_0VW|vp^BaB5G!#!Cv46NDqBQAYmitkl6LwlN(7A(YDsjqn3QdJS90#$3OmsURz2vNroMrj5k-|x;YAp*)>tD7}j<KB5lL5%dt81f=t|v9a1<8TjR_Mr~*ovYy~dqQz4LHy!I}p4>gQWWLVZ=j>C@F+(rnOdzs!*<Z64FGN~b3(K;K-GX8<~f`<|NSO^J7P37W*MR-%-W9||zTVVRo4OzXXNoQ>hrA3LT+vJnOK!t8dej~`X8|th0gFn&>oGGMR%i2b9yqk4?<nD`VfEmt}7^db#8!GYJ?>BHk>@a1P`~AX?J@}T<$e|hYX}e@EBrrU#Z9ingHq8_CyO|AP?qgg@PH1ws6h8rnQ`a@8P|0qIB1sj9`zCQDqReW^jV@#Fd}ebC=NR}R>+h)n#&9XsKhS=OdrQ!1$TW8%kg{G4dW=pMpDw~X&E<Q!+@eIhKvOqIL1)q|$4mt#XQaiJJIsrbi;OqkV1;7V`3$a{hAb3u5wGZ~frx(@o!-^ndGXRRz;_krAC&^9O=Fm<Z}j1>3`psIQUtFZ@1a1I{VNdx+MNZsRx^!}48He=dDe<<X0?x39=E2cv`8)teBIGkVs+bUjr+=`FecA&ad$D+BHw|~+5__&uCI9{7@_8gVsqHqST+Q#t}KIgECY)^;XyNQ;*EAgyj`ywuIRLj@aF=vxw{|nw9oP>VAQ{B8v*=(HWi|n<+f*60H>^dJ|q_&Eh@`vqOX+!((CWxR+JeKAnwgRd?~}{AjJ!pgc)I_RRy+c1k$AH4h5|Qe7SHcNzn-rOPUXoCC9x^Q{h7LDx*gB50@TQxLBg6YhKt}yF_1cnDteoIhO#0EkrJAh&~;V&{pWm7OD0lAYciF6OlCzDyMF?f`yw{_lG4{w$~ji8nnk0=A3X?B_k~M{lJ;KlIsCzz_<QX0J`=&@hY*Y7atI-52j`TEVO*Ko=dDs-itH5QCGPYuG~oMDpA@hw<6-G8uTrkW$nq2qI#i?HkUJ8L_lZ4^WwG!FpA64Eqqn@C1Nv2@glnT1@JpW+2s1Y0JdHfN`i@IHwd_^4b|<}&jPJqx*^jBPfKCX#Uxr1EP<Fu!3v*dWe0>8s@HEi6(5$sP(WyxvL@@sSXRgZ_~NO}%kN+yoK8!x{!YZX$G$Wcsd|;r<2uQ*)G^vgTc!=Z3_B-tc^!rqXQFt=@!Pa-C{q&|Db&%Iw(=8^{$=$*FL`?+8wgeqpa(}9It4Pjbm6<Sqp^#?C_Ej_&h?m+^Tgv9v4O~{+BeTDoyS7pV0A%4l^P-7!Qo<-!0w7y6WbRN-{lC%TVEctr&t{PVxP#g!Gfl#e>CqgjVgk&6CnA#0$?z=(cl0e$)ROfZ@TDB{4s%EY~<k43`6H7Jf9A%0(p<1tk=rrSp}e*8`C-z41`U%<QI{$99~K!KZ_(#i@y2<s;V>h32WnWaS})@qP=r>L-iJscw}taI#?5)(ji{EBIKP2FShy7H8|mX16LYBX4pdfr+@GBsE?LJd?DpX%aUgHn;xSGvYK@ma|4<d7XOgZh+Qvbq?*8i#R1W8c=)I^%p=X7Up5GzYLA9Rwl~8=>mEnp9mVZrV(Vuq1yBryu?nHdJt)^<73$fUOPSXGGVBQgPW`Dj&yWzWYe4go0h?sknri#TwiTF-?fu(_!A*3sJ?L{B0Ze89*7;-&prx<_p=D%K{#I4u1YrPR0AK)Ng?Cv*LtO~rN%F_svG}a?sEEZphm3VlrN(H4!1yze4Kry=-j)HCwmPT0W^!^*SeDxru~K52efj3@GtS%b=oX20Eeq>LHu`lh`PjrpIN90z!U!zdFq>YC3-Og3<tH&KtbGUtYcu^!?&@k-#6wz_voE33SDi2H*zFyMywFFecdP9twLK`gv~ew*^b+cd#cg{HJ)%3lpNnCRhS7H=&m(j4SeU9=qAumhD^K`kA@9LnL=8`!i7&A6BCOoImyNv9HzsZ(vdCYVRH{lx;gwn>b|=&(#FMaZDc$Vt+-TY!3z{2KC~Zk_oMnyk-rn%m?!;VQq3yZv?<>CjHaZ$o#n<m2^B2JaEmWb9KEdZ7532V1VLFd9vWK`A&(w&zaxXEW3!25}x-zovuHm;J1z+6FH$)o@I)a-}&Mn6);SidsU^?vbzfJbh$Mv}VWh~O&u4MDBqDC#tdmHb)vuwxgQfvCF!z|iZ;=;YCnly4hiyMY`s1r-hyaAK)2w=#;cp|5P)U9;0pfXwn5tF%!kcfzgNx?ZF(Dbwy63!mIy{KN!Ja>re;0Io|>seZ>KR{&i2onMk5(1^uFl=4#E%(wk&ZI;8q#vb(C?GUyCp7$N0TKkNU}9`^wtD;XaHQJL_5de~0YqNV@-(46K%3J31Vv0~q(B-T>Z-D04rJnhSU`0A6AF~@;hNw}irucs!6<4`Q%tUYsvJVGFo=eO&EQq#ES)!Xa80*Q7#gVp@?XPt`Q8t)=p{Z3LrQd*sJAz4?HXf9*#(+PiH{;2cBA633=EtF#D2~2Ah{~VD8g?-ioOreMa&@@MLcd!#PCFjI44AUh=P1a8q56yF5^Esn*Ni2ga1XV{QpzJoe5lfnn&%!p6Bvzp<pU#Fdj2_{8>ndB9t0=nN81=;?3zA#53mey5Sz^kwJ!@u154i#H?}|_wi>Gz2-6y3ZJcEz<!&|#BXZcv~PvDCVjJXT)v@MA?qb(;(lyc9Go7fH>h(ZvB4mUY-!q8R$#x90qgA%wx0YmU9Sx^yq>Kws~Nd3ac%nmh?(|Drv{UqpY<@CA}o-PgzhgJz0xdz@V;JSJKpjhgqrHh<F$@2PU|fZKWkBMDC@oD@`=GIsL8jL%;C#&$sw;b+JdQzo!N5DnP_pPbb-VVU32MGe&WXZ3qB^KKayBqB2D*)&trH7qYGS#+w;dt07BYok#W3V5`qYJg+VHU4nmulv>N_QSC@5Osw#QPVm<V1R^SNi4d{yT#}qoR6t{dl|EstEZ?(xD@{kOE^v0#=f<+_ct5m&+cAjgYZt3nRX#9QVdkMoXUKq}CDa0&4Ukq}>$viE_>E6=^&MZP#KHC$D$`HZ95+Z)6!uo*P<SD`GA3e7tg1zqhej2~soqJ_%S;e@ijawW0g@9Kc8SB8nB`R_2-eBR?#v^(;$j#936ly%O-RlPuA7<^2+nurz9$pc>WMF^SF*%!(pV$3Qe}rQd*^d{FDTzSz6BNFKTibXL=g@4aVj`iQuh6p}Z)unRqVY49-kE8xa9t<)=<~SGwBlTj1BBdcVMj#H`X&e`{~X>BDBS>MJG=|FmJgKkP1$@m!Li$B^d;&l1w8~izLsdpQM!u+W|u8PYda*?4&_V6b;@Bx2uVz?QELpOa~--LRoJ75Ww`>CMOtsm$-a;HVnkfu&}Rooq%%z4S#65~l#EQdlYVL9FQ|of#!b@c1JU>SW=2~KE5G$^I;^@wWO)spW4QDQ7W(TUuuu*fegFF|x18Tb^~4JlR08+Q`LphYg_wZwVnY0?8>UcJE7vSBfT>6fF}mRJL-3<ebBBbwHvw7SVX0&s_FCo(;CL#W3dn!D2JPncXm;ll!{%V)D}`>Och5OW1wfwrdMG9WdV7Bz&NA@XL1=Al{tLUr-fNf%F*abQE6);^_ZI}ObQRP52+y!0_&!52U^vC^lXk^Z+ej)->W^A?fGP78NZUd)g*%;(tJQxOQ_n7%^G>G>Fh9Q5MeP5%Hd&_|TPnYn3LOzolPm5buE}@ek^nABkS1Il`<qO-po9CpQA^hRpl<)}oKplAhotBj88Z}xOl`FzKcR&J%G9dF@iL#pF9Q{SyM+?rmeIilVR0HMU*^+tv7+ez&5dEGN|<r=k|n-PW2Id*T5_G7l@9zsve@an8jL-)2#&|l%aXl&Aw=Pp?r@mT-(0)p<I-ginmkpuD}A2c<kQs2I7cG|>Kzv58{vK`k1f%ZiB_;CFW_7z<M!+L6aUd4{~XI|XtqIF8XYG?bDloOk*=lOMlg-;D$N7KVgUzI%-F*I{T;`0?fzuY*{;mMJ5-TLE$RvLAe(%2*{0Q$4fAvCm{~V>9!Qc#OOsQSGI)bz;v#0{k!j&4I~7?C_BlG*4x{AE?)i|LS_FTVee4@-AR?!@2CMz`v{hZxs?X)N<}89%b$z`JVZaypBoaL_jR#2pVb*Ke+3xDBu0rq#(jb8)MY^FnA?sMb+f@hLwrWa+8*bO~?q`9efmc7)Pj?>`u|CGHbN0e{->9)l@Sh<&b<L?fn{SE&6EJ|l&tuslUj(|^Lwss?*OUpeXnwVseijbwfNSksB8U2QV+Pun?viVchsjgMyI~+dy;lUi!yBd_7tFC-%57bJ4*y5@8IgI=mrng1T`|0Bw@xyswg4C>gra`7fE*M*xAi>~Ll5Tp<$jM$a8+R^0mBYg11Q#aULlfDehr@%+NM+OVh>LD=okxwRbUV#L3@vJrj8v1qizGyas!$jj>c_|ilY$n_Y(q4q@M)Hqga{&WTjD0@y7LzLw{ok!^<lW8ZQ*wukT3f2!(%Il5Txd9i{1Zv9dXR1dRx3Ub&Rev2PyK%#g_*pU5p}d@6_o0Z;vCS-!hSi>wid=U+u;f$H*526GmXAciU6PAR9HfKfHF&BO^|;y7-8_1sREK|<nWZnXfX&%snYHFV31^`?$f!v-}d_PGmaMr18)2x(1WQZ|=s_|QCv_Or-bE|HpG8iH_V{E$r~cGRZABnRr=Tv7KLG4KTCLo7p;Iz(0iVz?G-R+>0imqRjNi7*b|7c2uJlWtXE^|#&(VJR2HV>_0Zs*H6ZqFL*2U5?Vc+>UY_E{^Fy^K~;`;O>8qw6t3Y5Z5)<OWB8V@7lh!43B}BlSk#PHU1FMOoP;r3g%kOT&KW<1?Nl3O!M8yl+PBT+_`dN7q|wFjwbDkJUm=h+~gdwnzWi6U$?FVV9kUQ>Nv*@0Q?QE!)tYC<>qPC=QBbGr|`b(dy>glg3mJ~k3pW^?elPY5Hw7^#|&bCBD<gvwwTe-SF>FvVrdq8%ZyqLwiY$-mKt**3EtEu+VjO`WDnt7W<T=PZ-9bJ$NnM9$Y+#5Mh8dwf|u?hiTtms7b`N8C&~sQjy~6HrbI(R&rDR;((HKF+%W%$d$o$4o@Uk9nrznGI!laq)L<kE<P3fKQ7UPwv?kNC#`ZVlUhDC%SOKsH(d-w3!(x@ECOPc;Zxtg{pMMC5;C?*dbE8BNbOF8dHy6dEE|B(BUz_SmtVz}P2s%Hpqs#JOH`f;1Vy)dV4+`1JVd->Q@0t`s?{y8HO3~2KO7c2x@b4+D8qBY>)IuWy{#J^0vvRGpNS~28o<Dg%8Ws?u+C3e)q4#0|F)I*c+SP~NRsr8KD}3qYY7QW-E8|Ej*cTBDXECh1Fm$f-gbLaLo7?|=Ca|mPC=Ev@GD5_w!vIWs9T2Ga5rgq+aYx+(tS<?+N+q$O@sOK$IQ$iNv=%M=1400AG*B<R?9mxQ`W>&^PPSM-sR%09xvjO`;5s{c6s^4QzK<9Hc{-?TY}Wue$bsGF=&+J4dPy=`Ee~CXeM1FCbgbuqI@KsZ-&59`W>9Sj0gKvw_9jq4`*?UvikC2i#SfU>#}m9&fuUqJ2OiEy`>HCP84<h>%-#{Wy;pS55K?oPy=59Z@U}X7(PMzH3BzWa90ykNLfpG*KmD1zW&;BV*x6M@aD($&A1a_j^dP6%8wTj_RWy+B;~9KT!+D?WYrfDKm0&#hb8bNgp)wy{(sjq>jSc6H4>PrW_5q;v7~Fx6XG|7VdDK?B*W-Sj`SPr16XFO0dW^7a&5~Kg!xnO1y){4};b?SBd6PaG0U@!aIpU*G3x^g>h!ZeZJ_Sv(UZ~1_$Oh>5k#hH3cL758Z72ek@)rxyrK1f!TNb_coXmwHVL+qgQ8a%5x?u1M44|bQp`~y&U<Uxs39SIB0I2{p!5Kdcw?wQgPmeAm?>i#F)G68ZN?<0JpaU%%^Km$v5|crX$vSxcbE2_lC=$WOfe8j7*$@=3TEe)B4^#VWWsTILCMl++i8%a`q1!uejHk`&#y~2K*p+BwTsTTWEfY(~81>g!oQ_*tl|*oEDw*K+pVWaPA^oN{L&D1`3?Bfe5U16l5{k7dS*;j+EXXc(l<JiP5eZZyg^$DRV87mx4^=gZ$N+f-!%gY6ua(HSWWzUJ{aQ)|_QY#Q$)|77So_lS6$v5&9PtxJcd4~8y!uN+t(3z_yq{~NSplWLN6kc6a-mdIMIw1>?X{D=fO2M?luccUOrwg~vw4jsLZ%z$!DR?}zDOy^9$HEn=T23kyw>q)Xs;q9WXw@Aq*2>=o~qfV#Qg-3sR%|r`$*{mj2p90^sEc7av)Fh2r1*Ohh%umN5l%ypL5Z_O|KBmOOnP`yj;U0p75Zo#X4yvos*D;AB*pU+}#b|Gm_|7BuC8CFHw%$Ywk&miV)ie6{UDeymvwjk&S$`PMjp!Zz9LO8Wl9w*ggN4lG~<8&xoTSL!0|kr4ogvqD?mA8ikc~#Tk~oy3V+UQc@UGH%=TxLdL`?YJ?H;k`k394r38w?Bi8u<O)gm>nZV&e8!G#4a4XJz2<;V&S4?VRv}?Enic|3)nX#8<O~()90Zy*fhIJ^9_GA@lab8I6KJIX7I{%j3qWd^G>a3KHhE~i7LB|#cGR*1D?nsCqQy{Hc4A(x`?J0ma#T#0h!|%jOL&AK!g*rmGW^CAQ$HtPDtw8ad@g(aat8^?L^)UIf<sHubfX!>m~y+S56qp-_N3$m8`St!A4fA$TqI&t{T985GxIcavPWv9Gz*rL>-BMFn<VTHZzOz3hIpv+=R5D|ladHPs4OOyPKdJ}QaS_C0*l0uiFis$Bi&4sGzYNGsxX;7o!t(u!3vx%G>5Lj`w!d7tb>y5Ah=(P&W1*#=kn&D1-&8{^-gjZ>WmMJ*#Ek!+0~$5j;p@8jCp0kfZqjNwVHWd!8u_iepeI=eY|Oi`c2lWiUSfrpCuT|lJbTe4H$Kox?uP?!z9GB6d%r0Nf~&UvKi#QHMozqgtt0Jc@s!8NcVlGB|s0u0YyrNcq-ibg{i<n)_c9y16x7lK6?yg6l?z8ee4ZE>x8+QefiF3gljXQ4MBt$zJV4R8F3*HAleM(^m1k3$X;vi)=+pFr#SYW=3DF&ecja@92c|pi~4(Ejy%#rsd}i$HRE)#^lap7O9l8mq}i-E;Oluj=%{Zrg)}H1@+hykLZ&$$%LqgfeuhKggM(BlH^a@{lQ3b)rAoF<gT7oPWK1v@6Q;%*kBC7^{m)oUIxfM@@B}#1;^z6<Kg<B0jfDEZo>HgwK#e~P+6w|EGA^I<E$gm`RQ$Wk!7aU63}!oh!5;=0Hoq@{VX5QaPQHj9J;OOaVzE3F9#Bs-t1<aE;5q*1`KA$;DovZg4diZ??#RjnW!3J$YW8L%e3vZc7Lm|=p@dOU4&8B2ar2Vo%$;_xxQHO;PCA=2_MdRLoazG$McC?-)}kooyWCNx)eUP$1LD1sdD!)I*ULf8`q&t7)Nrn73@?_jM7)-VJ)b&>EePq%g?(zfPPD~tw%b$I{*~b@>01MB-X03b0Q%dHTEEbqMUp8GM4iAh0Su4YEtL^~e}hhSdZ=KHM}^72R60HwvTJgML<II&YD?pYY7&aIvh2%M(^7M(V6@QG6AuWo-x#$06AQx)R(DxE2Guj{fYi4oI4M?)7@3d`)C=P1zs^KPftx)KE|`X6u{z2Z;99G>a+G^ni+9#HmpKoYq%kzF|L0)^c73)>ZVW@6toe69rc&<hMZ0L<OG&ivZpevWow<6iq{c3Yvwue&N|xN-{;+*$t#%yjDZtDLuoUosbv?I}y(sGxmazyXfoSDFwDQFN^_Gw#>5l}rv2Y8I>oImjo?yAs`(Ha*Ui@&%?q1p+6tl1}N=LQfPogR{`xZuP+USJ1+K4+{`Vj`a#I=2ZlJwB~Za&q+s=^oH>7bcDuwrt4k8RUZpI<_!l;8~F61&I*kUWcF(SgR!0Q*cbvce?!>fG*`lC=Q$9^*+1l##Y^1FfrBXy;{l^7btxUX3{+b+tmFintL0e53H329b<T32#&V72m!>pwwIaxw|4z{yQ9|;jz~;z2G#P-I~ioEc_I{k>_FfjZ{RKD7Nx=^yF}yHH<MNRJ`P)jhl<Kj7=LU4`MyG5X;yKu?448TFbJV5H87xxUR_S+^krPILa1@;edjOYN$XR2{-X}xd&lJ>Fnj(fRWH7np>KbXcI8SHx3Y(@Y=F!GUNuC3$c7>>p5((5Zp;wvcPAL!Ie*Nhu0WnBH488AqA_Q@43E3MHPFvkeQ$V(MKQ(PkVljBrxvIlmcyuy)!H2pfj;RPm~OnR8yH_U75{w_GbAR7MhPG9*u!>#r1&F?^%4)IT1zLyTDOe&0<=4Br(b4Z_4kIXp-S{@x!L2k&1=XKmdn@Td=XgjXk6*zkRI_|E7lhMXJxeqg?XdO@;ou3n6D<Xs<h-=s4><7Vi*vB!=q}$D@4-bAxg!A(x@YNQTPc^rUGDy{;2Smy;VC_JdLE76I!r&F_3TcoS%-z1FQ8{<aCy{EP6nr%rH6Fb6NKLBVFX-RXYn>3bo6gX1k_(z({gHKD8Ga-BR_1(z#c+bOy#4ZE&W_Ux~unxcWr&Y^h&W&qd7d7dk-u5iVyb5$!}AUtmxHqn=O?xAUfFU+&nnsXY-iVjP2*yDl<x{m94!iXyk_Iukd8OlB>y%(#H1I~@BkifKMHI)1sqnNkaQ0JIy6qjyy?TJpGWwBsv@fWGnrGMT1$V_mMIrP5z1b`O^^We!pUrtktD^nw+<VF&(4t6SyVJcO3O}5#qM9{gZus5pdR8c*fQ%z0+QGVe!2UcB`^bLU+Sz(lC^{|Qnc|~|fJ#SVDtEFr<tSX4c9nx&TJWG=uED>ac?_OtIX_z9G!?^7<a|X!Juwa|wb~e$Z@*FO6m=%&p#|V9qO$-MpM434EIJh;NhAuE3l5BGX8>~H$mzYq(v@@>X_&Q2eTGg_)@|lAy4Kt7f&4NL_knWM~@KU@I5WK(Gb&wF$)_@_p8Z<t*7*7}h!R*-PLfHC=ZUrT50YCC;kmQW|q$G{7{RgPC;MD0RR2WecO*_|f(7`f;LdhBzdffi2FH0TznhUZnMQ%zhK~El_HO~9542HEO3&J-YvcTH%RAMNiU5?A)-edr*jZn8tplYlxG2<X0#n^BqzbGLyn`UiHyGTK!q_wJs<Do-*$B93N7ce{3Y|PaHykM3j&BVxF$G+f(t^x3F6)Px@4I4q?ue<)5tOXrV_tZ2E1LecwWH(a~EL!@qFiI_u0inA_TN^%s6SXDx@)m*?WT|_cwf7Niau^KTRw&#l(q_Vd$shMvkB&If31)2EkE_U2<mz$bL~^Q&@e2>dicUffCX@eshjzL!ix)y1+(aL-ab4<Gg1N2Tl7l{sE=Qxa`LJ<QA*Dni+n}H9n>JC_if?|y0AcGj=O%Y7B8x@6kfYuIe})cwXGIRM+93cC3tRam8I87EJdYqfjx)F&mxgmrU;IS;Ts+09h!b2q#Y1>RXB2Th4m!u!6Qgl=^`jiU+-@Gd^+Ht*<5E`gaj%HDz|h9kdM_RWK@_k{o6V3{toniFyf_q>bYd5S6>HmYo8nTbkmrPc3EJ*pSd*2X#vNPAAR}&+Fz#+Ln5ig@B{&(c=5xAk;`RQYbeOdWCoP}afw+<cwr(O+VxS7v1r*0&+n!AB3LzISi1@+L&@$*i<>1VOjoZcPsK(0gqRer(YVwKqi-fQ8&%}{XO@}Ep<|>sB$0PEYQbjN6xCA=tDiHi<^YtqGfv*EnN3Hc_<lBeN{w<EkkuF?A9uZ<e-Kb&}-=#+Z;`$a>g&N~F`J(SFG@Yu^^r`Cb;3v{>L^NQP8Uy-@f@lv13e7F7dzc8aZWX@-kk?ODQ4V^(fBdBC^N5;s(7bywBue)09Q_K;Q%U-b&FV=lV_@(ho993m9jiAGcpV-Okl0Y?F&ubzPiPWBNZu<=k}N+HB-w@<f>&ZLLrd}Jm0i4)VSyIZDheH7mP|lWNRPE2MzVu}t(V6Yv|rg?{w{&FhQK#OlWc$9z7n*R#=g!5-8PRcUjU*jFwsqSl1W7$5Xfw77{Yky53@`czl>VhMAg3c^9RV0C#8tZb=Jfv1d;i^kMdfc6a^uR9QSMIAs6_X-}Vv2^A|GJcrWIihS9&$y?m5JIp2gJu~#`)h8%TEGm-4|&!qcKGOOi(@LLLLIxXk->4(uM>6|iLvJjB|56U`zyAmusG`K#M!uu&r!oK#7n!F9Ry~SMKCyc>#+$p8wV}U0(R`Kb_v)4_2lsI#&hYxse5_Ld~#c3-iT}8Z;#q)>?g)i_o5@#Ig!B1*0LE?|)A}xVHc+9L<&Q*kf0`gD;sqA`2)}%#{-P3B)`|wmQDBXNe6>iD9uraK%3=H-^b}}f#X<}@<t6N4j-vLWFI5x(oa#{WpAvXG&6aNweb4s3UL?{pBBb=%6c~A;8bCG&^@l=5sbx1{Y;WDd@F!u%W0Md@uzg(9_MVbRD_f}AvB7ai8DgnJ|!o57A2-lDp+kYa|1BvJ1)f1lA`Nsq%j=@3N;rxeUcA_`oz=+&s@T*b{<}04#O2(fq<(rxlN`c3Y<$(MN7>!lL6GKOfq3v*kLS~x@3@T+25pdIAK+H-iOt+y7E}2)bEocisl@vDhWYv6&y><V$GbLK<l!=>vm7J1NBAT~I3^p9drW~f5((xS40o|O<XJ&&FdUS!DIdlQVbDQXOZ-Qb!nPvTF(<!3-_nCbnuRgaNETh2sGNx>ewo#Gf1YP=b=~~DDHt;yWlfyspd@{3J>luQWs27A{TxQa5##FyB6OtFw-DABTXxrJ=GIcMl6W%N7GLUBhaQ?{}FM$uiC~i(g2Ck?NX9ax32!VvHX9z{t0VP?tpN6pRHidQ1Q|%yg)w*Q`Xg&9%xfVWWIiV1EFX3%$e`0D8)o%=t^3PENOFHiY2+XbB!k?BGgQx7Ky&7}Y)(<(Iq+EjNOmFg*WoD`OguCI!)XdL(-K@Lu<NZqJ1ASI0+;=SZe}Vtusjr3}?>;9?MK6P$IlQNN^J&2f#w33#l`=CXw<nrYkrn=)@AByVj;Hjo$VKq8hbxBqm#cZ6nm#cY#0NaN0=h>{J4XOZh|>oA|IZ))FMEr9RwQWm2eAJdk2?}%wNK>s)iB@K-5QqH9~)ym5Y)z4urVGx7}~macX#hh=`Fdk-g<lJ|9}055~>541EB-dhQg*dG-Y!E<=nxL;V#!778gc$UbZlx_T)}mbg0HWZfY!BRDiO=PNh5kCQ-VaWnG(RZ7d)Zu=+lcCeF);@MVcQ{6rkFd=RI=U>;FZinzocW+~@SwqVf}ra~cG_foiA957uV0f8MLATR)MrLY?52np*@7d)V{h(x7WBEkW}Bc&Sx3oL*#<!|_hA8ICDggHdom^q!{cxW&<&bhX{{y-XP=yw)Z-MNpmDwgN*KF_MO<s~1=;=*9uQR<rdo3g(>Mm#UXv@wk}V&cN2^;q#!3;*ZDM1utty3Z)54U-hVjB(ZonShv}fkpny|43Z|TXB2|2@hr^vcZ1Ghy(`^5QktOAK9ORy4xe?oO6z~em)+X_Gk;`@nF9<)V8-$3Ob!4BO=8YTA$G$Ohi;7)32S;y1S43k~q7umK&4NoJ+1c8ZtT}e<2ls6!%{657L2BSWF}40=nQU96&@&EQqk}U>&9d#RLaDDZLaA5C{(<-uso8-V0c8kf1A#E%A6lM6kfUA1b!i5m3Q_!mq5j@k31c@E~FW35bREzqo6?)8)hj4)0saNHI2mgj;RA(n{t>9#D`Fq3dU43Vm0B$OR<loZUIlIwHsekH%!J53?a-T01;A9^zAA!Wj?&X;32u@Hk*HB<jxyKq4&urvMHH{}&2Kh0hFBfSG6r1sp&D;lRMNw8Ei5b;-FQMMV}OG$)}u2zPxRB+mMkK4r4WMkjyX6?J5~P+ZW1)+r_a2@wwyTX2}T(dE;Ak07C<qE2{Dd^+>XALk$-3rGdH$q+<)7`-25N6fG(9n<<W%BS`AvnborSj%7(zoe~52S=?l=gNsTOYA8>U$%5chLnttIWYtWuvN+o5TJqx3P?o+2@obCARfg3hZH~q5RgCx5+Fb-L`dN9-VuSo7$G3Q1}0E}0w!>P+$rAox74M4isR2H>y<zMZ=7{bEaRostF`m*wO{A7)?>AoQta>1=}TFCUi@>)N@Kj&=VSRd{$D#C*S|N$k62!}{}sRK)tz39?Nk36>2*Bmd^@F6Jmbqt<-h-}bXNI~{r~;rt?yL6zns|G$Fx>DuXK7V{)wlwls=X2Hp)BQ;`?|;kJ8^|owR<%_~%Qn*3LTr<I_0(v9z~RY3IM4b-KNd`zP&KCH*KPozZX0E8S)NTdBM<&O2{(S?T|+vOb>EUYA`dogOQ;9^=c$R@Up*pIT|B2M^!mlU=4=i1TBa3a7@DCk^R?$<XO|Orv`&tUVUZ27`4=<s$PkE)!9l`O;^*)Xl+w*qJ4OOq>12$0D&k>5}LWnkR+VNteX)WebS7SwNY2vtirSd(obXkLeP70wV2xBMpG`$6q@Bzvg0pqc@Mgk!5kSQOI7lzIj~jdW0FK(EWw1wffM>>*(d)QMC)5)#QB*hr(Cy6*Y>~SSp6J(Kxw2)6!7ZtNV8g|1}F;IGg*%ri^C%>FB#l{8^%y+MFw0ktU-x%9-7N&ysTqqvkH=VX(ss1x<bmGbM5t7Ko0Tt{y%Z)VVP^=M9<qLrmR4N*&V6u$2%`C~c59Hv90wbr!aZVVklkl`_hO=QTQE>*(=FgxUCLeG=xm*%%ieI$ERqE1#5i!sgJlx4GHoGB`eSyw5m2FfI{oo~JHh(j^Rp$r5fR>^^EgG#Q`RQGIOauyoArxj4)jIMfE}*clrNVlG=xXRS&cBXn+|j4(T<X$rplVDrlA4^&eI)v;klu4D+|;qjAcS#eG<M6N>X97mxQU6ETr3U#y5Nmn46l@QBF7$=f=bJBw}OC-@qqSo=Jam=IUASE%0Cd!?D9B64sra6vFq-@Wuv^hr-j>hqsFb^Yk8>U&9V&Zj)XXw(HwlV}#k;E-*IC7lUE~ybmt1ux$b;8)3l10Svl7DP!yp7(#;Equ#qoa(r!k4r*<7}u`&Ss7ue$;4&gu(CMSsj|rYG-`+u*jM<TGN*bHBm4$tYGL2P1TjkgbX2ChCxhF$WuCd*=FRAGAXjs^k4s@Q#KYw4#Fg>5*WpvZ{fV~%}J(Zk9Th#59&F5FG~*c_~$_ZRK1yV6+JT1>y~q4k_!EbP|k0o!y?_R&03+icBcdtY6CqH#TZUpvwr<3*F2q{P*axlTAz1)s!F~-u2~<KAtqs!TFK?@63c4#)8YQw88RNyce$$4ZU#w|u(9j&xhxIW7~9zB+RSCDuS=d-mv>#-qMOE$J&#RDbaW~YK8Pph=+QkM2t8G%FCNY2vZTw?E>B|~l%yriqfpXVnnh6*)%|*Mo#=H`m5nNDPDAU&(0O$HwDoCLRhohV<4hZqsmd&YLj(#)fub%7-IefV3)zCbl$;ExGg789jmBP-GY~~Z?+3sn(-k=jgGCvNnlMN&{;bz&&*eJsf}3acCbCe0Lir1iY7=2Ln@yPlC@tL@C<LG}RTW1<C=+QmWCjrJ@nRoL{(OKKbjK#_%DFhU&6lwDjWNG4;#8!K4GGH>#Ue@mI6#rqAD%H1E6R*k?6O4R02*sozptD#{9IRdJaCdQMmt|(5qnlAKUA*Lm5nFIuJ9`sAd4+$^ykwT#7xsPF*+q|A3@YQLo{VH_23>J9w266J{RU$n3uaRjKjbhL#rB9Rj<?ObgG^z4i2iLQ5`O0>S$BPgT!41=pgZ^G3QanKuwwYmppVePd1#j@hr<-*W}=+_VK`nd_6qq@E+PBqS~T6nB+kN$%Z6K9uM>v$Gzp8Rhh8LtK5Wx<FCij7OjEfDr|H^q&(?#hrbprQfzK{(IR2d@>=AU7@u2m>}2<NJRZ-~>|(A;7RcgNcyC=(tEP%4gQr!0^;_N3l)=+IwWqUWv9L?yEDgjcilQp7(oBw3Q@c8@GBxWXu`F$oT$V>oN>--V)mKx_SEsFxMf0xcn%?v*ikhgdsIE+1T`1}@xy#g_3{jVfiZU>*;;zQ9mob&DAny|Ppusl^4WcN21k|Gr6Sakw$<mYMWsYtdxv8fKWq#10DKwCf$~<8*ah>bxd|LG^jwHD_6Uo(>zd0|IQJbndz0d1(=kuAGN}i669$->t+~hLkKktk31id|mjnx`Gp3YH^9>$0zbSK?E!l<2d(c7!GvA)=HV3)nUdmDRf(psZz`*p|lqKm|daY{5Y8j^Ncr-p0IvM}l1EJadD+lJa>EozzUJkp=i<#bI#?5sOhC5!gmMa*&3Y&2(<@aIYgzRz=WDK#8lWg|MhlGfkEC3hGUjEkyrV1kh!lxJ;{eT7lv8k?_S7Di|N+PXZiHV=czG#9z+`dd>>tEjbDLEST(Zed65Mu!bzT^(}GW9wwdOxBjpvB<&Px$}l7cV5FZdcB`ww-iPVvip+AVdrqXK}<$CX_qBG_KkJ5EmLI(^NY!5k%ff{orp~Z1dPQCQOp*)G#TUpy>RmRNGNs4TrZTE+m5U+3fpQHPeM2)l&Zg|Y2<^GdF`<`U2^WRo&b@Vgz{OR>e9wS+fl3%k8+2_!`GOF3()o4l_{_)#@+(;7`raV7}Xw){IMG9h*1nPG>{7)gSu5W!#&?&*Os4UUhb$okc^KF4GSt;`LY_ykzyOl<GG-0*?8K;J^YTovgO$jJ!t}wUsN@u;AC{L>p_?-X`C<{>p4=Li3%wllNd~Wfgmi1B9RQ?fD<2P$mMcz>4<rPp4maiTv4GT=m{Y&*pMScL^PnN5K-YQI)J$FfPrN~%@bsZW2tgCM}h^9Ys!*kq4PCiDiwbH+OKn3Ol5-w6%?`7=$6JB@qHWdk2L<Qlv+El!-a_j5yu}fy%bAaWqgqE;DJ_fa2<k2=@9)sOh`yjD1s<A<OMz>?u3^J0CeBMB?Cx9MmjqXsj$%z2_g`py1+UQME$`kj`lGz@jzliB3H;jK@_jm8D>2YU5GyLmG&pC5&xu@;@Ossrrv6;SD#*GeS0sy7E2nZPf6`hi|dToCAN1?8@*oa(@I)f%Ad5Yd`R8n^mjSyymD5r9yb^+FO)vzq&Lnwy~>K+tH=7)W!r0|rP$Uf?R*&hC#4o%{5~tiZm+HIN@yje*SfqvVU!m4+c^K@jZ((w_j;8Xu0OQx@w$!eQo{He+j*nI2`jAj>W{AzW{(?b<zRwArl@cb0Rwk!QnQq$2@>PGNXpgb{@W;PU>A??%{u-=XU=JNoi94$GieyQ8DakE?Y4`VB^vMKCrnl<AdH?+F5GQA0A=~nt2Q<<!`R_)I1v=#U*h=ltEIC_dEFsUT!<hcA_9X8U+<k><*ifB$M(NUi(7uB(>A^JG4)!ny%eIQqxn$XsD+Ke{kud}!t4W#HZ1>byknK4V`LT$C!t%&nq@HNv#P%`Ct&!OG`NQ7DSb><YLhW<T-hy?XU|#bd0VDA>~7YzGS<w-*=d<fxyUq(OruPSe2DQ)L(SyLJ}|9yQfXzKRij~#s%9G{!}&#Sht5!G#rR4*rV&rrm*Q(3rUbn+Lda>q;!B-+tQO-rZ*@9vrH`k*_d$ML@Rnj*?R=p0N;)x?GJ?`+;e@caVks$>ms(tB)pRP;r-Eb+#q$N*Xu2T}jK)S(i87??jGIlktjmH&Ta<T~t^Rj`V2OZ$O%w<t6_E>vY%nkobT8y|#&F<b(?KJ&h}5e^0>Z#dmdbmTXRKLU69i`swMx^U#0sM}vRCp(2QqafvkIf8Pg9kyP#s-i&*^y1GzW@Eh|StzhRn$sScHL~=41yha^5VcCY0Pc%n${ToHPVM5l+q<6&&5JdKMO(tjUy2K@=)e8W#`@uHrabM%Dmv92zj5KABjUSUAWa1A;J6QRdlh5@o49!aR{!bSUAUL>7r8cg2}lAW@YAp0uchRE%|{8UY9Z0rOA*C?XP0MIxCv4U;HwKIFqnl?u@$#MmgxQYdDaVPIeYU;qFB0001=Ou$hl=BZY^8<tVtzOQ@<PRb9T3X|y&y5b+Q%s%ziBQK+|-aAYC3`i_S`APePinSB*xqusqc$gp_dJG&fTqX$|MX&DcADceq4v3d1he{&d=V`O&5-4Kpp8#}9T>^#JEw%lIsDgmkuZD)!D~@5&Oori=vu%}?@3cd|1qc~OsjaOm#b%&p&9iE|Cf#cj$m<?|c-`&3J4Ac7zAk%+&NLZ6D(?p(^02DV#fZk>WkR|}w)Qu~0f7<Wx$sL?e2!$orV_eXN(#_hN%&rTF}jwYSbL*#bQvl_jr?PH4?R#0J4HbW7eS=r=pXBo(R?<t>9C;#VsMFM$qYCkkS;WX&jJr^2ZevI7*K<hl7sVGcwUWbXv9?%vZ%dC@-$SsH0KHOt;ZFO`hm@r!>OL_1EMLerpI7cx>ya7z?1_#6Luvh_|cif(n2nQ0|=;-BV0Nx83}eGMR(bFgCdcPwf<x)hZu&Uj@%_lI4#k{P@jAwhN(N9QW5*k%jG4qdaiAd3d+s@(gNb3vL<RHw=PMO-3uJV!4$l<I{15xZ%UbI3)a0~M0=Xf!m~Wpb{Y1-O+~)er-dT}MXeK#M2}<_&>FKARl!Jm94VugCvHoN-W-u@#v^3I*H01|E=Ex*>xgjfo;+I|u8Hb2<3dk1xESiDX}G^)`2`<!UprX3*U+Dr&Llf9#($Hm#y#N&>x^TI+CT>=GbJG-tbNY9?h+Ivkpd;no0R>6uzxg#E)@2Sa_A}V{WIN3$#Sk+UKHUUqhhOno@Uwke9PcqT4>V7a#q=|ifC#$%EOVBOgX3Uc?j+JI1JXW5dWc$R$hp8JP;>Y&7`DX$2B7^7D~wI9f%J)16J@7fi8~nHK*PL6cenH8)PWUYep+<JZAJ>eA-1?#a3=m=e)=-R!958^YXTEYI7yXZDyORrI{qy8tmwxDlI785B1~GSkB2YhhA;U!RhN5EC^%~+U&r)z!kv<)ILdDEIu^H;=krXUZ-+EMfy^E^#i}eXdIp7Z;S%`zsq<-hX84ji0y5-^VTHw8#UGR&6UVZlocHN4YxdzRUj}8j!#O(kp{;<3#c8NQcjP^t#nqEv<D&dB|@AGpGGs`nl-C5a|{Hvr)R0W`)FNvYl&Gzwry*=LD?NKnd_N*G=h(5Zi9rMBKfp%-GSEZpw!qh5Se+T{vVJLdeplB96`2W>gwljwi%kzJ0pl#Zv_Z=LmNx*_w^r$LXLyrw@U~@UM6@)3=!#zZVZ_=@cAJoOwM*=;AqZedwI^p|Gjsn9S($_VX`<S1IGKSnV|3)_63V+pYqS;jYgtC?>E(6Py2N)1a^FWc*c-|v$jYgmY*V3N83Q~w{!H|q+K)oGW5s$u7Q{dxesA1_B+NXNu{t4k4H<UOi~05RG7I?BiV6=E>QyK(mH4s;@!y@QQk4N2RQ<wgro+Ju_<ChsgZc9K~b>Hs~*8ycA@z#%d$^genYQ)>xbW(axp{64I`A?Ef_eA5h-hS8x|Uzd2VDPTsfrn&t^SjX>Z}Zb#Ee1NuAo7CZt5}cr#Gm3(RP+Gbn=KY6o@%kn`~)nkQ9slBe<R=;o{qLX;zrszq}k^_d6TqmX)XbR3fdiVV8l;T|!~YAyZ-iDERQo;1;~>{xP|lcmmabtNKyXjETlN)7bYxy9xV6PcMGtOKvt)HSFZFAST6y|R=i-MJrnx;dDJxB@GKn;Zc<6{r6r(GM4hcBuRwz&Y~3XpAu+XGp>}P$Z4Gd74C429QQIdm)C+%}FpzBnzTFpa<)(<M561I<#{PV%JFS{65YIJH~7?!8AHQ`GktF;7wrji|H!cs&H7|DJDfPr^*Yqx=AdI-D9%wqJ3t!xDMA0X-X;T1&dQ$5{N9619@al=1iJ4yfw}d64(Vn6C30viY4|rlqcRBC`8EIz+%WNfI)`S>C6}3Wfy9(LmBna?u(Q%kP42IrHXWxOHNLAp`si-5O&^oeRBV8x$1^&WX1&4U)@yU=U)#`zW=Dmqi1gP@{N9w2L!I91dk$G6H{F_HXeJ(HQ{M%^_tqp`)?{0rq@Xc;J5?K$svJEhm>c4Ta$QW^Ueax89*#SsWjJ*&DJQ;G5cXk_npTnwIvLGgUK)120qUsUH{_?KDqik@L1_DO;sHE1D^z3=Py!B@Qor4W{V%d>*({lTyNv!M*Cl=)vPr2Q?>rc3gTGmkp(3wzUZ+h*9-M!$9Up+^E5gHu7u~8bhg4qId!=UQa-@6*ZLhhZ9Qpyt1`BGX0}+Q{M{ULQOMD<fX6_6%j~SOqAM3bj=9YEuLU)Y0t`qLI{CYqa)gOU2>45uB*0!ik&mpg0j=fs*#f;~`aUOhmu-d+=#!E(LiBB3D|n@##m3oSK}5xo=QUBAoGw%D;qT!~!zn-seU=M&2^Bw=GEhfQjmId>J%{F~SE6Ihr>6U&=2$E46^@!BzT&CaDGG-!e--Xzk<Ce>hif`)DKOzq*=yi$#jiD{np1FAFQ~c~zI18~uLQ%3h{(5_U5^0WSy=h2yM|1wvCvU+5LKpN(V~@B95o=1K%O5vaFN>p%%FgXqaU$Iw9zU#iV?gT9^W!2Z&r{+tH!wSPDdH-jFLnA8XvbLmuH`kqH2ISLrd`KP<TtuTlkXk-e5|Fxfd82dKT<>{vcjvWpRFitZ(>6gP`|+0_9g*{evVN3_Q_$EVEO--|JA5laS4(=w*R)Os6IKN{q-m;KAr%5tjt$<}ZLbjD8R~ZWxp0dQf%2Az4t;nQ^E#g1qFeJUe^Bb*aoIOnJw7_;<7l(LCdWM+~F=NazLJ#r<@P%s2uVxAcL&cBpZ(cVIU!!GljxgQT`S8N751MowlHg4g2jOFnE_k3y{Vxi(aeK>vW^148?J{P!$dYVpYdk=?t^4~zeFoRC=}Ly2BQu3l-vXk+CdjL2B5Ty+J6+X<S&)kP3^kXT0Oj^A)JQRORvin{v+;<2P&$=;N=1kaX^A&?&?(3l)GP<zLa!L5_GdYn&g=Icg3+%kt*-EqToxQ+N-IYoO1Oal?c^VC@HyUtY><O<-lUbj~j;x~dl@yi$JTt%4sH@<_Af{=RoO6V@K?vGX?O55KFKlU$W>h}Twl(h*ph@NJU{RR&!oWWB&S-Y?Mu=WH+yY4-*j7uA}iyjBQ&mWohuz>%gNYTX912b)jtsy<ZGB{nxyd{J^9}}HjFVhn}(wMt|Ynx!nzrX#y<>_*H@wd_vO3cw91|Rz6V@OV^d37OGX_Y9^M?b<K*#`}e1kw@30Q2>dFVFY(IQ1an%#C6vy<(>zg@ncl$)ezjA=h?TOciHZ>Ws6k!sz6&q>t54^qG_YkovChTNlrTfoo&AYpn`Ci~#lxL2wWvq$-1lQDIKcKiY3mheP8+3Jv1Vup|@pZUO^ysU7dmvH@gSv6SN3c2_A>xeC+S0)`0sAdWc*b#jWM$@Kz5UWn3bq~K+<0J`8<LMsl-`FJP^mhv|t2-7KZ!31b~GA_EZqQy2x;~OCednQ!50LxkK#U!G&(&C|Zvo!`;1p$6qm^^3;_qbitta=TIY`zK*OCplp<2UvB8=AZNiW@HMyz}9l0*}9b0p?EocT2;9wq(dub!rsXK)g}hte^X_GCv~+4)O{2A_*<z3ZTF|AVzdB#i-+%evr|D0HnEv*g>%huSPHC1plSHKWM^Dt_e59KKkGf{RxuCsK@I02W^+I(cToQJ^ga5SjDRbM`k>WB9O|xqVUGU1<*QdBt;=jp6x|baV}DU(8e6b9tYpGMt&$JHL8M4<q$$V(yoR7)8?mdYQQvsP8vSVr9;9b8$=uz_nv5OKBV&7?nCmytd5VjZFd;I`wx@Az3u*%!VTR=E&Uw(n#kaHBAl7WWnAJ4Tk!ABiLU9^eup>dfgx2woWINC6`R|bZRLT*xy0@AFBi?_)@Bvb3ei5RrgwyyGAla`F~JYt2+`OdGru|=@jxO-=4DI3YuHj9UrSeIuivJ?F$VI=m)%Cq8;i?oO}#h*mMv49Z*iK+l3!GN2tUK{EUXoSBk?DJOlf%OrMZ@3NI{QzPINY7IKsclcX~kbiMvZ8+Dh)Y4z^mV%&Eu>K<%Ze$5*zeD<Hn~GRUvE2FB!FfL$H^N({#<OaCe~CHG!h8;R=u$QcN8&l-^+4K-lG6TUf|3L;6tqn+LSVl+jnMc_eE9ue>P*4Sg2mG19+aiVGI#Z%R&SUFWokqcf1#?ny~H3i6`3HyUNCV7XoS?ayMS-MK^(95_-OS~DM+aaD>Jm}-d!Bf6vrITVS{+`jTzh<641T1xsOA_vf8g@r@d|6?Tg-ftBVzEYXYhn222Z#_Jeddd{Z8k6cd>4nI^z-7<`6A`9!YE8SKF(k{H}~-NIhe@s3fF==1)ISl|NYUl8SYo-Q=2uJ5O7#LEsQCOio;}Y?AEk>#>gFRy93DU-PE{+_M2!|x0rgh@QmT14cB5|Qti;X5}x6Y0jD6qbdlw6AzynBCDr3L;q!6TNbC+%99>wEKT@GUU1&4E=m3}6isLJ?B14$K+h)2Ot3If?Cm+*$7CubRrbT~~*1zecD{3fJ{Q<?5^{^%vUYg<6Ch4}7<Pw@gAeO=gi$;wZyyF{lV}*H#&5podJ_W*#?_`u8TkMFT`(Efnh@z{)e-eCvRp-?m+<}bm)M(lRX~F5lMQTMw&}`qKz0&2FcTKq#f9v57oU3bnYF8yd@2DEi6eAx}W7^{(NTo}b`|Fs3D$F%zR;SG2*HRt^JDe7$O=>YdfpTHd?C}i)wG7j<!FZ*(fxyBrrmk3ptP2I?<>qC04jRs71x;vJ$h`OW0x)`f185%baZ%}{fOUh@x?91cy(b=0bcH)D3Mmg>6JbRFAfT=zv_NpJ!1umbD~z-=l<f~$VoP{&QcVU{J9Idii@+~3^<=q2ym6Wsetifbali6`CBnZ+6EpT+zen<53WMkAp@3UFFgz3aH$W7PM+`>c8fUxLX1MP?4<4z2<}jQiH2#i1v@)8+RYR<&JBH>8Pjj6@`NLGF@oa%eNo~m0yqbBdQy^}LXa!DcANjrLPYSU|i~LomC-|3Ulc_vYI%7s7bL~--^vSq+JpJem_lP=rUxf#0aT^;yW!w+20G;*~yA~N~Ory^^hg<<%=G@BnQB5lxr5F;^<m<&)?Rl2@?^*hyxh8HDS2`y(i6K5a4oj9OA)n(-Mw=NBs;*<QJXq{#*@EMyA}upL)$ssQH|jZ+HaLSx*%oM~9ldf3%-*1+vxWVt$Lp2Lsl*B^HW9;>5g0Huo2=&-+PZQKOtH;R5AZy~y;TG}YFv%%z#lG9o77AJxb}vrBst`+)UMLzM%YDNLLDzI!b2c?AmjIP_RvTPsGndJpgHJ~m-{9T6CTfU1$kBzk>@xG1PQadkiPPgd5M|=PSnG=@Y-S5M@3?L<K4-WaPL@XSGj{+ZqD2$CLaTlB)87MDxO>X9MSDT5)6@0Ro2Dh1m!I1?`Z7X@sxVva%@zZWU|=<<36(sM+Lrv<a8x8Y&6f$@if$`K`=;Bk>Ut;#-UchW^7^nksMbfYGv<>>`ARaXLTH-=oPDzP`|VzI-}vVT5G(n*qic{ke40???<|pa;yNWOr&v7w|JID+9lseA3Q;rr-=v0f;6y`Hc~{T1vF@Jv}%qe%YyX;pvza8N-Kf8vY|C*)K1(pZIT1{7a!hHlJXZ)j&$>~dn&gHTy}d(!t_=lM2^9sJm33O!HHSJsEEyGVL;|&qXW-3h0m8`7)(rmwKF&1U4c+I`5e_(cQ*iRexAfQftv{u2!9r^NY@i*QlFa259_>flX92oQ~QyVA|`19)M1757>k+zbr=2&ot@QJ{7UNQXg1nhEUcGTu|1w;02?VeB5r;Vm5(EG$v{S@n-Ra5Ejm|$L;Moe(R(HsDI6*4ELH+D*NNLPA~(-PY6a~F^cqE#6u#^qmcAdpBw}(01Rh&L91DdmbXzJU`vN9E3yo%#b#!H@uV?-^GoH;qThTikX!ep>Z{Q{wkFts6s@oMO_%=Tho44|JB#BvhJ}UxTa5WiV6zL5lpDrZ-aZWsM&Pq`rmaPovk(498SjQ4tdWMj-T5(C4912hnsPhjh)k$Lmzr~ydIHs^S1ci$3{O18P(eSU}Ivu032E=~O&{iAAv-STiT;%QdskZ$=gY_;Gf^R=f40r^i)ggSg39|PN1P<59u&94Q1?^Y`sbhzwfQT7~u8S72K6d)kU`e!kmKCe0;V^cgoBs0dUx#c;dzi)PW^QGdZkbRFF#H6-z$lge=3k~U4rLl+nrT#6s<>(K9QyUVg;U2qGojZv<ha8(F~6FV)<7r`Q)k967<hA>;x{&!TFE90!Iy@Y7DRl<UA#MasiI7f19^6dG7B?dg)4|9s>IG5J>>ISfREw?Hidb@0}BVcS#Otx&48x*;>I25of^16>NTHtn8Wz#6c^UOA)4%lE$SJgbadjv{MWwZLr9Pjuj{gsS$L;}XTPdf0kl&)#q7!SsB2is1c_CgJ?1*-2TkqktL^%{5KldTOnuysFcjf>NEOb_f*L9;%tPGMGB$oyE17(0c{&DlLr*PB>9>rJE05jA6~#@96sYcd1h>SK__nYyH3Os}r<A#B&KZc7+$7s%!Ym^{w99yERZ*!tNL4wEJ7r;jVbWBYl*SE-J=CjY(^h!Qn{j_Jq*u9^BEKcHg`8LCWUP3VS?MfFFtzR*CJfVW4EGmzzb>GJqsM@x#fnMv{*H5!1IRCVZqLvK89xXiz*cxBBi2Q-A_)Hb6D}I<cZWy4xP5iFblFVt`M~%HT^P)`)Nr=9B#thFRlSjjE^AY?(JX_gn6Cbq4?n3#Fx4#qNL$w=+T9v0b%t7sa-`Vp1swH(v4%5Zo`GElSJNRPvHRK<HjCI_sZ*~oB_*+Y(x(%(1~W`y+iUk)T;W74NRA0poq^JhAR}@*&`FukN^81)9*+@MI2LExa8eg)28Q$-8tBCn#71tEc0GY7tuFcZR=k7K8mgoQ0}i}C_GwT5H8BW2f?hfJtA#UChn@R(YwfcrnaLo8z6_P`T^&a6)c`;sJr3I0fzqB&cd?UB{81(|qy07&v>QF+bR_y=rBl&s9PYASJ&d3IY3vNz6-m)U;DLAT%`Ls4w84(2G3Q?5J$U@XqWj$Y=&q9!Kz3r~mVwW{e<*lieH3FsfFO^4^yeC7W9Z;td9t|hMp82oVEY;=9RG`@{w6m~Y^4D~tk7f}5X^uOBwj)plu&W03kaWK9*kwariEpHHDP1o$ksIjPO0sSO@NmxG_?A&ec*w&GH#`+Sa?+a<>ovS6R0HB>2o6~y&r%@1GTyWh(N>t#7`pHuv$rJ1Lzs0<Fb~~vnUQ&6<ZZ=hl$c;5!r{Lom#yIU+TzDM+k{4iyxdvwcYOC>>n5KP{f<EQ1gIEPTNIT?9Sl<xx^wA)8hmodcl+I-mSzz^WBd%8z3k78d=}?O%Pn0hC9Ww7KxlS;(K8sih<$(=jq(jWd=o!3EDRDLr-;!@pAd|%L7-Wb<!Ly@;HxIM_eZsN;{I+#qs^=-fj$qeO=Yj1q}j8PPqE08TrZDuW$T<GY$a2_i=7gz68&Fh5`N5=4;7S>M;cpv5%;@+>6+YiFE^mOfTR+ncgE@7wNtj`oj!`35{HxVmIUzd5!Z9fEQD!3)KJCde(7oSV*T$b;N9X&eQLBNM@9>azz|J>v8%bLSJILJ@52ozdu9zsvHard7CT$*O2HHuZ=8NaN~ZvCcgY6DrLWlg=K<rrDeHzzw6nLaKXX%FEvsmp-ezmpjhgbdOE#IrTb06rf6AosQ0KcR<N-Jq7#CqlXZ3{kC#4t)3L$gd+5b3)!DyLez^X_cWUuk>vlJ5n~H2DtI}m)P+WB~KYRtjSM-O+w0~16QFw%lwo5p4y5__c>YspPSkMGGg<*;gLEl6I57tDySQNup90KE+8E04r6Iii)hFXDH5ga2(0Y&rhz}jibSMK))nvN|iD|FICDV2C%;zBF3Qj~KDEl9iRoSDk$eHRb8<zZ3s+iT;NKtI<GMm;1%GklH(q9<VaFQuWz=vqBYd)F!qxLOM^MXVI);ds`Nk2yz)IUD9rtPfI5%#1S1pLO=BxLjQz^U+@VlaHt*&{P8`#M?`~$26mURV$(1@jl~)AIKO6gdb=p)^kw`&<$2y9E984-=&>K1RccuEh7jm_JhN5kR-y?Nko{oh>;Nc`T=<@2lIJR;3v%bV!oT@Wh+;}2B;*^;7%<9bVCa#Hns-&5868szOhAup`d<_`EaUCi9*!b_!M}Rzi5u`6Z*sLzaTR-dk*EE|DFHijObKnk$D;`r|BPO;4|}UVK#zEZsG<Kmv)R7yDf$Z_hE?)eMcnyUW_xZa&Qk#PPv|M1w#Ljg!iv3=?`4%UR!M+;d675k-UmE+SxbkTovVHq@`V%kWfsmIf8#s)9Fy37X-SWU<deuygKxRs#xG30aw<mRa942CYF^#Pm*|9=;`R{{YaXpC(Zw&dY1zK)XEkIA)TIC#NL!2tdev1A}tDQ-iEZAA4or2^jd@U+!h#2H>f{6BYqh*Mip{XJNF8*bQ=R>q|n=mz$hN$yub2!n-J}Uld~sNV?P(*MU`nKYKbJ|;ZJA9iw_+(ZZ}4@4C@@t*I{;U$Z^A%BtAscYyDNY(5bT;C6Ex?9;s=Y)WO1<Cks8w1tbHzS)Hd<tJdu%PbuchyJfa?ckVW{g?hSsCbC(4eSe?6vqBYgj`kU^t_B_8IkPvX<s7Dmva(SA8lRqDYno9i9Dzij<1<bUswUXvR(=9;T!l~AW>7T`S4K&&k2za{Nt$5C)WoJy(s`a3zR+`>+0X7UFEVj3R9zesGo)?Ub9XBqpbSQefCa@Ly>`a%#galRRe&k<&+T=#0K+qXnwAGkU3t*R+6;7>caZ>c*=MfPO6>>e7s+TrHTqC6JwM;DENuJg!ly>uPtNdcM^f{?$=4#qiA`(OmFYbCZ*kTEho7Y@nScfN3_g_fIin%t#~*61V~JEj-~d<GL2F+uo0x7({c$4nCVkoMJtgqEhJ#gF|BG2`Rc++}n_Sw7jw4ZZ$%X_m3H_^_#zJIB@S`1%VCobz0KA429Dz}_s@6zVE}>WfK!rX9=ETz!Bf8CUu~YM}cr+1R?5xbugFrzonfbW1RK7<vIp6t2%H9C9E=F*BPer?!L7bG-kA4gbPh)zfH*(qin9S-RuShag?P%6;DxFh&ib6gPp7ef0sBQ^mM_hHtA5_lp!D+X^%>|fjboH=<C*?KJMINpodY~3AB%P5*TLN{tiwNIQ&&y#trm++Rk<i?&*$42!)Hk`lnSt*npk`ddjY9Td8JbUFH=u%LmxPvdc<vN}=viANrK`I>rn2ObUaS6Fv>+otEBK0Gf=FdHX=gh-bI6J%YaNPsXvEmDwchtPywZ<EA#j2U`%)FnQ#cS&4;Ku0BQZMVC?1S~4fr|3#~Y1@T3M#b;*|T{Ynj)8f#a#n)3aG=Q}dFrFE~F+qeLqsmX9d9Xx3n6$5n!cUyOVwt3Z%vK)X<bN@#vk39Q6w%6&1a^p$y=ZH_oiAoNL3l@yI()w?&IbM~Q7Q;9}nk|EBj6U@liQ3YEzt=EdFj{r1RlVxq=p<>)((+G^%@VX<0dLoq(1KmZ@5top<oN!h~)3IkaSA0=2R-PsZ`Ait`Xm4S~9Y%*Uwg^qLd>Z%!+C&ntaq%qHY6fV2P#$B+Q^kf6O0-2Mexjb`t2N@uGhx|SR$I;rBHzyq=c6sll!|Z=HKNn3QdGi*`vSFGyZ#*B|57x%ECMVd3p8A#U1Myemr4*<Ob9iu4C4W$r-JbdJuR_?OaP9}!74xAh{};zY={kJo4j!IB5Lw@_b%cf%~88(=U#dUtJ*cI?>Hb39f6+8e}V-!6TrBN!2wYxO0EQaYomkjU~J-V0FkaR!hjQ9DHmNWhf?<UF20v4NqprraY%$0!`~pJ_EoA>jgNyZ2$5Y5I|LuldjA3l@@b0k7oeRO)0e7FX_*OM&TExAX2bTkzz!@Djc5S*?Z2Bv$)W|^g9-~(EqW6g_&*9sCqXdo7_`-YJaD@p#f%>T)@hFLp8*M>Ie~fSFN2??yzWknG3R%H{EX+ZkIGeDTg7_X${nhQFc%;=Y)LuyR4!g^khOzx7kh|=EJxc_W{AIOfc8~R>i5-q)*uvrdqf70L3ugAR$Ny#QSUV~JVJQ=h>aYJim!uOevdGKHCFIw49kVDd4Qx_W0CO3X{h7+_7Nb2C2xRl9;a}`j6ZUF;d3HrA~l*xpw5bL1rR9XoJYK04{yJ+h=#25H;WZsg?ZG5z&47&G3KS!o6JQnj);RoWIz>rZ17mCT4EW)-|&Flq5355H99p}bfv+lJ55sF5{X~SS9C@hFkWVBL*omc0Bk_5c5!v-sC4Fd@+Y*$Z>y&W9aaQHw??t2eD(yFAdZ&l^B{eIB{|W-7nN^&yslpa_V~c6o;*CA9c<!k)!X?rUxIL-XV}c6QRP+tGqp;GGKJ#3JOCsKXKmKp%@vP*ON}~Kt`{ra92KOCez0Z8<2x;5+&&<1CXsE+;;_G31sX@_9dEv04@(lAbb0O?5&4zYvk*AO%EZiu<n<N+`YIN3bS&)Iq9$;4O*!V!Y%X0gH+rm*)tCwlG`+D-c}P+ymZbW3ynWWXVi)Tac0s)E&qqo#KSKbwU0L%xx#iB$_P{|4(UbL%&iD;a4}{n=r7UPhZA?rZm5pTXanIA?4Ne-hOxD-VM}y{sLVY;TT?pikmSbX(`V#P2M(_VmXn7jLz8riV1AGB5!CQ5@yx_L~3MdN-xZoHWglCYE5`68q?U0~A9BC;tj^aK=u?6{@lgz8DQ;R2LrX2t|JpPpreV+|b_O~^IZOLDHA-*i=fG3$7>r;*P6>o1+H^~%;Xdh?zzPF{jT!h{Z;dJS$`?Z+;rZwwID6tv9eOl+K<u89uysK*M@=h~NhmIm<7-|;Psj#L3E*~sgPkj`f?5@ry)m;0ow_CdcRt8I9@6x_;#d}ISza(y)cO=+UHtlv8JSD2`!Qre**t@>$)4j+ww)zaJ;9%wJIyMEfm3Ll+2L6y>{_au?UZAn~EHYsi^YErP=D_PIh!ol>#L>3A^`DH#{O_^6?G<SOoGF3blW)=1XN=(Hsif%cgW&OC@Yq(0__1~D+N@V5W0W!Z+*;J)owJ;u%Z?W7ruJS=Y-Aq`^C?(MOqDov#E7Hnlu!OCTGBO_4g#-LX1c;x!WQR?lyN*@#sQ#e`MMWgkLTj-oL<z3cx2r7bWO~>L~5^znRl1!^ES?W@jPLL?^d~nqv^)!`iib1i7bdec7pMNDjgSG&@{fz*vmg?_|A5_09qi$<3r1)KlnldgGawZ!nT`_M+{DJ#ZViuWQ>EwG<kv_CTUbP-MX5ljKKUlf>(b^HwchL7@(J3>L~vMqKf3Yw=QpNtt&N7n2U?TFs^~CyRNqmwG?BC$d+&-_&%viKUDQzGdUcmjm@JC1Q#`NJh$O-0NAG*JrU-}tO!nlRJCwYFHAYvs##;h>F~xs(yV&42L!Z$1A#eAl7f03+`5{w1W`F{q?$|9R+rY^o(UnL%J_mfOE)Q}VU)^)rzlFq6bqA2Ai01nTnM$PnCZvSRGpDX=%Pc_@D9-heIolOirXqZ(`!1EX=A&HdiE$ST=gN2Y*vY_6&+Am18O4;{asX`eHtH*LBtaH^#oO=>hPY&u8wQq5$z(V;s{hbzaL3(AspLByRNV_#;p6xm@I_d#S`9dTqQZ<))GS|-CtTcKd?iqP&b&<HHl&;!5Y9S>2Dj-yuATQ%kom+=4Kegi*#u@RLaH<LPp!d?1gvM@R(@nkc$*zi-dt&--&}ITI5TY^-=%2PlKF7<0@IB%zS6U|F<~Qq>7K?Fp%yph*FX((sv$d>RLk~19-D*f+154>Owh@)8Gtj<ORs%k9nA2ci~l9<rG;W14O`zBAZ<JwATUSW+ngD@2gQ>)C##7lXs}M#n*=!!wBw4Yp&?>S3KN|JrCgt5pnQ3g!kL}7#qs)QnPwGa2|cUBRc^7u#|C;5MbcPtk0z7!?_J5iz)cCzO}nt$O%8F*h5G?#j%LJbg<LEchVpZn;>XYpuvi{29SV1F_*VEfMpp5ElLK0(lO~J%-MR(u)xYIezJ>0&y2h?DI;e*k}$!U3fE5=8mm(Ctd!9S<aRe~$+WC^$CsPtGxn@A`R=sraG4<ThG<fL6!ToX5_Vd<gMdUW3k!vZImL(<e7R(VVd_4JrRi7u61sA?Bl4HkSX20ocSD0={Ll5oam`;D)dt?tSqfsoHjJip0fM__xy?j=luw>;H**20hjXfczUh<R?>vBrtET|z2|Hj|sdz;;31kN;FcwsO0t1;`7+5C*L1C1B?sqc@Aa2Kqh}b33-Z+ED;<RDb_zA9;aY8UUsGQ0>9b(As|JG^SV%(kIv2Ta*GX#27K38~VPat-<^mH8!n~I<<SLh?Fh<pijIj0pUV0m%+F7%J>Kb^NVg7!2wOd^U^8B4Z!Vm%j!Z{vnmqrLtHVz4J1@rgn+k2|J17%pDox(12u9gc_B+~@^r(r9_>qv;cxwBnQv$u}#BRNA?*i13|hO28M93dCw0UsYTuv{_cZ>9hi;b$){;N%OF`(=y0yM_5F!?K$mJaNoqtqg}lAz|wSZd|Rht6@av0&AxyjEEB{>$9h9OJTSg3=)P@RQ&&BGQG{<wO9c9UMi!LwDFH(Yfu0k4>aM!*y~8$Dc~R)=Jt~wMTUtex9uNm96QXYr{U-@k;ITxq1XgfRAl2B4s~tYUU*u(5)7=wxuqDJH<M+u@fJFJkn)4KlrKgQ&5#`NQn@6PB`~zX=LjFJ1X_}TvBp*cPtR<!{!;%K(K4L%DA~Wmdh2&_I+)$snhb&%hjZ+nO8$oFY(&=LZ(N_aja@><HKK6<p#MSdP^-}nvB4+<=J00Zmbxta|bui}u5PdP&y5Xp18A>Wvst~aU%rBEF;TddI64k0KjR*#)Jpa+Vp_y3&gsa4H5S)M@uH`@S?^?k0aBkTij=^5P!m=ydwo5n3vdk9xF2!r~I}UYjh0;sPt=KuXVhSMK-QLY;;e=@=tT18hLk4)A+LP9*HB31QKzDE_UQXRN*EVLIV?IFIlD<uPnP9+YN@e49NFLe}xp=UJvA9$p#mR)z3hX3RPM|(xTEA{8LF;QnUxymUy(W6vH0;e5W_2r?`Q;ve-cex2LgPP5s3qRGgp0e?Kyh#G#*UMpl6j$E5}9*g3cUyWNNYY&qi!3YL6e$>=%@Fk07Fomu<gtA^WHGh9fq>IKE{MEKJ@J+soDl4GLSQz<W$}&=R-2cytzbJv=a!DaU8axD1^+H#5KmCJ6>IXfU_M@fkP^Z2vANUR<O|JraXm#v;IrhTwsJ+ZQgD3bv`R|xmltHVwG<B5|c3oS1PTPXeg9S4V^0zM*B<t8IC+EG?u}}O@sq?J#xe5rZSys8p4Fb7}H*n5(kDqI{?n;QP+34FK5PH3K|^h5!r5KuG0c``Ip3PR_lH;e$^apFoZJ4$BkYErC9eMJ=iSV8Y40}kGsf#N-~LPS1Upw0u^@qE7c{S8+TNKPUuJEm&ow9n1c4_<S?MrnrTlzf)5h*=cKB?H*bJXB-_c!!oi|d3r6R4C`n&A5(6mjWvKE<zVE?!f!eXdO2CEUmjQfiS)CofVwMak*mQ~=Z%yc%vXMNJGQK!69D{JnYD1ni#<Z}-zK~1+H42s{;8jgWrOsE0n!4+ojm+84xT9pF7(9GJiTI7EJhg$7`?vjb+Yncw>+;sjrE-8euYz8?mWa+9orP6J`mY2DKtvtiow2+%rS8iKG>X`{<tMF0FT+eNA~5s_?^$6)4H&~7fbSK?4G~90gOQrZJ1tf4lwK%M**N=r*-fA%3Qctuy|_j0YJl$Y`EF!N58~yX+Fc5gnZA>;jNYX;Q6rBOZ)7YZ|LTfs?H_t$Mv{AxCuP-O4!wHquR%1M;o9wGgL64T=U^k)L_vKMa`43ln>mA9`yKg{<XJf>u8ahf1*D8e|4xf|1D~&fuS7!mX9x*?*u8O-P;#JR)uDqGe?^|~2)|c;hx7oX^?zJ~BQ1j{qBh%=+ss$%$LC(9FlClhB8Pr{or@)R9EGQCh;p#qg<3{TJ?Guda8--9RIHI-OQh3iO)cq-Fg8|eZ~b5V4IaF4>=*w=D2CIJ$Ga$=W?l&pa-1^x>?{bT6iV5k-u^VvIuo0P><yd7Fha^q+0323X(i~zbBF$*kh6ht=9&0|cu`q;fZWG*pFchTg8HYn{K*BFM~zq;>7e^1#Dusw%0?{gpD?eP-4dVMX!Sy_-euDC!C+tA^x9HHYC{ef1NeF^-|yL4p^5-8sA;YPhP;XnfMQ0sA-WMuI_>^;XWW+ps!kVvdArM7x%9(3q%hK3#!N%i64Y#-50+4vw&AuFNz`Xo%*Ul`z)N_fVc?t~(MHSdT<jCIw73urH^vXpbP}#)tb1C{@7nYh=MG14HjW7vB4(Mnq5*cO-?_}|aaMqGx%_0%S~I@T)X0}bML}4xj(Eq4oBa~y)RAl*#i(7ye|ov?aiUa8EpMKbFaVZ#{<|J)u=lnZe~DuR(>I6y0}cit^(_*TdJcFXv@99QqLPSRnai5y|Dt=4HE4QFm!$GyO^RMxk<;v-62aZwx>Ih#LY`|XhO{ebXc5L)e4NXX=SV3m0?ug!^2E<?1+6-2{tuFw0pkIxWU3o+I<M1ZzO#<S%~dRVMju1fkIb-oh?*MbDuYHN8nRZe(`<VxyQ;||w(r%pXlplFV*;VoqZkkPyzRl^5i%wbBK-cAxP5w|Pzm5++Wz@LaH87tu?<SfF<9P)0srA7O!@+MAEPB2%f%EUNJU2vX@bIcFREN+<5lv)V6J1D9QeaU7~dMPm2?4e1{tmk5Es`D$AYos7t&9)Lks%MrTMgcIS^}e5ptkm3>5H1-(th0+~fw%(8hYL>5%Dgz_>iNqcvS5>YI_O*QnZx?93@#^=A!aKeYUm9PC6So)*IL?oJD%gm>hb-W=Hub=LTMTmQQ17@|N6IAo*{P>~Z;n5geK;M~j2X6dgu@|V}iRhCNv1_F(bOw;XQeAYW8F0tC0WpbDRTt&bRhZfAMBuB~uQ4B0f=gRDz{NQlx<U|Z9UWbfnY*fC9Ygj!=HbKn`VkIHm1-MGKHDtMZ%K3y<2k@VhK_Ls@3sUYhcbEhvI^g0=oHe;TTg;FEHMFE{7}{N<y<reb0~f*q!)JoRy7FYv=Y12CqQK#5j`DC{Pk|vo7N}5^#j|Sztp@Es?S;+|BfxL@j?8}uqFR^Yx9~<=)550%$s~l6>sz|^gjW^wTap0zMHB5PT{tpnD#^9kkIw&D)=D6#_TY$Y$)G60kI7W1L4hy1GFp>FD-^%y91Eo;LIkf8HS`j7HzvBO^WmS^QA+Srnx!LL7jQuU4Y4vDA%Gk)2lEWpokluOHo}VnpG6})j{`;9Sfgn;y$IP!<Tjtea>k(T#M`CB(qd<s4J7xYK}800U?n-}g=|q579<f+;<xm*tq0b%OSdEj8zS(HEJ6RMKo;%SoJ&!e6e1m+)(_Po>|lX6ZuN^K9DW>?xHvadr?zVDONv+YR8q`wk&toF%Z4B#Fz}31<e|5B-t(fDkD@q4QI5CMsA?br-F1_J<bE*@YPs!=Q;ea5cB~68u<<5GnB8eZM%UfWXK9Zh%hKw}H4a~0mxfU3j<Ine?*|7BV-3=<Q-vHk)piO|jt8^`01LD17OD>_mzk()CIkf4VG{LxE8$U|#jAf_7RF5g`ukAT)M=cK69tIz$0iVEsL0Oi%^t0v1Zs|bB&a0RX@Zk9ZYx7wPxj{~YssZ{cbvLuCNgv^^&d*bdqOZGiDi0289@;TXQ+HOU{s}iAvLX+#BIasE(lfAfD!%n6PDFO1|=z3qSB}WZ#1u>#+Gr^8dbclpM$!n%C`ge&yBf#ovV04)|{eC<G*CyW(FouDjiW;tYQ;p4c)K9{jCzTec=HcJMp+fXmUh$(ZO)5^SDywa{QMRdtJEMmm|%F8i9`PUPjz1rNQ+EV5KA&_O)D6oTG)MUz>2<y|Z!}KqMIrJfBHtlSahw!fxZfI^m7P@x`DjRTh~xrf)1b3GW5Syl_(N9wU_}9D&W&gv(TJdxRkuR4vR-k=3w5oT6JlLY)PM6YYZXCan$@MgPf2bvLsNr^{*uQ^Rd`==_pQ4I|X`+ARjW?|7`GfTyBw=<FCpLr6LOx@_Dg8Vo5G1uX4lh|kd}<F}zX!Tkk>&#-Bs9fQ`zl-|_c<|UgAkx{n+5_MHS!jem5jn5ULOFK4cT)TkP#YG*)f?y8sGFWcp+VhSZ0JFqV0vOmK-=IMZ5EDPVa7i-5h|u_+Vo<4rbF;Y9ox+MknC~bh9kwq^k6~s37%7{IFCb&1m7^p%+DnZHOV5|Nw4AO6aUbP5t=l9g8njZg;wUTy69al&`Si@YjaeC^JTR&kvi_{Bsa3cz*v2Aqka&>)adS_AMhNTg>y!jw#cur?ZkP3r=9<`}TCmNx;v}$2{&K>T-5ddL7sohIz$Q&{#la8B0}4u=M-W$OmVH@l0!z*jzlCfw78-FwF|ICeOsF?(>CfZ&N<_qKV%o4F&0iDl{1qXez(qI*0wc`PVbKkS%)^tFfVKktW1!bx%X;5r$jS!LxOyIebLIjdwJlXZ3eSn|X3=b8vT9LWl!s3gZbBshOCj~GgL>AWc=hZ`2@V)kh6z^(HSX9Es9E@6)_B?6izNXGTJuQ$V{;wnkSqUqR|Z}QDc?A>Hp@hLx_Aeqf%zAeec&xF95%Pk?R%3(D(~Dz^q3)}fON|-#yS@6zS7w+*cR0=J~=9ko@Fa4OeX6zEzgBh+^RJrP|#Nmu8T`elQQ;{mdy);R+A6XJvFO1{spGbPiXZtV3}I52q2$TwgNZqOD<#vLj;x2+OUzwrsv+ki<rrZDq0~j2c(DF#Lx^GoHrN*I8*OPWHuQj)T-8ct;$VOjtx-ZQ3}RiKp#QrSpxP><y@CWyo8S*r{lmDuwy|`CWt;9Up;~vQfV>vu)wCXuAzF7g!A)sr8zkew1OFY5CQPS1u%sI+-)>#lrVLUlSgo+zyU-FA*01$@Sl9B`LbQffw}WL+BrqTH|cuSN+uVSK9yj(_GXl>A2aIou`||q3FZ=CQS$e+-^*suv%fp69E?koQT~PSE8?78Hs_-yB%ctDCqDq*Iyx(fqNvzuc>BEu`xzxTWQA&UONFSKYERWVA~{XuIL{(jOk|E!jF34VTI2=4H<07!K@(i41NK_EypQ}~GwW#V=8&UehB6)(QNs=Ljt{TZo7|;9i^u>3i88Q67f5z4#;oxHMe=2{qrl(aRed#|d#`NY55+CLNc5-eYtzO=WFJ5LwW6~dChzaHv3t^^QH9UKc@3<4nVg9-fPn=^XM848KCy!YObvvCJJk+KqbOg*G7Mh>kKAG$7y&&}Ap)MDg;fMr!C8gZ5pWK0Auk!yvMJE7KkFYI5wttMU;j{93Uc32q8<Uw7EeSK<JL|{x>}MsuUIHGGht8qGWB_?{tcBP-u4W_YjVF|x8PIkPc7q7snylSI9tZ*FiZAOC4>ndK6S1}`cVxnpQ=*#_WF>*nIjFnsmnJGP^P)Cu#G|Cp7(uWJ4i7Cp8>P&&`i-Z;j;mcZ`==EcFrR7K+pc1jHOUc^^rKvcj55tLuI6x<HPFyXMFq^DOLc<BIG!jF%$O@FrrpsUt}FG|5?~lcg)&QAeh-Ja#4D#uxHE%xVWSRc$&s6<`<538K#;o8s=*1$A^5w1iP%cyy5BVdoRXlo_@NcPW)VnEb55HvV@;y8GBMF%W{8;l4@7!sCllTV(Z=2Zh$YWSVPyJE`$27YgM28SyLl67+hc3sB5u<PacJFIdNx)0qeoXIPGF!(EsstDxujhz0u;6NI@V`49Lm{m)6|afyBdPvhpx(5&|9zxw~l;nD7i$KQWGx{XPv?>3X>k!f04xHryidc;jl6WBkzRkjV$7F=}vd)Fd}ceF(=CXbAeXe-TYL1q-;ExZusi#}YSPoWxLGxK~mSd;*lwlby9VdJ^H$<*T%P?-(dRfcbc75W_-)OW7AZ3Iw-Ld=4hk-NOg!6rMvKaAJN+^8|tG)#pA)CWOcon_AVZj5B?=b&X#36BqNo6A1*)(R;1>MF$7mbgbVGkbBnBC59a`Pm~M8({;RLX2KNE&A2Lf!zTyF`K)DwsX1&dq9Nj+CSm$wBk8~@HZzn?g#@PFC->u$zz}eEWVjU#EIMBGL$hL%Ba<FaDjp;{ADi~akI1cr<M@7tj6qYO!ont_01riHNa!*CB#YhpA33W8WDvLi5QLU?`(pdDg9;1)D#ipWP*AqZz=VUxKMDDPFb~`;?YyR9DzD1SNyR$9^Rnw%aqjDMWGy2or+|?``#DN8U%(=4&xW52&i-G%dpj`%RpLQ`{BDQ@5dsw~=X%^|mDSb94$on)s9C#{mrSxSDf>wdw4-p>23lJ$n_?ghCDqtvb^2GD-iyo+V4Nams2G)jDipxub(>2<5w%_wJM#w6UviqMUJf2HfVmTP)ARZ(Iyd@L+bzD^@}h+&^gRbL8eygItXS6P35tdS@Kx~`&sg3P!brxB3hd`4P@k@5&#i?us0_F+K4_gmwkJpWcX$@Xf038)IZ{C`mFJPj5m`zowe+Ug64{{3b0V{8O#hrglgLae&enlf8*;F_rwPhd8I&DP&~HPsB07vT5=cp;JDwA&n#6h^(RKbPp1sJ$DUQuNUB`R`#nLzm1J4PE;QBM_6p-23DA6aK4MYTru|=1G$Z#ROY3#JztR+WkGnL3fS2|yY6^NbY*n#$%4QCT)z$8U9Z*();PC(jTy+H&s;80Dv<FVS=_{Oe}I#P8XYMvq#aYad)XUji}h%72pvW7;VA2Z_V=oUpLC=qZ0o*#~QURCc`pXi*FSl(2dSd*T(Pos>I@7c01b=H!SgER|_oL9e|w6$VZpwz4x*DemGrqt$3sioK(#=*a0TA8@m7^-)??VF&ou3WU3L+qyzDIBSs#IOLlVG#;+^u;I?tsv+sGrlQ}@klIFTK>*sewB>d4}ad+cWh*#lQzxfipC?(kpg=QgM1GYzMW01>6z}#(lTO=6J|Q7h=sDgBV|s5tj}q|GBym#&kgjAu7Z#?)!xejS=nG`tR`XTXDkoOy!_t8JE|8m$|a?f{lN&ApnVPMizGT+IL0aR$_25{RY-kyg`XkpONyr;M&O#F<9ADwz{Jbm(oolOexUL^|EaL&xOI8J%P#?ebJ?@G8TLP!gG&f+XC?58%$2kv%#wfPF6Zx$SdiDC9>yg^nOB4=6}zmtR?3RLF~FVfzf@PyXPwCjh{`#)3Cu%UYP_3D^JD-TFVCSbN3@eq6Izg;ufEaH2tmF)6khBHaL9N?mw!Hg%X;;ke1PRW@PRGmDqR(L0!aH@FTx}Z>Hj=6hZ2|F!x&U{s&pE-@tZUHlWA}*{IZCKVmBu*ADv&(VQbL7Fcyaq&B3v87=pOsn2{aSduM_V@RL@#g8|*?RrnMUR+dK<2z1=mBdMUs-;xyL$T@-`PG|hcN;>oO49<l;WS@782<A|P9mM;ORiBhjWlEZhed;ijbzv$#0GmqK+*^sZJdrA!y`xp#Y}t98?%y6Z87qdM-HV1Q3P*c;<=I?r?4cfTqC=OsMo1_-X|%;7FYD3ypiUTLV%Jpdk4DAWfNye^As5yQ9z4bP1Q*^O1M7&g+LW}B7$HyhWA3DU5Y%b^kVM52M2oSE;Vqu=jy*&BOcjMt<*syJn>A0<ru6y})qz5xYX|6$V_<b>n=%#Bdu~D+2&ZmA#1|HUfm*!6UM4{g^&cimbz~P1gP+WxP(oUmm4CgFR_Ge5#_>;+-lxg&CBW!|or$lyQT40p1vcWpHQ{aW7B&-#&4dKRqAT2|WGb*4P+^w_P$-Rc8jiK~gHtz?tusQHGMmDi3c%)GgJ~5MmaZD(l(%s{J8NzRZrSNho!R&#G?zGOKk!G92W#%Gp|B|uRuu@V5CAs+Ohfjyue~yJXGj=5`4IdH5wo^K@OFj2RtFd1iv8NfAgFuzM3=21<xw~g;hPDJ34dM8ZFQoL7z?R$pi9%e6aXG;Ah{|M_sJp&2D({wXbk1Qj$lqjrk0JexWFg*C|v+a*AdA$JDhh?w|hAx^Gu51wdrCi7Z@xt)s)2be>xdloS6*HFnVBXVRloeo#;=#p)!AHrE3C+U@DK+lI=SJ1i;B%YCG@S7IKBYy#(L2O>-rryepNUMX88l_ZT6ogbk5~YQmXyKfW3vFHIKAoM@{iWI^h&j(7vSEkFkf;}n;=F{pp_5hQEDrLLl1^9py2%_r$@O&MLZOpliqT=KP{>c3{eYSx!t4{*aTu5{l<BgrHFnT()43REHn?2j3B*Xo+K@te2Y%&eR%wSw~vdE0<#GyD23u8MTSgs#C&)1xD|X(ca<W~GvtTbt`cV?o0V;Z>r-oa_sXk~!+v_Q&`>z*}{%jv<SW@i$=>>&dG1Cn?z0B&CFe6}=P*A$`9I<9BL%Y0i1_yk>n1Li@q^CvcIv;4Mt1w;gON-zu_biw!9r2u|r)nN$12J_X&DV6k<;h910<ni(5;io+{#YI0@8=>u{L?`in#SFb<@;tQ_)1-^JdHr6XGC<gq>)^pgx7-;0_70RXK)EOp>lvGFVJOLGyL9eUIzS5}YpwMbW%c`W>>BbNle4f-p#B~7=;<#)t?3^XZx|<wqYu%e+$V5@dTWh6d#S+lT_jrLt0YUxdp-NJw+M<!w&Myo<5}HMR9Wm)N*~<5%d+gORY)OKoMU{!NkrTeV7sJ7(g_u}pzRB!eP}`gc6$LxuJHZpsjwSy4VT-jA_cg!O(ien=R7ERGlN>;c2$OcJyB%2aJ|>u)Hmpp9N9e4Ko*zUW3@AD8o#H%Fn2CoTv)N3kVLp3_c;jimN2HtJZ-yTBftOX&>`HpXA;2zio#}2-qGg1c7Eqx-6a^bHyZcJhTvWy>rREZ{1Lgs9$RH>9>mGVi%<)Q^r`c%^3*A2l;S%*>FiT=6p!HgPrMe?W*bIO*^gyM8a|M&gB#(apT~~dnLP-(=qE$@|SdyoyKax3Sca^m!1Xyq7bwFcEIo&^?J_#f&kBmIw5}%93)u;@RoD`d;HK(_>Lwm!a>`J|DeRXn{?2JNa&<iZZAsCYbw6f+?L?i-NXGmKxAOa>z=mV{w=DmXXn6Dp?DsL1gc8q5nPfN3J!xUEp2DcNzI!mnupKh`|7^BP>tguEj=$cKEi71zehp5i=)uz^bHL2$eL6YPch72bNy_tG)@i6#GDh=uBkCzJCG~lnLGmfPP1@P2=;2b&bZdbe|-)<>7!XS=^;!(!AR0w#-AK}gxW3+c`&P9M@93X9DRO`6R`&(11P??sTDM+a<0jD#Rb&}_^6o>e@STebnf378AMyddcBJhA%L3dm3e0}oUFU@u)DPO89W(k(xi0|#}JY==nB*qhhg59dVNhf@6FC$qPk|BimEA)KuR>ZJgENogobP{RXjuGt%z9~~m2f{dS@qCdgZtTJ1zOw8;oo?DsHjs)teT=l_P;I{P8nX$Fkw>(NMpQm(v3RL+Wl^{&amBAIqWXwB1lk8Jf=8jaH-TkIs4<YXq#sOs@Pq&JT2Wa(U3!(xMY#u)ExM!6nj!<|r4y?$R{&HX@28#9^`FKi1kfIxf9qtO_dDfDlOWz^n^1B=N6Xbfljc3)K4P+$-eM?8v}n87{lm9s@s5c!cJ-q#UQ|(FLoH*z&4n>Wl(gSYzn2SGrPA5FJVJ@EC2Zh<o;7aMpkStrqD?r-P*_Yd*A^-#+-h*0G*sP|+cUMAr)*6MY7!RfGnJ*h4_$~lS7oFg7W({<u=E;Kgo%SY!y_w>aPn--FdiLeu6prs>bYAC?y)&c$U(96@$Ht#*ipUAYPnu7qdIJ)lZy(z$szCwo^ogkWI<pBVH#ho1Zj9oHU=U)h`i#PFQMvrl~=u2vV<^R&Ij2VgU(|>lhFWMBP%Z0Ci}=yp4}#I@N}Mt8Q7riS#B2q_u8YG4-(gY9Q?IYGzF#ZJ0$^|t{2LF?D6dY5PmCNBg<M<KiJjcvOmTFy^XlZ3h!bWwDbnF|0qxZC{%^XM|i(et`)^BkOjV3PNqC?sy0`Rh;98|LH)Og@q5D>edTT0uw1bzG~HfZN!dMNAz+vqKKr+`>i<1WVy)z#u9ir-WuOQH5xi0@!rF2HUzKsVju;K6QmOnzrCz3NXvhBnF6pzAyn<QyQE?2+P-G{L$$`?O5d{IH(jwEUjhq38@ZLayZb@z(T89d{VM4lLb`$w1q{ngk;JKgy5wQZ_euPXYx2=$kOhJ(5B@F;qV-NHC2W`Yp%rFqa1lY6DdJvU1ZJP8Rv|h710BmHCq2H*WEOf(rP@dOE-CZyG9u#_`Vpi!gvXzo5?&EeW6NUUkic9M1cPKPVU9<i>|8<L5+Pcs4FHQedDB+wUCoqF{u<k*UUHgUqzK){cO|OKvcgA;mRoh_uh$jvdBl~ZL)YH+XeYXdBNA?5~zI?7RGqITcg{LZ_i&BC8xgH)HJ_X?z-yz1#ml9(z7r0c9KzduLwnrg4z3Z(uq%1YUU~dO00!?duA#I)e!@WC2!BCHCjwUs&yh9;&bpqEm`f#sMV&|YaQ7@c<^tm3`uv%pB0iO6;eVsd7^aL9#<|oc<9z#v@gNG(u@s3l*>erd);8Er41h!QxCzfm_l>q3srw3T!|8|8D_pIki`N9<$7<`&TBC?10<j^xXO$Cs>zNx+20iAx+I;IhQK2buvm?NQ;-wGnZ^rejprSKEYF=lOEbnEFff03KQ$V@&_vOL2GBf$9N`C53d-|(w6(5kka>I<*G_iocUzG9=|)1T!jLM?pXP*bXhHDQZiOta>RqU0hLauQ?mCLyX88~yWX>=l->+V70#g=-b=hP`_N@u5_hk!ji(Or2wV9ds&NL@fj8a&8~xW_JSI-yBt~?@#tUc|lE1{f1PKgnK0*D{IC{_Cl-Hel94iWA@$fO?h98Gdi}z=TKqlrjgi(?H8DcqLXq(4paoZ%~~!Y#hz}P?CZcHB4Ks0XvS~^DQx6vX4squ0Wb7jM}<Gt*#-KJ)21B&x3pcSBc?Plt&mCo@7=VsQr~cvH*guX=JPLl`8JKy8Bg4|sR@By5>vD4so#qpi0}cOmB3i<tbwLTw{%PF<E133A5|QS<@><(LEzeDwE-Iv(3hFVX6lEp1m6QU`;rubn4X9u;BfyMcTNV<qNGg2y0^lcC-Xb%c=On?;TG@@1_!&knB;Ume;MEkdIaxZjsIq*=964tX9m#tDnP(8KRG{KyCR+=(^Jea1$n@j;cI@#)zN^x<#BnBV>&atNT_-$8~g6Ej#FgLKs`Lb)VS%#c;F&Sb*o?}BSHos2);M6E9;I@qsHep?xvE5KuA=s)r_Fr8T~X>la%OfXrmhITRT(aW}r#}P|ox^NuAqg2w`PgypY))UZVU*YrM~N=$UpRvfo&=qeV>i5@H0QcWR@(;yf7d_YnHnrP(vJQ8|P2M!{kO2Z|fc&$Y#s0H*0h`y}5=9Ol*U;79Fz7`;W9!6>mR?W~@dnDWbNfo?CowB*TRlAIt%X(aXy4uB<S0Q$6H>xk&1%xQ&%LJhI{SdIg9?<pOo>ycQIQexBkUkQ}(ef;7994_w_+w%(Dp){!jED>`6;5F@P47lD3Tvo;kRQ~|`RMZa$0RjQ*0CUa<F#?bGC3SGHR4TaQ6XO-9Dvk3}r!%_O1@dD@<t4aIe@;-bW6PEC%8BO#JMn@C)4Ih}xnRLhTj{&k2uf1v_FYzRh*S*bG5tuV^a$vjm079N1z7rm1@vRbg})c<(_74(@@d3#E?7|Kg+88kKCoXS930%ZV8McpSZGDQ`<3y^3Kc3uREUVN!pjE~5Gv)oQ=Bfi#`;l$EA2ZtKob)a5lmD}9%r>&jFt8}_3GB$Ei!)ecmYBL4<sl+s;oc(aXA5<cnKWG2q+*mI-r0|8W9&zL=Zs*M1u(lBzO?P0tq5;uwY^W2_jhVKmsH>sF)A{1{)-h8ww(DP~%gbOwdO=^pXt85T&0@7pj9}qw~=(f%?6%{<!Sf5bv9nN(B??4bX-Ih(gbt#vl!i*cux7HTCzZ%4JW6rNfdhNTx3a79P}S2m-5ST}7M@1+$<qvLLYlYBZ=(N$@c}(X9_4J|d`qXs{tmJUB!MBk|BFkN`b^Y-|=}fF_EJ2p}IFFxHV6p(!zRjLrldAV&whk^x6W1Qjtu#smZ^FPR0E3VVri7><5pRDikS5Qs$_33pCFr-MsyD^#%Y5-D}3)nbYDLN8RxDu3Sl9;F2M-|39j&Zp5Mn3K->Zr>MJTP0<guv5QW8s(jmR&b@#Dc{P71@hf}(x(e5RHy-&UU;+r8)b=Nn578HFjp5obbPrWEt?T3v#zjq;Q8b5@O!${>GXY?_+@o${a;QjFZRp9I64m-z0sckL?b&6$+F{cG^d$c#7vZd8aaP7C>IzBPeJuY==-C6LsvF=vw>X4M8A=q7{n-48J2@bOUh(<vUEkgJ^i6epRm2-hT2kgg(yUC#|S|Ys6*Cf?7Ba9j&*e%)5C}E`$x-Yzek4|nMo%-3zMn2)J?y+8F^$XMrWl`iSH%vJ5FYSD-fi`=w(EeN(I80Y?SY2jC#~0JtGoSDv}~|{MZ0F1?vclR6sHdSQVU1ZAffvY-G-c2K;<<SCU#QZ_~jbDj|h0V*0{=DBHB4U0cGgR2=&V*}fhjDP|4j;zF-fDwPU*R;Z06%7y$&B&An@8X9wokXfkq@Hw7^1&#<o1P9*ix{rNS-4pQAE)ry9C{CUt4XTcm9+<%*8c6k#;j$saWr8dr9eVDj@&?M^<zZPqJ`jNG>dV8UJuGNZnL>lknBgYOkQir#ZpIlWx``1K|1$O+Z+FDiHAL;bgc62Do{k_>Lg<5fC><1ufIOy$T!~Z6vAZvfL-AnQbYzHhdw<W4x``NQZl2@_J#juZ9JGCpXXKMeKWvZHD04Cai^Hf?_xjmw&;UbX7$6!CM`SXQI1aNc?0sY+$`3~p<0GL$C?bYMAr68WXQVLz0WvZpQ<EkL+gh5OPO}<S=qoqPtnNjCY%*ZXmF365_Er!^rwq_KMi+XqB18$Je<h)q7DkV0;VR+{f6)<><B)=hr7UQ!weD@G>TC~RXF4VSBg0nx_E;vs9mz6FMgTg^bj^GX|E-J#h~4qvia~F@73D9s=0Fj-I9v<J09XU+txe^YL+FO>Nsr$tXvk(_ET1;GreHtv<#@*mQy^*5!_w9!P^_)U@kxtdOcw}>`EZdZKsmydZdf5yqT?YqDVdz;Agawza6PO`jF)i24;mj9J!4L!QaKhod0VG8#mr1P(^0{ILK=C!RfG;yF-uab*zcYaO+ZYzxBj<NioX_oWeT>NQ_;~pU20he)_q~Tg~^WVQ}1_*iIixxsnUuF(E}D3C$i!)Jyg~jN;*Sq?rh8`0kB{wP0yWhHYzBgUeX#Jk4?5W@iWthCkqz>0kXIqBGU*faO7@1daxD*2aj>;B=aFu)B1Cx^bvb0<Y;pXYFA}Rb#>Dp3Bi8+cS6SoP_#}cqpi~bt2xHxSESw~nV-C0wXiPs73YdD10NMXx}^Y;t=0oz%@K4~)Hk?oUGn1Npp2XqO7D_n*@||EJ|!_%c+0V;9|@{^@6KBNlMfyo2z($R(ZTeY?ToR4F{aNg`+hu@Jr0V?LYxpjwofr841G9l$v{>z2F?T>FNU1EjBZKqR+VBNIX6Ky5uv`_O@xfYv}H6OV0R^fOH|0%Xs-&m%@z_qOyrL%phknW>dy9}vKNiOGz+2dq3kNnKM{38g-BC$c?7PvM4^;y%wVL;9ZjaQWYjB7p6n;d+--Uf3PAqU^mZfsxeH|Ju@H~!{x@X9nrobjiK%>P7XT+B8i!HUH@ldk0Ouox+N!XIQ^3d(Xx@@Pt<Zt(KT6ZEVUQ?Dn6<S)S@?iOpi_2ouF671xyGvcQ>|i#%4@K8g{DSfupA!%aNDFM_d6(<IwIt9kwBW5HEKiwGi#-e3e-X`>nRy2V~+;#4JLH{hAR(nuuxAgA{9SLfuyq+w}}StX%oNhU`wPCi6VCZK=32aZXZ1*y${ab)N*LBI{UtP{cK9M=!atrl%GnpBxQSSlCwLT)USNO`cuhoAP&?;E2Z`B)GQc2eqZEjPB`h1j48<?aa>Vy(8aD<LPCJI{|6Z4V~oE8wWOaS2JzPGPsOAyC!_mS4tW@g#c9pT4H$2@NRmfd>xfZLlpSjeL!wpeNF(cEk!MA$TMQWkiZ=jU$qm7H1R|}#*}(Nq!gC}z{Qg1E=FN%IpS;V2i?P!sT|yd#MKU`cu@dGQ4LW7=*t}a<In3-HWsh~B{GjImYYZQxLpNk0S(7*uU%BP7JU4*efq!r5J0T#TA&8Lwl~z#{=_mu7=*j=*yO7Rkxu7Ew8*7$p6tE67Jb?86V*LUHuII?ZHCL&)xSd_?r3!I&i7t#;$1){`&`}}e-Ba(3SBU}0ctFJ9%L3<3zIfCXETSiO<_bcBRnCh2A-(0hni??Awmx8}7aE^{h3{sNG>HWkHNSiTaxa#K{|F|+>5sHp3?m=5{%BSJ-apk@4`hQJBG&_eSuFy)BTQp02h`U1&_O0pDL&ezOf-_n0MW$Q!myy&z4ZYiB&J7J#CDV3X^?Y=F9Pwk?aYQbj*zaSi-zn51S(N~HE!VUZ_$Gi>a)T&J!%8*nqeWA1^c57T;4GNq%1DlcfJ*(4XX_Fb8_BRn^C`{T?KMysc@Xb;kKFL!M^5Z$&gMldPmoQO#Ug>5%mPGo(O~=^^1QUu@n&tO)j=o!x+W;i+03k&|THBZfd1HRu9P274DlZTAAEo5AFc_YAFHr#xUm>L(!EH3JKRc61r+W$wgWcaTc?K3c$PS=Fv$aI9>T&X=gN%5t<`HH*aZ<>gwo1s@lyB!JKFQK829|w_LvR#YM-Y<B%L+lE7T7Qgu9wE>`3-m-S_BX)cfC&v~gjgFYpxY}!@)qPa<0?OUpZTy8EJNyQwF&N1UiQy*$y7#({5*>b$*sGuu426r62-KmadhbBKB3wF4?p1ZEXx}ILT94C)OLJm&@_FVfh;BY6{B8fyWuYynK>(*s#(BrgRVd37ujzTuuY2&dMuvKHfIF7*i#uNj#e1|v{6Td3S1;%=f(f>5<I-S}wVr!*vH=rfNaJ%3-iB7JMq$@)uj(}hqWI7eHpv`CFyI4r^_muKwD~5*-pb)i<aAT^EFj7dK;^YF60cj*RcLU;ty=nIeEQnnU<X6Vg2;~|l6FEzRt{DZ9c~A>Hj;2xytpzK#nHIea#<Bn+09dQ|L523bs(>iLVHxHnJVu+%=K+3b*mPt`%A9Q<XQA<V+3az(4v{I%a0kYFd}Plk$!g-sWGOGAsz)z_2_h>w5gr255|%Ik5ir1-mr*30y69uNG=$|cI03l}Q_2-ngmDx-lMnr>^5i!=N$XbhNxA6mJ)R>|7K#KBI|OgD_$C@hq|joE=IALbrH;yL^AVddJMZxq`;Rk589$@a5z!8O0Z5H=Td)BNVdkj?Olk$TDN5n?D%Pb}P30w&)|5SEvBK1&ba16Kq&}2%hvf^naw7UrR}&8bKe%;zxmY_R>G0cKx)xV1=e$&&hz7r`XZFqcv8&PogW9Dbj4!`NaxT4gE4~cow-DY;uJ5;R)hzArFOmBi;ABxAgfj=n3ZOyrJ|8f8i~K3o7!iIw^b>?qOZY?oIkL%U*&NyLb;+~Xw>y^UzLUl$ZkH0KV$<!-AsF<Fv+ep;muO;jYRqi&V0zsE1YqqYejX7}C`o}6*Or4#l0Jx?`QSXBg|F$tL)gB0DDmN8PxjkQKktg?F<YWB3=m6?SQkH0f{Ww&<h|e{9DN8R^Rd1Z3v_Hj)B|>293Gt9W|2{eFL~z4jyE^X6~*by>w4vq?Ey_M?flVWJPl6Mj{`tBM%h{-Az<am=<;)QN--$(R$<1ai(L9&pbGO9;g|sRsz5TRb<KklvLjUR`nUsCR15=`XjT`|-Y!6h&)^mw>`Q<OYotG-F6kte@MS}?C)4`7v^}TUjK(@;uLs9XS3J`k<Dy6EulOyJ64dmP85?F36`od@_RUW4Nskk8oOu!s^0Gk}fuBJw#41%GQpgUo7BZd`)t0Y}>K9=#cID#b<*_7Hi7p8x*UB&TK7pYxR^KoOP||q5_1FS1om|eN>_-@K(u7LvoKw&Rd(jZ?20%*qw-b2#WCRV7;;x|i0goOrF*{_gG8P4e<z+*pHtj2Fx4?uG6dFVt4~04UyVqyD72(W@Is>XPqC)0+GskFAF-Ig!UmAlL>4%RX8{KY(ctj|$SBl&rK*dmh86<LDzTAd1xubFkDQCd#vK^$DjOockU0c#esj^}63C)-mmj)FckROpoWCiF^trS!;eX`ntTRR1Dqo;K0H}+at1k=c)cX!*?0hkR>)<PpeTI+D2YrQ^m(C5|p->(moKe7%?*{E?@5+^q=T%P&HX6$7o23avqqToD8*M}I;*7yu{L#DVlTNV;8N-qy^?x+A2+gG`D58!LVVWf7!;7vQ)g-7D>uKZiNufNU6Kmt^>&rSc+qB|YK#4E!wDJrBZY4Qg}?4@kbLLHM!>c9|5F|$d|yQHk+oqSEQ5#-eXeq%-d1X2iMYFW#nYiCMhtIAA9^gQTMx&f7J0un8iylDR(8e!~+_)=o7cn{mH9mM}MrE>}ElAR{SS0X|ry8I_F#Z|IW@;R^e4XFr(zyM*=9w+}N+Q-pYS3(3wWLqhiZ1;gvAtNBp+<1XzSy?0rP8o~c$X$Kq5Cv2bihLegWpDI2KuDkCJYYsfZa<O+@nEs}76J=BGkQY#+(<2TuQh;P+q_Ke`i-IHms&Nx9qHSXFNQPfcpD5`lzYt7L{kDvAX6M1+K@tD7CwSaR3-LD<slbp;y=HEUcz7*9wmkf2j{yoB|IcKi3~g_$TlIb^23-($r>_lD)T7-5TOA4R@3|W1m@IE)&GQ{uZhNcF^%?vo`|q%qoK9{eUIdjBRazRjU6t|<uCa15$nnUTVw}w#8hh14J(1-i8E_PKx|~a{)^Q$bl-P5?D0|m|62x3ocw9KREfoRUZv`UW8_W~DWDDz3vfuWQq3#^d~S!QCti;ZTEk)dC_J-=K_J>z^gkdn)K4ZkpdaV03O{Lrt&Dbs6_F3F(AZY2;zKsWZBebbYps+66(80e5BmDJJic_w&BYMkPXPtD<&$@w1$U-<h^y}X;L?6*g)b3i9KkfW|Jt2-W~_W=JSXR`LV$30dDd0U{3?l0JOnQ5ofv_QWI}{~Q~39``s>Jzhhqx_gedScH+?CLK`Ycxq0!Dd2$~x8vAo4Zh!<t0L_*ehbE2vKQc6f!-yW0x-*>O!?h_F8f&}uO435{xlm7%=d8P(6Oe4PIzG(NOQIFWH<H2)#C;sn|`6LiN79aPgwBlHK>{L=$#z-AG&|ha1UE$EpnYOT|0xB#)4V1$w8z@W(4wStgpzRwdQe1)1PtpgozB+tlqlepms9IQaA5H811jW+sC!X`Ta7KoqVi^^KE{Rh~xV~!bVwSxkWpimjW~NUi#>bHu3}G^yRSA!sj7=cC6>Y9yMPDgLjay<SYH7KkDlf}frB!kt?Lm4~OCW5*{$IZ#;Oj6ILB<Pt9o`^06rDQbtm@i0k~$n{ZwK7NsF0sSJnjYqXQz<HFs6sVzUS`OkUgDKeZ0}$2T^ild!(&G3}rRNs}?<U#m4=mfg5TuN^`CA(Yj+J#D9k-=QK*=ogx5u<G_piE}AT>VAUf%khqGw#j?Cfj)lH`HeH$<*VPLrzt@6iFf;v-P;@?S&U5W_UaK%{bRz#ujY0az?x)%^K)pnaB+VjG!g&&-7fNx!MR`p#e3hA6(5?k2{aC^!ZA32gdZPd`DBcyIfI175=$eGZ+FNYy?OjXrWo5esnTmp0^&orLxJf6M6zG*i<u52qIn)DCoaVS0aWprDQh4p*j+ZB;POFp_s8v!>2e;ygtI#GL$s^=t^NY%Q!f&_DX+|>f*4b%#7@$MM7c_9U3P#&KIi1nbL&s%5Q66alcsf2(9@>G7CaGsZJWt50YzFd-I(WpqNrx4Yb@;ekD2$eP4;Z*uapq33V(;mh%<M-L7(a!0T3Bbyc1_sf#j(M|k-z$_J{J1dDg$Zn2>VrAlq%P+XbTV(siMWee0MD(0zc{y7G`lk>|F1e=!-o>DLCIyu1kOFfl+$MwVoBvv+A!u>_aD(!a6!99sx`_Z-$xWL1<})zKs}YAGxmhf0>_i+J>qT$jsS=iuYO>j;mj&D5vYlQK+Pxc_nLg(_KS*_((-aFkgimweXO|Zmto<j2@IRCs1jd9V}U^Ncz1$T>3GNRvG4H;yIVHah)MnDD+OkG7NAM0V1}7)-yw9rttPD<kM^fG#xQgl8WSSMpk4l6J<4p?`TSMG`|O`-;iPvdiQtWq%*Z2icbOT7-GsNQnZ@%pyHg!<>Dt%Hw#6*Fe^ZQ{b&5^gHqvHy>b5mC&3y@-t~sFtP`t}uwM7bB!1>3=1j(vq@0Qr3er}7OJfCja3A6Kpoc>=elQ5rG}8VQv)?mh>TXO@xD1-0rsPKglZKT1v3GeM-Y-2jx-oV5`H~kygO{+5(R9AFx(x{t6|91YN_zr-@^TA$)_8i_@jP4D?A22$8}BY`Lun5rX9Fh7l#KR-*ZWreIHpg(uFDFs;?jKD*CTZ3YA)uk7nN02%Aw-JUAGkEqIES{vUDj(EIqAO8$3`3jQ%z*adC>`-agR=MYVkby9O`O>cY*@s4$XcZ4Tt-ddP#YEtF$3CgrMoELF!|qL7-(`igLXgG<e`rm)Ay>8^26#7Ux`q;jqs{x&EeS~<*0|A(*NEe&L2jR6<Nhj_a@J0#EP>fiuHqS+ThBzXs@nLjwB@@GXw13GiY33{pUs*yWRo9(wnRqXOq#olXIH|W@FJ8VkNhTkeSL`*&jMfd4Gr){Ou%UO6lY(8Q!2CXzgq&jqsOVb(-XHJp_aWV%fQzsY;6%HQRSOG2YQ8898TQDEmvhgf_0*kPOfu$1)*Iz_aP!eIFuJb+TA|Rb|4_Dm#EmBCjE92o1-4~{b0@xbqEU?qR{1j{n@_@A7LB2@4on32E0eo}!rIc$zgH%%1T*obApZda!IhfbA@KZcD7D!VK)>SNH9%Z*L@e)rRZL+?m#v<)Irp<Zl0Pi$O8LVY?LhkhC9nK3;(6hbC0#{!L*Ps4ah)9{PiLmoH>IZk@sFK<#H&5yvuqyUry}SnzbkGK@5VohzQLmcJ_s-`z^1MeU89}gyU2j#Rb+Q2znG#InN)6qrc39=G?4;mcb0iDSRRTt-t$3^3q?FwJexQcfu1!-a@Um0AkB(?U_~-*b?-uNyjSxrpt~-iO_41yL8142p87%t*S4@)+Oj@Dqj7UCC1jj`^I0d2I_1=DH!E3luJ>SqZ$nW@WC<(tha>&F-ygNIr0)fhPhd6f_-(rpND_b}T$4Ju)zj}iZ+oDsq(_2fC5#1|&ZBic5MV24*R4n$m>~)5n#DuJp7-*WKgB)Ri8FEx437m02R*7FGXxt{3qK2|V?`s2O2=Fw|?Gu+D7(4&!uj@OU$o|pZMX9V8fY)vOttFXgQ>{H)lHZ;=dpH;rCC{rkH*3|;a}2sD-tG#=hYrvb5FR`sON%OJUA1Cs35aoa3@X=h?j1BRvX05GIAFcO6{T=zz9pSn!p4|0%*=?s{vta*Vu;;_lT)r-#<ZpM6JnJ_p?(G$0x6-s6$c+9%*Ki`-}ry_j}QqN6Eu-T-q=zY!FHfMyW&zF_^moud%y^W-?phWcgq)x=7?(ONh>tmK2pMd1!`!OETZE}7Q7cY*7=oNDmi%~=an}ka^JS!dMA!h>_}>yrk$P4RQ7gew_3GQQ>(!D*&8Y&<VWV9nxYO!%))VXhfZyM5TtybsVFF$JzYjgnvA7Fx91Gsq=z9cx!4`KT_Bi^f@pX1h=JRw1sZp8T0s}z<_asZdl?UzhhCAfDV`(Al>to>WZT^-Q$z+E*3_#$JczeF$3lT?_+yq@7qcSCC?&4<yx>TRuv8wYgm{sHmW&YKKU3+@fQu);LV`5%95m&IJA+Q$;?70N+F6^;NXyBdk^1;ju0L;IzrlVz2C_9`RX!pj&E@FS0WvJ31q6B~el}XTI!}h9-%5h!mtYK5-{FmM&_AxtViNbp0{Z>Zzdssm6@$doO33Lgk8(D>S0+8WoCeDhq;*PZyz3ubN&qET?k<)SO`?VKa2p|Cf9ch#!#6-2^hl#S;9UCK2XnZS8t)HoJta<+K#qRHxBx3MDoC-ar#iz}S_Xkc#J&9)Ks%N^@QFGClc%a2eH5Enr#Rs<E{2)bXSveS@@&6N6vS6|jaYi6=)lCDGbxQu!Fqb}i{s0a+^B23cfOun1mv?o$yg5%ryUCR{cf8t=wPC`V2WD^>!WJYhU=#ThS^a;vCh^&$PAR2k_Z~Fv^pRKzpA=&5;aLid?TzN)y6Tm>~ZM*>ktyWrMVfws1R<PyTr2tMd=MLxdqDEs$9J&+lU5C)MgK}!Bfd+IUwG>#845_xcbb4%QgHV;Iz3bV_rlg`A9LuTA2MhSMKXrej7*(H!#wAOa}W9ed|>!UdVO{Pm{KEZOTQ1f{jY4K@5J6QOmQH&6LFeB${KaOwW=FDZ64qEP*!~V3lL3ABqqz0SeK+geTyv_%c_BVZkWgJqH@U4`6*>HT#Wt9|wrd>6dvTE$7dc{Cx>E){XKtTDjiDoT$`G)o|uu)FmkfYq_t$P}SR;KXue!-X-iSE?X5}BH_7VuEbq;hKp455Ta$VsjBC2=yea*^?(&+dWXMO+u)tJfX9<9zHjM>oGhK(I?AaUFNkr4lIHxQI#aP+Ak&2!(Y!_$2rQtsTV&@$RREM+(TEtCD29)i^~?+^kNF(3M3HRkl1a^`?X8lr;mU0H<aEdbF(mTT+jm;EG1~el`F90^>uwP4mRT>6Mg=zw?@Z?o9orJRSLU_BqH{_GKZcgPGqlWIjS%IniCR^)R+svQYeH0tX*b!wWP~iX{LlR?TPZmTfGx<)S=~%Zvn9SaDU2#9<^-4_!G!`a@Rs;S&SL`ZC7|@d5htcFQd1F^a7_3(pcdU_>%vX@B?+e$XwaVUqL(ha$tWz4<YB2yzuOXyfvj(+oIc`V_T?hTp~y9qWe~JBvWa^*=hNy-JENSI_{ysLB0-KPi;y-@JW)!O<IUY0A6z8c{QB?6rrJh<uhpw#R~aQrEWCWZ-_z{ZcnFOO!o4akJ;l@tE~*PmWdC=sV&Cm6s?|K6<biI<{IHLm8oueREknQBtE<=vB!rpURiZ8&D1I{VeeXAfWKdNa`UsM4UZRLJ<(GJ`A)OhazzB)>kjp%@zYL35v_9N8KzKXlVT9rnpylRM{QpDWYpMP*%wW&0u&MsMIT)nkyx*ZbPMiya@<r1JEXf(RQ!k|xYIq~5rLqwze9wHwX#H5Rem`0&gai^#!F!i*O#7b%<0Xk)I0Ve9a56gp-ug@s8uUtpH!Yq!Y@mf6*_;f7sr|Zbx|RTqd!9WvZ+@QH@NM6A1-b4`56<J<)*J%qSA4PXzz@aQDLLMi6m^RXjHNkUbYXwbC<*`X);@++oSxyD83@ZumhiJ5er<h>>dO3u_!HsO+^J?x9u0&-OG=RaG7%Dm_v0Y5wl3iyBI0Z|RY8Lug|XObH@<H{o(Yx26asfXVUeT{pb#u~{No`2hJXQPJiv_rOoq(H`Hxt6Yd;Y^6UqY-9?)va1j3Xhl?B#te!`0``e?Kz@VVyMS-yF&2w}XcX192`YT85ZYYdJIC8=JyyH8St;F#L@RIsT6_#7hRI0W!QS^7B5>(h*aSIK);#S;*lSWcbMP;Z$Otd&^E`Ph~Gi7K%e-Y$msWw?0>s;>jnaA)Z)>J9l4ZyvK1CnFO<g<#$(fa-~VjMp)tCCxwPRi3;Jq^gRhH};--vu<3e|MGhSi|oQ*LH9WS7Rmoc(cG@d0IMxpgIR)764TO%Zxs7p*8Oxutp$>`)etmHh7lQ4u4%^k#sY%n)^E@<n^kjl$$mHXpakhaQv<ZAA0%v~Q{0Irf*i5=HX?edBu$qIF8JaocU?#wu`@!+w&klCmHC|TW#!aY<6=!zWPZp(!XHLbIh1n4WiBI`OH}vim0=MIE#M4UM9hf*mVT`y;8^95_NWPxL%Y~1hVW|;8pDU%l({Ks+BSWQ2N1>>4l(=!y#TlXkN~WbVV-qj9#0jJ0r0@EVc4w8!-ip9HV+Ie7)G(VTuP-9#WFGm92+AojAFFjh+@5hk`U`g#<t!ue)g-$4E@6Rt*mD4sjxhMmb#iJ%Urz5c4<21Sl+ty=0N*@0fFkoT=><p>=00!bkfjrQyXD)f<UpnmWr2Vtx>g>2IJzr3qy)JZ<QDb1yXvZ2V$x!M1g_Dp-QDvrqW<C6!Z907#J59%Yun49e5OpAOuoD5R|Hp(C3*xsviNW>i)ae8QJ|N74hZDa@x7F(*1#@rG*{0MfY^ca6jF%w;gWlesyozJW)8d!n7bV7Y>H8i)p=TVLXqUa@Ofpwa~N<B-W`q*gRD0a<Rx%BouEOVMwG3^F%IFJppRqbiwpAa8eBga5|ANCJf;Nz&s5SB@&Tv3q?JR6bKNRKvihHC+fTslFo@!jWA+_VvR^NnbLb83S>H&000=RstO5}kgUQ5!dVJnFbqz`C^8kvM4t?e@95B-)id)G)g`uL>sMp9tK;48bX*4nY9Ix1cRcRVIj*T7&!<0)v4MlkjhpvdTgBGiy(af^uDf3wuP(Q?#;m-_nd{E3b=&Iq=4w;sZO#4I9Q$?E>F49BGdpi{H~;m<Ol4$rpiW}GXCwOM{NU#~vShWU1FmYaD_3)L*+@di-42%K{oc;RxBUkV72P`K{8#L@ue(m$?s98SZROSNeb;vTdof!byV0#{T(?bcL|x2eugm(G?A+e{i@NRc8=LdghK|38>6-Iu&5griOk_+!PQnLu`F$O3FMq>cUUbgO>9`qN)9Lbmw(Iq6+0I+He&1cr#`bo|?YnJrZ~p8yQxlzY&Sk%Ij>&F2h2p%E>Y|!$p*0LBkCX@ysqGLs|IJ}1>`@0`)aFDhw;M7%|MkQ)Xew6*<!1o&%YV`NFWqmaR@_L8>qRj}?sN+%HAnKWq|9@Jt^24DY%J(aCZ>lyxD*IGhJ7<cNc=xvTC}_L6eQuadHTDuBbB;r{Fm)vh?Vq<B|7Ew{q^Q*rsKc5z&<-W<!TM3$lMXoq9TylsDVHmIBKtvI=}IdpWKQhgamtl5XutYu)A#dCA~ZIQ`WQf7FiV%VL{i5(4?Y!3DL=X!(`tQ7nnC+3ke}ajJFuEmLNW)701!5x4nrpK=LfQ5&Bju`TrR^+E@z|I||gozHPb&7Bt;@Lb{0Q`10vHy?*eZbP0HTHcjH*tmQ-x;={T)8@3Y-f?8hDv^K3M0z+sBLAOGNlN`ING9Gmrs=!(lod{vNh=T0lm4v1KRsO1N0hGy2Xwu(OR{E2oeg+7eGsD?3QKpGN2Vp5hQPXC1;NW{dk#>Pl&ACrU9fS;7I19jGd3ZCz*##AUMkG@BjY0{Q*u0Eg>~}|9xIDi;z7~^kh3`-o6fm!YFN%Yey8)S}29!frG9J0BWSAl|`M`SHWgtKD-Skb1#gZC)EuL6Q;#2%*9o~Cqi?#}VX{FN~`-PI$AnDf4(jYV$r)s+V^OR{hPu6w>a9*hIfVK^3^bC{NqEn((JbQSG6b=chWpx6aLDvT}-JD@cW_IYx5R>vPQ+iv3Xiz-0?X)lL9nX>3QU{W!?SO5#Q`$Ym4i0tY1f_V(og~4~KOX6k5J&tCxo?Y=TZ%6yVeC-hVT=2UVcLf+<b7gxkfTzF$}Mg+{~r!W$O4q3Q6oDv<FN#YgY0_m%2UcYhWZTdghY&7EIHidp4XCT!S;s}gAfHC6H+@xXq9|2IJx3N`{3@iv1bXc`|x524q@sv?OPnyYx_LxCH}oROdQZsuZ*1PT~Ar57;qF`(m1HKy&)tq)u&{Kv%!0Ji9g2&?i*(U0)sy%4+3UL#ZS)}l7*<S>s)n?>T5zktiU-5E&c=ILz}8zx^v*2R#gUsUW8M&%NR{ZT2_3e@K3{UImjoxk+;|mTr9)AKUS2|c@d{dsmVBuet6|Ur9iLgwZ74(<oRCQpy}zvC{D@Y{m16@h)sG@O$r-Y&Z;aU-J%<OzJ+rFGC4#I!+OmRfDvSoQ#9=?cJ=5_?_^uHpGG_N9ui`L;ShR(fzlgKIPV)CSg1Lr9LyG^=Tf19z>sjUOOU#q0kPz{vtFPqxf{9$CHw+xd?=@cq;o{jrDR`PSc-(O+G4l@jek9rp{<J<9QvO8h?hbem5>JDw4|?&P!dA8Qz{F~NbFfNkRB-G8R2y|Ov7d-r`*NH?+nJU?^yToKc3NlOgRe^CA7oAgbW6}U#rH!=2(q2ifS&Ozo9+b9RekvzN&(S{Df=>Bxp@jebw!%B)<V&iZY44A<oOcJO(bUT%ywLVVp&-LTi*AkwS=Avl&XgK#$!hlUbROoJ+%x2D;8L`y@o0i9)Z`TXxu_9{yJpV3L|&?O1(>CjFe*s&}Dp;hf=qfqd7_<X}o?2A|~BhwRYSy3QeYldKae!*Z>h<i#6hSCT4PV-p`9U4{8t^7a5SMbxQY7Jw8sMV}*wHJW$)AZ1V(2bM5U(e-fa7SkpIFhy5`K34!GqcoruOX>&jw52Q)?6Wyd8!>{F_&yU}4aYJ^n-=uiDTt2*$^4zd1dIbyJ?W`Q6B=a|)b#2QNFuE3t;i37lw+Es1735-1{+c+7hlbA-P?duG}mYQ5WA%CF-X+~Q<haS7{RK+9P<K_CZq=@$mylo6Rk1dAge_Tt8^Y~`7TWS`CP0Yex8gC1#v(u_&(%|RT(PSg>P;Ismp2>$Yxd5%kFMm<Ojza7#Q+)%=2Pe4rF(Zw_<BG5M9vipaJpKe@IIuicu<mJXnwO#>sf$KqAV91v^>Zx;8+F>-m2|WhO1JDc;cus+Jap1rlNj|IuGX=A#>k3pk)kE^3(Crw~rY@TVV7n>~T_+1w5}_~+`|<dp_u0{#S5*EVt#%iC4i`GtZRsN};%AIFDv^qMV?79-qkr6%y8CPzd`7S_pK!#7Fo#azn6L2=E^sJnP<0+26#M>7EXRZC*UbC{`!TEPaW;NTme)&@Qd6>6@%rR(#0MDa+JQP+K$ah2tDBw+)Np?4=&)mI5Bb5w9v35zZup;+>!_&S?~3lB!lcL<jY@h;@+oD0-0u`}CF2LJDinl&K(W5S_{%30HGPwoY<DH4R#0t?lS2e_Ns=Z2O4+IXYqm&j$JL_c@sDL5N_V@(gks#LTM6G8$z8%c}8Jq#QBM~{1`YwNqnwH5wUU*7{SCB8kz@DU&|c5Ld*OQ?*^>FpV!rWN^paAJ?)k~>uu@M1z@N1H-|=upau&}Ku5giFSCkphWF!2~s*DKW=e1b2bqU@!zL!X;wBC`I7MshP`n8^iHoERqVSG6_D>>zDlUzZW3!fZm|G`tXoLAmZTOSaOb{c+pHn>LjirA&qZ^I>2ib+>P%5Pv{}UUI*CZNs3Jnu~|s@H-fl4wj-Vag^ALhpN0L1YZKpAvNF7mo9C)aHGSCx#}jHm!Nbz>^BlXsX#z6&G2xTysWh|5sn2&iaf{~ZkTXapvoEMOmO$Nab^sfYO3pcDwdXSrl75l!uhx4MFj^$PHKKxZ)ooQ*p^N#Ra>QCLgB1(=+e0yF-SjKSY$A-HC8D)PK=J>baT|q6AQraKLtEzWF-Y{4&`(H|qZo*EvoB7H7xv5848I3Zg7zaOoB&NDl3bsv#fCY0jP+aclnNp+htSkM<h*l7iqn2KivE%nk0MeSCj@D4v`<}2GGrhKRdrZ%&SU(KoAx^CIBW|9a|bA0+tnm8Q}@_*(cTd$<OWZ8m1|t%v#UB0RjO5Dmy=ZmXrXK@z_7Vda5R(IFMZ-V8$L)U{Ik`X)Py5u7(@pfECQ`k=OdgXD^){4@e|E0#!j6`iM7L8%~&QWJrHJbmNu>CGKQ{kBxd9hq90=>ZMg$3d)PAWfW8>eIwSLdDSAtIEn<0+Hudb&IyIC-8bAsWHX1K%*$5DZd|>95=j#f%>qsUvJ!~+2fz1UNoYW}<X*ZV0XZ&pR2xpq{{NZ_eHU<g0CIr90yJDp9MP^Ti$<616IVW-|9M*G>*vPnS(E`pA<y5E##&-mgC2wGu8Z*(lA9!Dmyb=#n-6V7dMyf0UEY|vasn^t71<<FQeo@ynV9A<<*6!~hF3z(mJ*bxkaIE{qRa^NVQE@YLY3%Xt4Pl?qe5bA6*>hr})1DF_wH{Ov&h$6F#&i_>_+lRERqaxC_O8ZaQ>>8Wl3~tsOcQ33=*AJvT$;Y+A^y$RU0hQ}r_zqug}LG{8Wq*8DxgF1ad35i0TB<i0DxombtEkW0ZLP^jHrua8Rcou@E3>Ni41bfeYfUAaV?HYxMqwF%^X3KQ{!Fc?MP5MXeyYgz2sdytWaReL#<i&ojUL~`&*9(jY0LpV7-`h;ZIQGT`M*ta5v6!8H!yv5<L>*B>3o~(5M-^UgQ?D%UIl?;Ryt{Rr!0Cx<Ucz*qW+x;z7j$Q5HYJpX$@85cq1yEAc?Aw1MHPhcB{!azAt?aI#9+p6+9UHb+ERdDqP4Z(&0jkmqH&*pA$YFS(4+DcIQgd`_Yk9NmENp>lMt+r^$K18=YV5AZ-M%|k8=(;cW&+t#wh_eNk>8UW!CR9BlavB$-BjpWXHyFv5eQ1}EBTS}McKEchWFgWdPr%0ma)7SoSw41y_uj^QS6DPI@4oq)t7xxO;ncUUfSKy>I+i1Xo+M$O^WVb$e^a9RND)U5BQmLs%i1Y|2p_28!I-Hj~J3E(D3MJ;veoo&>xB1ZqMGk}VAS7gjX>_UF08RWSmSWe`#q{f41yR9E45*k=L>4Rqohs;JSI^Ju@`xpgS({{+FH|fOH}d&@iss_wFJ`$3PZ}&VV*pBf%4>8}`d7K!#4*x~8qLz1TL-~?okG-@m*6n59j~0%C_{20?zqJ_-@?wp4}p#k8bF|!#Hk(|VvBw6*nvWUzX5BBg%McWp)mt@HASM}Nppd!_O&geK1~YP8zOjoVveDI!Wp;f)@Y4*IQiFCmXx-B+vR}88(}~=DPk_*>@df=KqU&e;XVM@wQQHp1Cx_{;u@WoMbQ@M22auZJgB6gjVNGtjSuD$zzgE#Z;PHz>;`Zo1fbu$sGLq(YMbT>Dh^Ki)=?VC?dhY4y3`U+6l`R(brLwZx8))+*p;L%xdg@ub58^CWaQ6T({Nf^(*vDDz$IJyi0qKgUpWyOQZe4Sqb>csfnd$|(ogbg0TJ}o=~NTppUs@a+AWLVLhM$I?nFH(mVwQoVA(*Vs33__RZ2yK<98<gCT3KNQD+-}g~)=V%0P|15ur37CL>$?`aZo&A+*YYrWH-)fHJ!k^C*pad)Qt2covv&W#lbzBEie4mqp#pnzOT>7c`l&8o#^!D{ga{8OtD_$w_VwH4(lat_(rqS3V3FQ{02FkV88;$Cg2ShdLd|44`jQ{^eT(N|l|Uwqyj^QrOdV;q599#b+UzA~Xhc+ar_2O4jj;i*s(g8!$`P*xu*Gn$}h6B^SP~cw3Q{v5|s;kR0H8(0rhMw4Ns|P_7F~J$Yq=y)8#H9i`!NcQi*?XieSbsb7NgMbSTD&iea|Bx!{>euk1I6eex}?$01FMLq9tRKF<{e=ec|FbMoIU9G&jYl6p&Ue25VjglVmf^XwMfpzS0NnEoGiyMq=nkLgKMC%SM@B+@R4@fCH(Qm-as4NI^Zip~l+V{yU0ZeiL>S{y`7l12D4qOS6C~&AX1QX8Q6%mn$ih-HZ!2rMjx&Y#fNN*ku0E`lR2yQ;LV24%0>PJ{)v54<8-sBQUgiad@p5d(Ui$R8uFvX<3Oe4$?bFlO1QbKT>$9Q%*!U1RqZpa;n>s6qm#@ruOwt)+UQ00Lb7GaKHjSZ~;;6TyY!tk+P6M9ZhN)RoPFN=oi9$l>C(9c9iO1TRXYz9AIptaJ?Lc}^wM$mWhD5@JQ4~NJoCQM{cV4M$ukG*0QlZ{Lys8SB!CJ07Y+<7((F*^tuB&Yy9uw(udnIHj_aE&OMooj34ia+?}L+Dkq>&9Ke)gECeqc|n3#q<wRskxc?lv}}O)otP*`(d6X3K)(mB#hPu0njQ;`RX3OEp)Mv3nh6NP0$r^vaL(ZGqMP~L&Y?Z)c|Y=pa24{kpUqAnm`etCSkBFp~CB-^Fg0N^Gsil?dZd7K-~TbcI=&^;mu{_-YR+UWMs5QqapDr^mCCBg}xORW_-uR4*d)V0`Lb>kOUFJh?ab@$821odrxzJDz=+zr`REng}DTIL|G#d<ro`Z1O?|^C~HkSg`hYL3*%hB_-h{<%{7uxoFoJ-A(UQ0P!cGH`5zP(&RisRP;lGF9RzZwPND`zX<KBy?*IdycZ4zrUZFA@E^B{V8g5XgKAg~8Mhpu!$}R|zFr60Jdi~QJm4#;VvcgdaV{vyEZ#Xc7LxF2>5q2mQVXo{e7n2q*UFiJsuyNi2axPFV_LY3Lqe!}-UVNAcm5(Yn4;QS(SVF0`i;!?$6AJ_njCyHrDlaJ54nBysbL5{34NfWQXFt5V*;F~E5ff}ZQ&gsFt>Kx@GxAuNIYcWJvr4oQ6i#)a;Pey9g>-HS_3YQIF$t0sDO(xSA)(PHSRlD*!6XQkVWdrX_nDS(^eCm%C_mZ3R;bYKh=g#jk-rf*>4cEQ4yRr8ne)vYcW{_(!D%87q47=_8=88g&HaUmiEl(@&dBv@gbk;g-DdqT+Xk!4tWZY@%PPy+svt;X6oulblcuxjH3y@G2~bcZ3Wj5%EGh}=0mCtal3Wr7Q3k>ok0E6c5fKrQKt`lVK_SB!uE?H#Hb|a1lo1trrGntPaPOJ^&akS+vJkDJ{+TMGor`>;>v{(c?6d(ImUt=pe?EF7m&jd*IS*{`d?XD{CX!a)F0DPx=))x*`o0ty15lJ&u?^nG)!@<)`CbE9WEfy-A3m)214z!dv~~b#K|PBFH9e#n{6e|ZzaA%ePE78E)#;0ZW(3VTwdb)p1NwU33!-LZoJW_T-S?0WzG+LMKhRzj`2z+5B<f`TV4i^1*O*gL^GMKynTWH@Q40#i-B>ovho4ozjsZMYSVSeXgM8w7R-l}q^EP5@hiM2XVr9hOl7UDS?0*1^ry?2Wfr9^`d+X^7KVx9EXN!Qf(S@2kZ7MoOHH0tCXl$_8kqlq-KW3Jt*4F51P1gO*yg4~&=8IxQzE(3jC6w=g>1$4Y3S5CcY-u_;LtxEaqFF(j?UeONhfo9JPsQfDF6y-*0xV}vP7WKJAEu-cb;6?B06cP}xB_?9&9~o9qGD>z5xD4p?!AK8ypnDDN@3*Qv5D7QhQtB3sKSdPTETk*QI|X*R7=}GfIr#7V?B}wL-H$&hA)Y8mv}rZf9AZP-A@c*{L&4Fs+rwBZV|BV8n{=ITXCuJ7wy`i+FH1?M_YJ=3+p2+K<MdR21!qB{LR?oLA$Lw+5SU{7`2>Cdd~tOZ{_X^c#6(#mD3@aLh3zy=6?4Y!>o*K-y3-i;Qd;qA_yX_1CHDi@QL-05Vq*&5^PnL-#OX5t3<)tuxThu)Vg<2*svTw+=e(N@T>tp3mR&?8$QV)Ajmj5FeohX$h>zp+eQ=PnXc((9{RD1o8M6}Ufz-^T_N*!OvBY=L9W8-?*BW&#>!nR)*mHg)oUC~Rf7f0GkLgWM0rGW#SC@TR{g+6dMU647~8=a8t!K!B<7=n`zCWOwC-i-fbUJrLog5HjA~RuMY1m2M<4?Pfm~(ksk6-SC(Twrix%m42F4B=eQxR~)!=<RaAWXIZ{Da9GcZi=GVgLq>YFcjvk2ni&D^%>B9Nn(XOC0%1vPW$@jeJ0C#U`dusH#`Me}Dyi@6l=aDp7zQvSbPI9&ksUStGdUUBGv!lr-DHJUM%g_5OGQ4SNE-$v(oVK%~+vtldH(hlm*7xTl42h3h#eT_Pt1b%k$OcrDg4%hQrJm6+7%o2ok<<dPchf~LPc-b2^3VWG;^elj*Rz7nd1(jcB%<AG|6Zywy2MWS@`g<xm8vyWnu5mBL!7|N;TS6E+`pgYApeF7B;r9U`)7h1r=JsH}0lqLIr!w>KIw&49;^hHyL)^XqSEtE_8r+wbt#mw8hNyLQjSLW^X0V<t%c@Znvtjw&&f979uS*GoJxNg5`aL^cyn{ytGu?g9*-LB@8zs={C-Z_G=Eh;G$~MgEydnY|&l@ewKMR-xJvCV~NI^-#^1gV53eAF*kB{%X$IItsVdzc7Ux1P2kR8j^FcBl6Dc_{}PAOMQp{MK8-o-rNCmLgy>yJAJMVecFnq^B|&X^WOelym>?#?F5p_@re_O1LB$M`U6l6OI&%r2uZK|SK8FnMA@#dPE?{La66ibQsi_NtL~CV2wRS`T-^#ZmSx)CG&ZiUi^d|5!c*+I?XO7k9Dp<Ay%xw|S+x!^G<Pe%TEO3kx5|fXZphVz^`rF3vvuZ_`>l@v&MxT0UP^U$;wf>?}1qqAh}sgg%R-!68gDwzC^MtN6lQZas7!;cEw)V(nG9&Q;a2*13-6#SlK;4Zwh&qAc>{!+9Azif%`mpS@&doH}gD)Iw*JPhc4r+DAOD6f5sMN6VR8EiF^4&cYV0mo`^;jiW&WFhSK}mNui3hLLkEU9iLq_w_z7vKt~|xRxMmHf+S>B9S^i+wG(4zb{aIyU3BTq7<6fj8=R9;bm++vn(hQ;2K|4X+;<<W3kWB4x+mRdQD#N8(r;N1XmXw{20tUa|TMg))~j6H+Om`rVL5ga3V8H<s#}+r2Tmi+1|bha$d0K(XyfEDnZLil>UPgF&B}$73iFy^I|xyr-ci?wSa~@z6>8U4<wp+Rwdsu-h@H;f0!S8XD@XkN9}eplUpn_-=J{=9(_UiM)%T?_Gf%H=`<t|CK6~fCi33m;!rzH_+-DS=A&F5cubx|94;CSm9+WhU}9Z=;irq05+vCJmj=uz6z8@>l$Y2-h%+z9h?iJW!96DIC{29QkH$u6i0;x^+7V`Dvz<s^`n;HTfu@VtJI{MjzI`21tNb^t-wXm@nyl@jBO*1=CyPg=Yw9RMG`>?}tDDuP(0^93*d05jb#~>Kd&xc4{N#Q)Jq#dCXV&9HHW$WgTxa+#*oBdss2t2Z5z%5qn|vj#)5}^R2mXa2m}qv1cp`oCW*fxEP)RvSl+z7eTEj|*xc}7+)|TQ5BpAvc))e&kDfHGMV2e4Ut#S-?p+D@^EZsMw9;(R>LZH_Pxa43WNHqgInc5kmH=&=d0XmPcV{wL@p8-!LP-yiTcrbXfG|nqoX;F~NqQqP_K;Y6@0Jh3|p+Fr@nz+JdME7LJZUFUkRfTQ<!DG>vh0EV}n2AwxwjPJAo3^go^0rwfa2F;>N8}L@!r!+;hbj|h@3<(uaHZB@(8^=3R<cfq18n!b+nV!oQ)#^Ho{&}~V&-=&HZgT%SSF_s@$V&IaHR2EaEjp~>qS+iDrqFn8z)5;|BY5anZL`>y`<UIlh0GEJvDtkKz9kAXs_2J=h8A^%3(D>8o(VfI=yDz@||%F|MiE*{$PU=*b#QjjJFTJzm~EM=STt#TO^C-aJj#*s>*Sz+o9X?*c561JDSXao%mA^&%SjcGeqG?rGJzah&lY+!agO3Gc9wJ5@eAtq>l;Zo`GHGu~lcNH%H)yzX6#bdB1yucRVTNFSWK4U&lNwy7tZhFtg8!rONM2hZCCb_-O=cM(JO>U^S+RGt;Y1Ia)!LTu3x4jsmDnj}woEzf9L;giVIf-iWqJD6(q!GUDy`r26JM)1P(xXhSh4qkkKv19caDf|VGOB{RU^`y%*dHHzSh7)IAez6xNtv{jM$ep4chVW{=e{QA60nSNPl!#-h?5;#c(f1^-xoj*?(&BIo-!F7LRgVG)cC$R#J^N_Je=*46~d>AvRQ=mS)+KFE6e;RjB#Rt`YE{pRl^!=^Tk-&dS7y?3~^AO*aX}?&GDR+`Fd|=1sMt_QzqF4ibsu6&6>yJ(Rs%1HsKinKG{9HPm|6onPM8@csZGlr>GQcE5{sat!oFbCIU{Sw$_FlVV%+wjz+vkW)Zjy?PXhwia)o{ERsL}zOb!H+=20TD`y)hZ>32W=&IBI}m7!6VEnxS>fu71+WvOa78H30*Ryr}*z5Hmkn8fVDbR4lIXfefFGUla}m3<$tc!8Qc1fbmeyg97ksx~Wh97eFFxBwSSm$V+;bRyH0GApWhDC6WM~4@SSNs$!o6oI_GLnEOH(Z(T@&=5yk2vrQxJku0ZQRRWvR<Dhr-7v^2E`$1*(@}B_CLzxk<>q-QL8hr8O6rhLhjqL~ELile+Q9#`xP6jtSArRC3Crx4v-2&2(#V!0FarYZ7rY07FnfQx-fIP%`VwB6qR&9FKy;rm4)j(@TkS$84%l%k3dji!)xdX3w^1oTI>t9#P3DG1mz*7Ie?F>5G^dvwSiG`Uv9R!~MdYDWSAwZ9^9FNnY#;B-kzltX`xrms>$s|*fDUp(f>|&0hYXS=a3jq%S_o*FS^cG~Iu}Jz%OMe~zxY`OQtO-u!GK{%hGI6mqT1kdfGC5fFoZ8)SifNRJYf@^gIwBE4B9etU_1UH<ZV`>4IEWP&J67~inUKyQi_|5eaOQPBHC|pjNTGF1`=g%^tAd0QGa-Me;#DsZcONNj7pjg#6%-{SPw9(H9zml@(MMLqhCV-%S!vAhFkFecCE{^JLi-`pN)3(ZRYT_NFm9e+k<gR%<rqaBiQ{KUl8=RiqQfZ(5ly%oQ)xKj$FNdSBr@WQ4l;$xb7mxlOjPQT=^t|0)@q1%$XIU`RijQwhlm#`I=p;Vhb2V3X`$(%5$C2yx#U-8{)xusybL0mn5+TenB!xq&J}(CH{2$Ks*}yC<Wx3?G3FDaS?1MpSCH+C;=)k{$t<f(P_=3$F)2>zQbmYSM6%#Yq!<OQ^yHl1&4<`oPlybQXw}gp+(GX0S(=xJU8x&^Mmnc-T|+z^m4!Pzt0<~ntfJLcBsGzhP)Vm-#bqmsv!LgnhRP+RT7Ds!aL`1d36eDzU0FvuQ8X{<)rp}8F=Y3uTpCA;f@X-UxjftSOvz6XwRg4_DHueReJ;DEu9(S^MEMXhKYrSKX4~4vg7{gePc>IIXhGAJ<NV8H?5b&Two;Fc8=rHEDqIp|;>5Tvzn$Zkux3@wsq>1gv(s8{u9sLoi5%Ab&34JkKmp|m6)19$mcyFq$VeG6w@B+#B}AK=QWxi+Au*``)TbEzWj?AB<&TXJEj50~C`m)9LZ*~c1qCHakISpdhHzTx^b@QE`4<Z6)}m|-nu~4HJ#oA}b{Wf1-kol{3Dz~|Y*?qwCF(zT^pN6)xMb)f@nc%!Ad&78@-9n`Vj4!48s}#{QPELrI`c!Cx#SE^Nzr|0QB+cXb4Ep-*@cQzr0N*l59jmSp3dpX$VC`+cvUoOUvbWAb=#kD8sw->%CGFPjCc(s-i!$<N)St_xyKhfhB!7vd^tmh<L`;eoJcw{6$-C4bFm05;=4XRgSIE-?{5DOr%9D&mZ5EifodgUvZLzTh?XG|3KcA%5MdIe!Gi_>aGgrKR0M?-fB*v!6lkCU1P2e^7zJUW00<2nJh(8yBb+EfxRG#>@CgM65I{iZL6|`-80c_<Pypco3@AikfP(}eG&rDw1u8hqfdV+d2@Z!nutNX?TyTK^oKQi63)LvbFxV8b;X;k1wap~5a+UFqR5FBPSLpNEkYq9$eyQY6-9r)mUquf`{2|}PAdz7`EYADUej-`)sj_C1v&iit(hy4(T@(Q=X_d;-K(7(gX`(u>ol1t8RLx)Vj5JIlLyB-3hC(KzpszgHG0o5_s)ph2V`M6ps<ahH$Zl-pP?Apf+E8jNp>lfLzA!3_onhASe{3;Gbs>`#9jIp4A1Zl0zNE@yMczl0^9Cy<iY10Y6y18(Gr`%E4W#ZxnF)EM<`{EMZaw8mjnD8`ZbDep&!f(V@2CUzv*nZaGlNzU3=)W<fE2}nC}!jXv+**bSeB+x2ErH~M9?5ZL_|aa8Ih4B1xY&l?!|Bb_v{m7zWQKCGu_z|DYn;T=0V37M}4>Q1Sx@f4PWLH2|~?+jI3*jlx^G4U1k~5d<=g+n5~?}_!_wT8)0mSNghrNo(TQKer4vzVFJQe-}Z%pO|F59K{<rN3+xkN7AgnIB*A_}C5w2?CgKJ9(!^={EILRS3A(MGi#sd%J&O<*(0Gq}aQYNJ!efbGjV1F(A`J$c0Qka<ln+@aSE1q<@oNW`_C+)gqnu{EgQz*3+GrwApt!}nd*xOaAaX-;K}d1jf2t36OYDi{a?sSpU_0}!sL$!nA;SDP<j@V-4(hPD;{|dKnzMot%^A#D__=oT?7v$_BIw!nq63nGdqK#ik{NU|ogS}XICGkl*Le%BEPd2U?Kr3j%$qP2H73FTyO6r8FB1ys?iR^}3c!F_W`!VV_Q$T#Y8CTy*;E(taK(2QJTt=3MJOsR6_LaX0I*3TSJxXa1!L3r7DlcOEzzL9+jUw{dABO-D+NZ&qTNRqV3r-qk;93KtInE}<{CMK_EIqcLf4tka8r)WNuau~ErT(2bY8%Ugm9Y?+tVU{<lIL@QVnRW!VN-4%UwUZ4;nCNy70*Zrhsg|UBwPh7kyZ1$l2N)iya^>^}-cNwjIn@?H+DFm-OQ)csJCp@7QVCiXE~7)fLp$GhEKDtb0vP*D`oin#)VpPdUZwh<ELIURAoiD%xCHb};CPsSFWE1o_cKoI^j*s=cwoj63gBm<J8%S_h3yEg7y{Xv&(_mxnpHwaFh@wb_=zTA{IchiH*t6U@010T|jy=B(}yW71FQ(;%C`+9rBMfankVpm-YFc|q(;H`+k<qO~0in7KUHs~y7nRj^YPh~vus)O2`X&eWb19_C3V_$2K;*9JC*0nhhW)k}>5At$1^PS&-FZcJ>y+-J)vWPm+2Vxw$+v?<AtOT{(NFPde6bSe^<nfF{T;^lZ4MP94%zr(-5-)+dW0Lv%PS|O)Auq)c`O5~6<wGF4ReK!V5j&pK0nn7+Q=8vnj^bsAvF7Niza#(f27k`aS{vME-i}CXT2>^k}ap??7$JeTZ9j=J2bmRZw?_iL*n5%cG+z~E;+pz?L?GzF8VgX%m3&)%MzUEs6{OOaC=gyPQjLU!sYRaDwlwg^(tWK%O@sHr%FS3JMEU?L^;Ddkn-%LvvU{O`ZC1dD>@*k+bLO*>D7Ma4V+%k?SNE0Wbtx;+IQcCKx*`;}6hW}jcP)HtzYIW33Uf2kMZ1C{B4}3Ruc9V)+ODIXgZH0as#wVGWL>aN^)NnsNcNjEMQfc?Re060uAb|w-xa~5^qBDqR6o8Q10j+X@1fII8W<~M)Qy8CFB`o%<#Pb<e(5%GZ0&@NN`TrfcbIGfh9}E0Vv99}Pg_?$wrI;9NvQEg6^5t@0g-nRZDw5VnEv8oQQHolXy4C0-XEnQl7JOa>VgqN?vzz3ebhhtK<+T7t{;naDlvppuew3pYaTS0+BQgNbm(GppVUl`7I>-)=3}^Wpy7Ht2TD#NIMB3OS@!Osgyv>pE%NU7n@-161>YQoZ(TlgQNwOP4zUa%p(yVy9p!*m5vZ$ju@2hY_Fvc-Rnsjx;LWP)f9Joy4;SF`Ip<U3y`~u@KIS5}s0vv%?s~-zP)Z3RW0INLXMlk)mZC)&cjRVxtUE!dt&Hw0P`AK0hv8J~sv^YO$B?fdf{+y*m?z)N#Cm7=`GTjN)XOsybQ%^fbz&xEFg3;aKB0X*x!1wp{s~SH1cWJ;CB_|AbUf~X#2Q|O)$u#x3U=6!ye+LM1{Io&pL|ODJYywD{!azp-lKMvwQYu$;)rTZjIp_%$RlNv<27EAr3S7g<C_sp9<Z+|fE+mUV^Hnk<AZY5HA-LBvX;^U#cOQl@x0c`1=Sgx0z&~G7D9Kof-o}LVb_Vj<;>(&xYD4$O=$ZtU<}p4pJ~Q|4nC*><;`xw{Ea?=HV3IErHuPHfJ3jM)WUm?K63iK&UsHQBx;H<0t}Wn9m&ee+lPkANBor<1-y^?slX~FxDK38jtX62D_|q6G(_R^wNLqKmi(u^hMB>UZlq9>~%N2E|2yC5$TI5?XnUlE#Y8LCBREB^Pn(@y@m;_cLg_RCTP%<nG{1~hkQj!^F93vSZk_<)Y5BjC%oX@hwC1c>(J&}1sEgZP;z5oR6-3IU#sgEw7<$VEAafI^-J^&`(46OkiBZQ1JB6<LjjgT#`8*xLomajWz4KYb!GH}S~5?;C6Pd{m4=)UHW6p@ZO#^3V&IsX*_XmSogfMasjef=!@Q$~Aage&DR?!`LgyD9a|RqI6=gF5=ua=O~v*#1`&nx=T!9H6`NSvjDn7FWi+GF7=GC0?E-CUGLrTkN)^4+nQ+6IvgvN+wUGt5}KZlAg<hmPpjHR;vAj<du**o-B)i8s&+cIStT7FsO1~o9SGG+^zmbSKY8a%fRDbQdS26<DuBodJr?6O2?NI={7Wvm^E)_&ly@@?{RMt!-t02QoAfGO*5XSbvHBOWq?g_Kno(C8=99IJdprg(bQNS{^HfgB1%jhvX|>oAuNobr^P(cPD~d8eF)HLEp?D3ph;frzp+!~vVC)++e1W+dGIbxI-z^v0e9g+AZiLHypsgQ$Cw9`KbB)Xw*aAIEgEYr6Fqhx3%PrYp5x)M5D&MuF;cZ0V@)GU(+DlVQ0f;hZhj%ESCMV+y~AtpZGHK;_{DH%o{A<r#XAn`hs)%W%@AFbUD#HV!in?-sLhl#*{5NTzk4m~p!+|1vf{at^+>aIxtNBiY6ZCW8@p@)p)(y^Nh=(8jSkmtk0P;F3aI@s02oV~cWK9+f|yU3tht;e*zbhIELqCrWQU+zQz&4nVl~bvW-Uc_UyfK5I88eOs=7D$nWJbUa-(63#&eaYbz;D_Zssv(9yn_lEYh4vky7f{|D4<3PE@y#M(B*fUItUFG_ZtCq~11~0HO4(OJ`f-`&V<7R@kWlI>|4PCOSEI1=c-QnMC8F3&h6Eec|eA2UMLo@J?LjX@5&E&6&aV{t~BlTNoP0>Xk*W1ub9)QETaqB=~c1etIw{3CiG83u^Nau4@ZbVl1y*_7b_};cjwfZ_8Ujgj_lENc2Q^F&RQotbogczZ3l^Ygq0q_5#vhx%j7}`I3cS)<GJ?s6Q51F5Jy@(*Z7hk^TEeXBmKcYz5E~z3p?B8@OqywPU`8nkc9=)Pf7M9Cc-w+olTI#4Nv0*Uaf;^3Qy}IRk^_y+)M?<hvHB&1wfxv&hs^c#;ZO&t~T~puq&eq5ha7?XzYmbF5HaSci9{dbK1;Yb9GMCtx*NTX6}?MD&Zu$mnDnpDbDcvvR4u_3%hk;1h0dbi@Jh93Ltbci$Kiik>=Yn<Q-<qHtzf@}3ULnJB`tJ)##>VvH03gPkz=r4J6P^GDw+fMPAHROts~)W1V`v(Cx&VPj2~v*==e<3JL&1v*nOThp5+3x8$m*033UC)6<rRXjb<EFKwHZ4&@=QOs(~8&*D*1f*qWnS9uq&pBI>3>A4<STI&b53;gbty0<01;ZcEsq3L=5x8ck|FU}rgmsqECQrQt-mXb$ZdSDl!Aoz%WLEr?uPQS!X!@hX!$idUmId1LSn!T;drks;F3>VQ$(}QNmS|;B#&wKn&5>5l*_}DfGPHa}5~X#SKN8qWbQ5NNQRlMs@*TP<0RA-;$=ABS83M@97s|?FdH?!qa1<N(-Kk2#GQl-7TSoi$iE)qzC0N7mmi9so?Oko_OmpjgTus$B)ji(kQG=M5%X{SCuip`qNHAR3&s8oWCo_ITCP>}swp4AOLR%~`+h+F8iJlx_Uk|eBPzh2eaU6TGf(rPfH#Z0z`n+8zPolW4Ucl_g%dC4ESYlGFgJhHAPj>h-yJLGf+MXg1!Y3C%3a}=e|I)1~N${=ole;g)zq<bE$`Nq@a%ERk0uS%X_%cpEd~`_gzM9ldZyw@-Z7}@gTPEzaA6#UH8{CPZKQrs`+2+a4@>Qs`cseVy62+KiZ+B9tWjwRD&F}!rOi1hO3*IwO-X`}xvifxiZmZv_(1k#|+l6m{h<XGm(BF@>@iF&HFpdeO**}oZTTX@LLfeZ_a00I;&Is~Z&M=aNdJQ#TB7``9^5oS?l85?WY+U?{;O$xUDOr=gF?(*tyZZ*$)X?WYbU;CXy&V$lZFbQ!Ym~T$e2}n*S(c}Zwfa&@N|P$SJ6+4d_Kpnz;zbbc4kIb`pNhqBWc*pGz;>_-hW(cF`*;DK=Gja2HM8Dl1_9m9kZaa|?3%Qeg`rtxOj%eyU$m8fc`1@Wk*s{q=U1E6%}xx|-%n~c{WO6Iw9`lBcxitjtwdX195f_+^V{x)WA@<}4SV_HkFsUq9~{<GS}z>-O9o2Gfu9fij!Or<EdKV9?Mq*9T`)cVp11Dn4Hw{V&Zbg<)Z3^~-HB^KEg8P-F}94mozSAwJcm5W9l4`=qPNUjm&89lP2e+rDbf5;;hT?*CN>`Rg?4GFdkvhB%pI+KTg}%OAHendS}~uy_QyAll+F4zYO7CPkXRsm5>ShVmPCqHEp0cm@yoj!Z!ZV_x)oZjt6JM3UVSCixTrC*p@Ma0)u*>iF<mVQ6ws?bk@oM$Hs#K$@zWVitIZRpKS$UdX0s1sQ``N=1Xhqudj+3@bC^aY*wKi77}|cbIuJ~JS=bP=tSUL^5+7UeKSuW{@^jqE0%c_yOq34)r;V8CPxZ0Bav>VPNH@PtqCtL|`+fX{zul(seRC8v_dI=@nL>=TubOAh0|+@fhb+l{oK8?xi+GSEKK&gC6;8r143NDtI9x@V1+Z~HH3jUm9Pn(20T4Rdi`_UBD$@(n+m!rAIwjN0ni0UvvEa)HhpQ-^wJ8A4Zx#0?j6kiRCmwS*lRH`QR#-yUgyOE_`T>PGjD>0<h3=|fwm|S-ToeE!7{j9gpA6<@4X?rn=YbC(RX_8we~W;xY<h<29}@VBSxYAd?jmi50XG2hnv;;5OnL+AGdVUk0BMZcJl&=LBYo)K_;%w0n+=R-LxlCpSGAR2@D+Y2@SDR3c6aZTGBP$LA$1KJ|Nk%jzY>rGAp<Z2+&sF}NIHk<xVNK-ceeBSPQu6!SvsZMs%ar25!LAe0^v?!GpLV=J;-&T)2R{bbf`}4a1xk<3(uzhs~l$9Sk*dQHc_pW3=OL|SF6@5V1c`ss!00i*hPYLQ7=~0DkvyIi_t6?m8DiDbum`K3#m~>s&HLNuqwh~xJc@VbW{)~yR~w_04_mY29!ywa7Y3){By5TXhZKsE3vOS!sKCMCoUGzfB_S1ElGj+;8S#fM>jRfzbMplet*jixxB8WAtCju3s}S?dLt3BKq8{k?OJn~YgbXcT?Ew;h1QB9JRfaurqjKdCCTcSqDTY>6KxW>Th^Kar(^!8b7U#sbnEJMsg&LB#`Pd0dam$rFvSHTOAULFLHDUQ=8aSpvCbnxm`IgUhq+Me6!Km3cW|-?C1f2RA6=LhAoQr$W9jRIC^m<~iS5f5U)Lo)_H)~>=(@U!M9@i2h+a6PS}xXw2^AjfM}}*>`&|@7++rix+R<@cuBiqB*R!7a+@*A$m(QDaeEQOvBg_$cq*F3vihuwND-proGXreyp8Oy)U<)Ttlf=jAZnpGl^e=hi!j`0W@;mY)U^Y7gG~oMKZ$>$N-zC=F%Tv^lU_ruh44B|VB3q$RfMOY^g2Jk%3r1avWfc_bfD=jF?>$k_6l_IBRViwPYrK~y2~-IrFtr2}XcFLMAPfc7)E?;53J4ztO)xMJ)nobisB}8kG*OqMSX#z}QfZk9#e#?|6$|9q42sXkW@@Ket~eAh{GnNhtuDbz939qx@-&zlL>`aFQybJx@KEfl3s0U4=K+0OWdZ@QfK816g!y1VFcroqAj|~x*$D{r`G8=gx~ZrDQBZuA)eUGjpWT395GL%yQcWNavzbC5P^B?zuX<e*0apc8R8UY<1xw|@7PfAd>x$TB>|XY>R%IcuX)go`7lMmKLd3bsxU5J)B4V1@i;D|7WvrD;om9!hB*DB-MFPGA<^XQ(Nfe3F00R>SYV}OkbBP#>*u?472mpx)7GXfZB<-|dDJB>TOTFH%f4J%l{6VHv`fJIQ*w2x|IiXDGdkiVR2<MCs#u(p&bUKW3LYec)_ulO1-j62~=={x-Tgv|C34;Ozb|VTcheWj0`9hl%6~#h}juk4JhC-@Q$APp!MTJlwKs<152e?b!h%k&y4;&9W5yDtZ8KK8}ufG{K`~=L@{2vwlHS=>q+_=9j8P3`uQf~@|js>_#xtfZp(D*8lUpvSx9lFY6yXhI|P|dGH$plO^HyzFuA-jM6`aQ!wyP4;_D$1BB@;~S2XXj;-2WOrzyWO*EcTGk#3?3c1mMkS0H%BR{`@@f!OpNr|ow@1bhjHO^V}75EvA1D6U4F0qqesS+PL_~zgwy3Sl<gg#!x!BptZ1Cy6a>PDk1r=rDycU+OOBDZmmQwI*N)k(t1?uJvw<Q5G5<5^6~DhpU(}LKwW97<(oU7mf=l~H$j(C5hA>pvTNW{HnQ3Q@l|?3|WEeZLdyLc@92lI7cz5*KFUE#0>3c&4*&Us+IkNlw$v)}-i}5j=(kXne3qb1ABSw}E9lP5&c{cR9Qhwn4J>b2_zW0aDHA=^`nNK+9Tu2{{WJUeNj#Sfjtl{e!BYgcWCxi^#0uwMkFNe_i<<`yEN#or#qpFo{AVbX=U8B?E!u}l~ZT_dv<1?Pn`6>0wHbA>!fPxPHjoDr|;-t>3{og{zvU;u`Vt|&Pzw7V%J{X{Phn1f}>0lLqwu!;G`=qbnGkq`tLoo{7GIO&yoq4kfT{T6aj=G`E$oS}Z3ZU)ST3Li~Hj_`2Lzq;~ZYl!P(08q?QK(kNanC|E+OYPcajgVnBJyL&`zc?>{ZSd_j~(pBObpLvgtH};?f7ZrW(h+B<8J!%Nq=Xbv@MoVDJOIt6m$y)2X|nQc*FN>V1R&cMhY29q~u913@{->HG6fNW#8>g#{Q-<l;zXu(jm_HGcL`b|14d4WN()=ol|CPY}imXhK_KZEh<pL$3B^x(bulp$EaQqOSPE&qTAGW$qWz=4$f54`4V@J{lN6u;n9l5$MRW;v51G2p#F0#vg6inHGCvHM(7?M8e2UuFjiv|OdGMcQ;jSpm;Iw#kW0(|NXM_@sewR~H?D{xZES=P>TdR{>Ru-ad&iuRWta8fz=C6dohBAk&cp)A!s3qQ^Nuh?ma3vTD$7P3+tf9Xi*VDzhLE`XsPHW6g9*i`7ogVK17T1FDB=&rC$idS-^Xz#78Vv$znl)TYj-iuUI;0CDd%@sbT&*n_?*YzckQm(yJp{rmPIzErD$9>fH>e7AVSc~0vjJN4$Hv*qH|m#)_XED$P1}gBq9>M(1t{8r-lXr^!meYj$dxfS`76&&CZ5<Sge?U!PL*jN{~*EJXt!GX=BCBPCT{QycOh1avHMBI3-5V{+pX>v8g7Rol+kPq)BJ$(^x)&M*z|Y*r&1gTx1%Dth@NGb&^~ci76s6)r=>!32bf?cY$zGqtK>GB#>xmpx|RUa3;KYDH+a9oZD$*nQ;A8)J3)L6;%~$y#Tr{it=9<W3EE#bQj&#=8@JTJs!qltf+Q+qKY|>^F-X(j0@B)Eb!zh)RZNjB_j59*L`mRBCO4KC6|qZDQo4Zm4p4+W;8!Lji)GBl#Nl-MAc5m1jUwW@4Ci{SrbL+R$1K|i>Ya(s`=QJY9!T+h_$)QqtbL3WUm%z6#G{{8yod{DJ$I6q^}pMa&<yu7m>S|E-(x*6i^%rm{S$ClVw5wy?OTI#<m~Dx2dis3PR`Uy(!$J4M4**TsaV^9FgAFm^CE38?w%sSJUO9(a^GE_jhy^N4vCU>8KXQa&Txm8yXf&wb3;N3aK*9GKp=1b+=f3;57aH^u4{miko9MKjuthPx#tD>N3Wi)BXL)=iT#pN;&Dzl~X!@Zs{#q$A(L(Q^tspIT*`m^ye1_r}%4!vKzRWA7Z4G!O4-iyBS@z>>er431O7qO(VnjntGh=@MWAGJ3fq5Lh7LNfYxI!gV81O?f--x<^Pm(%8t$yN`F1ur}K=E!Pk>*7B+18QIeAWlad)%JlC4hQh^UANBLBCobvgTVLEB_Nnw-?|0Mm_%n##h7T<*YPa}|Kk#XF)C3VV;-BFcBqoY`ILspp@Y*6|{qoHtHO6Iq>WlM($<-bVVBRhP59^s3iv*=Y2D(8Dt@^kI7R4mpLcBDRKbm~0mH~sh6QcB4lBYo^JPNz;KZSSTT${{mPhL3%uFQ4g8*xlZ-d%vSu&}U6~czFCcC3PC33=T9Ef`P@L*-&e;0$>#dgh`baXm&&P!5B?wB;aaUs>F5|kkn08wWu-Nr_d_x_?9uYReVwQtlFFuYcUuY8=VczMb+3Un%aZQunn~vsws?>VkxtVk4|E_o05}i)#KgPsH%1>7^*c@wdHCt*Q<KLRJ$^psEM+ah;x%n^{mUR#27U_o=)K{SXHX5RV9mI6b<E3FRC6!c^a3g845ECGrPK}Rfu;Zkrahi^Pc3X5`~v}LcGASHW@WTb9t;#v8+{}wOpx08wG3zsBq<3l`H!yTiM!YNg-y7WtlZw-{egyOYeY?^y&kLF=eP{ahWJHg`&uYHX^xH5=>U@TtXYFAsCfXE$S426+Ni1A!N!EGV7lhC|;jc-PFlk3<1EdSbgBES}7CfK%;>zUG+Hjv&LW4v7ceL0(Ly5bM8V?a&$b_pXAx`!LG5Vl%9?LVMzh7rojl{Fffs(avm_E=t(bPG(s7g(4&0+yv@@+PC6a-^y)6gLi{3scii0&j+>Lg7agM89r`~<KoGG=WFu)bnkZ5H-+MHAj4Xst*w9T~<Y~YB`H^iIDV4;15`rTFSt2s$j2>y=&#?y?T+$bphz*aQk%2m_#L8TxwJ>W^nNz?t9v>Rk1c<}1OjOTRA>i0xJ}^EE7#B?C5@53l&DcQWloH5L(f}p?{0$FIDE%FvWY`a9bOr_n$v*f)I%jm44wE)S&Mjh>O|%z_z%8<>#Vi#D3P>ze3E635sVv39U@#06_~?90m8N3ZzI`krMRqUNq5)P>P^c`kYQznAIKW&i;()}s?QY~O5EiC-@w`Qm)D4o;I8<xwow}143d05V-!Mwb?yfN!AH-s|Q()c>?LQ~w*bIHMxxojqC{6%<6(6NbIk;8U(*kAkfD~CoAvW<9!lvd%sZ+J6K<g~5wY1bKtEP!oid9i65F~X4qFxhK(Q^d~i?Iim%V*D2@q`72qX0(RHIQhrm8SmTSDve#ni9Hsn4B~`l<x*YNneYC>GrAC8M6KbF_$hn2)j<G9yo(g{!V@Vsk5k$l%+Abo|5i7KFZYC#JFNJ!$Wzd7(r^~p)p-17p#D@YA)7-HSb%XViazH{pfsDuBm=pm8EGq-tn*Yp7&Fpj(Q4S$-c;fX-!qt3a68(#C9si8UX+R0MkGK93B)2Bm#Lr9%oU$*atL1N>a*=gw#MS9#K&p0~u))QGkE|42%c{lLP=%^jpVeoPG$aQ>)=$BHO`$<0w|ApW`BHg{-LvCEqRWmKx0-;8}Yrd<$3l_0eGZ@xIQWm~1VGgb9)Dd`%EnS^&KIkgP&l!Uwo+68|1p6a}Ru=9-k}1y|3g!l!>0_nu=2ssstJ^3|cfr{?)f2E!^T{_8H=!m~B>q+5@!S^IQ0oV6R&Ng;{WeZSa+2lskLJqsNxnV2>OlTC1Y@z<`gLhx|+7%9Il08G1uirSW*-xMEnKb_q^vt{!bbz3o>X=SMv2x3|HNBdtuypVS52dTg|Aud;4d@IhUGYVSrF~XXO94l$(<}07@<vu8Ps2zPisZeCS$dHJiJOYYlV#%!F(5b_uqMB;&ooodMO4mqI%S8oj^Kt>Lz?qa#5W+#VO{u-07jCJZr(%2F>q7@JC?Hlogq`(8cE*dvYEN~-iT2PZvzHf+h;u%RU3{Pjd9vC+xIkCx?5|buOR?Ls*Hh+*p~=wNv29+Ts$d|{P6=W4R4vsGjyC4d>ZolqLDefI!6gr^#za7xbb#45kZt}lwmFo!B`)vu_BctxP@nbecgg|n^`KC5o64j}oO$GDKc5r7=Rve>Gr-~DNmjCz&Z1&EOZ~&brl$RpNt03dlF^+F(@Vw?S~Nj5_ju_@H$&L?>aHlhEqHS8TVb&=8X?nj(>?YE-J|-#Tufb2S_R{_Nx%Lh96Lri47?JfM1uAC&Q0+RGsWudngho?XGm^b_3V;7YNf{<P;RW;cZK%>Y{y<!VPmDXkJ~1G3hK``q|AAyI2UyH9o^*iBZ|8;yt59ypmLC67^nKlMr={wnCBT+Zs`}{w<Df)k(v`~UgUpx9LO2Crk&05sfgVYI#fZea0Xl}rB@KZ+YA|s{Ec;Y3q}yZVRU?D|82ncqs|S@GilF5Tu~c?W>!OjR)#2m<q_Zq{q|ZNHQv#cY-62XOVRryfa<!EO2dF9v94WM?{m^;@}Oh9%>j+CcbOtG`-`$-0E%#aj%dupcYItRoPkt;P+y#1q`>0nCAP@<h3asR7AblVtX+4HNy60vDqy_>Zk^K%F2mydhUul)`n<1FfJq0e*-RXCiGY5idw^7w<j5A*2qB^q2YETt4lr_c3k^_mj;i_7aUhPNyK>V^0AD2^qsq>P>Cj^{%7olzRWZxh!ylX*uCbyWYsLl#ddNj492qhh7WBDFbc<;dDE4?B=RUqj)^#fnKX9eo&6ICyG*MQhKx&y$S^3E-#8Uyh-&$z4DKeu39sJI2fqEtONBb9$QB)-XCSVNzp;42A%;`PJJ-CBcC&Em;kDnUMP9v2azw1*cb6$@rDT!KKCEKYQI)1HS0dlO&j`pE$+R`udlY`&-p&FNH7!i%rlm2<6FB!rF$+{lGT2rLS5?KTV{~NHB1VSAa)LYUH&~D_gVa{6$W%3_M%L4%f4h1EkoEQ+jX})q@dSE{n1MN&<KCXvkJ~wBFOt1SI9`|GjC?S`*fiO7=Tv6hpf~eyApt43gKwJ&=VtM9HW7kX6x2&PjnYs&GueFA9C-;{3hU(mX0XDMeNPA(W0<r8|+ics2op&G#>$YqE?5eh^*+*GP@$cXFI4GR5<Hk`-g&1;RUIGrk)i&11EozO%f+(3gKU5F$c^T!8OyGz4_#nDi8wO8R|Md?qn=0`vJ&tBvhjw2M!K&!^xTTE;$rC@DUrlDaK87Z}Mo^0*iF;81?nd&K_1_DVKy#4FGIR)tv*$%flSM)W1R4YX6}h1>z!3}LEr_mq)i}e+{#ysS-*GW>IvJZZ5#lCcP3}!w@(`Wrc-g?yz()svK1fP=o4hU9eP1req*PhbVML3fx|1$@5=$U5i+m%E86rtSxR!7ip9HJ97vsl-ONc)aInA>$$G+-Y3JM=*^2DKF!E6OVm@UYaG>M8<x{|Hv(Id_V7IJI}WCVxN4&L74VKq1cy!D2(SK)a;e9?psRIF<AVoVDW{MyJN<ue#zd|`@vK!lDx-gO=|#r$JxVORCt00mYaiT#up<wcB11bX*+(8)E~=})IwTBQ=Z&-9G?O?+t8QeU!^i<Oy}1wj-#oGLVzgXhcO3IBd4X3wpdMvq?%H6v@D+JnE^+d265popbe<n~fyN?S$m<PfiE95ST^jk;_jvWe15)+smZxf~~F6y>{6@9j!^C|3aq)X(`HV)QWR4Q_Z1I7ndjy~x!)l%hHNqfx9W%<>-hE~(6HDztpAFJNVsLpbXyFNb_}G{yxUS<;qdk|`<4CUrK!ViK2MH0D=UNKCwm5`&1nK!EvS>hP_a<!L*MR-AhCcR|BiQte;lSA^<EAI(U)G<gV@)*ZV7964!yDq<ef($nQ@3)P5w6QbdW;(d>~>-{T0t1~Jv#5J~;ySPS#<l)L`0R8$cU4h}o8NlNS#Y#D#X~`N*;cU%Y=v>Rl<(Mj6KG3n?J7K1}LdIHv1f)gX;>j$lfzW#W!Idv80hw$hsD~zmN3y3PYXTkpLiNx#kq<x|>oK;XhmVHwZ5pFJeb@aeHEmZeHocaG&ZgF4vMc502!1;iYCeoxeC@QpE~6JK=;5EaE$s^BkULb)v7SVijeUicM0<%1lAeH+P^Z?AJn=`fl(1G#%={<`xC&IzrpYKF2J9OzxiZsAzWPJ1$b~1}&KOFmzJ#1%%~-jrhy4H!&4g4M3Ku}Z?Yb5a3=9BDxP4~w+c+jn%MG&v#$jV7;Pp~xleoh*5LT>OWe}$IosD<!JJF5&zRdkRAbkIiiyE(v&QHaq7aqG&Q$pSh$lDQ_J=BSffrO`jg^INDkqGUz)pptu%EBml(r5ipgE;>8Jf{rRT*~h`l!2)0XMqr`Ktq&N>9sw!R5(;F3L3z+iH%=dZwfKQpmQm%sJ<dn84ZM&Dj``#v=;4ik8Gl}nUE2HYEEEagWiQ8&3o^`C+YXZ_+7ZZ(Sl}!m|<)T_f~oGi2~CF<t_a0W@<^Zz&L`+@>7H?J(HroVn~O-ced5<<Jng2FidClNsX!0<4e&cZnNjEFb7L+D@n5l1nNqfii42cwT0_eRhm%R6B=fw&{L8kHpW`*kFW1}n%t(WgfGdQ*B>YcL-jO@Rk_01y}Y1zW0nS+wWTmPRqfS3%mL2)z=-SW*2Zr@-O8=YCNcdjwE;41v~*UDW(gL8^d=7E*N;ytm&W^dJ&k{`r`Q$#@pQUv!a=V-#BEJl+vhapR;V@~Ykgd8b5UDXCEi)Koo;1utkKP^Ozd!gRLXfatRRbPJLrGu>o1}aC_DXV)DInEqXZalg5%-tvT^`LZzmI&E!SCJ!_QVte;n%N$UCS_g<BHgXOcvTUz{@~>Wl=Qe3EkZxvsBd%0#7|T|3=*kSZTM&4}kuS&m9}fYjp$aNdk&-{`*O05Nml?Bqcd4#6!88>ef^1zk;=F!_b4OOn@`xo~K6=5s%NLM?U2pIbqGr;n~gGw(A?KFsMo6Xt#iv&q;gppV@SK!@LaBVFF{SPyvHzUFMOyZ8_EnPN)#DT9m1ght&BTf+6i1XebB$R)87`6fDFq@e<hhhg-SjkU>R_2C`c9QTgg>)wpDSGxEznvl=G7l+U5e*G`XXm|KRE_dzGNiwZmE^0euU%@2lJ)W6b;x@}eG_wM4a<j$Brki*w+(i(xll>$RCFZYK)<{+$)^avKSk64$p+W1ftd4hcSu5K;VrfUHO{I>Z6x3W}L{xBAuh6~)x(KxZi|{{a#ouAX=c+v;Qn{awY!%X|)D?eSQz&k;ktj4!*N(KJ5@<zdLy_~G&#DmjAUu{bDDEG3>SorG*+s9{#CK^@<R_f{x`At(&t!l|Sae6TbZ=k)7cn4!eSnyN2Vk%FURDUz@k>{*uUH{u8KPWWO}}*E$xN!fq-ftu>DU!JJny_?sLTN4-A_FmHwusU6KLxwhY`kY(`^PytgDHcjdq=s_0}}voVTS;=|0R$+FF}+`;3uwMOJxGU;+-g6@B-kdlD|=R?S`#acl;_XmnNB#ox%~?3NX`k`&GWKy~Bb`3}B(%{RwAr(p1nhIG!~iJ)3&LJu8xKG{=xrA!c=deR+MFGL-Tll1AHb|erTg?US!_WlHdDv_uCOC|$bK|1JMJt4IMxez9|^+gudXcFPB_=%(TZ`+*A#>Q4*P4NCK-Q&u_Y$FKkL|Ll75x-uwD^4)h_+$mD`@ILe)Z4ywxGA?B^`!<&E|fDCSy}dkt!>*Qvv&5wRac!<xP<-e2o?xEH$&v_jRrq+k6h#J4bG=nkK<HSR9Oc0voz`uaR984!%t6qU^ZwCNgghnCO0>TFy#L7rI*vGLV}m5*FCK`PRd!Ltm=`;^)pJDC~MDUtT{e9$)q8Mft#1=tF6)>!SY;`nBQrH2-pL}4Ca6wrAAx*5mGh9eowSk8_9qHPvUjOr%@jQXWk?<qcUbA)rP#>Khltn($)z&hy<>E6<)a53=|QqSZqBcYBnUm3kOIk@PcG>a!ThKByU-VO`#S=9a}HG*+EPBIKnVHVFd}iE|uf@3-!#@U@&J?P(4;OufTOp*Q<~yaIKL}h|}ein4_j`gXX+nIa<&H2=7`#H?Dv>7RdJi+L_qJwvJ;KP!&&Mv{i|4UOSGW@l$Y-!G{#Y++)e1_NZKtr&|Ny^zz%w(D-7bcIjg&edYoa{Ds_69`r^?ZK=W!E}gId*?!Yl;`J(`x~eSnSsMg1n(2mub-Ks*4IvCX+S^9w#Kgq|cD2x1!AC7rFAljtk)MuBc3Lm}T!sW~E*DtS{Wqbv7t{2%Z=fuD6KZR!<=3i3mFF{EBl#FmnhAdkn#{0Ear|ZKfL93>=D3@t(hv?C_U!i)nSYk;wq62pJ5;|re~|QXQ<rhJTt4m`f)EtTutp1|+Wu8=Rj2pKL|>}8iCAgx8mJ$;5IVS6Q{?<%Ak~*$`{WljpAag0I$*Uo9}n^#Q%1N96%Ju!N_BWHLk^F*+B+|Mh1pc-I!aK+f$ATcPIu~iPWSdYh!NYwqyL}UBGBNK0i3XL5`YCH2XFO76#SCB`M<W9>WoIR#8gnqnM)CzDo=)#`m#@PiaND>zcXxVf5dbNppu-t0#p*^eb8Q!(F*Vu&(#paX5YgSnH5w3Gzx--W3&bRq+p>5J8j{hw2<*A%ivm5qyBrK)w*1`V=XFX`%$dWIooJ9D9rkqNLVXv(Ndoi&{Gmt<nGyS6el~NOQuKMP;=KwPY*5%y5&?8fCp@`Fs@LsCzI&(0i(lJUZE=mq%kJjTau?UY^b4|q|Hxw1*oRh)iqJ}=jLw`=32oMPcmLygcYI>dNzl-7w@E8ErZTWRYh1k8d{gyH=p^yIg!yAr!k-)th&g3&&&g(sD|{P(D0MAQH2O86wO#@HYAQ2Tsa!WCFE?Vwd<>9eMIxUHgap%(^A+6L|A6!*wKKYwPcl=tV{&4JIKgdC1@2DT>ms+;pv{Yd%c$I?|-1PG!GQ|FZQg2-)3jPp=BWr)yoXPGazE6AIUMkh+jo~#^8k<J|pn>#pVK9Z5+l^|9nyjb9FT{CKo(uR181HCCy?9>d-f<vt%&V5H1bb&J>+!_}1O@=8*$afA0xL;*K$RIn`y2K>1rsBma5mno|aZTGBz>Ol^xheY&<8j!D*hSbZg%djM4K(uAl!o#0>|iJF@le3rAofeyH~L(EZ&+>UndExQlEtrIYVB%VDsVG~LRjtw|+6^ZKVLK#pm;r>;~86h2l3{(@SD_^Y+_x0Awk};^Ma;{BE_rzG{)u(2nuBc~c4%;Y4%G#yUE<J{Uc7NJnTGzLpcB4=z?Q<2#Nfb4;FUG9g-iVj~1=jC1O$uhS=Q;!hYtdN{;I3(VgR(|vU7|`sOKPOQp|%g5W<Kmg1S$(G50`l+)gE_ZxQXH-mB}k)9lU116?jC_UCR3G2QtM}E+0AiXq=lM=UV(2Ay6|B>}}O!hl)4@=KxF%GwTu$x9Dh`>T^<G-*o+ty(dG-l`$496ha3LnEWnDW-KG;10reK+;+;&4qy?o=W`y8`6Jsh?a|em>J45>FlpPf#t8nQS&)0>LHPdj&pCp6tt`k9GIsGXP!{zBWah(J)mh%nqLyQis-To`QPiszvqw$eSh;uO*^6vSJeVv$QO&0FL_Z9%fUcz3)Ul4tUicr3i7s?$r4ICvM|pw|LhwarsGO`W8_^Y1ziaDiBy71ZsQ1t^dn`w0^V`0<Id!^)U~4^Pun;3e8R{2|UJL3@L&gyeQZ9eEpQuWqdU<Ke;C+qQwM+{;1R-zTg4Z^+sJ{H2a2x^U_($7@6#*%cC>G#TMFN-J9X6ap$!(9u5}FZ;FWqa~MnHfoS@lz)z$iMEO&sgzOH$wIg<EZViKDhnQQ!<}e{2r5JZN(!`k;yBJXOuI8pf<5#-R22zmPIcaNre8zY6Z9?%LCyHeqh}4oUB<SQa2KGkUddl!!#5M*smLBx1i>Z_P*$oe;qJ6KVhm@*GP?heO-mpQ7prV1fJ;Q~?>ZsoSOrFc0fIoOtK!APEYgVGLsV+|q~Yr;XbHJRFQjJIaa%DYLcqxLPfm+m@S_O$bE(4EsE9Iz0y!XYHlVKt0aC7esjsp_>3U)L#P==X2Pa#eke!u2-#kd3{K%Pd6E|d}vR~wpi(esfxnvx1CmJAxhDvD0&oBBNgQ<!Kf6kL+@7LtFWV=2NauxY*6)0SWZJhjt-yZO`HAVQ`TMsYov3R1kX-7%-m-7!PFJn9~8Cp{j5M8IGZt7T8vegHr}#WiUl|HL>C2NGcC8a(6IEV-t0uvlqa`D04IP>4H&fvJEhW$&zn9mXZFh{MylJF?TRvmdQ3V|QL;VQfhst{K1(=M#ugX@htVJ}gm!7#zx)39(ZDj6xDMbRIe;B~gDe`gLocHuEDS_o5W_6gOIu<ivA$5lc1A9M7-FBDsN&0FbHo4DVVeKMkGwF=modnE;!GRFv{L58o-qXhPE$>Ll2Hk0*(UX>ml#t?gQ2B|$~|g82q`a&EZCs&91U-(>QOajvZta7F~Y#l==EX^ZRDq4vDL1+NAl6gG19y-jc>#lhoP^BlI-!@!`F<$LLH3;_(6h_N0vy+e!8qwJOY^4W8f0Wtw`L*2Fto$Fz(ee+Sr0VoH)PX?gouWCqktxLRU%>hY1{({j>`*zdVEjtO;Lq0BMWeuNaBgufSQx|1^rw-Jn<OH&)yV=&Clu1OvGjp#hlrkAqU0=4zh#(x73?CW}uGq-t5rFZ|3i&H|Rhq2k|jXdWy5M4cmn))9bo2YOb9@Xl55?Pwc9PdD2eVV~*#yj=0E90bjRVCUQ>K_*0mA+7B#g?P0nZd$7Kd@Oq2*bIw9c=tjroN0Lgv)*bKMZV<uBDj`jDVzXk4y`#$B?p*uHfM1{hBYKkUyL}rxpSJ|viYaBBzk;mnuvYDwKJOFl=mp7S>UMqsraC?Z8)>uO!aA8qZ5K#+0@PfzYZOi&vu`$zTk8+rurT`4xJ0>oMr2p;XH)PS?{Nx!|!(QvGXHA+x-01i!u!kXpY67GOWBxzRlyrm6k3Rl0PXGBYTVKJg?wU#{BqDUCQkpNo9I|<}w`4tL?`>u!QBv*z|`il%Ht@mw7|4&co3F?#VGerHU{g#(nUtnn$r!Z?S(AF~xbX^eWCJ0<DmP>7xwgKI)6XrmN$1K`AQYGWa~DnXvifTzqTZw9l|LSQ_5AP$DZ^e)}eW5-p50t3ZKHJ~#T&nJnsdi8H}v1S)4vaM}kTUi{ZR;EU97VcD!Rgn0+ZO2M&!es#VA252Ik7sGKt-}@&~SPJI?6WI-L7LRDl*u*eO2FwtX5qz1~5mfH=m_vEzrMAAH^b2`~7mVKldl}Jj!?}98PJ`i*J@WOn?Om+}V&J;Lq!;kN53-t{tCe_JobK#w3rKld=-u2x1Z2jc<NlaMPxAq(lu7djGCb^lyy`AEUKcTFlT)fKpMkX48}9Pr_&%%t!HzMUBap#5*MDj;Xsd)dciTOYEhhu#i|;wdvVe^_-z~QA#+sN<4<M(C<Va9ze4xIYE$7Mnk3~22fiV0~fKMsOY7JuY(W8O{Ucy@V^fld_!o}AkDi-z>h^FytO@ZXbN1K^WkqCD4m0-_6b1+i$gJ+8smqC9Yve0LagiB@1xTTRLt%&b5w}zEBTlXvi^FKZl)@7l!Kqkg`=^(~>YJg@V^krTtDX4^!PO##gzxU?6+j^ODEqJUvi^5)|VHxOmy(sJFKm2wih?z7Y7UdiSlBXd24<CB+!&@qVr87wG;kB!?#hOZ%X7QR617&`9UZ9`dnmOf3%9ILj;=^=*9!jxRBV4xwrvjAKn~hv<Cz(_5$d?Ao;tF+rm9|D^T~olQxlCpu2~A4Va0J7lCifr3EY|)jb9Q;s-k>kJ&m42BFm5Di-of^XjX|;>6MFV-xolhjQfAF@s2LJIyOz{e(`UoB-qS#P%FI#~q6v6&=(XEG5$#7js%r5T2B-~v;UHTG@^KA|+bPQeju?j@jZsk|<ha+U<iV(q0E!A<*T;VaG6i5Q-*<UJCAUrYOsZMbd6-5S@J+J<qpQ9EyPTqyPz2UMVPq=Nc#Wsrgp(VBZ!I7wNvGRt^XQp!$9=KmZ%l^<d73Nw|BshNSw!+Nq$9OXKhV@ouAaPV9agHqtQs%sEX^O)Y0L?FX~^aKLz6F*O*=U001PH3ZysM2ze{V!fN>$4(WLGM5-WRC0^h^KJl$Scsv>d1F93|pLNN4qQo}fNp-YV>SLJ8~L6*o$GIP0jv}qKNLMMM|-ZG79Fk))wX9|y>)z^C@?%2Qnf5EbU;4ik%RozqRXhHm2#mEWOG-hA;LY?J2Gq)LD&f9S0AfJ1OOjt^mQgTEM5W~IcG|)iuP&_0p31k(5-mTdHWqk+)5Agy?7F0q!SiXck9*qI{xtGn!Q4G~ozsE*2OcE~Zlyn+DMO^jGCXQlj=p)*g98nfw%WfeA9cyTs5o=oY3*udwvUKHqKp<eIZ-W$@`hffPNQv!m<WLCxz>^!ImsIEh+okj+8eM=^JPz1bop_d(+ots4mZHxTqoZ_F^$p+Zp>kST1NSj~S$4P~!#jZMJ9LpSC5q>%5$zL@NIs>}8^SnGa9N$rq^;>>`;%_CG|Ql5l8prKkPEwe&(b9QsJbb_JpsENaoB*lJ%H)3?-+79x|a*x#OYFG0Q2&!9)N&C9->N5IokkGLmONloKsM_N(LVmEZkj0BjdzH7Lm2X-cq-N00aT70W`R2Q*rAPc^%sdvNdbQ;`&pO=1o42A6Z`Y0SqYe7-yJ4h%p%ilE%j#CHWWq61bH)d+f913@eZ~OzEf-MJTtS0HD};B@iZ1hAN{V?3hQrJgX8SkHtYY!X{&F05FO8miN+}f_bqq2Rc+->5dg&TR0**T8Bk?7WK(D(Rx}H7gTt=6ZfyWDfz!j;_ex*pQ%22FAXo<U~zOXwLm(2GEk~dY$TU0dyIx(wB?2de+5hf9c+T!$L%)ad8{={HnhmQ?;QkNE1;2uFxLx-{)H+jp{qo+Q6AoO$VNWa2Yl@XXwd7gEOOH6sCPH;ypqi3x(gQUBPj5VEToW^qNo4$egif4jFJ{~em=YGnK%gAxM;}At0WvdIR7Y0e85x<yHLAFRE4=WkZdJfZnUC+b3_hwqwlA1c!tVVdl9@>H(DYr61Kc)$3U()AW*BWs<MaCBaSz0tvhKJlM)SlGPTC^*tiDXzHRa#c|P!O$b~<_icuF%H?^0QSHN;FGP%!K(r+=K_d25lg^W&c{LtVN%gZiL{kHtbk~xas{y<<^P!r8q8BwD0n1QutL5Uy_OEv!Q4miyL>NQk&SP81x4^&|b)=E&bg}vbN%fpD$wZKIHpnywr;fHi4lLO~^@{Pjf<2Wk;3U!=#I+FpS#3C(%W>A!Xj}7#+Az(~UtG0~#1G6?~hvZku&eO7K_q!h3v1>W6`aSKe(KR$rHsWs!N*1iIH9PBW1|b-`8wMm1W2{QHq}XFju5B2rhhrUP@RztcRyNC~N}5Yt`%bCj-WonoB81&v5=L|{z5g#GSVJH*`{2|YG9KZ{=B|1RBP`A#(@9soW7R^w6;LBVB3vyjs%!uO$2GWB>FIKC$scV#zd*~0bv=|V67Xqdugtu&Hr(nEK^3-EHA{`2JBbG|*7zkXGiazw$+VD?gIqy^ECf~iTCOV#{Zr?crp$yq3G(8mM9u)nLt~&EaKHWHLrml$qB4MNkjb6FRPJuZOCaFoe?1C8s(06MWe$!11@eP{+TU|xJ>|TF*fr-6LF-&NMOH192|Nf7b|$1}aBy;6oT*{aP$da}*@^~1G(e_kfH3%S6b)BC1S+CK4a$J4yXxx`+AT_48X~*m!y{5z!y)X*iK#UX_{oI0sr1yL4SGHiQfm&ecpO+|lvOFuVT(&vMn2Se_@u$Z3OPiPBq;)Fu1H8lJ0fC7Pdt%CKcxM;g0qvP=rOqAT}p?I!)483`UtZzuv?s&+YkTA&jqKxq@-Fi+QUT<%IQFg1p!Y@Pf8`)X`6+QxS%ah5{w-*9LsNKf?LzJ4CB4Q_u~GlZ3ZF*n&(_J+e`XPE6_<QiCPQQ{V0`xZXg8IFivfOU8VzWYAfVN!2xrCR1ptUbU+WthXAw<95hmZyua#7f*C5TSKz=)DiX3E@3`#TMNby`S}r1nXSHl{e!|u3cbfZF$QTu6W{SdOfA_r}wG=U`s|4CO7?eu3%}0`R!VA+YnG1|Q;I891Fi5erZo<XR{0+OWcDW1~x>Mq^NP<-sq3q_ov92_kS#wE?9=a(X9*gZc&?)}vWup<1cc2K})7WnRkn0#1On=V*meF75Qq`yr;DWXUpqb6Kfc$@{3`Cy2(j6ysg|Y|qs+}!jhJuu~<AFU%;_i6gw;*2p`gzQhZldmxC@)lqV7d`646;I7rrIXmmDeSmKp-mPCD3pkV=W!K$&0Tb*PLEz1OY)OobQY0ty0hpa&K_!ucNx4DJ>~BFj>*69Hn^BtUi2-+Lu5L`_X1P<E5c79Xo&q+@`!BgZb_3^jzDY+wobns1HR54LB5%4{_H6plv=E@;IqA;=3TdsogN(`P_^(UmLO%JN@r6s&>7Te}zPtvu#T3ngeh;K;j`7HqV8#Ro3TsznaAx^>465HxJ<EHlqvmQwyJ-Bz-JluiNP~`r%YomLnFrFJ?e~qIWM8il3<ok6{jQFka~>dIh>X#MYKzWK0cJ0GFE(R-nroSG{qF724tS?Y3ebscA#YBSbRL0Dh*3kyVguZaoteGn%5nnvma`u+~6@4$BW&f~tP2219Mr)vU#Y^y}%MT&)I>V11AIgi!hh@^*Uf&MQXjYQBGt9W5(SvF)a`CV{d56zsD0T9|nKb@1P3j>$PfoCjGA6ArQV;i+m6KtV$EIQ3XJHv>#afd!NuhTTbpp$ZB$1ubA@Lbl{nX8_&wd@ta96LxvQX@Q71n1<=_3uiwuL;EyQ_`bt9)O`TpLhB+XXdlvMz!A9*NeJi;cZPg+9Y##ieK<Q}9r?(o6jRa8M~K1Paf1%BUMtM2Zd!H{|FP;~X%~c2B+m<Z9mfP^{8kTRslS$(@ccvQhjyY;HnsS2h3MGD6Ec6)j{D>K=w^3RZf1c-;;T!+Wfqy|@*{DOCf*v3rWajQliZV-zJYFT3L=~$^FZoO-KuMf9JqbOCwKEvggk)J;Bd~d-*3cbDLVw!0e`Gf{gKkDX?)CwSulFS`Z26I;EU>xBEAfLgR*k3G}8)%|02;~(fH2)JAj3$Gn0D49kRI1?7#1!u+cU$9b+NV_aESc;W6xJBPd5_Vddh8-Q~eqs1Zuq&>0YA|3rPgV+#HrU+DZjMPUH2QVA!%XN8xVlJ^(Ny-k$|w<nQ^>3o7s#FeD+dE&xy*%0%hk&aYB*ob2qIUKkkhdy2)m|<tE5>n}Gd4lX?#enqlt#X@O-MA1b1Qk<XPV=hH-rJUcUhocSfJt)4CwtrXe$)21TKz<Ad8P;CGiU}I!2<|ODxQ^@CrKh#H=)bk0*Pa!6j4F;SaI;c?gpLkW`gjW?FWw7V^37tySfQcsd$t;qMB{oVuy7-Q7bOvR}|mezuCI^KzmfPfC+gT3lx3;;AFA;w{156uhEgbFhf#_8zqY87DTnh^5*i?Z1a-94j%EJL%(X3vbUN#_u2<vEe^mEG~%)g9fS1ajWInpkbb2_X7z&cJ~hf`MD_j4NG8l+EIYYqEu7CWBmqrxRBVurLeP!f4s3OGZ)WsZ{$<nlVc7$m;?z7!27y9#EthsQdK{V@{Q%o>^r|xP58RD1UiDa_oFH1v2=kc%w%P2CQ5?LR%a`UE^nzp)DXxUk3Jd70E)p+qjyywx5nT&TBwENN0ndmEm$D>us$^n|Wx{*8d=M1#$BBai^RuKhG2)m~fc12(904|*xoHNtt>M+BBN3BXCJFs(7BYjVdj@f&&>(uLFLZ4qd@e>YQlHi`X4C!Vg)!esYxt(Yax9aDZ|8qWZG@YF$`6{d!boPBNgC$KI3Q%?oWhpNYORNPkIkai6akdRL-W+kKGsT2vi+pEXwz6G>JPwQ83*Al=H16NPZ8i}UelKzK8zeuq42+jj*1)QK&7u`ka<Th6IuwB*#Y0e$4hO~ex<!~P!S+EFgSrBk2_MH2Q$q(j_}|$QMe*ZVIIG|6PJvbyaa_#T{EZ`Z|{j`vY|gGr^;I_5K^qgdJD{wN*0Gw0s5A@z~VrUpPnTu^vbV^&;6Mc{e(zq1#@n@8zSlP*(?Yd7p-Jv$v^heAoTF2VMYjX1CHS0buiHGJ1hS<CAz-j7b9`VMZ6d0z_P=Bxl4rNVqRL1lIqD#pySTWZ9mVsC1kO+#_zdL5_feKdvVSk{daaa$Q_h7s|2F;ax>O)17i^37`O_O^<X3b{JbG!^}z4x0}+DRLD*sW<07vk&cy!1Zcs~&L%K3Qn~GPPXCXZxn`o}cVG9p{1zKwC8{tYj1H66qRo{k<TqpJ!o=`~Pw>X$$a3}Wr)zK)Iks*wI#{DlRP#&x1MAcQPsHv5Of&r^B29eE}t;uAnH*3jj+3tjNm(j-UO-PTjgx?O0{`77AtC49EuPH6UZ@bYR{z1#$Y>!0&y#-C(WStBiI`7lQ5KEpXx?;*?ZwRXbYf|JApCP%F?1%ru6uLV)s7PmH4pqCoYk>cB&e`U`jQCTS=;8dYMPbnHJhEZB%#~*`v<0J4g_EDw+ffY2gy(40H^~#v!G1(mdc`Q2oD==OKI%LnHZ1{Fn8);q5JkBIRgN#2r1k)3c(ar2Mv(eX|MGIre0~eLv;z~oX%zf1%5GRcW_RlVL=Zv=2s$%9hN`jtfEW#)zQ#xAPcGJj3foHCDK1Ocxex#y_>P3sU3-N9iF(}tN^@AM0bAGe9es2|>=Kx_6zt(`yWEz$A<&5yxcnYuxY<`HM|x6bZJ;rxf$LhL3ld&qT2jgR-8bmS2k<&v*o>WUJ7{LKrJnN<!}L6Tv}jir>+0XM+>8Y4ZU98cwj9JXNk<Nf(JJ1WU*2Lt3CeF?tig-Rt}NicM(0i549<+B&{Mpn?zTqVu=w)z5fy%lLQg&GbQqXx0`R%Nc-e+`sbber`>9W-P!3KPe>)0YT~v!6eiZT&KUdipR8h82$rim|MI#qJr}n|N(5LS$+wGZ6i5)w*pK4@%y-MxefISe<+mcf@s^Up2_ST*@kMbhXw!q48;2Gl$He@%_kAS^1)liZ+h1VEv^q64CllCvgm1P9gH@)<wt6zny$M4`7{ss<?yY&rFNm#(cm1NlK8}lTN+OV%Z*rka>NJ0)oc@>X@2Lwh=l0dt)sx!%?JnSv$)b5Bq*n#U1e|RqES!~$Hrrkmh%d*Ez=dNI>wCr`VEhEG><>mG=4!jijep)y`RNDP~#Qv~2XA)JJbcHCj*!T4TWTbeP-QO`fJq}zWF3QvT6;|MH@@5A^dr@y`w6o4iFxLTzle%}Dkcmcu3vC*Fe8r<7P!q{glq)Mng(U-hNx<OIb7I;=*beE>#99A-1>40l!KDfw*O!z=_F;@JkPQHjM<P~DdRG^2nzO_?k8-kneNIV{coQlMR<=Yj(lAD<ISuk!g?_Vjs-(7^sEwY(El=gE=4LEcyQoS7wKpQzG~mRphV?sd6r|Rpj!``XSfC6fY66NCT5Btuaee{qQ(p~td-{5sh>ANXi*>$cqiHE;I?KtvIfCopGG8-wZe=kNh9*pK9<Cqd(FHO?i4#|8kSiRM1|#H^;v-$#euw}evFWxdc{Lj5)a3}pys%g+IuzR<{hfqH-3AG-Dn!mGG%aRs@=e)kU~Vta{&PZ)gSxf@+4UyRyNVW`iRoO0Gh<x3V*CD?88&#ySE@S*@7u4>=#r0#-zfuF9~E&|g)oeAsH-UEQievKOA7yEJeV*kpwq+JZp|?~!HM?X*Dp>3jE7YY=I(DLa#Wzb2I2FTjgpRoV9Pp)*;P1lS1S$!mGoTa13c^luJ^nVG?HG3`)lK7KS=6Q>1e$uTdCoU$CZ<NejuV9ltSA_CHdmhZyAkcJr87_+zfsdfcQbTL7t%MsO{9N*w+)TjSv7;fdK$NL00tqtQ}K;klvU-vHq=cBA^nT`u3|3QlBiOzftPGMK7R$Hyf)Il^cq+*!1}*8`j9DmTlb@L`hm4I7tQ*Wzj9z)!gxHA%X4Zh?W7UKJv0p`j8m-*l%Niaud3#(;C8^+npy%=lQc5#st+9g`x`u%$>^JDAiDd4~%+3{g3M@Cb|U~Ur)t7$+H8cjc=*=0iH1hVA}h5Zo!?_#5n$d2h9`W)6X=L@MxjJvyGbWh+JD#e4>ja`VfRQNXuHZ4Mr6v3;EWu)ybIk&O?VnvF5CqHPk)12`O1;=u~3Z6*KoKOxJ!x8Ta!kpyGi9yv|bs)ZOGZZ2Ts*6y%74I6E;}UUQHXVwLA0j7lOLn362s4_0yrte;khJ??q!MO`*TFa!o{Rb4Z4h;0yKV7{y2cnH={FiK{dEP==5)5r|+{+cN(0o9IRgAwpHRJ)Z9p+#4AKZNl>gIK`cdrKn4Y)VeeM$Jnw5vl5fS_*Mjb&Pj8wj7dnAglbo0a1CQGKnecTmEiry+Hf7JNIZS;-Ph<DA890mNl$a<k5?&`Rp&0v^z8G90aV)C_tBf&#z6BbDoC4zl6P-<Y$L$*jOCihg<+{)g{=XfF#1KVKA)CD3gmuJ6@C*&XR?S!lCkE3k7V#Y*cnUhsRMV%Ob%UahfHN0olE_Knh26ju(fmUJOdSy5Uk%-CH6{J861AW1sipYw$rC^)V_TC(ykriW$SiBiusASmYt#eG27<`|a)2$}t3N+qf@7>{{hK&Vl=As_n2x*~D~ct|YqwQiVbNhr#rXW`G7#TM0kpapJeF|B%=m2pk`rNtdd-{}0P;srP)cH^U38-OnP@51PgkTex%pgZ|S4vRzW7XVfj+FTs2(vaD`{To>V(hcozgA?@<Zbg)TcaIiX>G3i!?@S5MwRvqlL1y-q(HJm$gE{HEeg*BVMO|dh~kcNP~Uo+GwhRCfXC7fqPS9iF1nxv?LaEl&myX#CxSfq#7%rQnEynC>pkMd$itc;D7^y%Lui*m3ik1`7^Fi7==8neMXuu~FuF6#qaU8MC2h?ccH5=NqFMDG$*Dqb}CTjD2Ug=z>yx{z1DxHx~e9&z<e6VTD%OJ*$3)50NLC?cO}yh{L=+<=&mfYo@(ydP0rQL;uw&qr0>hCf9Bd8Z`4*IRjU!;!tH49+_7K4r%w8TpX?Zui!VLB=$Mk7PR}uIp9$6Wr7l@$EViKR6mDHY!$xT=e`PXIappMOhEYf9@T?sR%Te6SAYE;w_yoJG{ts!e;Rf{M{;H24vwUk}?v$Mq2&LY0NceU}wMjZS|Y#fUeJIs#|nfoT_3_Kk9?s?8SH40tK6?OGvi1VuQ-;C<wovOH`1-$WfvW#!j7HxJHRwl<f=srJm1qn++vIF&(EpyIVMAQhT|0KTq^zHwgqQm#=}=YLzd~Co5W~BOx~_2imyX?kPORT*s5Ic2s0fSt?EK?bILMfbg>EM4)V<z=4FRC?NNs^NS$Owg)aLAn~0T_7lD1%TzYt1u3al0TtE?amBIMWh88QVqc(3ttt$9tn=i?IgQ^MBy42vEx2<XpvH)FA);S%GujLOzuEod*XrZ*L2d(qU@WhaQT>LYTEy>GBG?rRH9uT+CA+ix_hZ@W*ftv5PuC=skr0~@q=(dKA9Jtenm-8g5Vo<r@u&x&D6jUIYIPjBVb!>iJ5rs>Xf8()eQJY)AjNE|9k}h7|E5BfU4!|>bjuFDf5Y>D>t*h;k1ThV4PCg<o($ZY#m$X{gb1{?%*|1TX9h@P?U9uXEX-)f@R!sOoTVqKehEa23m1d7h0h;eF3HIHM;WJzQwV~5L|c3rg~AH(5UuUbx2#l(O`{i<dDqzfhG9=fJs_QShOjkQ9I@MuH{c4%yj%*MSH*7OC}>02n-Dn_`65SUi8uvHm-=ga3?5ri<#j`vSy2KvjMtxoBCcLIzw|iZr1+g-`2BZN8s4|TE*6i<XK(+R^*HaR)abf?$xTe~a<ZTXQu|-;q->GG1HXEOeb>IeW_W9o=sGn$`m=3Eo04kd_@t#{9XdpK5Z=+1=leLOI?+5)@<gVhzAq!Gaw}=Y_S1UC(hmxdCFhu3=t?nGOR*7Ivab<XSeJSzN8xZGce49n$fa0H%;aA&TOM)zSd(s7RO^{sY?42sxXZyb{%VjYR+9dbK`?^qeD_tnXr}z@AvPE=dIo-z*@Pz^{MkkJAzOa6Cp8sgbOqX8>BO*)49Vl*+XqUf8(d5pfQc86GbrRfWhlNPbNNxAB1vrh(`*!A=1$s|1-j&|D#J0tXQkfxpb@YkVJ{|Jf|{2fBkvl3#<E>-RTh`#ucj1c6t;8tVt@U(A{y@RdqQYL0*V9q2c?a=Q1i&^ri=^T%5<1_vjTA^hLtEZ`ytg<|1<!7ON1`9LoS$q4YozG(+0~;_><KSPXJvd(H*mx7K++p3LVQ`H1z71>8r(9j(CxEJ}723ji7P8)=q$xYNZZSfSx~S;4j<n(Y=oS#{Sio3aP=MpZt7{d4!UBu<y?jid%hi-@MMlB4npVdlpUY2wvQ6J0wH%J3#89cM|6egQRQP8=zW?Qz;|lvsiXACvILWVN~ZCu`rwc00?58G{&>UBYMRfrMDRg%5I2b5F(5KP{%grxm+L-twNh#krw{#ToSGZC6r3CKMW?dCgK9&`^rw=gbI*HCS=6GnBFw9zkqf|rmmdl?Hu@ehi)4O4O-qfN2xGk9a+1-L3cw0$*$T|*t*TYM0y<M=xBTO`A}?PO6)B1R@_@cJ5gj2=im$lLHZQO^!<ofZAbL{tfJr{&~681?Mx&~GH@BD-k8$V>~%MWjE8J+9B<rGNf7{x0w)B88qk(kX)Ke-c|-$VnUK=D;ObS&$j2l4TugRBup$Eo-WPJQJRT9Wk~>EOIg$mk>4cs*1>#`5hm-Z`U0tWBS=e0II*19$qCXpVaCaSD0OHv1kiafq-9fW!&uKk(_i7ip=CiwT5S4evk0hkUM(`hncTtJHq!@x97EU=N#X7-^9;*ir=H!v;(YegZvYNJmxgzeQ!WE^tqtg#fCxks?5uHzgA;Ms_LOFDWo>&r+dGPHGrD6lt+ib3|<5Ru&8_PDJcsbd3R>Una))Xocw3h^M@ej=Ja|)M#LZ7rce}Jffg-ZQ79hL2#Obo3aZha{rJs{ybP?=(RNdE~tSl>T%ecgycknEb---KThKCuDL6bTOMCo$dw@KYjHmT)+LMi~DG(@%|ykvT$nQrdo4kudjge|<XR^H!oUmXtzn$bhDXzSM9$Y2~~vH8s8xs>3#g&i7qs;9T)Cdwj+qLWh!L+MxQAcq$yW0lK>V{9-R#U<73WW-SwT!CnB9fF$H1x18~&=)L~5P9#-C#zu5!hI^ES=N1>Z<s&Xo6yMBRmEln-EhSo#9zrTiW5~6f$1vT}t65$jT0mABt{TZ^37H9Ex?ZcMC7u;k^LshQhN`3gkaPO`1#k{qrV;rSvt`Zna`+-XFTDwGjz%7yAaN>QY^3L3E1@o(U;_-wtd|VlvI&CJA}0v4$o0rlS8{WC{0MaeQk<(&ip4XvB41QPKag}9YpsJ{$9m@%lWg}hB=#xqG|*<^g5^t((-3qmEJRicPc#lje&VE#dhVG$X2mbyiG+=^xwy0;84Pa%F`^}jWdLAMs-*{aXJ{ZIZ?i4gsz5R}+ubQ`P!0ciZ6&o)$01difZJDtg@G+vYav{p+jewGKnxtcA+*WZLx_j;DK8%^wg$*nLW2aP``Kk#Z$zd-ecYnnYE=8Wjm!gS@+f3!o*kI^<RCy!l;gxQW=K@KWyYT+wDCp8?eha#;m7?Nkj$=8-h2L*)$|z{5tuyMUg$OACp@AZ@iU79B^+Dx3@TUg&K&=#*=6OY&%D*Ve5XnAb?~=Qf3n6Pf;4r@j#6w|&BfFj6R;7Hi6v;n(=ef;!T#{s6=OWOplfBeqE$hkcGD4SDFwr65HEw=chC%Q<JXXspqzKZk@@h(U-1~0jcFtO{PD5}I*%?Jy5#<?2JGdD&Vu>U_w;QwR>u2TgMhq@v-h7ZxHeMFzF$WkjqZP`lv#-(qytC)o>HU<5bqwV5~-2HL@Bb&u<G1Yjn^G~jYv@eL+tY)66p(lLq{Wv-hQWhNF`uO=037OjEaRja)`z9p>$?6I^=6^b?x@`P=Fjyg0Q~S*6<%z>~@0L$-3Mo=?baRj>nU#0OtBOHgxUIo;PV}tm`tv?1L17`p~S@B{l^v?U0|@^lCVfhKD7JUJ!OzVmM3BA@*=Xr+qaYW!wU8(yLo|1h1^X62=uH#ziqN2Pj6sP(Fno)PrkfsI{Og<9CUw+#O)WM!H_+iG7X!9;}ihnZlQf#WQPEN3rfM&pCkhBgIL&oSQJsmNt&YN($Y@Ew5e;&{$XQ%m*Y5Ke>TiDZV18f-0tL5M|tPBYrrmgR<9m3`O>xAGg%^1%pObiQn~pd{+aoB?D|y4FGiW{BYOSY<8a6s*~+4av;EYIY92Ro!=o2(WaG`74lb=dI6;tODm8}O?kXDmPN3Zp1vC3tctA~p=REriX9aJ-K5*3F7C2n?;;@zde$@8)|~;YL`)VSKu|-_`BuH9f=oFLnE~{>Bp)g0d5n~BrJgK+{v(!B$KZSr0ruDHs_X=ZK?-YKHs|v2$uW0<o^etS&7_OfC73WSyG%p?eZ;p-mqzs&6()!@W`=YUuA6yyMfVr#TN;tPQiwWhFG1-S`;eAB$-7LnXsWjlD_PXF-jr>%P;B~ENR)V%8>s24D|hZUDJ4l(uMgx+oNTy=d*UD*AX@9uVh6I|C%}U_!7RsQ7`zzZu`u!eAcz<4AAi{l4?tyW*N}u*ahGX2yKj~c==9p2XTiIYm;}AaR69_i-&-rT2p{5xaYaI<?ww3YoqA0;v};76fZ?1*-ldjkwk6Bzc<GfH5ZiL`6m@lp4<x#G$GkZnLrq!-dF1)BbtytsTTa8NnKbnn+K8S#kX~vNL(Wle<h2M?N#$HeT<nf)eX>%Lfle6tponZ)JBT#t;h5$5io6S2v_2F$yF1BCXSP9nnkEP{6eo+Xsh7)kD2I)go~`Cio?1$`^E!+nCiA(Cu8#ilJum}-k6+4Gq@DO3>RNhUG?^r-gxu>OHI@t&(U=T%-<ni=bTHu`Rg|YVJpo`-bIN#_zjZrnRowM!ZK=l`j&@p&>0SZF*(obEw<U^S6H`^8rI}67gGT7W)=-^G4etD>^-n>V$xa(s_3e)CXqgc0%(6@}F&`&70fpw7$_@PV?U9{-|GkgX(XAqfP?&r98X;n~sg~ik^qG_L98Po(#pvyU9XW<g1Jh$k)W9u6Y-%~yQVi<oy^pRB6_*DMK}4g@ev!XZCosEQaxy+CtT!gNpwbj_tn~^-eJ*xM{agh!cD6l?u(osU6_$Wyy0pbNpYweBbRpV+Z-WxxbfyGY_5I_V!UwGt3t4nWg0K(<Yr3OSF%kQ0_1FrxYUKA#LTI9}+M{QIG*upUI-GX#Ihq)<jwSTk-k)uw2ghrcW#(G3Ku1XkA<)n|6wQqPAT8nwc~R^<8vjD+eSdF6G?5c4b6DFPbC9bGib)kfIl=#Tf#^o$@Tb?_a6_Yizy;~LZvAtu2_H%8<4?-)r@SJzmgI&}03gsf(pl*{$kI=7^05MUo1F5;S4uR&B~CP&@yV@k5>S%74E6h!3woI&;t|9)nbjLTfrQf2;|~n&z=8nVoS#0I1S$ddCDtm&TT|eik3JjtZ~E4_^BRYcC8V$mD+gU6D74TqerJ6;KEb|yj3=U-WP;gNXnixTRB_t=>|xSnh+&ghW)0Qq`lXSH$9mjdf6vw)pQbbbGt{wSnPWCW8ZRG%jdt~l_!iyu^@y|RIIEeN*J9#H$wiS@-QlK3O6p$-OYotIoLLN<MVkh_Ga*t$Z<}6WGXUy+A{O^3Ra{<|V-W*atBvy?8XyJ9$0LX5+56K7$5Bjlbf9F?ihg%D;e6HqBYTcdGog^Z#9HCY@H5fh`awrdn6qUum-n7~9HSx?>Apu*Osh0S5ZWe?_j}hJ)zE||edcGD8I)6>>jO1h`wrMrXs+IQa)pgoE>A)I036>sirVMn72jKg_jLx01PRYwX3_{tT0Dyrdc8|FTIE6$f3C~zmzP_TpZ?v-g$PhXH9Wb>6KAf!OZi{`If6e-8eO$8*K`Mcb^H`0K-0GkTJuSi>sVWcPTOek0J0=YhRd+s=O!;MYA=|%ziI<DH2}lwip7dKyD>qlD-P^c-s#`}=BSX8vfqrox~^@tr93<R{T)6}`({S%$y53q11<+#(NV~lk8nr{$^<N5UB_>tXthiY8Vuv+1n6uIh`Vief%W?6T3|V%A6{n=kP%3Z%J+b8LCuLHkK6H;L=!A2YVOs&<Z^d1KI2sxbVlS8NnuTX5S_4@oFETyTq({6G7U)!5?-lsG1PfNaG^pnR3l?x%$G|y4K#@}f|HW}Ci7c7Of<S#kL#7OKeD%x#h67zo6Z;RyrWdHNQ@Vg>bQ?0W`EonfV<x~J^`@Uy^g+<J(kFdh|n(+$*vhbdLv=JX}qmxheKZS3=LPAzop`|!+<7L5_hA<?#xk+H`cBn;Sdm}E#iC*F3Ih?J4Q<vD|7#xV0}e$Q0-Soh<gK1Ub6rnz43(I2Qr=z;gn8KjnJ}-U_Oomde2+E3c3JB&o$q%-~fEDaWgIV+gu*>ffAg_GrAZ-3@78DXtV{dOt-<+O;hD}{zgo!vqXG30<1?FN%{lucm+BZVX$hCep~=d1#(DjJM95O4srgo({2ser7$ZX#87f61m~>YbSB%^ZQCDZ1fY03v*ruVW_B~Mgxt8w)p@8S>NA69i==W!l7veAT(txVB{&9>^T=8(Upe)$!keh-CKL=Ik?x7q-SfPVLToGK*q6Yl2Zk<(7&aYeejOJArUr(7BO+^lpcWXqG4vHO*I7dT`Sf6BJtxz&STEAhAcp%H+re%ori{AS=}<r1A}Ebdd|BKbqX0Ns=Mcv4h0o&{m>Y$c(B)_e%sBZT7qyql;7S6b$y{<3@t6&K9_gX1Hv-2sD<}I{25+{??9GW!T11vaUR@@Hznw@VeDWv-^o4LI7Mp~Y$qt3%QqTv6bO_VOg<Xs(i_zK^>2og5{*c&wNlj2_i{7XAr2WYq_N*Z%<p{I3tQI{g4&~6mw+|O%F<H!xDobhsISr{$FCb9H?Nm%?%cZ<7%=xdI9rc%4E<d){fWs4PKSA#Ag!^j5Pa78G6u)Rem(9XH{_aQ%&^+Q@YZ4HmCKEh4{bZQI2p9_Z>WfYOFBT6NOUZU*5?vtxiLIErHW@1u|A|$Sgc63aFA%_HA-yBdRQL8CKt{w^*4S-WsctBVDsu9!FItnxc!tDX`>&8sm1%+pa-=Ve+!wMw!D1<eLLxF*n|jZ9kIoO#H1#iO5p4m6o=l6o)lm4jAosW^5lJ49>x}E-<ZB4&Q6<H-K%zT_ODM~+U>QOKAA>i}Lf{vVcnAb`#)ZM0j4GyrK7SNQkS(~(38pQRF80u-6>GmJWd*FfUP<td2VIuO)F8*u<=0$i>gER}MXU#+l*upB08wTE;a(d7A24-{ohi~(UF#Kg3~FXHS~!Mkk+QC5an>RVcXLNW2oU9`lm&S(-Sl>@*VH~hZ=+AkLKqKX`y@oS8UHthUv2t(0(v|r0tpBDK1uP;qzzAbZJUIWmzs$Z;7}T|ONz-Mnn-*Eu7&*Aq<x78Bsk4iF)V`Qrzpd;he&ddf$IhHGo1Stzs@9M$@6g=eDV`F#G$gE5afW$uChrEsd%<m7}`L&H#$(n#aM^#7~>5$tV_n2Uif5*ySfHI6*$5{CC_7mw?SI6?XshS*S(5Qwa;3GfR&B6xKvg!d;;|iS56}XD({^lFHxD5Y%?J}s|l(%#l4?b`PqZ!K7XQ(U6zSoUS|(Jd^i!sN;6WbUkc86eT*oxE+I{flOsXsLm?2YY#!R66=C&WkG!5MH<vRB_;%M%39p{&T|GkN+e=HO&`^=(0r~E!6|5&#Gw}xulIY3y5k2u)xrr~SHdf+}f3IT26<=zgHq3Bv^i5fjG3^@!{s$B&R6m7qeLm0N7ios`*$f?+CEhZF8MV<(A=>3kWTPKy+=77pi}9%!Ao8RzEarDxX<phYJ-T6_t|X(b?Ah20Y}50GN@;Qw3yZ>9QeAlpGi7ZamI;eMR%&kRIa45X2chm@&-u!5NkS*PQ1P6>G+qRJC*2-03@N|D$PmE7e-1imN+NKBAjdf$fZ&VrUl#wl4^K>U83q4qoQrt;pRlAS#{X<gxy;5+{wbw4L<g{S0%!$G7L%RnfdJ_qy!R{;v!SeQ15?4ZnX!FV{a<8Y1Z{hd(f+%{4;qyJPVwZw=cHG**E(Hnr)eq(6x@mL@<=Fn9ACt=^q2(sw8tjEwz@ScG|7V(fx&b(I^nDsy5^_<>!IMKMU7BsWN181U3U}KpdeITW(qKP;zuV-hd(8TJvq;Yp$IMAiLM}F>Oy}RGu>DmVIe0N;Q}|&34mUcYRwsJ`c667ez3uI6Icdy%fKLS5kr#Yvk~Ua)R-Hr=~O;I*F%JzSL06v4sA45A?X$QNH3d?7LA=L7!v&#uf_lj>3b>lq)kh%nU5KCw?P8$OV$;lO$V_nCv`9+d}|!+iTKwgNDsbEnE369&s8EWq1>63+v8D8fToIRTSh1*E1y|7U>>e4NR_E1!~#bHEB{bQ>R*S*HE0@N%Cqu9_EM^3<A%WSW$uTRm}m+KmLoj~rv>K_@fmRKYx6-?tH7L~y`&!AMS*5p<#dfrvPyMgC@zxeXF%LVY^zxIoS!Ku-qusV5F3$n@!(yG$3IYDlV&LUMeAIfUlhL#rtkI5MJC2jW2|ouL3SIu65fDfT+d?(Sm>O&e#(2JRl9R6{Wx|CcCviJQ(|fc?huu6(Y})bVwL>U9Gqi`YlsZrQ)AHQ$;z`!FkHB3yN_%0(lkXxx5jPsJb2%7<-9xlne1CR`dpdq9~FE7%ZE`DU&#26lXfNY!9O@KJlE(if$=>~eZsGG+hEFq#_Xq6Kn}lZX<AGicR;HT%i<K=A3%$M5D^-PolT)|mlVC&Y00PvBAtNZ=vv-IaKYw-sjnXdMgUb}Lo`3VyYI`Y090lKlI^98gt{8j>TqRmtTJ~@aWP*|$uEgVKrvRFFh_<!C9GGTHHg$n^G~BdxGtbbx-Bm?LbCeT#v+UblgA)oq^P{0(Sd9TJsPTQc~%c??h8{3ErGsY(2O*mK7tKl6Li5M@Xf+5l-P^GoaB&;0MSpj01%jVCe(}Kpy=Nu`wRn2whuMBrpdPk5UlVoG^iEn3ybWOA0tg?NXPhVMVv<jAP~+`hLTO8@=I}CUGai?tlwBO%ww9oK@CE&d$<gLB-M2Qhaa#S9(G(|*{zTKD|vA^aKa~m#EeRuiey5wqD{IHoWXM!btzy2@SRh=n;Q${H162maZDa7>Q|_|wm3*689Hqi*%{bTcY~*QC(?M93>XtZZ$^#SHedMxdA!N<{p*nZXp8DYBa#GR1_7OO{B!2Bl@)J(^Sbm%Bf;X(=RtFUq`|sPkrn~86Ric;azLXquQUUQp|}*y+WKapVBwKH{;1%LHt+buHuKJ*8gohThI^&W*rh5p{#p#9S4gzCL|AC8%wg(LS8lt8!+G)wR=ewuqVZdw>bJlP!oMf#%0Qn<TJ#Rc*ilQ3qs6={N5}GTMX=2uFjopaO8{fz;dTR=5-g%O)viBn5dcvF=>~cVtbx+1){zCOa)S==TSIUsmZ$Bt(8;s!X+CO<fF`y-HIT97B6^Ur7+Sz;PgLq)+NQ7JBHON=e?n@a_egS0sK7KCR2x7|A*ody5q<~9zl_j~vKaA=L3in-sqc)6Xv{IfKQoRPIsFyOlYT!*nWn~H!0f|r<xWNzWRi;EvS=RgnagPhyzD$Y^Xj~91k=rwc@h~W$;3n>;V#S}1jfMOQ|V0Q0woy1qqqf%*hB00e_KnQPnI(Aw3RbI8+?4DcM<oc=GO=I%VTZ{ce81&x)+#O)sTwa0~~wJ@C!UAiA?I)$^{DK>bLsHZdMKT1o?WlT7?GAE1m3mo5WWo+3OimQW>(CpRt5|Sb#0oxge-s^A9760hltByA|qtfrr7zU81f!4l~;Qfybi7v@Hc&hu7A%Us$4sfwjXEEpSLO_%mH^54(&r)i;0tXjd9L+eN1#Z1r>|Qu}7%6|Upgscs_7My4!Yc|+nr8Z^-xtXm$Du5r_t*K2qWK9W+&K_%CfRn($#Eh(Zg;jiNcm%4y<r|3PJbAxzTV9)iF43n^gMDh(8i{2}#Wv#RLPAzw4LKQm&v}w+mPwHuz3#Q@WFr#8^d{EM4L1ORe50B*U<=0yM4Dg<O)<ba~fF`_>0*|SrN3m4kB||Jwt`8bT$@x(EH7mN5OI-ufHl&ZNEsx8J5ZryxUSS>gvZKkJT(R&>AY)5%#vgZWHW5#WH53DaNRd9sFA|e$q>UON>P1Q&g-u7yY5FuX>!eC@lyk-E6Ys&@L@ac|ODk{4N{(5uP}C-;$As1^rEijMi$rmBjtZ{vdA&sB+sg5QMl@8I(;oO1%!`5L*>2V`7C8GZQiB@|_8u4`SeP*IMnEF?9b>_xD}np_iTk*eDG!TmgpU<J1(%wpXYlq?aDHVFVvg`#>#Z%s_SNs%?El+?wC962A<&mzYB=&x2C~^RZ<bS_Qud@ud&)<O=olzGl~gF!b=N!86INY{?p5}L4)0uX$U8Kff;4imuq5#(vvI)sj=14s;6p~8UKe(*Cu@ODi_iu%e!dKcAb|paNP2`Qc~_!v_CUMB`3{*N8%g>LRJZ>YI1?oR4VT_(tc>G&vO5_VWk-kBMVEQSejR2Lsoux&dky1vlyBmBo3`?|Nz*tJiiCXf5Bm<-vei@@0hKlWh{OPC;wx;4Unt8btp&YtA$@X~8M-P1JZ6ay#cixW0ww^pIsvAL<jiEj3sIls0fr0?LlOWK47>pzL0H(;;I*mf|J+4X#THNaV6L6pX26#Jt9b}n*@Ow~MP5ApgK7T0L2+1<u!E5+FL%9TC{I6bFpt<*bgw2iNxY;;g2dT1RgcWjw6B>Y@n2&Lj$l(<Ygk2da^IjkIbqHjMpTtOe(YAtHM+cTN<`!|2Q%ha4xNW`M%p3t0XwdWYbNq03t8p_jxJ|xxtyrYg#myKe+bbqdgqQf!zkO%==rrlQ?uI!Gp!6$f+L)b9MA)IQcVmwtMU8NTQU&@3cA}f;Jl$rZK!?p{*K>ke+LawAM>t-7I!oZhu*H6!Z#miIO%;dmNiWMa29xu!9<E@NC$J?*5)6e_HDSZOfBWu#nKc<x4*R$45fjk&Vo!sbsdpCXxkG%4oT2`%jjGi5T99n2jlBCc<$AM9X2H)uQ+dC+zG~P(jq59G#eig?qdpIxZp&r`aNHf#k7ylqh^{<>0A@y=ZTP_UQ%6?>0hGOs_@oV<ZD*Y$Y4#yZ{CJ;4ogX_7~Kh8wH|m_Or18DD{4OTJUZn@y~ivS4K*xzg;?U>ouA|Qs~CX#<m1g{U+q*N?_aah0ut8aw4RU8itn+ex^^ocJt~QP#$RAEdxlTt$9+}$b;<)`W0<hKJETSt30|=D7^h)Zfy#ZV!i(J51x(<sJL68|Txv<A<{w%Lf>diAB?9<R#dUS6bVYV`ll+*uV*S84t%5~ycJ<>Wc)T1CAXAQwI2WW@IpOH<Bx+t<pe&Plk-2AOBJS)xE^!4LEDe+C{x9ZZ!QPq@FVB2P8y|Re64!r2_<bs3N}VpDVZ1`lFk1|hbnY*SW76F+(1dug3~2SihbNqeW%G6W0YiATUS#-Zp42<Ph*kP^18V=hil)=%Vu|U@<?U6*_}=Ygbd1gHTL(rwFFejBr2iuVLWVUYo-cGSRCaZ88qpowfar@=#9NqW^Unus2ct|H#c^*IsoSJxsw5bMTo@Z`3ptb|8}Q^d@yaEIaV9O6iNPv7=U|&T21XH`Qp5x=(_GlP#61)NR^&LMJK3!n2Siop`Zs7u%mA_*IeUU<eB?BOK~)hJ2t0+I;*?_2TeeIMKTsN4lItzLvaSkHG3%$Q94eBBv#MmRs8NXfr3iHUfbFWPNP&(6Kdy+*ftMZWcREKRmfs;=E<Q^l<p5B`Nfolsb!IT#1qr-^de;SS5Bo+l8RCy?P*)U1aVlj9Lk5ds-=eWVUH4!l@8u}~gv&7=N%qI2oh%`6;AefHl(a~9Zv(cLc8n!p4u<5hcG#UYY#&|;0xg|(ES692*2{lR`4zAvABKV?q@ne2_i7qs(4-t+cgy%D2*yst<f{$?-X<a74`4M<Q(Wg3V25L2j6f>^OnRK4^5?vuo;gd-3RI5_m{VSoJa!-tMU@mX&DzZxx3TPY!qsPGf{&l+(=j+FjUC%g+se5ns0jhp!Pe>^INGQT-zDI8`|`S6p&AwrcHSJ9+%iEu=%ogA`3o?;1Zg$d;eJRKnA2lB6(XP&GJNNY4{O`Y#fjpddC`DPNL`G3v8k%S=V@Tn9@%?WcL25nGz2!iknO=t!EI4jdnfs21mFNo$#NjU4tX0(<~wILs;YQ6dJ6V?TXY6!Ej#o-$pO}cu#R@O$+I*#Bq3_1j}h8D?<B(Q!{kRa;0z5oX4_wB!U_(1;l>UToRnk!zM^Da#xlap&tsM){FzmXG5^O2Ok~I7b)%uh)W!Spx~Hm}4&>MWB7?0U(!0jcS>qpoGTHLQj#x=3eU>RjzBFZ`qv+-GERpm2za84}p%I3MXfD1R`N`FitVn*)B}n|#S&a2~fV{|j_Hl`H**T8}v3&r;hvj4Kk-SdV2wU)oJr3hWry8HtOSM$A&r!nklZgORq{qOAfPZD6W6TrxBRoX)n)~?<tNXcr-j639KK^*~g$#U#YW>JwDAtcCjiYtFp=X`aflxFO0n=G4hBXfjMu10WaU;Rt0#99_5}fhzoVFwZVEuAbEOa4C2(+h_=8Hp;ZFQ4VpzK=<#yW2LoQk-&oVJ-Ok;&!=)3X^5wl6NhaF6H{^Rp+Eq@L$u+_OkAILr70uQn+R@9~{m^&PSie63_5#;U==ct9rt2v|ad+=>aX$D@7Spc$hFnT@R`@n{#gBj-PC^a~kYAF`=H4HnchHN#Wze}p-~;+kC=))ULQQTbXT+>i!yS{Nl`?dkz{OlO?TEar~2AV9Kpj1e`~A`5vBm5_pwTd`uIFC5@=Q)E&qejwHBW$ndgjCDxu;6bhN)duuco_;PCHxBqzq}EJLKlgVPkq&n?oHhRTjQ9%s7JU}KN+*ssWZ6YiMpYN6pR_c3UV6~Tnvk?MK~v@8^<(51L>gzOQ6?uP=~|>Y2k?TC<%Bo?sU59`5UnsyGyK$=SRr70ij=Ep+%`Q**;_V4-xNxtoY$5UN2{5Rdb87xHq+#)>gG^-8RFo7?eooyLZQ&6?%SZAb;D!qX%z{yw)UT_Pwf~LIz~d(>QsOcRb$#->iA(|B1}qD2qH{LD{w^7^mR6lrjMv0+Ca^MZt2m<E9k`(L4uBM)<d^56vWKH(Loe6@tV*JEPUFI{hg@vkSb=6PMG8)FQkbGJDOFZ(R4Wx{&k%et43DmB3YOC&5~fC7^uv1ir$VAoVZ5?7piNL0eCChfI>_%BDxSPh#^^SE<zDago*~AO+`BV-yDx*^8h!rUgP-CDzj+{b<pm%2$}ABX}KAsrxe<Yh7dKam=L9G*_Rlm#oKn4KqxB@tZupAe*b^9vg2*Ua`aP$INRgYVShV84}#k{=z5S@x_&znd?1^+gh7AgGA=d-_^@H9t`Zqp3abHQ!Gfy3`tzXApN>vv@eOozxG7tW`5V1I+4L>U8K*)7ny#C|z;l29mJcBoOHX1#H411t2<MmadDLhA6tu}0x`CZVSg|-W+<5l{bY1oiOI>`;vk&Aho7O=Ue!+p~eQXEDNxL#njuLA4-I(;Vc?9`u9@uESj<c)8_)d~7DNj#5O7g;u9md1x2kPh^SSFNDJSQ@I<q(P+=|g7URT7<<E=8SwXUqf~iww(lKV>>Teu%gbTNhy5##Q&#Ll5&tebw=^8G5U}u#;c|+Ow0PxozhR0MeL~RVwjbQ~Uwad1A&E&XaPyptha0@tj|~(%GKCOndqj%s%p{-lQ)qa2=GvcBlAqNZS+*4(HM@H=T;GA=A@&p833}dOQlCt}jk`oKe3;cQ_Ptlv=P2X5<>eDJt}OvowL={Ga+F<bz}6q?&XkaJ<K@p^?W+p*^Wo+;I{1fEY9x>~y6(=p!!pn0W<xJeG=Z!hi4LY-WGA_<3^Ho>SbwB{>@du)`ul$j*$Ur$*9gU>xKLWek)F7rb>sf25BI6AeP5GWfrBoF=*uP`fK5UE;a4Li-Y6UyGr~jZEL+u<T|aKeikH`x@>HifL*)wJL=8{L;j3bqi`j_~b6$_Y>XxN`(pw!j7hLH>eWTV~xy~)nMDGZjBcY51LtUZj=kJ%)~y7yDTpj6y06|BU71CXJoZA?C*x<ZF~H7{x7hO%_kX-b-pUZ5NrUx>UQ{f%BIFB9Grxm4t^Qbu3+RA#IncjiIqKuQt-jR!RHG+1+`F(JY$MHIGDZ@VXHh6;gK&Us+}+~83_~p?OFVl%|6pgVsLO+waGUNi!=<J9Uq18t+NlZ9TbdrKM{`YwKv0iBnBQ0V3xPEaX;~lhm;OApPyn`k1QyrGj3QY6X{8L3fJQ(5kmqXRh^;=vh(NRvCQ}ZNRmMgAvnP55#9%9M<w7RKTZEqR2se^%^V_)y$kGy;3#P3=OF?zob3=j($C`qXKNKK!7Q8O8s(`bC~CIx{M0`P$@(8eKLL4U`J;me#4oy|4W^Wq2=1DOBwWlmBw+9>eC36zol!^7_-VYu%lx_6IIl~&y4N;!A^MAZPQ?9ifXdYT2n^mP9+K+NWRUVOH*Xfk;KWRm$U@)Vclu$=U<%&nhCt_<Z>E}}j|w>Z!ks&+-H{O=OI3nA^;GpVdN|B{&zK=2@PM?m_T<le%JrAj2%`4T)wyGb>4rkNAXbn)uZ!;laa|3QXkIYHH;mUofMG8qeQVTd+nB$=|7898X``7l*aF*s+$^xjnz4)knB?!jyw_CCcD+X|9D0^2XmNlMl0&bD#g2GEPa$0;*;UOeLWc06ZpYwQcAbDStpPjB>gHiJ2%-y(Ar;Nzi2>$)u&iKg%e%+#6OKBA|0U|hT9m2Je`&RGnN(fEX#>ER!UQt*X@8isR<OI?ydY>HN_=Y!oXraklje1A<vSC}XnL-&X5BwuackYZan@#kICtg5qCvN$KC^rz{fm(>Tr7v%@2+Xq&nOxWs+S?}_0c(YQocYkFgqrjIW7Sj<^_+edH|T(g3jZ6Urioyx$~{)DNWGi3;u2Z%r6_OuQIK8+#>QT<8V9=`$-@Y7qg&~>k$Q)-WbHc!Y*x;6jRH5AuL+$%vN8Hpie{dJEvU#e_#R|VOtvEwa^@fh&TyHG_it?j2+&;AGYE-cYm1nDUcL6_JFxL?TZXcEGEEn@_k|UX@nF9Wh&l6uSLMXHep0X;oEep`6@8hKY&l*Tt)~?(;sTG%*d2Z_m!;cj?u`l?|k#Is7v7w5<D@uiGzDy%`n&5&i$zw`~ycwVOeDJDp!V!)4F0&&HuX;$Mha8E&#U}?|vuFGcSZ3vg{tpw0o$p{=pg67qqk6=OO6)V<wV8wGFXGtQjj2%%>=;<~g`CkFgX;Wu`!>&Y5cVj?oXS63}VWf+52{<hQ_CVo4n>L60_ze7J4+WX|Bfx@KlVvw2OdY1#j~;p!MwzpXb9d(%8DRVdBZ4Wif)P7#5Plp!lmou<jReSWk|P_=0TOD)up9`v9}$E>#I<F;D~uI#Ms`Ph#albBa7tV93lgn`{2#3BN6!jSfZ?AWP}c5k2R!+A@1@l=}9AdKE(N>(q)v9rjeLb&C`0@W+w({NWq8QYT-7kq(N33*_OqWOrWw@2-b<4qF?4AB_d4z6`jbU=hu&g0lDIG?d<<kEW%Qtg(f4O*j{o5e}V&x_ZL&fW*)<UxB*x3aN)b>99Q3GogZW{0QRxQQkpcsKqE*B%;4e9y>cu+FqZ=QE7g{*NIaSwM(0;!udNC{$7H_0z~p6!ehoT8|p9#?$))AWHx9%AU(}u&K{pG%9sAnz~oL%YWBlPxFOt9TC)>z4=Qj9pS>#Og*3uinnEoW&kp&R0oi#bTg;+5i3Q`$K{TpvI%N+W@>cim9#=F7ko(1lEVCPStjdX8c61$EJ4)Jg>pcu4b>OjX4g2KVArl*TKi}3*1b1idpSOBI{3f90?T<C2%c;RIgX3d6%pk26k@xbm^bExio8vF7)>n7U>Z#2?tuLhRcmi+`C4;HRw#i2sHQNL=k0^MgyME|rBN>DemqQHszXc^P#;OVBS)&@IpMi-`@49a{55TX0GN){q!DOkkg<+xF0eCTkrxSEL?*b-JlLVR>D?$K{Zf_}ZXz3KBYMz3w1$J-g>sp~rS_SfY*jhN4`k1W97wR@zZU|jZ?kiBAJQsBZCz7^yzYc^{5es>ohX$o3ljTOP5j|+MdcEQ!aM^KC)utJd^T^u#rp8}KNM0G_RftF4@z|VlTO&mZ!6W86k<O2-IKV2QUM1M=^WBZM#xPWgyAabc&M?6S@4}A@=b@i2Ij0`Sl<Hm#U)h!p3)u+cQNGcVXX^}m4ky_Fc(r^J)l7&)91yQ304OiY%hh4%K2qo40sOf6u_b88HM4Y`(ADK`)KdJ&~*m9o+dKl5TQ7#!mEtWi3xi{czq>$cuhT)MEo+ND-jhH8b;^kRCZrj_vSr0Q%NOx8P+tV%gH-}3fe;l+6zshz1)olhrs^-SQOe)6Q#hXf=ukeZNR3RmBhyx**s}&K8A3}ShN8$F?tfg;}h5)E=kPS<TbN`C4b~(&9&ArPg<q^EKFfYopeGHnLG+tlnrWs9wz5sB2XhdU@U@y(cU22>*@;XEW#Ui-?DTVMVp5Vxp~l_O^7n=gPG@M=$rTLDrL&fnJmQxj*|w7g^5gJ9<NV66qX5M7KD7=P(d21o(gnpBv!j9l8JeM11J{z2UJdjizS3W$V+->EleIXot1rtA|i-x`68yQW__2jw?|gAsIqxzo`lZ7|G%FlsP?lIAPamLE`B$kYex*uSM{7NBh&sUct`aXqA3(Gr=EFdOu$rH_r0D#seJLU3J9w2r@t&Sfe+`#gD(NSXdr7an)+oOV#!?tf()Nyt9^R!MzN18nyZOH(HDqnOo-Qa;{37x!Vn+JAL%g_8*@0!K0K&{ht-^&j$wwHyFSgG6?4}dfwGM=G#XZq{&v_4wu6kKxBnDn`OEdr#)+4(Y96~K$sF*Drk7mwpU})@bn;JJtxa|NnJAzFVw*<Aspy~&1!;xL<?3rrum#)|Q6KHeWfPJFIh=?dt>0|JX++A6RNtv+l5KsK?!Vhl)fHGOl(;0EUBprvrgvDNJYjlkw92Ul;@W1KOf@|X0#J*|G6g1liWd?3v~fn+7JqsE0m+_oyhHe(yZ`SEJi?jro}!xa<<h;y`+599p5Bn!M+iTj`K4M1NgSDmuxxrVZmq@Z6{(^ZqdM#cjH0+Q$BaForu8{HTF;zY>|kxa0ygv<1mvfj8){L2-|}(V$$VRU(&yl)UBxGMCm@DSY_<WqhnyHeFl(F+z`(%3RaqGR%!-39j3NAA5rcH}m%3t!@ra?|H+o$4YVgEQ6(SMBpcF$&DP@u=C6PPH9sHH`4~8;O1$zO50bv2IXRpW3ESqs$lJP<1?_mCrj@R6|eeJcLE@AX$=gqCX-M@$W5RW#QCmt{|b9C-W{#ai7|B}cfeKMrwk$8AaOjpTJ@{<pQ(POHqw`7Avn<ejuH7OtHmz;d0&r)Z7(MM_?b!<j=WDT29BIU`V2m0|OdJ;$L@Z%&ZHMh+@s7IW|*_gH=Q_*7RJv>mslVPfV|Ip=whANN{27NXzRNz1l>Tm`O86;xImKK<PfQD!26H$OQu!hbjvYk$+)0hLk93n0(K=Ucng%8H6(r{E6<O8H5L%}*apnnV<ACPJ|P(}r9tE|&+1k)y>FJZOh9$92T)smLR*50F;xNes2Dc>fCIF;0bIQkUT>}&T@l=f(#&NprLoN1`WD#y8u2Icvznxe;=wMVw$H}G1GV#4^yc=DMZnj#?2C2M{gal6{g_#q-3pd2at9~uRr0-Bn4E?j2>BtRGl`H+zPNR>z9;LsxQFMdgV#b`l(ioUW&MFJExahKfLlrB_z^pRFStt`2CkXh{OstK>}A*%Hr^JF%~lgWN$@ye2#_Cp$_vaMGnBhklL|5?cT!)jZjG@y#IEF(priQ9fW7xou=ifSe!NfMRRO7=e!iGw16Vd1IR4TOr<?jDRRny_wQLsx@?5i9W0F^Q+B-M)|3%q)HLFUTb7;So^{4w9{8hUc@SMa4g8yoG~grhY~)NVl`sFH~AwcZjYu7$6b`xL^YhEWiMO4i*5Yf;lCH6a=a&t+iD7Hb2R4G=IT#Qz{b>yAe3)en_ng^~kVB0m*cHcr=&)$ma6<A1~poLn>0q<7qG9LnbQPrKMo8p~6L^A+QnM4aasqn*VG%|DDz0(V-G!fzD<-n!SiXsQ6CBbC$y(RJ>|0rJ!ohffA1L{tK08^PW6L@hHbo@<@`kM|n2ho$;C|g_k<iWSS;#@3oOQ+M-`}b91{hY|h^?_8O0FwUI6jb%9IO#C=E2ndoY5Qal&|3a4bjE4p?m19L9BlaO_yxuA3QB5RD5OSCY9wi8Krc3un;=Q`g}>%D1l+_Cv&bLET7F*CCl8AjI3xScg;Jty13!SR(SN%wQeb`6_(v)R*v>3#hmAmDP8>UzDFuM#<`V&MZUaUymP%2CQCGrwS(*>;o-a%0^!t+;U;Ag%(XeDG4?=+WZ-BAPb{r{&TvW#m~RCR-{NCqF<Y241GbSUx6IC}r<!<`G9h7Co*rle1Ep7R;0o16_3f;Jlb1z<^*{j=b<>2zt|DJwopF{p`-yYV(gl=k6kR$9b8K<9i-ilkcr_>}<AdiC=f`Y}a1w_@LW$y^lreAOSIvfCO?o-7D;D`o@jTjvef6{uD-k(6?oCL)NC07S>p@mN?iYDt&Qmo|B$i8=W*wQb?k9h82iQv!F3eplAqG-<pw4rz*8t{X&&OhP8qolPZ08I(>1%M<i`e$*2jkv9!^ce+3X|BsOfAZfthij@;xyDcfu5kDJHI0EdYPkH(aNlOe$cf@2{d^3yUej$xlp{zq0hG8rZ;le&0g(PFAWX)>BI1{Uxc$sj+)g$4r$fdUkWAQ2(L0SHXxQi)&`5|K(|hKPW8ug$kv3JG<PI@ubeP_TF4DcWv9CL;>$BZ>g^0Za}7tU7dK*`V7d8!wPS1<y6$z@-FH+D|h5cBRkA&}m(JC=-%uuT%n$w)e&)Xu63oCgIy!z`#6?IH?<E=Nd*7Mn3zJS*v=qTBDZai8lBkzy;+kOwOR4q+UppS<*bYh%9+@J+Dz9`>T;u-=+xbxo8r;2eJ?*KlW6<`1BH81;RBecMAmOt+rzh`i$Cn%icPkJDzLIVv7!T<Zj;bDLj@_V_|UZnp+NHU<R9mGWP85=O!ylZ{G*~g1KB8LUrAiNN?M;$R{z;pR9DnQjrhN$X>U$Masv{)lz|Q#_Sx^u$djYDVX2`*eaL=4yZ(c9Gcxai35{VsPvcly_%pS0dp__7#t>(Nn{dvI1IBi4*s;EiBt*?1=LV2CQxA=Bmo2nC{O?Z0x|;tKmZ5gld_#@L>p5>G{SNVSEWk8LYtC7pX^+ynJGdwZ@?4FD}nXgyf&m0@&bd9?0Wd%3@buUihATrS??4>l3()p&=J}cESK5fGzS#6kkz&7uQ*>~ZSRunpj%gssql^=P)cJ;?EC5=m(Vzudpf|<ZxsSYp4<4~e9f0_9>B)?ufw$sbE1ML2Jqesuov}!*DPH(<&yZ}Q>w=H7%4~F`0u1Xtx!t<b7ZuQr7}vxUJw@3#S54zX5~M@O+r_5JObiJu5EKCLPcM<K3s@FqcIZVEL}j_(p69HRL;9!gZN(PqakcV@2?|YH0w^Dy>?BhkH*#`6HK<*zX<CAg2Q*vV&ET1|LMP2{>W;6y&o*IRlpUQiq$cIO$7~-hbSQJ!t{}F8dDl9xaV>IG0?ua&vAS`0Q+?cTPOXgW-IXP%o|6QwwPgt3Uj)0O+NMTKm?mzGJ{+ucf^8D4!DCc8xG~b3>$p`FtXB2f^=!RpijZ;ZGGERida44&u@OKJE9!EV((Zzl(OH|^yTU_3T%zfkIl_V6xPKYSEiC{1zSk1jVqVm^$-pOhS2{b-$0a{o|)(j2);g^q+hDI`bu;!(>!q#Aa+=2FJHLfn}u^SS3Z{jI7mn!OKBxQq2W$_=y;Ws!GyBOs_S>-osoT#mPkFfM4W@zbmKpx+>oNgNYBC%=OU>v;FV!Gkf5Z^Aw$VxXFlA-T9J*<dg2r*2SML!Ls3lClQ8C9AS<Csk2nj?)#iRlMDL=lu_AKbS!AsSj>m~i1++|4F$c5niq5D}Zw4{RiyNiI>jn?Q-HFD-{^%@JQVg0lcC4I;mX>a=h4SG1lsuG2O>f6#BFYgUtN8)oAa?+f3?2NjedfR&ntSeW&`aQ-jbEju6ZtOAS?r=^DbQUG!lGEb3z@LBQ395N@ys!`M~%ex`^@se`4VZe4kP_>A{)V~4p%+N9aQ1nm{)e%rMGH4aX%>*RtVm>?h8^rY?Ql{k)+8PN{~3O3n&J7C&1i7kW^|s$kS?XuA9<qfF5x+*tJ%P8_p0-($bWu{PFbQYs(@Get-0>hBK~qCsRW_2i9(K1$jq2#mez?3M;V2+W4cW=phmWiF0xSAzr>>byfpTD+H4yEYiOTJM_Q6jP?BgN5pD@74BrW!1M6xonZa}@NV3ppHz@NcYmv|Ru(nP=zj2y+_h+^iuskGlPD$`zDycJ)a!v??SuSG$}{<weljpgqA&IC%kj8UHfw;HPx?l1vWO~lfFa}yD)+wfZocY=!ED5!bt<c{uCMTU2CYP}pz!Zl%Q+zRB4!!73!*lbaJ~wVVBmT5(DEFX!_({0UF&$AszV+bSJ6x7Ra=uUtC%G1q!Q4myBay}Zc2Q5YsCbxP62PflLU!zX6-`qM=40enhLbsG!3X&VLMiL0oI5U9ULxO$>{@#AiaL7c1z$OKDPaBNLu+66qfbg1fAs&D^UHGnTU3;=Keg(Re2BO^0F6t2?^FUmR(};6f;A0U?O{H@?Pc=8{-7%E*yfevuUN~EoA=^e}ZtW=?&-PK?R-0IibR=w4!W?UI<NA+Jp<abu7=#jvsnlX{TnP$ToWJL0pa7ruT#o7x%S~oK46ySq&LB<i~)XfvKsj*vosFl<0FHLBD`+0YAk!%S|Y>n<kR}+@^^$C^CHt&kh`M0CV}G1K+i@3Lk8&%;KAI9g{<ezy{4F-Tdep@phj3mN+P-HO1<2XL3tQtr~ccW>$!pI^2u@rREpVE1)|3h%!0+O0^SfKF1&kRqT`SpFZu1f+I9ZCh>ZsH5`y8U*H1H{wQ+Sfn@C!!M|bur^viPJ#_N)+-cKHfU^lQu)$%JlcLVogaSnX<&g5iOSNfa0cyI;68<Z?L6YbOjA{S_h(UI9Z|6Xud^=58Qe!iX5WN#Jh3XM}%KeD%f?C4YHvxFzhxVC^M>y{61%Ekbs>wK>fj<AzM<1o3@<eJRa}E*9dKyT%tQ3bndG0gdZCopTX}%yP*GjNZW!dS|ENz|-l(YJ)0XRUY7HHvAtdp2o1D(Ub44>J?%w`@4u6)B`UZvay{hRj_lu2L*lk+dV!!j67ZfOG5JKeT^y~98KGdW)vgGi~)g##U<>{5Vcy#2>Ki=GKH7H*m~!bJint1{2VUox3Grgd!2KbfSQ67kWL{>>CIpdMhTFkH%IdN?2=*lNOIt4%MCg+R!?5wbHp=q#~){|LTC@x8+KfSYm~<8JMX)btYfS=uf^GcdZ^x?70UfOtyT@u8XM771BsAI)5uslbo**R!-xf_@-@p@gftZi6zqr%~cW0+(=@BwXV}Jgl+Rz&bDh(5O*@fFTAG0A+s~6A_J$PxW1ZqJNc~ZbT^0mvY2izOVuAR$Z9z*uv9~{V#ZBO%=%kVsMZB2O_!<UDT1LGLR4tyL6ea<6c0Q>G1x|Kezzvkdr-U?%NfHmQC0|^OTzJd}41H4>oPKVA9q#&~;@op?9eZSbiJry)aDFWXz@KhPjY_ojQeuzSq(`)r_jxi>YSm0qguOJKS8Qc}&S}s(NlmUt_tCu!q_c@Fi8N|2s4J%#FG?me1qKIichCRsb|V^i2)YUN<l(bHq@K2xyBhTIVonmG?O87Nj-wNoa81Xi=>;`pLH$1_uwHy51?2hL#jru0VJE6MyNFQe-GG3*24$(8%Pf;Tb!#xP=Nw&!v0iLQ(NtaZ<?@`}DNL#7agvx8=H*$qrzaBi<=Vep*|?yVR63*h1Je-LR5m>`mIa>6DR_M={lT;PJ5tI8r-p?neTODY1r$7Y8e?8@l8yyX6tm)`B;c1o77yL*2iNf^1a<;`qzcc%jqX3@{>q6YK&hlM0HbKss&HdY=$HytUZKE*A#U@kd|QFL4&{adoxezAPavh$c9cYS$BMNpeQ1ZW#f4pSVHxy^>cOFV&n(Y888wVBx%mM7<o_Dn0kvRGdQcN=E5&m%X;#Rbem#(Zb!2Q|jQ#aQ<x*#ZBZO;Zy0S5?y$X7uc=I1$KT=iTj*@ZR3V9Pv0x4QES)g!E00fXjqDbGdMsOho?Rf7^?_flv@mNdb5ky1J*!rt#l`w)CffR9s9BT0-lHNkX&`A^TdG~8cvF%4*v?VUT)e6WpWbCGRh*n8$X;LB}{{Y5vvpx7q{P8h~#1-byQT;eX)SGamn-rV!|1M-L|Tytq(TS3YMdiJTpWSWh#_Rb1jGdXpH|_N>r~ymRx)@&Pi;bpPfCdK1O!s@%)0Dmdp*(4qGgMos<$Z|3%h9ASxj>?Z~jq{rM@`TZw-UbgyW*l^I*`YI1zD%3TQoxt2HBL;@2`6J>aJ=Dy<8x6DM4g%+i2jiD-6A(4h*IrEN0!UU7EEcSo~wroO%SX#kyRXmg&Zo?tyt1Vm+kw0*;2VtjK9LfnEmom3pPvYKA@9KzLXjYn9=rE4n+VdC~FwF>tb~9T-rXoc?fvOBaBDAfU7z2aw|3?qn<0Al&Xxrv_yo7ItV4OdHnt*#?;bytJ5i_DHwUk{fEqlPBfi|K1sZ)BOjVVw=878K+Edi+Uqu5Or1YRvlVb^s-Vv2D*3e#IFCuQ`w$MYnROrw(;O)>f-5~(OyW<VIN*r`8BD7M!~8c<^G9k^b><>6jEBqtko))(^qlPt<07@AVj#B8i3hO=HFNc1GYC(^}Yv`N!oXf5v#Lqd=>GeX>6llrG6+(%8BwgUVz!OwuNGpbG=%sPUDli-4TIs@+pHjpVt!oWQtic4-FCfEANFmHxNSS>w35E8*-SZo`cn_FAM`!jSG>Jq#qi3-XOEAdroXmHUn5i^xl2PDOp)2t~fS}+7X1{~K7^CgflE5`}kYv6}Tb25F-z*ZEdByv$7x7jbs5h{6|GxcT;;~f{Yy#l@SH_AB>liYV-=<0GLT(K!SsexCBJC^eb;rZAnLnGXE3zH{OW2$r~atbxk&blq}s_BT_=JIHXw2+>X$7_7KUOL>;3Ibi8Rb}WX=d=(}=J37nn36h*$;~6nA}GJ=ZmVKkk=OrB-@8NJuG)xU+(sRX1Jpi-WhP7*vU=V1kZSbpKbdek(h2r~z73P3m<DRU;*4xS8(>Iq;<~hSZA>ja^M`<teyd!T=mK^Nh-<KeX<E`36gDaj-bnJ19fRTOZXtJt;qLf72}yq9V*KUwhrm}7_?IOidU8L05Lir!Iio%l$cJS=zE#Zv$J(e_3yyw)y{a$y&!p<F>esqS^Ff+wUfk#QueeGxX&QQx=jV%<A_*yj$wqjvj)3ZfnEgxH5E*-#8jSHzD<F8mSr^AlU5nHE`X^q%Wt50ECpaY-A<XdZB73@rST?g~fh*NT5-RL0-`G+(yD~CAPz#6DIB?_y1-iJ|9nP_h&WExSp>yp9TcK=ubrxsLei1LgLLE5blM`ghtcb^_>46I1)nrs8h{@?drbWv7@Qrup$M%sbj5uk3$gz_!&Q?_~tLLFZ$y|d%(d3lv=Ii};pr)1ekmOmB(rKwyZH+w?PhhpJNoC(*v{6a277cI>iDWOhUc)d#V;i6Kol~_}WW>j{3XW(l@FHRa+K-?E0&t_n?Y9Gt$cn%h1`e&=Re#*N;9-!c6=$w=91ZJ0pbUEEX-^!=)w{AKfAj>$=F{CIYHb_(A&&x?ygOp&;M?7Y_c=6RI<^&K(k(~;{Gj^SQ2(cBKjb4Ee>|PcXJ_XF?fSwp0Th%S#d4uq;I-NW*v=!42KAp|$5b&;3t2-r9;NAq*=Yvbi#aNo#+uha>ICUw&u$)R_;QbRlzPLA)Gx^{u&U2;!N(}B2jUWN*b1WJw7QQ2FF|)w&H*pA{!0Tu4vulHXXlp%CSY<LMn|0hM5eWWy2?#mRHFc3Xh{an?jS!740bq3Sx{8wlPgdYb&zd%y9&2s5Ko{Em1MQS40=u2wAoz8r)|GAhsj<TO0uQApW1IfOi{-isxU@{)(PIeR%{S$M$A*+x6}ik&PJRRP5zMuw|k8mhMjC<IB`;Jv_h$d!=r>O{T2Wl$4$rl9}*4j=|Fno3l_Xk`)5HPNu|g10SOo&7s{|TNEmVMW%q%5y{$iBp>KPw4kpUMVioNn+AfIpu<vw-jPe7xnuSd-$)8h#=>1JK)Xoc1hCSOD)Xxf9RHX_e1b`6OpR0v>p9~<=K;+yz3<x$H<C4&-b!jpZA&lI{9pWV17NBg?i6^>lSEz1E+f3otEvPneFOIHP^8rtAOwRO*i*+1q@o~Y(xxv$lJ@*Ly(Qux<>v$x#>lRtDh8i!g=(u*YXgyp^JjJFa-KX*Bc<a_;$`LN?9qvRcznIqm>E;~M?kPCIX4-jP0FBvd>S7a4k$LN8Tx9ffG2{S`TDk~1UlJ&5&ykjXQ+a=Z&_D^Ao+0`Yry%kB$N6c@jkC<*6Ml2*sLsF<G??aR<YTP1E<kJn5MoJT>suA%Br+e;R)XcXSvJ&p&K|mJ0^9VI@fsL!RdDjC2ZIWrOx5>zje%7_J$j!=i*_2wa00?GPuBVY)(TbGajQ?m4ymv<q_{R>hsd%Kv7l63pUkBpm;UB59>BbDB;YZmiJ69+4G&1!#37t~9zW>7Yqvlpj6uMgPp?Yeji48pyrzvs&?NiF&y5&$*GLiR83P+$l}*7o^eo0h(IuYr2{Gb`29d=^_H@Pp1FVdBo<212hgl~j<%+MFDG4&iXDX>eXBt&LjFp>=hP$FqSdFGpVWL*2*X=SxhDMC3Wt>cuN(jR#|KP#(TyRXOas$w>Sm(e7Z3o$zenmrLK-(RAIIhnKDH`P?aq#jcgFMZDafDq^yWd$*G?HqHJQ%qz`eaC-M>%q~fca0(6(6-@8;ayK@Cg=VNp$R#Q4Lw$Xh7MonIY3{XB|S@Iq&*JG6__&Zuw<#UzxN6AR{NTf1Y0nB`m5PS=&|Gypf^u!4vohnluTg%8AY2PxKiRIFkyB$NWQaI`=?Kxq$VG3#TJy-V?b)osvzTjq`$z$Z2YPL!$iQ&1Vnr3PanVJyRIqq)O0m*dEJssD~XU5Bul?bN5FBR4p4%R^q0Ky4u&3Cts=MuzTEer6usU2^Tj$rqN9vd}qVIv#arI3sxoXZIZi8mYfi^g7vd$>I)bAXX~l0uSmi)p;dvI-T<<#jF<*ET$HF3l>y5JE+=Ld99`t5(v3o5G(xAazIj{rci=ME?Rl-Bte*b36EKqR36@4FiXpJPe8M`HhkuFU<!Ro8x3x3iX;gQo)$_WN7zH@7RBY!ROs_mNnR!@PD$4s;ZZjUKBkW9{K=cE4tBBgtnc#sm6-AO9m#q$vdy@TPk9wp6&9zN?6MBrjQTD$Q>$=>=Y62BR20B{B7jZUt`)Mv2nV5|+VO!oV6Kdo$5-qlOG{(KA#iC@30gt{f=M4z|D231>xQ&quX$hhT_aTTyvO0=MPTtY<^ld%XhS=!pmlyD0ml?f0RQP=tTXLUK)iyA0Nb`w{siwdr#u;39Kw~cQDby6#p_HsF%+xPc2-Z|#N~`tM4?mxQu|>@-bFbHILGeZNB{TtJv5O}UOGF;vD!o_+_Lp!^(<fu}qh6Ip24*f+oRH2;*uht+AG;iTAC~JgsmVw1XVQ}HuZKGeIw3CiYgUnO`u<3JF6Wz2=XgEp!xu2=8f#}%qPh{VgV#h4gjDAs%<YCXT{2gMKd&PDBFteWb$$igrp4z22E3gxEY^09<T0f!50cp@H6Qf|7cFyE__ye9NrS6xcJbxiP|*-49^1u2$H<WwY97)xKRgJ1NWVI;le%w}-*{P;m~Q&cxS{nT*pCQG?t<!sOg|#VyrQ$a48E=?F{60<gOR4j2E!`!Jho@sEy=?Q;+Q=z)|(KSVU;#(i62$u{t3~AC30C97(>FcxyMj~<fSqrWpoKqT_Tnqy28WjrM4(9epza`=<t9QQ^6A?=*hBBr_4`bF^d^MkN1+?33&pi8+cr6+NpI<Mm$1F{(u7Gi!diDuL(?2U}=;CX;}&}#Nt`tmv90-vt%wcL)v&cIDyXb;h(n*>lI22pv`H_KYRY&@cB~}bGs=eE8SV;7r|5TP)QXRlLgc^3Xl>6caIrt!NaFWFJTSwiG4GsVtAz+FLOA<of}hIxD;Yv{1y3Sb*~4Y!(~8PQS~xGeXDfS2r9P-@`@SQsFTL(hP;@Bv@SAsRW)Xrs^3DVW0yU&mb+C|);Q;T2^#vzn&NP=!X>L2lvq0}4<COl0SP>wSSo@Eu)Zj5a3Fq=5A2$c;(x~QB^E>Fqc9$T{3%b`+iN-e_4F75X67Zl$i{7j(W(;7qExWMfb0c<h`J88NGjHtC(Z;N&02~y?XZl#p=kPpxQpv+*q4&zf0STRU^_;lg0c+Du~{B@X=Y*lhOASv3A=d*0CN^Fs^)$C?^Mno$JAUZszvlf_lJe{t|h==<#^asUQ1}(79!zGN<*JW+7Iybf!RYkWhoIl%rp2P{DdGeI-jCLHuyrmV4UlAtdzs3^?5R5xEM)5JYP7v^dKlGuJ(IAiCRXB3IzfQ-*gFA97wANS>5loj7%rNk%M^?*tQSV`w<*)ulRt070u}7p)L685+E3d&ZS=cqR(5a+lCS8;>C-XX2Pf0<Ii(IP}h2`EZ9<XnV<c{FP#4yCvwv-XThDoF*JeF)#yyFduL#}mtJpR;^$Xr>&I6$WYN<x2|?81EWsTotiGCJYYn(eTtE8Vm($eoc(G)LTRVW2Q!@p~_FxA`0c(1<pk}0!s7j>0u(1=oA2DGgxPqZ^f_U}75}{|?oD6dmyjjeg=MwUEWmy8ytAM4ucw=fi;P*t+ooM_V59{C(pWYrLs)Bv=EYX|C7&N;R{BAd03`lpD<GetSjrxg!5$yV~SiR4kCj77MZ-RuJIGBASH<~1zQWI4HolVsS>k!<TEVqrz+mc&-|I9JQaHjx!E!80gbc=JnXY3D;-zBsw{oo7sX`i}HoNxNF+lh3l4ae<aoYtkL<Jz=!TsNq-##9;c$MxfO)UzCcQiZ(mgcPC|a;gFbS%nJeR$LG9>NtR9Mu~<%^C&nJm9|tpB*hMVoCQ8u+hDiOt9u=1J!c@oZ;HY+M*ZrF5%%ENMn353*z%$;2R*IG=<|eNkTG#iKeR!eA}dv8ln`6U3%~5|l%nvw>%pPJg&)EuVnHz0E&{8S#Sw78E!J4D!!E!CD-E=ZF`a>!un7spWLG;8s)-Wisp&=h5v(}FK#qvW;QAshXg=NCEd@=Sx~fT9VRR?MJ8kN$!x`)PZAuyumsu9PT{#Xv2LB*x7Tg!q$8HWd&uA%vm}<=wt7eEXuJg-!GDxYk#EKN8b~yY%Hef;<O@xu86i;3N2_^@}4iLljNh~v*IN+lKkd7O{xScKp2lL*ihpvk3SZa5Q<%!2vY(EA|WY>>Dk++iopu{lp;hcEXN7Alj+&N}cLbxHGT96YjNC6;f&b{`QOsOa|Lr7X~vYF$AlxOkCtyh(>`s&k;wu(9j?|>1%a6RCW3?3EP>s5Ak2rf#%JKf<r^dZx`;c6}-Da{^SQEYxxd_WO-Gg<pCs}QpT5vp%Aq2yWqXkO+h_Td@ps3T~_fN-&_`a!*V2L5V$ud3bqQ1HlYnD7@)Zg?8#EO_!gmRr>_Rr1Qn+DwA(hiN-QlLYn~@VqR6TH+M~wxVr4NZSq&3Ky9Jt&jQ1lGRVkA*;PnKL#pqSRm3%yJlQr{4ug2+!miZ&Kly+h9Q{OI@hUJp;lQ3GBAd12$Hr{y+y(m!a5gYQwJ*5h1OAmJ6_%HG&TvO(z5N>6WrHS972|@71FsVQ{^ik=Gu3%1)-lMUa-DIZgRF4b#C`PbB@s7?o(!zm-R<!Ab0>+usa9xo0}$7=ojD0wIyJ}dfRC7MtDQ?P^eJZF{K9;H2A|jVrY~E6=jKs(4ui^-jkrGGsV8Ia3qVEsOmb?`udHy#h+=kHeVYmWZGfF`6?sj=wYKF{@Q>i^&h!DRd@O>MJTM2_1%bac4G_Sioz*d5pg|+WB;7Y-@p?#5r{IlgvFdLJy(YnNBGmROAZnJ9xgeS7i#?f-|AJRI-!)5T&dvsi9r2Xn_PUA8uJF*mT$uRgwG+(HamdSJ4FpETWJK>lb@aeVRtAd?jM7j7=wf(?%_j7+IdBVXCtUaYnvs~iG#S=7_kwE8UH!YDbt8<&UhBhRxKRxufz-yQ!%GXA(Ek<X57}1n$Zd?HwNrd;BizsF;qv)k;qpl(f>Tr7R8F7Pd*k4EDlkG!35_XRsA=N*d#CaN-z2K=3v~zNT>>Bp_6AVv*{j`=?;ir$umMv2f+?lA%hZoY*YAv`GGQHMQkDr31}&p!v@@8Uq)lC1GJUw2u%-;?nXRae}I=?l;k;$Y$s894<i^=P2F%YjKcDQrq=l8PvfsgQ33IV$=iXc!J1AGib5Vmkw1FxL2`n;;*9j%2l<<fyl~Ezhl0t}-jr7%83vSdpuITcPi!D-ZZq3MUL3HD9LmL3b*bcObW3d#(@a)+ibyc>P=Rv;>PVffNBZpMs{3ZZ1$8^CK1K5_Wy{y-@dUOOF+qr`wAmrd@n}Cjmt~1ZNAgUqU}mm$w2rNnC7(M`NogKL93rf!U}qYvvf{@)xr0KlJ@Ol~9KrzLX2(6l44<n0xH`~3^{~!k4if-sq%*z_zQr~=Ii$qr=vuc_AqE)vtReQ-1AfQFz}WAy8z_vi)j&Jv8B#C*md%@D_o*LL=M=JthLUrJ21fSV9pPiaG-`Db{Gbwq#}_#;hj%q-lg-aDFN)K$68f<eHhTu>kQGny9Ah)rce4d!kl_npr+3z7T~Fp8gVo=O<3R@IfvLb;28hCf+B}W~_4KHJh{q^Z^|(YWmFh4<EB-0s*8*s4swA#+!3Bc1y$w^3gx>n$Vk&QoNIg0G_|-?Zwa<ryzJrrcL00V)L*hRXzBV&%ju33voJ)3{p&88b%#BlZQ-K>j_6v%bM3rJCB7w+y!`6tAr@Ax5L-ySeb&B5Ay`|!9ueq#h+}oOxzgXH+XQ4~_aojI8`=L!)cDmmV?ISLs8xGeM!d-`RdwC=?3gn0PWcb^vVWsUUTlNiE%_dvg;`U<&TbJ2(EpCd$tN~PbVtgvXEt>!uQ;@lu87(xxh(;4}Nzjbl@JLA}AE*0E3AlS@_x&9tK%cK7`W9y4ZM8kD@Wf1^83nmhC69jo)E85Of0Q_&tGmDHd7X5ju*OsN-+ah<pQZ~g!3sIHmr$~6NkH?}42C~NyhO>B{AW-n<Rr|9Iet|j`AyvN#w;*NZ%#ZSIh*9Y7$fcJxplwg{SW(6E-no^v)NTGI{>RT)!t#_nSDHms$dcG94n2Tu+GeyQT+Qu%a4ND?^HAhVUUw-@RQ&j3n0WMARv2XZ>f>B52eWmuq9<S>o$(%BCL{RQ#hzoRPr`b#Hd?WWf1d%ZHQM8A*&OU@8Wm)v7}vGg{z_Tey+8LI&7)S53y|E4OZ93v&EsPrlhtuWw|TLC#E}Am->x?7%IZdk`ON_4;53cu?L$S-h)S4Z#@g1c@u4jH>#OTq+Ws;xO;y4r;kn@Tqa{t;5MEN`6ame1JDG=ZTyq4YjEcZztP$<Ok;*{#VRqqoZ0K)^iZS?&7x3oy(b;?!i1c7iF9TSl+>@(yA3pGs7%i9Qiid?#IJ*}gM{)anQPRrpT5U1wYxRWw4?qOVBs%jbpQ}Ge5ADfqU(nb^1aC773aw~^h7-ZZ|#{w%St=^xOvICZB<89{LqRBoj5L?Ku;h(%Vi@yi=jcg7lFT<!uN~s9B7m*-Cq#k-NFdsgGb=41r|^>c>TqM9#mTLZ<=k=IWS^k%mfx%#dKx#;t=e}PR1`=UV<3WUi`QPE?1Hg&k&|4?EIU!Dq_!DBmsK~jxR&bW>>c1@<>8h?q)Y4>b%Z_{=rOOQfVm9|G1?=Z3SL>`dVe&6Afv|Bsd#{9>XH_xRnqf356w*UQjfq!W##r>Gm$^wYQ1oI*1E{CV;~x@}VO@2{hXv*v##8ZhF7+Mfl@My3|Q|x8m*BaV?hvpJPPiIy?nWmIkw8IEK6{vfBcIb_A`0l&U)@$%V3k&GMLH_pJf^VtHq5_o89e;&aSKOr-8ZAw!FOTYrQJw|%EtI0j-Zr)5b(vv69nWzu*~9!Y(b*QwFTPc~v&rIX2zz67_mJx4eax7bg~);b_;y<uRBPqnjPD<<kzAmSIVoVmIx^)xu-Ge#~zg?Q4>ESvfA{l-OJ8wQ85xxli_YD3?1E_2F||9>i?>OP?bB>NkEw&vQIp%@LOO|%sd&IE>?oOT1gNjXJnS3Yz|5R?Rs_)ENWKlQuo(2ZT&A>_4I^Noa7WKfHA#aq;?r2>q_c>9l`$+1fYdr0ob?s1F;lMEL;_)p-0;{TMch1diNi%c&S0by}U*jeTeU$e%*)?o#iP0~&saaR4pGQS^U=go%x{5Hy}nqz?ac~G(7vp^!?Ld14Q;MVq~y5V3kC0P1vAx+8+CZ`T^$t07W=VzJpdzlq&K*IICFm@AQXt(Z#P@aR(f2iO$Tltpf{u-DPDs-4xD+X;gtQMN+5mmkRULx!P5x$2BGStJ`^j0$r`$d@0wHuH?P=i1hY1r+)CsQS<I$HOPHL(HCRit!<0y`WV{)aU|x>frXn3ReRZizrthK`~Mh0$iH@Esx^^8<QlD%jy|Yy?-}-CJq_iU7rCk9(QBbWGYfln0|kl<yd!+PL5VT2NwzkFF^SMV)Br2%#~ajd>~uBibxl0hiEftP<#ji$uJ-3CnWQ6D}=!mxL|PGwPvZB>E;2M8zV+L)%0$wgI>)0}7urY+ky_BBtAM6=^gKf}rh<uxX#F@i%Cv&{BBdu^@0bkD~hfZ-usUv+qtt6Ig`e?J*Gq=pn$!v0$qJ&<%d(rb$D0H~j^n4B26RbGbhhR1T$jb>42eo4%W*B!Xyx4J?EKQ^JD7x`v{%y3b)4^~O!V$phUVkp&Vy#%dBaopY^m+RL$nE00YcVv`I)F#?__Bwh!6{<9TGPfSSP6u5E;>oHM^K!q(0hiQ`kUjTYd#>c|Ao=?e0YjshD_BJF}k4^-26qJQM!t}$2;G6Lur50O3qC%LxOM8V*Y8M=GU<UE06?q1Pz8sc`e1KX&C+L(8GO93*K@R$9({nSimFci@(H`Q^qm~(Y44q3YPb80F;F*P}P+OK32{5E06CD*EvVNYz75l1WC%Eu_e;l6F@TWK89~>$Tu-gbvQOg(!A^xt8=5$cd0}dTGMu<qd?l58QW`&NEl5Ha)OmmPERckK4wy8nX>CKU5?*xumh<_63`jd}vjPpMZyq*1kKO^&$GAu!gNF4`K*jj1)wpp~@(56sB@J@Jbc?IdXJo31rNbb<k^AyXrMohM%-*T<~L`X#Z`Wz6#LimMQ7=*5=>_UctGs<EcMH#b38RM49#NxYLh_XSoRRu2NH{uqA$^yg&)Fm%q2J}#%$r=w(Npyi?tM&VPdXT|BG2j-cxvqX$FWw$qFJ=VeOY6M9NHt>Su>|Gml}0$}?vH79VHy!XH8y9!;yA3MVhBL20wh@d^@F#Og;hoSuIWmYz_g?x=m>-=@c3lyZ?B!g^ZT1`(Iz}P3(jye063#~RLX%8JH-|n083(X+R>@2bJPgCOSHT=35FJ3FZ`bOESAEtn)PlUq=bN#e-YWOAN&W;pdf^<ojh{&6Ew>{B`bHS?vT=WrW$Joc(PTXGYRMkU>aDJRV%6U=^`wyP0av8<k9d?0)f-Tedc?Rnc3vc@D$&pK($dfz1tq+7^qw&uE?=9i-}t<i|A4%c?gbf<GN?l0SW+j;f@*Da00yWi?H!x`5fe0EKzd^o#H7DjNE;-;84@fXKrCr7Ur>`iW;J4X+f~5-$yQQ#oT7LPr`99#}HdnoB>Gk0|4IbEs1P0oH)>(<ThYgtb|eb8WSM5XFTLK12yx65mowMXGD2o8)!hr#ZVqjV?<APRy$`kYPJo!W++b+%tpO3>9DpfXy@L>o@fgj&QDJR!ku!kWUq`bWfA|d-qG3{y`<|QDTYFut%>1xzVfShOHld1t@n7v_?`X&JRa4%I{vtw&;4|J>8v79CFretpaoGTwKL&h;H93-6ZQm5U~7fbxlhxnhg`FtN=YP*=3Ho#S}KV*qsXLYn}?Kz8~OggBkZQ=qNiZ~D%sG!K+76(>Plpy!TG{ReEPJ+M;xGbg1f>BQ}Gjh9lI`BGOVBo_a<~Y+?@2<TvY3+bICfmjnR7snY|{?upf;k<*c3jtjgECK-||(blhsqsZ54Pk~$dbD74L<<D9${0^iX|X`2L9c<tlVET3H17;!$db0vwP5aJL3Wz-uH5Sc3TWL5R)WfT?7cQu_cQ1*%RR{0lQ`dxLNw=~@)Vo8>vx6uf~W7j~z4442nf@YHetAoaN+n`;jiS>zZhzIy!@Yr@_a~|}@(0mAX!PHL?y3}S(`ZFF7$UFK)>5bb{1D3?LDPyh)IY3yEW`LA(e`q%wgQ^v%aDVnuD};UkVf~{>OntBS49lVrQWZ5L$}O09GqIH{SAHh?hpwDd+$5yC(~uA$#$~YKQNfsd>zBX48o&ZP0-PW(T@)@WS_9AvNB1E!UU~9yL>|3&wOL{xNZ5uA3%lYE%;H}dXCfD!v9EA8gz|J#J*P>plI+?X`wSs!y*QfE;Mi2^r5}rA2)+@@sahM-b{}mLl^Cmg(1zxR5SK81BuWF6-hX&LXfpya04|FHm0dUaZfy*qVayW~rTTz8Rgly%d-4_Bzpw$xg9itoK@htmI5FHcm$>$20lixADq`GBnisl4fBSwXh10=U>_3Jrhh>%tz_fGzn~j&1A*-b4NgGkvpzdc_m6Z)vG5{A6?XrzRUAXq@NYoTs7gh+}9%(}~linp7uTC=Y?4s90#2mu#mLz~mO)QU}(k0Q*8vQ8K%w{D|?PrxKZf_ug27%Yho6Vw|;OK1g_^<SqgK=0vC2wv4-!E0S@8NGq(iaW!XQGJ9Tiyc+wv*3<?OC~(^Qf0#vKsBmKY4#oGVrJ!bC<nn-aHt?1{(hfLIvDYGyoS@FhYLDdpycMxch<~^Or{a6_&tD6TDx)<7cALOeSXDN9<y$1e8Lk2IcQn>=gD5(ajX{nblhtJW`Lm^F-Z=B&XMMXkUF_4Vf{AO(+4Z9)>$_hpFu474z8NPP71Fo&Hlv{x3Z%u?uI5e?&FzF)u;O!$USK6Y9_uc;~ic3)`8u#_<8>KNqXBdA>L@j_B-ZwB|G?a<p{E*KU^Z^UQ77WIEb%GIPC+pMTk&qi4#9LCAZc0y5}XNTepAmqPII3pq9q({x|D_9y><IGDsgTodpFm%;u_28MPM4Dz9zUa)jAC}FgD9SmPIpKF|o25%&@HoySD!)=C53V%jpGg+Clic2muE$Nl&OA8|V98(zbMXp04lJE%Bpxy`1-~i-J)7zC;x`!Tf_uG&xNC`~;vi1E20&XKOtR~}Fk7neC_zV#N+hjq(sQ^cFh0e%Wqb8->g>=N>dBoKZ?mToGe4C|D&xCEOpEa(iVc~6cxi_zHjT(S;v2n;j%$8D-qmh&jJAg!sz+!Wjm&Gkx*7SxYc9spHtc82Sr&6n7ey0v?ou#Jt86BWgDp!>p3K*Tqo+%~md33<=vO1z&?%NQ^9KEU1&~Wd7mq?amuFz+oF@snL#GMPZ*<x?aF4HSDWB}%6A1OHd+jkxSp9;hz{L$D;E(i#d&?l-p9`Ohn%o*yTut58%uzfIPoEFybBqp}rwFo`vT6GDyL|G?@;yrFu-MGDL$)S!p4Va*3MV2S76bS~9Zit;xQN<7iiaHBy%!HU40$XTzEj8QDC6)dV!BJ!-o1P{q)%14AA#0!-9YnkiR4s0h$~z3xB(uR*)h%u?H5=IlsI=-UeMm-$>dEY&>5&YWty5c_iunC`Fo#FF856+wu^K`^+prIT+l7{6>MJnOAY7lJac6o-$wTu8X#%5B0AbXb_4DT$Fr3<va)O0_$x9b?%#>{sq!T8G%$wn&K1IPoVf-pC+d$s>)U2&-+sWU#_kNK=Jw515e3c-vEU-wOVbA~Xm(Dt7|I#-VRr>V2G=$MwYWK|)#Y0vea!JezKL1&vpU*_7?jcN~V$g|HU8pHYz56b!lD<IF%MZTsZz*&hqOFU6ckV0GkT0k=PHO6%7#)w6L!a=%@h;P6aF>Q+<0zNl6xZx`p4$f~0MBq3uneZS;IY}y;B~LXou81Tl_5YvgS-v;><|e(%$k}P_j8SSE7nCBVDV)GAhzei#(h#k!_@Pe6bTp4oYp6go1(se8<Bc|kTT}JIbg#qm4lO(bvBz2_-w;_Ho&J_(B#2q^KQk@_MDg=I0$GBmnKjUJ~1wJ*}PDw0vHJ2JS3pxtn9K((gU9p_HRhd-Q)0oN{)Es)beNY)<^9{@`wO4<$o$(dL-D8H`Bi#ut#N(T07$0M|7X!RW%Y48h+%V+mSdh7jR@wu1G+Y%t)3#qZYaJ=&r6c1*3?SP|I3kNh_I{-J3BA;aH1}&XdFrd3w<-t&fx{@6)Bv#*R`nuTUgEqF^rP@e&{cJPii#0Q#)5wcgKIvz_q$I7{*&Gag{TD?E}eoC=%O;z^O%K@^=nZXyh9HBIO!&HQOns2~UN6&0`1aaaF=o^gM>$buMVzwwAkQ->F0uej7GX;?#szA0d4if&fPt;e5XXPD2})C*~hpIIO|P`36d_0r2w#t*iB0c<`}o=|*{-z#Kbwy#4xNIvyel{5k`0L0cA-!Oi>z}b9g);~DK90!ppQxZ$H92>K#{4W=1CD8f7OeB;+k<R=gBlL;4NR7A4aM6bBN0MR<qr5b1?+bcyoD>h54Ell_;G+IZBl+;v$8c)j$(epg!2AAy$n+#yC%f8p(ag2n1jMP(hNnBPNh<myfVHwFiKIVm6k(5CKdRQ+Ib}blXv4L(!F26~N1J;3>@2d3S99qRn<R)#KP&1`a0yFD;tmtMdZ5vuRt4iUTy&-KbiON^fl|$HkS)iV|GS?wzE3vL9)s1szOF)#Ib*qpCE`2bONIM6RFG_CWU7H01RDb?d)YiXFo`HRkR%KY3=F`4sAo2W1Fz)!K>s<k`$Toji}P65R%z9&wMGCiKr%BkGi84wiI5#T=!Su=N)FWn*#nXTolgY~wF(^;AGkjh2N1QpJP-Ek!i5F3>^48&q%y&2T_>3_K*WIt&ehWEc$S#+n*9{w(jcGREx0s?rtsRizbJh*)p*uuz++u=PU2QH{>oF2CP^o3ZYh#ZbaHF)@}aV&#*)5?4{MOt3J_I`?K1xZVOPB3B-3$eI-d@8jQVmv63=HX4?^89-yZk=HAT|9kk-T#YG|OEIt>kd%3IW-q$akmZ*1kk(z}lz>eJ3<y>g~WU-?O~R$fI0gA1F*`gpwOy{(R^`ou32qhoUoW-%EKltH6acheY}_`d&I@8}!tn{t|zn0$HI%QGWlW_4`wACm#G4<dI1g|MXq5)x4tW<iJo`rv_gd7W#-1Sev3JkJIQARr5i3S}3_si<(y<<dYG3W^F?0kVz`3wYr}L=kbhI^B*4kp-dfX`BS^&WXUVR%9s_FD)?4BEC;|G5fZm2LnV5OhP5s<yn};Fy;88hi5e3AXaFL<RB^FRI@_x0E9up0_xa(ygrpu()D?2cfqC2P3b#cal5AY7D6cIZ9Gew0|ypy;K1Aj1p%Xw0US6$6Cw~qTrby7+;;T`LP>NmItLERT)rkchxIfV5>14Z!#Wsv<%JY%)n=&GhS$8|-J(9IbZx0x9BcbXg^xZG^-MNo^L10M{XF>Gy1eJ~d3->aMSLb2&t@N9h87o$pKCa5nM7@Lv8^#w(e}>tGsi(8IgmqwT0sF(C5Iu09fw_9TwEx9h|>)xSNHMlR7U;v)5&NwnfQ1!A&vi0NWiXvjSLV(K>|V|0*3_;5~VOEKA5!`VKP1*9Xvirdd)O?6CEF}sem3V*}-fuv&LB<7DsX*j>2dTM6y88!C2^ERA@s1(gC729DpDWjsl<vtilHjMSz3_#0L+G0|qijU;tUzfPncbl?M-GJO?m{baW`}g%kr2EX>h@fg<Aq`T%`=m|Dt>n9ahwmG5+rSV%~Qr2}H~4geBC2F7Bj!=oe}1AO4T);;t^KW%sQ)5~APTd3~Ko^K^CU;jLJ#I+9luNRm8@oD<)`mfeC=S_chU#Xahm#p5rv>E>n-#gtG=Hs&GtzG_${rTJ(*REkMcB(GFt7GRc?O&a!iOQ=n(;crr-On+bo3A}}@lwY;%)`~cc$X317ZdR>@AA^MId!FaA|oEU_bW24ZO&uewJZ5OSGF(oMBlyC?|)Xu>|{*t(@WNWWlwBmPrSQBKXpXLWc0P%o4PJ+M4$lzh)6*wx+br_gD@45tF3yg8~Gpz59c@%5F~MdA)3p2+KaoZo!a2WLRie-BT#&P>#V6EbL!H?=RP$s)nbqaU)uKNqoFx;=h5(JKt`fDXhX!Qa2jYp;`-Issb20VU2i9Pyu1drp6XFR7U+Trxsa^p<5(y#zm5VY)Uvx~4{eW~mt~JLFWA?0GtW|~U#ezhSYAQ7`Z_Wa77-322Sgr3BoIJ}Oe92Dh317SsGfxfiBi*t?}MWvDppQ2N(xpmLP|3BVQxBOgsK}TUU8))r!_W?rx$@CBvQA#XX%(L>G5#RJi<=mG#C;HAza8XAnq)#g2jRYAPESf@br^2`$no>;pN?nU8+ozMoaSOo8lPVpR_nDN#UqF+UFH%<P@dszJ$f<q}Ym(g%lBp_HTcNl%zvFN|Px4{wR@8whK+ozsXfpo=sbao--W|UXa3apFMms5z$s{S8oM|r^3hr5uXzZ|0WWI*;qOL<F9Vishe-9MzAe49WftOUtO=3T^LQn_2m6YD?O8M!pZmme{NUERB0DgQOeb*6rD0u<7r{ZFshV9nPjj@iA14tg?ms{6frRUldP#xMo7tMU!PUfYj}amT{uC}WGLS~H*GVI!%s$3NVM7<u}c2aPMoq)PWYphrbwbJW`F$3_tYzTDWi!g5p(oYYNc0Y-&Okejv`4T{YfWJv%zR2_A8ei)AbtOv`<uw?{8f-SJmjd*kG`pJNb-%j$^tjBlkLnS#0U;Isb>q{#@h1JpLY2?~|80Ii!#dmJF3>>nL<k2Zg2Ln^Ddf>Uln->rZrFSNYq!7g3$T<e))?5@BjEK!XSog#sZ01PBxfQv(SQATTI^!6ZQi0YoAZWkLf66NE^B2M;6%5e*nbFd#xi00#{qM4|>0A_+`rAOS*@z!Whk0Kx&3sX;V}2#8Q5*aQ?fh;RVm!2^kaDKY@%c`!u)h=?K$B1EDHMS=qc`upg&J2I<T)KpWM%i`pR-*&met<Sm7WZb!3w(B|Hx^A;hsKu;$9ldMNiEJZ79TY-$R^RPe;&r#HzsB7B=qHHmoFym8yRPv(?ZwQ;7ddc%Z29zi#=-g?=s;Jlk9SLstG|~q-XZgjA_Vg2YB$3h7+VpgRKwHAiQO8cbasB{n$AcUd*h_O$hVjaw7l;0GTib;)LXrl0ky(z8nr}`UQgn4Rd4V34K=G755h5J+S>swFna-IQfycUWH8r6%obyIEM(g|g|tnnT-8KmR|Q1;S>xE}uTL-<s}wp=28#!hQkhH?-YLBaj~%!+IUnuEZZn^LFrQ`Lj$6rYPQ-{Jp<a|<=dj^kIYr)<iN>ssuU@v@W->C~F+y)dN7j}$<5aQlo9%XVf0lYxGJemho`+IgY?Aj`6_N`Jk_ne;=j5?t&FhRY&pkXp&6@9>HJh5MV{)X0-<2wdk&EQ2dqx#0T6Q!oFc%SLeN}IGvF0n$nYu8G&AkN+=D{d79*p9NzsGS2qs@8nga-EnU47lR)vVit6!TZ)ZRH&&SE8JJV*TaF@Ggznk2`VlbTySaZFi}q_3>x!wR=Z;YW+_-9V3K@0hB00z&*FK*tt#2a9*kJ%3y9?Jsr_Mx<}U=A4z+M4a}&R-o~oOyU#wFDB-h4xXv8i!j%|{d68Ti)~SLkG1n$;zGVXfa|<J{a`uM!fM`G<5SMPkoAH&%VhqO8#mi`#Ot^Q_NT=j{&X3-XK^CNuVCU<C{JZ<)G32FqI_!rMPniBBPB{BC=WL{QHX@$-;)VTOM-!>Zhf(((Hk`|bM#FT{Nj_RS-Az_F4n``q8zdVx*hT$D_ovh)6SPV1_G7)q{9KsmsAhY#6-|zFI4+FSBym1A=gZG%IPMW&<+E%&csY2QPLq-h)$F<kCzLI%a1X}=qe9}Li=if*H9jyNBTVKE=*!R3{Ly7DyT_8VRP{}muRL6w8q#FAfPIY2l1tgYs~t?^aiRKs-q1i?vr=&>^5<oy|2yZbs#48P$lg(O$lLS2=cT^z9L!sYp3F_=t?@sYIz2|onrV-A$oCqFO{4bC<FH*V#hFuDV&?scbh!pupe|J(M6bEnay+z4H};pji+Ykq>6tR!T;r(B23vpgJdM?nTO0E>y7E!o_E0T?;PW&Ja+JiufD}$eh{ZrAJ{*ETg3^6*Hz_Fe!qtzi>yO{!cC%43Cc0y-+>biDKKi2KR^}hfUNSBwN_rMPmUy+=qT1y4p41r#h_ibQh@>6n^*TwIucu-6jQ3<~NbIax`|LjnQSm}%wG-(lN_qSem!n<X)9)o=Rxlf%M}1zmF*Q^7l~o^2bjEVoNv1Al#8WTMud_W@<rj=;h<ecO^Y+9S#;tdqKYG_|9d%*4(O`}*H5k3eCUS2bE*-YH`RT{~Ri(DN26Nk|&Yik;MLOy2bX~{QLe^d0c9(R*ei>@7^%wX15~DxQE{%=7TylOl*Oq8pqavbGiS~1d7yL}s?IRSyXY_s#=G{$vx*tA{*#*<<>ro%)Ur(K$d+fW=+fmW|_8RrH7yI}Q*Wm!YAY+%g+0^+GRrNM^Z`sXNs;SD*3U!%b7b6vmsz`C$Xg3u20bF2VnhqR!p>0Lr6p>ev8(L)Hy3~_2MW^{(B$tC4hyuc3jlo=0o{H9=MeD`>tnS*~b<}3%Kb{p3i;q9IFr3ecb-U0uDhv<?iHQr7dYKY-^5JFU;^DNvyQxe4G17-4uYcL7l$sM67!1#V6$%$i(p6F)M=`ErLeR(KDGSd<a}P4R91*|@isr+^=@7zn2(j=eLU}8JFfJ@em<~+{NCU!vG?I(;VasdcQzv&i>Xx6T?fg(Fdg%DbdOAtx)dChT_0I4XZcg?WT$&3;lxQW2N53KsYuDFvEE94rSAWo_Yy7mt;KQhKcOwiiJbw1k5AF3)#C5h=Npx+rUAh?a+)<rS1kK0V{jiI9JdKi#4RsO*ukrl8K4;o!bNxQ|RTZ0e<3<&;VH*yF;mLIxW)``q%Jj-){4Yj|yrLSW?n%7nF+IBbNRKr_q&IRv#I8g|V^oI^1>Gx|O0u933kXFC<?a23>E_GmowiF=keH%MV1=C2p*vP;3*FU`uXX)%D?(9mxBSxj#5Grk7jzT$w`9giQ~vq+!IL~b`nq$UyUlr~KBswShI>n;zd~)+WJYyGb!mR|?ERL}{2DPivs1#gVVCWgwf%->p9iKteRgPQN^P(W2%%iCVTPezHyW=AX)=`A`9ADjKc&~c{@JPU$mOZ#XtGapL9QJu)e?kIu6OpX=FQ2SpNA0G`T5GJbbq>33Xw>{X*B(>u{zycnr}XIFEUKg<gLBDGN2EMwV@CU9&4`{@jS7$4-ePksr8y4lNuP;X7w~U8YC$vlRL}rzE;*(=gzk<$9$Gt)XnaU3-<O<Z^Q2BC7diNp&}ozwqC~&zM+7G4FxD03QX8gpuvU$8c@e7CHpiN^^Doo63<Z#0&dG0b;&FQpM*t*q_`*z1}>cD)0|+Q;hOMGOquvUOTQG=<-BZd-K7&`X5hjkHjty7zNVeLTagsCWUl!zyCa?-pM|ncwOeGvR+StyPLC<utoNxF=Fg(|8dJK+j)#kB$PGEL$Qn#ubBfQ*(hO0ky#7ED@PtyylOfTOtXRT=7bgsF8&tRv&G?Otp1f=6^}A$BphCcd2a$+_2M-uXh>#2zV2VTph+x1(LWBrHBoa-xF04j{IH59WH1=DasDlOsL?(^X2ccl7)Rbzatt$Wk0dxS<KmZsPl1b$8cr+kV6g8|n)B#G?3lGGzI3XerfgMDRBM1~A5C8!L0007iC=-g6J7H^zi-<CQ*ePsn(QE8wJJcyf*C(AOC(xF~Lu`jx`}Jk@N7eazi2OiLkO)22fZiMqNV8}sa*ut!L0Ux@EQ0`FR40Y#@jGx<$X~{|YQa>6QN%;6`a79RkXQ2h`H0}{M?#7R@<2`<RIoG`k0LCVxJL{pKfS30*2myA8*3UoRVuU*xE?&{Lj6ypfC(9eiHC{)%r^;9KX?TOp)X1{f52IWw;mRzho#D1un^{DI7J7tyZ8fE0UXCB=1IIEjd+9|5hrpQY`FP^U}#U!2wNC+Xwq^w3Phf8FE|tvp^s3|z3Du>(2Z$N7NTp?6>|ZLT)p=?=vMJ+&A>$F6{991lZ8+c#O9>ctB2{$*{&ucIi<`IBCa+jb?8qW&(GnkR|pw`i8d?68X_Ep8K7b3rQE_qo9qP15FK*rYSGZE*=)O@^Tn$_h6OC2Or;St*fJmx=w|}aiHpKnM8P&Evb20DBIs^VUG%`CW(%b%{N8i53hfOk?Y=xtZFza3GEk3pBlLJ1-HKC)Y15WgdNd;pLkOaW#FzmJ%T8c^4$BTk<bwP+$E=>Py;dX8#eR|n2{aepUD*oy8D|pV38kKvXP@zT&gzBbcUV^gn(>(6jsIYE(=KRNb~%|(sY|-Wf!!ZC4x+*S?=S0Y6Lqhc>#sbhY%I8ipm$RF232oFcZ6VcBlm!Y*lzKpKW>3Sn53>jCt>F3VKcL2M<AJEA<Mu2%zUBR8=mtg%G1TSw0t^mW^TSbY4Tr1v%@vZwrWLj&Xo}4TZzO-{^PF5Fl84C0R-^NGls^dfl3P>t+(U6YPRpslAUGjvKl|M6C!+kjTE~9!%|vAMhZQjw;+sS6yN)}8u`BGz5cRsf+cYep_B|v-65$drT#_J1R+&BTZxZPh1VOTae(TCa{Ond3HP$b!SU68-ieI?O?&U7rrhmT#}07trRN)ia>A#toDebsqu4ELGJ}s`?@{$tM5QkdlA%gpJI7PM>A3b4EfcK&6q;r3>%4sma?duhDKabk9~%U>j%G5g$DfJTQ~cw7BCG}wIokbvYiCC!#Q&h;H*w$WVMQJT${|ai?Jy_m>c{7_t|qSmv;>!hWVJHUG3%pwZmYY}TkNncu7faG1J!s4uL5(QAN}^<evjMrNOas~=F)NGT--42ED3i*OG=QXCcct$m5V~{HAy+5^&ka>2RK%NaDzr#L`x-hb`MdaAKkPhuuFl2_SpMF*g=a%K@Si_0njnS+I+8OOLPl=t*z&RUSC+!k3}onR<F32!s5Bp+Z1tp`6L_!nxt)5%Fd(zC5v9Ag*>GSnJ-|YSuPV}K{=Nq!@zMTHPRGu`08-tixgvK-e*4e34=_k)360n90^=V-MV9ZE{r?EP&9p!F!eyr_W;zw@j48hLkgqg!$)b0BFFh2QYe?!eF26_zrPgozcfVQ%zxx<5oVak0kSD79;sogbB<kWvz8z}>Db$Pa56{}>>uzWgnq-S(azN}{c{S|L5qaJVGTPk--IadTMsE4|G%nUMY^kxf#hX~={ig!>ztPyZ*W;~7;cxveWGj<@sgCbQ)q)K%sOn9vTa$Pnq@{qO#1BRbB?+V*U51CVv^JfYm%C-5o4`Z`DNi?_)Ecxo@!O_3bkJcZ4TB@!%_hI)2iSfY&p$uO=9S*c~rkQky+K>Q8LMu^#!0Zm$auGzzsgcc+8rkZtgjD3Yr%L5$vUgZ>dR`lG6L-6q{b=u>oK!t?#}|I|GD<cwZCDUmU>P)H)mCINo26XWtaNoP<7~sg_tsKroxFfG_CcooxtWE(*9!;$jeskHrT`ny?+Cn)^Du54MbI)Ny*nQV0OFMZ28dL*>(LqeCrSgFra+pxU0D`<d{vA%I45FHx(~3?v5<BX63+HV`u<=o)nHL+Ov`R2yx9tCnKS)flb;biv1u2rx*>JPUzFggWS{-JvBc^Mweil0bz0+2$DWQY1}dvXrn6mqBoDCo>R)LAxBny=BBP>SSml0!t%}l37vqgLqzbR{d5U?#^_Ya`^lApm)w*xyjIPVjy{6?w9Q!U~U7V?Y*{wS>6a6lqOGqmqu)<IBwwmN0UU^G>kYx)zdN;vsS3t&6N9~xYx&fa0J|7N^7~z-BIHF1j^c+A<^F;l+^4=zfb92@;YKbGh417&EU|pm+Jb!c2bRAcJ+<zt`HuKT{)?LKG$H5@ylW&zAYjm#H`I_rwjQ1i0t!NO56F>q3OzxT}WNm^XjRE4|$l?0s3lgbZ4qIDB=|TVa^H-t?V~?kc^syt=o&%k(We#cs-2{9vXn`5*x|ydqZbl6Ce;OZ+IihJeT;sP1h};CkUpYTClH;vAji*I$F7~S(&Zg6eH3r*f+U;<qyaite{L}v!u8WZ+2HrrY%AY=mYMdnofs^MPm+Xg@5m7FTUY$a_(Mq?xV4&`7}HI#!HAJcPewq=-n#sH}|Q$<s~=l?_yWygzgI5N>4qj8+1zlpK)A){EN#jG3$zi_g>LS1jG<oZ)KQ<JmUe+?Uh9=_jlv;g1{Tyx>zj?U`&So`9_%^q&0262nfxxS9}gwC^`abV8y96@1BU%=7C8qo9MbUkO>pwB0)j`xv1(SP(}2qwN4~p!G(7Ki5qd9$3_v%nDV(xIz9wMkyV7DSe;at<`T8paO8Jb@M9GA9K|%P-Mx4Q`2_&cm2DkPzK`bsGvQF9<ITiG3e-V<L=m3g#jprdctt)I>X7if6Mtod!}SQHQ&D=ySPbg=MQANI>HY83Y*X-qfCgH_wk#s2AJKq=r^5NqP-TD6n=(-FY*}gR!<k3$GODdY!j7g&I-tN1sB#Nb4+0FdtU%Pu1d&JUAoAUBF|A#|t%-1QzJ!U`W-Zo{jV!?XwHPOVio0A4LC?ce`L5<;F7!M=zhR9w`|9hoJ`B|$mvS@w5z=VPjJ1p_zMK0U6D3BVM&V@=OyONQf(>%YXq@5pjqGe4z#wZCxuUjN3xr%~gJOd6A8z$91o+n%Wm@a_8@*%iz0LZAGLLF<v1!*8CUL0D$4D3SxEH}wwahv_W7^lf(rhMZnGB;*@8w<F?K@X#?dl7W71)CE?kAnfDKb<TC|COHCb!YK9}71)r^MVj#q^3Eox+jYwUJ2gE1nGYG#qE`Ou`=H77m$~?EUI=W+e3#wbRKo2han#VailLkCNkBH$Hx0HFNG&t_qgR`8#8uo&CV++;~G-k|e5nW34p6^!F5&0r*}aLm;=vMI^~c*k|p4DjrIUOb2Y;5dp9>v`Bv)eWLCR#e2MJg)GTmf9Sjo2HOMZ>0<=WmGY}V^s`{w;DR{G6K$wnrv}cCL!Oim;$~tcI%}h2RY9$y`@rex@ateX0!>uzmS&7OqFlDdv8f+HRoow$tkDaS9~%q81>0VaxcWIi1<pTbj{9#BAlaWXm@{--g`atWd+E}|?G$R!z92H2azct)ytx!Wf_66Ue0*fxj57j!S<VbBuU}v6G-`N6apMI4SI9H@DH`9SU>~!I)Am6o@^qiZI6U9F7Cxgs2FZCM_Gb-tweP$sKs}^Wb^10PNoS9TlLG6T`V^W8cXVYPdRqJNz*QP74Q^IyVJB=Kg1tfJ8y8o?_h*t6pJCO6nuWxWwEVvVO#!nwnRj7?q!e|Yzv61RvBXrqgFnDalr#NUjOAdtq}8LO<m32Ft_;gua-`{>KphSR9s<r-I}a3G<8+Gz#?N2w1?QUY01+LCu~_==fhnn*ne<jc7ka8QT1mCmOROp)E&Yv+_{S?`IIsu^3MZ#;dey&SsI1}mTT%WBATyTpk~sPO=MGg9{N7cO8lff;^bg*Q@Y1YVzf9bgY$D-+&PkQEJ4R*t3I7ZHkJ_9<Cv~a(+aSS|V|GMi+41=3ffE1nfY%-PvX57}%?~aQKcYmfBGqs?8S@^53Y1rK${KfkxiW7%MpmM%Ktu$^TnDB5I1`t9Fb>ehQ$VY8x-1#3>TRHHlIe*7{U=D&^qmt7rQ!aUQii@-Bf;p8o_=CrswXXYP6J!SNOZ#@TZUq$^I_+IXrKt@UCy6v^n~mK4^FMEo`KN*fNNyFLsk<9tQIft=Tc+^v1hsVs*vpR+P*L<0u#wC6<7!IM1j$_EIwtz3N?MT!?LV!sa=)%b_XRKI`_lK4tgY2Iq@h)5;dqBeg`Lzuto3GhJ3-ID%yc_j@|SduSX**5!Yf!#qI?gUO<+UjzhF$Cw~E3k8mO?7kv39P3~y1V%7E5CcK={Td{1bvzK;;eFN$K(W%C-D&#|&EYBtg`uub8r)OJj#ogh}bNSvTi)M7*>0I~~#;C-0S=oGWDinb5Z}ez5u~$0Mn`F=4N`!Q_U(oeU=g&t+tmgwb5x^@5;J?o_p*leHs$j0UcV@M~62nnk+VlTPnolOpWz{k<lRUx$<5HX)vz9~d=sw|jH;=7mQ*cMc%i2FzBB$s+Ka!HmcD78V68C-pYI+g@6nHEm)JC}#R=K7_kWe5supXMI>;l&P6i(caf@h917C0TpD;#_DcnmCFN`sJP0+Y;fn!ed-4$2vvIKMAq-#orz--XM^CrJgJR|aJrp$JP&;x0j?-O{)0^Zeq3rSCjbTA+s1Vj;`lh~F{=Q!Y-2Hr0Lgf!bxd-l{(&v+t+pbuY66QP)Q220sVWdHQ+rdeV>z3qkV|5LJ?A1d_kvuSe@X9t0{TQU|w7+RbY(!^+}pL#?u-J$dV|VKF^4nTQ$Pn&whq*{TFk3@)5;pUS8mHggSweNa}`=}v6xZe2~1)X1?*;y40^uR0mE5P!IKX&O*u(zGWI|GKMdP&xEDhw2q(XArV4ZaOH}<@Ew<ycvtGI<nydr$|^^M-U}oKsqD3mz^lTc3kN>z`qJnwgla~oQVpSKJ{N1ufQiH>Qqs}>t#FcxW+)CSKhRsB?0hz(v>-&gI!#e)t@=KpHc^K2&{<v(S*0bT_(mTcy0D?+Jm-F`@Yx**<rQLzETpSh@GDT5iF-mAurCki@oaEO+L4ZI3`aOlD#ACEYlm0K@=&)EG9x&zI$oZw&a6nSs{GV=!HYYRN1-?Go}QDOy!H&oRdpbu*giqzsWk-ZU&Y+eGNFTz|U}S>*o5SBe;YK<9Wp*A=*n+oJK|$u<nw>rCBoN>^kgX%3qrENHkt)?VLi7x}NtOcXknO$_ydIO#Rm=#3O`E+5+vbcU>rKHFfWBQwR(MA?TPFS5~1b9L{jK(=!5Gxz}uGZfb<PHVYKoLgko$<#d{h@7?*XB2Y2&M+pHFS*4Q;L+j8qv?qkjGXXBlk6S!93>9kBZigWU&!r>T`?PGl0>Hm?2*u*$oF!x<>WQlU2ERvr2$k-~J@I7%ri&9@xe_~w;r9|XWe8M$P^GsL7?EV+tCfA|Is(NejLEO;zL?xENEOKRhi_KnDP6y(UKa9nE+%QJ2C!<C=vvek$DF!cJ=rWXca@P*0i`RH1qU#E*e@F`U*IkJt3|}zuT$mVZI|m=M$gECET)_H3=m<_He3^;AKpp)7i6CNtE?m2lJ(ECq5kYVxfU1G2AE=~{-Z*CdYVWPq`GJbJmy4*xXR$$wh0X+e$ggtY$OoU9Al(S_+Y$xbaA^N4I)A0;}VwGN8HN?O)NvZMq3b`MX`L1Sh+0<Kv}st2Ig=@Sfcu=9v4vlf&-%o`q|<9_I6tHdx0*bFI5OPaRn)`lYpYZ8P;*5mCPP3TiuY=BMX01zLT<xJ}9BtR?HUF9T53GHX?F>s_3$9Z6W}|GqN<nQqO9nU*0V)k&)xukuCNiy}|?h5__xr3~sMQ$}R4YP!0Pc>4_+&r2~1bfIiqWiP3Sb4&eb{q7EJcEZ!6<vJwjTn#So6sY?WFd`xuYW|>nHg(d{Xd(8Gw>TIaY1(r~Z%Fp%&JZlm-Vx87B$hx7IYpo|Aoun<Is~y*?guMPttD3xo0q9CMy#le=ak3zmxlVB&?Qx&r9PA@XD4Oa8s?D!tH_0k5aO~pUTj%uJ1)<`8`!)L(fCioi8a_<{$85P-z`-b?c5^~T)q&XPtqKV7%^?ll%y5GDOy;W<skQd+yDE@FPBTRY!MI0{fT|JO#EaKqY&%HI^&ZG^#a%KwI~IbVRC;z_L$ijW$Om=_Wz1-MC9lH<tw{jx;w}+B4-dTs^wKD|Qo0dplhZ?AhV$6ZCNjypbX^5t*m(KRWrUV_zQ|O|$rJPk0Z%MQs?proV~L~pRVg($;1HKJx)={u1ye)UH$-Ff-dTbS4KFH=Z7231WoyH$41a9#vYBURkIk_a0yk{%gU)+m&n6GO9GIjgBzKS={=Bc^;fA>=;wOhFgLf)qJFKNGRTqBxJpqW&@=@al8HlF&-*+FyHP@{4h^YWf3KI|gjTLAK@$wfK?6mCtI{NgD1}X+IL|1~5tfjAS7nnMM$j@6%kZBi9YO}7GfehOPdsv?eOISubckq=9@VTja4d^gRHQciq2fF;3epC!@E2zu-0Dz=^NFi$Af@G(P7NSex57;$whrQ2=nKt_*t^ZhZv2x!JS3wBjvz+@VyGezNP~qOK7@7uaRns$UPz|DSh`Q`2-g_<vlzs;(FX0=PlaLGhtWfh<Ys7i(yihp>ngV}wlnpRpB+2dXe}~8)n&}wz*B9bGyILU7qU(zg!gW5GY?p?!rO~fJm!ZUH#BUzo{Z|GNmHb7E^#BP5pe5)jVt};bf0ZFAh8ARd2@Ckt)4H;W&SVbJ;^paai|~qBzlPd6?b0)Losl<|lv3QSHpPzi4u^8%bH#LU7(pm{t`=%Jy_OJzk>Vti8faF<QR6AsyK4_D%d{x}E%f}DHS}mXhdRi!jM`^1%4!aaBrP#D`h<IFI$3(H8E6%P+00&$5<t4&Uq-MG&Qf*hUr%ro!@k^C4zso}VL7X%RUfoo)2A8QPGa^PpDf56bLpJNwC2|oOKy6$^X4xns6kEvfytnK0W6)2v6i$1SLQSsr`|REXi(&T2#kkbq{vshd<!FtYF=m`gci)NoH)4<1ThRO*MzXA3--`en~lZ~5oH2OnqBBYhG>>c3QG;Te274&a`E8aIzUKoF5z`*ragZ`rD~F8dE$U1>ca`Oq9HS*I=wCAMD{|G{CoD4%7kP$)zvV1DL8kBX*T2Fa90mc<x*HKpaV%cPSH}7P<_B>1+Gq>&22+LL21<|i}n`)NGMrq!`*0_6|>_u=)#|D81{s8?7ud+l;@>Y6-B<>hk~AjnzGwA9+wCb11!YdVfz14$a40gdn;uwOjN`wZ+<mk#t;Z3&@mPOPgxS~L>bzT3^Sk6q!~^q^p6DLhYNA*&2t^Amcz*Op*at5ECUZb8jg=Ogc?qcTd^5ljhcCnPQb;s8xUApv^AG)8yj^I=rT34$2BjbGr$x{NXtFbBeAbFaX^-EmfFo)6@znoK*ODb310dP=??Ti>nd{OAX}@*EQpj5sv9dI+b{S>?nc)cknp*r2^7;7E?E##%FPlMa}8?NaHC>mGBz*{^~{+QF0u?=hk5x@ID#nermW;11cd^iZUO_j-6+~@mO_T<6FHl$FaGO;pfM~|k~qW44fzYJlrkTLTvaw4>*5wrQW!(ooCF~xFh{|nk>|5g2P;kkf@KaNyO|F*3BF768-`ovc7lTpJB~{l`A|(#i(GU^<~I7jOTO?)e8a3&p<`;L0&ITI-V}OpjDWwG((vH&REY#agklaVf6D4dCY4@3&JsMtIH+x0i|So;189xFuRRW!{y?T|vuN<t1tm2R6RTO~-6F~F?+-uRcQ6fv0#FJ8s&X4e?MfXX>MYl!?7DO`N6bdev@>1`Eey!NalkU%^5{@+gyq=Yi~|VtdQ(~=`p_F)2xi_v3z(6tKHLN06+feO2uWNF7vp0}7b+IbYTQt4)E+El^wGdr3r=nQ+&h8OJ+ZLNZAcaQSW7{Gn-u{<(ANz#V7*dYRa*|q^b4?HzvCP)ch$J4E!ko$Hr|zOM#=<ukbLB^Q(&X9(l?{qW7yoG$FP-%(+?379x(Ii2%Ii9WDdO@O2AS_=_EN~7^FL_lEGk=MYBt0M11N{L5u`?sa1{*V<ooiY@L7C4hF}CKQh&JD88_apWxfg2@yyDuNT;h6a`-w>sPLgMutT=a)DK;8GqQ?)Gj(O{yG@8$BK+!*FzHmYlu#;>SBX{HW?^xh|2C|r<+kLr<u<^2)%Dx$WhxlRvT`S0mHv;9u+Nn^ei0Do0?uzV`O`eG>GS`*xyASoF`D_x>f{ywObJ4Pf?I%=BDuQg(l>Vr0Hd6ckgyMFE7;NgETZI6|fYsCbz8{4zncJlB2pTZ32eD!Pp?@L5-Zwj}`OM-s-|b7p{XHY3l*XAcH&50HO87gyo<+4AKmUd=8?iX)%@ri@5abj4(9)JaeQH+{o5u$J<B6FDIPS%ufLUCOPf(D|O_(OZ8<yN&1FS0gM;S|261_qC0s~a;6T5^M~m1E(;Zf&O7lRJY0FSN+-uz(TjBH=q+pk%N(!fnP1i;g>F<sL~x~3i?vakB<?@cJvB#@!&Ww!Xa{6n%P8?aCt{RYZG4-t&@*={0}%<PCdxBy+FT8=$^}aZNA>~757~sFF2;nYp((g_h|w8KBU^HJ1)Cfs?gH$xvyoWx8nYz4xln5f7~z>Jzy+4(Nt5a%Y`ew00@)|X9){$4)UzqJ`P>df2{FTAIwRCEl4T{2jsoxrL^I_&?EHJ(Me<ZDMzcXdv6z_1`~CI$Xd=zp)M!bFiEz(M4PariMrU)jm!=y()>tqG3mfGYIYtSL4Rop;MchBOQi18;q5=%spq5rp=t-mI_w4vy7ar{xfC9vKM2Ao@!&D<n>1oTD={xTe18sp5%*g(~4w@A)v~M;sq-3Yu%nX#AJ5Rb@DhkFKl%KOnl3TEKp-XO(&*KydfFIFZ*MSh8xiz$Wl{%!+Nm8XBkU_u%fr6kI`EjF;wW@{+w(7WDr&}4$v#10bZL(k+I_=Zse;Pt-GbxEPa=}_KYoVMb*rGtE^)go4#3KwHyq_)~ABHICQ7>s6l!VtB+DInP;O^9tKP+kFK?m-984QRtUq8+vQ6%KmV|U*89nS)++a(K{74HSbG^(5El975`4oxone(441owN#)N&B~IH@p1&b6x5=Me0tRd8=ca`nhLngPHpQ{Fd_H{E!aL_+^z$rP&S29b)IV2qU5f9Hmi6tCJGBT~{g2KznXdCT60n(1LN}lpkqd>;O_24@TpR1^Z_a8{&`f|BhxL7;OxYAsH+^mJjU8l>w9Uc4K0ET$$rz1Rf;P!jUkX(WIdY`CnZk1|f&56+7&oQ^#rSYkCp*vkE_i!)c+t<I0Gb=KXTQrG#Cf^i!n*zah&^kSk@6Z%!^&9PG`t{Z2~Z#4jFhqo!H5FST@P@sKMVDEn0+>tu8Iul_e=BgTTpVOGf2k~0s#3-li1GqRTd+yfXSo4nFf(;=kxiZ~?D?C;z5y-Np7Ct#jNynt1PTjB5ifD~>$ZCIkk(50$ikpL$2w){;FgVC#}kzI}K-A*3}BIw`*P(FC-O_Xb?QksJAmX{jWSF_UB%zQb}eV>kYJ&Fd=hP-4NiG-j#lxNXfXSe{zqv(a*0Myq#ru@=_jD8ET+J`FqVC>23z`E6`q5LTlNs%+Zd=0%>qX%YzVeSyX0G=X^F}SwN(WwA?rTu;YCd`X$zt1x~>T7ytirH&OAS$MOE2Q&(<_7KXYoi{_6c+VMtMB95cFrQ?NB#tcxS8uwa`_fLYS~A|P7cfX*%94iEs0Fb!jJn{)u5-+AXawf=2A$16Y^3Z5pG2V3f~5EKeJqPo>Q^?1EV_+0!Yd(PqbD$WT6%)kKG^>zgEzSej-pAl;lz$fB<>YbjHH+F=AdfaKMA7KTbyip+Cq6HC6=vk8=NK@}7L*$~;6lpU<tJ)YBSPbPgv~GM4ED?G;}mUg_roiZ1LLB{~1;j6Y%B9bqQ^dwBuAdT4Jd7?GL~C|ZF>*hgTR<F5QAg3X6jTp{+79~jHW#zi8jXbBv6=SN29q{v4W;)gTafy87Wa;8V5|ELWk+At+nK_njo=RpWgEv9Abdb<eM57^3<g1%Rc^y!`vAc?E7awT(zO(DCwwKS?W=Z8Rf!J-;7r|e<s<IEc301d!u|0r^4x1uAg-zb<ki_v}J!1L_0!@*R2K+t7Nfugp}Db;#m^o3(Tay!e@SeETo!1I-ev%p)!&0<I&VZ3tFiL=P4S0)9mf0_3l(ILrfr{E(K^%1463i~TXE>z7mjiC5eD`Jx<W8w*4T%<xe#vVs0S=emeuj-CNUMK8raV++G5=mqe{BN_xW9-KoC2N65!T$0TOh_AWfXE8((1&#xj9A+yrwPJ>R;<ODhR~r@Gft*2T!{fe<@8avM>NEOW|oR_9bv5g;{5jA#gWTy`QLD1)D;N%GFSxYh-Y>_o$RXsU!QJ`1%<Ic?$9>7{C`9Ns;(jmhqOha|F9P<6RT<17@`jsa^zYx_#XT(Oes3}8XP#s5L^P5s&@9n`(!|0<mn}GT#)-uD<?$00K^H<KyL^)o1ihc#6%jsUSkL77M1lMG)$gpi|yq@sP&9!W)U1-)GpM0RETQgtrF}r4JA`ks2s>+NVZ^yV_R2+bY`ZO22`vr-5Qd|>}HQ=9?qjnZOS8PxZ3|VgWY@$JiP*2WuBD(7Sga%Aoufx-|EktRgjWpENNHg6Gw5W+-c$}w533<YC_g5Q>B<D2J*S25E+%$sGBcfM)cG$+Vsl6IdB-COQ9%w=udngjlknT9eG(aAZYXu;6>;h$g{~#3|gnY)z80p%oD-?y<SvBag1>Ca3!ruf?tGuxwXJw%i*keq;FDxtxhjauItrA@`|k-YL__v2`>j9+hYuDZq({~eS{%06Hl$zQMHKN)_u8cHdh4om&XUpZY13*AvYBi9m}WRb;MPgwt<0V{Y!4I#Aq9J1fjc#9tCk>#iY*nYBusr%>xoIU!f~>n>EwA9k6(M#qcl(Sl|v$09b({Stsm@k5h)4KiFYX0l~vMa<T)9jR)m75rF}bQ>>v3z93%xud^H|5e2)KfX;bWF*i4{`bzEnCaz`^<&Kf6o6M#w2;3SMlTw{KTiZwIC<9mce#Mae{*$5Xy2cNQ5yNL(G)YzSsPpvZ0h%1f(qIsz*EI)nHM;<gLH@{PZh2d->=cvJ^`W4AT;NU`IY!zf1yfLyo*C{4-oFZYBD#_8Zy2ph2RX6Z@O7Ub$&sC79R;x9#a$$cXoM(=sLaZm)=!%X(wf1r$31cj**B#j19Jp5#qvUtiwvF~sA9Il_6Hx)Q_@kb(FCXah~6AE;94Lp+EYc+C+N?SPZXyU%Pe^?U+)kWI+`rLp#TG)Kw?EqcJ6#i@N4N?JbIHn`J}=-I%nqyLk?4TQp!N-Y!jic_(u;yCP1T@k}vpUeXW8F&o=q<Ij|5c<Cbi6>|vDUUQfVxQGnfiy}2|eG=w*q%VnqF9>7@nbK(IoLgv@es4H7=HraLpuvWwcBZ{?p;d&RqF9O~rRkX?v#8E{e6-*X^2$$e(?%hmY4SWU_igNIZA|0EBsRjst3uUHYp=nZ7KH0ORGGAI?wehQ~Vjk`hXVV}!GRR5rkq<rBH(b^WN}mW!4YQBqgAth*ZHpXx+H$?tK*7}7l-dc3org-FXmo`vCe&T5-gJY*<@^mw6CxM{^bM|6qEP_@dy67lnF6!B-p*d&dIs6J4;-T*>16Z8KQ5#(A+YnVr8JE=Ji<4{A)!N5;-Y{YynaKVhNH%=VIXNc`F_$Xxu*3G0##ulkEF5xzM8|zGU!dkxCi+RBQlqps-SrpH_ONpyByr~u4~Beq<<;1EQ|xX32-sO5)uFynC?<O0LwTU|KDY}5%2aC=_1lx_+g5f6^N?kFIUp}L9$OwAO?=w34L#ap3@Vfz&~y!vNFa3hukRo2z~NCPrFxas8MI3k|3?GS9LfvZ%{`S;Vh@E^s+eFQqx#e?H9+47Tqdu_+Q-vb7?jOMmjB(#~h)|ok4$>okXrV6STi#nO&T!rjZSNy1A7;sO}q19W`i*m#7fb{}g}r@v66E2(fXD<HbN)RI?Ra#QggY(08+a8sFg{hnG@((=Tl?41ut{Jaf<gMunBcT`9Dqp+MpiuOsT7Ww2&^V=I4Cuv>>@{ytA~5o(HmaFWp(6U9aKOHdKsT|fmmJnO@e#NSoP3ksY;hA8j?v%rP9v)Wtv7$@QCHJ^66c(&&xW%$${q_$-TA}Gqv0{%!^z}tzj2}{4&Ji2HqkvS3a38mTGRWadx<v0Sfa~L$*GB>X@Ng(hq;VdtFw*r&u-w!K;;<lG@@m8w4B{bHTj9s!=)G3fv*JmQxLYJOYhEXI2uy-j*Cv@@ghQOB2@D0jv%nd;eqv`7>rgeW?Z%l=X2eo8e%ItY1Wbtd67U!-pJiEmh+KI-&quDtvEBT#tUa8QeSE}`OCE+H|zy*HoEh_wRH_rWpWPVXnjv8qc<l5rGrNOAGTLLMQM=L$~>J)1=6CWin7YyDtk%=KK%t%SK!?)6Kdw4(qG4Tzn(8Yu-W`x{8+lk(7`Ihnw57yCtYsYdkCVI>&RwM{Vx0?LsMf?}*tb@a&cKmekm_=KkdhOEt5nO9{gJ4D5EZvK3`hL<r%;s<ygEvKScsE24z5}=eh~hh9ayM;8bq4kK?Rk`VW(Z>@GufzU$`6CA<*?{m%aK0P_S+zHjzVuR83})vkAOe<C`^Y}mbDRng*1ml2d|3g&Z6)5M`dq-%3%Ws8q@;Ks~?GcrrwT;PE8=YphnFBui#zptzYL2Bsm$^YRoBlAJZMj1J>+<y%$};TcF3hvB1a`n9*IU9a4qJu#4yS-85`09LXfjDSKQSmMP-7h>3y$-%V;_@gN(Q9_|{^?=oaHN$gpbWv9Iq@?N~DZ&D=WMV2cR5|woud!bP*V>ZvLSX~|YZYm1WZR9Hv#FhmqOBB#Veb==K^aU7`m-vu8bqI($g+k7;rj|V%X*1zts<646fYym&gqdlLZ!394XV0kx*v^4w4o5s=eTKmg_O)UmPd!)i38e{VrYfage$Yh*^58Pr+uc}{`6u7ho0PO#U``eYlXzh7IO)t_2iW8Pc?-bdp9>VBb*O*?l?;U%_8WM+T9vI1pj<Y%Q!10fu_2NMy+#a!#NDS3kXkIz_mh1#AT6q$$$dkGJvGk?ra&yVaOpz#3n*#nm?C0C<%f`<aAARU95t7-{T%_)+?k^c-lWh|Y9Eq5ZYV&gr;xl!du<FkM>vC?)DPRB%}rJdL`ST!ApM2Z4sX^K%cwS?Qj&W=VwJIMbNLQ5DEN$~4@iaZZ1X`QX4dO!bnWIfV`D`(%&t_MWhph1a6(R0<76M@d}hN2h^+p?g*@IbV#G#H43Myt3-|~+zvTPZ-}<~)JzW}l-*@^dVJzOSTxT=ywQ7CACdib_a_%*pU;w953hC(MI3R!Hi2aOs34*12`E4~nQWug4<v@o7)u)3#qVi5zkz(MH^AIWQ6CCV)$l<lYnjDHd${z1}deoRuKFTYP3FInMxS2`>N4EpIP*GI5_tBk^+8hG+d*`V|pZjXw*R?cSmrSDGvCszEc88h?fOofdZ4dGre0Q5AZVhP>>f0M>bXqzJ?i-SU;J5Xzyhp<>gkB=uYeN&2ZA076C{3}XBf$5im83EK9%)#%3m7ete@BV=spU|x_iSG;tlMey6(`FadsR9#Bi$E-M*?i6Z@j3~b@7cJ?VR&b#kFBvrIkX?Iv{o0@T4%W3e?P9S%}A|>$959HEzY@B04-`LDTK5ki;^sTmaGwL@96-q*HH*m!?@GZT!me71PHw$G)re&`AQI$fbMd5en4f@M95ru-HNu&veGD+ZlYUlXMPVHr%~a#3n_tDb5L=dyP4KC$+QFTZb_m&+nnP1aK#5XoY|PANO^-AJg2QQmm_kHL%5jr++pxj_tqZ{-&xFg`1eJz}nf$fmF<9i?T#2RzJk%VPpWeM<lNlGyXjI@GN0R6L7%+)Mz9UB{xAWPS#N0YkV~KnbfKAtphFC3FbypuKG2D@*qzLgL_y4r(e>9UGs0JzVqrFj8D$JWFk)zMo<Z!Y@d-jQ-KM!Dq%>22dtox-A}q8RltGrfOi?HnExNtR9|R5uL1nk#v-yEW5kgdbA;L7VK*vfj8Ng~G&|uet69cIQq>(jt~0UW(c%g^_oU+l7(AOr_3>zlZS{|9h|!m!-$7Sp+&K>Qb7YfqW<5hh=sXmp!%=WbW9Eau8@maOUEy+Cgd@_@BYD<}4EGesJ&NYxXxTYeMv55%n)<@=UN-76gWE1bXbd8<>%7QZl)#$oRwQfh^Qcg7Mdll-rMUmf^mV{t2Wr|B<PA{{3fj9mQ1+lK(F7-UcS9EnU&7WnY-&Zc%kgV`*?7A@ipo#4y$BLqG6yeuOjp0dV3RexnIvnI&sSiee@l$sR%iaI*tC^iwpFJ4(-AXVU=5Zv5?&STlq?Vd7e^YC_66bo7?02S%THcN*;FCN21~&<qqGc<1_NF{|AJ{EdHs!Dsj8&}_a2DJ<y?|t(y+KOCTf^|gigMa;x@`Q;#|BZ#SFcY4iqMhlsq8TaYRsHV|E$<da)xP+Xd6B_j_sZV-g(g3e_9x{Tj;tC$(B@&x5llz&uP;JGj#&C-*_ZR~}4BfQ7G)HT>7gpE;N+Wq`%^$q*O`E7(LR-cN+L>C9#soxcOgkc7UQ#<h|SVybuy{pX1>)L`w5WBHBbVyQCs+gG7z8Ul*gS2PZdb;v<!R)R1sS~7w7|KU%`@{0^xv7iJ4k>F<!1xHcF6ZvCW6S=4kuyq$rVIU717{m8)fEFV}6C{yl7iJy-fZ0$sLm<d97C#u2tiA2VwyPjD5&(HncC9`VHyNwIY^hYW(#zBk5G^7qLM`0_CE>EOZ4EDKaJ_?YnccKAI{!szVs<+@y&=EggDK@%3k<*OH_8g{H7Xn8b5{_8X@Lw}PYITm2Nuf}Wt&W7_@InXPHm4Fu>_vQTS>R&jTLm#J$w?{@K<8iZETVx<RipkkLb*;9%oV-(InR9a-M!xt?P<)mm7q+c;t<$B1;uVyxF7$&Eni-&7bEXBhK&)LQeE>`QT13S$e<(gCv-S&5tO!pKj)4?p(^1G9_#F(|bn>y6x>e-0co*oHNif-Z7U>V)+0Z<L=y<%QbDTbZCmMn5#V7xaXaY(vs#X6knJC!3nZ5-F(6^8X||&BEfy&cIn+KP$A$HZ;ZxN9Zk}dRN?aJ5S2WKhJAwj2IGGORaF^WcdAXzU-l6R6-0MuJCg#tCxpsxpi9)=Fm(iTXv8pJ$2Ffu<}wgeN$t0d9wRI}2DootObTS;3=?yW)K}%D1e6=4tb=MyTpg}@k=g<gAYs{@u@s4e6hLa&RA$bo*lWkZmES4`mn&9V4dwVBR!z}|iR!3_?_C<5da!|PJs=hsfIH7NE4TCi!#Gvrg0?bcV2AyGKp}01#0>;jwE!$tSF#rJRt!G40#~>Ku87^vE<L<UKlYcdI-+=!4WuY$((;!|(Eh%yYiG{UW3e-Yy9tohk=fKT3`r<c1)APBFD(Q^Gh1G-1rp*Y_gwna4h7bI<>qT(LcgQoic{iXexa98ojkmh;tb$Q%`YIglxh7%xG-99q@)Xx;&hQ%%WxoQNpSiRN^Ee`=|Me}A2+ELT?a^tx`yPSHdo*-d#e?$3ErLd`2i>UGI-m^F1-g7!L+_jjM<syCzc%`w3&v8?o_%`VovG>Q3C7h98ix19Egx^X%OQk6EL)ZdXgssk+kl0jdm;;CYY)49^E9PLM`b;Z<JKF4(10N=h_8Z8{0GNFTcqO%jsYsqsEJdngiXI143<L{qYCO7RMB6V-OoIx&p5qop8d^W;j_FhaK<5q)3xbYi0#+I!G9llPDo3a#ol=F!^0)4fLzd&94}UtA-nvxlr4WVTdro@AJ%f2E%i}5xOm^8QlEF`bhDH>@~d@G|fd82_dK!uURH}%N*k4wzw}E6u){waWe+RHhqrsI4kV}EX}h=1&iXYjtKumcn4wdGeTxmFiC>&sbaNzRSsn=JH+Ef!v1O%netSsEGD-p>j>FE3ut;rxCJ@*mJ2SE7cbfuNw&||efG&fZ@6BQHph%bFq>4FKj0=xVsw1uxv>q|&bTDer9^1|GXJ;wTK@yxjD+UWw*J8<GRIpI75)P_(u5P0ZmQO5ywu(q7S<qLe0=XaVj#?2!I!fPvH(XYT19XPu4;7~@;XAiB7*A`kSt0fFy(=qG_?d0lq@g2&zg^1rC{S_*zj{r5?M~@?W~YZlq|hL5dulK>r)n;d0{0Ur1dTGh>g>i4ODdTqS^<Z8JZs>${}VJZo`nN3W)Bao3TN$7kAJ(b3Bcme@L5`nwPoYn|=TJtTV=G5kkf(s=idhumi5(4&lYUZ(b>lWgPvA%BEU9L?S*=LeekjqaGmCDjTS6{r74DzwTP}HIVqFru3l0^`i#%FvRdbi6|YsGATwFLCT4xn%iWAS&igEOBE0F@Iq?u7U6G5J*f&k@eEOqZlu}h@>Gmy?>zKIfs5Vw>%<YuyCdsrR<X|~5KFVUIeJ@ViMFr{nQ-{lYV`-`D~0&awvTtV>-q%nl8Z`>ds&FWRuqD=RJY-IH$3R_#BctihKh-T&Xy~LAbIb|!<wVlj7ls=6{A<mM$E@%q2Zp1@TPT=u-qhU(O_a*jk$fCWV#wAZWg^qPZ5AD<FRg_!!mo6W1=&VND)r8U3F$^k_?L3%0SbHR=zr5*c}GUOmf&iAB8}51tEny1957W93w_0e%M-<dNWX?`Kki6V-2{~(Zj7U7&r<+3?xIFk58H!NDqWx59ILd8bWQ4%?tpgwn+DJejn%GC0DGWi4|Nzv!?D`YbRrT@*<o>jn5I04f{^8<5=_*F|8V>Cxz6?!v&@;PK*Ead=(Hiq9Dle{JujO+^0Z^gI3XP^@w5V)BRkIwA!T##OnCx+nTmEFT^RU7Hi;x-s6nD8wo@^PiZn5kex9yNu0)z0drKT793`E&{%15OJFR}_dCI(Ie6B%vD+s|F_Lka2;muoYA7MVjCq)jPiPQTz-%gM@y>Nx%>R@;DTad$z~>hH8G`<*Bs77atL1ZBl?4blS4*QAI7ShV88JkXpbZO!&4Y1mI?V;VwV@X=tQryMpZF@~bB_~2N)s{x-%36|UhuUxY60A>_l_fP?7%c0Z%I`HC=h$Ahb0-Kjyx==BRf7cy{Ouc&t&a`zx}P0vG#%jq+wDRWukxBz`O?u9K|Ns1c_$RpDY5*rcJk4lk}wa=wr+MmXJJD0EZTl^}UfqOAnskN5JIUAGDQ=wwf$>jeg?4eTWbfWv@j5-8jklwXJpGv-kGGAs}FkD4pkoU2tp6TUe#3%{(YGv+>gcBP&kF?SJiJ)~92m?MV9D_pS*r{-M{f#j+ET;3bERxj1>d5{V97b0J67q7-c|o7jz23j*l5^q#K`+b1B78m*yQ+qT9DV(vX73xWFaGkg7cWO@tQQvVC2sqjJ%2A9}=7z8qTw=((AD05;^GLVb}T9px-By*Npcg@EdbF~58YuWNHxeud3b^~Yyc&<#f5c(lqbJlK!Z5#reHIXtJ9?7h(osu>kO_6o_UDw(gAxKgxpkbO(k$|?Xc)4j@1F$=8(p7f3%5pC$(Zgdu914|x`8RTDR)&=ldDaGJlmhop$wBZu^^>Mw_YT)?)qDp)+TiH0iE`c?OzAt^>F4ON@a#Dyx<hM8)DgfC2P}XSO$U{uyX~rr3e^)og6yHdq$2SzzoQtMm85Li{phIWTYmBFf2T%)vHF+rr3MAB++To<&8<vg;DQZpZ%fW{vw<0)cQKU(+KqLqPzR091OKrk^C=a(WQ~&PL}fB(Ih5bO4u7Q4PFFCJ)F$6BFay8>3*R@EFM<2sP#cw~4FuIyBu+7IQyo5&vR?z1_@ZatTu>1f(G5ME2&-LOX<ij`W$bH(H;XZ-@A#i~o&Y>RgR{1*qH^O7*=83IY`k^+d+S+iR5an2assxJPXOLk-(-#L<IKtvC(H6#j5PywF@Nz0uZYl?56cn(%Si7HFtBleQ;GxZvawLOnIjxvvlT$-GE7%+Ap;cM2d3#*uhRnFu70PZ0~7o_rVLemu^!0D?(xcQ{-|0ntlRX8K6HMbz}%a@l?eLDxwf{@FTr2O*Kl<wm*B|-wm1f^rdl!*`D?uVKX>a_tRSo_B1Rz)1ZMPL0kMrNdqdy;1ByO%6rGg{`>}Z-u_-Ta83OcAg^Pc{h-+c;DIaPknSwgA%3iFg-*O==wyBUR-0zX<Q3PbvfCPbbOrx-zu*e_?!v;mQIV^!S-m6Wda1<^`oeW=(zB*AFb8>B*WQ;;#FUi&j>2llGr;iY};)uxm8V>rZYK3@IpfZWxT(j*@yR3$6ji~I{f8nE{w{|?!u{VO}OMo#0$`gU75yS;ag|H7QDXp`%cUjsZJF$T@TQIBk)LW=zJI;2AJW4G^+UQ1Kug}lId}_zfcEcx28d6cb8e!qp><AIN<?AhkK+kuhdIR+}mk@#3*2OzKTL!C=QP%+0^WY}J5YQrl&Gu)T=Xx{8u;n@bNHRrv!fq}ZtZ}Kr4FLTRlvx8U<_-@S0aT@#o1U(9a+aRtM$s79J`z~RG7PpJHcNR$Vev^@MZQf+GkUP0buwm)v%rgUlpMdLKEf<7%F1BCqKa_NY&Yx}eM4uL*IjO7G#(4vJADi+FIIFLG?9436^l;~Wel1iFp6A=2}<K%6$l-Rk_^OBAS%B1E<eDqUPCc$#~gf$`g}!Lvg*B*uMrt$V-(BeZhY1d>G||g{RQ-MvW*%0`%}Fj>_8xR_m782N$SNOaFUUYZAODZ?x@ez3I$~9k$$d^2lh9L$<UryUd;UR1&@{p$`Duqs5)+$l{lUQ=SZDruwbA9K$e!5Do`}gan;<6-rImiYRi9uIsS}+&?%%U{%~}gxyK};UW==ek{2MXdpq#^Q6<$2G{^_lB`g{Gyg7I%%1VS95Y_6%DY_}x1YcKCDfiG#hN{`;7+tFGx&+?D&r<^u_|Secd2GyX$ru)4)v2(+5dCCaNhk%IeKz;Ofe_fU#@G8mZg|idAs6sQD*8tSMyhY~6WsE7lnRQ&)8s*TojK!iCk}cLf|UeCcH74C6YCN&G=hx|WDWs~8>>*lw1pc*4e2ST8Q`4-V!ABG3Lvd&J0oPtljY+w2H0(g%zN<uc)Zqot4lD6`12d9v4|RPKqGJ?KAX36U9w4V36H4dF!sTPXE(f74wMs$2>iWW5ur%!*Welr+kj>9uxd0uvIC&61YDSy%)jqq%cRgBkRp;ux26a88gGn=JzX1~IFuv_5mc}yxUq!wWq_%m*t-Z_XYGqnBueK(XH1p+<o=?caHKBaNU$;jw$Sz6hGaVgV`IyOOcUg4Aa;*0);Q&>xrs-Ru6tLpANFKs<oYYk#DAKd>8%d9i<P7Kp)>F|yjV4*ToH1l_G>(28_xJF4cINVc-Gw(xc&qdNWbS`b8FfUlo+GNc@7sb2BuS#OuxEalqN?}0Y8J@QmnV)E0mJ&-eYso{*aln7N<Ea_qVAEHxvS)0E6tgKG6}0)T7R&p+(M$0y)ao(L;ltK2O@5S;!S<-3TO_(G+WNx>U#$c8MgB$V>gS$>L#F08);j-LFL^asa?U;k@BU#FO7@KKy(n@$?hAdfcaHBHmCE><bQ<<B{?^7<{Z=i-zoX7prkiNzFQ)kIlb|3Dh@O&oz**r!yttX{)?rFR|Xm1uq4jXi9oc&e(Ah$WKc!yAh&qI!dc{FGQtcH1-r>(KD<Pg1IlCa9$+?jN$M6(|Kep)b}-}Bg8`~D9FTdU6gJmzf!a476K~uE#=Y~*NJJ}D^bwv#fg#svrN{>W)J^B;~Lr~WT_c&$pbChwPDh<)S1b5`l0Fub|g#enM0^70Ff;q><;_npD;&<+vghN(-WRSrNG7Fx-1aMf|tuF*%qU75cKTNbJ=5f6>~THAO3`L@F566q>Ok@lJI?Bh!MyAcGHw{-{46C9JlrF-A#zB*L#rTSxfOI0IVZ;-b3?pxE{W0jy>G+gp6F@kg!l8i)!{pI2V%LgWC~)>nahA$ZcPoSlC9>;eaa-gBgQ4-&W{_yF!Jr-TaG1%QPM_dHJK@B?7Qou8`S%q($}Wk_Y5577R`^yBfp*!)@x7gR|>CRIo1)FY@CkaZP_RQYgNq4Z-WUrt&oR6fItFq!o_SA9f0*H2%k_!u824ozO6iPvCfW;j&B4$$tR-0}oqF3=CvD`Gn=d{))4Jx}FR)3r}%Ynn}*aJzHcav2MP)#n|@2eGgQsz`O`HF}DFr(oC4hEI^n2MxsC-PoK~OVi=A%={!G@!~)iV^3O!fA(7r8obe|L|Ltn)lM)SoOd(|xq!#SqP{oC;u~O-<2HGV`C7z<o{L<c0NI4k#y`O%NP2%^0WSZU(VZYuRX2A|3fAlUisDQR-I1nUZ_Cck`Xgp>d)y5?hF1C(qds?sUM^MMZqeEOgNWK}YA)*xWKk<O^l|HIu3Zfj@n=s;|v%NbIyNN`U5=BWg5Z3G64jXvR&J&iKO;*BOZ8F^HY&K|02whDe!Si?8NcZmpMJvRV^Wi}*j$a1G)|C($#;sqoZif!w!~J>9Be7UIVF@CItW9&v*;9)3he*j~*?AgebU**`DoWS;$}$jkO+}d+yir#54>wLWv=Mp)!Q|4bikz)}0UrqXOKrza{*$Y81A%YabjL02O*<*S>VWi9HOo{hL_hu{(k-U>28#oU>hyH|)k69A*h>I`y*9HoOBGu<3*&Ix!9}&H8?OnZEEb$NcIe7IWiwU@dJ}ds5|b8H`dpXV#}56H=Gvnk?&%#SjYYe0k-Y=YnPmzdgi0@p_JnveX_-eZ474H{pFtF$@t<lTF-iAp{%iq+CyM1|@5O$+2kCciWuONbL9nsMN;}F;d5>^vhfQ8}aq@Q2UR$h4bN4esfHXqN@qp9ItJ^jux`dg*5D`Lipfv1-zH*T9a!|<wP7OaLAiNb40cJ;a4JTkD@siUTdhvE0MLjeF>o|iaUIS1K0FSiOBS0(EN<eWAi_zByj=F;uRWyZ3KWIC};~S>f=}%7)+!{$d%2h|>sIdYM?DxnHG0l7ynD?}g6Q>@11L*t_Is90104DKgiAsp_U1$sB?o^JIVS9h#gqZ}%$nd*m7e2eQLh#CUGdZT!TNE|#;aO<clLuV=QZh7IB%~IYmy3`m4&udkK-XQx@Eu=4w{p0&8%UZV<~YtA_`E)OX2RJb{Czg+T8n|%l%!OdB8Nr+4Iy}@S&9sE;o6>f@Wao6IZ9=F6Ubi}g#cDv@d3j9;05>~v{r#m1<se4BUs-M5Vs#)11J#w-eBIt7X`FiUVT3)(+30ryE=&L;pTqwhc}lsvtgy%SPRb3<>S?}t99t8ximeiF;?d(|DS2gZ>B^23CC!(E-Rg;sVy9*rnIJ$gS9SF94GB-nUQ3+prYoNck$wSeo#LC6*zzmCY6ByS3n;Zs^%_0o7h(AD)EM6J=&Sf59&~p54AyUw{UDZqB4XAUTJ4bz71q1{^T05hW6h*cu%h4N>K$HD@`7rGq}NMpY4TriZn_P*|uFdRd@1WcLrC$2X5XL5K*9Mc+&mEyXGQ7Y{q3NntH(*9>hH8OT$tb)9u>WM*C3-^)qk;O1%1-qGSufNPPuF?^-7;WEgD2{obfyM!9&7k+8kX296mn5J5x3CrIeiyqS;>^vn`l?oNZ05YV^V!;&0cQ$-&)hl7z}v~7Fx%s_sgig@02iN$v4;Bm(c$82_jid|-|%11=JRnoC!*|S%2+dL`=O><PSl=B&<t8SlA+|?<05h1x$gAwCn^MaxkG>mg?7~&#~Mu+YEoe^h=78zIIR(wl=UhF%xxm_J7)G9YwnR%>=#n~Uk5aK(Og>YRvahHo&x1-wIWMZ>&r^2r*=kt$DoxoWWf$SlwiV{m-E=YtvEkv_t#6zF6QJvoBof;EA94RxGk#aKOfX)uM5n)vk?uIl;m0f6RdB>C-yq{^zri9z`FPWVQyHmCAJ5^Ps`BVDEa8O1k){aO@ql1qw2so%64xNhVJ<N1ehc>}xzWZ|NnL+;Fv}>qEVH44cMY*DVh|-)KV^^f0de0I+%vVO~)?bzhC3rv2O6zef2%?eT{6-8&l?~N78?siduSBg{#U6-CvtOy=_Dh080FPfAmWDf1hNV&tkH@5RkQ$S1#w{XxOk#;@YR)7Rfl!P|Sg`H73hSxgmI+7G)4z<%1VxKcyZ5sCkBpr}_1PQU@6w+?!9|c5IXYs_ZAMUuCKw$&z1AW%7<Et?ed^lK%JdED@l1m<HiYzSSzfo4$184PG2GjdLi?Ny!sPSl0LSv_g*GL(>gGz5!;0B9Y~Phci+L1H1RtvGV448uiCU5SE;<dAD7+>uUUPa1Z+U@7@xa>YU6_0EuO8ldOaIp8J`4}m5rL(UZG|LeJ>6HZWH$88B?C~8tCM>C;Un7}odi^rhZJh&(89krZK{QqERDF5uOCN&L~_Du>lq)>gO2t<rR57MD)?CR8kD2oTLE2Rd^k(DqAG^YynD|2f*My##mm%ZUDm+vNbvJt_9dXZ82!Y09VQs5X;U9JL1kNJnh9h#b}yppjHc`%fw2&<&0LUAjF~BRdERy~0HUps)LHL{jX+t`T#1zTNOxPFQK&hTn?gS%Wl`3q<TkrDF%k;ZoRs0N{=|Uf<5vEfFlFA9>cSnTxdK1@XS#IMF&~#AWy*BKy@NYN$w0hn%Ps(NKODm=PK>xjDw}fZPRPz9kRAOm{puwCLl&P?JZHVuV$E*`58aj)ZJOfy4Yy57>?f{_u{W>i|0p);+|MsfEt@}ZjuUAxVQKRVXew}o*W>E@`4DJ+Z;R+KbA#|t%?%|~lX!H-3)$-?Vtj;PVhxWf`FfcQfV$}xAUZ$-%<>oGXK-FbEb`D3AUlZB7!64xFt-7f9Wg`!%Z4u-YEwVy%ZOwIhx*NjeMThu*U*h9MQRkdJmgm>Z0KM^T&iZ|M$2?dw6@>f0s5Nqv=hr<navQN%z$d2XDhv9QCza=>)<u6cPcpcJ=z43%dXK<j6jVP{`bt%b^JV3-y`MmZekONB{UHdWZp6a&OFSbD$~UOZgG*2x5GyU*82tjxZS4lGL$%iQ^XzTW=(14^Yku;w!JFng=TDJJKKD22Mr|%$?1YWm>A0pq6)*Aby8y6pR4<|tS6-2>RaN}Xp?;ws&))xw8?-(Y*VQYm*{^(_#~Oim)8-{Mf9GNU)&2+D}Xy{oL1iUG%$Mc+#G)@xdaGN47THUa{{XevX>$$ed81=HA0-T)w~ynLbRDgfW1a$-I!`huYkP2q`Y*CY>3OAYj5)*ivXxjGUPLqcXJ}F?Z8N07<ik8uVKc*8KDEYJ}+m;5Vd^r(sB$}Q~yA+caKx{$dN7j1tJnhKfcR>P#g<w!Z~;eM*kL35dN+Mk2V-tdp;O%^Qg}zt%k-Exv4u<o)_M!R;;-%q{zq-vu{#Q;h!jxWo_Ft1X#*Vi=2c&t}w$DSKL2C30v(1m50szz@*@P=kRfscL(My{Y!+T#=m;NA_&E@0~>)@an|Z8TX54$CrSR8PwnmaD#6Jwx$UbYNChJ`2SgIj7kk_bw0^@R?hmKadN0P&;NNM$)}*xBUi7t8hXXIc%=XC^6xwv;?Oo@0wfe#8Xb9u48bYr<i{5j+sJ~G16Bb<XG=d9o;H$BC_2@W`-PUd3%ClyiB5vr^L?GJrI&^lZzLToJ;aNh7)7{q*ua(6|>CUbjn=emhw2{x!F((Sl`8pq_vsXVeYi3%Zo=morucX!IB$+G&-h>PggCH|PbJK{+Ht8;FTX!O_cC=LNswN`qMP=u#<rhirGiz~UgB}WcV#ACQWgACavd8RBW~fbOkL_DG<EyC1LVe@{e%~g!_s7?Euu$kanYR{DbIEB|j&B^2WsFJA{09$!U1A&^5g(u-0iXrpAE+h)c95ljr%A&VQEfZ{ZY&>i!CpW^lvI?#Pohr*u#j<ufyixStL)R~E9mIR*&OHaECVfT+xyd}90m1ly8;!m(g^C|sO7WZAnL2>qo(#*_h!n)IuwTfr@%Y%nuoxUkL-VvjLc?#vyGWt$7JplXw`o%R1IyrX2lZWjHMp`H1|&xD#atA){qdGszxH<oI4%H(}5l_9y}2d)kGz{O1D4?NBIdp42MW_kI^|%zzhmYf}+rK#Z^@alr6A=!yTGv{MdjQ7s-8Su~ZhJ3zq8yMmHK0GxPN3w^PDG9V1&5l2$KIhcvADPKesP5ACaFCb~PEZ)vL+0w$tRPTO=>1^IJG#c`Ff$D?ruhKvYJR%>AMq6e`-qw%_fqD{(Z(9^yx2{dSC&1hjN5lyY!7`=(NP(z?tR|tI@yR#RZ%OigFk#yYNN8;?0^f&rht}O{y-h>|!F$qQA{ZoIl7V#57V2cR?*H#b^0ih5mABPNtf*g!C>MqZ{E202}C2ps<5352xm0}2SIlDPDiQ}$7N1%S#-###wbX~sT{tuJIt)u`4f#up{Ob9zHv_qFQxIN{RI@%{fLJpZDRuN_12r`r;eH!sIpVl-bkPqsV`#Lk3L&koG;2WEjpqIcdZ-e&+%ev{r+mK@xhi*}#7hYLR-4{W%lW`=ckAnzc4?h)}fpEa-QW?AHlA4uGIxgw8J*?*P%|B=N(#d%*OuZuAPKnT^>ieExdWA{^OW$eT4}`P8QZR)+%Vo}{eT`FRF&&w`|2*p|nv$vxOs|7Lbs$+;m}q-4TduYdJGBrx<g-nY>N;K8Qw2{&pfUGbl7lH9Gb>PmYz1tA(aPn#i(3W&GRW@mBxKx6IuKR$X^vhhScD6Va3JUPrP<-r`?Sd?e8SGhF6sT=88&k@yQ0Z&%PHT~Q(@nn*gQhC-^>o}v&3`L35`j42{?OuY6G5-1F6|CY=t-mB2PBP{zHr_hG}+Q-v0cRLO6r)1whnJ?s!cRKoJ05t%%lc0eCMFfDS|j2KPlVe92C+J!?<0Z~vC}1k;lm1BC+1ftu507zZ1|s8|16e@I*o2Q6G#SKW%v9|jt8AZ$N(IXej*`V_ZI+FQD<&P@ev%H+leyq{Wxa=R}L9HOIf)InpHj?p!fB7pfs;oM?o(;9YZ3#*cjbYog(FhrL{0ijl0=|8i&axNgXJx>y>pBGt*pm)Dw_f1xmLfpY9xxxDULI96S4;uZ}m$}Z6o!B5OI;mGp?`D_`SF|IE%pR!Z=R6hG!5`*63;$XG!0*kBqCFfjAtbY4{F+iUAj22WjW2LwB1_ZRs84(G@32Q(qttFZ#fAWL;@R6?j+d@b{TCuj5P8>2_YQ5*fxeW{_6ob^Pa7aFjktFat?$x<KR<PeY8tD!I1yU6eL8{v3$q9!+r=G7RH+8GXg~x+T2ren6+ij`IP%k`nt57l>JX3$>wOSe#up^R#D|K%H&Qd_e;#xW>M94Xq5&Nwd1`oDplc-P#)JDW3$y0t2>u%iSFK8R%5EL+JvR(<2~T$sucH1GjZo*l_}x$Xzr%2e!1u%7EC3@DTrLG}hcuXakl=Ve(lI1*fef)wm(`sEDIQ#hLegu?#}sq#@03mdL0`wct64cLp;Uo><b?;?96}~$$Td%cFQKb`j!}w8HX&KD03$1Ju>xw&rAA@pxjb#DT2{@M!OFydO{qG?p(jRifezI4X>#cKD#2(Hp)LaAXmiCVPP(;zb=8oBEFtTVZU)JsN1OdvXt+xKrSbkDTx3aigw8HIM(B&mb(J%w;*@BoW1L{!+`@hdoQJbA)J87WSDTNDRi1Ic_-mAjUfZ4GPQ9=EadcCqMlM-W{WXy6(=V2KKbN17kl@XT&FW;>GDf4mbI-uN)sc2`$jD6V=gK&F#o8fNEY&t;pUHU~wuQfS3E=SJMQeyjk$+R9YP7dcZ@8lO6_PZe6^0l1ecb}DQU8Ix8e1CR#X?kyC8$iKU%}G&PP-}p>R>1$RkMf8RSe%kgZ3ONvRRR`7XT4722asYSF_Ywin2+`L~-r4IUI@>dj#a|)MTJJkLaH@*IasS%xOSQHzgyei&1iZ<;#Z~M?1;X=T_FlN2ho4P_r$_1>pVR(wzpyw(B+k$gq>Hyob1OgL%kaDQ588cz>w*1XG|Z*tDAj<x3ZwFlkYe@s=Ik%(|BWhO}BBwS*U^wG-g%j!L{O!!O2e$|7zM9&+lsmGoO{21<tm4nIpIvM5FHvwyh(OrCc7mJ2c3C43M--++vb@1DcZ$PU;Zoiopu4Z@^E3kSYc590l37J}uhIYOMJh(YI;KP_*x8E=@9hCJ=c<A&N#<+029OnB5RM>?QXD{SJ2!rgk7_i{kb)U_r+n9|S^cF^<;n_G8$3_isA{`tbqnzef@cRN&mNO}xS(M`~S;l{UOsJ06f?oB@bW2ti6Pke5(rzK=-aIQK&yAX%_r4A*m1+n$9?0cR;ZdW5t+MiNq)&oeWSm<p&BJRBjegMG)+cw)!<y+pE!AYgg)uM8NWahx!>Fxqp+K2_0hQL?|Mg!6wLUy1-59aU`LdNXGV;`F5ubKvM__B-hjl(FDCsTZKv8doqBnkVsTh=2*fvFxzA6UYI+A2I_cE67D^2OFENOX}9yQse?)2rf)hHrMofT(r|vcbRo^&y-+(MZL-J^k24_r~FZv<&e~fUW3eL^2~AUu^3ZV;{JTYJrqxQ&!0ggBGY+5M57h*DQz{mTO>ljGt#T4*koBp+6V!nNShANjGWh$^??}s2;Ba%Y{g-j$7DTBqmP~`fJf0uXcji3T&MJk9D}RlC0hX5y~pS$$d|-20(xqj^Vfjl_ai>xpnu|5#j>L`kL8alQU+%b3p9Tm@Gjs2N8?(T`G1q<j4U(eWparp9_+s(T8$2#I|2RtPNxi=})J;YkaU=Sn%mdhBLiz;IaY`tid?Lj5ECkB)bSY<F8iGfvC}IK4Ag8$f5Bvz_jM)``+;2yy~2Wl9*OO$WDdtU}+}vzsZ~K1}pIO2nHlG=*|Jv`7@ib4*K8x3c8%nG0FBc!I?U+5hS>HwgLr3>nEVtMzLXfKD5(-8wt*o8L)0*m?x(ruFWE=-gT4^e#0~bwmC6_#7@FZ&6YNuu{9CzkYgIfQOte8GcU|-PnG;Ek1cv$d-YR6=pY!R5SkAztndiIjU~=Tk3R<>_Ac}gJO(7PLF$6U%1~35rG%b^N^>;m#@o^J>7F!kAY}HgTWpB(hU;LKS3!Y)1_nVajkZhR6?MjUCw_GZ3+$ZHyD{(gWElzMx@(~k>O(dLsG;6BRYkc>zSe}H6o<ptxMoZ5ohd+ld?2DZk!ObWG!7JkE%jVf$m5^c#i}fCDmpa-ZG092(sD73kwBnrT0^iqw=mAGSrj!<v$N?mQ7oa@j}VwM3s#qz2+gCFyR)u3c*WSiJZvR;(5haTVT>S?M9ShumSL5ZW(ZP^3)DC@Kq}8{)0jk!AWBz3^kr%&?<B(`NMggDYITYb4*jUH221Uk%TO<@hCwt!j$Gxa+|EF#9bjE^sC#kHho2dhQaMsQOrHZ>UwT;s)QAWlY0n3|YzxnjRM%r5ymu0n@h%bx-h>u4nEN;{l;Ae=El0sKvMnY0rlIa{v<LbnLN1%5>53P5k{yTp^;C5Y9Jd*<0aQQwHkOuOVK;R!-klj6-r$I?nxo<%xp;Vm`Ob^`Tvw5~oT}=gLqS>S;)BL2zFCEo!(j!KS_Jx4kvljbOEql(3=j|uK!CnEq(0u(npRA!=i^(<t;qVJzVGRRu24L4NZzgN?%tWwThgY=N6`fVgs@<;1BnB}1Dz3P#BFqw28~hM^nJL!fWe^ni@``42WcV3aj1Ox6f8r-YiNiK_U)`TLWqldubYF9{J>&>Sx(p9Y%G(BlP9&H3KcO&-KZ%){}~QfsnYstrOy3e!%xWKTjZM2*`+KOJ<@Le_GgNQhvQsq9ew;tr(xyjhgozSTd+B_vSL2$RWN^e7hybN%R?DlkGng$Lbng{;o)Hc^B6k&XM`QQVlWs4iO08ALZ89uy9!_b<<rQ+@5*p0{DO4e<XqTX20GFT4m7aEVp-9*iHXYPpxk$F>CRJrPs*Fxorwj-tGur#mI~P4K8f;fBo3)(eEI%OxJza;f>8D8@>?^(>s}g@&@O2P%)p;PYt|Cyao{eVhf4z@F=)w^u1j~*dykMl=#w;=4l6=Q8$2~;wRJHKuaCcXHzKIu$l5l?FXk^)QMVmyWztS7sT1MjKWSZ%=~nm&Ga_jPhc1CX@$QH3qXGg2142cj9mnA{P4FE`#0KJlHxV3tBW``pmrJue6^l_3S43JxI}#STE$PTZTT4|2;9f4%@VhdZz|T02#eL7BG1V-Z;)Rx)qb(EcPAHS5P0(WCI!=NE1V}`@l>i*x+$+F}aKbS<NE8x`Ig`mu7t_V+iVCM_>rzY$!qt-aY0{AA9}J9$%d(;&<;E5di?;p>5Lfzz)PQl*WODh%o-7Rv1kwB+gfGVWI!@$75d3?gXi|ZuKeS2yl#)Jm5*(a%5peMEs}9{8U5i)aRDi9#8F4}W#k9rNGJI5!z`qj|?~r55K0Du|8znfEbniD$Q}ctHuLCcGsz;1Lu>=-CUv8(TO(!^9?&)zWoNf$Rr2;Xjk~$cx7Beq}jcIatBse@3QUp~VK@Wcpo&&9EU(>CcAyqq-is=Dj%D)}A!(k|<r2w@+0vL`~{(JfG-y?K&`>I6p^S#b07k)zdFe<<rsq=g$9zNUm>c_}}S2^8$F5lXR5>ltq5_uROolhM;Ss{(@Vg<TK8X%mqf4;~jB5ZVletr9#Ep4c^af3usy;?};Q&?x^2pz?!r_MT)4Ia(^w9~yA-BEvcEYUHv^eezOp`^8^k~tY`z*9Cy+qH4mhVQMY02^43oDIG~--ibJMjEq5szQx35|NRG_ZTA)S)-KjoNmV2-kPj1T3EF(`QVUII3aW@ArPo^z6Xx30X}-C|NpdIIac?F&LtA6;Fcn={F{GNX{ED0GzrL&h$L!s&8e`BwJ`|}UBLjrNk+yY0)$@Ip`t>7tMJej5e!5(T~Mn<w6LHkiNff2ZaeFX5q`rssdL)jZQVJt2mA$(vAVyHEJTm^SI*hPC_lmgUqTrvwa=|E9eMwVb*GYg!#}j|ZO5lr#^|7>?pQp~U1Mu@ZL#%BC+CFIR`+gge3biy?(H#wKY4cO&^5_o-LV<tbn`v@ciXygaC8Vi${J&o5`5*(fD=yXD1EMGF6Kk!4d8&oFTw!bZs3|`ycKZSdOPkF-~j~#A`R1hoX!O>;DEZoai2Q$>Jr9=Jv;sb5EA~|N~d+AtP^|<jJpE@!ks(^28Jl{2H5acfkxnr6vn8qAQu=S?<KUcI)yLF`sQ=TAC_E`q=2bR?>@%r(>@0+eDZ5`J|%rlqEe#(j<A66)7@4&-@;j+BU}a)lbc*xWY2#Od)9C1HA3k9vEj4c;Iut21?Q8}9|gSTGs=Gg48XAPXmEhS1lA#)?$kc5@&RjwUwt+irKK{uRA7)i3E%m29qG&U_}4nAW0$VJg@#x?ww6)K3Eg5=TFT6JqIpBDgpnALFj85YCq6>?pm+1DQpT4Q*c!XIc-Hp3;0L2aF!%BT63Vte*~+#ZYd@3?@ljdl{D&{&v#v5aIjv-HghvIBj$PYgF_!kZXtw=Hmx4uG>7X=C*gjn}0|Qf-v7Y%LFhZcE4L;x71qG^bq5L~Br^|?>cASj;<OiYO<y3oWJsPaOyU$NCrzYt>)lNP4hhls%_0!a}&iOXN=#9$CIy$3Toka^_vvf9wOs(~vE+1*yHl>Bd^O4o~m3m9}$k1RdjPl_#!1<&FOK7`#CMH;fRbm?&yzN`rw!#*z!}?ejbl5M`Bt7-9eQqC&jN^a9$(-_>Y^8)+2pyb={-{seQ0vpY_-x|U_*CAlcXXF{2$_)3h{NhHoi~xUR)I>O#3TIbV-IT*kyct^l=5MWPb+Ll-^18Utz$Dnw}=az!QWKLq%uYZ8*Qwcg#~Yra8^m=F+>y?DwTFhk3a2%l13WqqZ@?x1rQF9$oFtr-?Y)8?6;D3wbVVr_elFEgcY_5Wvx>}mX)@oQ1Xi=tmNl!%4Y&D@DocfP&lR28K;%g8TCm$+8ioPTs;4p%7x!M!Zy+ITUVY5B@`4EzKfJ4wGztt%@fUGb^ia~^Ra05eOu^_c^oz-6=lLq&CC{?kYW0vP+DWIY)bSt8ID3p-4t~x4n<K^>*_)CFx|tONmD&o*aWj|N^pqorQ~-Q?Nv;}cQvkD+`W~=qq$%a8V)yeM60Z4N=Q8KGK|%X(fm3TMNy7M_xq&5Z7|(*lZ+k^x8oy}iJljv2g%vg%P^NcWHQjTjBJ^oYYfXtp@+uNL8h}BAzdN2`-gl)PP%y25gc=k&x5QNB_qVst;o3@Jv~^2b3$*`MGf^zQ$+|pG`FWt^Zh9Az4zpG6{;{WGSG90%TCwbicPZ^dr#Y=fzcD#jHh;)sHxRyf}ostJDpvZx`>&(?<iDhq6hbo=y*8vi!VYwVRww}b0+=Qby`9Qz#EHCH?$nbiIF<Hm`_LLyV-H#;2_{!=RWA5EkP~@NtDcpwG7_imBI%5t{;Azv+JN8P@vutwEU=1X)>JOC_Y;XFoN^QR3?@pU5(IWea#hRK-kugzGtDIaDu~)Ef>7I%gx-+?L)VCA0#*=>W$o4eVY8p5C<ND_)>NLFbBk`HW#Xps@(`jqv2=;4U0URPl%=2(iI4)`n^9D)kJ)yXJkAbYr_G-2zLReGo5M8o>wD_yf!XUKKK{2Gq=iITD8VXa3}N_YoxJgi+)x0@M4;V@B;(FI7-69F)*4^xpx6ZMp`gQaHuc~d&0Wuqtv1G`&>%s;R&zB17d<f+1BUAW#jVroeBj;W<8kwxz%3e8s#=dX$VTY5eBb|doW3WRaI3DH4mKFYo4E&YaXATH#uLmuPT1Vu4(@ab_AIRHU^yfr{>immK#C!x4|Hk&_D>+m4KN{25vO08eaC=+kh71=5~Qto`}8^!n(1E#XU&a+{RQaqLTUNXFUv`X`y@~l*^%f9gGWc{k91PL`B8xipPVtfMGCe@_mt7vVg8eW24bs@i=7S@Xp<3==@uQs*4`1VXIwCMZ5PwMgz%FEVU+83o!j)rf<f72#ocv6v%^)H0{AddGM$hKCXhbY2&XG9PX7MATI9Rd*8bKOE-Ml-W&}d&N$kBU=Z$2aHuc>#seg(P))T$I~A%mvo!G}E%rW%-x`f0X=QM3;<skTU<mSp&MC(s;dV6D6<RBDh}*mD@ni;E97VSv`*_!os;WM>G5KW`l=C#~toM;sE+lGI5a?-L9!%3D9R=)EG*0*Z%E7;D?!8r2wL@OhuBq_z=s~xmst_JkmOJ=%2i~m|z~D_+Xapn|m-ie9cdb8U5w|AEsC(&FJ@1urK`kK<oEKqmrX`09Z^z>t--|{@wE^9mG^)<~b>(2=f#+T6%@-FGOB)di5#8-*Xl!g$72~E^K(VVqZ7}IhDr<bcR_*!y`reLT_u@ca%o2(q$9WhraMpW8v8t*l#_Oy7=<7ZzypK0;-7QgPS5w{dMECq(|7rd_+L+~i&|_P3Q=d+*#}|Fk`qA*ce_eil);eeF#`t*-U!K|M-%He@s-kJ?v-Tm@dU1M0H8m;9b>6LBI}?Z75e^|qy5&%Aq$D`^@fLdH{IsyJkTUpVKcchYxE3v4i}&n<u(gvh9rRuVk`(>X&Y)1FL!{_XhQschX~fe-%W<B{h~+R|w;9IUoy6{1dQ>R&^ffx4qHn5>ji>HNvmO!Q$mjj6)(0ID<40m^{a$&GvWfpxL_}1VRZ&$EOw$t2<#)yr#^*g-4p9__!Vh~Q4Lc9CcAA6M4kPr&0pv-}gpa-@rE7L@9o$R1OCYWHZuPE)C1!ltM%$S4;^Lw{7Z=Z{r#;%%WxWv5m)kN;Jy|TTH<p$j&$X9n=-!=YZsZRl2nau@NJI}Ppx7WN?{_`ZFXLEiaP)>kqj5~rh9dPwdq9$^)|xh{qib6CU7hAf+-8g%Xx4<Gn4(yWAL5M-3JZtDvD^;J#`3UOEY2_JvZ1;wiehdq!omK$v25r~pAFZB77wN*HY)<wwDo+HhG`V#yf3JX>p0GX9|BoVq>UM0iXCV;>q5ZeO>7Mf2XjB*9xmcK)pa!bYP7>u6|t`7GPz*1W1Z)#YrMA|pE#!NbCzJ)SS-#%Kxn_wde(KwIn!7|*P0pVH~mr)4u3x)4tOv_k52XY9Qw$4)uH^JL&(krxjP44DO#@|{YTd#r&Z|0=qSWLAN1b3|EqiEEM+vW!=OqU*~f$IK;znBoX#8ca4tXk@PiL}xUGkJojxCYGI}}PMU<vwSekxY&va~7NIGrIEc>}*wpy%^hg(+<b74&#j>C5K6RSUT2(!#SrW2ivF|zNh+dZDDgR{nd3bCvZHwxQgkOWiX>ZCtk?cqKV%-bP#{Cp^s>rChG5yN%sTJBD^MQ4*j&{u>Ex-d`4E;pj#Llk~g4~xSK!j_8$;ZS}>DBVfdZ}jK^@qqA#jZ43EuZ$TIdyk~`F6>cJ2gD--R#fd!#ZsV{eoAB<Ng~1X+*U@$bH8iE(UZ=cG0Vr|z3LE#ql>s_6y4-_n%H`7hE-E--KMddsPvcVIop69qc8v<9ukh^;dnHh#(^GrAB17Z6U$FU$k9?voZ>2oWh7xh0U`q<Kmq`Q0Ol6F`{heD_~PK*)CN>hWQ5{xh-hiVoCP@+$zQhqz5k_lK!xPIeZo>6XV}{$ewNuexa$7JD|;dgDJ2{YAxI#|qsp4i#30d*D?--z(BwbEq9c$C0m<}W0*_e<V>LmNpANZ6)bEbQ^%rVlRB+~xM(&{wq?RbOUs{hHVKs#tjOWDwp028u>&fE5CUIUR`Bf&i6LZi0qDi^#mf+RhqV{F|O6KWZ`-`F~_LOR^e`H9gw=Z=1kd*$*L%D{X4xEKPg9|tn=%`5!5RtJ`XU+XO<>umMa5B}A7+dPfq*+`XsTIHnPDd+Ni)2@}E4N-Kd<?ylhPXUEJ#}vP2=@A0anqWM!Y;zpMnknHopR-6O=NfwG!8{DFz=HYxb&lY?AGLI+Nii)q1FXKAtQTdzD2jBo%<mN4y)9ig46}GA&WOu$f$~XyeZF~3~2}roy006F-D}rj6?)`5i|p&d2w$ebyItgPSEAkw&tQ%N_%B4!G5`;)X{z?+1Y;L=iiP3)tLM)7yKU?enXzDRSiEOFX?o0htu(9m|)J3EViWaHek4l8)3b&lcPU-36>YR?4j<+SsZ*YHn1MmYx|G7!Va;{ot?O?i4Yln<PqrN#XacMdLVM4DjGUk3{WVKNj6dzLu+whPHqKUIVdJzbqH>p6@{e}mC>7SZUvsbU2gAwM>(K5D0uK()>!8xlYsL1P_lS)?h1XoGvZbKc7c$@mR#{Jdwx*oHWatSN+3dcT4c81;@5F281L)Yxh<L#*LA33nuB3V$b$7q6Gf;v1J7tZV!zP9s3UVWgoFb}I}^KoWUW+9eCV-wqe0xFtb@iM*H=*{v$EcGei=X%Yochn@TnxYJ=D&Z&WPmH$wx_@@tockkHe~ZM@T7`at4f0=vaTk>IPm>2krsC7GE$K*Y1f{qoZW6fbk@?2f<(khP8l_f2vh}SsmSU9`Q3V$hHi19P`(Blzdk!)liT}BrWg}NXzZ`CV-NF$9WMC6jEETdr*PfzjZ4Zjj2izkv<YOwqY}N3zje(xwz)X+(n`+`3f5H0<}-10BdO(a+O7@G;zB}AL_6r&nbjb(BjU4tn6<BT)~zK`>vQZ!<I=UFCkNy$d%zL&TKofhhjfZENOvadJ-w|3jiWpvUz+wNYtgFx6XGY8g`#{M;Rm?XO!dKKoyH{BY6<?PX7c8Ia4t0L<3s_X%-rNsTdbx$2MCF@CFNi)L<Uo>1a^{msZoQ1WOO1M@lj}Jx_SfLK;1mRI<RxKWAS;nPHt?ZVf(w3<yK)dh7ie4cWl{Wvm)ya8{&UXO5b&=PDe&VXJj{!fRN_t875rDO!)G601RV#M<@1(Ih9oz{-Elo&wiPe6HY;dj%k45j$dHrWfTAMN&$M)=;zU7hw2%)tgIjmz+ivQk118bS-;yX&X9xj0Ztu&J)RFZbXNwd>qDjLOeCEb~-3%Q=w_+9_mr;%IQabhv_8-EVFr@)Gva9uM?})x_qmpO7E49QMn%+t;mDSe6MINXiWZOk63~@KFJ#RfdK444>iKuxDGBEVh@!s=`<9ak}3}On3+vC9cy$Ly<9VRLuIKQ9@Y(^9oJawE<@ESVY9K3=J>3@W76KJf_s5z`866v!Cb_;qEz(%iE(a3x<T&R9=B)Gg)XY`hkyzeD=!9Hu))3HsZtdZvygfmVJ%Qxf8Y|@m<x#@M&x2cis%!EBbyjYS`&(qZanT%d;7?A)Mi|-VF>M6GIg$)h)W!mFy?spZ#;uVh+4Yz*xyA8qh<OC>@Jfv9{}D;`pbvVnye4~I9HS)Vc)a}jfs3S)teHof+|5?T!cfCh;Ll4xvwf<6GmXFBJm;!N$rI}O&1sef=5FQ?CUbHcqk}nts)42?!ZZ)+=|4X28wF0^Jba|FmmBUiK*mS3mB1))(Rd<z3v=-5RR@?D6N>jb?abhSsSA0y_wM=5Tbf89yggR2T2!Nt&?AikB@XpG8Iz>J{ZDsbZjQaV?I`k3xc}|Qe~BKX%k*omzqu__=Fw33MgUL%tEd;>Y>}>be36<T`Om6Le&0o4DJzUq}`h9jmelOH}+w4rXWP|5#OPF^Byp6D2tT}x=kJGM8=~y`M>4|5a_`9&t?Vr%pWJVg*x_iJx|JgIyEC{-%U4utY%YJ25C&CmA&*PO^ohKcFT?b3Dcn5_czCDdb|So$?elXP0x`~0XMNsAD-Dxj`*c>0v%1o?B>q|g$`XflCIAH`eOVZL;!+RXv4dX2%0fJKpa43%2jj>1-654UZ&tY{V=Xo&aDtu<KC5Vu3m7M_dJ?d2~^FTjJSZx*HAjFp)M)xTO$~EO8dPkMkhQi9yP7?Jzws5(K25`mNCp24ZUktMcCoVL!rR@u&Dqf(1FM~Jf<aZrsmlBjuAu9^>%TsIT1aUxZhlSJ^MYEt}m(3gJ=}nN%Z?%n)X>1H|2=19zOVbi%S;-lQbn#Sy)?yRN0xr1BfqQ%sY4Vgvg=V>wPUBVj<`<Hjyu_x=4qI!&)6dXF^pGS1m<zp??IxTQ&-~E+JG6Dzl+kL!Suge=ptJ<z8#I5k?J#8o>?t5#MO+5RFH9{ao@=5nMzwCu(y(Ud!wqv#PsKF#7J{l4L<i?QWlgo|;RjVaoVTVUVL9P%o3OBPF+>F6Cke2|KH3jeO3o1Le74+m4JY$QM#5=_>z|qY#~c)>3fIcV@x#G*(H|f-)*EAd*J{mPsxmi}f9BpiT{Ykm!Ta1z<0D`naS`&Pi+ePG)iD25_KzlxE4lu7mvD8{bpra22B&Drs#!I**68HliTofQ>H5V|4&nSI&ZW+dV;AvY058?*pOA6!yr{HDHA-7OHO}ubHm~)c;=OZicRIbVDu<)p;+4yfAWoM!VjLGwFoDChvf(&B(dnjampJR#ZFX0za}uV1%K5%mw7fm^CiaC6QpYPBN9(NZ=ZF5gOBcZdt=xHYoH;QKAr)-rtWbX-lIth#dBcHCWP);=r;=(-cwkdTVQA@5#62w2Bu%IGizhVB^$rHO#m4-R9mw?=6X=pRjXeOwIHCoSJzEO+ENq293V-rI@G~>g_svzRN%-^Sd^gE^hccXcw`ImRR0&ot1t>ef+ZjGiT|bXDEzDj<E^TOBF#_!7C<X$xBUlIqA~d5e{ho`UGX51NTv6fAZ4^-eQ&?G2HA?YKCGr`hEVAi<Av?9xXr)p~uLjWbKa%r+=xLhdQ?ED)+MUyt;cj>cGm--}+j^kl<Kkc~EWya<Cls$R2F(@oo-KJPMPNK#>9ICK|<iOV<W-kRmnQTx6e>;T9e~e!r~`>-;v@<Y;W|%M+Ph%t!_`GxaaKb&=Y3-O!sTVD5X;wAj+=ZeN&to(=WJshc+Gw2F|Nx2k91(;LUsRYbf+$2BF8E^dL!6t?XN&x8o)R|IqpXM*?oMqus1HM-y$$D#0<1QF-174-}=WHFwn!%@tXP$^yq>1BEG>!;x>YgRJtnAS0wa9!nWur9WLThvz$r1eLY8@&{g0(c;_5$<frA0gV@<>Edn6dx4*v26m49Ce?tg?GHi?+$T|uhsw}SeK=&!a0+NZkXW!g;g^Y6rLiJ-Ab4~2pIIz+IElZJiMFTJyBt;MIz@i8)Q-c;9cp*{oBOu|N3M^5u2B2*yrEV>xvr+k9c*i_rZ$|(*`EI*yuIGJ;V$93}iy3aj$IaaB;#ue`0s~kZ8yAf!<&t7lvXCG9g4$BIJIM4C+1icOPJ^6mCnvB)t=>9Ev)~PElY5yI3sv$<86jSGdI&BU*8JC%!bHZBRQa5UX12t_V$AGPyiXgGJL^ffyek_S9#%t1Ca4PR4%Dp@Wrddon7xfZbJJ*FhV$#k=%BIT1!L*y{}+BcjoC{O%}o8PjU!!W8uer<_e+hn3}DO@_<Ty>~@yzLQ)dU($9sVb5i3Wv70cpK=gJCG`7&IV0CrL}M-Bvep`5fW;f*xD!l(2in0Pn{Tq?RXcwrF~vk3+RPfbD6kxOpf~3~buRDmTl%fzzKVq$o!~@V?c6d%$l_|*2mPK#L@09_C{#%VpgJd~z?#WCRqx<rM{RZuB1fNMEiqB%f{Y{ugh<jte0_KtGl0IpRY+n`dO=Kls;*z*!E9B>yeftaX&iVYHcPVTjvtbJI47JK4GPu;e<m6ucwnO15(PRKZTV{i#$X?Y6OXQ=q3~HZ3Vz)Ko)}Ls5Kkmh*9Fey{c6t(@!yZt0wtL;#UEP&Q<%qv+>6%qVjNQG%CLmZm#wK21SOiuhG0{)00bXlBTK?Eg)Nu`Y3g$RBc*s4`jm7UZ9J&zTpRYvF^M+&$PH`g0frmiNbMIlBsx3^H&Lw~q@+sa@+xuAWa<B>1t6x7)9lzu_CSn9-M4HZ?4agVa})G^|LE1jiT8C~wAe2d-XzZF@7b(u)jcgRFL%0tEd`pVtI_*YOyQZpHe<PIcwg}}4hyHdzu#B4`C_BTw-j0USi#)Z7qBKRu~kRiK-+8Kp1`?rfuZe301st)sKT(50~t^3%k=Q=jj=id2Px3X3Wg+t*q~dc;hv}@(;5IFs(5UXMr<x#Z^o*Euf935;=-QOBQ6-m-5M?ikhqQzLio7|?adzK*a4bRyqCKq!E;C`UY5h!*?t_K1}!U2;DoN)$#bfHU}=v?z`zKA2M3}X5k&Jw6S?a&Y*M(wb%L(bX$h4@_1Fmvqi~HMP{2*4KY1m(u!`-oT<janJ%S^e6;L$68>UU}zPwQoXRs`kLsl?jAj@+G-j^BnZ@^t_E;(o#<qdmXL#G-WjC?RS7~TR$Q^nA0T4pvCCJaOCHS5aoHN@mNJmb$oy?{7%N^tGSdHtGgg}LCJ;g6W-dlM_hOS@UcxFms7$$4d`Cpq)SQAu)U#dOlII)yLd1p2b1?*y09oFhjZzGjZy5mo6ImCc1*)la6h3zJ?3?Vc#tutMTFQ!=7R8|455Sgcdj5e`+=VVw9)&NJis4zh{HJS+4@u=Qf-(DqVq6hveRlT)&W({Otwg-m6Rl3tuB<Sd0)-YAN*gg9P<!=QKMfep`K4qOw?4z#3`IQL@XY&qjxoGP&+GXd2^P@+71p!|wnI+Goys_ERo`xe#Cw5Xan8(C%VsdR4DtDtI6kHNL!Qz(r@=UQT?<T~t*S~)MB83zLS9(vJ@bh*yGv3-FXzIEnDeeB&k1)^{ZeJHmkSNktJXiIs%){XOt@?7ogS>C_0E5&J}C@bDZe9`^Y8>XV8DR5Ib!Lw>C1+W5>##ZyH;71DFur)oYh_=ti@N`VuLl0|Y+fH;;g8@-OGkbuClsqE}>)tifRkN~9KZsuaW7QTlnvnFL7Uw&U(4C*V%(=Br0LAxMaZu*KB;CHck8aUKLXL;KFN7)?Sm((^Ax`4Zt&vZ{2?JzFvg+&L-0*PF`QcQ$L=3TmlsK1KM=tP?t<-GlJ&RHk>e7}4P*<^l41%>A94ShUt;%q*7(*d&9xXj_NZi8>My!Gk9B@W!5@LdRKr0I_i!}KfJpKZYy*r@tCu3N*_lQw)8Nx3qfF(@RRpH_Pur`7vX9lQ>h%HQx2~@jXay$$K94kj&F06utcvuBFU3ilDtk5I%S=^Blq}J3JF=auJ*&BnrLonEl#)z8p?loOPJ!*hf<zq$kf&#dULken0n=ZJfDoOe;huaaQMV!cJC)5Ha)ER{quR$7%Tv8WqBkAT;D3uYuCIw<K^p<EMvGIo)dOQLKG)&zMn`Atz#7%T=(uL^J0o?4j4wA45pD-AjD54hDV_z)obo>DhPL7R;gjQm_>?#|@IB&CYe}|RSNSUznA@+bd^cd)?GrVt8`VWFB`X9t#QrIPI1&?7x-^5^U7*Aq~6fd}tY=_(K(!3)M(+D9=3nLoh1#Wh|2@9{tV;&?n-m(~=E;?3)hj}wAcO_G}t&Xp?yzFB@2ov-TLDkp7cF~fovRS|hS+1TDOSiDPZpRv0s>(4O2Yj5CC_!k|-jH@!%f<?Zr!!4=ny_#-K?X<?3A0$kWnEy?m0JcC4~-leimK`Hf5y<!-Nx0Ztl2X?c0ePE9s*K=@|nE->Dda7t9t)T{Uoa=vu)|~366yf&Lx-ApU*wQ`3x4MR+CQ!iEi!zm&0B45>}9_YzdO)Qf+@V@N$`WM-o3ud<%4DAYT%Pu~LQl`-f#|ie<ViK$UA=XJrpf11+%g5aS{_2dP6ATN~_Mn7So90ZaG+=s!oxlje&WQVlV&mNC*=WxZp-C_2OSO+w~uuN;www-D9gdBn2#4^?^7t~|sXdca<W>lV#f0$0rL;%_y4NrMwLzvau)TP%&GG~x_>##hs6)icMQR%b8+oZ$@SKP6oQmv<b0o)~eWoI*v1ZGt;jleL$vQu#ZzNFbl*468exk2^gh$)w~bF%;8mNkvd_mywGFlly};vP?TEVoXF`USD`oY@IlR+kc1!Hn$~{{7+Y@brA^%n@>gZ6=;j^Kh~2vOf4&zx%)<H&jN+v=Zc5O{E0mQl+xci8@PfyGRjgh3!hTdlxoRT8d1N7LAU5%X~m>prLtshptikUuY59_5}4wqYorXC8!yt7@@UrE2ZlSS;sXsd*#I80C6A^BZ)M9G-1Kah{T>7IYDYHe9!chK)EA396F0r)ym4y+8^K-c|I>P=)zn7oS+I`b*d206;qe$qmtpVpZ9-<L9P?3)(O$Tqy?HQ0LzyoE)3_kk7D6CwF!MB=1_-(MT!(Ho^PvKk#AdW+88f&bT`+`>!)3oHw_3|jX>|~}-k6cahw&;|onJ~W9@b{~3R`{QJ`{o3hA5YXAMV1R{U9fw9r@t=af+hvJc)@8<T-)fn)OQ{KfZ2)E=WUp7RjAEiJEcP+Xs1I0S4NPj}oW`4}gU|E?^xay=+G!kIc*$^~rD3nj!Mz%mJ~aPUil(%MfMC0pe|bZ*qbc(|5_R=8RXzJXo7}`($zv;%pV%SB&I?cyq`ji{xcbX9ptS0z}hcVzm8is<4UdWcw?|%92(*nxD)sK&i|m*|4NCjoDx@44_PoG%D}E^4b*@)|$Kgg<k6-Pb<x<^e_ggc*Y8AEO<Xd@vgg1ieN7BGEWOC+~6~<&i!M1gi`5;kYyv=#O-}IG&XNVK<}XO^M5GVRAHf}nwxjscw}B_UKNyatXRVF&afBNo9#Xf6|dEA!P-38mB*(|WyDQ_mICfAJW3Bxjd0KY?3Bl_Znhf6C@S#-fE(=Pyk9_(bXSoC4>Ib-ON}B!am@%U0Cs!f%V>Y(-)Gq5`UHT5X>618Lah#94P4mQSmyg`@sfsQG2|Q>PY#qmu-L}1WVRTu4vz0wI~T(N(;YR-O;aSubsfK*al`d!1j2x&rD8ue@zvnc_dDfP$Gt8=*o&DLv{p?mnOxn|^+`#kgWVSoB0(X?sBhA8bGP_yX}|=9_QIhHupuyUSkjLvPiZz()MK$Tu_Ze!*&i@t-R|BzE4rPiL<Rt%A|tql(;4?mb?kD}V_goRLfJt#eR2cz-n%Vw`M6Z0vG>|%QIUTnmbX}nynPll;|-Zh{Y|E0$>P-Kz+G9BmPHbpo4rVAmOQwEGBQard&6SY5mNe$R_Z^W@sa}LEvQ_E#0uDuB=?IN%Lsy8(Bkgn`GNTeDzjuIxu0iso${EICX}Bx-D*_I_Z1woT)}Qbdv4RM^axgNDSUS-Y9bT7F_^xUgD|m=Pem9YKv*9&>EWykhnsVs{F!YTB?uOm<g@l;A);awZUlxxoydx03|J&8?r*wJDm`gBMG!L&EWs=k4$;iL`9sju0E0l@z{V^NV6;YHI1;fZZ^qJ<suzvkk>=9cgz|+gMiL@1Z=obvsmHc#*g1F)0Nep5f1F1rGy?EMrselC8qe4P1I#ylLwK!6UJ1RmRyL(L8W2CrV*vf!CV11MTmHp=57cFZ^s}XA6xNM2B2P6MGujWa{o|VLunZvz7M9GT$TEux9u`;#XEdgymwlU%$2#r%FqnfI#}}2n$sVG;^s&-0cv0O_3Ie4gOy!C-4ccRrVyEe+a0<CNKDrCUjBV^D=eF}Hn?y|L+Dp%Nzn8QdAqnxEkYI?FW6&aRM43W!{mw9GgQn*WXNoiJ_`eTh7x+HaRqBq%Ya-`9PNA`-OPE6Ioh2rh(15mP3y3ZIV8u}ue`D<j;5)qlY|xO)9A~)$&*@kQ+T}m}e^CJ8VaM;0N$QC5A918@Qs8@`4f(a6m^I&)^fS5OLIi_^ZK8gIAk=1u4b#z!jwOyI^f(d+#38}^u)5?mxNyEJNcA4)AKRyw`)0!fZoG1iTyyo)C0R-Jb5l-&&>mU;!XmM3OI|Oe*jM*@%O@#{Eh(YQINN38MQV~bInJZLy<ku8T}zyLzfu?UYuq7eo-i5y2!9_`LXnD*i23<88BlI>nR<XmvUko&{2#tr)urCT8sy<g|FfZ1tfOK#)Bd7aS?sFcnvxiQ!)-C0fz=0S&;*LL(<eQ#mwkq?m|=aPYS^Cvs4|niA~g>D0}9ebW!h;V+=6tFF?PNWZ9gLh#wW=yQSb9Io$$<oxtf*RJIpW!&Jok={Zzc+WJ*anS^X8tmmJ)DKI`QD9+!a8Jjw}i%OP|_X4P83S&A0Fpot4tRB$(`BQw!*Tp(rg{6gprmcK3+!H;|bAz#zmC71oE)raNR%&>`n8Q16vpm*>^-NFf!_xE9eVbCWuTinh?pdUY5h*tA5Ff;7Mqyf!GcBoj`u~BdCNSG0;9g+!hWuQyD)=hOy<G>t}fTpvC?(!FT?OPTz^wNV@Ky8h!X<kGKh3iI{3&b|%5fm}WXHaleRyO+QyKU$+lQOd<jX9}X<=(W4d8)>i&@zCTt<5lW9({ealhFn+4cR>HMb6jh<$(!fb}Ud=dlf&*+Pfy0m0|O{RM$n39zn(&`H*ap7g)3ztn#WwvLcLj*VCPH@4kWP#uI2@w%kB3YRB=3VG|CznS8pTI#nHJCy2qapx;-vSSh^DV{&R{EttL2qviD%AfVx7F#M7M`GiAaal=5k6g*PVay)Ta{KdHi2-8tp@X`1w9hGJFYz*z$BW+Gz+z~0?I+M9!?O%9uwAEuWF8JvIJ%Uj{_`K`Ff)Wv})&jbIVR&bM%JT}ed{peHCdY-0LW{yI!l1N9pV$B6a9&6eP6T}7<mJALJjTh{+E;3jrVR9cJe?%oJ0d&vGdmRw7&sr&7D-UO8xjohw1HA)DB}=dFLuEViB+Cc&S*K%%aCb!lEQgLQJ;WoK>8T@GTr!N&i2AKihyErJfi8=pO~_B<*WtBwy~VelTd^6y=~rS`;KgOPD@RHmx=b6-gd(GVv-x%s>e%5WV0T;&P2H#(ORWbA>`pkfVe1+wLbEu4ga~av{x)eJ8ZMf+8}y#y!9JBgwzJB48kQj)Nu*rES#h&OW6{rqW-~8++1gKTL8`mOjS=x+p&Y@qkfY~0pUe1)A7!GOZJ!Jr||KtDtuFO=IC}T#naGpC*4t(%b0cj?6+<L^(S#Bg0Rxonq4V{#+wcacoV`kSX$@W<|a`|l_*6pc`|VfjG=)mKAvFgF}=agdb>Ln@f~^UR_P5l+YTB~m-K`H#3LC!DFMBh5pZ#cPLT5{cEov##9`KcPrA7SDno?$wqDLTT*?*_xAq%B*ve4dtxS78-Gte|8nwOBe<}cn$@YURKZu>(;t95VS`ypK2=`{1Sg)JF=zH5*n9x&=Hu+yzAnhQ~4^s9yYkxA^gJ)l$ZU}adJfvS~`qs*gpL$9Zjt*?ncb*<F;+N)RZR%uA<W?Z>`zWx{un&G}NS<T0Ae&w}Q1cS#q+~1q<><Ya8R-dx2xYPWBR*_YF{H$H#x2{+nT*-Z7~l89jZCI@qvs-tiC~c!7GM1>tByFgET}S8B}ZBb#GV757NBenc#nHj7x9?aF8IyAklqNJ_rIW6GG{9k;*8e#TP(WE-H^5TL<9JMzT6}L9Q?o|FOM@p^cF7b9!d<VA#3EEhC5lFSrPvPholFYmp4U473t)p!jXmZG#JOJpR317Tzx~Aig;-yI*eOA6Zo|(xuEZ_RTo`_hQU(NqOl+(q`EsSH*d=%PXMJsj+L%p4Nf2wI4zT|1wUh^R)4sn4b3i?mQx$(?e(zw>bZ<Qj{}8zzW5#N3|`NP5r#CQx=X6m*e#9M!aI}kXGs}TTm^yPRV@NX&n}tUz_m>k4FRtVPG27*i@K!Ldo3$g7^VU*Dke4m9vgn2{C_-$yHd7rbH2c|ZRYT<c;I=AI%kD*ip|pVpklVF(>k}cMkg?=Sb?PNl-PVDqMiJGu~HI}jRv`Hnh{I$8t|DcA7lNOn{pRI6GA|sdFYU>zzww4mwPX1o)o!D0DI=(3?!g2+(r?}=s(!9>H$3xdl{~J_b2ln8Tuxdxr8#m1cs6x8l^6JD{^XLtw%9_AxLA^RE?{GHN%(*uahmQhPC!H+tC;_zKJ4s08)c8xp$mblt!W^N$=t_&%Wq$v(f$Z<XvNtZbG@z_~r%dTIy#DxSg$#kXw$gm8>djv*#Ty*>`8!3HxdFPdBy}vY?Eh#NmQ}nsu3qeJOtLyYwIG(t^w0RH>P6C8Jwop}0Sje9e~U0hJUFxUiNa`qrc%0c%Ya-;;G;%Q1#L`p3#?)`pBw;2cQDNh{2*^qZbdDH;(ZG$o@<p-$N0ob^%zLn+fN(7Y{^e+$o*jEG(!$+utJOun#<cH^Ja+dOW?<PI{y=bsDN)9aAR^h~AusEt4O$-;1Dt9<yeT?f5~;f_l!t%BI`ie=Wt^z_93nlkb{DI6EjD5W}3w{1Dg?zm)?q3m&jm>#3_)C+NN0XHHDZPD@f`3sCKKriJl`Nf781#n&YlRp1$E!RdDmOolYiUj=bkPz-cIGS4hpiu;RS-i}MDP|My3#5_tx|DE7sxAs`&@rKK!%B`iJZ<C|8Rg!=fog{K>+U&Ou04h_3A|3A_1yt|+~Mr_KT2b9Ox$R>cO_(Z^@y_hqxN^`-k(OR`ILLWjEUia(n#9)`X5#&iB4d+19I6W*a8#`-?*&t{s^1EK$`tbt&T8}=$cMK6%2_7C_V30d|t0uce19jkDdbcWMOhz^3AWgO8YTeG7l-=%#8DFO-@=ee@@Z#YT&w|1t(!_ZcIzEL$AqbSmS9>l5OZ*RnBhhC1X*3;c~mB3&y77rgw2qV(<>=(q7T*6A@M}?{PGS;|vJXVgEX7ANV>MH8o{)9=E&1eLh7a(^jj%<P9H2c&ych__L4x{R`PXK31#C*w3Y&lzF>C0jZ!)KNQx#_TytIcgQ2#QDs%)+iDm*)|`P3z+Lu$(m#IfMsk`;nq$UmMryZkQMGYlmKaE*U09PBmQn`i@QdXVTX@R{Pj#hX&;_zz5ScBX60&e0N7FMHK;Qvdp+IaO)i38whXgLLaEU03LAX%V>bfpb#6RDj;m~7@XUda|B*9&u<9*11g)e^sv#G0Q8E%RTia$MV2Ww7*z_2`2KuEEOVegq#Go6l&3+xY~QRB{-1fGuDkwn|ecWH9%s`vhCqMQu3bj$trdKCcG>QCT$tC!*D(qy*)I{En<JI9jGF@{P6<c%I$!uUvW*Af-5=?q0dLLqqOf`k`OgH2751e8eafT}z4u-Avm_1=CfoCNuA#D1Q|hlKoq&SQns*kI4-rc_e0Ju*?P>xFEv#)~~JBzOEM{o?^9e&?bCoB?)Zh*-6$Ub$<c8~UUB9?ydVQ8R_xU@UV=BxK+KJa94PjR<p}L4%Ac@96U|oSUCq1T+F52>2wz1O(b6k$krHLD?VPb~Ortrzp4!MWIAx?<gjnmn$SnL8hFbC@s-7ktP$n{eK(PW0s~9Q2rC^!7LT|mV}49nk={!_^~0T8L}bT_dgPOKd=@6dr-;Wk!OI7RhkeDZr4B)fnHF${>l5B!Nr6DN8qxRlO!NcXZk2}^cpkUIW$KYDg#7OetWWEPWB0T$YNujL->>K7sF8tTxI=GGClM-N5U2rzusCBRj(LlBu`JT#7&NzmSi#PhwP?!ms3E!EoE>7+N5`XBT!N5t)2XwKS5>(?`@4YYJ*}UY`RX`1F4wqL<W`7g;2_gvXV*kc~5iD3>=>P4`@$?X+T*8V8~x)?+Qm^DRVD$9d`iO^Bc4cwI)^~+B7TblUZ+}nN|zSKq>>Ni*$9{99um&akQ)K7!q`7ZF__F^IK|wpc{Kgwf-^oQN4Z2Pg&AlN}xezgqSH<cD}2w2<b~KLv*!LHHD^o84m1J;M{Wt4tpjpI*)%(gc<eFQKnvs>u{Jc0?9`(DZH8Dsk*He!N00--tNNB+@WR~sNGktHORG>_RkY8p<!`SRa(-#z6c*?@;m3ln{3+>UK=eZVaNuvY&!N>Z6uioB!dMq)Ws^)b(;Zx0J;aRH0DJ|qtH?Jg^}Y2gh?iPjc0Wz)ePm;q%qNbu9Dm8#3RgW-AeZam3*b+@50_*N^*kzcjBgg1B&c^Ud)P0Yzo^USSmLc=j-%rLo4p}BD>S-G_{6Vj^2!Xxzgr8mM?0n)wL!EkEWhz7+1NNm_o0JT7fuJ(~Q<e%%^rJ7}Jnhxyx~(>2~G|yGpD{3LCoabT(`N!#FD@aRG{UjMXD0Vb1aA#c;?%CLjasN9<=>L7`_*wiT~1ScLsc0*cH43VB{>Ve5fMr#c8whXP`jtV#fFI8pYQVP`?(L)?QFzHdTd*f`#MR6LEvU9~;_bFv&(U7ZCgWC3{BJjtpQwc>ASCh+URws-@erFW)ryKRLCD`bm*(5K>$iuwP0nlDI!$4)YE60ZbN7o-R4X4?Q<&#Z)32Ns}N7T^Xi?Me6~B`ibV{B^lxC}M9ihD{Y+IOpxI%K?!O3s&^k?8!4z`)Un(ncABOj5B1lF_1j7Js>mn>tJf=Li~tBtkpUZ@tR#?k;hM$xG<s|EEzO^9iL5>o!*SZguK`ml$$?NU7iF%MQgX!8U`3og}^ouZYn!KHU`k)HO*=|hLF|kY?AgGl<#T<*{yyCy|S`NtlRsGvX-Q-d-GxJV_Ln=6*{c>=dWpvDKY<;1v{MFFtmmc<;ENX^(#Y4heNRw4;}QEWa2rTq3XoMoy0>RkB1YzipI0dHueyk=m6`OHrLGP7@GHds4v^5E2~4E7o7zI+ep7qr8EGoA2eY*t*Eqe!ylrML+nZ{njV}kg7~=RK94K<Il`meZ!)C%F;(`e)|p#AMuBg92U&{y2~)x+#^nl;(+U*L!Jr6FTmRpWfGW1mtn3BK)Zla-7=w(F<vCMl_J!m}r?wGagDTN``dl9Wyc*uBFC>7_CBG&SD(8=gs|XmHmWke5n+i5t;*j88qE8RSo7+d6P^dCKKo6Nv>#%{>#25wT66oAWJ?ytLx#B4wIIF<ZP)cgpQNdpL6hrkv_IqoEf$C+*{m3Y=nDhdU<y#4zS)suk&wYk~NJgE7G`4mc8BR<XLFldO`;Yerg>|@8#w<xfpu4gky%;3)rsJhyP(dgDIG}g=H&5X1A3@rEYqtopV=iHSvEu4KOlk1n_Lxs?i(-EjD8ZRzg_hg%)v<3}6s3Gj^+@|b{E^$W4no92VGpX~JyM&tug?)?{*+Aq*&i?os;Q^IH{=qd_5g(D)I!tEOnT7rPYS9Y@wwP~v>5P7&fYs}eA|2heQHRTsF2yogB->TNhg2s%aIER#HN=T$?b3DQp)5P*CS|an5y6ju{uo4NGoZOI?+5m^*R1Nd*t2#6A}al$?3*&(0YOZ`9n>miG<8rSg{V|R1IQR(!GPc6X%t!*^KS84Lt*21Z5m`nDg8gRBLs+xV9@J6fqx-SkbiG-Wpv~=)d!XBtGken&!vv#0GL*i^-ah)!*(0w8E;N&)R@Tgmrk{TvH7DSjbFTe9CWqhr#9t;fxh9?pEw~QbEWfus1-(7+bGKMW}Y#zn#XSh(jk5(f3{@wv#5t`H_y1aDI%7@YE}uIFRx!5^gHVGIe^#FWxFs7v`qbNHOqpWw}@?u+NEMQz1>uBuF3PV>9pj!eW=2oqsE*u=O(Mh?qe6Mryvn{)HCQH0blOu0rUR{M99EI5?gTcx^<AGqAL6^B!NUDfy}FGzKPJZat_(2*jR+JjtAT$SO}UXP-b^-t}=`p0fhn|8i$p`Sg1@yeoJ7;P3qtM(38+4}5v+B^R+7$D#HQx$e%KPxPPo!8=+hcE*^B=&y1#)5XyNNI*uD_y!nuJ;CrV{90_1BG2j$nooCu-<4F7pF@hq?@2y8LFg9$hO#bVlN5v>92Pn^OaOr_VG9A#0p{ds<@sfv@CYYihX`&16MSKA@|kJO(R`5(F=9|6+#TyxACP^~epc(7M>g^BQa6x>dqCxSdU*nZVmJg$Env(TDQ}ib&1G<68-u>lcRcz!v$2=ygA~Nf+cFtR>g(4w@nY1;L-D%VSi$+?dStOU56SZ&${}~}9=`n@Ji}}nQOUP=2TC`Zok*$WkDTOcqRVk$oFBm%Dr{8&PsR8H37k0{Jn=-y{gFkWQ;FccYW$!C5vd&z3#<rsoy)<~mxMHvYZ48K)=P4i-nWY(R3FyH!ud`5U=QAK&>oS!ZJp@QLQU~}4Y-0H!&=%{m(NKXL<ZGeNZ$EFoLQFp57sX_#p)?a(#x{E{<Vqjn5S#7>N__89yH>xe|wJVb@Ir~g*$V&K*<<vKAs*Rrt4WwSm|0H%it3L>{6Zk#5LGZIEs{g>o$fsr;#~7xM3Q!z+VjClL#*oEsTo$B^q}sZNmTtr$tcq3FS#5A4gMwi=6Qm=}ZlzVllZ9<wsZv-~!6$>Fx@2S+DgG8l8w-9Otg2*t@%x=?U|*T&_TBXUjU}*+A(6aMGNEGAz`d`vu7-AB1l&J4yun|6+Yxn&*B2pn(jdhFK7<50M(3?qL*$>sGGlte?gZ80ajjR+%9^2K#+k|BBohRE+7;xlp^Xnwv*3KHye`Q^Y`z_C_`5;Ao|Ubst>RLk9DIOhn6v|4ADpckrrH*9oW$-EO;RbHVtnRen$<fK=&rDcnRrN!~(Q*jY;GoZTuvrgU<|O&RIn6#AIHIUW(kooMo6n)nh|hxs!>(paN$<UNK{s_ATBQO;cTGzY0rWi34Lbmv3WeI>nZF+&D@T3JbV*Ym5R)G$TS0(V_fn~BZ-w}vk)B#k8DE%^tBZB2w}9JMS61p(U*=X;dD$l@Rzjd0FFS-P5C{H11}N)+wAf-GrN4bx|YPntPAkWm51&Lj;bC6ZoU^6BpVE<lqTr%!6aB)}3Jbu+cQr9jzStvmuONQt~0xmteMiq#>wWZ_B(R~-KC8V_qXe$bC#2J+V&p4eO<r10Y%Y-o!ApYTeCo~(8NsF#@Az+%)`@3q%X?_U0rhp;z7DR#~=tq_zH%V6f{CP0JgxCBZ|?0{C=*%(G|?kq?M)-j<+>*Wb)b@&CwF{ZylUe~4|Zx%;>=x?z#nXObvC%(sFWlk+H66p(+l$pB$&AiwASW^G0-%doV77t<sq9g<-`r}lTVDPB80s|5^MfR~Avy1Q1!Uo#-Oc?Ys3--7xLt~wQ`x#++Z$3=#+97#c=@bfgDdLV`i{5!MBiQYJDq`m^-2?8~Hnf)>)e-e)L=NKI&lTuip{eQ6FBQ8)wg)sUCl%mZg5aVE23;@(I2uRh`$=^VD<Y6}L~f}j*w}*@(<#AW)=bTF5-JN2VmolI3VBtXyg%DjQ_vIX`pc8D!>aHc{a0O{*iqokDx61WW|$n&epMz^jY-2<1gFpz!Vq8Zl8JvXJd+5@h5ARa9@Rx*Cw(U<$bNAknWv&`N^q1xs#^^i+=WwHKu4HK^VLE&Nbk9we`XBNxGkX`;ZU)FXT4iziZqy}W{<Mup8&vg$`@hrEHa{X(9vmYDh@G=#JmDN?`N;wVhjtLA|gScu!jY%(*To3bZTI|k?g4)NF=eef28Rpks>QOp#kSLdQ7>w2Oe#%5T^hVh{Z3{e>I1o5-DuIW@6dECi0Snpzwo#rNjVUc;k<mTwL<d9~?p^V8$pW&BCkf@xX9d2bMY=hb4WU5Dq>U)y&df;s*bc#z5L=gj!$FJ3<n|pYp%Oqw-v79WQ-*O%P&g*b5bts<_U`8Glccs;FLEY3@3ViA-wJT3A;2v)mUN;F$B<a{9vEfWxT9I|9n9sQD*&?Lqp71cg)vR*}#kp(_h4R393cl4qQBCeY8s`XC_{3X45~p9iIs%v_n|_n8^Vn%Ea&FvNnQNLbMMosOopWpMjwpWrfJo1Xs^n-C{#f6!b=X(AlQ;lps}HJp1t%;6!SnW4A=w@W*gQz@4!GAG3OloJ8tt@88I4uJApBf0cTJ+P+?g4xW6k)y<@p7WmEZpk$UQtUY{6;D?7j9TYXdy%9*C-N05d@V&x?{-NrjFbiV@5V4qDTUj_xxcojp@|MRlQB5uzk>T6<&a(P*iD%6bP8?L*G?F2mK66y747#Sa#furq^qo1qcT$b2eP@kv%qVHMNmtmqQf)o=uWG6*$}joX3Auee^ht}iCB7Ey4by_oF{AhA9}qlw|i^Uiv9k>oTL-Cv}<ts1_hzQ_s4>*oaaYY{>nTDfQ4`V4cT&{$Ik0?DB;`a|7BR6w?{@AO$HQ$hGsI7`<RyxmDJh~Hnf2i{Ef!i2*JuiHsFqwXS<F-f`1QThLT!p8@I|3FAi$R>Ppn5b3l`$MYrN1Mln33B2R!(O%k)kCvAdaH6RK2{bSUL??~7Xpb6Cnoi=d0p>dlWkmiV$b2JlBV+_Jo>0*&?KO&LOtf|*{#>V_neFB{9gdj8XJaYvu4ePb^x~L_1&@Bh&{+ZvPXAI-6CBmVR9^~oK1+<H$GlDNXwV{zw$T@$3L)Qk_s&wwV9zVK@uwwgQb<|N5FjO(FEu}MG7~+?qVXHB-FdN!mZx6{z;BAY1AO47b;9+h7ganfVZ~i1H7lxE3x;)sivpLm;6jy|~V`QRxm&}wWG(576@>fv=Sm;9~M0Crs=SSeaFz3odef_9P<8~z+2L=AtLxZ!u030{&jDcRkUL;AA?(Z%T46l(d)v^;xoJQ^VaA}OiZ-aHnu=xzjmx>HZ7RLW#k{D&_ez%&Of1FBC!!}AADy^xcNPt6~lfMj6&*$h-0XS?POXS+FYR@B$rD1Dh+ye#B?y#XD;<CiUb}ZfJ@yT}Zk#GfF7N<OQJsPF^0{DKu+!NjgM<^jAoCA8w62NbsWtOHzAc5kMB;rAhx^7rN;}}%?)m-Q-jh5X%^(++Wl^n+!(H2O9R5cgJ%-M2!KHh9CzV%QtXxs)&B-kg_*H18CrZ&#h5fOz0XQvSGX=I|&*&&BQ%Pv1!o^yr>^d6k2i=;Qi9S-R;G(D{Bb;38HEExs*eI!}cPz{UlhMV;KYCzfS_R0a*+Cv4Kb`Uv{czlukS#d!c6oLk5ru<4&(*9e8Sc-`$-neox?!!k)Gn;%PXzF;iU)qN!je+g$nm`X$bk`oEB7+IDE+<k!+hKJEDBB?F)xpOeeOA^qBz$A?FO7d=#R~yLeR!5YDgxQ1QF<8n4Qmj|1um7-ou&__spV?$&JoTsrJ3xv+eQ}%sm%G3${=fC;yYBm?5GSjK7K!dZf{~nz{CX3m>PN-Y_jURC$f>oJB>r?T*Ev$=Q67Y&YF&=(poaovB;0k$@bqPkAQaKHzTaEk$|h)00gcS>{KTda}ZU%V7{|dZlf>T5UERe@9P{VR!2<8R1!uQnCBBll}L^}9C_R%7+U|Bcc~<>Is7fI8hVkWo=<n#3@O6yk|Dw=svD-pF0GenbP0m2=fK2#$V8b1&@Nl2fg>}btqUc=(K2|cy`!JU#Ly(7w;dk4q#K}2WWGv&DDIu;F6mDEjA_k!-4I`6Q2*9Sd}EOTXmm?#bfKACA;bE`Pz&reFhDMnnx1;K%F2WqdOzwaca^wcUO2=EJMGf2h{CJ2)_MX5>+yP+82Iv<^SE{V4VrQZ5);|{eZA0y{z`FSwjpP|UCMJ>kmMuttd_=Q=o?;?a&iLFIRUrxIk(MT?FIk!SGW%BofF2u?R%m)X4nJ>fXk-BUJh*y+s~XuVzg*vCF%+UZ5Q|rkU6Y)PQ1sLMazh1{0L!~E!w-YOepYb=BcLkl(b2Bla^~I(`Y-%+pa^_gy5VW5(6ru8HtfAttwL$AxGV_6$08~D_@&+X9`;r)dueVlY6Sk%~~Uo4C7A9ip%Su^wEq<2T3_JyE$UqEUwm=dWQ9Fgj8w_G-uEVl+Ufxp!X)jArQj52qu@a6+^K8V2HdqrX48cl@uY?`jLzh5oT=bSA*K`PD)*T6KN{ALMtT((YRE~l!@`i#&q{*Olnfx>P{|r!l$;3Xqf0|pVbHGRCtP}KO@%Wnr3qyoDEVki>y&FYO(WYV2G%M&%}pq9(>Qeh5WN|`5&JCRPJLsxR8+!VSxfikd&fksRj=!j(3raR{;?~n5dPy9#h2<%;`qFh+6Q$IxQZO2Xnv$C3QsS3(_2!P+}&MP7t7E3{OJ(v_!SeDBp)sU#D@hdezyy!~XU!ffrHtj|V;BSVl~IXyy}?S`Bx@!#X0WT`5@~1N!u-9&oq@Z6LkhV(tuAs!lPuG(Hs%PO~Htx1H7Z2~g(;m7EPe?SQ#{+}s9CZG?7j6t*Q*ZNchMta*W<+&G<CYnMPF-mu0r=+N^*-Kt@oYXn+DHVqZKg@Bbmm)7=+^g=5Ml~7NzcO5qdl!`+ohdPD}4(k*nGabMTD=HqNR!w?y+aKHIryZbhtGTQFF)>7(GI3D6azw1Dvp=h%D5(#`JK5v&pyW*iG#PzqRoNda#St4rNhNBHt0#o9QP;l(2!5FG-7&`>w0V1@S+{k=eJWvXzldyDc}PdM!R!(xfFn|hz;#taCTH4vs!V$#6*;tZYUy<3cuG>D6dJ?lIx?$6$q<)-k!(BX$Y$KGckNi0fT2!O(Fq*lWi>gi=gy(kNTZ|hUY%$!Vm!bo&?i@SpFTIh;^2r}rNXH%<phiwN~SgJStyAEtr$Atylo{@Tg8S?%@Fc{#iWP9FnMjzIW&}Yk|?D3)Sjq?Qs5KW^A_}_66c*k9ynt2_7R)@!AVUI>5CfYq8fHCcx+N9=!AAcnn^zcdRx`fbD#B(Gdf<-hdGStQlbXe7OxRCXL=6HKsaNqpdBs|#d;mzly3!=H&B&@7XkJbaK*S?xP?G&R%N4jP+x^0xdg8_1cD&SAnLQDAA_`3ANGmBA!02+fIOv2H(hlONL^$em8{T`Wq0Hr{>n4=ijmF{PJ0?uB5I+3daIX$DRVRLQCf=moZJQzc*<iDn}kWVtuUwLaHiaIHhV(%e^3i(D&Z!kxTBvQJi=^*13OfIg18$}GNjTMj8a>Js@x*9M1cJ)kb3+Am8}29egp}BH&}p}A-%$JoJ1fnPlC=qg{w3TftHSXVr@eORg1#~KhbLEg$4zCJ+U9b-CPXhoH=q#@_M(VdBwMvYd`8i*GLfGP~KUQ{&Xj@TVG*m-S=Bej8j>{Y-V<lYTyia47t}kWFN;|NnS{$1-|G>Ck7BFiEILmdAj~84>(lo<XGp5(xECVE*V4Wjf&5QT&L*ldr2hM<0%oQCLS8$dhsZ-SRd`TW{NyQRpQ`fER>u}(9%(kA2|?^R-Zux(0>lcs)?FE4Qhwg$(!K?^!tkld;Y~l^hUM^S=NFn$B~5hv<uh>q*Q{}ot&ou2So~qTFPlX5{77Z0V^?S#h(&dXt$2swa`=MA+122<fjhSv{Y|kr;{!nVyulqvL_FXNs8lQQ!kbC3@id(WaA0DqAMGBR#s*Yz5<U+LUfXhK;Ebg<CS9>l~zDvMf^0Z#70N}j6ob0>M!k*dFFA6H+3j==QoN@62!cLS%(O{d=+1O*DJXZlihLh74TFnj^4V@*suIro^}0vP+{tmX+Z`8M0~AB=L11VpS1!Ghm|Xv^%6y^NSrYkCIJ>qYEDr0BSgOgaYA&UKZ(WoJB5dMCR_RXkb|%y8F#|;ZRT4bjEu_{dlB+EVU<PwV<Dq6>uA#9@2loNv~K{8idsE(w|9_T25kb<N!75~4c%H4nDr-ZzkUIrZMS%YaSVtXb1FAIs!U;*C`O3Td>&{UcjE!NlQrWxA#r^*vtkc&c#VsL2}Yemf)BXegjT($!*5v#?~j&B{I}`D?saV-GBI-BjdS5mbwLN}P)kfyw$Z1p`{}+jq8l^qc~Me3cz7)f?xB5?QYUT`YxbExw&0H_qU}CsV2LSsVZ_%&yn#aIMU{pb>@NizlN9hBkMUV}4VY2F29E65Y=1ABg+#v0#Im^r*500I)E4G-K?_A0>VJfTvAs~<+doCV@%wm$e<jWjyaHlCgN3eP9ev9MFv!>vUP%IjojUQ4bG^iV*8&<CqvyG$BNG*ev<^z8v3Gi7wOeNKM}5_({+;1g`SzcR>G^Pp=0}om=`1rG?=6kJU*J7!LT}GQz7?2S2Q`<PsP4YxRf6~MAGAs(*YXXnuran|j<W)VjJ?#&cR-e#MeA~@ykk;>CeOwzWU5_q{C8C^nge)jAjkcMq%&&lKC&^5Sp}D*L<K@qVYS^<TNc`&aM&YF7Xm*oOt!Wdl1(yE7_31mSp(%9uBks(Kt{VT4>ngY_WFWypDcZmuEgPG^PKGINsNkR?!-f?ie|QigsG-2(!vb~$OT4y4rZ=<EiO+W*&e&wG|Oq9KO={e5zi~TQF6eO_0>kN1?vowa*&iuBB*=lxV>bAr9%aiABye!eZ*0`U4lbG^a+=Z)&mL>qzz{gA>5L%P<kZ^7Op*WP8!XyPVH@Z<lAg+@{BGTrR0b|nAiz!aDARB5!*iC<Z<e3ZOJ)Rhy)Y7Zf@mFnjrLfTiF@t=*^sqH!;hgW{ahB!9m1=4hIy%wVc#o<&cehq7$B;sG=1C=S5fjd+`#^1KgjZT8k|BpOCJ5Vr+5)KVK+K#MEFuFafevGyat+mGme!$jDp_kCsz^*Vse(k=IN+Qiw2Q5Cp%JEhQvb&<1VQmNU16)AL~2PI9QJyT>c&q_|w79fv&yYaS7~p`M~{7e!O*#?pUwFS+64S|4@=TxPbG9)}5ncH9O3p|!)*N|*LM+CB)J4y$__a{+1=4+3@+I|B<yL7KJS3jviLmmM4jmIDIVXkexeq;cvjwog9~T+^os+b?2oZe=7$+oBUUo7$Bn+BdSF<&C)@p6CG52e!1uE^_(bLvWsGQj!qiGavDbe-vMr9c~n`8-B422e%LQRKdpc%6VWZK0^-z+&a4#r>Jc+>%q^z<lj|Dm-!lPZ0H^3&^Bw7XsFuL9!0GBFl$LTM|#xhXV@vU3o<Nx|EQ8A+ZwYN2|>*mVQK-%Wjf%$3oTNDlYrGr-GB<rh14YMoc>rdu=54u>ctcxpjt~}XB;=$1fp2c8WRo|2kQu@1WcPS5VlyDxH|64^>tLja$S$Hp36uo+-_YJMS+d0h-c1;A!7!ZNO4>Pz}BKr`c}7>vXn%FW?SY{(L429AdCMk3BXkW1atTO$O4Ak{(Oo!E~dq=D=;jBWhe#;7{HDS4X;W}@Ht;0x)CaJSpxix5G#>D-#a4|FT6%Co5%8&8=@9}gns^o?$-$a04ymWaD#kqjGb5hOLY<s`IO*!`8tZXxR?7-TPpHedpzYpU`U}vDkGxq-xAxw{Yl0D>dNOolF_gSvhmq3Jz-av#~ASzY=DCPoas94*r`jY3E+SvmEi>EH8zZk`k?pu<aI`m^j{giL4!K7Jg!$^9rHs<u)@H>6xI<+VG#%DW?Sc6+kTj|U)@F(<Jm#hC@PV9usRO;p2}@2GTHW>mhFFt<Mw;;@=A}`n9K6&>n7HL*H(_`nO;@zJS+QlT7O1#)<&VL?%x=218xxt{TzV`h{$WTD!eO)?c<azoRiX-<_@6-hC<iu^pU}i%bui@wp4+P&}6WCu5paAzanEk^Icy&+=b^prkULTkr@!V+mDnd+rp-0Il5fPxy1}-F+qYeJ3%#J>%Kb%C{v&ri>g#hFRK2H)z*H`ulC@_kcOgwBK%~Sv}w>Ov1+1`{ne6Ao+Jy}?h(bUJ7^qov&>xtNO<Vcg(#?F;+q+DD1c|K0RQdMqU=86xHLH#`0PS}zj;8=@r3y00}&8d621u5qVBM3R-!t#G^iclffD^s`n9tNJQ3?lHGX8TAu+(=CoWLc0Mw!`42GAE7!psI*=jdlY{ka%R(BTTg!n9`@IGS_-%G_b*g?nGpZujZJyZ-A70^u1KM4fC>;W;9yTUNV12N;6_f)x&>dUZ?tno=Hs{j6;uqRoKA7aKhGp);zGp(}UU?}w_o<WDF8?c)_KQ7K~nmI+_0sa`Q%#i)zFbKT!E8``?i{Ut~#uF#e-(&zM2@BkWX0d`^C>UX84X+ko*T)sPum>+YYay{00<b|x8W094gC?5F0n?1{{F;@g_NwG-0PV3h)EE6#$e7$N?}@%Z3&0gwUolf%rV$LfPwh7O**?y(G%&4CwxhAbUydkZeR<^N-b5Y+q}}osT48o~uQeq2fak&)wshCM3$OkOj8~8Hw1AGca6u#r(UGBYLNNRy2y<oIH9dB~R|`oH+=iABXjceK{l-**e~AD9?bt=*L<S`@Z*4_{0#ruIV49hzFwK!FeRK!eR)7dxF+AiNx_vcSd%)j)WJxw}d^G<P-wY3Uu&2EQ*xTav_$cfh-l>@!sZ-oNf7O9?7iW&)Upi^_D$*(6kr3w6V^i2eN;nQwR@nxVTDGZUgdUb*oxo5Ru;`WW!Xtt#P_eA8Z}IZv9px@pL+05*sdv^VP;jdWW$EVbEPXtmQ26$CdeG0#AAK6`(@w``))E;y3bAP@(PvQr;w2^^DO>Zb)&7(4DjI=T-Htz)DchAnv1#vD){=#1ATV%hy!%eWdmlexYLjRMJs6gM5*%tO^n?v!%@$unn_T6>f(;yD=z#Hw_2n|1_k+bR5>|IM4NY-1;Yl7EA@N^?JW-P=FCnqs_x)yy_;$l#Ynpbc{P);nn9tl<i6QI0m2Y_9cbGe=<FZB;h!381MY2ZOS@CddbzKSDs<4-BnU}X4nf1Do${XJt1ja;}j9@gsZ+nn``PCB^TY+e<>YH?-5}+5+Jn9MelJq;0&7(Gw{cMA2Jis?W8(NY87;y@<^=Ff4cx&1uJ_WcRIUK=Qoptq@>qP`VsR;K|cO=pu5Ht$tVHg$OtUgo>x8Ka?JCbCX-TG+cSMDI?a^-GNlar%4`3{5T;B}FB9fJIarejx+0PBs$nSn9Zw%&(<)$bcqq4Yf>%~Ep>Ndib|!-%j-&i<=m6-bm#y`umW;&#P&=am{o97U3&8oLwC7X>!0n!H-h<@#&_K4dL&`6Ezn!M_Zk0}CewKv8EVa^!yuqG<5A6-;`EQeSm_!Y&NG#y4pwP;b_vF=<`<!;FnNGH~uwP0rm!i3Rxmz^%=gqt)D0uoSWQqZQ3U9x>2H1kYom+(ZnHQy?h6zBb+rbXEjI)>F?TeIAmGOin136bHm0L^3+v0U=oV#1O$Ee07-KLMlDd+i+kEpW8m`4Q8q;;C{${ZU=(k9$C>T=NRH4{Y68**z%=-hn8~3f==EFtMc#yNk^sRgr^gw1{2r*`oZM3-O8jFZB9aB(9IL;{F?S5sTsC5xRwKtx=l!6P5};C8(?nP3r7a8{~ye&ubs#3<o(eZ*qSQLs1(A=Kt>05N@X_Col3p6Ba$VKgJNSO76sfnid?^|-%Bnl<Xdt+-V@;P4Ph8TirznG;urxh9~lxI1SZrA-Jz1~?s(g|rR{&d#%=`wO@qlEJI%o>Mz3jkS*;OZ9cYFk)}lOD82YaqfUO>k7_$F#?-u|mCQb>80Qf=tGl$N-n7dA-3ttlqUhL{SQsrDp^i4^~-lTUJ8E2^7s@CFZuQf4Y#5SdJP%BVF5aHYc1x18wX>Mu=(f6NNMsSf5i5gK06?-d+yep4Fy{^)K8V=MwSu6lf=rb0OzX@Yuqi<~9XK+cLe1iyCgl!AtpNREs(isfX>+;ZCIg`YMx2f0tqAd+U4h-iF(3#!2iWb5}NWES=tC#o;3y7@`;9FVRM@<Od`6bu@b^QRMdJtv$V<W$>Y9tsKaw2`ZoTZ|MKhp2;fFU1>$3*|VGzWwX7x2OIp>JOmOQuU=u2b>&&;>3LQt=c(j77C-t1{2xCRr|Pqy<qiu2?#Bo2|NXl?H)Vs$c^}xvOi!^WADv;lxlCFFG8aIy_)`cK*`=;g%;%lnT?wB?2sTD+N>ZUMSqLJnMjTWjBRk8w?rRG4Bo|^y8-yjTyw>PME>O{ehSQrNLb==WIMRRDw2wFQ^HB-A;pE71MifxpY$4839%*$d;e<2N*7FHmvCD-G7Y4g=Ca91+0F+vMp>AO`tgL_^EpLe|0LYO7hk0CT&`|Njoel$|=k3(8Ll7H}l#)9~1Hso-DrMe?T`N(ytw>cmVqlfnE`|_I4SVnPFGpFeRY$$6P*Wsstr*7{j?tyhtlD_RKE@KmIG~#!}F+RHL5k{sb-}Z896%Ydb&BQVEf<C~&fHxKK={qyjg3s#!x>O-h0#0Z2k#s$$X*2OLa&9-7l`?Tk}GqJ2TM%dR|vS|y8?8VIyG$ANc>i=yx#v>@g-9F0JfogX(WfD%cO1Qk$VPz1bw1eEw3@U+oJ`Oz)wTA)R0O+NA?yF1lxO@8%HhyK|>lHSLBRXh~q1G{7C<$^S^4U?a)z^6f#k&f>j&_!+dnzWAGTN3aJV&*@<T0bchGH|x0-K;sMX(R~MrZo=Vr9$76xYgLxRq+QJJql6WA}dCWy-wau6HNdls?VH|)223hjHOt2r$3=c%yb#6RjLJ{d^aKqcfHbo`eS7FQZ?cBn3Owzs|+noYz-icb*8zVVW(thC=Xm53*(g?1f+k{D!=jvs(yPx9h4wEe(l3PkwNi1nQWz83Sv)cv$n&a0F2PbhfgRv!u4ct1Xz%03idF9@5KxQrK6|x|2rVwH?8n<lpC1((~d`aAl*aK(z?9p7r{4;It6oINoC8I>3)T>otSo3lMW&Iq=9HKLYcHX)>3*!#rIeM?GTy-0nFm~iH0a~CdtlLJIAwNo+Y|Dd^k<e_=6IE`3Na^9Ymi-duDi_yJuZd#Py_kTj^~tWSTeJXO+iK$&N2cx-+UhqvFyDDnGcc9u;Fg1g3rj;&@A;_#>OppB1Y0GolM!zL>6t@nO;*(x}|Mi7R+>2$5mIbd<28=|cZ8Q>jr_tOsDNdRj=Ep`c{5`!pWAl!I=g{8S<Qi0hn|V&Dr_9F$3Y+tALFc_VbG`m+JtkifP<LS}_sGiB)gl>Xn>GV?DQ*)kg;3BF*@>m5S7-v{}94Fliou><F*989mM0K1cjI(&e~gXlAhJ{8jw;{)qU5(7x2Z890ulITygyRAY1uI-PyN^|5$8N(IY<`|azsW9D0*EuQz);y05Qi26R6g~a#<gTE)SWbTk)o3;40TLs?O<9Q`9G8~h(8}%^qg_d+sCh!TD0(SJLB;c7MUs?ylZfE&h|l6@cz9o)7g(FTkA!?&(PE$Q;5O`mcN*o&_rRM(H@2X-Kn}Q!m)h9VcHK6Ry2|-uowm~3Fy0qi{2dL|dk-&71=h;AGBRxgVqB)&_sY#r0Gph99o97+dnQbC2B-9Kj84i3218t-ccDMo8smA=l)B^AzehV!-oq-}3oN{ds^p13n?UqLWblx3xTe`bIuz(J=ZLmFV;VkP3FnCbS+&-OX>-A`XpaFfw)@NfyX}5Wt8E54n*(Kqti(uT=f@#R3KVe)1`628InA0fKO+sGMfDa&or;gT<UXu~U0ri1v$>=XnjD_R>mpGmPou)b)R|5+V+Ulz0B!`WNNFGA34|Wh!pU7IZ!qkRy0XIJ?pdmK<u>JA*q|4P5(Sb9e(@`sm1mSu_qnM>#l1p!^8ehg!!Z@v0)yqAhgVXVdkxyFdy6}lQRJU0Qi=-4D^5Y()loS<DUdj!E%E6WsHa^i&8Rb;QN{L(D!$BYhT#1_x$1m_DGW3Yf3CmsEE*a3s;%&UyuWKv$ew|Mcna8JYsuZ`{R&ebrePC;S?A-~9Os&rjb=ZcXaomaDnM>**%%3MUpJM{gdW;QsRL$w#yBPO3uWQ4Y4GEi`nFAn4l;K}4;(l7AVjueMH6<T@gDY>XIXhEXJ=o)LcE|+7P>}U80N{3^9?z2%t<u|*QhB*2X`<{-LcZugLUdByPO}KN{t}lB1rRun2q&9a<NIf&qH!+E1<a&8MUJ4`EfYO7Oi?=kOZxU)5IZ3NHwqi=}7{pF={(j5;9v^4qcL&iAF7dOoC0_N^&((3<EM(r1+_KIg2Np74WdJvt8XzPyVjIm|J=nAwCT2WSHQqosSG4DxJpEXuF&dRMTt*(vR(;1>f><**X-&&yjs<-qe~LzPL=+{A0frIy(r&s2&d#nyr{HbsEZxjtOyq0OBo%GA$pxkDwvj%!Us%gHMv|_WCP7aqOVFOBLSYu8!_Fw$i_X<yc8X5lslM`Z_7`JSlEuAwnJ0x1>eXyyjY>7}K90SOmy}Qls@eHlUi3Vhxy<Ozc==w4_Ns`RZ=t1mPlsA`$||kjj~kSjHd(+S5aGB6JE~FTOZePEz?(a26KamP{I(IDK#CrJRTRW_c11n+wDLak21VJ>0o@9-Ny7VF}k7^nwnZra41c_~PTSCIZ9l8u&F}=Jlul50D>7d7e+Nxh=q<eNb|9^v3PaAXQYHgKj$r$Abg<r-Z0TYW<K5^D(301I)>YmbIzD_CNQotoN?WB`TM`ChW(L!|NQfO&z<W%W1juft`Jc4;z_$G%sJhU>BOqWFGpdM=T{&7`e}w#Ol*9dgX3X(*{K=zVJe_&}}?Rpt&J1O$C9`2@5K(fZ?>+bO0@RX|r1buqo1h0z-SFBB;>fkCDIX{ihnbQjM-L4CmFd+o-WadKULb!Fg@Ne8+;2%6T=zG7^+O=OOw&G+#yd+YpBz^@k$lChumBlA^5^VMzsC!QBD+K5PwZN8?#7?Eu#fWJKw0&eCkS{$yLJ$-MR+yHn5uIyt1Go{0(Aj9e-?-lYlVvj92vNFDKhQkGUK7A<ZpmH^4+w4IgF*vk@H2u$U}nNo^kcM8+W1}u{v2p}~EWlX5o)hJn@>XH`~I)xzCP@U34z1^jjDHJxt;}_RWYt?LIV15q8reeoRqXsx-+{DtN1p(CEwK11hlWWi)1Dn8%<g--g;Y4NNM4%mySEv9OA>0Z~D!$7c`5|NbLM_GApuG$IB-J_I?^qSU#Ki5+;K*@~yD02^f@oONVfslDwlke$Q;j@kBFLE7DWs;<pjfiyB*mN=Qav389<0hHV7z1yFsoG}FW66rI41&4@2d27^4a0ExGCdGZ3uTAM@0s@AJOri3d5Ey*~&wkZ_VE%c)Gl+&>7;Onv}MJ)`~~GZA8bEz!w9A#gjyNM@d!38~x8v=t9$|{&@N+IqHb^nbI}Tug7(yWSc4d*YhZhz}F3thhlErG&QE$aHq<n*o{wNZK>Tk(Fo*r$b1)$@7Jil?Zl2B-<|RY?-{M;9hFRZ6g>gOvGJheux5ZTG>_F3Y>MJ|5BLh7R^l~FymOhr4xxg`$xyQ<>=6|$hnaL(0sf4ljWQN-<Oqx^jAVb!oW^<GWfF^`$47$5x?%A+;>6$4TwP_hgm_Q-;>|mMZeX+EV~8ta?gH&$vrwA|k(;I#ltn`LYMON~)_2NcI9`r}Z8;nF0}%2KP2#P$g$sBomNG<7AgrQ&mEKzybxapVg)3qr$1$VB4xN2A6tSZ+c;mH#_K8l_rWS4W0(i?ul_F|giyBuV!Yd#Ip7BZ%gDSu{ug=;G=EMF!dkHk7Fr%UwJp%Q0H$3D-v4=xhw%^a((iw)++8L+Pk5WZ184+q`-_0|2E1hoR1ynT>^a(p_x<$ks1ZDH<{-->s11USx3V^mh_d<MO^FiQLoY>!In1g<ML|(Kr<hgNI5kXhfvT4nNQrr$1S$5!z+W6vn*Gbqj)!1&~H#QLx`3=^q98x;!UFxg93$#AMay%lI6_b;aDXAV*g7f<ilE|4t$=&Ap1VUy2m$-Y3E(eGb954)Nh;tjEOWm(b8AoX|Kgoq?Vy&TBG7SEA;25?B`@OspBq@ejxu5ip4$G+ri=f%%rcThU7l+a*Gsdu|2I5dSKF8FHuu%MFmR^VRXX#=4D~VplU>oETBGBPOJfnRNl#f#)<r83>h22n7&RH0Nir~1EtqiyZGQXh7piJTyk`eRdetvYLluFC&AG&Q#QfD(~6%(C7QZO9}I$FVR@DTgN%mXv89+l%lU)F%AR!9K}&B3TJ7D>Y1X6vMp+gFf^t7>M=m6tqAqafKOS$~Tw$c266r+)%|7`xUIoJB;!8EWLf?UtVnO5K>w!4699C)y&@om;E`F05^d;uh}>6fHBR4N?_FUn*}K%*j}I46@5i{RNbT6bMb56dM}WCF`lR=gt?&^S;J4^wW!Rt^Mv8fu(-JDlD;%#jRY?0j;{RN4S_Iox7wb$Z#$SFiy!&d9bdFTgJ6_pvgg-84pc1!H&~D2;e}Xr>EcnV~XfDU^D&Po;<?6F^y})+-s0r7^fd)Hb7k34ug;Cw2_uRa3h++b7SG${58^w1@jF)9RStB0m!Jz;k<DT^z))z41WEXnj(<7L2>2eN#B$p(x*&3Z=X&_jGOepEuw#oAqCqylDy^R$uuIdAP2}n#QrBFj=z~T<NNEU&6LLiQ!V-_ui7xkwq4t@`M=j)Za4plu#N7AQ>ulONd-a}&UXqzr+PXCk6j4bm-`fml-V;U?C#h~2u2EUTzx-@v5R-m=<zR_OV4-&D1*yh2tc0#w8>^qk_tk|Eh9ZILd5ek8?BI2p`nc_TyI<dqfl?0p<|FY99yBc(zZ;ROm7Fhh$_Oxr~R+sAAWsiZ5@1;S1kS)!zrA5+F*Sii{C)K#=QN^E{GF1e4-2@zON^mZnRK7&JejIzK<KcvSVUXBqVY#_wF+^t_V{C!i|lRXFa|zX1VdeCHJsI;{Kkf*iBKpY<DIhDue{ruR*C!C}g-bg2K@)Spc~;K|j|4Vrp_`-`X2z9r-uX<#*>of&_`EATQAdL_&M6B`iHr3xXJsQcO&JjB<4Kl;S~&zk`pK<H<(NA0gMLUQ4y?m;20l#<5dVu}?+WU9RIcCVd}#sol6fC#utD&9!+YgHpIgZ6&76)Mmj~38Z$=V_&LprCqzoew~OVbuz|g8v&I1>ArKb%?r9PcZXS$Gs-R~(s<O$Rw?tp8_^(bV)4cKXJ@eT-2exOIqSc51z^i1?Os0USY$7+;1hUq#%L>-mfQ18NgxIx394igV&S@J^(&!SCyCCdaN3}OIEhtVn-q=9IFro!%&4Tgd&W<R!9U~#sB1h((Z%N#Z7R;jEaz*Qxo|gcP1Ul0p<S2Hrv4BPmY+I+JT6_326{pm`g%^RP>P#X<KfReQf<x9P|{kdQUdBSGZi4Lmd9Px0%G3CN*A%TNndhO`-!iWLS&X$v-jm=&K}S5#1X*-Wk%8sl<t=R5=5$VNNrNxaqH9<1c2J&mHCiuhzBY3EqKy?h3rTGdr$uhpJVHCHM{gT-iXVaQ+da|>W%F10$!Zj1_6s#Dg^gn#Hckeazy|tXz;N&uMI`>A?KFBydw}F=rWGPu)w0Hc7O3j6xe%d4M~Ya2VBUJJ>dw$uP`!0)62|BO6qQak7RLNdy3@&F)$URbbgCKsOk+mHs<5;(QUk$mOFtV-EY2?P;w}^Y71{<g;949;~@cj<4?QbgNx^ZH*L__3;5UG&fj1%YRM0v!{d|E`-nD)9^onPezVcR^Bo^wjTpt6=jz+|jE9WJxK*J&yitmi8QPE1d0Gii7n{<fx^}93HkgyOpYC`n&+mWJ(Fe(M5(O)vLI>T=&3<I#NV#E#f=?VhQ=@&U2y}|MN5sBc?>3EfuethdCw%ceNNLLDpA7$Ai&9^W;r`k%x;=y?=|ed6PbX$W)87x^H;k@;NY8<oLPSu|bx18jGBC|-ymPHVbA5nHgFkHah4?rNm&w$4p+?UcO6I(S2X9&p-D(micz09*_I&TRBl!j2(E^m{RT2rq!{)LCwzqHX;Y=GA6W4U>e5M4A4U_~3PAz>J830ghU@7*!8$HIweh4@MVU)-nH61`*f1y1a9R7Aj^Ip^^!0o(SOhmHo(00030*up+BkbC3tSdkTr^I%VBkK?|%3o8u?OLPw(P+e+G<?$fAhYUf>%5$+5g^BB^{=1(JA=9K=THZ|2pyd{4l#(CcHPtMr;o!La3W%!>~Fll5Sb0L=eoIQKdoar<L;)Y6CsvCOW39iNH(LHF0do4iue_b8;5yv0&1Pl!;v~bvUvgY${eM9E&x7Mk5_m7fQz7CmFh;;R#C6Jj+?x*BIGSBwM9(!Qa<WGl{XkJj2U@0dbF+Wj7yrIfCAeBct82psI?2z*or$*_3SOm85V!}!))OC@m>a7Sr~&wrX)BJZ2J;|H=pgNX>jm7d_1Dl0un1)>MLi%(QI^Ml={9E*oJpW9Wi86`M$H^^j@PM$a5vj=V4B&x9dOI=UW$jv(rAoKmd72_P$+I`JmVQ)Xn_U(}Dm0ocLLMWaRkvbg->qlAuxOVfP_AnGO3UEa1O6Fv=jzoM2W~aNaUnAPCNi;_j$0&}xB`nsC>YxgeCCtw-}@vI$hB*c`9MG%H`*XwK*ofUIa6HU85#32&r3Vu;#7da!PZyE7_tV11o);uI)<H!L;6+-2hzFdUXsy75Lff(a(8gI7B=&`5YySmN8$Mi>fV<R(b-8Jrzm2=7gH4871r)2_mtKtHn8P85&y9wXbC2UX3=JJZKivNbtbxk-3u#$;rQaZ{>V##k7)w3|>k{i9CCKT0qLz@sqI-~8io_;$t00dPaG-%ye9Z@yu;n+E>hMzt=W7x2I(h%sVSO3fH3p*<6>+r)AX7rB-;ntc#u08)W4O)eNc5tN(4S_k2TmGUep<|rT>&>o<HFkdJ12SJ1MLmTac*Z*@jr{LUS7wJ%QgNn7Pet3D_LRQ#zZ?Bwo>k*JqHTn3YCW70~65F9?FU*5b8~G#k4t4)e9f2{?Rw}MM^^?Oqny5;UUSp`Qk$bKHH-+exd;f^XjUlWk0ahRd{MNV=Ykvbd`=qT$=VL8n8$kEKdjlXEq_~wGqTa{)+c3wYLEb6;z^g<=CqI2a;uAfbmBr->&L|M`mbn6a-a7`53hcA(Pt+ZwT0wzhvo;Eo<l<MXXBSI7j=jwPA=b=g<?bLMd4`6lcR(Mb2cKj0Z42abA}TP7Ji*`Xq86W9h_w&JG-|gI1y~kAV#(bNE3FV2?4QbXASn1$)N70b&Y!;WULpOjEc<H*QcAM9iInIaj+Dk-K#WGPF0H{tw7e#MRl)cOMhXn>Sl!NSdVk4_J4vH*5KDfSFLMxtZbwrqHTe&Ets>!f8s?u$DVG-VyG<Zm>ViAQ?hq3xyGX&bRJnIE7%8^qmq?P0!C!#x<2(`#-7IO9(R-(zD#;HDh@zQItpxJQO<&L<uwvJ;Z`sTR;(Zd>Tr``X(m1Wjti{~c7|@ti4lj<^*vvJ4<cFSie*KURrzsm?6eokPc(pI4ceQJeQ2yu-Y0$$n5}36Pk4P+mz|F#qiVd6OaSW-#{YutIcCTTz;cSjm$rYago8>~{ee_Jt>L&p9WB|=queQ4wNnrO4@B`WZKoB@X<9)<{cpWFWl|>H9(+j9X${(b7h`HxATL!aLncA5;>7}0d<A}UQwA@|CpKEIX3snmF(uA35_9>1t9b`iC9BEJGaAo$X+14|M-&l3IaX=nVy0<P};bui|Skx!D9fejCb2_Sg7)+x_+GEi-R=;gkF~2E7Eivw4PY-Zjk%F6@`sz^G7l<W+#{lO~9NjFHOQFL(lsxrzzh<UZmm)#B)E5v_hQ=4f5o-(p@k~%Mchv`1EhwYE?QT*lqs&&$Ja_h4FP0rWEd9UzAVV=I{as3L!^`9+GZO96$lU}8&Xg{EqQ8w-q};VHHho332v&wlqX!T)9cam3`H--J4SFgf)Qlicf+d^D?687&{TfC`4jh9-PGumcVi}(Gov~nSf&HOh+#{rhu<;f^H|vtI8plJcJ_I854K9OXwj9koTqd#;CGW!+S{cHa*PFTHMun+H$4P>TYKP9i@qj(4qpGt1CI@|nMc(|DP&x9bw2%%7$DX``^z4T5sH=!xEgV@P$#+U?TmDZttjybdYbhes9~W(-Y@URx0Ch&(71xeZ=46K%^m=OymR`%txBqd%jsglE@#yyIinViZ<^{)QM{z;16)q^DC(`ByZ_==3PT^aph%}Z@)*1%eX*`h9%*yZ3`j_)DkD=gOj1b*Ow-tzF_<h7+BT{Q+oyctYp{)(Hg0rJI&e;^W8#BK7(cJBoK&n6!=RMcQ<vX*40g6w)ue#NV;WN_-O1MIt1cMp8rz=qaxcQR^R4(KVHsJ(*&{GaWZJ73m+W(o|H%40j^pz=~RX1Gy_g>V-U;1uxxAt#l+^89lhp~YRm*{b5nEGbQK(3BA!3@=FfkmU76+`ss5s-)eg1i7$&hEm4r_M3v9}$ohW*IqBf?Z<7r`IZP#rGl7lNlMiK^hHS6tmw^OvQ5*Kt`@KWcVDK@`nX?@U14J96l(ki5T~S2tBy;2~;uD-Fe7f3*7tFgd9P@6*)qs1$W>_DuXumhvUi+i9yOVJMPB6djI(Xn_NBtd|d!Ms8h;<{|X^pu#yLt7Z2kCh3m+guuy_cA=OgcRem<uqS<nXKbjYX(>Xj;FATOKvR(*1WwS(>)WTBu8k?pwIoKj-rW4&IM!enIU>W4F5{m(Zx8L?vS(W_FH2lNHL<jOwnI}QH2C43QbKdlSMC<|x%v45Zs5$6Cu|hHm{Tf2cY!n%}bw37GZJYH7Z=ZnsxN1ZKfNV`n;11t19yIpO^j3gHs9_1mW*v>?2?uu+v$f(8cqT(otjiZY((2Ffp#V0;ys+$*<H5KE9dKy~+lo6DM&sTz8;kJooif(7+I~DC0X8<~9K<E;<Qyv>xbUO(;GUVy8w-2a`AU;r9hU|E<{QVN=W#5Zye`LzZ*CLvu<yHyWBHMO+6k0$EPtQ2<qP~-%}qeySZ-6fWuP}3HHF_qlEAlmJiXV<8RzLA7{$*s6P&VBv}%puL<FY51RI6GUwYuYN{72U3zNC?^dE#3Zawo+KoBp3|7I<I4okHZ*4(UCAKt*P9x6&`D+I!=pnFa?>Iuo5^xSE2@{m)W!^}tNG9@>p&a>3c(kO7NGr}0>3RuVZZo?jePBpg*07o43Hr!eGTjHfSkDHTX4}#^auePrXsz2aTBk-I`oWOy>Gsxs#Kb4_<YhnA&*914EC-&D1)mN54N}%qJw0&A6+WSD)&Q@?|SI6N()+vknsrKu&#t!JVk!L|5#3=Ko!ry^`;;1o;$C>onW|3tCHPqt#mUFcqssoi}AbK*DePbvCb*@*I*pNd*wHPGX73oO97!#fcqw4+s^brhBEOFc)ut)8UszWfg@;yFb`r+|Oug9YQQpytRd4*z(6&0tEER|0u+Wh(Kz+Gj;mJ&}8hvqe0ROP{y4jO)oQrZK5E!g_c<nn4!v6xD?*gRRj&_{*oU`PHya>|UjIx2WEsMHe@WI6EfT^Ql>y8&th_X0?fw-4@CeMk5~DRArxz~e%ba;x~<TnGSBY6_=C`zJe(y`_#}ksO;CuO)jD8749nIZH8kp9G6#@DjZ)uM-q%`g0!odCsrWXMKBt+m-Pxx_Zm<N3S#U;;{@4U=-yQ5uS$~!;A5TuzJ1=od5`qa|C&^|5+FtPf17FAB!6~!Q%${y%Hf{WecFCAGyxK^FhhUXQqE6zrqhy{m9JJae=pnmKIGZBE8cNNrnhjvaoo*yfI<+Fj;$O*JdZY14icibpu(fP<bpKt>xYS=#0>NpCpmy3mO=9yY9h^X;uWa+YyYb%rH{2*hOk~JbsZSdRhYL-slV`+(PaNi$EgB+o0O|RQi3U#Gd|_HUJpTCFmOTcl`}mu`hISucnh3Tw_IIsmBU73H);zaxAoQ04L@)OwKU1Qzdlm$uxp-IYv%Ya;hvX=H!Hz16NEmF)&TCbL1k%q}Tu~ud{M|q|-#4x`fd*QS&a0)R*V-A!^6eYIeT%+Ugero~&gp;nrDOBTqiM@3XR5@6VOkw%X?sxap#R&8KQMj~rr(fG<Plc2Tp7sg`L#v{RljR#9m98zp&jOeX>!X{MN72dID~KeEoSiD=3H7WWJPHJ3Z%)$?e8nP=(ff`>SN6zNCM9zer(N%+b4rBAr;C05wnP?q+YSW)A?Mrs~C+ao{%{3hHvr}EukFtovyhoviLcAXCdJ@^r*OTbxQL>|Es7KKjDaQE<QB5V&C;f=i*;ny3rZ5$|ystd#XJfZxGq2gWN4g{v<XU?pO=M)Z$Fkn6MbbxIuSqWH|7M0A59`@hSSK+P&dhW=tq@ZWv^7hNfEJEz+!z9Yoz0F7@8Wnt^#T^AIgpD5<ZFlEy5?W3eMir&{kL2U7I0Y??Jp78nSCdq<jO(xiFH+e+GQcoErD<eg0>9-rXn30jogd`esAWOqPBUnaj$jlhLD|-Cm*eUMpvpQLLgPqw&(^@ebYhCT?nIGd<mC#DGmSjT#rV&3VjvKyuqMqi7B(N|clf&c?ua+DxSC&zS<0_*8IGZ|waLhF6G<6V*|=}2hkTSbwsloU6D$>r`x?}%(5f*j;yyL$37YsYTT&6@QzkxkMIRJY7SWTKtKO_(Qvu5&NhN=<3AD?{dt&KvTE$3j&;q=Wnx{Z%whsNqlc-)Pd0#)mEI~p~{9ZaKs2~ybW8HQylJ(;t{^=>A@&RTSG33&5y0|>Y_97nW^w($_^&FM88En+)>(@k_>@WC9Gz7syXEn#8SOg%0^n66*p50Lz#V&x5p`r??wP2jMRO)^dEtpgX3oi1$r1nZ*#lEsDFosvkhImc9ARO7gaO;YdF~2R&el0CptLMD@LNL5l`8j9dT@LLTq~CDUQPctrL2@U>kUoZ*u{G=KH#iL*u-sN*-Aw&g@KV)VjouZ@Idmp7o|>3VdQH1?2!gJcQ)HSW-}8tOQG{~FA;}b*g|sZw5($CR65^{}HR_(Ki`#4?iQw`o=QSj9U`UB_azf7OSA9e*J1A;3siA(OD7qv?k$fqNSWZzCO4lC=N2H9z$jknz(b5}!qZCyXAcKY81A)%ps$EbD$zW?)=<*Xu{%T$r-u6JFc6uBhU2We->D(z~=1~`=kaE%V7@=rvJq(&znqq#Oq`F$@Uya2_;D{R_eiezdfw#}VJddYQ;TS;>)&xX`22@upafIo9CYO;WXTyugF}OpKH=?*62o4>ep-H!6C05EDZCZcoMu{edFW?#<ROpquieUAG$EosA6e=;AAt3djpHWA()|!m%q*$5Cj+E+j*?2j1#~h1GF}ZQP0%u3dAPhJ-{@!vcTwTo9FcF%V-PHq@rPGjxDqv?~lwfF-@qk<@<&5&t^iwn-=SV_u#7~(93%TQMt*&R1lbV=x7)Yi@jDMQ#s9FVl)58yC`1<I(bQ@JNI$+Q(zw$rtunPkh0ZLQkvt14^2H(;pWbaN6KN#n$hu>A&&6Q&!v%uYJ2n;#z=7<z9wmEcNqDvv?f6Hw+(D32CiSoKoS0G=hrP;@2s@~YYwOGv{lq!3Y)?*jwH6{acOxVOx&$zq{t4hFH{llqr0k)f_-RxZ_l!e((x?d->?j)N@wRyTBHf;=Lw!GUj;S`bC^osn~s8ru`ecYlcepZ39D52WqB=iv3y%m~U)4S5yu8j)mMVJ|;d{9C6qZRwtOc7(SQpaG~=Iq_63;Ik!;il$Q0sR`1^J)OKuM5iqH^cI2Rf?53#56GKNg7r8aeG0_8@yq|6QPE`sQO83J_=!!N})eTU|ROpJh0h@1CwcjwOL5;Rqi3@dex-@M<ip`oz;xT1#XyL;YY3Fb7tP^G;!Yma1?C9b@!cwXF^bP@RnJ!Dw)FV50RGGGHue*rqNpd-z`*W^8f#}5wl74p87P-!QUE8j4qzRukjuqC7zRE-XkV-3`RlkKRbJm+bo^RGOxxO2?H#k9O8mRlo^x^i!w2ch62<RwGmBOsVl2^MP--Za|e9#eV32_m#WXNNJJ?mpp7RGHc{Llr2j977L^byjc`Bh>SwfSWStLk#rjm7OXvTC=p6H4-|M79`t{fJ;Ws-<%TeN9{pi^mi$4v&W<0iK60nXDRG>SpD7MX(iL%y(hIECPA#U?=QUktn>ID&?N&N>+zzK*QHnUB>6kvS9&eRIWRXW{6dCj#M15**kR%<Y+Lz7?&;@#%9p=nLh>{S99p7~&UuT!*bv}Z$ZGHwV07#<oxKL<Di_SzJ_&T`mz`~eKLAY5$mcbGxa3R5Xx-J_KvS|y8YB;<b2YZ)7QMH9f5J<K2U&z)&%yqg=>H7b?+FeF)#02|6K?em<y_%nnAf0X1>mB;W5V~G?bBu;zWh~ik8RFkBd$CZSCEKi4QR@5%Evhbj-nV~!@O1Peipm)x_otA56#wagtPf>*D#VoQnUW1AJCYfJlVU0|U8>t2N`!<nX`=nSEh^tcbRC)&<P|YH1(nfHfXiWx2G~1r^AN3hTBzFd`ea9sm#45}e7DKHd9mpD>*wz06Fl}#U2a96>@eGLwFadHlGjR5x9D?jwKEPj-&uRKS+YwGsg7uH+5)QjX>G*fO`EoRiA72X40Qj5!{uUFG1iLpw@Js^!z;&grnk!K(%M0;*z7;V^WcoKMQ~>5Gaw6QuYMinsR~G04eL4&*w}h_#9Mu}SDbM*AELm>Sqs<ZME}w?c@M`!`kO^n5#umB*Kw`2WutH$f`<4gEE!WoVfMxV>F@GEvvp<XA(aq{Ac_w}4yQiYFkb9;-CmixkVQ~|Wto^H|LKqhBs(JTuY(rBorZ-yS!E%=E4|mb(q4|Q(OzeyBMWrQaeYLML+==5mIvBfr=bJw76H=pFx-b?FDKd^n3{rv#3sf(qXZPL5k`?;t;o9nOOjQT$12}6+CuIsYjDJ+)44?^n)OFDBv<9D;G1z6H<rgUZ3opuFIz?p}4UJIplk$l9+)KzaePM$%`?||SwrdJKV1^2{Na>s>X0gGw1CeOCA{zjoEnaN0Bf^EE7QMX~=V3;gkxNkL33&c_Y`Wsk*dXKaL~D@W4vw$lo5qobsKTqzt6ubw+*4$RO(Jl6h9{ucxx4a&aCsV;DW`p`*B?c*42r@E>+N6B!4*wXy|Az|*=Zas%-di6{RSPojYiTfd|b=V0%phxHKZO*;N?-zHR6<*fg@A7UX#gC-swLaf}JcNZUl#m{u8wd(;oo3_SDkPw;?!59|M`>nxF>?u+jxYZiw70c0C^uyZnSN@M+!l==q{LLNDo7osqX{$QKY@b)%VCL{y!gL8(sF2UiaL7wbK~;ln684;-icZlKOkFuU39rjkqzW6h*^c6N3zG}#T1-h95w^(-W8I46Jtdy%zHt*y&^lMKjXOi;q?|H`NCCXmjnK}V3K1V|POuD*mA!Q~hx84chmG*>oLD1?+eU-092#b5l>Tja;=Xr4z-A;T&8?jl)GyXtxPJ=_FM&{(LJ)<Syd3#4MP?k*DpQs98XY@YwM5vnSOYqRLNFy@#w+4;jMcb-dE80!<{rWPF*J+?MeBBgD+im3|tGWsDTK#!y0zpBXd_mo?KvI$w1uVx0|?Uo3P5NX?#FZCpBHTvHDFj=mBup|d`dLEmf0HqU9b{@;+Mh{)X`+}A-8$$AfZ%Bn`lL9UWg?SWr5^5C>T)R-@s-kS?R?wK(WXQq~u2}VeGdJtiRVq3ne6m-!-C)t6oR&CT&sUt9BTJzOea8{CDh(tExh?4n)hZyzI>4Mlqs354)z}XUNXfQe&deJ~Nmt~G>&~hliQL&Cn|1^cl%NM*HKbftz~foeB&(d2@0B#zAZ0eb>IE|QJ+8q1B-~AWLgl$G8mWz+{mb-5VtZl6+)YQ3o5ZdFFXLkn@1(@#0d9Ug9>wkAMsAxh+?UAembh=XOr(F^-fRy;n&We}L>QC54>7ycY1M_oWmah9dTI<(7qdvE2^9%cR<3<<N?m%+%d3PSXIt;2upiZ$?F_NVI`BDb3afR6Sk>*uz^_|%3_-RLO=v+dC|<m992KcrV`aeBF00R6ZqmO-r+@6gXp+#AI;pt|Q_muhT{y^gu)^7pidB~9v$pz1Fc-sY)VK%eo>fp<;tGa<2o*cyb+Ja&e-}C}>y@$H$1OU2j;T=$l=>o+i9uhoff>gR!`zfOiNlq8#yCU!1EAwLdm1FdR-uw@2U@kf>A}SdgNXq>hsmq1)?3n5G356cr2qD<Z6Nd2Vv~ly2*j&Co0xcSY_5ZK_MnB1qQ+ZQac!n5baO4%@)<Nx!E&=nR<tChWCTHf0_{6S@YyCPO9R|iO#^7_B+7*I&n{&RU6>an^SP|#8R8$BMDh~uFV3UW<1}F1+f31!!iN`Vph>*?Azj59L=#hQ3R_MiRhO05p<K7Beo^)lc01K3O515>dug;9W}pcY)yrxX1nW*JO>}DI4K$&AWQ?OfRQ=0Fx?c%wc1stmzK|AnhA0m<9!6ttn<8Wr&F85W6k+pto)NW^=4>T8<<s?SR`_5b0Wr@rrWal5Bylnygwl!qBc_rjbhinwnR{eAf8SzBmC0Z^?eKRuJ_h@g0l#`*2PH4Vc&!b96ZyqPRUNt)Dd0;D6Bn%D)~R`ww4>AZ?h0W*%r)@D)aP&|WFX4#v}^+gxpLW*G7Ww!LVNqhZRAmo;T45^9NLc*7nIqzoVi|JmqA~R_f=PATExo7@@{|Mp%UPC=#)oD=iX7^2lw$%;ygp}Wg_P-a1D@-xf-C<<6}0GhjWspN&BDd5EdhCNseU+8X#aoh6D@qxM9L>L_M~%x)Y1-?ZR5{iSkFlf^l>J3%GzX$^dh%g|k2jUcv*GW2fXQ3zrp7Z98{=@VX?1vS)^9_Bl|Mr%<z3UIA?`nyDlEOmMU7jxfp`{T{g0uB)4<gDkoBqjMwQ&Z?TpBu+G+=&adrz(C%kq_Rz-c|eFMeg3$ruAJG&mz>%y_?o(T;Oeu|4QDfwX@soA;}W+>dF3{S<|wdHrH&aPlHe#*Nehn4n3uNu{S$bffRg8@=s4hl&J1ka><3%;OZrWij1p9*niOX(4If%+wh|3-p}$lRA8nYDZWq`o!>^PvF~sF+mX?6+%4NL_L3-!DzI{EhwWON$pjEuonkYe;CdpR?(H#xyBK@yKWrZ_eK`_T7!v0iV{s+GnK2aHN%7lMUM_0Oi3<1n2C$Td)%aBJ}p{B`TW@7<q-{mf56FLZOZ@2f35HU!$mn0Zz3vKwGK?I5~|A<tAu8y76<#!(8l9+xeSG}-@CPagR%n(yyC#OaUfFnxq3vlYB2cwp`tHR;CgKO{AIDwm-WIv1e=2J>-#906Nk$qR_uWmD23~*?@g2>5qZM{eMj&#7|>j3~HJC)+%se}O3<Y+b$&<80}&b*5JWudpj2KA|X*W?##b7<N>;}(18W*@b-E_T!2t3;k3enhpzYbUaKW=iI0@33Uh(m{i*Ljo5@;t+e7l+Ih86Kc=FEI|a)6&#h!bM|;$tQbdCr_|ZrV$+vs63B%V&WuQ*Ouwr(*|~1U*E<Wczox?0;Fqq~OSY6v;1J<P+f!Hu8YuR5s><cLV;NmRh~qx>SFV@-H1&(C((G;TP_BQ^;$6dd!9-TjCqS`S`Xe_a$KmQLl7jLJcbwm-nIKyTIBUOzUv5SPEkF%F-^ugUQi61R26ss!dUmqgz1j?Wc<z=Sdob1KP;jIj;S@}N9YRIu52k-oyt?&I26!GB=@CUt<%EBYFDz@ZKv@QkP0^O*n{!VzF!5984NC$5y4fwPwLiu&$P)PMC0mqZY#BrXq2q_J_f$YD{`Fn~0c~xFZc8rl93C(<<!Zj1kEk=GCnFwjcX!K;As{BUUAtgN=tgsRT##Ape=sdM+R4(c{45x80H#JmJQ@MZC9-_D723C;YnQO2xb_Hi+5|HS@k$z8JT3SrCr5{arW8#`D8YI>6}_XLLnJAN>@kGW3yPHm$Tgy_ElS5>(E5%E#>FaD+Plov@9b>~!bo<um)(FDh4VbLZm6|4_>X(&FZtAoY@xnIY`;FEhe8*hUeN*Sino=UsA!Ra|H2h^e*ev_h3`VeuLhOfIBw=B5R_nAckyO1(FIxO(ts*A<}Nn@gd&3LCzcOO0psC?f}Q@xf`5mnd3&nL{njz#9nZiqZg!mhWC`>h&{9M-n4p)3@9>MA<2;XRwJ-W=bBWQcf+3~@ocwFpY;rA>V~W=Ro(Ncm93-?dhvd4B|5>78R`G2r0nl<!J4A=4Fm<yv-2~7&7%o?hqp_|2wEjnkf!S|!b=D#3Q(n<Z<p!_iUxeiba*~E}ZV(K8#23%H*HNKZP=rmwYtXKlMcZZh7#po>x=;LUYE!)AiRnviafxjUZPBjY5MMrUv2pSMR#yQPpo=w<R|RWGLR(MP8BXHqF1#W%Nvt+{RTF>~%TEGINcKa`ZUXsa4>-b8B1kj%tC&SCS|IMF13!Pe5;bJK<NuM18Hr$H^uQO-&e%+qtq{)&O<_p{)Y&=6r!)0Z2oH818j9Km(l^<{5kKQabcF%;3`dAlsDs;P7Le1!vB7ZdP%z++RyRV{#t9uB-*SUUnl5SAfL=q!@VQZ$2^pzvh2>N!j1(h$GWn=}1)xeR=oieQE-5vX@6#8R|8)j>De(@a`RLbd3T%n;fn$`&I45HZp*GpB|A(B~TkQE(`WqEU(Bu*+9lBYE*kRH^6h0M<KSj1CV%BvarJ#c?Bu-_>LQEa6nqxcTy4SeZ9(;VuH+)&`5U`Zwv(pOh_AAL5LLmfov7HVdT!Q#vn9E3a7#Alu9zN~?zbDEG;u$G?2Q9p3-V0kk<{fjK$U%|@f=#>?JAR;ctgeWD5Y>}8zSmb!`*%5$Q$}Bxqcq@t7mNtjX&+>JJ3L<p`agu4d9s0g(^cQjXQ7yMd%H@tL-v^F+CH4;H;5?`Bc{F3c##3AhaDFn?~Zz5q5K|`oQYA1OmGAWQ7Jq};7+Kf18}opiul4`@Ad<ba8QGTrx6GSjr7uxK#bO5?NGx1XjE+^d?V9USDf(ktwIbbrA#TM$S8N(+uau8!x&@3GlUR)1LXs{1Cp7&>iy}BAz*76jPYyrn<@wmZq<A7Ns%d%m>`&?F-essLSr==MuUq<(fDa<%xJ=91{q9is%9h^bgCPSZDuelL~f!YVP`dkTr&fT2_YEpV$P);b)mRT(L`A+>S5&TVZAVKlZ8r}oAY7;*@#fF?b~L-sls?`VLW51niR`$Y(|FF#TBDMCPqCO3p_JpJ6c2QOuTEYv&pz*-ejRO<}o%6p_=kmS)>U9p>dFA2c&IGE-qwXtr-~^k%n67TZZOMKKSu(+~<wCY>iFbgZn+MzJAHkGv=A<R`~{uq!-&c2h$JM`T4R@-LgsE*onr3@XX35N^1=+K7>Tfkm*4~iop|$9FCtsbSq0J^tfTGL)c`;c5vl$vYSih?YA#mgxz@Cy>BwQ_T~4``QzDTYtu;#qk%3+RYOj4mlSGtyiP{%2c3)V{+;E64t3pOlyNt*%9qeNd$hp&(m{8r5x$1+?aB!Y8$$5e<v(xKC*i*5{@sJ@+VG!q=M5_r6Av;n+64%X<32tgB^d4Adf27}YL|(oH3{Rwv)0DO#)C&|(!3`t`Nd^+D4&xV+|qVIgbql9hDt6oB1Bmxq``&9g$EfKsudOnM^K<}O_1<>qR^c4LuO8lrh){K4-h&T5(pv_f<bg5)yzs0v2$u?V(++$J~;;|_mR`lE5ZOE$Tn@&z(E5H78z{U#ai*BE=wr+N$;XZnh!qS=8jBr^Y(vqA@12cwtwy37+Wn~h>BI`?n5%tb%Y`N&YeHazIWD8cO?0J$iFR*|KBYex9z#Pg!aXzlgY$2(S!^AFTUrFom;7`ZVW+}&2O$pUiQWt+J9{r<AeLs-@@hQk5IQ+uKOPOcti>HSw{VS?k)S{$IjB<$M@uRzvT^C$?eoTx~SXET|4+5d>PsOz4Q7$4f8uge_hG^&m((u_cli99AwB2$`Q>4A@jcf_TJCQhyV6D2cO+t#^+C?jPkqRy7tyye-5%cRu~^Tv&RRQoy&zzvS(y`UAb~wY}xU*J?3`ntLqTLs0(4c67`1>c5lCj9IsEw<mmk#_j1_76?w3Ro(BveZhmpSw_CsD*mmv&kt!0h`B`>!ZrM_T5B~FRb{!Ya5shU|oz|ofQ-tI*>4fQo>7<D;kqM&#>P*h3*WwTusUhAJ5t9rUBFwEOW*XU4u8xheoGK6}0tBi?I3t`%8R-C;su2wi4G54<mC2vkvH$IMP_AQ-E$z3nbIh2wY=v9_vc#lh{kqTAv_U$TJ%L<i$DT|17=v-2<!+)ZaF8LtDA!5LG5Bx-b{%QNG-9ve+vSK4LL_1;Gsm19B6CL3zRPrJ<%&@vQ)CS;RJAuQ<6s&P?$T~R779#)O%RX(rXkf0jf4Xv0Wc>)qa7O;Njn;>3LhB`j>kqlG8!cHz=TjBWj>Uo0wn<Hbf5$rJ{=9mI{486jgVM0&vk4>ESQcCXTpRD7i2ygnGOpGB*U>(Y%B)`9vM!?qk<00g-@r#00z)uf^~2=cr2h03kJM?Y4`vnfGn7Rf(RZTA0Lj9jm2_-KsFjc8V;bzToqX0py6!X($U#mE{uhY3&VkFkB@{F5~D}v^Bf>dh?E`<jA%wW6C8KhG4zJBq44g3Lj{CR#X{22wDb@e`FvPHHXW8vg$bPx=W}5)AWUz7bSOGBADfQH!UPJ)mJX*v#f1pc1O<qt!$XFH<h5JrG$EUe3&`U`V(Gx3!$ZW=xp-JQ9T^K2&WB^Ma87<~IyxGd4`{@~p`noRXfSxNqv8HJEFYPU4ai61vGAZE*<^fdE)hsPZ5dkfW8ruVF5S(Vj0ii5OowM8HAzLF4?^H3CM4EDLYkPEB-i{yib^^}i$kM22X=cMKfqhnP0p?NCj6jH1$iLiqN*$LtpIb>?Wc}mbmW|M;{NpY!i_y~Is&-M{#8oO7p~Stp-Tw|bh%_ikBQsKaBIIt1w`1)>kE6;xmNhfE8n(0U*>)?TGG8$_vam<sieMY_g%~EB3zY^b;1fG2G%G1-qXkttMo?Cun3`%%8=y+G$Q{eMWZXL)=VloS92qSVK0LFw)@4_GO(9qvr3M|<6aw(H1L3KhR$($`}?D}KKvN{dk?BoEL@h%?s0*iOmHqf*xVh@C3#^x#h7B{5NWvUJDEU7xpJNFTOdAHk_3U~jo9SvK5Q!kahCyZmsQ`pguKxA`Ri+L2k}U#M(6AbC1|362_lv;Y4z5*E+L#dCG`p^2j+1*!hf&2uLX)evJiaM{a$y5DkW65^qpJXn;a;l3Zx3@g498hBnu|Gt^Qb_JuZD!^(qG6tJLVw+q$S1MjM68){$Hw9=6fOqq^B-Oq&fSVv&m?3tFKP+Jp@b+;hMhXhb(m4Hhm$kno585GW=nBqSnKbYr4n>=4U@4I}>+n<6K<H-d7t{*BuvZu%Ib6ay~xsHv(TYPWYcBR+yDi=scs?E{u}fH3-47F(=+K964nvp@|lEDI8ljx-lP9U)4gN-^EW&fz*o=^TFyHq+=L&g1s4d33sMTV(1_E_<&X^}&z5G&Dc9YY5{y_Yms8_J}Fte58*e^T)lw=$+$ueMCC_!^ZTMKbT$@<JZTrOk8GPltmX($XtnqDBO?`_8b!FRGo90(3T3J{^NvPo9X|>4Pjew+2~A^RZJ6+G^2_+RVywo_W6V~noMSy(bQ+gCW>b|#ds`S;VabIiIiFCQ;a!d6SFKL_Ogl`s!ApEmu{!TmUZ~I7L;rEnqrejW$b7w)0#N+yG2u_B9zah(~6*~d4Y74f6#;JP;*+Q4)r7x2h7HD`CV&Tb7WFR)WN6!nmvVCjJV!>rs*Coqhunc5$$laniT!$jCgRODvL6U)$Q|{OfXveT#qSjQd;%-d>Z4liJB~m&xpxsKV@N^bac0h*2Gw*Yl`r^%z{jjj?1ZvCW-^Zw9ub8SSY1K$>g*`bv7KznJ9}>q8tXgOe|JNqnB<iPQ($VxwF!cb1eFtCeKvqnxSjLQ<Ryam#$;_XiSC<HC546bzrO9q^5=VeT$)<J5!??u?eF(nI>YN)}bB|(@h7%x#%lnFLdYfpNmoQLVr^JOXuiurFw`DKHlZ;7i0fQ`PT8<m3Z#Gdxc$e&eDX$dkA4C+P5p-9(!NHolpGx*Acwp5;S?uD1_hJI%;7$T1^+tGn+>{Gt^<0*>TYtNatdT9KHu3!<CV@WJaL`fZ)MTmfrF`wuLcjs92Cea(%HQeEtuDK-=YG$Q>Pgjp1&$<o7so`<CIq=9=df#n{eKNgwQ_@g&kvNyI|Ej^VOPZ*CruzOL-X@1nYP&`Uz=crn=KZN6Iy^zqbu)Tw?%2nCV^4w6KXp<;oAbb+LSauJK{oCY_B0nGCt0g5wYBqSaw@?2cfZ{=@BFefSYaYBP<l0jnKR)E4T5))1#V})X!1bc;>f}_Jm8KEj*h?s?q*l6dW*ITH?;m8;<sT@h3$v!d@r!@)fL-V`J-kixQCWvl08eDvcD#`A(^|)dk)V;e)%tbi4*f3ZGI#eVGk^~|N6aeBSNDa`*2Y4^43rs*340hn$estiEUt^j%HJgaqxFI2tn&>}-df)>S7J&8!jJZfLi#=<CupBsWZZTD~fC;)H)d~{h;Mt3nWNaD~yJ#btM#M6(%tz<KQMEA41V?d!LWKkd5CU8dLN4bOjKM+_HdNS90Rln;&r?H$l1Tvp0)`AfA#|uzV8{TWLY;F8-Vi)O#1u_6GnlHl|5L+xQAA|yHdLakQ{%^ErjnBqb5hk(B009Aso}T?yVGIpFPk5)hI0*)jud(&8UXm+=4<iwgRM3H{h(4%*ynD`?f)Tcmyb}LH~rU4qg?qI_7-_3hCN?@&AaU}j!r5V+$R-C7Nm-H{8h;n2;oAALB;OrepQEKD&yN%`LFUMML%uOqc20bD)+HE$*m*UkI6|s86CUG>YRFKsdA&cUFE+_4(@YjOjA?5tjKQ(VgY4jXe!sFB_52bhn@Q>kNb9KzmWp%)O7+3jtRNabi4-3?JYyk>PC6{fH570@muVy&$7WqY_dTXefO>Mw?60r!O${nOf+JX@{J*+Y>a|iM1Xl(#2izT7^xL8S#qn&QDt*ZktA7DWr49GKXYBC6VB9&M!V3D%(THUvKVBK+~!Ckg1V`#Dd&Q5u1NA!E)QD*qdxqS==w3lCC+up6~ask#6wsv6H}&2V@~YQ74ox6W`#p&HLfLJVT3R4?)8z*z1{CTH=Y?bShyfDK|=+@M1&SO4V;Lp0mjv!fqK;G#a1tViZ!vAAdv(uHW>uO!w(VrFlWWYTWJQ?w&%(?%*t{5ZJa2QB*z>TOHRtAYI#(Zvti%XO-ZU+ipA#jjuA-Qz)0nV`V<NO-#LOCKaG(RsfNYmwkm#`s5nLc7P%D4H@6%!H_QAE(SObo(r8;!$K3`yN%~SKl43FE73l?+XPVQ*bXUkt%SQYQnHo}sSTGAWQ6m@0$Q7YRhuhl1;Ybc+!C-YKSuVzfL;(^Q001Qv75bq+e3-22L&S@XCB{6fX=C9m3k=0Bh@5IvH7!fi72@a>y?+kAY}YPAciZv%J2o?v?swz%uCD$vYiD&aKN(u+K^6;?f=UTX5@RGJlOo@4d(A^(5oKza7PBt(e6G&a>2xHiQ~mJZw7zx(tw%AZ-WOOv<#;N}2~DZ&8&o#wgiY8^5MR+0qbbSITp$h%4<b|4ga^#|<q};kyS&lMR)77y&KgQ)2WeN0+)fVZL$>!uwuvSax9s?uoJpD3&J1P-x=~1Z<7wn=>xc>R_IRgB5>c3%D$8WC9<@xW(tgj>+e*1x1PKY-D!xVmv9(A>rWVoOI{0ugGn@3={D_!gEcB?eVbjH&?CGk4Y`CpT-HO<YJN-tCni!KXH}kRT46+KSG`Q%s8UX+R0Fyuf7#=7T3B>VeG@2z@n&}7Rp$OCq5Jl8TDI`r16$LZSFu=e70RW5uf&>5vCsCT^7wpK-*pmeGObep~247PGV9)Q_N%D*@;A3|9lyj^Jw3)dp{82J#ul>!i5c4m)84_Ex;=tk3{TP9ehd@wN>xi6n5(#4tA`zDqr%^4-Purt!C7k(J3T>HSHfqw=vv(6qOY$|pxbQevu~2!|&K}T|N$&L0dOJ^FOY?R<8v9AfMq=+}Nrjl4<xz=Ob>KXAS8$_VKLqO^p5q$CyCT?UG+`gUflwEuu?H5g?o$W~BAHnv>j?vQD66$Kn#=L5neAiizAiRp_2nLf^3eA*iZ!lyMHUlywq#Eot6P(bD*(e3TrISq8e-_3_7vGsv3_xCHZ%5}7Yd|L#()~XdF*3oPU8TpfYH5FNLm2pDx|H2DE*WBW-g#kz`+hYr?b(}P)5OehC8uuj~|q-0;ZxeRcOFObEHw7(;Hu~U7q}0$t`W{9)TkrGL=7VWrA*QE`&%WmHL4yKR_)25z<k8XiM?7K;&j3rg@xx#Az$QIg12MH%APwOrBYc+~VS*LVWbgnfPlfx)eBzW(857JVa()k%tb>=9R)Lo*|BDlVyVYWln&E&^wD=K36(*P6$F2o`4UDq-tq0AdU>pr>CMI;#g6+UdJlb6|$AW3FHi6-q<)NjO~}`4Pfv$v1LMl=mAy6(i2MvdHs0x1rN2=6`9(Fcu_7_hO>&Jti4F$_wh5vUP6Po(Zxw;zNaIKWF`7f58vWKyco;r1U)M-X9>&Lpq#67cj;)G#%8}}dO&S0{!++95<jcFWb-A@w}DSw7WW5AW4__m=B-j^@Uhxnru#(;lEaE}qz3o=wAeD*5X6zA=^#T1R|%2ZjvG%kRMiOl9|Qi~#qD5i-H~S-+4ooPD<%_+*?2_4pq-Ln@#2q$)Q}jTlkCGV^pVioQ1G9^c>!`iQlPXizt*{h#hoW8%~JpT>EE$uCGHTs-XL0yRs&vfs)FLFQYiCC{91Pm9Tf6KTEcbI(-VE6Nw<p7=L;rSo}AwBq8W(!wOZ@97O|1EdgiK7*T+86mDIcPP5)wGe%UPg^-IE=%Ccyd@IS#qY3#3CHg{LMUU=+wV=zpjC~AMdOV0-7p8U_q#mi6?-x<(4)rjLz%%<y}y5C|GKLzyls|&Z19c`?!jv)M@I0h&Y@CFBvd4Qvxa%iQOE455re}xFEs0)A-S^Aj0V!#05NR*$8OQRXk8ZfGR(niG)WUkP6K!#hSM=lOsGG|h1do>U^U~S>^RPZ-XesWajmhjIBSN2S<KPGyp&`L{*Dv63xITBT<-&F#w1XO4u73&+HSyI7ls=i0rXcW-Cg!Sdv==!5pe4Zjh9}zCE)+g9D?{Cz=H`zcv(m}oFnO=it-b!R5vuG_~)m!QE+CrcYj?^NZpg{;_f%occDOdD@Vrb72H=kkBlwB*w0x#u*^37Bc!>ftd&MK6O48R`(0+*yF{8xiw>l%fJqvvwN9)RWH96c>8Fo!B;_&vrDP`pyRbtoZFnal`13OHUGw$VoT_bS;x(ipt7x7=Z!w?b{?u2(H(^dnGjaOxf@jBAiA+sY=hY^`W@8>d~0jDjPnE%0=37s)49{z2W_T2QXkBuOKJTGIr3i{qmzg<``254*OwFO@P)cxQ_6BdIW02gKmV5h%rkW`B?6(ItgL;ejS}Mppd;N!cs?32XEti7MrdEiCFGNuuv!sj~ZVe8lvXb>1XW3SSe4OS=rXg-DSRM;u`By!diFHQv@io=d|${VDTatz*LHI<<HyoxvdhZxptcFk?jkNW|7B*Dg>1sNHmET1Vpvt`x=JCioatHxPxF;Ukv;!N9K<HNF6dZo+-@r9@5g96+Q{#-aPpWf1wn*P)Hlks`ygj2mZG{8-uN(0t^pFPfl-k}m9+Rgz$qV7$lFmpFfY*n%64;_ZK{l;nw7`Di)twb-b;rx6bex_Mz`&c@mc@nxZ|Ef9?NJ<+sN2_$zrGLRT)QMKR!0K)@b9ZDm<c7O;=JS2jy?AW~~`AiSlUs_?}U77ri1cr?!2`x_5X%PoFQ&m{B0d%?^xlL0X?#dxY3{2q7nhz*!qF5}>P*qOdpZUx$7KFu8`s1bd95Y1qFmNl)`tVXoAdioZj5}xjT=_J#1Zd3?tPAM=W8n!la=bByZj&nqPg{5bor5&<{ud)x-kDD(>~x9MFm}*-G<-nlWa*8VD(loqmaeiJN1gMpjqP$_j^I?Z60S3(GvE2+Ii_tJk<@$=ClD*u2R}XybzY657Q&5OyU(l(6U<iCix^pnUOLkOz618Z<g{Wv;AXiJwY1=qyvMeP#tSAr29mg!wxR%|f~wMK`I4aK>sIPD2K&mxctp&JOKG;$t^B$^){LFC0OvP0v9oR|XMC-{0QVBJBKo$wOMolvxNCGEz`awbhl4!i)L<Fke#f86(|1d9?-ias+bGl>2Y<&H;Q%4}NCLXW(#+XY*MC-^8c0BeJ`ybs=FUjiX|w$WL<wTg)<bGC1bM1aH@@_S+U>ZQkqGVdJ76oqVWzhv@a0LX&oA3dYAvAIArbs^4LiLMip51CHV&^5jY0v=A65!O-?rfb^4l*&lU3+67j_EkZi!2~-8{kMS%PkFX|Fr8G4-==_d>mI{<h(@=*?Zv2U^(2xLmGO#xuJXX*SRi+cd)3sui}!)b~y3FM;jc?X8XB_YAoAruld>fZ>WzbDY2wA96?<+uy0nqd};`gs%jlt`RK@glfYLn6QG59t(RZSUpTmgqmcpk}|F;$oNHAf%x%M5Lck4U>=bvwxqWrGUE$N!FPKt#i1V*A3>(gEtG#3IWHW5M)xE0*eThn&(%5ZOL!=(6C}}6cEPm-#m^JZ{o4{sD}h-w807nim@_4Cm0PvIoS#CZv9L`_g5I{^$SXA$tGCFNht1b^e|sN$kA5_Byr_xKBFc<!*U{-h9s|3PC8TY1BPEggYPiNGJNBH$H+Ee;`U{9#MSW=1qOh$NWDpjY-mB^UFW#zU@hYr0R<yenI^-C-N?0FixAI+p==ijjOv`Jh_NrS-Nwg@GM!c`U)O#?cPjS!sJuL$eK{TZgjGh-!fk}eF48DE=2|`T@1ld)j!QD{?3Q<d8P{u^wJ?v;4G#X8oiN`n*3#?>=fYcmRyKqqjz;%JHOh#BAY6QHNU<z2799MQ$hY>}zp}{4TpOLpaW1bmR-WqG+ve12a@|~{cXLGTs*@yeN8ewB)6>7-83`ydVg!{*z4=0PC%(sT%^27ZvLPgZ9869@B5-nN0DYMCJUV}8#Ktzm>39=->EcO(ZDu*c59CF8`aFttAm_h&g?Y<vHkmP^zF6Vsb6R9zzZ)*+#PX<I&Bm(-aDfE+)3EALM{>D>i8RZ^naSP-y&Lw<szHeNFsO7<uGm|?XI4ZSpoq9}YHz3Q*fE~ls6Tu^pSm_s|(>lLG4Wr2ogR;`aOHIo2O1%nT_YoLj^4G6KMDGs@0M<ZXNR84VS8NUjaAPU&n#?Fum5ekT5)LcA2{2M9)jZWW!L}P^dI>RY1$B-DEx-}t$NhDk?UO6T$(bmmilsZQhrjZpacMR{b^xw4Znm8m4b~svEIscKBXpC(m|9*^-#mWkIBPov*b%&L$|Bx0x*_`55#*xC7M{SnXgLn>(-bJ0+Z@Fkz1_l4Z}^1M&BK8P=K;c3gi$LpIpTsEb?R`^hUc|zQ(%*QAr$IrSor+^qD}xVbts*fV<UtIoD0qW#<-y$VpD~pWZVuUL+K6ee0d+@TBL_DZgw(*)1}$PFycbu&L(XHCtbuvRS&5v-oXQWjW1>o18?iPY|gJTG_C(l#O+ks&g_<1dM~3K90nCp@_0fx`YXTT-P9=08dm*Ll;#OJ{jUlt^(~eQB}z2*nzT7?z%$XO8{23gSAv*y^fB@{;Xi=HgV&}%SaAN6!QZ9c@UwP7`IN?}s;?=ST2jD+@)0(JkEJxUU2`Cq>@U4xygb*o7M>I3ldNb>&p@|CEun7@*hAQ&O<u{?`~K@vm;AaS>A0FkGJ#kXyXpnes-X#z&D3qQbgb`dshgOS*S^OI1MZcNu$Gzcy^vD87&p~+bFaI@4Pq=8K|1X2b+WlE8<~x@H&&f23B?@yi?#SisMk#L_?}ZkL@b|-OQw4{va&-e%j@YNdMmE6*U5Oq>6EKjaW9?<GFp7=T*n{E2f8=EkEv(AfwDc)8-C$nfx}WlxunWLGlrnDdM*Elw`!|eR3Ep1KZ~YQe<a)$inGi`y^(o;L{)~ByBj|C#-#U$&pyA(m2#ttJ7g08C$KHXq>~d?4g#^GZB>fAtXbL=5V3P|M-j2-Z<6_`4%Z{r;ME4nGtKiL8*LowLoiLmX9+Z7!F6KCD;<pV$cb%<D6zXJeHp7FX?`UyC~h4~<m?t%@B3_kFaGr<l8qsGsX!5w4;v%(IMN8#w<I1qD((FgwOGQy#OJ8OVs%l-NBm%=&ET=dcQr%5bj0gWjHRp3NaIIW77SvwO%Lk19fFLcN0FR`2tLTod8hM^OW6fI#@DTvFy*>bW(GbzFtXai#l?UzCR?Acb7Y6YHx!lLu2j4|Q_vyxy?O{tS}^~-#msuBhlX^nlGt|-yy3uHNuJL$ObtwSYC{<cc?xp2HZPge@0xiUH7>Bqo3<f0eF4(I!|bH%A<B##*6H_*_HSC3SWks>`B!k{ioZC_2sN7Kdb{6loqHPjp;5N&&6Ui-P=;2A>Cjk}#J>gQYH9Wtivwh#w;bd@;18hPrf^x5>uoioKxr>y4${VHbY%pXm)B8x97(tSnp1)wSuwjW%xd8(7P#jGOaVn1$BWuWJ4MvhvYqzcvVNccz|sNJ;TIehdn(796(1lFS-X$4FK5jcg6z&SbazkLkg(VMhJejpVg0q#W(Vn7!(il|w$4d9HLANItR1W3MXIZCb4^tvx`_^p5yP&CB14N$3>j8KDY8)k8YulfZW^xGR@M(WWl{OKlM(`OBhjpc;scRp+#uj8Zf3%rRX^_f*9p<SxWv;pPU!8xgA6bx?TAQ205qm~0!YAG(FbqXk+fy2R}QvE+@B6DzV`Keu;$vGV|g9Uw5TBso2^k?=3GIM$wL<asckx6a#!I>aOgi|p_Dea$=L0p45bk8aMTl9>6&1^MpiZif@;1M5NTTa7_n=@u{X`q+2n=p^L{Y8?GPb<y4bL8hpS-=f??GruzgfU4$jv^#o%ZEoruzK?9SDxj!EPeE2T5${Eb_lY|vr1NrDcmBT#4PAH7Sfqzk{Xi_;`&%Fy&5myB&gr|3}ctGmw3(qiNeD3J+i`o*4U7?KVYQ|yYLoIMv><Ld60D_Y~4aGKZ*MW|w0Pw<1FZq}HjuVxxFYdm$3|1(}@jVCa^d$3)R26GnpH%W;rz#uy0(bkQeyLJX2bUd_O1lstXR!>qkeCroWaSdFmTz(JL*3Lfk$_m9`q}r?O=zkzdN{s^kVD&+tfZg6lwkD!e{z~A&8zyKgVnaVl-9z252a~W3eN^i&Ch=+T+82|XVmljvtx6rcer1a>L$3A3RO^{G)vc^1;<{uEMw+qjR-n^sQgT?~@hR(USkma<SJI8VK_P|!$h79(2^4WUvrW%iv4Fzu=qjz%)b)o>F56;CZ!*fsZ<pcBt+z$2r*vDQj&n52|C{8eVv_c{A$?}^ltW>am)2`7YgY;sUW9sv7m#6m^stSngW>xP?&qddj*L>($}z$F%uSik{&}y_yqyIkZ0S<BV%gMt^=aDs*Vh(IW;r0SueOMzpgWA~1(T;MEmr-K*RF!v*+Iixq%SsVVxNgeXM)gzW9-2(x1;NKRBKJifwepjSdJbD<$GWq0H?Xf%{OKJ8K274p8gLh&G-RxgniTH6LWkV*{X4@ln-9TYRBOsa6F!*Fvv@I=vhj++)KveCNyo(Y!aj}h^}Vj-C+<`KHr#3T>oJ&)FV)7`3(PWf&9pB>xQL4($Oc;z(o2-Ht3AOU#vs=KYS_#47qE04qcMsJ9=mMVghe`w_L_ux^6xVG3{}t@R6SZ_qT}BLmbD3=Su>CjY!ox<lFjKnb0GU*{t};q3?I$fG<f3LMwmNj>il5hhzdCWdf1+d8k7hD>?F7j#Fmjj`9q})F{p8wr0DQTcM1#0=3^Ol_iB7!^ehJa|PoyaGm*^S!?^o>VJR+jx29Ewn50}6>dg2`JIAm#8uO5{*kS=QQiR4#llm07JR@NmxeIm6c1TJUts+Ti<!Zupf=RsfS+z;1jj%|YRw~VgCC)b1<sbBO?aq}#{~9En;MV_`<BF(1N9JNSy#5}Krsl$A|QUs#KaB&z;JCy@+98L5<3O=)_(YN)72msud=^G6z(}_{<kojEXRjxP4ZT%2CmU>K+#~nS7EPSDweY4lH)?}cVNZA_lBUtbHhQUGIRh9AM;FsN)wp@3?Bh_@r9PUQqD;;?<q5+m7Tpu**hTU&N)FmodBy$xJb>2nR0BUL0DhU5oxdAA<)gCW5!zu*5n;8#b_)tAmFsz!q1&Ztjz|~Kcw)x;viVW>S~F3@IURW0P-OWbK8#&`3DPG?-ll?a2S-@)#Ypo*D9*WnZ=f5Vz!8>DZIz8TJ~+OOmzcDl>cTjvpQWpM7w3E6Kj#_QiYfj-hgTh@S<&mz~tk5oD)iVkQ&sja_9wxSw*XwR+96VVWPS?zPlpOup|ajqqE@KkmHrb_!+Fn8^I`kK0*0ZJcRfeBSlwoS^_MpYPGi<FDcJ1`Cl5pr!x8S>#7V*WI#LRY*A7o+*M1<)Kz5$N^{Ch-V5Mb3opFAcKCS!ki5B+%CO_9`Wm~t$kJ$Q3svYtX!e0jq@yUr`MT!JS~$IY71OQ)k}RA@`KY~TTl_YT!O?rA-KRIs&Ks0PP=gW36JS@gYBNO)_by?KQj^0)l#%^Q$%ojFL@>xo2%|}E=9rB#!lFZ+*k7YK(Ey?;n`_)dTPE;cmip-Ui!NhbrP&s@EyqTM1%T=G(|Gshx(6!Rws49FlATxAh7%!lQOZ2x4dvIR|F$&--jZcJg*cCYlr>QOkyaVjUwwW^OSoLDKy95M4*c>ndfrF1-fXz>b>1jbz9RD=Ihal^lelP@w2y%w#5_W%jAk8A^&7NeKifa|UiNt#<&A14LvY={yrJoh-5<OVS8Op<!0Kq~W+feX1+89RK?^TY=GM@(GH`|#Bf|40%%__arE-K9bt{n)lTZtThNEHsWSg(_Y@@QFO+*|mQ9ul0;^?i3^!O&^J}|2AE<=>q)Y)_0HgwCYR~w&pDU>q&>2-}S-2%@ry|YUQAMNByD>x;pCO58Av?*v4nj2c*!b2J|nLOv!O*#hw!f7W4qgE98yb_THQIE^+xSO`ruXMt}Q|W|?f}1~awckNjI(cCI?)7}wK-VU@)uV{K&>6(ePEcoM|J2d>;F&(P)YFU<LA>S~^-*Sb69_1-dGjol#*W}l72#4(PP}lNwi{^VwIZeKKH>s4;{rD@eO~L~;xNADP%0qi0~U%b#fTCr{+Jt-ho}=b_}-Xm1CnwyF+dx;zO)@6!6%#~_M=tNk6m&z^|!4-7g$WmuKjVExKV@A;m}o^G~WJqb^)sAs>x6e)ys+H^#`}Wt$K{(bJy6D&vT7vROpcv<$j3077^rs8A5u~5X`u#Lqln8>klc?^KX6Yb3OQ3J1VOp-S6wCk2^f+)yUW)o6VIzN7YLUeqa6peIvJ90=bnejaZ$cDi{PNq^g?nd-L9*6<|Xl?Agx%<=Z;fH=(HVDoe$tB*pob-4z|$DeZS>2>F0w5j18pw+nNcgdr7>_M)e1N7u&aoijcK$<`VA3Ovhc^1(zygM*f~P&qkXROO1r_g*0zU8nikfL;jZTM9QLlH7VLwsx<l+Gq2${n`2k!fr$dpt2~tO*Vv~bV`}<iNjjEO-4uKTAl}G;9SvnI@y@TW0h3vlz<f$bkD>sJ$Tp@(r=Dctsw`Nnh9+L^*>A&ErB@H;vkvdYvgi~s{}~%a4JR)7F<>s=p8U$Y%aspmiV<n%OB9iuhAZ%tLSgLraL*<gpV`v<TBm;$d6=S+NlTx@clsU4Cu%U<hUEmhQ*!fi_2X}3LVT+pRWxEHWhA7!efN?vDB}Ry)5ng?!1m;M_Stz5-nl!?E3-+$XT##-==`)W*{-lg5RS0cMf+a0csij8ab9f)=0gEf}rm_7v0foryXi@?=A_aA-au1S~WQipEEA7rhoPcs=iX04{C?S(M;Xlw`Q?qy_?{D>P|(V?X0Z(PR0i#5sTXX0GLjk($#r)2<oSBo-B-LHu)rOS%--^UlpsCcTgAhDi;%?CleAIzHC={EGlV`M5;K(UboZMPZW0|1s?9)ot&Gw9ROh_!=oWyCa^l4$PwVv2hn~)_zk%qH=ciVqo+3E;wIaEZ@t8~kwRX6!*`zhN<YDKSz1`CHop_&V$O2Z5C_xjo(yrX-B-|7n*ms@K(r+Aa+XBgwgs>o$t-A!Q~|koDc!paUb76b_xw?oFBNT>SyX;a5diDMTv-=*Lp7FdMHU)zMyebvEITvF6KG<+r5=10Z3)Hku-_iwJhTvk#tX6Fb5rY6oB0b<dtQhr@9#{T`T9(L_yq;L1sW^7y)(@QPFDhQeLOYPQ{t#x!e?Tu`wqn+kA@Kn+}iKz!%S$?VL&By?d&3zX89a(ktSBzMG%E=a=RJFYIS5Nd7d4u^@kXl5e-@2T&-8i0Bv@t0kb9r<o;mO_2a3L!T5Nd07nB3Q;-NOyX1H)$rNPSz}}M;BmV5keE@qrWYB}SMj)<GEN}w(jKq5kt@sEQ3U(*Vk$vVSq+`I}%v`;=1##}U$UbXk0a`vSV(llcDw+sJj~p>3IpAgcT`G}pW_72z`M)uVwHlZQ5zsGB9tRPC@;>W@4*(3n<#)y6>uGLwNIXRn3gM+9*9@x2y;j(`V@b`FCa_!kGp4kXecAxby{Ig!l?A1avfT*HMyu4(6xyDR8=)#$IsZha3g%1Ra`ATf?NmV6>AhW(Rwm&LWVaA=&hEWd^KetpT0~gLY)s8n(UOdkXy%rY{$;9@P*ufPGy>p)n)){`-j%2O^8Q3i!vK7Ite*#5F-RqO`jHS{hsb&1dSzKT`OYCo1#H^^#K+;s&jo>H*EO=_q+0$`4$vv@;7`~}^3J6Q0_g(RdXxmmPC&H@oYGPtga_t@Gq@o5qWp|Z5p21fOoz0G+I|Q(-;{x@N#o09;M;51didyMh9=~Uk#Vl;ebSOkc44xgcK2t4pV=1QJZA|6J63B<U3r0pc*A0Kf*2_JzoD~%PQ&r0?ibzoc_Bc&XN>vPZ6Q>SsX}z&5KLuyj#77@1Hh$`LDhA1GGUqj3=#S>kPbW{C5>C28-J`##YoGT*XCP_mQI<RxmkIBm}IxX?x@5TPzeJz!^eTh?Q(*ZXTnbTOkK|6CVK>mh+z;w6gLOWv*2F^bTX^m9M!vCK4#qV_OOQ=GlAa*s_^<!fH}#{*?mdH7&a+W9z3PJhHP`)8z}Xa#b>OENY{v!#i2=+B_AdEE39PMh?|&WSn0^@3n8QtVDieW@WK}Eo8M!6JH<iB*ukj9g+Cc5W^@aVtRF_9=NQlvSz*tQ7m3je@Km&2V!*zN_!?FpC#ay5<*KF`O{ZAQC~sGTn-Q^m1l47jY35KMmgr-1Gp~C3T7U)&<y?jW#Ry4DOaK0`c$K&w_`phmtH5*05LOZ$?Ge?;x^YFgN)9Y}CTZpyQ8L4VH4<Y3fkkVJf~3BE1~yC=&W2GFgl08FprQn$fwCezAfLaD<V43=C{qSNETsG12^1JF%{RhI>JtfAVgfTtrRf%iCwk0j2>S+0Kz*VE!KA#Wv4KHCFVn7mJQS%8;FxkT+#;7IK}*Z%<_-RdS3c6AcGh-7{_{oFQPMbn@e+_rM8>Y-)B{0yyB6nwR3#UBx_UkGaM0!$x>=qi+So(KCwo1V5ejq&1S}vo<uKG(8%iavpXrGXtu`x4Px-4tCZY54iNHW(iA>9#!hPdq38UDq$Bk~!V8rA~At*_*9<jARD-XN>MrVq(H5f%_5gqdsJzKoHuCjM|OD<Pc1I7frE*4r}B(1z-Sx1f>%zdC`WYpm^U4N+8I<2ZB6HILthnnlTPrp~*LLu7T3!VVrRZDUS_0Zr!=N*Prm`4Wt=M4#wUju3cJi!q#M?X$lKW%7R<${YXRR*$sKw$kZGbKmLDRWV7&DWybgJp5G@Uq|3)Y6fFmD{zG@skf2_+XW!^1pURAQP!yb46+80-AmB<<rmsVORr$tUcF+(bHK{De*99!UDsbabUtbtBS;IR~#)3tMBrAl_dc@@rxsN5D=g*l8lxq5q18urL&>(fkj*L*r_8bXk}^2@e$--Eq2XAQUfc{LWe2I=mK^MF+tWO0a=ykRA@P4pK)4tAd)N~vYy38s$&1#_e=sm-a4nrRXHPOYGs(-ZKuN<;&_QwMECOvmO5KO0tm1!l_Q^^3m0WkDlocrc_YOT>?RGrYf$E?+Z?(xy~v>nz_l;1m85n4F-~TVNF3_g)GvBK$1A{=6A8%-!;GV+<){lcNPByJHD{lv?OiOuKTIx<qFk5C!bNDnQ!fk!{4d5F&j(O4R-jt>$q}AJ+>M?tMfI($Z&ymwp*nJ8Y*Z3m<C`}&&A&V$#XRb)6y`KInfRG?xzIN!`i{w+`~+WB*23IhculVz8hV?m;tm8?gmUnOIx<S5L2wZ{R{~<rO?P{5e8Qw(i{8>ir6VkDu(xLR1{JGbW3@I8L+bv3vVvnlW<MDW{Emo7<(q^jr=t?auL^_!D-}%#`Tjc@d4swjpgJb}K|c|J=6qEnelnxh0o>z{l`pgeJ4gT+0cGw2a7$Q>hf!+Fgf!Gq9|p1Ph+C;V_me~u6_NV&+EB|KpGwmXpTjeGmo?uvtul<sI?Mtg&dwUotqkZ*AK$Laq+hs~8#{n|Sw;QC*i@Ys^^<LP$<2wvpImMPOH(s^nfMT2W(F)&V+kRy{N+(Qv=EOWc!-@;<%H$-pw1NB6nYt8{@Xf?wa!IA`Zw~{X-=*Y=`aDFse6F}19`l@7fM*%;!os-X``YPC^0WQ_}yJjmCAs3a(cscs=2!2&NOI<TE!3otXR2q-OH`@Zkf1EU*}*Z#si*l%d9wsGFj^u$00eCMDo_P<hoW#CQ&x<l_t2cYJzseERRyuS<?S@az@f@F-bOVZPv|oCt7uvwP7mkMq!%W6Z?9$t+2;mb9f3*O3*^ryVbn=lo7>IHBTI+6%|Tc3u8U5`TB7KG-@PeK*6o_dt@VlyK0)*rQo7(>bMgTWa=R6<VYG4wE1NyA#nbDXF>$F?GR(a;RoAS5=lZvOR3w{ihc;SuoQsTYUeW?Y>*F2-Jfxyf`6IZIWOjkAqdm-_ez;z(2d7cfqw&8?j9#d9jQUkE-WX`N^7`Coj7Y?8jV4nRFX4+!N4NJPOfgP;g-93BbF<wSH16Ba0O0aJQ(x<d{3~U0SwgVg*k0|c3bgxbgTjjRae?uH|W?u^`t%2^zZ6T?Mj7SwJYL8UX-=#uB0iihQRBWAt<jJn=>Jn#Q7AUp{l!H*d-JbjV{pyZ2!M=0+Pg&_(4clA9;<2ZOgkzJ99NZQA{c8D|jx?T@+vDqgHMV%oDC{&HoC0nv46gk0rnVFNUt>0Y6z9n-;*l0pT038(N^)F+qGqQ{Q>KnaiCxxcU>HZivo+Re*!2&4E}`svh1sztB_nK$LeR2mBH5m^qtZKRT?eMo^=YJ&)xtb)efEW;`%&*3$CJDBGYNB9k|bUKI5*v0(VrIYs+Mzj-B;;{w=VF*O!C($V<pqo1O!fF~3%Uz-ny0%8MTbj&}QK8dr9y=uLD+B#V>TNNr;als69s2Xhk=J3hXhuJ5aI&Rj9I14Tn&NMBq{m?bUrhz7e_BkQT2+?_kOWrnLY(}6rv<B%waA%by3<HX~1b1mHX9c6`QzWhGjZ29+;pvkW`npyb{Pl%b7?a<#B5M*ezlx4Y<K+8u#6*GW-UFzrdY{@|7aQo1J;}hR0t9f_=~dZN4)2iho!<<APs=0lX;7u2>b56)DGF!sDT-TO=$c+$tOZ>7R1m48_(44ur_l>_*LfN~&-$Luovjz?HFZX`#wV<Ee9DE&)tGAz!up_B)N+KcB~SI}&IcHXcW8Zs$vyJC+IS5&>U=;wu@Ru~_t<NpBB3HQt~N#Zu;j#o^RZ;dAjw<Vo8&{U#kyALHX_iiQu#T|ht9bJw-Fs%3ocE2*TH%`x`+MI?<~U5=oau=ldA1cfRxVOscbFZc1iT7OKL5S9Txob2zRC#p-o@Nuv|KM*bi%58c~5vWPnd`s5?jO&4gVPQWCCBQP}Hpl>Jaj!2Qp*KqvS^E?r9)tPHGcJq))`B+V$^RIQT7z;c%0ta0lVVIffi87S`uAK)C$G+%`3ns|-l{wo3|x4sdW1>uOup58TJCZic9D3mVCNa%gpl5CI&S$#;-3OX}oAu|JQD*Kp|XGW3tTV_x&BS;Mqj;3O8oAF8Qh2`c)ekvfi357)V4f~{-jn;B^4+0>F#H+*OX09;t*f-*t_<4jO`9s{*tj5Yf*$KbYZKOnJiJC{v=VfZyVS=5>><>2xqKCObBWmly$1hNzRY4u!v0g_Xd>z-xn68q<Ci2zkX5C?(%2&j=Z((MqR;k_>TM8Nz&e+Cca3Z)sH(ksc@sTt+B-}c2%@$FnuBgS5!c25F_!EBHLZjm+Hxc}1^k9;MpI6h%ZO{f_i*u3W-(w>R!1F-7`c*Gpi;7Np{PbR&a7*}Uw}}9oH2m$zyhs8ci`!OmH{m|k0_Xc%E1YR{$M8=%9Zj|lHVRAy!Z<!Qlohl69**uMv88lND1W}Dn9DDR#P5EQ59>h%k0wEAeIukA4GdKkLvIsC0C8(Zq{4rEfGf9HQ6&uCW}bTQOB`hmHkrIp6Xz9&kaz>|gE-Hq1)|SexKZLW)36@5p>4Y~;>(R|HGGKO>h)xzdd`~I>EW=8vCxdQv?kWbRgB90amh#4og5~z=5$05(|-hu#9?ET3pWPpCBCW~)%utKpH{IhKB4LIr8dderSRomHGWUK5#z+UOe(7RTqsNbOg^Hr?-q}45pw<P%2WRySV#=d?jVgNGQzI9|3s#V%hCSOhbZxCA3lLF_+>#+2+hHic0`iW4eVsx(obmF59?BBoOHZMR)UHR0u4$)H@D*b*NXw`t0LIVj6Ih;*gxM9j8)tNUf{w|Szac3Mje<0gqa)0<NZ_~k1wV4AQ_!M>CsKS7$!97QPD61TVQdXCL%`+v~b*XLCEJ+Z0`?p?;^oPN0LaX&6+bb97Yt$CnK-@VGXp!$XJ?uNz9FZ0^lqks5}7tT<1-<IN5r}AH^t6K_7$;THWpf{R()@!=tzYd9f;cbgw*T`h?PBdd{0V_>*p#+$K6tDbj38Hy4`y_2yd`t|^%(;Y;ppQ_vOg1Y&Dy46@vqiOYn9O`~vf5cuTgpgNIZgWHD+1v^eP@SYR`rh>!64%QnD#EBYU7SA?_i{mEtcLo&Uv%1I|SmH>qs1Jm5&wsPRo!t_rC*q#uo@)r_643d^C7@kyWBKcd!E8O?Bq<s}%M@vE!!sx4-e|sYs&XBi6fPc%BrO9#B5re^g2GRJtd+2Gq}l4!ZEPpmJ(@uYU@M^6rOm5|z&Q2n|GNw-%XA$KD-Be|D+rQBngDi8^GlO>mzK)<-cbPz(F$mive^;JB}np%FE$F<kP5gUN}*6t_x-uf5TL_XP7m1a30ng0VzxO=kFq)e=Q)l+BPa>~DMqJ|2{<6&<9%%-FyOSO*?8rC8DjVd!LB(5nwl2nbCg<cKtM>sNAhPaIP9`0_ACiMKKOdhn<wQ@gv_SaFm7g+c(ljBhTvse;^Y(;FPn3$<~!Yj)N?@yx<%Xy{Y3qVVSNGJdzNU}I+2QSR_|wmqrrt+5TgmwaJRV}^Y3~3t!W3la}C__pQlT0gT&fIiFoosl*DZn;^-JEv6Zl;&06AA`<Z~OEDS<=lNglsq?2Zx%)}gXg36+<LpUrc!lN1d>M7M6(`?b^SQU>0C9Tow884w<?T<{c05HNR9jft_sCDX##YJUNql|$DWpyKJ+T7AVTY+Y!@b8Dn3g^3$4q(Ng-hzblockt?Ib?lek#F%Zq%099v!zJXh2!VT3OqKWU4|9Vek>Kf=ILQ@F-K?e7Ty=?>j2Q6W`W(oNPvRK&Y(NgG0So6C`%%KmG$dlqsb{{0cyhx$;M=k!<pA(mY(;iw^oIa(Wktqyf2W!BI)YhiZTpG;NU-?Z+ELtg(6ii6$7dJ6M$0NiyRZD0nu9|-4^^j^cEi+L=g3BCV~0vq3i;44<J8eQT-FuhQMi&EwC<})kFX4JPhMxsD$F~*I738UrqtNogob4*!mlI450Q_yW`fVMHnV);|7K8KCNyp!W@G$;0djluu6GQJNWg*23U-moWV<yvT8h~kJ<8+8moMeI|Sw!oQb94uNxUD_U!90FJRT9FRwdD8*G*`v|7p(w9?)j{16ND6oJnOgOMZsV<;#LER+zRb}RW&yW0Tu%m8L4idYSyUB+fHT%29}n_>4MRlvoi=BKN0WiJIwG%A{-Z_Q`-R5aRsYc%Ike%St7^Y4pn?z_L$8B`cP0raLVx8Y_(#n`@`r6r?$nId!Ejg`gha}7w+pfLO<?whuh*wfR&`s7he6V%U%Q|~*CrqgPaZuCKEU)Zv5j&qTUxT!JZT!<h=AjZnM^f@YGxwJ9)KefV3WoT#Nxa*#B#!>obUt%WHSU!oo(>EwfQm^X`7J}1bU`(rQ@6#-L%Glq8wa_APs1G6O>5qmXObX3aD_mrt8?AmciVj&kuveK$>3rDAJO?|-lKl^1bxGuLP^I*#QpVHs8znX$TN<}s@SeFq+SsJM+fwAX-h+viYA+^6Y)Qrq8~e$0x4+vTON{|ExQf*)Yg<ySOD+k}i!Iq-^1|^eQL>=loU|Zwx8fc(_@+$D+b%MVA6D-uAW;pv{<z|qtNib5K?}8)f%TRCiuM*5TSR&48{b-+Hle!fBWF+QBZ~!bcyQZjnzwvPo|wG~EZ+3eATzfl1_LdawB_GmQ`9?*U=;B5${axvj~%tMn1%6G(cioL;(Q?D={GEjCkpq!MX#=1ny6-kbc;a`u#;)Z$YpQ1cqS(Fp+L@ECNYwEte~SMoI$roUgbQ5Nl1w=K0_1~Vu=qBI!#8*4G1YrQ0rP6cTjzqvymZ%!><_f!&CMvONu>wc5F6>a~55t#ir*0wvG7Xf__2#8Pjuxb|r9}>%Co*=|)_Yk?BSrZO3-g`}e({k5~+afLjC82zy)YpNVz$1oHU2`vUy0>LrwPH=>!@u2$OCZcRT~XXi~BGz%lJC%Dwx1G9Eyah1VOdWTt(ZA(ohTpPWGE_!_^ZK=tR8fk{jt!ksqn_o+P1KUzpgt!10m-?P#?QVh7Xp8OR=&qWhZUnf;0V8CCDTqy-0+lN?y;E|h^&Wmo$n=n{Q|7vGe|<lRs=n%*u_=zLx6LC8v)9mFjXolj_04qB%f~8ayCt-5jn7He<R8`zA+#{VQ{wj3K2@3qeZ1FC?=TNv_fhHv_3pe-Z;kU)i^Pddv*(Dgb2!m@yEc7J>J<G%JOhp~Juf9`n()7p=|DwySaQ&P)2!2NZ(ieB(w9^s;7bv<5Tc!eZ1n&DNoM>xs(Gl?;J_Eq0*=oOYnR9kKow7@LF->U@+|_2eXJkFG#m$n>D!1_$FV{@a^27lRzEJEVHE0o6&|_R5ImQzOqGlNYt8b|sv_lE$Cn$qMcJhhT?48(%nd0@6~P#N^HY^-iKUko@zMFapl^t=+&(7T5>T%SjH|26iyGW`^RWgB0Z0aF<<sr)V7jL9h(-#{aoR5SAj;5I95dV1w-M96g<B~WT@ub!tmgLn2e=2KV@mk^r4}tGgW-{;9>&O#cgV$jscRxtLgR9oR{@tsD=MVfw@{;NBrxs{b8t)r%t4GHXBt`NFs1|JuE8g=NI(<a8kU7+Sc_>B<D{y<#G-0%I`XWQZSqbju&*UU9-wG032V?n>fwD_$t|I2)S_17YJJCv{7kjfl(3ddEk0K!qJE@eQ2K<=6(ji3nqmVNHlVrn{f1`}5|%76pqCp6x`vq0IIg1N2a~JB%>(s|(VL2ED}wa));ZOS&V|B>Q%uMJ&eeVS!rm_w3pL<e^6>UcZCH7DTWV?qWt2f{#U?wk&V^g-s8CgPQgVYvI+3W=S&$zgv`FnrI(;aWem{!VufVMAO9v0d0NXwbf>c<2QtHv*#!&&T6>LW(f<cvQ0(w-^$?nlrED{_hUj|$hX^GpYQ0Bi`8dQue`OzO$dk_B6ha*>QLm*UQ0@`cr%@=vg>;(PsVfxOSa%80-#f@Z0$YwN#Rit;?dF$4Wln2q(=xLbRP@FDKApae}er<mvMi~{yec|+OPnr3qOx$O-a74orso{K_!(;&x=~U^nHgIiZK?R0S9`{fKtGb)&KR#fTLB><buMW|F2<P}0nb$Kx&VAXRTGGPNC9M?BvDoV#f`O6+8Qb|Y0OX!`0{3`UcrPokuX~w71Xpy>-81%Be8UoujPu}E@Qx#5pOHc@*cRy|qO?Wi<YvsR4`xi=DXlimP%N7{sOCpI!e^cgY%Ly=-@YswNkU67p8PxegXKZR*RwAh1ZK3xvf6B9Ad|zS6blq@rqoX76v{<ha7brYX{!zC1=?JNFdSE>2WZ^fh1cM-Gu;;*WE^h&5X$#?5xHd7WFcz5VK!z!{f0Wd)~rLoyo_-7Kb;=*`8XwdXq<;AeiGUk2R;J9Vre2BI77kFB$HW?l!0#V8G1dB32#>p@1X<i?w}@JPzc%!LuDBeXQg1-O}zpms9>q+vX<LPf!^C|@}KIS0eQm`_;3@%hyZ4Pp#|7ou)gaMQ^mLSMGv?@%?#Eg9w`dZ7CLtk81QC-CU{pH2boC6?oMs5;^?91tSUT=cYEGVKac*~9u5w3XFqb_47k_Y{6Gv5N0kbuiQZ!J1B4z=(g+^>{E8%Y*U2h4`BK|Y4MD_Bl)I!sMR^H?0CyE<yNFS7;7}yo?Y|mhqdixIj{yP6t3WVYVe{3RpM4a(j{1#G!M74Z1XMQInj#@m2z{Doye$j_X}^TIWd|QgIcx&wa@+B6K{Tl;!2l+nY@winrkxckQyB!^N?h71pckRjIdJ`^t#tkDiUB+WREDsQB~DX=kLv14@GEm=zQ>f449LJ+)Lwb<Yv9$BZCW0$oSAzJq0kUYC7hr{Ki>kNh|`RCab}RJtYButI0CPP8gVk>!z+ko9lpe&{0A`3M!D8eW}rWe{4ia2V#XbsDY6e8<U6!0HXbYKrBy_Z<}X$F2#OC3k-S;MAYP<WO#R8tbeseVO-fEPMM_CjtSm{0xwehR$tgLFFQ3p|-(Fj{h}p%K<bR+)gozE3uk1{nR6r&PF1)Bw-q{_dUThW5XtWpuKG4S_*j)-E8W#>`2*Xq?W07ad5Z8ipoHM*L9>BEUat!KQ=F*&C<>R}J^5)pQfgfdf8$aW+(Hl*D4Hsm}8^6^5=&;d06lt}8q}vGaz);~XnLzekIy^<9*DbK8oU+wuO>p$;SF_GdKC#ulPU#gU+vt7wc>5Rt;l_q!wT=95Ip5o4uz(w?B5y&g(XR7{1%|Wu+EeU$8XGev`u~=oUJGIha;zmobl6W>2McG7QQi+nxW<O)(r59nggc2@GQ%YZ`C!Ufa|1T3->aBNGd7_l%aP~b-hBzOE{8=_?Z+e%WW-QY^vTd*LLaqWU>)s`cgK8f2R8iv$t6%A){(ssa{Ams(~HENxjk$4n4s~{Y51h1tb842h?TFD9<Ua>Q~IyB7VVgC1au2`r!4Y@t!J>hrO}^#1_1N(%J6bhlS0wPTNVh(@ih&1*IQc<b&K91>K&$+CWMS#NJ}1(OvH(uV<?H%QXF%GWji6rcxnHgIAV<x(f`vr4}`Ibh%=?nOTgvWC=dA(se<Tz_Kq3W$)!+2RLCuCkBj$kH~AJ0IU3%x5(J#mN$~?2{sxidi=GS9bso*~?_&-;Z45kwqZdQc(yh$ZR$VzUC4AE`2@bkPDXCL}Q-h1=yF-uv?yv=EGMU>erV-Ww$siLX;Yuk-g^YIv7jTq2H$SvW>n99=5<$9rB=wXrN-1ejXs1HxEM}r7qC<KMfGk{SwPNQ(o%chU@xc+*?pzYP3Nu2AE76ql!FK6Mw^Zo`aFh`rwi-nKT2mg0nuNZ!B!+TBAsKJx5nU|82bn^yw0fNJ9u9|<iSx6_5`<GajyMMzhO571B+70?mP!=3y9v4Ed+}<ND9B4XGHP~V9cwY$B|jpQqT^YF4o3+*mD7Aw3q|4H2e)tO&OVE|>QT0NFP+w~N3SMKpL4*hfMQjIiGH+1zc7?9TEnb=;rZHOi8_{wH34xp_ME@<)PeSs8z5cb$3QD-WXjD5To?OOY*Q#D5ZKxG^zvAe=h23wNFmIgs%B?5G^7#c9`)%4O@ShR!PGs0f|aXM8Y6Y)f<xaCVIa`0*8peH1Tzhj(Oc504lJ=pj~Kza4r9I&THO=q*ZF7E))!4fu>Z%-r!mzL!ivD#D??DDgFFP4KufU2*-gfu;_eNuaj6-QF?CQ}33N&6763!U%pFND!?r(0pgQxd)}0YQHmHDFmtPn&LA}{ts5j%L`k@C?vuGY_cvIGNL8&<NC4{FM%k%~91!#`KF?6*^Pt}wKtBgykaH3Q4*Qop<ctO`<y+8*5%G$56)KgVivST-JG3v}$jef+UXA3(kR<9Yva7TBUVR&-U*}?OTe+K7iZ29~Pdq@WWLaKo=Zl)0PBd7-mr@CwgHf>sBZ71H&BB*Cd2tAZj?q8tp2~JY;|LM=P3SC4}4H%3}JmX5*G`1TgX8}&~;6vyc;~pcCJ6>DIBe;BakQrio)H@tj7jT)28_-H({<#X|z*6LDG}I`cah&uMP=0m06oyX9ShGtjjl>&nmk-0Lxodk4vWs?KCyjOmlST>|9rs9~NXkPY9O#cUQ{4(@p^v%M?XGo`2XEJBd?!Ak5{H?6=*n>pDc|jw)EetX34uJJx-KF^y&<l%F_Z-jUpm9_!83GMY=nWPHo#ZN*zsZ{I8@R#S!BftFF3C2MB!$S+Bxx5&^-e<GdSF?OluCNWql&3(<I2CMH?lE`4EM39AltmlK~yk=~LL`BDM)FF)vZ^<SPTRUzG*6k<0SJA~|QhFigdq+)a$o_qgOkfmDqu48{Q*T(C)|#2%W6GV5A*wDTgGG=0(tQdT#~JZnZC&-B`Yj*;S2s&AJg%-6I3?N;@&+tHKJf@ZH$&P+cKU|S=3ViYZ^&tUMvl8Dhj_8Dm%cVE3xdCY+vha2geitJ~LZl<Z;cGsdNm!8uma;@S$fqn~6;4nRBugA-jDCGADk{dfRSqx|bMn=;2wwbWFcODk(j(sKr8GdxXUiS#ID9}Yvtaj>Mszv9mCdJ4zqf5*u)cKNeP%3>xeTWcm2#spA&&<*h*l8fVGiuQjl=}DfeD6iG3q<g?$R*K|ZRP6^zL{b2Znwyz=IM^@zh+`CN`UK3I#rESL}_xTErq7%7`DwN=)Vu-<tWaVU0NPV^W)Sb$f}|Ea_6yc8aMsgxm@MJ0F5X0T()!vbQPJu>n}!SmJt$GvHFKNL1Gh=5OCaD)H{?|%8G2sM`1*%;wkpI$qY&$ZbOT>Dn$LC>OKI97{qa3xz=HV3^n<Khz`AFCGO|Iv&iiqwO5p4jZj?*qhU&XbjG?~-!Ez1))}A&$sWhtmJg?kas9it#-xd7+7aW=el09pTt}<lIuQ71ED;B(*<g_@to~9ZSH;$KOj;1)a^1V}6d+*caWAI+YS?z13)E&Hx&zCx&rZhgTp0GaL?(3+dVklQ`c@C#v>lZB`}H*MlH~}$UQRott6POaOBJbJZM$%zkxY+NOAy%xyg(7|&LM71iRogqMYj4UhX_N^N+$&@Pa(W<@^SrKI^|Rot$;dUW+IG61uYuMM0zp6Ngni+)CHY*D8K7zOopZ_C&|GEVG!@ci9HyO&I<R10~sIj9vV4iIQ_`KCiD%?pgY$n&1Xhn+{YUe^TJpa>qR#tv<uusx*Eq+-z3lovfQy8gr^<CmIa;fMxonK@E!r+zVp!KYyv_Dvp3nCDd#lzVk1J(xP4Ikp{%KTD$D1TR#SeWp$J0pWPU+~y=9KW-kB1}rBMVzlNctSwAIA^7nvQ3{CF_fnMMc&b%+fiFajf-8iZ(vpc^D~n;?HxSh7C5v>NX0Ac@d<I*=BYh0dixC_`xT*~hYfB=Q>{5mO{*w&RUwh`B+`wSOdPkF7|*5)6!ODfXVNRy#BJC(IfcrU&><{L3(!y>iyJ0PmDh>N3qnfJD+Z3>{oRg@U2WKv2}|=XeJ}f_PoQEjU7Y>#92i2HQz-b}m6CIRvG|?i`cIrROB%gG(#9rFGRW`OFZvBN<RFGSifF9giR-w3gl_h~>#_+I(x5XyV(>$hM&%G9VUu*REKq(5bKG_aI?sZ)}^N?M7X>hbU(Olinqaao*;X6LGpH0NH1V&aCNle#w#N^Ux42!Efhm5;`2B$wr#<JN3=$-Uo6usyJ6eibQOX-YQ+-T`oc?M4_)e54gD@a^CT1%$WG@jwYB^5PD5~5yHG)+2ZD31v6wM&O$=Q;GCp7O_DKeBsoqwL4K~UFxpurK3N4JMROj|K-w5BxMzrF$c(rS_{<g1A-9_(TQ%8e&Ro)ZfzI}{_&ez<e3X%y=8x*mnlLnXy$2VSmQM!TPWycjFaWIN<gGKerrUqni(xa@z1Qu)(=!@M+weF)G+KG5Ye}$Zce=NWr07^tpjMuR9LzPQUm`rlQ=yx8oeXv{UyiNB`oty}++1i?|C9a`52t7mQ?mTTFBA%reCe-Nyn-e8SgTj1kY&SKM!~j9mLf6`WGx6P$dRY3Q^<+dUE)QEoXHAPnv3}8B-ci~TsgO?*2sC3A?k&yz97ZEG-{t~40-H#ue$UA%5`>f7c2onJ73M^Lq<#GvE<xcP69@>A>0Xr@N;bILm@pa-*NMY!>N*qnC}FOuj7!S7)uKNY&XBs5f&R~ah1zo^e?9|V7ZLZ$x&U(q*|DY??kvg(p!&Yy5keF(j}sXx@5`QoD{dPI%xyQP!w{G4w)EA2bi}g0V5^gv}6;NLv~aHjb*5@0+$WFVkc~^41t~$YW=%dl6i=1dd@*KzW&ENm8u+XD~%Rh^c<j4NVXSWH3Y)|d4Sc(_Up;PC_u+{SWl!tg*=BqvRTg?kJxBNED0a!$0EjuJsB=$CBRb16HE!8yT}5Y9{Cl|Q>57|g)*PMv4R9Uw&czJy_Flh_^@yWIuQ`1SaAJNUwd4lY$)wI!~kYO56kq29hWY*VeGFFK_9#@g@13X2^1OM%0mxPH@*tAOZL=iV;-r#`@Hg~m(^b>W|U_2P6cpX0j{;rdb)i=E7>Cq`JMMaVi1npgh{6t1lOdB9|?}eo9FI=RGZokk5SIt5{<y*h#1JknJlaUYA149lU7!-9>)}hSAwxRmng+mMYg*@ul`z-t!i-(Adu>h89@4Bw*fC6E&X*py<=?RwGWB~6@sk(4yBba2vpUo6-kepDIY@ws7JaBE3w6tJ2FcA#)W#}Oh}H!ysEikpu@z3mN3eJQz)TMB)(I9aG0K~tC2)F<_ETXn89(ca$z*?!z#^j`pAOx@xue46ifPt(K9lX4r|%la@hFyQqTZO+&<fbVD|#F7vNr?3m-LU42gE!8M7gqOhyE#lF{<faY2yFV3EV5Xm!M$2roVUkc}wSvmzk3q;`G~Cia9BRBoy}_e_a98R%SmYlDn=G|%9{?!sIMcSA;rWW^*n&s7!qlcHldKYJ=ecN8=!=+_IUN~OEEXm?;$!SyY3o7H{4k1cdeh>g-XhQpyDbrIPCdm*}VaH$(c6};wEr*&U_-3D(!5zp<rfr93Oawy+n$8$`h{Z+6uy$Lh&jzeRMJ3bBNv5qI$H1OFih?$%o6LDDRQ~`R+JUPh~9sP+l&^_0lHtC?thvwZ_a(JD!N|4yr5pN0C8J|#PWq(`w>GV>kqC)eNP6)7&LB!+#@$wi~ej7RbC{A<(Ffkl?!_k|IX)3+W)nT9+WGgmitS+enXg>2YHIB{kQ7gNZbeEv*zW)DFBIP>FW4_*-h{Z+mIj3_I(Mj-7apSB=VHN_z0l})HF;`F7y&OEjN(KkC{!Z-@aBZX?3(^Az@$^?Va+*Cd3=oAr!^%Do*}Zhs{gCY^bQ0admb~awMhu8*B#dk=2Ds|K<rB0#ww)RSnwEikaL`zStm6&K-^^Bbw%*Bl(Zn9-n=*)AQ;2q<MPyFLfpj%>Mka3thGK&(HkC%54k$n_2mv2{M^}MffDI@H5vagf=?d05Uv{szs)MOimFptD_a;31BP-C9vgj0Pzw=Hpy5{gwQ%9v*i3`2yWl@Sq(`pRk)ot4?`y1m)#vZ&R@aa6l$t!$Op*xunpST|-goDVzF<8=jF1)kylSrcE7YF@W^-;DO@o*&hAYpDW-!GV%+|FtbJ6wPVQTMpm0xOy}zZDO6d5VY>`x`${<|_n_<drgu>ej?#K_t3aP$%8Az&*yS`4$FmJY$;rQ~d*XrF*5$5pIx>-y(O6WULB^=M(lrisjFddXXSA-2rkmW?7OORSOWmP4USTz<Z-p7#E1hW3=Ag2js*>h*4-=Sz<=2G>I{!2rqVtd_&NZAx<1?<&;Z#h5>A)+SD315k_wCtAMQOhZT-%piL=zC<EUD+u8*kQZ0Q%NMcU5{WfNL!Px;WYwmOqpNMjGVJb01Y!zP5B{;wE&NR;~K5gz&6wdET;^*(VxJ=KT!nQuNi4yEB#NXu^hoHf=6^)PVDZ!>J9$S#zICxaUM1F2Ke#~4Tw|goIy$3xt;4(^l5$A`Hzw|9uW+^gNVUB=!fsj}&fsZ>_eU&>MR?YOK$~@)wQje=`Dl!LYmMT`{HAYWvF_xAJWC2-_NtPK14uWDv!nWnA0=JrKeNLvt=q`B42&m5J4LeT;K@};HOL$79!gjdA_6jrHnT~(p`%M(X^e&dU9(}i?aQ3X2WKYW>i5ZZ5PlE%Ai$9O-AF+ApTm2buPq6$sXqEA!h8D2ybSb;*#y-EGcZuzz)CsD42nejnctMoBOr3-(Yz0s40ETD0KgtvKD(Hlgco*cHx8zkSmpVqFS>qQ~|ImapUQF7(Pqzhq^9oJJ1@)RM<16B)y^zO+mOdfM!V<wutOgr#K{l?1%hQu<rXdqGrC$o&jOLU-y}UDrDZk|BKw{!ye|_Pd2wJe*hn?c3_T2J{<xlmQXsWeAWu<PH$jX>T2I{hcFzB2a7=Y{tlgl|pbFR!skj#{dijQP%<ZE~YlFvg^a1)@c`3I0?`knQyLW3b+4mwWtvM2U2HRz6aK$TTaq4*A~EhB7nFdIRrW*Ob_D$&L%;_!UP^l)W6-Jn^d2?Wl^yY;^bCNr090vQ)GXOYrJr;NuPo#cz<<cbDxBA2jLA9UkGxG?DCUurw!-#A85EkEKA8|LLJc(Y_Pl4mFYEJ1Cf+T4950K9e#oPN~ovSGr-cNxEW8x`ZqO{NV|>J+szlNh?`K&=JLp+G4imjg|kt07cQMJPYSJSjI`wczpM>U^+%qM~P{y2Egu$Ah<nvz3xVWXbu!Ya~=i@0oZQZ*>Z@8BByaoAL*}nvU@=XCGn*z=bEoQe{Lz+?$nf@&3(!+SKQ~0Uj8d5I4q~3rB7D=9(#^vE9!&y(}H>lj*8BLP|Ryr;5?4Pi|!jCq`hWGgj~zmot`Rha;3}))GJ``RFl-Nnu#+NKfsMJ`mX(>10mgN|u60K-^Z0AX%DdF@-wL&BVNbZJjV~fe9A={I_!|W$t`VH9AZbibuT$UhyF+mJBb7NXT1ywu8A(acV_vaK&1vo6i_NlP~<_(EA7uw4j-iA0p;@D+y8CH?heam3(VW{1E{aV1J3g<ZW>U959{J+3OED4e50MV~{w~TslWsda!k`i90gKl0uE%BZ$AJ61+Ca=e22x9yF&uucO-%)BORQ+0)XU`a#Q?fE5m<(t)&8*|_h;KJ_<Z4qU!(M&gc91F?C;0fP?^K%mZGqPnO%DBwF{sN0zw$f~&$Bi-vn2%np$K9WarjjlNHO&8mAlIbYvIBQoc4-DW3tCW*dSqD=p8wN$1R5NKYe#Nv)XWUuD)~HSX1kCdSVxuAFUd3&W)VP0B@>l)QA(TWa;YM!lSm^NvrXX7Ju1izBB4L;elx{?P)@4aC9BP;aZ_`;Z2terRk3vCeH9Nk}DSL<(V07ThijTa?BkLt&iFEN~LU2tzcd=eA&kzS7B2$3P{F;TyF^t++rMDu3HsBH^B3>KhEU=A{J}KjFleTc$0xc0a`^CE@E#N|KOZjj?oJD&Rnvl6T%V-~j!RX|6;S;r$!UNP*E8DI-s?lq#kB@i~cqc@h#!^Q<wOI)R4K2}pi)K<s#@a0maAba!CYw7NU7V$=495S#bro}6MeniYX3L}v7J(#XR*G@_zHKe>p(Om4iTa{0@6DlJ;fu7RSCVxl&<Cuc`AnDM^=kp;w3Vfe<P*jmk8A+w1I5xEiiE61f*oHQLJjd$P{bxWHOEpfy9Gs%Tj~D-D&#*bGn*JXYp~s^cE(cz1QtGXeN~(zH>5<2r7<eBeMWPF(815NAw-E`109@@Vg5z=XbH}Y!m0>^703&I>*1X?&OZV;l^+|!Z{J{@3L#-k*6o%rJ|(q=jPMybvg;-en8k(LCyTiUbb$~ygn7#RY;|3yHc%A(?zT(&6bpdU?BO!-a)UWF0<#~e#c8x|nMOpFxB+_B+BN%3et{LaA;$~d$pCAAcTB}GV+3hHI93NaOZc?dh<3cDJdLqJ-2y)KgVu7qzD>9Jp|ejxvG*{+*(+|{iu(gDH#x964UMx!!Xs9ISZZN9MqLInzowr_vcdT~MY(&o-2!bgf%zQDz7M&ALeHqv%}5Me6As4CD;8v@p@iED+5ssrG`a=1w0OLcrV>n+vy9tq@(;~iasjk=j3f%_6XV)p1M!%H&otK*)K_*HwRvKw;6l#ACyQwfAii4eVC)Bd!|SLCGAAU{Wtx%?5?$SaEC$^YmXS3W5{VqQG9CJZK<WT~yK@Y7qf1@Y?jqOX%MBI<EYCyWY0g^_Z8+Ueh8f#0@(j#zAlSES-2Txk0vv_i^oU3ZL>-btxd!ux>mk@X2aUpg3O+)I*dG2L!b=<}k_tXsx?=qSw$6gacUZU^kCBN*1+T0UhK$4`n?HqBs4>hqa&Iv@d(YT(a1B1&=zOgET{s+-q5O1`28_?HCJ}Pe;BO8za+(s&R2<K-5p#j;lM62+Nmg1Nun4H!;f(;5c1W=Ph5e6#BNLjgD%Gg~_O@j`MlpnBC@|FH&`_@G2Vvt>4YzpX>@SQ=5~U%`??2|WGg3^UJQ!pL<){!|MXo*rQaRrPa9`$A;B3(h{mGU|FMukhLYhZ4n<<XgbBKE7BhN!ucb@_E_aI(2c}M&-u9V}sGGmaNiG_op<Vy|9lMNKgbF$Nvh*P;nLN20xROw++G=PWg6_jd{p;%xNi?LbWYv-TT>k%dM-1$g!oKGr-RbaeBPq&GqF#bz|&VeWrk&q!ao#;}e^#=GvfunjHiKGI&Z4rkWuTur)*E1#8RN#E(Unv&<LuK9s&^|R03*Iy%#TfNESL1gc(+R;52tWV^QhH$8ESLyI^#%+51!_rA$}@;1LfO&S5QW<w0Drr>#UuOhW`N9R1V6yCVy=qjeHve#UkZ=y0~<JF`cc~kp)o<Gh9f;G*JsB&nUxi4`kLd{hLqVTwhr#nGw&~S8RMI_YjC*{88s(;TtrCb<I2MB=*<V9hBlK}Vs_CJ^mET=mTv-^u_Am32zT{5GNK`f5A>oDnvEc(BU8EvcjJ_v<W*Bh>KJj(5CWa%gdRv!w$YU_Mf}<T(ZVnjm1!x<AbG4XnMH8<LMS9=c~T)61ZWYi*a3KNF^%fOY62h$PGz(lPt!_j)aGw^0n9_iqoS@pu9^W8mpGw%29%Br{TDBwu+7vi+PUGO6n3o>X#*Cj|AXQ46<5oj+oQr5vDcdFyi~_G#;jX;P-GHTd>>0oK`oo&0nfN~m{It&Z^1C2DlCVg{t-Ar9L>hAV-{)M<-uDL1OUkfDW05TQBI}G%ls+%#eoxFGl-tTVG|h;?Xt0Ck{WswOds_zH8~Y^fy%4}lhy?FhmxqkB$)WF-X=R_7m*LDp!u^bv~+|I!cZGBz+9T){vfDUb!~AA0unTUvdH~z&6urABc4jA*uZcwS<^(1%32*PWS5n;^j_3EqYQ3cM?s<Yr66meaxH5fv}fkI1fXioIh~B)q(PO7`TrF36*v=P6|`$&t>=V*slZe;pmacRJTqN*4me6O8oqi+1_A<$suD4U33G~}ik#)P1VlWjZe;S3C~VG8e)xrBzCImv((t6Gow|xKR>S0e3o*XdD7<tr_K`^#DHzp!Gu|KApjC6tLm*89W;D!Rg9{;ZNR1yYyNaJrIx*QMm36gslqdskDd<-ahKDcXof1s1W|SMkeH0AlcwV%2FbLk-7{9l^g)$l%v)!oFyXVsLf_<p}YyJ2zEvQ5F%mdIXYsG!)+N-gB5H@h60n|QyG=3(-@V`Q}{c?btYAtY#GySJ_s6M)%$LhfH7BeP>bj^*vZ@)n$Z0fS9z+oaH*1R?py*nYVRL8&1yHjdj5HVva;gAU5U6Ame5#^BFo!x{rWr3_$!g0P6{jUlhg}iwv7bBwr9XJiqHAIE|b)~1cvL&FoJV_nOhT9@aw^<!VVD&DLFRSD*FzgOeoG49cLnwyi0SKNc7IU#}zLXOX&dyeqz(jtEct&K&Yde;}$mnSx;H@`Gl6r*Z6pRPrLB&Fpl%t_J3`?>5!@WIv_R*)hVg=OkrX*QxV4;Hf$S-c2d`(M>XK9XtRSjS7%`o|Tky6CUVv>A53B+wi7Vjfe2(yD1^U9Nc20%>!H)3A^Y)3e$&}l#wqL11A8QEwGG#Q8JwKzj>Q;*<8tPLbCSvSCRQ~y7ESZL=CvZ-QiRVsK2)vqg>C!TnKv2hGMCY4#NOhs~>69R{xi?5U>7+a=@_Q}}vTWAf(jiAy&$Mx)I^5awF&8GyA_f|xDI7UL`ZWh?Pw~FrJye(psojy}X<<1zlj{dp-6k44K{9)gg$9Nc}hYK{clDm;2b*alBOoU<ZkBb<tl{IIvIX^rJbjNh2<Gc-KDCUozoYnN)&^1Or*IPb?vtaAu`)4!|_&YA_ia?rWo9z0!wklc%13ut;%O+Ld0a(v`vmnciBbwXAOgVIb{62#<r6=u2Wu=TMxzk5X!h<C4>qr>QWS|`ef49$RF0=XL<?k`T#nw~M6U16tYEu%mqPzE!N@Jc1W!SiEa*uNQ6c2o)II2`l@o!dy?|MELXjJ3Eya7F$W|d-JeaiP2_3IfI1RVKJiYiB(AE$hqRFe#He$Eg`7?{g~17VB0Y)B=?1365!O{+a5OLn`5zBx3M<Y<XIRRwt+uW)%X@YxxT()X84h&xUwl5IKd6g;FrU7G^`^Cs8VXSz`EE=|UZ%`EhEl{4#wjHvx=81xv;|B)O?C~3@@<_I-vE|CQHGF43%@td(kwu{qKlvA;_nYJGhrfl%CieFEAr02F1#K&2KL^9b*{{ck?C;L)sky>AhCV>5Q>Hi6OyP1O!uOZvlG3CMurAuuy3t-+^Re#vx^;>o6Lnu_v3`R!`D_48okCw_HXP6N~nH(N*Hi<`lW9>3GNAsQGfxM&M_V6|$ioc@8>dS5i`no?%2O@)ENZgil@Y?1sU(FeS2o9yPCDgf510^aWT4-A;8Iv1x+Qa(hoP0EZvCv$o>I0L5W_1nS*a=Ol{_An#C(i7T^x7$^T0;kZJe?t&-2A&Vxm$U2Me`?OCdQl>tkV~!xNBS0aZexq#M&+vGtU(6i=SEW4yXJA6~R2mYmrxqztNK$ht=TevwNJT0VS^JW|PSmP9%Dmfu>8^Er}6Bh&ajKs01O&d7>w#o3I2Qt6T;;BGwo)B!Ql2n}Fy5cIwXPQ@*8{SSJ>JJ$Mp04aW%Mb$@P;`yta?@Z8f()mFP?EWYX`c?Kg9Xw20SFY8I=M4=i$a?v9$aU5>kfC#gE(jI6w=BH}awz+#lXpV9rx{5#DhaKIz!rrw?-f$9H%K^@T*8~WU(=hB+<jeq<cxRtmdVD8ZaEfVpACN6UQJkSCeSe|vNb_z#g!tM36vm&F$Vx{cGjq6g@YEN~Bbw~f7KM!vU~q8=4n=#%9T(Lm#Ytw3!a02(4801G^h+3yI~4??2;G4gkCVU8w&+}#_=0INGu5B+sSna$jS!xl=XT)9J1Ou^Lf+80!uCEVehC66Kn{lFYG^fPhiJPfe5+n(eHn|7M6v>VuR{}T!!NFuoypA&G$8;N6Fi_~n;65Cr7d^{!c4OR0G0awg>^L1$q4TkSbPoOQ*?-SkR{eh>5nAZo>ZePotg^TIl_cRPK~!umHgq_@&~txFju465OECBXeUvH;ikZH?x^T4anIdG^>97u0bS%ITomm)c6ilX>goYjA#_RKZJeF7wz9So4s0<ZDeb~;?18`e;=v9?>qWZ8N8rCgfB)7=V6+g8u@WHi9aMmbABLky(*Gr19Qg7coivU25h~X3kX4e)fn+fT0Ay1+mZ+Du^QVszwI~QP8I+ueUXmd0oaafY)~@G>@i^(XLP4#@uJEmB6}>yrt8AdCS5+r(F#n-rA(f+cHxh3K4366FX>3B#TtgcKDJ`k3aC0IZYY}!aL`ict03165S)?~J5aA@Oo1l{?yWhSzpATadP0U=aVUgjMpeQyg7*_)a82BIG4*>45=j4q1$Nc}&+y5s$80IP~-Urv@reKjKA1pq0CD@6=0b%hy(!`;d<LnY3<%eJD3-^gILmD%8lSaGVh+b1`wny1w#!r?mym$6=U=Ve&;i-6NKaO)r`(U7?S)qWK2!vDYPu>(y;?pTh;%FRb4yd7@60(8Bjl@h@^UQMT;6`j5SjLe8zPRj`M3h=ZJ%qUt!lIUY4se?pN<uEv)kOS!^HXz~cE9Hqndh{Cp8^CLP_*>vRPBEJqe_f~OhIm8&7QS@@F`^p09nldfGJB=ibF&Zu^5o``9SC_KoNd@0#gwMS~RKNn&>A+6`wbeM5+T^V*;;H7Bf8(kEL1|`4r<WIlohNPzhI{MiHiQh8N5aL^%@d;YUAqZ16*w8E-2S-A|qFD4AG+N&HXAiJa6T5ahmX(|O>C(uTmItME3%stpeFUQPuVr09eWMYOVzDm4V3H+1X;@SQf{g~L#6B;lc)`k{a>Z`uY<^=bkln!<?zUwU-U!*Y`#yBIkgWB=Q4Et7@K+<v&dP)5l>k<M#Is55Jmpnr&Nr_?bYN~Vqg2Od;A!#x=oTp*oEQc0UHjw#PJ+!QFoDl@o9(#ThYeB4uZQz2GpS2Z*jTG`iYJ+_da=g3#lpac|BR7z#_YD;-dcgJC9H<o9*09@4bEc-2Pc(5WEe8_kvVIuKJv=0kpnR-!>^}A!kJ6t@zeI=&eSfqEFY{Dq)(VY2?`zxXs`VNPPmQ9??%>dtLgzG%EZyjpgY&bYgf^SHSww+DzT-Jt=0)QO=W80u1*sK{Aq&leS8>HlYNd-L$U>>Yqt*1e>2XR<9>^ET9;Qh~cxTO<pf;d4|4Q1&4jc{!kZinUVbViFrvx5uF2vnC~`M0eTL9T-E+*n_0_#L;R7Ot(4JXeRE)nz5jisgB^DYSSwP;{%jRkTG?aa-D#zqn0H*;7u;?EIr`5Gp^3g2Ut#e$-%FmeWjd_&C>b%!v)%Ns)ED4=4v<>rl_rfa6A7v6#XM_p2(|x<U6-`%|!FkxlQ8o^Zg~uj~&KrHP3#H>YA74SYkW{26XOrV%+_AhIsQC(>-KL1<mC5si+QHk^W8gKo;Vn=sX*U2wD(P09PiPoBtk=w(GC_-CjeSOi41EP-|8(xU%UY-A?`x!vPS_Pf%ik?Q}phxzeRJMGxQq3nEFUuPy0*1kV*Ad~~!x~@w=0!0w&5uE)S3O6Yv^ndQaaW7e@D;*z*NAM+~{8xN}cdZT<K!%Vv=e+q!jn1~>qcV8{Q<BK`s|?%j0>6N<GQ6%_Mkg?>2k6COfmOm0;cf<=h~+VB{I*g4Utizw<@b8Xt^EB_$axv=b;EkDw|X#3&%6RAO4L#bn6?Y6>C$M?Z-dN2aH;H=TKu%*nIUE}yY=?@jk>A{(!?=44s7kdYN<*Mm*ZJR)qS93WlwAvl`;4PoF<C~tiJGbMq<rC<r%h`x-eAghw=K1yY0uejmb}~H4^`bEX5sM_eT5h@rjGNIzt%;LZGTc_;kX5&zb{LSfEhiSlJ`y1{?>-aSj<tffRh_n$ASmq@Yt7XoKbz4lCoR3FjL87dBpjRF4x=y0{<N1bYZW1FINjD?{0<nzt7dyMm{Q(M;zpwr*Phv)O}+lZo}6u0ffC*Mv?2_wh3iskVj)0O^5!F<hR7OplbFmvWcyAFvZ3hp$XWfO;0dE*z#pQo<}8qjv-&9%9{6_V1Vi`@Atz?r+a{J)SC%b|SQmNtJWNLA4!l>#7>fl{`D)oUW0}#Q#H;7<a<)iX%CYtDK3)q&eWBNSTPT6N2kLWOs+uzu~BR4DRpXDGl9ukHriW$5DPVJ3|U4jaTPQRkr$JlUb#jNkNWJ%rU}=*pgP$^lIWzvmicwJ&{T-hw=sPV$K<nJbpuCqS}9tf=bgiRKW<Pm?H``5q{WEg`H2wp+a}BJb&unO>tY5y;Y4MWIgc<TrEvocw>-XG2~LE4xfmEGk(w8!B|drA;6K&p{q)*`1O@w;7|-pC^5rr;(ZtAw}nw7o_a_StvMFFHJqVu#@dq1ytI8fzh@wi89h^4Z%7n0)8pMUa)ndL@|8?3!#VPX$0+`@5F91f|8Twz@ccPt<Dq&rVuXI|rTAkWaCXrY!4p;qJC!d=V=qA92bvE5=i|gRL3OU}BgqY=#15x2$J-^+XfLq4dVlJ{^tqWo<|u?SBn@@2cvG0TdZ<Y*%3@VhG*sdUUhx4ZKn^B?g+Qx$=Guah$w5gJP|Sav)rzYK_{t;mC{VpGJsk5-NzM2V1`|>Ik&Wz=)jGaenB<VV({pJXmG;eH@CWk;U#fzSh1?OOdKJfh^ZCN3s%tprpRC))I+|C22;b4lE}_|}3VCo9e)eitOCk`ww7{t*d^&&^pRA3p!x@Pa(=Wp>spavq5=GCN_(YBh3jz(T{F}wM=Hd(v3Iy-#MBs@f1ZPT$0M#>f6!@92P(?d~P)GJjWJxXA#8t{$Acy%$y}JwOA0pHp$*Flxs#9u+!UEz>-KpQ>OkX{n7Lfh1V$-)tY^E->?-Ny#IMhewYH7%lLU9$GdGM8Qr1w?U)b~8LR>G!*-seu|aEL))$*li99^lH<$lG97VxbvM!J?M*Vyo~bU(b;f4<p!TP)_y@kuPW?3eoo8a@$N3O;*dWD-^5+;ZLyBxyY}*nYP)vQC7T;T0x}nwdk-VErxb9VB`<pDb&yca8rwiCVB>;_hhOd3ZKIjd+C(9S(<ex!L0dYE$(Ck`-<wtXz2B%qGJS}5)ejgIZA2d%dXY98tQ-n7U5><!?oN2ZkG{=I}MXh(l!Dc1tNva<vDRs3tY)qMIPIX)Ge;`P&i@<KIKC82AIu~N`dFF9;=ODIYXjkuO^0c5?>EwncfcUeW3q5@d&<%8|;z@2qsEC)E0W1Ju(OqR7UL>a)sFKZSYWTFQGg}M<E71khAR0v05u9*801hyXafMjYTj!CGVvv<CxrI4XQV}#Vbe|qF0VY;%$)psvY4BB!frb9W}8f3AAzP4KUlW5oMhX3IzAuMuwdJX)0MmFx2yq0(HYlgqDR$Rq^RxrYN$L9hP;}&68rd))T1KZd}aPM+xp+JtOlAw@{(x=G=TOe%NsFFfuWSwlG*_V_>L+MAu!v|LNQNuMP3HIwKU4=L}WiT?3n9#_$LW)wIcnmAk#tLYYngph4&2#t_6e9_BFhRcQO)<uWjM?O&T?tGNpwzoJiln-frZwyz1Tt*)kR3~}cft?ybg+@F}^U$w>Kb1W#{O#Tc3MIalZ0i~im5LA~O<k@hOyd6_Wm9ZX~1<oL8KEN$A$BOYNNC-JaWvbaNf<TJX2#>PoSW6#oSrj=7W^fZ0EMoOw4GeHsEKA(i81;Ej4scF{luunP=j7pE%Vshx%!ckIXZ>!s0fx@Dp@{3M$QePuV;#wnc_1#gNc)cZpnwvMT>p9FDdvbt@n4n%r8|r;$|~W?yQwY3h=illDEA}7m!8}r!fr~Hcy8(oWrGtnFXCi#aUWZl)dOzR$OKuBIWH05kx701IW$M{AfKEN@V>~fJyBu2&(6GM-`jZZ_ZolwJvB7&(7md?cMdvi7(^)yxML+1HCdY*$$nwMes>+`CQlKUJTiM+;xK_JLMk8yryeu0NXHuYI}aY_z8b=CIU%SGKH!PAMQo-JD~JB;C!4egn`|c+w?do1HVje~_LWhw;9IsLqtRQisrnRH?rsb{Jt|;<?-L13#dO%DutJIz^P5r1@!q!s&qg12NO4g`j!f?lN)<}Lw_~jvab#~!)=;|86oGu|)lWzFpxN4RSy&$#avcjL;HTy85Df&<7S6!+;Sm`vesA?m<$%Z+nKHAC2<7%kLR?NCG_j%i3Q!mTD(cb=3qRSL#2c|uCXA6_4~d*nR*1YqCUFsn(PqW*t7(XYgoU+Li~;=_<fI4T3DX@Y+$#PIX0fqT+9u%yMq4!>6Q2sbD1{~LuDF}V7DwQm6S1l%Msn=S$T@|>{8;#W#mW_)(6fcz0c6*s)_U8`QIfPn>bA1DpL*SSIEq1K?U9gWGCW}A+7|Y-f$B_VAnaxI;&$bSnphZIhcjBPD_PvmNCm9oc3n9@yakHjLCzYMoHt-n<;o*1&;m9gkwzH}QX%%}=h3|ZASe?6WVi}znl^3@OmInDLVUfF6vsR*p#rk~@YgSK3<vzO20(&?$<jT%^>Tf|iiAW>`7;eVH?7hTrnq+p8hrWlEJwG<2yLMONG5<lkj}C_>(R2MnPnSDko)Zx=)XV#vELn*nY34zPP?Hoc1Q5eVdgoH)@ct2uCKiR%DaOxnbZewv9ss>S;gA_iZpueiV}_bBG_D5jSYUdWM%!U)d04oa;F;TlZ(m{kpeHFT4)1W7qDMUj{6b}5c^#BCA`ul6UaU`o*k57mFLGc^J+2HBg~H9+x&0~2=SEmDt%#xpdgQTutM3jFh4Kl{rBm36bcMy_$zRM8$KNY=)gfqF2wQi@$`7GP^Q&8y@%c#i^_GN*rNtY2Uni9Ssyr`>>o!=d7-M-fpc|T<8zRX=eIz&ifpCpBf+<b(|k;mDc_v?sZA_Js_}n8qkPJj{y)N%{Vf$kX`S;7fMVBqriIrm^IdK#0+;SYf?M=p8-4t4@q0wDJyrzaB^}ps+^xfR<!|gfSJz>SS*EP19ZMdKriNQfYs#U&Gf7bz`p8Te-Knw)HuL%EEuBRG%nnSK8cZ01?P}!|sG)(*rg;dbY>u~fNTJg0o<nAf0wzI4sQltZ-4U~)UXv!eLdqkJ!A_m7%oW=9p?^U~8C_8IWx3j5xWMjJqtB{z;R2wDHV9?%@fAkMhY?rvyrGIeN&w;U`{?~FThl~xrhJJseGfYOghT&@g&nyV4);<xFEM$NP4k0ELZdGURsTf)f;P*zAsU*OzukjoNH4`}BGxX9&Nht_C7hUvtj{6LN=JmZ_UnQkaCHD6;W)BYJ3tb$#+3a4(&xm-wek!DqE~YDrI9Fsp(#}dQ<4TB`+*8D5hh%&XW6@_HyouE3yXg596#Gk5skFC1Fi?S#Ie5rP=<&iY1|?K!$$B1;#s?HRYKg44F%Fwc!|Pd<Yq!YAin_28XMAw$4AJ>3;E5OrVFwN2}667Sx|B1yE6_19>zVoYephc)nWrPtn8pz{2B^^3B=g^-n|DRmV_`p)Z@sqA!A|CckFr#!dqZ})_ep7-_w4Iq=1I?tcOpd`o@esTrK6|m4}cDRQ@39lAcsF4#NG;c~nZ;Sp9%r#|8{;u{i`o{_hIWcV>~cQr%((B&o@V$ckK-+cp}P5q_YZ2DK&ZY)>_NKcnA2``2H(K)QCYLZjHzV+<WCXk^B;E33D@Hj~61=Zypu>nbAHAbNBGt&1|n=usdS=w(L@)d9O<MTvgN*4xe;WO^bM8m!#m!6x*4Q^#O(kE1W$_^x3j@f{fqdCkVR`q7az*phA4)td|3t&1?p_-OCKg6};!a0-SmT6{|mua%+vBs>R9j5fI$iMsLhkQPmFV))@h>e5xml56kUG-7a0(EQ#a>#jExgk(tgXR3@4Cgd+-+6Z>GNK{%7O2lsCmvSFiVIPKV*FufJ2$wbb!3*wtLQ{jOY04srP7=CwV|b=dR{DKxTFY?-#4DVqJxzObZu7jLQuaGXm5~|D`h?8E_Sxlj|NMwDo_oLMdQR>!(uR44>>Y$2RwM^kamPC$;m2|y*%bw*69CrmHs<JPRR-VE^f$SP(35Yxk`za(WXSU~AauSdzD#`7c2zbye>l4d5F`&2Fu@O7;OMqqF(=NlRG1sT!jE~>%?xzqmenL+UrnJ-p6p~py%*5s!{0h$eVthTqKEiLY*f^rLB;cEC-OkghHk5S3+E<b13wWjG8nDjK81t4Bqzgw_5Z`gJT<ez*cW18iXlGJ6}|_`rQlthahpq~f>o7b6cQP-zT~(GXMNIXg8CYOPQf?6<pbsgIyroABG-0iK>=?T$aGBlHom>;1IQizV+f$+o!AXj?)&F_m>|;9xhWoP1z}NW7m`b6;tbyLL{&fHb9X7)?ZiNxO2T5K&_<fMn}UC_tq1&O=;VlTc5p0GHJv9%#7~Qe?<xzwQ;#{FMBJKb*}H7D2$3FucH1H0x?B`$sw4{;W||u$I`=zpLEo|xh!ZG6@;E|6B2{lJERSTzhhEhO9wBt*y5FuAOeo*<`UQq5!a=O_DqM~;Dkpsa=}%g|{-bFtH$_TkbwcAe>A)=vk3%%r?Sv|rlr}m^x^aRZAU*s_U;;tf_W#Kzxgc-`OeLb-JSL+W{Zdy$0}{7Z2hO;pI?`M`ZcIdwQZBg|l`zuM3f#JlAN&bnxsxW0KDe-l6FwIxqF|GfVAEjX&^>#c3%9AZ+TQ-QIa4P`%SxAet+x+h0uhm{fo9JjT=rPG)bH0#EW{}-(Op|$@jd3@c3*ik|A8#~QSr0oV^&y+o`eqs&H`3DRLVY#KrNPVOJyu1Bu_&h;Qhp=TR;+pb+C1zL$&X67uTFp;M_=mA99UOE>x}I(3vz`G=Yw|J}L*NldUuiSTRDVbc;JT{wc6Tddb)p^oI6D{{puNTE)<#UyD#eKw1XF3|~l_K)1ATW0OR+^|=AK0g{%p*f(=7R!Och8GV;4PI2X#p{L76c}Dm4VK{vV^4D>}Bg4@b&w`wm(Q2KiaCkL?ick(5j&Xu0PM4CeiXwa6*CEiFWDA%D+M3gcDb0O2XaZEGbev;>wH162Twci*cpNBX8_r?;WM*kK)YewDCH2k0UK9#tU+mUZ)V1J;28jc`M@U+A?9J>1E@<{0@hAN-JQ7JnQ_oNA$q3${TO!+eK*%Y^N$PkjdEqzzt9L47@(G2gy9#hZ`WjQ&IfL0V4Cb~<ITfTc=|n*V!NW=N;Yo5F8MLQwbRWoV)T$e9L03$6flhm;<!Xra96ei`asFXo4zlvyC4BWhcgX0{PsXn?{qjGsQqN_z+qHCgcMf6;H$utO6F6gPfx{)1?Tv(AMoOw8&*NhFhf(|p9nrb5QQ*+SF1Xyqd%#H|Zqq5_@{XLT1!N~r&reyMZwABYztmMj$eaoFCr-QR`mpkjM}@0zq2s3)(G7LtK;E7ro}!4G!8r>#Rpz)%>rd>cx6%=buEf%1v@DBI5eC@5m4mU9*=7K*aZVd*2@uv?RrGPZR!b`o>R5kcj#$NMeEpnGE6&k7AlkajCvr|m>pBp!BLQW-!I3cuY6wHS2HHcGh#sS;Wr5aC?xV^|=&c*EIKah4I*buY>j=9FR8SZTJDSLhbs;Ext~{Kbf>`1u=Y5%4{BXA)TYJSY@+?8`&@d5HpFYJDG=NgTSng3A;9#HAA>tvoP!z7^Cb4OX!K%XMB`^-<74w|Y7}2(qw|Yj$-}4};U2~gIsL<J$afJQD2cOFMy<V<U%Ba79GC0+=Qax|c$tPt;ow!ctD$bEFG9)ML-oK3wV0A?-5{MhUyF+;uE_0#<`Y?xg(qzKebO7`Qjl>&B`w^sPyE8Ua4dQ`At8KDDe-A8xe*y!roKaBs1W!9I^3319+XS|vw}f!jbiI7y+r8Mt$Hr{b;dPPe0`lh@Xs#$l4>>wugZ|)uz`vU&61Ju7I5K6?vRq8XVi8F}B)J$<Vd|Xb_5x0YG~ojBh>@`%nTe75Eg@#wI_j*(lZfP1wABqJTWoOzKwnCWXy~`?mCq)0tqE7hy0$)D>|>1xHrOZUrX>tSki&3!27l6)paG~o*S)7o^7q7v%8zh6ZV>T-s~TpQP}@OYGD5+J7>5~)(*f~Hj*h!gcWQS_Inu$~l<?ku8jrn{I?J;yYqHwEBg=pEgaY69<hB;lw!Tug1GP2|d5f|4a#n>i3^PfpNWB@P8VFqZlbCZnM{rzR<PBAtvaoo<lUM5sw)CK!kkwfCibPtYR62tMh6&C&?mNSdBHI@hlDXS4$rXZCV?z4$*DR70#_8|82I{#c7DY*)#;<~TaC2=gZn<<z#=mHCsHAZlM;gb0hnObV%+hpKx1;Nc>`Rb*ljJe)1cYGug<d^&eLz0MD<)8m^)!%|kVkxG=9<vx4Is)djy542jQd_eEsc5c5&OekfFdsH(QJF<fEy=86WHCz2XpP$DxL@nuqn9D$cDG{SoUZ0K^!KP7c!fyF{MMcO7ED2*)OyQt^#`60%=?cm)u$`kd`|*;9js3@Ew4>?2Uh0vnk1Ia9DL7noF*ki|M=9rfg3E1lMyw?&s4ad7k-|7X?vclU}2URly2)T7c=TH4OVH`WtMxAYL(Vn|bBmG3_z2rohbgZfGyn$Fu4J`&QsLvN`vU!;)yzLVE2v_NvCamtpL?;^9*SH{BxH#+LUGm|EqzsWn$u8-n)!)@-~)#&cI`gK3={PEs(e!_vn?4N?WgVVe)&JgPg&DW1l;6?|{Yj7g7a{-$o?OYkQyQSOMHl|?ptz)vf~^b~xKm~BIjX%k`I!6M-&O3SvK61v1=5i=JJMQeWfBjUe0SaHWSdd!hB8>*#<>JXC1+3s4VYld@Bz<#7;gAo%DxLfTh8tX*!#$dg-&myCGazz%%98!_jRz^}}8ZK{V65Fp~>SlAlIJsFZ&vCTE&TADs6xZ?0X*@=@MF$r%Rr`)5tOH|{T@^Hr(~r*MD9Zcs%Re^D^J!4o$xC=d?nPW!yi|#<=^ypnn8-NNt>C8wfY{afP1G;9Zc_u4K<73X$=UQba4WEWI%D5b!m6*CDPnFQT@ol~b@cTn$w#+%_7b8)&D{=4CD?!rDI8aAw+X<CjUU<wv%@qE%ReGq7ozxn%1qzSzyuNyZ1o{+u#Zpx@tdCf?#Ddt(6GuTzh+WVLCL?X#F-9&al6rlgiN#=1zSQ{_KB`948477M|kcaxi^02^u;(h9$Hu^N<|E01}@Y2Aug|f>MU(Cm0<#`7>GkaF%p>QRPlZ|GI!pqx|u2oAdhq37=_p^Et_tDf5KgbpvRiJoMa2P(Pg&dz$ijQLK6{*rPz+T-*mwlAcUYo4FYnqv<h^NH=ENa87$|@#$TnwO!pb!$%gTFm|a^u$Ww#pY~6!vm||HV0=d1K`JcW#@0D!t*N|7K+^PcHZ141-zH3+FY0X&tMQOC|)1FjaKLotxO7mpVGIAgJZGZcEO%%c0E<^eo=R+AIup9EtbN@3`ubtV+T}^M4ipI6KwNAn(-KPvb_`bWktqejzVpCyk*Q`0d<$EglZU0(F6Avc$hVd+;2w`Xs+5qB3NNLB^(tw2&yLOzGk{6a-tZFQwGYN!xL>L@Elr~hPQIQ!LoX)QG7ViXZ;X*T#khl-BJrcpLGp<|Os$i}A{`MhZ5^tmL1^Jt7jxf$FfsrH{S$)CTEmqP~cCB2j06qk&sK*+moKkpN>SVClb$k!!t6ScWrh+cvYuV@if}j$uU3Zy18a$RuZ;Viw{=HoMc(C)#IYEhpNuO%$k3h!*B^aej*R$DTr^*Lo7Gg&T9?VO61&MX0;<EAv2T+uhqkBi*xU2=L6$_17zw$#Nk;bwfzO7OF8^%TID<BEB9w+VbS9GzM+k5EoSn>%+Bv0i43{d);u>f4GJjH!OAii@l^5aJveNR=&)~J5TLS;LM^}Suc4`y~aTvyNpchCJ%SFmxa8{-b1$`uNoHVT}w-QlBg#a;g<8n!d<>j#!dt6?KT*>;XU#8+GTL0{KXz$S-dLz?_P5X00kS?1#=-xvS9xwc)F3Fcx#T4_Oq%ukp^eBF`it)a_|?Lr#EbchbB^(?_}ssTM()%<oyNcjTQ%}=ALgvX%mTIJ2FmC?@E(KHkOreiul32*bAdX4YKeIXpDGh;=<x5A)&7t0(K@qow!%>Kg%wNAArt80om&r9Vy!_3Weqi7wSII=A!dLz(UhW&C)zFNxSs|@de5A&Rde6Q4>OfL1VdDoW)yh-BD@Yoj(KR*7XLv)~uPmlo<hs!Y?x$V*Au@->RN`S$<lyaao%hbvq)wrjj|K68HMq(x)yNAZ<P=}1p0VW~EBi4(;JIQ<adQZT68AmGfy;`48zpO%!HSzvR7;6jFJV;7~PQyRPan1+68$sX>XLwxRkazd<0kj|0l{^%n2dzChf~pl-{#-MxT`NS6x08664=JtX%cZ-iExfLA);DBUQ!DEY{OqQOVc3$;9^p1yGbPvoINvB5>DZ)3ez~)?O-9&?Tg$9uEh?WobASp27ND~eQ?8aEm7>jJ?2)`FC8s2*5YQ0i{9gk*wrv6W-Zz|O&>~__V#vSw`}R;8H;zTVe?LWeN{=4Xa9|F)8&pfIiroKH=u%Z!?A>&<ze)#;?U&nff@KXqYCAg(zuv%obgi{<8~C?&e$8}nezDq_OnPrf1R1labiZuhyU6{k^FV?)$-7Qm7f*+9xm~ihcZtddD_0wn3R#tK9*3uwqe&ruH(NMSh_2)Mfjpb79$^ln$dNc@C;qc!1LMM)WNFgVmIPr@;V-@Dl|Bgk4C~fF;t4}KST3=ALC{~K6=Zp88byNC2X>^pN{QP&4s<N7S3NvnYKaAGLv~=e(`>VyPQhoxjTy=Ct?lIP1}xu@CisOT4NJ)c)mdWg5nvYKwXq}Rej~F96ahMIq}{3-TCDT!>u54DzKab7I?RwRp%Ej5>lg%%)L=_nlv&)(!)=*{)k+l~=`{uz*i%qDSY5LJ7;Wp4jCw|>G|uT9!OXl7_QNDk$MYB0$K%0qJn5I*F6u+A4g_hDmvo4Lvf-(97%y_=J4}9KGCAPnG3`1Jqw&GeaCRu@$(8to=*pJ`m24y+o6L#8gogE+Ooh3N1J080I!!ZZID{LpQWDuVI}Z8X7_5|~PT-_|kVrNxGJPeGiDcc=3v(mjd*kyHuNNYOMCIYEAvF{sNoBkIls9USNrC-m0sJXs9w!~LH$U_!oub8Qt^wkbn^2N>+9O$&89~1KO`uuar7|HuzJeym`J(e?u*gV-4ZfoL)3Ei}iF?QtaLsrTA&jcvO5#Px;tDF@?<k7u%4rSAmi_Pp={lsz+4a*~u8%Ea!{lx)_Slm=d`r+{loe9jwK@#yi(UzBB7#h+^=ldaYg<0dNi?S}m<_VSr?3_x|N6`2De6@4#g^4f*`8Usd6DJ&0c#Qt(*Tp+T$DICHQ@g;;fNSPL<zHIt!S`RbYN6=%3e*TuzAo`zt(w_;pq(&QTgq!;E)Xib!*Rm=`1uQ?=4i}I??8BVzY9}a33c?g)!moZV|_g-QWsg0F-{{^=;8K4EwrZosmmiB=(SkJK*`ELmZyCq(*Ir3?aF~^@Ya4p%goRwX`JvzXL||l0=t`r3@hN$Y|9fHCF(rnvqR_vyzezjPrLQgcA_W?jxo2ltbk;HvH^;EbFldU8z`97;37J*$v6}Rz7r?co^HZ>Ei~T039yWMy>cU?g1^~gW*?Hc#18WH5~d^T!b0Vl<H!2d3NwEYQcFNe`v?VWf##qs;ar#FSXHshA?c$7#UIyBa{#zz@OQv#Y{+K=vOxfrb1-)%9ZD;4W4UBu64b}Fp(tg@VDdx+HEXWOeATK(_9Z$d{_}~{ziw3lUgK!3|Ns*<dC6`j3zPFEwq*zpo@eoA7dR)J7OqMRJLY3OJ9#6BhG_1i+2z<R8YY!y#QAYeR;Cp(jDU6m9>M6E$z;!)EHMMpjsP&1tej{$SwMd=XMixZ-=T?ff?+WSLs;v(Fc4{O5n0fE{s&CiQkVlIYA511ZAc1U$6G#I$IG=0t4BYk+3wNJKcaPokEX1nK;1~bb&%K=SSD&H^{ux8X1Ix?ltebKmo<=C(^AT{Y)IW>#(UY<iL~@y-!JpRQk%mSAyet0V!{C<JEnkK5S8@FwSxWXR(5PW#1^4=udtnDJ?+8zw6=wChjQjooG8?Y<e154mMO)HSXJUxl#gbOvZ@raH_ijLsXH9oDl%uj3BVDeOwl?uv`?rWqlI???1^ZAr3&2H*sPE#Pd_dkc>%8YfR-DU51r+jT$@E2*>UWbWzdZ5BgTGj8+-}^@?{jJ@g6YMk?3>Dkuq{S6E+nexbw@W{PK&7N4QJJo==29-Xvu!e4yRYOE1>SK*mak3}b^b6b*XMFOpSjD-+EHn(zGL8SC0$USWTVvs`Vrb0XggI8r2SUq0Qv;5yN(db<akoHlK4mtQbp)98Z9(^N&w7CK5eXqDz@C1<2P?UcxswWEmA}Vs89;|DVP%nyp5$p$CTZz?bMLDoG_0=uy(aei@>_u2J;H|M*RVCqKpvEib0^LkOMgiuA&Se{M4PbX2R?R)}mzk|UC>RH5z5avNJeALn!4O{JP6Dv8)5_z~r0cfCHF2+ki)SS_KuaxcO6#0V&X%TZ_XgKrUmXkRkv{UtOMAf9b0ty$%SHjTW&}=ycx~RJ60L*a0wXza7hU)%j^;8<Yu9PG{XgzG50qK0f3aNT@1Q;v!#Og0)MYL(toKv;HASdzAxC4ztep%5QXOh(8kT3M(EO<%7&WrgYH}U=jpIO~2zLx4nph>9xlWWgRr@v(8m`B&>W@>K2t%ha&xi#gl(oYI25E1MfA(0jg3f$WERtL*2b_L-GG%oOYz1|vBPe%~7M=GEYQH*Eeb2yE2~kbH40bJLr!OWY1h%d*0#nfpv*5}D&y74QVe70igMtA9gx-U95AJymbv9z)u_9S`Zsp;$$jJV`pSIl?<rpHjjY?0UrL1gXKmhzc<a>ybrh3eFshwN0hJLA5X*4^LX7=nUYb}8WIbiim@hOiz_LP=)A|&}YV;zD5v^{0tGX5!-qLm$c{&!{Lg~e0pcQoz{*vWk8$8b4O(noGJBa^ADglaTGjFD8{&gElNT5G5A114E~KVfH&9%}?2x!039h(d$cCxxK@jXWt1ik<TrSQJ5#_P~VYxtnFS>H&OS%!RPebbdZk;na7}OF%Vyhj|K}>oA5~0V@vc)K;JUGfv@<6O#ixEHz0L^=7>lw>M(5<o6a!VsdGuU3{nYaSEnRG@6w&oSZF|Zxtk-jU<|Am21U3{^gQn>tJCUA575vBPl|vpz3DJDIp9CRI>t_q;wxl(6B~r0AHEl3NN_Ak6fTD!!nz?e-6sDci$tBJ<NI!P3yb(s}=EGeDqIRWDKI8)97EQ4tm6F@)lazJ0rh$A|hE(q!nIpRXmJA`~lGc;sF<WI~HJaCZ-n}g*+Ta8wB2}!|LwbovrQ$kxO)U<N{Qdv!o+gxee}lfV9h|&>O+oR|GL+xUf^cQX3P`1CHeQBUo}etyZaa@57>?_jcA>EhjVeezscaD>fsr{n$ak_xoG)#5dZ~<-dMxumAe^x;FkV+y9f&mK;Z|&&T>?NiPl)9nV{U2B|uP$}I*+K?G8X=FzZ3+elo|Q2*Dde?rvbYFe%^!iPekF#jK8{Qj`c?IaTN8q~!GwHne)Qft1R5WS$2MWv2i``W(AzVmXDzO(jrz3;zbQT-b3PhE`HHK3h!*7;b*^+NsLBLJ@ZI)=i}+jzFH)Ai+blQV^TtBAZH=u1PNW~Nph9uyG4v0cA1Aw*<c0QKK98L*JSM2HX{=Uvrk7hzbTLkt+En(YD&7hPi%f=0@u_)+x;S7U`1F3Y5u-^rwGYEJ@K<@mrMF9vr81@nOtEDyMHu$X{iSg@dl2g|Wppn>H0U}>Ceu+b4PaACp)FhHmP^8vTe;DZ^g1RTf!H5k$_gu>yO+FGgd+w4mk%5|4Bqr6utaaff+k%;m>9?i5NRN_8NtCA8G+It|<DIzK;sZvS=MIk{w6zWMKDXpKP^-5&JiIMIEo@S3_BdBQ{LMLQzp!QC$PyPK~zwW(SZ7%Ki=S}xw??%0m`W9>Z+cwxQ)9}W{xqQ4OINRs!nlE$Pu+jcYjdloEO{*kJ`)+vn>wUeegpWh@!rF8C?5#d~|HE%wuTCkgU;oV-rPcnl@hKgCN$5#zqhjW~;B8~up#L@;{mZ`x=>I63cZQ6Uc_#;jtB3pBmO&<^7IXQ)QSW?w9nag(IkxuK8<f)6`Gd2H<8%LQ>*s!LWjWe8qbXOObEE7slW)I0EK^Go4hdb46^1yOjar3&vU(R{E$3><>@rK|*hwj!mwLG_|6Pn!x;!ZoFo}H7__7JUp^Hfb$w-ntb(sPrgV18@*_+U$f&mZcfvI?&R0L%ecdJNStL3T1f|vwtXreismXl+7l@a3EK2qOb%;ReV)FYjzIi1kBRG8&mDa`qqVr3*>u+BP{kZ9Qd9l<UQ_2z6cM|#r|Q|&v&ycOMqa>sa5jdYJ#uRGQ|l=8hgpCYHGF`aM^!n_zkuEq;X=4*mR9#bBKr9@{FJ2t=cqu1}RwSxy62Wj2IVA#k(b?u@IdNNtO3KTdO{hB}f^ZD32`&H-OqY}feX_Ne7CtDa78-Wq;B5{dY)X|M)4&1<LnJkS+<l13C<6#%PaabBDC!JDl)xe^$Bv3<1pk<M0c%k8wVf=iuwffuhQ~5kgM<+S6o9bmtamC{y60NBBPm9YYRn?ojN~gsG-zZx~+44;DS-2lUm@6>9mY*JF%mPn5jZ-SwB#(SfQQF?%gy*sX@(<5Tn`gjqA!`M6vf6pY^!mxyt#PlPmMs<c+u{VvqL#TguV0^XY0NybRxFq9%L!G_1a|=qtg_*G)=v3hMU?$RB-&h&(<xcYCyrXOhy)lX9b7&Wo~+W@|J#*O@ZIz5W@byxxQ1DYL@ml>KDcF_Qh+dp`g+~fVpN(!ox5{LC2OUGSge68d!AX!qZ~Y#?RYkv2sP%OX?2orgq+<iXxr^}fO~emb))@Pe`EJS{#GZxUt3ZS2SiRLR7ZD5_FS79V^g=y`|z-^xnk6au<2~v$B(GZ$=aMAXY>Ewbvrl8Bj+sW5Tie0JojO`-bG>t{l`jO%A$TBPNe)oh6x%5&Cp<3*=6g$9}Wqz8a~)Bm~i%r`w+dp<ZMb`tzlewFKU!&!5!}%!&W#H?qL^<6U&P_V+CY_;IEX*?SH<sbxLVBoBGwl6N5MpM8851luG&*WGA(4pS=%PJnHpAiM?x0>D&32zWq>g&e<e;7y!{F0`)O&yV~&P_;HnPE8Xh!X@6V22{HFnkJ~o=Qf%w<^lI}4;RviO=2~0ds;b&rJlm>P8YzWA(sOcarS8xY_DUjJNh4KAP_7`+P8n{jek2xovDPiM^COiYC6GrcAQ}Y`G1U<z1*2wTV<rTZbSjksbv6lt-T^THY6-$J{Z0^+qMHOUU7|%~I+Lw{nQR0Ut$08@z{<L@)pzNEZg61UBZP<pE+U$vF(E`?NEiTuZnn;7=&vX#p)s%6-ZEhY)S2Ad$LV>50ybuHCR&c>3}-|8dyPcWc-ArrMTP<e3K7?}vJ0pp_7*uSpWovh^>K^YBufv8wyVXm%|l6X>JZEQ^@e4B-JA|5)Zu)|btmT#Xl0gVnWi@Io_4crp0J3(Nu7e__T+{SdOZCqOj+LZ%F`tkt$?JLN+4@96LI4~k>p#qw8`CPBbGK}d=Fb-G-a#NWtuu<^OE#j;yep4Ni7Kf)(U6+zjf;ke$#2KRb6;mx0q7-wf=T#5(QM~anWQwXGy5*+Fa?WJuQaTv-U6P`49g1&4#Ia|DDhIe7;FM+uS(zKYl**<Fj3t$F2W#_ltHY=Ywgq^&{v1J07nrSu?(p^(Bks!y2*b#$qZ5o<XQ28H*(av;d<p02~^R2;|{-Fcgbsc^t?e#DNIaNsmN`5kpj*LMn)69B@Dp1qKFW1Rw|q0C@Dr^OEH&NV||B&ZprzI$*#<Nz2Ex-J2V|sBBIq20;*OVp;85z^n1MgpmT^N#10F9qzO$I_a_2p1uZj^+P~wUFBj{0a&Z0D_`;KBXCVt;UGdd9@G>Dsdm6Ogd}P}aO`C1dax$HQ!<=z1oNeZ4;Z#(9&4Pp%2g;>KkDnLdHxekJNo=0_Mq*hG!mF%Yd#O%^Tk(lpI?^UKykUp?eG=-6g4~jD9+Vqb*2$rVyA1)7~LB3loxnAwTc1=kb=#@(~-qK9t^U0xwvWJ-5*?<fsfTPU9PJ6-CMa=+yFt&alX$oTlT)Ojtp%-BxLT|Ibhj@9@gMYgF4DQpTMYW_7%*&iafj}PUV{{+S&+~%c8$P)9vD5raNqxAn8j?$(D;41j^E+h!2~^hTgOkkOG6#x?ixlp>iEEVh0q6rCkA6Y{9F+^`4{hf%eG@4$%!B|02;iWTv5k$QTLMf=`9!M>+HEtVey+C5|jGRuoTKfYC*uGY(AFJAOV}ebB=VajCr_#FQdq#N)vz82%UHNwS@h4I@Y*6}>z&FLh(%d^y1|7|M7yhLU-ze4WYb5CN=tic`7`mc_FFKZRbxZCy_L6A0l(eFCSQlzqo?PfUM}={nGJZ7fZ^%4Ra0&auSe@LmPZ#RZ@`>6@HzJR`78F<=5~myNKpxiorx86ofGA%CBUFi5Qk$JfV1enc;b$F+4`5L3c5sFkBZMRrYdbj4yiqI#byej-|WEn>Y8Z=WM|0&u_T?8ml`_Pd6k7k?9Tfq|LcFDb6_yC=C@Be{^1))EGr!yW68YEgf7!G0wMbuz%){wFK;jK_CltF)!7Yu@PU9?`G7w#BWgW#eB6Z@61bsi9mbFqxpq4(>q1IZ*S2&5n2pObp$v-9gejlO5Uy5gW6R%!+VGL9E?Nt%IkXqaq4N(s>4t=gzur^<$9Yicd$*rVQv(dl<98&(OrwqBIP|$-7cA3IuR|WR)q+8AXBo^NM!-D#v1)2U!LdN(}{WR!qIX`&Di^`YXR4b&8y02WF{Zvnnmq;r>yXRRGX&MaBin9}CW?SK=_loC;Mq)SD5{w4n50)WU8cuZ|N0SbBbND1l}=q<6EFud!S>Mniqeunk)5xp?y=U@&`FGC6`@Fu}x~zoCllVO%MAoOJAhf9)(8xZP*Y_~68j3@j7VH@RDkLKT*NmdI!;{$<f1ozzklxdN|P79jhzDz9_U?wVl_@hlaYDZ%4})G-unbn5}AY>#7oKjq)^*7BIK^nQMQ!8d*$3ZaOrT&K+Dcqw_6$wWwr3%)U!a=y`URma!7O@29e5%*ci4HKQ~*#%K>gzGf85^=c+E)bHA0o>1(o}*j?8MQq<oc`N3^<}v=fh2`I%$tp%!C?kTArav%QPR^k6|e8I{IU?~nk=l(SiLX~taMsg_POWX`hpNLh@UqZVL{FIUEo2K$n?QKRhE129MspD=yAw=Zipgzx@9tvcKUdDr?v{n7_PZadOsm1^mIH8CMKa8G;h&#gN3)!nFBQjK1BkD9uP$Xmav)LI|S#`sToR&m%CN<%D|8Vj(%zA#?^0o9NL^_WV+0UY;yZvLA%uZf?pd0Vj+7+3L}F;xD8B;cUj$Bt0kOUUf1x&2q#Kcg#>X$Z6ex-+rrqm(MsU+Iu<}~RT&Xx4!lFY0oSFDIZ-9p{;*ycUF%gW8!?RTss-{w)L=QMVW}G^aA<-evqH5fGh44xRh)^{!07)H<oJ%&^pM^OdEsM|z)*$XWe#AxI5*Ne;8FF|DQ5nwBeHw6>!+Zlpx$h8ls~88fk$9~S-yOYucFg}#A92gFLB7fS2&3VnTNes{1dF=n-!zbb!gY38{iT;Aj!Af9e0))?zK&jeAR3&9j8txd4eEHIfi^d=20Yyq&Uk`a*%Bt8v;xvTpH(lNP5HgpLOt1(*{`lSmreUA`Xj^-oM0kl7|8neGpYb7cl~Y_Qn5OqiEs9*;AIlXt;su(I0XLMek}W6tiFmr3aIDG`|2^<Sv15gVI?ktg2)itE6!l_@HEYFAm{67^lez&KwH>%@c#{mRJXi<FH7dqJdL&6Cyu`3iZC~9Hn6Ot($?C-F3I3_lB={VsN-&C7so@=%Nc=%2AG0a>(Tw8o}AH{D2o7%wJ()F|`m;d|mQ*r@!;G@f=A7E$mu`6&bJMV1*Aqi*<+X(i=<6L~4wFGg4~|(rsK8w`JdBdJ33$>E^d?c^yTF^b`mXZzv}7k?7Iu6hxe`PQUt8C$F;r$?zAGB<NXjPP}{#4U`euke2QGhW<{|9K?n-Ti*KqH!QpO%-kS=L|)Ks1&RsjMTBkMb4aomf*5CqqK05j_*5Xcduk<l_FGlWAc)_`FAfxQ<$J<=86-QEG>~Z}{pDdja_vutKKfMnHA@mapZvpHRQgRiQ&hrDH9<zhit8FlbYyU6IMO*=oeYTNrz=OYj|>yoSyl#9RJIZKEmez-n6YR+9U4QC*w?33it%#MdQmx06)DAPL5TfAA^FO6Xjm)GwFB|5zAo`yc!$mq&118ggyY(SHm9SVn!jH)i@}XIm51kq;Qly*PrGRCm1R2gh3a=rdo5<Q`8uf8)^ZA2*^$Tp|F9CmYi;&6i-JKl3B9q5Q-miM4^;~jB^{qO<U|o~Xd={Kt)w&$lM2Q|XU!C{5fKsxUAuN)c(yAmd|bw+6-45uk31Y4)1_OfWid9_27O>Y255`tfm6)xpbXpSv$lhaI`7*7OPcig+2bC2+12kwHPthMI^MznVBI3DlT#4fUfi-7TT@OA_FV!u6oMwF7_|dW`E!qJyS=?x_yApO{X!*Qj%_vfylQX^j<+k1D6tHS$01Ua2!Z`KERZ;yY~|3TQki`SW@&thHuu|COoQ+RfkFaHWGJvJ!z)TC^|np4*fE63L_z1w5lxddv~aIM9PJmk1`Rw;1P<y16PuqBUMARiz-xjRvaB4sSb>QR$kppz7J$+n;l#l}7{(VEt(vxXTx{<BP(=k#w`{7)V$j8|nzX@s?;Y`6smDyO5DS~xBNG|@E?l$c{PM|c)q0^HTNj;V%1?*OdYbU|z4(klo@B_6SqqG{?YJq0@GaO7%VRw$IQ9LF4`Yq8RW0ygZfFq2KjX9n4eDxEe{%P`4P7S_TeKqcUlH&H0E$m!sTkkx5#fuL!X)uz6;+<en%5W`oBD1HYE1-|1CI4gcQpgN`1hli>hEkjJ2?6Pl1Q*aN`SG1WYz9?S3<rmtwmMlYtXG;3GELz4~|qTSqCIlJ@_=F|1JN9@Z40#Zir<(zUb}_0-TJs{f9S+BtrC2v4V1FalouX7Y8CWqRpxl`xHl&V8|HOGDTW~5A<w(fSEtg6O^N;k+>DZshG11_6_`mAWpExLo`=2Ef{_I6Thl!9f_sUfSET4ak3iqCtx3*1>w#qwt^=sapDX`1Q6b$oHaN<ufx13wrou$SxQ15#ttIF${5<D%fvG^D?s5&D_)|=k9{3cA3#93C1rTqfK$z@4CXlmjN6nn@Z43614ykP){jq`F6tpsurkPf4F0^D3B}5oVeAuekG$hW4XIwiHUi7VxjhwNZOs1X^8IDKV4V>>P_{?FMTwcdEpllTYzlJ4x%T0MFcfL`hMmMcFcp{boCvmQb*scKo`AFlIpjQsB@v)N+w<h6^~UPUBnm&GX37k1g^!XzQVRg`0sZq_cQLz4)B7{TgvnG8LRPT+@8wGJyG5yS54B3p914F$?RxTeP^1EW5-@r2(*dmTBbx&9W{}HKxDmwWM+*m(+ORVd8hoGrLkSK}%Vs^C38bLSmp<F;A<^9#QZW5tZ|GhWWUapnWC}LDh0M@v%%wpu3xT5D4RjNdq!tYJ{zTkvlUakiV6^x#@jLI5t9i;PKbp-D`k02ReUO|7YTz<P)gRj*22p5II0#`ugGEA}W1?mn3Mu?Z!jvIfcUM;%XxEM-|7Qd_>BbN0+GMcEpBjs42!?4I@thd`n8x0x|2O)KX5Mth9k7hai);<pz`?oJgPX}xoYLCk6T^yh;z>;cIu}TD55b?$F1rt+yJL4WiClt=^@v=f2s+fD_Jb|*bsT*+@YQt0EGVI%d_&K!Bz6aCJiUZ@KGj0fQjc49auivfa`cGDRwf<|QD3o8reuTzBJ|E$9Gmy-3YfJDZ2JXs6-{_lUVPfanC%r0bK|-F(a%kFOMl7sx;U}?;O4)fN7TnVnckiZZ%&pD1~vrk#WOjSZ<1U>vlgF&XV83Xc+-B?3lV3$80x97F@1dtjg70xPH}e-u}&?adqOWqoxzK^rRrplZG<@q=A3FdP=fjkTI!qhdv@KDL`kG9oFbQ!6JVeMJVj1CW9vxRyAPoG%D^*_D$cHl?ABtFvSonQx1bbfW~_~u$aVp}qz8dfgq7lO*o-?bcI(()?V4@x?(U&Wz3PQ}jX(E?kYGqL-J!0WN?hGgmb0m6o&s7*eM8u^o<SunPD(zUsYmX5yUzN|;r(ImDR)nw7nA^ruJ*RT&NM1w!CA{ah=VI1&uNFLZssKvHy>>HZF*V2!aR{5h=XOyL5MCx3zPaPPA*Cj(rmxmwiEhx3~*E8SfJ?@mwn$QIz#b)*SxjQ%36OfMDMnIVfc1D5TiabUQi7#hBMp)>_YQVoVRqniWf#H@(ZmGfZ<;WFy*M7TI>uiHcl-<e^$X5H83Jjgc!-rMMCmyT!fzEA`fyVz#`N;4(<8MM-e4PNLZMXg4(aR1XfG?p-n~j(Z!^~P*peyx%E2P32ItKKPky-Ap6@Zuy%ODQUVn~{d|V{UFbonoG>o|n~D@ZsRxUw3fn+ajZJ%1+RNaC()?VF(x_&Tq7`w`;;L{IGq2ZFSgjH~QW3ftHZOw-<=RCm+eV}f1fPw+>^)7S6J#;fu{p>Ug&AW^2Vd2;gj7w)=>l+B8ZQpE3kB#E`k3xafVlcl-onUlhHrG+IWl9u|A!iOB~49UYH*S;Ka3_g^Hue7VeSDX9EkX>p)Ie4PSIV8_3n==N2$fYi9Ggr$cMMrzvaIQM<4xordL2?{r<_`E0Yt{KR&vd{5T3N68D+5oa`NKY*fF0v`R>owG>bslG;JEu@~<cByaG<v^H`!q|sP}EOKvU*eNED`>Ko=URkfd6#z_0dqIvE*-(~Thar7Ht$B2t;6gHY8G|Ic-_8B)6_~;lEFwo@w?4u0*mkzlit%DFm58P&w(~#H^AGcMPin|v$KaD0ZKo-Bw(f3Enk0ARi$!~)owepD%Z{(9N?+R){NcL!2N7axa|DE2jU>H8#Rk~nO^aWui^PsClTZkN{4dcAiWt+Rme*IMbjBoYYu+rrq`-SX><(P5o=|xbKuh_T4EO&#qv)z{x#8K$i153^R_m@h*-wazJ;G&3Kph;&RrEnkn7yLr!_j2{|9?o;mmj6t6^zi|?a%B6%v%_zw9oh5=vRH<Lk7)frOhXss%FJ42aGVj11Zr_BmM{UAz^=ZqTiBifi$}BOll#G1}_D^m(S<wRLpJwXg|IO;s}?HoW;*y;C=YjzUd0LTJ=H7sYm#7ka8uL2M98)U78cRqb{d!?GWN58cCfF483V^Ggy_&JBA)9M{f`BZnqP#i~Wnd9n?mI7=RmV0Tb4za%IJXn3VYEy%&=l=XCImmns_oOAScpoj%<uS|wZH;WJbw*;IL_&GMlRmj9Sz578Rye!ppDxD)wUKAYhFsmd&mvo{p}V=oH1z+r@=I05`q$8GUzUmIBHeVjGnE@r|%AP?{byskmkMP+#;0F+HHOzD)@?>BM5W%7w&7*=o!*>ts=v?T4FxD-483X&4e74ol-f~<2Dr&qn&T4EGQ4@P!cCt?+*fWUYWz^Z88`ozBf@0pvfM|6g0F6>tcl&>x;`ZmU7@Mtolh^)voCOJ;ZCbgT3UoHG|c@Bld*=+Aq^Qan1D?$TW!${<|4p`NoAl|p0IT@g9XEz-;^f-+N9V_rYHeHeg;mEjOHc?R`8vIM^qO@emn|-tdN|UrhxQN=sE!3WhzgU`;w5XYVX+n7=nn!D-=QtSkFra$r+I5|cgI-NG=IE^d<k=bouzGU(29~}B?U7<GEQ%j1BSedx&qV-_LrE@!P1%2_^m<jf-W}Is4mZm2Uz+4&=Im8v*CszmRou5fBSI=WEjuKe2Qd6rUbzGw_bKd~&gmZW5n2<uhX_H{%!K%F-_1yvgKl%ktyR;>bbYkQNOUnH(~J>Rb~(p{7K;3A2r@)+ycM0?3JGX2ENS<pz<H!>&z9A5q5TfxDJRxDV*O{FIq>`TJnVbPAd38(el3knUXI4h9^upLhJjE|dKmbBie>M<I87g!u<%*4cTs>bgAQRwGc$=FlvqPcgo<BX6h#h;M&?pi5U8d^gea144!DIbGhB;(fM16foPN>0PGHFJuArvmNoxkx?p9(~i1zI*{Off)F)d$i93^=>#<_mYjG}e9Lc7unWa2O-i_Dg$xOBU-NrfRPsbv$}XUeVb5KzNA?+ni{BWw|2psUJ(s3?`7nh_(WoivPp)Tsf%ODMO7hT+T0qss|pW!@4GLBzFe5xbjl+?V106(Mg{4AUOJX)(Z%*yln3_Fj2FXbV$*bFF-n#*ug{!3SD|`~aMM5BAB5cA&Shx9SZUAB_Gv3prZBx+r7aLN#hk`4~fOZpK`9RgN)5aUklGU34jtZ_^_aBH(AG|Nb5BXZ*oBta9AFbtcSAR*S~Ds=#m|Q@@S~LS{N%Ey?_m(t*cy!oA$RgQo4DKtIpHgMg#*5}_^$m2#qdJ^bkO**Pc7smP+>hSG{5n&gAm6!)i;c?mC~W4P>XW2@b^nZLk}=($tu*}DV$EzDh^bZyzpj%-x{D{dZJv5jOU&zA(Tr?it$v!9|tx`W5b+ODoO7^HB68iYjy6#t9l)}z=@d;M}HxIgx}6wf#pjWhLUUN)H2wd|DhOFR%@@$5c9NWQ-TVzt)pz7+_tJ}8p9+b2<EX)j_(5$^>3!b?y$y5yWb0#0xO_G1?SMMWf?1H>m~oPsx*9f%&aw{@A|(+6TXtG4G`L1skQYHrAiB_j!Q+i&!4$X&Zu`~-EDnjDcDs)K?W(fk#@f-P8O8*SX?K@Nhh!~1$<_kJVAY<yp|YVaM2awh3*n8zsC{wA+L#W>s2!UQieH?lg2M$_A`=RqNB&$@TQMd-Rjk#gd><K$#6a5NUzJP7Rr1A>+u-&4dNphXGo!aQ(FR(Vx1iCJud4Re_~5W`4Plu-Rhu9S>wGw79n4jr`Px;7)62Kto*%%(vn@3f0g%}juagu4^E`AC(yINTe5Hz72{wHQaPPCN^9ZY$!AkAD7}?RtKz5LeQ?c>ScCaG<;5NRLI|>gX`U6J>{9BYH&}2VJ;)pNPEZB)QEbDL<7SNv_~E0!iR7FPrg5aZrLTvbtZ~5JHe1Ih~T$OJYPa6aN>WL_D@mq{Eb$*$s|LK$0eQ*i;@N4Ug9oTij>k)`SnI#PwK%7Q-RH!;pDTi(4pnBCb9ixJY54oJmke(&|)~^bi&rwnZ~|0QQpHO)n;9nFsPTDe@|IC!?%~?y2EuNhsRm&7_7#4gNLYRZ5&K+_{)EC~V)g-(`7^t#^JGw+uH`L{%D&w8^tjhQp4b|Kq)?VqU|pHNI4McDBv}WNN9eE;_7`d3qYGVTU{A$CT1AOn63!S;6Jb*i4DGE@L(YAAJ`tVpuz8&?`h)%SoWROAxCD51~%jpt$6;*c_6|`c1=_A&I{HX_}gpAOJkKkF+LO-1+r>^VT`H0NisW3I)VPeS!%h%kgEWLAY}E%S50k1)>0E6t<1%f9b5krN65It52gIVzl5U@tt=W$tTlrI_)u_Ua@u%Ew8>*#zA}I5*xi&F586|iq$N|_if@3|3WZr(3@=i6^IlSxUYnvQl{y_wkY`WI6Yns$S^vvvevh@D!QU-;dcNN4$Cm=9Hf&~O<$r#wj;y)N7`E|7XTxT&Ead947qK*#%Nbsw(-Oj<JQq~fhzM1s4@TnY!o64RE1sOPe$FAM%-Z+$l0X+eH|64a%J|7HHl$yK2Dz&T>`ETmfad)Z_se=?L3rE1xW23o|RQt3j@hr?Y<U<J8ex%ca<GF2lpca26TWDjG)YJ0@!cDtQNtLzVr5ndMwG(=!jRGC!7S}+wHKFB$?PaK+V8R=C)tLF3t_+O45v-Jni{SZ_7{n=i9brQ&zb`)xd0dz0u8uoh2s9qLu8#xC#O#%N6$c3FU~hhB2X9iUAF0(CUSIDcv|Qii@SNkG3G#%7xMx_7J;Fc++FV^O(Ga=X=2PjRTr~{A%?)_;(?e5bkDoJ>O0*7^Uuow^0m#_Hs00O7!(YlYJ>~vF`rI^IV*xfzBkLkz+PBkBT@WjDtF=Rgtg}Ve7Bx?*hUI#YTR!?GJupw7fAa@?SEL-PaN*huU^LM-sD)-FKw-64a|T$BN$|#lphBeqbYesIWFPai$m&LeSaH0XoFn6WYl*_VC$L5bbQBDf%P#(o?kTGgxKWASdl8n%%KdF?;?VGL|_FX`Z?m3{o<UL@3FvmBW_cbHsBT4b4~VE2;$P&{ed9{r1E^WtBasoZYO*Oy&4g$#4`r^}VRp3IZ8?Dn%`eix{I0nt)=>3iW7cEoqave-246<Co-NUp%VYas+QJN5mgdZ;IP3AKdVtN$Mzc;hB<b$CSjf%7{}nQ+UN&;GUljP>Fo}?`Mpy^F%{$gBnr#xRq?xF9?fF1PZDzU<r_%9_L|$bM_iYijY)v2w-3}NCiQ#ctMyxABtnacr3ZRmET2u$9W{pzR5cu%GsDPxTNae+=_x&4k=qRV@(K6G(!Aa*V4l~uFj?gnU18+Ds`}HO{LhXeY(<Jtd=2HQN?SBqCre*oEMs(5@l~M2;^3pY6WiVm~!eh*8657P?bPZ%EpOMoP;GawE_Zb!PqM?!~M8fSSf3s=GPE+RcTWCsy~pNr(yrrK<+$t1vdaR#E#d0ZbdDcAruKuM=kMDj^@Pfgaj%>CKM9L2E%AytI|o$l(F9NysvmiTi`tfRSXHC@(c*}OyK#<$piOk81pOi*0p)AvHXA+3SNhb@8hI4H`3sQ0?TNPrr)T9X`LdRNz`m2hxF82-bJvnaSO+ccEIZnAQS(FygJPSQNUfr&Q1m$kgc8zQR{f{wWBGIgw_kw#4Xth>Nreu^dyiNHpqBdcU)~pkX&64XSB2~_&Yc^o7|^_g-=^8SM!GeUKn)mX@T!Oy9AaC0JHoo=H6N~VrDy8)|Ap%8dZz=@K`xFaP4~%>qg8q?{st)Dk`S}x0pd-hmVVcG)c4GMc)zR51Hcc=%wzL?M6dmliO6GkUP5s`io*p{izEsVXwyfE)q*M=(>-l8nkGcu7SaUBUy}I=RCxJCE-Kcam;?2pS?l1Bbn_^O%BS~*!R%sRK~i0_DYG4iW|w(@i6yOK^bYz3c@GVJzt6pjVGK-%zIA9?3IuHB2NWG+=7hh8L_0{fZ(#x+xsSIm{CC7I?7$Gtd=)P<Q8}op9m-l#zIirmNMEjTuhOv_-Iy>Yr<QQ^d?*R#>uyir{!?_D(#7r;qi^afB=&H1$-m?5OOb+!mPSD>@t@60o0R|Z+W3XrztiQI$1X)ttJ`d&&gdefgZeuOWztRPX0%1U(&Oi5j@OGMBk)bI+$h}dd_Kh%}S6ve>D9uq(*8G#m8A?;M~)+<S(ycV9B)*+E2RfhiWVhrU7&M$|TnpD{cUEAJD`VJ04c*w)452g@z48V6`FYR)>`uEw@6qj77Sa2DMNPUV59@ddY7@`?ISAr^KzSF6540Adk=TY)XT2@dH969pFFCl~?~voi#>{%Qt2_KG7nZzP5AXHD;62<j_$EN!S&d=X;8iWI4}{vcXCiM-nAKdFx92z%Mo&a|F(hPT;s%r4HflwMw>XRf$JQFbDIQMri<c1Jywe0&kc#EdkOTz0W)_T5dgiVBh5tnh}?KE)Lf0@nPg;JoJa_tmzii6Tx1cuH}yl1ck^%1CP_WHAod}Q3K-LYhxc6V@f>TvqMr^v&lXq??upqJC>5oa9(c*)4l?c-o3u+%~b68Bt*U-=T+U4*J2C?=ly|N0jl}iwY2AN3M7N*^YgG`hdamqn!ljn&zod34$E0F#z~~?IU3x1Q-H~@r#5Rj{(j(kyQDKPK8}%<MS`tZK2j^GkSq#&nfjIWA?r(giOg%1ut=ojLN}o*ERTDQP>jJYb`A?ilD@@IRT|Wy!vE2{`_Q7UTs2G*#LVYsaX@g<#iSis)r;rQZkLv^=Vkd$=z^jz7>l#G+Tb=bxl}*wVG^r;F)+)PGqe&^qA#eFrpBq)k^~D>oPN@BhJ})QOLVsquYt#>yOKF9HgNqfKn1+y>K+_DhxR4riA10ozr_C~SH<w1QS<A21p)DecZB~t8UEUBPc;sYM^+j%jy&*A!|acn8r~kd1!BqMn#N9{0i4wf>6bCuR3AB){+zSm|C4Ndzj_zS0YzudWxjlOc7OYb07IFhmziutlLj+Mm6^3ijMMZi!q1sub|k}gEu@7nKC6v!o6UV}cHD@scgB%6J5I@NKBBP69K}ps<wrBy?>fW9SB1lR?l63R^{X*5vx}l_ns88P^Sef|YtVvjw=&8?31Z6!)j6x@TPQLyQz+Ich40q1u+u&5tttejy&TgPKiVB;k7QD{JCn5FmjDZ9W8%&jR@{yBBN|Mg`KqwkAwd{KkL}mL4HofcI@;=VDoHzp4ev^pK017*9dE%6k}ytCuDO>3BPh5M;ry0K*x;w^6crbZE>mLM*XS4j?fcfnjJC&^k<I8^NC)^;fLJ%QkrWd>gh4inrOQLbvlx=?vN--k?4i<RNP+vHjRczIBiKrVYf^2}kt{dgkqFO7+&OWoChMV=pS20I`;YYIG;ho$bP|e%73#mF9ktW)YK!tXrn{>Z_p~8@A$?%f&n6l)wCRu6HlsMT3ZDnWhEt?vqCzqF)xO5}fZWgS8+X{{E9u|B%*0;bwq^G;4QX|+)|}!P;q=cC(7`+$?_ZT|ftMB6ADfFh*Qc|jF?SRd&U+9iMzB_+fDTH320_CqF>V^z6P(OmWgc?gho=R`81V6e<K#t`C6-8Wx|5}<vZEEA068vW2?@3!lu5{GVK*{^S{qmK%AUeQy<yfVlvw!IQWm5OjNL@R6i|g;!Zg!rPL|Lt5vv@=!Ar`-DB;pzTpY!Zh-``q;8S(W4$U`%w9wU<Wlzn{E(0TwEY(v}BvM2Lt!PK;BwpP(L2lmBZHMx1G>axP{7UiDwDEWsipxs#vLmS^@DSY5(cgH8w50>x!Fwgi&u+vuS(`Ho-#<5AO#jTp3d_uL`&jFeUrq1Oj-RmNm%Vv6&z8(9$5>Iyx6i}w&_eew&@}^}h|mEIwx#Hq9AM?uj@>yC+I33<m2oUypMlgpSTaEQu3d%Ed`|1fIjNVT(tsFcM$0A-$X{Tz{p^0aF{HIRweZ-804H-CA8iDgDu9C?8oO6UlA6gt298k+VwX(T-Uy6{k;Y8EwU#37&P?Mb2MaBHJnmJ#)9f<P^lDRjlpF~Rj-zu2lEXx4q1#hZZ8~)(hpPdL%=wV3=fZ|lw5WCd<hFHZ<|V?wg4=0;P?BLV%`yU0oYAW=y0-It`5ZB4aYE>$05#}P9VSvzZ-xCFsk;{G^oZLT&nLfbP|6_K=<$nLP3f{D)2U1Gv%=GJXIGsXxK|6(+-I`Rb`_BGqrxG`J`f(bEUMy(`Xdx#)=6=xtGy#1S+_*9U1y661a8Ive}jJm5r<J`*~$C**gG0XphhN)bV!BR1I6zg#*V9L)Uy!zg;*bqQK}od?hC^G2M8pbfM@xVl$>+ux1BL8Eb6~>_j^E)(k1%gZTMSkf@fPoZSfttcmZ%M2$qp2+Zw_u0$<&>%N@Ea^9PdEOqZ`y<EVi#vpb<{&6;@ml2Ge^EXT#_6xx9bGa|*hTAJP0iu|=MOnpz)VjKaU3*)aC9Bh4Sp`2c%-mcab0`)?{<S?qGKNLvmq!S3$uEHHLDthh<H5XD;mdYu=dwRoCmQ?j`i!IuPNXN}6VeP5P|3v8EgsqMIbRlnQ>VLe~8o*M#Kr-u-DQ+eN6R=IZ0xGCf5n*6QT?`bQAv_V2$zj?uJd<zvYo0amD(IAj3u)xaoZq&dF~YmPDHC6<M`r^yEB$T(v%(nY?@3;2-9I*c-MoP|0t4k0OVDjmiwW-aoF!o`iw~`-z(*=U66`grN-Ym999ljp|8T*j_d6=+`M$Z_E&XP6cmZqQ>!t4QsZp#m%o}j`tQ>vc7i*r`Nt*aN5j5kP4NjLg8;>y!hza1vQjV!!v<6b_`zGrqfo0`NJ9JvIae_;vf<AEn2)-Xm#~0(gTo8=|E6qL+H*un<3NYCae@jq*-L7o*WHX*|NL!@eU+k!!Jd5cV0)4%HvQZ7q37)X42a|S5ED%Dfs^Ouo2{xb(hDt;C6&LwZn*idD=(IK1|C!JREbKJ4QN^4nPWnXPwGQ!siUg&=!on6u`o{a-@v~|7*<wBDx&%Xu@!rOcWZJ}`-tlruKn($VkO!8J3!n5z3QUO{_DoDT>7R6S{w0$VZi$yZ-y{wzt5WQQmK1e1rzp%lAueJIg9y1j4H|Y3OKOO^OXAqoM0CFC0L<_0Ik2KL1mvb~v+;wfN@n1ZKTZ*`H~VdK&($~A>)mZP28SpST%d#bYlk5K(<o=Cyr({gX`CK^(p=RG!<NR1uIgi@AE|Zos)h~jVVFYwB{Hx{`a(>EDF{)C4B-e=wV(=Fa4d}75jh7a1@=mJpxZ+}28wJox$jpf71=Awa+E{%6dyPFYj+{-H<Fr&YfuX1Mp?>aJ4xn1NPt@m)$u|=)qQ3eVkq-1-I`Shn@?k``Cj%G4qU(F{a|xNtx;}MA!&x`U=%*1)y@DfwQ+m*6o<aG_J@_WwNN#=OcB$HZqi>+2u0@SrPWjc9_9ZiVZAwsHVbLHw9NNwgXuIDtdR&2e>>7jBS-+H3<PtYPF+GCIBEV0r3=pn$pSh{6`x@@p_Q~W(_Gfkj=7I#0{T>7{O?k*;{KoVAXPfSdl_?Ip>nEN@dyZ}YAG|8aF}E&2wI~-RQ1GHbKhPRm806vGncfCf77V(+VdR0Zu3<bBb0R~@?592=+3>Ln^ZRmHJ%#?et0d>5%9YPp+0%NmBLEQotxjXI8#ubBE035^@!W@J_B6(@Kv`w!0C*>96?^&vKNbUFqGv1;u^;V9Co|xgGl013Y#Zh7zN?x9@H~6kJ}Aoysoh*_VU&B^3>x%Rr1tZPcoV$Ak+<W6W!dBcW7KtmnM2&)9EtaOe4U|g?RT+x_JoKRaF4H7~nh%Wnm=(vTS$OKUp^_D|ks?$4R8m>K0|4$h=#=nw*l=`}Q4>esQl^IC1;nzlQb}aN`GBT#(syDovl67y*tqcJCnUQX}yNFc~z{v*tc(X#qF=`vP?W!XW;kk;$`T?8-23OJ%ZJ0!OMa^#~sj!lX5z8_{+klcL7P7=AlA{0m*@Tv-6JJXgie2U1=pf{H4QDHy?=ai)vV9PFrHlVBvt)(CS<u{4BB>J==lgz97fD4PPdmX0P`#B~P12y3ut#6p0Va^g8zh2o5$mlx71rEENtI25_8)kKH(a43pKb-qV+_GhQU;ypz^HVuvpwN%Oy(RDH6WKSWqJ;3lU%PIXMHDo)R^#%K10Vln|_9BSW=Jvr~@&rDH4@*}OgXKCk*Jid-t#ivU1nXd6I<DDqWs1*VAFD5I6MnzOjB~`EAriTw>hnx#{X0Rx3Hr=L2D!DYES1m)t9aL+vFN!#=u(KI2lYqkfu|f^P26?&Ha<5#9{zPr@WITh+vs1`<$ZfHeU=f}&}gC1#D~_M<5;yoD_ha#XnQaeCB!UMkbslRB{0)~KOdoLBR}Z*VEd$c`e@r>p%Qjpc7Vx4G4sIAVdDVrbG<@ZwVX{Ad8Vgy%#!gW39+IxqItMyLT~YUMDU2&yXGJkkybCHi=Q>fp0fjz&yjSNDEcoM2y22Lw0ZRj5S1O(Kmddo%0<k6&{lQGY4RZXZ0n>6db=X{q#AGEqBC5swv^DWXV6Uh%3=b*Sc;l{c3v?KuF!CcB|gF8KW4h`+*5wou0;!CKzFWZ!FT_>rF_I70}n*^K?@3v>gE4L{V(BZ>k;bJ{jrtOJobTt|L6#VR`mi0TSlb@!lO^t7U8)FY8XkR^`*>NS*(;L@lVmMoQX6OQ6Y~G*p9MyK~+3aE*NEnZg>^rRbxJ25`1>VV0qz*NQU?&Q~jM}_Jo+3oiA%ERzcf<l6x1#O&7-B56<T55=bkU7hFC=QVk$`5<Z<O9sk4U{|iQ-<YH*MBBcLRDj+%FK0$Vp0ZWjj(R<W=f_~PA=;5h+SyK;%)x=?iwxRh(Ph-s|?1G)6>YZgXfXIzvC6s<D>L6u71-dtPt62vn=8n~{(UEwURqq*28~Tg#Kei2a-?fq*Er>t5w~rs0XhW4b1QMEc(5w}$kAdmLZ&Ulv5V)cLHwp0uAZU~%?v)2p!S@}vM8IshJ^<0OUx-8$`S?zS1@73DPEGw)dJr59&5Up<IBEENpjNQ~32%oPDnWAS_d^-rTWuyqsiSM*xzHC%dL1mw`2RB&${J2<cCW2>MX(zDAImp3VSb_&I-uR|(pvrj=&ZiW*V{oXR<R^FdR+fS*!hp4834~4Ua8^x4Ja$5HXdKg@;$5rvQA|#{UTY`Oiw;+VTQ4zYEvNa%OBOr&^Ty~Izz*^g9Jg#ANf|lq8|dyX}bc#!EWoMH{2im<roM$xJD9tV9C{h%6xQNa`{&F<&*ub;ul!B*1^vR;p^`a2pt=AbPD^b%U~KuqT*1H%(%RR4f$7b!iJtl3m?DvaE)j)O3<_sL2xIER6>^KR)6RV%}aJ)_Y|vy^q2gHGYTTC1slX!JI|Kcn-;2J&GE=hk<6@biDDg-q!#(2tzF4XLn6BClOtz=&=aC_^t_+tgE>0ec{CP8B}Hv*&`-xLpS%ZCS#HGQw-@u!3Z(rFf;BMg4=d*v%T$}3KOpk{TebG9HeCUnQq@ILv}FR}f%B>6NOCL(48KY&#Zt~(-Q&-4=sk`%hS!H&&iNhua#-%UvMFZLCNZ;-8@>KN5HirBCQ;B>x@iwt>f3=u!yc?#<2+(^H!i`LK~4aOkoaBpxF3bz**cAkvz;%%*e9C*!W5qf%`^CgqG3TUg$dA0$ZV)Xkk?TpJJp~;Uvd!wWmgpZyM`|6JTO=jGdA30p^Bz>N^zjNp8@~kG=h<F0zgZumuA7}Bl9fb5~<ZJ8)n{-d-?SPxBX{EpSRv`2c(N|nr~ozQcySX;ZQ?aBak<qj<NFM35y<Fu@HH54T{i0S6^*|A!yqSs=33T1BufztK%$xLX53nFv^jOji?poYe>tbqXD|h{IAElzytBVY^QU7O1w1wjnP3Yy<pt2wormwHK+PsYJIO9HE^wAlRUj3c|Ju)^kAc$|5SUGkc(m*MTIoMO*4{Q2~mXxevNg(ML-vNEc3Y|-nV$D4(D{dU9hH-9CKe2O)<5Y=vBg|SJ6fJX)C5iIdY-YLk8%fJbL$C`)+x!Vn^pa%JC=OvVUwH*@niBs)PbiF(EaCQ9CnsXv|$!Siz`Ke}BTZb)n!dnD*wpj9<C^>}}$gyE%kMy`jEU3o;G#_c{vtCg>}Z0I*Sjt1AoXo*X)7ff>}F{PV0eGly<1%`RU#dsd$qcF&evaxi|z0g@(-u>XR0^%H!kkPN_uC>^NAHcsyaHF%O^2N`tYD(}-A>#@u(66Y;YvD@9ZZwt3ABU4Iu@^}G|14fZJsH&k>yJ`p1i!l8v8HTy!8Yh~;h{I;!qEoemgWDcSOt?Z7&v0i(*v*Xz_`r9lWasSscp82Y<Ldw^6z!||H;C;|F(C>JR)i{I<x%bvT~(t@CVPSvCN2M;4WNU-iXLp86uDV)-txsWnHXcQHilCmLDaDzl`hMl`2uIF7jy-C0ttH_(xZ-HKacwjO>ULo#5C^`LNlPzsSehPx$>&v1zEOiZ1JQqlgfy!aYW^=Xh*HG9YKY6WX6#L^z;72U#gL!mXDOB<J)8{6TFb=IOMj<^WlNPb(j?`dyPUOUg9d^XR-aRT(1cVQN~}<2TAWRQ~5u(?fJJb$~6|M*nn*?_fm(?i(527dpnXDWN_p(xKug1G*}E;r>Qbbj6L9Sw&<>5XzSiw8!vDxh<XOekL;XvjrDs?lbioY;Nhqlj$&=H#wey<gC&1tp*cY}UNv}bfo2D+>VkZ@s}`1k#!UsO+T+=3s1$ac9TWFOlJR6Iap`Yg@ptP_3&*4JE|DH>XaP-Oo4}DIzYDJgGJE&ZPn=h@2yecxy8R(-*uTm$P9h(QPiPi6!uYtrmSk`~1pU@hQNnAB;y3!LA9jG<5$R-K$@)k2e81%e`E267xGu3z&Dd7UC$vg-Bl~b9o$D%57hjpfrY#a{7M4Ae;o|nBe0@ChtmqxC9tBG>4KBN_+>%K!p_`bjuE4l=;kuL8Z6@3ul6Omxc1G-Cg90C)X)gJcic)+Q+<m$WTR29!K}s1jqws~IFQ|?t9WGumHxmkio<Ow_gg&@YbfZ+U4@<wseiW_6Zj<TR;b0=5i(n7_nLF0&ko9jUEXpD#<J=Tx4`_Rnc-by%!}QcOe-y!0VM~Rc*2|w}ih!W)%-{5f0*Q{v745r~TtgNMM(=ThtC<Yg0vGFBF}H6$H`WVdZV9x47#h-zFOJZ|wiT_wp6z1~AR5sq22=Rj@U4i?^KR{7=Is({oT<(PvkM24q4d?{qQxyynC1n9(iiHK<Kfv=j}f>PK^3hs!%b}!f8Tio3R3B52fh$^7hkymR@SgRuqDl&T;PP{Ab-==nJ7vhyYcxybZ6q~#J?m&10V!NOU2G;1qZST=Ah6zHS#(Y97Wce3Y6rd<^JpWw6n?v+y?P!y8_?DLm)p{yRQ7Ga_>;9%p_2EF_X($nh=cUq3Ej<*307hBUyAQkbYOyCkISCzy>4$n{m3^7-&82VA^fsh*NJp^1-Quo8O}vsq11`<8TY|YAS_EU!Mbj*e4TIj6O-}nqK0Umjbn=MYG>}HVErnm|b8N{l8`D$59B>`JALc_GcG0Tg}hFOi1)y$DuT%0ng36g9rGgpo=8C0JZ+-J^MNV)k0Bd^^KxM{#>SUv!!_aGn>0D0#>oQW0*CO%V#1yd}qc?3EQP2534sZlW5v5X1{Lg-lX95b6a+tAeWbr;@pFt4kwK)+fj+b1lI|Epf<7gglzox?MEYib#d8T)L=*^yFcp8)b|q?7znxtoUwxGntdhOcB+QkDD{*d8)SkF+d_df7?|ZVl5%AC)5yi;A<k03)urC+3)X%x-XU>T6(VHz`nuNPaqLBQz~eB?nrZHFQCK7!YmUY3RU#D8%S*oa0FX{*-h$>yMO8^k^Apy#daX&|Hs1eyGW6^>rOkMqMb32MSh23OA%;krFz=b}iLW9Aiy*_a1xb4dAdae64Mmx64;~JIjzVGzt%a4|z<e;e3Zczn=eAjur#QETE7VYG*&@*;w?Q+^eG@(HoN*RA4?|K!Sz_LyYZAu=G3}p_edHEn;49Ob@|1yLqD_kOum$iOVYV4di{F`mmW+Dcl=}NBL*eM(w^O(F=;8CnB>?&PpZE|S`D)UzrPb_nB>in8WNg)@08cP^Xl*EV8XIa8yyOA;#r0Y&4DbT_JFR<6dNNlS9B^2!y-R@b5ES{qbu+G_1i!jR=(rLK>h4+JAzbE$C&m3fv(DC-cbmT%6G-!Z`R8ghw8daffulz6V}UU=F)k*Tr_|=6@f0{5_44dw3(@=ymt*J>Afw<>jRNa-9F(OQix>j3I*%KId8E?hgQ?P#(HdUFKn9{)u~Ss&CS^pTdS0PfKPNrz!->3sb99bGPIia8gN}YmuT<{GkQqSc=^<V4MoispZ=#6gqI%e2`_+Nd(~F_q|6!Ui<O^F~;U)@uP=lZdoIN?V?OibpG5if{OXRdv#n9?&3xD{2e&?Wv?j6|tWkJSaAYoTk!L=Q58jS1(M*ZUnxgt@1-!=<rf0Etx$xzC%C1h|9CnQmVS|>@F*wOPQ8_g7IRUvQ2h7x0Ep8B%-S3oGCV-Em!Ps_-m0yfgsto<CR1(s7uI_xC9z7pXka=sD=n^rXof~e_iOfoiWEm4{bs3}OzCw%*#PdDfR=ERHkmJ$omnc4S<AvLPEDv(+d{AR4x=V6gj(U~Y`nda@6<}0l~-L(_&>e-gA)Mi&!EEPYCPr*JHb%i7PJ(&$5H9axAO7h29eg+Y#|DaKgeWC^0uREY0P=-792Y2zMu_-y?h!K$C4yc_^JTCnKr2Q1R{ovCzT@cdGtiw#YgOHMw+TRJBFV<qGS6aQ1Wl=#P&F+1=YwUTXUZ*8S%SjoC1JpjS2X%+#K*!(nDkf>0jJh}*!L5Np0n9nFbb#eY<Ay`ls87_Ad8e1O*pwugV3queol&NGg}uW3>ZaoRXBq&a5(f?m!OJm3EiCCl-E3Hk>_beylvJK=%uyJ&IuvI)x|VTCDvnMl27(E}vZlq~=II#v=rfNAVqdcwCOTwWN9>rI#3m<RhV==srEvQz7auTlwmP3Kk*_wulO_f>jo*NQmv>3mNy)cOKL>}BaP{y0BSKi0v?%k7vklc8XLC<-7=8vXDnCoN0&c+x|AF0nv6nd|HuBTe7oJ#Ui6`1k@(DS7Fu5I$p$D`HS2mJIvJ0k?kwX2391+)Bx<smI4t4Id^H$;Vye~c~))Y7HGW{S7za(`i^}H*PwXeOVAkUiyfvOhpmokMb>3=w%Troc+KB_o+{5jhjAyh85%M)dNY1&d}=CQ(AqZc7{K|vVczh0Eb-jz@s&C!lD@6Iz88bxkcp^X#>Asb-BhNQwWy1m~}1wX3cEx2JjosGCi8Cs>=8(HlbAd>I{ES~(NFxKi|1v^j20YrsOs0?BUplsYdzK2jQh?!8MBAD}fHfQBM!vvi(&zfZfA4UkKhu2E6e9t=kBGp+~09Xr8qm+pF22e+;x*hBp&;5*vvLP!?`d>gXY>Uce4k-VkSS9~YB&OVB4Aw@VLLf9N;SA^WyfCsds6I<Ma|^!2Pyz0HpIkhtkdBBdzHtQ9fbT;T!;$Ycs(5WS@QHi5`o~;7pQ|$dVzdn&B9*t$h67&;%vS{piZ@}5#+t&gZ5vq~nbulUtd40%<I@=56%J2i&9K#_B6}(cXmb4%>!5Y)INcv&ZNg!r{+`&)Ih;yo$KHoXW5<|3h^u>$MUC^t{KCA4?(L!gF<naENO>RMEdcy6HjOd;jMo}H53hz190Vxed`aa~9qhU1Ujo4LQ=n*8VDC;YQ{%od<)_KHPJ(pw`5+>3Y7vHvZ+_`5fm0|02g8zYd3tQ{LSxqgm{!UZhScx_ZZ>s%_*Yme%g6KcM5oT0=0R-u(<8pEB;Ro_fYaP^W%Yr9PSG+<oN0T-SvpQa^xq+|0!xmWYF>FoHGdn5=da$<;Qv^W*K$Uwg-*VLBXLHnEBa==J)3jn@y;=Z3{j6a)_N}5nPcz{b>#k@(?fPx92@D2?u+oLbHlR%>Wdm!2DKSVLej!EHbNGuM;ZqD)&f2^B3Ob+C;Sd2Q5=@KZ40mZp?8qPiH{H{s}70CCqn`!Im8uF2JOWSpqA2^A)GYqP%+wr;futn8|`zr4{?7A8PCtnyc4uYtW4_5yfDDzhrNquNka>^USlgIH$?;z^}poGgb${EsO0#tsdk3L8z1YH68$eMYCAkweNt!@S?bUVb(((k4NL~IxVbWcqvRXFTG0Czb{$xL{g5Wv%#-Jm2Lj@E--tu(1*=X_fN5@4Ee?yD&lAbt6sE8N60HdE3+5KpU-qq@p-2SQD$`P+ZP(%wp-YH=>nJ0AkWFvdN`$D2G48K4AtIZ2ZrP~qK0X6bfr>aFj-p28+{H6_p#(zx*$a9WIB&PpUNB$n^pNG+>FIqa&gwpIy^wKF?v9sE2#Ir$&C<73ZGK+5AH8&;mpMoGi~&tK=$UMSPXcNOEnf0;Ex(qchA-iay%s7aXiXoK1GJ*ONovXDCRz}ewwZ@PDCt<+r@HUfTFM}G>1Sv~j~q9luP-JprK0In{|NL(?joc_btiZL+Aj`rpOfw^gDyCV3N#fw#(h<zb9$qyPZ!l6n$UNsPdP(^I7#i(g-|G}2($He((H&Hl_U*}IS@fETf-b4)C-uc1-aM);)BC-Znp0CB{l8Z>|l$W@yyDQK|9`SzJ2#dSiKt^V*`m~=;r+TeFBeW-6`W-y)>`BVa%rTxRX@L5r-OZj=uaWAT;atc5^T)-em#?;>(7{6xT#uj6DHI>dscR<5|-lLG^x$^nguFP;{=oVqkkO6q3ObSl4-I8|iO@96qq_0~zeDB~*3?8rwmtF-zzWps5RVqURxRm#;|?C6upyB`R&{SKn<qhvqIH={tn8w;wV`D&6sNa;$0bQEM!(VXIT|E!on+J6$_GQ_}XF#ctC<tQ*A!cDs;+osYQqkQy#z#cZ4_2-<}+Ym`W5o6zbbO?n##b;SyXhMPI`2M{Qw*9CIq-wY;HSWZts_NFW=`p?wtbkhZFf@rk=#3lYwL{CWIbu>$cwKM87__+U!BED70hsRUDV;gt(pW0!pWDrCJAE$PL1D>F#seaDUA*-biRob(6{3(r2U&2u!f{u$}fv-#4ESO%(W_1}!q>!3*Pw5=)W_6(fAsNKpmW892$%fCw3mqWgEEEWCAeN1(E&WhfA%981%orgd+0EaNU<QW@Rj=U~`=N+wW0ZF@kT6=*bfkCzYfPaDK+f`x0e81<(Ini?r+&>DT2KUwB}40(%_@TQ17~w$7Ej-aasHwAR%n}OSd~--4Ihad{sEuCFb{iKImez(pgcr=)A*k;KjD(%Xw8bcCHdw$6EM>=k?5hL$q?*AX%DI|Z56zd5PxIZpky0XQw}cA)LG@EI&tXj{7~<HP7%O~y~TR9k4Q|HVFL(vB2VE>^i}MfNHZW?d<s7hvQ54g62iczbCPBUYsZqR<m$Xz@VCc}+Y#Xsi&P~&)%4+GHwn{2qdKWSlA=|GysjCXvEz4R7x8cL;1H0xj$I3WNouC4A`%*~J-`JxV0&i<5O@xn;F4Ut1uVu;H+Jxszpe_nqNAwfMp~oRvk78il`zG*R)tXLD?OGi7j!!p^R3uds`R0R2a3QL<Q)FM7Ghq-p`E$!)uu69iLD4H>CY69A-->bnu76$WXlsnU*2h-8dGM3NRBncmL=d|b+!EO7Fu$^`I6q<lE9&4LcrDqImbnyCZz~=AF#lqjvYc;97u1TdT=~)A}DpYR1Z&V-!5MBP3jr?+cZq7vyNkW5*u}La`mx}d07-#mQ-B$n@hXNWCg6K(Zlmi_%$bkd!A9oskBv%;iL&822r0cN{*$R8w)Q>|C-R=*P#|Z+hlf4*{TkraDwod*D6y3Ky>30!v9)f<1K;Z?ftW~0)z@<y|ia|K@VQaE}92hW!XS#@OxM49wRmpSV+$T_-Za!+D2QhQY0<LPz1UaexY}w`Fm>?T1KukRB26J&E@uYt$|pO?6LC_?W);~-N<Y4RNu_*U>g7II4vr!-lqeOwX{2U1?A)YRm=L-$?hnM3fREMCezBIr|=BSF%hR5(SpyRnx=+ifs<wsGT>rr6Z(23-==Y!(Ozv&OVo056c@&fu$lTm_DUUYa|3GZ^|lIF_9CeOvDd<Z){()Avh>4+BUe4I^a^_gP~Hu$5Mb^NAFi&~+vm4}!GBlq2^oPV=u};=n$NO|8tFB1n0ZP?&1N;=)!7WIdHi*(1h5y}heo3#8~KM|qByxSKh`}A#CtXhbHrgLyMKC01G>Oe8Y|9XUId`%np@r@h!`p9TE=y81_i$5t~nqy`%X0Wh?C||Qyb184E9j2Ge`5xZd*DGx7Zqr1#dsBqef`~X<ZC{A$;l|rIVryf~jb)rx;B3IKYJWX)P-MPp1Le=~B`3Y50A0sj&YOC=7y^V?Ir2RUfGh-CiKAt7-aAp=6FeAls>AoL5uew>;zC^Xx=sj#~?Do_~<=>^k(r&{DaZ6TdUgzEaJeHZ?+QaTlS*`7<yFoG{M<L!tCsqQ~t3rHe*@fbvo4M(QjQjOx@T8wpUXZx)}RR7zr!F@NgXN;UFg!e``Tq-U^Ol!2aNo&iz_L7|cboIl{>Q(9mf+DxB6oQRz@h%r^JLL3940IGrRnuhey><$$$d9o}lJs)$CkcMQN>xoogTYcKzdm4KP2TZ*uo{4ZCX*kohelR9SdpQP?f6NB&SeB>2uk57j-(HG^-xqPFk#~jaidtp@8mbBO#=!wq4yYH3=s)0cHW#;!d^O1K(iZD8u;n#BlaYI5;Jkn4+rsQJ8wJ446px;_Unr!HRz34!q?2`o^*oHcHV|P~lg1hHI$0DfBBD)<uEtYihurKwAue!6piyv$osuZO8^{(TWJj5XCAXUY2jYpzow=GuvRH6-q-~iOuQ@vWuacS5@W&9&ogWz2(@sHNFy7KwO>+_xH(mxpfHTVNlCosjNu~DU&4Z80F8Co((V%=kNB!R{6kupb8XemAJ5sKGdT0mvDta6yq5K=+5eA=ad|TBV+_+Q?n^|$BE1KK*;vkiQN6oOEE1~Zq48)+-|0IR46BQ4`7$!qC)<kh(`tO}{HSs|}&Bp`X1iJH&)WoroJkG5|r@uJPlyqx~BC`1D{0>)C^bOKs9B4Y<5Gu3gURVgtN@}6tiDT<F+z?18+$S%x84lc5k^AH&P(2or`GLv3aU*YQ-2bB-o<b;AEyvO8-1tbePl==8?16ePf@6Z2M}mDZ@yZxfb(gU!O7Zw(^iFoj%Ry6Y;hl-_!Rlv01lCch<ekU^_va;FiT=4^ou`Rbcmjd&jVYbU#(MaFeaCV{SXVwtaW4#K(Q!^-_)QFSw4@mm1x}&nXGTfuQ2FJsGSQB@3Da}w?~OLab&946K@7VIBz63RS3Z>`yqqDkGq<S3X*jeO)qp^Qu)17+Fbqb3_yoBmddsd650*^NaT3heN>&ztqEIc0b7KB9bO*%Wr0$cz*2Udx%IBAqdoWE9T&E0Lmr@;KPX?GkSY%&_Ku#MyAeB~->#w86$e#GLWP=ML7WNYbG(+#p%-F~NLzn3bOop}6WFPqQfA^T535!C$lNyVr3TRbRBxQn@KuB>>$4Syp=^3q}qtc_YW<CRJa`C?SaZy7_p=uREO*2bUSAm?cxeHgTY)_@>Ff7`4Q=ZDtfGuZyrURk<3YfhzNu^EHmQfd{ywq~c;Sx2(aahVfC6}`{;9FD?@yV;Fl`RQ{s9y$x_2<P3Ft^(?3O$N`!nRq@G*s7;`Fz3Y?TR>VhO~togF<8=7~IU1j}x`}bk3~pI|$7inK3+9LaCXg6l>w+Q8B`b9;hRb`O*7oiVfM!zcullrLy-0mDLO2cu`4lP7yg^Z17y<QJ1FsgQbIRk@O_^aZHHzddtqY(1*?zjRgL>WvJbYXQ65SID&s0Yf%u|U37BaMA#<vOs~|(?CWaF{-UrWTX)VE;&uPnZxQD~?75Mrs;^|H5On!dW^kP4qe1*QMx|QE#hRw)qjmi9mU3D7obHV2X3vm6LC_rR)C&xP7m)I3xpLZq)1IQv^s+yLWZCNB49nhe3LOT<LBoXA$h&(hY~JFjE{$Ye=Zls2+Gp1T{oU%_8OHE`D+z^np#>{V4^rc0wdBZmxTm+fNEXqVigtuU#?In?i!_-$c@m{48AbhdqAZC8i%n;P61bZ5iF!otdGfsgrMkL>){oMiUK&*w-a~PeQZIK<yB#n!2u`mLIzp(~bQ2Yk*3Gw%D9H6yElLYCX)TsO07EtE0%~GUjhj7-+(;IJ92hCh&Bm;1@8J(b94(s;uX^+Oz8kVB;Y$8Oc&q>2C87BEW{F@pzdbA&WXe>nu6&DG0F-g~M}R{ni1_C;`=MYljkXVxPjc((qaiS^TLw%&*Uzzdt9+<drXk&teqd?L%N@q~B|9%CIxo_Wb;Hj?byyd;OI$zCXWgahYw_)o?M=5tVAHR8+Ck+mf!FnU{BbyGbXK^{N%Er$*=-Ft)^B7I5Wc!AEWX(%4n%31(${*COW2zSU-=)8(|%TOntF>zm_Mx~&>cxv<%~Td@uG?)+61dM3oms(-sR~zIF4v<YPWi5G;54lQ-z6vB1(=susfs4jvX~xwPl{=73Zu5<vEJtb?a>cwor>{=JrY2_LDH{&dKtv^vO)8y|ZM}uuqTgiNC=3xZqTIyaY58<PFq3h^?iwtk{<cMD$o@xB=F{+)!|DIi@Bz>G6%q7fW??D=?`5{r%mzPY~BIO|rEHeAc4QvpZ+AAa8A1pBB}QrWO2p&_p}Tsp!aeDn(Zgb^>0%P3~v-2I{XKeKINCh|gs@+XX|auFM8mpQVOKD~31X(eDGwvWSB88E43tB~9(i<YC1a?Wc*6WKE1SSF^yHJXDgwj3Q%5Wao3kjo56n=<-zbfme-^*XlUCp^|n-Wa~IxbgwACdIfFb;~0{k7nN!ihn=C$PM4y2_Fd!!9&}ql5T-p8+ysQgP%u=P1JWSqWT#`Ch_*KYOjFpT_Df0(WYPZPXp8{D+I_Z-T?Q%v3k8cCdC?D^bSr`u<FYs`yB#vj&~KoyfMnH(5*QwtQB6ahFQYBw!$q5<fzTYvgVqa_B7am%2I6z&NTai%=Z#j*0(b^=16{R6m|zl0!&Y=knRxJAkvJ|+@eMYF2lC8vQUn-u`a2&Na>FF>=+Q_0(Gl*T9F5gN#5!7TPqt+$xAhep*FJJQD0Y+?5p6W45NPx+3&B^!{SRyz*Rg^cy#@ReB|9^40b*3(S1i)~G@_tR81D3zS%LT%c#Ia0IAHj#Jk)j149C5^VCmdW-D@_rKPHSXy-GCrFb`Nd%hya?GQD89Vrg(*Y~EPx73K7L)W<iK;te@6RIs}W!*mOp&L-gdN-i<RakeP8he~n_i~~aGwEn2FpU4C5Pk-`@S^x&5;{Z++WrhKmPw&;}$J~|+6WNLHSgaZ+MU`Pgi`##Z@u2@SijByNA`dL4{s(gz@^^kOw!q~M%aLwG)yio#SPbEVgLdC7-Z>$LRtwTubh;c?eXDjNCATran5!u2JtyQ7$2~&hHSxMq_`qO?meRP~o<UQnn*a3&O~NJ4ejF=@xw0qA3>QJ+f=@*_vNuen6+xKnozo^1>C7omEGU%yWZ-poa3lPJ+z?!>DR>iHe#59nu4I6J^c3hSwYU@AIaVOoDxdem7*R8hb{?TY^Upm}NZs5E<kj%S#&WPh!!ssS24>Jtly$AK&uYwj8%Mrn&g`lMqtz5a0GgDYM|^$x**0@{8{c)7Rzq+w21dK@VhbNzTBHv&<ut=?Q$?-uw;x>3n)oNwu9pJ@`Fwj*t>2s5ECnmp=2&Y?PDiHnKXBe*qq}qcn^s{Dl+wNE4`HDf+_`mzA9U8|WVg+npRiZ3%7U$W^waq&tSU49`Q4b<7S9y;$Z0_gdhob7vQ7-BbIf~tn3-CR4&=j^p=Z)P%3+>Gofii4JHQgHtH4g~D6XArpN`fSdU_A5nmyh=O;Grt$X6r@LK|b0>lj;U{&>7qtZQb6qh}UMZ8v@2a3nu3wu+6CK1OIllx70*T+xJzQ0DCk&mAI>{CT(G3<Jb5d9meE%eARv^Ylny_|26;ncyuGXxW4(IBI*Og1F*F(YP!cakrgnp*sCZbXvs7kk5}1^}$qpfoKMd&`x<De_NGlPgb@j2LPkzLbbkWA#&4U39IaRzUaz~a&Ui`Xc2gGG8*u+B2}sLZkl@Qs_80GH%kEvtIDH&x0%_*41?b=iH(V3OB<G(zrU|*&-FXlC4v%FTi<B(WyG!lI-|H7G%#<}0f3=_gn@y9NbRBGsQMHC<FE`h@}pA<uFkLAy>;g7Qp%K4N-2?)k;X7j7^tg)1F`|H0j2@X_aD;mJaGi2ehG%^5P;zm_|!Ed7?PI_z(QnUxX?*=fsb;WvP4y64*{HC27#n|s0F4X0Bu;0%^?x$v%V-nLSOEHh^~A%pj&<KQ>E7CVlC=Xmdz$D7pij6Y1Y|5mQ8NN=7M!DvT~tJL+Z*z>_$+SH_<6&8^}>_xVina!BAlwF0x!W>6cQfx*DA9Ku~Ans+qD8Qm}Y56FO}VI*<;=$FqePxLAxVM_!Dr-$y-+?K3njYUze7(}Qs0>n*;DqHZiz=OQm21`l;tZ%bu<CpDD^{&!#oQl&bx(IEGLHl4h5cpp$e7zfTlItCAC0a-xKLOpyOKR;sIkE9s&CUdJ?FbZT)29lu+-Tb%dzJ-40#fa*>V{^A@r!5XfF;5#Ue0LWeF(C<2Ou@-blz!+ZZsJou?_b+>zbDxJPAp(54sY6RpB0Sk5`_^-rp=7gRszW~3C5!u!5iUiBbrsge%RR49b;n)BU}?}18!)$;%@r-T>Kcd{~fdQeH!Dkw%usu)!IwjzveL7UiYW(d(!{hcKP~^sRIgHoxz8?s1TanS);3}2YZ2SmAgkTux+AJ7LE#sSrn(jv2ug6EF8!~g#%eQ(!$A#^y&(7I^5I~eP#(}`}rbU$}1~F?6ksa?A57|tioDcJBPND(7jcSFG<9R!t7(VKMsyVd$<zr9&Fa!5>|bV08k9w1E3akx)$TH?9zccOQIB0>*~^3_AKI;QZO|@OJXp;7)-;>e-;HDvS?svxHGrj=6)3k+_{XsTpM<xxBpfocu|#d>r$W6tBX9j#EU4(mr00RVDxT;hHV<!aI0w2pY4B<8>jc1+AkLp;y4fpQb;?bMdtE)HOuFxK$_0MLtO+*gx<)-`de&K`e92I)^x$hhN>HTeSf1}CrJ$Yas??a?VI4gOJuo@M1lY)quHA~dr7@yga{IPFI-TnVp>dCRT{o(d_cv@f^rRair<aGL#D8fqlOZ$Q`h-Zc&Oi2P1$3~13rXNd#bMM=dQK4*}9#PnM+Z^CHPT(J^yV`lSL#$|LU{H_O=$62@{Ic`ff6rw5phaS=lV(plb({%E@E|z!D3Y<#xG^-cMb>eui$>p~GI^(e65oqSrX2iDKk12qF^L?Ck_v(BbjWBp(Yp-b0?vdm*(0)TWNkMpwrtp-gD=Xgc##?9A(aiW8^n-R+zN`yH|>{Z{4nf7{8uye|#3)+e8SoItqPzlK{8K>zuI_1n7n<4rYxf-PO!fctZ}A#-8lqUqklh@94+Y;6B>E_r%Z-=6MVe;TrD`l#m+N=*7uO;>CmrG0MJ_ti|i&<#rZy5a8hoJ4VHJ4AlD_i~zFT_0^VT{g-yKFT%Nt+5)+34!p=trl203zbuZO#`}&J1F5>T&4QZXwaZsgLxW^D#c9>>Z*G(s#KeE^lGGF*YA*Of#a~@=?PC<Tl}V60O%gW=U3lpbWJTtrVPk`*3~~>dm!s`jT?N<52cCj(yh_FYR3M$S2j>c_HJ&wMNnvco0lNM;$VzpLCT>FfRQ4>OG5J9L43L7#pcRwc{iQTlwJ6)w^{sE0*sx}On9yrNjZO-pgx3QTW?#takc5-T1m)mWR!*6Fd?I<EDBI$WzXfhc}EUyzj{H~E$V+a>&VOXrW+eK<d&VCehL?-7Zjm^gKXw59ToW;PcK1kSEI&wx2|5q3hS-UcUNZ#$Tqg_h~HaM?#L~&Tkhx`@gu*Td)<Q@ZBNoJ<7bu}E4KG&`h*dD@DoNCy`gWvwo`r@MNtErh)Ak0!N1W4VE2sTxvXul;l;6&XwYu$3ze}l-q#I66PBYhJTW@E`-w}p?v&SXds+SMYwS`N0%ds3ZBA{B5vYF|Nr7mG(-0ssqo2nLQKTrbdpi_8e$#X0uPndSYq}9v2>bUX+;zVR^wr1AI?+y#N+DoEp*gW@*P2ir5E#NH$ORj*0HWXrK@%+jga-*Q6gCh|QpJlX>vk#nJihHoDexzWpQ3(cZ8zyh(nRqShSQ|YyDg<Vba{EQa3U>7Z+Tj2o4+Ht+B!ShO>kS9-sDLSBgWY8z5@hlq>R&6H`@E%^tF|?t%gJ&YJ>Z3!zRJkN6~A^*^TjYjfM(TZ%mtNV*7m{XhKo(RD6X+g?jmXGcunU<x;r}3<Q$dkYF-oWJaa~SwJ5w0U$_2dMK!`k6UOWH*V{MN|rWzG?mP7nE_=8xG)Fn!k(05SZ685xwuejBLR}_tYp>gbhSYN^H2a75D|_f5|K!xs7a7<eTtE#3<_q$X9z>cZD<B@zZ>|)ym5tIMKs6Zfa7bKfh#y<YLt_Kes*`a$$ZE|D!v$Fj{Z(4fZTnR^|Mry7bkxLo?YnPIAFxPkwP7miAUfz__^d0$<f)U!$&ki9~XIW4ir=G&1qP+45n_ErPfuij47D7m)COkLvM{&I1|hke6D2zj9DO-t5n(Ea@ze+jURPNdpLV&-aKBG|Jjx}uIfx@vMLI2lDXVxSTgqBnQi9c?>M?szmXm#>uTXgdI-YWRGK@3`5#K*XU;_>Gy!HUr`g|IoLNy8sA$5>`|d$*)YUP_hZARx#`=~;&dP;TSWE77Ni)(}=jdwZT>P^9$}Bsej!Rt_SWOg}iAHO*%Z?Z3H+bqF2T%jvf(L4ZjVhAUV_`S`l{{GZ0Li2q$U~Li$re6$Ni)yHkNDQi*HbjSz}Q$nhvTC!vK?=@@Jp5PVqr1s)>_NIZ>gdTO3%zGtrJ7TQDp;2MPY0&r0~}2!xezjOCHx~hDhxfP($!IP=j93b%SYwFm4cq>_CuU`@RUOhY&42ymw*%>B#+|S5dn~5gq29ZJW9&iTw6^@S>;Hl651_N=@&;@{A04x+wd;^-!@)yn?vy7?}$KUc#I}oTZDj2e@iQf1Da(&Eo+;PPcwXtRievPy<(@lr+L_lR&QyhhW@T>b-)mp2i$;ae|CU3>)&MQj`Brfp7=wAH8i#wxUxkyijZFXi6lQ_1_dko63nrcZ%Tu)?-Vjpuwd2HfuM6#j<});ct{h8$RHI?3Bc#OY8H9PrKFEpf+>Xy4XhJQeJoOq_dC*oYZw~L^w7-$Q^cb-6iXvM)w5@+suTK@2s_AsWKb{K?ECgYXN-qBHTOzK+khd@x&r058=FjebHJOVwvE~&4-ye!0VD|69)>PR^|@n#QRR6-ydcxu`t%($go_!1@TBI>Mp3krM_tj_W9OraP+@%Y;kv#t;scaJ<;>KC`%sL<CW{cf1hP%3j+<bzRJ@zo_9c#YG|MA5L2akt}0#mMbTf6Sbks0N{nGrF<wlM^_Ofe=KX?G3|P27S`&v$jz;S1denA%;9Zn6zao5re1EUEMlPG&UjYq&z;{K;CK_TieH^D1u&z1qA(XkV408GElpe-L@0i}Kh_lpUQtTjCB8t8`$(HLlI`tJ_1eEgU&gl$XPrAMbTuTw2|7}<ZDp)W;e(%8t-8A74F(Ao`>%j5xR3$)=1VbSTp6CdO!tV!X4{MRkG`@L--anz|?z#13Z3s;pY44+Q(|8toD<pnpfLxKsHqaZmPSqsH-nsGX5}t{aItP);Y6A?5EhU&Qy~7ZIH#;6?t)@MsYFU9j64)ZU1r*q{YfmW1D=X+lT2EiA6a1H`LtD(4W?-OjMx!tT1*d2%*%N<DaC6f^f;-7i+m(IxdpIPU6FdgMdbai>rf~f%+9>hbK-U}&aumMlqIjDY#M(@ll4D>&!Xw@EWEHfvE5f~ZwM4>s_EU!=sP_koE7{(jMN^7V_Bh2G%AT_%JHsQ{KR;<ObaBpzJy<mUz183m>X=W)=~n0`u;dUN)r&4XjwleLUZJ6Vq@^5DFyKh0V)wYl$Y`MN85F>Lt5mf?8`|a9WXf%)SJ|vK8F~3Th+9!+i>4QYK!O8vw&Qa1dYFA|iG>new1~1O5dckev_*k{2C%}0XS>{sJ)=%u0D2Ufr%*5L3XtkKrVnUdaNEeNYH@?3LcgVe?Ta$}>mV40BgBsRtNL$5L&lP-DKK3tfd0EmPT*?~0}-64D=Rv;1Q1uaz<ddpleXfnCjS2amy2a%a0$M=3zDWv0B-DC9p1$dG|tc@J#C_l6Jma`D3Yy<jesCA$4-6*W4yS%J#2~GZa+8+UY_d^vk8`!9N|cr?&;aMt-xx%891g|x<=jtR(Bbo@`3*xKR>Yucu{<o49p5C`lp6SP{L$_#d{2zE_Xg-6O=G0(KF-CPkn>AHV%+N{T+?LxKUI+!YC#L^io~V+3nhX5kvoH4S9Xp94e;}+1IV<lI%kHr*^h?R8IsFQGTX7yRUjc5QVIHFk^#25#&n%YGiAZjdEzyA^B~#RdA0u^XXPxeP@23M?)s|-QYkD{LB^|7Kqv<UOV%M$2XR&qdXsz7@V>H4{yJx0i^ci%vEY1AH6Kmf-B22ChI;80DRXyS#whX@l%7%wO`v@cMWp^19j$EFf3)A#>itExZWFv-8AtVFqQ=9xE{vTV7);VSLPRM!!%>EV$nW+7=beEs8K%6l}#1O5U<jH+HQm~^zL`~0pPlXoI=a0t=`xxtI2>G4Lh7)x2rWyHYw1;<-Trxp*-d{07=1s%pI~Bv_N(mGR7uh#*t}9d3+E$66^$@#5`A4QLtDKaWnS$0#d){8B2F+QWOOEpiTVF2)Wgy3`n1y6b%8dmQ$Q;t9&1d-gLvrg>BJ^3npVpZuNOCta1%TiAf`=-<p=<Cul129(tM+fc@-c?F`=-l}YM;Zj>=*Cs~e$`6w%euvp{}3JmaLO1w;hDqW9Y#VoOwzNs&dH?c;c&r*9s`Haw>{sr^|4J&>?R2{s>e0FroJpbANHPYu;t1+DqH<s3qk&S*49{<#*^6EboH)*(|?gh#>@^rzvydhM4I3gBm>IqZR5*pSkMoi))eHYp5XSE0GEFN7X;9XCFD3*GQ%`pU^#lOXO#c#s?<3^m})HRZnjOS&vw`sqmVm!+Chtn9e0Zg{XB+LfIAvA~$W8;n=jy5!Emhcn4=99QLSz5WGu~5z4cOW$ZTtR(~j9?{|u3J-_wqh!5j;3DKf;)rslF_b&R2=@Ek(FqZXTw111sHU_HQU>IpZicQDG<h`ihkp`)KVe}lh{U46|c^CtP#SWpuwrcAxe;y5-drZUQ_ySaNo#_AB52bbRwhO{sVndFGIM%j14GGsRZhKQWTRw2o~FD2sE3O;msOn!5>la0MR!lv_&xO2%MYbG48x)FS0ZKH(0$;BHS*y6V4MHT_rg}`bkLulcdi%1@2>5Isclgb65eR<!r6}@jbzlJwPCWn!{_WCG8$yHp<8j%47fo8`SHRsp43(XNF0Lbql-rYYpkj^FcG(;Qm-LUMV>?E%J{?rX@WwM=BNWF*Wu%?o%J2$jJcg?sBLVuZ-@U^7gcecm{~+OiI1XQ?-`uGE)dM68~16Al>TNP;#a3aT%4Te)tw=G2?prXZyB2s0d0WlNYeu1-deI*;u9MR{@d}M&eJHrYsA;YHT76?8z*<Lcq>ZNVV>y!wsCHyeF`U#A)KnAYxU4qq`r+I|^6kOR~Krkykv&?oSfaaMJ!sD1F%IMCm|$&La_N2>&kJ+ViwZG#XDDOoQCsC6qD?ctLF7rQ(5wpYkU!DXo2;W)*zPMSal^y5cz=7LOJ;zeC*QJySIqQZVq=v6W&KjhmLd^#y(Kd4_0WI(JABolEH(f-*SiJaG9ryQ4}-<*&R@qV$bK=``liKK=AYfSwN*N>W!txh*_;K?2@Umii}2M1rpd)_SLZ61i6Nfo3-S!~Vo~Uz4b*{$yik02Kco7eYtnPP>RUJB?+5I!}8Ny5ZFG8N~Kht%a#c@P5=^b$)1AKq63Bha8#^RRDOCvk0TPL=N%9yZ2$N3#jP8;|QnH9YE~I&lU3Utk?yS#w?y$XJuu!hnJZKHZH4dKFq5kSn(yX+3@7x;z5S(CbH7*F2IKtAqi$k@in99ZTZQepDobtCc+aj>gQ$9>N7?9cp6T&>wDr`qQ7ULmRb)t>e!{{zCYHTb1gKyIAhy#lYtFUj-lwn(&uv{IM?cJipOl%@j3uK2a#mW`;8lu(cPReg~qicGjL}aP4;nKn;Nf|40a^b0#gws8vD4e=+3=-+D37fYeEJ`hiNt9@{zUr*a?*7^+}B6c>-p3T{O~+Z{5uiLT5wOO}kKH0z2d8cC46Av2Ij{Hmk)``xJFR6YJv@M|ztnqgqR^(T~yA7h5h%ci-53KxSA}KBrEI*K6}o?)*44%#{JZ8Whr>lp8IoV0SZkC?z}ac5d_k@(DT?pT}ZZ#0?fJe0g(xL5LQ097<05SJ|p~rTt~v(2F+d?1S0zrF~!P#YBIB02vxrrP0chbn%pMe}X?sP0aX~r)ULR!TavclM8=H<wv>nt9d@pX1vg*yF7MFOg6O3QKd|UG_L0fv8WA@J*`cm-vi#IZL$-W<WfTG@pZbjt6_y=!#mP2RXtOJnpP(hWC2tjuS_);Lqw%^+|`j_N{?LYACz{{FqFi^?^t`BL4EFM!?_T|;W({Qd*&Uv>rCcc_a$_^?mN0F<<y;+*2bFn0c?4dgdPwWUctDszKif!*JnQKD!mH5(`Dle^yQw>NS6iMXjZXo^CY~KDKyt@;^rKmFMC|BgFDljRB1njMD<-(-52HD%g}S+%}NiLp#fC8r&OX}xSSSUoQgxX=;rozPZ7eD<!Cu&XCUf-H8>z6o7paPbmS@(NltRv1WynG3$|2q<f;r>P}$g`pFe%KVrGr9Mc0JcqC+Yel=-xrdA8_wg|=vab0H1*kV=*YDuufFk3Oz=-YMtc=-sq}6D<gF<Ec$s^O*Gos1<IKI`z=%PF@KfkzR=q8`@>pU2$`}S3Dx=h!ZVabQ8}_&!*94Qc=Cp!dyvFb^7!Eb>2+bR1{ghC;(OA#;RC5ihjSx@xpWT3=90lAY{X>j%gS;&;E^PM-1Gtk7dVAs<kf{na{^)%<<B%xu)=F#+4$tMq<7;Ro>fYe%(LAz%HA;h`|h+AP1`e6aqTWfa<8BPfl}IFgGB@YiY3RPZ65G4f+sJ5rI}HP|%k{sk!T$Q9q^Pj)%-jCXBlZ7J>ZsvR6P1)=hX!SpNi9sNJo_I$XjbdX2vg*-nuoL(6F4Jvp~xejM~M>T|mp-TH_UZDUF0kfwugr5TxQ)vnnDrEMTyW(8=rPX(VM`C1<VyxlUvR18l1Tz~+BHGSF)k2a2P5MWVySIm6ssJ0OnBiEjCSD0%vtKHMR$61VWaAJ9L`}&28jUEnqat9#T-R*8KEM#|xz4_EG?j2JPKoQ*_v(IF5QK)o7$*chDTb!0H*Q!c=Sebx^q!!4@OY(9UcL|0BGq>AOtOp_9*#ME*(j;vN&|{$^rj?m54(~ZlcMA%jg~<tzv}yeWrpgG{D!1NpUAoTTH%+Z{99qjl$ijamEL=5{<eF9qIl&plg{@Fz(PjMTu}`qJ*M#GZ<EI+RW8m_eA;|Kq17>|9aTA(kNSW(l?r4J_;FYxxn0jH=!JR_yTsu`zcN$N?`JTm0WN`<XXYU4KG7U}*vLP*IK%4u6Gc4N+xB0`%?z!`Qt<nyF_?!IiIEZ1FAJ{ta*voS%Mvd#XPz1n#A`%}A0CbuQ#AW_+;Jic1Z_7c;=S$NCRY{FxO5i6abV_s_44BB;5U`WTQSK0`fR*V{HBVRS{U_LevL=0~t$E+Nre|g=&OZ=uHM#ZYjCWJdjM?!{gVtlJe>}FcJHMCc29z268UyWr7G3MJ&Ui3<jLbv4@gRsf$rfmGz&M1Reg_x}5LAQL4=%JQK&xihmpFx7Wn<1#d9xG+ejo2ucKB7fn`-Bp;!}!`CdDifnr2+BTizMxK~lbnDe&DI!R{3%!)w4~ik#X$cuY4+2J3pqB>96VeUjo&5%u8$Lmn^6j~*0nR|d*PKbpe2xP}k{)n|*rAsug@D3cbJ4}m&hxH}gHC|O*tH{J*oI<JWPKm=F`0Q<ICL70G201xE)>Kvo=_&F`K$`LId9!AI^T>`EwJ~`3NsRL`8lWKs$zB0Lk!^4JXAmvVXN09Qrfe)Gll`)5yKkG)_>Yx9Gmt^o~SqN1hkU<J!oiznU#<(d=>6#3cbu2=5Y@PZ?6k55)dY_IQ8CV$zf3t{J)~bxViKuxDQ7$ZfzrbKvN2q>7V|9KFgXk=B?8SU?e$3Q5j7Oo!Glh4SUnTD0plPDzu3~k93#!EX+z@N9Sh7`AqOgiit1MY53P?}b(KZ_E>G`32dVg6f?vc=)$+PAA--V<!Ix?bxemyYt()YimtE=1CJ5NS^IuF=<Zg)oVlsS*2Go-#FjiiM9zGE=t1%-``xwk9=RrHzbN|VPc`{wEOViUTr@R25qnUsm2W&f`cpeoYD;2!Z0ey{Y9H$=S=kp$>Dyj*OF#O*vi)~N=}D8k$_Xwd5tY%+YVaqisbQp$^CLCXrvK4V8<IC2qW^yrGeg7E*=xHC$7xmq@EmdT*H?3GfDR#p8V>c8xIa1zJ0vEkuH1Ekdwg9UGUs_Q42O4}#1XS@<?L?IBaCT4JyVzzytk|=pmvkDTBp1%r81=1A{gz`9H&;i-Hj`oyO<)m`+xBij+2DAnM>`0U+S@Jb8vXPq!GHZn2Y^$PXA{P)GG+Ch26$-$#3m6ebQeU@|ntBl%#$E$Ofqka*(4~P|Qco3R5>c-Clk*mV%7sH*v?EKd;^WtaE}@V0BmQND-vZf}%a0i3O^mpEoLMWcqxVN0#qx>_G7#NCJk7QWuyvZX{XtAihIyYCOfgIGlaBNPScna)SB*v-#BoCp_q;}(gv5vwKk&}|-iyN<5s=!lea)WK4k?7FMKG1Q*f3*Dr%eJ13yAVJ+GSCHM1YqL+(i(_3q?sz92tR0S1V{aJ?HvXp*sea*2rg=oB|HS^6*EY?*?8Bx8@3|MyacoIt#Hukk&E`>Q0^_Bh2a{AnF_QEplIlZZ1|ju}2Qb7eWj9+Odvh$P>ScD$1P9EkWrOJ%?C?jdgB2_9z;g$>E8v@?Um`59dW5p5>Y9C22I)DepWAF}6YVFH{$*glzpepqH_4Mj?&z9mJvGOYG5CIqGC6ejKd)I!OW>Vji^jpi&iN$Hha%R+HixHLKoDf@dU`1FGQEP4_3v6wSnPCiDj@Q4MJs%9JUhAm%Zp4DnJ4uUK&`D;9wmf(-X6LMtDk{gK6hG<+Z)RVx-6{KI#cFEGm`kD|t1Ji54r#bZc9gG7C*Pra|ffe|#gcDW3V7nLnEHmTK#4vuF)hy?qVWo%qa<V;(7WuLL)|2TTY>1fEY7GE*hK7jaxm79y&tb3#DjE9KxB#-NBl}8RVJdApWazP)Wo5o*_QF;ZAv|NEB+DRVFOd=aTmziI7B>U8zSUd?FsDpW$6r)CQO9*`>C>4{!51U~3W46}^0(DVentTLRv()MXwDY)-1a}CEDXg6)g2kU-&K3pW$Fp6XSGm{hQ%w*z>Q%!6IcC;(%DtofikWd8KZho~o44nU?Of4hw15HEx9`eM+V^mC(BeN{_1KwgNw`vNNl<&{X`mdhjMSp_bpr5KvS&WRb`^On&Q4Mb|9b<^h||uPvYq1mGN+${;vG4v0C$7%uRm`ZsC(f|4S>^SUnSL2CJ_G<2|7TcWZjxt?h?j4kKWYo7SR4}!|jXU)hvwAH6u+mb;A=+>0K;yf|`vbGp9e=bb_xOqhZQ*LZ48OM;a<>m;s~Q{tnS3x!5CsXv5MQdEm^34{$-TVNX7wW&>4l+kv{nVG>r`BTSc^hMoY2pnemFP^Fl9GY~8HbufvDs-I^<i%mq0FoC%EzX&k(xJgn2aM+}$cBei$+3<3bYEYLf5zY6*W8R<)4&5I*_qbMIh#e`l)X-4?Smj2t<i1uE8x5kO0CP&`<-W|nGFbCM{MqeAQY^hNLmO4zw4?yv{+mC1+ID?(C{hI!njfeutQ2T|KWt+nwOW@(Zm2?2I_iP}9oT0@gCDKw&ag<v$gWSl>Hb#nYsr0ALc|KKQYUR<5XnUM4>Q5$w`Hk^kw}WF^*a*(_?$v*`+*U9_&CGXxz!kEbbT~=sy?iMz&a&(_dBz)pT|&RxWxnX_H9~}6pAkHako>{QSivzIgrx$>fkZUl8`G;YW9bwrZ=uBi!r7}Peo2MK^)69A2KAOu5QH$$t{K^A~gSUbNeY1_16(&?9(YiQh5%JZ6Wk;TpBJwk^n07OHS!YaS&+bx&b4Kk}7nDPFq0E<Gx2vf)OPU0ZDpwgJcstn*>9>um31Xmp{HhY>*_%bfnE%IwG|kSx|6DSEZ9A9G@WdPYA}GCPo@hh$6J=o0SL_$G9V}96fVARuOAfya{6z#$pXvLVo3HJIU?x#2Rw{qRcV`L(BWN!N`_?Fc{)v)I=dLQb1Z*&#<;Xen%htdWMJGdo9W#M~IJuqk}2J-R%vXLh{Xd1E2iJ5602{EJM?Uc0@-d|6N{IVcSyyJ$lq%ZvB6yMDwq5^q&!3Ng3*dAV;JL214ks0r;0`O3P8L6O4K4UOqt^QE~JY!b{JR=pi)oRNC+Z1G?dA*jQ;wT9wPCI&hGH7+meysgTnx;0H$Vyrr9+m_Tfn+NDf=g^tSEeZSDR(WXPb(pW4Tp7x$*r4pJ`wI1j?QwHp^TWL^5yB&ZP@f@`<0C#2fPR&GRFx|s_a}X^MJY69RF1t;swJ9V?uv218A*e`0ugH@|eqViHOTl)VO9hI^MoZ?Nv9v7msyL}0Uc>I()8w@?u&I9R30q$a4gI{ZZqX?Tu_!!W;;;V~r?V?z{O8{q)kr7IzGQ{WrRKRpe8NMZza*AI&RQI%d9$@3!Q!$?1qcfK;#q$csnrrzTJp98*-2W*nK?F9Pia4)s$hzRya>>{isKO&L^IKvpz|q4Rwd$AZi_|}HaNL;c*4sTjZ`qc_w)V~3fdpy2tDdZvq{Si3s)G|Cd1_duhbdO2h8}gT&!lGK0y-Hfk`IS&<rU5!7Hkivz3>C9)F|$u?zG{s;6C^)}w?plVMM>NhSkG9v(=26O$x29B_sLjrGG_C_xDPEXcJT09&9!;esf2|1eFM$3iBMe6a`vTKNc-A|1ggf$;|g!!AFEna@o{_5F=^Q)a>WY~}h5HNc=?h|v!Qy#vuJ3nl+q{msFc+Khm>Dy>40;mj|}a9uD@Bn(d6U294tTIfL2sWlSFTuy8(VsYDGE=S>cfWr;T7=|rH1JguxD}C<|8?^0G6|$($pKdn}Xs835kIWj2-e2`<hAGk6-&M$u&IlXP+sA8V_b||#b1Iv{VID?7RZCVmtE<ac{{nsJOnkfajtMcOkZE<WC-GPP@nWy&Ed4SBk8S7E`4<wj#)kd?`D>v2SJ>He-Jx~_<8I8XE?A_)syyeG`@oDUIJ*%*(Si1+9lk0Tw5|NCg&m>=ry-;kqR*%)@4S1PAPe!y{x@g4<vV~f4ELkbhc)X6bG-1iv@|x|rmpC)W9BXrc)yQWR<X7{p~|bPE^}00jm#`0S#XhrWd=0CDctFQDt$c0Bj)mdA3T5qG>z#MLBRhN_;OU#=;)!cD6GX$>WGCds5k<oXcAKP!%Ua*p=U!qEwN?ihxPIU?^zyq8%|;JoOCMUT9vTzPT-)=>V_Ao;UegJzM;N8!U9G31Qk1jY#!b=xSYD%e&~~tb{YzEesuT$?VT0fiR$l$C?w^%fCn<?<YtI?mSL3l8ZJEiXirDNm^LLHgz7q@=PcnMjo|p$P=Wegna%?uN8o*WHOQ3O;C9C^vvqIcV1Wn@$3jnzLx==HKM@PieYu)#9ew~EI8mcU*NKek|JcwyK-W*VyPgimepA?{{=s++Ee&hhiLV0YngBzvP&vz^!=7yiy=rryuKRx1XhIbt@)*<1NRsSejGw`84oIF3I5~3%@*Ja7qp+Msp3GN2gE;hRgm;fLYXdlRX$Pes1z+6u2<)MEt4-TW2aJ=i9~rjrCnPSqmLM-`f#qLe6pqcBXW@=MbocH}AaBB6v7W*G)-N<}GGY(}Pm~|?i6Cz%z2;#}qtCg`2Ee`1;5REJQ>zx~u*Cc_ChJcpNqrpl#7K0J6={_FFqYVb1bc$>B1wp0xQ#K(Ks1i@h(@72HrxFMj2Yy0dp`DC;Vx4FQT3>abC=kxA#AN!+)ri^!(y{wAZ0?+AHHCyp0k7Pk+k>gC~YylSZ6YjwCV}buRxjczrAb`RR?eQYPa1QB8O&zSAEhCL1{RXW3FD9N76Ts!qEf=L~jmW$EzSF@f%^6)m#N;t3(+Zs#@!{Rm?0nmU>Uk=I1`D>zl@)mp)=sX2W8Q4<uOLQX<=P=*Sbx;m9mv|3O}0?t*iymQgj6huKS7JZ1fwmKU}TVMY2V^wG_TrXlbB<n3>*)vgTSL)XTfyk$P7+>egiz;m(NN$fGF^%2RMC9n`ZsZ;FbA-n(JYDmKxVh{jO4zH80t%ndKRiKbcpP-MZ1Eh@*B!OML5)6lThD$}g6A{3jjR$~`ze6rQ?ZS$)#+$Jerov)Yp2M~ur+K^MX{tuj*2ttca<@g(Rt{2Ko0{=PRZ?y8t?-fXGTT_r=Y~B0E96pZ^Iu3_>~hnz0`OfM48v1@F;&2|V|cEZe~geE$#4>s;h{}JkzF;`@=l1mwBOyFQDS++2-F(VLw9`!lb5JP%Ua3c9oJ*r)bhd<ASFOkMtKA_Wf3=awxiiYW^4XHbwf*#A7UXZoSPN?mNTzC$MUdQMIv@6;kic8FMfrfPZc2{U<}m)yOyCLy(T;m?cnZ<!RJU^s0L_VBlj8}ZxpRGB35GnrGt!Yi{vmy0P0`D8#&>!E|<F^dFs(GJgyvva_8@z|1`SL3k2(<EtY&(I8h+L+3-3(65u8o-G4^yLb%2sF98j67V7Bq(8*e&?3Wo$h9$-r)HVM>EdZvgD`mj8XL?mcAM3-beRKtt%12IszdLSREbAg`^m);P<!aN^V=mJdZ%}Qh6T2u}OAG`?L|9NS2K(YGrcqb~jn)SrDX|-JH4llb#5573h!LLdkP~>al^RjUzF@c~NTBA0By}o1o@Wk)K}_fdf{m6&xtStcBC;Ubpf{V2c8lstRFB+y<`rA`E&0sx{5#w8HaJ}cjVRS&Gag0VE-vW5lp^V5izcI)l5Qs6&A=~j2D?K+rro*ZK_>tm*Av65#ae8)&{A;q%ML2LZ_>Sh7;!+^%?7(or;Cx*NjfK_FKp|yy-M_;Iunr7jjKQqGUdEoC45QHh~pTBX>XP1i>PwmuOMni!^?kKTW%Vo;of$bXLy21PeR>N&OmL|d=FDODt@_sm>GxjCJpB$7%ZYHPt`8kC^@<XpUJb<E^j{H3VcW<1ieUmEvAE34+y#RC1V$as<1E|=}+anu&1~~Q0T4OfR7)=XAS-@*$qjUNOuM9X~IPSPjj=fK_O_2^<Wix+1#G79{URu0BY9Ip<isGWxq=^)tYr-8xA>TVcxrmnP6|>P_^7uOu!;R;#e-e_l#x>=&pT3ks-hL!r%l`?i*r4=yO{mojI&wzM#jdce|mx9j^l3c@7)RRNiC;d<U+HJ-Ex*$@H4gkM3yY@txmt3S9O;h1oOeLZGN0V6?`6ydvzr=B8bvhiAWVk09Nw-o*16<v&s6hC^z`2%ro2y&*9Offan#t>ov9oaShXc5-J<f@=uQiglJq^^9e5%B0r7^vN1#`WK1^enXp63NBaL7b~w`dQ<A?=2fHGD;F!O2%7n96<hoCW5%4K?uq9yr!TqX&s8B7FWY1y=CrhD?xt@?e+5#52smfyCAl43Y~3|C4)OYCtpVLSkdiIW!rUaA>*Kq}QcV9ZmwfndMbNhqK~I*r4#|GS%~Sf`J(+dreJ|hxB~9vJp&D%A-r|6N3>c5-&yQE;)7o3mikOlc7Ct<k+0A&;)#Bt#ZsVD!Ns6ne&FBCZ4y*JW)e=cqrk`Hz3NR~q&d}jxcxZ0*SeoJuw!US}3mxao`*%I)usc&>U)wYQR(*dCSaDub+@5FWgQFeYm?Hs14AcL~X7`P9wiL7&r_!lhMWygvovOC@Pd)1i@#To3&A#ZvM&=F;tTA*BrnVb&aNTQQ)97NHMV+=!7iBiUjb0!<nS{5y;Hko-c>vUfvoK?)?o<njKMWKI_mBokwz1NOyySzcR?>9+26SWTNb9(3(F#^)EHyEI`b{xFk+vnPknz9l!Q9G~&^Re%IrIn3Z;$Nm{_aT5rGeHPucu7xM{)BImGl)J=i2+xYEx42msnj#O{e9Jpp<(4taVDb3a*;Ncl>K5EEk*bnNoKdg3LH##}K>VU&7JPFI`uO$g!U0RGEd+DmN8JtS8T@f45zG`Hzgiv(V1gNU};Lhj8s%;Z287?;`QvrI>U7xjeLg;9CPywaV@St4`{QY@3bZFm|H=_VDH>kiZmeBxqE)mq^r~UDNTQYu{M%P+eYaWH*69Uc{c{=j-qX<vh)U2tmP^J8w%vSKiRAqXfBCjk<{tMUT7<vQF}R9~gNvcdOFb9z(dfqp?`~kGv0lEYDVhc8Ov?0rCZV5tcQA(M-I|5J*7|rj2OzDk8vti_76l={9_{sd0oRT>7{jDrcTOc--}AoMOwPZyGFVQ#kOa(q33J=xhSJ4B@BKy$BY{I~g8qM>O8;=AwG@S#-kCBC5silhq1VH5Bx=h6Opss$FanHIPRlP=7;Mr20C?vYY9dk<TVcfvrWm1rru6`Ku)?Gf_RG-tbrPg3dJYaC|A?4N^_{#ZN1v#)OoT#vB={GsLBiWrITI?~&7@%-*4dD*)b4+p3B01kl#9Z2B3$p^saXG&r}cpM6EthcsT!^f?7(#v3L}T5ogy#KumMtP->9+I~>N7d!p826m!qJyMGnw(tHUiXgB%Y8bzm6g-W_@AX?xX@)eYh;N(*p9yfk@F(xmi_COjgF^##J(<s^+Oaq}=tujB_OE~p_>k<DriPB0MYMr@%OucKZQ>aM4&uZ^&lmODl!R+mZR>1=sQr8`?KW2MtNSD{?~<2g%oE|IewcBMe75}T`{6QvH9|r%i$b+Y{#m#**`rAUBZ(=xV0gt1x7ww4$~apYq0^0Bk)WM4s#%Q48_6$He~xe~5rzilqf>&=WFV^YIyk&iN`M#}=?p~VfQJ|gebs<~>#edqgf>dKRcY!7d&+%K-hyInvrQT|mxXL2hce-risR-N@c8&l-n(qz;JuHAR)F2H2}c`<LMRE+6&}-hN4Zsc?p4GhVEDd6D^P+4YoSpNNaUvRn?5yqu@fu0A@7E35U(#dZv{``Wx~9+vsV4&7Oge-&(3V5G&=l}W1|cQH_hT|^V7c1Y1K;D%^OM~ztv=x?8V3dw<981wkK5vQB4tfV`wvK`EC)8{C@x;CoSEKd{C9X(m+3SOo*WzI;m;V_xBdi0KCJJK@c8=mx`zjo1sHMv`$qmqg^S>Iz-^;jubJ6GFN6Bl7j2;P0<lm+vt_odkhJ)P<RvXF>GsV3JA#+ViX_`<@7&`eAN$>owi6pg7EQYjz*=F^|ShOoj0m+Y<r1{Lw=PKO_kd7nciO4tsmHEn;W;xEoM6mvV6Nn58~dLfd9;NMBDmoQz3}CObiNYg_*Z$0ymLF1s4s(?;{OeueTLKI`B))V5IRLd#T#*@sy6PjDts0mK~Q|jz9{MBhZ|cqIiUS710l>Ct&%Nu}Bd8T~%bCiBnte3=qL`pg7Ntr`<vOQ>Uv-FH;sujCwrp(YsnbDCruCCh#ma(AFlxJyGR^QhRR`!=nP{N+XmG3FG0;;iG>!ebn8BY`6Ougdg?8n}4TP2u^sX<z}Vi9y_~1+#L8+3&6(NQ=?|5W72-ETO6#AWDjQ|BND%Xy7j&tW6Ff{KsS_ZGZ{}6iqQt#H;ylf$M$6d>k`YOQWS@3I)ob?rb$SPdL@#Lq?*XZ0@!b0*aP@T&04x0I!+0@Ka2svI*^ra%cxy0*|m!p%FJEb=X0Gp?Sxm`Z1!r!bITX)aArhyK_QVIfNiS;%s5??Xp}sEc{HG;S5(+zQc*Dlq~_oeSZ7Il4GHv=(`*VGYQAXly+Ax#)L?;KE?s};&1D-C$R<-cd38xsyo<7wCKDq3b0s{^i>Z&BJQ0sbOqtcvrH4UL5Bs@c;@^js&Svn_uR}!T>*n?AmQW;#_;u@PMBzNDm{l0)jVm$shTaOUqX8@3gcQ7dEA?Pr2CO9xl6&hd_><6I_MrA2Vs;3Q($hk|D^@!n6hyY;YAQ|PCXbe+pm=oXqPMRE_Tj^?5ytbx$=$}&6>_q1i)*l+Wn@jg6G}qVP3TF_QFPpWhY6yrs_!>bE?xn6p={3G{(PAx$lvFDVa`B~pzD*VNT~nlu_v(HYI-+Rq=uD2|0{?*iXfzIb{QZLbr~9^2<eaJo)ejc(b}PY{wO)A_%akGKZ*?EM>d!RUTjvUR#M|eimb{lLv+Ebxlq&waSa!#wCU!Me&Xace4jMZ-iCp)18=cz^Q0re2X+4SH|ANk<55*TjUfmn0L=BA9D&;w6*yydA+vNf1I5YvIRoyZpa}(jKVgv#Na}@X&Z0|7*8NjldX9*45t6tJGeQsGPF7iS>SutyDkZKhmTi8}8~_FZjS-)rO}Zq#*1!}cdWs?8G}f8{NVzqaA+z{SmRHkZrxzXvD8g{#rEi%CwE#DLJSq11;^dcr)Mk46<<Z7@?wJ2CNonz_AU`%Tg595tf+G5^+2Z!aaQ+1sV9TIQZC{RpOdwZHr$}JZiYNf6ay1NUFJ569GDcyn{kFCR&jyDkBnOB(^_#{n-{~b!t8UbuxX#xucDHegWj!T`s@U)->q>tWgv&4aMoeO7zYQwU=jPa+iea~ZMrIj^3;2=dM}W4Fv$vt-ZF-X?T};rl00n|<6T|YoUSIFEt>~ClPe!NdV}y}FG($~YG=9aQ+;-)M_2j`$TzvDnVdI8bzx{dEmZ;8nybaWjm^F>SDlDY=uedwuI6Y>!OnlXT>eh;1K*q+BU27C6kSr5fBOqus3}ZBV%xJLPoGZ+c`zTt0uXx+<E7}0((}Ll||2CM|)()Jm?+e!wh>dYh<Uu`(18mBUKSg<NTU-;W6*XjLTY7lpK8J3D=QpIGe6Y#A3s+{Sl9|kFh)S^ND1$)9w+1Xc_W*ViEj(yOnRP$*i4CHoVeq)ya<JO6bZQ!Wpk+KwVL#eL4USL(xF(RLj#{}~M*}*|Kshtl5D;63^c1?;0|4Zk8tMqwKif)|g1=$li5)zoKvv{Cx)C(Ne?SNci+YtOFQ~MfHd$L^ePmOLSX6LQlMl?-7Z!jy7$(Ps0(V3+TPHtJ>E>7aVxVLM)a2x2RGl?;wDN1L?_i5fh|ZnZ+lq9sO(ddGl-OfUeenT$-0zkv$>V%$C!J#85Td;R5^BMhDF(vdjyr%IH2|QbiEoGSqyuHWP`fd)>YV1L(RFDEF!82~$N}_8Ux&?@T|6J??ECt6dv;OmFOHX~)mZzEnNE7Uhe&*k14c63!n3eWn@ZO6t$#s<t1L?tPm6~%;IoK@p+v43Fecw;eP1%1(zHRN72E~VUPA4DX<D33Z`LzaKuFnj^vtZ|#O-3@fQnN(abrfIFKcO%0WtD{N`hJf8FcS&tYfC!%~&2&^g<^-F9(~;?%GK5E22lvt!~-uGY%7LOn5<Hp%&Vhqv^^AQHX)DY}M89=63hXCNdS0#>GG+bq#?qwdsO$-eQgho!VCyzol&uB@^H_%Xc{_R!CDD*a8x(33wC%gh>H9cq9}q0I@U&{JsAF&^tqba1Ta3y9nwZK=S99r`}COh2>U6L`1qNdt}uc0jR2gYE~`*K>;ZN?Z|RlvAK{eESwFd0z9V4WWwNaapH9vyEW#m)7sczpulXzwp#a+fx%?}<4cC-!(<|wU~o1Gl^IDUr)EyZ*9LLDZ9p<l71!~6buvPg+NplMSDI(R?G}wp&b)==kAve6wUy!;S?>L?8p)EYrO(8iD2VrZAAb58r$rxYq~C66EJ8R`d?Q3AF--}=Y-zjkx3ksR^(;N@G}M_oeFXIcLC@2^!|JdpU3pa`XDh!P9!cP=wHC9|rHo#I+2go2E+}SFJySuUD>Fc|abcSNQ4X-^tj`l;V1A&y<HVm@VtA@FH<QD0$C*TtlSTeKi6})4YWTcs)k~yzunI*kS#5sHP}#Pn`ywF@I~hg$hswJ`7Iaw3mYs}v3$etis#cb-5BaaEbPJz)?Nr;-XKd?=ODE08g9~IRBTTXHS(NA}v$+&UIaYI2K(q<SbEAAV<h!e(ZyRUc-~LmoS3$D=-C=cJ7f`?QBo<vhNTBLPHS--wPZm&SHB$9dGAKXW(={`>Z%dvpf3>AJLC0I{b@?MZqsbqNF9$3Ys)9=wBuOM;Tx{2NQ?Wpz#qI*r1~Ya0_u8{#Lt*EN_iZ$A8iG1<_S3`|y|JoJnwY%2%nm}ki~E}CJP*{+>oYM{e{zB%mK>>ln%bnVtB^aL-Ao^qmO0h=2C;_zpNC$%9VO1C?Hdr#<4_aPrHhi7@bK{PP#!oy6pkkY10w^2Ni2W_n5T?w92UmKWLcIBOhyI<hQ!Li0Ew{L0$QLz429AtiU1OdT1Em;Y)q7m4gqW_4Mj~*Iw*}2vC!ZHnt%X3vU3K=>r8#w%ZECDa<)tADkY)AOF6BX$9{^*IA?>DRA`utE;y9lV)zhiR+89cvp*fFNl>IwPmxMAmWVLJGMHpo1ZLrdWh}`s%#w%^78ZeG;)n~^(qP7784DvUB_)dGZi7lKBN>U@E6_U81;f#Y$uyC}*5>~9c3*Q_Tx@h))8Bu)of$X!B7>@fVG3!LEK4gbv8LUMEWXX9*+48=NGfcwk`Iv+L6L4VV@PT9+?!=ntW5mB=I)&6*xl^OmTBJCsXFrde7y{_xz(gGq~CWRUu%a-07D1AlvpqslTgTzRLFn&nck7*;x5y<G@0JTWN$y6NDP;|O6CuJ=4Q70R*b1$HJk4nYDhpPAGS+%(x~i^`P8S^TM*Hg;(T4{{THbR9yq8<Bf$yT5TZDmMukuySkP2RP-rNu4HN1(L@F8*8wC&+EPxo(=7PZk1qU`REF=d8@^s}o(?idw-6BbPqIKG@lPvYwWN>BnI+A}&3fCLqk-cARPct(+alLi5Zmgwt97@kcmaN|S%BkIW>g*==Erb1Vvufmv$Q2lIb2BIT$Rz*m?n)7Btbq$-w%TS~PRuD{OqqKbLk1&Ws-eG`Vj7Uw#EF=Ua3qwfY+%;YZsucsG$-Pr0YJisV&+RQn}Dc*XgZn(Le|VIy=7*s-#1Ly*NMr*TJ2feT056;YSmH~rb|KHxp>P>ns1w_=v(cNpL6+VI)0^%`j}k^6a#R{)ypyq`4))>4HeOXa2PFwP{F#NN%DwUk{rp=WSDvDLVNnuQZlHr6SJtO%@qPWn=Ud2jw-A~wp%(Y5_BXZVE_;gjf%v<XgnGe&r*l^0aNI0pGc(b5^3SEg5*+;_1jh)!%gt^;$hLScrKviT2};_)cD(Q;PGH=qt0=v67Fins*#rNfK@RKR^47)5{~3OAyl1JD862TGrLKF$|QpY27FDF!U(}RFz!^9Q1^NfVKA0|cIo=BQ2_t^uZ1o8n!ed<5c^H-z6;YPq+$QY=hpcB2x$Qz=6+zZ;0Z&sC^JKSq;tI}-m+1mP%=KS*4B?HXMng0!xn^DX#^M4ADt1aof_E1Hkk&2Ua*k?8#BlrD4ljLjE<*F%VlrOJI8l@!`}sth{0y#@=1)4u0*R3lic3T#tX(^otaC&U-I_z&KeVUQ(6X2-^AN99vk6{s3BiVm(cX!QHSpyK#lU1;^>GjFJh@Lub{%Yz|1tAgKIGDMRs<pu6K{U4E8<5XB3?S@f9>5Yw-zSZ^cW_swh^k`c7SP1FxsSU-DKKg%FEzVbb6yRrhkqj671|y2_I$XM&;pzpe!Zxv#M2+tizN40z-NlhJ0Kh;B3Ar~@D`jws<_;U*u53-O>xqe`O5QmLp8sHkYCBFp&4#p@#L$}Es^qA0c-Xt^iQ@hJ9Cn|~ZY6tM`_C;oL2Z+EvjL+r$v3qkLU6!%pYiyN0=QJ34bRG8Dh{>yExS$9C5yL?V-sc8Qqcupp{=oC)HVsS<rW6yuDwz{0qn@KDPXPl~?W5Qe+Wz5$h&K=>)tf>N?vI?1w_7<-GUfyps_WEVR#jL5E#`oC~Aw&x7ILrb444+Jpm<vHLB>jFx(rZbl;z0>YBkZ`uD`i`fjHW5s%}7EBbtK^dda$8s6u37(K?>uvpS_HacDW;XI&g>!;?0pcl&SlOUUbrf$YA@@do2l-g7(f5grFX*=%|0=1oKnbKTW>dHBbDUgR>2pfYv@#VLM%M)zxSJ>4`Q`x6Ib($L*3i5TPa8ya7CkpEOJ{m@hv&Hu({Sx-KccA;uB9V4;E@HacHF<arRBnHa>>-uXYlxXZ;WE<^@s>kW1ci?g15xLM$}x(|ih>x~_N-g9e{)6!WmrNj0rp4R=1re$z!9431z`1D(k<;4KkL$8W#iq*n+`q_`)a%8?-rXc>eUeV@Urb=NQEi)V~u0KjE(qLUZ8rM%<%et%fV0Xp!{&HV!QG}7=dicwH(FSt8SNix)AgO9ID24s7`Yg159OKY}*m}*McC1$4Qhn05Q?u?l<OanowFya68LcRVkf6)l%yoAPn{5pZr#aPG;JE2dX)WDxF~4P<V#v!>Aix)K|IOon!+%k3SN@spysThnJIPt}e~qJUErx#WWB*e`aqB0S{eRy1!Yd7S1RQm;a%_LNYs<eIoRO$GGh80F^(|1=I;nl<7MqUE1XeG256Wl-_H8phuFMXF^s>Fbthy1(=W6ROTh+W_dMlpv)cXmHFNUMy5m<*f38^)fD-;L6QD)q(KyGtC#Rh9yKKbkT-3dx;B{{yF^d)OZq}Yv@DX&Y>Hf(P#*<zRb56fSLAS5!;(|eSmFzHW^)YRQ()Fg;74bXj%!oKk~zxm3<sKNJ9H$Y>F>cN%26m9`2+Ry*}kdi?z?2KQ(2HhM;2p-(+CTg-TJk2wZ0G!K`kyYalBuo8&+c?KBNaFeYQotea9RW7nR#>pxxBI~-65_HIKIjl!iIY$1Nl(qo4S$*PIME*~+h#Hf5oY2kJmVBx(OWR-1u6>wq%piy5Go$^LX3vI!|2@!`3Y0pXcJydLQzl~`NJyGSII??&cR5=KFRALg=B8a>ru39#C)rL`3v~xN!Z6oF7s}2FwiYhI-(fKQi{sd+dRnnN-`L_OrEd&hwELjvRbGe-DEfDv@1qr*Y)!&85*)ltbch`5dlQ@iR^0ToPxHZnuSKgaM*#XQ_jKlbYXC1<^rK7IE;{3ICnK=2N$C@>!tDDh-4anbs@*fWnR1zNz=E_%l;goQ8c<-mkk~&s_rC;SGShB8&%po9;W}Yz&l2PAsycc<BHwCQ&RHfMrHrlif<a^d<je;+US%1sSz)FpS**0WOp7B1)!OHuU^j*vd0X@By=X$2|vaDFRHGwF}|uXN&;TAQd!UPCKD&&AI^5sl-Xe~;T>mvs#sCGD9>oI5q%gMjk|QCTFZraY?q@ID>Vf3JPyr0*M%o2v{Ks)ltxz?;bk(9HuY0lCk<_+-cy?*02_w##b3g7Hfn_jjXX*lHzO#B&NTf11nD)~V;T5QBeBNO%l}V-t49ls*x>zPKfv?oeS88_&*#=a(C9!wf06)Kd+x<Mb%<7Du-Q5_ufphgG(~eXj~?Z)_+K~cMd>>|&@)QBFNpyx3KC_w%HBH%FvUqfE}O97&z<Y<Yf**p(IIY8aK9E00*=qsq^*%c(^RT)vQ13QfRGXJs}w^mhNrlUzjjyp0^^*Ef``LA?YDgvKogbVnU4W=C!wW4m-=I@pW+32IQ<C~o^AlmTCwuma6||QD2p83W@^sU_e;bmh=N#hGpV0<DiltYFdGnLKqN_dr`(bP!;`0f2m$!4c3jnGh}fM(y)9tF>`;I^Qyu9<N64Hh5Llrd)GW}~F$<Af7+)lo`tiXb8#Zvk;;a=H1eG)m<^w50o{6>qP?5Iy4H6KPhVtefOR1!SLKrZ{C4W4;N+Y`u@Jkbr-za53h=><C12!OnW$KOp6I8N>3U>LS+oRN<70vprUjzNH7#_Xm?ILb&l0H{`6UgboNYI1yuG}M{gGz>IijnA%J)>?Y`$5QQn`Z#SMg(6#iqFDrY`dAnVeEHT<6c?!i)5ky<9}ag3FGH63g-`wCne0)VPonW2c3QN_Ql|u%%JUa@dl?o>muF>@acCuqDQz|bVz?xGH<uvswsF8sN{SA-*@hxx;>g9j6WI9%a8J)4*JQn{te}i{gn_J9%BDGKcz4Rm!8EVUi6{&Qps@Tf6rX3Ef2xca{hc-k@3FDq;YQX)o|hq^ipLmGerI`!!_z(XRiDCK5v1(n~FgUFIhw7t)Ei7C9?v(5yKp=ToRW<T7}TNGnkPtVd0u~kYjjF2t!;Wa6yB2^}u}10(%^A3Y-EP%0`0zAyQz<XEGGZyw<I5#Fl&pF1YSU6c_~iUXKu+KrN4_Cez79`>j9u|CblEeWK5a3C*YoZo0nSGJRIWzlcy61`U#jmTo9@c@mrM=E;@2Ia(NdxL$_~eT8PbQxF@o@KRP#4U~NRh+Hsy(oBK}7p>R9j0|K$o9QsqE5t1eEi^+Z%S;NelxDX7&k$!Sh@Xueg!XLHn*Y!!r!Cg2RQjwr+!@S*k4asiN<D_qUtff!Pd$?m?{Qw)$SvczZsD)*_Ky#9nV$qTu=|9J`VDsyXq!8Q@1PDVu6I!HqH@SI-V?d4>nN@BcrFana+6?HK-1F2Tk@wb{7UA2c^~i^n%(Jy$mim8iSsntKj-|AMJk9iFY}{CWRzZJh)e+<<#8N?|EShoO#F3?vqCL@;11b8(qS&vOn?h9>bS00v#p^_Xuk~2FvQ=89Q4hi8ZXPI!%I$hbrIn{VL0DDBB*oa?`;yIufL#jS>{{Z3#}RziKy~Q^{@WiU#|2r7N>CBIy(9*4=_mqQ`c=Tr<U(&1_Eu`%OfcsBgQjeNZUKoFE)yOHy0stb6;HTXm!0U-<L?HgMLavE~m)1+yJ(Qt{b`@XEsausS{U=7nf{=ctVJPAc$ROFfqo7$8R)TF<RcoQG1ySlR)bkF!ndxEK|v<10Teo(8Uq#LCqRcLF%w@EMDJ2AM_qYAzC}lBBP!hKgm>_Y02SQNmTKA#pm_V`*@ssyJKJ!9f3ytQ+xtBGHHpMS|W1IpN}g*FL5#Bq26s?&!lU>(_Q72EBsa32yE;TSxXn#SLf&IZ81i}FnO?Z$7@HaYYg&5b3Rd12c34kM`?Np^${p(e$x#Cx-VpW&d3yg3RLqoJ`+bGAI0g!8vQ{JAD$lt*Plk-alLJL&dw05!{pE&dzN~u#yx=dZw8+N4O#9IBr`ZH^2nG!gg?C+mI6F5>3>>-Ss$<&uoJn$bKb6R%rYb}^1oR|^il<z@jznh^Q2yyocVnypr|<Z?3++zqg&ohvzmBuu=e_YuPTa>FuLtfz!R-btXM9=#j%V2Mb`JA9f$|%Bio{N2wp)bV5Ubn^Dg73iDG9kHCg>%4pc0gtD<|#pzat5p;;+A)92IdpN9Wqp0d>G`G9s^v0EgR>CQFuU3@-iP9D$kl3AnUJ^zeRPa;>h%)X&W_w`vkjCqMjF%H6rh~XO2>6zAE>lA)t-*58gK)9@qk9kM-|Mf!N3OFm@>KA?ZOdc2y9VuH@I%+%PF9`coy+i}YE?@C71&y(e?jxk*8)v!QV{yK|Zz?Ry?*1f`vw46+Kjr&B8$%RriUNtgCly;HT#TztlJiX^knUp%EOYsbc;V!J{RqfTTzjRo8*toK@XuXOiM!AeUd@K!UMJ1y(KMo6w;Ow#Am*a_>F5%HV;&Za{|c~cWT&ZU2cMAfKFiC!5U#ca>}qiD<{EGVa`4WUTgKQaw(;qmI2`_&OpBj2H_Sf3AC7c_+Qyt}11td&Ww0`rW|b#?3Uld9nVRq^>gahzXgK*S=*3rnl~clX0;0YMS+o4MU%U)O8k$i>!fWfGk4|JlJmyQu?p4uiLrZ{;w)u220$x-BnfI1IB_#@BzxQaL8$#gcjihN5V7}ID3{v>ty5hG#qFf9{N4V_~bo0YtD*%rCO+I}gpSdjUL0Sy!_8TY){~-lX8g5~WFv>svRsnBh?-LJ4fxp1FU!w9Lc;}jhv8X}WyS%g=Y>2CmE;(rB_-)S3d$F+Z4tlq-r-_AGcBk?W#vZ_rC*J3L?8>-|7o^oxBy9?Xt;)$2?M8+>zl4{w)L!!WixoKe*StCK32&Zvl66eF3JmnjX#iS+#rL}k!eh@o=X_qrBga<heN2VnxLO1dQz&>`6*)>K6<cXB^SdbL(Zk^DL4KmxMuEA1`1dX)_kM)NVxOQk*i>Jc?!#_HN_J$CB6c94dULt%bXBTj!dY98M4}Av(TMknoXfc!9tUmrara~b<QNyp9dd<Lt`0&v=xnrL?!Xrn9d4LxmMFy1Y{~}{-ik|LD39Aqo<C2Pnhs=#u<b<!7H5oSKuX*<Bvy=is(I-aG1_x1XGvyZ-!KszCh-qoJAHsKnspyufiG&S+cvgGIgy4HF%ZLxQ@XCS%U?dH=+v>JO?&;*UhqoUcReX?L^Dq5e%!>{y5-6RhvJZtivcHH8zVang=M%Zu2OjLhv<QdMuL87^SaGONe9yu3~&IG9S*06ld0y5v`S5>cGUHpy5C%7Mli!obc^PI*oXU5?u=|{yLK!bJ9a~Yn4CQUi&bG8MDGM<eM~}{+dRrXp$$cz_0*XhA_ud?X_mH-3_C9;<aXA1L?-1Ey1{B_PShY!)#4j$Qb^Dq`6K+anR`Y*S~x<qAQ)5pb2c<I3zX!TYsYm{sATT(^Vo@mVr#=>!=1KW$;C3~I{Tr)ay#7Re49{j^;Smw`cVv(_A5QbUs*oMQh9~qvK*Fbnu%XT0*P;;+_U3co>;tk1wUV|o+QaTMf$ZN`%EV>_>w0KXmARw`+dTEYrxBMnmB9Ih=q*4cipxY<`6BJx1IzV2S=WzmPT}4^-+k<5NoE7Us~#PfF9D9`{z5tbVyhJHY9NlsXr$SI;3$Ua7~RAZ|}<KY(Cfxk-)@gW>uf3aO0OjBCR(u=cgz{sqJ;Olmo5Ym-+|N#+TS+=MqQADhMl6_lsKe2o*By(AY5`*nWI2OrBrZ_c}-(U0XwA(Mnz(1w~>~FtGKvqM^#a-5ZfH_C-%5+U+eOB$go-HB-j%Db-UCIXoG&6<pLzSD}ieP~;(72BO|k4rAtcAj6~jWzHM2jGP7)Z9D~Ij9SsSvb+u%>zx1i8yBu2p{rU`yLb4rKvtmE#sHko3uz%`SJ}wNY({Kt1%n{y8PsTA5F0`ZmC-01kBaY$cJay2KwUR_JdsJsIG=Ngn6lBXFcKr7^XtIB*a1Mn_sKKi3L&Rujs%w}G60guRihvaI$8ZKv`Fdy8Oe8Zy?N;=^z3A@O-c<-a~vSM9Gc7vkzULQYAC~=n&_c{DaEpEjc?L}0TZ?zDW=1{`{!L*%;o<a;kUn}t=H<wjRG?<PLyWSxYR<cTb|^HhsEKOI?4+VO{g=?01_1#v~|5I-D0BhE<W&2^nV;anokl7`El7ogSLvG^6|9oAIv~b&D>_77Cv#4AjIb_Uc!&y&YdR}#v7QX_B$UIFM<TUh;y>91zR+`97O6`OSll+afMp~S<;V&<qOuGa#|1m)%pgs3m}&yN^}RL9LxcAwW{Q~0P*$p@$sr<#g3D;`c!E==g;nBXCp-%E?!_s{6^N*Zzx(~f!%0p+9d|p$N;>^k|Z8_&2Y>FO7w#6hUulc#a{Ozc1EzIm)5W$CQpg4iAn&=ddAqQ1pdW;Rydj?7umRta@D__%^NZqYtouk0b*2^LzA`dv~)4dMn1f1Nb{%B1a(X3^<31~+#aiZy;~lGREGfBd5Ry~03}19;PNIcae1&zUFpEBVdOxmLqn<pO5qc?GSp(rdDr&hcYv{`eOTgr)tvjv;~X1uMOzUl=(0xQ&)=o@o~|{ZO97P6hmxHS1|3Qf&6MAut5S=IPI2jX!W@&S{w9E{kOke4m-zig=~vy5dnJYQ{|?5UEopW?OiML_EEE}rq_mQY>8$GJAzm8A4`eGFKL#@&Vou3)z1Uvz^@uf15P}D=itX6pXLkjw?#CH=2}A4Oc2|Bn0aB&Fo7+@;6LQfI3x0NC|9_+XK1#T(vHo)BQpk#TMRqDD#C{$KeCR97C7&iV^;tE>VqJhv(KFbxJWf!#S4BtRG8$tH9o=9f@i<b%n4(LVN-AZ6hTKI<TYX>!KBWH>;LDn!Gt8?rUbcx=bQYB!5X10zG4^`<YNFG+2D5Al!6>TtK;=a*B&3b5>zzaI3J=`s*Z}szl1LC#^@O|Lbw8L{d|$SOIhv7usnEk#p9xDx%%U@rF53<nz%MMT!@{~)3x}29)b=coFk_d|G?!NU#ZaI>%+BfrOf;$PJv2o>N*8P9#@0)d61whatFdo844q7$9TkDG%IC2FbwT`UDcyu~)TuXco7cpq253gxsIe1fxo)QcyzUD$Hg1KXCa-wedwY~rOJr>F-Ha-(tTs3WD2#@kft@i8aZMxtG%(Gm@s?rp=zDDkwR~Z?q*g7zhV1~~!YG9P>;wAq5W7=;TFb}^tYkDgVXu#O`lkzDq`E_kLte$DUnm$WKddNd<y5x*=Jbouig<IC^c|>k_|^N2+msHC$~1S5N&xzmSZfuaK$%Zw6*e%hDhklFM-CkG4rpqdAaZ6bQ1MkEYYJocSDg0+L@4l_b#%cJ!yhMhG?HfKo$%Br)*BtvC?GBL+OMvAd9=;>e`|=-m5J2n-zhG1g|HtorKnR-p%PKd<V1WlSpA!DQYFu7E3DUJ?&4n=?bkR-;u3(@JT(C|Yt(unT*yGu6LAb`jN1+Z?l`aoiXO&2BU`zhE+JVae-q&dvC5FqmvDv7$HwipN8Al{iYk}10GRr9!oDX=J04yNOrtdU`+{-2yj|X|MXQ~vYKijMFL8fWeH(@Mi;iT6TNxlIcQP5cbyX`aOskBm1d&vbx2k*d%c2t;$OWg&m2X08!TPETnoq+Y2mGm)dmAg53ItQJUWYlzv-d{?Kd(XRGH_Kz(U8_hEQaya@2kREMj)zX>IZ7n5fbI6rXHCU<?pN}AY^FCTn>S%L3|sh`3EL8Tp}Che#Gn7JY2|9XfmroE`~gu&@{Xb4}fI1&jNn!V_fEYu~3R_(nC)>BroE@EOaui`pC60!OJgS0V;c-oqxe90BRid+C|B%kOyAu5c6z+H+g{8E)34AD3gVL77+Q1Bvs`#1COoiHBAbEE=X+4)ZtV6&8$}<O2LtQcnwbZw;SmE)u{IKsfNzNE00td5H~knyaJIHq?`i-5UIagskmIR7>qn8gH#*9<9+d(JXQ_|tLb5+I3FruN50jx$2zT12<L!#@TgQ>VvAF@tdY>4VHv@mNp;QFtaJi8rq&#Z#tG)@wv>S}dHYgQg#8ZtYbp;S11)QnMF{Hqm?<c~--Rp&-a!tCqVy!SZ(7M6lRZXK1rM%Mm~Vu5g3L@IrwlWX3+m^e#_wS`JN?%6!XWeS{n4sYJ#0fCq_N?&i!Uy3Su$^Ga9nKKlpHV_@$?hAj&xF{^tY<fu(2p(&9A|imRI(NoX<~{Ckk<n<VQb)YheRKsl+b3wX}7*@qsTOVr&1R8Py)9bV-%Wb8CW^ea*<7fMowv@K-Sg4>@Y8B8R%d4#;fiLHdhtB1HW=@O-7F#L#fuDps!gCDKqY_tEAd!|pa|ze#zV@)7-#!BHneWj;r)wErNZy&oZHDtZ*<U}6;2PXu^-iO8$bk8W~ujnNy)$O5_X%1-X<D};-Z2<v4!Nb+=3Err05g~&E3J%|Ze(ecK+baAO?B~BG)B9wG@m3E`Kr_SRgzp`p}Yi304{<rI`Flq+XDGqt2BT@z{VIVlbgC3P%Jh&>$IkX%hgoqLh0+INIipxuJZL*7Y&_nce=!R4&^js{qR~H(YfBL7B7-#RW8%bN;Z+mykHIJO0qGf`UPsEEulQ7hoPpq}UZ^5bg<f;1EIFaa<a;?6pd(+$nsH16BC&{g$8zEOkJ+PZsW0jG>E<4!UJX4c3*i(VNnvyU5eTNxlJ`@cLR5@p1K<9(6WZtDlJa(EIf)J-SnSl`EtqL;&A#5ZdgaLS|v8!Lnv>bzoDaMNJ^eX}P_<H)MEImZGu<8JEpg6R=K-O9~{mKi(J|@IFQg1daHBXAQIfT)`%9ID2#DVZ*C7)%^>>vK$Nk!{Je+esfbn(q4`T~{&3bXSG((hMH1s!QB9r<!}1G}a<MDxx3@#2_Jn-g#Nw_aYf@K=p;g4M7o5ew#@xGC7CilDZw_=``4eWa97xN(Aa1ACg1#(C8qux{G_8f;1g47Sa+@49<eSxEayqtx@GM13@xe}T;jxV07AjVuAAg~GOgB!N({ovSo{UKD^u>^oIfFE})E2N}<&MZP;X`_%C`esv=4(#ga7E5q6Jnd1i*;m_?5d<17jeUQC`a5fk~p&Mg06rOp{Tj+s&x6F+9R#wR6U(+0i*urgPGu8&})C2n{O%oT%1fVP7rWhre$xf8LW0!X?cu9qTz;W=wy=#}C4JXI1T7JPGP&i#H+js~9$cpB<OzIVQEt-`kUZ|lsRR|Ns?Wk1?RJCPt*6IUAZ;a|oo;3>O&JbBpIR^}F0izY2kSsI<#7+XGilSj{E0&=<t2U$~KdbzcWX#M;b58FlMxn1=UoZXP5Ad$UK#`Y=kDEVp$X$1Ox@EqmetnmrP=@4FXv8jqs58zTG3A7lm`A0h;3g8tT4i&3&*#o+;-Job!_2o}l{?Dr&6Bw@QWje{D3_M=RffilUuQ;C`A$ibs?7BWJcK5NIF1bq)Tx%e)iQV=E(#5n!4jO&zhS)(%Q)b&1}vMh^`45gp>gY{)eR<#Asa(l&Tk(Ol)&#Vwk%`-t$ri{Yk%U>UQ4RRq(j^q1Hl)VYWUrZNwu!Wve<ULuW%5vkISm6Q$woUy3S3F&7NqZwU<f<gwgIpE~>pSMO19Po5~W=n`z?3b#Gg3&e@TQrO~m-2QPYa7c-`-<@lX7<Xtru=m0QD4g@S9rLw10M~um}Q9Ni%oLVDsU$IQh(6zZ48xIM%Fr!(W1A~e1qkj%~&Vw(CVks1Sm~{@}(ZTR@W{IaiHrAKu48~yEnnN3QbIvdjHIDC!xoaE09GlQl*@e5=?2Ev@e*##%L{)A~FUL|d)5qg_s31Db%NEEG^b4xSysoJJ&xHIR-;1bbc!ssG!^*Rzs%2@hHYgfZ8X&#Zel}o?92?Im-N?pv_5j9Q=-!2nSR&8~w)$z#4`}IlthoH+GCw*w6z#7De70a-1d{F+>;Dr*jk+WS6O;6#w~>B*q=STN=17T;G9L&PsytH*L79ShM#}ULRAtB>_ID`zV#gXd#Z%ZjfY=TSp1Q=KN>nq7is3M|2U1Anm#_Kybq+%~B?=HT+pX^YWxt@3DK)C-uoOE2X@P1dr_z-AEkg5d&&VJuD%cRNpKa=}w}wv|`KI2cNCJH5Bt)YSUA?bSpCeIIwv{&ze`J=5vYg6lr1euXJJT4%M8lAqY)Ph4?KjiA;%rn1O>7?OK#L5ZF)Nit@aiMqS^I*~&ddr>%umWN;#P(Hl^Bo4qqQ%6R%`My)?)F6-Z+e=7NOq{kh8=FU)WPlVWF9#`+GaR6`2poyslp*rDq8DbJw5j3e4y92a!$YsN+GNrXkH@mTZ#n2{_o|Rqix$vJxwe(e_zV=BqFWxysfsGR7p{Lf3{W_gb*5u1tC2-k%?gB~ZQ|d5HCnOum?CzvEu~3h5Vwm6xKVYgRYi;;%l#3);x<yArVmRmA4?_Vj7l#|^i|<5v7wVnQ8GzP=4!XQh4ZO|YUF7lmw&=j>#y#Hu<8Gm7mUo32{px~0)%iqR>Pgvpm7J7fHY$iuPcY29nRGWTKl^$dMCHQRUFdZutav#{Xda_S<n?}oeDnBPS;%~altVav1^UEWya5!JmsxQR*(`U;*NKmKNk#cVVeE;6)MR?L7HpA9&wr^<h}xv7|ABz^^~e>NJ|e}x0hmT>=5mkfJqDqq0))iA(oQmRS}ae(?E<O4%yi3eT|1_rSLb>(dr9x)T6h7%Vqgf87KOj*TPs|#2TQi26f26H(axgMlRdB>lU!x}*wOWXEj`05GlrFI6|={NwUg_4-{!-98ekDdh_&R|!ty9N-0T~OFN_mO>%5!xa7R8nUcqY^P737Bg#&a^C*`RC^yPMUoqMp0k^i6zN4l0b(~h70<ZG6q$|hDu04L7R{V>W$K6U+>%){@DiVChR<pNq#=^YEoAV1q87Q0!YkmTg~)uY$b2{4bLiFO&9_LPsKKZ6{OpW#W{1ka$`5HQ#RXjTvL2aOaRn3N;g$BnOTw={AZwbt}V5IT{8DlyV|dF=Y!sj1>Q0gV~tapZBkK_qagOPO0?8kO!y()SkPsB09oj;CvdYP;T&n6HQ?6VvR3n!ub$tpPX5XL0;<494Q^^WnJ)$_d>!i}cb>_n(3q<(*nqoNuJ<=4?ORT9vui{i#vETBxENrI=f(CsNHnGsxLG;m0VIitD<D6m`-}X>E}f-kXRbjaBwKtDiglZSW?0obki+?4QQ$VK-Va#ED2p%?57vrMLHitwt)fOyth7$Z0I9_Zvhr`bVtyecPo-+^pxlItbfkx+C_~C}kIwZzlv?t1@W<VUCNlvQJxRgrY&DAhSsBzV6{oO8H&3S#{!IE%c0_MKCqGB9Y^H(aGJ$77c15!f5KyP7YlTKMO~8P><rA3Vws!Z_8THc41qE2RyX~EGE7G>aQhp;)DJUj6QX|DF<FCCqi0-V&@)P=@`0Qcw*jY0QoIP)lo97h9lGkaKcen$9Oz|b3#C_50(O-!TfPOXOu#5!?+!6tz0%D$EG*lT#?O}Yq(>#Rku%+(=0n$1JDOPk{eRxb22_nbvm|46axhUI|(?2X4??03$S%P!TMmX%-F>H%D$Z+0PR)w@BWX+8`^y+q!Hw0S?0DV}gWM7vOd8#_QSfQ3PogQEKSEF#ycWdB^hH0W4RwhF+$N#ocbOTK~(GUc!2ocv|vwK2o!VvolL3OgUi3e+ED5!MaN6Ul<(sCwkH(fsP`WghvU2cC4oI_KGEX?ecL2xP;gLj?PlspGcycoE7Qr<=j$ThLILYsK|GxjU)K+g}Aq*CLX5bCRM)IwiDn5D+bILuG%S?dA0TV-M&5JSC4&FHpQb3$_X^27$QalB->k%r8jVKp!+AX_y~B-P@@`kzLz+hqiVSpkOgqck9sa{#Qs07VQ;NmN;b@ZF1@SLJ`p$u?>tEc?&s#$k-;{)%xUAzSRruc7)XDIjntED)0bmH?FidGw^j;5t?!Z&kS6TKfC@OGj9k2!*`$`F?DwYieHnpV#hxW7r*d4C6fK;*g)UOaGVjU|Uq@)g1|L%~9}QC{vq^S(XNRbQMm2fA?>7Q`r?=K}tVNFqK+i^XjY3L!CFe3IO9%DVNU+=yVAKv7z*T?Do2lafj;PyLujD60<TN#BE4E0pnb0LHW=MHR1^0OawT)dUJg7>j^3#6o%UWW_z-~K^MLCqJtmHBm6_jeX{E~fE1USk`svS|H%tl6dfoRZ3rA4X}c=ZGH9UVeV)?zkZX|`DK;icVF-qlX6#iG43+q;TlBy1ZGAFkRp0sE6v`vIp!*T6BwYKt&&mGhqGL?MFG{(ZU4eQA30rYO$yw@um8m-_$6|9iVfZHhF)UWIYQrc5K`#tD&eR?N7$*sc73#9vi=*75Ni(92DmSO)X37Z|z<y9tD|0gQlY0=iVJ<~?cW9^GO=(w~ziUFLlV!|<Z>Ij;K$hjK<N4^i(MR60YnVZA2cA-suu_&C+<dhRV|+t%{*Ro?h{kfk^_04JUG5H!qV%(j@r7mfxIEKt0DiGw({qTeZQJPQc>x$}U;&M@0sZ*b`yeDavOz!kh5gFl%{2L`&f12om$vEZxcvxgephvBd^p2!wVJrH8#NO()<_q2K@u~~h5;;=Xv2XH$?(qvfFT>z2RU2OJ07T&BEIgdpUX4F)_df}=1PjPvC37lySkitCxNAV06UQ!BY|{RP17``=~XJxUAlK$jB#AKN`<ho5TdgxtFopIkDRD9JBKR(b1(oLG&~%Ti3IX!JeGu^n*3zJMNdePgvi3?U|}3G#L);0(F{Zsfq;Q=V8CXZ0$I(kqF4i(zXc@a!2jf~RfUF4eJjaX`v_jqrN!uFGABNF9J%QP4mQ%t3@aALf^}FHw6v9NKX@HQ6%0<c*&8s#u8uzlfsf`J^jpilKKcN!>saWBJ0xgux)Z&g`2-=5XuT2?klG_5K|<pcPjvv5LD*fR*b${4s?b)fyVm-8Ttdjh%vm?XyiwE;bn@6tbOY6KJ2DW?XRFB2|HbrGSmh@4nSwe1h{e{fuQ+moxI4P~=p{rLQ)06<H<o;gm7$~pn0J-wK?kFB11*)-Zjfl$g=}s^B?1e>9nXkwo{>S*D=7h3)Oi<l`Gv_WVauO#ql&-FD3l%UJ}ZP{(<JCn#F##liq_?-Ld&oADnKu;2>Z}Bg@qNkdT-6lqW{+Xr~J{=_viJLfom$|Qkym7AobpGa3+pd9tH_2yZy0@9H!5ct?7Vfnehj+<!C}@kt(u8r!}LpzCk`O8;9&h%P1ny8eD{W(bTe}M6mE%NKc?sqfj!!L`B2+5hJZ#gEgp30kwFSH^s`Znl5}rMBg+9=>QkFHKZ39P#=o>S`O`zgNhmuqW*oRpv(vp$THrc#+g$PV9v&8pp6fUKCfs#Dm)y2H&3E!1Ek|IDliQdsTjh0+;Jvn2HXdW@yt154E^_e6mgLSvh?rZ2u+ap$>je8^@ovTR&de5YA8pYgWRNgV5N5emoTFsVGHaJP^vojk&ssw*E{X^n|mo3`aqP@bVERp?uTR$*r_Q^v)!K<iXU~yt)lTN)@DO<?5p-qwhyAQ3Cn}y&sI(F=N?N}OBQoYdLcYg+VLqA&-6Ox;uqmb5XNh$?r6NX5wl9n#q!Y@XI5u#Z9Lw%i#*Reu(Oiy*g>qFnn(f=Po`W*+DThvKZU0F5k7RplG$=Grbck(7EDN}t~_Q3b3;aiM_At>omdZrb#O7=?d*(Za%AatsBN<pG8~K<0R-G3vD*hNq60hhOP^bBwest;|7ph0Wr8|04IhC#t5V=2HQQ?^uQMpnedGFng>yG4=&NVK=NL-+?F`xXS2Y<3Fdy?oR-N2N`Hr0~p<${UX6!)Rs%U(sw~6A*AOWT8{ZfTKHMgO_L#bGtANUyaj*KNxlCQR6bwvNTY+9A|!7_v+Ccc$@CsQkp#^#jiH3R6I!5s7z`LG|SK<yfGuHi}99{0P?CNg)m9iN09J<i2PvQzKUAwmSuutoE)N?rt1e+YGe0=_6E4$Kkz4;I(nyb}5EfGxod=Niy(XjbxHuN?rTz3c(DPkhb;nI|eWI1iSlxv%tU)0~~DKfPhfN1~(JKi%rgW?~v0)r*SuJMwgup=7wc=JFxHsEM0MVlbsP%m)~gB@Zuy7k~zPsy1laMkcX&iKAI6neWNdL<YyNC14fSyg$U7(;)GqS`}?4+{tt?EFRP0c8G^e4fkmulHpY~NiY}=ygoU|0P`iMg0E4<5(nz5Q%GSj&G&nP!|}@+Lnv??!u~uG@xpZW018gZaZ5i_*1B30MR0svylHYgf)82<$tXh0t3(f_-8|aBq&14-^#eV3GYnq|8zx*%0E15)g*<;i*SZc9y_x%e>hAYo^w{q>4;Qr~LnH3|t5Cc&PKIb*FP60sz2yRq{s>ugd(qs5d(hfyJJ{T>-6k~m35=q(mvbG2s+V-H!<88o-J(TL?uQ}khAYXJ)NSb);@S};#ogmgRHBtX;St|F=5u+0&;$E~b&n7K_S^^Uf~2CSC4d^fFl%U=RSH%q6%|{q2%GhX#nVv7RU_*r&n<ln&P>TWxQk~!HYm}TQZ$P}%acI|`iCn-`v%Hdd&%i~$Vd_aX1;O-J$R2Su^I9ZX<ypni&G8=07j<s3raufC(=Yri-HV^o;W6A(r0QuFp7FyJMm2vEB^7b13~KrCD5;;_FYDb*r>i8e1aFCtfRy9Ec;fBNSg%A`~x#x@3{8dJrU>)FT8q}b7IZ1A(?giF?$P#+PPA6QNLx33)C#_MW8gbbWUWOEr8ay()n7bIy)N4x@n*URuJCmcUIr!AA8Lq*eEc#r#Es{xcV_7Z=2w9%E#jiKgGB|j`O>B<&`jT<AtVM2*LQC&_MF@G*jmudP)G7_g3noB?$Cp0xJ<bCK2B$HB@t!pEk1QUA#bo)6bBhA|~?@1Vj@lLWr%j2yn-thOhr{*|vc7Ud6ck9(<#YLt#kYvUZ692L}iHy@o%i@b?-m=TxdTHAZRuun6aCARNOTB3TH_+Qoy^Ww!7pKXQIgOi9+iewuoB1U?t;LZjH+4*0?kyAWSX1hB(75Hv*<p$*9(9@n*m1$d<;k!BpV=16q@*}_m&p*X$F)=#Q?`szm9hmLF-sp<z>5@MY27z@9LYkI1avp+T*;Gwm;N@0SMg;PyX!2m<NHb{Gmc1~uNQkcj)l^9sBvR9c=?mim}$+K+!NDwE+Y?Di(&@Uji!0<9>3nVDe1O<I-rkvc}y!4UJ`rzTtAftedK;M~B<ePhW<j<^&?eGis@Qk$3^rkftp3)K%Z*TAK4Fr50@sN0BuqB2wRuS(Ba+-w^m6>pc;09$Op=17zd9xjz6$3DS>m?OPsN-2h8S3~*TUh;qG#adVO#a9eV!=fwzSbYpz3FhT(XVi)S1poghw2yK;Cv~ycZL|-byWb>{SM{-aCR75I~P$p6j5H)!yva}3w0TlTTv<SH6+Gzj~0t@B>QCdpv*%okuRvmj=UAkuNxwIx(CU;1tqr<%MY*-W}Unf&U01BH?l198${SU?u(g-!`|W^zP>9~1h1emk&%F$2I!&qcHfC`CLkU~2q=#B4(<&A812OU4{e@phpeoufOa@Rq&*9s*~j=mff0e(Fe24=@^~qLY0j>Xu5Gx_j1{5(#o6L^q{YrbRbvz+f|(%a;8dn@4)Q9xwr)osPS?+-_Z^*CO*CjbnVE)@ZIm2or2cILD8lZgk2woY$W#K<a#y11!R~`cq(FK;{H1(aC>AY~W0|ntZx~xm6u|0u(H-I<o#nwTEDu$XwH)GjFeixAuXIjFL`G9TDJ3=#-`u;Za$>@UwfgGW&7m2s!+kcHGe556)1yq8pC!)B8BVTdb>rXw`JKWjV@GpQd`OzBr7KOAAj>J)9w$=$MHgZ4SaogNuYgAR+ai82Kw44a?qorrRJiG)4$LG8zH#kUUW16x|56G}L~a>9h<Kk#@O+|CH-6g5#<~b63jEEO9H!8ZLw<mfSksq>e-nl~1|+pmwUr^i-$y7;$V#!KH7*adxxpENg^l5@OjR|z^p83uC5RV(SWvmKc7UtXfne>72YZfrkFCaHaDf(ABd3gmh1`|&Sn=_-5@1+x3xyb9^!pn9-24_{-B24ekwbwuZ9xw2co!aW3xbbrdp|!XP?B`K@RM&8#tP6cj^g~n797*R*gLczaA_0@wYO}>=)&tXjtDaV(6r2X`devi6AjQVnrp!H+uXd4V~N9;2!25e;7&%c4gk=Lb|1S7#_^qT^D*||)(!0M^tpd1WM1SPxViC$eNO?@J)aqEPcy`XJ;yrkfj1T&s9Et2zO&DqffgdY2Pz7|cmtM^_9rc2Kz^`5RKafIK_q8!o0zQWLeSs8T27jos3bl)qJdWrQm!N-$w!UX9?rc`du<a(wMN4Btky&|b!)%`J(tl1)k2^O5Fa8qBw6kZU^)1%(n_kyZM*^WyOf^i|MR2A5~(*|Wgq)V2I1k~5Yl+qB`GY>^bA@YnAe=i8XfpdjnMY_{Wp2ccFK{+!%VUE+P3MYh!#`i6&C_RwFd$drp_>IUEl)QW(74Vp6&j$f-RHsDwU<ps%f}SA^-Yw>}_)^?va0A(i@#N#a%p-72=y9`xw1w<;p7}leOXE=d3`+%fJBbo)JM{W&#vd6h7wZkT>0Pa4s@OVwOll;vTF4Y0BNSAsZ&VaKOn1(p>u5sKba8h5<5B@D;%wjwqszqtD&q0dOq?=>t<$%-5tC+ulF~c2Y5qfDFd^0;oG!@<3dGIUeVQI3!gja0F;p<x+y3E@{*TVrFeIIXUl@WG*slyvA&qIu<|BYs8wN9?f%ZvaJ6n#KsTu`Uxh37Qn0m<GyLM+F52ylBkoepFmZ>``IW@26FizjPWe#dDHIYkTT9tB6qpwnc>J3hdbb}Z>ESoFbxK__Xluc5@m_a3`Ld?sj{09YQ^slp|y`t0IHxmp3ADBnzJL-fE-*U&f{<NXxQ`7NO4E&KyQa~aZ^RC9n30Bf*cZE-e!GB*@zg>DLubP(W8b(hx5kv7(tJj+gIO2$M{vxj)3ht_kPy~nHcL&3F+%Ro$&#!tBjo7Ak-yst3HES#|H^@j6`tmB48*b9nPYQnaMxElI5aQk11}-2a*QN;8ptb$F;(00<So>KwMJ7QAAcc%8wOP56ZzHHDVDx*D71R7^NrZbQ>aZdb|onmt|9n+k3>>vzfNA0^YE@P#s4UC431vw#YVu%AmC2wRk_bd#sN~gn`)ukT~ixlyV7HXIS-67bAnFYgpC>?nb^YS|cbp!$oJ5Lp(^euN*|Mlw<}STjwb*+k-`aMI>%Qg{ce)2e(rJClxY|ove`Zy44q(FzDWhu^_7L0$Of|^&WV9?Q7d0$FT2NtdY=swT$<;JDOBK?%?B?J>VMco-L-`M+S36TU*kJxdtO+%0$GtizlEMj4n1?hg6)6+=0GU*R1HpzzG+IvvCbLlZW40{G%YYECZEZ!@ve7yB0AL;}qoOD}ei{c<ij(QBz4A`6!~qzzK?P@z_xac~2`ptih0GfUMf2pSe9C<mJy?ROO9Fq0|1Ij{4ep)eJPkPc|q)p|uU=0e5JB=|%?iy!*~7e0#;$J5KmgUx(S}!xQvXT1d{@t%%<bRpJ`!rBYQI1BOIiifaX{2^5}8=))(?b?uoGww@y}Ar>rQsJ9(43o)w|8kHfsv^efmA}5jH$r0zwF<*U%a19UdfJ=W0R`n|1(B`xN%tJ?3o&iZ)bxkw}O`a-^c+Qx$6OH>PN9_Wh!SdMhpkProV<lJU@>99R?w`We+&hrlabgnz$yGQP*hZ*&5o2dp%ec{xdc>@GM15dtG=@#~Lj|aD0>P%&-=6(B8)&lX490Vf;|dC%=n+Ifh4&_N<fm_z(}K-xCt<=82aQyCPDWhgw(=|fGx<GG14Z^ShxZVXSyB%{E5*}rkWxw>5Ryew!?SLmSkmn}oO0$OD1-rp`wVQP627VRurN1Tn%;$F-M2v*S#eg65X{AJD+XkcV+^~1ELf-0)56(gdQ&JXV1kd?F7bnc3^9Z?&d`(a0KL`8A#@};EjYj;$#+qlSq=#@nWje$1ida6E?{04NR*~WSh^Erv?bZ6M1Qd+?o;C6>h=kkRDc@+d$<etS|$YBfC<f7`!goY7&#?|nnW}?V}V6)R&OY7vz-)Cj>O+xUj-OT4z2%lw%U^v`CPGt)aITdDF$<CGVq22QZy3aRP&`}ElITE5F(dRat&7GE8XQGSE6r_-NHPs6X1~E#~$wtgeI`_-X~;kE-*F|Gs-ziMXFn_n{!yioj*sUf@6g$eqqRLe;khZPfmr7J1&hSbc}jK=1-u68sTC>v;p8bc|u<N>ZmEt(^*jaYPqA_R~+_@wD=F88I}-!aES>oDVJi1j+zE?pEvP$FH8z~0@`HVK5OYp_aiO$)?y}tOGtCjiATSv4fj?IZN5wxA9nxww!h|EBgGkNsBY_Dhr9zg&0GLIfK*f6z`A(&^uiAsO(uKDBR{AGm;uKQE8~vf1?Y~TiX;5q&QjeQ6tHCEmLqEDnxXfUcg9dEC^5-_QxlST-Q-q4D|iP#L54eY$kg1nFeRet(hu<o2}Fu-E`C7ZY4O8s28(<W#*Pnh-cd18#w=Lv&K{hbvm^oyamDrj7D4HCKo`V%hWs3)AFR>WTCMK{2b{EH1X?vjM)_6FwtQAZr3y$UOdpsR%RK#5grmrpL5yQJVPi67xEiXf&wD93CW=r2o>;?KyaG0lJzn-qFOJf8kY@IVnhPY~lA-D$NE>TPrwM}|e85U2PUakeMixPqI<G~!-bbBf$;hS`eS=2OK%6ZIqaEY)uE&Boh`o+EVY{C=HDS<=^}5)y;LL@EvLc>(m}M*p5qzky_@8AgAH%E+Nwy8;M}Z15<ZC=ieHlk)mR<q*X=03P!NDXyf*B8sDM2k*>15)K{Znm1!<j$9Y^rGgK!n3e5!{YOjcdi#(nJ<7S5VUv8kORu{wgh?9p(<5@V&Y~bnKY#A&k|Fmf{n$#_No)T%6t`DOEkppHwSHZtGUgIOlhL0N{SUEeyciPde;Hh_T~K3JrP6qf}lD;s%t{{#6oAnt1${S*vl@?*rkYSQ(rs89x9`Za}kM7X5$cFC63fo~(Xcf)u`9E)R?Tw?a)P)c67D<N4zbV)_dAUEp4hc#GkRq<1_>2kc32x^5Fkk8(mt4F}gemfsBQ*5+2a&#HfRh7aX!Y!$cONYms?;R=euz(w&NxId{y!-iFxJaEZ}4NPt$4mChY+IE8*F5C`L9MOq1s=s*w_+pkKPfMY|{^%Bi0zA&hJiz6*Vxlw<9arf1u`A+@?qM)Fphs_Lx&Q?TVZ?$8*!x$hZi%agRYR$oQk1$v{`+u4pA*X^eT)7c!%5o8v@~uVGRxezui}TpklHR<J$*PL9fo5iOYhHRNv}?CsFd}%;lVG+#wECxC48XD7~jJ`rv3k@J-K9ZvQXlULjLLk3VzK5&og_1eA!RNLOl9M1-=x-2i?U8D&pF<nVte}{p)AC&OMVQyi0#M45+h2ZiYr!_i(0FK)ng~9|T$Pe&dz)uvZZ@YU7T3JLDMHziK*e<%lqW@3{i!Dz!htT$F$$<3xpUPN(s35A!R{5BweBRT0w*$0%3?mo0$wlU!p|lp=+TYJ#Ih*b^MhT;$Qd%oh_POuLP=>&kWMs|{rvho=o*9TQrdj8#9IZj-%(?8pcL(y)W{g;P(Ak+me=EPFDf@d(5M6XCXRw!kTv3^0GPy>$@DXyX);wNh-aOO?22zxp}V89<~NfcxH-It-bUMDhQzpgj<`#;pv&q4FOwafDn-M5$d7XV}T)0x({r+;q;`DUP3<?m>38YlYQouc<>ft;+JoCF77C7no+w?QH4^xO>5oh|ityY1UNjZ9>R}I2HdY+Sc;r9aCv1*jabwHn`)>mt3L*AC+|kCuqYl-X@1nnDKpN^9>^kmnS4c!wwqdF??-2htu91kGeye9jk89No%-D7NiTYaF3LxNohmadFFQb46XWe^SS7Q4D#7XZeDmBO;F0LzTxi2<pC>i7WcO1c|yLER8NKE^QyhQ9HU)~xcMw~;?m~FEAnJHXdbv-ijmX}HzU?GF(NVteO-K-8KZV-f-3^sZ^_B5sdZ4mh~*s5nCHuvFM`x8qYXK@w{c7jZ}bJ$lU8WQ=H#(!l#Au|v@{9?_p}s*GxYJQ31@b3>$)v5%ZG?v1(Hkpl}6B$zcv=YK07>VUa8JK)gRCtEXT+ict*DywG@7Has`uSqk2px$yZ<TqaFmE2NgWDGz3C6m%FzhQCFZRk8;TZ?yxy+udp9NwCx{dv!G|)<urY@8H1Q*iLlnSb~V#|vJ0Q~WekA)?ZgQYZWTmI&Kz_+WNw79AVQ7ai8Esw;)B<E%=s|Eb`)a8jx~T7)HRQPcpn9lAwx~<QM$fB=%wUTXl00z(Uw(8VLJ7KfFR#5U9x`5<<Hd4S40gUu+J!{ou0AX*}g<m!NOHs81F;z8+5tBRc8*{zX9zY3Cq9gnvu@{xAAxtHj?Pu3)+PGKI14{9qcF)K?pyKQwVjun^ElG+b*1%5w%-=<JVw*l8t%g*jr=9;4iizE-l)0!y+f=w7r=LmqGUCxNhhk9^rb7o5tACaJpCMHEF12AZDhsZi^rIRYaY;LI<ohP@`l>fER?Jhk=?u^0?d(VMeNU4}lga%h2D&5lda~<fZ@~+e=G&41lLke`~$>dh&^AXnA1M11|WYAfQ#FU0x_U(oYlmAI#j&fTByf)wvH~^dc_%+cMIRk_`jljp5@!0U)34kf@1w;JNDZo&_kJ5IN_||ClxM=;<{EDu3{nZK4c&04k0v`_dU+Zcg>5l-jlOR`oWdJOG{tyF@raEWYqx1+v}^>ucg{dEZcTdQ`c#7oc0=63ghEA=$Xm3_iC+v9RO<H8z>yXlEMnVG`<hxlDWrG3$sFtTqXQJ{g-Qxdy$Vh=~R`^Gys4a*Mpcm^CTjFF#}Fhn+`>swE9;kCjZ5K&(BRT(*oBPuGaLp9nE0hW^fost2`LwU~*6O!BjZmrgwx0OYj!hv7X^wTgTaz=QvciFrNZyY@v2S^31DKsRTH*eQr+I?C7xF0_0CgM5CA1rG^qcCgU^r~a9o123d!0RG{lC)98H%f4zo^>7r0K`WPZ(0`|G%J<<89N7E*S@`@UKg)>EK9YDOs0W~6%Hqn$aU#0>S7N|9m!An_+gveORqwADqKO>eC%KTCfn$+OH~V+*YqJv+(~Ixwse<q;hT?7r9&F+?1vCRWoxT+KWaY!BETdv-uN$G>i+*)R_HOc`$<+I|me^Z&5Oe2?r{uG6K1}7ctXGS_pPFctbt2g|X#1c(tHA9&!q{VI-KF-RLV{6XBjcJ(V=YZ$i3YX;r5kt3Iht5%1jnyMNVL{>g^f#L5MV2a<3RRcFWaN4{hyFZC+I=0I^Z1gGP*Ug0b}P!!Y6~jym|~z3C2*DCl(JN!A*DHNTA${iFIY6mIpE?C$E4CeC!OZL1`Hu$4|lLHpZ7gB^q3^g#Q-|E`XxxHZ$vGC-w>W;|YqoPmXxYp>$>_OdG+-IBI(StI!F>S$4l#paZcb`AX!T;G6zAV@(7&oYRj0QV5RSfsYZKH$UJX11WEaOPQMC%^o4M-o+7=y4dyG|AL#JZvKG~9cY~En=OVhVriVs1DS6pD$^C6hA94pBNI*PF%prLCE6Y(NU!&PR_qNG9{2WF6mW$b3Q3Dh$fZ~YGcx6o<lx8oQf&W7i_dZNiYMJSnO&;eIPZo57D_z;af~Aij6(VqO7WNiz_LdvsMqYk*id0@%4^T8=tO1Xt~bCY@H-jY9$_{k{XEVBzdO6PPB7|eLLY468!3Ec<i#@Z1S0;3*9U~)Z!dI=t`2;S$)ryk|C{GY9}xsOO}O2{eNo%}5~aSVrzU6>9$zJ-(YaN|u^_@zQug#C9d{ge&(qtW*gfNoqN?>h8tBUd6YI?GaKHv>EIERFQ-Yog=GtY9{qOykt0SHseFBx9^worzkppZ?RghG`4G~WZL6)i@Z11v1TBPRion#(T<b0{7CAW{dT(!B?4l@}+qN&23^?A@+x9ZnBJP2<m7ko6oM+k8Iuz^5wq`1*5=~=ZwDf+^oq#FScw^|RK0O6xxl{dfv^EaB$!>2FMqNpKNC05ThNl%(6pvd)a7o1JX#u>P9Kr4zeui7&{IS~u0(hPEpcFJzXRakBR4Y83F^M%#2bJ|P)!?Y`#n~#eC85{;d3@;v}T<BuFmr4E)?K~AK-JF*1^s~K-#JYe0lK=0T=;ticf;_^37`7(`=%t3*tZfB#x^jWP6%|3T8bPA2KyU*kk4hhE4GI>VA+$>+q<^7XvmKkuLmiUhJvT&E&b*U-#_7+Yg>f`$^oXHk`-yISBmI<8t0YJR6r0B9NMk1l=>OOfb^KnvvFi7MCp;?Ng_iR#P+x4>f%^b3;lGXrLbT<$FcTx|r~dWBzDMKo%24#XF^|o_U`RFTq4>}$yhF&}>RS^qB(6Wdwwxsh*HZx5OtEI3j(Fjr??WTld^pc&&;ZMcaj08{%H>nFCWnJcrXriFZNB-$!j2`&Hm`HEMde!$%{5F%I4n1W#9*};W+5I$mnTXmenF1MMWo5L6Yg<t++*m$I-X9|fIhP)W>wztZi(2idi2EZK2QC3oiZif4go@qBY#37oH#kqqf>CuBM0~g+L&(~La%!bko<0yU3e1+wToXzVsZc3?JlWEgc!pih%%m<M=EHexOw(W;rcTD!<`e#9s>^aI~6oXHl>RPW8?Qj{x-`t)zra6Wn|y5?gS;^Zs|3AS>}`u@)Z~ZY4d?@>F5p9nP!F2djrKw@-q8iOD_}b_U`oxNKWy3uR!@z3q;YSda!N~DvJ}criCYikZXl;uds4X=R2Y6$GQgAnv|`^*((HDU6;XOR->+62PG-8?sxf4Y0MyIttD%f8J+hG$7vc$I6-%m)cQ;zChL|DtF**Rwj|6Xcrq1_`T|=jrIMWPIC*irzKjrXZ=daBs_|+kd}6st$USH7k7Ix3+ff4jqL!Z%p{qJP?gd60U+q~ERji~mE9z$tDSOhQZlyXD2-8ouht_lVNa@4(fKxN!qJMeB*tlASMcslQV7CH1a)ATZWir%)dd<b_0sKIOrN2F4>}8J$1ZblIg6CG_VMwZS>moC^gJ~$4tC^{`^wu_y?<=;ML~c61^NaoW+#+)NALUw(>H#M~i7~ZAhOPLS9{7V%UN(yB%6@Zm>aP6&yA!Sv*+)5xQ=;9dm!pOOMpMf*H{UUN%Wh#VhrZ6(Ug!dy;UD3={($$LJ$Njs7(X%V=&VOPc+h!v_y=JNN_}=m(r4^mPAdtac{b!-IfeQql(0?*x-8wI$V;C@7ZI;@3qyn3H9Nkp!pkS<{zG&$^M?mD+J~e5u`!MkKAS!C4QBuu%`r79xk4^S0fH+1<1{~HVquMCgk13_nAr_~GfH=W8Fl5aUR!d2Kt^Q36u+GOCi@sk<+z?Nuz%T&*a3}vyE@q8FU7a(TIS=E(ct1Koyb3<*VcrPeAWQeEkc4M`QY^iQhI2S?pG*de?<UH#HTegsNYbD)TuJB>Dw#>UF8N65u5+wh&Ho!%*TRy>TC=e8BGqlNv9se(!-KmTu}iWx}n|BRh$AImiNFqZIjssf+EElk_)U|_C~Ax(m4THtBWYH*q{~?Ipsk^Jw2CRJ%$h(ZwbKhgGn2&NS#(V_lpR-*x}*(dIl05v|y{@2E{jo39tcoCPg&w=Q$EsMTtQ(e2LjMwM8g$+eUe#jeWYo=dnW1uaP>8Zor{iwt@&qhGb?kj8*O5n~e5JEHzV#95Nd_!skg!!}9%nS(h8v0>q^n4L7TA`OH<&fQB7xbYoXK8JP9#wX0l)%MYo*RpXrs0NOZ@#$LuhJ+LW6qE}gl-giI??HOc+ZHUS<4V2MWZ}3N!iCBhFP%VfvBy@tQ_P?HkOQ=Q$1xJ~hyj{r0o=!{m4Vp1U8xyu8QGH&`?-Z%;>k=p?=SY^?w0z>ii{Wr)?|qv0b;52t_`ytDWuG^63vj9}n=m9zSh#Cqs3YB(a(F!}lX|Vzu!~=8OmkHOv^AGsyxfjgRKiwtuns7)(pM9#j70c~tUjbP--KYPn@V<=25@Ii$cHKjT0K*|N^VPMbY@ZSa#kCh)M#2Rk;-qYSj^pp77(}5l~Tw(K?&%~uyuTsUe~!Z!Q)-m=g-(FMD8LzR{7gC+-%5h>#XU7kc!}i8zET`3R7$-8Wj}OnT5)-+fe##Sq7Zvz{Z1rs}UTUSz+k0#LMTZtDv^TbZ*CxYqazHM1G$iUHzF@`%>Q!eZE_Lwd2}y`obk+$>Sw7CMDUf2vcYs=K->apz}Ui8|CSx0_dQj%Z_nevU^vqcRCMfbok(fn{D=!9iX}bqM89Ex|OXY_i9fubBf0=1x*>+4t*Ek%Z+vHO%Vft3@nKNsJ;MR91($mcfPc+7<&mk1pt$@Z=X%H-=6GA?0ftIS}E&iNu&juTSBU6Jza}?{yqvKMt)uX$1KO;6qh53n@PALeek=UJokac`ptFkSmv8ik@6*uU0d~?87x+*)ps*((2;ok$K;loBx8uA7<aXWXQf1T>ZcNqnQJ`-q)p)`^~Dps?j&tRJJd0<Nz}@{f3gy=SBd-uA+s$SGNqu4CLx0AN1XsgYqI>1MK`Wqt2D%Y`B~{dJzCl}qWuxI*Q}KbO1v?B!YLAOC(@^W)yu*du_C~1<6V_PWxDW!G;HjhRyhk5X`N)kFYz#n`Wu1&ZYOtY+2;w0>pp$@<zM#i)w{jsLjpUKi}nFZ;Pc&zH!tSU2GJSf+(AQ}*$w44oF%izhdV*fLhbU0Jb9l^U%XT~K>4$mnpRA1nUs?ymxuzqlm^6<XWx6BIQA|lq#-t<o@rhAh#b2?Z$t*i4)i8!Gpn+WF4l@!o1G(^9k38vh%PSLysczjntfiShK8%-MYykeOd?8a93%P~9P7$>9I*JEEINg+p1c{t)GY%wPTOiQZh5j_<VH{nIBtvzyKk?>+eaa+ICOs5;VrILCm*RD3H&J%VN<><T8WONAUPip#q*Yr42=j`IiVI>tDO6UqlKYApw&+Z@75Yhv_t(e{X<vjPj~EReZv7h173Y!GOv7$l3t&b4r_QFy{!8l<eJbrfqC*y1L7&r3GsUYLL>^J_GZ1w_=JL0$RQ9g0e>ido}dsub0Ha?CPP+?iIQ&o_5C)uMQaAIsvBGy&+T}cvy7#mnE$_hR*a@jO~92gRsu1nypcEx)?J?&BX$J)V$m3&vcVV3&ms4>GxCEWJjKjY5}iQU&y*H~6YGa}QA8FBR?e~e;;qb{Wi%OhuvK*ZUM$;N0zvKM2yuwmQ|KTDYJMS_!d{azzzK!%{1YFSL8hsW3*X3!+w}DC>V6DVxG5rWa|$9HXSQkrlz~f}1EYQJb;Nk<j(opH5=}V#9mJrM0a)mbfGxvm5s(=T+Ln*O7xz}=vg7;_C#F_@3X;a0pK#%8g9fl(9@sEHfanCX{g-fQ%LHIh<8-%(ut2%T+R^~=T3H#FBDQ(M$+n7$0{lhN)yFuKo~o~78JMtyHYVI}!F>bo7*_r}HS6-k_5{n0I8wcT5C-kf>rBZnYQK!-0dV;Wf^gyQX|EhXj*Yw}mpbl>3)^qri2UIigv(fe_yx=#SPt3CSO!yh*vmdnMQ~t(w0XumJ;u#&LmVr&9F=X@ln!qk0Rcpdb1@pL$P!023&51Pi1}1DFUv3}Aokqj^y?OJV7e|S8DIyPETR3C@v@@+3@e}IEQQNTFvFxHN#ML#5q7-;_-eE@F1=jdM^I36%c5i&o(=2z2~4O5(K)~8@d%##0I)gw$Q+XSRqCEPO|4413Q6F9o@Y%r^Zj)W-)AKcfW<bNUTAH2im`i_kPUB6Q9JEs0l4bGCS7Q1KN9@pGBnvrwa{V385ihE?)ARKIFHY$K=ZTis~o&HMFA(Ho-BXV-?gkP+0H*ZS;cO_@o<%soC!t3848>M#_vH7=n#l;rWd_4cuC-do)B?&3z>fhcfnaHG9|rOw=P17h`r+%_1aPSzHTv@vd|vh=R2^6G62xZ;rkydb|bWF0Xl`u7eBBR5#@ph4NyrYILzjl<GIi)?-X-z8m%f?L6O4XhMF@VdhsTYRjqyv8<vz65fPCiwhbnt$%H?pKh^GZI6wi10agJdl3oX3IPa~<*}uAfxXQ<WtUWHe0t#RVI63(|@R-it*VLa|_GY8<W_!K!{#NeW-^AAVrbBQp9gP%-?0VO-b$j1uh@1O(p6i%#1LL83C;PU3w(WG2^S9Ue^jo`b-ngmPcrm>iRuLjFnMr_YV}vII6k<YkbFUk=*6rW+{IT`loxfEdpYgY2-q&{KRQAo!bWA3j>HV!XuQ%tZGf%wy!^W$Mjb#$^mkT&LATAssK#YVya`zX%b>qCl#oWGT)z<Fzk@*^PU3WY`Pt45ycV52sy~W#Pb~O^fusHxjqT}h<czk&?5pmDg{~OWYT`_T2cNJN4;$Q1m&u&cjRr_DN^A%Zgr!Q+`XP7-b_JRde3yKxmT$QzCvzF=IG~@#-*Txm*nm{mlTX;LLrCa4eQKssucs>E&6!{u*?x!NRkK=D5XFhIgo6C()ccg#6mpKnJk$1CCh&CG{?`NKS`%lD2+)dw0V=OsQA?k1p2w`np)`zO3#DTHvLIgS*nT}_2F`-aZ`*;~(FK;mrwJ<6Wmn3m9sbr?5sz4I3KCqS_x~>$9Ww%OJ75cQ7`NGQz7@V@i%(PU=;;J}%i+y21@wUwC*EDsQ7^Paikf2zl#Ik_~4<I@^osP{2jZDY_Aq!Y8OzfC#t~K%;g>){e$_P=JMvJ2nI|>37AIH<i%!?{xu4Lu9cA7#s4%Ky$MvP=_RLDv#0KgcHu4xjnZNKi&VU;z^MBVJ?#5{a4roG%F$=aY|;J`%)9}XuoI1Bnz2#mn6iBcLU7M5XSRu%J1=CTVkjYcER?1f92OsQ2>g(kd-RiP}I2$58ki%QA{rKEC)mn5OsiVvmA1n4t>D8w2azyUs=6`zj}02Yz}KG%nGF;HO%3ByX31Mh|fQb8GEs--l`a`7;tDvAM*07RF_I#9ffnqUMChvHZpMwkgqKN$IXh`@x%NC<Ry0|+NRzTL4EEv#pAJ2eogApMqryDV(r9wg83B0^#*a;6B0Qm5|A?0td4hZ7=Q0f>hK9i7btAeX`m-&NM}Y_JLHJR6>gBqFhQvM{;W07Z$3ZpRPu;jZk33lZ&_kwu3?b=N6a4M;#E-SUxy3^IPp-MSZy!lWos)C^R|1}-KKL`s*b?X3;lYiIhluKzjTA?o)xDrYw{>U!hG{OoP<8b2LdGwx&ZYG!h_`Zdn&=3W$^_L+?M@4wqLziHp;T_-+nX3M_g)TH{ky>C&mHN0$G^?c0DZs?5q=G=GY<?r3Y2A)q$EiR2sMrY$<EH(C)aNf6eB9e=je2Bk)p%WE(-^tmQHJ#fRIiDAIHF;CL`8U@8xTv4MbMI{U+Nz3)c_PIAnlW3;_TEkuALiMeoR94>$S^H6ZF$u^tLslTrKl=zw^?ag-x*|<naUIw8!l>+^{5QSN4FD@70hG>E5R^hn$wo^nJaURglJIm0cAi@R16el!-Yd6VxYvtDvWuMRERu0PCgzB0u2uc%0p5Bbsv%|9h><2Tq>Qb%6wqe2Zjg3;?4SCnG#kBc1!`Qa-noS)-_>eji`&2LO#rat76Nug<(+(BLu_QTrW>@+YN4;#)#<9U|iS8$cN!|SyRPgd3TFzlfb6LC9g$rxRq%ZQ_H7Ir1DVkx;`aB>_kskB#Tf8RC;ZUZS_j*Y;6qSKC~_xdU<D|l@=c+6Cx5_D6Vy@1IC46f}+_nnJg0uGr2-24<aHTosa9ILXHa&88*wU4T+IRgt8L%<<DAFti(omsAd#}VIz<aOr}Ip6h%=TAvhG(;u_&$B#wzhDxulb%?k;cn;IX{WMsGo4^jx^h{;XAkgXXH!FXp}G2ED(5t|mnXa}iQp5QJ-hZfs(ZcD@&K$@-bm*FIY#GAp*B8X_OYrc;;kDREKx7n>C5&!@K0YL)OPyiSh4+*I9cr1;g90&F81B7CV7D|xi(<mKLLOg>UafSf`0|Njs5C$Otc=cIB`p|z<Ha4BZ1aw{F>VBX+prI;Fn%N}8nX?UG5-lheZo%6&7|EmX%OK2!kDpv`hv>BW5;A+C%%t+TEgpGipM2-b-OA2DIC*0}YR1~k#)zfU#m??hUYgc_l`af*&TT=NG{!Neh(O57MOq8Z1N=@0dm*a;lgGoRkEK!7o#~jxKp}IUTx3}imn}K@{F<Y-|Jzl?ZKN533KI-kXYm!gM{_HqR38K88iB*8yb2pnr~t6Q{R#2i)iTAw4o*Vr1ynIPty=;GY$J=eit3rN=Vo{37$|LAkY9>a;N#O3T(=d-IEa#Ko_zguX^}Bj%la`3kf@j(s3CwglJp^J(6`-s@VlXo@BxXTm}Au10c)O(2-VftcCXQ@uopS=Oix?NMW4hRPjI|X)KT<^)hWOW0mzTj@RPILJjl!}l(Ky}KR$c68JOC7(eA~sixvDZ@XhMcU_mtcet~yt*@1U+1q&~H3^YfHfvO$@p7FM(P!%~<JW2gPjDcF}FM{BFZ4`VN1w5+a1J)(J7y|$R<QJ%r!KU977B8CNpzRm8o6wVgKHoCyk?MPsv+8`-W!;r2(5lT1z>N$^?yUh;W(wU2El;x;rs66$MOa$8vOPKEOrdX6_ok>W2PHZ0zMbT6gz7iS7n0L4yPy#ST!Yu!4{&0{uVJ0@+v~R3Na)9T4$AoeGAY1@c1c1|@EGzF@{!;!6JWe@IwM_ToGsL*Do`26@_x*$D0Ug^vUX>((TTdg$m5;y5j1Xjwa}-!*oE^E<m`*wm1MbE=+hMz9MeakE_V{rx^YUdN)EjSKe#h5a898^QFZ8qd50IO7wWOAOSaBV{S8VU3N?Lu>4N!a_2*g$R{r>Af;&nx6Lu3EP-X|xe8yeSt+U#5QB$%e(_Pv0!?&=D0<684hkxs$`BscHlCC#7cp17PA@}q-yeq*sjJgY_9E$<5&ol;^!uX#^rXIe~`i_+DYr$NR5(3DHcmS-SIxODK?YT|NdU$2zB>l4dKUh9XRi-bY%OkR0x7XP1c;Z-DEmc$zV{0y)m}BsY0=mwMPg0iROq{O`t~ZfgtrWidbABiw$3ntqVuhlu8;Q3ZLtBWdBRNKR(l+?xiw%yW*DCV<galPMX_n9Pn3KgCPgEyZD$ZhqFK0P3R!7{}W=nDGV;K=&)l^EvjM2e(nk~2ZBf~)+(U>U%mH|U1&WSBEInnCo*zvKA8(TXOdn<7l5XUc;Pfew`>HN+|NZJTOc?RU-ac;1+F$yBR*~(Jwpaci6N`uPb(i7f2>KK4$uZPs?@*JJ>(*PU>Qvuh2KRbC!bd%9(?%9}|%mknw{GPijhe?N@+LTf(^rA*Pp2`|}L<&oO8FY7KQ4C5Ym^eEM%YgrMAlliwz_rO5h8qDFp^MaceQ`-$no#v1a-)4&ipvrSJQLxz&S9qgW}8fRfFJjSVf}H4s;R0c@>p3RetxtqK~!0KcyJ@BS4PP$7H?3Ox>^EV5BF}LG%UVwO;4TbAJ)%Uf-3DOc;15bX~`7i@xd&Jj4^6DmM)G`WCB5Gn`uLw{{XOp=vw_4w0`-)!-T*}_^#JHn!-MjgQrKSX*d9@pymv6Eza>;L^G~(!EpRZrD*8IqryJh6b2kfF-E}E3e1ASQ)#|}h1($Mi)5Zzw`1kyqKOrQEC8ycA@|Xv8C<)U;zKYNmTcd=WFjJFL3dT(pLS*q9~>A4RYT)*YB!i0{zvb28VtNzuG84W0HRE|NMPz473s??!n*a>!`}Jt^u2DBtxJNDDE+{prW|i9(K_h%8Lkuu*_jFyuf}H6asX}u&44i#;!@L$FbRFrXU?2cE5zn)Mk*N7m;V1?AMDmJVLu!@Z7RhlOb;bqz79lOn7+byi=%F+L_Vi&<0XGx#vpt2h4n6V(Jnui7EHb|vSUHB1i1V3&lJV5q8^uuA874!T+#GTo^`+C+{fR7Uumsj*&`K+Qm}ee3J7Zn@VGI5NvEFF=8!0<?%yP%FfBR|=seUbXUyz|Mm+;gbIG}7wAUgWyNu&kS<U|-e$cWSng*v*-Zi@YT6~^UB<Ir#GPZ#nqo0|W3y4<G3PE86>fgwn4wg`y7~|H!?FB3P{1h9kw##iVmL;~F!-II1ZAtu#XxeE(=GP3jy<@l8aZZ7>;wx{-_16{Wwiicc_S*J;1iOX#7(bcqdH5{f7t8t@whU!+Gjf`2VHDl{vjr7E=t>1Z*g_*g-&Ex0nlh~Fg4%_4K!AurLO^4r8dvFM)nz1KumvMZbzR$~Hz13^0|0VV2mk0jND?E%Cv<m9%dotMA2i@_amd}t9BLZ}|GQ@|6j48d$xr+CeT|NlfhDEIN<Euj0k*GhsCX*arURgtJJCH%B>*FJ)JhuH(fgMb^}jJBE`3$Vo>({TMSR^~BD#n-d-hZ7f_Q(Piha3BM6E*0k1CDh3i5WKNP&p%L3f&8`5xQaTKJy==#cg!^X-58!;|GxHh`PrFtm_X07fW+y%O1LX(dnFy%}8SeqKs92j}JY>9_G!@j`rOp%m8)uBXc`ZoxVilA=2WyN~{EDk>qsx=JV@2tt^ZU_zf@(&;pYeSA7Kju2t(SvHW8pmNGU2XvS(@WmB!C`g2iNiE!MQ3Rd<phTg;qB(XCrUd9*TfWPfaYC!LXLwsKOnvQa;zLHbJuC|ur-7m!Ybb6iCc<5_!Y9%!_L>uzGGj2xPP+IJ1fqhynN?31{={02Woukuz{4z(?%vY8vq}tR7}{uqnfi+^@_16caK2<}wFji7A8AhGSLn*yx(T5gVqSX?dv0*GKRhF=ecg@|w1OI@5K~5u(X$qK4G(QSid(9!;AB=?azrjX@k&xLCT10~QKKk+0zkG#rk38;!nHgxMyY?>_832vuagOgj}Qrr>j1(vYK{b1zL#Nl%RskEp}YT-;X1*2!jg|%J&}yVUnl+yxPK3E%^trnbet8y6C4frS?7p+w@H2X4G@yXH90(aUM~endUR%Rux3#}&hI`&M-xD#6X>FcehbH@#Tiu2<4j`Y|2eXL7&+#<6kL`&-~R4kBYWl=NS%AqCU<y@Xse>3g>&7v3SKdU)*w3VtfQwTXVL(A;3W)Q#-dhfc&1qY0&_;lL6h1gn-HKcaMd%_H=3?K2$_A%W4ZQO72L89;+)15etTs1ihoS(iWK1Sjxo>_n%%`~y2M?@cp@-VF^vJW_{$vTSEfo@_=`2AQCjzY_!T#U0&)Kt#{Pw-VZg${jGq!<0;kt&5VzBB4?Lr*sLdy;Fur(!|HcMF3z;m@lz`7S06B{#5fBG6<UIJCa%_+Ry+Hs7MRrFcM2S{fJRgREjg1#>XlJ?#4$e34WrNH;T+&ix-ji5x^g@KrK!D9_sSwR&%C<%!sq2(n{bC;J1`Y^#gEXd9baiD*C5p%93M{1pPLKiVKp3KM`_uOL38Ohb?=g(Q(M4<&Ny$QDutthD_WGAW!Dh(Qu*<cnbmRk&d}QMS4?iI7&;>01)fg6dH=0e+5h^azRdt&40N<AvNVA%g*l=U@*lr10N@Ac?y}HjxP>guKad82`ui+;8S&hF6Kk!nE#6q<5X-ND+H3SZ)JtV#%WQ((nn|%u5aNB2leBdR=AeLT0l;qk_M}t@$AaFa?tO$TRv)niuXoQPYirVsmvKK%yTrIO<BT~M>V}drc7;p)?{fr3;a3BYTYXzB)?u-&Mdnm~hAJ4@(AtKc!@NwC}j3@NISEP7=hZYu4)=i6M$GJ@$@zLGN$RNen*<74t&>_AQQ`hNhcqf!`gYc3{zo~$?CEDEyCZSEREGP)nO}9`gMlc8cA;pjEC#XZ1@A89w&Rhkxv$!bTkYfmuUCAx6bWPzCX#Yhs;DAgK2kMy*>62-~<qO>536R!eRK_|d1PLX0^-?1U4*&-SP2;Q(V_}4oS(pUIBT#xCt+BaVUTWWR>X>CT#iHM@wAS}IXtwSI%U4jhG*|`sq5*0;lLz_>+2Pn;SiEX+rs2CJHc1DULu40rEAhURG^#ui-W1jbgq)$e2)=89Nn|7}iEW(#mIIgctWA1}Z;0qqeW3icK_EQlcD%Qp2emN4iG6CQoWVt=TC5M+H<N3x#xXt}^e*;0L+ZiG&B>ow8r0K2Timdw290K{gg#@VoODA+bzr);HcZ5;S0heew=%$9G#xoyde^`PtO1~qms#p^2WFZWve~<=-JpYYF3$Ik+9i<bYv5D@r_R#8FZ`&V<mr81lR(I?&1dwNJ4!($oq|#4dD@HFSDKt!F4vL~<L{F7Z_V?1FWBhEW=|<0$RWl+JWjU}kpCkX1v$iY)Ll2~om{{_LJ$=!p9Jt8EFA7G+q|c#fMOt7QzntZdCD6UL)FtO=&2v*Pz8{2O;(Q&ELbwI_v+F72i)Ag!+2Oyk^F}bEI*)yK&M+Ay&_EaTr~1JOVOo+Kt+Le(8Lh^#b2H8duX@L{AM);Efd1dK?~RkxQa_h5}D;xc48i`x3?jH6EIXqol?^l<zduR2mQ64q1q(5zj${lMI%U!v{nUKHBvZ^Rkgg?m4p>s{S)-gYLF))(SH2Zz04M~PeJ?LkiYX(<>EgGdUoFfVEO>-dTE#0i?prhX~T}uTB|2M5?BQk20dfj{iA)jB6p#1<(VHIf?%&@ZcHQH(l?b6#09qtp3a+)0N#sO*G<@pjT}F~o2vJoerok_O`=~Czb0*lXPk9I&QQ_O(T?P#g2cq%s0-FF)MyCLRF~yllHuTy=XYpJY4RVCm5BDiAA^<@aSy0|kKlf_8Dp#6qdNljYdMBGFwdN=-H$(KaED&1GnCW)$pKiP#y;xcM+~x*Rg!r!+vBPbupPK#(n!Pr(Ni*&!5sl3LN6VXtP`{*P9=TwR*MHCQ60PGFk|4}z7_P6;6{U$WPka+yFzyy!wkvv(EBWo-2-LvBkAEe?mru~ISV6bV>Q?qlbh8U7w(MrHVXz+XY2>ywT0_}z%LDVe|Me*Ao{upre6E>2^Kn_6HP+41*xe22r~3tdg4<g)uS<NyJE|h>?ogzgH*m7;Uar8Ypl#h39d+tvoy&{%Y{pm5BlFh3|n>19gB4(<$ROZ)3W+F?;`N!hn1O3N8(x(F&pg90>-!5(NRtm_Kp;|`lp9KI#qTbN8_?~DsI|nAHqt==ikP(WSbtgG{Aev@l4l~J)e^8Jz*@>Don$sEZ{T${c&JE&|D{(XJHYMVTHnEX(*k8u(-!V%T{k)d)I!-nx08%p(B<m`5*_WkW7UQTd^d)9*S{p5<|>AHJ6bt38_ms5|bt%ocRA*pNPS1#_NxW{)sJwlRZW^8j!kJ4@dRk8Uzqi=>*wAY3~(3hZc8qV1OcHJq6-xsT9MSg*zudv6TzgGE~iYJLY1`8qsl!E+)hVK_ouN5@}<uxsBeJx*=`^f6I~F{h+nT(|C}ocNM8G0Jlq6@5^4!(aHtjywN#+Mc6?hdITzOuApwxbJaB7N3-C<Z9vRlf;s@wf05IlM6!n7VfDH@0Fm5V`us$I<tpfNEK&iU|3WG3_qUFPA=&XfzmuMGXPlnA&Mppu<G}$3FbmdOQ5x;eyV8FMC6|za=T->PLD>wk0V)?x61Pu_zgqDP8(CziV$mcS7?mL&E<M%CFsm<q4#b(FP6bZ`Cu;YXR~j_<YtiK=60Q@G@Z}M$(x2r9AW^Z<K8L2E4j)JbfoKMcfIoseQD-M#i5_TRjPz>6!B2SB9Ume*XX0`1qXKjR?4L9#d;Wx_Rk{RP(pP*kK$+aLBUZfCwxiqd7@2`RU<49=`v;L`ibO#YgW#P#XDT;`s9iEwhiBWPY3_13SV$>XOA+;8ruNI_>y~V8qdTw@{n_gx{@2^$cr5RGo;KsBE;XU`1=-KJ=oBGQ<U4lb$TztB{W1)u4_A3SL(|UhTWs#44qu&}CX{2H97y(Ys=kKF#wOu&S|ObtTLvXZrf<-cZYf0SvAPF1+9;N-1;?zj>rd@dW9&aT%Z!NNC!JDNor86ntK%=Zzd;p&=R9fPdK<!NbUBlm;7p}zO)Zt{;FmazKpU2yJt8wl;v@_$=M(P5=A&+ipZSltuHvYkLFi{Wp@o-f>UQMLpStU-pq*^`b+S$&5XdH4#HG#I!(k7ui%3)}@T_)iuRM#`iVmg(M+gptlsuowcI0TB5}G7=)cGpBdWrA6I|OiBovw@o5IOuEtGN&Jl@c)&<*9pe(-~~yForF0CYG55RL7RTa_E`i=sfR<e*-Y}CrrU>Fg(MANYV~wc%^{$v}2Kb2SP-|m0x^`N65}XZ?Z?8#rMJUs^UY2y)I%l71~@u?_x!G;Q<MDV(M6y{$i<x(h6Z=Wlnf~Ml%T9O(A1%zfkL=>6w9~nJ{PAE`Y3~f$<_e2{e+nOo@2232WZ~rgPeRv<m{&FCyMZPi5OmXtp}AfNAZ;>p`boCIquM6`ep1jRy}D%vX#MY(avYNBS((VJv<&5>B&B!$F5<aBZ`E>&uHRXJBYp86|AqG^M4t25T!rp-VhtQ^*Ki%PAWm)FU`T6PHHl2?Xl?c5PJ*qiGX;1fP9uS&kIs@CMY7hlBUk{+jGXJh>=nY9j5v`J0gE|L6Lf4q+lJ$8CvMgsGH9xh|mgK`ITQ-iBIo^7tqp*$LAxaMo&XKI11+khtOItH(ukc$*>&_sB{EfCR!jZ_VkK!bgWk>Gg);3CR)oTQ~uH4~T<c*VZ6FN>hdgc2;0>u7TxdmH%R1%BJ59`r@sM0}CCk73qWWgdIfx)MG*5dNrb9Ny_R&saHV8UA6c^eL2rvx$>zs{ZzZ_@z5Zl9gdFN?PCsC4vDBAA1EGzAov9UEMRqSVL6Xl0|6^NIIl2Iy1gjp<oVgU!D4QqcA&=Bl9lYT@BXzph+p#9svAp^2CNRkdr5d(tcE3Jyd^Sq0D~+jjSAF`P1H`Vfcn_IM6f}Id8sa4JAMZ~um9qr7-tAZ)vxPp%|gLU!M=1sQ@$$XLZF4ua6^P`%7SsdU%6DZVibL^EPZ}!0itb>%R&bAK_fUv!O<Ayqp)!3dHnmAyNrh0^cv;~h@ka|4r<wLCwtz=#g<<5DqD=-eThsf_wd704NRfXFxTCv@C8A%fq5Sm$3o98lZi|LgtP)mQ|mUcMxa1WIinDvo<+4}DuV!6Q;PJ>4-5Mk2(&oH5W?-lDf$6b`l36o!2+$2-!cG3267kz0dq1!n~pkk0W)Iv9PzN&4$Hh$o0(%NYFgRBC$H1vI*4cNJ=1YS5z(2&F^V$uporkD6lIO|W+oSr1*n?C<>3CYO62}~QAN89IFN2kEiSkFJ{~VukdKymr)4#R9$S#&SI`)>g#b&>MgUbdQ9j+!p}W-|J3|x>Cq<^-_MY|*IhGH7EufL(W^i@1y}^~rayYKrwJBb=a&Tc>^XdOK@3AeZ`LC<tWr12*V66zFJ%Fy$MEH$o_Nn7Urvb&_J!7!#+;GHATGv>CQP@k7P)Bq%q#ZphO}Lnu^Ew^+@yv0c&N6hbduUaaM`BCnb^%W@AGhUS_zbFw4Y{(Af84#1_`kTlthO6B>`_8U1b2~_L<#D2#1GZ95rRCzzt%*SxzA+dKOUce_Kc2vadZj8nDeIj_N_Mo7Tlw!y+SozO*CROY`8vAH_<y!oK>bBX02LQoVAZeGVKxq1Y!%~+vItLkVbMe)8HzUCOj-HLc8FV7n_Jgt@?Myc#cRQgo{qx>iS$O04=zIKR*Tpx}PwvGi9N&DuEHuXjKr0An4VkDY|SZAl5zW<V5Txir6R{c>ih!jvHrOu3I0VI^O9I4<%MV{Xr(wkk8o-&(Ua6Y~g=nw&bCaxWj%xWbp`ht^fjw+H!_2Wh<Tv$)LnFcNY$cQ{mK|#gR0mz}>tt9gocu+G(Oz#}&yA4sj1=ES|jrcaYrL0g&`zvONP<Vz7rALI>2UuX-l`MRrQU!+}GsUVsZm9O>D^+F(-TEUzb#ELK|#sUIA2gl&)<>899GbGfDt(_V-%l3kM$u>45Ob3$t)SEytkTjK!f!>RAridD^I08bB6h}@uB$#;NDPoJ_mKyrY=Bp)eF8vkMXadlB*8yt^@#1NAE0@uxjoBEL+FejM4k?ecnfPfK<4O0T;7{)JfK7)ms&bet4P7IM|$bie;9kRxA90AMzi8K9$Km^lc!WB@&hU@5gNRNk5tJX6;M|4E-)D`WDoxaqp*5%vUbUKaF!Qt3@=u%&p7^uM~Aq7G(F8+*=SM=5k;I63Mo{4_}h63Faqnta=2?8DBga#)}c=FZ(a#@8zK%#NL!NmD30CS+t;C9Z)L(t9AeX?fg9_TEI%M}7@9xslVWJ1716hxq}N2TCT-l+Jj+rm1B^x++{QOZ<9&SFqw;3vSD*jkNu4$~$Xoi1&mSkaYEWDoKR4yqdHk*x;$mr!l;-Thi3&7We)P)vqS;9ULO00u;czx_MoBUk%-)?<~{$^;duY(U49(-!RdhSTP@#xRo<og|ZfXF=;yFi7;rGwu5<Q`tc9BR+QL4M?X?Vt2+30+QmsEgn3XSf&0L1SKjHss0<OU*Rx^p0;X}ZKLJKWfL9bBE)T;Ggk-P_cGVKum&{I{2W*EjWeoadne!!<e+Y12%0&Bjpvfs^I)jI_1SkLZcZQ8MH~yIUg82wryHBx7ewj_a?W(W_ZfQe^l{HYp+88a<i=*IZJ`*ZBP@QjxM2C=iC|+{RFEqrm!C|n_VpK|=CTQV$^77G9*!PoHkSn{?-d15at3Ml$BDJ}4nEsTR8zDyy7>p!rb7ZqsO#0^Kfk*mn!@nGXHmrFe?GA@%awUQC-RH3>AC(7Dc!*&QPRN@!zsL>GrA{_wxTpC1YUB30(yP}$$dRLsUh(mi0sD)nVoyIpCN3H@gynS{KwSi4RaN|U-mP+TC6SR!q%n62$+uU5(C7slCR0-9CW_7(@BkFPGFFD^luClJ>(dC{4qO^<(@rnFx{Wfv`mR15bP{f527TJ0a&!Qt3`*EsC<_o!J+W@jzooW4HLAeAuEI2JFnTwynwP;t~y@<@rR`j&G81}b*rHr(SO~`*y<)~)+3cv!T~xn=T5sNU%yP|&;a(z0z=RgxuO;p15T>MtN?^d<Shyu9*!DT&9TR+rSM)wh%VKjUbU&MnnxE_@(7!wa32kVj5_qTkLaT=#u?xkcg7m(uw)mHQU?M8Mp|Nh>HV=R0bFVawv1MyWVTV?^8+qn!~6Wf>U(OCJN+DcN2`cokfm|{QVga*_zW$xvW;5cV)5<b@4D1)Rp*Uz!F|pvw&T5VTh9sYt4-^!y1a|cHo)=I0ZzxTUqRbU0Mxw0`;$6K-oZ%F1*^oQ=WlE|>j@tjmP0P87d_}K8ST(&`!cXmIywvCq(45SORTF`n`m?+)!woXoff*W1FqI`1uoFmA;$OWMLE;F?n|nGg`^GOrBb2q-_RhW;@oXuTedniK_KDf;(?y^ImS0zDuDhHrAgp1YED~l6bJ;>?>%?m$3$Xc=0!PMT3%+JZhfNA>4raosirx<4g;C|dxJTael8|SrY!^X!w{-Kv#N<^hh#`R0jE;Hm)WM*+7}z?q(}0G;FFaXO5N6JrKCiKi`TltTb0;E<v=|(u7MD!_P4WAx7UYSLjOgl{LErJCSqzAF%D%V1}ACmso;oR^N(J^%^Q@tAKNYyo`0iS2UeYyz+a%B|494Uee7s&l@F0NBpVNqpTsQjy*lBqytv+GB*aN>W}ED9ZLBDe0f6$mBAokbb?n0-+cUIrN)D8-xevayW<sM&NObQ<oO2hHF}2rPoxM(qQ;}Ps#tm;EzHWOxg$P4tJOWk4@B;`Bpl*9dfc_wC^d7X3pFXP!iF7TV+Y#_&t)Pw-wmc1L`%nX6l{-f>lVqnd6;!IB>zk*+75xL-toF9V-vBl$$Rdr+EC6KPBl0#v`WDcf2h@i!8(9h&BQjl&u!F&_HrmgmxmuE$lO-84WGZ?(k4U29vfw6XAgL=tXKy#DASrU!p$c(fzk_Jv>Qf$m<Y3J%QR$(jOcU-RB2b-?La$bqVRW8lEiFFJeB-@a$w|bMX2*n`5TcXPA4UUV);-o)n>PkF{`LJzu8`hBbXgL4x4%_T;`#ezb|JWH%4`##Ab68l&hAuNJD}gE8|l8U%zsSZ*JAo=DNdaHvma8=s!*CzA-7r)n141~#(v9H;b;iD9J}jLrpPP6So)Y>TE?#&NEEa+#&L6rqUOb%*|R>^nW*}A<Q-aMtpI$-{=BNqBVZ}g=}Ko6GSNLKR9^MTD)&!~{*Z5&fCCqH9P4LDyB%AhLJ`@`i@w#G6|Dwavv$qe&0<6NRYTmL&=G~t$y9EAPpKNn?S=2J%EU4W>E?#fagvj`^tvL}Oe4gyXe}FV+@Y1pB6ndIt+LV*@{rG;8kS!Etmwu8TJzr}rnC`UPjl(8EN<(wBK~^dy60a)Yuj6BwSd2&6>A^|HdWJ^o$9zAOj47oNEXik`cQjEl+&v63#Tu;2WX(yW1&@g#Sjnt@^y6LuG(Hx;6;7ekLUeT(*7f&hia<&Wes~yw7ai$x$0%y`BCoqnLC4aB~?z*cGuWP4aF)E`XJsxJsWEel0pNrg62Qcz63uFYVO*O#?Wt(-%%YlR|RWH5XWRwtQW2bXt0RO(ns_8XnIZYGHS12hBw#Dez3&CqL-%u;34PYqt9CM7Laj#>vb!>*AZopBHS(ljoA_G2NK8%j|K5>SEED#Z76Ro!;LM?Lp>&>gwo7(QO=Nfpdg3CB*cIR3f>TPV2%U#goC2fC=f_3J$4?{!S<w{xX_nZL6&SCfuT`BS8`E9lV|=d^(;)iXpo|*rzh(}To<Lzn6wo9x@RypTbyXROVx{99Bw@l^~W@~DiTP64cp#qJO#U7q^;+UGtBV`Z0)A?=9VDqnIO0Q5m$OaI%M*Z+y$K*RJ;k0he_!QBU2d7ogLgbogf7rMsKkrV_3P1@kukRrC<KYB!39Oe>nD1L>bFvaSk4|I1~QjlnTGu5GX<}?R)C@f;&wbs6w0x77G`b1|QBJLWoXSTjWrp?~OO4%7pW1lB7@D9f_n~jFw0lRT6Xs!0!`$B%0Gb^?#Jkh}!bE1m%5CMSl%+h5WR>(K|@nXdkfn6G#H$CrZn&+d3dl&1KLPP@~TQ3U|Ol8^n_Dp+zs`5Z|n4-kG6q8y$T=+CAaiS~2?03h<NTe7mYZyms1lME7}}DrL^b42c04cmY~l1x;qXBCQQuBDFaghioErh_!OsihnuUn<$_t4`4ooFd9tAZ9j+&hTu6aYli;Pl&&s%v<KRKB^*1|ED9WGgKar#a2}ZpI(Pu}jj~S-BslSgA4~I$eJp6@-MQhvUDPB9lQ`k9hpMh&FTfZ>Ar|{ZK`+VAcJ(O{F3=EH94jy9)j4f8-VM0!H%T?t`vshvg@H|1Q=8Dd(?s%(YgswVGQ|P8+0|JEJ>p<1t{!`0hU?5jHn^;fwH*>P^mg)R3$*#MnPMIAaJx7-<yMibrP~t_2hXpJBLD-p{h(SKuZ%Ont4?&<$=(w|7ag9!USa@(3S?^m`f=Y%PtL;Fes+fws73-XAPr?@Sr|@xh3%4Y*Z>ukfh}i9q{Uy%_vzjpPT#C!bUI0Rt=0bp6vg|%Ug+RB$Mf2?QY!@057qK^AMD&0f4cntvLha*vai@U81O|R{K}c-NFChhpLq$-gEB_-d!Vew<JyV@y0l~>IZzr3%nqQnIaW9uhQ@V962_M_Jm8l33?q$9xD7q-RnD!3d5hwoWUQ_R{TH%pgDf(9fH`$RvskdR;XgFg!od0Jk7$5+H=elP!i&gq$>|sxhvKBwj9wg);jiPXm0~IMbU+>dg@)9$U|aK87%jNZ>))>gI%<74d9WIIG${pER~)igXaqWYR<uJ*9j>WXxARGM^cjD>2D`uVuMyuA4vLrl|G$)K_q?b9X<J4OWNH~k5{)}L)&wDV`z`?eHksaxyF6YKuN2u4=Jjz&^gL_l3ZBcaFOyU&a2+Jm$zB!xR|CK!4t`ge9?0P;TICLjZ_EJgD?75#9a`T~T>&76PQ>=9Ss>nYnTU$@LTasg#{z+qlQo`(In#S?@m*&%?uqrGqtWKJbzY^-^qB5&@SuUz4^AEg97P=`nh@9_Kw8$5!~Fv#&g{h`hW=|_Qk{+!+Wsg@5K={|!0?u2$)myw3E5+RSpf?&#17DCO)Q@{V9&jrj^tCDoXnS^v_$u}=qeu1ZppLafDl_`3v!!)cr~o*pr(3Y7gW){32HiNyMZfj3S!!ub*luL^0h^GgtUZOAhvZn^scl_sExXWEN1^{s4!vuWWKxl7AU4pDtA=)uMi)R>OnmZm(;*J_)7KFI(3q1Q(u?;N;2{r)Y>y`LZ?!|eqmfLKm=~p`0(R=E}0U&{3sikNbwS@F8Ec6e#v}5xO8S)6ZR9hKC%;XH-IuHdr^nZ+q1x^VfMJy6k;VB*Q-T5N+u<QdUBRNcXcvx)APl0M1eN3V*z;|8g%UrP1b{c<pSOQ1E)>Jj0KpY(xYO(?eNiZiA5A!<qso6(2olHojZUy7uLB#IcEVC6Xok!ihqtKA^@|_V5*<XsEdRvvmDj_T;19ai>f*mLN83hH~j_5MOI1pm>2B%fs<vlcq)oXRZX=HmpR-Shx1#>)S11-A8i)#dFC@p5g3qAtd?uY0jiHNK^UqaZOi5x*|2go&$O@xnXkDVYfcX|d!5b|`b&;v2GLPE0b%`@YzbI&g;a3I5+-)4CmiZI6<oFAF+&!cZTn{do!me6zDo|-XPUkz?Q4(r89_QI<l<RA(TH{RT*&KOo;jI%TY24jAe!7Lus#jr2lnMa+?ZtgR{7PE>aoB9Kk9ihyF6J9asypLB!h8LpQG?<A%$enGlqIY&IXkCNlNsV+bc#>Wf>(mVj|0|uVcx>R8fftw07HV@;3DjwIS*Z7nhGxeTh<Yb+LZ)PjklK$i*x4GE(zP<M9^6sl<dTwZ(*bS^cEZ0J|KFN&|Y{>?lC+iiq1R&ncK{dcv*uJeU?4ZdnfYV`Cd(zeNH6?BDot40RywVJhioeG$|54}^qP_T~z1$wnCmJIuiI!J<NQ0(An80=ByJWpqtpByHarVKKdr{c&uq>9p7FZCX{8^^>k(<MhherqcVZc1Q)pN7K#rmK9X7Pd`_!t!^uvxH=5Nn5I$@pT@D!@v!)c`DD;x%S|<{m9%>{m=sD$QW{mG@%~9B8X<nd*`S(!gLI=ll1*7Q!R<F{ZjlWGx2ZF|#_6|A=a%1LBAw6ld0O|eHyTlDS=GFM?ZlP5R=x99bx!Q|PFXFMm|C>5{-;&lpN}hRA6JX*t*Eplr54jUg3xI%ee3bW*K%#8cS>q~t*)HbVu)4i#CXywgEX16vnbbrm_)VKjB?JC{&<tgOEMJLkv}yTq>Mf3KHXsx7dPY&3B@6#o`hRlsViT3GbO`I(z~yuuRf}|PCuA|6!mD^n5POHP28|uqtD0XkMtap1HVhF!Uc&50+5Y!TrC8CUtw7<^^OcdS4(PhGiX8p`9LQ{HF)`h!3GT)?+oD{5?H;xPOp?zC)Jh04@Uasq@Lf3R}gnFc&f0YqE*TjaBo`b9Uaf~S_tZNxcVRv$W@TN)FsH`{*V3oTiUA+LD0Id8I;wZ?-EZ)E0am#@r=joTeJzZEtT=SYvIN9)||;62_BYnM?>@FZMbCgo1j&&jV7AE+$9#zl|9#mL4gEW+dMwr^B4GFpL(75E$TQzKZdwoEXj@p*~qRe+L4U)AjwcDZabaMp9(#he1PN!ad`r<XgN->4HH}%(MSTe%6|}By#}P5@*{9Y<gMt8%$9Y^2+`28ni0s9bUYicnL9Y5=gcHds7#0gDI1~oc2UfPd?N&ze7J^ea0A}vFwVibi@UKOh3w*l?kzpi(x^o&WGH~^Fj-ho9}5dg<RIl`fEGV1y>Whourven#zFTC06=DnJnJF5Dr>Dps-F_iD9^Da@56~i7U&j{W#h2v>dP<a*9Trx*181{AX6SN0UVtAQ6K74p{~U#lI7~2aDijO^7Gj`C=W0MF<z-o%vyADL7}`UL*BNnrwltT*bzz;ij~N`$Qd$|Q?B!|#0stzwQQZ0Wv#>>+0fHgR%^;+2DQj7aO!YT$URIP3)L@AoRPHj0zwv1AWRt`$k-RymEt_uRuwPy=DYlS0l_H{JOc#x7RPN<#rxgNG`-)1k@hLiWOrF<z!@!$8fN5RFdhI#C0`$Hbo&^4y{=Z*{@kuh{-`}wE)|!jZe?TRMiMt-)Lhzx{C%_06O-5n!`zfuhK0`7zcg<`&^6>p!-Kk=)3dBGh=v&lH@rInUB1NV75;QIUCO`}Mx7FNW!qmX>sxnDx0UAjP9Z<*ONvRRQd3%=nzgEvns=gVr00y&qBb~inA$HFiK#+uU$|$GGF2<-su<besH)Xp)9?h(32qxN77q2FG^^z{zIDAyM9gYmUMt3HA)Msbr#8=0!%1h<`R%HbR?Aj@JFyg2R@Xn$PIm3Hoc*uf=xO<)5>x_Ln%g<8)0UVM^U{^mzH}PPYQ^U+>CYK6ngK@aNoPw+r@WCyJZGdgR!J%Rl~-z6X`fn>#>`q$fBYFW%jzkgzA3{)_G`|aj>;P!l|8%fz>+?%^iD_dmfl$@Ds^odaV=U;-_TrQtc)rZ4EYVF4Yk?0i(xKuM2-=>FKI?wgx9>;Hrn<_Oh{nAu%1Xv0(HVx*2Mo#ER3mFQ&I{luUGmPONnJ$YgrRaf#uv_fZ;eOCVrxlsIaL9qsfY=MoE0Fu(Yc9R*$WJ<(5iN_^lfkoe~x~oW@8IlQCW)Rx}0pd=4%L4n!gd?Qlewno3%R>8@lh>*;w22+mq>AzI#t5U9y4v9biVtq{+psihSmW|4*sTSk!dT3o?=IoaWw%)oF!Qu%+WjW^DjwOT89<V^NtGI?_wTi)nMu6y&LIs@ZfOaCIHKp{h%=q2~Ltt3M<dsIDWmW&=$c;^RR;dw*)>ll~^P$^*2pldK|Q&ZiPsD^Up(%#89vMrA|ot7$>>BBQzl61Y0Y=>{&IcFQrr~`3`go4N(-=Jh@4xWu7C&S1(C@xq$@W>;Jr9U)5-c3WI(anfNSw|xj$~ql9)ZsfYBg;A%6B)Ge2@OgV+BgWyBG5z#<{2SEB1?80kt~^A-Tc2z_UYDhf}xi3TGGmD8-_Y2N=+DsU7z@L3wA;(qTj)B%nm<ct_W=>Ou|sv!w><zJ7p?_nI<ZfnK07@MVJ)feVh^U1x^h`5ib3c@}|=!(+>U}e0I1w)bX-@2*#$-L1_BN2w`$4)B#lEw^d&R^PI?nccoGRVJ47UMEXGtkvGX1`9RPUO?YU+K@(XLg)j^lOuRxA@+`tC5^Lko_}-gS&<6wvlwZ#Dl2pE~?dfefoSK4{v|+kYdhO&_+}x-}h)XVcM6-rr(nJ{~s+k<gR7~`YRdcz3K%fT6N|JJGaCitG%#oT@&N{9fzcY@;(KOe|ydOu(F3lZTdZd7y(HVIqb1GK6phVMNy{f#jNg}tcS>~Ga^EciXyf&eiQJMWIdlYOB2Pa_^gB(y{AcDp$7oXs*L?ID=E&1?Gm|76>Mvjy2m`pW=T^qh0`Nz*65tCduy=d;|wv=-cI2=yDe;GoG5|k3>BqgUt<L8-AmfR(HM*Fq#aZ<;V3BAkWt|!4qxq2DnpA;JRbq?=(8(bc&w}A)8lR3@djJkTpt}TB=0zKI)5-tgE%h7>wIBsNlIF8PdgV7wALdStXB)71*EX%TEn$|8NlghA|L16Jw-r4k#)5soDy)=4|a`Y%H%6qvqyeE$&Q&tXl37XB;7cAVR-r(uLSW;<uF&90L16Hy2FW2$xx*o_plT`8{X=E6et!^X9V9qui7Z((Y%h|)jP@!cni<N&|a+13@8qXw+k=4(lgxq1tvMkF+6)2f0iQ{C*f&DP|5UwB98y3miW>z*CKkq18czJ^@COn8hu`odb1qBRlVPc7@NK4-JyLxwJ|GQm_Le^W-u3XKEYJ);PFDy#cU9a0aHD2jYisN#-^)0GGwj1Pe`qq3(>%I8AQ#5TT$tNNx96W%op)p0KNJXu^`OXJ^=LJbwIo<qdu|}P9o8{x2v$%3A2j?7x#eGRBB_aaFg#XMJ4x;7d2O-sWGiOa>2u;gsl8>U)M+~KXOU8UB<b(TAC-xb^d%AzT)i^?`;b(h0q~xO_o`mVQK_Fm4;qnIsiq<fF=?=jhnjS=G3Q;KiBF*E3i-;CnAb|vxtyfa~v+B2h>!Z3(`mi<L(pjx^am#95i;0+OHt=+AHAhSX(P2%o$}gQ!gE6UFr}vZA=S0l)eDsNwknfpw-YHSrq7l@(xT}RL>m&YOVp>?rj=z(7*|ssBwO02d0;F50MA*405&#4MbO5t302mw*2;|{tI2em$NgQf^RKmy-%8x~eu}VOcLL!QV9D#-rMG6Q2!C)Xj0NZm=vo%jm%*hcx$r6bV0B3v$(GD|Bky*Qmd=&V2FIqus96CsnhvKQsl3UFR9$Bbj1|LQN2P6@EP!Mwu6FnR_)x)m3qAlQEZbyE#N?Hp`@_u`J^IO2q0Yxm;=?;lUz>JX6NUh9H4gK62cgCXG4M(G+eZJYp!jJVQr2{<7TO^to)&r5tHegQs@HpJSO5>tAsCc#D&%|v;fG=G8L+07^!bsFRu9s6LO#LQg7HJGtNW?j0R{)(WIZQKtFiHwvX2f(OBL+pW`7{hEkd4HV^3Xv_aeVF-baFnj21z4VpR`6LznhIdSq)r6&P!A&l)7Kv%~Qt;P0YY5E(EpkN%)j&dBgHa2k?L?cuvjWeY>M+-2?cfm;&Q)7?9xCttjL2fu?-KWY15A3bq2Ru@(HgQ2ktpP`lx#3pG%<Un%0FOZx=EEJm#HfC>4W-26_a6bY2rhH#E>Zmt{bxeZwC3`)4v#N^s6MMVu{(WhN&Al#sREkg81d#qRxgi`{Xaq}>KG)m_6)q@NI<tWgRGiW#6uE_*(CA#2v{JqQtk=ZweB!5vU?t~EmX$7z5Q#}h^J}AnhD;kRW9TI!{PllB%|5K=U+Jg}42uMBSyPG6L$FA6h&roHwkgotMrcF+Cmeov$LUs_8vbe$=DDd0$geKlA6^x^gz!|p;;#ba))g%lwOBr8+X8eRsxs1;wAbbt37MhvdOBf@_tYd?Nj7$?Kt-LAYuM#abkZI5qjWy0zv>k%}QOxS)I;df-e26|1JFY7sa|>*cds_j7I{y=4NTuO6n5fLBCUZ=mj{8wXXjs=a#cT?A?z(sGt_RC1*@U^#Z8T&YU|18Knn)V#aN59j8pV)H4JV8zVSsw2@<v%$t!umrBlz=T{-|Lg|B|b%mWN~>=h0n^63qU_kwgz-@b5IH=u`u`h6=O&AY$MgD(*jD+O39KK{55#(2M?X0}|$kZM&&H%mY3O&*4C7%UjVe4;DYf5~An1vK<<xc>m%~viM9}(5%3hV|<t9S=~n_II3}?Exx6<aId|Y?g!7`oZzNz`>%Zf2^(amp<nR_Vy6jUeuO47S4wImQVRu;u5U?8-cHfy4TfTNx4GOY-^JWtCaYPUP(gkneffU)4uflz5d3$u0@0mLqlWG6N8=%PKuE>>f&>+=r7NVfg?_16Wqzl37TO*XBw7pKNN6c?SkbJJi@8M8ph!g0a$cYLqaeQ<NxCrOJA%6HFdzLz3cA%TpI^r$!^i+HQ7bH!MKuO?71HIU>TYtj$<6$8e$`vUbLuN&d0U*6Xvh2xjKZS39hLQZVvz*)Bc$pt#ezVb`jE%jP{0@`=;`loFOp}iQq~<|(tN1D80&*$d2Uh1CqL;8%h*RXD>9-^+xQ{g^63b5B*2-*?IiBuM@fNa1+N7r0n({M!2{)W=<TGFStAN=$vVb8y!K?%Xmg^8v<IA{Kpl?*EaqKR0SAbDB8z`4!|Dh->zpF+C^Vs$LR2Y2f)DKF_t7>%Va-vdT4Lh@fvCH|JIssQm1mE2BAAdU#9$w(swOQ(6y+p*JsP+hG(7Kq(_rOkO71|fRD>2OGM+ML<n&-g>r5jI1RAAFnt4pZ7M?ws?!lU*>v9KmX;N;V<$I@jqocnWU!uNh8;l>e)nCv^ssl91Q~7n`Y0Uj2($<h|gLEUO3ei>{mBJ$XAi<G*0k%T?KuyFw^N-yPM-Z&%PeDVqYULaImT461D8a8R=q;u(_EwCk3NFIj&0w1=3kgq^`)l(`n_e0d!8S!V>~h-=sx{lIY!)mdiPGVTYP}oq5a;a!FL6o6$3OBB!(j6ORcZ{pN7!w+K=>Ejh4?eI?2BE5Z)z7lu!B8d`hlr56~>v=h-pXz6{nO+f_$#-i*#Q@TTm}iSg0%bx8}g;w}W)hYAc<`CkCFA_d6YsJ%$lTR6CE-RQDA2M1Xt_XMcD*hE?_DaLXOY4v8lW3XJbzOp_+%M(iU;s~p3*MH>gfI<b#0|2z4P(q^0V&vsy8M;=>$f+?VX)o1smY=uvDk|}BGQovs~Fiud64^<s0@(9cdOwD)IV{4(aPC!7L`yVA!8g)$&iM2A0Rc<(oc8)zI=6tUpu&PPL#aQ%F)e(sM?31`cAI@h#M;Zt$QEqBK91|(>06hvFjVYJ8h2V8gcuD@I#sj*WSzs?@xb0!Lt7yT=q)M$Z8XFWKxPeFi8eB#HxySvgZY5(gfX9%xClu}q+!gx<+(ycvOW**N!D?w^XxX3aijlxdcocCC^&mD;PclgxC|w_ZF@vz$jZ=TFIo^;|v{g-h)*Z7h+DRjJA9;4SUA{p7<t(Cd&6}!P)nta01jnXPhE&aGA!SA`f~IGddPcP81wFY*p!gGb1{l@-y-RtDm0Ng{flJOFl0;karT-9sy~rreVH}3JV#E5xgH{+K0g*$yKU6o)EiL4i3m3vio7cW5ps~1WJc1iB%*Uy)9p-ZDF6~kl=L9t?fCdJv{XWV!dZ<0<XfRmjjUXzK!C9$5v!Bw_C}Yy<KNQleDtUBNkk>8Kq%5tw&-CPh%!m`%RIg0CNYy4G;1n3;y@9>tn-Bk-E)$g8HEoi^6JAr}<=}2xU4nZi9+1nuz1h5lGwC)UN(qap)yFT?VOMKDv#TCs-Wvas$yBH53=q!uT%$qewGreyUBp|kbn&Ht3XRwAf&d$m5!Zopk661{06UxtDoJ4FhM?NADpbo=1eg3)Km^Go^@ii;!X<;L-8VeoOfQnLB4x9a-eXe>Yy&SGF>85V$;is5WWr^f4!so!yAP}r;2yS2)1n5%oS-zygMycb{SWd23Gc0)OzdzuxskeQP8~CnS}E(=<vCn+c$L1jQ%{&C!7>d|{DtmfpwY7NcDq*Z9bOYyshP}=(UTU_*AWCtV)WM(By+bx!gT(%gg`5%Z)JR2;qxCtAopR`uHf^}qJaQ=@3F6hA_uY2)uFHU5E=yh{$50-gC6v|ZJ^97>_?Z@!<gj#pfTz`KeWkX!eU0+ffpVg(Zy14B&J`M{|?CX>)xk1xSiC3d=4~CA4RC{+UQhS9KWQ<e`75wiQX-m2qAR^Cx%M_yXk`kh90+zvyKB|!wAw}vBeduR{R+bzf`mi`gv*y*wdnL8h+8=4VC#Y0Q`;{;qoEqQ;_}mrH+e0A&ahyVxnQ(u?H{4ZB^SnV`I^8uC!_4+)%4#9nTD2J<3h7UAMItC*%a%>05|@okvnDQh|d|-VIH{G3B!(+eUEj$TwB2%#DuU7!6&a4yhdHlOt&X+Lxetep$1+uy)SkWRJj4GtPlhkmTbsK|ZEcA?_C?ASMVD9u@+5FXwHOK$Scib-Rk!@-t6}?P^@Iav=zq^)05F-w+=6NnQbmJPK=r-AzYU^;O0G*Da475OqUzsV4WT_bc@|K$zL8M{RI}#0kR9)xtZ*;40RA<SPc_DX_(;jn+J)<y-GRJV{O@sDuXi8~fu|snhCVi)YP%3AK|0OIaNel<+;!DRN3kst^5M3UNW2!4IJ~M`pD*eK(MY-rfaJLy5ll{k2_!s%8Xm-9G@hj<a4_JkfRJwWqfe@}fBt+G;Kd+4pO$M=+1kmNN)#a(_%2Lm0Xnsdi-zAOz~GkoFUjN1DG=;#cYI&_<9^L{{@X@;FqouO6E&BCD5t!?=x*-q7+hNQgQ6rTw+rFl{hFMr=Cm^sj)aOWGII?(E%HeGE2OSZdQAa**4-gIA=0qp{mp5gt?FKQn0o>z<hiQRd126C~IlYO>cz5lsGin`Y};sm^!?)vBe0Tn0czrMaL)Bn<cJ-?)D_8|$DT^^+KF#9jGE%GB6(rZe3K#yJMilV9qKrWe(kgC=zyptA5wYx+$WXSLqtj8?jKL$@$58`?^HGPbn#T7i@}U=Pxs2bf|PT>z1Xgo*v;YJ2g{E2dT^>3D&r-ecU7$;(5Y=FlpvXGG|(dIS;op@Y*34CYs}0251St=fm^9GdW4()$H$GL_$KpvmQvMil?3fJ)%L=cm0fHovP5QB@BY+Pr=*S0l;eyQCN~#*Dk-IuGq@>e!?FolH|&WvPi-J#I53?yqS}rP)S}_nE^~o0AHgj}PoATr5bGGEo31Q_1WVfXbPV%oyaU1w|@P=k+{{y)vwQWk7bI0vp9jh`5I-%fBhu^MMrUcHTu_IHLvLLzz%_f}MvPTS%OU6$f;l3?S_*4GMrd9Zzz{c~>(vlux-Lk-4^)#J-M!%`^+!B$;_A1#TPkM`c={NaqZJ4cl^8=&QdG;2aBoZdM8lmr26RtaCv)xzzyi%jL=sPHf6h^ARVkmjJl!72f@Ywcz=2(WM`8r3Pk#d#VuQ>b#MV14E}lc+@oQR=lwe2Ah`69r2iXJo?hqE3Ga*xhlJhWXx*=LWlE(!o#0~#dYhJ6)Zk+^c~&+aZpidMM<!ZF@9yTw2q&+Iehq1H>U<xOKK1f4W)8Y8tG&8{Z!4YI-fkj$WG-l%-g-Fxxy|_`X#$*ZKT!kMOZ_@m};Rx^bKc;Swjm=PBFjbBtHVQ+Z*y?zeLZZQ9MSb!*t6ggz~4)YO_fn4YSuW)<5zBz52|vzI%Ayf>DZiW-KQx4Hwc;meoCXNnK%nfF-Gm(Glii;S(P-qSwr-%w9JMya$Ed{sQ%~!X;*ke+9?o!9wla*cfhryTOQ$NP6+X5IFRCCmGLdPbeZVAYR_V82l&Dka6>KFnY2lGwS<=hr|8;H;!S3ZpCE=eNEswBcTE4L=NnR?ES-wLD%N8Rh-oV=e8F?7Bn=m%>9jKfI=VOhfK?qjY$^a?nTFz^>n(`ukZq=UYAxay&!vglhsuC=p>2B^Ak9n2F6g!+R;KCD)mu>CSE4G4WyV7f8@eFrmT?O>V$xo4IgiMj4_Bx9{$fJCbM^5G&U4W7L?^V0<~nw)5>nRI{Ky*H871&e<8egGl2ob5x}c5hX^_srHSzc(fvL<BXeSd%9=?9x-WjMvn?}l_nq9$=5B?i4K_l6Z8E6-(bxbZWZ5wSE|}kLquBTn%gC4p7%RGU*PP8g5hAxo`p6j<9Ugjd{M?2VCf>wo1VGI~RR^b^0S;s}p@4OI$ccWnCJeQ)#}P7b<v(kfAegO8j4zbVTd~n=M{b){IA+~Ov>p?4B^yF;AZK|%;$1DJ9<PT^2vx1(ejbU15w%?|Uk-3{<6gUx@YyCertO#-&M<tSTS~pr6Uk!=KqKw|VAZzAGIcb?0e_exnWY!?U^#A&T!x4t?hAVm$x`LTrzZrFPtzPrmmnzZaukDNC<B|-<Hl$d2W03~Tub5O^0bjn%z$@4z_@x8i$r8$tB(&J4pU*4nZOD$-wmKFG@%ilf>mc0g!wBNc;=DSBtX*BU(ni`@L2kets4dpm^YFViaB_TO49Gq_@HcPk<OUJ?1((x1QnD>N77^TBhmr%cyDAjd*^mzU1`y@$)cDA7e*n^%{julk7KmZaqJruPHBxo$`gzbyMGMNs?}-}2nnja-h}B{VJdtrDeHkzA9DJ2O#=gqmXk2k!OOaWkwAQK4Uljm%ZoF7jHic+-{Ws*RXx}TR)`(`(83a?iO|PeI8GF`rA8CRR^z9k)7n5eY2Edf5!2Ud>L%wB<GtS)+O+Ql!o%?|_Fcz=75W>XNFRa5zshX5^bUx?C^t+GT8wXwx~#%D%~&$+3qnUz-b_cQqKGG~5Cy@Y$Sv?18up$8Fat=y01YvQA1-3zxOT3AGJ%m5ZY{o0A%j<s5#6Zso!M`UG9J(dtnK<44+JcV$=rC{H!zcI{zyK-pVivLE7_}UyqVy&LR#Bg?I2srT?kzc#T_|j#i`3ft>TF#cK^my9(HwJCP>|?zu@;%>rzM76{vZp${=~p-pfat)YEM+Tmv>KKzX2mg~0pg`>N_~0BP*(tY5l3p4m*6lFyVob+IoBN5l_Po(mCsyimaNyz2tuzdVSDG+LPSifIj)pkA5z&o`nAW#+|#ue!5k>`Qj*NU~^POW`kl7S1!1l5ubf|2$?S?-5sPOjvjl>Ev>K<Ys0$uHlz;bV@#aSn7`?ooeF&z_S@r@UX4FJ8&Kt?o{OK&%)OqQfFx8x};!MMh2mk!hdA$`A7&gXmP)0!i1Goh(p^6NEB}Q3Bv!ziZQ6bHDY(KKfgx>L4&8z`iWk1jD(>=Rdpa!m!)p~*q}WM%Dfr$T~fXY+1G(zRXx8l7;YK&R`fznM<=_8R&ao{GE_DIBBTKuXK|9fU#LHP*FaMIpVs#Jl!2apAPA$9-~|S%B`<s(XhO8~@w|h~)82b`v73xNhzQq<<$sX%6LwQ}yoT312sk3Xp-FySAz%lXN~2643Sm`-Tb3PUxYD>ju9*3hq`RCtcY#RRwm`Rhc{KkpTdY7PYd;XQXwV@bZ3hgh7{K|KBP~U=K%F+YavNV|K#In2IlBw05_0@g^@U$kLAH#9j#I*@Nu<k!-&j`4PClW>3c)`zWtq4Bm^@a(%ZpXuQdCA-k1U4SZt$q#Jqu|B;+}xb?j9b9%vf9a=uF0QU%n>dqh%Z~ee^zuNvt{UYfl44Ci>1Q6hcl+)A7}y!9fntzMI($X#e-J`$46*6af)?$wvc$ZpK}o?A+cr6?`m295UvT`yyCCOG&P9@Pn#S6D6wXR6>&=TW8j|zDWm6caIeLUDs`sT8;gg&VuQn*&5gRQ~%T;)-i{R#t}^sYrJL(x&Td2AB^HfuVoR0cZ|g|06P1sX_hGIsRmsGwO+9Ini*s(0+Y&m;n;cSBUFBzT4=S`vBh%D9zu;PjCc2S!#yK9bVDu)@5P=QK=tHR1l4rS%DuUSkz(ZEfEk+2knokW@ZYp(g9a`|vHa!|ll)aoZ7hkD-F06p>yfPyuo4pdEp}HmJbDjk2$<&`b&F6>H4rYnwvmI*c$MT%9CCoyuD32T05pDmZ&(>mkTV<PO_y3F`VL<JW5wvE%$-bwW~pX17fM9fFH#=^M^68vcR#HZ5(6`tpS;xd_J}30@|>@e0udiRBC$GryEHf-amjFWuLCgvJ5WS3mV4FVQs~to(Z=}F3sNd!DK`3#bnMc~U3)~K&pkq0Ep)=tveoTSL3exx%|tl7XY!!ak<iAJ_An_az>g(*zlM8E+Dg`~Qx$oKbG*efU+02$o~T6A;Y>skGJ!2BDa!HD1X7M=-(pT{LXqxTFUN8pCZz0LO<=xIMTCX{5`37Bx3f%o(O?!rT4@2O{>Mv=UjERuTTnpL*y>Q0Zh&tWo!OhSw>VH+kr`4OuHJGe>Rhta=Ayr*@ziIMs5<Ra2*Y^?+W^xGs&KCIMd*m<uN_XW;_~KG;7M!iw~>E`7Q^!+ZHyDbgcGEFuktgw4PSXW3sxlbi`xx5!C)tXF3%3pSTckx99-K(?`#fzMu!gzo{ZRAdD=q<2EfyXFLTB0g=ZMWA+F3KmPPs!gdqcHhZrb3`;g0{WD0!ZP##JkZYV~asxmV7-+e`T-J%tN!pcyK@aB4R3N0w*$RhV%SZZ|u(&6`#Csd_kEs}yIdud6of@7B2TF_EYQ?^jRO@KLu@raa;L?wo1W>!KD4`6OR5jWKeyll}(m?LZL7@{2TUZxF|#q;Blu1fsL3yM#Y5H~C1S`E7@(sQ<7DAR5!=Y-~S8isoybauj^HZ!1txEMIM<0IW=%5OUXs|Zj0QySXueU9@^gu3_w6jM7W4~s}uTIoKaso{jiz;_MgR&AepICzA}x$_#t@nR5~a|K{v>e#pY7{DAM7lYMf!gJLs9F1hZ2p9tH)C1vUR=|vWy-eX*@beHgp~7Y<pa{M3l#W?LYD)Y)xZXr|<85l|6iCG;*i04@L6%){&a&(>SUgipi(4q|{SNj7`AeKc(E(L;4~=Q$Hv(G?jhP*vQ{O`kQkg!$Am4R%IpMYqZ%E3Es7L`#!OrC(B8q2xi>Pi`F(1Y_Q8kvoCw-<UlT2eoi4$EQ^h`)$sI3Xbd^*E%gMiV^zyhj@P?qBc^YgwUhsG(Pi4{+Bu|K6|_=y$quPtb9>d4|$X`TD&S@-<?j8-_OawXhJ=SDW!ocp9QL`>OfY(;f{pZi-_<ygMEMj6Dznmdr9o4=Jjw~avZxC0OGv;`iw3Pj{WH<zX&!~;YmvGGF(X3xT$xhggFi%1#v9J=6`hxHD|vZ^HNdd+4a7ob;*r?iJ25I@GV0#1*?ESb2_z32Mf(%X-q1Cg(Y*fa4J$A2?Kiv~7=WHdoN;0xiqbE#s$Yf_kPU(T?*cKTY{|JPW}d^#JIfVPzNw49}45FJ&jf|QEBX^L`HfS%|pj7Oa}`U>K5mWb(ZxGCT!pA7stheHM=z4$?eVgou;ViWKO4y7y<#RN@p8mMif=-Tr1S$m+_-08jGuhNv>*pDilQl2JHyyPo2JBn%)7ZXs~MXP3EHdQqR!T&VfvOA)4oiD<4Os6Ha6WnBuWQ8W%PnT7POOekePZBZgw4ZMU)ljmZOAU2s8m!xWwAq=rVPTe&R*$4-FcG}ZSU-&rhs&gDI@X6D51yRSYNUn%U#al6Daa04;TN4pFP4MqV{5BgY7I9YZ2sUM=V7v?&ZC#ce16e(X^ExY3~)4tJ<^aLVXSPaDTuDgzV2)<g~U$GWaocpb^>F%4jNihUd5B6;}yaM0Rx51+@PHJP;i3J`B^?s@JmauqVAlBoCI;so=*{|`?2A84p^q3!J!P^)Re=g+OG6!$$pj|OLLC31dU#`gc+=s=r}iZaS|?Wmsd;TOal3#CENYi<2(c^6Q!202y-Nu61<?vhe+i8?OG4bL3~W9IU<3rrD=Qzs8Xq~nn1%2rW`uaLMB1=N{<IbU3+5r<(r*`E`(f)YCsJuMBva2C8BKw6Q6xo>-IIIgvuFh1VrPvilE|!)++x^JbHQAkM;v<BIF7YO-W5phT>9|)PwY*;A=vB!5_<t+Ul2;k#VERz54h1f|!Z!5ux}h`37dsKw!58sKup%9ayA?*u1SOUYkRXG<4dS=o!n=ou`Rn7Z-y1TZ@G;6EXdul-wYCz%+tlj18ZKSvWIsJ2hMD|8PEM$hwWwbg?5tJTJga;}y_&!d2~5==q!Mp;`X;W#6ltf$dThAg0>dm-G@4eHq_g!|#$%p(7c#l=*~r#a^0euptV$Rrk=$+*@XD2F@4vam=?|-(9}8L9MjyxT2SWgMFYUesFL-2{Vn{MJWu0den}FZ;<4tVjzvL3Nz1p{o=yqtRblEnooGUK!#kfqv_5g$QO6HC&q&u^+NdAdxP@z{oA%Z1d*BP-Hkb-+KIUZ167`JiFG$mp{|@5wt93T$wH}PD*eu%mL;MqQi|z{(or~LO6vYol*b!?;8&m;_?>l~M`#&EIuIbH?a=#6(Hi|&-c31*bZwJ-DUE@c#Och&3uy23(3m+3#+=a9d67oM?M-)Ovo_%+d;_#dhk%EG1mrf1=H%klaO#M7`t${ubuSdyZ6WIUQ#d$}U@xVw64f+gjxKSu9w1VWQaYeyPe&ukj<^5ZgQ&B_NLbpfYLC6x>$+>wGW*NY@D8H+<YCGkT3)5?HC}sF*;%vn7h7gKo5a&F@;o|^7!RUV8$&uJ4g$6f%0mf~vzxZxSJ(Mjvot5yRqj(A>$&*Ae4<JCrlt8In_`**{^(3uk9g5c5x*K;e*7^gk)AF_%4bJn$Ul05T3Zd3>F%lC#Liy)-caW}mP`MN`yoQe3hUIdb%d2{5R{44l4+y^$}4a`&?!|O2<D~4t1{G+S{zyfxk66~T8}-f4-wGifd-;HhvD`z3u4`N*YEWD5G)dU0gyVoJjivX5<|ON_<W3m4PU;Kvii(9ky<bWY;aMJ5{Db5Ox01sYL?SuZAGkZ?XL|AH=A+XHryv<HX{IZ2uj6aWmF#(ox)`DD$$Y^bn|FMUeE9hjhR{Ol#Ue(A~VU#r5xlU??>4Pxchx!a!oq3h>kI_EdYNtrky#X)OnBpt52SVV_<O%tdaQtU7p&?Qs79}9?NAT8!iO)lD|Zw?Gv3{Tg5obX+#qNI-U5MTrtE~<1H4&26DSuxa!B^4Y5l?qFXP-ALZh;P~HbT&+vBEM0>ou-b6Hu&@*4iq@$|@_kqzN|Ap{NFqR~TAG7L+bpk=*a1g2!{b;-i-p{ORzEF10L{}l2@Z<st8;E{ea!Q84`PL+P2o=jp#41<!Pj!U;moiQCrHra^Zs93#Y?7YLJ@Fqb?pr{o|Av(kPb<zDBV!|xm)-960Z0ZaUMIe~9kGcwo{SW*=Iq|MHIF@hfOWv5k$NV-9@8=p^jeBe@qgY0t)~~}Ikfdb+FOX0w3fsU+|3|bTwp7RmSsQ7WrE9RiWXY_Wdi5FKa$mcI2P`6&ZrJ=GmK|ee!`nRm3TmB^-O%HRm+YdD}=dD)|?VNOB4eq)*@xyg<@D4TXb<y(TVG%GZnDc=cv{6#me`;E4Ub<u44(SJCGQ@u8v)ZA4a14J*6QZSdU<_cOChvzDS6^9IFN8yQ~%_x?V5kcv$fL@c=klkFFudGz(or=zq@d+_q-$CyI9rQ0_H=nI2sbI_rP?+ndcnZUn*VVQ?XkAD}xPaa+F4X&KCe(r_QBM5zk-*GG)^_LFh0rIWE9LnBY>U>-reCJ_OFvaVq4@u7M3;1?9;(qDeFiYe?UBHlDhqwzMCyaNy@Rw~-YGn4=!L}zY;U)OXE_-O_S3n$|2zz)Tf?}AzHh-yASvc5Vf+=p-K*n>5_YLXfAzROr{V<Ipy-=oS-!q8cwva7~5)t^kk3^g3VBMzl(OLcmd3(wPQB8DU*W{|Rm#nI!Fh9u^<xxDmHxl|RYyJv+rN0`v?-S)(-z$fGauiiUsrZEm|sT4)2h(<D+T8wD?(GAO`xIxryBeuy+?FReQ=ay<?0dsjUT`3fXObl;O9ZPV15icTxpYo9le1y!~HbY_-jg`|#h0-p?KC&BUW6o$cK;R}`cvPo?)^6F}9UqxTCJHHcW$T1qJoYJ;FHfdJMIboWwV&8J1D1`3Ar`9FtExX!9vboBtM3Hxq@maypTya>Tu5Uu&I&o{=FYi=uw!2hy1@r7*nG^?0DBW9kj6EGVLW5&jzy(#WhkYT<56;QQgO=4Ckms3K%6!NBU_(X;veH6PST*T6H`V00?HUsGoKh1lUosa4MezbSr{u8EBcp@9ktOfm{Wk7&fZ5iG&S@jKaxydr(_@_?9Il2AxE*;;9qr@K{za{^4~3>l5BYPkcUJtNzjszHkzg#JSb3plP5(?W7mWW`W<JH-?T2Y-j}9wx=)2b2#E9k2^0$5Q5OM=-$ysvV9>b?*joh^z}O)V;(wCf^X5Zt<4lpi^n3hE1sT^L=6bUl%78$x1nJ_m(7lK1i2f>LP2H|78{G7T7hh)K#s(;xyB%ozP0HZ*(!Fw9s?agGd+KhC*)U9a+#yxrX0^Gl(Nq(wMZ~>aj6>Ps*ec2~N%uV{0?KS#W5qH|kLaa^gffI=T}DrxDL3T`TP-Xsm`EPM+Lxw_QR;&h6RF}|*}Q(h2sHJTnEAOxJSK-KIiB2fyXGA7zQ&ndcChz|%r=FV#vzI4R_jqrcyo{{AoV1FvGWsDS9JS)0X=_fl-@vzQwu`e(+f5>n&rbCJCiO2#;h}`9BcuT?{1MERdHM4w`*_w2>A_4@GE@N5FG^iD24+Tlr<lf(LX!>K3+OLNDa&UAnNBr@G1ew24h!X@sERT4h`yqc-_$*@r7+X3)%?*&+~4kd5vd-!o`6==qm?tSAABZ+Kp)z@)!&*OVzTE%Z@7)mtGtNJEB1e*wolfe{&%=<oim)7n3o)46GU~@FusMjlpkO0pPwg;&!d{4Fh%rxh49waNFLkH3mUj;rNoF-8yLM2-OOi;jp|SYkkAW3cry7fUF<yvRC{^pJrrrX*jal)gvodGPjL=WCg0UwIl*8<$*v@{IJVe9RU1H;LVm3vsaj+`N!xTkvA8nW8fDJw{*S!5|C<LM0`Vro|cyBDRzNZerC~#<AMoj=mhH$6&egH_Q8<Nvmo>BI~ckc1?dG0+f}R|PUx_?7TFRJh>^go-B5%3wfvogz)%fk2b~ncuht?tbkq<pnC6u-5PBEubzhrO`|6>(vVX~|x6P27Vs%#)x+pA+@zmX=L<P6+X8{5*RAB_39A|T<)&_*nm4d)d#ImhV+k~H~Bfn*pa#hgcvSRDv<qLwZdab<kC2+<@N!a0*OmJq;=*jLa_<XEGOGsV0moADY4n7ZEmDgm>2-JA72sQ2Emnu?Gw#ctV`3+33=<F&4r}%`83|;A~tzb+PvY3B@6ZGQe>6Q(5&V~dXC*(phno;96sfD)}<iGcIh1jtn`0j+v_~>J(+p9cu-rAGu+g=3{>d=C=3ERwE8Ya6D!|?;sL3RB>VQBr(eOANv8`LB_(S@2q9GOa0(S-OAT)^HhK$waC2)Gsl%bcHM#@_0w;+U0TROg?{Z#@-LlTA3@#4u@>algdco^$O+M(_Lqly|C=NW4qi=z)D>GCZ5ZKR1Om5C{uT>J|yTtEX&F>oc)k_{eu&D-f{$gH2!(Au0|}tV8QWkG$~#+QBh-oUD5&spP1!5WE85DI5l(@^WGz7PV8n&NC=mA<{iN@<C!sEahYpVH;t*rNvZ73Y)qIR7Lb()p+>0g(x~I)X?FL;iT<)=Yb*(C^igo^?VAMq{f%;E8z#crZ*3Y(98n})@;rc6dgSPj4beKArnA=e(`U!lqL}V#Lb@nX#L=rc^Ek_4V4g3Vn0)`I)=^LE5ipRyGAv)3lrRdNF(q`)(g3!QGHj6Ys<qTIgBYu!0Ha!)55V4rI=WSy8QiyaAV4bL*h2gGs1*-hpx+KcMo$n2xH^#WS%=6`^iWB^CK^G`&@`2cE(y@>N@N%7VqbWWZrtu$n>5>8;zjK;n-|Yd`w#ntPc!lcT_=Q{eY0ug(0UB_^B>Cw+UElTIq;!zmBks=fjO!;&rT(n*Je><w*iU329-a#~pT=;+)P;_;sm&i4M~8XHzt|$71|&VO;lmk=zXY^l7BrnD-(r)JHLw^4vuC%9M!#%aY7D-+^~!1U`>Yg2Cv2etixLX>EiN!?o*PTZG7R0s_0+WJ@~E*=<mC+G{fpTsw_y(N?hLY}dB8tWXD}T8$_?ytke1fRX#Iz~2WO=Gx$KNrbm;rY`bTZi5Kj;h=cui9@^Mw;dZ@{|Z8zG^niNeiq+)D|^L^RTPWmhG4PC6HL56_+)B-76L^Il%<XYG%siqiK4nqYsUUBGVAhj34+wb+e$alWo+;rEPVozY4}Xu6z33<{CCQabkLU@DD1W0{y+u6@6l=V%QeA=14W=@artgQU88t(7Mu5MW(X-phL1v;N3fZx!FuRFD%-p{Fy@G0i4twLT`!uCH<W6=z`FvLLITKzsDgM)rIbbc1}4x#TC|ipOn+r7w6=*X?^#+snmwLRA#BGoIKfY=P(?6*p1oS>as<NqK7L=#OTz$7tlavbQw|mlYVVR$X)D(C#oA~qQ_a~EV6FJN=KVSM%I0Q54aW%9&d?^KyK1NfBECKkc*H^}X@fP!+5znbQH=mO>3ooHTxh5!lNkK<Lgs(Cl&lxuYb$*ABeVvi3(25x5ygu82pv$#<Z&;4JtHCSS3WE$k1C-x>7iqBgds`^YzWcBGhjZzBa)wnTqP82u91?I*1goDX(8+ud7Dbt`F1q~q@elOm~D8uXNIOHBw7}}BRfaHT2aBoiN9-wZsnZR8k^dl<<l|#wGR|13ajdN>nfdaC|jJki_sSqNT+yv2isn=akwQhjb)Qn(_DX*k3vA%%?_vBvcuL*SLvpP-t@u+)na<p0~Ac6)aZ8*kVqvOzzi%tk6=_C`w|W-r;2rh09CMkKHadEV-W*l07H5w7Ui&IA{$GDJ)RCRcu!J)w<Tzf&oyQSQ#hGTx!)HpuK{h(RFVx1{g@pYoLM?X_6kRv-$Hz=TQw-s<{RB!8kvF@6o)Z19a|;eP^a3@;V4^xUxu#0@_JZ{OSa<(V*lyhT0$}&Rym;}m8U?o=65bsDSY-RU)@E0ij-FMNeVZCKf3=ZS9jK0<K#?;`wi1xJq^@0<VvVHW_WK8XGk<*iAhF)Zb!L3aWKi2y4}QkS3vj>fkM_fsWcXE{;1bGQlCS^?4IcZvy)>_WwI9<M5+SN5<4c>z9~do9z?!qmvbO@w454acAZ7u2-$7g$O*j%McNZ~_KrWc@O!yB;Bl1b5X#V-t!Bn4HwO|fQ=a+vqR3E1T~U8bd|;`pls1pgF4>C)3+z4>TVII|$Qs`|t4atQxk|omP1aB6f{i5Dnq&Stum{N1kznPlf^`5sP57*rR8OeLA7hUcNpyW(7U*Z>5+;j*;ji!Wr_BDfD`cj6_OpYY2m26+NPjQj_@}c|0|K6Q)!w>hNx2_%p~!UsxJ>6k0zHGu%A=Bjb7v(~q~MW!&tLhaaPOy6+Ug%8M}m`N-{Hg+*>!96h0~bODwl69T}G51vq|+l1Vf>N>p&78aWxFUrl{PJMlC_Y_uWE&qnq2wyXPXP&cBmXnvRqPp=VDYKHD^-MnaDzu&->{x2#8mZ?eH0NP5N_z4|pHB;GzDo${V6?<O66{Va_9@p(VkAL<E5i|=NG==gJ`zT(@kTT}U-Sh!&By_=vra)qFvS<7?>1_9!mEdie8DQM^ni6T%$T#<CEYQ$F4-#v~fvP#6hacRC|ys~_`Y2z`C%z{w5s%87lO&{Rxy$WlkP+$a_7Up^r^h|5160h%&QUt}yrhf==E){8EBQ5EhwzGDGJ~}RQqK|Pn<?9oCJZT76RElZ=YW&V~6Dv>(rdj{|@Q_Q!{;n|Er{J9zF1WnR(-cln%}2#zl}Weqr%z_^ypr#RiMB7SubS!Xzw{1BSFmoz6LiB;olj{3jr=Fow(VgtW_~|HCMflTH!n(vK3wAi#c7Aoz<%cLHDXk&FWT7u9%TmFb6QI7V91O_L!WlfybXBe9y%Tu9V2!UK1DOH4%~oRqT!IbrB@{t&Au^kPO^wu7Ic}7)$H#kNy*QG=q<-~RQqoayfJ|^!5`_Fr~5NZ3Ivdtw(;Ckf_<Q48~%|8=r6+b+;g~yNEuSJ0tRcPcCZf6m}QujH+tg3Ud2S+F6fVCejDdN;3*Sw(8j$Z^Vv3<n{$0ycC#myY496;Imnp7^P0Ft1j7I-LTG;wGn=4;OL{p;*m9z4!9tG$Io^WPq<*rUoevvvNrr&(+#!5k-z{^NRi??=7-lfnTp1qc#fzi~eO#1AS8ls*nUJ)g-B=Xk{h3e?GHx!HSPtcVq$!)v^&PglokzEke6$f*7R6IEG(*83!xey4mmQ`dA7FnB9Zcx<;gNqS&zionm*RD1Fd+h;3=qdnYU(YCUzmaKOq9gUg2(=+ae_@08J!*o#P;E(0R5Sf9S7y41{kX)@nttmJ>Ilr>nU<XuZI_+Pz?e#EG|5CyB-R~TO%^{8bxj{FEnY9eCFF1xtAz=k0lEE5B?YLM&@bkkD>8%Xk%RrZP4XP<wBRaRb{HPnw6im8nglvndpvik=Yt9j5<7#*N0A|i;Oy*)fQw*i^pRYHX5c?RWe|mr{KAb06}!F%do_dXXXEt`w*$EhK3V)H9E->bUzwF4NX6&(IN;o9Za$TLlD)$`n&d6Hn%;Q1t?!HPF?7QOc)#b9n5CB7sZM#^B59osYR*3NzLjNL?z{_1zO*5o%JanXg>23UXVC#9ZbX6wqMHD4jqeO-Q@N9Hl3U1MapszEu*6*Bw~tRGAOKrWN5s^4bqbx#8sc2=|d-H+A0igRDl+9J!fsY4$+SG0qEK?w{wVrK7^8Zd-@kXSxe(_ve9=EgLnZ|<yS%2`0-4Tzx@L;$O{PsNkUicX6M!fWq*QVh`pV^1(48#<cMD*d=eoZM&|rNLzIfkTw1l%2YiplpM@ELKLjmvO&|+Ym4OgcEqcK6cW6e3C-n^etrD%uNeYbP;9DiQ@b`JiV-)dX^ZD5kJL@|$WAIR}L{Pm%8^eJajEVFR9=dl4f)%XlI_h8h5r?q&|2z$6TIy`Df&jEVHjM72lRH$kBI5)btF%$J$64TbAv{LW{IQ2{8}Q4t*2#JMBXXckPA)8O4J(!r$T3>5RI~$KRA7<oygan5a}%iDXYL-Fh>{w56I5P6H)9tItW3&@fjXzt#$(==a|9w@scEpG+EZlX+pA^tH#gkP2yYI}5=9zA%+UGG$ht6BxxqwH!2YZb?b?!rYD)@G*`ZVr!nw&0l!f5e@7K)3q<)PGm|OU|HzW1z>c}Ta0f9EZGmUCQUOmAiNpPVXFdv!t$tQ#5zPk<6zF|I6KXEhJb#trA_vs-KNz@ouv%hDzeyv4;XNx!90te5AV=otX%yo;zb-9PDe#c=f5PhdhBHwwwW<&rQCy}K_lwu^iy_aY$(wcrC=Lr+l)b5cZh+Drf_i;6DY>F)bVM^RPTpZOhP^OaaaHWRU|DXe|BU|o3I0qTH!U~~0o|eTC&cZN39Hu5;6H!zp+R=`w9o>$rK7bnFjz`BoeTHG{CunO*ed7kCwF&6N>SWvDQ#0K`oLW@k{UP+>-0vt&g$MyS1OA|f)4)Z5Y<?7i4r|Clta#!0Pd&tMecJN%QIniw)hg()pUs)IYH#O|7qg&4>Wql2RfI=<ImRbiEg`+CV(L-8*)a)X6mF|Ya2j#K^C>5tRWJ7dTi(8Q7m;_me;r#zlj;D8v*ZxI-4&f8>|_rd*wDSpH<>c$j6mmm3HO+xOxCN(v1+_VC7G(rhp7Ete%u%szH(TD-h06KnWj=jOTqUMphE02e_J3<PvZXHN?&BvoV>h(#jh2M^w#-piKjzjl|`gKkX67>O{O3@%R(fYMfERFtwc$A@p&&f7B9l*bQ2$|$Z(Z<4k6TOPwB?<;*H#+KI@u}WaDB#Bx&CyYI3G}oSSMJP^NaIFb#jBmY<0kUVv3BUO-AEpNgCPdVH`L6VMn>EObBxCzN;u{pl5}KktaWzcX*jksXBbf!6hJeCb~s-%0N|x)O?C)cpS>{`(F}z-SVxXx`AWpo?*ywf``PXo?s}K@v1OZG|Wz*#Z!!HXbcIw}Ta~J$7E;H|(Gg_QoG_4ci-$>3Xva8UtG<eFRQpg0wj?5;TAHYe2BnfV;Sf2db^z-`gs-m`*T!%k*0bcXXX~VX4l&wJ1&}13(J&6xL&wylli472NJmxi*L=i|{$&E;`^sJegixz0DL5+Y&zp#^H?7ZXQ56ztt?42t#MNSK5gy3*wHdme`@}CPh;FY7|`6buC9sr|*LXkPG1Fz9CB?9-pybg9)}U%ZN`?GqmpLttc$T@28ANA_=f<jsq=0IbCAKsyq{7ek0QbGUs=1_h1x}uRr>o<c{JGqw2umm_os_xl4}1eQL6iSSdMzn?Vk<c`n-KTN82Z<Qn`2!pP(Ze6cKz9H+luWymWmd>KVDe|TU)h>%PhJtlv#%JZ&Y*7^6Lje0U;2laaYT*D3`<~#1GR^KUH7eHkEvWrKZ1fVdNg+p)kBLlk_XCwRsm2@pRA$4O;(LoYeXldKT@FCPwU71L|Wdt+&*ny`81hF5};-Yj3s#{7TC0%fQCS#2i8w~DhFm(|1>wt^VvE|<*8i?BgHT%WhbB<&6uLq-PsOe#soXH<a8SG=2UyfZjCasAbXrsxRd*gt^a$0)j=<@<(5`>K&avb;=02?xojd(qPM*>%%7~TWTTyp9YjmI$i>tOJE$sr+_o`4^n?0YvwdeS4149#QqyC^xCLSZWcE0I@>4%KxxEUy#vb7k^{h4*3BpJ}+T>iZ;8+-~hc_#P~X<$fXy2^J+l;~kzr7JGBRE(PbHwY`+t+Z3Cp9BB!23tj+j4Vx48-wb_5x-)OwV1axkRe}+L&@I1dLJu;Dt&a(gi0Hv{^eio7AMr=woVCFkE%73PUGZG#7oGcF66l$bc+Ukwu#_=uU5gKxLRkXPU=m?S`Iz2iz5B!e<@cJjJC75-y~mJyhDA*$^@rE{Ur;AEkDzYj3>J7n-#QIOA6u_k$T#0n9@QA0RydvVsjiupGaw&5ok;_Ux$eX$3jr3th5xZP3tCpeXXC;YDf~3R!M&9r19{8jGDJQ+az=Jx5kD^r=0NYlxkGuY2W)B`FE?aBBCpNGGKlGHHkGsnsX7`d1-e!_8v5hl&i2BOowy+Tx<JeUtzmcA>B(03!GK8G;Sdk8ScA=BBpT0qs>%>tqFKy9e$x_eTKvWb`T@e`uzVtp^rDk-b^0k6fZ4c1@48?N*)d!Ih=^OjiDU4$pZ0^jRRtGF<bENj)57+FdvZtzC=N-P*4zZbblyC@UPdG`U9*ZEf#%s)E4lqp{#D6gn}|=6$xDuzY?C!mp{&^^c|@B9!c^xXwb}AB%Nrs7`3*6*b`ExM^-OEOilwkEp38O)5Bx%11nE!?&#vTt5t8$R+mg<X;pIWd0R$1y1~QlpvBirb8b(#zYXQX?!x%@nbNg>lc*sjjlgDEsM2@#Y`cMp&(tsUht4y^Et;<1w=>THs_$%m?Zj+#va5f$>Fz@43LG#(<QU&hP+WehCVm;1fW7qJW(h-&=mYk@Q-INsf+C`Pji2tAmT^;`wAre@B(T|5%6ui62uY?v|I);$}_?G#l4QH4-JJ%Ff{B}q<Yzs!nhs2O`D;@9!$=^-|r*}UAHfQP~`EQW3W~u8OsiqH~_(57Z>%3c`=8S|H&O%WLSLZL{-o}W)lweUkxic@~i>@>pjFstR;vj4+R1j{dym5E7A}Nt`*o=nlT}iK3nToFmrTAbWR^wXNrKTr1U)$8r6P&Xd6>+9C_CK0)POcX!0VVLAem|o8iCFD~a8q2w|Mrk3p_kB&mqxkb(OCMD0HSM5T4~=EZuZR>WUKJ+fOR7w3n9_Yp+(;rcW}JW;qdLX68yQjU);DF+jlOhpm1)?iP;rfkTAO+UWJY4^B;jxA_o<~TZm7xVCm_2C1+I4xDwOQd>GEe9yGw@2dZTX!J526$X%nHy#lqPeh>S%H!sOCR<o5dqYX0W29kTzf%nLm4R!a%qSYS7=|yY}7`juI;k&b>a3x8`*MW710k4NaNX8&`zeJB%(6&6k&_nMhoRSSGtIK<@;gdEvL-uSFI60!%blVFWf`p=sEb$fUn@;}1NcOl%!5NF*+MR!G+rdtFV9ACEGIDYF#kg>awl1)oG4y~k`KNQik-m59aA-?(>-MxSwbNS=OmlV{L6#=XA8aS8rj@*ESrK%LtSV)f=+1FE#^O6&jdfYo{Q_W)i;KCKje_hXr#Ok!2iXhxkWNt>tu;_UF3avBxw;ogA#YZ&rHlCfIFM3|3~BoS^6C{0a@8yyKSl`LXVI@cEVw;#M^#%FYjC(cQEr2-5stNzuU-y+mDIkxHW|E|YD}e`D+EO<3V2#|_gzZeF3K~EAW?>4^O-^g4;e(~5PYwf!6b}TtCWf4mZaptJX^#sHR{XXn0>0SZAIXy+kXjqXP{e1^@Qn;8<BPQ5!rL(P~W@OI<y~Z!augn5V;RRFobF0^3HfL4~EIkIAzmf4Ju1#@<657o7aBVMQelX+jIFoaTcCqonD8)(v-A#b5o`-4zKo2u3u=hRqU{Syp1`mG-GYRn=CGYjwboaX~8C$4*=rprt+mXX2Q@b$MFs;dbDX2M3rKQq^4PyYXHjt9B}e@Erh^s;sw8%_R9}h28O;(6B6=t^jx_vgOs(#OqPrKeSD54#VPxLg)Di>Q!7=c9|uw(SUMB=%Qz{MFhTEOgB~T`m@&QeTp)_7#%6gu$xtVMC3uF#oekSvSXn^Jma*|HJXJwq_zZYJYaU`<etq8YoYW`~x8YJe;FdhFc2E%1RCL(SIMIRc4&ATAhaI}*nFhxT5}d&U-E#E~Aqs}l#!&o&TKTd*qvrS4A*V<@#y0$7RO^GWirXMo;q(vV^&_>`XxrqQJZUIs9?)evHS{1gza?MM-|MFnT`oll-K1x6a*FbfVl+$yiF@Xb37ExR=L5SLU;m0r-XTNfYsbh|tHPG&b8YS5Tv?O9)pl-eQ@aQi)Nl68hQ>n*O+N6thJ5U6b2u<P3~JnRh3mN97*9A9vB?+_RU}m$&gV1~TQ-LyIr}U)aJ~-yX+wv!Pr=%~TO993h;)x~+BK*MVbsGE2PkVFVrt9p`9)GrL(3PiLH$$1%2}+5j{FCAVNyoJ&0et7^?_%umF<=`Pp*lmS`K#BN1v~m^n)YFfgO131Mx}BSdmJb-AjqF8z`xJJHhTa(8I)98k1*lv|E3}U~QZl8O(j^t@3m?8rAGeaDfQ0ZF3f{?kb}TIgOtYuQJef1Xc*K5p@x86{z$ib1g0S*O0oLky$_k^sAH0t8&idLX9>-s|%%>V)Qaauwv1%fR0t+QUI&!4m7`&E>{+>U_5=D){IP&vpOjb64(}<W%&$7T-;?-<*MTT=>)=Y>M}Ud*xr=7W$35k&Or>f?fNXR=?w1%WN<!Wp#mBbOSJ09Iukj@<!ylpOl?u2Z1zt~S(qD;jOf$sb{)qehu6;X{=l~)5~%l%sX7pR3%-Fvs&Lre#?^WFqP;EqA&Gvqok=0z1}!(P!Xvr_mqvy+KjOdoLcjN<rqlzS_pbGB9s4Wn0MWK8ydBtsn^Ng(e%T7!h4xU}fHk8s^u313lQE>?CUFlTs9rllE#t$N2yX4t)~_!D+-v78b}d+iUTY>xHJEEr`RrZWEjWM#0DZf*@AoT|=AqC_*M?XFuQi;gma~j=Q5y9|>*(p!gZuSr)=n@3Q4t82jIS@Nh=5rl{<@0-1@7o#+J^)aS5qrGQ@t>Gu#F@Bu>2J2?4CV<iKXuv9HdK@ji8Z;^kE$)RMoHrpy9M{J&F9KE-)FWj0r}oFUgwsE)K+!`@*9q#5k@*%B<dVOcOHT%(<R_W9&*Yo%R4a!jnP)<Up&fFukeLs%;)Jl5si!8e#Wa$M*V1wtQxP+#I_>H@ns^EP$-ffs6>L(Pt}7{+*21(;<{r=){Ito@Xr3|G~bv$P`>sDs4a<R$0^Z3&@dL?gIv*=E4PA^&J)li@R@v@lt!Za;bVmd_8=xy6I4$GGq*~wB%K(0@0H{9{z<NFPOZjz?;;j{fExzk}v`cx#}Xp4`&=H%#0ycgc1S@WgbJ7u1EhU?>m)hQ+aBSkClV!M^DTlEO0`{V7ckb*rH=$0kEfN{+8`t9L02ajm35bsb1AVabLIIbAR5=q<<4s{94WFuuoZiVJ{<yzhkuPm@q+1hXzL`x}4bVN%V3bYAb2Me5~sbL)BCy*%W0jdKvn1lV?=MM@)d;Hz%Y%N3U?G8b<j#dmQ@sHNVYArYdr!rE4|6y=ok?LEt!7PWMn%+rJ^0f}{0o-6XUr9zJyectx>r63awtVTB`9<gvi>UEJ)+eU2w<Ctdb8D=+2lQ*dTCDlQAQ{<7E+dLfn-%%`@wxX{|S9>_*&u%5KF7qZ&cQO-ZgfrLeITk9%Au<%Lh`KgKaqaLDPK{t4aE-osOz+Aa%rWcNl#4JG{{#pqZ*vgM`m_ohuf{-M!u0$kMJI@lBpA!B;FXVXc6ebfg_P>>_030(&2uty}Pu|S<5Xw--YJ7DDxI)#Sdjuqi>Gl{yOQV@eq<;%87WAJg|MUg0pP|~3aEC?0n9U!CU@J{pW~OVJ7tQnrpj=d6C6O$F`SBN$%V5v|mTtDK2}CovcfbQK%pMx(N!b{lbohCkh&K8SxA;Wf(-M9m*D2ODj69R6YN5{nLiq73Mw1GsDjos*K|aVNV~Cdx3i#utrxx_J^=P|S%|M~+KA#mOnMOczz_ArVOV9qHegylKPRDo|oR^B?Lb;^r!AujkkPo3ZngqaEv$!dBpl^_>ckf&xU%(XhWE3NkqW<K8zBSVcsuG7Xrdp*w`5kNUpip>)hUOz^famrs2Ud^7VTDeLdxQm$Loi0<!E@&fhu|=T@zo9RgXm@Xt0kaasg>@yESP9XA>0|SDk)0;ka?U<*W0Mi`0sDYdVWXoVQ!}rLAMlK<GCeb(-Glxp2j^1=~X%rngnHPa*!?abYu1t{H9IhH6YsZ#<X<}HF~(<0?;Qg)o=OhU8FUNov@Psx3GKkrv;U6qogz1*3nQ@MC2s$I>=R3n7MXHAosxuj(v&FVHSpVIByPPyZXM1cN6ePzX`^`1fRVt#FU}IZK8lfk}qsLP@GX7^^U4I5m_m5pkpW^xbYZQ?V9THXUq~qKmCrLR|30FN^+B8Ma%f)N4Ml*-?~6N<Ji!|TXJ(t&IR_(A<0gagYXd+F5xRa<ZJFt#4bsv6R0SatU>`dre6i(AD1dzc+sE-0$Ba2!%yuSREV~4udOCoVjw0WTZwJ1H#v=<f~|n3yz`v@nqu?QBPK!$<I0`XsH6f@_2@y7$8%S_f)o^%g~E0U51zMX!avJI74DI411(cnS<o^WHe}HzqGbdIcea=+w3x^z!EDFb^~;_C;Qzh<Y<V1aD)Cr76Mq((r=lX@wT<Aiu#cr$y1jA`fU^k`&qiF|3ljssgopq@1yPAuvwS5~xx=daPsicplXZq2)zDXpzg>CBsGZ;C%57FG*7^3TV(a986L2YINEPrTf_sLg7d8r2W!3Sv@1iMrKG56jjvE3Be1Jo9t}T3in-jZOtEX<V0DGGjiw`y$`&7LzfO~mGq9BqjeL&VzihBX{qDZIrEFPN9BsU8v`wzpU%L02C)z93JX@pI|j5L@j00<jqavcbP*eoPiN|r8tzRXmZY0Ur{fi6>!{|aPx6!KJfY&67fVcwZ;Jkm6f<WOUNp)8$dq@w4cMH@Ve@c=!3v^A5CSby?mxTv1i<fwO?(pc7`AbF=U(9_8sv?xbm?!r~EoDiCwxl~ZcGevzG9d;5OU}b(-2Nh8B-0p)Qn4-~#LYsc^asv`9xsn9e)My*X{nzEqYvO-5BGb`M6IiFsa8}bKQGp$?#C7bF%nE4G`jdmXvPdC%t{F@?!AfA=SzPw0lA;%e+Q-O|3CRqr2xFa7)qr>DRXO?cvtYwil3?tmXv{wj=(b62>>wQRVVvTlM4Lb7xK9`Isw&$#wjuL+)M4-!neL<oOm<us`gUARV?bjwHMIx$9W|qlu%&SxYF>H^W#h2Mk9_&wkcyPBzhsf3J^g}rKh!!C39aY-z@JaYgv)$V0hc}r`@d?rDgV`#N|m(^q1k*em7h_rczESIJS1$d7IIKxXHS|KDeWO_(oXrQUtI-S&0PAFmyOkGKnHc9`3RP#eb3d(Na-Mihv0F@^wH@ibA5<o)@HH=ieH02e+fqDLt`So^Ebnxf;Er>BxkTKR{>?VLsv8xo|++ifchWkoE8&4YSjaxZ=?<Yk<>g?RVNLeluDQ1&l3(nAlYO^1&G?D<M9U6HUSf$3>V&i9U7dp;3N;HV}yhb)ZFN<oBtXeuiG8S%ft;{0c&YS*cX-I*EZ0Aw<&gZMv#!|O^5A7_(tbG>F<~k##Ctv+`FqAWizT%UaJ7k(0?t(xJBdmy`&NGoJb&xhM-VGQuf3TW9doKx4_TI8`kVN^6>R713kz#ph6Eh)VNnIWkF@49^`6W9Ih|3fOXP+Ii8@#xQZ3Jt|GU#lvIy6msuPb3y%mV4ZUBOp)ViK-$CeJwW7lt^`aRmDksA}$*7zv=(;y`NIES?G>Q!5ic2mRxYXVCNvRk5{}b0=6^;I~S$uuY4-LYUJ=*HvQQD*YV&uFmH_(^D*@AKFM-DlZP}n9!>Cn}F4iu*`X;})0%bx`Y!V$y|e9w+o>ecIRdckCmBO5#^QI0IE&IblL`H~TjX>d#?do5l|Z)D(wmRo#ATCJ8tlq%M9PV*}3@lWJ+1!id9;!4-1FBaZC?PnCH(5#&UMl!c^33e>oWGRK<Wj%xI-)>^p_)!R=CgMbZTA%25djE>9N4{|~8@c3F#;QB4QA1|jn;?V52&SfosqHaj?8U_K=ybHM3z~vn<i{-35exZl-iI$yTf|qkTqe9As}RE=K+EEo`2&Ty<r_xV*%)#PifD{Mc!CwV|MCNR!6$^PfI-Qi1(O=?Y!kO1Sp6~=8WR59X>@~aD_*ql9o}fxS|oq2W~q-I_k9|GpVKvgL2GtYK00O@wB!`qop5M5H0>%&Y`04kPXjx+beWJWdh%_LM2`)^J3b4}u<l%*HNOL^)0_OJB!wbjG+$Nl^Bu@{PuTTL9x+G1ZhW>KxuG!>84BFafDI&2hQ<2qCqO`o3cnZZ*eNyKqM#Ei?yP5y9v!yC`)?<#52&?*it{#frm^`PLM*RmXASz=ArE|==Y$f!=L|AkmL6;so7jiMRPbOGlWz+nYR&i&9ZLe{kWhKf`-5}2)_QY26r91_8AeT?>7uW>By5Q>e=isL$S(7OpZDoZ-%g?cb8SQkXA}l5>bqztoam_ogXVgj^p>SRo7pn&*sKR8Wi$(+>LSc-hD93oizLTve9zt&5n|Obuo(Ck<0I#pN8XjUkPP_>z1+DTPLjQwk7lU#@OuztFc=<-WFsy}MKgq}X~Y@$_I2ECo*%6g)KjRtyEnTg<6Q%=C9&8r3dH!*NFkTfIilm(2<BlP8+1U+oo_89g~f&|EsR>?tia?M5b+OvUd?l|S5q@T2xj$^dqYZ1(1HLzMZUdv=BHXVh(bdA;2}UW@NFSh-lb?2V7DwB)Y$;7Ec8+pGXV3Dy|-zOL(HcV=uvgN>drz6oxSvqh&e9zKyxX3MNvIJI$=QMA_2oQBK`&hJ7-;!XkaV$-Xj}c<2(Yy7G??-U*7wAR!s2Y*A7r4<^V+5CIaj@f`Ux}|NFw~<<0FqHxN#qXFhK>JV=!-4WYa@?jT&UP?2gzum8bQ0vK{D*;&m2iuWFPXjEL<FM`^Sk5P~&Xpuz@C>+rW{k!3h2K%252~+_(?9dPUtEEb{wL2`itnI7<v5V?ysACiC;aQ+IqjnR*(~?R*NXZ;u#ZVN<9+E`S2j>%dfa-BYLVgo9rXIIVAa4=1W=PWoTgwrsBw2lH$XFXsDzo8!AtpYAw1_HPudNiT6fUYDm>{L*JEan;SLZ;^iG)O?$u%}XR4=TGJJ%c|SD<sWeaCfh(FN#Gql#hA*`ld>sm|%-Y)pjI8?7QS6Q8y!%L~U{>5|?-4S_d!%J$$*;*2RzaMJA?3BHk|B9dnt5hWUqKymtFF-p6TfxmwoXiCVFZp?k434s^&3)>Xfw3Y)i$mTPP|2Hx4Q{e(Y*#RTKuYr%_7W!D5DC`gA#U5HGwF|1j(m&!4hKF-gD7UtJln8zy>-o{1I`Ti)n@Crw^8&S$X}6KY9gEu1tW)bbWsQ{|lIem444Kmxy5~U_Y=aa+i0S2DR78i)Fi{tF<@Ia9toHlb9b8H;M{tL`AR%WOyW4X{=ed$%3ONjvRK<&MB951oqx!4JYv7<9IB&gko!R6>vGK0biG}5~`yUZ*vQf_3i=rm^xhTCDPLfl$I9SvCHA5v!iATBim6iFsRO<;SNGD}XOWt?&dDO)c&6gYk7uF$>S?0{X+|dJv?BYLeIx5_d%1s3=knYRmEa{%+#x?4oM&6fIoy}9{=>f}(It#04I|<Ykh@&z%pf#EPK?&BM{<H4`pWonwWYR4~1ed5wR>=41yy?MkiHw<B&@{Ij<cU-FifW6U)>r?O00hKa#qh=A#8(Z{f6S$l&C5)ydi48x{B!~Gw{YBu<<r-As!5S#jvJA%x@crwP$(D~57w|==bd!cfZL+en4G$hrkp0lFy7*wpnSJLyw&;&9xx(eVGW*2mId??fexMuAKP9TJbu;pmhZ!%^(WOep|H@=DWWEHkQ$rkOz6@CZT$zwSbwXP^fxx3s|1Rj>QpT&NOPVo;tC@pJe1i4Es3Fk!bR5|x*8h8g)hY&+;{2^`uBszj$L@Iw<!g^+C#)Eo<>IPYCs1$S;C|XkY3WwnYA@zWo^l<ddyD1$=Z8-V{1sW#^`-E`Pc<Iq(%#glXRn<O$XR&a9L=#l&BvKB^<10YA4AhBB3%H$hZxr7JKQ|U2aVam;ZSB7MeAuLcf~VK=<4lfGmWs(lST=Lr-)~@L^RefOw*L-V<3!1`KMOje^P%R__>;L^fdbR86}pKyz(H&LHO_enB&Qjxhyy*s=T=n4_Ey;mH(A<R+AEFV$^eCfpI~_4PwjyKvnO?>2l*zyNGR5SW}}S7mL;kg1+<LMsnYDTm$gl+N{-q!bnGmB^d$vVWuN)fBN-0AXy62b^Xj3%j(P5>6N2f0n<+wE0JzdnDYH>B3vA;Hht@n`zHhMp)4)8n>y7CZ^3jrIv!9)AORy@gx97^@ix;rEd5oUB`w)i9s@YJ|IcIy*@{>>$n95Ga4MwdY#2PnTP;QpKJQ_%jl&pik47gTi@T)1TMd<$8v8yrCk7xh;gQ6Rw-y$TreRh(8jrUPXe6QFFz*()Yp+@fCR3+A<3PKK8LEzY4)_Pj=@6dh;&gh#AUoujC67AB3)2RR8bc=Np!Ky?`SVN_7oDNKzZFbW9vs6Nf*oYc4bN;=40z^9COrG1l>HP3vS?=%53vb0&r<TdE3NE(H@f36{_sfnu_ujItq{nhW*IuQ!<Z~7`qev*jNX5CLj02q>wNBCQ?E_(~L5vK2phaGJ2C~=}8Z#=fNTb_CyOi6^zV8?ZXS>1^b%Nv)`?aKHHl05{hIeH9(G4?5239Ok<QK&k15q(-c$o>qG=6%VYXh8Np5FrRXyGx8#J4wkR_<WHw^RH4#NcOq9ZF^c5k5pnO}wEBdxAa*`yMt+E9n8yS0{rU!bIKP|w(wPJj+dip-JJ6ySy+(cCnib6(?^#pFwSmj3#Pd}gC`Nh5wZVPv#klLYsSJo0yJo;&6J+n!5W|1n%3f+*QYJg**?-OqE%>|-zJY6FH3*0uL*N1Iq1#9GwsC~*@wMu@TNQ9AT%h~g^Msq!hi(C(39$qi!N}MALakLUio`)*ydB~$@TSik0aw`dWuwKo$%sDo518igfTNF!AHVmTDMIZ&)?WSNIYYSkF!3f$%x!}d=%t9ov$MzWZ`y_xepFlOU*#->3`(S4mBDD^vZ;;ilg=?@j6-*;<icHw?d=0_5|MdzVR;;VXlg{f^7`a~3DxD0PgrVV3jKKyaW1<)GkI2ZJ+NJ+~ay6B7oWJ)OLts2G0#qwb7*ndDWopmwpTwojIe7l2*WVLUMEUf3e<R-*)7|XyF0Q{L!N$DA4&!&1OgqRD8;s&hu^l18#!0rCa~}e>M=j?M6c;u_T;+ReLUoHeovG$cf(|K?e$Qxl9%C9p3Tr7VbbNZm^2RJnpC+da5AVaS(r5yLF8$aF6UqTT)dM#60%m~i)x!&!(zfS-Hc}*C4CjlvG;&wrHOmzsYh|~GaZUM*zJm#tBhRf`LENTKczev+wg=TV!N+tV>->*Eq(*J6<iGr+*o#-K@jGrA$BK3Hy%U$UOZp_*qrV@fh;2iLrlq9`*Fl}8c)KBIqM7H(aTn+H^CpsEiQ?+!@->mQt6FQXIE+06!x<(q@*+BX`v;ML8KFSWrBhB>eIx$)yfoZD{ENEzvZ6ZSt$^QQ_C=X6_8^pIxqriQ5z}+&51Zci!z2+TBO!UvAKZQhZyHfzw7HT?$k94IpI|+)Z7#@k8GDr75oR0<f%A|CiYOKt;JJG)BsTD+P=}IV<yI;C!+X&)J1#81uK9o}V<?IlN7S31!e>u-E`$+{$0#Rbj?uE5)M9n=k!8!(feQhvZBYlGd^QCU7(qt787~D2-F2Ic#JU)Oh_1eZ?e0O1E`7oFP&o)Dq&OsEC!i@%o2IY8g8#rME-dF~w6!zO=FY%?L4r(sVRY(KiaJz!H25*t%nueB^!{I4=AC*$?SyzeVldX7y0L&(T8IGEs~BCBm=3&3&|F4mH-ERp*$!gRN(wS@t`^8%`*fIL<;pw=cj&<mA1*X%XY8(O+453G!%RVDK!K#1Xl!g$iMV*A@)zz^;RTa5K-8F}N|V5|e*}?Y8QHG$SOsN|*ZjQ(@hq|cp?$kak9Mg6{QIC{*|+?-Ze?tg+zg1bDCQtiiAW&6{Wh;-iU@8FN`(>ch@XZrRG96Ccvt*K=tFAETPUr3tjEQ@;#{J=$((_r3p6QUW7k45+RRXe;)qO@A7(Hks|mqcjYi=S8WUn)&ntcjg;p-~1mVC7&D49OE(HRIt@kqyeW8v%=gR2N#`13&el7Gvk-j15?Io-Hk?sZFcIym(um7fp?*$ma2U)oCu-bhk4Pfk*nqtrDWTAF<x=^}|v6|Q(;ou+-1^o~6u<%Fy&Pr<<$3Rv&=t;mBq0}VW*(vL}Lz-|B(Nh$WvtA?TQ;L}tyE+U1U9pE|+h;0;7x8<H8f-#QlFiMb1D;ZBDDYj?TrnYU&8vmH&|{fcD<W(&=%XWkGfXzVk86X$4PZ~OfeV7a6hheIR)aho)T9s>P*sLgHeSnJa<K#qC3_yA#85tLnaOKc;X@Hxra}k3N*QG!pQl>rnLL$|4H*fO`V`Tnvq<kC)8}F0N7iFG^O>4eGm&l2K?}EoA9vR+*Q%Rv#N@vrL9n?Vj^p)!z)e#0|K<Sdxe{WpZE|dgrePrr=Z3boDivx2kZeD)AtoEz5LSnw6#%T+0$wIxDjEhllRJeEtXCNUnVgry;dsnoSU;hJ(%5|Grf{tiBn~<7oq}$?_IA)?De|OmE_A8EYMe}Zy_i-x6|;KQXX<~MFpje)RgzU5#0qJO^~@9<-xWB+-cVt+jH*~=D^60w|9kyHVDZv6a@)g6JS&?9sMegasY=>2?FpIbxM>uz02O4iCD~bT?YL@*6gcF-XepTtBTCvzv7pZUDEDU&MH(<hO~5H0x2K`oH(n%yoV#+kV~{ER^$WRQNTy||lt4KRakD!Kn<<ill;QeN!($}CMLon_iy#F~51dvxJ5%>laDkr!301y2;0Mp~XJHVMI(Kg2+NuH(6*chs5(5p}N$RmzqH<X!8#%b75~Km>?CT9p`yOi{EyvPBk_+gRLMDFvDz-VtwQ>s&w2!z|zk%BfIO~8e1#akAll}`vm;>w_&KWKy)L0IK*cGgyima<h?NmE8`OllUd?@e@yls+sx3LYsfsXD1{h18O4xe=)Ed!O0h(seRN1@;b5_ZEji_>B{ru=c4ZsONeS;51kLrWW-<@yAWsv5?t9zeQ-l%`*s*HnLo6h;Dp&woAy7I==(+kes=p`)*7M&f^9LA6G(U!E@b8Drp1Nyovb_=4BZ<Gh4aO9)(;$U&=hJP)GkPpP3xt;3@LsLu2WlW_Z5G~ykP2;%nYVBBr;c{g}%Et>HEh+70na^DR=P`-U#N)B6D)M_cJ4*3|;YaeXZuTMmR9bl?y<(L?;-41>aR=CUavkKiC3(|?Er*4mP*CM!=bMkmIHI;HVW(MRG`*IEQnmr3MfPJkoFs8)6szL94el<RO+5-A39_roHWOEsjIs8L%z_vVGrcGiwdz*i~kP1MKnoUA7*D*<<z5Ma4a(OF#FMVRCH=z&!$C4&ACHVYU)IHYv;TfjA^@d?3oGKz0iFK|RS_QYt6<z%X=sT|pN%qWu?9H%U*DB;vZeiIHG?l|cla<rkgHUudqQ;2HB!C7`W>z@7|9wF5)Wi}f*e93*g;^0jyuVPu=F--^gG2w6t2~D;`H2z-*LOZk!Z58P(<B9O(Zf^j`FdJqA~!Vw0Nici$xvswq|Phs`OQ=sY@ewMX205ipqvWqKi3yHlzKA|e9;oSKCR}W{2pWsx#(L7IaUkmbm%l(<D_2t{4eIIVBu)!8;Ez`Y+`}wgk<Q;eZN|%8*-hAOHY-Xf|s&2Pb!x3Q87T1_A+%i`Lpk&;%y?*hUbC@4&M`SO+c%e{(I3jyONz8#IcVj62Vo?!>bBG^bSGBl^qIn<d*npX?9a1q>6v4^6l{|Ue|3yL9`B3zF(Go_moSntm@BASOcASl+ZT^+?>NRd~WVW0k-2|;eA1|Z0Bsm4FmdjS4E01NATAOMq9kqf}A3KssdCezaJ1saU)I08JPG>QT~>*S5cJlJD!^}p8^jb)wCj5{({;S6Q>HkZPT*(8YvY5sy>1{Rts!wuuJ?8LH5dzk*au@fGZNbHUXJ`>yJPjPTO3fmH31a&FZ`JO4-<4P=y-xjQ%-{3ktGifW$rKZi`3G9KD>kzLD1uZS>PuEN^`Q0%knw+>&S@Sxv_~M$T}*Tc-T;9~0`;BiX<n#P#hAQY1pnX}3$B%v;fZ)ZgHOXkY!ohONM_V8~VVbjQE>5rRzsAkG<`!}G$)uQ7|Y#LV-8Dbg-dL=Z5`(s$m&MRo~U7AuXEJ4>F4ce}D1*3*)3K$)ARQlwi&>|emMcqC&CK|%*e@}Bal8DEGJ0YU>^j$jCOm{r4(2LU#JmYKXHYf9RgtykIfn6wdW*BV(3CI0z06U|o*o#UCBR8a-Cs!1h}2k6zbWs#RWy<v8wep34HNxAVzXs71r?~O%ce3OEKOdtQ%CfH^mV8V=d$etcIFl-fn{~}SsH{475nfiCF014mmfy3w??HHdl(zepJ3UuS5_=~J-(S+>iBsbWjvY|plFY`qzr+@h&((V_SkuFt-I%dQaosSeU97+v9FBqo0a7+7A<>T>EGQus}WR$!;kO9EI+=~)`!JuK8#<xQkLjZy$zmgJSo3&;+jNv#STnn3*#!Uu!k#XYi8BrBIb%DD_!}WJU=5KvGs3H=#Lh><F%o%({-!Enr);1#Nz!_z2PNY6LC=3yuE?Yb+1i=|djrfh1B_No}SKht_vevx=$w5(~Mkf7YM+-rw0Pe_zGZ|dbB&(Rpk)R~_A03M!gv~CC3O#fTkd>FaLY|qqMo-H}lX*vidAzhKkj7)k<S@koob2gKV)rVOF|=FiG%9<EZu2d7UOi$6E>d*PQ^|~zx`wiKf(;C796jK8FsO_g{6BI8dPWD!jBs^5OQfOw;n%=$4MjN8|AM-Jh_9)7tO1^*G1|8&G9GsLu>54Fl;{?nGQ)r^F=uR%aNZ6tIGg_=dFc#}F}4=}?JfdUXF4i6rOaP$)}%ZcMId%tKR4cKJyfbm+2B5J%?|D-sWR1hrZA7;P|PfsK5fY#=$pmpFqAF>-)-?ug{qYHO|ZT4DocKph&Fl`&j@Z1y1H6t)a8Y<3h7mIcd!%T_U4*gIcrec2-a(i$Wyd&4V&$6RQPkxEP6cEQXBNLY_XRDckgQ12n<<Or0kJZdK+FCKgbiVXPYBCIL-qgd#&H6sV>lk8I27VM70ynGsKDo_!yrw>|9h|&@~>IqIyLW)Y`w0qmVwe`Rhk%nY`cxQ$X>i7QaD0M-*xb+6Ri8IIS6t{-h~*0^WI6iz~l=ha1u-KXS|rOizxizE-G@|2cI0g#f0lh%6vkI+B=BNC*Q)2b>1r<}$1{%!syF3m==1jZJUJBxOn|O_Hi?-f97X1kz^!Zvcw`8vSi+JBIqP+c9@DzgOk=5+>^}Oi%Z|nf$7mW~;61oWuQ8cB}o{`!uy(W;%Z$yZ#TISKq&PZtmebcbo5D{znEqdr$ID_2okMXMflZb^9Gc&rN^W?o%ObR>n@<yZ0QXQfmm$FBIzP6JI5FDK0_S7QPcxnqJBEdk51yQx}rnx<-Wv2orC(&J*fu32WzTRhP-k{5mrU>1e6v4B<;{%l`YWn;RV-4}CdZOEvo@bPN}k6i%M)+|_kDmoM^b_iKi6|M_pai%(%g@BDPWjyX3nu3BnX?YxfxT7S)gsMy_1qv_FQpddGRDdB*@e08V@NTa#MhM+Z66Ad0w{R>ZJH7qHry`V_OLmbozHlp@swVR9zSUIOej8a4-@TW!sV7n1Hd}~4m706ZnG|K|8Vr#v@B5SF43%F20X(*@ImKwt@ck<RM9>$o-T_;nUu+u}-_dirjXcr09$jZJ%W9D*I#WT|wt&dbt3N%_tOvM$FNHy|Kf&l@5kpPyh#E4;Cc#x1-FpC8Tfen*tpyC)98L<#XEJ!4bi@4yx&@RlvM6r>R!~z*4tu>YyTLuTf$ia#fSBwWFvEn$$gLX=-#FNSKa}#Wzb<MgVyEHDH9_q^3mRfan5RE;ETSuRHcE}}#v#jHrE}Ka~K_MN3KoArfAQ#Xi!jK$?aa2yM4>hRLQp-^vak|O&h*&Q`JjmnyngLS-yNj&o_??xSPrY2V+w~JQW9>N5>|7Vxa7a2Fu2*nm_xxsFVlAeKh1KHVP~Z~?b`V9?Y-I~g;xdnO$QXFvApXeTztOR$kgzUH*f5MpRrM`yKvy?*Cq$cW;18uY?|WTK(Cf6^*4j7JyNw?!`NAj+?3JGoDMz;;gee)hFcu-r&HxW?mlSGoGy+Q|D3WSeEv@J35p~rQDA8TRDQF`#$9UWb3t4pMc-HhS$0L4{LMy^??f~x14PT}nR&qjT?;^dvK&|72(`&oP^~#M>m8=kTx{xp+I>8=b(}PB3Xz@KapBWH}cL)#j50_zJgaXrY79(?d1oLk5@xz}L=$tni6Ly*$Bi3T|9+Gc)M+D}r-=a^e#P26Gz(agnbjn;LCL5MYC!z=Ka_pxg-99Z|OvL=VG5pwUmeT%V(Qk0KjcOF51@qB>+m%8?HA~_pKsrh4^ekJ3u}z-DTLqKR^rq;(f>@O=Ey?H@?lCo$$$-FAX5)9M(iECmZAgyEJt65`?LxChx*9;e^GEE$BaQ~25)%=Vm_~Tu$CkxsXSAJ1A{^lC!C_$AK>j3{8fnvLvCrJA!XE=FO%LpR=A}M@2fuc@aEUv7<}bi0fNd$!#0sJgLhv_({7Rlnzh7_H+FTjxG_PGUe|`l2KeF;tQ<8n+v<oK#YwZX|$uT1W+)=7#1!FI-he}|4?eLZ55e4eTq=)7tuS~X4UQ8jJrT7~9etUQ-J2(x_$duBo87~7Cw_SJ^>CaO~vwH*vEttV<$>tnD*Td+()Vd)J?q(|(uQ<*%N1;Xv9$~w#yz$2NYKpDa!Un$X+VV0>W<~hPXTIXT2UP?F1`m?+?)k`FB148-2CP7?IpE=}e*niux&YK>M(;@mRZflesNsbw4n^U=02a+5(|L{M7N?lasXM&Jh}4Snx;c*(=de`)Sw`Y5oV<>a!XOJ)%z?4f#u3*FBd$11Weo8^);fQcK!y6)Vn)z<3=7o`QR}vuQ1T%=AIZ-N02bO~G1$d8e|Gr#?ND^%{FVjjs8aZ$ZpEZKno$LEE>v-0B9tQ+(2x%rTh6!k@4kb?ZS*oaWeGrJ(Mg~u<uDuPLk8Q-ZOGDE;~s|^l*nM{!LeIW*CI9FKQ@#o8#QCA6b9^ib##QM=)DDVE912uiB^7tIuRbNI|@yZkod>UKz|CiT*unN&54CL%Y*=H@dsV5!3r?&wax?3+A68SYM7pDrcJA{6xCQ6e~m}8CgWg~T?}u73WNg%2M^e^D8Jvd{WxxOmkvT?tze1R0g5HXLkhf)PFP1$+)djG6`2sMd7mta<eFeXnt8ybo!SSm_1akwkeY&&Dz!A-q?;}<c>GZ&c9=R4qf#u^$~M(u31+BhY6fZw)QJrVw48GXo{gSv`MHd`Z7H_msK~z8JPXC=?IASLP)YFpm9X6S@F&$K4RUH!x-2}d=!7v4aW7ZgRb`3QW2VMP;E8IZ%w7-zz)DYwgIXx}WkwepSAo?BbrJwSA%9_*xp<=~`(A2{wKM|YLIBxz4zW>S7}06;tV{cX!!kQhu$Tp3@e3=3UiBR!kUA(gS&&jsl!W%pBB6kX*Pp*Ae*mH}m+dqEo(`;AUeNjR+7hR<rE#7n&@*)<V8~HgaR1jB!p@<+veObl-jWZ8{+Cc7C=b2z5znkPQxx48p4B7u%qq!OW8i8KE-|n<IhU{gTiDjS)r^ETq|7|Uci!0aVw)Mg1KM=>(Sh~t$5?g1BkCE+e5AfExM)-UDB`MOhil8@?I?)|FfDM6(z^vTSk$tkmc>9-$O+$)PJ|a<^(yL}lU$17tF3wPr375m(=WM+q>}b=|AaBs>De6G?MZ`%VQhno&$f;UukL%yzbDYF6<a4193`I%UF^rN$wRkuAR}xVlY}#jfn1@Cl0oBUO@pFOaCqWj5`*(0Ei`*{zro&O*W~c~-C*fHKRHSqW(iSWDQxg46~$QT(<vH>A#sMxyGX@B!FK=$S7*z1YZ|5DzM{2hkELJ5Q;kTKF+X9w^VzJ39{|Q@(~8QHWeqUPCbqHm3q*@16t)&gPAQL*W>mq6RzNq(D+}}AFls{nt{`&d!mo7D(>b3B%dE5rIQyW8n%$BEmmH5g%^JIc3(VZ5s|#D9W+v}!wuV&wFmVsbS-^j0ADY4Zjo80hXNHDvt?T*Pi!r^VNFbgDlN5OSPI|^~ZI2B(qPq*SCj5YBYHCI&Qr1_MN-~U^Shi9(0z3k@7F8&8i3C~hVyeS}=A#{Ra(n&pvbD+yFw&x(_p!MV06Y_)mK8fXSNQ?dR)`&2)05JCWJjd5+9BSA^)l*w7abg=Y1KuXO#pS}lh|C*QtMY+;S&sTZ75(j79s5htQK;IkLxkTK3H72CXYqhori~Z>bWei9ov$j><6`k1+<sPyA$Mx;L+lZpc{KM2^kB;XCh9ao=^<oU@V2yPEi7B&v00zOz+Rvv;r;f+K4K{JWs@KaPev;r4Z_d<AT(b{(6(G@d<AUPic-g5^9q~T~X<G|J~+(XD1kBS+CqoP`w2j;*0d&2^04fGfm0T&LBuMX)&-ti=~v>urHxqlSGtLW?<IT&vPA(w*K<rWF`Et7kXKYN?I-_`!>@sE|-fF;m&oP22uR0!M`sKB7`t_5Xk-*#EI-xKvR^oeiQ=nfw>Hu8>fX$4LNYh+OH6~D8NUvrZ!fct$=y8J_?(X5@{Ji)X6dhVW5|6=V1KKDXb#%2~IuOOc6V3xknQ7URzmd*Q3>uOT5zlSX_Y!Ib7OVHH}E}RPn&xgLOkWjUzw@sRCZVc^w$_2>wpuiV>z~^mU6EfYQND=dCLfa9OX9%b^Xbgxb6VbSi00o`=8>7f>QIh*@W2s$nQ`u8*t`G?SSk9vsZl?43|{^&)p=JbfPW+hizr_xrS0*v2ZP=c^=<qu*L(vuUe2v<45mq(|alR$}f?(Rv#64HV8t)B;YOZlYO%BLXpi$MnzDFeG?45eT19g6p_quC!Ty3SW2njWdQan)Q*v`^gXk?PW7BTxuPEiKhbfz4><wxJ}0CfFeH&5-v)vG3AcOkRauZ(CA~B5X2Yy+&cjbK6Pe@+>%$AS&-IhVDMX<<eg3;@&8)t79FMD+)tS7GGi|c(@e%JOUX1?cBqvpLaaM0q_;hkyAw6s;@lYMU?5DhFlhNgVFhG%3^TeT3VK|DV=;O2Q>50wjA$R!gBI)WVermunSo1u^z{jKcedBl*?p3)ITeP|?oV<#7KT}fx3H`iL{fyAS@@8T#V#GC(VnU2@bg-y?GMooAMhJaEbHk3aCnb#U!s?6;Jfw8EelWuC@+>FMK>m0w3AmA5wa;>$>|qA8s`7joRjfZj=|;ceo5)sBH3kJ)A(XZ%FXX#Dt?aQK(Dk`_30LT&<G-1Ah)^|cuUO}<K*KBvIgu0M76vnNEngcE=w?mgWpNdeT7F{cj$Jl?6I+4t`7)muigs)!EEyZns%*a83Oc?qah;1LQ`+Yv^F89pOoCs`&WkGeuG{%K*1S)vXVyHKK@-L!V`%Mc{!&9I~<6&K54`nyo@OP;ZpEKosVQ9*~1A984@pcT-dECK}UEpLE%mysL8^a%GL%iBo<Z)65BMuC5Ghf5l7g@*F6S<Ik!uGOSqC{v}f)b2ALM9g)2o1epl2{%F1>^JA<Y`u=EoAJhqei!ghkE(QA6eb|Nte6oag-ZkIe)0t<v2fBzyF1fYfM%P7Qf+`|$tAEJ%Rwnha9aP26SPDJR@ra<}m0`+(rRsQ=U-J1d@DN{gE$*}L`rZQe{EiXfl`CoELjGtC5m5@%ez9f7i3*=U;8Z25{waMkTj7<;5P$o~`!aBYZS%8_Pk|QbMMt^j-=jq;8{RTKCw4^tK)gDO135;7)unyBqUk;7W13J3Cz;&mFV%f}G4Lrx>w;e>Sp}~6MGyON+YHA27B+TrQ@|78$dwpD1q&cpkTeaazKErE6^zuG|HPnilKKOPG8H7k6%|c`W<*AJiddSBZmy|RPYs<xb6N}|Hb|bGna3SVE&<g#zv>ZVdeVa{M_(4yx4b{`T1qA`q9Np13d7;+@>xTmYTlGqLs@nTVPRfGpeP$2CvXU%!qXi^T%;I*dwSj{$DU#O!^8&tVr_XNyZ3%`S>=^iY4gG1#4Fpw{-K}Xuq|ur%I+3Y1B<Z0ML%zAfnLmKc7=1XvhN6WrF@rA<QZ@w%N2zEzk$aCPLjW?3OH*(T5zw9mB9Qe7+`ckHqNe*CRSPtn@zi&cC9$%Zmm%kvN3zqAa(4LRTwXM~3ML(W|44hbQhne(+kBi@gTiS4o3m@0SuK8~LwGJ}$Sm{5POO|S6Ql{qSlCStj`IY6A(wJ|G;D*RO|FFGaEum=Z^-=gWCx{Y)x3CqauqGa+wzTOWHxPdi>c)<6SgQ37Lyk(vSTxz@wbf1;}b?B&e#t&r7~bbh(t6k0vHBJ6cGROl*~cbC7PqSV5KTu{oV}+<6hD@7FIe7vBlg;!LCb`pIJgMtWTor4b-KC<h~WI#hV{gr8N)iQXXH9(23Kc2bxl;um0cTJHzoGK#qUj93+13op~4tJ6Cf?h9z8iT~1p-W@{1rX&2u^0Odv?sE5yShDTf`&r;?&=D)@bK*ZEmrQ+B4Li_gGqh;UvXA3uK81o#+WViOS$MuJKxeKMtEXL;x(EC!_fEBod=W0Qx>9L7pLSzkeUzc^&?Y%k3BzLu@h(j()+m~VL9@jK)VD^(nE(rh|17dOFHgRNffxBo3w0UZ$1{{3=W)L?Z@K|-kpohwSKF~qh1;qN|>Xn5Rb?Y65CQcj{-x&rPEdVV5F94mH91Z^tZi&9bY5d>-{rs;_X1=C9r4z7&c%0X!%l+$U*LB@Tn+8frYGnlPP`B(cyo>Ce<>CJl3i1VR9x+&mdbIEB&L(Xq(9vIiEQSrTR^VV?piqZImOaiBZMD+JE!UOy19ClN5k_Q-V3=7_QID1_d0B@{K|_o%=>9rnuo?;N&0_}w-n1ABS_VFVD!j<FLCUZT`{_z0t|&d*+fyo+OQplvk6kOrl>oAw|9At1v#ist*`xzgP!Pai!s8KnL>i3;vm^@i=mR9dZ9tin>EP!!RT|Kt4#&y_tf3+6%2}lfmVZE8$LN8%RGG47#$AvSW!HHaefWtV?u+fqUgA?y1ax60(@VLkv7IRXKp;Ge?t|yHXe*VNwqZiNjfH2TFXP`v7706~(JTvrcdxu3SRznixjzXi42X(2s7+v+PIk^c2s;v$1`vMd3Myx=N3GDSShLnx;8{fV`(vcyMb^0s^n)uWaSgi_$jI6&cP`2lYT|M&T5I*>t1U)M&oK^NQCKZr^LvC=s7nqD){pw8z}K)P=v)yzW@zrH88PeuKN9Z@G;Q<B%cSS}1KjilR=CFO;y8GxFDex&$GmfO^L??DXR21O2$dHAyz9zia9cL0OLwfM9UxqHA%vC;j*t%^Cy{b?(+CJR!bBeA*2v*!8#!`&l|IGVy`D&ltmKf;lBxI%r=uB%B($rZpd^&dxuk*}8!Xtz)gcz-o5CY3p$BweDy|(488ZldnxIgS!U;OO&V${GXd95kH}fI9f|ChcN7TdTyb&<K&oZjZL{GFEM;T){SyffV$%d(jxk$lfm%uY`8=g|S>kUxKhm$yY7V?5Ok%vd5r!U;27T>`ozvgJkk2Pc%MqA+YlH3GGh852Oq(f<NSgXIrh!p*-Zg#FQ3y2(9W5G|)6;dzG^H%iCpW~=zVNZ)2J(9$2q2^{GUBMjEEFfThMHK_^*-k#evvX4qG7IT(!U=1*ow>N5H`lj<uk;J|Pe^~2LnQm67k<Vk3Nhs$;xedUlz9DP#b9c_5fVBUaVo5E1s!1ti;GU=gW`4+S~ar$-%OdU^}9t(AE}9DrCV{33OKUkt;Fl@h1s>|Jl2Sd0b`2NUkH{ubz>NXnRq8apkaF8S9Qm)j>y^I$y-(^ah<AHeiK97U>`&E{yF{?@2QJP<C9ENLngh(2pU1ybf0BlS+I<5NLHiA<@plZ*GK?SeSyAmo4}^rZ<DWlUCPTHiGiOBH!ae>-W`3SN-?PxOODJG|9J9K6##(5I`VuhWxR7(`aV<HvCJ5=04vNeiF-BeXat$bz%m(D^|JyvDqpi(FxkJ7krb_8E67>>F$21zXA0cnkS6DFQvqYjD~Ml9S4L3>3B&V#eGd{Wol_Qi*{hiLoLP*zFYX|gFft*@QK*}SbJxg|^EsF=20tR$8}uB_K>Wz&l_#mOibL~n|GRRiFT4z#N+w;>!2~p=YIwH=Sc~L`|2pt{yl~j)!4jcOo7uPIp_h4ysIeSE&B4VA(&>Ek)95EjZ>N2-PqyVBPuh~rslH`?twVG!@^6CQ2nlLYy!~5vr_%E$?-`8=RyG~{eGP{J9~0E~f#DNX?IdR7O42Xi_t}!TCQyMGr^9dlE%wF`*;X*^zku$%50doGog#)QSjbt2NZ<RTcfzdWS8lvuMB+34G=rlO>KX4T-5~!g)m{gq@(|?&a(~<S?>WAv7=STd9LZpLI(oCq@!fCl&I<4*KG0gbEqGdzLVCvPeMx&YB{XfUuH02xIT|6wWXbo=iC6G=gV6-o#S(Pl(r?G6w&2#EG77r>6)qQ{6F?KBs>m@rK8DqpD9_%nYJ?6ys3=d}!FaDJ7Q>kFa8#6$Gb@!?CQ;Gji^!nGPh^vehUT+vCgW4Aeo7!&>n1yBmv|+dDiz{KHs@v#m=EwygapNf5O?Ol0LX^5t(Am>GEi)nJjKDb0W|z+vJ~WfySWI%Y4}iZrp9vAKo~YCRspHRH6n5B2-LdHr8ccMbG0WwM`R6VIImwp;%oC?s@kOk{GvEq)O~VL4vdT%hUa2b{3uK!47=bFYlX!=<?UrYMl0kHY@lggLzII?Lp@2)>S?Kzn=NKBbL<~~ydlZ-#KG>31@|fA5l?xagP>&M+j+Bn!mZulY>dI_AbLVn;e8TDjAnM0;SS4pNs<uURUD-vZ96N8nd_iT_>yo>kvT58L^SS-=b;UPE@C4dxcjD%vZ&d8<Pmi9A0>hPEitZAn%_jfO50|rAYxr26n7$G`5%p!(_1K=8!Dr=Ao)TMB9jPgq0O`?k_~LhMyVy5YV`uytYGUFFHW4|B5s$wbJ$;~DRw{h%b}ldY;W7H4XA<du(tFY9N5GwL3wd{83&X=Vp3*u0{}h4md7LTXg3DZ=&irob{lr^BJYnzpc~2vXTbT-QHw(h(eY8a;VeSGmDWlEAHY(7Zii`=Q35;am`&$`#7#dVDU?F_F7Crf6mCXx*;sqfuRo};>kanjIPfttvppu-w&xZF#s!{T-3)38B04L|R_Yx!u?7-tJ%CW<9tfP)_NQW(d>%bZep*jI0{xPvxGNb+>EPZ5CnIq_d%#a|n<mx>^FMG-TAQ)XBbn1^{n(uz3-T?J4<M??!^sR^^C~y4p}DT(!38A!SyO?>o+byKB1#83n_3bknL!o;RulTBN<=F#a~p9xz3KX!e4;buB0ize-X-`d*u%&b0%2mKDf2*OB)X#hq)y)r@6A<w-feY?Y^k*AgPqcJzb~HUG^MP_yAT7DjKmCSrZ9t<-A?TgwZQA8@byhIv>SJaX{^Asv++OlBeZ=kBUBNaL5~inB%=;@EJ*^js;5`AX|Q|!|5iFTf+oRXGoI@UGbEh^(9rNx)&?f>^`W=|2no%o%j9JUQfb0Typ|k6&y7nf0X2B{t8a?wx9CssgD7rE2awbQpxMp2@1fqpjae|;TDY@X!_}A~+jYRsMI;BzF%q2BdSa+ezeoJ+XRy30X}BdY?Rt5xm4ah3R{Z6tuSmw#K<DVvY?thKex#};57Lv^3@!N!dbS8z%gUTBM<GtW7Vi84Yf$7}X+GsBh5eLd-^&;qnjVhQh7w8`hLQUT)GN9DVJvM<fq#Q8bu?--LQ-M+jqE!ffq2%dA-$enAt($iO0eDCam4IbtTa^7bJNxL`Vo5;j`+wxmrg3K=7Z|$zk{S<>(8C4qareif-<A*Fid`KV9+YO@1y~XzDGRRq5jh2lWoLp2%5|U(6$#6CUl8-b_X-&5Kz>5UrmsoY$OAB9h_bH_|EB&2yRD#BkJG(0XJ2~yLy@RxsMye;BQbSibY;mG>~WSNJNqG^AB`m4eN~~7=G^DwjT=<DYi7e8j%9MMWq*dGzPL-9tx>aiy%uJ)FeJM$Q4_sDCfGY&q6zw#Qd=X(Hc~%u0o<g@|BSkCQ+3TI%Dah#Xpf37IZhy@NS!_5lQ=flsu(z8C5GgC?9dr5HdHIsOpkcv9!{<qe3R)q}ZQh6%Ef!#)=Uh<gXdfX%-3UfrZHkpF075ozOUGz@)3*vPx`x2O*q3hTgf2|IL|uu^HTvX_ni(W=q28AS`y#X0sXv%NnRQAG=io5d0em`qU6DW@nhLf!VX&X99wwzY*lPwm!G}P(itdrWH&Kp0o);5xRm2b0Ye(g*PbV@jEl3w$8bC2!eB5#LAEyXql5*hMpKszXk<zygPz1hxd|!Ih5Yxa`zm1e`!{r^xitNP3Y1|59hAscW}EU!x^n4^t#^VaZl(pZfPft@fNj-aLpG31>|`u9*Gl$n9s=)?GiXkJXtw&(;b%n1Q?*yR{poyG-ngd29){RI;W;VbWRM<psb+&!t>p3M(eP>(u=_LjHJQ`>5nH=uB)uIm{Je8=@8E91@yqmdVPaIJOL9(ZGl4=JHJ3~D9ZbMR%p`qVmB6J&9pQ}Ce^UmPSC<1)QQo3RH13I&F$0;y@+d+&MbGmotpbF!id0V6_jBxMOIjY3&gxc&}eamJ3@>4<$HyGf;goxdZssMOX~`Cyr(CabGq|0e2<S{GgPO#f&nf4JQm61!JFcA{|(GfDNZi<M4A|!7>8=@gY97(1-(M5qWU}$d}sb)6w|Lv1Il-7f}N-2S%EkchLKVPpv8F}Mq)$e6+09W)>b+M1YIUI2}(Cw63b7auth#o9F$mw4^2Mmr~R8qeO&O%+hEg@mb@}sW!{ejIq6kake|rhjO}hJHqvXw)CE#}#KL~TlDC?S?o4RJ?<5>%%cGwYjMM<w(xw&aYe9}v@)#ZInJcc6LDzqYsQb=GmlYY!8{I2et`uB3HM4Ot$e7Yo+G{O-LDVT?)#hkuqTMaYw)FmH6ZaSS)*jqiJAU`!?*afpL&J@Sudff{U61sRIx(YH%w8Gbci2!*lL(69a&lr$imsBazJTF0+jLYhY9WQdYon^yS{R()fw60_;pn&%MWz57MX}USm*%N3DFjIP3nZW<fM@M(+HxM}sE!CSD7bXMTA8r;OEHK065OI_h!5TUzn_9e)r;UnscMgHz&*7LQa*PFV3;{qbM*=hWGqxUp=d>;V9RBBJaQn-iLQDqZnsU?n3VyJi@Y-OMK${-Zk<Z?#>n@{>AmN;c~KNE3UbJoLPRfDW#_|6COqBtp#$C{9&A2kF`Rc&BW)>MK`;2UH*3h)gH_S!^3iT!l;|kFsVOvoZr*vYq&dleWM0ompFfbJL#JYnE{4eS{l0%)je9=z9=|!}Q=XU;RJTi4LuuN7&=zqITZsBq9zwj3xLlqRRNVJ-k3lHxDtdt+Tfb6_q}#-zP9)kDAGT*XGDi5dJLqArY_m7+*E$f!@q*lLc}m4Cp-x*CPH%+S;K!Y+X0eHw4Hrf`6iR|ZT2qrcp2pb{zMwZ9C)?9_$`Lhrh?sL5tN17`FZ>u0C^V8Pa%d<;UafFa7K0oR?@Ds@Mq((>*aUL}IXucNvN94Y4ibs8!tVPn45vK6z`!sUmQd=1%urp+$hDN<P^o?I=-s*_3C*KRfT=!8JhAB_XRiC?tbPjw(n#}y)RD#%23TX#v;iYnR`fAG@CX0}r)6O1s7j#kfar8lI1-Hy|0~-H1yhcaPjmXsKmJu!`ef`2SiR2>I8YPhHw5YzsWCkeYlzwaMF8&Z3Rc`rfGXOa`(X78{X$jO;uZWw(>bmeo(;};0sGpTJPhpa?%pZ+B}s(x&m;x_01yBO2?GNI6$3xvqtdxwWqwqw|MpV$rO;uwNHPXP9rGT`=LqXF{UzT|)amYMHk+pwLW`>wx;k;ZPie(vpPypFb3XAYY57q$e?395nM@`lUCeoB@^iG)>2y<7g}84XI55kdg%x9A%a~DZqvpD)8!0|R*(OA6H8xTv6D53Ok$@7?_ijfP%jE2Q^}~|a?-rrvz)74$_L>bRLNqo&=H6FMMB$*kZ|#<y1SEW305$aaZ0KwL=kNl<NGq3w9~=&dumJ=-AaH<#>p>{GmK}Po<#P?+`x&WpnUIVPoum$3jPprHCzQ~gPWkbj@{BY}DILO|4-SBEK9zCG_W9Idobl=GpUz474?-6|!hRR0gVeq3N8N)z>HnJ&(vI(YQu!p6?_PXO{lzH#okKb4^XbxgERuz<+OZQfEVasiWj*YwlE=f@c5Uj#1PQgGaaz>10)ra}c)$;oi9;002(uVQDQyrwwWCtN=W0*|<Kx6l9(<B#?aIM82j;?aH8cto#$>=~_E4XX)ZEM^U`arCALFveI0=uza7a3T*>FP2@1j3_Znk$UJ-T**!YasQwURNnus+yUs%kDS%seFz2)G^~umK1}-~t>j1!Cn`8S<+deunO!00<W%4Db+Q=4qNHo-WiDy@V+e{sh=XG>pSsw|<twM(U{U8EH8iOpvgl3Tnp`g(%mk*2+Aw{{CBA=DC)q%EGUzM8lg8LfXBO8XDZ~|A->&d!7zE-$P3>0q4I@b;~4C=JR+RZw%ee2<g6i?g7TK=M+rSdus7kjY$;_rT?xqqalUCy)L7==loa}tqRXy{Q&Olye+DOE)%{ABz-E-M`l1E&~k;jBVqp|)Z4uTJg1G%Un8JDME4%p!vGUUQdFRV#l8pjoh}-R0);43K|X$n`IhE6*R!2`aCbwh?Q~(@Y0?0KO5}Qg4V1bFq%=SpoxCU!NkdN>=r_D`&;LCciI?mbdDpw6{#}tM++`*#xCloY+|@uYNO6#zB>FF7j^$xm3gihC7IXd}%7+iDUyNUYTKV=7sy2gi%VB_M<HE<dp`_TQ39F|tgJonu3ZZYi8C!1j3h2U;p*=nu-ed;9{^{0J5Kh;-mZ+PG60%FuY*owrX>SfAbj_(Vv``OX5ap>@<=~5sk7quAJXMM4`eFYIyIfo@>gU31F-7u$JHTX~9Hu|)t)y=g&gdI$jzY{It`QXftj2YKyZFp$JN`~^JK;Ix0(%A8-J*Z?Dc?;9Wv^5<Ho`yTk<Hkv4Wxg0&0^ktFR!?dEm#0Rf`!lp{xE$&*pXHYYpvLSl19BQX7zUCGxk;2D)F3?L-4&~=pMuOYt@9XU3e_CBxXm7_A|I8|4a1C;K#CUo{o~>>dAya7!sB9W!Z8x9I;mfZ&(64NMH4^+F2(pd=)#{stUx}sMtC0^yX~*KAy18wwb<N4Q$N>VJFT8N4yv77Bi$0u^C?Gf3PvnP9ABU2clIx9a~sc365~~blN!TaIS1Hs;g65<=e!pQKO66r4cc4m^`SQA#FeyRl*{<s<k{7@+95`0zp)U<_UF#xWdv9=X5K7+?N;o<L5CJHp&{8-2G$>W`a_4KW6GtEzfLJbOuPq^YF3D&szaD01_gi+B%i!BX!jj)?(Gd`Jhj=LqIfzDq;YF8L$8Wg2?pBCxJ0d86IAC6aMi`AGesBpZ!SiFp%{Ri=#PUVKA3kFB_X?iMFNL=b(<2u`&{M`B~DdqG;o*I=Y{k=)qb+KBNoceYdDv@!ikroq9*FwL_s3dJ^pwbneM+2z9KW_c)$^-03au5ZuwQM$^%$)q<vK?1HKe#jFf>D64`*rt{Lx7$F&6j_H!FI$cgtEh_U-84H<$Ldt1T@c;t01)_(EZy)gS!G?`+e)qn$(N&YZx7xLp`9iy*mJjP3h4D2k6zI|a>fcaM_Srd)P3cSib4!+Q;hPbB?xC}&48F9-kG{?3a)Isd(kF~HgD)DF_jo&kWIsA6`G&LB%S%YSeA6AI?|8y>$}@C+bo%j4W^8wq$fH*SjU8LQ#|P)T_w66~Yto72YWT@(%GK~al|P?SU;~^`*JgCly<K;=hp^2{60a#~3Z!uYU$%6QPUMsqd<db(Z*g+XYc}-v`<9NzD1i|PrI)*G_&RdU$?T_3UU9;I6W7h3gY&)iICRy|oc`Rk`+D)!u1O*o8!UnDf?YEgG?nX;SiTw52sk9wY4@kLT>1cbAu~q{0VB1<RqEIYTS~pVtYXxCZg$j@n_8?|OEMO{sb$SEgF_Zhw`e)zUHC7XvtE;o8RbW{@H3Swrov%BdeFs#M(d(ME@}f?@i{E8F@RC=ptcG~Q|VS#E4P?cE3CC}sMjPIHKD|Sw268v_OSfJB0jZ6%l$MosA}J91y%MbhrILli=ePBuSQU8tSZqz_;uA>Sj?({J$;%gjA6_cycU;fS~j%_AiEe7Gq?LjR0~7lyOFc_1Nks~KD^7#8zHd)A&1kZiG3f1QT1aj3`oVh#voe&bs<Pqiq@?MAg@Zx0CT)->aA~Kx9p3O#1zElrm<hms2Mx)G_4iDf=9dj<pOsM1g_7mi$mTEPt&DxEMU&YWh+m+I`V`89f=Fp&dDr}sb!1B`b1Gnjww$$CuQj3L#<6(2p7!LXC}_Z#5}?Iu{}lANOC}OpiNY(TDUrpv8f@xU=D<SHg~XeHb|p=OtFZxMG}hQT@9leQuk!k8m8%Aja#6)F$MSCSvx1YBuv5k5yM)K=Mk&SJ7IFr5rj#Vv`JGD-GoI1x8~`psfe6)wX#?m?9!DBdoar>kcBqq$i}HqL$$(YSW@Gv5gY_G&8tiM@hE`>oD`8*4jz#fh~V%DNJLrz%RUq<@Kf>XhT^`$Lje-1l^UY^hs4iVh?Ng&K89*r#%9CXCPSh)me8_@S|g^>Oqt36g3!=xth(t)fRASmiREReG}W>gB-L#Yyuf<e_0X=?EE|YXF{E2|@#%J<{l4(4mkx)Bs4|KYVVXV-1YDS-2<s~sw$x%^mB^v5`v+fy2D*f{zuE*9l{Vopnkv&rF3X9b;H|c*zV~0Hui(cORlF=LEGWx080uXB*e!+%@d~y~JPU83Vt`1IYf`SI)HRQ%0U*JrXZQN{j`03F=ka(v(nXR%t)ptkQXEX}{&%;^y(!7V8eLgfv^5J(3&GZ5c4iSdS1mA@nou@o#cvNODmv6oP1^0TJ(^n-7^6|Z!1puC_iXzyWGbdky+iG`R}0;mpdzDo8RU&8THY$6G^%A4ENZO^6e~cUQI=C2-(Izvs@gXjZ13{5WlUC7rV}kiz4gtx=#+lDKxwK5C{{(#svL~}kW783rdexiW%<0YSmhcwt|c*07;5dy>Z7@E6@%bXF}kzbEvu>~#CmntSskeh31aQDHol7s$gYKIw_PxcqiQ^xhtEd5yq^gkRcafgQlkYi=HTv-_B*PIfi|1=0D=XgVxysAqoKXO!}u2x%H|%MyM%vl)nSsrW;;?Iz;-Zbux2pcQ`|e<zxJ69j5{UAC_RcUv!poP>C_NLIjCMcKDOv?8KlsgBrUtNkrYXi#}j2bYDbl7!~s(%lnFn2&r&~IrFdI6=?&MlcS=EN{aSN=A_*h-T|w82+3dPXIf!bdRhYd(snYuZDyz6yrD5~#e$cg@9KTh*z0^)FbTEL_QG2CDhuKto`T?$G^=u|2ra3^vYSb}GZ6cb0+R`e$k=<Ntjrd?p95lDtJiut+AkZRU95fLMrBXDJ0Qq{t013YLP+AmW4v2uUQHe|>yqk-vL9x|76?y2gQ4X4hF-&1FQM)XAm4Rd&ssr;_B5%+k8D`<?a&fE9RykVvbN`aQ>KP5iu^bdOEGlZq(FZ&B$9D2LHz#L<zg<)6qKgo^JLP@spOo1Sp+6{b)AgH?mwclV`e;w)>-YIjKT@tKd6cF^=A-fBdvG?5?`J=S5<2HanZ$;DNoLE*^(GHCC!35&-1p1(t~vWrihF}k*^=4xl25|;@@I=Zaqu0CT$FN2qLfUi{HHUv$8Hc(B+o?{uc@p=n7OSH00000vp@hG92`jm;$SourD+_=(Fb!2As$^%4i+MwSPtR|chg9vLJ<$#+Ne|@fOT3I%ued_TN*Y~XoIwLh&;Ct27Rc}c#Ucg<>UEVZ0URX-?l^b>Z)HsN+e#`sqh&Q+Wd>$<k~j9yZi%JSc?mmk~u>xUVbaq5l#7uGb8C9^IR;>p>zoCEM51O95-p`ClyTgLM9`vk$;yj$qo0reJHjX9eMuPh98>D%8%5zWPyj6e*~bjt|H0cj6HNIFPMR=g)(L!aC-YwrM8_wwumQ-uWlDIeYV%E+`)+cNbFPAE@;h6iWo1f*cdoB7!n;=uluk$BnfqG_L*>-)<6SDmj+r~zhbr~RN3)Z20V!<@=Ogp2=w~xyxzR0Vrz7+c(fH*b$kO{WlJu3`qI)tv2DF3vMEq_#$4E#azQ27LYnaGKRHCCPC^Sj6|j@i@FEnqVKAiESxum*IXPDe6)L1Wb}?Qe4h}Uw2Cu)mBWL%29Wa@AC^2;#JBP__IJw)Px(=>_+x|}FVlgA7%H=YY4bAyh>Wjtjv=lyim0W2h(Y<v+5>;+hF-t1E7^}h!yU}tEw`f7ZSg<1$vojY#69lq~aajw!DyrIEfCHA@YMn+plq53lTVR(5&xZiHbGJ-l__sMz%zp~%g;24`6#=m7$HFF@Sp>xET9Xz2Eu6%N^-YWzi={fbzJJi<`Cf<;gEePoHPsYr8}x;nCNlJPK-a|32^-&UO7kJW4(-rrhc?-ywwRxGPeb(S5t?jh>GW)p@cuq53@Z9vV;9~=J~ey-yK=ARC{9=~15h<=+ae^C`7{+_V?%1;pHiY+rnramudJ$f{ukhO1?3PGbn)QJ$=5tz+A+xc&=Rbf`a1XbcfKA$7qzV3Yht3b!a{rbTMbEklyN$A;7^^uQ@=wy$fD(X9~ugY7Q;+fs?eG$?q|LAB*+pjSdXbR1&=si&svhHUUg`NNm*dGcSYIWNq0g}bw%eF=SHEk9N|E}Q=h3ra);ekK>(cjv1}AxwzlG!?rz>TGkS^dJIxjMgA<j)U3~2QEaC_AA5647&d`&sXpO6SsH9X;SxI?jXuE?{-ZjFEV<biqW>Fy<)_O22U4CusFAaKPY&UP7wx;&;i)Tl35JG}<-A!vNrg-7hv7X&&{cW-NW#rk+5Z<myj>buy0R#RPx;y9^KxcTisA1cFlKg59Tc@!=6EJp}U@c5T52(omzEF@YuICd84x9h2dO{cPp`~b)vXAwg_nGP9$yp(|D;Bh?uEscsur`2NxVOiO&?gg|LGRKYuwCUV=}@yhrPld6$KE-SDff1W%Id&K4`*FwmrmC{=#Az{BEc@EqL>rpNJu=U8ehfr+X2KMXLmwhzl$YOAKiWYzFL&E?Ry&^PZhomeSVWld!MAD{4lRr36RE(i=Z)odWcs;s2PFg!2^rTn-O1l9<X%0BN`r;X1DZ1x2snuGtcfU8vJ1#1=r#<c)L&cKPQ08Qcn3DG+NwDb<)lt-c<F2aHFL?L9efw52ha44&Tr<z&Acm*1KOwU-1GY!L@+~Pw<2igL5~U<^bw*(fX90=3yg9W+K|5HbA~U`w>7WXIQ>9i1^HI`(V`yC?OoFuPPkY;2*)2BgO*~3Kf*weS*$>z&VlzSwz*g<1)jNZOZxWja<O6=&UYL8P;J_c(M^175zjCTteKyqzmLI#_1EVK2U>+6YImaq(%>52i0_`>gs~00~sGf#&SXJ2$~JnZ*M>2yvhB^0#C18!XidWfzsRZhgwCYeH4-7VN~)XP^JNFuK_e+VInjUn74b(39d87NI+ReThG>D);ggTj!#AtJbiU-S_2(O-}lxcBxizo45p;Be1)I7gf+me7}o-a5zsu-I+85u(6WA6!3c(_*%byxMzCAKhB<KiEN0kt`)VMbF&5uCx>T|SbCc;}g=n>&nbUzYGBK3P{_))FpE^v&{`|AXd?~%H)DDmi;HrhfxF2)*Py1x%lT&711eyR6rmt|AZ%k~q)*^=>9n+1_Ur?N9pSxAL09&jUES=ei{vc>j;~^A5*Vw(rL<A|}a8sd6P!t^Lk;7)ztm9}x@EY|0@_x_AZ$#O!^JqGAP#C^)IUk3!e)5(PM>*{kAEn5V8M2fYjg2QX5s=F19ha(mZnUwCdtzQ*x|r-TO+^yiQwt&sl(-n7=0?p-6$$3?Nc!+VGF=`8B&gh*r`Gg3Z$ws(s*nARd#||*#5~PTC@}Ah_i-o*3jVyPJl;}Zp2G#HBCa%=s9m`*Tl)_$z@t`YZ5Oe+#6hOvf*_A=&{v?94MZnBuyU7QAA*XYOmCp$e|I)TX#*xN(8y{lI?DM&WpZa{@NnFRXCNcGr1qX$UOkL^CpT!Gs3)tZlcLKn{^1(~%yyHY^#tLFZpnUD@nn(DDUFLuj?T@nk+_R)Y_9nji|(9;Ju;%)ONrJp;V)%TDT}-t5QUST9s`**YAN7AH`U(>+Eeh1HYVm=>x~m29vV!~rK*wU+>KJJdg8J1Ch;;)sT`I+yQML%yP;4Rd;%mnao|=K3oc=$)Gsq!IYC%@Z`L-@t;arKs2`(S;dipW#XRy{y<_rR{PY!x){{F3gjzCP4MnRvij-tb^ZD;9*{M|%;n_*ZP`*hZSJAluit7#7S_OSK;={RL43{5nGK2a`>7D(PbYI;s5y@wh>t~9D)DKQDtzgegxBIk6^E|1^LwP@h!}*W=p`b`nEY9cB@m5mV1eL~6!850}5L~7~p`RJixc4<*nNQ}Y4@>$ML*ZIZZ_!Ct^1_z4jC#nsD08>qqx`<d`V#eCDq^Z>qw#UM?F+<2;q<*(<d%Xv^P9uF0Aqfr(<aCU`T*#F8=PUV4ZMQ+KngiNQ)6VPX;J*YbzHe4R9%F{fL#VGAZe(S*9c;TH}C2y5h+X_F?~`c1<Q|#)$+^am1MRqTg*hk(?~uWCm&US{(ze)17Tj>cOj$0+hAE$EM!AtCT$2{EH3lo7G;8Bo;Cuo@Sj3pj_|jbg@kP27sA$$E>EnJ&Q9Ef6r6XyhhZ=wbcM~*7oJ=%1z$bg&^(kh>vA#EH*qed+no4XGsv_BWA|wZdsv#n{Ef=Kp>&~INuRkrzr-6fx^)Jbw2W6_;w*t~zl4MUrCCc|$|0xv&~k%=DWD@29*GJvAvG%mtY2JsJ6bGBRephH9Q9droWt*F)YZr-Iq3Hj*7NnbyquzVfI#H{QV0SCMS<uU2%s8DbeD(IRo!^f6_}G7SsZ7K{lT**ss<2LH9Nazb_NjCnDx_!m)wREYxqUO^Zn3gmjRJ-1ePcA?XAQ&+XdQFbCo*%c&<s|t%=>y>s%>_*$THK6^?6S%@@>Tu)Z8hQLbeMFdOp~&?p9ZMdMRYBaS6Z`0fgRY3k1I7YY~JmMh`ye`U8zSL9X-agp4OND_D}SAg}6iq<9CTA`!tI}Py%gX^(VY!^CQjhqY-c7&m6813N&#2{d;OjB<vT~EifmU6@#Ob9j<Cv&w3JyMS@i3P@#vN|6I@DX?uFtmXhP@riRjLqq>Bxt|^v|!VD#H@8dRE0+eVhpB^)2;~uMj%)L(;-lMcU}7VL5O|sF@6Ph^fN_D&?qKdZhdn-?Y>6YM)!$0Uk(Pi6>FG$oyfS9NoMyWX1|$)4Zi5hj%n4O9D%-+fZH&p26IuPcH5BW<|>G;&6OiWD$Kg-;$D&xWE4nc!y=eg*es}=ZKxhen-t<k@#Sv{D(C)CQfa#;v2h|EJ};>t?}yRC<?GY!>QjNu3hg7MFKDB!7OvS|bF>Wwp4}b$iRadCK`jhP;0icM&tICp>m0u(77gEz@avm^_EvZeNLZoIpD9!n6C&);J=u4>CpF$anK?Nz(eec<J#XuUSj2o6i}Y#7B4i|sNL~)2qoK&$4M~>s)8S#bH9*<I9mLUMj>ff;6~=7iu5T-$LQ9L_BH(bybwCJh&5PV}Cir&L`t-gyP+=z^Y1PJqWPA5WlVrNU)%*-BvD93c3c-MC<pI&8aH#$<;%)GZU#%jo!Z)*7PjI>iK^sOX<)R^7HXYuimTm^4X!fSL01bw3f;3}A=3958<V-t?GI;OO>U7X}C@SS-enODDjoQB|S}L?qRV95)`(1%aH?P{k#7;hpIP?72UrESX9?)+wD~fPb`2aH<3RytEWQ$%r7-K8kRH+{FIlg#^h#cl8dfU>N{t~vFW_p|*VwY!jwB?yC55z-CI$jtPH=TE{clDQAf|zU$JT$O5fO_ls_XK3;9!KxiT2^UgM$?bIY|Q_tFfu=~X0R<CYDA?RxbYDH?Y+8_F0;mo0}hcRK*}R~5I0x7&Sz-xDlVCTCZrs-!-`JcI-nEnMQ-=&IyFc^s-<>w{pbr)B)+7uP1tBe)onj84AeDL=Y2~or4*6Jqr(|#MUao-n!2OV30B=Hqs@{aYkMhsE3)G~MVS`Q=YG~1m3l=+tl9y!FP*DWB)|C`Vd!GdW12;dX6dPPSqa*q90qPD?5Uj+sV@l<6dRIDUf4+tV8Kxd7f7TgJ4YrOui@3S-~1^*dKqD^rH~hEBkXxdUiy<(re>*nA-$yNF+4|dh)7m0soT$7^hI68W?fmP4UAfDN#d@Q@iCFR_8HQfzO8zWYiuhXc+P~lI5yKy6GSG?lSc>MMQZ$3RooeLIXE$$J76J^wyCPZ3*6aONrq&%k&KM&n)6%!B($S1ii|)K>dhzz3{XBl*nN7qinh3ik=6qVd4*2{*F7>_8Gm+}#cbp>&$rS!%Cm&I42lp{zK6yXsg7xKeh@2}J!pBAs38=3RPkqYNko58VR+f3Q$_Xjuc+lP^Dt67Od4`TcO02v(k<?{5p@!9x|kBPmD<vzHD8H(dXZ1bH?(k2mjd^krJyHx<a*JReAsFz={|kHlJ5ZqotI8p8o%ij_VV*DbWL$5?d7_AI<{E}icg_3$!CPul$7ms8%nscxn&|QXHuKo$@>iy7Td0FBO6L|B?6FEpeYG4svrh}C-kXCMe_N+0}Fg=7iD`gzEe4Lyuyjs<RHXeFO(1Imww+wWzn4ui~)^d96iIKg-=se4-A{mul$CZu2}CtZ~2Goohs%#foq{ilh%y80NfjWf?JR(g9BGC<7+bwX;w)d;IkZ=9P)8^OlLjBCD(lRo1*?=HxjWzW{X;ifTR|30H|0HKNj^B0pj=^Ql`0MjQU)~C%}fN@-f(bs)OmKD>IbnBQhMiNG(vHY-sA`fY5J}@LtczlTYf2GcZ<d+L}JI{M)+@>yi|8rQGbW!KkaWh8cbD*y|{bxxyipC}D?MG^N5MnvOtT$!&AZ51rj?1|p|HS@(*>2rNS|CDoyrk{E?Cc!tJ_t6_c5d4mW%cUd3BX0pmPA0ZpaxX}7HK0Lx6)0_$nnpt@rd@xyb%h<;fuic%t=JBXa>uj;i932)A-W3(n!+nQ$Q++(ib=sj3{%ZO$3}iAYx~n)`O#e=E4h|ycjcxkGd5eL$vw&#;Q%5)#<$B<PEm2{z#LKG9-T=-dga3i^n9(FGbM$^eh9;oJzMt`5%Fo3@&Dz5;jh2HKFb5d7>G8~ec!}%sDesLTSfW0R!MkLABDE?yRgg;GUg)Pe;x=Gvddid4Xvx;OXI*b1&c<Hub#*38InUKj_KI?Nxf{72Rx`~_jRV`>Q0u(Mp%~|6Hx+c#eYrw?qG}DqKB*bSj6U<0dWT^so^8%P#SV_T>!BTyHsOU{<eg%>gcwf^cwA{-daa;<M{Mlhn>*<h;e^B`Jd!qu64v8TlEnr$W<?&Mp<+xJ^r($lbPOr#Z(NEdKg8d6+^gP9sVJfptE^5FhyaU;2`i2PIF<eJf3V2owV#q{EnRolkjl3!h;<uGX1N-Xu=`S1KO$t#NX8J(!>08i`;F9vRn7V2HKny1iOK>GK$0GL4wK9>#P?U}qc2;srKk67wf`G03&A-i{`?(BiZ!l-w7@}ZA!ZwzcvA3VQ*_IHAmhuengh)Wj%dow8eM0pOwb@{lf+9^@M>p?p(R)ZMnb}Gz(aNl=m?M;3LZ57?;GG@uY!ai-M(a}$jk9~8ROZ7gJaDG;qWUti*&DmGaaxTyE0dWdoe)7P$7l4>rvTAurx8->wbs@UpTat(I65Ee~1Lo4`WC`o9qjA49~0XrZ4wCNmm#2j8R^Md0|$<4~vx`bz~4E1NxpQ&Ry=decJTgX4^LOS!W7n#ZWum7+tUmS$dl-v<-x+^^ga8JFNzTEE>QeIK}-z&6O8A_}j9bK=tsqBALq#+o=S9*H0WY64ALj>N-%QkRi{1R98-BsO%O{A=ysTJSTbZLj0%bH5b2SS&%Gkpm&0+lM8t0`pno~TF~ps@k;vM^z{wwSDgxB1!Zw_1TmauSDNJS7i4KD<Pk+hi}r-vc`}0^4slKBQga>(YF(Pd^X=rfT&m0Jv5y-=h=@)u61AT?K^`a&=#Fu>6^?|2dee=V-p^8W|0tblHM~wuUABI%USoDB7=sK;JSnIAuc0!ssD@Usnua>zXXH^2R`-GdfNTP--=!pGS&W~V;fygeYcjj8t&(V*fr>i$7JD8yU(JTmJQ<FYW`jNr%6x}c%?6HL&-5yKmY{A^4c0dXvM~aLRgIkzRuc(_K5p636?M@U+Kvz0yWYqFc$E8-PyLqRJaKXi(WJ9Oid9s}!jOVKf`;}U8K<X1%al^WaLpRc1_^pnCcLRdHU8(PN}&`AvjET8!vy{xzO1l{H{O7ZY>pNjJCUr3qa<#aa99SJX<HGbklm9r>d|cD7xEmyL^mR2aO(?<5pfuXR9B%3Hw+O<T~mWN?xNbharFS0r*V%cFo-R`BB_i`sVE|n6hm+`NdcTJZ8}44I^J#>642=bd(o?sQ&xzgVZm>om1uZV9SDSlKQiLpRT==3ab?kGs6Q)842vHtpLjaoZmJ4>nY^&Pt|8`9O9ZkY9#P?O{vfEF>%P8L1Gdrg{N{G6eIk!ilD-BO9pg(<fAJp?8X~e~jPW?Yshqm1KK5KO^r-7ZUofWJMLLGUKn+@@554LG7iFad#RU0?@#V@*9OQr|_DwNvrRFb6chOADc7FEMIucK-ue^4ho{5=HPAKKN(A@s#CDF2tYNnLxERlsAOmI~vL9;hB=J1iGt((hm|12KLi}KAO>?4k^^*kYM;#hN2^uE6aO#mc^LCTn|%em!5_hgpeB2g2Dt&<>TBNs-SK~xAu-OoFFW<@trut=FG8MLUA<8S<=F>(~h^2-n_{BMJX^RSx$;AavZr~=G~kY<y<##3u<>)Tu#TuIsyLETM;@>mF(VED_l(cin4wC0)bv{D=WeENr}HD;@~@YRl^{X^jf4ZsJeq(0qEdtcW_2F%}l__&<5&v&nfmqpyn@rPK%2qW&80+?OaU4#ZCYT<Zv8H-^E&Ie4^ou989M|wAlbTFneuotmEFIdZ`z%V*PgJcif_-0}N6B&R6dFmV}0fr>2og3tA(z_jiJRVZ*f=(QIqG7&cZfcMZcwRvpEPWIPbOd^|!U90@ITJS78<24qz6zuWH@-L2%injrwFbrBJ{iXqq!e&_048l*@Cqp}27XYjAsJKB1|uJ&_VD22i*NRngt2_+@~!T;+z<l}{Q=Av^Zl|I1u#t><16yn;g?Byt2R{qO<G?}EHTRMex|`FiTZoF+$jGJ1(9%t1$SpL#-(vI{h+Hd;ugFfa~7y^<iE)w+zzqX1XOt|rATXHcUp2>-tK{!3(H(^9_{%x^!cX*RSe>m9AK!76@Zw3Kfp+WI5eQF?)dHy3-os|>nW2*Bt>|Ca^U|5-hH%{JYT2|`tLR+o#@+GVoZLf`BWKTH9K(j+HE5R9EFLDem~h7UKzL1L2ZZr8~yN|zH4k$GumvW?43_<py`p9KT^>ak<r8zW8GInPpVO*=hJNTH7!q&phZlsQ=~xqQtVj9HUxD=fLFO6HHHeR@M;>w$wObngd;rrXJa}~{Cf6_Z8-WO&4@=72m!Dq()95#tAcY{Ad`fU4FDHYKbA)he97}F+yPXgrr*~eQm*~r?a}{D3B?oz_(-s;ZSU&oYOT<o<(feq4p;GfE0sNnE-RxDo@lDBtjNPsEf)W`$wKyaw3V)7FI88nhPV|KYmle3Cecj67nTK+C+r;Pu?jrjn|_i*uA=i@+Nb7RcuMTzcpX9Lh${`{K83a2&z2>xsxX(Nmq+WwCL#rGD?IS)hq~O-7~#6u$egu^pG^QZwFba%ya9sPo*IIv?|}tk^$x+JLB$I-LFk&Q+!6Xaz8LxVftJy5L2M_psKeXnWRARD8+U`%e9Wn8xDg!8&yWaREZ}YGV*d+zx%=B~<qk*@9;*2k4r<8vp3=_t^(L#m?Qv@m=MIkVskf1dEdh0z_hQdCT^g><pQf6$vDo4RktJ?S(+Mi%BMLP3Zj#aX^PyLmh&&jFrrrUTbon@#SbL09PEwXxB;GXWZ`ifZZn|9;?+6*-Uy6OCTc|{BivNsFTw%lF=zLV&ZxTA3NqNBymcVh?bqKK_h^YW1!6JZonhOvz&vb-j(=w>wi|F<|q?a>v!0T3dj~=YZy@->YAD8(VRI=Ugi#gbGfNi&q;ZfJ3Ysugc>Hi>tV0;gAQiv%E+#+Qyq+L?1<Iqi<SinNYR9PVCNf;oDT6?*ktWEA()2!^IgP`oU?)1m`Wz@}akWt5sTN?_HqM@|z^n0AH?rVVyphwYP@d$E2LkGS!A*<l~3IxhH<9c_{Dd~%ofdlwQ;1qQ&*S!L`xWOz1#%W#jRe9b0y(k)qW3~H#5iE2^EmP)iCgqU~Pg5+@R`rpDFFVp!0>AeVyV<?cx!a#2z3iaQmY_>%_7+{DBq#0srk3D-@nEO);TN|s^ELaP<3$Kk($%-b)Ieh=rAEFkLogjN93}bw2Stv9GnF152?<VNqF3NZUc|}JxUkcg%S*7pcAj|^!RBRzxSq2$cy`S_WcT3Iu&O`J(DyRkp)DH%3nS-%NqzifhS}N-$ikWr6y&_tlerYy0d_uIuCJ8V9D0-OwL&gibZ)Sj0z)W|wEDFEvX4MLFR|)WII-lML0siTFKKv<ViFOhkFg8p6iNb8G_A-kh4PbNSz-BB^0bc!4^sL7uvH$<-Jl6;x419x4q0mErZPQ-T8d6*+_H>s?m>4vV5?~qkYMn|ap|6DQ*)6%+(zJ|Kvu)FnZ4?8`ckzvtIDar%=*RF?IK&P&@kNH|89S&i<&}*fHNJt>)8r6<8jh4I|$-b4vmqg;&t=|)F~W(c;oi7ts%eXo5F_u3FIWjNv?#)B?RMr(Ffe|jXb(<+1AH0(G|F<IrzddT0_6+JqP5F?tD-!BxziaxjqWcDj~~f5xJpqxij9>l13ihXXbh&K`Ae#qX+K3J#PZRcpp3Bc6G*-xS?Q&n1-byBQnIplS?ApKjXk@+XCWugtHc~wPr8>bD86hiGcO3pxHc|;katZGx)C;ydjT}s$IuAmiWFOwb#gyBze-KSht}eUI#lL2^&sKoKQ)rVLeHAYC~nK`%^MN1cSB#>8$}EH^4y72J=dLLW>R^#yA5Nd>GuJh$70JF$~ZyN<ib=d%?b1m0Gn+tzefAtHBmbytzKfmk&M2<Wjvaa!8CcJ-u^)rfyp7_TRmPrp6OU69r_iOzQSuu;X>dtyPmo^Y!@}o{oVRAEKq*k`gjK{O#(r8&^(n8X|8yZG3L1!KzUC=BPuc*QO9KkuC_gzmkMrGGH{nXc6KIexEW<v9S5nMa-q$t@=ozj8{gYu4ub_k_BhgLU_T1W-XNnH6ptLKSxQLz^jJ(57l^Sg|70+q{5l=O+RH&1Bk~@_!n0$E_o^&zj!c0{}!SxVi@)^&1&e93nJn!KznY$W{&V3<QG|8#j}^}V2QTCI=@)0U>mCQ4JrM1+7F}1zSgUhJrgJt;VQ7(8xQEcgBtFH^kjS%Z|`N{$oZ1}A;5p)qxYi@Kc0l4_eYgpOWBaEp&AQFlW%DpB<+>CtJ*o<nuxYMX;Lc{1U6HXaS^gojsy&oh~+G@+bcO=he`RGK7f&{wMSHfAHUCWns$kyi5r9ZX(OxIcnNlcZ6r`|o2QV}11>Ue$QQQzY9<Y^>w~`C5QkzOU(Cjdd+Bmq+8(u5V9W24)I7FV?t=UoTAh9#ZgtlImY)pAfT4zzj06IwGdV8~1rSNL+~#DKHP<w%ZUDe~aN?Q<I_@z;wKk{O%KYfNriDJDFXLa2049GFX3S&Dhg%+f!jL$;vLjOw0~hP|;?;p%{cW3Pm<6`T4&3AT?zD^;c=q)#(J(;<lMMlnr-Tsm`fTYZLmR!tfWcT&QnF62fgvY!=CrVlN9Pu|N%+RhdwLJk^!26Fqfx)4hNTSZEyo>QJ@Et;UV%f*AD0%8_NwIS!L(^6v1n;I`~)bIQ2|M++aL|1K)Ww4X~4;fQHA(yp?t&o<?TkH7NSaO|5eyEaTditG>P1o1^cYDQKqnBPT2tzI6g{P>t9n7iz>-!Y@{2&jUNB-M(?h+_8JB53t=P2U1VN*fSXXx@r|KGI9%A2XU*!M8ydoSjmjj8vJL*oMFIFH(k1M3)RZCVEcFOM5F<@H7JB0_8hiuqF>f1ID-gA0M6S4zY<hyIsVUn{$=b(77E<sj5DT|)*5)s=6T?}A<ttZI9D5K=)ezmNrcg7;F3*kR5MJ)tH>tsOlg)u@kY`maVXJCS&-5MN;syn#W>lq11-9k1+foST$f?l3tjnF(@dy&b1u-``cIt#sjs6)r*{hM=?&s37wgT+JZEpK19&F)qTGxY*Biy)b(kYqk|Eyu+o>tnMH!U&-V9QhC_nnC612_MxF}(lk5}+7$M~qc8iIs@?^I|Hc0fI}~s&JQQ;nyvdB6=W%A>!#9mKQ-JKPFQg1WF5oy=)c_=;Y?@#@}T#S_>?~jbHUhep02Q2Z1+|sPhr%iaR1v&TjI=cGpQ8J{(54j+=nsbj$L3f}&x$=8%eYWt(<2$k_!$KMI~%zslDbjmQ}p)t$aQIr3e23F+dZ!H@7U-{5JlWL;eBF!d!UQirg|fq*X|&AtSWZX(cm3DQOtX4R^C4b+*3T9?Y&Z;l$lF<Lc<ug`vEjMG_YP+<9pvweJ(^2$aCW=w6g{Mz4Fr8vuW07%AGU=NPsBM0-oUkp=??*0tJL<!O>8irH$YY!)I%j>AEd6lq4s(k|Jsg<hN@gzjbr<yqyV9Pb&Z|)-@oNOfbVUB-r;1YD~a0!Z-;}unt{te+x3E`C-qX*+p_A)xG8T8yM>%ls@81StKx#~>6j_|vj4)x(Ev3VEPE?Lr;r%JuxP)OuCGr`ykFLin5k9MW3PkwB#=;kO+fT`uI0uktlUr+sn-z$K^$lu*2KrUQYK|&mM?!$l@r{zpzFM|LMaX6hNLv{U#)C#BPqDWYOE$f`~tlco!LbRV>A(*N&UR7FDGVsFj>%NUFu5Lwb(bE-^Mmaz^z@DSVT`Ds%$O2&b+%d1g$111W*p6L;o&N~L5ime2rVH5TX(!fZDQ1Aupnu-l$QV*iK{lzIM4xO;;rXT<CS7w_0R?L4D=PWkd&OFXlYZo8wE^&uHcRdEh(JXmD7;17^Xza+!a$rfFLnN7(Bva5b>a$CT2*$0y=Oni&4*^ouf!2YO10=4{Y1{2!LPl2z<%rcR!lhTG+$;S=M5y)4T-VXI|)wc)(R~p3`{_8-f;TJp?^fI^}DCKU%B7Y?YQyxKIr4W0-a&E$izO293VLu)U*mvqxa!fPk4Q+W9OMHI;OoF2T5f@#nZS(&O9Os*`y|+#^|CIv)XyE;6q|5&U-P-{l)oA4o&=92XVrKnegcv?L0|OsqT(YLI(U2C207WJM8g4Y@iq)Tq}G!KDq2?<G~hJ{0iYC@@umVKx4A@IIzw%efP)>T*Bb9r?T%ooiJ2T0%x#@%^{ZWZ+Kk#8ZM&~yzDh!5#{nYS<N92MSKhKS}H};a7id37tVtw$f(#UtR0mV{w+2!AT$s-O>%<jg@e4DA6FGa5oEfyL=tnBoVftIEvo83)3@pl(-NNYG&WSc4c8n8KLG)1t?*Oe9F6IbVkmwBGe`1feE0aMw94FH%7k9;nOc!Z7gtjRm%A$bL3C|YG&@Ehxc9#3Ax4B~X65d0$Ypn=Qwf9I+Nx6L4Umd3GeapGb_WOg4W}O=I|=2dF2O|6`*v%b=yh}zK$jg3AvAM`7kUT(epPbQDa~^^1HQnn88*Oqa~P&xd>tSQ$?*0U5=ajc$D0M3R+wMbHGUHEacGCz{&vO*W+^vVKR;N`T>c#*{2aZvD{MO37P$0?V3PEA*wjSZ&p>oxtL9`h7>)id46;Ic>x;n<8q}Be5VD0$-0l^<!l7755IcJUAmCrRql?QKM4Ad_%%yv)AbWa%aMhkQbH@4!3&bcuGFd>(140-eYrH3g-n+!v8+6Y>o8<s`$@JlGuDU4EokZdiB&6~#`D)cluO99aj&1fNmx$^l2s%BxFDE2kP<bmdTozuKuJg^0^K2?seY^3Z75!TepT~Hez$OTe7>!+x2w@fF;lAzT_g02=y0(22l7MHK0_7$a=t7Z{d50xV5^HJw2+V*Tg}`kU;S7R2h)H-w?`a@kL7@5{A|UH7&B%b9Jin7UdvlYh4lRbB2nI`<uSTXi^NvLRU#ZEai2o&zhMg9*XYlXuTw2!w84kB%rFGpd0~>pA;+`dTWhdY{1DL^%XgrhjEKo~Bd%At2-@c0VwCwrv@~$0`WnUjAtm17&S3a94aG9*~2kYiuhntg26P|B<8oZN(v|(VU+lZy&;7-Cjk<rj|Z{AXzCT21PJkVr@VKAS+-=Og2VkXLe_)5tevM@`%HlA`4c;Bp$KwO?mfx72OaV)cA3b2&>C(O}52kqU&%7rHuVr8KKl}Xgm>G10dD%hzY8sr3AE?kYB{0hlFIJ*B*m7Sn@KOU%jKfqv%9yOOM^w^;S(6z`<SvA@u%^3uN28UPc&KmVrP4v#SdkFs%oV<UwW#{eDfof?XGng-gw}d5W9}Lv%lzb$$n~vr-f{R@VfPn)(qQW4nKM7GP#W|jizIzHLfmfjvt?(PJ=D{6WMTj$lXYv5_D-Fa=8{H|Qj&9$rDS|I8e|?LTRjXl)LsP34k2|x9N<;6X?`LbU#K`5L30dvJLIfogPWhDyuh*lvby8UkZ))b)P!)WQ)#Zx^$6<>Pt<*QtT+^H)ayij_n5%Q;XbVh>860hCuwq}$tuNrsNN6-5Ymv-rGCsO;yOlpZ0{$hBiQm|wdR~5O?~C=kR+Mv~#v)QDgkN?Sg5$&|*4~ir79-$J8gd%`W$^Y7Pdk^j`f8dY`-mbQ+BKJ$3D^VhIj*9xxY2%Rv+56XRsh)J@N!w)mLjYgPKtwIRR$%C`pRdVmMg}|o#kz%>C{R~Zsbo0iMmjH{kDDiA(eh>=b{^a0ixMf`0Oe@3KZqB{4WmN-jy}`!Q&P%Ot=s4eoe6O5}G>lld=(6mw-(comk-rY^pPZE1}$+BP6a2@2EVyWz@bj6Npwk)mX$4$|9?%Ar2GPZq<OzeCIeLI~S=uvxxvx@Pkpj-=Kubbjz52p)m3mg1vFgritSuNdZPykp6mJbyBy<1UI29LEISkYU$r^Gm_;3CTziIy`zb8<7)L|%eI7|Mw=7>D;0DqpRqIHJ_bV#g#2MGjhxFJQXET8K4^oD?QK`8r^S)5*cPn?wFP{mJZ*7##88x3j3qJ-lvd3+t>gBru{jdLBI%~~2GTri;ZV&PF^ND}Zv7MYE=PteqOtAHJH{uin__sedjeJ%c|J~)skA&xLFU~E({~TGQEOd>!qApcE59>$i^4^=@8<!@>KZpS(e*ZPko1WTYGiaBIJ9UOGtA%xX!u+qzH1FRIk&4_j$xmx2-yr@tI-FN0G7+VGTQ6f;HC90A)bL7HN*rDHMS#%DJts-bG#DVrno*c$e6{1c2h~Gf=7fl9Ra*i^hl&CvnEzVp)8ck0&4MUPO;V`b0e|>*G<V6b(p+Vg>pp1aWy_NIOH-N@Ywa%3Zi%9+gvp&n5qWSFK%vwW8(vJ?<8Bftbew4I|TtzTQ^H~kQe7ubRN$2og>1KQw@_1j6{R;Ns+4-s2Ud`Fbw>HSXY(?E4y~UD+K+WQ5Pt48-}`rlZm5hDTYdheR|)=$<h0`zODBc`Y*jfhxZ>)J_^a-k|sL@jP++5{Yu7j-+FN|ctp6*K2}`(byY##?l3$-rmbpXN63t(Mj^$)R-Vqcq8#Hs>O7AI?K}+_;p$p(9Ozm@Pel+p@Z!30kVgNG$fMHlj!1bzthvk^9Cx(|F?RTQ5H9$rRQ{epGM)Isy9=%>`-%y0P1WYIF^uJ=M|qg`RdvYq-V*NGiGS)|Fd)~Ysfy*;$2DzkI*TL5gSk*B#_~vTHr<Ehr)HgE1cEWH?{J1bnleyyYJqEUtU#y*h}`o%@yVD)&bFDL@GO-hWom9dn$ZW`+v5I_K-M=2QxJOHuH(VFk?P-;L+E8on_SX5MursOV0OCr;XV~wOOZ4>)riuH5nlp2M}acx)Mkig{#{SS?+u)=#*&p}xD6t(O;Bn5q|cxKyxXOps*0PK@5zxtO!l8ojVc+&=TaTtC_6QKvQr5b2V4=6o5gN6ah19*KL?`@0L%q@b8mzb1sAUO2xz^y&BGMTVD$O8De!NWiSu%uYJNRb#pgtuKqj!G9tvWSBB502gj}JN85+F#rN|<buW$lfoJPq;m&~laZxDjvyO72DPHPe3U}uz-*MPAjMR_8syAK!;Ox^IpE(3CjE+sQgXm+&#Dh>;9+E9qiue{;XPI)%AfFZ#)%v}`{xaU(TKY#0DJjZQ(_{ek9nTDAyzCJoXucHJOf2Bf$Xoxkq58;<1Y<Xd3sTcUq7Y=mdf(V<0^M_6Hqnv-4U|;2?9LlMPyDTLn2KA~FeY~rJa_Ir{)DW9|sMhFMLM28>Yp8&&M`&eUM{I;<t5id+<4ISrrdo|yLz_M-lqC25k~us>82AivQHNHcui;qRx(-7#FLeh;z0}(*T+2MAaEHt4!=s}$oxOtx$JL_aWhVhUS`$N}6*=yJBtdkvrpa8+<VR~t@7hs~7@Tb~K8RaZ47ky*If&?-3)lmW-cvaaRpijhU66Ii1+am9n{lRLda)$Qxdglq3_Wr<yn+)|4sD2q5td>q&5feU0oS5#;F_S=^Ro3!;(YImm{X#u3XSlgzi~mTP@ahkp^{ozR4bd2m8LCwlK}lr?e50$9B3WS5k6aL@Ga&iE6Y-laYWp_V4w5IidJSzfckwEYLxE)3W&Ig;~V0WTO!6&nVk)=r>YVf@rHn6`Nn~8u_ltiWJZbCrVHK+FfZqvl-hQOyCyjtP7m(EfzSf$NkI7VRK@abdH_CPk6uNz;{AL3($HqHQ<V`=9Hif3yb5{jIWseuzgLewk}4#5LtG=gZx+-0x1bB{urS8Ozn-VS#K)P~!HL(B?}@1r3_eI2oh4^$+t3ZAOOos$%m6*7gF#}N<MG|VzzU2ZoRV>Fh!rh+d5bX(NjaZp;Uk|{hEyR}{7eUNnJz=2qvP^D^juYw7zEm9%?<a@=cqZ%mN>AVJQFVsTdP#oJ~_VbFfar2Vm&pLB&-}r2spNm$SCmFzkN^a`D&fPX12Pw*N;VBs3Ni#`-H3j7(+M-^M!ZS#q;%fgOY<DDL93uM~ATdUqC^KVf3M@3B=FX*|IguftYEy(KA%f_1!17fQKs?Ea3zT39%?t#n}~WxN>fTc*YAr7YrXu@-Z2VSbqz|l4hn;Z&cx6gb{=Xbb*?kJ5B16=JojSTYo09pydy<D9RyBC!^HOVPyz^*Uh*$;bH=zf@XAc@6=!0*c#CUwlo{;Wl9?QdP+w<Q_A7$U%b}pfFWH!ZNIo?79nnHAJWfEJbA((-)66nqm19pk9wI&)D-joTB2WofxD$^9^#1;)S5&GJMc#$S8D!6LKJJ01$%~pM@N(?>WvE}e(Czm!t~JH&)JP4gY}|A5f38XmGrs>M}alNQC`ha!S4o5cxU#BR&|EgstIfUOkY*BFL`yjx-!L#4|5AF%M12h!77Y&z3aeDU13>U;3#gbl|dl0m`t^{;dfz2>0ot6i4VHA4-w(qB%{>%b%m7Q^^Qt+&*^UTOe1erDpS93|6}T3;hVj!dR94EAg&$T!_#?!Rt52L!|ajt<iwYw5)NeV5@z@jf&eGOesx;l6`o01pry5-k#x1rv{j1Kt_1cJ7-o(js4!iS))^_Wl-LD6Jlrt6xUKDKcUqZ01sFBzoE?B;BM?S=L-HWniO1I0IJKUa(E*h~8j+U!bT2z>nGog6(D8K(akilDVAG^99mIsPb=#A|J-MrQz=Q4oZp8u5J9a!j4uW(1K(lw|n)It_%$y*f=F(4E3&T3)#fk<Mjf62v-~Yzsjo${8|1ySuPtgIA*YgF`m7%RFIE(({=~bKdz!S{sh#N&sndc7pJnGAor?*r_@*!))_$fk>n6oS3grb}5!hFWhT}#8kW+S$4VuhQAj+n93k(o;{fA@8Q<#&Zjp?#1I6NuPDVYb1;It7(IKjAq(L720aIc92TzG*K`){uK8M2?|ZMO`Bgd9HmAQ3e!_A*X3F6pm?_E^*{A1(%NzY^;?d8hD0<x^LhBt%z3cML?gDXr(7488qzy8%O5?(d3On&JE1}kR|rYP<6>wiLc0A-RY^nk7%II{LF-n4~j!qtGQ1q(}d!{B{pi?2HQWkYqobZ7YyJ49HpGC0%=K8tj_2_6t@80n1r^Fn>eFWVn<(FI=>CjS3M%Ih3T*k#z|(S`R(L@(7_XBd2aTF({2#1Dej*}g#LTMt;0GwTV20yEz<;hQAzXw(l4crDcKvqi2EosCo4ZR!4Oi;Q91~^!r|j$C8l7bg)&n4Zz0VuIFIMv<J?xC6F||@4+y;z>@n1e0ikc!=(30Qf!86G40?+|anC~f?8JWp+(VhG+HD}vKfp7;EC8?|$3(6$M5L8m5_IRC--7g)o~adk<6UVff82hdItYQXXo*Ip%VZH-(Jq{hZex!0_Z(wv>JqAqA?sK_`pM<&J|N)956sJ3U?GQcb-gMk=~Col$=V$+EABF%yZ8Oe%7&<Rsmzib`eX!JC{uL%EKC|JEP}op)04rVC5ZwCc09~_qlF>w%DHjV2Oc=GzlMEOv*${e4Pj&kR}Pq<%R@I#1>+*JJ%)yLyQ?MmCJg)u9iXOu!cCj#A7*W~`K~~7eT1M86Ju52W4}mOqfe~VIEJijmaS#c3o1`;V021<vqjWHqCyxf?4k@hzkE~wtp-QbYKU1wx{|8T36-|hA)D9fMbzcl-P(L++CwI}hAhYO`bx^rm2bb$zS`bKT@i<@_do13R18hb#xrX=wN*BOr|-2swVQuVf?-4|Se~{&$~^69ypZn*#HfoDR<$we)pV7sRU@4%ZKU*!i;Jy?zf(;mpRg4Y{+O@p>H&eo1BFg4RlYJl;hKKPK;=F9|0VEdpabquq#<WK&5C;-oJ-H!XgG%8P194ipC%cbDqFxGLk!Nj$Sxo<E}An``4=zfuZ{uDGV3nOBJ_Cp1~2&4U(4&LjvxMDbLnGR;_?n3P~TG&Q+H<?vVezyE=%U`s+P->`E4b?elmxMe1WN^q4!l25<8jJWT^#UX&J_1t74;MP<YNEAg!L)>~d`hYpqATh*Ly*mSax*CoVswWIB)LV5w+o;&(7(8g%U=1mScvD<R3F^Y~5YAsP_TNM*DbppPrtE0v+&VEc~&0(~VZkjb&RxFnYnzNk*yDYAwOTu`hU8@*%9^EfdmxB*aKPXO^Pcw@ePw+FaiS^a5Sb+j*lCD}oI8H+1mPkcoN5J3w5+l7zl1!K*#K?lR#4mBK}l`QvpiVuhZ%J>i1D=O<DtF&NH;_;b>v<OOBL}0QzS!vX#^lNb2Xi8l`fHZNWOANMfkpf5|2%Sv(_s?o=7#&0mlg7*E#&)X5XMJ>3ATFgavGz$?{l|<1b}FsRo$%=*)*g^_ICayTUFcMPbnY}#dM5U*%c(f`XqKucf=l1jI#7@piAq_z+_>*tHcb)!V4X!80&Hc+pt+X;ZVijEwcO^2v=f>wvK5_W5z<ijFRH=x26SXQ>uRB{`M2IPRu?5M#biNULd=v1A|qWs1Ge+G7Md+z88Dh_?pdNo08()8r^~rqv>PK?b(K6(W!|fa)q+(*pcX|`Kr0^J_Y}+9Bod__j}-nEV)ZN3e{iGt7;|JRYb%Zai%h4|<d;xH)lUnSw{YwnXki?tUx7+7nw^n7aYC-|uf(I=?{_9=X286`Roc0-?J2<-)qS<lji+ZJ_ol1-8|r)ro3XuD7FYyO2SbA~X&g`Fmn-VlaGrhvy5g<<*0jWhT|m$@optG?R8~!K@$^<`Z`<mk*iPVa=~1*H+C5vgRr&Wry|q>z2EqbT<Wg=7stiem6O%mq%PUMbSZ>8{&cx_|O?R3915Kyizu)A{*)<>}Mj}y)=wCHVFW_;D+}B)c-Y>8LLqbY`Z^bxgEa#fk`><_Y*d~!U`?rnTWGRNIcWjzd*U_ZY=HCe%ts$K5BWXfSpA+fWD*>^TSsDKIQ2d{3c%BuiV%Tq(Xk4bVl|OkTFkvBO${Vq!h;O8NA1owup!}llk;~U7dlapo%E$S(h^fbD*0fk(uFfvPBuhBmJXRxYyjy`Rd?+2_u+&@wY)B=+NfkxI;Bouee1X`c`e*?F2*9xB<_yM?c0Ih@DCJQ=vRpXg6)(P+3Y$5S;6e)BwT<~AR3`(KN#YBWi{#dFllDn*K{0*`=>y6PCf5=s|0rsm4s7q%F@oF4b7_K02i}7W(p=9Ob9*>|fRvcu0~9eN{=bXCBMX7AJaV5Q0M`33C5--tUPav5pqSiK%`#0{+T-gBdnZ#!k&0Hh<~qn!w^Vk&s;gqIAk(b!2H2vb&STkKKh?^^Q34~|{-CXrXYd3P_()$$D%0#dcu*a{9aIZinN1UF+JW?k%7+xL7q)-te$Gluj30gU*_*xN<|<hEhXP=97MMpE0jr-H#8L5cYS9rSG1j{f1yn7$t_W$UN;pP&nM}SB$Q>@>2ub@S+N+|Ts1Ci5-T8pBA*GASMNv%LGXEpNUW&;TJbz1JJ|$9Viwu^j^%R0}=3ac-EW{FP8ep6gT4yIh!kn(}D9t;N8XgvdJ|$COIr^;z(z>{e!Iy4cfV2#P_iCZ{$~^hVfxiN}gvNldiUvTfSIztP2WVndtAOi-?Rau=B#cwJx0~0Y#DC|;C96w~{)h6_mSt=yAn^J*8x*}dLy(OqPZu=6DTA?Yes~kl(iNIcUK70O8}vR)CNNzMbTLR@#84^Qpo(HYNu3azEbHv`PnhIM*qMcgrBy(%<%o2f$gVbwyn-(m_^@K0^KfZQ7#gm6N*DdGeVuZH-QpJYF`7$hGP(<dXza*jAPnwdJ)RPp4t_^)fHE39t4b~-QNp(%v{sja7`Ms0{4gv_xnJ*nqw<)B?gP{v|0_k4-e%jZP_0d1IoJeY#Or+<t$YG<WIpXG{6QMfzmIPG@oFDg_GSo;o}qu#D4enN{=~XrfWoH}S4NiK!h_V_^hjK3{Mi_u3{QF={l#;9(TJykpBj(YATStD1SXQuANMRU@W;-1Ssq26`&)O0y(>Zb-2OB+BV^a}NaO+fM??2co3W4^or#=0a*s~PvAFFoEnAA%=S}HK*Mcyx>>5O8NLl<QMq<6Y>ks_*j$<=@dUKAxKr3qs00PafJh4Px^_g<$*4g4~1WWq{|IZp&cTvgIIRF=Pxlb-7rd*I1;<|~yv0b}$IPWl;BN-KA&vS<)57ok9>`BeXYGNQsa3I^?8oc~nd2P{2)61@sD<HujWSrBBLT7ct8;2jzy0JAfS#?l+xG$?DsX&1M^f!Z&-OKFTz{m%j)pa9vm`}!xugB}2nb8i&y(2h)UxvHI3k0AC{Js-fS!^u>2^}xY^j#LG3x&<N=DtQ(Xk%G@5!hxOvkOlwfY|Zm2f34lg)Rr-^22er*0CMKAA#Owl{j(c667hdFAvQj1wWdNjJS~BJ2xkG;LvV=9=wEL0s-1j73&WZ1LxaelyQ1=B^ybAj?zUh1mgPDIN$dRJ<A9^^h7^}2J)0@wVS18o%3;qD9IX?HCz1Z4PG~+pXYDQ8g62r`nuw0rc;MOz++JVORR=YJ>4QMTtxRraugXN-E>B@_#Z$`+}ne;ksG;Bo&%g-el+h;D)mnMCv;w}<S<Ff^?eKHuz74>f>@vuvIcV_L;~8RH8QzW@T#~jdTv7mZW&i<QUQMptT-bSrg$Z$)S|8h#iMo@W~>eS_mZXeb(CWtO6p)<#z)}nR@H?)jxfO3cmzbsvZJ=nX(#z)(eG1y`u3{1HA-+^(Fl&e4#P|UmjH$tPf%XX_!dtGX2tW($Q*>H1%OANg4`$-u^D@{5H3I=Rf#E0&J92>&2zlV*%scdfY^w(wRpTC8pd8lk@LERVqH0}2W;ZFO{N2;Bp8hnkiAOkzTJTAjlIH6@(CxB&kkVlMR;%sE7-Je``@&v5ueVykIT&sh5I=@3|4NyxFQ1W%K|Q9Udw13pT=0jrfG0LU>5XWK1}(_Z8AuA4ps`2w?BEcEhI@u7`OW}cp)h$xl-dWqG~cAEeK<nNpG=8YxB&}@iaCTMy-~=icH1sJ~VWgv7n&fOqu{>e0>T9r0RFuw?s<YqGYB5!LIU0t~wDP5U-k^QVK3{1jRW+-qKD@uouk*WYiGmBccX#R|fM^r6v_I@XY<qvuN6M^a52sMldqr#l&v!1X;(N3U!J}Sj@Yd#6+pM^?8OT{BL3Gv{KOeo>DjUh-ByTsO8NUH2-(&xd9!uy}j)V{+6fo9@faZHG_VN%21p?olw~5VPFN$o&vdi)Eb;_cGH=Xy{Us<={dAH0rr9K{x&e+ZPh!hQlKrH9Hy`Rbxkj549T`<<T7HE^D<SL*(=l#yFd>-SJ3d5kK&rg^5dsyuw(_$Vyv-w=X4Y-LBnT@34slOmwgK93f4RO#=q7GJT%3G)4;Q|aUhyiBwFWlE{@;6iC9nrW<2m)D%9$xj&1;s;s!X0cTPd^4y2QP+s2U&k$8QuCibv7<v^#mB&$@B)TxNXK);gG5}@wRL}7b_KpxcliLTEzHjl_493dnhjV{Y42c%$k#>Mxc1)!%PlxMme+~$$`jW;HM&S&ghXE693erB6^X-N5l?%|a%pwos>py^fATq!TzvH~m`N5EnLV%2jpLzyLcI`@({J7Yo2M#SzBG>8r%$lo<yT}#UOjA%E(c34;KF#9i<Ck~4=n3a*5u-ReZR%-o2{>hu2ES=G+*O1JKgy2`D5@!+|)o`z|QW&x=-OXl5s5<?|m>rnjoZw_eQ^Qhg7~MqhJnwY5(d9PGA5^L5E4xhz^H72QCY90~s{f(wiZv0~ZCUai|4YVEojRB$B2As@I&#r)J5x%{z5A4g>{m;N?NP!spA*t*f5%ZI^T{m-oNt@KR=o6U#A--rrH?TS)@u?_RlriB{HtL0UYbgB?DhgyMTatUfeiu&?F$2w)EXXixRLSYo?S5;X{OAXL;E=SMZ09=6&OXM144yLa$fT?QXJpA)`YVmh#y&GSaclHK*qVFw2~vc$m|}CUsEG+frfX1`D~C_&*1(hT-%>KV$v~`(Ikd6>NPR?ATiOhGUXcH02RLj`OuL0Ca5N+diY`h9^UPxvl$E`@ahk-O!Jt}lWX-BjYCl7I2s1H>St7ZM<fAw8!Ye&#<H)wlM<f4*vy`Xf^<6GcKjmeqs!dmsn2JZ-sg{wEr~o#ooc91oSBoPnJttR?<iV=Vz5y?CFsQIsyQJc8G(XAYGVvPAgsmJMfR=|pkVU41J#|W>yc5IQs}_>+AHLuwJ6#cd<1pW42Sr%%FrO1&t)enFw^U}QO9e_sX<A?{`3gvuUNC0bw>~ZLj8R|DEi~wjC;A;ap$JvXhix`6gW7Pj;~k11qnnn?#dlkC51+v$EvUnaGcNFLs|tN-bj}Q;s6(N?DI#Zo@YqF$uWf2P(yVWaI)R9G~t4^;g0T3G*_LQ8E0VrZvtYYJP80R7^L)Xd$hXRLS_jA@IlB-5EGc{&|q)@8Hf)_3!s*pM8A!=^Jg(#Jf3<BF^eY}T#Tt~5W-s!7p*U5R$z;jQms0umx?u>8hi)4P?4~p197>O!$T#{pa_}m1DOax=;Pc(SbC<&xF3q<%^(y^ZwfF^-$y+bNed5aW+&y<GZ@&XT#g-W7RyAKq$(QHm@wvMy{?yEnnQV#SC^>AsLOVl1p+&7UNw#)%lo~5Ibv*z6?~`-fzXrQ;399|si<d4G9Nk<$er)Qk64P0?8>JSxzv3lR8nJ*zUK7v>4C7T>hw}l^=F2;6ryF3QQL5}CdN#XZ1)v8XE)3|Fhwym0VA)YxyhkHC<>jl01M{{gt=v~^<|@NXkLYqDHG<1D2iX5WMnvRKYVZ|aKc`q-9MKZ4H_-SsHS&LVL_DKd3~_a+cw6x+@xCBYa&nPJPyac1${xW;uYbE@e=bzd+<fdpV)RV#$-a^WSP@MEb$aholnMxKTk(jPwCr{InfGsmu8~`n&16h!W2%3Sial1&G`zA22<yJJL?-o&uGdzAf7Vjhu5R&b0*?60ahIUI>`h7X9_B&B_id8_?#&ecTfhiODoBs@ypH^8Nrq`fZfx&Ny^%F?ni|h)+yM_{gk!*nXC+W4PQ4Fm!bUi(onyX@-Og}laz9CRs3R<U>gGcE!UT}7+q+%2HpmZ!!^GdlUmTiC_i7~nO8-^RY~^~vS#W7n=Vomm_=V&XnM1nYp#~FWDacj|0x1hEx;`CvTyjhP~vrhvbpeS5ajGpVaItT93;_Nbi+=qjqJIU5!M*Yu769l&a>5xgmzTyB0W11w9YWinFvE<p8#uny3Hb8ODu1^_BZiv@4$(?H5d9MOf+HkpE^4-m2s(VoWc49sI6bcicndO_y*ONZ(3oKU%$&#m$$$ETqz-cjW}8pYEY-jJ()jT|C!~8e-6?Qb~C2O_vMMMWs_35Q^0Q3P-lUvQKorFG~G<96)7^8&dgT^ZW;ziqTyn81-PYPcK?_h0L7JOp%mnXx%6-GN{qt$8@piV_D6mC8Ck<$5!P-~%Ml~bTv6w9Q*sMoqEleKR+f^gl}?;YZy_9DQQxfi&n8sVPsA-82VFZmlkX)NT<rNBIIa5-ljg#BAxFwdy`D=2-0F-(WhPY3)y#8LRMIN?7*l2!40^&@O26h>{a}r8brMu~_HZ9bbSn*kh!{EwFg6vS7%`d;1xZPZ4c7m-o!+{nn!=%x#)%5nhxbqK+Yznu@GHg}z(v<*k!qO9WcmAhqHC6PaprCCR9hfeOdRuxlE;-pw{k@k(tPW|Cs_?Q;kh8i*K$d&0jP5Q<-g)4@q${sCY|mFS3yTgL@Tx-6hN5mqzhNY8Sf~}3{Xp()PF3O{WRMfv&?@8%qvIi4DKEDpfnoVj(y(SnC1(uc>TG!{P4hxPQCg?^hRw%gr)hSm+NUvMMFEm?gtQu)>>ncBQ9F5nV97ytLWruh9Z|B>bI7*s>m_w$tt*VZlhU?z)X3XhGOaNM%eBL-fOuqOL??@n&~?7+P|6hS9<f$d@%0gqZ8&hyGtDpqllVdr;G|2v7ncAd!!|~UkOE>ny@pS4cBffHZ9?uv!hqLg?y&DdP<mu0r!(>Q5*MZEHsyj-HevIJ~lS;ry0@s1C`a(dI@X}Pl&Ac@+06`z(!5=!!#W0q;K_oL*sfRE)HGAuZp;BiRFo*=l-hYjU0>dP?<`=r@-aFJ0mP=@CdsL>cUhq>iUy+dq%c^wx<v>sW@kDoUio%SZHg}U3NGKG~z+RXy%>fv%zm`4+07QWZX`Z$|mOjiJ5d5CkuP5EB^FP<?h%#q$)b#5}d&3Ay)~)XG)9@#fQj4!qXQAyxeX)0U-S)`87%IGYs3C5o~oYxDR*tQ?6}NJ@HW&2*t**>4_=B=*mh&=aYf9zOC$DqX4k4=!F>a2mfMi6Xb;JNWVPZgltyCXA7)dlxt&nx*IJyHz&ncm#{2}m|9TYgmne|54>R^2RXPUnX*F(HW94IB|L>W8olcS8-ivn_}52tB`Bts#zg4NzACLxf(5v7w<rBfDF7rsf*VjMvt0D8#X#dXRWARQvm9G-;L@>wqTp^DAxce~b22}2HdLPCukH`F4j~{8(nD*5+jFD(fjs8RY<eyfyv8kakCfFbP}eeion9!nZPc^B!?|Qe3#epr0aq#@CZkYclK!||DVTsm)>UR`pG~@s(|m!M$*iD2z^B)J)tCuBa1oY$(7Z7`n^^_0jqjnebyZ7#P}0)n99nzhq!mGsl3?h#Dnd@~39KTEg>){}UC~pMJW)HgDR(QOqXlH4rwxd--ov!9gOF!UZ`ypFv8;I>7YcAX&+>OpNqUkTF4j$|*=*HB!3Ohemw%7A)KRHlmzIZAHV!R^TERchETX3tkQ}2%<^)QK>47GAaRZDh21pNMRioM<R5FN9RvBN?5BFPj9U{yMSu=4@#i_aBWN9owrr1_%s<r70Ey}PA0gp3E8LjD#f)j+H;yQXp$Bia?Hy|D-S?XwGt8D39QIONexE9=IKaFf-Y|XgE0&B3ZQETzGWCXjsEfhS;$?PbZ63<mVQQ;41{_?9xkpy5lTcj5dJ{e3-?uZuqtI0EjHvgG;Bv<W{n?jD95Qv)j-Xa^#o0sQJ9^j{(!prPi6Hx_^;-a8Z0=5%ai6vEs;pXeugccH;I*{W6#n}kGffR9nf91dwFQsi=VyDjbISD-5k762LD!!^SmhG%vO%xopZA1!(&m?<M@1X*o^Qb%wb}QG^MI5W>%G&z`T9c<(Iu@Lt7glH^$=`^qH1!DtD-MhTBTJ;aQmH>z7BPXs3!XEZkgmZMI(bh)Y>h-F8;LyMegRnU*%xip^We7XQ&-k|3@pFBz+JB-COz?wBHFZS<8=6Gd%>VPlx_g&8Y`dmgjV}{jV_n<Xs7Hc4j`_qtO+o{V1<X2D5e`5oVbNQ)`k{nOT%@@fbYOlw7}YWEa(IPX_9p2*uxwC9}b{PQ|Rn8;xiV25S;`X0fvp@vseEpAaj#o0Q80>3eamb+f9yfxj0hWTOB+><d6&k^wgr#{xfg9FT})CkR^#f#bY{b8=0q=ht6xO|I%t*d;u}JuDcf&!pAxyG{9?Cho?`DxHaxG4UL52|ECLPyNi~&z_Mj@5N5=GN~bA+&JM}I?Z3}dYWp^LDj!8jNyWz5RLX{Y7Z+5x$-C!hM}J<Sj`log$5KcgF0=8NJ!7c=1r;0=TApLZ_%5G%d2FJ<M9ph6@x2<5pI?OBV(0{uA=s#@LfTkP2S*!Oz%168mdBr_cdRoNC?hZ~s{j=+8WJflX<O$thCYD~x5*l=<JhwQIk&dEr>cI+#S3<xw)b#-&(~KEr)2j(A~7;FOWEJ)akA6VJNrg71sa*jJo&8&AuY62JZ0@cH@j7BABYCfLI)v&mLVIQ_(UeBClezqbb-_!;p1wqv}C$+I|a-6s$3V1XX_HBXytGQKlVi|p%<?g?q_G9tr$-!q7OG#*Jp6mTlG<;!8?UX2>(*Z<(8&-SkEK~d7@nTwD{Nvd~E5pcp`}I4av>e!)!)=8q)14hIc6#^P~&0ArIuGfuXe_8LB2rDEZfLbl_yI;P>NXHgyY)oR&^3!)nKhtutLi%%wu|Xi3?oD|(HY`}v7FkSS|=Y;|s=JUDHubqbas1q1}Ok9I6hrO47+A0d#A@8FB*e>LVr<O$c!Aw(lX1rKpz@JjqfN21X+i`TT*5}pvb1$<h+g}E6=s^f+eT=ZWo0_>m3PwB*e5O-7PBt-V57)I<;pI$@VE?<(1Dx^gNKOf6uchOQD%b$%OM<qM1Zj4DEO3E^N@vVfx3jjwY{B}Y$8Y^2zjz3K;N$36vbog?v4oSD7CtpcztJz^%Aw1gWYs{%RM7hCO;wB~z8mzNimM?7ptD5G1fxH1G4Qu+gc{<C&G2QnW#b=YDdB%XShT#OHD6Aj7xSg<gPv7Q3(E{PJRdORkl8HG?H+-DTg?K`DB;Se-wMDE5C{?`%Cwr`_;!)BD)(+?bmO(C?*I;s=QWqvj`x+XF^0@{9w0PnMq~voy!=m6>lm+a8yRiEF_T6(N<am2qokwT#;(*6CK!YI;8||?bG3W8j0X^Rzpi5^0^%UEWNWJ6k?_1aFcjH_-yU0gN{RnO+!6+o(uz1(~3FozTTdZ>hEpkxo4RhZuKsOx(+}l5gO4rj$eX08)Lk!<dMxeEv19`8@RJs6&>8nh(?>k=fDdUB^6KQbvjy^rpwKZzPmXDUS0ugGD%*l30rBYSMjuU%q^XpgI8$}BmV4O<2B|Y|&DR{~haa@tm0U)+6$}bb(J77f25`1M36W{`{#fD{So`GJqD(ZfDzR#GME(AmYDXw;AM0c<oT2gq=IrBnrykSwN!NtcTx9d_))R0xVmW|3!ABjqkO*FWsm?j4w1S-`Z>^$6?cMEa$gUNCrX;0#x?7q)&%``WGJiFgBmfz>zb8)is0#iU(y$io|#Emf+TsmGhU;gThJuiS=s5(05d$zOZbh-i`DOBS3@8XmyerrP`epP^I(<D$2?1u6tUJh!=lO~0B7(5wsDVK31vt%@1U@WH?OyLPe`A4dlf0y@gJjEf1j~hTI{xYF^-Vk>J!}UA_XrazP;E)R@S{cOe8y$KSB4E($^_K;pS*ybsI{?m=G!AjiZ_UIcXVsXK)5BI_T>tF(=jXa>ksD2m1Qon%mx7rVr8abVC9$HpZN3b;S<rE+TmNwxKbk=dj`Ee_bsI^+s2lzc4@mJF<FEd>YF%s_83kMgYT#z@7CluE4iuFd=TO%xfc(&jb3k^9<y*ZmKh5zLq!(d4?0cIak_suQMMJ?9U0C3KSl$22?w1zwUp3b8*C!vl+~wI6(bQFR?AV#Q5&DsVm_J*C46!aS7>Gk%1I;OnhsMylYW<e3KN@?QR6(6wBQFq5b%WCjRFEiS1N4gm*=Ib;S50%dG)-J=)D>IPU`)Z+XQo$Ujes(}Pg{kJ#R@AKzq7>b6RwDqU!?%5b}@LX!Va{HZI^!)#~o1{_*}vAoKf`;@C}qx=;yF)Phb=3D2I}P)CP2_=i+EKt9~cj6Knk1_(u)<?|l@D7z|(5Xx0}q7eXSC&~5*GU^4Gt5+ELo->;SdVE(ylh`KlDKZcr{3<FrLG*dFAGRuOd4v2H~4oh%9_M;lMb^-s@Q?ZlAibB6#u5{2E6`{y5LSR^M_^mrs|ArEn9E0qbvw~&Zji0n2qtTe4wX2TvW-qS5QED2`Z?kXpvanXiM7fctvE6=8>EuqB5*+iyI$KN*_WAzvEQyi?<&bnsl*40=+TR_(>(qujD$4jp*arpRx)!^i3P)nB($vp<T6(OR6-%vo3s7}=S%VN_a4Ub|FVT85<c&PymbC->cS5e~slg6BcqH-jXjS`%><WVXNfrdNT!>y#apO$YINv%n?4YfqZ+iZr#mGVoMuG3)7iPPf#rL==vBLR=E4b+{hmZx{Q(srzZezBoDlBZkxsL4>T)mG&Dn*76HIoz6N~@;**w4A5be|*2i_SQM&z3T)j@4skPZ^5^hhDUhC)FPb9oXO2T6klBoJgKCgZSgXL<Br@JQa$l%_vTL77q#FN+{4p`wy<;hli;yEd0+r!3PvWU(#=R8)|&iK0C05d<a%`onlpeTm%{+@=EG5jZxDo3+*!_JME1Ge$iT#bh5@eLl|hqt=*3TAPOKoVk*|V(7exj(-Tw7Zx1*SVIf|9O8e2Mr8~x>FBm;8*4!i+gV-#2N@+&HO?`@&%8-HtHtcp|NF`*6+?jBH$*P;++LAEih~ZS|1Al17F_C2Qs&+y;RfFdMgRt^3S=q1usR-_%Dtmx{vX+lWTH{u!`Abx;d4FLo=OK212sM@4MaO_Wz<C3$i&}M1x#Xl&+2&f#2$YvasqT;2NQyLoa3@QzKn+FXrzms*<h>N?7@BPsu(~}`WJD<Dju1@g1n-3w-(Y@h=mLEhw8z=Skt~a0K!rE!;!UCTTXvO^x6A^LpCbyF@YyHG+?j#gcH|hs4P_Axg2-|EN5QwraC;6%><I_{KxxdmPX_68#<K~tF>5ov60E_i0qD7SD)*8iUkXy3C-)UzxP8G0W~&HFj;xp>#T~1ws#Mt4=io}=JPn5u6k2D2Fvxu7MKCLNtBo}2ff8eRJ}2|{^JcdK8C^QWFJXN~8_-w>*78sFQc68v&Z*5~&%A^gNv|_fzNh4!BSS^{Y(qc<mfo0+L4b5baEw820X*m*1g}_097^<xSd{t!btqvm_t+SN@%;d)Gs1c0<FiW*Dlw*}_L(SFds%@LvyC+;TO>~Dj9IodVr`o@svoH;k%m5F?6N2NtTKcI@`7j>av%LL=x@{Phif+m@TV0hCn{<+6NZ#t9!sYCCE*l(6a)gC?{~<*)IO(0-asUr;($)dv9AX)`<cW?hA%n>V~FQV;il!bI#S+ai6JP@X`~CLuhQ3N(damTmxpXHM2S{3lPnA3F3Qs{XZ0uAEWscC+x)pFKhAy1LAsI--5Q&sQIopCYeh9)$*A=?WPIa5w3YbE*yFpoHMj&FrwSmagqPzMoWxQh1chL91oqu%lr(7K$L^>jAGE}39I4m{PZz_~CUQ0{Ggt_GqpA|6=cIq0(*4Htty0r1BeyYkHkRK$;2N2e(1(s3MgZZLyZ}yD3srG6vBk2}+A&xan8+`zv~ONqyyZvI`5*2_1&Nwd+%*oWC2?<Mcox;FN)4DD6f>2~e<lLH2CvQ!S|>r@a$wkxnfPOEZXZaKOnN<|r;t1c0+UBqqFpeGf_4@`5<bc4>iu~61UE-zV9nveo&&oY_9j^NI!^U#2PLD^j$WHwHYD9hIKxbd5y&*a-__|D+rW6PMg<UJ0C>!VN=xg(<}_Deo{X$h`ep-?kASR7*J})!G1HQ`!png9UhCA5&{-3}(Hga&D&o0(&lNXhS9ki`9pRVe-lzTbKk<dkG9MB>y1Lmi2EL?R2>916#sR9}Tq1dv@s+F=U4zyB0VrWs4A703F|_2)m-l+iJ)?=DhhJ=>zH>0VbByqu-lg+dE?V@*T64kODG_=QO9|#dM@{Z9&(}zJD59gugC#zV#sYi^^~cx^Gs9-;(w9J0qZn8fta1)w$}f33J;~x=WyJ7rk!Xuy-lw@#Jm@B(s3?N<0e)$h)NIoAC_)32C#?sjjNN3>_~6b+BZDcu%Zz-Y4<&dfKecS03LnQ7(xTK-&qq#u5*MUmuOuEM{i@n0c!*F-!P-|tQ>rwVTkN0;MbG)Dp~FM$C$h)F!6%L!Czv6tLpI`r%-m~)geUFP#r30Ks<)6Vnhy(Pl4Z@FJ1+r-<`<c9Hy7d7f-~zLHrbgMa{#gYWFq5YdEj5;*71U)WkQ>|G>7q#!Ff;Fgv3o+p|kp%3YgjpDWNGCu`qjl%;q-W$k)B}rGRF#{O4ssN-#E$F^;g7iZ+UkZ{3AK`!J1aBHRE;MeqFOJ3Y`lY9!DGVF>kRUhD56-Iw?lRtr@=C^+%q|8_G8dJzl><V_D5Cug@O(4_?v+`3pItlBw={?E_SQ<Ap>c+cyk1;TiwcF)Ik-Fe%opv7rO&kwU|J5X@911GC<Q0?GEXMGvXF8)Chb=<|t9YZb(>(hlhb$LY!6p?XCOEw%!+I!eIcI!w(Xo@gMr*alV09Cx`?Ja@BU6oHsR$Fwa+!R-Iq%pV+nIlQ6vadlDbvv1*UjfPz%UEX_GN#CBiY-wDlP!18iW9Qb`p`vHg5Jxg5-v4`jsvVepXNL5bHsL}q$Up%(UIEOt1hxipJJye3)y&^oo7fnnKhOn4<U6BnP>$>+o<IxH8hm)O&=f5QF@w$cD`YNk9Q;;D@fJ1N1O$wVWYxjjtls=k#a96+!<#_6&A!6ALJNY0l~yJR%xuJ9IK)pbI6>g9F0K^!hnYr(W(O<Ss_44`oa=nK~5G85!ZP9%}nSC^e5#7-R)M;Z-BDA@DjXr1R!qvc-{y;(@;3LhVvBB|Hc+<ka4V>$=#mz<O0wJ%QA&@XV)PhbAJM9r0fDCr|2~MBl)$CO^tQfkQ2)f%B+AGJ8;5~+7e}BV(dtXC{pR7`9>9GI!6#XuLmYkNr0HwD(%R-!XT5^grmk&KPZki7WOL6@*F<$4lG6veHvFn6hD1@wDi@`QU1&6dNOb&;fWG6vBkw<B<!Y9n^rLMcnJy7vR$<|1qBK;HGP0_K83VYO(NMOC2*B{V9Cr%Yzp=jYUQ@%)Kc=cYh-q)V==4ic6%UiF=V;^zZ9tPjTmC_`;u0^?o%t?eSNzz95ShTM5g1Qa2092iomvJbTAMM`GR#-B@bTTfF%1h{l*WmHt_ptwCL*82lJ}v2ip{++JkHGu!clwF&&6^x4&t34ZM*CjJCpQm72c?Wj@8PAKi!ZiopCy$$zg4E)&E_aE7&hiJAHLpci5+W0C*DHyM@yJSwofw9vru=#iS%9_5*lX&X^%pMY;MDkZ_UPzVT|qW5UYl7dSzShcDY$|H7_scmxEWa)`&tM>pXpOGDXXV-*CnC#;n5Kcx}=#8cF%bO1KJYgnM%Y}F>D#qk!1JW1QCP6ww9O;%<wTLX=Y%Fl!D!RB_=$^t#iO2yZb-3~auoZ=_eZL(nGz%ec-0Md`orE5M$f`Od<iKivGqcN`>coeNFo@t440%oCNeF<8f%n2Z1Vt@UGI+u+ziH6<oWv~RcQ(X{j}5ri2*bEuOSmr}D^Ioo6Ub<w;7f;Kpy(~B{vQK0@3V8c2FiynSqb3qYtPH;GArz!N3nY@ZidFY8zA+=tT34pEn9j~@X5=AU&AohPdRW;4>O&`7Yr=?nS7H@1K1x^NG6G$B9#B~O<=M%SP*zgEWmrcXaY$<Vs3z(%DDPgC){B8_BIQvx-3qNg_nQ2vDx}k#&|4Isqk@vJ)}naN65()Jp_%?e+5|nO*nM5MFh~smP@q%9vh3}30o>Pto)e<jT#GO9t6^`9CI+(m<ry!J8A(4?ARCXoVRTHOIj3A>I(Ub?DcC&AYlta*U24Ac0*;?P2$@T5(yBLnGA-%k^eBz6#T(l8|Yg_!p|DK0G+`VqMFL3_q~U+4tR*ABNiZ`&^1F?+G_-Or$C+c=c57{fN;vV{^1uS9hn2|zmMU|)S=l>LVK|F-^@nq-dsa(^^4ft;%NxqufhC;mTG66PWQJus0;{=6w7#Mo@j|s-abjZv*Pwz{>Nd`IG<1kUgL?I*`DM6Zdo8|@4oGvb`(E=ktQ_xAEUOot(*jw8ysxMxu*#jSSj{}R(;B(Qs_fO-3^^8woasWAykl-$_%aG^oUyn5eBeE;NH}~a8ibbaC9|nF&O^wnt3kg@?3sQbO!fNW_hB#d??)>Y$QklPRxPzgV$NS^{ZW<S>kdUd&Is`65M!B!U<|X9o?{J&qn=y5bQ%){~Sb3>P9-lThZD%iiHU}L{N94B;7z{A~gw8QviG7l+#t9sgq06l@_H*XuPN95>oGE&i%MG6oJB^@m(v}q!+}on$&XOa3#t5_w7|rP+fvuNw7+&M85c<FKMx_z|TM)NGwqdLGra-))+juB7Z<^PJR6u{yg5GYex#p(d0q^$RBUbh!)o_58059?602Bnv5O4ce8ez-Xbv!`(csLjY^a>7gHt>rPm?(HDP|YwpnR85d5I(2rIG9aaTlO5-gwOxgLd<_~)h#`VGHZ$P1z-*<zwS5~Cgxh4jshLTP{`W|l1f`+f(i2<=4Oo5=p^V)U~0pp2!?4D?qK%34lT0Tw;3AZ=Dc|C}~U<N|<m6FiCZcU;^0w+8?WJ}T!pTbBB=I8|y8Lu^@n<F1O3jzxY@OF8~MT=F;Ex2;=UG%;V-Ml=Skq0UJKJN!TjXKy0}92uJtf<Rp70bes33|ACADKmK4#vfTIQUCORf-~x<%}~E1u8H3QKchvtI^~mxtU%1=h!QKOvCCACzY=zyFT!BbO~Nb{jswMn!P*!=pz3<F!<>68t@h0G>dhirUJznq(8t+@2Co%B=-^H)=#&3YI@oZkA45mIP<EKcU}Jd)H$$Q+>bz6hZ5e4#rU%s^${=6}U{qpo6V!~8*k|&g8PN?Z^HA8rz-1l!$B7>=PiD+V^LAWuvs8%r9Z<aZm+Y9;qTDRAN+<%?D46i@FD`?yu$!pN)DhU6$y|kIM3=mHI+E0a4WQP+*NjB9m7owILyX>UZPZT><IUr90c)$@SS>Ub*$hz1%aUXyS_BILqiRC>$Q-<AfYlN;a`S!8$ZA@|h<K=nPef3%q<9m(?llTK-j@jm@8yV6%KI?%e&8S4+W)er!?_TpUyHD6MYO7DWKYG-)57JM9&setJ=P|~9fCsW22B{Uxe0$XfoeV@R+l$EZ!!lX%iK@6*o<azr^AV@>aNi?uGqa1SrPae0Sa+`n1Qd==c;DRnM)mUWz5x?pY59Hm}*`(rQmgj-xLaiPN;kjcD4<`2wRIHE)1xYygkIlw5bCw8ci(4ZB+FvWSXc~#5nldIAfI#Cg0rl>QIec`LzSPs+6Z4gcg<h5H%B1CP-?<<aT+3mL5F?k{}=~wTllm1zEJQpZhsO%)|!!SJL=p{rVf1)dRBM*4d&waiq?{vTTHQr2%|Nw+OnJhbR780PABmLxhk^Y8CR@+x#y&aJ)>>>a2>0v8*VH2K^GmFyV;W?5JEJrI6MsK@7PW2}8J0Pgo;ssN)&{s<?>qP(sfzTvoE}Gh&T^<M3Bk^q?K58o)`FTOxDBzh=R{x|@!IDm<qyxWL-#yzd$LY!RV!0{CsGXmw~<WjXLT)r1mU->o;P!j+~rL%s8@`K1%Li@@;}2JSr``Q0Bk`vz|ostK30FrAmbTqJ~<0`lBhA9!Y<ZgZ_By}Ud2Vnr2yK=YTxaabp4qR#aSCr||#9BG9|iWp6eQIW?A!3UJ|1<EBH?KB=USnafq*{u<cLS?w?Q95FACn)n`50D{<k<)QPCl$Pv3VpW2-yjY2X|ao|TJ54|uZFusw*)_ut8J3X=2pGmT!sTvy`}hJ6H~8q1+?0T1HAE9nCKTJ>-pIIzhyZ9C^vknWbMA0!H=5&R9Q)%kx{M&t<m2OVomJ+s`yEO^Y)hwk+uNlI6NW*T8E!WD1&PUd2qB=>=~$4>BHn6LECM~qbb}Q1kFEH)wah{0i=hNpEz}zCkYHXq=4^LOh3a`t_6dSAvJAjTmRin+)Hmd&ijcC9{%DE7`P_e_Kj&)#{f;zD<q(j3!<sO^<18^bhxdxV1f9wl=cq&4KNYQ17VG6eFP~ModYe2TLPMV>NZzNxX}N(BY4ICApv3$Rs@Q_C+hv~P3%oHx?39a-ltg|<gRe9U*oiSqFX48L>nWQ>}QWjY!n~W%Z17d+*_~4EpCaNU<F~RA#S;u-S4`J3b3K%L|$p0IrpQDZ@J~xVyt%$V7WstZxx*YitSMj`t)<lNG(lBnYdyZSWMGUd;+>!=NKL27grHbXR+ha;mB`_m$0k{yI+r)_NDfE-;`buNI_H+Z-h-AS=?O!*6Ux#R#n)#0BoXdixB97FYjm-Lk9Kv6f&UxA2J{+OD@6~sl#kIN66B@4SRsHJ4Q+_d^z$W3hyb)5UNNp$<m2tZUP>38W>wRWuOz;B&8E5AbZuIcfzE25!~k_l7`=H6QE|}ju5kx{ng19srYt8|A#{TWsIaHOF^K~5#qYZlQ^Of-N*hN!a9|Hd1AzDOWVmTEEXX-YK_J6rvU#bMt(^LkUGdeEuFAiV4f$8yvi1VB@l$a)uXk^fFk@lMerR1h-0cCBu4^^Gq&rs-MOz-VUx7wNpO~dUtdmZr7LsRSNKU>XS(VafY(&L<2D6Qr04H&V;;$6VRa3y9j?+5fZ#ypQ5(1|I$N9mw!Utl=YW+^M}>kZl!nam;h9U(bi`kvpg$x5n&m8hsR>%GS74P*Kb|lv$poRL3reji3+{Bm7x4A)FVXUZL+~`^g6Z%rj%@zI%wn?;k)8+i?6P`G0b<yA(;DVODQ_Ch*Q6=)QVlDiMq!8w)skKbe^ov8hA0r>?wz9v*)O`4l~p;JN+5hFf{@$DG=Z7j?(&%`jZ{z{DRHq9BMlVA?}67*X1%K9%<r^@l>ryQD!-lA_8=0Bnav_I$JZj@DrWv&i(c=l*yA5Y?-9Ath1$~8_P<N@rr4lD3gpPrffN7r7;hK=QmI}<ivm*@CK)vC&ePGw?q~gIrgk-`n2!+k4*dDhTBkSS+=49s!~|!-LhREq1y{(h7?1*JoBs!F;xsnx;Pv{>i~G{4ssdnQ_yx+UJWX|Ps6xXSJyR7UXn%nv!si<@@!qH?4xyO+=h6yT=+1{d{o7!M<_P8jG6pV>0ew~2p-tb2IZV|27pfsuQZ!iYNFm!opt&^!R@A!s()sEXGo~2|ep8LGr08$&KNpJ0C=Rxks<uI6<tjq6R^w?6%ZIp-6PtpBV5d=ga@d*PzFLu|5iVoT%nzijl{%5NE8_-&Qu<Otl58gyn#+lU<BmTtt<p1dU{+$PKJUh$>20PXq@IKc>gC?gF#<eZr5}_xE_R%s;`WdG{5;rUWKz|MqP+O>1&n#_b-{+s4G`E3_B?g{?K@d<!3Bo`FJPkDyUz-?vOx*vbXAf2N|bn+E!-aDcFQi;K2QP(2PELIonSz}PLGK+5<DuDTYN+g{Gq<{sDDtA+g+8B?FYUfOK-i{NmS0H6GM^f$JR_*Bm(hXn0%ZPE^>9e(ufSH#ej=w@4J_}WmdTIGsF!6dvHU5*)VS5mZ<qP1q&)$sQ5(fQkNRPOKOh0)EX{*rxwNr?h5;_fT)eL8^q!S46&$mMF1Pq4rDl_gNkS^-p{%z1<$l8m^I^sewst{b&|U3VsOczNDvePJ>*dMa()EX>MH`v^$F$ym(uE^rFISP3C{%$9jRQH%3uz+Q@k6!QgRF(526abG#Z>>-f#$yikhT7QUz2}l4t|fSU!BAKa_B>BkX@ffn=XYjylPNK$GN7V<b5fCWksnGEA(!PFC*-tUX%$x|Uk|a|<eUr8cpveiyR#>=6}OQXW#TZPTKLxI!WW*pQ6`_0)%BN!g^%O}Zm6^3F={T%n@_9pG-ZhJzW1HKjO9+PWZV&1K%qU8-8U3og0o-cx-4B{Zw6z~r^Py+&3ct$L8nP!%z{O0v>c)7$$hdgH*l2#mWehzf!%f=dxhPo+D;iVT;k-=cGKO?q*pucflFYAz46_2<L1YXXQ+iUN|Zd`~$M+OWQOX>k(?c`~|sdxL!!r!T*J^M@Iknz`1AdJG&#i_W}E<Xedy1!mpu`kp)ty8##i%8M;zEx<AkG(3F<$MBi&>qhgZIXt|_sF34NG$al90wRw37lKTc2y8I3X^X*?R$@h|EGMibQ+EVv*zv!D9l;<0_RaN-LT}N@69TZYoo|R$Lo=B^QLuzs(gM!%hBQ{jIy{L+%Em){C`O7<5Eu^}TMdmQH(7G?HGN|Ev_z?MyoUHGMPv^MtTprmssGNUpr1#PVrt{t`P?mCW{?hQdNe$}v$bR5ONugV-)zropvYL)<29<$LMqm>iN71J4)O7&q<cAv0L16hIi++q6)^L62_8wI)yStV)7*_S4|o_*oAlAjaWt3$cZSk7np_6SxuaX|fXwS+P(Z*nv~Oo-vpZV~_q~jQ$+S%fwgT{lWt4A1ljem(Qe6@;2RE9T4YB<yZf@9!msL7OvmN!$A9Wx`qgJVM9YCv=YTMX@*B-8Nc+t=lUnl<IXoMo3xMa_g+j%}XpJStwnRgjX%O+2RB&)Xsx!fx~_m~k>v5lnuFsEKDCckB5ORR8<PH3}a+%`HKzviVr@^fcT#jL|cC&$nRAmplY@lF0}xEmmzbVImdE$yWghcRjWPPO2Q`pN7c77Ee->LS0O(Fa`*Vl^FS<DB9_AHmf%7s$<3id6ng4e&2C%y2^6|7}$x(|VS_Lkfzx<m6?@;8w<dO*u8Bm##U|ab~Bpo=9t>cnjiM<Xx-xR2xmi1BE=isy8<1(liYl0`#A1{971aN}Xo`dV6kaQw1;<f~AoYkuj1dtO|?-n#|6;c`#V}3w&7J4BZ!@vY8KI$?#%KE*ROvI!oM|5k+0*59Kjh9BSvi3S%x9=ZAV9j%N@=mG7|rB55>3=j%eZj`*gNLDy`JAb#>u-lub3bly9@>OS*@=I~u#z~2gwvoAf+vY0W7=np$g=s{<AD^syQlaI5RWw-H9k^R-&)&x-x&W|SbkD5)^flB=c<n%wlF+b2w0dFy+QDUeZ0YrfVh-}saCJi!e1^ub6EaIcY2|w-Ic994K;)B=Vr>U#aE)w-%jNF3wl&l_w<=>MYWk(H|1(Qd5=tvxgIVv08Bk!b9;9KZS;#+Xbjr=dNtEB2PKQV4e`&q=Vpv&e}h{2YNIRU`EvR&H=P@IvGylIveVM`tH8ODmkfOc*owas8yy&)5l4Y>rK)4O62o;i3C|I<}ifUQW*(Ea}de398JMa$OtAX6qJ&MKPGFNn}G*<js1hS>F0!}E)lnL5J=)D)T_6;i$>CL{b;kl9=DUMO*EG%>tEl-1;D#u^rPs?zwVj*lW`ys3F1^>SVckuG}zwKz*Y+B?cX%r6g?+cW7*gh2aHtp1!#-CddZnY8ss@gLMh)CD+Iw_>bSdByFljx_uzjhoI<>`{=1z92(;NT8bRlsA$OFZ45~nkFLtwvlKT_=$h|eyf~auq{H=n*az6`-jC8(_k;-RLr$oE+k@1=DD%!umAfKkH<7n)D-0ZK)#r#CXY@Wf?OlFtWP-{K!3fCvyWAemW}^2C&pC#S-VU(3slW6XhHt4W@x^yvReAkNF>Kx*T{C3DSm##Kic{gXU~#R-@PZ`2gQCEn5PXVoy1mjz~Urvb^oau9*BtvOm;rp*mYxx7qJb6M;r_2U4gY*-($wNoPSOi=pdEA@S($G@VZHMB2H-C%M|&Mc?0W0!P@{wPepy+q4@QqKj;yv?^>NT=BhR)Zpdn;-qDUAM_m$RxAO!B1V0qQc#Drq=Ib6ePMNKC%mDu(_&l$1cJTtXa9=O%<`CUDMMSXlnEyfg5X?7XF`o11=Q-rN@4m|AEEhZM{<O5tik@1jng&_^MhfuErqY54r4M?{+e1-554thb7gytQ{+KAQ3P)FlRzve#H|i0>9&7RJufRrNyIJYl8f^fO<YuZOWxcmEP3sm^Qlb;VEvolMp;CR={U2F#Si=3;*o;lHI33@WZ?f(TUe8K&gMegEBcUn-ujeYfT~b{PQIS}P{&6Bz9hde&xB#hr^j!d*M?7hhz4XXqU<+VTkoa$AZ}7MPp8#19oQ9eakQD?mcf*P(UsP&MF%Fj&K{5Dnr6Nh->ZtN3$<<2X!5W=c1?4(4xt2XJIqn$f>WR{0aQqaSSq|ozDqgjVQTFklRJfJlq&gs>8B6kKcr93m7thD@c%AP(i{i@9zZ#vdG=L=peb>>9+*?Dom+oh26_$NL?`&^djwIDoe9KaYS>&ZH=>@O>t%;PDj_FHP<apZ9&Z0_Ul;zkq6T`9glHyhI*e{|G+msYET=v##QwD>ngVk|&^pVhh=o{SioV-$YtmOgvx4gJWH?A3mm#g79<BLOVnO&Zd@Rt^;D|22j0V}qvg~{3u<hp_~s(V!Q`$!}ZkG;eWHzxY4+z@2PrE8`@8>yMgEYk`RR&Tfo)MbwbeiXrlkpc;iM`l8{rx2R*yJiZU27<Pn2IG`phDM3^ryM&?1&bSZ6W(qS>yWEKT-4a$jjWP~$X71L{fVdq5n;(>COO?z`C3eCFwO4zD;m`TtAWM%j4B6UN<&oG!$6)=e2G437s>k2Ano!}`eH|=eo-?n*^Q!4g{S_y4+Kf;T*~JwMNa$7&sUgGP=RDP<6KCrBA8Ucr63P6MsQ@g*;btm7j1&yQ76c{@OtbRdfol~)ue(rJJFSg>t%=FL$tT&tcVo}iW$~1lR{z)>vomz$GO>y7&$HNj*88Cbqc4c1+T%Z>XWjR=0F@^Q|8Od3FR2Kq?{nG#kt-9!Suni&_sT-6)!`PuT1R&;lDSY;eH#T=+(m_n3q^rzm)}ts1lA({g&x6N?~^K<-4xs1HuGIr3-E^NJd*KG1~sF^bR9;6H%@N#m!6gQEOd+dNa?HscNMd9@}@3yj0-J@ai8d`^G`pnF~L^K$vOo^Ig~W#3(bo292F*MnjEboCUugsqMtx#x99Y+iN@9B72E!{Vbw_M+<a88zB!z{&Tdu$2qoxJc<eoCwWi?P&;;4I*fKd!Gd(%m7=?%7frahGK1U|8ji2okq3<<?IS+c5yjKEbX)*%A5$3Euawe}X(~i>W{B=7y7Z*fu1vIeCR!KFQB4U!7%iRnCX(<OVf_HMJ|@&sc%XkBxRL&J)ek;80tzuK4@aC1Dis16FcslqmD*6a@};7IB*?-1*;Mihl%}oEex6#HJc2m285Pg`_+3>9#D$t-^Qd~n9z09{R&2$?l17Vaw*9Mx<O%`=mfJb^mRkZ%`KQaAq(!93Js+c+pt&4DW8D%q9krt=bmu7nHBX0V<U<a0)>>^aEJ0D|p-<(VlRm%MqRWiGO5>yAS%e8EZ)GI-?qhr^%j1QE1JxuC3B!|}_~saZ_@@&53rdxnirMC3=kY%ve=5!^r$byloF8r$4r*K&g!bzR*+9iege;1-Nvs3Z(c;%S20msFQc(N4RcS(NKai-j%DHgn@BH0hm^(0VZWEcc?8>7?#??P`?jm(d1Jk(!4T`+?)Q=H%yEV&M1D8tWI{jAO)80(h8xOdLOG8_Ycf#!As;fF=B$A`_gFdR1U84uMiJZ>F=-|;Mi9-+-Z=Ve4ZvqCq1d`rP4c?vDH{qD3&mS#y***HVjc9lb=$%v1_C`-}Y6>KESRpO2+i({dw9trlFg5c5l7B_FR6LJH82U<^moJbQ4Kh0I`GKr_zsm#;H^da#zEE1OJevmVbFZ05sf&vEh+wmk0-flhb4dxp^RdD}xQ|Ym$CMn>|Aq=fTIU!<-L*^XBnEt5SL$L9W@2oLXzs6JxVv1C|K7p4dTi2}^;EluQHk{V3F=pPCIB~jALf=1JYUK<n8QJ~iMq<Sv-VV^oz%h;%IP%x@u{}lM=@n?Qz#6|9NFD(wP>l!aY`&I%10^!n{pF!In&fA$%!RE#=Ka6yCI}KhcTzA??*mmAY*6>tL453v8&&rAU~3rUeycj`yne9H;(qVpAh4wAKHlouZgnXCRG9rJU0So)zp|N(eX3Cd-6>e@Quay(MG$L52U>loTW43JWvt9#Q_ps9;#=7DH!k$HKmx!l{9&RcUz3mwDW8fm)t&~XS~44OtG=kEO5scZ0O+kf95W!rg0~6YYh`dw$Dlyz9t+pF=mDM$>m0(B$QZpSmX7I8SZ`mbLUg<^Px&=g&DHm98qgPq~=E=Q5Dz+9PdcPo&v*-6=+1lv~y4_{|puaRahht*{IK_`yeZNR&=4+74m?u=m{^L6{_0M9Bt~{S!sHwbMT2)bM`^-Sf<f+hjSp;9WpPr_SPMi52~gEMS0Fjao;)-AW+>Fho>dT9Qj<GC6NCoK~G{5Vjwo`jxI)05Mv<D`Du`P2LBL1;0V#<!cpyJRsx}|s6RC&hyx`lC9gX;wZa?e0DBOq9Ti^WP;kdbQGQloS1FfUA}<tLE_!vcx(9}B{!&1vf;XGRo%xr5l~y@|>F?A?nxZ%Bk|!A^l&s}>LdB#_bypz&5Nu0D<%k+aI^K1rB2WZlQI2|Nc?V6cSS>Hd=B4t}vP^`kt}+><tH+5?-^Uz8CN1VggVCv3i6!sKpP)Vj-q8aWDFnib<ima9Eycgogl!tl${#z-t5nxLEhew0u4vgy>MfQEi2pcw&G0DlEl{-6_?Un~y=8ac_Sw(-pO^A!X64U><;cWN_#_|gk9|W*ftsh17(gNFL{_sCD}9bP3QkNym%ggumJTHKGS%c+MCYpr{#G9s#dw=4G+vh$fcP5q0(Rb|n{lGLx#MI)Bp}qkuOgU8D>~k)X3E1h$JNHh|N7Vc9Lc`1L*7hS_WLL1*Xq0wjI*RJz8Xz#2RMj9BX(LKC1}{?^p_;ix|c5yTe3V3I^BBOn0-qkn$JJ<w7GmEEz<4^ZN}*-vm(|2bnx?_0xebY5_W>zt_!k`s9`G&OsIfFiJC;<^QE=ic2-wjdK~Z<_9pg-T=7f$j3pofkzI20Xf0kEQW4PjrJ-N-31RYFklKGOFCd~5kXbJ#RhPZHsln4`Bp`+N$43M%kR0riaAMQBZ1%aKHi3jAm_V^O90$<4{n6Hm?!!Gxo~>L(cSeGm0GV}>)=eCrPGjIRClFLR;H!IKZ;o{E0j&8Vf^rNEQ9>q?CoB0B-NEekTm02T#3cjp3C|uTkj$mr7y?WU!a<D20qSX(6F%^4h}$fZMT0US@ms0U*z}VjZnv4C1bo|=kwX4sMvT_@Bn<i-r06pa#z6?Zv?c9~{NCIY^oa(Zfgj0LDgh+{F#)YQY$%>{s2`M_9-=ux1`&6F0rO;1u@Fs@2yQ6XF{Q#sKWZI?phuZD7-xf3h~gBAqwGfyLw8bgaCNP|tZEk*^}3=d`<Oa|gR;pWc(WN8RZ~A6wPG7@;w}zxe_^NGvcu*s%g$XdSTs0&qTM)|yGduP<g|Rw=%D$q`t`NQO7=r~fmVEu#eq{VZ^95ooGR>Cuu_H)I#hzpn>1KlZabZ+li~Gif29?@uUFY=LPTNeyqjv6fbuN{@H@VJ%Fz3ID0xO0P51ed<<r;;U8=LGvrrD-U7qe=4ruf_Ob~z2Vhq!i?ZY?WU^grnhG8%n7l!>)wkA{A84!9#zqf1*B1J&{Yp>pPSoLQ;PLB!rLjj!dsarahkMSjpdBVntvR;ElUjT)rqI^|b(MPOy@7wa|DiVAM>B@OD5tJD;88p*Thb~2q8|;R3zF*)1ID1;pIn3;3OIw5Xzi2Imm3;lwB6E30YoZwP1gkgq$ZCff>A(v9g*Vp2ylME?5OqN`zJ}}P^Yx-Uvn-o0!WhY>&$_gq!<n9hkj!aCJVQuGD%1)=&0)I&F9N(&O3_CPgTZVTzUA4;u&c_w`gbZ_cEf+aAIqogwy3P4jIx>^W0bV=wjf<fGeIg7TcGY|f9>L|mtmk3r?$>IKT9`hr$d*rKLtgM-5sA@?g@KVKR?oy;0I9zLI@D-V?dG@afPFWHULZ_gEBzRD?tR31ONsK21%MEo|RUC3#EQ!EZ>SKhp25Ilmn=0snohAv9$3+2^mXY1Ou`amPO$)na}mcbz}qDz-Ub5zm_n7H<1;r9_1W%@gfck1{1wy88-aPJ<Bo;rO`zDHZyUoH``au4HyeZs<lq_W8=i(`qY}4ZklMAgX1G@@Bm95Fu+m+4p?{~g31vjQk76hm4YXl<^VwE;nO``_9Zh)>7={#+MkV0$Sq0KsDg4z;Oc?DJu1*(;lGSj&<mo`MLr(v?2fttkaga8HJnC!<$U4)@~`4n`!3&g&^95_IxQ;-=hBzhaJIDZtW>5(1YV3tVH4!DEcf?wKao-jfoQwKIakhANBHHkdHAXXVK~;nG{;V9a5yi@P;Q-draRm!o{Gb$u!o;_TWiN3Cyanf2S0Vuro$qhj><*FW6|xRQel6{zRNPUzPa|0`qa9IWC$}t<)o3yL~X~_3ARzS4v2*PHoH)TTxTywUAT4dL6LN~l4TBa+BIDcV>6kFS200>Kf3JY=+%RinyWaw@|8RvcGD@Lf8sy+9ukjO%Y6MC2s%TsC5qlP0!y&Q0;L?SO7XxG50qDe1X_|Nz<SLDpnRj8KVAOEj+pSmZ2Z$B)e;*ffr{F}Fo9M9=}b|}rcydfXj524O6P<x!HWM-`O}Dxm$$~TaZZVRh%nCh5k(tiYwHl(EFpTN|B$o|I~G>Bu5djuP1@B5(i&ZD&5YpF+>q>)GcRO|bM5`G=FigGjIBap?&Z#vw!RMQwF@1Wbs)}lGE?)o>e;A+2VkF2D*l}A4r5cZh7(H&LJ)>A1;a2{VVMw@@i7XMqpUQUswn{w0Fyuf92}Ghq~Ta75{gA>pbGwgR3Ojqf@*V!{IU(7Ln=P7IF-ZuN;C6bueY*09*l+=m(mP}z>s#_Wz?|?#0a*-{1j_msR=x0ku==u@d^bkthEs$=mZbKfg@WOlY1Mxq((9Wr~q<?@b=iNS^by}ptTLq)*bgrlvLOl(p4F=qM_a_-!g8o$rc7M&NOU@-|50Ms?#BMp9QbWR(2C}36}p9AC>B;RQ4e<RtYzK5SEy4;ffXo=jn=;VjFb)#6X}e$cd={zaP=n^<flg-@ySkfeE_&Ldkb0SghSN2K$1Jn%c5T+rOqLsCvu-evc->Jqf!tIM6FJk?Z+l$yPE6!f#2fF7b-vYQ(W8hhc)M!rkBVC8CaGjj%7`=!-SaK4xKdrZq30B77=zPz9YdM*VK7{A?pYnB37`3+iC7P}>qm$U@2;U)RB3vM2(3A=jgNOwD)GGK$b5Q!uk6^KuZ;Q1Z2A3?8RwMv9L9ccQbBl1x$n9#z`=L)<Cb@y!GX7!pIqK=PXDks{h@933{gh`7$mR@9smUzw2MuaD{3?1Mbu)XsIJM32>nQ!89cu*YCaK(7__YWf-f1@O3ANjTzWoxkS*8;f_>2CduVOvrjO!vM{&X(KYF69hWX7&c9w;NXJz-kTSYGyo>p-f&w&V*wKl4Z&k8b-BNo!rm?Jq9DNoekp$T=vuUZ=g2EN6EU<{Pde}t{R%;#Nb4*kx{LPOMsw2~Dj|r!ToMFT&Cc-|fqx(QY(YKDwf7kuQ7r3g1t(}HYO)3jI*Kd&+hRyRfR-F~k^^d0paP0iqW+Hkc}p)iw_G<SGPgN?=^#vK`r@siKpr9)*29?~TLUcx079^Id-To&=GJ9EsgH!G+kDbtJFj90kSJ4n6|W`(eM32jyiE`#KU80*7A=j9k;bN12(NLLVTm~=#fb6Cki2WAaUNBekN<s%ku=1V!7qe2#Y<A;lq%0AH5HQs9p?1kK$C=47a>m(dngqIoXcvo<$pjWuiQ#tQKL~tDc{gE^RjWwW9>fWJpu(C91M|o2(+9OW8s4dt=L>Q<%YKMP%1Re3U5jdcmM(!4ogzCzr%gjS*!sY0HpHBbGpD*D#hp#mdI16(4&wQL<=Wv7o4e|GlW-Ey6|F#M>uDDK(<KQqkgkg=f)`53iT~PV!y+x9vy;bDMffxo#-~7xkG$UM83D~NiwT9_1OyPloX0i6#8d9oMMm)B=$%Do8eFp6;(m;&)=2Xa)hFEeK-b6cGWl=D-@nHj~F#c;;=)(J~UQ!HDL+~ZT~9@ndpDnhObRiHVX0u0ouVUne_c!rUk2+jxj_qCzi9%88*Bsy>bs+HWmLJGhNtZrq|9m(|$XX$$>49Ib78^e&_JxcPwc<Cyn1%@+%SMRQ!EBxt~eFkKG|oFcZPa2!-6s3KBG^-wtP3oA!x>Qny%jF3S5&5t9|Ro+V)&5(pd5mqJ?hQCw!yeqeivtP1CDqsayr#7J5=)LuI%AQ6wiVfCDwY`sSMh4y+FkG>1D29Q_M9+)F>>_wDEs8ovsh#O6AmBVbY9}V-ge?rm$$q8Q~QpzQgt(hfgx&w?3Oz{v@M7d=^ltgHyynjKtYK1(7;#=;4=(&I%R|_mXK$GEWNtMignCp3{d64SlkR}$Nxm`3EilWQMB<NruQ}kEjXH|<_?o<qiKG4GsU434@IZJDAx=LT#S|d9R?nWL{cw$k6ogFn{9NgF5BK|-#$+lRgO%Q5a=OD}4w3?nLVy>%R=YW`?V9r1?KNrV24!9ejTtsi2QtZ1Erk;;_$+Dx-U3LzpRD%;y0-PqZ8t&>!=T;wT{=*UZSTIP$wgN|;d71XnrB~G?9@9(X?pY!0epk<cPCP+HJ<}m%@0|AiIgmc<TJo54bgz)L|K`m>O6DBagBoJwxF9s=Kunr*=r#ZMdL`oy(pCCdvG!KYV1dfB`e;)Go%uC(&Pn^*mCPt_q=$}ZgqaV+7`S6&ON|hYQ$gk+bZtOe@KVUWlFP1szp9dSdMqyJC<*$a;B24r7v^~-<bh1ZA~70HnLI<BW{OlV8w}uez3VxlWErrzZ!dh8_-?a^(HGvl^0Gv+dGuUjXy8}5e))`47l0nEtT|EPJnb}BlS5yCWMwyVzA-51fQ=WyTgDE_1e_p$#@EkCf8~>kUW>Taq)KYbvJ)^*hr*QW5g4*147vOH$`mSJOzxv!_SOzN4Zj9$x`e)lfb@&K3B3Q?fy(iJ)Jz;QD<{=6b&s{u(sIAVUhNBcAo7oLbgOJYlNV?z?E;435lfPz>F6+_!Sk4azg?0MoeJ#m13JMv)>1%|<^<s*UA_}dv-g!J*z0ayQ*nM6&Xt1EVkbEReWrTUG5iZZk!S>BjkS^V<#{O1tc>E>0TojoaLdc?&CdaIm=~k-i`fK|9L0~?G1MT3*Rv;`?OQ*jF{CMD3?Vh-K>BJ<2N>ZGe}9{adBUf8JR0taiStnm`cbb09=fzSU3e~(KfaL8Kx87}RzClq=Il0@K2ARgyFf|lG<rjr!HpXs<JazE^iHHu$x6qD<$}l1I^ezn<H6txhGvz<d6kc1O(C`u<p5C<Z_d}Chz|9GQ-H9INr#Gm2gRMZ6-ozK$72mMaiW$gO)wisCRBmHB><=<z;|)!n12BtE*x*3<vGHIjq`vY&=VW@m5V`kq`+y+s(NT3j=vst;ayuiUlbsz&=dr?n1|-j1E7Qu$XcQpj~!ooe>Rq6SG@?JB9(=@<s8_C@?Rmqf>@XX%iMg8RLYW=70e$aBR~xvX%`9l3$)G6EpgKi9oa}IjjPO}At^!FPLVfgU>aG=5(x~QlKHvNl{COyxpYlhl2|0V#~^?44*_Qyjuxu77tB%lnKtCT(pV^+MTgJJo7Q13)=ebh6rmuM3wg+qzJ<JX6j?f>?x!H}?UXW}I)SU#0s?|#oE93*ku8S+O<%zkmOf%65-OS&B2=N+l#$~}2Da)(A7fo#z&QFP6NX~}w6m*mIQL9XB$=XEPQea-(e<9)sO1E7<1X#RY3*R!-HBlmn1E8~UPGSa#wNTXC5L5_Y4n|=fv~|WNJ42hn9JiOLElZelZ(Qq|7ZVR0R#Su8?ze>fM~*pOZq6W_YxmEi=z(H?YZ8tioJPmj*9~BcwNN{ZAjXvCz?!1yDYZ~Jj8N^FTVV6mKUIbVlEBc_{WEoHDp-Mx<8?pvv8GiME*FqEAAMa#K5%JzkXl4u3l@V#%co9apufBl`Y)x*tC{4>sbO<>|`@z@TNdlRlmzYX1te$$6>>yXU`K%MUrHk!yi0I?O!<O<<F#WrkNKei|Vix@vhnt)@1?fCNR~o@Kemtp}Ubn<05Oke>d|f?EDrfHR~%LFf~)RSkOp}-pXdLZ$LxKU?0->U`UpOSe<Q(LOLYZLF8<vMT@@SeQe1gH_#1IGSr-c#0n?);k>A(0^N1AA$qM`f3TG8*RMR~9p*5jKFf}Z_krQ&*MWOFSRPvNDoiO$YJ!<f!}lTvuinK+N410oiv`wrpx9=9Rr2GFY)k2t57IEVi*al(v}0?_0@<2P#El`@(w$})BY~mhV-KcvCEG=VNIs{|waXA>uG9rVY$TqOjj_=`rFfoxP?u+wGrVwsZeYu{#>U}_Upj8tHH;vGHZZnGBX+v=6w8#eS1u>6ojgEO>o#mq&tJrSOfr4dvD^Z|w2^Yuo@k=ZAArPZxZDOON<8KwzB41>-3#Fhd$C_r!ZFMDe3LET7gU%d9(>m@u1)h+><RqM`qfn<;;wkHH9?XLk=!^P#_}gRA(4hi7>%#!F8*LR=P$w}SG@`}I(iIK1-?W={hDP%l<1G}i~hl!$v3_%ZtwbDb-fqdbC3ol1$Fx=MI?#YQN^rV<pZS(ejj!V!5IPS4}UKTOfDihK?@0+CTAFf4)Uo{WuWPo`jd&fg6%!hGljC_<<nGA!o`3QZ<>S^7WZ_OV@X3$6!-il23bp(lqpw+Af=Iq`q`u1UY(T<vS|$1dDCMeIjp5xn6&rKc>qbUs0chw!eE|R=OXH&j0`2uPZ?F1h>g~90%(QSiDe_>{nI$)m#5t*eL<eS<RiUwc3-#TukjmlS~&|nAcZM>lQ)pA!K(+9f{z5ai)8jQ>FFT!+)kenP;_NZh9HW6-^ZDsB8YfMiBxXghI9QpciT?Yt!7ROh(0KlvPeh$;K{-eO$E1o!)GBIR*YBOLJQyjVueyIHl!Be8?l9qXu-<u(IZ}`auK$jx#D()T|-uIniFuUMV-hLQP(_xXm|F^(Oq7xLOL*mww`mU3u($Lwf^O9+uvwyF$Tje-r~Jpv+w@~o9>Qd<d<y5^2SexR4oMI4*$sm9p~*!W8?-@@d&j@qhl#%g(rPm+EtkaqQ>HItM*jZ5Tmp+UeDT9>HzUWr4OOM)|5Vkw1Cyl?9izq->av+q+U*K4NOk8>uEm$N0Y%wfSK)dDibzwz4lOHe!`}S_d~&PzA+YSzx8H{Xz&31>h`-)v?wkMjn6t#pQYYv!3WuqB$NW<z5^J?w|)$QK54MuI&gEb^g#l}u)43*Y9Q$1>1_RY>Y~}sTZL6a*L}bvKDR!*Febg5)Nu*t929quK4%oG>ivejE}B|yb6S-G)1orsFr?q)s(31LLn!nZFz5lDQi}%6hAs>$A`HCL-I0|<-t-8t@ijp5ObmWu8(U$}l%C0-oU>2OW$+}Y39DEQGKv$oPvYd>r4%4UCsgPUco&Zx9sH0lYCnNY$J1d*Z}0fQ2uaMXq8Et4u}8L>0j(US+S-r88ec#~jS%_a+(xi52J;5D+K!@Z1lTz}@xJ6HQ`1-O(9j!&MY5_ep3vjRS%_y)<7Vy}QCMUqoLlmzvZ6wYW!3Eq)qNguJJ0bZLYecKv;8sSBkV|H;7Nq@b)T1G)@i|&Oa8YC>8kFytn`24Ln3yuWD&T51?a81Ok48g4AEf4p!5i-$Xi+y<}Xv+CY=?7T)0jQhdZzIUlFWoIX7n!alla=I7A~fvc4A4*k`zKS)3PYI6~_uCB<PbO*{yWGxA7uAb=Ecr{T62^Fd5-Rdvl|*YFg=wi!|Nf_DX%7um=I)sbSisJmU&<+l|3&}^3Bepawzrb{l-t)XIzV;3r?XDWAN?3Zd#_0beMkruEbj$&|3M_RT``8hl@w;jNYfLu{_Uo<QE-mh3+o^ZJR^9v*)wE}WZbSY@M_wRG)LuelaT|D`BF1B{Za=!xtTHXtseXI7ghx{ZLZiL>y$T^$PhQimCk7QGVn=lJKr%hYDyXH9K`}?m9CEGw4n5lX%QP&J~qO(m|SCk(G27=l8w9m?xAK4Vrqn64&(QE+O;j5gJm^W=}RnR63<%YHfdW2(omq;mn>svhtWhL*&w9YSN25AQ5xFDX`iG5vVvN*#nfC;&B5|$JKV8jfL(WLH2plHgV+7M$mwYNg?RNx;jg6A(P?2m4?6RT=B>Rj0M1tQJi3(VV9AwA3L8}Nr|*!_}-`=twV)8)U}fgtMVWSGYXEw!25?>g!uLun1cx{puu6fd&2#qwG2SPAOdPj<5cHpzkkPAVEG6oii8CUe?*V4luZg%QFWUymyBbkStQ{6=}|Qn*`McE}9&)QTL5*cir(`5QFA2+N@05s)JB>aP6CmdAyE=&kFBk?(vPY<1a=(e^QUiNw+yN|8&~OKN#S246}!w%j%HAMHc|P+ACDKZ)e>k~Z?8V(8rFab8U|ZdoipiDM=WG)|;sIY>YBoXVQsP({Xa_}b})I}g{MG<0dith=|!<0Dwmamg{p0F#F0p67RB+OdTmNCJe@?YIP)Oa(qkL59>~gBz&?`HYi>yhI`ZK)@EV>P3vXLm8z>{8|!4yAp>h6?nSSbEascevA^Zm*%D(pt0(!ikwUXfVA8!-`B}DV6(enlskW=r18N4%Dj=55Sy$b2SWR(r-KyQu_4gwY6DW|0Jc!|S`~C;L*RJ9DDF6h@l%RQYoOD=@Y1S<6DRy#Llm|6rrRTO89qgMvo&yFaAGsPv~R3>roSVfC~XluRPEc5!bphN+E%Ezqmn&&Ahp?fG*^2hh*gmogy$~Mz`Rhh7TWSQcvTNKpwjtzt1!==Voso}HnU#36%n3}GCh-tG7<&$wVm%G8oU*(^GKOi@ON40ybxF3=QQ5^ZOIB!l&@{j0Plsk=X=FuZufG+J^b1^eD)3V!fD3COmSC?v6=?KJkK=5yRsSur3R<lG9lgz2y$Lyu9Ml3wzDxXl}tt!!bXQXxS_!RKtBO6lNk0<<6^-hv>X6bwo3`_T#Mq~2h>6tN^$bA$_yQ=45i`_(RZiApm(}k2SXGriwD&C)Q}w4qLc<8Q#Hnkm<ah8){#_Mji0-*LHXk#eGKu8Ely!Au$1x}k37E_Kh7|yt6uz_dTadtmz&s!ccS>6-njpjW2Ca27C<bk9~6EgI7=j8shfNYR2*qau!n7SD0d36dzVjS$Z|;t?UwH#sQ|g1S)@4T7~&OpvY7}5{wzb7zXek8@~qP}XzkVq$YSYFqpr5PN;6dZkBjbnK0pk!5U0kE8h?5z$H?z&{R%`d+ak-djic7G@a=_9MzA6yHOIe1FtNQPW`C#)7#T+ek8Oh|j6{eL-EBY>c~<OzC6lo!L$2)1r`re~f(wl*w*xL|^Gqmx3kKxk3jb6`Cjwg5^U^}++)p`07yKjZZ*UP{Aa~^{2|PeZ^RFIU#*l*(6Ca;xE<x-=Y0g%uipmapuE;MlUM*d=!ajm`GtcM^VAAFc!11Z`$ig{0Q@tBCK|GYUVF?S>{8uzHy!DtP>1=gu$M&Rp)TKN~I*)&1yaekG1aE{;#px^MV-o|qt~P*mu}0$*;%Wd~$5zBZ(2TJP7!Fjx_(e`$8B<aSha8bN_@cq(e&-c&4g7S&<GP0`4t=Ktc(M>%B$~wyf1LYMe1ZNfU$s&lib;+5b~{WF3O&cw$C`#mmnIab_7ZeGhV$tRh<bvBU4kJ*M|AY~o`*v{MEvY=4uVZMl;u)hIgUK8<n4Jv@Vq6@rt*_(feD|ueKk`=AJi(#-Fo<b9IP&YFfpbe2bMIoxUT{&*{LTI<D1|#&Lx6z-n8DB6B97}kg@l>$S`%L#WYNYL-0=uaP^{Lx1p!gCyx^>qf*wcXS2OKr>Dq?H&;*Nc^sbCejog_tVAO#6&R&lmzx;@k(B|V{=ZRlJsOrZc*4>B^Hy4g;8g#n3SAfZ&`9KI-U_JJ)$stbpjT?sW!%p_KP)euLTH->G6<t8m+AhJn+WZ#hg<zK_(D=tM34z9><bXn;CsgYH#mFy#_6;INUiZh_<MvCF1@<s$22YsNkUrH{wULq;ZpLKgbd*?;xV=FU(cq+*=9EldC7>LW4J7XfyYV+TA#Tas+;Q^84?HT;%xr~a7cd?7MFV^R40(mF9d3IMJT^P12QU8QuJe{ndy4ic03aiBNa6?E^W23?$|)3#OVOmNfUjNp5f>O)B+KfxbSBy%MibWduDlpC3k>;B|n?zzv=YNjql|9?<x>_u2~|H7z}w#K1t_&(ku=avpw!OiE;szSjHqAi%}C&Sapkk*-1K(p=!T$V+2zVkLS0&Br_QZnBw;~))ZEch!^9;T$tQK`~g;irBPqMn(q{fwF%O1BVY&`I;NK84WW@hf|NqL&|#4RAZ(UoKM367JT`c8JB-~WtI2Z!VVSzgNr9|#0qY<?=m;i=!5%)hG|roZeW!=y)GcQq_r*lY!Y*FGc8blVF{tf+L&A6#5NOjvM7HADspQs*r_!Jm&{FP!CTK|(q_+EbcT6cD@^q&Hi_QO}%?Eiu(_^9+b&aHV0no=`{fSlI<<;puH_C!yIw^D5-gXjR8<<*Jb0K0%k(f{&TIRS2d==QLTANLKGtiTNoq0-+P<XVoO>nzd+I=RheIA<TZky#b_+rAHhw*(O=tEqyuq6W?O`zCIWz~wik=jcqI2%u?#k@CQ??$+h1I|_mUNAUGOf`6sD-S4Z&;-|?m_7d=h1^8iXBEx3HWM(S|5KuqbwOI=|4NYXLX08gUI4=<@J16{ix#hY%5msTN_>@Pkh@0y&81KCwu7%_J6S^fMgj82gzq(M&%tv^I5@AsCEFHVjF2$eN|nXlV<nShGdg^w9kZ|0U+2_cxE28SV6i8wgxC=lYo3PqVWw}G@LML^wyrYl&wYTZ1dENLFxgi@nvKZFlz5j+NpqgB*Z5DqDDUhNkrsnX%~HE<J7#7)RZOUR0~$%)QIUc#B~V_UOvGSWJ;*@1A>NL-qpk+x2vIt~5!ibxsv#6xjzFd`<h`KSF*HVD(vP6ZuPa?u!tDfEm>B2Vu%da?X^Q!qlZuP{Znhd?tF}i6Tr+q$uGuxl7HHSv<q#=k!)Bg5$mU+SWLKXXovXu-l)z1ULe5MPDInERuod>erXTW+t&#i4vh5WmEek4AZ=0WYOGAD?<kLaoe@-Gl)7vip`25ZhmQ$(kD*{jF?*T~1PyChVbjo5T;t1U-ne~;tUm>gz`LU(I?nI_(phcq1WRze2($xpSZ2YNmgXI8tpn6ZY^y3QE!nV+Ct#p4N8xkrz|G1Asu)sQ|c=BX%?f|_Olj>$m8`KG*V^uT|4|;<S^V-8SqWns9u}<E{k-h?5=SzTV0N~v#DolRIEvOm&KJsBb0QeXboI8#)F?K2tCQvNH1v~b4HvIr$xt5^ksu67vu&O=Vc{dy~ny|kgv`E4k(S2?-Nn#1=c;hlZzl)69Xq#M6cif^9-F~t8@Z@wIQb1jYcKB><B_s#c32Vz;32y{2bjJ=ea)uvrW`K)xuINEk<Vp=^<$c=PmHjtfCvTq32DjfYhCEEaL?z#w%G!-bGx9O^YO*sYMfGNrjy{s)_MiK?4C?eTz1C{jC*1d7Tznr^`c|1!NdHF3vH?$|tEg<modT5+#24{Lqb+e$Au-Yw&;bps^g@>h-R6^{%ZXt*Sv#O%iqhlOCf7A5J=w802-sB7m<8qj_U^MGznq95<P$8U41B9-7VDy+tuUHSk8bj+5tBDd|3Yu5Fx5LQ{&_=2mBP<|OB3%6kC<{VYFb*m!8|54n@`!Q{~UU&zpH}pW_tUl!zKR=mC~yU^0xKn*LY0raERT4p}3P2@X=BoV{UNLyxf!nHl`#(M`scelimJwAP6N-($HyQik2U_PygOMFrBCK@&KWNuMePMH;{Mwrkv^AFz#1Mu<}l5JYWw_^l4--<W3K9I*;fgK(jg8#~F6rdeaCss;fV9n3n0*v<u2ptiZ?kw3Eo2sW9Pot*M1@8)!ga1QcMEz^V`h?`o`*L9M#y98XB{DKVXK><=-4DmLv`SY{OOJ-JKZ)+oaZ?If1}<^qGL2_a;WH+`E8%d&Xz5Kw2lU{P`GIDgL+Xpdo3oF2PyX^IMT?E#x1W;lVTU|Y~<yt91b$mGqXQnrdC_OW<_>3(aJWgjt3^bZ<WmkWed%*-5MN7g(sf%%5ba$sj4>YXjL5rT8vGR;^|+0QBm(8XD)I=n4t!U6*KMGOQ{U#Jy@nV}OrgTA3yZ@Wya){x)2>OfP0w!btI{m~`E4lz3dJ1u*$-m(nHwW0goFs)jod@>X;cB+V=5H)o3Sfy8JE_%zNxdYkIn%PM|ey|4FaomDw44oDwTu8b)NfPT3FnrGM7GFw~cJE*yg@WGur-T;3%2>Q=mCnKRf^egOQ@M+v46mU4O)w2ObSxGB0*0Z^kIWP;h|i+XmYOwg@6v}j={&zA_+V>T;PDFyWWDtx+5D>P*O#rv@Otm$M8g@0QjdPCa1HGnshv=n^QBX}K>Iv$TM{^UbTy!2tHVSBO?ro8`me9SvIU$??F5G*D>dvQ45>7IQt0XMVWC>;`Rj3e;MnaO+F&OiY}^>Q+2Hjd-RWYvzG+p$DvBpxHw$Dh6n@_?F;0%pxDI|V?btPOuA@Ikp+rz3uSD-;(xQq>;OrSxGAmlyycIIuT8I$&!_~VRuZ;G2!w{1b#f)FCEafuf6Iy#^aNL6f3*I>o2@llD!61V#$P)(YwSUFA+d^CZuyA1uT2z9`pewL3nyJ}JyIIM1GM~GTRJxv29pTmGI{>arHEc92Vm={wu?SM}utKp2&Xo4`ZW7q`)r|@>)#}1vQxCC;e>(<B&+&yPhIA4(yFARmjRTy8VS{}ZR0gT{XR!%Pm|-=AZk;WqTLYkOJPO~acZ_#k)3PB3Oj&m`4P@=AS0|V$$Tw%>zEU~v{9*R9CFE0p1xL1!D~6-C*t`?SljHX8r>Nax449U;q=0&qq_;omRp##Rsp-akBS%P7PRZ=kU`H5gDc{jyrS*3~miqpS?cXb4d^^g-jS5M~5v?BfM!J!ZlR$wL9%`!Tgfq7TwWtBEV1D(m2vsUCskXQbXfkqhBK#`|JU_@1fQNyB{Fc(z+Q2eukE;ao;l<Q6Ib9sGx>%9^LqXH0t13&b%9bg$MiNy)sul5~9GKKB+}gY!%{U#2k`U0Mt4LDcob9aM!zE&J@S(+4pShkn&>5HlWU`Tphz;H6P}IrdQA7=RN}F+b>aq$4LCu>P*M|2yx!c+Shw#6w0pdy-tZFen0>TJJ2b@Q&h>4p4hhWZcd^m_Zt*}1hq>2le!$om+RAFW855sfh?%>jO)akUq=(^N!eTyUb?<Y;xMn(A99^>=do1*&&bk9?@ZLH3f6!uUr_}+pq{1|l6ng{9eiQqds%@Az_H=BQ^)B~i%GEY2WGMz&o4c4YwSkdspj%A9xC``H}pUo_wC#I(<-|4BB9LBOv(Y!|r9FybF;lYBn6=Sd}d^dhG4pK`3d5_Jo0DYx`6ZH{5SKHftIc8+iNC0n^SAfnj4@H;G4~YiJ)a=^xy1K_5A|NX*T4_dD1m~93u57_^!3a;aZsOPbl=GcX>LA;@TTj^LR)o==%{D84{xOC1SthWAj0FU#-)G%LoXL+GZ&~vUgjWjfr(p26A_>pb6-7$fVCz;yQBe<b8eg{|1ga10cqBi1UjQn3c_Vj%&)$^0Yq5+k#1!lo(C&?rU@#}=<_6Pi7u<teb=R*jJwD}DtD*QEKmMRNqOhG(j+*1BFib&|mU=MBtvRr>Jv|vs82Vuv!X~jHr_(w=PH_f4NgckDm-fHTs3c~!RLSU*xV-0%ns^pHaBPOD-oDN&IW7T#!(c+|Uv-?`FID2>Y~q60$*R`8bpzb*R^bM|afu&?fnKJgKj$;Pb?(>E7F)-fV?`o^1s|RD8!mmzIW*Lb*Dws_W6@kLg(hVV(9r6LhLryyN@jGFrQkf?l5_SB!u*`7)I{M8Wk6IV*PWV~fjr?_Kpo^1wjs9zGOQ4xNt{?btpOWUpH)xtM9hTJ_Bdq!g}pkm3B~Xi69!m%R-NZuzpl<=967X$lg;A3o7)FBj`LpZuOcblWXkKlQ!LiD@Y!jls!Osg04_kNAOM`L)c||lRL>m`PDB<I3CWO&S{y`cEoYdM=jejSU^eX*9||K?<g0BFSk((Y35qttv<R;K0w@Wn4I>dWb0HsAg0J7ULo|6`kgcCfqy)q&Dn3H)tSHE}39|WNur`RiFZU)W{@2)mOPjXD=051OV4mVO3PkGL;xm+0jMfEX0Qi(4-HPi7z)-NL6*C%#6FX4J%eBe!;OK`4xKNY!8T=sNxC<?IvIdmdCmR{S@Se7zoM2AJ@0b`&!@O<SA6i(edzGu#nadQgvgrEyY!WZm8H?zpDtGCX*$^w%*AOVx$yLqUC$3zP#tRpWL?D?+v9?70VZdj1{j9jZJIm~IYtHR6H!^`9rJi+25o;2NiAAY#@kMZ2!)50N<~fUU3|o#MPJ`;`dIL0){H2zDd%Go`Ym`xEFL1%bp^3Y^WFY1`sdQSFfvOiQ>x@)K(~l<U&TOWE9YxAIhg%l<Ruq{uSE+nM-2zN#sW$!MsIV}6x7h7S1f!`o<GPW?7O_P8>f{L%7B5>Fe5C?tpR7075RTwF;+T#4SIx8^qXK@r6sQ#HT=lxANoN3Gln#M<fZh)3whhJ<h(Ee}@%StN2=W?@!QSZ%@YsC!KSYL^!)g^^nUuW-;snSBHoxpaeG&0%;#Qj-mVVci0SZJB>1Hty`JR<?uI98|6$H%2taBwHYiKhJzBH6FWjCnOtKk)3K35x7hX61_1}pFYU&1<PNq05EB?XHpUc<UQQ$yuiRg=%96368ujNRt34jJ=sDK?%00I(AkT&Kh|{=I9u#V!6bv0<lR`yhB9ov#!k8PS+VPDrF-t;fe3t_o!$gT(NrSgO1Bld8WlXb8f_p1BjeEUTq*s=7rMN>tpJ=waO?nQ-9#5e8uoLE?@B*l2bUikU9DeK?#h1HF^xU*H46nf{hHPwb;q@eqGK$>C)B8i{p7$r4#80=ZJI=7<+(d3;t(j(I25T)jN>&eD!c+j1mT#-K#RTA05E54bU}0mM!bjkEk}h?>T5<ycyH!^=co;vruybv2fATO8w!*gSu+INM!Px6Ru~RHt0s(LG(XqO?)D9@Yc_+ajsB!P<-h@NPkjaNaIkRX@=&3%Tn7q4?@?W}i5$?XdE$N?3Tcd+-S6amx`Ss+sjE%{fYQkd)TWR9(XqP7>X+Z&7881u<T=6I4Gn?L2=VVl7>o)eAAMTO?${Ja6~i(frgB@RFME?gv;X>=t;O$9wcSVJJN`v0EeD+C3X-lKCRfH<}yL9kQXd+jhtJUjZf<7p!<jt>luA3L}--EX_UXHa!NJ6lpuUoe*^_1ui24Z^qjvO%xgFPVvEhxKD<Tx(mclI9pM%WGBw_ok=R4s6U;|iZ>LUpRKVn43fBX#X=t8>&c{H1XPaxeV^cExxvoi5w*N&*SA;fIS1q!z^`%X*%?EeuC-5oxVl}iA~LGN=4oC0q(J>bBtS13S_ddTXDzdDEpZ|`F&;>Qd2f>a(AU6zzzIGB<85YcV0vVoOBSMifu%rwT8y;zMrbm{ULOVv)g!7YdcmtoJi5+Kk11;?5X1oB%E_pnL28<Hywdrd)1B=+4<Kepi;@GEv#aYVUmsLglPH`0C;~E3y~MeU{3s$TpAuVR6cNN;{>iYZRmR#tKhezT8$Hiq4$jsT3uUBZs=qh~EGf<svaP_@1K6MGGni?<37LE(7<{#()FbKz%3U?FJzL>j^+0Q~^6_h!dN@zuDr5t%#JJ4iq+(U~AG(ypz-;6HZzz7uYy5%8N@fixyzwYyGM-sAB0{O{)qc1~yQXeCOBoZkU+IiuD!4Z%Q-FD3?zXz%^-kDJh!aR3scQ{I=bC^#YqyBR>S>1f;!Yj|Bj~8(R@E}CqLP*E*EP3H`k5P7nYV$ad3V^QLML7KjheKJ5kOBXg_N5W#XXjrczPx_k$yZqLa8@twaE#l8q!=D(BwyTJct{SF2~F^Ux^au3-Bs}`D9$q0mOfJLhvbbQKL*j94|@Sr3BL;SR)qeD$I?8*fz2SJ=b-&cq<~n@EwXwvW;}ePOw@Rm=*3{j>+}vSMVc`Y_#W$O(IW!`|(Y2=ejm3?~noLF8MMI10=*4X?A^+bL9sdQf`8*j=PmVTNOL$cM7Kx@$ETf;5Eq|#csfvvZNa1veAR4I}I1N@vnhbK9o=N_rP)^&~QHUPIN#>XRqn<#~)(aBN3IiA7ogY2#BIi92qLqKtgrpuJ&-)r8U)ol#xIiS@^!1EZhifXxsa;y#^eH?lGb*IGUNyb?>*r-hk-;cg5bwG#xBs=%gS!nV#0Q0JJ5fh$1nZ${A52Q%gDeV#@UaJrgZv>wV|`^eM;hL^LMEbCq5)%%m~)`T@=GW{M}Bm^`N6*q0|7ldcmuAmH2_VHgPE32>S$lZ}Q`q$b~iU>VVkq2S&ou4-J>{WBFEragD10(IDdHUTI~DZakVFjA3%u1bxTu`Zw*ot0n9?Ld|ylO>LGgqAi~Hbcz*aSVJxI3-#JZD8}rB&p9hUjjY|ep6Z@H7ktaV{ZpQM%Q}bBvxp6y3}U0;|{I$Y0~&Sd2<B=Sb^C@3cO~}ePDcTEucDXc+1g>A-o(v*Ff+kML}1c%Bkrr&lHg3E}uW3GMf2~0^ySTprA4%;AhEpY%0%QLhriZg{vA(Ef~aUYWqqSAPg$%a(ya{ia2-ip!Mqs$f=cOR3w15s0fgPp23Ak1FC}`Szyt0m{LBO3-fL!Ml8y8%fhsh;LH-Z*^_{{5TT$(y!Fa~82wiTk>d|y7@qh{?VvLUV`H!MQ2V1stQ((y4{VkK8>;{iyH)t)CcKr^zIB^aGp?a(r^c`>&8%VU`b%M^wvZV$SVM@7Rt<*1BA!D(Abvj)^=&ba{+_7TgQrhjivJd4#Ev8-hzz^I^Px=010Y!&u5QfE`n#tMRMm)*Zq~8}sN%78d>~B|mnQ~B>1+sdv7Z@bFIKS*NajBXLU5O4%KjhoGI?yadz1^_1Klq5R@EKp##+S<T`+=dNY%}41B?ZLm+5Mtyb_e>mQFB+&baYq*Cq|3g3GJ8MhuL*XxtFs2<aEBo92>Jv7yrG304(=wEP-E1mlwF&O$t#w>8>@Buise3Ra!Jn+{5#!dI`h-)lT;oIk-6OmSmNnbUNEX-W;z8cS+iJ61)uB|QA!Dh;(jV$7`%e=5(<fm_Wg5ODUI^eRs<a3TFg5?PQ}vR_?12?Jwfa}5q-Q+LfBVi8nDhz>Q@lVL;hTQWuNh1W3mxYlh5Gp@e5_|2fC&~MP#6UQC)ynMvNM_!%FDYYo8%B`JbjwevcwD3_YK2B;yWnL%7U}txN7u2v_!EF?EYJ8N}IwW5`w{swSZh^I6U;_GbKp0dpTU}zG9T@6M$Xb<@(EA=s40W^#=zW?Y*m}2!{3zx}W*ID816Tc2ehzIzFyR!fr7{yb=QL0j)sLYMmAASO{c=xLV)A}x8E1f-m_Se@wQ5rqL3K@9uoc)SF~R(g6x?5s{B0y^Sgl@>&Zah$vL#N02V1qY4}LzIh#=++^(@kS5<5L%ye?G{y;bgqVc6<mxuE=!kVL;-Amier7_<a%S1ZNM^eQX8fDzD;ow41Hpd1nmZ~#DSF-)icjrl{0DPoiLK3PD3o?FeI^4CGlstuu>{$2`U;l-~8cp;FswdKJeP*tQfQwW%?Dkz`~w$GraR!PxfNbU6J2j_yd4$E$5IbgY>@{6k%Xf0A|`);v1rnxuGQRWZ^J<|bY3>^!OEoaf+J|Y9yq{iH<vO&g_u1b%;jTS$ByqPD4cFMeo>9Yicbd0sSHd-IfvJY|Buf_1dWO7N-&rZ`m-<&G|E(~!D<Hv!>);&)HFH-3^s2ZAkG5R;MgGlsqq9I;!vdoB}zmKc`OZ>SpVJRgfgI47Ji1QR+BTg49lu)Kw&r4hq=9j#9=0y6^h6UxI+bbSB)!1#J{o<nj#-IpmiYA;HLSe+&Pz9~Wo#qUF9K3dr+2|vrl{L548E@gbg|TsKE};|EZto{Od>>6-S{s^<2BC)+QzuCD;T39xWT6Jcm~^ROvxPP~rB=VKK#wE)t}B1E1cU~}wI(2THD2J|1nPixSyaM~bjTNkO{CxyH+}_Uwiu9kCD=+3jaEyzT#SJ~4}KE2ufkOmtZGyV`r*rEf3kI1iF@!Veja^Agfs*j?df^zU8abAxzvYR!J0l4*X*<=s<pb^60toK=S55%AsChr0{@#h`i!kXJ_f4Cr9~s3Xe>%0{+8SY11bFF%e<O$=FUsH%7}OX0<`%ILrtdS)!B}Iul&FWa^~XYX|!}(p&31xYb95>(5RyUJ_6Jb6KBcbs(BILq(~JfmTWn5Pib)w6m+wGBkMD0aM+lqa#cA*=-d1W2Rd4i;QNx9&+RYn_Tv9ciOep}1gp^sHg!4-opVtS{GONPGjaab&)OOAeWcNe{w)3PT}dk4c+j^64>0fAA5|H?FLq{@)!Fwj0b&ep3#)pZ%R*h$bJdJFz6#7-2az8ZTh$@FIge>X(C_I&CrEi&`;R<c87V9`Pu#jm1EIy4!8adW>E+(?Q(c-M4}|K8E7EN@;svQ9RjXYdLXQ#+3k6&`Z_*`tqw9ebd3G3`bLYL$w{Twf#`7C#Q5gNk{bhC7I=V=Bb`SftIEIh>Ypl5WwOW!%D8;;FL+Z$A%_(OlW?@)Szh7+jlHpb&0G2*jr^-5??=r-@JAo{7a7YUmpk@^}SB~Y7X6d)HxWodLF$A<h%ERqE9SZn*bAjw;sdQB}@17Z(`DMCC<s(O+9><<R=e>XgQM}FzV!svouZn8vJ<bN~u(52_`NbYOKIOja8N|P^2r;(bSs<FN3k?z`hfI{>dPIo61hqIUEjc<1Gzh>dTJ`;J!8iyx&W(LU`7U1=n%2jc=qfXYCdsomP6uS4cf^C8$v|@2w$PB(yQ(^41UL+DcdbL>dn}Z75k+5w+9o%OeGptmkcTS+ZTVL`g2~3P42g@n-WT~+iuqQ>)wy3XmN|t%cQ=V{Zk%Qiw-~ERFB@hA?UI4i6Zq<q&Dr(D)jN;bR)tE&;#Ut8OFo~kk|1*SRpGZ?Oi5Zd6MqxC=SL|9Lgjpim=V#)O(Qsw2eMc4ls!A_QxoBPC`uJ!7SA@zEWhMDmJFeIzTVXfAyX;s_u88D!h%M+_5TZqgn!<E1V6}{8NE1aJ5awnovAEKPzM7u80<Q#m;HO(3`FSzTH3jhRuj7|@Q&7Cq?SU-p%f*~!x@qjp(wZ^bhWmo>%*|Xw;y*KaIie-w0Vz)n%f|#dq`DOY>Df6qo(hV83<Y#aw2=?P3G+@0i!onm{*kU^kxW-G53)RbJg_yIE(;~a%JA~p%vo{SLS6hkf?Pm<7qfeD8)>YYN-Br@DwgI$8ke1cl%bSt-_vt!fA|Gm>eO;=oV9=;7fNoCWJ1~0nWIdB}hZApJ9@^u0VlPGV;YDD%)@wlTRrxmZ*S!1u>W%ohr&Z>jkhzz%yu3jX%j2%Jm&ehW^vSlR07mCC$dhDTo3tLbYSsx9^pIj;yf5DAHv>lf!6#R+ZJxETUs^pS_@CB*Q=O+F@}c#g#u5{S6~n1ReqhQDS>*ZNWwdH!z?E>aP*=#OWP)arPEKekON%LY24z3QY%-_(N67VwgqQf?bq!h`!=3#SUEH+{re(8A_tYfso6ZlFD$vO9y28XrbqJjRwPmL|Hiim~56rvm(IQ#X;u*|7(F9s5v)4PmpN?BLrOK0cv^`Fel&`XFA9pjAUuM6A$+p!gFqIe0qbFGNmL_sk{4ofj<Oej1(Ch0{jA@0-gf$npqOxl{lRY4cpV)2qCh#I4);4u|kxtwfXjwaj1`DLsJ`)%mFEA9gk$>DE*mSCL-%AEmbx(^`UR<*$&5%Dz2G&S;=eSKqF+V!84=|3?FaAGsCVvQZ*Ex<VefAZq0x1RU-#?k}D=+BqrgJGw?6v;TfC6nmW^|rzn}0%o3jQXgaG!A=EHyN|janMv@uLskQQz%b^sgrbMtFZN^2PONWu9Q7f;itPo*cJeIX}O!y|3;{gvwsyOUNxpdlRd3Q)fr@WfsD%!LUMvX=_>Wn7^DUst<)T+x!I(QPSiibr;-~mo&Gc(dI>@dRzQMr7YH{Hfz-9sj>S5$>Rc1dbK#A$<SNP?y;2PI}P2kBU^eD7Jm+D%m5i<?OqFK;!cu+(bQ$%7miARvLVoF{saVwhC5jC|+xFCkJ*w3S7Qc&%o`n@s)EjV>j7<u$=U-~kMq6T=7}DXRl_DAJ;k?-;YA61~wfJL3~dd~EMD7nMYdc}OvIWFMm=y<a3$<B5|0-pZj&;*(i*vGm1FOhwA>T_R&kbjgtFr!ifGW~p;cdm=-2;fhQQ3)k8nBArR)F;5mj#^xjzn_?);3kptfVYP^B+R=x6=JDHImzkz)(Nf>P*Qq7()P9_=)?#)bLx(~Xa6mK35S`4)`1a*66HgO-eL;Emmgp8MPE?Z2+~XR(kQFIaV|c;9F#Urtl+Z*>wk&-X>C3ogE}feAg6N@&j;UrDZ6f3BVdF}PWr`l*3RXFzDq0=NumP6L=W}4#pr@)|#D`uOp(H1V8L7p4s_HlbGWEA69xu-*v_dop@kpjb4jXQpL%mxg9-;yWM4+o61@(&=6aks511D(t5S<``37&)l93TS=Ab`RICQtwi5wH+}3<%Ir0R&LcK!QVsh7vq{Fq4o$bp=qtWRL<6E~p41IDjz13M>@B1k?b>;Vl@43xps53_OI;fdmH#po5aY0UNXiXhR7wXs93n*kFSOAqNUHGj7>LyH3S2(W)NWDN`Mi+Be0wO0~=$<S?#x9$F-7RLUh;O1ksy@8LN#<mr|P(LZk~>S?+7KG_k*$V3=inHfjXX{W~D;=C(L-Lgm4k0Wh}PbA6Jzsfg#DUlC}=)v8KhNp*fq{bxD$Q>!w%s1xSt+Dnt%^k0xa^_B57wY+N2cb&I%o28Y%Jd|&j^*fm>9&0`4irvi#z{omHj^<-MkH=cCbcc@FX>t{$wKsHa^lF+bW+8la48#u2)V78QVr=>=KgO%mnsv5n;E{P1wEQuiI_4I!OE#jT)sM0<z;M=JwKz2d9)!8m1;_)S?3jzHz8y9QYqRTgAiw=_?a0YP8gn+ahAF%wtbz5a=L1k>-kLLwLLUb55vfiMrdA#M189eT_LMuycUH{<$Pv!A(qG_Aw4HN3~E%>`#LSSS}~03wZ`Yf_@Uh`a;0eglI@#@X37(CBqlDE3s1pu{rY?-qhO$`R33(3BC59bp?Q>-c!Y>m(gzzQV(A)+%*fBy5;7)3=_otmN^(x(g~@e47!DMKC}fW|O5Ah!i?GWQNg~E}ucBEz)fAtJ(YRi}=H)0wI6(&r)w)8sa-0GutXL~buPMoql5B!9XUwp`fnG@@^UES<X7#+ur)3|Z2kAeNcaT*lMKvNOT8a3E&@-pJ72=^SN>@<oVJp+dD4A9{6!O_xu3z3VsU?rtVj5e@!adlTiI9R+>&evTX%*M8SJas-X1inW6dC9tpD5Q8y;Llhay4gE&rr%lBt_x|i8VnUht)_HeTCFb55k31%|DqGwCeYp{86PIRJtQ^=0g|C*m8>HdYq6%T&+)6kY}E$x+T)+OzCBZQCNkf<WKv|%deHG6zZ%TS_L2o^*E&y$=}n6#x~8oD2d!t6QkpTp*D>!)8sYN(3nKyOT{c^x89+dUPUu9rl`nd%3)WjUY<O`p~Ts_%DR=uM0%n{O(sV-WyzH8acf4%m!goxi2IsCrq%fj`4Cm@<tr6YiKHoc9+{Mu-7%=jles4&v<z7z6H@0xrMOfwt+pEy%P6K%<$4%q*rF-fJC910<~hx2>r_cN_Dnx{&E+wEM(kl7^Ptfv_oHH+={TW~&7f)Z()raTYS;CdBjziXk%+1j&q$R$>P)fWr=ur-oodP_+atx1^%?y$ZtRM1W<6`0%?>HfebtrbbAp1waZZc~gG8@+H>@A85u$5VLLnKEx~U2osydva#;JEX_1iQ#tkaT}$6+-+q*0C%@lIKNWMEX+`9wabHB*LWh!hcd(OmgV*w023JOiipAyO+c8RZ)qR;S9N$3mB9Vn&?wrH99Hxhw>UnBn$f5Q+3MWg+c+=|UG>5frIn2x+=mPvI)l<`vPedP+W7`Ibzbj7uMhRwdzjqTo12gpHz`Q|p}iwSMvL$={S$)2S(m8A?UAafBNgJxKl-PuD7>WGZv%I7FVbX4@^oUnYvHZF{lr93c~&Vmz3^l$Gm?@#~hkeUoOSRuqY7I*W*tuBcK)B$1-7Tw%wgE^^mrit4iwxu@+Kt)fCRlj11!;wS>Sq`l~2{btBBpIbyGW92d}r1l{5K#~w`n<>sCn<Sh$3Q34rGF2Xnfw8}>n3CxAY+UY$hws|4r-dwa$dBVG8E7H9Lz^kYrM5DE5lQJLQF!I)+@y*ZPgNF{k;Wi=*X|veO}VC!hJ>#vf~0e{vvWB8tgHVLB=maOMRu@d9%2@!{gv?^T!}l_4D(KXs168FKm!n<fCyNi0}fEY1Q=RDLIxEo2nO%N0HO#$^H8B7>L-8!0<KVk3k_^wXlQVl;Lw2*(hm_14V1b227yj_B3%C|L9ZzR<d%aEpn!vhhUf$gXig6;@B@YMOHmTfU_<}UgWLm0!-Uc(a1JGSw3~<yNvu#z%toM%hZ9@vyB!|4Lp10R4Hrs7#bE@8I&dmzZ~zcM009IEt`ulcf>tO*2`o7L9*_qgGynmdV4;Cw3>omif`Jf-fe<KE00I*#Sa1Nq!v-I$>JJnqnvTDCkf>210~!Ml93fN$dyp`Jh}H=WCb)3HC#}74mcaxUs4<_CA*0}MS-=J{VQd43pM(ty_)I>j@Sp(*8Xhzd00uO;prOHy6#V#j)W?MoDkD%3!NGxng%OAjQK3SGmjrMCK!XP&ln)iQevkqH5WpyCxB$Wi6<Pp7Lsh5%LIMcj;NXA(0UCU$uwiH(EoNhxv=tItg}f|)Api^)vw<j7gfx&35@@V1I5<p$h7UMg_<#o*I9zBDfdml@gN71JXb?fELBa`Qg9`D`z<M7hv>!B(4<LvJiwJ#Scn)VZ%pniMz=8t@-X1ogD!{<OK^z`PXpnGd!vqTyLa=bb!v_{7OacceEI9CHVBv!hNSF}yaDk}<;xGr30}mhA6vDE@?a=e90|OjJuz(SaU<4h^VGb4=CPW4obZ|ik4giR^LIoHsbBZZZ0u)HV!v!OBz`+I{=s*Mz(CT1_gW6y`@D7**9$2UchlxN22f3hvGSDX;E?nq<!2%0#n7S-=2j@{zVX|~T!`AR+^(AYA#2f{gjge9LRpac<Et2xQqO56F8NXxbH>&<)6WLsq@oJ5)*{;*vmH47(JS+X4X_}tsGLCABGI4fDhMP(zvbgjOdS_bGpnfC9D#Cv}tPTt%y~xKO%QFl*tt$NV;fjy@Zt9VurHXh$M)53A)y%x=$B2ryzg$(Sh~-3P?6iDjj7iMJI4h$pY0XHq8>P&dk~qIQ|9UEpU*sFr{b6as?Yg?c!gXdYLpLOEW$IHR(%(PHd#S3N<f|C2A!CuEwH&pnkzyrY^&kurvOL(<$cad`P3jE>y6WUp>#4=~r47k&-uiTkLbM_YuCr5ljc%sqQ&JbpBQZRceZR1U!FtGysh_H)nDZl|dTZPn6M0BNV^<7QMUrfY+s{x>dqjGw)z{_qlT?-6s00s<YNr7L15^PJ76?irfoYzmNyQk$2UJ0b6(5-hr=c-87zImlJj5_GWElh?5C8%I0#!2)^Dwi+`xOV3cFc<k;Zb2=K4G9C?!z%#O(%BKvcMU3Zy@2#E(=WfYAjeJfENaadBy7vjB1jgB|0vbo~)n8ay4#ou471{vbt;c4~6N)ar%`>nxVwcBoz3W=0ta_Gj%eHv8uxcnB~BF&fYh>maG$+2L<fcY+up3p}@0l9B)r^J_Z|U7n|b2IaYrlmO^P}ki$mzzuLApV$8sGv%PVSHwKuo?^2>k%rYvZ9W<mxn=?iL$wUqoPKL*%_uZa{89zTFdS9g3>JPY#*^kS(0ZW*Hmzfnb^z2*0FckX8bQs+oPv@BF)VQHWQb6U3Z(V#R(X+CM`sA=?0ri98nlpgoc-eyUM2th<|BWMYDJ?RIg<c4*fzEK$GJIc0AN+4&*$qbQqQJ9{D36skFU9ie{2p90O2;qTfQFOGQW=8{fW>e#h14|cM}#Z=!R5=sCxo&dx$v@gR;4ZB`}+<CLv4Kr>J%bhP^7W0$@&;#hLb{cPZ_`J%i#HK?HT#@!omE)og5g#E5gAxljMwcLgF7}r7;$?DG%t7)ecQot|h9xJCc>K#_t<KX`%dq69A6Dx0cYRFl?OHwQRKxq($Jh0KFlqf&?L6cO-kAmCmY8J*}dJe?KmT@a$h#l_J}c!!}4}x?%?8v%{()7HlYX41!$mmTIsH8#PYa91%z-ZGhD@Kd9R2&6@!+FWBWA$OYZx2*AxrPvo3RR~n3eJ{5gEv^RdhQZKSa?w2Gw{ui$YF}Zw?)H&tHo+18RiS*{p#zzxj1ic&$lL8^TDs;bVoaN3;p9)ELnLudy>B2B%vYsm^@nX~<ej7=QkiSkN-P76K41xG~gQl1a!xLtgSuAbyb{(2xxRL!Ac62CDY^dSxYMjc|odg_r661>QjMX1uHs?eFC5AuW7#`N83rGwZTl)S|jzYfhHuNU8p=w5qnrBU5)@!#FGgi4w;4;9l<8>)x*XZeI>YDn%E8%)MB*AenfM6SvBq-wHxZ)uc309-pN`&zr?Jl)?mN4tAsqvMxqvVd)K!aM5F*0Bg79(jrOq#dAaE?W>&XVucqU<8V$SX&1vb#r_S5SJJ3!EV({S<tKFg_du6{bSLIPzayfCd<X2(-l4Cv8_!NV_LVw;pOao*d+#3t$+-;gAUr7_HJxYED3QOyHwuzrS}!OYnL|$<*TCxyjA`W1?6n++^d;s|BgyI(m7YUl5t8gwlwfZGh_mrVyxrDRPV^Bb5nw<*yr}_OeB4qveMzbqYf%#4pI#J2uwMt%KkpLmaw@2LuFzU_zm&3BQJ+MM=4AuGP<h8?m-DJ;yUheoy8pKczcph@HNIL}WyfEqyjyAt#wyVv+V;0c1};#_v5kqogyD!LksV5+sf}S|&5U7i@jWDxvlJutyD}5OXVu$+ECvFO96HWXqBiy9n(6!hO=s?r@|!QAt6Xh=8m1F=+hm^PG;qf8>y#5!_fCm9gxIH6}OZtZrHKDzl4t^sQay)e<k<(2pS|v#BL-<nyQ(W^aTK8X{bY*E5E?ueOB;r0QpE<ixe(@=Dz?Op6jT0^l-7MTiR?;GJLcJRV{-9+WpU%yC03e&eYQ>V)wEV#OVd>kkn|hFAI)lh&d8!~pyw$0e2=jnI^AC7pBf-@oab@J(SlS;At3eretvRpx7rH{1<syVRJjaz!ugQ6yz9&f?{?D9DWI2{TtVjZVzW2RWvbQKBiO6t3Y0MBbokY)&VYjDmjx$$#LI^7BI|7<NgRJUnwfLHIvPY)+Bl3C_77iyyI*x`1*aq2rXsO(Z5}wIdO&Wq?_sJILHGQlh5ntwuEv=)spqB}S2CGhUM7m;?E`lQXkxkORYY?E7lxBkA+N&O?$b;GD#0H|5cbkS>RY1%Og^{h9VesW6&;um>)dGtZd&rtPd=AnWN5s%f$<v9}V$b$K1#HdIhyPNa85ClI2;r-oQVO}2VDnUFly=PPz1AX)>e+BDHPxPq`#j6G%5xNGxz1Fng<+cd_yoY0yrRxBx+FPr1Ak4ueg4H4g`ZCjj;P5A)rw{-KI7#9y!Yx`=w^0iI3Bw>0Q{*AfrvEE#}9fHk}|9D)&+F}`5o6;bPg^|iy2_p`V9;gdp!Ei-+bT95Yo1$!}$)F^}S$C_vUbqQ8m)eWmsgtj-#awmD;vdR`wU^yZquFi){OoreI$`I?ctsd1KQW2fwF<U7w~&`o%ZFk&C}lBPPQVf4Ir>-!8~=N(FNP`*GICsuHXZ7q)%;U-C}5m;=VmRJqn}2g<gMRfC$P7?mU7jc$(z^AnwJyeLU2!=UABqm=AscZfafGr;$>W59WU-@NHn<3VJ5#_ws@<!{he=qq588_y4746f;QgYdLzpUqwvMtEn3jzw@co)YK3Ew9^j&yVTy}+!y5gf;8otD==C6GvTD{TX51#Iftq7TrVIIEm~@3)pU-EGT7`I$fVe}ZhGrRFqj{E6`yMM-$)?`s`bNh`ZRcpni_O7qFp%Jr$qyZPJL-{oE=c4-ie#t*7aLWFCXCLP4WFcX7iA3(Q+vZe-vS}m-->c~h(tOhc_IZZ8DEF5C&zKGN$6yrn0X}PL*vWQnt>!R1|r?eTm3$6Z`{M<_KBhylsST(J16yMVRISgF+G4N$ZL^!PD)ueu4rrgGIhag-dO8Ff=Hns0#7Zd8-X;v#UJd)ujg_jILv^cQoJHB2ebjkri-S-$p+w^JrbfHvD_&$000gM3?H3%@!OrMgCzsF9OI;6OMbEuywpVgf)NL>mZc1^j9cU6m~4bTGvfG$N&`p=dh_W7Qrcyw3R9_5<}>EmytBupKo)o&jItedrWc^8enaD0c|ffU_C|HF10d*Z#DZQT>SFM)4#1|=n`hTuOG=oXVx8-3Bn0azyHLBQzwRRdEZJY_t67T~go--Dj)z6*fi4L<Cbkw{l*{Dha&Y9~m!FMh>VMV1Xu(;Ag#0Z7yft*^I#^};8jeYpqBZKRGw89zlwkBzj7YXPp;YfpGeX5ZQ^0^iTi}BE-h_&Zt~vy2xzJNz%K`S*x`h1*;lNLFmccb$t580N03nMABhRIMz_yK{g+ba>SU~>hIt;_*pQ$xqCIa(VVJV$Ch?XfUH0^h#M9hELOUaZfLh45zGC>0!NdvwN_fd7(7_nC^-p5nkwuw-jGcz&kOAf}tcFWC=3wHODht1tuft9&Ql!OPidJjo<7fwX!U?>qFX2;AIlRb#=kOaN&^{ap}AGH+EEvk@mUA;NIeT~B8SlbW`uCkN{kfAg2W%01uY0H#eQ(hwrWyA&I7Sr5U)-8Oo1a?}gN1#Lg*qG-X%R>tgztRL}5#6E4&jc~Wv^<NgaYY#P$JUTitz(0Yn|M-MZeZH{bWP}358!Qi33%qtxDgYP>3;EcA^DO!`){}fG4aKaX7_(fT%hEAEUOKb-TeqX5U<Gv`k84{E`kAKfBEio!+f61Dc~!&OPy{U&U#8uv<fh=;rSDZCR?%OEw_Ld=aJWh!Fj+G!MAHW<8+>=3TW;;@oCRlJIgGxB?h9PD)5ld9)w5LELpYjQ<8Yc{|p7kTkz>D|42t}Y8b!?L2TOX%{72_87w?Rv7`eXz^r7obF&eP=lhz9O$E~~&6W#;x{x2+xc^Fe*aaQL%1a^f+6G0s7aZ$30<!tIz3ot;iy?Jir33;7n%R;h*$U7#1vf>!h9i>g_U9fVKr(H`lVqQu=g>fnJHLBVPk`0TY-JU|1eMN>JWoZ(Yet-gQiJh&#5W3#jnBCIuQOU$3#mL}UFuUeg;tF4Ol0C$Rs;Peons3GAKrn?q8x{@i$-@K9{A0k#6Y$rmGy|i8vVsqkIs@NX!+@wTELlQQ)h;!!5H@3lm|%3>YcWSb@b1`f0!hvZQd%U=qfW%_pWEuhe4ml&3r|2jZ?9i`zZ#5zR-pAR~uNpeJ6@a$7myr#6^<Fa%tF_&qhOhmm$tPA*61MaSMe@W)cR^{K0C+-%Ch!7>}YJW{RMs6`idK13|r6ZCE#^*d)`*QAoF@h}HW6ZF~f@{DA(&v9!aV1sn`#Q(5ww!VfyN!&voRw<>A&+e!0E>)}eUO>;&nF>Bq{am?k|hHNDDOoc?ow6#Pl_cP_X0aW7MjDlFbufhiA1;vFwWgJy`cg0<g!y)qcJ~fH78}OnVZY>Wp^b2w{Fkld8Oe{H_An}k$EDo<ro?5pcOCa)a|3pBsU2v4366nHI5@(0x$HokPoEy38{hAN&W8rzTv(Sh=NT?k+-l~9>G?UCOQsd#Wc;*<<AaK*+Yph=mO@4Qf*V(Xu05XBy4ej5y<dt2hv>`dI0hb6!v^gOPKKL-y^FUuv$gn%Dk{Hh;VS|cpf4?*cA#P&YE=~lQa~lnjw1Qn*r|in>Tl+FJ4!8n9%FqckMnf3WW!*3@L{~QFR_{q5kkt?i%dxMI`ew9?zZFF(Zlr1P=cCEIP~fC$urDH@U?Z|?eQLgL0w{BmXi2$8aic*t8jElN=3kpfu2z<hjI9MtK;IHAfRHn1!(i@yyvR13UJM=00Kh-;ShBe&FDw{RzaFa%-#%nDFxF-f1k+7d61*c?>U*r1ow_oiSou3}ymOtvjHYmF)=!d`*+e{?D$?cS7Os0}uA0eR`PJ=knbx4}-mW~47n@Lzrwj{CT+y;HQ=uz!#e^4A2d2zH(XudSRFg)WRVS{kW!C&L+2}(?>6g0^|2zHUDRMf>DvQ*hVgEXiz3^zQye6Z+%y&?BT=n)beMyN3dpfgJo231lDgG_^WDB=z6j#Z6h$c#Oz0*<&=EQ1*Bx}Dci3;zn^Gf>tM&r8jlk-NmvFu<e$|98U&AGfrBj%{Z1%~&oy%{rX#Oh{xGVMw&oQSs1eNlLxUKrBiX)~vA!x(#Y8H%suF=ZX9oEgW)?5%Twb2(-4!>M!?H{A%(OzFtsTVnp+u5b|S3As6ifkKd>=@9Q|Cm5}`b&WUuCJYVUk)XG(*0GMg27b;3ql@3e{t9J5QP4n&y|_J8ch>{=?_1+mta$^<Zv8((S){UN*1W0OTligeM%?~m9*#l=U4-XA3WO0O#v9W7ryOQkp}KVn%alNjMrg~Yf{|9NTjLhsytif#wJoHIVdwL<5s?cgOPz?5-*r?aBkfX)LW2$nB`#l}XW<`;X-<t<ivNJ<8P4P>dAvQ|87AOoDPLWVzH#M0Irvlt4$-ie3qtx2(5vkiV<GUJtB_mK={Dw0C*}zzSu1pY(s2}gtWm?yrBTXmPi<gAiu0y5#ULA7)c4+ZWCL2zWPsAB@5O(Q9k`+GI6tY2HC6tvZ<*PhE#)yPYXf%AKY{6sR)|JQO(Urnw|A7#$5I3k-xV%%32->Fp|iIlIDz>t!*YULY0r5{Ty)cwhvk}7K5KEUMqx3dm@tASV6A5jWym~wM~$fayor{K`PiSM=Pn+|4mvw2*?A!7@`*&YYG%yRSv7l5Z@+2cK&)|)gOM3bJ!>0BfU6)@H@7sihwmc<<4OEcjWj*QAAOr)naFBH?@KQt=@{)YHfi@s$fZYxv<pa2R$r-I^|dCJ!mDa@Gry@(rU!ThX!^61+gc4G8I22Kp~mmsqE;mw3jF%wGab_J7AU=EygUlRbOm-ZFhl$i#y7p<Z9@ocF0xL_5P(ovLOVxJc$vO*@`)CNUE1SdXH+-6^eLDcAJ+O)>wye!PILNnbudMBCzg>d-{WkBRSFgr><=DF%Vh=CH+2$5esxCQ*xEx(KpR$|OK$H5Jxm_g7X?ENbi9Kj?V|2;KN4cRKdPhS`v{$+Pv-N_aKnP3XDt!R49gGe2n}U%Qdk`buYw3|`(;tiu@1xa=Ce@dOV#+PJNnsdtjRuIR7f0RD3q07Lf(t>zoes}k|K9NR3u8(gc9}a!RCc<5L+~87tA99Dq!gAcuQEmHjyb(X98W@EQMBcVMKXdc{$0|5L}5~9Gcbl1jhlc6w05!rQ8d0oUJTL)gejA`9)$xGU)!%O*D4*|Fpmpdj+BWlLU}JP_<8C={tV0Q@?MR<nvQF>;wLQ><)sT9)F9{FbV*q8R`6(Nv?*tMIdAv7a|B`7t}*%@dDEJNdM%9r8V>-5a$fnM69!~)6nK7%VWku5l?arx{m}>5CHPyCCKyRY+L*B)b&QzlFEW0-U1BqYr8%P`Ot~wi~<P6{1jv%&Hw{sma046kakZL<w%(Zh325)5Ma!vld1qNz+(Uo(YcEyepWA=JyTm&I;Y~r4X@F<G<Z1)Npm$r0V+vj$0o;E)HI2drN(`{I%X(?R-)$r4zDPGFXcQJ+yeyZl(XW|KC-*yx1bEi9^h^(b?r#K?q8D3b&PcWxPJ*FR=#LlKn6&R(~bP{0T%T}FM<%SJuT(Mb`9j#wuH&p*dQkvm<=(h*~Uzi6|PJ4BsSyAJ!C6hZK^?&e%Z;Ru#Ec<KCxhksvLFbS-d&}z#K~zn~NY|60-&1VT3efc&zeP`wi`CWLzhDQE1-3Kw!Q6QC;!;KObN`F}uVNuLHkAb2k+G7ZX$+j29FG4M~6fiI5Y*Bi_ZLX{0hg<2J=`$>i~(f(ooBs4swj>@lah%P`oJW$?~n*8hM5v>pc^mi8CDAlQi)B>(|y6j{71VhMjMZc9^5fMHi~@UCtcJK4AAw`0IZ=_+h;-an~ql#73BNK2Pl{<?s<{VZ80bt)%AH+JfM#35RAT<7qJpCH^966qqlos^8^<LMLx`CBJR&;xORRC<E=dLY%9i-CGOlGUp{mdLltkHRoWhFb#lQcYP`Bxb%KrC(_hHZg{kDSGp@Ef83WCg6HE__M1A#3)ePi!Ks)@f<X1qCT8H3T^gzKRNB`q9iKE1T5@lY%mtTFbbk?P}HOE&^_762fs9s4(>3t#D!XocX2vUvcCfL5Wmyy0+$tfx>a8^a}5rPi+Kl;k>OXPs83RllAF<3>3$81GgM%5S}gKdEQ;eTwMafXgQ<`K{3?3^qxHm<i%+1UlNY|Xvw(eyON1_3G?8E`UsXR)6ty8iduhk)PYzx+W)1KshDkJ_j+z4j=Vs=$EROoMNyr1z0Ays{2BO;UB{ZgnAh7k6j@|IoJ}phJPh;-1dT9?FpUs^HGd~ImMp!X71iD>$UfOSZ1y8y-pNryRS)h4BFh^g5pLcrNDi_O0#b!F|2mc;eFnpS9mKScY9gU9Lr{jub6W+ZF;)Yj0pCi8wwC2)BKY)?9*w?)U+Nle_hXJfzJ<xFQ29<!y2#DiTslxK3dYO=F0fMi)sw`Qr>Wj?pTQ~<GYsg~GY7(o&1+7L~{#3b;=U!7qoCg|lll`-6kn&L{>@8BJ+C?Xjvf6%-GBwVdE}5UU!ydl<kp)`l+qXIV0<psHYI^<RJhnHIcw+YOFStKEL{KFp`zSV+^6M#X_Hhd=2Y@siwAzsR7U5I(as3u71Gs)nT~08n#n&J4ZX?tT`XIIP#)!=B)9h;~w4>L{bfuX2^ZKpqOPAH`e6o*aRu_K8k)$UtA<@mWz)pTb)#AJ<VUzb$Vcl`GboiNAwkSw}iUwe^gAhI3?6Wx~tf`_+5&4L5jdbM_Pfr24S$z}{0>(xYL3ImSqMLtcfM$WJL}i5d&olj6x)*I!8b8PVWY1?*xJpnEaNUIB_1~Bih%hJ3oMW1h&mT~E_!E(}Xbl<JJkIoE<QB4s#W3vG@lZ<`G3C-OFrFk=v8;=hf`s4L3g3dA-Mtv<7h3`u?viBRH6vuulwmK-lfvD7L@RjnFqqWLxeS?($|pUN-aA=jaJw`uhL==V0yxOLZKR5nx*woQTW3-$qQj(vG0U!3ejJw$lc8G`va#*<=~ITSxE&?aPc^jq>rq7Q^Jqc0X>3Imwt#V+>J9&YAK0LRozWuw&-eg`4H)2-%oURKo%hW!Apv}33xH{<_5mD?)|h(?4YghbSmz**7<=}7{wd)_?s@9FfLbBTi8de*OL#4r%F7n|?^{CTyoLjQsjG1>3?osZQ{&_aX*W^~`b<d>uO_lSCxsdb#vex{%Z490S5axTPSO9TAJ7+JPNB(8hd%Ag{JD#eV6s|m5H8Noa4oEdala8&Y_#AS@6jze;s2GN8Nn!cF0D3hQ79ymJxYbmR3I;k*@(3<EyI*7tZ$(ah7jA4j39mG)!k7SM!zb`;t29#g6t$j@M-T??-oc5o6$mGqEKMND>Sd9u%%+SBDxw3qUNFhE6(rT{DVJCg7lJffH<N2PLuV(1jjoc#L)a<d@{8M(=78Y8K@@}gg>;>G7LqdjGdK`(DzBy;`dX0)}513wFP4}_1=)fz4`s%!9OIJ13RYu2)xH^c^-3d*OxY~<q;HFe59alqM(VB`5=^FY`_?rEiba1viDuA+}Mz*X!zb<q-2EV@tXVi4HZCn7SCIPe{d)C?`#HE(Abt2*(>cqe;O9mI}Q}*u?lkkRyx3aP3JA+H9xXb0c0OKS8gy2r&|Q_OKT<;EnK;a!^Zl14p^jehdz|R;m^9ha~ypuz7k!%S2hJYnrFFZ=@^WxG2y}>0mnUVDS&iWj(rBTcdX@K)V*#n=@)xe4G<UskAJ7L;L-ayj{*sZ<MpG71=jNN9rLx2U*lHhwOsZB?e}k&V+CrmUitVtM>;rLdRBX>fXvWw+=GQm5Qbt1f)8!G7lb76^^-ubj$B5<i&;j^t3k*>0rtzj1|x(KeYztcu;-^dP;BJY4S{aHuK-Nc;`%e463BIEU`gfFHU)>`^+B45fVbHJ55lrQ_!k^RsT2MIbXTgqR3O8$(ec9Ik#D|nT!zZ*T4zih2%Z8zs&QW^1*$h^KvytzcOS4v2jfJ1a-b?t-M*V=D2z{^V#=gMS1L`B6owYgg+=d|HeRytX9s_xSvcBMJp87y|Evb<uz|6}oTGXGlyFmxG6F?dK-$2})I-#|I1X|YOeHMcCB>Gf;aC3hf|g)lyTr4@{FD`RP+pW4$1Iktch8Iq^!s{jHz<N3F|qY69oB^{ZWls17*t$s1XP!-2^P*T6W4n+g<1i?D}x=btmQWW{(bqe2X~o6f5>!gD{n|$0Jw;Z9!sz9wFAH8y<t@+>+^3hF95r9piIFs!IGCzLCFY2jl#$fZun!vDj^&u)QKX23BQEaE+?g4kXmoll6a_O36l<(hzvV#OTf732%c}EPhx6sw=7v?zzx8=RYa1n$3vg5G91cLVy(W?t-U<JAl;+ABb^dIt^fy9qC-5GoOD$+-SJ~*Gz`()eZ4wj0uZ%hPpW9&kWDlU7o)zT8==sdjvw8i6H;2M=v7)>rd`Cpp={FsT+P8>M5s1TR;JN)?=%M(0h6aTzi2YuJ51T%41@nALWPhmG>epd!9Ha*?@H1^ITpwxPUN|B#1Af{f{lS4MAl@MTPcgxJBo2IYS<aXovP3TN3x$}G?JFwjX+v$w5ZE)#=p@NGFaq_b&yGL!E&>HQS?`kwR_y=X!!9YmG-M5Kggfn!2V0itvX*sv<F9{Fvvj@-4ms4mc;&EF@T7}Q)xM1VQrJ&>CE`g6F?e3n?J!}c+4+eJP;<7?SH0W{!;y<8t`UPeQ#2_gafFY3K|Cv54Av~-zAF~WiO>gG=ExRO+jlVYncp>O>n;haR{_N!e|s=1*^=~QV@64f<sJc`dC0famVTZ_Sx<fAg-Y`zx%E9wI>I-=+zYv+`))qJ4vsCw^%^A{^c#7S>LiTlbv*Ka&6C_Nl9CjtAnbAV5H&Sj$tHuNu<kaB<>h2Mt>Y5^%?CZ6pdGc>LfW*X#`)ZDTQbYU9Cb>m&eU)+Z`dvln?F@F$9j0QY0_*XmIs`4rg^gLordExX@2QZ$8b?S0B;H<b=c9dTGw$NK^qKl+y%?<9F6!JvqHLl`c~}qpD%Kc0Uv}(ioc5)?m50BoADQP@<(RDs>+DA4S38|M1li@@D}8T^2k#=|v5SLm*-gI*c#<PwA+WUltJuWP;`HGx3}qYWK-B%!xiwJ^u94TpqZA9v4v;m>Y>$-taZHKzhg_{jCF_qoX}5b>6sgBZZ+8`WXe%O`&Xtcp6U;ZXMt|1hD8-#0123@bexV5Xm*Lwcb;^ZD>%ss5l=XE=VbdVC64b_mAG!z1Ff7NJ=H3ww7znEqC9*j5=sU|ImDrHR0xp%=7hXOF$fOf%i;aV$ft^BfowoT+505G>V>28xZ7Xv|;1aMepomAhtU#*U-Qr&HW|w-euqzQFI&B$aJ4{f(jq-Vzat6v+X{kaQgQZxUWp2XFx@G^|GA-)g4%a|B8s?sM>$Nu>ou|0N;mbu$MZ>X-Wu|$<mHQ4PAIQoq;t2PPJ7Yfxrff&bP}}95Ee;D5aCa(Wdh;(_VKpEk`@EzHi>l`*tb3QW~3VzN>BX@XtV?w6{XbJS<+OA7?Mr1BA8-_^{;e&x5s+Az8gcy!n?ZmC#9hN^*qP6>{Wn=dXR8_*rWSe+?3pu;H79#0o^D%}K1!f@c|*K@j#`h#Z(Jcr^wmM{O8v5%|mkSnZ0Ua-Md`O~i?)YTkBsgzR5yS@yrH0M`%>FfRd5CQ~u#Kq#LG>+6d}ow=$c#<n{)BS=#5CXSD3b+J9O7k-7mbXhrMHr1g%=uk7T>IK3gRhVX*DpS?ziy*8@q0*(Iay)zLq0`pmV+BFx`u#Z*i_|$RZ_p0xJuoX1po?Pj;X=<cEwl72YKPCzIF20kVv%^4{RsSl&s@cUlj+*5;?Fb}*LZPLX1{(0c6MSpeV1a0lygt{CUibwZmtVY|DgaC8QBJcSkz{>(+q0RUK2#iC=ztDckA^bDq|lfP{CzrB+N8bUWJB}imPu1I?^6uR~4!>`c~7_n(l1v^yPpJaB}uPnSH}0;8<@%wbOAn9t^TKGd&&%EwhdZL;0z=e*7HjA1X((R!(09ewv&6Yo)j28;M?`^(q03Y`1^uwis0e<&X3O)Y|lcps4fhaHqt-t*?*W=E27dMZL$u-9?y}J@R}3QB#id`8D7pg*Or84fL7O0L6@Zlol0)GKhKsk<Wk8N!;9Ba%Z3`-hc|tZ}I|dNiz3#0Eh;eqS$?!bkYF{7n!i7(CXQuu>#<U{+R`+IDWYff|$~|Aw`r*zF(&(JC9g+fq(%k89&o6ui7EAh&3(1NFxT!HdeBkZUxGe@QVVa&A?7OjoVSzaFBvHGbX<zI#&?~;H5dpF7Vb)zO6j!B2a8I@5FZf9a!^Hk1V|+h23`@n~sugoXpr$PNTls-8l}#%NMWecT5-nD+%~#0DhY2$KpOjU}B@s0yKb=jm^xwvsGF^ywauxf=>Q%l~5>JS+fVhtH@xF1niGLuZb*RHC82)kv(X1E>Okr_)5PoSTn}rdIMo9N^UIi_Fwty*BogJu?rM9-eX+UTz%=RD_J7Tb=&-r*NKPBcQO|CtT=E}3RN~3KX6M~;z3Mxgzx>=aNeaH!bylqmZw>wiZUv_wNh5VZOG+(z^+5x82F!+9TbkK)7?inE%1Wov;+`!@6=n9uaCz6?yU5Gs~7s(^JPh^b{<kAVed44*@ty&Y*6SV3wP=;)Gew4+kESL_xn{5XEG;*1}M#DP~~4!-xnAk%7)rI<ef1I0MhZAajWRRfD#>TcFW7c_l+%9kprP~H?c`r#{_)4JAu4)0!`~79^J;bWzPQ4C>76mXYVoj>E38_Z!%igdQhahqxua_!Wqex#Nm+i8cLbj2!X)=LARX&p-1uJ+EGMXR^7-FrqQznZ-Bdrt<{^lfOF1dU4$z8{v@)R<UrBU2`7=OE*NflvLYIh{G8bXNJ1l)3NtzR>nmy?^PBh#f8NwsB%>O%k~s(3cU1ODJq7t)acDYYnbAA?9K}Pw<(=!1Z83uYd;gt!cr1HXdc&&*{42REx%LI<G)(|%i2xILW^~JN|Nb$zPV*#JRVPEt(G5p-=qC%zk=-5V4`mjdxh7_ZmdA%i878U@TP<d}RCK^}E@Z4;^GZzHr?Bzp*ClcE&2i9wMwbzHERg;{v}<lsT1)nN3iiX52gx_DL+9QUZtAHt$BZo`>^J?kXeCWQN{>(~t)}*eNiwiYT7h04yGO5|r*MxC>bniLtldx(0%%EgANA|x)JX$KPK_BRTIPb<<Jq#)kfd%`zXL@frPLB5RC{6*Xw0$ihVj1z4&3fhV+Q}#9$t40M5b-c-y=kRj_LPrwiHZ@4SqCX*(zG~BXKz*Y(0x_hY5>)Y~DXwkdDb({Tv;)$@);-ue2KJBgT6x_?W=9VMzauCAiimAKAOZR*S@s&ALUtTP6i9ygR~{1}cwO3#4qu%V0A2EPS*Et2C|Q^o86F5X8O{73-G+u6PU}(h4B($UexiZFWRH0cJ<M$ej39I4>RZ1%rOu=oP7t<@(rtb2pE(6H@slVxwx*mdo9+64aa?Tk`X5DU#<Dn%U9ay%9HA>eusgq%#h{lo{XSA?A!6aFyfMc3M7HUNn_i@Y)Lv=G*mQSrai{yNI_A35Bm(@IMOnWJJlKOMgWe*9zhH6%uwy(a4T2oq`d~H|Sv5RGI6S+U{NwW}UrSpIMB(=x8nrS2az0TdRNu|0l#JQ&7ajlcKBT;LDn$M4bPx6`mXHA=Lj}TzL{}fnvFU2d&wD?6F662J_g}PQp-_)H2N1oh8Y9(P9vaHOH<m09$rfn(Yh}?2m|&UppL-A|wRD2*&6fUxtNku<9YQWI-3sMM%a7kQmF;6#I>7OnKGyq9ec>N_gF4W@YR`C#iToR18iue6@Ej4o%tJmh#ceqt8Bmc6r7(voS4TsCZQCcSac5C!?u(oON8oWWNPU^<B{OHCK#m`yAUFRg+VZpC{b2r8s&pZUpS@0*oYFWJvaiNf-(*lLatnu*}h|fG;3f?1w;zbFKvdBBCrgb!1f}f{_pSl`gCF@XV`AHQ@?TVMYS_$HyU*CdNe26A%U+4l)>hbR4B$s#*%!C#m|bsO91|H|dmKml<bs;{`7OK#x$7r>{)^C+MqN#l60)q$mw6nsyM%@DYjiI!H-h>M!sCGTe&`RK1C=)EEgAp{1=yZGF{_Z0uC(ry$Z;vj58P5`E5@E{lO?8gQSx@U5d&`)M^2BCSxuWz+&2z)yqBBflJ`#cy`TL7@?Sp}AT8b*8xKyS6X)5TFx{6juXBrIK_rc%{7Z;L9ybk~0;P-w`PP@qoH1(T7f^qYehUxnD;QK35jZQ%Ip}&KsC2`ek8ks;0EvcI4^#Xh@`>wi}yu5n<4F-T;rJeI2SGbn8wbjL0S-tk~8cda^1mg<;{-BxELZ`(-cC@Nz;;kIF#hT6ed3YUz%A=_s5HqsiqW^xJ*H%t0U|C;QHEjrUsXFs@`scw1d=08PFsK%=S9iM-?Ho8%{{*7{GO^WcWM3(^|p64eh>mH&Mb9&k$VTy(>}ssVI!cXPwBAVp>72Gbon5a30)R7ODpF_18Qs;n*&;?VSn1xb-d2#6`<5q-`s*l}qI-_H5zz96Q~s`N@Wmlf^J<o4LrJqN4bT}CY%<&P0~o{{w$cMA4^ylwLOA-gyd_i(B(Bqrq5w}3;;*6xoj2;VMx#-Dj3c2-_Rbtj|GvfUyuZA%gn&?O>#I-p39uYIi*Ycc5(Co*1c50HRW40E6!8QIhmtWp8a;0tjhjqj+)Ux{;+!>=JwOH&E#Uksl+!3>p+9K3sSS9+8CZmih--AP}=`b(Jnnea3p(2CgdC()t6ep_JGCb3vm$<I&Yj@pN%iqu=U9^H^Wrl;tO12Ak~*&&yNHigG$g$4)cD9fMHH~3jA+WQYbs(4o0PA$JYMlgmoCbWI^uX^}w%N=4via^WD!0c~IR61x;ldqNvRj+DOTDTUH+G!|-)Wy!%nmhX7uND&LEYa=OCiJ%RpST&)g1haSS+;qQX&Ldg#qG1VXMSf4#QN$}RN81-lL?|H;+9LFe!~qI|ESRdM9SKm_2UL$Ba=7Y?W+9#S@aXQF~s5eJinp26s>8A`+e{%36=|kWe`;7*r;WNS;8L{Wgn$wZ<Zc#3vQ8>S)-%@AzNOpg)Za6ZP?LI=i8CCIfHcBEx9TYG{NWAFiYN^hEbe0mpiPi(btSldBk}?d;q$P*|G=d_X9v2PZ*epE?y-U=N4|cPx;(q!v>`p-4)JZenUXnv9gu_jWA}<I_$KQl8qtQWsS?~rSONU%&eO^a`=(oyMYX=KvT2w+``a4a&Z~3Bl+OjUZ<!aa@qO^NFugoCs!kSn09#zxU6<woq`}FR(}9X>t|&(NILjsk;_8W<8p8%FHGS|8Cspv%L8B*3hIb@jiwh4b^uQL$29H#YJ1&n`l5gVal^cM<=1MPAmKHV+FUk4en488#jc8~x|c~upn?MdV(Lh=-6cGurwC^XY1j76C6vsWf0DKJ$<*k07mPkCR@>+P{~*iSLihh6PTTq>y#?+&YWwSDK*&Q|RabKe+eeAztc#fO?t<%7LOD-7QYfc~^Mn}ocSg5<Sez*x`0q{`5QoirER@Qtzp?!=3xoqC8<pgAJD(<s*UU8@#CX;dg*pb?>$Lr!T+9K7oN{J(UW77{=$tyI?N>bI^iwAsobn;~&Kf$tZsv^t8H`~usW6XYkD{e1FvSPReCqvCp$MHnenez_?^+6b93JgKr#stF5*<-*J0mn&;z*ju9|}HH0gGR4|MFcF=d~8O(SL?-f{LLnCigUbgvjepH$)^si)8YgQ!RPA?6_AXCFE}oQE5(r6sEyhYPtvTP8W6iFRPDEl}qtndQwtX<9&RfoUx{o$~&OwEoOzV;La2lxYdct0~nGUwF{s8_$jqAP;aWTkvrD5H$@3ETh}&NhUUXy-Ki=OG@Hpfh$^oP`6A+b`AnD!;)c1nh1OOgzZp5~fdV;aNmvH20?`u(?Lwx15$NX)k=oDJRQhliTiSktH)@9+!n6KO#LYJHJvvc<jB*;SR@~0L{)Am}>JEA{m8J;qaAjsRrBDQi_+#eINHl;*RSD*YkDTgwN|{U}B^(i2-9qQ=jFmm*^(hGFte=DuvyX^XQ%g{<1ro;x6;%dhk-z~D!F5@kZnR640Q>!{(={d0%WnxWRz4?Q?BsnzF+Ij1%6%hwtgm(C-oHwiLDP3`Vb?O6^Y`+g5D-l3JIpb@lPaFGs%n8=7j)ubvp}FS`%R(L@?9XOrn2%;q+uEMtRpO*<^?rVPUSE>hHXR)$sWHMR*^(d3DHM#0>yR0susg+-`n(TxahBGrwt=bO&YZd7mN18$J;Q|%RYS)c*C-9T+nYbpFXnUp`ezNg5$HJ{|$nsn|HV-;$`yR*0Q(jlNPAjhlG3hbP66mw5%e|;onmVGqWNIK*ZW6NM||c%G`yuFJ(2ftm#yWG=}KG3;iT%(%M~PzPKcW#1GcPZ2v_%!L+(*b_bq$54K9uyEl{v{*pMTI(WT{^<g}OW)ZK0gJjkMAv&bQ2C}wz@#qAr&WzB<ZVe~#Fj%&=L;z>&3l+fk8FkoVlTZ{=>5A0YBI5vTN=l2kC!zUUgG6HFxhnuf(J~hmV1KwlBlLu4!gsBX#I#E{c^Q_YNR02lV*106Qjg^)Q+mN)(K4XL&<mT>Pp1~p(1z(^$lLo1O=Av}0zZ|hUgo1Kj-K!u`$R*$u5t>>Y;1iyBA%%{*!YoLgTTgE+gz2h3Y=dn!mdxTNMoWZKX|l4Ye}(yt>x3G(f1A^GOp+bJW89h-da|>nN5D(IOl$a<K1HmYq)m5&N|pAddtedU3aP=&yEk=(+`0cydDTnjFw4obG#nw%NAJz$}oSyG_`bIiXXKGGhx`ZxlJA&$D~5NIlNh#UxX@_HERb}9OrOXRrM<l3wgHsvJr!jLfb@UiYb=e`DQT0$g3e3(>I}Qx@LQ0NTAJ8ZM&h8T$G+V=dh>l2@REEMdlAfpsENi0=-`4zsboc-Ayjbu~5_(A=`4e9)3d8hs#g%(+>We0)0Qxc*Bn$66)c4H0mL&$8(3-iv_#I;TRNa9~RrN!n|3XQ?jaJoN9RUPbb}y;40cPQ%`y{G4HbCpaH&Ve$XvyO2P%x#R9ciAi}q;3z$Lulr_r^aQ<b2QColmq{9Mw(I_Q2;B1Q9s3GDc!wgAlD2xTlKWaHlQP~fcscUDq>KEyxpzc{ZL}#z;?wyh^HygFyBQVUc5zKo590G6xHv$hhNZ94k&TGf|V}@ncaBn6mOX~XbKX(y2h5?qz7~gD<-up)97=6Nj&M4S~gu;LJ&xcu$%c~q}qHDuj*M?QE-&i-%>>KeMRcisY9`H1dl0?`F<AhG>Mh@Rx%lkWp5Xu-iqD*0on&UrH+4ITw9KI;0{0FH!rSYSW5%rJyMbqWekK%k$KH0OsDWs7~31xe$J&9ucX9?f;FP!ivq_F9~C^OJKK93B5Kp^1GEnmj}M_=>~876i7&ttpz{yoyUvtoNuK%5U-zU%MV&Jp^HoPN*w4q-wRpZ>Q$+8<4i(qq3Db<;VeM@b_YMMxp^2>rf!_kU4N7fCr^BzdE8INy8GdkGFOFvR$ib~o)9N$McNgdZN#>25PQ$~*XQPTwf2wXChG3D-0t)?>K~Yu!2JE+Em(=b~OvBz$KGoj$meC2aW>`0fscWSk6ryg8fqIzF?UEF<oJIVJqJ+ZeiAl%;uC8n->4)5xFN#)D~)>_W_|c!=3(qoQpEga1D-K>H2=W1s)>z2k}s&O8>{dWQQw7Sng9^M`GOyX*en|Iy_~`WcR7%s_3mu1#yledK$DE!X0q9p67Tg#TppZcU-Dc>17xFW*0KKmaA+QvF^~D@N>p5uENYawf@9WC%ZY_k6QbOf>4b!BhTo4mmo)r}DuGVU+VZe(p&AGsg^$=!?(ae3@Z^Xpa`C7y{Dv`?gHBnrRt|QCKLLBEuDepa*MJn^<q2s2E}wM_4>m3uX{6f8$+VNM)zV#Pp$m@aysn)Rvp9>A|U(g<L8Re$}hiwzzUgSP2rC7osnrQK|+}BD`TF4w4AVTDztR+Uj6Ifx?6d5u}|O;KN`vI0M4xI5bEcEVpjKfw?Itf&mmRBomrB0voX54aa+?T@smQNiYniX)}cwi&WJ$ZRK*ABCM6&>6%R5YS&~<PrJBT&l^W@hf7d~LIQ(f3C!i<Op{59*jh~yip1lRXzd^BioaD7%aH_?p;%oA0IM4Gp$DQeBr-DCB16hx3Z5PlM^P)4n5^FhQ*3xM(q^;_zSK)bXP|mri=kds5uRz4#lnTEGUN~hM8l9E8aUWnMj#*{Dvzowp14k!9eS5sC4*rLR9zQW7Yu~S@M0uPi)1d+rB&dTwZd?9xiDli*t)caS{<5Hm@Yh#w!)|wL$YxQK8LYs=1p@z8<vnb8;Wa#gxkUTAgT`y9%zIRRUGN25==#?i--&9o~v2%rHOV`M0Z^~TzpPG*E$YB2YA^H+5zmZY^6auLS0ml^I))0U^omGz%GkjnSr4y;PH`H7IB8W(Yf|!{3o(1V}p*hd<Qkuv(;ILsa4Y!Tm*k}h{08JVc$VOw~|zmN)%WI*yCwj0|XS1K-GX3;AohLkC%2GfE!FEO929BS(f#%tV#nyUCB;S)TJCHVGhNkqJnpK<N5?w6<2W+-iZWjP&H!n09UXBjOdty0||r!9ym-e#Rb$%Yz+wnG=L5dBC7i#Wp8AmEHaF;fBnW=OQi>-0YDFp+&$H)sBkLkQpiHcS}1!>QFp_MZQIbupQfE^l_Iw=Cb@~GBW0PlXWPeaBYYBL5g0|5HE)k7N{}YKzrJh@dW5Ot=PPEB$t?4WIC4nB3XL1|EHcF&-4SoUzhF_}Y_(KS&RHx~MwW`wp(;{IRkg4%HJzF)jjpl9(&o>*3@7aTezg6V(t9Z*4I6tP2TBX!1J;c&k2=CeU0Rg3QAeY5k1St$57T#VL-`_6mxn)eQF{$W{y-a_Nn1S{azE}Fo#}gTQaj|0qEfbg=&hnis9yx(M&45DsA>>C?{r7)?c?THZcJU8!nWT#;#AGTrBxS8Wa-?TojUX|mE2ynl$m;0G0z~3N4~b3N{F4!#ohC<0D&|z{;3%iM>;A`B^#_z)g4*lRS$x26>F7|QK?F$c2ua)&+WwAq{1!_?crfB*tyo`&dm?<t{B5v>+0!}j9irpbPNpEE)Avi%V<~^<7~QnMruc1xg|%{Xed>)!Q8=*)4yBBO|_h;RThf|axyiAAp(oCYAh(VZsTWBD|O^6bwn~08P05Gx4ECMt7ZD3_Gb*9P_&CH$f{R`t%ocf#)GjKlmt~N`%ripsTUa*ycSN^j-ooDK;}Y1;&D|rmA7YqlV)ttIuFXg2i=n(<eh9wN&VW3NSKy!76`&L&eALup!?S(XyI#^2VwzXph&_m6L(lSw`D_uDW~hED-5Pm6ouLT_;{#Eg}idk1U}czrm8M$2X4~PILrfssVJ_NA#CETyXU<`-67lk-YphNVU)MiA2V{4$TQou3b{yKY!nE(Mrn{`9H#|Rxyibtu*MU9*Qy6xxd&B*uEOSp+=Ig|6S3RC51z&2a}7q$U9}7h9FTi>=*l9gAAyFoH|3O3tN=dshyN@e1)B^kz`!|mv(q%WsbbAUrNYb`8dr_56XIp~Ftwp7tadQITx!LcI1`T`Sj?53fB}NvW9Xk?2cV2m{EpBarp;VgvIB;2EI1*Q4c|h&y9RYtx0!NO1)aBX@egNv!y((vhvoaqAUI&CkVYVwZ~=O=eavC>H2VHW034nO3ax=e00jhKK!C?G0|Tp1qk-;utM&2{e*132N73HYi*td`V8Prq2#N8reBB=*3c73NL`bG@vK@sF=WO6p7e!7^f7lQ{80!YZ_ehMM*PSy8gtvpD!-tkSoDs@R5=z#l)(7o%-BaSok{Ns+pWFJJ*zT09u*^5S^vcXmVZx=I%D5|)W!p>=A2l;sN$GIB#u^_0N4a1Uz}Kb?cbt<-RH4FztWTicOeThENB3N#F@zG+5hjXYq{GPQTyD>Pj7FY{tWv39>VpmA!4@4B5)6t*=gopoBnuPge$Z>&T4M0Ay*3=4rU`zHwC$c%bJ<K4W_2Muo2zc{UK{L@N~JQPcr*s_w8&DBc2%4U4WyumSaC8&zgIEX<t&e<ab23`Y~!jvt_#)$sQycp3(s}ovFiMe2XoVp$jDx`N!CSOzEsZhkX6jY44&$!<ac>G8_)pLKmZ^hkck8GcsLwRLKx2TeYBwm(+!P<iUg&wG(|)d3?bqOGX@j@z<^+Y0RXfM$fuTUnU^hsX!}4ShOaFZ>FLXxz#I90TD@GK%BI+-?@Qsk;5pI#$IaF(M{wr9M9q_&Xh5|atmFC%Q5_0;v<RY7wRuOzkdxikj`-<fzKeGR+m0^c@@Z%x_REYnF2ZoN0Khr{mxQK3NQFJ7Xl+!q@(P-ueFv7}(#u6O6X<R~<0q&Zp&1E=(<1M8Got|Vqxx<$Pg&zTbz*^{{Wpd7scPw6$9gXzebP#(qM(L0o6wxmf@xTgpv~c(MAuF!dWrm*$9VP#1v3t2H2{OntcXc&_^aTmuzVC%rkUV(`2sBlU_Z8c0Cd&r5sGMX{I4q}(az~VXn5#`n!0QpQqE#oE1wmdGG9c)Qls?Y*xYS8a)8#@%@?v~0?=m&KF&@!KH}Kc2ua+vBH;mF)iq$Cn7VteT%^;01!AO*aK{9et{&wC3&NHa^|UP#7k{@Y%1?`|>`#M$W<L6j&MJ96T&Uqm#1Rs;TBH#_;LdP=buQhu?bI!ScDL**hRn4H)LUz`V`MknW}@JLr|Cz6>n^yB4v{(;Ues6m?-fN6k?ZIYp_;tI`_Up>s%66zw<2ht_HOVc(kWVLP#kqTZc+AzP<BW<a0JuKU`ob^gZQaX8^-)@86}oY4z_arTgiR-V9#A2fn7552qZw<xr<cqD+EF}@vKcyAuj{=rRS#F5^Us0{0%8`z~W8>mEvjz6p(~w1~HSE@JDTFl;K!qyYtwH)DI6Zn;PMppnvK_?eQDR(RrIX@uV?zF(z1AkmM?4&0{%4&J#Bgz1>4`iI3-ma5AvWXPn*hbi<TSv3R1QNw|x`GIomfeOlnfj9hxhM3kM&I^Iw_XbWm=)7Us#E?c23Z;@!(pPp6(&+*pS`V8wvj}V<NSqS(i>!GuBQSvz1C>>gW9W556n&WJ?;jOEA_p~8rWR5%!`Pm;zNwB6V#AYhs8M=k}ERtBxZZuGc8VN!i_JC_zSvyr0OWJ=x!+=Iig-4Z{CmcE#wn4;>GIDu|KNRQp3_0VaWJRtme@aS-g(Vqosm3ZJohV|2fAqM79_1C$Hk4X#B`#d5fHZc=-?NdjXtLjX1d*h0#ib#pzlxv8jkr>807YK+Tq`H|mk8Ou-m8mDfVYbyu3kDoM_^HB%M1`y6V{Zc@U2l<`;K6Rql+T+BgxOs>KYndqC#ky1%K%o^&dL#gNh~N2J7lJA}ab_d9@8T-jlSGbz5zDuu)O8$pP)jzwI+)@NFZ4m0>y%f)5C@fS|a-%Gy;}K2G5^9Ah=7jy8O0*O1Kvm(GbJp5y-*8V06AGb*T4$IXF6WR1<?Fn>b_R{Hm*t1lQwx?AWqdo8}k1@Ck!8e~un5U>3Jt3#Q>z@a}7G%%x~e%u5I@9GXN2fX@TXv&uOdw;GhPg}xny0P51Qi|G)LEsjmvZg(OOmsTnyrKj@-0e5FxwV13X|5MDxCr)Y2SH<}+VNd%<_&=)&esya$I~kC>=G(7Z@ukYf|J$B-{jU|OQw#fkVvgRCS{njl9pc@Eo*Rwb}|Ro?Ek`EXt&+c``sDug73&f6J{^D^?EX?t$J~X4&%(Bm7uvpUtU_H=+$6)wS3b@<xkXqcj#ly+Ni)bAXCzpOuH(D-<__Rt0zJ#UTUs{PF)8=ckZ-=G@!pD=|b8cH5(_?p~hk?mt3wKWsKsTwY*m`i`T4>i@j4ga)p0jM0mzvSF||==xg;XC&qsdQ==J?6(DZEUItF|`YA_>rSC5Ns>%Qob<PPM^M{aLJy1qDfSbrHIWbM>uOk>^j|@vw`5zERwZ<HxkuJLb6!|zKC<Vph#6~=5%DlsY{ZKf;<yfA;3C>m6oQmbfzzrAVwqYJ`;q+_ABz@pFmQL8D@75!YVEgL#uG6F~B5Z{|14)KPk`Cvr+7iOS4K?^aHfaV?=($3+CyhU&nq($T&v$OFJLC<)+xIrH?8gc=F-sbh2XvF&e2?@I$xA7VsVnPhL8N7%T~C${8%-S0!uEwLZ$&j<pOUL!Q}`Hk^qWRV(+cR1hvOQ@mnku}p2}&iWIK$$jhP+nMkA+HIDhVmp@!_Ny+sbGjc66ImX4}o@Rr9q*Xhbt2dmb{^lPF!$_zqOQ66KBC*clIWlDE=L#eu5{iqp(+jn0(=mXoHO`p9iWrcB))>HJ+?@%l3(F{UgxOZ3EK=WGS(0c8cL{|J?FKrz*g6P}Ft_UP^uV$Cpk5L>|^lA|zdnz_IA_andIkGA{%mI30O)nv+L48ktph}zaUsPN}Wsi+H98Q${dl+8zy-N!-<#%I;FhSf5*z%hrnjpiwe&91E1X!d^W{>w4m>v!vfuQ&Y*Jjacnh|M^3z3n|G-8gw*-oi*0nBJUA}tz9u)(?j-y7f!@zQ(w510wsh-QNfB@CPuqAmwE^iu#$Kuc#@aS;PRM^D-igkvF^MaPo}4ic7R3p#dWwBWGRfK(cs|I5vFycl;;*qvKnJC1tKYW^~3jV?oJQdVkSXVIcQR}E1%kt@70cbojBTP`7?;@5>h7IZ<Zv?(!SE3X?|iMd0-1(R5?d|cf+a%eg9JVlJbKaT>3hRM4L*Uhh;Z9Zjp<$f2f3{@dbONW|&NbJ#L_4ITL+3iode#3FQA=~A|pwf9AxegI_6`nmY%~HJXp?g`G>-O0=Zn;$uar@+ddvy<)Fx8n_ngxSLaZUFp0DJD`8*4(dO8sdY6ys*5>^kqI@^q+?%Egs`!%>ywxn0%<-qDs0ZJ7nlvx7)H&fjb4O6iO_e*3-M{nk9;FQ|D~)tD6ab0{yA{(FLp1WJ5ShFhLz2vzv#VVU1#B|YpV+r;Wr2lYO=IIVn7yW~IPbmD2&456n_jx{Ae(7DgYr(N{n6An3-4QHG2L<jwe%rKn$S3jBSN?EEUtw&?Id8jWlPNU!3%*}?b)*>u=lAaHl3d1X=ARh-W2{7Ij;{7qEPOg#o;NBAMP>h{og4qZ%tl}!DMy65O3sY3U2(oYfO8lx(^E0wG_18p*8@p-HN$ZOa{ATb*A>UrWbxUvB;)H#HnrnWZFCx@3l;45$4Zy$?cy=j)Rh(()ineMH#?eG=Bzm)nphXaZ{ucncyvgIrY$o2>!k{lULH)R`apW{AoV~#XzyP~h)q>i?3*~n`d2A~twOnTNo?+EMUte#@nzwN%lI1OLN5AFahXDYVp()(mw_KXK+3X?>l}tX9vq>i?s}Jx#{)kjJ&8G#0xVI{8LQVk)ktIhVS>r88Dn9MOfT8$I*L$Qah1mMu&fF=oV)HV{4p*CQ*lKf-Kh5I!uzZ{?(_{#Z{PqJm&UNtf!3NW5?_fZ=w8kjlUF}04FIcmE$*U8p@FnH=<F*{zJZ)cIz;LW%KJPt$CG{_eBQFBMrF9N(uPwkMS<SNs_s?EYc)n5CBHhzd272VA%~8oxl|5+ihRui=Vp(o3Z%>C;7>Qv?bzzC%ZPYV0VbHh*X;rh8jM;#v**v(wnCzwMYdF;7CH-=_(5>DNa1=N>z*;Pfly`S&&b$VTsih>;NcgUL<C#L@5yQ;nR3mN5hV#5x06%*Z-yQ4m)M02b3)KJbL>AETj>PU8dNJBC!FP$A%^YaLE3^?utI>dWtUGn6TrJq*#;azUU#Zb;t-^>--b^Np+HS)v3FZ%dsmFQ#ro;A;j-+{^5J4Ekg;4`di<3+c5IV48oQ4AC>C09k1_K#IKwLV6K%I=vx7r)4QEMs=k2z3(G*mT}qrfiEXTCfMWiuu~6B~%(Wm!I4a7#v+k3tXW9X={EQB(i;{bC_3CVXYW+h%U9JrG0^Qt@%30~K0=>q)gYY5@OxOEi0^-RKl`BRD2!LoL&4N7evEH|>JSxf||XJnW%RX!79ZNGHKET>)(5u|fDqVp5b3V!n`&i^;?mD7-E^K$Z-f3(cA$Vu2>;LKu-fzVZ{AlH|mhhqCr%r1<{GcK!^C;5f_j{(sM@c-Oem*TowN=r!nacH(uLe@xUQ%f|({$te56J`s|*URu;J1#(+jnk@JU=7cAL;cfPqFe+|AxYtRCAK)shdO*63Yc(<3X6|<K$s*5p)bx-d7Ts1HjR1zGVA8F5{!o3H_w~R=6KF_paK5V9Mu}l)2KH7;u(CM8mf9Cs(@_SNg{;`k9kHpoSu|YhtrM4;a-~z4Bi^?Ox!a9eKo(i-9V;ACkNI<odgiqFYp#x}9FthCIb8ai80BUUQn$C8U-ix?V|`T8*s?9ZmCB1e8Hh0Qd~01`#fNJIb9T*f38QLq7`A~c)sVXF2}O{t)E)GQvFi8NibWpz6E2g%7zJ%Mi)@@~J=JYSNhW+W=*mwk)xfyBLTQ|RB{+r@ru4`4;Q|bNYhWW~$qF1rN$@&VXnSEClKgT?vh~eLa{AW=*-@{zzn~M`Pz&cLA0JQ)hll)>nj}$>VaE=+!BFGtT!x?b1L789;iqa&o?$sIy$j-{F$4+Prr4M_N;7$-c8`u?{H0RJrhPL=NI{xOR(gSgZ_y7{!+C5~0lL>L*Uoq#@E2H}$NjQ6YPO`yhH48cx#UqW+?{+c#A#Ao5~yGV_h^pS3xKyBU(HWPK<OoZxS|IJhlOcVhpDJje`(F=fl4#g>e(!qUex73RNxs*9EdVOM?BQKTun4s1m@+c%Ul5-*h-3=ojl_04<J-1_X}OnvG|(cRB@QjR}~JDAJg3LM>-v}^|SUIv-4PU{=RhZNlu1q4!SK6ttyl(QrEoC%O*O={_WpGnVExKwz!nvtDBD1Zfd@-s`j^sjh0=hh|Dq^VjayoxPoTXXaOx|mW(OVbjlu6V25HOrx5cDav9)C>aL4)Tg^xFDc~E>2e$oh8BJ{aqiY<5A<AJUB(PqS#$Z$md@px^pkbebM7JWN(0VRp)BMMS7^Q>09<vH*nC<e}5+|BRd@&+e-iC7Q$JhI^86s#0C%^-sf<L6l_&eBSj{Igf(GM>EKRUDar9CwlAn0`-f;FN9JS^J*cWN*eB-s`LY>O0!iuA<H)Q&(EXyLrfSurfSq9;<8$Ms1Hwl?iW*db+O&tY$W3cIw3+=)=B5;rpOeG?Sw>O_OquLj$HI-r_y_zgj;!_LaQXkbV?i%-ip2>$B#u@2*#{?UC59WhxS0)+k9oJg8uT!%+KXpSUS{p|0(N6@#=skjlrCeRF_#kx$;ym&-5V#$-Tz1LQvf3~4<1NISGQ}hGcfL5R%%atE(4HZ_bb`Ez1%R)H=8ObqaBEvgUXBT*lY%?hR);i$a57icT@`+ebf}VXP+dsjsHtKY@w{=$37gOa!00bd!=#$0>ayp8Ev9uOj^ZL}$-5#Os{anu-6+T6X9oC(j#OS^~t)MXvA778e;ItUV+_lbDKE{U8WjIZ$T3?9V_h*sry{WIhj5l4}*{A)5izuuJAE`4BabP}vl#7S<{GBOIVB=Z6M>^Ely7jb-<7Z_}Gxcb~;_fSI4rO<IQfy8ykny4HMIH-Jc@*reslWP9i?wtIyM7v^YA*13>e8Z}-u#0@>mtJK3(&~Zl67kFZAQSaYE$6&i-LyM2b$s6k%KnN)kxr;wA2p{8s*0|N>(YYv&Vpu>}AJbX9Ma*um~8!z@__gA&-KInhfm^f>yA?Bi`50e;9!}xN|*Pd*7T|V9;w)_k1K*2P3=SLg;+e?TzMGFtkzhb>?Cj=$e6#N@{i`)v!b1^3fB%@oT8WTnl3A5hl#R(Jz{j8P@D9cN6{01BV(4ss}X14Qai7qeQQM&=wIemjvfDt@6&LE1r)3J3$raFyPm5|BIhAf`6=I?0NSX%THds1X_`<6Hq*CKD69qeCH`1Py=O=9`T?Zb=_zX4`5lD@iN^?#Rm)F)#rDP2j9{S1CwIuvp{BppX-G41n6lThuRgPza7m?6!XJfNcWyM_7L>bw3_udceD9Xjfym~e6$Ny22w!hYH9YiUL5f&9Zws&7UBWBEw0tGu?PTl4iJuA%$X)~dK!6gY>K8ntP3AEHYB{+4j+dLv6e@;12o}NKNF(`!O-hlN-ED9H=ji!yVk^KMjaT*mRVNIS&s1b1JXdj5r5HE`OrR06pw`BvyE;Bk&ySa?}vBw5jT);oSl5={eeg>mYZJ(BF$F1)BeYAAd>Dy<^T*432EqAh)5^Z%XL+o^*aQW+zo;DS5go2*`WwpBqF6|s!DO88ZMNNq12=3lmlj<X}f($>dpM`D#``9ZshW=35a3hpSLs(8CG<l?MnO#&r_PBi{HWl)sCynV^$IeE^ff4i=&i6NRpRnZk#72Zf~iF)DI_l|B$U~sTacn3U0(51u84Y<ygHX7|s%Xu9-WeHyi6n{qWH0y0BE$ZR$mUY}9GT_iZkdOCON(($(la*^3UE{GABo`OG2oIHq(&G(C`;m@H27rHDF~$y>yUU3+PT`ex;I2{-itHV=$+KMc;)7L5tO31&tczJC61)3FhI&>D;851d_3`JDfnvbn3)f;u{xzGYzM@{KA(#2M>`ta<1fAtV(~ul1ky;qGo<^BImt%LVil7Cll;tPmT}-~zSi2GNT!xELr@9vs5+#$DJ|WZ7VD^g2Y^Rv3-Q+mV+EO78n46V%;HXQl16Sq%~X+DuX72nC|OUw~c~4s_Lr=5r0A|HNbOb={wJ!|%JtKQa>p(h9yM?x}cjfEqO~aQDz#zN74Igc&Pce+IaZ+;3-QbK%I(WZ(8;=7zLK!KXOIka$p$_Vbu7;UkKm67u$OO+UIDKKa8<#^`f3D)g(ih}6VMvY21KLUX$+ePAn8VUCt-YIm}yrK~;hx-x{Joys$_Ap}g*b#k4Ddny!(bo!4-?l_&Iw!S81!7w{%+F051i>;njWz|ScBINjllc&ub`DEwmaz*MIH#F$-hWTic&6w1+f5W8CEEE6tt(@i*6`6pb-;ANN4c9n4(VErFX`W~;7>`Acr7Pb+0i8@nw?tLoh(3w$JrE<*Bhk?<7maOeO(lI+8|EZaWS8P2?vTwH!_Ir{UZzR1ShzLLLe=$Ru5ujtQM(3=BFh$JsSl!D>x~f>U*ukbyFnF@m_2x!`h)i+uWvqOkg6_oIwK@eD~bBSYu}(3gjl-}zH%hpZk8@loLBE%S6zI%8Zri@`LY<n4VN&7ZrQiRTJj1~&;p-u`|dApj0IrvEa60%lLIT2CAq#(h~H>m71n9<#9I$|9*W@I(9efq*Pe|UCYu3&s#d;i1(h%i?ernC6He}#f|_^$P3AV42l)C}xh@~Tb%>!tg$#`Jly2wuBUBlJ#`R9@R5P=$Hus=9rFcXJBKo2)<TrSqq>7~Mi@)Yj*MVhb4U_8y*sYj+1BBA|g2Z{~%=rl51j|fx@QXVahj5Jyrq2f~I-t$NDK@2aFf2|-p?W&%Hb?HAnu;$s=c9$qQK|hBk06G@B4D9W2~l{VdLozzi<E}QgGCC%{u8iBE$0Z1%Cn7zN1LHY0s?^-0~G-)(zC)#7HLN)AB(g~+%4IkA_WzcCb7ZYghkr?Sfn&=;P*jzdrR`s;_~7z2#qva68Xn;y{^khPsl3Ldchaz>L?@Sb@iTCQ~*QxXiS!V)r1)mu5n!-Sam7=6az>4-eCf@j9$2iUv*m<KUfBgcEvk!*enm7B<}Hk8m1cgk;py>oDzs6#T^Sp(c8g?A%a~zb}5ZY<)3I9bVbu@6{turK0|?WMpuR+F4ABPdB`_b;;(_q?7TJD%>fRmW-_ozKyo-O42^3zLy^I(6jLt5E)WPOTH`+LDobHyf8Bi@YW*oXsI|P616-{_Na-s0n2<=0q7=eFQcsQjy+sQ0@HzFiDy!(i1}ShHs{<CImk|m@L87~nQ2^&DIw6j#_z(ddtc{7w-0d2eY3RR~`*SYXSj<$_R{x)XJ@~p47_ayRClIiN8TZSX8}(oe*f8ONowJbVxsQ?uOhK$ps!T=>CDs6-9@6mv4SI;8L8cO9Jioy2NpU|nY~hBhefhuT6a{)EYV-pt6^V+uqoa5Q=5s>mk9~`S(kjX2&!?NaQir7-eBXa8?ZASEpw+I^*^{e}FD4p<Yq3sybTS?vK%5`CaJxn}U6L3X0K>|Ll&Lq9=A<;K@m%TSi5}O7PO_SlP&U9X(724y`a9<aPVD{Du#?_#l6u;Hm9d^M(9-3oHgBk8aqIo~S3Aq;wpXS7IkSf%DanDZLBIqH!_c$Dl}FBLmjOwTGj?|>0-NlpW=aTcwLS`=XT4OU=lweYiugQvpev+8mHY$YE?P439!0Q@b6sn6#aJd@DO<ZZHcJFoZO%i#<jc-d(H{dka6u31c-4dsY~!6(5z)>a5k#BKb)SZ@*rr-2D#JP!2IYUwN~%hxHb^ZXgG8^}<z|R+0i;j^IFM{~!>)xL(T$9iHwi@roV}1mDo{A9a~r(!pIXy8yE$>r0HME=Y9N7;`^KGN%n{Otd2TV|9APJ#hTHo*8i~jTiTLf|*dM>h#jL-`!1OHFkKQ<VzthC*2Ng9c*qRst`&CNw{=6+qUf)UsUoJU`aykyad?^f-?q~xfN{VOmFc2XtA`Mu;QU7SgvH?SE){5_ve90M71VLD|Avj%%B8n##ALsyJ+Xcc2`4|Yla-L61)O`=b_OW%&SUq@5Op^nCGGR*67aGZyBSQCywLHlY^>Fkg%1bpJrve}b-z6c9uICI(7Vor30!|o9EG65HJd05270Fit1<g70+;dT1$1KdkmTfHzl#R<c;Jb_9n<5yR7GX1Q^!;e5JZK4^8-Fnz(LM>&rc+>n545W<c4Bf`^j>-v4ZU_=4f;ZNwU+%s8>)n$t>m$*r!eCVnj->KFC_4_I|F|@|3fUlmiyUX5zMPgIuSxT*3kC`C^od5lY?->2H~$8HrJZm$Xyc%?(y%sWe_%W|3M@Yx_Bwr?ZbEg9Timw8`@^HJ#27>k;sbz$S6Kb--kreh-h%qHU>XgLsFa!6JTLL$ghv>01(Rrg0Jtmbon8uZK2p(f603vbOaLqvI@ghY9~HAh^P(?ADuVSQj~@;lYQ~{-x~|q0m4dS`l?!uK6o;HbHm532|?90f?WCr?sk}S7)-qB)-hua$5Rn0*a16f-e8kr*2o4RB3`p?N^+HeIW<hqXzAU)oD_Z#T|$jnT$_yUZuP5z$Lm>2fN4UY)D4e}{iNMwfWs?3btxfHqmr9<>oNKZMu$i8>%70KBK^o+sCU7c2rIq2Xu$^ScB@dW2l;%WUaB?iL2j&c5=Em92x^$`x~y>RJ6Ur!O7+qA@YOe7ADqnIw!r3V<!zV@5fIi17plr|6rEXS+{akTFf0ySKoEA``%Z~Yu{?U)HTZz}3VVPwTC2Id3E+e*3NkeD7pPz}DKgQ8iCQwGdZS=sf$HsMFc{$zo>ACKf)8SMt*JF$`!w9k)U;iZ9f-l5RS94qF`w+5LTS0XZ+w4Vpf33S8S{(MIaVOhYrk_xqsKo_RbM#k6DJmu>y|b?cy>#00woc4ti~@8=aNE&dJ~%w;G7PcC7ZXDU4(}}FXW2O|NRu1;d_E{mo!3Zg&n-t9-Bi98PvHo>hw9nPoR63;1*H3gzq{MH0_f2X6Pl25$nA%?d}F5)K(iXGfr<vXax>|RS#CPRd2tz2p*?r*8)q)ASc3~TuSah+2b`gaDu9fx%9}@U+bbkKG+EOs17eoDm%{=lxJaBjEyEjyR|syD!q$lR;RYUWDYaUbx^YrtE<qlJpdRm;TDFs;6@eaYtoj=MdhmGuW+*(Vx`xJJ>m*fv_=42P}CXHtc6%+exR}}h$NDd3?{**Ff%taJhOu;c%?vOC{4Gc^V?oj)L|oZ^lyoLIN?<5v1;=ka6HMX896vpA(`WCxg#jQxmBn3-(cUqcX@$>C12n)7v~;Ol2#=NeUDpt&nS|Wa#TNAJZ9mBf<oADhya9sIPpxj?hyfGS!O+sc<ZobLx?Qc0w(SQA&|tOgAZ^yC>E~nvJBo~xPbWaETwE+Vsc|^*jInFF&(S3^sOW;8;X0hPkRTkT>-37y}jXW?`AD<teIpN(b*wHuE@asaM(kCTQslkmmz8<8Jy_OA9sXGv}QO=(Of?XkgeM@?+_n7&S{`auNevUxPHiuo=~F_L?32gL)39jDnYZQ0@@^w14fArR0i7jYA;IAyvDXYEAbB>O3(hDbiA@YtEu(ie>Ge!j&`D~SjP?F9`=3itWpm67&UL9d**t%K2{hiyX#TyY>U-;xv%bfB2Q@wi(iJU(eeyA_rKh{0OUQX)0E7)&jd6Q`iV7nUs0Den9sSt$zkPe|CxpkhYuv;mpMA%=ac3AJn=$ti!<Tqu<S)+F*&O>W)1Kg1r6Gt!l`cl4YXS<jg+@$#VJh0-4)w|h_T<DHu=${iW;FJpMIk}Xam-_$Xgo@7<k%Wh?b|tc=b>b`s0x|Y&fF#wS0YCuSs5g-cp839_Wohu4vaVTs!2T{89<#DUDu|Ze+jDM|*$La(-Du#y-PT8;E(yl-_n@!SXuhp0N^f=^}l=e?iM%E<K{X9iP@Oiy_D}PxPW-+!N%wDD)^kCe<NV$+(MwCsyNJUjF@_9%|x|Gi6yo_VLZnO6mSmGXazpJsostVBR;}p5zhhjngBP0kgUXft$C`K1j!k>9tkhtFD|4lH({?<TK|oX42i1#t%n;kgO8Tx?Q7N9!c_-8lABa_z8P)i7X6Vs8E($7S%^c@2jfle;YXYGRYTKPzd>%^Qwia2SmS1g7(u<A%eAADfYIBWCmr_%mU6?vA%0RXEk99ZQ`NWA^cLy`Ip@Yc>QR?RN}}&GibB1!mA~%rJxz6Tp}dcm4>0~E|6x>w{>Z5`R%&&0Ok#)&uV&?pa+s@OUkEA=fWY+k_9;GC2uQUva?uL@?VCafq1T@bM`gC^W59g!a<cbIeEX?i>b`?stJvGxJLd<V{CSP%)#NVkEbYF@xjB&>G<Nx7`U<7uPbDS)S?nZ^z#CJ!|g)aY7OfmVVYFt&EVV`qJ@7?{rmOHTEzFo0%%D7dmmh7^N*9$SXVl={sTG;FEToWh!>q8Aw4^Ecz61Litii=yz?9LP%>{>UL?ZTcw=`vDtjZ~J(73N7u53#BZY+r%hvW#BCfeH?lEx6V{ubLPfOL>C26TBWccI5iXblI;y7Z~^L+(W^N>q$(5Ll)@{y+&tr(oL^b&b3HGHC!{E4R!-bUN{2+GP3*=!LmTn%>$QHysprltiJshxEv>g>6p!02;k(-zbOF)6;R&PrU;*2MU8BDn}j{%`Dv#4*ZGze8jAb^A5|2jR#9P$TPiBNX5v$fIEm8^Q(FrM@FpH?FNbpfZv_^^Z;GWUj|sG9`NU1XI2^#x0GRy#4Bjw%|vRMhFkjoNQJPnN&oi#DVT@ncAAj0<>6ypIVgPFl?msgxWEn{>_jgItU)IYIZ7N8}W)7lVVAftV($Gip6nfc@|r~`W+Dk1&mh48@b^j;&r;V#En$(g?SIKf+qus$(J$&GZ@$(3T9h7DA?#rB!FSYNpx%nRy`KgME1ygvu(*Gsu0<<*(2Gyl~g@p|7Jm7_5p`0bHFB{&!lHSMnFGx_}`Z~#OIa;W!IAU^Zp|X`QZ%;(wn7-Z4g;%WdEMR9GP424HsM!tO``#-+^!{OOo|nG%k-Vb&Nd9HD2^R!!brPpHdiK3AG++^N=#Y@!Q-^!Yj2<vmjN%wJ?YMFLr2M-nK&mgK>f(WdzdnJT#5`@T|0T26kVd8f3N3pFmY?n>Yij)}@dJeVdGV!6uZ_K_#|v0>XCh%UkFgAFz+Lx6Wa&bM7Sf6I0lo0I9yhPTsu<4L!B0ipm@H3H$D#AwNRXBV?Eeq$<ehH|iH0-+--S)}}On;*>}~Np0mte`f{Xh~FtEU4)&7%UJslMzYOjfFc|?Ld?bCdk~5oNN{{zE-p*tFO1#~k77_S!Jh_#R`=|xKH$!~_c}Ug+aXR`{kTHVfIty_#JR;{{AQ_tcMib`d=<)=z@BVMKY#|)It3%eZbE%#P-H56M0B1OE9Pt$#{d?s+l(f*ofu?F&2lE8Ft&nxX<XCwgIRs)sZU!@Dn99obTVJ4x(9>^<IQ=Fz1pxSxfiiGGe@ETvCsNPlyDO}KKmU&d>U~U-;^HDr@+6f2u@C%-S#D?VrFlC_qD%3NqPXfrj0ab!<AH@^FJvvvXQaV_&+&&(UBCj6Pp{N(EO)4W*w1m`A$6O1SE_lEYw=>A`!q{A^o79>qi(M(;cSHveQ`;w)XdDF|@wFw>O}1*-epvQmitdKrbGeR?e~r@pEz0Z(pUnAj~_(Smbc=S#U<Scb=(f0*ahA{ROgV#N=>sl5RP@Z?v=Oc)@K|tf`J|7#Vbq8ajM9<01c>WxpJ;MV&ta>l7Z%sHlZ1k7rLA^=<2|Ah$%1NAS@r98euoVK$O18k&4|P0%XfqTQy(<G}dK;nxTz>hrTefL~)P^>#2{6K71|_`UE4a6Np3<TXt04NYID;eMl?-ywW~uNwgP4NMEwyb-I~&wz)08ekw{VFM@6d>Q)cR{i91%T@I@fB+~jTP1u1k*B~U<7Bz^m9dAe-+4#ZBEM4UdZpm*K0@HpyKgc9mns99q(NS5(gAd1Rl=a)-hS5EOO$HwSw6^i)NX<`t*Lya{^*K4<ww;HHvEigg@9rQ%>y#HK`f{Vg`Db`=(j(meZ~0Vub~d1KP=2q-Z7B3@ogB3C3q@h56{Dqnp^^$<*=yEx1T@*PI=lv$@RkSSwRm-imT`;#F#*u5R09Nr!m@HIhP?)OW=ZYs5Gu(4Pe98me`kkDj<Nm(2<^VKe-QJFsHB<aHH+ZVFDTGO>y4(_65n?P<Vrs=W^R_aWG`}F4NR6plWzh=D3qra%Jvu6G7k1IU{A7y6k(yCZLvYAT3KKj6;5Zap(NsrSmdESN(wQ+*2{$%=c49RC95zb6@Cv!DUZ4_P}Da2uas)3X|y7s<>xr3k^EjdO?C6;@;9h(+iMtTj;nuFJF&z+rAhcOJbr1^dj&Rsw6BEHi-0Ok<beTg<iNyDgTX*Iwwvp!WuGhOe&fa6c<$;HEZR>Y+r=Yn4L*2u??ADjv-{>0c4@5F6~|L&7tZcSfBnZD55s+veK~Q$hvx42)v~VJwnJ!91=?v3tKliz>OT;mXGTBsAM3aY4fbU3u@|9B+zdol|bU3O>|0I<zd#m-XWT-_~dTi!tKs}OBI%PSpzMN1u896=PSK?KvOQdQ-#J&KntVliAgZHqOIs%I-8XmVu_NR`mRAE*F;HfzIrEQnv2O{Cf3?#yno|>$w7|(8FsNoc!^3xFEl2Me$IiJZ>1R0A!4%fPF|f~cDZ>cEA`7-Q;wlC%Br+^!jv$=iai-J;OW@3LAH9vwj0BW(7enn>H{w1i3KuO_CAjSB-gxvSok9-y)vDz;o&&BgLWdH>3R8%6)jdK)967b72IP3b;mxC%|9pFk#EQ(-cxnR8mpbc{%67hnGbxrv!Ut}=7Nwt82M;CA!lCJ26mb)cWldLPBF-KQ3oNB<4>%RM;FdgO*3ngWTi}c?{PE94p3{@z$S=%_qqT$cG)(ZMcwoDMtwn8+SZn4jC`20FKH~v_KT%}y7z=?T3>KZcwHD*Vv1s#MXg(umVhVP0bFhp9isZ11XGxzvSB?|N{mScd=?__W{!km^G$E$DYS{L+ny>?1fM<^NvXM-Pva?z9$eY+Mf$#Ob|DHH3m$%PIfqcj`!n`?esZA{RIs13KtrSx9h;fWsl=AyNJxLu5#dB-RTd^JY(v_UZuVHB)j$}1yzHao3s?IOK`_1}fOz`mgd_!{hF9W|-51z4H3v~ItLVx3Enw$RR>=>@lGaygKV9;6yoUrNuV7m#8!2tnme$Vf&L8o<&5&*GCSORry>_R~#Uklwa$#5#L>;v|8i3OEkGfHB+jwSos<OT<=k8JS)ISEzgQ+M;SmKN1o<&6`SDsuW8SG3-Ek%bF_UTJntk?eZ!M=u#r<-pW<S+F*{5o#<w=M@u_XRp_wPaNEq?HjirxxCz+VN3a);iUng0CGbCZ>-`%kEy_yWppdoDPNnYSK;UQ%3~;eSL2#iVq)D(EiJyid3;8KCr6aqc1BUjtbQg6dsGv<6cgZF?cqR@&G4@eM0=x@&c;#rB~zm6#-r;|1mMr;@Um{#<+o`x7VqWH8J)gbC5^JY-JUE{b>LpQaj$YKO<)qbD@@SiG6%%jam=~bp}dg)Azb_q{V7&Vo{V9X+9}dez#R*HmJSCS(eQ_p+>g8?$vnIApM}&0?@f;?-&Q)fUH4Q^qy^n8qyrygWWoLuv}1tg<*!#ecd8L{;rOn-4n}3kF<67L30SFZ;#JD<PQ`=Of>>l|2l=rc!fY-H#EIcfbQACRJQHi8zLt%9vDJoD*2xK@H&2CD#0lLog{F>oH#oArXJ0riJ$p~+1L?rL1M&C?hKL5fi8qwi{j!yh(*B(o1e6f8zMf7G!KS%WCT$qOUb-n-6RN8Ajfy~j$B}Nv`1@vIZ2uUHB=xKu_0m!K55)p`qO^#vy*60KqcP#Z+-mK8*;^=;50<MsO^UGp?sC>>-0Z$t*IdbBb`KeVPe7dP4J7e%HjqBnaoH#EoC-H=+VEl`7hHgKzBbG_;Mj+P}ndbiQ$6|<I7vwN7;Tr%2Ifa!Z12z|Hqm(9do&eD&hT524MnR=0ebAkAe)LZSjePh$gC*Ic(NSUlS^L$3Lx~Iv5a8gK$Jm9k=LRNNvB6#s%ghT!Kjjnq)K_&}(hhDTH>j89Ps40A&bv5Z(Doq`y%eRczL+?UBc*=ffW5S<<i7{x+Gy5{Wu<v9Xuwd?Y$C&%D}m3mg&P7HU-Bw$3HAlg-$na|0C$CPR^dm7j*pFbNE)(glOy(<FXrGqDcGvtSN4Yp$?PA*O+k=)dS*GuIv~Q~-30fq>?GRwi<sC}o1my)qJMd5bA%y3YTC)>5%u6&pvIA57m9-|X}s+2Y(}$kG@btf~XyhLgqn%5z`&>R*oG{XAH7j3hq}DJEZ9?#QYWsFlLrV0M#G833!lECcmLJK|VZ<jo2sqT-=CYhSs_4V7|NAO%TcHF}_*8H)Zv9FSte8tLkSJU<2mc0`@bH)_Iaen$k}_<z30uBFgm*(mwRpb*Bu<vW^%okEW&DM2}mh6s?m|A)vFldr6UChQQxNK)t!=|4$7MZ>_z8|7hzPqE)3vVK9lph7ND%FAStWwVVA-$PASt`1tbNW~{%JTi89jp3OGM4RufybhZv(rFXD{NjBBRU8h~2c@;^9TFdnqYLoTnYV$MmQT-L*mMtDv^$=gZl5P+Gbf3lHdA43W#5Fr+bD_gCjWu)4AvsfEunBI;K4oa#u>`=H6+vB175C}(SO{HLtgRMji<9;3RlK++d%yRC^$f|Pc0DK+|;vjOa(EM#T2wE>`3xu{VPhGB{=p;GXB0ouew8H+Gj|Q!dT5U?wCQ)k%pB9x{QihNPyt?AZC(#t?Pl5VUE$X-7vIg`Jboy#I+Z^w*VM+*u2@B5#cARNlO`o8bO1mpQ1SScs<Fb8gLh%ql-UuBq*#Vd%O&z9!a@iO&#*?S+;RLjZ^Z=YQz$C%-Z<j2K-lz@nxJbwih1)Q7`CADJPtJ)KOdkn5SlcPTi8wqMc}SQb3i>?E?Tai#;`A=Xe~NMi?%ZK3<nM(7W#ZUe1S)Cu0{fve&ZE)q&f$@Sx0zf_<Wc$10VA&U>=yK>i5x4GG`O=H*pQJ%LVndr?c^K@bwYsw!ml^!UHhr2QIaSWK2~i7O_`1+bVh<%h93cBok)oOgAM+sClAzVtSC&esV2onTG>7@<X8$>++i5b}d0+CCaGE~*>^$o=PqqdF!~;;fL(%;<W;8+Rt5poqcO2>X&8pAsJd{;zwdOSy0S%3N%E!4aXOLajjI9Q7q#x0NxoxVmOcAjK`iWQVpW1nIerE*rkAz7PiCH|{^8jEMNJaK)l-Vmn=&khWf}@*L3Ww3Vzd4Ny61AFqChbP0DBfm&dp;G*bEL#s7x?4Iti*i$gDW@TuXO9tntp`rh&7xY5Dxfk&{2KZr+eU1%g>7FzLTYDbnSDF78364077dzp=lPvW4dw+6WYAX$SUM`&7Z<7axvCvfby&yuVA`wsgVUH+)43xyy@ul~UYJqjFw!p81Wz5vU%uj4T>Ns<PU+RU3*hd_p3<$*Nr#E|@AWqF-cR<CpNHHNY4d!`YJPcauv_{N5Mx_L9az(%{_*(~%h@^aJ(xZaPP4t3=p=k+Ff>%GR0+#`pg+_Bim4fxu1%OhMJv~W#^<B-3e)?UKa%;on2Im;0&G`)dFo4ab|0fUaIxO)zyg{*U9I<>snZjQIU~IE@@7J-8qp-H|FKIHt?*m9ukNp%fN!{sfJu%rgiktcM_nKWB<)_7td&jIRH&C~OrHIYc#qs!qaJ9@?y6YBG(y|CULF%_rcTIsS!g6%P#%4cE!|Q?Ru`?`xM5FBZ3hOw30PgFsq}*uLG!%S%t~A4q0gYf>?dZ#4W7PUeL<4BXG?bkj8Aj2T*!3#w1%@5GqVzwcyb;+M(6Nna5jEg}q58-%A(BX&Fr1<Sw@>)LU}!P0f>5YhuCBpmWHhs^^B1uHV%jfGE)1QJLQ77c+~9YS^q2Sa$#>$O`-%hgNj=uF;sD9zmji?4L<Rr|!Q<0-s4ms52UDSxO~kI0;X=d%ldd1w?L>6cy9(!@$t_jGOwza?elqx=+P~U{=0|LIX&|BlEj>TMp?#agaF(}-<0M{IQbEPnT&v0)xJ4ykxu>+{JHt~6z>;X!flE|P4ib?mh44*3`WNSg9My;rGS}u&;YqQw!bw%@6j2XF%e{hIYRT05*NZ-8c4l&~w=zW&dV}TzG4RJ_hxbG-Q{+dS-2OsfA+AO=Oz_lM+{s(qpofw5{IWp+R6_!w%G3^~hqT0j{f~^-SZ(dvP#~q&n=t4@!xbT25z9ze#K*Q|9D-vEAkB8Hk95F|ju-(1Fm99FZaPSlT(UqC&_`Nx-teQPtY2UlX`GftT6%mh-m8>}Y&d(1KyW5UduqSTbMSI)P6O30?&92b>t9m2`4vCqh_#+!GJb3-5Q8)Q5vH666qF8a&-*kYYSYr`o7ge(bcMaI3Xda$U138!nz2!@6=ce)2^0BD(j5~a<3=4x35-D6(Fg5(pnC0KhLylp1{>M~(mp1wVB{LO&biESG|43l7f=y<m3+%t5T3}$vIML0`Vd7`z{Mrvs9z`Aa;Vk&(<6a5!;`=TlAooZv4vO6g?$+x23e9={s%cpSm9;2_vr{UG}X1N3t76`<#&@3-=J&Nlh`{#%$Q=M$v!y~0drz$Ft{R|8g`r*vSYCrI!TIo>7w&zf+s5+AtoUn;Fd93Sxtm&id)FT7PSJr`__Qb;0<es#zFr9`W|^^D#VG}_|A4XXFN);PmD{$X0!;Uz1$Moa2H8EU^ej(ngtT_2(jJad|+v46PE4PHmy}HB1$>5)hfUN5SLX=A6Y<6@``q+&+AxU^kXRXOh_$)L2yrDfk;RNRp46x+j^}_E-Kd_qgK65A(?uzuf-rZEi712$zHao&WD0!f$6+wi&%DFy#@v7I+7zfln`x{Ul3VEe?D0CFqKB<;Tv)9A6y2m3E=WVmghyoLDA_PAs_1tSXDx50^3!=5Ell8&d~Ve!JLe*V7)rJi_0M!{i%Q)1$^nJwLTNX5VtzoR^=!ngfurrSktp#zV;jA72`b)?V=@N0aGg{k*n2R<|Ek%iMj&ae2x{;syq;(8HT<J$aRwr!D3ttX6g5@GZW(UP7$hS%(687Yhe1iUXH1MM)jHW@PoI44>aa2ec?fs4ckc1iL2fqN%_Uk)wbi}vusJcww}qRfrj_T0h&$L?7wW28C)40Ezo1VqYZ~Gd$mbbp0sz%(S1jn<|P5(FNlVswC5cGUKH=aIH&ZS466eO#RtATI{?($r1A1QEX_CaY~CL6XIUB2WDP>N$|{3o0g0@Q=EA;Zvbd;6<JrKc5%QC+{HTK~Le;Zjd%MsrOBK5;uq`qIs6tXYKkQ&tKX^rq&Rx(>f#{fELA;35*`HqU(0rf<?IfhjHQiz?4tTERxBU!gVy61A{>%kLhov$W>DO%-uH362>Clao$}HwGt<o&Sz>&Wz0>qYzoK}-5=}g@*)et;TW)<covCX-c@Ne!)Hw!AH#*yDskG#F3<;kH1&>S^Egxdv*aK8jcH{caU_fMNHQ9w_+*dNP^GzhE`XNb_LbY<tYk(z3ncyqi2ZH)C5hFQ7vh_x9vS7v@^Wt_sLSx-MZKd{U%hlOE`GTh#EK2#tdcw-sBU^#J)x~e_xeOE4@GCR2B%`0s;{L?y1A$CldPYm^g$R-qWE0q7#d9)?3ykaZW7Q|9@%!2{06(IW0Ln#<Ds^XGlkGi{6?zIxBmKBa2;4?mIELR>A&&x9{UZb+$mk<FREkzZgh{$_PG&Dy9eym*8fufo-C6%v)_~Zi~C>;O{Foj_!S%!r#E+C4=T1cPGMWr>`4qmHRD+dKSsmFZzvH|tmwxn8LSzn*%CXpT}w%vk)E_WN}9iY{_5>ByPS2^ku@Mwkrpg;c$08tL5+!`wP<mnP_0~{?DVz&zPdOXTw?xO|dMZVnKVftv1pE(KeJ>LgjT0)Vnfp)6fwyD`}2LW0x!`YfOqYTn%H&W;^-w*3&89hEqzR?)SE)bS3vv8zbJ`?}W;hn*AWN}eKFazAJz+08O0>vwF93>mwfejU<QOiGQWeKH#90q6o8$Jjy;jGh3rDF?OEvB&;h=;Qu(P`{mE7n&WV^V3YxG%$J=p#Jq@h#pj5)Pa!VJ!wURD=u)2Ck1Wel!B$aja7MIl-yA8h}N5Rs--9@n5U1pKXWQfU>UgqPbXNMX%L*!0l%}B4b)=fmlpjAHsE&+#SU0iS)(5y5B*7z!?`Yn08>{QK8tcH6K7FG=56#+{qmQheoN$0%ko4Fw{-JHl7E|PixDCqG3>i7Qr*|jnktFu~b1^=(LmB3-J6Nim$6AsnzUo=%0hqXAX#P<K;FpZp2EO1UkQl9-{B<8O(7*c1@$YgcV^}GogmdZPxr}EhM-`u@#p?Akp)hLk>~Usa5u6hCn!{jLkwPfq-Px<RX$loYvBlLjqB6#LS9cK0G68KHC<aVCIUTTVp~X^6^2tkh#(liXu!%>saP(286r4Uy-?jdRiI8r2YADayGET?K2kqLtLJjBb19wJ;p>Rs5Ttzm;EugO(03x4oqmNm_y>l4{_+e?<dw`rkoQ)RNdI00)Jo~{WDX6w<Y2-1|maT$ZWjfEL5;CLC|WD&}749=($)fowG&^%elpv-8Aex%dD+ilb*1=s6j6jiJu-!>YuAys8w~v5js!}9m!s=_6Sj$lH?3rtP@Hj?<fGS2>VD3o5+v@F5r*krX2-G%}pO|U_V~Uxlz-+0d{lA+)V5+z>`E_N`S!BzXzcmDHx9F)e=LX@t4Pfci(6iMl%3a)Jh@6f^m--vX}xOVPce>O{G%uSmsbCs4o8ihO<bZ!Dq;bvkN?w{4Z{PVl5myY)5mKzgVUDgY~N8?4!$UcS^=PPGe2Rez;GXIm&0Z%RR0Acje$%qZW`~IM^VJ!zLJQ3Zp$U)pA?)O~Z2D#G2DOZ$?L{Y*!PN|M8=-_BRH`W#ci0tO*wEIo$Y+i_X{0ubvQ)J`OjB*6I4hp>)iDjNGjA6mPw8xe@pKe#0k-n{GJo?H7*j>zlC%LB#QhY{uZig(UrH97UHCUMfRf`GUF&T>XNmh-&Y0dl)Sm1)2=&(G6e93c!G62cV%aNKHq1U4yyqNVpH;1ekk64c~Czch&@9Nq+egATfIbpaa1;E`1h=y##qf==VGCO=9f_Hw-8aZWwPCg!D=l0e5gPo+6Payi5Iml`6v}ZPY^tjo^#{BqiP2W5v;Uh!5txn03K9ETOGR{$OZ$zfI~Z?<q15og$f&adSqj+YV1W)NlU!IH42lfCs|(mx_aNe>S@21`p}Sf+0UpCt9DEu}$&Me49X(qQ4hKR^j-wwKR+?M{MY%$bg-<=h4G28LQ7mREL420*FF{gQzVY6}qKO)mL<*HX@(PH?4*MD$PndKs;#QZKt_dK!V7+h%$voF;KCFumN;cf!qvNeH_RXW4K|JDCUD*OkBqRt9z8DAezyn4U*!7=%O4)yz)}emalUQu#oPkG!7xqR=b+cG`XLd>e<c?N*!S*2hEuYiLc5}zzXktyXSwE^;WLohR>92(h7?O_tOgcu8X-r^5C|tYcWSxZoWd|u>J77KPSnW(~UXIO8caJr0Emjy)f^6oD<_0WN9g4{eE+~9|X9_Tr<3E))Z=bTKoW{`ma!xMp&sj2qU-Rq9%=jD8-<q5y+yemLCczQ@Bt1bFVyX;i$pOr%o`xjt>qm1wq!Xpj}sZotncavCwBmC@QSbwdi9L3ao%4!FgwM{m6bee(_SAC0*V`HY?*Qi1A&50d<!h2(z_?&+6i07W=R3J;9Fh9CmsZjpdO6Wp;Y$yB<kNyYh%KH^}H-;`V5(RZevnSabeAZo67W6<yPD9%?Lov#$pt^%sr$ku;Qun@591XmPAW@GA6GERMC_K$*HRSsEOjS?lo9`6-6FLgO@w&tfXLdUGy9RO`NnC6a@QH&7nC2^b<8CVygN32iqo)qq|p$rQbciB!d#JO(L-P`HU+MaYzEV6X80)kl*LP+5>z)ZG%JC!{Fk=Ocf&QaZHyePps*;>JF^7S`C{#8Va4$ikPj<VdEi2Ar^sr3j`iG9o<zzK<{{Sc7k=oEu;cZ@7;7;_YleQcz$C8}g{dIF^7Lt_%;fg}O?)v92NQ=+<V7M>_Fts|L(kqvnV;gMa9-b)Qi24`j$v+_PRlmxLveUI6-|Ek)@u{I0fb7wa}wCiNjh_g53-|E_b?ny%9QX@%naxEyp~VCGa=T%<AJKsiQYXDF3%d<<d*Wm12Mtw*_yZMwDK5J?`|0sDRV9Gh>bH){>CfY&5e+cf4r_`Z;D_Wc`7)ba7O3)u)0z1(apj>=F%+iK*2Jlan#gNyh;VeoBQweL+2;{j~Cmzh;o7!hU<U976-RJ4N0M)Wm5U$XCqo09R_fT{DdksmD?8#GN}+xN<6kt<~8uGCb2Dr)mae4`fnl7I!c4-1ckp*rY)@f1ET$x29HtURIGe)BiWDj&h?xn|G&Uh;o~gB_uDV<Mbtmm+(1mZLko<Q0ZcCwbNhsI`J)C1{&?lZEaQhIw31ED9hG2wUVHaBV6t^}LZ7aS6bJ*m;H`KMw5ICj(q4!!n$JSh9<DZy(6m4RAM(P=e@_F4jy|45k~kjfO;`E`)FnL<7zY6;nkVq{w}O#doLDkaObGN{i4GZb<CPL))UO*<Q~gnN&tt>;VYIL==m#OsPd?GX9y4lF=^TlU`kT3;0&(u}DCe8`!ei%tot8JJzy=H@?kC!b}Vc)pEqZ0*k+;sh{RsmHRyD`EI!tp#D9=Vd<bL2uE|6jER@&LCj}AVBF+hJfeXQ2tnZu12Kx|=vHInxv+n=Ii4x{NVz;x5^4Cwf^D2b+$yP;><k_8AHG3I$9;~HS*9JcM2*tNqp&$5hm!_4N03cs%s@#2kZWj&TX$*n`@F_SMbcsXSWH6o+7&?>Fiq9g-(kQN8M(nI9d>WvP}G&qYuu^xGVEeQBz`RE(D~1oj?wt-NUmc5oF6S}xC5LB-htpCvz^7?nW;~H;EDW;SOV_ZHC>!U<?oLXF)#LaNzhZt;YxRpFhaiyeC-~UKhbzPK4&ZdZm*%xP}eb?bG;x&0s}cN$*SEHwXL|NUC3BiddnS#*>Ha=q~;}Wy3}20P*7_$l_4$fR_vY2eRHAE5ra?vS{i~6!7B5i1~Z>ab()>?E;|SkWCY~`6Dh#uWaeu8l>7LCdTuEk9jx%wkfi)-j{zoh^EH#+2LW?uGu5v#TMmj>r<tu)PHB+`eJ}JC@Lxuv$J*Dml=2bt5BsrnYw9CU?ZJr7t>JnScX`Ynl27@S2G_>qy~pYYQq_5J(Vri0BYA~gjU2XmCRwtH4GaiO`&z?>GO7Fo;??TAg?W^tGazmf>x%RohwvMBGQnv?d7&Gnm)$`uUJ$;}>T|95RwvuqexT@Znx;?`fB>gIspc(f=UccsN>;ATjUnoK3niuhl?WQSW|<LVs&a%(q^U7Q4+3DAV4Xjb8#@7TYNJlP$YDQY${Rf*@3ac{?1n8L6a39!F(d4@1TUbk-F&B>tt_%v=PM_1L#Vr;M>QZ`ZO2S)`dIz&{XQ|@`I2-oDDiXcaVNbV&0FD;HERK_(rm?s_}~%wRyI92f5DXMTJahLaun);Mhre4!n~ZEh4CP#XA==d)GcA!iz>G^%TJHc?Ee-_s*>`7DLvH}_nda?0I)n`ugzTryPk<G9z-U!LfYL5@4P!zS&9P!UCu>trA%HJa)d$pXRxX6;Th3DgK=>4Pu;|=OF@qD1W539Vc9%1p@aRPX<=oivG>Bm(<!w7#B3!l)0rO;Kw$huD}!sv4yw4>T09zLuR{i76o4JVC@xQuZb%mHd#z0@I$s=$pcsL%^w0blxvCym#<tt6afa7pk+lv;k{k2z$T?0^qxS2LM&nx)bt;<{2cr1Ln^O-SMKHvt{GJo7=@ovp)37F%TX3xf;*H#+jSa>JmmwE-snYDGalc|k&~8k&hM`qi=l4vbLLOPMY)vmzs3GDuUEwmMZ2z-XG{v6>iVz7Th02O<$FfO*?%8N~5c6~%tYonk#<Wh2mrU4xJTXn!Kp4G%n7*Na6rTa$zYJ#No~Csbxtl26OD2AT8Tm+~&-u=j9)W0p&^S)6KVpnf$T~Hu`V@uT?8#e04S@$;{IF@;_F(QKu%{KMj{M^}q|DW^)WRdbuQ7!y%eZYEY^95fqsn2$PJ7c(r?}(m#>jT87{<&(P5+dP3sJH`fF<VxOms!ptLmdoA7G!%R;xC?{HF@Qv75l__O5z&*>aX&dF!OXMj^`+>%9fHOqta@!w@k~o+~;Jh+RHi*a$HiuqM+Tj6jFSm1tZ$wXN-?Tr52Y1!X@wmC!E08`2R-sIUbqy8W!R{k%`o-$RjcKUYbgp892T9I5b9WhU_FejQZ8_I$yAS&zX%ED07N!F16XhkqQIA>T;X50}TnHf2_8fhAFyJXIZ)^vCjrU7NG1r;avcftC+k9170P!eC#qH$?E28CC(B+|q-o6-hAZiId<$zwvP2J*8kGd|}|>trVEvlE6)3NG}^VOocw{zIno$;SChbh=X?tl*>>eT498)UtD-pY2hIa645MUme9-!TX+$de+q>%atg(cR}~BG1Y3t^VN7`1PvRpe(4)jnff*MJY8bieI>v(hm^C-;<x6H6!L16<*>&d-nyw*RV|bB?7?QsQphmJSXcF_q#BcPDMZ+|wkrMcsWj}N+v&*{!k<xP7i&CppG#fUfPrfUq#nQ81lj$yV>^1sXM|-n$=<7pZ!BB$NiPTbFep4hYr%Ur^dQZuonp-h3F-33bU7Xs*CH9KvBm8&6HIyGGS4Aw7UNL+&(#SNEpo%?-u(!Pcz5r;yHniDw&76C^#J{M^#<Q5PP`@ykK!h|D!lYAUtldR|vWod|a58t|6kdIR3pzr<#{_P(&=>Sb5&04a!(*6qAXV^$4DZ4R=MxT0A-pg7|C?;swiyTVP<!dk6(jw1-6zas%5Jum7HUA<!jxS|X>y5LvO%PcGct5qQLgCbr%`KK0BJ7fiD|jo{9C}-ckPWRxYhc-N-2Wq)SdHVQ1wl0PY6}fg>yF5|3{5udKx7~AUW7_s6`e+cfzIjnsB=Qvp6Z4)7eRlmS=&8F3iHx1nkKAK!6KG;C1(JbnO3y>>7VxZF(linvl?HA53-54<=f!hGUJi)L*E`pxMt7!%IE&zjIJL6}qV4nTo{k=A+@HB}Vk!&DL@-Gw_tMn;(=Wzh<&%?nxWV68M#T=wW^?PGbBTp1A}>X}rxy5(UW|^{g{gZ~8_pAW!ljSJ)V`4oCTuTB>u2!Nj8jj|S8rTr9Z5XcAvcN=-iZIvM+Do4(-C2<3)r!rX+6#es|H6OW0ZgY_)f1H2n!-gCOE95#C>ZvVH$^*C?1<k{r}{$ax=b%m4Z<tt~s@HZG8ySV<yW2mtFha^Rr$`G$Vlt)Fa)A@?xnDduF`Y+v`^-xDmmI4q7j|tLc9tCg#w*1Xfh2vT>x`F^w3`Pk^TX#OUK*X3zO{eexr?a_sZCa!4th^Wnk(If6ZH7RwF{4D);Ky6Q{kXPKBJfR>BPFDX>cIHefbM#O-YjZuVq%B>97c&saQCZ|QBYuD8VV3wUK~V&KAWIk3L+j}y7;Irvh<}Tx1S|HS!T`v1bY@)8}cS0`(28=sVjti1?Z8v)^d_+Au#A{M^sJt@<op48R5YOwu+c&v8v#vNv<8z8Ie9WC5uSbA0ZYXFq2{AS_~$#j+Oi;5tJO1Tzw>dIiZyg&*KQNpE>P{R5TT$7AjOV0dZPjhDt^j0TCJ17~(Q9ZWC4yXUSDYlvCLVtxoymt}4Ad+=mZN2Mcw`0~qYsj`=VQdKhXX*luz|1>g<RF+$dW=01(WZZCbX<wyh=bzc#U*DLI?z_QC}>v81)BGBxg6#I=F-Dw|=sB#OPIIxW`^95E)RML_LhGA1Cv(`XkpQ>CYR+3zIH`Z|XR@sZ@u#)Nu3Lt`|4PnA12T#Gy6Q95&3&EbE3DsPJ5)lT{AvP?5sZ39Q-NZis3PaQMn8O2bw(156M=gXc{tWmx^N!9r;LKwGmfMHHUnHSnp5l{K2Q>m#uw55XB&)I0HxGO-!Ow*eo0rFtV-w+bBOsa-y^u4a{BYR3)Dk<yTsLXP%NM^L!=NkF$;}uFQ2KwLz#_dMVeT4R>i>!)Tr_is15GPyxZ3byNX7EWsYCdZ!<ZOV*+i2gq9te0aQ`oa9|S?Ph#uf}pLpKDm#n_4eINE#4_q4O4R@+gnKQYTsxHH!XBv>V{^xs%P1$ZaLO#IJkQ4oj{mYN<E?tXeI>0>GcZV+9DVe*xvW0x@N4nG((ZlO4PO-;Yjxj8?K9emtBbt}UB*bxwJA|bh2HaO!(pKo<K;4vU;X`dFhF$g@a7#A*?l{)zfZ%cC5iXcr`hHGTbL1HyM1KJQJrdx}0|15%Z{3}Hh;lrKzuhdp4VrUJ3MZbq23}}*Bs;tN#pJ$)NdN;i&w->cBZg!kB%-WK2!bJlB&fR-du+H})jV{JG>Ll_&omv$>9}_2YNSe^|D*EtJ=gPol)&885pJ02;&@(DUGApsV9p94Bw-<J4O)`sHIa=Nw!3)x&;OrPDx492CnFK8Ko5dtl8ADAPk|nX{g=0{^6k3LKhCwiO$7u%j+A||6@$)Q`IUz`2@`(-(nMx!HQ|Cg?^w1~x+Ay(^VEispx0VmP#xs%!?h<Ed_8x!VFF-`o|nqvYsl*0M<quyU548LSu*&qDDi(b=@eujC%#ZK<ABT1ZS$J?i{7s%uL43u*viVin}0nqyR|VknoCuxTfYy0SObOsRlZ5!QG)=85^I~^UA4|W6EMgXDdPk{S-TYGw)aX}4ITa6<y$F1Az5)=z%tMiu2SI*6-<RBk;DVq09IWBxdDH#838*6<jv&PA1YbcJx6m3gw0ig4GZ*x`|2F8J*oo>GX%xS<NNll5;`tfDz*^yd5eF|_i!(A8fy1fk_r`=&bAN(?k*qm-&a|n^isOOHqB6ioAMdHn}6k)rxfQ=>LGIIy!3NnAvys`-4o^w{VbZKDSR4l{qbZBnO^z19Ss`J(8=Um1B%G4_r+42QC@K!^?>L0-NP(}n^g<;Q6$U<<=@rD8yfiLo*wZt?guUPGk0>(?$$BR-2RezWMkTaBJna+cRt(6L2{FmD7dtv{dTN;(r5S0uVco%zFh~#Tr~!(!EoS4!IFdC2go-%W)4CiZ-^1yNG^9p$>r{x?Q#2(tnbr*scXUvSPJ;!9q)<UHr@UjE@2buNg3?ncBANDg$UUs@`gZ(b-7+QkkgY;xeXjcTe6meK(Bd?iL+=vQGgJhel%4Pj3L@%YlyA39quX>XZ<Zkn03tqXYApckPlONxd-q(M1WnGkxo@<?kHVdkRbU43(!2B=;b%G&;dG8co0C)(y9XhU;3cZJQ%C8GG^ey$sz7;aR8u5j1)0E)8)aGt{dzi)Qla62yc8{_LfpgDN|{?**N9r0$)55dW;J90RI5z05qK1;8_<p#4y*mRHz|?`EGk#jvd=7wee0*v4z?6#vgESUF2De3<G?5-u@NM+*^mXy;DTJkvp2U8kSCd`c-tj5RnF@D;-2cROS4T)+%L=sL0;5m>h&ABX1`a^{9$`1@T-^st_q{t#<@OPM|%gen<Z6i<A}9$n=mONzaPZ8{&<Arh>Rip67*JE2688ipv#J8F&X9MD|GSDQY>PNB3`sbjQ>SLSZzVlT?ZYX12=F@U$#a_IYDvta;db|5`+`!t$i?7!sG#oTKS?bkhdRdWBXfZ~*J&;T}r)a8TRP)SH4Nsm=)09&?FTJUfshkz?EHxww-(8REp*o-_6MW1tQOB`g6*A6O(k0~9GVp-68cfuDyvn)p$Zbsg^OaNV3B-(hGuA2jfX8M$cTLsZil{SfWlH?z@=6180S<<$7XEwaFEfXto<<B!gnnv7{UPMJ+@N-ABgn=WU=1T(w9_0LM9)lw%fI3GC<8y~aBeeLFe3$ao`h;f0xj^-mn$2A6PK|#vMI-sbKvGG@vi@`moaPi?pf9vtmnE$Qc@=q|0zZ;2e87rMGFKSqbsNL@pemNZTaHG*L2PQ{@7C)+sm}8raEnJDrC|GQTm}Mc^4MPnYb&g%{9pu>2x|h%8o53F5pFOh9SN>EXg(162w8gp?yM90dJ|ta7MMDv!`4uMU#HO+&!AQ0Yaox6F`O~I*f0wbhY5xq`eFa}!QtfrVwr#y1wQ|y0%Fw3Es$YM%w1(#Y^bc*IlETaP$J+eUCTqJ(TaN3DJHE4}2V4p|y%h+#TeX(kWozZ;Retwt?nTT^TSF(URZGu*kpZGD2%C>qX`e%AW@w)trG2NX9Ms&KkoNayM&M+vIp1VKLLy^T299s1?Q`k*ANOTCr;KGq<E=@Rp8E)#Yu|es7xob-rqtc9dz1g(3LYD^vxY)+Qg+~asR9B{Kng0E*u>6ynL0|W7wZN3S{?^oo(3UG^zdr6GU-%Y-Ao6@6V(c+0zsfp3Nr|<v}hQUpK_S1#p=n;5#$|%Or=xkHUvRo7?Q$himhCsiAcXd@byBySf|<T-%K9?N%y?;{&!RE>0RlQI2ekbQ;Bb<7j%*S#|1|31g=1knFW4(L@+|C14;#gX3?e=6KOmh(2HSRNr{O|7}W7Nr8+<oYf||cpyD2<*lKaD#1<Gq6`BsDP^=M=0xhC2g%iwnkw7Ucc$y~x93&7x00yKGMrskY(<wua#djLL7lyjDHoi-kc}F=RpaA8>L-qe>_t!(Ql}4!48W)WK0&^e$5D*H6gyN}CC{!{Kg;agiK#7!0k>n;(Bdmmo21#N70tEmD000000021WCsIsFvA(FH8|sZj(@n19hJYbo%G=N1<?(WKepd)A>BCNTm{Fo;3_~oRv*FfiP%gaOGGj2@lH-oF#$eTN5PKAPjeWii2k@?(%PJWV<qD3}&C=6ORZ|keEgxI6=5P|aG!XN-Z14=IzH_|%fec|4vdov#EA3ws^p`DacKD*dbV($1yJbGY3O?t1Q6TwFnczqgEv&N#dx$?s$XY0J$lB-E2)SCNMPXHrTvR>m?hZyj(C0ie;`N(x2YVvX;=Co?*oPpkXfK6u91_0QzWm$4V5nv*RzRVVIMBjNipH?MvvaJ2F@G9WU*Ihgl->I1g<}oAx$FAq;1;gNdK#(N-#;1t8C*leRa|$cgeN{rkQj_TzlF^nygTp=5Ms+#)6->?WzPN->8j&AS!55gNNqk@SXu!HDvqn{-9vZQa&VZF|ND9h+g%IC=!onI#bfbUqwy`&m4P992?86lj2IrUbGL35mbB8-nD4%$)iu0IKL!K&5J|{{!hW-&jo6|lXN=%*khGdC=X^s1gTy`UqvOe&dkbp_<#L`-O*J}E7HaZNu#pD>QvwibLF9H^g5gO_^+X^dZh8vyCP+4_V+Kuh(QX0Qk89NL4_B<an}<%J?nU{x*PIR&CX+wg7!+;V^Krx!89_3vs%LOw2_~|MlEF>#1Pi4U&<Ih>?B*`KtJ$&{O9+^;?Rla_Ru)@a5dsR<(4X*t+9y_~`I8J|#4d~uMM%>j;kVHqeCW<=*niE8-DwFQ*6|k+P5L_hF$Whpasqe=N9H5_1X^T3!xG_2+kZGB9VFZe#1RvBVI(7SQDnS}`O^dkboNnP2_$fR2{4Bk0ivyKrv-%!P_(c&1&LLMGa;XXYJo6`D*N!>A_Gk+k#kt?Bd?10)L`TeFT<TA^VUAMoU9ib!F0?zcv^v6ueue<-?pc}kfvqO`NOUYT|u&lt!h^LYFWrA*%{dH6?Z{U_)0*+t0<`bGLXH4f$b+VKO~X!*mHvzmu7t9;NOnSSjANiOl(L}NTo{muP91XqT25tZL5L^c8Q@GF`yJ~h6%D{rdM-TqsrgSA5;<1)6<QBmeb96G6^q|iDQBv$t!$zwe&2TZFRzjMR;oNVqdpE^M!>P0JsMPigCs{aFQz&$ILlJ*9$mkuNN%5x^NHnC6QMmnzP9mhC1GtlLA?7suFcvE!uH~363OAQh*V|(_Zi}^-Zb{J`8C@uB9qXS&aBqAXYAv?Lwyg+ivXx{@W6!N;Y88b&$|-up5FZE`QwIz#~xlQud}ry*znun}#U84Lo*99xAgCq|bg{s^fyYKl*&u!GNbIB84gwCTDz?)1z46TuS#{<<H<U9%q@h9)Yetp*nO^99n&nTEZMb<$4Izk9xX(V6snEKv!0*lzozanldE0;&qd~hU%t&Ep3)oeAG9Fg>-WgEIcDf182cUV2e~xQMgb5(2v6W!xB0oqMr9gxC&hUyD$vFl!y`YD5uKPhXZu5Q<H$1tTRx8Y88NQX%+6jp3xoiV}WAn>+ls39_gQ7K|Gn-qQ-1Qhfa!Emvo{%*h@i|MsI9qO8LZjUvq9Q-&Y+jMZ3^0rHEB{owUE9pXi}A0@2wQ=Q8({!7$%JVW%=N`@Mos6-%p2b!*f}1N!7EPGSN?A&NV4Q8AnvJOm}WbvWWyWWANAj&RPcBx>BUE)>AD4DB+6{9l-Kv%c03)@M0<;OiNP@L?E|M7=}u?`Gd4d*^hv=REkdJ6EojXgo&vMc#qaPnH-i@ym4OYbFXGk<Xa3bj6`m-w;=O#>kD}(ULqW5D0(jmgm!B;ajn|5x&RdVA5AD5rvYh546(`(5628bG}3Ev&;;k<H>dRArmfVmkIbAv{){*eZ&}v2ggDkUYEISDwi6Nm|gvT3CQ=qN}gd<zwBj@nSo^6ynqF0*clsWUNeP6@1Xf#Bdj`u{~FasbUO^Cb=rBTPX9wZo0ukWJj#lqZ8(p2yrB))fToM00o8T}qL|m?F|!44Zse-z?n826KEKt73mb39i4Xw{?&0zQEJ5Aj?vneC+LQuAJA?cSK>nZFop=Z{W0=p)WOiEnhl_njiz!<MMFe4BPE^)Y)X|<0p*ciLBBx1W0zSryCSN*i1ol)r2qj$0ZfLd}8IMG$S9AKfPa?)B1`$=Yz?A&G%54~xYgJ#}a{;ti*|xu0put3U&M>~KAhA3w%YWg)(M^Z(qEL|eEKnGl9^3a?^X;W0cA_Tn(#W}~Hq<{0L_AK6sJ<XI<A`%bN_^lNCdi*jrsA+jEUI6z>DZ{k2<=+q5y~Wi5$D8z^5wPbrO9bZ&XjZ}LMdG@;|idStMI9~1grrVWBarBB@Ql(%hLGJ*vO(CfbaJqI1^OEXTVGUCi#>jEm1$sFJC;jQR}3l$easRku_~}n;XIQ?ntmIT)&Nk1SBz&Dz>Po%vz0l`U)>`CZ8HTfH}_c#wqPJ6ATbkNxB+=LN6#X9Lu4lThPKEzRnd2$aArjbITI`E3jwngJLn1kdByj={PCYBYKcSe)5dsQx}Q@1r4D>uov<mWDF=0WoAH*L1$T?KVktgJz-u`C?NYGnda4iEMb&8R8zep*C|u&(K9ZSIV0;6bqc~Q3C&ckVk5>f$h>QODC$f4+Y-Akm(}5ScU2Ed4>chT(q@fmL_FMc%K)}6&?muYL4#%K|Aw6m-aVpzHcHP)eJC{W&g+ALC$taI6t##&Qcpsz1CVXD1H`XX;nB$kB#Xk*Y@5W2c0s6Cn%h+7{D}D@z(*t8!R_l}Fk>+yB;pG*LlV8N>s)<|$_UcMvpKHE!CvDUb!60G;cnuq80_KGtPjpy6e<3dc!FSCP;1Z%)x>aLuVV_qmDqp94GoPzw$P24Lk(7kAxSTbB^Yd4)WKnpL{&%4Bqt&iOe3q$>sv+_mtlzzv=ap__3wsseZ+M#mG~BVrM3t$>M?(ehOVi5?LFKdcG+rJgYth)P`U>uENoi>X={RsL<>)7pi$~9(8tDP8WjXfq3seuwejf?A3kq~iWMqa_E(IE2JODmKqMU|dJ&7LMMw#g0zuM+Gm#^FfsjY%CsDh>7Ko&Lo`Hz82Xz_>Yvjj3;LxNt-G_0o3W03vPs!$1Cbfu_<op6wE@naLLRvZbxD`e&2dd@s*QFB?=+w9A^3ThM_RnBIg3++R+JHO{bJMY&bcLfO-EaVTpm71$QX79wD0pLgWyMvC`f=Z|bZkCGr63pgQZxTJdT;G;_3wiOz;0I_<2+s9MPp;Zw{h{~phx5|bk8}#v$fzx-13eE#1Hs-)$Ssv?z|pn4>X^NZzZ0D!$$7_FL{)HJVPJE<i=!Rm#j818~UR{(qv9Dd0l^+(zaq3obp1X1KX`^BA)IcqJhxBWvh!wE_$bt7a*-yC3@M?p{NP4@>}WB)z-cWu55*1qKpNLDB*V#6bT+&Rni<tnaiCjKtD6asODik(Mg(<rhew%z*fu6idR&eJNvKwR~wKsv`~Cb>2r2A<NPX>msX}v!}Rw1SUAurcjVtm{?7CpAX3^h8RCxU3S{=1PZXpV*;{W$g}BZsHVcUX;_z&VZNNC3A#yJ*tB`YLuBniqkn^VV9jO}-15cqMgcGz0vk*ww5e746aLu_RBaeN!4#cAQkD8+xiEg*DWW+;HJ^Y#?c)(yp1H<liH&W_3+~O8}Ri-7PpAS)RUv;QeY?1W9aQuX=tx*~70D-uPXa0j1c$1PcS_pc{JBdW`a#pO-?xUCVaF}fEydS;a6->GG9HmLU{yTdJez3wFrKC%k0N~qo@)ThAttT~6g9l+937H>wO(O%mfxQOxS7LX&e`BC4WIdb<t`kPsom7dBn|9*T#k_&aJX}+oI`}OL*Z_z({d4&?gaR+f5oby|3yE#I<9kwIfTQ=3oYY8g>3v*N!}C?Y!Zo;)_XC?w6op)TiAAxp868cH$>t1UUHUqEd{_v-WNIE*9s|~ZMG@Wt4K!L=1(z0B1nLiu8ICh*lgs|-60O2fe>>p#9SrI9G8(h3QO_bw#@@|k@W#^6w$_;l$>sJ%8B4L!Ca7h8Hn{}kQ}h^ZJUlP4`TMUyV0g+89j`chkJVe8Mnj!t0!37zQGYFGhsC5wQ*l863m2dd2{<SpUcJm>v8<Xb@-;qWg>?YALOheEs5b_yi7NV=X4Bg;LMqEKxm!hiB|Z>l*smBp<{+46iIp-z6L%Y0p~3oQb;_j=Giy_Z_K+2*2tnM9a@_0{2xW08$y5|0;V~^n_n3yR_W~A`1d9#x<az^n=7r282Mp}!7vHz@w_5W>pU!-^eE-JNKm=Oy8VEDW0=Ymn!-IuF`hC3Z1i3=c#(f}|?HUB7h!BF*{FJ*pc{g-5HDn|qj93*NZvRMhrF+4~%4G}yzi_$>u+EgOKE&gFkm1d?0h_DCb5of=L*Jpvz;xKxAv91{4Q%~nuYL5urki%qXi1uSE)%!OY$}f!g2aXg#tXU>Dc5#Odic*uT>=o6xes1m9*Ig1m3cdj63v~}KM}It4!J)<dgdq%kkJ(zZT2$YM~fH~iw;?YAZTB*6Zv28-SSCzW~^PY7!6sJNsZCz??dhCI$e~^J{#s5`B9><wcs3jnOScf!!`Al_y~k8HT!a=ZFGXT#CFL5^f*L3@*_a1y`bRq1<QAG!OwZHg`122R3!R!)p1fom$yj88H5_mh-;B^#<yh1q7E(&X3wSwwrXpd@ac34T0qJ*26J(eFfR=3wH*B$MmX0yxv}j+Z_yoX-VbF+&?$vR*a%T@hhaSA{W~c}5laDU3plc*&abes=I(P!hwQjv;o?9CuOi38EGFgAL#f5UF}rr1-9_meGHYJrtPrlL4(6qLjECs{sGC>N9-T9GkMywFDOjS<-*$#Vs58VB%=McR%srv4`L6(|CTbImI<oGv7O!fr`mme`pZL3?tB$dYf1cMmZuMt!t+N(Rz*+2y@iDU2aq!`dwTjR}xXpxfno~>W9>YH(b(iEf{T^Mt55TDiI0%i|c?Fwm(Zpe~>wqYsaAYm=pA8#^<vzPcL1hW=cKTFGrQf)`@AS=r?x}Ynmp3rs^!Nt+Q_$(6)kN)h)N1MNuc$UQ_TaBozAaCo>ww>^*JLpmsRHDNFR0nvy{IG17hE^~1ih%DyirY1B*phuB*x=;$vHr2{Yt3LzlX|uUL4Hqg@Hnzh1g@*X#!c)4$p0?9W3je_Tx|p7N3Yycx+y?IqUXEd1?8X^1r|&qY42`ZJ7X+n9PjN?YEkh#K2Lnb7OKIiou>+X2UwMsR0j<AZThXR@5-qwKZkcK8!Y&5|qLJa5WRd0A$d1H{vrym+`-5{)+T{VN`l}X!<tax9&3$X{yIJeXt>x)aa}B;daV(0MN^!3h6V;LQ@Pazg0<2-h+agaHp)wALItuUt_~*Y_=5f3Q{RhX$VCA5no0YfDPAVb`wIm_;d_6G!Y0cCQ=Sx)5p#g>iGVMrEr<~csO1FLTLW@Fnll~5;tT3X)8XC&>NjUiZ${jb%`?)!}WUnIZ^GlZl^-X@RHWUS*Nm!%&i1emp2w#Ng!z!ZFC@24)ocx)m95GjM85RNEa^WiTkr+wVPaXqJ7^)lP)3W2DCqpBCk@Yw<scAiDhd%9TW)t;IcH;(;s@QJWxO+K^|x?rSggKEM@qJ!!r*Y=`T?i=qx7$u~051+2N@-9RViDwG2W{&9N%pP&UrI&o)=4PvjZ%E7GX^fYej`V3EqOu8{K|ZT2rox1LnAB*JqjuD_rb<y0L>k~@;@X|6Of6CohV!Q#ebH&)#&pkj?i<5KStkV5_n><ioHZYX1-Par!p#O+{lsF?u9K-kL{r&(ZFYsV09Uzm>Y^$E%RBI@_#5B<ww`n1@k^~K+tF-oUhNFW}uxecdH3tSw?c*zQS5NV3xIe!lJlhu2=9SYNZbyCv8t}5zJx+Xa3UeW*Dn2+z`lNvG+)x+h`YQZ!%lay8{i)tvLE+HH>poor|yS0fZ(5#POGGclegj`Qaew=r4_=JYy>L7-w)IDMe8b8Id%J0uQ$=%USXn{gHtjoqn5tj>OXr9ECc6VKc+}XWLt^{RDYz!7zgmZ$7f5uGImCBvFAUN}pKAS+qn!FpWZbnpXlV5JCdSRf781t1{aM*0GM%fdnGIW6~ZAm+0m;O_ynN<lX<);clW(jIYvIPCK?0?#$hK%SG387+IyaUjhU=I(1^G=}Jt3abovF9QBn31vAQF*d9e<co-Y2SnU%&X{srNXt)LQ1W52?3WDS&<&GBq;8+=uC2Wid6*eOo;(Gi@RmX4P$Y0yMf^$nsy!^vz*AubolLE)A&PDd2P#EQxto1_eF<><7M-F91}gS_Z|UopO5ja3xI`xY^4^9McEVgyN?}#rQ*EN3cV5H#g0$r5jZrCPbofz^Xm%;^Kcy#=uCWh6=~#gC0uz9JF1xBD(79tFPVUN3mOr?EkUyB{P~+L813as&H=$tK@~580MkJ<A^`a$<HFP?F6&uIi;G5E^sBiW19up_A$-7<W~y{V#TxkZE)h?QA@?rk<!re?c32aZBMMdOf`BP#IX>Htc@KdW%26?e2B!iJbnq$M?CaHlul<>fFaIQ#o?pS4?9gndIz&+Y`^FXs^I+!T{B$Vq{@UZ^el9n0jp3_w2$mXatMC)`)7j0NI*08iZukH+!J0k%8h&O|(H@69vcrz77i4>u+x_1y$#&(XtL%SRlHA1o`BJH7B|G%B%wmt)PoQSK0Sp8dV4NF-HOoDLtNuJ4dUV@QM`b>d^rQ&rUu-{c0j0-?w+t8kTUZu<N8me4+R4vP)brY`6zVUbiN^(!%p(*ETH$JDu!r;{3<@{92G}z*0vT4rUa8*LsNA+wYlo*q^AG*<ZG0D@ZKQ-&<70T2Ztrua!;|6UP+A;boSoI&CVUyp3r&ykw-fp&Svl*m2NTywS5^ctzer__23eZAaE8|6$)!@D#xcXFNmiIzNVxyz2Es6A;!8uc8yTm$8oeJ)9-BE9kJrdzNHsr#P&1!7f3t|FN36gKdH!B5&bvtPGfN(Ugw1BKo6+K0`FfJjE3ArwZFbDdtp0JIM}*XH3mk>+jig3eCO=ug>i27sn6l_|e%??{7^;E^D{Nc`tY{tVIY-|Fuv}nDK3~iwv95h~6--+b+;E18x6u*FM2req>Ip6Yo($PvMg}ei54%zdM8uZOL_YM`|8L8UG+Fr&1wzX=$TIb9r~)hX&L^}))Lg=QJI5R!3fznFlOsa&x;TLqQ<|7~t8tnvRTx>av>UPtO~<gT5TY8*GeVOLd-lbJ59JM&T_!QIG3HLy7ns8{VV4eX+2rAzhO65VRvR^yo%ov)V8?+oa@z%>=XdcMabsWc&k30|gi1YU`-wEh#S1u7WqCnO2bus&Zw+_C0w?W^DCiMz28=hJACL#vRC;oOQVv!<{rGY*owp2i^;-O7*H<x_SpjE?8IOsEZr!CsmwloPR^%0M|3h!Nr#Eg6m<;gSLc5A>*e%chAmRm}q>)MTg+8bYYs^rx0Dg%8L{B7cAJq9=w`;>Y5B_cCrq<9bP+dPb-*bfgsPQ|$*CZ=(b0kB$Uuw$$Q?K!FIgMY?3?dR$%MZ)z*Y#PYLk!+bLhOi)L3Rb*l9`22CD(64y6Yv28$#Gd1S`7dRcJexvUf}93+q#&!N)lka17`D66vTjLHeubn;Fp4cwI4VjPViApus&ZM=hkZ_075sc#xZ0?RVVkC%4Nx)Wo)yOe&jK5M#iovl!Kaph)7LML-LWFrv)-Kzw>U4mc}AeND)wf~(nKK<op#wZFQ*l@tFUUJ8NWp2q;P5)H&IXG{9)g<LGOgCY#@gADK<I~SXGj~K4}bhDNM!oGogVGTxl8&i0CHwGWJU0@RGO>9b*YMo(1mBVw464nLNk`=VQ))Ez!e@XmB_Hx|<p2cv?>HO`Y1^fo)+$io3j@lIWRW1z=*x>C@A3J`zIV<}hB;|y~T$F$`udTF;j%O)5J9SA@;0SEb9wEEj&F+2`zY1$(zUHuZ(WBjwAeiJo;HV@LZc!073$2eUdH#!xbK{Qw;3@<4)CIVWV=;Fehh7Ts$@S9el|*HP@)kINhNl*w@PqG6SLcob1k?0McSkOXGQ8ILl?IMWEgyjdfhC*g&pRq1|2SQ}rC77ePRzA!H$GIeYr<7S=kW7yl{v%kz!^A0Pp#z0bQ_DEi>z2J!s$o5U7u(L>M4#~LWZFCfVA9(4%hmX@VU6Jf#Q0BV3!cRWnjEV4U7NzY+bdh<LG+dgcpwE=Waa3z#czh9gM9y5My06<xjW>`Q}`p!#ZCpl`AD@_?!D^Fgs*w=&8<h<*3pxa|rL+RKbbT4%b=Afw&uI7c88FM^?zYzDOydCStLt_CjjigE1lB2{nhaE%rfMWM7ubkXXv~KPtDGaBrNpx0J-cxxDV+9-tC$h8{4_T=ONd!McjL$X&D=qdN>lP8yguYcBMW9tBFObhZV})G&l5p+=7%ECXv$q;_U>E0=vc)kG`_3lf8Qr~q3_m`lg31h_iubE$-8OEyoA6N-8y%HF*Fs9YEdMWTrWU1vP*%n{h)B`14R7JwA-iG#@An;u1TxD*wv*;(x0k@^G~(T&ft+M2+w^Z|b;_#g@lFuI^tTiOCBwS6=UY0&gn(&pL9DC1Z^Rc}XnscPl%nJ|{MxhgnU9&QymkSmJ4mRhND70`rLMwEiafw6_9fX^(B6Bc!|4$=o%!qT~fB0EuLH&&I$(gg#6P2bqzFfsx)5y<EYIzf5uK`*Fz@N4Xu(W1PX?Lv+31<=d-Vf_s+Y5pb(8Oc^^MS8Z7D=S}My`Gb_?#hVaSgyK2L(a&rMwD9p6o6AidbxN*aNSi7ftwy#yT7Y#dleAw8)q65TU$l$(zz^7Jmel(x5<z)8f%^~-<~N@`Y$KzFGOZ9NP8#Q-L+LN@T%Ea{@V3}7FpbF?t}rPWR5`WKAo*Huu9dvGm8f8Z{qYy)4w?=H}C|?uxu1RxG}Hmx*0Jo(|1Z6&-XQkd*;A)Mp9(*wEnMzU2P@@2!s?qDSRo;huJWCQ-x|0&;+`DR2+CD742lc<%T?O)c{?nDoexgkGUtAU(u5x0rqpg+a=j7Pou*iIlb&w_|8v-dpvJ}3km@I=a=Ft#MM^|RC=4T5kQ_d9b-=^l+i?CckU9tJjV)@?+!U|q;D4Bs1iEAFI5u^x`(1c!0T*n5@T|oazet01~+?O^c7o^wK`j6bviO1>S{c%Jg_zV(dqmea^gj6@`FhlqFq-+jgN1e-P1A~PcYHszcexQ?eiopyyA|Q`t*F+LYEme<w{QxpVNUH9%rinXYn%j2q{NSh>MI$7;ByxPm|xS=9&`?4R)Ga5`XQYSxDmt*R>=L<7+~2zJT7?rY->t*<~e$S}Od>QN{28%<`0uIYGJC@A%)>Fx7t3wHds6<DwQ-Es5QwZx`ICa=81oVT~xC(-swK;9@{lyRHppfjfH?ZkCcO+@+)7YIgHn0Wa42X*YPB5X&`?DM7wzT}e{TMumG|nXvauP>;aQ4*!SYG)#^HD?R?<7ZB_iTMtR*G5N$OGHxCvf?%P);c0h7Ly3foI6Jppp2-W}%6M81y&ADE+hY5d4?SW+eyPz{)YYmMvHu$QuUJTQP^o!x=iu;(v!<a>K#uPbiJHIPCI8pJQw})a&g&s;n8>C;q{?Lj;Csb8+}!LM$Z*A#jyQ@3KihBFCoZ+=RTAobe}QVdXK?aR?7^0w02f5-?tg--G4u&Summor8;^EF<4%KCn?f;<_)5h{?$&68saw!w+p?4modVUV)e>wgTVx(ez$tU6?J>c89rbC`8s@*v1ln|UW&Fc3Cm&Vrqi{9k>fFDr)rhOL<A@<-Ol(sV2~7fP4_+uZe1mM9tb-I%VJwq*LW3f^2O5$bLG!L&cFl~vlyQ#<=_w-q14Nt3zs^%;hB|30Uzx~ejz^`y9TW<E%=dqbhZ3nLusK@$>$VPOQC=Q|LGv}VyLnNs>$}<saJgny5gS0Z5NIF8G(mdiixepwO@bVr<m>$|cKOjXEGqjbCq6ragc5re<HpivD8KdZa|!b+g*K4(KTz1KIbGEZu(yM}JJHip*i?3tnzl^dK#y3w81SVt)K^-nIg*M~5tH-31C~&b$6;RYJBY}sb)NZo6T&lCmCeZF7^yUim%7$6;kDdvYle^3SA^BLyW6ayMzO=qzXAY2kJi*YY}E7bk7^gCz${{a3wl`aNNAce_$il`_R_DU`S7BND7oBJcpWNa3V~8j!4d!)fn+YyU4!pxu1S1ZqmBS~amGPTxr5@ZrqV%D5bg{YhL2{+1xw&@kPSs=XaJ@nXD^ee4bd+49qeQNIcIly!zkr1v_54{Cn1wu_=fJoQ7a#jN!Nmo{`0Cu^9qOee&T4e05RruXN|6Dsd@FoRggo<J^$8)9i{!RAsdD&$D4rkoX>NXyt7kHDsAtZL^B6J5ic5I&THE{XOe@vIQ_Ka*o=hUMS3#6f;K$)^x|U>k;(_NH|_y3Z5e?CmZ}A&A}zLk+UDQ@l<!Y+U|?8Ig69A0HLH|9184xMSh*7Q2YIPpq=)VBQr~uk$>s`Wgxxx(HdqugHA|tac3I&Co*k{hEy!w|8{r0(0o_*i&0Sg}AsJfgOD5nrwEYEJHXw!=3kxN&nj?1=U$&!_Dxt@LuH4XJh;cl!wkc(ie=5mN*4Ntt9{hEkt@5r0B)aGm)$D9L<NAX3u&1l`(wOt<+#$^-Om{?_IvSRg@%0Eh5tX`~ff|`%$^gh5r+N*xN=>HIW-%(xt@QO!F6Wmg(MOLiCOLtb&c^c(pT`(~(xIeSn`kwz8qj|M$RN+R8R{Bn{U(VGf+nO*Dn-s#lT+@wAZ(=!P^9dNKKUocC*xuS(T`|9@6<Rv+~#DQjDxyJVOZ3xSd;DJFtU1lt*6Q9T+6)Ik?ewZ-A^dlA?viGRO{wZ#MNN7|2+D@d?zLeI&Lf%%+3dT!;JOh2D6<bQ%JnDP>Da=ub7#QKPSxtJtu^D$OP*THxIAod{D0Wm`V1LM~3rlQZ?-CO;5at?fC1X)8C^T8y(n7*$K`fhi8mehn{kYZh;`1XJyME6m&tsy%YR<{%&DXz8Y1D{cJp&QnRl9fRlz){?<nLyP?}Gjj`s&az5&#o+A*goX&ev6=5EX#6$KmQR3RZ-@_U{ctI;3AI*D{-3(qv9n45XdA*E|J(Ba21Cqg3SPDL-X_Mni3|^%n^n46qYQ=qcH3<C8*)<KuUVXosGXnKr8))S6RUL$dRoQIT>LrxetX`dm)P4wSbR5&*vo%@vwrb6r+}eivR|ie%9abH)ymj8Kb7Qs~D6{K|h<Cu~b(uRfh!ebD(+Wbp&7iRgZk~f6>Z#<$^>slc3pID4H^EeUf)lX}34LU$Vvzmd;e{jmL5RNAc0(Zc-yxlZ$t`T33W7)UO^?CHnt#N=m+1s*A!2qc!Tr0jiWj}^#r=a730o6$=XNse*pr-$ouYs;`}q-_64mViqhiDc2ag$htfV7gi1H@d_KMiMAVNcx+wfZM>{sKUFpaAdZa1O;OeB@$Rwx@vv|79&@BABEB26SqAvyy;kLvc--Yv9x3Sr2X0$zp!lUevt=Lpchn29>!?z+XmNGL!;LM6D_d2({F-3+_No@_-{Q1EbnVmq6dnv1ktB*EHvc3i)~^No|Cdd-KRmHHP;=x)yp`r?`ki3@Cpe1SH{=L=Y!48UY~@la4%tT&}J2NzU-rIp~dd<ppOm?m$(M5((O=$9~e>CL+me8~N_8Xzq5qW+La#Hd!p03#DC@Egolz+s}*yg=evifZEeIL+GllA&Oz%8c8(Ks-Hk0A*&mQjAAdV-<NPzCa~N03HMeSA}<Wvj!E2FVH)38Fvu3g&HgG1otu;2H`c#RPL#&r~>SwyGyYjiQ$shFdi`uQb@D=D`^%D3@V(*xrdaX@7NAm7e?e6olqU$-*}UnjrAyYgsRAsrpPMIE5<B3&G8BTs<|^r{}{7~lrrkommRG35ERmmV3nWd0Re7&$Sn(Bt;Sn=W{RUxh+mvFbH%UNQe2|x<Q#+qsQnddvNO^4b7T<jRHJUO^vNp+a&E76-8(fMUrH%T=Fo`1P=tb1wL032*17nx!L01D+kf`0`lmW?{3KR+vTD?-f!yp9b#Pq=iG#Qmr~rU&ZEG`ZCdf5~7T6Uieft_ITLTgk!z6;=O^_%_|FW7DpZ;^fqrX`z3Go%>+1>eQpP;Lh?c95cvdFJCkHL~pb+)CG-nzc(X<yjWS_|eNMJpEg@bbA-H<}YG16kE{Y{Vm9vBCt;;q<!)WkKC_jEI1v>kfVM{59)HF%r$T71L8$A=(90NZ04W48P68@{cJtYQfl>ZiS<Pz+4ZwZ_}qL<<ANF=e}U*0NNyB{YdFF0<M#)IhC9=_>>VbdQ%FaU`Lk~1blb>Kx+2ZnSpE=z>F+8$}Zsnj!OvZ*{ycmKD^i?0csB#)&88ejJBl-DZLzk66sPS@(HPo)x3sPJ+z){Moy1?09Kj2d4-lvirR7wl=313n*A2^&KM46pTD=S3SG<H*IXmFgxAj;WG9OO`-N7$wW6uTA46Nd9Au;_xsPrZcRmG@Y+vW3&Gr-gVGf2>ByTj1%G3ysTiN^el*%s~N1|h^QAU_*V-RyEqG-RojPJR?Zn#_NM}e2lGeUd4zHjc@A7Vdhfp%s5_LGC51|*a2o>L#ms9eAX)CNiKk85B}8C5{8+L5=@hzHduM0?cq-@gS5;2Q0iuB_%19SNrh)+qG%oR3O%g(30R;FwjAG4J&?_JKyBRxtcR2Q80gb^|`5YCty^R$e}>w!rub6j?t0PTtUB&p#J7MwOjbR*-2r@T4=NGLwbK^MM>0S?)^WC+-!HyoGac{72CUs8I<RJv*pk7y#Rt&4y3$!0;zU^g|K6&U*GFKIhN{Hixm1+-u@`U6P&H8J?7+_sw4ZH<YO6i5Y{9(5rpRs?$VLLZ@7ZIgCYTY>e#)_Z^J}l?2drP%n{^)n9enTp(i#&>S+to`o#5NWaEv5mD>lA<}>KhYw~;F;2U{-ya1<9Fr2Vs`Wvki|HQt-K-Fl^@$q)64tPjGH&F%Y6<o%#oOq42)|6D(;d5ho@+}+vs1^DBQXq(kqH&JEDuEMn)5Sq97e>zBfWWx(@`~+dsjDWi~<j$b5qre9mA{C5r&{)C;sp?{mu{5K+FW;wwCx&J7P$BeO4g-<XdzdK&`358S!Sc+Z#6)M)B71Ww0{GN?`!j)n9Ev9Reb)O}9%eN*DEYMH%EEb}72aTm{e4&4h58Waw3;eoIp$7~NmBHKRj_0I`czG{kHfd)MZM4%%tmrFs^ui&OaA)OPkSR=BQmFvr5Nh2gQ&e-qyK9RnFu<!cG<_M6mEw+(#s>RRRIRXkvaZiWI!l`CrmB}%-%1?R?qC%1{^3x*PLzC>{3G+GdqVHJJCGWgl41tR?WFdeMUX#Deiw)fXbzLLa3@`Pv5XymR3DG#-wVR~A_hpKqSx4?5Pm!~HM`Us-^<XOE~X155>js!?`-(gaA@-5+D%-1Cda*mnENXtG=_??kJ%REpTM`dOc(u-~Hb%{L6V#E@)qJf<OwwmDHA5gPY48)E*IxeYOSjKLS*sn1L7vk87$&O<9EjPh*rk{j{XwNz>?FpMAjTL?lq$(a!My0F6kBeFbi%Jy`9QGpO3)$)|l`XKg9!h4q$0jxfw)6&Lrk8AXE4}i)tq^7X`&zN`hmn3uJ)RsA!H#vFpT1ER^9xoc+J32o*hDlYr`j~N#zIerSl#QL;yXeJ<IZfqI=Rp&G5PmN1V?BMFI!FhD?)3PU(S8M^y(5#)7P~4kSQUAdjSZ5(Oq)Jq^qiA8E(9`SBEPfy;3PXMrmLIi9Kx)+P@x8e+UFh2{hRBs19qXGlF;T{z_SRIVWN*MbYN6C3OYq_ZZTmWEvy(_5wqSrqOLyw;<cz=5nrTbot=POMq<Oq-pL@TojW?LhcfFhza?oCzbXi(8g7V=hs_Rol=m?*+;}aXG;ZwM)Hdvmi|&p??5Ona%bBI%Be}B-GppC;=(H&u1MDv@d3)l`sX!zgd{*!FS)O;a4jFY<fjy*{W%iJ3qG|0RB{<0vqMAYk>;gp1NlJMSururCxl43hB^S)Z_)M64QW-l9m~L3xJ5Tsik>Zl*a;6Y&2vVjfk=|c0V`UE2zsV7eVwieeG~}c4XWMQI?kF{JOk8p9!kI*9UVXe_pq#3s?2fy?}9FB0j`|na%)RlzKN5V(W)~7U~nCmpKI-aUw%(Wh9z#UK22=%l{9w;&Tg_Y`ZK3oE=J&SuP=}up~xc#Y{YzBU5e7Nn(%3@yt}m(CY!m#NAf>YM!CUW++3k=*+O~5X(GqQ>N-LRCB>yXd`wZEk$`FZ#Ul}PhK(0r!|Y@Nq-me_LTu{I(2QhTBbmJ8r!^AOl#5n%%JQkIt%JfeF$xPyABVELJTwejzxco2=HXo2w7x7R$x{U>I@~KiB|Glm$Eb3ox0$%2!fd;mpPxp>!emi-E;3HmZY7>+-)Q8{OC1M#5S0sH4Pao!_V3g@<D#z{<yP*GOj8y8>ICjVTzal?Yef@Fg6F+bFtcW={y`Tc7G)2-7!t8*XPvFjf#9vRI}rnwi-<%Vmjq}Od<8dY1Vj2Z`|2bpUidT@6jeXina6wiKv;y#^0}m#%~cSLJeYnkA?V9QqwCz`1|ewA;l1P}>NR&yfi`0DT>L?<*i;$|NK%iU5o|a+%AK6cU-ssA9i;RJy?80p{`l2UrMMUTahWx(@as16IlRMXJ_9IOP-Xv2FkMme$^hH52Mns(5uYYUkJs|_6{c_mZUk4cq9b{bUe8o`FbbvGYeR}5a$bH}v$Ej_y%5tJkcePGLonHhAo5Z9xq7Je%0|W0_HrX@+Pm%lXn;GbcqG$#l4#d&G}%A(iZiF3AHL2qE<cpn%SdhxmD(ZE%AQ(%4?=*80sl)L?TS)4269%#_>ldA_u1+zREvWp(s<;rpL0p#2?vnXxKir)jr_(}fK=&Zk?#|*XL@!=JxQa){iOh7Mk8G)*xh$pb{F#1t3NfLu?4&Jp}^?KL(9zd2pMh<jY?ahsA9gYH<EnxbLN`RY+ot@5d+myuYUT!6vRDNaVPs80bWoJ3^?afH1cLC9?%H-%B1n2jQ7=%hm&aE3{a&OO|&n}%tB1i;@M`IUA+U3<l2mdp0zSqqP55?lj=1zKAv8guLKyC4w0de?!;<AAgNHzd~J#uVFMAx<CQJ_p#3m*F9lnHW?oNkQyN+Q*=_-=Q6N;M7+@%${SI@O*3&Gk)UUK=<6W&V(f9})eAA4-Jle?Wg7RP)cyTqh_^&APP6E60#xWj;Ig!QN^Og(sklOzmXphxmdnf-u3%Bjc+MqC{lm%~x-sf0gtYEz!P(>`QD(Sj^?R@7O7#>=;fV0LT6sj>J@xKHJiQFy7;27hEeCsj-hS0oxvg0cX9-8Z+;nB$bp&Q(tZ*<t_CK%E^LG>h+RaiWY03`i1uRG23OXPya0T*4AdQ&Mj-FW5rxZzPd>dkc8QS+gFot(ik($mjYLsRxS9_}f`nlsQ_^9(wwqpMZe{V4Wi(Y%*^q2!=y?vzFV@{*Frc(~H{NKPR59Z^Tb0$j=cLz*8YN2;wbRenn?+)h(a3o|6w#kBf$Dt^v4tc=k6KgyJ8aG9;+W!qAHw+uT=kwRB}%e<UzoNwa^4kUyvDBgp>sH=TrBIEB8RKf=u!ZyiV_>O%(QvvHYbB5NuUzWSf8z;tn+ogc%4>dz1)Y))o%YuuDY$#CGXhOeDA?)}#wnI4|;ihfwAb=)3ISUB}p^Xe5nL(Z;-Rw;Lq&eRceeOZ}lTR$Ep`+<Dls{*zb-MGMn2}j<nn#+lwt8$G8`zeFLDP&dX&>y&1(MJ<2t#bRo>5VzOg5$#(3HdAz64S3i|UI&Ue&&eP5K8jiNROpgi8BZ3eld=HZ3f>R7eV`dI|U9KcM|*O^kLwCZ&_LIGYr_`2&sD4}sPQWEboQACUVobH$z#C5cyGtL7`22HbH*Rqr7v@q_P4=nw*FXksMiGL))uC<T?F(VH^X_~Dr2b4^DAA^HSaYQF$9cbg=-#z_+CM-Gy_Lv}GR%@kZo&B+!H4h_QV%sE4(SJF!mRDTxlpUP>Z(x|o3GNr*fF8d{Ao8p8*I&$zjAp4^KX_|DXZFAF(AWC6g4v?ak3NC_YS-RDUP(NO?11c8h>kxK_b;Tb#4pEnJrWgY;@@7T@GpGU4UewAN;4h=zd%0PhKw2_O#>*VskU>*iJOmQbB=ds<wxNvyROlY->-|~+{hfOAFw-h~CQtkctN{CZhQmH>jyP65Gp<?EIttCwzrz{ZPskse8kuEzd^{sQqw*=8m~B`wMUAIqc3?S@Q?~`MDmLts4!VI1)l>juP?vQOmL*{RTPNeMSJ~3oGeBrgQCPZ^zeWI0PDYKVuPA5?=%tUlpCDf;`3Xembp^<pYvLh6P<Yq|)uj>acwaI17Jw;+t^C&9w3^jRHae~e^8M9UW1LWtFf4Ez!G}IkO^d%e2v0Uuz%247olrd$?BCpTg7fW*SkfbeF=sS&3PY(tI;b4jDK3m=^T3(TUfIlWW?BMk8*9YOA$smFw$iwcxyRQxw&QXuX5yC}xLkr@L`={FvZ}{4)S66DkWDWM4B-h=w%ePvAJ2K+l87xW1Eo3KJH?nEsHj7C2@GB><V0x$09NGY6fs<%`Z0UeJH4IA#?mu4tH?}94(Pis*XNNqyP{SHsxtik<`&c&^QgBm_e~f&&OPH{bav@0!8~>7P~^_XjW1~b$UHAEIY7?Bl>*NOLazaF8;VCbk^A!AHtir(ylQSKBn}@_;XO+}8)TzN-sY`;-b=7wM4f{_FG40u!UOnQmy*ZNVfD$(e@Cx`roem)b$+!$85R6G_+PfL2AGM^PiKQDsm^^W2P|v|m+P^bN~fuqSw|hHez4b<0jL0=*kba(LLoRUM*yj1aH+L-OJ@KSH<7e3YIIB-&Z}G(TiBE=#UA3o8+9-xUrlH5pZ;?zw74~XBykj`-O<c4h@qHSz&0%hHi55~p4~_-TZXOHXG5d&a#hMuDqycAq8ooKrI1Y~ZB4MEz)MMBg`)H`qu>hhDpi@palBT7X619rwQEy1FN3TSVa+uoC@SY%UtTHvHop&H7{99}cSEn<DH-WDsrMrRw<w~7qM1sC0UYU*m!lCiRj>7!OFJmRU;_~VlU{t$QnEWBJIm~a|5e;4Voa$%p`?uv?TVy`rz&)U?TU%F6Pab`qP)JQNXB<I2qshZtRAh)>gN<plo+|VYhNJ+k<}H%(kDuf$S@~eWx{1PlERvaIyZV;e(jLRLbATGgiVxNBF1SZVaSpIeude;xUy(scyTO4W>L!C8Q^vYA(GotK1zV=!ae%5#74G_JJ$%C$@~v8x|2V>yrjZX=x2fAyk^QIWD75+DwAV?BuAf|v%;F9wM-f+K=e*n&2y2AgQ(z^0zSKL0e*n+h@nj{%`2tJAqn&)v7N2^<#Q3sgJPOZQ^LBl%6bD9Yp^gt&8qxP<u*jWEl76Xj6vWaX6!_oM;m$yM#gFl4z{pV$-K5)|1ZqTYDpIxR9U#Srha}a7sbE;Wv0W;kF>JMBe=$mmcecW-8I-FJgp!MaYac3jU{k2sV8=m2*grFlnz#yA|FhjFwe(r$eTcol7TEi9XkCg5fn5KFEM}*-1!1(mw+2Z0CC$K{Qs`1b@_%?xI=9bUmes~(NX{{0^Sg`xcL29+Uv)n)xL#cimHx5DN|LchiUqiTgoI;W)n)%5xC0`pej%mC8+_S0h9p}M}#C&(KC>&xq3?t4M|465h=$luIx}GADki)y7_+Xa7O+Sq)<rgmT^+S86rZ$up@yNc^BCCb_zzh?csnzDD|)FOYeo-A|m{k-Vd&4EpnW&Ok9@A-X&+AJ-U?Yt=SJszQYdaf(=FbJ*bdhb6(pg4h3y+G%m}jDr~|~&guu&oQbkG&hy&DTb88(K^zosHrk=89v~eng2{O32%*nCAKlpegiw#agsf<D#IWViXHF<HF&RpG50Hwq+!Xj21t#VvpCgtBG9J*-n0AU#R8hE=ahjQ#nJrEkunlF?k$^JygUMWQSj(EwoR994O%M>h)&i5Bxw{ME(&0;nWmk0&ZZw*nRrD&9gz}!cnWmzn!z~A6SC?C2W@vI~X4HY{ct0iWS%EH&&jd54i?5z+p!fM?7V6&1oC<%}lBne}Z5ei2(8N~tEu20uK+VdwDC2pQ(V1q}x$Rkro~&6Ot#HMfu+HS56ii<-ZBi;5yV0l4k%<Jx9m<#-35T)mx<FJxMzkZ%ToBE=8DTn28O=2{i?ud)QZg{LtV=~<lG=yUIf?dL_lMEA8yE<`e><Ja?d4jJ?$;&tcipxT6n=F93s3oHh#Mc!%KvxxI$HnUBk2*wiInur%p-~n9P>k&=~Do+<d^ap!K>9Mb)<w-2dPKDbVDv9KNY_Mg?sOXPr1sDer0fdF@Jt+m)T8KNSZA4qYfaxiOTJ0fHpzv62JI70BJ@(StvW>*DKjMm7l0=`p{STMkyqu_5IQH=t6K%>Ph{+o%(n-REBr}9TirRLJBuYMyOyz;>X2Ei2uw4r(EoQj{7N%zp_EllvtiPj}suKN7rUJksIZ6A8|O5bBj^??J_NvWk~W0=iRC*XmOApMj;n03opDdwJ^ZMI&u?^d*qTRWY^VA8c1rrs|R0{E>-&*KBOh{(*0}ipz*_$V?`WmGf^p7u=n_^77moLa2-r!E|_UuLO3@wBQTBzVRN0EB5R%4?XUohSawm)h;1zbXsSL<1MRjf%d#wcI@@{KdbXWS5ZUp)_iR!&73dp&A6L1ZVkser)#`f?CSmINPjo{{STshZ^IJu6Kk~RLtL~XC6CrxKJ&`m;p%slx#YVKy@-qYimQK${I~!Q4a`cjc!Ol=+wOWbze(?H_ko)pWVT?aTYF?K*bp0otU%viz=*z7xA<5T@*7V53hY=tARUROI{tr9igA?HwyS+Jfl-BF2DUPr4-JeD2%*y+7DPL!u1rxEj_&;Z-qb_~0TzzlJLHr;)SCFKd4k+U!<l8VeYDT)Km=_);7Zu&wCiY2;uPV*T`vr_JE=quyFiW}HO0Hg%Yt_q9x-j0#YaenHiIRWn+&T-Yd~ma|t8D51ACps$1QuX`g1<8fyF!E;*SW8^lo)6q-)pitwtts&cZU*klu#o5eUlcYUDv)yP4I+pKy*HtmYrjwNq_9WAaFnbew<^BZXL#zF-qFqrw`@mp9NpJ7zb7V=%FO?M=1Gu#J&|=pFmREo#H(Zi@UwIcX#N_Id@lNN*geCI`J9y%lDrFiS8x|V*a%bD2TzIzR#RpxF93K4Gd&gkN+(FnHY5E2iwYMXgM*M`i5%cevO$XBD4ugDIdUKf_(3Rlpus8>;@scQ&XqVz@O!FX4&m0sRS2gtSFD~y@Zb?M>!&d<JT334hMixz<|zHphp@Nw;=%gPmTbW02y{dLw4~<6GyX(XlLia_&S>x=gF_@^1rU@+VD~~bZ*P!vDs`YR;FWqgjmGMxo`;oJHCGW(`%@?vO^o32@R5tw>9AuNijkb%riGlj}sS}i`GcMi7zf0{P!e`%hWV2JD*5(Z^WL2NxaE;=|>^^F6z1@*Ssd0SheNg=dFrK{zd*$j4DjC8m%Ku5scQzEC(=)iS6z-Y+6i<T1+^B+A|;M8A)`_-bl8^?Y?SVB<P_;9z`J0Yd|#;RGFHGWA!MMp?J7l*d>+vA_+ZIJtRh)PITDw<p>eaj?8(&op6CJje`kdJeQ112V-4k1%~qOd(>)>2gs%ZW79?^0veAz8J1;rp7u1WO`BP)%U-W@Pji#0jvrcQYNuX@_dXjyWsp#AXy>3oO=R3NF!U|2M^LhvbTZ`-1@kcGImU^4?(uK{;3hi<$HxPo!|{OC^d$7~m@?jOC%a4&spG6r_#qgZ`6cTh2vY>1JgD@Um*D^e34<^I5Edd2NaN9XI37>498voL^gxG^l$?l{#mzypFffMU5N05t0D%G`Krk3+2mlJDH@+5zUhQyL)UFf=;(c8eu-rFv_f>8{a_+C7sFX#dQ9I-p1ui?xWO*{$nK5i)O4%nR9IYb%um`L9>F2aMhf;6D95TtmrTK9ddv;p8!n2-(r6>b9Dv3R8LvZe<^$kVE+m{4Ps!9vYXO1Gc^xyN9sOHA)p{QW3mN%n8U{XbLAFe(45}4}59mO0;>+_C7yjC(bKZa2Hp0+0&*So-0zz3pFhtKi)<t?@MhL8fB7`6EPcc_hoJnmUxfb<wxsP-P{h91BmjznNXBdN|Ukk{7;6(n&v4<?L5=hsTc0-~XqUmQv|Zv15fI0oQ&?$I(q4--Ojw;LTxGE@!bnn_If@=2gQDrMhFD+?P3kbhR)n3pd5MzAisM^8(xPcUrZYWM~?>c{0T_OP^}nW36ed;`P>k?B5}Rx$3`6hwr=gOWNf%Mor5{(#3X&-5cd>7ZV18tTIGP<-N7AR2X4ZS(x7RT#nDMT|nUyf+Bk{0WI}W}kq*Xk=$Fk?gUkh9hyeMZ&T5Z@LES*YR-Pu!z%SCnnO?tKY#iM00YU(x(2OKw_BGd{ihqA}0yIMBv{StBgRhftb!qF%~U+Od_eEGvo8sC)0a`j*xgjtIIc0tNbs!xm05FhU7lV(B#8Pw$h`{wrz6h2UHLl=M)WkRm24}N3CEUr&0JZ2BF<_VGQg1CIB+t^KH}T+5SNJ=|%X~TNJVNR&g5`f(?ArSL>78w=l$Q*zpjV%(fha9sK$|-6NVbEu@eiW=}3&N^1@{Dx;*yn3X-ELE6xmEnfpXeM9PDY=sS={a-gcE#`C$`cF&3r{@)GL*^M{#s5Ok$xA5zWRj$;-(a+)56-r~<z$VXgh2J+d*NJwbu2TIjW^AI@kc*Rm=p{hKL1~N__{yW;JidU%w)`-$4t6mRHc5&VPD99O@7l`K#RQ}JBJd*AD@NW5fj6<ok@vpRta3{G@zfZg?m18$Uh&E{R8Fya^+dSP7a|?QDU>+3^h!QLoO-^;!inlG;i-~v6iOP{8^<eczf$;R|tPvJG$Cqw~}yfT8<ta_wFE`GvCBhaIeIehlTz4on%pnckKYwz>`wcn-9VSn)(#Vj%?Av-`ZIZCXOQjish#WbMsXn<<dUNTnSazX58RZSOATkq@Y7b<OvrD!^kledm0Wrbe)H8s<^}nf_=k(lK&j48OzJN8Tkj^9@8LAk&AKfv5oK~0cXs(6N%w`FR{~r$R}+kj+NXMj~F2maKQ5zdT`pwlX%T3l#%}^P+7d=6<~P(t7B<2pnm(v^e*KEQJ~o<)L{Y2T?j(Ji36Z<<vo>3sZV*e{o+4ZrIW{8+2pi7?6VMOYlF>%b+Q8hT(nh;-a-;{N<}UrG%B3{o!`+eMmYs+kS&a`yBhT_c+751vuoBho2EFssd8*!kilXV4$1X87;6VAJd>>Mf+$I3)`89PrQCI3K}$-8tC^4osb`Io5nM#UZZ1pyH%o5eOl}VTstiPrco1#5V$<W&3KO|j7kpR5mL)W_U<~nKLSDM1**URcy1t<Uq}GH6DH`Z;_{NOfnpD7=H~|+kIsIBXErPZyB;*5UGc!SZJIi9mbLpit4?Q+?{Vn#$Tqgj(94-8>a2^?(O320kLS^6t;zywTlyYzOp81GIYTsV<|DrUVt-fzAZgHmT%rCTj55Q4j{g?u>ZOQ#)@)7|{-5xH^EZPtcL(BY)8@M;S+G$QTm8%fg7A=i`nSRwqj<awXpW!T6!@$PjUwYRr{35E3#E8y#u5jc{@C<+jaoD-hoOxqJ>Uul70rw>iC!}c)x4lWJKZ^VKyK|u#9lc?-_QG%|JF~|<FwjR^EN`D}kZ;e*&As!&DhlwF{ao}6>nINF4-KCPg3kAC^GPHqsa2NPRl+J9=rD2}t^~RhaHz)GPbVRWMmPOsKi}T2S)ufryd+W}SUg;eJ`W;>)dThzWG(nYzXpEtDNR$7o%h_4DESd`PM>;U4^iwCktlK5uMQ07V1tRaCVgcByMQ2~pt!@*WR`pC*|p$YAWnw<6b;p5p(UM};QHXUv3xeLsHwuHw5aF7mt@&pW`?s9{f|?<0T8k=AJ;LA43D^>ZbhPDMtosE4dMGhg=lE_KH>-^+X;Z-Zr4dZmPCYes=g=P2l&5XUF$=HfFYuZ)*vl(hp^(`KZT<0?t+XxN}3>T3nN?jFzf03!>Rxu?2R(RJ0R5PUIvyFI&WFi`i9-zBF&3yOEPVsZ+kV~oOPci0L>%x@Wl2hGwAU<q>-7=2W!Dt^Q;ydB26*%V*!cTCX}_(q(j`u_Gi88RTTSJ?P>3%|DQweyeWmqxyEjC5TNsKBF4iyyff&tLQB7CGI3xJRao?EIZ$jlQias6g2H{iYtbO|>{8@-;n7wVMhUoPA*BEGLYYJCz4eW=a5C3)7BXy9pp;~jX*mn$K=h!6eB*#<q1RV$3r+hp(jIpxJNHr+Y-;Rpai7K3xJM!?2WQ%Y1>vgGOphvjlYk^?bsx6=wQt>rjREX+Z~L&PD(RQ)!?}sL54nq35Rme{bRn3~#rkFSE;v-DA$%Vqk>$sbMzUgx5Yla3I~e(q$N*wzivdJ8y%(6#jWAi{tVh!p1Bh2`s6U5U0P+0_AYQ$gK1?5os1LOhKN!NR3Hp4L(n(!VpNN}VQor&X0rsIEnL=Hd_ZZ2gmAEf3mMlj6Iw;pS`r99i)MtbAK3x1{`>=gVJha4^uDi>c#lL=d<5o;qT2X{Cn~+6AQv-%?epqu{Z;PED&bPfteCD^mco3ED1B&Su=Fdc)EHZ@^TX*FLx6v_NStreO<$*vzh9V13wKfwz47LGDYgAMoG8YAo^C_vSqjhv5f(-sNRSXd<y@t+|uDzkHki~65A4KZV$4qfN35tnPAP|D<X<M6OhhpG2`{+3|QG&uP4Lv97K~+(HH{ouP$23g8)zGHVF3)%xBuT2C+HA#bPR@`>y)lE!Lt-|Turd|*M<y>#fw^v7A-63N{x;i+AjGh=;|F3-1<FAJB>RWtg1aM1!Bs3WdIjfdVHNfObr097<v$%ZL&a;4*J=FK6R^b5!DI`-4sOolhSzW<F6N%}FAv`-aGpTDPK~UQjOejNNN7!-)EZJ7WmFC?N%20oy%==kiHIEP!~pLNbh1{~ufdQwsV^=11r-XS;ky-omRuK?434_vk!;fw&<!%#Dv8!v1PgIsV0-F3rB`?yOqsYqZAmnW|C-)E0rieUE7-wO1BEd27g2kyy+ES=oGx8DUsPiB80lw!9{@YZ;S5xlh(<55FA>jP|7-(x<3N3658B!RlJN5MF-zpgQCx!CBHZ*goH*9!jSW72p7`rp;1OidayGo0f;?9bI$57ZV8Hqj8QjFDVrGnvQAvq)K#AG;#)A1#N$2R2*o5(f*IxrUMQI{Xf{s!T;Fnyo0W0sH6LoVLVQbds-8*|Sd2JvweQe**kqoH~JBqjw23dt&6^!lEaTj8W#XX*Hw~@L#)eznXVId_zII+`cDegWfs)0m-nU9A%79+$z!Qj3?;BNe6+V1JVE$!Sk@H=ih<B%aqE;`)>4rsTJy4g!-dvUC>9OVa1tUsa`dn;sP<lYi*+<CTg2kSX9P{!}d@fXYbaFk3Y&!vjeMAb2_2^`9YqcOFk<g<T~!a6wJc3jcUR@+pKeJ4aPL()WL@T-LCY%N@;l%ggLmJruV$EZ=yRBb*4k|wMO`*!aF4V8={ip`_5W_E&nv3enUyoPjBQE5Ikej;)+I(FZ6BGXO#8}7@Sui77SIEhW_MrGvmb1-bap=B`*%nxe&;hDtXFi_!Y_+l=~=nv=E*laa#k{4RNBU^|TzKY*}Fs#rUg2|78FdruE1){l*OzG!D<iR6D7NK0DU-6Qp&yZBoVEBiS1mw(yT$PqPrTh`#F0PZl$g$S}PM7zgFFW}u)6O5@T)0Vs`_%>?DiNp%FmLMddku^(tL`meY$@Sa<p%h)Cv4tDA=V-13&#DY+kZ%El6q_Ro(QQKpZe$+AO*r8vXXNbd5NgCEOfE~qE@I36uw}n<05%?Y;rpGA68NZ`xPL36rGXzopKo{0{1S2lcQLDu_NqE4P9Z`6TLT~qFHzis2}9TqnNfd5W!o{Q<}Z%YzTsr#zzN|&`&-&q4nj%Z^63{<O=1~E>r$DlnHfhKf!jP{>VpG{@3VyO##apu798G!Z|toFkd$bYRD8A&Y)4XOfG?|Sli))=O9**4WhxsvT^!pjjhHUJuWD_8%{FXD7lo=VN{MS=1^%Sk!~rWF?Q0n%*{1<00VU%=Yqii99#et8bgKV|KbP$22KsgX%dZmP-L31I+X!BV~9?Xc=FByubN@!XN$<0&{v=4q)PmSs$)4oifeQRuRv<b67pt%%!~19==46Nl!>P#AX~+kEClRJb!+W!voz;2#zRHm(11u(+{9xgRjL6NIv)|DWxmFtX&?`oh0w{mQ~!Fe6wXZnDV6Yz-bRG6A-z*!7I+oxiDd=rtKyW_z+n6PbvMf^8&jveTM<%@3eHFns2!RxmRR6-nDOO2-|P@W#d89?S`%HVD~E>+_%FRlr?pr!&qsu8{6da{hTddMgk0@-kFUIf#zVzQn?!&^_^jE=8Tw&ky@KV=?XvwHK;h#dD1}dPC_<LBRWj9gvG!?(Ss@|lKfYu|Wo8$Z`hOk#`0#fo8#aNOoMj1q*OQcY->qjAhY8H7@A3d;@hho}V3B1`CCm}ULrmihV-14(DU}g_s911960#7LR4KE+09kY3ew5g=%qGAdDoGS;!HyCh!olZbT~pTxd?<U~3Q{^?wN%x}Wnl!5RFE3wQ}=rZgg|z~y)^-366GOMPTQhzjtjTF&}d_B()%Ut;dbNSZ;$+KYw_Yku;ekb0ud}=4EcjZt1%G<SEvZX0(X~W4azcLtkNc!9)yCKV;@@5E(B3hZ<#AJ+ARe1eS~$&dp`m>`Ki=!q|dH{aPb^V47*$63313=X+ewbbb3{x3wQgtzF7yz55%j+x^YnfnnZRM;ROvT#nSj1D|QmTT8ty+ZlSMvhYT}*m)h&XkKZX?ijf042;q}X&>oR8@l2$sRzl`Q8TOI>7xBwKV4C8iX_HfV9N-xsdNPE<(1r#u=@$Tg9G0U2c`4g<J3C>dBiK4ql|#VLL&PSA51aRB%I%Yf0<+|SY%~i>)80Z8|112L90bCv{|j?IG&XFbBAEzy0!6H&O?WaT{9|j#>jK?Nob*6BPPir6z;Yi>V}e%5_I8=C3D7^-vRC%}#3yJ;JD7WhC)eStp&AWvU<&c7=aHCzl!tHl?_hN~5UHIaz~on#RBfFM1j_OfOb&fG6d)euFyTEz2_3o+3({zNo!@E-QKl$XwuV>k|5jP69c9W_*iAci0fuzrS1C4v0_>{snHT5KBQGC+U5uInF7E?`t`?+OElx8haw>($W8fGdEv@(pK^6YCP`{$K%MO-VdmJ#W6BhpVKYHqb1uYk)AM1#tt7J{5=H2nmmad%`4<Wx9w{N%4nKJb`U8dsald7ANDB)TymW(_51hk5Z*$T0K#ZPM_h=bY-cFHdJv*%F+V7Z0@*#D3~xGzlS*fbJ#IiSMW6}&dZ;jo%DgMtu4I;r(b7YU96%zk?%(8?;$Z@<}tG|aW7pOKx~+E3G|ib|us_s62}>$Q|iWp$k@&rq7`PH(-0SIdaNYDCHi)%(b-MnBeL48f7kssARcBHhh;#sjIK?6$4VO9*0KI<`Aw*&bY75b0ZOQA?&;^5O+~NE4J?0ERY+@>>c<4&FE`k)U{;ScK5rzu;1Bf~WQ1YoWVsS5shF-rL_&>OoX^R56G=nQmL}_c@K2zU4UQizZ^YZ+@17r7%6~Y6KnAA3TsQ>_c|0W^UZk>PQV^eXym@h(+kDGmQlq<EQnsLz;|L{wUa7s+<9m=p0G;@Hj*6ZB^qzw$RIWEEqW@?N>lqx|IA9<RdMl{a~9DxHZ!@cgJVaVNAmf5)yYDRt?>fA^Iu<Otj{;)b0!D9BNt9TRTeidu>Yi3aj8IppNQ`RFGbnl6gzkKZWe}L<;gR)NS;boT^YiH~vtCCiJb;O7GmJYPZvctlC>jYNyO@K=m&<5fxx2*JK`F1&o0i=_WEsWb%N_dTu%a5L9)E<v3DQB1EfolRJmNXI)p0s;2P_u)s~6q1k*|z#%UQ|HyUA2Hhn1fqFvz%j0<FD?;Tt)_GG^mN;4^;~?{cS>?QwNTgL7{Y)WB!3>=kjp+IvRrt_xbW&M*J8ZNuvo0N~Q`qlwKZ78{4fHU2aBVjJMVDISF=3HOm0<_xv5MIh-un4Pm^8jXz?}hsEGJp*gM&^gkoDZmPt*$B;k(ivOm9_?2J_J+YAIXx*c7zD^?NwLE%Ci4S>NpVAPmSc{5=w*qYYUP>=_M8&wqdps>1<o%#b$&|M_xo3i^$+bRNk<@23ihY9Mfy|233~#PjuxUts?Vc34`LM{h=c2hX!BR6KNJhfk;}x2`ctXi&gQFxG<-JJUPr`@{yp*$=$Xbo4(k`1hr@scxz5=7kZ@`|v7vWZ(vcGQcD)o1Ue4^lf0fjtnGMr3Aqei=n!@z--cGj)Ut^oGiO*hNk?14X2fkw}Qob8;}_S#{9X69Xv}Hn@R3}ssP={)|5GeiY0S03E8Q(O+;B9^=Q}t@X;<S;w`VFDA)Uplh|<!XuUNnga*}n34S1g^S{la%vn-_y2KgfV`<Xz#l){O@v_g#LMLgF|2-&N#0{$NIAzysiYGK~a0%JXS{<Xak|x9i^ym=yk>Wd6a8SV+7(ttr!z|bAQ|~iG$kgC7i4`sAAe(Wtrp;T*fR9?x(}bEq7=18>?$%-nZPwmDav>$mB<dm(je7_%e-bYhPcRtzsba0<r+Lc2S74CnDkE!*omtY~R6jg3L}0J|Ds3sJPc$+ej_HYXsy^b>;EnE49i8xgu7vH5QXkJd8PS3XbS|;G1IMBdYK^Nb;=9Y=2%u99JBTfy9c{B{?a1t6<+2r7%-|J&{)L2k$>{=CG#cUQMu-XBuI3PtaG>fZ=IHBXDM`p$zZX2(%oGUd>v;h0#N}dbOW*B8ctse9Vb1B1F@uBEfEVGS6_3=w1*h$%c?b?*bJcxuE;rZSsdWU=JtfdKF|TBPLAOQbwO<-sWYIanlxXtjU%lb`gMRY11Zt{m2jDwQw(Fi4DNs?7$Lz2<y*bDgKJ*HdCd#)m35OJ^qLSlVknumY>M6%$mb~X{$(S#k<Cl{6)B->O&up~$^UGBO&YcIql<A5Vq#5`}UlM2HV;a{W^;C|Egmnh+Qd$MF|3J?%^<pt;Ue7&(BO9g?$MsHDW`Oz{RF6jJtQdG1&Ej|n{8Y9`+dW)exRqqZ!Eki1j(o8{gdkqW>x{Tu#0UL@LrVS_aczg7ptEy$45<W)R9XuZ1Xj@@)d#j!yrTVO0$qo#_i4~M>LW!mpKC<wL8AhWNO6CeX(2`)jUG$srzw?d;(U|7BkgT1QX3q$3%*#+2D@J=57FNGv$K{JGu@Y?FjV+Sxnzx3P|^joc{psTP0{F*C?5a`{i#)SA1sUhiaFD%19Rzjqq0vu+IN}7{-^S%lMVt;M9Uh}z~Gqw&k4?f_IM;#5BxKnT*m`-_0=OfknBbLI_zwTh^G)C#>p35DMYFzY1*&P!Da*C=8dOsMz~cyosc-}skvWKJTLy}{nGUrCTEBKi{mKd5OgQ`Tb9KYa)_X|@3vjf$M=Iu*DH^mfbtk~>f;Fi0&c=P6of$sN)tMX6?)7*NXKMQlGGlt*IJDPQl00|sCxO`2&#6F^u&_Y$)6FCFS3!(6eaZvh@qs0U4h{38~w*1YNe?mT)6|@w9~=54`u+l0@6BK>02yUOi$}Aok1gz_8MWiM;hd<Mvda)Q}jfJlqDjubVE7&K-149*+vjxsF_jGL0i(!*%K2Km+nemN7FXR_p2&-a-Z7+k&}HHgsNHc5}RNBp%mDG_BA;!vx>ABpvW8Yy8|ESmzTe2)!|xGSeJl`k&GqlpP$p)o#ad<$s3jfklld4%|LjePBw^XZJ$$%WKpyQ8w>^XqiM(<7B3CT2|Ruu*+@VB8I}$-P^4sGPBF{_uw*=6`gOLJb_FOCF-+pAPOz7}=w^2kf278V%Qa>hYAEYZ;U?8}U1&#nnj*>!A<UnOJZHk0U@WEJ@TtD_34TBZhf`BBf|4V#*7sIZ^S>ieckx*&7SC-V`_9975^MwIxL$KJ0Q<tdGw5XpiV`Pu3`iy)@^4AR!<g@qRoj}y=&P)-17m<etcH{Z!o0k^!RIElWd`+8qvAyad)~O>(^y$+vwOb&ockz?M)P?t#Cbbh!Eq}%620GNQ0Y3dU+;&C&BMv+)^4RWK&f7%i?n3Tw0i!q^Jd>_CurOWl|GUzWSr^RBT1<Euo(aK?UQf&_r`DNa0Y`lnIgXbc0INB6hk7&>S5ps=m3O;Jh4*nXF3rJ7*N)maHrogIyN_GC{_e3=?#22C@PBtTu2k`AB6_*8-Ot<OE|+|;9`0k{&++;56x9)4<rEpB+LB^B)C5=2(C4XXDCvl!=)GUo8A>L=I|()0;fFE+raQ<9n?s%ZDpqTRNCX^Q*|<lHC#I{6iY3VV5WNzU=-wK+DQ#B^979B9!+t0B795>|7yEB;azAZDRVGU)5MdRbVG5QibBMhsp6sdB~J`Y1N+2a1Q-uGKSH%VWz=TWBQ<4==bUlUamp@bbaGWUH|i8p;zBY)fS^ysLE&T)dWf+67cy{4$jW$T*&_%ME-D0DY)uI&G;YF<W+@XbqjZ}bJj+0<#1LA;E=Zco$D$AZ0{z)IO@9roBFOJOfE=nj!KmU=zWq*;?W_G?QMSQi-DD$&8cWVLGDLVDXO?Al+-^IwCA^9h*!I=r9+B<h;hBPWcpEFYVx<z81Sgn87!?JrU_N-D!=Y@T8ru_kwrZTi^PrOg%Ky&N_LyY>CsCIvE|SL$EUjH2;;n?ZFlg~hu00gH`3jSM;m*vBovUBPtv1&Agbv~nCz!XRi6f_KQ6`II?x`v!!Zmnt<)~7a)3NqY7@QdNz(|wb5=+JuHa`5_G8DO6m$S+F&UKMBO~JhQ5nZ)DNvNv71K4e>RqVj5f;=1;fR`C|NS%&!D`W1|z@YFeY8oZv?UV2|ysBsz6as;a3bl~Vflr}oUw{MmchCh8_4BnTMiW81Q3qOkNyWl;C@rlK=M%peGU(%@{KJ6QC52nkHuFZhn>I6|W{jD9Bw2>nPa{6Eu*DPA7?Dc-Y8iHM|2w&u3@oMat*hMo@T?xT>1aEquCEGSluTKS*I##!#h5%SS3+G*doYScX-B^uz87A{!L~xYLF$QOL3a$+!$2BEleS!tM}rm;x9n)`z8-O6<>}dAB^lb%B*W|a3d!QuT=guj4_dsgXh`NrH6p+FiLDeVa}+Q1Pl9@;jSP{!p#v<*L%#T4n%y>Al^W!g550aNeK=>ICu5LwYh0zs5u?1eoN)u}t>s=&)m)+C+Y}A<npCl6a#BqzbVim9fS!A%_o#g~Kj-z34BgPA-pd3SW8E;M94i$Rj=f|=Ov;oL|B7%GUJ1=6+JDmcR6itZhYQYZsBLZ{E(}givPXlO2K$MtnOmwV8$(-bF2O2Hkc2H~zvvt1r^zvgn5Gmkt>59&L8USz4~OuSyPO~}v(+wBg-q{F8)=&<J`H`r>4GzXwGP6@<~Q)EFgFl%{E}~~0^6Ye?xMNNxF_I-BTydmxeIy0tw-h0s0u^I4NvL5bNE*N+3H!uvJUG%_=cP;b4;9&l{wWATLzZUgUo{y+!`bNVOwZ2KXTV}AU`4~>Ms4$309`=9)a%ZQfS#*3Y+5i%FF$9t`YlI^1G=aMksO;I%j<H?$4I+3k=wTEXL7KG~#|RL|k$%S;L6jH;~n?7cV*>DUn!@F)c(UV~+Kw9g4;8bE0p>L<dFuAp@7~oO3NkdYGoli+<O}wKQb--MOLID4?iNug4~Yr3mn2_5OC;M0B|=$hc)QUwz1ks2-?J(yw6Fa6ozAieY!CYqCRT0Xbd*Wd>c)*Ao&SfLqtItL`UU85AaCj-n&53{>a32KE$;bx;;1#wOwCM|oWkmw%LJ!CfV<x?~KLSQ7^Y-tEXDn|Q$Rcq7J!`0Iq;ZQST$JLf#*H2KyAUfSnw>#_NmLTwBBzyX}Aj2q086Y`9u#bA!T`q-JtA}fx+5{1cEVbz<FwR>y#sCb06$ngUrYAy*zp>3n+g!3?1LJ-S>v;;Pn=FP-#p#L*8k{b%KFvWD`<8*BH<XOFO^gcW?{C*QP$$nAbhiJ>N-i3??MYh{ybqACzhhp66L8p>z7UlQSylMS?i2yc=wwQ<<QNMp^1W}=J*)2#}2|Z9PNK(GlTC-nzL{m18Q^n6O)%vQ_4qx%|;YEJs8>>jIZeA1H;}Z_Ev!8VVNMFj7nj;rH0h%MlH})j(A{k_~F`carDhCDZvYpYMcRoCCOg>LX&yREgOlan8`glgNMzVWuf&SwW2^EMWT_<;EU6EK+7#Ga$lPPW{GhYQV(ec<BCt8zKB^?xl{}1}Wau9f>N_*X@aX-Egx~bkDH!WgP-uwy?Hj5<8nt?cZsHjhr&9L;9bF$T*=Vm8pqy%#Kae6g~Fa+UaInEl1>pzq#)RkWMW`h1)&g#i?)TW%zL|YTXz&jLTKe$*|bGDKLV_iND7%(J>mywWCesc%Xx~{Ju_0ZMQ1oze&w|DgQ&_|P5SwCdl(V-ny7n5W+d{KzNYKwU;5@J4pFK&;J)w({{$u>cwrrebGaBEl-dC{EjysI~N-FgealoQLMsd=WxcXcE+7~Ajcz@{AtQ2a>Z-+3o~e3}Kh#+cvfGI;N_-3Zw_K==yMB#8{h7UafSe&MDgswg(^j$^IMHwG+N{)lbPSE`X(&qC|NIN@0JUl)f_pY4RQ=D@%|?p+WtOwXYaY`!K^B%e{ze_INUr#l08W>|WEu-slMr+r1{8WJ}9s?2_~wMcG6_WuyGbT%@ZlsZBo2{iR{f7ocD#74?ANu94wg8k$^aEPT-J4n%G2_ULid&mvfdydXU2Id5<MFlX(YnBdZ`O^TcMs;s$bTv!CJxD7J>=6l(Uo~6fb*y@!hvEqqjD@RAZg!5Q&HwInFX!V;t4BsHvI5l|>o3M?IaO2?3uvI4VRNp3(`G*>@Vav@kEb<(dSc%OuQ<zXNZ!X)2od~GSKgVup(K#oYpe!30QvY@xE2vfWtvjE{d+GQF$7Dpf->3iIPo3D0GSo78kAVtls{SwNKp%XnH!)<6XwlT<krbauEc_wL9{HFt7rsy=$BIW`+{VH3Ag5fq<mBjoObcLN}J=KwE_MA>R(H1V@I>Fz7bVL`Zk<SBY9x7yi9HG^{Q6yb>pLz&up5Vs%LOEXmTI$m?N2dVOd5!sgiP`o0oi<G+9)%QsYZIjz5e61*H!_!u=FaEtiub!WS4(-uW3GxW=J4RXh_z_VC3)3Sl^wBD9~ZY$bu5fR7|o#_-OrrJg|$&aj^B5Vhbvhfjdry6U|WowS&?ZUSmhVS6YI{8-oUDk_C8HfPE{84fR9BUgd;n_1}kw*Ht?4RsPxU?+gBu5=9Wv|+(_WRaWwysy-gi5qOraO)c4>{a}_wf?ixo?x2#{!FwoXyZL$V79+qQM#3+z1;ZNg#M2^dJ=fN6`Lg$=HrDZ=3FwYL{8NG(U_axO5BF;N!uLct`1Up_OR?=+l9+U%>b<tmv4Ro46?twx1luqb;<TMhQQ73+{m!qr1+Z-J10J`5FG6}0yM9Cia2%ft=TOB{(}HUP1v=|ZpHos3Uz2o(U`U6I)6e8&poCrOxY^#h=X)Ym?wCScv{xXCXMGmj3(PXK@N$|GvTAQRgC!c&NdmVAbh|%61SxM0$jJobFu=&R@yDL(3bhZARr+8A{$v%?&&+{t(}%@3+DD+Z?RN~b8X+Ow@JX#7%|yn37LI<AczS|%<6ye!u4p*%&hbyy%KFEXHUOR)u7!rpq*{#pIN;c1|PWKS?*tvQDDLaOqz$nutmLuc2wI?^|bbBd9Ek^>~K8%30B=zG#(Ma!%VSJ)vc>wq`1)<FAYIO(nPXDvL1uOTV_P@-cx(cY??|O$J~$7n+tr}hSSX#6EB%+XWpso_;m#WRY~di$aTrurl9Y`L-EjsJ)Zcv@f->yvau0WH!j<lb>_j3W-TFXccO0P&VBNJXO=PftRrj|=7V?X;5<fJGM-Uts{sU~5YzBtZa@_X54c5D+gNXA6ny*$3NS-N7WQ@k9QA-ltPzO9#`dY@4)~RrsP;yRu_S}0lEK2ZLdovUK@*XcjAI3v6%yqN|Mur2_WYmg{sOe&|4y`hJYTF<I2Khn45itEjk{VU)5DiLlia)F+)Rt+YZ9=07o-zHFU~9)tVQ%@;n<STQVc19)bXsS?=c~41ejkc^=!R8)+9Oj9Vh(?&wJ9rvz0BxQsV1dS|C}AS;^@;3X@Lyw^_l&BhVbr;s~BxZ2U)cEqiQ`>~V72nl-D7HQ^G#g7nW#7B~ZwQuNedh|qFVT1CVfzh(<?5Ic14pByXFLKU)96l2?>qdd!DwZ?9WepNaRx|zKnjoZxE+^BJ%Du{2J|HAw-4RJcEO8R4_l#8%yJlwB4#W|7{>&LL}e>~H|EKNRaP4>J<Qprs8C>h4;iJXUu5-HIl;Tj)lEY*ey#exd=!$@-Wg^!{KdNnM<>JWUx!g&r*TeImqpqY+3M3Ww;PKB1DB#BZ_h-0JFdsugh7Md}kP^dII$~9p(ODd>oZ|rdwL^=_hcMRE;Hh9$gx*~|1#_Us?e)L=Vsg}evhr+f&7(TO@HU`11kABK&Wr;4%HHB(e3MNw2!_dl1P?21AXn9qI)BH_{kjnR)N?=#>o+1SA<GzkWWjHXta+0bB{g`Fkf~WP?n9)3jp3=LfdEY|Y5T3^wzeAUZR7w;3O1I55ub8}cD>^)Tmz23XQh_Tr{H+q=y(LtdAOUfR&x}w1Cr<kA`$6xJbMSeF1THjaj^o8`%q$oQJnVt^kLW^{uXH`yDKwh0pr<y{*}21yKU+=+A~k`lw6e<BBG@_+oDi^(xv3yDiK^{6e!@s8H@~&l2seh9nV}ZO=I-CT1tv0at6Rvq->@u*EF!dBq+$oxi9{S{c*cJ=Y?~sYZp<0+LPk)paw^4X{@@abaPOCYC~oJS3Kh-Tazn)M5Z26OpJJ_gORZnpLcN}tD5hzke=D>Qr?}`sa%=ESL-MW@Jm+N9l&*%eh``Hu^vN=$p)W>`X`T4$T=9*kOt;zr1pvD#$=O<Cy7Hwzd<mfzQVD{YygHvAa<xas5=8t!#3m<x1rPyBO<<uQ?`n?&CCy=2$vpftZm~^J89h$%rJ2k^Bo5`nb@U9e5jh^be*AACCHE6ezAY4it?I|`I}THEukk*fX0hxif}0+DCv#WV&f;9MTSw79`mh8Nl41-~_X<e7zA{{NMI|bJ>>L`H`I~k^Bt_gKewSw5FLH6hq;V>bqoEf&dx3qdthFsWw;cv3iPf=_gTnX$2slCx*+7<{!~rDwBC!6<tx~!@qwE)4J_P8wUG}MktS-nKxQuxcnLug<f~jA!5kictehA%rD7|gUSh~%H=Og*-os;2r>S0%TESj6>8}}N<woVk?Tg}8-WuB+AOM~PZ?-!>M0W^UmEkIdH87tgXoa%R}i3*9iRV#!778~P~xG5!?GxwVkL<x_7p>qrXU*(VvNRk<^9eVXWN`!>TchZhxj<UOc_T(Qm+1e1>h!TtgBStWteJGLajmSMIV#IK(pr{xJPt7Rcbnc1|+Y#8)fDTH+oDj<1Ngzn`vAeFU=o&pwOsGwEYH?Ex<VG1LRJa1}#jV*s$^Wz(`tG~t1!?YF+!PQDRn&_)o}Pe{wJ!s}DpA5LfoBs>ra;<w#w}$C_VVUL{#WN~Af5bO@+GFGV+pJw%PUxeho%ljo<c&<G{ZV_s4Zs4Oe||5T1Tr^oKlhU$AoY1bL0Mh{E??KjII#_lGvwt_E1V%d{ExclHujdUc?@bdRiEE=Ve66ge9T31{e48Wps4Y*RAV3^tQP}J3m8d6<>EBcb1xi3cVkhK43U9D?no#HTxaogwL`NEu8PrAVXaeBGRVsW`XcCl8ABuhp=WBEzHdi>{TwNLp5V7R6Iu&0fNNw`V3Z2d&yw9$7DK?*V#RT1kfkxXkmj2kggjw4snD0P3W$l(=X)1x|!FT%L{_f(k=*Jh%%fv>LpFZ5=5#4DP>x>ue!F;;UR^<uHFN;kFnoygYWiSfiF_JFPjBX!aK!;P&AEKFFqx)8(@wTiHr=gz%pSY<NFICWak))H5bt?;tPF`(cXa4N>ZNb>IIKIhfWWU7+@+eGGQ9`CGSRZ%F9P-!^kDtRT?tbh=e$Nr~i3wEeT}{$^+P>)A6J-bkz0LA$>$}K>}0I8Xpk>(V*b|De|Y7l*@WGqqH3n_ox?66b`kvV&_aupOx1u{<b2~Oh01CvN1&DqB4>tEzCVnA)b2XfeR4i|BbAd3x|DPm@&oC7u_W~2FN~XM80l5SEq((Ffj)eCAk*lgLmZUZblOA;3+F<LURa`JYxy<PC*hjsD(YyEZq#Wcdr?15EBI6!tfJA!_@Ij#+!`#p4%}xlCX2v8Jf1$M`kU2LZcwT6(^2W-%<F`CZk1130VPD{gRn#A9#~qPDph+&=q7Qd`%R|7W$N`y8aBGee1jjx~hWag2gm<XF*jyyI@|LfDqgcYwgm*96bdMj}@3<<08RKjKE_6u@6WhYlKH;6Al-kW{e-3Odvpdt(j$-atr+zBP!9zD+eeC?bl;Mki~u}$kXt>^y$4muCdh-#v7E{_89|>kDx3{t{JQGspAEE687Canl<IH*V28P6DHT>b|ke|_VON8C}dNH)4Y>FPvc19jXYA`VG#rK&{l*t?yAr5UPO&Zjr9(6uJ0F})`}Rp5TZ0lc5@(9su;zJ?jDJe6R}D0^1&vtOq)L1fX#5T7lEj6n<)eIW?cKSQ#VDM4ejws;p8ZXRP_H5j*E=%ApaPBL!{pxjcJ=MII)!=T162Ct~!eGat+vUpSPD%Z}Nm3KF2W%)e?-})9(X-Nf3~$n)VC=I(h}tjsB+#l2!az21Kgo?NJeUVixMceyFHtLzL;a+}WfX*#P0U&a4)$t8M*;FZ4@b#s6rlUq+RVgjr0u?#%XG6Ob!&!}hW0v6jLZeq^0LQ0F+cq{DX?Vogl)o+Y>nG2LPJ9gzbiPJpeS4RpP`=EfJE`nKO9b0RhDC1PTO1T0kSAOL_$v3Kbe*saF~V7jaEMO}8UN<v9QpWs7A(YvE~(OgU;7Lg&etOug`c%?NP&z)r?U==YMxKfJ$jMR*8pGCk7pu1Bc*boO(Q|~2#r5qU>?`Nh7=bXNi73EeEKx_`zz9jGqog3`;Jn;M>9ZtcYq~WXT^vGRc(6Vj#dLH6*Ge9ReCrVj>^x)(S3UU>TstRt4LX~$;cFBG{xR3le7%?nDcaR`n$Zut_Ft;k2D4?V?BWYLyB|exg+_euFs{vuO>%!m+aBcz0as|mFv)inR5Ra8fSJI>YqgC&M@%h3JA>{D97LmvA;7dr52o<r}?=!DQ`2$*1b`?l=9&hp&OB<>jv6iTECY>Ih`dsR$I4!gc)S9p`)1aUEjXwW{SC#3(!5E24U=Sg>*UVAVgAYL{oMTQ6AbCosQ>OG=LjzGatGN-PB)p&qU$h}q0Lw(YW5I?^LOR-_SB<pb+eFa*7=qb5Ty$LY@qdlcI#Z~UoVF{X6|JwP;T8yCjj^s%b$L><e#lRNC$rAFy(RcWWFb`k`2aN6PaahHB!-O($+Yw`7KWtCl(mf9>f(fGXwfX7OHpT<v}}QE;vqD%Oh&{T7&0MQkG~&yRp6F)n43Dg@~v|6+?uqBEL-zXqg^mIw3r|(i?`gA+B|{BW`%()Gc(%{n1VQXeM~enlqoYIH+G*y_`DCdb*HjWC4izL2-QB2Q4-83s|FGI1f!b>A<U#<bjbvx8?h=NHO7hIo79q@Xk=exM70ImRAQR6^2W8JdBWDj?rSM!Pxv+-WBN0<88bfgQEUr=`V$SI3X>IyAD#5a)k^YjX6A;WVm5D}>bnK!-C*u(jd^~IX<?aHWWloJwqgqze;ZVGWk@g@*q#S1HAVyF2szG@gtX#JV%z_p7Cn-J9{3U5u<4==g$!1Ghk}hom?h1BfN3Xs9)RBvfv{^XJ!9gO<vs4b=_>Pa5}E-Z>N2JP%<@s_6-6%b)@np3C$f0q){M0wNgrz)Le0#;g2Eb>3`4l}Mp)G+qA8?x8L>MEr9n)2w)B0MvQe>6B&q)&PR$HH3LT~(<%gOE!w|Xp#+2xTt(f&T!U&s^T0hT+H(&H=)F2f8BUXK;NjoEJ$r-8XZ&k`T_gCzkF|%4CJ`U~sNPa#<5-hO57-&-hSiy7fsEeQk;``}Me$14M4mu%`_Bw*Sb<>4h#lF+{<2x`;;@Cqb_a*R&wZ}dDI7(&@7+w265%kovyR=p(BBJNTj)GwzK&*|Phx%j1DQECnp)XCbrBpfRAL3!}WYZhDG!^I(E)3iM;#~?=N(dq#qG#&;h+uFMU7CUBK!v&DTKoY!bMq{5eNY)(H$k3xL?I=o!HlN|V6afka5pM@2oCPdC1j|!46OlzJ=|AT5Hp;_%3z^(a!!YQp8zRpnHJ3riKzp3p$H_|4^gw6dUZ-9nzN>`7&tQg2bHK5?w;U7C~p3795@8%NE8XX5&cs@lc{QK_klzRWy{!eO6*$74%zfQV!6>fy&rh*v+J7fc;T&3FO~#SDEhI@+S`!?k#oiXTA@6ND(4%2`jLBS$xhb*<f!3M^PQ@I4vZi}X50skcSq--JxH@X$()<Nf}$Ja>~0GOLU}%m;+p$EmtDMlVGHj)|LKqWql{%5G>7Hh>oaYk?%0;Dv)DH^AEJ4e#6_{;KqX`@zyzM`61**wSIY*5Dp#l{kl$Z#i00O#<52FcL^E4qu8kjSV<7k<akY^OPjz17VEN_*bo@=&G0HTU>fd3vpebFdtvgAgi!nk>^D!uItY~a^v0hD<GL7B9P>(BnBzG~Ua)UE*{X#W}ThyKH={2;-dTy^sE;fVGu0TR@l%aI)u*IdKQXJ7bnYdC{ej14!W0^T<`94DHQV6}gjOYQsg!IDS46nq;SfF_d7+4gZHiq|96oyC6mXyQ+j*7}5q9*!_OYHIUmFbmgbK#<vX#_DE>`?;TY7kCDt{nN!HsWK|v#ENd`?#PfXJ32U5osJwJnT}6mXu)Rk?Tx+8_`f7yy2Pa2vYJsct0|wKFL;84h%|-ooD>udomGw@uiZeti8^XRgqe(ov<9=%Ea!LC`?tt?Q95@3JPpY;Jqa<MqoW28@`GAWt)ZEpjv>la}?`_TNT1O6tmDq6U}Sq|3wfi@P06BW*M=?JZY0X9Hq!Y8i6_WMG7)T2r;d=ztN0)e9W6_eN3e{O+HBqRKrs@k_r@**evizdkOt^Qgp6X%3Q8uki$TRGIm)HL?18>2nmANfpl_C2OKSh)191MMTp0{nBThTtuC;HWGf3)4l8LRB_L;|3_;X*PU|&2l7J(K(lzFy_oEsRG&;mn3*g0w6ysWNW|GP_&*4PH61L+qDpYGmwzLUe(>cnRbT9B7(dsHN^Ih`Le8@ns$YKGSgv<#`<H5q3#bO=OHdNZcGjY;8*drYf5wzhVlwl>zHgT;~c4U8Uzy6&7f)!komj1NWwNC3he`vZHl)}(QvTa*VQ1!GCzAb!+y{^*`Qpa89IbA2lbUwKp+tYQM5j{tDi9s}PtB`sH1~NxfyzVRZV4=PdU3KjvWVtmyZCc8j@i2BB8Ai{bymWXyvCO~s@R9>A(RQFT3<}6vX54KP*+boJjR77c$%l}XOf4)-AbC+oK8*M(x5ud9PAb>dt>V$;^i^FP3V-Gw3_!C8odY0PReTl@#bk@=xQsxOWKF}vPszhUM+H`{IxM46l`6EYliwT{5m@i8vFX&?V672tSjIq0zL33l4tQHOA%M)K3!N<myt@&j4aVh2Ai0WIjfpM598SN>1Nr*Ay>7SJZR-Ph=$`8q|Fv(Q#(!`!EJ<Q1fk8ZU8TpV)GEn4dh`s~SMcwcol-ulKcPon6B<W^mPPr%+-x_MiCbD2Vq!h0vuf_Bb?`b=DEnjB&IMv*yYkC95DyMF2wnw_)T9HiLTAg&QdIlejKnL-*CskVZv&b*vkaouDM$Tp<S`6%cly-EwVh)tq{!x5qkEPvfE@80Vh`^R#oY*~<=@*R{%U#IR0Wqr{ofs;zcEkveB8<sO$b5Tc#B4KC_6%GerMQ7|ca>7{Lu6s?`CkOVZbXn0k%fl96hgT*S42lbuo%7Iw}*t0%{@!4p#Cw^=Qx==Jx~IKi1Hrw3X1n+(FDuV3~`#EHM!B_`&GmgE|Ln(r5mq}Lg;vKExm!?8XB$%$0mR{iB^RHc;PmJg?cI=2mqJB0U9g!HF^Rj2{%RBjV_N$=ZS-qvB7daN#DUk!GuW{3?CR7;0XoY)MS9Ml?kdqh<ltLfZK#;oVFB72y4Xhq64)St*8qMWNR#V<HR+A2EGAFZoAfIXNt1)>OKkWf?hD94iU<3{*g|b=T)2_WAs+6Brj0=Gz<D0_Z7QThDKl*+=r1SUT&VTDV*%vpyxF{*KV%H*NghBw_Ekm1!_-9B%ME)ieYIhWbfHrTG4%1yT>_FGcF`Cj9m#H0|7^Bky_KZ?oSM^2|yR>+rvxf>ZB%<??AF%_DH^CO3v>t>&jms@Kxj71huYASNK6ZGc&mUNn`|s59#USF+wWLC2#9EO**5*5he&TO*mTm9aO-as5?_2-iv)Rj+w^cy-SfH1Lq?bQHQ6YCRZn?1MIPZas6~$k%v(>S^la^Guda<rv2qLrzs|3hlErWraK~D$5OH7$5X}d+EgxkJwpQg9}4<EKPW-_@8q)fkzq$x=!r4Br*B6xKH-xVa2BMcOH`2bY;mZv(J@2H+p4TFWl6qGZUG@$Pl$R@<=n9yY2s9mm&_?h`^YB5dzqHZoFCT6VJ}ZpneoS{dh}c`?(n3;VQ&+-43Wegs)QihMs3fg$<wz}kokSDVGWwvFNqGm(~bu~5DxPI1A$+>shoo@nr@ff(!JySzA%T&*RaPxb!bCTg&v7UNyJtXA%rZ{{{TX8DUlEwe&H@jVt@`%mc71!=J5yZZ2uZQTyGp7esbgC`%RN{Y~4;`4PtoI8q);eecBCfi;*fO$1JRHcDs<1dJx{`aSfGTI!fns%u1jwwv?i8DugdEp5xPowOhYFjM+rJ1$Z^2=NU?vLWRdyR86Ysm_;0#Pz}Z0aPNjk!7z(iqq5#t%QPOA6eWgGHtGfH1EVN{3Limmou1r4M8B0FWJs&n1nD~zkn-%J4aopu9c3%)F9TZy)ru!lYA@At$@a5&Feognc(fR^&jrga<bO*j@8rc{L=9h&VdQ1~>QWVe`ZkBpK*EL!K8Ot33Yb_77I}bp#M@*mZe<~y=Hl>}UJFXw&4vSkrevXK@xY)1lLwHI0-llUUBFQ#At>=mURRKol^X6G)n}gnpBFN6YBKoA_nHR(np(gkJPuxGjSK|K@WmllOyA7D>YZ1=sW2_;FjF$3@~Z;tQhug=;K%x`y4E7Z2cTBGUZ3Ae_B(~K+jXOA_!Oz!d;_C&v`*7kRUG%=1?q<0T07_~fj12rKw-Gz$2GwhQDSI)x9yOI3OVu81)WW*b`4e4(6IDP!nFGMQ0H#kTjl#i*adWFBxa<nXiw|+XCv=MSLj1x1fL$Z6t$;|%NrJPN(vfLeV0TFj%;9&?4hfFlbOs!jq^=$=!#q(LS$0Yz<P1Yxo;>o>WRnzLSDJc6q(DAqlaK<@u@<nZ@UD*rA3H(-)b}Pr=NO!D&)^?$ipb_6yRs7J(EN?cq{zS{nl7n!Da(Cs*&eJ@kt1LP6Q!XcRdi7qXgyTF>1d~k8)CA!xW_edIn27PysJA%_>bw+^`2VKWvE}p{B%y&)`DeiE<_`+|_di2N#W{H>!S^8f7|umkmhn_lxK_gne_MJq#qK-yqq_I0C`d!J<3uAvnphwfwD+4-?97x$iosIXMLoXm1y+NWreV9bDz+c!pW*B2en7j(kv0w+cK$xGc=9omi(feH6G-a9KAzlsQnLfPR9#Q~*p-`pBtW*&(G{p(7u$R0N<rpj3*;GdnUvfGiazFFZ@dg~hD<Vxvqo2urS1C>)fiPb0{5zS3q%EL?3ci5S^+QDeAb7?FEp@Gcfyxm$7_*V6oyYmkc_>q5XFvuLk^US%%|qhFjs`*(^i-%gM(LEc=*$hl>8Yq?kTG%?iN*t(Aj#7D5PWi2M~3)X&?u43iz#yXB}k!y39d*-|sZRI9Vuy8S=X0!UyW;GR}%M+5a$m^c_$A2oOwIWQYs(e4PoMC594tMM|M;Y5&Rc>#U|1AL0Z;sEduNb;c&KH9y85NgMn<~>_1+EhzR|_`WL7Ab4hf89M(0B6g_FM5j32F<=cV$<VbR$Lf@U1+Vv~?6Lbjq~h<^ipv48=0@hGdLex$5+t(-UXU1H!j>EsKI$`T0@0sH}YRl8tzZ6I-c8Qoxvy=v=>^c=KkR_^{`Da^=W_W{R&Y?T~bTNO6F43GuEUBd_jS^0s6@5#MBI7Q|11%4j*o6WIDNZFlt=Y`np=2oFv6L@dzuMH|tfmrHCqXM9rMu^|D9;mVo1HSTu4R+KIU4fNwPlwzuKyI{)Olvi*ps2RT{T9}|$bE%L^QL(D>CGqtN=0qPtm1dhOr?U6kQN&_qxnV;I*XUyc9CxImkcw6XqE)oj6S6WVW~hvMetKYykd_uK7p|;XyXa~8mQo7p45h7S9a2O6F9?0ZN=pi0rinmplRo~xn0U%!R52yZ9HVY9j*+OQHtGr+(dr6!ldh1-J4CV!A2rjDrdJAveF8`}7pzwRL=_bWhouv!=iHtPr`fgO<k6pyZuyfka&S@F$s-Tu%N?TWm7xU6ygWU$??wFiMNup|Dj9jy^3k>-A;!(?f`icD%>%16B(27^x)@jT4vTAMoY^^vtG{UwS1SxW39iCy;EDzTuAV^zS&(H-#%v9-ye@vheUG1S>xf=jos~SdJd`5#u<k=~Srn+|%PMTy2)q(jlmD7*!70-#BoA%60|uwAI7KxlnE)P?#(G3S8Pb{T*D73K{L{fM3v%#7WGUsm6B)5(q2s4ORD-=8P~;<x%9`Wi)!ZW@NN?b0<m*ibPzW`_3Z$ZPpbEC=*3qoEFSrq~yVI*icxv{7;y^G~Z~?MM>^I@+&yH~!66pGAztwGvv-dN4{YJ)A6S4sysvLrS#@V!0h`XukBv_?gZY&M{Z~$=fd0-c0cL^R0pqiz5C@<i`3#5mjpA(k}M4Yco`>?1WfaHM@hyLlz<1FI8Kk6P&E{>rXvt}DM+?XMh;1V|Lg1kRB?cN300&Q(|JFIs9%^`y4CnPooJOq0472iwH#<>a)8JJtxVB+LA?QcvFL1Xt{*Y7;}QbO%{HP!E0MEMAIYc=c;xyNR<wEH_l#6Z(b-PG<!1Iyu!dzR&ZA>;)?nqpWB#d>?Kq&N?i@1jTp(}X(18D8hvc;8!5TH>J4UtJOCnGJ`(={vKsE&$2ro5C_@qqkrrL4yg`mbY0zBRD~UjV3f0E;|G_C>IH#pou9N0uaQqjRA4VQ>FJLkolKBzSA{MF0{>t;{hb*=a4;EW3gNix64du5iY_zH|i~ZA<6Nem=4|t25kiKru#?}-3YON_Xh)FUVWA_LVQ!Pw*XGcLl|zZX9CE|$`j!2PbV3yqgO3_q%1z8!%4UZ07m9(P!KaU(bY#zgbO`h2WGnMzZ#e`mj0fx-T2JpCbk23u+NsrHc+K$o$~kQR2s!@T2USNNg6K-Xh;9&53$b%{?x`(^i)+O)H(`qklle+FgMu5K_j1Ydm%c1ES^<jV0{3N{ljUU(x~19qgue{gvqBRFpwCvlrHJPV)PPGL-p^O_YgH`;q_=ow<^jtfGi>ya%y~Ix`8|$_Hv*Xb1cHEaO5^N6Fzc+g5AZTuhAPhmMUrx`o1OFArtzyWkSm&(35&ml~<98mm9`DxW&Fa4EZa;Q62@uOA@4YO?q4;Qu6R*e1m`o@6dwHmPn2+bxsOkYdNnWbk|@es7Qi+Vh}O>B;E@_q~HB^5K1!)Izt^E0b#Z##(<tKPBl7!2XEh$zYNjS?oFJLF2)fy50D7r>bRjc`~y%b*;lmlY6pu$agbOlR~66U2}+9CFNfja{lq1KBLRiuAqv*wDK*<3{jBcEDnjy00q)*Fj;S%RYB<}Ial<}r!2hmXis1~@J?!j}<;`p9H3pK*>+Pu|TtAUmRF6FZC?|XYcO9(u(`-zuec2`_P^Ah)`TgBmc#GODAN5A5O5vl?SaXH6Vo&&8))=wq=(IL{eh|8Xv`1j>Vdk)gYz=j&6^_9+uX#Nl-M1?>Ymht-;AdXL_Yq>S&w!z6f8i<z=_pDHKv%ZEH0l~EE_-6z1k5GZFtp1JB4|}*f*~$@{VYJ`U~HNE0Wn|gaDqHHc71wU77Tr|bM8Y9#HEce|IO*KxlR-B{$k1Q3^<^CIvw0c6wM_?hwN!OnT3z0wrJ2PcZi35?+yre(u*fyvYerAY*x{XR*QLB{>VCbFJduRAfwveV=pw-W$MJvM)jopYmHiYmT5B1qjCEsU;bX$moyu1SF9Gk3WvSj@8X{Ltue4+`k*++3lxfMPh51Vu83a4hl8;QbtM5pytG#kpscgJ$_TaqDSL>U;+j?+)3RIYn!vpQj(=ltxP<Mo?4cm`!XaYEUaKv8F9n1IL33Cxjs*$-VXpHrupkdpBKEEa9Um;BiH=kE5R%DPd~2O)XaYU%vqWw^<Ta4j8+}<@P#l1AkQi(M>_z-^21BB0V<Q-HuDS0Hl|FRSSSjSH2V(%{mn#j04=*iPHpCv3ob_}xeS}W!I-+L>dMobITAdDU1uN$bh$I-hEvzV+Go6VHe5&G{2Y<+Sr1xPBtozi?K-xV-w+HKc+y0a!B8kiMb=<RWH{Ga|DD$L67{)M7)ZOILF^6kwQHE5GyCA6_uJR&@BwOM`0vsULOl8{$?di`LFOa^Wc|^w8GdAOVS3G0pBr%7_bZnsE%?UzQ79q2NXz(bUHi5^<zT7<Y!Ub1)Q8S@tT{0pr`;aG%1q9LX4Zb&2Cc2u|W-vAWy1gMfI%8$n8yuZY#Vi^k?VK+`g3}w^DT+pb2wUhjz3|5e%&FG4+#~b=IeH~w4n<FyGaxgbiQ=QH&a~nI8B}W{Lo^Cx>}FE^ZRP5Lv45<;z_XbUCsXpgRnvd+<_PmaoS379u%dVDKi@xnA)J02LpYse2q&{VkFmDaU}9-2nD_Hm5H~c5Asqd_cZ?}!_hKAqY)Bcc6tX@h*_7sWWBRPp(Y&Sr#`@Tu)yIB>8g}I&R%emxS08Pn+Z4(4YHx&_&+!C7rwfu-7z+R{%@z?e7gv3iCa`z%d20&}6E3f13L<Emj8dGDAc9@XDh8<RF2<C%DXbQB3UPv+P%wvxxE{}@=qZWUs*J+#LYVT1%`SINK3IRwL%2*<$H+1Pkb^v$sz7M<oGZv5$jry3^d$bEo@$neX$=0#A_Be3Ku-`v{V&5s48k@CI$^aFf4|3PEGr10;1QCvldQ_<j@DDc&oBg3iCkCB@f4Xu9&!OFh>8hA8c@#lp_^I~8i#}!LKx6P<V_Urrs4XCGkS$H3OE3(n5d_H^(DtlW4ExWv)6)=bV*s6J(<C~$mui;D*{`lkFccT2WV&IO9T|o53TUG5vK420{f;A!0EN^T6aNDsicJ>lUsMLy+cpaI#aWqktG*>Hc;2u>PKZk3IyQNx<`0IuqtI$NC$em{Gv+eU4De+*VElrPEN8H?2rpV_T%+hAgWk5#Tn4t+C}Ai5?3A}2m2u3Q$DA;h>mH>0)2(nI5O_wMcw$FE<7d0pB?*cCuRYHrFFWn<zy?~>B9cHnwUGKw=Wpz(s8lDBbz<<I0$f?7VMugJzAoN0>B3_t+)Qcfap5q%qd53<&dPi79!b^a>!b)ZYTw~K}>H!oS70^ho3*vfwn;$k}C_@zUYR8*UlVGL=?s>y(?Fr>8$ejss<7|%EWsud_s=|E1Y(6;Tq)yEJ=AkVQ)C{=_V*I%r;(i5&)*9SG<WD!pYwa)JozE9Rp<(F^)%7->z|B`dle^N~Y{K%|ca$>vDOP49~1XC$XlX+FR52nIFh%g3uh<&yFY_X%5AmA~+rMd9+qiG<POBA_={Eo3LO42JOFo+9}xB225qt%Gdh+#qS~Pnb2KpOu2=F;9kn=`NS$Efu}I)WNEx!<)p(pQD|`f;LD<PBbX$yO~64Vo}OKA;~2QiS4_q~*<}x0fgQQObJXiu%%W`;`b${RK;9_};RoL)Em?0KkLz;R-}m>cc^Jm83U@)P9UkB~Q6&CrFNz9W0_&?$0eM(XKu#GpN*6~&onR8v^aJhGEY%7Z@do}Tj0i4<euM?j0TDzSLYG50)6dWcA%O5QbZ*GAiMeVxQp~Vw(1mW$ICs235|Jd&5o*XEwz2N!nX9ImK12@HfBDBNIusDHJ!IVnNRTu<vbCMSvWVsgd&Uq5v1_?qSaW?VC^TE40~nHq(T~H374M8q<VnW@KYWT#k!!7+t}jvKr8JZ?YUi@MekUhGh)WsvKzPdSVO0*<GeA<F8FTM+voVN4wU2+`32VSnG^;5(=I0!mf8<XWQmaNqHtC7Y>?*7><)A$%0ZZ;_Xv3>=SusRsLP^3TUn_rUhGNotwFEDJdZc<5`Tqn-IrB+oCp<78G6inkLT%dHlRyy#6}u^sJ%f_6XTi89YU=&Cv#zg50#WuG(1;Y~ooQi{M!I0$duh7rbhKf4oFITQ85T%&*nwf;`9cAwnhYpY+AnzNN~tZr8REo;)|hbP{J?|!8dOEeBsmZ;5RopYS24!l;5sbOi?v{FbWu%1I!_ct?E^H7ZaWXjz2j2XsM)#k4XAmh`2vxgSQH>sIySfPf^0+A$8`=^Gp5g&@>o^NKvf`cS|OkjiTWe}9^b3$4kceP!V;u*bh;fijtke8yc*c6VIkW3_?Wlp1FI!<b|t>;M$Nzc;KJ9&x>p5{G@Ic#o|(~QFMe@Al{^-WX*9$=D?#c5Li6=|$;9ofuS9ZR_aa}Y)VEKgO$_IrLzzHbzGZFEG0@BckaU6ud*!~VKLdjRpJTe1Pjj`ihLtanIFq~AuQ7u;=hcb85t0_L(Gde-E19aPGSc})W_i~TpwishPwLXt#|?=<3YBwcmKOENUUgXX9xI|ak>E5uYv_&L{d}fbb0lKzxuUv8%AcBjg?!_jgSlocQ~3qhM_*r&I8A?il2phrfAkjpY?Z*O89(n^BdJ4OPdW}jSdM&>aV!cgT(8Ho)rb~AT>y3Wz(Pt|)I4>7LFXpdb#zC}1id~hb<TIMx}$qpS+86PMn~Ui;6$-7`I_tA5Or0iN(!&%mcQCI>`#QGOM60iUE8+B8;BDR`Cl6aO7yO61a`XWN{p0VH#%`3NEYp_lU+)r#z~ika+IQ3^}qwoVh8N~XZ%=t;Xtbr=06iv&YMmbaU*LB&vK{kSKAP^na&ll5?@}FZx)2&%PFynwnT@gJ1A8(?m|1vpD{&n)Wj(oJ9~_rt#lXIJuphAMH5C;@?b(T3Pp2M+4$J3#^L4|EMD@@yOwfN<g$ZZKLc$7UiqKwEu(+o5WgCBvDpeQCo-zu?r50|UzlTsBHy(*h2RH<!*O3n43Gv9Oj@prC5aOZk}`AAEz|9g%_+z+y79E~YHka7;}(dHSCegN&6cfjg7V23V1Gm8qFG#d*S?}O1T4=-h9D`wvFUU?0>$aPDb~B_vxQXwy3!^&of6g#A!XJ_X}PxI;)T<?gxKR9(MPUu1Or29WcUa8AS`e|pEjf8fz1$?m|oj|iw9_?@a=I;6B!_eNdL@(m#r^^s>y`OFgU33u8GhBUC|rMSWpSY416n}`Tv9=PEMB1gt@|7O6h)aqhMX}7PSb9^NruEb3ETWMw($uD56po@P+bxArBP@ox%4^qju1?NybdL=;L^Z2LBa(h5zeTb!Fz?JAa8i&U1~d5}vD?|F3LZNq#Bm%AHtUb?j~6RxRm(3s&ax?Oq4vA!^9DEn_zL78)Y`nLg7Yx+#b}?ph3;O3`RF^IUqC@K^XfdGap1I?dl|ha@;Iy*EnjC_Q(AEh^*_SJezmVVOJcvKSw_e3iY3y4N&77XXlR)(kEO0h{t_b}yS5oTqDN?MwfM_9cHZimJ!h%ibYEhoz{V(EC|)@I+ettMjK?kh0=v%UD5+f9tXktNY^_CrAA$)mWU^+QuNP{~IP`X&0X^1Y#i|G%HC7U8pMP2@Hw92GU%f{4q@S5(JDsoI$6RybWvySHPo}KyMX1bNIzoH}7^k%18IwNX+Qp<hFV|O^>zwfw4sF)=Aw_3DVd3H3CLkoXnfLyuRESU|bY@P`6_dudIJcgS1M@Z3WSLn{u>WS(2$?Y&w)?ai;&Y2Ia$JYrsQybgzII+tR*ZUSe5+QnVTZ!X~8*ECz1Fs)E6W+m|XV!VG@Pa5He$daE`9b%F%SsS`>{;Qz)ggWO~f+MQnm+f<M8F|;zjvz+{Bj}pk(52=^vPC$#7QZqIFmtt>ITcRR1?{R4~7`=Q;AElkrrP3eSk|s0!0TbR82Edv!EfQ*2C@#HM@xMH<I%<Kb^jX3@s~X1RDHetbST?sUX|7a|3l(9EoK71s)ASs*8rkdSz4iO)QVEh}B-7U+m2U&U?5V*aUxV(CZB0l>)e3z6Q~@q)CCt^$72|U!Om7}qJ1jnEFZFh<#Gsj*5O_7evo=g(7$br9phzv*%d+GE9~N}FBBI7M=Vwssi7PoeQIhDTl6(Z)YV@I`C2_xR*hqtU=}5suW<OF?`Gkjx(M}8?rvnVE)d9v$I|}WCmgvy;&cePP@{H{aybSJ(ef5eGq<3*P;@BDzxv)<<q9bfFT=~SQgnN1PV+c|d_#MKkO(!4*?)u&E>FHvX5jEMfeGQhITS-IInM^u@9E+VZJ4nz@C;D;G0UCgnYv$fdmicln)^a8@(wITsM_ruQW}F-t_oaPFOZU5;Xfo)2a#14)SrieO<A4M%AoGPnV^>%6=#|PY@zVgd02K`gh1NU+o=Z}Vh|?HV^ET;7v{>%^LIF+m9bhA6Y3&yT_%h?ojX5^(r$fcfNIQV&K6{1^{eM*WK&}VLgP}m0t^poN9fHZ3M_+g%m(haIbicVfYDAX+f(Er{n_m^NIA)ve_OrE`{2(T7frVKJ;>;>$Yef6_znLH%+vr)LO-Rpz2KgabxX>mk>RZPV;K?L#lfp}R=>&$f`LX{%cFWET_SpoesqhImKqCwPo^iAg#brp|a+=Cw?1`WpEP7Rt&~+S8H#9$r4w_A4&$}~$l1lgl$I)qwo|C6dZ#uEPK$}4R#t7{@K%UHdFnoO%##TvNrXshT`^(8uDI=5{@BDz^&-4~4x(x3Q%N>JDj=ht)-V7kgh%~d0S;>wg;R;x;H#0(LbX{N=Ca|1U1-!>oL6ngl#IapZ$pl9dx68~*|J^+foz{uHnJ^8Wry`)<fjExcLfyx!Vb#{uA3-B7qws;T(L*wZnSI9Zyo)_Ve-{VT(lg*+mmao_<k-nxv)a!(qTYBZ+xFve`4s#=70@L-42S}({;XO9-i`b*n>u_zXM{Wg<!aET)MjF=_V1q|!-R%2DI8b9<aqBWHW>;tID9a97=5W9Gg3XcTKR@ZA8;nDhX%u=r45fv8O5f$CPqS1bH=@?9ZaBJY&NoBW}NRra<g%!#0{7E`j>&`>{(`iEVRt?TBt2swi1U&yqDbX_L?I~4RT&5GzJ&jNi!srr~04XYR)Znn5>us)8osn9xJ#cF2S`zn5{p`1y^*=mTvTbsW{Xa#Lxs-Tnu~Y4X_a%m9W^VS~G1d<jB`pK1V{oysMabS4`_wTI`UK<~UfeA_|QUfV0g^GZ10)9J&a@)YOYLL}kv|?hk0}dH|<caj@HiNT@hqgC<uKW5A45W85s!r|mFQ{;@5BqsZ#PqsJ~ZXHNC@7+_R)Cad*%Fd7r=gOGqH&InY|`je_9ZMG9A^q)H5S*Im!5Q$%i3RfW+f*PtIEpaArLvo8xxc}}LTZGdj=T`ov4Xd;GF*U_nXf-Z!AL!q&j{Tre1G=u{zxb1B?ryPABx6$VxBs~>q@$4ypw<f$Gjv=la7=sT#{VXX5Yv68L@rQQi*24xmryu$(>Uk_9fa`<T(QL*YOC5EYw7WCa_{Zc1p<N|;WximVT^67F<Q0ipz}KvZH{^`Oy$!z<I^{BEz^#zwXvwV(Q|S~MF#B1+`uXspE5L%aOskF{9)VTIOlItF)8^VaDg)P43qI*c6&}TcnqPd$;jF$OLRb!#R%>36LJJ69M@UYPGcImS#^SBt8hV2kG7UNCa3n07gJ19aQFfxRqJ7+1#Kws(VgifzuyPZN$hAYL&)Hc^UdDX9yvt#Zi3m4>}M5(iv!E#buxr*wk0_&IZN0t;ATj)SDH`aW@`uoxDo@bs7X9rq{fuW6U^HZ5o#=E$x3_SK^8fQc%)m=sqr~NzD%;V-yAQn)7ka36(}m5&06NTLkk%4ASH#a=J`@+0n${?AQw`fuiSrE5}ZmC_0ZKxMCCEpYe6C-%%C+!mBhG2<V&64j+Ioi7+KaeoUW7qe>orltac*-j*Q$D5|ck(2>(-M(P(iFc^GNizixgu{&YONij)1Uyy;;$HMH+7Lj!L0xhZ0PnZf8nom^C$stkdftIPe@omZd(o?mKeXk@{L)lx%FToPH7=;YQBv1*J78O_UJk~l<Fez>BlhnTf-&oH#T8A7bvnNIg+pu7X&C<YE*z%7Fyjz6viJt(*^zrGf*f=e3RZ9rY;(MGQfr@}HTU2A9{Lx>LDg;xS`w;2%c#obo^?ZJ_d+1TinS5!}k-!10U!|W=`lNKMvODJo-X}Ia0`5W(W$pf!TF#Y?ozmADvD39!nQUMJA0G4l)FA#TgmQW1%mz(}$iFB8O7xU6Y2$7yVh4}cDXD=AGTS}QyN^TR9r#c1z00;mCi2#QHjsQzCP*_rF^x#uUm+pO^^b^Dc>3_X?clR<gM#NGe)RqN!0zR)@vU3EpVMmFnGmW?+!!#1PNcguQ$2Ia8>9&%L<t^Ddk{`Kt7B}QQZGP&#?A6ido1imeX3xt^7H7)`MSi<bnF6tK$-+A@O=sfP+|bA=Ga6?|Wl>~kcuuVO#M+ga6PssQ@BU^C{c|%qnKBHK)KgdLqA}9OB&{D0ua4MsY(O9cG!SxaOa_2Yv2G>COZqAacICKuAa<C%`h8BPgQ`Sgct{vUoG3&DylondpJ}f>N3ET+;I_~f-J-S6=4bo->`}ICuD7QzF)|G2Cig6v)1<bACO1FUMF+!%=T!$0r%*v`cexr>WvXCX(xJryHF{JZ4CxOChb3ZFAEwG9m9hlZf))xxp+F!LlKP1hNDrb~E&Q~RYHO{v_d@8WEn|NrDgeO@yGRyht1+XT(EVW++ZRf3MhKHhS9R2`VPR!Sgn1McARt^2m<8-=2f{8cN++*UdJhl>1RwdgV@O8Y@#k)sx{d85@0Si5WKW+TzL7h7C?eu12?$XjAgHxyAjp7M!)ee51h?yIRaKW9r8Cdw>AWH8QD&Fx+3pwn`Mo6iD&%`bf874Pf6M)!)V=Q`@p9h$vNuJUXMeVFL%Z!rvv>Cv;*K=q9_s$#EO&mko)^5e%h+Hj&i<-Z^?hpqjPpBg1B;cclv+nmBPg>#5EK@aNoCT2IFutnmWHuD^~VP+k9<HWa>mHLWK0kc<*mq`g@!>fJ0p6`!mLxP;f4wXGq}3^qVnOxoN+tBXJS)CSSAq!KR`C^7$|J$DaBD^T$X@?>w?Sy-H&y>>p;{Q&iSs}7jnALVr<5A76%SB0O+FRtqo{RIHCw~X41~e0mI7P?~yrEIvs#4G0EebcVJ72+U1|`r(j{*FuVFWp&pD_K*9{1L&H4C%#%AjbMAJVt0BFthA}Jo7v@p?x>~Xp&#~j6*|I{!2PXhbh)YJdU7!rxdbpJTQ{k!znl%o_QypKesEI&THZgF&e9Dv5A+5||$g><KdMRF^-?n^n)vXK0Hu0uxnkSI{O3gufIz;fOXq@JBC=Bbn*{Yu$90Y`;23QUZMl*-Ect@Tbz$qr+8d9WQiuyF7n82eTQr`Ic@*^%G`3Yy!C()g~3?6pN<NHH#?@t#<zz(i6G^S}0{7s`X1m}EL9kl?iSgK$<(hQDzW~hOOL}{IL#pSX<&<=0-uW-i%y4gncst_J*L^LUUQvrWQnicIY2W&C}WF$-wAPMFRrcic;P>pmVPp+Y!(Zu&$0&qt{Bf!`7ai@;M3G()PY;yCgn_kc5j2ysGi{~rsoTPPgLipr7Bm3yel$sKI5;z&br33Jyu2wz@^ML2uS6cJMhpyh72@}Pd<Z47$meZ_kC^SwxWIZKfg?;N%F8lm~^!vhY00UM_tLe^8ZxQKnQIDdMtS8r1>NOnjoj`L12{pgf<W-=1px`RN8SPSc;7E!c6k^SdOHN9_L+W)ITKY4?xqgUDN=1JT-H$`&V^2p^COQo(nk_#okNQ_~dv4rNCUoEQ^)i&2P1^UD9rvAY8n?{xpkfFeLS*cQS$9zBII6&sUKAp7>=Z{0Og9tTI*xA`8aSLR+(qj_Qk-jbhEo9-GpE8Bnj9bB0<AHT^usudLODW~X2=sq(3NXDawEfs^HHweFAM$eCl-TuR#|h7T9vCY;v)Ur($3Ke#Gvtr2n4&*9(9-jLw&|vjnWJEJe6|6O53_&Z59&8!qtxZHqIL2%K`{YWcLSc&Kr~`i`+@iegHgR<=ZuK^ItTD!pBu3HJ&>2>+PW=AF$Ml6l`(j###JVgem-vsZ}xEUJ>o*1{mr&-4Wn$D&0pbLxJl`8IL~o5G>47$?idAz1ZxHnLv&<Z!`i(@2#TI^%!C(?24AHuw0w8b7225yy*5mPSIhOCVsca{dR(BJ`ozMsj;KM!AQ8O8hPCVfP{JY(wJEkgk204DN{a#DnLXNfn0!uAPEbhkoo?^UXIqUzD-!Qq7_HjWyosA1@=U($15Gcv%#?h$jMbfWXby$*odzfANxxw2}-$j&#i+BTuk7`4OzNZr6z~`Ebh$rS8wFMszOAY4-M>hK@m{3fCk3|f_b43`D^;6J`t^|n|4^f%C5Ic2nUpd)CU@qx%b@BA-h1K3jrA9wl}}?+gYYJ_bZ`Sgm<#wa~z3XNrkVTVMk)_Zi^>XS_N>T;!LWntbgJC3R(JiGB6Z%WZEb{yxIzMswO}TEMTOCq{V$iEML4v94Eeg6aTp;BtXl+d@w5o4sBl|&H`qdY?<8(?8m#|%zz@D-=zgjE4x6#8fv6gKlj<grX#xm&qdb33Km5bhqHLvB+960h;%wQ-5_t*dieNX{u;xSyDr&&l%ejj@M7;~p4$+nM_l-T5p?~|dG!9H&fF8Rm=hCgYuKQ~cKjIPKJ8dnH}DNvo`vu2Gz8H%974OoK3Trqb-yWalbd!p@+;^jw%dJR^Yk@cpDo8%T<KCua207uKufwMy_idla%@9)p&}q+_{t3Cq9A-llG<)tA9Z{Z&?Yev1X?m+k=b1oH+x+9C;5YzTxg{&v<CY7v+a(6?nCAYsPG0s6Xf&k%O!om3F+P8`{!8${cP_@GnwPA4vm<`NPsw?nKsQ&&F~(LrTHfNP5L8xU+i5@KviBE!C51_PpjT;;kwDs&Urc6C3@Kgj`w$|F0--WY7T>LAp-fc+;hk9znY1l_Pa4on4U+5)FVf$V`7(@)ED}C^&oQ3elDs=r8Pc#=$xlrx*fivqHi#nN=dZEd20jc2X&Z=!T(6E%b~*fr$qc7Qw$li0&Ia9(22%w(gsim9f_c{jwZ5P?^M>+mt-zZN(%uEo*w}N4Xn>i00O$z&BCxg6vO6g56e)ADK7lt<n+~LM&jWImUaOX*xT}HO=waRiP#D`NohJ)z{%%vcnW!#<ZORGTK_@@sSm^Dh<zbI-y?L|ji9sDPSY?{07{BI^H^-6AZZEiYl*HNv|6_gN`hODPm;<ydd+>}_f|)nM?8ZPA1$#0k;w8=f93FIZgyC$*=q|(92tMAvzKRfxMyf{3i55iu^Sx;E477#HRIU@073OYAf5>yzz)e9L52&Go9yxJVzDWjio^4+^PTPyNBT6LM;(EWY7p(r!Az{iN=|=x;!h@EW;{lPB18n=tv<dvzl5)1f{wiSEs`FjxTK8>t#6lMoN(VRphy$H-4TfpilgrQ&mY)O>{mpXTn80lain4Z${`4`Qd8bQ`VYDjd%O2IXZ3_wp3C|13Id7-Pb*(|J1j59u39|gzaF{=t0XU0yk;^_B&%)$n`EFl7!AwEB!!0a66ht#2;N1qK-^_bb7Y-m?+A>EJG1yIFzKSHKmK$l5zLm+6li0#VCls)SQv9$MFaKO`eyYx`dl%=0`9hZe>F*{b9b!gUC{-dcH4tR&{2);eMFPq`nAfVs#f*95A?xv+jFAV$?Oc=KvZelTDT|I(ALw@LDwY@!16D5V6|)$VB$QIae%udj39}r+%8$K^VURKamVa8+&P_1!L>lr(&Ulfx3wug$g0i|H~U!Ks%)f~zgd#$VCPEPl7b1O*w1-8EqJU4#u%7!>!5r0y_Jy3<nt6g#NM+$odfI|qG&?zayOhjP6nFFWEnzvi2>0^EP#!h$Ysla(+iAI$4Rv}U<bN&brc8_h=q|?-mhY=stRTL{_AUtpz5zpbE~_sMugE)C+<5v2nOR^<!f&*-;!;*^`=H23PT+rPe-Qy+pB7(!&Ms>mTz(n;&JUq>NhmSEde4@7mk}1)sp5!xs?1T>AJTfEA-OilGG(7H3<q1Vg;G?gK;#kkF;b5_EwmA2I0KbSzx?SYU}^0)z3}IF7Y(MYcMF2rpbasiIrAfk<nEuJQm_x8VZq(>yv#`yH{5iP46A32tTZ=pLsv4j}qLM{dqhJ3Di(kEC(dw+uzrwhC<}JL^If)5kE@F79zT{-WT%1ra`?%9wAiUUqgD>r%mau6o>Yzw9hH|P83J2hOn>TSAFOq@wLxK0jx9Dbefl|nM_BXmA>&j*3Fa_z2uAP%V=f-{gkf6wpI%}7e{)j*z}CUvzp!-9{CFd>mb0n*Kjfbdm+K`6e3qJ6P5}gHf@ab&hCOc#F?v!djtY1xFe!-!LTBTxG}?N7f5JvTPG}6<1Vv-rWcRd$0OwZic~l88@ri44~H_d9L*z-J0)Ufhe1BomQD>hw~a2JZLH$bZ5y=-kBBv#0|PUTwF<UBC7=@8XC`jXg4UBq%~M`r0-aWuSFg8ef+Vvr?95jNQo1rcoF{uBc`ONV2|XhjpEAQ32`=|b*Y=tXa*WnU%6wdx^+N^DY@XLQA?$9z<Gt4&JKsGtD~VX+k2>biMSf{Erp&-MV8tI};ckx_ZAX>mK>i%-$#@qTB+jg^XL}ABnrBNbm9pUCU_=;F-QOmJK4*+df=hX#RaD#poki0*rWVzN81Bp=9ftWk4g2_)%)+hR3LzSbuu)7;x>RdG;TnjcN`R&mbO+G%)&5+%MA2euG3c2#HimpGcuw=T`TU0(a+b55sJYlsmIRQfKXi{w4_OZRg$l}hT>R4e*QrB!ECJ;g)WVHgclrcV0Dws~4~m1|6%vj$;AyEVObsd){-DS248V2(o+-$H5<CLW;NUE#4_A19vWceFh~%Htzd&+C3h0Io!8f2~0)}_z_~k-$fqGndVY$j<IrA?tpL4PZbW8A>&JmGE3@7t$a^BN1O2boE409IDDQ?P+Jw7da)!}juTN%4tIZUNsYi3`#4Cs{HG}*m@rgt_{u@PSy2e|h+x<52LhBX8ylj;N&2Ch_u_ebh~ioo?IwPqp^A*md%JN|-(mY6iQ4SeUOVqu(uaw6WY7CmFN9fuZ$yBt*LeuZL0dMBP9^9pH+V{7r#1v^WjAx)vmNcc^Z9m1J|m1r+ctN<(d3+gLxqa%TEnHd3m7K8Mp+Y59#T-GLMI5KfE6Y}(z)N&uzRGQ@4B(~?svuj3kh(fXpC9{zwO+O}S-qagNazw*#I!+{WDkI9ChEtYRsuWL-@S#8?u8jZ~O-5A`-aWx*gJ@?84ukfup&wVYV!~wXC%VS1FbjdehJyoJ9YAn%M*s~;n=YyFwhM-i5et%4gJ5mclxGdnO4<M!v+L?k<_CnzPHD|+iWJH;Re4-DPFYD87z~ZlsC1C`?xOwGW8p|MTuvbZq0$GgK1_t4H3Ys=cJq#i21?9!rPsgYw2nQkQTVRamb+<J1Vd2Z5J_s|aC|{ZI&FurrBm*_SfO}=MyF*gT2Xig0Fr`JEC92jAf(O!)Xj39Lya4WcCSH(?5RYDwiOzJyZhuC)y?Vf2U_#}uh{<+U}El`?DSK&%@cJEp`tdG;S#URX&V9Z$(6-!wuCs9*)a`Ji{?}`E2PtrR0e9N$yogP`tO2cY5T&b3e_<$-uPgBY|6BBmseCKk>vdptx>8h>HDZP1N<pXM#E}7i01xuqmFDPHy+2vl~+$&K{*9?EI>riA`n9OpM05G#|A>PBfE};MF~Dh@i>>cn^4~;1fn1stujY?f<1_+!tlu&>5Jni7p{3y=7LC4@Ud3iBiK;dJVIT|(eUu+qCa$f%c@OJCd%I&yTp^;ub6UGYwnqL{A2~N-(o(O5=%<lnRkb1RfdWjC>+{`84HazMPMR6)=PEv;MiP+OS@L<P)^-8-L-6rf~=Dm3YN33fFR8s#3Lbr+z%cHlZ}hGy)=v<o~~zB;R8wUs1G+fhS6sMHuowq){VfKc*{-j7`XGva|85E`MXe(uRoPp4dN+nUJOX&W$kx1JbE<=dm#PrgwX!bNOA4L4$hHyN#rVN2%#bg$U<vuth2GW_FDT3nQ^I?S&d-QRE63%_o-Jy*H(PmZIZJ!y=#H6i&#d08cL8;Qpti1rT3zNak(Hko}nN$UDlLcqcp|WcKo#_mET%UADEC}zqNJfI0hj@`ETXvA9xD@hK(*y%}YUzp*&bQktc;CSEGs2>b^!QCRh+TQIGV)v}6#b%TD9$D!iEY+M0|fp<lSdhIvVl{{UHmS&VrtT~4ZFoRHF34*AOQ{;_rfjjFH+K@9tT6OM<Br9oS;4SV_kwic(kx_uL`zM{<l@DVz2QERV=E(XiTD?aEB1R$??wi8L^D8~cNP-eKT@AWpuW?~8-#r&Bz$so5u>to>PX`bJ)C6MZ;7irj?e%>o=L^J&P^0^JDw_Tv-{gycodq=qzmTcROc9?{l7C$@P%rZe4pwP4cI^_%OdmtF-?g=(<6=q=j>sz?{*3z(W>bT)TO+BFvP1SM*UQGC!wtDVvKf`W{e;sL|YOo4OQ?OKqye6G>k0iDLUI!6!(B8+o6_XG>5T1giG`ZSkWM|CaK=lmIpG1iv!Yw$&>jMqnwB{BD<E*713O@*MRK1TE1`T9Ue^*tk3eNi|fIqM3{5e19oyi~Yg3f8095`}0{Pjp^XaNVZx!IzX<sX4wW=cpyNp39oyCXN(Zx$Hb9MF8Gfw+hXstkFPK)gC&E?*co3)xN(2BF_*ZCTXbp!RpVxPhUQ*%6k_;6<``x;N7SsB^$1mP|@q7NL@D6T1-@!+D!M6tQAB!(aqY*#(DuaI-mQJiLKgzX!NcywueY1O}eD!thHh^SEOhi36R0ji5hPo3sA6+d3u7u<=d&7`i72#^=lJA){>Q0|F^C6L;lQ`Eb2YZ=)SWzvl%{dIY-&$emDM5$FU>s%;Sxe9akGh|>Eb>$2q7!S5JY(;{!e70B`I=W5ZdK?}sz%qWQ#CQJ=$S|z8filRFCUnjZiu8eql*lpdKZ0PjgaD=z5BP|=NnG10EaLcS>xuApzOrT}N4~(!447$rx$&lm^l=~)XrGoNiJmu!}mZ&zWy#f)wdv}uP*gfY1ct?>;tWQ(An6*}SyEh2Bb_XLA24xl{NG`+DSZ2}BC^Q2$@m?{LWO}gdT-kL%hihsGlz-PTbK`Dzs1sr=$39(=F_^IY{9xH7Fa}R|^eCN#Y52BAEHG_BZzyAYIeR!Y+!99UT4b?UjPpG6C7`HItV=#Xhdzx)<{=;r27#iLQS)=hvf`sxh=|ujfEKsbvcLEie>#H$_jrk648sGG@4(7sa!X(1)S>bgmfxxezi8R;h?N9V1!@D}axYea7I|iM=zg1k<`K9nwSj=>5SlltnVZ_BMDC_^9wz`9mM*ibF@cz*R{=_)Y!gd+U1e%5`MdJNYO_&WO<nHE;bMb2K3n#)@qflj-oWG0JZW}lZf(vUkzf>b!c^Y{T3)I{Kn{ug>!x`r5ouA8RjJZRa>mN5Q`8kech{ENgmJJI{v`?^3(2dcfmG5;`U&1w1ES)fGeFOsXC9YsR7^h791<z^J<daHoBas)dmtbn2zg#-*H?3OVS;jf#OBZ7zk9<9U`<QoRT|Qa?@Iqj>&`Dw%h0=nuuCmXV&i(58Q3rHe^z?x==M^<XznI8Ji0w$xi%a=$Hj1M&0n*=l>=28nrlt`R2naWXV5~liPHRzWz8rysf9D7zvPz^J$E{YTKS}(x@FIO(V$l2dP+37D>!?$A;w0mMoBi<gV12lGtFuAyAs5#f=Id0B&tQ7sg}C!^ftai%J)J%%#VEpN<G_y0jf|Y6b#MWjwoN(o&f4{_6j(3LVlTc{<t>sWINRRpqCvweTBB{v9HkG+*~j<akWFmC^J3dW~f4FACte{<gN(x^@*-wD3l2cOE7^IyZ0tb1GL1nuy4EI8w4(`7r7BUbr@CubgWIah%C_r1f&JKxf1u;c?jNyJmwC^kNN?KDKwf^`JvEg2K6q<1_@qpW2rN6i)M%*7b4C{B|T)(9Kw_CI#z(Pn|B9rAN#Pg4uc0&um+Al0~+d@@5kR^m~>N`9sq=;#~kg^C8z<dR<sX^fh;r7lJ^VOpE~gA6++n>W_v5by#SY(r}SrRq;Tm8Fq+Vaa2miN0Qu247d4x#jsq+(jl4N#!*TCR^A^(!K_Y#k2J*0s7SzK^vb&IlP@e%k@)m9TN2tsIg<{P*$qPATGmz;3vD3_tdyNS$J)@<Efbkorbn(E{Rt^&trHQgtvT;p?5$c+ltB%GkRbbG%Cv9SpKer}}vFIc~D9nDoyH46#*E3EUwduu$xd_l@dqyYrn$E($E2N=D((}J0q%DEeySZi*vqR)O+7<f8z)HQ^5+d>kzlj*I36=PUpug#PD315U3KbaCC47SCOtrvD;nYvS3@8~M9>ZaH5Qt6DlSCn{Q$nHXR?C>L?d>ulFl7dDj?Q*ulA3uUXrKi14gcc<T-BCx>7WqL>R>erl~N8rgwCw+gJOFm7tD>zIl|(j^n@USA}DZPe`sfoP}A7(vxZ-i9i)BPm(Z4iR2(iXa_P_d4W)&~p(lE8_mn19I7?em+Bd+B6mxJ_(gM+@{)j4m+Jp5h1%to1Kpt~29Wi-k?vowE(|<&7=TRW^$X_9_u;)7p-{@W&g9GWam_J$&00O_ineaw@3{KK+g`*$dD4`40nsD2XZG~i0X53J%#XD6T{E^$BU~Ib*(e22A0>n5WYa2p7n|iF3S}V?cSQNu;@-VHAQ`+OfYlFfZ-%?+nUlJX44xM3tB)<HG)8OJ9k4Af7Y8e$fRR>GQ<tdmCK`9K&-grQf=lF8w!$xMG2)C~H3g<wKN6<2lzjb~=T-Kyey_B+*@Px}IG}5`=7~k?mxkP4}Ojr%>vRHer<a#1!bnP-olQ=GPqi)CSpiNL~YCN>Uq#R<lpf1UPqnQYj81?T_-aYNirHlIS1cb$Jc+Hjw!b-9QVeND|2RpLJUmYojb1~f+=$jgv3+&8pun&+Zx;@e$4!dJ!LFqgJZ6y$1e_y)Te-Q!wgBmoq2j16sqTq1JOgIy=ZKZouGr~!+>CB7Fl_5fSjSMmqu_9sw_3c6`LmyxnOq>1C7AyKmw)F}hIzA-M_`|mx!X?`$+lk^P!}O1>7S`(Fv58<&z6}xT^s2CTc61~b)cbn{y;dmxm*+gYc)?jj&>}sVf}VdqyWz9ayMdF5OodoOhXc}F+Nm5KNvL^0ayz`*F;P9KU8Olob;=m%km4<`#@j?(|D=M7<eKaM#hS}2k(Tx>|HGsgqnklnl0C116a17bd{5iUH_K+GH_QhQ=OIUGfLL1ifV@4Gd9xSDHw!EtJw;N4q%#L6$UjnOmI7w~IA#44X%~TjJj?$o@mj*;OO-@&q@EgT&|mr#jG~p2=HYxu#@>%790;xD(OsPlnYr(XT3~#e@-U~MHR^C`_41)oC^KfvkMdS7w2|z&`JHm392b3RmluNa9KAUe0UKit-7-`-5TtO_RH|7pf-&g{HgM-@Y_T7QhU&=#TUZWu?wdU=$`Q*tnFN*hh~Jaave>F4U9$&0$@3^z*CeVogh}j2WW2uvsF5GMbsc)1$yR_+Fa8ehTGDe-9*}>V*^2rNcr!%F`VAs*LM(X|tG*{$a?!LRdU2PNu2~hNz$q*+J^E({Ng2~CeVzGLiq#;Mt(+O|;9^9aA|cpJE^%0V)AO8{p9BIZoM=G4ocwZPvSp7lqqOhs^&p-nW9TCDRXaGfzy}@xsrcXb&wX?|VO%}H60Jx@r)6AG9zxJLFTSCYgg4mi>v%GSx6PQBmR!fPk!$hNwy2RRrqk%sC^<DC$C6rVt$9o8;JPc3!6=evKCt`jO357yx7^S@YR@il-<3_nX(t+@u~mHGnE^1OeeITr>dk9vti85D$MDn+sYqAcIs4Zen!u(-980f4fWlrV-NM;Yn`j#6L{$SCGCW;bSnJ)8SEfb#>^RH`?NWMr3RZe<4Nk#pk@95blS}*{DCV(OyxyH#2YrX1lmz0D_lby#F&ReX30Wa$Xf_Z#6g!`^How34aaO?*_K2W0Rto66ioA_EX8tEPCl+K{Eurh>Bh8Mepx?)ET3MW&vKXcr$$ia-$L0Vii7C+eWDuy2hEkpY-4mFGHE{c%{i+AmULdh$2GBr-#f1=zwgBE>Ox<mO@MW}&&sSwgi0Gr>CC#6U2Uc`yMcB2nJ|aLDNy5nOKDv4bfRpsf9(!F&Og)1+Qpd#sj)838Aw}$qat2;MZBpMIEp??j%r|J{|6dhGw!07S!PvE;to4yX0+s}8`~4y)g1fVH7M4}<HHmSn69#N)wXPsCT)Mx<(QJ^~?E31bS7`(T!Y`1?Fm)Ho;D|vZ+xX2Zq4od*xT?^@xHxC>#NtnaNFV0E*qRa~H=i8U)|NJ)LV}5pxGE??du6BAzs*oLICm25D#~tlRTwZ=t%tnB=*{YNnm}xg(RGxtnlem@Kw80@Sz)5uviRqQi_?V>fO`LJXZl+_<z+2g%yD0FP!2q00M?$Qh#C{mrg&rHv*l02zV_1Z4#HqMBJLKP)>qMV(V{D|KC#H&+N;u{32O*Y@3Y_r8v+lRiLTwpL;8}tmts`LPqt%69Y@Y)`|t1vWH>bz0cO0bD?oKR2Tg%+XUDo>kGlyRyY&*JvB)WC4X6%Olu0I;QksIC7V-C{sF5`;!vLB9jsS~+LYU^WX^5f}<2p!b@-Wae2&d6%n$^ij6N8cB#KI;vy+~7R2}P6?K_U$sV@4FC#qgjp!lr7WgM(4gDq#!{A}29~AxKllfYSlufiXEWkhEZ`K5?LBsK_D;3JMzteK0nK8gzhUgal*cVkE)ykg(7)3}mE=2z4^HOu(WFT4tk!L<akq;GmhP$V5;iWNL)SAh?7DljyRRz_(~^G^!I8BlcmE=M##S#}ngX@q}X_6k-AoY(J5}np$fGF>bXz7dg4FQyoP)xBuL6XTrB{b=BG1Wo7#GT{q;WmU520wLeqVxysh5>wSJ-)l|?!Tny#oBpNVjErDo#Hqk{)%$gcWCuLGG_-<v#-}$QT%)6WKoP+!xHm`oSmRUy2ToCa)Ud#1&(*r=D)zL7a03oeNWQ-r0HA!ppi>11HXfmmR?~K6Mi|?7`T4MwgV;dnXu89Q;`nXQ#a$JMX{qJ+Ct~eWI$j>{j+jlAIlcC%94*oiP`c$7f?`~bnnY#A-e)!Pcrah+#7q)+E_dK0KZs_@4$FIG{uDQQ=UHNTtvYX?b_wIPAt=PYQdu|~=-`0of97|SKYWtrh>uW&%{^~2|I45hqyFV+#xM&$S)4m4BJ?PfCW%nL@keS(A152P|W8<O0X%oOjvu#xeM^#BuM#(_Tf&&BobJwiXSse*O0WPYTnaCux<Za8Z6h%==F}uHfj{jTTDX7tT9S>CB_RjuwyWig1pT5uD-*@*^UglJ8+<tOv{<FJ(ci;5~Gr7Iag`eHts-3CLyHDX`$*!qXSLu1~8N%%Rc5W$mXDZ#>fA#0Q%WpM()jy1}tkn4%ZvY620JC5K6c!eXBqFIa8s#{aW0@Za2yg!#k+anuI|k|?WE-!U_wZDE@Lhwns4#tyb^MlqY;VqaNXe>hf3<tW##qF&3e5p3cC6c~0~$Adiy9|feiIEAScvE-(DmJ|9CS36rX?B;9YV08s6p)Z+XvR{n`U7r%b^jtt*W8>7M4yT2?YQfJNFF$Oe^~?27u&dICmf(;7V5rK#~9{HU?xPpUz8RdxlWYpV47cmVW?mt+my^{9wf@{#0Xyfjp8piBvt%qR_c(!^25aB#{|&3I(%i;*^|Tv78T}hAvS9RyFT78)74x>>=!LIfUGkQIi_el$tr>27r>6^rFp0gcu}R`%~edg>;HRJtB!c$J_Z{Q=KIiP69}pyl|720?OwUekCl$;3g=wt8Obn=R0ECrmD?r`_Kj>1-sxdFbHtPHpZtN!c+l<u^1byYS^_(-nRySFBT7t*&|v?fBQz=daQfs+8UIrBR@coE#ky>4{2(7HudGW2E2mP`&p>6e@<*G7*DO|>I(zdp?$=t5_IRPCM=<?EE|+dv2`BtGexEI`wA#L?DI_l^LNkN<f77As5*gYLCqCDudIuEp+`Yu5fKY9fjgRE3e;{e25v!_tE&l?KE#aP<ZaU>2X*}B0cT7Qg)Mkh0kRqL-M&Suu5~Lj>|Se1v#@1$Fl}OHvTO(8YYO0l$%$M^V`Pzmc2v24W;&k=mJSz5_AQ8<!tjRCOd3t*8IN%O%v)d3$mZb>Z>Ov^7!fe?qE-SBhuAoy)ilBFlt}r2E4G1OGEJ)$P`B)FCLB?E22C+5q^#j~cB2S0;$a%gWFzyx&<6DAM+)6R=Rp&D9_LPH+mPd3cT?C#{T9xI1O2Eklre&k8|LaA=I$$&M=}iwINM1g0RKRW-Z^KFPI%RF+P}gGPEJ11+C<sIZYrnL*Ucge!jaITe$YId61Nj9T|Xxv0cSHn$CNRP7#x-ZRj{iGDi}(q$&7082!LftO>&jCGR2JsTY?iMv^Cz^Yb>o^hrY=iO@}9uHu#Ti9cNgwIeG#g1z^bN@z87;ngpYaafT|BQrxtZgKH>8m@OAQlJxqx;oKOVZ?49gvN)ogU@U~$q0qQr3m7{F`M$K5M<o1mu6aAfk+>Lc{QL4PWgO&wK<I>R#FB>gw}tl^@b1b|_O_YKg(_$z*(3_3)wCv%7N}8$4FJad(RuNXjt_6kG@GKhl=-T61H|-Y#%4fxvYK)Ic;3GQycxDI8Rc{0QU54gJ*g5-x*D-D52VJD;(?TF?EF`&6$qFx4l4}OZ@c^-9QiPZ4NhY$0)FduzjUYOYsU;3*b69QJyalr8{zyKm@P|cg>1+nL(btpFo3IEG;v;rp@^Z#Zfq+T7Sl|;PqV7U_tZ$Z1xZ3Ied?^d5>~!Ly>SWk=i~(Z8*}F;&|eC4ER;)ie~cz|aTHC=Hz<wh@H0+SctTbK9VzhUTHOSG2CIhknJN<4^%;tXj`qrM!*1<IGC-wE-tkDZDAXqjXJUKx*4tEi@rcusr%!JRhkhhcRK{=EbX&dKYzPLt=O=pNt~dE^rtOWx+RgCJjb%g0;oTf*zuJy_0^2}YbMDv-xu)ZD=@dj+^_fFxDp}$Ium_UXH{4J{6uoB{6UhlVL??Vh%p}GoIX^z%01_$JI&&bMQ^2o2-(A!(n|JLL4+Rf<lD02e8CfnmOdKb`!;M|Lm_&z6S?%xe?>W$+1Ul4MOnZ+Tn<oFmbnis3-oBCsLe(Si{*oW(S8#I2w`D%yCI_twHiY*7W6$cL&M|0q;7aBq>b{;Sly}W_%~G!X*qWGOIqAswHBW)>^F18HBTg-c5F+|;&ubtN;H9tJZu&XJsgz}p5o>~oY^2)1fx<QM+VIWt>om-5Gg}IDZNPM-PT7Yg_QVt_fS~4E;*>ao#(HXxjk&k4Y7uQk=B7@`qtfMXPx;4Jm61YWUecw2j+f>!i3C0&ls5VjjrYQCMZo*pvd^3>HM+BM7|-FoO2BQ#wTg`On;Pr$e*uxZRvPEvBtxuCWw);PNhF<tg2mdxh~7=IK<n_*B<=xtTj~0}ttwAVK7X#1o%L#J-3<J*98Khg;OLg;QkO+G`EXju#C>ECf^$|W<&=ZOvTVsk#IOSJKABtkp@c+nZ<r6PD*+2x<jUU3LY!4W6=jQFnOz*UPk^KfVc%NlcRr(YCal@<)%m64b(6Z!(V8*vgc=4?U#JVvHsoP%Igu_eN{d^bDgW6}-RpaW9C{2Fu78}*7be+57n(icjsT&(9+t}=J3-=5Hw`g7U1&Y2AJw7!;l#UyEhxYbjo+aX20%xqMq8<0E`w;EvQbU@exO0q+-z|g&R`laCpG%Fm5bLP;}lBwKwmw`gw2JVAJKbSttRIJrA<3xlz(;l;=YRBU`P{Dbf@HDb8g@3$)V7|g_-o|U;N#?e?8Fj=#V!tZZH&)ekfN=$V{#n=&Y_xNODCK2!eVBMIK8jO7~tEgA?$fzM)1rXOxWK-^!d-y@fnKWCM+4mgeWmbY;`@nj8-{AkB6ZG5iPOo+DsP>ptP4rGxF8y=0EdOH(7GQk~?k7{F+Z<0{R-JIaHUTH>5FB+OpGMMGZTA+r_2U`TFhWq!C^u6Bqxp%;DDT-0^$ym~hTEM)rQA=6uNCaByyfnCPqKjMiamB5z^p``1q8Z%EN7-|cP#b0TpB<}=C=V+A%#*LYgu^HX%hEK{T?w6<#h8SDg>i`Y(v^Iet&@pB{&GdT|9kgY!K^{0aP9g-)`R7%`lxiMqYH%J?k_R{EhLiwCB6AE5JyCi<Z`J71b?{?M_t8;hvgPd9S<1a9E4y4}rgkDdKa6gA$mPr6;38}IIOxM=b)4L#l25F@6W}x8ZTmFrQP@fXcN@YuY%av?+PkKBq_G!Fnn&Q|X)%>|EgEfxmS$`JpYrC+UB@G~Fo$h$=Il~%Tc`~%?b&uQ551AcUe;|8@cTd|8$u~4@3IVyaPc{0crNyaU%RpqB+F~~m%MZQ`)8B8AU}oRy-rUtTC@;1?Xh|`ef`irk?=bA&iJ(6zIpEx+Vjf(9M>0_jAI<B0XYV8N`zMoym*h<>p))LNR}`}yq$?8Lf#j=kf7_3YC|4(>{;f3;|;|D=WCY%3v!vJo|M#}GfofhT8?jD=BgIPKC6grgY;Pil$^g)GnOHaLc`cjSqNphS2V#4k7^b_GQM6kUo|lou;0HH^n_MWC&{_LKWl*XQgoXc<iy!&m~Hc9t+9yWrwt%O*z5!TZwm-Yp{R}~>PST6zo?FSG-CNY)yjD%nnpK<vBVK^UCTKVXQIq1!uOw}TzN<|`G&mH{I7ufkJ>$hHV8Y;FUkBesM<e=%QHYa2Rei@U$VEZMl}LP9*PuvADP#}$>7c1bq^*#@LSRw>fm5RR?nb)zou}q=xh}-9y^I#T92mSo9f-&ps@usD(Ts%y^(yf{a^k(UP2lJ#ReRiL2Vet(1X>kTy-!g7n%@r`b#iz+yhO!tduEP-hg1@0;CMf!&pY{eBR}UU<A=5oJ28iAiUhGPN}2)lUeY$Rr5BBRaykxS=AFOyGsL$O%%btcapmUR+xwH7@7rUL(T9inz^seE9+<VQy1PEoL#hLApv7;vQu)=7(DO=ljXbO>Y;s6BsSALkYYu-ZY}o_j&be__Rvl>3a^rl(V~Y#``A!Mlx=SWW?><-xfBkfne>HhKZ3kVjl32$eEJMcddn$R!f~8pbgC*h3|jN&rXVVGnd=E%p;$BWH~msQNmTp*s%QWpnSlN<Or>gr9-(SToL9Lwv%a0hKK!IuP_;_*k-QLfhs8kAUq$m?joE;*5<oa7+Nk+?Zv#woP=T}|gL^>H{kDq7x+cd9LVLx9_+UZ(W^;l&S+_4{ClvkmcQl(b2RyY#`Jn@q2;Do)y9JsD2GYfpKwR*wdke7vi;|&=p{G01Cb_WbbfomfrYeKb3!b8nb(5(rDKIoIzWXFg#qer%-iH^O&+HC}MRgcp-CnGvg<E$@4$(HagW^m$=a!=yt-c$hw$&pA7mzBjF+WS2Sw(HO8-mjWDGpv*d9Hjg+a1fw6RJ3qGAWF*a_zqqj<M8BDXhh97(IK#6JyeBpMsRkEXbP5;x*|0{;`$&*iNJWJ`MA;x`}9IBQ6|5B<-6H^?GO-Kt1Tr^<H_Nm2Lx*iNjP1fcuIcV#u8sjM_5TOB?7OYHorWtW~}*<7lRccJLnDa#e-;+JrLtQ9hYFef;R75SC-kZbfV&A%z#U#fl?BBYdWYQ)J~+AH@#N8N~_{TMG(oAZ0K?z|RTV^J0Y3LX4c=x{=tcb-3xZ^umCyzP4noBwVzkm0E+^IlfxZl<M-AEQ$c(VNic;Xt*AplG5jJBX7Gdrsy*d8rJ|a6(;B2r>WWinf_3hui<J3&|^GAWY%!EEwai`{s9vM|ExyV^a3l3{~12m_zqpK$k<L*YR_-_idj-lN|>|l6I1qgm>6hyPAuvdSv|6&1V`M~ms1Wt7mCN(b`&M(mbvnITPy#^HP9Mi%mtHP<$L5$-Oe~-;5;doyJc+WOqk^<xGMy9t$LMeO(CvD&Gqsf#Tkwo#K;+DB)6&MiE%TsdQPT`*Ss+*d?{o=YspgfbClj#TPxaPK){)rpS3Pa+JTV|#r_24QM?c--FqC@zm+?XC}4GoB6PV_xqF^XRK^FU`O4#RC=nSuy?10i1>AR8j<Ly7@yjs{E4Y^|)EcnxePtBggDk=p=o6oYEm5eCzh6Z~m8O<e?{N3wD)<{D_Dd&#4v9#1N_Tp|)bZeM)@~YDV_YRbrJDCOZ{9?Ov8m)o0G&|DxI8_ve@$+oOJqooBLr*dV|MpwccW=BL^XL5w(THbT_GF5y*VeQR@UnmJ9+cV&&$51SX9yPrm@Blz`s3HCCxDO9!(%H2uslHxVGhh1<0G~I-1KK#~L3fv*9_O*Nh2*HeP^;vG8{+j~18^gWSNP#jd{<2hWus!i~cmD-Lc!DXd$|RnkeE&qsFt{fbE=#~xQv5CldA(F4sAUz)R~zVb{%vkg={(g}0qoD9|0UftW%zg3z;y5m8hH$scbfkU72!N49Drk;v!jS>f$#X;LcdM6_Oe%@>(qx%PuuFaFX)c(nD(jnF<Efv7ap!_+!ISW~)ov(dTsxso~!i*oIN0Y-b;=R|kgKTu_N9(>4Yzy1dIPO_h%yEFE@Zs^-buDyL6cE!r=w4~JJHm!<m1fB4O#;6a4xxy+?g$ch%rb`Y>q~yO{2+=3ffFUzXCo~Pz-~_T^hoqD=(Vd!XcMNIQJnqq0{9>&TxNK_+fqhnK*d@xRYTA2Tm~VbBI?G<nq3>d5(CxY8Bm#T>>qCzs>w&hak@p#h<gTaI|LF=Xmx<6&}y2(4!_;KChMaTB8+3PI0g^JTi6_bVauNdCI5FL#Hh|Dc1;n3Y3nLYyx8vhlkuq=be4$?iOc|T_#sqP6->$_*wWr7=aaN2p(sc+8?pBn-=~8w9Xr51M$8yJgNXm{$TbF;wiQa&RA9l{X!YpD6P4+1vQea-lJuT{Ult%m-x+7n$5(>$5zHz>8?6jBH-Q-phHBNWwAp>qL|g0on&82A+IFxJLtjrsP_PZgz4CrebfRc2etWlR)_3|74jI0h+-x&n6S_TG_y}e)q{WxXa9=>51JLnva5`w-{Q4|wlf`MTW>oX{fm8zD%OG<H>0mGDrmFtDL;Ul}Kh&I2Z#Awk7P07{Q72$t%o2L=G~S%wTePd(!*ODg>^AP$=}k6`iLnFMA2?V7Rp6ZcDDM{1WdYDs8(~OKWa4Z$nPS?U(iQvM-`ILj>2=?|=6=2VfRriyDV41)1mUse>QA$mqmz^urc%)G1?;>OCREy*@&RizL+*j4NI`b}$x}@q`ns^t2=__FmvUJbX=H_qk6#4JsAa#_2A1E$Loh3C8mCRzw2FJZqZ)7VV{lDyLzj*5ao`k`zf><VC+2oPhnfj5#jH76<}0K0i=jJ&wVI?|Gi4Xpq=9-Z>GMs-dXcQF?%JX@H%>c#8B(=z(V3QuCa`x4K1vKD+9hT%Z7wVi(dxeQK!L<~7rI}ZVcMAu8tCd4fa}C2xVcdq0$}3i7@M=xqHPKc5NjTNd}`oviD|&w!dL*=hoMxM5&a$t`D#kuD7L!T@{^#{PeBZmLri;k8=L3|Q5eGWwUC6Kn2EA8r|C>FjXf9|;;8jk;VWJ3D+CDos+;37bp^+5O)JDDny?z>z4|Ugn&1(t>~F8T=TjiKcR(J`Of7@tVfT_ilH5avD!qy^NvUL<*SAt=L(=QCE6PjA`Izt{?wK+4M&dLbd|C|shJAm!JUDmeE$*e7fa|^rWjegUgmXeI5<w`({1D3Nb2iTXOEDak<hk{|;HdCbXLfrij%*uT7K-lr)7W?am7}X~9`a?Y*+BJm180p&#F6^M-aPgdQe66Jw3e?=09K=1OM7%Iz+*t`Rkbl-`E_!Vr@5hzhy!Z?WF!?BV8RP#U}%)QL41_J9~WOV`}<%L{0PpMQNZ{Ue9dlZd&!oy7Q-75)F}G?>)MyloLLV3gu{_0<>urB%B^t>BOK5W*`vt>Utc-wCbi5_(7Gj^g!5IG7Vtt2(md;UHmQSo&3ITsN8ca_mwS?Ft;wFDYZlWf{pAmZQAM<^4H7i#_8s!gly%uEY)&p_hR9Wr@UzDZCFk~fdog$7NZ6(*%(#wp=>L&P)Jbp2Yz8UO%np&LYQCZ97t^*&SXAy`47$-cLQ-V0BZvSlx$*ne0Edf_Rv|4sXssUe#`?w8Q$XxYGpb(e;wkvLbFZ#d8Wf%-#W;V;Br7fAQ&;}hc4T?T^uzA%$V|zXHj>2@bctlkLxVIieblj5(ytzIkYO`2rA@K+A8?*nIz~pV3RYo!tI3sOieZpe9DP25dp2y?QOq=J3x=o;6U+w2^ib>#aEXTWvXz|^_VF&Dp#>qP!xh@O#c|-P%_t%tUQrvfTNCkn!chx7&`|#-a6_(pcQ;KhZyeDQLBS?=_D(|v9r=>U?5U{>FAB$6EMd$_o9c?TmH=Y2P?aWv&Ii!7z0PnavqX#ni}aQ(uV%&RfPBLq$SEFm%W@}F-fhSmRdL}~UNP@VY5%Bj$Yf1?ZDd=j&vDr#^X;>rsJ(WNp<6I!i_#j7rxU8swe3*=ruaYBTLWGgt{fD8E-kco+6JhOF5W-B97oa~M+fHVnmC&>h)=MRW^@pRu-jhnVYo5rBjxaw_GbBI$~K1EoRZE<lX?znGco_p6D;_AQc%LFFunzSY~xTQP97|(Np`OWZhnZf)iQcF5g<Ui0HPhmD=mulLo67SqUGs%3J;l}+y0B`OKt^A1`RQnHo5=P6Jw~U(SvuihcBoJUrUHvk1gBd-1g)#q>Q?k<b&mPZF50QCrVootc3V8AHTlKGbL3k0@nptTZCK?EEFoi$XdpJY2jp|7IQ1@)f0uc?sKWv9Vf1{WDO(zkJhE!<+BwsD@Ez^+x{u2qcfs{$vE9)Y3SFcUL-n5L_m)W$;0&X6%F3XbF+0<H&Yj>*yySUD4}NBR~dzG%@Nsx_53;n1{y{@FWL7pioZE`1nid%)7FA<{GadZL|?+(FN*n#YvbtjmTzT0#-miB7d!3R5Hxj@p^I{6+l?|g14Mx~yh>vgt|9>uVAva=#twwn7@j_zmR8N4gOJ}Z)=-szfxM);JiFC5Np2a+ku)<!n;=+{%K%Nve0j`ly$T64SCq5J82wm=h({@Gsg+3X(soDuEn-WsYRb@HcEQwEz`inQi8G(Nl*V|atmVxv^?q~^(~gsB-!K>m-Qe6$9wHR4FRiN#eJy?VqgoGy^VTG?K|<W^XmM5^K4+*<*k^S9xV(dwT2|M~rf2wxr4&k?BN*;m_7$F$BnIZCG(f~@`~)Z&yxs1Z<pIlb*8%)StHst=s7+0)p)>}%+V-e9#KVRYgf#%kgrB7e6CqR?sOyN5;Yds@qEO1)RG92sX0xlJ_oMN0VVe~H#I(G6IcWg^rtq_++3+$8*(dqc>9m$u@*Zj3U#j9nc`!jcCAXvwo5BWgAtKo1ou_9jOgFUeC2)CuYr!U~o&=lT&q(E$w=-I6ti0mKtpjY8*4XTc)xjXN$Svh{F%WiO!?XLVijBG!OImo2+dB%z58_3n<mUsWmH}%WkVejGrThW=0-OVxI67IuIn;K)1||CzT=0Em!pgEd7sF;_IS0r!Eg5vIR08g&<Th7^!Aj^r6l%>yE5@<YX5JSyve;smCb3L)Fmuky0x5&4MOb8L3tJjrmZ^ZET6nOEKK=I6hYKu_yzCo`K$_HVFU80J8Y2+nWgo_dHRSMJaOUy{5~8`175Xu7s@We(i{n1~K*GOvx*sY6BGUMs@*vQM%JQJ<s~FilQD*8;`b=Xn@~x?&r|Lp|h};op;1IU9r5I6cCJ$C7|BINHQZHJ5R@e=3%!EvK&h{6JID^DJ)rUiuV1JEK)0LhOB3!K;lM{1he-HEHN7uz$a(Rou>??7~3K<K|JX+SG0K^O1Z49G<Fsyj+&a(4KBz*p{O4D_D!@hm)#?^Cf{3jhP+cqr>%@Bcr^b}CIUwa!9oWn8C6tECPRQUX{4nm>gLRGRX$mX@}(E|bgULwZ!w(T2gB-cXqJU5d+p1=d0t&R&HAdqB@kYnDN7gZtjw66WXX28%+)IloFb5p;U;%6fwn}!LJi3<>zdJYXAkH0y~+;cee_9}HiZM*d5CKb0zI12%_wbGeS&q3k0rIrt><6ldarIHd?3Zo*zlYPQSl;G7J>HY={nP@~6%<%*j3?w@v^c}psoPLF}Ie)O=^l-il`#Wm|+Ua|U%+{{`iG-=!kK=g;J_P<vw-Qx<(jEDP6j!XBHJt3}b#pF%V!H+WJ8-GYxOCR^K^XfBUU6frm)xYO>h_7mok}PlvlKWco5abjT2IjsB0;60a}!f(gs=mTtT<hlhz{Iyc&g`E<11Wcj2Mu_M1=T&I%tdS@t8sat-RGDCOneCK!KS1mEMOLpzLGKqDklT0c8(#P4Keg8G4IwNkmDiYUz{p-LC~`2?#4VwdOJL9}(YLTuwKh;3jep>6yY#o$^WU=P{#$Vn25@nNP8kJW{Nb7K4f=|K|1wk|p#UW0P<sUjZgj{iUAVzq5z~1DtKn-dec~_CaW>9^jo%H@6086mlsU$dX#w?i<w|fh%GB!cWuwMfV|@^K<`27<F*ElK>CFD_s{R(U-BCQAa!I8N_=q{#O>%qlE3+b)zTPHl60tg3ZjCp~lgmGp}+Cy;{$j|E9_xW_*Y5kAjUpy9%jbqq6IA1Zb@#4uhxmQ<CqRO4p#o19jXH<25$H^%#h_3BE%qTEY}=yRF`J^@itY_XKb-lmp!8uS#UCea6pw$895P)*E$}5{5RWdKb&-4$uA66bSqggQpoq_|Of<uCeNQVGHU4h;Tw(mV!9aSz+#&;#(wsOr`^(utIf;fS-!>JC^yZ3q4U9T({=p_!P%23mt;hmJGX#|9Z)K?*N1Cd(7N!jvABt65BJd?dq?#33g*`*|QAQKMk906Rqf0vj+4R!YWVvGtBS|Sgl{of7(A&A0`^7-FtraXge+Mwmc%~;-Do?pyfX!!N4Y^{x|+!>-2Lcf5u0o*&exKGzHdHq!ztnoP!pU|7Xt&^+Gw>&!53x0&kpE9$Vx#rxIcqCAO`)B<3GzB9oc@bR0SDpC2tg4pZJ10Ptq%SZUK^+PTEeJ85VZnG9hAxe}LN__H5OOZA*ONw+3&b*gaEO0b*=ow(-oysK+Lf;bVv`T`gevKw-%o(<7zC)Yx}4wKi`)_BR)-n8jjJ4_asv}pNJ${1@=f5JC*Rv~6?52C>6i*AdYQoPm<WC0*+z#j7Le698IQqx(WoAoq;8)?$f<$t4lc~miPFlA0J+v=TaK>eSSYtMJ(!o5j#IqEl5e4_ug?&b6*LZv23>QtHY@x>mk)$Yswsg(B*%ny}}sG?!{W78jjoS<>-+GJ>7tPQButPO>O^ejmE&m=)+=n@jfO<NuaRSKFbNy?A*uN6FCT@bAkk?OYFA);K%l|>ng8S`C<G!6&RKLp}Bh_W)p@M4Ai)6YrMpN7A2`S8(nAl_}i6=H3mmb|0qVGu~QeQw1aX}pG+d$793;6cjkUjmm&(QRxx=@PxH7=HxXA@V}F3b#<|ucITt5B=Y^qO>ZqP*Su&Vb{s}79mtAW-+XmAl>1f89k#&F8eZIn?J@-{6iiWvMDr?(djoox&|yi#3$s7srbVpEX_>HIiNtQxivW<fqoyb8w0@Q!;43IOX6V7BuN`)n%7tG%|_P^p4y@Y-Z@gcYQUUflqYIFxj0kQ8--Zufm#_9(@J_VL!jUlMOe70hUz&_d@vRB`V+xG@)r=1H`F|qRmtypli>1`%Qu`@l)TPGh_3BEjh>@M0|EM1)foQEH>;+1UGyqXqV=O~O|xYfe95?!Nq{QeXI+B#K7U%H2rrnCloZ~6YLtRT!v{^*hdS|frUN>j@s+`tUrg2km@O6T5<hivl`odwVCY<-Gt8o3PY=^buSk^8@1M-^>Qo6+m=^IW*?##_#dW9$i!cSvFi=24X#xQN",548387),Enum.CompressionAlgorithm.Zstd)) local at=1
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
for _,t in ipairs(c:GetDescendants())do if t:IsA("TextLabel")and t.Visible and t.Text~=""and not t.TextFits then error("text does not fit: "..t.Text.." "..tostring(t.AbsoluteSize).." "..tostring(t.TextBounds).." "..t.TextSize)end end end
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
