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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpuVjh05op_S~7h*OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxdU|O{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR{tckj`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aSza7^VC?z)7p*cd|lXH9teP73@9<eak}<-J@jBh4m9l0g99&qDEaWfi|KVJQSictk`6nZP`CBEVvFrbv1>D}HBTij9U2lF2l6tmgZ_l70RkRMKSc0?0ta5;Py(VfS@42~$p;=vGn8;B-7rlEUO4dLf)_QErW{I>4y7DQJCtlFUGO3V%44Z#uGXk~#yY;{Vu;(akPAonTg*A2w^<jT3&E%Clz;&q9v2h68@aJlVXqH46AEblgZ`gi9`h%_4<jo{xqzyO4FN@N2u7rafE>8ND-<cWh2E;N!BrVsTtzjlxa#yV#Nonmyu8U%pDrt*zM4F%7S2@-07#ggSL%IPdT(H}60$B`uglU1agxOFW7v8bvM_Azb*IJHT8pl5Ia3*G=$wHSz4ZS7mz3V{v(-{s^H-Ju4GX82<_&uB?L;oy$v5(4H$>ycDWpmAC@j$=k>mCx8fT(>;h4dR9LZNx$Wm<xE<+V2q(hNc&bnS0N^zoWtd#DIFNR&4DYpNrHiJSQ3~T);Mj*_!98^QKX0J<gh6CehFwM2|?JKyoOi<|ayzDilIq$lwwinO93HtifhW(RukkUI`*JWP!XruUn6UakEP|0^VC`+ns%jWdp4e(CKOSFy`;=KdE4tCu5)YG0MGvOdEZrudeX|-Y*kQvWPA6q)Jl`LfOY|~6@z3R31^;NAEs&vLO)8BPkdsZx=N~nS-wn$v9(9=qkfx1YoMu=96G4fDHl+`FhoE;SEz7v<76_2BIItF-*nB1IHh!7bYmx(xG#|$6*zV0{fxh<5*&4cOlKafuHk@$2Wjtnlsh4fHrUG%t_joJ8l%!>R}q{WF}RbhCiiG+yS^r>haCIjTW0nj6M5>#~&J2F5it4tGn2K<xGcRJsTA2WoV@~Mr+gLitUV(XA=AtjDo6fYSCN{pLLhRi-Tu=lWkj9o+q@AMTX8LKU|B1ArN;79u~Z!;GRhKnQrae(|zTlaB*G7)q1zKyJ3tNvj@Tn2%sMu2n<#hP;&QAQ#}Re39BBp)r~0GV4ymx02s1o-jI9HDR_5nanVVd!H-)Wxi4<)YZVkb`F)vzs~zJ~iT#|J4an*t-#Cf^_hzz0>B^b7r28QM@!#C{RH$If$W*!X7%HgVh*jQ%6>A?ZvtJK*o=RGm#+zz^CG2rg0GfFg}(V!awqAja*GTV=+~uFAk1;?WSTf8IBA#dM6)A7IGkx?Bf}^EDRLqV1Lj1Fd4EN#Sn+;p$hrALwO4Hv6#dx6yXFJG?-3OpqQ0%Ed}P3=T+G(oD09!%JvzY=TlX%MP{J^A4taAs_UTGJx(;w)M+Bk9D#J)W`dy<LD?u~+9>njU?@K)l*dQ^Jm}(eP@hST;`Di5Yg+S44y@P;V|M60A-k;ufeAi~Cs`>h6f<NIN@`uOMH^pMi!>6=&QlZRe4}#9xIO1P9lfDJqL>B62DVUWh_bb8j4(@MbVA}H6VAbOYRrx$E$)>xsyg9w;DaOub3!>UEAivwk2nXJND&0|5XjI#4^{}_1rO#67=Yk{33P%sWTx!~30p?<`v$m%XY8_0!1skd&R1T^M;sFnGbm}WfeQ>Y>ct7t82iW^fj-UDB-OzO7fe$I7o`|VGN>?}Q2OA6(&WLY^9%qf6openLgd~*3US6S?4*7o%(};o7<C-bZ^lf_y2c4Esf}kq$AIq(F{2cb6=S5ZV8Nn;Ea-C`NudD4Pbf?rP@S3p2vISLTnA<)BA0k>l|_VaAD(BbD2gHg4C$cHGe1%&@LU9dkm<vrDM%=$^?fY(2l573$clwGf+qO<u%P&V3g2-YMV|UhdrJJs04bk1sSIk)jRPR$WZO)5)vy@bYGLeNOV<~%SJEt-&$rJ!CEr(a&iUZ?ed63!EfpsLN6(xd?v;EV?%^{8ClN5D^MzmtRwn#|8g-k{LqMa(UP4kN8c_EbyJtcSJNO<`<0#%kvyxg%){vtSu9k7D*g9(k#5G7H(d1+mAG5B*`RqX>y^|!;%hBkiNc7*xK~w-D6Jx^&8Nk{wDgmS=!>AabUaUMCr^IT@diYf5+D@Gq0&Exph!|8gOR~|%agE92+zW9Djz;cB&f_{97lF74C<L^1j5xdM4Al80-B`^=ndu4c(Qz@M@z9zVfYD^8_xcuQBflxGxn7g3b9SY+ju_KluaE;l{ZCG`ruV+Roj3|T+Mi@hO}M@IqpwR-j9u$};uiA!3C1jTVY`c=&jV&`$IjPvzGAihrS>n2EfYS9l;+AsbZ9V_YA=_KF&L&B4Yt7<jADu}ck@22i<-Li&Tw#H7mH!xgnPl62Rg7=1I?AO_5jP2a*;wQgR9mN9-x~H^+Cyn4Nfq-Z^kyh?5!H(YW2P>t@Y-+>xJ#L?^Ua=_hNlzjhRq4lzy1tMFlUu`#w;#^ix}Nr8?KD(Qte?&Qsr~i7M*uoY9AC3h3ZC$pMENW+>q>{R}%yIMk5Cgy2PvUZ~V?4ChfT5zUMM00AHXBViaQ9vDj{a}ja&9h6255(!SCL8#<dNFrkpGXnwu0ssI600;o92Gnz+iV%?KMqx#B{4{S_Im~(bHAXbBT=-rzn*2o4W8qu<w$rvrpL+Dmw8Vi?7TzSvYnko3tDQx?8r*<*^gVBF`)2SU;2>3zSOrY}%ZC_bfMdt#_PDO9S!a<Y{f}>5B0B(I?3LsY8eUsw?|~NuZj9Ts8&Ud@-j+e<@V*Uh)}4?tl?b*t=5;Cuba_-?ugz)p9~`9jh{wquLx!ia+bT9diIX^mCR&77nP%O@R|EiS0?MU$bM+LA5AEbAnp$Hc0ioSbizy_o%Dx)rXr?KyW_=wRU0vRdHRj-fEF7Sy?;wEJ@G!c;G0h0PKR6Bn@QPJw(!AwQrT(;fDJbR)xvy+#Vr{)B<~s?JmlFrrvS7k$U$)i3b3oIB`~)nN(FlBZo|##ltuFXH3|9kO36veUA;ZIpV7V;(vIbP(D_D9hQYsseB|>a;LazW;W*C2&p|8cbmZ?^+_p=x;X~R@{w8>l(=CosqZ^9Luj5A?*_r#fTSnZn8b%kK96XppCA>wop55%+C;DOw<#~HR0yI_tm&|DmMeCi27esIp~#IF_Muua$G#^@_y8=>z~BdMwvL{GkDh}?FgS;xpKg$9TUoDJvl);z?<*_K04)MkD*<Mq-F6C0`M)bX9{8e3<zyvdErOhx(J&xj_MzhMRRJ7H03P)%ro*b+3bMGFERn*kkURHt=n>=m0mqAMLuzBO?!t54F?LiKS2_Wpr*hZi1v)F@FcaBE+lS6$ccome1p8e`a2dDa%3^i+CW2YG+wH4=C0)8(Eb3KmVrWh5u7@iLBA+M%a@vJ2FFg^+^2(KGBM$Y%g|S3HhBg^OEI766SSheQ=+F&+MotN<z9Mwwpov<WmZo5JW`gHuVDmN1#R^`6nZVSxM%8Y-l@lwngi2}_P`Ymswl%pn1>_W#hKGZd5WS0|W;h#*zl_~d;q*(!!js_2kx$xWyXasV4>q|bld42zkpMLUL>kQ8QLbM_Lod+pRZ0vQ))aZ)59PPEaSxrT-%YUwR1=$a&2j2x9?7Vf(^K8g7&dN7picuWy5M8j_o5qap4V7%WGQt;(yNNt3}X&2KqgysPzHR)zy=CDNARy7gr(zcyy&M^HNQlJBo%;o-b(>j4Z%7XJDp_KX~%npj>p0)Xa%#5_!9GLmNCVRICD=m4Dr|Cy%*a^|tq7YM8QD9;w;VbUH$gVezY~mi};CnsT<P=wCPD*U|*-s2K9XFvbcyonZ=epi(&x0f5QheE@JGg`X1K20S{owUtn|__4dvr{B&QB4;;(JBPoisasiz0;{&kWOD>d)9rzzErdSG;?DShQq0L8I2P68pp%@YsF6)JikZRq%(C1C_C^fvtfv6+&*9EiyJ1#rtBUVXZ`>Jiq4<E10;Mi2O;QNpHd<m}ZFs?zgoi^HhPz(c#8kpjbI6tDjFbhD`*>0(b#VO>#W$*>T)v@b$5xyhYghVz1EXeFZksF=!qS_8lfZQ9?(FgaL@a*(I-&4*;AKz}j`D>OAWb_a*7JSN9BAe_(htpno&nY4qsFes4tCL;n0%2ovlI3oWH(IPt?7HQwzGd>AY)7+FDk<VL?g5^a`}(6ySy*#*b<mkoax!&!7VmT7VM#!I<=Y}QQYEI|FSBYithhMjZ)Jpvm?G>L;TPsd&x1FWsYj2i|p!jAFY0wISBL+kU+9RVbyr-x^xsAu#dP(B^%aG?qgyF%>AAN3;5{pbU`-7pYN>@u3&3_x{GMv5M+r-Xja;^@V%<T=DCqdKA(I>u(y#=lnYS6d*Zt=1Gt63*9degYL(McQ^<=K`_voCoD|Xcy&`FMz{=WU>s1A!lGF08bxfGK2N*JkhzUZ)D^5Mg?+6)UY&`IR*P66&DaWBTdW6C%aFtMKmRC1hnrJ+od)X0II38331a1OJGR;g~-VrLAdrYEOXJ)M0cfWhuYUvfDLd~(EAw6Zdn69BkOInwc4?nuZnjkFJghBchEEJN>9oQqE7<(Z&vv`ZfXlr3c|KQZCp_o5p1G6$#`r0-$omLG4ng<WD@lSqk=jn)5$Q(8)YL==C|g9h@J`YS%}kGUqn^Kk6yOlBmy_-b%(wsqlb32VJ(HPEt9OF$`ym;t>t7-6#4(xR!m+*LwGAsQrgJs^8LbZ&E|@S#0LKj6u;G7YS$fsqpMbiW9JAF$0odlbw5dyV^Xnex^D{3q_Lu}ca3AGbA@beg44Amw)tVxRZ12@qr0%Q$v8-^AGpmP0eE~8SwIdxH4mn|(cPBv$?*<T<UuYaQ`C(<oIAj|f^8eptxP}ey|J_*qTT&!{rmTXkk94sIuo_yc<MHG(jyt`BA2s2CZwW_8bhHgvX_!wfFyb59v=0-Ng6wv)Z@!e$pKK$r8|2*sR9HW+Bde#hq;imuIqwI4DdOBDofXm+h7$-){hV)JYqxrKGV4r%$%Vpo)b|lmMGJM(OeXuX0fHQU(pzq%{>jx=;IN=z^r?bHvxfl+v`HS5<CE*0T3A29)_(YN+~cbP*vzEmL*06rCj&D7!Es<Z<?H<XRZwYf3T+mm8HZ@^Pm%l!8HQ;eS{O-gwir2R(Zo`2z&P3Y;HZ^wrwL1;IS$6TacxiAQw<<0d{IeCGeX_ei~2ORixTDKpZCDF;qUrieceo4`0B!!v?3DTS)L2AwoOcA~^HR5jv?V{Zc&c=!dGug=uk@27i@xVF2hu!Ekg6w?G*KMJMLRYSh5IMcI0Vm=rE3orIB&3xZAo^(9c`6y!RF*fhZgMnOe;{x9QBfIaB_g(zp!Vq|U~ImQQwaOwkyv|-QGeiiDCmtf0Y@wXr5P`~|=X7-|-Xi5DpJ|Y1xIo7G$79EmT3buENw7Ln2m6T}DHrP{)sron&ecc9dxgl^D1JWf8dNdTmO0E=w-$BoB9O3jUnsczb_qZm~{@UqdI@95uOVHnT17J8}_UIBNjsQyW+r+u{b2b_9RFB9)RpR}llS|a*ZF)8bpkcM$JFtdSp?sYvWN!svMDRpA{$;mgvex$bv<?qAS-Y~dk@EzAhh6c?g&NeAFF7;es&QnAv(lp*_SH;~Vcp~bqKr6Lg^GP<SB!q6w1O~MiA)Ox7js_gsUw0P6e?o<l5}S&DizO<dH{@WmaYkQko4B}V;zt6;Y}!w<26AyBZL*Dr=Gc(g>r-Wdbu63e6-|ukrr>EBtMsFXfXtU>AI!3=mC<&08AK!6|Kty{fXom8o+${(8JZToq=Xrc!;1K-v2fSWN_kYtJ8HtOI+S_p+f^lc^@o;%wh^?mbjCB!eL)0uK*!_q(FqpLzpih{H`3vGO$(f$kgK_SW5(~GPjg>7qp?ZaIui`^HqNoMH0K$J6OVYtgJb}eGJOJS-FCe^B}?sx58k}h^d!H-h42Ezb(hFRDztvrjJvTlZlaavj#{3h(SZrs>4BCIJ9nmCKL#s3`1)_tu-FvcCnU-=MP|0g2E}m9B%SUM3|bBk<v^AnvX|axE{wkb1j4-u%H)=byOX_->XAIAFb2*#5^a3Ktjd*jcm=Fv4xj-5-UtcNJpa(cM2q>tE<j4MZ}@lvQ>+AXg$o>=@f^j%~SlOfC&$I=s1j}0!dRRCa|^&K&dgd0UV07=sdFst{Ce%-bK^T2Bo>9k*9+E)ts8Qy>uq*<QykOb8GT{3x@nRMk<pis8Dacr=06VY{7ccIY0(1?IlM+YX|tw<|?r4eP;H_it|MCM#?39xXPQ_gI!>z2$vw}4J+TIgkCW<Vt~Y7(oz80@N$t@fEgCG^LYn`yRWb~ECjXAo4pHRPoTLGJe5@G%45#We~S%F8uyv*Gq`LPyWGE1{J{bs^aL2?wEUF7dz^BNY3-t_Eh73nVx<1>sYBc`2RYiz<m%Q`YM=9}n9J-ZVM|jWD;J{Duv4}=VAO?sYS2T}&-W7sUxdIm|JNvW_ZH+8kb|<JgV7RdLE8pL4sr(&oc?(Zy-7)Y?uk(G`$Hr2!*6$?BRZ6zfQ@354>sfiT#0V|BX5eQu6X$X3}McR+L=4|;9PIo^T}`L{hkJ@mkt<ebGf>Ye5`S*ozW^xtQ2glp{Q0-4h8W#R{2i+(@#AYpb_A$Lu0K4O4xJJHcU;1+Z8x{nk?21W`Zovk68xxcm(@m2991Vlv07Vhka8mJ^d~6?roWDPqCA3moP!RHv`7v#{x<c2TXck&GiOl{9(Ftc2jp83VVqUjc=Bl5hZ*ePd@xEeD_Kni{%`g3&5b@1aYIdU~{})pToOJa8#i03u1rg;4x}IHF#gV(8kx5J-4hEtsORBomo@w2Y;xbQy|pRM=GD=3at_al-r>Z6;`!H4L|(MBVtj!ws`WluV{Sq+>$78qS!%;d0}BC{#EH*Z?l8q?{VYK+Feh$n(9>BMe}0AQz!^(@jHpUA;IPt8NZ^?z6)bXMMmq@|2zuKj)FhhSda*jjj;q@gXNOg(=Cqx(&_BO8&=9$oJkhGI|L$e8J5b_!_c8yszR`GAV7NW7MNpQ7&I=`>DF<1<+hXML>Dpvk>5E>910PsdNfZm<eS7ypk#;)=rdxfCiEi}+wC7W;O#?=S;s?!-YI#RSn-9e0v5bVe75n{CNyh+8yi3ZwW5c{ommWF=IZeP-)s=T(sd5Z-W!2}lKFg_$cyx0O49uX%GDq#!p!q)j`)|${>LHU_?w*ez1oO2LjR}O=zt8)c>Sg2&p>sQkV=2{DS6);Bol*U*DaVn{!NY3M)Q)R-Fh>e-3gz&PI>aMl6BEp$yP1!6*M|lhAtn%uHMqxElq|dYwJiD?Lb*N%0*O(A-{_NVtM}1y=G~0MoaujO)*tr+zA%uqsGErZhrWBwX;E?XzlKodv-JCqS1Ko_a2zDr+?3yYK;STT<9Yg?LAd01Ul@52dM5Wa`--^964}2E@db2G^G41*AiJs0z&1Jn%Tjw;~{gq_{g8_@@gz;&8XnpKd<!B$CxT$zna2)W%`0NmjO>PZQ?mt4$;3`re1B#rQ(K8ce-C#6w~-SGZH7cr0q=?$>ROY>EUNVpBr4-Zz_U%)GwxgO$#v9AcB-Q`s{ICW#(NSn_KhCGtM23ThLhkDBS0v7>zSm3>%gUms;|YrN6b~N0|X4^6+-*rv<d0b&tX$Q|QRhIXNcY)GPXSV^zYX9LQ!+9xUqZDs2!p)}-sWvW%%zo{WJHy2k2#b2-amJJ46&*=8{y;oc~FbW<vO(P-Jr%^xBi=I!fD<c>yW$8Glw>^M_3T*X9Xbwv;%))&_62yOGw26oCzIUIU$?ez@88v&6N>*^^*M-Os^`YaJwfIc&hPdXQ5^eSYq@Kx_$yXK{jWf*HY<x&?4<#pABGTTlMJ|GfM5JX8ZP<|%Cyl^j`znXcdoO#6u&;wGMsLHaL+yYzfj2N~$ZPU2sPx?DomM#FLsD~xQ&SuV)1V!_3G#0nHWJec<O=5P1#IHMmmWZC7XD^nyA7OHTL}}&mf$pT6U!f76FYDkl4qN$hZHnwgF}?DSAVFqF8A%9bb65~dQ2H+nRDq949a+5|+d0uSOlahbw^jYsfEa9((~`k9{R*52@3Vr;t;D+PQPB>&JWK<8V$g4g1$7#N+6pn%980LjpV`nQ>C`Q>-t{oX{;UcgBXnoXL;0ey@KxS!WNhJ3O^yXPd>xns(Dgu#>FBTPIOgXBUvK{H3@LL(KZnRW(s+3-f<U?w6SN_ZpiFxxD9d%*BlVmrc{9a`^1aV6Go6#xMwoTrDo-BJAXuM2J@>r&T5ix_EF(B=-6AH5x?k7aAzdL|Dahvgw7rLUq%jw_?z9*9mpn_J-e&$bw^BWAr6WqiZmI1#P8jqT{KCguoVw_MFdJ{_Nw<G8t+6{f4Z7`z`wi+A>Glj?R?GLsZ@8~2Lk5mR&+w=n>o`Gc-MxiOJY7iN>h0DkckT3C;F)xKmCiU7`6imdnX*{+NA=TcAwZ9PDyY%k-9KPhVCKQ4pVF8dFE3=5aYO>pH~(4PugT01NT`juj@YFpETkxqj7bc91%04{Au8=PD&aC>HqxOKaR;boSpR5jPQcb7**Ane*>0x7T4mKdKrCdlbd+IlY8&AjmsG_x28pKp{q#!`-yf4`t=_Tw_M!hprU6NSGk2T=j<-oPX1N1Fh|j<JJte)G&mZe`it(gM-<BL1gC}7YbX#UcXsv4#jKu71TK5Y34G~|IE|2<R+_UG#xF_p7qN+!ueoF!nS(_!UXPX*~q7Ls!O_1M8+WzLP`(3#WiBl(Ff9ac3D=tgQiAER#@$d+s3lmf909Gd_A|nJH6bI6+96y8aCzkO+g%t8s1O#Ms(%N;QjIW;uKG);xq!*MQZebm&5$4S0LR2Jn+m;T45=MjcLqH!84p(={bTl;y!2-6g0o{N_Zi~wDYMXkQkJ;vi5^tnKyGy_r`++*S!BmK|YL)3U_GuhXU5rwvu?zrJDI>$*h_2Y8jNiavB9S-Qkm4F?T7+kFEz+C_`Y?uQg&*s<!}_NBEl+72RkjP-HNJ3_$(p=j@j{$G;H)jV0Kay%L!m0%jeKpEWZs@t2_XWCVPh`2dkl^4iKE;bV4?R3-9Z!KG*|-Lip-S_*#~uJWuAX60D>On=GG}Y+rX#hm*ltZI~?+Gt+RpaEzHk;P7n5*C*_%HL#jD&$yixogdE(DO5>w&#!=ntMeKMYXWG|}>soPMbqUc`Jek0J#$$5=9)t3vlF=lAcgFV+a;LIKo@CO{O##p)LEd^s<Z?%@polwDehvxvYRUKu0A<3j>O0Jv9iNN>Mj=JjC;2`{WA|)Oh1He|+F`ui41s-s;19hbAjUOot|guC_l}huAVmxs=-U%2HXI(f*X3E;?F81)*mW@M?(t&Alc-*RbbKeT<3a-pMF!qp!f8Xx14V624<W&mMsc`_vdWk)Xr_Q9df?$TJvT+}0BAJ~X_&x%;h_qSbTb`GB)T@v$n!Yc<Y3$$KdH&hS+(ZU3+dHEGGBZ!+Vv-_=n;f0kR>>FnJ_YGHo<PbJ`vZGZhJKZY@eEdBMcQ_Hga^$t3Da4lPMdt7GcR=S0)>ZX?U{*lEo_Uh&%Bu4L5|v*Vxg4{<C88wHm#ktVV|@Ym#alE?4JMZ4iuRUaj>}l`LfBUj=EjXYZfz(OM%~b@g@naw&1P1r!WpwB|@{@uaHO=yc_9W^bBM+BU)}i%jYg!JpftLpmn+)U3uTiy;UJ(7UttVCqeS9k@==__iwg|L_1zM~7Tdxd3Ha-aRcjVpf{K*-}3Odx)ZIr3#+izu8DX^kU%(Y{=|7K5qf-7EMa+dFBIS{mPD!Pwn>+AA*}D&!WqGlCHrKRpc5P_=|VTcuu79G_Mk(3S#@rvk5hDt4?nZO^<k`lTZ<fv>XtzI<h$xxo?zYR_(xRE8qpXn%v;zwV<y=&sYvn#r2ELMk2SdsBoa2$gk96z~$+*(ToM*luUrsJB;a4z03<B{UWw$-fu-ql-x@h&gnOep#=#@Rd~$&$_Y0KWwLdce#6%Tvcse{A1lle+k%;M;uBbl<wJSgJF=tw*I{a~j!Q4KR3j%>*~#hMPf3OqXi*}=w9bD>n<s>$e;F`)=Nl-6UxSsOLyQP9w&_L$4p}2Cl0#um$bR5q>P~U>R9X0jv*Oa>IjsKJR{ruU5`HFq7va0uC1i&lX{+i+eEHH-eP;li+(nh213>p$Gx}K}6M%}PoK)l`s(mB6<=7tz^xW6XKb@uIXx*6srRZfSW$bN3<PASlia5+MzTe=-o>k#yUJcSUMtwOgaBQ6y1&;CdbK`Li_&U7T0La<(7&y^=pt?6=D=k#F#>6)t?KlQ)_`+%lq99Yk{rM@sTGvf=aE}4P1DY!?*o}+#gxw9+ia8N>Xqjuw^sc^_yfja;RJOx45}zqUM$5EHC{vfzCXs_QFdyw$n6XeAt%YJmp5KtWAaG=m8I07}5NM#~eSd;Guk@9LoI$tX+I^e>Q1z?g4vRAwZDOsVeN{X7SHx^(&Q?Mm*IGPUL1J@RnDH8`+1=1xC~wWRcmRJ{HmeSFi)}Iom%oY!6n+b$?#VcdaHnS@nlOO?CP(KPvVQizxNJPT<E^(F>|C*HIxjVq-hvf+t4<0EX{%kNaH`;;oI(*kmsjw8_P9)Sr;3y~s-d7u@O8IdV{+Z$z$Z9{UBpOzEBO?Huo^3B26zsWCw-B5S50P4uxbo5`&92{;d4qwyKLkYn`BK|Z}4BjMHmbm&O!WYXdz&3oIUeu?{61FEYv73(0YVb7zgC(X4;0S2kyfqz(GzC`+*`uUWFT)$Wq6aNjX8WL5xR+3q7ZMiAvZ1ZeSAG7?|YlD_ihU9<#5V5qqq3Ob%)KR7RwaHzfng7XKKh{@q*l_1HNr3d>*L?vB?}T+f8>gP@8Ex+}gc*h3X#A{ai)Chjwh3go&2iOBHTL=UY?L6^LwIRSIavKf4i%h15q#*SoJrmpsWMHo+jrWQ9j+J2^VO-H)l<8WCozea3!V8Pa(P#ELYu9@;`jKrPqV%sFL66le@hZQZ5KjQMm+qx2Bc!>LzgPlITYt~FXRU5UbJ+wVg&fy2fm`Lygfj%B*Ktg!gp97-lMzlh(8cN{JD3^j(p5?AaQ>{0U^P<Ev&+PqL?n1SLJT7N9a0^vZ*HjSfDn(W?Hd%mTiq@(lj3!X(;TnYJvsdrCg4w}(N-Z5jzG_)Grj1ToofT~&gxM*uWOb@w{iE0S1JUW60SOjQ=VYHW+0YgP)rO|MDI|5{LdVe)f-nMSW=*dNq&0N<UBaeLu!`bn>39>$w-W4>1T8R{z;j<7$iPGwT`7U(xG@tNoYT{*;v`Ik&swEQ{VM@HSU<K}0-aDTBmvj>D|GB=DHl<F<(<9Zc0`ZyFHBj+WjJz8%1y`qA5e~~iUF1_x`%vs$BxhP+0eaNyAX#>1v+UP{S7f)_{o+N`ny&jfDY}J=GOC*+O=kj#bp?_$p~5sCd2|2Gg6fy44U0lQfbS_GXGne>CE5#!4#lO^eq5xB^2Omk=zd@Ob=Zp?-qeqT3j2EHi_hA{(yH?qmPJb_3irq<G^A6C!5G;4C>Ujx+o<hlI!JnSI;4Ya%ZyDIldL(6~WXxdhYGka|Qz+3H_8oS`*i}z@7SaV;{Ftq*z@4FGRV)%i42ftQ+(^H;^vqN%0_SY$=V~IEMXG$KEaTe&z5qN@Q5f-2hYdP_cs}K8wFm_!3@o5}qW<GCk}mO<aPWv;-R(h4S>O3kO5*)dFMqG#q;ifGO;fQSrq5rS8!f^`*tZr5iUo5Q1ewcpF_3&3rUG7Q1KnlT7lLzNWIqDvwCH^`x6Abe%n=yrX_l(VLeXA`MQt5@t?luWE{YbJY2#WQ0_xH~En2L&#ZSpjOEM5+a`@9jQ{szDbN@wBrnb$(RL=D9=O#?(Lq<4$PA($l%$itQT-&El(gEw0zm=qJ*J|FUl6O>4?l)z?)r&wAAv?2NHVF315LA6Zs_uhb#Zl?M`8gfli=Ea83|TcfJO^BnU5~D3BX(C~7TrdV64$y6Q8QVHIu<f-ec1qHrgI76X`&D<l;#*}0RuKrhP{H5CXyd-iGiMfu~ZI~+#SBIkN4_U0$MMYJLQ1M?GcX>E_HMMxzfTi)Fww+CTn(HQgfYO2jSA)g^JS^`W1^MfANSqo8Oojf(}OYRf?BNCPHX<sZRs=|&(4iI0sJ3GeeA^-n}cB`nB#}6R|$6KaXX?9tJmMYXHVDBsA8$l1{-7TN$DbMl<4UY`zbD&WFUg{TKa2uF{z%HqAyGrZ}64K~IyfXyk!gh(?ml$>C;7#D$N7f}C!(*PHv?qkzggLj79FGLC;%HSZQiSZpEbIuf>br^=$&j4Ybd)iTXd<W~#J*8XE&lw4gLm_2MGtFJYcgjA^SP9CD|&V|0uM?f8@Bj2crVh6&Y^9|Lwz{Y#gNccnRoKdulYQ1R)oA=a=a)XrYC3`vc&wkb?aYG%=RXf>kuaFJ*Mf3{NN#VrSdrR{<-QEp!GsciW<-otW5cry$p}qiw@~`vAyjhp&YwAoUSG&F11H>HN|1Ne>B36TAtte2#n(<>XzH2R)r9<;hux&_`B^R7vT_Yv)dj=pBw!?n-4l=jU>~yzFl$OCY8M7Hcx-Z(I|^sSRi$jWw-zPFkga;%I@4nc1gacL;B|VaIX#Sz(SN)7q51-_UJ8or{ze_j^E&1!+umo0qUP{A4>3!wmQtfEdw*K5xpfWK77@I%U2D$M|x^A4hwvXC)>TkZz#Q`^e3b@LBZ6=4OGo2ov{Bq?{VK>k|ssQBq0kr@qsgNrA2rF;sM_Q+5wnjoz~*@e5UrOrX%#e-^q)7(ATkxjasA2QcGpmy{CjHT9l?HPmQ6$&38?x6)BcXJ%FT5WEb1)!txgHSBsWgvMImLIq>9clpSYJy@!%O@a&K<_a?Ulg4{6MCi*kVY;@s|@XeQ}H!KoZqe1T6nVokQ_uhY!ZgcpFrF%}#hI0h`Hq2hGb|-ry^LVGjb(xr()=2K<`bfs#wR>F*E0Q^AXmrqcbhrWD=PCA+`E4LKcilzfed2k+SB6<nebjqDs_QQX24|NBvx$@N8;k_L$pI8AFuy1qzaStWk_8<|AQ1@FC+LM4_R6FN0s1%*om}hM>(?`<6H3Mz3?{>`x%JjHq1sd2Ud%zeL)DIFnBqEh<F;E>&#Y?lO0`P;x~f+BIElcHvG&<@d@-tFIExfJ!PjGvrXi!2wMChwP0#jaGMSZ8Fw9n5O_$;-b2Ds_p+@PtSXV~-@OwZ-lp<>m=c60%5{eZjFtCDDLIWzea7i8P#cIHr<r?<YV(mi1?q3*K!`FA@Xf-kl(0Cf<#=Rf>nLINBY)nXV(6~Gql_%!Gkg0hPA<!mAdqeueO>o;cFJX$>n>kaO*9D;+_iTC`$8q#*)7%%iGmhgp?vA&S1kf}TRfUe3X4Q2~R2~M1TJJ2L7d~Nbop5u!19iv6Ga5$^5tFZwQ~{NX8me>Kd4za8h<9XKk<~;^8jc+zLm1r(0z<aNBgDyCRtf@h$aau>8!s!Br6UA%kejCVw$j6E?N`#dtd{T+Zr!|;n)?k>u2{hGYlR~somM3WW^bl!PTq5Hh~G!)@kpLd^Wi0or{Npjx5Lfj$)0UDf=-#t1F1jn1Iv;$Ib>*bxm|RguCpO8pUdp=kG*v^_(dbuhm9k%_2S7}76x{KY!1Y@+NHcm)>!;H<WPMC6UpKyz=lW;k)b&$rJGu>T}zaGRtfR+!(~nX+?34^lw|iSm}0+z|6;h4X?9cope$C|>rTWsabXz#nptO6avP=Hie`SPZks4d%f7<a(`!NT{rWN8mq;e@Bl5}T22Wu7mJf@mi>Z$+p>%R9#cyGDl_f_LY0U{kQu+HXIeQy%qu3;px<iI7bg{XN+YR#==F(<3yDW-!t%=)-V;03`cVaQtEXBH6hvvs>GKBtw8UOiwKAYzyeDm!OCA0jpFy)z*GFS&k4fvd0Sfw`H*fITTZ&p!?OIKn!H8;C)d|h00baYf-hf)s@j}Ey(?ERzTq~u@6M|9RMVtSeXF-_G}Zpe+uBZIg@htn>HIw7w6;fT#7=+>4R6y@B77$e!uO(auHC;izps3CVQp|^@MYd=>>mn+ZyetR%;mW-Lij%p?mb|d_rBSz=;m#>H4U$}AfMMj5Pj5@>G;rM>n<!hn%nk;Cg9TT<ycgbBS<=tlU^3k6N{|G%9&IrFXRkWN!TlpNoPa>h7^Xs$+rx%P1Ye=EPMhJ`oB_OaO6J1hh!30gjAvwhumm!L=FbCJg*fmcUtQA_zr4lH3L2^y=%i>#aw%#-D#4gRMeo=B`L_Edl<yU4m<+>y}<~Da6mvP)S&kKHz<G71(o2D6=rfG)TyBzzCKSOe3GHl-7M1AXsU}$sD=Au&yreP*dGdD9s44aV}rq<*RIT@Nz!_?B|J2^6k%;9;bboULX7=CVzl;Zo39ivXGS553w6@T4yCtqJt>{2#YvRj&6m13E4r6RNFIXRCAv#4BwaApaoT4oxmY-T|zOI9(*YNh6mkcdp7w8>9YlyTdad8|AiDKEQZq!fFNPVOG2Kp|fB5RU?RR34p{ImB~NzMNWU)_bTgLqMMhdnh#Jkb}ynCK06XMA14`JKKyYUlE_fOZQBoHaRF3_wewT1TF=DVnqp0f{F!BP=SI96e~oKxO-f?T#(J0Vl1oGvB#TbWenG>!wq!n-kfoaaprK&T{173lK{vta=u9w2|r*&$?0_YF99I=0g_(~w8Jn-6L*%J40O_D26NL~BAP_W#BZfasF_Pln@0C@rFJ=rKIan;NE&{MVqcXQFxcP&6&4so9cAGhV1OV+iU&LkMXAbjvo%ob6>FJWmC3KeFcH^Vb(%WxZzSd=o_gV*GR4<p%LExjZlTm|Sy7YQ+<ng?UogQ1S=O9RTc}gsyXX@u{lq%CQ>{2-mI=lt)|V2>;T`YfO6_HFJ$Eb`q^n>Im!+C}PZ_f$w~a{1rq(0K0JC7A!3ZHlDI&<`duOOUPwhm18aPq~DKY@z0~L{b5CH`eYzc=GW{$KwAY3XvWJooNM%C-Wns!Yn;^|>$)$5m)VN0#ZVyt44TYNfsxcr6^86@n=Z_*(fiNq}3Lqea=IF6(5yhSn%2{{QfgTA%WA&rT^P?VC|(;c;FX9I5Gh=^yW)br&`ijz38L=+3GNP*m=C`w`$Eu9?PHs?3pFnZo29*^%$f6OPkZyZDTfXf0s9Z!f^htGkE(<Tg+=kH0}WT!JxxI3Wvluo3W!H|Q-ToHg#Gnmnc1#pBqE|rqV1dd;*#8k|r6xNU+C;+oS5F{cK3PmEJP_heu<b(^;2o435$S6reFoukR1`z}Z1^{3n3;+QBlc2E0Xk*LzXt*ASuoFDu24NP^n~F^xB=D&xYaN=lGL)&uWKm;fmaurIHUHtyVyn|Ns4lrrI6Qawh@zd%Xg!FF6D*4q(9}{9{XjojmGA8*a~0n1F4siUEw*qco$3yuHH-wTMD+Xa!<TgI{LZrwHBGc8n~Gp8LxDqJ+|!}D!iXDw1Z|%uu}bjs%JePnN>}ieM&e;qc|NTc$Ht;Czp*PjRoB`$4eGU=a|ffGsLX^jReL)8wKdIFGG>{7sx5(*UNBu?>9FcRyY(igR|VlQJwJ);^1x9q!o3bWfJWSt0~3IFT&%K8lhOcKjp6odoLtgz|A7RpT^*;EeomEM7il>4_0a3`-cr#)vpMb3=&qAD3}xl>hrv7f_YpoIf?Cd&baR3<ydKZH1@+qEX>p*#+<yJkOY@ZHw07-6x9e$Bqih9t2zQ%bptGV0i7Ama^n)bF^-ZP;A5JJbSQs*1*|c_>MvJhM1;iDC)IfMA`|9ccF^p>kMqdxo8|c*AWfuQhnM(6BwqZNLCF=n-<z{NAw;)3MXlEWFIZgWv#RY|eLjiXu{N4T&QvrulK`?S#%fynfk$vAN>bDs@0PrB7VKSF>wxOhml3EShX9vwC==)#^0qu~%076f&&hFO*BR?j$p{CT|8*q>JJ$6dGCWpZ)a`j&}wr68xSk<4R*6*QYX0-yEL_4a#n(010u8cfo5p-P}&4`>m?rk^Yt<!UB))&`5j5AVZGujF!E4?WQYMObO9tAqc6*o$znc#%V<V&76Sjt{r-0Ob7VS_Van>Ps>g)8D#R~Wd|^cYhfmm)w7Ze#LX5uMv9>`5j{kX_!Q+=cv2&p3AjVV&b|e^E7Ll#lGcO}w69oe=@88TqD8dm)e3bmY${{s|V5@7&W4))lU-X_nSJ1@Wv(TP1LO;KlnYQz=*Ch%{QyXnufz*X2^Q6u)9mQLA@kT?{Z_7Hq`2P>Q2GFV!?4ID`IO?T4IJWjpveF;I-3zN<t{)g;e6O1ysxc*h@x2}?Q0>S<|LH;-hGxc4S*^+SrVz{bOgxc->?6D~;l$Se#Qhq@3x4bH+GLsuIX%h;H*R=(+qsc9ILsue-qE#_S^blAs0IC(nYk+o3hQpjnM^3tNAv$xXG(^`d-KoliH)?1+xxm#)EbmfL2<}%mdEY>SgWfTM<)UQ~t<RHH^4ILVIsqm)@G?hHxL?NY0SoDLSa*4Pnb4KK78Hwp&^NU=H$;$`2t)D$jio{sv{KYxAzjxF7Pc9}pDdmAvZdQf{A|_*oRI#6mWz?6kB^#|`OFSGxX4J3R_@TaJpac5Tf1-Na6}w&zz>>2tcP>vW+|DeJywT?6LY6eZ07MmGTDi2^$1xU)n!S_BPog;cgo-;WC8mU-$}w0>pQ}oql0Jt{rO&k%hHJpiyc=FHkCM<Qe6`ZzfIA<7&R!q(*a}(Ev~&bRu|A#QVMmhap|k8KMDd=FAdfA&7itfoei=`M6Dv8Muz<C^JWbtmliC&DD=yFC;g+b|J~ExUUS*Mh3GV}6@F5rz)u2kf>Kli|ELS?>#ueZ4oVwSd$~qDeLN12@brk%E$%fGmgNKd@=qy_4{}Wc9gdCEB+=XPQ`Vs>4GRPT-YxU-GvgUy^ObdI^7t*A_dIRZUYT>}~NmNoPgzYYbP4mo?58PkMsuZiH4)#D0Iu5eY+e!am^XA6|KuJIO!%GipU<%a%FL_RTQE_Dt3UouhyIjEXA9;h5zU~P!t+QB~uEs!f$6s4m%4u+FXA6&GVCK;z_)V?H#GCNZ=uIE|`U!aQ*(tB3KdBug=M!TBa~@eqvZt5_Dni>Bz_KJI4_6|ogevhL{t<X2lEmYoq$`QgT<9^#I+WL}jVvMcY7FZmQAJB%4dJBUTO2SRQ<X6hk#yQXjMGg7;%MkX4?i7^DxAo4Ec(lH+3=OCT^x!FTi875jY&iE$Z7mWq=l4+bvAsEDN@|2fo%pR?Ch5U*f~a{VdYisO#tQN5F3V_;!m$w0q2?%b+O9qVg9ZYn6U3T2SkksM<7%eWB_mc=nFgAXPO#d$85`7yUV1xW=x+B4YBzI4Rb-kV1Rf%J`@#PW~=62j}HMq@Q^J81ime4q0e2Gz~mcs=MlQDLu4j3H9orDL6Q}85xL+CQD&3+2uxQ@F%g&={CPG<BO?Jrxmr&HmDz9m<*p>Z%!tBi5L^`l2k9R7Ty$7CT^V^{4i_h@y&b^It$<AtiyMlmF@SmDt|B)wGIQ)4Z5sk5u5Wtj0s&IUEjIpkvHwk!t+XcSKm-8R_XU9FbawqU@v)xtuJdFK6Z_^D-mmG!BX1tToVkpUQgb$0VN)IesuR7nl8Ubml`Od(RKhp)P)W{UB}`g)Ed03NIUVJhndi-G&eQCEOwZa!04qw9h@l;}Z_lI!TUGBBt+)tqQ3Y|aLA&cDr2=tvcpLq9TH-5LQAX*0$I2%cgfY7AkK6FnfCSFc22>;=B~}EDH!+r~hpI<r$)6)YOg~r(kRN;HdC3HPi|!Slu?h5{=D<j$ejGYc>8(297(Rc6p>D29o3U+~8y&Cuc;QJDE%tDmghYwP3$+OauilX|ODSKa_|xmNl1jczw$XZMSi$vi_`L%Efapn}*8Di9-8jJ`i`_EGW}c*s)JBlUPsTuURyEXoS-(>>A1{{Y%ttAvh~2;Fiyp|s6RXxM^z}Sha<L`bgFPJk=1HE4m`YM?&m2YU-y6sHdkkK%_;d~Mp8BQ*RW_l=wJj4udNV7os~^eI(Rf^a=g%LNme7GRLQ;@UtNz#FK-4JiJX(oIJo-$ZAB?1$%wBOwrEDKIJ;73}<e#i;MF7c8M!h^3?$6n3bjYc09~^_Tg=w8FF9RIVzuEOVf#T@+;0&AVg489)Ag!bGb$x61E$RoFD&6%D;M}PvzpZ(=5plZ^XtCZ?^1<61Tzqt0k~jpYZ@RoXtGOzIr2J5ZW1-2-uH3EUW&eS^k1=9zzg;>fEpG#*Y)F~!g$9#`70^XI!JC;t>_MfM-9{>DM@NK);_>-`rvMx#-nX*OegRa|Iyq0QjL(!o;ceVngE?5I5~f4u`)b0}i&er_nb2ayk3KA{jqNyO-|lX0%~kCIH5JH`rpO-{j;vNy+#@jj?R}&m38LbIe_OIX)qMQ=I3}Q2KUNv7M%W9&yyYHi5fh>dLm%lN!H*dsK3@j4X$`b7R;9lx%ebvCvvV1%8uXgi%-=l|Api%UNI|VQGp#&*#u`~?)R=Qfp`8)_T!?Jwy`!3hPUlM{Lwse-QI1C+P#B%qN8W+;6~cGjkZ2v!9x#Wu{x4E(U|Om5YWjwu@RMNrl`que;j3ZwC^}yzXQ^^O@shX+?jMO5ZZ!^;*cO9bA|9#?sT`mls}bob<?(6_I80>k1`%7S3MEbqp>t_76d+W<BNOQHL&V&v=|9QEr(l(Ul}h)vqeFm<G5Yrrur^~fj~FeYz*b5D3u3{~nXB;_iZj_yG14~U%X9p1nHfHQmyK$HPP$cQRaTlpsTEkh-D3b#_#`4Oo0QCvI!g!T<2e0rF!VW_u9sMCy;YSUw%uaJL0(6+tNYpna^b)zo76}&wCZ~lm<rFkraQNq2(si<RC?u$4ujfF6vN_>c;uN$%&Fw9?^Y02sdqj>%fvH%+606Feg<M_nhO4(J`P_!+1-bWoU=ls=Q~_;PxT^(z;xR3mIgdsC_%Lu@59W2p96_&WOBDAKX;77Gz@Fj4sP0E-L|W0rz7_WOM=GSN*!$Agy46&LY0~*{5IWhP(JiV5Jjbz(e7h$``PSKt9Xbp@wwt>-{GyLi4i?6+nnyA!#HQ(mUX|o_N}nD5DmD+doC#GSlB66Bt8uVNx|p~52|)pqw-$69PmYrqwBx@Dx!k-A+yh;1N*X0H+*5Lb-?wZB&DVcrhTFbLM*GRK)O&A6rWQJiTf{BA89fm{l}Des-)$b0tE=!<XNfIM+G;Z;V0_H|G)z*C@rU41Pw&uO_Gh2hUETT+w8yvaxjCn)(sAYA3yNYU7L~fhZ=N?4?x=kXaZbsZxaEzgzbaH(5_q!(&HoxAHOK8@Vib>TgGSHk9}6&>?!GAHYJ_sKHE~Rk5>n`h)ys=11~6i@>!u`SeKTE8qYU^r?~TG>VbhE0HGIAA<w?g>a0Ljn-2plK!n(X^I9;QdK?qSXeR1cr&b|^x~1H<tG;@UU$vt%9`R6l`JU8UYYN2q*(g{Z{*cFpQfovlmNG>Z62n-7XN?DbpYerZHMU5TLy9s)_${<cfM=T*Ss(`D1B9%2ay}(ipM7(wgZ&ghHymc1@X%R3hFXy?zzLZ}_u&VTmZ&f+5p*(tM0k!3Ru8dSe|tnt)bp~&3!beNUQD+FBSX&7QHP>6*H^^Y3*h>!`FiLh^OZq3W<TI7L00m{y&_1q@qhonuAeUp$UzfCUA4vEWkZgzf}{)@%)Q$ur2FFRHJDGLrt<z_wX?Dm0++&Mtv_!L0vWWVw?6cE@UFxQPB7i7&u@p3(a<L?O}pZy92r|fPH!C`HXPRpse1kk#C1c_!~&=NDN~If(zc*bx(3Je<w}`#W(>lWxG6DqV_rLH?1(1R0fA$Jza&~qdtMPnX(w*4tZ`0!X0xWp_s`)?*N_8_-MvZFYb=6x6jj?RstY(0j4v2ENRP_|0?2XmCx85EB#6)4<}!;!ae^teF$yM!o81WN(XyQXP=HKfqv@Cx5X}M7a8?ja)K?hPk<TV&hpdwyyudN>BS`Zxk2;XdrmnOQL6=yx)%hekC%XjhX9QVEdLmOcL_W26Q#mK;b~u(c9!SJfo=6ioUHol}2`hJ+Sz?QQV}WYuY~nwfFu8G?vfx{}2Ylc{m3vOUz^nvfC;Y!rg-=9hqB%6>LKjvAfvjWznf|PQ!>tc`<3F0zgimeBUcvf`^O=0RM#*X3+0~)G(-0E8j(jEEPMGJsPbVX$@OGqZj0bG_)1D$3xEbf0bZ<g`$Q$ApUG&p&(z^f|^fh+kesZYFXm$ob&g=>s$$L2x{NnaN3*N*Da)TlXsthWODik&sD8WdgbJw;xYu|uaapt+l{2YhqJ|4}n<YkOSs-|APDZVI0>qG<h@>K}7%W9M0;Tg;~uB7Rx9x-?CT^Sp(M<Bc-3|P8Sm{AmQLFRz*KBYOXK}HJs6B&RW?Cf1wT7I~uY!X-BY8N`j5oH0;gcY!4fl1#S%&_m@haEY?`bUnk`bPVW$V<X_22F>#oiNh%sLx%99Y~r`YrP*%R773k;G>cRcNim!dbLx&!`C{CHi1B0qwh7#n_C!sidzEfR$?fGT{q>Vsno7Y0t^CG5_98pyh8}8{I9F!hiAd+glPJ-%yI2UrdHR|!zmcq1V2KM4L*Vd(kYwTiitRg2$E*&b#PQeOQnR72i+vtBGH)4cY-3S$N;mAxy*M3`&JhbP{as&c+N_t*(6e6Tf$kuGN8}>G5$vPC@742!gI5d_Z09SLTtf&a*^L!^r`g4tqeuWg_mG2egth&lvF8?++Ki;L-UH}+V*o2R7zF0AK~7OM_j<!d$loGMG%p|1%kLV4n6RbTAn-!htgR_dR?B?PYE_;GlKxgDUDHoKpPNtQGkrvOh2gE;%CB)D7xaSDYmSI8B2y!FPy)O!TISV17Ro&a)ixA>df<<UMtvstDM3UrKlhizK$0{N-xy1?GTX-B1}<`3_I0F8w~@|tQ1qgVScS}C~uEkb{sE9Bbg(Q1wJKHFq_%VG67>B0ez%^cCbK7vbzKI=RXp+-E?7&je-05cy)@VR~#cUNBpZ-7OCsN4|K}Ut(AgJ(HD_-!o!?i0FqUpKw0QMjggLxYwSgs9J$98w{yM?iMSL6@F#L@)vbLgzNtvnoeV)vK;E-zQS5U-=B)3FYeK8?(%odIYB?=TDje*GPYb7qj%-(?B;*OdEAzaRbokolR>KqE+(t5`e?Ev9@p0AYuU!fvYMHhX10K4e;8Zm0=V}l|m?WV<68#b^-t=9$z7h5`{gB0B>~d@r6^p&9LwmSnYIpFe$P;*x(Nqr1phK)m>b0r{Ouv47fl6)Ai|ThR*KSI1ZJb>Yx}Opurj!xf>GYca+<iMua7RQ*bJB+7Z>45awmQ{+zs|3pZW=mx5VG=&aJ_Lal%Oqd$}2&OOUAR_6ST<8v6Z}`CGHoWD?~%n>ZXEHI}ffd%qh;eZxg~<wt=(9hGjZD1;C%on6osYuHan&17TG--dO?=#ERrc5@1msV|LzKbFn7ozJzp$f*<vj=_W~qtt;`6-wbc-Y{5-?0S0+AXzim9!(=l+a*7O)G?ASDX7;<q$9#a(SK54lmx(m){hamaX(ggR%fkw3t6-c<!}e+fp->tl<gH#`-(D6tz8`w`HjtKF4j(FO|M$CF<3k5Mnd#y}c2cF=h_A>k#btru1R|>0`;ILT34azR(wK*GTu!ng!scwZRx4m$X6)RPTh<FQ?^%pJWmKEoE1{|T$ja8Z=|C{ozk%#UXj|KXiiN8n|A53YE9vOvTaO_O=}{nV8f`|D_oCr|P`liyw@tt9=iOpPb3{1W(-SZ<jd)piAwUaEg3~-@1c{enu&bPYMbyQo@vRtEgl*HznCRqu!{1z_o9vFM)51WMOtUt@Y#oH{F^lCa$)L+Y5=ei<qngBG(v}4g1q62HvVqbV^SFOep-rI-qU;@MAw3nzMS}pO%yZ{;pVM2o9sU3gjHd84@s&WLs;_RG5MYcV0ozG9LFZ;r1~&mFlrvVXj!trrtg4r5a=?Py5lkVz2}m%O)e%gCmB@Wrzw=ply#rxDd=Rn%WN3!}bHsVh`w}qBxwv=oI+1^C4B(D}d#Dm*Zy_8s(847~6LHYcjPX5G0z1x@y*WylQCZOTl@g!8Q<lI9u<7EC#L^!v_B=Cvy=-||{7?maUrIQjB!T+~(h9|a>y(w9$eH?=l+fvZ29U<)O0s{1&`33SF7|bWxx*kc$d*$)t-o;0?o*?UgrLQ2PS)&vO5}6ib0AoxJSC{Kf+DQ|l`qq5nE!16kwF-lM>*)twz{!WzqmGU*Q{pEdP-o9IR&`55T|C3rx>TxXA^6YB?PYN8YXVE%Q!WFC2MRdJyZ4bxeJHHip)p=Y{%A$E145a>T?*Rf;R~tyWb51AeRhdDt}|I&H*&Hb!92U0?{qNG$0&}RnRE-#A*UyA5`X=Pkz8sBB(nWSRyPD@5|H{d)vcip_R$P7<4!4Q|O|}tWtG^IP8;bW0Fxn!u>1oiupcTu?F1Xf@$c**;>%9y2U-Bd?!a{{?e&#28p;lV}MDCdA^2clpUQZLzlWUmlmaG1^@Yv&oQ)NV45PUnuMqDrN!G5M>I4&^nx7Px(sdtHoxe_PKWRp52Y<;v8-09VCkmM3-X&z9ouCm=d1eD2<Y<S0^U<l<4Sp>Cjxxo<3A2=J<<z{OhUl-PhT93_vNhL5^v76a&qzK$O3bQf#<2WRiGG6@(J6J8A-=AH-bo7^<zFDx(Q`=49-jiKbrc%YEH?%%eNd86wSzGHRZO$43XB$7h!Y(i+KBA_Aig6V|lU&2We~8b)K@Kk<}ldl@*W`B=$Rjpi~AN&tpne40K}Z7&A(kL%^li-Go$i?{@~+*Mi4h{v-vvpjr>17@tPgjkqbBu4$t(7CA6L!zq?8iLW0GRm2WCmOkE{&q1YAKpSyqp^&J`Iq~{<jOXf$2z?yqcn!L;W1at63(g-cg`h#XUS8xH4+f^skt=|XuF4fgwTm~^j{X5D8U*%Bj(>{syZ75-7t^-hR6qD|S9&NXoEfb#9CL=r>|nr9r^vl{MrB<B=iEtpt-g-}H>f@!zPi3tox0?%at;zK%7r0sMli>D_%YS&i1n!M0+ui?N&!~Lqk*dIq|wrQ6Ngw%LsZZjM8A^SXx+kfY$p;=7v^Trr^L@n46Zp!^lxV*=cJ+ELM53Yr2XPLPsZ)D+!=>I9vB%Sha(5}+5R{B?(|edkt3=Q4tVM+^lDhDkyxZ&@ki~d8?=3EtVVs&^s~!W@5*)I)vYqPs&yNiaTV(RFOAMD>`{+4TT*N@J=tTGdxXykU52c96S8`hITp`JKx}zPraV6Ik=l$#YZ7R|VnC8E*11IHA?UH}k_8Ui7+hC+<%g9BGaseQejFHOiHK6qbl8&!ThA|EQZcNcsdz!$e@@>cdSgN7isebdP&8672)z|<yTMx1eCTu+QRGLhS3fvZF9Q@Vh4?-=jKl%OGq+6P8b69o-b+{(O)Za|TCbHaBST>{M#*@0U+V{9ldh$nJ`sI7c;Zi@$PYlvLDTM}6t?!|VBr2n=ccJ=GOQoYlB%sAs~lM+0DBHyBq-NIH{SXM4aMGv5H*15FfsRwY1q$V_-Rx`?!sH2&?;=jPjDieF%m5+xS1uNTBCiVHyRiaT(wwL+*35<rOjjWz>8Kxr+v4t1GMNs!6#&$D`pMOt`d9vRX+<%W(b(W!UlNU*u0~hzf{_BR11BCr`-e(mK%{!HVCIDipXt}N#hdR%x&313v;+gXv!d$Ezu>qrcmWLBVQ`?4Yk}B^Du&2p~%m>1QE|FZS7K8bpe(L&0drE1NEpP5dtd=+t&ZY!&irAv2^<o=a%f!c|&e$3rq#Pak?>+(Pj{X%1q1w2gZD9(3vNs!dF5=XOB}rIU@<w`Z~`^d8_;w-UNS-`NPQrmc!5_laXhX6G;xizPT@n3|Q|B%rMN4PfjB-qu8l_xaL;1pv}cxEa}|BCSNuAl|afd<+NU7yE1v%-x%?mJqQx3bB>&Wnhq>UB(6b-#7{ySvwF%FJ)=SXO8&DXF+gJmIKHU}h(^j6_6-&`vXbMte?e44g%o)IVxu^|>&7Ho`0E~!EtX+*{ul6NRF%AvieRO0CoM(x6H1yjzKM?9Sc6sMVUHVY?0=*pXBXxNFVXh?a67%I!YZ?^XjJu{`T-~#qZCcy_X6_((Jk#gsyXQhkcC>$6}4uFQz3mSqMOr#rx4rklt6K)Nr8Ic8$m>H<s#5bEAX&%a*+UKYPX4~oiXLJriSe+GSwjLtlX#-*vx+&V_+<e($nz1igP8nYb#>HRYpVshAU)9oQ7VkmHfF@0tq0#3H92_hC%K*;2W{ehs)NG5~BC>_Lm>8Ea>Jwe#%HAQ!ChP80^{3oQvu<FO?Ixe%OvINr2*PgI@D&fCX}nbdk4zOGR6-ORS;j(Ud;zZHo-nzwB$T|H$zXnOLj#6BjO45R^SZu2@%|M6xC&*iq>4K7El??J7ACpSHxAYhLv`xxrTPsT9Pc>yWCmu6DI1vRUWRAONmE6VRb2m)5#voHTEheoN|&Ak&~WBa&FUbfb=bf!0?WTKwsw4Ml&DWV+bW>m|b{w>P6VD+{j1^lLMK@i39W1Cj0Not%7ZfjoyqDK1)$qdwhfe(LY=WSg9*hk$pUox~E6+v5>gMnzlrFf)K01h;~3Ak{2BoUyn)NxtCbA~Boy^|JyXzC~iNrR&q?nuq<C0ZmhI6Ze8>$A3&oZ#ODF+$9iY5R6U4S@F1xNvkbJ=G_k^Z<&|RvoXg8yI)vzObZ}deP}FMyh-uZS+MPbuNIJ2(vBG|gw-OA!)b6Fi(_{K%5Q?sQ=Ofq(F8}XIH??RpE&wldn2w1XSqaKk?TfBpd=x(b3Q^#>fqs_fk8hhUpD0I!0zI>_5g*5_Rc!t2#!xF&VN{(M4$Yzig-FEvrN-$j<~X<91<<>n-?`*0><rdduNK`r+`d8=~7smpliy+GU1vS)?Nlu5`=XNI3s4qSJs`$LSB=?%nMK%MrWkc-t(D*tr7GM6U{0RKZC2S6cNCbV%Gejm`z*$vUzJ<LmA1^oHnCB_T*4)Bc{uMe_0sR7#n+NHsC5xngu<9WWDojSl@oJb9LHLs0N+<%Hyj;cyc!!PCW(U6+g)f(-ScI>)?ZwpMJ}^e>1nct}o*VfHsxeGw0vyY`k1)coS#ANu5P3XkqN$rxc#9{3a1y7WIT#RtBmRgjdM*<z-~SUN^kv#fK2lao!tBZ<G?2l6rvMA=raQ9?K+NPcE8SY^jJ6`MwZjfHpw_h5B~pT8x4H;L0(g(??>nN9qX0poU=90_2lX`5F&)uCfon<E0V8R@<mXIMwv1KBdlY8w{CH)Ghu*k$}1_wk%j{I284w!G#g`i}KzV-U&E2$e`12N}7ok)Z#4Hlzk#*<$b5NT4OH}+cq)$N~!@B$XL=q<afOXIP#~=wr|ioU16y-sj-+Dd+j5n0N1iv&5=LN<SYs5%ODauICa<WXd5#okt&}+{LD5Ow~jJlG9&j?XyLL$t{7`;a;&P<x5;t|XsQoee($!4j3Oczu`j1?1tC|T(3@JwFXj*oB%%?2!ep=_OGLp4u<>@NEC^CY@iK0y#RvzEV=;!KZSwI#gVJ5LRjciea*d1&FGIk*9qntv4%u~CjCyXgR0`)9l491_Unx4S(ASmkJ<AwOCZhm}wMLsm*t4`haobzs^{+)GFPh!3R%bU^>xek}LiZ2|w}nkC^y#U_=K)20dgp_Bhf-*+`%N);^EPj6*pbb1sfSpd;SeROkD%*d4SW)F)S7DWTbQj^|70zo3~R+METND(Iiv1b`<_CM!x6qMWh1o}ATak1jrzu4tnPBx#TchRA*KZH4`V|Z%^GA@!}*2Wv@s<fku`|?8bTPS^<SqLyT7h(t5*z>;9skgzZIPY1cPH(L8M`R3N;;}wLmjoh<t_0b>ih>8LQJ})=5V(Gs*A6A#0D7p`Z#1I_SclO4O2dSRpxiT(QvKAy>z!_qQBtoQsgK?DfnT;^X1cw_s_!I-W)a_ppJOGRXJ5g#yYCAvH_D)Qoi~ilPGmD9gZ-L{RLlVFnTb000zfyK1IE7(;i#E&e3z3A<pf2*s^Hk7G3Z=x_v#N+XV~vV=&HDw+0r2P76j5Cj521p+GrIRilhn%%BwqA-X=A}ZQwI;_VWzYHzw&b2w}xSdm(1JzK)vc<3MmR(=pgd-Am;~&xUC%Ho)nZlE8&ek(&>zH-z**L*v*v#0Gsq`1S!j=D##HeP+G1Hm5uX^*N%*s}=>%&$R5xENBaF#9I2RU02*1(qR6o3p!Xo0Or^ricun~2`rl?jkY`dCiWSJuoij8Q{$cHJoicW2wopCK2;N)*Wy)aIS5T%w1(7?pDmjT~p|_#dn=l((wL30uJhc?G8K{(xeEq5y=k%3y51lHV+wj8mmAy4HF3;p^8g_L7$<^=dNyUyXf;<s(D7lYV|IN*kwGudW!;uy5F;3hj&!5uRGBa-T49>XdUcR;ePJxiH5rP1Wi$9rJUf(QuYhVK(0^Q~K4H+ud}po*a29(>^o3DPp4uXBMk47fU3=T82?ol$v1`<vJEg49414!0OM9JG<ZV7*vL}jQVkZBq!YOuPS@vBDyVS3doZ)DT;_}ry<aSH4EkIIJ)_=+lNt0PxZLzbtEtAA%2WLmL0d4mJp~drB)%4wDwq*9$s{_+0?y+C9#=GxIt{E)|*YglUaGnQXpt|zzz;WEr0gZ-8{B4-ST^}@~RRgNP1t!<e6p$cFCKN-M9Oa%a>hwdwa)2G2^=3+~kJz4oKQ^6gAU`Sr9Z<M$hD-viz|C%TUxGep37(?aADK?Pn_mZF8HMeKD4_J49~3Upn}pzq@7O<a<Jr4$@{q6gg#t9i;#l>zUr80X-n*?+>#>ZKyIqjvYHr#}NGxr%Mua?^GfRT1_6$_-Q<v55q95NZR%(G&D?<=-oIo^x>#uI>nZZ1CmZROo2qR1jiE}B|hFxR0iZ_rKE4Plw?(s<%ZlN5+=;|o3o2rUFNOl1sv_`XU2i%l)@l`3|4FaT(E$a+G4)zb`EI7!Gs;wn(&_})aa)QhDLvK?H@@`NCK?FZxr91mj3}wfL}rXRHP`HpQ=>CGK()RrY<-*0|c_Zs0dJ;Yn`&t<%<S@xX{73H#xP`R;pDhYsrw;i;OLfi-g$G+$L|Q87R&Q9DD+o7%-Y;qd|nMT`=1VBSvHk#eqrz<k1T(n??>l(BP%qVKOi<nM{D;NJc~mmP|CL$T>kIi_fD0g_{NSDZP;Bg(K=ij-ok&MxU}AogejqX9hu195o<mgQ3v@<lb!Z<51)IdB(5PAxGcGqxQF<DCXK{GABAPrLDVJ%XF4A4AVM|<xcBu)0mdId%29uIbWS=9M)}E)@7OIvaZ`W?CQ(iE@!M|ZM)meG{&$DV_L>(9M<&JSi`r=Fy=OlvAk&)>kVI=ahJnb#xPD}*mkwXWnFfT!@1kKO?NrlGX515V>)socUsHa#X3!I7yr#!=PtWg#+lZA21N&^MAj_WduV)EFpcSpvFkTLMEt6-PB)-~z)$0z3vdE9$h1)AV_dkRtq%#9cILDNN(2QiVEFozy(eutNxP{Xs+EW@R6RmxIr7|V2Q54pA%qqxY=D6U?o>nzA9xEd-Q&104Dc@nYZMErEC_VH_5Ddz%l9wIk0gdh+}kv+>oC~|mfVEPHmz-(#TvGlcliRV_uj;7#zKtPvR-a?xx3xY=|$ucDe;h##KJ$4L=-h;*;x$xO`1H3<JBw5vD8pSiI#*|9UNJX5@iAVx)Jnmlg^<yyymKH7#LUGtoigqtI9t9>&i52YiG;J^QWg_kCTWb`DHc1(#u*>ryJ^3`BhtrqdAJ6%om16C5E}NWjU%!NhMW(qCZ>_{fowmqcjcBP{&?n6<byjBgH=%tN;H*uZDBhZI;OStvYjEVJeb%xm3(LNt3%SH#wlE6wNJ8B~iyeBt_3_#e95|ZpvnOzyf;11PJWVK{G^@=TUMbmbCVZ^UOQfTLz<*qj73Zq@UkNGbQz9EzQy?#&TGW&hqT{m5TChHrcVCb=qw|4-w>`kA>fFv@v-O%~bNPePIeEnwLlf%9uyVvtyTU*GHzKRI2)Bj$>L|7d-G%<#eWTZQnyPC^|e!jKK7NpeWs({bE>iEt~v@3Jnw=8SKA7qQr)Sbeynfr9@CGMrh?ZNq$ws6o)Gn)iEM{wEO9kh~@_5$QbZXi7$>Fv6HbU6jkgRW0YJIvPTjDdD3i5D~G*S*9p2de#7rsYX!n@s%EXt#m4Eq_%Sxl>7Z}zE-4H@SPcpZd{oesnyD<Gik-3)JLSJ83V`B&V?FVJ(nnwpXPAU7zc_>hsn^A2>t@Z$`LZxfscXwMzDVZPIm!G0$;=BY=TcKOUTQcjqhjRtGR35*+OOQ*je75eT_Yu5o9BGEn}IF)!>L|%zRkp;G7hI^9y(^7);%l7B<qr@{O5&FO!^R8_;ftpGlb*P96?Al4F4ny!>LZC?E6hW&z#F$wPRItPV=)0FFrHOqc|FZqKCNgCa^QJOx?4Z|ME+B?>!SusnK5PP3|JL{L*SH-K4dx)9&D(JauwXTGLxG@^suGd*WA&fd65!!?!2i^QF&!ywg9FeP#UlQ1#QP{)D4-wjvTo;;F3)%i(;m=c^0+9N<X>sZOiBAc>cYC_nk>xoXHm*F`0{zC!XOak?2r1mv5gIG3vl%GI#0F0ia~M$ZjW@%j0DObyE#o0wUhv(zv<7FJiovc@plWz4AtBY04P3E1Uw=77U6xVS9Km$xv1gL}7&dO!gRA^DZB_%)(flBu{HK@f%(KwTHe2B%rd#zqCnI$w+ec@T|`n?t1Jx=0ntV$8Lz1A1AORnf)8RnGQJY*awrv??;@UN9p#Ez_5LGlwz8d<YytU%1B&5Rq><$cYoBgYJ1#1}g?@+~z%4QYUB}Et>UwXn4fE+_F<^hFyE7Lz3uxlzL?cOz|h6RXJuY6BMs}TeD<icuKrV$;KeDrbY59Bx{;f)z@N<SlSd7#*d}vB+pCA6rQJ$)|XH;*8euio*iFRglje~-eWomEpeNIqDqMDU2;`!f^=0SlTT6Nm*igsOMn#!X0TE!N8thp?K_uol|AZP5G*m-k+&Zov7ZlBn&9U9FDpvlDSfB(>C^ud9UGaA#xyS7MPDy@X~YP9@e(#7Lu1pxaGHkpk|oQSKTS41Iy6cUFhIzq1d6^whe}_eIR^TVd_pc$hJis}4H7ae8JPq?)L=rsKx43s5f4yHb~A7=A!`keyJ$_r2At()Y}ySnfIx~{r*UZjh!<*z00@nYj1d;>2I5FvxEjVVr?JE*wlrX(ZpIkY1uA&kL8HyW0P34<H5Ve#8d{-IIkM2A@{-ykMMDoFxIkeZARu}x+Y950trKmp*G#jU<=E6srCPQ!yIGW0FRLh#*UaIPs&Y#z43Q02@`VwSVdj1j9xKWTfxxiViW1^YTUL<<Umek3;6VjqS?kpo6-6L}7NY6{N_4kNR84qXu|P@#uM<`Xs8_33?a3?ed+F`3yb6kE#yPvjG<!LwkhW~CSDmltYj1_|Dw0ENiDTH}lB$5IgarRJNkB+M92$;>BI10YQ;xB!<=%`Vj!DSzs#j5YfYq4QJ3UVXvDjq@Q`~?YznVrVMP6Ewi>C2^mrOq7P;}RSTQV`XxvBTKM<WtqS%9p^Z$6Ib<`ve9fAA?T|MiknZ24OiTYjaQe_6-(+UqeYet|tkMQPb;uJdzP1jzX4DB+QT5zx`W4_Ah5;9G}XR0~dbT4ULT+F=@JlZ~zW&@ka);dpQa1_>r;p>?RBh8eU>*>E=nE(q-dXn+8S7^n#txL3;<&~O3|BV??D2{$aTgX5rs4W0~##z%>djD`p1`a?WCEEvy_uw1B;#@>;_PQOv9s&!x0l;DZT!bjqlKIPbXNp&SRj^hYNtu$5S`^XW-nqbwQ5@K#BD%`b|&yz%=)azq)f8raJiV6%Bc6`%fkkpH$mj5^Oq3jS=Xxoe%;2$@43eO+NOUCU6Xqm12Nl3`XQeh|4$EWH=_wUh&;QusPj{4yrrp3Lp$*EM0uEPtq1_v0}APBmF4-}OFr2=(DEE5-F<rfA}+C>9vXcmmnLIdmy>#e?F;W`l<RIP!ekEFO;L9bk8kr$c8)Z|YMg{1jV+)2LuQ=ON3Pp+!1EE_X&Muy3mQ~G_>cWQioF&)D0)mNJq9D!wQ%dbtdQs=BpxmW}hz}1uoD`YooE{6MZFMhLyQL<P=SdI49xxx(LdCGs9WW}p^UiXtedcMtSf<P7#H5Bp<zBl8`NkaGRq`pY<wYi=ohDvKBn~RN=F<Fw3TE1Kv_R~v`>_J9GY!_{zLM)Y$`%-e(m9cA`EmG`Y>gl22s9J@se94sN$Kj0e6O=lKStM|-vDcivs3i6(!ej&h6chl1FaRV#NG6hqgmS^C$~#nK3zErC<)hdrNmDeZ5Mo9d0|NsfFc1U?07GHY1jmY~2J=RA_u=*|79=H*&>&$j(}5MbXGNpCpt5*z!SFVq&9K^U>W=*Z%QclKG@=~_614}%KWeP82`zkV(2RC`Msj(<_>5!o{<e@3`rm;xX6fK67mx~i5QjAaQ5Pi-fN_vwJSsMmxS60dsPL_Q)(j^Xux-<?-cBrw0QHks^wxBuCLke-u&E#$RJ|LA9LOL$o7t;#m)O%UaOYVGQ<qk{jf-hZm@zR>s~zF2g;gFPB?I8w!by#>lcaa$PkL5WJoyG$PbH{)fZ!-h{*mO-Gm&h0Q?DU&^t0<V6--WO8U-ZCw&gKwa-1$lzIO?zj})rj8k5Py@5z*}$*;|9Pgn5BB1SY4WtA1Ez|#wd&^f}Sh*53|BMS^O)j9)Wz3NEMc45(9!G10njNMrH$;-;%;Zn=pbHtq48z=p?wsJWLxQ<<SuSC9Z4H}SRC!x+NTawgKlFK8u5o&8u-?S_bsX>M8k_ZI=;GIe}pVHQuK#T%YtLrPyN+B>v!V04>YLU(cc}Z^bkF_}1h$0K$DIBH8ZOn(+6AKpoq=US|bufy`qef_12A8A2xn1K#4aFNhg6Bho_b>MVtyq^Q#RwfC@|X}<HxKW;9>&?*D5PJ6cjXb_IC!FGCUdeu@m-aY?Yl`N5rMegn)94>82d5J52Sp63mE{Fj)Iy#G@9^55*=9{280^L@H|9)bqR&~JpBhSQBlF=J)h7M?N?rWKM3Q0j!_Jxnb<PZy8g?dpNa82?G>`P&Z=nGH<}>17Z=oJ1_8v=f`xE)Qc%k$=-t%iLrCwTdMqIvh_Ya1Mg_W@M$Dxy0f{tOMbDSFDBCZ9DH0cd+vWc$d=g@K(@vnuL0j8Hk!kQNK88lR00u=)M$IG!j%%iCSAwTZW!}B>YYuG=iaqH@$9vxS<EKau6im6J4e6eW7naTp_1AeF(`r52xEj`=Un1620U0+!8RAxRPWR3mz}G}UfW8ligsy}6LWDrUdm`JW9B?=pUzswALTQn&9zqFaOXyO(nYbb!s=j3;iI{#MVr(TIqPDDPbx>Bg!yprf4r>6=qZgaSPjKap&~LT+9T@TC)b}MNmK}RX#?SzTW+Ch$^Mv#EO)bw{@=q>a&j`5giKe&q^O`syn(zVD31zN8#6zCCGt>?hc8Z%vaN~|5-VM1n0<`>5BxV#K)lyN?6QIHH$R6~o$SkGEFZubQ4yO8E)O@OvM_EAyC(_wJ={ZFf(uth%0^N#OG9WRNttPx~l*iH!Z12d*D;pRknKEaQkk-TV)>FzU@XB(Nq_O?_|Mt54J3j1!j1{LX!oJ9ayQ|if4p&mov3DB^tnC9PnTIQt;em;TN265G>V-G+uS4)pLala=bM#E7g@JMf#BDTU#xBrjQh!=vq6?`6PS}17J-W<}LWp4CFtzYEOO*%_nqkG-+g4&kdWy(|a?=PN7eprZ9A_T_F!FRdm6Q@3Ztd8)#a`twJ~hVddisCPG%8(-0)J|#o|{8tB*C=Za&VQ`3TUd<koUf4xG=>2++^)b#7uRi&AyDzHS)9-<TXOe5Ni}|o==)jry<n&7rffz7|xdeNyk)#%$#P|CyT@f#FjY$5^_|-+IMvU0kC5Dv?;r4D{&J89T(Lc-{P>OqETagi5_zFh<tdBPs5c!CUTs7si9HiK?bPO4B^I25?HdU0G)v>rbT2?^05l>zW4-e6S|tOLy?V?2VqM6)gK{?+DS|g=TUSIfmZ$n%`g3WgvBwnSsOp~z5u|TBkf_}M6!UzxL+zf+5~t8c}8Kk!$vs;ztWXTti0ZO67@Gy^38=8<%C7;Tc61Z6Qtp94BU1v5jTF+ivyky8^)#`acRuyU(ABa5oWR>SG{5}MS3@CN}Q*}bX*lh``y3ECg$fnb?Rby^Xbb4+ju(z|7{<^_%&-zrVj+2$KsoE7Q59(V6OR;(oXSnHDDI6j9tl9vZ~iYBI44ns1m1u3+e99u?iA|0y60wX%H4|Vw+12|9RS9Az!#W$lnDw@U$9PlC6(63a?#<S+ZhKQ<%WLRfr*Ovuz9dB|HiD=s_c#M&3Uqs31_dt6_7z49W>@*an_aYg5;QL-b0h>RixgO*=iMUt661X;?<mdILY>VUyFwgW{Jo0|+iaRBe1<>H-d%i3H7?bBvT@(DFc^k2*i7GMn-WJ~sh(8t7SP>koA@F&SSRs!+IqOw4(5RU|Ll)`;}X$`F28?#iG(gM}8of*ZH^Y4=PImpcb{I!xO$Cr=sKj6STx?ni^#ZbRYDe1ZW281{y_iU2#w016e}9Y7UW2QtnxWWPq>qwYrWp(X5832}pJw888l&?KCUsOTDEXCVlNRcR)Y$%8sLmyKSkggazyFfTL)FsQUR><xwKSIN-->x2y(vqGr4!XXNw6<^MNuC*2^X(-5B;u4zw-4cknShy?Re+?SctUF;oKdYBQn7#T#!1rnrEz~IJ@wLMg+NV$#46Po{!py%+XV}T`aLGfBGVDIB3e~0gN#n`{hHNR3Gjh!O>^IEHtnmRFjHJ2tx#7&LKuK!StmTi3vnr?c=w4}L-*&}MN8?q!y2#T;`yTGVNV4fQ?9eJJ)L<-M-*NLwt^(kq?mDesqA*MK-Ho(N^8Y_9Ovj5|Gz$M4YCOWY;o(r%W;>@NNusdPs*eymm%{`B={KCi-6O^+DdyyBof7t4i98(!Vd!T^-NXF5^T?ejp;{nBWJ!Ay#~)?mnXfO8?~*(cezoM70cM?4{Uj;ss~}-{H}U+k){7fX=aqb5M4_96Qj~eu$|*|HFtIv5!$$I-GQYYiZkX=nW*n~t?3yoyC+HN(*qCxdqNYaM*ewaB6hSOIKV>(BC&CtiXp0dwzz8r~S`3`9f>#8=jRMz}1Xa+_k`oT=rnW2S${M6OhQ;csW@7@}k*&gwe92kcg?jX)3&|Q58;5YRz^2^jBcsR{fMt@eqREOU;QNRbN*|00C_Ec}(d*A7a$!X4h*8MU)^!&KQcExm0#^hupF#Rntk?3Zvl}7`%}&bG*&`E3$jNtW$C(}{SIo^ws819SNqgLIni}mDdN8Gn4l0g|2?b|I2fqbGjXP)&^)mrBIUwf>KFFIHxFISRJ0N!#)NGGo!a+!A5TYEqSo;3x*Bts9Q<$}>Hk6>2C-k4iM*sV`hueQye(r<a^q(B^6W=X}uvv9)SSo!kaUq)u`j)-yZ_}S5`!dbYkMCO`t;|rzZIXOXzdA?^A%1zU<Pd1@QJog=KW^?{Bm!>X_f7O~d72AFD54*ELI|R}*@pI7p@Ps0DbYg&VvM+9YdMkUUK%~`JZDl(qJM-p3JeA?Q9C@sgeRiLC+g*QJ>s&2I;l^LLw`6;L@fz>C%gu4id(~O@~$?#O+6dg?$W=uSD`S|VaFlEfuWcmkvJa$ZJQ-V<ic7)M<_4jTtiRjQSB-#BrMM&RJ{%LKpKZ#Amq1jR~$q&958vrSa5^4@6dW)D;QeCew4M;{rx2bKMgyGua01oq9IxivYqPjY>LJS!P<vAcp-RMwKwBD_;HV!ni%Mx9i3D7!HG^L{KY>aGLV*gM(bF1F!S*$2CO+vjJ5~1U_KFw<Y-D(Ye>7#Y5$8@9?&TQq_;LjU@>%G3SxeIH(x5@Lq|dB6Pq#usPZZIz${dAM@s6e5sQ`lwZ5hYwz!I4v<x09Hi~U{5}}M1<0xnwEGNVVaf1ofV90HrPEHtY&~H>v#{}9<2jlkH(9&fPYC<%yukYv9T0rGCa$+*O0QeB?(xv59=fM6zUt*{)sx*YyG!Q2+(UkjH1q6;8glnttvc_AVoTLT8B4>cHeYq~N55wt}3MC72_K1ThdRFoj^=^@|bhR*c=|w^g?SfoPQhRC%0nN+B9*MW-KsQP-ISYvw%&a#to3S;y6?XGDtMjmX>s0_{3ZuSJ!9mks<My$B$RtdKco8U6<~@?&kp3iItYsaawT@`TRoNVi;0|Iy@l*$4NvnA);~NUvQZHq@rO?m74pqZc``dBDhr>d#ZnSpr*(riz)Uj4w{<IT<cE%YCWe_D#(@)E_&VW6(3ZZ5ChR}3LxA9;1rd6;p1i8vGrxF1|t57J4xSO<S{CI66fejDh#83HB8_xkP`B@N4%0o~rsK&slb^sfD%}a=otcShEauQ6!?G5lGF6Yr4Mx(|(rtw*189fJ<Y1Sqi&;5YLt|Kxi{+06{bE{kTEt|=Xr2132PD(<0C7_-&c53Kk=MJEWrPUHzfhAO|_ARBeIT>^OS69ufC{aiSP|7DVK-FI%eSvMQ1s4;|>k_Ji;bA`JN_hntP%(qmK`i+Iuk5o*y&v#0|2N8+q-+-dsn+bPnNq1ZHZGRd(2N%=${0W}5Uk8d5x9VPpwg>OxNvsCT2FLD6NuqW-8DHNWTnGp3(H`@BvgihA<Ss#)|fcQhJ5h>3#Pau@+p@)Bv}{*SaYINm}@dAFR|)`1eziY{;GdXBv4(^AVhyDEPNAQZ%v*D`lD5Lt!IojXsA*r3qZt{Q|F-De0OM(m{zyCo2FKGZ622pdK9u_gIdJKOMKfPL9?&B2qH?KZJa!f%4a0nuk3#)@r>WxXGZ9r(o3*YRy-VCIUf?C)YZJs6e5(voutFo0m;|SUQBF+(*C6}*nzaE3UOXt2QoxVzxiQ$bY@05b_@QJ#7TfHFHP5C&==_@@t)F{xnMM5q$6l5w+Bwe16At@#ZRz-H$S|0zB^no2|#8a$wLOkE`VIj{_Aw!15$=O!S+sN346%}%|r#cW^QXULAd&J!806^fz-~%rc~t<jDm?8Q~~`t!a9O&SZ8)6{-ASlBg*KDvjGX@cRK3<xoxbt!=BlAz~*aIwcPHZRMac1TnF|XmFkM^_?y(|>vrx3F-X|sZ6&6_OI+p~{_0&jOyX6^m*0_NJbgaE2dNqpwH;KeOu^N9u+t-VQo3~-Q*m1ky|rV@LYW@$YBR_(>?$MHA`j^LU`5cheI4ZnyQ@a7O;J;1oViv7EQB{=gq@CpqGE$S6v#rpRqhfX<iCT_Y*5|YZY}1FA50D@tY6oSnlINh@=bz<HhlIa47O1}^L<1#rYnzWH+xZuX^hciM$f6bVeaV33UN#Pr&Msv#ZA80RG`2*re?f_^Z`zu<ycSf8T_p497K`&2Lqx{&Y16JJ*LhS(3Dd>(hUXXaZO7yuJphf=Tx+JZhvS;(&BNg4b?4ehGSq2JVceY#ELw?WfN(-0r4GKYV))41cWcpj#%$kE^>-KAoa`*nbVE`SUgPtA3Nxf$|7D1q(uNU1g+pbAir)N+%#p|W?DswuDWHH%V_G#sAmn(?Z`W6poDLf^vF9qzZXm<BrPWyo;;aNZS;-|lcRq+>T)qFU;jOHp(cT(6ov;Hixx-KWU)KOVXw!`N%~AeF(jVp!>W0S<(EMW4XprpF?eQq8qOy-gr3G&&>aLx*Pt!H6VK0b8_ti>GDK9FO~-0#xn5jHx5?N?e%Z$;y9g|x>A`1_({E4?N`riGdR!D4|8u3{tvYx@-Q<vS!^|@EQ#c(K=NaLLNSAxy!RmhZ#8_~_9)r(<41cJekhej2493G2P2!UN$Y_5)i?#(+i}Ek-bj%f5+Bg6OUu2-7t>#9XLP%p@T4{b)u}l|w{~qnexxr^64t<VBQ$j{M8>Z0wV96=Ot1RrIdEu!VuKP#hUBZ2TnQt#HEHf3Qvdg~!55f5I>MvZ_LFs1&nRQv!m0GqlNVY`@If_j>cKi74m4)V9t$8|_)n0}v?_M_7ah%eX)#BN&@X@UCus<u>m_hXdB7IDus@tdfptorjIxZLGs~K);NJUW~G0nSFBr|RC%$~jz-5UjeH_Uf$@`~_V4T{LGY(DAXYxN)lJTF^!53PnZ>Hv-c&NL~)omk18G8IW;V>Z`B<yQtn?zV|2648AiC7A+?G?m5_bewl%ox2A}umVvU%51>8ii5vGxTLr>nK0xPKK@!#)FiG72RTzAM!##ah11w3+jv}%xr^~j@F~COJQr&C_Ujw}F2(t;NLv4=I$|*;y+S3}0ghAK$05Zy6C<PhtZO%6e_58Ivm$K>@##gxiq|$5_MBs!H3sv~)r)S{%tRb{ACklXUE=zpaL+5c_N_GrSS@AP%#|AjRDsr?J<_NIoS@y9;qZeSO&+atUbO?c75w{|VcnGlqM@F#SNFB>56_3eaS?h&jLgKNWA1NUe0%-yXZCo6vGr3lWs69r343!=Ii^yZ-uQ^>su3vFZjXLwVP6KISETrz)no8cK!3n)AT8lGCt<?~<tn4j8?!h{WG9++mRLmE>>{O*77%eU13x-!TzK*;C|O6KZFB86#CQ|;MMEsUK_xSP^HU@~sS)=)e5&e+B?EwR0zP;OYvDAN*8mGy<6>*r6fa@r%FyM)J0jT@Q^1zH;lexhtUd0uF9bVmCZh|V)AC}D`<g+OUNVe{wBuv*SQOg^FrW>C*+P_%+xzM_;ETv`q_U1O6WLwPq6~qs)<leKbB_|)cdh^eG_wpbV^81xH-(mT5Xh;}lEVy}Z`zacRrGd9<UTYyJ~O8AIv6zcaC~)2E29}{uf=-DO*!oJiZAPx-w|_mZr<*u$rgIgN6LDFOt864PMe`A=o@bsKe9J7#oUKNSmT_iYo6gJZ0ev`*?71*2Zj_@6Sc0h0>-a1(GesW1w!kfXh+mOQITAxav^iTOd+31A7O|geomJ%H?)hmouC`)hupVdEm32{6J4mJ6IGb2kE1pq+k)a6DJLA71A#|H27^#kbbC9$^f3>C_E!#|!3zx=<%kd(VKKB^uBoZa{t&xVYzr$|nrpY{&b3V`X^GvTN$<Fru>y!76zD{?8ci42x71d<_AxE;4)~xOeZM6;6SuRL?|JQ`N=VI_oTnK*rXWNB<#@p=sZo@DMvTMojADbl1#t8LY>4n>z+OdI@*B4uwJ!V&QsaT2635QpSP)KB1L#b{JxL;ntd)BIf!dF|5Q-#H{*Y;yT_XA}qG9`z>j1I!XFR6D229(B_6POm8Nf?nJ`<JH1pO%NS1<ej;v|1WVpL$N2x)<59l?=8N7b4WJgU$c_%sy_o74y@4SIL|Pm*{1m}>I>Xn3CApuY7tL2!}}w-ZQQT2wyGHKywe@5}=&(Oo2%a*2EEsFB$oZasI;j#Q7!WvRHGY!sEJ00r|Y^Y!;YNhqFuzD`nubt0IHIbAlI!TX^p%FQ%zZl)7_o_Brr3yR65)I6YaMKq2%B2L#f1P<CZhuyqxbi0=0gbEd?tG-2MeQDt%MviUH-AOr9*!w>7ga)d%X;R@WHAmPp5~am~rHn?Y2B;RqzMu+e{gb;dfYl2>`;V=m>nUH8>%pXwMk$%)%Zu`~$_EfB9`d?6IPzG=hR&HO<Sy{#eQ29iPJAAo4oa6Sq!9U7@<GvI&EP**#Fm~_G0sT!dh6ayWo5=c|3@5rGeSH3i@J9K>KgjA@BBQYS<78Wk{g;fCaU#<L?9U+?@CpkCiSCcz~-}9VII*qF=NPZ)FE$5vDHK^cTX`%da_P4O|53P`z0(IB{2O2+Oam=mm8iE5!KI=oR9N__39=?;dEQBI{KM)Fkw?WycO0O?@-4^@&e7p-A{uWKt^eY@J7#qssB&RuNMHl7%E3-DJc#@P|$5a76W*zSB>qwp4%;ju5C~hGEXSY;E{+FX85zskKsL>ruW*5@cSPT%o$RM$ixBW=**E>iGzq+q~sFFw2a@N;YRFHvBuGXT_4+!4Tv_*PvkZ^@ocCq#s~>HezHBqdHCAcle7-ArcTPqUS=|<Z;;OgfqYqB`>_U>76Qm_F2xfflN&z_=W?Z-e-wNE-zZG13&NpbsBt<w#G)z7zrkG3va{v1q_r?I2DO*%G@s9S>KP;KrNn=9lmB_oC(G@cXWrSPIjva6;z5i`E9RXDt}z2}quXJlQ}zh)WMRrkvTLaS>yTed&XRw00>qfYbjP7o1=B=wH>(ApfGC9q<_3!r;}=Z02#rD3Tj0YMe|m8Gesq#G!%yAg=Fq}iZ;ljS=kUFIaV2X+?8dk&_$Cw}k{~cN!-+NF$~h{QaZn*}1mGuRO0)P^gvEiQv-q!N0L$-dQThpxm4|C6GA;k7H0e_C*!&1LcW347f;P0QKksx6A#ichf7fU>6h#T)ay2aTp|WXy?$@vIU|$9!QA_};PiPH(UxC%KXtktAJoJ&h1b#~3(OWa8KCjZ7BKaBgHUO?2b;M~*a3ub!zPR)Qacv^f!Kh2^IFIr@+w;s=_yUc-tnTU-qW&R!0Vl|&^2`CJvM$5PESk-<6ltQ?#Ts4-Mlx6HU&q@5X&d7g^f3YG-(?uHGgP^RP!?x#cB`glot}TN5ndVhX1)P-u4X9;|7>ybf4)4Q3(O@a<K1*V6LZ~rnAbKna#Z;jt=b{*`lT%|_=So>kSok;`cBR#Ekg`%GoXI}p^l!FFXkYTC-SCYB)gSi<-Ae)e0(^6!WAoi79M8R{U`uWQpeP~f;K&h`73c79=KxKk(!>}n<iRaW7r>pJg5Zk0v-H58uf$;ZP*0{u&-b8>kLLOGc*U=)n4Ren?2O#e$~=Xz;etP<JDC{b@y7Oskx+%reV6*t)o_0=<-1~1qsA96g37Tc63!|h+yzat|c7nYaB(s?(|af@XDtvM$6Kw$4Wp5p()dVr#eEL7H_OQ*ljRaad*L~F>})9VIukZdN(ShJ@~|wpO?c-%zi?k%|Z@{w~SwdkAGgebqpPtX74R0P~Z>+(!q8geKL9SB!*OWw$oGj%6wCvFtaPJB9bQ7qp6a}I+}G-R*%C1TFe=EBDJFeomt#=wIDgs!A3STbHeijVVX07F?6=uatUZ2(Br|C1kMab`02#v+99B1wf8q3qsb5Aqqz^2|2vB1iNt}{0^XikB$$Yu_#XQKnK{nvz6;%!Ddc-y`|$7vloJofYmY8$mjS9Ig)6yFR~D7$`3RNW2=SWtgk*q<X!cuFhF=8$Q&~x%=EGs6uH_*Ebb3X^Z0Cxh@h2j{B3C?al+G2mI1SLFw&cALgVRW@@@HZ5|53je0&#XCAddFnqT{rn%|gH+$xV$$Ex9!Zs)Hsd4?t~5y4t+h(r1d163Ye}o7wg^y~F)Gi)m4%t|2xSHYADPjyks-UEoAJUnSnrM&<0eMa2@#At8zWxbF!^liF=C5JPI^K8a{FkoDb_w(HA65F#<&(pY#fKi)>dRl1NLNMk7>*|5y_(0!igK8jkQOEv<it4gAUZr)S_1_>xe#vk5<Ufl#S9Xd}^n=&4&_s@?`*OT7#rylYZ$|9{Nv)GcxY-=KXw}ncavR?+rCI6QbPRTgbA?zPL<RsLukC)ZCyis{r_hI$)LqNxUgMeS>EAXz2nfXS8HOm?#5KOeq^vvezDVv~bzD)$aT!E;TNqM0|=Fu^EMJNy_i~i+{wI$6vq4w9?SV6ryA5oEXC>zsA+^d;kmw_-{0_ALqW02nft;Av=o54yWI-;@4f&~Cx3R237F}`6WNKPm|hK9N@)`bRfz7tqEB7sak9m71zIH#=L;~C3O4XYlDjU7D_K+!>!MgICFCA5ygJ&NaWLI(d&l#D9KYM?Aw7ZiNX;UPUVT``9x5%H>wOIZ8D&d&`@XF4b`3m?db^=csBawxnhsajw1V~Hvrzd>oxgxf>Gy6@mUg3m41z0UZVkM_m-XDB*Rm+KrLt%o3EnGFCI+pP|sUAwWWsi|lrzz0{6RSFtQ8p$)-ZAQJ4a+3aILmQ5*&<6VOm%23}GUJj=ZkD?S?80ZTic|v7a(kn#pt_-EV~Ge8+%r>^!7N+f<~le%!=mJ)BX?N}K>$70<WVg$Mpr87KbC@}|NaSrS)?IT23GRmpl|!u(a{_IL4hv_Z-p7%>i`4o2Gv%;ori4`5}L9FYw6(@q6$I9QlcMt_=FVx!z@J#=lOC3OHUlkN-qpAhus3b;aWs6a|crjg{g_uu!(p{293FhruTO+n`;J#t1g%_4j$ksCv?t)`T1Z&KNxWgEwiIIg{KD-M!<=PE*!Ck^SDU|Qt6Ql=B{#?5QR|1Sb*{}yodfqK!BsD8!A3QS2o~6`*YV2&u4CM<QAk!h&aHa<U{me3_k0jYn1bf4Dx~~yB})XYcuU%jw1_qh^6&XQ9|Vd?$83Xv5ItkQqQ>^h)F=i09G`A#K?!^IOk{yk3T9oxq4=_;;+A!h>c?j?Wwcrc6NU(1`59og!|ixXzxsi%fqvvamrZP)o+35aC}6Uo^zjVkhzJ9i-lxb7-V5}I9;9^+zY@n6nOSIFboGQP3xo+69Cr@?Fsg%vA+v;=r%jpK;o)n1!Q>P-335nR>cd!H7@Hv_kg7jlyb`-ZZZ}6!{ly)JL-ML*X0IFi&f6T29Z{WSu$`?X={L&)>Q;Kqxte<Qy7!)*$X)AvekQWQ|$&IVIV*tD)a1emnN8{=-4l$-ZU==z(n=Ihd~-obl|vOwajlSl=E7^?DCD+$n^L-u!=D4Y;jBs^SU)N2|8V{X3^!8=Zo&64|i3OZ$1O-&e5z&c~ajP2V+oq)$)g7(83Tt*+7X6r9F*nkg|DewoPII&o;kt<Rv1L8z4iEj~_y<g+%eu&X{iDdK*M(J%~XB#$maU%FH4?Vf!um5(=J-eYPrN`zcmZl2^WpO~!ZVBs<Hmd;R8n;kc{NlFO5k^MK9yl=dArKkzbI8|B=^Tb#0Ecdi2*D};xf%M8597z+}o4Poli#2;N6<Tu?-NTmgp&H@DL@j`57IwXlCx9~Pa?h*13V+911?kHO{qd%C|3s2UweCzT|4o`V#!Q`~pod6fLwe6`nKQHcU5I>O;A2fpc_Cqm<K9Dc&i{2Hi78yyT=VZl|X}Agl&nr3~_RZo!KA4}@s2$>!(5<smcyGZNm@N@N0fEon>3QJ~<gm8ge)M<412(cUaXN;Xsn){Oy5G3Z$XgMV<d_T{ZRpsW85$B31fSQ7ytSC?%kN5@&?ID(7PX%Ez*H-0R}j#8r|_K2cRjBwo>d=85>W|!u!fpwO1v`d*@1)gYq`<+2#1qwWH|7zWW9x&Izu(Ubtr0_8@3aVYI-XA`cloEJlQf>8W9RPC6Y4!RQpgZgfaqQRPY?f24RqJxoH`8Ae1oWh$kOR-qLWz2UFH7O9RA9m)V8`b3jqC0m5^O=0Zm0VWLHg!vXp5jevy(xG{d+<(#mH;yEJwfaIHbA|P<<G!FyI-H5~NKRuUw_GmIgjWw^P6Sz<y7&X;Hr1CMUbC>@xFaFz@5)MAaJTSNvdrjo(Pp<nv@f?h2+oPi_pdd@9mI?<!3cJ>;9mptlJ}{9G`u7^QRgi_wvzsdSBTvwp<TE=+KT_IjIE=55BzEP_Jp*}2yR+Qa5BXyMGear>*ttRgXA9BIbOMW`_vi-JPaTl%c|e%_1ETlM+#bD%;$T!M_ZAH_+feK^Os#aGDXMsvb<Rv0O(#(gL5cQe?*>h|8n<J$k-7tq2gxw)O}&Pe41r8_8;(U>P_c^;yz}>fO{9dRrwRowS3=wzm>cB^0kK6>gD#d-aCg%zuauk^eKttV>z!*edP*Hye6D>W)jJ|MhqOdB|C1g2$|=stHfH*GIov0Lm23Z+1j44&6886GkX-8vAu&5D^_c-@k+GHKiBDcJH=j4-Lt9)CI7Tbnrc&3Oyx+ruV&Bh}0)%&-6hpvn*ku@!`%7=Au;X`<LVi}#IFfMQH>p$&)Y+!bWn=!|gCoa-GC?foq&l!d(43Nj&1{Rit#=uqym90dad@iVVq@ade8{1?6m)QEud28AbjPQmBG~j}p}2FPFR!FB&3!nPH1SN)NA7s|JSXU7l^{N@6BkwcV#7lU1n1XBZ|PkbZ)0O?zdB1TftF{uxfC}b{K`!^JPLgXhr?e%ay|7@NcufFASdm70PYw)jOyzcS2b>=+XLW^P%2VLh82|6H0}j9N2>R&UwLQ>J-T)85p&mgT(8GM(XaMI@cEHHVi0_}%c7FpRq=zZ(%C*VVBNukH;%*cKt0szE3$koslyPci_B;1pAIIB<GgL1voG=ltHZ2v4XR|@1RP%e%1QjhX_4zZZdHH~PKqG@#Pxqx{}agLH$FCrSZ=(;k=c((JOPt3nsVmRE}zmVwy!%>Y$lzaI|%>Uu=bGI*?zAR*0-RCh)8zk-zU%)FVN1j#-hjAu=(3I0~}73qVXV$4c5~2HInZZ%rLyv#ZSD|ZvD57v(SI7_?jnxIg;QYFz0aYmznbV#3iJ60H#W%tZa|QeZAzPs7V8n=<jVIZspfiJvE{N9jRIeJj`f{{-fIBe)WUR<IhGXmfXpR(E@Wql(4Yx>&Py$P<I#jnoBb%&9`kZ80tKhj!n=YDbORxDiABqA<+kN&;kJm5lDG1^-)qRe#}YpuK~;g6;?)p{}hBu8bMPb#>W3zbWezl>{U>0-qg2I3Bq>~R^wX%i6VY*lA$SMOseTbRN9kRh#c;ZMjsbb8gGk0H8vQMXRu1qT@1yV^6hvx#O#u2Omf;^Y0?=rao5i4{vqfF_Eb_cste59!OmB|M3em|yipUp6vM+n$Y%mwlMco*Je0?AvEmtt-@DZ|iLGahQvt3lbcoCybaw%2FhAiInXK7bDtAB@!4py0ebu>pC_7dGH0nwI^M9@y`9*0p4H5}Ba_tyQBDQ>*rN#l_4>P5Y!jFtZC|2|);%^+JmWhvt%NC(R620t6=olxO0br)07qEUXv~FSLzo9<8b7C0$TZ~V#(-0LmA$pZ*yb?x~%goZNcZCiph6%EE9+>LN3b{v>p2>oOxCWlb_imAV#;gU)PK~>&XfF@N$l~^Kr}6}nOl->UD6#`RuYQC`FWE7<S7pfyjy?DMNL0#ZA!|$L=z*DilRt-W;wq$-&mxmu*3~Hj+_orcZJ?ywF~G)_<~!-ZBK~MgHLDW8W?%M6&i;Q@l5?;?Av<EVmI)?r1=)ZLUe7t6B!Mp<sdi~)mF6gg2BVT^7AQ-WseP^jLyI%*j4x>HggvvpRNt}XV}OqN;9B+=7N;m|#BSup0N}w2Yfpf>4M|)4OdFB7nGLJhDCS~@7!eY}?ow-S?38&2EL=#Vj*+Pa0cv@NR%**hP4X!@uv{Fl8N0UBeT|qEhw5FYo?yR2)2@cQXvq?3bMZ{~PNxc^0X-Q;==6KPh5c1xE@15Lpz0W9l!h))_l4B`PqAIA$VG>*2WrWKF%w$Nus?*5pG|l+>Vd9D&syCPZ^ztm0E{bPzba6uZGtBdaMJf9`k@6m=p(QZR9?@nNrT_gGxBpDh$<%((KTr9;;!X;mE~4OH(W;BxSR|zAd>^?5q-?t5LoCgn0eJ_V%R5EaDN4zzeJ7AC%1L>S>ME!{;<p<h{%HXUWpqlIsq(Z$#wY|bdT@RMeL08DM_RD+JnV;(d79=As}I?B=}5*8yMsVz-lU=R<YSjf^PMUw){g~$4Ts(0MJAmrbTnt;t2Act$n-Gz;{4AOz^PV4bbIciRpRkn)yvhyPJmJYW>+mZTb@PD4I~BF<MNcE_&=_3*LdxM=|+vg0q(M8+z)_Z79O{Y2_6g!Zhxm;A7sYtuMZE^!MywbOYt@KiZ2ckr3uHsthJJ)ckiQ{BqUcwes<&Cg?=o2lO_nZi{yNAGc-ncC~DwF&Tg2&T9#C!bmOY-%@vvVpg<jGS%twc0)+Jndq0FasHXe$-L;jG_Y$@#JO7$J=O;U`!+nxrn915B`tR>@=G$ouAh&Jvu3Y?Xgw<XT9K}<M97J7dT%;37mWJ^jN6-#F-i27MSQynGWTf;(-a1dhA4gu^!}~i`7{;~XxMO$CIP4*%nfv;-`U2LgVzaq`Td}RfoY;_&s~yz-+ze7LZ#%TR|{LfS)U?j4kk&#*MY|wRNUt((rE&5x}1g^5d>&-0B+O{#IY5H)R6TT!tz6FMV26+MN9|(iApYGLp5NTq0Ysj4yFEihE@9^XzDp<BmxOW17_tj2zx%F`+3yMhiu2WW>@p(RUUbkd;;B!Ta_pAWj3D$w|eO8EQ!4G4~PY-OjipJ2&3rvBzKYuEl64EE5Wb6BumQOPB!czP?u5q#9si<zF}@e%|PSh9<?8c0FYRL6Ge<uT$PqUvtGFMO_>|OEMhrCO<qJ~SbMl;w;P!PabI(BO-+txo2h!879^>-Dn5Mgvqbw1IY|yiN)zElwS^4Kar#kul<Tt~<R*SQxZOIT8ekGlNQ75Rt+~iIby3W9&fPbXk<O;4scg+hFEZ>ghCL^FiG2t@#Iud0cWwWSST?`0Su2NkWd#gB|M#3K(ueXqh#vQevSAz(CscbOTzTkCt18w`o3OTJ3b}k|yM_jDXLH=UpYk`i5ZwaSr9??Xy+vZ`Dl7d-CX5grhc`hq?-Mfu#sZ}Cof2btiRlUJ+Y-}8P)8X8;&-hMRXpGK?G5DaC}>(8P0T5Y@nP37HBrNOQZ8zw3;W_<h`xg7Lsb-pLA{txb(4}SKw7L9aMQ35bd#QNgjynPJ)(xv>M%Rx@{bTHxd)0wuUH_YfF>${NNfp*v8Q%$d8F9#Z;<S>3GJz(TW*6IvR5^28y*xZBTP3*?L{bNL;z$E$^le-!pk6b+&)4pJkib_TuEl-Z<5B;0F2^lL%~V+Yb0b6)itH@Mq<D+YNYkk-OkIkZ%Ok)Sp3?M!KaR4i>c~}Zu|jp)ptHsdUcnk_>9N1CE;&Wj(TC_f{3_Eo_-ejf!urXAw3iuY!f=v<~;bWb(22WT$22-helH#FOhpcdp2kZ3*#%J@qhRk5;Q+Ekf?oTlIH0&@WG-{?Pea+9waTcDFKbBb7$5LcHcoWEavdR^brvCLxXQNBtF$EIvX~KQRCY)81SDQ)-EwIosj6qo1zZMc+U8vdT9nVeqmbJCp9lXq-QTmNJ1cIH0fT`hry1r2XZmQqBQ81YBaahTETQT(S+JOl1!jCCq{-FT>u!w8*~xqY4ZLQml*n1Igq`D_bV2lWG0s5^!U8|`u}r@B7z~WtZHM;Vu~?>-sWgz#i?`dk>5?u-Ns>%`H{@TC_p1Z?;|jBb;BNzq|Ae%Dh(DEVX+ljQ|W9Zj^JGi7B&lhtyFV979y8vJ(1Po^Qrt7?)u`}N5)`$Be}eA*2+W!5<R1-7jy)5Aw@6k_ICm`8gyEG$?^z4MBUI)<XS>Q)RoZIWNIX}qKAvdh`JI%P}K^i0P&S}xT=_umPuU8#Okb15>H%PL=`3SU3ys(;aC+Q?IC@-ej^cBKnQ3*YIjo>P@p}v<ni;dq622?#P`=&(=5Ezoq8ahpH{8hly4~Xmkd<azk;YBU$>fID*CPhd4S2@P7)mVK`OsfIN3c+Lr_<wiY&x1`MxXJT%$NaW^%bjW;S7{+(dwbNj<+(60nWu#CaN2IqH5|4?3@DcqLb@=g5E7L)67nGSi*5gqHS&kAOzSS`<<!8M;Sfxq_N6%Tga0aWQ3To}(l+7-u4JEs@}XB6MEfqUBDBm#BcBO)zq$Zg_rJO9G-(2=hs(74I^FW1?V~!BM*k1`}1fZS<%kC_)!5K7M9?RxSeg|Aoh(h{ajBjMNpc=o`n%W|hNvN$z%<rN3Ia-bu{e9B{K0At=<k%CF;~@5FS^jknU6ySa=}fxKFVl4LFojLBK4Vwqao_)!;M*u~#a4>j!l_&#~k8$d}Pp4&)KTw0<}In#29Yf)S%8)3^8jf0U{k$l$=LnIs^&#(>(C=wwCZo<B$^JaG>9(O`%A36HmLzK?Uo*G|$QB_K{cD|T@<YpNolJtx*_rt}#yV=^613ddIQgx8X>+Bb^wfWJsTg_%^tYwGNQHimiI#5fjqiRLTk5EW$y&ag2j+&-(OjH!EEVGoOcjo7<b|E@DH}(V2O|4^}vhE``os{OUUw8vseyo!T^+|LfK#VXTw9<X-TOI`5nyA-XUjZcC00(+UU5euWku!AcZ2pA{unX1ITQZE3ZGljN894mp{!(#d0Wx#^=C$>oyYbi>C6y7XPni?zp!``UbByPiWYSenEJ|T;#4To87$zJ$#GIpo2$134OLL>w$F+M8X!Icwfl2ErEBa7JKR`6)UTlV<58@KbS;vCmxaKer9MT3WY-qsq%YYxG--|m-t>}XeKvOecaOOyJ_+Ye<K_~KNTRL}IKokTbP`T1d20c&|N?=s)5-afHRRar9g||MLvzXcV{5Oq;5e{rk644Y9fc8vXpn4#^C)}>@HvDZ$#n58OAl#s;u?l{S+-9t(jXpK`*5Yk-qLq7$39GX}HNr*Z1B8_d!t<c8Tk1hJVB;0VW??S`Xk2-r*-Cv(=2{92|5;+jG`A5vRPre61JLx2Kf3A-&mJb@j7E;sx~8WtXQ3eB8d)~snE)Oe)v^BAPRqs&@<*&$)#30dR(L$d>>stY)LS)CujOa`qTi8X4uCkv<bT<ISv{Cx84zW7xp*xynv0xxi9C0bmjaq}8!wqQMpuQ43r52K)P>HU<1xp7_&bJ><XhwtuHSx)V{osN!fgJUSoupy>f*F*13N0a$&Fj)%X@4fo@9nrsX-BrSf7*~{3<)W0Gj*D4BL*hA)f_^9Tv5@y^6sJ(&9oSp+^IWS`;U=NOwa)39^D$MNKfHI<h&(GIgQ?l7U?g%Y0NYI9&I(!JH6%;g<*W+n%AsgfZw}zR}}5=cT`8o72DaJXy?Ch)h!zCg9R%o~7~}m&&S)Y)<ZBxDrb*O!W<@8bU-q*d{buSST#LitB3gJU2B^`c9x7oWSgo(q(=d;?`sYOBsNmAIl?SUbcoZ%>Cn9MoE=>J;rAG4fFSrg~=aIS6*ZLReeRyN#MkZl|iRvMP=hD4!a+MY0@hLi)$Tn-|fCH_3|flK7;>H7Py5SFOdxm-jn~Ag>x34+ZEG$Z2X5lT7F45WA#SKbZZAR$IDThRv&^KIGDR59!5Ol0*ws`uz>trsIkCRtikOOZ{5%cL6N8y8RP2R7<7Z|Qx)d<c<s#7mvJ#<rQHQ!K+yiHG*s4Y)r9VY;;vZlDxz|_%lOaNbcf5zC&_=d9OV0K!;KO*h>#KZEEhp5aHKuTIk>!m`}}a}a^+RCRPe#pf*0u+HOvM2uq!MYr0FMI#t8UcAhll0&s?x;TyE-o;xa~ig!Re2UnZ@yHLjv$>oRGh6n;r=BEKL>0c2cxc_ScmDT1M8nfGdLv;B>mAQ)Makw6J&Y=~sG4&i((xyOg{a8C$Ufwmms<*zN}**%`dn&&^xo?T0}v^dIWeA6T9*`Y-6aSZ4VYmWyK3F)fGlBa9H%)yin3y_WjCe;49qjQT*a?W^{a)6ZVDT4f?PPCMt?v#*TTl*I^l+4=6O&oligg$5Ger}~{&S!(KI|Z<eQ}{0;*ipKS!lp@#gHrh$5x}t}Sf>p}+LF%8COyq`CSl18me?ABjE{d54bJ;HowHhQ`pz*xAb~|N(5-qvyd3kU`09td(Q(t_GIV*J3Vq~HH`$VFehDbV#)Jf=^pl&m-h%pi9DT8#^i|wQ1y(*eVwM^CC@FZrUgoPnq$)fCQb8F(r?w=zp@`K9_L%4%ivK4HdFe4{!R5ZmPQnhcO++eU6tO4(DFTpS=)I1hO*bi;n09GhR3mr-7e=RYedh0=e<<pPk?2$^O}(PE@i@qFQu}5!M{=ekLub?3Zw&(pr!@j;=iE_|^mDp;C?Vv9$dvxV1#~mVHiYP198YW*4?$mO4Z9j3PzUl5O5I!dK|=Bt<>LlV0av{}tu%x$`Fs>Cyz<WCeeSD>eF92R@CRwBrQjtuqs_45H=+~5y|k?LxCXSr4XL^?xf=M*fBv4$eSZq<KS1TSBML|^J^ZSwi?l(JFc7ueTTY-8z)}l^<R+SOAl&<?(Lv@Hbd$m)rrC&F(+|zEs$UIy0PRtP{l^8!wfn{{B`h)(TY{2?$Ar)74ARpoktX;F49RX>(b0>)moOWKL<u1e7}&ao>Sr66GYMqa34qYJcN!o0k6->aX3F3j;g0$lKsKD`!jw9Hb&8fPtY1+GD+qeT05~4MpCmsE^hPH0$5lD^e4WZM>TPRPXW4@?1<{Zyt^AQeYN8e>pc>MY9F-hJZort+dc>g&y7Jo&i;|?we42o)+-&2cL1D`6^)ZRwBDA+}E*q}ZJBpA31R@vR2&xw60Wus`&!Aq54bRh&1|OZM_L3OJ;8u?BpzgZ;>47XY>prGS@Ai2T2s=Wc1DF1`jwlbN#XVn)#k1tgR&=7O_5Ram+QT3w{QEpxKHL`OQd;s}x3fu6-mtMS3$MmIP@=5p@rf)FBUpSRyOkvQ5d_%|m|=bAvV@IL5K<ei5mPBAJNCcioGRTLn?#voh^>C0;al7#7hx2Z#b2QSeeo)1fyUttAaPx2ruFmj3=T%d--vh;=7LdBd;gevycI0>1YT9-KIxG^-Vg)s6Lx~nb}CO_Y=Z^dL*!lOmWUc5VnCk)^yGa;$^$5Z{Ai>0t$TY?L>mU`t)Y0InsiLTsmbz1{5*Jb^B1G6*~TQ<LQ6>ajjZfbp;}5a0KaRR0KGo%+Hn?2AfNg%$aLMbO=a&kivrekh;~3Dq7?LFCuz<EeixId3d0;maRv<%K#Vb?R1mJ3kD32gN&6Tv(vY|_Xtt*SmxKgj<Eo>8Pf@oQUtE?7SmX-guT!pzvf*<pqoIDgL5A=-2A2v}A0$0M2PK9{k=fZq%G_c^Mu4UHQz6jls+yi;r8m+VtK-l}{nMFpbf5a&Oa;X1G4$cpAXuD!IO~?mlTY;M^dz%woX=#a`_Psv<20uer7>F~Zvs%Nuh#5PekLxeXR5jJuGhp3TG-udTCzTx&2NnfcC~xb%&$(Du`+6evdMyjgSr$kG%5uyNwde>iRr_1dtgyMI%Ng$Bnffy`96+1eQjT^;LeRS5oi=On4@rBJ(I-wmwxRkU4YlBHPbgCd8C&nm~4aYH4i=v+h5Y0Ws3!bqwKBnJgVZu2BH<@PHhSg0Y?Wl&b9Mtn-y1;4wXK2X8(QdQ^QpW_Vv&z4N?aT=w)n7;27=KKtxosR~Fl)peC(wN(^@7+{cMW;><t|{))8zZx7|IDJ4gi2F`d)G|)BnsTG`F@j!WbK)LMc@ZMQY1Y6C4jvP%zd?Sv4@xmir8&U3gRXTS$rM@gnRBlbyuNR&^-6rQ{vlO<P?uBMz^x{-FNgI<wZKuKPeaJ||9N6K;+D}K|=WL-SYI@$J@u8~rbN9T3iAFu;sV3=gV~@yy*JI(JIb8xA6uHd4{n{ZGeo3JJg$<aVe4*mpYjdT`n)M`m9+-{s*?A`f9yAAiWg!ZXoNYbE$iX{*#Tz9*$t~QAMTB|*=V=s@PYezaCXNgo7H>=ayOvGbY#eZ;;7Is9$aYi=;b^BUF?TZB4!Z}_nW+4t+tdiI-m6QkC|`C`Oe71CMT=W6<hA^Y)*JcG@MZ@Li1H0YcyFk6nY&sW(7rX8t}ZO+6^zvmD+u><c=^o!TtT_HV-nUZpFmCh(*EZJG3_zN^SlFn=K?8Pj_usSXh3Qhd6v#5y#_-x;Jmenw@1p>uwVQ$P!`v-H?bzkoIV|BMJ5&Hzga&A&WfKUaT&6Fn%g-`T97;FD96(A32Z~Pl=T*bR%)P7_RHBh$vjt$4i*w@@)}7yJL0pjGdbC}gCC6LeDPZ9+GDRRwy+6*E27o?RlihZFHMRK=v9>bIw%%NNbI`*a-`x{OI=P~kj7`4CKot4Pq5k~J3D4i<52;9P^ffbG=OQSA(qY)>zs5YyJ{SHMS0qUvabFmvo>#!8al(Uh1(eJt;9V#!`+i*g(o%>(g$<Q;KHA)*8N@2OmV<!I`ai#o_4gGM-6YbO>nBgg6Qv|?y(4mM-ZCN$3|Jx?p&OByx|%}{8jjwEs#6HsOY%QL)pG2{`g=BnYrKUmZci1$@D9s5_ZxT6qasieI5SDL*p@^J;^Pk%`y}LSe>6~?q<cfstl86XPMtVA$XT4FoPg<@#vfMha;iL7-d9eO^_xN^5MZr<I0V|KrmHk(}H?Wl?20PHBg<~`S+IUsY}iE*iL^THxZ2$;R-zloY1|f6$mLUxDV4%Xp2Oq_)?&d%Jq=XzFf*HJ-x5``D7PMN9_aj<V#+4WDqH~?!+48c?MACidyR~Wr7hJ*kR6?i0n>2sfyP2_$E+Nx3RL;pc)}n?d+&<MJqGsj$bNGyc#Nc6tL9{aiUY`kvf>x!9!7CA`B-FtBmzs==(YJ89)$081x7p&J=ke7$SsZABc@d(_}MKuq+H7@J)lm!6iFM)o73hHA>xwMXhpvGv|ouai6*IuXji+w+dd_dcY}DF0gm_3t9yl9KL81#bVaLr<MEr0nVjeJ-@^SiX=KQ#p5Be(Q3{@Ly!eeJgfSd@0HH0h;38qXCQ**AI+w^Zg}A2F;Q}}5bpX<U7no-6TF2a3XD}h<%{m*cFbtA3B;ZJb#{d2vy5J5rD%kHI1_3s+2TKLBOm6@Bj4W&S0Du1!Q1*ZWPg2(%%C;k{6SWstD3n$O7K}AYnY44>9XX^Aq(%>S&q=3GW3#BobUd(L3tZ=<|jOFBYNv7lPup9U|nM-{nZUX27D|~M~I|o#Z2xiInD89W5|&tO8e5**SR6p@>eqhEfNPfbe?Ldzw?^RPSi7rnB2NnBVpTaEXHA=qrO~+)H4mRtOUWTza?4w-m*-i*16Jz26#*xnTR4AG>Mi2L<z7uR4*rI(lfHD(qsl~iyFq$aC~DRmiHCjY886}AXf*(e4n{)jqvyTY-bH~ym0JAoF|Jt<V51*m#%4{r2Xsh1Pg#`_QcVS)`FYl?pW)DFTcsu{TGS!dt=5#B$(a}l!4_{6xJvmIE?dRb%kSm;iK7Y2NB`YLEfloHvzP6-yPTYp=dZ_!GzL29v18a)v2edZJWQKflcw-?cJAA$;MMR9MOR796z}^LRcdARl&~6yeB;=J^$rxGgXO%qDxZuBW%-R-^CrZBiCD^$q#4?It##RGJbq*z+uMDnQO*#S23o7I)gwuCCY~VM#>y20f=V>0{Hj5vIgj0UK9}V7&g#X96@8mwB_G_GTevz;eoahPJhdH6Ne+L6vUmlK{xyWLWkAn5+|UY3GG@mYm5p4jzxdjh6h!-Sbm@Lek?<h#KI0J^>c#^vCmU;oFl<Bcg{X_;C0CCa|Ail1cPmz6m`4<TN2n#k2k5>FpI(k4MFI;(Tbaj#(lG)!%9FRX+^`EZajiJR!!I%<t*qQCs>hgOB!hCeoza&dn6Ybps*ukBYz**6u?cvqy-OpVlozkfV+x*GIL!T#SadCWi!SEF(%(LaD|j|CHLRK{n~FUO~7kD#2g%IZR>jmw^GVUlOnG*<hXI(G^nM=oIObL6DU%+CF6~*?iMoeM@pWAu()R2D-L%0r2ct!@1jt1O(BeuxV)n|7nubBzRsEN4fvfsVg#Tx8bfVdHrEtGxx&C|@|VUnywVI|3)4x7IHqmdf*phF+*wH;(q4me$&bA*(?=l~{39w|0(3oCG1h_%A)M+%QRp?)B22N%^4ZB+(aSab@5^w<AdIG>z!IFK)6^!-`!C{%2r$?j29B?!ck}-Ka;x&urB2$xZBT9$?Kre$zHORA6CfuD1|k3<$}y;i83o#yBo>u8_p;tZq6qUrSa2E@Zi!?7emUqqhz#3X7z>fh?}v*za<vg)%`V(c88(D+f<GNU(D^cgCjk<|7n^TuK~KnNb%SG#Lkif|<`Kb!nqgQbLhOBP>VVNps;I3c+RRcefa&j=b7FOBUfzP^d#W->k>17Egj8Xllp+6Xf2|0Nt!*O32qKzKjj4nc^gLdrhToLj&`X?u*u?zH8wEbtE*j-(qVE~dB^kKS<T@Nnqt8J^q!;uR1s;n+=VQKTAV{3wVQvQ%hD0|B(I+d^e3i;7L}w5JxZ1_*g@<q`6MG8Qpow5S>wu~`df15{P&Xi{VDzq!01mtP>0g<js*~)#Tv3a*eycG}Ei5_z(?eF}Y+$c~dKkH?sa;f-vIDN@P$Q%P5(yyChZfGqqV~zujU4W&D_7JtwM@C>dX84*9+GuNh-Z|5%25UhD>6w_mstOhnmbo?+^nUXq7F>mh8l%|A+6;I1ps{{`U2-hfGgXA0kdl_A4(O0GjpgNtLV}NMt<0RdLo{jKSVxC61?sj+J91GxE#SMu{e*SJSvW5ULgh341?3pNOZOoLiM}$#kfpHdM?(C!w6dSCw06*HTd34DrQ6(q=4?|i9nNgS=%h}o!m$TL!4~{>TrEWOt2KKbNrxx@yZX<92|J*z#|254bq54ofh&`?)}(iwcYLa|98Caw>3>Y$<wsTsayi`TOCHLAwr~-GKo~V*)3D<vigJm1OHEl184+I1Y-obo3_-^oc*Ok5I?Yhy<CVCuth|q>;=z8d!#*Z;WLkrfy4|u!%mn%V?H6T&!+`qV1{u(1m>dC!lSOi32HOT=0`0KfUg;1;q*Jp%Tw=CW~GN4`;FSvM&uolb430QLyW}skU&r+B8r$P3`a&Dt(6+7_IlaSB86#+fuLd0SaTm|J-T@m-|c73^nYb%>SX|Y?mVsk`gNP@Zy)#3_m^)_!hOw+x99wF`6<1GQg>z!+<lfVpEK9l&7A}V9fo<$*}ua$d)Ijk35a;@W&GDQ#r}Hvu)_m2Fd6|34KiI>xjtWW{yD}w^QRh{Z?YzzbC$eQnkr$)-{jV$(Op8sfRC;7=IWd?xXXM$JkSvXBM}34VD2K@7K^EVXZGo7G#{G(K5aKOH%U#~o8_@gNg0wdH{2T)>etruu#c$d+EeD@L;hLqwhg(h9sl2~w^}X(^BjWMA#0JlSJgRW);vG*N5}E__T3wW+?!;@X1UFE?9w6vZKg$&in!S^y-F`z3G+tK5=To~n2AuRId{7xg_Cs2_2PY{+|yFGLR)#f>{fJfqpUa)SIo`;6C}0?<XP#i2mbgCTf8k_TBFBRRtt4md3K%JBia>L%<<J1ZOhBISFE?IeO{+CzON#M0w@wdV8lcTk&pvG3i#k`G#(%$DMSj;EtSXam{mKyb(HozZsx<{ZKF{Xf*Ne^=UzbLh8HRPfcXU&e>#h~@3`-|@1DcE8HvLGeKh(?<Smi2MB~&P)4OEO)2r6D{bq?;7Cl*^sS}dOV8aYa&y<8@h^g=xV=!X|#U8+pzZO;^Gg%2!?6~l^oY&oI-E6){3w$@PL~Ar+xDJkyz%aUj&YXMLaxHGOg5*EU%(E=>F5_LTEm&P+`x-AJ`n}%QXK`NB@@loseIWr>Gk%Oj^{lqvxtBTrZs(uxQ)@39t#JQNh%J}zXodbbPtE$Qnc>WG{Ml<g^Fat18^|Dp^{xpR)}ERbhrCv@_AuV5TdC%ngZOA=$y5urX$nj2ly~Q~WO@bfW+W)Z>?~esjyqg~0tdn?2Q&0L_PEt|-gWQ(lT=U!%#{V>)y7=urT#M3+GnQ&&TL;_kN4jH!`3s^eolEvo~eXP9u9KELo^16Xt0x3PjD24I+%xC)bY&TBJw1Pq9}@`(k^jSjX6pr#)5UmkOcDZG7SMqm1O{}49;Zt5~VmD1^NdJMM@t-Ri?YHW_lu_Os6^LTkg`6N<4uclX@_<tREdVpB-w1F!Exg05S?i6K5eNG9D&3ylYM<0*%ZMvmpl>6VuPLx=ZtNe(CplmI{jHIEHhDDSB#>pq7gyN)%tDQeN@?fTp-N)*?f|NL9*iTSW3q7%h-cKKZ-v(6;XQ)EJ@!N{%P}AIMs&*VZ^s!rKD{IKaS4lxk}(<r-$G^|qyCVKzz|d+y~eYK$`)GH5o-P06eV51DGKIyA1-H1Ix#14k5hJ$13KLritH+OwEmdm(W;<EJ*$?=xTTbG_K3D{phV?xVW1q71#b)Bo`vw{zBKFYWA8F6R&IfwTQicVW$8uBZh_ZROdI-p8*qZ}WegrFkpC`IhO{UQBC8y?Z%t?c1Hdia8vPwHJFfO3gg&P?PRz4tpC618ec31D_r3e41E3`kCh6Y&4wjbN!6t2d-}~z1DWr!#`h6>)U%RPrtvAp7Y#twbs+C7ISX;R%ct+FRrb+JnLd<bAD$tb>fchmFl6%=#0t!#$WwQ-BOI=Al1%xEr$u@IvVyAWBMHyFHbpg`!w~bJ&V_AHag>v^Y3CZ@9|mB`j_=Zw0Ltf_rCS%UF{VLS4wI^O?+zGWNxsJlkQI9;hF1sU8d9gZ$8fb9b&=&5l#v>@e&%}a6C`bY!Z&fM8=}ATfH~+R!p(ozfplgf!b{&43^RznB_vuJ?>eifkGgNgr2}74+)fPby8v&W;BMMZI|Xpn;JIfW+4)}>P32Km#{q=dC6{6e0oK<VBsc1G8~Dp9P)e=g!9hQ%XXPnQ@cx$Xaqm!yv?cUUsCwITsSaI@20?Z(Juep1mURflVhT|)Q>s}?L#`o8+4UV5o(}u!|UO@Y{YW-J>#K)BC_keacu20_wWjw3k?)e0u4v*+xeGkb;R9a@v@5KbmV1PmUQLb?6y_Oap|}Wg~SRjbUfO;o;zFqV{5GzHTE+7e?3p*E(^U&J=OZ>kHe|XqiGJLK7LQuHvHWY_T4Sf5JR!UlvykGC1sX<qG$`s9FcpIn#DgY1+5p9$s$`)<_UfJE^ac#X&=%l?K*a;BaSrCXpXQtO&r?gH|rZ?`qYk%{n0#erE$)w*f<ZkFGpVHSIhYtQOrxm7E~s8+-FO+SDW`@I#-vIpDuUo%=+K;v7>=nW}?Q9`^lf{fY(8n$%P_qv&a){lNyH1WbEN>uI4vZ10uEOF8`@Na;5HlG<$uH6wkrEHcqfnX_7*~gN1mOSjegP`G6y#4~4J|DL_3|W2~{)?nR`Nj-@QsjwZ-VQmGX65!{uINPCZ78A;}T)pqpl>gly_Y3}l^)N=lK#e!vH$p@RGQ4T%epaLCbEufI-^r&}HL0b<9f_F2H3ps+Gv=a$Bb=31q-@D63@}ZG7E!Dg=-W#_aiWJm?!so|H=*RO7`f-waG)_rU5)b_z-6a8-Q6mB!wquk=YfMqhLPN#~8W6F;jEr;+0v<}(K!XP`5;ss_ApomEA&`+#3;-D`o8$zFj-}H{K|xO-(+=AKF)NHy@lmUlV68s2i{>aVae9|<N}K@6^f$*uMg;3L)pmoJjBqwS!YSD-QkJ<zOy}I76pIo}m1HO|fz!#cSK-p`L~%9?acdsX#>9z|14!)6Vg>p?eH2E%rX3}-{5s$IeP6S8uf3k<wX;>{{1r5QWY1aqfB!TV;fVv8#twh{SIwdDoP9FeG^(t1(k654X}ssW#)IQs{#Y5!zaE)`a9inug3EVWyQyB1S?cGre)iIyIA4y*X^ydXIZ`TRij;~;2uTv%#Or(YS(asXRbHMqxY{dU*%nH-_cP-%^)wn!gEgH~=F}t`$wo&RF%QZ22`teLrqtOup`ZQPAv7FE5+NN_r-NbGlAutCny^r)lGGVPFHhQM;<p$JT2}RHN1#xe2^>+RmWt+Fj;6~V9_KY3?mo2Zx4*F(z1eI~;m(}8Q@;6bCHs&Wb7jUi>PC4R<>bRBnM%=;>B2<}8pg6%TAgjq&UDL-3|Nh`9ac-*d%IkgidjkuxB;LgqKBe!94(VG0W*#lRFLwSRNNnui#(Vq7OU0rXU#0j{N*dy1dTg&BE7O~#Vy^X(*32WUfW|S=Qe>u5TMN@jY886I9Sj@L!AME1TLs2+blpEBReYUvD8uFN*20MU@0?+BDPa|gHB$S9*>u$D2f{=n2O4#w4A9@=#%6oAGgU@_9$*qoF39Ma;rdIr;~e7?kLP+rCE-<#I;)WeY-sz%B=LVy{6iQ<k=24{B1|L5qkK_N}viHu|T8|uTVBlGzPP|u{7?HmTYJ#B8UbFBV@n=4IW;=$iaspG9V&jf@MMik^9x^jMJOevprtR(nG+H+9+44JmsT~(1e-WPaCvZs8S>LA#Icsl#>~v9y`KOd#XC&r~*$XkZGGp$99Pcq$O@kd}g*amN1#XinVvyBMNX{6vOKNcv2{zoem0y_(XY%%2sg=71}9|3ONEGI?e)KTV;bPA6l}KWhW9H#}ehlN$mCQy>jjK;;(L#Oa{ROnAfNjU>RP;cCd7JY@KobDyADVY9r5_^P-WKobr>W%2enmoYY3;MQ=;4baOZ#_3n}scPn7o_}-si=_s_7zx}0`v~`)Op?r=~ZK$(Bloi`0wLHmf#fCTTqjSaO>1L_bLfVFTEAr}I#0|x>dy`LkYGYn%oAuJ!P45kFPdm%UkxJn5DKE3Tm-*2Y=KFfJ4o<_S3R9&iJLR(~L7n;XIlGlj>(-a+`-h>x5}=OC#4;z=j;$#b5_jvhNsH$PSO=C`?0Fb>_;x7wa+tQP$LH&1{{CZ(NnO_W{eHO1+(z269YNB#l-9(eSvQq_&X{`tTz&7mnM>gjDW#K+r!aG-Hp?tIQb5d+@+cT%?f0|WmAX@2Ugm18SN3-~Z7<!l2IuGaoJ}DfIk#HtkDSS4)t<L;vh_dBJ~3@Mt{vCquQdRTS|H@ni)-(YUt9lLuOqg8u0e#*ibpk0xnQ{H^Y5~?-$mRqcauNf<#HC?WJa8{%nr3c3KIh~^h61c%sgzTE&jJ9wp<Bjucs@ngNch0<r(Yyd6qUNW__=pwp`5P%PsEO5^TdMvGiT%%gy(es(@02v(YC?U>p&R2?R8?oz~h*UU!!((XM~u`hUNsaP*K=MLJb&%T$RraKMC+>?EYKQ6W}ku~@9fpINNVKGyd`%KTavJqt%DW_|alXmVjGrtVGFWI}1<Xqo>R@AF!3DdQUo)r{wr@(uP@p|JY-24M>00~9G^?xaiGJ9F$<M)!7U9{mnh*bSXh$w5u~)N+$Nh6jZTF&=qHBtJcU%TmN4QpoLifg2~Y9H4^(gCal&<^<J|4M6Dt8D;>DR6y4e8!XVM)0w3VWI;QnQ1qJDtF{|-&)BF=4fM%a`-wzZM@O_-Xnc-nNSSF`v|yQ9c)@~&){r@j%u(Cr(lTXWYWp*~3Kz=(n50po6b6m->>X0fLS54pf{ncFMoq5t?1Q49d%IpK_qkVc{YtNTXsuuE@K0Z{qODxn+_N3^A2U%-P}=3vZKEadt;XVRRBYX;<~pG&RM3^S!rV7b@afdScra#zTDEDAR$gwnxUp4>d4YxPpb_O+Mm^b8w@9QKmDT&Iy;_X3rr6`Ozqq|I;$+h<TA8g&(+$Njt$P{nGIZ^lFSBNjU1G6Bbetwqr{gK=+TjXm1(rNhoieu|)kg)?*{0?tTdj|YqP90iOBdCMdc<;XP;2DkhXj%ysTafoL@^UVbkE+T6~Rmm!<>ZIi;=jP`F$Kn6iXTq5yTc>sJ7@KmFfdgzfIc}u%MxWpaK|E)PcA&K#4JiGccb4LI(PPC((YDX5dgN$tXQY<D9c<TrD-Oq#UuhMwiItD#1Elr412N5_d@?m0~SBL~*Np*D~bfMkz8)k*7R78kC9Y8Ag&}ry~;4k`4wF?Jasr<W5UKAd(OXRT60|_HfSRU4pQieIgkwGBZu4xfxG`-%|_32q2J5u1~8u5;)pcm%IYEC~}XzYM*BNbc>e5n%{UE5jxY3ndqY}|2jRSqwv)f#r;Y<O~PS+xp?pW3-l0(B!MFZ=f~m-jWZ)pnCo5_eh!gHbDfYRuDd}#a;Dpa1Obp2HlWt+n-h{TA<_4RDkMK^^$0FNQ2j8<UmX4o!b%0E*(D+w%?T0g@!!?VNBuUotD1|ihem5Y<K_Edk`pf*RH(s)2sX?B!wMjn;JH?q$<67k1W-QAob)pKc$wbqFlNND0$t{79a2}j-=%s%Ale8b$yo|h<*XhzWz*vya-1Nu3@zZ)V9edIc~)=RR)VWPy2x{@QNviHXRq#NjVe~uwu;KDyEOc$zFbaAY1qwk&$)8U!UDhb6z5vdkaEH>nrHoX_Gd~&^1%Ogd+Vc=d+tq-^SCahF^2QRAaZ1y?^w(DK?BS=7q6CV@n>_z!C9KQsGx{U0|&BetG1la{|Snb!*r~#2@I=Lo<@7;L9R0@a}T*kOZJc+vR-aws&-qMHkL`-?wUMqY8=SOvw>XqHoJXf@|DT=xTm)LomuwQKQ`L4AC~h?y{%Z~)ZFFJ^5<#0D!o<u>vRes>&y@WLv487CzN;WTkzjZBy-$lTd#GEGY?AWIQHb^;|fQzpQv;<N-moLAb<dqKmZsT5J*JwkW3<y_2CCJBMT8o(8HtvC6b9~j>0g~Aj1p-12ZrJFu(u+3^;o5qE8eL??7bi50%LNAXdUcatEj6#5<z(k2A9n^=EoG0X4UrIf6yL8P2R;IPNCWOZfoNf5%BFODI|--B)EF0q9{==Z@CkeQ@KZs(MSKBo?ToeYU0~QC?ZbVdU_x?opEBFUC10p^zkv<-)8lD(V@fB}dt~H+%O;@e_x<Q>gI)jVr4}ljKO3E{$V74iXMqV6w>cR;252PS&1~3)9yMNqr!g^!FD~t1irwdN^#C)LOOnycDdIw4j5tl%c7Rd}5sXW0<j!3*&`&q6bW076NLW__qMq#g*<Gv=SP%PN-oSum;K*5Q9c2aKNakq5L;=usAxBA_b?#NtQy%CU)e_r@+ypjV)@zrlWF;>t!n#E~^Yj_B$koa3nYC0EcrDzx0OTM7Y898~J{~h>90LoKDW>hcs*Qv%V9XjOm+`fJE(PXZOPYLUCZTW``d)zLolkkj!P|Spa;GvS<q#QS$I7VDKcbyMqyFQ4T`>4~7v#m=FIYOCCmO*BS&(TfXArt(RpVC^WV$ZXMVXt%tF37Dh`}+2CFpQ5{-b)6GkX?ngnEZ=?vFA8J8Uh)4o?h$Iw1J~FDz@b5_B3-+<Ri8GJJuj8URBBgxo{%#;BShO}GME<|_7lnp1BAB-NZwg3l>;ZFfLj)Vx6r0V{aqOvpSDkfm;ze%Yi2=y_!WfGmA7%x(y6+~hK^D;&MudTeecnR5Hs1gydJE`&Y8sw8E1+iFvlT798XxIEYJTRZonyJzImtV1pow)>OrLrPa7wqyBVN0;nGXs|rzsM81kU4HO@Lsl5lq4U_kgC~6oSltd^&l@Ek0(8eXhMMAMMs!x;tRGaHko#pG&5|#Stb6a`|U4*SlcL!H@0v6gP*bQ_*M3-9%aj)3&vx$%lwxVupPsY@8>rQEd1~59&eOqG`blfSI;&kp;})b&t!JCn+y~Z`wt3=h=0(sDt$SaZevXyzVK=3%C{VHR$lj4MPy^*}rD#Onzou+Wu=<PYZ|p0}>s85K2J)e!%PixryK3<1*eNzAl8pI(wAA_9Wc%ShW<U@P>kRV$t{UZA(vO$WskJmp;*YLCC>sFxlPV<{*9eSjtc?W5I;Ab&t|{3Y5`L-kc`R$Xat%^@gYY|IwkenB@PMJYfffHIa(+Q=)h5E|?U==0<@JFJ#<OE`PK5aKVUOZ{Vj!uLbcS4HtPZflT~w%sqYSnwakXuDidHrBB)6UjPc!7WM8S?guaxHfTv2w?+tI<8{-KtUevFM=Ne-U~7_$n@!TFI&kzmP+SfcQjB^xG7>gelx?KN&IZW2Q0=<^!U%~L<1*V|*x*Pt(&kELYew<Gwc}u4Y$JzhW`WeNOjblQFW@KuTLc{`YB}5@iDgRv3M9bte~dyK55~jvuUuCo+;ZOPX>T?UDnf&nI6`~mGAiO3Sl9tm;@_vB40*GF%8>7BvkW<yOc#3FW2O+v88V?;zK5NV287eLfvm_ZMz5<j4EjC3OmaTyTFrJ~{)0><H+xmzjD5FN*?O+Sympeb238Mr<Ixi*>s%;zY3tL;RUAd68)Xad49RPZDtG&a$*-b^ys#inJjh^2cf%D+V5dLI^2P@f`CUWcbz5~2nzd$w6d33Gq3Er4N)%)OgRrP73URR@1#+$&xBDNZf7q#GG+-aYwErS_G(Vj4;O4H$4OWoNN8H+^Mrc&?I_xYXp?M!F=aF1>g}$p_Z=XI?iik=plwS1!7B$yP84Fy6Q74e4gQnVYMIA3RL0*%+ZLVh;85Bz-^s8Lt0a3HyeTL5w*`twm`vk)VD_c|XxZNVtu&f5Pj?Wx2^2up=A=QMt*+LljHBay{1KgEr?$N)<f<H!CyEL9(sAR+3CrElmykWU$E=nWape#ewm7Y!<ScVJW&BgRkz98+cuJN;l;0G{-+X;`G?WiW0`GHk1?CJTL{mL+Z;Ba24aW|)x#6mx)eF{8QJ!o=X)LZ0u-P60DL;H=59+t(c8{TuJi@4Ta@<L+VNEl<hLb{O<vXORipaTq$d2gu5XG9(A7U`&e6}rpoe9F$x05^lV`v=D>DGe`MOxrEM+0><xG22vW$<*gMfDAx$`phdiM$!`42%&~8OVLlb_L?SNkXpmpJDyn@@G^hxBC41B{rPM@e2`qMp0vI)_u?!K*Wk^6w~5qq?Z}Jw2n25oX4Zb3oCSdGPu|vFKl?#2w2RLUC$78O%rR_bXE)O{&NTH~W}oOaLy(h<@Ouzga4>3M-9V@qEAVlfm}aOuKhkHbHOB6al?U{r<Qz^N&d3!I_nZD^G^Um;&rV#8;)qzviE23Jm11SkZ^Tn<43(B1O{f?ESr5h6I&U8LieT*0^xhw^Z|JW@+?IR_LgR}E1g7P$G+5lVuB|XwvblFI7Z?SY*R~lcV{LQum+$sj_5eixJ><YjXo5Sg00KaIZFDNPi1qof?`*FN>pFvZxT3|}>|_Zq<T~mesD*n<M8$UiCfRbN1DG5Cl!OSY_%k02lkOZ?cMrEZS_bR{We#Fs{k_zFXw^LtYb*C*lP)&D7&H?0<bqC(QW?a4A@9#~<Mnsor^m~u$+xn>bJxIhj@~Y?f){uW#{n<u1tKfFD5l@&C17lZQUs894+f&?fI(D|Rs2nsmh%3UDSN|%?7j_>GlUHJO_3oQEF8?@<N=M2Bd|X&j{PlUMoON)DKl`x)5thkhSq=5wOZZo<4*eZV=PEROhP&JoR3M3O9{@h3+qct9{Hm7GYU8EWQ^k3)uY`%ss%{;r^*2HF?T9QlnD9XhxUtqrSAK}8H^SALPTukA-zT7U?`b^rNLx=<M1e6Sfn73hF9T_p;2UL{y(^wLz`2}2;M)8YKr5DK>85Q=Io<pieBp+BRI3SM2wk?>HnGps--9SOM&~VSTMQY5kF{4<f}S^kV|KL&DCM@Bi?`w_)oG^&5o9(D_=}yf7C)Bk@Q05Vi>)M=$sxaLLY1_5Wx%IiTff6$a+<xxQ`<v)|1k^Wi2Rkz<zLf?9}?>M#}6ykVf)yrwWSV*vj6q4&aQeHZa5tdjYnteeWQf#71YVmrc(j{V+LiIYGs#;;?5xjA1=6JB&@@3gWJSw&*7wz?T4X&7%NYcs!)@cN?8CoVq<-n`rfyH3^o2MnTs+0^CKyEYBk<p*my(ujTnOt>)?IMxO0@3-~*(Z@S4ofgvu$dpcd_@Sj?yEGji2`4?mi!-f?jT*P4_H{Qacgp7OgEXADoeZQBPb`*`^^m8{iPA|)$s0O>%PsAm7CQ#7e=rCY7?{0Iph|kXRCX7tz==mi>ym*ZY*?A_~euB1=qI}<%`2-zKC)w>rbF`y<n{gUb83wc&eLqIw_Spxq^$=|<ZOsrJ@)}YnTGSyq1xBcp<IHips7OQ5zx6rdo^-V^@d32zas}xPWJXiH2M~a*qy`YHt(GMWkb>!FcKy`S88FPYgVBR0#ymu!bSMor0Y=H4*JPG3Psmi^pwbEV9@r2d9)=q`RDR$P<LLMt1FUlT8y*73ot9=-N9>zZm0DQOoNf6gFe{7XB4blT@|hJySLCe?RF2gZR0F}nimU2Rw>fC_Qvljx0D2GvO#_6A)+n4l%WeuMnG?F~brU9fK~ApTcG7#vFj`G+;t)o--pVww4=ygZmMCE@5ppTzjkB*qtt%cOO)ON0_6UYR>Z;%$*evsfGyNfiROq+SVHuI3u=2~OFZVdfuyFXRs^D`*&!P0TRm}I&R3yi@CV#2&0O!jhb)G2?$)k{08g5E2I>PQ>XA3f`iJny}2bOU#zJeg=<NpWX4YK;V-4JWx0`wwoBON{4_&ENXb<4d2Ge<JJ-OKj2fe%|v7v#B(nhlVlOm#*;#T}5<xq)MpR-P<rxZ_hs6vfgv4AD!%FHx`kM37xlJa$mPgYk!Lj+!ZffJTGug%Y8ASh@I(DMPv^sk`+uu~>F9mL6C80aqapXhk3NVU<!wO_7Zbz?pw^Z`;yATKA5aJ2tsEg$KAVMf2}tjFRb3ztK>`JiTnO=A@0yEKtI+1nB?D4dYS{Uu@t9OeDMQx9-ktMSaA?l;&JdP;y{%bR8K1wmqbhRF<Vqh0uyn6C?af>IhK$yQbHYp3s0J9zUsTKuW{m@cWG~Xo%cM;<iEL0q1zL1yJU>72u#?5(xiK0<VX@cmR^$kwYPvba=G*T720_!5ERvB|+y+-j9!S$=qhc{YXt`qk5|&W0~Nm{?ts7s6@;G*>M=27GcHH>NZQ(s!V4RXL*=BJT2f9?*Xh9J#KY#@H^d2aXhGD^j)g<_D4*!tEj77N%Nz+=uGb@NRGM_p>Dn3n-mVg?{S3@dLrB+-LAQ{{{g>7_M)xpL|M#tmj1;X9vurJIK_{pWzZ(@jXmL0JXU7i)xY4}Y~Vf2%-+dLdheCz`z!us2jA{Ey)P3TM=c}xmXXYPP-jjBG<4HXxYC>Vw&f(DMOA@r*&F<PfN&nA=g><X!WsqLB3h$2_zqGaiO#gx)+bC#TF@ff=|?S5<dU{h;>qrV*<XZPsf6ZHk^mnyNi{=<l>!^$Qq6sp^X9x4YYnw6WWMe!6JjxbI>EW?>l}823Mp%(B3{LfOifO8ujJD#zs!*i4jq`fjL;CBbGHYiU(jLDL1!Kr(l3^cM2jBOKCR!bJ2omtEd0H?=m4;}eXPhu<%0Ni19H#Q*s>+Eqtcs}iYF0bi3yUQ9jpUgeweNfz;b?~Yn<MPoaw#1&?3o*+NSm}7j+os!2=dG?NYx_zaD76t^l_HT}b9Mpt6evqqd~o=KeNu#p9rpxFSN5Ta}yNv^p<Rni52;?Dh^$yJe`Lz{S(Z3gx(K!{IkcH$g#lcAuxfvr1<EC%<DyGG0ij5p#Oe&AvQm21see_>p@B6f+n{b6#@SUAz`rEQbjGF|08Gj^}N3&(^~R<K2c6%|6;@3~%;!#qV)Xv@=6zR}J!waLXZa+|MUdp(nC@$A=vn3N<YJrXT{kk|n^jlC(Uq5kyK0R}Pv%F*R0V8k_&%tz;N2q-7r+o20l?k1g8@)ns4655rt{ur-<ElF&_>Nc&Ek)1AUW*ebhV48p-4N6A@I2bfp{R#97UxWVKyxRB-a2j$BFle%3*!P$$6M>zV0^>-SdcI4>0YGJgT``Q=P<xSh4zLPSEPI=X(M4zyK4J(~(y(@*06bA8TjqEjUkN1%-E(^Ea;$0_l0d0g1tO#Vo-d#B?>H^?WOBNCe$vY|lD6*&^*Fv7R0trwhNHbNf&|TL_RoBR1BG=IiEaZ(~a@vt>(4(ng0&@!$0wI&BHcdU*Rx0FpLf&9k@)}fuj3hhO1j7DB^M>MKU#bodt23qeE(oL&axhe2>F<s?!a2$GvqJ+ra5Y6+_)!v|d$nbM8iO3R)((!}>QcSE&3uPjR7Kgo)O{y@$?#vSaj6<U3K+}qFe@;e#TgZR#Xy1}36=V|0|_Y6NgHZp6Nvn+Jp0uuqGCRu(P9esd~wcPOxQaPmFCGBA~)Mu9<Aj6-rYUM7G%Kj20UC}CX8t->z&4uw_6W=JdClrqzquP^(WZD^MlDP-T#VQb?B@AV1+s<-IGb}Nt)`O=>@$cvHH*b%q&5E9G<)tOGk^K9BqswzKd%uFga9!>$^6P|CD<&g8ND7goefh>v#6a`MM4AGPZgJ+%NTfZ@yJtGj;%5!ZtD`X}hrdGK2?a7h{mYzrjMwNZR7^D;Zok?Ka^S5%%iiUU-l$Z5Pp5CE@6zolkOluR?Z?k~;E@;=cfzUAEOX;oP_WD`EtUt}_XIA$Y}^Zfi#Cmo~(g(F8(2V<*v~D*ucE5{gFOu0P;{0lo0s3xy2f6r_?AGO9{pn%BmjYN9h_utq|;5N;E|=lm9J^2<xFXf#VT_-AWwrG5nMj?q#D<56TKsvKtBP690`5M_3w%>bDOu1xq1x@TeWQ$=4xK9++9ZTk5l*#CEXh>|Y#;dctV@aS73bP0*n5(sSn#NyYuzkSCB;z`RJ{mgO+q1*Sk5j#=zmyC2X|Iq--$=V@gE~L084^`qNht0#vt+uIGaDb=EGn!A$0o!m()M_tNqdw49TrKP@F8Uan@JaL`Khct|WToJBRQNjR6@rUW*nR?7&`IJwAKVIMPTx}W@xC|eLBT;RC&`IO0q!I+i8;?g*NSye3Py&Awu)7-g_ZjhwRZ=0Ns^Ki>XuJxZEH)?d=6M8_<i+FF9P7o#-#QX%RlLnpZ8Fqa-1LVco3K~^A$bVp0-SIxG<sUxf7!~;JxUl!!dAQC5hCxMNr}}44@Cqg%0L)()rnRyfL3`b8r{Z-S~Hh5I*OARm*cnNq?B-BlH<7;2RzG&n>3vWD+O~DS|~<F>$@Qv2Kuqqnpxyo$k=o4`=Z%5n`a-#L7pkLhBb(^R|>}c-;I*t(P;EDxVo1m%x=db~nf-UgxsZds!~feeO2F5$W8%p>D$Z3~%+cF*h?6uCQLd(L|k&vYL79u%Dd=#%(%FNLu)=`?dFR!uxB!p_$x~_{}vuJm+qoOy5}J!449dstc^{=~buo#fh)r1pMF&h*P8hcC@p)w@Hq9E0QI6)S<lHTtLLe>+AOPw!&&1PL)a;hx*YZWA59e{BP3<#z=2RX%YFxe<m>XArYJ?G+{I<E_B+3!4s5U$3lLr+@0I(*S&{Vn4rQmz>jYdM-QeNc{I%GG!}7!DTPc-I^irf%jB_V3b)2vyjVALc<n|7-ZIvaXs0d8Y$UxVOc~y>_T)ZBIUTChB-gS@IHbw`;ihuJc-7oCnkIj11`-M{g^7#Cz=E4aOd-e{`0UQOg$*u;pY$s_f~Sl!U(*kM%Nnh1{ya6U$f!wO&P3jb<*NV~q}69suP*iQ3VQxZ>uKOogk+8iy(w50QL7~g%%+v}0&BG%Mw(%LlPQ{Y$kI+xLCe;=)AkfF>C0=rR|@D8d(h9)=h+PP)92fHgT+jeM<|sJ^ct?1#iYG9p$Ny9_p#Q!GakFJjbUc4EwNPXX;TuZat<z=<~)WaE88Y=?u+uETtP(h`owyDeSFUCP15D&A^Li%4U*;Pa>Hng>w5kIB$a=pdxyW-?!R^=3!!I<J_OV~R^1pU0!=A4pY2mUgC708<T*|2IE#7&>AXg<0{pUIWnJ67zW3VlAeJ+_3Excmmw6$>brH$S?MrlB%$R&s-u)AHWQGtIG)mq#9ApL_e%bAQd~iOl-(xo!h{H-R#g{x9*vs*?*J>%2+DG)_Lp$+*M8x%?ps{Bnb9ze1Rn@y{>s>CuHYwWd*|PvQDY7&}3D|f2SyeNNYxp6Thl4r2gf8Kf*}OzP?7>0#p!M*ak@uQ7yWXz!K0ANv^`+f_jj9&Izt-=;P>DEVq;er%2N9O^N)82VGv-}F7YB+F1w=hY-TCuijB$5SaV*K~J43Nf#sy*o2-*M*8a0iQV{?%eQfS82m4tExb6H~wrT>LhY6pf$2zViiyBw3S5`s(fFB&3%(aI{zSFy7dOJRrixF&HzV)emJkeR8Sz{+)k<WwFM_HD${u9V;gn4Un+xYIUKiEoAz!M_u<n1XDPQ2_Ko_lJ>S{B`u=Cf{p(KRPLYuMQ4qJH?HZ(ubh%!2b9u>k$VHBqUrbJW42=tNi2n7`=I4&u=6!F)F90n5)JJg=S1FDB?_UOFvKhG&1Si(f^Z{Sk3obDE&N=psWERbCkas26aHVVIp;UGMqW!`A)~!wy%(E2v!c~==G$FO;{VfS4SV=?b{q^b$bLNBuaT!+Ik9fGe))+X@`?It*2&(P|hC;R!4ESgFs%h7T*5p(CeH4Qe)a`%f<ptdkTjfYCJ4;q$h`q9L(X9NVVWej1<M+h5xmslE}m!itRNBnC^>Z=+Z~pjD@hVz?HHDAm}JO_qivlh;eQZ(iSnajyQvpPx(=$ukK=XtS1^S7x3r4&{lvGS%S9V^L&A(s5@i!LY#kzqKi@dqNzlgIT<UVkWCSh%U)!BhUt$dsqa5|092#n9WeoqePVFcESNHj+7uZV0N2E&9}qMc!iLv?PF8-kU7!$J>}a$q1@{Rlwy&h@0;5bD^v5`*iDWTLnGYBm9oyTJsRDmCm*miA-AG5fgOQwNGMW+n8R!dEaXy)eiAzkz3<6k9!%R8e3eSTYl?Vt{F$fr`dU*gTT{>t2=5>yq8sNd3;clRQbBgZHjqq=+fo=78rv<Z^s&)(jZIt9{zU2BO!8S9}hPHlm5;k)Mx>mxca-j1A&u<al;GU8(f8sJ4s5AHx16~nUV{H<E*j8u1eGX`3ZdS-<f(mQ)u+I-O(p@}@W(1am!7kwhXe8|&Jfq^Gge+7dh0sSzp00w#yhvew1^xKTdbm{3bAm5)6nWyAqHl*e?8c74G6!)nyZ<AzR-D`|$iFK7>{E|tC}Sjsx=YPIdiSXI;ME%`WqfIQG#3dE@ApyAir(iO-41=IbAdWi`5j9PH0N5Gfa4?9yj+`H?y&SdTrTZoinNa=Zg<;?j22aeIt6N(?w(_@N%IH9sN}IC^_2--z6m>G=T^#-$)s1Yw9@^X*c7Z*Twb`g+I6g*6-a>;rQ<w=^HSXM4CN=nvJ5H;rSMVK_RU_kL94Q3TC@nNmT^ww-#%|7!B1d_&NA4Nrcf*1Ns=uezSThqQcZOfB`hfghe<#%ecCEd5`<(#|8(a=sGcZbc}HJKSsk?E$aF~#$vXFTWfag+DrVhnu`uJM2W`14<dccg(RG=@<_)VpZI8-Z`CA0iNsm)HWYTpj)uxjEY86n?qdZ{>xH>M2J_LIF#L%^WTX19sa_J%kJCV>e<O5hO1`@wA@^#*H=Reu{I0?>#7k)#0HF)+Bl;nD(cl@g$tNM>Uq&k*6Sk$Y`g}=KR;DD!$qssFK&re-oG0GLBnENL1EeOG%%L1D6jhbILM~dKGGm~w@AVx~E4It+BUOI_%_ner|XjxBjESSyc)6aEiYWn%?V!Cir@Qii?mt4bOz?a3M3wAFRMIeb^6*x+V%{RF59_s|c-$he$rDsT)B}rrsv7wHL=Iw`v12Z5A)7|q;_}+6Q4V<j74xmPJHUy6XKs9fXaqtGcC#*8s?rCdha?ePX>h|1i_~K`jnmwTQD)zY3A(qHuLt<4Dl}zN$4GgSBLPwvY<RTja*HTpV`Z+CNs1YuS>@bW2zpz2ZSbJav^@{G$CYI?w(fpN__cB>N_8W*8zZ`2>f-(^d>&*J30yn;HzTY#Q14}f#g6c(~5}?x|AoeE`@KmvmQOtM(9I@J^u|TL?wo*U}ta(a*fkMo6|5Q;hhc^sqMs)=>YT5Q*8^EAXN;!CES`=jZ?4}rUx4OLJ>298XI;~U?Qf+-UKW?)s#Ik0SjxH7<y;)`Bl)cnA6E8!qm>WNZRl#NtMS1CrGU^vTiA|bsyOI+M9IKLs@z{4|FMO4>YbEIVxz4W|?^W2!Q#dvclDghi-!l__vx@7l!5{=~%|}+fF_2b6HOYhB@oI)<AnI6{cjTvqWreN3PO%nT1%_6T^DNgx>efXyYR7luKJeoHg=FM@!~!CwoHhmb#Wg5`ME`}-#{~fimP3$BpMnY5!_w2)EeKm*gA2K7^11XNH1P|pB)|{PJulk8%6MtaSGv@_XPL+Y?gCX;asj@TL<|3VOXeJ-u-pCigwc5(2$R0Mr;!6ZXH6!FAlaGh$}9fenWh^xg@z8hFHv*gn4oZP2R1{(XL2A?Gy`P7lcxHV%5zP^srr_m5I7K@Bl3dIY<RZcE*EiYy+ynspan3tqbUzcTI`1jZF|yRyYf@GcN}ld32_r@`;B@3s$+0x<}Q1E$i~=Bw5)=4MbdGqcaSp}mIfN1d<zX=!nphhm`+jov}D(^KS0SvTGrJcPU{elvc*3NqoeZrlFVGJEqhFN=<)9nV!0#}1mb~|2Xv?83=s5{15*|uEm3$)w?%);bLy(<yYzvTN8D=R=U#|bhOg!5E2vfLewy#0*k=qsjI@Vc3Pa)QkP~#Gbe|%CQaHK_*Yhg^gk2sqR>{5z??&#vb@>I5JfU}_gs3P!@mdwfLgeE)u3NXvMAC=e&ZY->CqIW+eCC0-Sa(n|O6VG#$Wx>f#o%-74#)`{!DG;sEV>pY<fK-rNLeO?by~Gu2Onp9A7R<*s$3{pucbN1?bnhB=?2IY!r_`2`)Y{UiWixOIqHw$r&si@&YDCbmYYT5Qag0*7NPN}vD3b4r5;W<Mj(8d^OJtQdc#`GtC)|KJW)cJi~+;lr059;j?w|LOBMfrB9~a}qxoK}4kNa8yxQ#y2W%_>+|L}a5ZU6wNFbuXM8$@4D0rqJ{~22Ep!0>R9#410$vIsAjrUF!ypr2@0cnADpz01Rr9nvAU<m&?NRZ*xdXvcU{pPTS_TX*p880`?Vhs}>p5JAFgpe~Ryz8vF;eb+BdbwLpsf%8GS4s9`czX2uDf|~xN~~n)QLPV#dgfli-Dt^B^xT8tJ0lAZoTRV=9kWqjo8mw-<Ryb^a3}XGa^W>o?9NtZR#>Y7jd7rT(9H>r#3-a+`b3^I;y*nTf-g=5xj=G<2?#JGmjIY}(jJe+rYG|7vB|qCX5KIvYuxn*9DMx9vzauH7Mcmt9i(Q8ZqmSnM}UYws48RjWFjnZl)qKIoeba*w@5Wnn6GUZS43X7ZZUHl&30Ng$?6q$z0(>ZztE6hZMQKCl#`UXNqGrD1kK2kSsDG+^!SyF-%^f7idm`bI;i0(Pk4AWDNt8N+R9ngdYz29?-_T&1wL)Pc|*PA5FY^9EFPx`Yr}4!$ENM0WHh#xr`dG8N!7Q@^o{F?Ga*6#MXNcJ?_>B47s0p)S5CJJ(ij{-+7B%Pyy{rnoWT---^~AY*%WpI_gng%`4UfWyM~8<n(29d0Bj;%5^MsjAr)F4)wS6o--bW!s?PBm9&@X&Nr2%I^GX7}q_1XC5QkiREgwvqee&e8>I`s6ZE=9$dtVkRE@o&haI=M#(o45W##Aer2j!mbj~wZU3_6ELu;gZn2m&a;nQlxxXp0vjU^t?lUm&Y(*MpU+N~g9>9Ol$ckh`LAMpne=fz~7a)UZlDV%|v7RZTLk;B&HjCw38!IGu7-D47_F%$(xnjKT&tTf9AEDxjv>^&_6#HtL><RA8Eu@wLi2Lm(yb>xT)GLAzFSiV*U{+2-z>!YQ9X>y|cvqT6C>BW|^|lu)^*`;#LA*g8A?fXWWc>#my4$F|VAC1J|Fx~aAyhmm-><sa2}Sg@@8!CIZ1)fb|b4Cay#XGHRmbwkl!rT7|sjX&Q&FTqbr<+hOFiRzr@nU<?1uB%V^OaS&OWTKWXrS<6~ALiM31h=bTK3^Q3x!G@SD@l3rf3=S+o{)SZ<=o#7+(PwDKgWxl?Km|SOdLx2o?g7T&e+oLQteyFmM&Be)@ZGzOJ7Tj)`>j{n2GRW)iU_?gA;^pdIJEME<L)OEe;F&rsT;L;SKv4j!L5<u$VzS=9<O0<?1qQDbS#wW+Gsbtae(sE|nSYh%_~817A;gG8P`*GUFA&?!ge2AeOvKDVy9vc|kfU&Jh*v>dNhwTsI-d0R#jsj|8JT(v3!v9RS9dh_ZdKIjIdbGOajcsyjN>9;30iU;B{Vm8|(dJ7aDp>$g2Rwdu~a71{NGg-o>kuWB%yo|Sjrtu^1#@Dca`SzDC()}|P^vxi~O(o{2lr?{LayHu}}XZ48Exz(bH;i*tRYpznL-6Nxk&NTMd_AlHJTkvJIa?rC|a0qnEc*Z9Y7E}2yB*$RG3wkFc_pSgec3SLxd-CW~c;ALif~D5W{y;S(5~k7Bzy(savkag)=5E>DP{<5o6D=!K`~A8d|ISqXc)F!b`$z_W1R6uHDCfIK8jwZ-F|@H}Nrf${PnN5^qu{&x0tD<;v&fHN;?X`vu=C=o`i8{B;C!AyC83g1%)}sXjiLT!6U9+wfz*0y@f9)PO<ob5iZ_fN4li;A`P9yHC~0`hDK5thTZ#*Gxypk`?3`*B=lT2gu|U_1fc8Kt&>}67bw2kA!w6LTza9uBpI?r@N|wNvX_lw7lRHgyI{t(!jdUaBW<S$4_5cVMH5P3XH1sj*4&a{?aqQL&aNV2M2u!v1l^$q#X{_W@PjV9@@DYIbSo^%l5KHJ6k=Fwi<&O$?F++f{K@-&2OTBtKsi}8INEt-~KS<i8My!T}!>&nb%#<eh={F|EMjr{#Qu~xT&;;s5OjgW8v96NT2TEhK08@%QYR)2*6HMHp_K>Ryz=FQ_ZpDQRbhmgsp>CgpG!f+(ken3Rq&+8fdo!X)pgCJ;P#0O#c_cj#&awXUo@_A#9_l+x5X))NqxXI_ymZluhEoj!%@33cSIhP&J2)$68z)=Fa6_(RaW!;-*)eln-L`RuHYESv?8jU9I*7&f<ncRfTh+PpS!By4m|N}?EF#x8&`RW|CnKK`hM*TbotCDd^<BF+bIr>O8gw^_VY2Xg9)-iO{Hy=hUDf}^yRzfH)dlj4#<c`$P?{7J!!&QJSqMb|6I+^6Z@s?7Zty+){$f>32hExJ3H6wzd<;65dYs@_`OsXh$b@X=SorsAWP=-M&(a&9!yxe2J)2@HrSijb)T{a&TDM0+=SxmEYeXF+m#5%}*zMX^FTmOTHa1a>1^GEhV{mQ@QkNM}It~31-B=w$ix3+SKBnG8;EM{<>oDbZ*U;Y9C}Mz!<YI~Qnc5BC$~OaL&eU&*k3z@L5GYK^$r>=QX(kCj#eKg~UVm0K0Sv^42r8-?9FY8M#iz%E%zR^v$~R6b!xuxH8w7L|`%WOJO~{)(*neGM<QflD#0AA%%d%zQ)#+E*Kj=I~usM;>xbs+_G^Xwap-J++PP&4T*K^LyUHJQ?S}*>`6OFP6Uo@i;D9?niT7+4OP%JZxAMK-S3!AqXW?Gm!V6*BgA-{Qk0A2iQ|H;OgU<GYnjcOd;k(lf{a=~7$UVJ**&SqxKS=*#Lc#ol6e;_(Wf5N1DusHD@+ByI6pNT&v(lR?k3CSs%c7dQ2hys}%3DVJLGR%~Uxp7+)6c!+c>c4!bQ8CMu<rCIjbeJ6qL-F%I(+;+5S?J+PbQklC@m)%sgKt$@_Q-OLor?V2D!Q0F@4QqQY-TH?M^JUEMTh2p@ZQRi3;x~pV3#4w$0L`=&~&B~=|-%;G3cCI4W`E*jU*^ZejDwlokN}9FH(-+&>Ekx;)&A|cTB)&7*xN}Sk!li<&CTy!NC_SzVQp~QnYL?s7w*uH-L)FnwNNhPk>K!zyT4cinba!5zrXT?g@+v!Emsr7AXa>5ZwpwEfPOR=uI5S$7YO+zz3<~Z_=#DNv1bGU9>e{^mfzXiyZBug>Y!z%kPqNvlu7bccfU=<j_dlAK5*<l91rGXNo<!<%`n|I9&?2t4MIDqLC$1R&l%QaGGTpeNCvSjJIPXbR0sk?$yb;hfclq80v}gP`Z)xJW)UkMVeqtL{R(jelVuLYbO7C-qJUc+;Wf}-0eXh-$~4><C$r+yhr1VaAtN}l7Ity0X9IgB7TO(TCS6~2oPTOCwhf3>{l*gw3$T-KdGcEi54YcyM}iDV@(2ovQ8U2Qj$-RD-_?>{1i*Q0U~4#B-vb^+gZ~*E!mM+;L8y7`PWW>DnKD9h9TiEH@oucTzcU_2Cim$oZBTJg$ypV&ck>No>vmHg(qas=V|nXC>65`I2GQye=@N`gX_IxQh7=fqX$|_vjfLRS(N7Fh!~5wgKPYSqThY`$Q>x>DWiQ5Xjs0pWFMa7bOb3M3WMBba2?vi1K8$VuFMk_PvFj=qX>Hh_<Q64Vfc5h2z7Ry5Fs2pKPe~7sw}+l6R&89`j|)S6fRyDY9x&!A2A6L5+X-Zd~bXTiqCWo3Z;X9=)t>Ur)M&!^(=6$@#Es2?13f^C!!$OePGvlTuZ?~<;tnPzbb2GSk}Bs;j~Rtv4;y&)l%S}-@?@J?(ftBBUoRcQ;o~Q56wlXjNlf$RjTZT>ZE5L8bZc85)q_iR5ssa7}?M#e;C2r24<VF3@R4#0`1mbif=qqu66s}G11*opZ)0EaqvGLHL9C8hRs*WFTr^TgVN>n+zpyWC~c4n)#d;KgS?h=B?+ww)%)6ZFPl_Dn2|R)L5TLe7lPl7`zr_GH7R2{^|`|Ku{3(Fn#)JsovJWwXt=`=`InxsA~jN6%ZaK8%wob--LU;H^{K{ZH0zx9S`0z-x*K*Y7K53w$L4HirdeJi_e}ppkBSo;y~Hg|-4+z(fZDZ-!=w!?)-PEG_QiHt!VPTrE#SWsYLeJ1X+#T9gUtHKyO<pa5-@wqDwnnDt*Ku}*Qv;+@+67)40<a8lcb+2o#U+m3|h20yhHq_?<Wd^??GE(#-`(gGFRWW?6W4qA7#)NR4ITYY72uxgo*{u7roHDcYkYpXN*qf0Qv!@DBFi{)a7gD+ObY((!{yp758Ja3YPBaqG7OxAO)?^7TM?Woi9|ln|lWjg@VIk3L5iZYW_%C#e_G=3YbGEmf~J(DSXXg-C~@N&ITn?Mx~*N5m2j9EES0wY`!))to1+3eBxXh4|Z27u_eOJ*Yi125^BP6i$t4Moh5NcA*#=W0TE}o`_CIQaxdOF4<D#+zU8br5vL@jzn-TfIb)jQA9y22oex{hf$E<67g}p}s7}J18SW68O5z=3QY(V-+M-qe39J|LE!T=!um^gZTS$(nJKsgdsyn8a3s#GW%C!w<(bcl66)!yTeXKBg7|Ev$o9gCjalZg*|Ee`8a8+u_EF^B&@CQ8si(fZBAgTRwWy@-zS=0bf+Y?l3xC<1_^7E~z&g<1+FxO42N}O)Z$2>SOf9{yOCGNWe48#L-Ldh`u(M<z0)s~B>IOtzzFAtz8@Y@d<3aV~p7nZBI#_Ny-Z|0t{#uys~HfmY`J?!OZ9$oIZ(Ni49(E96qt*|t8LC#L3+LM@-`RrZc4oLg0g#`qmZ6hH^;e-5aWGkJlo}}DKHXA|Jfsi3Y?A?%>%2Id{bt<2x+%`*7HRAw?x0#>-!s11aM{KAb@Ww-%nyr|+#W2;wCLIq7)oeCXJh<B2ARb`=^MF?uB8P!kxw5TUl{K8lIILqgq?);Wqx8wX=>#Zd?4&cpVT)07FSV>~XQ$7x$`AYBY#L#;26r;25?Nxm>rdoeJ*c5ZUP)y#M4lyr?n+8rv_yNOn85^M$S~OeTF7^blQ1{CMgWU!xMzAD*MG`34(oFbZw}gCA#h|=w<DRq)!3XU5FKUxf}qHZPB|c(JQH79VK2_H%qjv}kirqJ<PRe?N@ri4-JzXK4=JCmMsj;<zZT%erAMCUhH}~*;~6fd_S{O<mb11d)K<TYj1^PKjDa`)YZ2<1vJcXk#4(cigOX(+thId}z^oi)nQ%JoWp5az10_qJm9)!bDKuli9Hykvd#h8=As*Q)8jSTp*7q6B0NK9yb7$(>vo0vySQ)ex?!|3f8HDlok8N|@4VSKVbKEz4?L)K`t#`lRh#+;%$0r@In58KZP}DsF?e=)s_YBO>JP<L`q9y+-NaJr!XbQ2sESvW-09V_Z+Y^`E3P=|<9q!Yu#fFG#oBw9}56K|%<%b-DN>V@mGKq8rSVZ-M&UrO<izI6GA$YtU>*uIuPD1vWgKUctv$<?H^k!E9rbkE|EjT@rJB6y`NG^ZneOHepySXpgF{}26#%6ZrE~8V)P7BOhU{7d(X!NFf1XiQbRP3>2wy6}l30Ot~Sq?)bqUL}*=M<MIRVXS{Uvh2s^~#vH%~+catyhdz3kso{d?+BwZO*_AcX4;Irnpac>2>rqlmy#3X9&cMJ5r9HT!8|l@emuh2T`U((JdOhpfObho}teO^pjb(t!EUn4}>ri@Zo{{j==I&uC_f%p97MU_@_!vR!|Yy!7kBY@^}(1`ps7LWIe>70mLUH1D+h?fz82`)>ST5pBx&~<Fv<9H+Lw$SQk(z3l=CRombP{5yFp8L05oVu@s2$Y{0v{KgxQzV&@gU(RS|s6EAo{)UsRO?PjUlpEfWsFHP}E?dN&Dkr~9kr);i-Jt87|hI&acFI<^B+u&D~$e3M~ec7`z<F?f8!7}PR&`%habd@xNHc;Z)1z$_1=b>pH#THu+sE#ZfVOmZmL<g{!2B<jaSkuE>h;ho5BZM<kkA!wp5Z58>a_bgB`Ykv*dp?f2u;a1lp|!YM6tjrErV!46bveTjYLva`Cd4-<3~5a_Ff5mBkELo{R3}4kjJmb-Ul0c7ti9sGI_iG{5IjQ5J{x(phjdC=1!Aat4kaWlw`RT>#Pmk#eNdjkJ<W&&O7#vcN{!yGNPnTuNZ=Xs8|EdMN(IQE`zc_5R=gREh%%&&tMAS5=Std8b1AZrnvA?x!1I2yM$6Vtio8GP6VCia(l`mk0MH4)ADO*W8TThG4m-bkN%gHS%t!C1-;J&|Qj@8y6=~i&d2fBIxLiyJxEVOelGAoqpgP;KfwJlG>(vTK0JxY_$&E{nVL@y9U@%J?6dafR+X}-FRlk~ZQf%kvc`LpKN%fV0r=mFE5W)j?+(s=?AL_DtTM`tMXkA+zDd_@XJSS|PBI~vX_sr@4Qh2y>ebB1P?X=rtahYqwM8<mcmMA7KL;-yW{DT^rDnL<n9yotCIGpra&}CVq8i2W@pp4{|>rc9UpM#n<I>zA*n-<w+IDY_o7^ErjgFU{^f*=@Q(tAlypbxNDV<bS~?0or|15Y+UVmjsVa0(@5XTwv<4T@*JByKE<?kbrOPZ<l8HMB!n(f)8Vf;8b-wbwRnJ#s%Piub7B__nM?QWrD#J{{3pV>LYdP84p*NU;pX?1}CfknWb4m?G;ALc$09;FeJehdR|z5m7u;C)mLMxWSaYp{_`&g`nefll;{YmCY5@-rGOjjG<|Yad7$^b+-<<(1{ntp61!8D$bbGOZv8%ovK^eLg@&O#mk($YlC}Xhupls^^bG5sR0~`HA;Ju=@aOVhYe63Sc^NM4$7&f91>BEOc#K%j3np`yDbVjY;!=tNdTdH(s8$pt+}kT*1<P1eEbyVmhCG}DaSC$17M<cor)K7`G}tl=0T9CU+zTB++=jf=uQTwhd)JRAvH@#kj3ch=l*`>gec20&V?)oet$hfYO>7c#tea<MoDY)6>?yBYdk!(MzNUb#vcMApGyvzLdH=9*_@6Ou+Q{DD$6%n{7oZ;hebdD1WB>i1u0R<9C>ziRg_*t0ffK14e8d$Dd(=me&uN~GL!Viauz=z{ZcAeFnmQKAcKu9^6iN1ZwsPAmu&^Z<$N|xwWrLFR(VS^5x?)fV3#3z(-CmV-t1{+d(GdDkdNQ`IXR$cA@k$h`S$noxo&vUhH8-jb8pe37TMz}C=^(w6(e;)paf9TeOm;n651)@gf$qz|7()M@TaA>BPM#Whvd3G+7vcn+R~ue$+JPx0=+k03u|Ywd06PbB68<Z9ib!8LiCYc3_`u5%4lzfx0K40ik=$G-=$|kDijQ$k<!P-03l+T``ba8115-+q`!cq$oWvH<HCAKj3p<J%2Wc~=Fz(k2oyqohT<+f8tsHg?LglG8TcVKF!BtI1_wt%rC~J2a0qJj$fJyP4FLhnoa|VlOyWdIfE1MuQS{gQQXHZvG_UIa7q!eO&LE)HP9VC*2IrfB6=}HK;v>=nG>n%!D8L^pEczs%QTy5F&vltE?O&S_V0Y>F+(qjwhuFR`t{Z*ph1Uci4fyP~6bhrGSfRpeoHBkKIYi}+3Wz_u)~H4Gc1ZpHL55|CkSa0+%wzovVdNWdaY>2l1F5ozjwlH?M_mtb`n1<W6Kek^3Y#_C6NapqMKlBldp@h2{lvBZk3FRiMiNS0Y|fNatIoj?R~^KMK_y(xCSEmf$+&b!9)W;789!W-!;F;~*c0noAaW22DJI=fpiRpCpj7ZmV>u^b9x&U19)P&i4M$a+{gr)93*e*xT-_D$F3WN)?1C{`nP)qsjT{G`2!D#BcF!BGU50M9a&Dafy>P{PbhflY{;cL<V>wLCEoRyvf0|jRjo&9WscD-Kxh@&@4xzHGDvW0W2ke}QgdfOU{QQZ(9-OEGUsU*t{pN$xbl`lNGK%sd#pnK%oqCUaYEs8)!?Z!#zr>=kn^Pq&a+)lF8n`g~n=*=<(`6yc&!>KC9%LYQwA=)OdY&jkPOAin0Ugo25d~qHjVT7hgB(3IHn|5PeW!#i;nTCjYb3woHC38OzdIpsGuPV$+|R)Zv!p~=5%Yt)q2gfy$2HMcV7zECzIx%x2ri>m_JQ-B6vKoSz&tqH$<`hjV_$XFg2_c3F9Px=PJXu)#S@O0F@YNYN{|t_=h@jiy&GQ{IWNLwMA&(l5$)?|_&^!2d5j}DmVL=5*Ev1zXSI%Hyq1JIZWPO(%(*YS5u&u^7Ow&d4l=#(Zh-a|mMt|Q$65+Bz}$uif7)e)CmTly?ReR{<2ey~q!4a8T}AHn;2E4z$mL!YPe}(rzI7oYQSl07(UhzWm+_%z=<A-Y6CguY%)aqNV@jY<uXKBMAC!C4bYp*cwpX$h`sFCB@7SXXQ${YY-CV%j4aC15KH^bscRFtmk0iy(9g$Kyml4FM`8Y)`YNVOH#aNkyB4REFx?H;>XtetD03&b5EOD}j?ayfTJ3Mst$y8KhBo8g64}xssa%7OYK?7~&`c;Lju1BG@b&VPJao0T@lVjvm2*pzc>h(2B0Jys+>m6dG1tUH&m$#c=791fa3`Wq_+h(?O;eHI_O-`vyp@5pdN7y$qu8PzF)K@J%1(k=ZgDpjXmzb*2iyss;BtXi}Y0g(@=VCU*DnZbUU?&++7f})KqErstnm))5AFmG<<%PxE=MOgqP9qm$cxfPm?RV)XL%!dP94Z?i8lj<gL!CVN(y>K%Fz=KqiDuOSj=ULEVh}=00vk5zIT%im5<lRc2-5rtUjDmp4p}&^rt}Rno2;A?9LwR1g*|?kiHN9sXv1M3Yebi^C~31*y+~xDI?}M2ME(KJ8~@+l?lDMeQv4lelt1|BFkC8JNLBm&Z*AG7Tg)jjEL<teBj<*{Cl2#eE80NxHxTu9_b5?Lx{k0n$HfaSXaX+tSz#MC*U-W{<Bvm;J?mkA-?-6=8$nKdKJk86VEORdY;*|$;0GxvL0Pl3B4IY4GVxJBrh!x44h^@!7r{=sX)+3xSu%doB)MQ0$$im0G1*Inb@kPl=H9xcK%bE0RcM@6vrwYQ&w82bj@fEb^J%n_YIkj!VB04EftUi0|9~6*2GyjUqK^aH^ZDSCVia1tmCsxwk=_<b=B)b=6Cz=Khjc#Y<Ro{x;b;YaLM<!E8oW9Vc>j3fbJ90bB8<mpI>UjDOYtv-EEO-B#6Dra0h$(o>H<e~N*>H*_FjOI#sWdlE#&0cep~59_s;G54(f=5Ly9gy&Bi-#z!RWeAALse<}=cYpG~peVS>h#s#+fZ<ff_*AcfmFDbcedG5NhB-zBWT1>Z3Ky%~fp=bwG>ae~DHPb02_PW!p9TCsE2Rl>iBguB9D#Dfsvll&v|M#IxiIkvh;OD7YAL$jfY))gYFd19c=>5~cr@SfK68W%8*T%j?>7;50f5MmUd9M@%-H5bzpm5m&lJ)(X`Scq)?chr%VuJg`d2nABl03n3JZFMpFMIA#cG-x*5WJb%<%c|V2>d)KT^BD)i{x@}Pt=HE9ec$K<$h!EXF#yZcM~YD=rMeMt>_ln>dxkzMo1yxHw`q@8?uxe~43r!Yi8IJ5yHyjV-|*8AHU#=hzRO$QUtvNcl=xX!N9pr3mO^aaUc7-K*X|{*RYmJd{h2eyp>i~83u{W#6gst+pw$AhCYU}&e{_HJ`N-3f040`elpE};&@v1GMhS4v8KFH70qtT*3=JA3T*q09G&w@lvw@Sb&q)c4Q|!az{}FkH?2j+ME!uO@d^d9Qp1lBwF5ZoK4>VPJB6lGJ1K_W|W`gr+x>5Vb`>V7~qL4!KSD*-CBn`=3_r0NNDt{L_6vB}{W}FIg?0YfgJ#-H>PNltF2}Zgj#=_2EGw{qD3bU#q_^t1f2fH#c1ElmJ7K}ES<1qej^*hl=*cE{LD+IId0@_~-E{0hI&57p8kOm<?nM--r2#~eIPOS%}KmJP*x!Cdlj630FUINW2;FyvmF*$L}3gDYeuB*uF!z01T1gu!jVMPaR#vJJaa>nT4n}WLz0q&ODeER)&xkZ(mENqe;0?8BK(Ltgmqey;V&Z4d=WJO_0XHQFyc(gfHX?WW{oi8nO70@@1u`#vCD<a9=c=yNm#WP&75k=JuM@@np4OPR+3{00Qwe$l^kPpS$?-H|)u~ic6VU{CTAU+|mn#aw?dkY=uKcSH@<rA>7>Opm}8B@)iGdNr&*onWLORQ4CsFVvBnP}9>7k#{&F6_TKLaGr~gs$>lbSruitakR8KoI3--0Sz(FblVMw;j9_^gt=f`_7Ef0x3(T0bS==MWH7)q8>bXc}5;vqBKDifc<NMJ90$jIMmJ@cdn4St4>`6LxqpwB4o>6Ukh^A16HBbq}|g1@YV&0xd2{;_uh($-Bi@CVVL7Z5ikrTO9)zM+gcnB0jHzqIJ&*r@Ochl<Um5CtqRBI0cLNDKT$UU8W;YICRYMf2?T-AJ4IC#^r}|3o0S8)5^djsm#uxhlst9k7yeXS(CWNY2o<|vn#Ce(D6Ez)4^|i(fvD5gM2i%1)(V7$=h+A}quzZ(oRiQ>+)#w~kMfdx5K*?noLRc-+UNo<Vz5$uH+-(pK{bC@4>O}lgS6JA*oL5n)lgKE4@r(5&;-0H46UC)|A-1-ZXxOs&|)dm<?tb6T?d`IE$1&AhFPmGa{ALWS)<2^Rf3gJsX3s>y+9RbF9p}yYohsMox#ROut8$7E|HdY4R&c2JL_pM^ZM;L91PmKvTX1t#`)sTd4UrZOchh^XAk&BrAEOgDNI7r0f(dba<snK{62`S>k0CK*)sLNwno_5fNle{iCoWEAdqSsl(<tqXm|<zOA2&8nOtMNyC*L`IpU4)?k<8v&MMwgrZRf?r%Jrod=c1VGIsHaaLr+4^^`)e)$*UpG|tIGw~bTKmZJwu8OFC;3qO2t-+9}`mtJ>`Z4;e45yc=98p$d;ZEB4IZ8tQdXAkD98}kU+lYb7Gx61w_qyR29CFY-H)3D&&at;B)dJy0bo)LbU?S@sofPhe$je|gZdy)QNPDs%G08W#(vsi7{ttz8w%2+T#BpfAvwGP6HA`Ed2trL_N_J*<Jq9-`fCi&9Ljl#@(rRECWF<En^P%KH|W4Yn){RIjh!4!gG$U-}4xUPKUG*Eu3>Lfn=YEy;iY)g<kVj%2ycYp|{IJ%yI{HC_TlQ(HB5_zSAM+lxlyh&l4p%vEAnQi-xEiaOn@HL(uRV;Ivx`U@;-A)plvKTi{WuLmdCtGMDfUsQ<a7t|d|Br8Yk0NMqnlKuo0>{w^@E~1!g4LX=#<kkUv^nz1@bevoCsZ6?^5cF1hB2G1ANe_od`?Lv|Cb&Y>O5P)9Dg~(1GG!1YCH-X-9fMVFuF%wNuKM_mLzx(@w|!Rd>UH#w;>_NW#n4ziXuG-C6gL(7M$|i)&ZyV$h1<$&R}<GfP}$?=ed*Z+(EC-!f}#J)Bzy?m^Z)EI0G^7=}qZmB$&N+opwq$*wp6K`G$Y<`rR}yD@qegE&q5-QtWxnDif0q$-}^oY2nk#Y)Zam9<5*hskQ`^jBrwT1%uS98yCQ+oxHTNtt_hPDC0{Jv4|0r&S&W|mt`vY;eT@&y@@w)Ea5fInCuz4q66a?-Hc--X2uzW;b4-#ENeQpN)-p9ofi)EUIzA-F8|xcv{BrA=Q@_-&ILu;t$g9P8a4s=boP>uof)zb%k4q<r~6FptLT%`g;1(*cvUKvTHONy1aK*!gqp`M-ReNyH~@uyKERxL5y4$I{4hMU<J8#Nq)Mkl@0!DEF-yaIQpYW#NK|+-hpC9+0PZ5Z1{@WYwKvE8l;G_e=Z!D8FA3%%l(Yz@uXV`@tFk)zm0t_p+vxw1u&%A+T=IFEL_cJ;X>fGXK#t{D@`mE4MIz>i+n&?7?Ue({pNS`YHcWvYR`D7mz8g7Z02HqnwTrElW-?~qrGl~GXs8{Dx^9qouXy(1&bxqtz@Az2>C?HL7?X_#Jj70@S2KV2Dnk;n5`4(QPqTL76(*7&<STAT3i>(J?J;;gGzzg;eD@s+AvvY3Yl}Q8DWNrpH>O>0E0>(gqUCPl697TY8X+GH$I_)?jB4Dk!{PnKsVy))N;Qz99;;XpUoHx0`9<1{$a(%R_?q%}8wkqGxtjhaEs}(Jpb2PIH8^fL#9tWlB#yDytGrKC9aQ`bk6NuweLlIsE=1XW0pvC|7zO5cD@2m<yZniSz-876_NlwO`o3&|luQnnei9*GH?h<k=K+w?UCQ|Og*C5OWmR>spm%|HG?#?T60Du<!`8AP9#yWZvhALNOen-y*=0~>nJezMRb#0M+KAVNm>VwdyzmfL`G#!$kx#KYxhki;I{Y`qRuPAS^c|Iiq21u56%^wB)wvKB$5x0Pb}^D6ta>WA5XR08aWAwc9ffm^TzZEc4C@PH((fLK&=O&qUIJ>x+@rQnbGe1=d2FSN_wzD$CFPwLEnv&Ml_;eYf5;oiM{-XBiHv=_s`if;PnrWUp&%>L%%NqZUwc=0rXrJYNzi@OFJ~Eib#^j=$TXZY%2XvwfVE{@*zGR`EJoSu<0WEu>#3Wl{X&<--P*2OkxLX%V3s?@ztO=_my-7N@wcWvpB{LqADX&5Ln|LlB|b%r=my)tSWKvFgEE(5rqyH^D;_Prgus8H_@)%2zaYu>)5#g<E@Pcp*J#3xYM!+YTIZBg*V(jD@f<j<9y5M07#9TX^Kng-VMc)<awqz7eIStvL|}qT|El29;)e;&oO5x0R&d?&<CxAGYI%nL@5S1R`A6btQ>sb*p>j&2_;oKuqg=(#Gqoo3R-6cGQiE4R(~UDS=Ci$r0b^|yB6(8)0dcDv*oE9C*GT3z=dsqV5QJl{=r~Jo;2g9#h4Cl<lr?*S^q7#-bZGrmhf-OIC_}&Yce!2pLOa%N*V*R)2G~j#d=t{~#e&_#kZ-_0QS&R@&tzE!%9kai&wrFFMR0|Jg&iI<nS2yX8c<&~W{Bi1am#v+=ml~M7^M?YZ7=U+jbHO8LLAc`rIy}r&iR_YOU8fl#|wgOdQYhHB@htAq67;~Z6@Y1;6b8bKotl5<QzfGSIM7$7d?M6Dwm^TFQ=MukR}g#y|}MC;a?_%?%nM27Q8tVaV_!`9)r3klG@?Pu0QIC)br=5b-g_qx!_t8rbLsAjdqM2S;0aQEuFn(%p@q5plCBJg%4f4qz491*?Z7k7)9yokL`hzLL9!DZ^+jd?~MLlV{S=lIGji>vuK;w{0r~KFFq_dZZ5{yg5eI0A(dVE2jKz1^~73j#IjKeJPgXAiIgw8iLS-keaV@f44FaVwP>eT9P(LQmY-G~UaA)cIhh;o1TVmfw!W2B6}pD5XfNE>>74u8q3esS$^^CGcF&Wt<{U_cgDn|k7`<p9esv)MkWvRsu~St82s;6-c2YF2uv!K8ZqaXaqw8$B=CV(%e{8Pssfn$z<^@;f6bmh8+*+TH9vy+!Cl_5ESG(+Uk@aM7{MBCsQcLv6gM-4h5Okp-phnfslr|q(Y)7bjg>x0a<QA)1nxJLO2}o@$qCu34%y3J&jCi2w6}v^xbIYt;Ndk@l#u{{mersk_=0cw!s-<hX=Z=y9jEHtjnMs{T6$H2E;tY$%U8BCPJeGDfs1wNhnYEUxp0Y(NTJw^8=mx3`gmXmT9Yth_p}Qm*XpTY#9>Ot8&q6bfoK2KEOrq5WI!?c4KgSU9ci6Q5r!?5d^qQ9;p<c10s-#DP(A5vaay>vmi_&SJ(Y?J;we0fPJI}EUf^PB;sJ7{#p_f3Xp9WKOd^5YzAqMJ6(I&xHTxW0Sq&h0m*r^+}gIwSir~9{*Sohr5xmq&1zs}gHD&k(6f)w8eoe*Cwq@0w%EU;DICwY`jYog-F9M#1bhd!XKQ75;>MQ@{m{m>xqI0i`Y8Db+ne5?uM>JL@49(Im!yR+UKnia}V-4)lxJs}8>0zA@V-d^T-rOInf(}1P=2B%r1&`IhKponQ2OF#ZTqrymYHvC<Ye`qRHLo#Wi4LnNtwI5z1VCR6+K}Q3tGXlJ&BjKY(&s1^jE5Nr0-}>wCb;vQ@;Bijt8ma`ST==%(1ZMaL>`Ve^0+<kUj_Fry;uq+ArA{{ra)6JD9rt|g%EY}D*6%sObeV1-c}z7V>@Qa=GEs*z1{d&N*rg(I{0QD^&z*~F7{K~n#gMO@`fYZuX7PX@i8=-sa#iCz68?*Cm@<-T0CScaB&&kc3>M|^X@>_9a<oKS4K_jK_F5W!nvi^oVYgR%f|GTvm<4!XUaaQVck%?4)sikc#pHUR>{(b#5W^gWR`3f&mJtLn&r$_j*%g;DX-y;{xsv~LdoG-P%=bXMU~0V>Nv8)$OB~{IgR=U#B`juu>q)RiSCbk;d-IiDGZjc<v{z~K^B1&L>9q|j=FGw83wEU0hfDnn6ybTt!+6(^8cS)Lu;Vy)EV}Z%M4YrvA0fog0Gy=%+R%X+ESS$e?Jo1(V6f2-Nd{9A65mpM|6IqUc=6-bEq3D6d6sdC*VL1)Lc#=?n`WUXdH^p=3T#cF#X$e}fa=9Ey{Hm1&n!2YMbqcvHcKA0dKFm=7iUcg_v(%W!x0vi#Y??cR*v0sBv<mAtubHYz~j`DirEP&aNz5am6_zE17f9bY55+q3Kt7E5+5A7!@Sj#fFWm3OUdAcKtay5iTU`lC&#S<$`DoSUSB+|m_<B{+%H7tW|y8wj#v`wuWpj(Z?D>W1lm9PN6CxC23Z~4P<S|g@~T}FrVNGoll!Y_A}Zvo_0ge(^k*@C|M{qy2i(h>%KxGa&2NGH(A08u3|iu5{WA8~GjWHHWsBvDf~*`+>kP*D@g2O<2B*}HePlIa2zPVD{%y0Xb0Oby+D=FWXUq0^XJmQ_a%eFXXF)zJ-fW)nwC(y&y-Z6u&zDA&pwvT*>={s~DNwpDsr=1N{c^S*C)f$?T`y`U!i2aA7^#mQ`H~y;E<$JQ<12-N;s4=5qdjfnwwo(-Lzgmun;Zks!lNst?@FZP6u!CEZE+;_qIIftyBkQEv4ATl=rEbWAb<f;I4(p`e_LH5Q-%TFAj+j&_3qyP#{wV}n?*?uKUw-?W&tHAX3t<ir|HjZUwG9VwvZfDxhIV-0z-X<?r!|mubb@h%9u>LCk?Dvw^bu^AbU;^<F>DNXElCu4=hZE)6a!nN1+is_q|wOlJ1U|Cl4oiJ#Fjx@MmahjzSHYGcGI@h7*-}A;EIUN`K`EH^K50iM`Q914-2)uIh!Nqg}4SOoe9!N5FQ0_mtJa-dU4Z1`|uUA=yRx3;7l$NVB$AJ36BJ5!gR!b>%JzleA8veE^Y?J-18#*Y1Ke+5Qb~$XWb&1EJ89qKLma#6#oF8)y`R9c~&$Z)T5LFR&iZf!|%EL@ALX?xEwN{<=8EBV}L$&7~{^HENWC1O)5;4rW1er<<tu0f6*0$h|~Vv|6#Qj%xAshx>-%NNE_*b|ziP1;+%dL@e0hp=*YGcZwhjLmRycF3N*g57#Y!jWmeJxIZ9RcZWB~$Wpn;NFUolFM$V8w(Py0wIrY-OXyMBoDLsxbwCh0&C>SFC5h6v-<Q&%U1{*Yy=D`bkUR!^TdZfT1^P3Njp}dy{Nz5Mk=Pq-46>8GOWF^;8|P&!4xo3KOflYH5oY>$DW>fkFgs)ROTvSfVaAw)6PL-6YJo2r|MXcLUdS^-po4W2B0p+;#%GORIAwecZbB-#)`p*lx#WI6i1+^*rOEn(U>7n;5$kIP&p8Oz3i%ebLF9&UZ%Mfqq4}=60<FR4?uD)N7~l<r7N#2@3I-Ec1VylflTOckUp22MiWzpFq@6Ba-swv=r-ZN-!i1-A@LvxBn-D2iJ%je)aq%z#1T}IVwY)sR&vRlhp_tSUWhnd!h&){Z917BDsePUP^vWN}N}X*xNlLF_9+VCp=9wP|9n2H#KnJ2}Vgn-h0|Jr&3(t?RQQI3Fdl!G(WVOvFW-dvQ=6eJ&C^J9xegr2rARhs9l>RXs&ht|$Nsf%~^-R9?qrmJ;#K8s{@%4gGLS2m;BGovWf|^BmG!zh}jPOh4B1o&G;6*>k#!03CuZdbk_Tvw0o{v?TEW%J!kUI;o)KD*=7tlqvx6ur)#Khz__K-HM(4E|+@S}#fGfTGRJQY~g<XH<^i5N-I3L5}{FUH`m9<1)Mkb3Ola0hec>%4lI4|1>dk^9>|gufCm@D74~2)&zfGW`fFXwX{5Li7)5EhPU(g!J-2U+8&#`Umcbu(7T^(+kz(^!$Tskt*>>OmRT6)$~W!yx-_w>YA+i(+q+VeR|b=si1TM|HS!edt*eNcdHJXmJ~eiCv_OD)E<@bbc=&hlr=%0+3{{A9+Ti5XjvrB{w^+Nnt$?}128Y0CtLH-Qi?i)g^2!8*NFj3Ec0r3^M}Y=VFZQpzyj@rg@G-_#*_+Hbx`!YV|6p=R($y^a(|yBRR2jwLYf&~tTc&_KXn)*?dH&DyrGaTzcFD=hbJG<iY|{j6L23MSFW)U@-SgxnC=qh$Jvty;9O^?hwmiVl6o`xOKg85X}AcSSD$kWBpC2?z9Z|R<tm_(*XiGyf;uk^q!Rk373|)k0=GmyBE-oUX-1xdh_n)jr6xzDh>G6i-VRH^3}ae(T}I(WwQ#|lxoga#S~m>ybCf8X_l!i|jSikV*sYHy<s^$!TVvA=YX?qb1O#38#Eh*kp&43_$Lm=ycY3vyYDp6V07Bc$NDV`;hH(JjjLY^o_;inSI~VT7#Uv}6^#ZpF*%=+&j$BHTVtZ-PF`AKOuvsafno1K)7@)x}gXcp20k!WESoJ&>8J+a+E-V<&`tK)$odQJfLFFJ?zK@;O5NwX;9jXLkWqJ^3^a@KPjk5Ba#n<v%43GoEQ6X9`f-!TxPUT}&f;sPHt8o;X$aFicIuWGJK<APGnXT!8<|8aBf2N=2&{%Onj|6S0K;as{MH;s9&inZ}u1$Z^Ufy<d-+4}xr6u4vl**+LOj3pGSa%MW6xWH>OSX;Zs_E1`4(wFp11jyNRRdr{b~O*i?SneqW<((EhglOAwsN|tRc&7f%?@Nh@%1+d{1WYhRSt6dSBhHcq*&2zA03eaZARJ`*&&o|tZrvSy}022>Sl&Kk@>nRX>}t8=paqEGu~~}UVAe*$8fT}n2()Bi<?e)H0%q`SD56TV;Hs4p*A^n#AFeqCf2V{Ga|C;a1GJW{*>ABYDa99|H~e)yG(b{O@Y2dY(?2uX37$P35zQhIO&|7QO&Kr5vwcj+1lsgo_Dtzd?go#6;53{D>RSUky5o8zREjWymUuD3xDWG)<2ORhz(!0bO$G`qm6j1G9HESzmXrOgEJtZrVqf?yVkf}AzzO6D&90grfn1m#2$0c;P2)8H`8mId}Ya`iyy`vS~tKGXdCdwQ<3$bpY6?okN2Esql@PNLa_W{9Fh*G-Nyi1EM|&lrhop+Rb2T7^;U9D3lF<~`jxotgPT~i6LH@#z1u36*UYYZp6bD)%~Dg}xdq*9OZ|wrblg(a0nJdpx)5$^==bvi#Ovo&TC`4KLY;Y;Mlf?$^pip7en%#Qs8~K#BIMJi<TcQRYGo5?{K3{l5)%3{TSY&1w-C_Ty>k?dgHooP=t=%p{c!SKQMaW^2_bRB0ffiknFEAW9Mtb|BO@I;#Az2)137B;11+NP8{2EB4958CY2L-3woQKuFx^8GDFQE^4}brTL0kS(R9*lvgS)nWx1cg$?+Ttu#R37fco*amZe_4_h}{FU&O>Ez-DpZ@S`xhy<Q2+%r7gzgHJFx5qk{)Eb5(luSDZ4Xalv`NvoSKhM34)nGZ}ttuL6i(o-&7z4`(J#IW5?%u^Lh};Qk3YVBKicL%Bb2=SHJt)Eo_tXDEi#c8d#rE~jq*S_oOZ*c65*>18*Gt%7B?LZ}_Uz;kryO+}as24nxa1(Zx()Htw&gp|Q3?Fwf&$Lkw~xP7Nz0&W{vJ+Z$Kb%V`rJ(OFs5xMt`=|7V`NE$GwfI%7kA7cWg5~#t_{9{`-sDz#M4uwvl3zvuweaz&6qAo`D?$}qm1fi3o0*G*!`c%txYq_LH$t%uUa`v3J>i|J3z_Ft40_|U%P#M(@>G_v2`t6`>HZ*563UH_(I*9CxL7^QGJ}ZY{GY=nzF+`(N!(8u^xTgQ5HzEpWSX<F+;|OLKA$Ug81H}D*L05%4bHA9+YupHN1KH0lZ!+@+wFV9x?g4Fi+vl&lxigf#f-O+q5HJR=IXlo!qsrF2(}FZxU(H+Tc0QB_ctgVBFv`^X7-S7-fr3Y>AHAU@2YKoC+QuIl%Do_OSn(2?vmPa(V4xpjkx_jVdXl399~Cfhjj7~|+U%>PFBl>zvnKRRS9dT{6|=B?s??*%L?i{eV-9w|Tq8Q@3#B0tt!c0Lj4ez$ZsOw$@|ThF4{cWN_2p~wJbFFMNvLY!u1oj!EMni6iGP-(ngl8bB49@fXf~>=_x&*+l8#te?GpFacY5|00pJ6VrOD|FX{;Lr)YI9CJ>aXKK70#*98}R+^*wiB=y#le^(PF*pNF~PWEpcGAcJhM_fX~c0MnTTNGsjqoWFe!wNMpl_YE_Kz%ZiT8B3hpnd5B!7vst)kr8y2@QP+eX9B>*X(E^1N)pDmRNg1)?<P}dtdtI8K}MlLMZG`a8)G<L?(lU<qZ*_dGX-0FIlGikY0PEsCN4x1T{)f4c=ifw#d{4Duw-L2Mdz#SJZw_sd%w0Mjl<4<F%bkNQV?WLfLi|~hz3AeMJKsUssU(Qzx&x(7jSmZzBO4yFhNazlQ(BuaZ+g}LXwJ(bD{S8c<J)UvLKzC9DTTkpz-?F7oaEGg-_;ct=3ZWk3B$X8VLD&*z#Szq@j*JX>EY;8;pE%<o{&b3p&Po)HGTw^0oG@xd&<Ozcycp<XIwn#wTti<OA%)CqL;&(&a8@ipThiL$Q?X0M%uc<2Gfqz^o<gC?N2|Lfo*M@+EM<k=^R!mbZ>aO__?cltuNZZi7gsWRp5=a`gvTQ^s`71l@tF4#8v7;Ff14cKEa8q5dsOH-cz&g!EY}#&b1n_I=a1=!s%8g4<U0*{_~HgLU@9>SGgYWR-CniDntAWAoG+IKFf!jfN~@*SAzE@4=kU_gZ@iI1rA$`cq;x&(oKP>uWS=EKDHaYDgxf#wJ>vsp&Z@W<i|X#1wxQZCyN?wGANS-{!A;H`jp+nyX8Ui-QKEXrJ4E6?|fLNgAP=fSPESB#la6G}z;E0aPeZGujN)3~Dos;4Tnx6$pC-=#<d*%fYp$2&pRScII_P`}Y}6=NLHXfmlO}c;T?XER>V4`L;9|)GH*ZWUE6~MVB$G)SGymKiwaueYkxDc-I)dQ1p@zihc_~aB}fbNMgj-!jQa@?m7%Jfx(({5JF-Ifo0vVU?dJj!-#Z+ugAs9nwfSTc^Q&pDrKN1U?mnmNJFTIeQ_1%r$`FSYQ>p8o|zV$qWwJswWlQ>xmxh>tMT0A;DJoHmSMna1@&0QDf;{VXdM#kZHUJC(MhF)6aZW!v2@H;7#(1JDb|JkiO}Bv>mxw|V{BSQW1^O6Ig+)uR=KIY(%KS;gfAc7L^wE?=IersEmG4q*~*C4aNed)ehg?DY5ACl1OqTGbG+&i07pzg*!(AnjZ}tIV~{_-pZw&{dgWGp5%QD6cV!n@^?nc_WS~ybzt4}5c0)HU=2GcH@i|Wh{ox?uX5RyC1mWyJtLqgjtsf{oQmysnceLz-v0*0Rspx<p@4;?kEAcXxNYrZtf$OG*mqNOZ7FJF_cU=*VIv@rjwQ!0|HzZN?Qr#bhiC2f3I*f$q7)}IcVBJ;2Uh?7H*?}5ns#=Q%-M7IxmlSL_Ftyttx~Tg<T+S7(qpsBVaM#}VgUt_ZVw0}hI#z^@_ewNbtN<my3=v4IL`?YN>G6Vn^?jNDg=%;&%5zkMDE{XTM<7=SN!H9+j>oRGA~TH*q(>jvC!f!cMKY5=g9O_1^_50W??>t4S-5leU1&MPI*X@RB7uHfsnMNgMy9k8j8O&(=}`cM(%pe(3lgI2wV|HTq<rgRV-3rzop5Hv1sd<sW4(H)Of*ZW-GzWc_X21<72fEGU;DINrDnhbOBvXsP)6MJtjcz0*>i^~pp?W!;U=AOW2ej!+l#d|)c#&nhRmlDsQ@pS!!N>RBBd^m?iK=f7vPDcM^3_*v6uRO&WM%i!0%jEONBjxRWSj>dfA+fQ+=P{t{X-EdU)ahN+ocM=P2c>Z-SHN_maLHr>SQefl-pn9%uaaf<^XE?FH1`u8uGi7T8D2429XYFm+MZ#i~ctduKD%)9*WxMvXa9xK72Stmzi+yU}Y#Yjko(3-E1hSlFvVc_0#T6v%}we1SHw0VT61-S$sLC9hCWMpa-EXZ5BUKf;AjB=d~J_+yi?MI1YW&>1s~)E1scGTl>H>B~_<%%Qqf(SD^ZD_7sNBzD(g3Ln4I5l5mX<c*}_^faywW3YY7Y5i<O9hrTE#Qu&&n_)syZ7^Rb_>jYiBlwLH9VFkXgDdV<>qJ6V%i{-PM(l~!a770=9F18Z4cHy}H^Gr9<JLh>I95#;ym%ZI-w?g0ibMnU=Hgx<{keIak+_LQzrByAFaDY0Kc=;N#G%8Oo6QKwoHrPm9@!p5eg&NkN94bvO2Y+=JI=!x+v4JL!on|BM`(P+ipLI&7GE<JN?_tr%Aba+9Wm39jev8uYIw%I*l@4Ph9_bKdD?LO8`&fM!LmgI<92E~Nm1O=Nt5y_Hx%!US*|HN;24Vo5%72scE6N;q|M>+%v8*q5E7uhaEla?xzb3nd00>5WTl-Vx8B$-J-sb&OjM8=?Ch&~Y?Gnz<og)fyfHuPTT=PCSPdorLsW*Z>si6F{0%w^W?`uM<F7^7_i{0u#M$Oi1~X~ThuG>p+z=4g*+!cU*Z1d>zmA!&m=-sV%Sw`tZ7tp!B;Vkq2lDd8<S*&=lY&HU(k3!{ow0?Xv)6srz|CIbUsJ|6Xv}8!SQ~S&?F4I&YDtUtC?YP8t(V!2)ThA;{5}0(7a*WzP?=|dE}oV<F6OUrm1d!xU>x3}ZjQQ;#SioGkU-*-(j#(9t%x+dHUD$_%NK1DT{V{S;KGBbS=2SH&DI@aGoYadq;wappy^b%P2=7E_YYTHoUgJki$8-~npD0eLH!i_gF)cIsPi%88~Xt?zbig%esi0;i{Fd68_=szgw2}&j8sC<%m8@F87W0p99-0bPldsccn02HD%#-WHWE_2&xR~6xYT;lvAs3hT?6MV*gmZu*p>8@zF1cx!!)eC0WO?@M7Yz9z`5P&H<x3<{Pz}kY^5q(AN3WLVDJ?<F)E6w9-x$r821;QYw7~6<x?Z`ontY%d>EaBb0s7HjL3`F0kA^TJOEStM+>oUsxVct+|$FmYbE!w%Je$V=pYoSsSguIY-A<b7w%Jc;{fcHC0bME5*lJXy#*cDENdCqG-?!_S4sDu-6MfDfQey*t=G+wia{C~A~FgT=cw_Y2x{H131!b_kOD2~QfDr!=9Tb@PorqMAm_5Z!<>*0{HNDg`scU-to$8!NV`j$3=?oETUD2QOa3<e3i-LhS#7|xVSI7~cl#gB0@#;{>~LBWl_0x+0MjZBv!7|ghhwHmWR|CZZpE}3-j-gGp1izpcs;3LwYoPDqigV4^DN&y&Uh$YVvLPE2YB@KFm?gMSUK?g_c*z9^7i%lDi+>2Q~wx<a+GtBR>IpLc#|9xwJ-L@|M=O+X(%&h^a?lIz2K<A1Y+?Ap13QBH0O+ng1l5%u)ZY>b&T)C8JPe-A$$}NYqjZ|h$diaA9qDHl4ve1d;$y_R?>?*kpq$4kmVi^Ze<${ML;~aVUbovU7aG!6M|=i@|{LX^>L8*wX|bChF=TNNPojwi)gaJ)!pNrBuTzxsLw$h+(P&WMG-3e;K}I*e!dtmgbf`@eb%iyGz66vFFEKS4ek(tTu5=Q4TMk9fmjuU!AXfl=S?E+9NX&OzWc{BN%*C?XOnOcS85^f0rEbSaxL*ILHPfBZGz3f-c={o^SyVZ?seYEtB7N?@Q2f_=@BmEZJVKXRt4caJhX{QZ$Q_o7s3+1iOx%!B$tBO>@}4?YfLJ!FrK1jD0%5Qn&6Ni2T7EZ7MvkX30knckLft}AfiYTwQRwd@yy1h15wRTOgRAWvZc*!z-tlO?LRHhbOV0Z2tU=baFzscy^e%3EO7gIo2q;l3ex`+749GxGY!RzNyDg6!cJG|#=T{TvJ{R9?%rkm-nAUQyKl^q^VVvL%nG#%l3n%VT+l$KwKQzqdG>Y~!&UQsr$6am@o_0k4Q<_E#$QeB%SEW8Ns+0)B3SiglA4D0B|<^78MzuqAbO<sBoiRlb?CJ2sBBeW$I+^}{46Jn^;0akv?Eqi0#|~_VyG6T0n&=7W@*K7aZYf9F<7WRMJ|ME3zk?`d#|~qI2j*T0+Np^vJ!xVC3Nq+nw!Y;*Esh<&(Sf2+1YSKeU-~F@I1q%epnG_9cj-&4suM{ij5KCkgIE3Dl3FQINH4{wAmOAZm=)OHJ8mQq8hsq)HH*MqR=bM-g~H}wU^A-h2g&Cga#YBs+9DOj!l)jO?-Z=(K-aC_!|T`-5_v&gae0+)8^OG6$Z$$>>bzgPSf{^8;m$`mAvlsfD*izjDqOom<Oi|KWs?kOKC$$E^wZWK6@#Tl9mA-4|xoj%|tU~0LMZ6qD-2nk{qmy#FlQ9TXv*n*_+X)YpUYFgCRz!fuZK*j2%W!u%Z&KL8d*!<H+XM*U;0`#ibXp*4{my(uLMZ$lQ^myfox~1OoSBxMNVLavMF}v+PC-4|_|3y<bGE(V>U}$QU&E1#;Az(d*vNuN+>@MNEyhwuyqs_W>G7i7viaSRh_FxZeM^-=cNfAw5T@9U4`M+nP!e@6aGl6UskSen(l9Eh4xZ4_qG4y4z$VmkSxb!h*#LymH@mI?~}vLg`X_eA#8n{Z_`x4kqO|cY%m?Q&aQ69xB9-U#05dVJL;f@Y&j=sG&*>+B{KeAZreZEi!=<sJ)jd0WA;#-s#WUd^WE8BZvo%^cRR~Tn<#s1p*+%?sU~S#J44hQ{(#946H@mCNPx(v^-P1mel3qFgLRCzwf%ss1`|x4D49coG5d1svH8q0<?bh+DUWo>gsVcofkKex)^NX5R@%m_5FBB^t%@k<XXT?buEgswTPxljb5ctbYHYTH9X=A=KS!xh=nKm;}5JZqF>SGi#RQn-Ku38VwI@LBi)F04AJTZqFDS3Y>FUnqTl>>sRK=2+X|E-=l;}e64S?->p|zWFbY<;EA9n7Zht{QAA)X_kP~^tJonV7`8~yTk-?_RT0GYc@YKjEf;pmvGA5GfhP=*7!Ot21lSs92HASL{1IX&XnkLXtFAu3_jIz3E$WY>*-p-23?u)HpO)6xJ)Wa;u7^#D<12ZkY8tveT)7L;B4@5c}hzo*t9b}`#X|Xs7x(=X~av{6J_g8K%eHrby9;B2h^e8li`J*gLo8Mjd#ifqT^v}wvFA>Pt5Y%s5KPD{J#EWYSP||U<xelegl^2+neY3frAB7NNST;q`LKwusWZzrx!s#|HoC}B19g+q#<4=g|dP(i$F!mxOj<(l$1_hwYl$*w2D1p+w8`(0UlN5$1%J6hl3!V#`NQ?!k9_X4Oxi;b(?g*evX^dX^-xw#hK3XNhMWzfGiV)7uVJxPeQ6k@#`~1wqV;MD>oDb5m5(zha#WGE_G^!5I@M%Z1lU`}DLiYgxAK`)K%JyvjTx(ZLouGPRPH4C>=rldVZ+p?!%VK1&Iy+2#=}jC>6-_SJ)`i1ESx?;QmH?bMnR-i?ZWl_ln4Q5$o`C(XJSu<QkZj2sZ=>JrGw_VFq7ve>%2Ecnd#W&e<o*N6%b<->iOs*fzoU&1>3R7l>pP}Adwdu&O<$<HJ~dkCoa5zf;#5r#x{j&~H9d*FNGfc|#j^jq@hW||9O7sv<~tuDycU92=!+s4`4pD3GSXvNB+KqMJ5OGPe%n12`0x-9z(X)AL>B0NfNyMkc60!Q_QBNw+awORc7$+38%Ze+xFPiXg8d*NVl$c(p3e&3SOgdA6j-DI6JfB%pd@uCsmH=6M;kRolR7GEkQUosb(jv!?M&V$k3iZ~l^E2hD3tbVYCv)}(maJ_NI-ge@5*Ewsh?ki0OefTui=t1&`G>lP0^(0Y*i8~O{h2_kKSZv(X`J}NerP7fWKm+5dWLlOPY>%nmVp!TX{ZFHBGnbp-P+t;CWN&-0#sKuko2zu7yRO2$MH5%*Y+D$<#X>hqne&M&vcAf39t3V`PpsqfcKcQ_jxK!qqz-7P{g}z(bW)J+y&K1jXghWe*DDb7<S9n!fUsZ!+UD>Y%b>F2%-I_z|)K<z|`mm(TztgK2}Y=OMn*XUXW2+Lnn47vPj-HphOFuJLgDt*q{P`BWv<7~p9;7%uO5_Q9}PY{j><k@-_ggl$!XJR`O;4<Kik#!4Q8B{g_x)Dr?;<%po`JP#PQBr-uC%(%daF=8<Md{cHUx^;;$8l7U%))Pg|h!1#!X`n#AF5wwa*?>nVz)pqCd<+nAGI2O*@UY{(51g`UOTLQAeQBA=F9i9IK{}q=yS<x|maxRwJB;8K-8z4@6KuKS>I52B$?C@gw*iCBY9?cb@a9VbW1>Vcecq2OtN6wrBTH;UTY^1Ss)>&PB0aTnB*)D1$pyR!>|W!kWo=gV3=Asli5Q)Ned6k^<=hZShTI}iQD$aE+Sf<;ogstJw%tW75+%GPST%0ZoqzALR)v<fUOQG(npGz#Y`JSpI+b6=fho5Wv$hX2;hFPPsODVOrV*NI;wc(!Vb0j{8mhP<?!J?l4}H{ejS;BG6NnJb4Go;=lba0c?+Od5omICxC>_BDKrpKdBsQzciMossElb+&#ulZncK)9e%*qlZdUA~NYtENMefs<r>y1A0TS=cS9-{!jHJ_I)(bISn?H8=9gV1604uxo2?Gs6@8|kf$K_(QMQ9~=h`ECz>m2;UZx`5nA(5+8V1!_LOc`pFYAOi|7HAF)P5EHYciL8s_O)6?x=JzfjrA8#E^6{RN9m@a^u1`awaCmk=G}E*fn#Ak(FsN@Nb+i+qVL^C}N5fS7GpR6mB(XkxVB9FCOc86smbzeZl#DgvFy&e~YkeGXV?gazM6b0vLm?<2^;|<SorxVmYj4$Khq9%-)(8px4g=C7!N0T%2POXfE_#5o%JOprTve6>i}CiAY_@{!t~@>yQl5;?NJv8<1%KUnmEZBO2D1)Pd^1xkfeA(j+WrE13FhQ@hkGV5w#0S4VX^E|LpT0xTn1@hwv{tIaJQFaRIVjZEbIwY(s=!JfQbNG9i*ckT_&2*0xeAv9n$-CsB>ZvH2%I3R<9cfk<Wh(QU49`NXKmBpZ^uqWa(Qn+-w2%ARIvnEZ5kSw6Cg};m^<7eE?4}v$>U$hbQ&`ke_KktqkcH$-$X^u1fDpMV%~=H?JA>f{e<`Tc`^ghxBHfG&lm(!pxYT$>4aq6mcXGww2E}u7*&9>c=EBhpH(44L=irfP*{v`$(80a8xodaKTZ`iKN_s0^ac=mbhW>zk7l1j@l%|huj805=&E@JNKT5Fmd8w;q?Mjz(vugKQz6Ffy;U({hg$B)+#b~g}Qkc*h)!9@PC=IdxyX{xSiUY7c-H01J07bm4wagiXLh+lrktUXLwzc8XF(D4K8a8h;hJ~G_<8Yew~+m8wWKQEiu0WZtnBRCy-^lzy}LEU<+RFKP2LFp)Eq#^>TTirR$5M{FjL>9%F*CBML84<6R<Z>#OgmtgJLFPpt?VG(V$!i8UufVZRO;Bzi8h<NO!C%ivle!VnICw!inR^%M(_r8x(Lh@V1v3VMRtQCYAZcIe0+2z-g%fFfEdn+B_^&Vt9ZxR&Y-5gVKRO`WmG9dV*KY^?kR2}C7)I88Rdxa!+FxVJMJL(b43V2T{)pe9#8AdKZ%_>X*<vFFi8>v{v2<R7vOoDhj$or32^5KM)C_8qOTcDmKTQ+Hp3jKre13~a0hs?MqzR2>XcMHMnH-9)&);l{rnb7w^WRT4)7`<2L8yEQ)G^GDDk`{qr*cHKmR{sxVs7cnVTg&(;Jl6{v9tiW?AolIw{ze)V-gZ{D`&HTA2YY|QFv^}l6{avGgLOM-#9)8U@m72aieWzGW>%`X{Mp<$VsTA8o9dDHD^nvedr2u5C!(J-;`+cdV$QWWcWtY3a?<v@z?4W{^^cSxla`V1|Ihc#Rm=~7W6HVrB-+CC-1=;!sO;utqj%TBwj)U+xS%Y;W0#0gTP}{ebm&LWhsA<TC*zh-vB2n%ux)ht0NS&d7qq#CS?SAL2Wpd{u!P+U^I?8v$HMDeBu)*Mp0pqqq-*4t**7tqQ`f!e>m_if(0ge=MPKmwDzyMhL43875-9sUQh2%RpwUu0AThN_SG4BKaWJ47KFm?4XwIMJ?`L7sPS>mudg+qnkXB8Yv-74cp2#?naM~FOGJP>Bz7OM^?o*By%#o>GWst-5FYdcx+9`1XHCisknLdUZyGQP49pF*01kFt;4GlM`GK{Y3bH1~j!nQ3qeK{?Ock&%_x;n6Wr7!QV>PSHS2#!CF8+D8!yDes0^M=dx?gDa<b_C_787Vay)l%6i>g>genRw`^US(tbFei~+^iSxWGJ48~ce#UZ`GTk_cg+yhphS1yLF|TWeZ22HIPN3!Fp_Mnq`0HN|ip!aaG`(*8F(^UP(HX`&R0{%~8y7uwSnHAN8_Hm<cPfylUtoC7BB^EXk8iv{NC6=iIUPkqGXb@_Y~n_Z3UH~n81KHO>B<Tp>sq6+=TeUpa82-;drB({eDS%x*fPiCku8V?+MhF~tBH64SMSO6I%#f|@2vj>`ChGX21x1PEofs(>36zvH%^(LAx9rLwbz;rp7L+hktiniK~Apy5JALBt|&;|VzujEJdi!=(ZU5(1u2n`i}U_LQmf*%W`&Y>X~ZGZ%BvVQnRy{A<}RjO6(t*lE%JQOK2TEalMjemH{zUo&{@)#EtD@1lSo??c2wnI@{tAm0nqTqV~R2TxdwwtU7gCD?Hc=@{{lF=Tk+9El{13_6TU(X`wB%FmXOk$n*uxzz42}x1K)xiaZTs$t}jgSZwS4|W*qrUfg%R}uix3~vbO<Fs-i$OYw;N3P+H1#Go3T3GG{=E(;nI#@jI)`K9YAkGg2aH``95tM~1LJMlGPk&#o|0QX>UC^O`zTW|@bh8wpE42OzOF^bQU#)N`y{pU4RvtsDw;mJ4Ij+1Q0@Z{de0g<ghUwPP1qD)vneIRpceUDy&PgvNDX3FD#ZYM)qQ4{t2`^ScL)aq;S_P_3jy@CGO#V>}8au90Y>d=?{hyJ+wXE(#;UfvBwgR47G9loxmC?pG!(e0DL$ERcqAS`Iyi$$J$V2k|h0nSb905d2W50J7bDN5zeHF#i3r&{?=}ew=1ZNP$SQ<b0@G1`ZU%qffw(R!M;jTATggSJm+g+9~y@%J7Ebs0|FRm_HR8$}Yq3voKr{765qa&N{&+YJw?(#vA%5&y8Y)x#5dncV$l_t~n6P&as956*$zrRj>^VdL&l55O5Rs=A-X)CcmGO#K4-l++g$@`dP$wjKL4H^c%CWup(p1HupSULiSF9kC~1E(t_v?m2lz5+(q5{IYA~J-<v{P-?)*LM@WwWxa)dy92I{|B@T=&YOq{(6}`vJzD;OH$7t!R6v`rv9amAYl5d0h@j0erqV?%b&lH24#g+{m6kmV{rAGE)cE?CYHg#UGSCdb;<WcD8I7`Adk7A!wMnL=1Ehr;zw*PvLYR`_P9%e*4#u5T1_TRHCWXWe)n5WOY(mTjX1_^e4{#y=4fGfzvQxZVQ4}9b~8Id=nbLrY*RSLl+6~w*cuN#%!AjB}oA1De8JXn7m)-muQ_dcON;0l^?%q%jO2}ApTB7ua_-s#q)@1)O%NkL0x+?ZMmKIS~WjdTD@;jk?526sq>lFl?@1t1SzBc}8%LSU0gl-4XvU=sFN7B_`j*uW7DSL|7DVftMx>F*u2PdE;})r640!7?C2<S%-FtRYxj#&DG#!Liv~N@euF=VHCapw$~G5UOep(w?>nT&r<GVv#XL_34kK*oVVQS+~xrdG+~BOU+3z>H~uX*P`vD3T&cac^z*kn2yhZ5hz$dCk`M`c~x)e^-g?=x=vw>4~znM03=rbYp5lk?kb~~5uESSLUUHR^zQt)q@K!SKy@%LfDB%;cwfJMCD*_w=sXd+18-G*FP4qJoDXIm0t8VTy2t1iZs2PlJy9Y)A$!>S4TRrKj@t(vge^HxI^j@nUen>;IaqS=|2~Ut30YXZ+Ng9TB@W})Ha~t2Gf<NzhmxgoNFfK>#~73FJ7Cg!@8Lp=nrt>zcz|AHwE7|c<!$!@K{6<Q2pE#aHxlLw@Xl7EU`JHN;M5=$4{Fi>8>98*>=Sijvpp(WgJi}zR~vU2%u=Kec08)hdXq#^7o1_6$n~e{0Y7YA36-hXk>wACx$^He`NNn1_557ZC5z<E_a{ZcZ!g_BRpOW(nc5S-L{l4UIG4lAKX|<mY4UzKW|S0Ar5bLo$C@+<7>Z=gsT3@mTJ!x6`9nQ+EN&jrbbuD=A|>bXI(YHGAX=-NQYL^G{L;tp;Uoouf>1W!yj*vG$x1(?%nX3l^j|D6j1bWWV8_d}l!(YM0|J`y5W3Spi3CS^REwJ~=(qEd9LQ0s8{5Tiy~66fiv0XNN(kIpnw8QV^U9Dy)19=|39*tWN70tuD(d)k8$w>BUg7nk3jlC1s{?>2p;ZT<;DLo}^Bu$L3;qei9s1$)kZ%G2dy2L0bVg#)v0>SVG!vX+{b+i=5W32Hz$Pf{6G%V9xRGjBc?ms7+nP0BHG$PxYV$7pB-`mLEh5N0Ib==AB_S~pUW^&aGq*AbL!-n<_%7o?ClzaVhzXW<`Aow6yQqBk!|B0&|B$DqZ73#_%>YI*-gN@%)wft^I7l!<iXS$Eg?ynu(P4|00Q-w}2P&Wo9^i{atIaAA8?>nAw<iyYV&zS*{-oFtXJ2=r#KN|MYG~;YQp#3y2=`G*Iq}v;-3T9)bIr*EiVvNfuKqCdACcEB%`M%6IYn{9o_adx$!6`1p{meh7-|(us9F7eipMa~cWdECvi;?i&(hKs?WZ<0p@hsP;M5{wR6gK@rof4T{}2{#FyZ0A^ltdfOosIA1pk0eyLewSC_e_$cFYhty-=yh1qs+OD@c^Sfdo`1;&L8?-@x7KT008_`yuluCb2<)#>pnAYL(y4vJ(yuZd4LkYJ8W#p2wj%sfAXKx&0h%NF?MqK@~kP<T^=1R-MP=c%i;n{1}5qqt=i)O-bX==0roW+~`9!)iy>OF(krht6<H!BlF2kPIdnJ9-^<BwM7*m=PV=*I-bI=9SWQ-h<OUGr9LrU=|;YDX)=B6ZmAdyoQy&R%Z|3AQcSa0Iqu#0h#lJeYBv2~zA&Jy9#8v*VJ)lcvtYSd`HN-5Cega|7|A}NZ)&G;oq<3MN0Nyt;s%~590sPt5BE@lo{)h*-i2S0^#~ly#0fIA#`rQxCNrC(i~zED>a%aC^{P&~#!Be_qZU;1qo~-}rRb>AH~;|IwO5t+MpT8K49BRyw@?E~a_slEs-<79K?^^2C1)@UMHkM&AsiU`MX*H!^#C{+G-j?(WS<ruwvqBFO9}aNlm&0hr@w&VWg|!A=q1rLicAKGYE>KSL~&0`gW|$8DZ%u6;edd`=cwxCno}yQhKM2>3LLpC;5>{<-Z<+aOS>g}Wfk)neM1~yZhO#?pAO&qAy*IG&J?e9y-mJuWiO&C6+<MAk{uAAC^Aksyl!J5=i85G&hYB=2pB!EOlQ9#D{fZVMl1#vvWkz;M!`)ng{tn^?O*{$dN+fdxD_d=IpxkT%dI1nD|M#t_RsQZp#Wru35rZkiNeOmuVJIhua{p?I_9;UJ4Mm!yu@I1T@ck<UfANnP&3&jZuj#1uP^O#b{FXm{ZOej`{Eg}K+;&Fd8)sfL9{KuD%?XJwAM^t>KQ)=V9e`G3pIU(<xGa`2udtWk*FIOV{n><G-$;qF}%jc>cgeHwnnjn=*lmnT>vczB59Z?_YxMw03`TagI-Vo)AtsG-(r}RqO7&rsEZZ354sXkC<V1?g?A?g#V&;QXVdqiY=ES4#YDiTEg}QzOiyZmIL04;*fY@Vkp4tQ(q`ULk~KXkxbSglVyUOqW{S)#rQg0Rp={#hvLFaHc_e0h$!+yeVxM5?kx~oae6Kp0I?}AYqf^E1*inf&rByjF!|(niB@CO=aIt_dGE`=){@H<@)t$CNEin_)$Bc-8MrJdu%T*@Fioun_Z6s}`IjuM`|HN*JR1jh_15yGj#^vehsO5fIsRNOrez7;+CV9nh=syd)CTv&y5YzsNo;YH@^+yskSXa#7KwYCMO{Hh~Zz}J>8684&ZkJ4lUi1bBV2$%m4mllJX0&LGe+KQI$7;UwM6$`78S?di%z@J)>DOSVXAarL8|iP7<dH@x1Cv*l^@Mp!H|J+6yJQlq#Jz6?k$i+JTunP%4Q8K@r7|#ZgjN5^{<9j5He=~@ES0mu-U8Z_LIpF7aau7b>hIbXT=XV~s@eWR!Z;cWKi$~NGKZiC&YSy>{MndtO6^BHK}*d3pJ0WcFP{NyfCAd&EGb0Ll4?2tUp%NvqIMdT4wRU=+l)YEH?v0Sa2>A2%1Es?VfTsPJCDh7aX<%!=YJVe%9K({kx}m4#1T)@Up&A+9>yTI0%QVc0+&toge^iuP16D}J&2s7U)<=Ulj;ow!njL?h$vdFBIOB5iYGJIg;7<z*bK(yBqSr6s{v07OU5!)CiTNaOXo74Pl@Yj@;u>%ZQOpqlFyjd(KPLVCW18L&}?k1Zt?1TFkxau0S#iK0|*c!I668uJUWDM>lXo>7L;_Wo^-k*FmQnwF+jrrU}Dl-)glHt)04==sE?-OwEbXonjTC5944%$#-=w>)9Syf(3yCg>*e`p(AtVbWi(JESm*V9Gk^NG2=Gn#`yjLCZr&-YV8Ld5eF7%at#&B%6JLx&2otO@waYVdjWp4S^U;+VVVmpY<733J>z$^=h(;qK1X@BYNLNTh1)FtwL=Upvy3^0;Y~W^_HM=GtX5rM6m&MnXIcs|3ofc=|_BwA{*CW<p=dX2?&)=Pula-UwC|NL^iM5e-!bTE9jhZHDS0rL7VkuN7g9*6Nq=DkZNlJ)`T}?dz;e_Y9nur8OBTtAC3YKePS0-SRm_%Wo6D=f>Nv?1L2N}Q(N6vF@b;<}nusAv%I2}Adjvctd1{a9v;MmY`bq;P^LxL5VLIxeIAR&bp;CEt_#Kcj8fDj!MEe<7}=p*71q9jB&j}zglE7p|=X@m?okUkdabCEt%M=QibYbndm>tMPl%1wryNygSwoydEWTS_TEH$NmB9Vs73B~mF-q=+WJNc$Jd6x~Lk0jlGx`k3H*+T95IwnA2&LsWh*BZ=%~6ZxLB>S{#ko=(&z2Ua8p_nBeN)4A3qJqjmBAcL-+4-*Mta9twS{wJ$O7HpIu`DSfFRu_6XIc3s{nN(^qlaCa((OOLpsDNcX!8B~3D!ndInp`Ft5cs$%7RP`<qK?EQ)C*K_;dw79ErbOoc<|xdNh)D1EG&N^^3g(Ms}({;PB~*Y-kZ0H7UxT0DGOC8yt(7ry&9`|%UFUog7gA0evZbvbd-wBC*xtHR51$S*S_-(?p~Mc-LUc=D)e0qjpS9f+l(E9aiJ!AnUM7v7xqH;P|SE4%qHlfuQt}ShVu5t?q^T0=JYh%7M`fut#4q=VT`CMM6m|*Lyg@)jfQ7vFYJz+3*9^Wb!}X;*V?}^Yqrzcc7NS&bUCayd_#+mOz6XUP(uT9e#T~O+(#w|Oco*Udt5kZ_%_`=<rEcE%B{lPc8&4XVlSC`Xhvt-wPOoKzJ;tsNVPm&cxPWGKG$H*zr(1c<YwXanx>ENSD`};=E0}B0^>?_7w1)dg$%~$=4VVJzk77xgPg~WMGkWuHe;_AAC2Bo``f;J>%7z9w5ZO?%K45^qb;)=Sc*!7+D3T_s#91gG&mU?2%~3T+kM~54SFmg=C|fR?QO1;k<6J-<%!!~gK^*HHP?E9wzU{$vL+Lzj1DEH4dy>%Y}_xIC!Yf|xLtMH2H9xaZbov<*S+M2j%3?dh=-+hbm&(9+mr9RtyC+%RQ>o@o3$Nxd%709<hSR_$5xyxiRo&^adfJj`&4EGq0@GL%PX!b%F0p$S&$mYT4|ta-8=rLEg>_=D%dH^_3nhtw>5O{?5luVWLB$g&nq9IllDQoIq1;(jg3vq_C;E^KE3V_7xoX=heZAPu*ArOsDnd>QOcf0T@`g**+8nKNTi-@2|=O4;^B5(Bq^KI)$c4vWiqT{rCe#B3l$kp=tEsF4jyI<6(^x7<3V{PoSB$X#bHn&5XcEo&4M?$|195h`)$RFjG%MbX<M#g-0yxAk_GF58DOYjlA*;})4w&{tt%Ym3JxRuiRk1+WTZ7l=goDi`<NS@)mj1DQ}@_4KN1lNCIMoQV1>4@<=!*GC-TPIu3bR{?R{A>t~tDm?mk;wMobHH?fX{Wax@=8O#AIGjuDhfW-X>dlt{@3=a`8SB^i<lR)Sq6DifD$shC_%I^YCT&wl(eLI^QD1Y5>(8H~&H{I%GUQKeEz<uWl+#fz0?7pzo5LbFtoE6o_8AL#|7Ji3=-4lRs$aamEZE)(koqcSEY8ca>Ci;_xzmsG436-H%7<tmM+<jQq%Pccd^GR6w#RU|0fm9XVY&Q|K%rIIQt>RpjYKGVpEZ8yzWpT^e8gxcpbnnumT$nwl%Evo7DkuymU2*iK}jEss*K5d_g!~((wnJHu6_B9jt!HgKo_GzCFXUYDecuJ<J#eHy}CK)eGChv<KD@KY)<l-c&*GjM6e%w;?RQ{*$?zuzvW$4y@pGNncF?NH`lSKzv_tG1g^-_HdN{RVn$jt0FS6M`Z*?rTF!yQe2J-rJsz3<*w9qVdIhBEE(;j%Y{tf|JKv%5|l>!a4=Yr3nOmTxqkvmQIo^SM4-sor_5H8MDmdneY%%~)K+Ryd`|X6Db|be<vSH`)8;S9P&F8@)Z~87||m<qa&6lO?Bx7fVe3Z1cBB?u%2e@9V#13|sdEy>aWlZNWH&9CbPDzj2IeF!{d<-zqOhTS=3TU$Xe`&I`3|V;${xrH0Npa%<i?z4)wLhW~8aE$E#Q^sj*d3}j0~evYAo@83b^@j=$#f8OX|jKAv~!q}S5XZZ8|$j!X}?zLxjcl?QI%>+3jw*CGHjf{;95+F)^__+N3yYJflUTcgE_c=m!==`q=)#6>}{a`OgU+0Fr>F9I#UOMk<2qFq;6l*|7#Pl4{V{)xK1}I>IL*t>@badEoY+NOy%U`v5Gq3N$b&Xr$Mt=`Jb?;-tRTm>a=nP}?`_}&3?cXUYH^>|3?fP7L#gqMQ(`m~pbQDYC8eS5*rlWj(B~0%qVDgLuG&(#yrta`MX*xP^Fqa7s8w6-LIyxRGdR4B8nA62bATJD&Y04=t48x2rEz@<GoT%keQJXH9i@PqWJ=3lFZx+l_5uFbsIHnB{69*3*8zrU#Iv_3@5V#s>4J<2{3j?{3Xzp1<j8cEc(6v{Lhmfbj^qa@l&N;{JcVUB@?Avl7>6pbxy;h}4h)M{&aNZmPg{rC%&XN)ol*|jWCRg{A2ipeQohBqvG!C6n9JDuENn~F_RDv*uVo{fEI&#z$;tT8K0)qrA;Q=`jzk13_s#J;tP#D=xY;&ko11_nHY7-kZ5SAj0X<kUksxIDJwd(?*E=~kW5eTH@A_9H10T7Y|NfZhsn<$%T8tG053Sk$O5|v9u#H0Tb_tjl0Mnq%YF8jZ>i{bRkM_DBi87W=h)Z*tl-xlb(ZPd))E^1q`>2f#aXu;N}ZO!ftdh1VZ*cKKF#jtIJu@YIJB#W-E`MX!57O{Sd>dLK01))Os4g0^@gULAann9^t2F2RP98?KoxnQ^qijq(pS#(%r*5nFxScF6<92y`vA%Ybi@N>VrYpaD7rkqQx#1<PiD*~Vc!%zSm7?B7BGI>ZGO+!)n0YkI657_Xm6>uGuH>4!l=|OcBP%9K(bNPxzrtR$Bf$F}~DhvPDPIiZ{2Cg|ruDDc>e-+R3h_SaUc>2Q}yg=+@S>d}zl;0zBg%za#Tk-(Iq^~hk7SVGM<{ay6S%1gHD>U0SwFO_(+ZQhYA-$@4O5zU+reA6>95c(WMffxK?w}iCZV+>QAk~^%SBi5S=xC1KRAxET189!)T*cZt|Kx-JN0+1vU+n+KaH~$Ubl)~1VO-iP)!?qwg^E?USju0J^({z@lfRi9xPBlnK1CFyOe9^)GgYa+W8+b+0a?!*oS&r=&g2SB0HkJt$Tp-@|I7q3r0f-iyH^WwXD3`-f6EOCL4bOkC<u+Ai_;$PiWpq3mWE3CX$^5yPQEQ;?P-dlIl8Ut25<XO7h^@?x&dNMR8Im&Q1iGqsfz9VqycrL+O5diFmhfD?!~q+LJymii3!O8+PI`*Fb69o(;zM=Q)9r#$!lvbN6dlMsmOj%H=#?ir{WkpH!~0oWkQF9rc4^#B<=;~2G^izEl@F2b}Qd#$O<bvw+%N#+n}nsf;|Ps|3DoM)%*^8rWlB%b~kvhft@_8DF;AN2W2h^!8npssA76*J&l}IK032`?~-OH3T{5yOkc^xr5h1?o3Iow<=mNq)Jq6{AgKL~K|{$lqrd?*7noCPa)@<=M>sjbY^cdDB8Ym&p1vL}!m;kOCX6IOc7%!ipE`6N?Ub_D5V+!Ie_4hN$esiq2_Wj>B#Qx#5vSq2F^ry>zj~!4#ok}-<2Ex}b_mf(9w_vUCcq~Fs(f3=b;^mufxP;exG%+&4Jp!u!lT#G{&b{Ck6)(eln!-pwZ8``HS4S;yQJBhD#n=bXozh7FggYhb4ysK*B8I59_J7uJ&Yo5MEGq?RD$QV=0s$Ef@g8X11?b9FZMq2ct$3JjK>n3on}F=9&Fcy*f6Ea!FJ-G``NUihmX2j%3=s1*GuIvhLH;IaZN|0_p3>lG3Ks)5JFF9lDSW<D>m-v<$Y-qsGyN5MpsPZH>O;5VG!;BkprLf_vn(Sxs<#VVYCyq*{Td1XRaQZljvs^q~{KahKKeSibhR(1okVk^Zigmo}QX3BqEc9LRH9uOG=}G3~HdS=_xH<=!zJYv$}ijS9w7u3Bp$;v0to00L;dCP)GXW&CK)4-UOAOJ8`9hab@?nRTsn;gha>*0oWTWSOxfuUz3Ik4Vj^GK*gx`AkP)r&iUCW(iBJ(dNmuz*|J7_0J}3u%rc+&1YW%Kl*uLCTrS-Sq2m28h)%u1em%>E+zo@2q$wd!gS;F%z)VPlLPkL>Sd;1ZF}2&SO$z?Yl`r*EKR;n{eX*;$zY1>VKlkneGEBp0^&wAF4kZqkqI!Ysleq@sA*4b6o|*<mvx42Lz1UBm>a1-NM9J1}hcXNh8rdPwRR_h`LVYj#kTHNs?7cp*Pv!nX(D>nLAZ6`!2MYjX(-0P!zg6ZV{=i5A0E%M)VV>3aCRm0oN`!pn>1bW24r=VI4u)eVfd=Kjh+0tGx5eZ{b~B2w<xIq}iWV=NDUR8&H*xe{-#@3}Q0o{-a2^7KrCFl@HKaT`hNVFfUhrs0I!;Li?1rg^a?()5Jifmxqn+<U<F?e{<GO8KO_Du6ZS^<(FPMe|p2LYCxG89cD#=eRijM-MbhBVuvqDdiN6^3qAm}zsIR6LCjhniFU);u8*vb6~GYpQPx=0{=m|`@hlbuVb(V&}t;a)R=(5~)sE_+!v7i?pPC%YJcA0#wYxt{Tu^@9_mEU=ndjp0O~M{PvT90ZS7pD9Hc;0cNqmTF0ymEWdhv}%9p=q>p7!CvyU3}@~k{FFYDKUw+JD|@vEL_2eJO9Vgggo)4BH_uk9T(ppy7{wM(#M#R$N3PnFJD>N2;#{dov&;bpv2ftL2*ze><`oadaP)3pEb<r!Pk@7}Uk9R&{&P_2;zYe3B1gE@{eWrL%h!$5IXCGea~0>URV~~4^}llTTjaq~7=a|8f9c^q8t|UE$Q{dnkiDrrgVH&;>K~c>zZzf2GG%CmtBah_Ck)m=5&hZVl5Mpidg&4t2If@gFN3sEW21uI5G&W&sGRbf^S=paD8$Fs_6YiS>3+=ewt6eeL5az06iw`{JX&5gP-@z(-;%~^ExT31z=qavP%6Z-FuhRnEq6nfZ&x-^-en2`k@ChH#DTj&+}TOhcmdH&leVR9dH(;2cM$=@j8?u>dd;o<Y5<64kA7;ksEf0rqfhQvp4*@znS+ilstyTHQA-GTi%^xA{rS`~SN`*>uIzdI^X>O{>?mxaRlR5h6twZ(0C~f9RaRO?BhKs2G{HOOwfC80K7?GLH@vbe*a>Zqf)lJr<g_mK&kdwQpw(AXOg2g@(Hb$hI#a-vDtVQR++RPV_=&npSrzoD$_DE}<7LQ2z8IOIclHqu+2<9HsinyuU<2`SBB-~M$C`Ht`9<8vxBSCVSDYU7p;o^YEp@XEjHdP1`1tF<pbz}gFv{>ck|99$WsD^2kR*;|u&LHP_%*ytJkaa#?B;GoYlY-R4@#VuNLU=9QW)|afa0Z$#}z(}-=XxJE$w;-wcH{d;Q*y@8ze}c-RL!{L^EvP+vP33|JYc1G5|SZUBC6JPp}AT9!enm`oR9e7i@VL{eC0_zTzQ<0)ZlcxPE|nl*)*nIN-R4(H0sLj}rZ1(P)Xw`zWfBZFBMq5;Msd`ELBkgCLz8vOwa3F9vN&ic%m^mA!ccQXp0%?27&(V?>T(v&Zwtxi5xC*mGNR{U?+bP?$w5-U5Pm&1Ux$kkP0i49&N#@CZzSYXJ_x_NPqxkg(xE#=MjN3GX2?8(zR-0GLnik7~3M#Jwuy_77>?;WQB$e<%t-P1H2y9S|^uNV_nr<HGO0lb3U)0gbbd7b+LMLXLgh_mb%<$1C`|WHA%!dd7j!k~RZZAQIWec5MoaU?$7$<$h^seCL&FOhd*!;m}Nwlo!L(0~5QGW&cWuV9O#$85ak#AhjPI_?Gg;JVPbW>HoXS6J<=!2=6P741)zH)(SZF4^Zw3L)O;R|GyB!qaJlGRE`YN&yJ*542!TpZDo{F4BK5T_RDYq$+DQ<V6`Pvh5EuT1so4gr}$y;f4d;hz_eEfIME4LY+ap?k>CIFd=AGB$l)}rVW+!W_`wNQ-X6v)&|qUO1y71quVu{E*e1G89|`*(2J1S!fpy8w-!lzfXKe(oWm6D2$?WEc6(^UcKf}NurVPD5<l9_#-$b6rrFKJ%KvuaChddZyM!zF~$m)4CZs66~cht7E+rp;>CQrSM1m}o(vYF%PLw8zoGE>>HBZ&Y&5{yE(4DL-usoRl((83M+e=b}IgFwtITKWI_2BH*emqdX7T4|;!B6NU_2+=cRJtT<8o3%}yQ%{7rHrc8ELM^&C6v@z7IlS3Na5@CDJ_@sYOVyBmV7K(6im`xI?#`o#y^|eGj+mjO6)l9*Hj|z?J9hHMFMs&lK#<VgIYtWRzT%^CkL?iSr`N{Ooh(*_hsVr<Bfguyv}%o6m^6$$suWT<2R4i?+8~O`%wXbdlZN=C+K_RJtyJ|AhU#3=Bp2X7rLs(4V}%dy85#5sc{;*}PlZ9L#aSZy4{|;Yt)+^IHG)9DSe~G4?+hUH`dzL<0g3`Pkb*q)NQEgt3muv-((GXX;zY-LA+d#et3cQ~2sfc!ECcO&f&Q+9Q1>waQu4-&mb9!P!i5ge+hCjPM8&2`XjD0Hy^M>9EsNJ^Dsyc__*;}_zt#~|3B6vD%uaqTB;12t58k4kyP=etDiCS+4GkvVb)`A0iA~K$LHk84t2iTZdR+;ctZ1Mc13m$Oo}K?I+aft)kxbqQQc9#J^>|F1NaFPhl`K{-O6DfSZs%sDa);k>q$8lBa>Y&o9qdRsB=|*LaY%flD>x(`7KL*|;=+cp4T%eeNO*=#BxEKM5+bcrBB>n{$*>g}5n=tw$2>vdZ;2#oRbS5B&%Z<eNmYrJ<^?-)SxAB%=7-X<oepB(VH|&67OmK>Zd~-K@+bE8#hZRlcNCw4s+h_n!OZDj<&OENZZHsq4mwSWl_LKE>u00ZY~pmqXK5>B=<~N9WfW>e_M?F55(_zPzgN_OzQ5hkSVOwnnHI@qjWT9#eJv4l>A|V_=K_?5VL(o!O&l+w$^}+7K+@8&#^m82oSYW7j;&(M4d-MCD)LE#8t~vl^~LTuHle$+IWY7&!pATKD7R>szIdOuJF=oI2I5}#$7<+d`fVuX`9o4w4u0e5$3o6HW5>z$&0ZUzZ}wIv?L`iyhb-S>{SewP2mK$zKvwj@PZ;#j@?fu@7S=tK@g!Y8@x4Xq??jIG3YyLq(eA^o)5dplt?e=XfVI=?aiV}ZnA(cND=&K#(f!=-SSV<1!Lx+}y^ar0<FZXV+HD3UGzf0<1nO7NR@J_H7{z!+ES-`I6dCd?K_0u=MMLA`k;A#l!!5{>SZ`vFs|1vNgYn?}wmTl0LUZXke6Pq@_Bq(_u5%C$iyl=(jq*X4{6WDiv#{{c-17tD3^B~Xo(j`(74Yi$NSYl;0&v$f2vVy4M?~W82rF<<64k9ZAuRwh+Z>gUgkZ%eJfZYJ>>wr^Og{%-jOPy_iY{s_s4sf`jnpIxVOt9SLhxkR3!;)WJh~Q}PdZ!Ml9Z02OalFrx0$B&J!g{xu7K#U)o7QS`OU&W!V(6@XAD&ZR?04%GH&!qwG*DszW1K`&g;lsR;xj9UovyrGQb;U5*UG*2(2Cuz@0qMkF7*C5y@1E%4w`!!mYp~8*!N#Zt5$y3wjx6kS*l_;Z6F7F++=5p1EYCuJc<1y<pb&?WzFACHcxhuY&c|TB&vKFo=LYf~THSp6a7HjaKbBn?uoraEX`@MD+gyMe>N1958E7i^nFPA`&06Nc`RKd8GR0L>9|!=qNGs;t}r3`-3NVp;e2yvY;1yeG8b81bIE;@?uR$_qNBoy3{ATO4y8VR*w~F_$P|OFnxO2=D*OXW2B_bt-1FEf+36ABmMY>6M`yrzXjsSG4!spSmVN}@vMBn^n}8Mqal-%_kZ0AYuz&Jg-7@!{H^P-pjD{#2SOXYO~7@O=GkTq*5H>z0m?Y>UKnfbgOt2_7&_G!KoMm^DH#xJiwl<_Q=zD*o%gcDv#lPIr2(|RqJ~2+@XoW#FidUH72f|IURr+J%N76tj^g2#)MbhZFaNT}-`-VN`^wMPgr5%eK8RmmPDL6e=)ukU`;Vd`NQ!ctH~R%-S_p`a?dtCJUaYp<mc5DkKrd^#QOH_1Bm62lgF2>4RO~3ujIfd3dHhM?PiX_l<j!v;cF@JUoUecZDvm!cl62KDnF7__Ul2J+Aqk(0cLzkB;q8998XocO=RoY}G#I;;H!gRfI-Z{Vk*9F0#h2=RHYXnH?bz5y!6t7QH|mhb`XjD!&3^1V|IdD|fsd@I=3Y0KPbX)u?cT!TP?yrN0|yk(2+1>at%h?Cy%8m+PqPaLAyo5`5;<iFXv}Yb!)L?|4N4QbEpikH8F4NZfj)#KyJEBhM(D3>tB6wn1+^Z|D5q>P)!!mkBf97#DYFEgj8twf$b{F<dY9ppqVx)wHq8M|81z6USYnYc<G(p3P&ep80cx_g#@#4r^yi%n;~6XTu}Yp$#i9RVc)pM(IHPAfU_)d&R!|IK7J0pD>aG2L)gSs8ASvBN;n~X}^zkmE6g-PKw=z%{p5Y@S<cTI7AYMTcc*!De4YFJiXxo{`p`9E93b~Q65#tWyjuIh5b>6)b3EF6NBqLz54VK+<&=~OcGK7kYm6$B%yHgMPb#kjnn!$JYgHQqxNZrVB<f|UA6*2x}h^jYS^G5~Alay!1K1@}?F}If85>MMQ?V=zCN~P_9G!iLszh)>p33v>gmjezfKIuJ!isQ6_T}B(YLC_o#ZTd8A)N3mM4?LkjU;RKP^&1qZ?;gjLqXWmANik;;-YGE(a|Kru73W35JA*N53QqJ;A>Ho+FA$b-HbdTqJ-lH~$Vd$bn@6k+cfn@>y~0;%NxFj#W3DrjY(G*>uCsrsyb<P)avK_aB@97>h}jT=GXf=LaPPl|2+eH~k4TV@Pc2v(>A|vu9QYxi`ZgvaxqUt4x3&>B_x67Tk&Ko(Z0NK!>54>YMTL6|WlKz0WTk}e)#47*wZ}p;hOR-I7>+)FT@Pbd(9Dy_c@R!*155bLF>u0pT~976xpSh}i7W#@C_O+;RGOGA;lN`BE1<Qw#H|)Xw4hTyo;+(5L1XC{EXtt(a6x&BF$U}Gnk$SAphUxPrAb%ZYEc-<pQ_pcku5LFJh9y4BjPRF7YhPU?2veJ98_dWfs0RCb3RB?bUb!cGN$4p9;TO9<BtC;oIpPG7-wr=yE38DB~5M@L7EQsCv_UI0iYTE2SY8zNHj!`QbE@f<R?Z-kUg!}7vt1x3|>(~(%?wMz#?CHq`i{bmC~_;#WXoTP(P~{<N`id$(SZi%w}7~IGQV&vZ3bvN50e*o$<LKwYjWhQ;Q5kW{RCc29PH~rH-(`Esc<H?pbuz)4s-<zKNZT@~={W(IGLq=b9I?q%+}Z6%!F!e2!9r&~Nb>DFZ5ah^s^%7|;)EcYztoB|n@jKQsw()HPU2zZ3Qf#L4;x6TQ5?%&>%y**%EHFL9v$duNaZ#dwIngeUp<D??gCzK7kstBu|_n9jIXCoHfrTHfhv&OQVi?lJY9V#p!(ANjI}XHJ&=Gd=~egq38kJ~-QQ+Pq>j*gO{j*Dv1E#_1BGgWrVv)C++||4J(UE64%{{>*%R2z@jkrj#;|qR+=}C7B2O<$`baS|VT1BvzT2C>jj%s5yX&^*1k-XVlrq?!bFv<bj=*WF<1aO*eq45-{XSss$x)FD$6cEQR4z*z|(7zZ6je7O_UMpusLnE0gx2xZZm5TqFZQJvEUc<lM+auF{bNFGiQxV%R+&Ub?{;FtZE{h}$4Qyk39w7W2Yhr48h<hTfq*$e=}je1xF;{Is>puOkR9-jK@rk4LG8V~Dp0p-JGOx9<E7%0y*IRxSxt_(M!owRYjVpT6xWDUre6jLWSv!hKuaBy6GMp#x*QOCwOCWC4wXy7{k3oehsv`?s4V!vF?$s~<<3HAG6R=nBWQ+CVEM*p>K;79pBg0|Yk`A@d8D2Vr2S18LT(@s@d=5QgcIIDRJwAM-1*)mncNzQHI&tE;#(e#ER9)4o0C$?wr`$Wk0Ub+R}uRdj@90@LnZzLnY{1c=;ePHhbM|G272U{Ht^e0VfLdA=1-;r{{YUUY;}Xu6OO6&L(DXGhSvazRv%F}4E6h_hG*FyjIrt8_0Q#DO3&jEKiIAk=vb8ZNO;IfMb$B2xGwV#-s1n<Ez5;^c#IuPDKbzaD{gSH6p(B5$tuJE#y)6}&&yrJ-*$?TZK;yDaRu$onPnRQ4@>#C-Q!ek_;bWQ8pN`TUBN5`%K#wV$;zs&BrL?WG)mW8uQ^vhJsU^Uh(>)|?W^F$4qaYlz=QyFlzfmQX9-Ecyi6Iq13uLmU_%c8u0<bonA9;>HR`!pXWmH8Hw~9M-}A%5c<GCqUxuPWszqh54w{Sd0G5*UrVvaol&@{MHf(Un<L)cV32Hyso-H7dQX~JQ*)Eg;|sN@eGhjmOxeb_Y8T7e=vVRNZQ{RD&-Bfp+}$>v-HWWGcA0-&0DU!kL|KMvyxtvKhtua@+xqdtBDpv`TCfi0n`wAHlt%q4?v0grx2q@Bs`T?8Mt*pxFNGG=7A+O_et<n(3#3lM_06KN8|UTbYLK;o<RTnP(|h=F{w}(I4#u;=OKa^11QlcC};k0ZV6aIl+B!lrr900R@^1*JZ-FI=<_GM1}S7*!iYA*@ImXr8aBqY+;$wQhqWTfS@*cpIUoNXIx_Xs0>H;$%@z7858%dPn>wBvLSXuqR|L;s`D2O74l`aLd6X<xBo6s>3eR_7UFbR)@)T)PEpRVf>J}-NIDtj0k}r<<>(1>Z|D6vb4sVU|<<{dBXZDQ*2Dsz0iCN$I08uJei9Ss9S~TG>kt{)$Cx-3eMD7%R^33(a%=Ov-Sk*0ji2Y|8%O2<Q(|#ICr;-hga&%tyHiw=SykxWb2jB=?f+Y=YmzGb-I7jmVdXAvhS4%KU@?cMDpjSPcT*Y<<RM0{&cKKbUCaxMx`*Ie%NOQXNSU*q2fe}nJS{fzLE?ZQuELk`*?}CvlBUUG^UE1#<*I@cQECL|r!4ace*;T&)M%;@Qyc+INLJ}3~wBSP{RhTh<;b3I4lxvN~Y;xqWD~B~hlh&vQq>=(1qanl4T7_w&NKq{;;fbJb%Byatq!Rgjz<5c%HzGmn9by3$q)iBq!7*^7#i*D0vk9m{XhfSiF{HEdt1W}U98^aKhD0?6#VPQF!FlqZ9g6%v*al>L>##S*$uf2N=_TA;X>Q|AOpvrG_S<Tys;O5q(`(q%t?&0aKans0TXQ0_kFu`jJywue`q6}hJiqol{J4+0fY7FtW1B+1t_N?=O=T$K&J6rmC1ptOUB6t#aO-g}0=6n7CqUg%4uzkgYJ^N{ImOUbl68nbdAYcY{OXj2R#%fy-OU8tyM4xX7}G8@$4WC2-(zrbW!WD<wWoFEvC6fiAK{Oxicl*-cWjeJW%E!LJAb-T6%iXnSA!EeS#lGq2dZ*++-dT^o^6ZSXrX8&=w$qD0}rUEsuuDMdok@qZ66yXsXCOjlZPvo2wHwgZh>5P846y!aik2JH%C|K5@h$ZyN*+{IBF2!Xq<l0P<wyV-r$E#9(9_giqb5{aoWZM%1$7a(hf@KUV8u)Aq8V7s7@W~eH(P%Kcp#v&VORvpvIp=vqguLkh~kZ->qCT?x(qsH5<69tGTca5nFX=qljJ?8Z$T$u`wjyYtk4ceI+~mc5m&SZ_v??_&3uO$m}M;=ti3Zsf{$#tVAnM{?It$qoZ1>e>4(_WM#iF>9&G7YNoOW9ffZ?IMazPQ+q@gMN$V+lUDauDG-i!T#Jnqlup=T`t9r2u7nrR0Ayo+My-6QN4E=Dynl5<7}P94({XLnf;`j_awl83zhEE+^Le?qVeYuGwqwwNh!>}ZvnF2I9aTRXrfirGXeh<EhYn}>ZJ&9Llc<wJ9(>4jI1$s?ejSzY0Vi-x%u_ZUP?O7S&_yL1J2&IJWQqsn?73FW<9!pDtT*$d2MOECv}KXekqv3LsZ;r3y;A6t>z2)d*hP#Scmtn>7dA^4N9Q`}jUcE$=v8BZ>}myt^TT!?^-Xb%9;Vz1@bajRBbRc6)E)rxz|h=Pn#$?eeDC7!U=+Zn%%%Fo*Z#%{<o*)DQvdCj%Fl8noAfBNUoHK|uclQm$gJhPn<`E40x!<T@Hy}n^M4*RX}a*kz{j3~+Bkt8h?@3qf1jTIeXT%iuz_)!7n;iMFk&6<k~ULi{^q}GchhAm=UHB-yjkiM@D<D^KadjjSDb3}6ok%7QeluQO3?xLkkrK}db4nY-uSi@Wi^q|GD}l8ZFhodH-G*oWff%O-m2+66`&(aYzl~E0b5Y#QpT)v;X~Rsx~1+2E6N6wScv-zwtZ%dQfy+xXbaK0m&IZIrfl*0kRTm4GdNuo1|+NQ_c849{!?YN#95hMQQ9S;pi*J801C0l(}Tvt){$4U(*kO*RM||I6ZiZ%M#l%k#*7J&;@BO8(^2n9)W(Xy^jkWFZrHDToy}G#-<l*+<KFFJE;EU*;i;iV^3d&<L!EvtvvO2ADQR=09~MKwWg?>krvy7;u`tqV^ERRS01hV9iph+o^8=@hK{_FYW*Ou-Xqi6=Gf3m35RmUnZ!?I8$b|K1nZcSo+Xx+Bf2#eeA;%;rN~2;UZ78^l(zdHa8<Hhjiw>q08+!Je!vFlWOjg1)0=v*|UO@NAL9b;yI)&nBuySuaY)hSIK_yYZ*J{crJ{LUS#dk=&Y1V9}UbE^(^Lhhu7cgcMrb;fNhH=&NRjF9TB};tRiLXWFuOJsg6=w}fKLC=-0OF?m;zgAPWj({ReWn?~O)qx<(K|WR52Qro0nQYsMXB_kSb^S_YY~QL9t03xx0xj1f`HvJ0UhGK%9DJ7w4uv8dT6=)rl!OSf^NyE&7{)cR7V!XEOX$63V{ND>WNL%@Pn7|IJA#ddos#h^w7K`tlb9Rp*+oGVJidj7K4|h)M#!Z3R?HkURFUlut(SpFPLSMr+rYrvc{Hdm&+2z0uW6(Rzk;NG>Z@eud^QbKzZu6!SH1GvlAcTiUOl3u0!*gk!;Ps|J{|fUAVr<-}V?0^TJAA?29}AH_yOPBuMm~IM~ruV8iw(>{GB@nS>aZ0_!f&^50YiS(Dw-N2pwOZ-*i4xXd$-b}d}sIYLffpk!xb4-E9>UDgWErTjJ`fDn6q6o{+MIUkC7p<b|MKxm`>>|Ojmf(W+N7=0Z=@!IHzHY_IU0(^NrUsXYGXX4)2A5v9@pQmu6ntQ_DQcna*!^HgAn;_vJOi|XIcy;~Ax9BrKh)t}lELz~H_A!HOP?q*^>41ThXb+R9IakU_eWC9ogY$J_(hnLTMgb@qRRs2GsSZYEiFa)}Y$@B?w2_q#@ilUx?U>U%MHN|uv%nc3Ll&ZI$+3u`+#bVv!Yza9-Khp%`Gm^_DU0lQVa(OyS^}rH7dL@SineRQClf2S$k-BQy~Ao=X3+yDL6a(g39Oh&u^XB1Fu3g+4=NE6_6lKXBXT=Q*vq;^Pkg0V_~Pwc>m$3Lb^Y>Yy@4)Kq`@~V9`1HabK=QPQSP~t9EiIgH(h$|;yNL~H~<`@%?{Y6C0hPmn}%tdw+3fL(3pE2kebcaD<o-`*dT~rD>Ri!tQ!?)v)QgeIiUw(llS+;-{4zo{Qo_Db)kWEy3~OSB6__4y56UIA+Jb*;qEtWHtgUvq@>C{YwPm{w}m6=L+H2}Y!tBWE-F)U@!@hk6;s>yRR4rp-DxKlXr>t^NhIc|eq?n`Eq5V9#vu-qHskibUkB^cb)l~_Ap5T%Le{3PheKlhXQMtNc)>ESD`-2)9lEG>ybS`yDfXq!1;83-{RV{S{%#|Jj*a?6*oO!!`jh7ZuP7LSMh!1RkCZ<eeMJqHr0ZdIO8iPCQNPEuVm-mBTIsTLo(_CzDf?(z4+?*ew1+*mjzxMb2Wu?T{MM8|XNK;+E&&;3?(qt>;lAhJ;(xQlXdxCtT7xb?8}YI`KXbyoUK<;;;J-rpT-_9UY?7@@Y;vJCI!}X@a3RKnt$IK;LWLDotKYSLbOFVzL~*I1ClUjI7x~I@mh<~rcAkK4bzX-a4Me*GA}6DO>QHWjnIRyfS&Svw6qx&W>YuyyfZ>=Vf(ijnO*x9YVh>_`z$3-VutKcuE~V*LOzC2i{)}(d(co5&Jk9!up%Jb*IspYG&=Lz5v3B4rZ=1nDfmCQA-TnjnGX8yrC(}rMQ-w0joldSoLtLQ}xRQA0e*KY=)Z?#fV3xF78OlvTAYsT;cypDPRHci&B9GLJImVpCNwxVXOht^2m4QH|=+^*jujCu^$Y>mU9eFS`^!KqTZI0U~7RLW`GT1NDsrs-R$7vxI_=^?SW8BKv=4>hw7)`w3%==2@-BCDh*zbERm@d*HQB!&)>P@b7r@16l_5utd5H|zB-MC}~9#w}SCBYr=@!pqE3=eRCs#9T?E5novoi0Thb7<c-*SDKDTG|q=xCMiO2|XVM-k=nYB+AkhrRDQdf)<pk^$G__&>n~Wc~{go4zlHEj|JN}ykL617BwjI@FV0xMw<4+=zIn#vS}?6nX)B$l8Dc)#lp|-0EB@{g3a|?M;<7H%@9;BLq+&esMm|Yi$92di{EnvqajT1<rMjXbnmY@-~#!HGi}%9b^|ggp$`@nPP@$dw>pqwmLITXIXk*-?D9d><pG(n16p<$OIP?)hC7G055jaN7wWQ@<K86VIQof2Tdp!fand&Icu*T1L`v~LmyHE^xwaO1mRCznw6u?!W$IgC4Hy?OoJ?-%b^FP$(n$`5SU3DoK1(GH%+TdTd)<iZ3dGJEBWmFFaI952RhYV-gK=WnS8yKWI#bn!a&Av8+h}cH2dkeK7DdDa(+eFqd?n^9pZ|cmSi%UEx*yKDpxhFJ4mcU|;!cKON|8MHQJqe}V^^oQ(!~u{y1W&nlLVLj){HqF=;#FR(*5($*o^RAz5Y(tjmbm>z7G}XvWV5rA-Sb<Xy-Bi%hsx$!b5*t$h|>Ie$(8+$VOl+O&xA9WRU%!vaq`tr3pa298`~?T}GDooe{TRFX68&Btjm{_TUnwSPmD$Kek=zDW=cYxEv+NHo?Sip!nsV3_pZN3N%-_)FDEHXx51+2>a8H;)ES32U+vAE)VvVF;N=|2svQK`cCAsJ-p~!lyAj24cJ;Qwg6r?uu@SOP5wL&^|NpKl&o>vos+%9HQ9S&hoT{^ratV6u+vw$-FtIfW2;Pc2MF_UaHQT$RKdR9=$tovfDH|OPx?wR0BGDC<rf}LAJ0nTZSGmz$eQL9xtPs3b_|9LWd|m1gwHIk52W|9j&>1A<$?faUk88EzFZ8(%xY|Iv5umW@^_SX;ucr@=u}x&oC}igxqyDlZoNmz+Po;%y-!l(j!Fcr_eW5k293!PFk0S5mze&#IRgp<J%<=OspdpBqZd2K(#20LF*Y#Q6(#&Ue}jq<RH0ICSi%aFI5?37aM5{kGNlfUSj<y9KMej{FX>GY>0SixY8{GkBXGXz9ahVtwPB-2pS0zZ=n_vzg!I5>ZfW5%pMBc5-Xr3=Wm2Fojrs%99OMeI2%qZw+4RG}^fLp^J&R?9`8VEel%!iP?MP*Tda{(s@7WrM0m7-DoiWaUCg$TZ6=IE-6aK=PR0EF{3l3yq12pgDdGyncBRM%}_k`FT@lp17;CT{V7Z46DRZkB^F7)sv^yE~0Xho!GdS^DbhcP&CwfS+vcH>Jv1Xn<PbeKJmZrd$BELho4$q_uy-KP~aNCdDI39=3V`us}(<tr{!2H@9)wFb~|08%;bs{-bGo|ZRY2dW(Q1Ov^8FS0}<@XI#)oMya!O}lAhg_8abu(qzO8n7OLo+6@^G9RAn{K`;?ulUY3isi;E>2MxUK-*vZYepAk{o#oUa#|d`uyYZO*n1RMy2A5drsSkCG^NDxfr>XJt%N@H;}dwXO`dnVM9${L&nisxXyssX!r2F+h3=fttMsVoYAOR^>s|PvSd`&;=x`c=4GXipfDNS97m?+vAVoLcAigNkaa)OUQ@~3Odx%suqH_^`^=>+>ao^J@Rpu_2zrG*cp}ZqW!$Msf@&|=(_$xk0Z+E0bP@O8%yGL$6U&9&3^Y4&wr6oGXSxbof)SqYvEbG<z2XOGf+7s_XAiL~T{Ox*OK=8LEAf7eLucOMq95Y}@`Y*BYD6GFur{x`VFJiG`55>vN?4NY+_50;&z)7{ULZ(4nW@^feq~A7(Ec(T6VG=;g>~kUdRFomQW}{>p?7+mnS!^jl2iWt*j_dFmPZKa35YECDIVpA&hchVN_f8_eq4o*;>|1IRj!$pq1mF>%FmUEz9Ix_hi|g^c-f5N<cQVOx6eT0WLboRvzKv7Zup6rJ(s#9W%c)$B98iN0P;U)CI|kx9&WyFE>#*nfC-`eIv~fI15SKM;2^{czM{sR@ZqDUtSj(75GB^u&ZTK&aX|mYb=RDg&0yI+uKk#`~>t;Eo#mU_WuAF?sT$s@oiX3$(alEXPEFjK?ejd-bV5a1VD+oLDVrh+dRR#rb(~v#K@fwiVMG5d#y+Fb-tNWjhoOKh&G_{<|tS#+wZ_g;uqm790`SbynfSr?Av}e{@`s+@ZG&5r1V|M0fBSzUV0-UyKP5>xvNOmvsG!U3F^aRw#B?Aqb-Cd~$z88{b9SnrVRqk$;GnM}_c0QB9Bx2`rE*F7=e!{&mpdV5jGs4~H;n|-JW*#t?6&Jv!js2#FKbP`;%?{Eeu-Y6Ac}jN{K$B_D^Hc1nB*P_;jDg2SBd%B2CIM4&j;M2Gg0{dB-{Hz?TZrj#TTK#T4Ocsh#^;qHcLG#Y@En*)kKf(BK0Ai8QEUu3$DsbUVi}sK?mhhRUH762!mMAiFN({7c6QiyVu2+b8jR8uqd4g&KLhNf{7{+JXi+OWwT3pRLZXp6rgna#8!hH^!%3pm<flGFHc*k01ns=THNpZ?!O$`oj!ii!EpTygU&&n7)Q&1kB99;ZSQ!*2+9GaWGV~v)@RO%!UjHc8aSgdFHV+Jhs?KwCt6QqeFvy@0Jf`zgOI$#>UW8K10n1{7mthYAFcu~=WAP7yO}X$kawp8cV`N#*+DC&_;xIeh?YU~-6f!;|&jvbx+$TJU-ruu}$+3eG{fJSy`F{H5t$1$e&((7ou#}+7cV4h^!G{`>z&I@onxXfd08#%a8^(Rht$m@B&*3!>(evChdu2<Y0S*K)R6sAj=LzkkDczF8cR{U&d3$jw2@1H;aW?m|+ZQ@8SY?wYJ68+RxP+}}UFP&G22xF`KJ6Z18S|uvu-gNSkd0j^o03m#w}7X%Nl}D?@c&)5sBsG~6mcAOqHk1j?jYTI_gogIl(tU8IY~l5?3Co*+Z))AqD^3;QlSt_U@&;$6GmzA{R;&v;^DpvY1|XvHMd!77m2v-J$2BGL(_hj*DAmw<eAy}`sfcE;%j684^zqV9&r%dMrfLjT#uNdG^+q3&OvizbXZE&f)HA>`9i<Uz=@;bVwnA~(aq;76C3&~q;a+I$TT{bRXBtf_2QZ0wxiIin~_=1Gh~KjloOS;=;Ri+-9Iuq*#eIpYrn$S@s68+d|pXtIpi=VOQVxs0?Gc>PcBcv_M$4K(+`^A-$`Q&C^hx~=1GGp#;v#FR<?T&TGAK-!elASeCNq3eK9;}dlETC$v(_AT4Ql|jK;T<a*fmbe&u9eZMA&+cqQ9PjRH#MnnuS4jRuPU@6-!oWL!Y<$YQu+-z!-g#FXgwG*L_pOuA-`uzHuUF&>&C<~j~s?UqV?(H7n*<jpU!=jNcl4d3ct^oBR7P*)~DWoO7vriadzJq&<~*Qa;O$G2m=Lhb>HZb%m(?k=M}i+p4~%$@I<`L0l8*w^A-CWfFijLu7dUl+Ede1Va@{X+TXgqEd>ZmjDoUH_paexMm2;Wg6cM~=<LV}K@bo0Rgb_vT`7Id~+rm0%Mk@_l|{87l#9;)R^D!`eBq*91%*z5}hXX7Ho<QqAalY0FLt#CU*UZ^#lqppr?`-2EGgP@B?HOwp3D6&ezc*yC!CgbEMoj+j9?7m#5zbIliH<obcnJ|{YrwoL>-VVUSlpzPBUC&=AIPM%15-K9Bt``xE;!#N#4aU4};fD;|Q974cDfu!d{m)2!tx~G|khOyizid<hS<WV7{!$yzrD5(JDR4^tS<$Nux<)Gyc_D@1CvKgc0ES|Wr{tYu?GMwMlHY5q0|J>9@M4<S6pS+oe>9U6qixb(oZf1@Cf31UL=o@yZCNlaPaL9tna3{uF$r5WmGS`7_a(N(m_fHn%gfzI*2&I`Pck$9Ei|DuC`BiPxQov7A?AJ9Z&93)(OWhJ?+9#jW;&IM{4da^g7wJJ$qrUEy=Q`eaJtIa>60gLR@hjXI)m7a0$}*lba@2hkTbnY<f;6~O=Yar>nhY$hJdWiOVF=i~ke|jCb7TpH$=H1>-bD0!Clul*%9T=%l3zMqEQpIEEzuKuZz8mr)!vr%plHEyN)`^RH?odHn$<wLwLsnQ6peQa*y58S675lmF3(O_wB1p~*IU#H=?=w1nm%g=PJ13`)jQVYRw@XQ5fRz(A~I{MCPo|6tp2ePdBwEbkjCfdbpSK?HyE@q(0cbnNvxxsX}K?Fmot<rLxH|EHxtNkupja}sHjWxe25NY)mRxhk>=!754m)tf9o6R1g1Bt=gX+32H^Q^kj;DW3<-I*Nt`*gpSvRl4^s*$W(yBV=i1bDF2*x*<@w!Q=?z~~TNyC}G}{eY`g=#`#2p%e+4hI8QK$^B%$*ak>`MbHi4+q2U!Xd6IzsF3t<n)#DDd1~VZaChjzRc?UMhKAof1m#NJ=BpYi3v4N})B6dRK?n+91#bfxCuBA%j4i1%M=cBc{d@+$gTEF)}wOL*hg)Y$(jb)B_d^c5)DhWz8mk2|-z*l0$!XPef!T+>hl98oCl|A?~dfgPs`nu8HHg4P-k(N*V3J<J0{T0{a?XCX+}NebBqPGC2OznBV^`YYfgT<MG(2vjOB9*L1fRn$*4RCIX-sss#9Ag219<aX~|q5NOk3ebhR^(kbjBLdo#Lo)1?3qXKNyQjG+q8o-o!fQ7JLx8GDGtqAm2IeE7BaO~r#SovL*G&NOMT_pu7&yWPq6($gix@>CX@i`yC>Wp-j9CXE0ZB3DBf8>KjRik|XT5DekKI_5xBrVs-CdXq)e4lO}t`RV;@fC?f>=SA3n>%$A5TBEipw%h6=XDYd;^*e^&quTJGvS3_4YIr}%uToRMpZE7(wj&$68z(cuoKbyTS>iybjJx_M~nODa;}_EKMm4^Vy4d50W@mYIyDq(mpcR#)sBwc`e7k_805u&-L=<m(E`Id>ONO?2?i(LTTOzKA};>lVRAj(9MVA}ZV2$JXj8MJL!K;+-jcMy9`Fjg>~-hpX3*M11szy_Momjh%sp53_6OOxnd3eDPrCIZi3IChw-U2<BJ2%Omt?Jt#LJEPM@?1{m*dCFq^|{`%ke;#xRX+Wv1CGiN{Ey-=UuRkx4I~CepHJ|>iT5!`r*Khqui>kj8;@^=jXf=_A+&^g?n9VgQd3)!FRa@$S&iVJh<lzGdoiPS;oucWuA~Xpf<&oo!xHK9a%GIz_LlWxmXdI(U-dupYKCuf+p(W8jM)lao&w@F=q_s*NH2~8d<1`E$oQ@&5vHc+Urb2!})sHXWV}|-qfT7nc)crxewj8##=5Mc<o;_=G;*Dw{G+eAu+THBiYL}1qoy&aI=k7tPC?n_5DQXMCB6w)boGo9}>hVxi5wpWb0IT0VnTYBO=;k1}LY#pY%O>_1RT}ZT+@(C%^@>;M5^ac&bJ*s-Rc3Y2@Ez+sMI{I79$`RBwyc1!A-oOllUWO@QtyU6T+S7YOimJ;Ezx6DZlsVLU+`26R-2yU5EkIe#Q^%+0*oOR*!pajk6aL2347ias{BAf<282c>4e7};0(wC9R=k6V?ph?n^iV&twe3)7<-2E)R^dG!qlxLSd&G&E2t<_}-k?5Ojk->zcb)P&f_q@5o%q|RFA$677IpT{cZ6K&>Wo+0oU%(uQMnXfPeY<%1{A=8KWVf|ll!6l=bkB`KEtg?1MkPU5Y6SNpD0ctXktjO1O#2c?Mw__)}eX>e#bUr~;)4$#Vy*SlhJd*xyZUU~mIf}OJU(eCIZVH7Aj*U8dtx*6i!{1|j$Xhy~yk~P7O`-{7WF$K@0py5B;Bx82y<18;L=G{-Mv3p3Rbj38gS2V_Y<x_K4@O465$<oC-_i158o7IQneESviA{?feuB5F4bElYb?x_#9wo^$4ed%%=NxFeYi*Ih0ZC*Wj1tHC^rY+4T0u?hq#TY?pyg5CJO`RjM+}R6_@%wSq_W*GEzZNrv4jgYitl*C)F8!h-ARrW9>Dy&`L4iG@WTViaLseKT{%1lf&zABE(*qiQA5*rCKip-F(#JM=J8U?(I4OC!mg@^Zk~-Do_;4>i1C+@#%~MQkl3Bopl{QQi%VqB<O8XJoppywoL&HnVRa7|yUVDPf2GdD#K(I~Su^SsRoV?rN@R>%m~#L>nXF)v7(7Q<TZTdb01{J~nb|B$)<6%78VPU(?JKM3<nc=^{?>wdY1lM5AWLY7s2jkl##msCW;#eId<X_?XZm0o$aO&kdFq#}A!=(B=P)8q&jSYsC?`KzXHYaVX-P|h;ZXIqT~003vR_`n_~?0@l`Ix)8}$O<b|IY@ZC%inYZh@QM|I2E3km{*ryI1EF|~jlbu3`kSS1_FBdw5*^>RwK$YCt@j9y?%GYGP2xMk2{xbtgcEC!*Ww5KX^6NLl;a26ms0>^2c|1x(y?ua<rW@vgv%M_peGnEUGLah<=7Waf~qM#xCYydYL2^luU$I{*~Fs@p%^De9{$#_9?N6n9<<*9a0%hY0h;=#b(25#GD{8KmUldy;@TPYl;7kp>P=m%PO6mEYByG&AQ+mw5PI9s^=!i%-<47cCQ72}_H>D#tXxxEL=zPrG!lPI2Ufwm~`Ht2oStsqVZXHvJWXCwlv@?z&DjCz)SvQlwcV=TTybht~LgY#}diM6TG$}&~x_HHPv)mhnS>yC5|B{q+jJIkJ!zb+<rv@tSUkdsGU%t)KXgdssA;h9CjpdECv&G1XX{F_q}nXsN;=1175yuSv5UF>8ath6&r;dY15f!b}?&sji-egp}3ln24E0e-;_LU4ofO31jmcxgWtY-m`PQ_$v#mV2B^+mFWoS={FZvNg@;k)E=|=oFJeDk1^&$lWx$-R%~`SCgJuy3RVml9fa10Y$LhmQJ`@%Y2-4dl8|E6(SY=>&3B)HE?nbGrCx57K??EM!!%IFDC9sD%_3b*FL$_vB-_OKmg)OfOQDZFC%IkzKyLl9h<~uW9re35<iPgZ%^zEl-nQ7{#?ac#7*}-7BQPPFbasf1)YhfNlwce65PiV?<5q5i@)QC0bVi-FJJcabk;Jy$ddn5qll`K@GDl>UVX8{VEYGQEvqjOpHyyX+4qk1v}Jl|lrF7JKt{2q3bK*YhJZ|cS^1_VQoFOH3qyy5CBBGejsT*Ws411qGx8O$aWaujpb%b*c-4H0TB{$+t)vmn@j{%!kp^xWPoeZds|CH&h1^aWnt9VRMyyVJdb>s07!S^j1{rp&<BxC^n9Nw5882sksj(tlxOfe}v>U0;llCk?GNWscBiMX0vcZ$1*WG__AVrpwe<4TXkfu2Coi~v<VL}1Ul4}l|Q<?OhnpvJ4X%5tzNkOf8juH-;c?!D}!V}f$bkO*8y}D5sWI0cBu=3NT1bPJ`S5c5%H#dx~SU7vXiQl~$2;mf;DwCW89pOBhvLcWsL}uYpAJm7?Pf1zZk0`QNtTtXRc88{7e$@$6_Ob@7i6&>l%eau_xJ&ax^r=FD4$qMrG;h<rQlHg%zm(oz8^6A#7SJ+`D|r4E8GM2t@)1GvfR>9q`8uIrWx|jt3&vSPTZ=x%!M&vu1eTtlh)6Y;m)vVc56-e4-y)VFaMDm$JrpNr!?f7NZGzJq$OWbewo4%lY(5MUC#kmhl;Q9wD5?|_SE#`50`38C0Qbu=k~E}co<>VT4f&#Nr(d&Pk)G#Nm6<(Xw{GBNlH7Kke{{}>!iPa%i`aQJ9NJF&<z_B|8?oMP$2Uw3<@09GSt|FpnaKqQu$;vDNRdj3j3}%{tPU&eBUTMsELJ|1Ic}3$tWbXskyZ3Fm8?w1@xGga=f5}&apo9PZMJz0GUjAym*OK)y<P_uB~_Yrd)3tL;49eYF|6DN@O>>7lykA-2@NIFu@FX|qK=iE!)Fwxr~oS)<1-0R@8TGcfUF19x}a(BCVX~;@!)mAsMFx{XSw&lw6?q&0WEA}uWKoYm&yBqAK%w?9vHpG?f$<Qflrs)3kEUja=eAJJSnau?jn@U&TbKAGXuP(FJ|3jbt98aS{f)vN2AIl4wcxflDC+$0y3afo!czz!^3VYbYo3n_g3Ngx%>SU3L`y>UB_6lV&wqCicy*uYvUpak^Z?3Sa@p=__#e52&TG@c?^y+8Z&ir>SQ(@^eJdWijOG+X1n=?X0`Hymn}M6v-{a6TI64cQ?(O|LkPv?JV=(iz01|rB@v-zKVr2z2bOuTNRxM^v0&}@?vzG97t8#OKLVL+JbVIOk+8tR19uaS!xButxIJ?j)aX2*0Y_pVbnb0XgYy&@05or87QTM)pax7m+9eT*2ZFva798Hz^n)snqa8f_ipY-?Z`YESaeUZ!ooMM&dt%;(gW2&658<i>=Mn-_it}HK+>L{!cIZ!4=a)96WklWj2Z5Q;By9p0@)ei`K`cI`vSRLWhPi?(4x)8Nub_kMfFWGN?95|QnT;nE)e-+JR0800{Aj3Hqq$qf!`#3DGF0a+txlw+dK)lu4|p{8q4N=hlnD&PV|!XDyG3^3=qcvqFmn(Dd0NsJ_X2YHc8fo_bEMjD(3;~f>5@*{SK2~urf<Z!nF$)Aynac|0gIMS1<F!Ia_RJ8aW}BT5te~1O~$M$1w?^W;aCLd9$v|l*{WV1R%Euk5?M`5O9X2JS81iz7ur=WZlgZF&J`N^Y)c*QPR;|nm9q<t0D4jd4DY~gAFflEVRlP1g1pA=c)c#wcjxkQV`UhFxpLKJscAP-`ltq~uL82R5P;Mw{s(v^)Ea}q(-elZk)R6{91xKi2;N1BWI~AzQLTVk17?iZNsNFOksOW<{D&#5>x7Y|PIW+87tu#4yAsq<IRWl8c)pd1439wmC7oI2_ex9$0&Ht6HSe*Ef-W#M{27qfL_7sn&~}O>tPg;YEl5(ChwNjPr4a_>k)~Yw#Gn(9)}ye!oIMbv<NWBNk2oj@Jiml^sJyhX)+hda5~gDg=e<FMG(cwLsbIL`|Bqe+#=?Z?CdA(@9BmeQgO7+JC%EB5nk0~b9YCtJLOb0zt$X9}*oN`kxw?{si00WFX?+}k{51qo{0_}jH7_TG-;_3GP)=z?Ti{)Tkv__JfrY@Jr*4E)c!bCH;kGBnsD%A`$y0vlYQvdguZQ$;yT%1pslNBp6A(<4sRI%zKk?6j<7!;y{F4Q;-`NNV;i6+{lBCvHBw(v-^x{th5(%8reB!#7f-mn1gaOiRgDEildt_%r?cdObe>^U8TMm)H-rhFL$tk6eEX8`|Eh|BD<VIe@^ZtyyOZrb^Z`6}jnuLv@q($ei%AW+->CyL7Q>`L<vqzB6YH+`W@XC4n4}P&vHdAls<eQDy^&7Q*eP=+2#in#csjmal%Y>kT64hR^CSYI!V9cy`Xh7LWKhO3FUA5%{Bkd@>yR+V-OSGeG#k!8ZLcYk&)p$>bk`pkYyVP&Tuu}%QwGM-ueuI!CBfxs0KF#sF104_zeh*+ElU0z0qb&I#2+LDQsiw-L46bH*MkgMDR?Qt1{@h<38b{=X4%V{|XOPRt;2g3pWjDth*xlMA?w8fKqZxf1r1>w+g?j7C%QXOf5R%)OoMQlt<i%1e)Vsy-GWNL<dnK!#;?ow|_1jYAE*zUK9NAYL{NSMw&uIX}NnPymHhrl=6WCvI{|XI3;0FlK)4=7+C9L_>A?MWC=Ay)Vk!6PfKt1*xID}SiubxZq|3WU4gxoQhjIpji&xL{+0zV6uf}CLPQMle{HSQ7K?WCF(aYTbvmgEAluR<zU4T(8BtAo+tYe%pJ;dC}xU09h)Ci-urzgj}(BtXC&o9n4y@X)SuImp8@vRGjA7=-iLN2aKdFXrxznA|-+A8_!-tsD9-`D`S9@cH$?j=C6pRjDeU7iA72Nf}|DZ<sl6)24`;6L21)o>tN{iTxCqK&jm_=kka*(W^SIEJ>$S8RQ&Ak?B2x2QV}!A2G{@@dWFTG2q)5TBHeXNN23Vpf^9+=M|AgytzO8m5PS*8YKF!2-vGYK5#?lXbcIzDNYRBJj7j!O_`D=eP>035TsVs{D*}+moA%OO>b0E5n-53CRNBe??uQhdwI_ih8^qjk&9|O8f#Z2z1-SO6-~?R9O!_|p=fk3Z!C#xvRjdY<<sf`(8TJ2vjzbtN#+i2N4<`iYIkid$4iI{l3?Th^0#Ung2YwD8c9(Z)T&hhfQ<-F2`FBi(;bJ96v60ZNGFFQxGqm3Jf@}^M(vc#xlNUWahahGm#mRA2w2@g)swCuVhrH@&w4s+%_P0q-9@#Y|3go?MGRDE`S6#)Qb)j(QQ%UDq@hqHt>W@*8qy~E7569XaUBUML=RezqbBd5_Nr_;ih-X5TBpf_dfP=qTX+kCm;~OgQr-XiQz3BNs(OTx1w)!wg)ywmt$&Y~RDn1tEbvYSInUm!(5-e5K$5os`<Z@bTegMN_AW(GItREr7wAT%2TWpmoVWk2c49CASkqDo@<|b}nZ&rKS6A5e3^8TCN6>Auzf&x1o}%ObwuGTBDpHqda#rME2p3~H&D847%Ou{widb@Bick+B9F!S-+$l~g3zhjar_V>ZGvk1=2)Z}A$m9HKFnJVEnC5wxRz6KD8KR$6Xjyz)j{LCS5^9}L0kZ>{DY{I7B*z#=BtEu?=DlbYrCxQwH6%qIcL{4S>9JlYI_eggZ&zm!3U~*(BYZAl-KXKj!BA-6pUUS-iFir<g{*bI^eqhBj1Fibt<M8&!u!-HF{1+YhL@4k4T<<Npv9rY`<0QiM3nV5p?vep2@qa=eAuyM1)7(Hoz#nQn1j7KFoTUG0o5NLbizzwR9q}O>a~9{S}LX1^MWDh1-4RP)!p)bfw8EO)SiNd?875tOBL!W9fx@2))o}|>Gh^Ktioa+H-+jJPo{onC80t`MoY%8NGj3H|32a<0JcGqgF)^j4OuU61Wa%oDFUsv(<h63RA9!CBn&@ue-RPzt!PgfOrVNFvD6SYk$80n>R!`XVQi}|j4Hu(iI9>p>Of0`bB~V1{7>Kj!DZ37HAFx9&4f?v$75L}E$^|DueDoMBz^e1IbfhI428hNMBnb>tcVl^EOoCpM}&=UsTAtl?H@@o4mWY<63E%}X*DCch!SL_jdWIEpGpGdH-+C3v;Iy88-hV`OZpa7MFe&Y;qas!lLaIoJ0}uGj@Rm5#a}g0ZiPM)w6wL2HVlmoyx}LsqT-2D>+eXYMTm?WKm)inbE_${zRt~?iV8bEPoN~*Cs5fCv(eP=iw=CH;9Y&DgnJp_7Q4o`1VHT<k1pxO+=>M5=`dG++$*~Cmr~ym=OS;{`S%DZ#jBoG_>-DIt$8TTjx>Op&zvT<)$4~>mx2YY^`+&ezc8=don*a)UNpTeraMu&a5O9p*lzGTLH?lv+b8yZEmi^aFGjfp6-yQDEdi>&*dae4X^J`kW*}f(3?oN&jT{g%0yH1F00RwcU&LDx$%8q@0=2Y#X{G&|Tf#iPTV;|drIeC<Q;_qlbp^n**aYkW{Q>j=%b4BydvmFu=~HoeIB&y#IUTZV%|+KdS08i4LTFOzfeI*8XH5^<SQeM{+TXFdb$52%W%UmXnV^q_C2@H`ooDeF%V*fNv738iYs06oeZM{@K*7{`m*zdyeM`f2%~zW<x2n936h;+Ft*HbOnh6NWn9R3K*XD0*-?@AJm-C%7;cgSh1Nu~8blyetIZTSZz3w}9X61kHwvFnYE<6`szE|D<dtGL~dNx)aiHtfjit%u+OVa=`YB~4DyWRcB&k$dApOyKeRQeckchj>#o9BT5!2|M(!+g7UM0fbD`6^PHnV2vi4e0ZfGszhDrkX6DX}51yS8ZL=?U|UmS<|sR6BIAiqK(V6se3AJy4UYS*N{et#Qv~d1JCk!U-SOft$98-Z^}#g{*IQLbC=fUSzMI+t!8EPcYoJhx8u5gi|KzSkjLU(8j1?fMJ>xUOl;@eFJpIaY<0R6MxqZ=)3kUKpJ}7{TrfPC%13iu9SMzfSr(oTg>s@8%;hi6oLg<}ys6);pOG87i9{5dd+QSd6m%>I*2a=x%Q#fU8DXQ7h7(NROx8}#-E_9iKfS$fYniXg&cEAJ?OXdgRc-&>5?vKpG+_csDbtbsf|;7fa#c*8nQ*7e>VPOPm#5=AAESTG@&_A@XQO%TUT@AGgubcIA0cH${WfhpuN^jY-a3RWJW*6oI8-?3c-%X<w1!Nb_iJ1hSNkV^z!(^h1=MeG4m;WZf|P<-Gc-TW@J}6&#JjlgXH5JN3l2>6rPcV;vnDRh%YZh_iH*X#T-L^OfgZ)Ldro~P`EUSLT&xF{hVvvmug%%5`w$@!`E$*}luj5J5N6|<c;K-px2Bq<cRDmBVe!BDz8+#0ho^GtSe%ND17?|P={#L59#q9zF=Uq&L#J6~bwGzh#VFNQA0o?DRwfh0IoXPBMY_Dduy(p-%zl8GNY~8&WY_y5p>7SuXR;_-n!*Y?Cc5f7*WK%|^@&D>57Ed7$pQ&Gnb4rU#f2Yg+6WLihXiE~x}h7qAt7;-u{dy`Xm0G>w*F(c=Be_=21&v?W~Wb{%O&-K+3f3^@6Mgv&;A}HNbU469>=;UDs(Rxi?gI_*sjf4{WHI#I}I#GSAXY{-N`Si`)+G)sDkEAeEa7x?A#QQy&<-eo&!Ez*1yF#tEoz3$Ip$i6}fF=?EYpF@|ZRf6K3-+FdoNMSk<K`x}zpLDhTERn(JLGir3F&Qq@;=mp9$NX8Uy)MiW98?`SgbvcCEH@2m5BQxJ(b2X!n7%aWE{OX{+E{;#GhcY7H0_f6Tg4vexf5~-j*8xJE9QYZuxqU4nEm{NB9=+FMmQ{CUa>oKxpx~`18=$PMx$-wmNBv%oinPIZ>Z&O}%?0NAO&$3V`A(ciwmFkR+a;4I>{60Z<J)ps@qi|K5rpD)M`u61?yhdb1D~zQfLz{;>B*Sq?^A4eqSnB(2-CZj>=Jt%*lZA!*fkDI;cTV^0?Y%kG-ctjsL)84O&t>QDOeJeFZ>Cd``Tpl$*5-_vufFq?$yiJ;etCS&Tz?rmGxtT^X~XesaTnzF|L10^?2D@thx0sMH+Ay*jFqu2uj}Ncls}Jchn24T>3EwuY40))6b&|>1fhh4gm{F6P$5(Z{;#%$F*w&FW%4QT_I@{Z$Go>uy**nDqYcLd*AmcY^FU;QK$HaDz>vA1a#Uut4A1z+3}hLd!I;dwxQpt(znPOuhR<0s^p+K4*q>EatYQabXvS`AOn?C4cQ;^Tqn+n#bJj((@ld$VHnQ=T2A65ttSatB|6SJRpM7&mIanak@W9TS*i=|Jn(LWQeY!lS?Aqz-0n*xJaVXvdFKh239~49vUR$}j9G(W`k+3@L+8A<sULF};oW**J6$_B2^XSZ-a}=tME{fZh_s!F^x@`Q;bSAkQdu!@UDu7s?zUrn4imQU7i|V#Xqxg=<+PJvt&du7KdcN{Ebj{z`8q-!C6@vvK5BO~X#{=tD3DLHdkch@*Ary`Z;|O7>B`hN%P+-xS(v*_R95CJm=6Nnlg$>bbH+}S~0zC?j#e2O92Omv82pJEv=Bf%|F3kjpA60{Socsq446|y=8AvD@7zsLDw5^yXKp740XQH?+uNW5-p9%D_E>;^HK%Yq&gwb#uGhLWW=A?NYk41M{ZJSHcj*f>a!$#H2T6cy%FfuHwK(NZ#%H+cGe#_QuZkdi9o84klmx#>SuKCVwyWIBHpqcM-T~{l;o2%OX-8Oh@nBA$Wp5DzSi0mrWNyR9vB%)Me5G9TZL`11HqCpuEfKr)8RkeUbjVeTpDlDkLs*1!&5hD;vC9~rDP*o*XGNDqjibR=|s;Y!ykbx$pQMD$FqNRrkRSBi?0I?hp4AB(`4OK=Unu-v>0936Oj8ru$50z#FqhzJxU>j^YStY?xQ3#R>0Hdv{4iX22F%FN?2Sn*3qT~aj1OpqXkWfSzC=moni4s*xM94ZtS-QYVE-+?5DWW9ADBmiSk_Qn05vZ%9%0MwODODv7CO}D5!XbhvMU+64luDEai9#s?(Nlnu3L|N}N+cs(lmR$oDj<XFdI*6mgeb5Fkcvx#<O0cql<6|m0YL)~I50tF<bdj;R17xPwVAFA<y<i!m3W9;s6ap-NEK?Jpvbs35j-RgL_Q)o0w4+C6F~w=0F;c)6(QrwM0mI;pxSWIWEIgcf#m?qBO?OEgVb>1afw_AjRB}sk<Q04bOHbb0P~^%C>jk1qavYH(n3q=0kouwQOM9{CCMO#GLS<|DF8wMFaSV8000mGXizOgw#UF|6(EndjP=Sn%*=9qC+FX~e^O1biKIY-1X^pqMtEvDA~d%=AlqUw6Ac}>EQ5orc>UY`w3`QEUBE@2Y$p6mAnwEOCwwN!p80dGWFdDs;FMBfI?i|hdqhR9aog-}j;t-NetAa@6Dhq143|eBL_naA06x{u*0-155R}q?uXcgPz5f%6v>F?itJYi`NK$J1aA4AXz#rjOZ<8JdTXsXL_&pnC6{Mm2B`M)kXmH9~7wC${Z$r||2H<qExff}3!bTc!Q-9UdDRgeIDaU`fJ({w6Z_Gl@{a}){UQ@^YVgdo({zf+Dhi)VVwkVR%@<eg|MGoqa`v^$0EM13Y#H2!RxyMXCEKu;xVl^P19$K-9AzkNOZ1GJNcN^;nSElpnKHoW^Zl>Q}?h+s^lk}U>BGx_(@zyqd>K7o3auub6U`C|s6XG4Q3<-UAE~aHA6mQBkP_#0_%w@XB>*x?Fub=2NHpr5=Ujv^Aa8JQLLgd5XfzY*xT|{ZMB)>vxg5<YbM2S)t4HwUg7DyVV(Ive<=x3W|%k!o<`NeN2W&;nYlcZ3~uvL2OBI!#$t<PZN1o_Uc$=W||)FDIx?Z~vncD$Czz{U|@&w!4l_uK2uxYD#t*rj}(;0NKJXdpHfZr9jeqh0+IU&YftT(L&9@CaQbyo`d~rp0@^se?umei9&kKn8vhcefqV*!=-Ord5WsmGoqh1-k1}bLVMj{@C3;EZvji9@rI_ADr{{s%rb>1v=sO=9}pIT9JVcG)^!l+Q)|Vv#K&nFB}iABhu*SW0BCoiG7uLoO4u<3p`!p(n$YfGyI-lOk@nPP8C;)EP-plu>n-H5WeG_Pm-z^6$3xG1BNKIte%-glv|>m`qk56#+CZEpm;Z4hqs!D#$A_?5Z@|U#&ywF8W_Q@0Xq(PNXtuHv8p=~+D@265W{_R*ccO2Xys!u25{iwE<Q>xvXCMVT3ce*ah=0ni(}gY9J~~Cy~Fuk$X0Vba>pe5pa~RkB4qOS4vi$Nkh<&ydG~VpXuqpZQxq5$Dts@m==*ew>L_kn?s`V-l4TqAl~}{cHT&SEfa)5cFSou)?syA^NCbS>&5?Fq7VumzAe8v|hp)l;h4~=4-B{8n_^P~JCM$icH5ec`JF4HLGub9_7?a@hnmy&Com9WybpNi*qrT|+Kv~j*nuiN2!`;d~r~>Trz7EJBump*&8bZ)XH(*6>pt&q5!;XaagLhv?LJLBSydVy!j{QcmcqbHnBN!boiqCZGh?KV)CRgEn`)TZ~tR-WZ)`o=DOZqTk`hZRW`Qr+-p%#XR@W3PpsA_gj?Z7zT2s0VweHsc)e?R^hzKP0Ki@<ntQn6oiW14tbcnGYmtxq@14`Hq90GxlG0*VXGo`EJ_Keq2ZC7Bh9RH8Nz{Vh+}O&{<&h0C{QGZ3DsN2nl73Nlt7Ux&|hBdfTxIcU+%71RxB>CLV#0JDy97k>J-7>3d}kAOKd?)P50Hsp4A*}EM_{ohARPc9*{;>XAU*;t*rRc{pq^<_2`+qsHDf|3dZ!QJ?gsoj)&ss`)eYZfxgka^8PryAP@Y%EHAX{Y#TR3}E%Ir$`7n|qhF9Gv@d^>@f&6wcug=-O0Z)3&eDayy6C;k0pT)R5PEsr>jL5g7ijxnj9PpV?$@a(7al^oW|M!cbUIZZrv5V{FbKNq1wRsxq!vZzBatOrEO?U^M_7T~yy_FrdX3)u#yt6uNB?Wzq$hB17|*#p-F@3s)`I-<)9Ai6`y&i(nwph~B8AvF=}A$7|GbbH1A5>W7{jEnoDvPz?%|i*JXI(&X9S&Loj^c4=oIo{!nl<DXB^wtTD29}RW|p8?9GoE+kj8`H8_FSi0C^;s!#Vf#os4b)=nfN3Csoj(3HcO0jw>PO<~&>_F75t{xD_#JO__v$Qn4kd{f5AzwiNNW)JA=7kOU`9l2GeC868iIg^j8<509Kb4RODn2LpEEn;v|+dWvr?1c&g^+qUQ*pJXO*Hu?Tw-4o7|t~$bknT^KE<3x?rfY$gqwXgK&qO#XtyD`ng8jznmNQBrCCI2vxBzkOYCIsf4v4mGNKph8}3;x3d;N5(VLfRyUV9jCMA5tWc9YV2RAGoGX<}f{?Dh{k_6fgf4HzZ#B*8irMwEyJoVT0jC!O8BN}Wey=N6p;_(07IdbHA#Wmx>jyTD5ygF+bRvtLhwD0G_e{4>B%G9<O+~J|oSf`0Ko=&#ny1Mku<2ldJweIrGWFjqsNTX@#suDTW(C#<I)b(`q?T$^wfIu3R|8kq&0m7FG2c87VktQmFaSFxX~!C$_I)S@u%}+|kN8GdQ;8%6FfXLA<KunE$z|*FX}eh$C!<N8&ZCUyc(J7KMlnk8m$Vc5h(_0-;E%H(F^yeZEVaB!DlKMFXox`KP^AO3LQotutEo|_eAnwrgiOeD@R6P?RYS}tqHlr(lC?0T(kO)_LToRhkoUiQF?*xC*kdZ>fkW7$H7143$(p3R5D+kg2(%udB+<H<CL;H6VY!&kh3_-Ff3KS6#0mfq`0GV|iGrbpE`h;2laADouXSmLCod_>-WdKTltrCxu(TJT5c028Ghsb0++ahf0b_$jpFGfBz=_C}?{FWbsY;@jtv=)}8!E3}g%tVztIvA58K}G%Ov?+wSD|(5*8P6YM_tf}+!j=c(&m?n{NligAARV3y<ELdT3N<~>NjP!S4LjidpW}QVDU*|qa_R8huiZv{7K!ii);0Asu;tWq*M9-M5uDsJQr_mX_a%*31mxh9W0sOe=n%B#fJv8s){1pMpGvQY1*C)xuJs;$BFxTeT%D$!sbJQIoe{U{-C#Aw9qyL8ITp>EgLRlCcjb_pazQIva^{3zw&X<BbBM9j0nL6Jb_tiapF&>!%qxq?jGIbpZoVl>zgaY{}3O5?%bM3gZU$&s$PBnHO9~;g=?oXG)~r1%d-KCX7IRef7PoP?}pJWhk^`o6K$wUtbhX$MkJej58u1t{N-cH{qJn}m)i8?<}%bWC_qrB^u%dJ^%!5r2;SWgWR7h*FIOt9QT3reLQnPP*Cf}mC=*(M7&(agam!3dgXRexH0^5kBVY(ueVysHVi|bORq|hw%-zMy(*>2w`kk|cZ69fOI+Eh;ap|N9oHKXi4Z^?uogFt&pegxgDml}whs17m?v5LU*7nn_#%^-RE~xa4eMWQcWDGyEg)3O{mP>^@9BLvOKX+rqM>V)huO1G^iIe<=fReeVKja99_K;n?8{)SV(JDYlQ-UVohgfgWvQb~1G%on5qSy<EaK~LffPK#cXz!p$p96?Q#hMQzYkYtnTNtgel+hL*k4)woBJ|+sCtC0t`OD-)_x)tdAvT_EE>N*nf)#uCM>|3|k*Nn6@Zn`WxSl1IBdj}hmx^g|`Cmz6Uf}l?2a1OqZ=%Fi!btJU)0QWlH(gA*1n~k5@(qV-WopUPDX5A)WMo_@g-#n<l$@sxU+vkgPk#YI&YDP&ta^p?V7BS^1B&e8IRE+loKTu&<)>FWEt^zOC18!T4*>`Y*>oz)OaMk7zUOL7y{67zn?+EN7`YB!f)nM<ZG=3%;yK7lyTV1rp9TRR9n7lZ5P~p8QF5j2^u>LkT1f}%w01e^#FsvQ%o~8X5uP9$8&Fd@jIa5f6u@XJ6!|Yi3>>~TogAw>e~ThSYT9!mFfKbm4oLc27A&<XRar}Tv?(Z_>Poti<c7GNpbLf~qelgI<gNfg)<V7yc>n$^pe^OImuj*WwIM0`DdfY6rJ9ox{k?!-8<DZlJnhp&bF@#cM|axRwJ>&=y}&P12fo%+Hx%N#l%M%lhkwDLY1b?T*#(5DX-+ymY)#;NCZmD+6!uyN^xD$_2yzr}=MPS#`3;#F&(qmtu%6{o5J+laExbEBSH2qgU%{9gt-l><_++t@agl7G^tRG4AS3x*V5`WX6{jmr5p<RKJ!0I%91$W9r5lX;3pzWJ&EI8Cxca^r0grLocuB`SgmKDUS<Oo=P*9fwaRp6tDVB%@86*+vGwP4YV`ziRE1s>@8Y|G21{Oc7K?4Q16j+}TREH~R9!*vjfbPJ>-dqL0o5Sal-@Uz2qzL7<8$1@_+jE1#(briUhG3!9R}-Bz#1w<oz+0E2k8ZVm&i$0~CkAW^vw7D2;pEfZr9Z?R#+J=Hl91c$a=tXI#(2czP<jS5!uQpiabH6hwHlzIMxsg(ifUD0ThJEr9C}R|&7H-adn5o|@O|H`Th0mB=A{my&hJ7CbPCm##S5hPeh{IFD>)K|ZzKPe<{58`ikudUj3^sZF5odAubBw?8VO;0@TTuHt|HG8(wgqIMh>rIe3Z^B>y4u7XS}Nfjbv~5fDcRPhX{KI8z+UY!l*k$IA8Ea)6Pvep!#$-qC7mAWr6v5nNbwTOLqk%vCnX+o9Xm3<bHjE0nKH(K~S3lZgJOW!0_|s=>~teEPA=|F*B<(@CN#Tr1rYSgZZ=<zf%pO>k#uZ_9${RyGscfqI0_U#BsL%>VZQgioP60kD!j|+idZir(G^f4<rIJJb{{Dq(?|toYXF*Ijj_1^&)^xy@)5?Fmm;g0bAzSy?v%xi#o@^F=lJ{IHW4}n<?~e@aM|w-ypY^{x4=PVs#=gPYC3xwxw3WP>>9QgV?VXTJ4E-MZ-<z`~|^*IHHk+?>6HnCNwu7t*Co<^|&bOVgJwiDk6&<?nLl-yuJ;(zj=Vu%aB=bS<SC#V=T0;TYg8(?|<R7bL{D`x?-7ac_v=G_126CEE;r724YyZb33Kk52Eeigj3;cz2ZXBoTrB0%$XKkagFD}K=Nx`BJo<C(!O@S@ljwgs9va{UD$B4Ut<e<5=j>#Stu=asuc+6lz$T4w{BKTQP_>9)6>+_)A$CRWr~WiHS(t{q}bk)vp!sB`7GbdaMhx}D9pf0Fc=MD41cWBfrNnJvgTOu@nQkeJz*gtd4mTQ0WmU>{47ICkQ?77M!!&7iiH24D|`qtnZ-UxC1GG622cIZF$frEs}BbWcIJJO7&q34^AB*gg%+`wtvgt$6}G;ac7<#Jk5tw_70dlBCfBiiGKW{~g61F#ObW3UgQ4z8(-5zji3PcMUa*GvzPH>ppai&I^aqb7`HU}?=X0D1=J!-Dq*Y3LwGIU>dKYj#5D>zN5CNM-_n<}sa5;a?oX!t3%duq)?UYu4y2l(Z_$a<z*>h4LNUR-ZYvD?07Yb#zSvnh;jF@m8TxzLz%2aS)ZtC$g3GU*(g1$KbXBzt7*P{ow@__nfwn*YKcjgRZe3O%=&%34RY%>+pda;W0G%_N$B-h0^$rNQ}>q9B{)K!__In;5y%T#T9qe98ORI%OkSHpTk)ayMGy$hgkqFo$a>pFi1<f@`@C~nSME_mq{N5m~o7+?=}WnC;bhq-nqZmG6euvtVHJ%Pcb_b4653fD};NlMJgr%tXun4rhgYNS5M|KXVuU$wFkh^bC+5#KfJLd^2f76Q{xGDveA>(+ze5>`-3JTVj9IR%kPKA?c`JxW?y63&4fcq$gD|ExjT$Vf_lmNwzIPpVUeOieouf6|=IVD;Jl*+y#us%J~v$|zTIqcc+|1(Clt<XPPjqboLcJQTI9ZI~2xGIw1d<Un=SkOj2>FD*ZA#-@~gibE&o8fLoO`5$OPifgKbaf3jHjTs@VAMF5te%=S`FJ-DS*DI7HN-I_&Bf;hy4*P+cwo5m!TZJ;>2@{K{xo5AnbC_2vNkD4vu<~Y1Ayn31r*sL*T?RD@om)m5Ulwc&U*|cF0#XK@@$2>{m-<!jT?C<{eQj!e&M*3&lAK559o^eDXRTq*kccl%U;}V2*M0`<DBwh~B~EV=6_iQsNlA5&AVl&vAjRtO;ztfR==%%xcMas?dod{C%B!b+Gh{o7IVgzOw&)p}(c*?(T%;oa?;Vpuc3ICczncoZ=O9wvq3~)wD7-th!g{HPwjTNF`<-T8wHwVt>MVQ6?Zs?nd^AZc33X)+&-_(+PRoRu(0~*>FSHq0=4!Ph3SWu)n9GdQD2x_@q_lkLh<*udD!Hb#<PESs;4oHws@R=O%d|U6<~%4?CpWH)hv*ydEOy^4xqZsWj{aB??g@5obNd`lqX>*a9Xl&~lRsFwOmhR49Up&f2}ukYwoElX;%|eV#a>CF>=$Vpeino;k{3g{8|VpNsAji;*Un%R{(f%%6oUq0!Cd6=Obzzs^?dElCth)n?-@7~dB_Z9Ycc3qDE>4J_*%Q_^B3HjpcNAodHFG!3IR=UhdD6IYp~qo65E}#0Hmj)c&!wdFg4CllWLP$(kqyMnNBOVQ4pzMa<Hzc7?k4Ne)_5>Y)5Qnb)5{8LLj>8&YK7@;V^Jc40I&HOPWwS-zivdZUOflq!*6JtUyeBJ2ct@zC&AQcdI@;R8v;nAvGrokqm~KFiG{rf@k{06vHR51&umo+LMVSYdx7p#1<s@n(0jb=En}M*b`49X97l<fC^=u<68kVkR?)73Y5AMFP-P2m7GotTEy#`16|;3GzO=CAEL`IFCB&f=_u<Ecm(FYKV%|*@Am02O`UhP-V4C`{7fc8a=>7{m60!YH0*$bY)PHbi?A!ir%$p)+x)V#ex4Dcp8JxzY0VDx7GlW}DwOZhEu$F6%ta(psbU!*@~;c#+LYaLf@j2Nau#C_HEVyf3`W)9>zdg`sV4+qeBs8?LmKK;rA=E0>^GFc;X?KJ<`&;62WRvs1-P0GlD;^}KRSr^Mi$kpF2)C;S_q+vLMLG^LPEGzOhRZSDN>Q7?wsgiz?KT}h9iX^<=2Zv*#uG9`+fBArH56dGFJc92cLp@!DK@Ut;8*AAvDr)pLSb_zyB|N_>pB`hb-5lw=DUU9F9AT2;}_Yn#7XK{mB~gi}=RR#5xyJ`LJOasTqX`9N0ca4D`=?RjSkjXbKY$o-e_IEWCz0?)~E)AaZ~y1q{Y-Xe`g)ZAs75X<5E84bp-*ElF&2OAF=wnKy!-S3yB?Pcy5Usm2<z{N>YQr*W{C=~utsoRvw?vr53O^9Y89OJ<ao^$B5|%jVf%6Xsi-25Nc&`>=*ED<y(JP#=w85h*?w{ng%65{HJ>P#pRbZrzM(F`ah`>kVcd-Am0ThY_<CM8bgg{UpMl26lfQ6G=bCKoRWo+LSzH5I%j*m%qG${;iU*bIPI21!CJY+!Xp12npA+mLJyaY&8sDK)AD<1&rf&%g|SCzxR!GwxiFy4Nv9`RWvWI=_<?sqj=(~?cOObNX6wn-C-a@l%__?o`Sl9x=Z{1o^wD|Ep*NO&fz|!kOL=T_L@)?+@n@}RZFwoVo*b;(`Co6;Z3rqBclTyQq9_K{Em>|z#FoFVkm$i4n6g&Q~Aq<Y#<dH;J`(B*r*{4{-z+)V)#uem~dM`Bhoysr`N^|)?v%IU#h=xbtApGWY|u)Q!`~UjI@4hd$<pnqUII8FMzxp5iJZK>sIm3?61E=CSHgaYvu9e7|N2GCWjmZ=e8nIx_Hejtg+Y68a9A%Ofwl*vGy{zERSk@LyKFz#sjgsTZ@N*9z&S!)gI2U;F-qKGodYC5cPmI_BSRlEg;~GC-_4dp$)?$<8=lK1K&dv{k95?ev3GYg(iD}SI{2r6|n@3{DQ=Q^-4}rk|4G<0FMe874v|}x!PHvGkW!Es+AeW>12SuVw_D_JI*e%Vv>dJ7!5TVj9s}AZ!gGtm!u-o8BL90&#`JE53(^fNspBS8Ehjom_FvP`6A0zhn?Oz;(QzXwA}r8NBvLeWsp)$X$539rrrDp(<>h8|6^cOKrEH`0T#tfA#~Oy#IZnILD!@5Sn!|4G(d~Zu1*e59)lI#`1vN6jTO*W;CKHh4sc+KZe7wg^6|>+?14M~ssU!GHZi=)i*BaIy|-^~K;vP8Q*Q6)JofHcMu887rX4;|Iil2XTN|QLxNY#Cpwl@UHMtMzpitT1olyM5{I;IV46Ulk5_Kg45cg+Fr<F4PPO{Miu|Js=C){a}MdsSm4ZXq%RdzswB}Od4F(Ff40j1X1YT%nQ*-BRBzBh;L6yw$(@p^b2unamWGhQ>rn4D2DTfDFlCCA+{pw|^n?u#K@r>88$>;Yb5R|69H%{jd*KflC_<%8XooENYh=b2VqGR2{UpE4jV0!nq$ue6N<Ui_~Q0cJmZa&5}=bk<Fej<=(wWoHGeS32EVrP9(T43szIuY4P^6*1+<W>443;F9iUu4Ui2qSX)PRZw5$NKjm@bYk$x>+<9YpQ|jxaqI|-{z?NqV4riy2G(7{EnKyfkyOqFHfe$BaY3ME_x~<!1VSI@RE%PFn8{v!Y^2ut5KBP9sEAVYZLQi!?^lEYMG;Pb^eq(Ur6`hva{}UVZ||X2SKAuw5wxoOY+K!aioppb<t8RpRUZsN+FGMp;p*qJ##;9Fls?^(SkY$}KBPOR3SU8)#jd1tnE;R$BJT(#Jo!lIjp@oI^M?_TwTj1yS11ROhn!nM<|cML0FD8iNFNI;K9+a+fr?{2qXDkv0rzx;qXU>`aWAO=U1&z$)lgF?94A%)Bzl1XY3XeZHLMEI3q+W!t}88E+z?|$<Jm%IMQu~HI9p<6g~-nU^kM*Q@x-`@MvNooh2aLEA}+C8q-^Euw$1D|il|%{=yHfK370?tFuZ8}0)QZBAxKX?RJuw#OTd0PqD-RzTHHMsoV3KJ1Y(9X6IKy$9T<J74DNJr7xseT0<^9VP5v5V3@%mh#1o4be^XO9g&OU*JMr?a{ZT9->lM5gcUnBDd$d#BUv94-HvP<D*6JYQqHx9_oU&}_YuPFv`^X2t^3y;4{ptaD@(4sw5RhO(!iKb!3IMxw@#-nY?uWqA^*KtJ>uDe7fxIAcgG#F?NS#;Ujm63V-hxzBgUawAYD+JHiVCm$%@@3(E*Z$(g7(MVTJPW$!%PMo7D<yG+!TyCA_y)!vBT%Z0dtptwZooE?q`oh-sLP*j&XZ&ZaWWISpM7dWY|R}mM%m2>f739qb53$RqMc>JzG4dU-Ys>Z=gzkHb<lOdkrL3RWbL)(Z*GD5+o$iYJ7H!;EX@<aE!KHNEIGg%CnZWOrBIJTk~Bt`1|}itQ2C#(L(%2|K7X2e>B%fV^L~$BaQ*xxq3Mm6CwP&Ek2z9iBm6Sr{Vy%MO>mEet1p_$xO(eE7uC2<I02u^k~C+bbqgKYeGCiuJZFct0<meR>>Rb56wP|VNFQWwM=XE8s>`NL*Cl=W=KHps()t6^5*27Db9y+xxq5qe9iVT>t@W&Ka6COXpriXIf_hmtst%>q8(9}m)ec2X;@NV?oENL4`-AVCC;s(x2#6#Ba#LRMbPO0Yv5Y4i2o*4Y*Zl{DC~F=3z{a#6iFdR`h@1$ar8RXu`zaOLem9mBQ*>@5C+gIR!7gi!%h^OYYE*i=Z@907|9Wc@@PQX7pteBJ!PP~0!y0X?i6I(^ma2e)HnN(Fg&4uVUpf8`wk|-(?w~IZQa&c7no6})mexgjJt7v;9<Te0{~NCG=&Qy0!03Za#g>7lOrsAte$)3E?^u9+w$xLeTHbD0(q*0?j>HZTIbqP(29Sxz@w4WU)X-Rz|{t1X8;EOZ4IEMumhoGWK*^S0Otg20B8Vd0MQ7+_%o0VGigiSmI0NvI;Xs5a&n<rmfIDvQevBZ`R493&fD?m7KwK)3+qNU`gJe)*u+LS+1dNT2o`NHy%-nbD>sDyn~+T_!F5n!mj#_O^}BUUaB-iHkfw_+I+kFUIdB1(K8pnfE@xjtr>{C+*s<F?4tb%EQ14dTO=^2ka%tmQIO!$S6^q;U8hS)`d_Nb%91WxIN}fmN<gqYSvqW9WlUJVb%R=6Ry@(o~Iul=D<6(t&Swur!2;oWc$K0{_tn{de#XN_Mbx@_o+$^%lUzt>@N=M<9S|oNS)F#A}uy45_-R$k$XxbhNnj2FnZAoyP8|S^f;jP_?xxPZ%bKl=reEV&5G^C2J-#_Lr0t;xN3Wf9uKL2=7wbu{Rd7R}ZF)OTn2nB01{Y>uaYFNZW+Ixt5@l1`VEB6v3x}aHnt}7$!?izjzQt-vyd_%Ospd+{m<=k?-5)Pr63Z}y@|J!6AeO!;*U&bQc?MgQ9Dr(fSytnb*JIi*=F14n=I?SStB`(~Hs!1dFv$!Ix+`E^JywNwNhJmP~YQ{SUgW?Ea*ujLPr*Y|VI@7>HTJVz8xk^Svf>c4_935se+70t^jddaHx>CC*=mQ*LBOD>(F#HFcJ=~1s2@)O-5q=E{{(S;nL?fE1h&3RI$PNe*p(*AMQPlUi7H|J#g!oStRR7(R)&Gu0hW|&1H4{jGwh(31`J&d{Lcvgr!FaO4^WXMN5U|1ZudBDYDjp%Ojd)ajo@#~yJ>vnPhs`Z|E$&xK8E0`V6}@pWkm$f$d@KF-JsiK`F!+5VcER<HzzgIXX%$kRZD#z>!;OPH1%HFy2@W=BrMy|%#LCKMPoBkky11?Po?O@aFj-y?ip48a<i3oT?Q>w)+UJ=HJ=sk`54kJC4CKgkYk@@}%@8-d+c(a}TNVd*rdks3wcd|UYmmk~>wIREb-Cs4o591-CEq484|PktqXrt#7Dfrq&DP$Wp$WB0m*$D+l1n3%pMI=#!)j)9p(vKZsLxttJZ|T-x)LkE9h))&o4XK;%;?c25-7&I3KGIUcVLN0+}=Ke;!4M$dU>Xd9*6Gc*N*1iI=9#k)9P_0cys?5yc)xQ&9Z9&38Md@Tanu3CJmY|P{S16J8my^qrJW$`R|PPiXFRpX`D;`j%j#fq2>bTcv|PDZpjZQGXi~adnc4H4`smu_VHlJ{CQf>V1mheEI&*HyYhKz0>a&$8)eDUg?3Z-EsecJ$v>T$b)n%ra@}k_xaz{}5nh>e4sFWe??raId_bB+4!ZQU84Ur~E7qbk%=8raXDwmW-2+KVIFMuHn?QIK2&~+*m(|(_yUW_4n++?{>DYbg94dW_N!~AwAf(beNV8OP-I5Q#N$E5fwILmVsmd1oBX0^dK{)--g)f54L6A+tqu|$kZlGuir=x^2TbN2;lt$x)A`G%LLyL`MpvXpc(UawDDKVGjW|iPfwCW}FG2OwZSSA-d+<s9`NA;5>7Dpawza@QnA4tS3v{K(k2aB3B9UobZj7rLLnFy1_MC3QutQKdKto>2^eHOdX7V}8%v=#?Y)(}y(hVdLgJpqEIJ;4#M>p@@1zBQcl>#WAV{$h)ue2e?`G!AT;5bjBq2e>B`;<PH1TN-fWi6dr@PsJf*EY}><V4;naQtyx?Ibuf4e9Ae_@?L?<pRNxf44%%={KN1{yz!f%!_uKMk5vWACcm=^VPI%eUXSz04eK2ZsC`ww%QQy=$C=M2rn%p=Gv|6i@_SW-&Ev?|fiTw{jRD1ZfSVLcJTn7Kb!q>`x^v6UBf$}iX7q6BEU(u1W}2SHYr;L%8sbFx8WRh;Odql?bxhK38XFu%klT0PWwK^9hy(&5lsHNHSn^jvh@tbhG@=%($%$|N)A*wZl3h%@r1CN-o=MSaUlyR!KFZ&!#goc7(m`g@CGK`F0#K&Fd4siUjK~3y&Te_<dAS%m3kL17Ou)CHTNyh=57v9LLWCb77PFKv1{0>X)#PL3tCTyv1*R|@dYI?ni*L7GjCYygBCl}Usd=7W?36}4j+2oQ1UbvfhP{jB;Xj&kr0q>!MC}qnjN7^6=Jm1rGv|ifm1dXAK;^gxw9W-u&T1XyN`;`&2hw=ZSu7`zw~S4}@9Q0l(5~MHnknTh6uF8zT?I}U_1nmz^5Uk(Fj(KZ<94<0dG?7jtz@U0QT&=nBE$`o%|W8jwGC1DMMx!Vp`+f0@I1W<*M}sF9g2o{v|ALXp94NjR!lco_3yeCtOa1JW-bLoNckdPG*b`f=W!dw;PV3PP@n0@RzdP?xe>%ms?2Kbv~^&<_d<iPwt9pJH|8jm`m=DAqHmS;$<ZIzK|ZehoS1TBHtLy6#Gaa0aHA9BQryHQmK}ioZ(r)2AE&#VLJZoqYHF)2g1%Zype3E#<B}etp3_)5N9n9@cEN|?Q6<tKyE8a)j~+qMXbnrkrSd3Oa=Nbd$+4ny78~?Io=!9ao%4R(27XekO;i{$NRfX!g4{8F5$jVshM<^7jLTe!;i}a~1cosVW9F#ayh58$9rd;%bcgdTVs|+DXooG+$Dc^Zs!m@%D939AL6?uHwgIIL$NIJ{+MxjdpF_zP>6XdV{aiW%J4&Auc<UXHfubXyS?om@G`JRQ(?t^CNMRycZu<J1oY?HT@_9E0Lz$1Ts@#6Gq_+c4>~8YKH{^J=nO^h(=4k>g2D2{;k#8i~{_mezy()gFkU12QD6iD-$n-m!>(IyE)>J~VBepSfrK{D&Hz{#Qbn|#n|9x$p14<&-m?_`NwSm20Te!Sd&BX$Nke=RV=5|<xQO{4b(2K012$3Xb49JyZvUgjwM(gEA?(5CG>bTcHCMMvIcSa}<0<?r;(C*g$nRrGQ!>6`_rX6-J83RVAm`bsv_oi?3)X&PcI$W02cXeAwJF>~1!gdUoO8|$2=X=0b-RumP_HZlo?IRdUxhq;;hp6mS-q)#On-Mu#)nSUu@QD>A%Z)UiIPmFAB_|E+B*mKEu!tc(dqqiLWyAY4MhLXlp_ec`2uCjJ8*zD2&G4@M76L}qK@u!FhZq3JhPUvn-bMSMTK#c15VR{uo~S)*M5rT59(HkcPmh|bI4u(zO6=|pA|sK%Aab^!H0gWvT54T7rR~O~8shG)W}k@sTuy@8waJ+rXAveW`&<o=X_pNT0n)Kg$g}ypx%weMihkpDT-@Ams<OyR)#SOfF^S`jbC>~EDAAQk;TqVa=VW|H4db4cDx_y#jV{QL&)5$TE|(ieO~IR7CKjR+4`t?M?%f1Glfzwy^^cX3JwlrOK@cxCct)O^Si!6+q4ltbRRm$iiD`{G>N5+=oc3Hslm39ZP5P3n`v)haeBayXiA}t$6Wh5~b1!So=B-f1_7k?IQ+b{ICOD%jMyjx$jMm%hX}N2lbl#LNqUGIe4m|O%scVw!<%sl~#L|3@yV}q|6<xOUNDBIs7GPR|S?{hWBo+)>mSKWM?_;9@X;s-1onu`Sf$bu~)tS)0XEhfbHz~LO^*vzNVV8yr5j7#}oreO{hJzgusK_Lmc^WlZ8!luMqz;u-Q0AdBNx1e4ez2Ch{Qp9jG#G$x$&A36Kss@$bAs$yGpRoG7Z3((&tQ_BXM`+tv0jG_m`NVAYq&nEM$!`c*;ut?!@LC;70;p8VXxtUS%{^}x{@|NAUB<r(+xpe;svp>MQ&lLzoLerq@*5GvG{>Zd+0(83QRm^QAl4Sy=PVSCQ0x<nq7*kd#~t61J2*v%sw<e@U9|yR5w@#E2DRdAMsYvN*t_;mVC=yXaNmW+GSgVx<PKYH2nc1Tx`?MW(K%-lm-w6cP9OIJzukYM;Ay%or;H|n_JK#G*2d%6!my+qr>&{A=j12A)tF#1Pd7Ckh#9<j@_zuWW3NhFo!Ukghvh9=YWOAOo9iVMF72U(*U7?AavX}n-B(qlqADdWQ{^L{x7<a3-DJy%afJBLRGFq7M3AdKws{nKX^c3brTK2OFl%OFAdx<cC}9Zq?0ccX%k9xhBnx4BVpBDy+kuj!;Kie1cNX_V7$%1#&Gu<1u!elLTC}}K$xABg>>vzyz5J>WV!EzH!`N6JnEg<qRX&fO2*_jcu^j$|4>>m^Pq=VOslL!`}-Yje-uB@=zfy}{%RRU2Ba!1KFU$Iv-%H|{3T8Y*CP6l0PF^g_2^iWw`oE(4j>ccyMnBu48q-e-+p!*<d+9x@7OX<H-j<#jRAKJ+v8NCJ8Co0vN+Uz0P9&O3Z(#{0HFZF_Z2emR62GY9YBJo=74sUJSLNnKyRAGTdjS+d`4`Mk<zLIL<_jBfkqEC191p@AR#UhT@Z#)y^W-uAT2+(pb@XUihcG%BNl8rLc3I}Sjg%GY6eX)rtpVYm{i;l5dx*jJ%JLq{eyKdq1cCn5E<_L1hNMJpFp3egE9yU5dtGbn07_LIBRw42n<LD6Jirw9E2U%4{vM_La2vi0QevQiuN7pOKN5Smi}4H-D!xJ9O3WCwCrR-y$^@jNCZIV#}!1>=oUdIObDB8pVp2x7!QC>BpM9%G&<vn2?|?69%4es@!UWjxD&_WlbwL^pdCAX@d=&rAu9gJ>?k?h6jnE}3K8P4gdh<T=w1R+g0$5V7j{m7xC;9-OEiLq;9&d6B~EWGL)p#8%t}E2g~R+2GNMWBvf!o^UH3WW42^|tLhtiaT`b}u+;66mv-W|Yj+Q{j8=Q#@;bWqrZ^QUKTdWUN(8Pk+{eDTeh>);ZViprnCgi?^PG_7aOaw#3Ats2xMwrL~9~u>Lkg=OUJdIe;n&BqVM?pA=59~}gbRZ^Yii;yuVq9)>zm`DD@FKP%qJc~m&4X-VnHz}+Vh|zb30X+zXdfbw;=qu-dg!AaL%<F?Dh6Kq1{&*#t(tK_1OO?HnUIX@Dv}3>`x1T6u}aS=DJIb|C7j5GL{8a5JbHTh_$>F%9K4+I@blJi;~BpQUud!rW*BM2Jk2D*ZG`%Oa3#Wau;b7g2;ztESWI|Ehs{i(e#1P>BwXzy^09?M*pbizgTupP61Imy{Bp!_7hlfEyKQ0(dKZ<2mf#wrVd0wytbDkUJr?#}<HlY2mKZ9Afv9uHE3fI3k_bS!EF_doh`V4?I`hEddeDxka7;-9p&6B=<va9oke*?YnZ5RPMER(ZX+r)45e$68JG3)mRiI9A9?XztV!&{_mdY)?;W<ND?#241Sifj{S64W;2k960sl<G*NK(u7P$ln2Aw=@osHtT%z*`ct8Nq<}^LU_>nW)L60qVs^3FJDh&GBExd`3L}G@`ZYm{pjXah2pr9(janro1?(;a2_=axb`xu~1`M@Qgv^!H=I!s+-^)c+QwWeDnBzA0_}dM#1=ipQ1(k;>O2CEeFAJ3YTy5z13I5M1D?79WweMMn+G3K>=fN4gX8XUb^EwCtD<lpGnhCve>PtU8pBo)o3hX@Eqsye4xprI?}dm0IJ)i`(_t{xz%p4+Ius|xh0Epi{pqXluE_GCpz12-5AIOb1`?B=2j=2zU=p(I=TGy-HO6}eMqDz!sKG~;F!&nmI!ko`pm=Q7`q0dHOFEhF^YlQ-1rnr*ui9H!5-O6;yDPR&gF15QYVnHi{$&1TYn{7W%yQXnBNZt<bfVaKdfJSPeRB94aEJxyFg=)87;*HP_zMwnln`1fG>p2K5jQ3tlBlJLMj6G9dI9U{<UgilVA1^b;+rj-4Pu>^~wrJ_BSTjUW-Lb0jp7#-$A<>UXc2A1e=eQmP|;}pnC}77#%Wxj^%kQ!Jr<??$KufU<Ks>QEmaWc-J3uLHR&04Md#&AD}9y);CWQ@aP{&%?GA3mC~&t8i0MzN6}8dLBd=xb4tGwahg<THx8<oEOoM+vwb|(t!@~m0Gm@nDWoCmqPNpvVZ;<ZTEx-swL)pk@brHTP3Vtwf^2Mqbc@$@MeNd;#@v>I0e9j?4Cx$_UC9m>vk$P8o*0JTAyt0lEp*i(z<1-q5y7wZ^WhHg)SdvCM5I^hz$61jg)cwTfeZ%E%JKO{Y?DHLxP*jK!WpE%SXIVo@-ar2#?p`(?2nSMIVR7m1v@vC%z?~%b4!v$nUuy+v|h|YmnqB1+kYVyZQz97s}>4@#1#Y-i6ZhgARe8{-bR5}6zQ62>Q~<LFhz3z2T>SQj{Ti^70yS|EhG;z<I(VCJ#Qqv$PqRp<CO=ar^@ji;b!0wx+LFe+$^WBX#&RblIcN01ZYdZULd8mTAyzQdPyF{wcOwHrc2;?DBF$;2Nn?t00c@?++^5=KEj~Wp@MHYM|MRtE-!_ojZ!2^#X{ii*T|}A$PJGdVxHa8=Tw!2^pmpD2;Zp<&O1Q@UN>-yBzCZejI4HlFZ<gU6;9zof_uIWbb;V|3HWm)i*Z+`6u}bv#H<v9FR{LzDA_IXQrY9-bEoURW{EST+t(!$i@|@z`+!!%EQZp#6IIqbK2QRa#p=?E*plmS+Uf3S5W~^%`KIKVi(%D}0uH!Z5WAr(d#DY5yTzMml$t&louA7wac4b1$p6~}LU2n%z77nc6QpxF&ch!AHf)sm5y47i7Ft@nSwxSyI@Iu|kfuridp#Y!WgfyX5eC9-7kG?qepAE2xWNAQ;%*i1z)z6wUBsz9Q;8#mIaq6{3^v2;wu7gzxECaf9Zvw0-nAAun`E^pSN=04h*<HoO--xwuxC2a&nhRComH^M*3G|R2DO8%^Bi(@dn?YITdXVs@%g85m^B*DhfTwL0h<+1bB2+G$YC;vWn6|@U%3<$=6TbgcP~7MS@vsMe%cCw-05;%7np1o6Uoosu6aZ|;yegPvF!E;AMA8j)@R1VUuK;T^XA^YhY3(Jht&~)0Pqw+7d*@7I%7&+MQucrQjwgv1N$l&F}1GSCF{dfLOwSW7PV>;D%O{6u0D`i%GdKP(4B52&4ZvCgBc~denZ6oy#n5`;Y~Qgby9W#3z(y!nlv$RjM6xRVTc>TAGI^P7N(5j$1Zj{n*m2O9KKDVc1$d(WX`q;>53r|B!V)^7KRW?pC|5*IHWYI4(TvrA&x5m8(TfVOH9(T;jGziK5|wAt6I8C_{?M$fZ6}Rs^FkDNzcd<%M$N21kGR69mrCZN`{z|Z%iBXint^vsKx+x?##tj^|jrKPPi(*@oJvr()CQq;gI(RQ1=0k(=C+nq2}Cn?)gSHKgWf-Xf*39c)K1h#q*2E(5V!iC`AB$Wq@j&`+k)$taD$W({#=SptWi%hRo^E7{EQY0C;PZ-7*5z?RAlcg9j<dhCPs??9H5;)nd#d4jP!R$Jvet3gT-@+%+Ud?O3q0t`?DiS&uXk1os*+7wq&5Kwel_H+clu@H8W1_4{qzp#jmJeWhtD@ll-Ea{j?erWYrSs6`JD%$=r-!#kYVKDggt>q0@4wH~qHABQIC#q({~;le`N7z2`gtZ_Xq;j>Qk_~UB1O4Xu{9*0hpT+NbS;#JHm3A{5O`=>m#pxd$7A;$rM^wFM|s!t^lY-wNO&@XVgeB6N#tvi(&MHEXL_mhs&?*Ces%}^tN*t(y*NgZq0Vz#f}Xt(8Gt;4LBB6Y5I!T`h!8&@Sz8@O9wpP)3JItm>}#L-N<p^0oLzRIeE)5D%lP53LEA=X^hbqZKdK_l4e{~Q_F%{*f36|1D+YF9EvZxQjwp(n0hTigS|ARLzyn^{+6>+{P$;@mE&MAt?m*5Jc?irb@t;3Taj7Q3Tk_N<hoI~G!EvZ<m3aIc;JqyiR};9$JWPtmoD5%)i)Q(TKHY5LR_iz|Ha=0>6tJ9}ZBQ9I^k`zpCFbXa6t#D+q%%0LD+k7lry3wK`)o*%OekKtA1lh%(J?zBG>UqU4s=8l*<@qfrZm(P~EcZtTO(eGF1*nOKTRW+h~KLz!+mM>%4KI!Z$@PIsb;XdX%4;H}9Ay(`TW0XFuZ%tKbCr+v_eA)h_12>?&RgDDvi9#7&AH+(vkG_>4v_qHzREz9%Po!K&jQ<DF@Kfhg61?a?!cp_;p_+3LyzVq4VD?fuTc|j5lBAC`4{vE1ivfmg7APHZEPEj05%K7u%@7sO7ZJNVLT?B{+~3L+$*e4ap>5yryu#w5wBHX@*&vtT;aWj50n!n|5)dMV#OVEDC>zMJUHPMeg)5d9fy>0L>EjLG#D^d6plX`cwBxdvU7Pflj{;%z0qc|~iR7=3d&tok&0&yO3;>vBKCfDFiG2?K^USD{Lrg)>k<~aU+$HmRABOeUDDq7ft?OLQLksv?X8S9td@elK_{B!6DaH=rUD;G}yFFz!i364Ma>AwC^NBpoKfl+fEBjf(1`kJ}3C9a*i+`v`$?xP$$p(R_e^9#P*LBK*DT3)sE4=2?r0?tai1^zI=-^AEXDz<XK~IGlUqn2<@dke_2OcygOH$)FNPe(~ld`uo&M+IPbe*@R8V{1|fX}+rxXHuKdsKBV@qA+Ax`Tk=YD}J9+f{DBBqaC-tF%iP5t<fpc1^Bj;;U3Sao`<;%6v=eLb|X9%ODr}8zxgR{7WRszUqEdV=1uKf_s?yR3_$s62OL5M`ELhPn?nuHjITo^a+Bg_dGm2LB>eE9C-kMQ1y_eF7aiO8qsHq>w&8~UjOSZw2DZLW^RmNWtdD!udBNHkUp38m``Md^w=ULMh}+LyH^c7cl3`Cn4iXeUk-j5ijxtwhA|u|m8rc-N@M8pR?isx(Od4dJ|QRg?C2Db4*`|2s(D7}v@-M-hC;e&PQaatV@Cv5_=~o)bBnxfE`W>XmC+W)!na7m;`+mCV6MC6|LvL*opJ@np}&MpbzWkGw>%7Y8ta*oyTeOobsBT1GB=-rRUzonMKbcx0Tk_Rp{ctMYSLuF`yc<Jh;rsf^8p|A#dBoF3fD5w0(%7I4?HL6RNrNnY6i(b4**w3>SNEJ)VzfaLlG0jf!qyU9DU!IY6iwj5|QzHtWyUFduwYs-BqKHH!jf`T(Huee~2~nz{FwvZ0?Z(x=*fS3@9-$L4xrUQqhf!%Cy`U53HMvOX7}Kipm0N-B1m7Jlif^2p`J$1|4|A;%)4GmRfq&Z&FCf@6>>^&KoT&bL+OSPxHm#SM~$1<~r*vA(xt7OV9!BCWC}NORJM7!>M!`&y;4?zTy{>m82j-QYrE$FZZ??PJQaR0R7x&bW!p@MEKx14N|7X4+c7anu&oFlii8_gg<i`6QT(n8!~YG<*NrZ8%`Y>PNcv;H8N$0a*EUFNEj(E#ut?a<2-NiP!8Tp-*v+vG^<w)9^(-_h<!*%E)>$RZQe^n%Mf%<5F{|`5)5E2Tn}VybVPAF|HlK|r=D7bKx{g;=$~I6Dv|lwX}o6^m(3Qm2?!&!HNnGaUx8#pX>zH3A8K1!k`9(U5Dp?C33VbYc!Er%oK#bLwBOYPC)ZWw<YQrd;h<q~XgSM;o0g!yZeI-Ty#gyA7TfhgrVvvEi4R)_$-7PbxdN(96+B1qYKEu{%)s-GSR(qmIOqkq(o~C3iSpni%Gw9%YRcBtwEZ8ccB;s;3gFdnROzHDpa9cYySux0Mt*Ou9H_265{DHup&_ONtpl_JIAZxAPLaV}q9$dEIE6jTl$=A^;-agJMMAdjm4Lx8VCoR@fEgYhFaU6^uo`KI2+L3%9#B~%qEZ|I!SLX*(hY$H7Eqb;FZ{zFwXM=Ihe#W<r!^iAPKL)h*O%8JNJ9(#?&7LD7jl;6@;qMXS(d)MBt%_YnT$J1T~mMa%Kr8k@w^bz#xz!l2@I3gW5rJ`{GSsO4IC<TpHWU7CMTr$WsI{%$ixE$4KDIu{zvK)*oxyvK#-W0$OZcyBM>5ZfH))r`N;lM)ZHFA=bUq_H5Bsbv`1ekj|TgFLDsgnQqbuY2@xs2(E5xnF#%zTOuu$U>+U}COXBRtTJFrIJ(yg5ENnU=e<2ls758@d2FXAv?4%IWfjWFe1P>4s4iL5(EW>1=h`@j+rI(@s;y?o8y<d6hy?_P71YK$Dh{y9m0tfeQsMuOZzyt;gzp~=S|1f2P1Ox>U5R3M|xNE)B<pc!`?_0`9F*X2%TW!43O6Er-BtUr3^*6af-&G)j0m(UMcMh};2_oUqn5^|>E@Vt=hX+SPd<slB10Wy`YQz8_hRi0S{)_+w!s34l;9&5Np@3BQ%)kYiiH1<X0Td7p3_MFK7#dWVoEuV<WbvRm3Ee%oEA$|7*01y{lT9{0IrJ{6BNK+=f*!O^De*^uXqec7Vd6%YPy77=go=t9;XU!`%rA$Wdx$O|6JRGt4-I1Uev}<i!=`jh>(eNo*4xjb>`P;9!zg}9Tak{X)|qqlM4Kt>D?eYp^d`f~=3`C_!2xWQG6Mv-0D=Ni@c@E@35W-Y`2UasXaE8dxB!9!$OMQ97~VS~5Evr_1lYg?E>Hjk43Im;`~H@?luvQ|8D+im|HfJ8#4=u5y;?i}Ui)=UYduzb>BT<ZqtlnN`n>q(l$FMKug}NwZ~VV@I<9|jj32SQZvQKO)2lnZ7~7}*HPY*N()o5ur+CJfFaP~7wq9qI|JeWEKi>LI<zG3mwU247bYAK7R{RrBX(@dw-EEY2y2bbLj2@-G%Q|WOit$f8{iRoHXPy7?X`KF8+FPl#^WV-oXTRI)xPQ`)Rnm_#Ryw2KmRGvV`nOVfWt?~3=(5uPTV;Jbr@bz_QaU|WY(2)8kFBiNtv|KWPM3IAS?yb&Utd0@cJ}o8;Md0#T9?*q^b6_zTk*SeE2-m3q4oK)tCSbNtY2lnow5Gc$M5pz*J>-Z^!mh>${Ubrv)}kwB(^7A5*<SGr0_b*CGmXu;vse%Dl>OBY`c0f8dUKyU1Co_q}^|%0g(Q9OvnG{T<mZ3=J8juE^amo*~`{9kE>mmFvAqOzmT<7A3Av*z1%yhcA>MHywCAa`0Bl+R*{@b#gH}{Cs$}%9Ljoi|8C*GW}^#dbKlsM(u_YHeRqjJQz)i3XG>cslhG>W%<jKuigO92=5FR?utSUlPJRk=MRFLIhmM@C8a`OmxidNE3z_;uOx;0B9n#CNl@L!zxgc?D_Myae7PgCFo3bmFvI++1H9BGI2=YjT+4yLEl+1IpGcG=Kv_|(=J}K{n&B1AJbF<BDI6iZ{&p16YFcNK`r!HaADVZpfCG1Stebjz%Hlf&2eO&0cbj%IHILsA1R43}#n+_E*m#wF>Rwa%RI=4_pm>uIZ1z&!!d1dtns%b-YY`Dpm3?Do^eljg9&Itv{RcPJgD72(Y@(Wm@ZZ<k;%R{p=Vj2naND^<3@*wRZNjMUzef)78bE!E<QJ91y<xf8kyfj49oW~_nwr5t_oFxfI;|NWehZ4Ij(=1Fg@w&uwgy~FM83HLu;ubb6IZtbsREeWah>)W?VQfyyg~aiae{5>JjozT(j#0{{ql~t~m$WwXT&P#hW{w}e)aZsn!SCN$8Jf;&XMFd#$eJ~p(-;diRVXyHQ0NV(YKtX8h7V1{9wsE@DV@D+Q}S1t6=`Yuum9008<QjlVUkq|lw!}fa9;T4MANdzyEl*r^&GyJDK7H(=V3uqy_s_rJv7qmmUCm03jK;v&Tr$xBHgUbTA{ag=L8n213?nS7*1TXe*GxdK%bvbQ<n5vp?8HUOTI#`Ss|ArCSjFY$>r@5%WC%1;r`kcHV^5$TxDsuf+R}V*cA$0mWFGLZESRH<}%e6CQmHPyD)8GI!z&i9-D~h_*fo%5Kzw1qk}*Yf+|g8K%CBHQ7%xsK#h4&lBRGTg%r-ESrkQ4-LEJ2kzPk-*{G!EIJ8a-okzz|TcKu^r71Q#Py+Kz8<VNZJORT43Mhf1E(+b1@MVj9!Cp$wCTa~uQ<+9%Ps*BzqNMi&V3O&QoRz^O4Mj~Dq!@qJ`!wisA9%sev$`W$OsG^I!=vg*nNFuebtH89LRUH%QO+L<8+W<>xVSR<^Rkr@H7I}j;zKnCa#LgZVgi&Eek}d*H;I(XS=QBgR_6j@0juv5%H(<Z5WY;I4nr~R8)JT<<grjTHY6-l6q6)5#1Ki8{_vcUSW;%RVwWit4xq7i_4~>>!_al*2LvYxW3=-rOk&Ua<c7*w+R_2#*cHCT0<zfhrbD5=U}l=8iP0%xdkLi06{Km?RD)}1Xo#4V30;|IWnS*SGL8ak3ax5XRlU#W^Qn5OI5?<|Ms>K&)X}Dn28p{0kU`>7W6q^aftoV)FL~%{o@_X4<5`xwu8F}>Ed+uM`D%EO;WadaMD;~?Fo{G1$%Z6SK%nR^k9*5G%Q9h>SGfrX$6t@5FWQ2~P1xv$Q1ax{9sXLpP-64Tix&xtm)9h}#Q6M@<0m@^1OkDkW*2jna)~b9g!k4pwQ90}Du7z`SHIOgO%*`hQ-eBFE*ExjoW+S4MNyRHRh-GOYHHWVS*B)%B-W)blI!xQNlDA}y83F$`TDf=xp3YkUDKPMMNt#g71frhD-1<pCWo0ilp_i=QPL*UEbi(IdpTq23i2*t5)HmdXdp@XC7>R48L2J2OqZT6FLQKL$xS^?D6>R^me4>#DszO%#C@*o6Kd77JQT_0nMkh2{LOixl-g9)>4n~>KcUdnlmhB#=>aCC#!W6q{_{R5Pte<A*jTO7<LMlA>0yjmLU+>rBb3@X7rnh|8|#ZL2X@}xy^TFKX{}PW{kr3N5{BZ5aY{5a8j^Ncr-p0Ix-jY9Y(-K@+m6~}O=_C#Jkp=i<#blU)+EHvx?@$cXy2X0981kgb7l(uZ0W%Fd2TK#4aZkmiB7Mi^*3>fyNpT(MpZd5$;dB?W^Iyvg_7hNo6lhuMrZxn!aT1!FO$(UC%NnTTT@IcskK-^-7}kRVN2~shb>}VJ#x)s`&7tG)|SpO$-&&Y^93n?UduFky`N&Y6iN-U`x41v_jtTTOh!0q*Cjvpjdit6Q)LMAi^*ovg~fyqM5h7*#$p9h%oaLjGKd7da1shhNa>KdUPxhXJF>ngY^z;73E`BGQvFFyBOe~kYmdF@6z3l62oIS_D4!LoPU%=^TZ&cUQtr5T_!_gQAiAErvISOT>@BFr*mXI^s0P6YjU2K%YKc({Hyp@?pF!QKo8g}CuxrcDG%t5lAjsxpL*s(VR=%u`a->*?0)eh5Upk<MaSy+vuWW%XNRKjk$WN*oQg}8U?0QiqOByG9_$Hz3H0?s1AJbGgHKsgiP(qmspN_{gI_Sb0bm4R;Sie{>G*9C+66KjMeYR7&JsA)?^8^9$VTNEZ7?_TjDd?Fa=$I=ev;;jJWQPm+0R%(?iU|-E&SC@)6-Y3+M5vj99C<EP?)E^i@VKT-u`D`YQ^r!^*RTCLr^Qq@aHyb&wMMrz)`;)hh<~K<XQkBIc^N90aELhmi0P$R;wobU1c?SZA%g1;JW7V>w_ze8f<_WVc_BOagt!qtA^_2S2A2#X4H@a|KxD#3M<$5ChpGbhc|ht9R&lhCi3y2_iHJO*f(25%R%@8`fK-9>fv>bbX^r?Ny%f*BbU5`^YrXpPD(l;O@wHgeIDJZLe_C8;#4fSDbK2<jVxLyh+EV_cZRJDi9;d&{S?86rdiB`JaCxEhDJQ*g*6CGN>|Q<AuP)nOD=o#gPHE@E=szj7@Z$GbDRz5pg;zo=DZSR^{RyMAxZlS4A8(X0M!(mqtZ@CIZI9P&Y?l(o*VxV*y-HYNwO4<9oiKacNUI1Y7-Wiy2qa+Ou1#vDWXc4I@ts7;Rp<U&DO+F|kMGSo{zGT(X?LA5dJ~#74Bd<{|MYen#>^BN@8l;;S}LN9o>VX@?lvBXvV7@P8=aV8{CGSbDSGfPas2t!(pjav?hYs_cmM(70fP#@-aEa@Tc@0l?SGXPxBN<{ZF=it>a|{bCB(~z6Qa6N3!8%bhmop;*#{VH7|VYf?^xyN7}-U`N$3``W}1xotm?PS2o(M)7TkjLls+acwaJ(_uI#4Cv*)z*yiL;_b~o!<8Ea<a{4`CjU}#!~rd4J|KFs)Lp=$DEADGrUskE}rs?o4ZRkN+KagLFjp(|8cF}@LxX~YxurTAKg8A0!i4|3YC_)@1HtHpTETb<5Z>EmhdZIE9b-coF<oeh*;NhiiqLQpy_oDcR^EG5PAQj6=XoR4J+WlqI22J3LTBae*6hGda8(sjnoB3#yG;n7y*-DRu)VH{i_AYfAk!bn8~!y%oFOcdP<J)JWg!02?)2rnY_dWncKGSkKKp5+;9*4E^}Sx2quPojlU8`&*+;{%!6l9`23Q>ZCRTd0n<u=jjCYuXb<AjD?vutN6a3QWpGQG2oj7&&(wstGCX9OlS^NKQJ6qKGHwjS7x#SG|i1Pv+!GrlJa!DGdw=1y^yLZIdC6!ve<BCliawg@X(>QAB}?GS7AsDO1`b%o7TW4k`F2(nTW4U3n%Kh*afl0hE_+3lsv-n5xPnVWg2b7czr~_IR-mCVw_ScWlD0p37s~d<hGlyQow&td%7j0SEvA^H2aNA`wqTBAGZ1lc@L})FX?P3Q<JF*eJ?E7Bk8)Ffafx0000W007U2RM-YYx0ZNfd@H4X;xESW@)Kv?s1uZ7co>*}wCkZq*}tbl6uyB(Y7?V`KDU~}L^fzP5Do@Eku1glwuS5>X7DQTP{JYSn+*fXtWqNAgv<Y{@oz@VfI{QMm&6&oGAhlRAeZPdXp4T;bm!y*+Z{m?%GhjJZdH)N!NHPpz|<t-s1I&rCQ;c?7}x?h>$vEh4mRJxU|P`~KB+*F)UZ}L*vf5SDBY3!A^E0dO(faLPQ)hTtS4;xUy=DdpI6Us4f3|!6i6CUlvN_4HY~DB&)U6=1`&AzYl}{Q@AjKUnOI`U+N($a)0wTxQ#n{B6me5|uXT43nV`Vsf?lF`t_ukN@r0RXq=l-kG2x)Hr3HL@WafChvEic=MGd~HS9LQN#k<#oowhZw${OUNWHw?Bb%_<+|GWI)4<TQBje)7tpQpwU5kcUm$(!Ro!^_s1Pc>ly+=x1Pkg*Fq;hOY%43bU3#wJZ_|C_cUHjh>^jEch4|LxD3<gDayfi3>X`h_X61H+-Z>|CfM^TD*#-im=R`@ha>ZWz!%k;F{7!|{0t9eoN6)?E<appFzCr*%9R2V2n~yl=ua<09BA&gd;f5LyG)yOM=2j`B4_!vr!C$dI6A(1X{EAecX#sA_!LG#d6=xp59jkvLXk_KK(S5#v<ls1R*N7O(auN$@AW(Lw!1{9r$Hr=z)?lS3|h*|38{xxZghmql1DgX1Aq9UswontHK$Xp+kFa6r=zhJcD;tNiMXzew9S%9_lm4#@r5afkyca*-6l8X>H&YNogr73cXYl~Ixvoc~i3Jn1g@VHy-eN|PZCia%$lB|N1Zi<z$Uttug>$52eqpA5=J^T%D9RXXHH2$!Coy3Gi=eZ4))6iM$xSAU1v1u;qL#YiqL1+s2~2tNgRT3xCJo!p>Q_R=5<eWVH>z$XIHy8$0KeKNQ76K}QxO?f;cs98A$a5@~D2=LkZA1INIgW$MJ2u@ZeI3o^^%!|H?nKqdGP)8<eyD@f@(Pe%)+LZ5achwyegx@upI8qIB{$)X+@TvMZi)qVh(f*Bwpg`{zLQkjtS}g>2I6r)w2!tUHpX{E0H!4=ES8y-q^xS&EF>><gP5R}5?+KR=ku9Kfz)up;VRsKHD?^!=44P>$vr<#wF{>`50-tF;qLruU_;^<7fa|G>7*0Zi(Xi5-X9EXaJgz~}=?$h|!do7ofkW}K{Vu=OkbUdi(UC)7@OQ(0!tX5$dSgVCHQNn?hRl{5*%65xPy1)V9;bA^*qq&f=tZ&`Tho3ikuGn3m2F=$dhbvaL8#ba8l2_m4aUGSI)y_t9*S;mv7v)<1YkAcf{H$KLp=_1TaJ!J7a{hb!3OD>LYmey8j31bgv=6H;;S81NP4o=nJozS-IW^VRt<)O(4&8^p&>8bygKaiMnt)R>hOIJN!aUJAyTOQ&>Z7zLhv1@QgH$h_^Lb}kDaGt^vOAZI!w+ne#}XrXC@%s-!x1B6jf-dRR-_}Y4#2bn{P=lA0_eh{Z|jxD;&PCZ){~Qu49pu+-+m*|8|T9WjZuEyXtXj8Nr(<%`aoA-I{P%Mo`RzUQW?Zx#p!586JNzpkn*%vgb}*EosU+wu=*`gftLdC?fI<i)5L&Y-VX3|0MJagef)%CMXhk+o%|LuUkk|wsEAEPXT#Rw(c_=e#kDd!H)9)g5!&AnIK9XA5Rt6*(@xSu0kXzIDX8zuLkAz>*cx)X~B(cs=rKz!pMDvpFDrCA#cvy=*@S0IPVcok`h>3v@9)qi7_54L$1lDn&~b6#}nByQFv`^C5GY-1t(_$GOSXbJl&dF8)rL9mou0$MpEfd`!<22%tQ9$Dc!k@Q*M7T_${C3YnzpxDO{h^FUZUUz_rK9YHCC@iW+>L*E&+9OvMLHGMJtF0jFTw*TLSvrjx#ZwN{bR^gz`bq(X?(Qco6?<ncw{o?Hj&Dn0gz;U%Xz5l|IRE(xxcHLApN7fSR1gQ;Q`R<!kj`U1;1?!WZ;qVKo+G{zDiElVC_xYK7dEo-D)Xkhp<OLi?z*hpqT4A237`cNcz(uUx+(8Lo|OO3pX<`vKyx3??*TS)dfshiu@h+LmkLL)@m<^hA33|%+wFr!3NR6UPR-RX1*#?FdAe>PtcB{-;DzzL}MxuAhoK;=aY(%jQDjxrk^cKHyMFDAw5xECzcn&Rn3#W_(pzx!AE$Sn!I9C<ik!<OwBgc?|bYU`(3F%>rj2aW|r^uqIz#vsoQevvcbtJ&2N06R0QP04sDRwW6G<(%(j4Ggmyb=6HPnjZ4`kcAPr4Il?nlsJTo)=`tLn4`r2;9+uxJe{TkIl5wu3-bw-!7M2`h}JQ-c62rOz|pP7a?VJ>3zou?Gcj!m!yA<A3ho6)Q=SDJ;VR~rsVtbykku=EV@~L8ia<rGt(zdp4XB$aZ`Rle_<Q@Y$@qzK!+z33I&^85-fl+Z3wRPbSkNWqbX)+y+(suvj>n?O3OO}hTBj`7>ar(Po1m9DQa(DKP$rc_8V_H~)c#GiJQ{_5@aSSRE0SA*r(r_RW5tC4$Sr+P032$(=p7)*OTyqW*zu`tUt}*GhmjknMeMcu%##OOHlwm^eO?>NBhcwE@c}^^{QrBF+qK`&@soLN^RvN!s<n|h6d^<}a#XK`eYBB&5JqiVmj1c|!I2C~DcHrNJxHuT7mq_Y8mICd$V=`2T2cL}QgK5)QsAdW2QSGFqi;+uI4H(36}Uy=CcS1Scd_leA7+`$qVBL^4&1olekrNn0sO_y>Su;A26cK^klKLIdL4FmihKw+l;K~fcU5gJvjKuy{6ft2mC(J&x_4TMc<p{C+%esk$?*mHP_HM{U|3pX_M0PCa1IvaWD8$`%>Ri^*d^?d#fOyYQud<0-D7O;)|vk8VqH^JR}JWLxQ5^gp5k;s<}KM&eN4P|y--gyq~UjAT-&@xExz{mS%S+*SH6`>QqrA{qWJ4aFcPy%HPkIrhM_FjKRpx1j~@j+t&Z#{9Oj2F`61tS$Emy%XKckVWY1c98z+(`MIj-Uh+WbFF%_KCG9M0vNd8leCHqx2@gq<9Gwm^pf3YMl1!x=kooLPR(*>|m3<9_iX;mG(;p=!p^HEa^M>yCCQfbnEijqvFml7D&9eAQStpt#ng1J-)Oub5=zExo94mBjw4}r#zFq25ET&~F&g2KK4C21#I1r!8V6905qUe!a%R+P{Qz^I;z)K_q%<72{w)F`$QS}qa7zcUfW<w(wACBo0Ir4~=No36oRRSqEB!lV|aa|wugY)xxGzVjo2SV)n3IujFtpQnkX@1)`K&^jOTA@Jby3p8-zeuh~eXju+ZjV74lnu<3RW4l*(qNsBSP(a^wD3UC~uHXYxVq<*)Q>;DTOLUBu9A(Wd7OfyXY@phhW)y#L^S~ZA$@AS1ozOu)?@y4HqaN#ZC%T4&4YfVgv-C?Nv5N0MMWU^(CcGB=-ef7OdGrCxg>A9K(gL!bKMmzY83=rsW6|TlSZi1U#dMG=2oyMkq>60^ApPX?7`!MjrqM~X(<keYD3lH2ql<e(G<!#`{IdH?J}B$-<85nG#?w5eBnfZ32WNak_vlL}SFa{S{1*skE>Is=xWbnDyF86H{n~HUigv_Km15=Z1bLO_Hho+7pm{ENyu8ay^BZKdYJ7#M&nkjpWKx~QPeUxglkZYyXw28fhZ0;d5t@1HCHXaMN<Ud7$z-o_v3AT5d95?tAiG4j`m?4G870b=V((kzr?Qq%)L62AA$S&@*X_7)CrB2<yzE6ysc|tNl~GPOHe*ynYHGTAK%G3_TM>A-RZitM>Q&}xlNrqB)yViO8|@0kFFgx!Wz_>?%PhdoGg#J&!7Ee$YBee6siuv@8STsM5SULAnnD__VX70pDLfS*C4r%xUH#%{MXJTmgJK*p?J=#>W0{ri*@>a^&J=~G{O?R??wRHnyava`axRtBC*8!2gBg<qvSKs!Ue0E^s&`<?xJFByiyPS6Pc55mp|ItL-yx;*uoXlYoLhg{UQR}tW|m!r`*Ac-Lv@U?5+EFE%2dMMp}6Zt_~yqMIV^0O7OlEXxb)LRaGKH&iKX+y$}`K8GkLp2Tk?f2aZ@FuXzL{+3v`c7<GB1;M$>5C&!HGK&6zH}%6(oW`D%+1X2-BwqyCJMJ-gip5Wd}UacK89(XMVW{9?g4!-pF#iNK_`BcUZM?7qSIKfryl^A~BT?TwO3&{do!61!#smWQ#Wt6Jm|RL)QrYM$p+fUTzG+=-}^CG6;JobG0;52$$)jai<(4@0u)xW7q*Zz_=?-Ak4JMR7HG_{v!^P55f#QG1g@lMA6(Fk!2ZMt~Ur@{NJCvcGY{j-bDv24P3)1j>(D?7%>I?}>*Hx>dygR(uehv&tQcgZwjVHQ8%OA$016wxV*@c+au4LIs$2QeYPUkI4qkiCzJvRwaS|Q+{uswHZ=l-0?I&N|&thvlxCV%sFOOUgj`uu`G=p4k6AWl&E~(a=~x*@D9Vb?DvFfEUCD;%mQ+zu55)t_jBasMKbIR?v%$0ntIU5sQudlusC`G=pOK9>2vb7b;H(kw_=caC{#g3hG<*lsU|K0VSs|DK+e5rk>Xm>yP8-l2cTCg&1WjcsP^I{*g&jy>drD3qn~#7$!mvrV>Lni`Vb<Z-`WFRyyuZ7Huib_Ugv=g48YTbLKo4-IOY8(C{a`ZG0+8n6z-mz;U@HMdPD)O$8ZMT`0G;8N;R>ohNfn84NVY$E@y@E@2NJ&MFMS-`XQp})lAv7sJSk&8csPrNwew?D8w8XS1chn`Y+8fYkPL?4Ex^CS4pXo0OR(-#iSw{B1(vT6|v>fZN49`u_wSJi7c_)8E~{Ojly4f<O;`R&Q1Sb=aLm^UkLo>9~aZrvY?#r`O7NJ?O_Cc6){c|1mcr$P<V-w?-_4kG@J>=>I~?lQi7zF77T7Ga+ztmj^_g-((@@f!5KQrmW$$Q(JQv-ER9RPEo^7Lzw))5Vyv*J(nc6V;tfOd#@PObt)<1l&f0trG07>u=BlPgEv%8f`trq2NX<L~*LyG()rJe!+EpUl7`2GY@w>-Pc(Ai*WY1m>XwQ;@*eBSRtP#d^ieHNZ+vAyvAkW)H<e6^*2S9v3sITmBLQ!RaQ)he-=JX8JS2fw*!Dlt+*lHHaDtDSxWYrmp6OTb8&95Y2m3Qf%NRXAV1cyjW*~f?|pSh*_JLtJIJZS=PIcq8a5Hiqf267$>om~|x2uH7s!$zXK6Hh~}Vg#pdM=1^!XB-1%<j1JQAIW1yqG0wuqZi*Jbe7S&MsKisdxfMO(HqU!zT<kVYQv#VD08O6U_qyAA;+TNtVt9Wbc;i8OTLnh&V$Ft@tb6EEL??s#v|WK#{m~AK2tTeM2fH`40M@-X|a-c*Q8ow9_hq5(+fKI`Z|{#1sOjfEoo6NtfymJnqeou1Z<xTQtILyfwy{9ly*^LSaoGHISe{EIXd9^fN=D33<3T1uhon_ei!hljXuV;l05?8{I^5V1;E<`AK`li<m#ctnL?%>_rn@$+=TZMacUoO@+zy%I~}p8`e72lpSo*3FJ$LM>c%Ct9GdMu7sKu`tlAzmGL(pn9dVB=1nJ$1@@F8}NzF(&rcU(AVgQ6GYV?i}j2w;>Mb!PE(t*VD4l1m9DPO_u0ToA4{TjYZU`szVlSMJ>0fD$JF^Oh|8lp{wEO`OzzzmJXuTfo$>f>i&`k8F6P>*1r9%^{ZtOxh1%%f*!ye_u_6>gayt^L#bJAxvuI?oD_F1V-%Fv|A=$-5Jhci|I{;mQ;gh}~=h`b)||FaBf;6}CaftyXTUWry?#4iw#kTsryPfXbM|1diPp92VFjTNX7CLNqxST;NZy%mlHgI5d7^q1k%P3s>j)eJ^dF5MZU7AK<T^5(XZ`=-v=E*wpjAFNaTc5>ymDQ1KnBYw9p1F$x7yXT+W^lo9Z;!Osl~-|DZdSY%D7_yZ;Kmlx(b#CY4ocuqH_mFZSt0uI1%-9!m`RC;>OGF|<Z>FRB!OJT2b(-=AQT6YU$i_~VJKGINE4u4U6Y$~sT04%1)jn8xNgmHE^u9%v#RTj)%8V)Vc<a?=jS9_`UtU>;|Z#^RHKOq`d@Fi)9QH4G9`B&f-1u7OS^Pmq5mfbqup2TMNPIV!M8{e23IDznEe(y8~a??>Zxq*c=pREh(ZRZQ<<b|QG-RJX_AX8OJve;jETM3VF1;+xgUprmdlkZiBTFGA|MmrnBiO?pT+SXqi_1O^bIF?L(n_n@MKKBqb&e?#HF)YM`m`pM*epRbA`O;=O1{Fh38%n8e8Gkk;yC4^}Pz@+hy?b*vh?l*#FgCRUq+L#tp;*pgh+$%q&om{Rktf+bRLYE~R3c7w6~?AzrNH#nR3WBu{lp$XlxX`>T)*4gt22a9iJKzxg=Qg)TJ2@5kjpHa6eTkG?prF56j%(m*gLS?DT}jXb`oyISL(liOuq>7<UF^|>+-?IB7{>Jein0RO4fCP@BM^Fp#6^SQ9rdu9kyIXQ$8Okc0v)FGTpV<?Jc8|W5-pm$f8Tal-xJVkUgejE9Uzf;1LLLOCHmfvs8CnN-CqtEk#FD>;eLgW-+$o8DV9>(t@|?g+XS%riQtq{}%R?S(sN${-5;sM4h1x&$#@`6QM3~5!>?4gekZ{2?d#nTJL#s=3DDDT?q}}NRp)`e>cPm0{p@YyZ#5R@C4<98(Cb>NP)B$dc1+XFSH6O3U`bFuNQw=$e(oJ1C8*n{r6Yl^(lDg|GUh83`%7-5;D$0^LoV&<EZZg*i8?gc4k&R?mNsZ(}~-A00V44frTHVt(*=fE1fPmxHRhDTu%}~=-&iB<K7iR&_i<|r|*r{O?I?#%BH?k9P@R&`@HDY?csDQniCLqYPMy}rA;6WAF@7*fj=M!KpXP;M)4iO@UI9gE~a9MTFigjOjPFoj8S#X1Bqv*LzFAKatq`$qJlI<C=}IPT<!v5W|))BkS}A9dHqdrF=4QgV7^6a5MaaU<p6kGEZ-_T9Meo2sRosEVo$MY&jh$30CxtcPYT-4@2CN`Mg$_D$oKdYls0ZxQrducMuC1J-TrjO<7Q*4-PNE(nv5WOCbCn<{DG-X-qV3K&!yof=czWc+na}QNf;WeDU{UAGjRZy_>GA(Jh(?J!khItKB5;<N&a0rB1C*wXPt+TLB3@cEqK$D>(oF*A*+3p9z^`EKU5y(_{O|6JzYYeLDQfoQ+~K(w`N{01+T1t?JQ6_(V`ybXr+$p1Ttxti(wpPSni?yV&?C79bNb*kO<_}*Nc$@uKhma3_aywL0({S6GxZ*9APNY&w4(DU!{f)AoCVLMZ~=*ypLE=7Nqc`{z>y5p}K(g!J<E+C<uHc$O&5^g^^)OBbfN;g(|u}C7~xO_g;qdc&dS(q~ro+$Le^-ua!5%-&35^R}`=&%xie3U-bKHrmx<BA&_&rDgT<JUeRl0>9Y-H*`>R^CJ`3<6+>8jC|AVF#Ya1AKPMGjum1KSg_XesdJ!;7q^LsEi|k{+R<Mn(sk^?TE@J}|ThI?sG#j&ynez}j!JjzpAilO*?68Ra8OzJp-}+9ag|*&yvt(LH2xMWp2wCw%m!5~qA-IW?c}C5c&@p>4wUk|AXDd^#zsdu2aSS7U0R{0yoowdsqC_;AC?zn4KoeM?U}k0yn{Q(()=;Vy`Y6ITN(`XrCOmi*O&MYQ-kBBBvQns%ZYrfZ-<O1Dh^*j54yFW|23;i8yaJ-_kmEh<l{JC(uqBwy<%F%r1<}NqV?^{2EPtTb0hZESyW8j6je(K1uvA1@oF0MYPx2YhF`4tx{Pt}_)`-Z_J^53@KFK7t7scB2RDa6UQo>DjfkKGw=J)t^)DL4N;2%%sy!Z+k<qz=hc4FfYrNh2Kw1|Vy&JCQj<1)}kg5oR$VPg|-mJXl9N^D#_Ym3{2g4gdP?-D<l7ZIr9sV~0o=r2Kb#b{uL02$oG5gu=@xpu425c$tt9ilzHN-!r>ljGx;%|xaTcq*p^zU41Mr~AbIaN{FnMwOpUfWr3@dWqI{I<}QPjh++Z$D}xuNwSzf1DqTELAIq;3~_yk;T!a@#Ma*to4=R#%tacGLEk6eXJx^sKji8C>+}9LE_5fa+z$QRL9ofIVl{UO8TRvnSoiYM`aqcVSc??!AJ6V|sK^Tf-A`}>d_hJXHe#gM<W7t$_t`6$D=QPr%Ascyp)7oKbbUu8?d_BH{@h;FxqmvTRH{g%XBN9R@CK{u7<>_8do7P4lIDjLF_zSJVSQo?cBkv0w*Y!SJ{u#PHLBBkSw#jnrZw#3E%LAo9VPEf_<WG4e5&cQmr9fAWl!RA>YZv)GUP$9vx3hD2|H{5oUK1@j=I(foSQaeYfRcYB65-LEd)4PUP=i>2W^kp@S!B&Uc;URShX~giQCNP_^0LZBTDQPa|65e*W68tHYl)q$~hBORRG){4t?iM4Peg!jb2v<9pId~VJ_ty!mU}UqiC9153cKx4#h^MB7nt=vxA%n6$q;~fm1wGC&1RIntxA5A=t-zEr>}BV3U=?a?zU}=i_S%xve+;>;msa4i1L!i)%$Iv`ql@Y~s;n1d|e9WSrFtZ4Bk2q>!%)AVV*^C9s96@CZ#O<i4p+2Ms#SfUaQ}2{@R2K0Dl0;GlnzIn7_aKf%-H$DCzhuCJPw6l(WV9L<eHY6g|;LQ>qv02US@)eHJ9E@HqgmUN{6Fwd3X`A82kShDvhOpQ59s22H-j`ccdjm5Ir>(SIlBTjD8jdk7w8m}dA5YFgNA#1iKEXuG@0G1>o*0gf5AsUm_zbFY*h~f%9C*j4TI)w}X%Ag#lRH_!1HBy*46hi<=(5C@UvQ5!Y-&i?xs-Y_~Bx07GA0RfUqN_2P&uT42_STcroDZDryg|~!2se+bD6iRrWRr-f#~@54#$R;Sm)(hzY7P=iNapO1_Js4y9P6NP{6XOv@BfAqC#>uYRgm-xatICXc7t^;C=*0i&kGztUXq8%uNBk;*P@)HQh5X=$S!wr;*NS)okJUhyP()DqrULj)Hmr3F`@1zq?W4zYlXOB_C%*3`cM&U7f(xC7VZ?q=sa7L($#4nSy@s^AXLCQx~MP5EEttFS*4%5ZNGGOEXg8LG`oU$dcc^Z_11@MUTM;+yg0pr6RGDGRiF@ti%<*%Kw^yJ=>CiWEc`a%IUAXT8osHrgvhSi>&KH}wc{7_0OPFWQ9}{~Z<`-wRtbR-OD`3*F-~H}Z<VYJU+nY_zW~kdMq9-odeHQ^5hlwf%fsSP7M;0@jb?;Q2=;!Q67`aGYLPd%3FY#p^FKHE(4pnZ7iNaoQI1=Ft&55|kdQl-kY(M3PX(vh(g=uf{(5Ds^t>)3K0S|u5^h7L8aOLJ)8Ml&_q?c~HJqjlwaqv6XpgYs4kL9MTckoW$q#%=Z$bq5y7(Y#=KwH1sDWeE>3G8!9@@$hzpIzKRcDd;(^(<d4lF|j2H(&5Q)(M(O2r4r2hrmeH43r0`vO5Nbq|2g?o!+-t^*E{2^+4((LidYoh69qO9;F6zwyxPDcJZTI$bRVOi<DmtCh)Y*UAxcImC(CLcUq^@|`@3^)5I_qpTeTxx;!0VU01va2%FIr#Me#H^Bm{#o$_n>H*OtN^T>*t<gbuFl;jS0DM~*O~eVVGKieip@iIbI-5-W0KRjYGa$}O`)m;5{p7098$jt6M9i*&je!n0*}u>RvM1~Ki(?lOOU-PjrOf6pADbEyvqAn>5C^+NYb$_Q`|tEIhth)SK?Rqp+IACC`$io`r$jI{8^_iEJ+McRVlIy$<!KJvpCPi)oS}J0mwTSRypR<ygY%D#{NdNMpG|Gutzw1R${nf~nhV)*#H1WdDmSh+Y~Rso7ZHetEQi8&Gp6b^&`>J->&fc9`>>9`Ve92TpuF6`ADqvdsOOm(-YjJOh*6FK|JO(jzem`?no{s+2K~ZId4Q^8vAp=l)zWd7@(7Ay$&TRuoMUk0$e+nx7$y<)fST4M!j?w30tgi2n<n0`2k*LaL<83GH|rIz!hB~#V3|e0ar30rqs&E)qeh29uE7&}{AtWpt%Zz%8y+?4P$v?3jV2&jgo$A2ohB?EX5bg+E4q^mxG$SE24jGS0Bnz%yJ&0aY-@2${HHJjiq$^|2`bu-Zj)jQpXHBFAdbvvcF+~9lN`t3%jZYtc+D0BmVRK-ObBs0gV<zm)u(Zqas+YJlR)O)VZp2RnWC6hWh%(peE_Hy&Z5@b{S}YDg&mj_&@FCv?^RM4{WMGI$1J3e8-GAln?&|diqL*%l`Bj_b-W3`UY8ts0vz1wBl7DL&%*Oq<P-QSBrj9|0Bu=l{#YQBMF9Y{*XG;?kGZOZ)@Zek)wihxFnuQI)K_MOs*=L7<9V{y#V#VG00$AaZayrUNg4te+ZCFl$t?#IZ7vR22wSXAJIEh5fk2pLrj&05)G7|L=VGMPn*(QnZjgsimIQF^936C)&{D%EolLkqZ8-*xw3h(3CENdhMU!__>`TL|<K$`hBY3O3$qUH#Uv;sd)C9}X)_4ZGQbP0=iVw-s<B@7*cocWS3tQNmQ_2i`y|Z|VOF0CPyT-rTQ0N&&%7(R5r!BkEEABN0y?T-bVohPRNpkJ4>t;0sk@RtX-+O7XJ01VG$uO<0x&|#q5xQpG447>OxYyUowS3~QlXtaOx(I6~;z2A94nuFQI`*}x=%T{n7s&ad|L!$88qE)`tGh2LkltW4*aNo@pm?*<-YjhzcaH@0%KC2U2YZ<6B{<w427A<(x8IAcW|*JBGs;$BS90@4w*Ds8&>$E{!w=AkK@1ujx5zfNXdeE=k&c!bPM#>6PwZ{WyXTW_<`)gi>#l1GN|_S89`_a(eFB8sHX1?4ItaE0gAK7##13<XU7m_^GG37R&TT~P=4{D<x$Na)%WIEqUgr^J0iNPkiMB*X4H$jwD0KloQI~A(OEh716{Y-q3)ranVmQ5rfN{#H?tR@$)k9lsoZpFhAp#8B-n|nMPfRUqW1^Nz)!H~>ueC=BFsW5;%xLm(puXy=P0|DLlTMI7Tua9ldYawR5q<ev8@`urmnO?Q@u=1Es0R<mGZ@n~NLYCDnLUHBu2@+pmW+3>E@|=r*VpQL%ax{S2OC`zrTzIb2xcrou9q|F;QS9HhUaxx6mQmQ14NcEmvx1`T$@mLx!&5`a27S9<iI@e{n6$=v?6+~c;P5DQf$`<M0Db&Zo~J0p{E-9X3r6^B3SaP4CbWXC*`y;w8mzq!=HbIUv)?i2-5-%7IRpnn0hdrbv?8MOF2hGG?yc-UexJ6lS^8WB{g}-v03iTiYggTCrY#yOK_NgyMTy3DC%S})0G353L}!x4T`AYnNw%VBGz9Lw^@3mhkuClFYi`*2C%fW=)*A4S!G<S2EbU8U?Vp4mxe%pHd+`%+ko<Gk*P|{!+ZTYJM6^MG+$5!FHjYJKh}Cf7Pe0#U3H@_tr}lrO3H2*hk3s($}Nr4@QVzXUs^?c0)>{KZV;z*am7xYwZSU!H*ZLAO9a}IbyI8QW($KCFOoJ?f%y&^L}!JWIIAtnm`c+z7P)%PYi+mVnF2FFL`*m1fc!&22)TpC^@aw=D255v*IrT6Dn2s9K*Os8rR;OQFIwHyRgOYm@Jv@KB2)D(h0;fk*co=@wU_@7<>18XGFS=qDe^@DFxZN9ZKLpYZV#4FB|&VbR{?eL6moSOceuCCUmrfhDD5YqxgvO1e0VcDJA|hrV#DhZ?^`c1R=IIf+v|(LdH!(1b^xxyQs_`1z&IDPdXpp$=Mx4l=5dSqa`xn@E%aCI4<RgyBPaUy^iFe6&>*lpaL}%}o)vQzAVE7BmzUOzJQNS4Qc8;kV=}Wa%k_R?0d22yvKLQJVtEiL<7<SMyuwVi@uzHO)qQKN%r_LsfNlwvX-4txwHxIV^c5C)&}lJnnN)=N=*)gpu;pG^I)kl4Maq^X3ExCTHN=_qa{r?+Wj+uqv#lPHmAG3k9+p-5XPtt#Lovm)Aos*!&23pxADYro3Stm6jG@v6Mmq_2XA1uiPf@@QW8Cg$c~XPEogj??unclnPc`-vaKaE;@p^m`nh#QaYzTb<H95J$T5p<y;!a=5yFGIVZF!7b>`VjAI0KpUWX^HyfNO7@@S8uxp2`D>NQD0X7WjiB>l44*w{yE0dQyceS3mnCkd{*VeH{&dMQ|)v36WLwdkMUj)6O)YzxaO_s^6AR=ZzX;e3~C7QN`+yb6ecK&C889c|%*rUiJe&*wd@{(hw5H9oHR97mabHip2H`$IEVRM1dlGw2#>+{e<?eE6t$fJ5GW!?Wim$T+Z|oFiiA9aX7|MRg9h5%u&8+0>D|wFLEXc<gj-J88o1K80T7h+72p?ui9+3T|C*q>Su6#_*3zXfVAQby?`YA4WgLibL$iyV;?hJ-v(O)uR;e<gwy2}kG>~E7N7ZCz>sVK<<dR1bZzq9!7MFVoa5`=3*`b^j-yH+OOHhFqVGiiQ3U1mT_OvD7hEV9ZJR~R4&NBx$nvuZ;R#FJD&mlpoy(O2(c9?JV<yI`r{<^yg@aIkM4p6^@UnT`e|eRd2$x9=5Y%DBB`=plZvYq{(KGigVhg8Q;(wIf(`RmjEbcDIsrsOekcS6S6~~6@O@gHBxYsN`rKSfx#FaNsQ^<EKGvI6%9Bi33UzWf+nEe1_d}(d!;+U`jNyaLw(6q;|FH?4bR%{W7x@9X71b?f){OI1eRoX^^r_>RUtwA&Q^SdnnxH0226>W26z}{E9n4xXlw7ZrpGZzhN@mgQUv5<E|=|#HM=^Xt)1rVxj@7`#!$EXY|EHw5X0p3n+M{Da1!;hKXz1%O>zyANV9ZT=a51?pCYO|Y6EAW}u(x*Kf51)x_2ex!fT;9(RvhlPsJ4pd0kdVNuUnfXV_o2|MKn-WFINk%=>*O_N^^|5dxJSKrD3!5}{13(Ie^29{r!SIFWajROaq=K!UJ*<Hb0?;_>cRBfngDA2Z7VjYtTmhc7<Q@T0LUlk`!e&~EDSk^02i(gGU2m-LvkT;b{~lh{ir9olefxQ5<#+=YgrcUBmq2*@@)u*fb(5&jY;zzXcu9DVYjdH!9^knii>F!TNJse7{UOo{c1BV;7F~GbMJl~ER_LXi>TpdmBxPbTo~7tWLEQa9pX}h;ID<j$C4k2lPVR_sk5mU-H@|~S@@)>K#yEQP~`xLDRoH`1H#XpqaS+l6*!I;=Y*FZ7T1MHaCiFGy@6H8rGPc7VJ#UHH5D6Hpv>!Yg9idO*1ggXzJ=R|NJj4LF4D7-U<B><iC~Hlhuy-b`cQO5A4RHH^HDDo%KSC0r2N4gCOPhg_VffeQ-#&brt09$WAqcs_5pHyuxQni`FWj6VptAI0m@mqsyy!ZFEBKv;&WI$y`cPMKpxw`*%enNB11kj-L7L_6NP3!lJED7hl<RJL1|f)$Q>Kw3v4l3feExnfy)Gk;pvd5-Brv}tLFeGF6<ZLXtB|%9_UiiT_Zo9E8vj+ZLS7JAV*k@yajHlv=P-8Mz4>ZqXiq?MpQyVu5p1ux{eG8n3gq0!b=5>ir5+EXVjvBVJ21)91?_kEJ&gT#xO0w6EzD)0i!k^le9$fO;idBUugRb_<S_%)*`NjGJn5bx81s$vDNWh7*Dfm!n+^fJOu$qUw16qdtjSzB5#WS8H<s>WQA_6bG_}Oxc$qMQpIB`U%kx7A(qOXT*hVJm?9Z*ss!vvLA=c}_$IW?Bmhtwp>#`xW%VgOj|Aiaq=3g`>52GD=6%9fXhR=oRDvIA-Z<W_ZlJpB&~YnXB5QEp-K$xzI6!K^e=5WyZH0)HP1&n=Moa6PxECk%I0sdf-+nHci%l{Pg@-cOF0kR$E;CZk)9!s}t2Hg%HnMy_ItaUfH_9FthiKG~)-P&;I<Y;R#eBmQLuj(%XcV_Q4-kZ?&uTuW5@d*kl9s6FKgG2t6NAPc9jNAwux&$D^}c_p1a02A<Ej)QLS;7d?;M?Y^elit4%E8ejSmP({ah`q<Wj-IoScn-=zyo&q*`EQBNOvUnXedbMNpb+wIP?pWm5QH;9lLVHBm%@p$?4cdB3La2WYKtMZh@Jv~+=?c*WDD82H1A5XKtkPOjZW_|hf{P#iBm`8wM#{hSVIX?o+aprP>#%ARKz`zlK~h^$x=$?6sJ4bj#2k{)SN=ui0CkjL$J@wuIjTw4Q1V@imhlqwnfK0WgpZ8|i2&w+F{`h!jsAt_uD7S~C4?rO1|m9JbT+GI#d%r7Z+RGURmC||Ko>R7vGzdrlzlC4s)uma*Q3UfXzDiww0jq4Hy&USuQsWrRqO*ffBaf~8xqGLbIp&;~qw}j;G06efMOIEU|A`?Dy<&p9w=$@ifn(n$-OTO~cftU7cO8wS^Yj&S8m3L_AWU|^A-TBTqvNcDC&;0K^CBlwiA{qsq_#LkxsG|b>0c5LT7_CZ4>*l=k2EWV~qzn0y1&)ZwX~_JM1E!NGE#q7$XiP*2reJj%?4C+hQCURy{`(f~W0Uo$0JnM+?tl-VJvcZXbrOMwUqC9sr<XV?y&tBh3_r7637-g)RNkI~r8|hl+fEUruS55tC!+b9gmOSZv}|Zi&~^9X?TDLLCKCuxbfnQeKt+VXr4bFt5;W(KQN1*AO_gx0n@V<ZgdTHfPG+K;@6D$ON^J>3ZXw1yd0@V`m|M!ZW%wuC7)Wounr<7QZ6h$W=2D9Ks>{NvQQKJ_QN=}nTQ}{8h(7<5KM~}hh4}uXk3&V!l)TcL>)T<?lX$TR!Hz&40gM9-JyO(Eq(rnRYBm^fZn=f|_-h#X;EL$wvPob-AoR!yohw|Tc|g`n%y#>a93Ox)5R$`*f?W&GX;oGf^~906;<@t=9P0f<#4y$4DPtlU#c!X6RTk5xu6b?jW9+-MRIyz@ZC3Ac9s%VJe*R=o4(4M^%7xEexj+|3BThzV7_JpWYt*5>jqCtQt8UOZh{b^5PgpUqMc~d?9$1!nU+|>JdN}1#p5j+%W(Z_~$`xh%>>@@Vp#2y6#ThP0`?Z-SQwKq*w50$K58#~p`e{irDRv^ZOVLhvyMzcgApoIlQXAV0NAjk)an1OnlVO&62};!NEYf#0@Id%ic7=CQ;PI6aa+3&yqWn7tQVDN}V5~$PR{$@GiR$%1_~%ZQ5`2|LZ6@s^3kYB_R)zz2$PxKq-e?`<Nauk@xG2C`xQ6HYTkMOq%7-I*kS#;*pDDB!uG{p#-Aim*>=f8Q&TZ6FVq=cC$@wcpFGgY~5-}XVWvlI|^szZ^YcyCCxqO_A=}!vAr@h%(f=a7A=z#R6P#ii1duG$F-^=0f?I`WSaYI$u{PccWcqQOUw45n{JOncr3K5Edx8g|Ann_**b$_v9A!m(RdfP0EASj}zE7eG1FU|l8w;jG3F&NN}0fPuOkjWFXJ6_S@X6<}x>=CTF4tny0!>8@+h%DU^V_eNQanM}UAZ>K|<Rib^HWVeq!P)?QSWL&SdwRLHNjS)aW>AAqqRwShoVL>keW+p4b8&#950#sp#%4HCpnQCq47?0g*~w{gd_LzQ=-5nRP@tV?IO(!BXsD}7WpA=M8F$r3XgBQ&yU1(!j7oW@{E3qoBbo#XBKqK_%9{hmP~wOvX<ew8bGY2a0&7|i(XXw2@FC_=M>ar24Fz>X^8#gMNT({gMY_f~IKis?C6eE$R?*M5X-Bc<bh<Qt5c5`HU;|0gv3-f5v)HQKKeY6>_CW>=51tsE#(h%pBbS>SwpyK+Vtth3SH!vTDxIGk5i~~qbR_81<G3gd*c%|L6~uVgmP>Kc2$tTYglp{%rf2}0Np~!KI=!v%B5Tp@2=^Ts?+Yj&8&zdsk#l3b#ex%kC3u+^s)9@#sXXG5=*=c-rt;cF7#g8qPj$L2o&|wXqpK#=x!5_eEPyv@f#FaJU52B(X=W&TaH}v8Zi_0^!bG4$q>S4h1m#uiacsu;2LpQZ|0oQE<Z1S@ad2@(NLeqCX>&ui9i4ih4d`LMGPL+VPmk%~Xl+Spzf5<Nv000dbjPv6i{UYwTv!Gkun@V-d6S;CIIK-B>d-3)rts~9<pr)cZ{L8KB?cwHNFASMBw{+6@bF4x{|qB*&FNH^iV04X8JVsJ(r|=a$8v7irY$Un)&*dPY&p1qgdCl#l4L-yJb*cR9_5nT3S&HfnNyT*O`JHe^O{?(V=0#mNK*a5XAWUZ30mS&BLS2hbD5@=^1|gCj>tifaqy3WdlD34O#f1+PXL}*@%wR-thXK)#U8bbuD;JFWf%SzDGcn^0eL$-zC!`FP!cOHd5A($V$*q4*iAF7mkAPBo*h9i=>B61(n6H|>hki0l)@(GJZ={*+Fi>Qf$h}TnXaZ<5wd13PJbYv1cyCqaABbip_T{$D^MN-1$jWT=c9y~vQdvK$VYf_E;y{V1rB)Vmr<PQ%?c)~9OL`)piJSZbOy+kyIXTm9}VI|PcA9r#;9nF;!5Af9X|?W%MUW2ed9d+639ha&(%M7*VUABwl43^uo@xt8{_e2y}lw5UxZXJ|3sw^yrc_(=4QEl-lSn<MjMKvF{o5{ZV*Q34j{efJDZCopc)=2vxTQ**}sOV&N_VMImo<QwFX-S+$+f0r|juzhN7hdvCeRA^6__XX3LIRz(V<fTRIJsO*0TdozH4>Fpc-%mLi5{Kqa@9OB^u?^Dy%wvN>06t&66Nl;O@8zae<@2K|7a>)jB!C4-C|tHsBy92Vu+0V*&i!1#gaU?F>Mz=l%+>-3J7l9*w1=dsmzEMBE4qJZPzLC32qYG#QdjB%1SE-z9$37@VvCzFMy4>S*DfLjEEPg8ojrCCD&9?&j%tfNEN>?iU6w2TJ$k>y$(wNwLW_j^a%IMUdnyC<aNbhGJGF_vRbObN=vM*DtmW*g%$Q{wwcCZ1w@*(rKBh{4sfLTXgX!x0dLzBA88aI`e$Uc&q5=fGR1XC)C76+4Y?xznICqcn%DP>pV2h>BD7sa!|2)9@V27jg@(?5nB{nZZK~z2G(p<alXlItY5OZ=GNGQM5MmFAdN&WDbs8-u)0sxQTDxaFBSDcNDOV444o~nFy6&#*S*tun>g|y{tS6RQN~LukfAhmHu<1X(=$$OP0SQeLb`G@#MdEogE<zzx^3ol<k^bx-8|_B=$?NGdl+47<{B;-k6RWJ80VqLpWHbcF-US;3FEq_-jl^oQ*?$K%{IyV2tMoM=&VxRpC1X!4WRxCQJH&f_V+7sUvuYmJI3`a7dQ%X5UcVhp$Hc6A`2_)FMQTT8h6{Wcc3}_UCJb&p+vJh*I&E*ATmj@2I)8PmMpdgu6;@avNjtG&aGk>_e4M82r2x7VYClWn4aO$n@LLiR)~Nbn-?X;y40^#^VKbhU9zBUi;W37BBc%nO#7Ug&Gf^LHxdDe{8Tri9{zoPv=bYQ#tGh?{QRyL&Xo3WFiwELiaQAv8qI|MWhflN5R-moMFJWv=Y7?(7enx$ffR@wUL4FCa+v^w=GK#r;i?-z7}9K-B{Ew?C)YvUt37lZD4?hW(X6si?w;fsMq(Nf{i^DbB9Jea|Jo-8acN#&I>yRr+k(U`J5-INaa%#S7R>Lx2N3-{t{v>qCb5f%Ehi+H_lm1&DJr1ePwLbVvcD4dvQi0YKJk<Q;#w1;+H|6X?ALd)WY=C^Po6@w4@Bo)hib?GwuNbhDk@ZV*MAwf^#`ZR0@~S3{hWVP=$TIBxvSZzi<M12qD_IMdiWoYSb#`)+;dPgJfe=cW_jPJ*Ns6PEE)a!gY)kZ=u`x2MtVov$}V|BzE)heJJ%X6Tq&XjIhO#l?ZQMo-N&X*FXmXjMz&H7!}f8O2^<s5!|B1caw;0&s3mZfH``g8k5rM6A&1%4fjF%p`6=t>Q@s*qUpb_t9sc>+(-XzTM$2J4+ixu9Tz~uu|oe=?vl1-F)+yBpxhp(bXOvC4I?dW#;xF0Ke_bdT>T$RZn4#$hY<F7g)xn-m;rWe2&YGt;xP4)3y@O;h92G_GI>~8bl}vXCeU&sm40ole9-B9Y|jwCCbu2Z{f-Su8I6VtE0hEW+VxJdEd?#q4Ki#}a|k7%AcplXDMu~g^^BLD8YBQb7efpoN2xAT2qzXUW$V;oO5Qa6%^0zsT$LG>N>gk|!_;#tu&;y2F-HI<V~i=|=V<v9gQa-$S9E5R{ikL3w$tHMTo01$yCEq*n_CXu;Ety^tE<y@Nr!W-#O>rXW{8DJw~#5!I{97e=h}X5ijn9Rs=m+aw2rj3RXINkdy2K7V#FGfL{P`<Hb)LcUiRwn%$wG~3^6l;ls()xZDrWw=Mi;u4(8#r7V)jh0~U76_uOF5kClR=u)>~9f0TN_3QcMh!~T{rMz|c6r=J&0eZa|{D`OT=$#5n7pqT*Klnhed{aF;JGoHaWkV<GNoIwze$nGMW(p#QNWC|*U6B%i0{d1;CA}a<QRPMprlY?E%7AyCNtkg0A{qiIQ(P1EyaFRqy@BqweqWAl#*a5@p?A69jaSk?cvl}F!mc~&ZOicg+=?`J2K;6#9gq-PYUE*7e?XV<~j2Wd){lf^&+AO3tEs8AU(^<&I)97Po9z-wR08*X}n^Xkw&ehRs1pIgCjkjP1y4j>t{ie;TZ`6Cm<ALX-iZ3z>CGeI(UCu8e#FT<8L+<|&CJ{s<6;V?nYCsdPzK_N8R_gMC)Y0-pw9&q?Ai0c7pEApK-@wKgo7)KP3yjogO`H?|0(k|V%-U|9crZ1p2Vmrrgume^4;@oKjEfai#n-lviWRyvBD)M_1Hij*ykR_s0Z1Mep+-j&n?lhA2TYlmoATS5gc+(F{7L3f_;^#aboIYuPzpT*OKw;zNKylEdhcM6Z!)o~*~ArI6P!a+Moc+j#zjTk8&E*O&1q!9Ijvt_rJ#i31|T8BfOM-hc4vVOHyEHtTORuR3Iv&#klFH(^Wsy4<j7>!G3p2kuYva!A;q0%OoLB3Loi+Esqf(NV`8sIX%;pFqbUylooNS{z?x@L{#phUNRj6a5cUdpE|0kE73?KWdybn?_)j+F65)*`2Cfm&6|e|e@;BV&s<jYu^%@e#bYw2mpirg5hd4({S=crfxYPZy>I(LmGbaH-IHTGj?2tBrk3(slj8S8&Iq&3%4e~gLg7Q<XZ)6*x0xu7Wr+)x@884UeN7=u!Ufl*IU=9{ubE&zitAd(<hJCKMP)GyYMMuW2TyTdt4CXr%r)du8(1ZN>XSg<C6@(1N_=}g7&kx&Sw`gBvD`9k6aBLGgj<{dUNLclLoRtBuQV)Drr$qz8j|sQRJQ^a9*6m`!2J-v`Q;ZGb2sW})#t)EmIZ#ZTSPNSs8zV3x+>9dBgI7RDeX5))GC3;t(S}o!hGy~nZHh+|>m>@|2|hae6jn{LmB(&&U(~P(tVo7-WXh>1G%7x8&K0w@PIcCc9=pMHVj)^d!*(29S&!)lDZm&tURP?Xu|LjhzWua}8eqMe;7jrAaPes}-%j(IC8op@ghcCy+mXhCpz_X<bT6hYEe0Hgc7zVzhCb>MEI5Q>TV?X*(>%G5-qn|+26=*BSVw<+46FObP%5wYd=ug;Bzp_uhyeH&>b)k5Nx{RY4?Cthng+z!Ig?qKkSbu{|97PQzb0L&`_u62(-5czNYTMg)>GV+^s6WVo6_e>7>ar0nu&|f9@lE<C+<^!6hI89Lz4y@lqNT(JZyb@uEXS@HbTCbQRp>?nR&=y+OETRS0m#Txeqwonwvy+H>#1hZ3i|%*FY`|{2^MwC>PKGYkCO_3kVAX04!&x!Kxy!!2!B^Nf?@#nnc}%cF5OV;V;!?FI;)Jc6kiyLZ0Yysz_NB&UyG|U?s*g^f_(LCnGj2eGGKzcP|R)@eO>ZhlGTDBmvKx+Zh@Y^rWii$lhj2&@Zod+MLoEF6q)G84sT`mwZE>BWcVO1h3gRrt*qG=Tl7qZqvVsVT&_pa5m-#N>#_bko1XkGB}j;ht1iY$|8{Ri?ftHN1gzj>P)TXb)Dp|ye>Pj%(fV=(wTPU36vIUQSF{5h_0|9lF&?0X2XYF;{l~Nf|+q`a|uY14yZtH0E$1+*C3^$R2SE=Ys^!=*3GF{bbY+xS+M>T;IRoq*Er+t#RFHr=v*w=POzG-q_+gzREV>>PhB|mh<HrKQ%i&Q5rg;}g}R%(CU5-i={FfZ4U`JXg@%_l;Lpt-OBa8mv_xJXVPY1o|E3ig3UdUh7tHbJ`l@0<2Sa#{sQ60u%|%If{2S6^@DHfHs#nLz;=}mcp2hZLwfU3OvNgGoWRVN!R!>N;-h}y``(B#kJo&3x%Yv{yFdE(}NEPr7lfB&so0e-8Y}#x?3V#EqY!>Fs&alOB-7-mRIsi>iTarYKge>oX0*HqUwh>i|Jj#0-$#%{w&}^ZAtD8W_A8i?HIxRi{e!1&JX}^qC^5_MwN^=DbGen(L`a4QMGu9yH5oUQb0zW9!@I)(Vsp5CTkBpQj#aYA_3J;bZ-c>jU3`yXK9N@LGsPb>p8?w<_nM1Ke7<tD)Ks&bN{^q$zQpmGK>#NOF7&sEz2J`(k>1fiE9!dkqt`%)bV5dd%5@jk@aF~~BgWPqS)TTLxnd)lVbEAhCN{M{}9~j<CZ2V!`G7z(B2-W6V5GYf{7E6<sfEKYQJ*vBnXr0z9HtB6rnLJ0RZJ35UNKY^TKJRhhJSs7;hu#6ROhv=Ms3sU1zkLT0!@;5%de%2w*2cCg&6Wb7G(mQ*-5yDzDON48MSrv;HpG7R^;~mHObSAYCQgURGG>r*N>HS#NNdaqm>fs5HV&(4cnf|e-D5RN!cjo7rTr9_VeYaSCTkdoO55fNk!V%Xod6`NzHCBC@&+RNn)tFL2h|_U97pf!aZDIkC*bvSW1phkKU#e@Bor5?-l+udx?GLP17MP(reT|t=gXuUbys_}Uo6Lt<L(-%a31s;jX)7*l7{}QkCc3g`x*=hWd_c{xzbahaH=6y(0xcdx(5;G6}3lQXvCrgyq;s7R|)LLX<(f+*1}&mS-yayOvqLbBYNqYjmSjYWg<d6rrK#!ZM&KrbRb}j?1w21C*a)NIN>-Md}T>PdSaxdLQ@(%+tQhEVM8=n@Q*oy#~t6r?YX)u2BkBI$3pR}a4tnSZ|{K6-D2eKotJZw;23Ivxka_`!Ti0bsV7uvtG_A8MwftLGwhtC_3Xp|wl9(l-5B5NM3_<P07VfzHLResmOCk46Yfu=Ka&(nbxG5Rp*X?!fOfvDfSE8h3t_SQg7(r02CkRUc7-?yVQ8!iJ$NfZSjQK}s2`G&+*nBhji%t($#RMCe079Y2p%^!=>c7t_)lB&?E@P~rk@w1**Nqt%_7IV8)n3o+N2S24RRc=viY%woT+qU$}6JzqXdQoBt-D2thy&)*xJ;fKwDCVn4kOb|GQS?ybG8LWE!4sSwxYJ)n~<)mAux*>g0_9#kl@SC#_smpcC?DkLo?U3jh9&a>7Y0RkYcY2<gaiHISy)g1Kv(u7$m{N)qwNjP~O2%vtDSA|+e>0EibAJ=hSm{fjkWjI$E<53Jt{g>5a2)+o<nf-n+5`LSn>LpNeFQ@3dUPBN^DNiLdBeG<1axK3c6ZcFYNQ_W6W6FKn-y#1L{b>7DYBGXk_Q;!&Z_((*0Z!E%$AZ>_;#TC%}<6;h<j*~_kIWd()Z5j^h9Bvq)Sfu!F%e8DszHD`9Z;@FN#)QE&BcIlg{|R0?EQB(V1cPvlFIJ$WQB1Z6j2#|4^-V01^gNVT<yJzUVz0!9W-X)h=+U2xn#~<64sDNk<RH&%lmF1{YR3#XCjL~n0a1MH(TE?f>#u{?-zgeGsY9HS$Yxgv<#+qII{=N|N;}E2n(-g9=(p^0a=`EC-TH-`SOzM42dRMODnPZ0m&uoZzb`AU#4G^Ax2%vX51h@JtL((~W3NEWEu!<@;JSMAYS=JovDvgBOkG9PPv|3HP|2Uk+u6)_KT5HdFN0uRJlrw^gaIzY2p5%YIg+nOapz7sX6I6=4Wd%aOiZ`qUkNUWxmllrtT52}D1S&9DK5-m(~7}C%17y+X_aT40UEw{QAkLVa|6|(y55+O-fkY33<!z#WW<PE5Izzmf^Ud~lugmi!A9sIx@Md;fHSd&dHsVoLdn+{ndk`YscJolN}Fn0dh=pyS{%STGKjXXD^}G9;613qdBzBj&iWqmr%|E7QL`O%m_GR7tpFy9;zNp=)Wvux98q1fTRSXTp|=%<VBjj8{*hVbIYkU$1~IlyL7rXvi%7VRqT#Klga<ITdQPF`0oz%G3@hgQ!ywgsd6s}z2dGEw1OmOQjyAJUVI|lIDk5G=EdB8<__lfr;`7N<ikf$j%djQjjoyruvIbu^wP;m0TAXN`DyBfa9?At1#{E#Wb*}&X>kpd2L)9D(b*H>j(z}HOu2%9P{?vKD+{?%doQ{O|R3O6|A@KoHIZ3^z-?l_aFlXf}&u|;NPV$cjM!rBkSPs{(!{OlJ<?Apmw_awxD5e<!5Wc4;M?b*pjYo>9kVDS7YcZ(#u<nj11LD(Q5BoGl+~oS!?9PO5DxT1tMwIx8l9a_9p+<o*2o=*8#;U7wFwx#rHi=B;j<D&D+}2Sh^3Nri&Mx!;tS8TJ;k|u^U%dmZ+RRkXp<Lg=@|}Y8Ad#K^%ncoy$@jCG5^q@6w-8yI03|9WcUT;aXelpF)k*BBKg*bWu!P1hV!KD5wPSU=ye9>TxoYT<Ic02B&avPFde9_d9m6g;>y8B5o||GcM+ngUjeoOxfg$0rp)W|{GG+ReRd`5*q1DrVZWb~ysb=Vt$UT#7n{RT+!c><=WuMwHWFklhzPgmE2!ETZTz;Ir)i!CDuf<t{?6PdeJ_%CY$kUKO4iqI9Izgw6^55Anc&E~)L;#nzT}VevH#k~Zv;6tHX=bUrwG3}#*;?~O6b;pF3f7E={gTn-`xPgq((1^!PY+!11Co{KSl6v#aI~>>EBE7H68O(1ej(!Yfd3xt`a*q)4gcxO+_4Pk$F*`*vhih1lEMKGh!_oc_}6q3CrG(TtaT6kVz^oFT=9(Kvkg7sA1@ry>fsL6_(@}cEHopSe%b$jQZ+Bg7>|*aw8A>hJTvdmPwN92W=T0zlbRZ~vxMOhP^YCLz`=5UU#GanTq}60(%sJ0jmGg8$`4z2>u<<JJE#U8D^?xQiNHj3p#_1@g1V~b7@anA7-nHNgGR-ymJH=)iKYpU1y}E)&GoT*S$86%;ark(Ilb5Kb$)wPh&;9>SZV3NixNRJ!`sY+o;e45YhWE(a1fJ&1wVRf{{k_L7(cipeXNDqOT1BqhG|BX@iYhd8yM$AbL|-5y=d|&S>hI|et!ID?!&o7$_yzIXla}9VPflB2obby(eIM?9FyWwj;IfS40M1y#sDzIg07Rpj}oy8i$1kxDt$c;F2AQbP1irMB0}fQ%zur7Cm{C35;5m+S6tsbb4u2v4v<2O5`fpVt0~|>)Jnc`ZVA|A-W`A6KWxwy(VQ+wqq`}$vf2kfT^ZIrk^4H)VD!t7I8exbf-$I*e1?K-V=%h^@8o;3N;_J<yV2%EnA1sEw|7CgMk@Qd!g<1o{5UAq#dvEGO-cS*UFv#5KC{7vGIO6Hf(;m9R>grK#pjS*&UXB`MJXwRc~kaHu3L@tqf_GT&HKue2q}nkgR&tKVjiZqD^jyfr$W1aK~R8mxWAS4aat7QBJ-Fo#=8j<0;K-{TUFo>3IPHE?*LS#abD_lM)&F<KXzDtg6s4r1r<BKTp6#NcuLrb9T=u{o2k;l;is+i-75qosdW1;Con{6Ci9qnq*J;CbWY2x)TslO?%+T_c2w{egME6NnNvQEcuoh0Ix+O|v{S-<g<y!_Mh6Fnj$EikzWbH&$_W!DKumy$al%Up3J8^Q-YHHPTx0z>!IkzI7@~=Z2?-`DCXcgTZpKP`oqBca?iU$9daS^K1QHPvAXQGFfViZ9PW%LpqXZO?8Y7^9ObQVlC?t@e;-SIB1QSR|;4py%5jadxFo6UP5)dFUf{F+MU~pjq*|9)^2x@%lqp_YN^_i%U(lH8ysWFiQ2PqQC4-t3*FNylSu@1Qmx)AT17K<el=?l?D1QCUvJ&i>g8nHDr@@wkvRh7%2&86d#FNmfu1{M!$bOeD_v#uo1hk{*DC|N`}K#c}9stG<ONV-+x;X{IohXxmNL<2*NG7%5m0tk@=WTWFyA(|*Q5<osiz*t9OjHblUGd>e!fE*q0N(LMi5>&(rn+XS0Vl)mG3wsLXG93NRm;kfIArX@tcp%(K0i6s!!JRO{MogsCoz}}GRt&{ZDXaW>?|YOJ;D4txT05Ucmtamh>$`n-u(nF-GGV8Vxirc<CADBnrBl9@5DxO)ebT266DHI-r$m&%<9$gP7%mnIw)o7r#RJua4;^DFke1B|C9}4$j=*z>;o<j$snhBEH1W&o*!sVmSYGUxgK>NsHhQBy|A|I+9Fk?{;b>1Yzla)112u9EX;d&W5T1(ajnVf<`-Qf2a;F2io{4@VJ+X*Ms5TaZN6X4&dAf8(y*>S*OP{d4<AvH%c8zF6Z^sx#k*Gt~X6(8@caC*+9n-^)?)yi}Xun5?o6Mx6Jd4THoYGCdxhZ*QDn_TpVu|l1?>kO*fh`fFMd@uMi^T$AOt#8*Ge%u%lAe(XEEZXjIeuJ-oPu?PMJgZ~2UbNN?a@mzBuABgHesj^j*ZVp2bS0AU=fv&!WT1r;XjmZUeK;BVOuPYeT-~hj}awiP6gvaw^%He3VT|pl_(Vq`4&l1o&{=X%qc>4q1waeco!BN5rPL1c(dz1_EB|DKup6-u+dPSJVhE*A1Og_!y+6=^-%$Hp#p}293dTg?xyku%HQQ-T|Pb#fa~hZ!=pVcXi=F$gU+~d6K0MWXM}FX87JC_QWXC(_8o6`#MLcG?Y)GQ43j`DL8gS!2lY_8C;}0AObyu*r<h}RW0;4c;nL}-5NYr4*-<+Z1J2Ep{Gcb#$3_Hg-{UFyB+?JtV^zu?O{N&$?EgxcLNUw~DatShi@T^aH~ZOb&;V0n7$6uAM`SXQI1RHb41QE%N)Ja;BP4-JC?rNj8IZvlW+Wj*0WvTnQ<EkLlamQSY<>#Y!$#tNi4%UL@gegW14OFJF;pkZI!vvY_q9NM6{;zu&Fig#OrW$`C_RyFYg5_;#I$>>Z#(+I+X9|Q!E<veKYi0pn{@!mmpoVimT-Mk`Zc1X22C~rog%_+z=-0|wp}Jl3$39fUWiSYjg1ljF3rgFoY&2kf~wZ`tugS}XM4jwGjZ@e;fkq79@#;gMra>LNPq6;Z$bFyF>p>=4zWgBe<DjFL@x)NebI;^D=+P_R{qi4*pCS$baWbp)Coq!a~jK<V;KFTjZK<4q5D-2>jF!0A_xZFs5re_K1HHyeVNf50m*8q!CJLT#yp~u^tnPTU!E&lp^50nK9<B=+J5@cU_It8fmNd6gIxxK#7LYuaR1DvMXV)ekU3%wP>zwuLF4VnvxJXVS5OH<C_Y|RcoiwT^k56vJzJMDwZywse##>#O^`(7k>4(=kg+@4u+IlTTuCB{WErHgSEog@r5Rr)@<#*{90Np^^!Aa%ibkS63nBJ2bM*_K=sKaIuk~Aby=zyZ#K{+BFg~Z6#>QEa_ey1r`>7+`%f0&wSbhq8yRljBg0l3eh{t088#lxHeojRaRKChr`H6@dh*71OJDj2*sz-KfRi%c5q1;iIygi>*Adl@I)-*dXNP-icwLZ9Bc*G*eDVsT0!$MuIWidjRuo^B6*^F2r52KKz?|^7rQKj|e4$3AS5plUl3d|-RHS)px8V#ay+B^3@`3tPEt$F+gPtV`X&Ep>_sh+E_#ZQ7l(jke{p^^8rQK)Lzl+p-|NNNCB@R6sq0Z!Tf7o@MYM;ffce2cg)oa|HdKo|ppk1bl%-5z||-yL@Pvt7{0sRRw=E$Zq9YW*8=z5yS%U0g6Hm^)l$N)VB>z9^}wZVyyKcfeZ$00xIN#=k%d>6aLLto7PbF-hIYsC$)r79`o?TC*w!$QyN%q><h_JgKK3E~dGV(@SWiq44#{AVrxM4Qv5L1^`zELos-S!>j;e;JP*8LKKjm{sDI52&g#^>cxahyn~WmLU)BlAMKDv3BwSLV9G4ADOgz5&YacCo{*s2u5&<CjRp9Fp2$LRlh6{Sy5)X+ZdlrZhujiu!kD08tswsmZ>~6jQHFK`fd8Mm(XVa^ynzy>d!s8jU|lvm6X^Xv>IiVOo(qG?E?aRmIXmp7O2pZ<SdCdnVM@%Iqr&PNrVW~?62s{7fH<HpYvAQ0u)*s?qB9)D3fci}uA2R!bjtxTHBg;xOo0RfH2!WDsl6k8h~*1v{+4>>EtWL=E(nEVANjNxW~*cU8KMyDzfHIv2#AOvmlJ?FEdu06m<DwYsIBoK(9J|CK0>EVG?>W10L9oMpraUv^?`v+Ob=Ehc9TwN5O9Z|!SS{4DhCRVkn*F8ZtMo6Dsgx<Zs6{3(MJj0v%*?5Y6I`fVj&kw>7xyN-Z2131&a0^ZYxArs|>W~<g%@H`hGyW%H+;c;W%S%cQe-m@%iSdARQNaM_dEP|0zNfxWvC+b%Y<wCJbx36mbZVCk}eqo?83MbHv8UwE9GqwW$4GE0pIft}u;RnJ~RaOrw`IPiSvrc=3x7qTY^WiW3ny-FBWS61&v;bEe^$ps?%atw=-?UHPT78zhurizC7}-{X$z($N91YUkU5sn5@Ro@OsFwS3JLEsjaOA}7oz`Kep!>3Fs3R^&!B>&x0wTpq`r^HOmJ{YxX-w5#|<1C#7(bBZUq+*~wrraK&PV>XWk#&1A+Al!epBVGeH&@~dv8%K|WREM&mN$SU<{;I|&V&^c%2Muk{$(N$V!BZjj-1RZKBz$ZZN5ajkEUEMP=|TtSarCV4j5Y8LsG&U`t*i}f)zB|4Mxa_-_<%*-A;XH<PnEO+W4*@fpR^Vl{rPrf8!@??ei8!5F3?YMA=ji4mS>M6+?aTtKFnY!_kHj&7AE`6rv|c>dxAbnxW<Nz7t}|KC{UAhM#XOgX%x!PkHLv^C)R7TB=j*dVX1F%lzp8{wzdtwW;8^mLFw_Rno23O7HryPN_tshWdVHzV1LCw7uw@H7yyMn!<2{Yh1#s02PmiuTbT6<!&p}S>}Kp`o5Uk`DomQl2~Sq#NA`@0tk#}fmGZ)=dY&>c6j>>);VDf^s4f9=f}f@;j^bD9N{H#KA?#gn0&ZHEPNc`8=~1+yXlPfJja}wRidxYP<)vHGc)nXyi1JCK5iH$YnrN3uAq^GH38c6cQcBnUM-*e=yzVb%=$J8ee1yt=N4x$BBQ+3jpaLk38Fm)1sm05tgu|_!*s@;r8-`HArtFT2&!zyS!=KVN|9I?OuP*fJ>{X$z06hf9fTQ#x$m)uS4iWyRYXNsT3rO@tbogZnGkwmFMM?_@YAp>h0s!0Axis6Q@nzxPLR&NW-!E~5vZMw660jQtD=O)9omCwxzYRLX@uAmSBnML6_VCk4e*!kO8a~a>{hOwiZG|IWHzf;RyT^nx$sv5=5lV0!n@%AP0oGnP^zvIPVwFYIm;s*$Cv*cT0CX>mc|>fZP=h`$Lmuo6^}+DxgCej6d@T^3G<6wJB6*fd8R2fa{;qhr*-{lyMeI*xyWkBaY>extyvP_S`vK@OAG@bGp(6xQH^?VZh`?7{8H^F^=2`c{<Wxh?6@@mhr|M$t4rqG7)<BQ_(I6y#oF2h3!fTnFm6bEF+s{=y#m>=+#T6GJav8bj7j&uFQ48u>fz+VhHRqL(HBsUB;|x?$F$~<G3138>@qi;f!_4r&H37=ehwX?u9+SAp#!XD!TI*Gk`_pzay4Cf1DKP8rVlP7&pJq~jnzb^NuNije$c>w5F10eoH~XevC?Eu^;YnDK7e*uoe)y^-R`CjfBLg4JuymTM_R?hre-TKrD_^g3#gdea#u9b8=KLDqGZFfM^sRG-lg7vSW6KxF>f#@YzS(f03Ug`8Xa#Dt*D;beKv@ocqKFTiJXI*Ep9{(lxNeoj3L^8KaTk;sZW`*heSbw&0~9zx`j?_-ESY1HD{v-~5YACcXK=T!)M<EcM$Z=&35|rggg4+wHQ5eYquap|frNH*W!F0dYshtCBazqhy@)#Hr1jxR`Mccq>mV!5m`)bzZObi{s(DO4WJYe{GFYL8{0M18=o3m>rJyRMPZkcGtjiIbF{Nq!snse`U@}7V#(vx4;kY?<Ez}@LuMY?7%^qkD3a^;|>v>x8M{(#W8;2_{U+Cuj<vEP8nbHKttSd%S6zd12euxHhF+SL0$Q1Qvi$LN9=;a}n9ZjHe2phfPiGppoj?AtoeOX7l)JWtxlz(gE)xD_-q(!QI#`Hg3@|}Ao-cM0FCbeD}6uLXygy6PrE-A1PNj+whDD9HUXr=bG;KqroA^mo_{_!9vgvT=0L#s-awziZxjM4L2M(I*iWeErX4AxfnduX(?R%4sQko`YBxV7;F@G6E%S-0UdDgF`>k?!)Afhiq6m68`BHVdR8m<9s`Ui%fBL6JL-R*M-6j%_cokoG`0Qnk|qLQ$F(S(XlqB(+z)cuwx}Sq^sm6||90qJ%bu-4ZzT99aQ20R3$qc_$t`hhRZpGSYOCkX-iEKlX|N=yimbDUyDPYOYm$$JxhgducSdP5p1zV+(!{h@0r(phPeLheL-m?kne`QR2O^|6U#<RTH=E8;D{IIN?$DrS@{Z149Wfms1_XQ&jFq!zzc2nOxownn*Nb1R#zJz*9oKze<3PI4Y5!Q0$th!9S(}DI|(F`*dX0cGmZx>6|t}SeLmY#yOt^F+HM?9At=|FguxE7T~xK<STIuG3v;HQgzClv8njizn;J#C+pv`e&TMXd9_L$uRD~gtH;oPny5w{G%Wxn#rrk0H{f#=PiNbG9puM_<|DLb1!6|zt*d$&5w3nlqMLqiZ?!Ru23t|@&?<r*xWYbnZuJiFhT9CZ;@)oo5U41tZ+JlRvDEkin@<!Mf8PoU=vDf86KS$2O5Qi)`-@9E(dxiK<~X8>aBtD>Ji=IMn(+*oOAi5B?ed(g8c9`dpLlj1dqwdPx6R@R1XcLnZI!c+jYSNw2nd114}kP_6oZDjeu}nPb~oVRXra7i0LeVpiV2(yno_7y{Sv@CUcTw;$2v8;F}x9w+?Wz*dl@EPtE2xo-H=8f)t^R8>@9eYolB1_mhQ&oWtf;QN9I(ZMi^<_?|>6({n@G9T^YmD<Qe^S?7M=RS2V++Kn2uUxND$PirPS#=r~Y>n+C0Kph#;BKtB;53@>Z*?~M{}`%!8kvud}h_Y)(Qc0Vb~<1!f;g^FdD*tR52940U8m5a6ZicHF-xwDx*kr<}aVkHD>b5?~OnHlRqcr&!|f)zZ`rHZP2QjpVfv4}70_K;O_INFi)xJphkGWUM~0hq7C%m^6|hk0m&{84o3jB_q)<4CG@pgr;k4r_CM*7CS3fM+L11!MA`^S=MfuVMUj4$i1Zd$6Je)dp`{#gLJ879$LR__;RjBLjE-A1I2w&H&k68R6SICp{<18m|Zez)1&Q#c9#xSp_>9jRHATTt}?%8`oGueZG0tT!;5BUgW(tj7ikZ%ZGyf7P_0sr<je%(AuN<hkguWBfBuwh=K1FWi(kCRf|1OGQHA*1ER~Tn=wlFDeiVn>e7!5FKMMGcdt<jQlMC<0B)$Wghtoq7dwQ-X4URen=k9yE$CD<%(@5J!p40$u&h9@B$c19VS=OHRdE{3$*BC?ew4`T8zohE{%Oq0ra@-qf|{a94A6=zT}yr>zltxa(35++ZTK^yl7Hk*_s>X{`oEy(zQhEI<3csk&J~roeFWg$3%b(rws@ozvX-Q7A@K=GUMw>PXQamG=XE=*)UP8&{o?3V!ezj$q>%H<qE%Z}&qQV~*@G4pqSIiVQGD0H4s?$Frj7%3Hu_l9h6ZFyM|GfLWv;w$y{9dxRpdch1}AdA5&g9~hcNcQ$3f@H(&%68n2P$OLvS5FsfT%`2e$Q;|EN_z?qPqNm>SyZSoslQD!v(#Ad*6xm-B5TLHh`(B00eGEZdD+9RYLBF37$&*Ki*F!b2HMiyU|)r8^|ID~8@37Rg6_!X5f5SVjx4EdG0qUUC#|#+*x~f$X#*uL9-v2!Vj_xrt<#m&ul?m+Lx1v!U*H5@AEaCxr9e3R0Ju-%O$QQ+T0SQqW|G0i!HQwDnMtnM#x~H8Mx*<|s%HWWV8%MK1Se+@&M>KJ1nPPiLUSr%miNsi0!JB8RnCqDmHqG`Ou`@r#ii7bzM@xA*EY1%iS#^t$Ucfec2hGRS)1r$+qb3o~bKb0-wlTPU!_|C^pdNap<rp@#^E2=AMcFnvh-!;gKxJ5zUzr0@kdL0^_1NhiJ~{4d-k$nfv!h3F>O;YW*ItQ=lSIYuMU($zK$)-k)Xpoz!}{Mkz_&~4}Ry5rexVZT?cDQ3JqI23Jpz#$u8O};7SX<hF?^{aul{=RNcjup2a2|k6PqWtU%k}rUqq&7t-x_8}#*ivi2WXb57hgiZ~tyXxTEpr@AV(KCk#n%L>l^ARqAC@O~qSb{fAEUw;*4ixdE&byUj<@jCW=!Ggjj@1=y}XOmROl7vc@H#dp5=r+9@Aa<l8diP|4A|5rs&>y0KKv~tNhDf<8I}UjVxBc2A{lco}D4jDf?gnMWWFc!X$YQP*Xp6NbP5*iZ+<Jj1yR?*byYBo;DlXqAuTUQpKKa6_-&O*got<wH%r&m5l=9^kheQnLD|4SixCv|Fqp<;X;mSH->fS(v1ch4jVU|2BM`iDg7rk76uNG8LBY20A1x?-LS$e{KN_~#t8vnxkijf6cT@BP*BF@VI9QCou$Bi%1T_^_b!x^Xem4KA+XJ?DORvG4=k{Q;_}x730wf%YL4`o)H_dWG6DFDZWNSjR0gTmvboYub~`bIkMc(!vACqLVu}#z`>|_T3LoWDUs4r*o$w%jYZ8leIi`p4)(+nRkdinn%9QCz!VH~#V%>}N+5)}40Z>7yustGWEn~^W<H!#58^?>DCv(%Rm%ysvi}jKmMA%Vzu<O{FI;dW6Hs3d#|G^U^9cARk8gRWijMm8(DKh69#gy#2irL-FO)>|Ndp$@OT*n5Cu32$X+k~0mc|TC7*sD$RR^T0^dfkp_F#G7IN$-~QJ!K`1u%SDOPWAHMK@8vawpe@(1ecj6M?+ZDbtWgDaKOi1J-7s+ee~Y$?${fg(x0!<HEi@ae>Dk_I^q=N+uHp*j4cAq(uMSNmT&)T^HW^tf~nZ*y}f!v6FcCx+cT}D$PwLF%Emj72q$Yk=v{1vDL^H|wlTWYB-Lq}D?>QK;8-M5Bq5iHjjXaXtI*t2mtz02L+lsis1`Ue&;7~E4|x6UeBOl}PQ=S&6KYuL7ucoS5Zox3h^Jb6swBT3bM{~`C>U>3dTyG2q!&<h<sKXrjs=}eREl_@LedZw&T_S4aS4-g1_LVYa$Xd)Yb6hp9+;i=h5|);Cm_ZUHE|7FXQVTuV_hZf5bF>_7)}+gzJ_V9`bi^Il7oJZu>evFd}|Os)|#CyWj^xn>>CjhGA3vu3B0l0F#7FyTDvo)7x3hDKqX)q48LtmYOv=oHq8;G9+T&2x?`k@eG;66&9l0WlT`3D;Ii{82~_dxiCoCMA)5QB0M-S4glk7a>3njwCQ}`5h`UvRm70qQKH$Jmp+)1GOVkwkHZjXV*BuwU_2W?O`Dy_|4#t1EiZt1i3f-zRykZYqfvjS82zh~EG#aA8%_A3Xr}k+q^{E1_i<&pA#O|s53;ZcX-KKbsNUj7lL6Gftr%VwUoU<lu2Jt1{@En^8{Cn}bpmh;$ldN&co9CY+={_iVG`)sI3UV?F0RPOnLwhbB%nHeE<Ph)1JP`{HcN-cPj<vIIzA4Qeh*K)_3*p^=<Ma)7{upT7@Z^6)l+R@cg8_WqsLd1fWa0ZXS?o{}y}qI(^jdyn(0^-h41^+eZI;EjCkO=IjlP-HU@;OTW@0h~949Gd6LDsvq{%c_KTg`F_C4=2)5%0o66o$?UezQ5IS)r8i1iV@8l!yU<e*2I-2s0{fBValmrlj|ov}d~U-QjDOBokurHl$$&i2&KAby7-P#3+ojRQz~ArGpmqxZ>=%aMdRGZhji80P{=ruFVrnpYl+wlPQ?w_O8quWSvNIPguXuT$a&FaBOW7L^!HT`hq`lPsz!DHfU#ET+f-g#-cK)(6caaTBI2I7z`&an$*|z2WUU>Ow3_4d*a(A5%w#2BWKEPa#!RzaY{0AgY~^xkqh!%$+g(-s~Mx1-n!nBVZL~wey2GdZ4&tgA4RPX|XCtD9Q$<1Gagyw{FlZ*(yYVcU9~;V!F<O`Chq3G@PFH!3t2a5y>6tBC!*)rOq`6JC;irl5-x$4jL09pM#1EQrrtaHeplJEL_7}&QP$)cWP(}DY1+4&|rhh!bvpEVb+Id%t6jPH|Ztd%}20SOUw@hD3*ZHX#NY3!K^%<D;(G(DBiSzbZ%RHpZ9TobI_iJVv`?YzGnn{>6Ue8>&=T^`P^2{Y%w`!?Na+kMj5pO#V9-X=<EvgO5>-L`ipUdfy8A`Hu_~~p$fqz<@BMT0-&Aj0jC(AY~9(|;5t0;P$s?NpHR_w#}u%ovkm%<nM5w#$=#Qesv!*|uCVGHHNeg~m<t}cTq2rXvt`Z!J|T;UYDxu~$&G{vpNcZ+i20Jtpf6*RWR@b!_E6LQCvD&5wGA(1i)ZIT&WIr?N4-s_RhzgvPQky&2x6uIMz`B~X=o~z(wJvDbm-WXo_mqJ9(*FF@UI56vwn8p+)WyyteGgMD#Oq#Z@@ukPFbLI38{pD@l5*MNg7peagx-A+#J+RUU4t{y$StR88j3|4moZssMA{&7+ENj^+1`RKfXAT!$^%jU2-(xh`>7{+!j3d@8>40SJ<Tu#51ULc1?h=xRZxb9QxhuaI9RDq5irM&$15?p@t$yQC5!JT7p*G-`p3YZ)q9jjN)rU-SY!ko~(ehZSkZ*svK(Wo&(W__W+rGOH<!=Jia(uea|*}yJL^w>)4*=PR6oI@|Ik);z|-sL8DWRVbb}JXiLH#b!)Aj;+Y+|kSrE^Myo+P{lYS2(2jK#E4+kUaPPI;-hl*8p03bW3z!UIq(OjSR?9|Iw?qDo_ZFlxuN43jt~a^jYkr2o(WTb<8Xpd&ry`7~rVXvIY|7;y8p1gN4QCF9)CP;{-x}&cY8BRD$a7*b%#~j>^Uz6fQ=7<=J5Vz_(zKN{2*aM5W}}H27<xB}r4=OTPzrRq9qW(%)M%VWwEAEmpz7?osA(>6g8WH7LP%KLJF_2=DUxL}C+6zwx#?OEH1#|bJY$S`<~-EB`--Bv89y^W)s}Yx*<SHo<<W8!QBp<&Z&FGYLk|nTlBh}T-a3NF1aiX!RyjRGBQroOJ6j?cdi(?Tm}O<=g`%3wxzf`Or+^yhEK7?3{Dp91jhAl;w8nt_q&;yC4&>lmBVwp{Z8wf@k(ODN#IOLKZUQ^725=0|hri(w1BRplhCM(V0h|oEjSC%d2n&(qGZ9J!ivQCJ8eBPvl_?t)Z9eQpmuJVb$;~-A?1p~8GhlO8RX9Yve%+skx@jC9pGkhHtiI1<1bPgF_JL><NGNPa@;JtULsaoN&Fj;gf>+6VPQ}Yenb=C0(ROdOwA9L6$Y15v@d@Qv*>1&#ce1596q?r|)39XeO^bub767aKVLe3BjLSgs22>J7JUF$J<*EmPqN-2c*T>lz&?mjR-ohJi@BdTp(*Sj~({4RloJ7<6Q=Hp0MxNM<-OyD*__~2N;=9TqTNbfLb<<cGo!o}XWVj?_%1F&P6I#H2ZZk5pY~C7bE?L%sAK?KbP%Qu*@elNzM2HJEMN~v=-i;uGsurV*hl`3hN=FwYj%?jf{BPN6M#bm}jD4L28Z)kmy5xsiB!pvMuRiHJE@!2fxs2&P{Tn($#lYxrKd=Bt9mco15q?A_-p#z49&i#dd@8vaL&u6G$nqdnfJX*FqqpBL|1%&Rqw<sL9V#X#BDp9m67f7iq{S7S@NwZKa71u*Cr&J0DR-cBN#Ot{Qu+$*_WlEPZ~Yg5RpWnPX?BZLZwOWhh<t1aP~LHfM4=`OD@Gs72<SA@{vD8aoG5LHqf$)bJU4~bcXQpf+3>*<f2iRBBO$U~xlhj?SWlDjM^*VZf-tZ8b}<q#=`s{t<5&;LFd))_e=!<aWdk1)WQhPK`==_<uuKjxE(}D_AS#Po0vqW|$5Jdg^3G9`nQ~K7sheXlHE1-0Tzv|EAg=(q0EPgaPA6Ip9s@8SSO~2OjcS?-)dXlbFpK&2nDSri%QbP=wY0WvP`p^v0BY?EQ?bT{s8(~SO8oVprX-d`B)c1sh!_tIxC-gM#3gSw4lq<qme6cSM4%R$RzWDGnUsRKuxL$+V209EXJtego#ts7o@u&!fT&5->2w|wgyRt{36|;N!oor|SQS)4TC@p($(SetbfyRxOY>MVCvaM26WMGwjkBq+J|U$%5a!s8to)~p*|VD=Ys7$|3_ObBAx#`>NgmZE<*2mfs25}Z(n+01MJQ08DMB(aDM@PZm^jfY(>OMp$<Z?ZnA$@G`B<#{Kt2f(Ieb1FhvzWY931VzCdy<u8;YX#03QHkJeLWhTFX$H28Z&QOqxqzp+adm5RXo4m+0czSm5BGQPV^LqruSv5=Ae3xL6mHX;nNJ;L2EVH9S^DeO9G10dU|j5s^eBN}7;Flq8vmfE=qrB1r)jws&B1yX<(?8Phz*{5^45{WG&CTTNX~#&&ZR7g4+SIhAQTD{8XbRmRJHtdBi4KOOxvd$(74nYC;4A?DuRUnqF!6-mZ*(Q+2YKn=xMLOSz;DpaiRk#BQ-su4h}*_;1DD|64xcW2h#+jj}(UBeCPlW~K>?g>yRw7*QR8z0xH2kD60%eT0hT`!gSIUoDRWY_0<htGNyCrS{gJ-odPHz8oT)b-XsWnE{-x_aNMi@&_biJ!Xe$j{o!kiQu-_EyzJK5qV7=FF6Jv-W*OOuYa9NA~|d+*juFzQ69xMnuQU$Kzkh6(4iwuc}ihPq|#!B`?dA%KP=C6Z2BBaE0Ey<JywTw$K_`6-rp7yrTM~vb`jt!(<~S(`74PeF^D}c(*uCmNqd+(~c`tZ(~1+Vggw-is+kF0_;<Nv;uY?yNs*dgtmLYH)v`Z3GayMaL4CT^h##;QVg)|Y@CT_v*;Inkpt_3W>{`D$Zt7Jlh3pw4j9f5Y-}trTJj8VWjuV+aFc0KOro1fBo!neXEiJ}FLqaC3!rFdf`R^)v(gs@Elok#IWxePNqS=hni1wgxSG~k2Mj*75@{k3suBA1+CfN=g|h%0mxnhjoSnGv_fjI3zfn+QiH!uDwf*eaNXz8Y$EqUHzse5sLJ7n=>_u@HZa44-szK=KN`^|bN=9U4k?)b-l^e*vx;xu+x7aa*-B~3LQ1Nx`*`e?E*`n<jeO=>Jn0}$2G6;Js(D#gxj58OlKzYj2J+Iz&%5q*HcR;5?8tqHTga0YlDt<rw<jMw1dA>R;o*~(T*loTtC9?|jt%*r~%QV{&PA3$f@bvAA?(%V@npY;{);eQ**5~@y8)b)vpP(bbaw5re^ba_itM#dH({ycg{g%S+Ko53Y@Q1-YUf44cf8T<p$41bAiOS-T6_RglAZP)~yEP;0A(B{9&_Q(Zo}N>(7VZTH+X<PN&{%Sc<DQ-+^TzE{El05&?6Ye7`Bf49gIRs`to`6#=)yi*f@z2#&a`pW*#)nFtdH$0*a!SOE;2b0rHmOlIlbPDt})ywyc}?lPJ5$BVvbMA-;oKQixd8wECxT$Lj;1~d2R+~RN7C^$q!D5>Z+?c2ZysFp>p6HEJqN6@uAK5H1|Apr&ZYlLag#Lmu9mjGcBtNQdX$sw;U@I4ai%<4#AUf@1ZM7ExZW6QtJ5}1|_^gREbHuu>&U&CrM^b-!S)dN=RQah5n=3H7t^zkgOmLEmf`T$eg1a+}{2VK`%K@-ov`h4}=k9xlmL{g<Ra>Q14`SZ2yjS@*WbUg5gXFfq`V(o^W6r&|#T!N;!-cq~TJ#f?$o}qDYXEooIOEICJViS%Di$o~!T<Y-~)%3iA*lhfBx4bm6HPWVPjZ1sV@HHZvO+GobW6JrOTy!fGuI0F06ba-n4SbEljNma&&t(Bz4sj48$4-7poOnQU?wVZQ~OrQfkg(*GEA|8a8WGPKzaM~*X?bU*El^qT`d_AaWye8Lc4?Q0sLZ1;)_j?^x0B51G)P1RM0s*?5t=pKSeQVrQG|4bWrQmKmyw})}!IB~6*c0}kx+UDX=ID;sABTSjSiNxJC{Gibl%GsxX+f3}bQbJ@0O!x4&QHYY#yhF$8J{s)h1gj_<eJXQCHJ9sM+aebeSsLvrP9F}32IuPx3Y#<+m@=#uCs7eTKzt>6+d8!PkmFUD6(%GFP%vT+m8;M}A!qbi0c+$}0%n{w{wO6&Me5;ZEf!4#{)!%BeXh7oRB1vgmNpIEX-ioq`LlhSHm(E<z(13|n!#nIH|^jxKM)&;x%s;Y30MPLf6~*FCRAk=q$%hSQ6jAIR^%ap1mKuQ2jS$7MK@$$&UDQP%-i4)d+`VQ5R+IeHD1#N87!;N54u%DJfi@?W=DZNO36#RL~9V1AS)uasstZva41Z)(lJXvT&s+Q4GOp{m_G7Ff-+0&0*`J4XOtC`7-e0fm;Iea<nPHFhz#-y((^j3*qW(BR<UJXAiCm4Z~!s1fB4Qy<SJJ_1z69f#_7ev5huzv3wGMzfQdth>#2VNKa<wM6z|9@RZCaH0)erFgXOOx@}nBW1-uh67YR(wQV0@h`16m4x1PZLY%cvA{FCc#@}hw}0e?c(b&Q<E@^+u>d{FQWRIGKe@8hVB&StCP#OUenl_D<i$r(|Ah2`H&^9|s=^h;S6DDcIM`Yygr!1CoYXbNCM)RNNHIm}!{#IXSea>xx(vjGxAV>H(lLQ-i!HftJX?CL6+aqWCuNZ9J??gf#ns=vUMfhn|90Y{ZdSTA|=edT8H!UKr&6}ZcVunVph=K`%u3Y%@S!T<3^1r12sm~gj8<<fN9rg;G<3<pB5z&2*bgWePN`96t`Hmc<OvfY^=_s<<d3Z8Y}%<JK*Dx|jfgurWOduhBdLCA4K=;@7$Xy?yga~yw?^nLf__&237e5wn^j+Q!G2{#Tq&tXHxv~tadhgdKi=1!3UTueymXrqwG7?g4>Qf^2@!nGJLgaC16oOtEaT;|e4AS{46jEZQL@rf8K5(#c}!>z#H#7sPlA)-2{O!6ms`=x6B^AHFi=!~lj4+k<32n^iSm+>g7Ae-Gw1(&NBrlEpyA-D}?WqF2R3mrz^7lMU4iue@bE(@ux_aEnGyW}%s*mK$oINm37aQxe{DwEmq$ryJ1hHRKj^MqPk@Vd0fJjb|f+Pkc{nSD~FiRN56HR|>)hGX;i$js=-EDGxRCNR>QPeE~$MlMSUwEvsaN3)SYf2TeLFj^#uHPWF&wYgAgG2Z!}e#D3_gCj-5w+DJ?b#_CjF(Zti4b8QBAP``~b5Ms#s3M2b1vC}krAZ$s$4N*ObByyAwO3CkwdI$aho3{E1neW$kO0ZVj_f8?lft5b$^Kt*8x$;oN@&(}=-auh73X<3jQu6Ul6p9dA4F?C8ljd;GQc1bRajZG#iRB1&9XWH9k$J&xet;q*VW`Qse3wf(c2M`;}}o4mlU({VWgZ8^;WBBFwv?K&_aEeazT0X9?gv2FW=ao-KC_Hz_aaQ>dPSP4DO=d79p<G=8?r1J5@6N_+I7~iPhvvs_saIW~}`x6)Y6m(`Irm)1&L{#9VizM8=p=TPU>55|&6jPBk6+v}B&nNN?$&xLBIdMnn6wrG}zN11KiKChdg{JOYj(`%Fdi4_(1`9n7MsnFe!5*qqm6OG!(b7DS2s+|M2;;k-x5bC5?Y#>0rph2VYQT_sed$h63ST9huX$i_>B8-MQ6C>akelE+b^oWl0NUyUGB5+Mvz%syI|4tJU(1K?pgm9vh=;4KFMo?3q-^_ui%0}8s+FX$o-*ryRW+envbk?UC%J@wKfbF2%BA#2UA!gv`v%<b{I0byU<{F1HO+4Eteah_5lHPTh#)#+~|%5>E5@x{F9RqfJo_GOC2kyc1@kzwvRCJv@l=uQ!zS{g%vIzE`|4xw0M>C#TJGr59{Mg;-KDG()9x1{w-#}V&M0Iw<g3X&F>0ZN6Jpz7jUMwz!^_=Lmwq6PtPn+0Q`I0{E4YBQ#XW-1qx6Nz2sVMx%Oh(wr)z2sfIt3wsYL#3^|P94CS!aKo3e$f134Ch9=U=Y-IR~?&y%Z)SMjN0x>qBeWr2N!MV86{_z4Y`F)nFJa%zd_QLNqx^Lvo9d|JW*ZFC#d)ztLO`zk$pO)fUhP!TOJs0HCSkMDRBcp?hl<MPHv6->5f|<$Pts3(ww<uJlN2VtAi|;h>@FO$>k<Lga@3@=LD<z)%}w8R8HrqU6`0MEO=e=0PM8FIOGyEok$(o+xk<PVgyFh0L_OgxY~FV8%k_9Fix!$8#J|U#e?w45@$?*5LP~A&S~!%0TUS~#TJKy#N_GAYF(;ta$<YP!bGL*yu>f7wjgT-&f}WR4TPI^SfUcS(8onyz=_3Xo+wKyDN`UZ9^sLxzRFuJXk#av&ZTUH(j|?j9HWy88LS0y-_USF2^r6dj_8_0{q*#a=rnU9_qAO?6!_}^6~h1lio<}V3Ni_AbLMqbVM&_QCJ_h+Ep~|;`S3c67US~QEQZCB21B1;L!~_>8u2OnS0LQP-|5AWW@)im2ceWX)zFxB#9@*Tnw>ZJArE75+{!fn&Md-Q0v%}@JD?a2q8=U|jQMxck>r92;Be_mS8#z$V`f}UU2J*+ydX&Xs}9kGG!nen5s-Xh2JugA_YGoKYpr?}{Oevm7BKndhl2f#Fhn>j=9b`g$YEWmhe$9Wf&;6tY-j3$Im~=e8l9bsXv;AIPw4wRh@ha2C}5VK59SuY>%^;gi`G;C2{_UjU_-j7?@p*{Tk`~Qj2Hga5gN&D>GOyhT8x<$Y|x838H_~S-%sS}mAouj3dV_*76^(9Qr;@mrT=Q|abh6^ej*8xU3n){PQ)Xr7$>Y4mVRvjUK4ZapSMck4}Eo6s)^9wH7DWj&JbMIaw|qSQFqelz%gjtY<7w&Frt+AxFSOPo!@?w*FWp%r5pcoM2Mq8z@(igks8oqATEA=9N49Byvn(ti|X!xn3;+(kr%$j?XE~X>s7ciR1`Rn;MK{?66a>~u94?;_ouA%cbDFZS^Un7`IXPaVRr~M;kmw^3?=KAJ*bVNwg<k-LH+pB#)kMlybd%Tpf4W$LVA5j`zcCYxad8nkge;Y-c=le*HCd0wgohI3`-*Ktn>;gBVE|3VTRu^)Xxi_mbuakY*=2gZINQY#t+3kxf4BT_zqkVt2ilAxM|8AnY+OpEdw>Zqyb<vHP^Gyn%<_bzJSw-A`4*d()*03(h6}7X(UT*Cg1?~$wFX!I>%qVzfthvT+ISf%y?eCY}v4DQpU_%oM{bVW_jX;jr&4@^Vq|fxW-+J+ktFaNKC6t?b%wc1!%3$>oR<*+JLsu!~vpfNIbo?Cew14Cm+?Uk0ScQO><WFBLJATcRbVbOTrc#QX@kK2Hd_2AzcwZWZb{XQcN0?WSaY;@P;|$BL?k|jY&{!W0YGr(_rfRj4zydCC4U*>-w!tItQ^>kXakD^#JER=Ii_4{0wV`CGRWrc^gp_a$@U%i{iwAc0lf94M|UPO0S+!OxQmE_yR$f+Dv$<T|exX_M=mbcen)$<c)-|6othUeJgnEqy;ze2E@-<VUg#Yax{u0j}X$S<N2Nd3T_Q-asUcx5DXWfsnP)ezkb!Sn%!VSN||IzNfMc=ViUUnzW}xX!41him1m?el&LAKxD->eJ|)FZCVt=u@l0G2->twkPhHN=wWFNH%=EAZCnys#)?w3ugpG@g>WBU+{FdKRtTLK>LaWaFm_wI@Uo|drCuUHHG~}USw8<<Et(JK^vGXJ>&EgRH$Pm@0f;5qe&ijadc(2}&SVW@f+)13QFr5(+Q;O9XiUhSmF&{kYlKv&CAPGjb>=7|8CALLrYx?Cgo-X@RNqc%@=foe?0Z^B29>K<TK&%5be~COOl+i**#v6(n?bw06DEHolJ;^YKL#J-^s8#F><wRtsp;QrPL|omJqxA;V0SXZKY6fNkoWKY=jv6wdF!lTFeeB$fQsrApM8+Q}gO&U%M20sv9$}q|E~G~fp&}L4`0;pX&V^qmDq8sV%BYgdoJ3}SN1_LR&|(xOqE;E5!%wlqRPlwY%gd|H`uLJaket>E>*F|JY5JIw@{S=AGzBf65h4y}&Q}RZr$7@fdlphv%Hm&xs-F~HqyEQ6s8y$tNG!zm=MthV&K%9raYclPzP!N#sk^8|iGJZp9Vgnq2zkWQN%v~a>QrlR>T%65M8Um6MEd(V%9uDS(p^()5hW`x=G-IE7@0-=DQ85&-Hep3Z#qdU>&f-ggDiyy=w+0?`rhQVSsIx!e|^-1>Fiumstg&Ygu<O|&QQExmEx;)m6~Fa6@BxE+<k;Ux2DPRG~)3SRjSQPBjc3+7?Y)}qP%ojh}1I~5wR(n#->=jGiTHCD_jn_E)<sHzoLgUZA;|ZR8kq5)n0*NbQ%LG%-pDr6*o_*j9UA+<np-ZL_%a?s)&myM*J21o+!x`Gg)2bc-kqgvnX>3i6S}WNc0HLUBP-*mfBdCGitcrGoG~A(w`?-Ewgx$T0T<SQ}0CC%q)#e=DJ0CA;?qvFzOVOS|_W~IvLh;PHb8?!?mnzE~aZW7;Jq%$!ULBtFJcd%27;(hD!dzbOD9lsKbV{=`{zlbqPRFBnpNIHCgir>H*UsbDCU|21$m&7|$7H6cG^-kw8YINkJjQ806Cdr6Kx53D)EfbrfI<C-ao%NteEM(`#}|1tx5BfsN3z5gyx+w_%}Du38cppb=$WtpplH3pwWm{Hrx@?Xh+ug#aN|*cc=m$Us3($F=c-m~p;U>%4JHf)=%z23DkOaj+;|&?--Zk4~C~@JGR*W!Sx<@D?xq&9V%!HHxJs0)O#qjuDvoT5^%ERYqqC#=1OxQ&B&SDgcH#Ne8DXFcg>2ZXqT(WmVfD43*2LyIk(^dhJR9ma`}4toFf#;TETkN2pc`WF6V10I_vfY{@3Q1H(oM$#Fn{uXZ<YnKpfmg1z@|;(RYNMu1sYxSD(<cW+ygmWMtS>hllUwYD%gcX*1Lj3=qJWpVD75f99tDFgIF-G-24>8?s)W{4@b2pwJ9>18U|cq{RXcxaQ_%G9^GEj-UIchE0DcJzjus3(@>&KMKYfvs|Z^-0klZ8;U>o-&p9Px=caU-U$kleSEqzco8)z1v!bX-|eK=4lF`Uae9Et8!WwYBex%{WTu8Z9kSv)K^)C(qvOqNwH{QkCw9BK@Nw)&$4AU0deqyr#SlAO9*tKvYXuJ4vpo}gTeuiV1Fk*d`v++hdwRlqieRO#8N88RYo#{|MSJiptJHy<Wij8rNuzsSb4-Q>OecxdhwB|Y7Q*3a}TFTBw#SPLaVOY01yv{Ev^0?@K-vo69F6XN<K1tTA6R5)m4Tt_TSV@6mu)iusl{&OweU)34~dQ7U$ieNml+p)dv&LqWOa7upNU&SEY{9-{OfUa}3Pv<_#*jKEf<%=RFUgzWH)$7PHmM%tbz3taod9_V{GaQO#^1-t}d0TE%%m{-l-9O}@<Rr*3~9N3FRG!T--_PV>}`7r6q=JN6DpQ}ow&4Z{pso@7KnxME_H>FGWL#76Qti)7_v>eat|Fc#Q~1*}x8j-U<^?dP+a*~QG-#`Opm4<K}ed6Tei4#*EoF9ii1js{3ZA!4RSSHOnk9iP`nK_PDv4|iQ5pzWixiVVrw`8fwI8vxurANz90U^!At9nDr0bY@h(sEI%E%i7tHX-T_JlWDLW0D+s8n4P)%dWMCWB*{YF$jd`t#p#?-52sw^CXV0C5Pd{Vog0G8gx4c)dGx3cn|t20&38KR>mk6SC+7+K&a+e3GkBa}Mp55PHIOYpM*f`o$xSbp(KyUK*oJw{c_K)w&eGofSHOJg2{g@UTuKwm*U7bdXcVk`kbMUu@ZP{yUQj^%l^$8@!C6MJ229~l<r6*lTjjzjH1}OvYC}&HL}%i1cDT3Q$hor7EOQ>>+@vV-JZoX-`C4J9zL^TNY9&gtt(u=EA&#?U5-R!}tz%p}lar;dIO^Vd==^e1BwrV42O8<HNk$K6Mtx-ALdyPXbxlFIDi7Q%FWs5QAoX(cY85V9#!Br7eR|rwf?m+X(Dip&nH3%uK868Frp?CV5<XhoSpTn^)*{%)8PxWi+E>TJE|l9?X$El!4SGz?SX>V$EX|nPZh)`ireaC!(EEUIBOesgr$VpgQ@yX^^-})r@OcXaJLy-+qHsRO%UrhTe$)KypH{{+g4R$>=&H;KEaO7^D6;W^=*%;*IJugnMSAKSe9=Hca)nZl9kknn`BS-IGvL_1oL%X5mu8T}&1qxF5D($jib9{G8=+d{2jgLTZ&Wt<f&=lWpc<?Q0Pr=U-PwN_kpYKD7P16(xqvEV@ki50j0Bp|1$Mk>PZyh^>);<`>taQ3l91V)>1)?0@&3}xjYc$6QiZ)gFbQ4m3O~1Ue_qDhi>bI*F8G-1guT5U$TBcWUUNar+R6O|niA-bGMu73;a=Qg6ZwZ<hG)-%ltDbhmG5UqVBGjWjHVj*r-oUg_7#`pnuYk0Kkl4|c2T|yX)&Y?GdSk?0tm!1ftrk|lRc$)-A>(n@-~$tQ9j7L)F*M7i^4-UZEAS1dDNeQ>FiR1P#@n?0~uwP#6S3ZDYM%M*4DxciSOs!V=jwQtdbt5?UbtGJ)I3Yg2plDMQYP$<axhuy3O9<-V0s0G$HlC_Imw$BB!Q^wJo(2(zx;o_t6oij@F4*GnN?Xvf32-F)LPP$13X1X8m(-ux1NHidxd|h9nMjW+$A;EP){vcMZgXqr8*@l}l7lyINf8lP}jgN;A;x!Jid*oo2UVbXu8rT4dEkR^=L0PVvwsAJ(4YVprFDAun-Au$2YYH0qTyhOFa(R!l~R<~WT)VYXNEd*AFe6rVj80kaVR=x0Na?HC|JYUfbdg}$u~U`@i7Zl<|E6P7!HT4-QkuHnh*IA6)CTO<q-A|~1Z%%vXy7$HBHf^QqCf(p+OiDVhO!mEd>(pL?F{GqiIF1y_!BZkdv4G!CA;#?PGV$-Vc&7g&4@*adCx0@7d^my-#DX`B<Eyo~)LT;^OTucY3^l{&M&~#I0w^E0YR>Wb>cdUCAbpzVIrBK@MMKk|8^awn~Ksl@9Dn_JrJ1WI91s4BD>!{4jVYpJ#Lf?~GC>p~xEhj*0i9oam>mhYXGGUx*ZIl_%6>-E~GmG+NXA7g^lg9qocM<RscHEkjFR?#OS$iN(0@22i|2c@-EyOZ>>~$|ID!e&F-oH<aec-n~Jt6Z$&C}Yt=+5r{ngwEUe-35efx{=3WlNdth%Ph&31v1}Qs=Rb)qv@(P@lh9nuzp%UlZ?mB$VGpZPC4ssgQKdj)4SV-&&HB-!UJD4;c8#Fx}GD9~{7HO<OmnS5G;zfyzBfZYtrt37aNjr9A$Ru6c*03L)vp{_<XA)A)eIi}ku^8jwYIMe!pH#UcBChoukaE^xn<_$hnAV59fR<EI9$=@qe>s=sd)M8UPHLZthV&Ir#?%d$-C|Lz<8MN@`-0w$$!T9!XMFK>~*#S_gj6-|<4|Gy#A8Hb!)Q3gCzY$H4~Rv~*EA<`)%A3pl9cq9CWJATE*#ow2Ub$E1oSZlcO$2AWEhR<>9-j%qrEU#4VGV7Dz<7+fZ!7bt40mvu@pb?eDBYu@rj#$}bh6--GUeEQR5YS8*{Q_EGf)}n}*d+fl17WH3Mc`0Tzw>xf+cB<=03F*$*(P^p^hUr;z(mz>yc_UiHkjphA_xW!Abj578iiJ!=)`3j&{#%8OM1=FI%ZcksjG;OG)K+dK<96%e-}Q?e?U{-@S95}0a}XTiSdtMk3cg5kWsLPpldK)%f08GHce_c?7yD+^y>@n#FM#b94c;&G6dxR*7^r+06Pb-y9$N8Yyt6@6u5R@NaL*wnaEn}0MgcU42BbQc2UQ|*iS2M2v}C2F4<Y3Iut!7fX6hs2v{MS5`pa_aghRqU-#xx0Z2FhW`P&*K1#}u+D?suHUF$J))0L`8lpvl{x_DnkYSzd0y7hT3k)!xo)SbkDHTDck=;9Av|J1{#|W~{X1cTx2xekX6etW_iWmF~D7z%evNKPHfCK#g|J-i2vkB}39wV{fOD)Av0PWi$U;oz}$iN=u+^CF@XtjSs=J0>VU>bCvUKw<n0iLA){rW50uS%A)M&i=2P{E!4uFQ+HKbx3?ky4zoSCFtnOE}Ik<eDJ@>Hp`nro6uOOgNpH{=D6h3SD~l57#I_*6EBbxhW6r@8VpI%RVz1y0Z~iuu7NaGJ_VibY`m=sM;``^_r`b8jll@>sTa&oV)=--X)cGKVW#dduz<!S+C+N|AP<oo&d_7WD*`=jbS;cWA040y-NN}by2hkDrHJZrbN0w5x68-KoS8F0T=-_=^Lw#NJQ|zEX*mI?RXToh{jMHXT`;i6)jXIJaKBIaf{UbDdo)T(9}pmwLkoVLKv;D<BupxL&K`LP+}&8sIQ<ZDiL=y(r+ZMj(^3YWcQRNkqJe7uheN|MQmsy?K11f3=hMVs9Pc)_X}+bnO17P)2oIIvBMyf=+%XutW=Is?=B7^mb}ndE{_hUm;V#)#_xwCrWjT#>LNR-=(s5_i8JFFGEu4bdq^~Q+16@Ka>!V36;*pDr1O(R>IEtjtHY9?WLju?zH`W@DEFr7%tZg#94h1g#AF@C!*(^&g+$xaL9&@8r4XBoIcq2so8zK8t4&7wn!nDO*5o5)rzP3ERkK!+zo_*j3$>D%6sL4wku&O-1=sVj$5(nnoT-}&F=9O-GOT~q(IZ?z$Yo+_l2F){x($4!LzJ#-h=+SkActoa_1eX%ueQ3>L{{>WPPdB7RupGJ&qSY>OZZxd<TBx)Px%DNnv1TiBb}%Zm8a^&oZ<`_c~$Pmk$QaQWX<K-re{is9#Nyt*5ZTlR~9svT~k-gWG_)t$W0n)TJp@cwT;C|n^4nhu55hq>B?~?lF8Ure?e@eC^l};5U0+f!zFQ_6XUw1jX0(f)~u?bcc>!kjK0>Ji+YxcCx=C*&34IZIQe@!y67$Le=PDe)1IgfB8@9#6;4<aoCwJ<hU}7wi~YV{hVOj`s~&ngauCHIrQ#boEj7}R(F@0izCxxHdc}hhJp~Eb@T#&QoK`xe30C4JlE=HXC>!HLVw-g79B&jO8Ou<pBf9M-Sl19|!=i6UqKFC}J*2oHE}7FVrkK_^c%EEBlFO2_#~gM`jYGtGqN00iI+KQ<xr7*;lA=qUMZKgDnX}hBGm;ml`05NU4Tpxv_H>AzjF1SU4zKF7mMVy|T9Iv<aT<42Cnc@yv5a^Jp2V1VQTnr#8uFOLjycDMh)KxM;Yj3(%Fr(znaaa!&5&4x7BRVKObptdltk`EL<Rb!`k7_E%@|&*5%KM)qHU*Tet9_Nps_FF>NFzSaGQ`<C!1BtscZ^k3{C8_%&Uc5LAF#667Ch3Syq{NwE_<wFko<EK`22i4(QN<JkVf41Q0AR00IRxAYcIm10WQpKm`fVfkI&ltN=g&5h5s{0|^XFP>o`Y!KRRh32K+tHeY1rDuZZz$q<fRIStK*yl*m0eeX_@=dVVTh^pw}h-q$eF)lK!hsB}NKBAMX(^Ofr$ytQ#IzMM$(M1W+l2%`q!>LAm`b2f8MlTIBsT!i*Gt%%yh7{o(<{^_kPAiG*_%mNc)fmX7*!^N({Z<^g-PlN>mrh5uq10INa!R&M!l*1phS{NrXlxmzx{%50h1cww<|R~*R8r-!B2<bfhZ?N#6iW=_k8UN_Gr`%E2Y%EUcaPK@GlnvU?$%SD)R-8im75UOOG8n_vI7YeDM-s<&2(g>j2N=CMN=jJW)v5RhVP<OQ^e>=;tuWAQ-~sn1*mjO&@EpAqh<*(NFWLVQkEv7R*?f#BMnkYiY2p<6b=l6^BfL21q6l|00JNYML<BnumSc^rGWZB^To!s2xWrCi_DVKN6g_#mIw~3tq=6y_QAdYpLQczuB_9Vs5qAX+K^oP;sp>wIazxL(S16#yEIP#%?1DLmFo~m=Z54$7y9^@pg!DP-V<rFps6n3AD#aj!BPJk5vF(}6MyJ~Q8t*fK_F|;L@OB4%3zv>f9^NW(642ugPv_{J8&qt7rcroKu{;sErk`FF{kJGwyNN29z}C1_=aF$=mt<}hDoq+7E%}88bKlb9wM2z0_w^#Lw|y1MOhoI7TWz>x#1!n(em!fhP}#k5sC&qLnIjk0oaU^yNbX|2`z2B9Ug1n946>uTcj<>>a8kw1$bbxXovBi&9Xf`axj(SDs<0iS_N4Rc6bnwEKVHCmoj1Qf|p#$i@MZUyn&TS;o3Rba_y$({3JwD>8Sq7E#5~9>_2*Q_|c%N;nPV>fe`$@$F2$Hz9Bc)<_O>b5^g745y`g1d=cH0|G6A-JcUt1&E}5Xl31}*7t~rPUH#+BnH&Q|lQZ_9ZEaJ@3i~Ok&mG-SC2yBXM^Nz&a)JM$>5zOJ<09mzuZ==eujSeW0LI<5tC|N8?pjwhy}B7r-<W5WcEf>xs9W>rm~OV~u=YM#y!Bd?!36VFiQLft%N%XLT9|0UKclm$r!Dxeh*9_h9Lm(OJphS)TXfB27phI9jTsncz0$9&pB#2v-*Uv{A8UtUl~wH#kYb))%GPVIH*G+m$n|`~s-6Sp33(IZI)$k5cVmN}^l@8G83U}hiC5_HBkD=+A|gYCcDX?dq!-=5>_a}ibcf?%H2D$6Xd3@s{<zZk1*$=S)=D|4V3$2{S2RNOsqLqa_T4BbfyK%FTn4$Woj;Cq+nf$?hCHov%WKuaFMcQ+x_dyH5|7gdBnCo2UnyFYX4EP_MpeX?vGHK@?<thI$ke+m>~T%(7M1{<omLIK5J$r>hT|<#S97fJ)=Iy@xr1kBT+YjYDA}Dv5iGlA^$|?RRR{OhkX@0*3Qm4BzJeqF-Y#+TRaFX64JRJL>At^0Vtfvl8EaOgf@6>r>Xc~HRSd9{(sed__M*)d&(&;2$iq|dSn1@c6d_Ot4?p*TVN<ajxADp2GzzzsG#(hIiRluBiQrS4==2<da3t0S!Sgcd%?vYcCmp8SiSM>E*l>Ex1#qMqbXXB~Odt_j&$wFrmy~lG%Qm*ypJy?r$y9TJ2m5oi{`JW774_5(7Ccmd2l=<qui;XOCzgV&hl{Cv7Ku_JpYUyj<O=4@)XK=4s8vC=8X=`Q`wl2q$4zfGaMnJ%{q+Y}3wLt61u)U~d6}ezdUp236170Q06dK7vX4?aP=O?DyA7$RzzSxo3N#>UPYXlGr)^uXze?g)awmA3CWF`eg94wm#awL-1cb@h!UsbymK*I>45>J@(XG6FWyNUj*Q;>Fn7&UxtZpxGU!s|v4%`Axo_<}P-_A`x#+xiGR0tNYg4ZACewNQQS`h$(%j3q)yvlg5r4FcfOlq$5CLu>4ri%(R#`JaqZwlenOyc0`WNI{r6Q2vme~h;rbGIDQ*02Eb659Fa;l1!fRNS2g)7ivkeCJb-Bf!fqL>8`GlXN)y(h;zECi$x;JG{?@aM;BvtVd1oUpkc$WqVy=nONH-6B)gbLiIK>SdrMmXy#fx971f#F@Qne`vITa3Ena)9b%hC-q?3419H$jN@flU8U<&_^0j>R69U;CWx>3_@239?jyS+`UlMbRQZC2<g!ERg<g?e}cOI!i{?KT@+6GKGbqX*u$2C~tH3eJZB0`n~`<zMgEuoqLdO*XOuZFc|WJoi|@%gphOSk^*5$2_U^EwPhL$9Vh$wZ=ZvF*L$ot3L^yKlAC3lN2c)}BA1l*+XHPG71q9eBZ|UEoOE8HJK-#>C~YJ2nDgb3nfHs7~#~iGVsP6_=MGqL(!OQ-tZ9grp$cA_66Hz<Q$iy0hzM*v;~Etw)?7=o0^>7J)k07NXdJXXS}31Zq*;!&3uTo_9@v547G+d5%5{@Y|T}&UVlblTpCk9=5%;!sr57kc|;rmg0XEES9g8v5qkDVlwM%bm_VB{K+wCp&vZ)sD|Ld97A63UnpUaNIE$k6Mjs>&8VJ5DrGcXzYt_OWQthlqMOKfW?*{JT44E4{UEM3G_Z2_ge2~lkq4qHJ}bu+#o%hS*TpMW=)~i@yg;1#eHMEdG~tX@EJNij2g&R}x{5qer0CfK&=R?pmETPnBv%s>8Izv`)DRDmGphhS0}LWkshQX}$heVj)WL>jyG%r!Hp(ij2ni;gmPMHvUn#kqxTxKKL?RB>ToIbS_juqa!#8BwUR<WNMbn7yx_d{wIbkz6K;n+)F6*Tb{$qC(y(U(NXb$XS2`+{a*_r=F2n#1Dlrc}-3+6@8cZqbeJ_=-sD9Mxe-(wKDe>-r|dJr+YPpWoPPiUd=*og3;iJFS?<j}^kq~@`wA3j)TUjX2-mZw-zVod8}39vi+`9?gJ&~R%38>;pTtXV`#_Fw^fO0A60#CfTDg=>D#TwWt>14q=wqSKuTEKbK^ggAVB8X4*~9=eV*t*xR7m)+Ckn`t`vM2D&WYqIQyRgz|&q9{r}TC)>T9Nlu&qM;KTS7iYiWs+PG6dY5F4!4UuM#fqf`|5`iWh@=u<*n`%OeUBte{5eQKM9PKEV#?b$e~;7gXC1@Wn9ouh!mf>{MBUhCU*pEvd_b3P6ZY-K*Ivb;_7pogaN8<rsrTDk47QZm*(JnNU3Pr=G+x_!qPr$T*nOdQsl^HV2gT|N93CTob{a4&Q`hfFU@)@aj8Kd4=>QtijB4bt7};0Jtm_U-EzqNFm)yH<<8KvbHLiUzd=Z#7BOVC<5YT}MAM@9%FeW)g^V%p88rODnFnE-)rhl`4AuhMKaV&b_YMI}UK!xZlPQljahr8n-kS7-X7dOh_1-f%<xuSI%S1bPn<}p^cec6%(#BeP-_bw?Fj&^{wJ-vdp_W70$=wugmwqgB|IuEozIqs7go%E?NF>5;N>2ZpNq8+S0tCp;E#{~lL%MB~q5W<-e00rj+9u<L&tPUC$=+*~F@bdSu-&|L5EaW!&5ue_jZHfJFiHP#Y0amYX`yF8l^GHcUNDw%<O>8_DAP(RFKRA9SX<jym}|ZZ`8J&_<Vr?D0JFb|hk6hpDs~BhLTN9RMhEvO=<aY6chfT{+cb~H6NO?;%M9r-b1rVWOe}1PN?=P0#MsfFhl<a_f*2<S4^RrSDyd7r#QvS3%|K2L;2jGZIm>X{&9_Y0b+3D1wpO)*tY}w|D$`!_on{E$1aqpHS${roe1^RQxUaE932NkFXSvUbH76#lB3bnG^6MBYBp_sQySkv1p##SLz^NOyExvKhz5fzNq!`QBo+V9v1ee`HYR%*#frA&N#w5zw&AcZwezX?GRNwtskmV8fJf?jB+}g~D#==^bmYg*cZV;_-EN~sW?h|Rnq>ayx_IL%CM3+{U)=?f&K@HGS4?7>#OBE)C0SGR!A!+L-$O<53h)~{+<<Hz!gNb7N@1RwZ)rmYai{G^Ow{eDFhjYNgl}UoHGhS_JIdLl&V+nAYcF1|bq}rJ~<~_piSKbl)B*62+bLB*l)6pU#TcPe%uU4i{F*lZ2+--O#GVTW;t%r&uRB+KrRAbLA&w)&{=f;}Dy0y?K9erQcyTD9vnUbG|loolqgG`o#FlYFwySLlQvON+ADRd5i4;atSe`(c}PD*Iv$nG~Zk?ToZxf>IJX6yvQ;L$@fzLVb%H(>|7M@#Bu(42U1c2XR=kk=2cS961-iS)l_J^iO&2j1pFwQlW`kc275DDrkwN)O|C7~70&7;ZvpV?yyh59NPk`{)zV<vTDH<=fU5!E$~CDcAq9wQ+9l2U?B^rLzyGoY$QS6P`AxsU`3#C{<8*boKrf>c3EfgPcbF$+MKS9;NEzqJi<(nzzcU4-O!UIrnU<5_jvaDPjMg6)=Z%dFxB>ds%LjW#`YbxDRdh%azm~2iP`<mR0eNdhFswU$ncYUFvI?kJ4OI3r2vgBH9A`O?Se00m98QQ;6FPzhABix?91~L~iVQ0{-V!mkr!(m#-OZ41dA2Mvr+x*ZE+Lo6Bltwh{Xj<fi9{FoAaUQ9+Lb8c6GiUnLucgl}dP0XRnM{ED!bSN;*WKK@Z*U6S<zX1@u(+$s2pL+<#}pqs$YP)%G@!BGRP5GoMfpNhjVS!|R_Q&4Y!LR}+<hT3fQWpg(w-7PdNy1D=~quepKaoj7*yv@?r@#*^D=0#icTNIx$E$OlG))v~OQr)wzgRbl7-Y?oLV(~+vA3YTF8FYW5;0T`>Ux|zP;X;zv1gaIu17PSVnw6!s1j<6()o^?t@o!dWF3Z>2tMY1B{RfIVvV?)fi&~#fiuZI?L7<>tf4b=(PYueQZ;u}>n%<@(oByQQ1G}ORV2Sbn_W^4Ur?rO9ayg88672M*A9e)4Ibt#$KU6e?P^zx!e84Lv|LcDrKz)weWnfv!`!TlS4`?H<{ZdkhR<0R$jdTlVlQ<-o7@sD4>%LZt9=HvUwpnCSMC(;Ybe^w>$+P?M{qjvD1B%$16mk075K1KEmJDFg^na`E1_8jhpJf8>M^t!r9smfQmCbG?j>>cbc{L^d=^7;)N|6X)cD3Nk?7~$Yy1pqe%(q&f8&BZ1ptCxr#>qdqc`GV`YbFQC;|i>UJdDMgaFX2D4++-%caCCuBLsLng^v~UH{w<Nz!_2j1V~Kg>0iD1%Au-a{ok2?thLZ<;CO|Q*)s$n$5}S6$Xxm<H>G$?86WgYA%g2xz0v*opWLu43kXqjQzba(z$Utich6sBI>7TmuciNC{u0@BZ_R1Lmq&hexhbs%q_j3+<~>|uhFqZVV}N(mXm3M?6*XklkfDwNCd3(V+J+Bn*#Y*@EsfqlT3?jKY@2yV<$0k}Qa@NzJ8vRXch%h^x|u7r#E?8gU|+srqJZz5;24L!{7IgO1bGAcH{~`q0BMZcJl&=LBYo)K_;%w0n+=R-LxlCpUcQxI;1lw$1)d(D+}*uX%E;K1gw!=?{Qtl7|4N|)E(0?IZecU1kBL3Vm7&wA5$klQPVI0M7=#PYrv9rOX4+WQK3q0Yt(6Q7t2kGy)+>O4yO^p-`smn&f^<<YR?{jdC_;<TEEtugRwi{ZcEJm&QAMh7T}iMi!eO{b>WFky5+=K~qF?}*pl$=oq*XX10UZ9hS1Gii_o9{9S3O|@F|iXDi&(&b3AUD$K!orqQsB`|jq)!FwVdDIazie!YiUSGy($A1F^S$tL@<zu=ybc*9Ol|p6mJ(nbwr`Hq6p7N+nechZ)Qod`lTomfr&N=+%0QOfzvU6)cNh?$Wp%P*467$DZAZ`D?&!}T;Ty>iVq@74U3RL_o+ALjZ_t}&Lc{gNR?8DxlrpA@?G<HaIyy_WE~$LWtbQs^r+Wk>1%{2HiyHB?aLQm*CjpnbK9@zy1I%)&`C~+UO1#$E>?yK7b5IOhHJe0T^2;#VjtMr(Q#d_sRjbqv!40frF5Q`&zp99`qG&r%n^E|Q!-?FfB+3E5y9Sb18nY|{2(`A3nx#L#K-Aww)ATBFL~p_mZW#`JMtr7Hai0};QLr_Mmc@oCDz@`Q{<3<LBeqinBYVrTcJsSVi~7`!m6eVMqP?!6%-4B6G`0fJz3BeY(+&?DQbmlyq6~kR0tq2H3SxD5a4AXj0M%y9_Z5x2_FVcFfa(J$MW$}>2$1VqAo|Vw2TR*(lQf@g&?w2ERbh2C_W#Xshw)M;#k1&hh`CMbqQAD=r9MA$HC+v@_0O+>Y%QIhhkq{c=B9059s4669fntu&ED#FdqyErotEngqeUoI{|?{9}tXGHx(5i3X0FNx&iIxvl|dh!i0TTstM#_Hd6=$sx)TpRj+Fz;HsdC3JQw4V5vOV!q&}lT@l-i-OGN~s;mSy?R7xmI&hIth&WdnmlZ8YL`)NVadAPXjJ0y9lPZ~*B$)T9NWhoCDB#wfM3E>9C@@i=R?lQTmx!^5O`J}R0Fa1akp=`z(oPJPVq$`^u+;1A`iHCDz#n8vrN5R;iTxZYoD<4~zQ>UAi*U~PV2trSNT<UnCzLs#eDBSE?)`W|fzIDNxuxuHo-`~tU^k+P<&cP$I%jB;qM~4E(eXk>(@;n?>OhblR8$Ey0s;uGO@X`AjR?cY1i=BZ6CsSnlo5KoZ@R(|6AGkAr-ZU6)A!`#`Y^x(2^2sq5HT^~>+6No1t20OLY8Sw=@s_=%2sAGCIVcfTusGPXnYmOuN~x;4qfH3-Si4{sOHz9qyi?In-1rSkljCj{hnc;-OO`d6=h5m`JeOiv-2_ugfmx|-R{}7yCx%=29J(hOO_Iho1>J}{o%(<CPw<~&fN6z!?^IdF~3j7*xRt3F2C3Q(IaC@Crd~<!s+rE%Jz=W;fwAPRy59U3IZX-$Cr~QmDHP^CCA9y%MVZAYsc)?RT-+q*+7wjnE#pdir?R)FKWrAT2c2aX{Snu!KM8pWM`pjLmDdVEsGep%(Sz{$|4g}GK?MBJx1yd4-L*mygT~r7h^-0^t~a2?2gXZ9NB&TWS{i^#rT*_=@h=#2ax*oh>@j3$L=;xo(+Ajlpi>M6}%VO_x{kiM(KDq^9kpi3+ba#Mg7E%RMU2>;p-VAeElsagbmyR6)-+8htT=u*3H;S<J~l)s+C<JL(LgoqtoNU{vRN1{-@95GoH}-DfP=XK)YeUf)4+U*<Lr|q|U7U-$KW-dafU0fR>-X>+kwL7@&8Dm7hWBU=@G1iNU!0q_5yJXc>J_0Yfng-7<5tIGs_w-fTiwO;M<$ZfG+yK04k4Xgju67Ga#t<kRF5CY7_Bn!q&lUF&KTs<kqXdlstEhP5A!Yb6*HksnLmPx&(LkIFEA>|i%$YLK4I2xm(w+ws%L&5{NO#@+Pilm5;=X<IC#QcmbPDCiaq5B|^~afk2e(0~BG87X8ak&-95G(d$6)$G-6mVLJ~8T*^cP?k@p%ZE7Q&$u*${<C!Hk-c5gbWWMEv0+2m8al#twx~b}ANyo(Mqj&XAESCfEY)K6i*8fjB{v{|czEE*&Q#L*5_gXc!Swmz(Tc{$@>z+oh=-M+{&Os{<JN9Dd?Y(Y=pG&#TRk)|Fjiv|OdGMcQ;jSpm;Iw#kW0(|NXM_@sewR~H?D{xZES=R>TdR{>Ru-ad&iuRWtRm3!GdFeohBGm&IAL=!s3qQ^Nut`ma3vTD$7P3+tf9Xi*VDzMj&zbap76i2os7?kDEuA8cFvs9rtz=@y>QW-$@wxAxo!}TQxC6B%(T9KoEHB+FgvZ7eWeO%K04@oeh%?KIifGUAt@cuGu%DWs!|(DH@j!AP_hPhzRKA!A1zo!#420=<7Y18RUi3D-scjUT8xiwv&T{0DAplH^(nGW-W&Lon~jlJuFsKz+mcUV<kwZN1iO5%CxcKW+$H7Y~BiTB{>b*Wt<WpX#dSkwb)dX%ucBf1=6H5^=T~sz#jnV1MJh-doD7KL)Kk<*E&hAi^LR>m}<rq+5|SYiMvR+s8MKBB@#$DI9Twp9yk-;yp#;*CeH1&u}rxBD(a%z_ll~DwPpZa7e)E6i!oOrb-Ii0YV%0zksc3YF;-MNJyFG+$9W=dY(@s^7#Mi+6l%&6&l2%<jo8;+_q_#(ur}Y7Ts9D<td*ly4)$l8(fsT*o}yq;HbzYoRXZIM6kDpj>l!O&O%$bDWp!&Trlygq=3`f?kyJAx*5)#gO4DJGy?W3n_OE_6HtO|KR=BB2UoTYUYK6uwB6l%eU>aa7pg0yVrz&bE%Yy!U^X$isZ9j@{Q(a9IgwE4@Q@BYRfQD(favV@OBE7FMYe;rCWSujwrpracp=HN@@9*d;j&^Cy(orpp<>1hCHZ&}lYNKll6jEiHWfI#2>u#|c!D;&Y>3e&B6*tFje$1K1p76DQ)Mbo2r~CVp&%5XIlycIaE2nh++|paJjt!Smr;HIHb1;_C=+7?=PVv_cWjk;)L&QiagOek3cQd+b**#L86T&FJn?{E5HT5{#;mbHXc6=DAgw!#6K<hD=!RQkC_J2Z;@_))XWk+WUrN5r-(|Jb7;OogY3mdllC`n2GNy&^Wo@>o$slbPmqkJkmPWk-FFr75|q%cZ{f0F)d=7;e$i*G{yrx8fA$T;rYk~-za?x;$m(NQe9A*)OcHYk0f(NMT8CG*?cvgJdB@?WIwksZE2kMKp%S@bFhmGeC+`MGvkDi-SrJ5rxAI(44(oBn%jDWznOkv?`9r&Fhrws+GE<&c>t!^b|-m(TPk>~8Paz2DI+=(DCgJUo7!k~)o1zW!#|@D(sq^M6$I*UZlfapV5BWH_sXNWCc-It~{E2ph5w#%Mw#0awdXCARxOQa4rAqQ-FFLaVgnTgKQ{@kQCQYI9Po#b97;bT%*-Rb#7YY7j2NHq>sYrZ85DrOYZmI*H|ON=~X(k9S+6s@kz&sMb`~maD~FuWANU?aFMTCdyJG&P_7avo5m|qo&8xEj$LRN|m*$WHF4Qp*-qE)x#)H<1#fvVP;`wS2wi^@oprNqR?vIlRQ<T@G?(`893G^qh@F>j~6PIwd%8$E0t)YfXx6Et~{%9WnX10Tl*|2#B8xFvu5j?yh&y0DF{igMsOHYhI$s4i850tifm{jl1nAQWYx|kw4oY;Q7P4;P61d^gbEu%raU3D{;7fD^;y+Toy^q`0PKp@2+pdNGI0<z8rafRk7GY;{6!u68FnvV$5T4zE+i#K$7B6To*f_T8hc9V+2|jZ6aZ@)i~tS;6KN_30wao^^dd$hl%WYd%J<LPJl*4@(_v4q?qV#&FY<TC-3{TmIT?J>5p=sl|K|w@A{L2kB#lNBC5r!hk4BG?Mc@-UbW<03+An{8WLri`C2^lbz!8Bg5t(yFk2vt>*n<r&>5EImhR4s?Kp$3OWiHZMm^G=)Enpgt4-IPq#9>$_>V)U24sdKR9~hqoj0>i639#9OW^|x&N(p2raexwkeuoDql>QG;GVF&ldP75lWFh<^oijenhe;hG=N7TcCfbWl;1*fcVwOsS1SA%!gzU7jRF-04Fqj4jd~`mhN>j0H-#!+RBD)uBu>h+qEL4_RHR1(4AYd*QVL)Qsb~kbs2@F%cc;2E&Y6r<_9I7?;PTffig&_m`Zx|(Ich?w=4`MOfEimtg_Mek-Y=*ws+~9*)6f1zfijUHz9Na4FiGea{K#DA)5S#c4VN-LX)Tvrjpmi43T3TwARntT(#i}S32$H%2QLl-r==lPL#aIN(<+Eq1c)|k1Q9$!!v|R&<7F%iRAAaSz+NnvQn}^9s!$bLQAe8jAD41@aYMmkLUl4QYqJyw&g(`wG2<7k8=bt)@`bb$Clj|wz&f}v@jZKUzHZwewXNnP|RvsGDWpcp^IIHGjEm-ru2Nk1m5B8(;QMso2aaES4>3GM#+I!wlc{=JTcqRKH3#K(yRSVQwdms#|07d+v_(WFw?E5&*#KOX2>X*~Or)a38b}Gi20RR910OLRa93B)2Bm#Lro@P<L*atL1N>a*=gw#MS9#K&pBN=HBQGkE|5Qqo{lLP>$VG0M;cGV!2DZs>W*~NK<COV_2NIv(nX6C@CT6f3ICw!fb{~eb`?@lTXpeitg|Cxm5qRCNGA~+Q5FpVgo+L&VxBt+32iO+IzHQR7rv>%|8j|=iSl=fIH8K}Ss*YgYqp7&bk2L}bB$cML+xy;IVu}tl$PB;-0`f}#=1`&DAXW<tgC_<jB_75)5g)Hk=FZ@L2_TKe~9V2QYw03NpSEni%2sBdySUpu6wd13OIkY-z+e}dON=Zz~<EsTxP$yksw#{V2z3gp{W5S5bKD<3jl7OT~efGNQfc91{<lLq*F%o_P`Pq->tt_q(J=+aHc?io&I;j(>jt<@afv~Bse#yjSXuf0=X9@I@@j`=4P~aXf8R>`$`&-mCir+e(>wVU&D8?ZR(A-T+zO`=SHa7Js+K{5w>^;(y-wDTrqa1-(WhjxReg=0_zNVS5QnO~kInNoB8&G<7DGyujF-IsjPVT$He*oKHFRK8sQrpLE6TbxoXA4!rd{fv9y4Q{_=Jo@{eG>i|qe4(QNHNT*ehCqK8GzD9Vl4OOJN+%K&dQ#elOo9ED?JX7Z7-Ug&6JdiSVDP`pq7CFe@SV}2oya-wwnBTxVuGEK;tk5SlO>{_<jOqRC7w};8?7zmQih1!%{0lSOEhB__zOjttqYF=_T7JOke8s{w_duv!v2>z>+|NFRc5Pba2AZ0lfWzX4<<_iA+63Su}tyJl9S%cE&p&6A;cp6(Xq5j4#q=*|`#%hy7(q>7(`3z68sT+G85wY6A^e<_NcnHG}D3acp6FH+Fr%tAxm;3Ts40anNwUK}R1TRbO(Jgf+8J?!;kL4rK?ZRCQqkG$Y4;9_t8<W6Qh3X=aMqB;BYY#RhTcv2V(R+*w&MTlX+B&M(*KqK7rl1_wIi@+KS$nGXx%T!nj!p$8&6LXScpUqb7;^ACHv^6wOw-#hAE*15n}SzW38Cny3^-EaxDOfnpq#Kj%H@=g+ZB@9D}7Z6rdrCv<HWB(zrCY;<(dlCd-2CvrX<irOig^8un^N!!&QYRZ36B86dySU=CQ<XG6SfLeiqb$ny4cv61^7E6M-WscVF42%yf)6PA=ZIf#2orqkdRVJW4`WM2Aprb$XDA7bIy|VWr5&K%&SArxw-nC!Ka$o5f(#r3N=Z3d5It_b<hJI)d@KgqIfZ##Pm+0Vjt+TVmlZ6o$q-ONE^-55bR4*%#6<y7#rHvBjdp;&8mh(e%$3H@52|lnL!)c;E|y<g4W&-54FC}n=S~4OC!S~Arevu=h5C+dvTeld9iYNx+u%Q&R9jW{(X6Dj_wNga3n%QjaMYwi40T{$VuuH68*As9wLY;Rs?607)l=hR<oP2tUo9UW`W7L@5U3D8dE&`NPC$$vhdQoP=x2vu^*TQ8%f^H2BG5LMZLnR}2FtI5sl}1QUK9X#BUvjNfG(H-n!{Hvb4NVdniuJvEP@pfw;52^=4RUgKTFd899;#iagI$EoDKT7<Kz@{8fw%6%2fiJ-caZAsX(LiV!`u9atF$MkS;QyJhNb%zFg^&CcmVEBrOVeXJ{TIJ&DTr^OFpIM3OXkEoUup8KUN1SPmN(QvPhBIuBuvWv|f`)CSIE%K<A0GbjX?gWx^WCMsZbNw}hsM;vr0^syzgh-Xi`k!g$CYET6@sD*05!u5b^ut_PYSY^$N!7WtaYd6o7$S{WIjVW%B2%WsV(=57`M~`{K<n>(@6l!?1`a52n5-}!1>#Z!MXvDOqzYWbal&axAc|K}k;w#)s9m!NKR%&7vTtVn^s?bi(yf23@{2QE@54B<%Jq9(@{H%LwPyT9er{LRzq84I}*-Pzdp%uN7L%gPO$dnc|vbv4P<y9}43c6Y6avV8hl<#7CZ!hhkUj-!8pJUC&V`Ib?++Z4TlF007!5?B#hUR!34ckwFoc9E{4Air!#PUl~fRRB4X{@V+T=3P=7#DbCNm{m9CSfJp)Ng{tMqGZOc(C>%VRmyx3?_Sl9PsB@$FE|BC-8i#45`^Kg@!YkwO>oG<?crin|pXbsTi)aJN7U*%5B|hL`Ehhp01g&s=3-5!p10eGtYfjg)6{B&ZvfnYgzxYxP~2t#LJ`N>iF|I4u%^nfh82ZE9IDUZ8hrWaSdI~uH`k$u_1leK}YR7C79}btYHDINGo*<1uVrBp?95um2X3(nLaMphkk@lvZq{<1)6?LCD1nU9H2keW3i%#--eXh8RKWZ>jW${N!L{*rk1_PrWTONPQuMMe>*WXjilRu?UZS4z>6{GLn$*Ot-6%M-_X#7S4ls6w}Ll`e#8a@JmZj1E3C4g_>8j@S}Uj5^eE|F1(K&C$|yMs>=Q51+mMw&ii4cCCn{YElT8V*ggI`_m;hCaegG~sYt+XuT(H7zI;|rN%!`z`edgr1aav8w6=nsDyN#KE*GrvEA`aIOSaH-UBbZj^Y@ETbL^t>M1@|)m$@@9>;5<@#KNX)|T<Atk33)RhZ%1VIP$xD95}y7aDB8+n5!`O3?6#xSg(G?Cw0^2Veg5~nQIKjbr1u=W#i*-i5diE#Ochc0B0NSmSTC0uoy8B%##dUI0Ef^}(i9k7nyPL_6XA(UNLTUKMFY4;@>7aNXe=NOCs^WrcA?GFnRn7B^?Ty#F1Vd^p(VqXkr~4sP@epy%IHGze*79BVWL354MBJR6v454pmwj!P6v*4wnb6n*%s|EjAr$Tjj7b|LER<pv*!+&gN3)%q<I3$?h>WKARu>P;kv6TO)%|=4kOFyFG)c&=vFJo*S9@QZqQchmr%}&5150YS{lWmUSaB9FVI^yN!4a`DGW}h_R1dS0B3$+#C3IR<2Rsg<<@1Bm^GGKOqn)ZTg67V2o|Z?dhX<xKQAJe+(+$tB0AXX*%kJe>EzjjbGtsoEJIp*?ljU#2Djx*<G+;ARzQ|M{6w}Li7GnQNQf*ztkjLFI_5uY%_G-#oIUGzU4zL{qqf0FFFN==1Q_`Q4`A|(@E?lPLM9YjuA{lepB=EnIK4-7xb_XG8y7$5+~9-@xJnYkx&?ajX7mlZbYF?fLM6g3dHV6#RX+Hbkz${{j7oNpDVWdeEOBN}+nvh*ab(uH;z5)M@a?RPF|CB_u$r`u`Gx!>$=8~B9<(XUPd~MVD0L^DTjA+WpMXR#J~vBPGpBE2i2jYtCId-8pT!YC8A|sJc6o=CJ>VgRG-o){1wZi53e)0W8C*;zJnB}+5{3&CT-j<ND4Chach!Huh9oqnjG>=tt*sub4{~fz-1}><M>y8r-r}3}hDiSPbD&>$hW`vryLTZIGwm-*#x{ysSKEPU7NA7&kUX{cqgj6TafM4Rv`WL=HlZn8ydpEJog}a%;xDwUkxQ_wC2f9d&XmeIfh@kVzGicytnAak(nF#)&PoJokavyKQQ@n;g!T_~k%l5I!f`|^mWMrCtR{&_;W9enRw0y1oy_a0h2q^tA_D^nGExYYKqsAz$eic<7Kd>o!mpCVIQ^(r6Io8pB)*<<UZt^G-bu3T3|yN`4g*A@rZt)+dIJQwSOa?5jYI`JFFU^XatBZqzf1-D3M|4SLxj}T1bqiQnYgN!eJrxHnE`Y|`kgTkwG6rc|Kzu^yYO;9fvV1^AmF$;-5#dIaxyU^_qRzIZ!IED@vh^v*@mJ?+t4G|kTKRS=PD0wxL_7o(W*bXZ6R#j`s1S_j;#o&jSdLA#7zC1_1QO-q?Z{MqHeri-NB(Zef~H(#SPyG&prD)QE#Iy^bkAeGdZQ#pb6MkdqDH`LU-g+NdxWij>N8GFqh<U?^__K5_#IcWHhj4u7l3ib5bkVg)n(rFLF^wlL+sMPaL&-o6Si!HntUNLho<sJYE)Ndrw#=msR2$asDc};zJ>AA1hF$-uui;y~bOIyWDc*Uy4+;K|f<}WjRk+mUEBAwX>z7x*DOvCGyXfU<v3sHsXqJG5GoSh$Z2kWIm&M1nr`tYGq(Q!>0~|1AK)XeR|>pvq5V}l3<}+xw%1<A@`U$#hgx661+seE^5U+NoT2LMUO<RpJCTT*?TTy#qm+HCJi?X)Vx$*ZML3r7WZDod_f~b!X6-M_y^>uS#9+&kgECdd!n`4NCpge5}zwR4fP>#^ClrYm9jQce&pr<k%oAbwodXU6o_`K@M1?WpqR9xV%ICH*%JX?J|XdhFG%|dlRGYwP?KG#bh{MRx%+AxPc3ETkb~?+s}&$>sT`><NYB@8gK3%o>an79C|x!6Uxtbz-x~1%s9w*YnKEq)I_L2ZqXjLD;ITP$gJje(K)&bD&aPdoYB<J#Dmn_&txEi>+s_mYpMr-BKBOS#9!rj;N9BS%y*0q6m*0(s#s-_(?H@~dvI|W7FXT>n&>KQ(OA9}^=!6Bx_M6lauUCQA-D{!Q+90^mOxqN!)jj@h2%+M2ZyWWC6c<_R;zDNyW4KVgIOGC#emXAMDZTV_84|p?rpx*(zll=QIKbNwTIH>i;H~i~h*rg<yqoC^$j5-vO!!;SWQJXe<1bSOy-KJs$K7m|hH&VxXQkh2?!1h*b(EmnRDE~8Ari(xRmjltetZK2CMY1o8JeqV)2Fiahu)_WeVOJaUZp*2pf2oA=%8b*weyF8RA2V!mT%Pj2C01cfYsi7JlK0o8NvmqaEOs9E!%Smxj%-zcTV<(*;ME{N>Ijusvnw8cj|j?_qIBS5gUiI|0mia*y5ETEn({tpamo+Zq!R${F1!*zqXj_j7GA=R8Y!+OA(AMPlmMnvR}B$eT{p+GiSn{V!8y>5`cO&sub0L=w2cNOtPh)yCK77(T62A7X&bA5(aH%w1xkAu+V^=wpdVFkx?is;80V`{_>Ekp?BJ`76@jOs95wM+aNa>nEhA;EUh-uQp*YGNC+!}viU9*CqJO8lOk@*$@oOC2R8)WLW&8L1Z-g-u1LQplk0p4)5FbQrz^$Kkd);uiO?A~6wpnQ#Xmd+sAkvIHB@%y>DQ#;S^+R#Js#y7I7IteJcns7-pO1o1D#J*McD2&w63~6pZS5YlF=|uV?YpA{mXq5%)>xY4gF7OP?xk(MT9ia%~&)W5{B)wB(367a2smr_EobU(R_E;xwY%G6!sA!EVDTFwZKr9tVT_K3qkr0L?kRKlu8A${T`TqbkEveD@*kIAH-Oi1%&z+8y6u}GbIod=Mcr|<qhBo6m-Ff<N|dB*C;=5{2&TFArSm%X#p;14)<w(K9MvDUCj*16;A@y!@e<;X5kEJ=<Cs0G@doYrD5Bdq7;STpqsWBa$w)z6CsnhOU!9*wX#M;{q5X^&^_9%FB_wll)KIxIQvdtttp3X5)>tNSNNu10EN3WfvQhGIGjhK@}>-*WiIHU2`2B9IVvKzx6OM?;RoP2fKHHT&#p<>2I@M;2FhGT!mhheJ`6~wf0lAa2nP`ZMFh&qu~xrzb#~;!7z}Bs+cKp|F;-~xDH>5%w6oR1Hkn&xO-6B-ltFI0>-Ltd$*-r|P-sl)x+ZcGVVl~EF>h{5#K`{;>i0<|1!~#z2!VoJbdvaT&)U{R+0$8<t5QJn8d>)Y+>Wl9&-fyOm<9d?7eABAJ?><@$+dCz+NI8>xtIzZB?&CgKl=e`ir<%yXz!`c4a4SI&@~}YEs5>t<+X*%IU%nA%p2415|6&<D4#gxgw!{Q+|u5Y++k&G7%UXvjs^_Uoh>ug9p^cbG@aa*TxSPR2$}sk4-Wt6%a$c6d`;CNSxQc*d`3vL@JLcngYuvg{`pFg5?(8gGTY>j!)eei>dENLhb)y!UI3!jM~^Dnl5la`Ti4RltTa{zpvQZWzX&Xo<q%ZUGCUEIhFBUE(rkk(s1^7Bi_xMBp`!x=ZRF7;ISE~Sk^U$rtI0-ug{Xhqx;Z3bSr<fmml-dX<8JVqs$QP@%)$>V?J`g~B19SK3rk-Ybf-z<BN{wieqTRfqN4Tk!k5i^jd*YQ4Z;Z9Z{75+JvAzQ**W15GUbp*3&D!rDA9E+6Q;TWmqgt`JSfR+Nyidg7UFNSZQI6$z~y8eQlXqtbo)&lOXEu^eJ4j-mGKhCqD`s8dDtzP$V-2qb5%Mp6U98WAj`6c*&gh9YpuU4@jbyoC_DYC$xE#@Py1WKWa|Zl-mPMJLQrdF6<w726OAW;WUG+)e^uO`ksww9hP$B909gBRmCgo-*t|dQ)e$5ZlN9!3GKjO=t{GqeJC7Uqi*@v83gIyZLHOL#M|EF~+XFWojL5&r(nb{Cvi6*=7Ma_YOUp<QA%BJ;o;UqGcaO97rOu!p=f4+Bc??_k1vb=GgNgI`+qyR(=Qh`?R()O{GS>f1hEzVZIoy_5Izg%?VODOZiL($zpec$z3aXJtnUY|9;|syREA%V$(BdRX4pBP@J(HK$K-kgX&)K~lyLOb-*N_^y+$GtwlN@4hpRIUJh3W@I?OZ>rUJ=jc@Rb&W6{d}`ES7Q~4n5IDLD@{prL8wC0jM`?(In-`JQ2W)rBe$|EyAZ`X@-9vmzd-6<-gFo<I5gJ%|bndg{WfLzU{!199fqooLI+}8^go6950l1Y1+K|^T^S{a+kOQ;2v4Pj=4z|&DvqCSQZ>+A_Ry57V4!vI*?yqpkXscE?5jPjjmMj6|w1K{^c;ufA7a#nC8nEWIp9g8)8~%<}}WR0s&4Ftv!iq320Cw+Nz&6lS#wS*T={nH3W>56h;<I(1?zfH&q3x+H~2&GKCoCx&!moR6|8{>u=rCd{regY2+nq-uS~exQfFd)uYVz1l#jzbs-WRF$YA343h_6NaTJx@>e`$=Jf#J-{kgQ?)QQvh+Z(ZAg{wdf)Jj_i{UQJjUW@TjTa$VO46eWj;?*M%S*qUL7}pVH1v6Bi_2DwnAfkc+w1=`^rqv`tE3J{+~g6ZHnWtC+>2xa%xhnUQq|4XsF?!5Mw<=Ar$0`+3^XoWn;9ovmh(|zo%wPfCq2>5Be6tSfKUW_Hd1&ORWG4v8~jy=?c}h}1b-fT@r||w%|51~I3<DLMX;6Du2w$0+I#aW)z-f8J@0dd#dY{sp%%_GcmQkOYIj8j^4t|%SF;qZ08EG0+(;$I&N&-paioSdJWgK>J5O`R%Wql!r?xmSd}`~!{%+bCmCnF-f~n-w*iBXZR&AT7t7oQK4A<yC!TrW)w?k{ki{-1>=fk<6Hh0q#k2sT=OSpcSK4e86k~qu3p|1Hku1VJRNQf48S2kEwyaNih`0Iw1MUrn`JW!>~#X`7GN}|Y8BFoQ<x67ClIaK#^aYxdSo}O~qC(UX*@eeFzDK#$t!4}GYR>4i)$gA_9G=OV%jAyB$%7k$|cvk&UY;{}7KUzd_6f8Z9bA>=F{2}`&L%EOoVxZ~jxLr_+int6uPiZD>E;$$fnm6n-<ZYFPKQ2_x%9fwL$)Ch?Bh4vnpp(yyesm^_x?SK*C>eo@vnROd0}vL!br05JHQbTxXBi^e0UxE{z@S<9WZ?xUMn8$+o2>5@NffRZ=feKP+~2Z~)7&;$k7@?Y+{q(fwsO=Zw>P%FyxY>PFCh7a`@>7+?|@gvi+pgd9$iOqNF<v~U1w`rqlQS(ZZN3@{_lfdedlW>ZdRr<+uBmBtQLAPw>tvT@%OZU9HP^Fa8fGNEW;R{b3a%|SFP8DIZ(?fr7D|2TF4vjQn}S{O8>xP4BR1*=gxILNg1?Xggv|MYRs0?!1==04PzO@#v$((Uhu|B<f{iD=Sy-pSSEd>-c^<JB>cx>oA!a&d?<jUs${jMJNf=lffHWhK75A%4WGi*s}L3Fdy1a&t*l*5o5Q8eOs+`eyz@IP4CA71d*ld9h><SCTOYD>5}qWNipZ#5`ASNQjWjp0)h>_kO%vt|yuGX_LTFDW%t+xN%t|VN#v}SNq9`e_LQ77t>IuK==f0PFop3D}tUZhJj!MHg=x4oAz$ZWW=_p88X#f^vITDnopga#Bsxij}>A;d2Nc2JU$+nBN3!~=Z1+xKVxjQ4EpY@uZqD0D(1a{)Ux;P!sLbD>@YzOA*<dvO`tgn-dD)PvdL#5&hbiX>gMslt!!t}jxwh%>4BGYgL_h^~@=V5ef^o2Z|d=lNzkhsBqym>NiB{A=S_==4|wjUIF_HVgtTnJRY=6I+X5}!p&Y**7~VY}YbKzq)}R28BLczfuz+dvWRN4%<P^%e%G5&FU}TMY7X4U5|;%L0xVg*zUj-s0!D*RSNkCJz7<m0#DFPx@vWU@gaQc>+kEo9@Y6v!wGdm$ULsTZKT^x(d5uMJ?qDEK*?*R?YDm8M#R~H-raWK(vu=+-mdHGo_CYv*YhfrxNl!mrPKImlaxM=`mJEG)_MZs+*iYIn+8)DwbKb>C`LDKdRZ76SUG0<O4i3`OpeN!w(3F$y(D_=2O$!TfkgM&1j;#>cq+;DX;YKK!$ElFZDs3a0D=;Yat5#U1>4S{NpaE_n>+hL6F(9(wMn49&JjBN7YHaG__2_e6*M%YG>-nXJzUw##L?S{l9)~Jn$Fim96fn9W7A)EnwtEY8s0#{I$+<kjUGVcholQbHdM=Lu4$}NNGD-1%9|UDh>2<9*Pc0O9fd%(7S3jpiCcv;32(0x&@Vp3zILSkJmFGezv)Ca1=v4+x@Ze4TXeD7-c+-oFj(%U~@;9HKY@5K#nhp-!ofyK|>mrY=o*-)dlx1ryNbWo)ZX!>D%zdGCt~@TBSTY9PyM!fAHi6=_fU6&_*e4iG~$GE02TsQYV$=_O@wW@=LKZ)%GaV6uF0QSg0JOtbzTQzbreRmf0P^^%1&A7>VK`B#HJ9s3kvb-VI@$Cm>d9GeMJ7^6qpKE~RmRGT~Z+cgls`?eo>ic~spT{EC3xjXG=~v>pI-sCUS@7v1Xx+2SNDGQfH~3&kLymWLRnrw+Fll%Nfc9?tnBt}<f}O9^*pqLFvvB8SM*Wgn^A!2p5)&;T0bw5d4t3Av7K0oxidV=0-bnDb_T#)vGg_c;a>avEpQ;YBeS5}4F$k5c_t9f94-oIPiAat2k9H>7mbiA5;4Q2-?Hd5I9_Nt&vo7Iwp{UcOby5Xa)j8)3m(8^DhuzBPNXJ;A&Y7#ls0E01E8)ut9|jzhsp&muJR0kxi*;=&(p?L_!j-4SsvJxM9XYh#=qy$K619gEC#SWO-sKJt}n0NT`5D?6p(7sPTy-(LZPaS=8^?&Gn+5O&4dpEk5;<J*o;<QmWjL(K4oMDU@CN{}jp4wPAMLfMdE{KsF54&>?;O%^%pbj({d5VVrabG-)k>H}l=4Q!;$OL3s1<$i^lJ4Q(v=={IC_h=ZTY*_^4%BxHqdlmmNihMX$4ZBdgZ&U@gH;`mqTyCPGfGb1}P^0fg;P8WrsU{ITR(Dw<3>H9nlaGO1bb&=zy|u~&yN5V_&<Z!zEH+Ja@MNPJ%d>F}Z2Pw1f%5#ozY!yUVynSk0&QwLC9n9Y49JtNzC@qJ^xEsVN~<#+a$P~lEvzkjo%GxF$&xK3a{YnSX2m9&HDzI<GBAUhXF*Tl4oiFb{|*$L1KBlH^WKV8tshqH23Dw0Q!BRN@`a9)(y4%p@SuPz>Vn*HO=gGA_2e6c%cl@l0u1Vi<LT@Jzt2Nrgl15nfQ}7ZV?#ih;HtK){h6;eH-zNDlkd>5_4ONdKne#uPyB`PSu1LAPd0ns7DW~;h-*HR-V6>fHa7)GMuJ#{Y+JGGn0(qi_J0RCtl%$kb*yfdO_em4xYnFg=e;$2p+pF~wk3?{etP}Cj7$x2X!gmeH)Jfr@6BEHWJXv#&gLRr^$t}F`BFf{1c`XHu&A;D7#!E&R;8cI!6kdN`TPPc59<~vTiokcSY$bNXYIM)AqlEJTh&uOdR|tK#aN^Lu)EQ0U6R2=N)B!X07(d{_Vrj-&ht`TFHL18BoyR@ixL$9(0z?>WWfDSiF7NGhpwFkvcZ}=!%ImsjTb>s%m0cSf;i=_^AKI0_Ib_!3vUOEx4#>|k_xU8wr|cYg4Ve<0<J_V6J(Gc<Wfk_B;e$?I9JA^0o5e@Vk;U3(SVtvL16IaC>l`pA&^Lis#ykH#;q^JNN^FkG<MuoE04&&9*00Bsix{V0zxL#R^zFg8+U&q1jpRY;+J8?UxlTgI~KHPjd82<`b*P^6*8EL87YEDt^kh;S;WsSo_N-+{+o8g6?`h`?+H@iUAh8~=M#>gHzSN8XSb9&^C$m_t`aA@WQ1C?@WFl@$l*Xrg#b@&H%gV-Y5RqbxS;JW5{w;G+}3YrpSjcahOxiqd*lA9HUp6a+H)=%+e`YU73fGRiL8a{{wS6IY#;<`7*B11J<|a<eHC(GiGev#RuNAqIxq*wha}kMFEmn;-e2`ah71)>EpQ-`3K_B=vs`wLqbJMwW)~4dXSEDDKOxj>1I^S{Bu5J}GnLe2rT$*qkcN=0t1%5u5z3fs>sr$8BvsSv{l(%vMlbC-V@T9(g~f55Bg5`&z84G_@NGhPp~fnk<#vO@TF5b(Su&&@9l9$Yb<5fu9xlF<Lz4!PXGD>#+t@DpA=ivAm|9%!TLy{9brbm<$^>m4g{BbO0++v2-H1FJTz4EM6w0pt+1*ssgu)qZP7S=Byl@9&Uq-O;Q{c~uu}7WKL`kg>0dAwOuu3JS4987+UtaeBQb9TxFPZFgjO%JXlQ>^N<K!Hu5hw-Wb-qtH@0WsZ@IB63zh4uSrnID~;blcIB|XK17RTXJYF`8@?3cgk3ok{*P}l$(?l$Ct4CZg~M$+2mtPY=|<vxfk^x~XIHi5e($iIA&C~4BQv1tWQN$rNn^WkQ!3~d-&><)E0sbc8;jw{e%POvF4Z4Sg!ljk?>-h>6;YFWbXezl7i)CYi7-#mkxzZqRDpHjf|B&o3x+1;Ac-p{8pPL4z9e%1jq0=<)1DE&-LJchZOv++uY(QD}PoV3;iHDhY9V7OexZ-F{%i^`KjR+xv=SGPU$sILt(kC4Lv0tlDTk4!<US2Sml&S--JYr=Ue!j=XqFsy#a(yMxx84ri1lVjBcrLQNLa^(@Q!20BvVnXTTlkwC0cf7F@skIArOsL~T1>G0xHHn{f%V2l47hzK2SL}a(Kc;%KxI(h}Q#c~;!<j2AfaMI)!}KY=)y9Z`1tVB?FuDT@h8`4Z@(PUTrKyrnm;k!#^SxN}CjR7x(}GPgm=@E+EzEu@8SN9laP}O=sr!J`h2Bk!XbrE;@VbzmJ|Sp7w5jsh-kqhQ+u-Z~>d1#rDRf0UA0!5I#|=8jdaW?8x@p--{Ku+`rHh3weTM{Oa2)%UsgNFGrJ7p;$43rv6WZTFAJx*UCnT+Yo-XteFWw0YAZu54IfDX?iF_@^1W9KO%A?`{X?U?Hor-p`F}dg2^s)3gABgan%%CKm#8}sGa^U(RKCGL^B4h&w#=|+1t-TTZQ?>?FXV$TH?vF%J)97L|W);{8>-l2M;Ud|))A*@q7s@)TmYIbR{)2>r#m857@jxuh$xO@>bg0AxBlzuu!Uor<VWdrw(5C=bhR0yHfuJrri<L1)?3M>ZpazsQTGxRnq7w$Tnkndem~H1L6oo&UrShKmT7$`(^7j|2+~$-A+mlEH>0I6>!ZAssVe$BKSrFq&BYB!~*d}8djT_}3fj(Xh%y7o6!W9e5Jwftf0TJ|^tJDS+PCR@R0_tfym%Xa*?@j9&C3s8(ZzbDt&A;t?w`qH&R)?atGxmU_7&M{=<N$)0ipP=jNh%@Dgiwv!hQx<dim-(}xj3+~dr1diD?>DG$>&e(>2fHoV%>zkRIDlaU`;$up2M1=sFass88vT@Z?>9zradYb!1Nz|2xfl(7_yN4JetkrukqbUCJ@>9OcBLqkB#Orq`53ei_{Q3{@dJEt;T(;iRz6z)T_AzU_v2tVZkYwCcN>dX9iO0w9l*#Fsn~pqS=sofQQM1S`1_-w@iiY9d|CEXO5T+&QTY1<2!{NuI`D99?8Aj+CJ=6f*X9BM_C|{s*>f>kVc3@lfNHeAC6vCCjNoFQO1!TOSm^g$%te=6QDIYyQ3Aib93?19Fk6uY$3#vFbY9IJgbY$%$uWcI5^_g;)$HreQCf;TEfLFiJmH%nq--<FTW204Eu5AsPOzOK}DE2))bHZU0e46FXwNX8E$KSb?K;dWt>S!`kF<}fZ`rPoG&zpS?UWRZG<xmkd4%nwT;+xuXQoZyV4%tG+mEnTJ7QHFR8U~Gtl$nwhS2kS!Rr*$vS?FjG9x}Qc0z8NUyP3%#z}RC2?q8%2CN!Y0b8ugco}n%Y5|%&|JoWxfXcqaLr2t_?K(<riU9bLdrF?zmQOIBfC-QWea3p(aVGrLS-u0TX^)Mww<qZQW{h=WDPiQ0fL8tWWiISc?W&)@f0ZB&rIQn-(G=BhIc-Qa<P9JI*PZq<(abJ=PBOGyHO~AYO(PN%;J#6;kN*(O*)`EXziz(g9^1JUdAW#R3rUNCx!--vE2<M=>s-lhYYTj%wF=Zy)>Dgq-V|+qJO~Aya+lBxbq#BKTr`_@4$%>J#rb{jG3_sp<i?pVY$+G3tohPN{fpenD+7yXNDEB-mJm*+`r^*t%~iqbH~j)J5Y0n%}vP0%YKm=Yw^Idn{W*AGOl_s$N)bOkWn=7i}iuYV2~het^9$OTdroJ!PqU1Wt<p8-eTE`m(7z!8*rLv4#VM-2gm|HHJTl9ZD%sQUHCfQhHWe&(hW~(2=QAz&@#9umj8NbDA!XVlzqm%FDG!Gsg^|5bs4CtwNt^M)m%rNBAd}+WmPP-By7Phg>{$J#_d&1kA%z<4~_oRZ1h?qLquNFsNuJs(H#Duorc*SmO}A`j=Bk42Cq8bw~Y|X%qRLJ^vHlTRw>pr=*2!mWGUG%jz=kUcXUvZ&W0SSZhO}N|5=!?&9RyIp^nkUdAk;cA>4UX#^~BB$zoVbOon>rKdr8#7@i5w(5f$zCZ3D^@UHiIR4#K(I=%X@DT3Iu0!C#X{gNb#N(bsMQ!-`k0lMLBPqG_F?vMVAi=MUpl`?7POwiLP_*0bKa9oV8)({XuKq4SSXnX{#=K67QY&?G(AMKx<zdIi`O5P@pm9Vqmku2~X3sU#t3IURJy8)Euuv7!KuID@Y=!V!OFmE}i^HX?>Dfd7@2QA?8J;>muZGn#Th?<!}V-y3fvP3UTVvXsfCg*o=h$9%>>o8{-JK^l0RnV0_>qiXJdGYVjt}NE6e{;DR8LS%sF^xiMf@zW#C2L#}@m&7$pv7rW{=JR~>@GWfMDf8+M;I7NQ>a4Q@kX_6jT&O{<>4cW^f82<de-hRFfW9`d_KjpE%fq>T}RuezD1#&zh2XiDs(Rq7Y+Mu+fRS4GGkDcY$pU^bbVEhMEIP-gKe{qzb|gTW;O*od~m<k$l!XF;<=GHETAz<R%29}CmsH+{o1_sMIwm>7STa^F;>`)b|a|)djqOww!{gs#%ShaK1L+%rw<o~(Vo6(?@O)z6j%MfgApzQIEQy@13(Q0c@T{y@2#)zHXQYX8hPH8mW+ypI^g_OJYHUD+C+&Qtm10VqDgs>Z%<ddQ|<v*r$hbvxtO!qwtq{zB|j{q9g+RFf(6lW&&d`VkwVHt+e;XDHQ@WSaQ+CYyYmtKVWX%?R2||KqLA9)^8-jV@?LhoV|4ZyxJHyHPs>+Wfxk&wDGcpJy`|C4IxE3k2P97F-f?0k8VN2mS@ZD~kA^@-WLi<KtQZv*4Adk614qw5;SItqKr<6ce)~(vPL>3YD$ux|QX0pHZ*)Mm1H2uHcr?jeow{k(66ZY1$?}6`3QFRgP+3^n5{gN~e4++4Oluy(#a1bo+IlMWdJeZdm9Ltc$+_BvDy!7gh-Q<N6T2GL?<^>ARgW^GdJteCYM7`W^S^HjSEBKIl0<zqzI)QwqeM{L0a)nsH6zVRIrCXg_RSGMM~eBHwR7Un(LUO7g5+@hyj~2D85MY6r74d=P1K8EB`lF>aQk5y2#JBtsz6zzF@!=R(fe!HYsFn*|D%tT{AqxI@~Xnkj6!w-;wHBtJDK1mgT_85v@NJB1d?4<v%G7c_Uziu^_>~Z(iI!;pZV~>%Y3D}gULSR`i(DLGx5_Q{QBr%yDB%r=$mSfVji$I^vP5BbjA&YzJhT*tP`wk!*giS{*_Y1X;gUFX2IM;Rnmg0_iGTSy=CRlaS&~>4#IU2j)YWIhk;$?uJgJL`vlher--vjFVOgPt+Ib4#gufE?#isxeB*n?lNDw`M0=YEt!{<q-_&oZ7|1=3emuGP_bPbw1G7PXOSPs=thZ*R2d$g%0BV2%z<+{Y>G`KSh60dY7=PmUt<FLbCOX~iR}s2CS+JkR)I9`wfu=SaHB!_w6q^V8^PwN#A*a?nx-An)T6^InR3^&0R<Mhy<H<vS?f()j1E@aYWuNqr2Kcf6#<*p3o2^qYhP$^r&$iC<XEh86swWCX7fP5rmAO!=PYwPX)rI;W^;b-A3o>>!6^<mJ51KaLQn3d6#3X=e&!gTMcUq5ed;t%7Ux-^jlS$#x2;Vjvb=nchnWz1PBFKRu2nCrIk7!~>J3-dQTl1+yFpE6DoI;n(S$1nEbrP~*S(k=X!tE>C=_69t%SjFH>?tsf2MgS0p~R5fBq3~2P}P!^BZ_QxX0yBsAn^$-&&#p6NpJC!EIA+S>5zfmMp5**w-6Vjz!0q=klpIfW{#xWkj-#&S9aBNTg6~#+%|0l9&exKGf0{?Q&|G43c|%l7`CCL%~*u)UkTz+y9c6S0k!vbu>z*)S~S;^mk1(KPYM((#HH&PlFBhpLfZ7La_1#X<v`_prR;{?yD7aG_HRc9;kby0#gRgxZ(J-Zsaiex7Zt@>zEFAc%%pP=w=yOGb@FUKZkk+@v;ux4Y-IAE9ra;vb08bi0VG|Q$`FN;3bQ1^@SvgWfR_fnC|sN+#fpNZUfeD8u?cf=+3D}ZQAsL`d^a{V11ke+dZR#Ai0JY!j$*xDE5gd>QhNE`x=F9oq%VzqAc?P$kut7h96}JGo1aMK49_#XrEB=egP;50<c3=9h2Y8^1iZGfpM+R;)OqZg`^Z+?F<;xnH*2mmyBVYkeuWK3;+y6G2vVyu7RYz%x25-CV?-8s|DQ>diaY-g!EIyjS>&&U7qG?8C^9cJ?dP^=(E-d|(+9FWGDywTBf0;}{8V^ZV&RlgB9Vs&=$nKT>%mqB2R+m8)zON{us4R+?{zlo!Cou0ls-MfIg@i?eJxbz+xcG#Ut@+C2t)juiHc4@E+i}A3>B<&hucdgMJsq)v@&gH-4wY+HfPP4E%(7VVQ8Gn9y(@1Y;2`ZXOm)-^Q}BsS<V4pOK%ofHs)b5lCVfQ7eGxSX*lMbt@b5hoTjn&PFl&2qHAx-OO7?EKtL#kGXDjg`G0GS>lT=Rf(EIXF(*&kQFP&-{2bt&DY&pPVoETpkpqK7L^4HbP!?|<Rrq%P6v4|oWxKVriv100?4?osMa3(XWs+p1ZS1GIHxff7(-1MsS(rqlR~t{TMpt=nU#9$^)k&Gov8K4Kb4AX!lSUybZX_>qU$LHI(M&6{H($jtonLGCX4VK>)0_IcvV@t#l8Ok)NK7+QUtdl`z?8u8_)07z;hY1&ec-90u*>FDRYSd$54PKj;R`=0R5N6<-I9upaJEBS_`ohv5)FnI5?x@_bsFQk7;+IlMa5q=eC{^8k(QDNPJ0Qm@Zg3La$ysm=tjpRN-qY!R`k_=yzER0YIq*W!KB=760e}A@X9R!4_DgZFMAwGB5GHq{r~}lneq_9WfSEhB(O&Th6e>O1o{6S)}?@#?<T3ANFHCRwE_32B!>#fu~zJhjs-8XXUq5b0)4kSVbEfor#sGh`qn6cBXeJ|l<NRBMo0@0cFh^lUhwzL?x$L-kD3pe`VEZdIiZY>H#F5++qd$OT|F`LLmDqxlHtD}%TC9((b#@;O{k0nv5Fu)q_%soTdc0RL9hp58HE`il>t@tD$SKv)r*f-{SVn8)o4b4a}c7ZUOWh)W<xE;tG3K<2C7JTcqFC^kKkJ}oD*n7=4x$Zw^{rk_l3S>;8x{s4i*v#IjUt}j&?jV5P`L)vSct~MhmWA?N;S{-G=%z(7_jubhOPMe}uVY25Kio9R5V%8uBNZ_KhwSwfg_G&K=XTN-B1awk)Hw#-+oBoe%X3a@rrp{^9b>Zi^3q7LsAP5IVbv-IAlAir_7R<u>X?u9YbAEGSi)uk8sGx1-7H#&mNc1Z-HZKL@$sx#Rre;~?qlEXyMG@7ip5(?uFsB$dz9{&VVa{!h`3>-i*?_~1n}K@G6xzJ`yoErcKZ^c0qjma6LE)-I)!nfTS7c28|c)wc1I6h|0zpyVL5LvOa{<KA*Y^Q7boNJYI^)~b?K&=w=F^=zgeD1b}O;s0rq!dOMb4rOj%E4$EB>H{2=;iXKn!-heudQ;5we8r~U>-gOyT?MFKWAZ7997K`r2b2GuAW>c<wM({OMBe%Cnen0-@b5xwV8G}B{3NqMN<7%l?)d*({>vWHRNx3GXpN>5=RUGAkAq(yC?GRj27d`;UMikBMEB`dS%nMbM~2Gm#Pv_@QV`mml)oEvNh4K;!if5nI>|vmfM!BC7)}X-c=_wSDliyJ1VIcrxy@g@MnDCa$iwG>?-!<M5K><S;wq(4C`}}n!Zip$CNG&XYw+Ty+r91zq*)AGp@i&*O!gB-SoCcO-F1Roz*ahW7IvpkSZ<mhW5_+B$FIbE%tBZweT&mLJ_2YcuU=+iH&KpwUe<XpW;SmSjpEuM0nw@TMJ6-4(;(-+ELH|S^yS%kNn46Q4R$=a^cqWuj<swLj3pHOf&}~KMOH<0I5qeGHMI<=b+@sX*vRhySwP-t0yAYv`)Mc})#^_rL6Fa450g1@@L~&NI?qVU_jC>*6YHcEo|O{-Y*>`u1|?{^A+A9P$^-x|*;u-Ag-o@8q9r4G`P(is+(=5?EyBJVOlnQW1<Lo8oxU?AC67SJXooSqX=J(^?aXLhf#>b+H?Id}8V8-Uyaf`aip1KucHu$Kb_DsUYJ0l%RhgCa97X?Vd(?a+Z0@B;u!vCH+sK(a$s$AE8Oy))ZT;!fhgkJN=ovOdiXqU_9bN4VkSsgDOliF_9;sRA-I$q&$m2L{-cl<?aEXGF2wE%97SGpM)$Nl+C%v+CBN1{W>&0qJ5-nUTz2t%-!vWqGda*tp5HyzeM?^GoilFJdJWT?kpkap#>yuqwhpE{xT-Z8D2+5oN8h3}?^^X9=bl)L?t-rlb+jZxWJ>o)X9dwOkx(O7OG2=%uB*;eiKWcsf3Edbm2pyJ=a$dzEgBm@S2M-3`J6<VsVb}7i_Nb4-+N5HQNwcVP2pT;tJR?4vnn3dZVx~tq)<RD_3CSFMdrzrY0qkiuSJv>UF8z&V8c;l4c0MccMyO>9lpI>i0=D=E#P2JGi$7sc+T1@7lySzO|6DwkHzOw`ssp&bVMve5`1Vky7I{?vzWuEYJzSq?L?OnzW;Z{9kg7;D-Pu%v_5LJ|_W<Qo6_s`zXV3^U`@saO@dZ+PP_ES5e`_T3JY=lDj*j2rXpAMM{tVfmMGEi6%%51Cw_Z)PuS9b3O=<9bI~nK{FG>HfV-S|A<d!G#jwGHcm*IfEF1~)B=M@k^X@J?vgxy0gs7XZ-`XhJTRMUGepVpDAib%8(SD9`Yec`#a0(X4G1&ZRDSqn02Dx{^{mPD7R4r>UxuJc&sS$8#^SB4hYOJh|d)hz)VLG-SD)wHr_MbZ2kd-?Kq^dE9gf4|_)Vaqfkzhbtm*<TJ{+vcS=;my$qz#}Y9?Td}{{B9-Gr4y`xL7DWD!D}`_kXqyfKt9<XdFV=KE{_{wZ+MDxS4^>Zrj}%iYUl@&PGhZg@atIb{9=;reuhLk@0|kKN?fjZX)zjtu7%~mD&dKyfssv|r=!ig4abSz0iLL{k%xal8~?ztA`llRi&)wN3_EM7&)r$=MPxUoC|3)lWM;ei(l*twotIKd8)X?%1q;|GHCRX(r<DQ1)x1ryF3Fg%)cZnvWj%zHq%Uxl$YR4m;Ud%}Aa&a=OVCDuBUDx`ihHAis$1>6QO=A)mekplxit=&&Iu4F;(Z1-YDy#siZ7dxG7^4%a0(&2pBu@!`{PYYO<C=F2Bt{bqwR6MMl6KaFTXt~bFI~}bHMy^^>sGZzrilx6+YlwZN+z*h^|vTEryVFLhO^Kn%YsCOe>QxHCR9v5#nKO3}G53T#)Q>E&EuEm>0OLEY4e{bHc6?#9A%~oTlex(2N~ah<@QECux-vc{rRN(sMwM!)0}BgqeR__dv&^%R-mb&((mvJkeP&-}|1vt;WiDM{5v~zj207xe3rCxwG&4<nfXJua-8`Vt{nP(Z6OCZ2$t@Lqh^(<gh74mKj!^hpO?XgRc=ODqx6x9z-I2`ETebZP8|SYDcIrrp&wvE;zp;Vn>czULML{M%{6I%>&o&p_vs(d=kV=EpE-fVR3Uam`T(BqKVXqHg{}}RHZSOe_@8A_P3^zf?`oGQ<*+sAnGH{#x6Zm>u3kKg?+F76tD2Gq@xPLJ|fbp^weO_Uv?6{i6)FPz)kW>8BXRc0JxxWYiVCZeuV-^0=nj>xPU@@kA@8k>NJWhC6GHFR#c_8Wp3G<XJ1}b5)D(}iCzq0J#uHPyY;LppdG(BYsk6V&#$L#yo_cQ^cJ^;dNnZJx-yzqV+`hVK3<6UicN)VnX+!m;zJqnL-B5ty_y%<yeodV)Nv_;u2wO<82;>C4UkC&4N0j0nA~KHI~8ezekO8lwin7-1BzuQ-etA_+_*0`tqUuHS1s=auU0fx@SB>I@gXjY;2}M<8hpPND>5R|oT7RtCIQ`)cT+E}Tf?ks^eES?r?YK81NMtpz<?-54c=3Mo!=dS@w}M<>~cvCSJZ17k?Be$TR{3BEM)}-l0n(+@5)r!>p1HaP`Zrw<w4EK+GPU9DLu?dudgm40yjC!5x)C~ON%k>_1P=j6=@8?Jc&!}d3aauFC@X7B6+EZoN6yggRiENR)C;h5VT`eIS<R|^|GpBc(yogARm%Tc(y!HnW}N_Omea<Ij*h`q)(h!xFBNUI~<HyV`rfT(dVc2b0T4Zi(?FwNpiqgu>NmojP3@1jtnZmLe?coLYTWVYoc9Gmd|>r?c6i>T}fn_o^4cXs*t%YNm_*BcKhNYL0Ah;apX*;NU*VMXi(&EPLZ!bOX!)6+f_#E%QGOWa&fuqD$KVu;%&znl2%4XS~?mJ`SR-&L=s>o;N$^Ky&jf{Mm_0rTQebN+RyWlAXnGr@DV@qWNdvJQr(26jC@=TIZZoAA?ZP7kw@G{2HJrk#iiYywoB(JB0j1j2yG}%V(KueYg5W$153|==5|jl31~+;Oll-kxJRFcfB8L_fr5`8Wh+8W`~h_+JzbPc5>*5p>L4|i3>j%mhIQYXsy#X}q5fKwt2n&?u%$W4c-Y@^J8LTL^&4%e#}3C2S}lT-_linUZ|&e4b*W@%X=3QPL=d_F4Y}mfG4X%g#cV{m*=fU<z8%sRnSor-%<d$c<sZ=rGd8Ng&&>rn`xm13G@a>F<Pa^hmj@9dW;E3@S4#<dQXbNY?s1Hkn6RUI*wDrFK7ksnNr-_a###zP9UbqZOTyIhp+gW6s8e5L?$rrrm+MdVCl2e4%Ppcdg%E4KNKKzBT|z%sg3inqM-b6=E^>q?K%c%X{hQC(K3#W6cfhy6G<Z6!09Os~_@{6{YiQvX)e#|Fgu$9?t4x{B{#h+r)mb(Ey$K1L=nQ)R*}JBSjQ#EoEj^|Z!`85b_6Fy_ndv@xm`aklEG%#%67m>mb;rYI%0Eb}xJq7}JCEjnp)~LBg>YSjj12y5vs*s$Vj;x@`hQOI|GRMCh~n%p+8fGf^y}VW>8{&8e>VXqsnw9E?Ebk{<gA6?FdhI1;KETWeGc;MDQ+GE@NSc+{P@i>6}Z|J4L3f4?VCiK8lKU9-O!y{@(FUpvaM*PiBDFF--8*z^P%MdvME1(E(uh=?n|sy%(o`kITw94z~8K`E$A~214~e07eo%aUQlQm$9T{B6nwEg{~S+XH^2mQt;qO#Tqz+n`Ps%J%p}8bvrOz&EAyqWCxP|25B(iqdzATTz+}{ok<!r#LRVfsZW8Tk!g&j%gXbxy(Q%eVZm(s^){={-R~<+>M(WwWXqe!01@l=9uZXrA`hYtrz@It2hUg^JM0#uYC=aHvv$2SKpoN?L4^2rDlaE)4m%I142#0W4^k_lJJr(^@$AksdkDlx)pJqxS1IJonr1MkP-_k)>CrsF~3YY($)g0qAP9q^B-%J%WMReFQzyti9uEo%V6@7&>%gmP3D((X)T&nkO<!IgCNwlIWDnIR!2GzA8!Q0#8_1{~#_az3T1X<tJX3}_TYV79;&7w0IPUTV)dZ-KS@0W{`A1>Vb!Ub4a8lH$cpN~KPNcn33G@c7g>g<Ma*L25yb^H`0K+?AjdXq`i>Dao4PTOek0J0nhhs&_tCyy5w-6bvVTy0Dl9KdtsvG_G-cP7B<x&wO%GyM~%KPtqe{5NCIzUvrmDQvU8W1r9KzR9Kb^i1Ao;MHL#G!%5^V;$p286oAX+wmI*ZI`Kz2ZOuWp*outb1%<wAjcoNzF3aw2gYdvxdFMW%02xpNI7A|gEoF7aDpKPn{RzDxzw4AN4zG3&5lqyS<c!VqBAzj6XX$&E5-RhqG9U*<dqt$fsiK;7b?VoYBDBQ{+RU9qRE_b`YGwdJKWMyK(WlMWc3ZE$@ZLn2bUxYxmTJW`>Cx$G0T@IL>~(5RjK<q4C&XbP62KAy7l7NE!_#xiKb4ZNb^S#RWxtI<o7*0aCy09G+adf7MRlx7EQ?{7J~ZUnL{?-IIw<%QXrn5!1-LUBxl>W%9LF!=>DI;`s(1#u;0!kx*K>}$N~t4jVGxNknto4=X829LQ5^``8WdHEpnlCL-gi5x=X!#hi^cnihJqfAT+?4EJ7D!kYPaw?V~Nk%XGU<-L!uA{huw5b;eOIM@IH2gOz^(R#adb5sX!BM~@32h(Hc}ZKrK#$YGkx?6hQ4%oJv62r-~s4ShPU*Upo>-)*}<iGUW~=B~ZLR%Qo2GLa{*ayHLZNk21?SdnB-ND|RfzgI^fpakncQXbil<vXW7)_jxI-87OR5K=vnyL+CPQkZQ;8x7!-eaFz{5W{BU%&+4Pz+A`B?=)x45A+;EH)g*>;5ti4J}(~dtl=!07U~uo8pRAhV|Uol#1vImbo!PFH|C|$Xf0|6$2I^)sUE`lz3_P)0dphq61p5QgBdU9x0I&J;9LPBmAT}Pc<dYa-0z`G8iB^81}AG33_fp_pe-jwTC`7yyp|?_e=|W-e26g*L<-eUG}IO+a}R}MDS!g&9m3S(!UDz!i*dF^&N;6$UQX;-VmnRFMZ?o8Qg(BP8Mz_<<p?v2EJ{5p5ao=3qlb$^oQDXGD#<E{9FUZ~7tle)tu-cKlS?UGi1W9b9rdqWE-$y&xWf}<oFISShu3Q2ml+0RieFU$CCj!xeyOMn&@#ff)(q-XRuWhU?qqE95pWcIH8qm_6dMmDOG)j><hVirvzbPnk&Hzi{?}EK1Q&+WFOb+~sl6jls*C=@OGf0EW!E+=(qbr)D)RE~FI1CAc!k7K`-hNEl4+6)$)qoiTqRN_^<jadheU+BHuRqHh|UiYH<d4F5%B^{IgJ(<i?j5RK@M?IBFcO)v3pkw<?8_nuauNo1rj0W?PF;l3u@3v`WU|8EQG!I07W3OGcE#WGC(mEb^TGq>TKKPPcQ|E^|K-CR;=AUoD9F6$r9o_4%lTWqy{01E<ffvle!<Iw6PxCQYJhx42W_I5a{d#`5@Ra)r?S+?6pd<V{l_ei^VaN6M1Vr>#3I8-0eLYYCse}Nm*aPfQh#gy;J)<eH%483w2Bo>yyyl&H3Dv{c6+Q3FhNDamYH*_eq#{A#HFnYfChg_|#04V29F(UBXO;XcF)+uvYT02`_8aCE)D8>eM1g97QpvJwcN77!T}oKa<C|xQq-POCB+9Q;VOZLW}|Xi7yIRc2!%+Val_yf}suc`_X}JyclLchcQIB+j_|u-iuF`y;G+ERDmG4X!0OV@EW8qvwe0{!kSm9sryB%AXwLNA(o0O3?D+D=i)SFKqcLY=Sft2rEO-D=QcpPCb{>6E8{@W>@!2OVe>Lxme+xR53){#9nuUv)lmRv96UyQvMxU+hRu-(=|e?`mSG-x1r=eHUW2@zC^uJfsrYuMPYti0^sb%&a@tGFS7oTh(tu>w)M{2MYnb>00!#FCyNDk9Sh*=eGTK;)&Hr9{k1M{S!8Y4)Fxj(Gktwoo9QX;yAwYf#k$(Q>;1^?tGx-eNnG$bK0%Ej%1%;?oiOX_5)Yt`!{LApE*CFndFfHM`^U=VxRbzBRsjegguAF4BYsje+3)N4Ph=s-3TTB`96ozFDMV5&fI<1VU)^kQc=v*@31*PMdp(6>M?4ja$2WPxUa<z0Fvfq^dW|cUA$^RULA(2E34T6@r65}8k<X;y2y$+t}b`uHy$C!<H{NHoHQ^x<qOgYBJPXCysHWUZ28wa!kOBTz{q=5i&58n5z6{P<x>4B;Es+lp|tNt%)U=mDv3#0v4g`aek|3%Tsf9Aq2`|CPg<I^M!1SrmpcX=c!IF2vkv~)}Y`SfEaz*^lpDm3B2i$Fp;8=c^+7_gqF!;PUZq(w#)GlpqDO{IAiD^L(oUB(J9nDVA3i+4Wd0$r#l0~3X)?yRn$V(Nll##}8H=eUsLi1GrLc@99YN;T&VFlE0SZ9mxZ_7PYHp(Rq5hcQFa=e7~-&D4k)tVt?0LeWEq&8vwc!bKa6DIuwq{2(uzz80OGDGUkt>)SGcj;e>r^#oiSu9>e{bT=e`_sGo^woM07t0#5PB>e1c^GW&FB}xx}Hcb51#OEp<okZ@;O7HO~A|O*mmM$O^la>7-954&66iAh+1pKn2v6X+QOr0x=$h8%WFY#D;;d&W*uy{jY_%ioHN=!6`62-t?gwukPi1-Y+wz>HLpjALOXh&8LuS9WXTcxVPmaIZJF*EljDi{#=2Da5yC7ovq;B9LHK--O0WARuGiie0%f&Iu(mT}rbZ4;4kxl+H^?`l$Xp~f(74nKVxdf2l8t%%QX2^ioxdHRX%rEcubd3vzeDY9gKgr}&~Oszu=<D%v$0|Z#|4+_AAB|a3H8c!Xr{*%pRmtb(=R&-yX&D&|35#8F`{uA)NJ(t6G)^M`#M3ib}*+0rT0ha$q69$mHALpzq(FC8C+%QndUxI0RoCEp6=C^@63mRviRuc0MwykM&Yas;fzCAHcL5iT%2?*h!rLe;m7PQ>ySxsxZA`#LFF^+P}aDur%iRb$EATR(?B^asnsqLOuCJUglLh#uyFDCr4oKTlzyRpQ(MT)ES4LX5cdW6DE@q}R-!Z&%k^8A5lO}c*?0^quiMbgIdawf#df2Uc%*OHV31tSAv8H69SLrM9=+RmBr(DrZ`Z)k}e{L^5h1N0Hh1Dl8o7E#|Uydp-ui09;yXa*29qy%t|(PXZ@^bUyqn+eS@z<2v{oNJnVZvepx|3ZUWk-jj@PWd^~bcS?{zjnlVL;``}EG3l86e_<M$JG@tsOSDPo6#fFWCzqB+KYwDutqjrhdUextD#_v6_yS92)vRQhXWye!VS!*#;HgqJS*Cy8$lU7cUhMLb^zZw)w`9kcuM1rtUHF}v8sNB%4>_GM3SM>ZE>A}J?d_AdiT5=&&gnLBH(4x2;JrzKOip=X}f<5Q6Ft>A5S7FD`pT-?c|?xo~^2QVo$H7M+$)#XFkWAiw_#C*%WvYOgPb6a4iRSbk@~o03nD>ky)?r5f&&Mxzi5|e8}b*H_UYJ9JqBh1#fY$v{AcMW#jL~FnTHI_7;VT)>=G79d+f+u6>+OQo%~P+*fSA^@;ip0KxftqD(PxCrK;c8xlJzq;b^Dv-0RzJg!K&`2*vma1Z(5JP!QdAs^U<`v#@@u@?_uK^S$=vw;CHUDX}AByKv;0JAj(cd|KJSqmLM_L}nl{s=g+{TTrn%R!<CPQ`Hr!1hFW4Mu?ZN-BrkwGAeuAbJla*CZ7}b4R5Ms68aLz?kP}aQufI#wbe~ff{rdU7Gq%Q4)taM*TD6h>_D@fjsH=lay&{`~}Ru>{jk%ghM8`7%rRU0iU^?cEHQd!!WPTw~b)kOqtK6VS<gAU=)T6vqgLuIA#>gsr*5L(fKG|pol4GJ^q(vY39jNBbv6-@a^b5kqGy=FU0xfzF!>Kmh6Hp+GfANq(KdH?4Dn-x1`@6Q&?o69a{-7PA;*%nd}CsQ16MYx77+%a9-ua?zR-cB9XnAC?b`k$@oQLkcWeBWS!fD>b3hdQ3`-5jyc;x%xijxp=^%Y;VqfD@!x1K+ToYVv4_7JT~}d=npL8oy=jE=mvNryUVGSw&9vX5{<%?~v5GDliCd}%iAWGO%e~>+bDattfjBZ{?bQZ}rqZC~55XEX80mVyW+bmcF%nKn<${!Xxh%GpYMPS(C3$~MN6_s8R67GN&FmQB)`Wbnu4SMK%chfWz$hAD$t*R@;ycx{Guyq`siaRc$9z)Q%ek1w&jA;d>!W~_HVYejNq%@Te^0m9>T87ev{{i#dH|i^N{V?*Wj%|f6eJmFf%^W`C`u<n<<~6kQX_RuY1_~}D!4W-D@ridk$VMj-Q$iXd~%t>GwF<NkSlwTYqLW<CBje)7eva%K|V@M&XF=|fP61fe-<`5C{E~8%&hZOl5<`cOHaH6cN1fw!!NB&M^<di&O%Y2oE{Tbk|DlHvMmz5(RnMp#wY0|B1<dB0UGhJ!nF3_TQF4&*<~9^$C%;Vzo-pvGunG>jA~-S=o<lv!tWRj9l$zx-%nb{rG`9jGA3xO_=&j0IXy#`H$i(V!;5yp<YsGaB)6|Xn$6(<KS&D-yh(w+^iac<hcb}Oo_MpI0(IGwP})-p%0(xeGF4I`u&#4^p`IYBOXyc+PwnBIJqJFANJ}6=F6$M^{iHV?FYky8ZU$VRQD?b8#BIu2fV>DTHuLjUxjPUjCyEr+5Cu9VigpjQ(r~gN6S*TvdcgGdp8;p$2jC#-EgdUkSXb;$gi!71$u{9KOW7}hY~t1Tap<pZ_@44BK5r9New*SOX9pxii2k+jfF)Z^T@g^(?2kw`klxY4miUFTyri|5Hyo2E2brJ?G9Y7u2(jG81SDWORH+kSnj~i)6|jifi9GnoWMM)AaD#yp;0uC<u?ki<9siEIh*f0Ugb#+dbK4ErGH*2tAuEyD#a;=-(;o!Qw*Y7kYZ9b1a;4_3w}$fM#|`EX`-<$<ccX+$iX=pwT{Cl(3Hs(WlM??mvfzj{#dXA0Bq#TMx|5T_Im0m3*jveJq+ElG2ZTg)PIDN>9800|pvq`fL?5stinwM$US%oEoWa-Sj6Ih#wYe~>*f5=NkI|coi8C~@El1Dq-RMKsPw+{_b0s+YRxtuvxO14qkV!ROU3*KgqFO<BTMV2xVW|yWlfM2-w}IMaCt?TRwGhFM2KLY+GE=~o0}W<=-^Q}0)DH&)&oQ1z<r#ut&U=#i2W(#(E-cEvWL*Sw_bB`CI>IwO_|{q2X$-9+CLtAe0vVGJbW<6fWe3kQ+vi~9x~8A1^`RrHet=cry1!k<nAs5tq1HC#Bii_wDwr7@7wgIAD-n78VKHhJ_E?=d+5MylVbMFqHC6m`X<Qn=F-5-iVT}vQlk9AFInl71V$sl@5Uuq9g$ZllW~G_<JDx{hzZvylNolBokyofc{>J$o$G-{yXiYBPTlUpX1@gK(CA}nJO{KMcNLG4}^{Q*P`RLI}s5Er~l9e=cIzR5&q+fR}Ahwgm%gI1$td$%DO9wCwdt^|lNmZoEok`1l`?|B;M2;W}Ba3~-f@XqLS362n`B1g$>Wp<oYSvB8F|*I@!;rNpi?ZrSNHTaJ91!=V9A<Ma#Jh3=(AA05ysS{UCiC*4du3wpY&#|)3pOY+rosJR=3_xd23oxw{cwDJz(H`{<nQ_DRdu?$1jcJ#=4E0a(z#`Xc}aIO06fI&Z&(r@{5kP_Shk(p2N;AG_K}f4i%{eGMeuVrA|U(sYE(LP78_1yEVow>*95OlL*v*?y*2RRN%9eFg3=cf5DHSm;`#FTqNJ-6sfdnj1M*KCg`tH(|9t)`U@&~rP>g$%S>1*)rt*S;$b|_OZJ{VhQUFhGPp@2#8E5>lOoX_?^Erl^V?ZoIJ4Lu4Db0o6C9NaLVKu}7FOc2ZcK52%u78^eiP0dtQ5`4v<I~wYaa5Iwfxx3@LW)zK-okIHGs<tFg|yy+Eb9uHiXT5!HD3@%omCZ10gS%yhqOTE4{WrmDgnAhF^P(n4!j^uzl#baV)+m0aN)BwUJk$|PO6~xRWk!?T~*+n)pwh{Q(8}2ZU~9EOu8CVl=IRx2yL*K={5+<cR3CtRbG}-bub=}B~g2OTCsqG<DB(zxuiwVy$zIG+Km(e+F)RawZqz3!}{<_A<)`s$71p6-Fp6WnqR?7GGQnP;U1c|yH{J}f%wYt7cHw~g5c6bj8xTO@;1o@{1H*}G{~#yvV2$;j1hbj#R{9FEcKTc^pmr6bW-b!$Q@+{l3>I4p~yn9E30l6^EQ}nr(F9iN%;6FeI3Jc(y(LSw5crD1QZ#dI?z}hB*!v!;L8O3P9Lv}|3t<{z)sC^|63-w1ijRuPI&=_lpq`|I~)zkVs&~XONB<XLXhvQ^I^GRIdgefXkIj96QUI39%ZU3?0FgkwMUTN5*+}x2;d<>FSLAMTyVSOn&&=xMu5{mQ_2k_=#?PG;`q)vLbYs&j?e`=wnYL1t)&D0Ckvc4LESO$O?ozgPmrf({urU{^G+fn`EczKO^TtBjoGIwO=*J172TLX1k-cO-$Rtl|5$FA$@$%~gyXVGF?gXmB@kIoJlJUXoBFc;u1i*RzXD1BFOp#&M0)2jKWnfDAdxNKv0Enz?4GfBk*}ys(kWU2o)F|V|3?pP0BVGxN;H@4Mt(GFnHR|eeF;*EItze3R<aiv^L<>rJbbo5LuWHVXJYwC^Hi?$Hr~e!vRjAr2Vdh8_*Lx`?IB2;Rtgc_6xlKGN${TxY=n5?e#}D@skxtOZgoG>&->Byj>jLNA8+8JUF#=xAF+NAY1mtn3^mo!JP1W3NSU7G;>{FkFdlexmUNO1BJe~T%!3;xJg1N(0JvXDi-Ued34r&s%J4WK*;Y4k3Y2Y&U@Ya9kG1G~%PGuUrB*ous~*pI5Pfl(hI@pZuwNrxC5%jZ<DT7$+DYRN7_dZPc<Xm8)OTbA0N2VHF%str#sldQlz~Kq>sH2qLLM#Ywm=MK#_Y#x5-RuZJ95N_y}v{9`ru6kDzM<*shLN|;XRoWfR%4)P@m+?y^60f$xbxb(M%~JYHbg&O>)MO<Vd$o3l>7H#TY5G7GaopsFWy}+=>?_dI!NtM<tVj@h6gAZ<Q}L#jI1(E)KPpPi;Wn<>~pMyE(#+qP5J___@Eo67jgJF{)*NW<<@Ab*YQ^34G#cbMG$NGge*j{-mX@vDLGV*5IV|5W>oq*BnO95M?-<iZXQ)Q#GT`V*@*c6{q_1Pwl9*%G}yRn&DH{G{ym*L$a=}<MZ_Bd(VR!`YM#h+kit!94%!!>d$Uvw3)1HIGZBS%ghg5?5a02F$zWOGIE1jzZjm9r&S=M@$Wy8^wf&2&;b;xPE|QiRQ*tTsV|0!c`t`i{fICeub>xA)7RNJkouyAY6CP2TBS!Pub>xG1PMC2Sr5IOp`c*~jwDe~#G}GSkl{m9_II+<LmHSpyQP(rypSd$>}XbnM$_d)_|tV-pc+}7on&4Dw<SG;qEO-E6n#fZu#q4AEGUmj2jQ)30}ipzi2i1<p@x2^;Rr=^5vmL}n_kxVzbPIG<^gVId5z<vRmP?%?AYCH5i;HJ(!Pmqdy4Hvrw~=Wm@uV$!IuOkiL!T=5R@wgtth$Pe*bf6cVp_rd-T&usO@p~ynnp_4iYzYsCy@~Tzxw-{6LOa!l8cTEEbst^w?lnU3D562et!Ofd$gO`lvw(p9q}}-wkipaI>n>{0l00+Kg?@C9iS>l&<T7LF8utnIA$hmfn|y73ysg0;lZw!K2U8Oq7!`m>N49ic)Q6NMq^==(^cEEHT*iZZAl?Y_0<?_~i%BYq$%<rzp=f9VDpzyD`$A>k;x#t6+oi6`ie$VRkvYcs)JIQo;*8>>ta<K0qgXV6jrZ@;s2?JBLtYq<6`_YbAF6D|PJrM9cyldkp7nC8bIH%811ww%*`kjaT=xtxoNYdg1bBt$Hg`0h06^+7%~b?Y6)f01RLfr_^G5PWS_;^W=<hoF`7<O3XAfE^a@kPV0Cy|LVb3Fhj|6++&|#;7<U8?V|Yd3B@29u()O4zM&}Am091$*rqe0y5T5nUH`f9=&R0(?r>S=sIy>ut;lt?Q`G78W;YXrHUL^*gj{fpjMNrj#ai!i<<Q7CQfO`}l`<}(c0eR0gBxDy32MXz*5-M!g!U2xUhUt(J)2qCZGLW?o##|Ha2aP~Xb@SX5E?ThX|IuV3``xlK>2*i<YC@=)E}v0!o+z5RXqN0jME|(g4}myS4k~Xdc<A}>}xSJxsmBM9QL~z$ftbc=QzRHLyyf(rxu1#pBtOmEw@3n2#>gn_kN-qzp_xnLfE0H+znO63|W&|b2V5qk*@H>!$UJ0oEvrFm6@oA0k`GP1ZB2QDD+fh>P)h8hW*m`q;HSWp8p%{WAj?VvB<9g8G-@WtLmms%rb8<55^_%#epM(nk$Ihf=%{V`(kB>q!cU|IK)UnCqW&ArOi0Og9GVzB56ra@T~G;f;j>cEGc2)zdeh+ve{*NNzC_&RXO<vVn)fx-0^V`TsSrW`-O&ub_T(*Ra>)okKDkcf#dR)e)LzK^_0@V=JS_T?>?jDbk@a;VGI7pvAA(WiAWF=QiU(j$P~LKPwb3$fCN_LP}i}pGWK3__AUXR<FJEWjOD8n@UfqO*t=LXv_wI(FKH46?O_$sCw;r7aMo7ABVmsEQ3p@&(owVB;iv8$$o=;b{lvr5WTy@uPhO~wHuz9#C3v0mm2g4l7{uUL>XjF&cA$=E<frk6XV$qaa2})K>R#W}UGx{{IT7SDW9n7&5gvG_c&MtICWETN+`L&B(-SjIA`AU{-{FTXgDH3qgaVytzL{!@J}cnt4R`LS?2bfySgI22)I-%H_oy)YIctWD&_Us9<4HL43BggS5j@&rSC_{Q(;E)u8d*V>ye_UA#C0`{qItnEzF|BE0S3K{^sP{*ZEOAl<0tm3r;TRrU<>U3aiahu9>y{PV3NOo@?JAF+vOgy@W^#iz{LShlNdeFLa#Xr>kaAh)~?D~u{MOKX;_1UhbE+*59aSsvzvOVL7ZHOhlp;zo*3xwv&+)Qwoo~KYkbrd_+N%Ej-m}+1Y}klSyCM&rwx9*6igt}*ZzaaT7i%2t;#_cuELjlAoMeJNSu?tF}^cT29W29M5p@silC+LjjZ##!_g}<78$zrvYFuLl`lSyVImymzWZibKZ6l)tX9Unu8;26iSh-;z-$<PmY)X*m{uJ!=mCIg3;4`ezZ!a!V&_};6E($@U-;_*JlSlpKjm8SyG8J?yy4z}>?DFH+@69?B9AaydP8up1z++~(#@86f;qZ^sk)9B0-e6(@tj)t|A7f?cy09xuZxd$I|s3dXkr68a%{a<Jq(fO91UUGFhNpO>;Y$TJQpr4u?T|aB<F=0+Yur;Y^!)ry*68thJ<xXg%Q)OmxRDt9~)l5a+_e|LHnsuGM+D;;wxFhMWd5p-~Hyn(dhASK6qkm69>n+rD1Ndnfp_J@eiDm!g7(#tE>zcPiw@Y+98@K4yrv`SODiS-u+I9XI>C;$h3PXd-tTi@?~e(FKB0Pp9j<V$0n?TZX05Scr#X_o=;J6&2!w&JZ32z%1p7OIw$+69+MA@C7_9E!K{IQ$fW|q5})YAj7@E<^TC<_$(%_4#y*@lP3A6P&0>G=f|nsw`&Mrr@=fz_s$ZI~8^re`oE`?YRD`U5b<XBr`@Fa^i>js#Z)y<2JLpd9D1+3x7x%sxaC2XGBd|VJrZhgeuntX_PWbxvMK4#76CS4iv38y6#~t~yA1Pb0EuL#{1i|wy+U3WSS9TaoD#{yBEE4)?od$C?yuCfGxZnl6%E|-NRn41Nx;tuY9Nsa}Duc!&>}tQRNLNBG<ob^Tfg>0ZP_DekAkl7i+p0CXwki3M{M>o%`Rt7VCnvh+1T%ZmSLfu<kr(fvV0IYGjhk*_f_I}%h}NNIgztzA2TM$==v>1{?f)6_y&*t3NE`|U7ez9lxqkY*gaQwpuJy3-$~?0_fTQ$3sqDEsN1O8OMc-4o(e!%NOZK}L_H<oo)7HfB*{i>#_DC*F&D4|XuvuZIXa+=+N<9FH$~1FnUlXMe6(e`tf=#ec2fW~itiCa*WwFotEJ~UKsClwLrh!)vWp@ILDU^ez+R%PcY<87X2zE94rL}wZZr!^Rwzu)wR@na*EU;Wp13}IWJ>$4Ey~0A&h9b6W8S-OJK#|*|hogx_jG=<4?oFFZ!P5A(#cwq?$rMdkkjRRba=1RoM-qHT*D8v2?T+X1rQ#4mh4mvz)yOegJe8j-hyP~Ii+{}+U;w8hk(_|7Aee1Y<%2y2BzTd|iO7q<84vU{BYg*g<ZkAA`AXyfHoQ;y6VpKORY)$=pwx0;CrXtATmu;@kOSXbap8ql#W(*P-mkd|F}toQBJVrGxj!fBcqi(mWuPR#Dm3o!x1xB7LusA?xua~?0G~}A@M3v+`wt3f3j5(k$Ac5!PNcg`<-3)NTiTezefK3UfT@^|h?EX#F(YK;3}A3pcGO`kd@T5|NEJ?pMTZh=*q(15Rmyc$kxse?TRNT|@vUth_e8+K3Uyji(>)kax0&sQ&IDV4Wvz@FM&$;xE_QJ~Iu)Q&^K8em(|yl0g?v4Bk#n7eubdeNai}2<>+oOJ>aa)nkgvWH_kV4VCHeg_b4n?S5{r|w9hDz0tS@-~!qk%_Ux$>TL_PWaUO{{AKzpWvXs^VLN1Q;+|Ev|-9ufucSy~f&v^QXdO`YZAv}};HHWLrw*uV=@8a5L{LX+7aBFT=|_nJA8Qh4O#=1OjeC*7sw)KB5OR(e7*nFs=pC>v^i9zN%=MZiXQ$XWyiqrFA6*TvYyCB_@4zm%ylh&E3Rwt32+O@cp+i<w8w&^J%YZOW7#3E4cW94D<4qh6WBJg9^GP&fwASP<G9K?UilJr(ZNOssHGBoy-iis<(GTU1V+i#5bR$TNCp%}pM$+mii9Bl3uD_bR5S=9D+Fw})@EXmRu4g*wT<TX#Q8*zISzLl%N!xHxLQF&r^i+3I2#Bi;v8ni~pRh~`MZ-2LaBH375GlJE5pO5}@2R6tO8Kiy%ONqjh$m3#^4MFUxb(bPXl5li425UhQat>Bq@vx_~iYOX7`MPJaWks)5wf%C`Xg`qwzf3)K%Ow!3PDlwoA8dh_B`i2WNNA)yU2FzV^3(7jq&}dja`rBbA*bXv^-u_dY_AS@Di4$L8)x7R@Dl@=88e4MNe?l`C(8)h>$v0K*XX1hiifz8Sr?Q1U6sQ$0r)#_Eu@(qZY<)H-mrsZgB{?E`ZC}3)SB;drUHZ-{k!%YF%M72J#4D6rC~;OeyON7)n4Ypgc*6A1X_Z+Ggr)s7sbabsB2q1cOA}b}DPBd`kH;NkTg>JA1Cr^&@jk(SPSKydc@H<oOI&wl<<ljk_w!7YJiTtz&P2e**Ux7-NaAD~!ny5vacdz~FR12vF4AEKH-+N)98#_gWjFuO5%hCPXf|tBLYe1t=mDFN-B6)r`g@PlSl#EL4YWR^cHx(VcwYR%wj{Ac!TEVZkm2*ej*RY%fsZxOnRzsParC+Jq!|G(Mc>Epj<_bssLMkn5839?v?oLAF#LIhZ41fx8p?emTxi53zZ(o*O8vw{n)$&tp!~k=n2iAa@Xx0R8wU=)xEshKON2jY1_l%KDB+_&YIg7f5t^jcK8w`~BWVW*4CDdS6#=?R+zl@<b92Cxf)QO97~$XdvEFWdRoC8oQ`05?nyK+TMUaRHNs>}FDN~YsqtH-+;1bdR&;Zi_pU>w*XGV<y3Z0Hgd(H#-Hh5v@*=>~+l~CqlhC<W7NGN66&NFdnEamO>o=ZHAv>y>&){0H4V_}qWF-jlQZIydx)pJj^9#t!0oILy7cKqueAy=aDj=SmebbVTNe(VRYr>Zh05cDzhC~NxkicOS9=@{vSxABh6-ahXqPg1dJHoYyDD(3Z`{Rs>W+Ze~6(m?^u<WXjC*7)Mu4i736qaTg<sfC~}Ab>LT$9}mrVpP2Px&7@9N+Tq%P|+EXcv=TLg5_)inx7^}_yd$`oM<lWrO8c4tn!*=m1`cYuHBhWPn8*FUE3e({!z%HwW`>n7Im#=7goKi>P@|R^)G@y5>c&t6J1z$V^w8kox&aY|1lIuejGA_Fd`9zRyXSl^V@e_lr<sU>X^o?x2!%8HSU`}X4@yfxV6`!K1nMTVh(p~`sI_OwzWxlxYZkF$)>noUxisoE2h=JR>~7SB=50b6H>7!YrsPTG@`+`{;!%1d@NKM&FLcn(eO;x^yv|ikq68%mnS0=T5T}-o<2#UP1@x1NgN<q#hP;kF`yXN0Ib4pLnWf1#pQ*CT^L|m(KNXe4B1^7V_aC-+rm7j`vU}b&Hy5TS-Lj&pJ42)C^IQ%b+bw)lmhAw{w2=A^QSz<!*znxN)U*C#E&2}UL{*>P&7Icbzo_kbHbmm`;YVa|HP0ewAseQhr^$aJCcCrKbrTjX9{S3*CT`%r0=;f9$5W5i&<KIvnB_ERbLV$v*{p6^0m&6+giK~!Oio$>eVAhp7_Q;b8m02wJ%!Lujc$t<PMqI_yG^DxNxi9Dfes}1D8R<0qywkD!3h8@O?8GU2P$ZzO}P!k(mxBYi65OX02Kat9VH+eJ%qlGTM@ac7NpHR;#RaYO({pQlI4gd>hlTuDRh~h84fo00yIFb#EGly>0x|=C>vE_(zm8VCqrIVD>lSe|$~<8ZxCE#zKx~MoN>{ls^y%KTpr?W-?M@Rzk+`f15nv9yT^04RZuEme<O<ut{yxF-Vq8s*7rg&#Ecgqr74(g?e|(_x^ZI%!)+Pnp9KfFyjDyG23W<;Nv#|Sx@+y6pW0lv^c6c0swO`02m@95{d)@aYUR(QJnnzHu5o(DU9hHOgMQqAJlWG%N@QC`(-2R_=5vfO*Wp8GT$i@+Sh?2`MM*AU2W49Hq759+{*X}DK>fVxb3pe&NZ$rZVk-aA$KgY<VS=m=4aQ@SE%rx?5XarLI=~+s}NbS0Ytnqf{8@9NU4<B0+v5qfy^v`Isi;wMxnkHp;IWid6=?e!NFK?^jhg%Jv}ccKuB9BSdLN@JH|5eUGLlmA3Vi<f9Me29?O7fP+h3ig6K+|5#Zobv28e*XyKvX-a}!jVDtC8Z9mjU*r7Us)@|5<BI=Jb0Sswcio|xkw=yI5CtH&}bu$$Nu8kmXdgUBP+3M;EP%jqN$5KIXpd&4z5ob?dvdq<y!r6onmg;R@LRNEzW(&FelHpU+N|bQK@SqPlzQOWhN-wmCC9%zg+y_xau@b~cStYaJN#Mr%d#9eXA?PUgrNwwKU`DT2Rr<cmQ|`0!$^^!Xl4Rnd^EfMsfrsl3^~`@hg^FS}lsPLWn}?+eg-sQ%(Kehq*zY@(TKRm-Oz1V6XkP?!ArN5HX7OaJM5F^;A&TX({~`AYeRA7A>a{4yScr(aZR=_hc7FBDW0zsP4>)}$PuY%tCO6#u^>f{d6xvn3H7oL|?ymsP<<chP9)CoAKm#V-2JJ{F(P{+x*R|1uDaAQd>%3Q%h~<h+;#C^HsCIcIabMrowD^mGwPc4l%g*od9tJeDgDi1Ux1y=SMTI$8!?&oWWyei6YyEO?$TP&f9-E}l{W%i%FAvq4AAb5iq^=J2D(G9=8*h_E=6$y_ZZ~Ox_kRSX+9Jz@3?xDmqSPVC8kZ|vct*V2U;t1*qG8oIIkw$a83Yey;+Vl+tcM{o>n`}LeYnAh)+gi{<a=2>QVc0{au1pWgG)Yu6yy@Px`;15^a{`16KpYnc>Jh|pz}Yg$_4u<0m&>207?XfrCF>3wY}GqBW+KJeKHT7Mm>ck8R;ET1RTHtj2_0L@|VC43M_Lvnv*pk>|A0=foY;qy_5_lZs^vh0~Kf~d<ycdUjw=7^J=dftK;S$0M5VXV$Le1wAG!=e-Rud0IJQfm{OqYLxG|oD({)WV0f^Pv@ezfpH4SdHf9ao_%nx|-+7GM%Ss_s@mKv>c5RygeJ+2iih?hr@mt2*20(R?u&J17jjC$Q){u)y=r~0#RfWV$s3WP+JCR@yo%gOYH8jqdiUfZ@*`+Joa<D4Zj3AAph3&_`Ljl!29%>dLxq!Y9cyQwQA`4jcDy2!LwM;BV-=Z*dAY3X>>Fp`mJnuO%glFdacu?b}3p-bdRN^Dp0b2G#5~7BOEjN`6F%kcOjz=wpcRL)VZ+SFXMBJ_MwT(}S`G1rQ1=D&*;={{^mGC5w%x7}K3WWTmL;|aO#}DT0hpPVhnB6g)D~@wqDz=NLqLzS5gF766!OZwdb8<@%Xu~4mV@MZ1G4K!4^nv^nRZ5cx9e}6E2Vp6qFw%O*9K!H!z9w~Ww_~Xd!{g`qZjfhWO>w=Sv{U9r;knxC@<~=Xr>IbXNH~FIxZ)UEEhK|}uP8Dd#77yEo8W8vg6^5%fYmw-jGJf^FJEi{NS6VEF;iVq)CcP`xVp(6@l)$K15!fx{~p(IZUyzw+r)yjqS5g4L%d}@!?|@5{Y4$Td^iU0C>?<_8J`t7>>h{SFv@RfLw&y!)k=yM>Pciv9j>eHNYCoqug!L;WfDZA-}f&~UEmi>G<_gIY&kWeWSkc}I7qYBY;tPGMxvmR6qAo#a{oyEjo{G?i4(!EE=zbkHRfcP=HT6S<`hj#j2_Pt7_I_l?n2tsc#hvcEdDv~bC|7zb5weZjF?;d2mwVewh`6rE|1-gUs566cgFyLpu6=GgD2SaSFsA215Kh&-m46<kT{4xi*D2~oDxcM0lh}m2Js=ddzae)$lHBheZSX2l5u~)_AJ%y0}6_x;F*Aj`|sjOD^;Wg>!-ferue2}*e#LHpThBdc$RgW*}Go2y=#JHErn9>{cHO@j#{HfT2-1CFz~@(ha3iA_=>e5-8LMFhQ<L*va&R1G=YLcv9wdFhX(f8$61sHYa_XtzGL0Znl}d`jAoX2Vm#<hKc03uBgw~8{eV26<$9+fs&h|F2pNC+=?^vHEC*4)jS@Z+@_Ea?1Su4Zc0G35i1Gu-gc=A2&dp%8-8qs6JZaq$JEj3gFw8)o7}JD^X|sHwCkbc=MRlwM#F`Gee=HW~rc*DX6R2Oe1<n3jv0<T<r&csco00D1Yo|k<wKyGJzn=*&;&#h|@hiv9f5b0DO@Q|;dH!a8=gBC=l&RL45@Uw`@l(GrG=r=pmyAx~`+`7qWC#+9X(x>ANbxKNNOU=<t9UZFK9`vh7XjY^An3Tg#@+NGJQyPw9vW0+$JMSW7D@`fVmmV|5nL4q6!}m%8YN&QA0FaSe<YR<n$B@qmC6mvYe7PIK?Z=J2zqT=oB{{e4AN=2F^J>jl&6A`9AA}H@YQ#YW&?Fj!Uv34C3?go89Z3L7hIXzA;>6?d%DBx(1*5n3j%ONs5E=BUfK552tq&dW;^M-pI~DLHmct}p~h$N(PQRV@4^$=(PkixiEuH?j0s)t8DDC<zZ!b)Y~k72Fz_$NyWv0R^yp+@EH|rVyliD;ZNmhm4%0q_m<a6u^7GOWwU}2>YQ>oA!EjxzRJa&%XniP=<;49ohzzrT&=_pJVQZd>?V8<&@fQI+<+hmLanz4L14lo4t!t)U?Nb9C$bbiIL!oS2rduQeq5gA;GIan6aUsnl5Mao5XGlp<m6l<5Jvm@a72zsut+=@uJ6*o=VD1Gcy8`<8{l$<E%2D5Z{mC8Q1L!mDWius6d0DKK2G@rK^}TE1%GozUaCPK4UTMuuxD+({-k@s;ev~JwU`?t}8yegqPc$^Dfa>YCiE;=b)we>bPJ;XHaLyL77uA2JwfK2)v23PMseDy5&Ww-^C%70X^Bfx(@izjVgzM48AHXLEvtQv^)>j0E+JlY=8wxv_i=_1!hW{(`e*;f|L%b(^iH<p4IX^CEkMLK-wm+oCmM=jrk2U_ks@41DI$`{j7^C2svw-jlPQ$#H8iUkaUS`A21VclbbC!CjcZw}pwvq+bU7MQ)YrAq2XODSSjG?t7>p&df?T(^k?qHBrC!9v4i$lc8TxSc38BUzz%rqhjXPg1ERWXkFm6)wWs>zg8w`8ry5*JoTZ!~s8$E#fmDF+)O!-+^GaQW>cdd?H6RwV1>%xj~A#X*8F*y4!Lx&MZV3G?=zsWA^X2lMrU1f)Cw%=}f$?AFsY-GTch8!0;e0NDYXGgbkLHwqurFH^S4N|?DwnaF#Ek?9EcSKgOoVC%q+l3hX5L)P60(8?7s+^F<j--z=m^>`SuRfVidF2N{_0G>=7tN)n1{VUZGUl`gB>=E1PvS`rqU5xsZ_a3kp%O}Z50Y1oqxy!E-v1}77f_sX1!IEJ>o`aeLhm@rZ((N`gyM@o>mXV)aY_*okU8A?x9-HP+(bGE#&JI;=?x-H8vvo@!adVXn?7cu-XB}eE{IhHsxOzNf3neD#r`mtw#+;4ak5AoMj%bLSDGz33AO~65EL9S>Bb1bG7Q$hI1yxBV*Q#uC=B_s=Ol^kWXyDoeAT4&F4Kv0$`Qw#g^{Ev*4>I@wP)|DJX;3M*5&2<5eD2e_UF%?&$UCWWFBxzsHZqLIxn<yK4C4S5x@72Zxe8m<#rac-QG4xWu?MB$480cFFC*dGN))tW5o@Os!Q+d+UWaE5kI3dR*n9C5tAxFlvfrLabW6pP!tvOAeK*w|BM1CE=H*$1S+{TgiB$i*aXc7co-&o{a!r(U(SCs@sLV%&hT29YRqY^3x>V}~TFOkAD+JK`z9ex43>Ox>?KV_>5%ks{E|&jzLn^@8x33;(Tf0Ks>pL6;6{_m9F(eKX3);+D<%o8{7D2L?I5gudE4bV^-MFz|0MwHdw^*YlFg<TrHDUx+ccvZAz6+vC(EILbsTi(zTUH$RO-%`3NEei|2qu9zMlC7)N=yOrnBNlD2NWV7PSHK#W{9(4d7v?h``>D^3T$^_S?$S1_5@kUCuv&CHpU9JjMzjiZe)2=15Cie+)$y8E-@s&AahYLNYQ{TC`m*~yfD#DNf#L;mh7Pr;P9%>`#T{5ePWBCvT&BSRodapCuS;bIY^#*pKkMaycjw7hIzc*-<`3ZSMm#`ou0B|^C3I?+&H-WEd<nFLTOzmq4KLg48NtmM8y@%pAiel`86Z9<U4^Xn)uL$slY^Ru4s5_Hk|LpVBgcXru!|AKcuD9**)~$`m3fo05@l<J@v-F{HKntNCr_IL^s4Cml>3k`(qBxj+Jq}Q>P((A}1^Ilc73ZBgDEPAd5=<Qd?~wD(Da3e9HIaN1LU6D2HSdm9<kS@o6OA&{)^hAp3<X1Xrj)-V>U4arXUK8oCXIt6K4X%(W3Z?9j_U&>7GS4zG{L%%REyt+rOY+|}gM9e1qa`Wb+XD3ZmJ-WH67%3;^s;Y}Rg0~qUtk_Df=y$|u6R?1PyPEdw_&)<9ZRKY`hayvzzMe{?o1b=@}BDkEwKX{PWcf8>@jFur!%=jvg(%h>)%e^h0Q`!)t=pGIq>TD9+gtT2E!(k1~_AA?<$uw@2N%^Pl!`KPo?jYDfLUJ0oM)C90OfpOz-bp8O)UyQi{DrEH{zMIpl=fa&by-4=7b#f9VUR;>r$>m^-fH++X+I9Lx2M|{JP{RDIu}71r!pnL5=5=?_DIihXfXUmniEYy_F6nw3HeDkA&4Bu#)x#oFz_}V3zQlh@&(Tx6fhZR8aK&480j!(jHOr!y7+c+2xufBhoii%H%5&1M8=0pAyE4(wn<q!|0=7B-18PqfcM}yWXhRzon<c1nh?2e)`^HZ+&RuaSf5N|oZ(ZP&Q$zXkf)~)w#H41BaJ=@&Z+1z^rjvUBSa?wCDdd9>V{bW&yzO2tD<myw`#8SaVx7OfZv!OdL*h`W*a)2ZKrd2ZYJOCe7sGksVPf|csM$)@p2(DhH|chLApyC%!|T_%|6ez1A(W>Mg?A~?&l=Olrc8*U~Br8-t#ee(w^=@4e1@PW(Q;RKQ5XME%I&fe^1!5o(19c5NiQ07Lwe82TLe3<2jj2yj32rMyGW$gJ~a~OrZ|~T%+yd$dUM>et2x@@neTH3_N<OH4AodqHcv~CGpDHtE&(X)d7p+<pLDMgZRv{(U)&3+=jJ{AtE-Hbu6>gkU!@Ve8K(yPi(C8CwhV88AYG%+jhPLLxagOZ3UPzfiarXs^q{@&RUk1fjZO$<z`d3bzh37AnsZ3#s+m5x7H?qnWU9HH7ty=im7$EUSksv_!uPjci~5;v%PeWBj;epaG{ES0|wf=hv*jCBA~Dodig>mELRDYmH6=6Him%?EBtJF?0~lWSv8<#)@(4H5jI?cZIr!r$f)~;9p#*lhZcc__}?9rR=Y`Mk^+k_V8Pu&LN2F4v36W0lMHcb>}%@xVjgXvi~3&TCKF($Z`}(uo`WBJsCa0$ax2e8HJB1A=`f6SHf=VH7nta+tLye&SnPpPM-Gb1)IlVv-wX*16;Qf%c@hXR5$FOK>~@FARDsMMcYQXR*q~$;X<nf~7Ke`chv7Zlti1!4r9u}hrYH5VgX)9=Xc;OH%pBkSfi^T1y3ss#fhz##TWV{He6tz!z3eVA(^3xQz`_#EKZQ`E0CD&%C{?{j*R*KS$LZ1$)&ZI=e(DW#%51y=uhA%038RFIWM17`;cn8C6-{`TWSL1BRV&9x6ebeDibX7kB8g<YV6-U%O`kJtR=NpcqxlgPX@CrZ@b8yq)3%`DHwcT+DtMqb*!OUZQONpl74CAgB_|`M>V@K^F%de{LjaOvV^%>ow`Q4}28Led^p~N4WCzP8V}D5Zxs(d&%z8RI{@$g)f^;ahHX|&hBobQc8gQ9y3x{Ft^AEf_r+R-vb|g?U%hg$X&vnXaH;x^Y9-D~6#xNLqW9w0*@H(aW&pJSQq=ax&pp{F=(G#WYEVOMn+>^Zg1&|p~d>on6c@G(BR2Nmcylip__K6Oh=E#ys_&ZvVeKWqh)U!5wR0!;MX@=41cinw9R*{w(7|ek9%(-omkC6?S2a&IX3~shQNbexrT(?bZWxWh}w1*<}@G>JCnVrkW6UitHcxEY-%hrdB1Se9FX%Q8tNkT8q%C(4DDl9d>N(Y(T@LC2gRGdZ===~A6sAU|qkbhUlpL9?x5FCnJj1XOO-2tTB!iR2D$u_<;rWqL%RS}n8AreCBbkaCabApOkct4f&>RE!!3@#voy({z^9FciS$R$CFq)rMch=|gdAr0W($<9!hUOTSZ@}TK>60B(#dAUQT=T#1G)jyeCdCTScCn7!KBUwOrCWMblmQJYaR1Ik#&L}X{C`vAC6uoY#tPl<+VU(f0LR20!e%oz9sVq=VV7OcdRzWYpnu+jWDhb%2plJP0P5UxDCk9{viAO##(M{sx$mtnWe${raQIJKk{aV7l>6OGdiRf81RWXe~PmRE5+z}|O6Jv-mRskoh?&^VNbl$2vtJ%~hssdSZ8$usKw|LB13-jwe;TiDF6K&=l%mu%>(FINnEMGa0k4~+^abTI)+&8+-=|CzWxsQ4m^J4s>?uDDV<YMU&R^{)@gXj<z_f;bNbu<6L6j89$0VwaYZi6Q2ryFHR)V+R~&k?lE0C$@yok{<wr*1z<&tW60^C|g^VpEI&1LQ6KCxDnUy!+lmoS9kK$^e>=M%T1aL%o%ragtW9R#L>U0c*l3F5Bo*X-y;{w{fnNc>!7vcY%xvPk917wnezyV*feFl_NP`517Sv+_eOLWWkZs-a2bx7R~h8%vQ~*2kt_vX#z)#?{c&ij!uH`4ae|Mt0?0(;0Iv5w=8MvNnD4}ol-eq+ga&R?r2QZZO?eY%>mSl96wh|e?0<;#Wq-$K|6-{aN0ht#H@C&-Kb@?5}k8AtrMNRGI3z2e(KJ(9Y0wP8}5jn28~WQ!?*x_ld>oq);k}2qpIk7g=(j8d}}0l6<_nK80!fauqgI6!9-3j0~kK&Z8;Pi)6YUW|FrfZP=)f=h1Y_p6SXr41JF_fB`o6(OkB0XOz8XRG*qtZPtB4@qT-9Frk2X{GgD*&zT|)9;*ER<eS|4dIJIDyzt8QRPuH@xNnL514RAgfU#q^C_=p|aq~WgiVX8x-uV~RFHp2?N;oc3W!yS=c&_=cNT`t+^w=;SVi`jd`SxBPMz((^VjV=3{>%^&6pW~6OIbdbLk<=qWhJ{k*xr6gd_`r8sl(xlIh1VXQ&GNH_3nR|r?Od_p0fY(y(Ao_k0#?RsJXr_)^mRl<^Ic7cEW~}n+$sY^mvT^@d6otzM10JWcaw_TJdX5OFr($bjoNB5o<C^JZ|{*p&AxKtqgjUU29K>rXD$Tx*vyAu2^8)WA^kSX*59HHLD3O!Q5wEIb;r_WXvzTIEEuB|kQGp2?)2^Z#vmpFDjvl)ZiOrcSUWLPue;TgZV^6O<Ijj{2Znkx`6Wv?|1|n1QuV3U)B@kBs3)SDd%xjPgE5!nN2|aZvH%{jP1=?Q6<zE6VZ()!N+5F-oc_ZRv9@=0Z(?8B@DesaZca>KNWU=7K`uJ1yux(|b<lnFSQ3TG>1=ZhFoe<R4K`&K2U@A~egK9c_y%XED%`NN`>2XmVmKpqoAVE$Dv|c#NheU(t~kMwXN04SxGX5<a@|zjq8Nf{jI-TKeV{5;kkMP!<O{^V)Q3FKgEQ8!h*u+s>)$nSTvX``8$j?Xpj|kc7p6+TnBV!4)01B8OT<>sg2)3fO`iWA!DAV+j`2LPNfegf{S~V+hhTjJa4EGyb91Sq^}RZ&nnHxaVxe0++APeJa{0llgQ2y3@AZJ2L-?R23FxGP<u!43C7QETJ<8;FuVkA2>}YYb4TNg)c)d)Nq`Na`%U;IKmE1hTVI8+da|^_Ni5&V~&GieQ&`=*rl(xL(Bvr64@tI!__<M==dWk)|9j>%A{g;yAs;kUn=%O*?K^<cT{O2!J)t&?bP8h<j@H6~)WP9g61B}gE+M-rijxSAI5&>@k5l0&hn0c+Ii;zm+5kkH-g{@-F*hz?)DWreai%H<99_!~7l@rlO49nq#?H)MD3;`Rc=}>G8hnyav>6%yU8^b<11Hy`bzjEV$DMN7->aP`2k+>(G1g$Oiv|)KcgSx;w_mVAUyWbj@hj|4Rug-G$;;86|UPhzw(VVtuNe<PvS@O(c_q@(@sN@LD^?qmmrRa`c8Y6Z$@0k#g;WN%FHCZVN!PUEPd*w{iKIxZ%SpspvivN5kpbW0A{i6coxCJBb1Yj>ryBNJOt#~p9UzE>friykq5v)8E06^u8!X}`f%d*?9Ojv~w7MjlVuIo$XAp1ZngyYNGF_Bt$08>Ho2VUSHsk?35(XzCL9y#N;AuJgSOb0ci^8*6h225CJ8OJ8i$UXTCK@qlti-J?h9c>F~c-clxN~;P@#6fz*bzf9_xNg8;mcA>KeOCW+yrc$(x7Ebn9J6a)DAdJfI0v$AP`SSrEwysM=5Yrho3j8|?!QHM?|qG(r4z~++#BrxYBid5D!O%+5AtDjQaX-Y)n6#c6;1Y%bcu(q<Bo@Ejc%!5L%=wC)tVB=y%X3u*(8^MK9ken(c%z=DWsw$t~FevS7KKNV1<38yX<e<e*n-w5R3XFvrF#g7p5(h2x>gaBYxO6q*wt)W2UgvV9F>jtT`rHWbA91o_%fL6?o;cP6lxpuTHfJdspkB_q-cSkmIt;6FAWe29ynP$f#&EL;-@I1*l~LRjnZ`glH|ZxX&d8eT4_OQr%SEs;S5!Z&m{}axkwtP`$aKR^MT2Cd&p}QinB|n&=pQ8e27!dUD3QdU9~k)NKap>eN<8HT|x0n710~_9A5O!<kutR%5>aSKlrdW>v6>n=sOg7M;mIC6BKE4-$wv0EAID>p7z~U}Ty@^}$m9GD{atl&P{w&>2jyWG;z|Rx84Wc#K!;YNIRlrG<NK+X2HI`TIpm>FLI0TGJqsP=Q6BhCL~KzdY12wXNS&9L%R@b0F+7`mS(O6b8fcnkBIn_++zkJ)dz<=!Y=lVbJ-bx)oE9wD%pPnpVL{FGIfZ2&B-_bG9xG?p$i7p=7n*<lGFLn4%V)6F=eo;W4w#;Btgw<3KJ!CG*`M8@CTq0G?qmund~H;LCBV!CkMjIzLeblOYg7quT}>I|OzQv)P*$!(1abigf`G&U->w7{-GfkwjsJse^VPU=SZ&;@6U!LbgB>iTVJE!&rO?j?D`dNRu>4?PWvYW1{y+fEO0p<kz!NYGupzOfo$^2uKW<CO;4o_gg}KQ^Pz3P(4}}HDKoo?NXnl=anuNSV--<jqt}oAMt2`OC?WRA6*8?qb1A~^r7q0BLRlI$&QqPJz806?J#p6^?!;fsS(uQ@FRrV9f_lJ0YT<#MJ1MOh_i$kR|{J0ZUU{zkK(h00&6Lr78i-xB?G<)r(TTV0VTeu*^_Qj`zWCDJ`?vDLX<+<3Pl_crEt+DFOedmq>*@0px-UYb=6FUoyb?+S&$FxhyjL2g*WMGRM^y7JZ}>btk;R;mczidr#VCkfS(3Lh4L9+fkSnS`}x1*jQN4RVnR9J1Wr?j4k}k%LzFbCAw%;NFp)(!1M1e}T*=Nbtk_hDMA*;RDrrzf`;>_YH7MZ(SH9>=#}pwH`^n=MJTY6sAs$Aadd@%^qZdG6+YDbCKOlIM55c7#P7`BB$+SO-c@52G!}NViY+DHof3Q%9AfTufKeq@y=PW`j?J~&QK{V*QSOc>vjV($+g^#n~0fnI}C`epv^`+_GXzG_awbwZ|sgO|0{?Op`P+L4+?WED<wA=y0S)q+)H7`09VG(j<Wx5b$ncJEPHMxHFrof}({+I%XE3}bETLCXiJ+<sCVZv8Kdm%R2BQnsaltV!|@<!ru69Vc^qXDvl3EXfosPgm=Eky%?7~7DO$Eojk7x{f(wU9t^s(oCy)gN;fxhGBJJaHJM`g3@Y{KL3&{7vHWfBS@$)jq@)vUX_s;}EFRgS$elsn=9K&3BS;yBn1V@K8@qZ&jEB{VSM$z}MkD2CRZe^Z~eSya^&i3mNG{!r;;p5kjJqIHka%MwF5uZqj5Hymm$vTmD{TJQJ3w1nF<Zw1r4t+WYtUjl-nkUl&`^+#>3vO-Gqs{p>uLg&X|KQK^=`T)Dx+_O+&-g;qD24$T55hrsRQ=dQ6v@a66?T7O*ze7S{<+Qy!5iiWwL*kGU8vbi+swm1K1WwC7_NXSF^e7ghcv*|`eKxa7V!!Ya)==nERcYbgo&k9CsYaGpvsn%hMx*w#iigArEg+Am1RT&W@gzN!YgEgg;Qc5XhlUwdBRIoPfnR9>~b_9O}H3Y{_*(3947Li3bp3X9E3n?C0%+AqRyA)%SsE#&XyBM12_1^S1r(q#AP(y+`VF6L4#zKvC8q31M!b0goPBWfdUFO@VjrwcW*<d)C$h?~m$Nwx;SQ{rnMg|D700DuJpi#j=qSQqMN7FVVOh&fRvC%=&>&DTG$aFa80&=iqrqQt0a-Qa4c_ioYs0-&jB+Ub#i-ym|ggO!)84q;;2-47i09CLqbhuCpKu|zBa8MgAkePx622e!?1<Y5eJec6Z8ekB~WEA#73W5j}%h7^C;$i`HfH*joYRZk6PRoBfB<thjV(CC^UIjcVxLh=bI+&7V6zITtt$XN;e%kJLdijfZ4b{D^=WB`0*FVo4v9-hg>&2#je42i{{;hSF^QJ$$VkTayH#cp@fA4f}n2+1G`8R$(f9K7`PSxdib?p46nyB0wGrvFGe;u>A`Px$(H+9Uz&%@T=c$X317ZdR>@AA^MIklyFA|oEU_bW2CZO&uewk`QRTejoEhMwrVm-_wB>X@C3$<6w&?1_!+iFbGCr;f;&jNX=eQ`-X>6+}P*BvKGX*W}iBkfk1SwN<ZmBOe6eaL)q)K@b*9O<=Jy3!9W!c5jQWdrdo&zypNJ21e!pmkb&c<suCL0=@K;P7Z<~OL15@00b!`nY6LSVH+eB8IawC89)}C@j(?V6&aTW7)WT~ph3j|lu0y26;{CkB<ed#g|gdzEmj2wDkCbrHJ+%zAOk=X3e#cc4FMpCWB?K<0GWpXEcJlxym7AP?Iti_0jmvgfcg`eXpn>j+_fGkLk5*ui5n9T9!Y~FN@GJc2->h{V;W6aKp2YvwFLo&$sQzKS=?nJLli?OSdbq>rL=LdLgM&IsKyHfV3~j*$S8}fj4R9IcM*6JmcD00tqrI`(qTbMH7<c#roq~<H0Rw83*v9tD&Jl;bw-rLlc-9R$u5P-lJ#4y+jZJHpzGLd$GUYg_F+?WhyZ&EqgnPCPDWz3bdocUaZC2bMfQ(~n}6!i6?HA^G?^x3R;m_8JiFRUzCLMPk1&!VU;bu`s8Dj>OGSv1B8sxR)Cn@)Js>Io0TJL9O&%x^HHbXm<;v&&*J(O4O!E$>vh7pd(bUqh$ig(PdU`7(A`=5)B+l+jdDu;#ed5C9+br+y*!FQVJa(uIFV3c;#BtFTA&EeQI1(9|B71ykf@^Up6kgY^5}ifgs4o(V#TWNnn#%?1B9W*c(`kao7PdFOc4|2pr{Pk_t}Swc4jHlg@)TWbOR8IG+L&LOP~9ObRsN(%O6SnwCp^7RBn}y+*d5m*)8-;!*4j&t`A5-9lXsqQcIxt5G7?~rAhRw$-CrcK|FE?AaOt98t@Vo%3uqaqYW5-aPoLMj+N}BR$~<L{j?XP3uE%WK*vq+A;#$_I2L}`g4<aJDUNt&pud7$%<t5{4x{6zub)n-Sv-a*1Yv&9fj?)O`>Tp<WKAVn(%2YJ35YeDs+ZQrb+C^2AvNbA2r;BntDONU(Dkae-8+1}4Q3{nW979!61i|zySs@5gql}P}(Y~@()N^=&%54}S;arsO*iG9FdzfWJeMGCx5v$}s?Zhb?<%B<4X^JFDWA?|dd{5n?mol1|5-~?VrB=FC_Fbia?<kTm(pf%vn$CqIS>JNmF<sB$&Gm_T@%^o<%T+b{E;<*i=TAQ4-{Y9>%E-Nbu`H|U?LGg8$j;8;ur~hKTIzlBQm2OW(P6o$#I=t?2W2EI6W@(;zEF&HNY|g}zOM4OcQ2wkgULaI3Pr-yK!FAlA_^sfga{ER6Q%|eA~c9ZU;u%^lmG|}AQFiv6dEv?B18#1cpy1=Xuv=M0}>($B;cSygh<qYLZkwP1`{Gg6{d&*ga{2#rUua@S|CE1upICJ2M-P+Ja`~2Fhvxgum@8F01r{5frLmDp-gbVK!2HbGyir+W?dFts=eA^8YeUUwaXQ5ea`*na_8%^UC;T}b(=LpHD=ZONT{ZF4nC1>WT-<S^r!XR-b%dgcJ<eon;-oIk)N~VBzfC8o~ON-$$TkX+^_*!&8Od68&=;08C`&`T$y)Ej;+7jV!XrVBQBCh5%OTV+TE~*X0?b?8Uf?S)yRq65lHFm{LdY8nnl{!8z=QezSdx%<#wl+;hHyI>s=X8E9^_7mMGHeNqnyA*E@bgPV2^a5Qut~TH4!z6&B7~K$#L6S_7BnoXA>@F*6N$?VUo}OQ~GdL}XVG9{!f|tj}MMXfReOlt39MCP+$UGEsP^^e8-Lux)ZOZMJSRS+n(+tgUaytz<VRVnmTpuajNC&~+h0(Se&oZSYukm&aj!d%&VXExXOnjyI`Ha9Y<%o~s81A_tJ*Ts6JSv&5X&?57ZngM9050meC83a_7gjMCSo7|$3IY_xOkN!*FXZ+Ys`B<Y0CEk)9aPOddxK2)peVo6^F$7+w(2@h4v+GX}Y*cGol*<>(IC(Ed7)R&t{JlU>1h`L{8e0$vc*Az+5LTVFFh=GB+)L~%gQ{JKvB{i|NePgfI6o-}Gef&_Lb~^2qH%@xXPl?v@CN2#&bQ<g9@t*g#K1<anewi2@FUM$Fb9tZ)7_GXSi=m0{`?vOvzR~_t&Lt%#UmkYzyhO~b&uaYFTp-I37uj(;&<8J$m5;|qL|H5gLK0914!q0lTpuVr4=ux(1_~e$1;vC~80eX}a1RFKKo|*$3wQxqnM?&f&>^CT*qm9Y)6GbTG>AgxJQeQldBD(GWF;0aDK6G}_&(jm?AwMOC=fAN6Drv*&(iG0Qjb4w_{Dh#@j_GN1_^{y%}T)p5C#YeD6{)`eNCm5w0)l1U4ZH3OX)v8al1?LHH0YUZ9GdZ2M$)WVMB8i6a|e!3~bl{QHW6RaNS%xaog1yL_uU2eZz)rE?*OULu1Z`L=z#^SQ!XjxuJ!%YA>qw!gGG%-J&v7x~r*Lp4E#Z6*6TK^-NyK%h#7$?AnYWyLK7rx>V|1yG>WFKK{(TcJD|pRr{ZGI>rbQ1}ITvfqU+!@pGGad0we+yEM11o{s1rZB(o`GD&-f24+-DS3TZk%QR8KXN_>3qifjmVlgoijKexruq9^O#Lc&4P_UelS2=q_I3SJ(<l)jycrRaxEURfo(`3TElSaz<oF5%~tcN4P&e!#LJ@*M)$V>5j*bgP1Fr6hvJj<MWGEzGm5l_8w!)DjfL~@cf>b@i6!Dw(WmQFg!$CXdFlM~N#kxH!wi3SY|qkg0NQ|b~5>ZEu3v0h_-W_z?1O^tgrFpSeAaXvcd%imx;?h#*zTIp<Xd+;<LCnXo<Y&!=d)bfpI<6=Uxp?jesoG~~qFqt)=H$T^HFuTXnqpB}rdCSAbsUJ>;2e6NkIs13DV_`ftRKL#}9LPB>6`LY|US{62s!BCKA02sn-uK+p8{UI?4bhX?$-G_s3{$7aC|NVt<2vMfj6}y#d$)1eu2$lfQ(9u?{fUIR_E?}URo_F;Im~K~hYQor`b*wLJ&B{5cFu9sM#EbF<#`ybBj<Ir<)ixAL$&CEj5!K=l;pvH63@hkWqCw!Kn_tbLFuyGO$iI#u=S(sI`doHb~Z}JM1NK*H&bWVM_*LjYB@)<m?-I4_*mlBx)#+YxA&xOd3Zd#=Xgl^VQ#OOuZOYj8INUSNY*W9*JuAph>9CBtDQ(cQ3~@*T#j~iProrMn2qdF+3Pl@X6nAOCVFGR>?BhcGvcY3=i8}r3&vcCdeH8~70kACrgz=;QJAJ3jOO?fqtSbGBKNBU)3MFXteN|(N^NzF=C)6rJGE_#bkf`Dx{s@dth>DJF6o5*E^4p!7x(+}qCan88XLRuFV~h}T%#hQQi(P@#0UJAs@q4Xg3svv80OtY{6aru&sq;Gz1CdT(_Y+N?NkRd7GhccUV-BC+h><9WKM0m$nFyZQ!NX^;LEjr$s%wL{b3QX2(W>04$=^LCLReSfVh73cB+><O4r+o9xv~LT2J*PAPZ#Cd{{`5Jr)bix0ApK)z+P}hii|Wn`MtPEi8OpH}h61^-JZn49zbnS6{~lg5tqJq=CqT$b<zbk;#OIb)k8o3#v!KL85di<Llt4h=`TbjFN&COvXOUO=pZyRRhH<u9W0ljgI5#Jz)5V)a~xAe3mPTZ9KR9VV&f0E+h~_xX`+Q+)>;GiUklLh(<jGQF!{vnSCQwuW<A3#x7N+Nuwrt^i6S$?oVo*l|+s@+UFK2MJc-vLD4!TcH*O<L<G|Q?az>sWYnWHiPG;c@@Z|urOV&RRaBl%uZ*5InFlc_v2xiSvRo|@ajmXxy%QIn3L^!0_>55a7m*&kSULXVw{Fy_o3E)xuva=_GF4w~uiC;inhSa3{-l<k$v5F-oPa+Ax!U<Q^mbHqzr991?ZrO6!*-}ZFSzV7H!pR*L{+`b-COqMDs`#4=!Ck=u#1t2MOBozb+jD|JOM7SG){*`KG3T{6}Uv?Rpbj-q~W^MlQc!A$uJVkK@J9zfH17SXfP^IMeA&F^(|}cY<1i2uA@3FpLtF|7MZha7td!zyIp7-6$S_cL<FWuy-W!^`S7xF@o?JT-PET37%Ah(>0df3rDjBi=E5`Jgu=#>bd^;0D8_Y62;z7=RlzKrW7uqSBmhoGI2;>K$4ArgQNa|Uyp=!~78R1F!};)VJQ@#2V$nF(a+~<n$(@h7W#;rcKU9hyIzF<VPSSZ5!s4agExd-Cll=u42O~<f62+r$5yooQ*Ly4zayD0I=+iZRuDsyGsBw267+84B_R$a5D^tXFYqOH*+PJo9W6bkMbwU+59Br3lVb%s~lw@S6b3DH<m2uxQZM3<5pZltc&ii6VRg<wY9tZ==b{K1|2u4+=*XHuy8Y%LMVk~tm@tnu>=<XvuRtb^bNCOYs5)~JtI%E`duVgAogFYxAiV(`%`xmA!Uq<g-+tdZgQd9`Mkdr!e=ctR))zDoX`C8kvYY~ZwyXBYKC+>26xIs5z|CP)*Y05u8Gd#)Tqpv^rx$B%~Dm%@)wQ#Sg^jE0On#`!Ks4&e;Z@u3#F26=h&g_)1Wvt77*6Q^cntdCX&idBj!ljgkl>s4?3o_QaP_G${=X^L9Wq!U7d)H6twYPtMCOmR^sx_SK(_E0dj+JT&LX_*BE^kim{5*tU=jSV@(*5aDEkvRTr_uDki}h&-<GjP6Yms4!CU5QKc7Zq~)`mVXZ0vf)i06r|eR$XwuXp)H(6~CQ7r_&OB;{n1-+isDug;xsX^#0Uxu~1n7Yp{@Q19p^oGdA!A|JP2-Hsui;lP9p2Phd1P{?qgL52euP-c~qeVU8xx)SeE4FP;LZ`5V85IzVBjKYAx;%Pq33Fa+q6TXQl6aQ!Fm!i6ym#wYabb<^4rb%?5M?HN`KY7<8De7d*?uh5dN1;}yE^Jk~0ps+Tvdwy*YH9u~iqBa}7uoS}F&A<}2Uui`CeJy==cZ|XC{$i&Pz4;JRKhM0nPkNf6ucO*@YX?v`_PQv*yv5K-z8Ip$^s7_L?R9zJYX>4L1I9GDH2IQ0t1r?5~2u^NHkr0pfxH)3YCf9>O>thSRgWKe9G^0=y123BJY)ni&-CUy}Wk2xm?~cLT^Mz)|U2is@V6=c00O1OT8)^KXw~RanVU$)+Qtt6%q=Uy6(wqZnqdYJTqsP@7-!%x>Oxgk`=!zRSqK;$yN7^DpIukXjU{95odi>zYw#WuS82Ng=rR@`-+OS(I`3_jpB$u_PC@`=QcP3gPVe`zV5FIr`;Z;nBO9K$H|o_C!bh<Ir4?ae%y(Z2dGM@Bz0<)B`W{`K@cRvKmZsPlS$+ec{m&p1Ubw*)FBF&%Z|jeC?zBhaTSsV5<?0Q2!H?r0005Nf()nFCcDQUkQTsnY~nDEcWtB=PA=j^V!&RQPq=UGN{b+*QHQ-2r=vg|3G>6DxCncMg2b8zhZoYA&d5Tfl0=ycIAa@GuY&|tpw<jzZ7%Dmi4(GUB|$VedH(7l=_b+D#JNrubA+p?8c7|_IwJTvg#6w_h9LGvYO#ifk1hvjNal*MFp;_4STaP$opxI^WNtRtF35B7?2jP{t0qIz2vW7I2n6DqKNiD9A=~?FbE0HzWQqvR925~f5K8$tsS1^Qt^%dKA;#U8t5I7Lo~Zs?qTOI0Z&->^hM4{tLoPjOgxS`g=z(#}2!&;Lm=C~Wgpryce{5q`5p1KP5uj?nTY>~QhwGT@3UbGp9OZ-}NXv_C_>%+m!iqSoOe2i(m??t)#JXwwY*z*`nX5>bWRU}LC~zFE82dk)tg~$DUiMx8dQe$Hz%3oz@#NiAz2WGH3!|Ip0c2~t*}T%~Cknr$OoHWv8SSI}%;qk*!W5g!2lSZ*qJ}iU{5Q&&Ghf(>Pu|P|{L+lc=M~MDX%@6P8^t-H5CnH6GJZOVyRzn#UEKo^z(=03Fq<Yx3*YbFj!>#uCqGLym$CajerTbK@V^@=zD0&5&?52(dOlx<Fp6V*?<+bo!*BQ=Wi1mdL3$|cCwU2Z6p~?IBumiZ(b-CDd@4Y=L7IeC2dCp-E6tmi-Oia0-T9hm4B+~`-}dEhqXaw5fQNF97&IF`rgFl+A2`r$S$_;A1p7hNO<1{pakvh(^mS>6d~1h(U$q&O{-4(@)3PpgK}g%|giR4>;{Vt!ka?Y%b}xBMwCdv@pNjBrxaCCl+pP;bLg)Yk`ETNlu7|>=kt2>iwnMDd)r$$I4Ll73gbFSel2y5)BI3t&ZVMYQw~}BT*QPL7ooZYbtb!_;A8Y8p5nH!QMh>`3(@DoEUEF{pS>pNrtVqc(Dmir=7-}!&$PsM}QlMM^;+CZ&G|CNbRH6c+6D7^vO^X2c3nZS#)0f1`T1W~6fgl=yj$LUJUo~H%+iBEo*B101A-aCJTKQD4k;T+G$emV9n&ZpF;UGLDZ3tO*()v}hY*va3DD9B>mKxo!yBO<{bEO{#99Nl<h6{&h#LB*?Fj7`x^MON%$)t`Pwh-pX{Xz=C9V4K^P@-kUw=X!R9#FoA&Mh3DNYII-kRP9elD5#~I58(hzn;;LVcc{jmtt~diRvH!Bb7y%&yF0BNKvhka%FXB*fp}K1f7zix~<cenVgWD0Z)(6UmR$(UX`ZXIR!dsvSDyIz4K~Kat3zm=j7uLld4yuTktW^yG%M=+9`Qe=ZWKu(^ZE-VOfADwk8pEfYSPdHbBX&NUT)bHruBovlGP5#1@|CQHNojyq&KtNUK;=Am<-@7F@`$@D4_(6f81QEzw=m_UmlS!DQ+t1z<T<FZdatVm8Sn)_D<+YBHu8D<e8gOg^%g0aRu=_K5>^gU5|mzUFAuJ?>6{RvUtNWU0rsdJ?9J=&gH-nahl8K<!HFv3F?$7@^_dYl8N~{nJgYml19j@A#gMd!flmbn=<5#f}BEwQL3G)EDA3yhs38;5JzhGhBRBGYD$JU}AautHV4PI9`7gs5h2opR&!{<%AE#P1hP7uJ2lq!oeKXR&VachL@dvHB$c)9lB+DIIN94FGo5crnaeTmAMbVeSx)X)&qBzlvl1=Tm#U9cODU1Bq=ip9E}JBkW0G*1zV;H5ro)*2;_3#F`|nAgO15EYxxv|pkOOC5LAwKxs-cLier@O&_rxVV-h8E;jBQRThms(Ru1*fR9?CAcXQP{XB%;oi8e7XMZerH+hAsG4?>%9ZEvu=MQ%{8Jbl=Vwo-|8SpU-*MbxMUErq<(GW9tzq_@qKrO(~x#CzZXH`uo|fvMe5fVc)kAx4tKzZryU_Cdc-buW1p0HB$Qz&~biWZ6s2KCsoJjb4`eMl~3Ox6H0g>%Wa_FjVo&W)a^sBO*lB__fpBfj@%m-L{m5`qgFW0uj5=iy#9(_hSz7aQ5l?=dS7gsA^CIF`;43?g6cI?u3yyHHnvd8LcDw)c8<3jjn<K0J6q?WT@}0Ci9Agv{`vQH>~rVvG#2axAvY|ELrtu&m3dN5+(R(#ocBVta_6~imbrC$%UIguzRqgGEoiV#eF8ByEoag7#Oh_xChsCLE?kP45;-ay`Ndty}-#?e$iQ6V<qI_?DT{;QGwiFmDbd2ue^uT&GmLoKD589Yt?wWd%Ts>dsaGNDE;5#dIg*>{&|W2Ro=ZvK_{^-hWLLgtq*yY;<*J}F;xDauUAtK0`t0cA+*5Wm{j}ojbuJ0KK=9}5csmi@foyGECKdKm{aZcJrN^T0wy&wfpsN06ON(}sho4<qSTf^Yw1(|JM^-K3w!|SO~iFJmm=8Dluy&?7z!ABR`G{o<)}WLOPp!{GTzFA9~JF6C`?o6?v<I!9|LeGRqJr|dpsnpildK?QxX#t&>Q(BiSXtZqacjID*!CCLBhZl`giUe4n~lkL+OnQV^EPOLhE>w-h402Ha#7LVxZj*)#7+s9*I17xt;${l|65IQw#;qlvT`rIFkrKMYTm}G0;?L0;n6p2)MP<1FPjPD@2Ydg2)6uh`jS#jA<7TXu_PLFX3XgSsQg^q6=`iS`79+B`)`6&_kK2yete+8G0T;zu^#@UG(adei^FJE#;E%3Z(hWjD;#!d@J}nl5&h4g`&bpIP%1F6uE!gFeZS;4RHI>fJm)XU=_9WSRhaUZH{f-|M{wKE5PK$Rz_I2;-C@no?i|yba>DwR-G2&@RUPoJ}g~{<8TNrFH%nHscB-iyIHDmAz5)lcG5dxx33XO)2c5ltjC3#yFYX)CkmV}{HerWcb$!r_*j6%IrX)3y3_h`bV`WS`a~iTS@E{)X^fvmHVNB^TL80KGW_av(~;EpYNxIQ4yK3W#+0c_?<ALJ-46W1cA9g;wkr5dPV|g@xb}}qhxdj;@ssH4m9^FZ#)?jn4ZueT;{r|IW<-*Rpe<_$Yr43!;B)}WtpH$~yBPff>Z9v6c)2gDZP=2$L`lwLFk~6Pc0QNDX)3?&f~X6&{TIYB5Nbn}pBg(qZYhL<;07kvBD1zXwg%QJz?Y<_Ra;NXk<vj0Eozn~BMR%*u$uY-RK=Ik&L16f@{?E)xMAD<5Z8O>$IAH!%!&UkO0@lRmx_nJtMGFw@GV{XRyu_P+Lujc13n?$j`x}Z08!?~J!>CzH^zAfU-H?8<uww@;o}~UKW^NGf7MYY(naG?3ica&;#5D#l)i4*Sc&Jm4xv~|j6s5E#Qr0JUA@_>2U>@KRi`hmBWcJ8ev+cDsZWuZa7VBfuBWwK@0+E;q+nK-4%7MeA($9pzIAaW3O|z^QW-W`sWFl$N&Ejh%PBy$lX(_Kr^;04x+<=!jdiN>o%v($M7dj!1@}IdOWsCFc__kfvRYUsEJvCq3)ETGJO**ta``k)O(c+9{u0JLS2#5gQOS&r)(4&(iF%zxZxzr&FOt!U9oTwFrXo6-)UXkF`~r0b#(?I+!}KSwY8TAXYc~G&=&u|?emQT<Q<?v~Uo{z+oH|k=sA+*-{>^AX0yF>4#8AmbTs)(DsN%b0h^84qXW4$yau7b(OO@CLnWa2#M_i8`kBuJ4_mg|PZpfE?h?UuW@J=xSO4M+rMwF95{Mkcb)zPP{asHPZY1?sY_0KxbE+*!Vfh3C4;BvXmL1{eRj5U9e8PE=G8z>lMIvt?@R7No0IqFs#$@)?%&{tO=7<8tm?*L7NNsECqCj(d#`&qopP;5;G?2IQGKFXq(^R$h(ko~CO)SA>YU)>*&iOdBqY2w8SKg;_G3iV+BEPSsPYZ%Yj7bZ+#;*cd7tou1pTyRUsr;Nj)_OCXvEJ<9MR%NhV=Lx6I`7o+a&!kEkJQbs(eAKOS1hG2Uask$cGVi7;B5LQH1n9SrkH)1%T=!5CYZz>Zfh=!3`e@9b{sJ={T8OAj@#UrT#N+sjRmrX1yj=Nj6}(o5z4sZ$2&9|IPStQ#s~^(jc~(FW?jK99F58k<oaOVLOY}C`*hJ?+&V^TE3`=bOl+A`vp;%~=jn4ijwrxjxZ~EC=sgREN1Ejtg{Y&YHj65?k0^kh+4ERh1zzPsC6fMwxkXh}(N^+F!_FViWO?Z<Av1-|@LLP~r<x=#HS&c*P@0<{jHjkZWQ=V?=Wu*)!rPAcSb!Z;TcD78@O5naAwSN*J1bj_ISYo*qsB%qTkXN8FvmTl{?E+PI5Kh#Of+a377U22EE22GmqKQMkNI6KI0+XfUG}YT_g6Is+V(;s=?m1<}z9E-SP7)Y9uUyI+<Os`P<Ssc)x36zW=lRhpmOg35lAsT<kA;MrC63!9Qd^r3?5g%1KG&rzOsl>eX1|zL*Zp$`BKD2p2ESF;+<$+YUi=|x$S(BNysQvaR%HavUGZ1sb*K#jwu!XHmm(Zv$4hBhoXwn7cBoI@-PhSRA0{Vau2D@NC@_|kctQpjCfrxs)Q-no)670P>Qo)2ZFO8%qaihdZY5ET0W?*eXj&sb_`5V}RD5aLm;<@)YGPFJz2rmn@X|(vJe`{^!KHn@RJm^kSXVjN#{s8HSlie2Ou!6xMh%hex}x??=}&<_2%`KMT5vfV)v7*<zp$$VCNzb+8sYnGnC`p)heAKzboNUE#OkDba6m`8zgnw5^DaM4OTkB25wF&SdV`cjOkMCEPlIXCZJ)OELIb9S)O0PClDi_xJ_UNPoMweoaLz9F`p9m=p;hOYJaZ)5S?ownb!<%YNpD%K31PYC;;9#t4^-L%wewRg4HYD^=5?6I5^FTYU9*QvRB>p*#7qsZBkL#&A~+Md1JJ-j3OtX4dvC2jM!c0U>b%-YYPhj#8>=@r8P39bXAXbYlFZo&&P5QvMCy?+@WYys3N3|Nv^nmwU~-c#$Ro<&zt$$ML&*3UX#SeEB5A8$_f7_dAc}A=hrHNhbFT2>3@1nrli)gkJu>6(5mtd;pq3UYd;KeeIT!bL$MlN8y3A%M1Q@lKPTMe{W0R_R!sn0)9%25eMZqxqcyGS#uzN5@3f=n*qfU1lKVSDRG@)3_b2189G(AzZzk!*l4`Gq_<FI^Lz3GAu_h#A-LdU%XOBsBX4ytqr+BcGe`08;Ty6l1)h%wm!@D!7`7L*0#<p)h`ys9gJsmwxNG8ZI0ssS*CRup30;=opyE3O{P46ZWrF`)K^5<LP8<?{=go?qatQj5tV*kEqVt#+KY%lAx1p~!+7(9Hq{m|@8suF>e9>^S~AWyD^L>&X1ensA1zzh?enivf4TsDQ3dT!^oGyIKSdE+m0-b0T3^8Bahl9rna8*d){(3A7^zG_-{?mRAoIZg-_Y#E*R3gA?Wu?Xp0_&5)DP7Wr#Yv|gh<ZW#tdBM+5<xm1~z_&=4)1q86*&S=@V=4{;FI4R2u%vcV(<;MUbF4>jDzz!CQmOX6O9a1vfT()*2Tt5vylYJ-2STLi6^ja}Qq$N<--`I#P3aV1T7Hbn5NS-ZIbxPfPlm6Ro5rm9ru|0XQ-|^}QaQyc6+!>6kbScg_PeQfNC8H;bm@eM?T3?t9uX~IxzdBR|_=!5S2#{q%k3&Fk=Ic2ThR8u1tZ~P79LUV{ugM}!2!eae21tBp_{=UWp`6Nx_XaFK35wL}YZ}DR(DB!uC-<JDlb}Hb*DE7<{W(!J`P~3Cn0|bPM6m~LBeu6?Xf2@$loq&8pf6TzN~i?&!o$tqpj*AlH~7lsoeJj^hk{Uqy#2;_V{fyn2U>zD;NUcDaJ>x!IEXjY@SKpJUMic1Q~@#H#H^tk5u8w!$>M6o1lsyntxCg^X(m%47}C@uJ2m3ac%>a<YX_;j3Qls2J7Wf6$2<r+Km5!!%xfrU^6{5Ya4{NO;qTyv)>H*|aYp**A-p#hz39qq|Jw+avpG`M%6Wib6M6FHtgD+CHn#QW7NeF4DKhru<P7>zz!T}6R5EwsFU`?2R!VXjaD>ac+>8e=1tXyAyOA(@?<|pphA%1(y#soX8e_wY1b?`A*<7=;#%9k7VH!3_PtUuzXA_xT4zi`bh$*D2KVP|n>xRDv@srDx!P614&41lW)yh6yOqCg0>eZq_287f6Lwz4b$TcQCV)hy)@x-COvkF?GJK`(|wlu%Ket7!!0~PfQ@t<HM<x-HhD5ee-@-tTh%)~)M-B@>KPGge*9M&YE420>`UVh~Qc(zw&13H0H4f|-qflfZ7jEX_r3P(950Fb>KQZx-*JhD?r1W~;32ZJ^GVV|%vNt>6X@jRAjC!2TDI*=lqH)kJZr&6;LggCbqqou)0Z90VwCV^-iC6(2QFV@Ai((XW-MQpR0M6$3S6C;nc_?*$s3$dhhA@KLMCfF0kY;rpgcfw=vW?os1e4$6ruCwwlqBEb!8(%%I^JTD|nKro^&I`IKA(q2_Z|3B0h+oANyl9~x0Kfp_1bU$YkQU;vGV03Ea@1ae0e|$gJT}3`0f1<MetNtjyhv9mq4tgj^o;F(<SikkBzUXc6GwaJ(2Dt7Q60P@D2kp-gsPz$O#Gl+oFwZav=!lCJY~r4+6v1uy^#MFJU?bbKU(FX4j>Jl_L-xy8dD=l86{A?p<cR9meo4esc0h5L>VMrn(kjFBUlp7u1UW?xRIFP=7W7!FObf<h=k>*mWHCBb&Wnvv^$C2IX=%ObKIo^9n<#L%qX|<&Vis7Ud{vtIgTPPL3=l9IzhFTx(B1?BrHxtYmU*Ni+2%NbGmJj^Lcq#ksvlNln)3k!LI=#xDbXEhEcD{n@)F3p(|~6U4I*tG$?7p_c>CgY0x&Nn%MH;On#W7z`e@>Nj|s;%u}<GdlD+_B+F+b4xoS!?@}w;J~Jv=40KKi1j$w}22ZKpB)frK4Uwg~-W}E?s1b*|dU)!d!YYFfB&p-nH$}Phft(f8Icf3SHY>?-tKJ;IU$%kFV5tpHOp{Q|j>|&#`b5gGpC)7faNDJ1TpA4`8<u-{)ha|EyNx|AAaA~_DJ-NXU}}HCvmEovbt_8|CYHpC%df3sKnMgADCQQxu`CdGA}f7I`k2p{!FCo3|DzM|xk8Ha^k|<|ivTfwD9GcA<#)3X4QFUQp@xG9dTb!CM(06DCyYS2jUCo5+NSMq8}v1*sWD2XUrb%S&QJ(|1PSRr&-7yKYda1|9?meU9W2&esk^~1pF2Mubn+RJ3@BRG72wE0c&+*@h=eUvt6WF6=iwg-5anAy!embqsDv%tL=e&ln-DB!Ie@Z;duC+v+CX$5nKNUl=nl0G)&He%hA7KSS$R7^c8cMOi3y6{YP8v`MTY4UayGv|pL;GK!>~}?#2Gy_<XbFRn)x84v9f8cL$ZJjVVRZ9v<M-U90j3vJfELFSm7>!E^|igZ9Z5*cpAwcA)G9?13AcCa70IhhYATUVW7M4ndm9F<PM)4EZ=HD9Gfa7fz5BsjZBYrgnH}O4Fcw*N^TI@Ddr2x9~gdQzWMSt7R(dfM;gsyR8K%R#>@yj0FO)JKTxS{C>j`B!SJS>#086e1xxax{b6bM@n#ylVOcin@HURxmAWC+8Lw&TweM)ot449XGae1CEC>SQfMvMl=Am+c<?F6#2GGo<n`?=<bYpa3n|VhoU`Cp%m=5?a{;hV%!OJDi!FQ7`)Hj;XykY9BJrHHmqJf?k+}s+ohXd!wY2n>%NCx?^OF`J2j{s<jof!-~R*DB(%R#|^k`z5Vj$f*qkRxq5A49V7-eof~Si<Av(=Iz}HX0ax(~3QY)$|yOI`T3Zr_n`hM1aTBq33k1R>Arfa{=42N+%c*2Sb0h4^8eP1VKcaeK8}>K!FWnBv?wVI&9#S%(9#9`~!$GSP%ZlxVE9cg=I7e4Nh~3KyrAUVK4HEI8Xq*qTXl(B*M1~toexXZ}x_K(S~u`!LU$MME$xRp%8dObZm9G5Cq6nqtF6T)aUHWj2fskbNGW$#y7NzA{=`++_Zr7U*fzRi~BAtoaaq9uPHXd-lHzZ^99$>D4)y|_zeh)N1e~xE#gm?k!9vlH1>rgGCx_<_j9**v5+@DEb_t38b1%L{|*G&R*S=FmTT=eU6wcj!|q_;0H&Zue2O2-<)hz9;i0OoLya`20alc;RA>OudZMyiFb#fd2DCQ^aE^=^3xOjpnQ}&m^S}I?a0oX_+w5-ps8ZpCvpe$vN$8f-bH6T%yq8-&T$E(hFzRIdf;qATZB%p%JShjM1N@v;bV?TLI?-Y1EQ;U4Lj&-rH0L;tUL>C#HHzu5WRF*7`enDP5F7bK1Z_`hvAU`hjO8=kNa1K!w$f-U_*&UkHKO1@XVWM%Vtltup?!C&KoJSH-IU9F+9W;T$`h3kpX~3(4{?W~YRH6wQd1!A5Itv<L^f^j3P^B}^cBcuM<cP!l*|%*&4q#}U?`!fIw-L4J!xV~!qr+#qmjKe_b?b<k1CpCLsfr+mL|lsh3V{A-TN%(d9=Y8pF}iM?ywWF*F7pbcepgW1q!r@ectbvu8$+WZCQ<tgqYI%O!NQ@25aFcPa;xuo0%Gm*kavd$s%<q$+4+Ubw<P`-iqz+3rxQSD&T`DQ%4^1NSwQC#qS~Zy^0d;7(4}pcSJwJFvE0{OUZi6jp;A%j|a(s6THlRVGJ6u&M`W@973v;q$zhY161cD<o6-gS_)C0E-2aD;%3RZ5QkosgK>&-%kR3mhBpY$pp(#ijda}Tq{q?^ML?ekqJW^pe*CKrE;aNYH2}^wNH-vyU+I4~+NV$+^24Xe#`Kof=CLnlRD-o@Fz#|Xu|)+>@MWwN6A%0q`hNO$yoR*vQG?TbDG5qzCbLY|W8qfIb4bsT8sy)(aWDXAzV7KDM3J6Vk6C%+m!Adr(k^*T9(ylTb5ZxwC2M$!9h$uJ{em2z2X7VLUh2HEy&2gv)y1plnAM&3g{_Vs>JU9c8Ut=O&`Qeb_^X(4W)QCApJq4ZdybypCX6@@2qa1&wPXZ@x~_7ES?0O<Xv}1>LfdrX^c}t<>;Skn9+ZwV;QM1cY(S6b{GD~+=*JktIT<;6Xa-gwSBANHyFX(5*qIv=0t)0m;m9zYNkgFu`rommQX#vmHB;EDshiS7^Yq4(vx=OA!{b8xM9Nr@=EZWtC1JHF@n5BAYE<Gqh+FokgH$$!2wcbplV5ryC5}Vj1l(rW*GJ2ArG!;2R>&1N`Z|_qou?oC)f<Kk_*gL9oeJri<ig>1X#<CN(W~Xadw{5^Kd;o-bYdBMMM4rLOXMm1#OHt$4a}2tFN`z8E#uucLkc&>Y;aMx716eZM1Y9iRtd>r=z8@O;2W6TNa@1@1>Kqepbrwdss38B)F<}a+}G@C)T}OO6FdXZ>2gO={WL%-_P*qvL~hXy!>pqfWEg<QQS8=kqiV+fAb$BE+utIt_L)r|tiAHeS~n6kv_e{m6(!DZD5F$)L@6$?Q5||1;3_3lBYk#*K8x8aA(aAPiVL>NmholYy`xIfGepc@vjnG@&REgRUx*uwg)ay75L4W=U#5P4pl#>EAb;r-EJ~Y^o|5ZV=#gc8^LAptnuWVyzt@rkVKV!;`>O_d0gai$Hn)dDGc+NQB4y!L5>QlbFb|UDqQN6#SK~5AVVLu{14$Y0iPlwz1d9b}U^iIRrLv&)E~*M$z)9Jq2m631lqXG5Ev#-MX1#$nc_91aSR_#N!AetOMf`u&`#*se)$*LkJT&ZVrnf>+T{u|v9nNjZA55<gP+S%97@x}vbYXAQV*RHj{p6)PlUDIxp9}CeOna}u%WC36Jro{cwFIWwb>*mtG#^$23bB*?KwmyKF0@J!B{o4V&ncmkYady(J^~gn5(h(>nI543qdgcwhAA-!67(@}6GCu?GVQx2+eN>8z<XK>c6wFlm+nahB<qot7J-!QRC_KouI@UGg3tM6=q!M%vAFaCrhY54hB81Iuv!*^TzXp3P3Si^E7f8InK&q({p)bB{u(a2Y{)@Tp|*ZC=Nf&nq#xYQf-#oIYZYj|QW!5lsNrT^si^7~-E_oR64kRiOZ6vXT5Ls&wUT7wqu`lf^+Qru;QhUnYf&421jUFt#-G|*4V9}CO8kYQ8R?}KHKk;H@_lb@Rz^cR4!1GFV!xP3a!#QI=Le4nKXwXP>p}{Sm#4*qRL%h+On7)7R+KSfdCr}F0Sk&_E&hb5!-l{(Wz2I<9063G0KE~BmzJhyDUR!C{_3yjd&=FUxrE67k}5_GFC-9yAwX*<?fHspU!~IZlVL2Y#I|tP*X-*56R&Ts09Clu7NYz^>@b&jLBlab-w={RchN|9#eXHF$mI6~@EqK52|%jasSlfz559ORD2bCpyFaba8u>58$wLF3FWmis#>h!b%jor<otRrx-ha@T@(kC#>mQ=s&p0>hvv@gjA@8H2<P&a7Fp+5h4B(=2Ga?4c3YL9r;3`QcS!&glVlSlwlsrtg+@E=*Lie5fH#D>*|Hjvj*A1+_Vp>H8sYVl$T`53@_N2X8XU<TQ`gbfzr1K$B1XSQ*0z+uaDR;^c4h!F&m>_=hdy;Y)mBgr;pJPTmm4({Gz`&ufN}o&ZR`m2^q|^mFle5QJCvr5==)KW{i5F2^Adl|~F{mQ?_Ba2AF%Js<SCd8+MP9;*oYlfAGN<JDa_oR!EuUTS8gHry-#Xpty50`j{dd|x`N$!E>H6REauwNLM<9$FHK2EtutcWpsTn(ZiO6r)mqi<IA~<n8KDBX;%+^<Ose&RUK3%XDQKe}<Fp#V^WcrmJvr*YNbeH;QuRI`_)Xh-MR*|VZAi?S@rwegK&9=61R?410JeB|$+i?vbS70Qoy1-E?Qc(Mc08A>NcxblVF!HnAp!_n>Ajr1G66Eg%@!Ef#*FlNg+aL&VPIQlwNfbU<J@&Jgn$3-RrYeVIHl4`kcEm94>fEK+J~@su0>bwr3fZqWo%7LHYRFsoWIat{h8}fS@AR<A;cyxZk@Tv1i<!-wgoDi=xs+Spm@7L~a=JcFbdQUplLnBH5~N_Ztw~IWJI0Y-4w4btD0+Cf*4MCBvD*;3ucpb#%2-ndAmhabNs=KU(nnNwu%^eeO=+}BW7u;K-r{GQGL^s#Kuv?Zq{bqH!49-RS>gUucG6S!sFpW^b9O{QtY*_%h8KBwKPeliW#ll$>G001CYTRPgdLBj$$h3uf$v9O(PqoLnk8VT^t~RvX``G`kr<urK%|$$f1bx=pcL8U+{g9Vf{;w0u|=^ZMl$lbglp!>@C@Y7;(>*4GH%GCWBo>1uJj}oivrBdSJ{L=K^45oa<2FaP8!DYnG+`vF;d<gOkKBRXA^w~6>GA&pru%=nyyloevzcR@I{k(piNb9iN<8nRyaFuQ@xwn(4I4>2$qA*lqj&-mTJ)EZ;fXK3xQ@x<?AskJo6a`tA$@(pY-8gayAXFMh4%44{4zhzTtwYK=>0`){w(y8;l6!)3yl5o=&beG|;?sTfcU~QRlJkBe7j_#DTghR&UN2<8t1D>H&grv1^J2?QNAP7w~_#0<uSVSZl5yZ6di|Pn%K#Z!y%$Z1(Vv+cPG>d#oBhO-{li^G$%s&xk6=6cB*dZz0sMqOl7EBy9=4PI@H)w9rMM3NYm9H1^9^{jhQgy*U~8Hy_PJmfX}^G;!l*l~{sWgqx;#ReG58FUMtpML?VYHzh0u3Os=6isIvA*{AXOU4|Q|w+Eq}BCRrBN--mWC}=6>N~9koT#2b^U=X|BCO7YJdZO_E5gd`SD^#Hw4wWc+Ncu#_o=sJFpiE~-B}v+$*O5Df*zln0h6B@fie&-3rMg>mfiF-QEuK}*+rF$9Q&=`-R66Z~rXmqpcV>T=okZ5;5Bzw=Qc7%TOq|fj2thZ$0f_E>7E!<kZT}(^0&BkF&puwO&ILiIk8zL~-bob;!6lM^D+>DJOkd!8Fy!E+Uf=YFbR_09>;lhd|5sK)K;jIA!f7Z(xJ11X6=NAJl3cKr<s|7=sRL%8Cyp)^`wymO)b1({P!tP#%3wj$T_yq6cx=LvOvE3^3mtCZus?XwIe}}^SxwjYn3*j0H<5M{yDiU2!Eo*#L2XL{A_&U=1z3@KpxP}`6PdqMdi3s6WLTM3wq`V;Nr`(40JywW6Gy#HO~7bt%sj3wfsem3ioEde3QUn-7OaeY(_X^G+Z67^6Kh{T*vqAdPJv%t{3Vj9xpadWMqwj>z2`}aRTnq+NNia=Ca+9tZuHYIJ#4?nB+A?K=4Pn;spa@mpXZenieE>zSVE0~*`@8!PAm>SO`K_2oi6%$jfGI=uhyn33G+WA3zWn=xA2FWoEt3Cmx~KILO^GbYh(+Ts-UX&2oP=_C`|CxQNk)NP?Wn}kj$<j0EWU#NDivB+p5|20)bGCK{~7gZt8quX5j{`og8h;ccWQ&P#ygtJE%8f#=?|hMS@^;tBDW12zlAgxj35C&JRi+(`e_ZXGXo>8rPap5UkIeg?*8y%SzIRCpnyuSWpz5-3^gV>k00_QhW!Pln0xz&O!bC!X8wfamtvTlSwO@_``@}c_sQ5$4DY+V{DKWq0oDnM8e;-M-W6l6w@Jg%i5xU`ICr4bFYf=&cX-z$7|kLSsMX|9(<sA*_H0*Ab6&>jxkS6rkA_QDEnX*?*?z^>Kq~dDdUZSIep_}zT$Y!o87SYb_$paQ=9iWF>r+!YHYQsR)HgS`Tu=ShTTK%n53DqceUaCBA#6_QLN*uPfg&DDCW{*??!cT8Rw@H`>(PT(=V-fF9z&4S)aU!T@u`)kljTu6uM_j&hnDg1VX+K;%B<)bOB2&S`fZONKDiX)kzCcIxr-QN9Czr15w>j$R^eVn}=(6c0W3b)LjW^tpkj3nwAhiKwhbfa%xk^@owf&jAsmFm@f@KqFBgc&q1+J8p_#Jr4-1IJdq9GQnvVZLyNxn<omiwRjU>l!tx{u2e~_Aj~OR`)$~8LMIZlkfg+TS3Xq^Sp^)5g`PbD~Y<$4Ve8U~82NsSEr#7f}nK0<geTt5x@B%S;lC}ZuP_5wJZ&cPZdsc8MVrdJPO|h4UijYbbB|nNWgs$yi7fj-)<Z^bHgg~0nKl1&iYdv{84x~?qh86V`EDvrE8N<YpcF;re2NT-$IID$e%@sDKztEs_p7oj8>?Raka@a?#Oe`z$|DzHDKCAQr@S&b_K4`_vdR&bTZ(c}jtQLmZP^ZnpN=+%8>%>2N@)J9sC8h>p-=DdVN90AN*sR0|3Cj{kUr_udBfr9y?q0p@QhE2ErY~Q{B6#Jxee-{-_zTWSz*{&nyP<;t5HhS_LLdKKNgE>QXJnlaEajD7XXZyXC5ZtKbSz(e!RzB!?=%?+3p@gkkHS6$^EQE`Sf??YXQiX;=53^B0}tgFz4B8)uA+r0(^`P;wxg>Pt;y^UEjUtJ90=SyBP}L5&hx%^OCyL$3-#6)Z6dcj$e18>ce{Z-NTI>z+c<hb#E(_qJ|&}d>8Q2ekP-y#&2Z(Z59bgN5ot>snkqOOnrMj86f-)7eP3=!8UyZ;%-JrGV)_5OUrfSU4w>H*v=x#=q;|S+s?PBw@w=H$d_g=CU<Z9uL8Y!j<n<`&oWm@xL&jAi3OOYK>F5YgYG>8jX6|+%9!p=J6&S5?O9U5@=jjESu8P$X|J>35FlRy(Z%5NO4S@!l<XUv&$A4FxW&m=;vRX4PIDlyC-84@_pq|LjT-@NuMeO+986&mg^D!pEIRM6XYpRGmDdN*PCkT;k;_w}s&Q4Jq#vs_g@7@wnnxp}FK!DMVmgjdIy3fsC%DhBcgQqy~`DfGQC_ifM-?)k>+_dE`_&QsONX01jVwT9ON>6N_CnoV8k=9BvzUM&@F9kc^fJ-}o3XlLkxrsGvvTk*+wb9&m(xL_c9cXbm*t?Sc^*ap8Bb|^7w#HgM{a#J8&Yzm4JFki{PIPV&iTsx^h$P@ic}8k~1t!O=5*`~oXbKw9ebPap0#>L5T#TWL7XPoN_zul|8`fW~FCts;BR;B;akz>eI1@sfUZ>gSb4>*yHr`No#OXRb4v!Y^;&V@0ClJVs7M0hdJ*BOF_CpNi()%48Q^qX~Mg6kb1dv&WkEp7LZt5@?rxIp<^7o;eNMWvU4Hsb-we&5|S|{P&kGMxAKU9~Uo4HBDz-&`ri=LuU4^z)}kq30LlDX%F9-;)!ZMPy`b)P46ycG#=&_u<3D$}k3M^LEg{gAIg^(cJ0I@sI8ZiyPN6yHrJ6kZm#B2Z}!qGbpD;>+8<`wUgaqwPSD=8~Xz(aLm14hEa5CCyG*n-mEK`TSc#7~iF#tBOr*X-`|J(4WpR>_fufTp>|c!Odhr5pZF~7{gzn{!ftdIf{EyA*nLbsi{6z>5_MwL0YEM1_PL%zh4^Ly#7S4deu@w(L+*oQO&0q>6G+_02`(sK__3M_;%SQ9TzVsF_$Z~<%QWNCEufJ2oZd2%$yAXgV>$NCZOqk{oWmZF-brh((282zh+?n6C7<7^I)zO7!Lz#JBW2{(fc6sZ2+?vV9Am@#h#V&7Yv?CF<}^eLIi5g3fk($`}yT<x^rcwi$oyVwAHtoUn?PnnB<Sanmn=$HSs#*`E?sz?3k?G_Vr#2hlmFI`kq5-9daC+ksu6B15Xh8e^4k{B3Q$(EGU(PIPjBxg5yc!X@4x)MlQGkw#<m41ds<SWB5ZHAn=4}+$GXB3L_x^F*{&0M}s`Z<^x8_+h4a&_Xbk)1t<q)i}Zy_rlA1LluK2ads!9&f-IuK_|d^sVO-4Hmg-^%);l%_vYQ2p_g@}OFl{P#Hv9{oETzEGg2H#vMmfm3MQy@-E`t!P1;{`PDd&#!#IfAAKhPA7k3kp8=9U&CM#8IkYoxZkTaqL$M_a;)^bxa58JlDwANe-yq0L<B<4h$Znw0l02aC_hI(M;hxk8w`j$Ek<AgSVrCq!C6hB!Cj`-?MVqyTh7wuv4_AH@+$mg1g!n1Zj^{GN*VbTCck@^xOxDapa>NEfob&BEP*gN*|O9-3#^(n;hV{XOo3KJ&7s%{4xnlI|j+Pq?;}Lq|x`-0S2ED@SmGwbI>dwG`4(2|Kcj6!Ycl0elfOO!*A>s~e-`RYxf_CBWg*V?=e!Ayu5<hJtY-1(mK0?kd%$cGlboKM}-ew%VdFxu<thHP8hqpiCZsIY4+w&Ou)dlLHwDsHD_wLx&N@AA=EYUSJ|JK@}5|+|-xKrDP^CN^J_&fe1U?kw~owB2hwKoiU4~Ak9arLz@#aXSdmFYItwlQG<J9t7i>`lMfTVNEV_x`oc?Inhtw_B+m`7AB;|`XNpxj^8cfB9)^y$GNnrngYTdv?X5=~R;un%ma2}da_}Y@K6n{dI5t-VBx9Gty-UdL+gE)^0W2FxQVi9~pVy$DeVbSwQHS#kVM+pIFJ#8NR6-KYR#m5?%uCC@Lo>M7>ko;2BylcXYX|Ffp>s1Cu(+SGd&PBeE?nqEkWOZ9r3eGiQqww+Kjc1t5kDBUH&R@}b#Wpj)?hgPT9QM4gitm(by}bn;>Vrzqh0_cJsl}I91R_al-_CrYT|dN?P0(<e;8ipu`AmF<uHvq6JrIX>BcS&5R%g%sTxdI!cMhbkkepU$N|NQfCHyXw}i#|1O*H&sebE;08d)Hm}TeS2waz^f;|Ex%SSB?L~lU7v<}!aHxBd#TkE%HSzjQM6`H-kFt<i25;dp6El0GqN$ukeEK`f2aT^lVa77d_+9ePN3a25|`aeYSUL1;ad0K-yFxSC|!Jl*uF+5qc@PaO)Q#xzNS2bsRi9pok-cXnee*GAbgb_GD&*Hi%c@8AgZK0UK&5f}RkVD9R(2IT3Sd&Hk1cSueWrD*_L73eJ_a*to-zg~Ky+IYG&#WCM&@SK7wC1Q_Dy{(|eE)77AZ=K6gyPh_L86MQSY1Fg^W;A}l=h;F{%TE3d5Wkk33m^0#P2{0h<itKQZalRR)5O-0PTAv+v{tZeU3nHuyEg2jv*o#gH=2qpix<|$bO{W7=&!s8%YFHB82}!{F?=%{}FDE1mf1Vp`#x%#+x;2ibGGFU@xafRjnCW&fH-V7K@hr`0kzjA<XZ{m+PWr7Hp_hgk5k`S+}9V(Kajca$Etw;(Y>B`jCI7z9YfM@+S8wc4T3NkS)UwJ=a1Z*9o<p70-!T(;I|FAceU;P0*R=y~IPHe%mt6g#3kusTvH$n4!&&VsTX2{Gl?*ZUv<FqT4elwqtz|(;QEv&p-Z~7wgdwJBRH*HtUS!JEW9xf?70{$oBzP1VY$p*EiA5r!tOoqq0F)b&<>iKq{pe9H|G`TIB@Pc>lfHn7VdAS}aJIps9D#f&2IefS70eueOv9f$obPm>_A#((`B;VWS<nh_6Nn4tgQ|y9N6j5=g3;C*CF0qc>?rxehEB?HxwFNWjG^_)l@f5|AV7(n-ss6rN~W+gzrtvRt>YOZ=05s}cKG`sKnAWZOqhbLG+sP3&=38pN_z!d4Vu{i$yMdADQR<!P%8K@BfQ`I{{yhafxLw6_^YukEU}kJ_OZo-Kn2n+4H&Fsz>DNn)9j*dk?$N0s31voI;&jnR2bzeyzlLSDC(CJt0i)SSD^!0|-PZ17f@p;t0&-&Qh>6m|Ws24Uv}FjwTzUwl-asYh2GZW6?k7F0k|?|{R&j`-%J4dHVO*o-wytNQ^a$Y3}rOf8U%Dn95dHLeT<^d3y(8MJ}&KQ?Uw21OBZ1CTyGx|Lj7Lu(Saykt$SU28*(QRrnjyxLPE${qIIsyB7vTy&T(oLCAek%yyCU4$I}$?<hS6beC*`ttjr4DKC<5{Hw~@T$>>06l2?nr^pLL4Do(eEW~B?V8|}1yg$<1ok+Cc+(WoE-ZaSDP`wbOcK2q_Q6b5(t?9W9W=CUl@b_#|KukiHit8f+aUV{VMel8Ch&R&1%{FYn6Z)R5f=^O3(UrLEr_{JtT|0N>;Htb0XW903PUjGD=858b?FfOUa|mbxQ1=~gJTRvVn)Cu(c7>{-aMeu=DE2L9(wn3(5eyTd5iUDgzs@OOlhVFm|w}+<8@YRqZ+{70_Zrh#SSRr@#IxCV5mYzJ)FNWs=&kI4!+|n>MKOP@R>NQ@fY_>8H$dz09{U+QzqgJ8%Tsff|zYur$E;%(vwBI*#!UfY?2-dK0s_aGA0l_WRF05D<-AVLFf08d2xotc;%>7O*k+{KlR^6Ku8j0k0yX_J?s3Myz3iRUWn}i#<HbuN!WGYK>QZgTphp<yyh?cv@~obn+W^YW|;LoZ3L-FKkmJ2Mv8xE3bt73;t{-rA!9BCr(Nknhb}AR2!tp_sHqn7?`lZ^J(k<oYs30M^-iO;3~Sr?L&C;=&j`1zUO%&E;2xPyKwEnM0yrnUh``|T(+^`gCa)xuPjZwe26+Z1kuctQrZME<wG(rmD;{)jQ>&cBvoV@l9Uw|N87A;3y+YmGBwJA%hj54?r2M?AIjdfvB&k4gV~u;)by_22g_Nojoo4iTAmb>W%QV<xRL6}r*Y4}HJP}G5^Wb9+7tFtt8$rm*w@OJqI|FB+!244aD0m*>0%~P`FS6S^->D;QpnOf@C2w-33>xkTbMzscq|9sX(Df2^(J;g*6)2$TKyY+|UGPcKT5^iKHd2vzDRM_inw8Aj_<VI_^;`7#;_zmqzz+JC0F+DrqTDP%HqEV=I=C=x+Fn^_O4-0v(7Vt}fp(YmHYl6M$-tr5=5-s!bg)JVc+qn0XF2@#uP-^$$XHjDCN+QGxTzs*MHI?oGM7MnZ^$_X)=q)yT34qY*-cHKNuOTBU_8vTdAXn(M6{MYoH9!muAEslaAmAp82co~!192dmTv*kKMy6dtk%&@&}18?HZIn_H}qP2A``Bd6M#^C0;*RfNI=3qPFLpQY?coUSTm4X`HL5J5rjN_Say(5M%)`<JB<SbBMxB8#`2=gh;RTDtMG7_iCMwLGeFHAFtx#YZ7{%_px|Rvze{qV>ItnAu%~;YrkX$Dxfi0FUU3YapSWl4O`u9}|Kwm>Tj-Zy5XM(<(+<4gi3n_w1m3G!qI2X&1^IvTpI=!i!n%+c<*p%M!Qlm`ZAaVNeET5~_}9UMMk_ZGn-cMsAs`G@IQj>Sq86r}@<n9QY1A1~^px%WnkWRaO$Cd>eVv$+x>I%nXa>~AG`i%}Is)MhHat~?!V<a>R2xPLw{QXd$xxT{)#b#SlUm=FmRjh(B-=trm+F0e$b_(!BI?}NSkNY)s#bYP^opAOns!;pvNb}rW9tncjltR&OvgwFo}hr;3@GghJm3%)FC2b9VjC0An!d}@Rd!;2+W?MPiKm`<B_FsR|MInzqS9h4;g_oj^QrJZ8~2!ac&CbfKVcQFxYk6=%MY;-!nnS>@&-c5T*4|$?HBJ@+A_cZ*t$o)kO!y~Lcq5Y?3zCto&&bf=$Sovj_gOKNuC_$E=g-#p2JO&>PTrVfmS^-0Y)}e3D>q$M}?gAPI7J0INuiwrecW)Tba#5zWlI2*4EZ;)6y~$w9vK5vBmkpi?c$GVH(hFc~Q{=gLcgb=TIt_>rc3$vrZ~wG=7CKJADi+5i8nTG-6!H6)jJXu-K^}NktZj30&}Kl~kQUI}F6q(@o#|#XEYKX7I+gqeVVNNqR*@u?kXZsu7`b%ZmO)Ha>fR;k;1byxfCedu!|;S@q(TKp+7357Z#F&x;*^b0eFU8V!b^0Y6F#5s<0J`W%1{yloUyMth=oF>~Z=R$5XKMy-mdl$;?~?w$kxo57R8c1Q(qU0SxNK$b&Ch`AY?w*ei4wmc5z<T2c)Q}}oOz@bygn<l6Ax>6NzUI0t)#lTCTl3Xv)As^(Au%Hm>J;Fl;S5DUKP)$3hxT;_?bhVCRTxmA}c9}kTbg2vPQtc*!UKMECm+_lMW5a$+Rj^d6&Qk)H;irKmkz{Ok6LTLn0bp|7gWd<pLk_BrDWE_k)Sn3%4EwG;fz#)CEYJ?mKu`H~wveZ2Ip|A>aS4jNv~8Ck)g?q|L>L{&1uzQ{tU^(13s;6}NLijeU^7crby?(fKpWLCiTKHrADuD=b#E4)SK<8#ycTkwO)wexvro*j$SpOXLHsWDeBRP}vc<t{9s!hL`h&}JH#4l9hEFKU{Jqd7LebyXU{Ew{a2DjD)@Xd_^P+nYaO_~Le=o=O-q0W4BDqSpUa5PHKnxn4u5Arslpuu2+OWp{DZ~7D!c=g<83~ulS_4rPr4dj_rlfz~egT?rU<m{zpgRIK;<~U6tQ|6zv1OqQMC58cyGJ0_xWUz&t0V5~nyA?8PA@aE$i+XcJx$)}tvk4j_h|n8jM|#)sG8F31R0U`Wq9+gXM7fB%$B?6QUX3Pf>jFc2-$f}dn+V1n^8%Hi;$rM6%_%lZU>^t5toA7;9S;!Lw|+z@ZC$@Tr?6gk*Nh}P6NLWRUv7F&niEW6`oIYM5=tKvu`M>145xjYV+#Qucy0_HfPmrwQPn4jG7(58oWIfl7?L(HAvJ_?Nzxx%u3f}kJJ0pC384bV~R3w*ro8~wYK3u9tk`BAgmrc>6xcDl$`Q{bMkm(?GDvERtKXYnInz&E7d&V>^#Kgvx*6{VOUSXdi+F-lCYsw-jSMEU&&nsrWOE6`eshaI0>##n=-pW>YLsgRU1A;rKL3X90}n-Os8~Vw`8r7b$ldT+phigd`;;HH7M-`nYiU0)mTYb>nOTKSfzg1bBU7cSX=knRuIpe*dhKY6LC@PqDA0cCAJ9&YmTlFV8r%em^7DqFu7ts6!WzhsUJK<Aw&d#oC~;GN3wh!nbN~6r^Z<Rgkeyr6k~B43lp;7fxszA#5UO;I{&e{?A@{o-pw+HKLI`X5Nsj(BA)*#98`c}ak=01={MDvjXny;A^!KqCUVp3P2{-GLVXi(pb-26p?Pz$@4k#<5B2bbi`Q>iSO6}Is`o@F4wA6JZ709wmM|eAZC{pI*rag)!<DB`jKOrbt<bc)LK1B^_s^oGH;*`=)aiSPyx}fah<d?lHGOr-268WkS^J$`{b|7P!y4wW5V;RDtO`W3926zatB(u~g^ZFQczq|-h33<uMd?ja!tt2HPHmKa{BcUS9%KR+8Uk7gobN8mcFE59@1wugVT+Tof_xw!SuP4+adtolBSQ(8Db5UJlCx!;Eh0(~Jb2v#+h)fs)00XuIe{6P^8_Ag@=atA(LsKbSRikH&Hq6&%nO}(oga;`B5TI^XKv<rNcj+Xc~igd79sUVi570Aw6e)k3wk=BuCQ)F>aJ;~Tv}D)SxM$$^^OFT8=~Ls=?7&L3tlj+(;G(i>xW?$J`nkFl)}3TB74R&f=y;uuJo&o$K&kTxWvfCR&njp^;)S2Vs<ojI*SMCno-5Xm?QtQ9`wHAQ6>98l!LveM%sS1=Z26bQ5q;w(S&lsx@uOirtj?h!b0=O@*-DThf~It14jv=Is_7K{!TCMW<I0ogiJZRACkrR^(1Uv30Y%!^=mqENEJRz$7>D}FG{(PAo9XmjayEm@}d6V$`#9K+U7^elZaQ*gGMTI8DWg+zyw1~Wr@0H)5b>VCJ1hqw<=0n^$Qe)V7=6nS*Sl{r5iZ12Pa2@rES_t*;PlVpQ<WT?J)XrOCr6W=0{!pQB<eP_17mQ%wyq>2rRT2ty!!53az6<)Ru^V4LiGKLVn2l^mK=Y)bllC#RoQFAu}<?rCF@YdHWc)U(z7M+`~P;BhuJPH!k3JKA%}88go;*qG%I|hn*IF<ie^`f@4{Ug6aRMULKPqV$HuA;Ctd5!d_p2j`u*QcIp7e2o~(Q(~d$=URa#ka>=VNPQTsD)Q%`(?!Kju2SyljJP>-tK5%RIT~~J-B3vX6ls=s>6b{h59K`s9rs4Jz5YCG9z%QZ)!--KyV&k+Xr;?aJKM&1f^~m6{{eZp);9=;)A7CA7WmBB1rT4{wgYKZDMK@v6Kh{oqe8U~X9@vwT!$u}YxjNA}`Y7;la*zDMwV6)_^PcLQd9tH#h0Y(Hf>cW>gh`A)=<$`$zqY{XzUBN5Hvb_?uuhQNgWvJ6&e@&V1Yd^h=9o#}=#cG;=0c=K8F0ufCE>{;Q4N8as>l@XAbxNM^xjp&vM&`h&xgH!Gs#|S4*q$G&#RmfPdFpP=I6sNLk##$Npfqs9N`tvK&(2Q+sMwYfW7kvbo?Bqq-?Zjfc#aU5IC%tqJ(g7yfBz-=O3VOJ@o9P2#zcSq}xYJSqS>|HZR=#?#o@@kCy0GMtWC!xQ^A_&$004k>-V8>CmoOn|kTl)za#yS+SnAfYlii|MxNdw^zB|j$^19q?MS{Q8TDh5E|B%RJI(IP$wF+%&eKhAW`$Icj3nL{2+da6*#C2CY6I9tuPN8RIMZ+KekQj%%uAW8SQ@Nlh&b*#oG9?TTr&_>kW5@pvYk>ZUeoEKynZ~)cz({#}hfd0#f5+rBNnY>ulK1=arRC2bKWuZ7M5->Q1xo&R_z__U0YJ;tn)TAbn1}1KfOx%?OurT}P0iBIH<K`Up2O-P9yEt)H&y=iCua@oLR<pDjeh!B<%5QaYh3DVsO>_r{$m#l-}!!uAd^@Oxy02oxK>&Cn-S{YO4nHA_!8T?Q$gKxm;3M(TNYhwjE4&YQus!}i5&2Vb78dd6~DT|4ykzGLoVw)g^#iDuf~(<0xhHD0y8>&4X08WEv=5*2)g`o_{#Nw1b0+l0SxLk`xM#W3hKU5yL8<6NP`UWAb!*e<9uR9K>o<4P7QzGab?o$=ZnMTUWDbyrd@0+wKL?GFM7$qpSrX53EL;UcIGXN`9<w{5^#+^;L`+$wuzQ;>;^x{Fk+#5EunBvqdl8R@|>QO{Y_ruQ*&z042S<a&_p7!ZP3X9rZIeO1xBk#JH)FEka`G35&`WfHR~+jiHdn4Kcssh|8i1*kp$Df41D03!u!cRbb6!N*;J8nT3+kFxZhOC3$1%{dwUguIK_P||N23u?Ky=jhU++&!10NG8WXjTCOYXXzaJmr)Yxmj#w2S=_Tivz)a+IwTvTL<h0kP=T<anicv&SF6VCfrim66H#&DPH;!YV`&SefyI;oSxUs>G06>5m#{(ULP3v-d!p9jnPh@7YB!||*Iie*2S>MMB6)f;G~+Va(E@0cURG)mxGRV}d*gFj+WO~7^PR-fq0I<e(FsQ9r<ZM!*F_z*L!Y-cw03-hfH_BFm^~|HD$8q{LTAM`#Eg5pE_|FrO_%^NI^YAgzMLb*65ePvFIdfOyS}-Sz<^yI5a-kL7NiM4l~I@GzMG37HHwue!mGZX#@0o4BOb4ndKZ)!n&5+7gQb6?afzn~>lvUSd~6{}u%0ekTw$B@wPb+z<Lampe<aCv&o2Tx^<{-WIkc4Bn|{}ZlBG;i$=M%qn36Pc8YqJ&de9EvQ7ZIaM+NDMazAsly%i7$7+<oaQB;Mx%&W^;&rsuFsmSp4DJa>oJF@-!m)#f8T?KGrQ-=x9*F>5>PrPldIL(Z*o3a;EbVf_<Vn$d9z-Df_PmD(@b}nxl5P)cTiXN@AVk1naX>PO!SW*P+&nVQC<)(mGNm;SCDG6xTOdGjPWi4fRFrOHl_>?RE27H`1sa`;bQyGDe{c>G8_)f&i%~EAL|Lou%p=6+~`j88Nk{phSj1yy0x|{8ox^o-n!Rovb!0A_a{|8unr16}+ZjLqYXAf;7O|of<!#B50t+Jnp+HSA!=m{&|bal@zE%R#)NI6bSDix9A7t~bX&|QzH@54dvyXp#Ify@okpPCzLDl74ziWjoeP5b!hqQn{;DS`F!SO7Jgr9rrW24?wHiJ!rKp;+WfNPz6LnPW7Bo&drI2s>if1gZeOY(P#rY-K~yQVv0z-TI6aI-?+pQY5Vcm)gIW!iH09dZ`XXj<KbCM~m{^-LS7I13R%4$*>IZdDg4;oww2{isBMAT?DUd^sx%w+*zJ*f7!)ZIt6MJ#D5aA)Wmzi>U(cKshPNe*h3_xD&{?ci00w<P~}eie?6ZK*)U+pz?xt1huUo(FM<-#I#=CsV%C&TzB9KmwDWC6SZHP|+xg1pmf7e}NUj+CLC<Jq5Z)+(7Bz`I=@GbJ^F6e+VxJZVKpPWhp^`j|N=(L~ESsKlxFq-u0V$H<uDlLcDx%>WdvWiQ(gHY@3R)Q|hlkP4bA0?&N*55KB()t+B*Ho=slA-01n)i(7DZSCG+}zMny{Gw>qqjs&eW9LfGm4~JwO)66PFF{-Zp|m0EGMG+h<5{d#SMY!5S|N$ZZ;6!_<N^f`JHl4q)z9R7_V`N>);3zpP}xZs%=`=vwrbiCY}~D{wciI2I&G;D9iUer!=t|6K<y+UTV!_+Y(;p=KZ;8(AcBgTAl4&3Z6anCi+zk&zu{=cHc6KY3P`-L_}+Xen(g#uOs$`-c-;v3Z6Pw%S=#9@c+ga@6~s@F7Ls!5UQk%MR&+e_jKNAT7o4`F)Ve8BteF^rrbvQuhu<YVY+c*puI99k7xh6=>BQz<QpOUU4sI?*2*;9yW;e4v+)Re`f;|m(rGZ(fv~17`Pxa+m<aU&?Y=@@3)a`g_ng1)<|AO61yOap7Zq*{szhqyy1dH1V_bzKZM1r8RIxMTMv&b4@L$B-k?)&gJ|V-NVOsPBQ^F4M+zmzjBk^8WsIkleV3(dF7f2R#;{4xd!hh&*KbqJUY(j*Q;G^&F!6N0l4}S|-sBtb=6XM7hzyYD=5#KM!Fapc!h-BWx$?0)*@$s3?w!k?=q4S^%;UzUf+#58CXaCC1V^T1#OzL!Qy-l@j$>)Y*W;1p!axVO`vQ0LkFQrjr*Jvmw>JFdl0a-*-zlVAjY+G)Z}6<+%A65~q|Zg&LHK{KNgyv$6p}W@aN(zo2f+*x2OQW^v74fhn)pfC2>>inK}lb<n1cPb3G`K(=~&zxXF>J|n`qmco@eLC`xscE`Lfa?=;0{lvp|C?{At7<`1^Zqa<O`ou>Di80~)YE&VY~iKgl0cnh&-hCf7qUCmCo}X;-8Mjk?e}BRa)$H~%#Er@|@XC!vIp5FDvShT>$Oj^*?i9x<v<ix^F-l6j@uE5K296pz>;&bfzhPE>CO(2`&dUiyYd=>^tvoKq#98=ElW(uEH#bjVZaqH&$zh7_JIZ=U{VyXJ^g$M~a=6zb(|NE}4I6SmF!SVOAGy6PJ8O@H-#;W-L@kjWydpggx!oK6X%JQ}9JkO-kUTav(B^jL36I)+>07EaX-s06iCfmY3|xde+!B&e19uQz8DYS@<oi?6q_AbXv;CgMjINk{BH5+T27NaI`$*^&^KHvyL-Cc)RQf9hzgWq3yr*lU7-eJcovbSMN0k3*JJK@Jp;x=Vn)E2w+pNZgKy8JmQBnj$FTa%XcjiNl`kfI#!(M<2MHL@wXZkPZ_>uapS_0?Vk$7#BONJ42VecuD1mI@;?%;)l%9n}`D495R#+MHqpfPi$yP7y;_c@s-bHV#MLr^+Q>qfEIz>>4Nuu$eIJi+sHGE58WxD7bcUCRmwiD-P7qK6!qQ1|AA(32i$8aW3eu&b)ref8ojo^X)ZJJZ`odYbN0f(Rit?%5z<P1nG>8^sYBT4dtY}1;ViBR2tp$PnX~6M$fsFM<!0|zo^@|i3sna?b$C%7AWqUI)OUi*8yoTZc3$OtZSH8V&_g~|fSd>vgx`{*nDTL5fkMevu*w;&l+3#rok7F~HR7Lik87u6qpLo>=%vC(xQWrza(*kNhj+x2Og{MuJ0G}FpL%m=bE?TJUEWqM`Bs%`_~tl_fTGf7cC*hCotaK_NXpB?sidcVdW!s+nu+Wy^gR%H1~N7coLb3Ev$gUT=dUEfnH66EDD7mi*AzU80EE+&v@0k8ml6S(7!{8EGNSQI_B`J6azaJ>H?Jp{XWCmRyDv%G96Q5MY6xRbji~<6#&TS4qOvYr);WKe9Y>O2oh{33PPBBVxLt~O^KEsZ;@gB3Gv9Rcwg?sKO5GPgSmVe@W0&WQuE;NdEJd+$WM*T<_8k>KB^l{pTIN`YE^<JsR@~PinJeX7AvG?T(5k-~St_J=v0|T3mIC-F(*&$z{Dgr39#IcE`>ikP&ybziU@T_Tdz;?P&J9<hlSD=;RmndwRilF}%=rQjH(LP8?{-GfM;<Y;EwjY_nidm~g%#Jv7r---<*T#FMOXUYut$|q^fsQ&hQLqa*^^$5m&{Qu4OdGLmDfxC4h_+Pz9ee@0RGL@E+8*0u_Gg&@6wk)ziH=cuc^3bDRjy1ID`JRvXH{-;tnaQrv^4PAaqAsW3{C^s{H^2^ds@+gw|RN1mu3pgWw{a#Y?c|L&eS;G?nw;4uwJ3%KRs2fDYn#YPizSHLT*sL-LouIKbxA@Ey6UR=b@tk&eQSZw*Rfrn^W}uYc7-s53r(Ba{B0f4FQz@s@2CqTrcJXMtN84TK&f#yr1Z?R*6lEYxG2JdgtU*C9CaZih`VxBblWD=p~jl)DU^!xB3vQ1`s>Ko*C9#0-he)8L%Y4POxo2?-mLl`gol^0q=ijV?6`)_HE1E%jj4JTh46AFu@sPH~nKNiMj+YnofGc={?CN)jQ1rg9lTX>>(AHd*~@NKuxM)sjbpx9HJlqY4c`m4Ewq|G<kZPe<s^fE^S0qViegY^XRJ+NoeBSRHkKzXYq{tccgh1^%kd1;i>}95CKB%FJt<o|>ebm)0HK^wbyviBzNwQv76KQ}6bqGelK*6SHS^8e4{+4d5qOk9Yq_+XNZkQ{1gG(p<5Ep^7D7Q%1&w$%budzFh)r^a|ZHg;)<5<hth+U0Qzrco3uae3CDr6?7c<Eu0PywElxajV+?%D@Rni5tu2`Opi4#+qfwo=$iB<RgeZcN`^Ji0P!3vj<2Ad74r%jvyq|^SF@^@qWrBCQj2?^IUFL4J<@qQ<wKx37W7Z%J0}%2=13rXo6;84r6mzr`CjB3=bU81a4Vt2N5?yPl-U;C17O~8?Jb5X-*tb3VA=VmK1$?#1HV^CF0y!{;$P5wMX9D0Y}QP&@v#L5%eCgocs(9Bm)InOzFSR9?cxRXy!jGSZ*au>R32rlS(bt(?2y~-gWsu|3P4KGSNKsNktG?ydiy(FfaqyAHUzEFwCPI#nyuv63-{=vSwaG~gmPNG<SI<twSdDdTR`-yu@KK@brNDMiUayEf54-oiFhxHy7IJ|20sVN8N_nmClPR9ISGJ<T8W7XrOw9gy(c8PIj{WzNdzsH0>aE^`EKRcqcR}|<fAQ&qM7Q8x|`VY<IpweOKu_v<}sc%b`$#ZdHTVP;A|<a<*;9T2n>Iw$Y8(_R+k|zxS+md=Y+kGv_3j<&lzxaHBIn;A(>f%SPaaeO3>S;M9Oj#JV9g$w&qvEh;L~z1CUBNS4*cd$<l$m`5zca>z>LHZkFN#70By`4>JTr*bZIcFc*r%w?rIqi0rSNrgZ4v(@sS^BOvg^e<!bsGQuTE{}~dG$HoI%WnHz5tOu(t$WnzhO7<tqBNm64!q$sS+yD8r87hS-6VtQ{3rMzOZ#y5^Ulik%>BdCQGvP_P0QW8~#LE39Akd3W`Amb{1A&VUG@A;>pa$@xE03~lw61KC0t7V+hpr9d8g3JSWen_2^HUo|rau`m)aK$kliXo0hbF$RBcw_6v>?W11&bL`C+AzxTBat0PFrkY39o#D*y~2yr)+Dpa#BAhMkt~K2k(1o6u^Oy9K)G08cEZXvsU}dB9#6DOHZb|=3KD6|ASa`$ISxa7sxI$ammpI%CY%#`iur~*Id3wBxyuth)LhaH6Hw@LvP8u1{LcA%eI(AH-~!%_}dJ^5IKM3aSYa3v%5qWy=g@V4v((lCoH6klkOw~j5Yh;3(1q|56`VsooN-4b&9-$g&~>OCOzGaY(dB)l#tArXTiSA8*N^6PCiptc%9Foxh+${-HNd3NT_(WVjM5mU4WqN!iI?sPUi}~PoPj9V@-;gPtGH*?eM00my8g07=k)BU5K#MSjkbfW!r>cHzMptF0U}7ko=_2lbg%XDoIreUo8Cd>Ze7RLfwcEN*`SGaUhzSem+J;J_FDSe4`F}+EBWfePyVH%HE+@LD1M#-^f?IeD<v&kqI^SB46V~!d5#^%d0fxH7NsfkQ!Y)M>32y`Y~@4o|^^R8##69Ce`tiWhly9p5?T}ZyP8shj+(RnsOPwK&#0b7!pLQ&30W&r3L>Xg@|U7XC}zwA1HVf(sEJZ;-AqKtD<0-ce*BR{8xm)f&>_2fk<1iK(JG8A^NUSDVn3Evw~`xEdcCC#`!4)q?DPE=TXPpS@0bYFe<$~ED}A~tIy#uhQ3K6Hi#k1KwG65EGUo$YA78beIDC1j;eK#E32UFnHs=9$!HA<+-;{VT`q(}SJl*DsXa>>%Y|tfL?b}3(4|W2?3>!*O`f9S5eF68nNg~g2jX3QE5MbNm$abf2l7chE%>qxWrlBEdxP)1lOVizF%ZE!Q-lWb$Jy2kvcqpVY84~fY|uC5>HbEs?k|z|*&Lh3evv1iamHOwaqFmY8*vaW<5RggXn8&?OC1ExnXzHHLF7W~LY#(+2U0i|-)hfw;mqayq%O`2lt&kpX{?gjDx}TUIgnxE)ya)WJ`Ef#q_=Q2ph910lR)&z;)Qp3c_`lrc!GH)@cx_E231HFU=YKvhp(I=9rUyrk39ADPKhM>gyExBXj2;b8Nq4tMZp4DJ+5-c`4ZRiK)Vh?v#Mc*H&p^{A5(&LuO7$=pW$*J1T3Xi5yZ%I86R=heEp{l{AT@i(6ciqY0ilO?Dqn-h<ZqFmVO?JN!;+~R0DR5R1rq_?_@QtP$z&jLZ?1d#b6i<!Ww(=2F|p$(obmQoU0L>3i=V3o$f@)*v{5>gcwvdMxu+Q3wN?~4NSF)rta5-+6z$+!k!kv?^#ht{#WZxGQXC!1&+pgBg>wbX0tKe0|Ymg0g6@rk?f{_sq#mT=T{$C<`qFNG8LPy6t+~*fWU~CwRNVC?56dlVTKnbCn*Dc%WdL^p@#=v^<k3|9IZ})c-Jw44kxXBhM8JsQN=_&^|XNq+_u~wxy-_-L8n#L@yv#$a$q*CFTjEfGn2wDEHCIq;NP~s#a$4qd+zDbzpEpH{E7~S_Mw#hPDfvk7|=oP7@vCH+(zNb=D2Vw`Ao2dtJ=82{H|}{zzqQU|MfQzrSA16X#*|4k0(i#D($|yoifcl{scq>I<0XUHyBwc7<1r<0)V@l1oB8L9dT>>(1(yK{WTadn}k)rVZ1Z(lX-~p_F@EWQkrgjCIT8#9E<gY4V;T`3tL=afdey-v;kx&QQqmpO>2r%Fslw_vuI-P;e2iQi>U%9jK>TBD}<yn&VnN}=`S795oqhE2t3c%WGfQecOsh)t+JV$ckKg3H`JJB22>=^8*P%;EEQ(E6Wl|{qbFNQ0c(0t;QU17JbU9P!v}g~@F8|Gb+Wij=5fT%YVL?#atFM5D40F)WezZ*DB!aloD2LSV+rp7MZdbU7#V4t2V#&@$_Qhg99hXYDfE}r;+ZDYUJR)n_hreK@+H#5IfVPFiJ1v3--mjZI4I%WWlkZqYuy3kwe*uBu?j&E*P)<?%SK*{_9S^7N(oZUs~njD*$IHR5Wp6VopPYsZP(3Ue4t05_3Rp0;+7Lc^I>U9Ie$Ds^HE{Z1oHpr|Hm0C4o>TQJaZYcg%+e8@o-d**DZ9y+M97KMa4Z;LGYX}RKTF|8?DxEKxpN_B#A}(d&Cp^QD9CxzxgP?xZs92zH7&M_)jNTO@PWZ?jV>{sa>dcSkpzfRD|*NgNNc5B}om>-h^XBF)yIkBn*$)G*W6`i5E*T3xPo{45m=@JD$vQbX>`lHGot)z7a%qk^ll8K#oD>KA3l7UVRhHd=M15N(cApOEvEiE72_|6l;QT4rY3JTjm7?5z~^tClJI8$R4t9dA{5V)8?_LmZ_{&k=;11;!88D?Y*z>Vqn{`M!<7r#nE~7TjIl8DJEbu6uga`gN<I3<sYd!r69y<Do(!15USXC_iJ~-Z^Y?+IGkt_zXy=NUO!LmZsVXi6#jEg0^t;t{PkW)Itzwtqk?7jG};_BqvMsUA`-~I-7xe~$hWGr+}?}F!knxD64^6a-WyAuF<b!F;Se~hrBy!OV)<U;PspP+Jv5xWgMv(P5~%Vjom)0Uk3!S#ZAypSAS^*$w>%WoYDJy}bK4oXmZKWyZMvY7I8$F)$Vt^q1ErxchWxG4GiYjRfxo<klR|&?B<OeMTfmVB#Bx)Nb`z>}ac&d(83fvXdh2^g5QDkw)-lqx!3CFX@XX>1H69Z(IA9xYH@~g1JL1xLu4TqSd00-YURNdzNvTx~9;7J_XH$oj^*@~P3s^m%I*kc;a`;?zJv4oZ5rnQ37v%dI+ZCa);?uu(!vXm51;W7D2PbzqI$3*H{2R{rDGILFL#>Yko@kv3^4%aqI1ZyPiaK595||p4Z@LcW*Wi+QBHd+Hx?R!DNg~E#at2^XJ2F&vk^`~Aw^PBA8alHMK{L9iL}>(Dx%2(I03$8?CQi=x&^^N)oc25Q!E;VUHM!3-AV}Brz()yD9%+q)(h!kHPlG%6amw4%<v9l&5U#s#H(ys0mLypCp#bRHCN0gM)GPcq18{JxdX|M#B)i^>1~fFt%!Zk5Oni8t7UN2eKvl|7t$*`#g0k1CF#Xf*@Yo59Q>`?^9v*7=0rA8>4^6JzXgg9WJaC{6%6>OUj{D}wr%MeT$76qQN92j&L_o=B<uBQA9li;R_KQwZ4y4!8Wc<#YG@yP@m~gq2BfaQB=o1Jw4!Sm-8VdoCxx(aU`qGKB#kLU~Lh<#&wv?N47mT}=eo{j@381tk1&#iMYeScX$Qi_t+wMo+Q(X!9qu+k6%!0vRufHB)p~U!uGKLaE>N*q3DB?y583bplZ;~L66XCVS7A|vRh>}JPV-AK2LN65JX-tmiIC`qL0krsw<aFOa?Vey_-uVk$Sa9bE<B8Sj^vVAP+pVcObODj=@%6xiE`<CwsHre~h==J`*6wHv(BB<?)%>$zV4dOQFqjLu!X(*>M~}FY|DBh-C#IFnAupIHdjq<-Q%vYy>H>`2M(4fw>B1B2;!uBGNWbNsPJzU0ai413RH)aPX*nr7zZ#qxSE-gMS%`|0+m352ts<;r@K|nAwaC9SGRJx2jXl)!cpN7b`QD&G-$vg8g6k^+gv%V^Xafl#WTUp*Ce7|Wu9kvejBOGEJ;&$+RyBUIX;zMdc~4zeN@_#PBRN-K9{wTfLaRhzC@~Q3P6S#DF>Lsgo$z><3fF>5_pF32@>~H|$@O-6qR7P3M>)^zx>ph%K%gV;W@!9rsBGp^Yi6*8Vs5(OpU5M(QFGH$BN-qul|OL!V-e~|J1y@=4aJnXrjZx#Ag!;uOjCA?5mFapp;Qv;)*0V2fx!;4HkuHBm#6M3p}U#I^a7Y(7f8*#pkfN7!fCp2AwiE12pieaVIVE^PFr{}ofhwnbLHarMrtpvCODL(z!UQzIZt7|ObL6R=pe(rlAMhVwK;XND*Grw&b+@wj~rXdJ-2<TY(@P_=7`9>du^My!e9Xc0@sg|=3w^d|1*waUj$#mpXdWkRDm2XuuGOJ?WB?v_8j-wMv}2ZA68Q1Zr6?iJW~t8u#^UG;0QW0PkndrszT~Sv=zW9)h^!luX*5F{UGbK5sVuhn<GMk+1?#3DIRbu+o4!fN@3*8Um;G3O*_p?PGU?!F%sATqLa>&B0#|)T&ZGkGdO#aTx?OK8+EfU$r2r{r#}-DF4Wk4M?HD{uo0Xz9QEach-l4LBgwqhGKn9B?cYd*`Z|)61?<hkI_|;4$NaCbYW{_r27UwJ!?ttulCqr5Ly<EG=}JibjTLt3KT9MfBaz)e*98z)GFlZ3xQ`Et5<)`2obu7~CiH(Dxbx*JUbm%mkxyvR^Hv^ANfml%(3W$gBl9r9YNm)i%D_sSEWo0b!>*c7$wA&w5c;)cMMV7rr>r2PDR#>tb6iSOt_PgnPE8rwT<9y|Oh}WD-ZZHUpqS<dq211w>ZwRcO)#H@AR#27ne+js41XUzXyf+=c&2TO;u{kN1%m$m{EZacLkBL%-HqO8U#acpA*}4-1_N!A?5scafo7+`>T-yfD7|1;7RqFGF#FY^6n5EkSf-A~16psb5Gq5DJDq_59Wc@#YtN&LQ<1KYWeNye%F^IxMzI|_X+TZZ?8C($E;DA=8}ej}%=%IdeUc9h0<0+pn&`k<0(903CnRzR<cpNBI8W2?%7x%9$U+E5%@Coh*Z2MD7)L4c7ndKC00W+ZuXWJ>>ImA91UcN(sN4;#;ncy|fJ312ON1a)UHZrXR2V0$5DyFr$>*_2Y(rcOTU%iL3|+Ijgd9kslJvt$tV#_WTy&tKQOn8;l4j-nYKj^a456g~@9Tz@5cmdGUWI#&Db{I2nd_*$6%_zcD2(nliWi}WcwTX`y}>aG$B6}}?K&SsIY;j#cZ&#JNgPqL*reukU=-pGY`LoB2mQ4fVa+W(Y9e|Yr8};taE*3`Y0X$o2hQzxkCxFwnvg_ZtLDlzR+bGB-14j*helCO>u^PY??sHMD(NzvKRTPp+^_uGFpV?j)iR^^-H~Yrjxhk(sDEdG+U~<LsDyjEUU#&s2DSX3gpwpL*fksWy>y@p7c*o7?*xY3iHk)qu8pbdnO6jayn)K+8afEOV8k_8jtM!*5N#wXTeeI3z>dMib+-`f71H|gd!>{7qy_&BG$_C~0w~MUAlUMB<3TK7X>L&dmA{$9CT`VZ0i4>L)xyVqS-+~U_8-3VU+CA$N%J8=>fN~`+Pvcz&ZMFAG@qH~$`orz2TZo=fp`RRCUo0b$||g!i)y^$uU0_024@e)3|-o$iE8C|iOW&m+7#fFXepByY6%gtr?H6tNBrERQmy!dN~IEk?GNf*jpz-vfUK^B16)v`N}e6d7j)D*6zoIi_BO~0z~v>qI6UbWEs7HAFpp=L(N?BjJj$9%Q$V;T$09*MPE}?qrT8AIdH1{=LQ)JP6zy`zu``UbO{kYSW$4gWuEEIYxn-vK8hJ-@wdyw{St?RUT4YOG=?sbqS#591+J_kVk(I0^1vn(Jz88d0!@#d`JfEcvwd@t@`4Cef3<?7;Vu^tEBWNlBH&@(#&*TCw$|4MWZ5*%rTi6F4hD6IabGeJ7krSNqpl6?AFYu^03##fJ07uvRyQ!2l0`x=3!k7#?v39^o-<$N^c1k+VSBx1Ye`C~jrf9F_M~Htsfz3CXozK`6o@D}QlpV?BLYIJd>;y>DNFPn-pASGX2-HHRFc7O|8)iimn{Rbg@CA4;``}PN*s~EKKHnx%XT76rL}O`hfs=anV?IW*UZ|EZZmVO3)QXA_z=WKnoc?(!-0#l;L@35JPdmTDVR|ITF*>RZfQi;V(#$w{p&FzCJ|u~CHWHb-j$y}4Dp!SRJ_~`Fa0;1}w^3n-ki{3F4<%M@<U_AjC~ep*zD)bAVNCXPP?7B~7Nu-fo1)+xDxyB2wJ|QK6}O_z)I7-hmS{NB*$C;S$=|#Hb+3`NAt&1ynRZfajMkFa;c<%$J?fzF$DlEPrlw8sr9qmH9~Qhw{6j_rCY2s{0+PIN7s^mI2x`R4WmgR*yIu1ng}w#wZWx^gi&M0Rbh}{TVPE{1M)~Pk-GbemB(_rGb$=7-3VG?uu-6-d3bOhxs#akM0RRPl=4wG@B?Gu`pfnFK1~vnZY)RBAsAx_SA#b?N5#l75Eq`s(9ugh%u29F6w%@{p7MMJ7FI6`lzxM>v<hfRH@v?v|w%~2fMLHE@k12wL&6$5<9go>|-J%g|sQGf<lGWE9?IAMpFgF9~M#7j58neQtAi?zSCrk?RWnBX>t#fR;=R%pS<j!{ioz9q2rz{-4W|SM}BBSh!b_eLG{KY%xK>>yAfz#5rf%lhW8Y)23Ym~k~KZw)+IX^8}ah6|v^53K!4RSsSex~^d`4|zju0qTcK!zn{%vTpgNem#QO$8R%e>KE?&YrDX729;4@ERDoS@=X0CxePXR@C>%jC)l8@}`~ytsxph-~?=vIj$84Sc|3B$F07B9a_K}k;#Q9JD)5YgMts$yh#NIE%tB7C<IQ8;|`CRN!-&EY<PCofgIP9&l3P9Tzd;d#0CUZ_)M~rcZBq!Ag_tIxR^XS7CJ7By5pq)WCpBb%rc9RcAs`UvR~p6o^Wtg4WiZ!^wSypj96*C^Yl^U4`)x-j%&IzR-)gWdsLjznVwYA>;-od4X5N2)^pUT(6m)o&X%1aV*+EV@)Mj=3GA3MK`5x96ULN08GwEl#|~@=cI}?&NB7VKv^}$ji+x6T`@|d#ftSY|SU6%ZHFiNM@oGZRZeVmx8M%+*$&iO<Fme`!`A=KukJ^C}y>cpif<t6l)Hk_8xv8YK5bZUyiM;KQFf_aVU3>+Za3SmJKOC==NxM|+>g3O#e1T9x<h3IJbCvdIGE{Or0l|1rlTdg0s#knTpE2k&DGlN=aVSo651WA%m`-uw7Kyp{bb6>0hAp>=OweWL)E?gu0YAK`SqE;f19dbr0(!p?AvqvxNF4wS5D*MNfbCDIfjab04<d{>!=hJy)(`c4Z$M2;Yvz_;l~SgZQi}X?r@j4Iks1J~D=+~M0tf=&0TqWTmnCAV9MA&sc@`WfFhI~40iKl+;{vF;vbq~A5)jf_78Vv3RYg?+rADI?6BH#Xh+%agh^;Eg5N-6}0R(ZmCfTiNQ8XwL>P8--YlVfvVO6CPSL>`m7aYe!uGStDlBA5!^LQQ(-WVN^3dZqznI7MFck7;ohG&WgIEYqz>WJ|XDcb8#U_p-%TH+fy6SN?lY)2rxF(a|+U=joy{MAQ%EIb`cjGL>fay3@2_&_mAj;D|HU?VL^0%TnIWR;N%4RK}Fh?*x;lc&WJ2IG({9m@ns>OgBPC=#Kn8X5}?k;d|HboAk9XmijSNQ_jdik(~xoqRBw>hkcuaYCHHI1&|<z(xTCIIE#=TVLL`3i%Ya2Z8LbzJD&+XJ76JzjnGl$}I1Kt-WnZqR*dwQ(p*|ot-+5pq9J2U#HysvFl}xVO5I494+2+zqOQUo}9$(TiA3#M|p2r6bR($gY14CzkjQlZKTaQ237I~5ytMrXYE^=)77Wh;)vV`w`a&St%LkaQiJuLt6{!r<x6f2>IgFcMg9%8LB<OM86Ow_s26$t6y=m;wVR^+wL{iF`+lj@<c~W-dJ&RelqJW{tj-?}c<$R}HKTBI@pX6K!F;Qq>M~OZ#6=W3vt?M2?xg#8?zx{X6NKY|ctE^n(}R&BKoKhbD5uX*UBvNY*MIH<+PvB>_n9A0kNv%OUjAIVV_)r&fxeoy_b9^(Y$YNkj^EXNKlE40>2I2w9%so^M7tQ6iM5)|Qzm<-#6-^!2?@x{+AVj`*?)6oCgt7Dk0>U{nw&^EISHYkQrN7zaQ&DvGG1azI1eN?ayS-?28Yaf9_Q;V0x59eKiK>*!CK47!S-?hT3{`IHnpE53yc2s8_0p#JS4V>k8~^Ah48FrdG59MoUUw4*=MOY!l7@Kq65TQ+hwjz-6cVZRzI{LbCE`WlAnZ(medcEAfA+=Yd(^iM$*f&2S*<fky93bJyv+}%jF{BEXQ#^_c<I6M**U}5JKEe)U_Ddx9jVu<;}PFBP(&HlfNV*E|6448lbF*hzRJhQznCn5**^HrmL>^&39;3>QkX`(C4vbB|^iwsg?GaVUb|T@AbAVqv}g)|6s?{SKq|QEGSMSXCW1m3>E`j22)B2c_Ig_B3gzn7%U7D5-m|(S=CmXU1O~*m2ZHkjU~eRi+}Jz(uKZATZ<7M(6p3rdNgu2Iyz2a_Ir}Uhwh%{NcY`?7^?Vq7oLJ-L|Gxc70q03+Ytqci2?>9pXXUnRq;L!5M(@DRt5wTGC~kv(={<MMMN4%+B}wqnl$-9Bq}B(sY^n*!3?kxViw7pm`a7$;&~`yYZTMkOcc3UlC-3RjL1kazmWemRfr5EDpsjSc>cEK{I}`)nptx@73#zf^W%oUxod-fHtDx-TQI;x(r92nWCEz{Ue&>M&l~(6@6(^W9XfCI$OO`ym+7-?w+=<R@4aJ7oxLWZ^wXZw+x?kA5_IU+S}>C<!$D7~Dd%?na%HyJ8*Aoj&%M_jc$%b&iUwhR#cJHjz=?4w;Oq(a7xaYLFPELt&H4M^<@H`EpEvV|K2e261&!={NdZaAVPlU^xbL6{MM7t6sh(4-ikwWAV+c_6je(nip`+-xg_4MiMD~rDe{~A-vR{(+S7X))>1Nsu6kSMfS=_Z7NjH@x?k089RM+9GyBlk>Rh91jFKlj|oOd8||9DTOhRhRmKP_GkLd{o?EDxu53W{i3dcDtSx@u1-5OVwSPWYQsEN7UVD3g(z9|Te;nsA{fd^|N&eo+L(&(evivP7>f*c3KyY4vXMOX}ADf(~(znQ^AIIekcZuVJ)aDbrp@m~E;|p=PT>EHh*vj#7TQt}BCD2qO-{5T({@QY1|f?H;%La`(E&$*wJHGY6UU%}UV$sKlG`An&|;0vq<rkVur`{0~C42^E<<=kQ&7A3nQl*RQz@g;fO<41joRsK55Gl|2`_%LknX4;-lZ92g|X2gW2p<RC$#vp8ZJX{s``<w8S@mWPK4)?$nc74AePuS-n{$qkiO!)$OAVq9pzEQJRbh6iSon~dax*-W{XrCOB*l2$9diGlIBdlG*}@04pjSPotgGu=E53vohj^0CMPK@WATsYR*L90Eh@(F}6H#_ENo(|L_Ws5DBN&C@W}1GQ}lQ(@Uam;<tcCM2k;${7Xg!C*X@aXSun6(h#j>7+6&Mk)qoHGMQkoX~j>`oKWyU{f1t5kmlj_8Q3pAQcm>Jr68GUACYYRJr8XT4E<ZMt8_DEi|NN0l*aq77Y(5BorGongua(Ne#t$$aDd`N6{1%n~i1jAXityf32H0x!*B$xtUOPwbbC1X!lcXOG#QO-40V}xqYb#ud}yvFp3>cQmacrRp(AAyA0dH?A<KyW(=J^6cH<%B<S-^J>@#{e}4GbDumrOs?VxZqrzL+rL4>*O9WIVefP6(%exAvoFuGP=52r7?Gfx-34x#AnRAUji;BNsVjG}=XEkcV3Nsk0zN3aA_~L{Z7dQ|pfTBFxex?fwFyKif#C6L0)VVW1dmVUi-i6OSeA-{dd%;m{P*8}K)-ahgL@7*J7;zMTJMNB1Tr#2BI>UbIxV69bO&`5L4po*22U9KE?xznMW5~_-J*MxjF$m1-1*#xX*jI(m1(?C8gqIn{+khUkKmZ^f6w2h$a4;5$5>eZIqyb6Qi;%^`NF^ptaS^fx5(Eki41fSa000C4iwp;p;X#@dbvZFcKIw#~=d>acpYx<w{e`^Rs{r@Av}U9)`5&iqu8^D{x}WDdEJFD-415pS0#pCiR8UJ5X~k4Q42tR!PS@;H`H}og3wA+ML>>g6<t-&zXP+BB3yWs9gwru_a3?vx>F)7*Jt^)g(dsX=!J6ZUCJ>dV+hw{bKxOH_qQh?(TkFGTWtLmEmd0Viemma7KjP1BR@<f77;Q^1oeoJoKXL&v*=8O)iu3~u&<icW@5Lgehr5Gga+WW^84b+nKs=hFh3;ja$87pE`}#!+Hz$t-Dbwll&F*$(^j3=O=h&z_#4sH|a<HYv{K_o<;RNUPDIE$CzU@c!@sDQUvhzWytl{UGW6=45M-^;KRL%pF;$O)@IIXjjK7iV`n+*QRmi)XzI%xONMyH-^4sDdDL_>9)_9)7#AGX%YIZ~@mUs+?(P$L8H(~nArWK#kbqampMOqg0dxoiXYFGP!Qa1#1@smnNlnNm$c^63z26YXeW9PF410;-(nfu=8wwq@j!D99{rI-ne(E&=&WrHL&TPF&qXM!t@U30>sD#OH7lHVDuQP1NFEHJj!%Nm9jtiR8vL#!OrkQm@Z8r&vmApxH9#(>4Y9X3ti9Ny6-^fIfTPueyK<x658Wj`5V=>lcP)><nZ<0YP>Yj^Py(6KKwTL>GXH+)aRg4r1jC>KD!kwGFR*lFdWA<;Kf~KiLoe>fW!B>;No7AaM0QH;C*#|D-z8Lt4xCc})++uedknP#f53tqVORP%ud>h!kx^eSitHgXSmI_m!28{zyiJ{ez89LZ#*H-3DdUG@=2D@W-o<%8o&CtfoB&<bW~?IIpu;xP<Mv&?j#fx~AWu;TxjV5u%rO6%d6m4gxDYk;SsyQVQQVILB;Dz}j}hq~+CZSQyV{vPKt#`N7Hs<l7CmZTrc#`&+huLmaoC@8wnMh`LagSGhN_a#`!;NOO8stIi(TO{eu(V(hL9QQG}v0PeD-Lpi%6P{AaxT~>vqa@Z42Nx(T@ovA#8(qkyd%}x~<OpW#=y|tx^2ZSbZ_gp_s%6<%EJ{`NhNU94DeM~;w|D-5>a;xW;Co82MXVJ3M$x+7)MmT^3CwW0VtRFwURxMK?=qqH@doMluTdb|^mL%~k`XOyZ0UF`HL4BJ`r)$56rt()=IJth(Xxp_Yo_Ek1lA8s(>mcDykG`d_5EGZo6G9I>V;%S@v3$kVfTM|#lflAW2nv)3xD=i+Ue6SQ#3j~CN$Khuu4eaDUrK|@+4n_750Nr+76AcbWvg^X_M(abw)$k7RZa3*gu<M7=@39Ngi)(jOBaLL*1Of!Vwi}}I27I&Cy8UAnB;b%d;62;QGgFL!$t)Z#qdw!aAkWyOCztUOzkHo7DJwjVBmTgHW6!dQi__lzo&dj*5ZeyJkCsZt#XzV*)eV=o}C4x8<1e0N-n@{rfZ7Q0)M_)>Y(<a0P%h2C?5=j7u~V1t|rbYe@FtHWDS@K%|eV`7BE1`x&!UaULW6dVGj#CYj$EU2VlRAw9N-8t0wyK0n->R!<v;)dsXUdx9zbZ>Psb8$b#E01(3c#^xZ20S$WE&rZFCrr*^}Ae_xhkO|ZK^wvKV*FSnv7-#2+V<H!>O-fsD+){|Y_6NNOM+qrh0mT}$t?tSx|@n=z{1Ayj5xx7XpdMd<{Cc{Z&$6Ogl<&^&VdLvbWbI>w!`tD)Q*q9wal?WH$lknO{XYB9ZT~Yb0p(UY&VP>L+Hb-jv`a3XK0m7MLc>Xnkwc#Y<0fLv2k@%SLo&UdV8O-5XO?yIMueeMPWnmxU{bzCjnFj9pV*{UF)O&_i*GWU7NawekT4u_SO<|nZ#5h1$Wus1VzUi$IDl8Fn0(7`Qt$W2f5B+3;D(^-##Iuuk=J%*-AeX;n-9?^2fkG2X88^BWNO?X1;^W)tLB2Zv=;zR$c4C`1OGb3mkZpV$KWhYZznp;M+1Y0W{ZDSQ*j0EfJN}oXY*z*K(wwiX#e`>YIszwo;t}D!PpMhdlxT~;FP3YzKgm?M2@|42uY_Gr(2|>n4Jw3zfJhhX%hlTZ!S_!YR`<dFr!<w2%skkT_*0fiaWg+(2}0b7`&LTgJ>;<Uigr%$f4yL6ZRU!SCXMz+uA$D~N$#W)%o^DNAH3U&L_f-s!nv)E&j#5#&5gFEFE46jCUn&$Z+z|%7?qaEh<4Ly+XFWj^pjh>5|I(bI*CCgKs*QkD8ju_5>F-hN3kgCXNQKV2CEayATE6Z<2Z#K`m?DGg_<^LOMv@!iz8SNXU(3urkur3P+-9GJ`!yQ1m$J)QU-=^f?orMTXlB(jwI-2pWJfPS8ks)xN;THM2^v1cn?5xaJxWx9d7(DNyng!fS#MSHv<=}=-!8ES2s|MZt0~Ac0lWmWxf$s;Q+AO&c=6P89=0&n#IwHU*^tA2%V>ead#AnGHMPdMW+jFyqdiDn+u`Yct2P#Qs;qCd%+|aK;ae;2S(A|OytaePD3g1+zPO{+gRm2WkLeq_6&nG)JKPD(IDa0{#dgy_Kc%?s^Phtcxw`WKe%-+%*A79RIrKogwX<I&kta<5oxk%Xr^Lt;P5u(S475}^=={<QXM^yj^}~o$mGOcJzhYRLnQAfSs(<!C&n`c%vT4{j=sJZz0HEr>k#^^ckijHs{0`exKM=JJu)6>;25rl^s|Kgj^#@S%xH8$c2B@dTm{50l+IL|3Q=a1)=aK-cn{{=b}L0MijNScpuV5i(GD#~QZ#I>00jtS?_o$l_y7*pYyiUE8jj4VnLp*#S5@BNy#DCSPEB=rR7$xrkj0uiB?}vSr&3+*9A*i;Lt$eMSQO<Nid=5h4^J)|=U0{<1q8A331JwYLV=$%JH&=-h+0Gk!KJ`LmsC<Rx4P{}WaB<xJ4^wp(JW+7Pd4yL>9u7}Swlv!PBcRhYax*<4E+TIU@L?Xh3sGa`vF*qiBCnb0)BuVgLm$AyN4oOZkqJ;Vi#$)m#&-Saga_Wr{0GVIlI{lYow=rp^1rhS&zC%t*F~EhwF^n)Ethy=J`X21pmam!9{K<JE9i!?yczbu3R%ZuF^M6F4{d=T7c2^8PmkS312E3aoGAZxO^|ffq^UnrCIn-1oxKd0*A?3v8@T+g~Wta*X#DFEe+!X!`TmXW?^pGV!ljLBWq_#l5WF_vGoCZD~o^BWVgOvf{mc-#}(D1kR})#C;X~*r^%2L+U@NuT@63~es?e3`H&YA$*KA|AVRo+rI!z<>#cAqU3zt$ioA#Ja*1TbQz$Yos#VXLd6s0dT!xXBgGsw$NsX3$>&hh#Rj5=k2%5*@pTh9_(WF8bp(+eJ9QJoBVEGpM(?KbbCyXnF>AyvQmF`NpFR3qF?pVS<AT+XDV;%=X3U>^?4<jge+UPnA;!h_8G;v=}+~{a<K}<S}of;~LjYtb(hd*<tDODAdp<N}NRqV_I%`1h;&)^DdE_yet{N=@d28mQMMl~j^ej`}{YKQtz=yxWmYHU(EiLHui)zl{4Q`xd+TUyD9;&!OfJ%O9Kd_7MNNrfk;Z}_9rJuLQXOD~?nKE$9`1mgSZ12dVhp(jkK-ufF7Ct8@^NK|7ur`QXTN?^~qQt*?!qHZpASxcK#^juH0Bhs3%vDdS!^9+&@bQUE>CWc$dWQr5G(Z$(l+YD45E;EcI7^#YMLL7LW`mAD3^Aa<rgv9g(vB<6*HgBtJA!;DF>l}w3RC-02MTP}2kaolawRTj!(Q>3niojigjDzy!?NvbS#!x#)8{v&^*=__{T-J?|AD7*!A1nF=I2{C!ev!Q2{#E?^nh(U6y<fyuh;5KPfPzm$lhL2=9jvQu!XhaZxnYsO)=<fRP^<k#CS>HbM%M~DSkg#@)OInBXosH0PTI1etE=K^Xw(;?I6p>2jJ;rXnUjFRWYI{x+-bkoKj!kRyUf4Z5>v7qR&^@B1b$Ia3tz+NKP_6yY@al5{I}#je_@7}rnUxHh3(d8&I~7dcu`$A6qoT-P6DxiI8~|qQK^2wzy^5G8o#b+2w_nCpG?|PF7()EyIJMn82}>!<ijo$A<N408v&xQPtk6S;8%FUm^ymH^FI&7dsQp^i$ZE10KM=?3+Wy<TYAh3!3aK7)KOS`5mos7oetViR)%S3dc`3)o)i-tS17zEv>GHdy}p+V(5HS9luHI@TQv9*XEL{8ML0x?=b66EA(OL)Bp}=3#S9^}m2KD4C}WPf&k@!Y5xAZZ+DdzkLZ<9+pRRcPRd#%#ls;42OD`;)lJX;ls>jKgk781bK;-JBuw!ZyI^fC&{X%r2&x`4W1pzz2MnTB#&CKM?!jB9drlV{eP3QXeOr^#ctlj)t)c_%_mjaZY?9(9gU=IC8nP!CqBd)=Y#K7mQI3Sby)X>fodLwkY+G7E3{A%0a3cF#~^fsh^YX6P3%*P91w#;Nq0#L9^>K%{WZy5P~8O-{6>_Gj>!N#?c)9$oV)tC0z9DOF~Q}Ou^A9#0Z(1paQO(vE?5MGJWn*I=gwf!ksC687)%UYrRiF3`LvPd_2T1Q(o&jAG~6G0=2GX6VRBdD&z>F+=_TI)POBm>+K{R+Z$X$ijVkDf8nC>b3!?TCva;W-Kb&xeB~Y2%y30e`1?7Qf)*`{MfoOUQqcc*pf9?1P@?#vcHrQBLHZNHTF7+bCp}LvV&>ZLH6B-8|?x>MUEgRq3q|FA!V*jt+TWrI*<Px?v0ywQZL~Jf;xtm6J)KHYwi;tV0^x<uJ{$r}U99I`u&cY&d(bQhy2>bKyxG`OX1<kHJKb!-tGEu<(th2nTQ4!R$mf^PuC9c=v|9H3FD(u-a5}qJG*OZa<RS)5eO?%ZFmoZV7NT_LqOC?Ft(&T?x`|F4gj|66<}wl3TXaOr$7uAkZY&-8jqqoNX2tqx(7P#C=qSuG&gi)ioP4+fKhD&*53}dMS$OY1F+z3v;50by!(hTS#0KIs9NAdgy@$oZMx6L&)wZ$4cvW&r<l6+oA6o1igTcNXSm|i=(Jl)~t*=L{kgcdWdM`Cw;%p!fa&=1d4keN|`b5`e(21f=ygTA-kDKDP$T|oI<}XqabZ8kT^*#;?o|urd=rxP-h%lU3<kI&oi6R?TkNLbiUyV1{w#O1sOO|L<XLm6wM%;(?t_nWr89)B-_loZuPg{#FVLN*sV2tKc4MzuIa~U7KI~+D6qvHpvRWY(Sg%-OZmNUL+`FTIHphxE1BCS3m%(>REN8{>%(S3=H9Fak}n?w+E%b>!cHpQ1I;|^MLRr;=?iT31&yfCDq>+nISDx5fTnn4syTp0Dxo>JLuaBKM^}%Elb<4Tew37w!s8-H>B*m#^+FUVK-$kkpcNAbu0+_ZJ|1*9+`Sc~)G$bJEACWrNWxORDr9<+4wZ+rV<k8e6w%Nn0461(`eUN@KSPtNiGi22azzqHu_6{vV0?jw($1#3o!$ev{(`fH3OQa3>0}t?dr!%#NqMI+{BN7i`Bc;B3)UJrMt$u6vEND$Iz30Wcmh*v$o_~~$N7iSD@0oth*1P>6suBkdvzL?CC%ihjsW7|pp2*$@8f02Htg|%_QFk)Rb2?>CwvYHbE(2-ckxIGX;{+PV7c5RqI4&qslF~r%yFuL=tMdO^^uY2ju#X=5)*o(20{RNqHA0qaRbUYq*#S%NuQm38ZAfZgZzEiI4xaspwv#lKvOwmC(FPH+8F6!S%SK>QV&p^D^BwI6LA*M-j>{bO`Mu<=B4-^?k;$e{n<qw|06khie{`cJpk-XgA74x4La`u&c?T?g@~AK6pNE^bq%}#m^u5s{RbGF83xqX%V-n8MO&cc^yrOqXOQwN&LMC+2t9`b3|$F%SW5knVELFt_+Zy$#Ei8mZu_4@pXj|Cm`b(T*F+)sak8!<6xFdyrJR<#8`x=e@L|J*k5=5(i-<Bjli{J0N{^)kgn?tmBvP)E5wYAYD@<0TLofW8EEJAsd7Ews&{q%~POz`?8Vb&AI|R^1FD=S4F|ec4YQdo1u@O{k<4^zZ!TwXD&R3%gw82`eUDSIB(X))K3TWOm%jZuBL|ITXER}HabJn=@sbO6dbDP?SA32br@wmcWULgfkZ5K-_#)G?K^nLveYkSXGSlYSsC?r<ttwSE1+<)pOs>wv_9@_@c1Bg>nQ3v%54oG^GoUb$i)D`qUdoUvVpQKZ%isk=}ZTSUVp3_;)26Wl>g#fC2Ag1(1Y_-$S-e8$p2>}z2tr?SJol^;CRDF`7LSG1CcIvsmN7}t@nL_+CJW6EJUaQVV=KXV6-Gn<<UTrXvu~ROsA~>V&uGxIG23Law3~V$I$!Bpok0t8$NoaID!b63N2ys;a8S(w($R*Oy7iN+c4ceM;Fmku!Y8|^U=qeHI4C)ijaThTfpH_`V-A+Ggw7rio{tD!^6G58APN_b34hoN3PSWL^Jk=BHz}cz{0OR)ufk@V>qF%xiBIJlbo#-mKo_rRb)$YYO1~Y`4a#5+7?&;O>_D-^e$l~$@|I7KC1WuRNF*-vERr9B<7PNMXw*}`I7HFh^uql!#CJSlycmw~0L<Qyw{l^i3k`oPLpIJwP`g+_-O17Bjzb+3;2==>SiBo)yVxKWpDLPdq1Z6BJDpxJSiSz-of<U<7Y1dYjyAvDo_^$kakO=E)Kokkfqu>LShK(T|cWXx6(0tscKtGE6SwJ9sT1ll@iv48*dxeU84kMQ}A+4zB8fH+w)%qDlgOL%*k<e+`X5{VHjA@+LE0abj0q~@a2n>swBbz`0&5c%OtFZN?E#3&{&-vIaq!{AqSd^-*L)LWG5J72b7cKyXZ?svx#9E=OQsd#o!B%R!8UZ4rLDRw3TcLp0C<`5;XS!ASs?rk~MQPE6{c%Ol#<5X!wZegwjj0%0S$X5Zp#8xn2UE}+>P4~Tqn(a-UBDVwOu*|Eww~Uk=y)oSI7vfA21BlY8Px>FxFox1ChtdO+YJwFE7lt)%Y^24w{*wc>3v4HTu~0{C4+u7ckdR8T~5($oMBaC8-0eb=6kVWL5w#e#{UuyY9d8?S^@j@_eu&aB0h+s;zV!$yjk9FxX6w+NS<!olOyP8Ez8zSb+il2$RYxusEx<&Xq{HaRO9I^{2q%U`Pkr7<&deP-k%EkA)s{*7T_?VzZk}pOikaQ5~%M#&q6*al+QNL(-0m8O2jpIbZKOimcXHuvCVCGfx6!gGLB9TeiC@l#0sHbWjy|0=*iGB{EFU6XcB2{MPt%|9F|iFi%_hKx;g<_FFvQ!#f@Q&`i(<LoE*bG!eZrS7HA!^%+f&DT@p;gU^B}lyraWIjEpV^=ngMCC78fCTe~5Yobv;rmf-j-tqdOqveqE%rwq7{ldapy<@sf!Ze{%JA0l=#sl~9f3Zu>-RZK_Toi_6g9wt7qdSGg;M<uKDWi5$nl_&P#8;ncWqCVQ&3@D9&`U=@_RlKr>^%Bg|cnQ7E6SlbecLk3G;V*$7Hdl~>vtJX={+lXsi~eT=)Q_xs#zFP{#5PHy=N8w4F4iePvui5m8EGygfTAxT-o@cbtMNF@u6O$jSgO<yO<Ns#8ojIc8MNnwZzS`+%53zfX2#X;pv{L>{qV1_upWyIxyk{`;>KQsMdCVlm!DvjUwpziEhgn*s~@|FOUyvwgEns*8oEM-(|(x1Nk&hq!UJl>$c4scthhaa3>W1-Zkf3SAh|%6e`l^i&?ku@*8Sj!CVb#VHl5`@z&QnM)vg9t8GNb*Rs>@pBc21)#vIVkl0U)t`7CvTgmRUN-^o+GrmUimapHN;f^IRc8U?qJ|D&J^CM%P?1;~?!6A8->Fq>HWC)AI(nKd*0_5VHPvFL1&Uec>#9>mnH4VU@<-d(<0;zSrU*Wr|`D`i4~FvI!oia?}FML}m55|QQZ8zNQD&^6r+S_$b$ABd}`J26du2Z<m5>2T?Lj{rO1^0jQ}`G6t`=P6RTDKNvx%?qt~ep#axCMq<>m?G+J3xAZ%H_lHC@`Pj4yjI%MNJrS)!9i3(fcWP56?o#a&w9JV$MUM0KgDo_<Yya<jK`v|pkCH^`-WXm=o>!91`XdAaV-ma>mTQPE<ZMIgV*Q?+Z6OE)yt24hL$Y(O1M&+4=K^(%hxQIDZ1qMoJiH)69u*Dwe#>!Kca&8`+f~1-w6%_UnA%o-8KlZTekcirdU(NGy9Ib0i>fZBV9<E=@7W1%?sI58xS9QOiNhIWFiPsE~S_a`mluth6Ce4nWlq}cjHNS&0oOlQ!1xg_LDwyPBM0C4g1uf+--OU2A1!mC$($y=eTw{n7Kx;WN#DKSXSa(Uwjt)LGWr9J?%9FR~BQPIM#__QYY0n+YzeNNB=uFp}e43ynNX5oe^t6@#F0)TYb#`P(*`ZZ1IQl&$Qvv-6I@8`|JN*RnE&L4ZHk0W0Buo!4GY7#^^0z*3t9Kj30xLN2+8}sI_v_*1D3~scuYcL_?&+8eN+d#|JyZWi^`Fr=ib}pVDzHa)QO$rKN)6Gf%6D({jt~T5<~3&6Z}cj9&}a<=ly9gk$9g1y7Iu6r_z_FANboC*~c6;j8h)bDyoPl{Xx;R%RerEfb)^TebAIi^LW4rgvM!qDDHdlbX-?`t?;qqt>JE%YDv#pT&#=#tTYB@)utBOWYGSs<YNMX}EEF%@>3QwZSWMpKO?iF7#bR(tfP$Uw}qWKMkKAR`hB{?jUc(JkIIIJ$lt6*e&3N3@Z}*4lJXnEAPS3aW}}iB3LL$<YU%o3>%4`8%WgU7^Tj*j6uLiZqc*6fB2FFT%@#yTQMnPMkZt-(GdJAINPAb%Z$4u);7RIviQ)xV|h>y{6|t6-XegZdP9|t`MiC~8*gyAGjO7->$j3a4slU!Q37dV)IDN+Z~*`OX?y#r&v~?)PIWK>e!;c@H~5KKnkdjshtnr&M4O;Tcv^QK#lG;o_D5h9Im*pL=^HZR0l;JIsL*b1l)Bi1_P1)bDZSBRdohM<r=GFFd|F%F50!X1?VCO)W0jLgMllucbho2D)sXXZ!!`t;2q-tBeM4n)ikT&1U$1wY`?%LkwC%JL@Bk@Ic>YP^-|HCa>r~%gRd2T^v?P5XQ}797Hgx{|Ab!Kl1!VUeNF4Hlg8C%o#rM2vvGGn<gXU)j)DHfj)D!2UOwbdolm(c*D40p|FeZjbJ9JLln)~jkb-eh#4&%E7%+Uf$(W@H?yYZ0A8rnJE+Krnwyiu1)Gkh(Ajt$f>2=3f`8kqo01+e63M~+Ltm*5HVg7#4o-5d0Qy8i8Z_7z6nKP^pROn@6^Zf!*pd+!zu#0xmhR8ITaTd__K6`Ufr3jtXN&XvFBP2081@}p&mIcez9dUa++pLO2&tDz}-WtXp?eM*Bl@#i3fT?CKVIYYdXth_GicIA(WHE=HSitKNQV2ElBGxEB*ah%pIopGU3fsGJ1*AhrphIg3JSPJZ0tBCvxgqy=JPe9G-tvFKNOBd$*UwN|9_5xt4?HP8LI?x#JOQ{Z{whv(G=~(2Qg{mIHsV#oUJN8jesLIquVa#Rs)N?QTGcGxP0zS(vfcfOR-qbF<Vk;J9m9w{y3R^_;E3-lR$NK=bGCKx?{3+8wu%$}~N`APfX^gOJ5PMX-B~h$!sf!FpIpXk$V~9mlmn*Q<z@-`A@JoC6E{3!B=ze!R*JnO48U7n0&vwlvGk@!TZuaX5M*biVhv&tk$`5?a&o%S!yA)jS&k11QBP-*Z)IqaG`9zUI57UQ;Z8i*Y5|;la3ZpN=JkhFt1t$ceo<VR9QL9IcVVxE@y@ZTY<|0#eHXOO<XcOpAK{;NzBP*ZYXhyY509~{=)M_Vd32&I2-VpTwzCgkgr%STTYJJ^);#5ukZsuCX++`XSFq{%xx?Lw5B@3!nVO&9o|0Chr5QJ~b24g4$n42KD4@h=&WV|<JXrzWTn|6B4Nh@G7>_jO^@1(NbqoBjAyya}Kl2Oa60fNH7GbY=n7~k^ia9<b3ckLzyynl3;_(v(mvhYYp`degLDBn*36988+_S;z=|ArWbpJ|}#ZEEWRVh|iSN)e%vKRf!sM@P;i&W$~@qFKapZWlSr+NcqTz5%IXF-<8L{R_%X;mkpJSCz6{DK;)3jBC%=K-i5F+Jc}Z!_Y?d#q0lz%sKk(u=_F8^uUR=DmJ{hY2Dx6_P2wOqIv|Rs#@Oj#C{WZWQon8XAk8;Xkzt9Jq6wW3q+$#i<M-m9^Uf2M-#7%;xN*bDss;jtW6;(BymQfj4^Z*C14DsfValIWDOa}Syj6E=nQMA*#IK3_l8IaQ-!&Vfa-pu_jW!l-tw0I1FtqB-uNjQf<7IgxU6@sz=Q>&aIqm4?_pu^sCu7`d2-!>ON$E}`_xjHv=m*k-Z@xJeM)BZo%wT&D{eoQ<XJ92-+{>(jrO9WZyR=$(_Ud$<O_bhi~6nJuh9JHrxD%$6kt>YiBfmB`D=wpdVeZ=ASl7tqK7;ooJRV})D``&4C%E48zz9cNs*{394XZuhQLp-E}x-F)PW|ZrGn}afGIv)qq?1$&;OM)?yQYMK^5{GpPC1uOgr|sk{JKNVHML|qG7<*ZE|TX+SLJscwNxJ5RD*_GV}{F<NiH00ls33wJ-?T7>5fGJI<q&)XkERGCBm@sgf&DK%VYw6k8y#4Do^vF*duF4QKc{5HGpFI?-5vN>gi1TE*Ow63|$oTxZ8?L{V%6!w>y=e!V#z4xSBQADhP{UJW}&TJ72;QGW1;G$!SF2DA3(5#d`PWfm^x*|6CWC#s5FW@KHydo3~=jxiq=-MtyGZ59&GiKlc{KMw##18DNS+8!~Ig}6iDyJ&wFLGKLX(#I0Si#fq%21qq8y7(3;zsTYtMbE2SI1EvhsZ{FTmU`rmLwNleaq~JAu0;TbQbpuTD{iJ)nK(`p$b=-hww`*plH{r7)-w@vTy^Q=fP^I7JM6A-?$I0W>{B*Jv9F299hH3#CJ`vw<KB1Ozb$()zZRj^zV<Lw4{*asS(=4;br|pqL{fk;c=!{CY2K9E#BdMUoqCJa{LwX~5s)qk2gJkBqy=&2jUIq_EDPnXigcX>WfW|8b5RK`wsPjUGsAibfG=a|cg5#oc!AQNRC+s5CLcGG(k?0aCO}Y4>A@5I0bUWiR*~5BEoc!W9xCl{h&8RKC40dwVTv2{)Fae<6HkJW&1Cdn!P^!LwIe6NAn|z_D2^|~6TUJQj9+knQWs~B)Q~jZg4t#W8LRwwJky6UvA!YFpqnj>Gmn^2cB0<%0if2KFue6<hHg|?PS9}*Z=y|y&Qu<N1*wBo*$R_`G+>eEpe0n+Ju1!WkZ`vPSs<QW(<pQmfc-*ttd{%+X>HH_6Gms=R<?E`g8Xr5HOjPcxXL+FAz|4_PdjY~q0FIZc{qLx9V}hjC$_hP&rWv=9*J>#1s-b~H}hVM%^v1rqZO_^)QPn3g*R!LJNKW~DT)fmm$eRAb{aoZnl1WOuYVam=B)|%i4pn?5nF-kzQnI58<9e(tPg{~KlD*UD>#vg<BUyn)|m0UkLFHS0?B(PihOV$i{IHm2vEGDeHC6!4WHFd5dR7>DVT_Td=^;#jEMLc60XTQJ4!e9%P<XQRYY7KL+w=Zh}xbI@>_yjBz;A3wd%%t|GiIH5Dc-K91i<8W4(L^<SJ}(0T-JN*kFA#Q4p`v6~PQKQyR<1ofT{J@Ce9b^nyGND`#uqfvIz@j7NkvMwXE+C0Gsw`k-3{rdB`B1(}hz8>B_xMUwo%30Nen;NQ@tArH@yKSwg+j`iPU6zGG_EV1*wAXW?jmp~P=_k|DH1+q85R?=A(a8*d?T5yjFL^Hr+e_*~D5nZHAN8)Z=<vyG*Y~=E7^XoE%2mM7^5Lh7u2P+xo@~UJSp^!n=BnTxaFGLKIjum;+UO+8&@TTTP@0~-D>V;Zs8>|=lrfhW_lUi+sujOev^M@_um~^5t#fbmCjjTBx%CKBSczeh=l~v#0OhaEA6J3KZpeYE1YheDq*9?mLzZo(Bija!xW~h}uD5lb*R9Qn9nAP%;Tl`}qRj*keV(2qpAKQ#5D<E?#CaA`@hbxV}qxn~WS*l@)!fszdd4vyuQA~05kaJ8nQmnNXWuVo+<U=?1^t>?sDnY=wUo_y#f!d0#UvQ0s(QHhF+wOuip~m~g%4lS4YzDyO_k?aNYue$L2m@C)Y~I+)yUr(?Na5%OLH9R~Y3^~%al)<~E6LqP$ZfpuLdGN`JGIy)<yihc-BbhpGBp>5z%kY)bIVY|Y><WBMEZ|!IsCfU%#-t!J<!F+I}=>7Q?#H)aB~Q*zy#|Lffw|^ZKT7UIE6`Yr|v&MgmX>iJMa}RKBJSCZXC|HqVwFSRy%G8u9hlVbSuQ-tI0x5H{j&T+{@f(`Sy_0oI}Jv=$asxqRunb&hreo)evC}V68SBz74QPSIe4>LgEp?oC`M*U}L-#&eQX5OiUo$_0=TxrTPO_0+qZ|iCQk9Awec*`l%XiqJ?d^yw1BR#j)L9fUQ{%f&w*oq!m$-9lso1n<xd!b~iRu%TI}(sye1#b31i!J3lsBQ;ZTk70`E}NXRF%n9ND9j4w8gpf$CKwFOr31M7ffxr{7K4ZPuUbDiE5#~IoYSc*YHTM-qxg5l<AFnZO!51-KZq=Vxo1$$U)R1JY<D}y6y(+?q@d_7M5m)!lS*DVyoRKg|&W(9qsqRnrnk8>+&ALJ9nVe=Z!7h<|<Ku2#;$Ta}0mDYd0Z&Qovr;*>nbe#n+eVC?0HS*W6rYw~!nc_MIMSDUjDO>&>$p*f*8+RSxu3=K-#BjG8@i9MW1;?(GJ%esi!XIci*9QKhrckbEZffUYUg~Iz<TAu~S?)=6wjV8QEcL@X3akl(LiBon9ixDtKaw)hUw)O^>BA4W7c94wbv(--vBKuX@fn=DDbOn-<dHfCbMS@)c`_7w+X%Qhf)urXRv4vEf%5goO7ubS?gjmxT4Y(-O4HIIu5$)I%xH4;#lP{t(59+-W!CGs=v!k|3qyjDirRN4gPNk>OTbTnOxQi;tc$X1Qz+d5#{_=ekjaWl+{HVAl<pv%tAG3_NkqP2FH^O99n_SzL11)qVt54%GbM>VQ&hsUq)S9wF-KQKXC~p6Lr;7K**R<us$c)2mvTz})MjZAz@RNbFGzou-+=#uN$2KjdY(ZaD`HWPE#IKvpE=}Mjrjmh-L_4`0Ng42l=8_A1VbgpB2qzCnWdNs6kbkS0o24OD9J`MB+(DC4q9GE;`r#mM4Syd)ie<W7e?2YC-5O_2Wk!Me2v@bi?$_e;d;1rf?8vQ5AJ*Jeby__C1+ddb7|c6O~Biydp2nfF#%wb$)45K9AnC58kp^r?~hf~6LP5J)Esj`ObV$sy>4M&t0vWxRgzspyU#z|FBpeG?x<Imp|MXbOHUW@g8xyZC>cC}!q_F9B>F2g8Re~A5$1qS+Gp-!j~gMW*$q>UFazMau--Y?+uOm=vryY4U1zfEXyEgqqd*-1XT2}-<d*nQ=;{x5&syWf_Ov|SSc(yMnyJ>y*+${Lrq0g;<2NrAKlJV7n%q8f&akkja6pUNC_?H2&siy(Xtb<?gv|c1WsbCp!4{z7Ex(eEo`tpBFVOrAu`9eJO3!;+n;>XZfPxl$3e-azI2di2&ff?ooJT?xo%)X@b5|5a3-cepVxiS^Em}sU>@Y%9HaHG2{HZi8AxvDh5ex=r)1X!XBOA4E5GiX0ji4j=h!Qk{_4#rfkwB;xt0DAP$?jJM_D3hCyXH<*Z$(}%8)tg+C|B*DslS0h8-Zk;s0~aWOmS%a>bsI|W@i?^)L+VP^)mdSvlWD?;I^|>RN3Eas;9RkSLS-Uqlu$pu~`NUR46aZ2DwiaJVDD0v*p<spY85rSL&d?ix9nt;lP{A_6%5-l{9w`n;mtjJoYT<cpm}rMsQ#akztA`1J)rWcoG$ql85W3$+EEO3G_>41=C2xU7GsoEF`CA#G-ME_!=<TMI7xY2N9QNv|dChoxnghjcSNW0S6lub?evAC*2nHClTf#Pd5g~qlkv(p3{SfAhf%q@&Z7RLN-MzAZuattXC<-5shF{JS2E%eMzM+t^R#w^JBbLu*3y4z7Wi7zXofW%9yhjTe)_M*2)i-FDdB%YC7j^wy)QoBc(X(9YtNHp-WatF>Hq6PHeMv>jMt70?5K0tYujL3NBc^<?J(LMT}C(#6Tsw2}sk9J>*eWP8Ai%kwKHq@)V)aHe`5;i35krw9sL2S{{6@SA!a%s{WE~6gIfL%DjeF4h-K=mYL9Z{YD>=sDq-iCpTg@iozi&%Al8`GC4(gDlB}%;oxUb6an?mP1-g1GNmZN2}rD756FI=aJwQ?*s!f-6|cWY>a6C?@V1^AHQQs!=xWOTiRVs5j7ME^#c-nOp-?nTJk%DmG(G${DP1ir-%)XlaO@9=U-?JcF#0o2=jI9Fuu%|9YZ6szx*V%CsbIvP(PntO*)VQo4K`8a6;>(+!b(RDr%4ZDiItn9jqImYs=$fiySQe8K6<5vB3L<ioUA!TuEePt#!?T?iaH9et;zVKVr5NtRH)NMn1tH9WGt?9ZkOX#Xs35W0B~^Ez2zvlx_qo*(kUdns}Yu^SEiw=z?ql;FdUibl1E~=nE4Ev1kK7hk_AWhTLxhvPi<@EN9GhMy`;lr7z_Rw8%L~`tE~(hp1;G-(RYC;s^l#%dEqqAmy0?V0h9?IGo~C~2HO%g#C9i())?no;dh<HS>>2OS|H$S=!={|<cK^N+l_P^{pPXxb8|6{Qfz&9qKI9nYvbQ<Y36k$tNGL)D^_y`^|B{HBBlZA;x+`wge{JG59MVzU7_7S-0UKd811I{DSMrXhGO>9WCj$LH?XE!Z60)pO@yJ$bZ7WXpb(iAULkjlD#Ls3!7bY6XB9Gw5^^UeS>9^!>CSW(?+X2LHO8cMVftZ8qz2vN79zf8oQ%QVj=_d8XI#f1=p)}kA~hEn^lO}#S0e>O%LBXNPg<40B@TGA{IaC$X`Y-SXxYxI-mFFXVM8`wqXv|qM`@D&L<QDKYUY8(I~>H3CRlkQ!AB1V7hSKK3Or+(rtWOAGWYU^=?Z?-vXwJ~Y-7ZIlfzN4XzT8)7CsI^vGtajW>vCF+8;+Q3}D(6>hGkr`CnD2(j@)=<x;^<^&W6H&e?Ab=5!ZNVQIYQl@d=anD_X&j=}us{ZwD?pc@^hnuJ#?BVm>Wl+~|x1k|v|fKz_p8z`ZkU9?~dHmawJSJ>=HUSohyOm~a;e@T90N+NhurZ%36Fq`5ANV2>X4OK$QG}ir+ssYie*YA9>6&|PJ;tu7<K<D)1_uln~fa^)5kFwb_EC-*v`Xy#-p#C%h%}};w;=s=VS3q-`rWDJTsm$^b#}*2LA>hh!iUxe?)CY<{lL9olK_)9Z3=3Pn6hQK0XSM?`5<1;eyti-0l%@#t+8TD$p$Xc5@ot0L(1=T#)sKJ%=Y#E(I%T$vwhg(BaYIC4lc90Rvw<@h)XMNR3x`dsA7Clt;bIuxVaQJ_Ossq?k5-Uvr4fCRFw*z-Wf;;7noz9cFdxy$<_P3p&EIHURH@vckYuBI<)h@_*PDCsV+aWzD9Pa|k74&>iHaa3J~{qdJ65KbBwp3#r<MoH(?Oe+vdh<5_-tDQt8*i@VoX%=B4Y*9KAS!W!Ha(>ideW*M&g=aFtMOy=PIkup>y1xvbj~=CK_~Aid72JDa})vIPhVujF?IrIs8Q1A8OI%o^%2<*}cf6JYQqs5;us2?HATgH8T!mxs&Vfe>s`9huXo~5<s~I9$K0JLFE~^Nhyapdscn$*H?C$Tn;0a5|kKt>$>EEtdx#{*P9)VW)<?~AVr|Z!ZkKxJxM6`<}*Cgm_HDw)K$L{g^xaWyrpkNN)j2DMg@g|xe`l+b6$-Lcyi^RdC;c|u-v}b>d$tqfob!MW&=xZTKXtC%-!WNVUVx-XbQ4JYNODkrhp=!qyTy_?^;63n|0XL`gV|I>2M=IHYINJq~X#1)e-Wv>6uH6nyg*(nYgZN$RBU9j6Jf}t{Ngzsllq|@&_XuIyYk4(OL{F>)Jk>JE<P#FPO|mzsS58a!H~{`>H7JFlUDW!y(_%L!bBL)ck6?cnhHw4_y+2lwb}6vP;#heRqtpqWwu>ZE-k~l{}UdXQ8AcMZvZ_uR{55LWn)@Zp6}AgMr={e4o(L2TEhXL*p+UpnyYzIIjAM>4*v1ONW^*g$?@l1^mQX)HE*~hurITrL&aCg91YYO41U3mL_<+7_-UX3%^D!g86FaVO9HZ>qh4}Z2qaBB#t|KLFe&21(g2?$5)`7LU!6Zg;y)17tIlOT4aWX6&QNPI~4ESrFlY9J#EkT=_sw2f})`YMahIk<*)F8D>^t_SZ-o;&^S;rzkiVbjc2=!Hl+XfdX@<Vn2-PptRB5;d6eun`v5br&WuAFiT6-b@+}U*n*~I>!J$llHcE)O6@XAZEA;cF52xp2AoIH>?x;4b)J9gfQ<TNd)&umHpMV8EKDI~4i|S73lIGYMX{#aI?9o+<e!?Q6#Caa2Iwdi<;`rax<NBI~LE>$Eo8GyB0!hKz%x)u;mm20hrk%;$alIxIH$buZd>QIlX!s;2fLy-jwI$ct%OsWzC`U|Cb@YG5<LP;z?`d=rWDy4PW5K<is1aN?GRdR?yU^U1^+BPiH1Oab)K$WZ@nzx}W=9(yx&90%?E7P~kZhml;o)%8eS#)lEsYLRk1tS*OPjk)?a)9DsQ>f)=gP=don4y`uZt0d#gnNsoKiZM&h%Jc!<dqDSOiCHXvF{Ac12Ku^<{*h9H7VVf!#IN8+*!Hf#CMBEK|%3+}bT>F?VSTJzwG^6xHY#^25O4+Py={qSH@reo#wsRkHKQR#SSkAsR4V!d(cGUur`>qD?+7TNmb84sobeKDex*(62n1gqyN4vGtGzjksd9kpOO1UaC?7MaU<l7lRNME#WVT!z%a+&m5VGK<MYY9K&TGlaOXfU#M2`Io7dv%6IKbQL5rQEZ~V7@pATPU{$Wj3$4+rpS9fCwoUUMAlRu#y=wHmgbt5?q(%?q?7LUiQ9;7l*sB+y-H)R}vXgK(_=LrKT~8!rT=s8lZ*1&^N#{<CA~y-UiM;3>!Tgs}CKGcz;sGgc1a7|m!mPa?h~0AW{?Ek9@%9pW7|xE<z9nLDl=(UAew-mLG(qN~!L7%};No%vDJ6nV02RjB2~H?ldYtq_#<Z(<fzCjQvz-|c^$PgS8rEtZ66<ku75KG59x2E)q6jGs#>T5F$I+oxA6CZb$Ylv^!7cmOFyfDWcFh-h(o3YjVe40f{)-U87_6WJk`<LDJ*%*9gpgvGZ5H={{8@$FQm$ZmD5%(p2zxkM>$j>CWW9pxKC;E>bC!*F>gr>#stjt$hA(vNaJwnaB<4mMG2#Zj&jWNI=dQg**o>)!KhP@AuRbXFp&&G%;RE-otLi0P{YI`fA<^x=c!vmItu^U;qd<K1nE^zC#^!xk=M*h`DS_~*Xcyh|m~JjCEuVRfjx0A1Qx+t_MMe?&1gPK`!LK({G#%hJlLmm%B+3@@&lbxX+b~e#=F?VF6;BZOM0OEw5uCespwm&3+q~L>5cEp`XcANXFha3LtN~CjU^b_b24dySp<HuSKQsID-D0$f^4%(PmNZ&bnp#03BU!CVV0}>~x=yX6Kof3{q&oV`(!WI3{mRkCW|#Rb?95Oeh#p?*d)sV~bvKHqTDApO$Me-F37WIv&?z6Y^M=BQzXn8g9_790$|ohteAv29{EirzG(ok^TFo2~+u{1^O}cAcBfPEpBI74%A7bDakHjDYWtcG907%F$6t60hSN#V4y)a4PK>FY{4=!0cZI4|cES|Z5H>dg>V#2m!?UmIw;DjLek(IUiTj7*9ZgwG$+7vGblI5%7r1D3Z<>d19vbOm7)plPs^NA<~e=H{u5}w;c!t)r9&<6I_mmfTchZ8p%awro7KSE$oXl_^mO3$SkpDaaL7B}rLrMNJfw3y`2B`^UR6Y@7$_-_LUYN62B&g|a7vA2u250u6q0b|6`e+h758<YW*?hJ)MJwU?JEZIkLm8TV_r*?>q5tx^Pq3oFt{XQA0vIko7%4;dz!zntk&qM^fjuu8)kKbEvwW7K@>a0MP;OJcbc2>VRnGA>K%ba{SoCV2yGO27m6pv+|()1r!?BdMcJNy*d3+i~!W2!jOaqKrE{}8ge#3imZiVJ5>nghhfm^uc5NJ3nw_$@f7F)y-r{S*3lS;_PD;NN>ea|R`@?t|_AlAaYNLqc`Br8p}Z@u7vgR>A@o>Z}S2n9x&3cA*Jn;nf=x1HD|$5FucPayjNISa;(`k*^iDrj*`3^v#R(lR7Adle7oa=+2M2W&9=4%wT~_1PpYDeV(95ql1?~uNTwJ4g2SGJU|V;K?q=!%kK>88S+_++Tt0OYAmquJN1QFLI-i}PU`j!TMT;9OJa_+2ETs4Km`2fQ@T`ImX7`J^81Z&S==vG1iY|kTZqQU@y)5QL8nj&fE`Nm1(<iz!|s;ZK;iJ~;2L$!p1{pol5U!#xejH_Gths;tiG|(5!hz_8_?2vg~rLD*?LatjqiYmF1|UCd|vvDr|JgGk)w=D!1afCx$P>lazX_T8<gkwh4^1Qo<sZn8F%VBH%e61<qn$mF(LA7!%ul4@w^vVD5AD=^aNOP4hDjjrbBinjC?89Mp7=RJg3v113N)FAb~)+z>Tkq$6Bu%E1m5%ZN5k{p*N&(!lGSeIuhFC+`1VT?~oAUHD+lIbf0>iv8Ch)4goe=aD!!T<**r36E4q>meGYm9QvxC<oftmq<#^W`YdbcygqUk-ycS1Ote9t<cP(WJ#rIu>{nm#UzJ}+==@43A2Oyu0Q)5yxf#o80q*#>COoe!rA#Mf@c1A?)($@OUX`9bY@l_~%Qo-oP>@Ay#wpf$jR=j<A2k1@)O1^GjP*QR!X}DI<rM!4x0b9?M_HEQO^rCo*ELQwX!zO=7b~Ozy0ZJbwIeOiAoKm+mN=9n;WAYM;f|NJ-or{OX8c}>16M7E(wrQyaCrH!ma8et`OTf-Mq~|tr^^Lw0s%Pj@48?JXeQ9Y;4$@@wa0@KiDo=m{-lF76D`72U^t?&XSq}ppB;OBLyC4;cZ7;PLeYi;My}Hm4S%E-7u^$);$SL8gE2}VKAtM(sK>oXK@*a@P?`kA>H_3)sB8PvaRPL-V`}cj5-aV0%oT0gTMc2PXI8)6nHNPS`B-<OTXKjJ7vaAamlG+5`oyrE=ZyXtx++RV&roH&f!;(iiA=vQ_~6w0Z<H5)VORV<P}%U$%~`>UMBU^UDy-nTz;3iR0B>TWa1+255!^#j@vszO7HOEj(;qXiS9tfgr)s<3dN1D27?8y6htnTr0=ERT*hDp$b{3{{_>;+TQN^|T41Kj-iqRB<Ax0&fMA@)urKeDf7q2CHW^)<fFQb*S%yqrrN5{?FVhgDRnvi?A5EWz!VK-anx&&HF7;;q=8dKm;Yx{(F;r_Pu&U$lw+GzY#xq)5&IaqEaCtxh+MzQT9qVlX#of(uS6j@7A6FN4tNXsA}BP>{7H@Kh8HO1mQF*~UJmAGwzRkW7`q`Hq2Y*=$}L)UK#(9;^pU%{Fj)J`;83blEl%U=<G@=9a8DhF_hC1<`$eEm@Sc7a^B2WG<4E=ZIA)5aEcX@Pim2mEa8N>U-~3;uVzm`MY*O>c7XOvVMNfP#3|Z3-iAQ0Ip$pUyd#{}b$7`&!IzDt)Vtk2o@ZL#_BUjC@4zY@bRW6%IYSWZP=!btU1CV)H_X;{>9QAG<+(P%i1)fB{3sYNS!Q3hJnB|LwR^fGS4lbMh_xAwaQB&@U)Oj!UT)?=D|V{g(~2qQuiF%>{prBe3O<5ByJw6gV06h|p!b)-^oC-U7k5a%)sjD3eQO=^$jB#Lo8z(bOd|{=l-efn3+YYT?bbkeAPpB{y|kpv|!(+(K@J;1`YH%O)O5T1ieft)LqG%99~fj-YPC>3oTLkZ4S1>GB<RpU92Z$NlR5G@T$gBZWNB0&7<0!nSwvj(;aI*r`rDNU~$61A50I3bi4s>f+E|U!mIHWhbYMT)UiO0r#IM5CEoq33@xs?F)qe2({`b8}OU1Qp))>#^kL>2Wm@8kD0CQqd32DQjuu=u@~G_84zt)y8xMX91RObzQ^4CL&>684-=l+AVid<4qE_MTeKN_8GqC%F|1F#%n6j6Wm0U1!+o2w4pC<Md+0tuCP*B>I(csnMI$2GiI_1zF4$I)7?#28ix5d63Vbm*E9}YqRxM~(;SBK*djyAb3F0ymaz5e_3z(4NS{{j~4o;Vth)0phlFB27`%k}A0%2ohm<>D)&ngu%1`ZD%gr<&Zqkz>M)WpMLKmD78x}JRn2JIIenm=GSbDD>RxQOKA5LN*kCIUK^h#D;5Zi*fQ8VUdiK8quWL#zKA1-<K<F5n|kw(<72+!8`=$Tk9B7-pEG2@V0J0iXeu0SF>0yYY_>zo8=(c)TlAv_tJB!z|K&vJ^T844^d>2u5T%60%Yixw~$%G@{t^nKP0ogBcv&wiAH5d~W8R9zArl|L~xAKtH)d=tYNGUPPc1ETtxoDHbiuyaX+>_>P8Q6kPy=Hu_yanjsBQ7g<m0FMF_w-*JoORk#dAg8}@5)|95ihHpX^T6UO-<IGAWw<(`d{>d7PD*UZ(Ei_>hJ<&7E9y^Hjf}4sokrqSal}cL>{{bo#DgcAQ0Rl#~8L<1A&*L@npYAx)<6D2CX;^^O>Bui8f{9F~4dOzD;u>b3(#1K+XnllMH>~(mg<V8SFc@l<Wm#A3)e2JV(F!{Dyn3^0G>bILm_l|eQVMHRpuF0ZS~abrL%x7K1;{4`*80F|t?nO{LZMVl*R1Qq87D?^keg#<0eO!8yMP@bLrO4Yz9$)UKu{><=N{L0qv||c9oHWIR{6&JM@FR)5ivWWk%$4{Wa1dKBUDopk6kjC?uh3Lh69x@pR4p3B}h&UW6;H)d__e3m#{3L<i%8sR2E>;4f8Xvr8JJNRN^LUAdTIEA(Gf=7In5dE~)poJ~fS|;RrC1p6=hV779|IC^sW;UQ<P*vDApHU5ao8E>!eBD2*ae;ZcsxVtG#+ns}OyLx;@Ho0t=FX~I@c+;_6Fl3Z2Ly{Evef?~%iv#Lqe%+SGG;iR8s#h$#=)-*E~X<bzJb-mTD>$+lR57@(%k24jPJwTuZ7{Q9c!Aj~lOl2j`Y-0Q_azy@TkB3R1<I=d99TCF4`*^(hu;Q94(Z5~Sb+t=3b;g2UaOIViGc}E`pjM(xlnqc1RLejQC-8wnsj?l*5%ZKiVdp;5Lu4x#*CAvV4OMPQ8>g8hC7F-|kj#*Mv%+?lV<o=QP3<eXYM`z6R*#Uh*y9<N*(yCWNBT&N_O#}lb2={}DXUZ{(u-IZRqxW-h&c!+ed4=Rno%2a6(iMEMX0J8SEC+X8M%Mt#85t+K;<K47N!T;G>?j=ap-BMm72jWAxG1p<J5g?3V;BQ(7tZTwbrbCWaOY<`8ZVGwhV{XpnZFZiYGES?f?Nx;0}nQ1CGF<rv~qoo)iiDLeZHEmq<}n8H;L6lt58gY%JbKKCW_4B~)EHalCeFz+5%C_`2XAQ;9K{3lNG1`3gt|(m)`PMx7MNT;17qF-JLof_-{qr>pn#G7NQ{X!v?$90k}<>^rSEiPt5)C70z}YYo%I!ae&$hAct;#SNF{Na`XACTDD4Fbd|DARFoUmVLYQU%GLYIox9rMx@e>w&^Yd+5c|N@JUD0Ap;}>fwTz#K>JVbxp&E#64|LTHcNoel*GLL*P}7*#=)Rru5KITcDh8THlg<LoL;5qI>}v1=_wmIL?=qEj8ltHZPv<1VtS`UJ$6$HNeZ1EXS&}KK+ZEo&8*yj$@XfmbQ-0mJ<sRytW$a%-FqCmerKJ|M4jt$vf8ph`k~RiE1|uR<oFYr+3D$$p^Fw;JdT|`Tm!DEXpJM+&q7YCFJJ_t<~A!GYo~}h?3R-&NY)G4rjNu9ByoIdbWo~LMTVr~(_MV{N8x@2RYC8wtZ!F3^@*!{$T|5{6s^PiNY$OKP>L{L2Sz>+6^D7B36kEkvj&WWH{bDQiR5Am<0#<h?smCgFj)pUVgWArmkR@_zmEgi>CQoYY0v(zpzb5BvSW6nNotMODM548vkPWfc0qO&il}w>4OIVm^w{0h<M1&^K1ceqk}{<bebL{1BD3>TdQoid$FFqUWJyb6H(jYWb<dAp2)Z|Rg#2dX$h+~OADQBmMMMmmQA8WgO?!R1`ns3(ZGJWzFdV)eUM0$ru32v_hW5=g(3wW>#KZ(;VQRavEkp4WP5s22(X2Igvs@|7Nr9rQ&!;Vx<@mz7WNGZu`I-32$+bow$Ke`e_YEiBE-7}|R0CD2D+*cZmGw;4HgeTHAV%(RG-rBK2tl*@!dg1O#@N&$=Cm@Fz6ggSi@1oac|fcm@7Y%SCWX$W>zY{n;F~aR5@NU55W6ve&NM70)oz{7bdDpN8@}Nq?OuU$bAC1-V~Qa^#6--!5{U$Q5($OZi}Q)@VH<Gtb3?i-2xRu`45VqQnKDjFS4mwu<tLYz8Vi<ycuW!(q|18-n8K)}ILa+bKo65J03aR^N#p^6I3iK^BzGTV!3R-F&jd*%#;80Dtr(cG3?mE>85jZ?KpF%9c@$Rxn&))P&;B?%V0&lR%k42FIY^Hw;ovjQ{XFVkU@Pvf@S@xnVfgdWe$s8|VQcEagWos|&%mCZ%&a^T-AOu`=S~}y+<|1B6$&k|*XT>?Q0=UjA%oE$4l_trP!itY4P`vpB4@tq>B*3;)o@5PLO)|cIt+4zm5ZS4K$>rR8`+53gV&{QCN*m=j7e$Z=EB`CH&q?i4=p>}13!;N6u@KhJ7d8Aq31WAM5r2ufV`wC<UT^jtMKhP&%iQG8ngi>N=AhBd5(GdvnR8>e9lAo5sx@07#m=^)ieG_b+DtRbH)=lDI?7E_k29Mct9~R3L0FwP$@&legM?@BZ?U*ThLl}m=;!yl_PWntf|3`gV3LJii{=`q+99PPRZ?E(oqgcgT@>n%R=h?<YPcH(~*d%xiE#k4wu5Rk_{!2p_S0_3_ZVB=F*MJ-iwNmkS)@-4D8n(1rYE1dAtdl%W)mu%jTfJ60)5>(gY1ud~{}%rkFQ0x9UiP4dIc&(RLBL&9gpKO^o(fM500VqpT0&Pw-XrhM25*A-}9reNPnk3!f2!JJ<z&7>oCZcs@#yn#Aete-*0|cA<PG<tnpTVY~i@ubY2GZSKMCGp{`vy~GDpW2a>I#As5LdhNXe!<zqLbE;KYSvtC@Xv9zJl5J^p95eSk%A~86Jt+N;JS_-ETFWoun^-{-ncpHqETrzTSgOEueCyhs^{JW@=|2)CyF19(wJl*77vh>}&0Snz$yd-I7%=;w1h5v?kgG$dN}25*NKuDvX?_q4K`R%Aq_V$2;EJpg%y$JwW4cUA@-jF%i8wOoi$;x)_MxoL6OS#RsVCtYP82}IN>PuyfJCKw_}2a%xdywF-%&ggo%0&FH^vo<pb(!3dggrs966JZc6xy=m70Z<e>FrXu_I&FLi=E$MNQ%1jSMa7CTTU~N}zy2t0IM?r_qSXSq#);=_d;e;YaREhzQKr6RyD>WS}}?cQE~t(eME5UllRR;IdxqmOiD%o)hEnZ8wI?GXRDKSJ|+ODVkcIO3a4p5^LAH(WKTduwBUzo`Q8HJ~Ql5yaJN3XcRH=#jAEiAtt39Hq>nS7x?~O^SK1>$!Ud<qL4nJ>&Zu#$c%3IFi)cd;|Vu0pVxt|e7t5nFFiG%@N^VtqpuO*o>-&mx%5YEhulkuEu8Z_qTe?KLnfBhy1CU-DfdeIQn??pRwS@|u2)1Y2%FesqnIEzK1l<#0RepA1m*v2kPnwc>LJ#*+8SO{!Z^V_zF^bE$2J{C>#rHir>bv<tW}0+$2N=Il90JdNRzQqv(M^vB<~FhFjEkWUt>uvh)1p~N`n5M5ob!!jm^&g@d%S2bPvXV6e^%lo(;BOfqTJ|NmUpvMBO;l77*7vaGN#e;t1Ihfo*sjed4RLiC$(fp~!?42SDoA`ZCXAzOsgJP(I0Ia0NOS>y$A1^JH#Z#Uj`!U1e+?MQV)QeS}@ly;TG(-rD%(z)&+mi++l)C_Q4nsa%aOd?ST7CGr<lBAvKA{)({n9mh7VlmM78f{#juSp@mFXLewezzC}I=)*91Nr7Vzmj&vo2-bh@fH+XHBJrJpYT<P@ktRZnT$w1TEcL6!HTkOUf-ASzK!qPX&=oS$ihHzfom0!gLKK}U10BK*$_wKWrGYR=@}ku?{8cCTNb({#Ywl-ALU^Cir#K%g={m&Sfvj>AxwV5A%u8{I&_7|vNC8c!RjrVF4@PwRVOBXCW7iVV8cDU$IR=sAtnJ;Jqy1!(mCNxk`hmcw_!Qhxxd92NYbcAAa&+rDh(yK@pZwh!49INYC}!4$H1j8jtWihsZuw=nHT%OzTG^@pjIGPmX(4h`X**wj2`>hyy3?}slZKIE?);l3PREJB<t+9lpr((Jodn#%@-1w}ogB}sbGjGJH0<lo#6pK4In%C^!O+E68HX9dy8yB?9x0kxAMrSVge+GgaTBNwzDZBPxrv8g`vY5Hs>Z!rQIcIy^!GeCWfdrtIbY)fP_Lm#Sc5+)YC<DQ=1c3n6>L;^7LOjHb%ZZBwy3$6u+11Bqk*1g)r%co777jVqjLr5g>EUQftkaBv+t#yfkw;~<><yOv*)yp#8-2%h45=#4u9ONHX`}hmi7ByO88qAHwBX55mxFIT9@tsCTZ7DS^nEJRM|ns|BEmA%LD4bg$$rN;LcePDG+ovoA669U!?lsuy#k#<WN;knwFwl?3V!Sk&PPFCB#;P{x+6tsDZft_tR^>bia06B5F7_g1grb?WAM3Xgo~o=SEAF;7!e(fQ9o>lFZ7SWwtni$-0Nlgd-^FynTNC=FX~?EaPLTL2myH@mhI>DY;N}VH7)fiCH}}@>O;pl-JS|dxW_lA5@_vQ29R>g#mms!@@1M%@#~eWhpgnz)=eVq&$*@%FD%1q|w0^>NsDqL=Q;Q07Jnc=7JP+PHvm;WVQ?r4IEI5GO7IQ7$kz;*iC1K3lN%dNvq<~Vf43^H3~8=Y<Gh!sRQ7<HhkW7xFMt&E+)G2$23$u!mKPM6<GITuJw)ex@T&@8ZMIDy+L#%ta8y@o%9r1j}6pscPuA9q@%#L*8q%=k@K84YLiB2s3x=vtAL7T1ey9_7x0KNYx1Rgl!!+iCY1pzfm=|7#$EAM4~o?pTICg%vRNyA?RR<7E=Rc|Rs&b%urxIaX3Hk&rbN+GT3ZES4`(eW9j_w8*`4*kYAGD6G2fDVo5KV-xBwgdM9Pt2%selcvzLd!?ZHPHbotV}N>N7F+eh|fC<Acw`x%*zmGE~;UBuH`nL^!lru1{@y)TVVo>d7wBf+Rj;7yaf5fRiACL&LkJScRRJ&oSZHlPh<pvqta)khJ($q&%H#T~{o+%QmT#MEwd?0k2Oltbtq?cyAw<{%qn?WYh9d8v92e{6NDXG`dLG52(B1XgBV>kEk?#%7Uups)w>Xb$`C9_;wyn>n5TZIcp=A_EeeXsGWkvAobh6R6=HAmder`+4wjQQvx!^V<U9X!z~Ry=@nxA}{GoJ&9gmM5enpXdD#GyFi-OES(efHT|Avhk9y?UMF3@2+4J;Y7;(5CNXu3Bi`b6O(~5o4sn$rruc*>Aj0Alo;rb<;k~|b>v?c(6I_dT6g@*AT-~)|4_NM3<V`hotH0E~>R-3(5xd^HbO<GDj#>4XmRL==ws7`r7sod*l2<X(hLOWY13VG~JP>OU?k^yJ46aIdkP|Aj_IOfZ+s6x==RT<dj9>_(Vf19Lwh+i<n<8Zu$WtA?VT%SROwnIK;Siauz7nP#4+b=??ZJ_q5MoM^6BT$Z66q|nIgI)zccsTlZWHbOdQ?P9Hg8<}{D{(PUk!zoygEnmAB^kiE(2jC=9*Cp@d8!@DOahwUduhyudL3W<~_@aXvg~b-yD~pM@{UO(4sRDUJfL#Et$K#4~$kTYfk%;9^q6>iaO#PVY7nGEf#EQ=WyRu?qU!lZgJUXzpO(ys2vJ~uC{ScgQk&NI*$`ZqG@m-Mzx78{0ujA<$&ql*v|+ZtWvcnLoMy_xph@1D%uF_;!FRz6Q%5hir%m{Vm_wh$443OQMZ{(C~7F2a*+BOEaUlVd|Z}aeJEn{O>(0-qV2k2ukA>0;r%{-;zJmf<#(Svqg+;m%Ua-HwAS8$xn9Q86Py)S-@&{@zDaef*~67|#FJ<=kT1mvnQ{^X|I2y$bGd;R>9<bzTwGQxp(Glta~nlSgKJqW`WQ!aktG<2PC)>e8Ye$i%>*b_Z+m4&g}Jm0y5DY<Fi~oNxRN-6BuydC-_gblx4*7cND8A$f|#DGuA?B#ZB<XbN-Yg%IPmB<OLlU{A<25@q&P-{G3!Ed6OF*OHBrHd0xh8}*+!HycrZB8<T@$|->4`s)@}C0gMne-iG+OJQ!Y2E%~_IvzkCNu4$71Yiw9G7#{;<*Z1&Rl3(=KN!p6nc_zZ$v6g&{<6pakQb6EFvvCNS9HXuDcl;0*~t@J((I7W*Lm0Q<_1sEpzCJDJ=N$=Ef!>FhV#LeWxgZpORDlBL)s{CIi0w;U_Z%6=Qv7a^w4SWy8h1Gr97Q!vmb~VL^a{EVlJe*jq>(p^ys<I?HpQG9A^{VUdErU?;hAma5)9cY&Kc<+GKs8{wDc@Jz(P1Hd_m^(LZvJa@-z`N#XDc|oeFfNCd*3pZ)j;5@k4fOUUErU8H1eS^4^=og8J_XP?xx4B#y^TNG?M~dMgjLFSQ`+?G#nI_a#;^58pQ)b(uj|OXPa(SknVE&t+=FE=@A#gvRlLD0Z3d+unI}eiS|kd*Y5y58K=eFLm(g0uFI=t?AHC1pGFTWqBxUK$J9JkJFql#2xHjh?e|^cyC8JU%+A4GC)A<lDyS2*pUzVdsb3GqK&=$F_~G3UP_gCp<0{cqR<RR+uDHR}K~SPul}r<qY&z}Tm*EC+;%A}ksbKyIIXg$<4P)5r1MaeN!IGwRZ}^oP+NJHo#0TU9@GWRMRgC_nWsu}+;u6}WS*=6pLQJIaeE2L>zT>nufoliV>!)d}d4YG%KI+c*7%Rs8;&2t?HL|0Uv)O_>$(a@=Cdqjk)5&C&626Gn>Sd|P1W(r-dye?E#x?HvW9bh|%!FKtC*|+rNH3)9@VaYQees-^H=@)V<y;J~Fi4|Oc&REVbmDI?m>E~H#7+0}EVPYaSH;jd-J^P=nj%X$TO?~P4tIxC$<)UvN$W&SaM}9-iYU&7#6cMdK!-68ER(?;S4}vpqN#8a=P5SMqw_orr^>fRAVC!yN|XZ*>EF{!XS72}HJt^ia*wpL7F9iE<6h=6mCi<cm8dB0F}MJH3Wi8@HW52fF6-{dhlkRcYa!6@sAoIzDc6|;wj)9HZ=I*2K1S@VAJL2m1+iPxqmQM=v!y&2YAWtTc_z8zmi?{l+*-D^&C@qhym^28h3SrX5Zrt}7FG=i0E^C~u@0{aYY?*=Hce0Z(Ds=yo{pzIyg`j@#lMtmFgR#}CYqBd5znY$-J7CxWmXpWK_co-s|C?cdrNn0pgw{ui1C|Uc5Vp_!1^A;2c<0V!5vrn=r*1xk>lYsg|~tMtkqlBD%WvUuTpBREXa{1I@Q-ca`X-@@&iCEn08`FiDbHodvpR1vP$2k^0O$DP<Fj6mak$SKZvE>AO&&DwJPJ5#kdhXdGvMSiIEOBgk}|haKM?bNv=DM30h^dES1CA@JJ*)((YiwPrSjpWm=3<){sN;1eVO`tb>_xYvUfdMj)OTq7Rb;jcWWQhZjIFTRC96u*%tC^{GcQwewl!uj;eNBjxF>;m5GZLU^)w`Whb@gK5dwAl_?Bw(C)y*6sJ*lNANT<3kEr$fGd0b}X!~)1|ZnU)vv=q}`|mUr=W>7OyQ$5|LLI$kCV0tWXM*%!(9f>5zj&Gs=xWD(N}Y>rkwyyP1h6tE44k$(QFGS%_`~5u3f!K@x7M5(Wz${a#_|1d4t3bo|4E^Fk)FAs}K>c9j<)(OYEPp~K3k(Lval5qokD#feM>Hjj04Fa~8ULI+}SS%e`h7|^iv-`Ns3EL93fiWlUNY^d9ARC!0NWrUD+6*(@%i%EAqiHBGHm<NS2-m?Fzi&jlpgn6_0awWsuRyq1w9=|0*3MSGVf-2p@_SB=flCpq)S<dQ+HL$SSVaFOjs><k(BR|gK2`98_0c0vD$c90Nj~pF1&#<JMa2SG#aZ_5u<x)`XvRwv!08JK}m#T?C@fl;fyD(R@tl7kQ?4Vz8Jxx+Z*%U<t+P&2rBlVt3e<s@o*|rGq35G)Aa|!zCj%POEL@o=G`N*h(R3V3e3!ttXEGx(&Tl8hjskp<4>2f1@hwPJI0^S0eGk~$gVXUeU;r@XrO|dI33-sigI9bV{`D_bpXksHt>Hy@B#fD957p9=pC%_+mfY*sg%QI<E{Zb9dWG&;awaOdEfG<>u>xzUN*j~Qy<Sm5Wa2&BH{V!a3Q<@)Q&W&L&1I-rkvzf10>!OkxzC2+THNUlF>8&q~r8?paMB{7x>E|-XHlxm96GY$)rg%!az>s%Pf1c0aL}h`BM%V;;S2IGFt=|7mArhG3Id7{wtBpGqSje>Ilh}!AHe)SZaG%MgFu4t}#++&Ak!+8+@cM3w;>-lN_Wl<s5O-Uu;y-1TT82pE*c2%ejG(#xhVhd$F|`}b9OfIT69)=3&XozG#S>e(Qr&C|HgFqp%P7mHETklAN+M*gs8zp)u3Pl4WW~!zzOrQM(ej?6SFUPP;!@mn9c6IRcn9*-BkSI-oKa92KQPc_C3w*CJeqFwl`RpuJ!tpFdkmb;ktD4WB$<g3zgQ$k+_Wkui(Athw%oP2p4QW>Za!L%o$447@4O(r_>Yi%cG+3EN$RQ{^Eq;y>cS4Sk_U4X?6@oz64!s)LKq1fBE0L95uq^`?c78&A2XO$Y6G{%!3>0C7Yu}hecmrhf3^H<RtH^+jTwpCFka}V^9#nsLxc>6$W~VELz8H>VU=_7!&~7`<;Xm1M?NK1oTBua=R=|qoD;{bneY-Q?dy!`LLEwDksQC1$r<y#eUJwh7~DSls41v{`&fv<h36RIEAFAuiMDa0K7(yi%MeL#Ko6LMFhQNT%TRgB!RfYAZxTU(>AUn{J&(UbgjjU*_7UYi)Y(D>uNcZfysG5&MZ)X}57QyS5K;4DVzl*aBC{%HC(Apn6iGiF{XO%0P%4)Q3@xe5YGxe_lThXg8kOr=d3{WUb=h5xLNC9}R+Y+@^prs=rosw82;N~7?<4m~<w?quY{`OhHqxh6*MDq}BP~CK1__BvjKX(w#@ZDDE+mZ*`{7<T9}UGkAH@};o7Pl83CGAs{Ola}qI#s=3nS&VI{RQjLh_Xn)TXk_O+uzV`9*So{RnIE2XW>8b)#z-kt1C{0Jy<l=gkL>q$?`2@aRgtd8tua*W%3E0)P!qdC{3a-p@H~vK2u<s;$^27r~JaW(GL+a3szD@%-fl$r9mYj3)%8cwKzeuw>(yhEAeyM4f|=1A>m4w#F_JWN2GXJ98h`!K@8~RBJFlHUn4POW$KqUKP+2Qj1>9hOxEkXvt)xcCJqvD;+nwc;E~Qd5bC}1UGl-Z0iRmgl;dKEFdl~h=a3!4DNKlu~zK@t18n(fr|YhapbT8mFG>MB;zB`h$|yJxpgV@_p6EuYv#|o#Gu0Hpi_(70JHb5Nx2=D5^pSP`z*}(M}+J1r3-s#*)*o9d8yuH8Z}v*cn{pgY|=7JI&m|}f@W<8S7xA@Bny6Hnds;#Jz=FT{fq%npxHXg1t(VU21$~);JNHk<enGz4$n{LV?vn)-{gL|Lv^Atr)ek%Y`P^}<@@f7S^f!=!Irma1UiDhR0^A*qE^n}_+T1K4Z_$ys3Ke?K;|D}c1o>L`Zs6s^5-WYIXO|!JhdNhE<Q#E!viSCL>3@oa7Ki4zcqXkCQj>8G&S>#2ea;QXtlk~^Fe0~AOU$U7_)qc(Q5s0e26{4G?rday^iZ0k(X9tl<#FRl4(-rEv_UhUfQM+JNMH7cBRLjKc1`;g8yYAiTS;EjeRZw73SMSKp^)cyNBLVrA#T}4lrc%G*G_D1g~gx3-jVXiFlasayGV!cHQ77vU283#$gcKm|V>qmU2X6V96|zEb{}w!^}eX1!Ky?&bLXtt24ZZgoSuR+M<#H@+sQ8b1NO|i|TJ)^eEk7zEG?QqMuR9C{3Ror;yy^qvEJ#JW2>UgSk)nBw|C<URtF4y`$a;If>_Fks;O@!I7}(%oLi6-x*d6oI9M8&9wh^PR13niE5wfj*a}HaLRBBJw08(6gmw{9503et!s;lTh_PYsENO^!w0^bh5$v-=*t{=zGJ4gYwG9vo1ia3a#u7WlcaO<-)N-2QYydDsrFhQ=F+!2{7jO#L<Gr$LeaUo5xRERmpgh>SmL-xkK<-Qob9X+t4m%33um4!)k~Uxz)$b}sjma>uyVS0a|P*gcnQDf=5j&{|F&F7NlafG360R!SG~Qlla$$#vYJ`dF5?#|9LHJ6ql$WI7V8Z#P93sdO70ibxoc0D06hr*FI38;VlQDny1iY}Eq+tYXk>Nwvc%K!)w(U^32TSLSIuXGQtU_Zm8l)k3_i})iGo#T)v3yn&WzI!)u6e9b@nIR*qVHXj?7@vQ1S0ipr|tD=8_uk<O3SgU7vP(5N=63_!K+yLt|xsVN?S7CFZxHd=%bNU~X6eKhoKRz&Vur@K1#oPHJ7sY4(?yFBvs&FfGFOx2;3z96Bf5?Cj`<Qmr-0vlKhMI06?Es9+MQ^D2?FA?<YSHAA0+<pP!q?hfa%@V-LzoLP3JmMZI|nF06-WTd4l#yjY>Zb1S{xqUi=frJv8@pb1S`Hw#d@xeSdW(H>bG@#xHffAb?n^*Z;2@?|9VekaGR`p7-c~dRLID#R`W;#OVF8cD)!)0+}qX(6M+H7lTG$J+Oy2En;?xq|A<G6gQ3J2rLil5KV=B1f@ac4;d&9y??tPu0m`7K%HCo?shaPF{sqtZr18~Qh7Lk$!e-N<E?2@rZL*yL4!<dD506O5Nx@YJb>`A82o#Xx^ZP~{~g+6qf5m6L1`W40@HZ`hv$K$!CczK|Ul=*7jw!2__31}!FEW2mlOhgk_xFchfw$~J5Tmh$+Xa;*g}?lq}je;Eo|O>&U88pKJsLl$r72)EQns%MTTWRbrNv;Y|o^&b2;ermVMdA)lK?TpCJlUHJqVgS$FHmdw7PI9#dlgh=P9)KiH3<&UQB3G6mV%AeYJqv?l_V1Kec=)mNM|C*3WoR#wx(EZ+DmX91<NCb76;7m>I60*6q7-Z5tl*UvJ(Ci8zk(f69DxW>^)n9u23&>@L0@>p=Z26W252zP3}`rH+KUfqLsR8xz>K{ENHAn#Qc^qzz5NM*0Hps=2h%NZAagG?N5f87y|1yZKX>WYHKqk1wz1rw?*;{D!tQ|&e$;HHnoC`Fm_%Pr(?`X(BRw4(am1xpVxQjcIuinmtThNzMQMjS20}%7oLFq9k+$Lnu~o3-JlJNRXv3jVyw=Bf8@5KWGGI>c(2Ywd$2i$gpUR7%DzqLy0X3cdZ6Uf%u$o$x)Wk;T!(fwH0FvU6r(^wl8|I6ZQ<yDr70I|clfiZ@UXtM`CcS{m<#k=}eCyLu|Bg8kq%&_uv#_ENPXH0<O+ZF~Y$$1)OQ7;LQ5weN$O$j31Ffg{TY`*_C<Z&zx9g^ev%RO_l{)OscGf_x?Fr339zD8A34Af*^Eiahkh7#60g~E26l>@wfjfB4kc_ug&pC#rtedz&D}vBcP`#~$e!aQUvw<A-ivFFlh{N=jK(<TO9lNm7XL-94wi6-1&)k!GyufhnZ9tedrW$?nzd}WSgFvrRR={e1sO@3nzQDN%ejRzJvN3(0YPe50B`(M6-y{W0Z!+-*P%>xg+>k6=0R27!ZZy-uZ^!pjQ7y=VD^F@31v*_>4Si|c%MB|L;uxXxdBPDNR$dG#ik;Wx%;fwrvn|ke&tV+P!aMP~lra(9FNXPty=7c8-Zu+wVO2E>S5m});R#%nVSx9Vqq<HI^C}p>;Dt18kXruU!CE;6qAxbIhU#LKBljt5q|;nj1$uK+1ss@vM^1vB%TSVVxqGNhR3+5Naft75t_5!V4%|WyaW8hFiK_i1n4U8WXK8R{t=>Yzk+`i!QIuk*l?XC!b@AZW*2DmbziwG{j5d5z(PXi~q-S*xCO3bGq$L2QdN7x|`VP({3mz@r*CNPN+qx94$n<7uPRpqauzCF@y-u?hz7zpPJKusF?*`Y%2@gYBRd*Sa8b=`GwOCl><yo>GinD_Na#ag&)w3m&bkJ>6Y6)6wa7y|TSyZS}=SfzqFm#?IskCbTJ!tqL`Trz_b6VNLDSv^y+;-p{{b1x6CCrL*6l<G<LBW@*vwgMoQ-?FGwZ$phDPi($9Ck$DizU!PHiuxLrWtuOrv<)(<tr=$x!G_baG}klJ7)vgirt{K>xgwpi&o^c0c^)XBaoQFaL*#r<9`NaRoguh_rq0l^^^5QhFZ>LHY@Xy;82n$g4(r1MI9#|dDQiXE@{Y3Xt=JdnZ}I5b=tQYK)WBTePYn(HjyC*d{hXN8|S=Vk%|aPdYwLV=H=Np$L{9R`D;AWT9i#1T^hmMrhfB4^F=N{ZaH<$V^xXGu5i0#ke%rdYEuH>Ia~WnQAXa@;f#5R)yN@y4SX|Q`eI$$?q$9x9j2Sc=us0W)@I0mGRyNyl{pXa3YRqM)|e88T0^V*!n!Z%37<T=b3--J4MD5GxjK$h8fLquoBk-(n+PH^t4Eo-N7&(Fd+FZ<$}}jLw)gXIw7C)p!45=W`-R$MC_K}yoHO+{9Hf}Ozzg_%t&ojKJf$+%p>&P4O>&=%8xJ-k7a!Yv(0d)-as0v<n;nO_q@oz$6F45$$lGHz(O#oOuLHHW<s^3J(pDKd5<ZCO8Ku<J5GM#YADz&)obS^DjP2}~qB*<Ra8CiQEq|%!S8G`4ZZvJ#7wd>oz;}5C;U&P)B^(2dXwaMRT~Qq}J8+Re8d<N*6YeQ>QFIp_6AdctEYv|RBS$I9X@&zj?DDs>CysFKk(WuBIyn<{hv*@NGbes@t>W0f(FJ)Wmgnj*r&;Ir2jBZc(^6=;2QuLbJdlKvHbVcyW|HUth6BmvoUjFONce`f#zGJ_h>kSFr=E@=Fp;BALT=uP#Y#`uDn1CVrB1ed`{+iXo^6wZZVK~*ttcPuCG$S>&5GhYG2~=AbKOj&S6;3U+CCY|=4N`>4lO66!HK6qO)|qERULPWm&J+(hRe;K_!t||OfSTq==2?sgL_4nPlVQ7e)j0@#u?G3!%lWPA9zqQ3N~f*WNr_{oz_Pq2&D20lXn<Kj;&P@@#j_f`**dEcdFI3-_J=-%6Hqb&_qFsJ`@&zQsX0_JA}k`lyX&uY&F+EY5oec;I0Yaai^c!!#z!9&M{HVnC-rK)Ms1>iNPg0=WFuVQtoy=KQAs9g|`pzRNXcV%9{Np$V_xfRD}a!m@bt7rVj#y!cq4?zl=W}I(Wi+CF&M~7ocd`<xrwG|BP>j<HxQKbW&ubSnmP``Jo6F-u8*?nNaOJ+)oOM!kV@_GAHC17LW?6QEYFJdaO0mnXqwb{~!|AD2+kN=|D1)Q(peRlPfB{vo8YWqO(_*-|ypB0V1vbNH<x%LeHhM(gGOXf7{qui+oNZq|_ie^$;JtPKsAetzMb|SPK$#BXcg~=z7}Q#x2E!j6?uvRz@DKG*GVZ_D|19kXJ?QSFqT&$j??D%dJjRPK;2LN>jF{C0KX8hy-gC#ltbVtD*G6PH*u$hYScCx_G^WMNAznmlNIEN2g>A1P9*D6or8!&B~CFK|k=o!<1M=7+wte3{Iuj=Yer<GP$U5WGs&PBoqk<93zpSYwdU0AH1%Ha^ML~_mdKI`1O6lXw1v?in1#UE~t^0T{Mwai9P+l&5qcCrjy;AiS<Cts(jz#5U;%pZcKh`SS<|Mu;}@hiSRx~3kyA`fZj!Cz>D=QL<3rYpk)HR>A3#6^z%R(GYcFEV{7q1m^dHOm*r?YoY~I2oX$~MfTBwDWQm*%E#x7uBJ-T^lb$MuBMrFv*`Y+~(BtMNFM1!-S^`+F_+}&?Pu+=Aj2u)_;r<~bQoQ#oGJh>)+*jJ9w!iUORDNr3e$J<Z*&$h5Q$)$2?*p5zBJx0rRQF>8d((vo%9UIRoapllTD37gMESpKXAaYpvU$dUwxnOeoQ$R9xzLrg10c&cem1H%v0~{-vsxc(y(`VM(o_IZ@t!`YEZgQC)F&>E*3AeF3DT`?Z`ZZ_mWl!Bh9#_L9})Z9-oWztTGC_+Bttw5_vlh~QdKvKbP|g(=&dAJe!;&C_w7`c@dqOrs3&f>XKZJL8MVmKn_doevdEYr$@gRmPe!p$-PWq$O;tDx@4`3l2$BZu|0~y)#%-cK%cvD^SgBEYEorST!q?LLw)0t=lx)Lm8I%*IKPX#VIQH0N$;cB6V1WW%tg4mw=H?%O#(*pFkfH+_I%<_L^5&%kg3r_FR)>C@LSD^eOmtwC96&VAp?R&f=}lTCc~Zu^pxnzLP8fNoIqLTX&ldGUA}X<eYzLGQ_b={1)8mI4+)Iy)`PHpyE#4fRoqW|Qnm1Iw$5xGtO-?_WTF)>+zJK`kxgu(B#BWV=yN&cgZD4SwUAS_vGohKV`9ee`)^LS=Qg<R6R>Cks#pI~~)jSCGs10-afASbU3Yi9Zx8JVpY0-UhRM}R{WU#LGhXzc_0-`}cq*kB<-%B+hkb{CXmRaEhZCIIZ&akk^^I@02h5b!9h>Z)qm$cJZQCF=tzfSgk)zz)0>V$*Wm?znS;+*(fDuRhUhbcxjXz<Q8+?K5nph{BlAIDVpC(l6sJq;10V0tIvbCS!14Y#=m%1!z>x1RHaR~IQnwIu8Yue*|Dl>!X^-(2W&Whln}r!{Mht}G|-4#$BZ7>l*w%xwQ>rruR^_A(Wo<TZ;StDHgdaQEStso)1wg%n~)hbXF5DZ({L#5Rx1!%%00dN66wyfQvlmRZoO$AtV$6jandQieSn1a)n<)fNWWbwR-z5^lOYVm1bF)C-=OsQla7%#D0MF~i=~+OlhK2EDyylQ_J0v8iE6@4Z!h?0Jl2=hHYWtJ~MCW=fSm#+V(Bd>9&1aB-u)q0$TKro+*9bU2qwU((3ua7NXMiaUw*VvmPoJ&MMknb_^2sECIGnM<Oc-Z95}Ru+@3#>+}2&(F`sgT1y-tMUWF#X!?_lc1V(Y2^-fttyA<HM{7-L0=^5McIFzA^PD*itIypNZw<{?p1AOEb==Fyka%rZPQPXh);;g79#f@P!!3a=v6!E9~uELXU)5@S6?PMbR7gD9V0YzjLhuI&Y!V*xO@$^MDOc!`S#C?`+l{MI7F8wOCo%lBf=nB9=>Fvy;i}3%}_ZcXpQJ|!Q#{EBaT{B8F=Vne$>G5&ug(51=R>>z6Cw{A2!K8r+hh9;n5N$sgXgSz3eCk!@>GnjD>*)%GQ3GDBfVw+aJWYPo135K!l5YhGQV3&dTFjJKbk!Un~essyfhL{XwZdHB1j0X$V9h`{{{608Pii!XUSH@VH*-P;k58>W-jbzA-F<VwnqRkFB^04NC?7#}M-=R#AYi0&=*ptYDcyzB=@_nxY#2haT7uosV_9)}};MDB!_i*hlUpifcon=1+5J!u~8K$U{9<oQAZE+T&Wy$)|>jnc}DAZw<os#W!o~K{@a}lDx;?_<}qDeRfC?s*rK=;4eQz($hcqq2y|<V$+LF-PX4;D5tQes7unCF;%C3u~K@<NOu~<|7bqHHXVP6J)juEL^?u&<nT>7f0!Ul{Gl>vLP%yUS?oae)qvMZx?zwvH+fYvn`N2Vpg+(QS&!q-JI_l&l~&i`8j%vXh`}4NmuZ7~YgkR8AA>iN@O~7UktWFRbOdtki07G*-oKy^<i@HWh}wX(0}=R9xuyX7SP-1_z?9z@oWW*>a3&cT_u=$Mpuzbf{BVGZ2sXhQ_+d3dyLY0CBJzXCjlLU7gpwv2^8?j@FebxAc&68|;y_B8#CQ`V%TzxXel7-aTv$I)ja0_ZmDYq+Nq=tsO$FeV>5)Ff6f^I&68M(7%D=s|n0<-QF*GN95qG{p-fIhL67&YLuD)+cdtFkCgX7%^rma&vv!#tO?->!AMyHa%7)Ez@OQ6yM!17t>;W^u(LY`vG&QE;K_4dAo{0H22xlgV9?w<}nI7dJDbKL3CdGh)*UVcj+5xZ!PX>XqExQ+7>{U<$pM?-|2kyk|1J-L}yHadU{;;-ZTIIDUB<+=S@nMjeG>JHGayJGJOy2wW)b>qcJJ~aZ9VfBryE(sGD;Rlt4&VcE|$PzdL0U2Og4L6S_^Jd342_*>EHW1&h*iAkkk29K2>kt`(`-Qv9y(IwyzR1rS|INdip)i!mk>Eb6Vt?{J=@cS$IJ;Va$iOLY3?<PrxUS8!X3^g>`pvYlr}5z`8|F<m897<f55*)gBW<V{NHg}z`QkjX`2J4tJp4Ii_1%M5e}5u?O>>fbyY4_WO0!RtYVi${oTKS-R*dtL>w{KNeSj67aU5C7M*p7ZPw;-2Ay5k<$U)ElDM9Xa1>#LBf_=`tRnzy0W0R{B9fH=Ba+mtpXb>uP-iE?Cg1+1f??7lbWbca;y>g+Z17Do1pbJ_nG=R^iqYc808XqL@K83tlhWkIFFWTGcX(s7q-Mp6BL^rgjYFZ?o*MbL+9QG5yfW0Pp<Sun*X&06=56zKr4|M6Z%Ooph$Onu11TQ*u=Vn}68Vda*hTmFZh_gy$`oV3jK{FWG@I3|KMZJa5r7y8~548=p7@P)<vX2^1dh&6!3{+;7+n!HiA{EQTji^$FmB24^e4c$*pm}vcm!e^Y$OSnSloT6tw@6Od7|Y23iMDIjGtU-=3qU}#KGCvJD?FwkpKK7m)uhuWTK#6!x22Ht3&a;>SnQYu;em+MUf4a1^>8i9wQBuX50Rg<=w3;kG!;yQWwntkXYd%)IdP$;-M;sN9e%(mg~i7}C3{0$WbmQX___~z=#7n$7`LO%!=O`nlBF=M(|QIj3Ecw7brZ#M1ge9jwg#!vYgD)Z0wp;^TGTV6&^c#So|klTrxqHOgKlawee;Dx6d-7lHci-wtMlZU$ZV{^73V$6$yL+oziemb@)?j+ILTUw+0(Iv%9l$zsbYrLeOe}V-QD$9x7aXNq6N-=0cR#QSKk^ktdN8)IjiK?AX_z&UE{E^AZP?E4xHyGf1t)enD%K4C#LU0TWVyScC~WS5VxXgt<MOiG;?M^M%g9=(IDEiNTPMg$G!La0!@B6ebRTB1UQf*a#K6t1j=Syc|uZ<QgI@3M?b7*SmBc9l@R*86JGy^bt8TdBd7oeVGeHgE1-Dz#hs68D*k_arKBfU7XWo0a~oMBHkM}XweQ``UnC9ofKbY&Ii@*7NntTKmeI}kUiWZixjflwI|Tsgn^p_L-s=FUY+s&DZF7HdI|j=ucyz5>^IBZw1%HZLGq>PEs$+dTS#;eNjd2ZU7P%%H2$~m>AB*Q#;qHitRp>b%1C+3S06;p*2dqDOAVeUl6e$<WF<pE=C7Ym2xCw*RM8O_nWoXq~az9D9_hJA6UPB1At%MxPyC`sH&H#8Z%$Rq(wiR3F0NumrY`d}-XLXwYG#-Pf^HUqTdo;lt64YXsN$mk|%Sl6g%K<nQSw$Be0FT8Hj(<|Q&5DR=IwGa0$uV{lV;T}1AmV`@TFSA2x7ZFVS0TIANq0}JYH@l7yNf(Kc0m)KgVR-)G&Bz0xZsd@rqh%t?N=&^^08rP7Qty~IX1)vbhE@C2s6pj@=7V(RFC7LxJW|=icY^oNKI3@l@f!L0pyM#1E6qfpy*(H(s(R@1Q<Tw`KQK!j9Uw-8IEZSr0Cs?R;|G_B70~h*9<;P1%0X(&tgurjyM*#rZgaC$<Hew+57p!TU^2MCXGlC`1fJKcv@6VLk%@Xuao4doE(y5#~&$sStJOQoX`X3brMtg9ITHva-OG<HxY~cOn;#{1Rw-F^fD7mJgyd(ESwpB@Dobzcp*zaM%Q<VxfLAZknxP2m^6g1vf+c&T^;mcI+#oPFbRj&MYU#eByQ$k@fb#oMs%eKR6Sw~v7~(8;?VJIS_fy}UZurPGxirlSk;f!bM{RlVO0ZvS2T+q&_pI@XvH{7Sh9E)67S^j+d?oWJDtNQ$~yw8U(|Siz4ie9L$pFF2dF@3lF$_r7plVzBnfEFD2`Ktj`g9R3O#5K=_lf-WHMJ~{e90uvd;E-48F1;7YRF8mse~ww%mk|1`*tIw&@Xv-gK0(kD%G}?^~Z3iKIt6FZH?1!weD$O-FI#Z&NKTr_z=xO(%3dB|N}*GyFU_e?bw%NbbD29=I)oz<;8|5K-bC&w27(Tyi;s6uZ}?;!UZ&Ld!p?S|r=g+472=Tgx`4w+aavNV$$*V+>Q0fjF|f@X32>O*G+VvWBFL3t+-?O|z>269Y3IQKD^N*Ji`rB}Me8)o@Otr6!t1&njzjs1y?aaZM)h=<}LE2Wn}l=rHJxj(Ejt3PEesM1)K-g$hZLT)MZVi|mWa23~Di(OYV{<y*^EEB0S<LYhp7N!7P7LTm3o1zR=em#%7+dCCqf)cc!|<-CR+iYWw#G4vlxS)KQaY(`TK#7!YgH<J8eI6aWmwhng511tEp#>QUW7w~Mb3}Mc8VT1%z521kSFBOAZA&^Fn9}t=t)y}!OiMB;I@$jO!9#Xv%;8Z4wD}o(hK^ZzE0j}>KvwtyCJ_PWg5;4~X;<iX1lLHjaerjD84K-#*gjE-dec6vV@EMl=E6+@4IBzGwa3{cKMkeM8=(nogpI=6;hewR$pwZuaU-!I*?^=nzMfzk;J$goSu=E$G=2H_kGTPc_uUa^7P)U_mz0>y5STreq-?vT~8v#S_#q}qhy@BD_GBh|eoEE@w{xyk^3{h`e8n*4v`2+RmItU4F2PW|(If`W|%~w3w+pszOLdqLqrWu(q%9qTnga&eE+WdQp0LQyrsex{%_gD#>nmOww>@NaUY2>aI$F>Ikaz%r$7l7}MJKfML@QEa8z4*J6#^E)Np<1p9C5|$Sa2VxdrQ2Z6B4a)W_)>*n$-;Uym=yY!?xZeT@=wGGY6#n|4gEG1pL=k~pYqop^*D?kc>#y%y5ik-@%Pg*mi`+1;vVpYc84#TA}*`^b;p=}9w&I%9~&#^Zhp$g>k(nQufQ+l>uz|PHdP5BVGejHi)#NomdKhG-vh;Ci^PK31h;enO>MA0tGPH_ngn)J+LMaXD|;4etVSTZscJ5~KV|U3c~@p@snv635VKOKKfw~AuM6T)nA#|;6A*<1M@}K&YjX0Zv%6q~mNma|9x`TV(LFf3BI!Be?guSJ(1lsqCz-j55M??j_EB<GH#M+_H(b)M(Z>0++gA>_LcBOUw}ZHjl#Vavo|OvZ)FWtM)zw<sk+$$&x23Hz#TygF7!U+04cO!x)l-Mxe%C)rXbcdwYl00}nY-*5`57h*e>tfN+E3LPAhtp74~dVSRI;+VOL+6-?}<M^Vu64GeR!5nDwgu2DK9vHhBY|k0!?L&)%0c4)RLvJeFT}>+VSv|X0sucO<hviL>0IgYU7)Z%KZQFIx*<h8fJuONCIbthMs_Lz2DXo8I|TeHH6f8gn4r0WyKGiQ5{dgv807#QA3@R<-SLI0mF#jtU5wq0e7_l2<|8RsZOZRAnGZYoh+3z(3f2i(Mb6FI#(2{qs_@wk|!Ma`2>k1lADAhYnm*8)@;qY1Ol7Xm4&~8zewtdr@M3uox|=DLIhIO)r=Y@S}%#};!*N{psfC|fy(ee+iq%RVVO}hU5<q%l)($wOZ`k5n;?nk>R>IKE9C*DOg~>nJ`^*a=$7tI{7OR2CM$$*1_l1D^UTIl0>JW?Sj$4Axk70EFQ8)f8Z$tyQP@BAYRSq3Kg2$|DtEPdK|vsh5!`m^Uq<0oK4LwAb~;#l69d1BCR%O-euLIrg8q@Mzpoca=r6F!tsjxI=A!bP&HnBq^EOH2vdPz8JU4kh>6~=i`QUBAtNm{LzDl?brp^fg;Qf7~9dlR)0^l%J7$e!%$ox67NURc#tj4$kVeebN0mhCM3yDK{nawhy8b8A0vqih^EaL@UHGGPxh>~_Zept&jRZKJyd5fAMd?5s;hg^a*X-1IdN^8ngt;iMb*%AS5XUf-RX=iF%#nfId?3?mblatMaM1pENDN~r&f#UNTm%b<0pf)WdE@W|Kc&le<>2Re|qozPXBQSq%T?eH%8JdB(-bJWE&Img&>qQK!r(oJaiTvycv1%U4uvV4E8-F!0?e1hq$2WPRg3DP_V)VqNQrMpuZ&OU@)rB83fv)z+#SnaI(nQ0i4tiFRK_~1fig(76%{5`ob;|AB5`)M)8l5~=@jo172aV6shm8gPmmmgdvhiKNnf<9!kI?`dBPIkcla8tmMVzHb98^5lB|1?AqJ}VGE_Hn)YCOT5F7aZp6$vKp`AD9txh_1ZBV}EX@|N96W=YZs6cmvWD=MFux7OKk#ecNP(>QBebq452y`7SPhh+PMf?nBQktRKC_C9*w;r8-?8Qp1DWvoR3H2Ty4H(Y}NL4Vj{ZtqHYr?Hm?gF?h<wh`jhviiOc>RiZ@V{C-(Fr5#vVu#rk(C%G>ZOLT_)~m&02GGF`12^l)lE30TYvk4(dU9H~YUNy?Llp_oZNj9gVC)kD03)!t3Y0`f_xC^}B&P<HkwjL`J%&RL!7mmlI)DMzlz1>oHK`75f3zCrLM{lmUQX=~b|Qiy#9`o-IkB*vs5l$-B7NY^WRJOnl13#1$mr8jWfgoBN8Ai0-PC%iw-1bsc>hi#xJklCW1d&gpZBiKx{V0;DFhSzb1sG@96Az_&X;Qe9Bc(&uB*gzZ(F$sm4+vBD2L@!Cr(H1?;x9%sxZt1M`SsSgt#7zwCyh=yKuX&Ysb<X40XASPQZCDXY#a0KZjIf8y&^o?nKiiP6tNQd2%i6`-TP(7Pv=Kso=ys;lzb}7^XGoEtDh^?F1cOdDA6RSj7fdW+-I9;-{BrFnMI9b66;BJdsoJiLa<d9>FIP=WWPOmN@Te9)yj}TZv6C1;1tpX-P891^0I@c)O)e+6k>M%`|TYG+EW&ao_02XLY>tD07(XT8SFDFJ8~eYBV`)4&jWPgT_??@bzlDDUEc^H!dm*t^qC#I9t1&N=t;?Ov)kSL46DX6bs(HA%X%R2C=|4{TQ3I3hWaB#7MFL1=W;FbGrQ;=ypSTR0^TXWmoGSR><R7#7ILEPPa6uqgBv9_0*`rl-VkLq$72nQ>H<Np7N+;69uF`73KnQIJtSwl~3sIgAAgk5~7hJ7#-8Vz+_uLC|vcQgu6|Wsp=sxidGG(-Vf*!a@N9f>ERZTfBiS@W7}}Pfoc$n={bnwECm8H5$I$TF55K(7<KFkd|UQVwHRISrKpy(P_p1ZCsqg&n~PZ%n*-t$TrVukUIF&a*-tyLXr#tBz;*ULf4YS1VUM=t?>jrs<NT14n3EqcF|fy-KrY9c+1J9fUtT04DZc0=2nG<siM+#{dDA^to(!txl4rZaq^CSqTxy5ZGbmmOa-FiXe<P9Hq^Eqln)sp-j>Y5Metxv#ntt*KGzzlIj4!!Wf>x1yJh=dhH2xWci2ef+S^2GR#S0;`WxN^80Hu5_gf@OL(O*y7gU)M(Bs@yO3*7}38UR2EUfo-p!VZW~;Z32t#YRUWbT_0DlNSAzAcfKEkUmH3lzBH+pdIw70|cz9H-Ms(E(0-chmfQm9t8ySht{-Jws}Ut2k>R%J=i&xu{$dvXAhPSfL4&`Jh^S&=NiUQf0+snXDJy~C&(omA=h9GydgUc30y?agup~)9SYou8O5H&*4|;pncKd(if`lVHMhiM)i^_iHWdbA{e2%mKjYUz%KETDZ>SGQ%M}O^bXkvv279DWGX-esH`m;HNkpq)%Gd;x4(w?fPkNV-c>e;#3Fjd5Nvzr5<=#EmQ};<kdtxQ2jHgW}x0#IrVH20P?}Z-cKvrD-ZwcLs`5Pjoz}-^&gC@mw)cdQ)@^E*v%UmunJgEww-C<t~*@=0Q`Fftnwha|}n1%trG3V)KE0!q~AIpRY`{xGQUM`;ecd~z;{U@$}Wmb%ThZDI7nBe1cNT@?>pU|pzP5AN9!5g3jEq{Rfuti=)iL9R@?~Gd{Ze7UYEU3j4?cnGa?cR2u1<{Rodju<qA>_T*6Ejo~EVW7WPau|g{!5m>N0GF{Bm+z4!E5ZV(dUhZ%)3wxLm?&!w7V3r9#g{~7&Rae33+p1W8wZz(8S6=GEEC|350#`Wz=h!`h#|hVv+w5A!~bq(uhApUiN+a#jhUc2VS3UD#arAF(SJ4j<uVy<w02jgWz=fPvM%3S-o;-&26ODxg1SY+|hc&JdNG%Jr3YjndL0%E6?jE0JqBP|Jayo50^N2%Jf{FBZNa1Xza;{_pB-BR6SIsK2hsnYpIFL?h9T;Z4ZCIt5m{BzM%}v8C&w^tWF^hWA!9EAiKk&RelMz|DgsAcMhnK*}MSq-{C2zIgru@GQdYbWi@T>KC+lbf`Y>+(X?=+u<~!RTUOU_=NuwUrvY?#m`rTx+&0Mo##zr*B@Hw@yrcgSut0a=+QS^Ou~!=O)IsHFkP&j!OaS+!YQ-{F>LJx4Gh258i=}1XLN*T20i&D)Cd|E->=QU)kMuUpY3k)?ggGnC^Gafr9Qet)?J?e_c4ksJNb^gArEloC9Uh^W2O%c^MmHX4JI>Js2?-MH6INoN1@t4P8-yaPaf@Q1Xs<6UR(od78x1-{?d|l)w~=1gjL2zZ<$!pw`iXnc?I|k(uYHP>N5<LOo96VM1Vf!Rc*~hg-Y)g!GStygooJV{Fw5`F7FTA$!RWX~0fcY_>QPBNM&M4UrUP)ZVT$;|U+?w<D&e38hnEb3flX*>NFZWGL_3u5KN?jV3EznPtT^H4Qbkdvlrp81BBR`CZ+BaW4`YlC&k#a^1LOn01C1eIYZ{#KYxSEdhz)Mld+|w;DVmrdn6)uURVHF%H(CY*j7iz}X>QDD!sdq$)0(OoNd}$j24kBa=7h*mNI=+GO`mIisEF{%fEaTw<tPiqZHgwUVo?tx-wvyVd7CU$(%hVuN{B{;if!LE3r<zWTPx!kQ`MxHhGR1_tS+t?^_ds#U@YiNjrC{@jYILSHI7EZf_amL&X~v8^h0$;njsFF25E9a8pi~q!Ufi<p`j6FsFl8HWZndXAOFUE-k8hQ*wjC`-{b1*mmED`o~dq?HyBATw(}0AAdK_#Wuv-flgzP`jS112l~0t`7+`q#M9k0RpdroRiABfHRV5U9+_2RlY_elJxbivK%_Z~p+m|iEZoKW@HyK^~@_XnE^6av;=_HoHKo_K{At$*@3N<@kC!_a+&P8|s&hkNry6!N_xEopJOX!?EQs8~*pu5xvU&HryB?W~HA^7a_pEv50aNl$P?m>2K_|LiXh7uMO7Y&V8!NKJ~JRl_*?cRFWrUYshlT2$;21aKs4h{_mkJhAlPge4a%j{4-Coj0A?Scm!5Qb2RWk!6IVLl8nJ}OY4p`mJFWpIQ930H)PjwcGuIXz(JyksUo5b@xEgCTJsG9efQC(_KUG7&qcawhhUtLT$+ka8dOdQbodvQ1ktXuu$YMF!i2u~z)3%Mwa{(!1D^=7W#7*#pzuy!{_th<i4V?O(e$##W0L!eZ6A`wvFCj_|YZ-1*DwduI)GN0Q%%{M+*Q|J|~2+nyRrXkTnPnM^zrMX1pK;(PAcxs}@L#t?Mb{O10*_Q=cLctiWI4P$(8U;10P-24&hHp_M2Bc6{ap+3u~-_N~efBe{4`uq5v-0ru$pOxHBy`zh|?cBA4@4=Um-QPQ}@5?a1GxXP$%>O*HM|W>yl+Hnh?4TUUTo5wv`)}|4oP79ipL6ip-DQ0KG|DKy`>ktl?e*s%yJLm%p)-4YaM`(B=p;Kv%9Yz<%Z|V8F}GV^U55}xT?pHis6ULbd;2})czH@DNALHzcf%a6=z}%%I9LdA^NZ`f-TEcRwsU8QBrzeIpJhkqmMtat;6LwX*Ky$-$yDalX-x_-MMyl8PMA)ZPMQc4nJyb3&fIu<D-Lmy8sbe6k)wE6M=KLDFlNsWRBLR8h<r#u-2#_sL?dx|Xq4qtfi@8!P&Kj{*-XmF2GCTEY;<fufOL|W{Fxp5-);xxI`-JoemgtIjA_eO$P*w-OiI?T`)o}aq;uI7$Yplyxs;DF824H3CdvW_8S;yAowOW-4=Z5Tkw#1-_8Pw3j`$!%BBnBT%-JC_XB6$TOqN!z7$q`A#sEWAd*iYWwgKTTtp-$)z$Vxv0SaImQsu}@KtK`za}YA>!C{e<gTa~rg6Y_NX!HYvLDG-QX8;lgL`g1if)LIJPN2cVxjNQC5DsXBq>_2gLsPj#Di;sVCPIV=7hpUb7>^1l1hc7FaBN4156lMhK>&|R1rKLJ0Sd68f^~2+bSj`vr30^D8(shiAPXuOz=IDE5KqU5rc${;AsP%I3<$_zE)AKD#w#8ijpe#f(6}xgm;UfTXrCBAFrM!KT|QEFJTQ_O;ZShgWw+3pjYh&d2MrbuI1&{SPNwCD$cP7|^3ixyJQE^tJR8q-!GJE!5yGkP$be`#9SRXDAXhk>2^JL|NE8(z6%P)W4wBbyrOSLY8Wzxphos`s!Q(@u!?Ao+I35@Zm5papxo}Q`XgoL@7Y}Hp(vgvX>0~-Q$k}lJ9TgCahbF|6>0EqNkZ3eOG?oV>owf`u>8W&l2TONz1|!0*0^`w{NKH}_C<P;M6ciHMFd<P;Op<F3B1I(|qSc{M-2=P5jw9f$>L%ybdrU!_8bX1Hi>j`~_X5mOx1Tze(UEi3iTl&n3pe(}X$jyi`&TJBTew;mg)Ai-kcFE?Bl=5R4u)I%H7)=~*v#t-d)2vC_{uBawmx6xell9py;b+;9g(S|zH0Yf%j_atm5+783Zn+rC;Z;i$Ptt1jgDavA|sU{OABa3{!dCqS5}>wRCKN;2j;?F1ov(Ci>+N?FUe+=n~KN1Iv{Z%0^JOq<MQ_RM{j-jG5Yr&RIOOJESdcy13!u2Tzs&(Ih{-L!gh)=#o8g#aMyQIfsS(JI^V}Ye6A!(0?iw-$=iL{)&}Bk1KcjFzIO?Eq3`q8*W4b`nNW?+*%eCAWC0aKOk>jOt#e&MICo0w6;cgs`@w&&x~~O_KC%#e*8N_0hAJggw)CA_-J2RJBmzhlQUz&)BuN%bbX)zgK7U;Ls_In?zE`Qyp|^EWFN`z_m#rhYLON_CO-EIu(U>%vO~fJ>MHJLRA+!h?8o1YhwFoq#872k_6&_6ZLw^Sq6crN_4<wX>qG9Y$B|?Uge~V3#liV9Yxmy3mZ4)<rj8U2amwMDx5g=-}cQ+$Gf+>rlKgjJRGkewh(*uv&zvj{Dwr!EAKe_DvgCKip=wrKvFs^eCq5f-co`@;ic%+ZaAJ+n-caGx)5~(|UPpSh);U*lkFv<bCW&Q@YclUD4>)@ZC{k!Mt@u<fl(aE7h2T9YJFb^DTddnb^UKiunx2aHAW?Pg+7}961#6Al5^I^}QNT=$Y6NR=^2=(74<l0RCFK!6i0t*LcqRe8Vh@=@=%&BUj7?+26JRyxHlT~Ik^_j7W(wR;#oeE3v6>8-~%B=J$#+<Q<Sr-v|Sw#(1rIPtew^L%vHvHQQ%C&n<v8kgnaxxOrnmY8mMN_3B6wjp7ilC}_fpnCAuyf&1b5<q}^(2#qi>6}vU29r%WKu@d!Kacvg<Xue)_A7r9xkI`BBl}LY_ysb_2`UvaH6V;vWnHs<C#n{TJv0wDQ!|(<?(nL+q8+AEQ-&F$!R}TVV!Vvw~E%hRHkc+=se7ZOc9RDsfs2_1H`=0pEO)3Wkbp2RD$AYI&?Ep)}}-^3}l&9tdK@8-CCQdBT92;r6K27^f^tPsnRt=*Mz4CGes|*#{|-s3mj^yqN(D*R=G({3-SB*LOpY4Mm1v7MRl@F#5~PIKO&|YPKI;QSH@oG&gDNBqvVDDr2Lo8(c?<x5FdQJ%ik}?{+05r<F`BU+<SKkcAbppdgm-rOuUB<mZE)I!rNo-Pq=f6fB*V{OSlA0UNH*c_co4N7mijFM(fPhQO*o;SY>)(v=+j_m?DSoLCA1r<Sm&|NC6_C;3rFO`5xQC7%@m#a6xi?u_Ju`4~jtB<zvVl9ej=9Znxz3ICA@z;lJjZ=M}}+zEMdj*h%9_q@j|Cg?b&sWtZOEJ|cZx*^S>tb?u;+gx2wP*ye4%+X3j~nenJo{fN&1BnTQLsp5i!1ryQ*5(dgeEV6SO+?WO~PvSrUiZf#*BpoU0U|iB~<!?qXCn@%k0z+qVVPf50fWj;j6kZ{tM8&!Zb_wnZjt(1TgqmO>ViY!lquqyIf1%c9qq)c!F{vC$oykBj)21~D4J7ls%HEsFEM|ymIv8Mhh$_kMwe`4S8`QnKOUy+$x!5w;1U5)W4kQXh6mS5<Ly#VzlMwJ?R2i6nDjD3sx&7F{AHT*jb7nLVwQ)b6NKNz~LO~FM2@60w1IApWn8ltoL0AnMIJcK7V!#Alk?I7AY3MA*N;0+$ie0o3Z6jhA7zRYO!Y&b9MFj~K6Ba@Ya5eZ`&Mi2Dg(PH{kYNG@gibD4crdq`0nAi#QesZ3R!SttRx~pk7h!WajQwTv<K1w+LBf$juS5d?zuSB*zJ9QE=D#1*3JLq%ZMpqFgw661s(Z~e%9Vd%Z;^Li*z@(*yxShz=tRPT`-A`z1xZ3X{;FgN2;oB5p<?fJzskcgmGSMX{3r2bML%uOqc20bD)+HE$*m*UkI6|s86CUG>YRFKsdA&cUFEk-4(@YnOjB39l#t&tqyo~=$Vgn1mUJ$v9Cq%jI_}$@{YDG4Q`ZVUWOPi(RmS5nSZ;3_dR8~en}>|)E{xw|XML6oFk+Jpvgo^SmB01DPKbqefn%Z(o0M-1A!TC{{9*#E(<0`Wn#4%0h{=*$)r~5fbBZL%nyQP775SO#GM#LuS~ePnf?y^NhLOb}cjPul6A#o)ZA~{AY;#3YN8;kJB{1s4FNv-nLtNrqmt3LCq(D4G#WFEvsy61t4qYKXt7J-O2(8Ao<SUHu#ofI;(z&<$oae^#LIw&ICL&;vut4#kMGnIz;$o0-F<_t_b$YSYi=X1unq16~NP-lLO$Gt+&_l#L%xS?U-bz1M+ny`aFe}IHw{4~<k|f6+5|*5lOV#SA>PEx9t(%fmwG@lZ>m8$z$Z?U%3-u`y{=ahsH+~u;CDILx$!%5qHc@ek{ws1Rly7c1W^R@F{n3A}63S>>62~2f1v}|Wp-9TboL8h5L|12;6UB5_$j!<|?B8eVr}|v53pY_C7s*J38Xa!y%4Q?EOC^KVon*Ng7?K4{Z~y?5R9L8o_TXW%Di0AaHkKIktR~Hcvo0<ayC8C^QPs38O;>26SM>fl__AHQ2;FVR@9)^mP`clZy86qkofXFPTxg!JSfB%tC}BxrjD%!T<lAkpbto*NObpXv)}<ZK#hEyqjwE%eARimn`q~k+9>tt`UvL3+(~;0kXi8<@pt4CPY{GVec#Ec&Oo>M30(DrRATmWopuoAs5?L&}ywS^U{`z~JHI&RAqLJI#A%V#D-pDl3WFom`$Jg9U%EWelm>*Q5kn+aU$lKNt6XfmjPLm{}Ff~<`>0&!tnN+3yo~gH$a<>Q)61G)*jRIn8k&H|&qP=b4;bLYs>9+|IG0Rx!5l6!&j5*oURSnT_Ta~&Mu@`sxjTkjC24QOE<4JW|x&gw-V_9sm=J7m!5zGQ*Y{dY>x*!4RNORHS@zDxZis?3X4%azK-}qy&nMN0FLIJW9s6^Q4wGsgU005If02m%96bZ!fXf&E7S(@nw<e^BD3lK%rKq(|mAr%EP&@jNjkOCNh0R{m8H_JCeP#PQl`p~@$y<uDaCQz9W27GqrMm@=r5O2Y!9mX>;bfu%65<8ID%0O39l&ukY{K9=~u|sKc9J)C5%<^<hk*w7JgyCBztryEUJ)p5dq@NHN8<lgpcS#*>C)o^ZCIf1$#e<`rNaA;u)vjNv_!jVqgX8}ATIU;lW5m_e`9-X@_;o*Eg5<R#IGVz}JpHzWZ3sGYG)Y@g`c*{amgB}#C8}zI_>TggMsz!ww(iKYj|}^(_lnsKwzGI5d5})Yw|KFmA!JC1&q{V-7}_NCZK&Iy!lXaBmlT-QvtR2Jg~jowo@R+#M=|i+vyu;%FAy_njj9Ify{sY>vr>b3B%WG#3>_5sMH)m+>d+Hip(%NafX^2bNS++k@X{3q{95r9aveb1v?_&UsNcsv0F~4!w^5%l$hd6&F9fF6n@Y8~OE@`US7_|tEt~(<u5BK>#S#pYZB1%RDW+e8vRINdLdDC3>v&eKPPO2;!P#`-9}~dL!%qi&{qo^f6sC(c7SQEDX&f_#7EsRt5IzvK)4N)Zi&R}+*N<~TEYwAC7A7^a2Yf=XJc;2Cec5aVq^5`KGgN3XfZ}H~Hw3_)&ylG>hklxLU#|wHYQAj>&=tJnCZNm?b72db!*ztu>uaj9Dr{uJRV80hNqDP@{kz)Io&by{;$pqvGba_)O`RA=8|3`$OIu(5v#&qYiqCCiut>t4)p}6t^ZsrPd~+SBDjoC=pY>~yd9D;Ddc5BPWxc2$uyvjOU?ilZ3mR74EGTpHmN7-ARt)SpY`@Sxz~!E*v2qG<QXZ@;Pqkop@`$ahLU_OcG)N)fNeUcEYk<;kqw^5;{A;*;ejh&FnCAk2sA7S?V+;w3Tk24UQUp?$8GU#P$Gu@I*$DGqCBsLG!As{05Sv9%)Csww)3cAxo-=-*axC?;29UCQZ)*C#B{*#3OqCJ4mL+8c3S0294`Zbt)xE9-%SzqeHsVnJcW7@Be!a_4tSI1N&&DXPQq&FJNo)D>RA}jdk0R{|UWY=dzgKxQk}^?vL6e1Vt#0K__ey8Nihg>l%6MaoMQccM>szI)T;_K^8Ww7uHz`WpaLI9@-I^ss%3FzJ4zQ454?4akyfv8TquHK#N_%hW7{ezvU%X7`=Mcc#O422WAs`%7_3Hx_6bR?&ZXh$;(N}``2=PAzuS4}skpj>#<a9thu-1zjEd(Ss;kQ4iL?(F*AQF`5&^mxONc!M;Xp!`<qhXH>tFTrE)b=6JyyxzV5%ojfYV1^9QZP<1czg9-Gjbomb4LU5?y<C#09dUYx7>MP|J3Pel7|Tm3A3^R(Ao|0Noeh<2=*<g=wtH)-r*j}OLTdxn(@Gy3<QL&)2KnffXt~_iFE#Uj9il}a}eoRdQsvonZ!mEhp`c7i-((A^Z>r87%bjUoemu7Nvm;*<w!;heiGN34-^&|Q5H|_nbYCVCXG4^!dCct@?!TKGdy}YxA;o?^z|l?6WNaLBBuS|q8r+sY|S3)0(AdR;R%G?yfLQRKElHjMtI_r969s;i;+9t8SFQ9!^HDzJNSGw>=QcK^hRt}o{FY8tQ@Q3=askMF0vI8e~VUhu`%h$w}*g^=5`~l&Z7iGk=3YRC!gp{FT?@Ta${46I4hC~21E5CkDT2z9q9nu0sb#(w2cAeW|I<SB;ZM&#kP2c2`2ppTI)-iA^@YhtI}z8IiRA~t=4`9a^<gxB<6`reYTA04%<FnU(;Fz=O46dT32itU+Zy?d#Cy&xZN|Z#}(}kvz4jG<<P-HpH$`u$ugLJmrK_&<a@H-o1Q&w6av)}#7r@gfUx=+3=~nynT{~uUk!~nGC&O!$*_iI?MzsL3J8UQ5(du}j#RXTJoVIlUB-iW`z~fcgtq@id^+Jc)7ul0@}#YAmuV(-7|^~*1haIFlU@wP!=e!14fha?LIvl?RtihJ-Ee{Y_8V0YXLQyDDTOs<)6?EIPpo~Gp#6E;Z)cX2I0kO}Vh7G@`*;aGxPyF&mi`#GmMhM<X4ghqLlm>k34L3Fus!B@;8bb}EMF(zhy%fA;MQ)Mca8)`v`Nix0wa7dhw^94KoLO8q&mqGC6g*6AUP&=8~0TD30FOk3OQlg!Glez+xIDz!95}JAL9!VT+G37<(#mD`$uFlv4RGh4#f#YDP$^5e^9$I+2otoBTW)(%YXwN+vX^sv}yd()x4kN0pnNDGn9e^*ZWX3PCQf|OemEc9(NYPFe8>Ff>|koyuW}5kw%h!Q^LNb!jUd&o>p%`l}GQ@ZqJ8^_Jv+(=6G=spLLX(Zr8EW1uzD@k>yI;a3dv``YMtZli7JrW4&EhkNzeASJ6JSswj-B1u6&=NqF6Ke|mw{A>j&x8w*i^g$g+~U8UBC+FJP@AUbYZOAgD~sV&u=QxZE0B`t2DU@F#}k})x8bq|syL_C@*@}{S$JHdqDmzA%Dr36#c0zp<0X()#+!;r~KQI)ZfR~>egkd($!Ud7{D!~%E!A<!z#Y8Ni53OLOin5k_2L;Zj^0VseviW8WfbAVPLZQo#$U1((N&X{LjcX3U;$}IFBkommN7uwx0Zq{msZdTQ?P-Q(3Fd>qC1VV{w=mX((DEqB3v;1)HmrxM|BS?qMR-!=`pOo2|&4VC~HxR+&V|11ThQ*%3vaL0xH3w3w6s>Y?3X?Qq?^N{X2<rJy=H*}^h9Yl_@eR!};K@miii&_BNQHLNOGg|O%Kz{REfYaDEgpf)jdNY>)%T5yaJ4*9Qf6}HgOjHg-R6%8?f$TvS+-+LaUytLk}CbulVf*Rh+)gwVenTvK+Z`AsHxv%{yqXj=>9mB#18*?0l=Dh=;kPYa&;52#7#zdSKDeCR*B00kl?W5k$|MtsrFNSCs=?T>ChMG>Cn-8*_sg{R^9)QvvI&u9NUJJB^DXEo}VtF=As3KoB`ydM_N$#anLCz=>Dk!>jGDDAfNK$DBkn$KzwfMYR4|>W{S;e&W4vG50L3O%X--kMSI!+^FKwod^@zx`EXzcrr?uFH|YoTd>+7sB4k_1`^$~;QJ0j#`#5JlP4R}DTu|WU3}XnB47!Bl@}+cO9UD&%s3}%sO2&X5BC0Bkl0kOh;cjoda}JM}YejGDaW_cOQJ2mx)RzmDn>Nu%x|lB)l^#-8yaEphXJM>w6)f4}w7FvL(Xw8xm)lllIkOY*@Vy$ma33lnlL!ib_1E5p_o`9c^j|f!H_a>L)V?mLg<EVZ)JSC6leG1?VP~RGH@2aHWP+H`abqNQ!p8uz65QrSu;BfZ!QZ9c;b(n83Br*Ps;?=SnmNh`Ri`(Dk)<?fTXPsSNiRKNyxP`g^I#|TCt3KG&xUTXETPFBXoj#Qo4hXR3&ZbH`gV3r+PS*EZQ}ThVdjHy_oE3F%{10%xvcLes2iA*fZyW*4fm3d7%iLcp^zeQo11RCajv`K1~pR@K{j@GakBZBRWcjAH)5D<5rP`~0&Dcgx7SSek)u;fL~MbMOQ(A|vQmZ=%G>GS!)LCa*Mad!>y-aGbFZBWT3cM`+>AeT3bby1kLhQ=4rQA?JdAW<0mD*`D9<XVe~7q8_nIQ6x6)PxQT=aOcow~<ev@#eP>wSfdn5Duh^mH_b2sev#zfnP!al#;m2yWHH)Ik3C-76pRE`ZxKnt;*+bT<5ky&U8ASsw~qKMh^HpvM+4;LcV@rr|_KFyyX8x0a_TrdsAXZ9vta8E4oii6?Sb|S_V1rHqMEMuWaI$lWy*}rm$uy7+QeV+*6S2({ov1JJ9b5LA#$fl8cMjEK~)#^ltrJXoMm6k9x@f}rQtgtBjh`(4#Gx)8s9<8A#9rrraU+L<5sr!+Yok60u=b=3}N{|s7N0QqRj1O^h*6Eb9QtCm+_`3B9ru?_N%>b7N=Bk!)xnpUJ#nwlJAz7eQ)@h};D;1y5a1Bje5HSKT7Slg(@}^7mFo&<J?Hb+{Z#bDNOY(WEnu5s^k|=jV$Yh=^#&72Iv}VFlO)0Fh(-z82PXIRX+c@cVh@ugJb^dz>{4WVF)~Ik@{vRB<;YSV&p@yUbz2&!^&OPuB(a08ib5Uk`C_}2l5MZoIRDwao?V81l^#EzmdsQwV)Q1@E6tFzz+P0blp)|yp1JCs|gNy*><#m+uHR)cza)#i=R<szTSzEZZ6b79E6QpCt^`er|J`r_q*)GMduFnfzu<C#*@P)(59?S7>WegBmn%&p5&zXOOLB0)H-@T@6c57@dx@0r2kaaC}|6jVKVN^bJTkk7Vjnds9BaYP+LDiFS;~4sg{zQju#MHi`;Lw5-iwp~clkAWHEzr=On;+M-FF!=qm^<~{aY6v!s43r2eA%d(HV7!ijhygybI)CWY${qUE&=+66YeH>lmS*rJ2GiJ02R$s01dcSeefps$e3>RhlA}7_t2r`)_iXkuGzbD3_-*REo!A9_Ouic=`E-*xzGh7wQXmdWQM^KdLxPKbf@h$dA4^aq7(u)9F<*LIxZOV$bt=VP~Ep8MJh|Z-|!k}0H?n+O7a5x6hD}2J4jfbE^k=h;cD0r!LYO$`y;i;!T+_d_50bs6M?P<-pT5qW3nFDN_8bZe*mDL#4)kk%*Mn@JKdQd%6Jh`>J&8a;xfr@i)nhsC1cCbBf3KK)-BApw0_G2Q^g^r<=L|U6-i{*6u$zCdC#i!xNeFIuJpLL<t7G(V(m4p2l$Mzk@T3TNNZX~dc1MM2sEZhk0++xdpMngk9rpQHA#sbU@deO;H@_*cvS|KgC2lR2?QcXtxdA<LDvtK;vdLV1vwuIt({5b%ZlkRQtc%>`g<VBsz#yz@%g}({BHXrr3s_c`y@c|zF)Qlu|eLYuA)vA8k5I{JSz7Wlfzkf+vi-sV#fwhs;-XRva*XYbGiIt(R!AW>O|I}>0PQaM|#|M5NP-HD|uLiLX{0RtegFB?i-E(ejy$J(zChi35huAY}56Izf$2aiYnp#>Xe2m6}Kc+n=9pz+W2tDt@B#zak{WO<b2KY0papPyrpN|L}IkX%CW%4%j+SQ%_|E^=*@cS#gxH&RAVEx`TUjvw{mk^&PGC2>oM`{&5h0n`;Log-pJxyY<ZlwBDw6jlR51S=hrPnv-_jxR~L3!kvkmM0V(>H7Pt?S-tYw#07HX%)OQ-mb-u_WZbA^LWGo>0+oSj67?4e~z(s}+2&f?hgom(trqsL@@Y@R=t)I$|uKp7ZXMCqQ!eG<orF2j(Y}K&a5el!d+WBx1JRT$I86+1T`aZN=tR>^q3C)OTW;QYmqpMl+?&GMHA3Y|c*ME!;^$1nsKEpq#BF|*mx?*XNe3T^`n2_$sM#C~Vi<R5|N5u<Cq&qQ>(^OLPT<;9L6a|j)hRgVuZvL<#j2>qlE_sl71D73th~wDscu637BT}`gL#`G0Z30@)Xc#$w`7Zi~Z>b}+?vF0Pcv1gsvndi!jpld`AGxt6i?ZaH$*bQH%s`ugOsb)DE>{AppXV<~{Jjz`DHI#tC;i$bCBO!cD8#wvzb_LJ;M19`mX@<SK<P_;#xp9XI^_b!X72rwuofV2(PD=+vRbpq!e*C-GH}`qSyeAs&x`7rVadMM)rF?L4)zGPBBLnHOMd2eiyhX<mQN)-5bMT-`TI0Ylhu2P#hif>%c`3iHm~Peiw$K<{FF{AA@I;}t>_9%io_B_fjc<t;j91E$WvU)zA;hD$)bCVYPn>2FZ5D|06Q``e7|?mIDE${dnC>=+UAC8w0#F!97y9V_MMxLRf<#pP^OrN6eu#013><v$<u2zs>@}Uf@DekGiTX3HA>t8fp@L}BGL&AQ;c)a42+bMlBQVm^^B<Z`dtE@kB%+2ZKNg-ahVE;5dw{&<%)i6MB?tXzkXqg3|D(9j5@76z=OiSX0az9v@$w=YRJo5kF~9GE``29m9O8*CZbjmH0fK2BojndoxZ~hxn9cgcAd#LB}q1Gh-lXLtjij1mYRSla*%#LNpue4W73f9hCbiEP%xkMBxUlYt_adI1(;Vf$W(607{;txcljMY+V9+wB{k#)?>IS@sBWQMC~iHr&;}^~iY3)T<47^rmrF}(RlW8c;w9~|OMXh@r&K0iep!{hjY723oGlu+!d<npOkH$lK&;Dr<lO)+sqm8V>5k6>7Z%s0LWLcF)$g$l)S4!@_D}_Qgk}Y`iFg!+IbYwLi4Mn?uWLG01ZCl$g^-$fww2z-fgQc^CIJ7&-vG_Bl+QwvctYTc=60rxsm=wSQEYm+@G{bVDV3@J5eNoZiD5L!&8xRjURac=6U1*6KN^5EWps^uXv+lVOIM!=f6;wwt1R1sYMZmD5CD+whnfQ1xdLG&Gd)l7L6VQvrQyU3T}~a3U_-ge^vbsJz}vY@xDY4tkEw=Te`^)d`dMfc=_HrS6)3C>;(}iWMyLCz$eT?y&gYGkU04XAlDAXjGO4B!<NKI$W=tf6KKR$^seFS-EMR*-6lOnfFf~$z$qZc1FF*O=u{VPk>55g03fh0Co~R+UlcL)TrD$_)Oy-6jTBgF#zal(4gaEh!QneiPV$Mn$F(qqhy00|sCulQC&vI1u<jH@fB?^ck1D4)8kq+KO+y{=X;$=jMg*uC_o33uXy0m$=nPO7TpTN}e0WI(_rk8XH_0iJzG>cOrYjVkT>MDnJLbIXu5u8a!X32A}x@mF{5?t=cV5CHmSCxp2ybWEtjk|Gt2Fp%(GnIa*pe6k&F7OVf(#apzH?LmN4RkihZ9EEi&(0uLc7i%q_MwiJ5Bl_>r7Vq15wvUOs7LtjH(@byO`7LTX><g4s@Ru$dSYJY+CG8CQ!6Z8fm;`JGZ(mm>APAFw}$brhn518YqAhxa0Zo7akFlrSVUcZgZ;*6u8=@&6x)nK>f7od2R?y8Vp6RZoDvi!Q;XUf#lKjUrM(8H8IBqyI@n&tq}ldg*q%^jE_6Ty&hvd*UWB6*NH##Z`o0ek`3%#DjtqTLvE2{BcNjtcD?<=h8ln~zbZ7*vz4{Z*fqu^cg{}z3v`1rAgma?(^z9%leHs~AWRKcQ=-3l(0Vv*2pr7RyK9EC6Z_?E-k}HJpgv3)*d~aSnw4$Cd#65i(pa#_EvL+N1UTmotyQQ$-vRaWxI|>jlhA<B(TouP9^L24fQ!}IjYA=jEcV#CVy>rH=AlW)YsKA3c%{G{<XmHY!J)XnITl1K)@ZKvM$Lumc8_+9)bxYwnL=um01=G&-#Pw``wLh2MK-<OW5LEV-z{wvq6iX?CK5@0yR2J)4?FaOHJ)A50PA3f$daR9Vn3AyKg8G?wO9dV%<@cMX3Yzx7P%~hzLCFu3L@OW<^*g9b3LCv#?&<;U&z$O^g9bNZ2m%M(7Yi6ObykOMP?iWxad))G`6~L`7J^gmY{Jo*$SkSueB@`@7uY-ke&YX<J2N`z0vX&5PQ#)B{zc)gw8Dh4r1@(TS*zl=CNE{9-E;TFV?Rrd3qB7O;^D1fg+z-mpnbT26*&u#?W=PBxt48)dG_0$@y~%FE<kfezamG65gWPJz$W(RxzYXjh`OludgrNd8lvI5q*YjUaE9gjYx;MepzSM<d{FzpIP#nXXsuN&ngY6b#lEMBn4h($=t=otPFNJ7ywWDu%tM5ae5m_VQQd_y?PQ?%_8WqY-F<ZH12a#{d^J+TY(s34s4Vm0DAAAvRHq!j+)gAsQQYn(cz5S|a?TlmfWoWHN5i+P;CXrK5i^`21pE(S8w%t)Ui?&(QSHFVO=`&Reu-Z}3cdW=+<C$$|HpH~rLmN@{Z1^b3UkaM4({w8fArqfR}fd5<@{WcO)2o?oJ7@@J!u!oY|xZc89DWm8qS=&hK#ZI+>^_9Dn^-0RKCqC091#$f-Z1FH5S{73>w28)nsTaTUp8j(3Vi9EVvYH5yfp`-`>M{xOf7N7pex5Q|VLb`3qBm1`)Y9@JO2rLQhWkB^Gc5Xsi{}=4mRqItw7z0X?G9I7kI03`JyJ>`=Ts^2lNk(|*VpGasXl1D(`$X9pX<<zd9Nnpm9{!Knqz@&7?q2b-Ztc;zV9A7bhdKkPrV`l5sl!)P8YhXJ_?ymp0eKEi#Rl5gM$!%Yiq0_-lCwvtx`F;}U(vO<M#Joy%!!Wqp@5Wgaj2%-i4CB+V%IfXe8!Y1<f*pOSH$4@$LdE2-XaZCj;r{-4ZpA^vIQ$D5rsj6a!V1Sz0)rkdsD2Yp<IS?inG&MgLlX7w^CfFriv?ZWE34m1q2;&L>R)6`Q6$^uzZ5=X(w}q7PtjIBDGr4qhnZ;<ul{wAd9br|Oo3Kfnr0&I&rLS*LPcDhWHD}7@$7YKL&1363W9178w=<nzYRud}^k<vnVo`h3#(sB&vm<YjUxVB0nupU(QfnDusj@L8SA`{6_w>zPBmIBPPc-z3*=VG}#rqj>qWB_D^X2D>=7v2Y`_YgG<YSOaa`b}`&kiB;!ubm9gfc#dBnSMp18gD0aqJC}RJN-q?n%A;R}R2a-o>A>mGoVzT?WzyKzft~XXixa6CBpAKnZhZZf8Kh@WuHV_agj|IZp>RG&MynxB8a=`D_;E;jOCDYn<uAF;AsY05wEXq}d7GOY!}Mu_-q1V={iKExvh9D-diD>3FB^g$Z%#*Xmq0P>{cdY9fw@qu0!@h8FaJ0AUhU^Tz>1Xe8!^#DhbyN?0$YEdCAvPa=ad>*!@tGJhCCcVHl0t4oR-w=Hh`ilmB`mfWh&cZ%Ci`69Bj!u&*+z`=I}z!q>5Mm9rqfjL<_0WL4XPRrWW&N`Sqf{M^E2v7=_8_j6&bSJtus|7>WOT8G&frxw3!|s`cYEY`sIxWR^QU)n_s$$HWR9YUqrN?!@xl<sN{MzR;*6H>&@vd=PlGI6N%l@M;*_!kQ>PlZaJrijO8G)C)axc8$Retn)lyA?=2p>CGwfONTJJuUrr?%^rQFwz!{{%eyc`1To@PchAZI$@ggEY;CtdAKg=;UQp_`cI=JT%hV)1b^IHlINCet3FwUN%gOU2isUqJ9tH0E5&(LvKBS1>917lU`>fA`is*Qh-(9Ws3=xO_Em9rev+C6VmAl)>m%L9@>=beua(Lkf5Gq+Y*q}X1@>;i^93;+XUCFJQ1io!N{Cg1P@5&Z)PcHyA}v#0E~sZMV&y<c-0?BNThy9z@{cJaqXV&Fg)!CPLr_5SpwpX4uoh6KZ}hDB6@lg?C;Z2)v#k0i@_~hnxtBF-<yB%!oUkj3AN+f%>zjXvNDq6?O?BgEJWmU6{emELbsco<2+o#fYUJ&lUE!&$KBocB%13U#)aFx#f_;zK!kG;xgiIn#@<jWaTMTB^fB65QhHj=6FDg&;ZFc&KHg;7Q77&jFLU+GwhQcZLk6>NR||m=w{^L#1ygy5{5M*T=+-`UJj(<usL<IW3RsuDM&9y(=rv?aK<Hvq>k#`Tt~{D?{H*!Zp0v!2KJW2IBqMBb7nw4=6sF$X(lyY%4lQb@t>Za`%aFe0dEyUH9u(7I$R>GYuzwJm(Eg>QpMc&#0b}pKq{Gt&zE$<ym{3(9TPv`Bl@sFk?{v|zWp~Qs^;*1rFz2g<l=jO{raN*f)XlawocI8Or`nY)12>#RASsYw7O<#v5wNJwISp%s$u}@)u-^8ti60b||H1>PU)b?x%t{RZ(8-zy<;&85z}|tP%-y5terv?U1|)uc#Bq`m4V>3*DKpe3@0A~wore@eZ1tZwPJ+m#t)F33F|cS`;7o}-)L<uuIn0{akb)BNbs_iBcUZCscu@{?e4~V@J&C5bH_q|L{4+O^iZPlx6)K;mAji|ybi+iQAHKt$Us`ZyI6?8cm<?If7ndX)oPq1s)u^1|7OpgU*MKt5-+p1|>8Tv{;$3?K8%bK<>tD`{Mc|UJE&W0QQqK`=zeq^TFkl=#S`LoEL7IFFSi?j;-QLFn{NeiYAWAvTELubJJ@vwD;KyRzBZh!o{seW8Q%>heM9=8yD3S%tI(8OKhcXb9g*KBgHC{xcX9)9!)P={-dn?pv%5>WL<%ho6(RW;(^9OiU*$R{W<r2mAIqSDy6=NXX2`r~!-I1m=)Z|9#Tr8k?Zt|6QqX{$rilRMDjMp%>!4}T9XQ{aK8tCKW5YjLj6bg=&G6EilyC1JUN$95?APr}8vhE~YpwDS35EIeLCg9gqIz42CK?5rME8L6H;8ctnZ&Hy9(M3hI?+^x{wO`(Q6Q#nRh>pP90i?YPqI8ROU)P@MoD?@rq^I3SYC{!wd>p@aat>R;W!Ct<!Ot*;(qS%!IG^=8S{cMbnSH9vqz_*+H+JYXvr1o_u`q-!vrOA|-<_|`UAb&hmgG)1GxOWc%*Ldu1`i?f^vqLss8c6Hl6jt#bcs9AL;ctP75esPzU@hjv(91D`V-`>XikC=>HH-g=Z!%f1F7DR@9|UJswYO{l6sZv`j8K^TBCVY6=G_8Up|v{%7+g6Sq|c)R)Q`9Y$E)cFvG7|TR+p-xU)DDEt=C_WoN|2QaQ~9p_9h{)3!_LHdYG}^g8=Xmlg2hbD}OGUheh|-N%l5QC4EMF@tP$iN0g>{E_b&Co|#Xzz?{4ig7)s;!xzNfAvVmDrgo6=Y7r|DAMPSG><!_+At>CJZx=e#_hNPU{aekppaD4d*q#<agO`R1q~Y*=WvcSzz&s_J4wwxNBU^s7g$d}Ga>2>fXHRSAq3k{5=lZvr4-mz!G?y8ixa>FBK&ME9OT2UdtjWfU|$Az#>HIX2%<DOHMLBy?Bh}7<kvuoyQgntM`jV)9bUx=h88!eJB1c}qe(E{hH@ZOHdtWTse{}4l21oq#aM?YzTo{L$DosnAD|vEArlrqX+Zb9|HO8eZ!3>D$V$G&D#ONwWsrR)Pqv4;jRI`!zcP&6e+4cQ%$eT1y7dz*>YMH`tnz)1yd~#y8b0M<sG`*McIj@(=+eHR)Bi_KK$Cd7P#5X9NUyyiiwqd~&PL6TizyW$4E~mvztb=MXvQR?><L#}^F<T`HSB&!d2ZKYo-K0=T5w|WY$_1DfR)1RH5b<TAt;7w&hJ@nX0Fp89QZ`iZNNPEVd8kh_)n~9lOgYCH1xrSu<TiqR}RVNX3j{kGq6_XRk2Yso|pW!I?%_^870i?+qINGW;4;=$k>}kOA6vlBp7ijPWe&NhrQx4yGYMmjK)Pru|{5fvCL=@ateR&cgTkia&^EMovp-7MdHLpSFJCXG{P+KM}~S-+%ccBR1KTITMsj>(}kE#jhkiNpvB-YXo}eTegapqZi*8c{+h}%LiDu<l)ueKn-1uE(?U8H+(}d~#DJnc-eywEULhD7DrKB|GZ$u#zZpsh4JyD4v_9e0`>)pnyqX*)nho+lLPDetfbp*;-x4Lm|2lWo9TUyGYNe2{XPJv_FD^pO7zwGW2?S>fMRli8^-va8p@h0lIb5kw%11B8IKCI7$PBDdHW|f)AJow|CS$Nm7*zAa;wY3rJ&mDWQzE|3LS-#2)XwpHW4{If)*1PMmM3_o%tnv?0p-AfLzMVa4nE`7dDJGj<UO-w<1B>ylwNm96=Z=T1(E6&V_=CL7;O=C9Lht#%kqhthusNNk_fR@srDQ;%<f!@l0>tu7%okVw}m|%-GlS!M-~g#=r+KyN!9izK$OnnRKAul;3Sf#Gmb8c9UYB&3U}tH>P;i<uxLtPZ3@fmA_;;VWFSs)HHAlrW~TNS(xLZF34XRdDpwqJz;_h4Kv#=I-l<JUtOa&AVhq_Q(1@&nxmLzwQ25}<UCFjaG_Xff2x*JsLCGKu8twabUe3UP9GeQC^44l3w;-fx6ji~JYW4r;WT)}XHUjTBE0hfb#FH11luGlAsQAAjO3UtOpJz^h$O|~9YzgUZ2WotPlD#>D+*@~u+n+|Xq$n;DPn^HUv(|aHwLxHL$Q2)+JA=#<Po*H9S$~2sME(%F467hMC>!B-b(56;EUD%p9=&#AcCf-TVIpD=bNw(kG@`a%_;4br3iE4kzeF8nj;rhSYhwXRQaN7hM(6P7$`2sgw=(a5jaG5kFD1qXqJG<bIuTsJn6BTk*h!il5-u#gXp1NlSJY+GswVo4`jcO1p*a|pclUv_eK3H7U-;`~1+>W2#f?bv_Q=r#z_v23`;`~(s8<Jayfbl3a6`DZ>qPA5HpuN_Uc}8pjIos{H({aZ0?&<G523U|$MD3Zj+D5Xf(&d0!umoSycyp59-cmxkfpRsC<hPbTk1cD#BaYyGwi8?7jr{s;x(jFD~3uHr?-4;0eNc}Qgw+w4=bly5vvN{W|ew<l^hcXcRP8*6VDYwD8L2VgAUKu0#6)XxIpt9(|+%oMw8(+LdYc71ALU-5}`8@^*l}9=~YRPVf$5I%9{F!a+R|E@sn)U4Tm@RdcH*HqIpyRic=^#7uHhjMbJGQo%xu+g|Ct>4noHT!at4gohZ&-HGWTfBfJ~*NUFX0MyQ(piS5w}h%E};G2}{&V_1JYtq^UVeLz}BL^RI2M+w9?2WkV+0V2jfJlr?SkjuhAp+E=QIg3O=H?Wg|%Ae54Q7on4a?(|iurDhb1gu-7ZW;CjP!&M}en!ZB8>zws+4vPqP@=kZk?F!0(!Ae2jcUmaC}s{N%sb}7Jn((;K{ndp<fHKk8)l!$M-}@|wwML0qv+LCXpwJql^@hb)ZYj4+J!r6r+O=;B7bLV*cj1*EKc5g;Ui+c$?zTETa4Zhe{fbGB-s!CM(2LD2y9`-hoTgxUMNf=?cFAU8U^T>=TX$A+E_z-vNt?8`-J9W`Z2D$YD|5ZygfR9C^Bt=o9mhVfAgs@sVRqW;Y)^X)1q5=dayNV41BqoiJu8M%~DK#5a4p@p!!JJr>h_jrM9aYhUgU5Q-S{>2kRQW$cYHB-1GLu#c?P0Hv)?Oyi(-NEb-yAs1L*)`oB<NmXnFo6YHK_&us_~7|{NWmw-CB&GM&(qS=1HBq@J_nFiY4^cS7SeT963OodoM>3c=CB<)ANRxIXTiiY2QPAh4arD7|oV<l0td?bTXVoNFEr4)P-f${RZ(RUprFYY=3pBkuwR~{sbv`FrlrnE23N5GY>y<;IEQY)YwNM|3FOC)_9FR_ev!%%>k>l9W6b$-;58377kg=@jSo`6ugp)1a*gv@4wIClyW0#aD`OOXRrCZuDVLOyFlrvj_(ysKBHFeb(r80-YBXqvK70k)LY6~g=>KAu1K#l$W}F_94Q>%muWUVKvTjYw=94RkAJ;YVo<ObBYX#ZC$Udwy%sYO>P>kop(I-|oaU8c^WQHNuxZ#m@$-ZCk4xPV|0&yf!#}3*y!?quZ^^*W%&Ri*r19HgMp@T&8Ypq$}1jF0zyA;*#9fh|g51R9i`=k@gbzIckDoV__E3Ee@gFlTVsd6HVY)6Eqg}A0qK3BNR<i`JR&Iu3?Kd!|wGs_l=Dk^msRrYxn(*1p^~Y=}?tvRIO8AUX(ahH7X2zC>IJ<lja8cEILRlfPX&ZpyS+=G?{b;^A=E;&yjC(%$pA~Vs~74hjUl!G_XZft>lbZ)R<6iJjh@I+6YTExS)OvE~^dA-U78!eZNfaDJ)Qk8fht*>{N799lspGj-WuskH*kdnhCX?KlMZCc7thB;aWAaYY!4=T*7tHthaE~t_!VWv2qm$u`^`GxI7{v1il7uXCXn4ioMi*=*(1$JC0$eJ7io`-8Q^|jEfoEB%*aP!<XX-(RP7I43HnPsQihtApl6p&RG}o>hXVcp6$yS`slj->y|BEJ|afld>;dVQ2*wP^iwaE4kp`g-$3Pgqm0mY5Q#uVe^=)WPlUv2p@lrC9k_{SN<5@SGxH@%8T`W1Xr6+K@n=5d>P~fx7N=BE>4p?uJN9*$mjIT{Xr~21-WjNQXT-r}f66mmjXA}xNJx@MWByjB6sB0HRDpQ=hauiw(>;R#GXY1o(WKp!ycnghSNvHLfL+7nGE*t7L|chxG~P5PA9BZ#jNex{Kaey11!)`kNUr+dgtqwY$fXU>Jbup@C;RR26trS6{%c`L>cR{IGk1yjF_T;<<eOO-b4zZBZR)-mb;<)zisKhYJn`)Pg<~~Zjn0j3P{J3k_M>)P^df1J&|MdD$_Y#&UYDkifY_M1PX3Si@=`15Sv>A3Rt}<_?w-_`WtzxXVh%(HJ(8~5&%s9UJ;s$|4X{qlsHaT-H=%pjr9)+=+n)Yt7{cUYrZpE;4Bf>u1d2i&6%Vm*`BFYyT^-Ni4%y^OMnd)$8RdA{;k@it2ka67pVzfdtb3X_7hVr&(|WgLFXkJ=!OFcaW`+VMX~y4(uKMpG05Iq)6RNyU@}2#(bdpk$*PKQ-hV%D)|0<kAcp*oyzw@GXf{H+3L)RWn|1in-Nr)vYvwJid$~3kic8LyEl>w%*N2@k2ZZ<#YplHX{zP7#X^sP_DF@{@1e`u0p2dOq%fpJYnfIU0YMMvE+Z8h5@W=)H?$a39&9L>v$aQ-f}eL_I_x#9t~t{Xd6J}f|hb)LF`ntmgUxzQV7YT>tZ%rUN+-3fo8{gZ`ABxK{rzosT|yg5>LmK&R|zzTS@$#3X3h*iQv#Hy9Z;$WUZDPQpoLZFF=xq$Gu5~@*4;55dVxp{7+cxa?YcL-&_X0_N;&-TqGoW-K6jdgk$YFh&`Pbl_+eWb_7ngHetyekpvK{#m->V_Xp$96Xk_?=}SAuxu&Z67ro`^*0q2O1_f`!u{u1AKex4AXQkcRUl%>DmrmQ9n?XdQRDJ9WgMUoY~z7R))=DD1X@Poo9iWY&AK(Z<GoB6NI>tt;TS3B&L6#5$LoaN#0Z_JK1WY&o$3MC-69La}{{AxA1*BhDy9THH6PqQt|n`;#Zs<1%*W#h-c!2-^0{zs~ZuPU0t-d1wNp({t=_V?PdgBhLxbahj*0Q4AsP`z>~g*^L*VnlYI<aBw%V<jEHm6KvWnG;d)jbQSL?@YL2SSZ`SY%@kfk{^ScwB-_0|s3T$AVEHNZU3u2?8H;~c|o8#yjD^{?+y`FF{HJ8}4b++Sh9&d*eXx2KqZLFEFCDtWGMEDZ_fEj)#2*Ox3Ak3A`M;#x8Evj{w^O|z)KI21DbwxZI&4LR@)W$J0?{bPRVcBm+)gs9Bj#il$+5*@cPKu76EFWk@wYap9M6>npKarbwfd2t`5Q}=szv$v<q~<j`{^>OYp|wnJ;I&LM9Hx;4oblS*as|EME%59J!O<G(6PHfx6uCtTD2Dhibpx~$Ka}%k>Nto9gGO;WF(Jz;fAuVhtHbqQ4X7n;88Jj@_8K9xtazZ+n(Ey{E1ChmvbEP)SwEiSA)a#}*54CS6VjHKBjqU;h+@epp<}lUr<|+&IG?Yf>r!Ud%~f)3c(js4A#)TQT56zxKAj)tKVl1+XEJ#nvGN3uao8$bw`kB)E{dkVK^8$vp$OGZ;(U#VQ@3H^d}F@R{;1(mLCv47x)Q1KXmbjv-rOl8Jbuw=4X&G0RJh9qh1}mNzbem<-nWo9gq<TM5o4nb@05-x5qgmk&yMhdrwoMy?_<*~_sdlv>{(^D_`yw@?|Ptke3C>L!(NvG*fo!rG!knT)^_7VD@|M3>e=p&#%=pt(oeAhNfcMDn+pOUfD?$lSz(aKwP-jR!*8nhFtnq*+p_uUg%l}x-^;b;3m6@(2pGL@rHx)fF!VjlZZZ|0LEwb?IkH4D+z*fd4F7N8fc~;YloiTkFKXk!l&Z+YziRKgn5vZv$)Z<ad2~a*6>=`&d+DHTw|XH-Us`<B5?t+neVys>QMFQ#;DVW28YWLfbL26ox3uji@$QjOv4K8hL0-`Zt~_~2&M`5q7ri$+X<=xTxoogBkHQj{_WH}*n^yM|j&v97obFxE<>ER2OgvoZihB9B9q-VS0`|-d@%d#*Nke>0Mm4r)ND#Wp?{+fwg?>!^s;X9pyFu3(?r3ycP^=;1&35IV9|{?~pTzA~ls@~isD~nGrVt20F&!Cj_YWWtRRF`4yH-h|=W<0~KB^$OGrvj~4#wo6DK17WK{pt|9Cn)qEX5^9^lP<q!9U#L>}mrN2<=R`y_dZ?k*Atv&_6%moqCf-Rvo0_k_;Kyq8G7>^vBd&SM5qYs44|e1E~!`ba4pe0|B;P0UY<1QL*nG&UAZ~>6FR@eZ$5h4wgtSoWVJ4Hb4TCD!J?gmqymAz$4}HMw(znyD6IF10rr@JOlj7A^OjHj(?HKJrg86m^DN!t(1+WmB)_7@b4i2lwOc#Tb@b0{k#ykr?Zy)vZ9f|FH?kIDdM_I>>i707yu*fJh)lkag_KOG5La-VrC+mwr@^uf!<odz=H?V>gF1Xt(ixDezcVMOq7wb#iIw@*UFJ3Xi3nMe^h^<L8us5D`xY+(AQXIrH#x-IUJs10rt%lMC_c(-i-@R=rkF3wV_^0n~N9baeIG&M%Z0=3_erceQ~y-aqB}U<<F}Mg}Y|6A@qxlk_2TvX7^evA_84ygr^DW1R?0-l<A=<UZPn^Xkq;RC@PDknRMU|oukQ2W<XE|x`}`2^?WDZ?l`=M4zO1THFk-Qq+8B;MzlRSDZ9h3C>9<peOcBPccR97l>`50{0u-HLk6Cp`v`jg7zQyL2a97>WM=qwUeU9aPM9%;<55r{$+~K71Eb?iXvN*toB$w7vm5x^D@Ttg*Q>@?Tb^dtX}qhS(Zfov?+kAoSRgL6h9BrF;^?G;eWSNa{(w;BNpj1BA3rIHT|`-3C%x46Qj<Dy6XtF-s3k7}Bfwup*e*0W95^%yclocz*za>i=wr}m@+tt#mezr_=2stu)=_(-)AKFn5CPQ&yQWx(4?>^SjJF8`QQ9eCYvJJkR1Ocox!e{WK!|QNC81M_M_X7cXc~i|GA;(ewUU+A2k2SoGzYHUR4d)pUNH#b0F^$hW2tD0;iE!55t-3kneUi#B>@@s)*@P7T-kVa@-{6MEobZ=Ln*Wf^_UZs($6;lF5)y@UbPuPRVyg75tzVNLL$x^@ih!$bq6W^Q0@VoXCo~GDG&7bMoLWAZIp3`aEk1rgH(rhm&W5sFNKQ8Xa1}TgP`od0Fsk67{p5|#i>8JdB;gW{iNhHQ%EUGV&#<t(zUHUP8P{&N}MI{`uzI2MT1>@lIMZGAxzLnevD`8RKbiS*x<!Qd9Uu2%du5FMx#Lk_{blV!|o!CIJhv(&;rx3tU<m~Mw1NA3&-Iddw^*j`!T?`0GIxRmA~&!lsB<?8-CR1Ha?8YjNS;cYj~0=N4!w~W5bF5L8R4!q;4aEQA35YBv3E$lJV3wXtw~La-3EphQZORUu`%y3B*nSJAJPVRIm5M<NZ?rz#JRlQaG})<!G;yfeN^}imU~3s&<9GNnqIGYfi!IacrzHk^hSX1uZzI;6Yt7oXCF4Hb5{dN9O$;VPrc*M@Wk+74B5wl9{_h$mfY?n;XDh{l3NQn$ZbmSs)|}_wv&!>rz*u>Mf>_Aj^h0N}q@ZD*B`x1M3KYyfS9{J+R~VO)h`}^^R<s$?128njTK>4DH#kWd#*porV`hS?lXC&uV=&5dv%TJI8;ewd#d^<DuKRJ9UvaZ9RXPTLSuTpA|4-zcS=Xx+xUfcsB?_KfXXihI?zHq;BaVqSlA$aD@<JchizH@(2vFGYuuZwG^>#Fo7oo1zuX17Do=_L>vIM=7D025phQ8^AhYG`^iII;;0~UpV2Xfb-2`#5EXI~+gtGt?xyj=L`=gwtOU8IbfA481HM7{e9`BEc%4PF?0uL6PmO^U;Yh`hx-=_e+G<x0OgZE<RD#2gQcBn<fz)8Z^Wo6O|K6KHIw$$<p=spnW-`hI30yJMQAy)d!ELq6{j?jcru7E{szeYkCkdYNj1p8DWcO4E7#B0=i3qyhf~5@?np?3TQD^ocReaDzb^0WUVPQs+CQ1}aIkR1S(oL#(5get-w_6Xfj@Ft-B2B{6S`kBap^$u@c{~@V@Ij`KRa$FjJcPqxWugsQBn08=Fh?8%&Ee`L85$)V5yU47=x)AT!g%pCN&sY9A{kY{unuT3?~*8yNz(CPgl@<L9_0ofRg9wC-Y49be`nvt-1R8Yyr(%h?9r<U>n9wzDxg>ueWI@{Q5y{9?bbT$_jtZWSfa8^g`a?78$;ON`hY?E%Z)Iv@MoY;x`X9D1g^!t6x%5j6$tX|lY3{DWP5bXDN+El39Cu(hJI-z>&K9~K~bQTzh)Y!Kw-*ND#b_z*}=qjlo<%f*Ds2*XoK0vxO_{BssmHlV@NPqKanw`gkJXqLG1h)J?kr_BiO-1`JkBU4q-(&ZHghJ(IZcT0?_i>;_N2zr@6bSYuwf>$e2eImjb$6zXd=eqBoBu$j|^FBdG5AI-Y05zZ+Bl+2xmOPf%}VG?YRQJ#Ny4UOzRLNTdd-5~Hh|&zXlJB(j}ME9eMCbJ{*bp+(|6QduI>c1h+PorH3eS`LB`=vePPbbx!-egjM2Rh6C{^BXR<U<|9#M=bVizq8uvoIwokP?x!GLo_-Hczz9NP(6(UpSxlYRRGYVHZcC&3^CmX^)7L$^UWYkn<m!ViO-pVdbWTthjJ_l12sypaBAK^^HQq<j!2H`!RV7`oJkvF`+?*j;6xmJ2t70SF_LoUzjb^Dm(vb%E4D|!!(^?14Rf&-tz=|CS4j>n#f$8QI`SFalYXM*cU??j7)u#5yOgD$r0sV5FoHFATu&i;(C*8aMoTbvNg>@aGbz*oekg>h{zzl5ThS~mWo~8N<u+fR?z)VA;;X0-nb|L0sm`JDryWPF8Qmly&eLhv!O9RD;5z$<YS5@lCmcU$hCam>VcgUM@(P(+T#QPHN@|nethnR-;yRqbm-eU*C(;UV&je=yuI<ukeZhoQKZ5;C0vPmjM+w*;qISm@4E$`e0!(x&g$+T;Hi0G57ZrQ{%HZ~^_k(RoS#DUw=j;~-W-*7miV@^3A30Nys=W%kdjP*0Yz~&#`Y<Z9t98FSZ^=m$lSYxUAC$~rbL1_imlRZw6kY{_yPUv$nSC#BRcpIlo{X_H`zNJL;`7k970EcGXsi0H0c2Puj0TR+=yu%a>Midv_hcOIM{p{Fel2>KK2P&qgPQ5|T+xcQitmXzFF?WXMx8w#FDp^W@2M^~_Q7N+(1PELq}l6cf(qYx?z%h1%mp%B(cRJRk$F*IiJ-6Tl!~dA`0XY|-!qy^OeNHD$v-Gnx{y9Yh(ClvHQ8s%5<u+~6y6xM_6g4W_cFfs$k_#^dRv&1sKU1L5)gixVM4bn@TjSN$EIILF;`8%b)HTYBXy!VxYL?KGjj)<B^30}2a;hF;hbG=j}!*v)F{ZXp=i0QvTuN!cI|vw<<0=N5PYs)y7PV&>F=6&Mg@@(x~*8vO`M>L6B9BxZcx-2YFZkUY)MpM%T)0^me7P2${?<<Mf@~Gp&z>^06HSXazD$~@jw<ePmPEUy(KE{=ajR|?Z4XVm9CCZpJ}7PNPGh0zh2pIece`ar3cv_XWo|2@QZOtyf$p5i8$I38E9h`mR_zqsNdre_&Sy|2T5%ZK^B^SIx$yc>%dG}5%zLj+^7^F>ZEc{uYMuA?Kle5CKcT!%hAs=#_v@q_FN(pbP<Ai+8z2<qi_1M%KZKHG-=av?7Ut+JEZEb;>x9pP_OE}aMVa6l+<q;*+yTWxw}(|+ckrAk<%qxDV4)DE3~GQr<SLB-V*s3e{P-PtckXw4wzUGM!$mgMiMK%6i}Q8sY~kaDW09*Z5rzy>xz-&&Oum+w{b!bM(JmTZDDQ8N5mqHoN}Fh7_bR%)idaPY65VZ5jgG}WP-c_t%^O?4GG%C0I9AjF{L~Slm%&cEV%G$2XxDVCdE;B8cw}OUb*l1bh<YIp}_P_plQmT&%Nx3kUVa$9)Bo*svhFyQ>4{mP{dFKV>}shP+@PGU9)$t5+aclf!HK2%%{>cvHwNpi6Vm-46>&Y@`pMCL<nrk2=@)P+#!ez;_xQ0X%!a#&n}^iJ2g!rjGp%M4a<DzZXuK&+I;r0?3auD0!Q?e$eD_Hvm4@c5OM7uiQZ#X(r;b_V^WIkY-`uP7XI<GM$+j4Zxg?=h$gw5w5<<4Wt6*2vr&;q+6_Yo7m%mm)@3Xxn*BMhK?oz3S8NMj^Ko6NsK5_ADfUidWRfqHDY4bZB>GdGWc%Q@GGB_WEQOx|_jV)z;v&kNlJ4jcL{C7|+flJRjm@)oclq_z?TBo&3L*t!$lqNtX`xe4%LnmzXK#2n(022#-1p&Gkhph=nyI%XWjLJ91%UjSq%*^aou4!Hysq*@Yw+hBniSifXgY9no;s3xT}Fc3B9iE;b44Ov1Gt(OIF}LmoG5yK&w~SnN6t$gf&8QIw%Y{b8iX@QUsRa)l}X%9tYE^8#8q?1=!c(FF-V4njikt+6MWM3PXeAr?kB4yq(0|MH9(l81*HMe44DL1O#ZpL+j5(XWZR~h;LqiHFX+Tki@S4a;Uicw)BC9WBxC^HVf?sAv|MD_b{ua|0TX3qlc@Z;y}B8py@~X59iZJ#zGS1Zz72o#qS5?oU5|ulzSg~6Bt>Jvf>iUYuz0Sieu)xfyaeF95oIuq`6`)5>qD5(<>msv`bYFXj5tMz$g%zt@4_}n$ybkl#VbOR47Zv;g)BR4H3|o;Wbved-~%BjRgN6QIz?A>yjos#=}bbHcwNNz<N$=_Woh50>MiHd9GxAiJ%kj)bJWhMF_qcxzv_wtl-4=!E>dC&9p#$iLm4gP=@i|qoT^5&#c?M9L350)!%TWw+;^oANAx9=#`FZsuVW*1JC-#4SxUdsdo4EBV$aKO(O0Z7iy0durlUGBld?4xr;e~Z67Y}obSqNGvP&rq70EK}bdq#objpK~AyDMhPGn-J4lu)00wzzuX^Ey0lk9|EG<Hxk9WHzK#tzzAF$AJgs6E%Qq_Gj%be#L!`1+5@Djm7rHhi?;=xIfzM{J+SY6v0*C<3dg^4C*=Q6P_PGNDL8lz9#UNpL-1BazW;suDi1k0GEBJ2E_DO8^0rCzui*#ghdNH}W-}2Tzk~3T2G>jin%VxXGKtfGcN4<3rFh(BVLAF5>#)zqZXp3q)z}FhiJGW-L=8J3zW<Gh?qr1SRl>iT=OwCtl>rZXS9?!T6@yF4_NAyAY-NkMzpFXjV_Jn9*IUFclVd^}^QnJnAZQS_uU+<k!Lf<(F_|6V5wd5bP@z`%-Z9-W<;hQo!JLK1PajOW(pK#{wY}0kg0NQ0mA@VOj^pE;^>@(Gr{ryF?TpMY8?HqxE;2?5jn8!9uF<UI3|;-7dWNw)D&O@ZPbBUp^=^s93W43lv$x09sW`^C~?Fry31Qr5<U1tb+Vr?nFnLdNX7^Z}09^zlxR!au^9u+el5Oh^_TOd&<O#M0%PY9A+fzYVnB2D?u0uVQ>tX#+ZpJF^m?)7CZxd{Ez_tz|#9+w1uRl!zFv06W;s16akoM;V1ZR9K8ni8rW+{XO=1mqpjV4#%xF?lj$9*#Gx(eav|w5m{TDmS{=tH!lQpeB#TllVB-*SQdvI;<4#Dax;^YFK4#){1v&>>@}L%vrX4(;c9|7mXvkzES-8v3a}`7WB+wWp&z{QVwFFJ-oQ1+=Q<L@<oETV9QG=_&Cb(<bBQJD7N1W0)l(8>J-D^9=EqAYIUFtp&5zqhZDX%L4l;F*UMBnx}d8WBrj&|1Hp_tKV%xW&B+J`b`ff}eKj8B8!Y{<!mG?LR6m?Ee5M;yEnr3Mk1o}AvbTYpM4iXXM7H!$c@>ESkx53h4(2@<z<<U7cf#U~U;QQ`J;Ivqo&0^PhGXEiJ^UcCL^sQlu}FM)R=HJ4fe7KS@+m^l-fniS*t_m0|;z=^n7*Y&;tYRr6xjI(Ok$I6opjUnjS*Ay>Jyj;h`n6LOIVkQ*H{nBp1I+H9{yb@Mkn1y<CK<rs0>7wk4SHDPDNyUZMzqDNknuYW~0ieJWPk+TmuA4>%2EFiLSZM<-yO(y|JDmN5j>>HzBrnoX5~ER#geY5=0j};J`9xcuYp2GLq<i2zWHgpt*1^Ma&9l{(tsPlkH0yW#TN$+16k1(Kh^W(Xj<04UaPlVDDmKWNrqZYfAP67>GC;=lXdqyM0S9hC1P(kaPvKhkWfyf*q%hs80$s$Dp4ex3u!5XY7EO`%cFrlrYZ+cDbyQ3%@zI+ei&Bl$R%6(^I!wW3ut6Np*u+ahIpIe*Ud1FLy8DE<o8P02aG(?%150|(g?CVY5<!ss;;%ms{%Wfzo{l6hB#aG)b%c3x;aLM<X9gJY>0T_hz{a9YYsI2EPmri$d*g?zf(1|le<g6VZuC7C#7%A%)Tf&cxW`yE-@@RHCqz>|)j#O2^uE+NIt|M5TeQbDcdKIfWWs*PWBGG_FB0U_9gZB0c}sGA)I#F#6rcP8@ZLWPHwRI8ESh)sL7s#NJBqF=l9-V^t75#0@Zv5hZU~x{#HO)U4s$8b1AvF9hFW71VdQN6Um(Byu);_U$}eRP0O4EK6nAllT1%CPo%WL*-^R=@G&{gs%{U!I6H!h}m`VjeTcy!E2+psdGtD!nPn%nc!uh+B(7`<yH-1=VQmzkeQi8o*@ppOS5N2?Hqj4sCF4&Y6V@ueL6_08Hk)Iom!<kFS?XHhXt3po$E;qy%f&L-vm(IiZJ3Q&Cph9oFYshQu#(xf!y2{JLiZp#8jZb;WNwcdB7ny@XmMUs{4bVe(F|MS-c|b-6K4ZBBGubnvxNUsC;Fi}|>#a}%e+MHp1Ypki{-2bIsUmF1MM0^ApJgwwy@C<BOlL{>HXzC%yh~%<$C>TO>;4*(AQNb&VltBE(~5xM;twx-Uo83bt)l_%iI6`BuVtLQp@siCEkrKLMvTwXyL9yHiV2TB1d*)sx*#M=rbx63Xu)L`0z)_6S;`Yo6!ZiV+%!4inZJ%)>W@ORMn|e1p$UzIF}Hi0ZVPneRcN{kiZs`cuZT{oLY@ju`h-<JmT)t(3i9I89lRD&o*t^1M)qoQekpWkGy{M7d1p>c`6bJN#FU54^~pOCX~DRU+{H`nzvUH+HSrUosg{Duiros4l|vedsEY+*_&GDs0ohwjuIQA`IUJ`TQKwW8J(9J_*KicbI1lyU)&O<pAHbLScUD@R219x|SisxMo7hKc&>OFTDtkGFm~_atG_cWZHj>EB()`V<M;qseWAY)>;ghYq(Po_{5NN^hmi$dfX0Ephv|Ny!MNS`;G9Gtyk|&mvOEkd=LBdw7(1j1(g+YUVsqKt^<`_kz{OAtRu%55rkR`iF9zg+M1W_B+{_d0jpxR=f`J-l#4HF=~`~C8bsN7d>QZ^(~rznk?MCnaOYAsZUVoC}5E_K>Y452bELir)Sq-5}_CyxhL=ePB<6kV;=9hP_=m%SY<D`gL{OU@6kk*z|z&BViOt5cX~Fe23Plt0kabg+N9BZxHs?mXd^DkBO`Z=ZyZ_iO&pratEl@W7Hn+?a1}qtd%K*UTC(?_Na#X2EcuNLSAhUfOv$RqRxK5>p1&V+3}cu>z~LoUt^1I6|3bmLPYMkG><B6jrWT^whp@1Cc#Aov6z_c`3ewM7Lt3lch$BDe#MK#^nVJV}@}Xm|*MA|9huWuFmJcprb~iSn4(K8XrPn*kMHhguF#(I~e~|QY(@MS8R^Dxq#s__03NX)sNtC7BpA#6UE$YB@t@-ZZ?^ulJBO8e<)G`_Gbu8J{?!U2L?Iydz}I4nVv3x3=#v=rKA)~1-9NcaYyDjDU8wk^WplGhSw&&yf&@rL37sUWpo>=?himSd)lW`KWJ(bux_H1I*@c6lzXmNr~XFff#myU5ULq9AvRArkoW+>2-F!Ts*9<^0=}T`y4B>4tWur2>Yka10z5ZQS+BNyKzz9`*7Re#v>McEtd)l<_<?QDxkg!crlbv<MUqqpX*YhQtEp#Pv4}08O@0%&=MBV0>zsSZ?ef;Rzoz7;`jbN_MJi#9+-kAV;|4@QRPn4!Q<oxPG#Q^xiTIplNHHAZV-|GNS#a<`=qZgtA=PSVe9I|Y5iP*v@XCts@`gdyOP2-E#nXpiHTB$L#L}N(8URG5uqO8F3X@|1wK0|6W(IA*MU;rRWyoP*J4S9&#oZ>=Lg@;$M5ON*@6V@zgWMM6!(BKX98Rd==i;o;J_rY+Dz^(?)Yc9@P%o`)yLl#!Ub8-4@}%LBFmWPF#_Oz2D-7_oME5D0NjWlQw=e*a*;SfM-BEOLmf<rde*?#>2xS<(#+I8(CT&mzl8jj?M#B5HbBPOO`m-SFLz==j)p~_z(vJQ~){#KHvF7G8X^Pj^!pv#wNn6P$6k|NH0n(?6rDrJ;G8YNXeQoG8l&PR#n{uiiOP%Z@6hU&O|68fVf7ov}F$k!^cE8#bX$cS*aL#q9ILCj;iRks`YiN;?&S`4*LDPhgC4>!Ra6(4>7p0@+IWvV-9}HHIF8HN}ciK4r3UF3_>@$#l!#EXO!uYI<E#Kvo)LK4*Y7@y$8wp^K3uvFr{a(=tLSzVY1pc$tr8~ueqR@AsUE1$R1DvvlTZ5N7=F|wD{XkJpqxH))GF9RW*t6EI+3)xZQsjm?j?ftbSo`y1DvlWgqya%#9nx9C6N`;#@S4uk7$DSb!lyQ9?fxk@wdRLTK8<3p(gbI#$hsA`44B;Hh1EGU$`*-_SPRNh3xhD~3drV~o+ilx&i5(q?%fXxv<3tw^HBHu!4(vGk9u!L;xJ9&Bz9i0AY~d#fV`l+l>)C3Ex4t{^0u@}FdN!3-flBqZsr1apx7}YU#6dUuN@wU=ahX$xuzgoahFk}iJ=Y`auZ%GN^5}X)uMxGKl}|_j=JzTA&D+ON<I|PT^-0OD6e=KfkBc;<bU50l3DPC4FY#(X6{BuR$tu(gWZoC0t-6NLyc)7TEQV>x=n@`3sQ6$(BuHKdus&Au2+;Zs<7!%bdcaWZg+L1<ka;fV*QjgTKE)6f=(=X=wa|nuPe|i$Xhy^=FhdxqK99+Xl$I32@#5ES*2GQiK#Y^h4obXn`xwPF*T~sIDfGHK-=kjShKuvIclQ(B$5W~&+a4<veWE0M>O&-h0G+5Ct@S!qSHNfUWSsiv;<fL*xcch0F`k_aQ|KXuZAO2G+%_O+W>xT%RWXi1<Ozn>an!JSJ4l0%BdRu^2Ql1jF})x1FGM*=K!;<*r2>I$O2`l5N?KCeFsuGtp~c3=1btrqM7B%mdRe^RJ=kskLs2wimm4mZRJRwhgLT}1M2TVylnDL{4^dc$8#}bkXjQ*f}ot13YKS8D8zGSr?CO5a>PO|qWYNhu&6MAC+!vFG^wFjU@42SJMTr)RqFSM%slOUY&tF`HKs2x9zsv}#8Ei^#e$YX6p4tCl}#tk8P)m$c%s13JdQZ20PnYmgO1m!SNqp9kZamFpZQmci~liWXacB>_=rW_mXRip`kkxscbG?ofCywD03#_qFi;kZgra_f1^WWCq)6o%#1f&LXl#h0Z4ZFIUDV>4eRwlK4>N)jV_7lRRP#Q4vCa_%$M%5@d@}tQZd22UBa@+2Pk`$)#ydH68*1*_@vDaPY!tT+<pDI`FX$QLo9r64+=w(jw>}Ocl=E@ryqS8d^R1!HP|TTC^aL&6^O5B;p=0a_9|G!Ky^btsG{grQ(FjdP@Y0blU4(~mib(SJ6rVaqkTZlqr*M)0(<yUw1x(SqHb8_l>_%m($}*msR@luVSica87Rx+QNCpeE2%mBQ&b63E@nM<(h{IDEE#qmLk{Y%78(skOQ1PfxKFC#Oz``X?sGb3(TSNcF3n*kWRTu4?c<92ebw}EO(bfO?tomxD<;nJ<Fvf4UrYbGfSxi0a9xoG_hBf13iC0i>(;2}tZXITlKJ6<QZmB}eVW@utj_jk^_jS!8TX%WFTOk2JN{d5J&as$NsqSU|Ony<oiMJU<mvC4k2L!up45~_vZ-S`=iA<utqJltXRsg&4L5)L6RAf>nU?^~t9kLzdgLr8EoEJ77>4TWuh74;it+zkOL~B@E+-?B{8b?{Azgy49)};|cB`r2EP?@YV(W7!!2S0Ai3Rrpv)aNLJ1JqF<=zSlMWl*`SH7D(rc~%0Jv_zdwjNrf^!o~c53i=KDi7^J+y}s6WLcmm}f}bE;A1JD?<%iLQr;7teM#G>7Fo+s#sa6qFsF}0Bs|Z(aOAq38cO&x=v|85xq|eH*bPcMu=mtTG*eR+UV>KuDwGiV=4Z}krV;_-(gMyLKn}hv<23j@AJOtV_U`kW*HQEp|ho$(@vRD22q!W>?R#{i9qeMC2mNI??p&oWJ-l<`FHA^`nz@rc_hv!9W2a4dljg9;2TL?PQSW}NmHGM9dFWAb3X6x?{(?=cJn0WwpwN|uG-MtF74}#W-G=RFMLu2P;nEVwg+G7rIgVtKdIM63*hssCyb6FkOYcXSpO4r=<eOnt`!Y0Qi1r96Xu=Z<1^W7HmN?rW>-knl2f{EE=9u8#^?^1~Oj2MUH*z_iRDGR)Q9*)DD=&vYvDCF&-+#e|w=-|>slOY=K-<2Ni$`S(Q@={8m9PWy!xXr3D7ORy3`I1Ts2FT6_J&V$CYY4?4c?805Yp55u&6n~W!t1!H(woSSiIzlGUfY2Pqzp`>0&czilQbZ-l7jKD4=NT!F|iw3P*~c!KimsM&;I9B6$_`1H(8R!0vF26N7EwS<fpW3JWEq3SmRmkeTK;wQ7J_%EGEg`NnpxmvIsxI6qy~47`QwOWB^nLkP!O?z(#~q3XKO85w)0AevoZbpr>$%7KV@L-S`L&y)}h|DC-L_F!lc|59@JmM>Z!`s7e6;rptE4^du7x2pi{&=cJZ})>JshIT7H{2l4mPh_MxmDEb+jUWFFl-3qE2lwHrFWh*|#-h4^`d22<aNy8>Yz-EE%e=F8~Q?^Bovh!uSsN6x}*3CcXKXX?HfS>N$su%~ObmX~)#^i2Jq%JKPgb6GR<#9=7x3cLh3Fn8Gl+K9JbZ{QT46XdpEN9g{FLVu&SK!vB$SnAF@%<eQ1oDmxJ1CH5YLh*`u7QbwK>{BzZ{4H{?l!Dv(X5eW@`wiQGE+_r2=<_XOv$AEQL#nFG~4Nqad=FU_<HWbnM|}pz>n>7fXi%7yemFlaIxSN^p9AJ>urj|#OV6HfYO+xLK`-c4Zjhd6ykvoE{+0K^WC8p?7N<iVii@pux&tzrg5d%sZV+SqJ2H!k|0LDlV;_J<KvXaCTfx)&d)sr3I^)3FhE#QR|=`*eju0WY10;mWXNvlF|LA!7CBPlPE|o($0}Tx42*Y%<NW<3GvkgAibPvZHw8Z_QO8a3{!A0~pP4=s5SNlsWOE9=Uga$GT1M1)whT&x=2av`5-K$2RC9!IHBBUey?#~GIsC_1BIok;6s4)$2~FEa1Xecqz3<nfJ<@aA3F70dK_ZiErT>5;ftjqStw@YDMK{1yyY&AB4ZfKH5s#7Wt1wlv3?)i!GZtXztja%5;_<Dz`Vbl@XGXn4la;HVtW!(nBWHMtMIAIA5u3z;DaQgbH=+4f!vlFDy=!|LDvH0##p;{f4g_I;m;gk^Zb<wm=ivSUUPjG7z&j91y(Lt7qXtS8BU*3cR5C_x%x4el_c{620LHMnXvz;JKbqCGxv>+HuKKUy)KA=;AKA52G}gKr_fK_JIJx~7)8xYBwJNF?ubFr`FHom1PH~5As^gw~_(Qc_UCew^xUW68;Y?0}1yF+d7Oyq`6n~>AR}QOyr_by-4Ge~H<;^IQcbo|TF#^dhp<56mf^Kngyio;&r1qp;Oc&V-epQ(abOcyq!H@(#aW(<b0obWE0Z_S+=CP(&^!4mXU@=@GjP3o|J?V$+x9gFYoNBBlNm_h0OY#UtB1n?1UcA01m5W08XvqbSIK*+da04R7@_Bk7cPdcjs+n{5w$Pljh3F%GvJZQ7>q>jqqItszXf4k;2ksLfJZQt*RgpGBT;d&mZtL-#h&L&w=6yh$1Vs^so^<?$zBA3ccZk1h15y}vQX(^Zg*@hP*1=O>t30AP&BKW{0>I!Q798gGjx#Q*42hG@tWl4}(5(<j|Ab+&Q$Z3%=w{kDo&0^8MQ_5y7crCBs}7q_kC1+Agb?jKUjvWXNr7S#^oE8N*7P~??FgJeAs$kzq4k)3qs?FBTlIF<m$A1<Bw1nWI`r8#yx<zynOwSoh6Zprf(Ojo?s%9|wS~h#ylMUh@KN6nvyLA+83BEPhpqt}bq)~(vW)epBS@mQpzLT<rm7-#jxfU_r)LFJSzK{_%7lBG%@t2=P#nf|w9}|UxG69>cPhFo&~tY^XuhCCdeRK~qDVMwvVVK<@;vR;0}h7Jw!XG;sngo?+any<V2`A92>Y=Iz~;-zIS}59bOs**{0dS3tCPTJA$(&c2;|GC0O@`>N1CMnYrHt{<%K$V9PguOSVI6?NiHABVk8F0Lphc>UE1DH|4(pHkj~^QIVE~Yq|$TVkWwpM&%NW}q@Q|%IvTseSwySo-HBdh1I4|nIC+D)51k6B9J9M!crzGq)RInPFN)?Gd=MOINuLC#D$@U7gguTZXifmY>}H^p^kxD_I0^VBXe4v@-!IPRAz4Kb8$xSXWXL2aij4!~YCtLD|0DYWz&*B{oQeOK{$FzY|C9&A{A9)Z;F{VLAkyTY#ow<)J5e|wEWSsYIP`N|T>_;1FiL&lJ|SjEW2WfoXwy3))6|-!qiivg6H6C<cDCujfV$WqRdH-Tj$_HV!9duo5QdoO!ei`Djuijn(+NhxHxBe2P$SS1zk$S9VnD2U&T?~bBf~gQ#*t#Y3KN$^ORdskLf!~LQ0sdR(9I0_AvM!gK>Qr#Q!|-%f9I4cbXv^sdIkEMT6%QqbuZkhN<cD5B6qOHo;3l`FJ+4tS;YXrRHZgWA4L(d91!|^p!Q6m2){W|nTrBj1exI)<yJ<G&krz>-Y~9Ff!7oZ3;7byg<u$ZEaQ4PrSo!92`gA%36pb%7sn4oK@#jii$eA`_@S6tFE<lqQ6~rXYIK0f=TC`cIH_Y0<h^YJY2XOlwLtBw@O(S0A%^L^PCL}3WMvekcfL?6HH4m(blL^*Y;D5BXQ#N6@Gw91gL*GdwaJ`@YGNwNiqj6e^#+=URf`}y1Y(L;z2|R@Ocr75{FOUS0?LY!6IVc3M#Cnzb|VU9QhvNBEgaFwco3x-3T9wvfpk=%O7?mma}?Xwroar_n8A%nW4|Kga8IdCg;)c}s@Gh?%Kk~~5sE84XJ17GHBitYQ>tTEf68l09G648v7YIG_oAL>%)PkygJr=$A@`YtIf+M-K3GqdsY^jd?v8!m;kx1QE17zX#l6!c5Kdu=hMDiUt*m<acQ}MvHtSqkM)G|w9Okiq>yYZM#=~h6d_%(McQ(Prr8k6h0PJwbw%&q_3WVpdAq2u|2#Q|xODZc-0G(i^v7WZkO~i-bFrwhi2A^WSb0VF%62xh?V3m}YTEew{yWOzc>1Z|*O&+>nEKnVZUC6e60&wcVQvepP;aA+sXSg<c@|+lVR%bJ3DE3z6rU>$KZ0pvtt>R>nD(#NHxZ-vwWzV;nv!No|>!@S;53c-9;o-)%!45ycws3CaWB&XUlHAw9dO-OJSBE-`2K0@%l0`7raI6SrNCrKD?Qh}WqAI;RLgs**r?Mwclq(Zsrk#p`jlK=U={D47Oyj7%ux9`(38bC127mfWBgc;NHk<;jrrj#faVi<7<#DajO(FV20zAPN(!EDRe}8B+u<%i}@3_~osKvEUv5Y$zU~#^$@@`^VJ=IU+J<Q-s)uDVg17%y0iutFM(D(ide?x_%t?NSq5_*CZJQCOkQymLLg8nBtn0rZuy2kh@6d#x*mcQaJyz30uCm2HB{PV&qE!^CSkGknNOxZ+-&l<Mw0$;_UHN35SRO2x1!iBL|W|iPYxSN45VtUNl@Z019MsN82z1|lpfBzM7h77lESjFqD9?sG;pa2%NY1sr-+l3YMXj=5sAafzO)N%|hp6z(c5Hy+HV*C8&y9y3z%&`RrvUWdep@GAN@uaD$7AUYX4>o|x7#sxL$#w%4QTPcjv29@U%&kVPHWlSZcoERP?aekI$xqiBY5$0<;|}h7qiy)WfJVJ8%}58qU>hl-Wd3_<j!9vGjf!(+56>UqJkXBwVI&2VU_IA#W?a(*?aDwqJg<6~j3YptYvH?a@(QFzeoX1_zSySiA#57B#jyMs%3hVcv6$%!9t(`7o;UHj&jJ|E9#jgMSiNHylvePXph@694)c)yG(<qO9#}4h%d;=&(fadJF7kaSb^^@sr9lYL&I0VB!c@pfn8h*ij^M|`?=9v29a9dUH)gB*+l$x6(*V*=i?%VPazz}XwqtQ!RlT{A+)g;^pX5$FHhd+<mvFp7HV1NLed1Y~Gk7Rc6VY};aJw&D^&w4YIO`t4{Y`sHM`7N_F#{BFl;7%3k%CF*>YS;%t^V6&wyDab$nl9mjD8|k(rTt&4IgS2_`1GsNM#_0@-TO~&Y_7sc>`vm>i>#@IMX&l!3c%S(FrvVKWtQmUQI`#LN`~QAM2}-VsVx6s*)gNIPt5wS{j%3#*$wl$VH(JQ<WTN<j>n-uzb4^NczrkLrPci>z!a=P*mnnV$N*#eHZ7gg;%4Vx=0YMDK5M<JR{$Xb)L+;n0-1=&LEE&MN?XkCsEK)k9W_|3a6sW*G9Pv>&P1pqxUaDaFtyD$N4%(3+S-MYxOM8Nbj+oV#GY)^+i-OPv9i*RQ@cBy-<N4Xe#{9#}n5K)w#BhBsa8z9g>P2Z(2yBoMDgZ{po|t=Vm_40Ta%U0P67Kp)lbppeA)G`^`?#w-P7t$_)4bIc60s1b&G$w-)?N21+7;V!q+5UG9pWuM(M8fy%k`u9&}1YR1Z7u!!PeHnNzk*7waKNsipjo<rNu&Tp=Rg_u|HSrvRB<c=VPBRY1GVJ}#!iiSh}$);JXqj?QP=#1{{lA498Fb+%MYp)))AreSZ3yf;w)2qGsY;ANMz(}l^ei?pA_70YndV1FOqKQ<v5a?*-uN2=J7cX#3Ab11i4Nr{WoJpmKs2;JSz|VvQQ`8%Ts<Ka_Vrt1Iu2SAYILuG#-CaPp5Mk~}PWMw%ouGy+EFf~~O8psUmep}uK>o)vPG2Xn6Lq!yndpkdp<<QW(vScO%~fz_U{=16{-{i-@A+dbgbfyYoIAzCEe6h?S;akKfJ0L|Z-!lo1~YgC=UUMVt-@D6d5)ZY7{Mch(%3gbzMz*VLfe0<aWe@tS<PWrsIeA=J+VIOqQ3SuZDr?1o^U&AnMmbq(a@H(5Z}><kw0|SP(uq~r&b=1Xc>fFmuZeDGYGB^m(G@(!&x^HkTsL6#YOh8udQB;5B*LmI!2%@A;O5w0hC5=U(Fh$p#U(z0?bc+Qp+8}b{Pq~)71JT?M+}%AX3QuJqrhFfrE^p$fM2Zy495)h9fNDf-c0G0kcz5Ie2c?Pql%TGi<KxRbpt);llwNp*MrQ4|J2KkNg#J9lIn_!35+(&4os@N1GrX%&0|$91zpJ4Svi0ODT=<B8fo&<ZR11meUG}wV=zqi)stFu?l8iP+xjv9CL2ELG_SZd<Cga^kR|7s0~uB+7Y^`Wbg+(qvo=t$1;~z3``!oqCBxdf%u+VM9%3uiKT1EhHf3QfpoZB)nyT&Sw0<<sYW)j!@M2$3Z*2jwh*c?GZ$0hQ-ZCl3CR3HEL5nnIWM0UKkRlfF)}ekTPs+#F|eqFMAq%k0`-{(um%uZr6U`X=e#Q6T?5l%#%zS4rVi!Hl|R+ehRn+sprx~RV+h_i9OmG1S4jI`;qnIW(-zH`YL)OgSM<5xgR4{$_BA=}m8)sEaBWm$-@7(P2h=7lSVPnCIUX!IBY4JzA}}7J0eWYi69`Nj@@!-Y>P{=9%9<XTV`qRgAHdqpWBhp)L;{qeGR^E1!6Sue#E-HkuBGd@><2ju8hir_7FmAa1{QDwEF<n~AiX^Z1~^FM+=E?>b29VZZkjADY=G`1Vf}8Z0jj{Zp{%E?2#%oNY8_FLc{wh(X#b9StAG-%9Q~Q`wC0F8@n4&Sr7MprN?gL_9ja|&)MOGlZye;2$xAP{h``%ZC7zc0!r5S>ju&z=k~mK}%=UoWXvl;v-<*#K@TjD?em<J7cu1a{5RhLa%buvjwa?DyRpOgws`#3HEI!pV@Vt9fbMG7kY#3xH44lA9D{8Wu8@c_$Q~ZuP?1nswFyxWhREaDqVhO2$Je*j}#E_0P((gTZnEPu8!{vmaHsgRN+7+>x!lNAeH>PagB5JaoT<HoS!salLs<3}X#qw|2%2<uw!lvp|Yq@p<=;`qb3w(FrFqP6_lP?M>)0y84mt*+89dI^(96@S@5jir=E1*{>0bh=_Zpo3|oLED-p-BYd)2jeL_o>;q;j&5}`Q$nlNMOF9?+^t9(iTqP`fxNeEp~5ZrgAXIhs2s$9}(%?IYnH^cQ>)2eFZ)Y3KdD|lI2gPC!vklhzX-fum?o`C?|-BBa<`{h>=-w9Mud}LTzD<Rg3}o8RRNQID{z+RBjdj3TD|DC~YI*3!~&TACp?+UIgcjRJ|6Qvld5Gp6^Y?7Rx#W%Rr}s&G;8S&*uDkH0asM?jNoL(m;9cl+*gOx^-J&+y%YTc{t9XTsxd)nHfHya&1L>TA(_!88CbCJ<wgrAvYEVZ}FLyca;XZGgLV*&|R|*5br<{G|0GyCHe+T+FO651X{qNCDN3UL#kpS{vTZ)Ksd?-Fb%H4qG{uX-vdtyCB#?%NpZ~Ua#TRr4?n9Vj$z}MH4Y>=7zN$KyC>HdTqGpI%b)4PifUDaFr~eIAmPg&TRC=%?4tz@Kt?k-f_IkfCq~Pbjajy9heUWrEFFw^L?}Js=^kD7?U;kq9l@oJD9nGf1QQUPNB8(0L#1OfIVrqFkbB;-D%KXRtfUq%9q7mx!DhoA%;DgYm6xwpqhVVrAi2S0E-HFNN_YuvfeX;O$T~6^s!K3H*yp-0;gxKe9Q)WfRw0KqJ^!}Rt3g=juRDHUv%xJO#8b$t^aULNhdkcZ3S~#e{Ct%M->2s&6dBIaufU6J_;m!J0|zO&h~wkO(*wXxnO5&)54~b64A-S$uMCukt~}3Xeeis;a2zq^g{oQu&Q)~@&w)Fxwm{md&q^~#LTC}L`Q|38d{ehmn{kRX#$SO3`;;gCcjPNGv=kSmb^Huc#jdMN7q402drK<9AYF|F*XY4D;x)g;<`Kb`tf<0cI;!KiPKVEyzrAx&U5CYHnKGwNEIt}T4Yw(+nnV9H$xdk~Ad_Nrt;%ZK%m=2o+7<ygJ3w4&uwe+ltFkF@ga*2s=JA}e>fWl5LK(M94(S%1OoBzM^2m#BN5F<gO`zzO6p6HlT{@vMmucIV{)LZPbb;zi<?4&!gk7mdpOw;u3!o`lLdfLfSQsJyMm)>&hSqqI0G7x9qj&dgDHBPVawXFAHR$>Yhs+liB6TsOhfBeE!{j+N%|AjC%04@k^e6gv+$?iLw0vGZ>>h-WmK3jDto<-L-ZV;tb>bmkpALB`RS_Q8uM2j-`T>B1<7BJt08GeU6ZQj0pOYW+$}<d(wB*^>N8$oQt5jQ4k_<NX0}Tu!Ot)Omws+5NILaOi`~TjVe)fhU8liCqTu-^gZT;<`A0mdNuSEiu4Z|CV)OOwKleixX1=3PDiNccPHlf2oe&Ng-+tP=}g%Hk*_s#023%m#k&3cqszH#N783zIkV?BB_BauthXah48cF<h>4h3NZVr=^Uy$5QPgzO*klgVmBf-q<|_IL||x4=DX_5%gaWxv`ffYFE6`)O3CG0h&X6}dQe2)TjE3?et_2}L6i?(CdTr3BQL8tC;mV0w%BJQ(u-t`Pk*i?o%d7IPrURX(IF1L|^Yqj3>I3ba$8M$69jL9<sfI{y>>`caof*FIKAlzIBZ(4me-#!kCn_14!jN!@YYtbk%(MHD)S{v)8JDO2noWp{y9cEq7Mu$wB1=+|Mr&CEfp2XLXm${8M+!Ok~{3{LwI^Q9Tzbw(85VZ%^wY~WVE9O(vI3R|zdxv;~!XiPFL?Og-#y+=JxLGeWt|IOjWGn5~J=YW}MlYd5{FP>g$(U>QOA3UVH)an>u?OmKk49*Ff-CtzE^@f6w3`zgo%NW9hj6`e{!44LQN)s800Byulz=1vN#jx#KxDguR>xMnF;J)u}>M%7`S)|daLKkif&-BSkKZ#8%am;{tkMlI8S%}VWo(y`F{mxxwR0gx2A#>qA+qvEE{H=`X9<I59Q#nSwVV<da2dRfu<lyS=)+gluArB<?NA<J>zz%PFj*ft2NLre{CKrdEeD5ojo=FuCd44Q}&SJ=ysYh*B%SPvqYDWQrq@#dA_+bhheLNSZ;F+bMxnZmMn8$?7K)u{Lnttrd6q=LgolL320@8fAUPsJd2g`rrA@qo)MEws?0UoW52k6bvE$-gr+$c5>CSpcLMeB=C;iQ-3^cZOU|G1b%&FqZDMJ$<OsL!~<_sDW7xQjEU=8{RUSEZOwB804OIj-QW-#NLUzb4QrIFoPrAbU|Khhv)oU^}w{0k0Owv?zU>y}c>{a);+(1W@`;><TLP)j1zl5DkMdD;|=Eu#jjM%;7V!0^R|lOh59uI~}d<#7><`VPQgRqqn(R!9TIB2YyrNq!2iJIo48*&ih70o)&@VDhn@Lk71o8IGf3`r%byD3=b7;phE(<TnqK7Bn}z&n;Y~ycR650->?!K2^2zj97jVURd1{!7s-xaFZ+WYA@s_1zm1knC}n#0TKrW6K&<mFT%R+_lRhBnuPwj*qqdcrB67z&q493g(=D9G^)z_xl{c6U8%-yz;{+TaHGE275<%I9|70||g5aE)E~4!`W}_PYq*g<75+_#&in*k8q***}Oh@2Su5d9bAEc$_-MXP3oY2j3^Gz59xbV*tK7mmPu_-0Srs2ZDd-nJOZmVtezI|*<rcUaYmF{(|w;sX>5s{;T<{5)<iC#I>PokSEh;v$^bnV6Be@w>hu<~gB1FuR*C1aMCtg;fF65bK`6|8pYl%+5NS}dV0(O5`do`x7;_7j`_fJ6)HXwZe8YX9Xft~up_bHhF!a*ddrR;}UqnY6fQjvaBGR31(zd($v*F+#X?>pQmwQ(%qsl8IW-TkM<V1#Y1;i-AW6EkX%_v}}eM&Yd=aZfW6$7L01|b0csABrRvL&(676lU#Q);x1Q=#g(r@@6SfrjBfO8IK2z<)Nx@X!=f(^f}DP%)uKS*kT!#gS`OS6<1{Ev&yueaMfR4gLx42NhA|5q&(k+C&3#yFB2=b$oMVTz75E^yxRUMgI5cFt#9>^@Ol&pOt*zIVRL{X)2MTN7?>1G+wV*~4i3z>OkW_W-+3W-{=<^-tPx`m;B9iDPo}but5xhaSL|guVkPD3G)X7%zf;WF#u~g9HQwrI)G2n#swW_j%1aoE>#BG(5DoAJ2iGm7(lau7nljI08=uhA1KakPrS2tXXu9)Nkod&06)DZ7Ecvdvy{9~XUWaZtZ)#`mtkx|oc#jmCM<$PeT=W?~1w)CMpPmhHkp=4?kC}V4Zt0k89MmAr@lvG8K$Hl=9U;GFO0NuEwz&XS&xQxVB%p^hFW;8zMopDtQ@K2tep|X1049@7ktgDWYF_Y@w+sz4s64{5Pns`*eeO)_#j1k$c69?MuDe4qOgc)pE$SIklWm=BJ4tOXXS#)KUE~m<ZC>3dd!L974RAxv9^y=o+P)mTYa&_Xt@e;MPQ>e?f9Mi-u&f)7X?$mLP-g?p2Cf}WN!n3XejR^^;)LRD{lPZTW^lM-qvPA7skXi+vcJd>tOhW&<5sM#Oe9~czNVIO)RdfY~EbP!k=2#a;;mgLusT9NvFIm->iOh$)y|LXZhLL9*6oH0`*!Ahtr$`2{0-fb5FLn&}U51?^<N-zDDr^#irW~wL*n9%_P+pqnxW<TjJK3mb^znNhNbMT8iG>QC;4%){Km75jyua6hI;Bg!1$4xzARE~8iB3YKY(9zWbgsZ0{UX!kgsuJCr2tkTVv+FN=zaIXt8kqYEtF5k@J^a0jE$Q@Z^$v~6<Vht#oL{c)@l$34lOmw2L1M60qhAN0RN0Kx<^j>xbA1Z*5f8;MgJ1QyXofe2H$S6i4Pp+RfpGkrVH?&KhTPz6diJ;gB|Dr{Q-G5O?cQ$+q=jVp;G2TB^LQg3z6hv%nMTon%m3a6_SK=$;U@(1z{%3)W?T_Z0o$vG@gn`Q<0%=W3okzEdbuqUqlDbZI68Rp=%$w0_(H&aj_j66u@9lIX76sB!VA?^)rZ*J_#B??RoC4RtkT=o2Xub+v|dej9e8w0F$&`cCR87ImF=2Se-TqR&vsDjCE&rcgkH2-u;9(=%K;X#i#?G?N{^F7#)fJ^CukeeNC>pA`M%duhT;tJHFjwOt73)2Ml8&2_@3a2r(Z5C;qf@j>i$47B}*S0H!Q#l<?uzy5ucANGC)!*1sYV)+m*ZAOT^5bB_Dau%pQKg@t79c1?1HY}J^MKK)gTWCe2iJFkHzuZcxjvZwKDVjkR_&BZM)-IDRIn|vx@+{T&4LEuHF$vd+&dDZRc8YBA>gxDlm%NqzHSbCuuk9i-E&qav|lw&;&<fY&dlbKu-8h-<b@{XfT2nTcDE2^b2Tztg%a0^hxiF!2K3pv2XNo@jiH}b(;`*n^ddH`$++%v9{m>!q?Z~9RGO67&jW;Uk6kXfZWCOP{B_&~jYwzgmz_rhhjfCUoDRUGgvj0F4!R9^Pff7a|S@tO~-mWLpdYj`pH?zNTeNdUpM4$%Ago2;HEel?;X+StNt6fsgH0-h9Ly4Hf>{8ax&4J?S)#X~cH`u9znOe`BPtKNOuOY|{BUEsPE*qv;y{!uVX#IzK?J%_y(c=rMrYp#rZir`MSNVc*49s*OVG;V6G=xP~3JKdU$myq%2Ds3pOCWn(RhE-nb@xDP=K_6^$C6tHij&h0TIJY9++cGifWtv}5H+kv&i7Uz-L1*P6n+;H=)i6B;og>D!Au#Pvn0H`H_zBapElCNZ@mj>1iw@D6XS#_PuO3#k<Gvn~qRfVBDWW<ANaS_~Gp$6<&@(6?u%%>Ei#>qdxjRLpEHiv#0Bwj_WUUfhk!zFRROG{6kQ5n#SlOAZ`7Vsy%xy2{QHtvs0x7UtTOl7Ju6X89z{s`*&qr+Ak7SeU!`Qr4g}Wp7qw_e5+TFrG)>)_P<oOn4?J5;Nn)Rx?uo_W`PVHYiHztyBq$A|V4gj^)Jx;V=5^u8ul$q{tFp`t>HgGPm@6FgZD<Ln|)RZ+hkZg&gvs(IUljP&3czX%awPx53N)={6W)|L8ZHEcqk1Y>v<lQk%f8`%>tBYS;KV|0jGcW^rgt7XNh1f?Z5b>v;9QR}1IZUjw$x1UkR8Z#KRpQ(SjJw_FEJ7|?jqWX>Ap1nEFFd@>v?DxEklZ7G;q=8C91q(p6y-z=GzTu@{1DgIKVmLzm?~oed<NoZP>tkGG*r9<j%=Ox?{20|0Z<ssHAXpLNy~;9ppkG_A&6sPE+=WjlQyO8cwhujBHu(rB2#RC?k8XH1rQ>rFoA&FSz3iVN8aW%dWOh3vGJ}l3e$ZJ@L<EZI?Tux5AW2#I;-&DT2HaS0)bq6BLdW#=V{jPy=lm+Ah)Vw-|(Ho(VrG2p4K0Wzn4bqJzbNk^+RB`3~8Q$Juvr_-}Y-?ujwL~n;uAC<9sh;baq27YwmxB>Gd)@v8zd?QZcw*v)oD0rfV=$D?aY7ZtH|lkYy^Y?aDRBC-TX~17d!y2a5+=dvkaKqdGA(1k3^PvZA~)MP;dl6dRT|Ysha;E?zN+(Q&LpJ%)zs6D18bikN6dCbqL{wqn8uF>Vs0H4+Iywo@XAbq2eo?Ge_x(cd^kkmYUtz94^<%@N4CB^gPYBdaflU98y!Gi!FaShPO`GNxWUl%%EbAo1jWvxxWxyRTc`Uz-XVNogFP`=`SrvUXi4_GkpwI=zv@gQPd^{dj2mnG1r-he<!x*mpq33nd^*mA+?du|$;zV=lyw5xmW3daV+>rs6W~jRa_vl*9FoR9x0}R4W#RSwH88VjzvT9!6WEt{cXSR4*VIZ9Nvu_gCs-F~a-h<FULFjyzA#0T@a2<FNpoSlNpECLq3RGIH>vx%r;*gRNivk|oM=5dC}GexJzf9JsEa3GSTxqpo1%R5!*QKb0wzIc*F$WxB)fKM+jz^_gvFUWFf6_*TP?hjNG<f2wP@>Vv+POhHZ#XM?o-4?rB6EM=MhO}^9o^LA<5nGxlJO&-yr0wJB?0`XNMzPHByv(|<6Ooxy)D3@8}k6ML43RQ#I>96t?o6o-?kqVbX{aT<hla<v@&M|K$jFp#l02ltkcd{9uE%${uPG`o7gx3nQ@|{lRR>T3Kqcht-e5f(in&_?t>3Pl<$}<Qz)3u^?EXI-Dl<1Af)-w2uYVys}i?3`v0DR21Jk)!oK5lZU>Y8^_+UZRaFT-OkH2mQ4rw;jnDjq=wOgmi8bmX>;p2u1MOe;<d=4B;;W-L=PHc{ga4gE)7W-@X!0o^@xopv2ES`KgtDH^e|Xx`D^!`C(e@8UR8Ip3?5gvw>5daR2#tOQkCQ}Z;b7CMdmbA;bJFxChXcR0Jp<(0g<Uk#vr#IBqJ1wC)=DJ7`drsdC{;p|%BbG(_vyJ|?KEMH!_^WDPh8@Ik8Z8fg4-ssP6K1_}+iTDw2-!&=4PR&<GQ74T}Xq1|nTMIG5y12E(O4g!Qx$_UCK;Qs6+cAOF5+piW7{(n*_fld?5>*3HQO-X!@MGIJK<|CS2}Ugf=1C0cyT5M^CFM3=<ooYalc)6VF%3e@mAgUJ#H!%^Ph~Dub;a9FLHnzAK-l(jRo;M%=SOarhUeE8Xdhi`XuJget)5>q9h_gRcIJ`Z8xqmS5Gvg-+ZQf!AL@)#EKc&S6V=7jv0ZN0tnGcLGTO??#zY}oC7nm$Y3gWF$=@v(&M3m@xPBlHN3ln|BP((wZrjQKtk?j#uqIiW`qU*sl&jDyFZN2`0zbRDH9ql%AuTMIbUzmKEzt@pPtA-XLF@xNa;#F~caH-ROY1=oS1_T(0^N{(G2Ce}*>F?P*>Gbc8G5UVyj=s!H;@TF?x<lYi9vNhtkDR}um&}}uj#<&H_~{4($Hyxz8g+Mi%>rJjV4s!yBMlK_Z|LKXk^=W9oBMWAG&Fa(nZhlxj|`EtyD>oUe~d~o(`h#)g^Da(av6yMa)R3S&+_Q_B0(KBTPabJb$5Z++PWfr&Hv1nV;;^NstyTq$34}jiFlS@Ta1D$KvNCVF4$~omXQpgdYrjrGo@L9M4W(UrH=gWP2!q&a?`2Vp!E=q$n3L;Ovc8JDx$iM=$|9kx1s*@6L}g#gA-m1pf5nc(QnrR^g6VChwkJkTee8Lq0q4dSO}U(jA^5vara1Do_0<zfl00)X;wx=1;)nvE5+`b5@UhiWW}l@-Z%ei3@p^M>0Likn*bt0g~cGof8K7#bE613(;qaMRuDQD;4R#30n!>w1<rD*9qegc2yCpWGzBQ<uN|=0Yp(juF-(3o-Yl^_d}#PyTBiT^)UjrAa3(TV|%v1Hw`^jx^lJl>DNJhp-E^}M3CFMK9~7_9ra<9M4r?I6C=Bk6xIUy*T*hTk${Td*uof6BQqN}A6ecyU`^sM8DP?bixPud0{*)bj)*x#lrYt-jRs3zhfSr~?A2r&n+II=&N`1WytIKLmBYdn4B0TSZshr=&Vr`=-a<`W=WW~uGb>J+^>H9n&=bz*7I%EvX|50ki_#`u-}akEVP6;3*<Oi5Vh$<0<2+x)#Mz6h)~N50A&@IvS;#mz6lLe*>X!unchG2AlIrqdDFf~u8|^Ftb5j6iF)|2nZ&Gr=fPGF(I1!@he590ylBvAUwx7LcWjz+5D;4ufL+uqhyCVtS%7-2kKV!FTO5DN)pu>&YQA<2VJ>VpKVE6+SOtD4Nh6DYIgD~saQYEY|pB-F8B{+@41LT;v>>~2csH#<ar8fJQAp)ysj0_3Gh$03E`|~@sgclMS%GC{(X%m^ga^-*3hv(Xot6#4%Ok@K%{3rQ<b{LBl1A*JyG}pfsUsmLsKl0(?s5VL<15)A>K4hqaqDf4#g+xma&{4vdkFmkif-@W{YOL9r{jbLmh4b{yI2?qnE2!W|D!^4WUV;i-+K2Y;n%Y4Im!|V9HO8G2IIWF96_PbW<QAdDb2|>YutU|Ozzhb=t28Y7C<DGIrEu9L_l#86^zWyge9#8al(M4duS@&v1+Hi!fq~nY5nLMAoo+&v0-;BqLmWaBq(I@DtE21EKFHc>jjo~RgBZ;S!*e1X6QrN!BlJ47>#M9JWm4!<GJ2JMEBMNRcm&7c+oe2!4yg}wlwXP6gE%c#0F@*tilO;ChxN<_ef;0Lcp$?aC7ly^ALNRiI%LZxby6AQLp~WM!6_zVs*9QuLKVxnm^*DJfNz{1P#Gi)gtO}1uMmqNivv`x=N5(>)Fp3{V*@PDk8ne8%<)&F#qln~lXr~}JC#t!kOt^b(S64GYF^u2dH{8TvNSzxfkcg{xdrqqCb}sv(G|?XcqVibFCI@c1CTtJ$lN?S1Ldy6^p(wPDKMCVZi)emPC5a;Bo$W)RPr|$W}_J!y=sM?(%0kmQ2Q4(g{PYe!NkU2h$43B!R&_n|8k4`bumE2M}aBiV6+KmI^elv<@@ucN1GdfvhS((3ZBq%)UWd6BYL7RDpp0#i>m6{gzZJqZ_oaKYcOK9meH(|j&uo2d&jSlHLFlD8SrL8p;zg<<*4xz6NPRjkx_s}L+4^5uEF!W4kHSm_-onLp9qWtdR+gBG9Q)Ck75Wfizf%z*mLFaD7EXhDto?H+XS<cFrZ2;tqCh8LuW-(whsm$tg4#@^m9Gv&q{Lu&@&RjfMuh9v}Ov{L40lAbBNZ#w|z&l9W2WDDUN1jnAVS5cY77wa~>$OTK{61$b&(BDu8oj_Nd9+VrcKD^s9<c*usX!3|TuFNTmAG(v>U^Q6chEKN>Y;spaH4m>buDs0is8W-zfzwz=*o1FHXxBQ$)E<N1%%vk7zOdY%!xMQCG33kqUyO#JMDW+k5aq*)~SDhJ&B#$?J;3vC58({U(woff_A8<dqgRKcF1RS{yJ#gG0uWhpHtB1E>Xk%1{<hB@KNP0x+ID`D%bazViy0_5I<_Ydy*4|N7HaG@e;cuwTuwaCam6j0wG9OW2-n-Ybmr=_fFB0~Ul-{pHqElqmL=BS<fv_^kWn>Lz_PJ{R4m9^F;4RUPtOCeDnTkk0y>qJQMH)E>=bF`gh-!igOE``b-d;Sk)<B7#nYTVJd9<aOSqaVZTMEO2)qZtfSDTQiwgqV|5ww-G;DxtO0Kn09he0sF=k090qAGy|(xr@T5@h7dI^cx8&&Wfe;8CX<<LiWIf<+<Bsj@1KvLd=D*x9j{qQsL8g&qqTkduP23oyT#8RDlN$>$Fz?{mVGx5RS<NJPb8?M%4OyEADB;=I8g;OL}r?RCn<m=zlq;?rAiVvz-XrmrpK8JReDP(JHQ0dHm!O%ht}qwt8@*`9o5KctO>z%Q2c;GT$$M7=tetp2XUK!bHXbo{NZvf!IJnONrzI)(`!R)cK%7R!yVGGLGl(rNEoXi~v{Wuc%5yWRi9{8e%VDMIOtV%@mP!$K8XhDc*FZqT?^NvGiz#kZFU*YFtTvLhX`ZxVs4JFQny0@E$9voX$F4(;C_k?xV@D+ING|9U^E>rm}KPw-F|c1E{3B%7kv6J~v45a`T;e4cnrQX4?VR6;P&&Boz<TWv%})q_cMibo!N%kdkLUPWBu)D*7P*ViwUENRWYu#ww#Vgnao;ZANvHo+G)pL@mus46y=wp$H#M(2$7Q0AHEl3NN_AkNoH>#4}Of#_R{)KCM|8V~X`2&|mG*uTG<VEnY`bt6+C728En^80sr#bCIQ$y}8m`CPD%p3@X7DUWyAYAn^gw0nq{2%Hz==&?Lt%!IV_0)mr&$k*kXOFSXcSPv$zkuf1}jcsjcKaf1N-KmV#LldCSL{PyoI_HVz#FwH-9{h!wA^7HBy3SFTrE0*E0(bENR5z9xaY+`^EL@=dn9}ZJCkL)g+>L1TKL!<hEw=G*3VXIUq(Esnc?&m{Gxm3w$wx}mKxY<#Mn!NKCgoL8f61L86Zf|{Z(lN!JtpD!CZgKzHj%2^ZoL`@c_7?C`OD+8l1guBiKO+Fo9nTDfr`S7c;?g%QCus^8+Y*UA;8>@2hpt*17zuD>aCl-I4;-8qfc>8w3`)r0;laa4id!xGMHp7#5JQ%+sJp=8gtsV#u$i(chFIS5TCC6lcA+}-vnit-^dYku8W|E_fLBaF9Vp?#=xjy_3F?N03QS<!46cF<WQGQd6%DvL!UZQxupq?;6l^p)6B&3g!;N4A8Q=y<yh$t@8s%4umH%pg>R9lcl4_Rj(`iF1rAZ`9hd>+ZVwCbkP_2{{5?l9(oR$(2mepxhqOzQ*TBUju$!hbrY~Cul05Ng@@KyUvE5U8sFanW&Q7@*`ew{xto_J1gwYVwo`)B(Zga#{TY&IPnn>QYr4;`G%2bZ#LRJy4e*JDOoR>?Lzt<59Ty)L+4&KAq3XU8IPPU)o1*}nKSUW2EdwO0G~o7yPv_9@S#a>7p;HO@44LusbtG@Pb>YhL}#KL(uN6;iwcgq4cvN7Y#j{2Z4@XuX?^Mux@oJ3Kpzz2nT_e70+9t<gbQr`ay{`)|MYv$tPbj+fGi%9nnxl&93>-}jFT<&tECXS8ti(Qe!<{FPQ?*ljsqGEbT1{8XB;89e1T&P=Bh1{(1JRU%SjXO#|*GAdCd<B9fl$`K<Pgtxm>YYI^$7WjZ48Hon1q9~KV+(lk%F<&tk>_9m5@XyC3{an+^2s`T2#P;LOcbG=xCY^OBwZZ~pW!H3DVa|<;7n7XHT=SfAvSt6+B*QdVoU;lwagWQ5y+7-wTh%kl9%G7S;%;)ahg?6Ql--uTMbfQ<0(mdmbc~|c0>vdWMnxvyS-t}%M2IJDa1+;$)4sp896I1O$oo1=apMN|`HLXb6<Xp|nBcuQG5XX)q0qJObyt~nv*RkcV@SR>FFFDpje)>OPTFwK@&|e#y--(&M0)-%V9{Bo<1%i|)ThzljYfMc0QFQ*Jt~br8%iDoy0vk+dv?#4yLZST+&6Lotm|F!owVM?>yHtC88zw>q>e$LLIx~L<yYqqA<P$;+hyqG3<E*BGcA{_l1)PLx&|lolo!zy0lmC=MT!&BUPP(O-@KsOTef@WwfB}WmpQSCl`NB7X6L4T`xacI29nlh`Gj9m$Z8Xw1uU}5MbEsY^1}-$Pmz*%^F`8W$y;7|6_ZIMq*&oFWqW`$TdDtZSXRNGpuQfOF_ts8O^ZZw5{IMV;c=x#bU=+9Yj=CIDp4cP?s>$L)>>}HfTs1-uBGb+P<BH=7a$|gUZYwm`8p(ZH&Oj^n1jx#TWq<C`Fr;?<a3sG_^r$O(LhNGrP^@c$RNyPRd_7tX%P?$9xTR=2%Zqn`}k4iNnM^)e?0&F&;7kpF1=R)2Nf=&qMrx~YYfDS`k$Trlu6ziDN{xPf(ctETA|^(^2^u1cSk~UIc(@Jpt?LSPlVKtN$M8IeCxVPcib!#({1$6EJJxBUT0W}6$}bX<7I@7bZ={w+&_JJEtT?mJofF?(N6SfQGE+L)LN^oe?^zp>$fj{h|+ah3}yCn^IHGX$MtW>l5@@~8MHtL4}mimYb=g+a?$#1j)UIX)@iU$<|95q>XTBpIYT+kjrU(})kmG(Hfy@ou?FMubUfWk_}$22XalE`?X;OLCMZ!(wp50m%liZ)GxyG0Fa22M$Z4djWn`-(B`906tYF-3^bLig6kn}Yq7Y7s;0zHhAaW_nINm8J8sTn&8xP?e9Oq~#kfWK1;uQ~w2V7}2oc$>=swQLeA09Xk$Z&XuZ#-~pKp4=WdN}8F>Z7Ej)R<AY$540?IVU^!k<Q$az>S>DiPx){^SSWZznM&(nYU~bp@|S7f&;@^R{>Vc9wX`H^MCwQedJ<R$#Rm!>-J_E2eOPvImtC=JJ-qF?w^p)DCF~}=OH<hz$-OP(>j)c?hR`i1;La+TBjw;4$2N2f<WFDt}s7y3*;wOy@=#IokaI)9?=6*ndIMzanyXTnOqx<vAe^-h|*f63`IE!H&1fr)2A=QWW6AKY%QerA6w2jc<*Il9li5*waT~lxr}cVU?J#5)Yb2rR2b&L5@em;4qkolV-obCPUJmY_n7`C6nZ}aag_Vq{}>8Ukr0Prpn2!hIVV;_>L=9Ic<sl}|A)+o<>{iaPuHKW6OpT<<(|dW>d9%b*Jgm}+!NTTC-AyXG@#HB$}omP`D#6O8oGq~*3wGWF30M8Yj**CkVvgM{VC>U70YsNK3gdU1iO?mrHpA5?VcB`H2I1p1r!ORFaR7Hj|jxka4;5&hIyRG2ebNLpy_gLh!|;~t<lXNY&nrlH5e=7^uj3wNf<j@=CnB{qoqkptTB&R=}!5-7Lm=3+*-(d^bw_i;9s@!?%F~uXS3dmyji&9%G~T1F;~ggQ^T&uT*zdn#4SpLhX<UE-HSy@WIuyC-8{K8$%@fd3opdOaanksd324WZf)rU!UHQm;g|aeFRxb`FS!MF_ki2o9FTYpFrSddK`v1dLub^zulh7u!~hX^RTev2p*2zvA3@zOdxmpVf?bi3=HT<3QP(Z`h*N}(?PT(1gFfexArL$S+8<ezbU^mMD+i&(iPcwenZle=iO4sva>oYcDCT=ml;uL#P~6`4-NW2h<v@(TLNe(e7ba`3OAVgY?lNr&fy+GzW_?659fAkxXI6zbr>yd-TwA7)j_Q;#OL3zXS~>d)G9dt==ZCfuH_HP80v8$#%q4`!RE!M!miMRIX=0TIuuPOCpZ!7vOg!Y9*Zv=gT@E|eY=`yNc2t1H_c8e$Fb@*_GEWecNR82lY8mq|IakHAUL&*?b~lp~@RDX0vR|t56aaztH>5!fHItzvoX(lbK|gIupAeOe&1gXs>VU*0G{%+;5BKl9%KxOeqoyv;ruCJ#v~{^wgaqKA6@%e2N)nr~eB|BAR)80&IjfYO=$z1IfYJqCzjKsCMNhauXtV~nuSw9yzB6TtI6WM&ZV4HL8I}ba)14S@8-W4L3>sD<M)anL(<D_30EAh*kmqd&*N<2QG!A@W<6sUFm={Sw$T{LC;*PMSKhf*`AhMh$#x<6gkIJr%J0i_j8O_yo<XV4m=7%~EV8m=o_!&_$N2vD`B79HBfy0D7Yyw0`R);hp;?Tf95W$Raa@_)=TJs43=_By-0>w>#p?M{|XJ2n&Ign4P)-bNYx*zKasw2bNe2DmLe^HiAd-sL4;}be$Ur1pR6KJ*peeo{reQmc?GUlXJ&=7K>7}faf(nu50&Ud)g4anOOe4d|_WZk`^&%Xqf?l?pT*PV*IlsqyvY_)5?ilr38xQ?}yUOe9~Qw{cd12vQ;XiF_rOY5g4ud3o8tOgWFFt*z96kFE~Ud0Q$od|}dewVob^D4}7<-p0RwN7zHvd)o>qg|*3eFbr|#SVYbh6fdaiL4*=UQvsw1(CwG^smIV{2jSc4GJ#3XY)~u&ciA$pzG+?qHX3Tx*(apxr^?Uq22S4AS)|^C;EMz%<%+4N?ASvL7higz?1StOWBic7d8YD#(DXgQ&M~moP553Se?W0{K2#Z2EaLSWTfM!5~f5rsGLtq5<ZAWz-nXxyl0c@9_TT%AjZ%^DaHM6JBZS5OWQS9LI`&-kq8JjfN$JI5%De4!pN$6X?Kt`Ufsk?Hv0;-P|dMnPUy7yps0Ny{LP6qv)CO)I`9v63S>1|Ze|d0q@PctS}TKDQK5I;%%}qomghIG?%ONV1}x^(g&=%#hpxoq@@yQzk$h$0450THPWqU_L=?|1*R<1;c>?ep-7$`D28Y#J3*lPK2a$>u%y82iXPi80v~u$IYkcZ9P8OHbABGJJh*9aHx9;N8j);1CCaP>oOXk0OQln7Nj$?WCs(UAS$`fJ|IVPqMdjwAcCmPX?ktGAT9|WWNoyIvgtu|vJ2>yiYb`iijkpPKuL5B+{Jko}Rja*L`$R0&k&*~Ai36sK94e^kvDf+y3-Dixz8)bhNczqODY~BO!{YjZ+MsNFTf<>}xOgcraPZxyQCDQq{K)i|5H_@365=f{?E*g$s_c^1zf;*#H_H39@NGs*k9j_golvV+}%B5%rM}MWN+wVqD8~T+rM&A9go<teL^`h;pa_XuZ2UR8r1!*E7<)PAW-Man<`L5&+=1RC;TM^CeN&$dF`$MhX6i*<(UoeZovYQH-=S+D6iH*#?Y7@q8N?Mqz4wt*4?5&j!)gx=Us(g1Z<NpNF1YE~O+v7E%N6oFL{x27?$@Qk^LIz2H(DpD<gBk)6M65<2y=A9?aOhm!Xg6`h`5;n9;*kT=Z3=P7x`_j^hUpQH>SMa1QMQB#hN=VqWz1|hBx7-~|2>?CZScPBVM6XH_dr~&56E_bj=jKXIYv%(7eXDIBLHQ$U)Fba3XT+ywfXLxPWq!5e+>n4oTEmqZL{X{&9yCe-YlSiuE|M75xNOO<a>E*pk&)ELXZP&wgrWNDmt>;l85Zp1Ye)-P*bVQQUzZcTw<EL?JH(19E4btz;rVd`Yi)16UtAz6-9J3lRNPihIKss`-W$Tt%0fi%Dn-`YAN7BCqV))q-5Fz(>|bz!6J)ao)+sQW~;a{yQKx0lvaK=@QA45i%hFBA$i6mgTGZKC+2<Cs#2{+VpsRy`N3U|oAB-zt5;Ou^KFmaO34Y=%rd|5V~7}WC~WIOI{_bkvA*t%@b(F>&k*cAve?8gs@3VRD7A!OEXWJ9UDW4=4xLZ3=CM^-^tBt>)CeJDS}udtN>qRHSodw`a1$P_>0ZLP!6!hpSi7{X0{E-2>EZA&ylaYDWwM5yl?hJOg9uYO6lT3MlOJH+f?fXcD76nBBJ~f<A3z`pHc82oEYI!w8*dg5Y)gW()bJd5x?YL-ffy=2q5c^+w^jQb$fVd?&O`a!r1oxg%V*!<?v4Y`hYbk0GfDIsQ88kLtI*>6e}<|;iDX2ZaS3yv9(?B!eOSwwXoWt|yk!H}9f3ztj=0BQyR4T*n=Ytq;H^+|;F=N9T$o!hVly>vdi6R#OQ(an$$$iDH3Eph5E%=rEU1zTp6k8jU_{c86pJSN0CBhzzP$1x8%|V}BvG5)MTC_zbPC?YG&L(CMP17d*3dv1TN1B^biO5}|F$txP1g*9IC?&~p-2DRhnDk9KPJ{UMSyP1AyH(P+70=CUe%>o-5F;uYu%rlLUu#jE11!>Tu>XjLaNogKdHb!uDzj0BnK`!6e3$Xb8CxZjm9QM_Bdc4DhP&xaSyPQckftHv)mQIre6NW;RO?rRw9RY`MH!KD9|WlI>K>TzI#R;jHsGo7?AR@t4tacQtXQUdDrdEt~B-j*feK`;-MoJCjURFOITio&+aQx?In#Nvx>P`gIEd{z|Xy74Su?TEBuV10F{rTg$!%GvH59=CMBrQ3kBbOA9=hqgH!K6h&al2@Ee!VhU7^UkGLI#`|y&g$PP-ab%cHgrB@+y(Hipx=#uGDdFn>H2{o@~E8c&iOKzXjfDU2uNSj2Cclu~OpOPPS!f5Tt*4{m<PIaVV2~p4|B(6dN%^hZ%1lvrJOlLM>n8l9H9Y=@DI;~RbItJl&cMSh?S5CnoO0|};?0^IC-{cFMz(*h^RyV%K3q%0qT|+0r&z6y-V``C%PdH-8o}Z9yyT(^7q*^3UDpij30Gt!V0v=@C!_A-15>ymQ?QAzFjxL2w0FEwc1RZ_8_Ji#X30-Gee%hU@g{yQoKiC*=CF-ZxG`V6te5r-}qrUGsX?;AI(r!S;brMZiQMuSa(*ytYNAR5GI(F*piqOR>u(k^3k`3WuUVJ>on0i(`I&w1pkpG(MCNFjGOFXeK^UYVhM~?VAnUH%jM^Bc5)w2Z77ivaRz8xV(<E>;4h(Obgy31Xp*Dg*zF%+V{Ix+1p_-u40J8-Y7#JXLmTN4^AiYs0;HdX)o*pbXh`stkcDJBX(3a0KY$d5TMDITU(<rE<+IbmKf;3;C||EEd9+S?Azmld9wA!B?oWVep3lnn<6R|-i6TlQ^8LbeV_xtqyD5%7r@sW^@{6AmkZ1&ON)WR>iVZhNVtk5I?fx8NGdC<!&RRMnIETRrqSHnmWlK$ffTs6Omisf1oh>4h_OBd&L*P@g%%e(VGaPjY$%B`~ck)K*(Ajf%i>asr6rf#qYJ|B%7Pzle#^b4%l*vzRPacMD=)Nl_hlv}<nRPhSPOi?U0aJxsRksE5vmW<^dk;5YmYs}$V9VS3$M->C<!T+z9_ZxPjpFK}#wr4k!2qzCTUC1MBI1;(#xcscaN3wmYw1?v^S5K&6hvdnJK{u)*;!c2nK*%U_QU__)BVx*m83xh;$68wvcupPbKl3@A<?>??PihMCb9O{%5Qhmh*cEIhKHX}cVjk^Vf<ZzPpU-J|%=vs_^&69f%*+1vl?HG2ZGodDS{teUY4Q5mY!W?sKigR96`S7LM+<*~U*2BwYk|7aG{gPVNsHP_lEM03&Rbd^Is9mbCnvc*;5<D3;EC&<5w2PkGMk*YLAsgM2J*`D2d??g}a|%~<wHhPc3a$4O)`5^S4nrW)AU^OX6u=bBfa=!Z%zO>qw$;2Oe529MQ5tjbKN#(6A87JY7u^KGVG!Yv*Swco1zD&*5b?Oi6<I@bYPVL$yqiZMWg#)#9!1DEKD=}N8xT6&8GOhGyvpA0GqC#|I9a|00l*bTk2ASNA|lcj=g-oJM78?S$|Y6pr67Bd?6cR)r6YE*zri7^wehmSKx6&4=)aYrp`aO8{))ka3oQRupfo$)3*0M0!xDEL(q;jBaBppbGo;AN4ASX7UH1(ch008jmC_bhrwImPd(uwhg%>U?n|BIsmH)9F{t%~oeySXl0^VYxRhz5|cz4g?mgMTbD4Kn=lVy&^-T4_)`l?OAM=p<l-a;%XM{v3)R;agAM}RkbqoDq9*O)HL>XQJ{;hUyY957N9Vtv(CdnDyQ?$ybcXx=npo6XfZ(aZ&vILaRl+`oR-f~#*S{Ii7?;bRcBHl*s9O;;cGNM4|VIzo_3%!Haye1&v8Qp$Sr4v<QQA4UGkPlDIm2iv_m+l#_e?CyK-x5<HzHkx~YHfL|DUKH0KL|`0Mq!gn@&=*LN348jFephFU)#z_sQd0{WyddyR^n5ObqPh`P@tGZ%XG?YaE61|f_usGkX4Tvj>jNaGrt<Y6<#Js55aco1doHg>-Htx?VWbo71$0{PxTeufrS3A<SstVw{YS05)GZfW>|f+9qBbtXclYZHxUf7`D+?6Fro=pNv6zZ+UWcuuR7L}m2a3esbm^}8d$R|xmqD2&PQ-B(m#;sV`~#kiW}95=f77@6j(=l0FoF1Y<jiu<y%mru_Jy(wG6u`jQ`<k`oQF>PS=2(0;XE%K<4pbmF#)@S*YsmuN0z7jL|N}yYqS!?qf-nn6XH<C-N7U&Qsb8GKWT5;V_BhBFwK^)KI4y6dh>NxQ0vbY{iBfjRAjU|kvA}{M5?NII7hqa6N~V7Pc|Ri_SSr8?!>QP2&)!R^i94&{)otolE?yS>T?XyP3-|Me(C%IKOY(q4-4q`{Wfb4$qQt(_DbY*9&D-+LloTlL9&$=CMOkOICUCDJLcgEHXYF&q>?MXc17w$^b2zA{7bG$Yx~Fn?@8LbJC@pnEKpI4zYH@gsZ=vVbQbeUmR{Y+r{mM>VT3x8Rm}oeQF=94%!#wYkmqiY6lr4a<1RfP+mnj9u<tRu5h3C#pJfQVp3=IUYs&jW<*}>E^qz$!0QA+?e>0Phw6jaeE-dqd_JTW7x75^N@VZS0%;w=0{L<C(gp<7#5<Sqp4<aGehwi~%P)R!>vu|H}B!OjkP~=={Et)YmS_C6%m=SQs1(gzKHdiQ_taS*|MmS#OIk~typq00zrL_XLkZP#v-`1sFFg&EouV2vmM^JM>tM=T-&&wdcyn6k2Zob<5ghh^!I-JCxP$J(d==*Al4POG+K2iAc=qq^hZ*T+OU<V>*k`U0Bg=i3RDi2Yu94=j$OMyTj#3UjBg$pOiEg2be)gPC<IoZ+mbLw@Djl%bowoLM`86MclGN)&1H`!9WV%m|>v_<YHYiGyl>xXzFjWAb;>cl|?hAH_FscFwkM*_g)I0TYffAF!m>#A2MYlzUDaTsRAE!qa;Q8~`8siH(PV#Iu(M&a|Fn&@~by)~#ga>+c1bSZJ?&oP;Z_~jP?aWfDNLflE4<Q0mdiGbiv1I<l=76jnqc}4_Z;p1Shzi%QudbpVupmvI%#gngWAC09Q^|vT4^(M+kSN~i_4yb@Ds{gkzoEpo7jG-eoyRI8Zj>1Iof;N^zbORON4kHr}z@I}j{hQlQ|ASLssNB5lOhAnbj|L-D;NC)bzwSXokUZWV$?qfop2v;My_x&6n!*KvJ3a@84wK45g!CVt??h=mB<e8NUiC2NDT_v0vert`-YmSPM4!^xODL9L@8xp)ao)E%BL{2+t0oSA&mDN^c<x$7R~4f+xQ+|3zP;EcHj+RLzkSFxrJ+~(?G&Taoh2uqbYt5kARYbRpabgVcw<zz9)*71%b2Ui{jqPQ_>FVhIFCH@vZ+ax%g#K%!~<bayuB8e&E+>RcWYJMw=M->4!TqOeG<c2u4RrC$tHk*13~qBmmr}R0G*dWnAio0s1_Y`Z_H7~CNOr{1mu%*TO0{K1VC`$x$R{u&Wnh&7?2cEGGb)b-$-Q)xgD9WKct(fSvs1cUMMoJXIkScA^{lL#t7#g<ilXpuxq#9y?@16k8e{e9ll2>j3<o^Gd7BTd?V;l5ze;5<l^_#k*qHI(K7Vwdr;(Uw4R-Q5%Qnty)^OM;eO81CvC)?twM2t!Q;H0@GZw<y+w)SqLOk-J$W@47qgg^hPe-QfQFGGDQWdXr&3}VL84a%;t;wWzqdJk8mcdi8Zr+2f2R<E+++w$2i*nany*@!|KZ-vyB&TJC(F13bqm=n=WZh=Z0MdJ&~BYuXmMk556mt7hQqXq>|xfdR=0v76;U=89nm7%VDG}bSM11uCvnr9H|3|KNXQEyM<9$>!^<)sSw@ufip1zg#v#boBdk-cdP#*vX8V7EUBsj1M1D=FDDVHMMUv!W2i))^2jQWSR*RE0&K+cQO00l==rNoGNJKFIy*TFb8?og%fwMO(vP=%@$V2CO0SMu^VYA}_Hb7hC?v)4_%RETCN$K4EJ(b)arxOuFS3>x)ZzUfNvjEt6pUP3TSaMHj5Wv1m$;0P8ROk42P!W@)NYq*#ipjG83}ENfL+ZUMoYpXDWZ(WaH)m(r{n@n59vxOBdU~O*!C#;EC)b-H&ORf@tbpMr+^nGuBx5E9clxd!Vkm{<sN;zy%SpYu(;yblGvOop!EwoXLL3r_`px(l84^w6(<N(iLI8+=UHF?sxTDeg0kp>00#6TUQ7Etz^=rS3jMJAb4B;GjV`_pTTO0+LQ9w2D;iuu%4E<OQPd|<lD1m}KsaN{iA(~9|(P<2cd&SomYI(0%E)V={9NzbQs<K^h@yc~+e&5JpuP?L&0X^UK7exe10evMUD&@SfZ0(p|#0hF@z@%pf6S|JrD#;a{D9EKxIQ6CSb7GwJFhe4(-&Pymfzhr~`2jFAHc(!}oXCylHP)Wf3&Rt!O=TV51;CnTUZ;VasiU7TO%?Khw;n}nX@r$s_|9Gi|H}q}k`uIVnH(Ut^068CD4t?qu&mhtZ*#Y0FCfT$sBE`Oc&_NGtpN0tzVlr8*y(TDLPYTrICSSiIS2+Y&<L6)RHpt=-0B+)nK?gt$bls?8XZH$c@&BhK;KR|rAum+NrOC8E;8<1bCHz!vJA<Z^|}4JF|T>;pPR;}Z)%k5Qwo@EJ5|H`@SDU$YP6Dp7+3XuMP1Jx-#}(Mn-~+4%yq8r2424WmD05UqeS>n_695n!E$nX$li{QWR-iNJcrA}t{z{TuF<3c&wrJk5q}r&!dsJ8PZ)-l1e3gLd~s~!Q-nbcO+;Usnd|4f*blF}V$c^4ft{rwl`sq5BqMkkVMx@GtcpY*Qroej$CnyLcufMftiRQPd7D>k(IzW~V4IfUQm6&->^+-hVD3ogO7E-$J1eULpus?i`T;!bsc&soQcjWOL(s6519bdu6w1jsQ}i<~s5agJbB*4&X->4{VK9E#kY?>Dsm`)d#2!I38Otopp{G*pft1XO1WI9R<-?X>KIwDEhW6`Uol5TR_KmMf7uM8k6iSWmC}b+br;5YT_0*T5S}6#I>r=wDbU8AN3^f;|KP$|G&eHalsUsS;eb3vo0>7D|fR>~3bte;l1kn8lyX4(*BPx*8QTT+l>D(SE<XTy}r)tsS6^&U!ojSlOKR(^4$ZhvTGv7v{$@*L?+08F+i|Lq*)Yia~%Q`(8>IYYQ4Hj5kDSjx;NaJ{gnSk+vKzcsJ$9D1HAqiQYQGGnSNcQ+8?|hIWW5(ceuemu%3a-DgY$%MOo|d#YMXXAthrH#aH7GKLrAf<9b7$HeSxGxM8YMor$392Lua#<{IAVMv^kS-GZ!f~)Wck=ek=8M!)ob1MO;4cef}h8hv#dCg(PoMS#5;cDE@Fn`<F~L<hk1Ihq1jcXdh&DqKr>Iq-(8{V{MZiM5E2nPvJrzDXUD@zB%GRBLd9}WL<uN`pfU%A^-0^tMXzk6UfQh9dI!qg=)23#l(1A0B8Rj+%(91o=Z6u-+vn%ZGw3aW{`u1VfW!j^?++>hQ80P>QAGrEtcNw40;7_Z^{H@@)o&9M(o<9NE=I$~SvaoP0iy?{j1e~E>U0}KVN8`fJ0&<k&+%NSy66AXrGJ8CUhkf{1800tN8><3w?Sg6AO~&T0ctyH_soVZqwBf=%E6VHE_)>sjKFHyAwPr>XhSWb1!}J5En>wnU-P#3Wfs;H{(thumz7-5d`(7&m36Vj@}w!Fz-d0oQe%Qb#n<iRN)$+Q_<ZA7q(h4Y8#oJmOpf@+zM>_3Ys*9hcRMZ+a;GYRc2MkEf6Bxq=dSS__+(BF{Oxlm2fnn7XRrw>iGkJN$+!U^7X*{;kY+#mXaCqI!qvvZab9H7?t8U#>Z}2;4L6R*;~W3rcmVoS;e-Xs3#=<p_>op*yiY=Zn|I%E+j|~mjC@pTx|7Zx=wV3%@tMa&x5H6}G25DT>q2O@&y0<7(cQjH9v`4P7`KAj=I@5nwwOXs0fAXf*o8MG>1{yyW{q#1xo7T1b(0fkdDXwm{D|KD1+}VzH054^hxs%z?21kO*r+F)*zCZ8zv;S|q?~#ot>zo@pK0!TLfc+LfmUZNob^X+Ea@4{2yP<;GG@{;7)(POaLsAHy*Ag4Fq+N;q~<w@ng&^AP`{@k<}dGJnEJjD*zNSphiY_5rkY-Lg-LENR?Kj88<4#fcOH)Fmg{qoh3+gH0sSsjSm%oFCAI8tJ&WYtgCXcE<9Y+w+QA2bc16-{U<uh-TZkR?fS9Hs0G0;j7MsM%ngI&tEAjsRnO1HWFfGltZnA4sz4$O?p)R<R<<I~ll7+i97x&yCn?278OUB|c?j%a467VK|P$9qJ=8#E@VPFFO2HrA+1=p$@sujLxCEXk>`LR;z!UYKeImntv!sx9CuRA`o#u&J1_CTx1BZxG$+t?kfOfbfvJtNu&sMo|>q;m|JJ0|cSBAW`bCcgkuPuE~)t;Gv~cLBpb+#OT8_gsgtbp0Uv<h`t*2kcmKn&DY$qs#x@iS%aIvahL3;Sh){<<38UE5E{69{l+aj15p1-)`2PE1|#z(e2K|@EY!fTX_C5F(U8R%@|&Ab$&Tf&>kqb7ng!Ozv9~LkQM+0x3DQ<rg7~U`B~(*0donp62D|Rv6qUeu##I}RwmMbQBp}1l1rI;tI}uS>j0%N?BeFIz9itM*pUiP`G9L3%`XY(y6CE578BD|ex@CQs}?2$qhvisGrb1$GK!Zqa6-QZ+8$b*HFG1E6_xAyZ7B0x^=l8ahf*}(fCBnL252fa_4x90kc##v<%c0XUEd;i!o(z_<+nLB1p^y$en!p#esgsuIMA{F8S|;UHtX+=$%%v+emheA1l|T9nEn06|KQ=YvhTZ%1FE)_<WVQ9y_3fND5e&=2m5DA*;51mkLZtscLBX+Y-Fn80IxUcEOdU7VjFP&3nf6&`R1}_zMI`6`@n!P!qF3mY%~)?Op@E&?h)6So*%#uewZCt)P-HrS{|8_#<)@q|4ciFiSH@}ko%5f5shB$*2*{Qtscx%WwuH6Fc%YrBX<sO_^Kwg+nL#i&f?TLx&<V~#zm`#fwOaLl(7h6>xSz5tLI}aikT)9>*NZwtFExqo%Y@l?Bu-})3yNGHfOQ2@VuX;ZU1Y7*|Lth4Ifr8{r!j!4%OroR>2{m2Y+HaY2OA;sGIq=`b`hkE@KBPo~2hEzP6)zxWTxLQ@LxNdSFRPs}!E4(nQvx3Q9zWkzvYQJR~&MOlm^__^g?-N2cME(M9ZW0=x-eHyTJkrak;YGKou<7ZuMLlK1iB@JajFX;eDJ=|NjGG}?_|s|DA@v`NspTzy9(JR|AjM4^gUPk@}EjcvPsLOG`u$6V1T5nGf{%#vu@LZzmvlV?b9UeDeGgZ#1GhpB#Mr9op&f2lSA#DOX&)g)#mD%Byn7K5Yhv+`Y$``M*qHJiAS{~M4nq5JmD-JgXZtupwy)0mOSMzk<1nYk4Q^q&n6&rJOw@mAf;r!y;<BTYT<C5V_107;_&4$AZ^2pAJFKwI*roT}@x1)6clp@qRp`2kc1W}(YMm`JI*lVdE|feJeTA(DZDyxL}F#+1`CY-D3KIcmf!C=A44g#lM6h2XbR76Dq`ritdbk7{{(*Gvelc!HyWaM@vk?5<4o5fTdqBY1t|_*>N8&l_(^X@P^%gWW7u_a-^-95904QZF^-NfDoOing3%@!XB`A@k<kRxGdXwP=opU+CF1>794qL9|>gJHp>fpUE8|vFyVu93k*H*k4kO*)5VJi)lt3?dWOk`)8T>!>YZUM64t8Yu`J;b|`$0GhCsVXS+zK0}PaLbnJm+XxNSz2rdFdMF+t*`7wIV1z4PFQ*%y1ZJ{Ol;(ILW`XG4^*EP$0H(eoVo{C@apwu_j+Zdu{JYciR6k>6;y(vm}I7l`*wY1r&9GsjpehdTwybu0wXvD3IoS(_SQ#f|Oh%uOKdt;4wk&Ss9Ybiy_^e`<=PP$e3ov=RnzGp=N-Aj$q0~8{9vmIwUkfol=cHLOgfo^n#a`9_IlV=XOU>whI3My&>Jc+jMB#s1MU`IP`PN;4Th6^e%97CN7o5nEcTbv{2FHR`-=vfBc=ZArj)X7CZC){1zKzcN4My8WLJSZUr8-#S~oImYZF6orFXsRr!owFNP&CbgOX%bRddAkSX08`<xW*^b%FZoqDUHvT#O?9Lw)YT4~hvL306>wLG3z)Ctyf~BJIT0sz@2qJ1nzlRYQK2R=s$iv99&_X9KVinznT@ls|3bz9$6eD6xmSd6Z#$P#O_FwL-;{hKJuH`TB5dgAvMV#dC)4$&<9+$<*WlSo2)DQdU7QB^aKZBF$+SQiLx2~zop2KxM*IQWH<QM{)9EO}@UuJdv1V<n0%NHMVlF=#c-8#?)mNehxmse`*NXnyW=#D~)rLX>AcSMz82(`b*FZUxOKmAyBNMy{mC0s|ApI4?+x2r2n(1nH&KRAT2N;+!V`ysndH4&8rJ!;TKuz|{FQ`z!aX@HK9bzW&*$Ml5jM8fEvTekC8#N{S{ld|#fTx@%THJ4&d<m>msVenIMqL0D9P)@0FC5D>Gu$lSQq@#4;3^mu3&*LEtJl4^dS+TYfde%DoVCv~YF4zY5VJC=U~t2{)b2kG_qzFjwwVLf7R#WUMJ<mmWX2H;P;T_DX}cp8&II?N_e^y{3#pb2DL=j-UHxYi#{T7ec$R+4gS?QnOIc-a^3wGA4D&eU{kM?c30Ye%cFH1OmkpX}YlDyc%`%LfLd6s~y7a`n*TZTZe%A!rBrmL7jnhz6GEO*#RNw~gIm!3s={Su!FOku>D#7qidJ`*(DhU$<@u%jff7?N2Pd*tVpS82~BNdwsI=f<}q_SU{bk1Jn8^a;?M?ujprU^oVs%prjYsd)Lic8n3uZoKZ(I!xOM-;ibZ)OvE07mwP+vqGO8ZCW76<EJ{Kr=^4`DLMsNBZvF2X*alZfwW^4XaJYwW@fdTe924G2B6O8bJLd_wGUO$3@k~CViwt9TY1H9+4+qGuZF95^1eUAIOr8m7QqBOiRi+o6{rA9~KvR*QZF*o@SFBe7_5$3X?eWYM(#f#{ew0p%1YT3jx8Rsmb_R%q3c$DntT8x(j;SkeU-|;GO2SD+vxU3obI}9P&6V;9iw;Y@X!k!)08}f1;)AW7yJwaVh(b^&>^GUR8aAWEkF6f8`!*xxRq5VagwLX@(wQRNYVwHYpopJ!#HOlmbN@9$pm9cjh!3llxwv2{m6w+1?AyP%q|UvG%qEi0if`c~7OF+$iHPnUfVCi!O`EWE&f^r~)Z0gP^V5Qs>4yuS8?C-S72}3e3LbfdWj8T5!2KyV9P}aVVSutuPv%I`LuebT|cs+0wuCtBb<PLPgBY229kCaxOA|A<xrd|LEV{QfpFNkiM*$mdA%Gxf-{zppZ|ThSctmBLQ|Fhz5F|*|qw%lA5dbUG<x~Q7CCc{mplmE2-5~4{`}@<CUi-U|Inkc-~dF?7zE*(%1yOqi60@RLY_*!UBTZE#>;7x@NNq!pug{@YeO`$498W<p=&rK$By}KhNsTJD;P!+xbGqI9A??dD3YGOug?Pf3q6~*^4%pKTk`9C7f3aWLsX3>7hwv^4*~qN!z$D=iU9b_L1&BV`w&gShTyBRF#)5M;xkMRd*4N49@pJT-9-&1H4W8pjXK&Newzz7zfum@ohN4#O<DWQ!f^UrBv&Lo_gsvcY6e6%KWCJ)a_1yvFk)GUKh~q7Vhv9gLF}tX|iI*A+URJZXU<Aw<>_Y0{oJpltx@Z6xqTwAnF?%uD~F02<3s!LM=+=%8V>uWvcS=@%9``C&X$kFL1m5UlM~V+z}NQe`KU|s-Vv-mq6D0+&h4DsT==-n;8)0S<eU&ch*gozd((EHHcf#$QZF4>t-07Qkl7y!bfIIy#X$TkBJWGj^-w4v#1L(2Cxo}1JJdot}H2*@66Q$O_G<Hpu#s}ZbGmhooS1j18;4#u@uSw8es@iOpCy%+K4MDp&(*_l}(LOAJmQ(!TAf|fi;UXNL}LH*FzVif<+YRpc+;E(j>x@T1R^Gtx<P9&P5R!hvC;PN7`<6e8;X8GTA#xTB@svKypz+dZG~W00#JI%X$8YNLiejW#tc$j1&In_lO9!nS4IKAE9VNaV+OZ2T?jT;a}axEZNKTJKv#XIv?BW$`r7^{;12=j6dY4j;URvvDIFku^5fqkse~8we$;u8unU{vRu<8tGKp5({7VMkfxAL57dv+7@piwO@V7Q*htj))d0M9!Ou67-`b|vJ0kdk$(X@=#*s=wZw{?cj$>+RE5mlAlY^=#SY5SJAvq|Q+h79kJUx)ADg9kf@%FiR`e;puMP=A&V@sw|HK)-#hob{r<a)VVHE~ob@~EEF_7<U$B$gFA^IZ)-pd^V`Y^X?Yb(4eHd9^K)v_BKTI~xYbKSwR49PU3FARqz!uo>TnEG9Ur=D?z>D6Xd(f|ofo|K}iuvnk>iB(<XW6GO6nxd6RDU@1}TrvWni1-%mZvJ@rz?7U|<7}M%TBOcc4fC~=YGobu1>Gc+Iq^>0|`#a0Ll!|0(b55|z+7BWatK|c`1Mt({c8$<f_h(X~-7IUP0_0Dh+FuJ?;~C{Juzv^Ewxt;?=nipP>$SyaN{k2U>kmh_XmooPqPHGV7ckYLR0{S)_x|n**i2QxtHx5zORjPjf4b+BVOjGxfBt8N`B7qRR+sD>zoXu?l>WOi?uhjKWif3oErF1NsRLImBEWRG@x^NzW;?(>|1V_$sS*QDDO&qeA8_viat{*X3Y>*qW5lD9QysQui-_pyi}rUYH+GqYwyNiwKec=QX-_+hulGor0V2SWjiprbOwRbit6<;HR#G%d%(?etwRYuQ?+t*Ss`s$zWBAjW-_IqUj?_W=Gb5KBUWQ6imr|AW-B~Mw9+OYkZ!|}!aRSn(G>P1t6tqrKF7X6sq5O=?MSivyJ~YkiFXAG4f8=?@(n7q9PJfVA(GX4=o($c@C3g56)FoqCiFpSM)E{zagX=7tTdg=$S>Cn4TEZ5}UyWFUpwZs9V@em0mbkWF3*sZxgWc;^0ew-=Nx-FbryG7{IG3{kGRa9XGUM~`k#XG@VV^37<^T-bpwby|N1!Ak6;*j~2RN)i(Hec$d&ObdnclO+i&?Rb%iw_n*g}sU8JfDafIA)YH33!-^``>$-~6Hhvhr`8;>vD2_zmq39+?eY1KgWkBk(+0U|q5uFQz`eJL6=X_xjP=BR!B4TD~J>1Gg1#M+Z%(x>-MVz-^^(_h6;wX7B4eMcmVyr6}asqEl&&KQ(P?F7Gs!ebF-A3XJwmB%Gxqfn*=51YW?E=0PN;`G-K>rbkJ6*pB)!gPwGmOlEAyHL|m<uuW~!{X7vv)^BI2bJSlTY)9~NV{lqO#ITt}U1(&^5O&*28r9F`>k{-T1KL{7?coVpIp)Y=$d8TnL4@~<Gm8e^4>|Jo{jT({RD%LdZO^MswawbX0~12)aN<NAtG-Goilwr;I;U~eAu(T-4L@IW>&|7c+O+EMDl!pD(<tA@nfy~nX{rtQXcYxPNjK#|mKZ|TX}|{}u5sRn-Nm&^Jdkb@k>d-_bn8bkX|~S2TkYNiIO#a~k4G;Shvad=b~O$NZDnHNu2KvYAG9>8=EJK*?Mt>4f$}Q~LN68;<;NKF#3CzVvQ|Ma{s_49&RW2~NE-XdwgA{A)#SHe^hFu2MT>@Nh7AMnNVnYk4h#r1;4*H1>d5ONYz_u!K541j{GzT=5+ta?(+_QMX2QyYkXVRLj*Nmhp-Z~9(Gku&gC5kY0#(3in}spc6S~Ua?_}rD#kE=`d@ySa;M30|;GiV?x<H(GQU$Ccvqaut{L9`!%vmr^SljA@Tg;{Unv%vxI%+g_hEry}SaZ5-Wpsv7m_yHfTtLO!Xh-WbUXn;yfmu$E1uy)jP$;0o2nO@qN$6W_nOEm!pi@{FZjOm>-w$WonV?mA)2n2U`5!AVkU4-f)r~@^sRW<*wT5ol5_P9!ip=jPUcMOjb%dSPov;#8L&dmk2xBTUuH!2_g|LEw$^V|M-P#(HPkVFu->kzIts(Z`Ouzh^n~3c7n7bxJhAh1~fgt^5KUM*N*W_JQTgXA;o;kzVZ{G?t=+yot`mD5O`VlLDe)2<nE&wwJ$g>7&ebNs5L*lGB!Sw|YGdE!9K(UhKRQFVWlN<uWN++1|H8WfN$n3q#Z}_m@?tJ?*+=lU9Y30d-0KV`ci_?N?G1GcYJDM(=^sA^X%uQV*o*B+@XbfCFm4^+E4<*GRD^wn!clyxZ1bc#G`fejOowV2&T8dEK084SfzKS~Ovj1L*IKyDEhZ^f7!FN6+>yjzkpBB|bfj^>wzYwfZRqFtdk5=cwU8rY8$z%RxOnYP*v5uw`UHI7d833^1hy#24#^lIJ?};t=JoNV(xz)<fYMu!23jvQ#+ptzRlstyV-LeI6@r;RNvh;>EZXi5v@b@pc@7?;G<FVGc$IO6^*!4vefu`icyVQCAzNI!eBm*<K-WdL>LUMCel0Lw}nTl$1aDx5Vk;L17caLZ~l(fp3W0RgSX}Z0qwWR(re5e8)GB|vrIzG>B0ZFw7d70^IS<X}*OS=p20!TY8C9`Df$+MHJ?utuW<?q_KPk_NPT1l+i-C6wgAF3v&#^+_PXJB!RYAmyiVp2F*TtF6{iR1HXESijdcA%?P6vSO$;ti~KDujnUMQkOG!XE2lGP6jKN$g5k{p~NlJ|R`A@k7O#<fF~v(lV%nye1d7_5OiOE5O|oB^7OP8v0YWKS(?HM_GoGh=<}QEe0kbPam;8GJNNze$0B6Pqbz9F(Lhz86b1Qz3eAh9@<3Tx7?x67kBZm19rY<imat<t+w1mS%;vrQ6+lumD5<ABC&q3?9I|U*9gkT?x9ERKY=x-U~%^_oZCv*o7=3uxoUN#?0z19L~=7&fy80EzqGxx5*O1P*!!Y6<5PU1Xu$;j#6$n#tm-zrrO?bI7>b^zrid?YSj^lsJ0d;5oGRFK?TsQ6ne9FdB#r($X&X+L=DfFnaSbX2dx+1xe}hMl@%WO`z&F8j$TA~=fH%2+yHq)*0hjsYLupBuOnPH4|Hvo;78*uZ@$D-xot5h#-z~jKQPvGT$s2;rZ1Nw7$q<x<Ydu%oVU_9KC5YHTNbP(H2bzu6v_hOu{5Svt0igb>yxc#aT<c|xTPZqoyM!EPllaSNi{@NH5H`CF<EALEc!7Z%6+O51_}ScJ)aOX4UaKIYTu;THv;ikosuZBxzl4B~!(5<tYxo@4YGO~$d_t<l&%OV2XWA!va0p02tZ+m0J0WTX>~q>$#<RAzIrsvZbhZ-5mreym5i3mv&?MW+|Mh_>ZNCPu0XciYlds)FL4e;5g7(;iUDPU{lptWXN@Xp4#I{#c^qgcI`SE~p4Z0L2zpLsdO=d{<OcHXlo<0pCI64Zk%x~g&Zo8WK2}Z*`AY0X^bF$VrjU!+UNMRV0847^)lL@~DVj{uiD-qdufFI<s>3Xl;gkBeB9mr087610ghNZHGll1CBwhRAO^GCxI9(}6gP|H|y<}n7~XTBxaMfwU*=Rf1*<)W;fj>1pgD1*k)QH_4f$K%bhVY;xuDn9z7S%bKICgtJRz?jyP!~~A83Li6SW_PardMqA7=VjmB%E1YWd(jl@eGmjGr`39_VR1Nq9qt3QhKn;^<7z*1lvKVel8r!(Lo&Ndw5GVDK=2Sl96hLy4<=XT)6lCaNWMsk?aFRE5P}#Kwb@|faL?-MT~46G7x~AOwFf6*{z5KTp@T@jh<?R6A=A*;MbIaw7ugH7!w_kv306v(yWQB-KJHKjk@(+5>f@P!lsofw08c6k8=MX&XPp*=sR><Q{d@wv5%>ybeZ@e|AY!g!y|ckpNSYO{Xrd4qdz%(qhiQmsBq$w%DnhlNa$-x>Ad(+j!xVtVcH@Fb#D?{kHv5Qdvr3)5FfbP=1n06+Y1e)OCYbh380DPRTI@UwNRffXyhFE5DvKSpfASKg?2OM>7j@-H1qS?W+J%Qrlt=MdV62AxU<7nzpw<PcuX8bVkKXs3GHY)RpSCUm06$N-GXD|LCJjNl8rdW6@BAZU&z}>R7ed5Ufnr~0BgP7h3V>Q1T#M#`vY@}yMn^tRp6SzZkL4DIDOd|ZwidWf;8L#wT=3u{=4RmC8`WP=@Eo+Q*f((NH9_=ZMxNz@?(2*nLGh1WObiwhZuByHD(ej6Qg?Z#Y%sFuh2xlBo@)zCgxl}|q&p$!DX$lGvOkVYSs;H!4J5Sl${?Rdj+y*yhNl*-ABrI4AiC8zMTL%)L}2^$B2Bxpc)OoV<;|Mo=Ops%JLOIHSXO#h3q&ZMK@V34;Tt@n=yZFDQb>Pp$S&Gva86I(7_K7G&_r@xn6{NY5#59O1-0U^$gzZU!Iuz2Z;;JuPg1Cq@#MGWk=>ti&VJaRCANIUfN@C67d|UT?ei@sYw^uf-*`e6B&rVrXqJXlN(ws}+J2se3^2pli(HVNBzZMiI@#TJtuQtO-8qi&(%5N1adIPe4<$s`0raByf<5xrMhcE~4M$qRaz;qUnSh!;Nx-y^uLn}p#74$kH<XMi)F!Q6N)r_|VN-{M5B8(3i+cB*ebC0FMC3Zvx<P8fBe$(eK}$t%mIzpp@u)`}6~lkTxg5mViq<O}iOP8eY+GPkw8g4oi=R=Zg`bOv!VrD)Ws8uXlt^8(?C)$Yy2RNxXuRY;`2Yb;YSP=3e!vEtc5y_oX~2ln6VN~6Q|~B%6!!;w`yqC~fzQ0)p<&W<8-z_EdIu?0xnaR(^v6!OwCZ`EEsIGw>pL^{Yjj@MJhw9%JH>XdVA()G`W^+BdkiL_v3YCVRJ%PJmJKwfS)p^K1B8X)ToJ`p?MS1U`yD2CK5@g?GTaZkGi#?_iPtSb89lrII0HZg;>RH$yv)+70X#jZ#fF{8{`URv;^`>{mxx*Ki{@WYt;u)E3($$(XE3QI``m%!4E{r3^IRb)E^HFRM77QRm)*EYd~@QtFd_s&3|Yq^W2P$75?1^c_>N?(wPZ-s`|ULFa>#vs$Aw!Yh;TFsGygDr;=2e+DrH{2@?nv~cCJyU$6bbx8cZG3fr*4;6>6(*=GmmqMSgX}=aZY2qR95aepH80NNypt>hfITU>nJx?4qY+%%1yUal}PWb}BEL+2%{&yro<oSWuG&o7auGObsxDHOUt`Ii3nG^tEG9<ls$51zD?wt<>l}>6`eXtAHQUfJP~iQJrmE2viq}0;-(TKV?}n^QUlDASg<Wpdc*xuMp+2eI=JiPkL4w%>w;U$>LU4D0K?-EEzZ{XwnWDP1<=&gRs{2jd`Itam<=Z=OoIT8CmTQ5Gf)Jba9-LiM4#j7XyOu6_^T}#13MOY=zh!f6~R=BAL+FwHV5Jw)ZYR3WTexcFn#<6DKmn#N<+JTsrR6$8X-QyJV`~j!BZ(i1-|4RbCw${1?wwkhl-n|66`vU^cuCXnGDMAEJOI>wP#>bwU*@M`#KVU0QUm)0;pVFBv?~lDh?tuM(&<cfuz(I~AgfqpEF4g8#UpD9W^;yN#QwfiXTqoUi^PMEzhD<$W<1pA(Ch6dj4+FSYFh;{}zGaKpxcVA$d<RPCSkrD?ST5~BfPRK_ZYZ}vB`uy+xqN~V}}L5IyzA3G@jr?$bd%+bqEjOOg5vfHxvV5GNki5`^JaizkS+!(Sj4@(!9cY%^z6kk4hzt}CHi#B$NF_et$;9<`+(9y{_Cs387plCd64ImkG><(EyS``#JtBcq;Neukcb5<v-bd>sVED5w|f7x;2=@EnDdL|A_m2bWD8u7xp!zjZI+$p&f@LP2@(ugL0*#aiQ6VZttoss5YXfUF;b~{h@a__lA+Vb$0g1ManQB_Q7hxcM?OG1#=Y2%QT4!&wV;DwzB(}3#1VN049VnzC<$?O=#D-@#RJmsd5G*}7E*YU9`Cm9MK^+>74b%ir8<8Wl`8@M{wXanH(NFKWHTb!TA&c#lsM8-1YVNg@IE%OZ{j!!)dfBL%vc>HgKl*?@DFRaMGN!bap@M=KD!-`;hOl4Vf$d7!YQv;Lp=jbWans0e(*^+NaNP`5;-oy}#BstBX{cc=`Bch6oGr3uqpq9QX+x@bahIkTcFU?spW(jBNh(O7$SCxs#<GebFECVD|`%ru8j^Pl;R9IcvF^?tM)xo;I21-ZP&7q@UBNt$T@PM3aE&^bu^4<BR=*L313VcUDJeKtJWYZLZz|Y+x;xOX1US}F$GR#mni010&38uu3DQO@~E3P#J%xiWE_D$<+e7^=;M#}8<F5-?mGQEWwFp)G;R5kdJTpkgjO+Y|&%nxaw1K8&zLYlIu?yjx^nLKG2vke^sor`NiRO&YP)0Fy+bW>_2Ar`k+p*6`P@^gs~i07k(CrARglC?!yr|$1M^@7V}Y3Pk;)k5{x(3F3I%0WI}GC|<KrnKj0In9n7ZdAL*(ryTi(cTd6WEMj_i0rB6i(#@dDLLk@uuU%~TWo4zmZWP{#^}ct6APkf9R)=wz5;iVz+smJ-wvRQgB+|;FYyRHIP&QS6@P9Et+$-mR5d-C{L2Tf9ZK-CO7u8VBU2SZv^v#$t%%=_$We**ghU78%6nasYDwLt_xhNNLy5RBy!6hxeBYtwE)@|e4IpT`2g{n!@612wt}W>gIIUbtBu(Erzo}0Yqv=0oERJ4+szewhQh9fh8h${au!^TQ{^>f_=6d%zSR^}jiBI!wp)u#`JEz7J3`yIw4t6ce;`>y|$4WM#igyaV_bYPd*h)G7d}093&u^QxU>3v8-vlLqoZA|tJqd`LOSRY~bn<|A?w#mz2w`6A5|PX<c6_3Wk2P8oFx}g#%+=!5h>JEJa+FYB>-{_qm<J3k+H1bm+3=-ojqDq9As$n5g%!s74<d3%na#~?sFa=Gz4%Y28(LlZ03URkh4Y$7q`w(R{gKXj8>dZ*70gY*Db@#H(COD=%#o9oEew%9J;D37kv(R@$Jt2JWs-wFHWAcG<fDsz$@26>mVC5Z;aXU!BlM1iRfQNy#}P;z+zc_cFsvl`AnHfq&8btqvV!IM)X|-+VH&FBOnkD;9++SHs0(55Sn-0dtGJmmd|hX38EMSrI6FxdPxo3jr2!#B>R%aAgYQgDku8&kkfYONoK-=I#;LRX^|8WqZL-a4B0;{Jj~BuC>TYLy$B}lRh^Er0`3$TovdP0)gad1&v<Wz7`N@V@TNl?Pka(Rx=WjGu1dUQR+AVhI>QmCdjRdAX?K$N1i7T$&D9Qiov^i3ofgJuCpaa7Ie6MvKdoqD?bqh}ae^~#D7OyKcd-Mx2p5Y#qOb<oEd`2h3qR&-5C{{{1cvVAzHfCTFquEYPxIAX(c23&Y0qFb_=|grvoW^YN*Q=_CWC*wxIJ+M_1<Q@T2H?#fCsm9!`->BU<jdDK2R4&UrW&xeDMObFN(cyx)^a(I2u?zhRcP9;$1sK@u{}Jh;`$>XTWR|A1~q2A450Nc`*{xysX9;V5d{ku@+2*yZhY<#_;>QTH!|Rj=i><`$n{^q)lGudbNgk-RTw;;I0XsPf?4n28zyYAD-M||yonfVXmR+L-8Y`sQliC{{#7Vx5mRNJF*Y#UAJ-b%=iOkbW^buj+IlG&nKESvyT#y~FqR=n^2C03m;)C2dq+qDu@$i>2y8lEAI9JXxstG7^Wj5IutZnb?)AUSX$ka!QgrVYoPE@Ip<^DzA7NC69*=wkqwYdC<Ow?7`OVNNp%#CgrjzQeaWnweX0l+8FV<0oPX^m2l{r6T314Mm!ztQ~%CnOsnK=Ui&nly&(ze+uNWew-rXKnxud4ZX$<yTsE^)knv*LPAo;g7|NgaJSrQ&_cwWyK^ne!FJm|sI<R2A9_2uf?`5VOX5uV?N-&|Y(07S4Zdw}tAM_pg+MQFuHcK`+`+(9jKUCn}dD{x8N7jlrF;)mfxL3Fb`S%`3X5QgKespzBY10$9N8;4>)bHLaP66tK=rvzZ)V7gp^AT3k-pr%UfhapxnIy4VVALVoz%15;K+l7n>vy>vGE6yRXfQ(eswEwG)zdU<%FuxWML4RlUzKPXt*nhL!=3zmB0seU>~>1FKso0*>~*d8u9hRRXFUJsKcJ2G)I1*<wxv2>LvYk@;^BvbB1{z<`#C~1RR6Ugav{68ny>Wd~}-;XC@;rk|K*6EyJjbFW2O?$<=*zsAfnr$_hxt@>J1PE*k^RqkIq75u-oiyok!hB-)LOzBGi2^nXxDe#)2ZBEJqXxrn9}5xXTnXUp&9l5s+A261?GN@^D<inhU85m%>XdD4kdszeQ`6?N?EX-Se}l8-Zt6aid)zwri>H(NQKz(N<6PK7)z1u9iKyu6E>AkpFc_lU3;?d8+D&2yL>Yg(2_^qfjh}_yJkkLfg3n@+7^<11>HsuoS7yNKD*gXNDB+_I`P7+t4cAuuo@Q?EiJeHp3E0#$mplm72N9vUyF74n1`s1DI;@jNgBwBix>v~J3jCROPT17~Q5AktqGvNecS>G>?tN5sBmNgrqFOx@jN}!g+~?DRGyU2Xo7C<KtXe!V)-m=mI$-`TD2-7(PdK~;NStS*8X_ucDFt4k?GQLb#46$9X1j`2xe^;NN~)N{Pgl@1W*#WWc=e2yw#VE^dQ8F@gd$khuE?3_ZS=~oKl(l+1WXe~0-R}xKG5ISHYWXLe?5VB49at$h=0=Uzf-B^`-_!n%vC+6PKB6&bZP=danw$g14<tSeoDNc%*A|gVSU{Gv_*#uig?Y>WGrMeh#{##^s2Tyje@Rbba>eF5(*hEEYANVpk=`>Vo%Te4>tX+9rPO+ulNS95Sc`*0~PZau~2wbh%>Gr2wIY4Ye|~r2C$_c*_okX^=++-%Xn{cXRf9qSxCz}a$C)a7YiM~XLK2Cu}iA-16+<BHFZN|j=pDK(?59;kSER(KEHc|2|w8Y&QvYM_3)Lu_kM_GG&ocA+1NML<PD*dyCL8n3-6UY9wL!=*RlyoxcLob2*c;ez8WE`*!5n+Q?!-r7p5WlcHwC%qb|)(BcW#q!!GD*JDWo9gxG_B7}6UQt26>J3c@`>!Sl(i>${a?0)X=u)<me03|F<Jp#NrEjr3NEAY>uX`4U&OHCUuM>CoKXz*VL?3NsfPJARL$iDT7l_$F}h04Vs#MT}eTmAiXykUxva_$B0C*b$&&-WO30Pv6H?%hqTMxLkPjuhgRe2~a&df&sydlF+^g4u1$O(?v)X3s%W6PrtKd9*D&)SY(2{r2n`OvDjt`!(;Ny{kh3kq6xTI=SiYfpTH5meBm?wupX6Pm$&>>tm{WoOcj52I`k3@wTXwopEUC80BVqbj-^KrvQ6ubCFN<i*J+?mzVRl!uHRHh$YD3uq<o&>?ZtA17pKVN=2rSjt*1H28xSZ4t%c8zgaN;VhQXD@aTyGg!)en46zR<FQj`UxD9ee$C79bAn!(~Nga8UJ5W~?p<ul03eQFa;pH9Qh-sy(eJp*nCeQaE{Y^hO95tcDn<u8mzjh-u)X0Zif3-eYd!man^ll=$&5mP>Py9{e>Vjs}*cj<uw91Chu6i2D;bZ9w+E#*hcF+8`Zib+6E>ApwOkm<3qhCFx9gpsXuxTrzaSyer%wvxBhQGxuaxewQKPppFAR4Uqtx3Fq9&9C~!CbQ7O88O1%!eys0`eR3+h$24mAzxcXzj)_#k{h$?xl$U441L<iH8sSEXt;YpO2)J4km~kmMvpoJ!!<faZ4f?ePF`^Hc0zxgq|-BJX&X%m44{}YDS>T3I%jWl$9D5VKSuqPh?jCJJujSAR8Wbc2W^T-iy<JJ5|7MRZw>TL=qSiGlNET6oW7)sfEs-Q3^<bn=})Hn-O}zoCcBFY`g<F9U9y>t@uSeDr=@@SWhS#1fi!Al9C;vB7H~xEV@`4#iQKBWP-6zs@)5qBEtM?1U#mF;LmHF%_oEJxCCB~ZJYD*R@f5Znfa=QY8R15V6UV3>mE52YwNg>ZFBw><(nrwSmhYTO0EP~FVh16GP||UgW4x9=Nu?G+SE&F0qbq6~!tGjY$h+tSjjNJe*3?$scgej+PYp9kOT$f8I`pP3AOmPeV`os94jjxfddEll4t0-O&1yn$;rFqDw={}P7dl#E@EX}q|Gf*`#E+dy(b*;hC`RTcUKQKT27XdEfg*nxIP^Ox43rKDw{t(6f%$YtN2&A?RBXKwq!t%iY7nX(yH6W|dk*JUR6rcC4++SBcfd-UfNN<IjRJx-ngTMaa3Gu(NjTlaMhNA`?^a*-DjEn8UrxH<hxrNo3@kL-PUo6`@vtS3-A>a1OVHPFM`UQ0Ls(}1R_-=Nj{xRzmLrl=9K;o4YDbN5LVma1$#l60ZcO7tz56HMKh@`JRa!V8MY%8yld)ACS@0%^^FTlRLUcyNJAmu4XXdaja<@aso@L!#_pyPnC*ckKO~mE^BkELLT{MZ{*hA)+snKb`HB2hr>je4Zz*;{uOQ8__UbYv{WL;1uE>3s#HYs7^9u9tlwG#i0?{aFl<gEb7bV3b$O)EC+hb$@T7(I(>^;V?R)3{R)<H09HW_1Ef=?!f@L`Rhq6Rbx0H~p@FxgJ<swE=qdP}QlkvXRHoh{vj|IB(lNwQ2JoFvm}FL-&ciaOt0%xd&^zYFc~>uvX=&VIRK4)3GXxW@7hX!-Lq=I^#-$EJ5>NHxnD<EvGva#fw4J`<j;Ch<LFCNB4+H2Ph#1kE4P7hiUXyYx=v6`g%?R;6jOOOW(BIcHzJ8XQd_02v(XduDjlWxz{nUIT+<9D_k{Ud!;N+ByD}v%WgGT^PDtaihdk6L@3I@z1F(lbO&S5l%b8PYF1{AlBGvB7HKM<#)16BNMAA6xAfpW<nS23=>jny4sJwhTT7P*mWx9KgLsTrJw$_2?V75sW)+^|a=XxPFRp(-K7U>aRnvordPnLoV^;s;^qxG&pANxJpIgBR5K@b+<T5Hqy8)RUgmG82ZA)S<!gjU?S~>tnGvrD)0+8GuNVg2RVHL1L(0Eak-s#DnMHeQ=e641Oy$rMU8y*%Ifkvj35=si)a$0yq>52JbQ6*>~Gy`(bdWAC1hXljmqo+1!6gnG(t8{>nl4pwU&~@C07N()}x57a5RV>dPl3IKeP)(-gd7gPqM&O2KBhS`N(W(rCwzQIdx*M`9$ym*J9ZN^D&7znh-M@H;8^I;trGtbqE0vCnMN0cS7!(MHgrqG)%%9M4cYp{RWf77aBqJpeMsKU2wpQ$7V_iSKoJ5|n#t47J@iefOnvUld%W;x07F0@9jb`)UhfgCbokdd<c80&h^Tv}&#->%5N*c^dueX?c1&v&Thda)8u{n#(7aUb{!$*q$v*Q>8-flfkqqRLKMzuIj&FD5ewm)vh!H%Rnr33g?9002OaYz%kGOG~9r}Rqq<BiMZij0(Zbf1lTRTY`R#}zuJ7`gvA@*<-3NDu}l9-DI>_}fL#w!r%YdzYHD66gH&>Q%vozb|V25knCqtMz<#y7U}IeMme1xZGf{l6uszC?^jcB;g)%`FXV|JmB*OF4M@|2B0Zg%_{Z>AIk}+Kip2<xIU(30VSZY;j<Y8S$E9S2pr;nPUaHTkG~8=JrgDNG7cvm_z1lqWeD!K43L1!Dif?5J7+*|V+Ki;Tl}W?op+LzOCLyN3{tZQV6STGIg-2Jk?rgaNa(cocpcdw&tsD>!+#_w_&(Cn{H^93E2Qhduy%97x2Uk8;vCC172jW0aQivD&s0=N@gV~|`rYn}golDH?Y1aQL5*eCtI{$q_mdEM4GO1fHc0@VpDW?qP70?uyaERk`d#2B#z|DBiK@a7&<)NZnyt7e!&E442Nf!S5OdXP4|NmG8ESrjESwctrFFN^f=R0igF&(bLpK_YLuQ)6%V{Cz)_n3iQYRPJfy(Yi+@e#+9}>vR@VCsj>4eWpkuU>ji>NdklHji6>7`dL&}C~ko({s=Xj!*!PlOv38S%CxqS>v=^(%F<|0?dPG@Gl##bgwfn@eVa{8a3j^#xQEL<=xX)}nBD!OrRe9>G0mz=@yX0t>W337p7D)RRR?i^zogJQb~BNP{ayncyQ3XxQWymDD~-1q#ZY9lJm@;nPjk5j6EtWNH;7M1Flh)B}6)<<ug8m^UTGI4(#ZzH!-_YymP_7iveTRbf)aB&=ok@#R*=%VGX)B4E+Zh-S*4!G^BRp`$uf_^4Ejy8UH;`T)fE`+T#<KL@SyTbqIr8KT1Ltd9sU?GbsGi=^PH8izwy&M>>TvV*PcpNaxK&DazeW7|>yS-zYs>A4N!V>BZ(hv8i4rMa7AgFB(V`pqmM=BaK*7+Ywj!Bp~HJ_6y5peUM;YR@`}1UN@VP;km<L7VCm5`kci$vh^7T}+T1HTmgj+{9CtWI)Czf4N&O#`35gBtTszdH735|D`5a3qB4o_eGM^L_lPhZonFrcTikUg?)Zsf&O|PNLj|Rlxrn^p9C2u9Q*hVgd&BX{bYqtQ3d)SK_(2cK4%~{>pfSKOB^qVS=bm7)rBD3_Ou6C9vrVmk;fIK$bw}S(`@Nu1Hn~b`uUvLY9XH8Dh|-;TKbo=a$zTi9_RPJ7&`957$lrWKRW8qsRHE+7%i|03H_X~{;EI7@O~se3Pj~Z3k<IZ53NnkWOQ<77>>O*(n0AjU_K|SWtIjst1J~=+fjh+hRD>FN2NI>U~sLls7#f<6W!tFvR^7MQAerrUit%_Z6D7=TQP47iTu7S&7A26OVc}*exw*Wbi|Ns@)XVy*B9Mk<k@{iy2y63OQ9oKTe4d2<@paw?!a=_U*VKJ59=y`87sJ_>#QU}qcC-6-j%e@Nk)i55cb?ANl|bQizAQf>)R>_zoJ&ggk5nB{Mie>@Fk1^WUv9+p_m&qFpbm!00~1J3=Guv6SbjF^jGW?b5LJZy!9$(tbXP0{*z~yQl^wriu`g%8pD*spu7|gssXM6r~wZLbg%Dyx)$SP*0P{w;c(KDS(S{ZBM(QiaB?3wnaGpLN=BoMRHk{@eV{ONqFWkqAWzNV=JpWBLM7sGlO^M*XKShIYIM>gNgj@`X39n=p#suO=(IiQKsp#7A1%Z{7RAVNWEMs27g`TvdkjsBTDm1m^&p)1diym^-J)EcOlF`34|P{>Y-PSDHx&r}d!R<rwOX^$B=?Xwp1gQ?9Y{!+2ChN61rJvtRY<O4J%k)TKVrwWexl;ko6N0pxhQa98Az5cbo1Y)`xJWLc`u?m|7`9y^)%MOEaqybh3_u&i3v%_iWaO~Md_D*;wD}t#5Uf)w(EXJu=|}<z+4>OwA(%}7}+K3B9f6dN1etfBpXRCAk_!n2XFh(tPA$T7D3$*6p|QQv@k*z!8YKAw(sI@`ube_7`6W$v-5o#<FdBhXl2&gOxwTaaN1t?r|-M^&uypQqIDoat4HvmF6x73ch=~t>b^1Ne_q_^PT%{vEC0UF;wYjPuI)Wm*ztW?<mYKdXo1gH@ZZ<RJMuqre#eJtIFU%R7RgygUOFQZs~Vqzh!cgQkJ<h*Kx<uw_HZHGJ=jrmOIY<e0$?$855Qv3Dcg(3Mi-CdVUo3?wZ1N%jXrvKwie6`Xh{s_7lUcI`OmVTOBRg_4R_|&+uU!0!kx?5%(bB>di(DL#f!R>TiN=gUR~tMA>Kq;zL7;FbJ4pGn~2jAhg)Tn4sHL7+&H~o)qbgv5Z8f7l1kc<6`IRy)=@q`MbdN)9_k=iAoNBu>yJGqVw8T^)C5*tF0!HO#$MmwY1dIy1fBVU6sPu8@ZTlEoJV3IK*DJDX3t(yAz1WQsIYX!teEhsG<?<gfQu<C*Kn)&-6T9@3F~-j2;n+)oxg;~`t8*;dMtUshj407)ph;cwe~h!w=;6&RD^H{ew1I&e;8I(5xLO6`s}g2ZN(+RghEl?yUAqIx*`UKWk(tZT|Jo8jwT}jmQc_zx6Ezye(L)5GjzKS9X9)(cGuxF{l=xu6eowx_g~6*u6Tk}zvN<l1YGz8K6MSrh2*&gKq0~`RPdy`Ku9}IS)waO4*{Lu2m(p>Pz%gOK*F#dn?oYh*B31y^yLnSD9hW)y}U0Cv{opeew;waqJIr{B7pvL1?;zVbI6;11zWnd0r%$+gQmj9Mbo`^5j(9v+1P&OTypiizCqo&4mD)g6k5+AgqSq6nzGnFQv2Mj@2i?vp&O+1b;I52If~-cc0``J_ja0JT_NpNT{z1#x@)jC)-{+D^5C6YDe!U?E2{{b26P&C(BfO%rTW-pWGvrc-Ug#eag~F*>L86S)#e<%8YS5EJ8~&-88ARS;fZUD-<Asi-D3#->N}0DEd|Mx0r}9n`sZs9WPSXcA8QlcrF*k^RgC?0uV9dn?A_dUdyvrjIFAAX<A@>-CTWK<07eQ0FA2$a2XW?-7n>`$<>hobQ+6TuHjBSnz}T8igy(vpl=G_!>Pr@S8(WSqPKRqHA-kc$5J9u4FbUEovU)Pt%{y{vd)5p>{qK%C@^ZcD#>Ne~Wv8c~Le^;}L154zJ8~D#+6!#E+(CNb#I-COl}=<?oeBrbjSjPPBn_30WZ_6lCo9yeFWC9Gsweu)5FG92i_!Wl<&~8sb~<4-HuFr#Xu?`tJD1jz(7o?d^$92V;3teOdPCoSZKwQnnqo#25usEcf`6wC!0san=)$(aO?YwaBpKSReW6CI5%22;r3lN>7oZrO-TlO+TX)K9xV^0Y_BD2?3z06o<~FCch!L!R7)gQX$7u%+iP6wwl_*rC*u7nv9>3~&^4BQ8*K4{FR|xy}A>4Jp3G~&+%sSCdk18QxBB2?vY#EDKp9lP4DN?~cD3B!hNm4|kc;J8nLtz6`MNPbkvTm26&*R&!lmfqk_-g7`)^?TtL{$<$VOUk#yxUUxqsz;ag%fIdddt;P+x$Jj)z<lGSHW$ndXq=Jix^|S`wmIcNuy3%<!JA}w$!%Okf{4^!)D>^r-`#$#LqVw6{y}KZMuo=7m}oj!~`_)6BQHd<@3eRd}@}<<uEW1h-O2Axqy)v8jn;VZLkE8Bn|4ZpuR$GrHI_Ptr03=+7Yy=B!){22}8goim*!rr9=~X*or!t%vu{k5Rt%+-cBS19gmkL`B3nAFL^d^h13qIRUZ#WSw|?POo;<&I`doX%<I026Q}Fl?HmRB9kMR{R^|5iFOwXsbkz-QwLt;nPyiefl8!_Ikw_wlNsw`Ua7VHLfDqG<X}AP!+5K@<WZ#bmDLGyH9btFjM(zzvN2MeQyKJ3)WgbGuwo&iZnR=SKrpJS4EN0wLJ(UmsZ)0&a$SL$HTH@+z*8oP#A4_+UWUPM!Hrf<UY`aqg`CE4>9Mo#8?L%3&2o|L^#*5P^=M<Iz7qpXkkM@zz$<N?c+Mtqg)_tR%#yxy}@0iS*4|pc7tCeu%e~=I8=A1scAC2x8oV=MSL`Fa$i`iv30D=g%>DC4KQjpZ+5x_>nbMO<Ys6NE}{i9fG@Q7Om=R6-fS2Absnl`c3@@Yu(X(C%_g=Cy}ti+mYpx%Zh^DQ!uhN9$x8mM|$t1KU>ju1zWHBcV+4B2X2Gtd({zbhh`8He7Y4%FAPgkh1wKo6)$Y3X@qyOhfI336A~nCGf?6}l)o=MnGh>p6%q6;;lQfmMHvkBfO&@Dxi6(nssdo1&v<tXyBN-Nt8Uedb@pY9NpKdaE2p%AqT8#19ItNXaC<kJD$yF#@dg96qF9ik8abu~zXg2lRjI4SO%9ut^yTay6sqtba*e9;EAE^+o8uKYyf)=bF`FJrGig2<&eIRTyKzaPk6Bg%Cs&^@!J%SR4X4|DXy|S4lV&FmM`;St!hYlVKsSgs&0NSIB@7dR(3pkgUakZ}|6ZmFeTBp$AU!R|JF?d1C{4Ts>72K(@}!_dDQBr0txj+^(JepV(6IsOhdkGT(fGzP7_Wjt^xHtVNg;*%r`9(w=6*2&~GbLDD^qt4{1$o{VZi#%O~<kHlle=AAiRu>w7rBZAK@2dQ+D_u5MK@AdF$Z-`Sd(CS(Jk0?RNZ=q`GD;>IK&)`B4hpyJsXGPU!8HxeZI1;Afo64s_3wHh8dkEizILAMANCe@_qBzsr+p{R8w1&W3#F6YdA7m$fB>N}K7{e=0+Sr4Jrl}W)8>)_eb|syhe*R7lji~x42hX4fGGcYq)yJ2VS`>g8iBw7z^^C4%k1x|E=M}6s9rOfnesQMU7CoEIL@bs!ZU+HXr*zTU;S(lsV7%LI-l>P#OB}Tj!*7ZxPfG+SL`UaJAOHqT+c-Tz2MT9qG#3CLD=SOnr9Hi5&<HVtJ{H`<nN43@>WH-8`jP}=xBs8cV`PL_pTFv}8!^dn^=fLEYh?$fSS1Qf+QXRybaiD<&n^Cw6)qlM!o@d8Qaj>||NqC}(G4z2FAqT)z7l|oeG9_7*Mi8IQ=zBS9P6oO;&qC*CE!LN2;>OJx1m4peLf6Zg17r3F9z;&B19+~Y8{T?QfAil?3<Q<$!G>t+Mkw?XP)Zr;aq<1KL^ZD<HK83>m|eZ<7|SH1Zt%)mSA*wRGcosIJT{E7>(#*{H~{NW6t8w$Z(KHV-UMh1fF9a6PiA$Ug@kny@1=H|2lDtUB4Ne(+djW9XoCo$Rbt8wl-9UIxW&Jb9f7`I#&<{JaZDp#*L!rOAy`2cE$<m&`5{mqLHf%JtFPn&me)vv8XpdCNACJRt|J#TLzY9+e}yy;St+6gyBYiKGr@sCm++is-A{8jqzDnZwh?$lAs0G2v5ateEbLar+u;%rb^<c2K;@$&EM~u;sOTfj7F;1?Ru#s$X;-}ev)Nr0w?H|{HT{U1?=Af1LcMcF6P6u*B;eE2S2Jp7IxI2PEc1+?lNSmjGwfK(gI<_LY^bIU{O41DcmMEcJehzjz)vW^Q)JO#u+b~EOD~eJvu9oxembnG9dGSaFZ6uu0RG^dYth(of#f0K`X%?*^rpeU=^i=r9?zap+8cC{A}}dr`|>p&krtO<_wdqR*6Ak2Nt)XmDh5L$ZVPWLz=hlY;wUUf_DcjYtkbhz=e4c)Tkdfl5#<&rG&bh6{Af&ojirodx7eVCrFjaZ$IA_8-aoHCVIuFTMB%PRTi=VXpocxnLbk>x5ctsI=;zORZw`kN1^9AhOnK`LP7njZY*?GJOxpy!CM|}(%tnm(*{74J_Q}L$!)mt!_-H@ys<oM?&!)L__4UZGQzkQI6qCJ2CT>?Lh)fEMA69}3$-wUvR=b%F3tdUktRQ6G+1Yu>>`?WJ<Yd1)oV7HPm^uv#=;|V6ZQ)?;(n(BDyb}(FxCPTAm)_ejl7D>jk6p8x;<RUAE1ZO{Rxbjb^IP^!&I|8HQ`&H<iN?M74sVFNcNMe)THJLDv!$u$e!zVnq9OFW998AXQD4aU2$GALPfl5_&0Q(p-s$oB&mO5@bxm*-j)q1iqcJih$)S$8{gxU5~MHztpInOH9^WECwPelcPj<qMOI2YBq?Z3VLycX4Np}*53<|EWg;X0kpx;2M4r2V%<tqugc7W#hzqtCJpv(gta(Eq&}?LHbe$#4Qw2YTwJ>Bj0sJA*ADTC?JIof$68&#8`|s6qYo##USTLp%3!LdbSp+yq3kOZ?<8nEtHn(@Ue7Gqz<@=k5PR~7na0%{**Rz)RHNbR~ktQT#AgT-wrc7C%?$t_ba}JXqzY8Py>on=6^8qK?5Uox!MkyJUE%I`Qn@bw}YicC!0UL1fD55?Xf|EfU*i}g@42temRtc51rUZz<44!%kRIx0ZL#Gcj7yoU(5#Ev6Q21yR@_3c1emJJEF}n3sn%%f#?y8tFMP49*hQMd;u&_$8pC^-sMiTs1PQzk=9Zu8q%9rJL1)IdTNOkKT<T}pr-6t?cCU%^ZL8z+2xObl&r6_CiM?BnHf>^xVPE69V;Z*z`D?JBvjwxz<&V8bzz4}{S5AvMqC>f6#9EaS-WS%lz$D7_NzKS$!M|e<ZR8RYy%o@%u&G+Mi+t)+XSUk^V1m|QE^Y+wCMZqAfk;%X-+BYfk))&RbXBv>K2c1Y6?dYa&1ZZ6c-4}~^uEtDAWjnl}MA;~bl3>geTnEG-f!ijyP^$SF%6NEmoY9;YiR+)tMeq!fVONX(sr<E~Q+{LQ8}_G<eN9%Y>Q7lO1E4;ZZ6b80+-V=t=h7$()N>+VLf?{lK40uES$D}f2_)S7i_cfn2gCv|bjab6o(cehb4;)g-z||F9!(z>Re&m3c$~3z-#5wqnq47*ozb`;!dUY&>*rQnkM*KuAg;?+o>#rvq$|EuIvXH897450+Xh34>!a`!Zzib>X`0Qr{?>eQv9X_Mm!08WaLSnxv|3Klm`=k<)D@HXFAeIjP)pUrjY4+mIqy#s31FjjVb@6R+$3y2(~%WwSoTtG1gBZOjWCM0d%+o?|I{QgbF((SX7m}3$nN--2Cr0}(X(&%O3~O$uCRNVhP6qYL}Mb>6~S--{+<#;QB25uNHMKO#YSYUzC3}lbbS&MF`i&)l8GCw<9Y7pi0EulQPU$!OvvN7`CP0RAw?kd)8tjT+&=j{pmF~=j8(=p^GImXX!NV_HTjmyz-B)tHE@v>mCu|LLhG80j-fAC?X?Cc!qy)iN8)OWD&#h850_6(Z*pt?cUv;Z9NJG1*Cc4P#1{qmgjPoCI8iO>|NQRtn*Gb1IFRjNnGwt-FZXywBBtU30VFlHN~7gS;i9Z?&z6Jhaq9TopQ7FVzIRBACu#g4)gKqvuhw$~qzV`v#pF@Pe{`c&+LhZYL~WDN$6}O>_<FoaG#T&~pe8%iR-huc9urQ7xe)a)%epcaQq_-AdRhsas0vJa)aK`0EQR~*A-BB6{J+y$|7^E$GE`MDImi7eEOdS+Uq2T@MH#0h-dNx7AK@e#n|*?wE%2i&rkpy7X-$4HKccPaO#%SxiBOmYJz&TZbbZcQ{nBd(;+LMkK!+%n7Dw5XZOI*G=K@<$P10Ormz8pS8{MO;4o(k^%ia53D0i54<XtppD1MBtqgh7L3_~Cg^OTzMOY5{S#W|g8ui>QJ9uY}TSs*9BeFnPxj}@nlc)(U=M@MT?kpanNU*ZWGzQV-^j@)BV37SL~`d;Q&gI@`dF1qwd7d<S81m9QTpy{HEp3_Ai&qad_id3>RP!q@VAM{4$Kt-)4N9U#$(jA46Gf3JOo5xIQ6I-pZ=(s1Ua`KAjD1AXdXzM;R--1^4&h!Rb8K3nxQ0t*P{4F78Qh|IEsJW7IQ?ApOth|{5Wl`jeVx@QI4S})YD1!JN$HmtbGi>_$AY@@6A>S}?Yx~*HAU|;DgA*M$N#-~gL6XF1T|u|}T%M62<1!qw3x{6O-uKOUjZNe_YZpW>q2SLZNUK#|g*b<20(BI{Cuz?L&J8&6It{E^(Fo~mb2y~zh|G5=F{sobt=x-d+MiN$#wSc0)8h6Ai}i~3j@LO17Mf#CSeOK7t=<2Pb@;)Vezlqn0dbM@F3V`6o?Z8Ez8C1r9|ycrx-}h(ZKRRP@TStEm1b;Z)nl^(O3OsNWCNfd>l7R{<?FS77I-2EL=ju!g#y4DO7saOJgS`LL8oPF?=j<F2fYni)KvS{UGdgtkH5!zA9XRx;H15$>KhZIJbJ41gb1)w*V-M9u+;A0xS49NxC2Q^1!7yE__$44g(5$+cLlnBbi!jfc~!vD$_B_mYAUx{qBO#B!7$L8IkP>m_JVU~y$G9^X5Z@5(6W?FTVsAd#BdtZ7IdJ6n-e2x^Y{szo)KcJthlAK^xVOJJ++ECq%s#Fi0;vFxPn-c1Fh=j^cKZT&COe*b)1&5U)87B)x?|oPsNYNl-r-7&GKXru(I&vQZmVxFxUE(WxIcXe`_D6N|seYpO=n7!0M~+AZ`lBKck#Txj4wMcsDyHF*qm?xU`JGdF~U=*tfS_AdEG3Z=B{TTDZIOkMRF~uzxQ4+;X_bn72oa<gVum0T?d3CRH=y0Eldk7ne56G3p()eHaHiIS&>tFeO){XadMRI!K~CFkmg)#LiCsj;i1l4M3wu33)oBx1X5sla%!EwqEnJo?f4Aa=u+0(p0bQGnz>?GX}<cDv1tj{^Jdvo&SBSn`0)|YmBh}#KKx%J7a@*8SoD=e1Kr>Bpp!ZKvbf3%WGhCA*cpkPrT5gsIMNbzQhu8g&T8emA6n)8hw0K*%wmf$Eg;z3Aa+rloTV3XjjJdx%`28E0S;`rnI;FXogoxqNf8ZDsqGM!SlUQGC9{f9mxko(UY`~UQzc07;>^GSM;FjrZS*7`kfRjL<wXTXw2;g_j>$bq686Gt_N!9-0tcyfU;bM1LNfh##5U}41|+46xj1kAi@}wR@p!Xyw9hlU;5WVj*aNC@Z5nM@)96v@&1VjoZ3IroOuIq>>)EQ*dG+E25RoKoRk#l8|h%oP#HXE#aYMh)-Q)29xMysS3!Lc!Lo{rb=?%$9^+G3rfUJCtP2Qn&Fc(4q7;y8PwxO!P-ZIw$(=>if~^YBH<9HY1S-nX=&$4&)&V^!(YTsl^dee69GsF*o*x8TNB2>fh?XI`@v94aI7DNO8D&Jf_kzOkW;0|ILM+)}DgkfUr!JQK0<}a>k^vx9^UTMgQRBcM2KQ*xPFW<!yLO=)jSflC;JhAKeCg9~$vc4CIGu*09xMkebZ%*5oG7DQ(y>wxL>(zvs_(Ft_Qj1YvE2(30W0)obp>R+$l=dqe!OT0-8Elym5|NSnLI1_|6713q&b9pbRW3961Auyf{2L5p(l{b4O=4Nv>#|w1<I(yKt(9l*HxP<Zq^X%tm0Da7tch?4$MSrAF(Bj5KM{DRsKq>|LyBeG99UpIpx2T#dO6hz8c+D{S@l|tM%Z4jcX*rXBpq&uWdD+9xYT^pB9x$&JLaN8rEn~Ah2Oy;aoCn`#_B->G)<9JC~lz3dzd5D-00!ao(l_K6B1dkgvu`QuE*Yi*qZ4Dxk6>IZZO(C4Xe2AY)+GhJ)P#qEbSxFL+(DJ=X_{j2#3RX%-c}z9u!LCDt?!4sHT-p>-EchP7&*`UI0-xol6)E(C3%hH+{~HaZX=IHX~U5bH;v%ZgGPMqlPXqI7T4>h4L+T2qI9f8i<SP~ec^VS)8DwzJ3XZ<aF!V!|0oeSVwb>&;IRwHd%5Kdd6v6mbyYS_OJJS2YnkF;29=aP9^!>Nj>3vcd40J+B=%d{K*h3Z-H*#^_Ib2Pjhnl%F+wjdCW^Q|WM61g(4}O3cLN5LjCsK@0mS^0zVDF}NB}elp}f;Xqk}pErGvhsDyBOGsv_m|8+vh!#SN7Awc^*eSxm{2T&b5)|M1xR##lBy|eN5U?157t(+uA3Jy_RUD=2F*CQEQebmyaRqB)Zqs&RkIh*19ObFxOd38cSRNu=ebpVZbe>bbVH7g9JIY?D($?MB6>vbMW8WR2?(&^{K|?gy^Qy?)$sk-AtWY`)2Loa;+QX$%{o^5w9wSg=UN|bMa7|lJX^jI>qY`57*P4lh<8^un0=r)gQkWK(E3QDy6TOV-j*?kbejrvZf^oDOzA9`h5xM!#M8u?O&^T00QlR>WtYM+>k^haL1}^4Mjzdr}DnUh2-@zyT!Av3m7o(iAYf+XVEF#_TLylTq-hk*mLgcV-`Gk!WL{96amlU&C7>^@1Wjews)?yu&*azr9C<47vLv$~qo$*L<n)bM+sxtOKB@ZLuLFk|l6mYAnF&e56&z2ur$eu>P1mtAHeHlV!@5EkhJ&Q@;F?IM)lR#rcAPGUQ1Z^sbx$_LzK+O*NKmuK~Nz*k!<vR8F0B=lOK-;B&V))jQCVs<zoOAsFXjaayCRe#JZPiT>0?HX+peSZU?gVg0S(bn027W=!b8oiy8{_0@gt~y?)wlMNPHf+BuuZf6c;~a**^&fGJte{KIkyox30csL)`tkd1<7FgNYz!g#e){8!vC)-+#}i<_Gq8kX8=e)W!h7AbcOPlEn@F#tf<Gr;SGS($-YV(M<%fTB$5w+BvAx5N!^pgbe-Ome=8t7w+-ko0$&r;3^q3PZd!mR#>btqhy>{wMP@GSXp<p4AWp-F>YN`!hlEj8l(qr$gZ_%q1Vq`xPpo0dD|xiahFR*VsH!KkQu9s~<hO&e!$dzmZWEIz>4@qchv>a2MYyY&junVyeJM(>iM5|^PmBNVNWefG>31IB@VHh}1B#y8JHJ!0op5>qCA84yEXmAwQ)Au^KAZ^-ojzPEewG~}LZsAR04H+cSx_Kp)R_z*TYxF8Q(IqVKAD2NaHiSq0%vB}NN~q^r+!pwrsyAh5UPR6ZyQCrfI=AoN<obS%?b}oNhB)Pg<!c<Xrhibn5P5lu4sp++jO2-#5(5msZ%=I7O}EqQBi8jV_Sz<8f*~4ncF|^f&+33qz62aoT&vw643b|Le2gFLwevk0~Wc}=y-#DUh-T&vH^ijCHRircJ246<ncO-M}{q)7B?aE?H(JKU8hK>K)ks}DkZ<_i<lK`-7VK^-WpBW8dvRvG037DMNV*lIFDv1!YhordXI`PH$OU!&`srL>xD1cs-u4$&Q$lLj%FNBS&(iuX}CucFevL*(k~c=F^xNFD_0UQVgi|<^Ru)Cdmh|9_Svu~jR>Us)%~+gz_LkzlhGSlf)Szr4~H%(J2qj^(uJvomMw<kHC6fzH?`hItWHCWIrc^xUl6sn7@KqyK8{UGUY9@fP^<!;(HN+TQNV~bqYD?6<CGF^moe7ZCq8CE139t0Wg7Of41>XP9;GD;bCUwng^7i0%Ug5~u>+aop<AbW9mJHCui`^SbdZ*CV-b;@LW0B-2FU%0F^n7fS#=Qt1w|bw|7jkj63<f+eoWM3X#H<W^7Fre>AMp>kEFhq;3P;bCV)a-92lCxNk*qy*^Q*ZF>@e%6nFmc@G_q@a|ru=Dv*l$0lfqrcC9olP4oh`R(FuVRIWHWEt2~#6;;XEW$Cs!-is}!ZYWbi)8X<m%s1z2wE~{6SO{YJ#NT(AsyaTcX-rx5#eivbD|=N`+MA(~*z*ZH;;zK+l$D(ur2V)9ox1{1gehLYd2Le(Z8}TR<rL5c&N(UHje&lXUveLmQ(rn-5V(5=YnLT+s$5z|b5$HZA4cEj+&kj6OVojYjgt7Ug{gc~ue1G>9KEc-QsTUS*wverFjxrwT7XI?@M{t)?&k1ZIefxn;7>@6h2*vGn5Iqdf<TTrt8`^S;S^3W_)3{9p%p#0UEeNe-D2jKsm`nY?5;x8Z(@>yPAHCQVBk@`YoE^NF{YjnhjH70$KhL8Uy~;Me({Y8CU8IJDxrX3BPX7wd}gGS4n%P@N^W-uWg+Rw6JvhiDwZUTe@Z2&!yF||<P4^N5*{lvvz21U<-c_P$fWVfR3I^p)}wGV`Lo}!x#$3n4$n>1#Jryyw34Cp!TOFa6z5QYFyT@rjTH!1xY$y?U%J3C(uB+=d~qNQF8mQ5McVOcfaZ^ba966z-{%HV`TSk7DNrqc(s=#4HQqtthWQ8v+l(lE%e(PuOjDJyr5RMNXQDumfstRh0;h1ZNMN7%4{MZ6w9tW?r`C!_bXl>{$j@ywQI5M4HwcKYV-@3tCQU~Ub^7=Z5ue+OA7tBDr$)EP0V6oFFs#7-9#=CYN8K@Q(frg!!0czkt(EDA(cfGc*_5h3GluE@WcgWHU&d#?TeQ>B?cO*hYHo*$tFxTKSas)X>!OeIi!eOqGM~=ckcgNz1O~|X2i<|^&X(&7w*&rkqio?|u`sJPoSyB2$EX1Mbw7$8G(7EK&rQ*7{AV7vct1xiDYe|ks%C!YTYUg&k5BfGLbiL(0n{-h4YfN=QAd~otg!V(@aZ<y-isZXy9nx`qI6mO+SaQZu>6IFqpZ$0vm+6%9;LJy(1eaCr~g{%KNyb?5*-Cmf{~jeBeV#@!mnfZ$)gfSKSAnTD@Un!7FvJj2$ZME%@i`0L&gt<p<?Q|tqNkwS1I_-YC=@;0fXfvc@bAzYmRpUs$aXSBFToWqwo2KUJVHccoM*@pd4g_@HXPG^lp2iPqyEYT$CP?+yA%kY*|i}%k_wSQj`mbUFLiW!>ecMJqB2k@E}A1IaS89^$nr@*V(~`67Fn7-p54t_jd$14;V*~nd!fFm(}CI9S<;p`!1RbOA4;b<^);%-*D&$y#U=8s>jq}ha7~_e5N!ZWYnoFLzjMoK&2%z^&G<lg|YE^#>=T{voPm?;XT*vAL2u}Sw08$P#t`s&E<F1`ul(hr6G#1hclxa*^i9nXwlgz$yJ|lr&gt~^Cj07__Gkp;QDI?hZM%B-2-ZkI%ZG%Q{*Z564N6niC&G?w3p_LX}o?MEE(g-4(L?kPZUba|Ht?(uxOr93kq=0oA+b9vAl_TW*%DieuQn}r*=k^56A-$Z>YUy`{ZFYxlOVR!296qEG5lb83A4WDsL?EpPJ0{!1Q$0`!P#B;L0#YvI{9Sg7YH@gds|dA;AC^PV&J-p%=Ce#WMJNkd-Kg<XYis46;-0sTY9mAFbgBtr(!67$*jYu;6ZG`lLUY!N4vj9^2i!_a7@G7#XaKu#lYXHSZMQ+ZVwzvzT261bnq)wRuVqqaIS1_sgaY*GsFL0HZEGPQP$Cfy1Xaf7fzVk4gN7u*-(mWZWtM4GqW-p>CV{FHWH2sEd-mKXj)}gT<p8F*LJjF@Xi7zql!qojP>t#kMIji`{>`RB(53lU9q3G`(VMlNS53Hm2o}rw;WhL!$YpGh)<`Z+vnAZw-#E58yamb8mQytrJJ!%T@Jr!R{n)$MAIy(i9w6yra8w`SOt6fABp>I{`6Q;z16TlFHV@e=i8YN^k>sopb%CKppJHm|#GnGrSe`tRw;(CVM`F`a2Zn9b70g4De<c&a`uJO3z_-K<dJd=`>v;G0t|98aa%jiI>B1@SDR3R1u{%`Bmtl@XBmT7=7y!cPW%nJNjSGdGYZPt_$E9Zt&bW1Nee~9rwYmg8n=p$)4eDsN12AB#~V@*$v`|L}h=>oKeD7!U%j_T6nJgjFFcJ26!#N;K37=RygcMBOv8V$$1`GF=gT#3)vCXgQK;pRCOik>`xgXbIy}*kqeX8sAG9xqb`wGE1_8<7=BxgpiM=9Aearc8mEiYkgiV$B5U6KF!&)7LorL*_{cR)?CT~gEQn1UaO)sqwgof92!~NtIxfiN@s4m=(&b1`p1bIm!7H~^s)9jJZJH#|=YwUaE#O`^C!`5vpi0A=o8Szl`y?teQf2Sw-auKwqneT){;@tO!!mP$V2P*Cyl_NytB_5*tqeFt%lA0wQ$D!64{0E)d=d!iaupjFzg{Gx{mbcKt=}|im`iA|8h4w|#E$jDVf%NRMs!2;Mu;z@VpD=e{%#$FLy3zecdf$F%BC+E1r`3oE>PbtJ4GX)F{H@7Y62;|m?ci7xbd{1XcDv91U`q-95hoT09Y~<ujoKO9Nx)tCB#RT&b$s5K2JXXJcr5l1Q(nxq!Ije*w&9?NEg-qFC&OQxkV#rCYg5G6KCw#FT?1eKyY^r^soxRP%05n>h&#_TJTfxfs-E8+=td#PmDOWvPVMyqRuacy_0%Qs4r~$Mz|;Zpm`=(-_2uz05%iekwEe#b0fY(i6L)vPXl4+tZ~6WNBe?5#7SKVN5gObpD*DFcb@FKrA#z!RZLG)r7nJX`yrGZ&Z;$>qcWI}+SeWr<>B9ZaG!Dpoh@m5z7+)SW}ABFb}chPcMn)xRwQF25mg~v7Q??SjNx%XLnzS^vjLL^p3hqM--H{(xtK;k-17~JAd}|G%?1t87)?S`=w;k2W5s)UOd+TtN{5SeBE9;6m>Jxx2-`p;1;@PiB<7Xa7(`6DOU>q2LRe_%^zU4lEtrKNh`hAz-(tbtK!+frruqX)o#{Ii>rU#&&w~O{=p54>tn=(y%^w40T6-p3OMg&FIFxak(4&oDzb$xw39Y=qB~%z46Mq%dZfz^dA78}NA7Elwn3(hzE+99YBqV^opo3}@c>|J-LIJECzgJ02`>;N)2&_*+D_1(&pgsGGzhau6_+rajS3QGbP8rlZ%sN?nRQ*B^!2hUdO2x8K_+rV?+qg>7-MoraHx_I)NoO?4Z9cexeZt#|?qYFkV3U`#_)AKTnP<^V^pa}-&7lL=?ys)jyDnr-PbJzJiR>=9fgGGW>kjDhfiPx!7S1Nw<7glDEJfh|a^J&dXcJ8b@!Dh<D3JT`;3TBa<C8h)Wc9H8O49BI=jwnizC)aZ#USx8|K)h~cv>4Szq&G631OzwsfIKDZ#+&6$R}Qz=B5}U-}Du@aN9f3;aqLPO8xW-=Z#rO1kes&21kwD&>9x6<{K}aJOP-`%)dNChel8h8+uLy;MaE(0Nx8G&E$D@9Ng~cwh=l&#D)H+(};h&uuJOeIX`H9t3!o{Fp+h%KP8Qx5G+Rw$*qe-Z2UgVa;;e>PTOABpxd!2HZ7dS`C2;rEHAU!Z1hs<wxyS_%aJM!5f8Y!J_|GOWSlCO_>`GIIDs@#v5nO}<TD?dv@ND<HlU%DM+S$x@>H<8nYD=s)5C@VsM;1tg}m`59gHJisaTVt@X!})QHr#9`um;;d)mKVkDktR+|@lbW~HwoIA`AvYnvPSp>68A{+%B;g5-KbwEK+nx^;ye-}TtLvFzW37m1=|2qWtYJKXTje;QVQv7fBbkz?%%b2)C8F7K`*K<AsNOc!&q)Cz0hsL)(%uq;YHhxCSEv0Vp>cP03GA~t@4!4K&ixF};**|Q7Aq(@z+ZIe{Y(Jlp`d%RLn6yUy%M>YEGM-dg(ZsYNhm2X_IvR%F~5}1k<jtouE^eO(=tHL*RkYgxhxc;^d>5dO+I*NLkti_%JqV7nv!8IgV*r!E)!i!KMnYAMN-DTJr-z?7_CBE5eye_f8Cy#vHU4)Z<(^z#uGX^O@<a={Wy;Kyoc;~YAQlQN!ZOFBy9i!g#{y;N3VU~R2X>^JepbsT1>009GPkn~fsOv;Fe`(84kvqaKl!F-_d_rte?Y5_8KU~x$pb@Uc-zPH&tZFdmZNQg3#*-kC@=B1md7yqQS){skjs^PZ5s=S5NI_By00(PbJ}j&@B##s+qh8(@NQ3Ka>g;;m=#4g^e&aKhq03|>+{P0kDjSFk@UePA#_f@F<gVa{giU7fkA12M>I8n*vh4b*(9!u{Q>qTPEOFph1o|}|nT?%Pk?~5hlU59z__0CeZddYSzl|426d#_Zy}@92e;;K*C+wg9?4vF0PYttCZo#^N`5k_%Dus{?IQ+((;4@u^95&($R?WN&Eb36?)F_%yQ9D#5$JL^v(5tYK3<46#(rDh%T7)nV#Y*Z3^i85@f}bYw=tvvX9pSlVPq5B9QkS8*3GgN?oMvX7>OJx{#w}dj;J0n*D%5VwzWZBJuP*Fqo%C-#L4TGl4TZ9j63SVNE@41(L#;NKVP=~)SLhT7R{(EE^>h~4#U)Kr`ClaFN=VhfoI6UjnwZ^GGKR`amrje3`1FP33wXAp96w}`Xr=sYPtZmwfh!sR<FITEZChy8cK@VZb6H{=cPRFsNw%(i0gsf=TDi-54&K;kbOu;FHW6!M9SG$C9U>?`yD7Im=dMOP9EM;%#Kz0zz@T*HnL>sEe$#+PqIPtO=JLSqx;g5Drxn42a8WQXTXxqU-_U5*e?XY2mBw0Max)6CaL+8R77y(EjaGw%ad}%7UTe+RvAuXZU=Jd8mxN*j5LJrkB!)ksmN7Nq$ma)aRix?m5zwr7D;?g49t*+csGnL-qX3Kp$bdJF-36ux1Jfwm&{8_8FL6{AGTM(>XGInW(OXhuE}&hRv?L+zb{tONSP5u+9vLzFy$a!l-XpW6tqJK!W{7PFc_`JlzQ_-NikS+F6u?68KkORKY0hUQwGQLdsr_~tD*OCaSKKCb^#$He<Te>tzD*HI7B1%kF;e(;YUkd&Pr&^}+H-FEjj1QdJrje%*Wrupj1X2l9p<GHA`9F@@NaSpGaR+i?FV`M#a?EX8l3LKmF3g=N=(~Llp+waaRkb|Qq)S<RT0@5VgV6cnVQb(O;$7t9g^Bo1&sK6p%lFyf>I0!dFp_;^zvCb-Ka-J9=*%zoMhHelz}`tiMAm1=YCr_>W02e;G+URN+Y}rw#=9vdyYHv5vYX=C2j{d2x;UAZ!S5tfbRo9%#<Z+<310A_%Iz+HwBw~r$z@(XTAN5Y*9@i1#8eOh)4kqO6$Hr#_X9eg6&F#rWj2|9tZwp{U&2IpmPTT=7d_4L;XPl@eac$q{XPx4o1?T$YluNrzPwe^YF-8m*rj#GQ0nRLFRR!>6FYOI2Rk+<!jrhQ`#oK!#jP16STPy)Iz<bQg+g_f2{D6B=4qezXXglAe5lX1%K5VfY2-Y@y8^KG6hd&#`B7B856D&`V>RYi2-Q-Hi2Fs5>V8a6w0i)KJ1Ll<r6PWNjbmj5)nv_29P$VntTc&yu^zA%pfrk!;&2`MWyQ<!|R9p<HH2(Yg|SsBzm1sL4lFeP`Lg?(xy<jlLjae^<<{OKpVK44qxb6!5Ou{N`ufGAF+~L=4H6GutDfG-oAel(aj#bi-%Cv<<XdEsooW<cn*sD6W6*kQ(2OSJuE1KI#ko!bAtV^K5HcLJUXe^_!>eEZrsTl?z8-<Id8)35Or^$`#A<3cmFa$6f5=pzTDI+;Cq&h81Ix$X~N(wr6A3!uPxe4FcnSk&$oY~ms>e+iAEc!G-#v>0$$0}QfCSS+Z0YiqZFGD;cVjkvvA3EsGob3gfz1Zx(SJ5iTE)ZD33o|`>B=xxNWGi<u){3aB0p-kc6Bckcc6%GZ~-Q(HfE_jT&zQ#M9w8ebw1v+n|6tNkdq(yL9&aPo*Ae5Qy}7`NS?Dlx_Ctn97xJW~!AB&I$*+Aexkn&ck9MFfW&XF4Zo%>O@jhdeex8BK+cJTtX(emMk@oOnP8>RZG4nQ5$(s4FJ>uog%(_&3#e5R^1fMYdJ&W{H%p1X1P;brc(#vmL!<N4jLXMAj4qqrQ^#L8ioD)IJR#3VC0vLsjU|JB^i(NwiSO3NgePCRem2bguc777^CzGZ^bNZIQvsrvMsJn^+HEUDUf{grAUb=S|pIFnF<SHE1s}Tq(%`|d!BaqXB2J^<cXI$J9Vh803c4fJv=}?QJxRDK<(BP$toh)Ik5$lmn$L6SiN9!fFS7(;~UgOC(gTiEQU!UIJr6?6=aakhv2o4+CL*)+=)xLUI3cefY`!~S;I0E!dC9{xrVHtO-8@=F&J;5eMn8#Fn+m14a4Vo@&toHPjP3c!$u-mzfH#2_Rs`5fSbA<RqGBx{@9uRR}6R6F+j~Fs<^J7=GU(dv;|G=yi_nFzxp84>BlEH7tTmanRkQv>hOW~DKEIS-)*!p$Y}&q5r@*?wp#xHTCXqcO9V0oo(MvXi>1S~j$(>hxNRX!7Z?8gu%O0zaQ7J9o0l6xyM4VWunV;rBH<tNW};26A-x#TZKT1lPaZ_w-5D=$Tz&l-HjCh|D&Xg9Ggs|v>6f%iK*?N~;xpQzfjX*8(xxg)F{JW+y$S$YgYw`kK)@r1%tJ!6;sXdgTc|5e{@OGz8T<AoCJT8;j*R<iba*x4{nH^FEGDA7(n0Vz?H<aFRT?2>SnLAA4G^FqzHk`xR`@a(0;n7X+ur?|q??sFj^Vy1pdcqGHtQ?@(g>`PzVm)I;c)9?Z%8EI+e99XqWl3X?h_Eeq5ns&WFL83OV{}=hxqPA$<Y_BB4?=j9X|oo4-~**8jx9vhXO_G_3j1cpL6houHB`YV7grweb&T}cbbvLw)O@>j^2abiN;00uLqZTt;TC1qUnAENJRO^6maAS+NPijPa9MFEazXU<0{)rTBjLcnyFdHVlQRH%$UjdnJ=G(qiJX8r=jKTBIUi5>3?Z0o}O&4g;M}f*rezYT-O=w`!0iC&~w1#6D28eSt|w^;~iBf{Rv*s$KK=*kn)$Y=L-8JL(wlZH>BPF!tH-lj}Xy}nTXGrM`@YWFo8fVtjnw^nk(o_0QYUl)eg=ryh{=NF7%Ddb7bLK5Mhea#YAsW>x1Tb2Ul*ZHj<P1V438#j({tisV!hphINwb=ljZrce{$g=?P#R6~sA|S-$qR<8YgVO7)}wh(YWX54rmlZGDU-m5+d6Go3Mimo};*)a8^|OE+1&`sWa|c<on8?P6%lj|__DM`xS3*iwbC9kdMxNp=z#0<9VvInvAfIvn@$TylwM4YeAlD>e9Xh>7<WyRij3-;thapFbmV;G+X{jc^W95`v%CHoyWp_Ts{s^g~SLCcE%*ThEGfiW<N@=yQE~5aR|VaJuxF>9K}6<qWAwUE&1{*J)FX_)({i76)NGZMd@l!h?=R>*KLWk)zk_>Frb{2#|3m{EnH~$m?jGOWJ<4(6M(>OG{FXwSuY6y0TnU1Xg9!w-tRjiHkd!V1Kn}{>Gn7EjI+3#P%R`u``>PjnqpqB?%YEIhCE1S`xO$b_y+xq;!K6Dkjx=nhQMON(feqr7edm7Rs{Ptkz3`0zkv)6`@vdv`B1Bil-bvv_@gBd=foBDhp?&t<SC6qmUK>D@RHcAgT!P;lV85zP3DW3~7$kO)ndQX}t2fKhc=m3#KAY#B~>h%>%uaBD*{Tmbx}y{&Im~NK=Nz_>+977C$}fkZ!P^^Cl)Yj;TX`SIS(t*l3*nBtXKw^xdZg<G8uyE=*|~XY|pz#Fb{ciZ#tlwOO=l#ZL*Y;<<R$R=1qccILZHd@90imszYVwWz^YL{T<mM*#|Ua1$>OuQVM10098N{G1~f8^rq2twXtRXlK-8HxUYmzU7uu%A`H^uD!TWs;W8y4hJ9sJ^>>E`Lj$^#=VpIg9$yBIO>#V6#JO+;NPDq7|k#+nqhKER3Eym8`J|)t{CbcA4$$CV{Nu!_VyIa_Q4&~3K<v+MFtBKrw?L-S{`!n3@J0V@;Mn*y->pp^Pf>a4o8mD8)-9}OpESv)dXU6(u&y+1B_BiMeL?jx#%ElYaFVJjI`^i*Mvl>KfrR45k=kP22gaHz0qpyHqIH_V@C`%WSR2%V=#_!3zE2Rk87GELeFy^_Nvm<5O*7GB5_0Xd5&qrZ2DAcdt_ji`SWNq%+*AdK|yArzw;N7sk0E8nK;`!+i{vE{9H?jou&QAXvV7IQR7WeoWhECakJ_5$5ff*RR>dFvX||tZ<Wc2V%^j?*JrMf^RMJwYJ>7vj0>bzXAnv%8z3;Tl6W;gQ1b%0^uaS(dUM`qcbEKsnQ2Jx8zbnDsn!s#aox&qM_Tp)%0!x=N(DiVAd9N0QeGz1g-11((Q?5*m0Q{Cb+|~@?Zh#=K)|r$@Z(xXQCoCxGc(HLS66o#bW|0!^JkjIVW+c++NNtBInP22#4d_nl%1N6WBAN1n}l@t$@Fs?JKaq?oy-oQy~@`M2d8n)^GKCSf{5VY;NVCaEI1O3#-gIaqGBBjAc5V;LZ3&1h@vPGmW4${1%$GwxWGVh1dJeYmPE27i2x8uQa%DmTtt$K4FOFhizG!zHY7{(h=8EOiCEw?uG_Q2cICt+0YpK;T(lIx5k(@A1JNqO$dB<%8BWGULjuo;Pd#Qu!a`-ha*BjyLnPvfRO}ywiC>R+_luo;!39fMrCBInYbi%$pfm;&5r?QyDGOStW}%RQ5)zWyRToT28_37w+{97lNw6@O;n(soP3g6jm6`EAMMXx&<z2g0X18q_o#Mi@u~q_7A&SZgLv49XJ=8M2vRojBC?F6nTF8cnd7LMecQp>_nRDFE66(ip_MCHjbjZx>&fauA$Bdu((b>yb8=jX_gf;G1GqYvyF-!s)7#ur<f^Q8X;R1p1Zn%lsVY{O0;;Z~(Rs1@3EF(}u<y?Am?ewqzW6f#tsWZ>Z`r(5HxZX5XnGwcp40l<&sFNv(=v3NwsylA>r0XYp>?zA$eCiTaMwSi*32;e1T3V-!A|(4uuM#FPCLCVmLhqCG*>S2$ftfCDS6jJR%48ED>Y6bqeymkfmjBO3b)4$)YYZ{toVzQwuj6;_lNnhusz+wJkelVre9qh{;xY(}sMkO8#`SHcstP^rEh>xWq`atmeDt)IyR5C@!e>=d;O3SZ1zZ)uJVZV)5GhS6>?TX*)uB2T=E3m*K!c9Nzah3oI7~P!8_VKg<6X&gw>558!GU&0L?V=WjnelXa}Y+H-cxC*67v<A!Xms(c}*}=ui5rq>0TSHkUq?o>H-N=u2|8faG3(pKw;uh3m85M7fdwfCW73v3qcIT<Qx7>Ww5)87<zLi8a0YZ(yI>mmx_zH>RLKQ*?S#+N3N;z)RZ7(Rwah>XX{wvm)rA&5D3fqlK>+nQw`f`i!KDUh@Sfl^dRTShodJU7(+aEHH-Dt7zB<WtTgspIwKNvBqLz}5Dbk<q``1J92Ah1O!EVwa>!`!o_lqPTW^-X6rS;Qb`FcVoXARF=h^$lmjb3*dCEi1^!Y9E`WxME)+m&L@{}Y*k}~qNBOvliyK#6uedc_gAUPuhffn}rX0o}7&Wi_amPXj)lvhfBM;VQ#M25)<A&w+P4&~tJ3|8A-8~e6;T7$jXkKzv-oPoTGxp;HZ9B%6n`W-&$yH@tTdO_{-Ty>0h7P|z-!>WmT5>5c6yZ<E0cg;QVb1th5p@dZJx013v7SN*lR5nFPn|xZN_B|0rGCPh?ip|@&81nMNN(?pSXVNA|pipl}!3&FVL=I>`(1lCqt))E=a+*obUi{5H513O|yoD7(0o~qMj$!rn<TZ8yFC#lU+@!S50(75ybT{|5jrCRV$bG|_mb8a2QKsU>VC@&Es91ZV&%RBu0gO04EAkMJOzy=E#6PDS+J?)ND{0awhPZ9*6|_<tqU)l!_Kj;9PSrlh($=27+$UQU{*bMGTN&oq$+h1}YoIQ~^KLdZ`kzUkVc#eZJT!fbue+vYtLL=@Q2H)v)?J6(y37)Qkc2ry7Nvj)+%nfO-5r$828Bj~+}JL;&2-0sEZr%0-l9%1WO02EphVmm^Z1s8UbM2SLuNa^htAoKGbe=sbRBI)k^1HS+o=%iooWwV-3_24qvB6R<_LHSvirIH`P7ypI`AXW?XbE$k61tuYn{Y?M=$0VTSlxV@*c%&1*BUweEd=o3dZup|5A0^mzgxRcVXW8zUi%4)7R}2*f$wk!4TLtq8(apY_xEb$D`%9UGX3ED#hjyEf@TC#@*o(+ruwzp7G0nNPyToaFth<Xd6N=AspD{tCJL9axRLFK=;OwC7ATbMrtx`GYT{i!3faIAXOm*7q$P&1W|(uQ#VWmr8<^7AukvA6YY0(Kc@0PF1?khUxPdc@&ga-yGcT_`8+)qNYKb-0rH#j4kQbwzwL~VUkL2^dRahJ_dd5yZ!2JGx7YT7FA33Yg-4n@szk%%!&24e(D(AD2+}=B__f)B;x=<V0%vR$u6?(^1_4=`g!CNb3^Gourujt5bz*}9Ctu7C4%EX<lL!>FDEV0cY31bHN&7V<;}ywYB87r7&!ba-w*b9{&HDv>`J|)oCeQJ1K|OdaQsA|_$+rJx(q(Ssu96Iw79!7w`;+#rrL1UFgG0&=I@gtk#Op)|PzHi*vUaIn#Y6yqLr1%sKc{e|2ydawFs9pqh~Y8R)#X;X$?{m~Sv!n8UpU8R(gf+F*%g=aoH^}MzMv|obQjZ}Ci$k1FY^EOrjfpMx%w!vDylXmS~%B?Qy^Vn9#5hFvgjRSv>^;{g#3&XfL2fXI9`(f(u(2q;Q2;Nfm8=spVzUy=eM)cirbwIhyoZU$FkP*57^6rF_)de>4d+t|C}mdY^<n?xl)5yyS&x2Jd*cH$PZ@|FRu1z#CQSN(N*TCU6H4j*od}Rj|S!gQeEXj{7n_ol9jH@`6{QJCpE(!EPbi%N=TzCgDAk_$M*U~TLlXzrruMTqAgpg+vE>nIuK%on~$EPX`8V*h<0p0^3!Ud&V81#Vww}@Yp?4(UR@t8z%YYbhk?|;3-qxBreL1~g3!bRA#OYYKC|9;fEhqE(t?F*)V!9i$Ho+m#XMTwVUeqDM00#RxS(eg<$f3wuLx99&BcAs3&3hl`cAxN8ynr3r2adq@H#rQB<lM0*C62HUNs9fQjnWcqvyKSl&^g<GQCO*)YiN?m-w$aO<&+FxI%eknCD>I+5q(GQXacYS)U0_^8oWd={b<R>m~f3t&^UCp0kIQ0s)7QfZ)tq(hVHXJpFiy)q;2&Z}(*N)1$(asS;8Gf;B`{%DbD}U8p#DQ-=_l-)zU1eTGq^lW5q&f@B{AfSU3<op3|CnS$2}@j%V`@G`Ry(ZYC$MBk4G5*ZQ$7x22ZgdnIzGkt#T3Cx?(RtwkCmfzsjL21Y~cgeIUm1x3%(Jon!2e5#1WoJrB0Q^QN14664tPD6$E!NGJvgV!=fC?Uh>l;^U){3SLSc8Fnx2%eG;q4-CNLa5beG{Mk!N~Oo>7CxAg$L}zUlb$$*|xY|gY5^eXiuF1MjCm10Wp~QZ2@^3hZ{jDUVeL}+&>kC;H;>=ED6uxG4ccBm;W`4Q&*0;Yz#GHyW8i#)U4q&%H&6-Jvoc`Nr~<=a=eLf6IGS|<nY~Y*;O;51+0>j1GFU3*U8p4K^T9Uxf0JUVh;6-xBjzKjs2sESY0YJg1^34fyzryctxDm0rXOVl9j(pa`rY)f)(QY*NN7~+h4}ig__?h7U-wH8R&A5^?yAgP(M3+-Cz4metI-iRAzYD8M@Z`d+}D!@6&4@MySf=s~qmf3B7L)_9G`hu1Tq}{NI8yRBZ(EJ&36XU^RPSo1mvaV!$@l*yDeQRe<uId=Ej_;z$W%OQdhLp*!-!wgelPcZuG<@nn6H$#wz6bxr=SP(d4qbg`Ho0V+a~o)XIJ%!(+g2*pI8fdXmQO;MM7u_@*<T=^<TOSXqd?r=d@XpD6Vd1IED6oiU~k~fver4J{~0L9=%t9CH!2HB7zbeKs2=9c+{W?g2P0Y~MgnT0!MbE1N{BArEO9?!8o1*LP^;=M|<&zi&Cj#+@7l-;_!SBmue2+LvqYCEXBCl;k3r;MW$hyUK~FI(9%+X4!n?h~ce$GVdcI(H>}hmNgizJp?j%87g9>BO14+|jegLuGhgPE_axG>9%XDBnc}*fICB{sE_<*+Y@U{0zrjoOkC2e9j*&5|Kz#DL-mKfaqm~VHuPvk2?tdTC(l}K&F1~AR^_j%aHw%?uV+Tvk*m$`cd|dt=Yu5Ursa(bv`1Oyjk?e%hGf}N4mWEM!1_WuD4D;>VNs0m^|v|Ppw>*_!cw@Z9+v*s3-s3o`2?+cX}BMI0W{NPQFS59@0I<Y}?CP5-Tx+x~IKdD8&b-AqAeNz2)(jnb+{j4n!{Bi!0H5*zfVTUTEF=DJi&|PQKM{ur+vg)%BgnU&@D-sBKTVKqJH_ga-r(=*o%h87JPlQS!yycOS3W3v`%-m}9Q}zhMO$TvZ)FF7|~ku0RuNQb>id!-BYYMdm(;Db7JycAATPcyexJXLon*h$xNbYTS3^^^E$4n|evez;+#h8dAkq%fm@{aYGb<Tr>OQ%8r+KA>#oco7ZF|FvMT2@><Z`D(y@*Ktz_^1-9LpCi(~%BRDyE&`RSqAhAaV`O@!voQVUS?%jj%^nUg2sU1J61})utGd?0@3j77C{Te^hk@z;nbFxO8Hr7YPj{-fWMei69Htg3kyIH`%+74KxKA$j{0WWC6oLwqW0ua<QODsyyG$1eD#Xy(&^%&`KkAqn<P!F&*bA><N^I!ThWKF_<v+L=lX*uJm#)$glFHN-gee$3PGxh|SOk~-&>P@dV(PZ+LX8)4vgMm_X^QPK!Bcr&yT;9b|Q6t7!#sCM1hZ09(qZbgAKmuT<{Nel%5lz=%)C`-M=$?U`v*=glzQZ6kHxN2Or7Wk<VzbA1|FE9Ypwsg++Ld9q{LuuRJ9l4vj%ZFrp7SP?@#Ec2jKLEvOWcCF>zD3RvUr5?k^)6<gb@S7<<jVxb-h*z{PwWl`_Ey+vMOQ({(LauYiCBLMYv`U$itDPVEj5nWm%DcmyDYt>_Ju1^K2-O3Kw5EMoUoEogKI0l<K}xzxCZ-ov<wBzhpwqtas=OzB^{8f}%J6OVLNFn1Kb&xZZOsxhkI2noHn6FF?dwtMx5MfV#xokELDaIDA$3yY4J*s3jnneV#l<no*$zMw{4f05@2ei{NL8O9TsjVUYVP5Tg;C3a1@>u;NNuUgqI}+VaoUn7*4!8=B-CJ31~jMqd=K9Nxrf2yLoa{95RfeNc5c0&2(YpVbB|0TP4Y$Xue8N61syr!%e9gh6fAW4+lR{`t4buRw5<5(XNW@t^KZH~p5y55Mhn-w+Ak(4n3pk(qkTCnMc7*D3;$368dX$?FQZ!vSPIEPr!p6v9@#Y+rT=Vfl@MXk=AhX}qzD@So_4zW`AVA4Z39BQ@ye%3v!fj&zBizThm=A+<r6Ajj?kD2ja{#abG!T4Q5md{SFQox{eH9!D8}Vc*1@@&K>Twee%ova<JiX}gFBSD#!-mz85~tC#_X>-$<{bO6^lI?OWc$=^N>fyxZI&ml@MqZlt>sA)*ri27_*p<T3&9B!8-;)hmy3FFUyz{!~NE`zu5JpY2M+v%%V(-Lr<R_9A3<*Fd`^aOX#M-4pkSE2jI|E0^dHURK;@$Z#<l<Wy@#hCd4R}L+R@v-B0$l69**FWTY=S%KqLL*>TQ2S_AUw00}j;@lOU7;Nz5OTP=k?u??)i=UfMkL8E3~+SBOF_<+pL64&)uIAFgOGjHumne<x60LR&<{F|63k`sD&5fgp3Q<BLY+-rg2`NQDKV66_7aaD|E1;)vNO*1k^&1dM!X>9tQ+JN<2cm>ev7p2x!kkl^R3}*30|KczHB>%0%4CeIlMw>YGAi-u$@jIcWY)K-V<-?x?Y8Ec}{at$8a?JrlGy?q4QUEy}D7caf$^@itOH&I|#CYLq-G!7%OcY-f29=$5pvX@dFd011q`&fm0;HodcykrcyAV5GD&7bP=zn2R>>ko0N9Q*7F2@d6ikWdyeQvgaLg18j9Y}2ud6AFzZO$YtjQb(gGHnPC1C&A}IN=#At5$!T&rYi?G+z`Q)=ZScsimT1MGYUQXfLN!^GBb|!S7R>Lu?LAZJnUuIGkp?&kC2WX@38Ea+XBU*51rjT;>OlamvLTJ~H19wqTNfFQrDN^HGJCn`#v;dXd=p3VOKNOPNSr_HoRP(K_GTz}RC7857$|-)r@=4FiMkuaJu#2Uc#2|)&`KI(eE6wuK`_*D_S9SHIl-yzS=MCV`<cgVA;(!@Yr*usf6Xt6JK9JMAT^kR~XY>`+jcj3_+ai2#Nuat|`&s&9M59~pKy>Qb`Fie4%R)BvkOpyIvSUOY5)xuVqLxDfa3j_sHF|{TtC7ZZn4PAsgXkgBMEJezRZb4~oia$n^(J#YD+(jEf2@`^N^5ti<$=`nc8q*46NN0uSm88YmZQW{3$Q~?9RNYc$E#=N-@<LL$M$%>HB^C?&dWzrB<2G4bUhYbtonGbnv8WXnk4b{Skw)%%s16cGsdS6PaWm(q`egYQ8UqtYNXz{MT`!WdPmij?<g&XN1<iZ7_z+4$C5T)wPVbpqQ#k02cyM(R{xD7s3BOX)<8LX{_G;}QER0DZp%U>mC{oi+Qsw`n<oYR3CbF3Hz$n^rHIPNGLA=b7c^UR@)JN^yhb_wq~sDmC!d&h6dOGW<e@Y30YKb60O$IoJyC!#r$xJjT2VY4K*_vO&|WI7+AXw3?*AF+y(!VW1S`xqSsIey=hMOt&Ymz$=2N6MWP~2dm{3iG!fi_Z6GZt<HZU;hwgtsTF?SnzYl?*~ppSfSnY1Og4FG~^Uc;-?OfD+ZX!7MP`tbNaeC9^(@K8&205O&XID_sVaaCIkq`Zp^{$>44j>iN)Ni1Z}RTLUDRNONPYnx1TmKkg24g<aLKQ;-%zvkk#e1yiilTu;Df%yUA>tPWoNKl+O*K{@9q6y1EP_E5{*Wyn6=n^QNe6&WM!@7VbFz^Z1H=sN~-M7&#Z7J1d4v6)tlH>x!X5YsLsE!vqZ1U=&O5z!O4s4uY6vuI~G)rP3WL<Sb?Wa^MRm(7!7{3_<kW)L8aOl;my-6aX7dk+uSFa)VN`7Lek`DC?8VAG#Gci-B#Ol&$@<EkYe(?(fN27L;UA0lq{cEA&!Gp2prCF_DS;%rIF_YI)KiEn>Jm<r=C2g9FS}4vQs87qe7yv2q^?HjPm>y#PFsdoG0f!7t!9|!b=gWh^Wu@Z>!^o{fDIO{lP&Q87BB&)V=ke{uI04{En`em=AahQ79v5fGW#4LNL3f}Lf9|c``@60I9U7n*e<-(LFz7iHiJ@!``hzly==4f2J8XKNt3`qu_$}x}?f%wr)cUIHzgHTTf7@|cf9b&P2er^3NZ!k^Dy6-X>Tp#@fH);6ij%GOys_qd=zL5%7=inI+aoTmLAVyc3d^yx%!n1NHXmnWOBlNUquuUIrxGefWw=dxjq}(;;`!MFUlNS-`)tOAmh~q&mnzlWE03uh6z!uVP+4C(m;7f!v(BpB7wf=1MHaPXN0DIo1!wxlW%Q3RBD!IxUFeWOx=i1FDov6QOnZ-z%JYH!FeE-s!1%b{+mgp=GH6Xi=`40Uz{&7%$nbij+8obP?Z~o&f($_KAv4;c&yWVqiVzdwS9o%x+6F#_)gy_cY7!2<TYo^T_|7p4!)QkOO9h9Ge<onSp_L?(_Gmj9Y+qQbpGCJ=Ni;0slz1VJQ0Fe2wbu6J;>)J*Z)Y_GOL}50KVTU@`;Me0x~)osLh!YXd&Pgdp*z`2#3}-%rRK4<>a6jrICm4ssl#cYY@ULe8m4Eo8OBaEAvKpA@Hm9vXK*VlCy^Q&-t3N2TcYpZ@h-P<Znf}JppaVaCD@s5h|A_aQW?_BF(Ec=HhBk7vlbnOb<`>)SDGDQ+Zo%V-<Jkm91iZ3v{sxjq$k)PM*AwY)1L%bBBvF)9r8__^+I`2`E8*fsE)RED*PxyE{wMyZcncoE?zzJxDz-4Fx58TGujDIQ|LH7;ADEC@D?`csfbpHVw$Gaa^R46fJnPjk=kQ{iLZ)TqcB!~rFkC=gaU-D1GOwMlE)FcI(!?w^EYL}da4J*1%v>-9@XI|4=_0+1c@kGWg_aFaDNZNIE4wr8iAT0QDn)%ddym9GtIN2&*~#A&I8uPzH-`c?v#&92(H&^f@Et;%Qsx8HY6q*G}txTsZHEF5DQc$#@*^kWluDdEE~P4am0;_$<<4Uq=RGQlG@{(40SfjC4&H%5IA8)6DF?@F91$SC;oAQw;tUZzWt=@M^!0A-_Ttmy{cSGtMrFOve&P?sg*vP!0ft80+&Qfj;pQ-YWb}y)V#3hWGZ)q6bALpoPW^mzQG{Z;z=fds={t#1!{|6sz(1X2Wa=+w{z&}_qvX#syrGJ!<WT$&;wo<mUYQ?wG6I7y^0*JENC&pvA*CcNg(2-mQ0Qsgc^j8;SPJBzXl~TxE$aO@q$CaQifEq8r)#WGmc}!yGj5g?kHmz-ejT?WT6Y?``C9Vof&UMoV0+Ra-ksC45-Jw3=p7t02I~>cIbwKr`Ntz)`YyTXRerM!^+70X_{tExr(x)?~4GD!-`N<$6!1ayVh=@5FkNf_beVhwPntHKm=Jhk{j3H6j#%MN>Yt#qyK?+7MvufLJ1t7>GA-PE5UG1C_phtFFwHK9vAm0rL(8nk|VdUcO&J4ASOt=;`RBs*xf7osL%phBLZB$+#|YDrNkDRy=8^aztu8YKa-TT4K$Yx=q``#e>P5$uNzW^^5ktsNwNMNc&(|@jSN-RvZ^4ccd)1zykHkPIlRMWMvHutlw;G{e@qS&Nm)<FerCRO#16|hou9I$Y8mLBe=ydEwclyZ*ZU3&po^mwV}tt5@LTJK->#|R*%plErW%@~lx9B%OxAxormjXBv7CC4sx{dBlyUX-^p@HbbBCymSVb!ejsXIsxuKhf1cX%nEc3T<aJnJ9FCcbnM?iDv9@wT*wdDqE)Cvn_1jit8k;>jG@$rRO?WS^ot9CT>haO5_tQsMny@Qjt|C0=BBA6)MrRHiIjI3i?vSlQbCcQV|$@Nza*a4gwwTm4wj->sY84bfNLFMQTTEpBN+^F#P_LA54Lut@tm>Ldgo8iv5ktG6MQLivf-J)HT=|p5kO||d=M-U>5rt~-^WEJ_YZ@S~6#Y*dnf{AuE@U`v69>qK5FafjJjEWhMwfj=myGp1T^iHw$6thSltYqcm09g*8RB}R~f6pf72myvD;rMR-GWmamO%!HhY~R{JSK{f|8d5drxvbc3DvM>d=!7SW$)3$NPTJ~f)3`qnjO5%YTHrWoM7*$?@2qEmg8o~7Rn`_L!3Nppj+|7KgY26Go95_Nhn&hgQMxt!6vG~Nf9p>h!r3a=b)LlAD{7Jki?;>B=ID#)?`Fan4Y?x9DjF8N=;$J1_YaCaCMT>*MFe}mSc-_Ix>SZD0^U0jp(esLqUaw?%hEcfmm=^HqjZYh@<STC6ds}ocZs3kK;1T;!I8DlZsHkScuY7P@7)|p$WIr?7L3urYI`*|o1#RQh_SUr(O)mgBevED`VzFkcByU4=SY4NAdVYP^)DPTMLW`LvEb=w0d}?F5HbD*3W)O|z*a&VixoA(6k1@kzoCs*iD*dR^rpC7Dgtd=u|q#W`$$Zr^M;mp14wV)bahG{!MXwdQdv_X%`k>t`;HjImzijp8grmg%ECNBdt};ptNS*fZiG=rF4Te+I1;H4H{HefdFeoRv2U*u_=2t~K=3l7TW;F<#;A_*^aCI=y5XJ_h8n01A4y5eT>!+p8QkKuaofiC4?W$Vt-c|(1{kIUbuhZXcO^69!^sM{@OA(7AeE4yZ2sDhJ5?RWlqO`8SOOrt-YRsH{1aKzmTwroq$0P%E-+xCaVy#jXv1+D>#Z4M5yV;&s9kKR0m9UR_M!C(j5fqdt1nbNry9USvv$;TDpZi0oVCJ1Q3s=nm1q40a$|^0ubgK?+udm0Bqa5l0lAZaM53r++lqSVHav#u!p<tAp$xwN)Iiufi&2Pl*I`6|kUzYuUSR9xV&#5Nm2!BOUfr^wISt1b`IPZxVH`b|;pdENM$CEPB;JGHDcGr(@~st2)p(HlHE~b}+Eh9X1N?-Q+ikba2~=f6mPI%yEtm6QjJwIc&L7n2ovBQ!c+}JI5HTqz0b6ViXBvB}!x(+c7LF{Vi#bCk!8)!|f=-P4@Cn)anTqw8xHYBKZOmc-iI-ZdSGgpp`1e;PJMxkDA!mTKzj0|Hl&X2}lUqY**eg@*`esQ|t$99PxpgFzI8_*sdH&a_<;v}N`le>wQv$S?OAP^GkW;rsHB3yA6<bA`D)tV~&KR~XwT;iScBJrW^fr0y7s<Jc1L<mp+_f6Ot_lsbMPO)-^(_2SwNI<D!JzUW0y<Xwy^-Xs7`~QtP1y{oh6GG9dsgUj!VCB@HU~@N!Apr^DP0wvuNp#z!M^3JLWXY&ViN>Aux#43LwkF(y<s4G4#kSRu26o(E}_HG#gy3uh`_}@0eFkAtAzY;&OkHg8Q^*dB6FRWO_?FNLe(f<@ovV%xkSW2zOtz5c*dbg$j&@vg|f7W7-YbIJ3!9r;cP&UQ%v$6m^-qaM0Sh0tiKDivBb<1Y`yrL6VPG`?C~k&8iIEDn)ZtYwrsk*$Y2e;tPhtks{N9zBH|<=w~=uKrU}gDjX>b2O9?nK4+wmz^QS6<F5}|7o#h`OHIO}|pQZLCjWw7S&o%EdVmr${e+kA^hGsNH>0)w+ppbZ8zDD)yqZur@nt*1uOKO(TT0~(fwGE=fa_q2ZfySL2{H4C=G~ycU8K_2e3si(_7%^q-t-+JFc~b)+l3E{{1=A=vZ-Q)f=P7DZyYdF$UuS8TmQ&@9L}6;zn8voIut9EpOMRu<!tzHY>_%2-VkM#e8OU;t`?e5~*3t5cwEr0QX6}`ef3~5$8y1qH3_V&K&F+n}y7rd|6B93#kHcxTD1JZS-xBBe7S3S`Zf6wg6Yc+2nAa%VTgR^yQxopL13jN8FyA+9MyjBrBBC-N7&_h8BqRx+i-WOO<&aT4L#s3{z0aO9Uz*{xRwjp$9U^HNeLl!se84h#WlElVZTw&&iuq*ZLH-@SxynTQCFJ@3(VuKRPmYo=m2N!cuTl*_wAs^w%Z&}H!scNl{?ig2H|SrDTl@|&+Zs+z!l2$sJb$1!p}H^Cg;Z`F6K0vjs`V6RMBn$du8PG<OB2m}_zAfeO4CDDulUWjT(-e_?7MhnrqA#j&PU#Pw(siikImeIr^Klfdf#=O0iNGwO>>p$WzJUHY%Z^^@^H8>PvxScPnm?Lg28SUfbs_|$cU#kZA%UbJZ}(~D%Si@o12Qr3g#2X5@&PnYPfJ<t&+8d!OQCH;NdjRZ{t7)WlL2Oj4zNwm=2J}YndCa4gX#^G-~C2J&c&EU^sCaE?o5nFGpFX-*_(Fpe;eJr-Qj1vXDt_ZmC6f$l*7EcK#L@pZ8LSN9nTzU3T08oM)-V`ly3<Kts=hHu|vE*<FXk;29Kx&YgZDpoG4ZK-JV4hN{H7lmzCwAGB7M%3<;I(ihUc;e14{fH*Crjl_R}LUFvlW`L|BnKeg40kvJlS6|LEAob2o-)9?SWFi1Kd*+iLUJd5eEFcwGN&qAdn5_o5H9wlS{Dx<&t|lCT*;6qvg1ORd1&%q^j$^YM@svMoV!=4BVc!5G+SE;6G{G#Z4IdZ)?rTf2m($F>9g+A?*qwnp$<{5ql(n&xDXSIbE);Zn7O0c}s9gRiXf$-$58zEYzm0W1C!8Y?@&|g7Qfnxn0xS3Z8sML@Q9$LSXyB&&lX*Ze!`E>GmnT~`?TWdkxf5`&<@&M4WT54oL3<SCVafC5A;Dnyc;2w*)I!rsfjc8Zo-~(gyW;i3^`Xj-rO{a`cIFR~B^mIANi-C~sdiPmh3~>wM}gj~ig>{0rdb3A@nb9UiMP*C1{XC>V5LJq2IwwM8coRr9}^lvW+}4fj>sl76C)i(Lbe``p<%AlTE0xE1De|fN<MFR#FARGgIS73u}PU*dQjL=lC0CPe#CtsJEC)*lLAK&DWn0En4o?^NJTpw2%bNf>S?1+6T}Szla1zeTN^kLMLL<GL;-)?t<=u5m`}CD5x%A9XT^aWDNb?1<!g^C0bLAo2VsxLe6}!oae)E_iRX25194%@P@UrP&aVzIR{X=09$)me`ODdqP#>5j7O_B4St3kS%d%38t}3&yJ@r|g`n6*oMfBB$Qd*)Qjf$?#HINIDz;X-=GYjQl7gw8N|HC!LfrkoDS~)|P5vqOjJKK^DGWrbEs_5K>^>HI4y||p@QMs*!wjNgS6rQC-ma3Q`R<iklPA^W6tRoym7|wL1#jNO;lP+VtExfHX%CM478w5~A2mnq6@o9rGL`@+mscb04vI+|YG0(fIW%@!ET#*4!H3z)P2K_#~8->eqXupsV$l%H>PlLsfQfIZ!v#}C+27e~rH>ZHxAk|jbDYrM=KENGtHOP}hHNGNqeey=Z@^zuN)ToT}|HVFMJs|(7<n<NAP<3xJ+Vtuw6R_<j2zH8%gY^UCsh>N=tAS@3as4oPsReV^8yV5uDCT@!p#z(7hWP&hj`Bg2>?Qx=?zp0^BJOcG-ti63z}1386{g8x#0S1}%De{vyQYrBjQUs|py97FMN>^GPX3gdU9{f_V4Y%67`r+X-@qgMJUEC%T(QySM>Ld<>sauzC>H5ypr_O_bX{ilpQFDR9cuCeujRfET`u0h7^Ajix!_vBNKAt6l|p_Gce^j!__w0G#id;HUf|_14%(z~y3X-Uj@3#|I+sNlj_}Wywdq|<RY-TFgwa&VXw~9Jf;MV>E-gBPi5SXfpQ(!~fdmY?SAzc57*Yi;@Zxjg*w-14c%lvygxL5BG|JN~3RTXhP}6caAjxCOBo$pv`S>qS|DBNl)H~Eog4N`c8PRA=``j`5{I)~=0RcqDTi(-8h^S(9`VqT<r5xYN?+i&d>{X;+NP+pRN%Qi=4{EditY=ktvEWLBhR;V|+B$9>tYG!Im;YjhYpqSj)Kt9(N@tt9W1Vo*r4k2_S*x-mB1@>!T)YOS_l#?X4Cw6_Xd!qlu*WZGA;B02kr9O)xhzN^^S%nuLukl69GDoYKN9|>8+O}7iJGujWBX-EBAZwZz-YEIvvmlswdi+9JtI4h-dKUVJ@oz-uK+aZtqA#;LJfRe0cN<fG$5060Ia|OMGQ<yR9S=YU4wx`c(az1ZB%-Dgo$KCK;P*qzHZ$}$QJwNU+Sx*fWV=!K&b$v0HFZQ0s6Vx<m@81I)?Q9{oS9{U1wXg1#A5f0d*2}0_WC8&O_d)<syLSS1Xs#L6!Q1f!Ngg-|BX&ka36j?`=mOW3ob@pxcmq0$OyX1?5Ads?_C+Kw?Vl(SM6};i1b<nB8}ts(p>d@`Ud@SUfx!U|9AO5ETvz850s5MF?M+V-1ARG3ex*ZJq;;D>%?Vo{k2>7|sebEN~s;O#^Y9jt5&#c9EG3DF?ACI#f>LzJso|YP+aynV`cNeZJE8uxpW+S#~y0VF-q`W<0Vcm@4sHcj=Ge%lhQ(5<lO&Qh7+1;C?npql9mt_eov<dFeRY@RxIrv@KN6AaPlwRFj@sd=b?hR^VcD1;X%A{;k}aQ`B{gBxhOl^!N9l_CSFm6mr(*`?*$aSM=il{C594%WmhhOyC7B4tZ+(^nXncSCcHonlnKzbmapKU_UtPC37<Kw0nY%%Y2sZ?$BPlyVkZ>{<a7lj+QeIzPVO^ucK*M<9I$iuk?|*>|0jQoPp=mrtG9?1~=bL!x-NXrT?wYXGCWigng}EVwk&wt7?5MV~pXMJunZwH~_!cFX}l;7RPb*8;!o12#~fN(bkJ!M^FK&F!ev$quJk}m(Kdq!H@I^{}7zrH$ATdNO7qtNrCwK58&0d`JK0oX|ZkN*%tRDy!jn1)%dWMVS8=mcx`mYtww6RnXnAQRBGE529RWVg`Ez`@DBwbnyqSsoG*gXJ09vaON?D=KbVJ>toO*B(Q%fuvFPITFfVJ)L15|bWGRzpCXn_lilXR5y(pIM)4lr=wOXT#;=$&ED4n#VCFw<yP1=T12!f+9^g2{~0Eki&5TgpaxGzh&OO$40E7^|Hs|$~+s03SQO;7-HFaR7hJRT6r1oB`wO2SZ0essY_kPjsY62%OnvN&i4gc%f~8Hyl60T^ROz_d*VK*lCtjCC#q##ns+kro#RB|)YRs?Y@4o<96Xu_2ipwUB=uR_8j3JK(g~0}kFXbGbKWBqI?0P*cHjpYFW!SG~r5`g1SssSjY3S{#C9f`fnn*iOy%v<i2wVe$<kuvbN6y;vIy%$-*4H_<V~BoY=$$EU42+yN9Z?I~FtgY;y13_IdeY=8Oe=*utgBmo%N_`72hz0L8xF-FM;Zv1gDzOV5Z=`NCU@6gUlP+`ZE?NkFQ0KI9-rKg>^h7D>i#n<}zLo7X(J8kWP`?AP}vpVzTI+zn5Bp%Uzx9UKTn%EH4X+~#fdl4o}xAFFuCCG>Y?+9X$1IZO1_%GfaT<KD8ovW3j&;HqDhn~vCnfdUMl3A6HL#){jFucyNTfLeO|10j@Z%|pDJMJrETER8FFO2(T8%Z7+3mJKLYXLhLJ7tZy2L6XfjjKv672+6+Y{%0&Y_CYgd}?-1CvSMgLVw_n|3m_jK&i_IMOIqrAB{v+U=Nmea74CSxp6WpDt$Dkbh&0=eKVjy-z`6m$0>ljPR~_8DZQn4_d&5ttRnEyvQx*icvN;WUpmx_EH$iO{_4r@9yE}?5>UXpQsTrM;QztmQkz#I`VO$Y0b;&6Jxs8b{LQsQGTgIdfQ<nMJDz`{s0N=BOLK=XooyPOy!^j?fLVjl0r4kuUEfUds9CkAV$?^Ta%EI>l8Ia%4HMLyh9wc0QhV;>7vnceC37=C0sDC}D5Q<MKl>7***vK4!P7^w%;L0wMOgFh5UZT#4z_EX+fEEm7U9u&ub<m}B$*<2HDV!LAsGsW1EZ5;JHSk-STJi;v0&i1bjk!XcwTk6gxmeH!6CF-8^Q@Z5(kCpSONt<_BeEYs@J-{3`N4=ZoK<l9>>&v2;uPn<iF4$iie)GS&xnaEHVWBcQdRO2-_wACcwaF0EK)W$Y!BUlP2c=l)C!+I`p!4oI#3kBRHem{0pC7x>pALoUjEcL=T6hBejGqlD|NEVI^qIvvG{M|Fk`wcLK86+Kamm!Zsw$=wO!_Rd~_jxb=gh2*h;BU)8&{Wcl_;B*ir$bXDR9Wb}wNkEghNK*-Df$V1O3eOu;(0Bx(d*V2N9uYzu9!&Qe>Pl}5DiU`|))W%)<a(nQ)Nh0Gwx-eh4DBJ_G4qPZvEv4v;pe6J`2lWqEnDtSVwSUR!Z1UTZVP?KtSA39-EHSt85PiS2wJA=~x0#SAcMp_)5q70{u$^KJiC$(*#5&K^C}|Y2O~7J>C{`cA&&cA^3o_6nZyTP`72#9u4|d-Rco?I1dT#tSg=iBPi2p+{U3acMNle`3@bleq=7tq{xl8ihKHXckOjWOhe^EJ&Q7G!+IY@NPz-Nx+amzxhgAK#Za3@D2`Dy-Jiq*hikk1@~A*69T1Un84ez(pP!ci>JMpLdu+^YEe35@&uI=@d>B7})R-UQu35*X_V4Rt5+Sp)Yl2uVYE4>%u9hNN#MKoaF+65%_gNp;WiV>$Dti`y2wIs7yD_<J9^h-j3MkJySSq0SEe7>`*O)K)8CbxeTw;JrSliMe|-^Ou-}9BtWe`bb3Se=jb-PyyT2JVNUSN5Jqe9_yKiWG!EG7f+HovxNuwky1RN23fX#ny7Yx{5{;eN3j<=;K+t444zto(gndo;li#UH+Y12kgeq}pph1bw7RGPXV$rMi_KMqi}jIBKB)rjtDELN<lD5A0)Irf$vAamWIR0_)>FC3emR$(hX&VG+6nR&PC1~X0nYrjj5IK^ax$ArVe(~p;+bA8!FL9xPiojnme@+@oSoR;CLL+KMpbNy@ovsvZc#FPD}H)SxwzfT=#g#pG3YQtIx-|_y)z5QXJO4PviT6(;V$gqz-80&Ej3Zx0wpFcY%$=j2;w>Bka*Ex;Rk5EKyei0G$f9w&xA7vHx?HX+KhZmCm!+~4!B8M!Kgh#9oTBzPzM@qvFsPLk!a1+!j4R5Z9uYmvldOgn<l`?esw$TY7w9vlAHJjyURQM84A^|D`ZgJds6;f<jk1ZIi%8|Hy1}fJh>Hnt1GG8ichhxQGIxQw5S+I5|pwJY8lKDe*rYs%Ug|q-4Nu&KImm&P^KcY9GM^Ca{{k9&ryqfqZVJkApv{G3YdvFkGA#U!FR=$;1%=&dQOl#gC6Kn`FmX86U1*V0a>)y;NAd_(M}9|piQ&w(9CiRXonC)+IPXD95>$;822%oA<}LqPpuhL&Dm7~zYXS@aih<7oVA@J%{@%0E=DmT82N<>m8(f%!fBU)&3F*t68*4Z-!`n(RD(vylxfJ;<Z`G-E8k|xB5?QqP|OVsTO*(%$0zE+Q2s@TuF=-#XkDo0^Pz>4;tO;7ov_dZK&)DqTq7>U7EdV80$T;9MZDSx7nVqUL1#8XADUAnrE&xEuii^3a}_o$#uw0Tj<?aC_t|R5{LqoFJR+WTm_#x!a0+UMhOZoo?!5Jtcl6hbO41)#TIsPJb|*LOp(a%z8U=&+s-bLeHa&{my2+^rWb0=XQ0)ZDq??A+_)Sva<*&W*{*cuDmr}w<s7uj;nD?3d&6f=C@hd<+u3I`$DBa}A1%Q66^)nQS^#Kt8fU7$X3kj`IWksv6_YjmDvN9WK4aAdET{(QgQjjcF_*K0uW260)SmJsQiy+*n*On><5BWXQ+n&D=ZDX?-S)eu1$eVRZl{-b6q4>B~0z?aL=@%oBW6?&R+u5?98)^z|b12ZKE6CwOs)+~OdT_?J`x_WKom7)Kaq=;Yv0La@bvfTc1jl$4%R(y@AdEeA_JzpKb^CPWCSwM`N2_?A&SWY18Un6GBND`V9EYLfAn1@K3S3zNoXH5r$p9vv6GZ!9fQhqOKE`jkbp!c3IXO0lhE~DD0-nENKV0<F;GcQqBMr`5qeF&!dfJCY<#U7&{p_>ZK<mni!R&`%+A=I#TQ;o#AZB-Lh5ViP5z|@SCY_bLK>G2omX`(+W5+)ZG4P__7MP?(@<H)wjo#PNuWd}J*4%i|YE1*CZ0+5?=c-zqTXYT;q?Y1Cj;SmJenH2}jyE}>*K>d<meQ&E|0bwrA_jUao?}<X`W|B(6dP|=^MwUNh_TlN^OrMNV*&fA5!ya)$&+VnryMQ}nJLzOZZ}=6)uK}2;$qXNc0*u7*Eg0e3S6MuTq`C5&2S();AT?pPi1L@nue4q<WYZ)jcs-X#`!P52GSX8yo)-SJ6<Jouh)y#TzL#KpwD2mmM>&e8Q8GhlO_nUOk7okDF?xo@~WSX=IV2(V^3*FZU$xmGI2LVNc@Fw4A?(YIzhh;br_+-fIudOx`GymBL>^-7`R&;^M1TR2*Q}fu3I$5o;MIF=Pu?EkcY9l0O~SJ9^A_X$5TBa2BFFUj?kD@A-rIxGw~hAIGeFVoct#xsl~DzDPsmog~bnG@M_a&9D1{>HS19!8vX})M}wPf0j#0G@GCcZa%LMFBCcuIkCrOTemZ3m&R((-29zZ&uj;v%NV7B4{9Sf=W&kp^`W>j%7b2lP@QXq4{ed}{<f_MJ2Ah>aDixWHY9j^IU+u%46;;sPQ?@GT3BY6lAgjbp_lO%k>S{jLQQSHGqPMkumQ<N)hh!Bh!P7)nm>GDN6$u}ZQXei)FqnqN1t(*B-egfVH<aJhN<6`{L*eba^ZR`WVPb4JCDkAH^u`B9uWNGh@lf}P(O$06I!8&!J|va7i+xehxpa#IrYry0NEVz@7fgjI?@U^0hKJI>1NZQ%2@VbJ1^SZmhob3pRy}sDdaMP*ebXZDqgL7WViY_9joZ-5=@B;+U5-ullJ5bhO=jA_4+vp@L3NzZN%&j*wUKdx%4~l_UhwX+tErEW2okf8Ad}RWD9aM82GQzaIzfXD*Rb60-A#N=fFz(aii^GE4snobUpa_i+n@#=!?0D{{X>i1nMm9U6{eLC2a}isPAX&^ITs?~{<1Gz!k|T4V`(bTMX=lsjeFqzwV%q=jxETusYXIV)-p_#yYsF3g$JL->;cqhcPcjRZfMw_gEJ<lnRq@LzfFYH_xONfIN8G)8KeSfL<{I^50w?|88`((jW(`{z|7*e7JC#H%w=e#*D!Vi$gV|4MmYrq@>OP$IUYOfcDxxkM@k(jVO~OUEH*j{Rvu`D1{E^Y4C#BE#$`7JgpB*c5*|hfQt`C^prc<TUN-|v^Fs`AUj()xCcuo)n|e(K^|W}$JKTNzWhqYK)YoD2^BD+rS6XhjQ!~=(hswB8@TIaTioj1I8;EQFl_3fTOsMoH&7JMi30qJQ_#zfuVW`@UH49;@mGH}ujkHkc)J9Mu;V@U^?l!k_Sm_#`@IX|r3i5PtzB0wZ2>y|yaL-qg=50+(Crv({T6zwJXotuB!$7bD{-k7jc~Dtwld)K+(BS9XVoRs6fy_HKJ328yg|4d5TK-2w^&)<=>t>wmoZJVjd7=GxN)?7L`yqA%7jc+gyFK7@c5hOp8I0N*Cjb<4_athQ3ja*z;Gc3r&KjF#ot*+Ecd9#p=8R?IgYwoP1^JXw$wd}n&Kft8XQa#nea4eG`JQke5ROHxp&)Yjz{H_+IL(=hC=qgN8#}OJb<kOAp7d_H&B0qp=bCdOnbv3zU;2w-Z=cBd$6oD;%%RgMW1-mUc~e_0U@98n&V4MH8PzlC&IZK!&?D%Hr@UbK7T_NR%W<MO-_k9zx|U1K0eam#d}CgBPZXz6?E5eyw8A8BNq;%-%Ug2W)qMnhDzgp3F#RHWTV~&4aD`^w`7^O>c%2eoO`;=>u)r27pobZ^IVA0j8{qGbRojY|xBJZ8GxUU3YOYw~!LlTg41;`{<Xyo6!eG^Ls=L>2{Sms^2w5b`a?1(w;cMWK7m*sw@T%Sxm^g&@fyTQyLbEDW{Ix7M1q=-nGw>XL;?xFFGat_B44xBc#<2ncdbO(Zf2H8`bEks1JFdGW)BvSV=9Qxmj__20WMFfi_-!$S>p(}IVFyC(<l7zVzUb^RX<Zg<W|Sc6;60}2B(sYT9X1W*UI63Y2|LO3CR*{j#fGIT_eV$$rB#p^NLY4|lt)Law%Kn+RehOQIqb%`l3&rcI>kw=**ez00UZN4U$_7k07p~Z$GTE*4(Sj)jFLU%A(i6`Ap=$s4)SZbK@N~2hlAUWq@?!l1IRK$?1=ihdTkt4Ez?;lXG{{pX<m{cs7GH=IqtwuFq{i9WID7h{v)Dk=_2uIjaHdYJIq4hMnz;$2a6&JV=0VwN$uiL#%x0Eju)Prl}SX*#}!ZiD}n=cNG@t87RedN9{{7TST|?|nvPY+C`Gi0t~Oqdn<};_ic`|ez$Yeb#$Y@vgxj1?F!6PFc`^Hj$PWRjGha$Bpu%9lgsxx~ulhRt9xswc+iPhP(rmV2Ynk#b`BS|=WyhgX8^RzPAAqF9$y_zC!y?E-6}KqoeY9DYI4K+15vUIhWZ6^TQDYqUr&ur-x9gZ2Y!`TmFB){+ye_sZICG&w>=0QGvo7RDObit^{wL?<WSEsp5)4CeP*_NYTn%roUluAe>t<lKlAMN45QMP5ZpK4kO17m|>4X8?f8A&Gu&GbbJoSWsf^b+Yox3ls#{KTfcp?+ZmB{sWt2^>rf9DH`in%<8POmORIV|TLgfVnC9(mea<H6@E=c#cBOWY?0cdC^Ox4M-R=ll+M0LUf(00z|g*$F2SmhfAtT|<=ec(1C1!UNT(zf5wKW+DDK>$*AXIe~C#s*Hvml(*(rALyi)#ULRDn0&_bNx5ST3ooB0*Q-T;&7jr@ip~JE`tvUjVh)DGm%zms@ixO{q4%6fkMBu$w{8>0NAW{QjRzltzrS*Hi%e8X!m5AgR7QnmY`$u~(aMRI;0lDnUX$|A=zrFVh7RL4c~O%Ok9_qFGV0QjTAVazU5HPsNKU8AR6nQ%5X3}9Jl5@jebXJDeRzL>;ULd*#YAfor9<WTVJfD^;4s|q$)it1+wlebLdE4AI5eu1Wr-_KRYMP(QkJyB{(aa{pNr+PzeOJ$!;#tUw0MrEG7I0gUUB<jq1kTyRBkzR9fo;DVDEExNmpm-P(<o+NrJy^$0d*~AK-zI9EU+BrhS#DSh<*XvgP89=l?1M3cJm$=eavUz9>s}5s$;8C0{nh2Myvzj?nIKrYC}KeNBL0C%C#3exxH012eNkafWQTKOE9SLrrNqkPfYWegmiWIIB<@wXu#vI~Ez(znX5Ka>RRqPq^Z+%G#fAE;az=J5gbJPUjJq5L4AK2Y!U`8l33`Pg`h$e+A<8Y1A10O3}EYUhXIm>`DA)K6#ig^YB_d)9y6d;J=x=UxVxz;c5F-M@>8Dht|(tw@C#+#500SXxRAwqG(SntZ4~~ygrpXY6(YyiD}zxmU0S-0Bo^)FLr8X+&P7eUW(mIf=OJpUkIEsIT^`R{JnHb7m~Rv`C^GI1??bl8{7(D9IE~i6S<R1P?Um+j(h4%S^#E$l!NH{p0cgUfgQ4YT{f&ngr>r}!ni{mF`PrTE-+0UZfk{}2<-)jt{Z>i7T6}Ml@#_b#Pxr8*S4-{6`IYR;DFtg{?ja<TzZ)jtkTjX`ydC-<eND>1q|!Rh9isy5pzOOGdz?if8%SP;wZW~_WXu#cFMX%v(|8NT#!7;!u5rZCe4&U=b0)9H9+BCozF!lWRS0(+`Q=9SdS8C^^JNzo-02+<?w_xT#WMNrJ9q_r;g9>1sLt3#NTIO7nhPaUTu-(0RF)3UWqhm+!gWUh&75ik?Z2u6m+)BX4DDBza>r1iop&F;#h8J27F%L#U^-W8E~Soi#Co_%b32P8EHw{u{kq#jk*|aPufN~b59FG@P8jKV#S%Uyso2eqWPUtSNn2_T~RhhQN6KXVNA%Q8Lwc&&$O=6a?HQLGiI)1T_~D!6b#EI(<53*Uc*vEH5lX`R8X0vAzOgCJiRUO>I$^vda1M|IShd0yBZsj8T%{WEYV*#oYOs+jDcaFVqyf>0`Zcc_ZU!Q8G8VY4RMVLw;w;a-ww*thTCB*AYQXRk;9m#_vl)+Io|}>n}v9?V~r;U6&x554ax)3>QGbSC@n1zGL={s6f*S4Xe&tJz!iHWAc)VBOQdX-__MP!^-u%U>9cym)-zw1<bTolVBvZ=<U3ycgIeC;dYQvE#E>|+gpGH9UCZahZ9K#a+k)P=EpL(p81i}dh}%&NCj>8xYXx<pn^8REdnlX}5j7<E#wRpLI+@<<%)T3Tj9u-9CP=g`I9xv&WQNkLa2cN198??ja86>4Q8x01o^Zdyg8ys41H_;@8>^1SFL>0snA2n-Cu&rEnt3M<J<_iWBSFiJ3Ab>*8yE0Qn(!qpVtLTV)~vwm_EM?GK-1GopSkz`Lq5YAq6=*L+yHU~1+>)Y(gSx;Dl+u`AI!ZQ#3^*Q5bgt#y@<#zx7c)ODX>6zc=*6c00_zkWK;qXD&g(<a{?+S#L5Zfe=se1dY+Pj$}4!whG^9uz?uV*ed!6mnbYMdC5w7~s}nmN9-!8k24X5B7H95P8rQo4_!^m*zAuZ<Cskr^0~8P3V_`xt<e-2WoysjSeJuI2#-3w1R+%OOCeVJDJC+YnVjXdd)w=N+sL|>qJ;57_4o(9cag&%qf{<rv%vvQh=~vnm&CaQ)LPwTzpVf%XGUbk5E|rbuW!LDupTwAx+<z-|)uUR@3T|?ECi2<Bq4OZv10qdBh><>WsVaP;{=vT_6VozUU;A5%SaBjnp!Z~hm}Lki9py&^N3rP8Fml^QIkHeQ2qGHb)MX}T?}f)co*(M(guq{aYF8K_JshvF+2xYJ#owvXZ6G2E#Cwa8B|bj#XJPQ!2NgaC>LE02Sw`{^azvM(FNQMb^2>>A^jl0s^=z9V8q85Xfer;2Xeyd@Yey@7WzbNQYx4XtMn_&Di!~wmnTgZxK)`wJ`qjV>E8o%BjR^L?W|xVN`)M25bF8z(YT{QZvFGo1-mL#5rNqL?%v6@%Txj^qYREjXE6D9&`3Lpa1P<;IP>6wjm!=pM5_rH?^J{dRWn>bI6l{=}BJR}P(Zt^o{Js_sqU}~m**1l^t(6eZf$RaYjEu<nKOvQ>pa;Hcm>kG6deUM8V&_LJCO2P}a|}BUjER;P8V?GIo8$nIfORiMgDVt<NSY`)shcj8wsY>x(x`o`J_T50AdiSjv~kH2{zGsw0L6<9);xlp*bHFw6U@1Na-1!P!!yG%Z7U<gBGcjjfKTF;<=u-89nRZySXt%?;q=cg))c{uIsFJgim<UGz-GdE+w{O^xZn*dq);=p*+*q&_+EpwUWJXpUvT*QjXMxpl?8PDv(GZR@Q}B2AjP*s@|z;Skfm_q`_aTERvXC*SpXo-hrvHPE0Tta813!jO1r{H3P~dqvN&0WO(W*ia?s$+WP8um;)~VA2q>pFx$ND(5ocG!2Bm&}ag65Cuwv9JTq2^9z+_t~M6B7ld&Z(=%4yH6FO13+xSotH<F5?7D#8efHu}lJrg!$=I{)EL3nJ+nm#5N|(Jy9&H;4!_uaErr-@F(aUF-M?kV((y`InwWm}(K=G2x};>XPQ}4@&)^o<;~vczBhEqf;wk2)_t_$&AzQen2?xa7}OLWB1TTihI@f5Tk<+5Rg^&5Qm|ro!<cRsX_bR%++xn>F}1wMI-Lv(cM?+L|;b|@N)o~&kLIbtu1tEA&Qhuox8t1H2F0T>-0SlMeaZ!EO~UK7<KMjJFMZ1;1|xXPk5l;bxQ9rt;9W@arQwPVSwX@4FZxQ^o^!#jMWOt8x@0N-3mb6YW;x;2(A@Y-oVH*a&$cpAHQIWyoQ{)c70(aK4zkaiYtv?Amhu5%yg+iVJCD>woiN>5gXLde8_g#3Eh+`MlJ2@VVh{o_pUO{>B=OD$VnDz(ib2kx&seOXB?y4>x*eAL0MvGdny9ig}U11$nwk0D$XV3f}C@5#TMxc<p@V`*oF(BxPH`pv=!TQ$pQmwR0Kt91PS(q-~=TZRXhd;&Epv&j+d~df6K1fR?HboU!?qd+K5(XmXb}xsmP(PK3Pf^LQJ{xec0Mskd+Bm)Y--dn_hBz{41ju;<JS_HGX)kxAC!)Hq<FAEaxwTP&|w2@5S)3&x}QZXiIdVy$ag*{`w~!jmG^xclFmpo_&+S`0Bf=`}9csD71h5w}vjQwb!?{q+Dk0-5=SMWc5i$tl=&13n<t;56@`O0L%HY3aE(e<&&=l$Ac=fq87Ei-nI#>9B~XS*SV#~^1X+)CQL^N3+y4W>~;pzE9>gR$#U&+u-&+bk@@e&nWf)85qdC#e_J)+tn6Z}-*@~e^;KwZm59=DsllD3U&KR`l2CI=C?rCda|z(+6a=5_pwc0T3_TjrO_2=5kz3_ZcMhR8{2Q8B>p%N4#fn3aZHORI_P=T2s5c8S&mI-#f8jgicS8AMzyU^`fo<dnhw(gY{I0E(vyxLy9hr#Zy+Oh{3rYlcyVUTQvM!y&RbYe);Ae14svAbbw7y4gS>)&n%i@C_y-cv7yVuh+IYsJxQ>Q$YK@{CRfa_5ah|7Q&I<_$ExuZF`FKhRdwj1S$R_?)C)g^5NnWmyOWHI0vZJbMSw(~k#PhK2TrX1#Hc1mkeGdc?mN9>uFI(6MqmFaWXl~(Y8XbJyIHanOziD{A%HTeQpc9NWPVV-+^Er<61%|08$y7e_|qGLmcko#38Aboog!HzcQ6t(W0n6@hD$s^cU+!|jId+l5@MHh7v(#*(md>Kd8$xxuDkKP<w-rb|1hx2%H&7>axWe{V7v<fkGzj=V|65z!OyjZ`~p%&gi7kdL(n$Y+Vw>q&`mU1ED8TB6g$rKOMtJ;|h8Sba1vHN^?ru($gtpvWH*r*eo?HHafHqz(f!D$$j@j1!~+!ZBh^%7b4^Rs{8pMrAusJAQACM3-*djafAI3n2v<a|g;g0C+>76Uegmg{X&Yyd60E4f^GO|rdjmwJZjgdhF@`}=+HyCK(oe#P&<9&FNKJww>fN8Qe&&Ep6Byxr4E2{zBB`>rUXe%mL%;-Rlew<z*b+t9VdYu&=o;C9THNU(VM1P=T#7fo&9nT(bI&w$_J*n`h}554)!0;4-qNhQ}j7*xbXm0p~t35i?S$1+H8#h*@qv;XEw=a#E#_FjFr$OB3lk;$g`DW!3DI?~ePdWJ5AVK{UrHS#T&U>m)x-){BH2PsCQ-BUVx{)}c@6T<R+4nWrkjYtyGYiy+Sph&}4;A3ypA5D^D6B^oVpg|&2S-0sI7Avj-0;!ITe{sC+c00+3;Co6m295eA2i@1H$FSlkk&9!{$g6I?U3Eic-bW`0SO>~vR*p1<V&&=D!Y)|RDktikn4tY3(jt+N5D7wr(on%YXIVWM5sF$X;J6c$TUjJqE1c0&ExYg`;d7oL4c)z<dALDBwToTYCKFgrgzB%-7U-x1&ogAHGQippWVykpivtta;W(sYabK(vacnpOpm(-{o+NmPXGG3Q40D`n|0L#~RJgCQ_1(wkd8rNf1V4qBo6w@frGkgcUi0!^RnW+Y9YhL&>ohT#?%8Wpxs=P#i2&g&o)rMJdk-1D#D02suR@~N?-IQ)NQ-+J5X%OQ{xc24r>|btj{p%_uCc?|tuq=lLaFxOI)6;4M+U`4nee<_;Kzm<Pj?KOGDRCKwj)t}Le1}0`S*KC6vA_K%Q0F$Vd0N(8ngG3^BH?>_cefF=Ihq&TU2E_o%vrlrzT8AHL=kAJ@+48&BjVzr8V}&w;R(1;{d;A&@8W&@%~bH03ECYDpV=P1pS%4zOqywGR-$Rpz5Yp9aaR~?Fn&EMNWH<F+!7^G7)spRid0#pEC+gJC|&&+;xqCFRh}A+PJkYmg4jip@3crTd$eEzs`=y4DY&2f6PuFQjl<GRYCjXQikmEv6d*nDtaJnA&~<anPN{e2`i`zE;`FfVhJw%NVwF2^@ie>B%nNV#}H+SozH(nr7}2Xx|HFZXr~8={9YYhJ^9u4r@kTjd^GiW#<}J6iA%=fN0*?LBq^52DYOFTfwPDpNKcqYNpA^;(`?9P$M{Bq*Od#9PAtbdH1opcpZm!OsIEJU{gpURW?K$FO}+LYkDUB6r9Q?*mz<ozvYh6Wc<MEvaDgR1z^gC*g*y=`yz|u;+}KOxDG{zrF}tN7yZeAiJof+_T9ICdiOz-qTgrB1d(#$oF=Y!vMtWWT7h1tF6PFVK=aX=1_Ml^3V;zH6`ps9~8Bl>^vGQPGvlR%QXX<EELw6j_x+AeskI6GL2~R0HGRU^&mF0%q`qL4nS!_L_)~4boZABHlWRaFD4BJt9ZEEG-I9UnUD<j`T$jKH>Q&!Lg6JgFEQ;Ts$>-PK*(u1%9R2t$7Lt6b{TUyjMet$%Jv|o^eCATO&0c14OYK4IHVsV04F|Y;b<&YA?)p!n?C?BV`HVbLe3@OH!d1^-fe>U*mX{mD=<cZZIfQslPLiigp;G^h=gnK?M-UJT+^Q|1;Vehad@e1SWvoM}D@aAziOa8@&uc2pc*X1v2^DUjeK8f<;)eW7sXin_ztxK6vB0B#|E#jCu^1Zi<V=pSfG}K1a(_B~0%CVRAVwK?7QEI(yx+<&a(tYo=*@eT|jkn>FpvA?8+e+0+v*&0RHaJjT1Q#_C<*$5+fnq30T9=;20nOM6(Ny(n4x1rN-BQhude{R1R8U&PEP_`s;=V&*<@TDqofN{#tn<qb|M5UF`AIEJ;AN!8Pg(QLH~K9FiP*r2Ct4mG8YpCMg<62D66_Ox6w;A_#D2mbcVsxD!OP3^NbFO`v|}y$4LSG>nEURO;qpmJdY!4M)Koe`YX%<RG}`UR0{Y$t)E4Lzc0q$^gsGw)|G}B@iQg*P5F9X3Zzz5#K^#7&Ai0qy1B)0rlkV;Mwl=s8>m*6mE0@MVJE+My)zSjYbl;&g7-h64U`?bIn<6LPNL=`JqmLO=h!onz&X_IPR13Dx(46WS@ImdKTKO9Z3`A{O3LJ!iWz4$}BZ~u8nMZuXSK*#zHyL8tD&D<c2@xz!n3+BDb3_CbG@Szhz?#;Wt#5QdLkW529v>I7(}?@RDz&1K4SP6suaycTMO=ks3+^0e=FS8Ng-iSs#t829srJ_WzE2|=jI8_*Vi?W<Zg`%+WkX;H&{PeIEFU(PsTCO+cm4^d@KxpoR7~fZzmT@URDLi!Y=oW}>SSrZ2HdA*0?*redT%Qvu$*bFZGd=FR>tj!eYyc;qeb_Czhc4nb;hJiBI}?NoSon~6DeDeEBRfZm2BseT^2QLQ`zxC67sKk&}Km0WchjT_fp<drjbhULXW<!m2BkL$Xjx-<4(SZ{Q7*OkEy9~ll&f!51DfbuU!H2%9RHv+105C98Ul)&p3;ZY57l>W92@tvfrBG_KayRA<n`Fj3yiI#HY=!m_bQ8U(e>hJ&ZZT-Z&?Us0A%pvY_PurO|-jVYEnm-Y{#x!OEAaC61^Pn3#7bIU*Oe!o_yL=#<u&OK-;e2qDGYUMSgTeFKaBUK1{|_q^tkJQCtQK5Zs(I|pXBN+qxILRzWknF%HR1zNb9k3Sm_`mM;frh5QpRc+?;XZJT|DecWELrm{mfvc*pNi8rS%mnfBMnB^r7tUr#gZ@%d#rCzR^7t|e_b;|vCe1hEjPSf$%_6`9{K(33?)-C-Rh%n0-dQ;b*)k?{pszDl@k{%5=a2}3pwg=Wzyjy>2w1cC&KyCh4DL$NDe2`px+H!z?cD*JuYHxTB^Ub30uTUxtOpjFLGD&*;oo2mp?2!p&S;5Nn$i|QhD}bTwI^K>k${2x0$4pP9t%8fy&?!LHU0$mB;MFYEx}1}?pQ^lk#5_?su&SQ*j`+W1-!$ou&k^2hA22KoHlj6j9-C)J8LQ!3C`W-R5e#8@xt&~%!6l_L4K_ZU}E*7ZFzs|w*E})_ur1VX161ULNeOg7CS>C`9+elPC=cXFyh6=jNPCMYM`LW&)NYEH-)7$oeYpR#{Y%(QV?oG$93~oJ3;a3+7vW2db{Eh@RqSvaDuCiaSb`tf-%bZFlG!oo^;n%OwJpZ(4L>pxf>>yhkr}(Rx?-|rSfmMygh7vDY~1YNUrvukJ=G&jEj(@&?bZf{%~zGpF;ua!3fQ9K$qu<n)+4?5)Wz~Uiov7hXecn!g$+M)a_qNoIJ!g7ae^6$<UiDG5~8TuDDu2u?5vr?ImS+y`FziU}ZK5vEB=ll%Gntw<+@^n^ch5kylS<#Cx^MPuD`ExlaS0&`Q1e6axxzISDAcO`{s-aS#rWpa{8eQsHJNke<c1BfShnlNE?XMMgyhyQjZn6|R=Nweu~ei~~xr-6*<esK?LP!$JOW0J0O1i2aG57{tB%a@P>6PS1sKIU^SPD(=PIk6{u0_8ODI93k~H_n^(n$v^up?_ai5d{jj6XPM+%*m*k2A~J}z{AmHIfjAdGuoMyHf(K3ay?1<`h708S@TmJ6RJDj!m0D^9C=~5i=>s3k;FG1r-(f<QxhW|rX~ed{1ce0p5Be`^KgIz%0fYfM0p8ctpIi23qw;2Zz4QK7?%UtQ*7&AHXk0iWCO~A@yOyon`#wY5+{g1=$BZ2`9L7WSPWEm6Y}@H3=Wnm`>9=;>ym3>n@nU*4tRzTaGSUFjMu|>_C**|c=3X~!t=qrt`D5$9JAbP_KI3o4ysz!dsqCAd>6lD5)B9U(UT@A*XN}VnFaNOds$yfA#QcQ=4o-**hlmg(ACTPr#c$m>?{G1<uUWOVyM1K7#$4AO&(9MxbN`)}uYGUvHkn-w1~hCEz$n1!bZk1lyqSo&=j;EC=<lwWxU0L0tU2+o^{Zz$ru(Y>uig2IEV<K{wXrkIo*tWFgNX&D`fRMqTC!Qo^llpRfs|`w3Uf^=kQ^<%9@x^2@|Y+RWmP&?CMQN;ECpB=SjZ?12+D;*6<}GwF4=Lsn~egr*${a@^W58iB0l17`d%92=tKpGqk({kYQw5PP$eS(7_%%~fHNY)=}0Xk5GZONF9hu6D+Zz!1{LCx3S3MonQ5UY5C$p`tmTKUE5%~jrIHnfKJ8_;@Df7@rz|luEmW?sD2=_vzO0~lTjq63Vian5VwI9g2OK_x=-_ZVHYG-6LL3Njpprpi$82+}kY^}_V@*_sh>8>ng+lD63RGN<r;V8xRmNP&ie;@Nop1n9mL&=?QMExK8?gugBNVbE3B<Pj+JlEx)-V%wv!4?4@Wqh!a*v{FW2!-f7AIU98kwQ7o{L(b1cphI;xM^bhK)&4%rlwGERPflg*dYo?qnjRQq)JnlNj~M(TNWURk5a|Y*0!ncX&yXiBSMzM4j+l1b{xQF#;sux+u6lt^h0~0$kQbu^ynXM1)}_3jps%<xxQiVW_3F%5wP-nyBdk4*@_Hs5*~Gq*ekLjrUgM>|fnKT;=0G)*ctVfd()JoSa+|Jf?Fw!3UHobzf%h3l~735NQoSJR<1eY(VaX7rv{E)7jt?({(mFk_aSX?{p!x2q8tuiEhUa^5L%RMGF$`nsEh(Lv`0P*bhiNBi-^*g$y$O%DuW5Y{E=1nx-43ju2W%B#4YIQ`=h`w%5*EOyAb^Kj%9{{r*Pf>}Ez?Z`_!ly)9njr(<izeN0}>OwLxn#<|_xo8oGp$%y~{yG`?(_MP5!;^Stv>^n})sh`{X78P5=%f?mD$K33O&Zck9eP>?&-aUli8HL2c8nMaXY*>t=#@-Un`_@iGa&a&D5P$zZCo1y3ld~;rI=3%!J}>TS@}_$8Z>;}uQLn#q?`-(ms)~t;;=}%$F<Z;_-p&*k^XyK}$M*P5k*^`=ekyXi9Dfrz^Ko0-TyA{2BmMim%z2oJ0V5$Flw2MUrfI5Snsm5ufIttJkXVH=50MIxhsVj)sVW!|BE-}oIbgbr<VMFNwysNsV^J9pjQYUnU|76WA1q^{GQo~DP*pAz&Q)0wQdMZO*eK*;5m*#ko+}KCRu~}|&gN=$lG|=@+cbtmhX%v4Mn*1%mQ_g=OXb}xtPKMj6PLUu!QoY=RZJ_FED@?hLCd;KeAtPetjHCgk7xAS7~ATN*tyyuz<pR<^zyF4Dl0xrCIkesQdsMi2Mi0tBt>&&B2^|7W@3d*A4EhxI3Lyrg&Y<lGHjJs8wElj63Ry0mOo=bu@NiLnVL-#hJ`>rFqzRbP17`Wh|riO7FLN46LCl)kqOPFZeCQ#+|>ApCL_Z+c!)k8M@(*dhHTAv2*x|(is8o8D6v^FjE<06WeeT{bXc)X=e9(=!K2w4e;ZChM7$Z?jDm>vy5{?sd0nKS(U>?^hY`jC(-K0yA1*i{GV<}<?O+0mk8gL3g6(W>=LaAaqTdy8*F^~KLGlbQA|#a}2al_$w0GI5A`$=q0)QX^(@+2y8jlF50(mUXvK+?r?gNA(ixkQaMbs!Ak}^P}m~n=I0s;geAOZ|R0H#GyK!l--YlHQ_*Yj*7K#y~a$~h1+=?;cwWRfU&3|wIJ-Efx%V0@a*qoiY8O;OWM*f$RHMNAF2ei?>kg7CTFjk+PoV@Fs9G^$-cw6QLD+xdeWge1HOlBX8Bc4dmk)TvO}A5B^hpwvLfp&e%z?t~PMAL!unoI1iBC=2L?@*BmHC1a;m03}C4&CZT_!D_YoZ7l>Q<ND^1yO1-p_Q|=F$wHbw;|}*XuXcQEN`}&OhcW%w(BG&uOYPghmo5@()KNO=){=t*(lpY<Jx{~CjtHTnMd1vw80`Pd>mXAs|5Snv$<M9lE~We5@RdA5yg3mEpfyw(?RT!6$;7~immnwPyM8tVpINGn`VtIyME1H&0sW3w9ILKncm^`!z|~)KjM!6Z)`{@>$x_0J;cOH0W=vNr-tQ-!9Jt7D@A!I(s>phc#N%gZ3ksDbXBWoWE`MR!T6pwIHunROAc6ss7rK>ss&;mYR)D24w7T&dnKR?L2#|HP#MM69M0|%2uxV(Z8U{49<rWWO4%Q<o7&GWt7&7slMoqsf68+bmIcxzOd&k3`CcFXIxv-_pRO)0pReAc_8w`{~AVj$BjX@hjtI`{<BBdSuz`^}#U^qm6@}<b`VqohlNVR%1>aV^q3&(3RBhunef;=^ooY9Yq2}sWL3)KDvb==8eqSzg4D#fB_N4%p|F+rJnYPl(co^2PQrKm3_4Dr<R`-j-UJD3;VHkD+iO7N-rqGVoQMpRc{-6sUrXy2!!Vj_cgMYvH0;_0$%gH3niDWs(a!A!K9cJzXgmAc8$M}|@OQAiJ`e_O3?clTd<GjShL!}5A~U>Rrw+7a&dly?2YCXL0f(r(D}g;<~VVyC<)*g!SF5lx5V0!Y{<-8y#5GZ%av07!~HtC^tP%VZud(9lGJdewhZI7vRn^!#gu1F&k=wkOx37q8{oFD)|--=pV>0_}yW?PulniDMRH9FLel$aFqs#BM`z&ttO~$FuZy3{);iFfs2!u!=l%p9`Av=Y%OP)Wl-QzJy<<_GgxOS9QW@XV&t;IT`1gUBy(n_}sTYdSs{kDOUM9jYSVC%7mu{PTQDC-~1x@C`XU$&Py+Ot<tXR38KJcda))rUbaH(U?>c43jqbn6Eq!-&1%d6<eGhhixH?@O|#ld=(8(>bE0YybG0w&4%1i9|1TbZt%XGPFhv5W6uB_CHJ)=FUgqJx(chQzy^%+5*KPYs_SluVz%T}_T<RWK(w9sbMhD%Ynii8SfiocD6vJ7Ly{r}Z=h&gy%z#)HrWNOqf1-V*M8k6IdL^*u=S$l_FiIH2P5Xy*>am)mh(h}!lc0y)H<X~NA<Hi^1P(OnIdl+7PQRl~tOM;uI)(45-_GV47S+(8pJo4U)@{xMYBIGxV{QM~L|ce7VPY<%C=jg>Tv4*bvYem6>A%Y&E?wMSU`3xzvEyo!yX|#wV*A7&WMJ8rwZGV;B`je9+i{#aS`UhIETI**@|NPiPH*n69$BE*tp8)*EqRZ<I(I*z&r-aHBHB)U=>3ZMP00)Py}NIipaQ^6sQ^aWKd|YWLUmy;3@c;fyWkKI0CkWw!x*U#Es9Ka`RogxU_>s~wX-+}R0Oa9Fs*&zmAylf#2nqEfp2s$MDXwfEGQ6%Rz0B+dIPke+fxD*5u`^`r+opRvyYenlJbT)pY5s%wr@7+^{m>aW75kN-aQQdr5<+rR+dZZ{g=K$!qHbZMJ-|9_`tPlJfXit<dFpSk)=tpi>06N{huTv;MEk6E{)@gemf9dfe6s7JEemcUu~@+dz=F3U^hyJZZt*!ltoiEpspm8S&UY|rufxfwtu#(Bv0G8S-HA<UW!JV=k)tjQ{yXqAwGr%CpQjbr^Q|Hg1yy(=omh`oBqN&DG^v}HVR~HA)qA~awXI}c^c!_+HyuFL@=P;rlBP6PDyrvE`|oOafJf~@sJtR!r%%;*dFjsgk+#F=SeWifXX%JcLiW3cdcy{4&uU>*UtVG(tS_FvY2riXz4g<anoeVuAP2-(i(}d3y7&1qo(Xg;U7^UD$ZsWP{P>1A9K0tav=c@v$(sambS;V#Kr~zM|&%%zkrkD#d`JeCHt&B-j+**j6lH5<R{k~gg1yb)BF1XgO&X)9Et4f#)V)Pya9ulXk?6@O#oYX$nS}CQe~wk+Hkoia$!ubBw=G|Dyu9NBFFOt*?AJT5H=33<;yxk=G(T9>8V&x6+t+J!C}0mh{@DJ5te+BgWXX_qAR7`eK`)qam;YYe1v;)Hx3II>Sw@E-xra9Un|qniwfM}Xz0#5ujIR#^euRRkS(q;>yzgJw@=cjGXu*tGXU(U?n7TR1|ywp6TQLh-57v416dxCS5KzQ5ml%slix)}qsv2|?{-Gn=UWoPyeGT<cgA$K9gQb%zqs|}3fsd5p>t#1ds-kNEu#lbBFkm0YSrqQxBi8187`OHzV;V|5a>y%Iv(_WXjd~rCcSyG%(PWKwCs;KqcKU|u0XHY1QYv91@hkE4E{rNa`9S(cvvwGjSPG2s$!ItYBv803MDO2VzQf^=22{b_f4(9gg*lx|72-I%5WIt_rw?h$xShcfhOe}pMgl!M#T$^|0^|rGw0HZ4ODb_4L#$591R5@{yS&LH$Xsr<lK<iAkO5WCgf&ZiJVSsIZu?08!9MnXSU@9XP9rB0nObmuccSK_gU?DBWs;sh>WJnr0Pn$t??zf>NHs?q;+%yy`g-sq)RJ4b+sir#q$kM7GD9cHXy-W7~-Wz@jXvr)X;|z49gt4up7B1nU5H(zn~?re}ho~4Z-<+vBro+J|xQTHJ9n(|D>MisRfi;*MfYbxhuMPU^7*%4sRa#ec6I2s~L=axUuPe#>AsZGEk7Kff)(DbS9hyEQV!2PHL7#A0@u;N-gq{2;fdbH$gQ-uEu+XzM-%MfUY-X3IWt@NcQ;GFd-wEUZ6I~9g#-^7fnxq=2R00U}!f$<G8dDey(^`%?rv<0b?9(2B08G;{tC5)zLb@B_x5YCho(5><TE0MMd5pC9C%!FS~d=UrCpU*zW4J%sOg3p@4fu<^gHPzu;as?M`-_6km!TPAel*DXz}uU~+JWxQ3v)mfYRD(MAwq7gYK{1*nz??%J6oHi4ULAgn3eBBU6q9Nts&AJjhC<1=>h8~wSg%C!Nx1iJNOn4VqREg9%O<dbfr*L)z4Ojiyq$p_~{FX55}-2TLO{;?s(8WMu!RJ^)=5F`@-_kgDHR&2*G0u_x$g8C6CJCF8m?lYHK3pwqw8$n>vwTWZPc@FL1bwbxGa9FvCO1^7=y4|dS(FJjcHaXUDNIB4;Xp)3Phbt_)Ma0UsFQu;o-4pNEb!nl<L>IxnmC7PA@SCKz1_(=?ODxbvS}hu??NbAs|9TV%-JuwdX=muAmEdZh%vD}^krGh!N3#vf)qcwh=nmh-E6NZ#0(0~FJ1hn@`p*kD9FIYx$(qT}SYnf|!RRkck8NLLjOf+A&R4kyuYZC^J|(?fV7G7pFNn=X_2(fa{pyFk*U1iJP%9V2UXgTH@^TG`%KOwqn(2jKq?L4i?`Dz&@-*|I`f>r3#H7m*C2XF;IQW{ypo@!D`o;XZSUxK9+};JN{&?r9jtXgy7<h@(`wP;3WIal5d3tHrJGFB%U`5DYVdfJ6szX&r%hfyYW0jnmDm#_Q)^N_QKoL|Gdwo6Sd%gCCPuJ+=@s@?21IS&yoBx3A_8kU~!6<Qd_!kQrG#zMsi~lPEk)HEsUSTad&s?flX#bUF(jRWV^SuvE)|qZrThQPlR5)mZU5cw*>o_n|Pi0m7!&Q4LH{j$S@8|;5q@w_gn(Fkw)`8*^CB2ISoJs);qLyjaK$d!Hh+|2V=Kz<)=x7e*1YZrpL@e6pzTQj2V)h@n-wl?xmNEg+1wmLiyaMKbU_UT>8Qr6HKOBR}G6=Q83Hu6Nu-o8awk}_o7@u^f5x$%`)*<fqE^`xPWDfhLVwB`?yHwMWP_w{$k>!LgThk=S9lUth);#tto-33ZO^Ivpo8bpk)ySn4P2t*cJGGG5!i~D``vH%};8}B7_!t=uzI=YqwIJR4Nu`8z4g7K9N{M?w_4SbZC*e~`?XDXoV2hk%$PiEF+}Z`{bH+IKQm+8(?v1SY1se8o5I;g;U)PGXAXj5W-GJzWzjo+^epEyyX|Hkw?EMGjR^5)(`hP0_%|*3%WJ5#PEzmh`(C;fiubysJl9DYYDZG2{2w>nGKr-Pwdkgg6!PK@V@j8a^wdpcCog!$*HJ}3N4Z#@~5`OrE7u*ct$SQL-o$i6aFO7JAm!1XC^)wD1{n+ar7CH++%|q4}QtkhAGIwu@qIc1;CoyvNwS|{7DtC?3RMGk7h2Un^XqjIUd?jM%dD6IcmkpY<Xl(}pXf->7RZIt*{)YUgk%Q=zjj)tktQdKT#5GLC#IrvEjBmT6z?=~1eO&QyPk%tPW!Yu$*ag5;++U;d1(lHfe3xh;ZE$N*fv1wQj8510<VQ9gVUnxWC;db@)ide)i2+F9Ungy5VHc5s3gyGn5GISTx<^9G9^QKPu7Apwp1CxwBatfkQjZysOlJ+-TaqfJnBjuuDr5-w6u6AELy$-!6=+fk;iUgp_#_!-^ILx)^gTtPwd23^(*en{dN{$#+CdnmzNc<JR68$+IllOM2L?9T(#Jt|Nd<0>TWE4J0GqgAmLdHNAb2lE(-AYUxGo_!10o@T%uE|o>wDD`)W@qpWZHZ0-bJ;RZkkEx^)BZr0RVRii9OqkI9iDSG;cV^q6j%?j2^N@)(XT;dKXxq_0iB6xcG>9PLL0P_%G(<lSo-ZtF2z|9NgZ0KQcaHV3`{I4g+j}$DdsaWWKb^CZlZoTkTZMSsABW_V0_RVAnz5P^bm#2TG^y&g-{igbdsEDLO_3eJMLaD6rZE|BUoW^jAB3!v++YRIxWnWK?c}aTj?=t<A=qp7^;DTZ$Gb*bQ71@n1)@Zt!c-Wf;#)6Y=upd##$H-JNP7GQ(yLT|?zKkXHiHq-uWtgmR*^U8)Cs9KhHd=n<D6-Au}S$l{!d(Y}UC;tSZn%w*O#FibnTM5MG?Ky-jea`OwYcvnk^Zq{Su30S}$NH)+RL@#p^J0wPf_wuYz5&~(hh+H3@4TYvTCbwXhN>MM1s|WTZ3RjgauDKU3j{nq;*X{ZLCW`gIh0yf)8NAKoB+^&0Im{ZMhHfK2dO#=97~{`pwlIA#<j51el-||Cvx~ZUb=D)HleO-E?}MybAxxG5spJq>oO;EIPxhL~L&KEbA@#zVfnK<=F7E@!{JjPUoRS!4|MXb+q6R-{RaMn0*6FPsdy*SYSJ-IlPZL+wN{4gh%y#l-YSfyVU=DtM$-VpAboq=SGP4{f36D6RaE}HbR73`u|A^}<k7_aq4dyvphN-1a7FGHhJiOFyr#Ze(25Rm%yP4?fy}`8x(fRA*eX12LtKIIt&skg1$CkrrzyZZ{>0_5fGK#bvE3u(TUoYS`aXjx20hLy#eUN}^Go43|>chuUieqbfxKGw}UYgP@sV&a_ibTQXsPR|koEh8x(#sW&0Ns&=yYLzp&!lNc+QH?3RtP<BEK;y#2!y!u2Vdd~vh%b}R#e#Hh*|m*3ZMZEi;S2GEhQ;`aVI>{fJ6q-GRrbj@ita(LRgJ*IPsst5oEL7$k_XqiuXnI%uo_fm~+}L68F)-#P_f?9LY(h%s6Tj)}x#0FWn#Qs#oflus2eqvJn!RFAY3ma`)nm`)T<TLQc-9H<H^7z#0m16(hDbC_&c;;XM>Srgv6$z->rp&zRaqThx^o8qSEyFcIZ9<7(((hKy}1iz@SYVpHT_xlSmVftg1ZLtlnQ;1I~~ZgEX>8>wm8_z0s%+rE#^R*xFMAMXTASMS!2i%))0EGll=x$+VkKmL#WKNtcSTh3~Uw*rfh24gNy{xKm9k=;g?HG%LYAIPgJdclCAO?=g#v_xXB)XT=j+CV!+%+!(P9{>s5KgVMD@5&FX2hHmZh$ke$^y+Z}Fl<1`V!N$vxHzi}jUrh=32+1NHv;<$p_BzIH>8V07vJRcHY-pX%CYDm`eB|HM0YfHSR%99DWwU7{8#lq;RnuXSCl?-O*8rKVmL5pS(mM|+6~$6dP4&05Pk{-LDu|20IS)+Mzs`2T^pdn3r^)2iw%5~LF*a6-mw<wS@Twd)}BSi+3Nc><KjhnnCbw72?k2f&Ul$_i}+#cfXx!Au8c(s3*$5sV`NnLwxjJ7UHwiSyhPWgosWap5_~x#(cF++sjidXs!?!)Fac0;Q?3>gK|rx$asGle^9niNt?sJ!YSdhpFU5Mn0IHb)XF+89Xb^;<cvuqinM1F7Pz3(zE|<fF`-ygLBCIF!6|J!LYyRqZ8G&HDC@psHP?FfHDgW?N4W|%j7|s1vJOydU#J!ePvqEt#9Mhy=hKxjudF)78!=pgirBUu;k76xcDzHqhRp3z1I130KsAwY=i;f%SsuHa)`XhHl8&6v54_yFm4dg%<!s0h#dsCfoL5;DeIj>2x<H?K-NyBFs(6rhWSD@3&bq!{SiWK;`oDiMSu!jzD%MerE9fgUdnJ=d-Q(-j+puru~;mRHH0uwC~@K5TK{c%ky`c+>J0zS^+kE|;VT5Kh)!`?)NmO8A{Hmg(FQ5orm{*fkrJn>UBjnr7>@mtGR$#*`yv;bU=x1rV7_9ms2FZ8&?2~4Qoror2BtBff(<wo(P@|%s3M+t>}<=T9UssL0@t@L=jv`-zTA`K`*k4!HkaE>ERwK;6XLwc)>$Z6A^B<(O<f|z{%(zC0tutmc^Oh4oHkap9n<Os6*<u>6dbuBl;%MTo{Y9Lp3;2#48O3cV|4-bAocPEpGy3hCI#c?QRJFcV}Cc<ls_iq{!%lmnP@tL4r;FeKDj~rcS=vunz{C%s&0Q*;zQE#A*uErEG7cpErtDBHJKhE;W4!MaoTf|yLBgM4t-~;i*=ucoCU51nR!n7|ArKuj?BlI@BvSZGXOkMv@hMj;3#3yvZGRvQ9Bxu2q{5eacvRgdkIz;YOR=wEt$m1_qF9f|FG^N4~U4wO_Oim%X#QKdQh-c-D;UJ@~<+|_zs^gvF^%$bc_<uS{hV093_!y1$$Ce^KW-BH%l1l8FB8yW|cm)%rYU&t$DVOY2gvm*6znh=ar=ox>jss&zPj=(Rusk*``O}Z-jte3?YUdslEgtNI7J)$8!9?j#w>|Aw;-`n=MQ>{rS3xBIf$T)8z@<FWe82@GzLVL*>Sa;{Hm}b?7Hc?T)(@~eBn?U;;S+h(c3|9r+vEGA3)c|>Rt6IDI?(3J73l2kFCd6E2-Y;0SgV;OfL&B8v}}_K`Od)8w@=wYQbJH}<j9nun*YfGIdxI0*5`gkVhHNKz;&~Wc|b6GqDLVJ5-$pK6u=l`L#beAgc`0ipV@^udfe3A(Os5iIN&lBjacL1hc^F#?tuOxN)_q>Va64)VOjJ%>f<3CtMy!;gBi4{^CDVMOkZiMb>g-u9idU|a5yX;x*RVi25j)-l!MTXi$A0I_8DCRC>6Q4XFkJrP@wl!%B0V!?4q-m(D#H14SjMzE?Hr;9!(BhzBwUEnsc}7|1LJ20x7T{PAD1LRh@D1XN8cnvC#=DPDrngf))CjMEd@Tm<r*%!Ym@37~W1c>Oo4~2@YyRWdh@htqt&<$q<s!;nJ3|^+VQ)Z-cy=(ai&k>Um(*2-W6scN^vx|FPeUykY2sxT~Ksz$RpP`=w|Ya!n$74O3BDnE<@I2YQ*ZWkJ|h)s|C+-)LiyCmEY0ljY7L?NYF?=$kU_J1P_MK_Dec3t$e*PG9w$aSO|h2W4<udJmq>xaY`B>^PP;t^P~t6_>UH)z-7g0^$M0c@h@lh&-FCnfWK~>%ED-)P|cd`5a{FIWuZYd*h+%b1Z0Lgw5QJ4eOFvyJD!P_3*Y4H%%X8z8ov0UUCAa#|=QX6GZw5x#M)daHYYV@L}WtpjXOMJY$p1L?|TF5fDGRxR`@H6d$oJ9rrz@p95y+*!LTw>i;6%Cc)%*4y*G;+sT5|3I_&sod1^n@rW&U6tr(8Q&ZM8x{=57P4AT15L2he%b=BkKZRlWv*?y)1g)_%0g!oK*XtK%^G8UK0o~b7q6)zh2UB=SXO!4yZIq8wG=T}n1)~0qHTP3`Qc}cgW3m+svNrdSGeao<<T;UWI~ddT97I&8c-e#S`m#^Vp<9<S<48KXM9$soiZ~>f8FbEbConaVrGY8vOWznMddM+Iv14}5@19}aU<|_QX-Ta_AbeZ=9@I`020-cILyH_M(eW-Zf<wLW-HA&78aU9RuXlxDI+tflTmkiEsdpl@sRcp(Uvwk@UjI$wq4{gPj8|RZXCbJ>{t}?Gg*l^c3GSDY4y{YUMJNeMk}KLN(H>5f_$zSLn_Odyj^|3ltuOYN*fL&G5&Wg5)2m>?szuX<wH{$#WdcdgVXYp{fFw79A{zyu;EsXOc<{26q*NKofWp>dUV0#37NSe-1dY)OQZggd_ecSkrr|yQmHST55grIo=AlhwG{}UW{}D4T5XPrv_7KlBu)ILO*mqsZ<*M`H;JF``6*ugRKCr8V_Vwd+aW1cYJQc9jDfWDsfUls4*$0K#GyepDSV9R3P{7SGNx59M(Dj7ThodF)Gj1SIOGbKsi$61L%zRiPdg_l8IVtPv*e0^v$k(^zpt-}63IVlky?~kt?3?+$nk&w9u^lH10E=m}@Ums~oi}QbZOohoHk_?4Q~4zNxJl@}u6p<el8XCZJ2c50j9NSv9R1<Z_doPT#Q7>FfIA9j3)JzyryCT7gFpj_K{a*N>+p-IzIXcU@MmBW?X+b{%Nic0n_q>lYy%7-6Yw1c^XQVs>HV6nIh~d_u;b`FQnK5QT1gfwmZK++-PFwn$^Gi7sm6prwW;Nme0z;+nK@qyatM~!m|AAC=;Bbu9ATOSAyf|UnSZnj^xmLU`%z<YF7lr-RurqCh0Y7y(H}#fR3AL;;ecyWm!ul=@?yM0erKF;B`>b@sZwz)HnZLBZ_Ql2$hl@0UMAdtraLI%!L~NqgJB0c`uYc7+DD;L@)PC0BhE<zWt<-CZThd1#VN>boB<vVwQzEGP*_y=o>t&ebY3&F1g=}775ERr?x_P6aH_Xeg&M9M0ki^|-X83+!n~*9Z(;I)r*cQxXNB#@OvQRNtbd6VT&aFwOR3&+{0;eK4w=xZ%>sz7dqloQP_%#xpg}`}1tLr2G3P$(5gstu2|e{OY0fU0q0*PZLB2xY<n>6HYux~)oJi_<=<4levPuG8DOVv|CJ+_HUD?aSnH-kcIVz2`1Y;8DyabB#_x7y)GK|jdSW7EUZ@v|ED}o5vx7o2-A|blL`U8DH7{p`fHDzPq#@bO}2*U8WC>l&6-{FT8l=#s;iDLQgMVM{wBom)mEazn^ZK^5fCyB-1=k%j$ANth3q!cHd{uuzdT~!FC#BH})C+5GAb$7pwdpVqf{>NAKs8i$+V0A|EFDc_!B@+L%<<;&SmZ(|q9DK7r4^Ff&<4@dHp;rFcjXtl+`v`VQVph;u{e83#Va}_E<kJmSU%&OFEkMSb7{^+<!{_N%=;$lBr$j$nv%(J4b|-Yr8fTe&4!WW7PtY8N>oTL;B|6OwXyt{iQ03J!2{Ktj1aT5HacLDG4sHO<5^pV^4BVlW%!_OlE?PybC1g6!AvZKV__Kza2WZv*sgKg8jvey_mqlf+&w8=zbnHz35?bTlLaPS;4Xt9%9-KYo&Iahm)xjij<X*{8P7Day8;P7&o1b8G**$Ouqa6#a-|L3>#+I*@6L;bEnp(ay%vzq;yFts32#a6i5-T>na;n`8Gxoh+<IZSGqs*PxUGgKf!O;tx{l^UjBf0chz4bp2{s|Iv1L6w3FVfg-pWvx?ZBt#^x5zb6FXS64Yf6A&vQe!UYfNadh=}N;<hkiy6Z>Ma2R5VOI-_M-fV6PR2q<v~8Rl_kRI(LNc`WD^J96wI%BCT_AHly_5Ns2=_(pCfbzn-PkTL)%$}Pk9EzKJlR@zb}&*);<koZMG?hYh`jE5ypqBUSnw+WPEq0=Z0omy-FXcXj$B~x5z!&pF8qSC4~Qle|m@xMv9e?G?;N<1vM)iCKmt1CqlrQX=Mls<LOh|?dSXh)S*R<0|zSBV-L{@ZE}RltV9(43uW9CAdzxnm8S_KDzjQ>3<KB|nXogZ+qmdO1I22PJn6%spMa1pUIK^os2ifAgNXHx5deQOeR^evxr;vy1D}1h1tZKY%2Eq@g4nI|2b^x#&Cz1}%;WzXRn^EN|qB=9~6CjW0<TxJJf^Gq1%kYuez6^M??kkJeUw@as!6A6Xge;AKe(@4g5}$%qj!^2dr3T><L*_#KJJ4OFR%{WEj7e7`2yf-0i;2aP;$R5+a;q(JSX7C(sOR2Qcd8R4!sDZE+Hz!T+Gq>17VUcGTn^5tCgJ}ly!b>`(F^!?H3o1NX~=hU96x4Ot<`JuO)zT)iTj6|e0Z?#f}F)=0yt${sq{wvnWSy!axurEzjXTw95J<Y_TowkBoj(rn$lu7W+hgcR+lLqz!x`iQxt7Xg3U)<87i?3NzyB&m8Q_ThzP3;?cNnwE_b2kSMxP7ApLHfj_mEp%Sz_pJx*x#Ky{KiEw1cA-T0rs$T4Z*FCF<i$IbOrU?obAKIU8W0-%f+#LvyYwA&W&hbs<oe0W2wI&ZL^%ZN%vE8Hg`=V!nl8yvnW#<Afrv4g~AcXuej0J6CYeJ9*Mzap|X~&{Gc}|&UGN3$1tvwz%x4KoO-B7A}ZZ}avUrIUO5!lUfU1Q8VIi(0l#Yd`A_5~&Ap((1onsl2<t#u3+av@Qj~EP=KZ@4pQIWjj{y-VyJJ#e?JEJ2E2j{s5DRQM$SND7Fdrm)_cj%8$LLnc;2l-}lNa?Hp#5J5$Ni7wuGL(QN<WCDGeWd)FX^NyCe6feRh?>H%jx8cA^3GQ%h6Z8Wj^!bKMx+{)$c9DDKC!=6i{x-=&5CCubCZC3v;Z3TMCWzjHHpz8lLE0{8__0nb5Cz+^f+w|M_#~-~F(z0{wTfYlAK_WlCO^UbE=2v%r5So>1lJX{GK1Hr^M;T80;C<*MQ|G&qWrrU->y<ilSFRI3@L=#!LnFbb`;_8W3tsQS2|akxjk#$JeBW-pd?>(RhCcKvwBApiXStVluNm~psTzwgdW)(~TUdkuEK3t?Zr=?N6#{lP!t)y#QO;iqj$F_5YB7U|@z=ol)6wD!$?{dqFIN5Hba<{v5aWGw4bmgsx-&lP~2Umtzttwe++>6x_}z9L%d$hVf6GT~5>RVE_+KQoejB|(<Mp~WdB6#&xFiP(EHtBg1CN>P+v;jyji*r;)`U$ee2OL~vqz3VK?JwbfvIyBD4nO8xX9@9cB{$wDvii75oBh{&hCf9awkdAriw0~f`JWGTb<CdB?zO*oej79z;VhYZ;SS4wdgDG#X|I11sSbBC6S$cx<;s7f5vecOG+GGvB_^c(|r^hP<40mER+G8BC@mz!-3=&s;W(Ob@uuAF*@=Y+)W!dEqFAlwI;|yCRfRwNMyCXC?)B>^9`J!i-mrK2@BU~l>k7<VS=_jq+)fcZ*>pB*g%KMY}(Sc*Bso;{Tyo0w<ef@27axwK)Bk`MDh@ZI*VKg1Ac&%R;*9I5^#4SEVIG<~)IIs7XZ%ojBi6IKrRhU?5-a*@(nNyQc$+1&E9JvWVDGv3bCK>n9Wz=xkvBDI>Vf@%nN4&u&l?(L@DxHXQWTw;Y)a);XmKK%^S{daS^80tP6AT>~==KjdjXyIMpnRog=FzreX}l&{iS3IW^eW_z3bCF$BA#s5+-n5@gU|$v`Z$YZhuk&5v5seUqc7`J!j+*fO-IM{?Wa*>UWL#tgz-ziM}n+*F#hQUdwO89%ya%ir&QHodjwGjg-n@chGgojW-L%|kor8(2{Hr*AEuelrU3w|znJ4NP(fOF%r{q)3^fmE5jxCQUX1AUz$behwoU&E2v<Y;_z?l&Q{_TvK6;Aii(_#ml(H@-=BEc&E5$%UmN`!XR2n)NNF2a>&g3&~CX@E99qlt<%_u76S)SR5rR%xKaJf9&xDan^y!GfXxe>NLZNCHitkJkJd3AF3GgF^q(EucaeiFGn7C!<<_k<LJTbK?<v6BUeWazUP?*{ZBpm>oKtXt(b0!=Z^C^?CRveCGuCS7KJB_ie8{fNn})&y!pHD`QDK6?9-j%JP5de)!j?68sRztDS8^JD&a%TmUuiEiAgiLSERSi@6RgM3je1e!Mr5z2v+lj~CzdcM`S+Ru)Tz#3h)jXpL!KsJ$^n&uzP4PSYj6(cP$4a+c+w(LR*aT-N+KTh^u{A1|2D&!yp`Ghw054j!GT>^Mrj-|oOA&qe5Pdxh#V1_P<v_I84YEUA4LdV51J%Gv}Og&Z<5v8vtSSQ#PbA6vn2=p*R_h$6pD83H5IyMstQFR=RuAboO8Hq^0EvAbIdWFy{3F;lF6I;7p0+5qaaYuMR+87buOYG=qvE)X@cgR%qa98Q|pu=6tPOi6QG=SzXDcD??Dv=coUw%eg^Lz-LypnAJR)y7_zktA@mfp)(d80i3JfjeCxT}hi6r0q7LlHrmh$>)R4jNiMidXq}iz`vk`hOwR1+E@jGv1^BR`!YA+GxH%3QswRbEYt~Pt7>)y*IKtD{<mmg?N&!>ai@YLCljC8x&`R;14F}!7!Z#shHN8)&PzD`}EOd<7j8J2v87hgTknX%9h3U1Phq_=_l*d+fp);sG(slVk}D6U{igIayG8?P5d&ft`NS8qi>cD(iIxqdb|n4*nP55ei@}m$7(?aA>wZtSJ~xE&<PU*F<6%1RcPbSR~sMj@yUONQoiBXy*x42yhzu@D3dh&QV|H(cgGR<u^9YI1IpoaDL?Rvh}$gBQLBg>@SLgZlEq1T%?$HsKViQ`4fcfIxH)3ftH`@nC77vO*apJvrIo!i@_VyU#>kwBY#vQ$2!H}~0-OSIdZxvLU7M87rt^i|&SpK<qEVTE4%<}VfKdFzcwDa^M-AnaM#=09T)G&=X=7?^xOWptLWlR~3@GWdC$s4#mvmjy%RZYtlVq5eNgVG9rO&SP?0&;YI3Chpuj*S|C?sW7QC`1Nw^XdvtX`?<Zktw*liFxyC8_G)E2_S~r6_$nsil>Yv5HbsD?JpEPOJRtt=pPW>6F!@tbS58I;A#J&FR*<q%K4h3b$%%oM(w7#u}k}FNH%Kh4Pb3#pA?x4GYn=xY+I8ER+T@+>l8{zc)FErgTo$t+C#U3m?U1u2H(_B-S|WUgk}clT6{2C~Pz!hRh0ic(m&geMjuD-?5@#0fM4HMAO<%>R{bdHqI*h<35kYaf<bNT!M%L(x-`myCDEzKtQAUIyA`S&E}robE>9KJSXd(gg^S^x>lNcmV>d<d><8TY6hBfD*J=eS62EwoR2o&<MFiVp*4Cky8mt0{t9#RpXbr`^LnoN{vEA9S)sT@r!$?NpMgn`Os7o8Rr;!(b>7VFOyDf{ax~<<I1CpI3Ofl{1zCuq@mBXFqhsBUWnEA(!NoEVk7oY{9H1|Idi_eag}`s0oz+H>6Gb$UsY<dWLpMw^6%|c69KIeDm_l(Na$TfdN+bijkYd3gp`(zLEI?;`7on7UAV!Zbc`k{Sk}h$N(<6)^z>#uE#3vt)Ld)+*2ke`nK+2T)RJ;m~4>z+#gJ9;<9G?g!q;Uj8C*ZP%>6@XoORJFGgxjD5?+5B3Dzr@5=UA)n#=&f<IG^Ris#2Wx|I3y>o$~1rPi2fyq)VkhnGOB1p|b}{AL;}(Co0ONTnYi0gnFO!HT8u&aUl%^%6Odt%Fr~6WU<xOYs=$F7h@h^fIDrl4A7p$Zt|EsDpSqqiYUWkmSCYnveCmM`<OPo&%^YbIPhYSg+)b$lP=sW%UHVa!+I>4Kp$9<xW&DYk$P$zj|^C`ladvkPF0jf+ll--G|o!8;`K17GoJL(pigg*HW?GUD{VrNN{a^<RPjK%@E}6IJf73WJ+3HNEzZB=UyBD_@t`j}XkTqwCRLhU%}CztBuu0~b>?<QYU4Si79!wqgTV-JQMuMb3Y)&QJ!_j(rSF+_xgnFK%4Op6Q>|zy)Jz};gjh$KPk(DT*e%iGVX-ui77Y3tonPhEd|q$F&<2QX>fYDI76*Qr_BfhZ^4h&X*c1IS<Q-vH>SB6iv99bZjq|JO-gL?fzh&foew3hG8L^b}C!f^x$*VL?3A;nDCXNglB<{-vLaIp07Tp)3JG~ei1tl5wLe$UMk71T#ono27OGbwIF7jD5g<sX45Dz}-$67&H>3dTA`BT<6vS8~`I3dnw){JsiboNsUm7tNT{j}m-m43g2xT?{A%7q+uEeRnZEQK|7r!5)6BmBZtOTKW}#>wv$bXZ6E?hu0kxPa`^IZElVLJ6%qloie>C;L=SS<y&eR#C!>RuMmZhgemy$CpmR0Ez5)Q@zPpp_}@)|FBWIp0awQvih84#FOPi&A`~3L*oKrB~+<g#AhIBCXJ?5i>1L1*b#d5BaKk@(DQ0C4yODM5fHX53sWE{l&bP0Y&;<pDOZ1>R@S%u7Ba@tX>D3rQWRA^g(*<zO*P6gHh;w(nTT}An{#umLn7iMD2Vx3YILwTtz#3!&j~82X)E=X_ESwIghbcLVM&iHaI;}d1TjqkRx}J~cMYrt4M3oX<aEG}SVq`|VXj>5V(+}egGQ^T4jk*h$iw2DRCn^2P6yYK#Ib?^F9|<>93ezmsioevTKs4%Vq8EFW&E#_!V29lHYWv;o4K7#=4Oo}yBwUTF>5>~#<*~m%D1>COt_H-`l$V7I>7)rhbD-;laPan=Ifv*`f@~H{ld}$R1A=?*Vwz5#1r!bnxC7waC5GXE4!f$hoj0x3TcdvCetFKADuPdducWyPNXA~$>DaIqv8T*=qm&_*TwZAVS&N{$PHy=@PFLX%<=;Y)eH!9aW+1mi=&}G8lLkou8VUKaXp%j*qA^cO?xaC<cava`vGO#)*-nQXR6-+OrkF{cIkaM##%)hC*}9~kmMv;ESB1o_O3wvNsxREt;03Egs~tnl`Iivy4(R0kE_z1J{U=wJ{bukSr251Ah?GP;a;A^4+P=D?^CmsG*@cq*U+w^-p|L!`JV?_!UiAd|KfwWpN|I5gwNG<5{zr03eA;D#e<PN6`DfA?j0a;Qgn&O^EgmMe<IowaU;+N0{{S&o&bINf-IFum2D*a=B%YB#KGga?p`ZS*Q%7gx#}nJ^sFeeGLy1WsV$hb(1ekmTy98S>;MS^T@Pqxt|T)N!49X!<>K*p*b}KJy1bF$-*fN6$)|gLSQkED8*GDNjdL}-O>|XxKW=P^0T+W4>dM_zDrmh4hPi3YXk8M-Wje2`@#g(C&DPU=+%;YFrOQo^I~iJh-5fiSN{C4++&4heAW=|E9uyQ4sJ#kz;ZeL#S)o64pfdBWroHYE5I{zfIJ)6B>S7#^CqKube)u;8TB61*FB<hP)2X!xo6UyZyXz3a=*3BEaf-gd)^*0?M%@uG8iU*7@MsaIlleF+qggIOhc4x=weJ(ya_x@hSs7g1o0S2`rgJyE*@Sp@$mUwC?7n33I=3qkEQn^>!HH}(EmVQD4!&@6!5vn<wuwZdrpU0g>$+}RG#Imx_;kVRvcSv10^QVnd57A@1&L;ra6^nCH(6k;7Yl*!+|b11?C6f5p~=_+MR&v)Iv>_fDjch&!H&ydsZjb><Md@&oW_wz1Xo{CPC}xM>%y8%Gr8WqG#wTe6&3B?4IRC~9Wa4i?t)Z@Sdns>H5z?Q_~M#>!3g&w<GQZv3Q?GvjCY!}&3&84&eGnYv70!vNN%R_iU#AohHeFSHI_nx0|*rrBt(#ya6ng}R3J*iQS*GB%}mjM=Ek58ZI1GCrD7B`+4E_)s46JtS({eZ=qcZ)O}pIHGl=?7W>2T(SN>AYdTFl?k~CA)5f2g#9K7DxkR(l#P?FMmt2^lG7UD#sH-AViCR=M+hDU3S+De@nT5A#%^`n#(4-h0G`u$oofEn&OhiHEDdo|cPXmF&Y=q5Qmv@g=HBD~cj(``G1X73L9iY<H+fp>21H$^u+xCp~8dr$yHqTP@Q5{zN^!u)ynBRPkU^r@)e2Vo5(+5@!Uf(a&|=&VuNcZ#2Woo?dk@*i(Jl|E@yZKW89q5OfDp3Ms}55Q(&X`#AGhZ+|?)hW4mIe!B&wezqk5h8xar&ouVT*(JnRm-!oRP_)458;)K@#CvcADObXJ||WGVMb7@qV!ivWvy(=qm+=b_LN_3j5ac*RYkE9HaZ6Y7XhSCs1(?_EgAp_0O$a-FaQ`Dk_Y7BXgC;(WJw-sel(&8REiH})JP>DOCb%0LXJ2C2_gkxU_dYsAOLb3`HCvVbs2&*SdHy!V+X+#%Mh3|34WDa&_sn|ALD3}<?-S{;K><MK7|QR-f@^5k4NcL=J-r!;w#t1q5g+B0${bDbrejO$P{8}?{)+Js@2-yt$|3bYqGbZovrVXoGVh-wS~39!sv6@fmunJRba#3+f$+F^gkNR=o{X4h{_@AaI5v{pbx4DYAf<UF`GKxUF*S}*<e{h6dya{6~QeB3~Sm+O(Xz2oCVlEC`skAzzKyS43Jw1&!z;c`D|Vl5#hbqIKo=!ZOOg~%R_n)f(DKq24;T_C4~jC*zchj(INz@EENX*AYwvrsKoz#+N~C<f+iTZhF<iCn@ETow%xH@Loe`AAj3teEx*_Zy<UEZ*cIq!$hICvMi5MMlF>1(O=bm)93})y$cInFz}?2_`S@0B4E`lChkqh}YXZNz^}hmUD%z|%t$ODz5Zk@UdBpgf$tROa@>#TitNIpC^1MVd+@M&qBjnPH@?8(}WxP_ZXa+42(sj3xmls^!h+qlK>X)56B^#?ZB^uvAd_tYfM<*y>Ej5vj$v{qTE5CO#ve2<=eImyaB{_u1K}9oxROj?fvq_4PmbZG5pGkg6Nz#P^-`U*l&mZbR6m*j=Irusz8Ad92i5g+47c3h1Nk|vFt1FRhlpN-tQ(C=yJwI+V%W-jn5<5UtXtW%oTB58i5sRp>zn16z(nSt&jW0FMhQCJXKu`XDA0^mkmW1vIq2)uJ{#fsX<)w&5JTytKRn?FTx%op~Ib#ug3!zoiksxjwAIugHKkEgawO%c76iBBr6g&W~196r-bu*ggmaIPR;gLiZuubdcN-M2Fg;^5J!20j1N@@UIB(gyIG7P`4VB{1*xk3{bl%GlwhCZ<Het~Th6l;ciswE8<Js|2D-PUnHyFNDAbOo)75^&=s?bp;-1Y4X$l}GzebI<1=Zk8+oQOUk3)#7N86ymDpjIbUIWu1-UK%feANjt~17FqtY%RTy2(iN?sE;a)GNk;E9nQ}V9@{VxzHk^@W<Mm%cY@k=Z&VNsyCfPsY-WhFOU#mD)5Yq>e0+x7G3o7diupz_`v<aOv|AFNR3BmgOsmYzIy9%@|m}=aPr0~j%ZmAo;98sw%pbTbrtJ++hp?b>A*OXV(^b&(ecqqDEPupHpt=V2-v+x_amkx8#_LU4q6txe2iBGZu9^c2L!3{z4`WbMKkeOk1lHYs}A!YW_7i$V%^IiB(7JI;}fr(!#jLGtmDj|&}rxaEM`B2yw$sqkzrd3ijL0v6xMT3zWzs*6iRw|)BF_W3R`+*`Qr6<5p?MtQo)+y$R0M9u%6Z3WeR@D>%7_TKeB$6;l7*7Rb$aCmT3`~whbDMM9>o|lzu}`fed9ZMawYQ{y!%;-e6JC2<Q;@n6JlU9vk3ZV1xJ2ZoK)K4|usk$ARCtm|Z&oajnqNeZi9xp|@ywB~JxLa0R4pAV*1$LbxFIOocI+lG?_L3DQd=l4XmN?E-a%+&poD&7xJrG<wIVo4!;Al1lE|M8^eALDak-V2BG&=-Cj3o}Sg6%}hs`J}H;@MIgE3E7D$UR}HcNrv5`+FVs-Z^ck-PSa7FV+ZA4J|sp!k1M7#3V2d^^L^0xM8CRy;O_T%RUal$w<QsK_IILKKCNWHxA^&H4by6v(oAr}nw}cjHY_4Yg3Rb2951NE$IF<O#FwLb@3MmkL$6Y7?oVWI>K}ilYG+N6MV9k(`mMyn;t4e-{!U_?4*l3Bdx4!r~{UQ@C1Ud2+-R${xa22SN_OX#fEs2hL%@4B2DDk~=?EHCB|7pN&7M?%Ce}l(dg7zKvFzzEVd9aa{?0H=Uc0bor^|ax6_FCWFoisH_0mn4$Y!lqY$pH5+nJq|7g}ULpzS>=55StcT;qWJ`G{#Ij3D<WVyrZk0(Pw4={ak_W>SClH}}H|?^iO+s9AFpT#m<i$6SY%01#P(T*xB)74OO~bnecTr>$>?wIbw(Ev%^A-XK?x0X5EH}(Q{-h3Tr}fpYx=$I{l$R`59Rz29um>a?<$ke^+wSQaZ{fR(?4zt`cKs*_z=|1hafCc#fsREcT&}1~0(*p1tktOkLbf65Sh)pV(9r3)IM^3153G2~#e=A}5#n8x%^&s7V_IN)TH^>^%Wr*8_TLg#5apClz`)9V;Jq^dQ8!+wtq_xhD&S|7?pS|-L%DbhaB!BxL+i=SZN)jI&gikCvTK*nAlBin{9vax>c<JnX$pa)29EVhO9z2>i@l7VPH0&(i=SvG%~oHB4=8EXpN_W8(LrK&0z1LpR+w)T@eR&rNrXUqhKaVK=+cXn0txTuzZr_G#)gMOU;jXCL;1V5$leY@=!dI;j9FNwEv@NdlB=Lm!F{Ib<YUN-!Q0^hR7S$jNZx+mzZCrC_WKu;&rxtYjRpA(G)?Z-QmM94wYNClE-zbeW(s;!;!_A|5uNy4a}dQ(1PnbbbuV@_3R)#l|E^!0QMK~*;qX+{elVdrhvPjh)dMd*pB}VQrDyV&ZVHzVTR(zqU6wjl1rjEi{V66I0FFJ#kZ$YR?kpQd{f^P5#m5bjTkLEzcp*^k4|m;$ZE=_<pq;oX{P#skH6ay*lk(PgC(xvyb%AY!(=Lb3qMHGAV-3vEHEzgNzCe44HSlE#S?5<{R@ZCi?1>x-ph|WfcY~EcB5wq8T=C_8kpg0ia_XVejDOLPn<S9rdSth&1TBd3L~NIG$yx$IY^`tgHTeyJu1{hPaEKL!U6TC9SE&83>OOYtb=TXaRNSi)uhcOyU}pOtwLzeX6F$t<YU&vGxWgWauRX?-1B*#Qfb<Z{_3twn-EwpQfCjkVS=xWpt5E_KI?E>%z$P(Pb+8d;JwQyc$f+->-oy2+=CW<ZYJ^@$2J+ss_-PNKd>4?klBzxaC$a>!ld+4M|L+sd&b^99L^hXK2jV?1o~C@r(OmMquZx9d89it2PCJa07ckH;VJP5^X-qx=V})3aZ9h4Kd(IQCpO&{nry!%nOP`<R`KV-PeVusmS-nJz6hIQ(o3x+7pV$m5caoi<X@fs9+zI9`vI6YR%N|a<r{uow$HGD8grt@mGTgo+cr6C>R{~#7c<hV+QtkyBzwrdRdXx*XqQElrZEb3cQu0?C%~p^~b;L8kjqFNmG60lo{1r;9LbzAr_y&yE*nI^aGGt^V?(ILRQseEJ%<1T3*8v(mt)Ny{z39!{gw!<(h^><n{P$U5YxE0mq#x1`dE~8aRx0gxZE0<oFC_5tdyw}$I1!KJdWHN|a_yZf!Haj!omxkzmS-tdj8UFYz0-MG?W?dXBSI$CqfgwyIh-aOm|yzB80AB?)jp1My~1-nFHMw^S$$)H-bs)(`1X$^DS`EUb?uFj{I2j2m1nrnruM&FjqU>|CS4I@R$La>g!^AzeL-5vWZLrjY~alEyG>`@kEO+Ji*AZl)U>IZ$1K=<qO&J`W6^HY#Li=ydA?TwJkETKd4Q)DNzXm!G=wnr2e9^U13Cf~1g>-;j}B9we(A9n_3%nls~~N4MrdRYWq5Z|fBZZ_N_ZJx2aA{t*ekcjA^_?+p45S}G)$EJbd{n^&{`?{_KgQtU$c5B`OL!{xDPIJ%pm!=orVNvxt6=)Q2(U>=Pdkq>rgmZMI^jrryRmBwg$-5m)mP_dQ*X#k8oj+1nIUPg!?Om72l6P!2Bp!jSUf;L_!S3&U;Y~i*%ahqb5w+0M3}h*y?SAh-$X+aTU|W%DT+gRa3jjIIq<o9S-AANdGx#s<RKgvhTz@yn|ebcNvu;metp}Pp^zs>qtm9!VeeZkg3W3k{XDEWmHa@SoxT~AGvX*^GS{{GX1_+dK+JjQK<b%ziK!0k8~Mo9qXahsk2N?H<K?hjcXzDar;|p=O@3ri6JlahxANr^kd}GJk4!FuEO|PmKFGDnBj#n?4t$fr)O~WqK5-5*qF7@&|dR!%vXSqSzU%-3iCVo$VNx34d~@e<?dP)tIbWqk-@&ZZJ=HRT&~yJSx5vA7XQwJjqJt)SPWDHqZeY_j1vy;q4CTb7$Y!7p?MC2@s0%ljDn&pMwA3PQ+8)PRQT`n1{BWR&6>{8*PJD+5`0}&q?p|h(?7flG?p%7#<?rB^!6e=nug~7JZ-WD8ED18l<`dXW78r8U(nbhJhrv!80^5;)&Z)8FGwzIvXB+tb86M(`vfkh<z#Te!Y?r)y7^(8aN3N-$`wXv$=<yxpQ$zGw}LFdWyAb2!es)rk_Yf-6VCT$L~ARQ*n(ksjue(mRa@DOX-BWZ$OkU*8Epyci27C_lY&rHhC4v#f_Nsz*Od`>iU}%Z3HWtitdc7H=M~<4xtl+3g-AV$grD0KQ~iU{0HYe&(E}GI+O9ic08)gJVFhp{y0y+Zo5dHh+9PGnnpNWsU2)pnRw+z6W;6mg%|bPUQ@a7mvl67>Jw3yT{@W%Dp+^ytsW<C=MJYkBcT6r{D4i!{|JRPnjjV8JZX>Zhroc*S!VMwwJRoGcdQ?4Lbx%kDI<`$UP75Q%+<X2n4u+Teypn#iMQ+U45S5&*zkw!{`hX{rk|&Sm-UEQYjeutQY1pKCnGjDrFc<+esAahfL5moey%FK1ij7YX4pAY~9Lt&@2%+UDhHEI}0923u(I}X}gpz!1%5>vt<AE5jcR&1d_27v_<YCc|56%pKft;DV2%+8$P+e#OJZ(tP&MflzE9~c)=Mp%{q|W}hwKYhz^c`C_91m5!NlFxR@D`QC{?UR#8L!QqLB?<v%erfHWRc2-$z&qZk?V1vmD#i<6v%3gvWY;3A`46yg?gHEV00hH>{#?3{+T$QHHsQ^8qFUFGP_nA(55NuP{r;NgW9uIPHG9jnnn<i)32ym4%oAt<VP=?C6`gWI><bTum=!doI%FuoT&KBFo1>zjcsCONf`)L^@Ump*MAF#uQsMN=YR4Vl7`Nl-RGor`*}vZBd;k=+!xpDOsx+m2joGf9shpZqZ6!9--u55iD>*AN&{x^00`8)@p6c~`mI*eDmBxL{@<x<&+=u2qtok)zMBBC3!um)a=}@Bw+M(5NGJgo7?ZdJSM)e|u0a8TsXcBRzED+$*TsnLzVrRiZ$u{E&IYW4`Z){K9c7?7VB80M6KnqQMS(w?E{HYU>f4;Mu4}=x@S{eWY~4f@emUf3M9+#-EJ`iO6N9_?jj4#*)x?JgW%NJJ07~ad9Wxh5RhugN<2e@<D*RGTw<z6))}%l^fZ&!ruQ=b=@7w-p8`xPN1crImGG<Dpsp{0degzI>LcQ`5BG$o$8qf1$3yA+OAR>xUUefEwH6RG}ib6kMd>6{jNEE)>>M62~*{uV~CeAP6L;9?G&&){2QMi8oyhulRW$iJUJQnGm%hmLqnZ@fnFk+&!EBf)OKY(?Ljr>f}ez)htwmx#ndLQJZFz&~Pl^;@1WkPdFkt)LzLaX6FlHw<kfHK&@{bs_1m8}p5+xd`aWBC(=V~mw<T!21AUSbk|rv!lpTFQtN#IYsGeqc>?kZ=!8-P*?xt2&kV8W6gqb`w%iZ@>LJu`)=yCA8K?g^<=x(7CO&wf14y@&M=-hJMbvEc>`nA25UjMMXj>_}o<ViT_|0n83ip9jG~+^E$2xO{8!6&e5Irw#iE|qPnpe=XjPQN9?}XO?ki%ug;(le1F4EWPu7n)IjHt0`pL)qB35x;8}(%L9D~MD@Z*tmXiGoDa)734Sk;Y(##JV(dso8gckie1l-wi3Khd0z9mRYiBXtS%|g5zf-+dE2^iVA*{gmsc2cw9HdV|OWuwD6LAfLujKBE_-kjhL%0t8GBNGsF{KqG_NFaGhYA;?To{SP>^_roFPJJV7<9TTWEJqC3gP$6=Vo(4#K5zLNJ3jj3@%cx?J{$_o5l#C@Au<uN&(PBGAWcVBgZQU*!1?a2JRl~#x6XjbP@yhFJ(~Qyhze$TaVCZi;41QBU2}YgU)D=u0rj;11gYOIq&}NA;<6ILJ4JS}FZ~)H`rN(P?(nx`n>1?dw+RcA14%o}jzInU27!r5N7q<GrIhj7F6e?z`YT~n+2Ix>5FRZS`bqT8;8er;s$h*4181M0g|W=cjwvQ}eBrp9&qucSH*1h;ugt|d(*e`L{CIb6HR2ygAU`CM@Sel7N}S~+HZm^{)7|?>n6&5e)tK|y3>IHGrAM4WpV@E<JGT0Fu~Vr<NE%Dqvb#WNrFODa;NOChev4<S21E}Z4gqzx&09D1)ET|&`4BmX@vEd$dzGt0z&-pj1J?0t!G@Jig0wv|FCD5?C?NW^Fjg$e&771r%SvUtg<&6ae<(HcNaR)?z5m?AP&bg@{7Q;ltJ_*~QeyfZZdN>MUW?uD+hzUvNKD4kp&q1W>S01OL-0Nim105<;cm?5_muLPl=01fq*EtT?iwQs{rnMnwPaIEs8%<++6x9F2T2RQcj-aNlhDS*_An)(43bSp<OT!=w3QB9r+jLMbDY6mMHmK7#om&|;jpJG?2+VKa)9w+A*LMb-s_#%gm&+?UiYPZCuFhuoWOsfpkxt7Cq^;doU_R4MH`xT?djuIeJ$PyF$d6;v!DP}+t4Ar?bE(BbS8`)yErggI?Eh4HP9A9+g%9N4nRLlbArz#fpLnkGc51^qH(7eyx<rYmEa=Je;ntt9uV+L?@70Gzma=~_F82~I;C)gC@@GH^5x&8CcbiY7I=x!<>(|P0~=4|eqPZCXF)ojIdDmc-dP{?xD1~lcpCk|^0dGWt^j)*$CxX9JRW=$V7aPNeHO=u6NU^?J0YOx(}!FFB~zdzvPMmTtf4s1xb;VKQ#TdT)CH}`M_-06%Qx4AseAdYK_1<H!jf_VkgJWCm{R4gkVpzK+4d!A)w21#t);Gd8f(i2TrG)Y8c#IKNJC=itZ@n1836$6sV!4igR{)?mPx(VE+6F}__|&Tmec;w)WSPuRr4n=R(wM`->k&dJM5}RpEG_TFS<7s6q?Uz7{WrK`w6peX7~khq3zs`ul1CTyR9Tv5tjJpSxD3SZ0B7J>f!|eOkGeOpdwXSw^|&1trH>wA4woLnflZ><{qN!&TH#XlToHQm$VRB$7b?lY39J(VN#DFCpfJf6v<9WPzf}t$L7kcxL)GuG6i}8^@gZ49I8c|j%dVFQgM)KQ)=CV`$=pWOH*4>f>q2ZtG<v3v+U}GrDdPNw1fI;--S~4j&@Ad|GP;<El^dOY0TMvBb@!v`m^I8^*zQQ6w?O`@~w{U6K?<T7+<)F9IG@HwV*apUwCG-iOPmm_<@s&ssj8yx@L;z+@*{tImIc2W=C>ZwKbtQKW12Oj2PVrSO`@S$~j6o`<T=d&^VQ!SRY9)GMG{}GO^%}wF|do4qAvR%J6=!PcMO<s;hJis82ZQEOJw1jtMEcpj3VuwwAiTEF>==9UFLuLk1FJ-5sdV=5L}d+eW@@+(4(-*#gg`^Ch~Yo1LmA>flQxv9W~?R<EJVTumzVLz=4W4Z5HY4{Il;a+xR+{5oa8S)hUzPc4R$5vNsU1#E^PI+=3P4Z}^erNke$lA4Q!WAC+CG(L(Y@*CJ|kb=qfjl2*hnBghLR6}MqTQ!64+UdZ({22|>=2ONfU204Fr>eCaBjl(yR{fImP5UYrVDJ*ga(HwV3uB=vXRMk2@y!Ju{@BT%X-0W*)*$a1O?K2-CIaLCK&X@@5?!RZrvdkq6>s#So)}b|<2k)|^eU}MX#GRkX@Y)vHJcq;pQ)&3xR`ypGD0#7pA5Zu7OW34^r<Hj)JdwU`(|2FZ}V1`I_oNAd()jegcSL_WJFP5_ZsV0*atZKIh~=7Qt}$wi=&-+6&7YCjEKoY!R!n;jmlgQkzdB0VPk!Sa4QBH4U=mR_)5NRn<SX#ioNJO`^9p7ADgbKrHXLl$@T}M0BEN0gF!xH%$e7Gm%gynCJUks$)^`$ABG}&H^I;~)<=--^))io%q{<GJ<dXhk>T8Lu7S$tD58O0U>KRqK$tQMJ30ucr1<jvL0T?Bfm{=0IDX-Pcs@m~0N2LjM8J%~#;77hcoWc^YAawQCR)6S><%R+HkclbD~^~D$`KP(yN?$J;o?$@#N?34Pf)`osee68gutBY5R<vXM;cH<J+xu?40(UjdZJk!*=gSqF+nahEIUB;milT4E9@79ZWvoql8fFWDWA}>r#AmOw9(L2i=`C~T(UyM95&fRg)Nx(*=Otku-YwE!Rav|>RR^&KU29@`P2-zmyZoP1Tb49u=LV&YI<yhQiDkoBo_tWTpkQwv8*I4F|1UFTVKZWf9VTindtrm-PhxTm5t^ayG^<+G7xph(magt4Xqes4pt;zVq=}pK!NeR4m70L5&UZ{=DwN8J)Q34izv;?5eZ^!oUBSAX@c#kMbaI_!dwVz2uw4_jw|tcO*y?*Kx4S8+VBGX2Y&~+yv)aZZzTi2rzne<YF}R}CJ_5FD?LS|DM1Qs()&_27k<$_Yo?h9QOI46#oU{@@CkizhP#h@*wT2xliCI{(Y99(Fc#&O0|W5`k?RT3+{!IcC<jeZ*&9~iWcVc`8(+-ECGT}U7p?<MywZ6-;nzh0B+Nd{U2JgC+`VR39~7w^Vntq`sCnP=BzL|<W_@pZ%#pl~<6(Fx|G-EAI@>AK$cel)KqnG1$}LvmcaEUa2>*h10^Q#o1vAc|PA3X?eAx$c3a$ZNr&Q-rq->H&WE`_QT@fj#M&}EcQ{PF?4K6ROSrm|SG}|lzC>^CR5YEDm>oSEbgAur))HA+=CS*G3KuzwD>^Mx6xr6UJnZ|J(B7vFyFaQG14mImGdT|&J59(R(rNv^RvU1b{rbm_l()Q#lW0ZsClpz)3E1%gAb*vxb%icEM!xE5P4NvOE5EVz91T|AVdAPuqC$hbUFojldYnE82jecZfmJBY>FK3qVQe(9-q*LmdVB3H^rY5<37!aRa=l8}`9;xv%>+@L8GsjPgCg7Wvu7hj}Y7^!oKm3EFhfa!|YIMu}=YT<a{x>_HuMA-S{|T@@edrl$r+QNfi}UxOIt#FL{;TjqM7MOT@W<N`O0p^_E2V+7Q70&`?ID9Eu6#AvE+rm<aV0fh7=vU9O{5;7?LU6V!(Ie^5r#QgH)j5X22a3dqSseJlBjq_c5s<T(CM3{-Q6PbFb;f4`%b>b7r=>B>l5@9UOh@!Zj|h(qf}^?qm_jh_q_$?8Wdt}#xZXlmBwsR0?-loi<!!(v$=+9!h&0<BlUCWNu@=mK^XvUv)KI_E7rQqB+eZ=NO9heP*u9u{ldf}MP|{3F|jSczc!|wGo#VDcKBOht%XwoFfp(u;{RPf_M4<|DP5bCo1<(T3-%^^i3am$9=mAJtrn3s-~`+{@dfu*h%XIfDT*D1tXf>sPqZImlVoSNUdSI0$7^A{4*{m(?WB<Qcz3;MQj5?-zL5VHwi53HqqL70;McNP)`O7zU|Z{KL|j2a!lXv&zzHrbvr?R>+|d%YLO?kw4E%x;y|&_&%<=lINe%)l7I*Wk-0nZs$2daFw9+7E)W;*cg$1VvW=_zcFN!0Ajl6)~KMgCDofgbdCu2jhal2jeK{h{K#HT2>9l5v1o{S_MIlFY+nt>iaG&@M!B>SWCy^puYQZ0r0@P8ud($lMX4o3FmKv80g>X&4PO?<=_B(OPR3){z}qCn?YV~bn<ay#_{K1uIE9XqvEX9kAZ9>z1VKjB-yO8liTVkVxVs^w~i6|P*T_MGyfEGYv&)}oYAB4t<^TXa)UfltEJ`5iDq1B=(RX63v8E4br9J!J_{8W^%vS7&l;s7>Pi67tX@NJFs1`<wU5uSt%+F1m&CfpiO^x}MIGEiK}GfO$BjckQ8UnY^`!DE*wP-?kdXN33^ndeFtAEFXt}JDY#|Kbq}fH>Lr#VUQ(|pRgOHa#OJJX&DTJ65vWSiPD$+`-39r?WcUMrBTObhUSq@L3;#pokXe$?4q#Yqq2Jiz=$Z!e!tYs6Q;yb_P=>4d5m2uvjY&s7~Z%wZj#VRh^Dd_UPuc#AY0RFXdKEjg~gi`{e`4HA*yAAczyYz0FkOw$3W2(RE%bnq<OPM$0yMT_#R8musLSQGTjl?Q2sb&h0fwVk5!cNupa7UFUASKDG+)WF-fIv7DobnJalF%LFDO&$_`bu-Mub&)4=zQfwd=V1)Lz;y?ScFW*QE2T16pBg{u<j?8S&uJi0k7Vhy4wzt~W5Y6ICH``mIia50yu(3Pw(WWDNU>TCzsSFa{A5R#9iMmA*VNgAVn(bz*170S63`_SF^^GoBOW|LcM;he(@VA8T($T$x80a&m}PB>v>5C2awkUW|EM~dLEu8G9f1-J|+4YA-|ue$h5O6atjU&siABMljweHzcU<${mpa#n&p_o>&-WygY=ef^wdMcHFw4X`T_3298gOUuG~@IY4zCx9-T!ZS)XNh$(O`NWk4Erj=nU_|hVmG?33JGX|1<ug_EQZmSNHZjJquDKQA%`yTfmnF7hL4B#dXb+%1+MLoS_vC%#rm58>X}|Y!$%?%*A8%zW4VTH>41NTd3?eRmHP^j`N;<%UjUST7CrLpAIu~LcJWk_&HBXPA!g>M$`fpimKWbfmc%MjFpQ7qhNCeKy8ITUT&np7Qzu|6Ji-9#V^0%%k0M3w)$Nx(2e<drIYCfu1`5XRHamJz_ARoFK4M?C>gl%yv1IG_`^u9_Lq7Jt$6|8`ems4hO#6~KU;zMce&6MRv4qtC;=t9SUvDD^QXVox4xx=x-If^=-*{BX!t3Z1R6^+@R*(z}O#K!kK0@~OP`wlbZIHIo|scRrF%}j_o6R}-TtkgrXRuO}1eIE;+v6#<O%v3EQo%!>CJ3IB&lP4v~Rk?@ud3<bBW1WBG=bq*N8TsCiHY(a6O(cmFjJ7A6@J<TP0FEbDV((9gu2}H%TC4}x5xw#3axENjPp{b6=+TEcmKR=XjKs#Nv~9sYU(EqMs*a87CykZ;?05;|^wXE80Y!B3O$-+-D8hVDHh>8q{mg{;AQd$JLF5+;!7(=}ON^a><sJtGAFzWD1nZ9G$S*A9rzxFKd9wA+&1*b1a0d=n!Im5(B^o+D=^OB~Fhg49D&Hx7I9HE%?|SW=_Ys>CR7T@V`dbUJHQzT9Urc7{WxR?YTbsCWHWd8k3IO_Lh`Y|WuOo2;A(iMj;adFBw+<S%5(vHxmvtT0ORE))grgH4t@Y`nb-sop6RrGNORBjKkp9t{l_#WCv5B-YMN-GHNGnB4v)XGwUbhUim`@(B6&G-W3B<f}0(*s9KL6NBA@X#g^(9njoTp;?ae<U_q0(t>NV;V3Pb5i!rDd^4W-oqNL+4MIw*fV**rJ9<VuLk&L)0*26qYXNYFE`4Jt>FzeS!;ljgAaiYq<vZ8s*Q{rD1<4Cp@VYA5@71H0_4^b~bs7A@1q**FbGbJy;Lz&i<wKxNWA;oHbunK|!G~#uIW~dJ|8sNITo4p;?-LLIA+~Vy+OrqYRom0hw*VxfS|TM_{RyfvXmJsdZ-;FNvYTn$+q^g#)!Wn(husWo$>RkC^Oc6Re0`kTbOqg}VYeae;YpRkj9j*1&a$wbSxozxiSj{Ke~yop<=dMJQLnHGe0JB+W&!8WGe}B8yEYz@wKd0f9MHb5=K~a6&fZs$ny3V+{{`q2l*4_F){m8sCX!Y5V%Uc4K{0=Pir`k8Z4s3_=>+=dwLY<*=mNP0@m&7#1Qw_^P8nqK|d9-+E?}LwTW!#F6o-Ff58c*B1yc3{;p?pZ>KN<TIB&CWW#-tGFaHj0(9E`#FOOzvsj8vpY-*+5NSx4P&n5Vs!gIiF@ZrB+__k*MFGUn0)Hy;F+(w5hRG`lZinBV)Z_V{=O~kVne>@TPYkz5{d$o1qyXK#dS?nG$hbx*be@larP!eK1EYwQIi#5^>8r8_PrE`Qfqw&&d)(HiD2+xl@F6r3n@QJfNLJON{gv`3R47GD3JTVtKH#K3Q?q~NH+9sTa&h%sG5pdprJnHNbo6>UO(TnbE)5OO?inb3j8zRu-OjmR2-}c$RJs;9VRM4#sbC7(wHPP9ybYp0wKe_<cXwbdRyXZS@UY)da%K7t5jQ*>>AbVNiUcHafNt0Sr5~SMpae{t1S<o<Y*tafT%rWH<4pw1u?NQwfXx?#wNQCi}!Y_XMTkf&m_E0B5u`9AdHP(v7mK7_NfmwsBAvuW`&MJ(IozXSatM161-m}gK(=qO^vc%Z`eT|hhw)v0m^YLwLUh6-4P`mc4BBx7o|O&(m6XRuId-*l&^kqd=7dUr5>7Ui5*!#FC%j>%EbrrRcjS;yN5!oJ%99n$C@c(5em|J+NRKlwt)07TS0tIk=z{q^s}>^DNm8c)+lFQeZU&N2g*<ad%eszk-(p^1`3W)vdf_3ke!3&jsS&J@7jHD?u7K@Tr|Y1Y)g+b?@B0i?P<EduFb~mODp%%-|Z(~7IrzU+Fp2Ye19DD{ft)X3gq};1E-C+$xXOFd5Vdi_BKbQJCKOiko;l?aobVQiLVj9nGTAzdbIOFSg9dqOkA-GD-L#xTCL=X8{a|u?T{&?5MByvKy$cjG-&E}z-2ZPBJ=LxU4jUVjkZz`faHeoV2L*%|1lpw!s9%I+rOkmltw@%!6<vp_6M$PkPnnLUzjF1)SL$5DefUZvHOo^&SGWX%a{<ZD&{kV=9%sys+ffCNLS69JZAdHx+~dc+kHW$L}+O{MS@VE4I~IMM3rKyIy81#3&R8f*G`*UXFB|D$!NPEFTOO_qv`hi%FFMlkdwH#i$e`o<k@R0%~xeu{>N|KJT@#dij<unG}un6K}opeeotqG1}ZnjDyyM+5;&c&|9MZBU)c?r3YU$<+nEQ;zPBGQa?Lm4G$>s_ke0~oS%Eqyp@<?tYjr;K0WMTl=F|&+Wfo%gUq{r%M@nD5`UoLlVue<0DbeS;A0=`c00!PmtY@+?08fPXC{i!9CM9;Pei)({kqw~(@DKO~p5=Una=I|jdN(g_X+=xjpDu^pw703)Gk;U#M+*Bd5c4^vdS=Y&NmZT4w|?h(tbHt)*zmiyV^;Rp_VF=>UKTCbMx#G5wIZtBF|1PSb8G7}<^_-i;=2^KH)q>tDh0HhwTap>NC@a3ykrC^>q&+bH<$P(_1|tffl_~1P%SvG!i3T!auCP|Scz0#353ydJ&8>V#;e2;aH^6%2mqWU=&?=TGQwhzLG6Hd;)fizxyVNJf$%3lFei!y2!sFc5_p)*nPoU5oYGdl--kE%18uVv6+`EH%#JP&tg%P-0-()zxCd6zH7F9`8~u5OCTV0A#~Pa6a}gl)h#FRNm~GcDV`ZQvJub!h+H(&vM7mc*NMsLZaVR8}-e5EHdnm*!99b#f+oGPxKtp?yU|_|cHvZ#8K<ljrI1Gr3jQK`A(QWOWO8>0NaLllC2AZge*#bb>^tq<waB^{V%*377zVMfTl33@2vQpo9GWYYCp2KI9zaayoD#td=Bo3NYDtVxfIp(ikEw=v)cx@p;&H;i01e%O?aEiQ<6WX*&rflDjbc+5=2TpRef9XKOvzI%F0@qXPW)}J-3%U^~j~#d9&|*zp9{!lf=ZCC5n4xc#N>M8d(LOcaxO5fEnw>nW%>a({o4@UPHmP%AND|NHn3o=~hY9LP_-d=rod7u*L+O?3XRiH69-Cs1Dz8fh`t@3(kH{F__1*sT*oM}H1TtuY67Taw&%*N3UrQ4EL3T}m!PBk)i=Zl@7Moo-d(8)zBXD}Dw@A`2l!(;;O%_EeJCfvQA-~kcsC0T&ebUJD;3P;LjB`a(8s1XiAdsR8?5j%acJjeL2`LW&Vsxz?u<?np2Jq4pdm@svC3M2$`{W<wMlJ??*9df+YfUBVNP!fB_4H3@n}E`|tcMH|wZ826>pE%NZ!kxVF7QSp-`f-)i%Q6>84Kj=NJscXv${VXm5=a;z`_An@Jv2B<Xjwucy)Gb<b9P_8JynwWZU)0E6~^Ky90p$+06}rXQBw2I731a6lxM%8bCEWtLev_D+-Ma<KOr_+_8CCp4GHJn1*J7fUb(N{jQr22zxh!sZuE5!935oW`lUsT3YM%eL)sMfhg^Nh8UNMw78~CUd48vO`%}``%VC`9tH~v1(ll|+DV==DPRu%D>re_xWXOkXO~zxd+d*htbda3@xtxxA;z3;kRJVPNVN3IMgE*7f1Ve2Hxtp$C6ljt9REvageVWI`G`Z4F6Mo*PDpre!YQ`hr>tg$ZR91kQFxNFj>g7y5GI~>1`h0Qyi+3vkwHkynh(^~z;{lV<m86T@Ot#A_A`%)Np?4MFRC5AN+mpaXL_J=ka#s>^Sh-hXjDC~Y@koF6SEO?r%4q{UbH0Tnl079Ox>~Z{~LJZ0%-@I5i>9Nj|M3ikoelT8Eb<5abZLMAsD2uY||H-xwS|kOSuQuY{feO9RQwXT0L(xg3e<lQ{TO=KgRk^o@sL`#|zbZy@1ST4>dO<S$ugccFd4hE`2bF&cU<DxJ4_5;Z%fBdJqFo(7{6NIZ6C;!q-AV57aWg19zU9XFJ9mHe%%80`0j&X?9r0&so-orogY7@p9g>5k!;?lE&I#D*JSI^PpE@wr9M-PRDzVP(P-+FjHBk7XHX7oBzE?|Mizo&4_oj5lWKtMm3<X^dI1w0M5%km?59?uoXRN^x^Ore#u232s7&OI=u=TA&v|XG$J*nmPF&>ft4h7u8V;pKEXJ_Cpw=_HwZ+BI@8|BX2&R0IhIe3UnKFoMGG+>T2!!3vcl^Do0_N(0=3O!phCSK)8VaE==2(9U6>1+a*;jjyPMj-yL-3Usocs+8bc`a)M#nLI&)}0U%LGab4w{{nBN(SYH`h`pOJHHp@~eioy-xbjbcvc!boGxE>i6a!j9z$GOmaRAPZ9%rZ}S+xap}_l12i#KG)Guq4!MpZ^?ZC<i3@LR_-G`Vr$(Gd$W~>S3A;d1iJuCk7iY{wS|4EcBMFDJEaS1UN5Gp>NS;A8-_aAz%+|A#HMx(iAJgA_<v2!Y6{{c<<L1maMOtObsnXn`A%Aps9<2ehiPoT{%Q9gehgF2GeDc(ndU_<IcVVbQcoaUgnKk7vB5xSynzjpl3mNS(7trsD@SY`4Bn+ci(&nSMqY<Gj`k^_!ualL5yQ$4B_8z=uL=B?$N}6IFX;(MgQpXz!f@kj<{}evP>PYkUJ9BDUA@d+gkP4e1Vvr;SAG#tT3^XyeWOCFC8mjt&|3sirFwNkHKJ?sjmMw4>i$1bw4hJm>$;}_Dpf7=#_|Pd^nxc9p#CcrtrCz%jMJE8xVVjPB$mfCgk#-<q$5(+H>T|2;Ps8LY&UI424?Um(*FgSZ$3n*;CBw$SMa0lXYt<(#CPWU+K>+cls!aq15M?3##X$H4mLBif!Ut5Tbv7lvDWCPAHp5yaR$OVnemTX11&jWuqbI*5zQuxQE^f^4(g)4*shLrrX8M}hzdwc@YY0>DycW&d(qfmGuC)l=@>?_oa8h<dRyKYz}reqV+nbl(u~}<mD#2N@lOez6JbK24?kn{NJ_(Cmy^~;TNI`Br)ki*<QD4L9tjmHMV6>BH~DK(3ceO3ob@m@^*e#0^J>1cQva|cr)r%DminCn^+;sUvn5I5d*A{E$Pk(wHCXR%x0sX-^UC@uHIr>n_bSJA5J5zDWKa?DQW{BSAP1c%(s+x}e1?n#v~XqDt)20$KV0p1JYs<eA1;Y(K6f@Ff^l#XeKn%RBiY`pl2(zr=m&aDpjK0OJ38UN^^38BX#-YM@DVKbl`mJ(w3gwKYPQ2r8*TmvwYght%@M+rGjP=&Eu}Ec5=X2NhM9YMwRM`PJ(M)W*k0{tbzJEIXn<RII{u+M%uqkkTT|*AS+lK|LARz4!VWKAz6Vlmr?UNrFwzS@j5LT;4L}O`gZk2#9|2S_V}+oDF%}PnfqrTRiT~f?TYj=N^Bn8S6%WF*883Sc?;LVtuXxCm5n=IOVTiAFd@A?YkuUeYdxtk$lpto?wE_|>Y%lRkFI;EF%i*_{w`+Hi;=O@jXsfWK3?zY^IQz9P#KjTw*MoTN;*9=HriXLJj-Z){?e`l+lAqOQe2%ja{!&`yLpLnW*%SkERt{Oxd*)VprZ-j5!oQ+~#}F|ae+vLLrg+Pj?1G}t$+K60{8}**`@*>`HFl_nvbgxefC|{DAqpsGS*S;|x)^?XI%o|qD(y@7>y3TxXl`Z|wypvqAcVyB_T4zlzwym8v}a=)Y~1aK;`f_Gk{VYn;Hq)}Wgd+-rsv;lJTw8rd*Tk`v`A@O@!|%ok!coVJB?wGLI=Xb362L=>|pJ<3?6StKF=ntiU<|1vE7!9Zysx7AxS@V8>;w4^pk+=AK1YJMw6(Gh7Zl$nDP6wiVTC%%!xe`<kVX9(Q^@}WCc<2M(46)Kz`!9-Q+#?M$;6+?EFElvEPkI5bbH8F)-zYN8msv$Tr$Xfe-7y@+jU7QtYjmr&{ljz6;oHZLQ%Mqu=WIx$7W`lIn<B3pX8KfP6uZbRDzsWjocP>9VoYbtj&@jL!-D(IIx4km(`iZD8(vQn4*C4x<{<vVuqXvKe*phi%j?1Xw(u)ZD-!6&uZNp-GHa%UG^5V=n?OeRPHaa{(3gzaTI1?b#nJH|c~q(tUWH@p#x?)~YG{KV{?)NdPw2E{GQ#>Y^gnrL!6HTS!;4ISYDw26qX13FJ>RH}fJfrA`6I6lc87(>QADC)f=Emg*SXs^Q?xBVt?C1Sj4n*N|eYt=}cch?QXE;Us{m!~C!SjKV?rlehLER%P0_l?$AM&%3~0=igy%xZousY_0tRA0iay3SH@1pHre-fXnd}EuMnSLlK}-4#Vn4`|6e8hItj0v_Z@v(O0MpK@#a`X*}%nBj3}xGZAES1v6^?P#!X)#GK6PB54UlEhRZex?rtLQH>R!_{`P7`Uv-ngj-9W$Pz<c5Vvr)!0P^@z+ms^21e6hX2c;m+ar?eAIbo~MZa!LS))79LRnhZU_ZjL-t^JX1quKh2$ELc-tvJ!9%7Xk(RfHelKvPNfFhx}W@#p>YIXaKR{8PSlMbf0#*anz?WTy>AypG3L(UjM7r{-Y2t0zYX5>Gf#+n@2kr#tb;8lKOnerp(e=&~iai6#k?m_z{-=+)X+$mv4+Ngw;PsDPP#gY%`)CzjDwwHzWHsSMxl$Njv!3$uUa&toa+e4p`?ns~;Bt&2`l?09wbbmKZw7HkacC7*(B6_M9pe54S$9SGP%WP0SZ{A){HP1pStLyKV-7w?l+B1}pDdqB<Z7l;JV3o|8mgWy(P~1B*@9y?1`K^op9{1#9@9}X3!eYHd_(aD$jHBenG$`RX_cmwnxK7(>5!d)v`*LqYR5gY;6%GtvXBXOXhF_7-jI>QL*K*3vI+VrlT%ZU?y_OB)?^9UD2;~OoeQyFNl{e$LfDu<Dt^FHD?dK(94l=4bOX9ccaVoV_+=k2+Y3p310x^Am)Be^VCB>baXKNK>5<b8Lw(0-av9hoURq+Yd8peg^Q-**&4v6GZ$Gf^3n=M{UbR$LaDt)z7G!HY#Zvr6q#cwR2A6!{AWGtd=6~Sdzx1WNNn2qbbT^E3v9fP3vbfF34UI%e4bH4#-CAr8&4p)LY?w=^QD95&@<8qY0FknEp=T+Y8Wstkq^()jN)IB<BC4(Qz7+gX;7x5;U{Kzp2o2=y%l(pykEb3q2Nfji?R^WnJ-u(5S-*DKiVqs@mk5%o1Qil6PoNVV*hf()tRIk9>cct8mpqUffmPmyiE)3!qAP7RgmvLd}c^)^BeE{LK3!sq^013i<))yOxhpYm?r0FWb-MlR7mEsZ#;MGHfisQSZZlA?Z1t1>dujsP-b^w7yr1^2sK}8%?n6Zt_q2i8P&3rLP%oS!<_tNdtGC{k*k`r}u*|_6UU41BH@tuhr*c09ZA~5SO&Ui?Tg4Z?jD~YR1J8&KVNV24K<}*xzb8WX3zekFbwyBZ9Lt@(8O2>UBDckJ|>YWcdn~!jg`3E{7*wj8pPIl|Me#2JYQ>kXCxS|~S(hvfKM|62&A;yTNO3m7*tYkd#R4I+V@u#UC;-Kdi$``jZH342G0+1ke*fc)mTMOztgo^*!>cy~Ov~gK`z1c8mn%GY?47S*eI&h|RUove2J3nFSMG|<ueiyL(>09jtx+$*p|9wb#M<JktI-73qTq(cMgE$>ccG)j}UHp_y*jA{SQ@ibug$~~a(TeZ9wjjSvgIMLQsKMME05_3e`)!xFt<t4?V)h#rq}okFqJHD;_>Z!>$$bm(l2hO=2zonSNg35mK=wT(ABJo72bOvHmTI|Du%<~6tUnumZ-90@-V^_AwS0TrVzyF?FsRJxK+qhbY-<}!YZD(BP2Zcu^meLwKzE12@Lix3VoH+PaAy36An))S`5DA!$khV{9a{|8?a*fh;rk(5boiXB@g4~qki+d*Fp!{`E@eUajOdraIle-D!;8PL`zM#UfnyHT-uqtLK6k>SE8*EdM*hf~3@N8*At=jvMq{Bee>zvk8~Cjba${UwU=Q)+@k|c{=NuwN(C7s34=`)i3OKLYKO#(#RSFq!EuDzxejQJge9Hu?GZ64kAop)E6KupYbD1NuK)dJuArSH0wtwj!Q<mMmueyz-*c*|ObQIqj2X3muuwx&<gzkVrV45M~XXH-#iTm2KNE%vhr~vI^^#TP>Aljgwguhnb>RDi;#pBm(O_;cyrV;9-M(i)t0^)NBc-gDl{kZZ#Ey@t~o)T05=7#7<f^0!Dn7mlE`2DpU1WJ{dA48aU9KJk<vM(r`z5~u{`(-(N9=wI5oG^lMV-Za?pS?By2~f^Y?*I6QO0<Q?$lbcZkc)+zd4^hs7(veCLlrwqqSSLHA}Yn{PxneMnhInI#jY)EwP+seESw3FMM+Cqx|AT~^lIN)mPhk`#Zs5@?aQ#NFjgsXWe*H=@X1F{x47`yy*QgUXIT0i6Sf{Cp5`#!L#C8RiY~@YYE!$!15D|7(4NPU^aZAgNBK0>qkzdDa{4MVR1NDD<|-^RD$0$)KbQPFe!VoxfkFRur5KjlR@wlOT(3Y-)=VL!z_=#W*EnL4Kr0QFVdU0hAj*#$+sJrwK%G#FlNS~@lfFQ(+6paTmF!sptMX_3RNeI@8R9PwXXp`AwkQyH1LnL-<RVCQuxxw^Jv`z#a8S`5dDk67I=aQIh8_h3XJ~>>er0A8b;qSLg8!LTURj^;_`UV=M|d7!8<1jDZNXS;bTGJZCe-t~Ew$FrZSp@msW&zcyPHm>1++C_R9B}T>HCQWmU2TkxyIroh*Ehvs#v^Y;WCl&Ca{;~Am!}+e?_Xv%c>-?V}z`J#+K(;TU&jC@|Qywb|Tx<PJvnwIghhJb8Cf_4}4xke)VBE(3lY?HXqJqb?!83Qw2rNXLLl$;u+(<UXAgd?ZMOBKS>VMs-x+&p-$yfuoXc-j<XSBkVn0KU9h?ss4#FaYue|OdQAeuXev@{`O+6CW(q8GmMk$4{}~=bX^2bOod^fVVCA(^(WT91YqqVH<K-Bmdub-!<jCY;2l9O&LfBW<S|4d2v~+9-icxR&u$z&?m{*o2;-P>4mh8x^=YK@o=RRK<!;ZDtH8P?y&;e{)0oZF%Wqd$R`o|Eicm_-`k7mq6d}(gQq9>)((n7!*(zBIBt9$7GAL+uX<V9Il^CW2fO^E~;{ZbJu4_!P2YgM=%V0C6t&r9ht#Nu@sPptDd%Wrc^CdG*bwn1lEKJ!sMco|i<+Wbj63UC~E2CuW<(@+N)`Y};>fW>V)$^x4!D;^#65|T?TSwrJoxnknqB3W@oE>O$Vc5yV!@>s9Ld;?P6BqO_l$+3v}b6#E>+Eye2Bi}JaM8UU5G;jbFhVAWL9m_r1TfQHXps#j~74oEMccV?uqD(MJWcWWOCQx6Xe@~bw^&q_WQSa6ne?<cjZEJ<MoISBAC2&owT4BrX47FV|d1IzTtziN(mS^iE;vtaNYyB8A8}N$YKrd}o<JU3wT9m}DwGTtDEs>@1m}|{o_O7iK)S3hUy<KZ3_q!v_6Zz7$suTmS1x!@?r;ImM8hxg9e00`>zeY9dRWh7a;e|VnZzpPy!0hz<y7^&NG^+EUL&A)!OBtQXahQBz&Ji6{f9iFz2LZrDak|D4*K8~d)kuUxT!#rbYuNf|I61RkJAXOFbD1hp1fw>-Ws9<l<H_VUSNkbBE?0}PPdrD16jr#au4fv?u9fAhm2yxh%i{pd(Q0d_H#M<pYbU%iP7^>QIK6eeZ~w^W&ula|2h-xM;B;6GAmd8`#SEz_08HHjaU->KNQNs?VJWSl4LF$jZnJl?24|E?11u-49-0G2NLy|212a*r#&_NWZ=n$)es99W)CNeoBrYNjGkkB;d{M;~GHh8U@;a#kA<fsVfIHzcoyn+1&E1Z9vIDXtG6O?=>Y`leMb0G53@kk9Bx0G!FvCjMsC;(qJIJ!jdGfno&Zp`}qs?1PIEit?+~`YT(ZtpP5;LjG&9*L%`W#+2GqvHTS9KisC9pfZspz`tyAv*ax#nKc;@OC>XAwjuSljPRawn#K!jVbqnr`tPy$c}UVzpqd=(_v<HHCaO1)+<+?7f&~<&?1z2B5d_Ia9x)cN9v5VMW4yAH9R*-zFooHC<^bAo6ecH*OQ-9MB5qT~gH^ydO-#{ry@aK~#AE4&MV7QLI56X6akFP%({ptSg@Yd9^R+?Au>g>6DSr7%v^@)AwYzOu-9DJ&U3wN<l1_&S#nG!Elvt4ZudKT0LpVFJ!-@qZ|(2gF%bJnbWMWoMt_S(kt4Ji$%W{;}6l@i|UVOGA?SST#qfssNk~x=EYMO){j&e$MO0CNRs52-z8LtW@+&64S(J*1WM~Nb&159@tF(fHsKJ_)HL_0xFzsWKD{j7sWbT4&PLrE4M0q{S39&6hFv24xp1kVWA^mp5I}vm2uJ2DFbT77N6H9R#O-B9y(VhW46O`?Z}p#Jq!k&y`6Z|frZ~XruWf5$F@vEP@Y_qT#|K<0>lsg)Vi+4C=$4B^cp~FysZSxR#R}0!Pxex+deC4r{6}1j{J?3hAwa~C|FC3i;BvzPjl${Xg2rj3wtIpV(Bkzkx1wmnNL&u-iV<2W_YYM8v7cykg3FyzgeWh{?@SNK)MyJ~tKOX?0D{6PU`dbuxK#Zr=aN1MQ)^{WjLnw}Ll5)?8J&ts9IP`{tbOu6sllcTB`7pxlAt^H#-|3bOeF*=bR)P&XaE+1!EYWsZqCpP4g)g2)&M`ixU8C69_^}H>0U*biIxiC7Z$66!%Sy3j{?(>?Tyy|P+wv{hA5t3BxzC(wSq9=-1rNA)O9-l)M3Kal}^x(MA9`DXdXnHl{w>P+Zqrzd3zDU4=o;ea{;Z4yo#NS>?+d27u8{}|A!Qgbn$|9+(tTcoY#>;G*YCn7FkF+R1|WCD7iqwN3?#>rWeBrM$n7VuD-9t`x4~nH$AX?!{hCp{6w_j2A4uf65n441+Wz?=D~@`-IuQ6hKSP7Ti%`_u}4CFm?DShG%3;v-e5&Z3FxI*NiZhj=$2~iX%Cb$4icK!CO1#Xv0&doDa};B2_IqVlAPj89#r21`s9n9fK4mN48@U{<`sxrTq<(myZ1d1X0%rweo@G#5`qMX4)CxuKm;mVh-5Cm4%Q5TXKFP6&+gx!-mWA}8&|&Tr-In({on%u9-q4L$~E3B3zZ%ozVO~!nTRyQhj7p98EHmTKu4N!Y{-ilO`35G?!fiuq0%KEYi8qT*I#=!hyN$qvl?ITAjZr2OkzT(p2e_%wJp#^ryi}x)CkH6Fk_Rdw2ZhO4wHBMQU(DatVSghXIn2(>&*A?|HnbtCyPWo%EsU0f3q@^QCohel#{YpnDFf`#Ev%oEvR=&Sy#Z52JRV77d9nCVzqF(;mJ~4J`~w--!~-Fpa6}F*S5rYn-;iO`>Wd@0mexSfP*>_J4Ww|f>yzjR1nEE*CfL!MSqaPQJ~X%GC)=*oc|ZpC5V}W81)`TN|+lOjj&8GBgiu)00NK^+(2T$`VJ9F$?~=cuy>}4U5$X)NB6QKYMoY(p0{2??9S&piw{E0uF@;^6|h027)GA<Ja;{eXR**gKZJJOq$9kXd|4-|XFoZm&U*A@Wk)T~U#0jog!nB;!O$IkNS4#0Ss*TH)bT`ZtnFwgSWvF)hn?dA%Ff$93IyYdJ|v>)4PJggN+fq@a9xYG!4FCH#d+O3-mPca6q-ZmgwENUiq#BYENNZGKFaJL4b(r=F)(`{q9?4uf)kbn_WpIV*I7BeKHG*oj?9ouw~CO`xl|26b-#U-uYN@~OoRkuFEz$IsHMq`0<8zj6hgffk0(C=yT%=Nu~Jq0P68W@`_W#5VGYZ3FZ2kt?3DfK6)o0$hp9)_#DA(;&<LvycTH5&dbkY7J${7Te?V#q+y4ASzK{7k-bJSP*=%S%)DL{y9kX2_DO5P}8QH(8<<?%pPNaa=I`9<cGedr!;)*p|^AM!4J-O~egF0>4#7IsLQ4QM3KJ|AiAnjkKm25|`+CDmdh31d5!0dbOaJgGEf+pN#PH|uEH;v+>9<#Q8i&=g>{`t!yLceV}@|TjN!<Hp)=YpJ}A6MZ9lZdXDBVEdm`UvQMP;f*{eRv?CNRO_~0NCO@QGO>qcoHMs2tQ{|i2%!Fg_a65P{YH{`1TPKI0%=`|MnQ1i{s)Cg~tdX9S08b9ytFO;|I;72lBf1sVe|fno+6+do;8SB;c+mo1GD~#1a$PwiV!_lf!Wc#%N!v^vWAA)Y9&miYo~nC8y@UJ~6<eAv(RRahy+JD2JAi7+(*!><L(mr9aZQbkE5%>hY{GaXo4SHRLv+`V2YVzgI0~A;LucfoeH`!0+UVRd!!~msrQxij>T~0=2daP>*mfYaAE}j|i6rf`phkE#J-GB%@xn+QYYYq8aHEC&Pwh_ztcf0giBzPrY}a!d|)J%dxO8l_%*a#)Mw?XyR8vLsGWQujlETeVFpbb~t!x{wP(99L<Yn`k2(nAldr-;Us4ihJ`5I>e`Q~xWC|GpMYfMS+#bc!0w#wbHb&=dfjPNCcrpSz?0GDNP*R9U@4d<81Z#<WOB0C+FJUWEMFv2%8R9zMP?$Q#*#}%@3kJ>Nwq6<Rr?l#1~~~T2A+_B)?ya3b~bV3T|1Xr&W3fTWDPsUW4!*k64l0!ND#_0o&#+Cb-(fVzUgY|iYv2G6|V4#es@d`WRhDs7`K=(YN~B&c|*p0um?k3d#y);rck8z5w&&1E<EWO>Ln^fx{ZC7%iDS{@eTy2svIMCpe~!mEO>`S2E__cWEcp~+eC!ug&=O8qUExXK{Kesq5%=x1V=bupXEX$8p-z|-QeGfSCzfP8=XZO$)C<F^<3e;(nE^9x_ExsiW?h7cOT4FL|Av$KU?$6UPHQocX8oq7?m(Ho4G{~?Cp^#XM-?|PYeSpJojeJU&-op{NLbG=nss1G*o`S1Np@h(4NVAag+rX;l;!Bv5WygfzvX8lmyN4`u@uVQV?t5_op4dT*GZHbQag0_22`o+fKZ%<i!#-wKs5J-uBKkIiJH7<i&5Xpff!z3Evx>%-|VN0~eQx$4$j15g|h@8Wx?&<$>{fQ~v=SNdVQ5mpp6xQNCPby}2Nr&ck;Oc5?xKfs{WiHiC%&^@8`<ZBdZB!ff0Rh*)5t1(5*wXMp?qu3eb38EUIwR<8}XrQka>TjoX<{{u%D%>ugG#r&G>uqdj?drV&NaIXkqQ{8431K-4oR5bHsx^h$rx7XIQ*K{~ZgUTPy(7(gEz?xxD{1yX7bcG6N2rSo*HSkRYfk4B)m^#|9(4yVF!7wxb2Ea!g##>Oh<11>)g_KTo4uV|pm5puC<}R?$E#Ohdjmk2ZTjFHgBy!>N&(fTk=YJU=Sl<rjdy{)ZvTERifc%SmLwDxiS|TNdwBEr35zQ#ta^|9`NRQI)ML2Y(0s6p_r7FV%24pDcb~z8hH#Mu|RA=b`9wP4SO*taoUG8y|q=*&M_54-|qtTZH3^PytjS%e2x<<}G+x@*)Wq8f*2;iD9v#@@7+qltKy-?jdbS9mf*@>H}S_%m@@wNGmW*^>sFn$1?qTxJpXn9a7TRNe<x86y(q^Clc@Ngf7r$h|7m4VpK0ZLva_}Zv=|1X9L0xxJqtqPHC7*Iac9@?7W4^WM`9sCUyl+)4Hc7970+1Bo9a{M-kiaNt)|B{YPerDQ*dmgp>9iDbB{Q$1`cy<m&&i3CEMLwOM=z)ETD-!xmbYY)d?vlJk+?rvLE?Cb<pps?veJW#ZIb+<$f>p68mZU|PoqFwEu}ZC|g5)HUf#EeNafDw-d)-K=B&F8aY^8e6mEXBe5IKQ%VD}v{f{V(Gi6&~C#Lh2&-irX3r$NL-d{<-@eNB9Zqq3xS+)6j=9drgB$a9Pb?_-y}l7VZIa>?4}+lokv#R5`lI088#YKu`+3mKrX(BSq(&&wu-2bw%%5nC*#h*hrbuf6igENslLf`<?ZfUgvA0~#4WUvJOH+FZ$gEI#0mbyB;77B=^R{z-48yR-$k@rG0I{H*6;dJH2k(s4z#N}V8QQ_A=dNo-;imWJJ0&)dbU{LoAn_k_q;A>-YgSUejP4j~3~zpCPS_H}=~&C0E+g+e{@Iy|V*Tn;)%03sn!3bNZ5OF&;OGlhWCxYYNkc|yRTM1GE+<UR~j4jlE^6P?-QezNiUG@KQ5+EyRAy0mGS_O<2Q{IDp!IJ2Y^csN+o{53;0+tNq4_LZgbyVULk^iC*cOitc!Oa>W=6CF#AoWILrgfDaM6>!9XBd++*Bwd0VBJ%Z>Wxe|nK2*D>NdwoqIT2t$^s^Rqp3uTF<FHgKj86iK0tZ$GJHIA#dtj{mi!t`A<MUf?AsISLk#~s?ZytfC#+$?tm&lB93zxsW`#f<`t|%q6(=OLP%>WJZR*}S5%n4NE^dFC@et8<Okq>lVkF_sAF8VWXiW>4YW^q!KQu9VYtnT#}C76n;+k^GFXYwbVG3>O{X(Xrj)|86V%HAKvpYS|efP~c$0=<lgv3`VE3i$%BBcKCM<%s>H3_er!{r2zX0Qgh8n%G_Fh*8bSC`gXx14;;gg4+8hHWrfAI@=o?lUD*YfI6Fc2vAeFC{Y>XJiLRd3C@Xer{D!bcbFDF;f2@~7qaivb7(g94dTA=u6J7tYU8`5P|i#ueX0R&I9WmQ4WztW#hI0*jn!<ES&f;UpwHUV^v)U1cgn#1bsyR-I;0R25=ZG8?WP8@)!+=FovTE(nNv8Jx~W~G7lsll-XMruXLS;nn%PxD({|+_`>=&($W%D425TVHM+YMd@E_ES6Lr-S$_N&&YK1bM2)XSEB_xAEC3_py_6WM_7*e|*@M5Z_nJX~6b~|T4=mYphGZY$QZ8+>i_%Ro?VCV4(CR7cWu-gXI4aQ7Z8PwR<!lrf+ayGo%$eOzEKzZ9W;`_dMv#`p*PB>?i2UwY#)$kNRcud@@4hA0Nm2%s^mGo*>qy3h4FNr_|-N?=??S2Ugi{As@zaL2T5yJicVN-mO9lO?Qc1g{+|2`v~_bP~f`6BIm6R!&64bnmI?Wj5lP)faFiFoO5{E`FzadcwnhYlV51$j@Slk7TVfx$uzW@$a7%1<VofI99qeN6$w<%^CbMAAm_dMJj=3*R16yjC<pfDP&Rn4No)G(8uL01LE{Gdn*44E0BwlQDQTNs$2**JQ>C?M2t2YV0)JY*))*AyWij_!|N-5`hZ7$cBP1{FHd|#Yk^;HOED1;+!}Y62TpLF@)jugRQ|AD|~&GO5%R4>ntZeUJ)CbfZ>bv$F(cl`6B{uX+iN8$4PDm@~+EU*6pZa=L0%&kVheVko5VQ&7K&g!2D4~i1S{wyODUw?s5+j9H*h^GS)f9$@(1C6BOx5vzh6^$OL!l3lA0Sd;-f(gjs0~`|jCK(nefu4KfNvh$l5xj#UyR;ZY_qlqJsvF)PzpQTB^g1aIqOdQ>q|n!H}EHX&a0B^ELc&3tcm8yR!rl8WdKg#*f0sHV$u@d2+Ow{6i^QVzk*7Es&Bm;r@x46X>9YAV)>>r3=BVQ6>4%rzA!D$i1Mi5yfD8PQmJY(L}|LyQ0LyFAFQ`^8E5E{*ssQ-rM=)i`^2Ce@imswOLZLx%i`$HKqsImk}{Sn^rBL{btyZNgL^o1GQlCV%9H-Z>jpvV@linFv4^^U0iP1B(}YKLj$oUfY#ei>&l$A0f35h`#oLWzTL#qa(<V5OUahwVHc%$gA6G^99)QDLt?-G_U!B^kKJ~1uKIsfHj5=wBF;e8_mpuk+6a7v6v5G0A)7?DsJ-!;KBQlo?T+kI_MrjR?(Jhb!~y9QL)*kFEhRx;Vb`Ihvq8|PBNtPK~<KnS7_CS3>xOpa7>IrigJLH7-EcoGKc3<=YH-sl~$WSBN;>B#;5}16=xb#uAy!mX!Jjw;wB<^_`%oTySG-^?C4*?m5qbVE(N)7<{&t$3%Pdg3%;PEW){Xko?mM86c!eCvOAr-6p(*vIh~<sVUw!iO3$3C8}jKoKQBymlSJIFL+j?frVt{NHU&d?r^m`0IbBMdp2+Yd9}>L<C&}sD|5F%`^z`XMVB<9_0+3e^Ly{>yItMLAs`8>SUrbyhn~L*UmISgu_S!J6DT}o`m}EJUIn4!xQ}}vs{#jys2W@lk7&5cYw;G6Ssg*_?BcJQGc!gS+qmn_asFzXrfGkH+EhQfnn`Vk`Y{k&=4Jc?F)LF%wv(qM$`;v^iV*YjDxEYqnUkAM6Ok}-WYYmCRIP-j-Nf9H@pu>lMKs=a%ZW><4<IL4`!oR@z_Wk+(m7A|vQ>OtI)*a4S`UqoFLa~>JZdl}>4KK@KS^7mPr6<V96c3vxuFqhQMjRMzu4E2!!cNa6UarW62eQx%drE#%GnW(q1d@Ypv>FUd+>6_Y4V)=lLn*TgP;C6+LF%0y7k)7H++Y=-i()#6%E438vnOy9LYW>gqS2Tmzp@l}u_G<8?)MGf#c6eaXTnOK9VrC*k`WK+CBK4JbrVLN+9g1wFI<(kCQ$tgBrZOY4uS(I4js{n`V<(_QC9%1Wbn&{1@YfE?aY)}Vqh3lvIrn7x+A`hohC7=%QWct%aRP57Ot)NoRWOwgs|3T@ShycSm2{#h~V@_lCIdK1LH|}+=#QA!vn_+1957)RFkZ@&2YEckJK3?F6##o0Lko6vS2lL2d7}m?v*lN%@h~}Bw6ZNV{=87>8f}t_m;5UUZ4pC#En_XIC(s~2S6!So9!l#BUARUfAn36w<8OXnr%sY5K4uMf8Rtb8~!5feq$lX&CK$T3J#*4C<erhZ|iqVi}Uqhy)c4;_{lJaO1N$4^B_OAw3)-)pi(1@HP=hnNRs$AITq-4L6;Sl&RkUApD|aMjp*hC6aq8BDj@)jGTgR?i3kx4aN(cSi~~bSAeY0?GT}&hr9kPiRX=0WE%eND(i&Z$RQ+P+%|(_dGPl?C_Ud27tF2<t-QBLP6qb!?pk4q_!^{Pi{*WwJ(kNoD+9|-xKNs}oP75s(8cj0WCSD)Zq2L$w9x9%w-}$MgF@B1co0|lDk%~T5nw`v#Jl2G3bx#E;If1jCcl9&l;OY$KcLg6Kw$DUW7|g#IHMhxfNH+F|>^g(vs<59bm|<1koL7r_;pMulHIvw8?MKH|Gz@Kg32VcM8-yy^19~U#Q`}(-jRrXl2#+&8Ag&At0-Tn+$HhO;0T^2VnL*9iGB(z(g@-z}WQ7if)i3K<9@xB)GomUZY>FiW@>9fCXAuxdrlf@F{nk(8Ocpw;b|u>$04>}M{6>dvHLbdUBYyv734#TCc#lWR22M#&|L+G1SA>{-t?9%Teo2efIX8CwzNzXP2xI$|1##WbCQ@Aktr)ql7+f&<@@_(OCXtjoKp~F|=yqOSheK=k!|wz*ly3M4oPzC@U=HRG|4D@!n{%gvrGqDB>q6Hnt1$x7+i_Zfk-+M1K2x1!!VsJlS=EQ?;6zB%t5>J!pjO=&_8f!?S*vL7y0VlSTuJMfgNv7^QNSL~r>|^cKo{p=YgICYJxIu;k(*|jMX#WNmJ|U9ci$08B%lxqhGfa$7!l6C_KS-2M?jw;TBJcHS{kR|^6L`1E#^fo?%ZeKu2QD_UB8$cOgey>ssz>%$IUKq*<eM=y_jhVHL6DPQq&{swg_Udguu}dJeZy~`~7=bLcG;ML@->DEm}cR&*YX<^k$GUQG?6EF>SD&P#k-ClFJ0Ok<*b>2pRx@M#9j<di$1AITj1l>H%yi8{<c>(x&G)#<$>1d(?LJ`@7XyURMoLxI^nS=}}<>Zh&>>Cp9%uPzuq^uFx;&WEqOMK;K!*Il74pkpkaeB`4T+o6L|4=!g`=kZDXVIG#%;uoL!(C?0_f8Wk8IU^dCII6+Fsq&hD2rrxoqB{WQ|_3#FVT%QRju3@C}Ly$5^p?K1tPSrD{8G7)3!o>080*`i||HsCVXy73KQLJShssIGb^wR~9G3eW=Q5<}nF9`fR#+Tq1iIWQhJ!tce=iP^hx-=x#R!<o~gtLq=0VMmD8{Te&Om44Y<8E!9i-7A}A5uFIqD3f3?i(Hi;q2x`v#^zUS}jj?K=+Wo+QCVEL6)ddhjBHn-b54Iz2)n{3g1h}vJho&K{|se{jDH(ZQH#ZF;B)!%2Vz-H;J5zFV|pQGcL>w2nZxI$dn+fhUqc?SA#!uc|fe<p=O%oK5vFo4$mb?*s2GmX$Sem_o=^wsQ}bcizQ749=0h&;ExBkF2knpB}MGC$4LYbXwtN#1mDNb+2^hLQefJP+0Cp33U}?wyy$9XS!k<V(K&)3FMP6~YhMn?*bEzRS%q}Ub=DM;#szd~);T?&2_jFk+K;pd19T2kW`zUV<^zhJtO$WZ=e#dav=otHcNxEJcx_z-9D0=`I?t&jKVkQS`|7ha9j32jx}8uQJvik3kyr~u<j7Jvz<e7&g+Hr{jPr_bKwqVwv6H&3a<m3)nu-PIiu+Rnr9L857=U`*|JPDa-G`GwipqWZ6{}IFH`(d}P3mQYizDv{(4EGy*?aeO7bEz>kB9``oodBhZrQQk#4415y5HvlTEROXWe1wvDASNEL=#9VE;J;!)LigjLfZh10z#YVtc&(#k?e$3jwLp!16SQN?#&3?ONKJK>`;DRcX0{%?P4ROg0I%|)kA2!2Hb;#XeOw>UuygAoy!8)dKpfAgVpi4xNkpjG);_n-`_dKd@y8b{DQKw^GD1O29NKqGQ*d~`{xmiM!Xe*+>$<30#s+oFUC<k=y8a8Orp+&{#CG7*^%)}o13-Os5g&lTGOgo0<}v_$QgX*XxT!MhE{OQT!IGSG~k&bRs&C@(<^^DCFRKlT=9kW36cu^AYb?f5ssHp@|Q(4a{ywjSfl-*3ZCd0y+iPpl!%gHiTh&UEuJ`Y^oHF3X?%mV0c3v;dFy{r2b8k`Q;UzJl#Z&Ot3mi~$^Yk{f7Gi`vW+DnuKQ$=<p}kbNmsIGyp`5b{{<|F$K?Ooc%*O^PF(dycgzbv!qx=9icjbqK`1Bxh51&CmEp@&kwS{50s-?;SNKLP8cUSQ!;+$KE_ue^?TTMGOAFiqC2W>TUvCwmcL7fofRI@SLBh(weouX>Yrdcn0;DQ^6D<+=DyxB`CzLkCmYLSxH)+|yr)S4A8Rn{RpBbssNglv&rhP90o#TaPvZBp)DkfH#m(??GOIfd4dczJ9Ia2y7in)tR@Q<di-!I;0)Fh=srf>4A?O3_gGl>@O5R!&tU~I^E2cT@J?=OYZ#g6o9C8fSG@`~XFEEx@Hq*<i_2E@Td@d4S1Z7A>}c{lj)wqf~3EAvG?_w4cyTlViWBRxTf3UtK$oR0uVLQ4n0oiNOebeGZ^???Jlnq7L`s8y0MATv|Il$Txri$OyNoo0vfa1$7kUm5*DH@wSoh^hg>LJQ272b)atDs&FwGomW`)CKO2hH5Mf`P2G5h-)OCe9K32C1*5y`o4pSTH2tTquZ$89FqD3E;D39y2W_sHH2$uaN?(!R)9b(W%B#h&N}bDC&!HNHGuhJ8!e=j0yqIL^2y*9Czx{7<2v%yY!Op9bNp!kxr6~G2<1Onj3&cm)Dt!tE=m-`H_Z!4OBqf0Dc<K~5MMO-SJ{A}oubYc+H2=Ff!>+Z5zFSFqjNwTnbGMQK62ScLSYT11RN(N&#2k|MGi$jI%b&>EbOyH8r=_{jRF^#O1%ERp)MBjTKCDe{yCZvZkwTu$G8uxF)@b{e^DVajKgJq78zR(@ZkmB?r%w6+Ja-szQcd3hGKO<e?%8x^Vg3x_fJN><=v^z4U!hKNL61p;QEc&!CfH>Om&`l%=;V^Gry&;CBF^&C^6Kmq6>ZnZemlRrXGF>Zm+z`ik^^=9i572;4}!8u0}rU>P5c-dey`kU==GvGADhVHNrLm)HQZMYq7Eno2PG)3UtXVGIXl-+YBkfr7O4_Y0E}V+qvSf<E%Vw<D$f7US7|Cj&^W7ufyocevdU@<QrzREU7TYPdsnPi0SEL9Bf#>wiEJv|6bcp5Ka6D2u4#O-_+&<p=C331}8NIC7fCug@p5PnJRcMP-Nir$3RY4s_-G`&)K@b3kEN5NO%0maTjUXAL*?>fWAjBtRWpeUS>=7<}jiBuG1+Jyqf8)O4B&@g*bEkOc-c`Vo5I0Z-W6-Db6wopFb`X(VcHJqrOA{wq*UyJVNs#?-W@S{j6JA3WSr2B!+0zGxHcqbh;4L{Y&y|(Ol``uXBbm%kp6yb3lZOtz2AO1c}0%KG?f<Ey8L+q@J&}YBDF7#gITOcyfVmNqTL`q2xD5?e5>M1f`LZ3xY)z+JfLKI!kk_k%|KY=6)23&Afazo<<lj6!Ir@dRNPegPp1p;kSS)8Ub;Y7QnbH-cQvtSe_iaJ4CQ8K5M>8q=Nn6Q892^p&?G!H6PC>Ntf26L|dYds*6O0%OQ%wa3gphV(8?cE0No8sFjK$krS&KwHCv$^QCAsIJR9bTGdLm9G=ttDRXI)nC}UWkHlXWJ-WtD_$q+@a2j?%ZtfAv&Z3m98l?Fl-R5Lz>&4n9e$r@xX`nMZT7w1c@+}Vzw`GT^<_e4td@P!;66>lS?*arDLPbW<E#RI(sAHf2{vw*MuMN`64(~QATL50-Ukv~>*@A&a1~WrfP`PN9kG9vk-30F=J)xdyB!h1!w>hKNZ*cHdaH`EUj<PJp_SU>{Zw0x8mdlG3^X@8lB`jUacAu>MR?ugEkEtH!4I<}>+P(SP=Lk|jL-I1rF2Yk7f|l+`oQD90?~g7Jc{;Rji&9T%@e=F%!9oIEji(q&nfQ>B+j<+Td6JYerId=Md@$S#000$mDtQ2K0FD51|M`Q`_o+%%tE~&6|H`KfS6gmx)Ta&Kd(flDu1opOt5HVj?4W!J9qx-VKG~sqS4GK^Q8m7OcgZfl{dHUVzrTGhzoC5k?=TfZg%U=&I%TeOp}-l~%Ee7jDFb8We%42fWe)z^0aAeEFL=-day{oZra*}U{hscd;=0ZQhXxYwU+C{u>IiGU*sAb7X6D!`l8+77iq8M>satlr(siH428Vp#r`ihT^MkI{?E4<_?`H=ne+}Ig_Ji=n$x^#x^Usyh<vxcq>i2s;`JgXk*6DFu8}h51-H^GPIZ9QI@%>{B%RfO*&@!@e*?e`V=qICjg=WAhTo4NGaLJaP3v=6xxK{fR3;94cDbzcnc89qd3yHs+PaH}u*89vnjJ6%of^<%Z;PTKeABSNhY&zE(9I}{tI{*q46PJRzZPweSL6kcu5jWmWP(z*iw4vmuWJ?AK2#v0#Qd*-}%N({i`*-`X<n&H4gB>OO=K*eHwq}YcB;+c2zkvYKs6^USDRWj}6dWv*$~J+pK++(&0<KknhzMpNGGQ`RP)vk{1gC8ir--Sg?Br)+k_F2-r!uFrSdB^x*o@HTEMU!RRqzTNs+BTPC&<xH-#zQ9>Qt|$&n%8JR7`0&>sqU>u)(nhap$PyogHGSfpOKW|I&%_<!3!Qtl?sZF;0d@1BJ4z!>cZvk%EFG9fLp+5EvjA4<*8Q9LRB04mBTpFpLFTp?@+{BiytHcD>styxT*ig_>OjFguKl#uc6}K(*E{;uv5QBDR#Z(!x<!5Ohp;USa1|?$?zJX)Z>c3|6$vpCAL6j{$j&lVqPW?ZW)PS^<KqT-m?{AIko$;1?_UP)TFHW`|aK?t;4Ume3E2C)?QZ%22@4nV@~3deD^}pbXB4NSV}(2cU(~Vy=($=G&|}2c(A9&uX`18xP8>T1_xmy^#QSb2%n$96!T}R3n9<u-z-(g4j<@4sKsS@M>N;xXdnCk!<ss+1&RK6k&wH!}z@WPgI!{CIbeQ)&<uD_^3A`@Q=1#bQ<#VJAQ+xDX$$i>_Tlp5olWgOXP6#d5yP<Q!dOY2(K~I)T)?pogo$H2vm_R+qe$ScVJC9$TDsW!u&$M#%;G6M+l}Z1u@efyH=IJpgFb%lAtxKUn*XA?3go&^p(Oul0T;i76V{s(8a9c>=-!gPyi|nZXP~@uAsKvW7Io(Pz7Qtj^e^3ls6a95E(T_o~7^KQU}a!^wNE0C4)%PX=%?Bh&RHx6%M}JP=e;qO{yA{jbPr!v0GEuQ7fVUY$z5s0LNA@^@Z^1u2I7@n3<rpMTNgX-3oVm*uvpSy!l^~a-UCsuU9WD4aORsWzqsehloaOun-J<ne!%UZAG`R+Op@G^4F?0F>tKXow%i0Q&br7CWaSjvmBxmK!#0_%F<1k6UXgw@1>dyBUp0NShu7-NCB}&Cu|%kcGtF;=r;nS_sKw$TtAv!vp(FOsha|}+JnV_s8<lGQoGYGb!*e?haY8Pj}3xMm4b^~cg$CmLNWx(f+&a$3zD334?2wgwn(`|zHNyv?^I21YZ^SxSNWPU(YUA5{ncp!eSQ&~lLj%x4P6!vRb~Peh_;nI^(s`ckuWn#1ph>}dS)*O0c53b%i<ZyZ!FmD4Vdum@t)$sPspS&PpH4qrYlZ~jemMrxR3_hV1xW9FdpbMLUn0;;IMJ$iK3axr>%vRr-_Ew3TTIeCfKCUvtdH}CQKC2x%%m^&kTS*%w-D9e`N=paPiOuUZ`Cz4No}F0q9Yy1YCa*3g-VBJ04G?y=Bguph}P6Q0*lYi}cXTXvH((%t@h0!?U-ko*7=DwFfQ@!i@wrJp+c;r5|SZJ<ll7GF=u_$j_UmuhP<S^NgJWe>!Bn{h06_ES$_n(u!`GDi<EKK8i@F*m>G5_D!~wn&cShiM*46$gQP3sr+l87;?g6r4!kWuS$q|$x3cwIL}5h=wwdA=95frB1Q=Sxxb;9S_J?P^7e#8!>FlI#%H#U39SBmOt>%5?2)Y#Y`A(p@Gh#%Z{p!G=ZPcC29xqLghO7ZAd*SO&0d2hLvZiKqdp4up`vI`(EXn8ZAT{Gq;$jHec9wFH_Q^ey<>Bd$5k?7Wwld~C_>^4zaCo!5{~}{<5XvmR;y|C!^w))iI1h@DWD=Kg~t5U@h-brX&(SK&r~b+N|qFWHyf&rwfTvb4Fa~cHXNt?l#x?4>PF(v!UP|(X8qrFu%NDI1^i<+ql^S3TSNreZY!W#u`HAeibq~0jZML4Wd73ig)Og1t9Q0rE2(&zriUIb&_CNBdXauf^oeWO$Ku1+rMkB9m|h8z-_6350_Hw*E#z_AU#d>@w?W3^pZ!donbAnf|5b343>PQLSLcraw?ye;B@{X|AS3Ii-*Af=(*~T};XdPR#pDE-+55(e5d#F!XBwr?#g1B_ya?$hWUlE0g%=;$u~!=3P;T<Dj7Z-l=nkp9x_nJ6fV$|DY}Qh#|1GRkNl5JRao|KXDn%F8Y2EYVx<18j>|Ytme<Gdk?%{Om*>tcSB*{>V2X$1iwOixG4TO(iWI;->g}sIp80%BuA|ik=X$;{2mWFDl7=QrJaC|B6-Yn&`ffni7Ix4exo|JCL?$r!PArvXc`>AER2i>i~32%u?X$EvOu_3Mws-(K>-DX2~IjCe=T{%=3-r5Z;-hMv<6Y>?aaLLj}AxMy6G4Mf4mz2mDc*40R(Ilq~g|ImQeJvlO{U^hTqWlmRxw0&k#7|B#ZQ8Iemzxv$oy$60qWC5pgkKItg#gA;;r>{WiqcmBU6k~Eln>(rjxubfNefC1$>-9Uzv^)j4j;`|ZA>>CHS_8;6%(by$cG52oh<9epS{AJn}Bx#VIP^#4E11!ir8P}#gdqT*wCega<o>CxZ(DF#S)0f;nL5lX+@GJ2@mK!SQ^SH0Rh^yD$M(%b;wii&UP}Z7$H$cU%kWtx9%Hs^?I0Kz*VnhzPy1+sNx?GSIH@k_xSxV8P}Xa&N>@zKZeV>o?<2Qd(KGUonV$m!i4Xu7yrcPf#IS4O@eoK(Z{>OmajrurY(tVo!iQo?M1zMhI8mndO`<TC8wVTT2HaxSm80E7GARD9+(w4HV|WYZ1uSsBjMpDy6_3tx!@J!qs{M!{JN87g=L7+tS>kCWf>XtFPk^vqU`u<KC!IN=g&#dZ8BU96wk*b;o7xe%-!dNWOwYyRUhj|5Z@gK@G4I)s*52TOTc5cAT4`?<F~jYaymKU|Fx)FR!ex(m=LK83|u%|Gdbp$<k5ik7_&?jv2OE_9`}In&S)PN|6u@uVFoB`pvn({44`mE?dpIY7vUH&=YNVw8Q66HL;oSb`Y`O)*}ZMxo*#WFLWP~}wR0xDWT`;Mu=wsu?x&?J3$f-E^j?(&G#3{e^MSD)qaf0r8D87Gc4pg<Xv&UF#;KN>_OO)F@wxx%uVvs{z7ohHsxZszpG+Z(Ntf`XyG1N*+E#M9#gD%Ce{27!y_GX^A=uHR7;YeCGjAGSMI}XM^$-Y|6L}C&+G+cQOh4hR1d*+>w|W_PE9OJT#0wEj1nlL$y5$n&3Xy7;C9EHa|E%HtEsv@@$nQFt24lTGA3&(R(hC5zZ1d)tc4e~E1JEuUBI0IPQ*FoOF{O*VDt(?!bP%DD2E8VLf`h>B5<<ES{$2NyktG>&Ge>|OUUXNW3d9;DLvj4!TzNv`M>2f&F!z=q@`@c3?$(6f2|iIk!8Od(WT~dI)z4d^RO{8mHsN+wCp7kmi`~YLAA={9+vTz)oW(Mll)H8TnGVqc!$OOQi|>?Q6!(hH6cUG6dcmed+>u6xdkQpq;laaQAu!3!Alt0lg|aJQ27+x2f};u|(ZaQh1df$lV~JPk9m$=Ita8tQ`>7ff5y+Zcpy+&~Jf7-G(qEifxd3~M3q({l`(Bq6J`%4_CI6VuTrLTHAg!?z{ApHbfL~-=+=}&vMGIe>97(TiiDHj(4(2Yn$5-hB%&IG^k`lmLT9;6g?|qL1lnRI1^elDYfdr1gm^F>o>1_J4jgdi6p@Sww1*tRk*VNR#J|Mb{y|WEyHY`4<zmZl`S)oEa#wYT%z&W{5Y`TJ*qX6|;+XX`7yk^q(>;t_<u&Bkvx2Kaa+DqwJBunj>lH=mzDLmkxe(zYDu8Esi7~QeHk%VBeqj)Q-^(`2|0wMbL{n|1IJxH6Xr^PM61WfO}Bj02eKo=|l4g^H2SL#`{$AW(21=;nRJr4dUA?-%bznRPf6j+ag!>lht4g=T)V7OhJ83C3T6#WG;^uX`f<|(ZssOq)1!VOXH>f>}G&9x5FQ9w*~bA{Vx03pWVI8X<QR>)!og@cgZ0|}>w0X+_T?@)$-foU9eK^SvD5SB$F_RUy(@r15S6GS~1L=Zwy-vNu+$~`_!j%{AR95gBN;ZJ9IZFR4+*oe%}d4#^z&E3m`M$t83wnn-+bMU{`k^{`p=}N-SGViO8$cqIuIe^;}<U)L#<EFz#_2Kj+B*&&`!7za|)0l@Uy;bwd`muhr5V!MhIwR6++gp>vM6#kq*@2#b|KiQd<da}4f%8!53rokOZqp(ICh%dQ%OTV+EJGp8PiRRD%LYYrwb9JGqIuttAwyeme3yz+M!*LYJe@6Oe*)_wp?+prz#1qiU)%d^id-Pq#1@Yv0c@>F`&ZZT&q2raSFNd;uW@j$orL;01Wd$u);9;5UqFl=KBI=#oN;6cSG=py77*TYHi$}e_Yj=95f<s<FwPJc7uZ9{eC~xIdD?cIiWNg-Y<!_Gus}H3aOK>B4>e2y2W(`wW~T@nfqJ=5Df1le^99KL(=B2V{@}S;&}n+$#J7m7m$c}GU3HPM=3q6=K|`)%8oEzZ0<u|d;PbamE~$v!a7?h{M!d*m?-17T+<ua8&v`T3reY#BIl7RLGNBsa=<mS)Fn3jyeK(Dl0)w>|ZKWj+!b$Q%@hP+H(}cxQ7K$E*i}A=ID?T4Fh2LV9F(uA97UC-kHvEhq@35^&Okqi~wk2(TH|!ifLbXn-N&GA72!%%Y%It9HXVCa?EE-}snnknE(|!W{_zs-9O%HPqlL_*AAamI=<(v;MX5d?~E{uYTrK=`P+;kTQW7{9HkGUpB=Dgzyn#zysH|hT>WzZm(%weGdxbbwwJmLpac06H5%;jXnpd+?ZHyIVb0Toi7kaAN&ntR1Vat5ph(Zn>Tw65g$*G8Z71J_99B}x-YU8k>(RL5gADMpRDR0FyxX(`u2B;k|}lQ~u4JpB?Ml?Tzg2lPQPMFQn8ctz^%ddBi-NLkFpWW>y>))rRz+QKea*VnKJl@Pe;R|7zHp$bLl(l;aY7L3+B=Y^c7gTbv*Y70uWhVWp4%v_gA?3Tzxw*=v-*`I53s4B`p)}QuE15x@iddZI->mg;~F9J`1cQ+qmE}1kbUS~*6C?^7);DG_*Cj4HoQi+Zcop>)FEP16Vr1^Ez=v*HO5){0mpW!TM<%1ZRbc3R(BI(r^`N_a{JtPXH);$Q(jeu-=e0T7L#MX6F?FubfIRT`603uH@AQ163@Tmr9%)WO4i)GR}s!I>Zg8&~yPAw0ms;W@{;Qd9S_oV-2CP&=e?ZEB(YW548C+Ug(O_g?Oo5rwLch3rXNwzbsGgXB;K9oNZ<Q}?2;1~wjdzb$1)5|ei)nkY2{~Ss4rAwcJEYM5x-Dc{P?IIpL^sqIfi;YQ-=Pe9o8hC>~9Q_%}mHLp2b=H9T|MqEjTS|Vd3K1i^+qos*{}5M<G5*PhMKX!+yKdGFM-ZXss3(Fp)5CckO})_syoIx@1D<W>LqHI~AYua&fj}G&2(u)M^yUMJ^JPa1KEXdcLLCp{ulY2Oqw*V|nLYL<!;sMe7cC2kN|L#fEI@|ihm%?T1xEDf=e1e6jhWpo$s!A09j=hbIY%2{V*SJft%a(M<*1Y-Zay^(7GeWN31$Ha=EDjw03R6T6Ay!Yb!N7cfK2CH8`+tRe%>sxRm#$D=7@}>t9%j}FIM%#exg*7--4tY7>TaeqBk(b@fS(7{&`ww;l2?<@Gm|$;gjWdR74=#`j?_Iy!8(!R??|8lS=5sBDq^eSzOB3!_4fdb3E^jn*i*T(qB3)-Riy=g(r2Q;pX5U7~r~Pt`3_+`sDsoXmJ6mm$wNwE|VU^_5MD-hiST+snjPpwpFH4;{-<#UbxROu&kA(JA*as%jF^w`9aJCk@&p;{x#*^Oup2x2YLBK3>;jzok+)ZCsGwvtUX`EdE_4P)h9og0gW@#k()-q#9M|T@0BbY%d9(#lEOT`In152#;BPLiP^BaoD~qN@=e@=6#iG8lA@Qhf+kxMvs`!drT`#wd$I|y2>6A(f?&0D4N<8f!Pol@f`U9tA1iCa3`jh9-Wa3*3!#W5BvQzjXd}}#LP(N=c@FRks4vI%GC6a|h(CVv^(HmA;@}?n-$e-xg_j|wvUrztl#naw2JcoCi$t#OU&lmGJPsYrC=r@XQ%uVy^xl`qjNm}n97wDPVK0b&4E<cv+rcOMMp{zCv-n_h@^sX%m8Q<c1a$EoOHgaVtGqe#@bmnkOg1w0m)wES*9Qz7m5YkaSfTLnaIreqB|Sdn&>Fy%0GG&@J81GRqU#!weMpX9nZ4&mkmUEd7cfktM9yM%179?HM{1q;nB*I6w?5TRvkH|U-a&L}|5UpKn3Qpp6_I=O#vdo-S{ucW@u+P^+0)UTErsu`y*rqSH$i}|+mpeQ^ogoxfLfXKR#V<-Gi4>G(#p`tG$x5$IVaA+BgP67SQnOn5(nZ<_PGV8e#$6h|F5u}2seQySiD6J>iFPw;x&5eepMqx_+d7B?gnFRVX-*DjQi*)BPLj>ti?D*n=GP2EdKLoF1mWQZE)gK$o-Vux7K0ppiJ?~(UnRFBO7^}fj{44ga{Sds}Nu2Kue$qXj^NTvteN8A9{X}pA7i$(_}Fb5bP$3(5msHK#EZ1D1b05TdYEO%{8KMb_6Q6&Lz@pPqm^a8%N|C%#zDcLKdhT4Z(!LFS^A=6^a?9g+|tFxJB0EuVOcq>_W@&FC=_Z-X7-n{X$`d4YVs<MYU)&bRj9TJT0wqvyCkVk1cfwID$-)8!X2NaGx?Z|CF~;3Q7XLoi{%x+~5q(8yFx5@eyJX-l8yKoT@XtcgWo3C>HKl(R@YPY*rFytb^v^%bK2|4W{xxxc95Ohc@YSQKme=mt|yRQG@%D2aV>hyAXfB)RIbRev?I&wlk<8Z@WZbQddMgXUUf`cXk?I=SEW_;}d$YJYqXSn~9+wHfSOnp)C<+EdsJxXX`dhoH%~Mxod}dv3RT5d_Ra4qJPhA+_pIk)Br%Vwk&!a*nAB^>2h+s0!mOZ?Z)H=VkOn3=SKizcIeaet<PI!+jg)qfKT(+4b=^2z_QO#%b|sO`KayyCqmDa)(XT|Frv`pfommEpp|sY1aTom!UHGqE1`TBHDRRWeUo7Q^}QTmC*=I}277WG?2OE0&qNaKx&4Q6IUH9v^EyGq;?nLFMn;>hfmB?NvQ$Y0$RBzELa{(TLq9)q%m76d|KQQ4<(qDj<H2qJx=Dn<J@!dMo967O`QO+rEh8Q4sm)RJuiP$Z3+XMI28-2$-O0S^Yb!mjak{Z%@uDJ~si{CZPm_B}v8n?dt}U6HTp$Y*s|m5DO1cVIdK)oaC%XP7o>*MDh*>DKa1?wc`(C_4%&lNF@;sy;3ADDMpy@H;y^$y~ctl76xA;a0un07z@5S1FsHhe}T#kWHj3<WGDQr%&tdlrI9oqF$+)CCAaO1IoFtjoGnVcUS3DKJ)6>9EQI3|Zwkq3uamn1c<D%-1C8SEqEzN`98yAJ4rjOPkw2CJh7nk0WNv%z=1>Lz~xt>L4qO@hYSDgi~L(voCo8{f5vr~$s8p<Da{i~e-|7>hss43a7X4?9xx{rX!tf(z!Yg-eLmaC1}S1p}O3Byt%(F2l2~$3|uNJ#t1rgVRfrhHHRnn9Xx|NidX+$)A_H#VdB*=7lcJqr8dd$D>^Hpq_@!FrU-cvn7)?M9<lRMPlLm;m$}{gOu^4CVqcY3Qb9dh+kv3>EU9w{eogch@?nSa|MMTCc);^brlIyUZHj&B-Oy*$Oe!V3eOswuqWu17K8#x35eWT&XRt`#|k8R&Pw&Y8~3M05k(m2LWbf33Q#3IbkOzKTIH$AD<X4X<7NULX65G+1_{#pO8QCdx5j}${`Vk0QAV19Aay3kh<hQ^N|#8mJAjx&hTgHCYxeMD190B#*g2iYBTPq(`UMIcU;q9OaZ6>q&(EyW{ca2!zj;2&guG6O0kFMMAtxj4pXtULh8vFH`0m_19t$5+Y>5I_5sfvQ$_G6phT;@1s-;p(p0h1$66FnY9n&e-b(J>2LOVfW+BmFe&74)YUZTO`)nKbiXfK4@$wD731d%OLVMa8EY>S|Q*!@S$QyLMXO3cva<6O;%>?RS%zGVILS88e~lzX0Z`?>Ub?U{pFG1h@Rp8;LZV&)f_>__;h3HWtFA4>xsr!kjkVq<%UE%(W2tfrWdoXLw>;f~~{tY#S7LQFRzlpyW>YBV{%fhzNXTO~?x4^6?!`_!U2!z>TXp5cC2DY$xQL$<e7jNR`F${qfrL7T||G!<m0RGl#Apf6ht8ik?1Gq=2T&d(0PcX&mtI^{rrPMT)WR)F)?yg-g=M>fG&T{4iTsjrya9U;HJq})t>lg@10O2O10TesvL+}!fztSt#WV1o0=fbq0wu_ukenzV_S%2%WU!og-9*ON-jzbqwf*<4G1SUFGA9ajG&G;aA;Lg?Zok2%gZ`3t;7&!blEoYtA3EusEGTiq^<*0G({YJ@8`k_rSV#uG<j*Ce(ONj?2^EB@*Q^k?;W{bxhIh6zMg1c4B`@MdqI<$bKGJn4HJZdk@tThbx>2G`kGki#m};c;JJw5aQOcM^t*iEE@z1h<Ayt!fyYLG*~1o1`*DoLD;w#46p?sJfv$LIeFGa)l^_u%lpj<^!~)?+RJGr%!~Mbhk5niqElLsDgC`qa*#ikR<BhO#m<dt<0waM=mfXO^BbEM!oaF8fw2mSY=eFK98Zk^L#tSv|4KUen9rZ&TDg4z>s~y$W@GJaS{*1)}?ucppk~fjV~fWM?sxI-i=Ph*F43s1fQuAQ<f>5=8mq{`fa*nFay)1ja^tbYvi;S^L`kV)1$<LK19LE+wQdRDq~}2J}AXEdk9?n;?{DyGo7QWPQqqFR{a5B1OgN-F<O)U+ayPmM|b4UdU1)yO8-oE=4XFonn*OizgME4Qs@nv@rJ#@sFHbUfwZ6tBB=<hnWN6c`dh4Qq5g{|?l0-NJsayU{JZBre*lt~ZN=7Dr9KFG{no43T^3zqcEtf-!_hxGB0P%2%?Sr7(n`i}GDFsEQ&TYjfd~RQ4S-($KyiNQWA~n>0^m+mn35jFHPlFsI};!&iI5U5kWE_yV%yu{GRc}_M<V#6fExqq%7n^4J95aL;GRQ6edzvzbSes}UfdOBKNN9O_OxLvX51Zw!PtJy;UzS{Sg5FmqUB9ty36uQ<Uo<T?&?i$Jq?*?R+b)jd}YKQw07m(vIgpnRqc~|x~HpsEIEI%Ipm!}?AKUzERSsxG>)~QL$-{-Za$GP0{NtVns3}&FPH!?YseuFc3czWqiXXpQH%I4lsJIS&Uvt2bJD?)Og`*a{MLz%6mzsQf;@uq{W~$ZXRr4N$uYn4be^D!5xN=y*apaCsZH48r(NZd;jQ=XVlt={&d()-keV-jPlBXMM#V_f5VLw1(Z+dy&u+@F!LMDUMtWttZgixjLNKN;ay$CrD%?qT(g<(@b$G)m{F-a1Ylt`e811s8B#_ohqtwMcXN&hjr0E2{lU!)y*8M}=#ciypyQVMy7!fJ7Bvs_)PzqkH&{7r;`62|CB<e_FNXt@!N&~qw%1W>Xl+_rdq{D&TQ#K#!^Po(op&6EnbSTnL{lUnUo8S<;N8wF&zu#2}B)5mD9#nidHYJ-}_i0%v3q)a(goD%x!{P&5lr$az!<=|j7)v}fK;-6U=z7E;FmynqpeVA4#shz4PeMsVN6C<weiJ8esZ#t{?Qx(wb4Vd(H8iz8LJ`w=6`wox0^Fk+@97K(G;(ke15@MatH;&L(>4vC$aJh0hv%GlbQOM2hvV_)AvWr_zQn=`MND=(N2S1PTqvPK)lp;%HgPY@95O?_Z$|uR-ZSXfLuBrS7pN9PTwU<a-B8t)JB;6SJAQSbDBbtE6!gMWP`dsb(W@S3M!#!Pz`|pl!*xj`Lr@dO$eA2?XhsaEgHEM3<7moT%odh<So-MmX<m2fluLA{ZgOo186sCgSjQry2``?$VL#WSj#?3-d=E&yxq)YbNtYMufFa434d4JToT!qbdG9MqsjM1&y82`iS!WNxdIaQ_>n;?`X9n})9r>dR;i5_~Z0XuPxg(8w{L`*j^AEobL1&E7c(BQGj4X?@dkpy&b3`Ebe#<{uCDu8SH$24Kq8ltpGV8EJCzc@TMPJw~t$U(-<;a|OV;Gp(7VrKs-*52dqa?*>bUqsT_L|U;{*riGV5zrtMl6R|R$-pRbGFGyEM&)f3Herhz9hAyv|!n^k^v!9nUX^qYLhF6TkXdrFC>wxUGW~-Y5-biB$*3er&hkeiO7+dM#!z~)&aBAd}mD&4#`po0>m{0$`+L|JrHY%+5klW?(Pa!+)aQg+8+C0^$Yz%RoCJV){53J3@<#p`TlP+L#qWezPr17r{tF;5z0T47ytl303Z+p`~nsOJYjvNzvTOgI^7-3X7kiSXmQm-S0|45DYdxl^H)rG&L=)4EkDZUuPan+CX>lX7jxd3{2c9cI^9%N8{9V#9hl|L!iur5Wz49yo94Qy8!0|R*(OA6H#V6}r0|V}0#Zodk;O7OJ74{<<n{YSs5x*FCy~8o!wMl99Uyb>D<`6KP~Nw8=KzV%3!sKRpACJ@{~UTSjI?q|7~%m!gbNq|!T<;jt_Pv$T6XBUmd`bO?`NdaWkNDihc3qXq@xo`=uW5n_)d978l{vDVb2E;Ae>KSoU(mBbr@%SI{T+{QvQR`#gDMx#pxh*FZ)sV;7|Jhri8TP`<_%jN#(m2UsHcEN`L22PWpVhbRLUj;j4b^1doQLR{5{2hh0_jcsSdxO~sfXQ7sy$MO`g2*kOPN3_+PZM3Iazi(!<~7U5GrDg=D4230aXPTb_dCwbPc9E^8hFg%w-qd;X$hKyzp_4zb6a|c)y(A~$l>@iN_F&GX>=Pw&hNcmm#r_asyj-^M}JSeP!Ojauya|<hkZKbLP<HF2S@?d}qA_5m+fCMJs;X)u*j+G(5s^Mqo{s)NQA;AGeh?%Epnt1Z4EqV!4B>V@ki)a{!xo-U|h0RCxjI^8#CQML2rYJ<YMzvPv3hVE`wPl`bd8#b@s!}+-`Cvo4S8`*6yZs@NgniHRVdr~jNh-kk?^E3}NtF3OUdJ0lw=+Vz@1A>*vFy17)AXKNyj5e8g+uATYt?8-WpJ<4sO~vKmc@+cuik-sm7epys1CYJ_$rX}sX!l@0f9iv73Pk_{zs^{dkA>aY2&}gUnihLME4*VgoBAADI#FuVjl$iP8SVDfdYjnV?jRti20W0IoGqDgm8C5s_k@P-f6<XflB0pfDV+p2&6bb8lAi-5s5=j9Oyf|bI<=h8Htzd7kSsaqyAlyD%@o%TyT*nahC(VAjLs;lIXvTITna%DNqD=cpw~E917&A9m^ye+O2D47eE~s7^~}1J?aAp5D*Y1NO;r`S5!y@OhW@w2z}el*m9#+Ko^z_4f5geCN=o=Pq&_eaJt^LMBP-BkX@2yt6Jtydvh3}Yfhb^g?bQ!C{M*|2V;DEJo7o^smesx5Bp!(1>=HIKNnt$DUuId2a|bvnEtT0lD<tiqi?i13Ne4UPEh=_8y5tJ@tM<h{GH%-!t(|Xb_=xopMA=A6GGW5)s3C-4|!xW_G$y^UtY7Aci+n^?&Av=0Fby4^573s2!tJJ#jsY3{U>eI3u9JqH$G!ub*&Q5IXML1D~9ede7{yr2%86Fp+zw}QnatZE%~3Kp9VvgZS!;#1y@fd1j?YOoG;6kqv46YCV0aX&_VjDht<wHY2mBb$yQY$4oAh#d8apr<M;7|eYVZ?tp>Jcim(%hgCkyyb&I*7GO-z6=6|p;&rTj`ohPDIJRMtDRSJ%9_H^1f`f#pnGODXnTjkrtyiucz+O;upO(qYM2bDFX4Je~hSR_}qmZvs6ig$rP5tX5NLLVWvuyliSx|Kif%ZvT-^BD^pWsOVjepU@*FcXxT`!Q3HYI$a(qBAsPJP#qe{Ja)m10XRG)z+y*AE~RRuokNpP6&OfJtCqhRFMJ^tiXi`P(-FzK8lQK((v%ItKc8c$1UdOXFn1i2C^Pvbu<Pn4CYeng=5n!(Y7@E9MrKgR)(T3KTCR56m5J}NB1)mJy<Qshjc-_?-q3{zWZ6dQ}5`tb|`d0kD|ST&OO-<p^g>wUdQu~JH5p{f;$=wYcwC7S}$no#xAJpP|V73hq5eCWI8Y1jIklZ+c90zRj11<>P2NfN@F2cR7g25EFMHez?MJ+G4X8(A73+c*a+u$?^_#PHQ9TsU0azw+7-2gSm!8=zhR+3kN#Kxrh>B1&SO*hlK<S2<%7QP%?LjC&{>oQU)tkG-)3{U!1j0P6UM5+m)^L%$J-Jl`_VzkH=MOzo`T}#o9-Ze#}lqoo<HHE(z#z{hFGls_EPqx&|$YoG6q8(^B&6&6zBja)U_F1bZ^()?ICRQlEiCDngVH@z?UuEqZ2vh1s_7_@mri+^O_F*{l2B6F-l-WLh0o$8@`TQb29tslUJPZ-^6wE=iq#=Jq}&<Gp9dy?Y>@owQG_{1_w)^yI|Lhho*8}63h33`T&QdI_>_{mP;Q1FJ$IuBVeSKxJn;8VN0oZm(`5A&&`f{a#M>{Ye~kUH?^!eYH-NH=@u<#ybJ$jbJlB;F{2Er7JjC3#Z)*7NDsn*&}d<_28`;!R*c_aflYx7iwCt;K$=RovRb*ttZHGcg+skY!Keu(1*A>XTQP{`A2#u+En4oku|ZY)UMr}wPkF;TZ@-BO>+<SE#m1__ud4>*Vpa|8>C;qU3}e3Fy}(?iY1z~wXxPn|n7Q3|qFR^=-;JEbpN0>^=fk_)yb}~05OO$en%MVI8C65p%4o27*#f8=L8?-;ZZ**Gs<a9)$IGVP`WAM}z9>m7L2Pas`&Esqu@g^o(vP(QPylI{ufQD>f$MYY;*j^k({!mE3Yf!j*~-(dj$EOD4uyxcb25u#YT073K2b}KDNi{kW$5PP86j$I(ni2wo<1{iI40%^&X4UWszwq65(BM5wW@_H10Eim8e$B_K<H=l21{pyG}_0Mi%44}p(x(fFsdPSPe#>(hH3g&;}@uIOu>D3*3QW;30Lrb#IP3RdBiI7PM8{W6k$>&ZPHjoSK(rUJzX^xk+ZH=7HflDx^iI<W;q42(B>T3I2LNCT38KB`o>i!I0k5%SC{tV(E$lKDI&2RJR&6^;o%LSh%^G0eJEDo$Kuru#k~ax0wk)H9HRSgh_A5`D<RZ;4AnM`&4#s&hD32Jp=A@bMogobGL-=ov7y;mb<>f6kmnAH<z=We)v_2Q)ol@+z<SyR(XQ4k8<<fu3XpCY#;4nb_WQ!oU%h-hOhlDY6baMxaTwsj98FkXxv-@c1FJ+1eceC!Bs9<^wEfkl!eY)JMEMY6^^5T>P%Ga;Le*+eZap}NHZFXO8%l~@ny`8bH3BYC(I7>xNx7C%*F2sEfP{OdXZQN{j`03F=ka(v(nX>{t)uG4QXNdS|L#_~Hzj#^qpJ&xwsyg3A=o<1&MqS7>O}@q6UxS{`0ZhZMTgp{NxMBZNOOw<XEX{J_<lzDo^3ydOvTixcc|U=YN1;dsK}^Y26^L&mbZ$ijcS<%i(0D!MGFnjD9fpiZ?9TSRqdM%ws-m3GA1i3(}|X%-umWTbV|Q@P?~B1id7M`DhK03S~B&anr5x7mE{w|VwG#$2%{x2P#9|M%j%=Sa212#QZc%-+AXW9W`p(WuCqE)7*d0^&)WDfFfLTP4TD)7RpZ$}d^X~(yq^gkRcc#9rGglDaDPbqA63Obn@xKV!4hG?;b6hx(B9u+d<+R?bC1nk;@?|+m>jU#j+6(m9Sa()nT+=o_fGe(eWnBBPRTJ!kD|*gDNc7fbpxXsRIeW&TXeS!Qs_;RmR;INiX_S7i83Gcqe?Z>fGHHpgde?Ush_P<ysew`hU?lprJ%HatvNrDgc1C%pj*sl*Hx-PR4c8*>=jCt-Um>b#l<QOn|JqvuI>C*`Swyfxv+r)siXEviw?7?_;d(v%9ho$sUR^81P!ZE$0)T5(FD|%R_TrG=348-Cu7o}xy|N5h6BfdCIR!HiBKq&qKN~@*A)to;Cm0HMG*#qgba>KWFq0+VAPF@t@f$NLzj(e&@_x;3WJH-W!bAtL*}7AFpnkj2E8G}EL>eKZq?Z;M=O8sU(#1SqoF#sg968eMGZOnV8{O0PCn=6<Z$q}Yf4>o5khyTypR2pGTR~a2PJO0elzltZ&X4b?a6%oKL6=Q$~7gA(v--2G=6*!&ZhDG?59vd=e#JB*sw3jY&p5!<iX}-lM#vgrt-aO&VH2Q?%-3lWH!CzlQ6#g*<w!|d<P>JrCgFIB@-(D>5T2M8-x_ea}m<{(doxGnX%nbB9C4UG<IzH9$!N^|9$&M{+e_mxg37-nsPOKPvy_20k4gyM3}j)5dZ)H0JBg492^@-1ma*c7Nuz%$<YTiA_x)+PQ}Wig`g}&MHI?7h7oBHVL%25fYAg1_HS~>0un9;(dUKY828<rJNZG=A>Rv2Wv&r%R+Gy8xLG3HbgYKn<`zv1<86F-NGA3<JG20L?a-1WwMA??_U67%&rZ^zqtmmQg!lKbFsk2pWIIgz^(n+BFqC^eKygC%vw$kG?GPcM*gtKl>e$5F_J?SH$3dNcDOWw`@d>vmD2G%*7Ztvou;%$%9fQ0LE?Ldd*SSA`1MUdA`DOKf6GKQVEY!>2YWk|9v(ur5*3|i%<vZk17A-^jP_vL|K`rMJzSmR{aMs)9jhH}VJ&{UN6eFWP;gM|ftwT#Bj|6s0F3L6_-H9)&D{66ZCJUX73I`@xh?;a{3+y@+Xu{zi3xcI-D=LmL?l|{m_Lsm0y*Yvo<9K1*#fRW$Gk#eAK}RcYh}p{g%LW#$gk<Y*p`e^KwcV^#ay3WBG0;2>6JKEn20Z8^U7K(0w+*&pYzO*tTVU<yM_JhBRzf0Ttw*(YsOZAy$0FQmInC%l&iKH;BGg@vT#%DGedgJlnU#<$fKK{s!N*Sm-TT#!woavhCNS(WL9`?dJs`#o`QovpTn|qqI6UXK>Yb*%w@=YnX;Jh!@iWuaEVx2yS5|1ZLXC0Y!rGPoaGxD3DmYPa1ike=U^~aSq*Ki{+4l2A^3QWHQ~K>t%j!T~4+l8qFP$!Z(3#k+G=U-}rkK;?E=)Y4vttGI+kvMaXPH93-^C(hpYDGAwpz5c?Ry)CrxM?WuHU56Sahps{{tmf0#)NiA{e<RJ;ZAeYCxcQ(7+1w#)>aCKrDGPF_nPix3l@7d+(LAsbzO|90D^A22gP~c-r@H91;L%DJL`s?H)Iioir~IKUMc2+}LbS(DOC(;i!j}!w>Wg@J-J(YCsH`tGWP9aBrXiaZD%ycrICEI5d4O{!VGg<TZi{C87z`MwiuR0)l?Z?N(-`44+wiAFOAw#So6-tM?8&{B3dN9OM*fhMwehJ0N>Lpo^qIMo_gCvDUC!n{q*WV-8^O=&TM^hLyI-op=b1KW}E8T>Ncdq5--n#%T^%zfyzWiFJTnQu{$^w{4nm-@0GZftimXBf>{_uHKe3xZck=Z;n4%Ak~vgz<s0?==m*w+(}Vsw6$^;p*w#(Nve8(Ab<un2*M@;!F_0Rso;z;oKRLG*RwU&by!EkN0ZS6^{;-B*1$5P@A<U|&X_olsW0hrU*SP7F%Q@*#`}QxXe<r1jv$FII^4%}Xn<jAZled=Am~=`VNTuN?kl#<z8WZJOvSX0dRp7My2%SM)<|^C%t?f6Ffk;{{&D2>FApX|_Pj|D{lL7f;|UPf3EHA%+)J+fZ~JcMlYaSLBuxksrdK$!Z%nK<)FOva9aBc=DJafD8Qz+G1Y1xG4$f=@e()5#@eqoj>)dB!FanT*$BEr7D+-SG2w`j1tm9}#9vb!ec=}D&S2b-K@@TpTniyWWoDqj3u=|!@A#<wrF-ifJ87h<)efCf26C}&&O_OS%WwwdOJ@F|QbTQd12}IKNBLR_zO0*b5%tT}6xuoFuU7GWNI6W0b2{`WMrdBqcf&XRBwI~86d*7xb#Qf<_3oxIG_d8J%pzwJndAw5aoRfpqB2a0xsE>7FHUn>7+D9$TsxBgu#DPXb1R;-YxkyDT8m&(L^)9a`1_Bj9*xo>|Z`0Y-s_iqe)0$<hXeq;6jLSKl9fe~eo}Enk<)Zgo^6Ejjcj`m)1V!vUaw+bA@rS&z+3bu2t%3=m=$7Qn>W#&5PH8;4gy<Z2+QzZF@yZ#>@VnEsIF!AU;uKaZoyaLw>b~G^$|!e)J{jvfy9EmeQdED<Xo8~4Xrp%ST91@~>Cj-zE>$f**WD<!4>}$LZxSK%mdarHXSX!qx)2J5;kSvBGY4*Ead2E#nts{Al^cZR_hxGm+_LNgcKflbm47GWI}?<k2kL8H*$-(XX$x|vE3>8Sz))m!M}?CN<a}PdOm?<v8hJLR5a|GMuA&S9N*6F-s~`IQjSt{{Q7=E-(G2PYRrC4}EV#Oe#7>$`&J(Q-Ik|+xR7zrV$K9tD(H&tRpYUE0GUq>1hZaQ&u{bcJhTBr~VpN*EE6^0W@>(;?h3sNBjan~-V}aUx_88MWVkk4FAxj^@Cx=(LCDw<$PYE7C=yOj6#KiV%kC>{y1^9Tizyh(Ih<|S*c`U&lThnY8#y84!ivF^Ne*lEyhI1Hf%d%iTRrQI__)!DY#4JphO0M1!s+L=4z*+`u0NPLq*vO@VJ@3esNC-?GPkmC{2Fow}YWc!APLik#y0WBr)B4ZGQ%4nGJd7=$;cPz5T`1e(x!@tSGh{2{Xe|dI?3($Ni!yPY2QC3*@&9aKs0dWdLXr}I4{_g*J|>1Y{S!I@9h_g?17?6B9Ku%7D^IRB2$14#2z;&>=oT_Nn<%cipPm9*%m~hcd3_#)J^rlC$Ro5bVfs<6&Sz!MJ@E!bw}e5~F5^jZoh9H}x@sXXX}*OnHOMJGG`YdS4j!(TXTE|=fSMJ8?-v)-HmyiQm0SEW^m+g~9^>~E>p5dr4%&Sf%YJPtxld8N8lZB8QiQULf+Ttdp<FYz?(!eHs;?(qZ-6AM9O#T`kIFKbQ66pus&6|<@#xPAWHjP<+VGs)tYQu6(eO+d`ZzNn3Xa$FO1M3R*lxQl^vqeM3LlSNDWtVxclJ6LDo0wv?Lw&m8+9cQ6)!(9&)$V)!Vr_q4}gZGEf&{t4%Io9I5(bH9Hpu6&hjWwp6;%-Y5zO=UAjW8<wOppK+-O-Yq>J~EhNo_Xp37%*}EHpH4LuIPO;$Ua7A!3RA_Jx(POli6c7^uYw1M2$x_xKQ`S^h=3qjwp$yN}9D1Z4x&#(@Q_3nnEWlsjO|&ymI|2s9nr6Y8Pmcvb|5~C2>dqrttz)7pIkXXDF!DI<Ob{>{f)!jHa@4!))z2$J>~n+hE4*SE6`lN2=zl5v#(CP=jI#9JMG<_tR|Z(<X7W|*bW!8k?jmO8-&z}d>5GVI-JYa95GsY*FxCdsGMl>?x9C1AHeU-YKSU~ubyes*yFzA^ew7CW9;rS*sLyU$4`s|9;;t|9x5Y~B{!mtFxyINy2_BLzsUYkhlg%c`El%%;OY#cNQ`fWsrmc3~*<ST%+W?+jFeVxAs@;MDFeD)xN+3O{G$YrPegRmt&Cl;ba8`V>z!;F`LRUXij9W~I<V5$R<#<nyb^Bzl<iv!^SEz)%t=H9v1&=k-YHE#8!!;tGDv8eaEwgS&vz!sEhs~A%<rnTDjudq?sZ~}kN*fn_n+O#e8hRIjK8IY9$Hzck*cKpyV@H+G?K=V$Wpa^LJvqoo!4E?smY258&p;GQjhTUT9%x%05Hkvg0v@Bf4RPbwPh~3zGn+vR=lck3!yuqs9MT2o!<!il`Y?pc-i#&tF!nU08J{vFzkfH!-%;ekvM$|Sr|D6=l#};qY#>0Ik%rm=K)YL2(%Naiu}pf}s-uAz4U7@*A7lILlXJ`is3Y-8PIf4tCc~j-3mhoflE;IAoC^0Y)#I1TjfV)|#vh9co7MCea4vjC!dc-4@@C9G-VB{Ug4V4=Vdc7sSoiu@e`yfB$>s*LfX$6+pq_t2L-y7o{GhglNRNBO^w`J-;-4KxW{zwDY)hva0h9wbI1-M%SJ$KqL2=@c!w)#K<;c54F;~6rcYE+EE}bL?QjYGhA}4PhafSDyvio(z7^EOoQ#+NZeL=eS4-K|yibk~3wn_{Gi3}Ovx2&g>QuKJ_aR$#3=3@w^J|Oh>?t7BBSrV?=ULN0`{I;)J-16}SKkES1VUZC=>5$x)c2hFti~Np2RuSo#;5<h&<pjE{#O=fl1BVm#(@u$;LxO~<EzI>O>|_ACa8x1>MAT%PArtLrI%|40{uB(ol7P%RB-7dm)I21aT&0z%UaGl}NmBF(&yhbwR4bRX_A>|iqV8gwt{@A?Ni8=FaaGEDT;{IbM6+_A{GMYDwoME?*DEfj&E(VMk%{yc+kwA-KHXJ$_ku77OF48mSSSiHRTX_<egagI3BB9sN8Vj?Tgsobc)W+h2qfdp80r8FQkFD!MK8OeE#zUOg}`F6xQ^gbk4!7$&mOaw*OTaZRyytaTr=oFheTE2&_N<qOmoliV@0xuQ?DX5#J!J7{>&wbXalNXFPn3!Nd0^jwLQ#GjMNsB#vRd}BLhsjkNa;#kp%n~Q)0H#TAH+zE0LZa<5ThoExzhfz@9TH=qVq$ADU8~t%h3n)d!Zm4=`wX>5!!nnoc1vKi@>x40pm`u8XH*$0$MZDO4W$j9{9Q*G~6CY1iWSRK#~Cbzh#-FTKL9t-Cg|$AM|00uh0xXMIs!4Fr|Yf*KX0<ok9PGinz#VmQ9j$LYAii9yLha=rd0A1ar~x`|%VUB?fJSJ2!!z2KBjBQL5RcJy=na(FW>3>M>ffa+Ze>E8usN0GR#o;x16LG+Jrp;pEdhhF^mI1PoYCV7Ax9huzmaj2KhdcJ+PN$R&kO$8<ru{*@3{**Ej7&Hb%V}Wr@l`HDR0e47+-o)7TxjLT=8zRcbV)v>Z(@j_AEd-Cqkh(}{f~kCM>LmdM-yXuFo|(X-6r-@<@Y-}Vy=J+!myhP9Eb4-5BZBR&E^4hI`rd@s@elKiL+WJmgm_C?g=KrCKv>CRBh1g1y=#UVr=has73p1Aj9{w11D7~4YC!NB>L&gLG%)Hmm6qJac4W_F6>q2^HHmR)^N)K#ggw7OD)8}b<v93bvS=)0g%jTnk?0QK!8~)bC79`V%mZ^*RJDZrxf~UAP;uEEPmu62rJoT4lTlq>#lKyUJPUy3fSNaU$R|Em3?o+xh76cGU)E!eeD^&`V^bu%tT*X9xwwq6IoGpMa}MU1^wk~)g537~<i0R|B`oaOHq|tE1YX!4C~nhNEC1nT*WIVQ_btKlY8bnSmo0>#s;E>!(DC-Rk7xXCz<<*ZrdGRd)K0N=ZHPF}ae3DTN^k?{tDx;6YV+D*knpg=tDEi(?D2<MKOHw^oTG<S@N2d36|NJVTM&D7Z4)yd*qO{DC86rJ;{OzKHtH_VcH}YPh2G0Mxs&I|GXoAqnm4(Xw}toL)(~O9or;P`A|4PP=?$U=i#U`du)&B~krimD8IuM*_QotYh9dDd3`D{_=<i3|tKQ6+DB2XO>`#-XN)`*#FHSRXDk=K^9dD6W<6Ne#jP9;&aRson>Pax!=$%CJvr1hpiYR5a%nLXloQ8qCZ$^7)Rq;`sQ|oIaG6_5^NoC1%fGoSA*x%Z<zYef1O}^**{quZjC(iNrfb@ur==e3J4G7|$m>ujykr9onQ6%oGj8ByN9n>l~jG=QLqRU0rA8wPAr7CAD*aRj*Pz^@l!f${ncH!vAMGnP?Z~o>Rpvzc=Oc2<;G~e16GCaGH(-DEAHXDT1S09TKQvv4@u>9uA&;|Fp0g*i*#V%J;vyq@^^7gs^94Nl<A$C@+NFFAL1pHs&1EQn!1=|JBlXs3h_ijs9*Lt2&Ueuc~QQ!y9N)QY`5Cvx7o>iJJck@3v-GK9T8)~&qZtIg_1#e2i!phm*t*xmIK`Wn-FM5w#4ZJKGuqD&t3I^;b|1|hwzCCjFn{RoW%gNBGgc{aQx@jcPx$vsZsPK>>+P<W&bkU)*kD#bzJFh%}@l=S&p<-(;^vW_{Uv@zE39gVA@SyhDvAtwB{z>PRbno=>ks6{QMG#+<;LVX2I1@Z;xbF_@^;97oQtl0*2YL4rH~jF4TSNEHO`=fN5h{&uhmF=SJhlM)n=l8_4RTT6`>Chp6^c@ZOeb1_x=1KCwJ6j3%SQLR?DVeT<wpqG1#$Jd--I>nb66rqzx01~%E)qTNaW|#=6=ZnM?HAm7Yw$ye0fz9eQ@z(X3PxNjd@s;skpXkqp=Q})X8VD=lSa{G>m~Eb#d|<P1D#gig>Hp?b!dBUPa0h)HYROePc#8PQXd8F;~KZ5XK>hTU4!%x^toJtlMn78~HLG<yMI5q|Ah`s~k@?_2Q6~7vZw}Q?Lj!>NAmy)1jedgefvyzms4yg`4aW-k72W{==urfD{UgfamPV1pXhjtjQxhZseYffEJu-qr1tgByOPKuq=N0w}hmS9h!gW(I8_9^5l$(ZUp-2)}~=2!l8{+p+etk7$P8bO&#Jmifa4v3P@m{&OV~RAh!OBOfoiwqK7z941vJp9cr>D(izIqp|kOkgxMGzv|g1YvO*>e3())Q8sU|7U>+<$%ZO`Q=>?dKlSP)H>8ns8NHkgb#P(STomK10|5d<ssv;pZ3?KvI?+Oq92Y;1wk@dB*z71w%CcBGe9e9*N^iyNeg+GV-i<^ni22o|+89N3z72Q=;W=|VKkIqi)1%MKoBtDcEYM@;D(4}j-5L#NmPLN43zQEjsA_r7pS4Qj>GCy1<A!f<^=4VgqBk^jfB)k<8S~3OXggRZ9NbP?%siwG9XG#Xn5}CHa1cyEerg1}i#g8<_ZzhI>&+#BH%DWCjpHwidz*4lbvYVSS_2X)?1ksamhca2L94djk6D|9TDE7kTQp><HWX$0i)e=Wh2lvh{RbfC%7P)3h1}*BO_!~cNj2ty&X>W)n`?o>oJnSZ*_?Zk3R1@q&NV`ej;i)yZ_HC{Wwj}L@obD!Hc{BuJF#I!ZB<@`sT6yL>tkmsvZvVqH7hu(Aezg{~7ge}n3sNO2l~)EG-ynto0rQ|Ao?mj?=c(7BWRW-F_yZ#$g0cFl0120MXS8dH+ASVkqXY=?`M}A#^YS(0c<<(s780pUl|=02Mrsk%3;;JSy!f%^JQG7g(Myr!r8B(=kdkbWZjhru?{=oii%zw3aN_6-iF_SuGs6d2&Rg}XkL0Kd1N0+>)v)B}r8@I@Xd+r1EZ`yn{N8};f8U)|Omu6;3E-g!TKM*mOxn17xtAB~`)4dU)z#An&^}W8Y4Eqj&+D}WzuXg>75)d)K)`&=O+(`O_s!B2z(isUA(793_sskY`6l%v>ic4H1!HaZ3kIXe)$0-c-uLfHD8dy6w!qjyjWp=TR!F+y1#n5w?WRV9|KJZ#Yl`90nDVcbBHa+)Y07b9x>sT1mboeOInS>ROaMp7V4!E@7{g_{K*#*+@eCv`L#E1*->Bi(nZKL92lx_^WbFORf&U+O_rX@^`I0&)zSS;iMc>DgW6D|JOXU;m*n!n+qYW$YFid3ByUE7zYPgLb)^_B-!4KWpyTV2Vugzx4-v9J&G!^plsXW>i8Eo${w)<)*Ni~Y}e46dPrR50<#E!{zhg4apiml?a&0l5_;Z^QO&7ndlyqY3$@<{e?>JE?Mvnf2gm49xGZP-(hCd4BO@_?}=(z5X|E4_1CP)kA>1b~Y{aGw_vh_iZD#sDhm*yuMHQV#v#?e2e?3*8h2AWOJ&lJBPJYOU}dGMzy+oK^9BE0sZrE-RxSo@A=7Y{|n?Ef)T_$=Wt<wiT^oKUFuXhPpi!YmlI{Ceuv86_$l0PZ$yCu?9TfHvN-BoT9^BTBGJfcnaj=b{%o)2rCWCErqaaXG@mX7??-W%Zhbk!6F4s;XH`*1AV&EnBa2%WDZ)y&rE<KwSERU9smN^o+?4q_wfQTJ(ytGpz4J}5ZI<FR~!A!zZeZhL3`1={Iio;q+H-=GDqL84Y<K-cFa}I;0QV9XXu13MtMGU-v5H4-0SV;atBg`k!lv3P&LGRPf=(4MoXx@t>;yba}CG$7y)HsN<bavy{PA#mJQe9Pg5stEV+n6tP(fYbn;>Jam4|%H%UJJe9*bXL=DEFVSfVMPOMN9zaGbwlje6NsWc7R8+O8Hcik?FcSQ!6-<}`I7Am4P{{M`%C7_tMn2##kn?yV2QXYY%MQ|K&_Co;(0+A+@=mZd2a{(;nnHeQ<wHgXNBDy6H-SE*sfgM@|qX%trUs-ncM?gO_N|yWGI0tneV4l%26R7L|T2D9%eO8_zXupS4iZ?|8t4UeEv`c<<9MX~#OS2G5s4PG?5(e%z4sFhp6~<j)8vmPf0F)K#&TurcjLw)E8Pz-EJ_25NHALx-q{sa0Micm0dMxGDA&^Nhba>K)#)Ye|kXYkn_wLZ(q_5uw4znN8bJRh)?gnJyCcbDeaBID<s_X8rMA1n2t6lm7!9urdnF9T0CXeL!RHbCvS|7>Sbw}EY$$O8_&8|b|u6~L%X9xAO1YJq9l<3kVxo77$g#`DD20OGLetiow5VP+&fP^5Cy}gNSxnJziY83L5Ogc(BBJoon6ip7eD!na<*`2~}SHMEvFegOgc26H)FM%H$;>-gGwofBWaA(_a)-`vHT>==#s{GW%pqXh3ZP^f67-0lV>gz8vOxI>W9oD>tAm=rmTdGhD@blpUeWkSj(3@tj6>8a{O9y9)4njrK>T`{f$uQt~MAhlfi6y}dK$SyliTpJVZA5%~j9ns9zzI0kwDNMvg`XVCl_e#~Z$5)Pgwki74fOZ~?@yH9B7(t1WC14^EHh%5d7sVWv1NRZXT0OolcMH?1U_3FO8lucp%7{2HbM{uvJ|GF>{Ts2s8!u&@0|M2q=ne}E^@0C0)}h+@Amh)Un+EXG}EzhJyO9YGET2%2NX_4&<J@2UiN)~7lp$#-e@@6n)%CMQ$*XJ@Smjq<Vt_ELKM6&5P&<5%`f|wi2}QcxU!d;D@|BN0qI}3=YSp3?FuSI(l_;(%N_8$1U8?A{f*GIkeyT5Hu3<!IO~xFO1zZDAGkL5+<t-)H+Ce!8#Spzhr)C>4STjlhkvgVw?w!FjRT>!h4SAK!1@Pi&8qpwo8ynfNE$B6nTWl|xFS_&FkBCIGZ`T~J1-3<xqLr1tsxD!q>4vJZ$pD>ozMVsF`Pi%x{~66^(@@`h6-KxXU%{c7TN~gTLW-zb^>xj&Fk$6EwVn0{R&hdU|2~<3MzMQU;v~jVTx~WnEkR>YPVTxMZ0|9Wj!)^%)OI*d15J(+p%BdG+@Z<MrTf%25Du-efJea?b`&20syaHO6f1q&g;IcRr5#l_4?YKjsdVEBBkAus^%K_+m*B%R!(;MA_1NbLT#vlpcwgP>>-r(rjP@X0fduUNy6G$qFTT#3-JxSPo1aO_I&yT=F-+zeblFn=O}TNXxlK!;v`2A*C4NE&4!2_kzM=;kXoAXtD!rqTfMy2)p2B#aARovqXjJ&@%U8#LX>wUPwl{u$zh@Oaz&4f$M8|ZAG)<dj<_iTsH<t_7<mVMMPFB;-X%*U(RM|hU%XTB1SO(|l%_lFbfbt~YXXXn2^1RPI<V_A9?%1MRNM*Dv+-Fx-ph)R*O%@O!Tu8*y`Rt~bPn2og!5V*OPUO}v4Df+*7G2#cuBkZ9FFdQ()c;eD$%g{nLq~@E!8xUXqH4)%c7imh5tI1C||~Ps~p1ih#mMeIw+@UQ4LKnpAn_2SxvB)U<wv+0_AL;p+FA^%e-;2-tJqPipH+l;dT=U#dv)&r%asOL9&torbj>pd0ixylCW^4kk2qbHCBTwga^YeVjBjSzg15%5C~~MU%U}ONz|?lSr0Z1nq9pQzFPA{^+p5SW0Ey~PLp7M)L739eWWRJUyojTY!n*IBkT(-k6^;|9Xe%44~U`2b$beG=wBVa)icZ!w<rScwM3knq6Xeu{k$~H&LFFX^zoFFVyd1kZRCnZ;u<jYC3#EMb#)QsY3I!e+py5(<~A(f=XgWjs%AyrUwbs@B{c;3skd2tbmg_D2k?3sVp_Pg_^#KetM{u-JIA7>>+lWyOvZ&|scr)_i1Kt_+}(ha9is~6*?IYf70TQ4R4q6vsr{)i(Zrb)ztAFbGz<1&(ncA=id|)gMd0`%nAUAf&1Y4~(b%}LfgAPy;f?y;mG3nQ>kHxIj=R9TWCyN7`Nubhnc{G`D$iP~gFeD^`5MJX7Ucu}ILQLgLek~SILghCBA9wa6U5)s4vF3fMkn8hdmL@U$_1kK8IdP$kxkD7t~KSmDOvlt*n%291!C{E&ANq6c44@SaBAfWiDM6?sj8wIwJFpG+2yy9EQFUk26bvs%w*$I4Nk6#I&4MQQx?ACN?cEYnHZ&Wsr>E2clQgy%Q+Q-m32t-Iw1tfPeIHB_k=nzsL|(%PSZBBukl<Y)>as~h|g{Bi=9}wy6bx8FA*+U+B@Z4D@^{FyC;Ww^G-#&04#dC|9$87`GA`Lm80pu1`beI-6_R64ed&BK37bA+W;YCTOqy6fPi#MLJ+-XVTfA#yQQ=slKdu9#0*7&t=>`=80chw^2X7{GFl53eTGT(NOXkKkq3dNnym8?=!QEYP|hxOVmsDJ+wB=k-N>6j@{DEW6NkcWxeCbBy5gx_J;|BU&_5SWtY0f_jQV^=jOylLPY%c~Jb$`pXoyD`FbVLqS8RJQVlyRk7%6qK$Bp4j7}UOmv~N0MUIM+T3X|8W8rAsOMBSIl+DAr>Fc=}G<~zWCC7aV(1yEr8h_k<pE#;+#5bQy1G}qeS3GT3r4HihQR$yq3;&lfTnD`Lmi2j=yVs-@Fc^@MX_vrmowyo{-)`Lp;TdJJ`=t-2f?I0B*HCGMQ3i8VZTHjoFLfGs>?i-GODBu)y{BS{vh~pKdNx{bXMhQLd!IT8!PrgJ+%-!_d-1dNTx&ZlB*jRO3zm7Pr4~P1Y2+<4}x++-`%p{k;NUD-ZTFk*-*!9Nt_3}J?0GA*<d0}`(p^u;dQ*N`Vj$RYL%<<xWC-cGtzq_j-KDaI=LeX|^!T~i%#6fN^Ymt*U9NUtijD1AF3a5)uBusxTYtOmYZkXOe<R`2UqH3AyRob@<Sp4{PY2zZUE>v4vG;^OuHMtxt<)|<heKWBy0VaHG$ZH#Bz2P==W7o&K9|80T_-e&0f^A9KX<>$8hCvPbw&Y|P((^O5Nvlb85o_Wrs6h{Tn-c_RUPDu)Vxgv2taUQ!XD&2necTRY8vjRh9f_>vE#kb-9;YO{cG7%B=L3T#Pr_0`+?iTXWq{v%`g3Z&Z?>399C7H>qA%+weDXYc-Rx)Wo$IS2!jW0?bt8#<18L?h7Q>U^g>J3ZQo;ah2In2;BRTs=>{^F=s{56GFS;GKfA4`l?kiBz-$h33v)GWAgH=tdm0k4&gJLXa+h))61<}!qH-1Y41=3IBxZHl&8!|vm!b79$BR;tERK~}7DK>j!%KcyYOvondT+uj5g_%cmEpDEqg;Y0y(7gjgh%PjI9su|-9`>|YyaZX$9iP<git&ILSGo%M4f1R62H=jc_Mq^`wBN0GoSV@4>}lACIAABLJ*g<zVzZ4UlyBG-eQj(Ag_nJ2tcaX>oC1Hy(-MV4jFC#|9X?Me;)VB_8Dnkc<kl9;n#Hf5*bEgsP9|A`D&;}m#D|oMvk@d+o0YYlC1)i-$Be3T5La83j@d;$#MTXLYr_@Fp$LG$w5Ik`V2;N0#I*RIK-kEIL3591OHuy~OoQOwJyS21>Ebe%;B@zeKOnA!&Su951UKFnU1CHaW;OyG4psI-I+b9at*u-29>J(U{#R7wLp*QMZ!f(AvV%WA<vu2Ai*L8Iceta20kG`wnME_1ywJ$`z^g%<uGT!4DF7^Y&9MQ3H;-ZJ&DS1TNPYyukOJvJF5WE6w8Ct%4#!Wzjsu(8)+}eMU^cm7^z+Yh=Kk*<;lk)Gdmq!;dO@*|*h-Rq@^emXeg+;1%V-;idT#W;?+`7dPhQf7z)p2|hkzg?<yH|QKR9$l7ejZC9Rl91JGvyCK>$<1L{hphL9&N62)EJ6X3kKPumB(h2$BVa4L}I@zs7sc>%IA%y<w;D+bj%_fn**2l-0G1?k5t@M8>KRgs?Q@#`ma8Fuj?DpkAuV+SHNQeY22w8R)GDYFYU5pba=ij<3O3_4|f*t=MlJI|jz3+utU*6K?EMd<g5W4EHBLPDp$#dbaJWAq#jO6expmu@{O%=CvDf;=85wG++h*(+%1xmN5u_q?2%*-V<#s{ejbeNc+;foQ4&$Aw`xEv8hd>+O`+~BDj?_pD>yBz&q-Ac%^Sn5$Bg=Bt}?Rp1}h@sM6Xkc{psFm3DQz4dB}E6ZibBlbsN72Ve%o685|#w1f6HZPa8p+VEA3rzPKC-tkzvCpM9Ztdw%DhHgb#zGqEvWgQ-bb#t#H&B>$*&sv`n-pRQnZLp(l#AyU^XYfv>TIjj^w-l!cl1>2+?2}<=$>#?glpea6Is4BuDf)zNvlK*(V9o|48&>opJX48|Utv-<XLdZCO6h(=B>kq)!zLyvo>;I{LKKiPy+OOqqQ0P7ozSB}&e;X=YAo_Am+X&5_aIgGR5owM1NHC+nE0Y-z~u^OOupE7E#;@IMwrlYHYn%_(`@ZqGi}wHy^~QfVs61zcIj;`czZ;mTH7NG$P3|3lu1m3uMM6;jiioeX?`O(`71dXIOrp?7-aV+DWy`R!_y%IRd6(x6=Km^ALHsXfzcrdDLr@w321z2ePvqI7Z-Ky{s2=1Cn-1*T~u0?5X*t4Hc5Y6oHZjev_K$$rUko0o<I}AEEg7{lu$T-U?!liXJpoCcK&ai$|X_}*)^8F7thzQr-vr>9O=|FxQJuTH6I?-xoWlaOr;Etyt!Dh$um0_@Qfrhu9fvA^Eyz#SB;_WKkI>i{LJ?oj+}WfM$NU>yjLXUfz*gY>V#9vp0%(}a>6<YX@p~>@pLAa&cCTQHp0`Uzjg#n#$>lD?uB-}L_D#5N}3~<L>+IunCVR9VJ;v5_7z^PuWnPESHl?)1grZXHE3KNtCP2<Itf`6Q~97OX~~)R6LMJB(60BkkstG=i|jDk)o&|@hZRy?x})Gz9!rCSZuZ_*%MN~D0anQsY1Ijh1@!_$6;f7?B3=RqS#km`M>tX~NJ(5u>l}f-*xy-2-j<vD0(&58N*>+8psE~G5l<W@ReSsRoE168nd{8^^UOvB7{Cut@st)5is_ai`XyoH8$#&DH7gUxDJ2DXR}lPqp4X{vlN;QmS%SE+-m9fs$YvyB0+xN#(Rx=v%F$<8LW%zT8U?^=N~gNV*rK|Rsi}cjSXk4MbJRicvE<I9SvK~50jZ-FcYLvJ(H4{eR-kgu;%fWjl=QPinir)78#t}EoiwoACt;C|sl8d7hY3Ga8%8Wzp7UG(B)$uTA;&ZhWap;vQR}9F?bxS)l~>N)(_|8@#HMVSX@u$gLv0OGnF+$s7Ly82_S}5oZ#(^YXo{1~70nC14GogMq8BwXLdPkbJmd@&ya2k|Uj45EhM3IBYL|1??G;)!!#QI%5X6q)G8{*HZ9fQVsp|$0k*|hn@OZ{{>@f*pojr~n3*)4xUm^;$N}-!7>2K|S%!jON%9E7k5{)bS1c4~Mg>u>6rCuy3);d}yiEQAy>GMSmlb5MbE~pl+#y9f-xkLaRyWUwK@<$!bC8<*HO+hZ<=5#+c-hdpp#4eY0kh#`Q1|X{A^2i$W;s}Ys0Owj(iedX1=p+h*#6^$N=&EJD#>F9q!J0PgRGNh)jt(dY?q39GPfAn6C|<9!dlZ*qsAB?%_kDcedmm4<%8rcxP;b!b9h;PmLh=`qeDeaM`gxhQl*R6w6o}u3C_{gY6$gJ^l~A`c3{UX1RZZ#$nbXuLq&$qr)A=OIZ`?<n=aHb@rvY<aT`P`5UEB1O2$BOYZYmDapuZP+RPx=CaxoFhT;>hO9c_Xb8-5-H7(Ob!zjTmHC%*75gKNsZVisIe1%o#RV!7#49;UIXHgdfehI?D^Pt6N1)tj`dSdOE5(-L%OvBY>#7Ye~xuA&r9H=(_)Sx}4sF~)TOprMJT7*tO!a4U|z3$+04JzpkH8MD|~HxrbeqjIEdO`DHq{{i=2+&^N-`hLO`f?hZ2c(7!o`myB@f*}tlpR|slAw@Xj*)IN|t3qulk{HJ|0yJX87l6)Dpp1&O8KRm0=2P)|(LvZgQA9H2CKI?#Y%n6F`Op8wEp$&+#VeH@rNS_18op1HDjB_&$By?XJ5_kHQ%M#Fd=ZhG#ZESHOI_Dk_@j;hu!6n0!3&D=4%d4Kv|iliV+sgi^clDbC~Q*6BAK3Ab3Me&pGW^vCc`!#s`J_+8KLWhUm=hg8a(_`WFg5{c&*#2(J`u5JZtA0gdq4HWU;o>v<R`Vb7$psVmy(eJR#KG2M!3PF?dPI3b{lVkr`(jU5!8$hYj#H6rwV8-cW1@JP(_}tj9J4?+1x)XHIDve`{kr2Q@wj$aBX@g;`L1{gs~=xdhfBr9!xyk=3k+@GCm*UJk6(i-G40SDm=5giZ1tQ<QWl=NuF4VBFN0GH1bEG6``4bfH8aF;_vYdcZJvV`H_7*tqjg9Z@ca&G}pP2t~+u9*xjq<!UHI#ApTUft9v3bSk4l&{E*Rn2TrFxzDf(b?BUZ4TEi4mu{L_t2-#{!@kY_vCK2KJ6z;_l;N<U(K~oYT<xnWo;x898#E-6<N=O`!-lrpoq-%S^?P*`CI)946)tkSRRc)qYR1rBb6viqr~e#^XS^lqjjCkj;R0AC-)6wjFik5-7GDBx46YwJ+*UB9Du-6YqB~SEWpkrY<$z03cYIBd=vD4|(qlg6i#Ww{(}xC+Lx1-oRzb+bB|x288AmJ5A}h!($4`LXeC<Sx6G+iIz!5-My!kEW2~^m#!B_^kc}<@8WazHU2!ML46UrMjf#*!T;p5vpS-_-<r<t8iYfse%8ZkWq#byy_ak1{$Pm}8B-b@$W3vyo0IVsib4tF9sRH@%ErQ_rRmsP-d6thbE_WJ;|z#audv?BYi&OMA{^J$m}C>*rkV*Chs_ng@<m_JjTC<R>(`HFCjM{kza_it|%+CgEA3wJ%Afr<Z_Siy_ek}a%Pr3!qIC_3Yu^R`Jhlq(6@!G|UE03im=iNNu7<6SFI09<{~sV-J5*vl~n43gr~X_gTAJZYy2$@eow)h@$sJ{xyw1u7)TY7)6uu?@H0mu%HEt8ri#JWagJQPZQWEpmK)Vdw$#=0T5YZ6;n&ccXPpl2Jg?zkP199xFbBO`UgdPbiDLN=3zV*b6BH%FN~@Oc?K~%p2MZIW8B(Q*cInk4~b^5dk$4lTB7t6NsPb!)IZr12NNZ7qqG#<hxI55ezpWS;ClK66&3*%0+e7Am!Xfd&aA!DGVP=@-Z3wxPR-Ol4io@Z&cx61QCJ<RDoihI~T{A=JELOT7NFGq~%|;=*uC4C!^HOZ)F^R*Jj*%;cX(*i)O#M7wWHVLXD^aTk_Q!GZ_tiJ*A|~lybO67a#dLK#{JWm@n>`MbO*YH|b{%o;+lbZZk^cD97*ON4?CXY6|%OEwNpILEX|Y5AwtvYR#g9EjT29EA{`fBL;Nk1zW9Qsv`y}sT<cRKH=)g5a^+!%h^pK<MN{BkYgg=o%DJKM?q_bqXgHZqTg*zcvp6bR{adGW|^>63B1O-<W=kHHdGoPhKc+xSJ`(}DeMRd>%fD$g0ov-m)!7`hlRyh)mppz<7`LAVdX-HLBpoiH6gA&pw!Owo0Z@Gj_SSV0B9snL)&;OqpQI3V>TkycUwh4LjYOe9BSRK(+&o$O|jtv#}RurP*g`HPJQn-efUw701wN4M_J(YJd+ZnrKO++Ip?ri^ZM4VGOQDPa*kGrFuR}({3_8(>;fhprs0Czr0t?|T3Me0&Kh+tFPY=p5N7#A@(S(LCb`)hw1Sk;3CIu$kp4X#mKXR<nDSBRo^=a6WLR^s7qT(k;Xv8)>a_BT+zqt^!o(CWGlA?NJKhF!#yJi`+d6aM{;CINo*-HB5hN|zR62vPqCr9<DP}42zwx&5n*rr}#_$`H-9Xa8UqCqw9aX`(=szmG)U*emU_?h8DXPvqIpFh1U#2*{>te~LzD8(IksXN@T>&?WZsacVnRxD6d?`Ge61s`)!G{i5u+)*6O)zP9>;#bCgo@*Qz!q{a(zv2+1B<N=D*gOKd3@Jl2wLf>*ASf3`_8rT(8KL6gT@l?T0Z1?&OMYupa2XxgLzZvo5t>DBAqE%;zqFRO>82_GlbKvhXv3Cv?d+9^(m>4dZ_`6<^bU5=s{pR`B7+jL-9Wp0V5rXP;!026}jl0p64U4R#gAbrC3^r?3nth#eK>&+c|J)4tb`*cAndX?j7HPlAr{!EGJqZ&GOULqcfOm2WV{EDcxNU8>3H$gB`U`zJ3~@uPH^~9+T6$Jtz4hFgVKsVuG*8Al+<Vr_CVT8{9t)gFg1cTZcFSTU~qITBiv{9wd6`(J#+OT6TtD5q<K_oK>ir;6hTK)f?jVmist<94cqhB7+qA4ZCJ1$>Rw1xWMY$4WQ`6=Yn&BZ4bo6fKYJU*z1Gu!0T~bA{0;{{bymn`NV%5enK)?{XQU&dB8!xYz44FjtN;|-tCn<5_ImJ-$43Xm-&iK<4tMyqugRp%@6`*8CRpU%VYyv(Jq|+Y%`AZQ8=-&<r1oZA?sW}`Z(q61|i@HpTjS22!9TF>UwdE>{7d9$zmBVE6im+ckBBXRnVxu_0G~9`s5Q^=&<Pa0Zard?1R2r>B-=rwTJ=+Ydp-_L<>Xh%6Wg&hZZ>8-%6rX(KSn#O*Ar}D+d@s%R_gjf_D+wFop*AcGstbChq)+-Jl3P;R;O@UDP(id{>aU_QMp6iEUNvu}7rK$|qJzU<?~u%l@+HVpN`dV06k+vqjhwfT9KsH9Uh(`rlOgR)Z^RHHZa6(W`-jm9~$Q&HHXJqyp`*HlK0rA!8tDmIHZx1<KEr-M`SjZf`?Y5r@?KAFef23@K*gmNlJrl}*}Hf31&=%|9o>Dk2q@r|pa~NqZV6<U1@m7{Y~BaUb<qy2`b&kxukzTYBc=qWr_(siu+-W=ZuQ^R+x^5NHn+aJs4TdEyh%^h3tC_vrsGfmZ_^kcA@Mat1RiuHAwzE3?(G8iIG59-~>7WPG-4VSmgqIA@}BKqS2A%~1I-o}j-P1FB-yU7QW*vH1o#`PE;{>*&b6{lS*f8(QMBhYzK`cNJ4N=5l3$!|***o?}(gq+0&Y$?sX_gpkhxHL4<#z|Emn=2X^A14eF!x0w5FpoVG7xysT$^Rm^~X1xXm2L?q!i&+le^sjgu7%A%z`h_1wQ$TOQOf)E>TN8v|)gePXA@}%s&7ljZMI(K0F%XQ;c(1sg&LEf{1HM_sz#N%JZE+TtqA5{@&?y`a7l@!b8JqbrCNvu{C_1BB-{%1ITi^!1o>C9+E1~|={%<E)G)q!*_(CAAK&pLp8X(pwKDDcpNHE6wZsP`qdv*u(Ijh-R*oqJ606ODAw|h?3gP`XUiwWVG2m1<YCt5ybI*W1y#ahqv^Kg~AXjm<~kS>Xah$aP4%?`7&jom-HXc#>RBTP)o=P&J4Q)Kz*q(D4MVIub<biI#&kz`fqoV)x}m)0Ke=@{sy*U!PKy6H4))b#A$&%COrdz45G3Yev&&^qoR|3qOhNN&=1rZ>F}f6N~VjXYb~?V!2O04K^~Y^`T=ly)j<i)@8vSu733GszoFuZ}0%u`U_vn!og(VRa{QDOMKTCFD~g&fV;?4XK^+EtEAF%4%t@alrZ>ah{5LKfUKNAfc6H{i|e?Dl@1gRtu|yUs@EX0N{AI?<vgNOC-vBJOucgh}AOGXXZxrHRi}t)>g{@7kPoNrGIk~70+8Nug$TukA!gme-<juHJgS);Do8ZVTfzo-H(|piUC)Gt5|tu8;S&n|MX={S5Fv)+$vXTndbSZY{n*UF1H9^84T}a(l`vsFT62h!;Ja`==-gGuW2bh{sAFq`qzb%Qn@t4>p;A+fN0Ab2l<&zNRQ9PTkmt$Hp{>N^OjI~_5|zkB9`UGr!qh(R7s}xmrplcjpf!Sb0(bwHtc2I7U($YVSjU&v(D&{9*#s+vi_<VEsTfR$bE5re(#nIwIEhPcl+R+`DZ%O$f2oq3r`|B?0+`F$wUp8>*O`3nxm80)?W-9h(kEPM~eydlM`twi3_4mMl<5-p$I=$UU^n>#2zo~h+guxmCq4UKwu$7;2TjzQEa420$BK3pj<TCBPYH-DJfc68V}+tBhETTY18j~DR*}HY=?35^jKX(<I12BL*w`&I;5f-zC)@ACut}e{_gE(;Q}!M^-*;LApT*EKd;p##P{%!qpMSZrMPfxtFj<F6~^>P!bA$CY8%^%P#r}!DD4+YEH<y@cuXJ?f&%0eQct=XcCIDh{n1jN4$Q-?;|=@CbFD9z4vdTp^|qeV)pkb!WJ*lu0g5aV4<T%D{zAYqk4()F_zQiQ$xM!+2PH;r=1LWnP8q$1TIJ`2z3rb$aSI8=a~<SkN>z-%gb7=2$TX{-Pi`Hdfn(VPkZNVqC;?o(04-F>19$?dCDNAyD$~}VmQ>;@ORCaVy48gG&OrK(<Xa2U3*EnTLdUTsu0|h{?9CTUx_hkr9RcuA7MKwj0YR<-%B}eMZ_!mIv6?PKJgQi@t_V!w-f(KUh0JNANgXaZ783V)gf|AUC<uD7y6AvxgJi0cmco|6NJ)~2d><y~<vg0g1YT`r1sN=(R$rLLnQifCGdGr4&j91nv7Nna8*_XeMrrCm>O*}D+LcU2%h7)|kY2@Qj9;pIfzmQaZuNyuDD%WB2Yx2#fPNLis%8SUuNw64Ki9-6R{@u2J083^lFg~y+s*k<;;?h$mer*UBt*e#%fjkY2z1zMgQ2$tSfHcb>4J9jl=-a3sO8k;nucbR*Yt1thP_Xd2~1bxUku9EG*rqrsKVY)QY*x!$~rsz3A6MTcE;dgX($M~9HDL#q0)wtC-9{MFIG%&29lo%XTzDN)S{oZuXArPTikN`V>F8rqaZ{_c`qZ%y(Y%ExzJqj`veDwqro$w<QRz(a0`NJwHXZK#=OfP!=#k^_uhF_ifO1gK+WU7Q8cO8?92+)+6gSbO%M`zz0YXnBcbr#r&WbNsR8u+=(0Z^_mQ<XlhEj?^p6_H8By;iytf1>YJzlS_5nyI#IH>c>8d(pk#RCSWPkL30QSok9^iiBdBi5SfW}1xHgnutNzY%G^D;YXJ>R$P%we|#8@=FxT1E)S^I%3*)?bD09q?EPj&vrcJhGm;+Og>CFFDSs7{~ocrJJHYSuhx+#*i|4vq1ve-AMt6yMhC3`Ym(Lr$DZ??*LNIerjTgY4y!==xo%IJAyF#g#W8aI(ePR)D?h>&ALcFI94b~;&Gvazp;ID`<WwW+#^OR#-V4IF^@yx07e-<<C_?SBoD6k?+n5FuKXsMk_xhmO&^dTKB9FMWXxPAamL}5wXn8Epj8Joj=0O>D-{-RQeR`(zk7KjAZ+Jwx>{zuHuL3}+w4KuW4a~;DLS%>t~2v*Ed)r^6u)m5SJv9dibOjUMENc=;&q|Tc!FO$&D&5@Uwmr{sQioi6+jgM`g3qH1VYh(VD{mJTUKmGsBdiV5=w+QbIG1cCttqccmXe#eJx?h?=%}Tc95anw0x@xJb_f2ITd&8OGE10#OQI3=t>?*C>^CsN(dD7tMPm#U*Jq5^iYU?${xs9s#P}2nRV931)?NtQr76=Q*V&E86BRFH7mVP_F>m`EfP=kh8q7twO^t(GdfgU#zoZ0ksPf;iDhS`0RD$ylm9m1Z5GDE^>WZ4l~LB)Exmh({e;diE+KwOIU#PLxq^}TmLTj@8rF=v5pIAseMaUf72K)%jV^6S8@CL8O`hTJ0xM*M#1z4`m73~W5P8(RVaCL;e_v6(v!gPNK?xKrc6|5_ZDqT7=j|~H#uz}nEJM`7IpHLjEF$=noxWZ*w;l<eE80Qu?`aqW;6h+n;K>lGNp3wja8vBujM88;Ex-}Fj$}j?6U!NqG2%QF68ox>>fG!m+?>dJ8Qa1m1H>-2%0<E(qP5u*74~N@K+%<SJs_r!Z7e!4CBZ0^-|SUt?Ar~py~9)4+&(3uS9YKQCWMFC@XOo#R{l#$jqG%0*0|is;T!+a^RsdrgDdjPe!{p&eJ#&ze3D=do1WluI4-EY*fU)ux5prrIhZKCxb4rYT>(Wx!qDx@U@b|J!j&3kL|Vzfv>?oHCbh*Pt<AGW2dA;K9JN~cRb?u^d!wPk@XZ7T>u7Ya@dZ+Hz*Gm?t}9Z+79}$k2y&G_a5WS00sX2eDW%{OMsSWZ;qmU&4tv%dK}KD|97Kfq@=9V}s%}yh1J9(tc^XZd4%oEn#}P&#ylB|%9YkiN0HB9CgJF7A6KjNrJD6uq3AZf_6r&7o`9j>LE+JvKJVSXG1u_3_G&jJ8lW<}Bg1_Zyy@!Phw`QcCA}eh3r}+wVJylpW*;8{|R%;Co-fnuRWVqB}q4XZnqyY55cd!ji9;51I)Fbdcn;g2YMSo2%cC2Na`<59k%6SP@Iqel{wD6#3Pd;d$sz!0mV{w6<v;tWt=rXq0<lb}$Hc!Jx&V;oM0G=HR#uA1u`}ALHgg<oNTW&zrCObIbAF_6ObPIRN(cCR`0%l0@eoCW4i@r3|j^Z7h1hMBu!4Htgz6FXS9Upjo986NM`PG3;?}b(1A*r&Qh%tU8B^979Koe1VBZO%7`?>BDNKWzEpofsKkH($BCx@V*IT;tPp#|_y1H)$uqHgmb7g`*3*y1yG)a^3(i9WOCUSB-{QuFX<7|_9wDs<>o)I}*%-?9$mT%llb0kP_JVaCiNd3yH}`0KJD%SOuX5p;;|AjtbFuU1Rq0Y!Y@z;@VL?XWT~m?sX4H<*<jnv>aK?W{EZ!vM*fH5|I!s)O|22?oLcO1aKHT-S(Qv!*Zvur!{{5Y6j!?U*%`-ZbMkv!_M~=`hm7@;vKwxcTL_Obb*+&1Jhi7?MHCzE&#DHEjHcb~)BK-fb20)&EO^sZLp$C0<RP8h+%GaXXWfnk(~(fA*`r3p1%}x8_8S+I-_E`r+h^gZMX(5g}e!HR4uC2-wHF1!Ha!R*uEeqWs~8_l`e>&5`DPslo~cbb&>N3(6`C3|cEc*l;6-%0Ii(Y^0UCWe)8?@{4v-lgBiQatD?sDFJwm&qzr0?^+Yeh9EUrd|5OC00PFjPDzL3Tx9l`Mkn?Y;6tNy;rMLOImuA|CVvA$wUVT62;(FMJgOZr`rI<n(wTBaZ-7d_1C`M@{wA0>Q~gXa0Ilx!@Y#$TL{PvVqP96YpJ!<G)(T!I9dk4qXzN!)e10T>CmSsO3dU-#yGsH*@88T04h89?-*#+1=cBvc<7qr&m)y@EU8tm=D?4&kp|CY4nb0j1;onie1hAl?da9=rr@M1BLo($=#qh=$ctBW;tBd$ur9nZZbO)-L+T0_fm{RD+`Pv(DqP3{vN`(Y@)QpDsv}zC?nooEqDlUuI?r6npy0k$_!vFLL=dW0snRQ1H0YW{#9~9m3Zp_Wx?YMT+aXKPBC<;y-N>?N<;DpQ|T6ZNIRY_Z;AYxSj2e`sB_b^t$sW;L}13bWC9sB%IwC8D0F*!QmeKmw)VMn&hl_q>x_S4awLOZI1GUF!9wM_tQ^d|w_QH9jT+eg<vE`)Z%0PjdG1Tg_>1ltDlkwNmTwYb1?Gw9EVyL=YYji7~iK_lbIpciA64ZMRF#G>^@%nEF|6jrMS_0qP+(*@tjt|<~0%qhp4aynG<IMc<YeIO$t2z`{BK}*kW9{ka0-Uvd$<fZ`W>8{;lnY8e@rtI{*00slgl=IlpV=+&MN!G|BtrEuEuGjVNOS33X@~TmvjG}IrM<B5A<~_#|-<`kHT#gJ(5w#e#CJ@@BH+WVhcpB=NGR%ig1ae3F5cEv(BfI>mL@IUP;47&y#X>sWEB-*tRdtG#6#bcjErpmYG9lyA*8G@Bl<ld=X~TR0r(KwGRA{1(*U?Vap)^Gy-Yt-g!yRJeGl=f8u{N2(;>_a-i-{--vre)noM#v^oC%FEHE6?v(-{s;w__x|C}gBeCB1un2#~mif^U8jOgV1CBh&5|_ov0tpniDu3cPw%ez6)nriCb}oi!U-D}dRbn<xmLa@qOhPyFe1m=o2tj?9%Sl(`g1CD6Rb?@HNuGQ09!iQ8NaizS()=Q~p0bb1DJ>#%vs$T_^;p>L{OBN7a8{A)fB{FD?_7^aZS*KiY4DCSWHy|ZwVK>^FI9vKT(d%^CVZfXnKbpcTU2TK=$h5hKY{2#5{Tn!%trr;ro^-^BH9m<iwhcqd%U{%<~C^Z@akwERQQZe?>3=O=c9=&URS0;Bs3%~l@<Rq}P!d2DZPuR_L0&KdpD7y`R9nkb#<*ig(4wN}H!+(Yms0s$N+N^JKyO8^Jf*P`>X()5{<gi1%QKpz^9OA+bjcWH1$_T@8m|X>yDg?6CZ5+VV>cwiXqUN1phjX|g!aM<Ud-`gT4NDYku;e$9yH&%9&@~qdCia*xL7Tc%`MGhfZk+n{3jkg+j1>v89NByH7m{1$#At8U)TOpRJ9F2RKOr2_gc_u+a!+SC*6%|(;+KQ8gWZhtNq=ch_1Pd*P8YCyHPlp~sx)bycV9QZ{Y9$GacAa}xSP#SCW&w{yLOyFFgq(v4oGn2S>W3?VlMn&yophGd1DvasgCkbUn9%7EyCJ!Dj!1enJW=|ZicrIB{EaEUwfmZYQc#!>3hV$v8d-R{<|hr1SZZFh4ZAH-K6$54ldsM9k}d1grm8zb7(&01gz&cfvh^)pb`dEKRxpTG4hfXN5(wa1s^@(bf;fat(dUJ<vI!HKegO6B|3+OfGg6DYKe^$D3F0>f`X(JeuLp3x3gT`Sj~rDrY%;%*5T1+A#?;(9)7)f1LDy2c~I(}Oy-BbIdo0<F3xNV6l*<#MTle8pyY9K=vEdUg?1l*@JTazE5xMjc=%ir`2ecirTkZ9OeCRJxk)F~z?~>>iipNGgbE0AnDoO{amPD~nE`rflk$(XWv^y?vn=yJfqA{e&LGY~4?adi@7O1hy+2q{=GR{$mmiWwvuFxfoa<{C;x)~e90$>ugmeF-wjaRF?Ucq+MO^51oebX3EXv7K4#i!9zQ48Ps-j`kgR9^sd#h%RfQItr55>~ajWC_Xy$^n2^msJlG{bh}3BMWQujKuY`(X6N(-Y>jyGtEwsv{M&*_G;zVnMUk?UrVw$P$=3y<ul!HeBmgY*NBIS4UI3g~q12x=EO|0r!(;QHuL%QpcA{XhzF9jE#*xWac#f&}BuoUKHEpGpnfmegwo0u#-}su!l#TR#Sa^Xk5_7Zv&3_(-OCAN<p!eva?#!$blG-%B}=J%~A(W8DXJ{N7z|V7Y1I<Bce#(bG-#%IR%GoSUR?GK9sM;!o`d3GT2}*1}qJuov&O05WiV_5Fq?>aeGZFYs^0rGyO157xr*h{FMi~ySL?#s#d{8pk}p)s1k(dlo&r0Uy&~fMPD4?a=Q}%KrEI>mEv|M;g3DWQJ{B!`*4Xq<ys%rlf1fcQEZHno|sySuBk+HI2mXI{jT>%1t57v&;27n?iXvXBHfhJqWy<!$YO~)Ho}@wTnj_d-4vO#ImsZpL}*C_cm#zstjp~`kXj3&=irtDm0bbYxO7G6@DzF^^{!9d5Da(0zaF4FM)5ft6LgdPo>mrug^mRQD4v;80wg|IH?VKbay>|kA;ND;sKi?4a%_X~PIbkuf;-y@QA*mJl_AN&5r2w*lmFa0#D_RYPpyq>+l?xZ^6f9P;#|6Tom=KUsupX3re*lJc%jVOsAqm>l#*=}PyxyXbg2M`MxnwS`ndJ4AT$Szt7mBCn{=I|`FNVotPnuxrPr~kG5ddPBFtn^xDg9BaRtZ^-}lc3u155-vqg(@^sVoCC~Ebj;K6Zih5X)Azlu?|XF1#Z@jxrFRQuMHIZNnh{a!ff1|lufFiq^BJE31sHJfJWta&_zl3M3kzs{-9n37|S-$@ahQB4%wV4i*X_c%@+mHhQ&c}QjBhzqS1_<80TJ$(U*7&R~_P)bY>H1UhOip^pmjVG%lss$mJL3lEk@rV6Dzr=nK!B&_xBiB!yRvXTX#s_3dv0AKJo&FGm49gJk_@$K5G2N1ugD@+uqib~BT*7e!;_-r|Mr>@AA{Z9sIC+dq!PD%c=v~9sqsv}Q{rmc0X>3bLFzMSu+@oC5{*ejnTva!w{(#RtrP>~D0NH0-_X3X#!Q?KEX#24~X-#Mm9|4c#YAdBFk|Ad)QRAhz$YY-i`mE#uV;UJ=*zPb9weqMflQC6qJE4?V-gX!sT`DARA)%=QI4;0A6VM;b5%-5zmrU^zZ0i#9I@@O@Nwyz#y~9*{RcD;-tX)d9IBHvo6hOhJeo;H|v}e^>kt^AiU<y+0D{^FQ<SeUaQ>-eB+u<6E!KUYLictpj;sk9EZbV5;db_vOAAPSinWGAxv%Emp2n7b-Q(EXxQhg&`m~X!v$@q*;8?}5$jQUjAY)$%>-(Kb5U_zXpxLgr!#<Fq#{<J~Cpj(n%ffSDppV^_SzTQ9=ffKo-e(n`WBv#g^?lAD{Aq7t9#%w2UpU1k<x@c*bhYWZd2*NA)Uk^TAAoMs%?XP>-!2c5f>NHi(rBT0j5eCsoq8~AAmY==$j{@3n5{yD*SQ>!1Msw!=j?49v+G^Lq9g#y1JCUgF_2<t_@`{ioo~n=}?zEn!1KK=2#Y}bHS^XDp>*fVSN_E|BvJf&?7U2P}X=ix)ltrz<&zzbm#Xsn-Y`Y6z=7Pn_(m|jT|CF85fD${Tv)iA3%E{#00HpjWN=jO`!=_S3<hy{NhDSnB2W=Pz)@`)MM{}3j)?t1bZft#)7EnIH-J#`i%-BRmQ)iOR1x&!a#uMKo@b~j6!Br!jAQgg*3RMUJi@k%l0t1-ENv0*^=+`snOqIw8oXkqH5k?0@%1hc-Lb9P}pu=x6kLx%#?|;75c288*Pdyfcji>EBT(BPd*2C%J{zvp9Lo<^FogUse9lf$|L|>p0detX)h~$azdxVwn4+_|=_I=<GfJQbK2|R{uG~&COyH6&zS_luR1%i)rxzg6A?v@!W=hY}KQqR_<rfBa;3?TN^AfXq)3x|DYz`B@z6j2B_R@dji>aFTgt&UYtm?ZAMg1Oud)I2~;62y%t6nt7rU<A6R^jeG>#N-V$GxlKF2!9RL_Y@s6$$>nHwaCZ=<)nc&{*eaa$`aJ~YoxY3K^2zxan?=LLJd!gj+HT^juoqN*971{A@9*wY}19i#x(l*-xx!xG<sZoZbYqlz9qeaCHKPFf|^S^R{W&c39V;C5W)AMi%7iM$<4{9p3PxbBgle#Au+@gEh9>9+-GsO_JV?J<hA0H)|+Rxa3u7*;RlO835qcGnOu)fObFrzjZUJNzO-YQSn4wl)a@Eqa<YrGsMGT?{dOnVVzIoH`f*gh<IYAkfWz8WyBE9?{*3^bE#Y^I@By*Z46{FOwj@p0PoUA|JRcdE6(u|ZHL<RNX)564&5SW;M~GqrW9+JO9Zb&7LRx;qfRjJr{Q|ia)3=5EwvB$4<vQu>a|>UU(RoIC;ZEVGNwcXRU)ne+IOkW=h0+4q1D?wbm?RT3m~Pl|GMPGswxOjJ9eImbBA}vS8rb)?s*1OceONnA3z&!8;a&qF`cy7V5T5AY2o=wj2w>tu8t{<MWetl?Wibq}Z0?fw`Tcay5y?^a_BxL~<i!CV+W?9o2R2$4C^5%JtOGvZAErx(3-uJD9}#=U5BxVjj=*ugbas%BR{aswyaJ<;0;u9$UYu~4E4GDL>Y@dTVlQ|d-yV0<u??w*LB#WYmDImF1Q~Al(qts#%Q-NwT&9u(K;&1MtiJDl(Wk--cO!Ce_Wpf#rWk8nz?KOuX$>OO=E=!9q_0xN|6Yte(EEx9-P=qHdY^Hs3K4MjGcfW6gE+>PkoX|_z0Uh1MRveon<@HjUkRWxh{J}9YF;wwVO4azJd@Rdak>!U0yD^wnIYQ2@=|ibp7YNONqGZV({M7`3K!pXh|7|#xE3dtk2}&sFmN=ucID6x-Ylr0KRBVekLDJg=tm;UcLb<}ZrR5#b<H$QBvP{9gOdO2-ZR#+^D^kTSfVwGU`5$jcHVVDmQ4byj6H9PF2)_5ygXZ$cRHPQX8V;2`uA}v7Qg)+*1~ccZGIT2M`S~Jb(W(wQb=2(Js*Ouxe7}o&HO}jJ&a{57)(`Bp}Q}TQt+B_r9-fR?v9@GJVWcbAw~dzjzLr@!#b0kkPGf!nT*;u`qC&=!63TpuT4Phq?BWT01`R59rL=HTMi|WtHwu86kmlG|Lht(;cIhSJ(^a7Rq#g>L^B!6apvWfxJ6|PNjLg1=s315!9G4;Q$P(~$1O#48;OHa8U7v*^uIsGiho@7wf~K50axKPaKNgRo)riOs$G#7qe~1R|K7wo7hGWZ))>E_#=iyWr!XE?Zxb9+Azf<G_%KC(7I+J*`&;`!ObhtA8g)Wg+=tHD<(YmY|H2(7c1(5C#GoK*ovQ#rtm{dKbEyli`4HoAF!mE|zuNUjZ%>nQsFP>Z1W{E-k86U;5`|cR{!Wp-#-mJ5b|kTu6W)dd#Y7vBDVX}K^=hpVc&7K>R$<z$uyXM`Q_K!xsN4BQ8vx8M2Db+4K>M-n0#}&ZAz=geQCVJORGk36L0}5~6!sV!ECvP?@b;6^1o5ip0GiDSexKnvXiLG;N3HoY{3xmz3^!vm;|??TClRF3C3HUU*6+JcMjkHS?^*!-|GE3KZX>>vVfZFXf0Zj;qE4xBS(vykagKn)5~QkgQcYXC!2MM)B1+q%(C<&obYzXXQ)Cz+P+4%m)Ez47p+qXj;`Zl!0k6R02fwI+$0msFs_ndqh-*0FCymS7@V0u{BsZHV9`dxvHu$*CdoYne89tF876Yq&t-lUWV#c8OA>EpCc!8t#O$T^zYQq@=GaeE42mx@T#oDLB5g4m9JxW0BAFIrYrElIsUR{c;K?q)|mB0B*AbK>kh&-mtbp!iIp{Z-zU?&Hzo%ne!Re+pbLE6j7g7kB#w7fQ>)5z;OG<&D5qicHkA!1}<gBgSG;dpMlD&l*5m003@!z;M!F1#ZKzJzF3!){~MsVX3Bz+)ZT7+ifXBOyg*H^`G?Y6Vo&9@x*bqLhv!$~$MAk!MSptB!qR?w*dti$ia}kU!O*g#_$x?^=3ef1F63JA=4`$3#QwI1Y-ts7)cRI$I6a;R^=oWcuf>We+z~QyBQ)dx8&%hGt2>xoxP4Dvoeq3OOSvHEwQ1rMd_dL*%I{muYrPYe;Bwj_l+sy8k+9QJ={gVg@{z6}Pyf9DoKA^`K#1?^*Lc>rGEoF~2=BKm_Ip{TvKAq&n_cUthz}xLBpOf{f5+$wW%i0dDFmUaCY2lCfcT8$&9PCDLcY-X*KZ1Q$yJ$|Qq&p-=DuE5}cg$$r`iJy6Y>1FUD|vt){c9n>n2K*{q^0cFvOAZd$RrSO+vxn>Q3wKzb?148IjZV?>=c7W3c>SMR+K&_IKE>g+1e32_J1EsqEV<RbQ0O3x$Ud<Yc#_K9{0q%V?a}1TMDwyMAQ>aCZa7RcKbc**vT;5;+n1;bR{u%&)<H{E97*L$bZ~S}!C1m}uoI0Ehv%`s+C@CxidUs|qw;f7`aJ?)OgXDAE9xMQCG~Axq6+Gd<9w^On?!!UioUt`wHid1*SBy3IIuoC3r$R0%?4=;ZadKaE&)ZjzV75h2a>I%#NQ_v`Rb^pYSPrg~=V>@<P-tBQ!f56*KZ2RITkWh#ub3Fi&p4T1pEtXr2oKbuehKRXdVs<@aF&0o7p2tm>zvv!LklJZNw1|ZpnRNiaE|QKv(bh?9}4Qm+yw!mAm%Yf%va(aeh^sumBe`1SHwuv4=lVAR=LN1G8pj(NX-b)DIaeeZK%Z1o7zX|_4eijBqA@ZIe0EVt2SmiZ^YUZ@H>BVR3aIDaiFSC0IbTe0ptb0WXS730inO6vLCkH7|NfP%$=xgH7E=zS{@5S_sf7&G=2~W@ZImYe_8N34LLJ`P$&*aupDYV2+?OsJTh9*F&_|mb;+T${B=*3do1ecznn&cxR+b$tqfc81=tMRDr|Al5<Ze;;ku&S-DIx-(Y6ElS+UI@=%l`L7a#Oz57I+eQ#911ZYHg$OH#7Xx&xWfU>J>p_=)$pHMbrvS;wiu%PHYHZo#iDC8AIWZs25J8AUlxNUZD*bqGHVzn>#Ej_`CKnA)VSZ-0d$iBHL0TI$c|KUBKFF@4=<b!!!HOv=W(+Xu}?<}~zSk;4u^xQRi4&(#9g0h-wOnQ!eFuc|uo&r16S#f+EmXfeM{`oTX@GlaXwIq^1bstk`n1p$;w#pvKpCAy!%0e_EI{Rgj;U~L&N?8nUcV=Zn6NE;@-UtubQ&$+<jQIu#BjJBYi(@El!oTlDSmrqD@Lk86iKI1vCw}>{4*{dCuUb`+C-8$piWGg^&NBA?0QOt}?1LiHVj<pSp2Q$(I0R)N1Ksa6to)Au}3QVIR>yW-}K*|xGRq1+xA#*V;iA_%pc<;4N4Iet|0UYhL9jZK@^Y{GX2FvP>Ub`dxlIr`^zy7CQ$av<1p+{LaTgJebbPoZiJC|?(EVzz1on@p-u@=l=A^*UJa60Dc#=S8Ux$`-^l5@{Ai5lWRGEqh89rRpI7<BK_mZ^yry}1_Jb{b3W2C<X_P<=Gv4x@h=6CO%%G|{od@X>e+Uo`$mc*D$vnfm^5sMjb4uEL_6nAr78o~L)PC|H>=V$VaGet6|0B2S*BiHKbKqKE>GwENdA`1Q!yfUL>Rf$8vWG9*Rgs^D^?a{os^#MePbOrN-H-CN92)c3%Y^XDVVf3Oyu*eh%wl7v<58+?e6L&55T2vNU8%rWqwX2iNKRC_%|6qKk(mEeOkjuUdo%A;rVZ*HG8Lei50)WvlKa;m(bl86%v%VcWJ7KpDG49$5mbB$bp+j)l85jNSCUd$21@*9Z!i{<dY^<Bpkt|<y_<<cC>M+S!l$tHGh8WFk=8LD||FB`=AhQ$Kz@iEUGC#0`w=}UpnWci<$1ur2i6Js1@T1wh56UKEB2I1p0s-F444Hdn!oiF-8@1$X;H>N_UG(oMq>V`kei(4(U^&wr;59`~_6Q~f)C6FpTWCQ@<oq#T_f{^QCNuz4#EP}~Cjh-uSXZOBgC+!O3;o3SMtc%6lPMj8hqlbMWRofW>cRRDOIybF@Ujq<K&1~EsiKt^cP7@5doLL{B_0-QRT2MrzQ(9`_ShC@zjYp+NIzm%qKq{59Acw>dVZDN-tlq4YQ<B|;2HlzBnv5VZvqk1`Hgx;vsHJ|MkMxs38?l|Wgdu|kIo7fzBVe+1_s}^Zlg2n2p-PZ^xfK&!lj+dGItFL`=vE`PLnp!YAQ5p=JB!i<pe8dmo^tKR#pV_1%gF&_dGEka2i-)$L$q8icZ?-Pb-U>;;RfZ-)LG{nXg-dUBve6!4Sv)tFr_w9Y2gP!Gi4e%_#n;)ohlqH!01tg0;B0L-qP|-V^&38^TO&+IVyrCkC7q1qJBp_vSz>~>6<T`1v#NKK=kqaWk|^E^amA!zIH2U<3PzQ*vW;{1_-r+Z+K)&?NESJQ+8VGe*=rJWLzj&d$&v7vH*6&vrHir0C(Cf?;nAEDNDu3NwXON(edJ8e8yTB`nd8JWkEoU5I>SSMA-mZSf-Q|X>*~hQF|HJ5j3C0!z6sF&3T2Z9r^GLGO0m0O?v7V=j`?30K;9I$D=dO$Mm6(>gh*O(#M8tpax6I2Y6lY9S#*yQDVNcf;j+!-M+Db23-L!mY7<$jeApcLBXk}570BZu#>7uA)BNa{Kp<xfmw-1CDB5o+?E_#O3rqTybg6N=HR*y|IAwqS|0e9;vv3~MqY<!(#lVKY8|_yGy2!5k*Y^b>-b}*n${}@tZ0h|1Lh!KJk(6`ifaatEMFaO{7ma@zh8NasV*W|V6}c|Pr(9wa2Y(bA!}O90x5m#&+Q%p0@B}6nsA1$-%m$*qMPbR$J!M|!+$0C`|GO9`D%$u!(IOj8UJzX1&d_~<dpD)j4Ws!MUj^h$LKsaQiHUynu%(zAZjTK_?D;EC-@cuBETuXzDkw=T$0hM)um7pv8YVFldDXYI;6Kc4v_MT;?aM0yNHCzKHdT0WW>TRPAbNEt8j1G*%`H5)N4^OCI=gk{<<~^QV-%d7jsoh2KhZBvhEwni<@8fo(3XSw*+W)?TZKyln2<2k>)QnD>fk%(z6&(>j&UkRj>&;j+)<YSpIH%B8bWcm<GQgj;7HI-*yr2&W(p4sR$*Ko7$Z`4N;#njYa(I6LAv0d0!TR`Mts&1Y|j98(;z%4HSIu5RHo7lJ!3spo*W)<vLIvUGf+}&_6dX*JT3P{f1)G`5i18pUOarrdeUqNc3zetJ5bX4}L9SuFk~PJu7B7YbBV0+BI>Q)DB>xkOGm!z!aevOU8n+D$Rm$NMbDfY(*333?%6w$>q1zcOx+shRoh(aFu;wxmeiyryIH!XO%sV11PEo^I4576IHY?;ptJ|DEiM4`(FgOeOy)mZ7un*{r9+E99OFeq=tpfG-%+kuzQOjE&MtMfDJ?N=FR#n#5?v4I%k|sf32(_O0m9ukzxEM5@gf@%yn|r6>+Hfb>kIig~TC`!aASFxAPy?lcjku+m_6MvhcG=+<?Zw)iILKr9LLc7w0X+E*M&(t<WV!NZKomYo`F|llajA831OgWg_Elq}`dr?XQo)&(y!!P(mAE>%T!qYu#K!^Yx3^-Qp<`zIoFNg|0*_PpA7^9bE>DMyh2zA``SkFpv2pUiB>9mKz0`B+e(4#cMioZMGNOvpot#ZKbbWoPpOrJL-ofUtZJ}xs{#3k`m~5=y}Qk10TS?&_GY0Dp?;Q{oT;nl=KACF2n^hs4S`#{D`<sG4ufEh~Go;uu`(z3vpHx7XINHUkgkCmlw$6iq35OgjpV&eGa9oh>a930NNZ_k9eKsSWoNv%o2B}u}SP(M^ui-B%HnmZPpF)?AbX95CVND_0Pf7WZej4xGP#GK(TnhgqY|cl=d2gm*6J3G!I};<8nv>Xlme+XJu9Cq1xuDIUuQbfOA>gR*n2&@c6JPucQ}}f|}xD<M05<`R|)W&r)4*jc>79C{4cjf-mW_ui$6UJ&;)H$qfCqU0`B7V=6=-X--Z38U8%p(sV}ys%&zg2*@8VW<;ZFmxC<HN7kZV1xd%;-oseCh2A0=hTX78?MB5*nhV_tMBQ+Te@&R<);8!Z2cl2-kFXN!9Ct;;B$(_-p8Zj1i2uX1LGWRA3t2(bLtCsUN@CO_r4Y)w!gLRi#LUnTe;WcKkI-N!$Q6~nT@ZY~o|ZA!nIZgDhZ6jWs)<EULED?e&^MuNUmX*`Y7#0L{}Z^aSVSej=x5~|_m+*mL{60qVu>x=+qk77lw<oJbW@J60hjy``<ir6<$bXPCn1kh7tEQI(qRdtF#cyF;Lg|#69nP94VW5kFq}tvvtW?6`99iF{QhYf4rky|y;Ijl&R@Z`fAE!lRRFq()BrK-A_^I&vCA-yXQk{sSm%C{C?c53pq9nYDzq_5P{Q?QadYlxTKySr>dp9D?hs<dp!+FWgQ6u)_~%kA_>lkfb@1zy2SdkE(CvVYrOoaRPKM;4)|pm14Ls7<Oc!oIltI8yz$hs5CYTusoon((GolYGbENRXz-2S^k28NRAcbE@x>i+9W*LyybD?;RmFyU4tK2NJ5)p#r=oR7NEiQw#u$xes0rc72$Q<tBh#q;ta3sk$BtY^3CXPh4mV6Z<BS!D%HtI(!w(4=cfHl`|94!<Ur3_HYyOKnLDuRX5!Dd2gW9q$V_~RuV@w+@{WQ`V~&yUF{f`Cev6syqdsH3o>sZ0=yenON|z9Z3l(?7br|7D`X8EIA>TN}z?v?Vaeo{G=Y!mioUMq99OtY!%Cl+I8hnlWT^6aHud9X_M3E^mGiZVnE+xtnlXzF)$s1sTpWOxng8TQ8ACk+0EEdCCtJkd5QLx{ASh(dDi<CBk{YT{HMk&FfwYUU>(CDL9O1<~{II%>b0yhA66$B(u`p;UT7lI^b8tNq0Dest)M)L|a7+KfhiuR_V!P+vqqJMZcS`W*=HrM%tOuqEZ4;H1WkyDMc|Dm+jJ$zNf$o1QAQY@o^%4H`?^)e%cTxDu)1-$-k@*zm1D=K(;XJVs%kW4u&v9j=EjE01xR_hZM}_z+Zs1{XQEIA>`)YOI{~k0L%}ws;HEA9x`I+CW@ktehF1fI3#TXDpwRjwAUOELzEfJBwQ#rtPw7N<LaND+_j%6=ge?rQQG{owsB=j{;DlKXuDJMZ~`rsS~=q7h00dkO$SD)$UaB<Dged{cbGq{h*0nW?-sCV3n`56*f>t*hYH`azeb7T%3>~}2J@{a(mCuRVE+{c=^fAD?r)pjk$1$^gzL3n&&xj-3GpptTkz;0@JzUrY-=ICd`x>0NfpYz{3S=M@heca4)?Yk=m{A4(25~NaGRQ{$oovF5HQjG%6&LuG9Kex7i%2@Nuz{9CB93bbS${jC<U<xXeRZL)0x&zFL=X^^xIb8k_P&~win>p&Z3uAuR)HtMjo}(Ov|$QS-juY0VPwtk^a1iw5@ZQcK!DXUimAG8b#Y;hqlAF9UMSWSD)<m4~Qf)`1Y5e(@OeW9rbEp;34iD*2Mm-%AW+9x4-ldw*|PzVUHltI{lf1B3!#n;L&<;m&EC%8SQrR$!y6-6z&lN%}*%2#Ra7TJ`RaL@#~r=e3;enf_o0Dz8bB($)`^q&T)ae{-B$n5xwak_o*6qc)>ehv|ntu)3<AL63yK!<fBU%TrO1H);*zhy4$V5oAsG3?Wy&5r-rD<HfPl~O*sp(+m^&iRYg9<k`v|P<X6|rmS^E&e@TGIwDAe2^NBa!y@|z-Mt4YK-YYb#qgku(wG?GrPdFEfk!T<moc-o8iEYLE_i~{m0{7Odv5Z^yCSXAz)DX8VW%oN@MP+Qb)ikeiXU=`m7UZ|Nbz-cy0+`OCNnC~Agr7ai;Z6tKjF{4dl!+Ub@xr7FH6x%4bdHID7;qH<fxN#wi5&Tv{Sp?9!OrV3({Ny~bGY<^ybDuJyy>{~$aHrBWUqf+v;x4^1#sJuTVS9IKD?t<7&53~r;q{p|BwM8S#q&qqz$v-93dP2HtYz>?)WLW`SQezD1@h2hO8oiBughsxCwLubFgjUECZd$OZi}cc=jrBG|~$efqm4@kVtA=%m4$e1>qsY?5MojvPJ6Np4tDQ@UbEzUG}#icyxqNH@RsSFhnl@z(cXC(psJv)V8#}GK$4ZNI@-VEPu-4&tA<h=m45WQBO-WW(&+y!X!rBqDW4Hpj$oSnhYp}U#Adbdw>W`HJpVMOt)^eUPGNWTBAe>Tnq)aFwXT+v|zfPd5mR|#C2w@et~~Y)gx|G97SIK4maj0xh$!!A+?1H6afg1kIb_J?nNhI)Be^W40Il_l8@S1kPk{jB735PJitfPXS&FMPe*OS^hKe{tCdBhuf{5yR6XG<$*iQM%9L8VEVvOHG_bl~VE*L^JGp7f1)0OQlC$lBnPO(uAU%xJv&)%V3J_*vMQfN7N_lf=u92n%HzKUeo5K*LRGWLv^Hp-x^+i!0_sbkj@;=?ItgOn(R082c5`^7GW(mw}a+hyZNm4=Gr9_IA6w*K=eh(OqBG#))%>1P_tW3BHR!Qx=wgZu1%r=W0A76_aS261ETC{ps#ToxF(vQexs%nc<+w3mIH^mkZQXtsh4xIR}%XmEikWBUBDhkY7m@H`8x2L0n-MjUplG;g7u{t60JMblNYqe~sxHVadUr!vqg;;tk7Tgf_Vu%nx{~aL^gU~c+O0VB{%){%fdjSgVIY8O1udeP5Txb`gN2*}N+JAsS_<RFPyf+exLqBH!-r56}b>~A!|0bBhIie(G#;D6<Ft5sWXy3Ophk@Gug(_=riXK)wMaZ@=Xl~7e6}5gpEnl6@j8}vLJ5=SC6g};o=0Y)=n1ii_rv$KyaupdZ#c#GD))4o5-cXPL@1)+7-;f`;V=J=o!etvXbCYyisRLR2D{dH)Qc?LN$wgv;+c<F$`Qr~XrSzN@%*t+>xEp|&x)^m-?nyyVZ%anqH{t3k{SZ^w7~-&#TY22?&alCdg)<w~eerDsjDf`KiVS4=WS})@|EUXYuaU0{4mec7Jrj-Ieb%;>4N5SttBTx^$i<7<!o{V4xA1c9yC#5eFmf864F+`Ulrd=rp-1hz#RK`kf7ExL^G_Zf@Ku8)f#3<UG<7^X;p0rYFBF+Rea)mrqz><eIm;>GB4@`d4ag9J47iBq-@Wu%Mue*uL);L!2R8(g4fGaniI!heBr0VKH79D9`u+G_(sNv;)-dfmwJ<tx*WrH!M6Vig5RMZti$$d`0+=xEK+GW>PDE?veg@4lh)A1&S#u}!6FWp-C#kb82A2#JD?uT!Lk`7HEk9zdULLVLpI~0#Qd)Ji)TBLm!h!IhqvH!BFqmV^Aa~<NjZ232g93stHGoM-Y&aZ_3I)<m!hlLjAljIALWeJ$xDqZ>g#9lw2<-E;Q71_t&?FgYj3lFB@~V?0=Uv~MXZ2{az9+V?7u&w)Ye7X<YU6U%350zQji~q{<st8CfURV@Gz2k#-Lea%Pt|xVDJrCRlWtN;@R3oUD@2Gh1RBoPEI0$dwiIVaTNk1TbD8eBgHs7~!38+odxH00d9ylKO<r5GpY3YLQYiOKG!Ucrl115y&eK<I8VBS>#1wBpz!4i!t<V7Ws&%#a%2-$ZW|*7PYmm$LwG=<9n&n{%eLhS9(@=y`%OL5m@7@xjz3huG6c@`BmQAR)=dfyV`c1b2|Aq0VnQJvtkKu8&&>`W8x-Q+ZXx7WG@0Ek78+;)cda-p=3$SQG57TFa5#I7mym^na4uN|;9^%_49+DfrfY_7&OQ$>&!PuG^W2|tMce5fZYvdi3$sG}D*zt*zj=&%R-WGpGS#HrKcNCEFVK`#rjI*E~8P!Bq(gNyY7O*yi2|c7n%2HP?B1c4`AYwr!I}C>;G+DCnYf5L#n^H=D;<odY!rH?R)HZN7vTyVf$j?i7^y=;Hyw8@1XGBJHdNgf{vb8gJl?o|9Z?EUIF&?bba17xtUMkie^!^5c^F19YsV<Hp=)r|*&cc0;1*Gx2T!=|(9pqDsZf?n316~9)S%%bg9F0<vof_Ikv&bkpcTCF7FQd8`R0nt?P0^Xz{AO$2eJ{lFZCW7&djuH5GRZd`N%O)hMK6g6fg6p~=D7Ws-P{C-%tAOu1B)FSBEb-&X;Y~Z%$BAqHMdE?YY%;KcrnqfV~755G>z)Q_)$;U+j*F{rDG$mnaEO@?oZxGNvlkP9HT2e*_aWh*hYf>FegDYBtu|iOILaC6?!69ZZWz8Kjftr`MDEM1=i!DJIB-pAS_k6xF=S%+07YGI&HZ3E$!tLhxv{D?po&tk@CHVg|hR%axFqgHE7r|t)^paY;y)0Ex5Yo0;#!5l#-C`0sg^81x|STgDnnZTBh>%PeGBI6nGhiyOo(<Q_h_90&9*GbZcrtPo&jQyaje+d(Y}Ub<SV&U|Ou#{EZE6G<(B_(EKM<zcmam=*}~O-ddYlf`aXjNxMtF$lT}cY2zz3eM>S`9?C4aGj6Q@hWd+B*~W0N^!{Ru5V-7Mo@Lyc5k*OF7v(!zA1>q_3S$l!=f|2Kj%OSMmG3bAV$4QE!`Dx@j_6I3LD#?{0scgzydCEm(Rt5wm1X7&$UVBgs7qfSb;FE6W-()+=nu2sU_xAYD`>GlIBL9^rMdBs%_G;O)&!XzoS#wZpV@QQI+pqm*6Dw+V}9`80N!Gnqr})b0;n7ZQ1xbfCKY7bn);KkEaJIz&Y#2nlu<JR@h#5$$<&IajEa6XBex(#Bdd3q{H@yq-Kc?dYO(_!I?LklM`c6n|D8MueEYCSJTq>2!2hCZmFhq9|KsLmcjSN1xU3b07y{ev@c<nw8~L38Sd5Hxnuaw%D|ph+Dpo`Uv@IsmJ+{M&B9en_NG0$nydY-JGkeSHKi%{N*fes6^xpx%7qMI^GPYA5WI#edSG$c8NraX?jR?V36|-M8q)W6+lQ9kfA}S$5oAQfc65_ui-QJ2DrNpf`Vt95sx`_`NYZRQ@O5=0&H+n3irRD`jkbUX$e(*t5CSL;CSE{oQ(fH#%f1;gNh_w$z@6T!K?vUuv^sT?ae^4J$7mBHx6=RLhD{f}>rQt_uoI6MHM?nDkf(+X80M#U?{F;1tai2NW5E1d0MxsOGC;rj<t$emvBg2w<V;MrG<zX>f8az^h6}-2R3#kH=37yk=X2b!a#$)sj<qY{3kRtQc?5z`Ikc;k?m28I-BO%v;^tv8P+g$kUj<La?MX-0XK-KJe2=a%8p*eMx71W1DN{;!hk*&8WejeLD+WNe_XT_-R=n0?)#XJo5X~RJ$@rk}*ageyW|I`eJ#KZxUG2A#Mg!=f#Qoh&*)DdTOpjdG1@q5f8mh-i2emX5mB`<Xpj2t(aTy=$t_c8!KDix!=T;pvR(B`7R?;wVLv>rMO^&Pw`ky(e!5+mZr)a$GW)T`A&z@3MfKy0B9xf?((nNjv^a8#;xA_KrevHINkscQ>tVf}hx7l$bJ6p?{dVZLhnLxjH-3vkY#W6xnc!TT+jx?Jq={b|}dD?(~PH4m~pj1-`%T%{ioN&@t_w}-TTK5}EI1BvW%=3}CK6^@7ut%l^e9_k;2J=Wrx;mJnMcC*s8g>wZU4D?kc;SF%Ns@g4xr9@A2T(tN`q5Ar;b!%o#on)qR-OM)RI1ShhW3sA@4U(1UOaZyN#&=Z<4cH2y?zb+6s7x%R|9Bvkj!SD0&Mm2Zd@c~3M?7hhv-HS1I4WQfkoZ}>xA(XJt-vh^?uMEW=oJLvZkX|B6;Wx;Y#c5K-55r3QX&N;=<(!1Qcjf2LukC3mE!CDgf{z^nB8vCB~w_BRl`$4W|@5wE41n?b9^m8XyNXJd*y)CT}#qwcpYsKDxL@Cu`A!ZiU5^8cQpuO`~ZUw7A{*GS7gPbUh>a=7|y*jcg5&7zb@k{wPaVvTNcumL<_J&YvN=}A@zlsa~N%AuDS{)$|74Ehv8Tley3UK9v>;tV^i`zT(+{>^q{e=4a&Yd3Q3?p5Dd=s7O#X5Yh{7*u{=<8je{G*JJ#4R<I6&9nO>d+kV=arkvXqHfjPF*z<9SE2&ICmRrfe_K1d7^k3Gxo0H*oX$W*lZKeeWM8@RE_sOb$6mMAzp>OxNgDhk+zcLK?eM@&MTrw}0WJ0+b@>qjd~Bk$!`b)%&J>DNDD{fZjyCcJK;mgiK1x~Q|k3t43vB()CxD5AI`eS|5KG|6rI%r|4&z%;w7uV|_k7!522`_3GMDJ4;%9~bhJ;!E`0GfCb<i)oje(ic1G^lO-LLpC{m5<d0keIO`W=iUNiDRSC#2gbsfP8G=YBIk{s6~Ux>E(I~fXu*;1(pq)o+?ZMSs3X(5uwC35dfWY-)ntG;8=R_#>t%<WL$t5wtbi2>iXqnVk_9n_3^tqh)7GqEj6aulqDsA9cSB2RLHl6#rb$_enIYzE%5Y2gL_f}fcu!Qr;@kwlhDPI6Y9c?`ijr88uO!x};XgAD!2QAy+0;XmnJ}!YfRzPLrS^_beVN%bN@I5M<-6|X1HwB<rIT+jh(<4!SZ#mPdcOe+s`BAkQ;EurSf3nD4^Xwjgh#~Dkr!zoH1YkupMAS2+d|>bE)Zw$eYom+NQ_z%uYu6P&uECdXL<TzTeaQH+wfcHw4J-N&15gR-p}$@@MVGiS+4Y8<=rDOIY~sV(xZRatJ8xK_%5AcY49hO3B&$oSZduRt2W`I6((a?=sUjlH9aUsT9Noz=ky6s*WnI;8%!CnJEW9a#8m{E(IUFn>NieG-Df_XHy2$HN%ffO!yGsVTvftPg7q(J;Fv`H%!A!^kQiwgsD8)}M;MO5?ebqbNZ65tu~oW(^=hO4?6nFHQYi;UW~P@=(1zwIc0KWAvI^Y)Rh6~+@lRiY5IMqy%?ay>y{o<fI0}?UAdOaT*7#S^<ckIndv1T$8-*;;l+RU$N@^$l>m54W1XXebRj64QcElaoLPt+&!Zvo)CLglJv(}no0VE^EBkNV<^T6jbTXaFTTWNdLc_v{H*`tiK-@QG($^yLbF<v#vOUfCt6L(xuHSkrme?gscQ|;PZ?0o!>?!Ag5*fzMUhclGh%tCoD4268{DtIYsRF$RgQRU`Fb{z2o#K8C1n;4Y8ZW=W0=b|JgTjdPS{EfI9xaSVE%&iUcn4Ngr$a|g4gLYN7RGF7M;=IVak9sO8wmW<AN>Z!TyG|43JuR3?dgHO~;esr$@q;kCaP_4QSw(Ut*$u)9=W9>|x6Buw7<oW@l178f2=9aN_DwM83x3j@Z(!w#?Lgt1%+x_(_uHd`Tf_#t0r_ewG2ZB9rzWvecNNkCwhecwK_4{wca;Q?y!oM4;jw_k%vS1yp@9O7u8~K<J&4HnyC~{#LmFiJz*3dw*~5_Qec_6f@n_Qq9X8t%P#s<LQ%X=yK2~Ui+t#UkOu>-;<5OWs(Hw&ixe?w@Ie^bX<+~EYnhd9Sj{nj@zRRWg?<Gi7PlIe(PpxY*3W&;`ppgoX55QaL!<=4#XMbfEW(HJYx?lNjuleV|xj#I4IUUCzpHs`bX!++CmD>RZM|NY(V@tIAqrwTeIR>{VDy$@zE}RxDu~}l6F|X&hoA27_{gsYt>BEu&fkQ(@xFPVLUdMqTHc32PB#ZRDOe+>Sqy6Jg$Z*q-cOsD&r0h49s(}W+FoCn`0gF%xz7IJ0#uD&N^?g)mYsv@E-m!<;jW`EX1W@q=L_-hN3or#GzC#q*R>6`{p5V0>qf~64RLX(eKH4*07{HWl?2iR*>VOR`#{Hk_Ce>8BN&njP2qTNolQrha6|Iq3!8pd;NK`Y(njL0YuZYLJ&vmXlrO12;L9O5=-fWJjQWHcRun64_`}70=7NJwe17n3i`Cp$7be6w)3xV*2#a|Egd0C$uYVC?*Xm({h;Om;2PP;-T8~V{E655rfJN>Sg@S3~dK#!$^p*(yIh4PT`qWnR5SiXRo4pcqal}df<#D}1|{TWY7kbUHaI7=Y@!+R0}usq5m%1C5^G0<s%tw=r#JXSa<L)Hc1kq?-aKwT>`i>3rTpd@RFC=bL}cq~j{5310z%H3B5eEc^=l69L|b|K0BMS{r1vHGnG_^{1uGLw|&2CaT)J`LKLpJONeosKjoZHDmjRjx$!P;PXnnE7O91rj1bNECezO;e-;DR}lKg-S%v;RWzJXnyl*`H;<nV^qtV2&KAtRip!t8=t=CIS7?o%*zF%Q{xs(x+{M~Z3uqQ2QJ|X#1+XeZU5aBAyaR&RWvIjQ$w%1uG=kUz1~>SGH_FG{3@XR<J4;gp~!bm(N0%m0?LAx-GP(Oe(irA%BP7Se`YL43U<OL`N%)^9Yq(Yw<(F=g=k%~nsiv{X+opmii4rURn1O15bxKi=6`QI+ePrP`j|iX<W$WBTv`~+7u0L)xh>s{jOyi%lj#VZQ2%FzXClq&2vjxm0{gYAjg4pfJ$ydNzOe)U-&m%LC+632o)cVJlEhJs%C~aNV9+R^7D&}@*zNgC5@OxU#E5;kJPxF8eLX1lOD>wv^-gn<p<l?UdlV0M7qUf<n(QE{K?VN~*~?c6a{4aF2d7rMZ&E@9`jn_ufsg#H<qM*|B6=KPS`t~$M@@=f1Tj|M0}+-|)l;3gGn^u-ymmucZ3)!Lx`5U{v%FTW6F`k#Otme0kE8~FpD7}RyN>lpZIp0tD4y7~`;zypftk$0VPmLRR*nPxP=TP+34^*%z1UCJ1b~yY>tyCEq;)`!PoWr?J`)H~Ivna=_0N0;A8j>Xk5CS;5M@vDc0&E1q83uNU!1=h4qSHtI(YmrF~D3Z5Cqtk0ZxRJ+kkmVCg{+8RGffqo!iTh+|cND5v@`M+FyFd_@1CVl}LQybK6LmvO6=34*L^7<_m$zUJ|3#o9Nvkdo5Qz*@;^I0m5@vA3UQ(Tj>|Gn}ZzQ=$?n#J^e=8MbW2i4A6p#+PXLh*P(`C-Xnd59Z?a#wF$iMq06}kXotDh03gHpbtrvTRY%OMoJ?yhy$w?dFey}(O4fa83<3=ymawA&8EL(8@GzF4cDLW+)JIVCY%v4%9MAB8g-z)-uP61LbzZ`P<x9{huRga4ofQOMC14(>&_4GnA8bbhGG7jr*AR~D4Y&m_u+IAIa-53CT3)Pj$I)|j=KG?lJbPF@Fe)#S@D|ac<hE>4mwdkl76Pt!b;L^;Oro&bWup1?7MoUw!U`|vkoDC+H+N)<ioJ@}qkfk#!IDN{_)M-NKBLKiq;ON!=A`g#v?cZKu@TW6SEejTro$WY#fM8U6*V1>{xg1kPEjbr;e^cvPm*qRw0=tR!+g-VaG1o?A?A>oH^R&QosW8*%nY=rQpO}wR+aKN=@lv_6PxhCrRFS$hR2oe%1y?VrJWB8><<F^jf5FL0F6d%-09y*!xn-7#2^gJ6B47Ui0^LJ(8dLzu_pdt$r>36adzaCa}*bt(yiRIX=mj3PK4wZg#Z7S{#OZ{0e}IN0quh*0wDwl)Gwe3i}tdSLK;A3VgrGI=K87x5l9jM8!FHSNtz}dDyae(mHDyR=Q5%iqO|&`aG)k;Qo1T>C3T-lH6t7fwj%SRqLW1Q6J!u=2N>*9D3=S-M4_<Up02G7@WG7I6(NXKCQhcq$xNuymCCB9yN+$W-utj~Rg-OCWnnQbmT201Ox)o^g|nHk9PMy1HS-f<&ddg*ER2RM$JnNpZntV-==So|kfCbdQ{<|%>Gkm)d@uXoE$F>L*H+AfkG(~VCY^UMk<P?ml!YkVG@Hi)jI<$mq68d_5|P2O)Z>{v9II_n*C$=Gg<W*25LKuM4DB(+pgB9H9=A1HyuE$bqVIlx`#d_<*3x{A3qy7Dh2c>hgF_WrWP&tnayLxVM!hi#2fBgDWHK2U9W0rQdtAvKTI&w%&5to~(Zh4b4cT{t{LywFVuJlp(7t(Wj0fY+xs=(hpl+fhi^#B!13yTrNFbmtjF=0v$*SqzJ)`!pz8<QdXlQ6q%dz)qsu9a8G9~O`EjYMGdsGn(0nshVC&c#lihTe?S68bVOM@HsYH+u-L#I%^pD&MCVVI~q{9tUa(I+^&(OB(YF0T<`^}<n^nW^xYl-<l<KQ2bfL!|7ndSNeQ3XOrm@y4bEU98o}sMa>6(dn>=BW}eT=3viOmyXN2xNOJzs#X=RbvI=SxOl8n7S*qeq{HK4ap}mwmBr<<?GW{~*{t+xRSua>>2e4NHy{C}++&bs<Pyn?Im>qIA~kOihO0vpwFg22Lh~zjYbjb=HRcwd`2rWT=a+0ne#15zStGJDC)I+!wfIy?UiY1xsBJs7*;RKWIr0)ugUvB^Lpydk5zZK*EKqc=+4=eSw8Z_*X7kK7C)s@e)X3iHOzcgV{7VYH6DB4D%n3nNM0tQ!53BJ>kvo}@k-^dCvO|9xL)Z=7JHCF*&6(>*_CIDBA9T+>`0kv05jM-#9+lEekju0fh}pMUg|Q^tY=~56Rvzv3ee0vg6E$u-1%-3mmf7Q@y8MkF`n!uN1sBS}fq_+Eu(0m>v94<<@g!d8o?+|T_r@Imwf;C~&qGX_f?}SrbD-8cVKI?wo)LCpH5X!BCntr(VvvZd5++SfDgm_TMgXeSz4!0u?wG<i4PUK)OD4uu83<HNk8KE46%fx9@#FYj?<8_;(8c)QT!M5i0ox-5cb2ZI59<CWPr^0#?jwrSy{gilpu7@XyXX!{%FRPt#o~&^7^aU5KP^tTCTl)IPrvcDsn)ibwYZsOs`h<dy{j%%X8F@sNhkA=tkU3F8xLeH564t>tl6QF#}cqjiInsI?sdVL8*bA+s6kLBvz1IH(<(3zSsmO(9W*k@1w<>PqzFNIwwSY6vH@*mXi%Orek}k-d9Xo7t(CE0(T9wTjL0#%jhk<}H=B)y(r6-O$}x2$`^q72L`DWknsZL`LmeeznUmw!MA7Vr4<BiR2UhZcft4C?;KBnD%#ARS=7d6;6id-m5db(OG?U}Q{QcPSHZjJJs?nnUocXpq0q2ZhdoN+3#5#wlKm%>=Pf`&rP~DB;NB7)&vBB6tD6nCF{`$S<-`qof+|T?^zT?*}`#Jgi&o4i^NB5w=_wD<oOK$wOC5P=A1c%5kIvC@}*X+38{pIqD{Smf)`P|yQ^Sj4>E?c&b(K|W_|G_7@A2-Lc+eyjY9ydvX{>(|zMRx9Wd%thl{ocVRA$;dh!uH%^KNw|m_@d<JI5IoO4Vf`~?xcGT%J{84*;;x-j#5VUb!kIO2OmDKbm1SRzn8I@Z$2K~$A!>IZtowZboeefDF0o;_U+|^yj(U{p}EJ=L6316HZ$|ecV=&mwTaP*-{Fz}?sbb796xDMz`a>>Dua4FMTj7wkXREF5zPh71qnnkNURFePTgP`$dg1mM>?Ry;{ozcXE{C|n#hMfpyB=p+zL)a2FAfm79ud7fQ1Y9iR(tC(?u5->f*-uK1wbVrJgk@nGINZKwe|UQH3V7JZf2##nROn6un+L(d}%fvP_m0md31PSot*rKmfx~0305Z354-rC=dxnVIT_rXVa+ZAi;n>>M(f2mXh#0O9pC%$Yt}zi4s?C7GJf;@U)3Axq2sFca{ptFE5vp^g<}8b->6PZW4S=#H~=3?ds@!IjYSIk#HC*w1IJ7t9~3hvS*M~wq9VTciQn)00jR_UAUGuuj)g(L(yG%!HEC;K>y0~HmNn6V1Y(bS6p%sA)a;v9k&KTQ}kY{R|3^wLwHVG4DEH3#hp=_OtIm#m2-I_yUj;QZR?nM+j+sqBQdnix+DnRwQi;)h}GFvF1_e*Pp@r(Fa{BWHmPp#5Jm|P8~^d4^gS`JM}V}~UVm{cA{G9PbzW5@#s`eM1&H0JM923lg&0aiG<k;%6xRgk_pBKvHph9*z$jIQ9Tg1H?OV!dzON&Da4CRLRMPRuzOL=BxR{OeCr5A2sh?N&Oeu8!?(`lj26R@$bUB>mBk;~8HT7Tjtmj*)G8l<V`$%(X6}tX(a`Ndi-5Dz|j1jhmLJ|&{e54BcAE4|*y?5s8TOCN*R{b#>6DKqq-(Y@70#;hBvV8v^-+JvucxL#<K#{b?ojnZ?i8T{@(VtQXdhI}8C;077m9eLRH@EB8&6VmE&`qN{;3z7r6t0qr(#Hr+cp5c^{&jt@F_BA9u*y;>zf>$f-~**@?fWWk618P9>k}*xG0^5riLFInX@*Zl)nK1IG^O^!L8%fO9WkIQTuHLR6xm%4&iOk2(Ctj&C^t#*hrjPoQGTv4jv!^rd8|Ak6f+lN+P9|sjV28rJaW#3;=?1b@nlfDQ1vh7_`D$urML2=4`*AFpCEN@9J)gCe~#14%HKvzE&dpBx(?Jzh^dD6iP_z+zL2<7f*v9FYQSbRu_Q*>o%XwF(1tF|06umV()^o9Aa%&oBatW+j_~L2mYCPay<P{76<jgdLW0@<ksxXw6RXq?s2!pFN<bEA8JqxLc66g%Y6+$xO|md+iqkLM($|>&cg;5-O}Ei$kK57kZ(tX`)`_+-U&4t{9rZ5UGFMPB;6V?qfNQedVQ%0%67rlSVK1K+WKeB(5N@#Fw1v*<I<bq(+z+;fs!fCy)`H9nnvA)!YlHrq;6HZ~cX75NZ)YYDtr7}5VPc^LPRDOeCUcRtX(u>HQ-`X*LRYk3qqkv~%RUEzH!6$Q3l5ukA+&rwKy+{&px%!A8-zyad0>io;exlV3D>7xhT?=)dH7_#6{2kwfv5zOQ)ap$Nga;arVg|0=}Py)gDJ(|(qY;iskTJV6dIU4PQ!zVzkmti(u1`=lQjkc8+@z#sOp^RUWTok^?t&BHSfS-)gkasEK|2eQ{Z)gM&=Os=^-T-#%-~f(FLjwVd(9yopZ)PPS()?XCd4GMmSdQC2tatkCKX1@OT`64c5{k@Frt_Yy6;s=x9Oev~;c+;5ijzA<*H}K-+Rk*d6SVmq*q_VpJZls2@I9bXA3fOv%PvS_T5kJwuCqHUfgGHdZbQ+}>MF(-o8g2xY32Kl<3{XKn1BHw5L%DO7E2eM-c$ClpeDB;y7){<7IpRvFUQ8f2*yi_D9veD`S0T_t6L?Zi#k=nGzma78yjHf>%2gqGDZvxARa&#8M>UfV3JHTTUsE3{z0?JD3t6IPIRhXFfGKu`*%2hzo8DF`>t)^lSyZ6^_db-^_6HiY8Kt$8C1GXS^1A;+YGWKnDu{vsrr)&(~{md?zqs(&~vq~fd9MsT7t+{!WFYS2303~MjHhG3Fk&T!kz6OWT%;z`<ek|Y;B#<szbL-$A-q*xJD7y_)74n&}usu+`#`MJpzfrZLQDr+Y2ho2btam2<y()e@E`F>*K!;f1F^}tbU{cdwSw+6jfuq%gS)U5ql`?H()UALN@7UKl)9!Mu$Sa84g%v7aEr?Cl{@1S*hr+JuPqo#{kFx^&A(~Jn8d>2eXq$0BH;QBIw<_#4rGE9)V_9gSnf%x=M@qtjLatNPeGq20K34i`z2AFZ_nBf2hX~!p~j@_0R-F7xQ#i=Z7$zwiR(hV72A+L=kKp|e8c%@2k*k?02ws|*YBr`S&;HnUgJw!DjtxNzwmGhg5>ORt>=CMDWr7<gz=*{%uq0T0Y(T#D|C}_M@ugPznr5NS6!QF7#9e)=L{^u$&T*sxb54C+m9Pfj$+<Ze<w9qjBTeMJgrJE;418qTG%xVh$Nmtj2QKm=d572NkxcTjo4})L>cAFZcRV_laW&L6fn(~3_F?f+e$^>Ft*i95bQl>?&M=+MAWHJEbCbg`ubzI4aW4By`32Jk@zrU7<a+Ng#Pyp+T^}c<T!tB!4yysr%sG<iQ+G}F<sZuzxjTmNf8&V6ZQK})wCBJPAX?A?=hd=qE(E38Ioi#~nQrKm5oECA?%zD0;5cEJve$AL>r$CPs-D+$?o#lNySyW=HxZEG|p`S#q$s{l&fsCQMTiGMw+G)0)lU;#7!WE=3L1(T^tKt9d6EyD|&EV8Vwk3!jUxsth1esus!KOm5DInPN1M&-ial?{ux{GywNR!f7yjdGi-4<R#ej3ybF2<@2N;6_b5I31=lQJ3|?usc2eECBIzzEw>Zp&guWTI<<G%5?k+ykWqp2s;;u)X9@3L?Ac79nDZy>2354lOoP123Iep*f0>-IhRiAFpkQY?>1iWXm6CiBQ#Kbxb1=?;|HF2n}<+Jk&@O%U;;+DjSC4|G>6R>w<AxcoK-wk~AFQ0OKC0a3aw4S4$kTPzn~anj5=sKF3_>4-)}>@v18DL=eL|bEdB<K$}8RA(%lio#ddAOUXm_hqFkK>vp(icRN6c2`K}}@noRPP^KbwI;+HP)hB2%?g(RSpA8D(bxf5~0LP@#`v7A=f}4Vz*9+D+qA~pwgP1ZrhLomwRe+q)=Sif7V46X*a{3_9h<*wR@)Um`r7nP@M~!Cn*Hj9ZTap&FF3N1!H#A*M8pqJB7^P^9khQ_VFn7klm6KxRehe_$p395epj@od_r@6xOUc0nAl4PLBnkU%<+m$~b-rAIbOU*S2yEqFjGn<JHWaGl6@I<6#-#0c<2Je(oLMEe7c=z3Ia&u~=h7ZXHcNtTSix5G-D({BHBfAHJI_)I3gvZ^Q2yKuO2{O#5X85?8gr^=JLIELC~_&R&boYRg;gLurFC#zhJqzf1)ZP2Fn8(_>RR>T5tOz2IZKQbp8HWcYFO!^I~F2MObrndg@nleib9V5e!h^XY?)<Qz93r;EQLt{7(87|<mnYd%s73{YQk{()z_zbB-m6CI`MQTES{de2t@ty8Sx5ifjq*0<M=IyA7^bz%Q-3VS$S3x8B=i?^JG|(GN=T^S}+s4!vRaDg-u00s6uDXz?=5Vj;nv(Iu{%gRHSv8-*9=>4v~b7Nj{aXI*M&FY51(Ygy@Asx6w?43mSP95{eKo6!1*mbK$iv@YT{1XZc<!@6ii1Ye1v2n}Z_~N9OqK0sG241rZ`cOgXz2>!)#<7QiS~A_?I;A|<rlwjEZQO?TjbZ{7_-0lKjaSXzX@$%8KHSFM=!72h5P#_99;E2m=F1L~lix9Y<qGJ8`7Z{R=OLqIGfb35t{{g%m?8A^&}X7oSA&loOp`KlQ1ZfMl5czs6jLhG_O{RS<dwT3eqj12};IMh>zXoVL&hn^>3(dUe&1bUcRE(8@4hEV&q+SD17nC_~>WB8csux|k0PhcaKt-l+%{)ac7QC4@SsXw0~lV#(gyR06jgbpWS0XWU18gvRg=%N=YIH@CosF09|y8^8p`!YS!r30#OJaUxAEnmTYzrZpBMt_=#QcZXi8@g5fITZRFEd?X!#QZfhKgrK&Zv-8%hhIj}sZ1s40BQ+3^!NV({U*Ny*)9EKxAw*phk{68_33va9jix$ZgL0hN^&T#hrc0dkj)2l4BYQwOO3b=phH>|y6T}yEh(g4iOa5o@AxH&9u^lWlmx9)aQO@J7bbn3@ZdtFDJfzwlPW_TrifH8F$Qp6J=Sx=N6TcZw7p8#oo@3H&lldC^0Iiec~k+7S7gTo-q$hJML=J9);+2)p4y-{E?3V4w(1}gC&W}Nzl=HD36?i@9!$V9`7@R!gXeFq)bJt{wM}YLWJb-^uEmsx41jFaBJhRuGnFFrzXxkpzw8Me4`hC>HeJSD!_-=yy%cyq6lBb~_^2s0WY#Fv^MraR(w@Smo-eo;<{tScBCu6Ez#a-T6|4nP@bQD?5cg<QV?y%|z}NQe2!aQg-+)f>4h<>XBr<vG(U97%fb4yb!*##6!QkZ|Z4P~c(UP2;Wt^Xy_K}ZOKMUh9vBo5y^r3&KV^#*O<0utVWNDsf-<y{?2APkd(}&pvjX1cE+E~<}AYN}tI{VMAM7yRb!vk_;$PM)Po*EqCU;oUTi4n##^LPZhCwBNK){di|!g=Td<yzsnpnQBm+(0Z$;-$RxKTQHtFnvCK5;{*w>D01@FgukS;p(g1$77#Jp}?h%B?y2AW_7?E1;&GcHYl1Yjb$qzwx$re6J^{{Qr}$vpevyy!6`ttO!9<^M&EOXiV6kY?c}dUPMn@nB`26NLJ+Ey+_DKEErVXFbj)=J4>68+iSm@@g6{W#JexS1J9v%RI#M76%&HPKR)=<M-Fes6YL|%etk4vkx)>Ja&;lTH2*mH}7>Pcay+F^JtP$@Kz?RBl!*UKx2bYIXfCaTM2NqKEC7Dum#H`Hzbr}vdM5JBH(qE>TZ;k7A9@5fA5*l3fiiQL)gsp}LL4!olTIQd?P!mb13o|5xd*yOHQHF^{{=E^h*&`8?>87#JN;}5flAmdqyw^K~(&6e<&dZ4|_JWRy=(-(Jkj7IOS<LsDe+45;CrtO#NStB9l?^vg@5UqmmtSsy4sz?;2z&bqg2bXlc+uNL(>T%-g$9ot&VI64+Kn;R-5leHv9x?b40JiW+JKicJz>rimDINy`=wj&SqY_DKx=nt^*&sEOW`}QDbWEXfbMC}b3E9}E7E3Ira4C6f-<rgaA8Rt+LgID>=R`40J!T4BRxJt(CMAVLEjMHU_eC^KJ=iEl6f!jVF!imD4~Pv4LQi2W6g1i!5XG%Q9&U20_usf0cjWe7Cjyk!1L=nKZL>yqCt_D28Q^@<;ohYSk9{R$jey-m1Ro)I82u&s5FTIy4XL6uU+3qYuILF0#(NhnLa98@cq~n@sE}X5bA5k()_A71-G0rJUf}Oi7ZGC8ycQH*DxxQ1jad_!vnznV{>+S<k2-L%ObsIM`!}@78_w5IjukfQ<g3Kw2nh`f9(u8jmFm#^nGT|Z-=F3)!uYkGnF_ii^Nz~*`(_muuzKFM*trT2z8@GxJ_=`hvan}oz3*LOlX6TEyCwU-k=7CQWPXA%L(R<7S)Djr^nxt*UI^am)m~$m7lR;4)4@Q1fb$wRW`MqIgIoExB*^OY|4_P#duQ$P{kU~yBPDR)?-TWKp3B0Ti;iOi-Wc;I(p^79Qr8rW!tljog479t<5UkaNG8NvSSqq46w%@L<MhK@HLTq>h!iP2@<!|g%Z_BJU7lsO{P*jhad1uei;BJ91{(!9S>I9;7S-B(sd$MkwIG&TclY!z4XvB!m-De69-Ek7$dq3hgKslt{xM6|2|Ro)!-x&47DdEG3R#{_8Kn7#gdZAT>NlmM2G1?pz1b;VM;g;`JN95Ax{7mnh=IJF^o;qyfr<6pS*sv14;ZHFX9&@iEYYb)=?{e8W|E<O$qIbi*A0@iSz!l#B!BOfyVKVVX7s}RH^Tq8=~k3grEKZbM|k1!4}^2xqQ7BW9J|>Ck1Ud!b$wn1D|8oE%iD|6%KmX?YlAp)E|Ej3n-?<eS#KxSel$YA3BI}jjC2nzpqy|?h4X-q;DtLj^kxYMOow^FK-YgOq1Kw;9_ZJZj_$-?FLzZzyuszK0<esAX1M{&dx<E3zErV*yoK<5Xqs{RV`_MCI<;5GOeikGzl+yw#YBqT6sPUo}V&-!bCt@$6>wI6Hcs>MEy_cAs;#^MCp6E^@ZR3+WA_#{lCV1-PKlDAmIh3@M>=lUxUpVP>PoEaQ9^BXOgIc5X(C8iGU&wJODuyJFX~~xgw6(5U$j9jYY5iT>zRXs$1bs+kigELw`x9^*|916O|dRbi-!>82YnyU5i%q|03hjS=w+q;rD(E8OehE?NKvInB`rpOmJnOOuU9Hz+)s}pf2r17osBdfSTP`dylT-x(KP)44Th5r}Ig3v{LIg)@}1gYmTu*?t7nly;d3jH*mU}6eAzljAbi7Dn+#rB|H45COXa~e2<wJpjR&CuSUmy*&cr3c7sEcg%5}3a7*l|tOrKvAO7{M#&<MR_)DdqTz{=gA3~_by2||0`Ah!Q)1Fj6NI?rsPIVVEWC7mDAZ=im?GRPt*u-Dzp+Y~SR<ra&k>GqY7Hhs`nJN142<z4D_eRkbE(;xJ9fgUdp49>=vSTH&3`P?`X&gpB<P7@h^S_mWWY}*XJ?q2jcA!=R5fe}6(e=1%T6SI*Rt=Q)0WW22eU`8>X;;g&+vYQ)u($O2u2?nm0@+WesWr`M2`%4?qzq|DpXN`qDk6ry>@lF{TQT(#4Y-(L81$zmNvYYWmO5{G0?hX{fUhS8nP40H9ACu^sN3Z1EA29P0xrfXpa%Vm6Q}D6cVA2jV3t$WXc~UOdq=^3JQdrYepU+`I>gvJ{*K6f$XFc_puw@>+kpV;nagd=in@(2m_dw0ejv(5FbL+$?OAPKFB{(MoNDo2vrVSKS58tP8-=MPRblL;#~8DqWw89s+=T_h$Seit^6HSHL7$F86`My~)pJZQ{!PW1vk5li^D#&>5>wRhwU+QP5~ksxC;xK~>H2zHmj0bdKvW7WSp;HX0XkM)CINY}Jv7)c&U)yB#xGeT^OtFmlg|2XTsRbs!(rE)FC<K~G`B{H7RwQ8P@)lFy&@@*-DbF!tvfH5+@W<4WtNc(M&28CD|sYf2#m%!ehAo$DNrWZ*!n}VYw<K;hqriaXd54wJK0!3^QKr&)IFmLa<J5C$TAyYKZ`Un6O5bCE#Yl(ltcAvz{%Z;`lTAE`j6T@qy+?Ntr#46k)&wro(9g$r3h>>AXmQbi-eSHlpfKqR5G}o8TXR-cLBMS=u&(t`*$NwR;Uhw30I7GGJowZ?S2O;Ti#0r`{udxCWcU6>!^XGQR0H5rGT%4-^`{2ZDDpP3Y)e7Tzojt2;snND&8+2m!|4TsIF7nwDae(uFkMEDNK!Q%`c8-yAj#+=TUj&p3ozJQu!)J73NJYUlnvIhN6bqqGIvl8YU|L+WVFVfjkq&gaK=pBWGHS3nFXh@Qb~=<5t`P4iGIT;i_B!M!Y#jJ9Iz7OH;<ro*wK*o_I!B<?`WnExy`ezg5k4GN*RS&x5(XpvN4(%vEA_8t|+rNc~}4;lhcYEL|{mx<uhR5F~z1p7YoXOU;4XVQ50~m)5wa{CG4k&5JCsSibZf6Gr3qlVLsiO*2BzX(`bHgF+D`WE%AL%#(_$z{sq%+p~(WPLd3EzEP%-6z<AbVuZKQwJMH8YzXPae34c#1m(8^>8MEjI#)jNm$l+x^w>Rg%XfZVSzUIJ4M?UX5jVY|XpAJCI4!S21xy#lmfHs+!kq`$q6JbTQudBX(uN_Zs1|J=oz+xam&LNGIA)@R#%TjL2kAA=sc4{7sn|XT{D<FgOxVSfMktMFw9OVdX5@H7nDE9J(A8MB=d52$yJet!$dWMWLztwHso+sYZ<Z)xz=Yb7*Ewm(BvR=B1T=V7y~K|?LZY<NUwZ=4;)-46gFNW;&t%##kL(7F-`w;LvQfQFAeg~HwwJFK1#6-Wn06NolHS!)k{k(zB5tG=g|p1T8r3F7wioRkJOp~dHXx0v(uVu}t0*HIt~*#r3CF>UpCUB@2_nV|fmiKM1jD#BJgEZTbiqU}Cw=62fdt71M`d$Z8;)0J9Y6Njy)9zG6XhO*f`o{)ZG-C`i`s(*Qn8&!n~NhsAQy>`cl^x=9=OhFp)I~)rFy8F)lnf_=mJ0$Iw7j6z<BA3?_iw`dnPlBkw`x3_P>kZTBEX_dDCQ>zsKs~#a-lmWA|<@vvkPLqHbFQytj6q?=|CdyB7;b?AMff_c#0$PFieZn%zgvDi#Fu3{SJ~ZE6&Bi#px*jd(94@aBy%rDaFDV`E?{GQl|v8}EIvpHTo<$q9s+)|ii0id7b|$pL_=FE>$m#a-M}Pu3|IIIOZX$0{#X9AXUw>lRP2PI&O>25Z^VaT;Yl$F&Fv6v*TT+xQcXkG6Fr>BLCKlwP}k^d*%co)p9>><28Rug0z?j9HMy3~<mZ&`!MvzrdH9G}L)|^G@$c{~*Su%AOXWkkxOKx*g5(3`ojdz6A(JK27>K2b;=Papj81`zh`6C<slIZ<*9bZdY5R2<jMOI(U6eQ~-a@4gs{q@9^@Zkf2(*Rt&hfn%!tr-(9=;iyi^VJZl~x_Fe#0<C~2yy_A#0?-cq9#9D2+X0@=v7Oe2(g+CQ&wIMafv4n`&L>0$A)CC=Tqx<u;<r79CSj6-;plO~Jx5I+YxX-XwI7sGAIS++Et5xm1OICYplnMnRq|AiRI^;>kSi<BhLg$DYauR90dh4&a2rwO&kSU2r#H1yO7~abuq%qSSpJ`Y@>_v5Tt5o;O4jxu^N@l#d?ta2Pf*^37bP7RLn=^>;x%O<suEtZq#A<dP4{e8nf#2d6?flj{mqOiD9i+ossUCTjYS#Q16)ZFq9hbU)GxYZFw)xm}fhwp);Cw&Q915=*g0E}5t020@5h4^0)HCjqb`zMD6fy=mVmjD@smw>=6^Rb~)bn<Fj4BRa&jkRo)@_j(!3_^Acb)in{wyoBQe6_0nlTi3h%A%@zJ|sclSh{-G^h4_PiRB@DhBNfc%9eTBN%WcdOU)M!!bk!#p4_VHsLTkm&G3+qQuDl^VbA>{ht37l*>4CJHfe{sleviUdFst^#S=GU9iHKm_uqbX=+u!3a1uk&+X}(U@OiI493~B-Wb%ZG|WF^?`p*`^_Im5li{$jpQPLt(J-@sCxCDF*@LOVZ$E8wN7u8bl!<0mPg7)^q|Wge{#;g~(MSc<DR_5gMnEMi!!t<0o~Yz#SUmWXqj%-4Kt&3^g=Ax0Ktbi(<odXkG}hID1*C&s35LtKZ+U(cYDiQBlpV84MO9YQ{p~9e+TL%r4P$C(Vp4r0V=sYdD4@dkocdMZ><yjMX&^|gJIDXy)k_@HYONpBViS^tZK^Utrd?ID=DUa5dNk4rweKdDYmwS!H@?8jWZZSglqed^I))QJbNZp1doUpvhb6(e{|kVy{^%wyHx{bXxX&;2RdfNn|3g0{=A^*I$4nn}J@lTi$<#$E0x`~h|5)%)2c-Pc0jy2)$C7U4feF-H?^UDBk3atRjP5@7tn~z|)By2$5jVyErsFU-{?rWrigW0>wnUcE3=xuiSowW+ShR+YJ?=}%s!f;ZM@cyrtP)btO&8DPob(}|YI0ekq)bS9Jb?BhVsZvx3gmWEQyArlG#b+8vhx-~GF$l;4n3B_5h<X?3D$WdR0V3^*BJ~UOhpj25>FpuScC+~;03C00k>8jA&wV2&hM1%x*XV1CIfOtp{*{YJSYeqlL&gXhgTPYj4ScoW<<-n#lGjRXCn39#og1Eg8d7N+Q5rij+H@gnho8@K3JHg8=zvAT(7{D5**?|OEfTVyAO1t6DHA(JCzxAC6!Ds$QwPq1H7msCB2t{5#tHttf8h9r+3;ERYd?&!eM(?5$+n8Qt8ZvHYqEt<7V2sxCpcr*v^BSjhnjgglma?f|*bRwALncdo8V^3CngK8WB;Q`3}BF;?6aAP$B4Li(%+s<sTKH*xO^(65U9tm1DR%kLHUG?+)mk(B-ggD?mON!X&09FB<d-T2B_kF%x^w|2fG`sM1*_8rPNuM0kEqHD|p;Yy9yC3FnR(!u<jm9vVD?@JMN3X6ZtRZr|gp6oD)+@^5&3nxidXE!s)2L;!mVe@rp2;gcMzMZ&3=3evKi(Z%2~l&%a}><vva`85OBS7zlqO8r|-{e3qkFd8hvPl?u!rdU%s#ABPj;nCmn(x#Wyu>U0i<m7l86~fF>1&L&I4qM|TGlh`z{E<eW`Jz&0mvB?EEox?`+g>`#j5GLzx)R_nsXJ6DOesmq%V**(met_|xEtb^FnDob2qThf2IhsmH%x4=*rE-Y!dBmLiyg_a9+Q4Vw&uFhl8Ek(Y&I0*`~{3Oj{>Bi<G)m4BtH&Y#@MPBpfuOiLC{r&>sT)iw)jp&cHY2M2f)|g3!~b<FNV(5lTRfirp;W=Y(&H%^;NL-I<QF+@(tWbe9N*i5+zX&D&ud&ns<2=`E{hlK{~TJ37a{%1pnh}A#E&@<bB_oJt95^NXMHy-T~%`?cc<LbEg(eK6&fmaRJm27tXX(Nz=gOqRk9ZehG)JNCj5$*UKd=2dk}pK7Z&Zb*e?Qg=S6C{ef(NpfVd<evJ+(>=eqAXKK0wJSirX&Mm#Yt3WZTXowStgkp?NPhmvqE76WTgtX)F70^0gLazZx?EX`j3>vq<CwhF~==Fe^!BDWvIR4*Q7(kf*F%!q!@!D*;2(;u{!lipaG?swX1Kb&KXk;|u1c_*8iZdeo*ua#;68Iy~#h!kbzHGE_%C8Q!#XD=rF>(Yv-wyWDw_{p9+fO_tgr1^rTSFT+0-TP-4l|GjrrbKw<Ag$7Qt4iiz*&(#%>$CCo1yDR$U=gH^{aqb(}h{dkCV#UCism$V*hHlGs}1W_8I4YjI=hF{T&9Cf_uG<N~cVmhX>=JFs$^bGAHXDmtv3&xRI_3(WH08R7QY7#UIUgxt!fG(reHG!JIV0uGYWJr>>V1Zzx&2l3|LLC=(|^hmrK~u(wpOIVEEjRQEUEVuyuuBEpbQ?3XfpuA+&Ni$<%%XvRDy%Og!p-b8u}z0t%}KO_6+jUEjO-v5@Oyp?%kRqE92=6_RInAE^OWkdYuAer7;6&wLm^`8SSIcli%y6%*xtM^dj(OHK>AT1cJF-ZZ<S(cXgW;o-Qe6_R*A*FCM2is<{?@oJz5aUT&E6s$HjFLDrzq<!dc{*UI6zUA*1+;8d%R9_S&*mG_{Ytk{UI~py-GdW<v+X6QO*BsTBXU+Wo0m2m!_Imh4ON`#^=HmFGGP$lAi~5F@i82Bl5buPLu=PUi$YRkOArVpH8xz>BchmgmCEE$t5?pP8j_?Wrh7L0Ar4T5a`+vVnY{Phxl8zIl%bS%648DOfUDF12C_&;;jInDWn}P>=1w0*@;L3!O@qyq&`KU>@hDtKQGr%^z}|=%4$-1cPkn#wEWak1yfHb{)8oiJ7H?p<-+0S1k(lQ1gZ3EX0+B6dW(};76)Q0TsD;gvM5id~o{f7$+ZmKBRAve28S#KuxOU=%rwxU&Y|ia8LnLh!k{%4r+L(9{D-<_u2O^6Su5Ft;V4k4eFO4Jw-(-vfIElbc!(Ob<lNItwsHPi&qhwxp&U9geg@VgVGix5}Ju%MF4G8*qj&`M)UBGrp0mPT1m$Na<v?zN<(U%L7TJwbg@gDd1wW@nJpMi0d8c~2GXd0{>wn(nz98A*;zcjFxy9k!yleWkc)S8P<k_lLa;a>TXr9}(etV!BZz&3_ToHUOv3DnyP6A19a7%_aK<awTU_G{l}tE%F=De?VBq9m-}Dx{%(L;ok0-2~^j_4Gcu%smMl^sxqbX0c4Af_mS3rT+#PSkh*Bv--}(aBdB|n_DPnpWvL$d{AQR%*Z`@A8vU2rZ+t1gN-)^u5fsL=$&sYe{WiOAtzXr<jI0V3I!+c*N>B932qF(7jRM&=UX6kx>_1E!o~KsfwU+<;cq+x<Lv!bHZMZPiWNF>ejbf?t-8@5Z<xJuqKwAydPVdq)n0*IhdAyuGwBs~U@HeF8MQ4>7=L&Fif7tF>*B-0FBU?B5+;T!uoU?jwKHI|GIr@lDoS3u^n~GI$X<9Fi%V4`W;LQ7x_r?IQk6Ig)`;qW{PlhjEaue>*@~)lVK6a=*r0ux2Bk;D!jq{v37dk4nFYo{dcv^zxCNB~-uNsws1h2rnsT?Z1@hZ~_Cb(N-6&qdyRQG)@C9_<#CZV@yLMC;Nec2^vvJ>{95;Spifkw3Q}6~y7Qhw5c7tu+q2<%#_6F3M-j<A+mX~;-Hj0V!COwC_dwuGLfxPz+5>-qx-!_~f3{}b?INYB6ebf4R|4<v_6|mcm5`?cp5*b9X4|~@Vqx+LKVF1r4we8axj|;e>0lnaA^}Gl}QC{J>bCGJ;wwqi0?htqz-4db;14Cbw()J|%GX6fJg!dt?)byDyhphWpp1zaJG{vfLOBThBDYZ@#RlU!O&7xl{YsPN5??+~YuHljp+5W0X!fDPf>o{WKUFpz_#a0b+J!YZXPGNPT7!^qy4DQgf&FWDs4BT0paqv_v5C`Gs?Kid|@V(HDc)&NzP}cCW#DbL^ECi(E0q2mbo_w&&p^ft!35SX2FC1drRzm~!I4fuCQP}DBVOk%#b4$8TmChzG?#DUYZpjh+t0-{mg+(|4iSfL>sV^QW!FfQojp5v<Vo&rN^rckcheb#7Jg84k;NMyE3=$)n*!)8(gpi6n^F$L&7C3Z+vhIEhE8#Efo>ExX{v?v*v%>?bKi4*~oSss|!<gE+!97w?QG^a1dN5e4R|oq9;YN?hLG(^m{u}DnuT&hqKEklnbh|Gx9hr0=;7$LE+MJF$?V|S~p&*Sk<6)WI!{ZKXkre~2G;Jo^xrJ_xOu+#$!rOW1`WY{!aK5NG$b!|ar-{u~sS#FUo8})RF-7_eVX!1)0hp-YRqkk<1&V05tjT6XFIT)#mE#P>3%}MQid<%cE%L-7*F@(OckPUztdO$f_W7{sf_KTw8SVtxcC6%GtQBz~romnex^9%j2+QK!jGoT9pjdDNyMEm?E~<Dc9O~J{^&UzGg%v;wz$%a0hABv;rCuYsZw_sF(|@B0JU+mgs7hSuDO=}^Db6UnsbkLR(g4;eiNp;pRf72>l5Sd269WaMj?FiPU7~u(j4M>&5Sh?IhiR$LrAlBrtGFN<x~hS^b({8kJGeoJxRl3X;QvfVTYHzibp~m}g{`BIGcJ))O+GplHeAw`bEs6JK4KWk&FVrfg+_%Pk94%d4nqGamdr#nmU4RiC8y9Fz~pD5suhK2#IUOz+39v>#`=j5gPP4j@eVl;$i+hhb5mqppayhMZdW}miE1#d?YV#d4O{rgRxXD5OuN7$U3K2t`r&exPf)8}q<k;#d;31PX&fsg0*-RxO=w5=9mQhmVo^?uQC*gK0k9o%fyU{CR}B#8-1l6@;MB69S|vjOG_}ig`!uHl5|hS{42ri~oTe}$Q@(;7feXEOA;HB)JQTr=Upyw^j$u4E%`DCbK*2+{?cjmD?@Vj)B@zd*ip^^yBVH7A+ys#^S%?mp-ah~nl*cvt!3C<#<8#?NeRC9e6a}K?)+jS(2Mq4oD*!~5q-;f01n4VR)M6Zr<OId2EGxidc?jnaHY(J?=@~+afK!onEm=d%ECh`V=wiI?huqpU;^3M7jJ0{C?FU#aRo@J%PcfH4;bYN*^`;|Us^=o3*Gx*FCujq>+*HG^RCx2ELQg=sLXF*DrINNd`F~r|`XN5qT|Fya;BA_HZkcn0%#BXkqe5mK;b9HleX|gWm`@bSFPtLZz*@5?Bw@>4#dTEDy0Q>bqJQM2-$IVq`-(Ektrxh@aA;6mT4fnS+H)PTWuQt5FdNRQqk%({bYeE6WJi%U&f%#--wwE$G<ko%;bKh{eo&hLdX$_nZ7p^i61}Gwn^CC|!M39-g|*U&p^BG%K70*2p#8&_&QXBiT6X-CTDw{*9-|$+M=H<;=<4&ug}KjEs#+$ZsUWu<NE>;KDMEf=buaYc2MB^W8pDP7nOv~-9sC0sX53e^fVHOVwG=~<McMq42qn7CugUfra#%X+7JzTyS*%HmQv~O%+(kv*4p0!lBW7K<gpAmYIL|A0%fj8D${{ju!t=RWusQ^R5%8|SQ{c*6=lFJ4ja*WwNAYgmZFpxaKUXDsF6D4sZo*~TykZav36~Bk4FCW`Q^EX2Ok>-1O>bQ9pF<gTHm%hRo@??IVUiJ{)WZph;?{b?KUgzZ#-AW@*f&IVr*KlI8$O00weGnZf)|QfD%dJ%k>x{0^Fle`=Se0nxqlF3l4n2Oc>!wgqM-4cNVkvES;0V*r1=+mKswpq0)B~oFg-o+)RPcBnN}h}?}ic*Ek>c8!m>Hgl`EUh(<FM1N6W5WFO}K1#ij8b)iz^L4#!&9;0H6^v+EvWOA*B_?=nOU<{V2bY#xGTGB1_4FK}Ir)iX()N5gXNnOLwNI7!jwZ91w`r0(dpE?Pm_npqDU9swSZR1|}?IS24}fvQy8-Lk5n#iA7Q7Vn`9SC6^<QdptG%G2J%B5C*T_K4)i?kHpK5UR}OD5Zy;%pK&q$tk?_b=&?$%VUh9$dtQc{Z!B1k%#BCv<+4}#BR5^kgf8(ea+GQJWD7g72z8`z+#SDpgJDA)8`aQ>EW5&8s*m4Yotl@MVDV_jjTJ^xZl3zj`27OFs!(+@Qec2C0}xgX0y1Qd#Bs<C-+ii?dXI-G+Wwq8L8eyemkjOWaK`@2lcQsGjvoJcnskzhKki6;$(Ctfpnr&*U1vz$kq9&llFS6M8}Jr@(8D%O#DVbwCmsJjBb}39JM0BH#6?W`ihftfC!xY^$NaSOo&saA?6)bn?-0uK@!+}(u<#ZDDt`uDCwbf#RzqNWcDW@P6U(^2EA18P4zW5;Y^rt-s57kG2hM616fna0zfa0YF!_Pu{iOF0jAiGVdjowqr{F@yftP|C(`NBVTLk}j|WHEkM)EMr&$O0>EX%lbk2(a#Ec%v<u-7(Qat5@fJ}8OWoF+;a3#Y_&o4tbiXsKN1c5P%AoVXlH`vtdp@yfQCv&<&AOA21gf(U5Db#rfX*^tUiv<a}!K?Pjh15(um?++a{3Zxm?=~sQh<bx^SNYhU1$kEqZ>8gW{8LP6oF@?PW8(RT-SU7?Wp*Ht9Hi|q+xYn#VR{5T{-9uM=o%0)=SObBAhU8}jZ)>+ekggwreHhEl!^Cm?~LMG+?$mYU>{}fwlv1;eNadUk4zthw}v7cnt+%`w}`&e(+u?DPT>hgc&82us%5=aG>h4<tK)4!;BH*?gfevLqmy+NDCvrA)udg#0(!zHq<l>*?y=&!u(z=3D=_S-D)n~g7(10{L#EaNvA5EJjkpnza+Eg3%4_0m0Un{47mU(Lidcy!Bsb+UYLoF7Eha^~TsRFvghYQG*12(*xQ(ol=Q`;QY(=C7CWpsK0+bHLDTL}ml!fz`W9a-b7yP0ln?W>E)2P$mWPeivTwELecgWy$MSNKu10;_aX#h%cOt~*Qq|gCb-P_9dzuKR&cJ9`WIK&gcW@gD9wr;>_s)aTBWh@3wsb25gKfeZ^&nlm&>4D|v!*qQpI?;&*?p~MRk6+ug$311<et;oqq9<yN2+Ax-4Z@)-FV<lQyHvI>NH`K`?k#)|BMXO?rPcO6`fFe;0!KD(!GVC0RQLYU><zU3A6@K?8L)*JSe_KDB@}63`{1_Zd=V*z>zy}BWExUh@S&n}K<Pz`A=?$+mwo#31I2qFAS~}C!<{e>ub`P3Hla{REz4s*jBg}5AWCr}Ac$<YYZwM3cmlj8%fJR7>0=v^flz$otz`pn+pY>+RdutBAwqsulX~ge6Ogny)Q|DCY>Y_7Ze1k~nw)jv&}iAemU0GJ5SA>lKO@^}mDAvwwT(3Rf{7$)8Ti50IH$?x<FSp!#OkIbLMk_mq2r!7W*Pl-@=0VJ^YBueF^fBNwD@G#^JKgg3`QO}5~=-~nc{)p+FEHVWI7kM6~o3dKG&e@FJ*<?s&}W_XIWH0!(G<<fa+J_w-^MrKtd{Ks`GXU`9)QkL<#6yf_GMpskKlNN7UUblY_ugRJIPOU=+vM;lb$XiP~c;Iw}$^TTl&J%V%(*&|rCZGZ%pPK_<P&dcv@miG#(Rx@7@RC04T*AQ_9$9}}BVAGV9;nnFKK1-amN5ezTkxK^;4%lODDJ>>hN>ZIw-zZX81AL~KM8M~D>!5D94g}!x5s^ZpA^`OQelZ31xvLDP^Wol?TO1xD_lNOPTWkg&-KLF!?;-xDd-tv25ya$O-?-c(_!6Z4TlpxY=f9FGW$^!sOWnSHjHPY|w&s431?%v$&8gPIggX051pF&Q=FtbZx6Oz`vq^(gY1<5S;atnw{GT;7>*-4YlcI0wFTtK%=h286}JAFOxhR*oM8j5!_<N-#^;j6kDkb9gn1YbH=4(>yG8KX&qbi@U#`i&T%F6P`2$`R6Mto!zoYhpuaxd;msfOPLQv;xMKraMD;xMBMzIXag#)F@Wn$Zop%feIs`qJ9f{))?^wj};{x3p1RK3QX&3i1xpv2AEZ9zS^ODNmqHO1&L@W{isQKE)F=;tOBTbz6rMSRI3N+uK<x{VI_ps)gob_)th8-0NOg_+#z<ElL%8GU;Pg@)K<?Fxgf@cxz*=)BVd;G)5R|<C871kj6J>YDDCAV3jX!#6b8x`234`z$;<c{oTh(8w%V`B*2M6-#tgi6C(uC+b_;H!Q>O+XdF}m++G7U?uICo0C>U6tz8pP+szj@c?sEqQ@f2Blk`fwU$APne#@D`2JG+hiuE38XF0w9w+8X%LEAXsn|7j&oV6l*yaNff}S(JaZJ}kY}4e6I_`VuAf+hv3T7+`l#k<>qxAc6uxTDBF~=rO?z9VxhHLGsWD(y%&sMf$ed5Z@MKEf2G5Y4!M51t-GH8H&GH^{47Ifm3x8#r|!LWer(U*T@CEhV3N!83JX#B4g-yhj*<M9o_h{`UM<7Lxc_cb_BQ~VTHp8S~1*&s%OmK{$h%htoQu{JJ8$;j&uY|aVt#_%05#F+eZWSIhhx~Q1*qujBVZt20;-c`I<uDYll#vYLIvay|OyIA4Am)K0k0RKXztz^2=rAi<D<wy`Wm8tk_u#`Z3OXacesFGxSVjzp;W{KsH{B8*4Q0sYwOBS3$u!o34T$e;eO=I$)Dn-0i$@vl>|ff+4J2-R)@o13+JKzpusc#^m!-r=L9&`!t;^aMV!Y-o}pu#@5-8=Gar&!SNaxy%>4?A%3LH=NuF5aB_?h!J^02i*uo<F(LS?mKij;KQ_HLU?ZjzPpweq^~h_Ngh7%QKc+}qOWHy4>E@1zCtfyMX#clSe}gDLHIa5_hLfLyM5v;TY^Py^KLzU>WUhySX)`r9?hM0lu?5)(HJ8wjvTpAVA$%WN{$=V^2M?iF5mVig=p;OA+RC#=(4*g}Id2R7PpSUj*7ygGeb=>NwDv<o;4&4EQ;iql-Ar^~g;6Rs)^^AQPZObW3L{^gu?|MetW!mar^oIRs7+&F&cj{_6IP+Bxt|(kuRi!vDk!-wE3xN2#m7hDh>%2~#hzYZ9c+p|FKT@#6-?5H`rBr$iHNq)EYazixF?ONBd=iz-SRgRN6Oe5Xk!2zE-k(if%aJn!u#beDvqMe(A$f+VD7x2tBnXOAV6QSn1z`VtwwzKd!q-~%b6P%7oj~rG0ymay;rrRMgtg7c%MT37zir~hnS17kCLaN>|4#%^=J<Vo`5~;cOgC_5C^__4~sI_j{eM_9D!{qzN05y+}fkK8;k#ACh}u(rmjZo7$NKc>zu3cA_>flipgPJKT~GFw`L8&%HR9{-V&*FW1zn6Fu;6<eN;&B-9^%*y3R7k#6N?DfmzjXF2hy7o~v}k_$q|qsz&3)9{3L72mSa`P%pndJ5S|l*pK9R|4Cs<*KF)69$NJB3|Br%NiVnlpJJ%VJP?Y4{FH8+HZDjl3e$nvQ=2-~RNMGZZE;=n799sC<k`i#3pnqMdqMlUH_&e+O1bej?#R_)XVR7I>rCv(!XrMVzlL7s*QO)|qZIQ|L+WRuHOD(M0ZD5udA~@clHoQY0LxW=sEz`}uVDz^>jZN3;E=dYG0x0vQe(>@&(d$yaft$2-4G0el!vGDbinZ)<^tX1LDE$v?xAN!f1D9U<uQ&<J)S*-0xtmxg1Sx)#J(>LzlyTb``3o(u!e=!z{>8gQ|^OydttvXLWJsg7KjE8rrAhoc#Kl4j0jPDQHyz&z|+yYK|oQ_Dh`DV#z6@2+?XxOVf7xSF&djp2VP>D;|+Ubb^!Kyk2~1q3?vR2m}V!=x@ty@fP(OLvpDU7%Yxm7QUFp?N<(uy$|yFR;BtZlUK#kzzhs(IR@l-ignV7wTC8C#oT{gzf60{P%m!%H)V;ZJ0HUoESgrg<nf=I;LDM7n?vl+lLdSJGk7fG<l`QF3;Sx*sldlpYuIa0gH*PUdALGpFO>FV!K?5y#u7U`WXv|3wFfX^u%(|z0d|0lg$!{6d9$_3DaF$sQgu+Uhz<RzRls=F&wC(qr=6>OWzPojsQ0UwL$bckZkTo2=7;_wWB2Im*>^rElg+Q?FItsG<dx#4}k3Y)ERV7`D-ERLK#lvENFzMhHB@W`a$O~T-TuQnM@Y40+6-&yKYn(h?o^-mvr6D;twC%pM74>JaUINw1<oSlD_KBP{p2d?H<+p%=K^31xq@(_3P{f$~{K8xyvi+Efz#6&Qyye3b##tss%48s=b-TsW_KbCk$voA6{}{j&E?9-*s#)#^tpa&3`^X8W_xEMmNRDSPrmw)4G;&OMT~r4sLVA`y8#2K}Aa#ubld_WGi$##Ne1b8#B>pZ@fur>shj(sWl!4cUfRzDnzeN@PD=n1O`h<+n*Y!<wIFsEpCE8W!H@F!25Vh^^6&y&T!%R`6`{p=@jr+5o8b7;4=c{9TXpa%G{Q&0<XMQ`bZR*owwqWrJbPu78MXD209StooL0ej-B7crkWAJ1Ok&^sj?l4o8=m3Szwn-QbRh;75cH#nMtTi;6><-BeoXw$(ZFV_I(uD(EE^DeJ;ds7u@ZIkh5}|9<9iFl7o&Xq5m?RoA1IGS*oM-)gp5)aTyh+q4uF%j&*NwFc5j#Hzv0LHc)?4AYWGhs?6-0DZ`318}^!bepn|a+-R)@&ii*t}V4~_3A%cyF^z%TOgHTedo*?XjZhba-Zu~RJ;BJlDrM&(Fu9Dn)8i_jPs{6S{)S~hp{IV4TfUY?23JrZ0juB7z5sh_TmCC61C`T`2PXCV`PYZJfA!{lZi-9Fb>qti8CbHfrQlkux*glSbF=J+Ocy4HLdoJ1ayETn2s%;UyMBt7?k8q_LHpd#`ni-CMF8Ti<1LO&?;o=oh^+AUxSC9VqdRxk~Gju`$QG_BKUki<7lGy81_RckN~D1=5wx?ov`9F+C_SO&aA6j`YTo<2bMYE(Xe|CGXamj}KTIMVTgP_-$!-18fygE9uf-YR%tc*fkqvP3~?;*K=@jC)^*&^Olho=!Qo(#S%nY9mlct+RlEqC%I<k`q)6bzES)#26fk;}}jv*;%gO`wP#cuA#*9ZA^2eyJd2>4|SDy1-Dl_mHA=@Xc^mOE-EzHTdA*$8LXwEXyWA>l?jS&gczz^SjBv&I>Oi$ZWy$J`g{=%g*U;DSlNL~0F4f06<KAi@!F))d*KGGL(G$!(&bJfs^0?hKX`Tv<gU17(qev_qw&8-P!<H4h+h%lU5|_51TC(1ESv!vOT{QC0J9{^0U&Nc?;K6UIit<kyP%v6VJ=81Q%W)=8R?Go=sT*a0;*X7R02r?NCNu^JxKqF{6SWo6xE2BXeHtsLeHG?R)~kTsDZAatV|oDWLo7=$Y*Q0etFBJmONsMX>2JA_h4sAgb}1#Po_RktGJH6n#F8)?46>49&*<cy;Llhay4gE&rr%lBt_x|iR3wuEcyzmn-+u%shWQ>DQMO2H~FJVJ*ad?n)%R$GPayzxgIAZ5m$SfJo8M|Es;iNN-rN4VHFbcr_IZ+m8lf!tQ<N77m(M?lK8H~>11fwp5{gfk;TPvIkSlsqI9jzx1Y?xv7xCANv;4XXdaV{9Hl?|L}Y!Xl}$~3=o@>s97n3SU&-Y_BV??>Go%N@#~bm?u&a+$4aFxp((<lb^WS^b$ibcDijkOvM{eL>%EL1@i8XbmQ%_McEtw@e<I!|hi$bVj)|4u%_KhSn&gOXXmFv(5R8t~Yk2d3?{V<X=YUNdxAu@HjtgU0hH@O@NXfWE3a_O|s^6rp|PI)!MRkUdzj2ew<)EUnRQX<Ezs8yGdJa`hUiXSYZ0Se4!W~5#CFvAB?xqO;8-R7|FArsdts=^<;B(+1FHmHUqXv%U>Vir3{$9m;^&-&GFqUv7UOv-q9t8uMHojmAZPyhpVkn_cGNma|pcTWEjBGp7&S)_>9YBs#d)GysgO7_ZYf>S^O44aeTgO8Mzfkj%Tknb3?qY}N*GCSiFN_=eZG#8abi+M;HI<k+^k=`#7s_{h0e{V(NlUWrfOJCf?RHW?QB{H@y8B+Z;ri;)lb*^boWXLXDk%?j9TH8aUGpRi0$r}`s5VK^eJeGm6zpa>(==E$o;^Dh?>}erO9rELNN&_uqcW5((xYSnWFCr=3Bnq!Qotsqg;;G8QGSUpfckSMh*_3MvX-N2*B1qWI&f)a4uKr7q(CcLv`C!W|#4JwxE8{J=5<l36d8a;9)6BSK6YV+`%S5YsXs1kdNNV2{-zwEId(dHA?<}-P)Toq8vXpe^+uy@;Xvoto6QY0KQq<FO@qMx*jFE{LT$ve1(P^i~-{QP0O5L(Y){i4?h)*QR)mOz$UrOXdB3f|wqTy-bH71cp?ntR-zA@i!jkULF?sx^2Gk5B`P|t-QgeoO7OW55h)050PmZSHj+xE#ED4fiUlZdu$L}r+bNZguCYFpf2(zRxih3L!V#F3@xq>4r1QZ|DKxviK|!H)aC1zoC46mDktmKOAAZY5&Mkd}d!Q<=DYb*jqC*d%-Y$7B@5p;AqWH0!(~@+M^LUMfYKGYD};il3Pg;)LO88E2`RV%yh=D5tAtxt`A?UfV-6y<ucXBQ$*-^{qm5g{+S8S`<2!^O@C!SR#{z^qlZ8s8#j8P7AJ9hEcuN_?#F&w7W&F6wP0<ebdlPc|wlF#HDiKDd_W^jKV-ysXPq7L{x3<L-Qyv@dy#Cqz^Vq#L_hsnUSBZC1gxP=_otmN^(x(g~@e47>5W#6tYJfCGI)=2)itiBw}nQ#o|oU&%}u1);o7lgog;#x<a^eJOU@ISSw1eAxBCRlsRKY1P6L0k<2fPoSD`0CZCq2nDZl|dTZPn6M0BNV^@Z$B1tyH?PsW`Jt95T>g)3QNva;FbRzkC8qwIMnHMFIdun2ITo`K8=rT=SGYySNG`>{KVs`5tn(0+EBV&q+Or{)mmFnfm6C6sMovW-{c}%1yTGV86bW@g0=^nRcgnTIqS&X=^DW<K?XUM8jFJGyMN+eCm^T?#M?2bWIp3FTNp=HP#nUFdkD#fLeX|>&uSVl38D%WF}VT-0@?>s71nx~`rv?LsRrt+H0WBiQR!#d_cqfze1I@57NA)7(d>ZS9mOVqCGGe^u<EF%$BC!Ucid(@d?!%s&~{yNo^Pqs&jBkMEzXWZBo;mms0Hk%z%ocpRP&F2J#!EsKE2!lkgc{i*duMwhaRYF-eRiUA(!zpT<dY4nbP19kWmaII7)%1`?IZDJkW%bd(sIK#gd{Aqq49yTJBJ!fS@|m!ojVO2nr}iOID>5178yZ%p%A?0ZmuF%|ob;uK$8ovL1Bsa7_F@o;^fF~3?R@F75f>>^#SqeTv!23Lrp+s&U-guHvhppNIvJNf60J(Y^+dsOj0hV=H>cJ)^=tj&-IKp5w>*+5s`!)yr6Sun!p-PG^2g~~g_KNXE**!+lh$mzMfl4^akXtP_MIbSf>VqIn<ijcxxN^`ZkgLRX+~;Ak%*?Vh&btrDpf=hDeB4<c1-FbcYUU)J{ysH+OE+mDl{`GjzTYvA0U^s7cH#c40+~ri^ycGT&9K87GxGk5~6K0#d&0tgfkbXg%Nlm!uX{qiDyuu|7St2fkOd8X%V=?1|IDuqC*lZ6ce)#Xyf6;R{QS5<32=#hfugs6e@=g4n1%rTtEO0IN*Q-3S1z#U<0j0hz(3Q{2Gu38z7(ngfKzDFhc}1ut2~ALcoIv4p0CD2@?(zEMTy~s=h#BqUrdH2Z>%*!T{(BG;ny(3~Ye{2t>3(P~boZ5`5Cy8)pq1=ztpYDH*Z|hl>Rm#Dp;n4nGMMEci@5k+5*V1r!!82mk~wkU*iqjS>9#c+^J+9#lSv@PUJ)f(aiG4<SK<gqH$1OrW5_2g(HrTQ>l~1Ol)J6guDl0|_ILz=1+ZkidZf1aLSUDiA<}3l%C1&7;L^ER(iEVyloB3k(1-TucRuP!Xa)E>J*Y&BG?RK*0is4lJO-1&0n4GC)BFR)N9>ASh&@q(DIj0s{%Lpul<;Aha7OkP8<G1<MDz!0--dDa;`Yt6;*R0^Sw|p&_W?a1e(E6evg>ssLd^1P>-iu&}`d2%|s(5f&172QXm+3{U_eYC!_i1mv)TDS?FzYzkrda36YpJsjYm0Sh#s0S#oZ!wwS^AjAM9$Up)Q4im&H!2t%#oMK93Km!c0Ai)P2Q~(1COke>8Xk{=|fx=)Y@CjG~8ce8#!#+U6K{^OQ4fKhH4m!xd@Bj-AQ<tUg;5<qyOqT9v*c!g9zGQ8Xn4=)GF)}K@YMi~fMN*zulr_yN<9CLBqv}64-R7$1t2Mr6yH0b*7d_*tl7G)MO?RTp=$fKToE_3|Q^`aYm%c&oOlum{Z^T$d_>YD4U?}NDKK@vqVbEz+;inH*eB5_aj}$Fc#1k@#H-V~V=2bsNRJ8r&s!~NPCo*HF<s)NEVlKv68D&XpMxxy)WzLku`PKQ?Q*rzv->B{nOA~I_)fE=5Gjk2yki3<tPl-r>|0KUuRZj9%4A+pcNYPr3+SEv~60cei!-OnsYve>Esclkk80e~#PpzjG<Ciuh!+Gn|DGJewB)HB_<u$sQnomhxERV$SRQCPC7Dhc}#?(*MlE$c{P7RB<fdZ3M0Spv}2?B9pqUTAaP~8JW;YSr87>JD{V{kYKmI8SQVo-`_43Gc-U;qF>-RuUKo8q$*K+ZELXyq8#PP|)UVg1xJPP*(!g6P@+u4#TKw6lUYgTAb$!i$kJyV($c&q>$l+&NXWgnzwN^lgh??BD{usA@isLX7x1UOU7DXk1Y_oh1)lbE?twn#czH5n+_aTnlpq;eHiX#&k|}&YYBTNf$9EV*hFGFl4HqE2r}!6Do>2;y)pe&Lmwiv3oK?JQjndY@Xp`6~Q|!?H;jCs$!TF{}rh?l)OLGpyX=&g=J0w&Tl+nTN-l6;iL`qJ5Z(mdCqEs#)RRAA)3=SDfJWi4z!_tV;dr66c|&iX{dVb&V<RZTvA=8Fm^EYl(Fe~x{Zg;+;~lRlN<tU+=l?6J6tB1<Dm-ikU@aWDzO6G_|LO1wrUI0X=SR5E-^sKo!&-|nwMhzum~4O9sMT8BZWA}B48$OUyDUsLxfkZ9JgTyoHDO0@IK%<12FWW_$n_xgAOuGO$15ekGcR8;3gtauDAW$u7n|-IB(qgv*p?3a{q>c@d^%^3=9IJmAOgnFR`NlJ`yYaJ*Q|nUe9?<z5ksXQT88Yn}tGUHUfFQnz^ix`Z|CFsf<c!Gg0_WFg?%}fr^|W$8=@*BFa~hcT>5c*&-tz^;-&c3L6p)uzA$q8td;CQt&WdTw=uY2m}XX0yAooOVv<SQvU4z^+}nHigqn0w-Y3yDDxCVt%<PKPR&gsG-Sw@IvQ9JPzobwA@yGYNFyNU!VSBtAnlPsJP;EiNQHSSCUb@t#C>5op>_H|G!^h61{H(3wYRHYX4tpTmMH7+;>Z6ndJ-VoA*q~W$<n}D0ZZ!hf}?a#=X6g0BWLI{I-s@Da5j9l#$;>r$t{CgWi}Fz4$VigT8IZX35Ez~H`?ZnBv%{6gn#pc7KFRMeg<FnTWs;XbdocqaMqA<VLtAd_eC2UC4ZS}mg&VG;9Wa-{U16MKC!nEM6IEOe*?7Qak}gSV&wv7=?_ECjYs)G1(8GdEdVJ%j<J>;;i*}*6$Z@d3Gd0jscx#^WC^j60vYLDsv3Rj`0W^{W#|sL&cPaA+K<KIwJ3Ou$q)_;HU&?Q831w|C8N73vlN!$h9BM-ZLC;M_8A4k1VQ<rRLY^MP^dJyF-5uYwN2swaGE(q2Tz;jf=B#_L8OC}@e<h;j-0joX677;zFUlv75cTA+cZKsuU@jK)*Ah|JTUMSVHM*gKO8<#nRf_gS(+$8==%BiYNs;o^t8f58WgC=#JGTRY(<uoLxYy#%C3Kp9oGqm(>KUK8ujE~e+cSHsdr@^^EVSoE?|GIRw?(qMce7YMIq%<fJZMHl29Or^am)p3Ol(hJ53lB=pX=-8>(I@aRN9q7G`WNW$DVaopuA%#4NXMjkU@4n{$|`DGXLNXv1#sS#mW*w5RRm20)vL0op_0=J{E<c%WKagVvR=thx0JlV<xjJWX)?oQ=X^Qif(0kB=->ETP-%6HOrI%`6v@!7<1O>SVfztEi=c#vEp%Df6S0#U$;v|5ski++@?G@ru0I$->v#uDajx5X#9my6vQ9t=;GO*{>ft;o%~=s(-MWiAluPK(YP21*U;o{x77%2Va&g4;+p;M;|+2BjBL4Vgv+|v;;<cgq5NnvA)kA3M>%sMpnpjl;jE5(C_!a2|0SP30!sNgD^Jp;iVGsKDZ6ed2S+bxu7gY_c_UgXSp(1r;8gSlm(n*ks!Z4Wb93GyI;J3L9x$L)l+ke2mrIk?#`4Kp2C+3w`ePd->#0qtX*0b=_)JF3{x`ZW2{kW1-+<H^b!vRCd;xe2gYrVJW%VynCXIkm^iMG+fMtcc(!7#Bv9m#sZfy&gwiOa7{4cPs$@e<&GmPUk3gHFLDcKvcKeW$C7Jxzz$H;f@@#=;I3S%2wW?yH!e>&;^JScp)YD~w>BMqr7`0hg_vX0h+8yGPIgn&R-YsFjKG!SQ(Xa776B}wq-iTovJ&D##alr(?OnKg3_mS+43oExJR77RWfZVxrD8V0AzVt;V0w9y}LFuF$i_Cj}O}sBQsP|phl(i&Mz$L&_1L<bL&D2#60>+W&LIoVAiZUx+nO+XyC`KR@O~=ZP<6Q!ArJskn`^^BLOb9l5bb`Du5R_?`+sttl*Bch~eF(uz+1qYV_eX8n&Ujk_wp@+L2CWZ^h{WL1z>|UA467(AEkdV?O4KvHKC?BSln=E)7S28xC1e$Ulj#XJ3{clf96e0kz$!Vkh;Tk9r}=!YF2=vs0f?4*<JWc9WJGT#cIP^96GHQpS*-P_=kpQ_OzN*xmC%nFL`?_DeQ$}A54v9J*xIBf5|^sVJ?0SQX?jl8YzKC-{i?_^N99uw8rQ|1Phyqj*Kn#azt+=t$Bi%~RU~-v=!pc%_>|3i-@~F9y9y#Gh7epTv^3M9qRTb|njl-}x7f_T$uBWy>W{d|TpXlon&4N_Rt~8{#)+9r>w|3@PY8pgX}CbyqwAgvk7_5afr<p?;qFT5HaS|RFGES8E2WnH%it-wuOdl5Qprh7(A76!;Nc#uuFQ<sBLn*aDKKt}0A~`J)SA8v6T9K&j6!C2Ns|hgyB}A4=L%4QJcQ+YNUdD<Os%u0ganx#W3HIw0T2fZ(VLn+02s+rOJUriI$bWqZ%((bfgU9@8-hx~ETw8?=-kR#JPdd(W_qoO_9F|4$OZVornWZrTb5XIVcH-s_Cx-NIL|vF4=srQN>k$Ac+a<=Ud9v??wP;F|IVO4)2CcD4_j}$iC4YlhA@PmPDTeL0K8pZ0ztVmD!>?d)G<aj5<|(Hf8B0|jQz!&;_%NqWc&nctQH#j8h_6}Ky&Ve&Y5ZBcLZ#}uE>|B@59n$PR+j6xG>X=3#_M+ME4y7o2LDYxye>s-x&+=#M#2?cU%=vv|!WP-SnCfRN1q^JglcMEpDXQ{SsqQQ6*5HqY)03n%O>_>^DTb%l>x*x3|gj(fk29azp%pa1eB&oxeE(Nb(5(!!8REpabAaRv&IQQW(9jlfS7Tho#y6hH(}+fNhLXrH1T_r)K4E0U68(UAPwp+H<s&Ip0m%p+b#9cA`qDss@^A1CnG@vP%ehjCf5>9!lAtJ7faMbaXtd`)xc^HvQb<)tkC}u4YC7SGJ7JGPlwH<eX1uBGSjziaa2%Km`|K6|^I)RTkFLWU;Z_&#9YbD@I|71dcCj0}xC)$2#b5*bQV8aCT!u;Q<0Y;1_!m+p_~sREz+u5Z|*^M=xnsDnHGXHVtOk{S6UnFh-j=NkN*jdWYk~I<{lrUjdTSpx!En(D4YtPL9~9LjzhGx7rjwOHRex@uzr?T~$}izS`vV_PtS5I$@14LRF;t;!TSixi-D=UF1IVL{aHujOitC(TqIcZ5~)H;`?7v9rnAZhe;6}*6J{8!rMRv4sBSWT5OV{T1aH~p@`Kq(HQm*NcXY_X7SPvCobUNp-nfF*8mBfQakLY9@(psrlFlQ%xgXD-)z&Ii_V>eIAgq?ax#Z(RGUnNYMivSikACXv(hvh@{or^t9oCl4UsX53lEjzs1ltkZXYQeB2UkU97wzCSsWRz<>63_f*j(RRK$*TmeGA0+7M=83dJQ)CET)1AX07r-9)ivaEinb=)zPIo2u>$<=7~uifpvfpBvf70_kSc(g}^9u+3!ltUz&O3<RgKMv!C)!{ZB|g)@$2kH+a}601WfW^Dj0BNHg|JpFBp;Bxm%8*tSc5JCc~mx*)1$7hmy9waRym;P?N1ed2JaX`hKzjvz55R3e@U4jk-<u-aaX$tmdnzHMm2ZJvIpH|e?qzoi=WHjVQ9fu9`n(GqjyOp#g5E^U=gyl5p%ed4%*xyd?7IP=l;(oZvyfdIxGuRijFWBfbPajnY-2@Q5l4!CdZn9w_8*N0m0HPV2M<%S6kL)W8nke6BSb&vh&O%7;z8MkkR!|w-GXp?sFpA1J(7do<t9<u(-*8_-9vTZ9%OHQPd?nd>qUD2U7gb1H-z6i=1Lrk^30nH~Sbm4dG_{H4;3TBW8iS=YE>z9z{;TeG#Hcm5y0<~0$4kk`lqkcJe69!(m|;LND`#@t>gW~UU5FxwqncC=g}}E)C-b=R+r}p3GJP4=V>FTvd8I8<R+-HP>f_fT**6v+?SN!270Q#n`pmrqgjsIeQ|){z)RjLr@dzs`&2VF{N+IPvs?MYSjVLkz1YRcT3m6F2;klB2TZy=QL<xFxc`OszF0}}IT(rltaiKX9RbZRnwY5-I8=c(TPt&f9>WNU}(=3YEn~2L=fZL2oxN<yYS_UN{_M5V@DQD@haXxz%Bal;;js}zV%8f!KJyRe(;7g2UZv`AA10h$JU`VY;Ksp4l&<Q3Hpk`x-`c_^8@%Y)B+Z<xYUAu4pf|0T5;Sj_N7ZEfisNQlPlRLtR8b^e2dpFa7AKWj#EsHd&nJLK03Jb5w!4kJ2;o(wb5F5O;bRdkvLBB5H&I%43JIhwlStghwK7?*9Di|g2O*S4OIKEYB)J7*&<#zr8jR>dk#k3xAhKplWGIf_K27EqbD2+_b6mje*24pp6!Oj8QDxAsMDD<i{F-#)xKU6OVLkH#mTJRnghbZJFls)|i($_Y_vCvc4X);pC{LIpc2iOQ7>p;PPbga1|HvCLKh*Es*sZFD#s4ujh2ML3SY|d9k3ZkVzA1LjqUZ`?bkyOfGr}`RKMc#FNM<#Mx!VjRaHf#Eubk7%kBf2xn9ZB%GEKpJehFN80Rk$n?K$^qQDX}n|INX=xG5O!L*Xb3FZX5EzyCx_?wDqs?5aui={L*BVj<FF6neyqVQF1qLdNX6nzod8*?v;nEXD2?&K?K!m&S$IMoU`;QNo;>Xea+%vUS}l-S7KaAKi|&MRglP<TTipc6@Yv4j{Q)LlDy*2V@wMPWHoxhmoAVAkA_lATGmNS=urf1Tj|NIBenm@t+iTqRgFv*%QcYPL#+b6eMZFSUt?WHDS%j5()Vt$UI~YZU-9%zr|ScZ1n&1E9tBILUFo>_Bq1I_<C|XZwjnc6M^+ruMYt+Lq8%V7%uEY8`Q$;^kW2@gBE9Lw&JEY_eiomo4{U7=pL5?e%`d7OoQzcbIb|!%1pF;7f30&lA}eUlse=La_vpUDn}`3yC0JpqGmW7W+Z(msiJ^w#-T_H$Hus4Ikw)%MFBtwlACmNYKL3yg*I^)oJ3<+D@>4~j;TW8KO7Y=Uq0s2xc|3cpmfAyLFSM|(YDE2xo?_0)<k?>n5*ax(&x)U);rELuAd-$s))a}2>T=;J|Ex^4am@=)Ky0B*7O*8ErC_M}@JtZUI{1p6X3MUFDTUjqCqk#L+yinoy295l(3(}jwd?>vih4g=ZUKxBoSA6)>X3Nzv9#;K9h7NwgFS!ze|_BCrXab$#Q?1cO3hMO&D>mLq&-S)_#8VH`=G1vSpo3#=5JLSRsx`J-LQF>EG&qdK7<#n2n}?4LGQuT7pyO;e<U|h(X3xQI8(bO8g%w)L^L-PFG&n1;z`i{d?ejw!)ZSr;kmyn4&XGW&e#U8fLe#41<=QrG<*tZEjq<m#x+eA7u;<yfC1vt9v(C!=r!}3Q@T2N!rB0(VA~tutl*BrF@O$C??n?nyMMktvo`A|g!&@pYvfKEyyhm7!na9WL(<q2RB$Yc-ZEkU(2qAcDat+otNf+%6;%VTjq|~^yoHXkH}91rTSLEv$>Uhn*kdHY@=JGPE=g${j9mJ-YJwno3I>$aCP@F&ZC&#L$Gus9N{Cm6lJ`aYFu8pmZDgz<$SnjeB}_uSRVEAsPfqlF(SZ7%*cC5=+g2S_c7ae>B!z}gmQ+DizcjWMPrbl7$D$_p$OObnwr~wb(nr~0&2KeWa;{pkIMK^c^9r2>R$JukipM|L(&N#>C5C4Y+X`#Ou!1ip9&EtWqZrt8{S{(EPL3VI7pu~!4E#K{6oaW+><b)JL6}Hic=X=~t`xf}5F}$QokIYA!~tlN`ZdD#7t(m6{-2hCoR9;NtV7RB|JzbW$93{9Lj=|pE~M&(u}gh>eguSrC|%St-%1mJ07>po8`2QPZ>CZ&BIWaztar}SDUBc7Ff`&2_8->+d~i(=1{X@r$QlnadHQN_1VKIUn+Zza7Le#tfU^g3FRLu5w~?$O?^qepDxVhyJn|_KsAr#@u1JjW1*ud?lUTSIzNuV<*0!3o9ZeqC*I-*I5*DK%n|r(%vVJl&DWRh|V`;Q1;C}9Fotu)V96wmN$=IBV|LcJPZlEZ=1AX~qqd`9ND7x9NrzPNPHGbn%)Zc$~u7_U0cM5z>f>G|PN%bKI(U81@k;&Lsqs}=gh=+&KWiNLKEg1flgk25-XBNe~wK^o9Btv<aI{&Jwf>C)y-Gwfoy_FY6*_lCnmS-0)Of&<+l`nJy&`uiNprdJbMLUjHksnI?+J+?>kT2JPfD4^@L+#rhCH#FrqI<-R$v^~SdqR=55Twpr)3E_hZDG>%+ARa7)hoL7A(pvA0wJQ;A<Fk=ea_te=r*e_RAkeOZ0X`r@vaN9L9@ld_4=Cjyu*OeT{Mt>?dzc*eonJs@@Wc`7XE<k%z<~mU-N<NcqikD8-`-O?Y<3<$E8wzMoHoAhrJa{W~twUk=w7HB|Lb;Ejt|nf##u9TeGNCOp<Yc?(n1PR_fVc(qqwujsZj;xl*yp^x?Xol~Ip4Rbt2&W~%s5T1H&$@)GYVK9akj^%nMcxzyRG8Vr&r<0K?90Bt*H0L&k8q1k_%hQn7w2K%mdych%HA}@&tb`O1?yw4!-+Yhqu#wU5Nr#S0cF4DygBra$@J|Vg=o*E&peYy;QSuk~sV^sPcbR0T}MKcUQs^kp``PzH16m6lSTZDAwAv`gUbo-?X6v57+f)~{d7(>nL^CfL`nG^7mpY5s|dnE&X;lLY_nU)T8suUNOEKp$tOgw?;SZ80C(~-Fc+Z2kI7f%wr0Fd_-z$o>Rb*Z+DroW5}TI&oy3;<ZbB#6oYA6|HI(Mo=GZ;t(E#2H0o!3DbSM8E}S9frxqH$zkh#>kHKhJ1uq<)KfzZ-GjXwde64KQ_0JMPIgIu8u9Ngi#_(<H2~>xC)mZ-YQ7OkfwJF8nk;nq;IN^PrFO8zH7Ch&@^Rl34XR|))8&~vE#?7SwQ>HI%-B?*?@O4nCNy{UyO!S{|GRBux%s}nVKIUrsiD|7106llRb-Tfra-=hXa|?ikVokclu<`R<0gx#82T{?eVrzN4w#8RT?{$t}2BbrZT|4h7W9#(t%W@zurE;g}DHH%3K{p`h1$8nj5~U08DV|PYiY#_n0Yay8*DyzZlQ#xeEQ$kwxA*bybri?6f(Nfryd;uTiG*=)w%XCHb9~a&O`m?i@iMD#lzqZK_f^V!RtEMhm8_!mBCP*Z)l;werl7@AXX@gIQGm&?$KAiU)nN%qfmuO6XhcwJ)!PgxhMxAzYdaKN468LEsTpEC~1-htn-h;vdfp8o5@uJFU{P5Vo<C2J*~i9?Oeh@2ItnmeExT>#+k8!!<j?J&>OLbt9;1d~rk_nIJb4@`cmh;SW5LUG2EsEhdUSwk1L{tTrC#a&_niYtI&P_qVLRck8r$=+Kg0WKD5GVA3Wlib=G0-q=I)nXtgro*h#eTrxmTW)6Q4!-C9QR3Y-^Ldh$WC~DtN_e60{@t8Y|+w`7{!x{MfumyD8V!|z^Y7D%$C!`RC&3>yI?+qhGUJPmH4<j`(6n@d0IWN`>oZ}+v5ax1XX<LBGxHXMPqa=iH+F)|#EAgQF7b{xAaj<Fj@6OqIh|_YqJDT>6KMf1&cf_EM+n(IxR7!zq(|MRcN|9u0>gB_z@-!xcTHqnS>P_I{!liq0SUJ!_fW;t=)rUg7{mmPr<>+Pbl?vg#GD+yD<msM=1Y-1)g!3RR_8vOJs&;SSB@MM#%nM<_9vDnL8+%qNvoMU0vyY>}w|^PE1_neS!)RCmD@*h1$$G1=lLq-^oV|9F^B;e#%*e`Xu$`>gAL;c?xmm5}0unIJaSt>EK^W>KhyXUZEC^5K>!HHV7vbNozN^n(uR*Y<0DG6?A4a^{{&Xv9V1Kd2qEOvymkHf`egT-Y#RYcuB9P<J-xjB<g%=!J_jRd)P{3wE3WW8B^=DIOsoPQmdTFsA6^Q1PcRb5zhS%vnF2gHZZAw=MLR#Qdkr~)j%mt!RNS(CqKHcyj1`6?sqN)hBeLGW{7|1@gl}X-IsaZur4J|Uy4lOOEv}F5W9>_%d8f|O~_XGOBG6l=)9z}_nr=kF4(sVp_gT|Xqhepr_PCbO(g?o@`Z|Z~kE{Q%L&4%*J3%Uf}?EpO6^lYb;M&&hBycQbCHV7HJ$QS>y>I^mvT8eew8nrIRxLqPGh!NFQN=0>vPOuk#STI?BQwWFwUM+2B%UZvT{(}VE#!@gB^cT|g7kOvi1Ck@sMOfm=URnAtr-R_R)QFhHJOFG6hB5)j1WVIJ|Fsc_K@|2vxN8s1RtZ(%P{#<#WPTHT!#jyDK{}*YOY|dWY00)U5eZ9uzZ6E3BZ$pJZ>T)Jm9k{%0XJx*R)H${awl{vmf_W&EcEIto!HCAInr~ECFx1<hdgL-&mE%HXrvFQXx4vYqT!3{A=VvYA~<OgK#^gOV1sBFAwuEWjZhj($I0>rHz^HNdNt1kYL{BykZG7d_aNwCIJnI*P}1ePzk;DKe3RqGFPcl^9bVaAgSdY<xZGB;qZi5wGC#Y&s&4L}bi?=ryIpC;{+ifEN?@de5cjx_m8Pk8-iw2pbYbY}#HhwM$@`Gez?0x)f~<UvhT?F$Vxt*5Sk%C}MhPwu2-9F7>#K6@UYu|=F#>L7?$x#(<O5G&ou%ateqM6S0!P|0hNF@0xTLME(W88a&->fxXey0`3TssKyC&&=Is_1B%7z3N9YL5(8C{srrTppR{QdSCH5jg*|K8*t2Zu(vaT*71LewkBC$jn!l$;NU=uEYQkWf-8D|G{pO*dEw(P6ZnL}e5#1gjiooDf~Bnd+)?_OTyHamVfdc5Vk98Lsm)zYV#pHM~>0*tl!KB;FkmI!W(`aW<6Pzp$9k%(HBqpSy;JTq`*iE85b6I_RAcTkHIG6u2Z$lXQENxFexr0|XoC!zd`As1_w>G|7FX5%RXm(up?M)z(h~fBkaa9VfE9A1)zc&>pj=NK+_GMg4;!&Tc<ZZlXG(&{KnceTLCBqR7ewc6ODyCzgLEs>p+KAfX@qByV>o2f>=Wl^!yxNYSC}p^$ka<ArZgm1abmj!R=q6oW6Ny^w8F6ly)b*5_@OsUV2-#-p(<y7RRLu}jcm{8IQzt780U!SwzBHQ)Vko|AjOax%p`VW#ME@_2Mi;_{9P`hshoa^}NW$1<V3L3(jQ`m6(Mql2}TI)|U7Si#U4EsTQlLMT{8V&dGzSVwV#<+dnARN)W&qy-LA5*=*Kd&Xin)QO7<>Awe#dJKoi7m6PHz24s|d7#lDKSbyq;#4JiBx?#EC)or=fW{Grt}>ZLH!~y0tE?{L=fD8oGQY%!C#fR#`UDz;6I;#~omP`URBiN5<IE`9B;14e?o4K=@gdC+92kE%0KHPw#kAXW2R%U;D@1Z-0+M3BV)VZ%|C9Ii0q7ZM=P`7{8E~wDJ=|X%fN0SECk-3GfJGiasBFE|r1eO7gC|J8>)jDkH<bbF)ic#~R2u{>zGR|wY_&5#2+>x0BRX0>AJgL-k9)~%#F_>~e%4!2s602oVD=|&G5Qe+KHgisPgpqbreN*Wa)A0O;Q&jH$#e`Yo1N%86qSFW%<xD_yA*O{6O^g_JJYpq2K#KuBwvH4V9engdMF*lZRSMABha&wl|=~c-69W+JisdkXLv0b*z$KS0@&(`B8?ATEUrdPRHY&)JD}`Ebq@V6&wB`r1Bgppl8JHbUrv!v<&tSGqE1mYJb{ORY-2a6sdGWmteSAoP|&;vQ`rPY=6O{bhEe7Qb)n(iIv&JBs;Oto`KOu+K0+9jhT^4`K#2FOqqN{!dr!1S^t;v&3m`HqX44L+p{u_DU{0~Mzy*|fZz<V*YX^<gIBY<&SYAxa{wha-&xh@HGN(=HT{3MVjpRIOc0S8$X9p~&R<y;C^73?ALh18_Gtdr15LKubFF*+VqpIAF;6pVcTtb+PMpQRDg<d!OvHnS++*tlbf{$0_9bowWxLWl<Z{VXEtKtx)2lr@X=zbrT?>t!kkVE^M?3>FJO!YQio>?yUVEn&XZ|Okzh#5>a%1_1N<3BBXs>J15IlVUcIgReGR@#nZOxB53&;&3PgZ&R|v0DntyYmN#9D)deTjzB=*CG6KhCed32;T1qu00mc-9yc+PQiZ^$QaxJVFUg}Xz+r(HE2qo3hu-4OqiW`=X@})`sMWKgA<rTvH<De2Bo(l0A%|HfKVx^luHDDfwW5o{$Ly+0M5bUq9Aq(ig&=l*E_m#x$d9nl>kUr{+YF+KwhpP2U9vf<d3G3>k=x;$cO|Ph383DRx$%rZupkNgv>&VsdKY)F<{hL$%b?*a2UYnhA90y{8&>!j=J`j6x69W`KQ1JTOEv+CNsT&%61J@mOLh)*mOO{jrAp26Qdr9S991AU>)1bz3<G&*mayM_=)ba1ex+#!pN>BZ10sMBt8QF`XVE_>r<Hs;aR}o;^a_MoCisy1@Jp<Dj;g*A0Wvvbrpmxh@Xoje<bEy_)|}81=eAbOs2p=vYHZAqk;?5??da>!g+(~Mh9DB^US=u^11!+fO|IEXd%!Zm8iL@C1=_m4*?P{=KZ%wdzZchV<F*i;HVTXoMm#L&9KBD$}qzB@mEAF)ei9?1Q_ILG{K58Nwi)mJ0c+%`S~E(K;690r^*@@juNMPE}Z1S>cUeG4Y_wwTOY57kuUJA=m>?^$?rLY?Dov9ieiGW|5{%5zbqQtPuQfzPSoppi{>nCe)GH={QR&C(I{usvy78w?^wbw7Wwe;jItf`-Xqv?0rW3;&Gzb*R6yxuCb|We&+3OyO7dQmJKa@c+EEQ)BIDf~kvDe&<y6r_BYsTAS7VOM&;=5|;4Tg`c_e+Kqi8ak%z7B28%E`%-S%hjCb_6R<+Vuoyb%(CkArSwOz4rqX6^P+TSwj46Vvf*EmVLz8p7)RC%`ErvTikC?H*`+X2^jS)^b7=Q#E?Hscb14`tNCIZ~8(*ipqJ0@;}XKu&`~kgg(m71WZuzQ^{!FYC$PMKW@<jxZh_F6=!yHd&kTfHuMYL0T|gXFAZ=Ie@7RO@v+ivUY*UqVwLTIzW~&10`Qao@ZqQ8OG4m|q7t)CCrPgFPNw$I6NX&#laWVz=21f!+&`2JIA@rc;|Kd+9A)AUO-!E6a+~O(=v)w;kIh?|_D$h>+OI3%Xx79*78ymSxZ}ucsc3(&U;19z1A`n0p9B^EZXIv5rU0ECr72~P1IfqQ+onsJd#BgH_*kQMi%FKSNs^fUoOVXfpQiwi7shvErhuJM6LV$B@EqZg@}Mdsww@Z~6GZ@^cI0ds79>x%%IiScq~gMo+EshP3B-1Myy5I`LCURV-R_BHhHcfFlLIq2rH#eqNT~W8<K*As6e5W2A&<kxyJ%IZS#kuSdKP(U6NXG|tbC9N3L7nco{u$|P3B+mey#Z?hkVGbu+D}K*Ib20H~$ryKzopwS;?LayJg$u$WP^PyXE?mwz}gk6hR*G0>y3=Y^~pl7mIqxGWf`s{eDgx0;gJ)4?VKlE2(OQL2zw+B#5*+0}tAR#Fj=RaHoh72@NyXLWN8U45Px**w%uI1hbqkyT9LkJ-c0VzmXV}IO=i94r`_626_W<ZaFx4JkB04x^n`)CYt_YKqAEtkR)TSk4NJF<RVqB4{fK_SGjblG`d&RY6W8W4^&RX>g<|(FCv()=-{t1&S1nBerAg-&HUHHJ%r8I7(Y0LI!3tk^Ngs6v=`P<{byg=`|j*k?DRJr%mTu{59%at#x(K48dWtIs%%c_?+z2||FGD>!vAXt#J>e=3vBS{H$P-?JBysPAh&>-lD+-txmPs?1Mg~a#C?nzA`DwENjG1p1W};lEBnH;cXy51?!D*##2@*s-YHYGiFXQuA(i9HTG&{uO^+<<z}vZ~gt6*KjD2s4C5jorwbu_`_JcAv49_tK8H1|-SG-3{lZP?)N@O0Irp|A}{}FS*B@M5Lh_s(s6NIn`WJ2qiaS&ObVcJ-l^>fHUjXc~=pl8_gFnucCumd=|MM)=vah~+-n5#HM_mcAr_Q7L{k$W0=oudf!zuZDFg;5-K=6F@W{RJQ!u0bqwE{jZxFlXi+(pn^fW*so|jdW=XGgI)^giD)ZU1T~1!Pb`s!$g3!hce9^+8}(5V2JOgoap=7x3c@>aqrHMqi*vRw9=9@0}_ZLH~@?)LgAWDTE#CAFGFF147{p(8d$K}VW?Yo9P7JFVH&B&D^O;r6rX96`9}#fl4An8fR36=)&8;Zjnw#1z$FRoSF}m=xK1(_d+_bmeS*T*psTjT_mjYZLWu_g5!jG*`d(22Ry6%>Gi@=b+fjNJJx{*?6+hQ5$;%i5R11+R^ixvQB13%i4F1*228wc9Z*m%C=hy4=uMKb{Np*DYaTFzzp3Yy^b3)5Pl#LVg`j7!Ld$ugFpz}*xflf^Oga?V#?{*2vZv+9grE2Q}+LuSwdbeXJ`RM)EWN@+_acJ$TShB!Ej$PfG@IRM5CXVolc0THk$~bQ)=bWBw`^5rqb}E-!aOoHM38R1-NG9uz#z&5|7U;Nz@bK1-+@v!7L%{KTCcA0Ht)FDc$Y%ME(+&-gg&xWv$(7~Ds4{E9T%>o*XmPsWO~pDCS~u6?&5IQ?1#K@1ri}cQ=Yb3qqw)iSQHT4GMO{;bx6^}?thY$ePIOx&6eqj2aS@Xn2_OM+Ju!tG%9qT!T(pRlJB3y=RJ;06Mv0h?^c^1mDkvhZ20>SPR38wut!v-Pk6+9?rV1bH_0%^6n8!>J`?&si&SGYajTN+I*aG-?!YL-(VWB87lCZ5y#DVD`W1_6~z)?ckf5J)lq9}a^q}fx;cc2j%S!X$~R0LukL^PDfAh<)i#3$DOLL#(F*9kU?2TLgt3MB{^JcmRBX(H}YV#Ti94*42FFM-?61Pu_-zT5RF-X9eZrx)Dzb4?^+6+((%;Et38OVtfzrXE!;eU@OTIVIqgMh(O>A=*vSX`=6Z>S+E?;%I(0hBoElJRLl1s#7R6S4EKY1$DGY_EQ@1S$sQ4A|FO8WnuPWOAH8T`IGx9uVGNDR%x?dND4ATf(SwOu12T!hpK9?3m6k9+*&5y7aob5w)}!hUSwtOS~4y3Iqz|c@@-yk9y>ODMUHkGEm|xg0wnG#?M*&h7JTItZS&W0lvX${XKZ}%Yr7TC?f1#{8VZJcp*dX7N2gLs=a>-F&AHCLhzrnBNwra{al%r8O?zLZ6J!f}xK!!UDy~NE0pY1$Z6lEN0}XcMa)e)?K51QkwyRgi)ygugfUXU*p+Dv@U9ZiSwv{FGX7LfHI+q|AMVE0{7AN}6z#+#nD@l!js}j;(L2K%J1O8ZXLTN?!f)m?ju6->kyYXLox$ZiImDE>cH50q++p^GG1w!L8E29pbI3k-w>Z8Z3I9Ny$+`IzH&cGx%@QlW7RE?Zji^J1+I;f`Dctq5YBcR`K0X3*e*o=@0x5FHbv<pHayL+eP%gsiaf<b|2Aj-f)7y@PjHv+X9@HCEsP}mCNgih&34&PkM`#XgY${0DKOks?g<3Cf`^U3!dz9^^s2dO)y@uQCs^^f{R)8*5T;(Sp)*|Q(gNTr0bz15CHG5)iJ@B0@{_!Cmt|Dw!5_xL<2zyWc9JGXop{~vwPJ9PNxv0Z%s9_id!v8^B=&WA1E_4jP&2>nI=J?Hy`2cr1&zx~nvXnOSL+GXVZUerzJlpZCGWE3HV&?)r$=H35AIb9^>e39gh#^HSLMei##;NTGBPuktIV<agA3K5p@kWP1-$w}V9hjaQyS*>MlRY|yp@vt7tRaooJDOcf$Zax*YLL%WiL+JFuoh)I?ufTVAs3YTK=;O`Vyw~xW<zyLg|H~=izum^r-J&c_!_v6z`J6`n)G{7S1IRAKyoraHjWQ<MPB8fYGXu2m4jB9Vm+u`<OmODG(AG2D@1dB!JDoplch~*D|D(%~^fMgEn1R}AU7Oa9`^fhQTQ0>zJHCHx2>;3G-I_u_@$^CYUcMgyLIfJ&QvF^~t3~X85uENYawf@9WC%ZY_k6QbCK~n3;3@w(hZ;J<r}DuGVU+VZe(p&AGsg>#=!?(ae0gDkXpa=A9wHR*5McrY6GVgx4zRLEtq+pWIq1kir>omAN(c@L#9C49ufr}sJVo!noA;kb=+a#QIHNebV<e^g*HpqtA<zingrb@3HhdsDF9GeECTQyeg#`-_JU~I(sR4W#3<h67_?(9ZkO#}HV|ZY03ZhVeg$l?6%}jv{*ziWfd!}8JOtU5ogK64KA;un6bxm8jT&4(XWp}zFk+<44S<}-lZr1b05xl`AC_|ZGFg(FrF3uF0q=>E6^pH#@*QB+7s4M<fO_rkxm7!Q&=zvuW`p^SW7n6$%rnrzUn8H&d;wZJ!$z=U9n6lx`NPE#P_);$yoq_6gErxnkMR=xF77Q7x%8)}45Y0k@XrO_;<pTl&qSC0k;)!d7*`asIRWca1K-G0|b-_TG3@=8)v`6M5UD^e1St|@zmkT@gf~`wyP^&|c3)6)o(pDA~TR=7r!RIVC&Ae$1(1s@vXG3vq0O5A94iHrd4<yhyA*%S%O)bhz9#lm{g>=u=Ecuc|yC$N$t{Yr@PCnN<3P1&T*$)~5?5}L4Ir>3WRFKnfuuv>4l<F)P0J|)9We10ffW}8&*~1y~M(5g_@t?@5j14;0@*UJr&sOJQ9i~=IV{j4t&0)3Rs>!hLAfSs;D@YY7B!OLkHJ-*X5CMVe0V|-Pfkb?~w5tI8AQD*%5ID=StcGP(7!&GBc8XG$aukF)6w1T|@9svfDz4%pypaiGP&H!X08cOki|E(`1jqyf26&KQiV3Kh*ccTeJb(`aL{v9?*O0OS*vLXrWSC_C`i!@hN(~6ZfddZ^c4@Tpx?%mX!!m2QHxiX0_2SR}+(qad1Xw0xe6u}z?;D+C^a=ktqc8~wh2lT^=fkYV<y8(P(Y3)_SB6!u&sZnX>>KeMRVx7j{XPT5gtOH$K{;o!RQXscN{6aPB~_Ke!qjvsvNXEJ6ib^w?=p<A^ZU_uV@mI(d^BwAfgC6;gbi5t!93~+8+B<>+D09X&ONex={-!}y$$7yL|q#G&_(Sv82JNjd?sxLxnGUW^u0H!9r8v|DO*4ER!Jn(FM@C*Zz*+DH3*+~x})~?acfv^OkG;Sw%_~VR1L$WRToQS>D-*1I`lA=++MYmnR-_-&mfFXk+1Eh5@Kg_arb;MI3SFRf9gfWj}4XQxmGLLV1=sg$dgw+$Wg^wU0hVEQmGp*T<B*_+)m6zD(oVmNszD=>|ASe=jI1_S8U;|b@g;fKCVgyx`hR6mqyb1T{NtVaW>sOAGIT|+)_i;Xe3pW!5sWJ{kvt{RLhB4WubT=BU4KpD6lB2hC)*7HhvbhQb)ehhDU~y;ml@soBR2?TBaXrf41PrQrg88WYw#})<c%g;;~o@YC=`XJ{Dd+YQ+TwFGbgmqAHO<reZQ_T$N4b?b+X?85^|DgEH_z_ax|eC)-j|zxEyyre&N3axjgvG|L6({xu0&_!{PMP(T<cn)oH+4lC!jWK5WHx^B9{U@ApXnC*{^hl*6lE9XSubKPvJ>azCxwoJB~X&H)9EEJ|x2!a}{RZU{OS)yWyT^vCnp;9n|c=;Re@;WLzMJA>Xy#&85&p>Ut$(kfM6|;^@MS@@Ts<kby8Y*ms3d{@9uh1k_gCr5&Fpvibg=H<8`VnYYds9vs#R}k4fB4VxQLxFt0t}o}H`6q^sbY;prNYb^7+0mR6XIp~Ftwp7tZra@xzvgiaUvc~u$U`5fdd4;=g=>~4L}*A_#L4;Oq;o~WC#r5Sa3op8@`2lcMa;QZZqYm3OX;N;v3HPMuTiOAC~Vcn*hO~Li&K<0Vf0WX8V}K=xOx*j}9K52n+22B!C10SRjDLvV#MwPoshEd8_sE5`Oz`!$;BH)QfY0??A!aHRy=(v3%VhAqu){=0rfIZ?YYQ4d-m&Qx`=}PJh@CJ{W5T!}mvwp4Xi-352(UqQi%lI-C#6O%h7hrq%}Sb=_0q$dVa+9-rI#oY?M^tgy^Cc<Ggy-NFNxb}Hjuw#^{1Q8SU1k`0d6SmQfzk_sjPd~Mor#~G<a7cNZ4dIaiCWMZgxbk8vwLntvFVWI~{I*g3Y<@W5y=;Nu#DwPVRKG+&ev4H|&A@S(EVep8AA>!N*dW~C43_iA3hQre|!LN_D-Lq;go2kOAE@WqO)ePP%gZ)vdR3el{V-Qb!Eahld#i`Ih3guzN$rh7-uUfFnSsD-Hx-`w%##Oa4K=og$WO%L&k5%DsXfQYZhkWc+n`Bkg<xAx}4_U=X%!fwqp6X0YI1_cLW1(X$lD(#=yWzyPWoYD2(@u4&QsfrKBp1<ilq~c1Z2Q=4gim7Z0i(yV=B*J$$<d_u*O#q9e=v3Ye8ng-nPq+vM-EANp>czrMW$GzJK_zVsi@SKc{&q70@FYMARv&50|I$G9!^3S&cl7Afya|gjfG0&l&CyKG#Jb%!U!Y=7yy9*!2kmQU+qZ&h|`eurhl{^DhZyF!|Xq$V+*j8*C`c7oXsxYx(e@28*&uppm~Vn{ZEnvn*~Lsgz~hWE^D7f`WdW8KtKVI05u5D+oqN0Q)MNjoySL?Xmk#UbV2j#&;fp?CT4?2zLR)1BC%^BXB<dYWR0?p^oLm3)-&=POJSrFDasVCUd#8Rydn|%tM!)4u1l3>_LoQkH&WKL?DyXAtsGYf8fyA_@e{d|E43J)$h+rSh^v2zaPw=4Ei!TPu0nDRr2|xglr^`?K+ZH_hI|d*8l~zRTPp}%6r+nIBYjra(&+N1i%aBz`J{*Mot$wz%oPwjY#I>-@ZHZ05bLKWzPol?4Rf$jbhOE*%qYoQ>SO5JMmWhZa|o#j;)Q^4)B9!)ls`VGKsp3v)hwwt`Lt{N<~dsDTrkh+|M;Cu(?5u@@zar;R3aUWd2X3G(+v9(i>D<n0PO}|IF8O)Q6qT}KV1zn$a|>K4v2T5I4*E#G>9CVVNf5A0fl#U8J7cIO{^fHOZ>XeSC*qa`a5N|Dq5KiP1huN3vsSPPtm_V6?tCK`Je9gn<=+%u-i13j|?sfc(o(8(0T4OD>lc1pb<w3qU1vwu6))*m6;TOE?9z-(&uk7w6G;XhgV6Yj!n5U==5~wEyb2dUPMnby*2yH#9n~D-QM-P<9F$6guV&0+H;%vWJs<Kx{HX%nG+~MbAhUMGL7#S*z_kEPe0|4l>hG3VlEA`Kr>K5q%TZ&<$>QFNi%nh2x(Ai?wL*nafI%sv>VdUX#$YJ13PM%w@O0I!87%8^KzFliuZZ@UR5SuJ1iH?P2t%JiwG0pB7<?#<}{?Q)exOz{&27ZWGt{9ar@(C;P8u|a_A_1cjs3;gQZTcbn%ow1Tgi$I!gGsGiJ%DYhHc%z(7B;G)*=CfH>l+m>Wk-(|r`=<8T2yip9jX>)-|RdfD{#mV-OPoXB$UcwzG<7KqXSvFHO3XLt)JF65XH1ApA<gx*8%nj#Fg6@Kr+C9PG$_Um))WC9WrIA^_<)g7Ek5;<h2Gr&U+FS0$p<{g!GGiiS=xw+~hZ-}hFw<)N1Nzlb?Vh}l?+d=m|k{l&wdRR;yQ0E>5Afp0@*|XSr;(#VaGz@)PjLG+uw(y&J)S#!_G(yZ)zz#uNSA2Gfud+>Z<GH4vWvtW8?0^%EoY8{Axvz&>yR-IkIiwY$MY~fTO~&6XRp(r%DpwtZS{&)eiENe`1gD}r;5D9)J3v*U?$F}icPq_Mn;LGneeJ-;Y#S7P_Bg+zj8|GO*xisZXjC4?AS_^e4b-l&Ud~ml*XvsyR50Po)lTU_^tWSIY{=X@Bueez^V3j!6$g=hvyBZMN@HIZV<;Yq13O#unGp1WV3i*j*roz0DlRHP%ugH+6C>lNjhFr2B~qEH-`Md>@HWG_d}$TE6kNdGea7TZmWtood*7-}4~K{#bX={qSsbg)&?3i$1E5ZCSID2Tox*YfjQn~uEgAr@7j!6BJRmRenaBJGjO?`$a||*>F(BT?F8v+!je(quO<!xpg_B7gr_@zY(ltIX9Zx1WST+?R=-9DgFB+ykj(f1KFE>|tG2LZhcP@Q>9`yn!dCr_!SB7@wLMiv2PKz3$8kjecEckouHd&Q!xrk(?(+qzW;zEQxc49#(uiIKBX6z~mu7k#AaCHNEXqoqn$5sa4AqxBjlXv@HH@!Q<6lHgM@moY+sj`HY4m$r34h(Ts`{|NrRUqm74aV)bY)1nFyf7hioln?tJ{@A3319bA_sB8Vk)&~Ka}S6Z`NaQ-`YAGD);+b94h$ZmbNKTC_KcS=vPou@y0~p@jGI;MI;~4>xKJa*iaC74F@j=tbF3Yqqb*h1B!!W)Wl1ESzgNkXFpL?%_B;6cjXuc)QuF-O_zCuNPcIJsYr+4bB;jL*E<+jOnndf#tlt?WJ%kpvikZ%imOj*c(|vDu$&bl`$zzxqG!3%;pStHhpHtUGABJYgIXs+gJ`WvqBld=b-z%1BekV^sENL(r%d@4UnzLD@yEQis`e-eJ?&I<(kg1qf4BQ5~tv&CiT~))A$J8AfVR*h>b{@LnZzitwE~5-r@oM%OzFveZMI$5oF340=jWa)EnuUl>cM52y5}m}sB-0P;yB3=6t8=&X20b3K?|%l)T3cZR1atj6Y<>fTco$|(B!I`6M!86;HjP3~z`I0m!jVRV6{z#VpvzmBN73fsoec;2A}Q35w=|C2qQV&)Tz(8=w^j|PIXpFf_m0OlXBNoRZ2B2i4D|KQwygg)4g#{g4OaYH9{w0WYBDs1RydiL_Selt+)%0J!?Bx!gPQRHp2$y~PPtjNpb!t6;mzR`fEZq)36r(4U9sZRc<vecin`u?%X!AuSF6k&m=%{TgG^_0d9$`Q$B-8$jz7W2*-$e>=o0~K$^_NH4X<%99S98ujL_qZrS9q;0(XHmTPwZVp*|oftRqf*o(xn*Hw&o5s{eYvJ6%cbg7p3((5H~%@Xoh|Z3J4KY2gHEio#hNg#f=;f@+~heh@>JROi?TIlsY=C=m(e=90nGb8T}SN>w3Y5iyfLLjd5{P$i9LWT}%4W5DDGjg86De|-)6e@^aSZUJT0<B89}2?tmk!-(weE<KsoDEWDqG?^qmyEmT4NIY7_4IAYMV3`%rZ!Y0yjnumf;&Yu9d&R(Tm{U|I9q&SHzM&UV8)m;t<nPacCO<(+Xtoj!co(9k4!EcVTUG)e%~;U}x)P!q$>q&d7^61BFo^)!Gm|+jzXTuVa0F1AmxDSY@Iw9CipEYPT{x_6P(yCm_>Dg1Xr{qytCJcj9g9#%D)Oxcjn&AWiUR^_c7WVfP02S3FFG+_LIY)UD4@{?iMg^>K3udVqm_?B)9D>1$}s51Kg9iF+r>D%lJ&r|v(}zbkc7SDcTt`SEo$|oVvHIP`QB3Kf2bWCZoHW?CJaMA6W5W6?C1n{!6Dm?(cQ`RcpsXy-W-`79K2Tm^G+78eB_^$9|w@H)8u|T$pVFx%MSPw$0mtZuZW7l8gN0OlRc91Qye9^otcQT%2uQT|6Vk|LnAn9$nq}E=Q_G;v}v*8ApqhW)M9r2_tii4Hpw#K!pUT-JBHze@wi?x!!UJzTg;ez@&vnur|IzK_?VkY7y`ewFN7ZuD62s*)W#GwZ`;<oEzPM|G(PI|&=6MBR>gw=c~gLN>x*8bR^59oKpg}Et~c!86Fv9pG2{_@0`=W22;eE((yHkwyUVgGmirF1sdI!H?sV$}Z%w&a(Wzs{w~5-V-CA%<vIyf(oWmXKq?7t{T48*y&Z;CRvB++?JT58acAD^T)2QC6Ybb-$sC2z$n|>>mSMnr*!pI}ky6}V#?g((in!BryRZ%2tt1H#eX4(^<AX_Uq%p(Rx@3$C>yxJ$bOa_i9Xl-V)fvDwF+n|#0eAL&WN^aF?Ih+M}ndy?|7%}3~$8FII>^-c3_q3DMGKwzzI<wT4XEdAq>TR;+av&M|xA*TyuiG!tJz@yd`6r?pPz#PjG$pN;7{ag%{{SJw_&T=XhyH*LwGQD2V<&g1urA^PnbIqQ1d@4eKs5>-2=8`6k7BgCBa)_lCuzuUn&}|Dz?O6j2~opL%%{L#*DNzLh$FBVtXa7IV(c_Nq~6y3R4TsuC}g;feDBE9r2YioVZ?eghuRB<w@WzgmraVaX*{CnAr{19v?0b+wBi2JB=o>qGgb7AZJ=Mq@~{2<<INh<B_Jan_5hhp?pQ>>awR5LfF0P9B3IUnc<T>t>g|4^9aIxv3w=l#@flY|0g2ai+qa(N5RzSNJCE6E)SQzu9oz#a!-Ruw93Wb^kSrdpc^~FQLm2*K$ERW|ghp*~Mc=C%ilyD`d0%bvuj!vwYCMUV1+V>(o^rvONA=U{zac0yEJ&4hw@g+UitP>|<|*)OVN+7q7Kup{kg2nZZ;T$c`+pi5W82@%IB-WSXXbxkT}_%`gecHiE?YrEJ@7;$KwF``PRIuI8q$UoJEB{rG14~eV%!oZ<|Dp%gtWZTxrUCfUl=?iXnGRhX-830H_4*kVZ&_tP43hG4*n3$&Ff1QDsBSmbvy`XQ$9N^`vAw(0v4>=76Hu$DXx3<#Lm=?i3%uk-r)=}5V~3?3dpnK6BFz~+KbR3Wvl0~jiYRFGxjJVS0Zw&sE=$}eG|SpnxYo!T(hX25nQ<OoYv5ULY`)RJBS|9e$o<kI|p0$IDm0A`O$fdj`Y^Y0)qKWP8R0eSqqmBgrh%JF!pQxEC~8J|E~G5$#foRF&{gb7dVkxJo2QO>D#30pG|%VU?2B3HR(YL*E)Srb6w)CDPYAT1C&bzAC&t`kQ^-~vec1I--VXQMhPIdRvf9HQC(0c9}xv5g4tI)nn$p^piYN*<84K-GgZFe2{mFqeWHvY0Ec@R3wXU@UY{bm^G9jDpEE~C%11NAymb@0F`8<RT+kqg_}3$voj(SQcHU>pF~$Z%7|s+`t<pqJ^;slDA5Z;XMz9ojK4^dO?JjGfkD{B0u$zw`JmWKbeg=xs;`)rzBb^AgI(o*l`h%jTpZCCr-OLr!BjFuhJGOZiID9B#!H9)7H<I$!)ayZ_Ry66(LH*=N)%rYq;>W2yRwoC|)}@cz&Ojrxnk8c_+<O^h<(&dY5(N#ik4(dOhYVWjtMSx(lB+8lG&Y`Vq^Hud-q(PUZOg8a&Xy!t5Hny%g-e^xg`5lHFd5n(1ns~I1Dvj*`(WUwd8bXZ=F=G7q8Hbb*Ud)<I~c(T7jh3_aNqbJPeY?cU#}M<fvy?7sKirO;(>n@4yuOXr#+BJJhgPD9pS+o9G#;dnPRQZax>B0c#xo>pn1Sf+>n;HZ%y>-9okAj$dcf|ezd#*VvCh+lunS6ISelAxVy!FAA-+1M0U^=kqs@uUji0t(+Nx@Hm}ic6yJH$4=9JSNY#GO+OTdkga@#UGK-mdsj7k{aP=LM<700bs6p0Y`Yw<i67ed-dAs#o!J+U#{l`Nyli2(KFQog;8@mMkG_Ym;J>9JLs795>3OLq6m8n#rqgrCz)~mt!TF9FSu9bPfP!<*@b}Sp9$Y}`$DdtR*I=#8PI5)p{U!e;hryJ6hY=@7-g{<X~+@WF>>iUThlz`}UYk`($qJ_^!EWs5U$D@5zGFefp<*Y^U!=?0PKs^%D%X|WshXzA}rrGe#%t+krY~;0Eeb^hpw_Lv*M&L3MMaiaO%Scf>xoQ8$Xc?(^ktzIWB#Pa`Lp>TPQuT5n_C1XUf6K!~ScBhGNAua0hDxQ8EF#HLT<D7sipY@pD2m{eGcLc~wjpI_{$Z7ng8?@WCAi7D@XK#PFb%0z^r-DhJP*&)prXtL#8)@utINwMGY2lNV4KBJib9C6m$7D?StPz1bc~LNE4%`cUh6(fmIE3+5)n}lE9s(E2@?#HiD+@YdqspDvq=3A-Rim=RR!nlMG)VpQ;7BLtqzzW*i_}!40}+D#+vS(Ka$1^Vm@%p>4;!@q&+cNWan#*ItG(hg%i6DX$AGk%5Mob0RSumjOqT|&V&+;36(?4oCnVHULF%hBlg%Di+CJ7`<(JQLj=#}`>ez|Dm{Hm)?4aJRz{qIwHq>eglhLGSsY*MAK*RiVtCCRIKP7lXvJTHgf*-X5QwTLwde-XiZHks<W=6?!vn}&*i{7FV6JHWM4HAh8qZribP<}^mER(?(>vXYz-u#c{QuhQQez7RK7D_YUKU7nT@3Sb4I&4`(}i_Sq;>OmyT=5X3AEA*o+a^A9DN^-Nbhs^z$o8wif<HJk*;CP+>hOFXJ&Gt%FiSN_(0}{YKns1IK_Z?P-TK_nG?ZM9iiq3&Ercy*4h^NgGk1xeK)H8tF{zq;smlNUT%eAduENnCaS`EAlGDJvNuvWYv8FeR-vspfVE*7n5NI?JOKB!6Nz*)ACYkJB1LVfn1wQMcA~nm(#zjjkK0J+x0`I`xOtO`4LNey&J)HuLV|GU)x8MwIUt+ivPXb5X!9&PAMRT@h7=Xe0Uf&;gK-<qqMoCjy%FHg(OMXflN?J=zkvd}Oh7k_>go|?L*M&uBXn1yojY%aZ9q&Vwbhj8Br#z#Wv#fwQDn3M6!yj6lU%lNEu1x_HP5`wIHFkX8a9e7G!WiAh-B=IF-Clm)XJNKi$R_C;I;dMr>#$i`4lhJU*>eqtJkf>;Ro-0gT@zPEn5D{k+R*)q>M?uSEuTF*3}TWmF5FjxB)KBIdm&37HfsAxj{ku@!`9FWHt8VDdY<5?wmMSS9bY`hOGJpd^PIR2Cln5nE6no?q+ko-x`=ySR6p@l<kf`lPO=eVoMmWcKQfVmow==p(YEwCU%d^LraL(vMwK3l^dd|B?Cioq8A(egn=?-p6hb4*TKvlZ0@z1XM~9sMId%)D7_XyDH3&MU(Z^2S!b0o7bY4Ca9@G_8~g0>ZMSn|GxHEYYYh45NGb>)W3(E%u5SZabUV$1J8UZHKqk>4Em?;&DTmRWntmD1hDV>9gyQrizCoNO(+NYd5sLHH_C)a7Iw{gY&^qZ(3v^j0#oZC+D_=AkXKfZD+Xb>8jbKI6N&kv3cG8X^06Xb4u@EufoU}_&bPH%KuyxW;u#@uN$u&4qv$rV41DlOM<@QNQNd!Jx>gA44IzUAyjX3h8Jqtdm&@}hyUxnDvk%DUJhbnqQW{q3>t@Vx4qGF)ccLF9*xa7h``&BoM;0HKBa#u8o(J%#3tE3d~r%~oq*+jkui70{S<^@Vs6u2FadPH!=XO|Mw=>&-4S*>VRZ9*#2!6(MSYt-aW#6-T&{`v&1CE7~8GHd-pyQ{##)l6ni>Pyxq{5ZKQXD5QmO3}du{$c?^PHV8HT|RE>*)suOm#sf_l3EOJ<q~jvp*y<D0VZ^kqriuZA&FI=<AG7Go_<c<R%I()+(8PwV|C#76YHCWE&<_g<OjgP-YdkRD*j(Sf;DsEqf1@;GcW!3Gya?dp#z$#*y`~UFb5xX0#gvbpacR=Fym4Ln4>EYC>tg`uyY>rynCMXfd7!IM-|J+xx~tx9Yi`j;Aap~G{{7PFzpu{IBD$X;TF!A+ST?Oog!oJp+1+srC_#07i$!yz}z}zeJtm_@zv?PJaoFVD>Yf#hwtAO2`yL@!?cPzoxO(pxb4JkU@VHY3Y9Vb(2pLX+)!||MiMupp?~{NN@s+XZfaR+Y_6Mn;?VU;9$9UF3y%I5yj@1n`c7d32ciAb(n<F?k{XHQr*TpkaOrXY{7JNLaqEL3{CMW(+8aYNmy8hkR+2)jK@fsPh0wDmOcLufF9Qq6Iox3rBd2$$<~|8+Z9bggX{#(6a1RAc6ylvOXJ67;PyUl|mn|7Vv?6fFqToI%LM)TEBllgDn<W8TH|OEWcg$`N`;R#tp+g@z;VN_wY$F)S5h3LsH3YBC{g?(nY%4Ce$gqJ*2<2qXN?w+HF;a7pMu}+ca?^=%5K_bixP%*#j<1D4(Ot63TaJnWXO+nANMNPaYC0Z{Pw&&Z200zJ0N|fcwKL$;^~;?h+-PpY+_xCp($*C1hwOc3lO(c&Wd8O!;t!aRV!vO+!6eJiM-LmkgVQAYvxyQFP)**l20Nwc_q>)R&~J@_x0T$gavg^^UmMS*N3;|YBgN;7tB5!WL=$FUm7)N*OgcB5CE~k8@qY#u;RcIa1ldZltKu=|1MLXdB+RVBg$d!W&rs5)yYIoXJSMHvw1*~(YjXBaCOt`7p)%WeiJ(6*i}o(jH6fpQ@=~YcQ~?D3T~=!L^{(&)?0GHH(g}maQqqEvcLut=VsjNTpgBj(y(sl{5P=EP=9VL8+Qi3!@a!TuFT!rq!dvpjB#hAI5qSaBlx>C!VK!lXbPDHukg2+QC;q{rXSq39&}8R@Pgilblm8&Nu}Uo3N*}vA1u*WQfl;LzA%UCSk-mxfpNbc3MU(!OU%z_JrXet7<-c8lB16mloF6xAhko4vy>{LkC7LkY9-bpGpJPL|;AkS)#Y^ZeP31u7sM#~w&^DtjJrlvzM6DD|Mrx?^B_#@7L<2guF-(<%q&Sr@fj0x9bbTTQfIcNq)xN`l<wpW;3w<yBCF=d4i;^JX?+mw9J4w>PC+pCgbl$*}8qNHf#C?SS*jUnz5QZA#S8p|1V9)f%d{9<mo2onrlKnSv*Dz3JP~c71xmle!p3<c_f$XG%0|Z6ZBO8K<(9E`@>ndUL6hO?Q9(Q~DH1t8dh~Z{&wKcli;#aBa*z*-*^Nq4p_dXi*lQxinKUVzfQV*g=Eo}~Q>?ktG7DMC*dVhE8^kZh}qAKTHtn^US4(qGa^B!+q_9uyY5p0eJ3ATbai^eW+X>8mTR<R824h`7&?xU|+R^JW&l$pK9fi+Vr54p>lz=gt&v8wY?WG|X=e_7#UXhnYk8FlOTono14d-S%r#RJTB*aKVy{?^NZGFPZwL8KEmp9(fgW9DI)s8>u1s1?jZQN3LN80`5k&#3v@;J4IWYX?pF{ip7MZVn+yVTf^`QUb0BF<BN$*;|b2uil?Cs|$vH#?`HK4(bW?KJUuW`uxw+*cUEl=n~H4>eH4Z&*Bc8fQAV8W8)We*;3&`y|sucIYWcyC!3#h7vVvy7hkpH|EP*E853pvxBH)3j|lHI)aDTRQg?<5_1xL$0q(uHfQ;x}!gr_%`fkY?PUoe<h>hOVbjJjV(?$$eGcF<qwDf_Q-2(&JsyAAkk0<Q2Yw`+rkS)RpTx#loX?tZEIDyECUOvjfSSwzjMPLLSla8NHf}JM>>^X-m@~lY};@W<@dfuhL>KWF88%bLeJk)K(`U+hX4*)gO9%2|VZ>hz6P0AbIXlRxE5j~7ptn?ak&$;50tP#`%RB?tis~;JVBder^U5Vb5!8e&hX5=OqPjG#OrQ|sdrMd5XV9A#l0_-(O|1AMzia3{!U3H-sZBMd3Y@yDDPv)3v?g-~M=l|5+wD9BET_Q4I$$C?gBfCfOtqn;sZ(u#jGghz?=ISTfj~UL8QPB1641m-RCjesGML7Ur%WTGxO&uuSXc4dNI_rLD5yB%R^@%|y#DecG2j(4AFQ5lJOSYj^3L_*-Jlw1Q*EGZGRsA9ouMO}K1Sn`x1ys<!hVa16YfEbOYM^yWvLSl5M&ysotRFr-*tbQkI1satgd|V4zSBsFP>F+{<C4tBPe8K8R?Z*d<DqjJ>e6eLxjpPW6rx9qa-K<uNnk_7oH;e6*-{su8)ra8Lk4z)yjy6mlMFqdwjrw(Mt)%N&V4hy1U?J7^{4=UTslDR(n_)Jw8pLdK6ea-HTXdNlc9UYwe>tU3Uj-&K|Hr<2ZTwZ4iX|S)YRxNL)g{w%%4Mjn7=UQl_}Dc9MFX_#}c{|3wJ+Lmr{sxy8n?I$hrSaTb|nvB$AUeJ1|%#`){5&N|E7A1lE!1MY<TYb;X=n^7BUws7w{C?qm<k7JrQt3#j6BE}_NR{{ydu+@1FEQB*~{2O{TwqC9B>)=m3livtYa^Dji?QVw|akXriNk-u*^qElGDyIs#FuU^~|fD0aRO#xR#To{NQa?tZqk@-H2=1YyTpZ?LsAFgnIi6>*j0i+G2Q!<CPyRpd4Ix-(tiD<n@H{-w1`Y)dz(PEBIYyE2o&Y5qGr(pWTM0g4fUd)Vp$N}w3jN}uGRW4_-$cH_JZ{#GfEF*J#)0fJ-zqEpsWMi5R&l*Vf4L24o;+5p|+F-ztE(EyUF0?OyW0ikxM0_<VXV(8X3cP-1n8q~QWJ(4P#|@GdMeAkPYL$nC{N?D*=mdVkFt|jT(1kXE72l%04(WqZ3Hsj_Az$3^g$LE(e@44nlJS73?~?TRd2+~on=A9Z(ISaQnVH4)xz+4j@(-;hEI|n#LOp~www!xe@)7x@HN|_Bg&gf|tUzh=jVatC|4W4Qz0$C;++C&~3S?bITee#x4Z*x2qF7Vxg5V)psY!$>SUEU*Sh8G0z2t56BfBqUE&gRXj;H5~U}#g*gy()O6_Rslw~$xP_?WuV`%&mwhdcW(?Od}bVi1RBeLPc%rw?K)@7fpnW8|C7;awrapq`YV&Y$mE4fhVxRwZ5+=S-6#*^GE=5EpKJ>W`#fGXZg532-Dw?|rbEtztZq#yO>v=pP|5yyWP#V?uO_2`S4WbmZ@ybAoreVV+9zCgqEaooY6A(1%0)zTPvc?vbRP*CbLJJc#q!CMV*?%A#I_BUpl+Li99?3N0y{iZa3wpV~}uSvk-U13b4cpxS-8L?wKh4b+KwYSq@Dl-DVdnNrghrM8{;pzxL&z^@n<ovdPu@U?2h(wS--d2H%;>_}15cWP?SP!-rGXDM-Fhm@EceOb*JF2U@t@~a^^dr7Wj?1+~&$|HJ*8v6C@U2X?eA_ZU~>vJO%$RMa+!wDPB#nq+0FBUgGqdbY4oxk_T=AExDlUph!J-gT`^p5d{#)jXd`mZfytf*b+6>?5C-5<eK^!womksX~<%++FNu{2G6$uA#lq-Z7CF(7$nq!k^P9N}p$RE}*xiW;t96^DExyb94m9LD^lZMOOy6aoUqE5;k#@L=*fW?P1%f$Iysdye9%Nc;A+h9C`w_9wwi>zPwFT8jiQo^h*=F{oDGY7vn=BW`Rva;+$hX#csdUEXdciS2?O;Q_ZPbJ&t$pZVbNjHrGLf#=tEh)?_kdN&~PxBW*(fGZA;(i_JYyz*K)Z2wXyj?8`eh6~0e=n3&Wy#wLomL#+Ny;&T#)GT?-VLbDDJU?vzLZuoX6{t~Ump~c<{@KQDl1V4pnzL02r-dZ!53@n*aswa|8jKSSDa;X<2jpoMf#<4F&t~@p-apH8{vfKTxrsektv+KJ^tE$LTQ+_>2vsS@2|(MuGf$x#e6+sK-av$1cz7qfPfP{x1g9+&i@tl-G)&N{3Y9lN6VRNUhWKOEC&umpNX^g!Z{#hwqJ*ss-&TpowTn_eNdad>fAR(2j^ABpnGqw85E}+O@^zQz1KM|}3*+`O-%SB>=*9ZAvbd~AK|6Xsg^Gc*g!d4Hw(jwY`Y?8QAc^RBHV<(k{ON$8Jvk!?h=YX1_zh2wE+?V`JS(^`($8d+ez2PyJ19pw-2^#ih-AQY#I8FnP3J5*$A~T?a27%=dkmtfW<diejB(VyRJQ5*3COSY)TB+G7g4$*xXiaD-2;*j6XQHX4J0g5?gb5;nWGFB_KEtj3bxkfr)H<2=tkM=I4Q>SHTu^G!Tc2`Mf>3Nn%<jV_S#n`K^(NNY1`&(jMdFxCXp2VY<hMg`~zn%GLoV;Vsj%K8UJZotWXt?_#=2=4{{to7^W3(`VtUS#y&v@*N>2jOkk)?%eS*8jJO<VB$hU_x7VM0gAI{@(xEKjA~A}T?#@*a;`6=F&qJlWeVBIuq3m$+C_p3Imws|94+NYx+{CSEz~aT?B&~9#57Sv?bI|T=tcj4B7zsAJHT1#w>uvv=Ika@K#Xk220|o1yJ0XB7Z`p9!`~k~QscLcKh4{%U9G(l4mW>Q3O;Y*n;AkNt?5R;@<UpJd90^q@61@AMgI^;cDm&0wE0ZuLd~B==6puZ_LmH-ikF)+=rh<!?8$cojz8<al@0zw?^K<Jt?1{JPX#i)!mkLf^a2aN(TO}7=%T+<!04*F`wyK6(MDl}4=H9Z=D}y{;zxIx<Ykni?uAudi!@$6^c5gBlm)-=Kq%~FB3<BhRRl@v?J9SpdlDPfvQa*tHsJ&;ATPqc+X45@;`b8BSH})lO^$@HFu)(Tew3w}*lbq_C=tZBh-$aDy{U$12f0#3^I~#~)2)G0m3wSEC6VG)Zb;blZ4&Y|JV_!vSae1nXl5>pRdm25MsH><s#F+2RB`);uLgU@Ve=Y-6E#XZ+R)$xYH+oOft>7*>yoJ!{LPtv3{lq4~2*s^0*cRHFrZA#6dgtA(M@?QrBp6scm(07#%AulnnWnZUR=Fib#$A9CCUa_WV*16LvyNA_U%oeNacbc05_2-)Kgc1nJckHhI!#&VY76M7Jr%=bDu_y^HNf;b_ZNLG*f2)NZcmODTA2;cFqvN6i+iRr(4eEO-z4fGhE!lwga#>pO~>7{HuFfY==lSi4Nx>|C<6ajm&AhF2$5b>3B43k=!H`$<=E(`TbFZDUqi--NoDDxKwedFv$|f)_HG!B%Nf%W0}=S86@f$zAY;YV(%#M59F7U%B{tGZnKDT(s|_oT&dXIw#2Z!xqCj3^EwNO|ymeD67^$b*@(9mI#Ru|xD9}1xFtn~Gfrb{e1kPy_efVh_kAI>rL25`<iBCTEEqs4Qn`Fd`mj=+%_#u~Opun(qpEoVjok|wJBxYgM96OrF6@!c3#amgafmc@0sdqH!xh6_h_0?0;y=EOLI>cIg3ph9?m>kGao?&Ov4WFp3dxl-Y=npwCyIP9H8zR4^h7!s7WofL2@?5{{AmtczP$o*&YgY-4Ro5m%wj>?0X3wT%?8+DxhuuX;sT#RHPS%k*toJR7KDogQV6ot3>Dg4Z{1S)F9h3nkr`^ui$osK(5RWU6{7Gva(C^p>)R#Wt_xpw{>7h=CtVQSq_Tfw^koknGyEl|QVKz9~gCQPeV06lJZD2Lna<>;<<{SsvF03{adHl(RJi7iY)pTZ2N=Ie-+s~U-?E<w6T5f8gcUJ_!QK)UxNYuR_-arcy^KESj#+n`G3?ar8xuIIpQ+If%em%;ngx7Cz1EvTexzd_PY3qp7Zo}=r=tWe2CwRjYCnx2xQsYE2z#oJJk8mVR&N82)J3^bN&VZ^ZifQz@G%Pu*`CL3@am0d-FUYa7Gu`f@*<kn$%58+o?~7ueqm#>@P{GQamkpsilxgOlQ<GaBIYOFBN3>BYBU!KtVcTPmqS?=qQ3D$Ih_auN-&98*YLM}crtuWf1cRw5jdkMrxi40_Y;I8>Q?c&zDwx)x3uzBXvex&~J$>`vxJ?L%uXOs3Hdn?tsa95Y|99~2Xh`PV=U<Jzo#@x*T9I_%cbRi8BJrK-E`!Ma-*Q?HdNZ?oCVk+L=dvjB)Chwne5RsVnB)@+l2wjQL^7OAWyG1Lv!pcd++UNlxcC3lhJ6ir9#-F&Qiut4_(g8Ry}2B$;vWKNYg9%>gH}eIa1Z4TY9X?<!qy4*Df8N~5@mK-^z80SK7aDgP+jnowIP6Cxz+sHh_G|tzMHE5QwLSse*jd;BUWStZ26<<LmuLUQ61TY$D%^+-AFQxW&>FpcmuI7jbv@2LDkXp%3r^##jAxJ69bHEd+g~_`C4ew1G5w6iy6@)OQuZ+rSEFVYRC{nBpvVCQdABUn@0U|S$HhXpZXIAngdScR`=#}x{Osm(I%DFX+CLG#_=23FsN(dbIXd?Ad<>oD{TBcNIyns5p^_d?_0>LK(s*|^iEZUJn|kp#2P~kvD{F^!EnO}KmsF5{w|M)-4n}7j~n6qpmJ!Z506ht7Xb>fCPye&L!BgNyrO~Ln3^6!0o}PUxisJI4QmqrRg5yv2KZ)rL>)h1&EW)sP7vHMdz@6GRJUir!A}f>Y9bQNAt7WWcXnngrwg~OMTr~*;-L0{ln;yJh6~Sq^Mp@3GD4D4q$KB84+sKqFy%XX1O%8hndfBogdi$_AQhY=+5lJaN*Y&|ezf2H3?*6<l*d~;^drX}kX&&(I0G2Zw%r?NDqltWq5jvdw8D!V(&70nYV2Fz)P8kVsog+1ldEf|Ezbt2nEDSfuQ_h}#N1B+zFbHX!=_CXV)$IPO?Q&E$gG@^+3>w7LLxA;vW9ERVlLNOExMy94gV#s`8IX+M=^)+xcI~ZMpL(CBesCc?`H)E@fqu<LJT5w%Z=DkePh2<vF%sVmx9>{CtzY{O){$i^hVpB6oQS}j1LpMj2lWE<aEBq1x@vkYO&YW4yab@{SHOu`J@un{vw!y2<bC(vBYQ6Iqo_kOdH$V8%r5*-J3j+rc>W0%%1OLt1IeeCPSfN!=3VEsH2Zmo>U={T2gk}a%!pL-$}$8Yzrujf`5q8BtT{!X4js;55QW?Ih4&KRVD(GD20uRyfRYT^IqTxxeoul)>4*VnM_cs0!;HKPG~bg^x{g*vEMN`U{nW^2%m@dRquWzIMV!t`+3ZDj1RvUQcS<pc1T($V+a+$$LuDd<lt9#AuDQE?XqH^*8fisi;9QJ#lG3_4l5f%K~#~%y8E%BMO4&5mS+kz>p_k&%D_F4dPIe^H*AG{zg`5&_<vqVRHbNU%qZ`Z&Y?nLIe>DuJ>}0R0YS-+hDI!Rm4_RL)vv7f75yRph$6HrX{Sl|M00`U)#qWQu-KvzDYa+43?Y|4<-o*md2Y)OM~^1!j}9u0NX1?9I;^|&&hRWAa)bG<ECLZx{Mh8(o_O$zx?HcQ!KJk`;Wl4^Ul%d+EVwxOQJ<;5knJ;Dc`lxtE^beBFia(a`lZ4Y%f6{WZlhGt8{miNA+JU334$UKfxX>0w)2?jE?`ZU54g7CjQ)L$<E7#+hZ|&0l=N)awy*mzpb$~bu3GT0xhc!a;R<6WnJFkk*zdx3?5`+z7Kqp<i}?HOzp4(2z0W>95;is0a_132*VFBwF*B`U@dCmfK@3UmC8Xn1b~wh~cEd2A<tN@G4A;PU(Bebb@vLT_Mx-HolZrM7AsY)#Wr`xz^Lnx+YQQs~S=YtT!BAKR_6-@91W4wpHSJ{gY}SLqX`HH-(TOF4SnBb^5a90<<IAWRe@_P~qCV(LsV6d*(Kfjvl`)%pPTjDqL7(U5r1+H7?E?oUlE-ZNo}(w4Mj#tqAYND8=euscJ!FKBrzG|VWUo|@SyQZ3;Xx^hf+Z*h53wr6etYm#B>GeH{Vd>!#^v1>U4cq5X$?u<K^o*)sxoHeSzgkTSo^m#-b_MiH7F)3++Zg8eTT8!cGz4@FfUIS{}tM6rY4Tu<gd*1lfdrz$DY`o<yy-hQslRRNPQHmZx{s-uX`9540TN0z!}{(GpF?^Z(dA9!3C6G!~St}{5c;-cv<((F-vf~D|5*RLq=pkDpWYM@T!kY-BvJQ7OS!KVUaRH6Z5o<4y9PyiXs!$>cucPML^g){zw$L!Uav?Cj2ZqmDw7#O6&nGq^<5kYeVJe2eA4fHY6UHC^hMY0=6O|68hb+afl6+O&&N|pT(SAF1a&DK8CMz+n@y*2v&{XXYhwXv6yUe@_kY~So%30zshXC7##h5LDn^zo^sOX_dChep{6ui^LPOef4Lq!V*%#%_+<;LL832lMm?e;GEyg2l1CgQs-4oI^a8*3FJpEN_BJtJ*3q96{My|JqDNvm{zO2b2h;486LGH5wI_{h!i!16n2zUt3S`jpQ5Zq0F@6$}#WaE}_$NESBfgnSlLiVxZN&r&i?k(4QndP26GNDfS!jmQvlOgQ7wngGcCRG8sqbnH{q!&-DMx%bH!`Ce1?4lO+W?j)6`~$mR1g(Y_CyuGV>L1kIu3v3NCG#S@P2*$I11OZfboL~L45$siTHCvrs+-s>M3N0-`vdgn)mLMv1wWXdSlF@VgofEEW2%{=6Q}Ugd1)P^1X(_S)FII1EXe9-|NeXA}sPsY%InnY<NA>djJQ*M^KU-uVWn^Y=RRHWtF=NH4SZ5&E>S_F;o&v+F14-XiQ}eDc=BEo`xkO2ftA?;J99W>c9}>X%wf2l(ArT23KrjJ|c^Ge!*co=7f6Etk2W0z~xi@Uo!v<9wES7tu<)CZZewL*O>+EKQ--(llzZONKd!$Pb_dAs`p!pfAX8S=Smfgf6|CmtayRsGIF?JISD&JO|Tgs4Mb|^ZJJboWCjrsWhiGsACuRGIC;7Z)GOKZFTpNVc>ZZLhtI9WQ0cwehWJG{e5sfSvnD6N;F|qaVg>7{2yhl&mLx&p|L?2H2Y^o{fR3WHtvgdt3BZ!*=?Kb@CJz#mNrr$<*&5g42!W}n20hN^HS<`pp#ol23*+h&#q8jM&mv{&uQ{F`4R&Uu>#Z<CGqOSRi5M3n%nM?XFbC%6TkbYOU<<3Uz~%HrOLiU|(@(?5y7ItM35s%+pc>Q+p@+0x!D5dLVXP1l+>W5gX`GMjL&Hfx1rv*380K4)MDEE214vUZtdA1nMly_q9hkRBN;g5H8!iQs1g4|DslgMqEx(u5Mhi^Kf;Qc%=iLj-gpr9sfhN4)$v&Ab%{hs<Jg2E^C9ZO=p7lq$fW8orbm+a|P%A%H6KabxT@bF$Clq*~Z65oi618dh^i45Kg4!2*XNf^0BfV`e_?w}&!L?4xs<<XH=yEG2LPAa*NoBHL+I-D+BS4bvU=A&URt9!d3uzzSTcKe(faY@<Hi6r#@CdLq>{WWY(V%WAGkus`1@JS)U5txMMV`SDm?Tl7_op|3mxm{R1xmiops~lxm<tKABL)E^vHTCRxUgD_w+H$X=rq-}HC0)`Zr*p3LS{O()qY~{NHk+g%=M4bGy*33n%m$~11+`~F{IoUD;f;av%v`R&jh<CgcqBvJa8o=jIufqJ{PwQhAqkkhxW-Qq^}zE7+Z{>$3;KWo~eryE%cquHjX^D@t?R?a;?!iWP1q^-Ya{Q_JP?X+|>q-2rc!yFN}ueFqc>fTHBOUwP>)EL$g(YyV+odTbrbKkdsZcCv+o@sbUmEsaVu%tQe<PT{Ihoyic8~_5X3z-Q=Ra#^6O`ZZ65x6So$_b+oW3g;MjfMIui3$POmzJX@5r`%W1YaLCbt<d8>HD1Jd?xBBwI3W(VoiGgo~ynhH2uv`Gt3o)M8T~4}ASq%B8FJL(_sEJ4O1UX*VuQ+W8&x1J`gMz*E@fVkuWb_+@92L&ed(rxOh#|(b9i__A#(@mn6a}ScIQbguuy-3lIemzhZ3Rq!wnQ#J5S~Y{5w2|$bQ3vFr6uw}1TznP6<^lPRf5I&7!=a)r%dYjv897P5V$AQ_qEvUcpm}QjOtT*%I;gi9~yI7`og=)s0pO!n$_AMNsHj;Jl-{9;DOw{H&4eVPAB)z?byv8SEp>F46dA_G4<%|(T1gr|7wZ5D4ncNm4uU=vPc4epumHo^u#*?aM;6xv6L3c1`f?oP&9l$*pa6;G=b!5vGgaAXIVaqik7uqCTks1s;qUAn>w;;8jAatJ#$f%jcWt5f<Rv|@}uri6tA95*gL|uEQJO}!3t#r1qcb^`TLvK`oVz6Z|;JK0_}{H6p<rNMLj*BBNNmO)J`y#g>>irx<GL!z3?-a1k4MOlT(Hh9rhqB%0DGBR3Wc|OlRY!mAaT)-IQi!%WHm25g@@Ua&nzOlFrP+Lx$jOnf2C#Fq>E;F>Yx`bhAJ!L5P|?^(MswZJHd~o6Rv+L<3!*2=hw-buwOIxPRIi5(PA&i~X=HO-o^2dZrnnN*_9d8}g~Vi1Egs)5atK#EFFqj94acbN!O1LB?<HVZ97c@&g-kR{Ryitl`$u`OuklpwP;I6Q|Fy!m8$N@B4F)*^KX{`gPfz+Glhug|wW8AIgpnA`2blR@MHG<<V|<&x%@9Tc2t(!8HPi)#oa`|BR~OB-ul#z{(8w#E@%+BS#9HPa4%Je|+f0qQ$FRF@Iw$pkozLg@_&`hzXU<k;E@g>UBF&MM_EiIH9K)10Q7vW&%tt-U%DSqJ$s_b+PvBqjpiLvbKYIEALXefx7jWf=m}cBe!}|O;OenPxPNivvamL(4gznMsx?r_b!nxmJ6(WzSK7=EdU6G-vU5%f>IB|{5^Tnb=;tzdL41E0*N9Ie$0Icf!xEFI}GMUE%L>Xz`o~VoHJ!u_l4}A0?l?!w$}&{`0Ac*Q!AITxvY~UJ=X7Ica~B0pTirCPzn#iz0V5+Dc@n@2|COQh=9#5(r85h#A-rT*se%!rHi9<wLA2S2x;{CPj*=v2uQ=gxqpo;0pxJjQ&JV#LZ&PS9Xog{?dfy^LvW8ZE1MY(Su5;i_`viI&w4g{0T>hqtCX+?l7<Qx1A@W{)aVy|+CPk1N}pFyR#&rck)EOfAm;%@Th~*!BOJv!mltRjU%EnJvGth0*dC|hU4I}A&(bI6yGmXH$CZ#sHB9z9@FU3M-VHRXtiV$!_HNDNqY_F@?(fWVM}VQh5H$m4{ddNMv&;76!D7(bTBgVzl%QDf%){nnRv}V&5SP(nGPl`c<7@nNkt8*$yOaHMApXn&FmAk5&5R3lq$!T`YY!p%x-kPQZv3xl3Kmw(6>D5-xaiNCN!B9dnxnVk(gHVoUYp1}fzFy`kFo~A;gqp|of|}Jqn=8`4WhP|-sCn22Bdr|b>pFqsOi?W4j1Dq(A^qafyjvu5~lb{i6@Ha8OCLmB4`YvO(hZ~sHZT9Iqt`YWn6cMf5Y5!AT*w-zfi7X8yXQ%g4+1oZ<VKB8wFNwOJ|{_GKbNNAEeObzMo!?oYE&YvWm1nh5o?`H)v5MZ=B^a7KbcJkl9d!XsBQ_0z#`yjXsIXXy(GOG>0|9&@e#8@zY-O9ExQ3`1Fi^N~LO{P(D4}-+x)RI8oJ=BkV)9ht9pu;}IgtlJp3;DhVZq{dECX$oWVnp2&Cs9pNQ#(^iC|rfng2!p|F0y-_o)5o|flAT4(I^OHnxOCreBe<30AS|R?%t0nNk_=|ghwT|Z$LoI-+0ZNgiU>t}V0zm;HnHa_PsbnL0EMlnJQkQ&e_&v1-&l@Ao0(j{98{KTIRj66$jY4~Yu}bd`)?3Hfr!I%?lpyaot&)uWLY|!_l~3R<JfZd<a!81cbJ>DnD=lK!vK^ii!*!Xn<+kcBhSfZbHQ%jQrjqw2q9s3mY_%V-5M2O2CYxooU@xVvpQ6!uf4<pcKIvon=FmUg|2R~~rV}GqK2HIsNow35mctib7crz8P7?Mg)>$>!u`Xcs@t4gMV}VE9f4YmJ`;M2I!%<+s*?Fs9h!|06-7Rsoh57<Z%6hc)m#PKOsw|u_O$-R5qg<-N>%}_mLp?I(-ou8ob^N6_aX!f}?+0pRSR)KfAebiC*rNTHAbx~?9p!x&!eR4<MMd+5z06W>&17TU!E?e>WOO96<oQ<#PA+Mgd1wo8&KPxDMq`iF3XO*rU>>!Bd9Fi0wN;4&`x@roG^D)z5;S&p$k0$18k}}JyjxSh88*ZT9X1g{Aq<67FD3OaLf7{rnl1;7`WEe>m0y-qi+?iB1idNxlOM9c#h>l589z5-!|YQtf4!rE9)4h~ege@d2AK+Q7a}g8#`TQFmR1(Tq8}Qk{2Zp)ntP{om_kDF@O-x&y=y{^BI_Du2}Z_Pik!c(^O_EI^IY{LAk!bih-IUg9dxmA8Uvti63uC1#y2oX+==nUZ5+9CM?#Oj-UDEjxuaw+gg~}-HQ&?ZDl?%>=N(;i1SJOwX3oKMsYt+z@O+!-f3@^ht^;l?^6tn9i}&}W3Odb;3qkV0x~!`=XEA)fDsk8Zcy7CsBzqdYkB=@v2#<8tHhtFKTl&2Z2{H0?mR2Ly`J2o2gMd=znz)zsN}&eN*CBAyf8{A{`15%OTjcg!YEB*SQVbe|5GuN#yt#lf*nZ$U_e$ut-v-|~bpq6c{jho|i0#@H;aX1X)Y*8F1$xW~P=GSmqPLn*VFeT^k&8>$kEj|^5>8Pp(f{_d*dMH(73mY;P<IJH&8_`$DX$E(-T%6X5KK#+!?v?5ya-EKhH)<=>kCQRMFvrhgOT5c4@_IFe<{m=qw`<MZJ9Ev&}*2@i+avDPrI_~gJGeNlLoi30W_)z)ngNHa79<ubHH`)l&MF`+~C-^*5|6acnsYYXxUmUn5kgG&AHpJHgcc(T5d(Wfko_sU?|Kmd6|(qv)$IJ@i{&zqxM=O($}|%*LDnP;U;1gAyeAG-h@57F-=%tvLNxayH^dH*uD^)A4&c0bolD}$TGVn3#?O(VIv}(=!RhfRrt9iM^dR8a0&Yd#hZ@e5eo+RClqp28+uFCTtzv&>2MTBx4&hif&)vK??V?ePn0)Avmt1T>Q>5)wFT9C*_%;D3VbJ5;Qhx&h9mwC{y|$$eh0-r1dyd@V!Z%=65&pI0qU!5il0~UU2Q!b;<gl-)c*#RUrnF?U3=BqrE-Vy6&Ci3D(N7A!Kq?#d1K7M<vffXz*oi<=IDy~q@JhKk6NiDbu&RN67*^Z^*x_CM!|4v7N=z)Ns#z()7U8o{ZR4ZXJRlh*Tlo?WFuOxf|I{+RCW+JtVVY8Xm50b+?8-9hT^8Rd{6c;9(*TT%VH%mBf^5{VvTz&qC=c)1f|*VCHsYOL*l~?JjI9``e{+xXwww7Wv_e|xt?bZO-=QqqBghU8+G<e%PcT`SU5EdodjZ!CH!$ohJ<EeWxkpE<F@Ikd?fsb8urW=6P-6W{1}p|CHBSHvjr}?qgq~JC^*S;T0pHxkCixa6R%+CzHOMtj=D}kI>yIKfhDN?*E7<@aF9C}gy|X7+`7_VUpa;X42|J7@xm@ZZ@D3(!U<jyp@fcv*U%YxF_;5t8xo3yO&4(>C3-qD6rmNdqMDEnHo~3CS&$R#l`yF(NhC7mSGFbHY;X4xoy3E%d<6vKMieAmrgX%}V*i1TvTm0XNUyGY3wtZwu^=l<B-pZg5Js!nYuB<>`cOG#A9d2at(K@~J+NPTjGtz#O7cAEd63)+NdMNx;qX^RjiVf*U&%Y+Am$yP_E>kn7~+6*2ru}Cfm>^JC|_gacGz2vx1MPENVz^zQZD>r$7Y8^+&$FV`m8$opKlNdPS2BMma&dmf<r;{Xy#6uqtpP`G05IEW*1EWX!<wAoq`&TeO?2mw{;kLEGD6P?cR`|P{Z~mzQX`%xKfl{N8t?|0-2@r)<o*O`v=>AjDEazB>g3?V|Dx*^p(K?rVFr|^MEJ>mmD0JE^qOc+N@`hjLH7qn-=%rDlQ;VhW%m3oEH_kB*CeQuU<SMY{;*Ipr%F*nCPC)5+BPE6gMb3)WNQEVpu?3U?4OruG-CGS{UiQD+Cr0Zg~WK9n#eb+eF73I2s_W6i68DJkpcy_pWBSk0G}7DOmY?NTcGh$X$J7<*P5NZf$a&<;oHXGHOH$#W3M=s+0P5%6(Wtz1D462L+z`C+W1hI{0+x1oxWtEW>v-ruxMWR;74#o>{fZsTR?o?*?Bn|7B!)tY6)iDFCs<_(QyJdp&NQLyYL%+7mjFm&6D$@x(J}Fx;5zdn*4x>YW!ae!*jHr0ww1JdLehl_f#5fu>-8Uz0N2lS)p2lv;h%Fwb*!#>{1IuSl&p1SMe>lRl585Di><84jF@&A}JL;lOocV`T-~Pe;R}Mo1?C2pRe(`MV`<;DJGpvc$E0l~#Rqp<Bw|jG!ZL7Iv{jRaR*LX&+O3A~2+!*0dy<d^iAGZRCjP9Kx`A-uNJg%~t5eZl3ZniQOzJzQJxBL>Ls6&FShHrXzcG#&Qxjx5EoEM>Qb$(BhpPY*5F4JM*15P8UN0KT(Z4spy}fLql0J3Ru69S`>*79$N@%qZM{!PT8&%Z-fA!;yuuaLE|CP%gK2G8>kuWBEpD5K8(4j@&~j0Cc@2r*n+E2E4ZA}RDBW8X}1gj%QN;O{l#0clI6vN7^LzNRA8aZTcdhSsX+MUhz3`x>q{a>nAu1TcMLtAp=N3@0Qdg{P24(NfW(|k2_!Bow}2)Tzn>Glu2R(9Qa*S(k+?=Y5sAx!yhwskOo-D;<61IR7dPjOM`QImcVmn)vSS>@g@mLVm>WgkXo$tM7stu+YT#}=5Fxx<Rrubq=(w(a<IOITu3<=Wr#v85j@N1c5uK$~cdM$>%1C2*M+kX4)yZRnx%*UzKG7Y$=Jz{|*TjxW(%KE)$PL=)!1yQ}k_f_8_}x+zSuAV+#w`6YG|f8ho=I3VtTGnSY=nvvGOg)~k3-7(9-~B4#A_%7fkCVEu87z^do^^=xP}KEZg;?H1FLT=b;QWdgi*y4W55Rc(UYTm94=9O7U4^1(BJYkmqrm|qCiCA^aGudR*lZC@4Ws9J_Dr1v0D6{8KH3L1Yebeh^DijZ`FVh_|fBs8{4*g<A{Vk)<AXm^7)V}t`c4_9%XDzoLzaup)lJDIW7)OP6~F`r-5H_hnE@yuR~|}V6vJ9UovvD<b?oB5f8xAl@c%IL7RTT&@$^OZ9E)cw+Y8@fj8A%6%bm>@_uFJ;)lgRmg$i9deSmwO7RSTWS)3!(WpS|o^|0o#ASeGe0MO~7#`ixcw`7!>*#SY^B$C!t%xB)0Dw16Es(0P)mFM#QY-nAAn8Ox;d6f`$&CcqWy?G^9Kcc9J(6F5CvAKF%x_tl!J#h+78WvQ?iov0Op_tysAy8X!-7$nHM_tP!A!1)j^g{nPr<I`v>hY0e|)`^_XmfZDOh8URx^X>$~A)%7?VhPSaJapOnTxZsSt`DUfcr#Og6i;a?Z>`BX64s1SQtk*_dY%>{<KfglP;|(C0>=?-FReg%WWmBYYWg;h>}i=QKEQvjj?n9<<nkUoQXN5M>l_P`fozER3SM=E8-sEg*qvw@@I*j4K7qI4~&SNG$6}0(qF%+@!~sv}6Rg7GAIGjv&-gz-4KaK_OHmS|p&S#1>4A`3S|2M>Yo7-mVcG{4i%Bb*;n7k3*rf676l&&{Xux4TF=DtQD1|{bkDdE=S|4`l%cCRz0Xn<{m9L)7MFTDNf&mUrvS)D__%QYH_k3@4$9Utm6goF2vd;6!D6|N9ed=LX=mRt7I;do*1GXX>?E~p~{{_*c&qN0FYo`8@So^vCq90<6juc##~HTs9#u}zyvfDD(X|yqM1HH5yp^fLHX?B6bgILwswRXM*_D~$QMLbL^g;6>4`NR$QFQILvh0g3j}PT5JHupjc^-CwmGpvBK6WOHCUQ-93%`+%Aaj~Q`NM(&M>=>HFAb)B#@Dhlw{F$a-rPP=4Y|Sy`XX?naTJCw(qb3V~^`yYH(}Ddlkq8fr~pM18G%>*d7lmN#gtLu>T)5!t13`g7K$qn!fLpu-7#K{QS=X+GIDfljidCg7UslhN}cJD*8c!OCiupaKF9SG8d{ERlUxGnUyss(`rwf>XbdG=4HLjYgeCvsf3ENNNeFP_2&N0s)Q<p-%igp5^p!3(J7x8wYAK4ibD*cr|KPZFur^X1JT?me@rMacNOg+^UY6UtUg|lB!bsy%}DYBRAbcBb4Zo!8$ryAG*w(-wIryBf+U$KbLc9QJ`UtIP=jvV;0_^4xtLTa`Mh~Dgo7vdQMpEVHrGV5^)o^VE}hO5ObqD>y`Xj$a5(jzNvtx498wJY-%=dD;MiM?muX_wMw8SPXs+qovw9gGl${nE^f;G0u~;+7i856uUw<gQqSpQM6@eq?FRS`5jhxL{N1Mz7E)W<Ua5Mc2#&~gA$ez?uUGiBWC{jA61RZEGV`h_K%$s%;P8O$IT#G)f@!71TiGonU3~`n-5Q5R7L?OhFYym`p+eIVrfAv7&l5WvKNHCb2>!V&-RFa8_<M?y<NK^vux5=TRz=%jFUeJq?qy~Kwz?BqWb=YAT*-goUOG{olm;Bt$oJJ6k7UVYM>xAI6cig^S4z?7eH*;;Sl4>~~IJE;(S$Y*1y`HneLo(QQXrcx1C18^WLQ7|ad2Y(jBTIaQ08C(B<IS}maDtr<`Oo1Ra>&N}NVwpHwv^0A6TyCdXjeRvq=F(XsA2-*Vc=Jlj9ny6WRz+s_r#zIY_86dwHqN&*~n#@@_A!bzr^F`Xt)v!HIxVMrLv7*`W&P;NPV*16de_?<Y;FkpaGNoG)j^$eIm=54=@S|B8=U<*dWSeJ12(4!3T)g*gvTo8DZUNFEdf)F?9l)5@C)htS+LY9}NtXNf{oD42_+tKv%5nx{i_3;xJm}Et*3}s=F3|GD~k^LQ-vJ1^yGCa<3?Y?nSGyxkRGH4EQFtA8A#YUJkp7dH;(4rs*}y8#r619wCkw!WOO=UN!To_c_q&LWeBZ!{Dk&dtt8alaw=6ELK3QJfcX|w^LIMe5=9F0wXpzk0aA2rguYWG;Mle(`3D1G4oPZoQVs<#0M{5<4uO$u27eo@hCv){p|3LbV9=1b?m*lJCf_H*%(qU9}*O(bxwgK%O`*dAwV6r#i+9?nmmQNR?ET*dNJ`qD}-|NE$u#x^9I3#`>u}tu<AW9uEID7v_WN>);|?=84f5JQQi(e^GFP`-GU9%0!M>i^z-&F22ZYZB}{7ow!y9qU6iKeV0oli$R~|d-@XVNueLbF8f$sQu+#cOwyKP1{+tLSavXOEuYf0T(p{4dp@$9X=DnqL+7c)ba6(G;N;Zw%!LL`%;)%`kTrhj_eY~m${xf)^jRNaEbl}aIc!o`H?an;t@$7-W;w{b%8ugl#Po8lDUo}4x>DqnKpxXR`fuR6%CaIn$=Hd|YVAiEZ!61ARc9&e9I&Nn*56v=7mY&5|{Ep=^F5KK5nbH^dm=1l<<-8Cj7<ZM68wI-Pp4U_?cV|18DFPTHEF@WjmY8^5%0>)HES~!F|DO<MXT!g$kq#@w1Uj-s#Hc?_fu?Q#;jQL;bPea{a5i4MfPnmrlpfhiy3SqS?8Ep<h2IttBeMasaDiqxsx6)N5gvh=ykWfedZJ4-NAvp>_M}a($HNVqfO(>4UK#g?3<7@aiqxdzu?m$H`2Tp8|Fg{Q0|U{LeWx;WEeW`7j@w_X{WCQ}$BD>TS-QJluoIttIb(Zs3BZG;&I2HrNnv3s-@G5>7yzcWw*KEf*Slu|Tv!n<PJNWfqwoaw7SiJTXeVIK0tyO=`PBq+&0(Pf6*xe_6cmX7GoW4K`qEgt=8rg+NXKBU+27(r0ZW+YB)2%QCnY*r;4Q#cr%&t#bqLLjQ1?8(<KFtE*O3LjMWtJ(@vmf_`{G(d_5b@)`SX3|6`~4)^9%p`Iu7#HZr9T$&SJkwzQuKeU$?9<aRjHP<KO2+Sos%@3&`m`vuNn}M8z~k+2zeR*^Dv#D@5I-(Q}4-Olo96A>D4hn9s2$D^6z*_$Qwt42T$mS};~3VTvgK-uiAR;+v}zyq{MrXgSZEQ$yEcB|775ms%0YNnjKym8tspZ2MEotxuvj%pT3!vEqC`yBE2R`K-n5QvBvBMP!J;feV6R4w~E|r65~5ia<XQ-wWDu8agG<x&3VI_9e-_PoJf(nQBL>HCT_4z;+vT`QN*Q39P5Qu<E&6@>vdw8zm7Dfl|)P^+_bB2bF$1P!4S%EeE?rFt+kDsq^V|gz%6{qawJMkbrFiGuSq~t5m!D+s6ji^%CcU!|g;qOs#Sc$XX_X70QhC<<i`yxNyKvCM`6eWW-oA6XgAhN!874QQLgv1T(@wdAPqmkgW-DSC;~3L~|o+i`SxwTaUC(Vnm*iOy2uCbyO3edDC$`Jz1QmSq&d&&WlqnSV4aO(4EMVGi0J*#`#AHZJ%joa~GPaHg<0H+LUGwSVBx2r?liu=wj;W*CvfSdINu>H~F>dLc9&XhG(;W;2ax#kRF5*nTMH8<zH>!MueZTt3(JLD-40L?{fIJW)g{@I2MVk?I}64nNna;8y-vOj2UYt+#{y91=>`9`eYkhX48OOa?b2wL94TGqJg^f$)NB6&sgV7CuBF+trL~z1$Yrn`czp&C*-ijf%?n276ZIQ-WHSqF$Q~oZCMmMC^8AMUg&EO3P<gK?wk8~%qf;#HNxKpp6w`))k=!L@+!XvS95yPvh9;5{k5W&;bMT%2Je*EL>j4)jXL|~HYpMwNV7eP@b)3jX=%Q{Z_0oVV||BB3ds-@Swq*gUS^n)RiGL;vW(}KOMPm!hRe5igZX9b<-qS1g#;T_7z0KOAtC>RbQxno6a<8h&xj2#ube2V$U2%fJ>%B_p)8;*zj-*sk@;zfY=luJ{&l%jt%Kqec;y1MN4+G$Vcn6=b<#mrwdm7Mx~TW#0>d*Xmr=25NlP0<bt?~iCL~1I0m@c{5kb(>ssjLD`k>N07^^bfd1UkTG|b#+Ab<#r6fr!LMo@@v1~y!42cmZqCwf-)mQqS7lM<54-+KRA;RRR43|0XL0Sy8F03&}xyq8l-L@B;Ei$drGS%W*X=>Nuez=9&GQ{+d~!y`9~c%!c=v2F;f<awS*#v!Zftgu*JisUEgA=E|JYsl#YALY+3;y!b8h;_+uQc$Rtn3(Ej!{e}Md)5`0#+j$R_spNg6fJO9n>jNgTbbG6_CfA;L94Vn)d>`!()yUQd+_P7802=k1xrw!5$9fasa0Ji*b%lskSlRzB|LS=wa2H_;il}M|B>hP;N0m?l`5M)Cd%O%u_sLeI<U(Q1WB8v?M$F5J5%SuecED`M<`3&l%`MDrGD9ka@3(5g|<qtdUGI2(rL*u;Wz+2qN-`B?5ZcH3^|X-1(GBr9;!$Iv%XL>5p5h`w<o&#v$bXhYnzT0hGJH!rL5HonZr?{yJ6V;>y^o7s1z6+kQ)aMkl5S)x^u9}s8SGST<A~QfMk$;U#=GvC=ING0~R#2{%&qFwr>?MKAboo&zS9Ne!lPYPqeJR+6Z?VudOdJZbDr5e+j>wetD?L?3WXBvmuKh7e>4_jfNJo#O{+TuDWhm2diPYA+xhz+4~80lrjnPy?ixdw1=PH9+*v|I65ZdhMDf0mkKvvF<<uSxT9>^wK(QFQEj2Rt@Q^Sn~WWcv1NcQ&*RUbnq2Ex$GL{AC(5HryJ_j%w|_&~6B$`h%5;W|gf6WwQb#s~SGb@s2o;DPR~z!t4PdKJF3z(vc6{?^F|9JEG_pEjKYwC-yZT?}cN;9F0Q2#Bf2Gmub5h!^Z>(kK>ePcxg{>Y7gj?-m+&<}wr8Y19^50vGc&qq!DJzwW*N342!m$hp6ra5mKZmYn@L4@;J=d9HaFbVrvd=Fg!bb1S`KpVO5?H4)bbMTC-;3A(+H>1lVJ#{fj}=_%&1nKB<M-a?rKgBfTRZ2>)2sbCSMbm*uD9!KwcSd^j*hPfBiHt5h!d-Ov#r<v;y@-REdfX$S0ug3i4>xoNRL7SKTk`W2r`37Y5Sy2)(P}yj4bDahW=3F7A<^uavQTR<5PYyn&ludyU8yntgu0lWo5$`ebjWZRw`cGJ91Mthf*?y6Nexdh9N18FBL0PFybu`Y_(1;6;pMe54L>+CGIub{O@kt>-1~CWP)A%m`a^Ho<K(X9~Kxr6Q}~gZWZwTBZ3i7oTtMn1#+>7Vm1?PJRPppE_rf-(kIPzK1?VONK&bmegv${4^v#Zuvp>>jF1XZ3ZPCZq7ecvq3}T;sLmpRlwQzOO&%R25I_JEQs^SNgnZgc!+yn|GMjUZjGYwY==mw3=BI;{0SFwV%<lewm7iz#nw{y_6;c>Bt7Kj9^rGJn=kY0#os<pnZiNRr(JehWFrrRFn>)UlenlaF{-nX#t$z(G{|1$ZsFYe4j{pLLAOI8+3Wj9Dp-?E3G7N@fee?jy6`3MQje=HC3jqy+zz_qB01SWxK>z>%06+rZ3HhoZpvuI4vzwbZRTCH!EFmD<wC7zCSy@-?D!3G^Ie&5nP)w|>#U~kV7K<3&MqDJt!$U(2@KWDD*^Fl18UW263pN`OO?_Rg7&n)LaAM2NBYFvyfxtQ-d|%^w9y}Z|rfu9A;)u_=Fxn$mZ8lzFA~Pu!y5cCsycamH1f$>{khJNsGmkO@5H0NO5Q43+PRNU}0Z=bt$UgmBd^s+qE{*5T<W)LcGZ?wH%djk&2DJ|==b{U(FblJ;Cy7A%PiSNGcO~h2NN5%5{L$!YqDL=ctCDHoiG>#=JKaaX*6QgMrUWd!imqZ`oa`NxZFiZ~LlT+C-UDJ>0_GcMyIqHYFgoD0F;kMlD9yVGpeV(P8GQfZzY!w96GM~VfKo{RaF86CUX59;N`E&eapg@<j}}B)z?<=!IRmOl9L@ho4v&S^>(to%bpnq?NT%FH3fMXf7X@k$P<{#&C`MrA45%=InKOv47jPy&7rbM2;U0uY<TXnUbMF-}vmG_BA=prDz9ey6ExF?gleIC_97)9RL@s!c;Z4Sg4@2^hOUO`8wWNF%OuH#1tSAJ&M7I_I|2;*fN=CKl`Y1FUXeu%mTRLv8cv~prl+dPFT@W#En`1|B18J%x4_dwu<SU?jD*6X^S9^5USsPEuD+^V|R&c(})1z3h<|*Ch%GdKU9zKP(9-&-)GIi+YuUmZ*R|;=I<%$YK7Cl`7H`ym!L09%<%03By8kb3OP4UToLv>STEo~31L5Pg2m^7ROMKN!Ccc}dcCq@MogG(0x_A%!_EczqO`MgKMRmSpD$uJ0}L{OolOtP3CP}B54O`<(nCv1Rf6`+8nRpf9!qkdP~0_D2b;nVR^^3PL2yu@kI8PZk<Ug}bpLqU76y=|8PuW4tee!^>CGyW{!7bhP^2eeCB$SPWgYga%g`p_DIc<j^qGIzsZqVM3alNmAlCE-&Cq}4^dr_@yg`g|BCN(@A^#n`#98CD7&!Wvye_-QNBPY$S#80UOMO}?4}3Sej-{IW#;uV1=J0_z83V{tw3{~46{vkqOK-l6k%Q!FEU5B2AvJV|Vx_?31K{EPj9gmd*CmIz7w@{V$OrUoB8&Zv-d1-T~Q5dG`Gb7;eNlRRn@IAw#INA*_97go4&zQ^Uk1iD%xrjo>N+T6PV3hTq){oOL3y>C4p52m|Mkat6ODdhcN2-2}lP>e=AI4Zy)@8!*oajBtUOzJmLfr|fk_Kej*&W1=tb3wMvmKUHK&!~vXG~*-?01f&zh}G735|eNAY6l^WzfBv}J~PDgOqwv~p;?h};qzF|8+ynE3Rx62DDE<d$h;mcn=M9jC0ET~p5Vnr^`jAC;`(Ni2rIy_hMOH=h{7F?3+C@&6;nXBGYHrMB<@IIdgFl^!+Y)|v%9i?cJ4c+7<w5jAPBs2VpH>qR(nFu-#HhdNrJ>a#<HedIBZ0@D(eWTI?HaX?nc%@BB0kSLIJ3WlpW(l)y<%2$zC-zj0$6QdEIkiu{hMWx%#9b-FD6}(O2<c?Ji5ul7mB<E=5K2AiI{pF*H32Z;E#9AeMNc5Af0mt*PBm=NpJv4;4{Oj`WDT;!278KsbyNe<m5lVb?7@^64hh<AqUlTH`e=6A(sm4gfUQj<3({%c(Teq&ShLbiFN$zxJd;OvNSf+`t&aX77u;xBy)i<%h;Li*_D-fA7JWP%vJDSpA#)ryS|rlWBe_^=w$YQ=0;FE)+IVwcHptf<4`lU|O!<2A=~iF%wZqsW+LQL^aeE7U4`j1wDZGuJXpi+4~I!IIi+{rNOHgln>9}L+1Opg+J)Q)p+E&$jiCqX_qkIW)%c$%t1&oLofD7iuEcV<lsIpqQI&PB|Qb^@FU<35;8Vi9f|TAFtTxDSwFX80m==1u?Z?j^pMQH3L|rjiw@On@W{2%SfY%EKg%;R3hi`46d|DrTdN{OlLik%3mf{r6x?R9?<Gx*uQ=1p@Ov~3JlHr(Rg>l6nUgoL^+4_f0t6bYqCWA($>3RJ^k1L0&elVrfjqAd3J)PZh*8u+faGWrmP3JzNoOE_r3yD98xWxscx2=xR=f*@`J=g=ne*e?j{tqLa0kWr$H7>^h!80+3=C`XVuTIs=ahO&>1Gw9MlMl}Ylf21p@lt(BZ9k!|GU1rH&vwlE0GxqbkW}|Vyy9S->+lpjH^R`#o-#7u-QT%!b=|94?~i@h|1I0%c+C&Aoo=rH6$lOE0{*Ylvno~T~NmSB53!(S^?1x&-Jm3lP1O%dP#O?F<Sm;j8wU)d%X|$cZKX=$mHT5#wgueRK@BxN?NMme50!Zz}6^rc>0#ZnUxBH;b^;rbp>-t>I0u0bbTSNmi^H-qCpi?8py4~MBXM9by4A*6v+BrIQt617f4KWemN>SZh=VM=NX8gd{C!P*d~4qqz+AL!+jVBV<ND&{_<}YGffylYtApsa^bY43xOlxks~t&gHSD>&{aB-9bgcg^8R`GwATy<gn@>Idkx6VF*h9_Ni{oKh7rzKEE*aZE#0#(g#s7b7gk(}s2|4+OGh$btyH=o5Ebt4K|3Q6qyJA!AldB-5l7MmUPJv1&Nr4f4jMv^g^mK4@Zt_`x9xB&aQuO<7xk`kb?5Qed;G_p_`dK=4s3J+@RA<%<5}v17{@Rf?viyTP6CYQNc4v+%dP7#UD{N3!TK&l$inssn_|=b*N!2`n!=SP5(D08!39Tq&WXfr>97J}c5f_64Z0P@b1YdQm|$Y*NeRCms7Ua>Zy>~hrd;mk0R2dKkD6;$eE?~G{R|pS2ew%@TjrYa_v~nGEHof28iuM_TA#DSj^kXZ+_vsMjn!NGW8wBr*^$>L`LnWLW|AtOxf^%Hxj|+ReWJj={HbGeD^!hivg_unZq73!w)uKwNaU8%R$0hot}(BmQ}U+sG15Jt9aExm2q%mO#t|Os2t)BR)SBy&kvDi7V@lC-=$fNwnXOwM5<?Djy||hpWMeQ2lCV3x8!73TZ(%~blxcDEo(~bYR2_O1vspYa94EroMlS|efM6kaoB!|x#z{$r7J?Xf*On;TIg8V1JIsZAIEbwUccu611QSboHnq-P-^`x2AB695DSZ-VAMmlcIR(6Z3%^g)h=U-5geDBUbt3~%#9mSTM7O)SJ~eceRS%GY3kbusPU`)StxjHSF>i=A4@=tWap6L|8!mX06xTCCC^!W<<C*HRme}b#K_|s%KiZ?ZNsWEh{8wsfP+ZLfu3<D8j}FiUqR@gbNsE<C(XrQ9#hlyk(uLZAhsxnKrskF8G0>)1bm1)w*{79pa2dd&W*ef#Wo+|zL5EzTH64`;c!S?TN84V~nC*?)Il}k+-5}4?mX>U5ofMI1ZuiPqq?M+pmQ}M!x0s*kM{wi8dRXLYo8pJ3SdsaP3-9T@#iAODbw=oo6(RK(XLh&@inN3aOIT5W?keEaFVpNbREq`KWWl`gA=j*{$`zs=G)3)bFcMeyYnm;y#S&6krqym0>)W$&Oc$?rZ4?QZW;RQa6(>|PjfKwoW_%PF9%kcBW9-WnC=UT{H_9pO)eU70Q0}M*MnW?Eix@INTkk~`l@Ash@WaIndHxKU83=IMr4ZkjyzRC961SZZ0P_9D(?AKd<Z9T=s1I_1gG>z;3KAD3w+wfMAQJjOP@Odh(t!|yH~1+NI(etnYHE-XlQ3ePI@~e_(UoWg8`H^{2!0_{)=)i6U40<L`;fBA+rrt*{|hHz{A5TcWJWE+zUr=ltQuJ5Cws?44~#UIg)SvJnsi}to9th~VhFMx9@vZ1rAS!YE$cx%D-|8!Cv)Gp8bvCjZu@c5gc2K^Rog_!C=R(lN_u8DT3Pm$z;;$+7NrXeit&msLQv~fvg7ne@ZG*qd;Py`k%)$@C5Xmo{r4r?9Tr`bhdUdF{QM|gU~7RM-K%+Ijt_GhOJ(rGmfFO1({_Rd>Bn}-kdiodJ@O-<RC~eSzek^;rUKHXGLhuJS=3htF+#46Q)l44O*5V%_h?4k6cI|VCUuKCAa?+Rg5axGdD4VmPN1O0N3OBwMGFb@^uS)*`|fc0bG?QdTcz@gXaQ1vC_@-EC^R-n$l)Dk?x7I8lXw(y3s@+?;gUM5+$J=4UoRb~>UP7W1syyZN|;5sMP5;AQU2Mk#lJiHVAIYrYn%x}u+YIqt2YIR(I0s8s<jt<#%`meY?dBG^m)16NFmA?Vi0rUr&|10sLT8n0LCQW1Wg?#RI%kB@40X_r^iQHT^XnA?xGS8w~jOa8Krgph0S*sTVfz3v86B&h7em;v=I4CVNQ8tlG{giM)c(}`%U@B)%z|u6-@?VGdr8XeJz?fe0d#=D*cn#>i*f6hqP3)YbsPkqt{qY*;ERR>uF~;3p}2~g??TQ6PU+W;hzGx60Hu^KGa`}-u_(L7|9QwTICsg9J<LMC*_&NWO^Q8OnpH<%-w;-6n#OW@ssj3M((XKL6KkH8$L0C=MClnC`%@x3jS`CG4kSUW*-NNCl*2m!%7I`P%C7uTYFfkq27;8;aGeQPO;h4?2Oc%kC>&URg{;GElDgSY-+LzfW%~Vd>(vDSV_c<dcQX&;GrPqxv2^Z6xbN?GX+6Hb8)&RWY>1etoPx@-b+woZ~<%h7y>XjH*ce77`se$&Da;|dxVYA!>5TLd>^~r#7n4-648euv2&xb+TU)cTpjpcj$ov-vMiHQX_<8;DdGJspunA?Dh42@!yb+en!>44Kv#U1gVsVIa!!01)d2>z#$`7>%H5}9q@YR7!en~6<u%>tT%C^kBg}<^nJ3@F%MKwU?uZQrBVzN0jHT_y;*Z```9nAwH`yi52^em!C(el~v=wuzgbd5H9`-wRYh><PGrN5JrImoBnOdVPs3xFD&(>HiSYoDs9jIJ9oG1F92&<EF4U6{JCVqGceH)nTkHx$}q+h))th$xhu!d-$5`+i8r5T={hRezW3?d2spe=FH&&IPZ!v`HN<G=xZp>|c3I$;&ha=>H<qpsz^reH2{2ybelR55sEo#rrx^~$V7^q8z7ag|?{dSC{9Wm)a&qW|d42vG{ns-q<f|4{gT6t(DAb>Jlzmn5#afmg+Z{V4PomomGt*k;*^bsvpO#7E$W;4Y8@Y~RvQMv6Xxz|4Jax5fR<q!|NIFPBZ>1A49fLcp}bL&BHAB=bj6eG>xuqlOo2>aG_SADy=;*X^R~p5mq`?4k(z>!ca)pnwgLW(?1jvta*5y{FsPFdbSaO)X|~$G$Mt1itPKF4?X1xUBg6ArpyuC=0C%OhIOn!J}zW9ZKdUkD~^@D0*}Aa}fnQ>z_;pf|uNo=aghS=Q<88)8y)Dy8y3C9sYPjTdG*CD*g53;XCbwz)={2b;tN0#YKdS`$<qf?kra!D?#tNzVu*vHwN`kgqwqGa|ZUP3(H-(psx8+zLntKrry0$x1^|&CO=fF2t}r{Qeb5^IBXIer+f(H4_!G+8&4ZFmws3U0;+@%#n-iwQG;el!Zd!G`~UJ$!<49CiVUmP>i`{1NX<h*-%hpmlA|5m^I0nT*2o3yM4xOTf1M8ew6D@WGg0)HP(i*B3vVqT3Bi{SS@9mCB`EH-;7mGtictjaOqBs~6<5R(1IFSayWzn@Fzp;0vm8Q^@DSJ=h4H<W^C~U=h$;qy?~AMrM`QDRIwlIQyL|*;KaX)(7rYdH-AXZwHPk)N&&)ciOC{5dWc0d=7iFJpAh2K9nNmy)Yp=gYnD#m}&@%z%mCVTVLAdf12CHJ=DkodVQ!$0(O^hQTEJ2jj8LOKgFzU$__yK|RK@}r{E2em81O|CKm%~I#jO%%nRuW;i7+13;1GmKhC4As6&19v2Db~Qd9U?vw!_Ry9ac${?lw=({M@o~11=mk$r75;R^By`DN_;U@2>k+Hbj(sX#MecG$dH=wT)swZJ0FF!+o9f0@ra=J?;Be<%wL&f^OIiQJ!x-}`{2336+>L<5X*xJt%^=qrqj)t>Xe*MWQaJ>1gm=ZC1hqi@xq3A*Tc5E7i2b;z5Cy>EOw8jQ|+q_NqXbv_{37xOHTDA&SH19PY0ZP$p!)iu$vnkYnEG`tNuKld339v3U^I$cj8|RK-GR20ZMfuo&;Rur?D(sjzGaIBTh~`vCivT(b``!J&z;g+7T+Bqv33siO=!L)h@S04JZ#_1T?IMd!c>fg1Bv8)Xtd_%s)Km+bS0sv=KsE4G_P}-5$_R2Q|Vuq_nuiYDBB0O@L=GfSMj5V<!{2v~tIz-lMLhuFMbUe_@p|Gcq;m!p&NPl1o=WCu3fpCRJ-{;oP3)W{Y9g#4im|Y2-i?3v)jqdAxHh-m8(4)XgSE_k9-eW^vB3vHC9L?mhW9s7Nr&ELjL7GMh0fkCN8P*OElAa2^#bw*xuNI_jIAa#Ev4U=TVpk{a<c31k85aTt@t{G*upZ9^f#5DUVrpmhCV*LSeaJNi|?vH+&geDGXyaqV|kciO^n+Z`r`8nprw!Jx|8nBXD?E@cBnL6AB4=#^5#A{sxl@-dyod|SxUB+`d?Abb!iOWC)f2dvn1J|Qxq<|y9%T*LU_bhm@Q88NHZ1rOHHvSO31#%-CD8}E}b++Zv8bmX$Kk7^swT{Sh@Gq)~W`biY-GPIHH?|0f<z$nkONxFJVC3)mDocJNJt|+2s1m7$JTML}aEh<nxKM}7HNBgq>?6;vIT$G>Nerb&Rpx{jPWtN(5HG!FdIh+X#thY0UpijUVV7zgDK^|>W>BJREsakdP3(H09w*X`t)FPlAc9p;~8lX_j*qDHJYePyz?h`0sMW74-NbrWdpT<Q2(*eI1XkaWl_W1d4L<|7}XhhZrQJ1<Pj~`0*#4if~^b?u(K{B63c0KvdW6G_F)IXY!Q2mKIWRDQ08du==YGftufz(KsByBXnJT<15Gx>Kg1A)ZO^5gT$b^R484+d|<Ay!0wAuDOOq|HJY$#I*=?6TwH8c0^WhIQRTlxXKX*%Ok4g-J@R>*LQXIfl+(?mOO1u=%!pgFhN!yo1wZV-VsQ$l&gQqY=`-zM0+zK*)4*`g1%t%FX2&YN9|(o+{HTcwm6knMJi=O(Yr2B7lL%D^X_S05<&|*O8SzzvfC)!3mBq;0J)*3c&p@#|eENDuqXJtz&>*i6mk{X3PEcHupE$0ULt@K^5?99gdB^M-Ep$xLJ7vqTj%I;WXozP4HlSug?)1k?9$FB{t=yzv?iV$l(d2ghaucWCd+sM?^)1Us7=)x?Hq?STSIN*}v^+fxm%)B=Y^iJ&#_3<xKYh8zeE*)s9bWj{H6dCvsY2P7)yDwUv}bA5zNRnCjmYxL@p7jF4mQcDvsNzarhnUwK&VqEUAU5Of4DkndXw;ix$_1LpNB8UDq_xm6>7@F*ko#E#sCrI_nziMj;vPd(X~CE0FL9tIp_7^M~<_XEh8?&ppovuT4#a7S*4@~t}z7A?oMEf!&yBFP5hGdt?!f1FjlL|C?qkQmQwHwe_%HD{|f$l?FruX4`tKs#{IE;ZM2bAuQ=H|((*g!7LUyDrfR_*1i;iVRBcNo%<sEv_}~OmP{mfn2^oY?Y9xWl-ElVzB`1tz$SkKfv|AeFar?Id?ybF$?MvCos#ZHb!ZvDJ5Z6$Y<sP7uLmEgRhjbBGOzb0kea!Mx{EWE1N6*t&dqZKUB`GcC!Jv+?c!ZoM7QdJhGew_tQ$5nsgRB+6#1R2xcDnb{bhu*vO*VIDZ)<Lv$&d@uNCv!aYv3O;VEG8|asdD*)AZGxUym#G3DnP2D~0Mb6VA9v#5|<UDEKaB^WB=_~M6rE>6~XAMJY5+b_dU|F$tjcf;lZn5mcQZ3*mvHBRig$nEqg@<>{cuC!9pGze)+g|e~odDHiI#%ZeK@})iC_WQO=!o~oWKL*{)|~7+WD!I<=~$!{H9d@T_!brJY`@s6k>Z3I(NR`i4K|@tA_0HM`X*%@7##wue9#kgw0*Rf^htv=N%Q1!lyQqc_1MwPQhenBOc-O?$tqp0<hDu$$N|K*OIoR-__V}|UpqpXz}R9^*kua&63e;igS57##M--r&rSrho2(j3>7oq4q;K5eurdNPF=VzCWI?(9Q17&P2-ny=qm{mzpMrYbOPejD#QIx#n!lZVq?cZ7XRJs^6*Aq*2G+V;MD3<xV>r<jd})X=GSfZilD}p^gLo&y-q618GJ(NOyYz2(VB20<g!`thS;gENwtG4kj*}j8Yt{`Uq-e$(i!k4s6o^9z%Ed2yv)9sIa}sxLD;KoZ+?D?i{m2+u*tT}U0P2||KnKWhtDIOoHSf$~X^xz)dWHILs>(S$fr;1-#eZ(x*mdQMHtrIh)|TPB3NxQM?3|HZGKF53D`B^rIRXSjjZc!h4tiF$nBF8&O@eE_w~Kojo<&9DWxPZn&l@{Huc``e82*{}4CejmNnM;j)i+cU2bNFhFo;Sof7-#5q=K^N-Cjq5-G6=oT!lytng(q&c(zE$%cmpXQ`}|#EbLBQ;>&Za@b}#zhp_a`f0!zviu+Qv;3T^!8id_vYvULbJd_iU%_Cs9_k~WqI$7%qRaU1&<^$c2%PX&3W605>Hk?T*yUoiaX^8GnA$2$2H#=UPHl85U<Vn-SkaRgtMR+MCBJ}C0uM1sHz?7@YBEGjnLp;uAfz0A%#Su~pfDjioC^5EqW~f-mP2Ks%slGs(TLM<?!d6J*3D>p$tMN6J*s1h^d$UymOq69M9$PB(<)}h{N=!bHjv+zm)DQ5#4`E9EuC*(8^;SYHg0uwQCEhN`QJr=-(qYZ1Tvl5v{K3U)S?!r@uvhNvH^1RwuCRlSJJ;*YR|K3`Ye3@Q=VXJf!Kmc=hUO(ns5olu!N`oiUq(GKR(SXu9?o&{0<6dJcV0S?ZfyN^z2#&hMo+joEs-A!^@I((FAbkaM8uJ~HG3xCgsn`V<r8}#HhoeyY5C|PM*nv;-bJle<sw#I`+v3WL`Euwr_vl$KHX}MeM0g0zL?lIyuZ|X4S3{$`0acE1g?p<MntMyG5|~~R`15tEP>`LEz);KiSa{!ODIA|t(<p;`uDd`Z6|-6C=>!?JQTnJiMspY;Ea!<ATCSrKWl@x+ZlJ7ZM!M3#N$;e4dqsh^e~GOw7ji_vNxwfokwlgZDoo)ff7z-I%=Ct5R{`nSv|zWu9=xl*Mp3I8O-T!mGu<IhEzWHjn8WPYI~e$h%^(s-$XEzw6!M}G8O2MtDKxl%0hS?v7k7h$e4i#DMrxptGB#nME|WW=Y$j*5f4e;%?c!ZJ}~1mX_BusvW2o`<<1=_il*i*daH~Qu_fjl?f(5+7iSrlcez1pG$g)xs-5c#stLq$Lr@X$-nS5ZA2phg^vvZH#W@m%N}lA&`&oB6w`mkq_U$G<QG!GdcNXLR(sZc)^!JeqW7dK;Z0%2u{*@e^_6(3`SHHXWY1!UXoF;ACYMxM!G`+y#$1;>#O1wz&jFT2q@V_T4c_N?7yx?~bl2d{_z4P7(Z?_0H<0df@W)?4XiOJMxxkg*-AC*H;*7a_xSwM|~2R8=_Yyh3AsjIMs=HGv+)s<>x5#$wsvA97(jVT>PFLkv0ztX=CM<xQn6<6Wrp%POTl!_HB0Z<SmBh~|KwN^to2?f{c;J7z4l8{q!P&|AZ9hNTO-O+`~(Db|56PRG2L-ivD0A3{Sg%N#_xXVubeIdX6*+p->rTnq$`_F0LO#l==tUhc&@==f!Ti~n{ubMF9!p+`W9L<9vhPoc@>}wlpCj5962oT<9sMdwAW!Bfw=WZn!Fha7<H#<vyeAUGJ?V%*$PMn`GieCK%oBGa;-$6(;7<ahM5TSQ0z4F_w4UjzP@HHcn=Yz|Q3u=rvBfy#kWr3VXuiBe!7dSA(H&_k~L?#TOYyWzh9nohEJb)^Xd{TeNxRix7-o&W<CYLbT3ea2FhmA=Ii{?zwQjuj{ym-O;$u`Ib*^Y2dXrQt{qm{*Sm#oo9%9MJN2`CQK{(@y1EFdNs{*o)rihH#qy0cuQaLIvzE<0hEbUaM$qtd{?1xY;1*Xsul9#5UUy3+;`U6dwjb2h1QeTDW&Pgi|$nDZsvY0W0!b`v>uA9hy8!;wQGw(2~B7g@%X1t1Pi9|g8_rcr0j5>%W@Dd^$2oL{mvAQNs|vL0rfjW<6;j<Nov6D$qcL~UFq!1u*l26+-@S=Zq8t4Ru}IAPh;Rb*35wcJCQ3s-%BYGnueTt0z)5-mocej5UK&5c9WHWTI2NY%N*yrO1xM!P_^BJ26J-o6~PT4sA4iIqjyU4+KFeZ^ghT46qldW5sc=iv)PI?*f8vBq-D>>$t^X2vS44|e1r0iw-HJh-Pg>@4}5m=8_dx+WMTSQ~C)c(wE4a?Qt2B7{7C&bPtTP}7?p>P50J_@*V-egD|V#vOaaogh`@FpGh8=s{e{TVT3*0&M+3!O<u%a6*=zOIr*nzoJTdKZDQaD7p8~#N>v`C}SgfZs<PR#MaOUoDXHxqYx-4=jNVFA`EM*ZpglnExqRW-Ce^fUT_wVDDob&3x}7X4rYQ;-Y+Al9SQ#A0GJmEOJBA)70juF!K*R?kdOPAx~~tfK!C`Ix@H?=ubQhFBK-fChKO9ss^fNH!J8Ss&x9*Bd#mk`oIq-gxQ+!Xc1<oDtqR~xvQ|p{aiJOfPF5Xwo`ZLob3<4T0kiue0w!S4I<31T1nRtB8w*mqp`&rXH*Z6b>#20BwZ34%@{qgWnjlxJloOc@ojzl#N~!t5<i!U1VMJduM8jW};?Th6WEX6oQsi;?rb6Ij*?pAYEAJ$*0B3fVpv=1&#f$a*i;{~KAFZ*~xrsOI7?n;EoMMmC;Q8^Ga&*hX@MFX_3y;mcT+$c7#JnqQYDM^TLH3}~+mKyuf>(2*c#kVv+*U-0Cg3U&Rwx6q8f!E|-nAP0N<JmWLc{|<FYR`!y>4jrj?|y8%YuefCj-?+`4Qlym``;QVb>=^v{0;y)RQ2#^Rmgo#xraYdolr8al&Kwoa}6}5*OWZfeC`~40Qbl2xF{s_5Q5OR?P2|0lGaM^aVH<JT9=Q^YN?+A1ffTG61XK#G#-rUr$eI9b8Znm4>p`93|lEF<st%9;IkA)Gc9i(3_V_5Rd!qC4jIp@A|tLBF16G3>doDIlqLM1hQFU%?A>1OVJZoBd1ly*NLT2TM@d;i>;?81u$lo=tMq3&{AU@hL@-W7U1Ribme{LyCA4g-~!1bA{)2hwz=`ZJHc31#~^%wnesi27d6c;rFRMN<0o8_J>+BAK?)q^@+Zw@JWqwnIQMW1`X1RK;e`P^qtaAg<Qs3FvtvEfj?f?$wHH&RSTR&YV>xZ^ucUsGbfXbR45tjT`o_VMA0pPYb6EXoObPI(4;fZr^=e$DC!OLo3YCjjFjo*ze2b%QdOU|iLI{31y6n_w^f|KUovXQ9Y@O(p8~NC4>r$|qEH9;-C8{#ffF7Yxs0u_IS?gROyWXsE?Dm`ccKnk*SA7zuJW@4+tAVlX8%@U!S&1XL^{6<3Zfy-yU|z`e37y-OJ$?HoDH8+I5W^#an@<o>((Pq~7Vq?Do=3G=b_wyTB+=c3g)#8iQnsh{bQqCeEjtFZpQ^VdPKvwUOw&NHMN0!VB`J2YV277-sVnrAtV}mmE5JsMT%DCRD1=j{d$b(+&SAtL9I>bHx8zT)BlSCJwk4;hn&-4bsgO>Vi#PmC4}~9#*+_&DFx_NM2Li7ja6hJ5s#N|H<d*x=aR|DT1ldP=;|LY!uC}*?w!v472<S~IhR%6htswt987is`w{`}yH711Q#L;XCXE^+XNS%GKNBf|h%@x4=U{vjK)3$BfI;1425^%DnYF8h%GRDjcvdSdvxw~>k?<VOh%gs-1X&JSqHGq^CA!PPjqF0XLVD{g=$xvvptbBck+$y~O!a;Vp7}774X<JL4GSU-mmF9pX6(#p{W+Cw@uwZ*cP6|y4!6$PjtRi6v+1pjES8gY+52TdRWorm&TWe&5(I*G-I1xenCG_}y3*6-%y)Og2G`<l^?)AR8Bl<}D#RiZo;dhiAz%^hBNoY9kv;A@nMxfR;>FBryU`pzl5mr9AS)YfHf<pL+@cxyz5CAHs9TO;2jbdpyMF3_%f6xCYt1ASg5C+E~fxP)%2eAkFF13Q;7j$rWWwWC>67^-`xq$L2O0`eLRYY;&qi=!@E&P0KVPgZiys}O)4FR6J8S<$Dh!q;x$*gjhBfkFLPZB5$l0Seejc|@C(CFTSMurfujg>ZRDgX@`q(~ep!o#eGKmrDiN?>z5#R_~Lt{)|7sV#An$tvIM*}tJ`XhI=5s1@3t4Xj{agm36n(6GQPJ!504j*RcJG&QYaxDMaCoecI>c~?wi%n8jo*7?M;Fcs+(Rugpbo8%#1l>Vq-w!}!=E}s5Fu!xggLRR5EGUx)>V~zVRq^8BGxkbVN?1X+vlC4&Op9T6hU|#R%Zeew_uJh-vWS;EQS>)0U(<ZV40#C!Sq9t-o7%_zrZ(ydM)wb#^jd#4OGa7S(2j;l}=*6z;Dxni5sNpdFq8iighUresYam&(__#t(B)dLYmtM>*WF5cxtGXGnf3#PtjjUIAtJ-Bq@}W^-B<m7SQ-h@hNH$exqE=5AbxYN5$U-bPy4#{4o+2Bf1Dh=!t{VInr$!X-@4$AU0}<h|3tnlWlS0<O?E#V_YPFZ5Em((+@UhfN_aCg>U30Kjd8rs)l$T{pc&`%!U8w0x5!~yW(4!UsK86OrY985mU=rP614o!E>jEWBiodTKkg>d_jZFo^s?>}`Xyi0%5G}DPcfz%_x3h$7IR7vmvCe21bGdBq?Md>J#P<G#C+u``SAv8eYQbVgZQ(<WJoYV)xw*^JtpXdl5N1MNFWw3_f@w!lq&|1}Ru+59YB1&}3AUXh2N@OrQNtf+;L;8qh=@Z}o`}@fCifaQo;ESK#H?tnXEe5`;1Um5EhPt{nLE1k`YzP5bVn@9je!d>dty6Bk$fwbV1y4wq2$;nE0<}6-ReKlW(NEftSDd7)!oKLjlrUF1JoY2iQqs=^}fhft1U4~lx~s=oldoMhfxwpwn2zq#a^h0<2@Q#(f5auzDg+`01^(5MP4)df?3-8tPJ20s?aeX(M3+R2Wt(To~Ub8>izubLde-2O#P~MfplW>Ru6ag5;j!pnak;mh-=$_Ip_KvqpSZknNiY*pkypuAwUM$c425tx>2Q*5i0UMPq@N0KGjYYe+<mL($jdM&(-7I4S|p^xq~5(>I_=;M!@e~b-4xA8jL7YRO?(CQUO5<J%*hqnVMp6+`vE^ak|!M5M*&EUurW>=N&wG2grmrS<oHKieg-a$ejcRapEr=rAGA#KwNc>{5n1KQ)uMBM~eu~MX7y&ymSVpWwF%RJHW*S+-djW2*xFOJCt1&(c+ck2I|yB@RGsti1LlC5UOzMB^UJ-$MRyA!jwYVpNEk(0lqfrYLOvvcIXh$($Z1w4IZc=D;m&z!m(7!PzR&<fx2GYkX{uAGX*$1x0c3=MFT<@t51+l>zq;P5=m_GsiK4x5leYfijzGdH-#j;<Fz|Sj>(C|;{-Lv<HB60yFh55HY_O??Ky7zy8w)uqAMr!__k@zH*vD3T2V&e9j@zVWi2D%my>2Pg2c^5(8T4dOB?QR?_ySQf99&<P7#Rtj|G+!it}{&jf}5LNRb$;shbv~c3E3txSu<`Bmc5xlndDDU>0<nEs#b$ZcKi=PAl|VGJd+l8xiH14lsjX<PibPaCr$Xm~o3zntIa$g-yK~TCHqr;FD*gc;kASLgKkjsAN{L{#O`2Mqyg%+)#ZErF^Q(U-|DuJaj2;+NhmK+*BEgR%2y?l7)K;WfTsXY$h(NK-uo%=c=`_aG@wfij0f3TZm^`b~JL2QtN@%Mdb{zNGMoE9xXPlxajM@V=Om^<y1w#da-}xOV1x}f}zur;N>e-XVxr_!=&pHvylV;7$TPHT$(L@V6k=89gYDUqBfDFODcB@P9<QP%@=)}2Q?eT51-~2ii#@i%<x_U2#fd-FS=FC<|qUc33lRe2$f}`3B&&ABGhnC^u6R*^_t^OfmShj9{nJvylCULlY~ZZ3^v?K=}!Lff4}*ig_M51-m{cx|NPEYDGnR{xL{2|xFH$&x|+jLmGv8Ws;a*on#QDAVgS)InNL-Uh`U<aj|0{A<xx1Yc7g-9B8ogIJ(yGhA|Xn{YcUaXa-OQP3TCGcED_TzmmXk2V`9KaNwQY?w0anDy^czv1>mO3wD*L6M!<2F`#?4i+-UbVpxA5NiYul4JXFjwYCZa9w(+Aus={fbWjqD@iiQA}0Q?hqro>L=9LU*m;(G_5-k+nd5ZnhR()h^Vk8_^H69l6CabN0SjU0}z02$SZgl8vwPx#4}Y9UQn-!M(TB5k=4o4c8`a$Lx_t`;1*#;5EGhXQM;Fxqggd87r!Xw};at0&VPy}$D<pEFmBCf!mb5g>S$YV^bUD^HxciaShS3a}LAz#4{`TDdn%kHJ8YP$uFB+|Iu4wCF}_&LG+PqdE7TpIrbJf7{$Vv#0T_uT8ViGgAgjtd=-3n0pOv?8GedmB6DC?pCz9JIz~+lls)GG}AJJdmw`FxZ3CsbU%;}RlzUNgcj5jcStsSMwMeVY7A8=0vL&BieYip#x)Cb|E1zLsMP@@Ghfxgx7_&4LmL-e2@F!19LK_*{q-mBNI3Ppae@b*6ZO0Ob!$OATKiwXX0n2l4dqz&!+l<<;y7k61vy#j2_6fcWwKsRRq(A<B^LJ&2H*M2J{YYDc-f)}N9U*U=9d7+k-ISm<HopIZe4aHBbqnpdVDM!jJ7xAGa5NJy1`ZPZ4Hax?lr+tAh5GC+z6<Qfp9)ua;I5YS-Rx(K&p#UWQvSUH@F)>z5>;6c{`{7)XrdECp=(6da7)+Xj*-ahkGhsmj-&X%{hVRk+EvEpA%0GY783#WnDJUg_S%JFiCuvN452ju@umcfYuWcf{Wk3(VU_br(z4G{dlQ|V~GlC8B&`trc3{Y$v^ytm94b@<1od8d$DzZ?D^DpgWlO4q%3@|X_8|BZXAPf=|S28cMk$ZUDwSwGO$ZdYoei<s!3+G@Al8<Rg^y{7$nU5CA-U9aUge_T?+L2Q;iOx&X7TNse)pp2Lgab82W8X!j3m&=aKVK#pQEZ0(auVS*K+Xn#fT0E#wjWW@l;?o{OGQSVhQrw#1U&b*erC&N(h0tE2E3jGX3&-g)9|UfAWa#kQmgG|h^M`(S6tDT&rXY+}P*8M$N}vbmfJjg1HQMP4Dll|cs9Rr~rn>7V$?u&ELsDCuD-M8F+w3}M+tAt~h2YrhwN*c_pGINE(9De<huUkDyyAdV3N(b{C7gAIY01rb!8J26C*PhNcun@`CM;Eq#Oy^lE#5OFh2hY(q2G2<1_a91rwX@)VY9$gRwgjeq0O*~cz`~?47J4oC)H3!p`lg`LoGk$!B?2*7QDKH8(r@me}IE2?S=Y~i#q8ACM{vg;t=H^Ioy2MduO5}A6lqw}|3hPODwC*4vdz$}|nY5>Ea~T|=t#jTPs-c(4B2qxGvex@DL9*F7Di%M|1$W1~;!pcpQzvt#FbFY{K5LdUx`EkV)X6Q0oDtuXrFr0hUYR9pG6&bpxKo@OL~xIj9piwFMQ;F5=+;KJzkpdE=NoxyZIykHhhq9yfc-nGaG$nJoI~#d*D9~R+qWF3K_l06ct~G>%<?@^Y<!IGQyMTA<7<iw&&h0vm!z~_O|h!Y?Wi4eW5vBtfrU?(M3BpT1An2Dar>)m9_(c{o6!_DF2#h<^{F|-#5ZcZixmZd_+R??FaYwE0et2foo9e;U5$o-Ly5$bQO%9;%RBnHMgf>QY+J?UvQV>nL!<NSFA7*>x&Zi2!myrX1xobgH!Ys)AUxV+0+WrOg!E98mhCIzRPH-$EUJWMoM!U6dqX)U2jQ*Pts9mJv&?2X?<LPb1<WBU-C&8CW02<;TQM8QCdbzwljUWj7GlB<PLLo(c~JB(ocEZ9-v~YwHn}kX7j9~bbF;GcdP=UibVxE#nnvst<4&NW_RKx|oHf5EN_P@i5kk$0)iTzPsl49l2O=A#p53e>t6Fjp5ZT<AH>BAW0t9uH`un_1rKZh=DUG??!}{@36Az=a8(xVduS<*~ciwJ%EtE{Qc%R8Jah99|c-A>w1|()E?#BscF#HCsUj&*}b9=Z%@i7=){pGWDHrmCjl=x403HFFcl@2If$Yd)}jNd9LdE6?jQ*?(rdVOz-4_rX)SDVf#h%v$cFbiX0CNepl&7Tr*?v^;9ghRN-kMH-vCRzqRnqd1Onc^#ewR>apmtPdFdAaNWAS^3Ot!1}J15n>YlG~`!+C=4(In5YArer~ToCjK}gK2p+o%Uz>&rQ=>=?7B7u``|Be9KQCXO;uoBs8#z2fg&V&vEGxV6|R1jn3_=QWma&J#&dP{#ZmIn=ol>(u$-ildlRziRFy~9^$#Y5+%6uDhZlB=aehfrtYl_vOt72r^b2ILb&dErCr|OKEmL@lgpZdU(-`E`fO4Mi3B|L#strQm)ZbW?vrQDM%2XM{`f&VsF1<7B3MMm*sajA3&G`D-E;31ny1*9F$|Q_iWUtYi6Wl0&>SnKiC++Z$*QZPZj+IWA8n9IME61*tuyNdDHW6ka&fwaBJYpYl>yNgL669gpRO_;Ssa=A(Yyh0>DtYJiXw}?v4l32TY|-YiZEns;M>C7C9axCKD;>c0U|nd&jhx+gMf-nk&hCdJ2^OdU1TBKrp`6GRr3A^8IA9~UT#EEe-E)hLH9RRiJivFt;&QlK(O;il(RzMqKuq|rWgGZ))?L2#2{w4r2x(jVFG+(dUf=B9(wIFDlUOOiS2Brp?+>W8F@}qT+?4?vn)4Yw}uM}YE}((DmS+D4UA;L&B7n>GGnKr`O~33VC1aU*j5W$mE5Z>cKlLwtd<zDagBvrYfk$2chP`{TV^_lIUbamovt<9FN5tQQP*JX;mv^>#C1x_aF%FMq8_uWCD<-iNNKY&i`2^WiRyf>&1}L!lng<s(_xBV?SP^p-s`{E6srECS8qImQ0)T=3tur+&C}1xfX$cWAFy7oE}^El=)N!Z6QO7OojL{Fo^sU81D4plO*%CoWX;wwCXZJCEBav}qf#~6L6Q{A7Q9{Iq-)n}a96N2vRegzvZDw+*~J@Y!^qKqUg~PJNoYERRM6EF<%5bA7=|V|0idPdx|fk*0;74vaa2_edqyJSw75<t^H%`<fYo;+zQh7UytB@(_U#n+r@5tfO|L>iLEu=jq5#RQO9<J~Vr^KEXc|a5wXU5~OA<K}hVVzkP%K}W3qc8NP$EX9p+v~53QJVvn`X)Ueh@Tw01xh0`#@dsFydyD9G9BoWEZR!vovnHbs7WNxF*VCS*=l4a5VWF_njK456?Z^sgeO&13T}_eH$S48FGuW!}6i{qcy?;bp=g$02+1d5ulhF?zwU>rvnz8mpUSCAX(|^dK|-3=dwAUw#BI)z=`Q%sC6nkk3qnNAAcj+DtQsNXn5big-z7z0gak%cZTz+MrUUdYfhk%on0+2b1e!VkT>QSha1#?Q#jQJAZ~-JFSwOMWT+_ns4vGau8t9pYp)X_ZQi)|qX1f}Rn8Q*Qz!{TaiARO-L%rK;<UaaTY1Acg$OW7CSrGY(v&>er{>pBoh0V>3@Hm{ljCr%e>%A@im<(#5Mr!&zG4^<m+2yrIj<!kH+?etV^#Fq0i>koE=x<W;2!Y<$$S8dW1%h;-4#$YaW?CUki?up)ElA<aa6Vsjg7Yb2#2QBsL%;|*XP)-^x(=lKTfLguF<hr7s1k+B=`PXknxUA9xqBJ+r2O@afcFwaFSZ)GhaA*-Y^kJ@ja=s5bo|tku`077sXSITDbHA%W*rG6>r??00?TaO=Eh4ZK8Fj@D`bq{b|?<^o-9MTWI9u1%&tl8kRsCL=bP=8~^|S0IZBQ)>K&e%*E5NbC#f)56|v*f6eS=w<x?0tNHCp(hK$J>f;E?WAcoaM9L&nW)n)%5xmP206+x*4ygg50geGJV?+XHhX)A5i~=w6Hn8vQ6^wFQ1A#&~^{?wo?}ghQBE-D(esFz*q6Wt$!rE$kmyA7obSc&QvKy6rhnXmY4L$ljsE}W8UfZcn6=iHNtldZ?8fBrI)eWsT5oL!q&ubBXT^B|aX;h5CXhu~voXmPyFb<gx`rPx;jZX(xE-Bg^HElKYnKQzs1)D&x;ZUaKp1`*(FfC8{{LnT{1Q!utU{E_fCaNP`%ScUZViSrK1`RX8WE4>5ek>TphP|#C&H3m)+vIRG+lket2gKanWx(pNg<;uM9fX+6rKd!ClnPRLPu=Yzk;%B-SnTR@Ps|)mjmwlWmdyJ(X-`U&aeN|{NoAaM1QWf_2is_3y4P8AD*W9GqL<qg!_F(3+Cr+rfof6~k}jT07riOA&TUVM^lVV&Q3_KoO6$xGI<d5cL32XM*o{7Qeo!DR?$HJ1KsbwqvW%n3`Ouawb2*oFQ__^8uuC>Ct3lA*Il0jEx-5#q$YnycuD!N3oJ+Da91TYY*l;~J7edp3+-5Qv3@Y0w5U2@VFph~$)d;fz(aQgK_&Q$y-X-ahwu#mB%+2En4IJ}Bx#?2?v*edj1edHvsUIPnx=1~`)g8Hv{8fC35$?Sge&s4VdbYv!)%^LjU1m2`qluc(mpXv>A}Y6~0U#<`pZLY+0Zdc!$U@m0zh23{p*&S>)P_EZZ=5<hTHhaCkFLW8t={C{UTr)XDm&H#=%la^6h?3qL<9@ABW_T9bok#&@XE#R=eWPp_$%9kONix&({L~_J-Rl-h}<ZjQz>mWl5?w7`;av&mE~x1%I5u&NZ_?$dMI^Zuq(LW0>#1rQ)|gZHtv!`q>f!zM{OXh^_D#NqV!3!uVF)0u$S&%dj}9dO*facxiArxQ$^!vt!yG}!Wkd}vn=znIyg7651IxPX>*;M9(!@@8qffY720O$=EFkJ1kqIexJ0`gXxp}J+n&yL-nPDNZ<8ZCzW2V(35Eh4!|&rNw^uBs1W~g3UZg>|dj1jJjt~=VLFxQTq_{76T$Pe(;{g(@=o@E)TvKm}fiX$RGbG)3#g#ph<b#ytK{4O29Ztz#iZtqo9o(5`3S)dKRx``gq3b{C{POj$Ltk!n8BM-dyrxSWDn3;BlW>Um`78EAh4bJSyS+I^dA*i&#ql-1`@1HcNqK)R<?F1gXdV?8|L5#<)Ta%WtM5Izh#zEUNi^vt6JZWQJ`HoDViSeLr0@u#kmy#3Vvof5s?(&rQ$WdrA_N1JWh-|pk*itdD(U4oWfpH`whuXaM94pNZrv48W`&y&yULdCzd?ERT#&&D{>~(<3K4Ex=f2)@asc}H9weJ1^e>a{?odLG5<;ZEhvYSZvVF0l;Q0W7=sZF#`$hyL{jvXg!2SIDagH&%br@I12x)hxHk76R6@2At8&v(Jhmgo0q2%Wh`%2(C1+v=i5#Hlm+|YY_w*j3w=k9vUIc31u>BMK)FCWH<?x+b`{y`m7@Pa>mzd5&n!9|1_7Rat1|5^GoHR#R{_Jw6=IW3xchHB(~ZJ{C|KopddtoGq_4x;_m{aG|_h6Td!-%clUYh~-vJ<Fv2u3Jb1g)hNig|GZE#0)9WB@Bwo5P<#XMu1F!P2<S0Q9Kj1(M>|y*?BO&-lpYDd6s4VS(arQUdo2fU7<7>42E)HnYqz15$A@&A^h+7`teh*BgmCK(%?j7fONdC2`OocF^XuuIcjP+C@=~L0s$$eur~PbNf?(aYF2hWvFhHay-9<(jG4aFu`jE#43f<(a)}aXHTZd}YLI`D{}d&Oc3BLlGffYR#@H?hw27(h?n2s}m=&FvFcLw}e4t|xDVx2L?2Frd^|GeunMf{49O*rvmnovm%fnIfXoO8TSQh)FQlBKDM%6o_wCO~LJzswC@a)H&9L@wQvLFti#baGq9m{1+2@B=j_vi&h8V*Ln0t0<e1VH@pTwK@HnGf_p7ewtgv2J_4&OMOhs$&Jzq1vmL@!sbHDhv`z4ec8;s0hsc!b0D&u1gStp>%TP(Zuqw<vB*Gdaiji0C1CCLu2ECzlj<sp`L^q4R!H$JDWvCrjC;`;g4W!=7+3{ARNIx6WT(Mo^D4Vkd9Ca1}2dqEv)?PkU*u=^U;on29~NDwJt2!8LE`5N<4f&nEgi>p*5%!nwRAW2!k*H5Edd2NaN9XI35qP7!msc1OZ19lbZ;b#m(XJFfhd75C%D52?7N~fM75X5dgv(VdPokKxy|PsJ1OG+4NSiKQIg$<X1@Rg|~0%h#xY<5Z%kR{)QdqKzdz0m^7EEF~8*Aemt^cheMRDq)F1%P@_TejGE}Le>Xj&ly^2}0?@YUfILofI%nrkOX}0}7i%lHGlp?rS<vPeD*u!uNjvdx^oVaV$^Se@kCsCqnc{m;A%vYYGm@{HK0nH%%$hLXhK@|cv!wdE|H0t=AykP_X2t_2r)pGn=Z{Y@?SD-q#9P?J0f+&I63rFQ!tD@<VO^X_iD6bXmbx0Cb1sW`J`>76e7FAh=GnROY`^vnp>9#qSZ_u(@Qp(kWd|{uUvJoU@9R2CZ`4%hN>hG&QMFm<`pP;o)nga`;oKyTUNU)ioIH(hVtGE)M9Ra$IV-26r-OH?1k}LJ?d|mm0x*rJ4WU3b%k6LNuLqDvI{-H+Z3J^zg&+O$WOrM#F-0;CoJw(^u`{uBc*>uU-oj9G!(va-2cll*fxHtlGqH7k_;~Wop;GLCX__m4;5A5~(iX5d_a0;s`s9X;8JpusFYt#u4d}AvJrPiCU3rQH4kwNk9z&}`pu82YS?>YtFA9~#d#(V0_rGqI4iVIEgXQxw4u}HXpK^>WKrw|N#DY=*G?vj$r6Tevd#h~xr>b=FQq(*X>%*p->9$3%nZSnZ0CJ1AQq>-lp3ZjUB2s-ODRu}Sih_7Yf)BDMqj*;%>;;dhiZuJw=DH~&&aNqp4W2MqT)}~KwI?I-Fv}C;>W+)bL}nSgS&rR%1^jrZoQrxE;*ol8or=LlEY^KtY4WD{7VehK5?HCh=n)6g)+#o=TUvpU1L^`hMIfPwjw%#2EoO#S*FHNZ3LEPicz|?HC`l249s@N>$>&K0jE$3QghZ!xrPHF&uCP%)@V+n;n77ld8P8@frPYhAqRVgbEOUJY@XI0LKcDl^7NMIL|Fc#I#~^+LTu~6Z{rwqWG!pskx&NQj^cn)Fb4Wg#4QGC_<@*qhdi7)a$Tr&jCzEFgSa^GQab}5%c$gV;!MK5q*wxx{s@bYSU|R{z0tWZ1n4jQ+4nD(GU=7!M21aeK+whD0H4-Co6vKktVjDs-o^_})`(pL4MpE=TyJ7eehY_mj5Qe=;iGS4mnCDtzGa0?%>-M+muy<w;J<#MwTjC`_uO;8!(9P|CVO2Hel>KyK59_EbYaohA>nys%w_PofAik`!%ve(`y`s~C>u^iOWu?P9h69|00180|7{dAZcFhZ-McFlx0^;J~RDB-ABCCfID3q<k7lc0rr9n+o2J9gQCJFLgO3TLT6St;VzK8_!k-scrr6UC9-<niAAK2PK<f!6~Y9?AZ@{iYoLwG*f`Y9UP$3c5`W@5Zra)ThYd^IQ6o6<7J!zpP>cbNevANrpi^)3L;u0F0}eKcg|Qo0o#2zlcB|IWha7gTUT!SV=YD5>ux1_oJk`B*v)CZPJ>bx&aS4NG5(6QWE$f4!!3p*t|S+!6~Bv@;gOo+N34`Yi(4;uX`VhX|{JDX=#Z6~2Q|qkGx$R@e+gn`j%h*%s*xu5JIcLA})#SHM{_mjGfOp;9KcclpqM?<So}d{z+{<MC&8$<SZL)GZ4nele6;yG}X;j%<t7yU0cIkG)TOu>JpZ_0FtP$Z%`yHV45y|28omUWfMqeU`bjmnJ3!hMI+4zt$hclDt`1?J6kA=er0Eqsgv)ju(n-es*%fkryuar`LlXV(+y7<%MLG*u0Q#qk_03D{wL|ETRe33$OR&dLh_%0t^-QX*}2LP`3F}7RcM!e|H~|t#Rid`qlC@MFimmAWt(UyoZ3vtD7KR|NVaxMC1bex=?}`t6JPI38Lxi5=7``76j4CUi2Yc>S7IEcozV#TP#r!GgLoj7>csCMPLurt|E-QE0ziI_>>88(>Ml2cO$?l+UqOclnJp-8%n_9VnXDem=J5K9Eb=ybqC^h;s--`RY94L(w@{M=M!;yEA=Z+YK9=9BUA8&`5!Y<xuW=`!ISHVi$u9Th`w>hB0VKSP!KEsB|$t-iM*D$aNROm1B5k*`q~OKmS&4Ec0RLcxM(PhFo+Qv*8v^|@o={P1uyv^UWl0EKA=C{!bF*jwPWUuGU=`}xCEWK)o{?}S6(U&2$p5pRrxupH4l!3cj!+=Ws4cCfTPba6@lxJC%I4uK~(n;!J5_3ne1v6+AguU?}3Qe42{X$*|U7aG3@3d98|Nl{dFl4eS^ZDLz73l+;-FOqyng_*zYFx7I|jDhPN6<G}?8?r71~L_|Rsx2Y4cf1Ov1hC_E%gVtJWKC&)S3XbR8u;R?Axx#G9kW(pw&QagV1dxB98GVLWoyz<--qQs&l&*;@c)@b7)1Q9-5tJD8<sL?qualB4l;irHvjt<rz1a5RNJ;+nTm5!KuUTL}UV32bI^{_Rv@*<+gZXuxs?8(=V_SF#`KAd1ZeC<Ue$NNI$P+9}L<<ZF&8KH)P;^g<!q7Da95bfS!{aNyBT=D>_`$zJIp479<Nux}qvp5@qmVxce>k+)dBRgf{*4mP+Zs2Xg{|WFr4i(uBmf*yUwSE!R!)^=o{W+uJGW?<vsmEBd`1?TIK@O`72S*h28Z8{L>-Enzpf?TzAbUX893YuEPajtzM}&(@B1r;RZ=>p>KbzU$65)yat_9{ID*46XnG|Hj^`H~si98HQ9`3;%I(_BiXaY)Btb^AvI}T8pJxjtwmjqfEPs;xqI4H^!0i|%%J%G35nr&TqZ>y+ViV>5|y4&7)Ad|$_5Yw;q4Yk^k!nY%U8$XcMx2y8b3><f_rbpak<*oAOou|$EK0pLg;*k@(AT5RdgQA=gRn2_7{bMo0{!|F}1qyfDXUle12X52O9)aKS+nEjtlH~r=DR7*2+ttm*1^|p+t)Zj*PGa3EdeOE*vPNPm@y73G>yyFCAf~s9demHdK>()!zG9dJB282s<C?&s{qT&b-9|oZFHX1))oriUVmY<wRZHG!UNR&TR7P$UadftJC{U(Y)4?op>7f%4R54Y@4KdnYD?-@r9hZhmZi#|(bXLSpT<or1s6M<d*Hl!73)v5q+>9dbTQM??t$$)i#Hn?TL<*DGjHb<u3q0q_<{QdL+@R+{2^^kbu4M)yt%e=uqA<?P85>v9+e-4fREJ~>0pMFN_a9IzW<#y}F+ej%(yk<G)x~LG&O$CcGQ=G!YxJ{WlJ*RBC9@A-Go%$ba~Ku(rc=tW!VJN65+H^9_2#q<Y5M3VS22b80nQ#bNsiw*@S*a_iU1uG;Crtk@3QJf1C%W#jH=uKh4O@rnCRGw+4+K3|8n~e6!Mv$amk60j&PYiIu20~3?geec9EBGR!b&98bEG^%0c0ai8|($_bN@OZT?}c%wWGj2c^u7%zrLNOI7!Tw49Qa{$-=8X9(yD4`b}@zKTP_-$Few*h#6kg<VRJ)Ox)4!Wk9>C5?~kaHA)9azN|bhhKnqZIBDksgq9mpC@yxYx4opf(NqKR4!c8^W_D!G+Z~=-c=ax@bL%l3Dl7Cc(>7V^JPi`-vRkSIy?uZgAGK3RgeAar-k)h4sE%E*)^MFv$5KxT*s&Z+qXl7$ZES`gvRi+ZJF6?^2{($+c?by1898#jL;am&Hn{H02o+mKpsyt(n67?r(}l_-VZrCMUj*D6nNbXJMOl~XF?x+nr*5?2UH!o0Wzb}8Dj-fJ4+Zh0}L;Q;iA*|lu}AghaK6fM_C9$FIAqkZwu1=h!{^_n~R<zQ9&4w)u~b~73lmJte5@SMc)H?I~IbItUCp07E+o*1xTs9rt~(lj!wFn3e#dKF-MRUypf7iN&$nP&96H^UfHi2=iLf)5_ND!mq0CUgt3$f{F;p~LI5uwCQdxf+3DKvN?lz%Wc1|H>zu#EnfCS~$>}dlYt_)}xZIEyiOhHxE|`0$7>Y?GxeuQKTRC5NlC8P0Ts>9X!AQJ)JZz)zi4R4{QClT2|1OrV&oFE22>nNSR#b*|QF;HbAsQd{%S3ex+029R#_v`sP4BxKa8ShZdtBcI1(a>e=b2J5Wu#lo5yK&d@yxUaL57q<#2=w7IN2Ooh{~~)*;r=R7;-;K>{(`WY!8(ziX~u2VGawy=L@b`Hv<25Ouhz%JYX%Wx#TVwfwx^zP06Xd(E%Z}cEe$r05SvR!IV?tQ8<>wTY+e_A2;c7@bz#z;P+d8`rGW{1yQhM)S0LetOPUUUyI5y5xrfZ#sk~gam<>YWgxX0Q83*@r_4iqXu-SCuB1K>jA=B65YS-_>j1+2h<WmJ_Z>;a9WcVhB$gP~ZV66^-*X0n7P!-?RRtHf+ef8mosl1Cq#7%Zi}<tw+F88K1EiF!#)qL;lkgJ7MKO0Cea!%5m<3~M*RupTic+x4SWa^g;`K1n>V|jXFr`RQhLlBV{2ci&;+Vf|+Nwv3Cj1yWGz`Xjk_H8Y4GnOTFLY&I$<g3#r5tcOn`5M7#d>^JmJ36VSWN6YsP|Bdy;mOUZ<&OAp%%Q@#wF7JSM@GAAca@k7v^?otf&T%Wa2Yv6tRvr;mHO0$1-|e*Z*E5(gU$L`6$VTRrFyR6LKM?x5s=1Z2#!VUI(?$+o0s_0ITOoa~)F+;?aQHQ;30{M<&UqtZ}1w2S`x_V(&}}6V19rEt<0TQ<jckVp>FFz=0?SQ|}oEblwEAfH*hyfYtnq0<U8w7+%Hy&z3dq$S8k>(`N@0<ViOUhGJtAz|J}!S0{_U<>mY9YSm=v@_tw7YK_8bG3o?Ososk`HpKwRYsJ4Mi|`i;^&iJ<R(cue;}B^pz(Q&NKZ75zm~lyZtRw0C7nW#`Ja@daM3s$c6Jm-{?RER~I0Ky%jVpe*=V7xKg|miP^v1-N1`VT_HbMec@pFs>5ny`(Yq1NS_B?_WEZ1p3&mSy=dza}@HjS{A1H_G8scHWl!7C`4S<pYEu3G<Bk=`%BWN$A-D~s^_jy+5CZSG$EZ0BP1f133wbQ<l|K32r<i=~{0s#8?iJ0;X3{MK__O+y6ii1-pzZwES)J@#W4{7ARE|7LVQ-A#MO0|BAz=Go>&Y{0zKN_WOWJzO0Y=^IlSwdfn&!He>cC9v377%~#&zZ4u9yp39k*s+pWM5QtLLPp(!rzsC#E3j>c(NnWTe1EI82hr#8;v(cU-A>=XHySanCri$k^~G>M`B?@?VOrMJCv;49@XQ_lLk&0+*tp}=ky4EHvz>ZFi|f?u8cTl0bL(jbJ()57QMfw2oPk!+IUc!roblh=YU4wNtLg;M8RQt6a?@FIDE1QIBQ40`OPdppYo;089n_%1Vuc&9f6Z}tGIV=IOhg%=vxa+8)mNc&z-3L3?I>07wa@t4rh;pXI;zR5Ac4u0%y+PdDP)r%Dah`iZZp{A6pH#;sSj0!(8p6N%+76nyDe#CRdL%{+hTT;R{s)&DBfeUCj0VavpTScn+Oq+$?pSJ!srA#P}Lom;}}(mP?oKmus8%Fb6q()Ti4UcR%-SM%|`ZO4hcX6M6SO)$O?&%h^N56{NFP_Pb-VDzKW`6j-x$+gG}Bu)gsoKkxFay(**GrW@2SDF4ymP^`T<|Cy&<KF~i2p7j<||LB7vEGeH>&sE5(nv<3JVm9)rXPVzKW<^j%QTFx%!_46EIMEFt{?mRrcA4@8NB$~t_>+O=C5cF_|jG;ZeB4~j&n2+c5plsG-Q~rU;L)L+*1RkKk`bJwp7*JR6_gI{cc4R&1XEZ21Zvi@l4+ohs!*?^_^UHw;`i;!f`D6>d8wMn*Eq|7WYA7XrB4N_v3k<jgi;@=b(Z|W};EDSRZw<S#&@F4~w}p%nO1|+Dy#1g=&-#vfr(%OV@&o6aFa1Ug{sC8Qs#9vafpx_5RJ?-Td;+4V4M$0N6=%tgzM0srvjjQJCm~qH(z~uMY-I}0ad38plVx>hXj&k!<+O5fxWX8}0U0>L&|d|ylV|C%nall8i`Ghp#+)>i#>JnLn!0OGj#%PR?}qaLAEEOOZ+Q;^<(ian5(&3}5VaShr9rx=;0Gk`{@J4_^Osbht2m<qEKMf8#2%C;v-_-sz)AWDzXy#&+~8h)SBChw7^rcB5!!vW-ZMHYb0H?kjt&7{4AUc)?*(W0J#ALrX1V5%O3tvnObw`$0<_=}*^EtVifk!k5H&|n6S^#7Y+wq#>aR~&EqgzphrE;*Qe%~9RM>?6d<=J<V8kyr#}dY)c_M^Q#E|HU9BYjFw5-1=Q+Q5@V=wwe+A>aeG_oCz2_*PbcEoWKm)>t*`sMvxp>~IzKEHPw(b61HF1>Symqj1s8Xs81cP9U$xTh1aqkFOR*t&Kk3dKsCDiYODC=&nlqWJ;{ODkF$5w>dx_KdDDZX|IX8Wce4>*aSV%F_H*yxy59c;3H$Z0$tT#Sm7Pn~CsBGjOS#Q+37+sKo<b<P%doQU@2DwVP%-IOX5f8^yVtT)R1~BcSz^5PuW%%H|hj+htx`(%nTCsS^x{CUO4N9KPG=CqYY~F3Wa!-)yp-@rjXMiW+~+j-1n*8C;p8Wq@+<p5RPJs7Mu!pDt3^4i!~T$!4?UeL+pCyl~fFO1h>Nuqb$DQ|5tPB04a29wep=R<uxUATtS6mA4|(xCZP}c~Ow8L*;4d36R4FdO`-3WufL5M7SJt0=ZW1beUGF^synmNQW~^+{>6On$cLObc?jq;ez&7(sNgvq8sDpD?SOyuH&^8nRl^}9w?G8`Gf8ra#KNj&+*t45}bpv7Pzgf>w}&jpmy<!t(OUOH*BjfwsUk`I+5X_5h+eIO5unUMF>rtSaZ<$v6P-n$$=)WgMB5b-)fP*+F`rQ&*dy-_bV8PHVglY;6tH|!^cGr6_`>k^{iLW)YWSqZmV=<YhjbBze>6Qt5tLyEQ?x6&h%VhF8RDsnRg!TlmE59UoxbV6@e$&vd%Zy<(S`lg6*R<UhL-su^u+}_&{BLHHZQvcq_ggc8)}Zosf-j@)2F>+0~M>+HZTXITdiT5yLkllGS25;n{YIxnD0nFP<idY2XZzvqKNWakNlO8Or76X)#_LKd3!-Y1dQn<w2!0GS4TVJj9&)aYnBKckvGCgh3~z2AxC-{bwJ<crvI+x{ufbuSNpN&NE_Eeg19*RU}AyV#(^{&xqj{S;>VdO6CLdQ&NMnKoI&y|0p$e&BP{L-GSfG$zt6XgUnt@Yk^KW3D!c4{q>e$t=X3L1Mtw126@YokJ$Gqx{fh$iAXHEp&a8F?~|8oqaN@K^Qmxtchk-pj0qsOJJ;7SYn$Yksw#<dpIg64!@eig)m!os=2w<b>h3_>HaYHCMdT?!5lr%(0v{NK_obrQ2T)VkxPZ6D3Jam1^X`oc$f-}-HnaqSz5zc^#eShyXb=+vzgCN6d}M<S1|0OGeq=0Onoi4~Jbv@q931~#m<~9lh+Sb$QOpBc`++X}skXi{N6<yYljEs_U@vB(n?-Fp$qo`1YB6fqf~-GzTM8BJk3)ynI6f&B%^zBy(_!XfY)UZ`!MYR(yrDIRQ;r`&wHjc{`Bq)QzoXZ>5?MMeKD8nH8DKnN*#;`Olrt8<<HBQSkfIJ04Q2Il<V;#UtjSixg53Zs0hpDgxNBh>#!tZ~K}rJ@JZRqFK^4f&42n~u)Ve!)-qrAFtg=?Ld%pa<`>6Lu{yZPzVtcO8cq%yZ=I`4`bRB6n?+5N?%4A(@SIj&>NvP396l~43?)<RBdz3XQ$L=XcAIT`i&JpdAOjdk88vm`@|F8D%$?=02@WGnQ2)@5$Jl*!x(h;=lVSo&Dbcco1vkAFpY8BDLY-??7OK7xPZqST7f)&Z0<#Lcgiv-N1v8Eq|Ch!}8(W<pM!w}<QcKd%kDmM?!6|)B<0A@;->7{@jbzG>uHOg=(($FEz3%iuwt(w%3UZw)4S>mvX@MayPM6s>eruZ1{@$xa3Okxvm!xxH$SV=HKdJu2`@-kse4Xr^Gqo_yRIiM$e3<~_(a-DWAv`NY`nCN2S!wlU}gw3fCv3$;8S^RPk`_O<!hcG(Er_Ya2{qPwDjC#=S88vdw-gKOu_KXI+4$qA`c1nDUj4&l&QE_iL;T;kpET0P*O^I0<w^{Zuhf1P?REq_dL4~^}>=4!>i56zJg2A&iZ<VNl*3uVPlgqIvn7?3sHqP{~p~elmddnb(G9(x=Ke)Ev0W)^Be?yW0u!x^*(NI_==a8h76d=u9BHeq{&Qvs@BMrA#n|w#)i+B>IlosB0DXLhL2aw<xBoRi8AQV&!p4m_+o0Y~egeX=`;j9ekByM@iS^6ntiKR*WG3AQneGf}>4n(9>pNlAMC&^8QVg=qp8X->Q-r{lf3+Zc%hfnxd9&v{A>NFANx-1G^Bt;%ce;clWnA^50)wp(6i-f_Q&mb^SvRme5OzqU?rdfte?bd};az4=*i62o+Ej~hw)~7m%_B*hvMpX(sQ2HPrKvD_H3<IQ27TwAyH8rp)3f@tp6?ywSd=0Mx4f6_tAEUx3d~@IvuiCZXK)rWJ0f_PdEgo~apgA}PLcTYIZXKAG*2wr6Uu+CQ=u!UgAa=3CEwM14la{8<jA}iB<^>rT!z-i_k}RC11VST)Qomg0bzD(R?tE6E6jtvNvuk)(S*MwF22%%$nioY-=Em!<-(x{04=tpj&C{M3#geh3*bd_huNq-nk-k9~c(I@n2kWgMHxb8CHDt0u3)PtH$bF;qkXT82K2%A@TAF0sy1sH?fiYK|P3u!!?JV+-Ir0-B?|o*K`=vR`h5pHB@8gjnOf7U|B}B;oxtHd&w^hM{yoy3E0-z5kc>l>5`Lo7hiFQ}ZkM;&P0Nz^e)v6jNR5wjAXs=HyHV2b%w1UORQUKa^&zc^!-R7FTevY9V>C}7ifZ^<hv6f>M1_jYeoSVKuAz5FoSCJ%9Z%F>vg0Ihqhj(z{%)p?{O>xQy<RrfW6>6~mzwo)4uClQ!>%&W?5<yZWe|UD^_vNQ);_R>I3z%|`gX*A?4&4D)^D#Cj2;s7o$5)l57pXRqi7h@Boy`eNGeJ}blg8SU>r)xElRAFDzh33HL46rT^Uk>6;fAv(Z|Hdx^5)hfzRh3?d&Z5X)V^~M`3tL6u!v=s)_;(woGkU2AR+5=s=*2a%!h*vv=Q7INB*$7hj>4d);c2ZASm7-2C5U*O}jheCh1azEW2X8?Dz`I{ir^yd^dUB)X+<mI*ITz8F}~9B>buZfQ{VY=x3#IeK15sn2VQTL<n2sYF8DD+mVzQG(edvA(P>U8|n#x#nGeCxB8D=BK|;$%QosP-bX#BdFEl>wekE68U60um^8{e>b2J+5B@3w=vckBcHCr3ZVNtcS*d>kiNyQ^RY}pWVEgD?dEee-`%#Uv1MIkt2Z1ufanR=oi4&Ktn}Dm1C|r-AUPX}75Yz`Me_f+63dRg5>tjHZ@C>56x*(hXD0snLCtr12rjl3_Toiaqq!pW(!2rm{z=rtkWW3vk;?#ELJmoazTZLZQ<=xi%_LxGaJ9L->ICqU3lqaXuGnTEg9ofUNGsz<1F90hGlNe#uO(kpjcK4|G2n!--0wUjBQjLP*M%c;4VX%lyOLOf4@oUYS2_~TbUudK>6e9J=?B?S%S?uZfym2&-@W`zFb~U;E66c3#%do74yw7R2+hlbYl$;R7aOh5?lG)Jom&3ft&HEDVb`9QQ9C8?5z0o|W(6sGDNLhhBP~s#JeXG*DUrLrKThysv<9~0>s#_esBIn>`{*N0gqgsi)hW~vNPQJ6hzCB2~l&LF_3*rEPBR6mCS$ff++_Yqw)diKF3V7Pi7@YTWo_i*xOkb6cx&YZ|J~VwONV3>uC&7ZwVj&WGi6lKIcgY$$wm7~8Wf&)umYK}00@~2=oOvC|O%_iM%Ld;*k%4t1@Z2habvFfnYaw)My$^0$P!)Nb3lY{WNuX*-aq@<)rj=z$(`$jrUYM$zB50&s$PvQnH4|Zg!=DOQD_7TlNUBf|@!Ok8K^H|<53^BQ;Yuc4G{FJhp)md6WTj`=m4z7W@(p08AxSEq1Yr41U`gx2zkZa3rcV>pTWg`s(HFNq8Y{{AfrE~&cbKXehu!8y912D*=J7&AdAMHOTCH4bbguiM3Ffr|Qp~`SgJ{)8bKiM4#$4#uI{>EaSQe1xS?J%5medHe{kjJhI?#vW<xKyskob{Cmd2%6eitp{x$h~*z}7j!SDhv)WN^J8SFB|VHx*GO$UK}l)<DMNb-{y2EN8w_Mp}gxSs%s;$JT#M97d*WCuExg1AFXuK{y3Hheoj3O}j}xqkez3WH_D<5AIyE^jcuKtW@srit{!ktM#hjcRyquxDkZ@Lrmyw<kzG$Jh>A>)?fIr5m<?h;%PbRJedjh)A@lbNv8(9y_cJSC}71QpRC6;+!7&R9&Q>H+mhG&IiMvf4JZ*+fKy`zSqj@A!GG8gkP!2FxsMxR)m=RpQ+dM{c4Bf#x$7H#zSHeF9~Z42k6L7>Rd+zY9jhf(QE@JyVGP5j;{HvteolL@J7GMY>J92iJeZ0_g~Pu#XOf)|DL(qVGo?*dd~UD1x_JO<;p+z!5lL;DCc3>>r9g+wnN$KfW6Lk2WfWsKx?4=C(e!gx9;<czLE<wB=;2GmDcjvTKgkU&nCZBdg>tzbVF>+8dY|7go5a~V1V~!PDbQ&byQ?%3`dORZ_3u<#S{tJ@3s;P&`_LEI=`=iK)1u7O7A`%vI+6o6+G75|>_FxH*~unN3}X&&=?k+!)WesA6u`WsY0~_s;vqG@%{czl9#A5E2qy-zJXNwgDF(iX5e1az@z695+NqSE81{z16;donuqMKLvU)2j$q5KZWNZvC&+5<_MB5DO%MOtR=W}=l*wj^TE3r<CiSQ<Xg$l8ULe7t61zrW-5X;6_w#{&t()CqwrPo4w1I7Ypq|sD@C(#f51Ta38j<HS~4fL%na>M!TOU0Q$0$T)bkV9O8itKJEf|u$hnAX~#GFFBkyoW4iyNugP_a<pCDIc4v|B-Xz0(Ec2x<!Q%zYrz!OA?p}qwcSRxskQl?dpBG4XfNRkcuqBQG?hvX4&8xph(5b<~hKiZSHPpsFq)X*}m?|$5{jtJ8b%_zZHR<`{xxFR(rk+&1>6;qX)j|yH)Z><}u2jU9;;}OgNyB2BeC$SzGGvPYCzi=dv)Vt>TTSNXK+~V*e2jrDg=vc<93j&hDvgDCj(@7`3Tl0A3%lO*#+Z|DPjm1Imx!!qzyG1t7L$-C|2^nI8iL#KSLuk*snLzjJM^uv`nkeD4~ur9zws_szCV04$9ZlN?J(?dt<U%do^_|ARGL59c&xr3cbK(Iz;1%KL;4+I0im*(U$Yt5;+A;6Bgt`jSji114Y+W+)6l6h{c2+Xm(Lqn<{`IsKjx-@>0D-bY2#69K%^2OBMKU5N$}8%<!0mZ47?X?Ez+<B`cSJ74c<w5O~O)q}CZ%~pEz?@!yz(|kUU3#w%2?Z}RgR+@(PQ@Vv*mzie@sx&+lqMpX_eDjUx@4N|)o~fd7`P7hc0YAE(5`mzjc58e0v3CHsRP&jfFix0d+||Z;kJ6GgN-2w!8;t5qq!)z)96(CI7P)Qb6EkDv<3~_{86&dLw?oXRCn{o%mM<HhtECC!S5_jN2?fQHuvH}^iYEdkgHf7I<^@>o3r1E*<o24kKhF=t|9SQ@MM-y~s@D24&ba!eTs*B+6nF$XcJ(Qfw$B8UeDz;)GnnRUiVgBz_7VbOIP+Fmi`1Hh<4QiObqEboXJAF8h$*iT@WJI&jn=k~OGX2AT-;X<<4FhHZT6X#hJIQpK=Ku4ZKUtmPdb6R@fLHnpgGaS5e<K_ah&Q};MgFy7@NyEYi<{7K1+Zf(qo&ZpbVHm(NhLPgqB4~0ugICI$O;_+@W(}_qeJSssg2=7;Ieo@a+548WAWexYF_HW|;hV+Gg}~v*kW@IKGYP7v{(`q}Nf^OUKLwE(UKWa!T7Im%wYRA0xV7xlD_5Gy$o#DW0z+otcGGl7*=goo8msT_RP&HRx=tjtvtw1giorqrvQ!9_oje)p&#oA^6gUe{-O==J-2EFa>ppre~aVZz)ADLZw?+w^2TNwC)t4HDkg^s5D-cYidVUT+r=r48mPd?t~Y2bl#6`aHDqtN+50;)~7Vn=(h}{A&F@$Vn>58a%M402Eo}L^C^dBi90x_EUIDS6Mxx5z{;GcAUr$d>LP?wpg@Q}KFT+JU{}+X+6dlfAvzLgI51J=AXSa!%*nXrf!1d+qbY)3PWNH+enQ)|K94QGvr5FHlmhlhw@qBH;0tyu*ggBBNb?CfhAYVUt<S^6ma7$zKpf&jhR^#ask81or+3ad_=JQsEi~wZAe9fuKQnS)riWV|*+N!U>2tJGGz4YgoZ7oH7Kd~FY#|dwH<5aWr2@lNW9vjm!t*nNGsFoK71(pw3L^or`7Plo+$P;Q(xr@@`M-@8b?(F=I7c7NA5?69Vkj3;7CX4^MS8s98OO8XW{Oa|F|iTvJwLdr)1jsLqDvsao$&=^vX6J_Q#Aeg9^%PESQ{ey6l+y1wYGa2)%e73F{=^(t-wN@n#u*}twCOmjCV!y%pqyQJjTu<0z`(FO0toB-xzVGb>yp4FCP1D`mX^6L3UG~vqcrtdzb#X5(3(giUG#<>O6bM1s0hkl6an!lid4t^aLa{L3jan)lLU$lEVNi^TUn$qK2R{(YW70GnueR?8Ro+jTmC{!7zAT`R_tXa3`9#Ei?jKt&eY37Fuz?@!mB7VcAXOH*Jqo-bb!Ii*v{>9JPP+WeNORnNdelD9`|o%P`|4mA+WPIhHYL0qu$C6w!zHmCBB?$aRECqxy@ZAt-F&g3wsmMJ+o)GYk~`^zn&@{rG`0*n=Fp1S&F#1Mu~AwEl=z&AL6)(l3pCh>3GskyER*x&}AUjd^+liqvXmQ(v;|2r>A6*mmzhc-z!U?VH8JM*^*Pj*{OE)V=bsXm6sgey)tLo7l46YObK4d7d;b8YI_fU!0TyP<kX`gUHh$YxbVPsq`hi!zjjt+S$%qoXgShJ}M~=?gC3FByju-y(Z9Q75gw4l>fly_v!*D5t=36ogKwE3g;nO5)?MsfT7!na_))P)nEzx5TNYolRHdANTalXSus2xD=Od+&KB)QoUm|=4m*T7QSsYJ5YcP0JzrULjh>}A)Estd-=@fDeHq5*0Rxrd*5sJ9^Rya#?os9iCUq`!6%aWU@{Kv(H++=s_kh5NqW+fpxQQoHKzQ?vLj!nod1s9L@9k<qO#5B>yB??J3oOnrr?3XCQ^z+>A<@7zLv5I;b+Kb+AZrF%l2yMsttI7;qHn)*qj*04*cetuMZ|z~-G9L<N7ABfRFT%PT+S*d=2g@k`=LBZUMELf5`@)xanBZ4M>j`(x=0VbJvp?{yDzN*clS|esYz6!XO-z;h68;CM(;Fde=tsvBnytr^F>r{)FVPw+QerTNXU&C5bthv>(pzGxvc49Ws$gD&DijY_p4_hesdhq!0LS~X#hGpp{N@6>rY>hu+k)eEi5qsQod1lAig7iz}5Bi^#2uIcZzv)gCP1?S~GeOq0eulPSjK^%a8ydr5Np|sIEOUJY*f%1%Jc#G3^{~5Yo=)Sd7>1o3Oxw@Xi{HjlT5NV_If#1C}|F_#49km>t>3xZxt??;NAs94*>K#<VYkM>sAd<dki?`om+-KlI??0!*buCQLb9^12@!z5GHOMtNdiB`d2&B+tXg`R9nLB>}gfYk)l~9Zx_*NBXJ`DbK|P$$0_%F-4(_=GyI{2vLe1a=h1^(l7`}N8LP8yijEo3;4t&qr3?EOe?~8$`K=vjRD`s%GQ>&1l{|EBdG@tL<LDGfZ3P1fVA@pGcS*@qMM>)0E3f;{+r3?zG~nBt8?g5Rth{H<cb`CEkB(PUY9B*H18ydG%Nx06eRP3S^xmeO*U!3?#)=^BtbehFMeViOC6v0_<lw;M_`OTAWqwLhOM@+5n>j?-YAgaiW|qmSG>Jw%h=XYR1JcPdkIfP0B)q$aY$JXTm)HpPM?a!#a?PbU2BGK+#>G*KUGn2LD1!HGeOU%FPLFJAYA`pt%1tV+eksxSPV04KN6&m5lt};@&O4)jcCzq!l(j7#JFve3D{b`^@OG=XVHH=QiT+GYe06;3OOdeUEr58dTQvU58lzo#kV?wfI-Q&&v4NAh$2VHc2tg)%GR(`VgKL}4DN~*NA96<g0Ln}M^aB^>CmI<lWa~qnmq~hWEhj>$mgEL#?LTU-ijFG0ObtdMbyZ!vED@IvVGBrS^<~~>raEkeGVLg6;iC|6eBSLs5U8@KG?*qX~TgwoD4T36JqMy+5$jB$7OD4DoC`?(3p9$;T`WVioOHq@m73Cu#Zt51orLG-fp`ECwvKFLQG+xsiPQF)ZpLu`MQ*PoKHw;I2>B2maym@`hDvsK|oK{%4QId(JPSd_diXLtm5}FAX7bWk3xVGv&<j%Q;G^3qMm*WCRIwH4fOGTrn7U??coh?g}#_pyr`_6ILf|ca5Uk%Pi!|&z=O<P|K;M5wJedmmDSWhfbA)E58q>mHM_|Zc7UqHbn4w-6FG1rr?;+SWbEBp8()C#+XfSv1FK<=p@|g~u;C4YNCu?D{z^Y-x2_pr>6*qD)Uta)k|bf<1R65B-yNJqD{UI7L53g8dQZ*EC^a^oG4@C7RuSI7#isbp$eHosQwIiusGTGQ8{QCHr7i1$loYY?W}9jFIdAJ^@o)73#Ae{ymk|6ypnCs~2i`uUo+-FS(vZ-da=8nb)=&&zfkPa+2Y>?3iNzIQ795v3CC6fMR$<T?Ri(qRU4pHLtRX+-B!;>D4iXxKJhLno+pK<#0!fr6U=2$)#0Nlyi|PY*X%vih9YLJg&jX;et|a+LbDM>116io)>M7K7x9X7xpOEmwg*iM=Bl0*0OeG{dLPaXgbvEk}3Au|Vu4*dv<Yj)b?xAuZRtYK_(jBO${yztc$Am`R)?5;1+WRw0=<{2+D(^iI03&gP22q{66vA=J`4A-QcAZnZk_Q}p%Cy=VN+kljH1{-0LIOni;u}H*9lz$i>ev8ENSD0m$wSM;b_?2HD4Cy!yMfDV|L-?ie^!-bX1gN5MC&dZo`4YCF`4dE9ihtJFY=4<WY$@Sl?ob&EM$gXA3)Ca!-Fcb#6Xyk3=gKr3jJ+1C6>`aT}vY}7NrGftL>&LfE>Vd&LKL}Opw4Eb<3H|mcJPoE%3>A*k-u9OjtQZeobT&S-<8nZWk>ZS`Z>D5^oPmwKoEf4GK?D^Rn0-Fg<bl`b;#+C{vqgZ_u7ZVcdLf%T8pWN)w}05Hq7bW7B3-?glgF5m1)`p?1+gnPh_X6d52aG$w-KCut!-Gz%^=(##7Us02(}q37BYe6FmCC2A=pA$(>(#w>>1jJ+Kc+H<Su^(Ty>D#40GAw20Ls+9!!SF<ajf>Pd4%y*ON-2(5cbMw56<$`6t$nvtJZN(Nc1{+ieWk@hII6e<XCP!7}2!)&_>0`w}Vw3$}UUYzh9?S2zVc<_2);EIvuA(+(&@2OeFw&f8z5u@`0-+|Cp8MsLaYO<9`YMM^o-zZ#?BWUmm`zY<;8s0xS*sC&Z+vmYt@-u4lE!KqGRn*Z3kn*R2}9=An~18<MN{~7f5h1Ur^!m8we;aqUg}_?*(-Va4@cI_ABB!gknUGg@N9^h25YMJL1I?f8)5V&@Yc_Pf|oe@l4;~6@Df{`X>d9t<F0h6$=j7OlZh)vmNCsc5z~yrn+!i6@Cg>)nnkxE16E|Xwy0ZaqL}+heLp6`MTbpDxU~+py=&8jh_&z1|4|!XCn4>j1@24KjJ0P9KTZNlA}|{Liv|4&ykFAa#jfd1#*U9+Aiu8-$b$&5$05i98-bUm2v4a_=HKyQk3ZKNi8Ph&5hVf>|20|$hf~N15OLks`_YTRF<zP>$boipC6fFBEOv9<#PxAAxI%+mf24X!PCdqR2VgL3Z0>HnbqECRh)c+@+JdbC2zwk~*%LF|#A?9ecbc3&^L+$z)G{eGH%L+ko<b2w@(NL3JC$>s*f6P^;%wl^Fp!*BDBQ=#m*txNb8LSI5Va@*zY)#5^^>W>ZTA6s2sJ!^aGW^HlpS)!dxUMH5qdu`>1TJEZi6rCP%4%Lhg9@qaqYd41Yt+U05GI{PL)cEKmDd~X_5if@T=9(sOd;mKmbN8nHl$v<5BllsNcnGPX_1o>7agN&+hgNnUp4@D6YMTd&$Y$f3fgh@>lk8AC<9;X3b$kygs96btk9Nbujxz`5`cS`CYCXPN9VF1(=A<F2T%7Zna!(s7r-<j{CjF4Z*ffA`Xq;N{Aa)(i-w(Z8XOViK~qf<*npv78b~yfcS3$YSEyEtNtAbuyo!<VjYJkx?>~ZG#`z;@dL+3<^R<nmC4Z!jP|(lLvm8altn2NU1r~b@IsBZ=dAgV_1rT>8n78Og&Ypk7lxj5e?FIrz2awvK{0P#*{RX%Xfku46u=CnOCj{tO~ktYg4gS3GZ^uB#!%)d*kVzzdUOs_QB047TT-gWtW;DR5mjudT!6>WrmU;ftP5XSwjq#-!OEoGt?A{YcY%@Q?4Wr9W*fXm-6suAT=TV^9TD5%MDlK-=(YqS2))ke+lWB>cnHs|v=Js{!uvrgTafHV3uT~ffIdTkz9(C@S@f7pwH9%fP!~I4MuN%wEKMx4WSCJZEM!ASrl3Gc0#QOiV{wP#`Qe+mU$$Au4XOn=J4Z2CZmTA&gMSEZG`V&S{Lc?U1738@nk*wEkRN`shnX}lkw$!`-eN(v4I!o#_hp)Kk57Art&b__EmAMpk7@|(M$)2l6NwAlv}W!bPhF0~q&&Z6205OHMxz;BBBB9<ZNe$YDoCdRQjeobOmH$M??qI+OG4L8XLXt1C0nV#5|dBSGue=nsSH6zbPk^*CRxG}B=I$dMb|?Ocr@C;Q!nshG@@~>TahT0o9AHpy)K*;>r!Ej8O+mW>zd{OW9mu4M~tRbA>?(EhlpPWf<YFGZ4ydOIJF)uh_xMCE^PzMMn4m$^I(rtKs=`*Ey5Nn;fNA1q@Iw~V<YR|$pwt07O(V{UOmsWz5$u*LL+bteImNu&Ow}~jdX0`gYmi+PRL2_GVgSq7SlP+<=8x3V@6~!y0`e=JpMwexTuh#cg`EC*n^V#w&|)PADYOm(RkA{!wL|E>&U8mCe2G18c@sey@${oJtf+Y(l8hxYbo5_;m97g+}1dst|T~wv&l4SVH3$WJmoOr^KtvCg1ahQTlbMimw;W>awt5Of1nMt2uv@4(N#@6i0D|hnDk2lk~!8i@C+sA2OX7*a8;QYZMxK?-I)B;CWxo?&Y%0BUJ{l9(SjTXS{#M!(Jz79q6q<nBVGB~(&XKZCT%b-mjqHx<SW|Py5w*&E|25a=k#<t%Whg8$b;p%9`djK_%zOglWR#*lM)c(k(ZJAT#{z5>woke94;usd-R-50qfC5Vv=P1GYiT^<@nZgdu%I_)InwO4tXt#AY@M4;fXu~C{3yAZA#u7xmG#3!)7~b7b0zD1}=)E6s)E5(K}@k&3jm-y`ROA)rv%TPB*k9l_+BPp`%nsr>Nm*G28Ou+x1wg4doJsZ;c2P_{HfrV;KQTiJaVpVHpsS)p?|nBa@F9p((-`u*4s3Z&}QyA!QH8<x|5wn!6jHN*^Kv(w=`D2zFp>l!(k|1g2J$TVg%yNSKSh1&=-88rhn&BnoQwNQc77KGlN@$&cvJ<FE60PYRe|DX`p5)3hdsetesRm=Z*?&|I$Y+L($?0{zn)4y|FpHA&k9&?R417%&t*Dp)9H)rFsP35=kV<-VpTbV_KNqD^$NCZDJ1NI8`(9XfYMSQN~f*kR0oo_TUc=tLR?7+XO=6$tL*eDp(0A<}S46ADpTxxfKkixzno6mlv6d*fsyfrjwoN}}BK=JrmuEbZY5Z$d8sq7HGv^8As`=Xn)lAY+^qYcwyge6kD79sY{1jM7MO4DQQMbt*USWD1Y>{n7Ip#MLBM?CTwV)*G!#=~gzB63pli_QbI13R!qImuv3+sNMHDQnrR<0i%-$9?XCvIV@T!_4`Kz*Cg2xQrkmud+U6YN!*ZZ4)#b3WJ)3sO>6PfC1&Vj;{>&>OqaYxG-gJ)eo5qS>L51h<M~4>%p`Bp!BjfC#1S9}a}$n2`kg9ZLe$MuVD(~Oe+DaXyuC}20)qyEn*t!LG3#nsV*~7C1EZws_?(APgfrAtm+#|v)TRl`Yfdc2kwZeF8Jj3}FDsNV{qdAUc<nQ1yq<v<|A&g>KX09&mG9*G_K}GrEBwS5N~W&~0-uni1ydHpwpvt}^z7AcaCCovO2FRTD9Dm;lS6<IH6ld)$1<p6GhueB$3yuVNr%FoMLU?3M$Hc}<e-zMN6d`esCr0CGp_Q4%|ExHF29e&9aBS)O{=!;+hp|Z;*fcNuSF6aK7cQT3x;?4eE_72!(3+|0KuD1aL~p4@3L#Xx02r%HsSJa>~Sg%ZHTJS2GI*??8jY1poA5si3p|<9U;UQ_ePSs8a_(f>x)u({MybITf>Li8^??vnPPoyYHl4<K$}QU43A+WngG0?_QGv7QkBV_h0V`y=j5ablH2^(kf)bM`J7He!5Y|BE&5`B5DCU}M4w@+|JMp*mLO>%!IjiU9~U03@W7Q-lbnvsh@&M`!#g(w-SFTVwqw><N>44B#F$d*+z*tEf`j_NZWKZJ+7Q}KLnsj=V<o5>(yGCY{K_PiJ&6cIGA^@@f|B(&kF8s4#XFVS!)`gJ`?)e0lo%@>8|?iF-LVUyCr`>cc@Y><1E<L_j9EWCR0W*AO&?2|@Th{%W(Mtt7K<4o0Yn`2j<R*9vM|>id3c=42X&g!;h{iNlG$@3FbL%2q2<VeXT)+Be2|h5l%kTC>&Iq?hr4L?neYGSg;_=|gTwn?^X&)40v<HRG<7y?AYzBF3*_SKn;DnhcJ<R09<%<Jk`Wm`4j3EqOSbR(W*(7iB|=0AD%<t-!L4M$DU6-wJ}MT-k=4yN5=%!znEL$2aSu$29YWXI@wyVjXt)9t#yzG*6nuqIVSc<QF5z&t5-<Ivvx%c?D9;BVOS3|ln2s;++>JTGGR?dme^bcEOx7QOI&l5|ECha(E)56EFA&6gQDeTikg&+ZdP+mx_aiMhatusi4;|;RovED2IolM6xRCu}LWYJ0iZ9Na`$jXvHW6Vb<gNP-k-3mKii!64pw^2b(<KR9TQq39t(<`soIuZ`8vQJSOn>*Cn*&!xnRPdS%ixC*w-U+<6<ei7kN5zwMd_q-B0>SHRtw^ClHfUcyTPxMQBIm;n0$GKZeS7)RQL-8Xq6_|H*TLV#F(N-l@vlr9Q5LMKFuWcW*yAnn7^@(M%4qM1Wd;&Wiyuh86sN1u<t~)C#b}f6s)d{GZI`KzHwGd)p9ao%fFKw!Nj<LZs_N<(58SYpa2F5Dexcefs&g$7K1G=LTNqPkq@5aRzW+3ZdO{-jvG_!k1|(^M%Imo?7LI~>37*n#b;hcCmcMeU1UlRI>d>kQiWImr4l5U*m)ZhvQ)zO_*p6`;nUh5+cDK(OLL`ib%24%9HG_u3Zx~m;I+YoGd{Kpk70*lL}ZM?`($t>Q^pIpmgb9GgIw%b7vhLR+q%b^BvBYOaE8!dd2}fW!7S<U=0Z@;Ezny(d3!&^)JoZQ=cqusn`B#!VgeuCiL~$;D~E6CIMVyp=1@JC9KvlyT%ceJtbk21ku25PD@21%xJfy$b7oWn%~xy1k5E;>f7H%ur-$U)vG<BHHV9>IZ&&|!3(#YgpV?k9cb%Nq6H&q{Zk=puUxO9VC-epx%(#PsT@Md6LyXp^@?!6y@stRnhRyC}fxD8UcJ^?qo(yU0DE;;&ZCLYw)=?0Bn0do1#@k&H^yTRxv**#ow|HM_LGgKblr9-owt2bkp31~*Y7q-SURRXS^Ctd6vrZlO{+^&5i$F8iSC+aakUyj#K)Uq4TZNI52A61a6;O9?Qh?$Wf+`&gq@Xc`q@EDZ3R0MLF$gXYL(`rJ1@e2>BRW*a5?jm}Y1MZO8K4K;SELff-A<eZrAr|IhkQ9xO!bysFf}sewT}f47{7u#OwdcYRG52IEUSF^biIO2q7SjA*}CymcHr$O@R(W1*wE$cB8>pYy|lHbq6rXf1#R_gn<f)8j5rsdZJ0QurJ6SvS9Vb%_~gE&gcQR{S?IG4^-=$#S>Leuk^+foB1qe$$Nw*mox)pHObIi`Q4G#A5*4LJUGYR(T{&;k6_9y{=#{~yW^AMBx`JUdVFJJf6CJ2B1B+*5>2&m*-RLATyiPcIAtdBT*e4?uN3)av8_dTYqE#xxWt3B%p0(c#_4Avdcm=Z{nb-1h<)-);N9lqKZRVRPuhQ`PjVoHkxH^+qTv_GJ<|MB9eTuk>F&tlT<<^1g-UVFMLInRW%VMb6N+PRf%p>+5zns<))3e$|9-cgu=<EUB_qoggl+4S**|Jf3g9Q@2%@~4{(<`KyZMxSCPToF6&&Rk(TUp~eqTo}Bw(OTZOr!nJpqT};_#vWO$`{8oVtb)WPk|tSy<I5!Bc;o_F)aAI0|}7c$Y<p1l@1^i;(`?@tnok<x#+B;p|~-)5iDZoN$q%QuLZ@0V62o1IH3Ap-l{*lro}s;>u3D$lw1@afHnS?6jO=EM!9I+5C<~OhE^e-rmE|Im3CcY$?&29%IfDgkATdV@L(WKmgZ^Q6IZ(=y<h2^d?pa&d^P36qT~Yz1;(}dM{6GE0{{L0s<?J>c*K}Bt6{^PX{-d7p7|Bz;kapcNB}ROX{(E2wfJvl5&S$MX*1yA&Y17CUV@lUf^Ep8b;lkO$40aNe}V|@-E+EriO84oZ?D_Wf3YFPkDMi|S%=b@%xsb7vNNPsnqIV~bssoM4?Wz9plu95T9CG>ft4#JzgHNA9MH;L;AufjbQqj#be`%RzmvQ?4t@HDifU2{;b59lG%FPY(D8m#D04T53r4Cp0O1<bHb3Ykuq)hZLR;ao1MkX{2l~^bFZoo2!t%yGamlDseG(+Tr9Qrc3ZFUnCaL2+Bo=Z2KUkwAQwWe{CWaC&Lc~7$6u;2@cm_%bFEb3?F?j3n6p0QA1;6`)Ut(W<I3t36o7cD`PQyc3LoQ(g49d!rY3lKmOlV51;w+>rzfls&K#T@PCJa!pnM2W@BPZm99xnhhjdsT>8mW~3z}Rl|QiW6LK(u`H76BWu$F$D<{^o#~Y1c_n9Xw6?Dhkt%?%;<<pAA~M##3ym>PV<{6fh)q0IeYMU=x={{>$w}2#~U9Q0?#f8aVc0ymd;8dJ`;a51$k7ou*5tbQJBnq$j5_wHk+nw`U$qSSG^jDTHpFlxtYdAQ&=hd}DtDc@Fk+aD%T|gqL05NJTSa<OJB=#Zh~s8aak3Y5@MeCFvm(?6>8H7bj4+Yf?*B3)Y#t#ctd&-zRLBE8-}Rl)<S<s5QtQ^2w7tJfl(|;0<>0+-6IMk1hdC#j~~CYZ$g`P!m)Pa5u4xn4ZM%fj!diiaVpFCpJt{ho{Lf#wQlpUM;7!KEkit=ixL4_tQobC(Vfb2-^e@g19<vn;ZTCluG6%+I6)9Ra_h-mTFlAb9jQ1Qtem6aC|?pa8OG?;Wg;5wNOjVW;s8r88YHfic)}!b;mKa1J-T)_(}G#4{!RvMlQwBHFXaN@yIf!3wn(~(C&MomBH&LJ`4P@N0yqFFLS_>)n}THXtg8E<b-&+2T}R%axKiD`(=IoL%MzVXt>l|VN|gvHy0m9@N{&lz<$C}-L0k}81XQ3*^#YLmTSv5Qc|@k`46dEr)CZQ3^5Q-SMxp+pX_-bkO9N%l_)8USlRxs)QR}Cq{ZG<)XTLXV_a&HcvWd1=6IR;qi4H>^~!_~SVnFC4LW$U_OZBsG1$be1t0Q5Ty2E^*M5)9JDGSZ7t6an;0$HScd!^y^e>4W+DwyVmOh$Npy5urBMbJuy9eA!FP`MdVureF*+eti#pe<CN7RE0ti?bGGAe8@YW0x!*%Jr*F>~{eIcnv%%*uF;#tANm{OQ8Jf^EE8Q7wEc9M*Q9i(BKj#>j^0gW~KLC?&F`xM=aZKYNWfp~egw-U1+;VXq(zxwF<P6Knx&_K17=HLXlfOIyM<VQv9<{>e1FjLBoMheGUy`^3JzMzHLS1PF<E=CE`=79<hsT~Cj|f~=Y1y>~riGjL%gI?g<FQ3jRb+v%dvggLm$^6MHQuL4kS@_%h1Fo4BDGT1_hi})`X42h+wk6?hf_P#r;F4#?D30R*GupQ8Gmj;sCU}*u|V0-T5thZ!75)SP;M0^WytGKH~gdLL{PR<*Al0${N;Khp1U>586v|Tt4_9fpD5cLf@_q?4Mw|h>v2S4vk<!L(JS2v&Qco=Lq5v)8+$^#8POsK%A1?0_Rj<9S6hE(qQK~k@+@*<_gzr=_B9UvxrS=-1M@Xr`8@VcR~hyvLrrh<aDcw=TsVup$7So`742|`vDA(NkI@c*2yhCgRdO&)sg0Y|W?nMRF9vNe}g$kW}{l^XF7ngdiOx`;N-U}|aI-sByf(MH%CbeK&=D;grQ&c8*LrZ-3`GDc%e^z3H7@YRDKq1Y}AjQRjM;K~F4i;|hEH~~)#r42Y~zW#uWnYEE3jRG0dORB%2zj|N{9<w8WYo<HNls#|NR80VO!Ud2WK3WL*daph<{?r#j@3%38xso9~=;e6~x%C|oNn1fNnzw?wp-Bwk>iga?rZK#CFv?)J^lO@;1oC%Nn$sH7H}#--9RWNE<YHDI?-6RC_#v;(dLfcPHuSYAlIUe`gsG3?3F4&-k{B=+;Fo6O5i=KyeU&CqH+d{;gVi^#B50y1czZ@E+YU`ZLdz;(QrQKR)2q4!0CWnJfSpiKE`wY+;fYcG#A~P-W$!}R^@uG-?g&2kJLl$tL@W7Znf$|yyvbXE5Z=xe47VZyiIxkpOgc!-5?`jNuPg?jXCP>Ug6aP<KoNs5au^7!onZYvG_z)l01B#?q@4^G2Rd4>?Vn+Yva+@IIk!_}&N$>?p%^NrhBQ!{V}x#sBs3KgWC$UsQ7eyE$eX6kM;zKKoS)~wkq8jtvHll0Gws^KreUm0zODN}*?W>Z)NoE^IVcFs$n}K%nggKylrKS|a86pW-$p!zrwQOqfjrM_3yIDKPjXlbMF#AVbM4o18Ws(@tu9$m_*qz8yLdlH3vdX)p&NR_V}eD>qLL2O=<@$mK<}~}mR~06wsPXCu3?E>2>Ktd=L-QN+?3Y?2Dnoa+@NK`C0yl%4f3V(Ir)p|xQ8HFUns@BZ3i#HO;1dQZK(i+)Nn~R3((_Xl3Qf6YsB!p)2>p2f%25vb-_S4#>K`+d=?_%ASlp$K>w7+(Ffi)lRgRp!c}eViDIc$PC06nLt@Xhq%NTpMb-?@hEgmuVyX<n%9Pi7CHvzLq#fd}TuJZeMny>QIxCDoqDD-U_q+NmZ<SwHRguu8OuS^dC-f1p!edD;yo<bmLn-ek><dR8-2~;uQzN#{!osu!f;W*;I6=FCQb~-VV4%7nhVcmM+w~U+J=Zx;@s*wbW|^u8T&_JwhTClDBp%XrG<o{|`~(`9f0-jlWJi2LYCtbhvH8w?Ua%E|%qddNLr$#b6Hlx)qt36Vb&@tVB4df->$TQ-!83$S$mqu<nB2lFxVL5X_+XW4;3*V!vRqw3Iq9ZOXEZoF_;OP^60A*ZA8@dUr`xU<I0hzjD`w+AyKDrmNRK?<9`y<?=4g$D&LyloFz=MT{84X{hO9S_$5Gn#H~#yzJPiA*>bs!&4i7kP6^W0u*G`2kVN8r};v~(la>{U=(#6TKPOOQ0{lNbuD%FaWya6Q>Mlcsc0%0j~zyce?&{Gf?`gz-f8zQs~4G%GE;>m_bit(=+4o^3Dh5&D{fyhWOLQL?7ZMwT|a_uxj93nmYFZOuP01<?2hb-p<5+sdBmbsg^ETSD@&lp}p?pn7C%U$0(g(fS|07lX<`f)U3#T&7SI_b2)@0^e+;Mk^3*JhMJE6rp^!}w@jzl+ZhvW!gdu%2?0tz;qlq+rZz&d@vEG7b2g?+YC$_A>YtwQGu2gS`&I|I1Ge(Wy~EMtWkv2MueUa!?*BaNm6*-SCF9tf1&jQPMtH)5@RNm<s6yl;CBVT+N<^{(nPK&U|aL6Fkm`Oj%qBl6Lmr$tmK3!){V!&!$e<vxIx1nEd1C_C)%MvXX!nN@2bjtvhL(3+6?YezQ7l8kQFk1k{va318jevh((&A-rRk0nL;~7QAbv)D+$fao|HUNojF@;4#03R8exfTm%f{(&gAJ#=v2?ascdNEwMnpVbajfJAr`tEExuEXHjzR@LfGxa_*yfZk{2r01_mY3lx=(bqg=~ZD{$pK!-JB%!(;rtUlq)iqa;81uT=eCo#?AJ4(7%@~KWhLuyA*x3}@SaIoakz`hz*qOE_#d>uZnS4wBs>~A-=|N9Rv+BS8)$N{X$uGfBooM86ikpPnDF|#p^8}zgitUh3;UcbCdS;qPr5+l{U)dc~*{U93daBdEL4b(-mta*0~*k%9%OVGg3%{U8Y;KHPLq!06H8SSh=#*67@a)0(UW=xLqFcBE%w17=Dp(8Alv0assI9~KD!-jw=&8?P+e|~)2O9X78a#pXj=&}1%w2R`gqQZ%UdBd{?zp=~j&$KmnB9?h+v<NhhD48PYZ;*44HES8OVacxl^@R{O{^P5p;tcv@Z_&n96Ik`}^Q$ys?@%|I{RjvP%*P7H#s=Mci2z%TG60$aaBGhVLQRX><_4rYH*LD87R1Qz^;uEmeB;_35y{HR);IV<cR+<Hido~=Ty=w}i!@bycRjbHQroaKF(h5r6T&;QZHodxoapF(Z2>5OoCsdp$*@~AQfzSeDH%bsP~SS)r6Bc2y0kNgD4G=q9B6iNz^Q-6m!)q9`dGsJBT-eG==3YM&9=~6cWOel4Ro973W$|d`bEIAW+?1SiE-NI>hQBct7?}Hw-Njdb%a$-%%ZWA@p5LRn_%~-Q93i4Frm^06B?sXk(<h%!)65zH=@DfpMRb;Dp!$fAM8RHXeRKB|H;}6{R0l|E3u2sR;=NKq-t5GlZpKuVOH4kUCdL+J)j#__jN#m^oU^6at|y?Y&l5E&1Ky(AwgEVzzHSCB<B@iTfqH2BI>Uu^M3xeIN{{aCud&|9g+KDab;ZkilPW8HXk`hi2TOk=-3^K7qe6H@1lB1iv}P{n`Al`EH;JYCXP~<lg4SA(?ki{k9Wk3+*zRtW}7AWXZRp2s({`%BT@%8E0&lp=|5~*Xr}Y`xQ2}kok4E=nb%9g7s8{N`(zv(lzZ32^#r=&Fff8jF=fR!^_l-b7$WD?Y-Y`sfu)r2izfx+inpjmNX|E=%sS@zehtVdmX0F6QUU*;r*s+80L&SD#5HOsYMZ1gCs-fyqt`Ni^=1CATUC{rv);KmW`CY3vi3YzHR4~nWhMC`)0K*9tG4CBty;!_gse=|+uc3gQq;}3ElW1|W-erJXZqVAoGplo+Ib<4OLNj*=D8S3_?h@U3gjKTI>z3LL=qeud~X!(C_Z-*FDfJ%=N?JSp_#iEw;mrlyvp8*y0B>g2>|GG)_M*I0YQ1Czn7^QoP)Kqb`Af&_T_4_Y?Z{=_ue5s<29%r(#Kho@I<s2R_BkkAZ10#ma&3H{MKn9M)!w4PK>&ft2J>VwT%%F{<lKNhFwBxP>9(;=qaQU5kZk=FBk=I4c>AUw#R77mk=;AIfG_J^0Z(x@^GggfeNhPIpOC<#o_Ih=&{{FBbi3Ox!ZN{ntH6A%)}C>Tjwv2N-T!+Z!H+@%C4O<c>N$}fbA3{kD`l3@|yLOLpdd+tSg9AZpw`6kdpLcY|j3HYRDhIL1*u=spEe;B2jG`du|ypZ|EsUnN&lA!q!|AkAa(DRn=ib^`%OPFoUvExEYwXo`^OA89{<{>Lf@?VA{sTAh-B~w$87C*i>&w7@9P{gPi<`#{@DO3@MQaC*Z|POEXpfNg=lhSz;8M_o#F%7`1;(KcyY&QrRBZa+6u`03+TNCSYZomJn)~D2`rNfxo=Ax{(6Y>$A>0zZ%A^QY;Bo88%;B(%e)e7ZhPJKAjdYGxP+tny}XmyiFPM<zz5wB>S&JQ~wci*mIM^zb@S$Th1t?YIxk_Q!ONGai3#}D=Oz}8$&*{c7%$dN9yeW#lSpwLEyCov27WNVMqkpw?t}*D9el|@Zr+u9uW`qcSaPZC+>FCiIOf>D$y_49=Q)C<$?G6w~o}{OCkjm$^VfmU?h-NTzB%W$7WzXx*1sF{~L<px3)wta+d4*nrE11pf?&h8EXql@Z3db#Ia|P$gMo-NJiKIVdWEW6{S__#}Hf8*(MWK?UI1~xS#G;qQ{E$lBmhH?JEUt?#qTiWjVnHA*&qSq#z&uxd9H)AFN#c_FiC_VRQK@fT<{rVeF0n;uMXD$bq$9`lhtF-u3j%Aj;ECO(0}3naHaLE^y6<yl|WGx?0*^X(icd8sG`B(STI2Z-KqUGtS7Ps*0>l%9%Eko3K3NrA8ykNe^0^My(@i+<%K<_4)K+yKmA1BD!AB&;j97D$J1RgDS)T*rsbZ@U{+-1?SnIrP%&xa(LQr{~a}=NCeTaA=>ztq)8pyvP1n;9ZkN9iQ8BKDg<$nirK)?t3PlmTUR%FXwu5iSrBW!Fg#HzC4~ptaj0_z62M~uU;=eQk+i|=V=cR7KXC{;4{D%);y0L=g#l(9Z4Sj{AzRd^vf6ASN)DFUO5fg&NT?+=Kdu1HX4+F=0;RqeiBE86I*p|`qqXU6i0$oT6TE7Xp?U+<oAC<EuVP^YQOV2HMaxlpIrUXpg>vEN|5iFpQW4g{<xQXz@z-<GJJH9507<5yiTjw9WE=@c@p8R0W1&Y^0z;Zm^{h(6dsz9BMus2`emz|{LY)4@xZMsby^8xB>a=cjGofbiJm!J=Z>cr!7K#}+468<=zKup`u7z*L#u}0_xgI?p&0XBk$-BHjEkDHn67@>$EeA{1nWH~fh~UOGnGG6`*ry=#zd$FB=m1Ip^=B0fKr?!e*|fxSIT7y>#ID9NrBV^&O@6<^Mjker$>I14=;oB8_{mV18Q_D_!|1IKdH?FcsTDIsy?`UaCN~%oEtOhkDo}jYzIX+5n>+21=#hYWvEMX;nM=M46R?If#cz0j@K+d`wP&CGx6taHpQE-+-zYhH<89=An`n*@W{|@>Av3sGt28$eLaJZ+t-efDhpOuxkTt$$^{~z*!H-_+MzK{>5#@>#+0x+xFkR!{B8E7C#Z6(arvdsz7Z-A^s`bsrT8P_1@j3nIS8x?g^@;;tB`6%S%N%n9Rx)WkB|F<<9YYHtY0^a^OhH+!0UmeTc7HHp*SDvf{a~XGV*KJDGn80OOa$Af8e=}KKb1ot@Q-&R<RcExGCkTMg83~EzyPT3^u5~E>*-p--U-<~DI>5ta>L$Inmd6&QTWsW`>v%FBEb{ZRB{0cC~5$%w75Tk8~qm3^yXN{*q%<45VZ15ZC$(37km(G9jnpIee=Ix9BmH<H5^JN|FwS&qu(2dB6%V8zUZIef+Q;5f~s(FH-moy1;@1CfEIv8B7EpRyWa)K)nXf>C?ynN-EgRhG6>IpRV%iTg_?)mM=d?-5nJ)zP=P>@5G~W-F^tr<iYim9Iy`BIV$3P&1r$AC12uiKWo7gjS{sWP7(M566kW~kIpAB}U_Yi6NpanIM-SURfpdOy7mLaVfisk$#V{G~)wgq!7?0tRVKR~%Wr>z;vRIWoe&UW`!(3<S*lCP)8Le`WY*p4k_h__Id-78c0c5I!+!<dXG242ov?vk^e7=)b>F4)BJc%ZnOOP?R!@k*fv?mS`teaqQRskIzq53#Bah(hymV8N^HT@Fy3v75K+NkKOxUmn132w;%TQZ6Li<B|-@^roJ9)yAgmYmYwILLyN_>X8SIW;Or$jwP&_8avAdkVXqwx^<U*+$DW?vQ{f52~b7Y91+t6}U82801Ro^L;G&>chEdDj&Mb0s%SZ{wR>hJPcanu@W7Z2$3lQr;77A(-B5p<H0F{2iOl10GhfJvdD;M;cfV4gb1Dxs<nlF$iq(3{t4&D<3-2Ut2pt?%25i#@1yJ9CYtTBl1**vCF81_PqHg<jARYYSE=w{r&fV;Fb3;a<ADVm8A$CoS(C_;qmwHeV$~%kD3(WaNwSK%xZ$3z9-^$qJxj^<X2BU(b659fy1aLA6n_OC<*kFDkH6N!JSey|zup#T!G(?P5};D&Wuu1)r-GZot~Gif^F)X4q*sEw+nmVu0&Oe*h+t7jT71ij8Wkk9dJDqp-F8*wNsS-pC5T&ZdffEY{Ec_G)PdI}nErj)&toPqY?(;(`pGG#B(+|yE*s!Ag3X&;0h{Fp_Wkj<e~?DYp$R7j1a#@0N}W+kJs*Y`Y0k#2)n^yp;+Qd*UveCc8iS>{L9|uKG!*+bOaTu$OENNED?xDSo27xA9sVSsg*~<=w)_l5YE)L`J(vNgDQAuZL548lxZ+ExWbI!I`m5BM9g@-42P6^(eaV65gD+$+nn^wim=H}8FRYUWXWgR^W!A#O10kPZ<KJqH7tU&>T~syL-5vMW*Vlwu@IqNJgzZZt>ryhVbqUgnPErU@5G8vJ2|^);vzo2hK%t^IF_bnbh+*B|IM(sbpT<g3;ARJ97jKeqjAb);y&+Ap&=qk#22_mAKbcsK;UI7oGu$b`4`&Gyrs2zPp^?EmV|kCTb=js$mwh3#<rFFBoF`-VAo~-aY`9hc1{KHEdL7dp_!u0f@@=o@0=rZ=mNEh%o#TUlj#|Iv<}Y9*P7s)_NW6a_VeSAx$1EhL0q?$Jt!rK?{jdZ103(@DJnIa23s~Zuu|yrNq~&Zy^9@lC<`mzL^ls4m)~n&f^>hND)u@cJ6YKJ%gFFyk4*Q|PMAhTj3{UE51A&Of@={nov15Y?%)rI0wL=5JaE;3F;fld=d+1cjKazhkGuT1H@MNkcMq#5pHyly%My`iYJ#tP8z{KyOG`oQo+yMdR@|`aLd2=SfRv)G2Bv$L`PWZ=EEU=f#><wCT)5xHxLSjoPWs<4*Hc<<&@Bjbzze<w;k^q$e6c{X22#KVh9d3|N9V6Xlg2Bxud{Oh`bsIVJzIuO^&h1^)Ct1OV%FrN~8XKvLC}qCC)LHU@BWFwh#CWZVe4}GC>9jS{Y)($0v1v*%Z<G+P(4Oc`Tde#TTbgt3aLdel#X5(@KUzthMINK=&|@VY(bLRQOFOGJt4^hSJ7u(y+K81X%FYZ95>h9Gj|T!3>v&?#s_&|x-wjd=M0q(*Sl$)2S_juk)o@ZkL9`}J1ifuqjc>KrzN6-ntKhb5i?YJCxAZN4f6F+1I_KNhpBMH*a+Ld?&1qBHGRjd=$bzFm!}IQgiCefJ#>^b63>H|mLY*X?Q%>o9-;}MCgzBH=mG17`-4_v4fl%Wv0R?=X%h{46pbj}qSRD)10U{!!(Fw`@Obe=$>0TU=;irvUeDA%^qy(=s`kM+y&|)MKhL$sEoD@p=&_<UGD@bFCb<$lNw{zgRGGQGB1qlhH6jlMd+i4@r!eZ5ucTVq=Iw1Ji&mOZGtH-CT!Ror%{Hp_p=~U9U{A?TiDcefBHUybfmXJzFHOA`Ltas#kJS2I<sKf+HAR_?~k_K%6_yMf#_((K@+;#W5uACjG?55sSHfPnV-Ey+D%wP2Hmn+jpF<(;n*WUN?eeyr8()&JDGbg=&I+xUL>Tfx6#v6}#OLyP0_E>EPRVh7WPo|>HsYUbcFt!M@Nd2#N-Isg=V5Hx1oN=)(=%FcLs7p6?Tpt8+(Z)t7By@S4TpcB$62p)P7K@v#RC-rWBPasHKoArbl!#@*cr=nDL71lbKFMI0!S%&@D<K6B0MCI}|M}t*h<N^j4SY-a6Va6gnw703;k2Nvr(CYEv|LJrZ%jzPL6`(E5MC3T?riB6AsoMP6jfC{8N>3f;Q*@%1fw7oIR7SA0dWU~+zOoiFZCHdOt(NGd-jWjTnS91UVlT&_OlGsmD)*P^yl5~$KUMd>A=H8rxZ`a|5M*lLru2N4Ft-B9W#C1iE6q@I}&9_L+2xJXmd<eEDA!1<N{Bt*Q+E>6<E@XE+WUi_b5*3<~Lhsf`*|Xf|Ijdv<@W2v#ZYF70@uVAs9nr_+%%=H9`rqjOZw=3_&#g+JHzQxVF0!W@M-k#Tz8F;D4;eV#v2`YtBWgj~k-{$>Ekh9;smox@s&cr7Izb!|(&@1CM(l{eI6QE5obQnjNW0C-Hq<T5_M@tZ}|9pPNN?pDgFR9;jlGd*JLxz+=+B-Cb_}zdu#zv1**7)ic{}FDL~8R#?`<7T)PNi^7U9)#EXy3Z~mDt^Hab)0Wf!01m+M{g^Ie;9a@O3lCrykyyp%C#ZbZI*B0@+R-MO4KO@TWNUO|hcFZx0kSQWt}(T9x~~c^BKv)(_`OOK0B(<8_oWg%5sq6^*+Is~NDNdu@;aM<#Ms1X%+wQZxKE33Qcpq^py3;Va0Utc$GT8>DSxtEj&`ZOF|ArrL?CRDENaF@Hc{&$g%iMQ%UI&)WKNhY>7<EuN%|_l{&JKA<lK7yj-dh<A8;cBE!_h?E7$fq_ptk$L&@htB&+Sf26i~(2uij9!ZFEzQh12sGr>}yjux46d#7JzO}B(p30&spM>CUoX>Nc+b_vnNbeMVbm{$9@SEdK|E8$XvH(u~LQe#(A?O4z7A!T$&<4NUf0X)TYCKXD4H+<xEBCS_03`HG-R?`2flLppTS`d8@*vS^d_J*X>FP=iji8Q#8{+v3b?8-oX*OmeYojsAafEg!PW`7_o`>xX&9emh$iI8<mFGQ@Nw!MX|WBa8IX@5q{2oJ1qL{aBY&*`o0jQNI7rvuKdv*lVhg#YDDm7%i7)!UEboq`rs?A<iwwuR{-5k7d$fxjd)d>7T3t79zY!o=E6HY%~@-O{=Xrt*3U_D9TZ;Ctimg6PrQY@e}DcB8v)hOvF3XeS`Qax#Z|8n5a-)jVx!Ilk1DE>nU>NDEah>Gt2oTz+wEL;ONTM8tS4Gx(xP^_(-cuk8Tp_(aeqF?Rw$VNjdd-QYRP<M3zT1~Ku`q6f4F`PjRCir{G>^W?Pf1~AtMslKPtz9OY3$M?^Z7f`L5D}8H@yXQ4xf+Hi~fI!+bzy9;xc$?;1@Hc5HD1C7jzXURzy9>^-*d3bc?J|(Lpb7JGA|=*k8!yS<T}Wm_!qtq6x`hd3NZE4-_PLsAZyUV2U^M+D=hV3;TNf5y&Efabdi57_&%V2el1w6=J;ct_OJ|4wj_55I<D}%Z;%sgMw1YbIwBUcqb@?1Ue@P<8#S}xjSAd;eMjAx#o3y!n>Lc}(zM*|k$UH^p>O*=Col*{f2Y5%oLp#)8CIG=((OV2zzs9iDa<J%B0;bMCzntE^%;%o@PiPnL(q2e!*Tfe!(}=C2`7hO70k`rrho@*ybY}aTZuEI&Xfa`moHG<6v7iK|-FE1N?X;9589;wAZB^<fL`Y79`;*YM>{jd6vOiSlypK%!I$Cv}ir<q?e9rLnrgU0jeZ+0ci+#!Qw!7J4wWik=A~j@tQ_UBs+2M$~<toU#z~Ll{6xKZp2Q$XAGX{dx6XKoW1AqdOx6#ZBB)2`pw~y3v^r{D*_t<y3VUF|z2DJK%j|zC&nSz;E(UqJodE)QA=FOOZ3P?y9zMC2!=+GDz#RMsN30cH<kR!P_M!UWpI3~h<JB-rV`0XAgCKLyU)4D&fzu2!vF)6rIgvF-*0m|4AVx^_L(gM@yx_P^25J$KPvAn{*<3A#Z1`k<OycEmppRQU2nk&z@(t61rta!PdClZWq0%NhF(PuQQe-fz%C?cWPs1dx6WFd&lnuC$`-VO!W+55wO6_|$6L_T0DlZea4(G=)EZNJpTG+5+v+>?R1V12VbapX#vV3^%)7k)LdQ?GlO8@?h1w01)buA!45Zv3ig!scwzM^!mYj9<qi3)QD)?`L)<l!2%_wl!u?x@p_fFb7@Np%M#++yOz@CII<)<h#IK5=4*;_S`P5*X)s0nz~~a1n)bYO(9$$>BqFd?|a)cA7l+rh<j!AZc;`@%->|sG^n$1TOzlw74{jvqy-Otfsp|-^bWejzK0MpnKDl{hS+J|=VX9gQpK3`UU$O@=t;igILi>VN(^it!4+&|KrR&E8;;jnV`c~y1Ow>SB~ai_?BFTErvJ*DtTu}2JD;zuL)Blp=hk=#jrgLYPn2+ah&)DL<?Gkpy5}=;s`AqIs|`k7W1h}e8UK^jiNkde7nV12j^R;;M`~lFj&m0xE*g#-3`(2!qhu-hpKsk;%L={Zm1pW%Ii9qFk6A(1{9p&o=_75KfxY!}eiArukqwO3;I{tzwfd(i2{#0;Dhx{39PTWXKwyOo8C{3tl^5UAXT%!U{_LAJjD*$OgrtGG)tH3UR={1&QgB~Q&Rb}&F#oCraX^E@{=TAWP$Ji*ek*%M^wh^&h)B2Im&L-S2)$xD0#e^M59P2=$<sY44#`Vt{8V_GBFTU_6JcM;SAEC@^tE@2T71}QVlXdfntY5jiIVXvERq!hy+jq&7b<3w_mnQIZLN?y7k9l>3~<Kl6s=w+9=UH~77*ZMYB<RVdvW7<>LYcSE|v<Fjy8t&&hCes#F^`eXEzH<lq8~anXn=eK{3M-3nYZ}th1e~fi1ICW-eswV=D3jiWI5hZ@oD)4<{S4xXq6qYf2=!%#ijYOAcR7w)Wf-dfb?LrF$`JuV0L1Juxt27YO_{j-;WCJ8@QO&nvy}M^#l`;5eOHmX}(O3LKJUVc5l2!J!0Wz;PfzMtOC5#4s9*%6@r<F)O?zmukDe4K9uEBB}GCE>tfTHmrGGl|p!>fb#u3d+a1QpH>p(oIf<?5QF^E40@S?DX`*a0^x>zHiE`qieCNzu8Q)y5Tu7$UBh~l8cv@r#g!)keRD*FSiCeu6nf6QOKlfC(dsDPpD2&+NK7qGDIRy`3O^mVs>X(apL~g18xbNk6yc_*o^&bDfNnGp)0F^?6j~0T-_rh^2Zf`p)M6MhZA?M=7{;9Df%Ey&YN)E5(nK|c4RsSGiPfO~B<TTk$S*u7J9F`?>TNm?C)ov5F+r8~_)5|zhys94ih2rq`m#`KoClsD-7YnXV~H8Oe$D_a2aKiw0+fNyA{GvAQTtGaCL7Dr)EZ@dTYYgzNooh(y&)hD@JvAGeU7zUuU%k_D=$%3JufGu!}2*t7;@Uuybn3^<)Pwa{+rBs%8hdD)D?@G^Et%_vg1ch%PuXnoDi;z#aDVLyV&dh7={xXJ!zWE-9VGdlc^zzub2b8+#KCo437a!c1fnXw}s(FDj(~S^q+Fmyh-_)@Cqbdj9)wc;-e)#jg5`pT~m=;PQjmu)h>!wMIDYAi=0so_2`Nm&xnx;0FMEaX$f;{4e*jZOW{BRp-LpqPLv(uXu(RwUc6G-XZ-8SR|Q5#!g-mQ2_Kx{w9IY{tlV7I5;vRyai$46>aVTk5Y{j>$*##t&n-`mV6=Q)molfdB=C<(-kVv2%pFnpi_C>UPH~84PdCb@PzG9iMtDo081FCvJSwA533ENclYodx1*bwg(a?`v^kRBD_As+XRhXrMK$(LheGH((xpSh2q=hAE<u^Qxo)DXmb(&zUcvIIJq#a+z5u3wm(3v*SXdBZ#FHhlir|IQ!wV(2+F3>V;kjCgBFI$k0)>wsO$bfSi3M4z9S^K~x{H!1krZkv`)_qXXzAMQVCe-5E)1xB$TJ7tmu}PE!^+B?)gad~d?$T+M0V_D=xEh=J6CdkT!lEgM=P1Bm%f(PJD~eZiMtr*4iN$ib&>_3m_;bWJbGP-j25M9eTJB!m+y#H&J02Uk>gy+*C1%~p8Nb<WB2vd2szp<|Ulx-QHW=VGx!S(l+0YR%J4*vp??h0G1sE$5)Ie=MGPXEhZ&NFgr+s@uN44OKIeBobVjgNb;}sR2m%Q&Y<M4SFMT2Qo&mtAFXJtLBiZ1`uMNn3iTO48i%d3}Msholf79jcd7bvksQ0O-4Vgr@gkzH6z;X5*=R5+I@OQ`RWKot1#XjwBlF{(sVbpw=-^u=kE`;0v4bU{pw3Yjb2Cp=@CdmX<<Gx6Zhw?A}!a+u4fOO(Hj-4so)UohpqR)?OJ{A2~---0#eiv_>9BeA1tF(XN;6bZ?}48a=(L^L2iF_psY5m=AH>9<Mi%$?GvKl^8+gRHY3+AP<q0&2`1^h&}dpdWGvF&lJndlSr)KQ&-hh6{nu9SOH+3@_^focb#9z>SbF5gAR;hSvEL`yTy<gauIqkcjF=H8iHQP7M9{iWS(|P=r-D>{t5c37Px5>FG7)e3ujOlF0w0;e?6>pcq<3W8Ja9_gY)BglUr(_ow;;W37t#`J7l41|6(2(jA+HT|-6-ES!(!6Y!^`u9Dm=wc-8VJTTb1JID8mzNAkzClF+s^_9FzUE}<C?XV9_4+?qBKXe?Vkf9!`^7IG11@yxp*OcZZF=Jw0HDT=&mm_0fj%jpX;}P*MfSd%5Tw>;65T~n8BgrbflY4DV#sl6jdEG{I>60JWhJj(1d2Mk{szvTYY1ADumiN9<?gVyKctkdaz1VRX51GuMZOJz5LjhY`Xmk0$Dqj7HHpDC@4A(_18bu5lJRk32(C!m}aPfR1<f5p9zvcfM*QW6Grkd3^g|A>@GcSd|f6#gt@S-};71cIMwd{$+;3hghDQx5){@(e(1iNkf1>^nJiwB;fz-g9j^A0*J!A(_*oz`KQW7*nhisVlDIv>D|aX{6+P{HZeHfmD%C~IjeoH{JyHx0)`d#q|sg(xwmHSRpO^nOm=6pzleqbjHBU{kU)R(aI4`yR<h0(f&G>eAk)Vk;&CVU2o<fYKzj%gCm^i9k@sr9Vjz^XV3x!u0?Rm1NB=x&+rEnb9F6y{g`?41?xa)ZYVD<OJvK9>Duobgsy&cgl}P^HwH4%{iTXX*RAxxTTQ?e5AZZ2bKTMo*86$336KYV2>g<liiwO@C=}NHsN{^(~%gm5EAifKszQgfVx`9_NXw(ccV46qI!cGSGu^o4X}(zxSPT2l%C-hu^FH%0FxDa(ysZm;clbLjUQ29HQI0y_Jgz4MDXO_NXrK|-#H_~^QfGA@Qf@-U424e;8`mSN4ABpc`--J4)7v80{yY_z%+n|W=2A9jc<nd*}V!?zSG_wy7daU6sV3W2d{RO56AfQrrJ^DKM!|_N1zvF%aiw{g`U`?T2&#z$el5XXsSQ5C6yc-d>4Z??KMq!1lfi!W=**@XhX5p1trmogsIU?tMrIfQE(hgcxt`2m7!=4+oBu)%}W0_3=Snb=gY?4=K&7$CV#D96O@p_33`l}fngqEj6h|>9RmD#iN32&S0U3GHga>0C#t<G)v#>w-Cid;hU0t~OYKPI>)$C|VD;I(4nx96;sGh4%Tn^@MeW5hk6wtvH$aR10iR3g!D43h^P&5$sSPOqLWk!zygg4d?!#Ppx+0sRLh<>*(oSHEWeWAf6A2TGw~bymZQ<rn#*<%scraXBve9v*VzJ~i22HmBGPAKO@z7-oFx5}Eb(;NR8D&h|=Z-}m*<Sw<uX!CUp08zTV_UpCgA)&VN%dF<7li0QRRHCNu*QK+-7V|^tIq5qcfup~5gZVxxmoH~ssfZg&&t>PZQjizs8?#>0HROyd~N3D!=*$Iq;wt#Ko%ZdX3d$PNP1KN7$^&orGbHiYH^6?PQ0!(hC`3{>2C3%Hk|G3nfwp2(rdsIXa>zcWMi!=Jz^~iHDRX70_|*SlTAAWDcm4`6w@Y}s>*c!INRgB6m@Nv8}bI}L~gKo{e2Yli?LTE#$VDQ{S4Qy#EJf(Isn=`&$CNoRD3P9A#f<^J%h)ZZooM5MFB#ANV%}iE(+q$g-Mb6pec!i`EH06Fm_rpqtf6$zAJ^1#>GLR=3DR1%PzG8iO=<FU|`?qe-?&R@9iHCMl;c~_<;_??rpmGaTE;2Ib*~$T#oEa3wLW`%<=P5RUcZpJ)@W;FnCpTNvd-#w2E{IemUK9lT%aUot#<E)AL=e)MB~5CmIL`huJo)+Q>_yv=jFr;j!oHxeY(=geCAmtX-~%Vo~a-tqD8x##br$I1h*Ueve?Ohj?IMxy*#ZQ!}=R<LlZ-0L-7Ag{4j9Creu=XY^2NfSL;Q@}UE+uu+0IE(A9;F1!=!<AF5F%<8y-cVXK{_YY{ot|(fcLx(Wr!?X<JIH8H-dyS-7=tN!!V>{s@h*+%=xkPvfBZ~f1tnJi@deJUCrI32d5)!&I4BmzjR1{Y^YFVV5Xjc|3YN81T^j&vLn7ow6;&&1t?Hqz`$RZ~t8{J1M5tMuFo&fT0-i4foc+3877<@sI5ICL?grKf@L<7PsNaE7;V#trCKc=U3v=y4>F&MQmtjubbybmM(am9BuF7)Yxwvh<4kEqAb@j+`rdY9Ir)e=p<lL@GK!YJ*laAuSBUd}70jV{N}Q0$J=s6~7sh-Yoojx5Eer8tR_@Lb69iU69mBp~g&aCtLHrDn~Y<mo76+asm|+0b|nN)3<T#z<3#eB-|a>>^0cEd-u+O#5YCV#_rLKs<GNC7QHeLz{=jIQ<a!SNhfsM$Hu5Lt$19>j=}7dbkABa5guNp{tSY|7XKVswpnGKB_c9kn}vYQfYb+awlE3i`n+llV*{pWBjkr+J%U`)ZbVc1VSa|Pn;g2c_?;xYK00M^%H)=ZKhfXlGoHxaREw3@V09epD{vHB=%O}%~3)rd#k0)$JLwTAZRjcoTJmn$RvSm0UG`rB^SQ|dElyUZ%#zYmInu`EBFa7UKY-O;v17g!)36A%Q@I{A5Gq-h;>l4UumK+tF=w1z@JNgPEO(UG9zJZCZ*y)y!Mi;`VB?M#!gRafCiPmSbdj_qSIG_qbugvuE7E^rLqxK?1DS=Y6cyAaVfoQ03qBt_1q_ujz@oyxS>ad=vIFLz}lWJ3g7s=UV{UP{4im(;1>kGu$hoM^cdVdCky63s!>9hs-<PykBVejQ%<^}Y0G9-p9*9@S>d)VC9>O*18g=p=rlk=%$)D6m0u*deNYs`br!^}I8c^eUDXbbb6iSY28Jm^lrfYSD>4G*FOVVb=UKGZ0b9$v*a@Sk%^^<%LknuK;h*3^gjB|zFkfX1`%J&J_g6T7V&H+6_4r%J3Sxgt1;)#!s)Pr3Hi3+)^<=O;&ra%OnPkG=;V!#s^Yv3YchYK?Ju?YM9gx~h`3JiYq*IC@TUf*)W^3xjBpkg*V8@6>k0<VFcR5|u;T90qc*AQ0AqY#^1z|;XIR}%lNXK*(2WMouGx?^5G79S1V1ONpTEkswkW9LRwcz5MAlhmWZvUVhrav43$%7i)wnw?wNfwM<&*?tDY+DgLx)^alY&sW3=K7H?uuXw>5>Z4GL4BFB4WhhXX3Tg_lo~4uxZBFZhu$6%tAsi(T;kH|lkJQmlVSa1D*$Ww@EB#WD7S`@eA-pGWp-3HDQd2J1;Z*4MQl&P1bM$GM9@Mu8PA|M(B?4A(YwLPMCQeiVeWy`B+V~}$N#9sG~5oOIh&|QnqCh$zcj8G>b!e0kKt`X-aqMTyS+yB|DwS~SUy&3mq+3I#b^>iYLcJ(gA@OhE1Pfc<!i}oq`>BrpF5T#Rpu_O1*g6Fm5<p2_00lLA3cpy$eT4M69gZL!b<`3aPO!8-|28LRi34`S$yT<@m(mtcch^g^bmjglv~kC_j#Ck1Y_?tFPubcS<F5q4Vn3rq83otW`mU+uGP1+w|ZJCg$9j#CMXpa5Dg<<ch%8Kl;abxisyxFX2>_ki-2dWp@WP#p#&wtamqFeX2s}yf=wkvAZ_K3MXD$HRlJCAsM<Hcv?v0}I{6dQ<PpD{)^xDcv~^t+AnNlYn6Amc+7SIQ3bJow*f{TwL=bzz0NmF9p&R)Q%e167etGD6n=N?<yni#A{Q-|>I4YHVidA2LEcu?Th^e^CwpTR;DT*pA2t4{{fuxb?lfKSVRRU*RWfEr*XL2q@oNfpmlk0|B5ZqH02v8IA2v^#GAxFn@i`BqhtdVB!?Y|UHatL&J`KsD*YRm&~v{d{O_9tF+`*U2A`Hf}=MU}#sd>-&XIj{bPAPH~Tsjef#6rP1KuYl|Nhmi`Wsg0yYs&z!8R-ojxqEacH;#xB{sY9e)iJeh9&pv_O2P!4UKI?LtZXcjF`@W$zCDT&}G@2uEpsWS*i1vYfK<Y=UsWJZg!y7{&cE}^`{m$7iZ)h8v7W^!|<N_3)q0v`q3y>HxPLdT3=-u%2dtu@3tW2F&?z1N~N1Hy}({)+t?@BubuRP_+&F3}oBq(MvuLLiM-8%fdo79uV!|D?r6{8$3%I~rgUK(vAKNK^c)HA*V@hhv~ob`wZ3M)l5G9|f#S!~vlo8v49NNwNsLM$zU2-ok!g$!8a&s!9yTS-$H5N59fXo8iL{UkZmFG4AIiS7x3hUd8bu>C3rMO`3YWCGqm^RWuzjfDZ3!Bn^_gvzPlQYg{N->{>v!Vfur_YUN)(~5e)%GyDIt{e%Y&wbM6oq-39&pz-rmY4znds4EC18~j#!0;kki|A%#KW(z`znXet99T9C<^KVbDjTD$cXRC8nzcRyApw_-avOeGErQ#%6cd(}@+t}WYI6g&{8!gB`<l+>aYU|2@u(K<H&NO@81P82ojBs-?p$lTZyP@_Uu<t9fKQqp-o;scbuIFi0O&WE%H}Uom-*zlx3&a?y3dsO2n~Fd4D?5R|6!tTc)^5e!zjDqtuSz@dOGrsr)F6DsX=0Ej~-IOs@s~P7BK)%%nE~JYs#ZZoSH6h0pw<jB&2`#T+XvF?v8u*gL2?0`my$PMHFj2I`yF&pF4jV#7H+i<KPX`5i4#Xw7!bqycX}3_3`ZNpQcR1PgIkFdVhl(Y*BdjnArcy4(SNoy`;G^{@?Bzb(}Vv%6|ur`N|{X+sx404hPM;Qd|=6C(WKEMMEpD+#sTJ{{@|_ETT$%klhMgp~Pc}G=iEjAc-k|s#7@XOa8GAtNM(e)9wYOuFf1}k_k#{<1B`C>g5V=Jwca(+Mv56yCQPxGS=-IhRs_q38<(#Szvx3ia??NK8K;28}SFH0^oLUt|6956_h-LPY07A)rq?mIS%Lpk3%$35|&fTqT(L6CmUOL9#+60!bGRe@%n+cRP}8s1vn*Y@ozj+BN6h@TVW8A8dxayUfm5ffI)Ocs0&Cb=PihB--t&@9-JE!20cA&a+ZMT^Y!@;&BTo(){TP*I1V{l-g%f1`|h@L$CA0Kp$;=}3SVjpG>A%#EzPp9{{Z<l>__6lMjLHiJUx2q?fU#<9aj{u;0Hb~Da9UOdjT`?6y*jaD+P~NMY!i*hzKqPB_%(8j>;bV>K?zg(~s0h2UXZKRB+5gvF-e-wh+?%o9A9yh0#zeF$y}$dtcz@q$Ij0_z9>|YjzwaGK57nA`*91BpmG7k6Yq2@%^YYe_s0R71Nw7K{ucN6UewyO{J5TP^3`!C3XLO@f;C|SvJ(gMr^T<WD>DpbY^_Q`t%|>LgfPx(CG3_@KIyRZbk^Gy@3Ze4IO_#;jOeFXM0R4dpRngGL1z8pz3g04U!Ub{;M$z#vood1DKt4@(F<0?%O!lNE0<C0T#WkEI@TS2Th<+XUDqX?rswucIzcb%LKNeb%5$y4Vh$;DWx*(>tN=+DQaYm3&a4O0FeO9piLA<0mpK1Dlv=0KAMS2m?=_8CG|2<k>x|GrYH(o*cdUSC^3bG43VU+gwaM;5-UlChLDp8k_Qv@De#OuI4&rM1(Om`S11Ztnkr^QK|x7@kB&_0V?hN-L`W_~EJQY-hE0N{@esKlK0cNvfK>#RW+MayMt<Bda3Ux)4-%W!G&*Pw+$O;!x-gb`OJbdj>m;L;p#+6KBnAS-$TFU62z-2GrXe>ZWf)~y1e{Hmb#(B^1Y;hfkw;D~EVI$-s>-?j=Z?EI`1Y-?dcIxO)Ti&dA$PTvbL>|8r)Ia+T&J%0`F&NJiW(wIl#^JH6Jr^Pg*uW&Obnx}49O>jQYrXuWyjy`Roj_&HTSi>a}M%*$od^y&L%B0fyD2aG1uR19v~92(Lw}*!?Xg?V(j2BYGR#d+0>PTqiG!Y&Ig$<zH6AXtQ?>+H9#^lDp`s^k`wAINO6iW9%n)4{`WmsU!IOae(N9C?YmX=jiKB34*oiP`c$7f?{3}7Q(gOgKYZw}V?F0^Vf$O{o;RnE8-jivzkL?F=KkJw<+sh#x;_4R?+@tOEC2Pa=N9twZGEWDWn*Qnw*RxSeg@?4zy5NMb7O7q?$4SR7FLTLYCpr{9(3#6vU?9c$jt1mZq<4&dfL8j0W34p=x}6sEDFG)bFFK%ab45Yq?V$r*tmfI+;uMdOcx4ZaYappW@9y8Yx%XRs!A(n_t&1||5o=3W_;cU1eN>O?Y{Ni{`7t8{e5?D%Ij6@>^E+0|LpGH-BaPNKiC>uuiL_J-QKF*nl|q~g)bYsYSmW*J@*V@>-O#3R_@MKb8r9EpYtxi)#j`ID+;+!w+)SStP~myZvY620JC5K5Ed4TBqE_SnB+hhM42B52yg#2qqEhaZVdEx5G${l<nUC;@NGb%etm!7bxfCF<u_-$q+|_lkGlJ0V~hr}3Rff~d%bVf0UI~nOpOpebQ29uEJPF%=(^{!3_2RAP)jsa3_>6RsA=u?w*njOo2KP+&7l#vZOk<Ma@Ni!Ap(FEIQI?!j4K~i27u)rZVrei++`LBAW4uG8zb~!r|hJ#iEUHQ-zC@v%fEoS)>HNGceLW2Kbcs$d5<I_PSrE*34`}SJ#*qxOJqi+Lcw@QoZab3&T#>#i5Tk7+J)T)Lu@42_7G|<0kRG=R#W>Iqgs!+fkw%TtY~uq+Yl0Of9eI!LVArsy<ridBT{0-DcTatA)O>mUOY-m;qYg@=nyM1=m|>Xs@o!|^BuXiY2fpUYPZ2iiCu0O7y?(Z?W<{rh%&&iktc_}BfDDB%T(d*W%1C^J)))bZ{MhF#kz-v2lO90@*`esad)<R*v5xwZ5YQj2<Cskv$e`@Q;@A-FtwhmBIsa;b_s((&<(emu(Y=F{oo<RR^zUpDQM^SD4=i$pYI^dU#GW8u}W*H)l2~kHCL3r!isx=je>?UA{Kgrhcv?!h23Bo*OWn*TAYeL#2K49^Xa8{T*CFh_MRY)sc@eKWdMvI=<Qofw0}2}!)COmw6QI-gYO12leIz%Urhi$m`vnq7!ZmKB(%zX?@+Q<uoUn`3T{CpOa~IiA!#&C*mwlqGw*!)PLhc`y`93=V1$2ohZ-`FIbms)R@038lt|@(D}E@yWEyD0$lVIRiEvc0mzaiqu<UWI&5b~Z*@kIBW~1mMi#5RAk5$JM%d<!9D(xR*9VS;)Q(WHa|A?;%aN=+k!k$5xIR@{go3166k4$$0wpNf4Kp)7XJ2x5CiLIF&>rcnvKnWzcPU7srm=rISX!HAW+!XBY2axA1aoZH%DbEga{@R47&FN;5Xouw}C{|Tm1w*kkh@(z?sbCGMN#skSo8rdJDM6}|tR~*?1(s5;v))9Dj=_f{fcwW<9jA7}9HRjrBH$Q$^k}weO)|UF-;z(08fH?T+4N8nPnlBR%^bSAhWk<5;f9HBwAA}61Ii-j@{zIdvq8h*exZNW7_4<1S{_I9Bg$srS-iy6bmL!6?R{~)=s5%*Y-5o{<i8Dx$hZ3}OZBx40v7<LmAA$hiuS;ov|gYi6;=e8xa{Y#_Eda$E%Vb9o>3+fpG3eWTQW8S@=dIn+fV)eoz|Mc2a{wuWhMWQxz*1l+9)8#+-hdBjs4j`&W+7Oj4;+MKUU(ff<gLGmv_NY8RjoYX(&set##`hu95k<Yqt#I1DdfOn#qWW9DWVS9vm`{ICOs@$K)S~bX97a*j?ZZ#Gol$wwRQQp(Wm@h-v|Q5;eO8G$EEIJlm{<HRD%rysv(RdjhV;9JYu+J#bTV--$+(CypY5*&AjfI?Tk0GM;d1VA};~9HchE1p`I{H$xan!z!PkiZS$By7g#nP_n2B;VSfKwm9^Tq%tuye=lkTy}!UoCBHU_j~_paDD1}}Z90nHZGH*{Y=VBV#C2{s^l4L%VdXZwriZM@gQ78%G_SUaPl#xszyNiW4Y?-aT-11?6hCv$f=ZtV48HGv05LD9kBX`o(c)Y}uKyDPh&#tvlAO2CGJx_cH!yQ#&UwcV4Lfe@!*yZ3z%-jh>H!k=JuAbIi&_(}7#IegOv;gHkR=a)H~wK4Xof<c{7pvpcvsf-@9yqB!z<NSQaxYoF@7WS75z$2Zu!;^09JC)dd3Ey_WJ6t9;#i!jt(BlY?tmqXDZO$EUvxf!XK9<W(Oo~mWRo$pZ;kNv+;ncH8Vm!d>Hwf1OfbFS01-`!r~m3B|0OHf*x%Y(|@K1oba?U)A9?bFbi<Alw%thf=FYs50mVPNh+X*n{SE4Ir!Q4%pIGKZeQV0YDH$NPw7r2+HX(uk0DhKC6s&-L}5GDoK+LKk_olB(Qj&OqQ5Jp0vh(IH?yq5I&*}jhxZNyP9|JOke%P|vsnK(h1}iha3sz=^oOYep=*1C9_IpO3hPag{BEEHmc>iol{gp!g3`C4%M+~UpDty`zM5KJ#{VV926B%Bh2|@&J;^5bVXc_>uab6tvI&=*B%9cTA+jPcy#T45?3Qj<Laex2m@ih8$b#K)jp@WR(pF@}%QA3g7vHuIflR}(Zxv*AJ~KNLw(a=#+=}B3kb}>GJ9zL-ACfj2sXx#*1oYlWl&;vd7S}mb=CPqFudWmlqcN<x{-GZKHs~t4XnXl>7$SW2Etfw+K^uSV&BRi=(2}d?RB!Z((@}D6X$^ney+cJIFdUiu+G_p_45Igyp7rRP1C5>L)|%5W6w@R>snOq-l&S`qHlr+}^x=a{DD?L8@%o<Dd~&YsYI8=6!oWuV$2aSJ7uh4~LX?O$hrR~}19Y!A%G@l@GgsXYXe@Ms8+v*mHWG)&O%O73BlZZ@1$Rj{swT)io}rgxFP0MHFT}tK`&kRn!Nt=$jObWuw%3@DVL{@+mn_`;VmDoxHI>Ryf{iHIc8plEfv9vuu4r9NxG14u?M5$^<MPsa$cS4f#ur04+H_ncoxdYHNGT!C+3muX10IyTKiPn*7fUw8e`#?%E@^5mxEDvSnk*k4#c`+CyMdV6?vH0yUU8WpI!WTWbR0>E+>MNZ1s82e!d_u@9z-cY3wvVvs+3X*3HsJCDewumXd-_vde-d|n2&QWi3Rk4r?eat8Uku<lL#UbV*zSrWJ=M2&KB#A!dZC|A)uTWuNpR>W@1x=B2Y~7d~!}O37CK~$ACi5!m-?_Dqfn18)m#dI+{xk;IQ0Rs#}wR0=Hr&xSY<utusB$`^$sirdl@~_=Z~toT5{Of2?^};4=bk9ckF3--;Y}C&IwBF2vz#v+npvd?J`spy1kRF^y{qO+7<P{ciu*@(9iUjwiP8hi$N5Y$tGA<_$3A8@iomgUn;E)ol><`+y`Hf)D`c{|p^C_c>%7X6$_syP`QHfYI<TtaE(IXEV1ZKZT}yot{!zj1V`$FcLO>tI$om3_5krXJYQWIq(xow957z)mNB&#5mH9@&qzU1kvQYSdiHwL7v7Tc40+8JA>pyh8Vn1qwA15g?SjFXBmx^oQWfl*Dez+$mLKyDPp5%zzOeKJiLR<zt6)ytLNFq>9bM+IC~#vU54mZ592$95X$df(M(N_YUbi+c30HC3c~z;@BR}gL9dkiL2@%WQx}J&0K%EKiFnceZi!r^V{Y6}o1x6JDFp3$GvR22+;>A!M+z9hqTFq$Q8PeS%jBKtDDPkrh8)J%wFHtlqseq6eE%Hv%Zmk*M17)$c#VK0DfTd^24RQ(lFSN&&?9x!Kl>c#{D&6ve%|YSMaFByv#8F`k$DMi;&5|!O~4YeevuMGbCj8q)uX|XRXtRHby7nluqla<<OUJkOjUO`oNa+NN(3}&uS34aKFXiREu{|qqoNMlrW!_RcYtbFt~wZ0f;N}b42%eP=z%8ER?4&|vzOrG0$gLsO<6`V{deVuD7O4>IUSNs5MF{+rv%jg$r14Pjz2kDD=h-%O`IpzMU?}BO%!jucXD(GeECHMGt3IiMq25t+#g?^*S2H&PcFPQHM+Erm7@~fyiHNt82tT<uI0PB(i<kANNk9CAhnPC<XZR$$93)tO0k{FiB~BA+M<UoYHYAYw8=&gn6*HbbFUl-`0q<<mx4_vY(8FU&~zc1Qp-G6kjA$~^0X~CKw0w#rZQ3*cjJkeqgblp-}X|frl?2-Ok)6GG&%fXA(eH59-*Wm->!1sW<@)TefUYzQMDTMkzgb0hQ-LYUqyaV4I>0)C4z9vw5?`>-lmo2@Pyn$9hYRs`NbCx{+eJG7JJ1A;g<z<dieyCXS7>kCtQ2?muF^}Z`^9lsSSX7L2;O_&b#fH$Jf%2luFmR`O;g|f>KIG7X!TRj9YTS(9<y<6q`B=VLyCCpKy~YT2kQCylMA|E4|^>@4RDPh&Xp05dXDjY<wdFGA$sna5)5;96(qE8@+BFX?peiV$>czQcw%2@W!0CwAoqIW}hKAp(5SerB!$37u@cUdJjX-Y1&}JM=OW?Qkb`;o~v#uZo~U|z&w!x0yI-lv$CL|u`J?)c;}xhxzoDS2<1~rj&L`-c0b}$h5$+X)1lHUO#{pj-Ic#3&U35Vz=&}OmX)|a{G%$}`OXq8dw*%W6GC*=6=SdReF>O$hG=*3HJ1Zb&etaO;f3Z?*H`1m8VWx-q1;wDCX!$CVp<F^A~dXLdY+n>Pc>L<<P0yAnOL`=KnBSP6I9^|M0+!%hL#QQ>bEu$d#J+=pNC!;VD%-NwG!K+-96VDJm&Z+-pi_Jy<{OrJ0Av7U_--rcnX$2C*{2DLrigZ9t5Y+Wa>=L@lW%)fmr&(F<)b)T_2BZ$VVdH#gSQtssKz31hX0$r-xfvm}U52KXcEzHO7{NQWt$gGi6D6Qj(nQiI}pYFtGu~bYl8nmee>qAvhv_P*3&qxj1Z`8KnS#dNWtg?ZGlHt_e~jOJ6AHRV*9%i_-ZZ2K^^tbGPVs&hW8}AGe;sPAiWQXia6W9rO2m1&={TjWo)J8Ra&$Vxry5so~f(+L|{`#a-zPXwk8R4;+P1mQodMppZ|d;KL`&ns)N?p|XAsbntd6p?eSH4rqA?5;>;kS%f&KIXB8vu#G%!#$H@g@=rwfrjd@UGy!K+mVNe9s;t7KrwZ<c3AM%+zAv^SUyz}&<@G_ZVSkoaWB-+lD2hqHiUM~ZMuNXu#D1Lt=z-$I5_hLZm^u=<n}wi()#55~St)s6^YEs%7+a`(RQ3w7ncAnH)Ys&Oc!>;&iGg4Z?CI|w8%{Va%Lpe=f~rjy_*O^*#A@nf+{$(MkDa`Gf%US73M=mVwFME@5dH6|q@qGN;=L*mbcPP_$=KGF5EOjn>N+n+i{raL^1X3>pEiufLzn>(g@sSR2#<&vVEE~>z6+0E)3pFKjjM;nK9$rdR@!ovdoDrGM}}OnzD*fx<bZg23xZ&FhWBl^+LtIsBi=mI!r2DwbAQ4NL6CuIYp)AB>{lh7iEcBU=#3yQ?PQ@(`JkceqbXI2ZiR`1x(C1Qk>05ce?Jd4#N7Tt=-BDWb!z`)8Iv1!a+hZ0ILAmwe9l6aY3FNyhN_IXyD(#8^e}WdM(pr??I69Y`tht+f-PX{8^^t_iYE`?5I)5J#Z<W5pa;ZU3Ek_^?H(DzTczi7dV%71l0#lZTn|C$J7#B>{3Mg@cKAfmz=VVbbJO$$B}t%zw>%au3<~5-GIzp}3W{9+TYygu2?~>#?^K|RGjcIGQ&v!{JD0aX0wR~O@~LYlw`4(!eFi=Ajitof)oSu<I8K34Ga8=3`#_L`Tv{C&Q)q>z7{zZFsLA>^2@%GzS(QPQ;yrE1$Z(nOQd|Gs95Je;i6y2O__Wnp6BlmJ|KB}z!){?>%aEB!8H#SB=p)XpE$A4*DHD@CE6FHGWDS}61L@O2bRD~xbc{INo*~EocNj7TS;h*vj7Tt2pKN9D;)%{|HM$n5$7E$s=$D0Ap=#qyW&Bp$G6l2BroBnCb7G<^lOL?w;~V`aJlfil(*#O5P1~-F5O{Ee3ktK5I#Td^#0!en>_c~J{Q6FuaLA3-<eF3^?B3g>4bEUDn+bfGZ1@TEIamyS4h9CzkI)ZpZL&k{ctkbt9!Mp!c>^wKkPZk2-IVIjpT$3~^M@MJ_Evv|Uw}mijk-SOMM~)L?JegebD~{AKO7g5WOrfAPVd|_4vZZzf8d}LiGy?Y-Fy#DmqokVKVpua$Rf~gvcxv|)Q$JK?<?t^(gMGG%^mgbiy~7RhE&#MAqa8H)!D&bo~NI^FptpnCStp%FbRv+lx5duW}^qngbL==Cr^#|&^?WXM#3jOKF?)!r70|Ad^C%An>zdhGK}~hoRFDDOfGF=a7(tQ38mW>KU8Ldi+$N*AJ?s*G@SPG4KcUFaLgyXEM;Y)30=ZcBt~~bxz#MtHKTojof?SKV4sd;$O~Sk^)nWAY2)1Emyt;u?wm<q@CJK~z)vC-(S^mVu_J<I<5u@e1?pF5xX?}HAgQg|($H+T0QyW61UE;uAtp}ToV+=^LE5HaFuq99+*2d*C^4PBKgJ5MeK<;$jOZ6ik+0n(N)6k^V*KPm{p0m8+5bxsA6HXo5ru)iUdvaA9kXUT8#0M0rrW?E5l0P4RoAAgi$hq7ug2uKj9BVz3#kjyr3s6>ybbD-SQBo9DxZk!ZuJy+mUrNRXG51kc~}FIKzhwXdX-*LgT$)@lGnE=wDIHh%;99-$ocU3s5&zSFe?cy9sJ{g{`<baBoB0VCJ^`Bn((7RhqgMrfC*KhhP)t@t9}UO_;J6h0=62Cit)KM-{!mj^?r7HB^=W>E{ha*Ezpp5|JC``Z%brnD_f)btpH~Y9T8W5;`piB7d^uIG@347VF3F^hnDuBFQ~+T_vLJt!NTW622WVw1Cc#zfXY4<j6dOpb$u-55{NTO0EvsEo&CX|1b+tSvnJ5v3BCs2cuUEa#}mVwZfZPo|8+QwP@EM!^tpRaniQrp5Gamu=vzq8O|s1<FaCwf!AxpduAp_3d=ku8Fb)2KGeqL7<I*Gz<~2)V{SzIGAYAbz11pnohAuBwNa@o*6b==`Z2}~aTsJOZJfl%%tFSmS+#F)P!rspwdzD<-_wB`8pCVxgvNi`g(qa5TCSE7olD`>nL?}B%pw-b!F@DVOKg3qwzl_X7^NNH@R~|0QY}m$|PXq_uu(ZccK%quGUK#5nu6_aWor+ey)`q99*6Ci$uTrbvN@m8nVY;(+JwA1ljpPyc5W6k#K1ZfHf7vKojL#(!Bo7@Xkm;k?wH$qPIEoBAT1uPvwXc9ZV(GXwYCX4#B-%o*>ZCwGpb`5a0Ngv^_TAo0qk%C*a+u&8Fye(=(2`4Dq}M6zoWKk30_rY^I-H`=)ED=8U(K<Ia6$;R0<Ittg+~)Z=oY=qZ}J)<w0HGrdU<+8OBf!TNZC78;OfX19obXkEof(swK&k2mA2XyZLI*rW^Gig7rG!2*Y<h}ZD)xXFc;}frr3^((|vuz9-dPZ>XwBkRJz-UfK<f=pS)u1l{XQR%OI0A=-S9uNuT2sNah=DA0WJT4~(|TtQ@5^vrng^&^1}2+-~uIDeng*aWG~S&W~eg)9DLPol|^QeEHs_J=+#a{93n7nJS;49A|Xg3}F{CbnMDaOK;5K>(-ku$tc(?ZhA^OIIsMy?Pe<uIZtr=Ia)ypOJP6>`uJ1pNWnZVkT&jqUpGGxxz*mhbG8U;T?^}u|CKL_`~4Rp93LEdZDFMd>WcMZ`T}<wD&s56jZE(U>3XHU86=~Jhut22xh8yx5VzLajULl>#nYEE>SmIU=j-ZaXf;w4?G>z4|C@be;psD~Q>{Q(7h79|T4r%7R08^1g7ngY$wc+%R{E$)#e%=-mRfge-|4hJB;AkJjo!uB6*4=g^Z{;9ET}6UQ4#bwox8N|Z&EM%3M3+^M~3vH^!cg;ZzaBB!n;mWw`Y5_+XIwP^Lnd{Het<ywqSj}o(BWVBOb%-yCsQl&aDCa#oM$6H;(`A`)JXZSNFR=f8pHtS4Qny??=!nRZwQ9oe04=-K0-(pZUCzP_B~6pe?VuScUT?utym_1Jqb0;Z=f{OTDE<vYjIEn<r~rB{z`1sp8M7#0R1~it;gye<CO7Mq(|Xp7KEoYPMe0K%a_2JTpchDnj&GTG~rUytG`a4u7-Q5@byt=!%h<G!anyGH5}pTvJN3w1R2*6*g}_l*C>`Lp5a>GzGD^{*M(=sb^dYs-QlpKV_oi2c&ST4cXv4?pD8W?hSuesGr!G0#7dQFpgTDglf|iequEgQ=J<F_9l2G#cUBwCbecF@-zYlcn*ecsLqm#WoXwqej~$T?pF>?P1{g9sjlxmwmKxTkp*crypY+?g@ttqRfg?4xyaZj;EO2K@HPV`JC)f?s7C#0a~`ryPJeJMtsX$ye?U^`V5v5~Oh<B)+H^XaC6;iH<kDXX>#RPSpqhp)`E`B7*1wz!hW<q884=SBA7{#0pPZ|76U4KWO*Eg8_se^!tu+K*@vGJWR>u6<5QFO+5}Ft)^ZFPFtD(W#{gvH$W{WH>Jge;;mC1v611azGGra?W9}ZCU#hMuWP_+OTMJ5hPRx})HL!wV{Y(-IcXSr!+hUx-(vjNR+@@`88b1Ril`e~Y)QDN`_9jc1HrgK&8n4IkYEz~T+-?${g>N-f^oQz6kP^AcqW3-S~<I55iKwB3FYetsi)_UZ?f{>RPv4~uMId0BJ1`31%F{JFnNG$<}?_SEwAF$+_%U?N<fy}`EEoE^Wf)6A}W~ci>q9rtpZ^fg9K2)dvTyKlnoBvZLwbEyEdNm(~D!QvKlz!wKYX%M<YFk<t6`YBQm2qMbxf$9w%Ljzr@T8e5YvgQCH#%pK?oZ8fvQNoiyTNUx_vWQ;m6@z)jrYTmr2TkaFt*EZCd>g6Z>o^7h2|Bswib^^^ecmVG!Q!T!JD3)>2BkTixrcudl`oM-0iOCN=7Eq(bT$WX=w&F0_>$nA-?vuA&Q3#o+){u6%psNW1WUVM+#Zxk&(}6AD~AZ{B0t})++2vkhj;^>x%os|3FBBgkD{W*9pX5g9gDI{7WMcCR*3g-%-HO5epz;@yu7>MDa6(qe|Q2qEieIm{oX(DUa0IWbWBJom-Wf-Z}5Nu|eueB?gb+Yq!#w`36ntTR_VPJGQgc{erYZJi#t><&m5)vT%HKf1#2zFm}IGNjb)#wvuFL5ub;bSHB;GG4r1qI6a1s&Azazfh2toU)grGHDQms{T3c)z(c^^GAr%s%e!-H#B&AGgNIXAPi{`dPyGIZ9|TI585fE*eJ5jou^l%~@{+eiR&6|Ddh!Xu3kn2Flb_<`rqknM@ROjL=x7{M=}ye;k(Ir0D$>ak`i$x!*7#so7bXU(#za*<pjOyod!tZjE`x3r9}|o~8laHE*RvPI48Z!d%wnYT`Gv9`T@xnls6%9na2>&bs>&z2_FdM3ixR>VOeYu_<VUo(7B_v{7~DjiKq*t$S6hF=?|US4B<+@tCc8eGkw>{JbH)DA<PUM1MG^{9$1|kU<}1e}{l3zZf_K(@U;wMlSw0ZAg0E7NszJPi#*AFGwV+%|$T*tj%61>II|3Jp@ra*x|E@P6WX@Orxn$Imi8cX#jwgS;C8AWuZYYa(kZcfl$N10mU+)tMX;+D#zHPb@Wj&gUGqW3igU$?;g?g0*Xa1YAILt2&-xCm9+^RyV)&Dn2pB5EBB3j~yJcgM-7L$pD2ueJu<4zBwv6f%Kh3qEaJ9^O)e!1=T^RBB)oui#S;9$(BbW`Lhg|}@PKi8lDj&7!LoUoK|LNRW@c+xsN_uHmmYL6JM$mrXLF5PyGRq2H#sS5zb3EgT6;^4Bv%!cAywtP$i2WNFg<s1P!FY9;G%2~hIgw}A~3Tp6W9rG+?kJa!zEO!2zUjBOz4pzYT=dd&?RqBf??!dOLzuKU)8ynl60960D+H9MZqUljJy?a$wd1^4Tm}hT-kYoDO{@ME8X^eko@iR>MY1(f~8z~Y84ebQUf6(RxyOdVH@v#x+4=4CDJ|fLzkt-G`u(u+$?A?GlsHMWA)laBIl#^cm45FgI0jTnr%iEl)>;PQi+!`w}|4}QPl&r(VF>UAl(Xzl{m*4_`aE5P6gMFCBF4q0d!mep06WPF3;!>>sEC$oEp7V&&y(nCrG)^4}mUE*E>ldDPd|JK`CsTf305BnggWPIULokvHDPiJ0X7U=bSX8c7n8sXdkja)wD-M3th%q#(diuuhR;c&w!5bK6VLL_V6tCa{*)wDfw1j*+Xlq@(G&l?DhCYoSjx>pMm2|`-kK+3cW}WF}pLC}VaQ$;a>G>w7aPMhUj`|7}Hut|qyPTaRKGdYXDpnR)>SB+8YO}C^Dir>s`Jr+o>TGEB*fgv5PQ<NU3o^9NzX1?y))0$>EEc3pP?8{HaS55=+$|57Ds{>g`tqaF{~bJFDp<aW_&K=8A?~kf%HsBoA3Lp-jl;3O4*{wjOj`M2xc-I3>F2cX590g3LilJr$aOn!g;;k`c^=jCuzgc)Je%B(POr($J>6VmK!x)9nZPw-)EcI9b#f}J^3U8mM5qw%3>Iqp>IewX8~-;qDlJV3l+Z0W)^)P65za0kTcoIEkM3{>jh<W5#1$8i&X4>!KZeJJEDG(#0Q?(7*MOEDSQCrFDEyH@mZmx7JQUE@Y^R(Mx9`Q{#-L645K(B%B7acAB*}-F?&~S|e$h2aPi<iX@87CjRxzhr@Dy>K-212Xm_e-c1Xc#iVI`%^5NN^`8x~fr;d9PcKUl<Ud(sXd`Tx|)Bl<iR;N<s^0`B^RP0}j%lh>gkM8CVIZNO4_AVAzpW_*4PC$Z9-7fU)%eEm4ECTwA-yaX!6;6yI2>bl`AygwSF8WgOUk_d0FHcCOU;gb(wk4kZMrlS<^`K)5huQ!7NTAm8n1nklEaQkA(9t@rOouLz@()BPQ^@_aYsebq#Q>XAu?rFiCBKYOYPr0KqX~Gm*!@zXwPn#_CCLg89`Qx0Hu{od%Z{<_;vNf2DDK62&3u~nA!wpqYX7on#xaGsI7h{took_l!i%h}@7C<(O4itpRS!$)0DogkQ*Coo~-H(M(*8z?U_xPgUjI@Bz;_g*>7LHpqAan`L1qS3N9R3LRb8KgMP-L#}_hQ|lPoGJagzFK@JFsn|b}8qlC}P-Fz{vg3s1O4PC^-Y_Ab<yNd2$DGn7m8oYPh_tPM8z^iSpQm!dfgA&)IW+up$F5@tgo;P<ci-fS?Rq^@TkDQ~A@hnnm~HsnkQ-qB;U0cwzwX3cn}Whe&5mk!Kl^D0cCBF2JQfH{80gWCLziPf7x16X!hGV<Upcrg5}q27Rt~uz>&MpbU^4HE?ubFqFBy#Uk|N0824}f}=52JJgdPikT6rit<MB%TJ($#J%Bc43POuXDC^=$lnwN_de(XX>)KLEn}J(4gR|AOjQ28>d3Xh6+KmdMw;7Le>Bu^LyEUfGQ{Olg%}La-@T~J1oZ!p(yU_B+xTKR{!{@$Mmjv&U%#=*;K)b>AVA{e%dnv~3ZY0GB3G{XOe{@-=aMIPBt{JIk9}OC@jO9Z8;?!WJ!_KdIh-RGRhx@0D(oQX4tS#Q^!!U0=(@r=h2tljibVtf",548835),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16785},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",13636},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27709},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89242},{"Mix",24138},{"Display",29357},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local free_ for k=0,15 do local c0=player.Character:GetPivot().Position local d_=CFrame.Angles(0,k*math.pi/8,0).LookVector*30 local ray=RaycastParams.new()ray.FilterDescendantsInstances={player.Character,workspace:FindFirstChild("MidtownPatrol")}ray.RespectCanCollide=true local ok_=true for _,o_ in ipairs({V(0,1.5,0),V(5,1.5,0),V(-5,1.5,0),V(0,1.5,5),V(0,1.5,-5)})do if workspace:Raycast(c0+o_,d_-o_,ray)then ok_=false end end if ok_ then free_=c0+d_ break end end report("PERKS91 free line",free_~=nil)local cop=dummy(free_ or player.Character:GetPivot().Position+V(0,0,34),true)cop.Parent=workspace:FindFirstChild("MidtownPatrol")or workspace local ch_=cop:FindFirstChildOfClass("Humanoid")ch_.MaxHealth=100 ch_.Health=100 live_(2)report("PERKS91 a policeman, no stars: health",ch_.Health)assert(ch_.Health==100,"they fire at anybody")
me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)local t2=os.clock()while ch_.Health>=100 and os.clock()-t2<12 do me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)live_(.3)end report("PERKS91 with stars: health",ch_.Health,"guards see",g.men[1].sight,g.men[1].aimAt,"fired",g.men[1].fired,g.men[2].fired,"cop in",cop.Parent and cop.Parent.Name,cop:GetAttribute("Police"),me:GetAttribute("Wanted"),"after",string.format("%.1f s",os.clock()-t2))assert(ch_.Health<100,"they only look on")cop:Destroy()me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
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
