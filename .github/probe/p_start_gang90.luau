local PART={start=true,gang90=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpx!nf0A#WPdd_uOQ=kwHaT~zv@G5T7<ap8jzP6aXMtyhhKD-x5`fS@jbQchv8K%~yrzOy{uee0Xw5no?<vXmnI9We4z>mzxX(Ex`-JMOLH>EpG@H)H>j>D@$S_O**kOddhnueM!b8+q4`Wg0CW>`fLx5$1_5<vsGS}a?PU*9>e#TDbX`Lpc$E20Df5oln#00vALL8${5C`}V6eK2L91Of(1)KVKvm<hv_F=<R5lZA<cs?}~@#VVc|EYbK%cphW4%%-igY8G2vtG=~nY^G-P)vC>C7<p&5T_0bsg)^>~zSNAhB!|q}iLb>Zs$H9uRc@uCT{`JwZB~1|#u!VoKCBKB{P+%4r#;Rr6#@!ap1=kq@WBFRP_w-wkYIww+Uq>6y%zEkWty?J^RIq=S(;HSs!=+NT3q)?59z%)f7URXHO5-5nkBoLrW(##YgFT`?Y*C6Te00pn+H-Y!un<u(=xW&#j>v$omj=!zV+m<v}%p5{z-0L_tk0btX1rrJ6~?q*NGNewtDuK?R>n!xo#1K0tqD(OfWzQ9%P_oLTLjf5v34H69!5dC|RI{67`u%%F<eGKmsKUls+hBXka#&Fc>m4JS=cfSyr+8BCXAr*<K(ji&{t!dTM;{V>8!kk+g}Cv48mSea)(PWN*<PdBn#wjLv#(w$<jFHKj01X_TrEAM6w{XPE_mmMI{v)!LLlU$thPueO=Cm|Bf9owi!6F`YU8#TwJFhGi9JpR;OlzL+L0mr`qK<~-hUu+F5nmSWl3i4MG;0$~9&n5OBXfyu~B9vvH)iwq6wvBxmIqet@9Qo+pp8P=@S^Y3q}Nytl7(Y-N!Yp#1sQqFYdd)bK)t_%5n>|WY^TcxhosH!&8FrBnZzGN=0yk5jvBI&6_4FzA>ZkS{m#j`~_#Ql4HonyFH=lu89zqmf8W$oHc$`sqHKg+O8E8&~3TSjl|fMR6|F}SA*x5@KN25YQctSuPMmy6}1T|~6xd(ZYf-VsTrPRPeOuG_$~xsT%FrlIx@jolX_HP=>Yq{iB+YOHuVBiD_*=C_J}oma9q$#1$*+&m4PvG)(hykPI#{3zn%7t%>@8~KHKp_<6;L$>iZqOJ*joiwtA9N&1tJ~EL{-}2Hk;k=#+*{DJ;5^`~}!Kv=iM*Oz0gNxqA*_}<OcYIqY95=_q-r0N=&Sr0p3C>A<$Y@X-!vsgF+K6Aqmf&*|*Lj@^w~+63W~qG<#WZ74$VYkyrG0ks)p$;9;`DwkcJZuQrB}1q-l}2M^R^AL`T6nuT(PDWKh-X^8PjS<ItS|O+xoO-`?}VgGcD6v*PCgL@5NG+K5L4obEavUD@o=%>*KeRUJAZ%y>62wm825GZUejN>n6^1;(z#fXPl^JafN7`DAw$@5KWw}PD_qBO0{YXK_aaz6wc-+MqKr6<3^uW9Tb@-WyD#d&(+$T&FGT!TAaxGx{xmHbE6tJA#UqL=Efe;`!u`wY0m5xNs8P02K5ws`<7O1zh0T0KKlnzseOEXN1^mqi)Iajm^wGrr@N~*ytF*UeW4y=P*d2aY9hI>^E~&RA9>P`UQ}r|Pn2W#;lELNHk_N43HNc?d7Z6<)Hi26(W%1TJx+CjvGM64$Lki^sWc(s)Pb`zZlB$O7gH=#!IiAt3Wn*LGZ)N7!<UOpM!T84RYbpnv0yYtL^s#_$cy6Ug}lf4xat10y@!uoXT;mOkdNDi`3ZfPeL>`2$XB^xA2)o%kMM7X8O!eY4R4W>qAJeoI+n0!#%|+4F@8MUG|Xy`#*k||jS`YwnY?Y&y~#vYlN7n9i+tT<FfJJz7k|N!aq$=#8y&BqQNe6vWPZa2$76hWPUqlgd>(co5D$L@yKo~u|7;=E*Sm4^g*ej}hDII+)oK;P7Sl*dR!|`Y6O>e#-UKa}R7hckd4LffoWSO(vy7*;TBb9GVT)~W&|%4dA*9prP5)l-0u-!pf)>2M03%{hf`JDkre{Iv0V7~gVnGW^sM__qVw-7`X4hs~Yo0JvGB6jo?(=OO|9lCR!U0@Rih%+~Jiq`WR4B=yG(}*93nm!2pk#uQ3Z)cG^8h0ZFam@TDU_xaN)ro8E0kJLLO}_H5f+#{mU`xTjd*9Q<LfPkI&KTQFl4{QTl0Claq+tle9BH7GHh&AG;nY1M(=~gKI}*)pZWj!|6O^@ZveYRR&rALR1oU{1i2n8Ak_odffk!Gky5khttb{<mGRY8RMUzp4j)6BE*!_olRV||wh`*9xwmTVu2yJ3%JjTaYuKeVi)>Ot7p5zQT@|5Ck{SLCUoS&fhONc!v>01!X-bzfm0^X>8(2|HYyba}(i?VLEu}SoWjm;_HoY`k(2K7pcG=Etkuhr_8o50oO_A?#iKd7gxfj`Jrb!P+icaiAzM4W-wG&&0DvJlsL}EGXidiVtiMFv)s%3n$?AlB-?Xha}C)CNX*56_Dv0QsWF&m3rnlBfb29sehEnf~|TWfwo{rk4pl;*5et!j(y4V<5^Pi@FO8wV$x(|O+Z@y=!xJ2-*cgZLSF&IaX3#c|u58#~12cza~S`9hm}VCSIMjZeSLi)<wOvqg?;=)6s(*bZdIv(m?x-YjJcU3=4LrnO@A+WQ)-_6k)xW0~n|bza(}SRqP?f+w~lu2<-3CE7k*q_!eNtCbjch$G5sL?KT833+`3W+&zACLB(N4UO5&Nli>paNQ=-gc&n@uy^md?mI5DNv>nz^Lqyu=@&d+=z?N{bRKvpH(dO>xsBV{Hzq}TDDvvWUR9RuZ9qJTo5@4jcoqt9?+{=|<QJ%_B4$v4QdZkW<QMQuIM3nq7dhsHo${#+W@B@B_(9X*-h`Ama#5^YJTQ!z429e{IFR#@bBr8=Vski%l8e=rS`2ZI9q8F~%iBxEV%cKI_X}{}iSzo!XTzA|*E6zytvHAMbQcbu(&*qCiuLX;qV2*&MR_Z3BA(55(J{FUZ~KHD1K4+FhD^E;2H$L)FvJle;$qgbZc*f4c(J#Q=}n#lpVH{^zuG_wxi_-R4h~|Kdz*RnoLh%u6tRjA4@!r*LCa(m@(=+yxJ?{cx3w4Ns&|ZCq|-nFqJgK{;kMZz8c2Ao>S252)fKs#w2QS=jK(f5^0k?2xm+$T+4yylE$lubo2N5&TR5@_;h5%iFytX0-)PLKr|$S+(}{E&ie!t|<6OV6={TJ2u{>+eGWXtWrLHDc+nlw|EY?`2)w+}{(OKH+sfE_9d54;ICsu96TE0|gjWunxrWw}R_q9q$jPg|$wv<!JiGekGFH(jpDoEH?NYTV}R4_i-8NZBbS7S|IYirdcoT<I`>iXGgd?l_V-d-}=Bw@L3Yl7XcTx3m(Poi4{Kbx1;duhei`&QFgf7MpgtZJ=U%~C107`@h__g)lVE!*+qA1<<K&?@x;Uto*fZ6QZv=WQX-#He;ha(?46s*m$9Wag}5_v(x9YdbNmn5I=O)Fh(B0TN1-&AHx*O>1F$X`QXj7S{{oOY05UK&o{mKzNWP7dCS*NUFb|=LNAxk84OQ8Os)oUD;QAEhvExN*}0{!s_)MsA<?*noqDmr9f!}5OSr^J}5y0mwvE;4=AR{=vM#~N)sYbxb?60wxsH-?`!zdl%(_PoXIR%&MFp+rBqifvl3ap@}#v|$l3v1^@Rmvu~<a3YBjTy3%9Px)&;X%e4#T|BKw!x&PoAc69!ofhS4U?nWPjDm#sDv($;x-D#~P1fg&U#JJh`ppQY2nQ!T}_Clb5t#1kWDS?s9_=~!7p%I><#{%p=Ba|MQ6gJK(9Y$~9wejD^{k!q`P)%D)1W%XiDvCmhdx?<GYjB2-T{)tc?c5sm|V~U7~h-{qy&_y(TA74v(O{vR9?6~ZqksapN)l#kT?jXmN-`0=V>DTRBiS0{TwI#KuUe-FV$sH;ACz0buH}ZnIpfp~{^6>Dmx{j0|A0M6Y>+*b0=R@jg*LgZ^%KT6$&kJ=x#@;Cn;bz%3(+o`$Z0BU_#vAT&_{IgX9HD;cyKk`fK11Qt{dJ%ysSE!JeK0~LUbkghsaeJPhPKy!zN3LF*tl_yNv+f`x%~XB;)<ap+d_s68XO-U-$7)`Jgc$WM(XCc%4Q3<PS-g&9T=)utn-}|&sD3(!n0y5R%7l>8haDW4JH9y6#)c{$d9#<k&zLq0vw=5rV+_Q9_P!TcypnVBjg%HUC1P{dMmA8U%$k(Z7&v!&i>AeF_}&6Y0WR{9m>^tZ7G`0wQ06$U9YcI{Ux(YKE_vOJ*e7X-`Xjgy1uPeBFik>4Ps2An8h<sSw_oyw@KIO^6|5Emy5ny%b8x*s;acsrD{8Ip@1k{x%iUJucM|DM3^=Y3F+j<d<p?0Qs4j=P$@uQg&1H;gH~w9>ib!q7q!_%mg~eAn^`=$5JWR%aKORIAa2wuV&~q%&}D;e8F334Dl?qKkY#$Kkz;BYiFyd4b;LanLeqcy4<p!r+81%ebwqalvvCjz1Ok2fIQEMU2m}IwdWW;2HW1~A+8gBmeceJKy-^HlC?0;0KY8lYLDTek-fLd-$_}L1N@8;8-5@<KgM$e^=t<Yd)nSI9P|~Y{t<B^ZpEMFp&QlZJ+oEo3<X-a}j<%>E(ah>#fv*k~qHHaTQFc{~N=REovNf2_ipja8#k`V66({@-{EwViN~q>#CH6i3Xn$tk9}+2gy?1~g2NWA{1P@q11S3olgg^oc8`!k9AYp4X`-j*SozdI)2EB*6=BsbSBaR$I36v%v!h{eu)Qj^|Aw%Zq(=l@+DGF2oglU$*gc1o#CFsCZLa72Jl%^3z-j@NKP?J3Y@gOzrM<LDFLr&rw!i|5O#>mrrJ~M9O#w#{#NoBqaoD98(mQjMpDltw#AP@&Z^gE8EP8h*YCrlzxoSHQ7@L?1?58Ot?E%D?k3uJQ~UuUW)irN75z(2h+IX*mogJ|Gk@@VJ>sl&W_2kj2-5FlBBzLDFwO~alXR)_zm@Eyky<f-2_Pl+59;G~O_qM+vFIt@IOa2(056&7P#FPz<b>G~k{O1f?HH}_j-q<<ynoDcTr)9$!xRa*ocJ9BpSH_|)1vu6lSAfN|M55W+uNHzyG@-pGa!G;<+hL4M2_}D*uW8|L(G34NH%+2ob8yhRBwQ_|Vjc~O_j$-Sql+UgpkwjCoReRh#j^?-jgm6!iNH0gDmm<;kaet@)fJ_Na!ovVAPNEWkv^I&V1M0=9v)PnbaT^bx;#|wAQ$hfogaAYds+uF)i0gL6^zHqHwgg9G_ha{UoT=NQ&j$H;_;48`ji&3ZdINQSNwutQqs(-}-pHtEz-(x}Em$y@=|9eeTgYn^*IX~j#x+`{wvIT{U$L+QKm1Edw5IpIy`DG<JDV@bn38OJu}5Q=rZ~Iy>mnEGd<o8MhGiNTL%joLY)4M_vbx9KIbX9{|5E#y#TUsQMM`ts7#SE#rP@kG!<G!w3?|FqOGYupmCJp7!$nNhw002z%PQ9Lff8;7Up%0I#S_3_8S4?UOeqsMP?7*vD+WBEnG00`3zS5ZWLCR5(=cXl)fiW+HO$glZ@xMEsl^kr+S4^sIlAaV8~qU;AwM-uK!ga84FDwwffDt+zsZf`g*cWk!<-g=PbgDpPh|HA?GRUoYlC6u`(Sj{$HBh;DREB=T<k1#TXyfM!rn(uRZ?>CtP`|O6Pzl-1FI*b2NQ?Rr%=%B1OrA)yx=#@<f%zbN#%-a&hYbc!d8p(A089z9Tek6vgafPB^6RIaY8VHXLC;t00ARXm?kJSV8o<CNd+YYj2OY>|MOX;is<IjW_?|sr`_(|*<PFft#x1CTDv*C=AYu8%GOW;pa5xpqb!i`z=IgVadA#60MvIteU+e|lAJ_ERhp0(LLn<2QjDE@z{;1gKTH)k!M;{p6M09uKU7^#b?%Cbo2I#Uh!3dDPKwOa5+yEB!Uswd7nnE+%EVI=CRkLkPiU4H+VqU1UqSD<Sv%~woHyWkud4E}a|<nV@{t#|v)a<)X)Q!hz(UHWq9rw5Q|F$Y1Q8_Y%|keDAzz!%O&xg24!p2hU6;)kn9bOo;zV-z&Uf}DDW0gmI~II|tFRK-;u?FeE~6N38xm6Z>0Qz<Vft)w0S%O(M1g5KAp~lQdz_rm$3Ih2jCYw3sskc~@PX0^lL?cMkZ*@jy`$kN@e_VB(=y71vCT4!X<+C-?q2or)t1UTQJX8qu!B=p7b+9u!yfrKv8y;~GK&ACk%$Ng1Ok2Ek~Dgdk%NNEYVi@Dm4zZ@$T^&oS9Uhu_U+$01S=4`AOadNVgf-5+#r?Jds`2gU1ETK_ma=&x!&aj?GRiC0*!13_==_kg#b7IrUeOBn{OnBX0N~=a{MxVy)${^l(GuJ?Tuap+7<yY*Y++PAO{>q9+gXiT&AZIH{r(gu|2Ed@siu4P6w{@E1}zaN<}W3xDQjZf80p6v~uHKW^+H0)tWS=b6*o~Tc6&|eqr2u0@@&bx;DtidH5Rg0D4XDcD*or_iZ8kBE#cpri8xB<87TBw>b-GaWx??=~3AU%j=@1BDGl&;oXM+J`|zJ&RbbhtVWwSEqL8zB0r&y;}>35FxX~Rps~?mQ9ud@7;%{@D}X@?I3^C%OKYt-Us|rEM!?nPI)+|A??>-bDTpuw>a*-Iwe_m|&exhy#@W3d%dlHEOqnHqtZCQkQ`G0Do6~5tM$^Yo#ZHYzqq+F{IF8dej^o!k`19PDp)c%~47xj~lD~C8Z?wH=d+?=}GYj_eQuX*@s17rXoQM4j$>8`hjGWqZAr9NZSh6{MNBn<`5cqX}K~h?EPWxHDyf_v{C*`v9+IVN<X~|qEbXV-BQsYarsCI=FZtxS*d`$ULwk5LK;;Sxk%aPToo{$s^eNjGN71#C{O-*Kul3}x=Oj@%|af2+*gD9N+6Ofd7X0rO{Sc-_mxt_$Kh&YrDda-Y=m*OUE3-^ia&JSgZB$3Eue>AH0=tbhBRG^60iXyMd>YHwDR)CYki~p%WK6213{^R2VvnnKLYYSHp)<*}B^ANTn#;x=9kmnu@O(4+625eS@6b`HhIVjvy?t}C(N8V#gE3_&Kh=W7#p!lYGi9Axb_#l0FiI)_4o77+QoXv|BmW2n&d(n?0=WODCmC|{IuhG|s|M2w3ipVt+gW44qo;W#7y9-}h9g#!E(l^x}CkIdr#m^>go6)wh!H@&kdBo3$`fwZ==EuUx@Ecs$zwPtcAon-rJY4jJkawI;V|t><g`<TG4lZsN+=uII!phv@{=BDeo$hsD#v@(hVQN;j$$6pP;h=W%&%(vw8efu0HrQ>jL9#nCI6_j&UM(g)bp`))9aCb!v)*b>O|{3)n_yjMh1KY+u(L|kYOJ;g=WOTYq2w&}*R7&ZGCeJOCkHuX4V<;8#8S+aJ?hK=002M$2;)E)Bp?+F#ZviT7u^Tc1q>2N&cu^g5@aEmG6p$gjDdjx02lxQ001!6hz+Z~7KKyci*Dun6a&a4o!ppMijm^ZTqmz)XBOV{2f3b5heP(sT6n%o*~@?rI*=RPdCRGR&Q(K$7Wlw6g<fz+v{tg6tR`Hs{np|5pga~t?3kdWJ|51kE8CWfy@AJ^avem)&gY__SXbj2L99epA(7>`hQy7%r#ZF67u6QYr?3khe5(qJK6F_6#ltBy6H?%8Z?7ZV(f+JjJpn$0+DOu2l+jWd!ufG6(58i>8yVpK2jj;`Uuo#r<gA-&VUa7KtY-8QzXrm>7Kg>Wqy$XT4))&f#H;UQ1{fBv!CgcQI-Wlmfu=5-qmmLJklYNYPbUgQjA@N#fYZ20$a^Q`AK|d4p4sVNu4)|{GfjDQWnskTfy8JE$Vv!r4u9=1a-&&(E;r-9+#(;nsS|&2U2ByMyoFzxEtpnyj||6Pb|f;{<QVtRoItsNM7dQ>8umGnYr=Z)ex)37>?s(aw%mvx<bv%B=8mlLGr<4)h1w>qt;_Ke7T?@)HU8Yhw5b*dLjnMy{wuRQy`5e~tB4+CTuGt)jGPPvYSODR0VUcaZsT6Q1Rz^mVr3Rd0<z>@q%wG?LD#Opb<b3KQ7p*HdjVFS0m>fzYqE9#fC~;WcT%Hy+L&}pP*?B@dSW}}#(EL{fD>nz%or$FbeWc$QMGa4JJO>l6WsA6%{&KUNTktxXg@4@7~IbHJ&G*4OKT@=PDI}XqK_BOy}E>0cM}W9U6r9cpE9g1#Snr));CymJ7<**e1B<%=1@i-O#SG_0EY=IB`ZTvHOnSK50Dg{)QG0y!fNMHJvOMs8cr13^?;B1Fme(qbqD0=3?lqbRD^8xp*!cpk-7|}8`e!_F1unbX?_V0tdN#5YMx$QiV*N>(oCz20jA5OL#Bkw1g^QA6guV~K|^zOK;8=d)LbFDGhzHXt&dw@M1Mr8*WyExS;=){j^q%_cAk`=MLTe4=d*^27!?ChH-dx(UEzw$DI&0Fpv4m^Q%tI;XI#-?-a)r%Q}i22(9p)%^p+T;Y|E%FMBXaLQ|#1evF8=EDIOL}JJIV6Mg-Hm%}*Nbi>Q=Rol#?y%cgpYr)2Ub&b48z(;v`TtEN`l2=jW?F0fx4IhA*e%3UeAJDpMXY0XosYd71rbP#PNxb`EI?qfOYk-rTeoRMWRL%(Y38|a&Z`KsP*jEMhTij~yR>;+M`>#9<{S@19w;ut@EqVEe1EkUhcEBS-^!$q^Rk%_gi;?3;$2_aOOSpMWS0rdy;&E^w1_G1$FwZ>Qv@5qDc;6vUm+7m)+J}%<YRd>{E@xh8cexEY|iO{PFr=d>U0OyJefv-Wn5C`zQ`ngj@nwOAND#&;40D)-IQ7Lm8)IHV&b*c1jjd{n_TQ=}w4`ne?;7NJ~aNc6*CjkLXa)ShyLZrW?WTE%}Ykht}^nQ8Xk=_bf`6M$-i^>JdHaN@XZ0HG;_0L`ERfLh;BIj8Tg6%yHbTey}iz%?tzHs|FP*swMg0T)Xg}Zl>`Ndo%kp6L=q{+VaY2##$R(~uO0N#xqq}_VF(B&#gN--xA`WGN>wcIDR5$A?s3vTLWRanWp4S=;<Ld<x9&@+F;MN|1^UFMLD{%)sxt9l=M5_;RlU>@wAibZ!;-6SpnhtR%PsnuJJ+0RFEAr^N<!LGuP0EZDkc{TJ?hX0sxXhvVttm@ogyL!~_YWb{0*i+aLQ}Y4Y(BOZc4bU?}4dUC1+9()`B<&gmNZVOHiEVrvnxTuLfNY_!Su_zQWW{Lm<`6T(b<ZAE9{rNw+|2AIN(o2&196ZkuFmQGL@S0e5~8dCU@WNPDvz%wP>?<}#HF8&w-LHBfEg>VRz@0~9nxEE+!aU)MmFk}L~6@OW@Rx6mLyA~*?M|x6%uv)MB`JN*@i$0&o+m6Y@5L4WS9Tq6`jGGV4bG*1UMNVn9&hK*D0=P)D7!a_+70%3gfM3&Deojp<s>MX$ce@Dj_oiQ0oI1xbMYB(<C^1bEI-@1|U@bY2>WWEv{8H!60<W8Oa?D(r3R?j?)%g1mubpe*BHLggK&fDFAUunvSwT%2w2HoyNC834%$ol+D`1OYK>>PiV`;sX$G<#78fr3j-j59KmRbCMQ<czMCofTg8$B<Wz=o8wXMPBW{rL51B(GCw7(k0oNq3CS6=K@zvURz$ao*VyyaLi{XWV1+-3Y?1qmX7tZ#lL6XC!uF%zf7C(gjhEwHTlN@<F7J0rrP4$8fMXX8Xp>^eT*p9%`n+Z5RIKC4u5&$_Ip3041H-S1pdT~IedWt8sYunR}7%m~2VB^leiv|Uk4B=Qz44oe(!&RB3VqD==2=|1_w}KM1b;U?8cB}Ip(6r&R6E`+o8KCK~hBFHmiQdDD-4L}JMJB=1X^Ba0QX;mc>`4%1R6(tS_<xqIHpi*HBDC%@nezMXNFd5wLD5g%SnW6~=JkNq^YJmql-^36)^x`|DV>Ua=0m1b2_0n;IRpqjsI!}Ha<nol2D1p6>7H1pZ4Jc0iO^<w2uxzYS7VYj<vy-#QdHyY!5c?xg%uuXBR2r6h3b`C?J<{WwzKZ05x^G()eQMF$sU3L1mBGP%U)RTp2kb4qWVTmB~AvyCmh%b0{NmXg7i242%3tI_N(Xdmy6`Vu&*|gvMS_ffwkE$$DeE_J8=g&od_R8mwOMOF-1x18If+UA_6Ir!9%ZO!hHEgUC+_oSy#np9o}7R-WQD;7k-fjNlalKdQylEK}n7pmG0n<-r?nB0Fa4=reMr-b<-(#ZGwR<8|41_BQhy{mcRhnx^D&)*z7&>I|4CBH%`MOaT}W!4(Z91*|_jjsIjbNqovVFVeYk4V0mO${vcZi*#*7_+!py|Az;knUbNuo$v9hM2;deNgp-FIzE=Hu!<lg0Qw4Cu9|rp8%7Mh9DXC1thl}3aw=t+<)JWb@+ztvlSM9>zgEct1&2<SZII5ne=}0CnHqmSIpq3aShfGIbK(W8}ljT-DEMJc*x|GS3`}#F^ShTap(z*s-GKRVNkPoacYlYaQT~|~F15erl1I*8|As*!WsVHneA1N<}pQ3|uW{M-)p`T6)M;FFsj4I{++553M{{i-Lq8V_h?T7|i)TV}zN9Z#xVigO^`I#TuUt2fEAK!0YNN{qScfWy;Q2FMsDfhZbF-SE502p6Ju&<m!Q}({cXEsHJ#!(4jl6z>PRrP0jqI+_-6X<c<USZM=WeO{bvDoMep~|jNsLE)7D_QMQt^xyD>iVVra-<pmOQ_;pz7=?@eZS<lt7#^=LF85c3k%LJ-eo}s_dyft5nx<?x}8x`VRfp8C!Z_e(}7W?26%8Y6Nq1F3Lct%=7`t=zMjZJ`FFy&K8r#=yD5fL?_M-1RSS;V{Is8WdU0daZN#uBV+90DbgV7<v<gG02WPZ}^mv)f9cgG#6U`NhD`L-v10n_Hd1fkv^*e9PJGda)tOp82_KiGCwbRs|p=~hkBn$$p_wM5bxau~X^O=<wv5ApL2gfGFK~RWQw<A-<ThKLi<f)G+lavjkXr@dWY-La%4AE1|vxq!Pg<%eJY)YVP9wgUdKl?-CK+goo_%@F#|Ac}wVTB7I1PSMj73*&gmPBrXa;BbNu47YO3WK1Hy2{G+zuf1_8yQ3ukwLGO|5QJ(4fajXYY|Md>=p<1GF$wC4``%6=(l9!`HC6sbtRmAS<7qNqRMN7zZsuw!QmBpB*ZcQf`zMFCf&ba{5iHk46e@bqjDW-szGU~8j*2?UvTbSEiA+cdaB}&BMy*#+`NMZw^J`;*ThjVb`qP+xTUz{Qc6C91Y}ZHdqwcZGuh3${_@&B_$Ep?)x0K3G<?7xQ&QH4NN<ly9=;Z!hDFS_H4X)py4q?r{o%igYYhNMp3fD|GI{t+To{}im@Gct=X-BJA>=^99(970E@s-t(fSktQg$jsIqav3T-T_C%Vta7ZDT~+PY#`X=oL=Sh!ae;4=p2}E<!5t)Hhgydk?B`-JZyjJ6nV%spC=xKJ@Ib37XZ5Kng5&R`?yTMn;vY6b5{)$b1Dh$bt2fxt~P@UOWg}d4yIiexzKGtWD$)*6lX6wG*{RT`W>IHbp&P5C#z>Ln48FwI|d<5*ZcW{u;}}YqVN269@2#`EQiy{KRuXpsuX4Hrx<5U-d}x<S8?qW8A!mO^LKgv4TKUo6c!zfnaOasi)`OCQ6*qHqQwGk^qD&2$f{%u$SprL&u9;c8)f*ZG9xatA_DEq%15t-`ynbD?&egWqN@Mpwl;U1g2cE*qgPsb=EK7aIRdmBlQ=tOs$gHH<ah|^=?tfDAdD%;lI$)letX8vfv))C2}SB9f_pr9uZh_+GdxCnWgdle>pghONK<CW;}=mE+5-Ng9r>?h1H1_I&o~rSRe|RF@ay7B8Hk4|8s6UC#=R9YFgMPN??hIe`KC~{;97vUqCSsiJQq=Z7voN18Xi<LC3phGNWR~(~N)mJ8v->*nUIL#RAR9Rm{s4aVYo+BRE4Oz#g7X=*to;v!eH<lkqrYezP8IX7(yctoYvVm5^&!B(ok9EVQ)S-CWbdbydHpeY9JJdbBP=BQs6g)ru=5O-p6cOS_bBy>xxX#^Ynen=?JXyEN)na(JhB=0d5@8KX8A!rIRpn=`J$Yfp#Z>z7xhLPY|HZDR@-UsFx>a)!VQWu_htvSj|}ff+l-ii4og&8S_;-Ga0$n~yX|U28|%_b6jC)Mj<0JA|ds*hi_$8%PKboi0^P8F;lRV1qWf$2MXgETiksSnUbkqgC+<6tNi8EM>7H=lBvmPLlDsFC7N`x3Dqx=1NRuS}4);i2$;qKtY$)!r{^>#sNXX8?S3d4|sa0!x$#t(}4}c8pDS^Ul_+<1w#lu@TBVqu1?a$N;u*~Jn)AQX+SR+{)9v1q;kkXDS<+)_!eTQ)W3rJ=8Qo4j0sDshI;KE3aD(l*gKB~6+k|X8a1<hVC_EBYf+Ba+hsfrFxJXxztr#>YP1eIdfRB06$PNq&Qp<H8s=7IxJ;-K^+1HWwwKy~N<Fq#(==+27#vy)j>Z@lUXs@p=xxRBc{2eQtWR3KkLlE2<tr!8u(ly=-CUh_=``~-<rysO=}Ax_h^H!`D)7znQouZJ3qG&|IPMFob#|z*%3x^uMq#jRd^U}p774S#zBg$KDZ@q7kroVE3<OuLM(Lr2lxoK^cKCi&%quB?oX#lteWWX{mGQ|#2f*6t8VAvTiTQTmQHPEnX}mpDk8No`Y0=xGkxcVMTacd@b0E6-pkA<FoIyO}XHG-vq@Frnn1H!&z-Y^-P>IL~%T-M=b8JF%2GJ`uK?-bd&gn&n<yY$c?HPBPPRqhsNNKG?@zWK?oE(%XR*`+L{-dsI0QZN#>W06=gnxfbdSskbaOHKkl!?mlfA(KdxBnJUs7?h$EmCDgtmN#GjX+ouRm)9WV<@h&$-%yoma%OW+B-F;pj`_of?A>G#8}-Z_|{`;8|)}}jRI8Xr?;|ww0ZYrQjeWKGzYfn_uIf8Vv9rfrS*zPS4y^ZLGUfKf6LVN1DY+U&28;sFTLHQr9}on9XDB+n?*NYovs(AU6)pov*s5^Ja)5qA`OrBBn`!he<AICF!-srbKSpEc6Xa3u(1&|PBmMnseZs4>Vlcj$#4o2_CS2DGQ?UvLIHS5xq4Y-4<`tGO)k-G7TgHeXvlp0&@At|lV18;fCwEclC_bY5ycAgj-zO2ma5F!0~#zPY0iBzz=SR{+Cm2mkJZT~4j@`SkhT|rnUAtVH`aL~W~N2<N?c>?N&sJI#1<dO2(?(R<LpN9Ru&_<tjdJzc73~gaRicuA59^-_Yb96<$wbpRFUc)K&}8QB_G1@X?T5NH4{njz(oRnTM%3%V`nC^Ccir+Sj?Zyv@Dg{G)ojKFCGIq#+oOm%)k{tl`saMkZ~mGm%6p=A>ij^0~U72-)}rk%RudaN$K)(W|t*|{2<E+=%~Wqnn~$})X^8?1PQWbZPe@&z}V@E2V^&r6EutEfil07lWRtk+^xD*m@JeIpDOjG);ZI*&T9|gpeXy{$Bd2yx(g5OUih~~iYn5VMOCGu?z)5-uWZ2_R$Gl5vOFVwTgC#~RDE{qakIn55X$A5JcZMB0gMud2y(a~S1RauBpFkXwWSGnyMrvQErYKHxrE;Z-$A=KaJSxkKzJLB!?0@~H1n7342ztw&?DQa@)7Ok;p#Eo1Jem^cS|}k|Fo-R@|I}=LhEf(N)esHgKtJzI`P@X40sEzzrq35xznJLexvd&7q;jrrNVHlaD^bDJez6=#$`d$f~mSB2iB1pVydqU<(7A9o!%M_(<w=11elUqS*?QOHNp>^h!_TZ3?q|SHnfU0Ip7hvC%e%>P@a9gCMlfcNz#o7WkRmMk@{?GuXoM80d&VdP2?1bOhX;Q&XNhn<pcVYpcZ%r>YRT=hQp*a*=^UyoEWT0HnZdSuXzI#N9X?Y6$Z<lW_kVcQHZ*21a0?MQ`{mTdbk$Oo?@<9rb0!ffwGSb7n`wH0LT5DP{<>LRrx?^=z%nh9t6q|`JO=e%87*MA+=WLCzxkz01@jp7_xj!Hh_&813}mYKbOY>X8IPfVWlhZx7%cukqmk+YQAtT_}(Pzc+eU|(I#Q$72nal^lx9MWPUe5U5M$gBf-Ljg<8ssL}VcZ6vc6Lp6b?X)4(*>ja>xk;b}C5rHew?+4G};F+Yzb&z(M*tusl^Ne;smcvALOZ0=a89e1Sa{C+F@7sbf8y>s`7{%bYSTJ|;gJf>a^A=u_@w^p4A-?1e}8oEPTJ5kz!q^?6uVuv5-_P7qQ+t9W5Kp~HJe?O*Vl#{el({0h-zv@Kl5ba#WVamJu#?cZ4oJFPb{rG-WQG?-&p3uO&Wk1=3T8lA5CGOxzv`7R%2-+2QvL6SIlg(Sm1e0y<HM%wpkE{n4E)<a+)0eg%K1EO*XS5qN@WdJdPvx`LR6|?E5?-ZBOn8_FW*P(fMuOiN8H)#74YM&6-Wz)s^N?^l6Irw(4S?H%wcC*E$i0&Fa5@(1wvRxkNHaOb+=de5A_O3v&W<{gsz?^hQf+!UUu1l7qw=~WJfOBYO^nlmD6}U=o{eE%FP4{atRxXOcr|Wt^2YN|;P`d1I$b{lk((n0c6>3isH2)CsSnt0uj12+O-rOkAG{CzDK5Ej0TznAzH?_zN<XZC_F{e*uK2^I(4wjaq3#^pg!~Axa-SEdEx3!Zl!tl{*b_OG9Z{UF*%*bcm6~V@n*kB=Egp`;E(D85Z>T2FJ0Cz3uFLWbfl_GW!N3A5mf9d##7a;|JE7Fww%#v={9x`D<^11W05(piyKKZ;Y;)g?&d0jQ&!to>KEBfEmRy9p+wenyPoMzmqWkkpt_HshGUZ4Fig0(kov4`X7*$?+rIP#^k|U^fzi}Hwm=#5X`UhhM`Vo*wg69PUj5qK1+egovWoGInkY^vtV5`{&66y&lME2_iM>u21<@NY7WLDMOuHl21VcRXxH9D)MD%b>sPQUq()zeV@c4WB}QSCw6t$wQhB5S!-v9Y?`X>>$*&g0#FEYssC@T|F7`G(qRo<u_A&MQwm3D~1QW#P>Y4uobFS>|McaIm8h#y~hvR#ON0RnSYti0RFsigqnmB&;B$El&0KvjJQcB#~+j!t8SDe+n|B@2k^D>|!t0`<()UjZl2o_hP?1(CSPVk2&O_mp`iKanu?%Noc|(ioEdI2U*2FywVVEj9`HPJSh$NX71QX2GDkYKnG#x_iioZgQGjJnFO+%xXO31Pw3s&r%`7uFW~?t#i;}1wD;6HyQI4yEW2Qg-78V{28p8>wQ>u7p1))9M$KeUgn9lROp^3_XkHu{j$SLF^7`58D|cRoosXZiA~(x*Asy-RvcUBZZ@<Jj4e765+3eCkil6}?Qlh0nP$T$TIqr5p>{W~#m%>Ye;6``2UsZ~kBJhqDL30m9x`n@Ibfc+Nb3I~SmKyAE>Va~8$&WFL!1A4iROQtOWy#I?#+GgJ3Xe*5<>yCvp}Mes@oQB@&3jO*Id^45As})b5f1&@a_K4eqt<<CNTC#*y^2RsUP95~OBGW%7j{Ar?*NBLJ79@tQRi8BhS|0EZYf;jW<w{`f81{A7;8R}OuX;iHkzKt9`V}=-h85Af3%eF24gl=N{6Cm1VJJd;<i2rzvE|E?%(w^HkO?RcOY3z?iOdNm?~8DP{#>kEZkp`S^xEVZe+su4-D%XI#~K6{vi-mO*S%(B8_4D&j+u~+wSt4kojL>9jD+DaSPwJZ#Ix{BZ|Kxsl-htzhGB>#bF?lTf>VW>DNqikIGdCkX-Fl>g}d<MqxM4fHX#jT=%m1DPlL=ovToX_m#7Xevl%Z&YyU&FYKq%AMQBwhc%jsVc2tRG@e5t<PqsC1lYYG>v*jM?|gGhA{J*2o)Vka4HW1x{MM3OIS5i!tf|FO1$UZv8I&Q0S^dH2xM^%4(2)zp%2Y=-jTi%id9qS{qLZMT6Vl25<|hNvK+e9kbsMX*UpgV22ZA+O^1><zGv;v(LM>nheq;y4q<EoecCQXw*BE&r3GlC`C;zgQ=jNDkCr+=+OJ$z4Cbpk6w>a_gzEUapSdBnt6$0mG`Il;ODgR58O7EGLQ_BoXCMKh2NZL7KmoFNC{7QgXb3;aqRjVq+Qi+8=f-7JNl@nq*xTO#rcTj>HbS?H6^EWYixu+DBA=jMYJ)=&J<S6##gY^$cW#8QLlXzBsYy={M@y3*)TP=Rd4OJbTx)9%uT*>I^C`RBPF(#CG;6VjZ&=W~`&mlZEYO{bI_k^BnKsEkqClt<L=MOE3^9l&;x0rvjW(zcg1%gR}uQIhC{;=}Ncr%6U0f)D?LtWt!Go_LS*8nOc2CXrnK^o#ix92D&Ej+CTg>ui#Ht6{!<X@C_86%n*<YgOjB;~r`d)P9-T!31p92Iw*j3mLaOlZb}m)H{6TfzaSaONCyJBW$#mlHkXIj(a@t#Wq;4oU4s5=eCykykSDya~+uz_|P=AtRWlL9Q$Dg3g#{Bi2fd=qY;!(i>hui=KLXyD=2N3&8sn`WxrEzazI(L$#vllEJw!0hg({TzD|@3}bVB^rg_9rCF^FSeM%KAqi5-k_<@HSInZS_TPi?tpLk5iN&p64FU(S>YHT{Kc@rjE3}#IU=5oHfY~DB20CeSckgRaYAJ_JG!@G@9QV|eMvFSbgdZ+v?N4aVanf}#zB{8sA7kD%s3nHM3~?w*Yp+(=w9rovR>SW4Zb-14uy|B6J5W;eVmmsnP|&$9KZ^6J;|~0r&HG8z4&%-R`BfPHhQOfeeUlBny(lWMEz-cDk|Yio8`szhAz4AA%b9>*%!-*LL0yeoQ60L~^`V#)9$z@1E4RR&dZ4%qsz!q11a*gHyFjUjf~ZcDL_x)%shY(bs7{Fp0MA@*nTpBDSO^r9f1jdxu2Z`yRgI%l>XIHwNM%fTf0KNlLmkG_H>A?(M!w14ZZY*vl1fQcIQ<m@OF3t%uW5!xIUH@coLlCZ*HHe?Y}{*dn464Lm*iOBr+%4r$$2P3{ueT20XGu|>R+^06Q?2c;#?}oYC^^WJXS{UD8kXQA_d9K-Ms+;>jp@X)ohsSmZ9@ReLhuX*OjN&Yd>~z&(Ffq^FYCb6NzSyvzS9dbXhZ~jxW&)hKdgie}mbB-chr+0ioIAU(*Bm>fBFOMfSg2**r4QK9WPtoCUU*s+DWYeu8Fx>fja0Lt?jP-pT$B>wy5B11?F3PyP|ScG@SIv#KVVcL;@i^#A~0*jwW&6FQwK7ijQy4(YvBq%Y)?p(l>D8B%5E2@oCZ76#n7m1Rpsxr5cOPiks|BA))zh6KES+cZ2<!-_+b#~H5LvaB3W{@Ms&Hg6Kvf{3`%%fIYm0quuGh)adFxbN~_Gd{#)ctRLXkVWu!{)NFbK=!COfR@MJ8B>ssvp`_Qk3dQ+Hnc?C@DE>V<`N;LEg_#>DEOAcVhi2t<mrj{E#vuq!ED^0gc#&lB~3BPINYYaaS+99(OKcQ3~`%@?G}2;MoF?VD7)NJgJ!|7SOYD9l~+QREc99Z^DNx&?rAM()^B`#30lCFo$imOasP1l20dI340^=kqFtILT*<|$&oh(i2bB``sM6L)y}4h>L!$xf=Md374*>h!Jcf8DDU=QSHrh9Dczm=VqL{I+Y?hB@*^lM_e(cRAuPAb(=sjzi<pf2R%~eVi`_yvNS%V5-CX^~JE{^@NH{^YnlC-ehrcAwAH}f)kp-p)tEG}9j9)n6&n1MuI4py-<?0lClpEaaMG0t|vpcJN$t3az{r0ow8;)WGBHOcc$OZIsAmRf@&b>O+2Asw~sPzoaA$-r%yHp7_(jX&*B>F)iD>w)(!akdzLPi#n%b{?v^CU5d?_%M^a0qv#<5YO^6F5I6W<+h}KLqErt6BskcxeknDV?diq!IM(Z4E_AswYkyzgbM5@mLMoLW3O_NLPp52&GCfOJx^HA^qD;fq?QL1+W?|k#Kj(N3C4$zOd!&P;p84j%+T^UIYt_Jw8d}D@FlL5?)9aL5Kp27Ed}lgIG%K1tK4JtQNyS3nQJf*E5=<xaE%Vba1CnVjSh_8gJHUz@Edy1EU3eyAyR8rnI6?k?w<|-kOgOP(W8M$8D`J><EKvnKA8p+$k3pPj)1ue3|F|9jhX}V1hzMOaH>-L)hvIZiGh~=lbGGfClNX?n^YMLIo^QUM<?Pi8O~@vc(+qmLQEs<(o`QSqLLFe8=hvzmU#M9h6EbVeMNnmi3SH9lbkS|>ue^T74~i!1wmyEsd!W6^e#o92!=GhscrGm=x{?Wdx0OZlV=|>q-tmp`1mKyJ|J*0sY;n~rFfW?1eO<;qL>hn-R%Uni-j_yz|d(PBO{wiYx)YgEGiaw6EwmOYJZ?>+%0u(Ey-b<<Bm<<BICFnI2-B^i3aUw0ePH0UfF@>yEM)w|4obyDGuTqcm@Wo^&30$d;?pLYeq)V7Z-_@mhvQ)5$`LFd#Q=H3NcpM;i@c>on)Ue{sGp{5Vq=m_i6@j4;J}tHbdj45^(?~;*mPM8EEz4smT%lwmrR=9WSOj!c$-9?ZUIk0B;D&P_O_MA^)kCB%Gn;)kKrPUhjCT;0QY7C#5bjM{KV=3=x9WD|vzH&@0X)bL~~}W5U^d^;D;kFI=D289OcW%ML99Js*^da&*xu4^!hpco~GHgeZ@RiMIbkU4bJlX9Bs~f>0ik!|h|VyMznw@eL5B)bkM*GHc?0(7}ZyQSu8ACHZnrSC#iO)TyiU4$W&3^7zV<OpKcIFT3(EeW_KY3m`H-8b~Oc$-@q>yMVHh`Q#~_sj{vVyEA(-73{v8=wWtKwWqd4(Fe|{lhfvRfWpL0V0k+&M8SKaz<<MElZ{9e%Y`vl;6LI+T(B=Q)j4hy6C+*~8Wq1qQGA&fS;GfrD#q9^>Fd8QTiy>r00SD~K-zx2(!1F8eAtAlHR#RT^+(a*6-{qIVw0EH9?^?XK0%dp>`Wdo%(h0;Q%zB=*^A)5yEe`{)*M+HK|4cmi<YWR5zbG$I*e3=6ZvX%l^|xClF1azC6)9zK}1}VTPA?8fi-2%(?=-sYvk8bqFD<q%d-b|G(j<wdvDFS>H4PC6lr9><>-jO?-u3%7xy}edwKuiPxfyCNIqVyrFumeFl8vl<Dhu5c5}}-t4b}8VUX~@mL7&%V-Uz4L6QIDh(~N)yZ*iR0Rf&1kmP4=KnIlnZ@_ucnSf6YI7+d3Tmjxi0w#Y|kEENR%93^<>@@|h;1*=iH>K^UN}FFnJ*dmM`+;=ybBpeL<)iI1bQ%7d0WU<lXP7}}W@*(yi0zQmnc*j4o?%j5uU(@fe%42iO>Y>Ax1%W!%2I+Bq{IwIf%IJ#?D|2$1qxEd`fRP6G0-G|1Q&Sx(IGHypqV)m1C)eIv|#j{k8qWFg6M}0-mIY#{hqWEr{5U-Gj>I9%v2y{Ik;qoa&f1SkT2H;Y6I+l0t9x=xIFBdCKP#Xj+TgRzh>VodV!-%Hm3hW@pL-L-0%->h9@8z0Z@e$qd0)C*C=*+wrT_+^$$ho&<xbB=CVUpTzC#oQWmk^zEoff^0>qlolWQq1>QXvnRzjW2KCqtE)t2Q34u3^Ic@3IP(6j>NG9S-NZ=gF!58`ZUFV0a70F42Krhh709Av)o$>mGL|=%Zvv{9uMw22{@k&JMmo)0Wdy!s`13sf&f-+VJP*pZ*CeFbbtv&1J!xdH1!Jc*oX)bS-+IEUH&i*hq5F_i>YgF(WL(m4=TVr`qexOB0hD+{ZZ6>u_no>3((1&0JP85pZ42uTj-$yJND2A!Wq+ic>v7Dc_o<?=zrp}Rj@ItC)xVre`db?KObCe0vP)G%5m9X?<LE7mc*T4<zJ|+yMK}T+cLBZi}Y2hL!09w^ubVaPnnYBJAC#~Kq;u#x%lolFU|0tDdB%`0-9<{QE{Y^{=G_x2BMM~#z*vE3zNZYOR4K=wkWE|W1o_H^w6lHS{agV6-0KN53X6sdbgiEJ~M7z*W;{S+Ov!C)iNzzEi){}uHdw@DBLeY*y&VVJR1rz<)`iM#H20WcD<3IFC{uDld;DcMa+n=KqmysA}_YuPzeVK5D6{IrE_G}vUCuDlm;N8M75>7}Bjo=JHjlRqxE}%`Ze#YOYEFgU87A(fjL`mxLY`8UkY^zXg0f=^51g4x2QoH^WsSu~6g1eAQyw#yRSe>IDaxHwp77hv~!A(q?A)dg99|_0Q+xzl_=H?DL*6+;~P>@U^WZ2y>e)Al0`w{p;M5SuE0XqjZ<Fp{%e&~*KL`Z?8S~FV<H)7Z_4jdR*sWKm<1VA@GCc<6iS<*l?p9-8m;Okhv-BE)I&S3nDr2aRJD|rXw#r~km4h9OlT_ur%N*=+>Z<LuHH>L|caKg+W$w5&rGNhpk%Mh($UyN4tt>?vc+5x2o0}h2cRz)wGFp8X7q;E?Hh4!ox$f8!_3Q?-Pegx%pF$g5oQMT-@o(%P>KX4biw=~@T5aWD#y#~oFQ4qkLUt@gvig}Oe(NYUn58eYz@!GwRptOKP9r&A7QhDthn=C<z5T3WEGFspcJ8XfSjHVK;0s7`Jv(M^R&^6Ay4HMGMyq3ncwD7OmW*&79<eq~oY?XtidLcgoRREA+0wol``F{RRm*%|$r#>Mu!~8K)&?YRI&bh#ND8jZf-`ppDps77uP=t2R+?w@11a7-jV?!FVI3WF}ohi;ihho^*hO{tvYCqiiRMxKB?NY+YTs32q8>oSgR{nPaG$9dsXsDH|l*JD%;fhf`zbb{6MjZ=G$6rzPhH4oT2*sYV@<9Lp=Vh($L<U?v#iSEBM_|n<QoDYxJmIX>!D%?%L<CE^2fs=V@A`x8N9+)7h_@P_IgHuh^dcnqf&e4ai`A@$924!d$bAS1BnFRC3|G4FjWbDUO&UxCR0;=o1e6MHd&xuduamhTeS`rvU|(>v(@fh1Fyc#D*CYSg`{7X4B4Ga@Ny2p(OO3KRNILN=v_&j&gkr$d#e!5!53(Y#qrvQ?(O7m(-)Gfqe!KO;{iAku4=UvEgUln0A5ZXu43im3qk4@H#yQ9Sve1ES0|nKE(2z(~52(6-ST;5vP=b|WQ_Ue|txVV#_@L;HV36Eu#N7sQ*mj8Y?!Tq(Ay_S)dx`3-J}%MujR<|j(~EyU*&}k<@s-hfpS9fZv+`?#{!r`>Da#ycNXnSL?tuu`b-7B=wloFewMY3ie>!_Qtdx;&*?N6NU*-6ZS{U|2B9j5x2~6TE&ZomTyo&?^i%`$Wztt7Oz<;paK=IG#-*RHyY{3AYEi(ZTKl%@f7Bma0BDZGs)QQFwCypLVIix6lzjZf~SXxgm#007ka1$XG39D?ptP~<`r!rxC@+$Y3yQ!q*#yq3W3K}gtp4^A&inhfqL2(S9Wv?_fq@j}W=u2(1kDdyJvG7IQ5D)#j<EO4__zkh8gb9fXXC3?3OPF-y9*6Qm2w*^Osf$v8Fc{1VBX+&TMN6+m5<eQiY=0aD2eYbxCRiF6Au)Xa${xVruQY<x*XdW{!d3kG;RovfP-_5Xlmq!Wdl7nZ*n=QoyGH$<L2MDBpkK22QxXNkq^^h%mB&WFmY}eocldmCs}-^j6uWmX0_H_IU`(Jv134Jp|6TAvOf{(aP24FE)&~`_!a)p(8@u&lr_Xvh2N!b8zf!Y{3)~(jev`@T>*fkb5t~70QCx?|cj0OP`yE2H;L{n}%D3j?0ksPri1>>Dwh)1w$hE_HyF_$XISD8Y^FRakQ76}PTxTSO=nt%m1xl&v#EMtvWJc?tJuycU!-EJ8|LB~~#FvHoJZp=h+lHep5}yUaxtmq3KE;STVJlOjoi805JI{7_zL;VY1{0pa)6pYR5x~Vd5wNyL5HiIeCR->*BE2*V{E92i>s_RHASod`T8|2)va;0Ow#U!doSd<w@UEKt8bKldhKI_~6LhHi?BUI|5q5zy=?qB&g7(x$K@bO|90UqP^gd#J!b+HEULyq>eO#Sxt>?~&DcDPpw1&->l;9Op4hH)F5}pFxMup|V0>&`y&hceg+zkzjd_s73-u=7O_B52ufhS0nTyiGsZgH_UOGEtWz6ScvV#NIgisxT|h9U%BJS|*h_R^#yVrspj8Wh9_K4QoGz^RT~W+r6v&1{Ibm{J=#uckP&?;|V=rKnsh%Ex}bYQRue#HslW5j|h>HmDN(+nijZwY!@k^DPGzL-!*~5yc=iU^&_xpyc#3b5Ld_@wZNd(%jFVfDwM93%%lS9|hgTs1a=R7eGw3Wk#+#9#q9K0}#UeB5FD~Y=~&RkD8C*_O?r3ka}Um3z-X9ee$vTO4_+eH*sl`v3{=FqF59VcAz{uzR!R9N-$A?hz^zX6)5ewKnaXOhI@ZI{edjr9nQpGoNcqf?2!brk2FsAm{v+_ST^mOs`Sopgm-V2`FycmR};cU;_f{_B)k%!o;Zlyw-j;3<}<#QZax>)?L#4G@ePKPiDLvr8D!Um4-3CnzhhyX%Vq^MP@odsSQp$49?s{Gv&oMu#r`{rzvFmZ8n^-886Un8awWGL)~9Q&nlH?(&NsS!h-4^CYoVuO=lD{qiUL4(Z$!PX7FxsaJtZQ>#48lf0qi6~j_$O6zzMKDc$c>o*2cd|0eX0LD}JFHU(k;A?5nXxJ-Ikq)F%p2TP*_9usGzg9EaoA6dGR`h-=04&#|A2&{Qb+L>m$^!_yc%_BAptDbn5I1^7;9kZcet=gv&Bx_dpaRnag#Q}<?vkgUqu3K0R$y;0%BbyYT_4_HT3bO5;mlgKic3VG7xdj>3Cg$Oo}Mo5OcCvih43>hc-+)mXye$lnvN8yaOou^|q(T8Y&C08d_dok016{ZrAHntHB+Zq7g1_Xd=5}|Bo;!finUmmbI4??VQ^nr=O#l;dyKl@Jv1L{xdT7Nd>oJ)!l=7D97$md)ClSF*{ot*hzGDVxqZ!I=dkb*N@7i)vksOptq(_8zDne|`E{KaAHFN_iYb<@Jqw8&AsyV-nq<WG-Mo_g5JYIGKRHP~KfL?`{Bn?&zwEv;>_Q8(EU2g+z!mmnyYc8!JnOaK^=^<hZO(!?16@d-7>RO4`8UU)~1*W>c=@EOF;YKSsA$S*H*Gag(t_Q`h-yl1bpXBAov1#V5~u0_M_U38dyC<yOZT}k91Z*Vw5{J^_}Vd6O=5?9Vju#gpmhLdV{2gt@1b%U$paQ@D#kJeJ7Qhv{IaR(am)3E8^+n847vjAf<h$lTyv;@T?;L@$RHywjhE=8xGZ5^ylYNWm937}kZ^X)y(;(F#d<!8U##ax<sTEKnOpuK-d1K(=(g_P6i$8q)Q-YaZu&cZLApRqbBK{NYfZJ)bjG+M4$;IN>(oXAI3@~x|vWaclCx4Cm~3vl%?fU3Ngc2S13Ctrj{DMYhs@DbtSKgeZJC~WcVX4=R%mV|Xl0do724mk!8(&e`o&E+Kv<iL3O0Cq$Wg8fFlqCpC%HIBA(x$qG75UO>~<mjl-j`t7Wbcox7Q6W~A)hPfG6!=;mkQgzKcyO7Se!@`>NWNS^AkBa<#E^SRZWyrMr=l#+3q@v(A|RcF5qd6UP<b``*Ddjq-Q_B5ape+cDD3rBYi9OW9{pjL5K0(I+!*26Qp_Xi>+?66CzT_Pa0GO7r4i~3Y=$LZ7MT<lt-juCF1shZl$AvZKn`lI1yuEBW=KNWW-~Nqu{mhR3=Efw*&&4=PXL-1?R?a|(5QZ<JN=PME039WwQldVM#Q?T>YqVa*DjY)WE)-lm0$$DksTQ%F=LYoVIqO_8#0H&mL{cGCq0Je6l>_)kx0DxT}2HpK|4<52iw8Rz>B%>$ud`ZY><YFKD+h8o!lp%`i)nk+=i^TicF}36Y7*_2XH_-rM07Xdx<f879wA5R5Ixl$<aW<SN8rWK?fZ&KPMm_>-8rQUn}RU{WK|u9kX#lU(aCe7t%t-6NZ3(q%dPGO6FV%0<^v2y-ai{B1<SUkMSKLd9%TY*3YLlW?U!jKqzwHdP*9peX;(yM0yhZT6Ab&HY&W@?v{Ls;$PP-znen3N|5Y(^m^ap7Q+_j><lklEBPV0<(nx*c&c@g)ikJ`-qP6T7+}yR@e3MkarLwv!8_h4l5Va{yV{*{g>Dmgzct*#v5oR&(Y?1XI2>f8LS<Ofi{csa+p!u>zE<#C-V%d_a$7x^I<03r)$j65Edixd7%1|$8xa|#IPZ7)X)V}*o_&gl(Z>b+?JV?h`=wXUs2oFFSeMb31ooo*FZX^VGgm=U8go74G&TPrC4|IGB9bU5A=fa}(h96nNW|YpnwO%O0VT5;*V4)3F#u^uGA{lc`EIUnK4m3WAbZFR<ot(yJX0t(E)2BN7(to>_j8-1MRJ&gMm2@iu@CuQEE*tEHbvke#qry8Vg_}f7x7I}zrso1g69``y}UT7iQdIVw5X5(3>pw4@PJm=C8S1c+w|Rw_;tiz3Su5XY6MVdSNNFN-bGcOR$5q+WaQQ?89md<5h*&bBfA8cr)1dwzLnR-v>|5dOB2W5EpDgFp>k?83IV49**}LCDs*I)fg$3gLg!8D>7N;&(RUjQ_@MU!@{ENE)O0fG>Y^N|9}X<;8|wrYsCQoIa;U1xG07oQq@J8M&=}ORhJqgguL6P2bpuU{tw|1sW4mO?8?aYvtt|I!p_fTpyNOa-j`U!o31Dcx*S_3HoZuq2f_fThYrMJah{{bv4Irpe2<zXZD`p?oZ!V#zA#cmjc#V{|DD_^m^EjdC0|U_pe!St1Bb#P!@VP<WVY^_v(hAZ{Im;VdFU0xKj<JOk$o*YBOx66N5ea4y1MV|95sbzd_U0wT4@RSiaFn?Li(#MP4kIsHgIHq^y15cH?uNVb`#DiI;88@aB|7EBHp;14<%+H0&e%L$R>gr^4x8UuNCS^4C!aEF#8q<?dY@&5W7xpCD^2v5GZxUVFJP;T@brfEIHMG=uS@h-D3giXXZ&tXurUaZL??13JRbI*P41xfKTl9V>DB@*NsvW7^>R5NA72zZ1Ab}}m}`vjLjYRg=lI?4n}tti5GGA{pbw#aNQS|^gZ-;SE_sJQ^3B-xl?47EE@EMvu;xKahxLwD$^B3So`G^Kp>jKL5oGJ)jOq5WcIfpAF?aWX;>5M6GC@duN327IPBj!m-c}438LA&BX<_OJxlEdhaF=5_EMKab!d>*thPU?|EnJgai=jw>iS-T-&)}#wlXW6_H0(^3$2k-S1K#72nmP5Ob~n9rfw)ZO*#}&^Swa(ffROoT>5K{z?o4VyP?En&gaJvHyutwXP|dXwI0~PQ%mw|Km<;J;$!AiF7-k7jCdpzxv#gDfh0^CS^8WgUdxr&rSnmMwPtH<QVf2P%wQv(%y(#E$qnh%>^24}e6RJeaDHSreZv{3=w8Nc1wbr7oDodRbxYS^x1uur7UQ?!)b<(5OB3*3kvOh;yO38p#gp5~-(4HI8NnSnkh>k@)i$V<vsf~i~!KtR29jH30@k<p}_t^kAikcW-xj~fCzFROe#H<W~>!<S}-y=HL0u>CpKgnjf=+(d#0+4}qx}OO$v?zw!yPc26f>H9be9+#fzz`%Oxl0%FNs<hXt|COzFkXBsgWY>-sD&dTD?x$JxJ-z+Tir}LgbSKV9-&qasRo0Hb(D=Q|9#_~S&NC+7U3882Xf2EXF#9MJe!`IReWEtDI`j_-U=?iM4mLz82COh#Xw*|J!K@oPO4+t$0rNlGWp`&wDY$Z5Dnie8P2(E%AjQu2vy<S{KW~oBuXCF$^QAil1LPj-h41&MAgpBl0TiWEfSyT#^pf<*&j1Zy`~SPH~OiOFsr=j^pdAC8waVP62hc*e@dHagp+)^HT#CUgaTWm&rd1_R<g7<U4#lYMjpgOu^-iYq`JnP8tAD~_*b*=(xC@B?x9`#WmFRIqsd&v?b;O29c)Zn^|tDdBc4L<1Mb7RD8F+yY)@;Fyd}sW+hPG0G2lfZ{Z6>$c^O3V?$+#BI?F`%%IF2S^fF#$08lkjZ*^7`p_pTe-}aBKTqS!mG<dc#u*haXn+;z?bBq9=>#jLm>cB_CE~jFM0WtP*Re>UQ=?^M1dMlCAniFdpKB<yaddPmbPks{h*mYKkIb{GXC&+Q(w=H&gShX8gE1D5{)-vaq$#!*<YG`hHR9+1Sk9{VEj8y0xLmA-GZ&Ei%lKGsE?TQ62L#IMk7W12JV+D>Ia-5ST=EfL!`R>;tkUjYN)Xm_CU@kg|0a7(3i!~Q#!LSLnp(U>N;t!7*o%vpgKCY5@8c`J+tpUB)U=DX<cA+TEMJ@w4VA(8m0FG=kAGCgr9k}p0NU>+|RN9U~8}Ecc8vwVWodL{e`-?-@v+6yACcy3=L(hMu_OrucwaTj1$rYxhU8FQspHn#X5&o*Y<U8SU>*{J73W<{qMJ%PEJMEjN*L@C5NhYI<c!|HePodqckeM<A&?DVRqh{W8>3dFKH9u!YR{e~HFUN{}`H;uVqD?ZOA#`$AGYDtUA6Zrj69H4ixiwGSebdE_g+8f*Ry`U8hCw^s%C?R3z#<Ch$M~gf{eTB2ul_nlWU2}|oH(IT2`nDx7q0B@Z<J3GaH*4sG=0<V1o99cfqln?7?CfVK-v+UJ~AVOL-k6V<XU~COTX=!_VpH=K+4@;`R<;p&b*$HgAkc28R*RUa%T@bjHzcBTb6JiW-8EVQ<L0>PfecITAO=GNZ84vTV|SJ$Y_Oz=WV-{EYtDm^(*GY2O~rKGhF?DX0vACbo1tbS;xFa33e>4ZJ#(Z#;RSo$io}qI*$Qrb7F<Jo-r1OXv3hQD&H$7UqLbsX<wz5*GupGH$$fi6)@!+nhoUQu$8e@Zhkj`hK3p-6ngOiM<COQXhE<NdV!xPN(PNm_PUyob9w>Ji|NnUbIog~q+VmC<Ysl<Tg*$ELIrKtE``&^HVghv%Ua0-y9Bagi3aicldLzH1^dM!N+sW~d;_!;(^;p-I@{SODYX+|ksHa1^=iG65Qru^8!ZStv5*bi^n}(Luz)nRo;(pdK6xBr!iBTotgR_9Az8z2CsPRBglEx6Eu3o-bNkMnw5A1AB#^o<7s-I5%iEXeJgf0HVw~gQE3zb-*I&{)pL&H8d!78|2RNXID%1u7$KRgB4n<)lDyY2G8~2VjRsMA@YrhQAnoRkKW6?v3aeXDYmgU)FJ+lMb&-;8%EmNWp!A+@hOYDYgqjLd}O^BG=wd4VCXg?n=h<FkhWtLuXc!wkzyF#I938N;Dq<jQWGul;48o5z3KPHXr{My@xiN8!=UdUZM^ukvmsWU_>N^_NKcLe@gESN|U6S)fghs#w=euPA;ET8y463zxcQPTO0QYdTkF6QJW@{dCPrT;EMG-r5}8$T29f`XZFG)L`%>C6N_2=o(yv`W`sz(xCOU~k=ufvR-f;Sd!Jt^?0S#`>UdbQ5+VqQnC-P)VtAAIIK5b&Mfm9<O{Cjr|#j9WB7nK2Pm9i0^jZ2z{xfDWp&0kk!KNX-25OdTJ1gX|~UkwXP2g8LSpFL#N?tZ}FJ-rA-o#7rK<J(wGCu;dSYU8;l6)WRi=G<R#GjKvGQoo_U{K(b2Wz$a<mjpp@X6^ezga+H*+>L?u-3rm%rUn^RW8hKa_j5G2zai<?r)gcPz@p^zdVU~<xsR%M<M07;?F>QEHN(U!_cQ4I#k(+lcX^h7n?uzME0ndfeR%Ml~g`P>CtpmSK$a{NveHI$~jaIz3u$K|aBvRQx#K_PnfhioGj_H2N%1Ha$UbDAGgyt~FY{sf{1&NagE&fY+O!j0ub1zwFe=z2{%y~zNS#_GQ<!xa1u=2;NvPXTTO6$6xz>gX(xeC0fL!8k2O>L(=pwCv%~4~!0k^5Wr|YB<iR%8Q;%6j2G`9Wk#Yu9^SnqywoSWY==R$ZgM<1!w>`ch##gpNxbd<67#gL81d#)@OvcvTg&l@Ynxy|Fep!>NJgICLh91a}LN`xDt0Xw};&SxH<ibHm>UsQfPBz8amB&7Qm%;v`HxUH}b6mhf?1iPuoQvj0pLP3}5GRDXe?@ShN_no)pq$sE%dOSUyuBs7?iJM)ZfbuV@m<TODwT2BG&!>58b~l^)34i^I^E7A}`0C5g^Trd_pDkOC*ZFiEmVcX6|c)Kvy}McY&gRY75$*q-XCrSGa}@n#<d>mg~HGgMgmO@ky|r1LB+4ctmOHg(h85PyY-Zql~O9UPdLTLuWVRYsGZc~$+Xd^eK7nmGPwzOYa2^evK2+HM5TkTCUIM+~5tK<ZbIGO{=Rwk~u9+`E5f_7{k}$1A0~K`rc(f^764JldC&P_Om&TJ#ciXQSKs^oX5r>|<S_R(RHrKE)>}i`U<%jmsw#n!(jp#aZZ_g#&=k=IT5K5xNj-Ir+uutFiBk=wPjq&uGf`<AvPYp_3^^HfJBZzDf4C>Js`rtJ4g82#ZOO?Ghb#O)Ke`r{kI)<T!s@{(;dZk7@pZ*^=nx_jL{@Ia&IKD0cD#1cw6J5rs8Oz!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq8gHUm|v1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{LeY0!$<C)gh#R^Z=PHP?4_Cs`&!ND2f@xh^y=?58+x;gvJ@a9`Kd5{vD5g;7wzX5_{!$UkoSkzgq57vnhdVy}5VcoFRVasKCcxk_<PePs^v4ex+f4@aOS%OGV#-XuPv1@$sFp@gGW8y18Y?iyFimFg5l_*HbGwO6aZ0Ib*j4f-=^=b0Bo?E#aRdNI(Ws6^1F1x<&8BHLp$3<l5QRYVyEmA03owE&9T8B17kU9;Y96LgWNUGFhd>6L-m*%COAlHNzi8@PCnDM20;bonc5mz%T#FZ){f)$`yt;1TzcpT(xOL&7Z*(m@RP(U4zwp9Am{n1TIe}32{h8U3^OfTK@zdh$?LD;q&FU0O3vtHQgnY*J*osQSeQp^h#rbv-Kk6X}9{>p5=TBh``-=F*Ge!V&JmbN{o`jgB|6}Fcqld6bR4R6}zqEs!rDAzG*YB1K;ay{z9p8X#47fZvNW_|gEBq!Z}e_8(gJpRGUA|lu4lq6#ChM{~dO*dnf3omttLVkKJP0W6fAf=gdlMQmri6M#FQtCw_&B|Bq?IT7#o{ze7SQ5*zj9-Wa)q3;kw>mA)v8*MIJ`hL*;eE4l-12L0T`pun)!pHf7kF`O(FDVc3Ovs$Bg<qD$$r<nj_vO*XTA&kJ_q?oW?Vl%KhtA6NHpy($xc;fRveX<GE{{uEr%(@J(4=aADT)g33B?X^ZRQ<TdC<W`p)m<d{<*l`;pAg@1NvoyZEBNyG`Ndhei?)({f0bS!IkKTY!uWRUhhzp^)=GkP}2L={m)aEkRC85`9vqw<-Dwy2ugqszM&(aLTX~>ijs4<8|7&C$ZUtNYTr6C+SBM=yZxP+D9~<a@Ybve?*>JEKPnR0)zwPZDnyrzAHV2C1#spXPet&ekKqh&W^GA!8;omA3B|cmbfKhSsWtYca>n5hd5zZ%H&Cu_&s?TcEmEQB8Pa1Viqf<c9brF(Y|*XU-_fH6-AE9j=UB5h!u&feTtqiwEy=-={u$Gls<j>Pr_q^<I&kB<7M>ql&3T_bjDMeM#hHQXu55qJ%!P-=20daARZeI0tPUVNr|MN(4_4rHqS<~Bl?esOk^reqk_I05Hc_sS_C?{z#^;Ank+-Z0qPj-X2`%I>rK~Xw0@C6hq)Qt1_KKnm?Y<IG7RWo!O#K(I&3mBG%(rCtf1L2+zSu#meFu2XlP^%mBAum1X2|kZZks;FFch!O@;*~RS0n$;d~gyl*xvYAJoW95r#UW@k?QeHb^4D(PW9tl03_iNwl{q6j50eO|tBWr%xoA3@|^>XNDiE6pg}A8G=BjDHMU$w)Pi#ESmZD9F7PNO^Wkw-ZZUcEz34fXW7%5<8-#=?%q!8a?V$4TbFrUrg@sCJI(XBF1z}6*UK4idE+j3HI1`O!`Y^FTZcD&HQw;`G>khA<1BOA#hSwxYu)W|mb0wWS;k$xb()vG>u~lskJDb(xQzb<#h8wW$e!LZcQbF(+{J%$*4fi;ma(>Z&l%yN;m8{%`;QF>rpoli8TK0?B7RF)rykKqV%Txd1vmlU=)_p(UodRZm5?+N&yj%Y(^Pzzz(t0!KPmaDtwNdhvp!P2K7^$DK|*a4=w4f_xL}3lCzOzZ1r@l{4=8ZpEi4B+FqU1!zZ9G|iXB~cG{P$3pImiY@4wCPM3P1v<hIW9G}`*6g<{H0I*rpC*KOEl?&Synnt08bhY`DL=6big8QaWq*K?W?!9<9ZxCzuLg@+~yNp|-3Y?l3Jn*8bG)i3(NRMKUU76e&cG}(?6Jt6c)(ZkR5kJaHd*NwYeu*%u<sfb=DM2{cCv<=(p*<FPm1#WnUoP;#Z-}Mx?@4Bf|5A|z@)o!vpOESa>N0Mpld?`8MitV^8CG~V&f1*QdDgBp9<<+tGiK0Ut`=wc`-IdHt@=r>yYU=+hrxVc6uKD$x!*23q?fh0%YpyTNbs{sFn*EDc1!bNc=ACPppC2)_Nk6}3M$XVQS#wIm&<atT&~K(m*}eMe(~25d&ba*gJS+9Ck|`H|umZT+T492A^XBCEWp2iAu4I%<Ru8tbeFb&m^x(P5k2*~YXaT)`Z+Z#(ch=J+M<dLKN+P)j-<vV!B%^zFQ)46<^I%W1!lgG74~D0bvAIdiEoU$dJIeQm_8}u0Tt;I;Q_Qe5^ULfG!!mZQbHyY<nu-EPbhxP7g)2G3*<pvX#zj!-T~-01bB(>`s`Fu5JM8tsP$O*PH~gY%y*hYL-E75!;c<E|{)@-=$AiAL-=-?$U^{yR1VkltcBk6=DGAz}1nqy26kx=^$AY8*+cj{9HGIMqzt}|inIRR!x?H(=tK^JTGEAxKiffFWPR#Su2@;~67?qrNr*?dIx-6q+<_Bh~AyKts*}EI{UJc8zl9Dmce?;BQz?dxhRKGx>r}|jh=TkKwJ*%K97j-#4RqpA^kHRntpMJy@jB<P`FUo`CeO@6aI*xyGVjRb+R;ldYpN>N1yuYeFtDAS5qptB{6iUlLtD~bxet?zeom!?2+Rp#}?G8R@(%BsiZm@C}vHQ2}V7y9ioTpjrF8;||CnwvU;E9o^<wvq2{=|s*q7>iwR>X%sC3+EvauMajG8T!fDgs@9^4UCVDUl`;rELlO`B)+m4*i9Jze7B!As4E$F-|1rCCXQh3SpJxBn+dHU~eJ$6Ior2@**SWEGZmOyz?xj<{E->H>@v=EbFXM)E81QN+c4UTb4CGv$MK)m^x<9#_Mib)>%fqoH@ndgB2mL$ZnUj23=+W)@fSCyafvl?&UVj>52(PFyHbOe}^PXI2D()01LxHHoDDHHa2QV*7;^u$cJpS{5nKRFzj@lEY5u6Kq9DVS}kE*eC2FE#D*p0Pg^2uZYD#c(QTT}<eNK;vF1r)ISR+G+z2W8hKGm{v0Zc!tg=`&c<VUu#ciQRWr^7=4uNb~<7Vy#)v96F9&$h+69g!v;0B2#{zSx;%QIUELGjB!dzO5cPzh)$`7R{(teim0$)2ZG^|kmzZcF02e7QkCfnKsngq~tnzJ$`L{C_6dbM{FlS|WX!YC9w>_q?7L86FpC(7;8gO96z95DBUp4KV_fu|QPFt~c~{&==JV^UQi)SKY64nkHFU)RLEVhbS-Yu~bq~UhO?$E&W@lt%0>oC9XV3?9>(_h$lQ-=JMrweeuwcLwVV4l63Y$TwT8?vyPCN3=FK$!a7IOj~XlevarS7SLey%LG)VZ-S#D|X%vPQEKBS8c2gQ+Fumz=Vdu4Jm+Q;&2m9!VWnN|$b#XU*IjeHx6T4AVR=pWtEEOeypN~vm3KY~mpY33HK<|GYD<sn{PiS%Zw!YGOaf1ggtZc;rrLSa*VO(+LMBD3C+bm~0Jk{f4rKK%bG|N>et)O;UC9k=|C70!vTo(}zTQYVrp=IayC0t(gLmHLFdQm+5X?HDkFa|0eRC*OFC?HSBt1&Kmzy&RymM#vg4N8~8YN=FNJhoIs3j?s0dyAy{00nCWudf34ec#~s7g$9Sm2u9lv&~|TDJL#l>s9CL`PzGFyozKKw!|}RamiIcRYHRQo+Ke8rH)Qmay}hO=@W`hJIbr>&r_PlPs(KcfYnRe0NXh$hyp=!l;YbSPSPWO{B9d%mweljm#XsrOPT!mvFKO-ZOX*Y@BFL}xf$w+n6N2E_TxXKpV(M2{>8Vt{MS=XamBx4vHLCce9Ufquf_giag6LQm$hZPxz68#5g-G^gX1G3Bfz5trezs8=Vh4HqSKz%S$0vqOyj(vaURGf#0RG1#Ss-Ekf4R8fdUs=*s}G)<q}Xq`V4sSfDS8I5-f1<mMwT8f(;*JOaluT6!36_frb}CoQ@3$2MA~Lk-2^oA0HTvb3kA+R!U>{AYrTDs8-#)uy(e1LZ)yN`6<yZJ>QnMyRs}tI_lM_B4KEnH1@39Q%sy5N(pye$tcw6M5&ml;{AzlSS%$jC2VOgBo!m6`~Q+el+Qzj^jVIhaFL%M3D4okOUlntY?`(Fi3t;)N(oz?UcOZ^JnTQzA;tfyvK{q79OT5fgFdrLU8U2If_0&R1v1!yW`KibU0{`9U6D!%jPh~}6xNp6;LTRS2_#^UVdJg7f$6*t8dSZBr_i*zTSc$kRWUI%i>b+@I+RmKL~%d)=b{UhsrLk{x}s?ToVKXsRU5)&1OPw)0)sFBBtS?c5{ZOjxhm>=BxDQHNzi1Z$SeqBG=~&o$RHvE10paG1_%IvikF)Jj6AxAI0d+rpa;P5C6aGC*6JYL_*1LO(i_S6TvQ4($59Ud8dhoScD!%I=LKj|M$7%elP0%5rgFjo(8o<M@vJ}1YH4{?lclN8Wf=z`ZmkX!8kyAvu&$Bct>yw~6S$%-7Y%LkHnR4Bi7xQ~r;?RRar=UFMZ7{c&^rAKt`gw=4~8!{niC&__{id=Duid_(By=UGQryD2$6hKGCuL&{z(fR2^Jq|1{WLP{we3l_Gqpj95M1RMq~8AN;7~D&p`+cgICt6m1_%1Z)2Cak$`)W{R8Vw2{?A(U*W+zi3{~0-#%6^0%+NPPf*VdMP`;O=qo>q0&r88$!P**oZ2_1zISbIjzD-;EK68ZZwT5eQT^9iwBy>O-{gLz!nZz%?<1~7I}|{^-$B9c``LuI?Qci_Z!r<qfYCv5p*SCItkZF4d=-@f`;-w0E!0T3FIuF>pwwXbHvo$4N$Ucnr3?6(_0X?C3_vvWSX+#k_O&ZyDCXbeU82u8eShD*=&6za4sdJ33>YP!>bcuVHMj_Dh7>can*~$xbAr=)m*9QnpaazfP6zNsNvjhjPYYV);lB|~iDF>gqTWlfNn>C0LMh9(j8(Sk5GIv;;}9nFPm7|^+L_xGloh2TCnZ$8mZIE{DnR#+(usc0ozB51uHt7;wRCQD$+{(ns??idSSOaStoo<OW7r59T*KFj%zyo#<pKt?Ew%p^N=WzcCU7G5;o?n+N{k@Ten4V3SnI}t)x*Yt4zjaNPH<)RyG6ccTKia#|1^`z>DAIA7Z_kftN;MKzZ6s^;xb<d-mLCcX|2#eK!&ZKSeu4zXxuR^RafX%kp&T9<5ox_V}v;gBH{cSPs+e_7x45r+WJTmoSPLhGh}ll4IG>c$3&n$Q~Y3uuA>%|yQXX759FLNaBkF5xoTT*8v!^%VapNINkZlmcWFlYsz`_<3*Fo*Kp?kZTSh)VyN=Z}%7=I>T&KPZUWk!b7U|;lFxdwN!)WSeq6+rUX~)wTWFc~#Sl#}f7Qb5he(+J~DXT)$0|U9HAr!&GvXFeBWyDd#@uy*=Awo>Kofbdy^%kcjla-059@!HC(cy^h;e;Oiz*EbG+m!W4A7)siFoMN+10)k+Q-(?bWOjOP_)v(ImUO6<;MVjK)c&CS*&q+K4E^Rf17szY(RbXUO7Uc5T%_v|21}BK{XSSNG3M%8*o>|O7JLZF31_&5166+!pkSYJ1bqI+%=yIU(}J=khiZ_ep3=r;@p|V|RbbAQkL%xSC2<?gOomo!RogYw4=1{bI5ur!;C}A}Ku}a<R1UQ~r2}XfB4Vq+nq}2aqg2}Rv*cOY(&sDHm<-UTz!7l!$&Tq<WbY7M{fz89VV(FE`MRpTcvmV^N7`QekDsVDh7WJ}2;|(7bTwzr($%XGK|Ld;2YuVCxIx)+EQVKPvvU`DhFj1S410LDqZJtKUj}5c`%}1l%bmC#u?<Rp>TK5Sk;ShCbF-r*zV~)KSuL7m0t4jNz{=ls(J!q1WRx7O5vX+MWrD6XNmS4Bvhn6Z4(U8#-3y^VUMrVVrARkmL8VGYQ#sh9T&k99aSt_v4_gj2;U+zZRZDs)ZJ3U)o}Zf*-=T#uHH4G|N|a5J!UuLSIHf}xNez?Zc%6Vf`j=*Hjb<ff<>Ly=?*f8AG|b4o&w_|SLZLO#q8Y$vy#@4JbOfZRZQWq#;!bXgt~?b=u{MT)loKP6Ttg%kj4&McY|E0$7*l_V|80OcOkcS_Wt2aN*lSH&A)6-9rcEJ=Hw$@Ez~JMH#FC?xGVx}X4qtOwvO014vTy~PBr?QaTePbvu||+a<f-wo+-o5(i-a_&bgEc;ie{8kiqwH6`N=_2Qn0C+i-u&80h=+Gu;V4GBiRZ;Y9@$2wj=f%8I8mxtPhNJj4Rc*k(f+V5atBw3C|Q(g^5*=9v%k-m!j#2jr)P>St7&aVkhB{D+WjZS!QB!n_>l(osHcSBjz*WNPq_Go%jpFU{oI}aLa(E>K&-YArx}Ez?~0^I5_6ks5?27>6kJuIwQ0hZud+@x9Jm^SYqbmRX7G0P|NmTvrdly<YjguUOP6A+@$VJj_s^3=P8jK(OtHTN$SMQk4lkf3)i>C9o~Rv(+9lN-@N{0l#up~MPmu{5G`i|yhXqhyNY%gdRnb1YV2$ZCwwgIZ==EK%ec%cEaVFZtF@z`!VPGYpBGb3z7B6kvc}IIBwU7QIL=Z5up$HjwIx0K&^U_)3F%UnkTCe^NQP!e#p*8jEdE?jXXV^ts|}(q6(8m_JLjqqgDs0?G}-*0W9v2n^G8vdk>Y2#EmaxcI_%RPm{ckL_mY-RW*Wc(Z9&_Q9wQLsqTvJJPf{$#gw4)v{)nVqTHR-w;Y0zpZT~s#lqw?NoRG2&O!1rc69O6T3WS2n-I#QN9KQ3!UejE%wSIY>cU!_cyiyP@@>s&d#7MP<5zYi!r2r|dhwl*tG<-g}--&#7`D*dFZ!n*#JmqV@qqy-S$M-dfJk8r@O^(ye-d*gX*P$6jDR6Ep(_v+CIvIJ_Q37&n){^4tQ+}d`ubpkP>oFBPrPD}*tgN*Sgw^Q>2qQ*piYS_m!>AI&{Iza?Sg|_zvpq}ngYv(a7DLUO3h&Y&BYKY1a`qglGLngtF0O5S98_t?#E4}?Yq&x)>*OSqX=O^1D#*?9nr$35^wKxG<pE|;Yh8RpD*^bPRKO{nnhED9+*X|y;(!nWAB49E3WJMufF>^;Gk@O}XN9Qj@I9NOdTh@7F#l!2=7P47SJ(wyQ2}dYCCfJqd#%|Mdl-sCdIZ6TknLZd0eE61MJe`O^N^SjWW^pPF*+KjZ=-;{NWql{pX0y;N1x1jgFf_FCA$ifHHgUV(pQ2fYGAC0X+9vt0Swash)HnAETqxY5=j(ed6pnl1c%2I^~D|&a`N_{LE~aoK)xqrdLjzm#Dzvv{b{q9g=PX|b=GZ@GkTT~c?cp$gQK03Z|($<J`SkwF^E~7K83K-q<Y4kpl_yEgDSnp`q)A^qGchM86tJ5M*^jeYwxUDMIBY%74`F37B?Wx=HnD22{C%pU=Y`RttCbQDEReJ#BX#5CgmriV->^JYNQ_!znewJKFq#j&Kd9G59y|(ds6k&#61H;wsJ=bq#KQwU!Cc+0PGy8Qk1Z9C0RpgB67G{PBTIt;??GS*Up<}cz!(s+<X!Vq7K5P2>~wO6FN8L@H(;|z*D9c#u;I%hx8D&ggM3AUnlZVakmVjSfvjf?5$)HHI9jv3Cd7ASu!9x3;;ks+G4Xv1ee}$|CXa8f{mjbc^{NSRv9}TC|njojhSJ0USonv%`tj%iL|W?99p7*t?5*g*oijYp*}#F3=*-VK3zU(hrOLbz$4%vTWfS6U5UW@A9Q#W^&sqBG{)U^`i2xj=Yx(VGJ^)ahdvjSz*O~%QclhCs5(%Am^%Alnx^;=$jF%33nZn3PCyP_E9lvKflh@gz~t}9?%8*NB)iX98fon~&oRH7GOW0PfJ3g!b;*d+{i+$8JQ0F@IT7xg*t#M)(3FmicNCb(A5dc+oeXIjn<P924Z{+x4tVp=M>EYN^n2&dX=fT`A4p4p;G+>P?4o!kVQWj2x<FLG#O(*rqx0w}bP)_RQwxlmr3zGqyb#+87?Dgx<W+7af`<ztXPyI>5Ao-II$$L!2+m0hG;Z>%;3l79A>*I^$eqTqYjKS~joZe}p&3b%+W-z09FPW0y#!*=_gELwvA-CYcO5YUEZSy~^XFQfHU#pd(E7(3UybLZ?PJpb==_Ua@I)}2DE~>(R4Po8rt1ak1>i7Ck5dSln4Rq_y4(REF+8GSu9_-w-+=Bll!(73taC-LSg)BL(t1Rec<Iw%$So7}9JgfC&htP85VRTU#=|AB+Es|1p&8>x#w_{pgqUTYK$-~_?c$J^M$$vrNPc-gstt9L^ur1$dPd+#$HITt<OlIEOt7Gib9(vAP?wkT8n8cEV7Ef3bDT?BKdqnf2ddOYtl-DLQW-0o_kYCvjZD3{=G8tysSV9TJkbN1`U{0ypflo`AI59c`4nNyZU-(MI)xWwsuUos3RWyHTItHB_yr{<^a&`v-@R0u7zT_}Q&)kjb^00&;;q^O{|k*^N^5q9{sRFB3A+lMMNiuZGHO1NXD9ynHO`Y)MybSHZZ*_;0cujNDw0w_d3E<SND2w^0{K0~H2#G)3)T`Pe}4K`dJ5lDa4^FS-l%GxWbC7z(re&>YV6w46o)hfiS28c{c9|Fn7`ZXK(Vipwolbj5Ms+LO%pG}F%oN3!ZYF<wCj-)3HYabT7`b2+A<}6ZCwh|xQ)nlV|2zjB>Bc8NNEcgu)F|<TC)Ri3w~?>3F0{CxT73HeNFmEn)<^k6P`Bb><4J^ju)M+8FVkTN3mAmG~WVcRPF$(pj=r}<8QAkzwnEBS6=NI2)FzTrMcqg=$=vcxN>mPa8$pZ{9)eaODQC5JsQsTcZG3s4&Y$kFv$XP3Fwjx0F&mQAb?PCASIqL8g7J9>Le6kT0*kQj<0V(`@tTjC#l+qio(p1r9BTUuV%u`3>1L#F?wkdazF-Ld1(x^r?80g4Fzc~kVg4!!sOamAxyf0i9%q_+eR14OcAoA1wmfkmk9drU?9TjW7>Af9OR>Zck=RcP+SU?aU~aipRq|Ks1ZG{)k>!V{1qKW+juxpXW6pmy+K+lla`v0*6SV6XqRTr;?glNkirazeI0TA4YOfKutI~3q`!RvN@B-MlA5w3(Z{7tig`@muLbZqQa_yqol&>~*PhsEuOK40YHg2$N4f}RmVC|D%`2%EqYL?Ug7Q-6Os?;AY55rZ7vuA;!-`xj95>Vwd|4qCEjO!nu2GT%rt`Hf@mxC-Ut9vxAe>{|W63Fb%wcJrlJ~n36b`i6>BIK!K`d)|LQHT`$H01I$=s%tU(HG@2VNe0CE-aGX~`lCshx!VB*Dv9JHmoA@o{85Pj5K<YL&Z@znet=C@*f?q`=EBvHYHTBj(>`ow^F$5b0&m_;btU`jUW7&=<+M&2qm+(<ZCUEs4nli^y4CdS3{S(N=j>CnE~NsKmCkfIeYjhMJQGK;@GI3WVjE90$ob?*d(68PZx1Ry+;&h#101G@SZc&bk%qj3X@OFur$8;$uaS^3snRMbZI`l028lE1m#vBUa{ppd}i(Wp+ca|E9>r6TKrw9Z*|Wk{W0(i82V>7r=W4xmK~i<(ASMY2_HSq7F6Qz%FwrCUO!K)MdDzlPl&T5}zl^Qql%&I1i8Zif?;e(HY|Y*mZ>PKzbcB!k{&Dqe;zYA_l0(7F3xn-aLjnqE6Y>{O+Eb#bP+X9&!$G!=Wos<|coQw$C@MWOvj6-e{?Z+p~b`hIjXHrx$^54a-eOo5N!6)cjB8qkCIW=yM+nWBUC&bh*w}d<vx1*VrGQs^C(Y*^JxH;d?LEz*mCTd9Ry8&WdxoTJC?`yx&4x+z;PRieGXB_h(YZKFbLj#B;NW_8PZ}&5L-VhYcb(!e^Rtl4D+~cF*?Qt0p~qmp5D)4CE7jPGKU57^TQ@^Kl-FFYy!mB#_6xr3p4l;?o4a!K(&^mJjZ1z{c}vBZFIxuMH>^csg`BWZ`hau!l%oCeZi-`;`nkb6-NY(_*CHGi|EfEhKEmZ+mslPTQahq-)r<Tz;!=iB5~zU1N_J-cs=U4zFhf1=WOR9$Aa&w@rkgr$C*il_PjyfSSOe`e!)L_S85bnDy`#D+IMFrx};!M_<es$G|mqB#FYiO|+lzg8y8XLGs))m1C*I%mcR=1alfXZP#pp>qI~$W0kDi0Cg7HelxKgsSgvt)!MX!nW4*Ti22~jnS#KBBm_!NFxtqUbxN5Ij33P%IpJH4Tda~k9hg3_U#k3~%kUs;qptCjoHF_sN3rW@^&vhG9VVOxLo4&NI6+#1z6CwiC(vsDj`#XvsTu}h7ZQR!xt|-Y1yrq(FAdlQaE0j7+9|K`c;pA-EJI~f<%kJ=W1t9&mfFwpA@I+DR`0;eG%Dpuy|NIjbpim}2X&?TUe;?VDOq67jvN!>ib~2;?_|)mHrc#QPv!0+xeDzLiwQH9ZAB(BeHR|4R(ZgU(yyGd@!|yQ<;v!QwNiy4^0<32?0yv$bTowt-^kHHBc*X6bk8+AkM7;hRsX6Q^GJ#P<Vt0?N_8eX8<B>pJLy<3IEeS+xgKPeuH(VxN~qnXp3@dfZy!~k%Vw_F-{DLSG!}$N>$oVYQ%ZAIEm}2!Gma2|KV(Sk)=K`8-qK~A(P%Ieg&^!3;HSuLBUSexRlz7x!n$J)HbVaPDw(wQZU)&?&DvT5TNH`2oOZc3<_?HO&w>QaKRMQG1aE0wr_ekGG}91ivIKICMWLe5)T7`;T>c0qQM<-Psm52!GUDW&2h*6BJWUe1uTI^doGa%d=BKf%Bbq`T%jI)%y#_<96;M;oU`q02S2J(|9%?2611oAsyIe|Uayd8n6R%cWQ7xnlpqE=@yw+bOZH8?N1{Wn-?Y8U{LwtG6mANW0z+xsu2Vu!*ymHSH^?t#N?A;(|5`^++qFO1hX1SGWdtCEdA{oym$~Zt_-mg?j5xQV;plY&Rx^(Skv~Gw1H%R&`oIE+8L)~XG!w$q52~A;O1dN`tHOm;W4_^`!MVaped`dyb@C)OOw*z_|vj-8;5lg*<pmEZ}q0`rgge)l<jP)mfc}_2CU*waHAJ4EcpId1C1Y<fq02~%N)d}6I^G&IanfunaKZSv678k}+%s(uJNepXbFV~1Ub*WttLHTUEL+dKveo(Eq|7#*Nzqv1su6tT8v8F8DthjPMCrPTSd7Y?;m(x3w5}8Wqu0gxl*z~7e_ZS>;`c;J~FJ1#O5}Ho^plM&`W;r;7x+K}6Ow*C34Peke2qFRJttb0qH0vi+&`c{IYmyG?@A>H_*w1d>pYQywJJLHTvnS6(z5=t*uzD$kR_X`jCh`P#iwO^O$<3O{5FDF%wC;%zcoK*29Aa+|R*+5c%O?RuZz@nl_&HQ6fNg%ARh0NK&P73#!6eQ-5*S(OtdMfsym+ELiTJJU<fvNJoEti=9=vib_NWSTdIz)4jw|*W{cGpsLCl7G9Fx@)Qt8cn4M6q&aV8loIbL;S+@XwF`4B2{610Ozadaf>!ILkXN$Kb`Wb?KZqP4@8ec=i4JVVF=+La|jgbtv0z>470HU#A^c2|hlog!nAQK(hj-*I5niCH6P!ABUbS+Qpo`Uc^J$d!C8oh9%n|9{T@fS|c0K+LeF{y#@hHfHCH__Cjof0Puo>-nHvA(|>FSx@65T>|Fk?!^vFuNiH@MnA`eC#(jRIo^uEmj|+!X|M`JvJQwDKOlX+C;uOd6U@zzb-k@A;(Rc3_~c#rZm5UVS%)?yi5_V~FY@rFg#wO0ur_m=Bvz9)ERl3dTw{gm-<qNPy-rP3?I2da4KD9fy9VSDgzOBM4FnL%qjqr}T)DI>`p6zmlb92>f3|ok7JLjNh$?5?9i%l2c(fV?!LV`N(yVFPu+9GECc4s<4U0qSGN7J#LU){ZOMw#CC_y1Jw%fTdm=>v=ls|c=HszlkDP2cv?Fi4!w0uL;oI%b65(k_h&?Jo*xyick7|$L;GiTsug!&`#zz?nEwaHHpgblp|w94R#$UB^4u^~>4xq@ypNW!Wv3*@{|%YA8JoMkvwWuBzfc;%XG9bG2l&HM8{PT4|02jv@|%ub&{y_5#M@AUW=ne*r4#oHI~M7voc=dPK3=p#BlEX6aTC=m*J;78m2in;MX1syA#1s(o)KZ&=_^B{$%A(}iSVURWabruN=sM+9uw!?U{jXncX6(lYL+qSB5G|nMl`>Le5vWk_h(EC078wm_L8^Y+M<5QDnq(P64p^qM_BZ(5%F1i<vtl{I!INn8YA6~}n0md>Rp)_lAOQKUS%?|z|lbr$jx&2sASIs?yGw7)^f`kZ>XQ#y;*xtN8uE?6L4z}5g63W<1rgh9IoxU+-_GdmKYnbf^q>Xr~nSgMQsmADDu0Gt_v=|*nL|JSGEj8Lul#rNyEe**`GdHsr+PUw27T(S7V{eX%#8zb>@<BF~HLyKul)%WFtjmM;W6dmpa|dUT7QqoK#ho5flGvunCI!Sh7s#c%JVQ@(XRRb7V39(lHwDl0j-O|S0tq)jbWDj*wk}KX?+TX_w_YYtQ}O1nGmDzUXK|)yde$5Zz7yayBOnd+3o>jUzYw4Flh5--scgS``~wIMbeB8m|2)PF(;_OMuE14JnBgmmaVJL3{w$3&cm5t-;@Q#M5Z7B(<R7p7Ei69CJ?jkS(W*PT-G2Y{+CxbPpb1<{6>cSq)}*y!0Ov{BH(Z%00hEx=^MW+!gDo_%g@(PBcF6!>TUL!0w<Ytw;<V^!{mFZ)z$x#wv<=V1foTycl^8L^A>x$NxX^n2_?`ZESa|{qG>L;MPuGX~!E!8uzGU<fIjRvB^=ywc=9x%my;P*-9Zq8qD~vwuZ6qk+Xp_*@2xS^)v>O*V&d6?lbc|T!-@k&+ur=uGYJ&5+Z(ND;bCj%0pf7WAF~n#SpaaY2;VWYrf8Ma;>)Wx&!xXArlMn$=I6(8KfOe{;qSs)tX<Tp=?(m`$uk2nf93W}iQa{*M8*Wfk&)4HJ`|>x#W<+#*YCL4-l&=vkN5Umcq)UA4*F|A%C<bU3m=%xGaC)Cu2Bf77BPt6?X2l!C>5efIM>HXjZK!S{`_C1vfVGz)H|+U@ZeiFb09afHS~?!XW}mpFe5bt~9=YR>j+TtcVh02D8Nb4{w8lbFTKomMVsEL(U2+Qf9;fJ)m;>qToV^cClNso3i4?;Gk;w*>oSdNn=zB~w4xJaiP`MY>>e&7$Ii9Z1dIUq=vJUVE2UaYsPFhFU3NSh6t0S-*1!wC3uZ~Wiup*PIl7-BgGbcIeK0ZkA{je`$xpA-1c2wWguYG^VTE4!gEp^!@J*oiB1?uB)AP|6{ltz*{4lRR#t-{?w*aUsqwjuY=K!i3^s*8iCGw{f^=N}z7U9@YOR)z_P=gPI^LaT_@o>;j?h?Ep*cST}#p5~c-L@W#LQN2df!0vNuCtS;z*m1{W&_#ciN3Bn+S<5&598@Kk4aS^j8WpC%OaS_vz)ICxls!X?*YHSs6TRha^u%n)^m5R>QkD02)DGV+KLhsTL0Oq$=MgI%PSyb=O@lPBh+Vl>^_~EQ9qsHCTT-5$)NsB8hYeX_J0#XIT&UG}toa5|+B57=<7H!jOrh{hU+D=Ntl7yf?SH{Zesyf9N!9IX<!3#CqlM<GWh8h^Au{l$Ss`el>};pf)bFzYm82d&K$84R4<GxTF~0r|C{F@t+l?CEEc##eQRw;>yWc@P<R9LjK3#{pGjhF4b(@V)o&_$GrQGdArl>eCXvasluQ>&!H-AR=b&nb>0}64%{EXfJy>FzRH&Zj`_S{dBc^BC)q(J)6U5Q5pPa{Xf326rcxw=jIgB&lqsO8wg+yyEw-czB17<@z{$1dkGdwZKaxzC?Mga5YqIuOO1Bj6dCrOhE!MntME^tr^|RYCXueNPL3dhye=b8>V&btiB=fT^S?C1QDSq8y;|0s_NB^<BLpkGR=Tt7b|N0-nI$`8Es_m++_4cS$i6S~dFyi+jA;`;U!O(xV}C5-HBkFIO>_8{y|kHfhc3T|vVN?42F9pgzffYwW>ysOtN<Kc;PUwa)bsI4RGZWtXRU^C%2Z`4SV%<C!Mpj0H|B*bFIFs!_4)3Qtmh>(sYWmIb|qMomm3frhPtK)zwEWHI&oBswGpV!c|(d_CR7s~PRr38!ObhjxXvrp@Ut<Vv%tKKG+XjiXV@Y|>)0VBi1u^OpgjQ4EC;2FmAy0SZnU5UT;>>OZy>UafYiQcPcTg7gtQGms}}ei$BXb}~G0r!Q&!BBc5s1C$w>M2JISSvnWgu;d`bt)`bPDJ+K4(14@!s2J>HW!Hz>+D1nk&Lnb=oO$-w)<T4Xm^;bd;9PKx(34(`R>LLb$6nTw(>6$l2?7cv-<RE|gb`r+o!%jYOxWlpYMGd_z)=p48Flg1!ViZebqVdT1<b<F`3*BYYn(070<AS;Y=~aOsku1g7tWYgCI{W<9+~le+0D$@+?tw8$>~%XBPKC8QLKOwq`;^v#q|!0NVx@tp*~YG$sV?zU#IC>YI3ZKI*5l<>Q99PjAoF+J<tOM04p?aZ(vel;9!D|w0Fxx#XPM2^L(fEBj8B$GFm`Uzl*@s%}wF!H+;@n8AFsnI&JI<ng}k)6eNrm>cpn8a<{56jt7VYr4AgKKUgSs`Gw&~>93i=LdUhZ`{YULfhUxt$~RdWTdFuNA)T4siE(x(1P}Y4?@L2ay72LDaTGJcq6iuJu`FW6vEe><7tHX0Tm~kwYBPpV5ET4@fK?fH9j6EE(5=0+!InUK8aw(VNzZ%lBj^PTxFYrV={WF|_@P>H>*dLqWTc&^2=kxY=o{O4J}LOT(hJlx@^<=l{D<ttPaqtXX8_KDx;|3cNvLT};YqEJHGm{|WR8q~l{EyCv2!eFdl}GMoneTWfjk*tFHYhtO>L+#dK_X(cw^jGeZzOTs#e_UvBBZ@`|v<ckxLD%cZ2LqP*mR2cH8ujGw)yi^fH0tCtDsM2$fY|Mm5#OyQxo1hADpXK>q<ZJK81j#3O!BJe-9N<5qH%dZPsRcx(J{SG@jNf-<WoMFCTJP|tS-6M4+?_p?<-wI9<ikoI<OjJI3HFh&R`SS|=SG}!vgt7S}D*oBC|vi^Ln(;OYbpbIk9ZaZu9xgVJ<Q%jrx(Ue=qtJU;@<S$;uY?wNY8y;R46EA{ci4WL%&qNa-%n08|qf!|r5`zc%6yd%vizo)XQ<d_-gPqQembR<+k!};xhyw%8>D<~p-za-9N~b{qbiqKDb4ty_3-cZEo?=M#{^wLa5r;`K4~5_q76TAx0ly5Mq?r!|=Np()VN32q#~}cuaYH%EW#Z*O4XM_)(@5|Y$SLbIQ&H3+=bGT7xfud>T=!_KBnS9aY%;h}8(f6`UWm4`Msg`K$2(zjzvt7H(qaT*>&#YiYiV+%hw3X~oGAhPS_9Uj5YU$F4#pSjLLJiFJAb~_={&*r#I@E)&E5_4(}^9D9v2+IbuhboE@oQ-*=qUc!|kOlj~))VJ+-J!24I~#S8@i=qDLGh{cWS+wd<LIELgbIHOpej#Q=bDRT37HGhvg~vPZvLSW)(hxdP;(a}wZJ*M4sJ&Y>&>P3&RLM1V2j)Y(AEQoOnNs3;4`IsYR)M-g%Nahm;R3m~6FN~3yfHEn$>-1amUz$qeWU0&HTGX;~noCa!O<MtbS!iSxOjZ9Lip?4NJByF#2I<P#Bg!#{TC0^EshhwW_ieTQM708+}(^7a=4qD%7SMPsEh7hv*CbY2c7@>{?I;&-Y&}=PSQ=$4R!H5Xi!&15D=kvJxXg$EhwueA9RuVIGy-Ge9q)IVL{y0i#nj%EWKs))Iq{Xos`20XCckITPO3Rn?*Q5iPt=B1L^%Kq4Dsyqfgc2P8<5!-r7THK0jec|~W{s^XT^7ydcbfhDEmHIS3c8XNgr)23&QL)!(?f$3mMkTJE74^I&8guNH?d~#YOKCYL`Y?kvW`Q>AWvkYP;fKW^jh{4Va<zqAk5uLWIfdZoZo;#`rr}Nt6_trfnc<lr7G(25EQ_lMZPDZ#y}$&k0I({ec;Utv&qUCUSR~bM+%f*mf9F+pB?n`kfl&;fy|eVzq$f<qfIT4M=@4U`Kz7+@S`{h-250Ji!7xi<x$6qaFjBEN9OyxnoRza)i+t-7OwgsV4Qmia)s-ikm6GrD)9ab2#<_EBc>#Do&8PY6H`<_nqPi!gm?u>R=@cpzp8uwvC`s&d-(?I$ss4=`o=r6K0XA;^@V58UbKBY#vW8+YmimImI4;V?GU~lv9Ttssjrc|!~(f>3Ob#1l1JN3k9wsVk_KXfGue2M(fouYNi{V(BiKUdiMa-Vv(HEwBeT^0V79b)tf5XDb|8r##>JsBTT9=X9YC;R+ODJPyG%Is0lJ7$<64F8mCEhER#DFn`4e`tm_ZQ0K+yPrd;jL8YuJUQ^uNGSv?X`;9Ljw=&+X0)+mv;h^JhG(GgUVYSX|~14m^263jRN9Q{j1jIfXSR4%Q_U{?;-sU?n19aMrnYRnK+>QiHV3YgsF12s8!J<f*w%aJXv2-`#3(5GO#A30?evp=W~&BFlHRNCv!Xm-2wtDk##xivPINM_gxcO^jK&3Lwf<g{Bq`V|btcDL_C8HlgR?(9G$C223|0#eN6G3Gve8!}8n0pEJPWoi;LSPfQe857QBxS6t3&rWaw~>DhDc{p~pNu-@!fUV4F0$-kEkd$7$&UH=-?pgTed_#OcA#oq?=K^5n8SS4eJGCXw^`!o>O)pCq!GQ<9wU`MC<S3Xek%SA|@9fbB?^tl`tOPPg!keyjmovy4^9Q54rW6e4@-0?%`<)KR!4nz`VwrIYnJ41l4k7G#|+p?ujI%EKRa_D==-|&M)`;^?Qi4AhC`qwkj3r{R)8p{*e2;Om7pErOEeb0grTHvN@pzlx=qo8odb)Owwj%^dU%G&KPGph?ojvv%-8UU#&oLAOLTs}|A%j83Op&Ryv+8j5V&j1R{{s|al`{s+-g-S|j`|Q-4)`EDlgc^(<q@qLycWPIY@X<q^H}jRC-N*r%K<xr+FTb_8G*fupnw<pIBUsbUS||k$1lb$c46aXf=z<v0&y)Q6Zy6ZlYQkppCo!OfHy@0^V1_w8JwI3$8DrEsK!T^cT~YD~3vmPrO;j%zY%SwJVuk=NR0v?(HqNW|f;gsmxuVK=Me^5@Tl?}Oo^0Rrg82AttmK&2breKKGtn6xmUnf!GIK-3&Cn8De#&`V$oYr%$#35B*c+SW+_fzZq+?&zp&bgIhtzN8FYaTe7_Nsfmh#3QzYVT#@Ft+r;zylj=W(}>I5LSViEs;eTlwxV@)LsvhLrvd<6)u;?NAF3p6_^7av0b{N5ks8P73hFHq?&1>V<o+aqtZgia>*JDL{&WBH8$2zR*a)YXOm>d7W8No(8Ef{I;Ul!~WoWNkj7iS+M|&k!W`I1Kj5^)=QdUsBwz3D|&AGr3&7Jwk!Lt{MLJJNE{G@clx(AiMmx7b@x3tVA`3CqP*1PoLP0GUj$3)9lEsy^byomY|8+$XN#^+aJ^KUTn7>Src=#7+VT+qDc+EqNRm$pyBV_*=s$H}*!fQoYq`b9xFnl*7j`k_-{MoJC;$b91*39v@bQt>XcNB+B)DrJOAF2;N+I=O(luXdd76fhMBs$%$|G!0BFU9)E5jfJ0J6xy-NVeAG~BO+iTKK+A@8lErLluaq<Gw*1nt3NfumBG0MYVr=-z2&9%q4J3|;3oUJDm?N=N|^c`#2;h}@1%%0N+H;@tUfh~OJ98pYsX4czpp!UE=+d$@Zr+^YLc!^y7!=AxvGCIu5HR!rSo<nm1}jQ`i94YEC_LoRR_rfUENmf)nW^=>T(i%B0QB(VM+T!*9BMR0khV*2S)qYwEcN;@EtrWk()s<1umDj9y}6?Ev}P`~91e1i=y0ob^d>{o>GtjG>T9Bre8oB!ki0bU1aqc7XDsEA$$Bre90cDZ>^Ip>Cwts%eg3B9SsI#ziibL4blXw0a#gH<$`&C76q$pPlR-VQLt+nY8UN(BNk@%BL%a6qLL;lF;($7_+&C^rn3!!$T!U|G=F6)xIA@f*5@?NR+^DaPoJ*j`ga*@mlI62!N)5_jA9#0czga6Yi5xtue2g$=fjS6sii<>TOw%$cs=PMVcX(^HT0)oZ$TIYP8@^!*t)0RFu7$dePEKWVFN#!sKQ0x(7+{7wyy6?J=*1rEKRih>BQdzguUKd|($NVcb;Q)$OL<sRv+<jhFHyzM|@dJnU0IhV@6*Lqb@lo(%!JARM@=`b2Py?n|Oqc6Ozv&+DJBbrkLpJ_;I*YAfHo@GrbKH~Sjs>1hp-!F!W;n0tH0}mfRO;DLokAp)VkLZd~*#{vaiH_C_Vyik)jb=ZMt7OXv&I|U;QXA`X2B&Y*0lV^q$gtpugj3rT)lsP-QF!Y8Hp{2~gN)cS4QJ3D2izP_3=zIAX{m=BIq=b~3(CI=rm?(fD2+pa@QgD1)=*w%L(6X6ZNynN`Y*td2dSfb8JKhYFGvEt)^cJ1)@trx<8QUk2UuYcT8>9-grGFi;1=x0PRUzl`{=lEwafFP>^qxV65N-gv92A}i1@#&_Z}Q>e@om;@GQbO&#js{>a08}CQ$XxIdOcHdVEvblImmL9GP(uSr)LSj3>@)`0~UEd*vEXWizSPbCvz84dWgnJJ<JmQoL6uD5R9l^!NnA;+yt@;rn`QOE%NmlE6Vyp&k!3$EL?mjn(KK*4f4M9Mf(&tAVpj46j}~`hXe2&ZsmeIoG$WOcO&1DOA8(B*wlY)98(bY@a?#GD;9h+eI70t$#Ub2P5Xig^}z)f%TYtAB;V?&pQ{H`zeOSHores3v&CY2Kl}(3A@luzG>h{7T1uRZ>Yg!v=c2A+tDadh+C~YEj{O(=oMCK3AhU}h&W@`D1VCvMqIPjfwDk>D1}O0SVHlOpr#NWV`pv7p0RgCUSDsswY~^R5T`}OF>fei6-PnljG_w=>P@?-gowgkspGD0^dM%n_+13H*q}+C>Xo^><gM1!*|EV8nJ|`+k`w<5jLyoSBRelr5dt`{$0M~MUGR`WyYH$@wC%sbyPfbxFklQMb|$zs+ag-JLmfk^^=V{s-u1T$+4@nO%5iC-L#*z=&xFYb@Ucy=I!u<@@{)Ey*+zh}D|>2ZW+?AiMLK1VEnNOyePZxw^%6)UI1<V+hoau`G`VrEuk;|M;v?_VpD@c4bGLz{9wp)rn_ftSSo9^3GPI25OXPql2YKbhsjm!an=~jUVA!_n`D1g^LT22duj$ZbZFciSIRopYUSS=xjT~e#dmtYd^WvUGsyZ&~CmQ%%=M@3+*<NQZyCCkCqWvEVjTO?zZ|i9yRk4Zqqdo65e(BBwQY4oQVGzGTmKS%UG1Q(Ti96ZOHMn#DG?GJ3@<aq{SVBrs^bL}~NPbFy2eSO_4`dq(gxXke^X2RTQR*EV&0fE*@0R%-Nj<-k5xsX&sI6EHG9k$eJDCU{Co+c57Sk(h9^6}AwmQnJ0eQ)+1xhE&6qc*l{Ne=bj0+ko!8Mho=OxL?G3#IuxNgHSuT8YDB)d5+Ms2TCvb_T-Q*qk%bKL0CX6B*Mr<aSpd=zGcrC(~MVy9t$)-H^KisB1rA1$w=1#KBB(>%2aEEE4ULar=zTffc<XCtDio8LR7(G}h<<ZS6}Trle%)6IopOk{?Udit~90)N$(3;Oyh$vf7t(GXy2s6wj#rzh84)?oec)4yy9qGo`tKsd1p$r<%J_>m{*TJ7PPK&9*>nhw9|R2Y$Q{{rWDNB}&7EU3nXxx+zti=ZTb_J<ri{G8Dc7)7G_9}t_94)aER-%jcWM_Y;E8vc5h2}TmWf#O~riFX&9xz=)G;7bfSuYeR^QHhQ2cP{(jU+*Lad)c`*D1_Bp$p*$)e?;#n7A~x@9B!O0gwg5{JF`_L+9o}Z;5~mVM0F4X)~{4nE|X6V1Iy&!yybHvIC4qS%`Ky5|0H9JK)0qA0HW%&?Dn->OukZUUyn5K9vJ@_Tz3OXChL{h2Crc=p%^U((wNKYI9aHTUt$~8fsP^8AsEuo#Lg~6?9bZ=F{#}<Okwnftaabj5ebT}8jTMLiu(tA2t}{=0m2pZ+=B!yaP$V6@(@JgF+7uqnAjlszl~r{VtUoe>z@)qCu1ET`}kJmJaZ9Y9Suu!xSACpHNFoJ;x&V6q)qMj{|LKdnAx*xrRr!sb3>F(X=K7l49heE)4Yman%e1V;fZ~uW$T2rtMvsGt@070NE+8zbf6e&t}~97Vcma#Xf0LQWRWiH62(Q~G|fIV<IMV4`PQ3GIZ1MtrM`FbEcZ!uEvN%q!&iP=dIP=hv=~+jH2iR0lR(LagbI_=hkIk3?RCmso(EKTt|h4LO&3$eP70ZE5Tm?Qto0O-(<jbZfw@xf-0&!XiMzVCKTSg1m(%2au_QxD{-T&c<fu4cmf2Tq`$w!e)C8|qGdlFAVsW|U_Avw<bpE`YsQOzDi@<Lb(PxY!D|9deVB*gReJJo+{#BcgTW9H-+Bx<;9<<NWW&Mdf%P#Xh3%%8sv->2j+?*i`v@uI7rsrF}S&q9&xHQ$W9V-Eox@?(@m}MQ-=R-N8%O8L3nH$2~6%~UHy$!~8|G_9BI8JbvCN06sG-_dIXZl^tQW5MS3P+LsU=7Qf4R3@Jh`Z+UYD)D?Zl+A@CP+$l&Gm4OuZh+G<ZE*7^se)F)fRPNo#|F$BbRISkjuI3?Kb~J0fQ%Z5)X{B8rh-%XJX9jTYP^jO&bPDlS=R_E<o>DhmAwxrsWZSow5D5Lm>L|Ml~JKL(qY<@(LPE)cHn%ltuXu1`~+_+1QQ=60TlqVz`4_bs$~g6D9_Bl#{Y(TJBiGkjLGq;o%?(X{jG5&HdCjDvDi_Mf&PCh<M!6RW0s99MU~q6A}So0Z#e-AP~?fw+Z`*QM#h-Z-4;Zu2)c==Yv~8FR?qnIS!GD-ESQcV@?XLzWz~)PVL4oY=Yl3xr&&FGALXEf129LOW;X>2UrWBM{68w8+1+~IFo`N8AFj=cZaYVA;cv8*CJsknk6YP5nma`b;&SXWT9B}Z<_I0gj(%vNJL<bc4<G2zA5HHXy{QnMeqxVppf+okD1_6|JMOV0Wz+D&>%ZGS?|@xBtNMk66GQpVUH}Yk;kJx+0u2{h=OHqN_m;Cb5@X{mClRv#nWa2ec=GK_d`XJL7%e&?Yy=9dc6y!1z$k!HV{Xb2eE@lMWwM{lK7$G{o5r1B>ja80Mrt5@Ezo4S;i(Qcd9}s7G-jKlm8SzaJR$BB-r1uC`r;K?ioM|exzV1Nt0R02V+uu)M`%XSO=EIg(G*=_|M4~Gl^-+H|EPh{xx+rKe(^K%DIDI4vG+e=;r<uBGsl@iDrP4&(Q%1T$y%-=LcUI+J2xyED3E$j1`$uAx+{bBnyj8?bXEF0n~`-!2Di}qXcO#b}UK(-HwTaq`q~SX-DIqVJj2h6fMB(z+Uj*B;H|zh|97$vbgr0b7Knju04MP*U2QS<Dmb!`1Q+1Ugz=Kflhxl^?0vEZ<|qzRJKH&c#mGWs_V)yi@RRXK#Qpd9H$PxBW!Za!^P6(h{Z&h1Q(QS2OeA{tT6;PQ6-$wj$Ny);C$VHsL~25Cq?(q?l94H!8fgpV0a}me>JTF$^Apz4CP+UA<$Kpb=W;(tZR_+X|ZNp6xN8E$;+GTpzGu(x=ue(()0QL6s3Lg)1u9T2PRzVFH7!YCnHrw_Yqq*HJ=El`&f3!JYszS9yv}}R^a|7d6_-_xmQ4h3EDn4();AHXR|zXouj&zH0bz*#O|9lS!q!_-Otnh;J)(gRI1g%-&W{tlFL=<Sd)dhTz*%aw;x&h5e*7*gy6ehk1l#Sq<0m8_)&|=K3V!KJWDcJFQqKmhuNjEZvw`bNp=S}w&naz;s-%h@$aVf*7wC>!G78L!AL&q4uK?+3Ext%Mk?i28;f<H1WAYNnE`<igCiOD6{=N*few^UF~QQ#Ec^uoi8mz~$F)3r`G^6@7B+YGcqs%Rt;W;Fdt@WWT6a&3@6Lp#_M{H0Fyqv&2&n9+_R4dc-H;C-P>8EhsCL_;7S(`ypFIUw8dRt*&8(o}Qo)&Ks0mI!P_1H9_sAE)A{LjIVZGS+>=mC<A^F}tyP9#-vW|=MxQmVy+uw&Vu)HFeM$L-VZcUtk35lJu4RNGkY^jyj-JY1s_u!gXWaiS6d?=-xdS*bW6jD&;9jnaqJ!o%S!}t>PSh64hb|OCTu&X-K-Y7ML8Wyl>q9Eiyw9}PtdEA=L;mouA6Z`v&vPgBBITU`gGUV~Ze9_A?C0J*u{5026k1^d8*3=v#LOIk-G(hx!l<?QQDj~Q<<oeS{QuEeoDtRzw;<Sj*+=;A;KK+U&&1klfyJJSRQ<v0+>NvEH624<=E}$grN;cOuLeRVcu6;tGX2j@=$6I@t3}^vW0{`Tv>fal)u1wPW<J+Y(6@q`G0eTC?!4@<uU@SZYOCpYXgE2xmtv;I3zJz2vNi$yI*Te*6v_FzzwS)hs@HRFc4qRp#Nj=$Xk=8P)iyZ4t8xcbeF`s(4^x{CZs>b=di&5*9157$TlgmmALtHVQ0{s!Xq|Ydcm8}y+ICgVrV4_EZ8#XkU_M^N8wCTEGNf}5p7KE%77f^G&J7|7nA(9a=%UwFxED#972tc(ENOYW}g|M}GZ;A8lH5zzl^qVP}H^!Wy17>lHT;`f&Lf5hYm`Z?qB%}aO$XWAFwJemPeJyD~Ak-9?ice!7GX`x-nE$M`1Y7ae3T<QQPADN|Ffi;hcGCp|x|CghJbeW`??oIkJH*m4h>ozRQ6DS3#{yjrKh20BNTl*L&fxF?`E`J(q;*d7WNh{|Ax0=;(vl4EnTyP`Z*l{EaOo9$=ftK%1hSW`AS&{zX|*sUv*}kbrvj>yw|A;w;Vnkjzz}seG#g))3}(ekiK_AKpb7_x`9U*cCsYl&vvsMt`Ca}Bzviw!(s?1qK3j8C`L9QojoJ-H49FDVl3uvo@7Pwa;{#i)(=G?sDFac30_P$Y(Di;_s%QDDe&dTL0PuS9Z$t0NPyjn~;gXBFymB31JgWJWU6R_UHD<J+9sQ_G$k?94+}!nAXWa;i6JNiP2qA`AM+llCMBTJk8iw*Pa&{5J@a_lQB&#p2gLkoe!*&V@D={@hM>HaxGwGr|i_<Bu7c6c}DD;?2<`Uco&0#V%VgiO-&icO(Vn9(%X}?Fcu9;{cvhyBBH=3_+$PZzbDm&)k$PS&Dbbl2tmDAg2h!=+XyK?~_#yO21Y38jufUgxAb_GhSV)`Vw>ACry#h7FQ+t;!VcjNk9RD;^(?L6YArHz=;rVU|3<-@Aw7{;dCz_{8Sy!6|jy7=7D8f+jJb_!Q4bcj+5S~g5+;tgu0v)O0?diM>1!FAUXNM_Qma!$*meXSk@iEz;Nz5~$gY{!k?8z5pi-MK-<c!i&V)S4G>bc-T!nNcNIx{cOwDuO(BBJ*c;$wa@5GM-U101*NLpQj-KQIWrdLyO(&xmh46)m8Xm4AF*B_KsYz)njMzNXir@Y%^LAmp~!fZ)A@hgaNe6M3XWfMQf{c9_1&tFnG?(@=5a<?UKV7${n_Zkb0F=uhFq?2#&sj{$j+aR<1moOc-N^@907NkYtO-#3qmVKMvOyf|1?-S16wib1NX$9G4T^@g?s8${h|$*SN5A$h<lPD2iO&z)aX;ljf;uR6UJ9xmWNR%u;zyPQ4x!efZT^Kp7&v64;hBl5Y@u*fFqzIRK+^!P%J#h?a$?MBnsNjy2d-ePibWgfv66)K}%&Wx)BJQpXj?sfxp|Oj;6A$8x775s%B3J5Iz`E0oGUzB2Yn47ZDa)f%-m@j=cJt+AD};wvvBECACs`)`%Nza&)did)S3VDu*3xlkZr4hK>Wic4uk-US^{AS7P3ZAX``z3|`cmob+&$teTTM|!1Lp^}iO?C!f~t&CA9wS?wth(jEzEvwQ$c;!5}u6N@U+STi?wu1dTc!nq(QuF<Q`Ic3=Cgg)ZsgbxThS3Hm`xJLdg0fdB>{yR17-A6zsJs&OFr6Y-B^(U9CF&8a)HmeAGSBUJkF!?9#GS*3kLxWRYn$}P*rpFDJ<CoZX8aT({{w&-Vt7W)MOq-));SUvu9}M0Z7qbrhb_qhGb0EyBs*pAGyk4dL*lue`2_}Bls7r-W*?)ko1tJjZl<vhYMgT$DSUSc+fec50xth5fzJzPUPXK&Z%)AVOr}qsI($tV)5rM|tx?@97MgUTx-yF^0pvn{$>74#T|#`=a2N>JT<7M^?5^B43>4=eorWrihbZBx7`y_;Q(BivXM~`MBnnK(fp$ZcNqrUzB)gq1jR(11cL~62kbR5+N%45OvOXGT-ZVloo<%R$OT}9Dgd#}t`2I?NC0L`#j-0ajHR8x^ut&3bnPPt4n9uF~$2)B2y+Lc>EPFA4UP3r=Nn*PKM=*t11A6v5;O5)O1JjY_Xd3>B(guniTdH-xl@Ko^DfO<9X?9)OAYrbL;Gjrejos_Lbp4*yHQcr5%i`-$euOCYMtu=ZHssX<wOnz1anxr_G%uZaiChjIQCk;q3Kg^Bpaznu209Tv+CLY>9)+E$X#}=5nL<l+C3kb8LkqR3^pYOWjZO;Q*plBIrR_6W!?a@rH46FiK4nQ=TM+)$zJvB}u?#+{H4*odJb3m&h@!GQrtC|%P2b<GZ)wY0ke(ON%e*C|1+Mhur0ryL=iIq&AB0fB`Ea$%3bN~oH_|YCHmpFBtl?m_k1Hf&mD;b?dZ;78m$kIGa3&g(5lHo>eTr^SIq%LLAyaHEfcMyrv>_FVuQ{4DDG{XrVe#)IT!j9l6B-k&ES4E@DtO6Kd^NZ;Rk@V}GO2X+p+Nj-QkN~gOg0hIy>0`$!&7Cq%dvVbi>D8pwPAy=786Mjrq*F;6xA;%UZ>^EJH&(mRt*M&cPty({-px+NB#xWf%~%FvvRyk2P|)%gK(2+$`LmjfPwlT-_yg!cBFcL-}hqUz$1Ze0)ZCJK(?G^Chd_s5F+kel@M@a9Rpnc@Y0x!P9i?n`jW&|Oh%{jp2+pkk_n%4NOyzOH&mnkm<Qx&_|79~%hUQ9B|BQ2{h<ho!5ZD;EkVOq7~18w!X1=>kFL4HtgP_GW&-(Oh8e0KFwIK4E3hk$ubW?7Bgmkg3wadg#rg^AHuoYrc`0rdef-F#xYto2Xqu|Uc@aOj#t*sF#o64^W(s^A6v$wTEb|xn0xL6%*z+<|;}fU^v;0wsn&4omg_eT!jXbnJ6)XF>#WqXE2{0wZV*72%aH}Kp1N7_dC7vuQ9|UURxXLC*B@&o2<`^4!3S4BaP%b>vIR1BNzPY%b2%ukelAzKopb95{Q2^4M&ZSvC(DSNyMMLesj4@2q>xwR?p=)kfW9;N;)5cYz)!L$g<e$ftD5R(Vj~O1zt#;}1MWIg6WF4)W-PW107Cg^X6*~s46{QRty$q%>@FpTb9v!lx`BA=M0jXG&E+Y7GTmu%-u%e$AIW3S>9)>PE^hBBGf)32gN_)<*q64GVr1(ke=D4+@uR@4tfVD*nb#+X1#vN+p>z}e?uz;`ylLq!T6@~-QTSjn@&)!{C7-Wp1q~b~F9Ib%Z-eQ{d8I_x65E9`nj?Y-|@M20D`0e>3s+a)BiZ7JV)fzmpvaEm2{|KyimuQ_zTBpbO9{6muHD}1+lEz{3sXpsU7a^)J+nxy~6u~k~ld7&A9yoX`*IE=P;L(;r&t8ZRV2~YBCbD2;4&mhI*rb^Pp3Q6Q?8EFcM=5ahrKbnXb*dbFGtUO^jg`NJ3pBvm)Cc;91cntH$;vXfstVs9r3oxmwTg{{VIpwD`+YJAWZ`=+d=t-7GF0Bxd!S<u)RwF2N^_NXfjc$=_$s)v_O6^&yLtRsHdJJ|a)A0j!(e&Ha^G}l{P&7S#*#5^R;=gP2CmItE;Ee?6g2f!KjF37{Z=m@VpEIUS17>N0_@?Lj~ZNP(g%|)X9zYC+dw#TY|Cbc+T3l44e$r8q*s&^(&WmQ7jJ}WQYDUtF(^U|B#fQssK9I8_8xB;^#2|hXVv2k=y9J%{{C{^?!kroT+VtrRImnctkO3+f(ftVR4Zga4~(bo1b650@HC_j{nFJ#=<I<BiGI`D{dDlql}?8JN<3d5elaE^jb!v3@T28CI)1r%Yl^0-ts?5A@4VTkWzM|R^e*~PGnmV>gIQtw;8>t@Pw-uE+f9Fx8I9ey^@qQ#*v5r!*s0ZNu^KWxzmXFIJTr?M%`<mWAR0&00<nQbMJ18^$F<SQ;k?t35QhIqGA{Vq*Nn|!?@VTjFIP6q$R%BQdBRrwD5w~JY(uA!Fm9q@6DxquYJo`Q07?|yl9V%GIx|dkfd2CBR@xCc{*&ZBR15#M8EyJou^Wd};onMyF*B90Fe5aY<ok2Yu6rscF2=iJJ5+U8Hp?~d9?~)XuHYJDdVCOnZlrp>#TTH+g}>gi&~B1j2^SpfPG=JH;ho*$EW0<{q*lbN-bWzxd<2?>@k&de*bwKy>+tAn0j~k&5?t#S*ZRO^G?K|hL#x*QX(E!b_T_)^-#*gA!&89J;cPU~e~JiE2T3BOlu0B?N<y-BkpQp5>)=`NN(HP0as;RZUb_`6W@m*<kCRM~c8%$AadtAzB=N}a(OD4y8AL?z!}b%dxxtK8c$$}Gh7ToZpu`3;Fwr>(f;eFV4Ia2o>_CBqfQyI;fe+Zc0PtaDlc-q1v2Zvn=Ef7iv!il09I1<I;mw+5<Azd~nU=Z9M_k?|8Wbu(@cgYwaS^$?JagS3CL@}Rk7!IvX32(evd9hIIc`oR7iQWdP%8QLEm)bACe4Nc?yU34q)<_Ez=^$Kq&EIP-*kzeXE#L*f5w)2-czittyXKN-E~@P{{MNoPxv8<82`JMQ;0^9Njq6d<_8l!o|!T_ZHS{r)J=^2ha*~e;cCSYDPW6$M3@YYg?1=|5W^)lQNsxvcIF(rQm`R&c)}gh@_1I8YlB@KC~?K$aG<B>jof6?n-&K)t#6OM>&sMbDAld>xSgY>wGkWr+heABVJ5SXXhWh5iNC+^I<Y&V%?2d`f*0xgMnauzbqY}+(ac({95^`Td5xH1$v1NzSM}WVymos@@%&%ecxnuQ$DPjkty`~{{^oJsd~a=Vf^EsWJ?ECgKc}W*CGNo8<w$#sxvu(1+uTo3&|Q~PjQzWNv3H#e*Fgd$e)z2Med~E%Z?%R1;sGLbm=Vm-0MC^b>+&<_p5MDM|CujYNiL-vIp;}UN!i>eL=5=Y8E0(9_;S08SHuGyKU^ntxE+_rz_z7wP`47h)ELaG$bXl$lbOr*X8G$<GJc|q{q{C}`E%9!dT4@dEnzWU#UG>Ht}0$B$N#tLtCjn3c@IYbfpLJl7R@+BQv6eX;Ezt@;cdG&inuq4i>-2->)4|Ow5eDI$qC|Qht%8X_tqxnh?}Df1F1mq33q!GeNv=hs!i_asB@8}IvRTg9o#4`PCys3Ga$u@z0z5a`|;bg=nZSDP;*pe(o&sGW$u7Bz4UH)^g-Lw^6m8I&1RnNGQRd(uuxz{0tk$xKp_%x07wBJnheGRWQ2uC0eOY;*d3B)U)_|ohrN7Q^cD(1-v)E5_1Ft$?BKx)MO=Qty`HY(%6-Rq&wckB+G64g|MyVnDUh!~q0AdnYnanHwc57dD$vT3rRpPbK9U-8ke}$6l280D7XDrgWXPD;1J|!N5-->Z66D12ueEYc_iAM^`CrH)!ojthF3H&p9sCEsPF&aAAY;z;t=x(Wxez%7m}3~`-9_7+>xO#1^)dPay0u#KE2lNfSPvw)D87H4pt|Pzt}*A|ZT#{x{Z3;c7w*sbZso8IxyT;pCrMu=v5QrHy=tptLm)AI*q{a^s<zk7l3p>SwSu$0cb{nHnS*#JWw}txHTOL2(>`e{tp&?1Xp4y-7P6~3T>qTP{C1ZJ3fu^%UiA)S<oBz&)OXstw({zK(F>CSvU<vLZ)#s|^f7z*=IoNg*+^VJTaVZ8?_JjyT61>#_|y@ZzR<B3Dx}VaIN~7~14J;_#hT?N1gUT?S8))>FMET;5(t7I2&zV-J=&o8Zj3|@i(j1Z6MZ~1o*{D1333|809KcK!R{zVX{UqX=%$T(HlN7o;fKO<*HJu6A`{6YDoH87ayA<SZoS)KZWC>|nh<4N%1U04q!~IN<2&^~M_+pubEj(}Wpu*v6Ni+i%_7H*l+E2pd6au^cKg`t3f(C!eX%*`mF-zBS39?ix%f98W72m+&TG#317C1Rv(_3XJO5AY^3IiC+HoCzN(0EI1yuCZSX;$yrEja#kxC!qK!VDOp81|wE;z{Z?{KZ225uLd!5{CjTs1S75f?48GcCZv!~o1xfr1k;kJ{yW|Lb@wH*T=j&lUf{B*tiRJukkW?PEF0q_{}>PQ7fgmxqT}oUJ8SMpIJfd&ZWN?<-URqlhMxRiL;uBA65i<XO9%vzL7CELV~}zr6I{dY`{LGp<?JJ8jiOT*mij#qztvRzIfp>Y36R+jZW|6j#tiPkX!kAMas1S9#UWu4WG7kLz)9{VsPO#UG}o1;i|+t2gc6&zG<GJ+4l?jT`wE>9yKBX*adCny>Zi#vZ*Ijiy$6I~#>wesZQsXES$o=DKik;K2tj>+D>bSiJdo;?HC-8t*angyF}fU+uKDc2nP{-o5Lob@i*YmY?2hqUW?*Y|dF~S}*6MU#+Zbtc|jCWvMbLzpEE2Z#VY}^}t;6g;alEk9u#X*Lh7FBKjMftsA7e;W*j#^WOR01vQZqH!n|@SzC06$z*&z&OOU<c@MAZ>K@J-SZ~H&to`cJwp6~AahgmMm)SOvnaks%yOVhM#cJJMI?R8@)7al3DGU(Nuy7Mcf$@w+>kP9=G?)|@OTJ$7&QMG5ymf!3#R>&zw}npEDR*3z`!4UeV^}r|_>fE$H`F<Sf~8Kz>*5GM&$dU>lgaFoGPGfUKp;o8L?7+ZwL>8v)op@5E$Ei(+u|pFA<%_YI^G1~ysJ~&G)eQUd;EaH&EtvjCS{(lv2dwr8&{roQ()6F?O%dy(092ZS7_9mz9RGZy?f&?Sg`oAPpF}V_zoMX+<nJ_XkZEK8E=|OyUg`%fs3JmB~BQzU*(De?hcE_D3Q;Q-dlv{IL?%7*=?zDL+dyU<wOfHP%Al|Oj^fX9sh5wHG}zTEdN`r^X)Kf&QIIfq17LI+&y)jEOQ|A@8fK{o()~!+0p#275ht(lwMylV%Q~0wxGz6xVLCCi+dT1Ni`G+16xw$$^7{aZt=ur9?|FQI`)VIhO$pchAt{e8=1DZ>YIb)p&c6AlSvJxGS0ac8+Y=}ww$O*kB+hxu8<nO7SjcH++z!_HifkI&aF#nB`;|<<cOE|tcRRzlU<}K<hYmoInKuVN0ZzK%C<^8nc}s@j6=NO>!C9i^O=hIh*>+!U*-=?r)zIwr@z7CH@KF@iM&Fi$q9kZ^<6n$Dn3Qa1U;V3h{~&|+^V9$?9_a3zD~Obi7xtevd|iuz~po~O%FGl&X8#DPzxiuSdVt|YwD-H_3OkPwscm`|E^drEG+R{G8F1T2o`1tgF&K*rqokwEackRh@dUDp@}ADDJzMeQup3z8_7o|+H<t?-I?J>6y@kUjgoepgvpM3#886B@w04X=7QWEo344=HWVEF&_$k0h1sPFJ3D2!DtuAFY`=KX>g@cynKjF0r|hy=ZfQyRWr1<OdWv%#+>lbbI5J(`cJ<{6B=Wfbb^Gd}lWW&fbDHZ;`Cb>x`w>GV`F^tx8fb92MssSx)w{=JYJ;m2i&4Q6m<A4Dw$fa=l*@nl(V++FH`^4~MWHk%JLf;1u?h2zxI+u>h#iqyE=8hsOOZAeDc8=DG$%6-B-GhJtn00A50N}Y@*QrOZEq!pef5t_*7c)mJejwYYLuC?8yWU=uBp*iqqj<>5ipJnBrcPN(_Jz-r@rOB#Y8Z_odv;_+UogYAe_)?>dC6);mXEW;y$FXyC45Fb1NKUp35eMC|s+HGMHbD(XV-ohsHbnu@aJRJunC1wvo1i!&cUsp<aSnsOOSC_R*FX+YQNOey_G0rxzoO(+iUjQDgx(3^#H5PF;@Uh}jn{$9t37DPP%^Ik$d^ad>JBMq@69Q^I_jU?W)QDB;x+`7UinlfyCMXq-&X_Uw@Ph2e=1j)}v$u3InhqoOiRR3?+lQN#&9A4{1>-me^WQ&rSyHDNMkq)liNtzKk})nGd8p*4@`ZugNrfBj6w<V+@G`Zm_kee%qAE0{;bmm4pxLAS{y^+q}Qa4DWnvqZ*-K|^+_ES42#laeF7av=jX<0?nB%J$wYR-GW0l2Y0L%o5N)P#A_5$)Ugzh8I-eDIPh&?GZT$1bI@aRx5v%#4yZTzH-S=xKCfGBx+&UN}YQ&y0<b^Yj-T8+$nfC;**i0&_~*V2MaoGkO6@NF=hwbFg}*gzC;dccItG~w}O2v(`JN`K=9h9y+0)%$4<w`5d=Yvlk3HcJ?AJ-qtE3|5jn}jP4bl;f*S;7M|4cwD3DgE<Q<c{>8jUAj^QrxjM8ks?hc0{>D0E*Gt)$l?N7tMc6=J2e=TgZL2W{+k0`t;6pfS2!LhlJv>AmvoFy7r3iz2}LJ1kXFe3;LT<BqlBr;Iql0s!7`iQ%=;)GJm+Swha<LD#YH*J%nP=4}I$4BCj+e`biVW3Xo<q>U^6O<FFGCS48B};DF62<vK)TUJWWTZ_J{n{m@%`EX+;u5Q?5Cw^}p*L%7k0_vNm9C3!Pv>NE$?2Gz5SJ!Td2#I*o|#m3iknm%fzJ$O0j>RFZ(ew2iCn?3QYM;VxJQ%|7q6DLcgnL<dp){MF4znRCb*mkO2PF((+h|?cgN27VvpXrIl?T|ky2`zXu&5h`Dr|TzQV;UG-`QU{3oV!YcwC!?h+PuD`45z+LupfNM##;dpoUY>n<`w@f?L#70%wExY(?iVJU7dw!3lOlrFTNTb(si$+k<oz$vSN8;Y)bi!b_VU;4C3s&#eCcK+V(_Or|OX7M&o322^C<78(w>CF>|_ta(`Tz2``g2g1!nX*$nsqw>+Etj&xb7jjluRKiOz00&g@!_CMEK=U=w~|gO;9j-1hGSyAGKA{`6IiITUajx#uI*5)<?hUNRXrYCeR=zT?-g}8+YcjmZYbR;BD>v9-c6K(;e!(?4wvHK%DJw`g+k^;z0LNicItg@_0?R;$6o1&@4KBSmS=zGm{gdcL{h92%Ri{^!aMbOudYj90u5cM-J9pqG;c1ZC7CZ5@`%1-JIXxY_v^{d=Z8JKwf^OEjGcb-YG8(+pxHG^u~T~Mr}BvLl9n3R4M&Pb9_%gRK4+JkxFJQ&l<!1cPTMNPed`u=)lGt1<s|4q$@jRgz5$_lTRT$2M7GtvKL<CcapKwA3S%J9XX2Ra8lwjxvV99`j$j?&P{Q=!zo%8^5P9Z^-^z_ll;{(+EfNLVzyTCOu#*tZHmRtnN~Kc$eXLS-^>4Nw5$3i!=-3xpA?drGAc=LQkYvbn_g_gQQx=96`G3)#Q))-}S``&~>9kJ1!QLp-MLpl2J6#CDB*K@w$jbJ{{Q8B>y;+%_|3T{7fioKUCd)i@+#=VZV={gB)=)=8@}AV$jw5)tiYUZ(v^E+iavY#zg9Al?4vrI32R6W*17I8jWTFC@n$S>vLL819VH+5n(FbZt>onKBamQDP%IxF0)arpiSO*8RVPH~>JTyZ_48s8jDv}2;SSAjbyMVc9+ALOvCj&Cup3qycR1Sa?h1r}lWMXIUZ(f$klB|$x#9MWnBsV(tF;~pJS*?@1+$)%Rqo$onsYko}(tV|ZwsB>1T|4MMheSCsWtyGaHb<MU84RmIZ*`v;>twcQF;iLUa@RPyr4omub2&7oWs`O&<)em!8XK(~GQ6<;6Pg^uW(TwA28Afc^k=8_UfjwP&&titTb8q&Zw(VC+s0|8WutsfPpwX?jd^abX{L?6aUZ`ueymNgCMn+7Bb5p?LrD^GIDVR}{jG>nn~`Iv66W=T^1S$PHko<JM(JN5n1MF?nj;MrnjLW5`?Cr;=n-v1kCO~w0U(Hx0D5O{v5IiW?7IAfQ+u7T9Mbc+4+xGlP~wOUdVtzsM>L{u1ogITR{&!M3W5q;kf0C1odJpt;V0vA86sdG&!z<0t&t2KMk60a4^b$kq!~xYj4K&OEUb_PVzF8!S4V540dkDMJpx4|NXHHk+^FfBjw&u{j3AN(`N^Y$F{O}>U84ALI3Un0;c#4_y+J>L+-J$>L!u%wjX+iPZ@UZ5RJu9W9;RM>@dfYEVj^``k;@gq*o&^;d91l;TD8$;pTk~V^YpTPeCymO&X=1U=6>4jX(LJy!JFA;u*H?DlM{W__i{zj2lgw{vfZj^^CrDSmrF7FU+T+ZdNCLhFpjJtmM19W?@iee-E{3{#n(J9=NDsDu2&OXBt;fin{n-R>TBt~TFv$7NG=&SDM5h5n_VYcBrcv%nq2XUZGQiKLY1V)!cqyHWi9Le1_+d~PDB!x-5?(r&uv1207&Z^K<W0a3Avb%Wa|Oy6TMn<2{ASw>Rpq!xcgg#RErC<OGGXh6(ZN;zoVBA>Sbz2G4@&yOve00W9wZK6|Edtz##?+IhbI>3@wO&f@Y;SBqyb-5<u}d<eXaQp(eHME=Oo1_0i;K98pKR-y>>2AX&2<s6<yPwxfZdAOMp<02msPNF?%@Odyf<;Ri$m%MpkVq_hwvl89&!qA(H}gp2|MGC%+@zyJW8H17k>4&EpmVWt+KzP|S?05>JESW8v6yqP%iS^8m=i^a;#JI;UcJDUlyBcV6jcKt6Dtk3P$VK2Aok&eGtAREZ2+K0D*;TiyT&8oo$o9y~w+Q(y|qz??+U(k0)@bf6q30b6X9eo&iHO9RWPk%v9W#)CMV+TE_6ug%lhLA21BI!2RzR7MS{h|Xah@QU{P1A5mNyGXY9{{4oDR9*^DJg27ERWoYsnD^sJ2=9W!ZfWQvg`ym!UF^f82N{z)|b=<Lj${Vdn~VC`i>{#bzPfZZyud@aOD03bQP97<K)XAVaqGf!)W{W@SG1P;Pk=AwGU3a*m~a<k-KkLjBuzgzVd@p(VUv<L#^H|Pq($GQd8pYarc&<GjJFPE^MIs#SAMYUdUhL9;k;Z@V*|<p&_WJegOxv!3C-XY1zN<F=@&j9%hWUdUqds-UQ64N*yx6>x07U&Z?3T#^~H)8F57$T9&U!wC^KTRbN`pj_6=~{n`fXV4Ut{s{<*t68`?y@XOw1T<ikRu~~cz3JoPAmm_>EFUbPiVJt#yAETneVxq@sbaKh4SJT4A-5&ZboY_@=4*S=eqjSOkPO0Uc*F6WAj*NiE&zU{nmP!!^4mdSYT~{(qVsZ+Ywd^wRy1a_#8o|y>HfawjLu~GxI_c9yB`_ec)Fdh!%n&$2Z9t1*Yi5&&A*9FE2-LYkpG`$5bz=YKPeG^dHHZM^Z?cz?57giJ@2r7q6-oqdfrMZy8=jIzinF3x2ox(@elCk7mp1FLoHDwn=$??3p{kIhzDUSpc6~qNiXA)S$S%Jf0cy;W9%}6pi552d4|F9HiYApwViHMY&5_p2$Grgzesx7*hk%ZfIgs01t`ntrW(zw<E<_oUh=J8}CRYDWm8g-yDpOiD9YSHV#<2rx>*ml%5HcNJ`-UGg9P@QKkOGaGs2sX)6}d?*b+{~C9TwKOH;B#dT=Xe&5<drY&;NMya++*<%OOP7pAcMEwMEcXC^CJA_q#xV&M1I4I|+p~kybVFj0@8~2AB0SwwhKVyV1jqV=U4;D0;;+OA%2tiRBdP*IBzSbSGzxSCWD^mSW$~jMW5qS=fy-v>}pvRe=(IxyrBei~fBRrUe*j4iC)QKlj~1YwNb@`$_v8H4h72>>Zx8J2!4p3-qgc0lQ=J&l6~_lJuBJugQplm^v<;=57eoZ&47&ho*|eN3=bu2DGf3!`S|hBr#7Hecq)C&I)ue0LAELGn94ie8m&2kDxE1h~^LoL7nN#pg8VWXw6sEf6C(>ogJVo=qaNcjq~KdW{m({G{b6Xy)+GAh}Kr9OX+DH$-_P<S4K!(IA_qA?t3Z_d2jf^<|7<E$VdB|>gR;7PQviUq_4H47kOTEJT5Y^k)KtN;N>wlhM$o$Il|l(MM(dz`^%+GycoXFVD3z)h0Co8RK=$q_JG9jHZ>~NB%`MEYAU_U5I<rBcu5$!YI<*_uZE@@zGEH1BY82OFRYk>PKRUM=SA8%2XH#xf{mQq)Hyy#^_XpFIHGk5!vJ$Z>SB|Au1MCYZqV{2FUWxi48BI9U2gr{=SSkO0y_<iW1QJm1&Y-dxJsz0!V<-FHnlip&2>k{_dhoS3z&Z;nW7+$``oBQi9xN#oupl=xq>o6hcd1p0qUB|kRsm=Od*m(lg^y}h$p|5@dOH`s;zV`QKBXiRoO8r%t}@mbybPiOR%1yp46faR*7)A^(FFOLjn+3P6fIfbf-ZkEN4IIw1DzK4|u-RE=5J2!$F?IG}>pFq$tAbcCP%EHHz$S5%h*L_LNgAu?PmYM)J1veU)6!a6onXX_QB!n6jUd%M`xTPGEjhct(Qx_g-L=EG&;-_ZI$;x#<V@m&Y+^5(Lr!uVGg3vi3$O7vbey{Sl;4dI}%}TV@x%HA@w|q&cD6`j6yX^x(N2hQRc&Tg}gEpD}M0D$E_7fX8`7aYW2bI{r;`V4jXa^?4TV_|0zwH?;UOV}2{1rZQY09?ld+z@2Hdv>#U-aqm;@TjFXAcY%NZm?97Ay~3u9|CE+ul^&sld{!4$c(c_9G~N$fI`{TlZsUuwQh>?oiFC2VT7-9Ed3c_%@^I|EV0ZHi)tQNibv(l`K!(Qu0y#bB(UZthl2nLeE=<|{p&8x}jLLi@Z4>pK-66oT_{>n1e<tn;=<}8YMmUx?!<keUj=O1v!Tv%m?vU7H5v#S@@v876K<B`4Zp&J(55MK!YH_2{6(Z`Yg0(1DL@nXK8G$D#dMH;brpT#QlaMQA<)VV`EAaUhbVm{H)%km?;Hg~R?bN@%#_x4qlMwZmkjBA?gEEIS^j>6bs}<m|ChHvM-T+%!Q5~?8`THl-sGH)s4TrPa7PG_wFFng<TKUAu8oVlS&NGhv7(PV7;`+)V;Rd946FM?aJerW!c<Ns_h#Oj1k5I$&kcRK<=tYx6Zp2R6v%VfZyjU;-dyjSTm9C@bWW2L=RQ9;i3UnG`(;d3um+T0{%20+er6wM?kY{ru_COj4N#e~=BbD3R&ypW==@<)S!+z#Vhm==BK%Z;VjQ!O~6iDp?vsd8%t2n!?O@qgQZ-jm+FP3%~xdEv+E=r&zF@kpB)>B;U$}mEqDYt5`Lwn5-GFkuI#Mlt_uLgnBR$)tXtH|b{1KPZcX&$!xo?-LRh5y1;oiI=|sXAI?lh(_O?lF-VFEWKWcW}jeNJ_qXq(rELtRC=S_WwxX2NzjtNhpu;^6=`6kWns|vzsIob50x4QU8~Vi$Z}h8cnx|Hw8$E@PK)80|NH2NtogLp}bZAtm<=cM1<Ue#2mJE$cRHd&cJ$j@NlRP0$H6yBayyq6m16Gw_qKGRu&L>@Gm^YFCe5irmSBsA2oS*Z-hbPsdRaX^Ob6Mti$t}D_!;QA|?H5^BlU^tROll3#O$t2<9;|P24Y6Dh$KXZw)Q63GI^o43(nKVlZH?`||dDZrHtR>3G0~;iqSCelFw!dm&^VWXr$g+}(l~4mLKcp)jLaPcxrgOw%YBsJ7h}Z69dHi<$eDPGdH?ykf6Qkf0m<Peu!P1dy~w6{-CbW_q2rTtw-i?gp7?%V+P6#SJp=k6ZB=?)4LY?9^I$z7h_<zu}S4&i%Wk&U7-jn&Ov~RkvK;A7Y}T(NLmsa{d(zU^EH*OXlJ`SY4s{n%M*P+k1wWK~;+}g}&a=juc5z)-mBJ*-qtCQ2J)=jR`r}!wxggIY?<>M~{Z~G7F5lWCQ!o<3kyD^8A{)h8#HBLT^PNKy8+!MKRw1=Lw<!ujiqtF_rR~?wv`o+hUZ-p$WU~S@J~*6s`@v%N{-~nc9;*6Ql&WN(f$mYwoay{xa#Q?VtT(nKzWR{{?-ZwkK~JF(C~m=?1Dv@7D;9AhnpD-cr!v9GR^ggUKhDrzc=qr*kV^2TsEXfE1G6V6>YhCSX%BYOdiFE=0TDy(l8F<9B`<ER+$6nb`+uL^B0|S3<S_*RE*H!-g~Os(3xtN1TU1HUQ)CIMCuS4QaxL{A1Jr%>NmoaJ-wu)Igz}w_K&Dm4H2+Pt?Z;A@Rrc$OWNzG9V$!m>}}*MM@OlhgG7meUBvyvL9Vgu}4;r4ks#&F2x>pp$-s&Z408vH%fV-Hu<_%d})V!J`+&A!XG#CHfrvwUcmb<uIi;+r)#H?wBi5ei^Zo=eC+}u;6WBdE8Dn@vD@}YLlKg#@hkZjB_<yO?{Z-Q*`CmxM6a@yPCDn0j=%ij$-T=#_0zOBZlg^nNuA`h!HUi;uL(guFcGe0odE%hMi3^LBjf&|`qv!QyrhXbzwg_^=m_A~dBAX2xesCV=A--Ch9e48EB|&{#h{h(uix-yfoIqas9T>I@kac46=Gktkp`*vQa}UUX-Wo#cI=E@=IFx9j{R8XdfW4Uq%_5uX$301_`@JgVSnOhM6yv#p@VFvSf7n*+uUw(YQXtYS(&dL8r9?UW|E>pwQE5%$b|3uV3T&TGB0~nWQ>Q>@dAVBb3!MPos)@`ma!V_sGB_9bQdQVP=DmKQx`6vBY2rH17$L%ZU9L1jY`FJMm$$kx$V$%1*Xh$)Jm@)?{maiEr(H3NSYR{L>3-RT~zQ`d7w$4Bjlrp?$X?i0h(cK9ANRg^z6M!x}HnEAb+AYRMiNgE|f|joP}njSs6$t1_i%5Mo1PvUBnplm~ov(AxwV1XKnx=h3#?_x-Zrx-`hmnwaT!0O9_Otd1)!C1f4V)j%s~v-gB(~(w!aj7WVN<0k^A!wC(F+8V-~L7}B7Z+iRYs>bdR!&IZEq$SL=h`>P2Pw`{BiSrz$QZF(*?`u3245(jIl?$^(mBruN2V$<kn*a-IE@R`xXhjDu<hED9f=AGWzYXR>fw6DS9T-pE5LsGsYVc=|d^A*?Q_>D;y)Sn5dW7Q#GcjXlgy2>&UiVkAt@{{no%4R#!ldSlioE4S)T;N&Pvda^TC+Ip7XUuRbPk!`wF=`1OGA=)Lv~RUA1bq75xZ_{YZB*R2`#47V%Qr-(<v}!bAhga^m;kfYw&DhC0P0}tiV&ODiBp*$ye<9UME}<1_)4_IeO15!I080Yio3OT|G@X%q-!pp|9L;*B0!nsjM&*)6g^i1JFS9>^?*;=`d9}(xBudSz^%|{J`DTWN-cLY*EL#nSk3ATeyjT}U3kc!dg6ytUX+$DTz&x`BuK@Dh}tHA#9kuo#|vWjAK;|VODpee#Rr<0j-36iB<Wy@++iia5{JMvg(dd-Eq&=Y%XFXMvhg4*nw89#6iedvpwb%Z&nb_1s4bpYBKf2uOp50q1V!27T2gw|F$5U|aKFYDH{?kqui`0Be&gBXpX_ATf8yG(!tN706}vguq%Rlhe>@Ffl5RAqie;Qd97sB;L2Dh#1KYiWliaqZ!jG;v0I1B{-vLlpTnpuc@o%hc;|x;Ge$opDWq$HQSk0g(ffN{#&5)>+02B1^M8|bxVo8Gz@5hK;O=x2j%y^>Fss{<|U_*73<Cma)2xW8bh;#+x)43u>DQ=0;Oy0vknS`o^ll+&K_nTN5xla&{NOYv7>boJ28;H==&G`4&fc^JPvLl<F#?qBvOaed4L@LpGRpwR>SY&d}qbTwZ$rA{ULw(x&l09TvmB_#2vWss};5`ou{u~fbTuz0y36Z2MH#YJNdYP!jNA9&Ui?H@T+@s(Qv@#ihQfs|;Ecn-sp*A$=X%CJ=<jpu3BB~<x^cW+mhbM`=TO32*70?D9#~=8T8?Mz<sD)hwJuYrz0CE<4Xzt-tQ?WR~dWKO}doTM|NtkZ)I7;{niO`Fv{&v-z9^EBB=-2`_k@jn9R!@A0hw=7K9tz&be&QTe>`O)uNyRX`iYAvRFfpI4T%JLOKkcbvTJ*l<@w1{uu`qpHdy?tr=#wY78pRypp?N}t(4~lY;Gm6*D_cq^YKRf$CzSOV`h0Aej8ewYr>=aIYUOKCzt!=N99%7#Z&_0<cRl@aT2LA6)kXaR;ez#(<YfU;*g!J~TyH+ruwCm4!XpKB7>#d4V`^ngvmnd$q}P_~N-C}4!m4;fQoqgo#(PZ=Fs-Tv=yv(`rLv03zz-Dvtk+R6sl^AY2d2wc0s-z;GHm{iox7OHkuWUy#E_t#6a2l}8z3770UK4+0CvT3nK@le9qUim#BOTeNg9ICo2wPdtBZMw<qH09J&GaIT(lB{RoYj=7YKYV)D2a0#O~j!#5i}@X6;A+f!lu+1W!|zmV&_lM$3MXLSwsxU6y4DpI+*bhYnum4P}g?rrK|CVOiHO=Ya=0Cs>&)Nlkg-qLhr&_l}n<g?#x{J{JfiV~A?y9LlbJ^C$5>UEwbrYvkzoVt&3dUB1_gp=x8sci}1oSfDA86|2=TAZZ_(?%ONAIEnw}Wg!BelgEH3H<D&t-nU-GPO#%2GOo6tI+c;78N6OyUHv~%@sER;f`mT>-p~R^kza4zPY>PS-wHjlR}schk8usxrmghxQws?A2%ljqW5|eZEYolZxHtXjHIs{DR)%3rpLx|`We9tDWlc-NRKFg?lMrCNAmFk!O8wZ;W?)9Ht<yrK8K774dA+tE29Yq*s^Zr<o(-c^$$EpXkpWzKSLxAym0w(IxhJ$Nl^S+<ddw7X{>^>#L+YUf9g&Z<r<lHK{I+Rdv^Ou+nh0__nI;T`>^KK9R3C#GAt&P10AKh?5n4>#sc22iXiT#kzYHpY%I4^5U<p<uWD2cWqfenM*H74Z`>#}0?|OHUZzKdNfWL$vs#{MArExH>j6FMWUPQWh0_S(!Qnd;Wb3ocamu@l+25qA3*(yB_*W-~&y^XQhb?Mr_wl4~7M%!SeIcI#k-kg3;v@?FZrU6lJ>Byh#(9v5-gcw>A7Y`ywu`MXXqd)DSrHuRelG7Sh=M2bP2K&@bGe7}qwZ+OwbH!W-L}kx7C#`5UZF-eCC4n9qXxgLNN&xB{=;`=%?-1&=>zY*T(D4qtBs?L!ADCMy_ty`^^QHXk*09Ld_7=Lovr^LNQ?6qc5Ce-ZN#w-&{_nr(`d3~@vl#u)_hmlb27HfN33(A1CjmaX!%{HV{6p!1qRgq*7ajH!we`k&+u`y2@)jbXrjI@!6I^z_(jsr&u&6-Yi5A0KWb~XSreZ6>`rN7C2K4?d`7_GYB1f!5@ZA4UR7BC~JB~G#Tqd_Va?{Wuu7I4lgb`8SyvKXXZwYW3S!H+9HL>t$F8`eVG@a|^!VqG?7akWeQ_$0I$TEooMC?d48KiIjx#$hj?QLmIhal;I1W8Td;V+hqMCbf`-eNz&;X2v|Ve27$1sLO?KW;|PqEldWi(jMF5@XgPpqkeUB~`*n76K&C94r{S9EYyH>vC>49i53j)LYk*qQ%+g5>V}-ED9o9DFn4@qNWIb3;+`UI@Grqars;<;bLDUuWX^6$t_KZix|*p^NI>5S5xk{U+|T%d)pCAJg=mA*Nar7A@0&Vkh$ztFxmZ<ZVrIe*-jYY!i&k>Gk?d(n9z};S!RBn<_<nLgZuT$&D*^Q<xvKWW*1~AmJb)kFBx6yF_ci;nsw6G47?CSOxn<Pv$t=Gx6E@wm0k2iXThqk%ml6D4E#j|fjxJ2?V-g5Szsrp$lJ{jS3r3_{u1EcN}8*H07lWqHOwa>*WfK)W4|Aq%nY9B^;^w3G9Ka-&M{jdG+9^7@<vlW%$i%caM8bpBLmXr>E8FQ2dp0$)2g{&yJ{fa0Zcgpl{zgH-@`NOeAIIK<1_Wa<O)mLa@u?~%w!f!<*yW=%v;mDYhh^F@k+Z}jHkRHP8d&NHF-LRMafVFOJ>I46*QQ#hG8ujW~$f9JfaHx<;cHKix*(ZM$8c{UJ<Yv3q9y?>Jvz#^jAoTUu+-%z<Xawh$pbUMMc1Af&Geqg>iI|d9nueX<SDV7Sp2e<!q)bqer<0DVW7<69j~Rt-FR2St<0#OYjC~RdFr>%boMd76`w?;|(;!C`o36|D|Hh8$pmH>%kzMrHOapNN_J2!jE<_iQ3Uh2a1{i-Oq(4WH^pHcJvVnv2fJ*bmODcajMw9{tohnus?7U9Sz&uqFA=hueMgk*&(Cy3$!nfw@|k>f*80@gUe`|o1R#B<$hO7DvI{GY@8MV=SzOcW!BypQ3*nJBXUs##wQo|pTON}YzQvmafZYDGBqr;vWe4B*etFi&%+#6=am+Z^cGbR6zTvoSV3}TKb^hkb6DX5O82*{FTZJeGd<`PNq8!pTLLA#ABCqCHgj9H5aMoX600?r|7AHhpwwN#^hLm%yq$h*rC5_u&0?S3`+OM&kCZSm40q8zStzI*VHLX(Ea618{ItE@T>!$5+(iPDS+T(eNBx-%?Ul|sLk>2v?s{C`$B6LoKZ=WOoFM_xvQO3beWGUV5G8el8*Mm9Hd}4Gvf<qHy<EiTdHDn;hJ_3T=fp~lc2HUxFPDVVJd+&u3s!DB1uBrc+Py!i7wqW-ghfbj1YVGga@6=%jDTq?1Zl)%$h*dC<!t0B_M2BvA%37EUZH<heE-kZ+<AWF=WaC87^Bg$lAxTKZYRaA5Qs9{N00&@Lo@zZY+5mO@q2+YWAPh@x<7kbbgh~?jijLyeUzI*Y^PM(5giNZbO}4QC25hWk?Wa28yFQ`Cirbe(R;c6j}72}5_-vVH*r5ErrcR8hL}qs&M1buxZ$DNu<}>GZ=ricpz1W52-t{Rhgkq>0bc6p*if8p1nq4SnHfn%<aj6XCEYNk#OSy}S5Yv8%Un5na&g<g;)xya6~%ww=;*U*A0t8bc($Kx4~#S}68bd4V9{%Z<(L6PhD^K#*hu5yi;8tN46mdUE3?@>)opGjnCOZCv*P(3j1Zv-aFeZX?NQ=Ny-yqD@I>VnzlO&U_Gt$|2z#35a=;<A39UV>(>a`d@x7yY*9%r83_n2-lOx4K0K>e2eO9XZy$k3WLj{u^G9GS`-$sx3f`)nC@)D~GT9S1qIHj?w{(}3FkKm$H50NGnkt`-hEMsnYZj9h4p!B1Nylv`z$_kc{8Av<v<P)!u_(d7s9+I|9UeQj2>!p}fyK9c*p%#uY8ZN*e;AW}&l9#at1VzHvYZG6j8Z*x#eeP)^B(6Ud(V`}1TkPu!Qc3gj2sA<<y6iV7Ce7Z%;-&hDU}1XpqrF}5F@Oe&XOnm`JhvNk9^`EeaDQC{gSnLT(22d5(7{x_?#j)(lUmmjHpD*{3JZnkG8EadSp(yLzTjqhDLCBWD7#3r-bx)ZsDV#6CiJ?%Fp6CY?#J%o=U94~lne*0(rZ|yBo%%F{Opjb*Vzx0Be|n~d-miC<DdIv$~fh4JzTBY5kpp)(c#%nA*42yd$uxVb$<YLY~J?mXY?soj@Ja<3%)FB2RSI_VDxHbvUYbI3H-4ccYlGueU2t(q3hnCY|0jPt%i6Lx455Ak|?}#O?0%hJKst&ll$?3e|N1h<J^5;NdFOuaz_-@n)MJlNoge|5HODwVjY4{8wq&Mw;>Mr-E>Bb6@M^6JtwCltf4|Ih<~ep1GD_YR<VtrujT3+#_dE!nw@{=zc$rnfvgun1MEpC?XhBVR(#;tF%Zr#K{(INS-9W<FyDxDtdc(gS+`!G=y2y2ivz^=qV?s6q(g+V|DA<_4}X1ygnt#f`BtZnMGe!04Zt4dubV_*u4fLdD^@hSMx`z&sf4MmOXhQ5iSp3uap-=^+|sw{o$S6e1>Wy#ZTtrVYb(4I2m@V220?g=EED2ura+G1me=AT5Yv|qfYH(z28vLpF6}ll7Y#QUfVx>p#M1{^9BXXFke76i<0^|pykg`j&&)Z7p3L3t+?yBKWwtCuJvx07mgz~AFM2Gp%W~YVO&+LuMAU{XN(b-=JQdN-uwbdk9XzEbED`$Gd`Nl{(Rgk`eQuUCnANqOYu_WWQ?4`Yb>Evwg@HIS8<s56WZaSTnF8A)A?I*~5ZR8ZEC?a8b1C4{x<W1`sn)OZ8BWusJg$2rkcHqnx{%(ViZivjY(Z96E4_8O`=W$$oxsQ_c!af~<5GC6BM?D3odU9J449bNAmBs%^&B1xKg!RoE2HE6DVfHLJ1-<4t`bz5oW^BV@rX0$z;##pp*QuZ6p(>v4kNGL=Sc|hXB?>OgDb3D!3D=o*=2pSo`Gn}+?Gg}6N%!6>W`_A%e$5IO^xnQvJb<6NBTl){)8w#g1fnqZs<?iif7oRj*R$|P+9yj57BR7R8n*+n9NH{9!tpo9UcnSDf8JPgb?sBAa@Z|BOVr{D?1FxkE^APU`U1$3>*xU>BWbEFR*Z?w7*@Qb_$O@`>9+)`(z4n2;$Q)O7?XsljRYA5q+}$k04a(RRpzb7C^>31WK(_6=O%z_X41U)IE%VDgA05(b9q~LJ-GXl#L@JR<KH9R9_j1wTWbq@-ScFVoWNTn$KF8Z7xL{Po*pD0e8em7r<ML)HrAn@-vE1Zlnm&9VLq*lq`sAjPVkIQ?wDc#H$E0l27GeCSUek<ku9zI8dz~XawlhzSu*k{P?2GZ<=XMB!TiOeD`*3wgF7-&QOJUI%K4zMkcHV6vH8!1B*hn6u7c16@|X%02z`B1Jo<preqk+0cGK1>Jg;ES|ZO5*(<D_zk0iWIHf+e5!nKvJURhBO4L!CpML!og{@8jYD*xlHn68d{H1Q&U_YchO-{A!P`?I{PXD9g{OL+mR0ZtI)GwLGKo2OC;(g6>QRqSquYl+OPL<FsAyQNfR?~)K!`fn3?!g?VkG7xWO2s5uQ3MPM;lRiACi!e8RY8sG;fAi*AYB?^X&QP+T1Dp(v?p2YjH2>bUSh=w477#bg<1GpLy_h6#}D|5r)A3kd-0Bw?+VTt!eb1F67-`Dt1=FNAdg|_ByCfF&af6!Xz^hm_=~4^{0p%DxNyRAJpg|}N<bZwaDHoW&xax4D0rHGUFLVyT{%Wvw#=hjT&1{k8v)y5zVP$CCh@!O?f-P}T*Z(5^ZjA^Jh38VaI(fO7#|_D2+7YlkY$ovA7P=2Z?^|62qjwgVE#p&h-XA}N&AXDknZ52dF{&6aoHrE10F>9UCA4y^bS)J_<fF*z0R99da*#`Ww4k^e!FBm4u#0U6e<^+@AkCa4SQZ}yTh)Pe^?p{_XC^BXg>#}5eb<iPzT{e8KQi_@y+inMEDOte<Kf0s?+1FXn-qVIf-?Uh~17}1!H4HUK~@21?jYhfgJW>AbnK63bh14(n!Jz<SL9(mn6#278;{|xHk8ksfZti*=EO=6a<S)3o1ZWNU)O9oM2poLDQ?@?}VP-IYr<gf}$d!XhjLZXw9eH$_FIQz|IMYCWl|NO5%pSYHnXpI_J2V_?S{h4g^q8LkTe63Oa+c6cT1w83wYX>JR~FI>HDDd%FWYCh%Y^14iKK&9UjuRp8&E1KZm1P5=#AR<RiX%9P|9zT}#)0&N~?148{MC~Q3ky3&QuW3=-_o7Yj@VA7H^zu+>uDl-Qn2GbH$i)B)T(%N9Zfe7ei-Z5l9f=V^}kcZDKNmHB$iCra^Agy=+QIcX!$Jm&3AZ1NXilx!&qd;lIFVZo|f;QP@ImQ%>o8U`0ibUB=Yna2PR$~pYs0nWIF3yozP{|@P{y(*UhW+g{3#d3)>#xyp?;bu*@b#b%X-dmu<@PT0e(6ft(tQoz;n0IxAmBu5e8<}0A6YA-aiGMS!?l#j4zr%^-IAS5k^0h9b4RT>ds(QNQxh$t-)t;^^!)J5Nk&#)?Cx--0aZ&S)I*vORD)KE_#BHIBvcwSTZ+IRXcdKRkk-Oc0^YndGI@it6G5Ep(pvudCC$2OtJ`4H<N%fmp;yZ=B)<>On+3p100d1L$fW7-c5~d#mQl(2pafad+eHaGYLQ_Q#?74(=Sc!z8DTtq>CRFUCM@slDd|%$u`-@7Y0BW5ij$sYf$B(EcL*f}bLnAN?lf}pNp|u<132-3z>i?4JTHIC8J$clIfYDSxcqcfGNt|k6|;x?oiMI$2eK!$?!IN{>e$v4EoQDRQmqq5U4I?+L|_2?S9HFvG~Gc?wmweEnYD%Akgs&5al}5k9<}Qs9ax?I*o)|~q$fgusI{=W8v`8jg>h7RqP6;{7c54wf|N>EJiY~~_;aDSBV}Xx4d+N>Tx)u==^MoMkZc>qUOI=)MS5ct<}+E=QyV$U=9Tqx9GjZDNV%vloK!s1m)JUL7+daY7COS-ORXYMR__AX>M-plH~wRt;5gPPO0N17DYGPribEQ%BVKvy;#tKER>CyJeAC|I9JT|;DQq36ah;8iJszlr`DC2ALGRIeDR%cf8pYgG$Sk})sTMH!8C0`}igb!SRmq)G$l8-tl|(!fiEuNAMdrX!dX(I!2?3`WRE<9;2N-I{C7mYhV&%7Dka1Q|mVi|&8+2KlGG}zHvWvXj!{c*0^2HybmIF{`gawva2UH-(*Y)l2=M%&d5m)?v4LU05gh`wI$pxGzHoz#B7y?9icmEa$nY*ntK%qgNqAr*cbN4^R8_WeCLz;<sovK>4JJ$xN=-E>4-<ebynZCa%2HdTj?Ra#X=XIw+7lc|{U(ts&(FVqH7K6-P^_&}7QRXyVnw_!2h%Kh{|6nz>*h7%K^x-14bHDQ@&D>&>r6OQeX>&aGUYQks_<yxh5B%K8E8u&tw-OYDt5B1|cUACA>wYsB^jF1z@msS7V1WT~$q@6>U@dbsL&HP5ZR;E<X+gWN_4`<?1x~>b400{a6@@NEsz%LsH|{!K+)adxTtX}$k|b7BFu1tJBO2*{R(%|hAb~-G+{Y<^&Bj`Kx)LMs8rPtX+{F4^OAzYw#X5=d;a|?RH&8a-nDLeFa)VeVe*tfYs>`(ibR{vAKcFR9k5PE*_MI>Z1_|L!pW|tS0MDJ0kvgzD8(rB^pKf2%EgC}$0Ur)|a^SL{Vs2N@Q0iSdaDnwgedu~q5nJWCl00iNN(BgvjZZvz0qjb=B;uB>xHeuJa{|Bs?C9YBhYS~cGl#Po=<Fd@DvCR_C;No(3-uh0$rlyPxnuj6Jv_0ow)vO=wl20hPVn7=2QSm`$EO%WBbqRt9|7(ts&7kLy5_S`Qiqne`e)EOUZ8C9kI8k!T>b-Qfot&=(_PyBJxa)t907r}k^1a<g;WLz3dX>_J;+3=uKBm98RDGys`8aSO!kP0ENF8t@hkY(_Kgb9OuHZHd;Rt&?haGZ!~B9Xxc20PXeeDb3s3}(?&S0w=KwJ$25nTb=)t>yJLI~h0VB`CJGvofijOO|DnGO<yhNRKE0;*>;&#qs(3Hi8Di)M`Kw}^}h#n<|277q!=){}<oU;$~1Bdi6ktY7$iKC`fXD?Fp2;rEna<D^zV*4F2(5gnhPyAl1D{6wQB?Z#umnDZ|>`vo5_OuEWF`GGp`$gd0(yvZsiEtNTmZqg(^Uj4;tI*gnzUo*#Tx1NSm@?=ye?DzP*J!tso|QahhW<^#4xz5s4+l|ZgKPItd}|J~vDKro^;n%9TO_%(+6-q5nE@`(yuVD@TDxJu@jxQehEp3n@R3i04kYMIbS|D9yUx@(Q2#~<r)nz6jdBsaK(ye;9GJF2?6d_6KM0VJ^7^+Xt?@zTpfl~W+S((LyE2PLZyuiC8DNT#b1KZkl-qD(DD!?9-z9;g%>YiS^Xr~@H2PHAM=A-cDC#lS%0j)pSL1F_GW2^UVrZRlga;lf?2W+)0gxd$m<@Sp02ExNcqcBr2HVzb?qr39s>~QS`LB5lAj2B}Xi5LzNyu{OW*_?EG|&np;xN$wl7dSnP0-GXTy7rs4-uO@FY?S=-%^W{{(!^BXFHor^K7AcScrp^=Y}SgRBYr4)`Jc*21!P=z;*xq;4M75LmY6amW{cr4Z}s`rPeKzz_5IzZ;?`Oj`mI_bMfm8`5*ZjkU$BY(pAb^0o<Jis+m?2-{Ie0?c%+P)F?hm<=sI&Hq{KHS0@5>IHYaPsz&J~H9rpk7dZH|-ObDHCBgOqoWr1@PFQ-q8=%-U*(edjEaj=0j=V|yc0T@W9j6!(@Lx2SGmakyO2VQS7un0H+3*aH0R;V_ZGl(O)HV++anPGdQkVa4D-e9kc4t81WB=+d@=#`ah64e{NS_6p3>s>amX`u;#?LqSPrK7N?u*Bq`>I<QUb|QR^~?Ke8D(PVHrE;kY}(X#S?dhIqypoBkDedsE-0EWhX-Y8>h;pZGBK-4#(&MG`=O5XN(RO8<3)12L`()nhtO>|i*0EQZJ50%)k=tl{yLY^ymacUH>yG>=#SzvBikbSqxJPfG^|ntF=LWWt1}rz=NqZLsa^Di{++Tj`cL*E-JF6jePRQeEiN@<+MuqoO(XZYZPz`sDxX_UHqk0Z%tT5Oskf$XfcC@2X`#liaU0$b5u4-(TBF+q3W3E06LB;0AB3vfy`PK-AnRP}1K96ixb7+_KITK~z!H|utKw>x9H#V_oApsuhlNFD8rIZ=<i2nQ$>^7Nn2(ha_1rY=GJs#B@3HX>XgB;QstO|?9=nG$I(D30!I*mrW@2G)XGXU4ZLLp`=ELF|4|Tgr>GQ$i-JAUycT(Dy>Q`&X;s+9=U&6ia11DCW>T|55GpAF2qlu%D&)R=4>`0cRj%lBaapOXJjAU>uEf!?S^g!<kmQQqr9kb%tPtFiV<qd;y+&i>6<qmDnBXegt!W$4}e)tAhb6r9y>6Z(?h3~Q_6=?QNGo3ShHgHnhzRC<GRf1~sA@7Fpx-8sF5%l69^)U^S&=B6G@?B~jy|6YZU=kH<3hwRRSvQh{1LS~~*Lcy@Gv{KN4*<1IgxU)j1Zv}_nWhfa&}~e$oFuT!o8D-5J<I&j&g?b&pl!viD%E#wu@-#5IuhOfKR5W+txB9Xbj_<Z<^mJMtSvhZ>!N5b@+~m{5UN=wl-qnz*6{E2Ry|ZOZS_~m;Q9sT5LLWsoerTfX_oyp7Yq0M79&~REa<0i4B`Oj``{Cp#Z;;bWii<Mf`Jo~(*=@?U5mX0X&!wF|GZ%{y43pFAFPH~!bH1Uuvm&dt1r?p7nWVELPj^6eOZ~*?`K;aRLxw>r7UGWvoRn@z$6sX<@`kw8$lKzK^wc4RN$g&((=nY%HO5s0;%CG1uwC2ALikDaqSKg!3j7PM4)Oo$tY&h$y<t$AG$=1P+=f>UZVJl3;-mrGNyhW7!tn7h2&E{Pqj<KEysL0E^P51(dEp;$nkQ{F5dbb>~jIFBSDaX)Ff~nk<fgODTYyS{0Ugq;&Z9_UC9W1No09SJh{`LcZPXirN(VE%?sExnJ_*Vg_l+n0P<mo9EdtjFxVhmUtu;46)<#;4E=6+-9gFqf#d)U+#}fDqwJ$4yOmBMk=FuT_eQ7P1&aCtf+kYYXL`Qvq|)!;CX7>t25j1;#D@h*oE6c|7&c9C2LIWrO>N1@@ci<`qSe+pF&WK6WeakxM^|SQ2cse{>&#-56POWV_6U&D@0dn-w=jYTx?41!P}$j$&WK<fT~20fo|+SSd*f6Bot!OeWE0uxJer;b2U-6UM7Cxa25Jyg_;p(J(JFqm*I*E$b)p7g;0Maa&oX!<0#uXFX7`q{(IeL}u?=Oy>{y&vZX4kcJIP@u?s&)OI@l!FPuWjf#o#{RYC}|-H^k<yq4|QGLuo62EO|OuA*#`Cu1o3G4DH@H!4H4hx~fTZ^|}M{boMd0{zYEtpVhAHK5lhI`GuY(fgef(MlkLNpUN6SN?>9LQ|ia-Ti*?yho4@o>giy|kzb@9v&i{x&ZVlerZFN^mlYXZTZs+t{T?;g2I_En2dFj(ymik`-pVg}_?vo3@w=tVh4|xLlbhlsjtS=pbHH%B4ls^^W?vdxCCiQQ6yGyA?SMPd@(1_DKB_lXNVLC+4dr7RHx2xvAbL$pIiMP<i93`9*fXK1WcJX)5KQ=Hte7(g?eM73F<3&v&h)Vk3{1}?<3Vu^x83BAlqP_P_^>XdCWrz$%{KArVUU^M82bLkN%8Q`G|~nH-Phy@rP{a-_pZWU7jayE107tD>WfLX>U*{N3d9c%r&v@@Bn!ek_Lb&>y+9&KUaFIppyl;ynVB79zo*5EzXB_wtlt*}Y2c$Xq1_fCFa;3H%uGj1c5N>6wz-}aTnAELy&$}JehUCQKGA=H2LqeH&HJGShxa8WONR;Aq792LSDW?NwmB;o=nlg%G_i-_*2kMpx<nVJ_Jj-PU-D;qj~TbjGE}Z#imu&VDMh33#ahIr@52nUmdD)f*4&wecF_4R(`nSoW#jS*+%C$&o&rMg*PhJ`wv0{ga2?%6PsTK_3C=0+0WJH<YX?r5da_E}NY1-Bs+gP4m60H*|7w{*Zh!E@$}xkV-g*#)A?L@V$YV$gNfU`gu+uTnIRFi|gpZ5_UNU_fJv&Clg5Rr9j#y}oH?!h#(~@*dz||0_{#G2+cirWwvlgKrbi94V3GJ|K**F(O5yUq@BdwY)K?&bUN_QxM$f=6V8l0-9D4T03tkr{2P*aO=4Z_W9X5U+ceNI$@@K2A~85a>BB*FQISQ69n)Y3(Z$q(Lci10<TU8E2W32C|C<R&P_)%WvHQ|&o4Uz=I-V5<~LdhHodRPA_iq8Uzi>UI^~9jfrKMA}l^(L$T%DUD7bRAjr@>5qP93^jXo)a{{DZ%sXVqE^V(NW%v2f+-XMisUSH@p61LUnVA#UU23iN%lBMUE#FAh_4&7BzWeuCe|W`4R3`_F-f4${T~|^g(5h`Iz`yS7c4tok}ijJE~0GAbydnD3r{LnDoNXtn3zX?Kv;ocfQ)Zl+p*+RR0;*ZnV({&Z(OHkfF!WZb5nf!RWqiDHP{zqTkvujPz4+W#RU?6@Mbr>I`9{MM8efr+7NdMQsDlnYt$d{;FC(?R6CvhJ$KozK(u0}Cs0YPyS`>sUT_^WCfQEuPAXlcv?uu4+=<f7be!Q6cY;K#P_&_;Zg?E!JXy33f(*-NDfZ!soNl-BA?P5dCPZiR@N%|?KNfga#k1WB=_q$bQ1+l4U=07x7Ex!Y9Tr^7?jR*bvJMLne$`cA@f)*v^~}R`p=L*;C`AKWe*)>E6d#jMWbv=(;Kp<i!$R<uV)ab+v`EWPE4a8Uk-f>}flm~qiYx2_8~Z3AsC-%&u&-LG4B2X4oi=STE%Q9VI3>#X$I2LmXZNwS{Pf!qpkR-S7`a(N8ncv3GbLq_oB^Y`5WVTGh~U3Taem{<tL-%TZ!L_irgvErk&?NgEsgh5@Wz?KTsQb`hCYV+(4pIagGG8^zMkBqW4=OvNxtVFU})!XH`p}7r6U}xY7RYk&MU}OA~a~&(|K|0(s?yhj-=ZOZf*}aA~<Yhgz_Fz6DG&0dBERwq*LdEdLkd`!kS`W)1kw8?l--dirA#MCKOK*81<Q_y3@8{>eAc(Db~6BT8yXY-8no!tSVy0{@U3=7=pd#4>R?YJDq3Oj|IBy;Ip8Y1GU9n1Wo&9u|#4Syf3a~xnW@4Tda8}J5!{WtC2lmSTgG(r^Ku#$Op3z)+^TffJt+XuI)wk<;j4>r~OtL^yz<k`W)W`m~T;#;jP1d3Y4dS_zpl7CTuz?D0BO^&rX^UDl6u{z>)$Qo3?l;EL1)qb<v&XUGlB}IMEYlF6kej25cY4p)T2(`xPri=S<uOulRxOoM6qTQ}=^4gcO{GBxG7wS{|b!ZytCBo*WzsDJbWIN%co&6cc$O`>}*WE`|QWlH)bn8o)STKN~to*)k4IkEL2igG|Fs9611RxbgqS^2s1;JlF4uq>KpbVa#Dl>AeXfA4zf!yGa5-eQ3TlhE9wU?pwK41YUUQJj8IX8DCkKN1T`N|9Xy&fX5WyKS)M?z+bc)#nipPUs!Z@(4Pbl83O4LO5;Pxp{M|3x<xtv89Z|HJ$l7{VB5RR8JQekd)`H6vUmI|7g!_tG<uuJqH|+c^H%u!{g^*GQ5~oZ_37qz;tnp#BCDE(z*VD?ossynnyW#z76aH=j^q_lVs+FKq@w$R+Loa5gS#kU#@lasyH~vugRNROD(80#Ip(v8t%r_{YvQy!a1-H}M&-!a2RGr*0G)QNVp#twyLfn0kZ-MUMAUg@6j(BFz2F2gvl&TXjh+_=jL@_VdH^y~+=m<kBS&!%p^c97wX2Zn3Ua<Bb@#+*^wu%N9UzpP7HprSwylC3zaJ#CL9b-Dc^h}<&1~#fk3nH7R%eFP#EZgIs1wUH{<dYBLKp|qyv+|PYZi}k%(<~zz#I28^{eLSR{2!(wqfG{svFtZ;K8qQvvY(F=F48)MGk8P<ziX`Eo)33vaqV>kSgi&jglYxM#&(|n1P&Gn=NBCOQ>ZTcB*-+Rrc}zc2l4>yKpDdD!DmwH~wVqu7b839VI0taO9Z{=%z}^L`St3hS??Y6WWs*TA05H-PTWy<Uh_0SC?Kbn-6aCR5~u;2Mw~UkWn!zStRp;)j&y9f$pS!;cr)?lV*U8&qQBZl?-wSXH|Ob#p1|T#qUaupyQX$;b@1UN3Lf}k@(E!v+;T3H;?DGbDTDQd4`H9Ik%E(%ciyj)YdqT46dmrCUSfI1WEKzS>x!wVvIEW#s4w@);35Da92*Yn0N>6#W0LAfs$FDm3zuWFEkU&9L8z95v9-1As*Q)8m#rP_jjevfG}?2^IX)>vwm8*?@nmPro}s4Glx<5FFEGEhWD=aeUf(-Y&vKwuOqw$M2MK3XOga2B(Bi~<kZ!H$@Vo_>S@eRC%}iSt%d&@OvcwHB83QE)SLGmDAab&ImC6_ilvL)99*-|pofSBoIiZ~r(~R2@yEd&77`w_r+>ntq8s$t)dx3_rflz0)T<DGjtJ%mB*mQFwg{}r)pJ8<b~Z6xfiM3hJ39D3rmBUJoUC%^R~MFDMK27PUHJD5VOH&)Dw{*I7S39rpAdkkw9#k;R*xm=+he`8sT{hABO^gR#}E?%86mrUiqym>C|X1xd~E`C%$&E8SYQ%B&nB(b6sBsUP%x3(l!3dx;*MfQv7FMx>wHLLWUzDO7cdfMRDu7sz>m;ifejG{fuR)FExw+tF|T%D>1D|1D_B$S$|xugzA;1Yw*wQ;zveURwt<p9^(Y&0NsSY%pefm5U%F*+0P`Io_C_M#dU&7-&{rk{WjU0HG%Qi7s9dr=ITX`ldXHB~Z%;%iE}$3&)-NadtsdGDKD>f{?L^Jnt2BI{fe^qrX=uY$LdD^MX727~@hAaAEwJ^qY?l1~bc!+L5{Fmvk(wX2#GvSV(&tL*BS*O^?N~H|v8ph#oxM8W*$OfCE7Zxh?XRb&xJj#yeiDMp2|!D<p%$0T_*!~Bt2nMqk*+JML&(jZmXk-Q1AIyM)*E)LDO@hpOU+sl(wV16+WLv1>nI7Dm5m^Y5FAB&USyqDb1YP7uiq_t*Z{Aw30(%(&C1n>?t&5D=VA!lc>+^^$p~1e&!RdhEvV>QOYjY2UH;m8FASu92>>A!CHJT4SF5H|&MIXF6WE`KsW@|vD^<#C`|4xj8T9Hz!?3Hj$>k{R?LlsV$QubbIUgb_DYaDSALE^ZkB|Hm!DP&Q+rWBnhW{>|ht7AAMW$Kxo+$WfUOg?N9@hH)jWNBt7klO*P*8vee5}oERVCb?W;lNR7F(*VK6gIzpTC}S)xeP`WVvYa*4%sRe+}j|CGqxz0n1nWz5-ZTn++shk8iHlR}#SIoQ!PTkv+cI)Cc-m&@gipZgiGD)U0l+IdG%8)Sox=H7KjMWjmQ;pO+dQ6y-MfB=wmtE9a79LFue((~<JS2tVB~;S?9QebZ;Y0!H~qpNmH;K+dgQ8WvZw2ctdK*eel-ysYRnArA@a8L8k;Wq1IBvx%~$=0uBSsWSljiGmmg3|Z}Qss1yywb9)UL*v9~A|vqwZp84;ykqhfx`vows7XmBz1J>xZ&{H5B{E1Qx(&SD02ynJXUZuQ>OBp6DQ_7)(;^IGnRFNP6VfWUhGr%!Sg3ABmo6|f=#`{BhulF%@fP&k##Ws%)XB_MO-JOdp$ZSz6Fsd+>UFzhJ=i_N*o!3>lT_WolkgosXg5T`qb4+DMRYOC)HM(lZhU0#ldDFW->5p;I(?-?*>Od*H|9?-VhAwBsAHS2-F*rdHsS@0%J&mhpr^~Rl2YBtz<JS2`gPtTJKdFc&A48et(#S978@MY<K-)CxioWj@5no<vT$l*EuM-x2-2ufmWYmOlmN1CB#39ktv;Z#r330q1c;hbTD#;}`Xvu553CUL=b^OsnqM<mx!y@FfEBIvlvHr%qsM)42SKU<ZM!$#O&UY~?Gl^<{4FC}-LQg2R%2hl`Yg2<q7afnE@U&}JN8AT*=R7IGg$vDd9ATmc*gL1@^I)1lf{RdMNo(gUuKzNQs)q}fjN?Efzu1jmJeKs_sEqTSpkteB%j|E^+#pl@odIb4N(CFkc#d$`u1opFgGTYDsPG-k;D{B()exq6+^IRa*9fTggCa8Y)7l#l8tJzs0v2JcB5&goT_+K`-(0=+%WIq4k-tZbL=H(v#xmKb!0n9KHmSQ<Xq7nhmSMp;U~zaTCkK2Ia&S_eme5XUSJx^L-wf2Ys2pi4jD}~*nlq~dlgH%c6?mo5)Ff!3~a}Y=tI!bMD@@qIfN-oW3@+~4ZH>Mz0oXKH_O<8%0C4$g5MMaEzTIDSzcif>Mx3kb~wzUR6VKms=nrFVirx|2n5!tK2`*%g=JX)9TFXgL(C-SxK@P7ht1k8(L-;{{~)W(KQL~-w+Def5poU`VdPPUi$Aq<nikH$Z^~%_X-G6Ya3m_R*UDz%S5u2v%RpIRjOvb2SrjCa0(8k#u*W|4N<oF9|De}?nZ%Y;aHxZHRDzZ@CIH_SDpSGy70=igQW#g>K52QZgr9VvPSwo5C*)Q4{G8mX1MW-za~FoQ7veLB*q7|N6J9*X7w~qM`Lor2(o})NI3>z)1W1;L3n=bjKV`|^`!e0D06{cMw^bB2kbC<V4w6qo+$H%H2k>P<fe#8alF<5(^&zxv6K4KR4x25uD-6jzi~orYsu0&V<wZ(Q-QDCjj6~<UKs-&_>Pd`&mO0EJ6H45OO+3|H$%u6?J+^^70zco9Ly9pOG$YoeP}v(7(iPncfXT_-u2i&2IyEOz4l?_Jt*e;aty9f2TaNa1Y=KA_;iyA!`V7pJa1Xz=qI^4p5;^QW{eMcAcD5TX7}jOBSHy(Cx2TG7G|q%Vs#)#PMj9wc*VVKcf4Y#T9ZDz0QKcP_xIWs<9iy^XRhnl41m&EGhac!uZVt?Uh2N+~R$)#!MCpTIu1twhv7OrCF3c{~9?f7<YMPUDGFQ<gq1$bo9~W__nLrIzh}{{I!UaY7JIjBoFo{r4nnIvIT6jZ9dD05QXCPr&U?U2GK%p|HF^IwN9A}=5v2+EG1XIGcdDVC^n&R&mP2v_J;+?eBkQFxJ54b>eLnV=&X!=36A@Q&%2cLMP_|EEVKehQ81He!N`@oDJ%5ApFV{p@TueF@|JlJ%W!N@9{qO9XBM1IEsiZzY|0k_n@PjDf))sn{UAcij+o)=eSr0+ark^ZTZfj<1Om2$|p@lQiHD=*9UY$2l588mT+H$!=yH`mK<)Tp=E#jBKpgIMnu7C^JgND;Y!N!manoYnC0hk}f7vvH)Moi_GvK;CSPR6|FnSG%5uGtXqKXV#?(BB29T-!%d|dZXY@YO?6yly-XIn`hHC8jF}J@58fXYA*`#D>0Av*A*U_1r|zZv&mwu@NbFGb^abIls@DtxJd!M6$tFQ|4>Yc=jYBp!W5JdJG4rTT%1s%=7V(mNa3`3kFov*5h5}UbVc-zu=B$gB<k^!<r_KB{|r>W!?IT&6-9+piW`*mX_rm#j0}w%J&;|l|5m8zV-%XUF6vPiccF-5@*}5?P&rkgT(40A%-tErdRI|ekdIHm^L9=z3&J~f+39m<8`H|dRT#uHJ4|Jy1yuh%hTMR1Qpg5StKTUpcJ3|jyAxu#5t{fOKaeye6v{1Vim!wmwoHgsc&`~}Cy*g6oFe45N+ktMD##9b-m9*O3Oj4dA2*(#6JG*eXW+s1$N!OA!Q9AB6f^t?fTwr+W1W)n*ouov&wh)cjCFv@H?N%-Be8Ot^=f>I8BUOm9}Z81fXhb4{;N2KC>%wo@!64098PPGJ#|IY<VKUG$jqSJ`y*(USW!4pV_LD;%i#LBiIybx0VX!KZtn{-#6C4Z|6-ayP<I#vRsSf3{Jwfyxg~Yh^oXAW%0E-H@b}1%vXwy_)c*!|Z_m8Lswt@>gynTfzy-jAR(w`KJFZn)cr=+KEw_t3>=o$kL2={iWQ-4C?_^j44pXtLRTAe!PC&V9mKY$vUQ&3y1js;QmD|PR82V<|sQ^TVp-!X5TTJrG(UE#^nG=&8R5V;qFVEVGI}98MiAaS<X}t_0${Z@MTzN2Cl9acjDAc{KEe6}>0C31G*WSZ{+0Lyd({bvUuu`OsjVvfMnpWP1Ed;c;$eV2=qnMCu^#hVK#i%8PYK5s6{6MvAg@I>vOZfh6Bk}2(0y9`$XBvfall}$KQUpe0A{To#TvXwz3v<^dLzpY{z2GN}Cm209949vmHmH~Wc5X<Tqa{8%q}&6%ZMk_vrC@x$;YnBGKPalqZi??a^fe}1)w0_s_g#IwDQLwfUawrm<mMF(la_*FJktI&X5?%+odm?kNtT5?M;s!W`DZY#V*0tRvEKj^`klX!Ng=Ez`BvslpQm(lnD4GyCsPOq@TG&oD-;Lw*r3g6`-+eCUSao|7mPlxFupO=Y68cI{p>|J>7tfxhAD{3jU3wEwO%i1Pc*N2b+n@JyHhbh5viw+Fe4?qT#S8DTGK8XOy1YB`Z6`LG<W~{lb{2(Z3Cgg%~$Kui-<f^Hy#DDh%IRs&YlWgPgY%1?`UAEBYQ>vAe%=@--An#W!s+&yk?mM2(qp`R9(_M{DKJEx&F{}kqf)Am{90<m<mES!_W2$u>iP2t_Y%V|8pfKS{KwgoUI&Iq)uP#r#j|<4tMHMEr_mS)rrj`-Y><6$SR2^gxMiZ`U4r37(#AXDAceUh|nZm1(t4y*Ia<>Ahk&2BZzA@P&xM9ErF6^-&Fda2{Yu0*#cA1o==|dv_9h@835_xow7Hz^Q3ptQAlC{`RmP0Onkc@ZGUI~EA2)U(&_NE;DvRN^?HMw64Gjsyf#`m`iRq|Ye&f_2=rbLJ*fh_oid}PBa4MOu=%gQIaIjPAUNXhddit7lmWQ(p#+*X*yS*KH0luR=O0kn_Z5OWcL8ngY8wUaq3hN=cgi_zP~%%tXC&ooVN+|4*R+3rH;6wXPr;gSv)G=Z9iXEmVQ^yX@^SelZ`Kv(`Up*Mau^e~c39KGnJkQSVVN<SK|jFN!;iXUN^kBQE{?y-O{JS;FCp^x7x@T5q)oKims6;#GFd~J(h$(nQ#{&sRT{J{W#>!doQ0Tf^RY~A;Oa$kTl6<QL&_adYR!(Q$<onyX;{m^cv*>TKa2)>ph)yxde$awm4iHtE9PqOG-hok56Y1GAzk`ex(K`-eQ8#`wA~HK&LDA_V0HeqT;fgz+et1kvm$t>S@h)Lx={Zu5YpLLy}z&~&@I4|B(=lB1h^<Sn_j=$vMKOl;n&5fK{HCHzpXO{U!_!B3}c-iqoPlo#Uk-1ncHm%>A)yJM#$Q6#OdSmrfp^BaG~<9<@ybb1bmZ=!z~Z{xXGmFSj8?AYo(Fr)&db`A^l3OPJyi5JnARXq~oPM7@nbo5WxMer5#uRkG$t>EU<F=oW?}R^rjM4L&fKF!ZR12C|&`&4}Zh*hB#FTR&nc{dnFW#C9AGxRr|XVz;{q78)Uso=DK5AZ^|9Ct|R?MQQ2vxrbz_~qm?eL71|h4sdH&!F^Y(_nquK-Ho^r7USA~0>9Ud%lm7h;d4(PzD33O$E}e62ngFM>iP(OZFIIr3+EJ^gnBlHL<m<x!K~T49Q&bBm<WNs-0!$TD*-U)=zzSd1pL#T4QOaOBIKxP)gFtUf`AbePlEp>z|9qM($T)vZX(f=<94K(FU$s5W7plDgpR3au)HY<05wX^__qtVGEGy<&$VO35AGhIvi@(a7OEH7aAAYnuo2c$oUh-z9=-*c*3UpV;+DeRtqs$g*Y2ExWzuoi+HVm_F>esMl&YLl914t1;&p<#SRevaPH@wpA@;Y9c139^WVUkNDZ$>q8ka%`QL`HThzHE*HeE9fEqzpaLvKzf2k(9j7xnu=QA<C}Xab_A~@&MFELp7MAMWYNG+hxXP+<Bjm?7~;Cj*ll}nj{e@wg}*{iqB8-q`;~hU=y<k^{eA^OvrRfixY3Dz%jD`@|!a0_qTNm`fd3!0giN#4+ifGrxa&vUA-Jfs6c^)SfP1QJeXs{DTo1*lksP9|6R8xgPxQxoM0!MTzGY^ImiJFd=1Bll^4=RV~3Sb+}oz^(#eg!=N+QvGTJfWcqA7r33F$;=jdGw1BSs!kV?o}yVK}c733mR{!x`mv;?Y6ghWR+K~BUN+V64#5qn}8J%O?*wpvX27#horT&dp?qQjudQ|Ohu!mrw5+LU9Xi?lxvjVFMv#9Za?9;ldMC)sZ~#q^*uqlY(Q3upv>Emr_e;Ow9JF$3Ov2-*&f;dmrKOby)_1mh>@XH#dcTWQ28+OA9lf<bW$6-qD7-S3EzWXbenB1gf9yH-h>?BPN=VLvnnUrv7D{t}wPBTv(9E%qLN_g7aMdO<9g1oxD`_n%*1PXYgI6WG)*o<VU<kxPOslXkciO8Dc}!5VPnIcY@C;Jol#!nh0Y-4USk`%C?UW4@UvKN`T8Z-$Ri0X^c>uXHLmfE~KdQAOKlD)M=gq<=G|ZAQI{yeF72|CmFP&+`HR6O*~>VQ$7$z-pwN3vLD+O;G=Jw=}%pInTa=1(nl{TQLeJ7o<G1Ea2j(q)R%nKn0QaEST40&Wh6T|ErVIoI7e11iNOucuZN*rE`o|#u3yr<Ltq7FzH{GH9e+MDS&9m3x{<t5&o7gfZDRO5aGM>YCwpM3lv4o!ey2<ujTNG<|X&hm$^)^#)DqKi?jOFyI?@|H~E$-JsZY4>jAA4h(XQ4C%!r`w+#5EFB)LBd6Cq2-Ml#$^g)eeH%S|GxHSo_<!EW_OxpEDG>l3@=4FOks(_scUy>uGvxepfP9xYHvE3lTkp`iNLZJn4_q9|`fmPNs-}Gyf`w#yw5?8c!e3x!dTgQ(@ZQ2gqJdo!)_PL?sY5Yc95ni7^Y=o<!?9aF`u<q?vvMLUOr|)P^|A*Y2R#|SfGDsOq?PLeU;6l~TMtw7o->dmeyVEdWZfPS{S^5;*c81Bi24r|A9My8>_j)!G2^xgT!b7vN;+4=zE94_d*(Ulab?X=ek=#UEEbsdcLrB_EvbA#=)s!GL-y7pyua*0!7S?e?;B)_6W{k+KEM=$fR!+6(ts}+tbHDA&9wdkPDDo&m$Cs=j^edXS3F1!QLwrr>-hR<PW1XgyM9Y~Nv+4n_s)B4={&@<oJP8=s!PxubJPzVt&>K<*Q`=51(uIth4}f%x2S&R2_=JLFw3bhk&`Q~T!YOLQF4Ml%u;;Vw(x*kx;g&Oc(|&OHdq~A|U!)%O*S6FfDD^J(j`n*>mJ_x%R8-li#5<@?w2L?exfWuyT4Z!o45j>nH1<)_7}0QufnoVh3m#CF)Q~EoxVckBt5D0kv!7GA70Fr{|JO_e+VN(30T~Cd`rRl!b|TIeZx$mlg!PGr1V^!39>;~&Q@-%NXk6FO!Z@EWD(D^fxK!%abYh^`EW*M1wD%=6pTjP!_?(tGPb=>)q(xn31c|b7>Hm2xdw1Lu)RypeSAqKD21;;73<@}kNa09~G(zv5bn1OVC<(h`_47=IUww2YF}sF^MqyM^n8LQqf*t)5h{Z@WD~SZ(-Fi+FMK5#_+^y|(8w!a6H_Tx#@NayhYFgGp10Hm#k4z6R*9=Wv&hV9AQVkywiE#sQ;Bh9@m_Zp-n^W=|+>gd(-)~1oE}x-Nmkbj1ol$bw`D&~>qiY~{qm*Y&0evTB8w+a>Dn{s2idCdfHl~F3K95|Ta+4GgT<)Yz!4G^^fnci%Spqg8yBwY16gijOk2u%edfZN}p+RtV_g>uHnCp``Z%Q4xKZK$*cact6tmrD%avo|brNsedtTdeVXqqNqrU=+$)nQ6WA^bOb?8J?J0$k=wwUfYMa~^74)r4>$MQ4=RZTXz(C@(yIA`<)yP>kulQ<jvT^|7k*C1FrZ`oh{6zsSb2-KF@Dh{An}g2IHX{?br&Si>7gkLdimf5ji0O6{^kdhug43L(!{@cP5!N%%;<lmQiOduRG9Bl4;zg1x9Y>LhcGta(Du+*ne-5w|gI4?`y(7=>Ptua>cBA$QZ;QD;HtbSjCoqtNJxnE_subPb4YA_twr?EbRhTX1sgPe<i)Xzk^gGY+`sA-;DvUFZFa#GrenI?)ntx~<$=M-{>#U5TsV^BmycBy!?Bh-+VOQ802{YkC*m)7mnPXg4|~DK4Z%=eV~N8j}JW{F)&i@#Pmm?QKvB`*@-k+NfUs<UJtM;AThK&U{7Z9Z}x_tV6;QZ)2JZA06*0kIb*hf{(<Gn@9lIq12<7+R`h@B|D)pZ3;&NSf~^mkIQgS!{*6hqP&=mt72}B`9CGffp&0*NCJXBL6Xf0QZ3&I*SYZ|(Ge)9?P_b?;kvWCrU3ME_y0QE^@^>Vj%viK%Y7_|RvHa_4k6Mwk>#XHRu+IX`+#v^<3zp9`H0ne-qr!yX$G%7%MJYCqpcT17S}o(`wE}9O`I#x%T@PCtg&jQS^30>mV(MTlBVkuo}vb<P3qMAYgSY$B|3+jWSUwmx}Z~(QiV5}&*ueO@64^0Jzck0$0+<!#Hw&=OUquO;o#z?Gdb>2kx<G~cTq%QULOD4{)_;l<%`X2!$)J(m|=Z_{iUkaJv&MkU{$r_ZA|KJD#(YQi!c66ca82ka#Gqg@NGcgs#jD_i)uD*yw^n`ko&z+Fr_58i6Rb*xDL3pt-&pW<1x&u3kYnBvlA_Ak|>%z$I?&H&!Kkzj>ncCn$ET{Azu70Iv@8^CVFfZy1HN(EP)wDDNz6i;#-Ta)~sIoGeg!1deuM7+3W|6_Gd5UhaKcblZ6@`P)G=hwr0Kpdcejc)nSRo&TrJtFxWv*{Ig04AHaQ`@RF?fbsA2UF*;$iq*(DVl=<oj`MU%#fvv_Z&ZC}76FEods&4<e&mp!;d$>NwU>lkCK7-uoDMWzO5UcIs{KkuWe~yv2vv9^8&U~-atQdYuEx(1T@BDBS)FLW0_i4x_wcKRp1d|n>n_qFsP7-xGyCY3|<H!Fustfbpa^G}WtfnF{#FZxK*P}#ThM_s4a*j9~XEbbuM1T)n;vKrROtQtEvTGU8t$2T3KF-4q9`9M#WlNHmXK%mHUdCoTPD&tB|C@k|_*sx`Uts!`V2tUGf#OS$)!t6oi(!wBb6YeaZ70x4hN)h_+pR$PpSOp)3O|3Z>^&kQxFT;=&n+-C&w=$6Gaptk{bD;;_wazrIoqNea>a2F7yc_Zt}+rZ!dXfUo4<bg+%;XC^I;umI9isi5SxDFc0d}~H1T~pcFL-O`s6aNl@WMwQLHK~c5<>SKmIEeY9gILF)WZuP##BB6<2!T76d_NZ*tnRLK%_cbw+83o7w*|dMVBpv=5k_Bvfw<8Q%v0OGBdQfMWGsOCii;YfrFNQ6^PE+pAZJ%-o64Xs2mY<TE%{iAbAV#mQ?#YYA+n`GmW;U=)dcM|3=;kBO0Nh}eBNbu5+ghD1!eNb@8_X8=lu|Kt#XK`g$nV8(A#@mz?|<Mrl}nJo%AI_0!sarE$Uts`df%6SMlM|0E@tUiL?nwuh_V1%G9RSMdz3X4F!=>a23T_(XN-T+p&N&h-JT2YUqwpL-a<>+VnxmO|%4$*<WHd;(>3wU{sQB5xW$pc8kfek=f5@zpRlHqF<mA`x>u|g$gY3XC40*4ECn;Q()VScOLYfOWs-IM%U^p`F+8++W#lM<YkE~u$>Mh~9ynngc0jod3@4m>YTKkkY1uO??9Sht4%u+fb4M<ZEE+rdXq@I2hD@PdRWWDkWCEH<dsPb##C^<_}P4+q2e*3bK3C~&7{>ijolXbX(uAf`qDGH8n1`YnH3&&3`2mOGYD2V*p#MgtfgD96z!ZIJip@)t`fLvLpzHh!So@l_1`)0W^0do9(FJND^ikwe9zI1BlOMI#sEyIa~{d21~}gOD)jP9N?YJ<U3yR)X>hck_Bh{gVgPo0ZeEH&8T!ng#s<4`CRs<%N7CzMz7!r(g(Y44*NN0FCXGjlEyoO~uFngJ~Ebkw+!X>N4ap${XL-t#l-7+BK|nyH`uUuz-#eY?}-yAwZV7J^2w8vUW<ONE;aq<G4sulRKgRcv^IVSwkw(peseuASfJuIll)wk^cOgqx%M{^w5t%I`d4|fFTjXZ}0nw*h<)XVsbvmlR8r}Ug|peQhw&@?%P-2S))+vhx_~4YvJeg(l>}2&t+fi7fG8$yBvg*UQcuEIX@Yr0nT~A02$X$ff2-~mhB0mvdC*EaAPgl39PLbm>;WF{E|Kz9TT}$HWjlyH0HkxrKjW#X7Q33IG7w4JIpRBP)ONUfQo86_U29|ehG+9k$LW<FiB`7Y9Jimkksw0|FsuMeE@DQyZG&ocWodf6!G>pQN(5}b<0Mv$G?pu9ye`S@v`4hX}NuZ6iSJ5ajgBmh%cXGE3&Bu@Kyqjo=_`U(CQS+EV6tkYlakU4uD8czU+$&^11yo-9pP<e>mQ-uary!ZJL}aEjV($I!n7j#LuEFhhguU!3hQyWF0D45AqQ%NQR>@5g?5|fMijTHHc2J<)Yu->5*LmiJ+V&*$GLsbVcT;Bkgl|Q?++7Iv}b}>u7tP3NjMZ-LLXUR~%!ouF?rDNC3e~GrkLXY1T8AgKD7oT=KqR$af&C(INBle&}w!?-!*RCL~i7C{magUYaleB-OrYJr5XeB+TqWZ-9|%V!Rwxt^L>Xjhw|O#(TSp^P+Clq(~Od%AvU-qnyD2HpEQVBK3?h*V9jfK>PutG}fPHb^$i^aH7S6IjF{3AYV~?#O6=8wRtN)&Wj?%(upg0S#VAU1Q78=BSC@I1VXLb(ZTcrY7dL1_6s<3_cO_<Cx+b}=kiYob3&NQR<1qxA!HGPU0F2TpE^FdH0Tz9Oj=34lVN;FuurJ2`oSgFn=_H{l3J;tf=k!y6lbr@m8}@q@{==ny6YvHv0=+#kl65+vKcl=`%=#YAtK2Q@Jt;SV?cqLutF)D=er~`GqQ>kyHH>?6Za!d6v$x63<V6MM55jBpTEJ&Q9thfR~jZT0)#iBIyR`!o*V<ERR!M=&9`baIn9AMp%N*L2A>)>a12NRFkc|iILRP(Nf8wh;p_uDr8Yc48HJ(SAh!?W)L^C`D~al*)nW#i$p}`t6*9lAkSx4K6QPD;XU1JpcN46)q@G1zsq&-{Yxl$BnGMQx|9M#~7?sfWQ?*>zIt3eZPs)>Z-2Pq1?XM(F%7kkj{5}o=nA;8%bY1gMX#PWA3dNuDAiW;#iYV`D;m6xO(l=uv*oxZA`1}$$h%fQ<nXG`n(^^qh-f!YxV45G(+l<#Gy}PP(>AE_F|3n6Adt{=AccTv8CKMQJCry}+l>9`qiQ^+uC~Hc5M#+0lw*9y&>H0|8{z_aNw;X3@0~lVqxL5i|ONQpi4npa}wP1Jw&hx7B-h?=|+5|Q5AOQgfB?yb0cf<p&b#U3gj_>y9)_!Waylp!PvHy}IU$AX2)`$q6mnoii_F{*TEHIkOH6=Xl@Yw^@p$ni_V!4k_&UMLzoF`Nag?5e7oTh>YmhUuuXqdznDGf&niQQ+!M2Wv!eXcE0U_h&LMKAkQPmcv=o&4Su=XptxB2hLZD0wWkzY@3!A*^F$+@u4MqWvwF*c}m29z9GROE!Q&u!Mz`=@c?6l2LN`ZoC!6vta<vp+~*E!<WKmROzXM-T7!;AX%i&nv`x??RK&ypoFcHv0NJoZPBy6TzmRa6s!ARKVmbCX;f{c)X;e~I5m8CQqz?Ij&9Or+yEX6tG5aRDY$sR|LbsR<ZP02ZXbUWb7c9&ydwd{sheQJ05SF+cy2Qt5PeG_RXw73P@I1x*WN(YTizHjQe?fCly7%Jf#ximT=<_ys1lGWc0xuGS1LJG5EWz=r<QNAKn}7bLF8NurdYk4)?cb{a~jK*iG#VMQtUMSL~Ln9-HZen6)q!ZzHiZvX9+om$o;EX?GTnG0$sxtpFk&fwO{|3Xj)FOGQbR_4}*f_t5CCEt9>F^gsOGisc#6!SPn%4S^lAsc5v(PCYlfrLbW4U2*4C%8yFi`KNM3xE+Upce3$@#tASEo2Db=nb7tzo`n7e9wDwd04%GgYqAz8MOXby5g=ECd|AGeZ0>_E!#+mp+DhS29ef5y?)K#g~o?^H`0^P)T`%Qc24dN1K=IzZqwqSACp_%5b+^{`Yl2Hs~S=NmlCnqg?1xn&r=kzp|yn>Ej=z&&l;F6ts9#yQrEUdoc*=P<2lzpwVJMT6VMZiK>8@zzEo632f+>A}Ay6-<x>lC-KiEr?8vZCz4PwH$uCKirtl``V1?Cij#OWoP>TVFK;iTHt3kWw0O)YC|`SP2#NO~>9r&4WGI0Xx(P2$*XpiMb@rFSR<7O-kh9AioMkG+qf|(#kDtT~AS}H9O*)xOL9m06v*t<Qv#n@7w*h56*BraK4_dHUZ$mk{OeVv<mHxM1HZMX@Hpr@-K|y*dVi9$zMv^-L&fObe9TeJ3}4QyqyVLO=Curd9`YbUWpY|o62$vOEWp$)1ylN@-^2qU4?0RFApF_<o3?#(5d8TX&ZH-@?sIe_$)ep7|I6?HWr{CKfXZA)?{hPK=Q1TFuD8@Xd<S(&4-l&2iN6DXGTENEtpYe>@je}Nl4Q??p-;WNGl2e<mUN506lC}T<O=z+GCtJlu#EU1@Nl1J6gc<GrX5wNsYVePkRpMwl#Ysjj|)qGN><d6b?2Kft$Z_Ri08dg20}SP(e1Z?aBgFtx^ZIzT1xJo-#y(aGfu#mQ8PN-S}YdEm7Vc<dJEPd-uBGHH+o^<!DF8c*7kkcO*n<T<Bl!FO9~b61?GwESLFpj4+^1!_0|U1X)*LJ_tEzHWh;zTqAuCuyYS*JH3mQ+9S~!AdT{u!f~7O`&+4iDfR`*B$~y@<}>I@ae0mQYI39U0^3$b)nq%lXN7rNiRyCPKHVPXOo1h)<cmoGSAoEpLLb`6te#(Fb=Nq?w8MS(2JFGzFmDvie&q*do-LLEzz{hlXtS{qG*55=3*66PL7+lGoj8>^GD}^J4qw8D0wL^MmOH|5W)KXyn-p`Q9ru{DtHh%S6DO=1Ezr$d3@-u(*$>V$wJ*}8=YwY?iWqN}RN`0XwUS+)qsNQED^ftf>6?C;6-`?}U{^CbFtS3sBz8G?leVkgL}6H3C^!<Zx;_>QZd9Pzl<bYVDn=YkR$?8fTs7PT@`0+4QPpwv1DXg3;_X4gdf0F>OS^L-o(djD)m$(pR(O56QVF}Is<j~4>MK<db0&i_LVgf;oQ9ZeJ5B8X6QB`pq)!^M%E_*>y$f__i)=%ZhCS{?ZJ5!wE)r}>AjVT<p|@jnJLm+%j(Hb$A<6#D#Dy=6Wd?;7Ea^z*NiKV`k7&AiSVUZyJ0yVP)3u_5zgZdv^-3=*Z<WF@z4sm$Ar-&l3<mTiL0@i6+QZ~92RSqnc+sO+Z>)&yJ)8_=S<rMFg%MTvi5?|Q1dr!CMp6(m8?eM$RvZA~<pX)9V}WU^e)DUQ#p@F265T#Vdu=9<#%oaazw5$9t{L2Ix5bA6j4Ei+;Jk?K7!K#S2m6T<?p19VcIiq`y1ropJiDm=>$_nWKAA*B`p?MQvJ&^Q88oFh!y=Q^PXg3L(~f$7q+5(uHtrNUzEO#9q|ys!=tI*TzO01eL3!S{sC!;Ch2!fTx8V${59-kqYVDTXP(ML!E((m+3|j1#i6b-ip{ZhXA>l5mEH%*rmd$7;t(iV{B^YBk0Z@U_csN=Joe7*vZ?Nn7216w}!Z{^HRBzDO_QTM^8hP8Dm@uet_S_8Uc{&($!-2+EFf&b@3nzxUD0o#O;04V<RyA$Q0ndr1!RTIt{ku?w`20r?@SFMuY%1(N2Qy=QmJL$902DrK5SX~)Tlog_y*LX0CeuiRz~%(!<hVU-na|Tgsb7r>SU|WvgCd~sYfwa2);)eRP{537xe~Q+g^4$HAr>K9Ci=!3-w30?7(Xy_ms*5^hl7;Bt)l09_PU^I6s=s4>XL=F)`(D+!j<mY9>6Wr_RDH8NB=5Nn0wUPG#|I<hAlztE07+5*<H+xnD_`ME^@&-L5q^dNb5__9ub}bs?N8d-l9-3#879@7zh(j;i2NTvDCfu^-`%Tq-;{I#vXa-=0rXRoGS(g;Ham+5F_xseugMt-%?>^0+F|0vbkmKxDl9E!>h^EJJ?O>GM|o#ZOz8Qd+@&o)cYN|;erELb#rbe%SI&FlwZ~F%bJolRU4)t`bxnzPc|Jn)vl5PHm~h{)q((q>hS@JFam3{P$~sl0&TGN%%en5Vbd#_!TuIx$`%6^`op%sTDTS#E6arGCcb%z;^-AeHSC|5dVvK36CEa#`@H*)v<GbejTh*_U<S>JkZ^MQ)=zwoPU-8l;ugmczJz~M33qnv2^)BYL@7V{r~{EuTI@!1;r27*q^`*c(iSOltAZ3UU0VV6X*9L<6p*SWz7!gvtVW^ehI;9!OFLq-pkLbdp_UaSayis&8@#k!)hY?O*k=o#T^dc$YqkLd&$4JZB>YoVL_zZ`^eIc71gX306Y4_SQ_>*=x;|NWK+vQO@kwF{G6n$0Zj)KGjvKpM5}jtk6cP)<6Q)&o?H<r}QThVs7XNs0`@_T>#(WQ};!uPjtXRPI23Qda6@?%jPfKM1ZagCrug%n|rscjDM;G59%#nDGoSqwjEe1i7{?{vrX{T=$<!!On6EW1wX9NKO);znT&o6A&9WGK`=#N0_Ad4o<>0Y;q1JmnLNdi88#N6JiFPwBBQ?wv7*KlowLakkVoGz2<Gg|X7LLh(&;Zr&OPKNv;{{RdTSMM}tI2yUJG3iSpzoq8A<i$IHgSR^@i;lwL;-0|j7}LQ8&qmte;q$Cz-7Cjz3xE@%H{Re#CBeqlu3+E<mhEL@Wvws*$a6x%PvaDAwvNPj#2<~}a->XpA)^8_+%s@WPCB9y6y8qs>bk8Of)q-!;1r`+%bDO$@XM7;<UYkezN>z2rXgQ@Ivc47l7+1m5l0X0nn7(ASHGn=iZ>-;vP5n@LjTk4fzS2ZUS`ZxM3r<)vS5dFK<(K??VC=3u@mxfuuIAsHUC=bm<(NsGT>Fr$saL0(P=AEvnVL;l_wIeP?j$XDD|1#h<)1ORt6&OhCRxu#HFPq*)<zgd@I6T44Ss>pvs9TisP2UQQWH6b0o3XN;0r3M`)RzFp}M7%iGmL3fy;!$tO^|01YV!+#a=56lVKm6Qit~T^`ZYCCSvgT@NCSBFscVI~9|1vfFdtZLA4OVH4IZ9=?=a5ls_TfdLVtI8aFNB~pRyt`)s$(~R>eyrRkZgnlG`)thAeRW2qXd3oB!FN2H;-WW!U-X|17Sx6p<lNV#@ZbchVFxAtF_9QhMv38~<!LAuzxRp|kC<PkD`bcJ{zj#NC6YeM>>r)$PbruX1`x_Qb2_q~XYQB*5P{M^H;g4FKBwyP-75rE0WX{0kBbRv0mJ`HoH3>NMzm;GpsXDYb5Re7n)>TgIRy9_*R~#ST5Us1~MT6&d(q1zCxw;Nd+~~Vm0D<p_f4uOY$d4Xz(_ze6B?5xwEm%<6^%4V5qS(@7;4M@?xZUf$bj3#8!h47V;H~WClStlmatLG-;4}i61dZEW20OUw4g9T?lxV2a@N&0oG^7FUVVGU)(tgFNI$3_XsXPgy^q@uRgGLS=hGPl?KU|kkKFJbXIdI_>skCVv4VcItnIt<jU=VUu<+yLS!PJp3X)~NyyR||ZHx^vfcri!-Y!)C~zd*mzj``+_t&5M*`hys06YqMC-sguL-u5D5hV1mvapPW({hWXK*vxV3X#qbxLxd~2-Pj9GbsLBZ?Ldy}6d7!C)64yc)lM4HlfPw+o_N(>k{%*WxU-$eO~@b|qciG)_aDcp&Yicu{Pe0@DJ!!pGe*x`u~ksGp`@L&O`AoC+E>|dq6xy9FFGy0#{zv);Ez<SaD+CElZn$+dWyd~w4VtH7fYK_+%?Y@NylAXvqmTG`tw2&x;aAZSB~|_54KXUC5n>d@}AbX3K?iJo18t_YPje0UwA>oBx{y=c&4K4fpHo8gt9c0q!DIa?TqHzg^d2-8qZ2(IGsI$e9Sr{L9gOJb$@-)BDYb0FK;%WJ9WEUma}lWBb&k8dZ0@;(+cK^s1{7L+9}R{)dI%b?@Maq?_ef0EkRIGiEX1CJh7&!`R$k7z-!-VJ(=gROw>W|?A&2w)pf#i>i?LA4!~sJ3;B&2QCe88CAl-F+@Ccgwp{Pgz}7&TAnDmlyab#&z{jMu^z1J1IV-lrQ3DF&9BU`8ln5-kRWC4!RuB%;RwE#`H{Z!0ESSpP)QBxxg{xgJuAT-gKThmQ@vH}oR0%7mUrB*>_^FiGE-ER}HjBZ5rg70}7WA*F_#<fl20(iKsKw@+Ito=R_pEt0BMy69Wh$O$#yxsS;&%fm)<{XFDfj6^!oU!XBx;dxX*XKDMixZMd;D?z%9r!j(iO9NAW;j<Z5W~Wbro8%ML`k-bpn}nH+~60vA2y77u)hvAQD|dnak>aC4kB+Dw<aDT=tt;j>rd&PivHZV%i{UACEh%S>=cHD_pOPN`I0ik4;~NAgg$;HfiSSH#i5X`@ygP7tzpZiPve`q7sRs7a*}p2lj(k=ygc6SCADD(06BPi+4-+5piC2HPel;U}e$oqU1ETTinh@%|6~wcIaXwg9Lb;^l)VXuc$nJ{%@IF<GjOdpCASA@H3i5476a6@<rO9z>{DT)l2OC{%G4s1}QRTt7bRbx#);}=vcuA(6}RsG!c!c9;{RzSbq@a_3L-QnZ#YUum(Ig%})rf=|}Cus<cFeycG_I8UuD8G>GPt3~HBz7$&FDbOiKpIAe7Zb%O)RpAb|Nk`^=~Zxi$X#b)9Bk0QK1{8=@54C1Qd8IK|@oM3!%COPT%<TE6qH9V00kubDo5`cSYHgw4Md0cI1c$S!6cBcb77?UaaLa`eYut_2<#tX2{Npp(=-z0~iPT!x{lp)9#GGeJ-8R#vwz!>~I-9a@zCJm7HkFS-(rlKd6M^(_=j+o`ovnL*~LKyrZb!!m$l!f8ol(kiXB6Nj0QRz+T!nQi_kTJn>npNH<<ZM<=9nac9N-Tt@UJYGTOT&^kB#0&pang1(M5!=?z4S5pQVlZ7N3xbJMkE~6ar{{HG!*;JG}XEEe!Qv<WV5`d#g^F1R2@ZElo8sH0Nj#*5Qe4cd)@=%sOsire^HvuU+_tM(q%F<N=j(eRl4{KhM$-L<0K7LHxN}b6;&tya3uY;(j&9>qJkTN^xM}fkP|6s%$XrlG%DIP`{VA23zotqkTVM`etpJ1J3{f9bUckK0$oq=sOg6_zv4)m(UoyLqIPPXpGKIf5$zHu;VN==+*OU^XKq<6_Pmlx!?Bt#_+p5n3H_)WAW6|2OGP@)bMiJA;lT7c<U;sc@LE`{d(Ab<Q|U1haGR*!l0e4aL!aZ-=$W3Oz_~AUj*h3-&iyIj>s*Gnu?&y;nF^b=rnMXx$kFODby^6tS{+bQ|3m2R(ZW4_f<o}rguNLzxomv!l-SKevaF|*LSrcVT3?LVJ~My$z?qqQxi$bAs@FH&Es<&T*oF;isS=R!{}5of0iJvT2WK*r4Z)@7;sM9LaD>A;saFFv>}cOHIW}@|huX7^o^&u*<Fv(}D^GN*^k^i5aBPhX>XLCxvM#dX;s@qDlU~T+#zEvo8Frph6l@WZW8DaD*$vC`GIOr0T}6opHAV=3wg%K0LzkQ&6cv1hnY6%xBaPeM^&YS5b6Oy+ZTDD17W$G{xg%@vQJ=uG9!?u98o7y{ew2ON!nm|9V014ccbW=OW0^P(ei!-g&0x=K=O2fUZ4s-#t(=k`Qu`cb_$3qHR_xk$3C1f?!~e0>QABAhP7d{R#Au~j9q-_YZ>bv!UKpp`bs?Ib26?RMTqeU%F1qkF2o_A>i~2xm=}KDYQui?0<bL^Ia3hB_<)FcYu=-_V<iQ*&@E=E{>QuAPnMC&4_LE}buXgK^d&WR#vGqp3M3eLCB0R~%ygSvdtq^^C{s_-N-)`a9d~+p;xq$$v$eZ7)g!mRD<1~J*GlR8=JO~h`0K8{XFNwN@*4>(H{4Z5@_hCd_zy+xVGfT=unZ^_TH3$ISybSM2!9*3z;>cK}Y-Rneys!q%SGi=xUQuTEey}52sTEDsSe8sxlt_}XLPMkDr%^*<?8jP;IwG+sJ^)|D<0pcB_jR?$*BNq04(vL&{xNk}YE;8WJVqNw!s!JeEUtweRmq#0zgN3t2u(a)y_TXf-c2%L(YMIe%hqKc#l&q_qy_ujPD4;O13xP79!AByhIw}ZHAL_uL!|q)c)f0L3d2VN5RMiWO!NW^c_R^mU29M$an-_KicK>J*sA}Krq>~;8&q>rlCYnMEs8n%03s;>w_d^SE^sMPvbnfp<O$t1hIR0=_YoovpvgBKwA5^{7DS^RY((RUO3rD!4!QMeN;Qpd653qd8@;yX63cS*1h-xO%%x_refd+sfW-Nf%}BxezAuWmm>z)FwO~A#le`<Xr7P(Tv~3=`2rGY!loRb@Umt~lNmz_ZbAdt>mg%RKfQD<{xLDQ}qdAhuXa+$@#Cyrtrd`O5^m^KY-p46ghr|rkaoGUcW7)w%X(wLhRHSZ=LM!;o0~;_qlK((!rl*y6GF*Bfo5~kmd9Sf9woq_gj;k_i_E4;1b{gRzm5dT<GF-qi=M0>yX>yU1jtL~9AvDiNU}*f~fZ-=FA`m!bj8%^hNc@p92&HV&vE^FCE$sxxXgO6w#bBjrFMi^Sj$al*d$;Q7#g&Y5aH(K%hb<G1(#oIGOy~sAp~VJUK(gHOf1YIqetEZdqx1H{d0VQas(4F(lKl8HXBj8NfRm-^Yxk7z=Sco#mDg??gA%-di{G*R9CGtAj;!xfdAjf6YZ`u`4t(l)0Vu~OZ#uD>l*u+AE|f_i_JUhjFBDYnyNtK_;iktCLX50Ef;<N5SLj_t@ct=4XN9cCdPtUSZ+hN13jMaSBJYty*oOy1RzNHy`XQar_@w9n2$%=213EdJ$I21%bu^OFdf^6k>{399KtvNXCk~$#Xt4k<Ruy0Y5)-+Q!g4f(C80;`9yR*gOC2U^#0q;e?@nN|nXJX9O(2X(lJk`F)IsAn^(YyEY98=p=p#LnbS2bAkc7R(k1{pw+IG|!?Mpl>Ou0#au2GUu2PI|5J7O|f6xvr6LBKf#a<8VNE_Pn5Wj=3nzS>%H?6AC4#df!XJCs-i+PqQe_I0c)7vPtzuSIG;O2Hu$X7i4nWE!m;w{Fi#=H&Iof0kuuA@7w0BTAd0+MgZ40)2K26^Nkf&_lX4KJ*nk<dbr^VKIt(V@NY9D6rUN<x{@Qj7KB`fT?h4ZyQuIw2zB~oI?NxNf|3P_A(ZBPx*kX201F3N0|KL53>~t=oOPY)qUH$qb}dB%#E4vSjPFwbCiA7Gl#qJhc>AzHcjOV5IBavvRQyoU;3Fm^h!QxD9(}vPvdY=c&&%xWFQxPkkOL5wmzGB#87Q{7w$tc>jGnVPO+7(cMD;W7(kz?LP1G9q7@)4@xH${9YxPv{|)_267gxSkn^s=lj=vy+uX6MkP_r&1SgH7GM*f}eaT4cu!L$msDIfub<R$Jy*vSOrEUwLR3sujhw#J;bW2Re3{=IJ-ecN^KGVU^cCLH87a|<krW=4gLx?7g>t%Wt;)t0rj>ULqc7*p5IEh+Nswj|nw*xln7j_TTE5vd`sf>6g5&@Fr7HXe3iFk$%gm3T<0Y<d)y+F~}7v99&C5tL_+Ir2gO+}3SfX>QR!AjZa&HPEMcA%6!FcVgC78WYUWd)Q-DW>&`CJS*0Eq_8i7R2K_;B}CJj^hl0mOp_O#M~^$Y3^YQk^D0bQLV;gEA^sCY*5Flj%xa{0G$YAgg`_nd(qe;ZPb{5(!{JqaY7+SR=*Z(n`Y14AE`d`BOl7?1miJfooNB|a)h4fH$<-Vq_&4dMkFPK=7w^3RR4cn-Wa%q<{MSO2LxZ;VHMd!a0M!m6bbXsQ+SV}%Kzo$AL%lP$mz}mFzA3WF`#IoPZIs50?GyBUI*Te4Ix#Yq{f6x1QY#w8FrLA!w!39dJAlm*nW@L;u^Y+Xd-mX5W;x8nKFDPI0IP{AGHs{&AC)+rY5B{F-l6!SVK@_X^opew{cwx=}kpFwWb-WfFhzEL<i>bs1qvGNP60Pw#Ltl(DG*?ldBaRcA5ZcVyxfS0Nn3;x-#M@%N)`_@lnZq70l9zV<tk<bR?rB7y`risZKn7WAX?U!*(1xMvsAMcxN7e`FaU#)Of*oCR@6Ncbs9v>{3A&`mFpLPjUv2<b)n`J&=%-q+eDOSikIHRC>NlJHRd=;gP7K9)bVO^6`&mW`{`1IuJby(utqeh&I-Z&5@;#ccyhB(xzjq=+4Fp8nUDd6*^4)+YrvS^T-W0LED$s9RH$m76xcm1lufN+|QUjKuOobg;rGfHP_&V8;gW-N~s_Vxy|cGay6myS}b&5$@#Fdr5!n9k}P?Vo=@!icpfO;8as$DFxP(w=jzV}Fq^Bm{%ykv46#Am`MW`wGyg+EG;qpD%TC4kF(n$2BCK|y54`&T-8b80)aTH~0BFTgL2U$!2t&W4DN0OwJ~RaaigG$2?gg#e#nX~wVO~Z}2X+-$gtuo|>FY?~FXU9Quwp(v%GaD&I00`-ASH!|<QNYnfdUvzl(Vp|N{ulV<OWDJ4#bGy%njfqUhktF-v-D0;cU$J4!^<qNNBz)UHidE9Rm34=idn#xxiZqSr02AgR-B`KwcCxW-jb$pEZIkNGzE;r#+S0oQAf~3P^yau~A-c=EP9+tHTKr8OuCyro#6(m?OjhNc+`t_XlgsV&`JHdrt=P#Y|s8S%GrTw8#E5I&$g%<zsK8A)TpC6PrzUacEi$&b&_)K(9OVYwR3HL>0%95x*k>@x&H>CmU|_GV%@{cE-xz=4%k<;AUEz-0lQ8RdN={$1gLQYVvAbq#Bdn{~YxsgydbM__<O<o(|04QLx;YZag*$=&R01;XT6?jg6w<S##sxu~?~NA!AW-9-v$gR=7C4P!0JvMQa?dpF#!g>F|H%Ke`o_oj2Lm2e^Q|4>WEMh@p6F9L?24M&2CU1luKJ%8IF?4fn6n=ZmG1c&aGAAR6gNcfj-dPV)wZHy7(J?uu{tnyqtrw`h?%g%Hn))qv8W$97U-+j7Td=h}Q=_qDO_@assE%8@+ZbyH0KuBm2cn7l6*e1zz1f}isWRR;cVzM&Xg9Ie0?e#aAO=B|f&EY<}d`~6HQgR8HRO~}JRForIs4kM4SnmzPftQBH`E7aKs@(z$eZ9o@Mw%II%%soqHw0}4$Z|*s_<L$U{8$d6~6uOS@Zh#V5ycO)mX`v}FOzOI>{eoV^`aV-E-;?tr+FR-nf}JyUj~OU|uQ#J<qRTskL=ey*^Cc0<B_0cKXNF?^=S~Dsga*ub3#%Gxrl|dm;0l-aOIq-kuy)mi35Zx_4H0_koY3dU`v(W&RktnLaNjeBI6)A(=S=%vLwM~K_4Y+=kD};3%|hsSZv)1^sKdV@4TvM`6Y3<8b>=jblfAtCW8|Ub27oBH>xMGXwT*U;rNVf&?Nq&LFEldv6Ph*x5K<w0oG9x@7KYN`=`@@%D(%W}L9ipf6h5y=J~$&qRbN~$UocN?JuPMg88dK}jXb2TH7<u=&Amx26jk^p0?Uqb_1rfp$Op7>$|^^}t<EUYAAC7k+`&u)>Ggq+c?TxWs9^$b@|~cgr325*V?1hoi56n*&I#bu>I>dk0=204@qZNvD4=8#hNEbD-itM!O;o6%0PdzO7Q5FbvS48pIy)8gOxcg(D(O1=r_E=fE51-K&eb?QcQb;<oOC8#Eb+s!GA7<5L{IHJp}Z!D_gJG~xHttsL0LeZuc5*naf+%2IhvE_@`5M%&u@H6T1+VeGHhJ}KZX%pbe0O9WhYEJ7Cq6)!32lWR54%<=H|hrR^a97h2rg!>4Bt`Z8rFu`PLN&7qfuG5>&#8XzrsN2Cb(1L%k09Y-kRowAlZJ9(Gz0t#BgTT`3!bzWGl)U;>Eo+W9g6(GQ&$&)FKA(*FQt?yKFSrFSoj0|O#5C4Ys#1xgDg?>QO3<eF8A&O+U2?cObDE)4i@=(|=bZH#7MLIrOIJG1Xa6y|S>aA@iAxT967<yO2i5M`c)BJ}^Sw4<Hkqh8rdAk`%8%?_D(WN=(D>ZUSnbX+v?k{NVa+mt9G+dUkT(PaH&^BZ=9rsW`*vZUx$ihRe>)S>27w?8Ghe_IfZ**;oQ1TkP$VX9c9!rb&;Ixjd`S?Eu1XoLgat_`M7>lcgr;h`5*@(7c!Pp<)C7BW=|C-4n&@gX!`sP;%q#VBC4h9-l-Jse`(%naGqd{KA=a*6<%TXN3PbG{G;>9ojHIRrI*t(D7IxPb)CXxch#Ik*n`w~iJ!!XEt76VZA0>f#krq`H)SANFJ5*Ezi432RbgsT*dATmHf4{1!sZDd|xz@eDDi4aO>%@K-UJfz9=6)}QJ|;D`5F2YP8l3xLMiG^S&ldqIdq#UZJm^_NAc=`PM*UZ2|cGitoKa@qGc&`Q^g??q}&Aa_FQwgWjs(wY-~xv*Hr=ZZL~=^WO^wh*a=AzP7U?Wq~KR8jh_@f6<@aOmh)62;uT*tfTVvs4G%+GujN(F{&v)+m*2o&!|-w5}aQ79_QrU{z?USZ?c{HqyML&ehwrJUk%PZ7j%HXB+9!zrv(`XVVL#iUKSvT?I6t>Tm|pjO$T!%7I0)-0z;MAD-QD^WFcMz@PM1gB}^59~HJK=)uh_EW~m2<tAmK0&cfxa)0^b@E^0lXF2Aovs-WuX5+%NT|1ZSMnwP|^zx`B^3(-(vH=_Mw=w%crB=`(+26!`-1f(fPB-W!sV`3KSYPz)SwF*UgU4G0<cSjXMzCgCU&suCpi@2p>21y#6S&LZ3f1(lNDxmYCAcY@=&aJY1BIg_ursJZv4>Z`L&<?uF+9}Kx98wZL{L~G0K!lZz-b?osZs$QmMy?DR-yc^Gl#rCY7UdtN`{|T8OfpH*Lu9w8Tc`oq?YaN7*t$Y1A5QLe;wkzs)ZExOmrB(&dMaMD;iK(Bt$`F`tZ5AbmCC7qLM0THpx#C>hu(cegMFQ=mkV!@UACbo5=N4z;8yl^|TCuf?P&i7f6^;qrLffZY{MJWBBFs54_%WqvM|Hgf-WJy)jS1BZ^dD-u%edypNI~EmREhSn5Z0cHJ%5lgu~+>>o4}*HdL95yk=7hcF;Gf9(|ZcNgrnM~~_Z&&q-)yS56%1GJ+W$R6$RWT5z3yzT?r;y~}fSStIm2~x1gG1+T6rlRFNDQip(KNPUoPY7rB%d;+3<ZrfBf0f#eFxftXOO`QUvpI+Z90dYu*XSic;E-xM@Q@4QgVP|xma**!`Ns6iv@E94I5M*Lb;FbhP@b{2Z#HIhDO~?S$RtxrDMd!Pa}&3goEc`=c#IbUTmmlwY62G*?;G7%v<`?OkL&%adq5lTJH>7;_rvrlHO*IL-1(j-wH&VW$PGuiaa;N%&PH@%WYUc&nxhW$+{J3#`yZrinrK=@k-vA%@4x(F<}z3Qt-J>HYNqF}f4;oFR=)N2;JkZ{TehBNHOZdW@|-{+$=Cdx9XnHpPFr(08qRy!o0|w}UXx)ofc0TgCiMr2KTsboH2)7o9aDAAy6pRj@X#4+KDk-b#$8Ov1o9mFr_MFc!X0az86;C`T_P$PA=*S47#kvsi~D<Q+2H~~*ZgL=Gn*;<{50F(K4(mYFrx#PvNZxif^~GT$z3^WZ#rd83r+0y(Or`_xh*rdQmKc~xfOLSofcP+r<Jy^WiF~qn9qMp?sclCohFGw7S@><!8+6m>rCox{W-?p#Z7lxK58?!GXCbBstfc4Mss53yVAjf!ZMOs`+mwXY;0JxC|4u2X-AGZ1JdYkXH;I|=)d9f;pq?nvrZ&vIZCRg3l}J<!V;*09#4WGre(x~3JH*9RVAW<ssY7{y-`iVVAix)aD|z8LMT9BKtep3M6m>@KtQaL2m_MhHuU<4P^DE!osI~H4y4UwDPuN1XF!pnh=E5Fc5<P^E}%3}p<qMp(}9E8tkb!WcplZJ5y-)V!T~WAw4{kqD5j!ni4qYaQ<Z30xE5x@Y+xNe7`BE133(Z=@fkNIfkeyVy|50JVF$1(1!Tm>foj8%*|4CPy^53Z@u2|&YiwX>XlUT*s5&-0FbZhel?6>p3O3Ee#$Iti0l}7vK?n|18X5>-5K2k0B+SW)1`$h&f<=WDomo_<6_q6+B1WZRiBxc<f?C_9a9P39-d3z!+$6$7tMC~*T;!CTRVt{WlFicy5g}2C&r)WIp+cC+QVLVTLP9>#hh6wkjbW=LGpzk-C)nw9901?~RDl7JEF=;!@xLqAa;A=*wDnmFSqKXWkwC0P6LoDVASO{pb3DO!5;a%bHY*lMr|LjGf?}nxC#U|Dg*E27OYi2ozgzd4cB{+Robf%^xL*5Bg;?KiR+)ZDVOgE~o4Z_5ljLHz+hRG1>)3s8VfAjd*)}yzumr>X{I^;DVwvghZ54`>w4Y;|shWyZTU@wC`*B>O>(q@eh1nd(_+q2^WsNr7GKt3Djq~{f^6omi1;_U_uDG1*dS-jf(bvp<Z`#Hy-2h0uMG_e4S0o;8i1Ip<pt{Gcp6+z*Gv?@<EvGtdxwQO!shVxK=u2iU=&t#yNyd^vw+`2HPpW&{ellf?lkAPZ*S=+}IV1PnzWY*FZt9!yb=))Gnk}5gqq3?N-3KaH$@HOlIi1XUp^~nJ9ethbtaZ(WHf$0IOb7;KjX)5ek#)@5t5#KG4PeFj=eO#`1+L~&r@XeUfBK1(<J0FX>vxyDjoYj)4&Uu9zSd-$;fq{lW?vB2#K>io>2sL4DUeeKuvV-1NK=Wl7rSoJYVnzi-X!ZYKSllKy<JrnjaMdJwqxARb{X|un_A?eY8D6J>nA#3N;**P11(ini<v~w1?se_lDIL<CU-Wmazi5$-~z|ShUfr}26XWNfCQ=%3;>B02wEZ#0<8IF$&#|Y?KkFmxiI2XRyym)xV6@nx$3i5T+UP*!M5u?$*~DlMpQ<gqBZM^6lt15ESi|4q##0ziaMLG^&xpIWzXF*BbbuW>?H}1%YoGtIT3KEL_(3ZQYZ;hmLNV&ib|G(LZPTY07QhtD`7slM4`mO@(7SBka1AfpHhj2QU!fjv_23MSxB-x(#p7z5^92)bz)T|B0&v39T5}A(+SBEA|g-(QzQ{&9%P;<1T%iS&d7pPOjIfr5)XFhsb@FLO9s9;)opi7^`c>io}wv&Bm@iOAF-9sQCn-vH!Az^u5)|I)MKg3EcZ<;?MNAKH~VJn%wF>I1eGG~GkyOi&qPW(*4{mN*t6IviKnI>(|>+*es<^O9@lnzVp67tNuks&hh(xyKot!G;=?`@9TONmsY*H~N<1kX06;*31SfQ`zU<wNDHI|Wu?fvyJKbSZXD37qC1BKT$yDQi>damOnm|2ZK}$Qgb7D8`{ErG4QE&nXj^aT<Aqm0xUQ4PmXY+^pdXqZgnak$3@j4MC6+{D+kirBfWQ*fc&8f!s&eLp_JJ|vWE>PCqx_N0VfVU6H>*m<f@LgI~<5s8XRFlalAW~;uacGcKN-#>TR3ed>WVE(EHke>We5?(t+Ay6oR7&Nf;t>aMSlP&K9lrms=n^H*FjT`pk!!~u!zC@3SXfw8s*e!UqgYuKi^T+iL>3cV;cZ4y;-92g5=d&*RzFqoD4-P;3W_$B2M{YDxZVAYA6t9XeO6`<3yUYk{Y4p0M@DAj<71=4HE;9%-dpq6-Z@`wOfM`%n+zBo88XTj$s2d4s<<vOH}O4cyKh!kb-mKPVIk^f3=PhPg#t3E7TRr5ow}#C&G-79%@rgB<inn6{W!>2WOy^q`&~Qd`Rv>&FZ2B+S$5A~axyX=8s&aYvvTuyPWQUK?d$i5{x|B_@W^mr6rf>4qa4n2EnC0$ev#e1TkF&9ka+NXoTf*{LWU><BZFqc#)is(!NH+H00xJH<FS!ptrmTa<3nw4)wOd={l<Q747Ky%q2pd=J&Irj4bBHAgF^r=VyG~rAV~|<($Y6`-&s2~chhm5f4X~J=Q3ZFpMSe&?p^ynRdxUEG@Gk(itr#J(f~{5`?zKkxeW^r4Uu0&Z6gkjMn?e~jtz~+P5IZg{r1kiee36b)75?TwSUi5TmL`KaD3CQ)!*{2x_fiXce~p<XQJ0+Q0D3yE;bt*1T;2e_|x^*uIio4&T+oSufFfIzt=tU{gYbN*6f~jUu!S_T5!_!JBPjM_(eP;>_H9SWQd&OJ)*{#qk{kp8yp#rj70~A1;<8Z@~PT0S@W*8zSh^qmh<(sbMLY_fBc&5y>;LFkJmZlc4g+?a+m#Dv}RQZ#48}!vPDzz_1lArX#7xq&~1gET48r!h<bCtMTdt+#26RPDAR%Qp|N2h!_mR<Ncm(nHRf3@wPGoNRRu{DVT9FXT|Q7tR6$Ym1eVRLbTurEM+6WQ17QFl91@8`Qh`L8Wr3#sKv<y>CRXqR+U`n14=@K_u+*pk&J{h<zly3UHbx7qZep|xq^A{eD>2-vBYNe8nAZi>X|C)M6!91rwk+L>{#JF=TM1;Hk{`{X7Y}WDqi~65E>)&^K`H}4j?3CDK&<i=*=FXmB6{lr9Xdp;8P}Tv((@uPupmR4&Wf?lEmUuXa2DtHOPiNz18Eh%?z!}fVF+{)zXO3YD!M6Z(UKa%1+xK-yJ~3idyKieL}s+^35^%{K)!LRobKxBBsVYGCt~gByy{uMojhF{8ttz6|LtG+9X5r`7i{4hc4CN<o+R0dQHBtU%+GxB(N&Gjue0m#P!I6QUm<$Jg9_$N7b9_y0u3*XkgfQQf+_-6ijE_Sxt?<3-0><7EH)T~stiNQYx9WJ&OyHg>Fvkz!Gp`1q$MDO;&mAD<qX$#0Owl`FYD0?VstV5bmxQR@r#?3)j^Coz+H*5ldOg!%My}uQ;0)=1N1{~i3%4GyJ9JFk6Gr`o3WIhFb85wX~7#^t9v7Z67rd)pTU9$jHOzKG=7~e4O=fhX4y%xMdTw*DX5WNOC(rTjr(r5aao-NpGmZOR_#`FJ=@3QB1PMn5=D5JSNEEEJEU~-CvQIB8tgk?B3C*V#$YABZh!A(bsx>WLaT<PH{9Or$b5`t$SD~69c0|}Vq{bJN-sgCa+6yFx}yJaxFoO4%2L|1w%Zk-SVVPL5~tKK^mIQ}c+qcBj^Nr)O$<k|B5#%Aq;vS3!;xM3AT45A`>Ns466jy~70Hl*YU6^P+{{dU$TM)+!QppAZaL9Dsa$#8GAH0<xCFBfEJYR=QUx(JkGF&AI##=+x%SA(Q>f^pn0W<d4%uK}8fug@2tjit3o06bH@WUCg1$*T6o#E>1a_jN0SzaJ5Nt>u9b}5J^R=L~F(W&~g-#PxCaS`C00QtP>#9ND8y61qx0LpK=N7^<L%=pv$b*5MFH%p&hEp8fVX!1O9!@ddw%=`PsJ7Xs3O$#FUsS=~t^Ye=3OvYD_8?jN%H{%Q$OGqD^a@GtM)|4(Pg8Td!;*MsvMcw{=(8zTCH9Z(X9m8t%X>JnfXCzlB~O%HAm<}0+=HNMxp*$I*ExR_>LLG{;1wIviDP2>P!T6@44%2-uM6dEb-JHQD}{g>jo8f%D|S!geW?eZeP>S>9#E_64zSv~<6K(dORe`-J&nk)Hv>4)&k+zL75AC_ohnNEo4R5Nl7EOi9ASd=%~aa_oToCx7NVZs33&5noBS)dRd3b!*rutZik<|0kft%10V(WySqpWUjyuiq%#Fr699QkCb(P7>Ick#Ma8_<b?VIyIC$*OK=!;7zI;-Bow_B}r#c$+9k07?KsvY;~ybKOKk38iIr#b!>{<j)Qr-70Qa2E3W?nzD|m(I{L?4r9P?J?W|i{K54&+rMH<_eEAb)W;qh7{DP8r}@lUg2=}wc>r~;NtKb|MWDt4N6;B#4r_?iLa0aHVUD(PDPqsoLR|QOJX7*%q479TmE;BT?C4%lo}%0P@{+0<IFhJj$%tcMa+a0F-r$HlOq6mFJuc}pg9lc+L5!mahY~D(Sz(kjW`)o!+;N((gw-sjuy`uyhcPfbeE*%Ct}MjA|(7CokPM`Ce4c^P9-?WH8ZRQ>CA>)ZC@d)LwIiU^zgTtU(<#?>5QpBWeh#_J8+|rlmB<Ec$WeEJe0}^GgZ%8ChlMr5&P4hBAzU)3hAC5rA$h>WWLF_3BHsIif*K`ZNhQPynHhQ#)lZofxl+UxS{P^ir}W2d5!!L6~%zicpN0Ewjd!C)7ajL$!ue2dx$#26fH?OhHN6Ar%w7e9g^xRx0R%W8z8fD^CS=;u&k*FZQ%qxr|Iwpob^X&E(Fq<5!$WxEp5(xnd^c%U7@dPf)EDCQZzH@RZfLT)`Te?0vc<eTxLTCG>y(vT1Ni97-f2wK^ACNrlTQ=WY!FBFPfgD4Osv@DDNdKs{Po_XiS}A-s!Zf)YVEfBhnTg;zr<7XDkp=NGBOV#$vFvM7&yU1w#&Q1zBvG;TeQzw8yezba-xO=~NuYr12*WClTWxe-u(|ZG?Dt=*283*VBo^up9Y10@oNL6<fnymOfk>@s3VsnfWy@x=8NG`-z4#n7lH718v_eo+$#|4`2I64(z1xBdwy3DyLFRx*hR5SLJG)tva`yVm}L5oO^jR0NGzsG^O+tkg>?hbq+O@(KDOSU^0mZeM=S)r37L!m<o7JvzOXILm0z;>Va*)mKQg034Ns`s|y$av6l^pc#;0T+3Gyo2VZ5z9AOY4*}ENDAmP!1%<|`v!X8!t0w^(^4}=Ow(TLeaE>0B!@?E3_WMXG&?1U&;wa<gA0~#N;-iam!nNa-1Sr5Tv{-K*+OJzb+L2AgcQ=6djW!buJLg<>L2{}$p#Ed<lDWvK`W=AaiwHZTq_&3+yf?vwjmzJ@aPgrfe*j3wK1vjK!*J*(msxw-C2-k-!dxz7b9_M|U)j+EaNlqAz0Kq7s!+V4E4*^GRv`sxJ2{(Ne+)kl?bMJ(l{(Y@1`!*ir29O}$`x^Uf?LuoBrFt5`SbN}L0TfRP!u9wQD}0nzFzN<CX;^@8X5GIDp|OAXgrPMIgla7>=zn7nU9vnf$_L_xR&X<Sxgw%%76@DZL{zMZfnG*WDuzMiy!Sr$=WI;)zmc#o1R6`DM%&xdG3&4ZXDxYw(h)Ea{TK}!ri_%6fMTt2T6<dr%fvaGJeK-S7O$owJCu2d00C_u-hBz;q^EPjYbSk`TGaRdTZ1UJpNquR^W|Ba+W;@=wli!}CCBA)A<65-n?o}99PyJX<mNX?h{A-Ga^!Qg`;J20v~t(PW-<bLjEc-As#-hOk%R2A5coTx(5iOeNfZ2Nu&l_&O=gbk>i{E0q}4}N{Shg`_)Ac!XfM^%0{D%EMmPHt8bJmBp6(^SV>kmn<laFEe#@`H(zT5{({TT8tq%YKd4sgg#R~wd9awBgO(88bit21<i8y}P(?5&vDekyZeVPRyRDnW4@ggWQTdgM!1ctTa_Ue%XKRjJ-yTu1YMfv`Lvx*aqb%Y$bTa6W%B)z0vAfI#Zf6bM3UXsmv*Z%@nj(s1n!AuDoXFR0~pOA1azx26}t=%&sy(9TwgXHeIyFY&<=O?vyE^$g5M<>0U5VaT#1x1dLDs@(B)adc*D8!SeLS-4`t%;8!?FQs>(TNKC!q!0!I73k$7Pm+Lf0*~9iL2EsT@GSQUcn(kkMbILZBnTzGE+*LN-dBA64W%b?LmbimapkCaK)Q;WO-d%0D2b*2*Ac0n=)gE0&!TIQ~?A$cN%e)+V}JMYkpU7m?~&x@v+wg?$;9l)}F#sg`obJa~XZMFnE54>}5_n&9*uee2P0S$aR3Klp3#L%Sil3-7>&y@Q>cD*>MN8iEio@2A3lM-?i}owX5s0x(1}JWAyL$VD0RY<m6%#0=@34KC{!s9uykCBI+_O(zXS1O=-2bDSjOBlo5_tjk;KT0a5l(MyhWMj2}pMd$WTY=4=TZR1}5W;){{>dzXvi%YBG>NVQ)7HL$xcMFNE65i}zg{=&Mq-x4vaXnK24TNO-Pw1}i_+^;Nqi(s`>F8a`r2BT1~BkcxcbIXf?5{$u;3{1uWPrbT@(5`%?mJLx`-&&2l?MI2Z@=Oe326|I1P6xeoIa~ox<54L+*G1gkag-fMM>|OG_j7;>v>P>R6X_SWy>!vWH1}h3=8P5Cd8~@i+EH~V0XCjUt%<~9Q-#q{{}5Pk55XJxT7d7QmM;O0{TDl%=hb8rLqlUDN{Rik*h=CWJ_?rPgUII>uB%?>`J5pWL!)%2WPvA=2nt!G1TRR51QZelNsxj-+i|<%^9%GDHGtqkhSjzRFKX2;El7qOil5w}belcL5HO+e>Y_+l8WS(dP}h9f(W1~DHU2*_$tn(kiTm1*C1!SAp1p>|*MZECz5i+S@_F#_LIR_ifNxq<VF8YNsnGBr<G88QBxOYS37<1+oP7sgOw(i+$nE&8-P`wajcI^%?8EWP1$J3&O=A;tF=e&|zg0-XLEXf-)>@JYz@<U1U5cPmzqSls-X`xa?dLl_sRkW>+`|p>1xk5c^XLrC?o{JFT@fs4@a26EHx?xSM}xnmgl(Qxl*zDw<=<g3&4b}n^F)T(fgPN2{0N1h3|g_aI{pui7!-QCNc!#Lq7Oe$>oF{3L2yAXpdfAcQ|##mLqe`Gu|%e7Rs1^;{zxwA^5gz;Y=JsUUVx*15)EC2q1d)(n9pQRb&NuZ%=Av4Vd0oTQt>6LmB!3rWcN)4e^Kx*P`gYAM3AsK@8L-}I)Ipef9>w4e3MJ`_0Ebm7Cc1|uaeomBY50G3r-K+zAqSh_>g{E=XVElUWXwid$8xCMa=VHc;Nsn&F>=nqj&-@Kz&F5Zsje;w>t@Gz!)N~f&c`_3jQaiA_W|c9UFk;0I*@KYdTf;vbo-l45S?HLLOYz0t<ppS<cHp+&93bEG~&v<5@{CP02#&|H%Z6U{16g%gC<N6#wcO$K{?KBs{3sZ;mnnA1??ui%~dj#e^Ok|A_Hx_$h7D=*n#T#yEQ>jmmC%23L-Fa^H(a!f9?vD}=|5*-RA2gQ#;q2<<t}(08JzkJ?}REXLV>1V>lqX=O3i2pl!&n%YzZ;K#5a09K8qh`Y5RctMA288>5!dq5h(SXfhOZ_ih%LV_rrr!}bnwpj@j?Q78az&pte|4<6-8_uX;Ne}!css9Ssu+nOhV#mf3D8b!Akmm(hzt=oM9E!qgAq9NtSO?3`9Lp}G13Ma#IM(BN2;Sm<dm(?F3>(wxXPZ^7kAO-Nb&m$nB%#?E6h;i;U1*F}FW82isH>@xmMVt{uW}J-X3r``{B%JCp+#|qbb%6Pauuc^R^aEth<m{3ZTr14-4LY4cRL-|hDH&`bfs?9Os4)tL0|Dz94l)0>mErUTl-5nZu&e1_V>`-kkdfIdI+$F4jjDe%3aUTNyPQ=lq^K+8^9#NZm)u3%?^X(=rusa`IjAVon(_P8qmv%TQq<JHx>=a706Z5AOS-nMZ?NM8lqomz|2Nhr9mKOYbXs`QE7l_00t<mKiLO5DJ0{p0a68&GaVG^h%WGnu##plgR??|Vg8)$d!A30*$gn`i-(r4+pc$9EV2INr1r(I{T^uwAB!1{q!%#`(LeelHUZmUFc&(gom3@75%3(hN0+$La^#D)Wo>RkZWm=D)M($1u&F6?s`zH=>c-78$<bJYbk7_3B=?S>pSkw}Nz6S@o7}UJR(QieVH<7ZC=FF`ecyEfiy!eUDR6qPzB#s{b_9mW?Y96MjazRvU4f2W2sZvZ8Ck6M3yBXOM4&v<u**QBM5D{~cK0qmS@@$Hhw)b~Re4^6f7(dxzAcm#=b^C!>0ZFf2k-Y;Yb@<0D`E)|+~l5Y29ICwO{pz^;E+u~+sqV@eoxqKOn6<By(hza<H&teQ&-QIzg^(ME3H_@`McKUH~#Rd)7;aGaMSe319w+mb*QrYN`Eh);L9C}6C>P-E`uyl*I)s%>?)xFIK5-vpUY@ht<7PsAp;RO!51PjGE?{PftbrOjoQ(SJ{0H-r#Gpr#k#MHmIcNWIGyoalz~E+>Nx;vVXI16!j!tM6cz^ldPs}1jIM!URZGrnu_tx11j76wb10%7I^0D-dOqw%M3Hb@W&r|w3H&sX1l&disxc&qPW%rFov6g!CJ@lBkouK}J&Xbr-Uh2l0tF;lH?d2dvs6&~+G`5=MHD8KAAfpyI_i)|W>}BjW}N?!c<WeAkUS{vcM{3{PLq5h3BUq%Ow?6vQHQhyj+15_UswNGTUB^y2!Ib8j6V5w{)&}C)Km8#dmf4y?c#IvWYm`NK_zDN)Iw3*#PNW*Ngj-t7z#`5VlEUWM9P<N>lD$_!HB`A)UfTHVaqr|g7*dCY3Nozuo!BZ(7cKC>_;;6;(XuK;Z{zj=QDzWC80PHvkoB;LHGNQ{C7aoWL0Web-;GF78b%ybo9@q|Di}~xr+svwZ%u0e_sfj9`g75c4LZ9=i5d8!rv27hUgfWaTk~$xbgz476Zz{UTyX*VkTBKm8cK9@*y2~CMmhgLX3N0OP)DA$4wtTjT9799<oKeZt?v~QgrS0QfN>>c5DXV;~yuiRH=Fk;Y^MU>Ce)SOHJTe8555aia)LhvSK&`UNF~Uu09qUAzSesykWtcC{_-{H!g2#3QG*ZVGW8*afps_oD}cBnfIq9PaXzYwSQ%ibF-AVE>l(uYn%w%$7v$G%-(QY()~4n=S!}a=*2Sg>@Jd~-2%ivb6#4|?wtgzD0&RI5qA`kSj)f6#2dOCylB^AOW`Ni-k<&~I~6%&b?7XTN9i<}k5Lh8q@0M&Yz9RSvsSD4E@i#Xsm*fh(nJ^5YqQ*Bv%Z*dATe!o9x>8yItFJ(crve8a4OCx@7OKT@msMpwBub~T<rimM}Gn$TCt}<>DApIM3ztage{8424p)U%+$cipKj<kr?5_mv8!&wbQc8t)CBM(;<vi!Ww4=gBF^>*lYPXLw&QXmHSv7-h;ORdG5eeU@1Mu;5$>u<4oixnqkONO!eEh+M74l#XwW9>gHQQJ4bPBzL`lJgLTF>2$Ye=J&JY6l%#7elGUE5bImNDNIJz$FAUujd<3kNyL6IFGYifAIK&f^DVGo0}rEQz)FN@XJE_y~%#t*a^$#;Ps_shA}qg5{p5-vl*fO&(FpdK;O(3JCKDA!d(yaVqRpjA%!0*ZpRJ1K)<jIx?OR<B>xoV75l=gYR@PtR}1xA_LY-M!&*fuEklyrMS1*(co|Ay{`o4E9n8^;QXt6eJXqTQ&q0&s@t0>O>O^5I>-BF6j$5++2$cv{=Mi<&Mg52YxJUyyz+yz8;YIoA>QR`!+zqF$tW~27>1hFNVCmfzawe4iO6o>LxilZ^$zZi69c}VL1eX@5~7gImHJ+MW6w$fDA&_K&YUYQ7mV`##DoI%xu|d;`=RwDyk4BOz=am{*ZcX(1@JySd4*Bx<|_C*?JOhWD}S?1_s(avJ9NlEK}I1?}5mR!SKMBT*LKct=g}r0KHcsiHXj8yjhYt09c+SIQaoMit}p1s|;g5k*xsf2Mok|iwinsG@2o9cnildN0nMW13L{UWMyl}IvnW0R`7T#vMF9;vrWw~Q8c3P;yBO10>u}a1WJCLatPrNx*FM)0@eEmK!ny<<RJC;QPTyhhj;*y(2hSqR9|yM!Z~BC^iAcVjYQ@cE(jta$D%@J)AUoKmZ;WGNFLX`X&#LcobB%z5jzC?d_Heeq>Wnl0s$7I)K{#0DVl_Ys0ghfoU;dj`pQdrHX85Ae6Hv#lqLz4`-P77UjPL(Of8moY+fO(RTQ;+A#ZB;xj>Oe40?fzyocKEEp}`e8~^<B1slW{)VX4G2Q|UoBKUC&>vRD}{&ceGi|lqSKSj6e2kQAXr^EjKX^?%Pi?6sV-^*OI<_<|>VH`MB$fgg)K`NN=#!}rt!9=I=kU1n*yELIXQj>s}nrTP=r%uBZK$%fp691b92YpU@C!5zI<frLdv7P&Iy(p;=P8cxz!&a2PT<f_FJZVyTan+BQbR>H)Gr#PEuVa%A6)|hF>cVKoyw&6g?~n9M?O`x+L}hR>R})nkh7&qCg(uRJph%}%py0;_N>2Rf>ZZi@4q_C&Z8af~!(23B$+DA<Sru>y%<xoNg5m=&m%#Mz)>shyKd1S{guUpi_?(Lyzrr2YPYzQarZw@TJX3fD(O_ZvbT@P$H(-P>qkIr76?Npn0WK*1F4{Ke%g39u94zg7SeSRJ(K}!Rj!}vH)pc7q<pn)>pQ;V76Pt1z<N(ZXH<0}hH$97t&xoF^6(HXo*jtrWqSz!ie+FzC#`|xRV6SPCFPu&w(3#=tSp3QWz~J|pZw_Gs&F7cQhVk?HpmxKC?SL)xjXlnSq!-^GeN2k|O&*C2w(icLmO7b^%<>($N_qey)-tYar<hiphFAjHt|W1Ra|~|1s?5suPZc&W<onC;!d92xWD#ZHvON5RtcV+^f7I{}6?Dp|iBR2*jH=4b0Ru3)MENVv6?hQ?z+jqA7#z0&1#%pI|1Ic+zPV4nv6imGU67Tf|2H;xS81W;)xNg2@6tmm4|iXY4$*~I>r07rus!Q;vSA%w8M@>a0@XCcQ~_H%91EkfcuMHWkTeV7)}1_`vjI7Ej38wgS`D6>Qg0FOF+REmr%Bg84#t1n9ExTb8&sVYZPkMBsUn%IQR^X<TCfM<H+jU>Od6ou5JLAao*&d_sjXaLrKVeRI&}`g1Fez{J@_uae;f?Y`^f!;F6YjCnNwmhjkdHz93F9oti~bK_={}PUngb=>_Eq0<Z7W10&=rCnK6j@19+1<Kqpteft?`ho>i)F$N>>v%EGByF!U!?oV#eO9a;C}0{=OVdIc2fdGic#SoL*)(xGJ)HYH;GlEH&Szj2Aenz<f=DQjeT6IlpL=5tfzLYGebFmLrzJmdA8TGxSh>Iwd4pKUPJ1X7X(q%s<MplNvm@oH~jqau113)bChT4ZhMYXY%Sbq~b5LiUylLOigH+)Phc9-|J<H(h&Q0{9R{h2I+f@n3a5i(O;Ykz+^%7TRFGU2`AT1IeRSv}yDiPIaHX1{YTJ52G1HtVB^ndT?XjtZd1;-V1Gjfa(|r|BnS#_M89;xqj$NRRYSEk3whw<$-|Q!yM+mW8~p2F?4;yUc7Tz_%U_6m0$rRPy~}fV>DMcNeVtS^}5{povQ5u$Ky17-4Plds#tSnrl-5lq3=nfbR-B(!n@_LkMX~|L2JZh{yxs^HA<Hi@g?V%9L=fw*rFLuA-y;IFeW3giQ_&b)!P}E;#QgEx}bkO01)$nCH3N_Rz1+q4pSzt(A<7WK6Fl?$R{*E{7R+yKr4zI21>&iW1!KQkFh5@<sF|1_*kg~^&=0?UFJ!le?<qwp1C2{%n{#)CO}l9DFLTM0e9FsWn@FR>4+IeI8ck8eAJC&r#;3WgO0)aSCU`{8)IX5m3W2|v=b6X6c~UI6tFqZO4NvBye!J2&~&))uus!yKbOqo6PB_0NMknBwpl9*nIT*k2(ReaCF4&ticJ3>)(9Ln7del82^Hx3-ALeh3~(k~(3!+L%F0!Ohhx2(bW9ooOEwkbm?32V;N$Q^`e_yh%#`@h*DrmDp<$xBqu0%8KoKia$$HjI7F>>9@y(W(*sZPsaE@2P0*EM^B}Fp+OFC{f5^8-Q`}{E`W8)9%8&|RB?F^S-Km149V){<|Yna<l3V30?6oAV5A&+DE?3?>Ii9BxVk3ZwdgvbaDZY{=+S%$y1GGMv3tK^ML0O}cBeOgC2I4VfYjckEhBQCw{Y<{JOeYjKzjSV;c=FsI~4nFC%8w3nM%%Q_C$-h3f3h*&TD#H-8is6mYUOg6WNE6|aAQ~TMB$8-{5!n22kuB;`;RGu7n-P!Z7`V2@xRbGQk<X~zh=Mt>kRGhBc6$uwYaK<7&Zf;MyL{!`{lPuE79`O_@XeA`eR?B0CUeuzQo`YZRclMn<UZqIzqKtDnDnh+dLer{wtdDFGV(Pb9VcqrM|swqs&h$Peq@u-#wXN+;rmDn2uw;sZJYGBc<@%K@P9Hk%&)Y};oUXLRnE6&2Mka`g%APsvTYCg+Eg9TW2}i-*HWa9)mug0rnbw`ljxG?u$qVxU?$AGRvB`YyS5wAQLeEAL$S*jiyQ&e7q~oIR!Ja?{=OEC@h+8u?%F0?N%PPx0{0iJLLwGAY@dow-rt_`Zjo^hc?AE%ux(Ns_t5uDCvbdq5nw?=NCNLJ@67#gpG8Pw<!{zZ{v<_PV|^od3&a37+Gkn(?=TcRH%FIU<i2a|uDVGL+&UK{m_k345Xb)Z*<b|<@r1aJY-5y!?=<JHnU+cX0t4Pl8Q}*v?>*KOSmujeHY~O;pwGxP13|6;umCc^0$u4KIQs9#(Ee31rSbN1#;BzkSQKi3MKS>b1Dz3k@!>&t_k8T4!2(gy6PTlZ_<Qv#mn&Syzq4O;CA|zTwNTa#3g5vx`vp_Vj86hH=CluzBd`xv>=#<8^be7Z9>w)o_{Kw5J)e@d23?V*&XQ)-U3Bl2l--!haie)cIVMv^n4FJJ97yCr9-sI}J|&s}a}#yBzg(?`9QOrN)Pc8=StLnSg3$su=Cn~4fLhk^x@?1TuEVrroGHz@_ewW8GE-WT-3?QskI@X2OrIlKfy<@0eVp8V9rhjy@`1cg&I|W?<G3>g^0Il#*7vG;NZ6~?nBRgYq=$FHLpfVc@_BOKSSjlb!<Qh%CGbcoGKiU$wA<_7<_+o!z1nqibG+4YBeQI_vP9=Odck+n6Wt=Tk8h4Vtkl6n22QM&@~F3pV}3B;3(l8kbriVNM%Hx@NXUG|1kEfSx$Alty~{wAp#&av%+Owovo$`r@05S|rHVI<6CRElCh45T{i>;wX--M>nV%%)F7TFo42R=D!M9ASiO6LOW<KU*+kvq9Y)pPnQvc|_hraq+Z9ArJYc2kb?3dVCVZ)laksVwNl<Kp+Hj=WdYaYBT1qAqXCV@YYtMn_bNTWy9ppr}klP*e$M+(`8wyHGfU<@&Wi3-XKr7Be;j?`kiq1?KPfIF$nu5g7#coI5=U7bcHHf55s1@%c~6m1J9rEMYWjtJJibMPGtqvNxrXS0sbnxjZN9PNggIe14;W7mhH??=htZ$+Um+3|kmA&2(A5Ju~smADl@YuOf@3hx0LDSD1ikE@6GChXIug=U6QWtwhUoWd{KZAS+Yz-Ds7xl&;VfkXf5C%ux+dx{<PuQKJou4=@`5ccP2k@UUGj)|Umd;M|`Jt#uwT29CCTDFuU@6@i%S$$Z1gG=<xMeIYY5Q|TAqfOHwuMb5rA-$M%YRrBBzK?BzJ*z+s%`xLVj|Me#c@z*6;2Ice=pvbb9_=zv$Rjpl`Ie{RRSmhbgjgDdG14c6=c0^u+qg{fPbb?fqP}5fQmWBUgoSJ0TFqW+n&>r%>S=qe=a2&yroqj<;Vfk@3VL3CIj?23P<(gz-xt3&{i9gpgnI4g>-_2yB7@WzB0L7Th-AW5epgAwt}fYxZDR=fzlO?BLoVwo$_-0D9Rihk!lwE~e$B7<l0b(FK@IZSW)VIL#pG~05QzBy%oJ@!3CsVNB6z!L(b{w?P#{R$rdB`>0=UTpJ&1o(n%9RrNH&6n!{v|7lr9h&DH)ZR6f~UDR){r{@=VCYRs5%_*j0_sdr`-`eC(1Z8J&QI!$)ClK5!`I<m|~4DS)vUj3gzDc`YsA+;_q?g0?`4g&L*#_RI_F71m^zd2+?^U*0*hLjV*m)TX5%H-4RG8z_dlB@Jo8p8#<eCrMzqA^~WG?Rjgn{-N=tBuV<=LK}?{@i43`#Xj$G-{gGn1`XPGVr=I#$rtUJWuG#+rVwJ(6c}tVib+x+vL16)MK1Q#`F^aMoj~U^-soCt&Pg_OzIIMJ`deY3t#Mhkc=~!cj1YJFc#J=fI3Ll?hJh`iGF+wl&E38}A{i`<5Ng_l+E%FZEQU&u2ebA1Kvjd@PRH4bawfhtes<xGZy*RKNWIdhLizlIo1pk55bUBX#;&jbEdmV^Vq+RBtSz@xvsphoDDZvhbSywzG#R8f&ZXhxRJuao#eeOXFa;fPbOqkMDr&xl2m-gV(0pwGG)d;LqLE6+JI%e*oals+qOB}|SrCRkvm0n$axVWF?J=TD7&Ca*L$*B=5MZcFdg9Js*l9&z9iY><z)ip@MSl8-k=T)^axu8T@<)72?}cGdc}ZErG**oK*hR$m2e@U8$CSujI}ySRCvxpV*q_h3CX7(p`NDoKp_3`cI<hpz>XGm7(C-Z}ghRWzoD8z#%Sl-Y62wz-jjz4FEpJO;p#_c%v;+5PC5!u5Lt{F^ne0genq;eFu0bMiwye>ooCmH{2EQ9k9eFkwL&ZfcN+U1tMFQWPFUnn$@)PO1!CIfw`Hw9PFNWIO_C7&C;?*cHOjD<g#vVe&Xr=C<n@>~V;$Oi!E`=S|W?@vOb@B3L0u?)G3#rZuYTc)uC=fX_kVzEF(c#VNb}IJ*2PqC|oOB<z0_lIF^>H-x83xqEEBuAEwbR3_n37p%>$Q3?&FgElisX(FwV=G9k!VB@IHSN8k%MQi5RvabAkl2>Pvkb5u=-Yb?tjHu2T%&X%zUKt(cmjiw<Popi=yCH5RZ>N1_|pKtpF|yXb~A94ocio3WRXp-_Z8&n?<zLKbC3*=Nh0fWrj-YUg9NiR%WG4=tb#!XDpO&Yz@Q5!dFf{5)9KeUaRvqPD|@?<BB*7JEogJh9cd&^s&eIK!r4b6I_@jFWLig8{lqMlm>sz+1Lj5XXV99F~2ex04BuO2D3cvd$zacN8C*%f<klyp_Gv<?8{of+!3HJB=eAww+=M|V$OLD+&)aIGO&VUc$SJ#v2tQW%#p&)ut(N5e5AQSS=!P=|M;fg)X=DoETenyP%>THpMYf2g9eQRSTS*?7wkysPo8)g#IXUJ9)BKX+K5QqQPFs?ola|^p>2U8T!FOa{u|)}D&qfxn1wu|3zV%0K$eN3z+SHUlB$6rxAaJxnERURJ1M`9hNz&S!*8HoDar+aJC*d7PZl)7UL0A12K&$B|0$u@!~*KSf{g6Oo2vi7d_8SV<yEoCdMK>CS<Y5TO3>7S2yX5-v%5<!5R~Mx=v*XSqEhvW)~lp-J6x(=*;FxzkhkdoXSnnTFjSXY$Im^Fi)7wD!Fd$F2MnO<c(|~Yv+F_AOV1lq3X=xf8E>$)3|gt?gCPb99>T1dQcy`WakHMj6uxvBmyKe)(E<6v7)Pg2zM$oM9%kFfsyK<30~}n-sa)2{HqOWOGf-shS_DGMQftTvIGYCxt<zyb22%!G2IvBpQ-)rk%C(6tia~f`?s_?Ilf#|2IGI<l9ZGlge$xFD2!Fr@@<mi3#w(`*5h-~JhBRED%xbXe0H&4^uo-jq7~9z9!>AWd6iyGl*#~T?P)|8{jxH^e<U%MEWRb=_Ys9cv7HiyG*Fdp?ZBRRG7&(YT{ApYbNi1djv+0N7H<zePTg5CJ*3hZZm?4e`;>(uh4f2ol?~}qIZA(oYs=2vD9`}e{Q|7JrN6^KC%d8tSO%MZnCAeWB=;aEhgO1GpIZP6=%VDkX!?hSMOum1DqlL>B8_Dc`{2ydpEksGF;o;Q_Dy35WP8i7|NN!;25PJ9}JDtT#T)o_m76)@jek@1?&Oz<1+ttzE%a=}_$muGm5ojb#W<OnBp>;FgsFr=23j<)=h{TOfPP=OPA5h14N@4m_A$J?3u1>2+BYQ)$F|tiQxcl}qPhidhB9K!Vh3X92CFRAkU^g>Z2Y*N*p7JEODc7w0j9Z9FBle#@a86jq$u$5Y115xVMQ{IP{vlCPfOeIpeIwiutqnv}MDz$||FBd0AWILGUMR0@?ArdYJp((N?_4Qc`3HVEsF8wxfIao*76|RSmIx}3;IHO^IQwRI!MervTr@_GqA?B1xe%n8sHWv3tb!^xq<8tfw$dx=U^)-0LFJC43Yp0^b#O!2W8a{!Dpn~Dpf;v^iQr$C%^8I$$^46nb}?s-SZ-!1hXd6!I<UH7KDj>}Ff<U+bwtu$h~u*-|Jys3F3VVs#_=s!P*gqt8%ZlSp5l?F)V6G1?tafo`pt`1kI2|hQKr1Bq-JK7C`;^*K$`~C{rM3zR_el2C1~Lcatx$8#2!%vy(b2`*g=6^9KS5RDRYG>?eKXrRO~>-Nr|>2oI(N2$tHkN&V$MSO`vE~%W4Y`!cIunF$}OXY~b!ao2pOgCab{VwJcm)Dm~>SF`w`le6Gl5{4d*9*wyISHNUqugSg^diy3d|3nwfT+|%5auU?1xGaC=1b}av1ITuS_#7Mt%qr90+#04q~>60aybkF{7AU{~2MI9!?5zk;jgxJHf8GoTmx(_9aB?2;VvmvkUc?t|rO;XzeO5$%znyPZVk)24Y*HzQeOfA-i*znJAfKmY(X)K7e2Hia*!{)~^;ZeHGp0YCEa|Mr&ak7W%Hk;x>p?&F<>_G$fdUk?FtpKDTd36EUk0uGgc*z=V0NgiNHvr2AsGNt-3Sj!Y_}`!}znRt(=;eJjkP@xIKl>$cTCw^g?eX&sA_I27-MVbm0G7>KJa^(SRK|G$)dl)4=HOKj5B5)`!}ExIZB0`p1|3lE2ZGejX*Y0b=k_#yaZuo9gd5k`65U7Ql)}dfs!HCq67CbtPoT@Lcz(;}nayVgN@3Dd=!<vOq7uX`-B;<irX?<3K-i(-bjB<i=sZxAh9~82wD7>>I<AXbh@<P+ji##620Fh+`>N3bKIYTd5b%wVRrNLcyCJ>D%1h)4BJH#WRMMk{O?&OZKTrmrS=8{v-QfyB&=6~Z9#f*XgQoM5tcpbo92AZ7q6HU!KGfIu`%w}H*PfUik^r)6)J5{ai*~~n?MkdDQ_&11Atn)dZA`@s$o{%x%d<TWu}@|XTZp7k<Mzj*0&+EnrQ}(z(1sRfm^4c%+gK581#=5+0ig^87wDu)GkWbG<#W{oXA8tQH-HvcK_(9)%R?_afLw4t#3?!ahe2Z{Q%g1t#QY1|hYQ$uXldnyz9$iYmRYNERzZtn^hA|zymI=*L7hvFjB8e)Lhv5v1o5BJ6sLBB_L((yI)2x3b?*p<@+9Ew18?c5<9HZ2fvz2(lbL7j!T(c9`|t{=99s>A2Ql+qmXTYpI-8m*?<BsbJ4s>ihBsqPZ_Cv_#v-E7VJH;P7;x3EaGo7Nx<hkVgc(bPGNo<|j+Hu{bt{(IpNWzm=w&7%+kvu{cI%BM&Aj$Z$6pz@++g4Jk{%AoX(KikACgGs!`J{%NO)Q!!+F2C7<kwy<*}UWKWCg{C9c{su|k|}dn2igKowKq&J0Uv&!%w%_K|}o0xaImWG<>?%8mS8MfPPk5ZElfHhj~!NC4MpT4<n&`@PCxyMOLFr@q=>K036dNE1@28Rn4ZkYbn-w>clYuR|$ynPd<kkFo62Q)l>G9wmcBb_R$-Lx`60-T|1Lp6SJ=Cpbg`cy=aN4M_Az%^=lahzYCS;EH^kY^VJWK5Xv-7LQYtt14pC*{ggSfpMp(>ILq=gLLTLrlC{}>mvtTasHP2p-u7xRX58s6`(}01)+QgI5hxapju*NY@!o=DGW{rU;_{?6<ZBzrX!(<bkImGOiBmcplY=~HQOHs;>8fhpd9vRo(e=?F&ljT^(UR`>VQHMK<7K+i^be_$rcyjK8WJ1js1g1-Ra?@V<k5%9kSWphHv~ZcuvZk*M~=<j!)iVlzb1+1Um50U%R*!L)=tv{(xu4(2xL$YFNoFSCy88w~Q4Sgt=;P{&1|{1t%geqkbQ2B^<SP8UTgEVl>%vs}(wQc*EKTVmM6J?~ah@#20*UpWLY=rW1H>N^W&QbzMk5lnN(Zd2S*55c&)x3e05!$-ni=?m-mm;`}8(hj-k*OJ;McESC>;@S`CDM-K65oHKrb2?drZu$x@N<DE~Tg@92RUcnqL;Hj*Ev_5(Q#~Be#c*YCDF(}n&cTfm@3=m~ep1H%5JqPmuVc)S40C6I^Q2K<r&!2lMw!b9+{76o&Rwu|8EEmHn`5VR|+JHIV@lo`+qh-Jwm$c8r)Cw|G7=$!GrV0RSr{WE<nxEM~6-M@Q@f8n0iiT)jNMk&vWTxe;BZlHOofJE&egHVswzyUifD_9QY|-R^c2n`K{97WqQN=@X8WAJVBjhNJTYOr_NV0%-Ml9)H=vBfHLEELf>IFOZL`j7Q-OSz;@!&eR2G<v@OeB@z4?pOphwjqxs$6b6zU=z65JfaJIjyfnEL4VYUmX5qNIiC{&=r#Q9VgUg42$tH$GLV@`u=+Dc8ek$4_W1Cid2#${!FJj1{YibCBTj#u#-qFzEMk__`PcF_f<b-Vt>wC01xQGuRGx^bL)WW2S2y3fgRO4XnL=68}*@SXj`9GveMK&P4aD{IJW%yR_BwuO#<Od>Z(|efJ1IhUCC^t;k4iO6HjemZ%XzcBlZ3;fIJQYcrF~6vYMwQvLRi$$`GIQ?0kg3-JrV;^u9LtP^rsmcU~$~iym}uy^{cRx_+xRy_GxU4q@d3tIG?TLY%leD6KWcM-A)7+LO8sTF88|42GXL11oFvm}!q)ghToRQvcKv>fRo=Ed9DsL(UxoVlz#R<|l-1S5GB0o$ZeKO!#&UnuG2XYz`+gAuLcL>F3fPs!D*Id7)Ecqy^`<%mC_;Hn4@7@rCs*MVnp8p-UF!mR+LBw4vm9+a==|OhYvO2vxgr1*NFSFbTn;B^CVj4G@<=x`0pkcmXzycAV(ik9t20$nR9EOer3p3#!_A2^epop%uBYNPSOSdjC5UA)%4>31{eIO^a&3RW>|Dhv#DigR^Lr`C!7f8BE<Dtgj&H5NRvc2innpg~SfZJ?k@rA^65%T=>YizGf}7Y~uw!|07#rwDhG3?p;n86|qsY8WW2oCitJ{suvZg-TpljbI6*;%nF1pa%#^Srpw+<a8!)91=&r8VDBqtp~q|Rz$BkkClGPu3SHSF!O`48oG^T^3#lKMTLGpxxyGx%|K54cay$9?@A1ClcETjLTD;9~%k;f!$?GW5_VpKKI<!*oN!G-aybGP?W5*<%jGjQ!B9-x0l$v%0+hdtuQ2o~FGBc!*|8K4J&Rk%InI`i{Wk`SKwWt|0bDQQMXkFp<7^2OpED@GBr2b8fxtEml@Qu?|+D+3_uJ(vLFp$>u54~w&esH{CREtaHkD#_t9@O|1AL+VDDT(ifw`7>2hwc%gD9>}psO=A>XIkknb?4_Hp^+sHF0sMDw&&L}uV5_6D2L$mqE$&0Nq!5V5TCh=zGC6>r=%y$TD49lLB?pLkRTs|+gXlQq22qIb*Z#FZWIzFU7NrIE&DBN8@>21ocUiQZZ?QAIA1t;2+fJ@rM`G06ZR8h^jt7SyCZg(wG6}3jX;V)zMoA?*#a?`5=ahPMd=Oubi-k0U>AU!&u==k(IUk9vjqQ@;EA45H{5WYGr2O`@gi%si(sdm!#u16xXB#QyM0CW&Zw{Y@`HA#M*vaPVeo}Dmnb%+cDT>=&t9ieSwdd`jKx-s^V-E$jRo{B<+u|*BLSNEHWspA7!ic5t%?PUe;PM&anlSf$Vr&2-NbcIKzXf>g6ftXH;ZY6B$nnHih=`^2&sfZaf%_Z#y;4gy=wUb2bp)txN~D+S{HOSjR`Rh6ImbpJG>`BmD)egFF)S2t_zN?t9XU$&%(Ar*QIi*z~V97@g$Q~pCnKd!A5SGER>`b#N1E0plNq^Xdh)>z{}gGH^d_?!$GI)v3U2WNpOS=!Y%+&&sS}Mj5VS3BzglMwh=Y;JsjyuxpqzPCfNL34OEs&@vL_adK2eKi`xS`8uRVDx#vWj<j5z}=RL+=9b3e?Yc#P@xDP(4K;!^NtY+BzuNB|`vSlQD@BdmDu#Q>dtzX@ISEm4HED(tWPVIZcHE<a2#S_@t5rG?4Ijjj%`MNhz&f-TX|Nbh`g@G_mo37}9!OvYRz+vO~A7+F#Bh}3sA37G&iLy?LE=<^07MSM!(@eD|y6fcDhJl@$CL;3<Ll}70;#SwQT<wNX(kOOFiVgJTJfW8&W2=v%lU!pdwaGDjTR0Ryl#$n4hn$W#+_QpYNj9NXz4;01DP$OK3)<wnN^oPzh5trg5ix*2^7yHHm$)pWu3_aL@&QpLBw<hAFI;53Z}KmklMATM4eN!gs6pVkuKIn%`Oc7Vlb3<E7Gk^^gWMTuuIaplchr6RTxH(ng<CXhIE#ugil9<YZ@&_lfF42-vuf<<)-XDN*$z$x`*;bn{rm7c$+9MkQRThEjrj?B2}KS*&|j)<0dIq2%pkx-6527mJpsrfNY>n2j6-r<#TS6lEp8!bKqKARkFb=y^14x5LEATG80B(PO1kBD!hpmKo;^9|kt!ywB4zadpgnI*g`M$Lz41<JaQG^F`Q)#1-BK;pKfL(s(_V(C0wW-e&Z*cDYHP#fRL>)Of)T<jE-lhU^{AqOLEMPig)M1l;L*6ir5o|j)hxc%M!&AR*>$oDfCW&7ol1HQ3iN3lW}1JuIL7kfpzbue7%#Q>QPV^2QZtt{0-b<EK!~^X%~CU#(#IF$!u*zP!+GB`_5xow0#V>y!Z9T<m=Y}A0?MmRMMls}$|M~C-(XPFz{5OQIANhkL}YG4Dv#mrVFY0jmi4@jQy2)xacb0Y7?!W9QSfHGv!#?$$|P9{*{%EzH1L8ee9Zt3j|3nDSpyiJ4k-~KI&eUEP>+ZS2nkV#$b<=q6c7*;kmm!gO+y@Ybl<cU?W0?Kts!jp6+|ptk>St35UH<!i(1hY8UuvNB@2p(kMn})hmVyXc=cJ?e6e|#-c}}e+7&ZlV|c<sk`%jnt8=-RH_}xMgv|yL-rn?KuI<g}?lSR0L&8OCcQ)pERjS4JCg$Q|qh7HUZIh}!s@zn&Xh%%ONGHXru+)8bs`_)$@R$e@rVf*86k^{?FEM&{ObRz_ZjXH{QKJyt>q3G9LdM3SJRd%M=<wk~^db6S-FT%)3lTU|%Eh&YM8#IlU1}B8zT65~Ofp6?xOjAAR3O=SctizA5tcg!(u(ebKlY>5K1_Y+N7`j78scK(MI2_Gvd)u~EuW<Nq?431eV~X)h73yfE(IbYy7v0KHWe5d8yw0iB3%KY0)xrG->~96aW)y<s(C$<;II<X!8E1^84@TW{BZB4FQ#Hz&%NHh0}3-{6M<uTkf^wq#KWYU%iu^%7#<rAHX6ETO-vP&ibb)R(4Yw(7#eMBt;l|piW@3LZ^oowr`CF*7njPp%wI1hD4V^-FU$iDj)VwD`$A1IIWg&pH(MbCV<Q8juZqj7+QSy_ohKmA+nX^N8<Q?$Tg&<(DH6jW0YU`^hlGR)G&WXGP{C~KYqdiv(D2%rtdJHgHYhx_Db_N*+^(?b9{Co{DKD}y8XFEK3KX`}&RT_og!-r3s5NHVJm6qV7akdzXUwsw;A}EBI35#6<LbQkuAE4CNT}FU*kDAM9BlM?bKyDxu|l%bVv3B8v0&k0k+Jch!Un~YHBxn}C!vvp3Eg<TxFCu`qNBrTY$8a=kg(v}#8gmph^+IHvRo%ATR-Wf3N}bcN<9)vCm=ATlU^`Ugb*mDR7_ow*ISr&TEXJM?eDrTmtuneQN`fsz);*ETRYpo*HTqn#u_4|<b*^;C56L^3XuT<_XLhL2%iT)vLgk!lDNo4QltQ985a~2NN{L!u7&z;Q^lD66cI@&0Ir?hVm2x&?iF^qxQf@ish8Thjk019VkQeygbjy7!m+}FVo}^;(>-r~`>r>r282!8etWIU6{69;i>N;YDZ!W?H21VDGJ-bwX1Q#pPnj0O+4O`KYoigwxw4bf^p=dArrP`h(gBm<0ArCcQLr#YSWy1!_H5Vomup9{YXAmks@QN$I<1TQ7k|XWTiriyTpmm^fK;po#>K?hG%s#rf3sILkbqe0p|NqWp*V^|iaX}_y79M9<;lW!YJM(O+}yRjyzU*CjR;eQYRp@fOMhsK_wa3}!T|(x2t*SYL1bSWOnYQ(CU7=WR@_3jSAOB{<{mM>CoFd!9TPSVI2#@s(}cF5=!@K|DetQ3**Y?A?RP3b1Q?BpgE37%HU%3lUOcZ__$RJuFe&LU-vP#h3zrrb&3AjvW`(_}+L+gCy<jS1B5YXDm@0nLvWs%LkG*m;pWUmB94TTbY;dxo6~Enz>rVT7oWBVOlMNTQ*oeU4U_da7Z`Lj+28{hLv$bvbUhG_#d3d;YcwV`U+-rNCdb`fPXlrrT+qV0^zS){Lm$zGaRr9@@rsvM5p|NFRV()+KedpJ9_xNp=xw!q@^;P@&dCl;*U#*sQGq%nC>Za-s(>8mv^{kzpcf()RR<%3znwplHY^zgqb5~7w^NMyp-J4=|CTjk>f8*J1f8UpV^KL6~*YxoC&1>xaJ6C7!Cf_%=ZDnTT``y`T*qQww_wvlruyZ@R@7q7<kbR|{omunR#_sE7Y46-#oZQ!#*w_2odS<V)wRYxgzV@cI<@#NpW^UqlTUT;+T7FwGkNJ1<p6yrmon>#P{k@3x_n~Q<oi|tUnyo80b#*f{+ZdM(H;<joZMeRd>$tsXwqLfzYv0!`?W>oYXnXCn<<+hFvwa_Ct6JXPlKJ`z^ZM3q-}<{e%dd5NGwnX^y<hVa_h@&&@AveWduWMvyu1}1yBil`F1}_aV(;3j)XcO-PHg)kURyCS@o&3(qTc`A*8Vr&eB{pKW$RTl?9J7$=Z|>%d?#Yx`Ob>hH)d}uUi8ac-^KkMe}<j5xmI_dPtTdUHuuohTfeOFi`KoFdwlroZR|TU&R_nLSEILn7yi_(`S)d=)@znmL&NW;=6U`4*}ODcO+zp!ZIBu;_%LD33`QoDGW6k$&<Bkgst?Zyq((j{yNf!_1r~s|`S71ZC1GKrU@>iQC`v>~`pR!xN%ELDB5V>llY|L6Fm$?bv4K#rkxEmNKrA>I4?ME%7#356>k1OePU2_F%G07&9y19Fj1n*pJT5Q{J1`uaioOL34>~Xu@DUOo9hj$w1xAFmz;G-s?l2vb#s<aljEB!RY?zQ*L?lhcst0mnp#{|kN-rKTvHA3;$#*N)G#46womuAT{(3Fcb*Re`zw33l$3u#E_;dHdh-J1@z5jcwnt9NRSuRKlA*n~XXgVF0>5M=bO{b$0@~A9$AdHD5F-VC_N;D=V3`&$FrKl8*3CaWAL5mZT)KM-Opi@#x^wN<em#D#qy>v_@d{NIk6B#6z2b##>NG3B1Wex&~Ok`9t8fg|#V86t`<PU)+q@PAT2T3DJL}5bUS6HBDRv-YFpd@Wb8F`c%>CidJbWSubCm9zOr2?%y5eZ8~l39UVNKEOGT*rfQ@t_n19gPc!dYYlfWr73%7$VLFspWZj8Bq&dB$pAAOh@CAap`oTkQ5CajoID;7YRxrl@c;ZAWpL+Cjf~HYrx@5Sb%ttZ~)PuCQu}BLRLI<NV!`FvcUomm_P(H0I5_UaUQ8b28WY@;ao(UQiBu_9wZc$2}J^l;NbY+WMJ4>nE=FzW<&rh0_ea{fE58e9~m4BADjye6BGy_iD1AuNfVJlodl}GM_0@HLhe=M{5dy|`<8mDvPHe2t)^WoY`nvLuVSNRXWQZG-;4W|$$h9+HP3eOnH|3vw~z12$a%POaru1tt8%Kmg`)45MtsP(b{%QIcm41f_10>{mq)dTy^i}ubxzxVzkc}qF0Zoo<zmHtvhuFw;<dV^5Ot6FOpni}n)ce&+j`mA$ZLtqjb?V&OI|d^8{%)(R2%huy2s^gZQjPj_ZRd2-^13%>(!0D#&}*n_HXsiu3vXwT&#Kbz41-gX5LEfZ>!tXyWKrZ-m@pPbbGD7AK&tE*O_lCw{vkXzTT$2S+#jraVaM2*%z)|z51@VyNuCw+ukw04LgxpJOA@Nmv#QqR&h0IJ6^7@KHtLBW<2ZrzTVl!o7bDRy?Tt6_w`?K-`tIszu)z`%|71}k)PSnvOKOX-0M8#8{#SU@ugb-jMu&V-?LZRGQKa}&3?CO{&%PAUp@YDgvzJAtt&bC_~pfSc&fXOqg$A_uKI<&@=|q|9`hXOa^C%LjTwJaYqq6$Gwg-Qoac>n5&3qldn@&L6MydQTwS=zc&fX0cNys|)wq}bx3+lJyJZ;Nx-XypG{2YG>lUK!!dvgOUfGv<T+r^}UK%cJwd};p%ud$qL_D)vvu^%zZ*s1?+urI<R?ft{{?I!6cHLQTsr>e}Emh0Q|Dxo@Yn}f$XYO9+;q_8^)yu=R%X!JXe7x*-^|aUVA@Y7R(vCK7$a~wD9O0jN%v=AOSMssfrEc?gFA*7kyS4lc)7G8tt*)hax^S~KLeypU=jyd$vToY#Hh=Z<qF!sGzggQ1^VXTGjQU>eV}7E_?%yu%zEf7a-di8_qS@v1{XK3}?Cey;XgM``H}~>N4;zhJWj;;&uGiCr``cId&$aivwV8ES^@wIqYo+!G|7T=uy>c<qUF#j`y4Jh=Qe0=bKbvOqA+BxTALU)AcG|ta`;~W(&dG{vnRY*0ONMgsaMAE?t9#woHFficX4hU`sL^J2ALd3^G|WC-r^@)o=1AYz$B{K(Zj>0UuUiXm-MYQ)BD}_2OU}K85h6ys?i{slbi2`Rug?2BS}T_k@f7yje(U>mvvv7)mz%cPW_Xuh#=rjNrXDdj-xe7{Kt3o?kq8CKghPrF5t$%mN}fl;f<r+{yyuw7iGx1!14Wb`Qin7#^Gr-=Fb_VvAeu0h=O{aZl0ivEdih<3<s}5V2!fVsB3>|uUJMW+k^-e9rPxc!1f(*OlzA3xbRCP3B*??cBcYy5?nal%G+Lxd<1j$TNyL(mCUmWc!2@a3qaX!^XfiA-XAlA+p*Bhilp>NMB6V6c8J8A~6!9#0ctPjXEpTyB&r`G1S9LIXq)<nbB9iG23k;*o(`jkxxNOj5p2vd+wd&DGA*w?nF>oP)IwZ<PPZR|b3-oX<R8~Zw2*R*PlARq3OBAuBlqeDw4ksO#1|616hb8m8ge*`EI6xXT;4qSL2?+@aQ3_HZnw1GiB}K$T%0x!Pp|iOn&5N=Y<<g>_6cJUDvVzj#;UuE)pn!N_0CKV@aZDN=5rvSDjz${I(-=XL1?j?bL==+<RnnkjpADG@iU<jrfKGsC0Z3;;<D%i2C<zH+@I*>-kPEb;SUQ@Os1uz)F6v~$LWPfyV|Yn9naFT*auRYv;Y3xSK29)1NYV-gCYp{$g}Bhspcbq^l8c52#Uib!3n7_@MFWy~qze@y+-OBatsG<xIvN+3&I#mlasgw2=h+{F1|TTMM-e17(2H7Z*+K|&9U7jS2+0N@64&5)BsGwv7RkZ|l|h7p<kC%ngk)M;abdA03yT$iwI9!NTBywhPg_BOeIzbc*TrVCIQvjaf(|s`Bk>g+T8~f<YV;(Y!yuc4qDoL+IA}o8Xf$dBQY{*ciaw|i*NkZPG@2HTi^vG{0<}OcB5LFdT0$;#GGsW7ss_qNb#-PdJ6fui+HN=`5AxZrD@T8FI1ef|x=TZllLvJj&2p`e;aEs`P%?r){-(#lyX+Sm87U%B0biNK28IRZFc~l*q<ct&QtCyLBuSENx25IfM7^kykck%xzN!FMaj$l0-Us%1W4ihYacP&q*@#HwHK*~NCWQ0_mMZgPB$dHLp^!)^D<4c$B;FVfL?3sm;uJWk2QS@Zg;v}H!(zj!*sz*-%Bf?*#F-qdRPBxpgoy$ZA!7sm8e7`~7A6k0YU<)EEg)3fDT-apw}1*$$2IO!>lTR=85;=~7z^s&OYL?ZawJU96{6`{2-xUlYvcuai3|!G8ftGMedskDkidYEBuP3A05U2Qn2eXqgS$|M3Z$j0@&bawz5&iTV1s$kD}jKO2~%>hPYhr-ybdt{goB?1L<h#>5(E>-z)_eDNT34);sX$?#`GYCM3Ph#5;9>yBcs9SG!~jp3xu)Uul^$+1|C+VmgpTN0YcKziC%OQ7eOX$C~{etIBkbl_0!n!@Yo4Qv1>|@)S}T?L|o`ZESL(>i4<X>SRU;gs#wXBcuV(cc->Zi4An^H$(TI4zCcMX5-K2eQ<4_NSZeV6;|WP4%0!AjOhTy4B|!ps5kYVO225bnf$`ATh``xcWY~X92r7_)3LB2;ry_xg%p^F#1Q;M;!Ze8W@2rP-UG_BG#^>Lbo4L?h_m(-|&0plR<yKwyv(qE)Wv^%As#*8t7ryOp&RhGwE$rie7nHYm+H3LkzNUREHP4BsEA4pv@4cFf|GNKo>-{PIj=7k>bXT+Sw0Aw%aw4l<@s15Uk5_-Co#Fj(Q}?^pbLAaxnRD~EqG_n4((KozA^-paQ-S~>Fp$cmGMS_YnWXkq<H}UX)P&XWB!@B(8e|-R0T>Vf0001j0Cw-1C&nGdqber;+~6&!e#Pm?QLz5*cTQ<hXJ{>s&I}z79ZjLhdfk<VlN-><Uyl&4k(lCS(%$z560Y2J8;b@221}qgRy4JKreSdZW|Xk|a>I%&TV9`3)nXBGV~FtGUSjmMm<Jpe0WGS)`;ScyO1YZ_?kygHkU(b5?sSVCaXRep=n2!OI8m{WH)+{`4quLn(y`^1p`ma}$Habn3`D?W=y*`~(;f(Tt$93p?wa63WxYljE5wwp;+IV=rgy2;3$(3%NI7Ahc5VZHfWm}SzrWLD9k(_`Ec<miT=q7UB99*QzGYJ5XilOeNKPD4HSDF6zO{c?E5NKFULf3u_d<f-V5W=dMvGaHYWPgnk!?01){9vUub~t(35wEqI|-+1#c_C#>1LOrBOG;JX~PzRg<}Yau?vxn(-x44qZj(BanXwsKSIxoa>)^`a?mnIC#!C)ocO}IC>2M_(hUqCS{0nne2+12_4LOIi#2JkQnpA_%ei3fjmM5U$F@KI$dhb{8~EvULM$zhI2w1T^(E(O+@lsy>l;8)b82}M!sc$Z5O4TtIncm%B>UnT4*3P8s&^ixtf%?V%S1;+`i^8)7ABPU44LBUQnm?;gbm<44jhWYYLyNOHa2_AT$rKD#f7`z=Rm*{VHAOEhE2t6CP84XKo~XfY%x-GeVh<dHu7=xcmx8@g~F+AS%7`}q{up}>?lyEAb!(4z*YDYLIGfkWIt+9OB!^K-cczkia}*o<f`JsCz5_tB%!3i2zmPJFCjj4deQzf=L(gdr488&joJ|Mbz{`stc)+=y>e26{Q6bnz#hABH`mB*wWu$(yx}BKD;K1k<)&erIxgaVt+P2|hEzjIBzqyvEcYQWBdo(+p0klGzlEVwfxR-|dIZVzDzm#ZnD+j2ntbT)IWxXv2n?j&XrY<WfIl6Zh@hPHrw5>PZ<4VtRREP$Y6EkLL7rcUNFE%oygLb;hVL}9#9c_Gy8)ZlJBv&vW4U=Gdt?aaYRXXn%DPdbVP;`JP#ZvZDlv5=(Pe4uQaU=eA{`5((iU;a@!*jLE~2(fN{y&-%*HQbabBLTgC}1Cl~}+9_=9?M4G*Rqx=CS;CJNfh<Z07^sHI5hSG8aWWRbmValffqpxXV6_5r1_b~0y;lQM@9P&!CCxp8qEb1<O}-<*--CCpTOy@|?GrfTV6C_RO36$_kUeJEj0FjOGiRyOiSOOEjoJ|mwP-pVGceL(^K(Lh}1%tSHj$rK75=q?>XnQB=*=-A){AxGcE-r{8+BO-t#<DnR9Yl)~SaV0c)&foOmW=On?#DCh%2WY0(5YdKxEb|1Bj=T0I8aLr@@<{=s$)Fw-avO;f6zueh*#Y?^{<0D(zQI3ieKx-}y%GsKk-LnJ1XN^MmcGYc2=pIbGo78x7W{=aw!$4fDl{w;*PNX>;moN4Czx<^kP_zh`1;*$jEM9jg|Htnikn3op|CaZ2u~kJd%%p%A(+L(=?LnjYbkIIryN#=+jx|IMv25`rnRF!1af5pfYP`uv1SCpsZ+r)$~_SW8ilNhXjIEJcm<xTIXCQ5uer}f1EUYz?QN`)^d_34a(h1|#Dx-{Dz&5Q9nQJ21k7^hfU1Qh-yJGh)4KQ+<b8?}Te_lO=rd3@{h85P=>jF0bNY=K`tNy;3rv^nRO3rvcCl0P6B9lYzxu|08nKg#P@kUN=Y;06+=EYt<K~7#TUbg0L=f>|X}`@!r47XrB5x7G4pwI3@&t^p)xwv7%*&}zgk0xlO*Rm2?v<gKVymb}>XURF`~sj&DJ<X%F}i4zmaUP`8EmzOya*Fyq~X1d)Nyt@<$qz^aK{7jXsL1A)$(n%yNi1)OvzLH@zaz%q{=;-;To`8FCeXb@EH<oA1Rbiz3a<9ERBylHTS@16v2*P3kFvBjG`t%X9tlK^T)JyS*}6sb>PwrD#G;S?MHQ;P$FayqV#d8%=!)htuT?kvZp17b;ss){7At<njz~?j7_{huxPobU5QQM8X7P(+@i?fFI=Y8I9Oj{m=CB-kE(y$M`tyh8rTc3t7|I)WX=#4xX!wxzgu`pVv!ErQCp8o0GjH_s*VV`297Jwnb-HKASnUD3d<kRmGVo|H&zlMyIfy(qS8G!K>p)w^+1A})1Z@nN~4%8@GTs*ES+ep;%uDUCWd#tL_(zd`EH>Ad%8S0)RlEifrrK#`i*h}nS#aOMg{?8FFLJvluQMfwPI8CMQ+zm4h+_m4h*K?Y}KqGd|z*2w#H^M@GmxUUZtXAQ>BV8b4vmvjdwglhygh@vm(;ER`M5D!nO<h(QUyfdM^w=es;PONUe7a$V}+1+SQxHF9D3napSg~pf*k-``XFPPJkpa+@Gu>uBg1?Ch%GX5&#ooUV7SY(3cT~^HarO4ep>`egmafE6uW6l^I(FbdIQN)|275uX{;Jj{sR5g;55RkZ&Lbma%0o#Afo@f2NRSiPCwf^C0WPAK0OXuXbuJ&w!5hzAU_p`Z6`SI>F$zT$Utic=kr6o9o(QuRS%?E>(I4RWUjyI!4OgKIS(_o?-*s1nphX5?fLJHdjUwT)p~5m))Je-pve~b4Dl}ajR|r^P)RCmrTwqOMGAXxdl!6J(ne77*NpcfuOw<?E<z<f_U1|xJ8f=VvgEsG5fnd6kyLG6Z=rfT;F}rFoWEc;lRj01V(_>91q}5NCl-#{Xs&E$lgRQrMEXqWREF<Ph_=7tnk(X5*bg$?H#zK(0{8+%lADl>-Sup;G38w7U-}CNk~p2iSv+kHHmm1$w<Ge50|r7nYP$mEXc(hAaKaC`P=qyqVfCV?Ueepvtc3;bhamvImY%?k|Bd%*FoCDL)z6Bq_#))1PrG$EMJ8Fb^5{X^%`P29KfH6u(Ho-w_yTiyUmRrJOeE>=~C~9S^OJ9SUmO$Hcqh@kwUs%8Cc6Vp~!SnC^F(BkCPdZVWfyS5^V+kfavR|Ls*Hr!3hOZkO|8MQv<7{0)qgGrbK$lZ0eY?>%bY~kOWjCpB`&PNFfNb&R^%Jt*qr!ovzvR#fIZ}MobOt$2xR1*0+6ogw@Ru!Bid71)thjYY$&=04L}U1$0E?Qz&OFpq2T!36Q^eU<KOB!czJ<ab57~ncMH!w1s{!_$l=Ku@py-;jAmjJBoy0%>1|Bu|if(x!)5BGjqd!p+{pCG^ZJF&uOO0;R{MNZ(!Pn**NpN7g<>#0~$;xU_(KF<wE^Or438TZuVkiugG}vmp1wc8il}pp1{D3@A$G7{7_-KdQpGB^0UJ(s7?715!DnvifV=<FhTNa2F<lB1W+f>PdV&ypIzSLnQnM?N)|T}kfFHI8iXb<usacZ{@R1Ul5P=~`>sJu(`)35dEFoD<m&=$2dbdqipp(c;_dW}s=7&^fhHj!F3zpr-~m<b;3rj@NS3N`-<%TQh!^rVhD!3&!yA=Hs8uY_%(Hm_1prV7R^LMY{>_4k@-9|midJT1=C~@i2_Qkhf)qm1bKAG^vr&jIJ>M0^%R#5fl`UsSf65Nmu=tU15ufM041RvLhD~0lHM12XRXejr!;lbnk{P*Sy{{%Cfxou;Z_nn1_Jm&_p%vm$o4_c$MI?X8-?BErGn@>293+J)lytV!(}RUgk@ehX4z!6P^y%ko3i`x*Dna7c?Gp__CBU2JO>PQRv%8h(h$o`X>@%$nXG?(D@BRV9CN^a&v~SQF5x{!6)o_Wwf^SH211`WGTn{W1lwALI`IAcYK`uSPOxJ6*5AD%uoo`OdxUx4p9{dr!fC~)(5tE`~j%-;1APD`q)1(9-sCv&x!o~BX#TbqU=51pEx)r6i5okiyN2UI)+dPdL(Muqt0oZI#WQBlX&s(`+W3VIho;4v`+JIY-NKXjHd9!kAt}tox5d2{nRY$`DVv{hFMHooavH62{q*cF0*Z=y{wDf6snE=Q(*m>lf8}>oe7-OS<zXTtnH)Uqxp@EoIMwj9~MOm0R@iZe1HYm+AiS*lgqp91@4KPC3n#cP~4ch0woL?6dR;+7}Q-nU9^=TuY9ic}N-MjgWi(hTXEC{_bHyH978!C(`VQCn`;tl}e_GvJ436THZ*Nc+*6H>y^VaxD#5ORC=xzs}tu6nk1L6tieg-)%=bQBI_`DU1=lq#oz&Ur>mg;X8r>U6`$<ScTSDWq^oO%g1=d4Et|6AqnCUmWaVA?U)3o`ZqXt&nu_#du}SnSx9Z=xZ@&(*s_UxDVuRgAUt<9y^auE^ZKKtAVqS8zA5iYD-1>TwD3peS=@6s2bb|NNFxx&OJw7p#cb_D)Np$DUGgGp~3%c!MSF5)pa7Mewg{XhYdvKY;p+hrcUPP2cvPM(!?Jrw{7`}U66uWvex$%`Rgq)V5BJ9y>7*8gLI>HN9r>g$*RqPSY`3mv6#XA%S4qW1D<{jljBoEZ7>d{a}v{FltAAXdt!@-vSbA%?WI={<Lysytu4Fe|M(w`=~z5dYFS?!4%FKn;p{zJyhhT4_&PJCw$Z$!MxB*K%c&jA>HzUl%a(GW<|0vXw$6!1iEZ^e`s2#Svv;6*1k71Jyk;Q+3Qgx~CK(P{?h58&fI)O%;On97%*BJu;kj8g`^D%ngHbcuk>cUqP6nI~HZ0#N>S?=}6nX=vSP{&LInAm9eQTuH-jGL61xd|hhTQI$0x2aqL*6kYd8_<n8rko>JH3P@T&RL+J}5obW?C#M`1P(gFN$Jlkq558_L>!G!`KK<S<BcXAS^OyDn!|3G<qHslAEDbEUCh~kw@lk*mN$Ul!6B?u%}KsPY+3nO%6S@YPn-{1~rkuC5agqOV}hU*9*uh!>9KQk)*ujF8flSU%2Z?<QwRb&1lo)*GwA+Sn5S<OJeYLOgkC=i5Gf<4S&tJm-!@f@Ve7ps7Bif6M(5Maqthru8vr$DO5YJAUH>r*;$%k5G{g_WRLFV)H2HnW=40D%mi};W_sMbgJ^+)Ha+es&f}di=+M7yHYu`>ZZAV$<KMnJqHT7V8`sR_;@^0?@`pgNW*L1axf^IG7wLipq|hJf#fGH8zV<Xnk9pMeRz|0jtBxX?p-iwpcg1Fz6PYkVvpYEKOn@4pGL8r19FcMX?e3<`or=89HxpwGrBdm!xk5U+i3<n1mA*Gt)DZasF?&s`bBGD5KT;f9@2cYyWLVYX6$j&diMoIKKG7v4+ahK9m6&aK8sbWTdeYZ44LN-}6RzEh0wdIWpC#R8pt}A*dvk`9aH@i2N}$iG1u9A+@VXfiilLjqRjOgo#c9x1z#k3rw@3J8{4BVVs(#Wkh4#P4RtmPX(`TKk*~((a#BEF1T&kbM8j*>b>xoSCSY}lSbZ#()8yYf4f6WUlClSLyy8ru|aRJRp_I4A6WtGxAFO_G|ps>JMxVkvS5&hwQhlRKsyEMk3VY{PD8C?urH%d$2G;&^cQ8>~GzV?p7HjwfdOPvZ=t!X&@-K8npP<s}rvl}hPe>!C7#z}6^1ejB$M5&=QCk02XZb3~o05#-ou!5d7Y7;IdxahTLWFenwi>Ab<SGnKo?C@lD`;OHm#DiUkm)O0`0}>|Sbci}3{F_5<Iq(5dt}}&?3;d{%yk{K+7j=2-`In3cx6eA;nt-QI-yX>;yY$m;4vrDZP*6{o5i19<rr+C`2mF#-nVsCCjuFXH*oyL4=Bz)gwVPV`lKs#T6onJPJqp2;+y9V-r-pXXBZ4y>ETmic3J++O>?MkmaS*+U*tLoR9iVE<*StW^>M%L7cSGeF=PTDYjuRqpk7#dc)R^?0!O52d6EV6}X@ib(8p1N^>|{44CRPARtbhK@9u45q;V)+qUpnM@^<$zedIN1f^M6e931c8Djs9|8RB6F<oIC}U$CW@q0$}l(z`>U_ygO5~XkVUWFcy<A`3BPHZsFlNF~{8&n`crrlWa|i9Om;lqiTfmK4u|0A_HsaanT1s0=@UzB1{6j8-`hYgf>2w7>yrz8H7rCWlC+W9TGHmQJQa+|M8-h57-ZRA+TQBE(0tONQ;XrKBEvdkeg&+E5wCM21wMACkiYz#H29S+FR#7AN>-;3^jSEHkI5c)eHOZTyxcVJalGEg{A3=Nw&o>a?dk(lXqsWNMi;cRQWDtix!&gOqH{EUb@O>uxZuKqcw2Qz#5|2b-aAi9u}niKzyKNeoteeA5K)G>`8I^`M_w9V++er*JIU&tUv*Jr`57@45W3el}?z2>hTS4iH#!p=6vaEY$@y&FuX-z^CKu9H#0YE7+taRH9l6|*0m+YLBJ^POSnR(j>cW$7Hjp3VI%R1TSfw5Kx9d*_@qaxeYF{vtLT)n*{@9yn)=2~z4Sh!?XL6+_RLcI_44#6y*SIGNP|Zjq@$FiWtqm|3>f3RuM86;nFMSP6@DX0dMNpJ;!Q}g=WF%3;ChKw!MA=wic>&KD;p_6K+I;;dGy%Bqx#1;a>ctCzq^X958is1m2_$eI%=hz%{l<#)6|=XR70^yCf-98{#o`LyHwvp6>n4&zH8LW0~vEfsYNj+iX=<Zt`!ymWpD7K=1QM~O?xhSq#-3g^7MZ)y8sI}w*^pj=rBmHYyZ84j|w+wKv#3y_;<u@Nz<F0zf}$I*iTr`qF9HormIgn!gB%{AMlwlv!wguskKl=w)STH$t4vPtAhBMl`vE7MQ!<V(gE#80C-&1Oq6qMb9SAMRyJh|I=wWzqG3KN6FIL@fc!i2MgIkQOG8c-xwdJ`-7ca?L`U}Z<)=QELnKCqS<r?1l77#i_wvMe0YBL(da=F9x{+Urng1}0@cgLpBbp3r9ad=jDo3GUL!NR&YG6Z_nb()7*UGF#>`W@*><k|hSf)kOEOUT7d2P<)_d>xEP%4%7z!JR$w4_?(vSKJ42lJg*=Tg6~ONl7zARuk|2pK;(HA7$2WYD&m4M~aa<}k$ziJo%R87*!PfkoqqVrb#RwlYK|8O%wZzhAF+IjJ=%bx?Vp>WR7nd!;0jZ9`p_XmzGBP^tU<xtg+Z*cn@rZ!>X;3e0U5)e*&cZ<P#Um;bPct-%sf_{DinX$|JO(mQMr9Dv+L2HCNuILE&MXhIh;iy>~#4USM}9|()&$Q0tw{5z=y&4=Qmp-qs)wn~Lp)*F&c3>xS5v$-%FQ<h;(DX`E-)ddP)y~2n}dtc9XfSBynnE^|i3PWyl!=>r$4Q|W#Ad8L!`0?3{q!DyEa=Egc+|^v*v4Sns2-h7U{2gKE6a`GWUHKg`-VCx@GyW^pUx`tR+lBW>xmWXd6g~GgEzyjJ83!}1-E3k4RtbDb=|L5~y{xFll2Q$ek>1kzz{h2iDn6VXAWLu{{ZhDwUUkNXmR>$0V9oTSsPdw0?s@5F@3ngotAM-yb#$E2iWY^L-nu7a=tg?i9<Lo0ZMX#grf^tS2{2KM1IYjy=#~Ke%J{DuH5EvJXe`z=x6Ss<e6qi-HU@-rPucE!!<}}Axit-drSd56#@K~3EEZMGxPAIN2;iiVBS2S*?I9IT9a!mC-Axmr2;>(8kPCIS4+qYo&oO!h+s~*atLcGq1L!nO4d3x*Z7z+q$M+;6o2!%P<s7_j(fRl-A%J6BH1NMeg;IZPV|wO8&qmIj9boak9%2ql;3qhRr#7pIXJ)(@7k!)~W^cVw^$b&t;)r2#aBc`N2eh?|`Bxs(N@FEX0`(8@qme#z_cLa|lblOSj);k{eVZTX-_pO9Jkpqiesf%!To@h@?-_vZSbE*v|0scPVJT9>eyy2t5Sx4Ya=MZhD?ktMSoyDpDgot(&CPx->r7um_?i{NK~YsTj(3{25g917&D3`uJ(XiP#}0r}x}9*E(_GytU0<NBjQn7pmH*tgr2myht{z4p2WVTnxmY^M8+0>qV1)VaN;<nr?r3BqY%aiDJ%p9NOQ??(19fH9ga!J6Q!JP9-XMx|N?zehD#7;HnoveGFyvr>F}64#Oek*231ap(RNbjF!^frU$$UqRm`At5BZ;i?$dSU4W~R#^VR?}GtVsE(r-EI-s9XSGOWhgk3tLNa(DGP78tu2E=COjv6&*L;x3$DE>aYnZ4k9$=jd{{PBg_PPC6B=b(Qyqheq5`NE#2UWOi}9xs^Vf>)B9aLz+uXQ{g(e_Fc%)u2DN&?ku#%Y<8?NP+JZR13I1a<uYe-Y+d;<>lx8Ch62}*%Ij#=2Iih8Z#)vkbb~HsCU6oQZUR3ZTJdBW3w@pg3Q$iE+I@lB&TaCYmA%j5cKLj<YBnh6tgGW-%H-GGVLw8_ibhthsrVLVhzwu#RS_pzLl3Whw5i%f{|1#h_!#;-CUw8o%bLSiEmjJVr_G53&BF1{=c0b!<`I9QOqDRd!yhQLE=J9N#5$tP@Hg0yhMk76{6$q+UrGnLtn=!;KSy8tfJ`f9~rQ5)9>U=4=X&^Pt<=q!6`%F5ECJX<B#f4YDBBL--|Iqa)vML>y_8ktl?P-lDU9b-rKkJ$pSK|_FFI*rs`#=815)uI4fvicS13@I`(rdMCCvdTw{m7;)_bdIA@>{pYynZO)D$wte{q@<;bE{;+1u{xtZ~@>v^kper0I>~*sU$;1F*-|_8Oj5b2Xp4yZXwHoy~jkC;uO^+hy`-l1yQu5=0;J~^`}mvfQb6WJ8d_`0@;Dpp=@>rU1zvd>N_ELYpe=mPD(>>sfpuGkOAbg=e-H;=VQUR^ix16tzyEX<VA~kpH<BT_n{*VMY-gE?yMwR9~j6jvoOW4xj7n5C2ETmjsJb`TB1F412SC5%vFCS1#hOEogOA!vY^P@2HV1Kp}iT%C?K2@P$}F?)@|9&c`>(BsAv(1^j<5{5|*Bozm5^aMcOfQwvpnNq3f5}J3ABSER~3+(`6Xn%3W>;?FBJQM@{MIHvEE9WrA;EfBnZk7zaP16PtdfSQwyd8(1W<^zPm}Z0w!zHIh2KhI+ALbABG%m`43WiGtEWG9c;1YBKecd^S?){@etzkWR+rFbQw9aVJDcYIOCU<&zXp24cfcXjRR^@~<p=-ZBd*xCtiou0m8uj<_rVoJH|%8hkUlMS0uQUlH}!JP4d^fBr`i=KPm&n4OOOnvnvW+oIcIc>u=LhTqZi7?}`>smiR<%2U!)&k<T-(O{OXOui_%S&$ZPI&I~xtw$=v9dB(|jiuDI7PN0Bc?nyJ`xCpZn|3iaW7!a7IOIS?paOvo$4$C*Nd#dA>1^Yh^hP2D(Fil8t&LkD7V{H<A70p1OOl(nZlPGYW_`|FS&(5;Cj9V?4ddP?=nB6ZoQOn6xi4v}Yu{JC=0!E5cp>vXzf-qBEFO!}4-t&15v4p(V&Tl5n0gZH@QHqCOFpO!Gc63r>q?rf&$QZ-T!Ke2Jg!SQpn5dRspw?LwXAnIfzlNgOC-xwD|z_lQNN7_IGlI>vk7^xis`5Us2uESf$Rpf*khFF+l%z)Dyd<4(Z=Ugs9aPhQ<?vcBOxXT>t5$d(JAY^>NSV$Lu@!i;v}>w@xGvr${JhKV*!Sm>!i|@g;-v`j((Mo7{&>s`)vb$!80G#hFc5*C1bDG)&ZA3LF)KL0J`THvBWV4#adm#Mw8t`^YrZZ!p2}9Z!D8yv=ZDaAF4?%gwI5RycI8!DO#O|P0%Sr_6$;0-3tB<O3Z&}hQ%iNr03YHd%j|*bMGn}LC8(f7?YYyJgna|<rn+2_Ap;#BxB*gnL{5Jk*vSDN)tvNr-8;^r;#byqrc-(lMqFnKwSL-N09|y^0Tmy`Mm|<Tuw!C>+OqtrqfJW!(^QC*Lmj?#dVjiVgjqobh3>l0L~d<CV2m!*Gf}n)uxfGlp*;&4o0fzh$#f?zGc4(m6STyH*A?|)ToG^O<o<52g-BYH&p`2pOVH$KrDYYifH<yE9S_n-yJo0BVw>S%DTX+hoGTE8VcCz(iGq@!kh3j;tV#0Df;`^lAU<Ypwu<|h)o@7PAF5Qy}TLE6)_R@5yZHxW)MOJG!uUy4##FZp)HIdhKT-P>&YI(_a3t`@66D0d`qbIw`#%W>DkL<ZOm#NXmSqfD9IIB2UNuyM)vTR=LVQyZH^%l<(qg0b(Xk#o6sG2*?lq>gX#}|>mcEbu>M~^NV5KVO!8BR$~T}kL7H?6B$QF}K|9ZJ(2cCTLd7*&>f3u)Z%|6l7sDa=q3EnqK+sD9m>>?xZ)FWDK3jm!bk+j!EGBRa<I_eRaPwVc+#-#J-eQA#zICw$2YZz44WS4{0hu{7E7)QdmeJs=?rwfOXAm!=iOUV0+;#%mFIG!Z0W(q3l+^cn(Jx5VdjJ%85lfc`%51!n>ub#w-&gFe(*l6p+tV5p=PynuSZ~52m7Yx)SPM9S=r1=N8s5MOV3eDP(LNX#R8o4YtnE>kNDTkCRSc&EX`>zJ-^Z`kV+T&}goxO<a96>m)KJGg6ERthfM4gJnExbz&79PqfI~OBdx{GQ99_6R;4r$NX$fMsT3fc#AHK`}oY3_URjEvV9EH~g=80Wt&!lT(Z{`XCmDV#PZgR)E?qY^ZLbL_>oztPJugD<POx6M70^1Txu=Ry*u`>icd}CTUE*%GAdMG4v<l<+rn$L+do~lInKa0U>_f@LX+IlV;^;f^+@#I#hM}56vr9G~;OAgShg}A0e4Ob(*7!3#<&F+%2+0B&#{ljvV;z%yC6YCuBSYHiYDfU1W9#5T0knOICU0Hu8-x-qr$oxM_E_YFRR4NQ%iQkOZcSm$Li=g|T(g|Ek7-@u4+aFi(z_Xi)%B6WGO@cLE+wBR-`-Lh+og;pAXh;}vL4})HLun1Sx|$BZ{$&bbtH?e@{dUCx8ABWsI&hep#U#T2=eS!wT<Yx$Gp>BPa`iT%+U7~sKh%8Ni~6`eAj52*Ia3V6QY6c9K{o2`ux`I^uEDz4O-Bj+>wEnwPKo>M3;S%(X*7L-WvV^{6EVY&lLl9$>SDf{AjiQBh3*#Z5H1l_UAp)k!18}8V3f4C`;Wc=bpzCZ4Z?HJLGqBjeoiI~M;l4?@0&4Jb6J4_HrW6W9r3XgQ{!LYK}lB2v<Gw6beBPQ5fsS4fY+odI5NF#V}#(<1^3)yyJ}^hFTJtK7l;y0#~q8hT&74GF??tTE^)AXd6t4WSECEE%eh)}#0>@eA2Qz2s-IRs`_D4XZT`315D=_LVK*dbDL!U{5A=`)k0HaLL=4d}jeifc`U#BA*w0#GLGB}keg>o_rZ51R>-%`E>z3jGvPfsgXdVK?*R^c#-Oa3pK#h-y&1qS9Up?lqk_%^|){?+isa=*`_;xUn+4axJ^{Hf%CH3Hprtsj%jO^mafKjsI6e@XGK=L0%=xA|`YGFZu^hrNlN2Nj7XTXtrZsTmn9fS3NvD1e;)%@|%O4^M^_`A8#KJ_IM5yz0p2QUgWJyIien}AB!-@UQ%G*+g$$N3tEa%b+9I)F?5R0J+4W(ah|?$j&)dQO0b+(2lMU7RDu)1pkf=4qOIEmocby2+ptwMFOxPS}TKx@73jkqmPfHxY?$t@^IUda&9B7c9*}<rV&?57}T92)9ch<CG*}<E(l0zD6*0%pTS%Nd2WUuQvr2NQd-4G?5v|h(xTwdjNF@=-)=yc10?Nh1*9^7bS~GiK;X77CQ&<xF!q>soP{DUJsP@Oi5cjH`>2AFy=<y!W|lGC>BF_9gbp@)AAfw0jAAyypMYWe~^{8W<%%*Jnt|RaGG$1v55aRbksW3hJ#RVI4i)TLUADiBq~cQX4wkuHbEytge!Zw-xjw7WJs2|I_YX*hu2%BZx@D$1R;}w{6%f5w-V33-(#TOs74Buy&er9QVuF~d&}O7wU56`y()nmKnJj$PRiSBL7Qyh@SBvEBkMkjKb^GyM;w&#wp9csBaU{ZL@U>szeBEB1`z{M2W-KJ&*mW3;ZSa=!LT)0)<bTirmB7erYeRxmV|y1P!S|R)_N#!lS}i_laas}@bSAjf3|BP2R<Pq#B)#?N9vO76<~;&DkQ8=vlZRbQ6T2%)4Mm7$Ip%sD`(1Rw{CI(M8{sqUeO09S6+fZQQijRw^0iY{q_kdor4-IAF2I=*(lf+7G$0PQrR=|>IJh_O2|V)k`kcuxXD!bnWfa=w&Bd=+|Qi8Svkg!TvxIM9HCN#KA7BZc4XO8KMK=>Q-E8NyaYskB0sQa0fWkb*zvS;5R(NHo$;W=Te0AiyEsX~YnFfedHoMX?u8B{9X*u9J2g%!+UhVL5E2#-Aid~GHS;_idOEnl26o*J6tsGHl%O6#3BWZZGzxNJ*jB%nVOPCTdH8a~ygE``BJp~_v<zDm8}?acNLs|w$r#F}fUWy9$V1<Re%2(YmBmow6!Zy<8`_Zoozi{;?Ud5|g#YwVr7N3s(DVVAK!mM?>JygA1lCA#WlbQXkf0_Ra!paW6S07N;gB|X<ejDPO@AO~w-Xs!as}GY`0c{KXNct=^kMl>9(7oKx3FRQt+6~G*tNC9UpM_44l&2A00P6ufMu7u2}Ct8u*e_bw*hkfzTy{=C&Z?RU9%;k*Puj1t09MYh|qr%TFLwOVG#fQ80^2>8;Jj94TApP4983$B<{w8CcY`CmJUWiOmTqm1_uxRE_4mkh&ZJmXVuI}@ecVi;_dbGw2gMqTlXmR=;nwXTO?lrWt^W`UD3l21F@VREhB&S+fQHf+b;BV-)v34`UZD^d?R-XsRhOvF@6y`z(Ld;-r&WU78}e8pjg_Fm4(`ehYHrqV`S^$$HA`msnF|9^w4S@?#nT>eL%ni?Hi?Lnrwwg53?^qM<7S2)dCx~(#&jmc=x}8G2VCvfJ9S$==HV!luTMrL|xC?&h3=7mgNe<;21v2xBHn{xuq8d(qu$iMZ}skTgc40B~FA`s&*AF?M8lPW5Fgo&bqcR1gl|8&zd86ET2a@3|3_O`o$A#D~+*;<Q<FD#0TMa1$l#U1N<VwS+~w-Zah&3r=*rcnGOz3nbJG1^bU6+7pBwvNHC9wC;e5P{##sOJy=a{bF&SX6a{Q#`1v|e;5{y2T#vd5KV=c(meXgiL)ev9gL7VM47qnKS~%yhIjzEJb(20(77hJ{Yj(nTIqd)}gzkfG_+L0o?j=~yFO<D6)0U{s4Du5wONS|JO>OT^Oei!s#B*YuCQOT(*#a6A=Jt6cel2@L7v+nSlW8kPAQgeG)i-lf#)&YmhDrnSSnNqxJ=+TJuJ^pm6ONCl_C~<JW`vQxJ5%Q!NwohcPDry8ic|FJuix|1TyIt3NghHHBvH{j^_o*lR6E&aZ<X)7D79%gxX&J2kPtcP(h|hF{|S7W_H<z%yAN(*Sw7(~V(QXPn1H$sQS?PcY837eS`)XnhA>*hA-&t>l;@81j<p`)LEsk=*nR9L8Pjem7VF3B4u!s<tdFWZ3)f(RvGG~yiubV;YbCmyJ}z?MVP@hxT5Cl?ia{on$swhNZ;IwrH?Ji%zJH|sU}I=lPuq2Ehmux?2)r7orvu~(p!Ek75W@AO9zZ1z+WcCnUypx*CpbO}s150wdmx0HN!n|&CKR%2#nY2I0Y#cO(%<<GcZkARYHq)<)eShacT_FeM8ag=KaQQ!p#Ok*NSBPCJA-C4hM20x9|_F^6*j{{u8NY|c@2tM;MQWj-kYV#3A|-#tJ(;Rk#zgSp#+OIpuHP?X`1^eew>I~B`}{wvO^P?T&5Y|KVt`ya>X+i19_dVe@orLiS-GgoTcWXC8l$}7RFZ#^mTmvGKiVyYsOLNj2vm!RgO)1VXaGSMfGIg+b-Ff$q{x4v?u|P_{GkD^u!|c?`BBUGHUl(fAi1e*(3CE`!q0|%n3!cdAJ&fj6}6|%HJw2ua-ebsWYplwp%|DzL^cj0^4r<$j+-_@o`uFLG~9zk-{{aEQIT~Ij`LJje2suo0SmzkX&p`32ZRT)N4u}<I)zWsTa|Owa;Ox{CFeUEsWPJ!<ppqw_W$!>HD1Sa=4)p5NHAx!Ht+TUmgKDZJAne<YiH=XtIne)^UBl-ao^03}3t1ds*I(dx2!bBMKdRo0Pj0j7M*k-bb3ndV#uQEQ-DFaO}1{78+gJTcCx%t2|t{vk|7JHr(RZ&O{Ar3fLJOc3ZZL{vat+YvokiTwKe~5+7_189Dr*vduK&DU*6@rfy&SjQKd@xB~7LQdw4G#i*CI9ToQ`X0MvpMAu{0t0!!MEvi;2<{}uP#@FtT9<*l%;{pD{P+)+uLvoSMR8@p0Y8r5+C9T&;y3snq-|FoTgxV^QCfqFT<S&yU7Iv#j*0ZkjscPZllB%<Pulq)&UBdcF=R)rzPVC5vn~(krHQ3c>=~7Z&p*xo$4#(+f%8M3VT$QJk1xDEb4(xjsl0)irq!s}1Q@g)+#VeO7y0?=JjP4C0h%~#ysJH-`mCNU{x)ge^RCG4^at<J+FSP`H#J?)Hdzpl4=L|!5P=TL7K~5|F$NB;lLkF0rvE_?MpsSLdd|<d_Y2c2B0gQ_iic@s}gjVEfvDks<9(}W=34!y-Sy>$&`lvgeL$3DrhT1lu&2VGec046f?EF`Ujt)rQffCm-ElmRkN^||e3$~`mQNu;WCa(7=Gzth_q+gc&BNwXBlK$6cv_EM6U2R$P)FlcI#D?;=03AEX(dn^b2p89pYp*9KJi1_x2OzW_Ie(EX%Eq1)|C`9HNfq}{8*^|Xp>sgT9yDpznH&(~Z-YoE8y(@BFLhnFF2YF~mlZJ%U!!WT{F54OqzoOWT%c=g5S@*M>XNjzF<Sf(l9QPk+;s64#yIC)4@{9$sTszSEM-83Gz!iNNQ6QQaZ#?5dwC_lR|uh+U~@pvXO$AH14j-9-Xtra&|<+X<s?~+;dV%B{|-oSimS$!&~>C~N7KP9a3~x=p4FRcDa*V{T!M#2s+(L23!IlU^B@2~Hz2_0>uj&#*|u0io!mex|8BsjdrIG;OmfIXoIF&I)s^fe(UY=CnG|L6oui*)OI#qS)0Oj}cbz@YX3|An8(p5rFh=;AvrkZX04%@69kFw)<^--@yBEq;&r2Bj97BLw!vnl;@4#Rlt(Yel2tEn||LER+Utqx^Ff?C(divQv<TOKQm^RlqNX10<2Tg3@$t8U&=w;nfIoBVv?poxxrsm$^%0*i+Rh#abC+teHEI$|b$Gs&RR067FO^{{z%;ei4f)zT>Yw|*Rf1zpstJN+i&W2SSd7jHmltNaNpJrUg*n?-RhVa<H9cnd!o(?q*lZBb-egtBW%jE!92$g12g{kDaB`7j&-wA&}*4nMZ;9>>Y9*kz^2%8sMIIrh|S%Iz#Ledf*SR(i{mWwwkU2G_hbXG!A5(=~>%DxKJbybtm_aQWYVh5FV!8WcH_?<PeO&J6#Wo3nU)4_Q7Wl11P*C|x%n>1RI*Ymb6j!KhFvEFEzX;lhJ**7>Yl8c{j(#tOI=A*p3O(;M_>a%wQi9RR`6j7jw8tVtTZZtqzt`sQra&B-yd6zN-P#c>j0(~yOv%4W=U3Ygcu)q5BJnh@o6mP_!iz7}2f)_n*z`NEiIpe4xLbQlSBiFkF1j3TEccc;@!+1!@{4n6cXxUm;^TP}wUjqSYE0zIs=1u?n_1|Qf>B}l)^soy+*G2+X_KD-o3SQY4(gxhj8${P9M^gJB-_)rcofcs8-k^;7mYD_T{}2OjRjkiBD@B6?dUv0pk=h{4615jEbjsU@D%`VSYf^@b-K^5ZH>pyERTqbbSy^LNas67w_ueAZmSz!S{dJReG+47UvuXQH2M}9v^qnpP@i~Bbzb!TPto$qg$|~vdy)bhNz=)gJO|1&upy1wJ3IN&59nn>ACu{;hyWQpn7LsonRD|Bn(d?$}7U-iU6%T`e1|Eb7%L=3~cAS0_fcx{oE_DcIfVplR!2{&tZRY2d!U$NZyDUcP{8RP<69-2-5I-aAklDtK=}8Joy|&?k5DuJdXUw{}1wJ8Ol5HK~sOWyozlDTDB+EaR8N0e5*h6x_d{-iOKP0>Zr#90#^#(^iw!NJ7c0>GtyL^765eCpr3yn3#c%{LPh8Ae0Ua-tM=0g0@A^;ze;Mh?Hb+A3C!2!Ly&tPh?VH1ZLbF*BHaf|AbcRGqsy7SqB9euEPG-byBFMwVi6=ODcQ7$>@87_Ek0_7y>aH1WUqpd9mpPxKEWCH-Ic7Yg4ARpnCpK{g|Yxnb%f$9+9!$W;W;OizS+pq&k_5UQHUIJJoP`j!^ZC_x0&sXxIzDYUo0dmI+q2%Bt?xTU=-*RkYk8^yY5lGrE3dbi$vC1!`$3q7HP$qie(%K#KSjr&{AT{zfr%8sUJ`0%cb_92e7KkmDE9fO|T{-?cIUjk8A3TNNcp3M?Irp9_So~Gk&zTaDDkPBJzD$0-%X0&iO676hS%gEM<nsFa8Vmf%a$m`N;PCI#8^!S1P7QnsO!8Z)lyBG`yC~$Zp~iC`a?vREj%xKCSNg41ZG0HU{AFWuNQK_#4Co(Z5Tx_>N5?0qS+!Jj;|(e(c=GWG&|fDSCmULRgn3E+rHvU(8yV8#O<h&`PTh8h&F}hcd%R`eg0Y#FA@9Naiw4K;(Rc21`&0Xv+_+jPOrwJzhU+1KFiPbt<Y`D(X-oqWp|4QvQWz_H&N66Z5zY$Ng!VgOZ1XwTb#iI(AQ)#KWvF~wkDb;z_(igpkpv&hjDO=y>2|vzT6B-=djj+{QCJ6LjG5{}r4)m*i(@B`ajxLdjlK$rwp6z;s~7zcw3T}G$el78_}Qpzmk)t3Ts)TK4jLb`rj|;YB}s%<A#GXIMr*pcWP-+dML>;V#UcOI!dkZRTdddM_HUr)BP(!X-7Bjv8x^aI7C9ODXNmzzkWO_hCByw6pfV*zC?L})*5j>E1~ek^=5Te%__zEeC8SfEEc?nOf^X?Pd9FleZkv@oZcdR~T!qyhR1FF=?(BP!5tr2pqJX;LwMr#CZV6I5vYv||ZX-&I_Fn+mt1NvuWWFNyxEsmF<%K|Q^*;0|YbWsy>9E1>LIYyC(6Ca_CWQx-zPXU9uY=Tl%;_d?)k;&v!rjQP+e0m-=ojnAst2`<UN|^L&(8ek0^1Rv))(nfE53p+cd@4~c$ll)7g7ZpB}?Z|ma_pUEr=-0%qEHJUzCA8?jR-yUe*w%0F7I^PHp5Bu+y!Q!6-;!-PxYa#8~QY@0a3!laK?4D<1;J4A63jA6w8mlHBh|UL8bYj}!Uuu+c-T&wO<@Pb}fQr;wJ!T%F=6;B51*gJ;3X=5x{8im^I{#*qejR!NpAvLUZ8)Ge{WTcQStJ9_s6f-qhVbS0hI>=uO0{ag1lO@Y{as&RNl)b(Jgr3fU`$l+XdEHV`C?O;I7vO^m1${rCHba4c-IG=)N3?wye^cTVqm3N;N(wOwrC3*CA1{|dA{xb;tP_p)&p9I2gP%W~JLn`}6-PAGZEHLMv@@^!O^yhoOs`%22>2RXjv_j=t2?*QU+$W}*QxM<5wS-wKW2&hG-L%)pCV+;<GDsLAJS2Dtf*;I*UQjF!Adayeo+s7>@4iE^!u-M+4Hdevsz{S|Xr(t8V=8OJ7{qG*u+BstK@2+(39^5Iu+I%=r~wbRJOQ5I&_Bf(!G1Xt?sZXSG<E(e^$I3xyJtV8toD3g4{0N9TiAow*5+!(`5CeHH-N)0rQqBm#ktEw`p2M#ZKP(+a+RzNjK0B;qv>j1-wfBuX$Ih8M_di+QlPr}i33TNrn;2H{Q4H@-tDrae|jueL#SJzxjfU)hcPm5&W|~3G3o7ff#jCpm2sP4k5-pTdy_bBtuZJ-1k^>>eo@Ex1x6{Ovc0jQ9%x@+6r9t~DBC$)sghNv#+jbTlxSKPvkhtnoV+sT+#M}NH63`-D)LCgFekc*oZB(CrX9VoAI8&d$1xXZAzf4}=W);<wipu+flN^K%52ZTV)MUFXCq2;X1w33rTTPeLaFnt0J{NG>@uP5G5tUT$L2(`B!oTb5F(&WgxJCZg^8@-tBhIwB{?nOu^0LR!#ds3L=l>2WkKE6d9!!4xAX*5&3yFIgAoZP$k63Qe%5;jL92~aWJVRX+LWhS;uda(C?y`H%MKn=qJ-#TU&n;3M0vq+Ab^Mik=GY7JeDiA*<IHl7#kS_&OInTH^3+`dm7O^1i~-^XuI#MDEMKV4O5Z8Tvd<~8Yj@SHjS#au|Z$k2%R(fTCSiTVnvpw%bfVc+ZE6YU_t{dnf*F2FlZux*rC)8jobZ*NDkvZ2TYM(tU%4=oEb&dvY?h&A^i*nWgF2=<0(9<Ze=Y_`hqEE<cZn5n1VpF0I;)2{bj4pb?|z#eT?^eWH|%fgwS_0qOe^0^Lti^48^_u{LUkAWGWz?>*V)ILv-XB-6Ks)ioX^HX}x|qP&-=H6!lDf115cz5aoN001FT*3fxbxkk*|qR!PfMEqz{}EodfRF(xz{#J^1K@rbD$Pp$#Y_?@SY$p|mvurYgaCV*MXu8NmY#y{F+rV5cup3pJZD-N#JhL66Smia29NkZVNK!bGj)rC`Q4JC81))f5aEjZxQKm0sk%&VlkwPvNt>bg*4sFN#LZ-DvEYP^7J1Ktn~YADqNYDsDswe$UfZnMxu&!-&T$l8fs({EB`a1dhGBN6x9N1N8OPce&t<SX0Ng-7>ig>(a(p-2%7q=KdxpfzhnrwPY6W3<2q+@!3edR5-gIRte3qqzC*+#iCsTgjkRXmvGJE05M}#>oo3W~!iuNW9{3v_q|?Dyny;v9`M?%ablg8lnd*HX`pcZ4sQ(Wnu6mqMJMm!9GC^TmdjT^nu<U#K7=URHgZM8!OCUW+@g%EG!!S*wcQ$#zYz=<qjA~mEaq`7j=!2uihjxij%o8vRR4~<s`Sn$YvonikZ`>i`o=IJOkGGa4h7cW<ukIJv0UOH8RoH_77q=X@u=7_#3f@;3~}{8Wmwj+=I3d4i0giD=}eh)Fj|a#1$xe2tzufHwc;;Ih6+5Xk~Twq}ydcR6vxWUy=LIEBtvde({&W)v`v{$1U<TDQH#b{_fhf8iSL`W~%vTW{~kFT~uHLP<eZ~DTR|Ov2cEzz0_p$nFax?lBtg68}ZGpzr=QOmf1vR%hq9R)gi9&2Be|-25OP4ev5ZF+JYVYC1Q3jAe}As6P};9+O7@C<LsW9gS4_OZVxKsZFq2OU?C!8TA2Qnb!doz9@wK-eC_=`?=na>JRV95ke%;y{p19g2*>B$j2OkE!8hO9<RZ^_S=QF6sTyY(DiO}<D(`g!3o*&J(@;Tt?>u_ZejT+exgHi4!#L%$%vh&FDn73FwB&b~0>~Y__1j^JQt+eYL>k<4&km@L(=BHbM$+0BFanPsfKlP{$tOm}Su-!DPLWD2U85X)4k@-byunP6_!y19Ia!j^Q~NwDs}Qupc-IwVaWf>5vX^maTVgF%Fky+;;2l#4xVqcfZCkZrfU5v=DQ?p=CDcuC6$h0}f42RJD-OW{DFMyz0~Mj!|5WkW98BYN>6F|<qQ?}_oAVGDbaFION(zP3O^37F%aV7d*HT^_(=0O9%lU#7KKcuYo&67=3&G!ch?=$ZaN4D^5YnrGvhnN6Ug4{P!Q`+tIJdHP`>+H$icqqzr#`wq7G=Wzxt{T3>x#Fi!?K|MHWhYuA)cCoyHppV8>!Y{+evbO5_vc(WFt2L#Epmb1>k++KL8EI=e8c0SIeW*q8TB$Pb`EuDf)*J?6DC^0nHOWO`zH)J{Hx#ZEp%=@r)@rb!F&lIcP&^x6<tLw_3m#e>OY+(xEPBriLKt*t0bSw@QnK*`}b^>Y|6Z4#4iCJaGQdol<y13LH_hPX;i|O7t~}2$S>dj&bD~$p0EcsBs&!h_FxII~ix8hPl~M8c2`ncfp(@_g2)aToFJ?)HY&VWscCx+wL~M{$IC}j^Vy=>*Q@YM(7wHi8s$Xhk#1C^H;N13#iql&|kq@F2&xn03J_7`i#n8G6bEvJi|XJSR(>WX}I&?1{!>E1A(z;NIJhdc{G`_r1kA)>&+4CbhAa7z&qI+Lkc(Uy1{L6+k0+Uj{XT~13uVfM%5f?4aQYi4P4g!_EAyGVlXqMl0&^Mg4v{Zli_5%{H03Ok|Ef(y(49ETUpLG5)G4UDWWFNNJRK5u$lM}0)PVtG~Y<svrzZe*R?-hJS{{SYO#y}oy8_%LSUbbs(te_J5D$@@9q%heiv@zy*R<9xIvD*k5ptsB`4(Jv@ZYc^cfR8MES)6AJInMEa3Vu4j>k^=M(C}gU64PXtmy@v$cQBb;Vx?_NafaNgJL0)b{r|!vVhak|ttF%+OoefvHJHgrhqg0-{gw)@ehR;pp^vXB206os@+d=OvPYxXbSfHLy_-dTjoxAynY_Bn9-M<px=8BDy7qySWS>EsvMs4|Sq6)zm|racSV=KEP7TPtQpy+V|e66wx=?{9G-HEEEzf2`rS4Q_;nMNAj$m?NDA3oKrtreRL7zc$J#+%T*E)iToLEOKqJ5d0++|JdM)0Sh}Wqp<q+a;z`P2L~W!S2>Le0532U@0v0ZgHv-vW2Cj>(isK$eV0^QZo+JF{d1W?ePfOp4*{^YRl4PEs$}>?*E!$C$oP~p&c`dMr5$mLeo26om6$iqJMp`8khqainx)ux__Qs@V=}QkQ=}@mCc99RA=$RgWeuJPYP<LELw)7TS_!Y~;0&AUliHM!}2it^Wml56-OPy^x0bs0~&WLK;pj9{^@-Ls8(u(~c-o6hBg$u=s&XeYt8Y)u&R`AC=o?`}*<#8#Y=E491y@NWRE-Z$Chkn}Sa5ir~TeyTsR*0myw1QLhA)o~RWXCs)tT=(NTb7Q({L-iJO=;i8b8LtFkq#8oKFJ{+xUSzVoQ{>N9v4hu5mua}Xb=nqNQ8VKbzvj0#8?a#V!_XZu!xj!l>>`#8evL);*FFzFutu@`-QW7IeT)WxmttL$+Y-P(1hW37$p8b+QGz}4LThB(U}C<#85c}^BPXPEzU#&bQ3?RX>WZ5?WQ(RG;u0856Jy6PrWNXT%ikg;rwU{le)!X;2)y_IYeD7+Qo}}yFx>@@11tGkpTLOa<kDl4=Dgo?xIWhV`D{IR;j_&ioU;Uj)ChR-w9m))l?QN8Ps@d8Cp?0`1#567KMc?rZlKQK5)nJ14FET7b%<~Y44C^3mb%1FQI&brDyAk5yRCumU`o`F!jJ!HT5<T4DP+Q!M-sCj|}_^ucsVtGTlxQ#!9*@snx<b*F=L@=ox8J6-+@{Ug+YWMtJJpT+DB=iUw1wt@RHG9<IEE#_*pL%}i}?qteNwRL$I!FR!$ymvmuD3qk)>xvnFJ^-9P6%Ag*KvO*6wueRX3x0p6;A=v=!nHuZ;#1`#AcT|>o6#NITiimT0PJ-$1SQ!_dquVNYlaVAA-H3FZr2ZyBNj64h(mdin_?E<XhDCOP)oNQj>tR=d#4aInX8K_@X-+TwJJ>*2&%nVsW-^=;Uogol2q@G>!7rhJI*{F`nlRR92q*(nlcGaPSCw4wq?gvnnYMQfYVtLks<eN7qBmN9sIFOVte^BHH!hjI6zBe}pd=TljCOCJc_?&5+byXOqPc<*8lz5E$igIwmy>Hnd_?g+#g%E}adMRCKF2^vHj_FtXo|={ct*7BXL8CP?(P%+mz-0XQwrUNax2DxXu^WB0!IT^ZSQGbBNd1h?<vN$=2&e<=XgV{X!xZzghe*nL#4ru!k2_jZVB+c3{w<yR+~!(XP*!qD*vW;OJV~U7<7?Dw>?e|u6nZ0p1$mBYY5{v;$gi+@CzOSada!TacB*&H<s&SHlBg=_2`L^8LJ|36yE<Slcb>Bu#Yhmf{jD#e?w@8$uE%H0qVl>qPREL>QOISiBOUzXk+<rSuqz75g%Ylstt$1Hk2un8lcrYr9whe&mq>}3ee*>Qf88+)d~vUtP%(syn)uE$P?xn*jDYKxraT2F!XRS6H*P`0dtVL!gDijMV`oVG$y?P2`q1aGZ=HhTFWn6={)9y#_{!nCz-A-UmfF?Op$2rY%PfZwhu$bkWZhwlkd<h`xIl;4Tqaq(AVIy*cGztwu_DYyd6S>J3;4FTVQZ<om?@<W4Cp0>Rzm5-lM_dgC1|&5+b-5w%w$8|NdCrkd2jS%1n&2lAj&V*T;y_=>|J-b=4$3aG7Hsh2JjWKY>93OmTMdc*Y0yWd@toz64&QJq{d(v?wlfE?aG2w_M~;8}VKU-D&@Vo+f09X(i7;ruszw2B0%aVAjsiVo$3WX>t~915-SkGK<TgpA&DiaCK4#V$HuajT9Rah#q19K(eX)3*p53P=yL6j@W#Oz^6Dw1L3?ocZv8?wQyCmHE|U2TbWi9?&mvyNS<9vrgHg0FETC<s9YzsvjfgcTXA)dUXpDmtj$1bK_3wU+ZMa2fwmW{W4gj8TLmpYWn?5u+-p5cMQjREpfv=uOwW(S_Qc*F8tD`;)CANLo-$5#pn)mTqkiGiI_c;uuP9L6N~rY&A`h@ZhQ#sjAM^azfCVd#q<n%(i0t<L-HBAO+Y-kVBfJxpUf`_H6X;1KhaJ`{k9=E>Mmcb>RH+mHBEB2qOF*(!E?(}eU(_s5Be<k$y|dn}%<n<)mgr2kL}$kp<2>YU9jRg?L?Gf!$;~zK4wn;rAjWKG@%Mn1+Mm?Scn$n(H0k20G35)3-01BQ8XR$@O|{ryYs0KHT(oh%&&8)1!Wn5OxWq#ICh0jTs&!D#jEt;T%Eyq<7Z9@Sg={jpXjOcxeiQ<Y2v|kZxN~(EW40-z&kBRn8iS)dzja-dr4Z#I9(>Aw=`$&k2dP(n_r3s*o6E+Jh7#AOgc&E!!@0GExci@ioh=ucEy7oij<DqVT!wZST_I<+EaU7q_XYNX>dgPyHlYVwIW+hO$E!^yz_Z&v@{RT9b5#lu1;m318t+UtAah&8wR`{QJs^N$DP<931SHP$_q(Kfb{eVZ#w@pm*ISZg&~e2D!!tt#9Whi2g4)eYFPWOd8`vMbE!|F>&ebS;r?R9nJ8M??);oJd=WR}=la@irVBzvv1?(M|ukJ9A+}qfPXOv~F5%~!9F~pb{=mACu*WTcQr^pJrIO`|Cxf#@Bx*-eGR4~zWZ>u&rlb9`1Byc(IC$;=32l&sGo21`j1cozx4f{Oh88z>R1jUyZ8y34HZn#^a0F-b0w7-S`uRup;En|mEkDrZ1=a&{Wm9uMcSVA&%f7=({eZYp;pnreixfPnBh~y_o9HSt`F~QzxEy$APCBh0B>ZLT{EaNHS7wle|_s5*0gg9+52*0z&Log^KVJLYL`vya&;a*E*94%F5wk#Lm_kCI2MS#oy&_O2LI}{SKo$?*AK!7)cUjPhQQpCZj&oGq>Gg%EZLF0!c<=ra{f#BZ^i(Pt2sGEn|0NwcIaW#CcZusjvjEnvI>(0=Y-DMem1Kh8WGC8&ce`}l57n!1sx-DOTe7^yaxb5g>zB~5obim^Idy%DiyC4jO+aZ}wVm{I~x+ryCL6*7fMe2s7wK%4POj|`|f0QzMs#y+A3+kmz5dX3@SQz9Cq3~YKR18a;4P81Ku~k@IB*1745+>kEKp+Y4`@<CB%y7B!f`P)vVMEjZw*-Br7r}T4&EN;TQ18J@5g6Y{0ZYt3+vMaW$-S-Q<WX?|F^|YOcPC1C6us<|YUGFQo=j!$WnlCC1(03WVuQiA1Av$@0K42P*6cy%?xIHh&fe9S&aYK9f<W0oH|a5CAVK&il}vwO*gBCNsRNipj`-aM)GpUQ-%%~W`Z6-AHCVwj8)WqG2WlT4^#3t(6;R7P`J-X+$YnjS(<LOgK(s>_TyXd)oq>(A7JO1C|4)9xgKlX2X2=F0^;K`^ALYaBjSg^<L$~&>ZD``T)`4*DkXH>mLnVmeOJKKJ8(RDPmV+%GrWxht{F=u;nwRl$c;AX<gzGz7ZAhpsHaN;QDJSSnosBT}VT90h!`=a6{3M0CmAL--W@Ss1?kg;ATtWktGA8=tj&x-<U^vS(HnRSn_GU92vC;$5eu?+{LFRX4zYGrEtHE2U$yR&lV+G9N{V=yJAYRX3H;O=4k6D13YNj}25?jcy$g`a0eS`O{&`N5_!gUvkg%(lbHKjF>bzj_PcQG6K<Mr{--gTsj%~r`V4SwDzAwZ`L1G_9-b`cD<9|g4RuTlsw{AlDNmuYE;tL)dpLA0jptiJLJ`Bv;IE%rVG$=v5Fn}2Ne8I-aqqDjlRBD=BHLUH?PH35sJMPDaK5KApWtlpBVd^EMrc7C{5mfXZt0_*(7!O_b9V-$@UcactT<u{y|Wfz#zM#PtZ_JPI^5%qRKi@<|JOr>JX7VN#bQXFI}gcX|ae9#yCC@Qu*!TYsdVtOSk(klv71gNh5C%cq$bMWl2#OS5QAFb%L)kf=8sz7;UCA%=dNhB$m*<yL_gNVegdPplS_-!57$^PR?e;Ej3`Mzi^EOnWCr}Nd%EKXu=IRb!bA+mcO>RmVzLb7!Q?O+rjAnoP}C)CaylzeZvl>^+w6Dy>x5)OBbMal$?FMt(9ibS-l0b0qxBQ*ePhV!Wi0AM@D&Hke{_z!(8#QZE+g0TJ1Jf8diu2|5t&!8Zr2qDQW*>It)qh0#P{ow^60w@Ah0uTpTQDwgL+5U7_A{KV$1Qyd~zwxn!*q(GJ`hw<3;dM_X@qF2#AyNcr%xv4$`_PyO71Jg52^KDO3j8iqu;_}1kn#T|75f{#{auvgW}}e3OnswJwd)HrOriS=S!?y7lh@J8onoSzyf3Lx`0A}zYe<PyF{F(~MwOYABx<l;-M?G-ui56p+1xia<(l!Qqwg;9=ZE6H7gC$Eqo2uWg}!oT_uup5T*B4deY^*D2;qPvKZUum+=JB6QPLAb1#3F@Bj;QpQ-6r5J4mU+W^~fau$2%`_*9TMHv165br!aZVVklWm9oY|o?fF9wvHHISYS3jTHo_{ZuY~)hmO|h{>mriov<yE_BJ=$T*UI(@;>9F5CO4h!#s6|Nq-*ABTGnOu=}X3h>}PqQcM*UCKOV~+!zRld7=_gnvNYc%%O8ATTf?I;uxWG3#rQpvtyEu;L8d&udMWa!30I3jtwK(kzoS`3eT7n6(_^h3$0fih19B+JHQ5Yvr$Gn8k&_2gE*|R9Cy!KG-){!M`E>$KZ#?$nuF299LdU;eibP70@7Ti0^O0aJ+m)u&daehO9pztX87S^w>_Y@Y!s%Cc-`^bK=h+2N6QNsEf_g&VZ+N+TDw!1r8Sko*qo2U%8=!qe{4#;NlzrWWAur1l+jlBlGbLG3iZm_%<;otjYb{`emmY-88n^M&iGD2k~K@Tqyz4;+CmAE8j@bN^n)%3H3Z>7JMch4Dsux2hPzbNCDW$YoT|cbs>b}y=`NJ3K~sfZ=3V+i$v{mX3`MU6OiGA@TyFg5eJexI+hf>Rt?Ti0j{1rZW5g1=lkOkkYUf<^_Nr~HFSZu!yuEuHdu-BLSGN6{qIwJBsl+%P35bN#4(pU~tx*z_?#(tNb=r2*9&4*XvhzrPN|)1F30sp8JL`^B$)bICi#cA+t~v9AKRYP!eV&`kr{VY}yXf>uT7L|G+(k4Z9;OKZMnry1p0!mZ`wG``6hqnAd<nBKI_uXIMDvOA9uG)!%U##snqoSw)?x(ep4oH@d$k)KwuW`}#x;-aGLf0AEuCY_!Q8oXg_SR_@1xP{{S>>Ua5c#8JIi6ORJ=7zM#yLtl^^@Yy4nVr@`8EAWV7V}!2_28C=pnUV8v{qKNCJ|0fAn~$YdmZC}ge|KFn=L))j?Kc{@A_;gs;H{#Mh4iVEa0`q-QPIQLjL(2y$@n1u3C82}!tKNJgXuUH*lnZn`WYYc)2n&+x40X4;DOag-FF;-QMv8XYyK_X|UZhA3_VMMaH@FSu-bu--a9d>QcATLu)m_?*wBH<8aDpyoDIYx{UNzEPxQ#DzlV7?*T!>8yfQ<w_tJ&cC@*3=g=P>E2m>OHcgal(g>k;x9yF2wmUNQF}(XP^v8JekMDh2k-dj*(bnBnd@=b;<Dnc>(jG<T5R?q~ZC2MIeqM>24@IBqqzTBGPrn%^IL82q-kwcz2oVe-H*p0|daJ280U{79M<BP$C{pb1$rPjsW0+M(E&GYS2VHAj$Eb;~8t#RK((}o7VIh(ZQlgc1NCEFqt`61Z6sMv?HQu2m8v!Azf(}5Qxp%;Y6<F3AP?h)0GUsL(UWdrU@T+4s#<xBN^Q^3pr0L-EMjg4wWp)jT|+NC`S?x3kj~`I9ntyoMi&W(-{m17!D3Ph%}9aD9SwBF;;%s<HMrE2R~y;j+1+;RED%zQ_d1dse1wg3P?cHRFTj@16h&^*+D~ltXM^rCrtiifSQIucWlD0m8xRfe22AfjQNGD;&>(#$D15BIWRej*m5#Mh0LH?Pv_Wjq$e_bKoA5mIwfphz-m3Qph!myj)8%pVbmj2Js$OVxx0Ee39KcwsYTQDE|<$?YG|@pA`wN4C|m@hXb=U1<8A^naC|l9d}Rp{l%s#=p{toOan$5dl&dO;fs0xO0~vC~@F0W7&<s}84o$%v2oIcz6CVtw`KsdHIm*FcjyE}m#q!m&v_ns*xCbWPizhSuwJ1HYx%8ssuqeH@T#E6zl;b5k27|$1pvJ6Xu0B%Z@E&+iRZyEC2WA4(rmy;`ZU~ydbVH5l{74e3B#x3aEQ+GY@g@o6*aWre;v7(;TE?NImYirt(gD4meuDC)sf#3e)vBNeJt~TzsHdnMP)`t11OYh+s57~VAfRYjD39iFRX^Cv4@XancZWfE@Xdh-YvnH>KN^#zRV=Uoga!*V$PY|Nu;Qf}!l(r+f=QmN3VfygNo&ME>7{tKM3K~6t@Y~DtE_MD#n)m<<Mb)1{b_NX5xd0p&S|69i+x%QtE9E1{7Ku&htxezf0wh)D`)lUQARi^5iT#3KINo0&N{uyiruTn`qgFIYo(>w)+z0L82u-u7GC^5E5&ZFt?)`{C8gK8ygy--7WdmY|Kp8P#_0EYl@r$=+V*(e#&#)Te2wkA@MD#*!fLCo_&Q;x(AID4E3MOsfCU_61|kqpfCG1pQS*}@Xc6PP_2h|i|Lw{X7=(X&d~eqAA3F0&JGBwI&JP{QFdBw#MwowkyX|4-hsMiz29ppKB#F>OG^6q0ZnB`s4Xd&zzuq*V#0=x5QmL%wfPabO&#$(h&MM_~H-Lc%4nSal0~|!~_1@`K-a6%cZ2zmYxaC)RBmQZd-ujq&t=C=$qI8jDqHff}mf-$Dtm-hkfYF9!^Cs_DwRDV3l5i5bg{&DQVm_Pt9kT%m|IY-Uu%6P#q@y+&^W@5IkUV=%N6!ms4!fImt&BCZapuMYq(wklV>aZ&h;I`rBu`d>X|0n=E9<Nhj7gD(eND}_M#T9;ZU#M3X~p<9cuXUnurI~eGMEkMov}eq`xRg6)MK?6&v~oUc`JQ9?Y#{0s{n5)w$)AsO0T37V<`uqbXqtY?5$Wzishvi*OLaQ<n)V0C7S>!NaIidEF=;RMIxC%55ySf9%O_H6id(~#ON%EQ<52F7?=S75C8xG2><|(WS*op;*3OfLPR_nl1202Mwr`(NV19BgF2@Z(2wYfAhHnU9TJ%f4|Oii#_i8B@YE+T&;maE6#Quc(Rt>|U><cZPto|s6XpSQF{F2!NMM0hxUHZ4*f2F^Z{A<0d=;?pn>I1QXIb<og%8!=dyn;3eDzO96aDv!>QBut(D-4a!sy;N<f_<Zj!Wj#{qbUUI!miPKADZ8F|zzi4Nwfm_h~K&964LSjWBrzPBDSLYX%=z0pmLdvJ9W?N$=$AN)6L46l}`*`flud6DJH>EPd?2xP+>Q))o&tA`eMkSnea@xlyK)f#$bo{#TQG44N)kfdpxteLtD&*q>~Gzq3cKrM?NfPDQ_a&Sv%1^`Naa<u^Dzx-ZfP%`0e^8Q|g$4LUuWISd<TYN>H!*kA<h#t0CYvP}uzUp6;hUW1%mAj~VC)-=4R$GZrTSyEG7muL7A6W_onA4g_n-<?8th_{nFB$e~by=%@;%t}CP9DXyB4h22c3m&k;<63&CkfVhgP7*t^1`$E39>T<7&6%ORBK?pz0nYgCdpIV)@r`44fR~(czJI1Mf*|CDHVh={$#{;5>bxUR3qg2X8OLSrWVbUZJ*eaXz{%(DDq30Hq%EUXyE~624_a>8S#5r3!@&cpcaj^Nk~zJxoTL$QY8dQc!?XpizkE&hyo{JuLO{?J{R5mb#(i2hazJ66M?Gx+4Cg<Y@Ew_6f*Vu7j(il9R<S?@BW##XF(K`S$nnNphG8z$eLTeV?ek&b7E}`ICZr%QB$2W+kdL4^=eayc<_TmIt#OV>;4X;my}v;eiI@n~R>4x5kThd=g;k~k)3SoB&8+y?cJYNBXn=#>t@=^8igB!&DiB%7oGU$j<ygR&N>8w(km6tE7aEd_jYU&`)q91Xf4w|;KiVmep1IxUi}8r9BqVSKNJzARRSnt75N7UX5|O6kt!N&<vI$W5MiV8lai^$w1`{${m>a>MRqk(`<18)CkYJ55&A)x5)QwVE_BYPW&yJIpHq#j@*2Ojrp1Hf;5?|2VQoe}{1)Pn0apVtt9B`d<q%goI;Ioc~0{|DF13$Umy4^SI54VlDN(1+4sbU~LZfYqo_(JH)^#}FEpMLJ#!f6-??2Fu&<TZ^(RU797?pC!#*Xg_QfxEuG%rfM8n%&OB|EjS|ui&bm+QtaZR#Ill$|x6w8=*{8uSKto4+HWAUH)mWv_L|h1fJ4MTrgc~$a`pvfY!Tx`T)gPz0bMs5}We^aZ>z^u)NK|3JxZe+c?o})QQ0DJY?!$=wt3A%=$d&Smivy)j0b!Q1SZ}13iHHcns6-(FaE@6dgr;;>j25#tFFBGHO@xmZxIKdNfr2s{(t`O;tJ`?(eW=gI<<&uc2>^*7ELV<V?}v#zH`2<Wg;3<d-m4c0Jwkk~%)$1FZYF;)Ti5f?N3<)~i{U<T{`+njiA<2AZv)KL&<o;%F<>=-QTaL^SHTI>9LZvrkI0mL$6VJ%l*lJ|bzvuQB#k4Y_G>2)pJfXE=wC#1iu~?sAv-Bk{6S_CjFW5YOUAW5Yxcu{c;y0RoRzSOVn-i)w?UBPcpGy<D@Cu%JqPldsB@693+`UdYo*dfkjT4|v9PFxDkuyOop?+)uwC-yVR;dS2o#ktqxII=D<P9XZJ`cU}UX5H%`aoh75g1nzgSmYRyMb!cT!8xnGX*$WL0BKSZ6=9WHKk-}PZ=p7h;4L<lK2Yi&>9)Hl&{rDVop+iNF{vW|DvcPdrG^Y)5J7ld?d=$!r5C8YRiNXrx%4uLbGl-(g44KUo+VmoGej5>zTdIs)Qlcy7IB!@L!(B8{)uTWHT^630St}n&1C%|#))hrig>{Vw4Fr;P=x#q>(v@|mKm{2CjGIoJ=t;KGCho6(u+>FqUEGE^xG%_^QNpS5N1A<~d5Ekx1B2JS02l<;_*754La-{|^CF3>UUS!tH<*PGQg6fpnu~h-sFC_^TTY0<){0EFFVKg=XeK5<r`cK1c(KAact$51{*^zMP8{5BAeogBvmPn4m**Q$$9Vt8O)qUx3?cP616Z0gge5q<Qy|Mc<cudAfrsm<J%J*H-GvV@bI>?z`tMg&E|b?jDk-7tI&ebxQ6Dg-YQctA=TW#!`G9w#Ck)1YUi9P{{X>G8U%PXqe3-_m`x57nSv1oxYFbcH5lS-MoQpVdz68opPuN6@k~mQ5h)xA8*|Qoek^$x~blXe3-o$7DLVnMRWq{KkX}$_tdl1xx2vwEm;j1+aTR$9p3(08tKXa?WuJ;E_<z-xgndmoqLvje!y=`}uO1-LZ;Vxe3*MT@kBb*5?29aBL42fa>seYoS*8(_#vk8lY4NDLw1WZbQ!k-v|UJ1aD?aT`4Z7L+&<SpjvS92yAx%k1If{9bxiq~S|*q`e}*$Dxy1SDcmNNrCprwYFOg4vWLa<{{Mri8bp<@(YyBaJnR0&0*L9sYtdr=00|N(b#8?3C4Gy2pgjtLf~W8@GBt%jBmzJ`Ezte6R~}z#K25K7Ggbur)w@(7oy0J|!eU;fB|s5%ZpmOg>V;iinSRFktrz-j7S`O?3K3p86f0EptKiCtFfFN%>cMlYd3o8CF*L8eFFWtUmsE=3xOq4s6RsnI^&Zipg9rl0j(n25HrRO{_wgq1$K;H8+Y8+MBTYl=WPk9T*055eZH!G;&bz!z08lnrJlt-d_2h+mrlh>hke-I~3z5AN(XDT+Ts45oLPjlAVKA6LI+YPGqyUS;IuVX!zBfSQK#tY(kBC#%mhPLK`D)6~s*E)-gDnE2}U5R?BSegi9T*I#(|BHt&OUW@!Bk`f%qr{pB15`F0%<jxP~qF|SP$_l4%x*#U(6M>>(6__RBuNwzy${VAm~hZOH9hc6x#1Vf?bM3th(8vH~WD#3HC_-=NhGw0|pZ5^|&9{t&f=#<X~wkw=XK?k^pkBImrLORUtB*0$1%5-b+0NZ*@6R~ricg1s^-i);f8}THt%UnfH;UP@f`HF!XDn6a_7zfNDK>o_M5V+Glk`pUwhEC0FnM0~knu6TUd_QkO9p&aBSi&6L?h&rcV~^3zXBj7TKqMkhz4_O17eq$*`~SvOynj+03G&Z4J~Ug!v5NMP*K6(}wR)GWY`uL4i(qPcTP6ZwO^Pv2zxL_MpI}TYmUnJF&s#aQBnZjE{uE=HJG#Mf!GkxJ0=gk~L!#_YD3B8Kh3yd01i<>!q`g_Xx}69DoX_oe7ydd|d2D`!pK}i-#?6}1z8L~|WNo)^0UC>Cpn-p`eb|-zah+z36HFIoq<k$MISj>IvfVp^5ekMr!km@@h+ezjxIgkg=vtgHYhs~_p{pChnZQ7|BcKJ_^q2R80(>3x{e=+MuC*pLW_#R>MAHm`&0y}*l`k#}m5|W~hvZ8XfKoQDxJ5RE0sHW_ySt5w9W{qkGP!4OL)3@du;8fnjg2{pwDt3zx~<k8M&$OSsSoahXCP6=@Fp~(No{3l1U~~%l~_cU;KY$-NA&0qI^k_?bnk`@JI5gJyHMqjvICz+^KqNbId^ak@HJ=2Xn&kSvGbANip@;J&|}taar$2tzo)1#wBY<!--g&KuE7UNXtZ^^EE6on<nnm(dPoYQ^zWD&w}u7@ja*&+zTWxcCk-{uVp>r?vAAf#%ETK(EJyVeZR}lG9%p@c(<c!^-%ZyBF@+hL1lJ7d2WIO7SC{+B@~!dx^Z>Fpvg~n^@-D!?peJ-NGXW&AksLZ=i^#|wpMkJnPV^>f4=vq=C+WMD;K{mS%N^D=OjTz{Gt1bx8MQX|iq6FU3{c#?Lpo}j7=C?Njv(&yVJ^ZcN)sDt)N?xIGz(kf5kj$?d@MMK$%mCFh;a5Y0*<UW=((_`UfUmKpiOzCqaQy~7g_}Rh+wzZfNOcW8ceqWCB8A$#W>JF>m)WbsSA7|t1L=xMckB=;m^@(^_M^_Bt=?j$wQM4lgeVxVx6(GZ(`90GNCfA5CHX9loBEu<TQd#j^D=le)CWO_A{reB)%m%z0ru(v)XXLx$qnJpVWsr^jU_ewj8|RuSiX%`P1}K1xF{&=#v~cXu>Dn5r^+aMv#xei;RPrW&zl<X_whA!{ceuFCtZ69RTm<qy_C*IMa_pf)aufqb5R^iEkKDOpi@)s;*L;r-@9&2@#i$Pjr|D1oU6UjMczrThpLz8(3DK0&l*LSuf6#Oy=1Z%^pG_V%>Y`HJBIdBx?auN@1^bsPWqpDi8XCs>Z|5ERfNYuJgmeLL+Sz1ox8j+qHW(hrGDs%gi0qICaPB6Uh65I7gd?sm~It%SJeb_d>rzHQ$XYKdo)|Z~i?m`NZeDrSc7UDNpdm%1CYnvOltKA9GNka+<f~U>IUN4TQ^vXrjU0h2cf>YSxUXf>g;;m)isBgG-xYO*ipx$P$Qd2A6^gpXwgWc@unFIAGoa?R(0{q6$40h<lWdg`R^CcLzW;j&2fL<#)Mk3i4QurV$upqB@FHSuYf@l+*U2@=Q6hhq3t63c+Bug>C2y*LwND1H>FayNeF)hu!y)rj&%ecNQP2V=PG-)}GA|OK!re46$p|d6!u@b6ao94)))e4m`l%W79<Zp|!vRZ5zJWO(_}eUIKABmV^H=E}%*+ZVfBGY=)n<-_f8M`A=-29IUU{JupXqg=P_oe*r9i><Fu<+eiQ@{ql)41)?VY5Q4p!b<|Ll$Wv7*Njk`|l<M+a-~DjXWG2lLO)%KJ4id<p-nBoEe;oYl+?ssmI;rQn!Snnp+atY<f}^t|2ullDfotDZ3e!8MkP(8+11%}qLMkFAo$_#CbfpRLDW$(yQN_oOE1MPK4MpH33fL1ZpAUpC_fC{f$;>?C&NAnKbY}%!t(paCK`eIGogM&Nj$P~-iuz-iv@tWpheqf@qrtGZSLjs3?$J!~rl4<xrAYtV{>GgnGp(Wm;c_5s>6uQ#y(iTHRjQLk+xEpKRce@OizzHgao~$WZ1_e4KsbOWaB8DNc_<5tpM&h3Jl6mOZ-8QAWy}r@FVV~m9Uv+qw3n#-jFl07@;&~)Zv2`LPhX)xoR~j?pTn85*)hz$)@lpK<#>XpF%1G?v?+wW8oGVWt~Lg{DTTztq>CDD8b%>AJXHe2SpBuy`HU-VH5>%&vFVq^LgeJ6wh&Zy=#k<Dqt;(_e2F`c%axLbL*VYqSq%8Oft&F}aM#-#R*sMf5eOMdCgcsKv5Xs<kzKw1mXRPcv+1xxoHTZ!;#%XDc^0s;_d6Mq65WZH#R>0Qi+%dOpG}S7vMv^dnFM9)#fmbl!?n*gU~;i1F&TY#M6{F``J?qR0zkUDifkx-ZvGss%4%dtQ_D~uN(@cj6s+wluU!hQWG0v)$sbD|F}Eif&1;G2yN37HuSO0yhHi_(pH0L+V9K~$P$|udkk_Ad0J#q7cSgGRpxr^+mfJ{<$uWJwurPPWzy7|rnV_T{O?LU3-zK8{U<BgFix__2vir$NS?IlcO|%Ijp@@K+9|MlDgl7Z_16Bw8rS~W@^0h0}77_c55VFENF)_(iFCr@S{?Mzvs-_d&hB+0nR0ShUa|TLw6KB^a2%$qhHLU4g=%v&n{y+A8Lr6;yN08NS%srGR82#K>bv?~PcSP#(X1ov4a#7JtO|99S_tP<djs^!X_8H^$%M#C|EV}x4>-Ys&7G`sdeKvIVPA`n#Rtw;6J(lgPPd$yTm?E4`ygO;5vi%1NBaK5iorB66>$|r$VB=kn=V*u0>F~@|S2B|a#4Glu*G=Bq*wrcapda{3yqQ+C8h3HJ)$Ih-ogm#Z3+=WU3g3Db;LJ53h*kUeJZrNJk>y{YSX}hu1Z65PTSCTC@o7*z<pL4A)%}Q+LTLpw8FhjrK`42`5Z6fo>lxOV<>v=}E{nBI<d|5o!DS>wYCf=4=;d)U*KBOecrZg|Oe$qEbh8iKAZNmm!=yWAypn42iGen7r4&FrsQp*`RH8lBl^R3#iD#thr?n=Yh;i&=*v{k_h><2J$!;v>G;4YwRfqF*xC`ymk^ly(2V2yes<=3YmS@WOn)T;4hXTe@R~a5S^~RvFJ#M1tW!e(^W|WAR@7hQ!6f)-<&Z>kzJ#(cs7*PRg-$~<$Jy&0vM+?3*FBqOKHfZHApoRINMfW?bZYsQ7q#X!>WTR{JqhVIWTh)(jhk`CCYYgEWir`*uWPyKG%rQly1QJr&S%QuHQ|<Q~gTW~Z5cX}+oBUkUOtqo7ej4XXLPje01ev`#RLI_o?E+(wPr&w}{O{6xr1@gnH+O%2P<V2rfm6SQypd6f0Ri%@La&0<oJ&uQ?@5hx)l|vJ<%r7KjyKwjQdX{rV`lj+t;s|%L5H+X{_gkZ+nYiOhS;3qtn2XUmCkLY0oy3nE<GL!iNfqx%frf~T<Ji*o9zMnftKJf$4{IT!~zo-b95~AQnN=dIrM(nnAFivC+4PF#%5e>VRPU@9L_qrpJz)8KGAU*@x{2<86W#6mPf9Cz)lLcYhCVV^-!U1(_(Z<F($;X)(^u#a2jvoiEMGzZv^!Fs&WZy`RF=fZ{!w^VZwXjsbb105f!%1uN4z?nYcm3jsT*$;7v128@p#n6+3HDx_PUsh<+o2f}%(8uw$B1SN`5JCc0%sLMNR#rNZt@GFOVMSWOOf1sRNYTSj_K;Hp9@duWsVWQfU@Kt7KVRy|Zlr(#YAktwkpqr$Y~CBH7MvI7x=#A{Kbh+7an3(r~dFXtRFN6-9{R4F=E`kagW`33e#Rkm*Z?s$KC5t8II6%mCxHiz%=IqElC2?>tJ4KHRu#_|;SLp!mGic*tq;NNi&_H%EOb{q=&7@X-s5IgM0{#U#p@qJtVVr`K#p#$mn=S__)^I{yB#L*WOq@Re2D_MgJvVU;TL|EQp<fg5qK^b!Db=6#lPB8PRyJIzkV<K{VY_tXb!3HIJ^rF{erH3qOg+XTEtSM`djthuy$=j*VT6`MA&XOOC;xKc0VY_VxAHNR-mYy{!_o@sFa2Po}++)o);eYR^nU4pogT_yt&&2}Ae@Nv0i+rjj73uF%Iym$>+%U)oidEZjKI~o_DPn=r+Fhs)<z1k>923gd-wXQNPc#BwEUHe1NK-8SqES(VL5sVxWVYGh=s7*4EQ}sq2^5kB`=kwEp{C@-KaGNqYCfH37TO!D2P<HlUz_Z=R>Kg!<_GacgaT#Fntuy+(=|SuutyukjnO2=)Y*3#Iky_qGi>&b63`oFB=5F-{vwJTCUExuXd>ydRzNa+r&<(*Jjmp%O!KM59@=MQa~wEF=(-W-b`ZtJq^=+$-OQVxau@e*lEA-cdz7@@-@4#hwOFXu;gQVVX1CA1ErS&B&kO6e-TJ-V?Pwb|-JX6q6Br{1-k(X|-CD^N$}OU*)1d1K=U4kzIX4kN7Kv242BQb2+U=F<M3NCmXU0iEw8tXAYD>Tghvw;xB^3Kn$cU=;*&(Aai5F;^n%pY%M$q##;)2bU^-Q+vUZmW?p!4EVv_#vqv$rK4qeg^ONDGI{y@+ERPf7}iQ~`D98Mo86U<r>?)5wD|5_Hgn#|%84q)6a_>~nBKM(PLM7df=FiglVdRz4Ce3-^6x%%m#0pUOv3vr_Yf32RAlMCQAXJfpN)X5hpDZwlX#4S+?r2@W6WoMDhx2M21S&xPiq;y_c`fL6(u&6lo_`ZOYZlTIx09{hN%-Geb#f1Ru+kniyxX0WVGQsSjz$cC+$Wc?zhd?ET0{1L%Bb#-bK0DgMAf+B?!bdA*TABw#N_|c~iOwOi=t?DdZohsUjfke_^XKB<HWWCgP=7XxGrM;u%Wa)z;`vf2;(ZcP9Dr#(&P^TY0+%c@%jd8de7%6t*<kdlLH_43QXb0g`np5Hw#bH}(@qR-{uocQKSS1g?Ij4&O&~Dq!Rb_;9wGP28@{))m2df}FsunhqcFE(EOzp^V`a8;CCWllI8$z>N&L8F@qi>RN)&cY;t0rV~U4^(~gA`9O{-I*iF2a^H)N~T`=<2p`y{p4Nrm$qBpQ|p{QP3;zB8G~80!v!=VCO$O4#?WQW;%`dG-6D))yD@l+7g67(RQMN6;efWRCE&<ie3!3E-~umXq#iu4*p^AxkkjHW>{5OTQfL&9rAM6@o~6$8YU}Y)<81roAQ;yE9q#&N-#ya8XjiuT_rdEVwQK53&=h3t9u-j0?j8aQ1p}K11u`#;+aFU9>wN_KF{C@-_Rp{#r4LNF%?xb1eqKE=kAmG#0+~oY6#2v;$F;92hS-fSw>tH<aO<nMv2Jp>z6^QC#;MB(>A&mL5bAG8fWpFwm1nn%0;cY%1Hn-jr60XVU;#4@?~sMl+r9=lNBV*#T~3b29W%qqsMxrt%eaAXp1NQCr=Kl4~524#KL54S#SwPvnv-Tb6aIfr7=i5L_au80b*m+FAzfH+)Lh*O96w!2{?~TVz_Q}BWk5JkRZfL2*FJh<B{4^^Y|~Fs2HD3P}2r*l_1$3<mgcuqPy9=p0RoPm^=vIr2?eUwBtkWXb*u*b2FC5Ax5H$v0AJjEO324C93RdK(zI0i<NJubmSS#hG-l>{V$AnJK0rQA}oC<we0P0+mGjl(+~{=I`X0w8w7AaoGN?u5R?Tmv&*myI0ByQUpS7mOqsv%*mcAV$8m82rtr(rdJnnT5dKQdAXK7D0-${r=4f#MXaQzW9i@te-h_C*tibI=156}FxcZp`FBqhB^$4oc(h&I>-n!CsnYUwU>UqzL+TvkzK49eEIB4ME2;yI54ce-6t?QW!2{^2zoB)*rs|`eU^xs7gA}*Gb@!Sl!F%4#{%4WSUy~i7l@wcd$`9YM&2jqZ5dlS_}GeiC*34B<|F^l|qpb372AS|?kS0}d>n#u#7E)eU0Lyn$~+nPrR=tisvp8l}MkuQH-@Iogdh$?DWNx~k8Fb)ue3@TB)O&{L9Qba?mOGvH-uloONL+F|6;cP$9ic#h=5=Vb`gG*t{9v?9@s`f2ov<(m7IuwA!sz&!^7S#$Eg{6t)-){T@d_{lFfT6NndmejvBycEd8H@6zYb1^1!JmX1Hdc=*G+Z<h-BHC@d=?kg5C>E!>L4?iBRLY_%keWmUbh2*l{&CMlTD}77n`zL^<ps1vLIOZ1R(QraC`OYOx-9_rjl8!1K_8^t!2%7u6XrZz^vm~**NFou1F=pr&<FaQ?zlV;{pA}ifqsr+r7{#)mYOWZ^UH132+5`flXB*1qN~l8^~`g&w}Jw8xsyO7dmPIaP7FzYq3b)7AZhxa1e8jQkioa#n$zTPbCEf&UUAAVm)Lcsj(f8S}q*7g(-!**)4(RgR7Y@A%J05?m6xBHeqyrcElonXMOJkf3JxLA(hWQf)%4y90YlZBH4D`{K0(#f{Aib40*D^paequ5Qdjt5H8daJ|1b8fRLpz413L$=SlV@Myulo1M(KVm66B`szg|gi{xBTP=X_#0ZdAG*f-1}@ffh;R>m`mJGz1`i06W2x~>!}o|IF!0VHUD)j0HMMyKpeS=zLvsPx92S<tzwUp=f|j24F+J4W4wY0LwCJo_G~op$fRj5CL6E7je#7=1Z-(afN+`ON+4^%Wbw7T-UD87w!N32xAfykRH@SEo!Sm40loBp~%q6lC{$vO)9M8_w<s1++6Lp8Y2K)Qb0(cD54mxN1l^RaSgkHMpNt&$q8N3$T0LlIXoC*81kpU~v9HWsCu8UeDIpjD`mHAU6Fzq8JR(7&MEF?CQo*pLU&`O^n@9>@$3;-IF}#djiX2m%IwXO$lp{xyAiHAZ~8E4$ylX1o>dV17C`OWIOCCS3)FXe3}foHR_noXWqtT{}mIiy|NRS9EwGJ>eUiYBnDMyBo%B5rhF=0`rVi4gxxAiQm4hSo%tdoXOLdw)T>UP9G7v&uwL}eQ;LETN=&&2yNS%#rS|@q$+%QO!|7lUC=4z=Mtc$sLeAf>YW}}9#6LPA@X(+A>@(ezY7WpZf9&v8aJwp4_K1h5mUlb&1p+`h-5_Dl&8Kn<=61zY21XA9!NPKS13sfU{w>WkMH*zPFqHk7Y!I|9f><w))s6ojh>MKt4&vTg^^8p3m<z8$$F7ak-Ry5+wE`nXBo3t0ZeLP9Y&q7~><*6m#+JJB-h4=8$8DgEH}zCU&wFBfD=xYl$Ai>oHd0PnF>6FT9jyG5@2cN>Kn)8hdCUPz>*^uCb?IpdR5)rxG8eI}p0634i7O?^!P-15vLbKgi7E?EKT1p&OS>lED<Hox5TXAql${LP9rPpgEYvjo@svx;h5G`yEmz+*l}B;J>6XRPGZ@nHrVkNCy4!xOKCorY=|+0=7Yl(zYK%BW-<a>$K~<#}v|WEkZ^Xxwc|53Y0n~{Ey$TM?)NS9?U3JoKNrYu%f|S3D>94C1luC_*=a($km|tc3;2Oe5-3gC0YQ-*u<6u==ZYnf-g9WOeMWlYn%{Ye_wL(4=M8FOTPDB}w{Vb-0bO=X!>;@3{4S&4gkH*2H6X?bNy!371(Krcf7~AbkAbmxS`sq@US{TT^HdIQH<gVK8F6<o?O2Ny!B2@L$%`cP_IgQT1kk@>Ef6>DUW5Lix&r^heK4GjC7dAD(Co?2<5|zAI*RMwQqCav3DDPluowz>ahw+goy<9QnD}KBgjU2+|A}Yb#74IYMG4|Y$5})-FaB6w12s<ExU|Dn|afgm(9Ypdz97j;SSb*#5%eITOCXTWSbqHxGjtMBE!28m@hC!gYNt!@GC@WrRKmvCIE|EBZ+(n4JDKRaWF^M!x#(F+jK<evG*{kU1rac(idf)h)G;gLNfu{^;lkit;E1_?JY~*&nOfxU#8gMUtMxPmzO`MjukFr6Y8LjoBjt%RT-l;eU^+|nML1<0Gqf*>;m#cS#DHB61a<Upv?s7M`xGyVj=ZA|!hg<|F66ldboj(~TUCc#T1+gvPFoagCV8}bJVNN~8RkwNz{>FV!q*bkyG!t&;g!p=jtDX=6hG-F0qLXNT&|hO+z!D$zCiiOV`x+D$>8HHAJFpP@TV%pcE5*hcFgQjy3&#>%b>jqY=&^GuAL4d8@qhb;su8}-_hH{I?HQJ#k}+31GfW^ztu#CSm_QX1E?1o=tLo?BBRNNbL3Kr>zY7y(t50Wsjmka!glVW^0miH?6fHpn^^IsDcYs&iKo)yyi!Um4dE9~9!J;u)(KJcyP&l6K<^}@Lb%~;&8$no?D|eliEcvjK5~Llp1ysi}tp;oprBIy4SE-6kcbo0!n`B1disaYNBxNXZqauU6F^4L+x88o-3+5WnR)g$=^Wf=fs0+szor<JMq$O^+1*||Rh<+ULZJF@E`HbA}?aG=-H4!;QxKi$b(f2!KVKyH}3<(Qj&gN79D+50Uo+$CfK)>EKP$aPhHdW~kj(2F0=zFvOSV1KwOJrZ*0G9=l5|&WF4u92`f4OI(UR~`p)o6}7o%FXeqOf8A5gtrR6i5lrPzR0<5*9&bj6=)$D{3y0YhYC<YCVV;P31Z(AbbScTqgJ)o#e{XQ4*#;a}csX+~`zoGOBk-2D9VXutFAX<~#0ph>!W{LEh`Y;f@rpSnk5XJmI0xr`5{6vYN`V9Dt=Sj%`qmGL{O-B+4Gj^mzO-xeKXcdz`3w%estULpALW;K_g3lp)SY?Shsfh<^#+mS?1b5P9Wl68{+F`W4no&6z#BS;#VW>5P#!tLiv@c}__$DL0DF9ZM|OHh}9`tB*~$AYn%A23QpP4*?!t4W_jR4TFzt?XujD_N0#PwMBfV;RoJZ`nK&P)BX4iq%=AW<so(=$Ac{pii_`&hvbu1d@8B!0?iZB_3M%nyq_)fo=~&y)!bR8)!zM%S-q;6cJBG<9gQ<q1OKr(eOZl5m%b!Gk)eN7R&QJuHB64Vv8D*YU<|ir12x&UaSS?KwMakUETtuA;)II6Y~PZ@xOM1FcYO>Kh54ug_|b58CGza^m?WIMjSSdRA=zB_XVFFx9O5|MhGGbLA0W*uM&2Rm3MeQy*D4!YCvu^bh30w^VVlAVLoRtNVYomSYPHyV<#og=)9f#&O8-7xU5q7`Oco>c78<6;=Z+53l}mn1PI4;pmvQSBvmYh%9&@2`Q^|~WhB)CchiQk`5@q4tyD~$dw_xM)v#pmiJPvJ<Xt%<yQv-JIOL8EqD@7SV)Ic`3bcNr`P5y+eczehm929O*Lwb45y9i<>l|8ge6={eFgWY(U>N)6IkGiC9{zyU+p8RE1-u=%H0~Q|(csd6-dSNH(t9n`UHhVs@U4goKeNZjL&r7c)yX6QRphU_U@<_fv!B8Oe)5CJ(%OP6;-PjbIow5228A8=`$c|H+2s0%}UQaSU7MUpqw##afrx?Sz@-C^93HV1L;e;va>EhHzDyUOW_ylkf_TxB$*q93sMwDo(k(H-L0i1A=2DA~{owrylm35kaq3Y!(pt!ctg+x_Sl44_WV&`zqTMJkdX1(O0;TXFuf1z1c3`;GD@IhGNp=k;VnkU3I@YBH((SFpLUM3o0tT9T7?uDL~RLM@4-2jS8X!u`zR<Wb52J6G0wZ>2e5`6a|j;bJc^bN;yTxYLoB{H@UV`D7xA*^K9hQGIBWcSv(@zIFLUcE)<M0CjTZ0NG*ExG7$Ga39rL9}TK_!3mjC<1Le*E3=W=*Jvwc<uoNM23fM6Gi+RQ?=tO51`j)_=8{W5GBSH9H{t@-dc()5f^Z@?iHF#HV_W?mlW=i{zBx-=J2|h;c5N7+`9{h$6x)i$B&HWV&#pa^u!NY3${Ht%gDOtygLkP))JRyHgW()JTjp6Mz=NOP+j)3@*<BQZQ6%>vD_fW2%T8`7{y!8gM$$FDbGjwf=EhJ$|ULSKZSE^V)k(@Bw4Bvx*U@mtiwZkwM;m709p!heN<-N$tj3eon;MjEu{M#{P_~r*WE%%u5lhOgwIGstC+7D%>pDFS@JJr-enxU8xm8G4cV<OGxx!VxVqwsqX;KM(ir3F{F?8dX-#`YpiZ@9L>NPFT!~My*IzQKM#aw7w%tMeQfHdJ@?Rc%svUuT5Qo%CdfAw2s62x5@}$PbJn$V{TP2BbA(!+)x{^8qkMxSh8j;$-b9?CbsW>}(uaS%q7V=JN$awXiR{2RvywgGXfiN3ARQIML<FBX*lN9WnNioby*jzq18BXS7BdeOSXc}Tg%)58262MwI7QrX#zSy*@_`8fnG0vBY&8Q5p9{~gchWuCBuJ4JP6X*8{E|`SHXZb)Tz`ub)QoS?^I44WSuqYK|9dn6F`HtxxO`oP4DS8r4mot=?)|)OOOU{8}FWu3UGTsVS+cj3vmxZI;!K+yDV7^hIjld2Xt<mJ&tdOyeD*QviY~PkDeb!C8&KnpqU#Tu});LcgFAKo&BmXdXqP`jDB11z{%Co7W)3ho<)>_CSPxQR&RI3o^0C>ec)j{L{AK<1Vktb0`_<bFf`Sc2)vZ{yaH6afNQuRz%jw!?EWI-5s?GYc9^fk<Vh)*<s+bCC<jAjs`3A*53jEp=*%VdjzmX3u4ZZ-_zM7l#n8^+EmGLT1wxFF;{r3Z*tlF)#MXbcUaSy}U;?C5@JqZe`-9`=m7R=LGsrCd1zfoWqXhc(c2Qjm;COw*dZKkAD#!7EN}1+J}*MgFn2%4}smZU<Q+My!P>Klfl;lVTuD&>Pq7>}F--9kv`0?O4P=I|fF|I2CcxRz$4A0}fJdGEMeEk^i`g+P1tDIuUqqWJ<SQ&Xp7pQ;A7#RFT64xb`4@SXOZNvn)~pTKexiT6G2Jotfd-ZQ3t^i9e={>1<TK31?VEDr|z17sLv{+(ibJvC6bhdX{sPD3jsm`=+Q5|CF0DcXxu}9PT(-&)2zv@w6y`+E>ydZ1p*4%3zYUfLmAq;7icXRwh=6^6tkZ(sp<&72OE0@_cB^0#S-;I@_aBBi;E@9{P-|N~zruM5zuzet@M27nkr*sEl&MwUhmJi5<=DRNZm-0-Vw&!BOzxNW`fNu8l01=4OeO1ZZ-m2zK!Rhr{o46yn#chfxNVL!u6fWAL0!rQj}ok&8s_4bkXb1pXNxzWRE&H){C3WzPgFLtY%nc}C$bVI5VG&JC@9(bHKph37pUw~w^~hf{&b9w7I|6s`^zQ*&=OBWAMyLyNo@>sJ-bf#u}nUC0&-BoV$OND8)1T1mnkTPg-~k=q9B;Qpu~E$#Q5i&1$|E*-`dgd8ZFV1*mG`qd7HupC=mBBCcqn-%v3#w+Ga&R<yXMaX~zrbMZNV#B~P@y1DO-h(zA@(aPcFCqZ9C7<Aqgl=8xtlkSNa6)=qIA<}^-HE|r|90Hu?!Y#}2y>G?m_u$;K#p2ZA{E_%G(Hf@+MF4e^E-vmOWYu>aN6Y~2f=1OO2$#x0FW@^*7@_9Q1tx`3|<sa7)+uH^dLFvLy7fB!$O_)d;=fqaypGA00aP)`YQ=fxzTf{Z?krAz6>74oRS<&xQN9`jM`d3U4>TUCa1|O=m_lCwA%ggdix!qLQI}*lI*uY(}Exg2k%tw6)<RGp(40-Sgu(>ch??WQ@@q@GI2KToPr)8Y!mj1%-*-UV?F6Gpw&)mp&PVdF*-`Aeh+0qt-;X_fRJb>S#~Cwx5Wc{`H7BRi-GpSy!Wi>Pk*ZrlpY?;I1Cl+U;!$6<Q6EvQqBW|yPJ@PG+~+AHm=4U;k$xYC7#(DDUy_TY4A*XSp-2?HU(T}0bT)I0inxvokW_Noo*|Aj;+<J*S_5}`rBrwb2utEZsJe-Zf2xf>9nrZx^1_9c4{@NoowEQ%w>ap+qS+&)}!+uQ^zzE3S~kW_t2!BkHk`1ap&EqUBA;km}c{G*=!)kaU2fRz1KU!q>N_x?cdM-e?)!ydxZk0qj`{A8v00{Hdt<YUUSYza((lWRGabb!{LAo5IB#g!`VEX&Bir&I9rE7;v0}d!U4-eIh*TK)KSVlyQqT$QA)HNbp2_d!iHU{D;sQ7K4q4CpTy_6p=;i>XHcj)T@~`i$_tqc!Y7mgee{h%#piSB9E==pZpctITA8|43=knAUABNgbQbAI9_aDoY~ETk%~FI7^znQBGwatiJhSVkTc7n>n`ISWD!A=>ZMtT$)u?u<V;DLZ8`|Jkc&8VCjNvpI3pq|%dHb5d4pWl=@w_}efG2u&2Dn10zC4#SSXIQ10IXZ_H2DINP9|n|jP|jKKv#KrJdaM$&*Uu@{7>vFUZ7QJi!0dbhf^R+GMwlcyHCWik?Lsm6o5T{68nRaJy?z_)$=^k)hr0D{H&V9)5-gE%9XZXsjOBjO7<{~I7Yc!<N%@~PYoq<)v;HYs^b$Qti&KRn><bAY2|5E_rUP&7_>Mb0|ZvqU@i_xnkj#T0d^#*j12|5kBPI1u`hR6sV3i|qmvi8!67j{*Z^@rjxuoymVTwp^WwCKC>9hu+v3`ALNa?ViI{?l0oMjwFYm#j5XWWyxwZebV>#}QMt(p0SxPUR7329%8$8;aZ>winoz|aItF3o_Hh;^qOGTqjd;1@@PI0By)4Xddof*w+bpC&}({5WRbZf^s?|4#sxo{)T)4Z>w_g-|ZS8U%_|GyiZ&f!fDemiT!)m|H6>X=rocCxB%otk|{x^&xS&1l25^Z#Z<)Y8x9(-*?3gHjJ^iWi1t)k1wN)Yp(T^yTM+Zc%25z9JF=GMXNcAR^KtAs`Y&ls_k1DOKhTkJGD5O2_KeJ9}j~27TffXFKk8?Y;&!sZ1&@q=<PmCaF}y7Nx)|14BAY_Pq1#-Tg(?2Q$jxKwbSkyK>wN>;MC2g1peGmZY=F)GGD_S5G;q#EWHBDO-u}I48!k#cDEJFqmatVL9b%Uj@x#y(~Gl7kl&h<I;UMQaQh?+NAfj?B}FaqgZ>q5jQ$8lgdwmQ>JXth-Hduqg5S0!b@05o^t*;O-LM&7-oy$#nIvHRzIt~jGU1n!B6tXS9cM{hm{HB64G>{Mi!R4QG+h-`cpprD*M}6w<+xlEws4ZA-v#6Z^wxLD^H=sz7&pb$_erO=~=Wr-(Q+?q!dd9f}oqcrQ2c?O2tA-t7t3sJkKjrpfcNQjL@KD;#kFmd7dYU0V$YM7^>QWFi$)M0Aodprp_57Z>YMDPegeyWPthurK(Icawb6(Y1QG8pgP72(}s$6pF$>|5+Nf#QGzB8FEPHaArmR;4=Iu$00~J)!)ds_I-I62uA^aL62x7dt1k@=4Jaih1r-z-EeS%QI-@|HE%Cr4@Ac}ou_h~)n9i@#vrE=2(pTCX!pa@7{Mj~p`QMdJNqfE~HCFEHa+i5A&S2nu{|xRHty>18VSL_H$ANwN^I}jP7|6=4Si91Virtk6h@3CYV|2MSWC@luvc@WxRx!F$1o{ItG&Cl$f=!?teK8^e0-{6m)KehC)PSiJ6$Uh7e-2+>eREo5QA(3arLrn@k{_*ZxDvQGpS(&2M}$^ZoYYv(De0s}*uG6=dmbfDhgsuyXz`3OA%W$4p66ZJ)w3C9nUJ8<!>Fa=oldoL8AqbYlp7U@4Ifz8d`J0-;7V+*x;gnxK98v+Qspj>>8RwE`@Pvf0ssSI7$6!E2t*QzI8U=QOMb)xiqD5p<D)<&78D~=2xMRgIYSgcWM*b$XwZNFq@gl(pTOHMLG#ZxfoOwPsB-i$kg*`J;7+aRM-jMh7GbFpN$nBJ{<-2&Cm19>pzH4vBf)>JL)S`-N1S3I&DI~{9N12HW)${K`%DnoOU_WfEiq*n9Pgh8&Gi_sCNkrZ`V>4E+0S$Av}q%IQ7@{JDq1wxn^OT7dh8j^;|69#A`^<$j+bDZ-b8`ckQMJn#kkJ`(oXx5KqV_NZscwv{xy~nQuV>mhH$}rFEwK1mcjGVQp<1y4di{&fDI=Qk8qGIWi&$Z(7;naebAAT)!Tn#_#S~|pmMEio}v;X7MJ%xB<kYJD~Ep%Q9=<$?12D;<MRm4UbP*(AjsKt0|mc}Av94PCfqr@;*j3WVCi51rviiVa8X*L=GQGG;~c_4_1>Dho(;cLDC$HKHZ7j!9!$D_J0ZhP-D|@|;f~1ZPCsGf6$FhBTx~-X+d!f0tX0M9LRnI*Fon%Jn#t;yV)A?8Ae{_8+i<7Wb%@;Ybn*|+2ur0ZkABNDR7`-yubW$5pOykSX9pzhsmNI}9XI@uHix<Fi!L;Y`RV8Z#h5p?af>kZt(aXt$=%(LB=h9v(Ie6gvFOp}Hl8yy4Hd7~cesQW5(^C+0ihwkKSgvbUEy^dBtesb29p)o+&cy3><P!&wo~bAq7EveO4wFBk)C}TYzt`@g0mB}c!HvdY)l65#%2h<>>%&$MCe>3DI?6H@i@!gr~MvS$OzU;A{r#RM@Q?((A6Ay>qnxLk!oQK{?0F-L%26WnzS}A*a!~2HDg{}BZHTbQo2eMS!Y$Ko)FFZHZE)DY8w77vb*Sh#$&gb%6iT^ck3RAPh%rmPr*cLm{j*%(%<4Pf77s{VqWtHfhgv)hq=SB#Qbtjjg@BA8GE98AP%>*`$W?CJJ(%9!#~lb9cCr)3MIW0+Z-x@OfE`CFpaQ@m#zS(%yyZQ_5zhqf{U`c$XLc6m1U^l%5U<&{I~b^z=)l1dMbg*IDuw*qseJ<mw5&fL?~)=-Ln@M7tb}qdh!5cRdwAexhp(q2JsHNc1EO&s)8D0wXvy0Zk$KYoOQk=>iMRRYh7dMr~tdO<Q9_4&|uK)HO-dabAC$S@=ipg9$0KTbx?5wWZjmawV`FEfv-aQB_8M+ee0;=gam@nJ}xYBGC`l5DeBYhv#`#QaaN+5xdbL`sMZQiST5l-8lsZRRgzrS4>yvTL~_;rJXLf^=apS{B`x%Mo%H}!w2DYvQ8#^{PPA!jHyVNdYk&+x$X;#7#Ly7i4M<gh7Y0pwN{Qo&YpHOe<+#G0ihp-^e!>ErybR;VDb?f#!Icgjo)@;~BnJ9od6C$e^VJ{FU=}o688E@^xTE=jG#}9E1v9Obd7^2lR9BO|Ey4v{t$LeWpJ1K&&LyBiiPvDBQIb=HPj@q2)IzhmG8Nqy#jCVIJM&4*^ETH9#}yQfC+lT5ucZfZ!N%}*s$iS*Qf$YH$*Q6`1R?W>%li1P?@imQ55ui~%cI)#xz9Dq8%pP#35|FT{%Ti5ST4QT4lWv6cN>Tar=l8j{yI!pN3HYjbx5qJk6RDs>)U5HCeXp5Q3u5&;p&YM^6R}b&c4~&^(RP+hOOP2#tg}7x_ifG(FN$YCk!Q8+)S<2DgytBvDEz&h6kJF)#6`A3&wTm;MLY@Fv8s62GXuth4ly4MZHU{t_+1%$LZxbJTSh6?*pc}t%<hyd+-!?s!>h_EvnVBuL!re7`zVN`CIf3g2N^h4S=}rqGp_mSL<Nb0~H?jt=~_F4XK=nu4zvZyIjP)I$8UCreaB~>`I20aPe(~gGc*eBbTGr7o;=Uah!b!e@mIP$gai79RC2RGzCD*g?oSggWM$D`{7nE<l(F1yuk}#?dN0w?#F56MsTl46P;D@2U3DA%%(w6U5ZkSw~FZP?`r!ECyrnw(=dKMzRFRdPVbVOAOi#%>Fd5eoCZiBRJpxfVEi4NT|L}C-<sOo?#AQU;#gRbC~$KIFSM7%g_|io;ykZENLg*WySEjGIm3)~_cN{BN$5T3*bB*kNc=*-YOJL8AY?go@Z17*#&^@uff9`L9Qn_UD-=D7ed>y$+>t_~u8Z4MqCb@e6+~zn&{epB1Q(k1;%T0}br8TzZet;z7bmUjrI+cLR58yYsbB*EiZ!`e^`Oz5!zQ0$C$=H)h8(iG!8X>0CsNbHfZG$OvCyJ!vweSqcaEaqVN&G#EME)+y1y2ZWrdSPGT5sS7>=FmSL%NbUeEO}NUJe@Tt5iZt+gpV1!q=AsI-W95uD$a-RavyJ>yh|uoq7k`Dt2ZH15%KTY!0eE)=@Ce*=ai-z&uNLZ^z-(wq_js&~$E^%^X61T`I5RY3sFERc$&<sF4BDLx}D1MVE!MR!sWKZ3)*`YPrYqn+k*F@MAE{D>_%BxN!wt1!may%`L>gOPN`XA*oyeAsV;rXnCClg#=^t;^2Z&DZRoaN6e>08g*b^`=QtEL1dgii*YIcR=XhnpC?2Rj!OX&RLtl@q2=_*i7T)8wR>v?nlr}*|=I2NUXjkqhm=2+!cZdvPriO2&mz$$n!!uMg^3d5c<&Zh+`sS?v@DFd<(A!TN=H<N%&AF;xmkhXOv?DCwK3-qnItM^d0-@6w<JV1Vuccn6pIM0CkorEA7RsdyBmt1TkpA%uT`4bE?2pNVm@?0bgINWTA4*_0Q_h#Tq@#CWk$QbVTVNFuihO7ngbD`T{#r8)8ImTT2PR7zUaDO@SFu!NFejP3d^5KDdL=tR%c!xM5Cb7wizpFp!iZ4m-42%@thp7$_%89#XsWJl;w9q8BnGJfb*H(<pD6xBtjL`_Z;f8j42AIbjyXPU9Hy*Rg-8ZIcPfqeQCDTvRB|gTWXGDxQ1GrbwsOFYCw={;Uu;7@b}6^LTQy=L)%WDYuH^4RQ=@Oj12Px&B3x>;L_y)?fMH^#+1BBuP6MRH#|aD<*?)hSX2y$CSiD5<W>sgpU_0mV_ZBQViREy_E<;d`V~EjxL|Kl)qI)mPejVkcP-c-!6`j@o2V{$OkA^Nf;7uGhWy$&92$Hhi{-m$I?p7(4mT9TUbe=Q33N=AUDXknvG8sdXl(r@XI@=i1`vlPYxl2NspVBcV~&;E0v7wXUlL`>fKJD{ig!kjamF7kfg_5JR>T~5FFO+I29K-wRKu<w|yXjmz3OGSY`yVIg+eZ@feQG1kc6hjdHsL8Cm`vrUA(y$(~@gqj&7WDHao+($u*e6uL5Hs)U%KX}Ke8c-#tiL;-Qrkzh|UrIS|bcTiyievl{{ay3DsmmtARco976pzXTuQ*DHQFpYePH&q7>b)H}6xa42OO7WAR<7~LZ%@NTd%QV+{%2^uWCGrpe2;|}@ZM9SS`Z>o9X3^Btf$t~Rt5Xh#{s3dZ<GDc#x$Oy%;Jafl|Be{+b}AhPvPJQ}3Rk{nnICN4H;ZYLIbqI}R3Uk;C{b?yd{{yN2HC>{7>rBJKchnFXO3CUQ|*K{(x4ooyUNQmn6l`vS?L7jjbM_*Lfj5z>dE;m>oG{df*xs1`YuwvaBcHnlB4JY;7V7Bg-1|p1$6<}f(dn_><#)4>rD=eXJ%rkbS}$|-5UMT6c!1y({oA~7_?g{!(waJ!a_0gz$$x)fU^5I2Us_J@Q)6c1$L9jO+>ooonNsa*n!n<Nm&KiL4(_o|B0{A=VFxMo?ztvQMwjpfeg#x1ziX;rG13HH$2sPzi9c=>+5+jxqZ?sE~K-z&Y_OPwGisTs-a1VA)-D&e{a&q0#Ra6b#Vwed|4j6PYr9nnj(6{uvbtDjAa@>2m`g;ihY1**wzTDr55(ZSt^fa2SzNvSMwY58|$+Ka$d09v3?|%cb49~^~Y_27yc@+dY}>Vhg>cIlt2S?j4*kH9MI_Tp-az5Z#$AzChAIY0G4BH<gaaXj-vo=pUvG>Ms{O-8pOxLSL$_nZ#KY`BgE08>$Z3SXjC-F>Mg+6??<wdmkI=;U|<2x;ZBGvTAS|*K)Yjjl1jITUp&+UX~F>r%ssQMmb8AHx?0D5tIykl7Q870**nBE0*7>Pb}SMGNGR2?n`KNi>&0GQq#0XJHqV5_2+Me5#jgtCFCr0^O)rw*I(4PCw4O50J`R3*cV!ZRJ(R+*nx!Fb7;rN>#hD;8Ee$tQ1ZTVXJSr}f!uL5M0+JfUXfot=Gzmi16|a{rZ{{lE3I`b0d(=^1J35nEb$=2t(P@v*K1R73-F$t7nPU>fNCt1od=5$S9et%kQnFdGv}J9SSBqrlytJG_J)y0{YrOb{#U%ZE#aBIC+hVb+P1yl+N@n&b1jdFrG6)Q6HW06g+|YG>{zb!q>R>)J@$j)k;M0S-rt2697u|}JFE!xGj+&S^eH^nhYY%NAfzGR7&iM*;nfwSh%2&AO4ZJR^p%R7yngO;_?iZ{PsLW<R;2!Ugkz%$)C6R-MG%@(w|26|Ho}UlHgK{_DB?RGJz&uGaUCU~t^AwI?G9hOASHX|eH^yVLSm!S}m1C<L6Z*)<7tN$+R3G<EDSx;)cUzw;)W?&_!U?FU*|%7<yXhxS--tHKbSIO4)Z<_?JR)~c^CVoMQar6CZ*B8IFC*=$KiL3FDr!Y&6l#<Q`P=qTp53crv&SA#Re%2nss)Ve-El>&ugmt{)-A=PZQ&>a?RZ&IAu_A=lFd>pe^KwO3_kKkUTSXLo$r&o6A-uw(0W(n7Q&_ODw*yagxzQ{pLY~AN$K?U8l7Z|SesYb`Xo<MZbhFj`R<S7d3jXA5=|$UU_MQ3qSMv&IRtZ!oqEk`B9u~pq>P)XhWcVhW5x>cB~)53Tkc1X)Yv~FD4<-J77NT$hxkp=s9TG%kzVyJPbk|`cGzMJQ(x(5O=(F#cJNN#77*YJAiXIs83G7sH@(!XAd&L0nwPp3=P&1kWJr_~zc84D&-od*v{b`bX$V7U)kB<1b&JE-rT$wkXlBOuo4}SVDPmqi{jpbJO?0r%IvuM|25p;sh<blfkyLXNeklACU#WHBfcYHel(cNcne4irS+ucxUzZDA&6yA1DPbLfIKGCUZeP;+?6(}Cw`76nrIZIgyTJ?~zn7&vA`7C}1%ph)9n3NH;g04*X_#}qDhdx8d@NAHZH!^CSim_gu<0t_l6rt37A2BiSb!2?rr`7U9FFMt&~H4Buuw{%?*dUButE_4@Jd_Bj1d0i84bBBzDH&*zeilTr%H(Jbfn#Aq0!?!4c79<5owr^aV@Ia(Vhjug31k^y}f+QDW(Rm2tbUP$o<(hcp-1wekP!L1sevpYnI@I)S$xVPX(x=SPH=Xp6()AMh4_zh82K^^{1w44o9V(Bbfw{GgGj;gIaHi&dwm3(FZr`bqB7y7Z;mk%&+h5y{(l};4WK|qqjEEs?mze67^4C8Po{)JqA3Mmj<d6elvBBRa%91BkM?rmoo`d`+Tyv0t58-C?YS!#FA{Myrj!q9sIKKIST!{{mMCpNl|0xW9#GeJrxf^n~pbA8z|y!f-p7i6_&mYfI4#iLH3d-r5^75M1pGpNQ@t_ph0FggJ`JOtZP7Qlax9=8;WoOD7FU4G&85u7wU{mA)M@0XAnx%B}=?FL)<M2lSaY>(dCV#w}8-C?{+uB)j~M0L{MOW4-*>G9mDnc4zPdPw#s^?ydO6}cMze!prZhF;-X=tvPE)-mQh_?v@T4m6jhH{t0^Vnw4&kyiLC|>oB?~DO^K;~G-`!tFqvZXn7C~-gr$6PEtC-?;T#U4*7ai!O0kOn>voCqr@)9Qs}Mg%RM*WDm1lRxmoAx9ITeFT6!-^S{1A<5d;*kduiMg7uHuyZot4a(=Wa*SeS?b=T%HIr7(>*an_;wJ_ZVDO`zqT=Ov4TntdRPjk~fgt{Pvk{emdnQ9#6dJYILGUey8<VQ1ty&%DnBe44vfnHYZ_cG?{f)P*qByyBcYJbF6<nC!UzHEacFja;5#Zl=(S%vt|9WFK=YkdjjHQBE0RgZyx4aSiCGTI?LIFsp1Zq1F4jAS+7ufrv4I-BGKjV$0m*tDkUi}FtjlKYCVgGL$g8!JC>oLY#50Pj{IrazpbDIVj@OBz@_yg)k0%v#!1_7C3hz#hZI1BPtRAKwep@v%^~?YKm^QLc=553zEFN&tSvxj;bbcbAqIZAuwF%{YNZM&386ng%?ZsrwLP@$n}%tn`g@y)Eq!}*+C<laQq?dO4(&+&4F(^57v>H7+m(-3DvHs31A&GCpGHX=ip=+OjdOI5bGiw5EmbisUFB~^kv|#&zc$2o0I=jp?G#h*OB0xxrbzY^3dMd75XCg+gFZIzRz=TkS$z*!kaP5{@fA8kosV7ckVlM>1F+FC%=O7pC6zM+)e(m(#w0mFTnn2;FKCZ>P|~p9{4E&sCT`NSdRB?c_5*xzfnz-M0|BNE&<YGlk*#LVYf$#$sS@U_gO7n#!3YhRg`@R~i$Xv`SwW=r15Z`xr+KSlNE*eHR{vQM+D#A;riG-%kO#OeTh44pD-MDR;&qM(9DF<)Ut#i(qVxB+p<s)7u!*b5&?%R%=vK!+)})p78E>p}i*Rq0mrQ`Mk|9kd%KD!5+SyHxtr~r+oZ(7`UKL5!uCQ)zB@v)2g>SP}E5|oh7?TSK*@2%n>TBb!Y|(y-wtZ;c63FLodCM?K1cD%wI*lo{rxWNe<|Du1o1#(t2XNzH$Py6i9TI5!Gb~<@C;zE?+2jdz`!zV=RqNLA)qGG<H>~Gon7HjnW^X`$a;x6+KRXT*_{Vmt993ToPnw#@^|&i4%W2YuW&1F#VIv|T)|rT8##%%&Tv{frh-8{wVg$($n*_<2+f2tCs%Y^|Rtw*2|1e{a<Vp*JB%hf|GBSW|A&c<}oRp@k2a=(XEc7d~()A;Oz)W6EjO&G<4q+wE>R9Hk1m(D$iZ;Yy#SkT53@$Sd6%kyiCMw^qZk3;-y)8Wq3HL9_@!u;TcS~SIj;F&yI!u5cpqD4cLE$<o5@d+lo!I`v#3MfeI_?@zXD7VJBV12`zLn5lBO5x0^O&Z+bE4$Y=KfoSh=FyB@Kz|`H*W6^0{7EK)F58xXMUa4QQRHal+&z@g#!UVG>n$fUo=grxiZIzARiQu5lijXG*+<BAjLJ;_}z&#s+m=47<ahlj{_KM7H}Ix<ti75y{><L7=zWw_(ipT04B)`?KW{5<kOR!J(uEuQhAML6e(d8wO#ul53sG4w4z@6FI2DtN_G_>pw23BbPaW}X<BSz|1RR3vA5k~m;%PEdXOP(+?F%<E_P~A`2h?jKB=c*PoI|2#@yR<#v2+FXg}h2hy;m&h!hTWKN}P&QhDN(>`ES{zNn`ssP49<&PWMgDm%Tsk&wvRf<kz!Gbm^F4d}I+;=q9Ro8EaY;H2YQ^SF4(ikciU#K)JsKxJ-cM1c9oKOCE)S4aIe1^c5C<$#e1lS~k|kAA5;oXmbjjT1|#r?p@HW!E%2m^k)-J94U)Z;H|_{p>15IEGot<nnFxUqDP2*(WA_(%eY|SftD$lo083?OdC8q%^HpXj|#30mhVifR!F1t!Le{tNLr2_3Fg4Kp^E_w+~aj59qtp3$2Qu%n#4?5y0x>JMCGso4cBloH^TqzYu3QD*NS2d8ryXS0$x*NHVE203a12K+5+2_$ov@<HGE9m>QMtsBFf}OVwyjY%#22q3^*X@IN$sGHP5V;8v}}$bLqkZ|)=l1K3LhH@X$%KC>M%h2f`QPc!hKsT<=uif&>rSm<P8C>vL;jt=HP={+!fLn({K?vH{=2N?RGoC5S<*fXEnIMD<*6--5Ts)0n`SuoVJSz+oIC`Vj6G#qZ~OZ+O`c;F9v*UJ?7O00Uzdg~)ep*h=_vvLECqKFkJKpLuQ&Z1F*KLYMiGz{qZ8Bv%L@!lcDKI_m_VH5VRi!ebS!;d5+I+#q}y-U{cXwXCHVj0fPHoSNqUJ?&aR?*UQZD1|LM}^9W+N$ofq83cR`}9`kd23;}epOZ%58Cx0*B*eH4H%K15;KSEtye!g$6eg_eglGSHWksotP;`;XC#eEkCBQ;Na|L(dOQAqI?o%zT;?82BmZXU4+u1Uo^3vQR7+U1@}CWlz%_H6Y^q-eBB9iuld~;j<ZJ|`eH7zco29q`UC=@O7E95L8C(l`EVi*1+m)K?ePvQ0{lSS?0*^3h-PO+0X%5qep^;Zf{!=W-UZKy5{d<(OTL;JnCu2^7eEgc(O$O&+cT7M{(WnbglG+1QjGq}2{wFg<NiY+MGyc+ml@^|~D}64TwB7Yr#gZ59)zRHj_nnpD)BzhlZ-9-;bRrFzqNvMaz>5Jo^ubv?z9If?;lb-9EwSKaiF(rwhqDL5K{?^G6y_<#V$Pu?KPuoaSgA}?M=a-tpIBS=Il(trE{1uHg5!5O1;x1X)#1y#SQq@K<i@4{UVF5QQpzIYR5?}b`0N;SLBb`t{8EJkMDVscASb0c%?t_%)X!b_tMf5($x$oTTse{1p3uUN8)m!OPf?VLIRTW$(BhT^j~cx%c@+oRKpr@H>KVFqOtbLT&%8sGg0P*PEsk9FiD>~A-{N6^?HU7KzK=H@&#*8wvFQ=v?{QQI>&8*NjZrb5HV0W1+yqw$lM86qV(OyUu#F_WiZ$QV&#J*g7M*4=#oB^?PevEywkfg*x%Vl>bqCg!%5&MUE0T_z3vN-4K;v6+z1{>3v0cgU6z^+OGZc8iP`#pXFh$DrR|Y{PyI&y05oYR+0>}>hLJ=$30&Rq=6TvmE$!`)i8jg*~<Ae~`R*!-p#K=G`fFV9d6`k{BX9Ct329|+Wsv|x7@+{pmhiwQnU2rHT&h)L_<h==nKGfjvnCoPF64?m9G|yX0j1es&<!cZg@j@RyD2kx_oJ~5z76H2KklZ!Rxq*?E7&YZVhiv-5QBl<*x<b0<Qj9e_tbDh4tU5p}w;G^+fuwK1vrL)L^q_ob5sV$<gD$#_yakepw_4|%iW)Bp<D4`MD*R_Z&dq#Pm-&Wn-BY*18POq*K8A-9NR*<SGn=gFUR<SN=R>t_gJ&!>UMYl$PP8v(5rHDR<9K7o`lSYhGuX^1hkiFZ+8JUV!T}jqSuw3B{dB)d60e_c_J|aWZ$-9wd9qB<neY3ZT|wwkeguI7sW+Ali@d#aOzx?WhI_X2LI7Uq2ZI6Hc1F!f_+rQ((R?xT%*H=P^0ITG5#~FAAN}-#&4BN1sRpO|cu%w=<{e1*G+%4Ue1!IoROiI&Y#&qGZ`rz)`?fDPFTN|+p+c{-o5R@?DxN!v0j@i@xb;OM-+5tAm>8ME63BfpzCfgPH*9<l`$7)3JMeRXkg$E?ee={>3zXF}nsaJ~Qfn7HGtkXsmyqA8D3KITf@Bo{RSDL?-MKiCkw0rP)dil#SDsg{a=>40Mrd6G{U%|BwD<XUB!x#ZPsD;`k%FJx2ylHe!r@gHVOSwDZ!Aul@&lcLR=1*Y5v3f*FlCYS!ex=feci+lv0?UAdGS1lH1NPOhhK9!YHN_tZP7}Bp3;9;A{5#s1+QI$mPoDN#Tx^mZ~}~_Fz&5^fxEN+7#eI-D7D~DWQP}r1aE-zJRS0%wk{EoF$&W;{)e*~tq4jOgHEV>G)VyGQE5zERjOCR&Nn2qY8cTS&hPQJ$5ZlNE8fW%8-e&?11$H3aVa0jr~qBPJ=7T%W`P1~BJ}oo0C5@R!3}lPnY^iTJP2~;mcxmwyO?EncJ@j;lIJvSED$%bYcIqrPv%TqMU#r(DN}AN{S)8sv^G*p`<R)15h}u9B!Ym`V{x!b`UpM0!C)Z-0aMS<NwNqY{hsbyuopWD7Ge=QW^-ezgwv3f)uB-M_KUBZ7*cw<SzD;-i1|=L&>N>i8mdcNVZ>jd^FAjPZwD%reQ<#uP)Jj|U5>In>VRdz+0!>T{gQ<8Za%h5wyb%_e8#wD17x3eu(GpOh!h41NwJ%=$DUgb9^U;_lQ=41%zsRD_=FWG`te^#OB0?cO~5s|OVS>6SwRhOVHKMv&t0~lEbO(RIpAA)My`+pvSbwh@Ww1y2bALnF2qWJMYQ|{Ff}VA<jMfn;-0nqz~Fc7p*}ZUzaiu&|7LRu$9xQueSj@HcIR6ZH_9hw<t&IfrIRm}q8{0(Bvwp}b8pK7lHM)-)J1=1lkf;}wD(M~ES}3zNRCL+D2>J<I9#L{8*sE|;TE~;sOOO~QjG6D&GL?zfX~n7sBcasvIF6%zecGVZsFhx#LiieaYny$0rm?VS+QGKLJ7d#*CJ!Ot^(lXh$2#_L>bW}c7|tA>-Z}$OY3BNf{ZVBX<L^K?__IvoM<bQAvHare*3D$C`n+N();%iK}#Ey>ej9=8Iy`iG-_fx2XahS*u6p6AN)3_YzhgqWjmXq+-;;2E>Emih0Cwr`ZAFrV!&`544YvGJ7Ao9NJ03hi`RXS8^k(_y~&hfZ!%+597;w}LiT$Fg7lW{85xnuZq4kX&rqDW_RajPE;$Y1*1&1x{q2i;>H`x(RRpI!hZ`;3$R-O|@^kP?7W$nwbL=iq4Ap`o9@V}v0_rF?RavG|YdN~&5+&FZeer0N#}eNN+kLG}=1CGrQYd~}q{`SJ)<SGdc+i>h-$UVS8Nk<Tt89uaO1D_r`Pvk+ILI-zsREFj-^4{YQ_~Qu_AsyhtE|!FwyaF8^mw2ToJuAS`>E9snI3W(yrfOQ_WnjfTyVeTvpSH|$?6R(`!j<<`U_!0@Nj1*Y8NEG`1ip)#oh{$pn+d;frOrl!O@wm^Nk}P=%#KM(U*O+0yPEFKJ<3UUrxLZ4867=Dx9m&kbG;{_vKN-77Wub^5%RY;SRA9fuBJY+(=V$L}SnFp_4Z{AtTb~B`jS;0(w&rs;lIuou5k25F#RC0zg<r1hB1N+&sZefR`bpxwwW|xDry*e^M56{&(SS`W{sJpq4zlV?t(XiGBWxUe>*zpVwCH18w`+hT=IpcBfPRUk_EL7LbBD7Z)k+?_<&=(DysR0+eS0WG0DSoMkB;fFA}Plf5!&;RI#r9QJ9DQ!NdwRZC!U`K4vBh_^3+vL;^eByki}@F3BV%&!<t-Y(X{gPE;~cLY9jV!przpccmR(DNuD#)AQIdmu7`L>a^z-X5{qj(s8#PpAnHacL_eE(^q%v9iVN;l1k8%DzsY-#G`K9Vk2-N-oc+!io`3q4)97BaQAZbCNMDHut$7;S@8cpGaUrjh$?E$KhWaS_#HU>OPcbv_BqyB|eyt38}O*1L`fgDq5+AoD6`cpPU#=;cZI|SE%{-`equ$&--4O%j!C;#|E+^D}GpQ$F>{B*c$W^6_Zgcgz{hz+a!D`fI4q_f3K_8^TtE_Kf*h;v@UpgiwDMWUW<HyL92Yyn~`V?j-vtxG<$Zox0yRMPiA<cPbc0AFd)d={lFk8Btv6D3+T&j&se}LqWVN<4c9<|*W-4Y3Q#o9$y=oNxY3Es-VEJ8a{h?FqKZsi!njntjl}B$;fRnAb*Ed7K|*)vNtDw>CmEKsgBEg!8xeeC-y4E7CN3K!$6S`efXWXhf^!l`{eP;bH}%X@Qd!+WCeEg*YF`sk+ESB3$RXs46$hAgbi^agsFAI^yq4JzvCx5pnWjpwP6TKXH6#Laf{@4Wag^n<qO|x>^^M|KPl0nla7oAEMr8Sh?cT)TqT0Fv02xd%xG7LycH9tL2*!%0MuMslhewnYgyGMtez1t0GT=84Fvq#mt;$x413mfSNt`xtm$m%y9=IvI@{<4TBFu2V&z@HZJn>1za)=;ft#n5dV=<I6p4}v}Zps}HVR%nr!LkB4q6^!OI8;lE5W5wW{w$@5h50!|iV2mj3~CQmKSgyGday3lVbJK;rAef5!Goa>u||kTHsTwdH3q$uEH(j~yEyh42&IkF?`Ln-dNpT9mqONR)TI#<pf)WEl!u2?u}jk_$o6_n(j~sXdB{;{vI7C>m4s$MDAsM507Sd<{RNY=$CY)TXXsWadH@H=sAnR_>DU*Q?P}fTRPoFMDSDz+&Htu>p`ta-amlSTP!l#UIks4t;2J>X>7`RI^l|O~eP)oDNUf8GiHDA&yQ0-yva@^f4We2?vQ0|<{`i{;jJBIt>uPks4ucquD6wUtvLGs9t;Z=I4T?1wwTGqSj`lLro%jcjv?xg1^BmGzS~A1`)W#zw8ot{{{!`u$<1kQ0@V)n}7at?5m}Bb*y5U)(Hd@5}d+Ki>G5WRYW9a-b*UDg-7QtgFP4#=%)W^ao8Rq~Xh&1&=#{D#JbPE*^B=3;uFa`=f0)})Bhpc#!k0PTht9-+xEHQDCEOkdohS6jb>P(L8ER&n0St)b3eSeJ`iH<|=hHUb#N_aaWp9<iZ4@A~DA@P^gF$;gNj=sd5Ru_}Ow~E3Ts+=SSWPdDxOwu%8Sa-H*1mwe;z&Jqz5?coUV^=)EtcRa2b#q2d11{&9$4M=smzBAC?kV>OI5ocI#5RW%)!y>>Ck*7BOt36c5Bg|f)0{KLXhBaKR}e>iO3QYiftwdt-9ROLbnjEhi?xHMP@r8E$e{yceDH3`zWN})iqjxi!5Ews+V$Py@eTv@Owt4!MrO+ywUj~1;hoaLIKlrz%nM)ebal#+1SFUgr*s5-{`^v#F`36?`<Vl@LIIi=Eg>N=bFv)Vn{P_}SLIs0iXbtt4VF?SnNmtZx|~lK3SpoMR08h-=>fv}I2u@*ZWhyh<Q+pKXbM_BBSaj|oUam+P6wK>JqxKSW$~{;)lYCkvQOn1X$)mbrc_*tDOsPA;wKYtaD;d!E{X51;F_l{XXn~c&SGZzVGT}DCS<I`rUp4|Tx3)~^jG1x{C3hf#VVu8C$#F!k2!Qn_*LT~cVY&GNJD<;VYJCC4y~4XJF)X5EX`tu&_{--HWj3aRCL})^uv4ghQuNgP3KPHWF4k6LSjm>8bgtwHYnzXM_tmtL=_~#sFpn<#-+rzC~YmD@pRdjO4`#KJ173AP62i4<`Hac4aAzXdHiVj$o$k`MJVVYHKW7?HDV>>!?_0*I5-v#5CQ@ODg<kqR`fMVyl&LEUipr5#hPfZcPe|0Tu#&0dwgDDp-W{(=&>PJH!iBGYNx7+x%vl9RLq#OjTWrMtKmS0$3HB$WPt@`fdva<ffjrVE+~qDU^rU1pu#JNBLN7)mbgnIWr$D_=O3#66UAkHir94LSz?`Wot2W_l|s96pF$>1EQ>UXa_n*M%TVXB(cvfy7A!^=JfMMBAu3P>^WY#t1BS%V!wxc0dvFjFEe0aUoaTi=h)5RE-*LF;fiZ%@LO2w^5DuGRK!g!Sn8Tzovsy!xHnaB?4e}Fbgo@~fh0H#vpb=a+G%$bw5J+ff5a7ar!i0l_3n=&iOv5)5CLH3z;Q$8?873U?00R>a0tg_%024X@z@0EV$OaNP;9!CT3L4Y^6DSY>fB_i>@Ib-@4a{Ib1{MH702w%ta3L}X3IRx<KtZHwTO!w{lFHDm_B!w|I*kX?Vdh3{thjkfWz^coC6~uNClVqHQ$<`vG2*Z2_e4pqn91rY$J0(}okf{TNEFE_N1}&c6s%`usf~3xqlW7}<4KDx{dt1bGK&|f<s-E{^-h${%+knYu3Myc2=dfEj5@`n*2!w?WLVERv1#25*Rry?n6A}eu=V{Ur~P5AzS^iOM==!|D)~E1N6|Ive{6(WbsCApLTrC7hiHp4M{{&s5h0>4&u~HNE-F!?UwBf-iS{o-9`SV2y;`$6)f$|d<9djKdxePf_j8mnaaN?erq&`#R$k1xN1`z@i~3W}h=jWtDP7-ml2+D}>!$}<3MHVIQTpn8lh<ZxWXAkhA2ne*JC~FyL&hngaA%t{6z^B1_-b9HrdZ@7(Kmm{-ADLyYnrDKkDsVgZC)A~r~Jp5EM*ntrOQI3p2?cOL>?5%XorrBHxxD6u?Bll?!60pl3@;qPTlBHtJrraCn7ryrHVKs;_9Xxt;ax}zyl6^wFqVk7z0<(anz6rg{j|X?_=l2@+~DI<Bt@>O8ylh!<!qAuuerEArjJ~9~eR^s`2CT(3}guPE@q;?Uhj_mpO^d{*FW&{-DL^FcG!N=p25EC8mlmTwPvXZPv$^M1thBHr!a7npjBLrBYEfd7|;uYaRKBHuEbQCEFHXy^P|CLsnzy)TvmWX^eDMU552)V%*~E{NLL(qKPPyn3U>7V@5{e>o3bI_*P~irP#d0l11n?Ns34?rbH3sH1bj^F^sW<l;w%W`7ik}s3I#0`VwTSYbsug`PAXdr9@K0r`j8=D$|HbHi}6@k&`cyX`MQ)TXZ7-*C;LeP=u|MhOKtU78xRWP|2?tW#w9qa-+Fn`fJ>)G91dx9ig}6rV$}MsQa*!;$$RP;w>UNGh@6i;{TYak`WT_9#h$?!dA#Z#&xKkZ*rOGYMx?pu{4rsHxz$J6hbDqDrQ~SF(R1?s-oI1Bu|E<O$j?wF;U~(($mIK#BgLa#I_>no=TjVGJfN3To!Vv?JQ^3pJEnSc{n{wVy24A*n8Hj=O`p)qeeJ;5LMb4`I}9MYnjcA<3fLAT<;XFtfFS)l&X(;H&Uw2PGb(4oHKWcJeP_T%Ts!cm6H`!9C1uMQ`%|{RHv4>wVBfU_2pfgPElWFP9^5diDvwkq%kuNj>7J)2+I>L79uiz(8#woImIt!cuLZBf7REZ7qiHDGUb_?+EUzDDwg}uGNp<>jG_#U?xtuOn_}_KoK4HGa5?0<P*{pz(GwC{;lczXyr$!+OcfwCDVh2(giv`O8b^t#NF!X8iDYh1;tiYItsY?T#5hh2QA(}&V-HIXQB`$cC^(;L$&giVehGR9nTdr|bXRO`q!#*r^4E|tObkTCmN3S#<}k%yPM#XcIi*_FS=mS^LTZwztkZqr#!Lt)RH<nU9U)a`ZmQ<PH;uf`l~2-mP*M76jgTpdTCZ@S+hHPg%NEaGBTV0<$W@!6<(<50BD>QVA##zcAw)BAN~Q~X)2~=^8#2QnQ!z_NGtq?%1&ykt601cf7IIV;bD~X*kWwAl7}Nf@7n%lX{@js}dJ!Q8Q_Z58X;DOnvv<2o>@^Q@b_z@R(dp1@EnO;YTqeZk$hg7zYNE=cgr#uDe2tB|R=tpzQ6ueZPL0^4P1V&YVZ()7e_`=CI?&dT$5}O|2vtzcV$pvxYl(T3a8hFZYX}oVr}Tzns*9;~WxA`cr|d|KMh)V!M0dzcGZW9UiBrm^ee1W=i+pPQ=cGgzl86p8TnW#4NEgf7=Z`8PIsH7di3cCV$`qAFM3;1IN;sM&jao(@7$ygYAM2D?v?5d!v~ntD{3vrwNfm3sRV}@YY}2TjF-n<EaAGJuN99RKAyw|!Tr(_T@0Ewq>s0wp<B91Nawp%c82PJJ!y;=|0gvgZ^lc7It}_5LRRItb3c~>cL6QVfk`II<jg!esB-5B2j;5#{Lm`O(F~k4~fMkYb06+-Sc>C3pB_*zmdpJ<GZ9aM)z!l`K?Og7&d}g@a%iNQ;^gy%8vGyO&vzbH%`G9DEwdRV&E1^XKn4sJ%5!rxjWKLqo38t(xpM-2O7`l^yk2XAttFdL%iG7UhnPt;ho8`oeWM8jaRqN-BZLRG`kNl7299PiS9)I*t%RDlot-ZXof%4MJ=L=W$IJSt8?=h|`m~6)Ny)CO$w&k{Pm@g*=>+qvMfo_Enaf$1D77_w!?_*$AhJjvO<an5!JpNgKjZeoP(1~aPJv^ZGbxr};ZLZvv3L$%oSW?<~5h}8HRnx1ih;_<(VRe@40P*~~v@MKPQN8%P*>u+flA?%cACL!xYW7P-PzuDT65<r;f5iT|@rUx)(v-Pq+q>+Zq)(_ZEP+EiH3xc?h(6%G<L!aE=J|0a%}e7ycUZN8GYvt#1X*WrxL}z>lzGNl-93XJ`>n+?seB83xIh2ixpV=Xs-6a_!T*)C@gE0>L%j<;2e89sRvf-#P%i*^qP<$Fzh}q`vRP?1V_NrI?HKiW*x81?aPlUhjc(=fJ`^|AGrFB198LPPdRs|{#yHHmDN&dpe`*=}-^Lf$B*5DBdD-v9Y|-?N`$#<8wzZ#B<N@mpL@x_KGX=HMNCL^bKdRO<JmYOF@yfq{V?V>ZmaBHS7R_$}E-<n`ch#LwPQ$F^SO72Urz8I~ZfZCKP^`AbNvtFCvmsj{7vRx*-7!{aQ!BIpidqR%t0_S#E{_<3mSgYOf`K#M*?k<3j#b}T{T2YZ@AEPVUG;hPp)6|cr~up;k-5%tI>g7ro?3MQFm>Mnj|?{!jauxb1p%TwOlq-3Q{uliCm3ra-+^3hsHUSqd5He1#;4*mG4hRtA)v)ApYU+SFOF`X_mv+;^9WS46-Ecju6$v~&~YE!pBd)G180MT^5!l;w)beAmoToVDX(%C!hpf+eu)&87wVCyMjycGcig(a2%OI&4$XW6>geCT+`uL%ZX&!6vnP;D??8YD9W5@U+e8#Vf99V&mkaQY8wxj0XidwQG(s|wdjVuIwG*4f7vYCgad*;9p9WL(U98?#-24j!S9C*iBwZSZ<FzDjo5z<tB;B7(x<3~tr~sTn;w4soDN&G7HpeT>ICW3^Bcp%Fpf?w0Lzy}!U6CItDeo}Bv}_o(?W9(jvSD@^)iE}WhdA`Q^){pi&3?-a+saW@70ly~2yGflYo-7N5YCr;R;6u~&si5r>8+y9XLq?rVaer;gu^gCGUH$ro15=X|8W!vZ*F&KvI5CQ3dkB~C`rR1SrYUGM3UdK&^${+WEsXh^O`Q#j3P4T!|Fi0WkN4sd+DVj1I`};N_8H6Sx+Ld(F*LH;hmMK=h;_f4+6s6LR-$C%9Lc<`r#nz;-R!zXw2L8P%tn*ClarRP$EO*Uk?0cCE&uP%IEoV(3{*3P`6UdmdlVNMrHi(3eyB%q##~!8I<&kjhgXw+gby|<fx{cEOgch{W^(eX!XNjfkhv920xLNsHIYfRSabT)X#e<;0Jttx18Ls0@hqY1M2x%m;`dF1}u1M%ybig^oVQ%Y<a#ir++Q}>T`=`cy^rsg29Y#KOAx!_#~NWAzuBbF+W+BcyUcbUbnz4$He61Q5nZ%v=p6Zk$j$P6LqXDhq@5!NbaWJGoP*(Ap#8fsgcdqzLt+BIsseVFV6yBk}xadhLCUt^14gq%B0nSAo77YT?H%_y1j<8dT@c1)9)mwYtdCaiTX&-I);|>AFCTSH*W`tBtm|iOnE?!B(x!W2k1N)WDSmHdfFgE&wZmf8#dnZjQU>6>Rq5=Lj)^UT0k&wqf|hB;YnkEL{2D=nGRaed&o3{;l#qWWG<y~)3h5}cSa)~w>k+92wU)T^XjE&{F5Ovx<Q<T0^Rqq_$pQ!*_qgn5PlF;Mr58$eSsGt2!+$x&l1SOSdus9?;{eq&Rtvd3DhAX1F7HThcf*`-{A@Eh6iQTBnz&~{DbkC$5fx(u<kCv!B}Ha8*gRD`eS*dZlLMi!DI1H^9*?~RiiA{)K8I&?m7W9O*P}f+mKA7S4748lJgo`wRlWj916NKh5KY8dz`}yl3%m4kxv)==HKerXLVaFaI?ivc1W{6?|{orsS2WimWx?R&RDbOz?Ke?YLNxdjnQubwwPP4&@YbBMTgtVjuK_9(aioZ*BHxzcUc<8ekiC-rl-)KAc_!9RI(t2lRMdYwv&3Q!e%`7tvPkJ$zdjSO`e;51o*LE_nGs^bJTt`jL0UgtYkq980}_~0p{U>gotaJL(P(u8mE$+Tb`W|+J~IFBw()sh(bxRp_(*gyySxNcp9kAd4-lp-VUFY(b;19{#D9kMUxtje-}79&MUf^KbL9P)K$(<^sDkl*P-SPRIXX7u6WffDw??NN27JlNc-DGQ=fOTH88=cRT|sZr`#)F(u(ZyySFV-;n(7FO0^F@c1=2e(I>dYe9n2S^4h4~yTPl1Rf$-T<elVgxKwtBz5t|?t&DT6L1;IC$<P4B1YG_ONh7iHRGee``>$tj<P|3N(9bj&+zZD7`y(ykrbBn>B}4s>I5TSXK;H2tI`3sFG3=%RwG_cxs_xQwYrpahu+hg+x2JL2l0uJVS(xKu%L$Vs&*#1qpFY~_sfa-QN$=KdJqY;2rnZ=pR8Ki8m>Q?y2R%6ahq;3H^t$qkQIHos!yTDBAk@6I5?qZoBj&8_VNGMsE+cY#os4HC^GZd`(|S^mRia`|`0+|mT|TCB%W}B;2BdcBnSyO1Vxu7nji#lT=}`F)Kf27uo*b2Qo)i$Ulh(MX!opGn?g#}yF_Y$i<qg32cWgE5pZu;Ki(xs-szBrzDPf^D85L%zS{t&IcCzOfJK;MKA)Rt2nAq2>&JNr>nK*0Fm>ctUuX0!OIA>>R;caVPr7c>pd*U(=7b|AeWGOB@ap;z=)fqw88|Y13OWc3Cmmp%n!)P9+?%;8Et~Q%~>N>%T(8t7=b2(d3=CaYSC()9|X<xaV)%ah_f8Z8aTqwF~%Yw-nGXa;PHR?2H?C)3pd#oC-)V8F+B`2j7u_9vJ-+yO;T2Bk7YGqD$`h^rs^-^V3H2|iUdRfxC?`8pz%Mi)~#PWjStKpob>vt)YWGwNU8P})1!7)xnuVp`@twH&Fot)Ly-LwPF5AdXAX7Z0g_SGht7xLcx?-$_+S_uYx*r`WakP{f6$R4P>3;Y1HPq`)NC1aa<=WA03aIsP13l+F@5~%Ed7{qBv{&&w9J2&DvgjZch8RqFZ1`K9{%WmZ~jCZ7P4sw8lrONQ{-PzciZci)_lIjF70L%+IxLh{vC<t=$h!fpU`rfY7y>c)dfDze^m4L^X#P~|>huh@`-eO5=F~mYVJmXnYXL<pZEt<Y$i<9)@cs=tLKSU)6gaUx0pAn6XVodF~n=9@zo<XzC<ONetNKGvk-p^BZHm#5FeO*4p+dm6k{4(Bt+p<8xBZzqaWU)4iazDX!Ovqzj1#n&>Dy*2cM?$dx-UaXpia{OpBtpRqH6j!yWh;47(#3$3`k=OH{kwQ8pg!+C*)iEuHvt)HdQJUz=@s~&2q?&5EJHeYn;<A=bT00}ke;0|%R=@AtB+hs<;6|7TUw^+9a0O3_Xo6lyRg)6(G|)@LvH8>Tj5u902?s5=>!;_hrcqL1$^J+0bMPtfSJhHMXlPzoq@FFn&ahzM4P-U<^feV>}2J9syGC><1ijE@591P9~@%>9;S~7`XiM?+NtIB)I`E{?O5y$$9Nn5V)o*Oe}`-TZyT%+)>Dc7h-gbMz>lwZ$FG9+e13CUh1C|L{zu_n3rXibSm=FQ!m3odM7_ugMMKa6wS@YzPa8Si#pWQ~FS|^myn~a|E21D=Yim3Ps{jZku(8K3jB?@dr@;bGpw3a1vmB;-!zAQSM>Acp=D^|?qy8YJn6W+k6B|b-Hh(wW;sb$XQv@}LK5{EwP;_KzWnLJc-_?j<#_msCp{?CtYtiy*V6w&e;>hj;tlyzNl0gKftF{6Kit7)A{!PR@-T6I!GS+nUo6@|R%+45r`H0)K`u|<99zHEs_*~CnWGf>_CHeuz;G1IuEby^7M5y<9R&P&EXxRVx-Uk_<<7H?oEAtIEZ~O~40&f3Pj?Bt!{4l#}j&BlGOjUwxgt@$ra?y3$tZJKGrix#_>QBxyIF4d+V1fI|BWa2iF+)-({TUDnu(EUxh?AK-B5$-R*x`Qo3$W5scy{Oj<VS9>Tj`-POd#W@<Rez3WUFKs6|p$X5DN%b0qTR80t)z6=)21VW`b_nn8|9+e5$wlaeB=Rr+KxX-$T?L%x4n?s$n+~!hd2EPDaS^h{lJb`N8H@bQTZbMB2iZf1`r0Z0Vn?%ipd1tF2{p22RamkaPtA>a-gP2<FsJNhq#7Wu(<BQHkq7=KS^tb&<xhbS8*inktW+3r(UUZe6D$tHE}F5xQd$|IJ0jcZJ3_U^5#aUg-nq6`=<S(4+yj%%t)FxKt}{184VcuxgmhkO3@78ek&O@N)bC5cQU}J0PtKXR&qW4yo^5sGRkmD9X=?7{Lig^^pG(fbxGyN!tXMO3!BX7f_T47SbWda@c>IQfh7u^apLM<PQl6__vc8LgtC1uetTJy&o?Vh6u#?reX9{K*w#v%4JK{DL3G;_0v*GcZUZ*|2vdW;k;>PZi%!+z%Ew6gHH{_QbEb%$#||w!w0f1%`SQ#F-eesm6jbE6w-y=<ms&F#BT`C;nrM+-AoRi@a3bI<>Az5*_w3ui)?e~F4vZ}n6`9gbYfw<mD6`k_EVSw1~D}}+0F$P#3kB-(tNtCo*u#kv47gL+}JCxy&}LQIytND0%;i2p48!>+LeKJWDW)Vt%Jwzm~>m68u}2K1H5__Zu4TG=}VZrdw(NN<uVWs&;}JU75HV}+kmsk18kLH|Dckyg%XF57a;OLEg6)AbN5(0jEs{BU(Fapcv0!b3zC@ylv{)xUF+V9hPuEH{EL*ON^O<c1#JtH@To7@0;HYZDz>X99*@r0{dCh-X+3ia^_f^sLv+s;mbbbO6=<yBXq3}HnG^_&^{nsRG#X}ci2*RbEi9QS2d9}VHI&8SXkF6KfWnYx?(Rm9E|=V_vK+w4CRRyw_XyiYSt6ZH2egZ&45tpnr3;?G_}OTPtdl{JeCp?!A9O)skVhhU=Wk}55KnEIzK^1lF7_g{6@$=6vLEjFS&!XU9TCX%IDMpJ0RLD?&U5ru3ETB@pQ$?Rj2VZAyAnC4S*~P^+-!Yj`<It)$YrneoJ*;18~LSt-1P$9nklpfl;KrLyJn`tOcZBOV_YgIx?Erafe1v<?jVnEzx)1_m#*n1qoik8epHQK<=+&mYKy1I7^F9wWvit7RDoV;-jhp*u&ryesMq<+tgGod?wv`lgC;wHngL<FyIjS&YDFPS@UYPh12Vt89lt!bmgEVU{}0%lep9V3a$hj-8F4^8(Vw(yRPGszCPVGP{W>%TU&Zq_*obCl_N=^`+&RQ26^V^P+9rzijyeVsJzMFfqsyEhug5TWAl6DSFBG<!%RMlsmlD(Al9U>S&P-2#;SLNrekQQTggERejsDQ(yxm<?hl-rZK65D8fWNtCDlel3OLJ(MkbYf3#tibx)Qrb>p#2ImsVaxld>L##z`>gsb79`UR+2E&9fL$3-MNkH;<REz4To1rVL#q8LrSpqF?R$h$6gP~vhz`wv2mg&3b|8Vzv;KO_vD+ftHxKVD<F7;g3-4>M>T@RV?3hcPo7Zul;FGW>vz{U69fdCoQa#8Ki)96c#2yyg=J}?!_cLE9hwHNd_#Okl%e03%TGlS|F(}T4hAfPxH`73MfoQDP@HlxA#~s_?dtlZqC^kE<!W(1gLcdXa5(G=CTGG$5kjZzTAC4dt=deC?cT}@GmKgRnp|@pM-$iR%U1gYxJ-V?y5fuDEkx%ZjUq`dQY0Gb(<Gn9`NUmOxU^+|pt?2*u9^#6r<d~CUZ`|ALzjh1yjY2{27Pkcyn=#fVtVCAPj2H{v67Ew(`DLjhfDB@#f9Gwnldf!^f4VRQmwF8(`6S&qD(d4Td9MtHl-{s%T3_*h01OYP;uTx>G9C>hHqwNC@xTi)@-HPi-x)Mz9x(}Net`FLKY)`^<H)wMQ_b(XZ5sl`H$iM@d#Z8@&uNLJ3xfNjyjB==P&cQtw_sO#`%2FG_8jfX4rnvLbw)wWL!5VZSK~2Mmjog#t0}L(_%2htBJLyYxA`cX%|^Jcg%p=`2v`^`}){c=fyb$MN4o(c<G%-ToySAu!Dgrg<GR-r_@M{XlTZY)CrL17Zm~BBT+n57X!PDy2+eDao6&%a^aY3FC0@w3tJq?bVs?9e_G1?c}r{`f_w$J-~dCAFP{7_EW4q^qex;Vi`*;F`UBm3!>LCQ?sUsJHt@4$xXnBe2G6s>^WEne4C<tKrTab~)X<dFjuV4i9HHHe$DP&r#*I7EyCH4iN5J&UPaxsmvA~$#=P46Y?Zm++BTe-j<@~~5KZ#4cXd@JI)3bva4*D-J4LKzk%D-Ugc8t2!lOOWDoYus?W9BUpiNmeIV>W}*;V1RLc9q_%OFF$f;tVqJ7U^}LVdu5Pbdh+Me=kIo6%Q${&bPylKL{f;*0w!(NJ;YvEk^~)H?$!dQ(I!}_0{IfKUJ~QJ63Ge*>X3JXI0tECdE=LG*0t7XI6J2YZ;@_wwoLaR^5>lm3e;8E?UgP$=9iMb`u9j2fkH^R<k=agMT>hxF{^7Bb1k*GJ8UoB9_VbjZxhj;r_}SsB*EF$Y0GqQkhMxVb)Qz7Ln0hb3C|0U)rk;zi)&ZDlB^gLFEzP>(xP!u?zs)YUi)UgkA~_Al<^e*Xc?>Gs`}K&{dRyQMRn=c2!l?&Ks4}CD}~_BrgpQz=!fOr68OpQLMrMqHbd_C{u}(fFPG>6otzaJJ`a|ceWRv2zK3L$a;|mMa@u&F(7;(Y<&B+p{ly+-3ST-T&XEDs9a>dmAq%r0gHWiTdX>{X($hIc+IMSs3)V!%3R$7*m<CkmG`oKmpl41w^tyURbLfwuW1`U^7-Y3|4ylF%nverSkjE%llECeM>Xv!Kp9DVv>fZX<jQBlW%<N`F#sQN5PQvs^6ly(hTcyT`!k160A$#4zjC8U`%lUgRs{(Vu_GBi2a}?-Sl5!%ns4?PFQ+%`f4qqtL~=O-lc8IHcr8EmzYPbFBvZePZG4@)=Te%9Bn$0wLOGCY(Rr-!VjMOs#L8cE6B>8FN8%lu)AE~Kn}^qNPpPi$8`LT6JK03Nfq!K<;z!0$vx>Gte_#MBVK!@@r|{&c3u<pWnwcx$Cn9bdzaIwimv;?$7<UNijqom~A<KzxQoMzbeS#%Gyps@qPD4>>)!+Hj!Fm^RVI{`o2ryXAeeChj4!*f7!rrvL0;_O=8(fuE@7GBWs;^d=AzD9~h3JQYF53??X*s9h`MoZs#q($LwV8{GzT@IwB?zVB81Pmo$UPAD5i}p%5TFd&iz$Q-F9KIaF6DuXtm5|UpT*~19_VeY(TDXH76k$_p9-^eS6Q848G5-NX&fS-G~W`FSTl1C(5lG*v{@&Hh)7Z8c>J|ZYsQMHlX*%y0wqa}ep@f#o0kF@X~|y@13&FBMqq5AeieAp2M&jEb)@Y>catk|5g@R*YB*X1*eq`e<uu?FBIhP%w4ej6msVmxgMIs1W4?ZNGJ8QKf#dbTLDYE-fa8c(Od*E(i)otMl4ef~MuuWIg7Hx(O#prZ2(Q2`f<R!bm+L6B&NZp(vj6cLgr8nGVa&zbcCc78&P@Q#TMJTR0pK+F#}$dlV=urwl48m!`MF(+pVwrtLO9&^kvPE~+0>m31CuE>WGa#Sx@6aQ(iHw}0pz>aBVYw%#ZmbL;yZhQ;dF0G5CDtXKc-*-gO8H}b+Qwgq8$H-M(`&Z<9=e8eg2=!<GMKydI5lEUVa9Mot#*X@|U3xrqjK*acOxaT9yd1M!0k<A9-a*D7a84n-$Oh5#;R5s=PpU=rIi_;QvOucxMOi2^fsT+S5zT$^b=d$AJFdJOH!8X#=B{m}pg2k<0%7x%;_if%Mz6z)*(*|6=&--XA=6!gO#1(&x%e2)u+LH9Jx&1!`~x&TCn^LD<x#3e6b0_Vt1IAJMery^kG4I5kgyB8LlADr5fhXkD;Lx)sY7%3=54H&<({znLW8S(<ALN{Mqyk8C17v)T+aZD_E0{m~&4j}MZgvO7Md+lo(F$tZP~EPQ-DcJt-5zB8xvQ^Exn*;aH#Dl=X-%*;f~$;dP2ODUnzM||79v<T9F$4P8tizO0cNpE}mb|?A%JbW~|_6@rxwfMC~?KNmRQ9@nY;nw+bQ!g@ZtHcAi#_YaCv03e+`MnG4GBa#d8+5m%oF*1b22p}R3!(q&#e$NL1$4wgoW`sDv?vyNu%FfyBs#kzVJQyfca<&&P#T!vqW-m6X`&TBU;$xt=GXj50;ULXh8QN6)&yVORq()@h<rh)G2iD!4iXx2FFXJ!x7eA>XSaR+R3!p-iHX8J$rO!6+mAA@`f`KNhlJ&im)#BzLQ{I{(BF$gt8eI4)M#oK(1lJne=g)BYwKepo!)ToK4Ds3T=W23HWNn`Uq?L~^1Xx2T?^2c)16l@I@5N8LR-H{ahPPB4bXJ@J?8AZbldkTPGPYFsu-kEJ&^pmPQkkP01f}Plv(<etJ6ON5D$E}dHM3WxI*ug*a+SNk@ixg_D~$*@jm;z-gji4b#-Wc;jGpG+`CkKIaI0>21!TGC8<UKI8GHNA%))1ORw$IQebs|gk1$5w#fa{f}M@S9m<TGcn%U#xi=SstBxubpfW5*m^F<>2p+`A`$>?}j}3X6?xeLZxK%axO82J9j2`cjjTeU_w*B2(nSYY&6}<n!orlU^#yQa!6a>{tW6+=VvGD`!MgFeLCjy1SZ%SKPACLM+xpvEC0EZCm<F~0r|5GyM5YKJ?w#23Yi^O4yfaZs0UIxs75r7FBRR#*7#|3=<nmY)^aHo%Y&1VmGb@))o`RE`QFG^I&0pZ*}aO*)=fdvJoOX#O^Ns9489m}k#oS5p6mD#}?^WxrBaFinQA}mX(HaLtB!YiaIZ=>%u*^m65)InXT^a@$2h{D6@S^tsP`VER5T_zlcmfe*_&6Rb7&2RUq+7h&<GPWi2g9ye(-V~xSc)qBu94vq@$~IN>sq_%1Mv*3-Qs;?c;?cx6*aFMbDW%CQh|rhU3Zf6gHAjM&V$UcSYt5E8er3IZ%?)_h71&5*IlSx40nzv0N?&?IiaDuMZk?UrT(HhdIt%ntQq!fv6q0gz_4l<uv!s6zO2Vl-B^<Df5H^1hae^|!PwWSW%3UOEL%|wQTCUpvs6hWw>zrRYAy6737|dfo);HFXIlr;xqMG5)R|z2%cSUw=JA5JwdLiQAc#7Uo{-zqM+onp|7tmovCixqVv;5PBf$^`fqS8+ZHk@#3(@Ho;gb~Wou!eG>fgZZCPG*rs!ZN3LlF_wx`Apn~4<f@WtxtCFyoY}%ii2b_o-G`!JJ9qb6=J@0=?gh$Jha@t>%*033(n2Zvn1q$=R&LMI-_En1P9n<*j}78mp-<ll9<0WuK2KNf0PcJ&|oxnja-@<z3`#J_0h*jw?-{p>xakOYv^bRV5sct;g+quCX&c4a+u}0qVMEP8l)=*SP9;ppR#<ZK3i|oW>~OZk<VOS%>%hb-ZZY)!ff#Z5vTke;R*N&to})lMw-MYtA20Tbd0G)7&NWOFapVAKG5i3Cb?t$8nRxFJk8+Z+u(!<-i?N`FAgMJ2F<!)CCjSStKh0ZWrOB_G<E|JkH)$*KB6^FaUf12V_p|2*7(0LamM4~{jg7yv813KW5Jq2zMxlTh1i8DbvQ4|Dt8QUEt!{%ARPHS$Qw8Y$V+<9D~=T@tD~i5#fBHu;0m;91R!dce>lxb6zJ^pV*u;5q;c9%IB<v(t_2%oVrFTZBCf;s{{;Wuws~q&wa8{zAgovddGD`+!qIgvE|}A(DeF^WYO+GecEextcxrvnj|ZEJhE05J>uoNN2KheX$E!N#kw{NDHn!{lOZjUcx{{0akF<4o*lg{tF#_b)P|NU6O@<M`TUhn(Ncskxy*x-cAE3Y=XM}puZ8FA}%>-Eqpmw$BfzC0+i>TpjfY33{8(_-~AdEb3uAh}waz26`nXod(=*E>bOH}V~QcKI^uT6Cy$q)OZcm>W0$u3CVS@MR>kF@!I;d$eH&0;qKp9AzoaRfe>x0^jfllh?*)yn~?z6l4=QMo_e_7sx#PZ4B;Z324$0yj8g`R(&+R!wafNLwoToC#YCi%kt}3SMR31gnRTs*bhoAw&{(_LgW3b%q&WW9V@NHJnAm_zCxqKZ)r3Pw?B6`vSv9xMs;!Qs*UM-Vx3;-;nWIZF3(eM9U1uy8{D70x{uW2fhkPOhze(g<cylY{FW3x~S7N>7R-A{p1Pr;YE;1z)~3U1g#-{FNTPB1&_KP2A#VuhT6jzZ;IOiY)%Afa=}495J#q{4FCWDoKvC*004Bt+DHFdErNJz+St(1zlhA()Nq7!gvVWl3Ui{zcX#(r89|$pP&tKYBme+_;6O$MvI7_dZT4&DUp2&t`keATJg!GZ25;~I#!-XJZd5hO{c%3_T%5)aeGRE*4g{+0u_B7Z!4X2Ztl>!A|H~w?PVw~ygqu}8IJoFQfEh)CyP-%RU05i5k1#|Q%ECJ+3r8L7_Bqgtc#Ne(NdCpC052v}n_#<-E|)%s`ntKZM^SV2_ccD+<ZQN*zP0Trwh)<!F1vUjSY!HN4Z^+)9M0u%CeGa?GzS<RO>`rq-o-Q(#SRxubZ<o?v$5Q*AOR9Q3`Vg?it{B%7#D*x&Z43s#2L<#L0K+muml9TQAM(N)I_5qUdD^02ayK|6Xsh%fWSL&Spj9@Djm`R4H5odDa0WNqlx<nlLrc>uv$ce1SlF;(gO40S%iSW&(|DdN`z6!X^kG8a_FgLu>}FS)=ki&HsP9yhy)W6oci3K^G$pHD9Zbbm>xtSuA)d+Xx-L-@0O&>qZCCVu80HwxH+fD`r1SLJsTo;*ScKWkD0>?c^Xk{3l9fuGMF^eLNqK#`>vbkL`CrPh!7^%+IL+h{(f9R<8vRMtPM&k+k-fvU0@4RdRz;(6mQ6zzS(T1KeyGEWl6Bb%KlblSx!X~MDo#1$X*)cR&U;gDiuQb<1_CLFA`C^=?3^dcwkxY^2vE*h5wYkPNeYN`iwTx?~Zg&`O{X~vTXqlVBm>}24gcwZ}-|zwt~j8He(ZU)_>I{c%v9;^JM9g6d#Q~8xEj)zYPgL6|9ri=lD`{cWxFn99Womn*=tI2wP+pXciTf1jQ~Hmn*ngRIr0hB(=x)iG-723k&L2T#L`Vb59hY6i|RU1tc;GG&fL&1jQT#eOv+I(;&(u<AS&y%g0BB!>JgXtVgjpjR~dVFcV4zah(-eDix^18Wo=p##|1?O?4<-{gGh^zV84_9h|mc>R1cdf~eE!bnb%737x4$>e8(9I-t+1Oduc<H0B0C*XQzFmDVVrYXbW41O)ngJePDe78an2iVwG|0kP)88qb9=X&)AfdEljCArPqIT6M8?EsG7nx*!XSii)dXp*$K(=gwkTQDY6}3xBwxdZ9vSj4cBRmVwJeLgbs$u&PL5B7#vc28OM4-pb`pBos_?xt<HkIB_9p?VLoBC=CoSF~Gf@33o10Yf)nx&W!>v5z!(F2EZg{3Akc%U0B|=AoG8``wAY)ww6A0+LY<Br<HX=nOF#0+J;lsI-#6%LMUy0Iq8H_E2I#@>hRxTPbl&`de?SJJ$g?VBnrSB5e0WlL~P$LxLQ%M;O1)u3zw<55yyeVz=A@!Aqd`uBhnuYWQ09*JTOJ*x~OzYkN6s|^aBL~Y1&F9_1YFf3i~=B(BJ@qhXxT8RYJEQ$ZhZtK@qals?x9Yd#rG!dS4L}6SO|}J48UnX9zECHIQVk1Pl=n4IU&J2V`*MX9ak61)L)h*AdOmhks#s%0quiy`jDPVNPq?Z2zy$M{)m8+qFtLX>_-<<%Dj3R(~1ktUi54IW3j;$=3m~N988xODN<RtNcl0th83@^V>@L(5rv_u2VJ%y*3R?mrmo9D76t%ZcTONs!mHqMp=8(XsORzY3vWC?fh!xqzw^L8=-ecIia@+tLzwURI7a+Z*BA6PVL)v6=&z0nzqYUVNQCSWSpcw$z&+)II^=-rw|YhQ_={h^`HGRK75}NM)F$(ugB5~p`{I<vn-XWd6oW^&bQyuZHzyiQcC;hw6I^!`t~ig{_Yktz3lGV61F&Pq_J(R(%s*uJ4bh6WAn+w<7b?e&Pkz1?<ifygp0Y4aGDRjJ9fh4$&sD5tnn_G_PwIz>jN&7a^_wYJE3goPqx#SkNWA4MFVgqZ^)Tw!WC5wXJbv-FT#f&AJbpmyKA*5+gCI@LeRCoW5@pHCVBYw3Dy0@e*VwVNQS|~qvy2gL~HL!sr`?R!OUr6|988E9pz*h+poxw&gtyZ-^O>@5c<d2ezvxjO50P`r?DmV_X%IZ`A;QfXN_(>Qa;2PY3*vMeeZADb2dA-L$nb3<40j8H>(592I?3aeX8TbYGLHGv1@UeRX7PQ{&C9w7NQu0q0%6?sI|i|u6N!Rp{TUw^x6M&+HY`RcrWtq^Q*%-T|Tw(T{hYOY@Ob-|7)!M)y4?tgxxBAE8|}V(th=rv*|ycwX4goOzB6~$Os^eFpMAN_nq{0_4ZZP%F@Ef;(n&j$*sTU5_+9eLXS?RRPYv=aDBC2%5T1`!7TIcR)e|~Zh)C;ozL0oacMC+Nb4P=g+F8KD!-$hA~y~Yb0i?~;3G%%%Q36{ZvGLnd`&6%Jjx6ZH;jJaCj%7!<?Yz08LMOM<z$9Zq-1OmHw$ILH8m?Acel4$zfI2Xt;$ESDD>cRh&4VY51;~wA8@<3McPKgp0S58xf|A8gqE?;;&-Fay>0Va=tdkBUr)zp!(vGW#cbFT7%PRCe>h><!;W;n7=skO)hVk}OZ|1Uv%Mt@4Xxd6tdM?W_|^IaH%n=i@4+Phg2CY(7$n~iy*4mFNLZ(pEhSU}B^L&nfSJ7iJ`K0%{*6wL?Gwf}jkZ2@n03ZF*=pDroBr(gm$<E!YVdUFk~#*T?(X@%s7NYdf9>{Wp+AaYo18uOqB?w<8=p1<#DjxF&;GX5)+qV^=?`sVJ3w36_*gzHwHEQH4%`S|Q=)u?5Zd`O!Vq8O!#{&JxZ4+r)+3EIM%d}JRx%k<2u(*s_C%!CIzO`D;cHMbyu>js5gZ<|P6q41k_vN?*wU&=b=#9@8IO;Rio)|UEEJcbV^Ib=G}lMQhaux~RjdOvnoyk$c2+8pEhP<7^08wBlvUD?4wAO?(7%kb&Szj?knqDtX=|Mh)uGyk$ht^;yQp0>5o0hyyQsQVvs4r;Ahl2hgqbF46ibCE)pcD87Wm+NFe+ogjbV#O5oQd&XwWJO3Kecu)D1iwTvm%5Kx*xnIeHfe3+!URcTpro-at2QGdbt>AH66o7g~%iC$;_mT(dKJE~-C;_U_;xYqcGWu@H7R89mk137|+#Xf4~0cDFfOpiB}VMHf-1v9>@O^LCWW?ga(ncTus$Gm^WFV$5DjMNujeBsm3|VkV*@_zD$OYa!Ls*d0bS#l_V@fM)$U&%EG@Pch0!bu9nMBf(v#QMS>cM0XypD3`kr#ozK#Q}f86_Vms7^z#HN<l8fS{OJ>;ebp4_RBcSGIMII;<{E2FwW`sXI&4l4<*~so6H8jidNUY&(YP@~22`tf4ETfdQL)(luqcbmaNcLM9E9)Dc70Q<XjUL$7+Ego6Ll+)a}IhMWC4o$Q}Kx^_hI;Xo5{t+1@lPjll^?o>MW&|k<uC;TyQjvHu@xdKO@Iy>El)@c78C$=lvWJw+IJgO6F;U$3X`I6T)5?@O-!&n4u%jws3yOC4%2;cY7enrC5=ONCZO+5;bNG3k-1nDBU|Ew`&z&Q)E^-9PeSNX2Nyd4+l%q)}PHRmkrZYQ^Ty8tKLk>rs&3HKb=)-11?5ypWO7x(eAg?XYx4u-834A20U({eO!wjj0-ggKaA-2GKqDWV37%SF`wWj(%VfQ1_H*7LYg~qV4`7x#HVuDP`tOLQ8eD0yvIyqsgfU3lQsFX6;V`kz5uc;4Szf)+tIRGHwAL*UpN0<*O9nGJDt|%wCF@sd!5&b+O;|t>|0pq+AQR@Ct^=b=r@9)`{nq4z?9cLOD-A*mEPNNZ%2P@tl=H|ZN#afP3qcI8JjNW0mamKa`E|X6s*0_D(0xlJ#)caM!GHY!7SZ-xf)S(m752Z;WXJ#F>q6h@P0Trt`#Y@c+5%9gSmJwQ^oQG*D#{?Fc`+AAVXs6kZ3<q6SL~V#^_xgwrlK=^6Z*6ImIR^zgc{zv||G@Eps~xa62N-(DjCdnL+q{dx~8y8x2l<x<{Xn>Tnn5EDvs#!5tkL4#$S&qIf>1P$Aux;U+ac!2j)ryo^VWHol7wsrH`k4coV!UL|x9+NX1Jt^e^Mh3{TtS4yjmm1(8#V>^AP&8JJY_HAcO*_#Xw9oNU@VO{U*=1XWGP}DwNs?O@ghT|$_at&x)N~HFCtYf2%`fQ!!1_PuVBQ(OQOGp6|0$4x-cmWImNkV|NRFfD-YmIWwH5S=hCfrJOB@XTj3=$8_(Nu815_47qDX@5OL3VS<!UM9YB=<%Y$>j@j6E2R@)Tqq{-iaF`G4V(-1BZ{rieLg9HLi3R!>KN(g1HytJRnc2mjsv!V=A^HgvrHB?#0(bnB3OfF*X^z*NlEG$1S13=nC>JY}ij~L)GV*8y)o8DKrL`@-PLBCVF&Np*l|S3v2a%Z;!Dj{CNMpdjYvKo|@BOlIa>#`0JBj3e7=i7eMboo0ig!zQ<bMtvhKyUQkzmSEMSHeLdY0#($PjLbtI_>iOsmJ^J4ZVmAb2yA?o__JpDTvNpHldvC(Dp*R<m+a!QM5;nHlGvO+5=A7hXutiU3D!Kt@7dX;&Re?isT#Mc0#GzoEJbd9!pHF`aQ)~OC4417iNvbD~lk*9Ug3s^`v^ZVv%4pc<W0Px18pyD099VYcy)#w=8jXcQp2W#)ST0FQn0C<N00DLCR010#K5k2#8&UK}e_%KfV=x#Dd<~*g;1LK5L$Y^4v%z5(Zmham>kvrDV^Q%u9;w3vA~p7?F6qM3Ah&Ls%bLoaa8AWY-y|_dxke$pn@Zu`TgrEBhx|k_Ctd9>w2E(YcWl8om4vyl`EwbcM$_PS{abvn4TqU#lFy$<`abv5&cTWcYcAL6YXy$xN}4DnV}0I|qi1g3ukQl_5v}P0UyzC+Oe76t_GZhIV<&(hv_QxW3E?|67KuQPSP1lWeW?~5o!soZ&~EFBMGi6-LP5ol(b$Sr2DFL-!sJQ`GR(ms4CRa{HV*WyELUpG3?x@WQ7&>V87jDIeL`-nF*V_&UMW{ArD6@vTp1Z09F7a)ZZNfgxrc{onu#@&TRCq9+h!5xn`rGm(K<QU%+5icsLQcjlk<sk+!S9Hq&xw;e!H=WQJ4~WZ-TiUei)Y8#2W1S6yQR29aOlw622&Kg3;|X3d}sr#ZbCgy8B(trI;g;6oohgq13q&rMY!Ny|Ae?8doE8;b5>8Di*FTthg(ch=Twc1S(yD)$IyHzFje_LfsY%cW3y*37p)PAcBwtZ^+AFm<d`QCc>~N!Xb`GE|mkUx|~ahS?GdfT*|$;%z!EixzeR<+f{b+$QUSpVRawlU@Qg$q*LvNyy{-c<T=P>q|-;io*p~%5JHc9dTi-UqF-0~-oFsXrnH0O!4GLypHTXpUMcPH{Etd9pt;O-z{|Lz%-uX>L=lu=)a;ZrROL_F^?z1dUwZxftkyyeXGizR%pkAUCgFSt_kZ~jK7xU$MIst0lgR|JGN|-c`oWq300000!!Q6G9u!GL0(m^1W?8z}2UG%z(#g())JQcNRq-U_7;B6opuhkKj0l7Q0st`n7|de=#Qcs!rTCN3NQBoq6d<ZfDlpIsa0j+c&uuGri$p5aJQuDr3b?Qr@E`#yJJ#+PIth3MVmw<<KwVQU8DVRsbkk9k5+#q#B_~gMr2mZ<A-Ap`(dV^r?(_XlfoO02DZvzp@mpySy7)6D@H=`JPl%Avgz@02KM50pjz-)w(i!T8@&nb8DMQ$x!H0DkLt_P~8LZ;m&4f#_jzQ+OYq{@2PG}K9s#?vo9$t7_jn6dt=j$SiBxJ)m4I^b%*+}2;eDEaE)1nUy9HhfT3dpj)c&S=;{*<9r=>XLbG_}8Gf5PRrT@iUi#EUi@&djU|9LL_H?LpBo!_iD>8!9djQvCml)eF=*f!miBRPZ!efR;%XYn-vd4?L!m8Z}Z0j1Or}d4|+GMGUU3utnSLn~;H%?;t%r1{^VlU>y+ytMckCEov)suTf^RsN|1sCH4V2j5smliE~6U^gx6&2Hzy9lEdR$FYHj6!l^R$K<b_cF7%Kxw1BC(a(H7Zq<_HXxVt^VXA#F<$MHlY);y6{v0s2dUJ1yN7wCv|^-c?YhI2t7_BgZOnLb{*QCFiFNNyngL!1Bca5$~e?=C}z#;;Ob>hbA$6gIgaHM+Qol|vee*B<PG)r~C@TD^EA5dQWMK3nWmjo~`5v}C_Ooxu^-!xfX}MO6stq-2Rs+UzY%L?jO~Dn;g}7Gc`e284}-O|;Co3pUJK++D)0xhTZ5tRd)gJSyvUN{oi8Q;zpC(%4wvt$N3^a;ZQhsMp>Hd-aiF%$>vJwnMFcK!yqk#_$vr_rr>F<?f1KDtR^fqwOYX?oUsWOHgX4Kyw%SE1fAT{o&@y>0}lJS}G@PJeuc|EuX8$57|P92^^?aPqmmMnfAtG1eQzmduQ4OGy9`sqHKdDIk01zl*VJ@WP&;sex`_3<|=uJ1t$5n#Bc0y-2w2z?xltqa%%jscX0cuU7cq=C;&?6oHq^_=WR4&z{i8Tw&tT!Gu-60iPWnLxC`k5#*I^NpgQKofmZG~q+h-_8|UKI(;rb?XUp;h6q_^j%hw(WgpY-4=x-4fwMsP47t-9}4Gj`zV?@ezonu}Cl`o~so?&#I#Dkc<*tF)|Y&xbgd@>9vXu6>z_vX)$`j6vy9%263Rn|oxQ4La?1xipoAGH%YH)>q1hbYWa)eUHwI~sm0fWCJA##$F#pt06TuX_E%u#Yb0@st#)l_g(&$0_=~67U@|5mYFurRNBqDaf>$shcCrfGw0{z`W23XUV>I<J95&%Yk4g>49Q#o<NenVM4?RwyPMH1pCAhC8Bqht>qBBr(d=MTy7f$zwlZ*WU-UHI2J7M`t3~V=Fh+VdEZ+oa=4MM6z&TSw#&muqp-hBo(v(|jj&wmshOP%Sv4oETGQLs3%363m1b$m6G}sw(1{6O#V|vHAFKx@i;BTV170vB5s^gA-pU&2#F(K{Uuptouj2j|jsu-fVG(u;%hFBxdRS3dnAr9P=}f7fu=&-!pcyi!<|w<*U7+XX(uH`cr;Ml%2thtM2A9+bsRZMIPS+=a@YU>we?wm4|H|}d^d#g+&4`lp0H7I~_-AtxFzGfYGM1aoa=jSvdwP^8q-FV`oRk0y94&G6gQAqzDC>7!Tlzx4!wP-DLq)7;szD8dnIS;kyWtS!aQO3`f(0RBa<X0@1W?DCgjmK3$ZWM;>hmL;yng^|rldwA+8AjXu99q4ns-VgE{z17wb#{$>tFDNlocVMapHIv_sEaswQEthW@GQisW#YQ6TJK_>cM8PkG1N^J5*?vYHJhAU6Fh$xnp6~4*;Y!kv5hTzJPzISY1PuR?Lo7puu{PXThYmqKEjiCA%gROVfa&=W{$khj{ODLOg}eL7gGh1h)QQL~xXdf0E79gVC1X7_^K5G2>gEm7-tlS>bVbYSV_UqQyEH1z9R#LY`S7!(|P)$*=qryXh2ZS0<m&?J#x*{cwO5B*RHa<OH~<z4|b9TsDk`qh2il<1aet07ujrOKFeAH$rTq<V9|&I9}|~i|Y~BYfm40$<TW{b3LQ;m6VUe8)`K{B@W{wzzM|CF2Aq?*`Yz}3y)VSh1Todxe&r@x_A&-x)~!v;UMsq3=1u4u;hiG9(bJMn}(892aJe|#l>2$^t&ov9NPH8LUwwW8jlg!ZMoUu^49Bp%Ra+I8SkX3&_%dH4+twb&Xb&>Ir%!5vl4>7n*sZtb9G)=+4Yub6>2z=BCxXjRsetgd7zA2%p#3J1m~Z(P`GpWE+o`Qw0X!AHeo_F*zxBJ@4-?^+nao@BXPy)4=mbvXj|n~xn>)O&A_K~StmJPFds*xbB2^XCf+6;S68`GGKN{M_eZ_(G}w-^^UY3|Z3KeN8c-E*)XUQLv?x2?Y{S?$sFubz$b0Qwha0sS-_h}s>iTbpI<&YjjK4jx_-#ap!K-xzQ)r|N3wzh_OizSjCE2R-LA5KnlSWLVrXR@=KJa2~N0I~sa}FM(AD69#mXpV`dIdjK`~{mgQMbjQS;g2C>Z-~k@~}H2!x($nogYRgO<RO>wKgTXB!PvWWfnI$gkZs<fWlu)lPX?QcR;eP)n^mF9bU)g!Su8#fEXBV36#@p%V8<!wMq*eIpitoySZvwFRf2GcENXJTQvd+{a^gVO)J`|0sh+(s5@@Pcx#AzeavuDT0ZT4y8lRIU>}ShE_~vjIzYzt;NL>O4_K;DFa3tFd_KUX7&pj=Pt_PeJFHx0^Lq!Bud`}~Epyj2I9F_l;sUN1B!4G1f-1oYz!#wi5u!WdcbkOD6%dO<V8Pi7=~F)VKVH$sHR4Sw-XaWYqa{$Zp|PORLg;7O(t1g>Se6E`vJ`UZCX8$L++mX^aFY%L-TbxLUZ#AaSE<Sdqh)Ll5%zw>`|I#er!>P4b_dG&Tl%E|SMFeuLI&K6eN*)6{4_m<1B)?c6{!{?018e4`iIYxbi;d^P>>3`dk_qo@Ew#1g<@s|L6|Oa${z^Z20;&`;j*Rz@bH!@97Q77jPzcpt}2s*Lp8u$rXKHzP=Yw(U|CS_>Wn%`pGC#`7#h$6XtrZ20SuGb;R5DSJh~~o`;hUlR*Z9lN+7g9u|yd1KC1r5c-RgkK(>E}Y85zcMGPtget^1!3Ps0|q|In`K*TSO^KQ7a|L}qsYM?f#D>Py}FkpamxTNUX`ZZPZbF)#WB&H)mar!n+)Ya}^$+4)SLdnkDh!99a2Q>W|P?KbbchjLiRQ8;NI_~T@-PgVw()l2DFq?@8cPaS}L|wxuvYzlTynfm67w}l@zh*Z=1cL%{OVhb-c-kz00s<PFAYwxr7}8*QwL82H<+;cdfb^c#XNlfb&H%$rY88S2_N7vr<?r`+7oWQEJ11nMJr)Ye=9MBB8l1?^$(aS>O!biyh8WHG#ZT4k9f>apaWK1vPGTRgVcAs&i;2yEs4W*9A|KKOIDHTx3L6NBr%oLf&H66pFawUM?IE?^;LJ!uzjOKjddL-qHM8WEZB}=YKu}t+X09SySa5K(SVjXMCC0-17wV9z4M$%ul+)4(kT0H&Q4!DD;G&Cx%<5}^IyWMW;LtXb;y`;tWawn>q|CazcbW1~`hr}OsQSA6O`Xq1PbUw>1Wbv<LhT7;Q=bY%Z){A{xHrN6jcH==L`*K!gz%0HQh--!ykdlA-p7_w`-Dy#6z*DdJbAPf>1esbCeMqpLY?Czf1o=5jz5uTM|^!GAPk~HQfD<w&L{QVyqbx317zaLoXI)-6Zv=qNZLmz6I>0HS9bh%*b;oqz%|%AIlyd3S34(?<$EfLFHo*({hp>4G8;Ad&j2>l?lS3~k1}0eh(r%xho7t$<w<<SmcW5t3DJqGej3fwLJxRdd;J+bdI;<Khd5?=KbY12KA4X{YSpb(Y&sI91z6G=jve6*kAtj*@AY7K;`!zx+O*2g18w969B_(pV)uFkIvEH@fI<AXh|xAq_g=#MiRLa2h5>~P3wQJU5X-HwntM++C_qT4*CN)h5BvvLpdcl`qdZ&H4w}j*w@MSKLvT;e5D?jRKej+;k|pY0Rnk+ek9mCig3hOAn1;=(0`w<)gFh(f#Ypa1FUA>*kvhYry*Ev2`mF6Gd%IGVa<!16#?~K`PjH!xMijq6d)(w!BhLcRX}F7X3~7HRz#T8bpe`nwn_Ivn`M2dquM?L}lF1l2^R!!;bJ$(?85<$h?DP~D#`zI{dH%f8P0SSJ6Jv4=F>AXsE+ap{>Ro0@n|VxAC%PxK2JC>9BNU}Eam0DXzg<31&vM+h;`nRnQC4*XEjiUaX+2`*h&H#OIl4b;Q(_L!H%~*C#;;65Sb<6b)7K`RI0hRIW;+D8oreL2`}-;BgQ^FIV6!*MmaZ3Zxe7F<H6dPz%YGGav%CQ7u9qB^cWNZS|M1^C2N$3De47rLJhi4N##@)~IGeoO&(0kmwRJMs4Ms3oYK1=~km)qDT!o*KO|Hn<cOu<XL>(WH!$+oq-gy@ym$vzjFb*|Pb;JDixAFLzENh1;9a%CK=gVdD*H?*8dCUzQpfD9JxU2i^5*@?JXSkP3fNg%H7k@;x9$?;e`mIOrIcN3^IEyA4jSY2;Te0L{^O)GFk;d3*&3R8oRg$_1h_Fx;eU{^NWeI$TPidPRs?&1g###PQh|84>C7l#vJV6Kz0f1T?hyc{Ik|wqPPwy=%3ZqXFVl(O!5mp&Ex*e(NJYi|fAYx)LS2vrBT8oZe1T*x|Zs<9h4ALGnY;JoSg_=k=@ddXPE&x3GhXLH1KU|d`f}w!lDZ<k>3#?{XNdcNWf<*}ua!?4CXhTy5J97Y_E0olMu)IBK#~XuW1XSoN8*eMb9e^9esWiGK=_kWtBP^~)gKaW8_OhAPl7*A&ME`IYv1UGdVGrr(0=28lhHnYp+l3!!fi++d@PLehRkB7yo=1!TE}T>ZIoRO(!x7mG6)G>WFC}b+4a!%Ls)D2oV+zDYr!`mH3ZX1IUA+~gpb|fAPL2#AQ+jqyL63t}>h3?WnFZhU<5U?N1PVdNd6gItIxxJrs}gYA;qm2jDNdhyXhwh;h|4nYX0Mybp&Ua1kmIypuMZ%pf<g|cCttVzWe~`6JvbK)8F3xm2l1{U!>yGIArGMu1(cgc^Y&JrugG_P;WXD5dtR|co9lZ3OeQVcD|m-&RVRO*Xo<pPcK@_h8GbOFHp%{4ZXa<H7S&BseILHUhNIgbZ3fJYx*V0dnX1RT{q-Qss<-Qsgnwze<!K<xD=1^dk1`IsSV^Y+j4a}?4TQ3hF5)<(3w16#FcUKVS90`V9d_Nh=9V@6rNr~S;F}|nry+-&D6D0T=Lx}T<TIMRN$=$^(M#vDXL;p_`ahKnMa9ny@{49R4-gDZ{Abk_`Kg|`2huy2CB)BS$HT9+y9V$vFWBy^!t!z%89<;QqrXAzF=k%f-34$(rVF93n_^V4N-PD$+7xmhe?|$is>hairszaislu{ywQ-LHnE{CH6gVn~h(>A$sLD)zsc8kSn2M(@>KX`z_Wx2swNYqLynhJBz0!YLF}!8Nl8!<P<K4Vu>v5}YaO)<Pq|U?G>P-2IL%t)ba2l<T<`zdw=ZL<|5=dw{pBkACmVDH_J5-^6QOwaN$B2>3tGfa+w3xa?O%fZ00NpR#Sk0!X;;Kk})&_B>G5%am02{ct_rFartW+@Yj>>zXwu^xiQ_u5e_@Yx?#8g!6jg7TL3jnN64cL_Xvo98*%G9mQd7<f%9`wG96SB{+LT$bfn~PM!!@>k1d!TD@P>em{3)1qI9yhc*jRE7xUAc}#4XA%9;5HtGRgnE_Or~h1?|hUTp=Cz}ieerO0tx!rO|3@U3#1XpF<n(wc2v=DgJYBRVwo?x`em^QHC6ab4fy7-y4Di}70XcK0JIG%>(Nw73=DihH1L>!Qkc4XXHr=0-Gn!*E1}H390m;=1(gzEYF?YwG=XPydfoV^Qz$5~K27$%^u-gmgT~`%8lA?cA((jdn3^2-j-ln1v}MtLFj1aLE)*fvLUW_HwMHPl(o2kXK}Qx{8f3%r1K?6YEY}~;xnw7BVInt)(vJr_;+q*mnJ6h}eJJeL<>e3#8B`*@1q2<V_q%RtH2j4<3AlI`E1}+O?>atIH8%&7<Tz`2qFHIdz_THqIV!e_D4_pY;KNMtsonGoCD*R)cP^Rg-PLCTRZ>G--c(b;4p}0Wl*1trXGv*t!{j>*{0o1ZCaJraVcIl;`?FT<)SL<9nR+VI7+rM+0@bOlE5iPcbC|~?-Jmk+`=ap7M=<*-@UeEsBx?$Dp;P$YfcBX|-%1Y6AIAuU(w;D=nf2h(4H%PlLBz6!zaEznDv{}oNf2e2q9lFGMKl)ygdixdF4)GX>Kc_MOlsSup8#rtAgrfz%nV`$;Mf%&RC3re^ZO;FV*;FTQ*ksBl~+UX!AiUBQxw+!^68Se4nFg&7CoO2P<q;w@r&9Bs=8+riD>UTMiV-ob|?pa<Kv~!i^;Yw7w%kSra^eC-ik7roLI>Vk4w*l7j)EnY6h3pIU2%T0wNrw+a0%0d~=kOBw!gVbHPy}lLd`?9fMl6gvQY9gjT-|hUpNWJj}w+i`2PBj<GJ!gDI}Lh2il~eK}c8{^ve@5psp>Y1&}#nH=>wF5M51QycRj3)rksnJrlrwoJ~D>D2B065yKKHOc$4>9sy%s$5Qo4FUp&E-N1hkAX-TZ59-z0BY%<i2|5Uu8d-KbGl^4Y!FhWyAuAV%10l{MJh?qHbfDQ{1AhgQuPaQ0g-67mY@f8Ac&BLTD$V|5b^sI2i3T_SA&Sow~&9!x!_19=86gwZAfPE7<)<8RA+%&^Dm0b63VWng|v?R&p{aa5bk{O%=3{Lzu)F5tI$VdE45>$4~s`Bd{+y)6H$iNZuJrs4OyB9FC+A`La`2=71&&Snw_=wA+`@NU=-w&ewhlhY4IRh0N|ibqYnuT3^xs~D53GwKwwhNSbPwoz2jE-WBQD3<1-7ziEm;x#Bd7c71#FW7lx3b&~z*fMH(|lezD-2&bJ<$8Z7nrsdW<56nkW3EyV~W^k7Qgg{@#pJBkP7HVPe_?dvE`kx#w&B2DENC}A57FBtzMSU4YY%W0gdiu1|j(j;byaLQIq@wNPHC0P8y)Do+J;@tUpi_kBOE7Zshm9UlQN3voK&q}pA)K*Tx&&1Zn1J`gDNR}*+@uhWNZ0h5J$Hx|$;}j%dIz4pD=2trrO-f#Ffw(97t%=REq#`tg5v+)bMBs+D5dlegcOtLk^GC3KN{8z<EncSqUKjO@w6oe(u3VraHk}}{*9g|3KoFrJaoxn0dT2CgtYGLm5R>jvo<LJ-(5@L_r1d!0{O)I+@0(gMf84b%twX_MTBqDs63LnvhQj$dxRPAWm_62o#O1{l=weo(;a2L}>FLMeQm51D3bk3*RIHZotnM}+H4gALJtJ?KEd~8*FrA>U^I`NF@D9=C`ILhuh`3tNTH7HfNJ}giq?p79v~NO3wMc~~0cpW6V^sOX{|iXZdPP4$(ym}^IozM_X=9$_AtUSS!Y&P<YJAeDN9(Nu>-;$j7(`0D6z2O|8G(n@wM*>|eFQLFvI2!4aC`30O=AUEv_h9yzb-x`y9K`52AAFxuJbUR(>}9hbMVw{$&5afq8tPz3iLMmU+5dcbQxirWcad~Bl*y@i*4b$x|E0}A7`wYC?bfdYc~#rucEPVhvvj2lL{%;8;1P;VaaLH{7U){4&5Cl52{jo!O09rJsL(5D;LzrHvWqv16QPFK^Et=O&9bdfcq7(iTyRJ%JzE(1)7u(>1SR6Iu~MC9jM}P5-jvxL~;!ifjOULAwH0syu9`gRS>O|_^(p<Gvqd&>!ooz*5tjmZ#Lae)q4<m(9x`ODwF!$af;<wDcRObgg#73nB^g+5e3MU4msNfpp9R~YYvP*h)e4W7}s78|05=Qadkj@k1k|yQ<)u!iV68y#pkVc)(gFD2bg(yk(Csr>qr)zP=9vVH07!=Y=T3oFwvP>PK8aw7EG{yj|UX#unN1ql#b%76_5WtJys$k+XZCqk;W^ggW!qJ$kd8*>U(da>G98wV~QxZ;guOm#G#*yZVJ<Y6IiX*OncCC*5?LF&j&0I=6g&=31u<&0YFtyEVag}Y1eF<;1|>);fe5gm|_WZUo5)I?Z*^H75qj4s-5aR1=A^F(OmHl`1)L9<@R}bd^^TjMPD9Sd_z9a5`e_kC3B4&m$F5c5C|RAs%yYbQ<@GzvSi2<(wxsu3Jb>|io^J`vR^Cl{gviyvkz<fIHi2Y5YEtGEEW$jfSCjQNxxjnwi!6Nl$pZmzdgMl*@iEuq*CtKE|ABCH5y6LX^qbGW)B*?-u1%B5D;YvDp2)2E~1eg&-r*~I3}v>uD%{~krK?@N^JM!(`2C){Zo`9_U+mp6H|pvQowov+&Wz|_?pFmr-oa9>!Y+vYfM60W0-MJrvnbSZn{(wav~7cz+r(C$F`hU2T0P;;vae@o+Eb7=<vs(>MnR1-JqLfDXM^HLugx=jba~r)>+KnUTDO@;aXI<WkJ8q7($pB!sd`9!m>M8m2WXIL2V!RXt8!n-Yd57@at>m-93DlqY7D53P>2S*biGtkm}o|)-vCa$o!S!`6{{q?3M646kb4R5spp^cYFVbTumey8}=j)@S_o(=n~$2*xFv3i_}2YrsGgtFyn_45%l5;8*HhYIDBOg$g(ql?d5k<gX-far-n6J^&FyM8SyPtw{=Xto;4GEQbb5nOx9TUtO$@lCo^cmEFDIx=hDT{pXpGOH9MR#h60<_fglNv#gg)z5{RDVFS4$#u#gu6+DZvJ?tnU<qXU=IuhUsP*kr?$5aGGW8FmQVO5zfNq&@Bovi6yhUrqdC@>rzd^47&9ui@yFG!iA&_(3ry*U-}AyBtoy_B_lX+l^I154eA@Eovimydx>;?;-qyb!{qYA9p2P7qf04O((!kA4j|9L-b0A-~srWzY@4X4dt*PXND%LbjEV9StcE|9m|go-6eiBOsnB{s<_;I6SAqtdBk<}GezI(jS@zzu<_b!gGV4W4%=mAAm}v+;&NQWa$Sg&<MP+=ZkWWHL&C|h5eaF(3rPU`2nxu%3>7NZijoe9vaCJ~=qe4dV<iej+d!jr91EQwu%UZ5Mm?y)LAvt8>4oA$3+`5dw~u-cuu>CI<vRI|VB5Z2*ps@BH$w_73U_CWN@N;EWbE?)K8#0LRIt{YFWeSr&Ar$SEH1Y{$I_d}(HtWb*A&!oHSv-|xd4+J1bHnOWu}P=b#!~9qJEFK0aA!eONbHaigvWWMUiUA1N`PAOn2e6fNt3Yl&DxG>BWF9iud)<cZ6R6!iMYj>_D7Nd%VXM5tQM_P{C^Toe2s`9v%IN7c(%ZxQz7$fB2=;1VR5xGr2BR?>@PC)LG(VIxF=RmJyK@TkKC-p&zM2D>#3?T&%{nhlsgt#ZdLQln>eI0aCdA%wFyB$Yp!bV3E2Id#SffA4oS7iC=3xKxq+!E^nhs+g+8It%~AY`U#Uw`7WaOezZN7f;oc!9Be7BSCZb~2EPM_h_gLk4!j3cnv?iweqxGseGi!zyMv3Ol8<=-2&NkH=B|=+4X>avD*~4J*AfkxP**m15~ZlRqx?c;UT0=7ZJSgKN%sO@|1+jDQ{9axUMx|$oZt=_4W#sWzf@l>(+{*X8?QAX4IJDZE2MB#X+2UzcZQ!&S4=(uwf6?8C5gOhuUA*hD?o7jq11?L#lL@XEjOrY%~OM?x`(>B92ju`vKZPC((rCP8ogM3uvXw*%c$g-a!R0}W7BtfOm!Umwt##{dvpu#S)z=PuKKQ(&$yZ<iGBHj7J)q3M-8xF=zLlqYT0@K+p(Uy3)x_H8*Z%`dGNcgJf+rj_TrmrS*~nqx0&qFHsZx@2})DVU0tQ3f;F4Hm?S-rnkUle3D}m09`hq`fQqpz6qP8O*Z{I_EJm`m5CihOI!lRaSE}zv$?ihWHkvx4BogXBUgBu=D;4F59KGjNI*koY8NGxAX62WUs;T_|Xw9uv{0SF;$L)evQVSeJ<n~qan0*i}d@D5*+)9kW3a`ghH(495XIQz_D%~-C@oa+zUx+^Z_jv9Bfc1S!9JCy47@<`3dO@NaatV2u5N$_fJg8-&3?!-k8B_cMk654)i?Dkg{Vc@XN#FWu2Kjl|^K~o`nnMDK1^S4(Q5Il=l}n5A47|w3j0o?{1-MO|`fmKUz|6^z{TK>EVXoW`1zK~F2$@uZv5M&yP5T~cUWrs8rvP1;;MyLrizJ;+x#66!i2*Km!4<g&dd$WQWEk!kuz+K_=v^qc*RP2&99jf~5cCV1k6YtG>BN=z=^$-q8#sJC+q!AByskd|d7h$tX}QFmdhU>Ou=-m|GOIwKe?wcLsO2usTz7e<iN2nob4^ulnH2kcY_-XHeG_DITeA|pNxHlsfnFG@XR?_43d`QBt|jnaX{lKlsBY6QM)cqbI4J`omWFO^2tVpp67^~l6U$OtHI;*l$rjNv!6Lb>!;ksp%M0a__r_gMYX^J5^u0YRoh@5wVhQipxGz|DI8E7%A4ZM&@_H|bBCFWe9^YH$o31jB7y>WLAl7lSD+YN7TUy@bn@VZ=%-25*6k1Ph^ob7RNdv4tL9VcGL2-zhUzb_M7TpA1>Sw<kQC#60UOB|Zt-GNq7^O2oI=7?5Gf;u?kEi+s3-y&{WvGPLzszMGkje+xj9~eVD_-FZ0mZ_Lzc9e;CwJEkkQ#!&<{m`3Jfga_v20Dc^3|kqmtPo+BzdTrhlX~;_~@rL#I5ec<_?hGucILn>)o@&j5#fa5$h&(n+y_y>&RgMolx!@4DTHYcfg-VYR=uPOXYV617$+?bAwCX1g^UCvxNJ_1WI<o&><S%(yqECRM2k?LmqSxlC|;4z7fXuf4(>N`h&gS-B5h(5JCh0W;w;zJ^w#x(C&fU=#}h=$m9j-rKasr3;2!=<->ugeQV6JNjp|_*H20}Rb!LB!ksI()4T0V&;@@}v_`-LxR!a&kI9+jeKQc{R~83tuBggJNi2nGYGW$2yX0Eem>w09N?B;-MHhJ{6cH8$tsFXTsB|iNL`5g3J6eS<l{##!mkY%Rkp%Guir7dX5N-xK8;v>7PA-{nL&I;BUvWyLV@$KHFnfKy5j>sdrQBBvb;G&VPj)?#T+yJ-;>^JXTnMwKZks6IXzGr`IKB#%@yn6UzM_sWXNZjV*WxLjCj=^QdB+5i-m->2(!5jI&?*3=w?4Hu?h<D86FABthN;BYrQ6*~EZx)>kHim2^cI(}Ja3?!I@ge$G$(!PS~5oG9b?y^HddU5Ry2q#>=LYqTS<7y{j6#OgwasKE}^NDvrg*_C0TC<0lIqg*LQIG%ofH~Pt|oCimfYu3KBHM!T<%;`818;@|!?<HMt0;UPwc|Z0PS@+>s9Y1|vy!^|%29MM)a_=_Upwa&^GF_8|3dh3XZx;rp+_Xp-=5${eF)Z?&CdDHAG+e)lOi*~QAjX<rEIw{l~Bqg%a}D+9>TK7HIo`91G=sa{2XFcNM#>Prnu>V<&Ktc>^x2;$!Szjgw@RClPas;vLq2tKo(Ftd(y(#HqC4}_5#zj+qxdz^pXBm{Qx1rF37#sRO81uR|oz~-o%3ej9DRS%E_k|X!=EDcUGYMfF*GM5EKSfaKBUL-}Li^=RW^l;B*3?w;Dx~y5!%w<zghuA!N7%Z<_Y*9`lEZQF6tI+@yCr;WbY)I90^!G$fouZR_z>|C;KuCS4{k#b)TLrg`6c+L_B))$tM_VU>WfmmE6S`uEP(U%;3WnDQsM+BzSNcKHvoFY)NpKxnlxU6BuXMDq)p`43n*%Ln+7m?f3o9VNwrmafKlYOV0S$TpFIL3&Ij^tn$k0I2TBF$@wp~^CTB>cK=Da+=z?s67!!1iU=0zP-<a@^3S^dRkz_BH$-l4G1t3=|MM`)q{Q+N>hv<<?LNRgfQ$XSr*SOX+$lr>e*QWB(g1zCUOrMkoW7m|L@hntWp(1jo5J;@B&iKe`;7ZcIDQ#5E<;iEj7u|>fdbPxXxAspn~XGV_`J#OFJ8oD2VV-0<uqbhdhCgPGy(o465A&{Lo7dT@4P3zl^*|_bkq|DwDfHf(lZH48^o1ZQ!`N5R76kmb%G?-I-zqBRzRWgM+2tcbe_ybnZTKwR+Z^`ppPXcUv^tw5x{VU9;B9UHe1(KE@98q7;T*XsNrg>EDT~)??=wQ0imzr%NzP5K2)MvRI9XPD}6!6-SFw0Jk{9L!rZ;{F#56HV<huq%dy-+@u3MY)r=};ftkP|^@dncqG7#sYcu>@%x5$j`safW?gJ7-A;2}G4};{W3@f^fVtU=s$AfC4W$4dv)byDI>=Bp3I7i>aQ`Do9)i<pObOgbc3@N31XVALH#~kLv@*G_eKPE&<}^61-Z(9dSbFULpfHFvfsSIfl)2v>wJO=&JzI15MAEi6go8(29Z{Uahn(syt13&r<{c6k)6VTGbH~!e;BPSk7s-O*UkCON$s7j_IhDa>k5`KBvUu<PExxMa0d0#pmcx(>kDA-e3Z9AQRN$O276;B8KuLUAq?4SyR+?v3q+-tY`2KnrM=m@A~UdP43so%<ZhdUnoz!vnF9Y;S%_Ts=0x!AF8^<T*U@0OH~#8nk~=@d4#RxL7(WJG8A)ae(Z~j`?i~1Af+(?@;EK7q>Xfoib_1Y(`*EZlj$%q#U--Z+)CVU43&uHz?rIg=j4)W1VI$h5$2}<qW6*|YN)ah1Zz;9E)dDERM6^I5F64xN$%w=v8vfX&C<kPC{=9o2!rOhd41~_n$ydhz>^`E0*U0HNA$clU43LAeI6NH%G%(7odFD9mGpcvhBIE}%k9NaI2DZY?M<`bgF^Hr=`0YOHAJ$3)5)MtqrU8$Ud9gIDet{-1l)0Hx#mV#BP{T(HLedTlo8Ye6ToPi9#B9G={zpg?v4q@)d~rgk>CKiiL%1m9{VIMkIJC<JIj&?gVhi<<8{<bw=H?0$_Ht(y#_Ksp3i<XVY^V^#|F2Y9trj6LT|{LDgPnLdH4vG13VY#t4OUjaxLvI%NWdBwR)7&wPP%4B`9wZP>kFa!^V=kVLh3y5Xz8my9w)qt$EkeJ}H!;-CyHof<R4ei?JSVrxE3USoM2(lY(6KTm(STUUb%+ns04!p#<uzyrNRTs76{rCvz0^>zIRxP+H(Q;WlSdju1#-HQ9gUU)9&KHMd!T(IkT<qS`f37qh*5WY8yKZk`Nk!n*f1`_G&wpf4;`It*R~FuRyTmw4==qy1#t=&&7J>hN}uP?0EO<Y0tgQ}kGT7P~A}?VJ+C!`yIN24xF@C1eP#8M5!!>p^9et(q!`-ju{BZ)V#F?lGdEyL&zW`ST`C!M#><Aw0;Ir~OY6NDhKwXjH-Sa3N|v>Zpk>zJ}4>n)yBP6#&L0J--);7Lolj9ziuBcHxN>`e<p7u_Vx4_2-~P`r)__-;+E}9CeP(7n7uNm6~kCM+E&h*8Q6dEet-hio_bF=Y_f7y0yd9D-=eoFf4=O5TUzRw*Y+&U#FOq_A!8W`E8gS=$5$8N4?kAh+4~ILPa={)0)+qNW;|^%U%rMq+H`@>0OZ|C2q%Z{8Z1#B~r7~M)gb0$XG%_Me5tJG^te@VV<m+RNyj-{u4RI+<Zxn?_}&&MG?nXx2ZTd3$_+46$WXs04Sz7ThF8-PZ43+qcF<|=Ga>2e-b59#i&Z9e&yv$G5Kk)nJ{I&QqhaLSbhkr3|y%jC1s-N6hN#LQp~U5wqO!;GtXZu;t~LN|BljWa|o~Ze^6inox_@f$4Lg+?6%GTEQL4^Eq-hrXO%+yzZZC-XwN!qYuu^j;h+PkNLd}6a&7G)e-#0g+T#>h!XZss&`m?rty6WJ?MaO@pc{4D`O;cn^QZk!S<w)!bJ;3_0ePwX)EV_n?NnCnltIsY(69S+dg*j4cEX6c9brlh`*l+wHe{UTjk1!!Fhj3?o+xOmaMWIZk$!|A$d^jGrs>%urT?~gu;Gqa_7g*Qq^?UMle81`F+Lg$<)N?Hm5M3M|8$W3l`Mv$%giQOOuM9n*?t2p!IZ_-RwXReFOG4eW%A^?2%xW{Q!u*r&JDYcDe<yJ%qjHpej{Ju%Z!VPqn@;xsFiF#`9NwMNjj@EhGUCkBWD=I3v+?TY~B61m}6jBnz$g#f#8cBO^sB>`NKp_&~jENsEgqvBFt|4X~4c<uZEEevKwMsXHSZ6flWgHX|Ek-S_uAd9A^G`1@q4)d3%^uGAGt-HL;bM-dctD|0E+ZEv+iYnBt%qs(;)9?*s}+vC9b74_cFP$T=zkRl_KI_4GysbNIHGxQ_8dK65K+wXk`EJsP<Xnm1hWjUAp5pnI&<p0PcaB(=-vsO|s(<WBN%6T?CoNBH8wp%^;?Oq|>(<b4)c^7Lgn&ShmK6~ucYM20)@YDAX^+I11qQj(z&*-bXNUG(?`B^0hrHqlC@E#83jV+p?!bYT8J+CGLbz4BUX;|3wT+KkN&d*jC#Fp4~NlnUrO<IkpT+h(?JiF--P$trna@@Jd^Sgwr<5|~X?d~Xun9SK#=0mQcrnIXcvr+N{qq!5pZX1~yljQaBoif`y&&y{s<;t2={fJipdTEfDHSBvV_QtiXX?|E-AGW^4@6>9Iyng?vutyWFgOkOVqw;#L#1*m0c&AC)^Fz7KhmP|IRkxz{R&!L|?iSL$M@>BZ+pPHVqFFOrGyqe^$!8F*Yb`UE5McZadeBl5Jiif4-ir@|)w0{AY3C!}n(C51^z*Fy~r^l4@=MrJaOEVIvhm}4{o`tvnx~EQc9tmQ#K1T{(ppye?wfKW)9RtZXK-|5O<0U_+w^2r9g>mENwKg(lUb9{6Emha(ot~;((to(xhW!VYQW<`XeDHzt&ropV8?kjBE&*^aj`5jP1nt7O)(-F<_;&-${i8_~_k*Rkb1tKeM4YfMWhh@D9*i^vI?h9sf>qp=dbxlJX(VTso92CfhV!w~u)Pa)scggGo8%Z`ilO*I)IKq{DFSB_qi$!&1nQBQIGx~xJULqY@Ow~V)o?<xLe3CR4j{uS1{*r*tqNSA2Q*y_^VofFeF+efG6=UO4b^*kkeWmj*yv?owwyHaWgtgVa>23b>D{_L5aIp{cO72b5W733X6l}Kb9|lBFsqPmhze%q_|L@L$zZaCIV*;QTFTW*d|6XATh+p(C>MJCZnXoFtEGe0@gv)lF|HKf9LXELe?Ll0*DtS&A4oLwG%2fwv=GeF(t&Q9yMK(u7z_v`xz3d~2{ve-!iqt)9mlRxi}N+`xMG>Pjiv7vQP;DU<-<OZvqy4{Ng1|K-%ZP0%KyjGcU3b)J`}iC%(hxno_uJiz#A`>A3l?q$TZI0VGxyed&<RhZVxz^R6;*6#x4?(hy08Ea^g{14T{0b#h}YTST)!-oJi!Q!eg{n>yiTE;GG-G>cEzJM#KD{&kJi;=z${>Va&#N`I>w{6IxL$6_gbJkY#(Rs+Zr@nf<65-b4aTmvx}1&mFIe^w}L{`ZR;z6oZ&ZTg7se;|OI7P>WPLbtyP>1uZ>_1UV>}H>6n0$~hJ<1%se0=gz3~Gn&KfN6H3-MWQxzN*%PkI+0(U@OF+%>XwbXyiPJ#<B@L-CgdFu`_*-g>~l@TSW_9pLJ69r1&!+i@e9L$Y4VPV82j7*Ns@%Va$j}vLSS6G3xa@%!N#nxAALQ4H&!-Q0|vfkt&fHIKYB~V*y6u%#D3GXctY{>g`VEC=~L})phWu#=d0@8LJ8CceBrk(1}3sNIOG_z2qMVhCB&%2V#cbf9FJb1hj~RM)AjY3jfym|mLiSM0M}s{(Hv`5zS+rCCVJCA0qSa$!!D@Lj|qS!urShUGG60jZh9#}0bLdl>!dHe+N$<Uu%js%^2;V0h8)P1Qf1@iD~kj@zUqJ>HHJlR)0wAFE#yjnWYz%*-KGCWy^S2HFO9MkTc6_?WdjE%X@Gad>|3<O@|Cr=6r>itX7t$EJ+Uf_lsA_y3{|)Hl&T<3kAsN~u>e3nKq~Y6_H}XUn5niR)F-bjyUd*9A%+Bs$Lx?@DlQ|L+fqzPqcdgVvkv!G<J>p!{a?o}<ciz(i3*9Pl&;a=a*QrmO=IGPchp%>it#e{I=>B7p5}Qzq|d@$%E}QVUWa=@qd|P;k@1kEd|(!Wo>y-I`ucQ2R_==lu%Ot*ZRL&3@faNtpIzsuks?j^rp;Ut8|!dPxRfXlY0QjR*Jm~yovxv1v|;5)U0jEagn3lofLbFFw@OApxK_wjCOMr|DV$(<AGSmZE1eEU)1-iZ4@|+nPW>AGT?#$X;4^5(<9yocq`ah4AsPopDF!F*A4R1)@$hXER1RD;petrpGH%3WUE)+c%_|a)w&G#?MEeDD$X7JkLumU63Rd+@k`FL>;Jgf%IyaC`_+y)#|Dq{|?1j}PeW|)_@l8;>-|bM)YdrweP^wE+7`o>I%HlLsnSV<>D`y~}=R?q>r%RAA(mc=(0?r9CSE=p~OAB|eXaqW;4>__vv$vpt01QEZp7Z>|q%M^EL`?cu_&jSW7|YX4#k#xab{<(!>N6Nn2tF^Nj=_0J7;GZ2w2u_7@;-Ngp63)v_7X}Uc)>Z5thgS_qM#`P_$UyDPZu8@6LylQmu;&=C;j$B$E!UC0QkE^e2aMLRsGvj9;9pquEc_MN87F_>-b4HwS|8%34qq)Rdu0wohE<PJivjCOPI-cdCV~H^*z_WB`@%fuNj@YGqqC947r$Q<c!1WUuL<1j|;%sO5HK!zC6$>405vuZCi?a`p)+YuZ1*H5OY#Ulsi;mQ(47gg>r*U9vcso^TKP#fc0KQWRU<)%YMxRV=Bop*MVUJA8QNiP`O^W6lIDZ<YQEGl};i-=X<d0z}X-Z;EyPBPioY$%j(agOlEy^`72hV)80T|>wI$as{+nDIna#0t%AehDo$-7c>UdvM95y)^Co#1SvUX+Ry|T>^;o_*uHL##Joa@?B=cnFHRk&*mA-u|$OE2x;M4msU8|LtUuM|U{+3td(8<Z<`kzLd#Q=R0{XH7mJ1RlKyc)RT-B$u@FJqQ0sKmCSW03WMRhE^7iOQTA^b!2r1yHbL$p3f1$sE{}jzVLj+@xM|vpQJ+N6n9zp39FuxJnlv7h(G*mcI)fYn{yJoa+YPt}dTXB;zNk<5KBtH$ecVln~7TQ?dd!mehtYGVxNi9iLPg)7td&lB`SaE5WAIZ~hS#aHILN&jQZc*9ciI)4wewhN-%(xvYH?>CM==A%Ns0U6l|fsUBx?+{rO}9m`=4e+h`IyjkX}r1^|%t&=*hTEjO*R6~0j%ZRg+w&Yt)+0cxD=Wi(52><xI>h`&*3mk|_x+=#>wJ<J)oDe=RLW-*e#I!0KRpFxz$zPyZVck?u!)HF)J}%qdSuTEd(4cC!R`p*&gTsAvj5YNiwgg(%m-MbltYKWK@D4$^m9*-LYE#~PrSHsyV+47tQKEDJ*owwO54eMdA~z=T%0g@cWq`Jw;XttM;zdkI^1p^|4MEKRVfDYzIT%Te^s<(9;!EgobIxUB>l_l7Tez8ktoNW1jPyLO!F!8S3+xhNNy2ZlF5waltLYLB23JIv@TU(!7&_EQJK(Co>&rHe8hkE|8C`MU5jVEmA&$h_)UqRY&V&dFCUwwb3#oS0YYuZC7?uwrH!L&DI(Xw3Y<1ol>4Pp`oKY<q9iW;klUCt|VA%l>&++S*Yt^>1zag?cKg?LkzE-gonP5nMgef6AEq}?%FaFc7GdHP3LHDp*{vJ1oZ>N(XTS0ZLD^;D-)P5Dmf7|2R{EGdhyS>x_LYR#W)23~Zv!1$b23`nbepx}|kYr3NFe8<SSqqCMov4ItP!?+F7yu!Tp@6bv6>^F&O%ou$+HUm|u)-sHB-;i$dL^oeQYu@93>DYt1wbN|X8oOOyX-xNR~C887ZD9+wdBt`>DB88?c`R7M+KhzG-R?*{9ex(Peke}y!ONpg)-YdB{`gjYI-GY5ik$rl^2d4Qm0shaaMD<uzSQVZcYTrn_ybBm$%k}-Hc8a6-{QF13B*w_vJ&}5<JK1iyu+cxO?LN8j%-(BJ~&mIl4GO=N3#5USJDnG@9P5YCHvAU!8}><~x9(K=jB|78BE{rc|GtuygHazTXi_p|C?6z`!6Ua(5u?qZAo_R$OJ$`$CU|C^eZn^|KKa=3HSfW4lRzbS}6l;1rm4Fduh}?|M%Y$NN43IV@@f`+}GSxwoAcx&RnEUY6Du2<ZY*Aac{9va*;|N_{|bcKGJCV*x+Zq^9)umlnmu);JAq8%{xnYPYW@X>Bt{XSbr|GQ=hHaL$z6#l0D8r1?xzwn=z{DFw0S62`>y$z`nVZJb@~AAJ&2jm3MeD-mGMuqm-34vHy?&u@ue8yLTNsZo4;ITu_M8$qU1_~060M!&qD@5I?gy8$JTbtY%{Pg7YwhgaL)bbtqj9w{zhvPs__!<<DW#G^iXX}>o(G(tMcnDl7#mln0}v$W>1Fsy1N9!`h25zM;>?d3e8WlR*nOi45{S47R_@rqK6rXScZWUN_?1E|o=5+O^3>QLfUh%_BPt7SNKJ#@;I48SMrvuc{H{Z2|2r}xnhrSz-v2koSz>=G4wZq{oOZwnB?&T1~g#I=th{yvM%B|Xz!vO2hMx~&hFtw;brI?+S*!MUl;Sc8u}RCcIzhnX14B|B+8iPqf(QkcvEx=Sw`!BXHAG)04mQwtuFhe`#GX?7(h-NG&%sVVORf(yNs7@-<co8e@Uei}j$aE7Jkvr{mph3>%F^E+FQJf%2~cI<%|#MTYQ=k!`(US8AEmfSn~UrRd~l!_j(aJ9?TMaGi!fReJ_5-6`R#3QuhYaLPhuG$dAEf4K=`p2MneVdOqa^cHI!Gj1w@>2LKR54uE6^9qar$`1St&1LcXx`ITH@C{~(ayqOTVBIPi=3(4+S%e$ce5Zu#DD=#%O*J}ab1NeyEo6keXQ~Qk-MpB;ueru*~o_caoA*xp8hUX`~%$#Wuk*@CRT)BB=4~0Ly(GTCl(Mh!}D|<4C2KM`5H&<;xYxG4oJNJ#la4S=e8?E02Up@lFbn&%foNT8I+VoS3;Eii89kuoc<oT==?4ju#=U_8u7&|JfjIq5`mIitUS1&QZz{C0&ODpybv80AD6F#n710~Q1yguHNMb+5s`3j#H+fCSDjR)mCwT>E^=5Y|5lDwzUn(iA`l9J!?VeCRV3WwslCDRNe54TLrFq8ZVqpIv5;ROs8#y;bwlX^8=7)}I}|VUFe;vcFC_U!*e0PruLy}0L@Pp9tweFK$?gjs@ePK+Yd;@pV$bk|(qgp$Or|1InfPlS;s6e7A&4rwj4biI@%v`Oa}(`R(Eujs%w0~^13;5S?cdpK-g4SSgh?r1`lFvHCJcvagvFbS?U+Xf)8oJ0&7&!x_{yVAy|rEq3$P998!bWZ<+MPJX_zsRs?+YyYR}Pn>M_nFO^UlrCbVH7I=Kfe?B>{JMV2o|fCiluGu?=mV7ID!?MILJFH^P;HSPHh&zXG`3glLlT$(@0p#JVw2iSf_kAaDA>47TldB+kP1+g_zGrJ3DofF-$gLB;!PW%m^^G&uNQBxS9P%y4FLM!vh;2YE$VO;o)idYdrcnnpzY&HRajM7cA82HumgMbx34!RYDpCx{X1;<pbniFi>AK>lmOEWCmn#-}mTh=2JHF49+60!qb_k80lZW}c264(<-TP4lN1)tm!H)egGMIgUP<N2l?(@DvaZ^xmqY%A4#D-T+k(}-GT#<de`%wjSMQ=Xzz6*qS<J4RSek<{gM4vyWQ4q^3^8d1HRl%-|u_3{RewNNm*{CjDDPhpLe9@Z7@qQF&kkIyaimp7!ny1gnkvF}g-=$;~_2j|pQHMLFTmG<$VLR|)k0T&28c}NVNjy2LK<v6WF;f6AWYf|7D94ppVuQ0)GIiLkuJA6Eoea0QzDsR=moS_zrvn~}sxfsR<z;HkBH44N}*C7?IMb3*)#wmXNBuN4UGZW$ZE$JuN+=dK$^RF3ZJ;l;a^&Z366Jo)DgSrS-81V5OhJT=mz}<nW(|x(Dn>X`2LG_DbB5Yh4EjTj|Naz^uvruUUS0pzGS^TWAEYr*8j#9<e=5t4hoE^`)L+)mMso8wAT-R#hIPP5qkP@xa6p;Zx2gu-s!NvMOOb`bU)=>V$$V;=INE@-+V;OtoHkxl<@l5laAO{i?jn(vQ!B??XMvY>NFllFQ-|D_1!JUPvi5$a=1w{Og2Vsrz#4f)YjB=6B1zD8U9_9ET4yyI3x_mXYw>Bvl)*4h{B!uQkG)=Y0TGCbDo2^Bd_~o|!WYXjBPs{qAYGioiH5EAgW;L3gys;;lv$3e=2<WSuTFBtf{JuB=vA}<#CqQ>%2t6ufO(-sfGo-r7emFm@L$8Bl^3q8+!@IR;h5w|V?dFh&nTUOoe4cxU!hqCy44CK=kYh2(7v@vJhfnK+C<e6+vI_e)R3PL|KaN%|+Y1Xg75%h+%-}<;!T{%+M?qv6MGJu{FdvziV}O6&97_U&vi|1py#h?)K2YX%paqUg@g0bd^3KN!Z5==aK_mg8K;r{kmDvZ=sQk%qu*m&9FK3j{T1c}U_blvO7A~YOr?ESIyFw6i-8#VHgz8X$Z5Uy0BkCV_)urRIV3TTia8{W2VU7NDg}Q|B4U###X4`dyH_K-w-Ij%gC)G_f<5%+r4Zwqgf(|c=v4g=*f?M_K=Z_C>N?w-MQkh|0{U>~g?O?Auc}m>kjd_e7c}eN2$HV#MCtAUgwOtGo4s_XFNbDy%-o<hxXZQfE#5>2NX^8YmtIT*)^@9=ejg_avxJ?>WV6I<u*+##FW1X>+h!+hSZla?A`v5u`o<Rw}IQiV4D}+~QRu0E^J`5h@^bkJVda$oG#{2s^VrKKO+=IKihVWON<WFQ=X1?qtD{15)lUDn!J!~EYk)VBnP3^D=#_Q~SdPW;sZSzzkxx@)rV^r^B$vqrx-wYQmOC5dlbYC3x+2JabI~0S#!0~Xm5(3l<<w9P7B-i>wWK=lHjURZ3o-PdF3R|G+S{xLIm*ps&=<_{`lQ}^SY@6RpIHn#n>vXVPFBc^i+xBO}sfdH+h*_b}P_W=T?wxG95kpORWqbJppLTpdEvz1sLUleyA7ru?cU4hC7zjvia5@l`OU?H#{vC7alPg&rqP*K*2?G8Mb;+#vixNpAign5&>pI{AJd5w?nQZ=4VOH993LdTK0+5NKEIneT#TjTqVuk6D%jNnAPf*891^vIT!EV(H;5DiokW!ORl;wj=FMw+#Ql+`#s@dl6i^ZuYCnEsc6x76*Sop9qAH7T~j#krVvTHh&$EICE+q5LuGHki`9wQYuz*(a6D$~=`NX)KW6T5<~AHPpvP>&O4R|&9+Q<|u2P^^sjt4zlA3zSxUWq%#(T}wJx+!@;4=j%-fNIAfklj`P(-W;|0+Uslq^my0$w}PO!ez@-&_zD>gP^F!i3me@=$cbw)x}5zmz<XT<WmPj{w7||zAt-qT(po_&WC`g%5;OV;EL~N&!pP4{L<!!uvy<`o@@-Awr{YCj6;yU5S@5m~*E1kGR~wiyz$-S@e<pzeFU_$^3%-4c>n~i~{FPTlER4>I?W(<D6j+V+D;CYj^i5Fs1LJ){P2nv)tRU37!?WFJzodHOG);I|)HKuCRT6`G!pjWr1=bionxVy3GZ?FIWLMz^=6hS*X5XZ+@37t{L<}+-!uyx}p1tCfW2K{Wzj~#HjmP|xUrzlr{j5XRicsnkz2CYFi+djQrQ&Mn8H@Cj)MWfv)n234Z_M-z*B}T0)ocLJnLrbI{zS)I9MW5P#h1I4Tm&USU)d%VvWW~k;h%fzet{$x<;{j%ioOEHPQCqn2<Mv~4O$)?MN+UTeK^T@Y8cIe-2x^Y+OIy?9$2DfB_%|0(R)3luOIt7F{m26ZR_ddaKH1N_tkmw4f5(i^%RSuGY1`<%DyUR1cRTVVj%sG?iCYQZoipRk-ePwNALNi;+*#u<Cuni7_khl)0&Cno(@fv5YNyVDTGH00u#1T4%!BGB}t!X7%A8(K*G|ZLO0FmXR=(q)v-DcvrKsiC=@w4Ye0rNC%0BY)-@t3u{4UI`zEBTF<Oc1YzqAG-~sCZDM3YULL9bG47D6Ih!SLWUWQk25U^>JXB^II!VJt$7T*Ue9|EYCD8_l|Jnu5s7y?5Gd}cMenQ84dFf<6-6{>s2+a3%Gw@q%qW9ifX4C2<zRK*5WfFP3*jBTj9eH5YZuT&iz@PVRPfIvk<4sgdTfHa4gm&!h(c!FdKanW=P!RDA>B5j1NQsS;jrAlRZQa0QD-9CC5k_8UHLnv2cWw&8SUl~}|RIP}!6qWcXv{0<}%)CJpCS_;<nv)TC2f#ZZv_^g`cI<MN9ra;va4;WI12m&92O|o8EzH(}A+SRkM4ou+qKqCmCafrz>WsIr#y*R+vafL4kBYf0n$alX*1QzKfE8~!kco)a@r!%ai&{|~8LgB%-P={9bu`_QuALR{Ys{hy8W?nlZ|D{l^TTNO=v$g(1bGPAKIL=6V|(eiax?+yHeP!Ws~_kdVND2vX*>8wG_kK8lZ@Y>Q-$h9gJJf~dB85GmIOQJL-E`F`2Y-4C-7bklg5?{;y-lR{@!!!FHJ94*3Z`lf@ylmY=P7n%XCu?vW<>N)77}R-+S|6*|H)wU7X1(59jLJb!qRf(8132ih=5AxG5sZ#A|OmTc=<r5tf#^OT#IY|3H;ERQOc+VTxlGYy1hT#}Cs*X+$oDD&d|qSh{<|=?6&_d|TAhZD$43NQ-Ren(?#82V0r<?62tQXv*05mp<ps$WV^2^4PO@2ZoK_(D6>p1H(<?;N{7Hrh?=*nPs`iWWwk*jo!PcO0A0C#g_QwSWyWAAui;;UwqA9SpQt*zyyRfNWqL*c-juD3lHQch4-$&g_%gq{L*Sb%zTK*p(y?C!tqh%Zs*J!z|xt>YcMO#-7xdLl!H5nS3<Fob}Ohc?5l8Z8p9<s4dcj6oOEcfdYxdZuBVNs17@(V0LUU(7as1pOV0Y4yez5}lAQ?Hl}^W_xmIMywu%KhPkVSA?u6|YHuHDMpRd1V5^;PjxSf$(G0sO)23RM)8Wb!nHh|UFoXRD2Svyt9sfYOhR(r{~KvB>TI|EA^TL-bh1Ut^c8|5YHz+mhYaT7)#ryH)>MlQ_E$^7la=Qd_TFsHV~^<I%IeAZA@E^rSAd(4?cxP`{ouzs~xFHe$njg2&tEoZY{P^TAMJA5~_qcR(tx+I9&#RO!a1wzn56Cq@7J_HGeMS<o)SrtKo-JYPOz~KwCijOvua|pqgw#KqyDQQ~){jC*cg=1r78f40ky+Dbqk`8)b=UL;t3Ey6o@W@<SEaW=&aS88*h}(+rdK>$d6Q7r#4@^1AQ8EkaHkeyZ5p}-mYqoOLt_$gjz>%?JcldvQY{MK&M`I=E0;RH4h~>!2jrnG{TyqkUF~VvWNgg#B{d*PahgQWRm#q3Uq9j#xM$gY7Lrg6w2x+s~X~I`XqPsIxG0`x<n6B}_cVoB$FfYx$O(Xj{!4~uqDH)e)z|98>32!vD=#(Q&>DMooZ6hxkq?ys~<rCRYI7A1o{wc)u3l~n>_QD_fE=eGIK*tX2r+@%?M2q<96$-xvWNEOSY+2bTHd9}g!LBjNiG)20^<aD2nc~ZA1S13XVSqg(2X~R^Y<Pq%iGrMo4}!>z!?h;sYtN6{XWnUnNk_iEh!~47f6di`>e-naKL@z}HVHRg*nuqfqr8IEzUxm1?E+O`vB`Yq|Idq!vo6JMT^EwvGz?x&{XRbS{wpD6GYMwlhf&zgS?Q~zx5fwEi?J^NU=7kXakZ6y62U=`kHs8>kZ3=dd>lrI(d;id+oU2VmjS3KlugC1w7#P0Ai72+Ck}OLQ8AYDVvo$;uf<%bk$OUo(s)fd*#X0#pd3_Y*0|#O$8`K^Nk<r}<4rF4BnMI4?7^`AjJ+WaiPdr`81WG1@IbDi6)}H0h?y8Lj{!%^tTRpgP(`P}-$?$&+GQ#xWDK-j(n(hz*(i_0rw>*QL7Gf8pq5uHXCuRXK4luED?cNW3ql!+H22u2V4ruQd2P_e<g2o!j6k+(@sq&A3Eg9jB{+Wh)AmpRYAmY+w`JNpk$Pi-Oko=hUrebVXGO!Fd`<{aBtkju0$gHJseppKX3ALL$wr5HASw{Q7*?D@>kldHfek*;mu2X#tYN{rZsX;llQJ?548P%^Pu&?>a;7htTIkNj@E>2JXqfXZQ>knF*~^jv?&AV9kAX&aZ9D;C)VfZl2ijE-9_9fq0e@Zgn_hCjBv^xzCkH{e8Eygm>YP($m84(YD15q}R1spQM)Rqenh84JZO;t*@F6X3QSX$$8IGj;^tnbgo>M6=vQl!JXA&ka>M@ft80jvfBm=GLNv6rOJcR^(*l#Y1gwt<GJ%|%D0qYhd#^qdn@U=*KkQbWy+jV6)rAj!cTQV^G)S`<EH4IVM8_9)Co(Ul%6kAgqV!<4>6E*G%)3@V!-d9k4g{0j?sqcx!ymmr^PDliqY1Mv|b>ys^Z#WwHn0b!*dTcgG`MOB6s+uYHUC1IC)*01U>8oJVM?FJBd*}&qMd2Y(=MD$$K6Q`AU#8M27mw7eL&}BALxyu4)^8c)um6Jr90`h28x=6Cu}l^WLifC~#3BWUNGEg$EeP6N%qncE$Xt>4MI-W#9)iZL!41uV>?NCy)KfPQyNy)1&6pB&9fKw$a-r5qAf(@V>NwrI^Th`szkLtG`XMOqdAr(NN4Bgq>$dT0RG=H2s07W$$R&+7g4a>_7k=oSib3~b;gdsFu>^F)V@dX4RE$6kVJ@UyEYjYgu3$N-h!1JBb>>2Yrb5pssGToRlu+zqD9^`2UsVaAg++&52`2%6HLEHa`PwU)W3XEmuRuEtE6PB)Xo|)V+F|xzD@{a%E;5CgOxnehF`GlW`sZv`@BNb45FD^>(R=X(zLCiEFpuyLwZpWX?Df_03^WP5UCZ~FEMc$W_=mF|g7^PPUOE6IQ!Oe^IFQW>KrHJ>rsEGv0-*<@wto#t{_zk~hdZZzA8Qx|tlk;wtA&a0(gaT??NjSbWnaMz2u>lTV#y68yM@#}8e|Z$aLF-PXP^|%RF~l;QJtE9>Gxic3S|psJacl8USO6iCY(kt$*QKLUJb3sqN0b=i1nFB8Rge9)c|glt_m8(Cb0HEkLEhOu}vZ^k{=ex2}<%<by+af)=M=lcuRw!Ms8UGl|ejWBwtPu^>@<jwN+nsBGDgmcK!YK(Z&|X#xKQ6Sw~;Cys&{VeZs4$k&6c<-k}#e>3Wu$Ngom)IYTgLkzR817E=Ll6sZCvQOl#1T#1g0+}!SvbVg%UJY#W<))I^E^e06#YgPg9!=#`2;v29!KSX@<I}vUtF5JGfQFL?w3QMEa#@BM2k<lC^=hAO#9Y1}rondPu5qwi^>@344X1i2-u~ZEh%+%6JSg{8fk>+FSMo=L8&30NPXdtirP=2G=Ebi?R+-R4;Zq!2|#2D84drogQDR)WNwOJk=+9dbZ5k>m$^<oyg1%#9E69H-CQ7P{?!naUqx2W-r0;+Dr<P9+sZlnmGam_|_&}L3ZoTxG~kf?37s7RvPe31d(`4Lul-Tf-0Le~=SKci%I^CSydj?z)D`hJ`fUg^-s2FGa)9jlgBE7$(cl0KW+rQo^uztvD1&B&)ZBCJ_WvU-Q|(bSrBMZ2_MGE?CTz#@_&cGb+MdBNet9)+@hicx35gq3YutA}pw5+R(jf``+LqWP`tpmfd!4I2lJa{7c5pay$a#KT$kJR8;WH)cH`T67fXf%<W6V8&;FJJ^N2r>xabF>c<P7V^0`YjwQ>%gD2gI+{FEk$=rf(NvvHiloESPLWf9@YKSRcp9|;l+tDURi9N=U+J(gt|VYEG`t5;BKzhW@=~<upq)k_6^~Oa*ENN}RutGBBlE==if~4NifqkI+g29{WS|2o9kdO+Yov#Dt2<$4udY97mMM2ea8}11qerH4&Sz$5k(HV!i6CbEGRgD-h7)PjyzVkSH89%o5!helv<I!{ArVn<@>611rRO8|@Lz`!HI>I4Yd2!3VDK?sL%@ED3uh*U#uq!lA>a=_B_=3}Bxcx$px(z|OKG{IObtj%Ka}~F-dTQ8P)X82O%$MfCDzAIG;meRW?J9(iWAJ7`(egXw2|&C4WPZaE!D$-k%7m^Ooz(YkW2QaA4>cb1I?47C^HXx9s)U?9edf3h}j<e=1X0WH7HmG@RjVxe@$P53<yZ|0?^d+y}K4;)8~w-9$>G|4FEdjW+jz|eB8M8G1DjC8zoc)U%<Du&kDp-Qyee-5(U}PbB_l7Dx+vdbeZv}=0yP$lIAx%ihDKewFpOLko8=)Q8R!p5sMIr0@TnsoAUz2<-n(3T*myluDTU<I)Pt-x0?YAv_HG0mKY!#RAzsFQk5l-lTN{;OV+qNtU2bofHO}1W1iGJHj!upSc?F0#@hDuxE-Iq)P(^Ay>`ndiLNv|7eo@#92<gQmIjfBgCg?&`dQKvg}#Z4)}{LPu<8xr){9oM7QUvNg+vq2nE@5C+Q6Nw(@3OU^^1Yv;`9}lMNd4&Ap~oFEPg>iehP9H65w*4o<aO<oHsk_zYaa>7WB_x><Qp%yX9}fId}c0<||_PTG*TtJo}(qhq};1LbV_j3f(HRMSyZQQAi{->dWaw_(pXSj_lfIs3+B=mbb1Y%(XsZ#isWpu#7{v2=BU9<AWLj-y!Ev+@O$FRh`6rx$_k8H8wvyN%8Ugl`_3!53-iqm=jpHpB-9A>$Du5i1R+}_nfX&G2xuS4Y(llAMCgyJ=|EXa*=;PP1n}qRr={|y2Qs}1n~h@5R$lMd{uu%<fT;ZER!DC&oQNbblA=|OyHVK;UB&E{_zWLHUc7Wl)dpJBMrh_(5ofxosbW5B~)Ku(3HuLBJAVu9Q|cvSYr$ta!v~>PN4wIG%1;E{x{s-NX1Oe@bTuvp<+*~`a#icp;8RnEBK#C>RF}O<n)|%L?`Hn2D!8&=|AiGnxHc~iBNk0tYAk%LMvz1JV{J^2r&jX8AaeH6@t9|%iv{C$5j+L24deuboYKiO;0)05{*wv7C2oEHbz?+b|f@xm6(16QiC5!s2Hfx2+%ep>S*|wtaAHK-v&ff<Df3mD^+5=ZxxA~H0zDAEvRV<`H4JJc4CDCNX4p!#Lt%M5M>%xKZR?$A}&BpWT`O~?GK5PDO}Q@>52sytM}u4grBXIgdpBVIxq#@C+|=R%<x@XJ#VF2H3oVU9h#_4_7t}unJT7aw60sWWo8(Z^?4cCb8p_Tw2PlqXy$IQKtLqK8_<#;>&>naL>755zBHPnStqJ!rN2+3aA_1Z?Y>NkT<fJp6w?{kA4C40IJglx<`Fmo_&yK+P(apQC;i;h1Ygq7VUMExW1xspOTFQLOOAu4nWT*;qa>f&1lD}d2>gD0VwomijfrNP2Z31^BFDz$&=IeydMz!aH*#!4S@Hg}R46$f8=<!jvIpi*#WeUylD2$b6_Q3CW-!0JKbXn>=G{55!<@vop`BfD2f`X`s?vz@d?0kFsdI6TCoVUq2Q&F_eCu8*p!TQGar*xznHdt6iMDFhzx4Q|Lqzsie}7eEQ?fL`(A25O5QP<iu`eGjASx9BeG9&|W2fIsV}?dcuZ7dclMBeATgc9il$(DsMew<Z0eA#siFP6S+&(F^zc#((Fg)tbH(3)#j_?j7V7ZrIeQ161S%xkhum0XQARLw`1)z(P3GAo4qX{Rf|2x@>)JXt^=!Ft3Pj-T~e$NNtI&p4`B`)-x2Xfpk+L1LJ^_b>8-cYj@!b|qAJx@4>Gx};wgS}Ty8?O&M*ER$DU${a@-)Xjj7b@><kqi#hwu`-Qye?#mdtWj^T9DSegCva?r$(!_P}_B7qqkfr@nKz_ejd5^@>kF;y;gt{r};>ZExCT`H<f=LkV*dYqF4@ml1Nv)KjGIydTH8e)0)DFTEw!%nYm<!Hx3abPND_-v_yDR>AfSLfNCR<feRjC8;jqpac1IGSGw4hYw6#B{@4y}rNF#91g=*dFwNPxJFob>8_hxh<}>IXLp=u%0-@kHNqSt*tU)YM>WSa1(0Z71VlbGS6-^j<EY=JwBpySdjmL6~KY5+!pdScYb@SYAK}3^W9!2p+FejKQcsWZXjJwWcJmxhqXzhrJNr--Y1{yZ=AynfiQAGJvzTxb4I9pj4{NhafQM;#lRW&y1984OwmD81RKPk<j?<oW-XvUBj>%v)R^dT1VbsfAWF2k5YYF%M6{?cGyA~SWpmDtbIea4{pCqQ!)HSfg%S;7-yjCPgCN^|HDP&}lj?hThMn0VPI+pY-ymg*jjZ%xu9E^%EE$b(_+0i0RO!K!A6Pmqk9L6Vy_=X@42R#ZZWqz_X)F5CTXG|@&Fq?atfF+@Vb_GKfaA~@VVq!F|z^308KSf$l;8tbc@((n%)ruWd#p-w85VfpLWL{!nJaATN^gNTt2D5cZ%GkUUxRvO7ANQ$vI7ZBb&t#Ft%KYj%Y5utF^E(U@hrh+O|r6^O*sDgW36J?~e;`&ncgcyqEhp=_NkDjl$*KK>C0ReU1=4vCs<;=zsfFS>^^07P@iBV>-|3uRNCQ04WcPM*7P9#_eS^i%2=WC)=OJ%2mxM>zc7<cwWOru_+NFlNnQjQn#@0CD1+6dc>3%`zMFKm@S56?l#^}kaBjUl}6gd7(M_{W)tn+K`38EYkh1{h-X*B`qD#N_PSr!~;$?g?T%zD^q7d;Ul8p`|VeS9^IKQU+Fw{sdhc?ZKWP@9YqHOJz4LpoTBVLWtL~fls?VR9hn#x#r+xjlhFP(;{u<3`>j5wI|fqH2QPm(1tgTZs1m=Ke5|Xvb23D9Fs~JIJ86HJua-rR<Ibyw#XebV_;3a(@H$=k1jMl-6u7IgstBV8KUVTGm}ky+5}OK77*xg$rVGAB%PyVLCF=8qEye59B@O8iLK_1pVo8!Pj5&4PM5CJdJP5eME?nrfivkeApXMxV4LFiDTrgogY@{h-T-LSLbBFMl(NSXO`OZg=)(~(nhm96CHV_IJTRORthXX}3jw&b@8GufQTF(M?z=@@FckU%Nj3|2VUeY}rq3iIdpOFHRWk}h4kb`U2H(*`J??S5oYe0ByW~@lY4U{J(ifKZ2O-M;vAA2+_1M;?v6s4Q#@3^jYRO^G@0JFO#}+5dQ1kI52WGhIfqc8%tt|WU^?(#$B~`etJ%9{5klJH`2eeLo48X~Lkz8C85(ss$6QG(5YnqC}{3zj}wQx}-m~sa9%oh7^UE4j=4%0UKqTn5u=)GAOORnM$mG7nm>BSG6RZ9;hC=;Yu0Yo7O1T-dge8AB$;*3WVWUZlCBe?U!QYG;;MY>{4In-kCyTa*sbQhJUl-(YTG=DqS`v4rcvC+S?@X~td%D0oa*+bkE4BJQ@2@;rKI1vu8ev;*`)ONlgZ6k$}fx;3cODNK?OWJrKnru5})<Q8h>A<T&K+f`-hlg~wsIXz$qew9x<IOenGss!@Rg;;JCAa1_WAl?2B0k(td@6EDsGTLpke==D`+*MZuh232V!S~O#$e%A!X;yTFFskSe)U6r{(s`O$<vKy&4K>6J^xYh=2ey=2yCs=W6j17E|ub_oLw#4<Qm9;%CJ*gD^W3ewwX!K%>X@`6z{je@Az}_ObOa}F9*BCn_~Dd$ccDDnkiE~TX5!sV^qC$Nn>KV9*M0!^o(d6=AoHzpQpJGF}2AhSml%0IpOZhShRVkXfr`R{L+#e9x9r=ATOC()21k;6bnEpKQ?Xiu@Ny?FtHOn^Fvl-!J2(p2rCVm^=J8dUXdy?*!zalUk<Ut^4E^&=Y88(F>E-KfVIuQAGFkHC)!FsXw$uNquY@(OI-$`$Zr1+c=|cZ`@6ripKz!AU(JvR7rQIlX4pHjwP`|i&!nGK!VY{P(LV+IvQ!t#tctc=Ht~VBsZDJ;x6yq253amCsxABw>bmDHUZTEZsTnf(QNb#fIe^Z;6`B!=M1&cg7g<wlYD~uA{j#v0yL;l_RVff(GNt`P{JR2A7~+pJ<*2c@_|xPWzkoeiDcQKYy1TO35jhZm-2<DRm8a#bw8$=LiZ(NLfNJ;~8<^B4O2#Po)Z(K7Dtuac3cvh6c&~*HtN&?o1OkXUCsMg~5_Odpn`#lmlHb642+3Ag`e_cN#icNgYYcPvBTQYp%+ZWN?zp0cP^hmtWtu8{9%@7o<}S0f@cr<^$<kjx<;7F2MOR63M%@uuK@;mzPOKte@0jqtMifH=cjwwrFS;sB4S;61II@b?`ga9><}nny{1#V-q{*8QYG#88&I=<bxxwj&kYpAnN`!yYmy?iO75P#xJMm`24n-Ow_zie4aAdjxa+Sy7iKJ$)B~QHywAhLFf}9nKu+Z=TCOfbbetS;I^t+#kkhGKQWhZ`jq7P6<&}r;g>>&bJO%L*Ffu9A~QKe!hGW^QB{4Ym~DtIV}bsopP>7tHYx0gOFVe7iKPYIeaba=?x7ZEwADdY?3wHv2}=|se#;M$x%z~j(=ENDCJG!9h3Hie0xN?O3=l9=jmCdFsWOANLR9a))gD)YB>HGp(R9=v$utKu>ADX^z=yx2=)uB}&;OU~vT@0B?AgkNK<WPlji623=nzyy@D5(&sVCqDi3^`4H-wpWGX9SDgMC}o8;N(9#IxuK#EoVF;nfxo~GI>0a7B8g0ro;t(nXQd22q`MH9yD4b%4;o7A_e-7X(}uejitNtrTGAIRs<^UVSuzQ=uWzF!lnIL;hY$S+ny;#1TNf4uKLV(z?D^g35Ng^63ldcf%ugo!A(W>nfF4NC+ee(917a0sfv}Eaw20ln!kkK*9&#EGRdnk>Y;dG3k02;O(;`$~-zyiYM3`hgL3byXy$4kC2>i>-ql8s~li6?y*;r-|h2kW>q#aQ-k0`MCPMGWrp(boqp1BZnlL$}4lTIrbOS)EGDnhIJ_sC*ml}l34JA%7v&}#u2a>*HLPnkhHX7U2_Xnj%WU)x5y9*>A2*fhOhY2jvh3D)aHV@_xZ34jP1UjVSqI{WIya^R{|);{xoC+yQMt!W0|7=g}`h<4T5`<haQBSI*nzKc)*t0G#14#ZjKr%>N?lIJpytN-B&9q;G48CsjBC4GD&cGZEUGn90lz#(p<iwKs%Dw(8@>J<#nm`~u-PcqpAN+k0BtVllHXy(b8m*N0zlgT?eyWXvi#f1T6h~KfnjNl?A|K6f7<w2rMuZ!~xO#I;1X-#VNyC(zIL{N|!Bkbn81vLtor276pg-%B`^`Q~T%?U&RnIHV~mDyRv3`%R)oL%#g@8t89xmcpXPLqv`H17CML2Ws*(3#1B<so0BD>Jvgiz*;%<ePsEcxtl|j?D--ELd=UQV6Q<pGQTV&8%^?{B+eGDQlI;I-oxXaF!p`hFu#ws_N#+SybMeaqBzsoy7nfL*3-xKoz?w{62{{r=X1^U>=pOkOI9T=w<<=5lYK>D#t0$iN5kB01$1>ilKVJ2{Lh}-_9U=J*3rIV9_sqATYlPbb<__MFOgZVvptcF)aeL+n;_z2+08nGIu34TL%Xea>q0{3{3J3E<U(xcK|JY_ul=fxf){Xmq`ey0sl_Lt4ps+!p{iXDQh`^{7Z=UolX&jT$rPse<q9=X!^3ulZg5x*-kCg0>(Q73UwLrmr0(7+@p!*W#Ul>yqp75Q2aaupaumaDNny)!jhOc3X6q#A@p-9{*}N~zFnc9P!x}>h%L3A@JG(hbEZXZ0sxeh?-7l)y5i>hTFWn;`}KWqiLbkT?G{Bxebuno?g>Bk%HTIWzYv)?{nH3D$+f!2B4PRo^^BYKYd__x^D58nIu|Wy3E2xn^;6lgM8A(TIU`V@ZHmK;?ET}DN2#?iP0c_GUmx)yOnHK+7x*Sd%il@m%b9?sN<RAvx(-pespzSWdn*d(a5nR|{h&tkm??jQ@h@|AF%n$#2zsm@4kFRjEHvSo4TjSc!Xp$@(rX?hLjN;AKY%q<I0E#7dM{ps?uaY8$ruWIzq6>;psOSSYHR&^da$MofbO7Q#%v_SnE-gMl`>btvWXEDXcb8-8D<T?TW2cOnVXR}6JFDtw29~V@<~ji%uzAR+IY1kMZ@UcL$(^p-wQ0CdOmkxj#hW29>5MJTmnOmv_yVs{7i;gpt)}gieh8xU~Z}GQklADOp|9H<V=YT4i_-+0PqTa_vl9x7P$=AGa+LO$}t|CYqR@LNjNBmE0JQAMjnUB$RsqeoT7^qUxkf9GACt8pR^Q6av)ETbspZhCn8Mf$n6|=h(Ii6+?$dQmrD%NVh+J3$qD#lRdX8e2vc|4;7H{tZ6j(bOnzY~STNCrl0z;%CXuR(C+?ziawE##qsgc;FQTfxETp(GIV+8Hycv=rI-IoebL1QlR32&30=mV-Szj7bE29=ige-b~ZA#*{npt=801iUZ=A{;wz@vJjr15P4Wn?pA-prm%C5beoB~rAy$>yijD~vd->(t79NWwKy(3T{U`wnF0f#lF>awM*`bV2k>>VZR!L$HW}fRq2jeD$EXx3c{w<iY|{KDT=BMgrwnk>U?gAh<+PB$()hGj?M56Oz0DUJ>%rJrkn<0+Zh8g%X?^%s{FJK|*ue43{Y;`+dzOW~+t<eWl2iC|{;dH)4A1MpBJ46%y((|Ly^hU0bbN_dEr#_EZ%}8=ndofa`ng*;<|qzXYGdaOh$hn2g9zFxwdAHj&Rt88MN^+8XNxXHoIV1N<2XL$CnSm|YG3Us#x-z}(dNA4nCNcAG7IFh_FR-u6d^)zH!F2xTyPWeR^i_%z=RpyOdKjMDXvnZI60l*eqcNYscG#eRSu5_gkZ*vc7{*<EO$XWWtt@RyajE4+iCzqyK@$zXG&0*N`t6rJLquc{?Q7uK5vWTUw)52mG9Wf#X5%R0rv4#f|YTk`5j!LNkPd8KpnN`9MPdBKJqgr9P+#rp<=cKc8c{F9;kwQMH}&!l438VYZ#DN1a}JA;OrQ}+OuR$o<Ga?RB&dtp0Vil2st-s^(N+IT16A#{b%KlFUf6xKx#Lac9&v8<En2WECy;1iYh3@*qqm1F*?+sLy7(=u9euU@(|-2KmhaBv$ua7M5-Ca$9jrs6y~Ad}3wNGZ&jLFdehb}%fjxtnoZ@4zayTv=w@&Tg@owW_ol@Uy4()Ot)#%pP2wH86fCUD|YU1N{}gj9EJ&{5%OM)l0@Tb^ZgubnR2f|K`=l!IVI@OD+Uhgt6r4G04?Gpgr{#d$CVP=kseJ?Kjswp!aER;bq^$qQ5!=9K)vx0JJABZ}!NuORlx!n2{uYo(1>H^f@{3KXkR{TmrOa=<#B=BjJLQq$6SX{>|@c5xs-0(MqS`wd|b;DWMufoB+${V4xz9s<{3H!-J`OMZp{)at$R*x{>sM?e0_Wy9>(ip7`f8nOzYKbrWl+iA+MhK+$$tlnF!vz1H;%9LOZ+OXOS_#j`_DpH{oPdM{-=^6KX1(F7M~Q$ivRHYlD<1I{0lkF|Mg`n^2Mq5XV7-x*&oe*X6dBP`Hi9k#Bkg$zVUZW4Cx3SuLY);D19bd@n!#0Q^9EO&QV&h3)B=L-ACK%JqeX;&3y2%ccB7&>8xYKE?2`O%pXITRS&=WgU^YMrtr44ix-KYyDP{fU@9lh+{2D6U^D4k>aYqT4#%;S=rG+c39#o?l%UOqMjL$;&Kx0n?SKo?{T3rxeozp0p&9Q7TwygeM)jEP@yxZdCcW3j=2McZ#S<k#F#}JZae_?xEGNTE&3?^-VRq&Z@5$UU&PMbU~rA_j5y=!~CG?k@s!O{s1qxlbgi}f60_z9sn&S7$*V@p|VvRk<W>#LRYBAhE78(*eL9N@d{LUV8jKTKtQJ%i>wF>2IZDT+=LOel|H>FM2X1>`OM$*TmoR<hRpET74HhC!fvwObEs}W4w;Rsn6AQ#Ib6D}p*E^WUz%Dz*L4`F`Hqw;L;VXZNz=SqaS9oZaqt`EFh}sJwP4rqTOQAF2Tug=H!T`jMm4SpSwH1BU+L6v>Ro9I{t91`I);E1GHBP6qMm^O0`s%3)v}&8d(eSYe1d>%3m}s17}*5G#kiRr{0@J}e85w(h`%U(*=(8WqyzP(5&&B?0Fd&lBuc?I6d6+L)O0ud*#=7i31y#65+66Gxt~phm<)-4Pg`QmKbS~@Kmd0TV9yFP6K{0O@2;MH0xkg22H4~r&q-eNkhUZo>iidAdkK;o*?~3O>bR$evsAcys4;WrlbRZpeS>kDD*s~|Y!$&hI$jbrTOsXxbnmt40jQtU72hE|RR-Zg)WEK-+_q-C|JW>YV)s9uhmAdDn6W~YR%DM5f?YzDVL23KV=E!$&K4N&sBjg3R@1vkPBTKGTA#PWhPe+NrE4k1(A+V58p~*a;DV-TtPmNhX5Z-Z+*L&^AdJ|w9QL4lA4&R~PMuCfb}63f{`sdi{tuTqSKV76QD``HC<QwF9!t*>`v3&Vc`xipO9K1D?U1|eBoh-9?Oo4>+~EJ2_64v2Cj=&%B6seNoR$f>b)<X^CF&ZH-(%sh*d+^IN^kq$12mL219(B<4Yvmn9bzM+7=}=C(71bIH-;nCQrA95ctatjjk6*)W^RQ35d-b;wkJ-@5Pcs|oDrBPPV_g$vEq4NoLf(A=7#SONB<BO;#{E7Sa&znJwuE&J~NP(DZ&TRd`}&Q)L*Kp38eUfRK6-%&A#-AkQ~3!R(mfKH%@>*>XhO%r<YWLqo)_IudsX6l=`Ia36FS0G+c=^F<(uS1G`+T$I#$yA`d8j`{IT|%Xynq%I*xgr0+J38{Ul7sa@3k4`<to5n{|w)&G8u2;_i_Xmu+BfFX~@>!!EZ*>v{1fXA}kL1=4Z?83Y%9vHO0N+K@E9FRp)vwTxF1sxS#nq?=8bGzVcCSwc@Hfxqj=z6LL7z6CbNM)<q+5#b2Wk`9HKX{a6FjTIJ_LJmzYW@jWD|^30VmSOI<*99fTrZ=o)4N@GwHsQO{2FE3v%CG`#GHymU@jG3Ye^HeM(Sd%b-~#YVH4cJTH=FSWcP)+=wagW0{`uc_LOjz^9QvlmeyX-SJ}KSwHJ=ima{9$fRq5uxtW0!TLjEGO~AO~oIU%F=Wx){mRi$i5cqN7y5fSz0G;K@WepJSjVE8gDO6j|(9@i~?aa`|-dwHNbQHpJ4nmSSld-fH$`?u^q$YiSco~VViApC$Nh<NwO60}@dUI~2;$ob$t=>FQcV3?^6;kb+6tXsjDpX^W>Ju7@k(@Ruu`R7;C%QBcYEj3O@z1=Hwe&+@gVTZhNz}*b6sar<=9Hf>FjkNgYMpGe&*+78IQ}*{9ol5R!zPU;0=Ev(?<ck@P>!HW3ce*VK*dqXcZzEZC1y2`gbxbyB&i)xssI`{&4{Ar;G_-3Mq|Q@C=M$3I-8Ev@&_m$$;Rbw7|pFVqgBVIH{@8^tzl#n<>l=vAkY+(6;&KHU@;j_*~~9735l@Z<zZ=5O0te=j{W*Sv^5-GK0f77^AO!m<q7#=3nt;*$U$-C$j5o{9z_L$Rwcj++uDO=*1(N6eAm@jBRgOrp$S;<etqs1<oSf>bOzqga)z5*wq8BhKc>y}&K$rhM=<L;Y78=W_Ye6H0($9nB-}SfpV&FoiEoHLeyI@H@t;G%beV$9%<UE}P6j9ZqEKlz*TwrCc5%B7tnf?t4qL?X*q_iO)BI?nhCx>WIjL>PU%Rjk_q9i_GGUz(V%g_II#cQhx^}+6$9!5*hw{Msq<ogS#qf7HHT=%U^GjB(-HEa^%J2hY&ia@%1hyfRi}(#7zA^q82zQM--Fb37Sh6wDHD*QWt)?<a5;(MZolJGM@BZvxnCn97^S(p;38@Tn%kgB8p?ra-n}-lyIvLU)&*s+jpoNMN@{SI2ej*SPI>7ezp%{6Rhz9t-oC|+*(O=l%VlTs-5h@LiLa*!Bf{)kgy((-0&R0q}uU+Ize%(_7Lj<e>8L>@-s9S(Mb^jT8Whr%$vWhHpwRToi{TG%D9O>6Z{0BrG`)u$lxM5VhpWqx7Q%L0@#T)x8jg&0AyY=s-yXdUDnMJ|zmn8v>VWK>NEsn(&(*`D#<e;pkOkg41-BcDi#+UHjbkWL6`gt0rg+Q0o`}0+i*FN9;{;@S;<wH|~@ZRBaEfXD}eGH6<l4EM~c3n)$Q>2CeuPzF1y9&zd5bQ3%`A=^ACIuVP!eV+}x6xhIxb4g)beRhCw^u4O&!?vSL|0RYUl?3n&Ua8;hzS{+ik~{u`{i)D2%vO?uHH>@HR=dE9|x&GOhJwkoTQquB`I9S3d0)+5T-bo8#Nn9NFS&-=zi6E6~%YD{h5Q!DWDkCPBwDJ^t>r#i0#1LKgMBVq8v<|aaCjrIoQFVw3KOF*OW|trm6GESlde|BC@-Py;L_LJBptnI;6kGaDJfOol-;>ct~SCT&98dG0Cc5-zVw$t8DPsM@TyV!n5xf4$J91e_yplgj5;J2w5=`s71VS3rLZG986m8Y6Wi(W`DbrBNsrb81zDZ1;09fle7}2^`StTJAkMpD|Axm+;29vs))_wW5ay56nTWzPg79$uNY$fM&9yZa&g%PDZ>O0TF?eADcusBlJ40+yxE+d!ENnX;*CkEgCSE~z{8t<t|Ohtkhz_cH}!tTMJ+RQ{J{|krlu%aTqmA41r{dpa-dwtTX?w>tMf<7-FsW<2Pe-kP1zuLC(U&aWL}JlYkMP}d&dqr#0WemJ)9=05&HQgGuZRQ^#OkTUAmQ&%xB<Sl*>NJM!Nd!I9{!fQ2v^hY${i`D?#w@(+t)pkio;Nvz>jg=aW7y{(dj!>sbDkZvB+etihUqKZ|S`h*z8IeTC~6w^v^CjDlOad<eFCQDrZAy^BannyL-M9kD<noUB_KbrMy8^35Td=-|ksj;Q3MC%dH3CIixi;|tYEK)zY2{s&Iu{j?>@GJ5p-j@q$ih4cj~qED?j)Y_;e6@_Py0%Zml=dgIAKR6@>FuC4(2jF87d?*YABZVBwEbtmRcjjfp=6BGE6aab1TE*T-5_dKn@Nz)W;#=E|Ck>mD%;GRqn1l6qJ1IMv*a?n!WdQg35RPRlUx69&s51<!3hYJo79!hR$~$dwhxDDSh63fg4{QHK<p}W^eEk3}gAM+l2kkhC2>z9)ITv^@j#9?k^Lmu^Q4-%WLniHM$0jAAVOZ`J3nW6*uiGO?(Bb^isgd;Gd0ConjVV0R4xb-06Q##7%u4jlA3UsTnN3;8>32;c$S-_ZIkn4bcqQkM2Es`6b!ddNhe>SviT31|DI~m(D7*(a#X|*l_ZQvgkc$oV7-);SD$^;_8NR|Zc72pZUF~~jesVGO*K%i2IK1F}UNg+??A}OfSV@31Q_zz7uih%7+@TjAl~G{OiUW$;x>o?Y*y;YsrLhHuT$hX@VBL|a1X||zlrgy$cq_~F?-P#j5F#i%AZr@gLjf5HnPYIkHC<J*P8$nHu~mQD!1>^?1UAUv7qTURwH0xe@mptuN=qw}55gOWJZkc<JTu)#$hI15T6BFEuy{n3WMyPP;g13HJEF-U3oMPX%z9u$5Rm0u=iV@Dv}-7{glpPxQHM2{gYMfkL!vE}xLelu<LK0G*wxS8sp4<F5O7dN084Mb;KJh$z{>4=C<0R@e%q#jf!b#C;@Qo`AXK=;0@+mZZKv@I!ni4lWw9U4X@ahXC)-0)o)wWkEb|nx(=55AB8?gW#k(T7=F-^M^@C9BRM2rmsT|{|>TvBC-{jssuSxBOYKtK@t4w43%t(K(B`DF<>Et(1k5p&ZX2|@SLdb(dbIT4lZQe*z)}&Kp5mrBZVEgWe5wMwQOs7s=K0N>9kS|4fP?_)e6)&pZh>IXe^b(Sm?-soBXIy3PLM4e+O5=?juuF~NzsAbEkZ8JseMR|Qf_pj_dL&(h)9W;en^gT0mgU)izY1yc(m&RtST_ZM#AcfrzAqUmU{jltUgn;BS6b^cs#9klk)8v8R{qVMchY1rr}glWz&3;cOcj9N)Ar}kbawZX9PF;q$U1*PA;J;I+iURKi5_)QEZh>cUTJSbIhCDoToLSR0f>JSMa(f#s3*Bl%gEjz29n^PTi!|5A#B7kd<Epst`#!}sA}OTPm^zMB1NOkexg)e>+#Cgn{;ETurUdRfC7favro;}@Uc^QXRc8L6uyO!h=J0|ftfw3BN$@9Jw3<)5n-YJ<nc6`he@g+c|0Xv+7ii&jnD`GG;KijG{U?{DD^|xDY&lK(t#|M0ews>MtUJg^i6P%<b%Xcs3U5Wln>xoHb65a2bvO#mk3Gbs##R=M^qaApp=mg$dJ#3zL<?l00GU*w*O2?bL>ZQ^nSSJ_BOjrmG_`jo}@>*c6aOIOrQe5YlEJWW(KP3&Tv*vO2_z(g=(k{1rex)3VSdOsA%|xq;l?&lDmDVDR;xRN<XB1@Exu*wa_<`TEk%xZA~Drzr55Y3~z<>f?gw)jj-n#^5p_0^jS29ITVYoG5Bs!C+;?j`tX{(wLG`tbPo|_PNyl141vWci0w53q!2V03s5#xR7Yr?kx>bPLzew}DN`kYWHH*KN-ig>#N|eZu8pn<ade9|Yt#ki|If-B6(i9YpBMlT9TQTjR8#1D9J)>1Atjux3l)p5LN+0%Xfi$F{b8Q)e2u0V<dn7?;l;~P1zXYzb=vvX{i@GG(lK!eY2N=kHiV5c6cK3GAOJ%;#VgT98gE${$AG;c(;#daRT3`8Gj4g#Cx}FOm|HC8h2pxL)U8gyw_Vu;tE3l_Ax3~QwsJVX!{fgPJmBo)8gLbKfcbn2^^O(s90blE;1kJ1|9N3%ZSOK5YUIjQcGZ&yWQb>P*CNtQH}VTppR;I%CbkC$wMf}{NTZU;zrnemB{%l7a3TvEFe0SSd<*Cbm|eAni;?eqt*lkWD;qY}g)IvZWI%waQeRY?cIh+LaDG#$^i#O3B(Z4O_=(@!P(=e|kx{{gM&x~K;GoehC<Uw0dw9gmLwmttye$E!HI#Vr!yjzSaTQo_f{i?8SB#a;VAR^}0DO=QR&z`H*rxc{auXLTvOO8Qrwn@wZP;$hh>bL=#Ol~dmAK-=4#w&^Psr)~zQZbkA5aMIME_A3TZr99GN>49%`yvKt;8cGFY@Uch-ttn2e$DgjPiAXE=A4{Q$dzTAdrf<Rj2tKnz3!)H32<AuJ%A(wjhzP=mpN&Dx~T%9IDjX%V@q9fz7(<0>5h3$)5z5NFWUDtx2S*@sLqA?+#(Hbm4QC8T{WWEg_MTr?hRA=wo>hEVBUrkeu@~7!8k-5LwnXU0YC7cdJvj4iy5G5r5v=5v3+-#I;pVY14!xy~%cK@qJcyV8o`jWM7{eboPGH(Z9^`ZluoIlCcNp6rX8=*$kok@P`U0i$Pe{48Vyrf|j^ci>GLkf;+4Qz6D4^jO;2&aS=knz-z3N{xhTDyP;n!WC;Y<3ia8T#{>wPI1YmAV2C#Ph`q1Q)hrGoY#W(n{cpt}z>>z4914nRmaT3L)3inhK&r)%11rgx3<DU{0nF;kg(sx7AXkY54zRy_A0@2zS7u;(j+#jl_8+8E$Icejybox6`E$u3&E<*RMq-k0l8uZA;Z)uslqdE-=pS|`kY=+J=li(MffdKFzn8C-kk!srAi?(myLC-_V7f0CVshUG3B8*^x3(_mMJGv4_shZH!9>e!IDMc;u%tGHO2`jF(W1~eeTGrM8B7t*x)0s=MFtbG)i;Cfn!pLD+!;F<6v09pfRhSV-E6+twRb^$B`rosDh{-oX~bGZoq6lH799AO7RuoUM8V&SW#D|`^-HLR+Lm=MEZzW`N-PaEP*2kVFf%hnUDeofvkpHuZp<Tp*bg>M4iKU_IPh^$BmX0uD3g>arIeD$otsoCG-P^bYSI9?0K5PUWt<-jP8CuEh4l{hAOhJ|jl@{g73EJ0WnIWHRZMUMbKc_R7dmvDXR$Mg4lZid#BsQK{LUvGqqmCJfN;IZ#i{tEP=}=xN74;-D+gtqZO8^n+$?Iot4PL~ir~nH=~O)Q0L^*aRV8jYDv{)aM0lu>GvynxCQ+_^8kYz@i|1{UsokiPSg|G&(3zyVKn=&F(8`TQL%wvp3F74fK@o(UjO5!$po~Sv1c5~a4TQu1fZ%PLoizoKsFlzG^8+)8GI&;yPLSpF5NlNx3Y5yK%5A@xF2#JNXKi9z?jV9A_V0`mY3n9+JAu`UF(*;B{~In5a4JO-e+Ut-!YJ-5QiutW{crlJW~z0|R`o85oK$hoDvTSqGnbh*SZtW`;wkFX;c)lJ=4?ziJ2#om*TFnjjJvt%ZgUjJ+T7KZcT?-#lbN-Z<6lU9chfB|Z`+)4CU3fe-~)k0L4t^b({)GM%5}C>tE|j6S39!S&RXUE>N2(5zoeGFS|~$1g5OUD#smKxxW3EqaNy;|4>Jy`*y8n7&h4(VQ`G(5PG?Q2P$;_$H#Y)#E+@TzrL}*wkrcf%*Oc$#O8>6hC`A_Kt}I*C$8HG{DcFiC2@XUC9FOH>oD8XRsm;$62E;v#TX|D#Euu6@l_N1A->t35A;OG-;XLk6V%@gdDaV_e?@h6)s`93+sohq4@i_lxTy#d9$nMMFWvhCXTPIaEecfVVsSQ~*@;<)r(S-vc8HVf&h;jhDaGZV^RCUM><X?+T9;i3rO>lW_Ha|=~1lM{8ui+GM-U$KILqOtVm;Pd$>z6h#;f<mna!l5fT-Gz8XTbta$*Y+tfSmOl4;ozWX)?W(hlQAiQVZV73l<gE27e+3gTc0RLouk#%Nocg1`T}R#U|gYTEvDtOTl?wCAe6C0h!6WFtu{z^q7HOHL@znG=(&nnn%GAkuMSQZ%qbLlUdK)MI->Ht{mT+Bc*X<;Z>(wvQ#{ASutzZFx69gfp`kSd8ulvG25oQdIO2Itkf4tzS|@KV=w?PP*6}L5sPHfFbl&t_yZyCk5WbJD@46aa~@9tv2BB$tKi0(Ec^wS{__QZgGU1CDXo<Dy8rkOZL9Y+m>S!=!hY@EnfjA!jsko-!F{r(DW(h3H)=SxoF>{PY<!g}9N0W*bN`@3jCXy-0vHeDidiJLhrZW_YfP2)Fd8&)aUqf%a~AlbEq^JT7LT?bV#mBEuF}{!suQ_V(7IObHNwU!?ND>H88As+8l}i<V+<4BDZ^vx(MnfRNSfB>?l9;pl|&r|Ewy|Qd}bSs{1FI8Lx#qiFoL-QnPAu#UiC8vFrf`V?SGxXml}oRC5F|xzX}1vswGfBPKWWM`32I{!G(BO7V%gjV2>S%q5HJ+vEToI1P<|@aH5l-Okt<qQ5-;eZ=Qz%?VuZFyyTx0HdV;^a8U~aX*T*T<B&Ay><N;k*M^7zbP`Z+A+RADKV_-fGwY_9E)zavIJ?$J;uaD_n-V$+a*^_?yDgtsix(il+CD#FjPrjsgTSeoP$RzLKxB71ctv%PgtS5%XKYq<_cRa$sZF&X%*0i=j%L7ZrIGnVL;4MZ3jGmK!Ol--)Yv}QCErzhJrA$V3HArj6F>%wq|Vv7Uo}ti_1K5WYp_1)Ci${6m~^#3z(W*Mx%3`k!NH(Wul5l@Pmm}3k*{kcVJAhoPKXtl&6NqW2BbM&-v|biC`k;ABd-WNKbv>ckNOsv-3b~U<qbRQ`^_t<mHZbJt~dakLzcXBEQ3Trbg<Nd#ef$B?qfh&$Q#(7DjxY-fP|(=>@jiGq;$R7dib)68QhMRK;!Barc>?K#8|d~vtRhWcvH@LEV(?34YHjFdCb*RNaiNqvWhLCD|8ncz)K(DFcl>G51_;J`dQxnfrCKz>=&nml*T2%)_ZMq)<L|X0;pU(+R-)Bvrw*zdk_Nt5iCeZsCz6}=i+fQwOIGDHc0YbK;g&00z?@Oaof<e_VyN|;Zk2l`dYTj)yW$Ql#XLVrJ*!e>>Pj;nm*gqkDOYZ40E?1Ir2!uW-$ZX8TYl|jfG9$MWvnfl^!{QGtGx3t~!SNzNBYJ54D5$@=}vZ@>wb9FEWOIjR^T{39{Xiv=q{6DfSFH!%x4CGX;-eE~`3TyGE*5=S0a|Jc4|?e7i3v$ec)W-N{L&eYRDN5Asa0svg?R9g;PJ44##Vh9RepgXe!7=NBLiG_Gh2ogB7Z74Bvo`3gd@@~P81?sf%*2qP&l3b6knd;y~d^VXBQ&LQ`X+?orepQ0gq^$_pVL`J*L1dSlb5OdPcEJa<nsRzFe<!Nze320>!1u`psRlqAcY)QmXShN9K1aB?_cZUPf$+t6SNhRi*Nr+-G5xJTO#@tl;U64queG@jGTLNA0)fg5s1{Vn8ZZ(;XXK*RGlDLl&U!GEpWR@Y~u^oa9w>rg2Cm8{s&T)~w+xuFc1WpXW=5nA9#c3aZO=;wYAOJ^f)k3oTNt<~Q1QeLd-Ub61W_cb+$$ZTehpKn8coH*W{&ilR1Hs9(XPeFKeI<JK3^x6jOs)gvh8}*T6fTJa!BKVrF@Gz6gvHAou;0#7df%8gYgl|?vCfY$1s&2Nj&lb-c{jNlzMH1=nh2;z34}5CZjh5O!hLsV!X0bVl*d9~R1U=ChVw+xG75x()&(lQ+_3Gr?^a?6wAqjvoP<7=Hj1FB9jMx-4{Zd27_r(2s0pOMGUT6q!^~Hn3qPdS9bqC6?W10cK&;jEK+1@fjS}JrY&4Nc>S?vZrpBg~xt?L=DH!)H81f;OAnnua9_eU*swV*G_zTYIE~6w-UedXT3RB^nVuks}mN@-yEPPcfqq;93UV45%ux;hgxYB7Vl@IY?r8fzSzz1}z!)0pz*=n%fJXuNR3a&7rY=0qV`q}?Z(~+KRvdM!B=488ot{#8f*@(IT9d2K~myKx!rkhX$y2-vDUpHBB@LGGPn$aqMY|To1DLOxyyd7PosHS8!s`cD1uCZv1u-?bxRz;6Z|IT)o@RpM{-Td4YdV)ajO#q1*^z9hrUOVt0b3{=aE1+*wNS!ok_3Uv76{P<7EvefxN5iZh_mf;R;yCzW>N-_KHncy|Z3PhFpE8?!{1g~1<bk_emv&l^{ljb;Dj$zf;fyBEHXos-JXe2Ia+x?ioiZ^Te#e7d_r^g7!1;)q%5XJ37QI~R<_xxpF-te>Px9tA&fIjHk(8sDa(>{6P6p3#JFVM~fM-p*jSeqPds-8^#4fw(5mK%Qvm6^ttTQU=!CDt&s}vT~EKhGLKzDNulLv4?iGl)dVL(AaJJ7)2%tvuhV^cY$qM#PPl^7XFvIH;Bt2l1!rP0E{1lO$)Ke06=!z;oslMRd!4alvpWN4#`o0GPz0v_v^nirBNlVe*D&vi{jQQTh1V8-0j(YEJT7(juw;ruw696Z-BJT6g8jBph`N52nIaLMsfKg`<F4vLao&t2j+Ivd~m{7Y(RcC8v*GZpj0(mlM!&F<KH>hprP%9smca~KD+U3eR}rqXGOKG|CvK?=TODJ=-Z_I4+#iYK|1VrWHDNP%}=-x7-GO<P(s4-iIyG6~pgd7-nCYfv1Oh^7K^i#ZE3xqxF(V&uOsMvWjomA)b-9A~gQjr!n9+@`S-a8xSKhG+}zjFa@QWgtHaf`5g$^Vg{-f8Xr0YX1&!)-mj3kt-?Zhu`G9H<%~b?#5<PUcNCAS$+b$5|VeP2;1tXNXhFYayrmIXxhsLV8PKjJ}gMbQA*D<E0&)En^4aW^v;Y|+;K}Q5z-r>E*2^%3{Yse(Ob@9N0jin_L=w|b`YaY)Kj2VH(Z5YO762^H~eTDDuU(*j(HF=0CULs8<!fdT<-<mPEvLhE_6sbQ%Kd0-oU90wlU3DpxrhbkBP_=kqL552pU4>W)d`vQ}KsO%&(`<04CbD5f7X&<Pzxja}UwNJ*06JmbtF5&r0pLr=qe4{~KuWj{<kQ4#b=Shn9lHj7$Oe<7?b$ph5quvnkK2KsSPXjfXJ3wRl$i8kcbf9i14J+G)YiE%ZqDW!Wvl0&ijZDXZA-E15n4Yxuww0~ZB?+>}hRMP&Vj)<4PO22sJ3HchZEByu^im5am_0^*TK76WTEjkpHzCdDA+tqDc=_S!~&n!nMhnQ5uuZRR)+_yaE7^-&Y;HzmQ^yQdv>1CQIS5@TNXrB&+!B8AMjOd?}b<OgAs@E{f;)gCKoo9_16+RFXU(A7|vzzL~PHU3GpM+T$Zvl{g{Q`VzG5-q11WVZ!F$R99m4X-kR+gnNB<X%ghO$skFMdEEmxg#0Ns^8{(kqaf{Gmp|6LXGP<eZX^dov%4iqYAis&O%qKN17B1#<>r?WHMwpry%&qj`k$N#4Ws<NTT{39Cj(}qn%;4R#emba|2wD7Iq<ABb~1ObIoMtB_sq>c$S5sg#f21PpQXf!NPQolAzs<^bw8v6}(MrqgP(5{$Pq{^tDsHF^q7d9-<c4$*>H;gw0#uIebv<@9+~Q>_SSI-6GZZ^nvo1Uy}_$8jKw$E_?-C{u<gd*Y5PVO633t-D6h^@%}Y1^+d`+r9}0|fg~Tc?+;aO2r6A+0v?5@0x3*$pg)nmFYrYGin0{-XN~)kg+;OD05yfQ8YOpGHZrYxdeC2+M76}{mxXKdNdIZ#{<HmBf6*MmrQYIBW1}A*nn@El>FUp)WCVo^=~I)fy~G^><%CRn>awN)<V|dH#|J8)kb*NKj+rc4bC78Bys#EZt;-yo)ef(Wh<YzH5~&E{=}Si^l}Zs)RPrUY7-IOAGLj0Y1(OwRIFf<_e4De&^Otw@p<uVrxpc!sA)`D-i=)ea(c02aI%sjb^HXI;#$(ttr2=%C+$NGoa*EINl`?#&^KQE2%0rG3jM~*EnR0!bmPb(yB8Xjs@@OcR$>1x<J9ezq)R2URBGqY8rnV$L6b)p**3fvjGad`FYE~t{DsFA)h3jh=kkgpyv(y75d&TDbOsGIflp@*`@$C2MM|mx0@_6=`#%=JT=`e6xm*|_H8-G|tw2>?;Uv|VAP}Z=Q`}E$0yL#u_dOhsmIDh9iA*|`E2-J*xCjXLHtT2bS<$aDDn11;x1_c~E!!JUO57_#mA0hc~NjM*TraW<1Kmq{LQml{8^`s$s4>AGj<uyl>>1Wbn*AE228W<hbt2WHyP&=>9s9;@2ygF)Uaw}*p3{Ua9VCxWWsdjvpo-J_o&o02nsIT|W5}4mARbH%s8ABln!A@pdUW)R|c7RO1PFqsv7Z|2=aynz2y1*x`{g2|x({~Eppt>wT0+Rflr6)I?H0(-9kx{J7XDkc|L&%EWIt#%as|H;kN$lF32zm`aw3%A)X`kQvV0gEW5Hbnks2;WkQ&f`!>J!L9>k3z-Rs=?yoATTDtx$M#jiHQH!~AzKf)YbZgAK@-JJrQv5JRD;!{dsqzDhuB#>X-L{aMWt6*5-hnf<6hgX+;4rL}7m0b%DD7RmrK2r<O>vfFdk9k$yFvbW10H7C!(sxI1lbi2Oa!~S&w8mmWnbs@Wjq)^hEc$bp+ZRg!`TIMk*)lyN^Yy~j{AXMO`t3#Phl26`%$$W<l;0li5l3*19v_;eo(%eGebR=QR=513V5}l>(q(H&1DMCmsPz8e5g06?{PbaWWj=i^p192na?>Cim5l@%wbs@m2p?dS8HHIPAC?>H6$CvA^s>WI^9vmhfRI{3nI(&A_Q5!X7B<A^!aPpUj(`$hDV~(KiDa>Q1pfg;6!rXA`unDKZ3?1A#7SSA>Q)w43=MDo!_B5TWAEEb`BaK&(?M8sF<ph%b|BRpJ9nZ%tKC(CAjuO!@z{NDbbfpDu>rP@~z;)pgIi8cC6B3!9Az=}f%MWGNjE>|o6@U&3dJU{zBb|f7RZ9$@EG=?l6)9CHco;uH*D@Mz;OC2CO4b?za>W%xdQ-8%4h_SPks5V?z0L5&H^F`-*rYWNHutB<um)z1GsA=UisCdl8y-ey<mF^icBcGC+us5?a7Y27pLvv@YiKW>@|xmD+GN5J(%mq2ZYTxr8O@BxmifcseIoEM>?J<*2?RH!K{V%p67FK*1S!2}&O8|T!*`Rrx$;LQZ7^R0>Pql_NvukQ)y<7S!!7ZZYJ;MG*qp0-(>7$P1sIGF2AtfNO4zC?JO_-NY|@yL@9Dg=vAhEt#O|W=^$3U0fHoNRu=>Y<=ON)EI@ooNAZ`NlY1_+W@=^qfb|q4=(kObHoD9{tN<+@xu<&ii|AD!(5wm-Q+fOa=M<o-Ys*Orz6RNdlo(H#`?li;{Z>!Z(hAivqwxZtMxU~h$7z*ikc{~Au+HObS3A=R$T!yM27^e@YOfHpQI@I$^$xI4^cuWPgfVrn*!U$~GQ`<2FswSJN52OV{jm~3O=prL%LO=Y&?13W;nIG9uoY7~Wg{$Cp;Wvk(xI?TyFIqsaxk26F&9susX7be`pPU5w6qV862|R`I!8+`S-CWyson6(jwvd(7-VWV`v!rBcP+LAbg1$D4|I|-ac_j~~g;oV}M+2zU%6KZ$;i6WhDFawqay2%ykmOXEEH(<`Q6rjx)8<XcJ^=q=G0kh`o-Xh<n*b)l1C`8{Xvh=G(09+d>-j4bqduNuVIR$a?NJ@6R&(k~b`iiisCBf#!PGMkwKzN!mkJ^N8{2y0w52$#Cm4SINx2REITK7ms-sAwH|wpIkx9uavd527@uJ$G+N3{+peWm+id-FWu^I^lqk|4Dqlq}1xbikHk0fT(rD0biU=U}Fw@|gS2yacxMTrbU99>fR4UB&%Uu_@|7iSB($>0t<F2tnWXO`SkbD0}5^uC5hqx&yy$%A=j*V>{g`7VLwA@eA{f^m0}1%fDS03|UA;B$u>6EvSfg7^+~nU#HP{AB}S%?3hi0iPP;=RB0YbLN&A+?zDkeG&DN{DHCLxFBIAA`x)4T5JOQow?KKlk@%qTXjJ;5IU;>NLNVM)vNN;pFHwDU{?JIR_Dt4@ig~mm|IJ1Wf$uG6Ow1~{>nX<mrXc-{EYgr2bj#F+L<bK-w1Td#iIx7^>8XBdghU6pDU7)SNZuO(WyxzzFJO?a8rQ6XeW{7h1er>fYRK9w7^L<N4>&D&79Z$Em|)rPqB8FO}bxh4L*ig)5j(&bS^p)=aPpF$PZtXK4h<sX361OEE`{yh2q}VNj2^M<nDl=<W%q`WSk?5WpgluxAB3(i;Lp@3)YZYMH*HC__2kuzj}C>3XXX!${Y)+*sS_+?RNTXT%3^2!G6wV`O&$@Fk$m0ERv+VG*4anOApt=%WD%`jI{VTYKZ9cl9jojC?I@|Wzm?D1cl|}+Vs^6i{s)6b2mDkuj!d0wq)cYq{tm`1?Y34Rau?DRc=bc>x?36L%65ZI?v<?(2tVLU2Hf*rvn4%6#N%?gI90tix-z$h!yDgeG~F~D_jegQevh%KYtNAMTM#nb1{9Pf4snnAO!FAfeR1Dh_u}-C_eo+TQg=3-7qkRBHTF!Y5_<g=Ax*!SXR$*JcY{yu)^|XRKKNoNee3f2q22N+^B%Ya6^q)eQqi8M%5JAEOllDy|YC2(0%VpRl<3h@<}lJ(~?%;o`iW*GgMrP^erF%3j*55cv>uiCn9}O|KMQy;Rc~V`NM-u??^1B<40j2z)>j==<M?JGiEdxqHyMXywkXM!eXvOwFM4#5>WPXC!!+6){{z|Xhf(79bj7uX6^8mz6sMzjksIn%lw>@`G1t`Yg%KC1O*ce%i}aWV%0nb3k{h|$qmc<Jrc}`lc@UlLDqRYj~|nAX+fh)c+2f-&APh@7;G`lXb##E{;ltI@doMf2?YE=MISsKN0bEQfL$JA9)y*|o6-7xaLA4);p^tW-c)rq44gbq3&Vqvkcs^_4XcMKgC^9zk54+KXHg+oLBb*b<cd>lU6UvJJsbjX{N7>cZ^Dx8(`3(r1F5wEFrXS-UjEfWK{piyBOJPvQfK;{%j)hq;x0aFD#=Iq)O-BA`wHr+x040CqGa;ZllWqb=5i^E^9vgM(s679DE*aZk|$Oq%YFZP!zce;4?TZ4)z&RKMw3`8VB2lH6C>shRw=_}Qa20hyx4MF#EYc}c6@|3<x~`s$Esy$3mGd#Y36%;C5kE1yy4g>A0N?jyxn8)I5B|&VTsoBzc~ts5WH<OXSU=RYml)77OOy(yYMTusqy>J#(WC-oPS_w(<pi?5>a;c(G`mxEyi-OyCrt}_wt5xxg5y|g1!)GsIwSa(2CV}u5Zd(4Be$55jBzz(~W)(rxb{lfc{stsiVzScFAo9<?YvW$rsRD5%e-(UzX}F1J1<}`!n){dwG|gR;u0wJ1ibY+x|D5Wfz!qgoLBnVJhqJDd3r520Zn+wH#_H``hccJL(J{fv<qP(1*$Vph0c{<EknO(%oM0VwN%aAV*r|gQk9P2%okTdPr`U{lqF^;Ix5mm6y|<>GBc+B1dy(O=HXl9g%XfT=?YUQO$Zj6Xl#vTNY20gby+v_31yhr&DQC){YY54pm{xepR*$^1B{j&GPu6X<{=3lkZBg+7cYe2AsKig&n0pCYXC5qt|B+h}o-lz6BG|?jtIx)O5c65mB6xB(e#2@be`hX!fut2nUIs8b!l0Y=(lIb?nr6oTGMrmz2LIoM~C$bLALy_wdfBDS6*jpTD8&JbI<*F;x#!MwuZ_T=vUR8YEvLKad8uZ8)rxr6i%5X2!@`il-bv0+$2kT}|Lf+?^Rk74U_?;~dv(+!Q>)gWcAH3*SX{xGY7A{nAXX*vcU+(MZiVteqsrB1*U{A0~+N{YcKAWID&LiiaE4TMIho1qA^_E2-C3x|wj6W`s*u4c9o%#_|XparadL<NCZ%X!@yhSPmH17u17j-9L3Vy>|804xy-&?$f<R0^4U<?RoygUM80Bk}b;Bq4Q%hI!0gf`tCrWvV(Z4?=qpXvw-M2%<1I9lhRQQ$cx$IBF&p^2=18+Ydf2YdGAYsS#4;UzP`EPMW7S&bds@rs+NJIvAJhd5){T}^)O_2$6mbWrQ8$@Ucs&v8|%SMcldV$k(5yEoRlm(`)RA>bkoSj$n%C}4oVwibD%c{9QXs;%Rx&%AV+GG1HniLKnOqx0_1q$`MGc^8_L!Ov+nxp_y1F0^K_nGHFUgfBSb(LZc|cHlI*`k654l390<Tl06eV(mjrkO5A~e7b=HudY*{p1QI)vB6u30#K<-%QT8Wy$vX2pW{ghJP)y#gy;Gy9;&oyoBZ6DEOSgCvxnm}<np-3bu5!E7umKn)dTi5zJWYy&>b+K#y$rN>O&1fR!qU);2Z00I5C^)ols0<vrhp4#W8e^bhu@+|U)}JV$NOIy|iCz*w7EnR4#f;Wcx1#ssD#ppiLqq`MV4h0!2OCCh+uKa*ywqUm;G@YCo{cH)N0YRZJIE7hB`ZP3nj2Fc+v|v9#Kt*??*zwMj=8%nD4p_@N1F_c<GL~wHv8PZBCm^25gWH(+Q`_>4SgalRwOp{l$lKKDa>THO)UFNbTxfh^Ymj(Z8&{*>;^fmtHYZ5#?fcmRDv<ZiA$3#9oE|toAI4}pWA)OqiROj_?d<^mj{}V@m*%UhA2p$+c(DA=X1pEw)G@UZB$HWua~I1_c_)Lo6Cb&Cg;L-2kPkCIDI&d0z_5Ll8^+%VM8-F!`}x8&jW)p*1FKZ1EQdqP=|q@i3)r$7ze^gNK`<VkztVxaDZ%PvR@U2Y&pXLggsO)=UD&|9|?>>Sb`Ik;^OY1IWBXmBRjMpL3H3AP?R!Mv^0Ei>iNGo&B?5A3e6B<fXaI<mIf>wBmv4`Zi$X;C6$ylMaArx5x{it`%~MVpFrkQ-3wVhRI?{qRDptvGGu@ts0Nya3XmZK1Od{(13LS4P4?ek4+W9Y`57{BgW6W}GqB}cL{<}8440vRw#_oavEqwjyjuMdopy=HX}L#dSE}V>yO!ttHdN)>71>vP{!_ocRxV_yxNuj?#nEu)if~>XUd^r-Iv9>mbvBy2tdFmu3BUG@w+1mpPz;G7!g41fWGcmQiQy2#RVtN=+Q(u%%FFB7bsN>tmur)8RCB#I9nLq5u)tvjj0q4F0pbDS0E5Mbh*B338x3QPQahK11`Q6<qBqWBL<R?RDsqEGGnxx`=RAzVvau#S5#)H(g@YUs#*wShc`jH!7ZdA9aAa^Oj0Hdt1`G_K4p+h9;#2|<6b}v?RECS}-hklX0AzvDKsQn-3oKlg0tX-&87iG2rGN$$_i2$Jaj8HYppA`FY}+%{VTs7JJsKj{(Q&b8xbSAkE+*jUaJgU&X;><fk$^)hI%7WP<NE(TE^6aUWV!$BS|ihB&)*dPGa1A5hR(^hVdLr}^Ec+p_s#mP|Cw&8ChER7TkmX$*<AlwYD?}{WX!&?ZjJw)jQLVIU3a<L@26{H>y5eQYC6N*Zq597IaU7?z3G4BPxbaje_htw*#3GdW`4F}GH<MzJF`8fW;RqrMg8^GWxB7A*_oLC-ZncKdn-0GX4>tQsefLwe9dP@-R7<JeyVGyw&SAqwzmD6p8cALi21mm*{Pk+xSe$w0~j4BH1LQXo4?x35g(@>l-GBWxo0Ev*nrOi0YMOzr7Tn~<FZi+?tjMl%gEL<9vDzGG8qfFOu#TrE|LHqP?OrU65OT_L61`#5f;Ee%7{$MR^u#{A!0Eh7fPTAzZ#(hFfIukaDYGo0!cJQl(m3@N8~t7C=+JZxN-|92>F~!+tvL>!>FB{n$n`BQCn)}d&j9*+utXJ$HDP1qr(yLXBWfnY|B~ONlI;tnZwqJOFa`gJcqBTH<U6}v+PzZk(y*D>rpMq9WgKCHfK^QCDn7a+|`ynbyb(!_G*4(!LUSiITiA{n5Qv3#$WZ7*2`xRVs6boH3f6|=gjceB0A$oVH(Fq%`}TG9SFA5fYHF-?(4s;()ImJgY3B9uFIH3D{*%H<>wX4UgmA~e`zKCcu|bLjgy;WUU*YHjHjowm%iKIuSYWIxtXap!od2%Oa>lr6>>|cL(`}|u2e*fXqS(9$G|Q6D)-_#Co`|>I*Gv#%YFL}s_}7AaDMpqvRjue=fb9$)U_OxY1Cs!T@)P5^^3xykPU=`&@=H=r~rZ9_8BVY_DFw`C5z3?2Pt3NMG43PfhtW$CBloR>#;;=8bgVUQ0x#L#yrOUW){R&tyG?WSrt#!KB{uq1on&->i7AxfuML$08s$40P-M#2}JVX;VQfts@O$}4H31sZ8dWE+{{f1u0}dZN@}NLD(iPfxqD&ql;4TAo~QGPiw_byB8AM1r_a5Tmd1nk4~LP*xrjiiGQx5UN`~&@fk=TB6bLYYARuVcQ=7i~Iof?nvv+6x5@nh;V$w&=C!Y~Elvpc8JMxHIvuLBA?1Z^NP%u{sp6FmH0eSd0|JIO-WT=*sB+|!*ljx^ombdrKQQlOqj$cO83m3o1coLHmr@R<*sb=Q!9y8~Oi&vEp1Uxj2P}wj-Io5HjzE+>DWn=ESlY1lEg`}T;rmo%RWlgceG^>}r6dOuRU$s%v+G(MivRA0C#GJb+Df66mveQL5uN0?EqaxdAla59rDz__e<*F!Bz|@xZLJH80G|Gua+;;KiqSFW{WtI^V&ZQ9-PV7zT)nJ@rU%eEfIwD^0s8{+nvE(NlsiZk@h`vQEO_4NV-QTiNnorK6CTTSFB<haZq)Tx|;r1)F_8vu2Mt|v}xawRuk!wu3KlK-#X1%7l7tNb5@BJ#zXHMs$7yr@L+3@+)|Ltt&zc|aWMaHK!%<Nz2Y&eaE>rS<oG|3f%)S<z0QJTlkLI`C@SSFgp#Y1_czAw~T9Q3zImfP}n^LOXW{R5K%1eA$`2|)q`4x-7VfrADOCJrV94;nN$z~I2dfCmTw0*NLN5FD5qL<3l`KvFOfK-3@-zypE<4hrA^G5`e#8bBfh5FiUcK=7bJw7?V{V9-E;$%G)1L<vA953T_YQ1GCj!GZ-+0uv;`WG$E=0C<QX2pm8n$mD^71KW7reSP!)?B28N?K*FRVXeKo9dlFKx3zL>E{K1q{)_jG{L9`Op;)(aeiqTm2g05WX;>)#VUEann&|HDsjMw(lFWY4q7rRp=)B@Or|SAs$(bPobnK_bcp1*oLPoy&UGFY^GH=eV6ET|>afv*e5XV|x@13YOeW5u9QEDlyPtVqL-w=`X`@22p_==Ww=Cse*$Qlg9%@7xny(co~n~+QCzl~g)NNrJS{8jDRXLHD5&N}fCc$bV!={J?@z1p4on+oH-7Oy>W=RJC+wyLX?4C7G!x$|ontBx9}zZ?(q@|3!87*Ilr0LI;gYKy_Xd7{(dT(<jxG{<!2N44nBTI*-xA*iSvgQJeC2q+)6QXa{N`bE6<d+)97+7$DVu1(vvs^vDJZUjj50R2?kXljkG_i+c~G-qSEGGU6QXZXI(%`VV})ay`(1P#8XIul>h*D)~}YvP{sJyK|X9bTmHP>>{*NDxn(`}Vf|c5RjhyV0VY%j$lq^t;BsU%E$4%E_WqZZ<aabB6tRi~~HtIKTws01z+^fB@qF87N~X>bT0ec-_CJiH~Xw@W;MUs0}|FAt*2^qkziejjNJWykwHbsV9<et)<43U2aA7^<}n_>{bA#(R83kJ&r$$$Ra87b-%j0|1<HikwTs89&+}juhI+|T<i&ZFE(9E)6k+Com0!%yG}nbIrXv~S^#Hf8bt>;TQ_XAL*+LAf;x1B+Q>SH3~kjA6wMiNiR`3Ge(=ub>G|5sn75Bi3s4eRumA#4uwX%h1r9KnL`ZPp!GlzQ1QP@@00#w-Ja7;-fIy-N83X63G9geTp4X4Ol2w2p0f@wNYLmtfrqj-Jb4}6vspfU>^US%A*_+FyeMb47`Pu6dUz#@^o5Sv(|E(owg^PDlLv3<8+Pv6Aq+$_)fVzi|Vn652@H#iNUJl<g;(6cR?x$i<i^eQbFd^#}A<Fx&5k-o)pH+*d0{Pyys$F8vX_V;HaXQ#6EKZ}@bTk^(5e?V#k!Bs#=!i@^g!Q)E{+Pp%5!%$oAnlkUwl*cw>8IYt9sMPuUiV|W=Jfh|E4dys+tYLGrpoB=(c=0hqgZRxPT1K1Qh-SWN#NnyVQYU_KggPwr>T8rmj?Ow^)tUkxR&4jHFW2uKJ)8cZ05ylHKlC5QSx_3$dc&=r(z-)r+1<x(^STqtj&Vaz<p=4`hI_GJe-$M(tK%@$a2jETa6}(q;oA!8||d6t+hq%usN8+iKJ^==4kEzCF`<z^7`~+N<F3i(u{a`Irw1cx_V~fK5Le~&?AZD=xP);4HysRf|I$OR-!FWA9qJ5p65c9;tP=r7Y?HuN7zv9M<A@D@BY|}p4yb9=A-@*Q&utHg8|byO;T%12cNq&ndcw!yp5-hMzbez^>H+EQ4TY7GD01)op_B$<6<JBv3#K-zB3yaEu+-#3;FEv^?ofk7-nqgVXGV??wMk;*6na6Fp!R&-O@|yjd?HAlBH_g`hxR7M>pAKH$_$b)*gI#S1IqOgApY(C^EidYqrl4pHyU-uicI+G9EKmWqjRM>P{^q?NxOx53{jlG#y7VBBsA$2|Qi=@K0RoZf+6@gU*3~Lfvf~iw@@4C+1<?xrW-zxfpTO;%(y&I-lEIIR198m|-6M`E|3iOk3_BV=B&E%TdsyB9DZWcqTe5#}TpdPy-Lt@=|7%h~O-lxBTT_kDTldN7||R&-u2m{r+tM7Yewj2!wGN5QowoPzNv%Jm;MBXd)~OO=@H#!s5V5kOh>uka1O5;;J*n%6T%2il&G}7A!cF`nGzbzkS5nz;BQ-C;=7JI@g{DLKz83bU3!#e}`K)_Qz_2+5WmK5>bI(6QU!jO@2Z}NwWg)Qd#cwKw<K5xwyyUp(2%v=7WI=93)s2hY1@FngBgRg@N&8nhFue!i1_2Jr(XDIT3WyMV4#L!Uci4$kI5?tI*VVJT5?tU3k#KbKxu~$yun|a2bpPRWMM=JQaxu1nBXAi0}|GVb>)955)n31Q1!RP`eZs4TTFwDGdz`jS7YehR9W@a7f{aKolZWN8}<a6&KND(?A0gAjK6<T|Mdo<ia(~Ndm-(!Ge;pDisxwVtW;ljSLA1rx=rf5yv^`@tAl_NN7Tk#6-nKqS5kHIGfqiACCuO5TQ}*Q38S{pbPA`8>q%mhLvza8BavDHp!hNO$b9FQDQlf##$#%Koby;4hu*@d8$%51yQG<M+AZ#iN^`mfCUG_3BW<>9#`RT5EPKQ3IwX~xWm&&sdKqVI2Iii9UMm~6`43H6$(gG!D2$911BUP$RaQUoQA_l1=7%QDx%{amkJe&gyw`gKpj>Fg-WD>1qTGkP}?|Ja%!@CxW~p`lCl%CCE3cUJL#{ZN=?-m`^<<W_}r@*a<-Pr>gb$_QkQwBqcT?CTzgT(h@#qj*=!|Da4@TnOFTatL)Dz}|0s$iJ$_T~bp3v{790!dtD(aQ8V#A<da>t{dvQ4?K6WY1Tu#bbrRPbPx*aEhYCg5?{!#a*OetP0vXd$hX}A+)f`cpy95k`fAN};(QN)oXaW{(imnGG`djIfw_;oYRXB^(NpgOLt-O(yKOJMNc%%XNtlsVLx+3jBKBj&F}N%9FB>&gff!F(_$-rxJNJQos=i;0Wh^*k;PM}(t-KXPns=#%R!V?VQe|J?jXM$bjebxy}dOoo}jnY+Djzfp5{k(C*_|6b|ds>@C&)CtT9nc&<_31ny8iO?1j0ZZd(z@QBHu?{Z*X)5~5gRtb6e3GW^2v-*-f<efEBp?ar7Y#-!s)&Dao+B^Tzj&E3Gk>nbw5`{P2j}{Q?BZz}!H^kZPbC4801<&{bWv4G*TzKk<iwn~F|#h)ZyD`sNZW?$tfZ?E6Pk;kkP|9dOA=Ca*P}Z5Qz2-hB`S+mad2hB?9%`_A>nLjJQ_M04ILJ16H?>|bWyR0G#Z=^4u_-Ra3U49aokMulWV&^3b~i#hmX0F#r$m9i!0G@UIv_~i+G7FStZ;M$Y>I=H2J8pD0BYX79Y!$t?c(#{)C=QPcIrX@?_?R0$gG*Zuywkc5NoZW2I<%um1HsX3?@v#ebA5)WO+c%o~R}jpZ4^z)%=z5}nuPsJq(nnK)wQ$EMtNH=Xv^&Z-9EFdj(4QihqkgJ2Y8YTH~|V~rF&WizL6X`<6oKSFHLVy^>;Gem(0w$R+XPKB6jlK&J{6=6^Z#bXmfy}!3h{d?|w*JGwCBDc8^S)tQDgxG42<^O&*`XXa(A%jRvAaXZ}HBG+Xrx}Ej{&w1(5}&lztyf~CWy|M(uqm^Hm*-V?;VK5J1*k+-3U#e30000w!$1HS7?X*_@pv>G5fnjgAJl;fl?zbBqfjLp8RAh08fu6lKr#RT0000008Qv<edJb~6q%cQ7+HCl9}HCXmfg>VHz|RLvYYFGdLJ#=S2Pf^^8iTQX^Z4m#dt-sC*kceFW0k_i}ygV{ETIy7wB~`!o2=!<2>K?t5lF*U*L9qz2#3QWchn4%)Iy^gTq^4I^uzis$=j1-VpqrI-&KR01k{Gwd^ks<CiHc4DXLcE1BTQA2LrtXj|Dnpe4A8;23<seDaX_Hx4aaXBGZr_T7$)#g~!nkwR$CO$Ii_tMh^S^k@S2IA)#Rt_}9OgA{Z3bwdeRAy2aS+UFer(<vUgM&*IdY|yTx!D0G!1kk$>zSqG3qw<-5YEpSS1r|gv4(L;KW+dFw)Dw+h9fxL6)$YORqnZLfWi9&^Ff^8+JEcE4e*<EBtEO@_g_wyJD?*rhtZdWAKcA3e#q$F=%eDuK1C^cHO3I#WCm3NddZV&sl~H3pW*7T#ReDVfuO}HhG4?4WR$@zVZg*;%rIM$|5PuiOi7(H)L#ySfm9X>G(>^Z_=wvO!Q8hPcjdFkV-(#$^UI#8Z+eRNjLc6O7kUr67bB{v|2IyzK=-e&3n1)P4z0Gj1SVg5UbD%AGnPV6X`$$7!dR?4SAX$)k0=q<O!Y^>YfGV_j=T}cg129Jxmo7jE_(zeP<kbTxw_S3XieJ@4wBE(5eXcN;_K98U;zp1f9-IOZ{QzeX{yPWR&So&Qy41?8Td!TmnkEP53)Cs_$B!e=F%mR|j_uI%o@?M#Y<rG3`WV5YV6`2b{3r+)Jo586^2<fV9lo77p3cvlyf6MzIOGYuVj^(Db4p1pp}6FGChR}#`o?nMFoh{O*H==#XW@DK1;$*R-U49~CF{LyLqKX&&_T#=iEfyuRipQ@ndR&57*(v+e_+O4@y=*ri0~_FSWSy)*^y%h=TO<~%m70Pm8QRi2~C#&CIh}{(7ymD8<iSFrZt0d-x14!5){w+^l}`jI98>gA+!Y&&(9bb$(@+G9J>?UxQCB3rFhrc`Dc1NvyUMbiI*G=ix9IP7ARK-%$r$b@k<FM?)uAcU39kO&2+d?k{haQ&+ECv^}#pVmE6%}RK=po4g)Im<(Qq}J{9%^t*9_t;uqud-SDy7_d!Kvee}e$7;lR0GJ$2ulA7+ordOBj&z2>Q@Agn{fC%zK3YpT7lsaUho<yNb>4^2~%~B5Zgw3U}#TF!@G)+)Ce@FU^$c;`BiE`g}5n;J&%+Zeb{T!D7om!G@8bugY5;WK-&=}DiIk_)b!Jd!<4_#<>JZd$@)21E<kuY+1RBw7FfKcm_2#98}dTy(P`AD3>q_#cybM__mEltwgf@Q@RP_f}SMl?5$)lQT&hbm)|Eh4)%AX@9{k9n{->#OPJ#P+?S_HCd`LB~;4c^U>Xe2QVk7<|E|wZ6>YG%r9R+orOD?}u(O#ak4UDC!0@8<}#|I&7jgZHhw-x|X1rMvk=4nudrX)Wbt!p_o|MeVLY$1)SEszJ@19by5}Uifr^l!(C|>;r`J<c_{NIq?g{yN05YrqL|Fyh|?$vT}e@Vx)deEDeAQ{%%=@!nIVJ}fd7447|VX66eS?_80xqODAPZnU6T|d&pFso^&^tYYVI7~o|{pDJvtj*jkIsWxzif8<kp&4!_o8<p=caDoHl=%Y5X`nx>|I;|Lm`t^^HUP>df~A3!mk+GEeh{p$0)*(?3C5Eh-_qfGIjAG$vPH;muwrekSTi9k-|47zmn<uS%2tNM!44Iobqxs-dVC!);iDg8p7<h9X$~#N#9vDHf4vWymNl5FF|#-$h#(z7o+#*pZRwEQ}>Z?{JW6l}UFTuXgP`7|k;{I9+eKgXOaru3^%dMC`7lu`K;X4ONZ(UIxGrKW2o8Q-~A9=b(FN<(wlI!I64XhNy{?9rwR6d!&Ag<^}t2R3AIKaFwVeX3*Slf{*Zr3z<<ROMvva`<2Ien!EUS5uhmzKXX3g^7Sp<ph0)?fyX#IbBN0v?v#+^qy;-&Lx9M6E=L5&*e*aPkZhh?|E$g+2R`1j%2q&e++xKmZfPcX2~}I?FI%jpXx5cINqhfVT)+f-j|qORf=9vr;0!CkkT@J&7l7R~x3B%z6MHrLDRTxh<Tj&C;*uTI5S!$OGW&S8XF@3=Gu|sUU!zL(o(pk{uJ^Obx<7*BlaoFZN`-5k-n!lulTB{8lU|2)W2#;S-HR&^Tr=YTx7q+)H}nd4O3(+c3L-T(+WR%%$g6=A43-Cq4Ik60@Rm4@0la>I7h_H*DQLOQ?cF73AHo(KKF1gy;!s3DKTm<Ba%y%f%~SE$0@Tx6ee9aIZ(lE6uP+sN-g2qB^S!5Cc-u3sY-1UlGatSRi2EdiqaaajcOPT;YzRttZ<%VSlEG<zHc}wLw8_z6@{5xH6&v1ca{s?xA2yH6qf+CX2O?kI*2Pok8p~Uk5>Ixc<&6nSe67*@>wvscU;3RY+pAfQgb}{cC<4n7-bO*DL}4P<qulBNrYlq1r=pQ%Ma_QQ=QYzOjCIVCypnTELn5x}*KIttOl682w>09V&~GHbPM^9vaCIG8HNMaP|0VsY_+b0~=+wFT5W83Wq4#=X=__k?dX___q<fsq)}Z}qV48Jq%kTk1tY-q9Q*UL@Y?<FIPdOQ;Kr(Dx2~N_1_nn#}mC&T*g)Y#<lpTiIc3KJ$Ua>QE!H>aC_mN(+Z^n$K2%~EarqrQ{Y<J?_Dq%wdS<-CL3221*U`nskDcdN!A-7-L5V1pTXcY0y;0yw5i}^~=VWZ&(wv-@nv5>yQsGL?fO!;*ltw^V}^bjMV=lAl<pucU<#MsTld{5uuNl$7MMnS&v60!k8l3CKAVS+rlkoMx=BqV4+NfttRjK&;G6qAtniDNEF$IAOusa3i1ghPboDY=@JVQYmf{9-GVs+?qPg^eTTC1D{?do}BzGB5txqKIjB<c6+=3??FJS>q~8^58%`UiIlFyiMewKdYxs_cmgls`|jkw&X?(X(L;oXvxQDwA-HaAEjAu$VmRI$>L%#h-G45Sl#*!JdjmO5y1WzoN0S#J6QezGBUg)1OSj8&%jE+a_F#UVF`Z?CZ}n0z=RAziHskpE*~JoC>>+2H}iNjOQ0_SGyvwNKZA%uB!QbZ>G4co{=ntVs-l%BzG{DMEewQ+Nn{in73kPrl}{pE#A@8va#cBu27Q_cmiuyF{X^e12w$Er$FSrxOFu6MGIx0l3{OK!T|stMgDTfin}EDeGXjWRV6EHo>fYydY`cMyj)9vW2OhI|+<-?{(%s>i<ukWft&}z3GpBgfAzu-TGw+c#X*Ki+pR+VIX+Ff=P&$dJ7Oh!e$=mj6agpj_@j}zw`-||4>m?~B?W>x&Q-wPK7{2%p9q@S%o*E3Ni~d4D#ql@1g8H5hAWfzIvG1<2t++lhU)xB>Lpju<z*%iNaHe1j@GTQA!uhe+&4aGj8Vq{IU=W3t@IYxGyzKp@XY_v1pcj088aZO7dPyBjr@@b;ePvA~e*dC1eR7L;Zt8obb4J8tf$IjctEFXjUwltou*rZC+KyU;<3-NHTwjRGsq>_3{z(}W$ekO3^LSD!GT104kr779bm?||rKUi==xVrAkzqA8;LkJC01wU`Fi%J@Px~|EQ~>Kmt!Pd`QMwB2z^}x`6<rCquv9Ykt#J_YZ-2M&8%OUp+LLDBOInOH07KO%UFy-yFOS;16F<QWbTZ?zfQdiUaOwt!V0#u2dxAryKfQ)ap=tmXd1AYQWFwq}I|g#GYtEhlWhD-n$%1Vb`xXxnTz)zg__Wd<O?XkAyqC1S&d60Y<OztbcF?)xdP0I{%=#$N!4*&bOMTBL4VbDg8uRJLH&8+=*wpOaxI$CIpv1J9!e`>1c}6!tEZbbW^(?M&z?=X=_C?Y1TzW2(ax$PSFP&cH|CQBWrvlxl@suEoT%b}cI0uO=1(yvb8EX(tXfA>!L7}=-a!43DE9yl<Aw;h*I}&*0bTXVm-=&lF*2b8Ji-wzk1T9FlbS<RPdx7qYO?R0Uptl@Qu;%&iveTQiTbo-<BtnO&#nNIp<!>(i+E`z<!8*fXQTf`)5@W$_S7?<3Uq&iu73i^Yn6#>U$3DqcV3A0c<)AYI5xd1Q#y)Ld=1cknm>NAEKMYZ>9g!sxbo$?$AIB0`Kz5#w1%@6gZXik*t=%V*A7n%7qD|7-buP@~b_nOEK*UKvQNaq!rnwc3iCKp%Sm25gjZ3^)BXX4rO2j>hs;`t_(Y)U>aahV%$TCOPOoaZzHE2r>R0y4_AWW@tbF8DgQv|f8Hl-?ZhXt<0frJD#YT!0k<g?VwRX<y~vjCeKJb>V0czjgL>18WCo`oiT%#pUea&rh$XCtb5LC^h76`D2)*T*Nc^6REWg2c6dWxY{zFO2Kl1B>6vV|Vak?6}G=DXAqvx0-m&jEliNU6L@OZ?UFZCcFZem>Dp~M7%OpG)~=YiJ<IfISsqB(^(fzFXy2l(2FsccM*eBtk}vxrEzkClf+B!D&e7+EcK50XHks-GD#w80ft$#U#%m@kh*~bqAtwo1!a!7L&adcf2F~3v|KeJRt9n6GARkeaVlkS`p3RQn+QF@7;Ouz`zb=g3y!!PtROJN2+B%7i>hyg@I@l82KNB>XB9F_ih|K$#fqKFIae-HT}M0`S+BO;r!1KCIVnb)1=AqBVF=oi4Ul^T@bgoWNW_`+ZjSqvd@N81IP;nqVVA3t2F+B>LFORDhq&NJ!!L)>s;*L2ZH;Z`gSlJqs_h&2aIML=3Ozve8Rrvo$L8p;&J9{nrWoN@MZKtqlXr9V2Ca;DTB_w{sx(&;8Z(Mje+x!EM&NksP^bgHMy3I@GKoTy=4I{c8lW)l8O3fX#T!z6Ku;E#aMR-aUkazWWyoe>*M!o%ECNkR)ekvTtP!;f)a$so2BLkeyxi>Debw*R?qavu+C<2`&x{#1m1ahfAkpP}s&rUSS7}vwsuIw|?~(Kz{YlopygbJ$+hwyO`W7}_P#%yyjHRg5sE~EeLY-<sE=e|?$EBOmVoispeBPP~6h0u4fL!zN<QHAbNuSDmAQ>m9jj&CcxZcLIX5LrZk@;Yj6lVDGy=VPb$Mcy_X<))9@WY8S3<GTd&X8YhP*tx>rlS3#B@8wo+uihN$>#;K4yWxEo_b9&%kXSpw1FecNzA-%Zvz&;<<_3EO1~90^mYej$fGdAYXJGDV~+a=NTorUPBZfLQp_G<MY%irc_hY2{jt33)@<}L*KCKwBc#dRVCDx0_ekRr35hLpYb9t5&+$t);p=B?GAE5YDfdkKCAk)UByCAD>=F}T$%HHhEc}Wp4`FIPwzKC(+SA%<dqa?Tfx8-UbY}{<fIek_o5qBjKs8fZ0B~k&a+Q^989lW{tq(zMSw~fgjKYh})>F<7zw#_f)#H!O*k|_Fu6M#Hqw1%ITTS$O8+F#4#U7nQ0bweECzE~9{Mk9U;b<~>kD1DrzM)+=iF{+NYGZO{!ypRN-GaIK`1F<o$ug2RBOx_XE!`!q7^NS#P@02h15F(}FOfv8nWil`QDfepF6p0uCsmX@iv~564G_*`V2bX8?dFm`6ei=J>eNpC)f!uCWv7+s4;Si9MFmrUQwqDFfim+oii!Ed3eyM#>}!{vNKuZc906a4*qS20J~%fo3?^<+HIhV*M07_dbrAeRq5|U4Z3A|Av1poZ1hKAAk3fJL*y+oDOvf|R&L#wrQNG8{pok%lY^%+aLBhrY!QG<X0lQoZ9c&xJhH>uz%OE(tWHOR(2<dwpBB1zy;HgA6I(CiA@3jb*8M7UQ?OmpaXb!y0rlqz|m+tbfluQ@k9+eG7TIN$lysLw2xGO&mo4w@fk*(%UC}|dL|EXYoT$NhWX6`azbfAP`lZtM=ru+6Z;Bm*80?EotU_6z5z>XYUDgpJcfaPtg$d5xnI~2^H-fdG}ERjQNJaWBb?+zV7UHSpHX>T@>#|6JyEb&wqSzAqq=I9i#WMj62#-&37FN{Pb_Ayc#DKQgw&ykzp3l#~DLgwk)ye=Jcx$1dBkT;!8BEantA-p_g`c1USFI|3zc7O=cYo4_Rin(6La4E&WAvYUsPp}LZ4GWxV<bE7;866GclwW-!c%pvl>KAcVGsN-(s=m(RbPr>Pi437nzOlIbBR4EM($$w&QRSE0&W|ObAjgN9W50lan^Bn-@QB|WJP%jO1f9Fm!;*-j<o2pn@$?{;Tk|#oX1uu%heC}WJ*Vi^IyHiCcr@{olGW|SBFJ-@{GsQ9DVP5jtpu{RJd|a~Z;F#izB!<pU~#|k@XUCcE;hR<Te}V9#Pp-1Pq;JD*x)Tpyr+E+D_RlM_X-wxYCft<a!qjfxIvSvg>t?}#qdFyOTTl$MQRcOkF@Q&eMn3uFqQDwjL3@nAb?bWP8MhlYq+9=n7RwOH1L)yqVpMU)wk@mi@n1?dsLma&oeR-GL8JYEtu0uaN$rRMPu6~h!0Pta@1=P5^f=XBa~jDSapEh1*K~PI_^iUc1!}j*lnc^k-3hjx3|vc=yvH}6x8PLx-$9`+3SrP+rNM8L=vOECALGK(aE6;38_dQW#vtSP2>S&q+cFAO84J<Sok@r_#vUPHMAQb1y4y)vn@uwfOUbM^RNNk0x_qXfSd3(7ZcxvrD(s2hCtW(SOtrK7p**1Q~cJmcz<F51vhtfKC}s}6wt~zmnp4&LUs6m>$te#AT2zsHsOq>_!(lz;3R&-hAV%ezC2#rc}C?jYzNTF;=8Wz<IFZ4EQeMJ)R22HoWpvG0Gn;ar2tyjhH}+2jb-)I%0D62?zd^bv(7y(!ja02`sE*~<wnZ{9_8GyLVX0AXHC?3qnuC#px|4CUVY2Q#5Sbf#m{H+Phluej7-$FAg09vcC@ntgy4^6HrR3GVYf8}C<Kk9^<Ygqv`o#`aXnnxn=8U4F=?Z(+6J)4l4^}R^nF5`l0bgd1DbdW4bp@@T+O0}ULa1MfS>fbvJF|G<Nw0Nj8l*q^w2JzQMj6Va1hVPo5H{l)Y%Ehr?biBz!2<g^G85Okt(k4CILNTMl=kA&%VTQDH|Nz)RRjt4ad>pT9h@xAB=`7XgN+eAK&H%5v5$xj{$S}f@Kw>G7VCxZ41v4N+A*>TygTL{AZw{QP3}N5lty|j@RXjRsOFAomk?nq`BhP%nEGL^?@st$Q@2b$wAm+EKJVn?JZK@%8-o;Vz9{tSvq(#f!GuHAW9k;#-B>I_UzYnz*RUe7V=LsWFiy5y?%~$bPG$A39{IMFPCE&vXV@kR*>f;ub&K|5`udFrvu+h5_Glo^<j5-5s({3KkiTO6M2Ggi4^(<Ex0pY3R~lO$95;O$CFHu5--J01LuydEWAWitKwK7h@!&Z1rJRbQ@dP&fICqVBUn%Sg6DRKPX(?NLJiwwgPx$P#yFquG5PkOfn<s6F=2Jvhf>=zrbtXR_JX@W1_TS1T!097>cjG|_gH=ZP{<ccV#3eQMMUv_*nCTEF>LGw;sQpRuTLtF6NsDT6A6Whdpc!VLTAKPi2Nuv)DSM#pra-%h=|)A*2V^<khFr>$bbl6j(IQ4`vM*q#9juD9AH(2J5?Cs{)aUGuUs;pmWF8UE#HU5)p0ZmRJWu+_F;QVg202|KiM4np@?yKHp4XRbS{Vs#Hv>yFZIs=`2o(6ObRpmOvDky@QC*b2(u_jHvNh+B_bKjNphM=Kt9Y-8xTpzrLF0g44}~I5QE}LZaft(A?y%d!ER+K$O-Iv5CQz$2{pGUBet*;elqSMMbd--c53?i4bn3OuP<axTA7t!S~e(5fqWJ2@#YWQtjnUqdb0KkF2p{GRiwgVv*eHtvrcwD2qIKbc_)ObM1Gr)7+1t=|9Bgta3V|{>5UG;jx9Hl!|E(M3NUouDFhTks@W+;K;DbDxCfKX;fns_(K2*TzkDMuik=m$Mwg^^xFoBk-#-wOEGzsY6{fIw!H)Z%uGb{t_nnYgs4dw~R5>mGGv**iG~##~BP7L?Izv@@8X}DCt<lq;n8gKG=P^G6%N`?HL4HSL7B|?Mv=NwoKdpfTrhMAXgcan*nIQRu(x~Op0bDvKX<>CatS$y;@t9*c|FJq-%Vt-$F`1RrC8@xHVi$0n^|55%DC?{|b*~xMUkIpdIB*N7?tseGtlk*zD52<%?!mac-I9^wZwiGJNd1CN!mRM)bY}UF$H^22l;7|(>q6~sR;QdOYt?+S<yQG5`}<<O$*U@wy3(wC)hM9*Ux|h1mB>FiiMv99Df><eARtDbF>f}tBQ0F0dOK8AGarAJekx->89#&pMEJ&y6qibdg=*H3YDm3-To}bJ-}}0O`c+Z5=Ce_P<-LdhR1Qp4Be|7J@}i0amwG5kTFa-RtQ#cd-|B#8yc>wV@Ur5o=-zc6e1HK!fA2e>+^zG&4n^R8IIjjZ3{O!xVeuI_>9(w4hPni!hkC*`s9zjt6eN9(+6%AAVZ&F@N6K`~vP;!ss4e5lUZW`@3jdD{f=^#CW8TYWqUB6n;4Bd!8rzs}GqLru*ANOZ82l#geLbwmV@NvY^u;Y4p1S(UI_=q|%oi6d6q3DWB~+xF>$$D+scvmjGBZlTU`|xyMqUL-bbiEx|MuhDE|jojmqJU&0dsM4tXX36?utZ8dPT_@<qp(d8zcKLBanikp^R<K3(<%pdrl<{+!#@U+-_QXh`2z)HQxIPIdjQ%!Bh}LWS+3K*{mw_lIRw<!C2FR9)!rGAHr6Kj^Ai8m5*>Id+Om3ay=Y`vZS?V$WEa5lFhKv;-69tGGDOKl)W^@Hghh}!Gz;JG18!O_`z8Ci!$45o;M#e1e%#tN7%w4j<7EzpF0Ks5(an*FWh}0oO*!sJ-BRb*fWN1TMGH{0hzQ#OO8VcDUJ)&yk&?-GeIFsPdQb2U;hzW;*|y?2dE(GPozz+PCvUc1}ecrQv7WzOJv#!S!ckL6Z)OKhS$qyBF`!61Wm7u|Eli1Lx~6hZ#{Ew{KHbcs(i5@gBr^QrAv|0L~|b8c*9p^VUR7W`-v(G#Gj<JT|ygRF>4Pi=52HMG{r0oF;%d==f&0uT_*|UOWRU+)|^&)#+XHu@~hjyD3*c&bgC7~OK7AV)Epc}ji&(i%s+yEZpq*In#6R->ruVOH0R2FN8KbOb3Wk4T*p3gzi;rt^8(f!mv!%@Q&8R@$oNa`wWTUyib8Mrr<k<NGYz;4Kkt8+Ci)N>$gK$uB2L1%sg)byPOjeNQBUO+Cn4|8)GanZKp<o*xC^_0ztwF`BT2W3fEd`~V|37c6T<uT603;d!N_qyeu}<WI(SBkKK-SHP{ZkuqC?TH!7m)vq1vd(-L0^zYwSjvFVSq6%p#|Ukz?ct2*lKfbS*6I!_}|fr_Gw+a!YyTiiT?dMljVQ!m*Pw212S4K^fKC9oXD@EkvmC5{M80Lyi$Y6SQ4SmMpuPF$hYQK?6ZS{}`Z8Qtnlro&-(A4rx3qnYqru7lL0VJ_IX|zB8@T82%0p5uLMY-ejds3>@oE{jzc7v7uRLHLk6!mN)YTCB)Mwx1ms~vYTD^=@L~x4U4l*Q-ez}v$WG=GiAtZ{!j595Cu07(pv5m@2D>Y0ShtmIqqkNM9r=NSChtj-1m8&OBVXK85}w$p$0y%y#zp&o_*ss1cX;*SDNY{+BFza{4!M~Z2}--XVx<1>C)eSM)t>)(scdmSGtnD3Ce~b!yZ4Di9F!GRy_e2y0O<;6p4W<;lKKZR_1pdq;Q*rsynQ-2$N`hK%Pd2D_Q|rSu=v5?>V1&twYADyuFRC^W5J1Hm+M@Jt^0<(zkt&u>gv?d$iVKvpQ0}IpTs;9B*=c#vimhSn)E|X2RkgZKXTYWTFT)ekpKARnuX_4;s&*R-g8Mh96fCCkHs9vjG}wn-kdSA`$`@a*tzK@YaZVpP`%Tjd!_pf5(IhgX}KlR;t{yPNC-xKY>{*9DVWbOWZ0>dv74sYMBm34AJ+kq_?Ha4A1@JDm3~3r5ipM1it9jCD+0~W77W5cVpg{VriO-Kna%p`ZJ$GQAJ>r*f>?#-4m&48t|cAld}7%XTo6ZlV(wgT$B_N=mmW$A*bX%xMUqbJV9K?9WR2dLHWcN9d7_Tv+BrDtoEwEa*2T2t)jO%@FV>8yu>u+-94jI-um5fX+d=J-|^7l@-QcKTtQ;82c5|;G{W0o3?G3HuRvj;juO6{!OraF@O%X6S|~l96@%hFi_p&4q+{>7*(RQYW*=zZs9WSaJy8=J{Nl?0;G9<NrZ<tWsKO6t5rWaE78NxZG!@waIzu>+TeXEA@GdI_Grk~l;u=KG;{$WH3k5c*B+!?zlWpdjI<m6`m{5z!rcVvZeIe+f+*Dpvf+!0;4$yBofz96hof?{<I_jkyg)2iEv6-=WbHyhl-eIE0s17KiNaD%7D^1+sN<m`}a66(vOs!S)A!=K-KzIP{C%AY2UsR9105)e*rm*KrK`-%M+Z+az>8L07HSLmyhYDTuXz0cszh7{<%CIFbPs6&&n-vVBl7%&{LcE=J`#@Hj$@&7vV)#IG_iv<fIDis{NtMQRquc1gk3|tUr?u>yHg1s~o&J(qo{>mzS3EQJG|p$KOr<X37OIk#?7BKN8A<J~c1lU7V)W2%m@;){A~^`_=HR2X$();=Rl)CaM$Om<vY!n)G;gTE&v?@d);<SVZ7~HX06%+}5a?^N3rQjx4XqvUnJi`T&H%vG0$`Jyn*Dmx|LLwH+zV8za=3fS(&jHQm>U2w|5M;vCclC!<AN<+Q8&K@h(;Dq&5a*dj1%B<#Kh7vYrDf5MXloNdwQBA6=gYE9hJDLnu+#MO0()LQa>CnGH$@d;b9>^6BdME+l~`)ML$2coPW~H|KEa%&VP__&d{F<AAJS<rAxo5Q#hb~cxAS1pZpn)vlbwY0Vpon^AUG5PA~W&S3K;eJ1-0vQF!vWaa;Y@XfuH;8i!x7?{?zUc94l19ZDl6p6{#$OV$sA<ba6%!Gv7}AfE!X4#`NTw^XOjdP8NB^4h;>;@RIV;#;l$(j<7zN`t9_ZA<<tPUJ(dwZ?q&;z}IZ7}1C_?66WrBmxo#OF9r!K)jPVE++8G^qnIpt`3f^CX5coLtmm?QICbN1QLXFB}Q@|Tq9DruuNC3nTG?^xuw7(bw)<=K!0eQok-xD{H2igT(<-uqKMlPTpx9UK-A?yxK)4)y+%eWaliFaF%{9Udtf6?aehRcAlhQeM5R~77Z~+xZ2Ya|uO657<vbXt0sM1S)ijl7El=~IrfvGgn~_f%W@L(qIVGFlZ=jQ-3W^ROoJtCVh46XnH9;3Hl~5bR0EN<yU`{)p2tClqkL>We8$0``P)72>*<yK=sJ*Bf@lHnD2Q-16>1d2rAijzPvK^k45372;OUy+&5(FoW%gyBj-Z-JcE~O*Wqtj~}$l+wVGNS(&E7D-J_QUw4d_g5GpI`{Gp1x^436d7Fj+`xMkqBw=AwyxwT(I;0Xh<OwTF&sc&O`Qlrva^1&t&DM-w3h<AijyyRv-AtM=dJBpl6GFRnaT)_Fou~cO0%&Mqphb6NUe`1bfPy3H5okK4mfBg00H%cNZock<4KvLn}*VsWFO?EnBEtV+FCQuyr!lhH%G8Rn!aT96jhafk%T+5f|F<8H))vSlb?B9ktP(bovXhcd8QIxb90plShjVDpnn1we96vzg5V#I`+_K7;PY(e0HklSH&<bqs=pS1fl&n_@HbDcEv3N^ttqGlZ8t<@8DdxCB~}6c4OJJ8Y>i^?Ahp@cw$36(j%CkJqHNsetr(rH@80_9TDUgb|ZkiA%HiZX{dMt#9NDg8feKZGFZSIm21yux}*uiq<Q;J4$BO?xRe9OtUn=lVVM9nHjkazl&sWODH=ZNmC`+b#8S&hY#H*(=|1YyL?i+r&_+a9V!74p<(l|lrodlV4^38g0sQ{PCe)6CB=;Q)L@>vzQTyn*yp`}$iIG|aCJk|#R_rv}at62j@6)barsm1s4VMo}l3jIP9hG&*2utMdF1buwlW&RU`O^qXA8Up%K^TIUg(M9ccJkDxy)Yk$RO|hC)x~*ttG<h7Uzv{9J$nb@wG5%Ed$>&J8Q6<=cym-W?wXgHs2)v5V4|{o2D}d4AW%G!7V$LkH|V|a1J++VO@40s$#4DI$kju_q{s|d6Nm!qO(k_@aG{0!u9(`PnQN}u$1Tn`jR<V(QEG&vN#e!>+EH~XP_6vXa%oghkZIa9M}ytf)~MomO?~jrw%Z7K5I0?*YyNr-pxz9wtJ1e20#3?UTX%4lfGO#W29o_pU;7j*J-{H!Wa!k(c~U6!;q!&5FnvM@T;vcw2|((OL?9HZ=uOip2~cDwO)kBtVdd(z%4E0vRH+Sa!WNi=CR`lQW@7(?cYbrGJ=1&|pqCqv7&_e{RZ0r^4OaB}N+Yr|<l&qn*lU^HbgHW+AlG4%Yz?~-G5z2(og}4{#nc+&y|)`RD)|6FhESh?s8P~41nI1a>_C*=DW{n|IlM%<DT-`(W?9EAqku-~PKE|`SK!AS+>O8fNaQSGKy+RK*<Pjkud57PGB(3HLk@4ulE~TR$|WklwEIYOJ(+7x3XM!XK{;;cz`2PdFo>_}uK^&w5wi9Ga=k84kZm>Q-VvY>&=3&bkrz2F^cA_)+_>qv4X$?8pEE5V;dA!_g~38a;9sdS=RSUS%vS_9%v=E>pzB&XP4k{RpfC4?^_>Z9!hH9F`C(Z6UWj(MdazXjmA#K*<DR4c3x!Z@Ku#8fY)nto_BY6M>O+dqeuRZD18=$*>z*{KgMeo*xljhf<fJMM>#&SuoG5Aj4qb`iSk9OPk_j#*<ps(Cxyb188qewaI(4&<2hTN0^Jzd}<%-_wwm9mm%M}&QG9Oe%LJbJdLdj&tz^^$yr29kQ?cZwgF_+yLJ7l-Z1D(;N$l|}z%}@g<Ec6ksS<p|^AO1V6Yg`iK!+s`f@(KJA`TS#xbA3Zo<)Ke`5YIv<pa@hiRsxeb5lmMZI59B+WrJTx$=MhQ<Yta6qfLIys2=>>Zb5_SRI+M=BVt7e3y-D(Lk6QQouWnY^%{Y=O(h_+oNWVh|H>dy{#11r(D8!nh4!IM=I-_;k8EF1_pV@Ge#{bKY_8Y@c3dkOZNsj1S;_pu%T`&F+Wvw6neU|EVhu_t1}pZ8v<K<_qK#;nLRGFAwl-COmB|0ISn7^Q`d{5*4l=Txwy%r*(d%n~GuvDEXK=XY4I$!M6RJIznJ#=}__D!kc^24sjWIgR>fj4t26Z4nfMbn_kQQy83+9{-kqCIOhRsB`)$Cd|328#$xyQ(Zlt-`5+`tl&tbF`8V4F#Rss(izn?i)Mq01}OPrfusS3q0DN>#af{b5$Yczgp8EM0y@xY+ZTL@Zz0GP2X02_d+Thqn?cTD^c~^V{O>Qsw=Aro5}~oXd+K6ympEux|-&g7HAdoUv^dSDOG1ZV772T!}+|Cais{fZW~S(a?=2P7KWCX0;M3)Y`DF%8qN&OynXM!KX)|YDD*V5jZev2NCCb4060a`iTCHWe}8%FXbch*-#7lUYAhVG8*kT@F4%zq{AazRrTj#xOWA;%*(CGZb~ZcOi;~m9%pPK0Rpd%VFQCdSMs*ZCXuBtCuGof6+FqHNtNPDz9mO*V5RiXfHSeIE7o|BEf{sEUC)ToTh0<%XsA$eI5{K-sh@3lZ}3OW%LbC2g`0;~h`q1@Q#|j*qk_oq<p7q-fM+u({JC%rx*M*n#WGgtx$eQ+>z&t}R1NzyWmweEGLnV}GH9OWKS}#2h+PBdozkc<X^9Q}p_OQft50?)*q>SSHTu)n7pQn-h`<E%ES82}BQSMBkRKp5Fs?P4ooxwdX6vvYXpr??=nhWq?9WA*fPUL-Rwo=nsRnqOc0d<A6QW|kT%c3VdjL>rh7?wvD$KJ}A47~Qi-Y(YW-njVK%qA1B+dI+`iu16gE0|=@Jx<zlo?9X>==RwU50?{O2bGG6{blH8!TNMH%3;@6CdL)psKqAwFt*e{UqMPzEg5}k7aZ2IWKTY0Zib}sv2NV7$4?#jNEA|i*S*>%IFJ`AFh_Y#^=I6j(MH$n}H0(f=omt=t@C+YZ(%@YAu2UQ+{DEE?Rv95PxhDphfTkX$6sen58hZ&f7~sqkx`PfK3!16+~+=r^k_m*L}4#)J}BA*<hxQyl<qGB5Sp`aI~j8bOfI(b$>1DQS{V2(p^wJTCreSSKO_RQIRpbYin3s$<O~S`)`ja^JvM^&R{chT3H^*Y6e7-&#X)==lYU#vJ~T(1=NiwnvOvdf^@$NGJ-@nJGdl2rUW+v_95_^JgYGZOQl*G3qk7<`gHiZ{$-kPbEM22Asv-5?HkQT<W~1OZ`tJpFvu|+i3i%B4bka#Yl&UJ5R8*h%|03|O)`P4PxmfzDqjAjQ98^EMNL8-{<T2FT?i9lB-k~D;B?a<bREi0^CzK{Pi)2;hmi!$yfj>>p_Gq}rQR7CxW7B3Wsr-IpPDVg7NG)6c<gD!!I$`On~Kl=3`i|DwsGQW`s(iuPiYFtP7AIE&848I_azqyvMOC7Je{Vn1X~AE`Zz5~QJj6u$_hxqzDS0RybEmA;W+$_B9N+BY8Y71<Qe1Pvd{%Kp)l+z<*~oCW-0rZmN|;L+ykvmWb%z#o!v)yTr?K<uz(xF)N4h}a;%d1R{AeYyu^|KzhJ_v5D4v{tQNo~2V(9-%MBcf<bzSr&tT{BA64Sf>h_7Q<`AnEt^Tc0lE*$Q>rN>ej<mHz4F_>pu*qJH@9xH00FGmuwOKscvVo#)m~`1!q$IJH%#Q>;z}iVje`BWSv9Fnt${N6#Q~`oTAF`ZE{BqnmSV41P9H~IBur5H39No2=>ViniLbcrvvh4!@2&t&I1N8;jXaZ5j(`p0+mCA&%7>c0)Gxn#EiD3iikeV;~X@NE*boj^beM^XPJza|MLDEn(4JH!$b*yCj$pU1UhA)4z-}wh01hHXZ1I8ITXvqD`jVX<T5PW4PvQBpaWrv_pHkKiT$mJ+#>v=whbFlJufmr5rv(4PBtZ+jjKh6y2SR)u7M`h{$P!ZK-lIX67k3QffU+_to{Gd(=$3&%GnRh?lHuPu}0l(_J;l)L&csRs&#ayTSIl+$%o|pH)3ZB_JXw@)A^^xdC2a3RnKkmT(K$;t%XfWRkP@U{1ep&AxPLgl*hhf|YvuQAarE5`|x3ToDv_j25pQEDJ#N*oYXzpvHY^*bC94!%)8RI~3=wsWVzzR#|ZgK|D&y{YQF+`#_x*){7!|?J&L=77UqGkMy=nxJfvn<BfP8W*p(M;R$&FNe@AB9lFXS3jJ>*LlGIO|mwzBek1e7UC}oXLs+;r(@kBcMttZp@a04*eKetnE0K5sIJL@fNI@rj56=&B!hXo;`g2*+JQ8`1VbjX%D7YXAhc%ak@HU=LSSSouf|IZN?U4#1*i9t8~(exU|rpv||$LG0lEDBl?!>ju;7~OD$t;v`U0!=iB`AN;5dE{1I8(zI_~G)&$Z{&WS)C@jA_Rqxo^92vS9{(a2YX->#w7l<}Xk{{`YA#*>0!9n^@|x*nAfFW_;YYJd;~E|6v*hp5_Je4CnOrZn?=2chNL_8gVgv9aM!9FYE9GOswCRmiZVu7)`3-=pT&^Y!VYP#5P3o;~Pw4<>c&>NNg5syO$B9%4UT(|^|@??#pPH*Da8Q5riLtQMJp+SYvuCnDF<UR{>>0%rGMyFo@!Bh1jp8lpU8r65lM*Aa#E+yJX({4N>*yq<SiI`qQln*mYG!JXtF#)`=im$c4^tLeYa9M1$d+}doAmp#r$|43<ybZb{c(3lhVezl9dpRGPiN(!-}?b?vQf!T5eT~yJ@J}HA!2MI7&X7}gX$Q`W5zw~gzzbZEzr<NCKm5x-H5v+c^h9JLeAW~>W1rZ^LrrdgniWoS4(QQ(WW>Q<(XQCOZt#n8Eeh#crCe`?&VhYv08@oUxh&m`orL>`LepdcW!ggfee|*q73>5$q0)nPsD2GVSm?X04zbjzRLDbg>mz|@=km<~lTf>Et4lsP6siG;cOnj5*C*e^Ra}vmYmi92P(4%Tev5#W*ulR(Rzegv_TZfOuJ&%%g@hOCC;5>IOyzYN(v;$AGo1q9yti%0YF#0H<EoXhy5H$4(G3D@?odbxBWw#SNU`Xl4X*3o>jCBkyi=5D5jg3B4eIhP#wzjMIFHr%UcBVQKM;=*0cPD<20=`#$(T;MZfN@`QaE2MiySJ25Y(1II=KbChV$@I#A2SDyvxb8=n<golTpl$8*UwK``H+YL{RPUYY<}W)VqJ)2&8YKmifZU*$6WeLgOphZ=Y0vf>F6X!>1XAD$OKV?pq+jUlMX(thFn`^+iav;59iQS%^MBV2JrMbALA2>d`P)G;EaI6T8}^0nbz4rhXr35t9*&a!?~lMHZ4AbQ0!3wY068oUNuo#=7Q`C*D@R;Ym9@F><Bj)*f(D%OS+=S*00A%xADB61rXI>EYy>}mtYfrx5p*6dvZ9yxX}AGAVBY^RWL)!msLTt?`NEQn4TM}J4yW84jZYhJ;OKH?%yDql-K@j-=Wy=!IF74yGh|z%Y2wH@?`LlXN5E@5}@04m9iOy=jJnFCc`T<V)sVP;d9Ck;0obk$T%aR|9iuRks~sGm;R<@H3lC{Ms|;21CxGwp?BVHofwBT=3tF5fNUk4V$m_fI#infOK@aaDE4Zd3PaJ9lQgG3y|DhQ5)i@>RH0o{Wzdl3RX&_GO!kAEm`aUo>%><E*=3KRP7(Gs*tUe9lv~butMSM-S}T@oX=zhTt`%2k%ZD1$>6G=xS1*0Y+Qou!cPnJ^BKOu&3pgI)3I<wE-vbg|n!M6f(*a%ED-uiUnFFv{r@s#X^_iJ+d0`}sWR2f_t76vzHgHFaEx+2{c>=&KvU0W8!p`WKR=X>*qal4LK+w~ZN%$b-8g;RjUg?y6w<S(zO>9;&VTu+4JouNf*Z&uY_SYpVoJe}QkUPtH1q_2=W)#`n-M)I;m%z^s65{V8>M^RzgB@R9P1oH`4b4ow@>nVLyW5Bp8JYGhaLnn00gg}38n?77^!dwPsVysj3CcaTck=v4HAv53nEf>*z=7#&1ycShZm=nQh^U85)gt{e>igq%mc@pAjZfI-H52)jT=zkb+Uyf!CxlAL&WmlmmPDIo$;W+q)nJfloK^C<LyLIWM1vIUeK(~A1&{{woy$ex12uNcuq)@`hNK*pi541%)NGL=*bNZ;8x2|^FuF4tq#hr~{bRa}=oa?85rbm`*E|UM<7_0*@PlkpV@2eDm;39<=E>)J=Aot6aBl^r;(@R-?r>6)-<jS+rI>TX6X{%7(j~c3)Z?FC{3qYK!!E>sUsiyBEbV<BjH@Q}iT&a9<rkRdLRW4S@$|3)D8#Hi0)g{!41^%5Be4LcdFl~5z2=eS`ypVVkjNYCooVXlADP1l7Y4zSNk(Jf&iB^%ziEq}Z5R1|z~i<QG<#KyOZVsiB!8-v0+AiU;*_g9vqmj){u2xe;?!6ZB@|PCZq|?jm%#XYgG9(BwH19|{pP0>T#ObL2kU2F)z3=_Mb=ho94M-tgZ6bGqb~|bD7UkO#&UgF1?I10k#toKL%%Mb6ocRH-HEfbXjZYJDT1j?vFVWvk}e}Tt$wQ1)wI9(<XUR%oDmeSwJV#|NfV0pf2t%&0hx@H5-^woh1J;hbE5lan>UO7{zTHajp1kei${2}=86;~EYHgm($5EoWJJ7ClMxI5ajjP@D6NZ{+|Z#xW1R5RRY+V0D(i<n8j+V+nGN|u*O7Gfx9gkfE}yy7k^jXvM%^W(wLv^UC1ODHMP*+F^YtsNSRjf0!yUG>YyU@2ak|1&IAmLZk3ZyAS)@1(Y=}<(MT*CC!0~nBe=$o@?5nbS4)eJLh#k?n4%f*+zNoX5#BoOdY^EF%`7VePRs%g0Ze4)}lqJwMhdQ6x`T4b~@TNk?un#fYGv=H{9K2{RH2SD`dLl>(zGa$ihS5>EyTkxm!R9+QrLx=kjasmWnBLM=O<u}PFwZ<TM)$WV2caQi{F}MEzi;67R<c#7Nqw!b^py`fUr(^x<;>YUDI~*^aGj4Cg|1@?Cy;=)*y0QfX|Y5cVn!xPACpwbs6?aEd=WEZJfm!r1_QGR6P6H)PtkLwag{W7JT6j1t!QAbMi1j&#FPPfsPn`iy69WS{1V1IDgJ*a5)}=p2nSQFmZ@qu6~vcE9#GYC*(-khO<c3C(~Zs5xmAg-5}QNHlHs?^%j3uPxq!DdYCzANFzL+6Q-gJc6p{bDuTUFjMCdVid@9REl(rh=>Vu**eL7fcsnS$#;7wLBWaUcfY~wMKyNlvc0N-3p>XfNww`7U}khttCi^7I2VMZ8_XR#1o;5@ws7L}tYfLIt#)?o4B5CoCOuODVrQ1;NW93v>(^g-Nh5km-3iQP<W7R0|_GP4II(y#|Pk2zI}rPE|~Id$LfL2EWWMUuTz$!t*5wO9npR8;3tWBUjmW%LN&mk-&eaXOLRX7fXeZTKvOCK&^dQcZ8c<K&Q$4F(py+8and@e0KO*B_buEiWH3&Kx;iWz+xT((0sfU?dPJm=-mO{&2_t?EEVjL5D+K*r@e+C=$EvR`+R+<Zx+h6ahGRwKPehz5+@g$BC@zbJ$cTtv3ui+{d;Ua8op7U}T}@E-xf)@x9{%#m=vg{DE8a)I(G&j^Iom(Iu;<x)$O^a14U<5kfO^4&ronnY|C@^DKmMk0u~6DT%<x0<MU{Rd;Jj@TBww2~=ZJvY=vhbb4g0m&5;jrnbxIo5=ffehv{52O9OLS;*(<YezCXuE?LMz`{-$_x__}iJ(gg_QZ5W0ruw0Wd34^#H5Lui*N<23}gGri2xu9$=kX%b&VeVoVyNK!^8#IVOTl1IEN8?@Lg_2Nq-={DxuO;lf}Al@4Zc}o86{+Wl*6i2T!U|X0wjfz{lTAXHXWB=T_wdHw$FuGYnQ6zPgyi!@cG<4LV!~k_x_Ephf<M%g&(a69H1g%u>((AYY|z$-tgAww5)V541<@r1QA<c^uc1U7&6P8)jGG8)y<mFiNW%-n>Nh1uWwpO4gVjptRB!I~CWHY@=P^>V`ICHj8}K>Wv9Wx<JjHX8yx7`zBtJBBE*(1?=OytBx8@;k)Jm56h5mNRlKCtqU2b&<S}68)xaOOtmsnuiuUP6@@V(k=&GIG>PLT+_4072RCi_O6aL+QIeJg0|93;+N`i7CZG~bx8@(3HFgd72ODnadHaCMi?k0On_^}IBGc;RO2~CrNX+~PR_u*bm(e5n5)0xV$0gDzwuQqviarZ{vasi8l^<w;vwT^RG1n^(9mZ~OQB~vJr>)_#aHFNVESlyE3yqfQDpw&Nq6@=pHf2^ieX%}L;oO~Y-;-)0qA4fHB`m3gIBui}WW{LFUw1VG%6;u<Y=cI8p%em`ckwqqo}m{90g8@s!WfQ9wT$30$G<NE`mPvX<ohFJ-le(U^zqtC(V<76o9+?>RoIg_pF(mPiYr{wJ)-))41SG$wt{X@y49HU<MV{$p#J@XsTk+{E()w)(iuLw%O*f;4;PNa8GMkuICE9Jy#_D5z%&ovSv{)dV}#~+Zb(tE0nbTlxX)fwXA%LT9m<gf-;p9v><@AiyC3Qv{T2a7wqFJ(^bqkZr4hJp+Bq>YdS+_g`Xqe&7oL0JAL_r_DzF(p1*{C`wLPutv$egWEu6k`+w|g^P61(E2ouRJT>6j>qu>GHxw9k@)5V#$EVeuhhpCKpZm6nZG#S6gwEPWugOgBMswFd}jLa+X$FJ9DvAV`$*>(HS4i`r<&3#L$EAGsB^Fjh8?Tgfvq!4GYbDb^H%Ru<UKAd}pB=(C3Igmq1kn8-5h%Q-GeF8A-Jfb_5S4UG;5aFeq=)yX29Y74hKOH@)Q*x`=Y<CBQdhB0e6+&ii6f;Y1z}Km@U0w8H!voOh2eV@zS!Fgi6!at+qFb%#^&&8g?r|IdRKZUSk1_Y<spoaxuZ3$3Dg<lMX2D#*>9}Ix!$J-xp)n{*q<BMwuAL2cOewxbCOvC&ug*&T-XjmUXIO5`7?M@S3vN0U?VY||6<AtY{SD#?6dD$0+u%+82$JMOWjZJycHQUq^3XVR`Kq{o7COj3uFf0MF9jSn94^rG(<4P^YUG&F35;Y{$*7_r47`(GDAzea>MY~5*qmCz#~9*R*_*tuce@Js7aBBgoG_va1Z23?Mr#E!?Be|Q*=gA8nWXIUs<q+bM7)V(qA=7Kjhc8rf_CZAs_}X*0|O`EI;^sIK`*7b7k|>5^b&cIRLhz~LEX2#(3qJq)8_3~ZwUD=h<NE{;|dDc$U))~(`%ykT*q99!q6xXpJ`m&hfabhN-5;FHNoh^wI&xIMTOuV0kqa1M)sRlh(KgsDT{JyQ>ow7<lvfTOvW(28gb;-k7UpJeL`v4wNk}UGe2yReY~hl_jWH8#r)(mag!oJ3rs_dE@=bEos)!FHUJCwKNp7;{8J4@ND>vW!hJ)b>c;kBSN?461IlHGJAI<k9UJ6o5SYMZ5VZT08HsQ#5S0x`G=5I(9V#VLJn@$)f({lgVYDZMGD>R|wIJF$gy>HT1y^y@kDOgW<dEiuk79e1fS!$Ai1dw6CsR*p;+^)~8w8G&gI<OoBB9OktQMmTuCOOvg2hhdtOw78HlaL|D>Gtk#j;N&9(x-27)Bp8zUV3Oq2lqYh}9^-<}nsX^)}4ns5bjhYP{hbC^7xWrlfq@g#l2L`jZ%3bY6uX^G}!|VI3!>&C!1{^51P`wpahXG{?T1>C4PmykEI)sd-;jrUePspqHo-WYE9>TBR4n&_`{?@W!cC452CnOY`!}Apfenb1RI*=R&F`)5omd=@4=PJkDR3z&^jgW<efY2eO`PtE05y?WM;^p}a!eEA-04ja(fTQ>O7S)~z77H3DiwFo=h8T^e}aJA+d!x#s5mTb4$7X%_1B1KM!5J208>Y`a~kJ&2IO^S3Sdl!h)*-_k-xLEoOry&-ZC%%tPWBW0)*;3DqyHbh*CYG|vwped3$YIt9kmNd5Rk?62pXilO0JG_{rwH!9TrxsV5clC;Q<4n#mCrPcXn0z5NDxW6$Mn<J>fjD}U>YV2*u7~3)U6f<;fYemMlZvyN1JHD31`C^r2GxtKH_H+ik?9Kon$Gmv5-D%a6L$+yW;*KUbPsURylX@ozuUXwVNuO-7uDL@*Z8)4<~5J}Du$l4FawJZeX($7>})N^CqZiFK-(%lZ36|;><-##KM-qXV0FLic$Doh=Dq*>xl5qmB#m1b5P<88ZJ_5~Atk*(Sc6F%Sj0hNPLKWi-2bRnzOSW@J2^XB`FD3&?R}Pr-c_oxdAQ8^9+6$oT}ICXAg(X$SOV7xgCayCJ5)m6E7`@n*R|1nW-?bpAdp@$cJMHgO4kn#%5x(jV^+mFcKU%P?aXgKp*mFzU@UO%juV-WFd``MMDUE%MxjXfR|$(7Ji%lPnR=4$tO`_s4X|ttRr>oUsHqhf4ZM;0YH2L8HEhJp3_G_}^!RcRTGw@bWjLeCi(+Fdbw>c#8OiY2c;%mazIg(nyuhL|bF?sPx+girT&y|2gP1a|-X!%iWfOB|-El-?A4)Zcz&Ukf=GK1~*+iptW87YZe@jd6|FhN{+#8pB)X`zcr#N)(B1zG~BtN}T5AD2hLS{<3$hyyq+@S<gOA3S-f1gJL7YGsc)@x|7%5+nJTL)@-PLLlTafYb7I_%%`EfMZ6ZFe&z6m|+*T@rqh=%8ci@g-32{#KP^qWvQ1y%Z&0bOBvu`;R4mbJ%)GOMV(0lQ@zR8I^Jbpp&IrIz(I1=T8clKuf{kc}iea@K3Vb8sKck>U4o4`pDnsk>!hpw3?BEnM#bYm(XoCX_<Tt2HJjpEospC?n$~PA>K%v5BYGDI}~i2p8*f5-7sCcU$`>GlFBwuT)YU0@m;C0E6g@2@v!Q6L^#{VM126L+wOL35tyEj--4qMlceZoS8qt`*AV=lV$$B62NhHRd6>d>aNa3c_rb+?983jZnUWs8^FhjAH5e{sgbDZ*61WB{2w&ytE9h;m$=J%pa!WFV(KjWzR_cM6T|S1G@=OdhD|N<qM|*y;o=n;HwO@>cs1f#+jRQIz@;e&6AdFPQA&CAz*eO{&gkhymk6;j5ezr!zG2eLJ{FtO77pnqnPm1af<Pn82d=w7Qkc4PtCDQc503mRj-9(cYfjcAOi$RIm-)?^UHl$_%>;z>y`ms%)u?}XVN>zbg+J=BMD59bt=ssLQE}m@za-qTBJ2bA)jg*J*znUh7@WTT+H_%$Z=2Ns$2DtuFC-|MKCIs67GLUr2yo;P*SgvJo8al-XG==iWW^%+v_%LrpwJmQT*~F~|El@;B#LSnRj>?gbe1|>UGiMM`X(3mo%>bA4sB2=KZ=AYZAk4;Ri&g$}>T!s-le7RO&drs5ts62@7=A;nM30~6;SiFgzD;mI0WxfUM8ffOEGKi^Vqa<ZT(O_u9cj+Fy}iKQFu=z60`KwOJ03`ZkLo&ZkUn#!Q`pu6O&Plq+~XD-t<teX0^6za#cU%uSt{xNG}_z<s3bLwMauB9wbtOC^?`to*BBkFI>^wJ05Z^n5LJ2(>9rHQHW+V6P%&k2->DfjL3KuyK@jx68%ad$o;;KrpjwZlE<_p3!R?0|0dduipk$CkB_(Ye^NetC3|@cpVwfQlm#&TANqzL0l8*8y{ZXhU;q-8kMOs@(atV2CZG(7+v_2`tZ@`>sXRo>6D`FE3E}N`28H&|^*g{41$GHI+K7VO>(*rYkX8`M9Fl(O5tXRp5uijbnqiW!=eFm_kl|5F$e^u9FsaBbFc-~aO2NSI1wj&jh`0UcqcPYGm(ba?(OR|A*ioq>^%p8>3xBZHY6#+JaA?!xNTx&7AUD6^68(8V4XXl8O-_Y#n>(N2tGy*%92(-h%bw_ejd6m-LPG_aKINtZ01=UU#?yfk4F_Xpuk&k2`e-S+xT|H770#9+&NURr*PAzFiKSCB8lIk?EF0+qgH><_~BzFfSIgm~W=q$a}1U1jyaP2(cT(7px-?1xYKo^*%XA>i*(hwc{1qf-T;o91muB@60UNB{Xr7#Cnt}h2Hnr^v?>k|V=SfZ_$BtkDwcFr57BrlcM10mT*)Djqnh80`uP=0*lcwIbIzCA1RWyF5qUK^O_)DWLgbFA8Ou&+&YKWo6U6ERP*VN1j1r66SY82jVTg2r`vI7x>njYRRZ#wPHJqZNZTi4bBEvfh^JR7_uX)*!QrB>d$-)ZvDq2A5Ai27ST^f#+FqIdh%^wT4pRFat9<)<={9WY6d&zG?Eahyr1i_{=f^wB-=$H=_H(Pw@>F6uD^7<mm$mj<abu(rK)w^H&siwGn}5rx+LpM;{>?^(Uk!jp|N49pE@^Lx%=l^rr7v^eIo{lqGkYnvRHF8v#M@XyJ;A@9OGrc@Cp}3ul{tfV1`9h6c2Fn8-0c1Sj*7-)gVp>XberH#}?6p_L>GEpf$v<^ByM^glZGMnZD6&Hu<SO2j)n_4NUOf0bvSbNW4Mt>+8#on>MDQQF6oyaO17IXHZ|svrxVv!hi6KEahvx1l?Sx{FBTaRtbVa}G>>A#YdRgaqm3SKep)NI@1(P#HG%Ttkn=C)9gZ_$CIRHz*Q;Tvqy2q`%H{i3e$Yb66EV_e+MTR1HNJEanF)d&me=0t8tx1?0z~o1mL&X>X9=98dGlKlIHD=Rv;Y_U}I!LoochT9R?<Npvc4X#rQnif~(C-;6`1#+E1~e&)Oy7>PDueW6Q0rXEn!DuYuW!?>M-#=D2~JxE-XHKlAlZGob=1pkw^0uF>ENYhxJc#@1@RY@+Ut;kQq3#scCsWKR`sk%JzMo^E4C7GVPrzoPJ>+~@Py0x6o9bc=v99b#%0WVkJNzMJul}EBwLiL@vrJ{dx{XQjrS?HxM7`j@-N%Z0?jkPQg;T)>4h*US!dACTrJbg3>-N~&{@@7l25G11;{sP14D!UpZqs+yNw7KJBv(#V@kHJ!}Ny8>7xQN4IW#d=(@eJukBfvCEpVgrN`7PV3{2dTn9ZtK<K;%Y5(>ke0lgMN+oGrmyU`WWLqhPxRpl>hdTlqlPlhzr3T@4V&w%~++JpvCv>vC^~ZzJBP0A;KJwmSNe1qLIqLa<!B5X*<*MeXT<K;MHN^qefAydE1n09#np-N@fZdv8z&)X<0`TsT-$@vb!_Vg!C!9#VVEh?_fNPnDoAqD3jgfTzboTFS%yP#4wnpVq%5i1IxMaz4LLoxwe9Rch=dEp?TTD5iUJ9ckK26}am%=Q}uWZGj@EEEy(40QC|W{>?Rrc7oEkC<%6E$RyQ{VW;dWNr!2aISXT?C1?WU4?fWe(dLj(<Hod4(6f=GWuo0P=-N<xfEhc^bna*n2*7OMZpqDcuFPIaKY&qo4Zt2PJZA_xR!MMyKLmntYb?V&R@^8a`NA<Ck(klFBzcty+jXhAaBR?;ic#_)?V9^jz?i5WCykV*9s$KG`F^}Wv^I7X+%35r#~-nSC>~Emum1-s(yNCdHbxnESnjHKe0P1VlmDK{njc@#!16+r-WKpoNw1WNH(`S$GDrw7TbLFAkF^qJ2r9OJ|NNP1*L10)Y`Of&^@q>m)FXsgd`J~(7mlxpQC7R|AE9aKQ;Vn3@BFtV5$v6acd#2lrZws}pS>ptF+srCu5>;Uc9+eJZea<iAoXF;?4nQ0q^^P&-~XBz#(6dyCPLDWP%CX_WCjU^Ek?2!cO@NW%!N3$D<Svd2KW*ks94C!f35;WSs|ERh3nlqt<!)SztNh;+P3?Oh;d>NB{I~PpS&BuBh$SJl6-%GH-#5bFu3UZVVuO|g_22-?T8aYV8)Vr;&pE_T8>>CFy36vL-&=mIFXu%(G<%7fKI0~kw$ejp3U*L6;<L8uqTC-W8lxTs>_wEJrveg`8QT`8X;>)sZ8;fKUD%|d*TJB(H;HZxG_cAMQ@fzqQsLPQRc9e@-NXwPR)u?rR2@(z)@0Q`Y9?2WEVC=sy_&o-Rt=dO4>mA^@%XNNtE(`xN+yGJ>dX0C3c5qNYvLqB2Gu34^2mwqigx1jd)fRKjQ09pqAU-B)y}+8W@?|`uM`wd~Xr)`TwPr0tWUkEs>GPsI1~=SUtBoN#KGvw7uBQT$yeGthk~X2()(AA;z>4_ifLc1F7L%owY`xvQ%^I^0rwHT>97b=|Z&D6-y<RZoaX$!EHI?=q;Q}n7<kfCE05;fUw%E;}}m-CZ9=>Uc;?uoM*f_k~WBFMLitf7JXa^Sv7TKOq}9R7GogA(LZgX0x$3$gc(^;mm6@AttxC>IQU+wYdxALEIKEEH1G)!ST&olm3^F6M&f)~K2VOD&${xX?sQ)WcmJ^DBXF6WH-PVq16VE&&?`ZO>1LL205?`3JeOfARD~d*stlN3R)|^>@CNof0Un_8M=W5d;?%m?1iD*QndaZId121eP#8?-N4czO7Fr3$CnpDyid6}}IBl0uJ6XY#C$Pm8xUO1aO_AR%<p0qN{AyZ+b>L!@3W<PEN&YgM1?-L6{zymy>afObW%0zOBzwy{h)ETu=rhD=3&^K@XPCr_IujXL&sqo+f)h%G`}#x%sUevauw77#^%Ja<01qTC*jTLc2}?zdvz=b2ZJ*2clfkRg9T)pxPR2P~n9xEFU({eiovhr~N54017?JgT6^Hk9CmqULqvmpMwiI_`agr&bzLJ?=NxPr5^`4HM5Iki8&S5}Rv%n)~c%(U@5_GwC)@+xNJTd_`MNMmFooDL3sbr$3L~5N-Ed^e56H9=UD`6qU@Uzil{s*#$96q;QShHHMNc6XSkV89Y_T5u&z^CRC7G?^e#e3YAK^aG)gM*#y|HU&{2=F99X#Clro6XJo157@7P97)IB~Px!C22J-so|!l5=7k=pyk!w0V9yAq<zoU4ZhCOmuQW&h1xJy>nxFmty^ZrZ(&#)X)A!+)SQg^k1|G@Y;h#KI3LN;-Ua|K^(mZSaCS7pNi*egMj~#@Y?IR%jZ?w4Uq`ZjV@1=6CX6R?#pcr^7Be?UpolMGf(nkTlBhFiqk$NjIOcl?q@A*Q09n>{9P_8B&{qTos{l&|HzEz1iNJ<a9IvwAQ5`YR4`aJE_77L}LO<6WM)VJPNcrc*LVzkpw(3TMrP?ftE~*M?rRzvN*W?468pX^jk(jSnKK(#IOEhB)Edli|81e`mzut2BJQ(Z_Q~>wV(l7<`6FLgb%_LXBN0PR@E11J!tTJ?95y3x<jvSlz(5u%7RAuJ{$Zl@~{BEc+^#UCtK>Z4fC(z{@qLs9DAgWp1DRxn?c~KdVOBd^#)KyI$CA#!Sb&0;ou4e~S@?rcYd^dEX<v!~a*XSJwbdI0yR}wsr%|e>{pjHAi(#?7wq#YKNxT1g=NDqIN7{q-|o@fWpGqQjip4!i+>kNs9>2Xj+A%+SSDyMCdA0U_TrTJ-eK&zlSeAsr*two!>){r_GwgAg4Na=W(fq-GEQ5?b8Gj0J+8AA=Df36Sb?<eB5^Sf7qi99}|B81IR!V75V=bUT~(ePvsgYq89yD%leWp6j~R!-rX3g!Gg_NY=JwqJv6G;9zT=%Fjp_;_E;_7`wFVvOG-AviYZ;wN7Izv=&OuhGgFp%H6Hn6m*Ti68<Q)@0lNs-A0@%G?zg&_34w4auS;2zrdE=num$4HK?~1>A``pt54RYP3OJhXggYtcOtyu9mcW=)~YQxSIQMr24uX75gC$W=4#?N>j(v3;|TV;x5QX^IOhP-q=f3hIR{(+_m4&7qbb+H`&12Vw{U#_5f6Cun@^jwas1Au0>*3Y)s#9ky{5!Iy~C~=XkU#PRXJFwp904{|ddN!ozR$c@#1M*P>`nYdk`#!gnEqO2=r#jfjK^5=W5=&rso~K_R%B05u1jp0Z!sBvSj;QZ^7UXjTVn@UThR;5}8#Or?HxZc#BSKnfP5xz|$WbZ~+(BM9J}@Z_OeQYJJ7d;0mUo`%yikC%{I5Q@Sb@yPof0*%<uEEVi7o`OjxHHf>5Z^$8V$riAlvA)$J5=uhPQ{K@jv0m?(?lwiyko02?y*LRjPg7@hL*6$XoK;%}(oh35*>pZR&MHDZ+Z+N`$u!3BWBxQzWC`K^Vy=InE1`l6cZYJ+zLJ^O_Dsc7rGDXaiInSDwdsZ_s1lrz^8a`y%j4})gZcYwcAM~I&G9t@&1}aBlfF_{CLipFf-yLejM>8uq4fhqdI3r0R4#vNvyt!%s4+@EVKX!os92l;3jkSgx^PO8VkNsok3Kk;Q8B9!M>8+rPbgD91QNuui025Y&IcsC!~I;RUG}_M;~hBe`QNFUfJCovAjcgR>P-OpLGUy<%{%K9pQ;=|D5)omxc<1XxOI-w)pXO(1IY%#?I^#km3Sp0-M8E<EQ)j<wvvwPjilUi3P_r;fJ(QUb!A<0<`LIZ6sfvImhWQ)6doH-&0pOHLoNnj;&QXAPYxIkLn0h#NB7AS3j&cu71E~v#|TiwDCdILXG5jbTqs&F-R5XGsB`e>G^A@E_Ykh{8nS@~DRlz>y9*_|<i-9|>$m@~u~Pv-HkUIj7oe3T+pEiwffA9iWJ@rZY<cZK4iaH9TDJh%YB9+Sq}@z$;05M6VrH5{PGnrr)qleyvo5P@25{&0{5tjdkzg}mU+a{YB|;8)J`eHBf>1=ae5pT_Xp)z{l(m%l-@QN)DOuxPrLIkumqO<`050<#dWV;CDba5#mp^94*cbLYy<y9K9UEqO79#H}6u4Btwr6+~^f7y|(*0|kF^=5EWds+a#<kC_*LEX_&Nj=i{rh>w44o3Kf&3@E|9t0;DzQKmGWI4HIrMCAq6jNjzqv%wCyWd0g=TvVnzJ(#mR}+(*<9_@9>?ULQ(C9E1+qQ9M{B#*Y-rjpQ_id(eqzJ&%x|uQoH1DYH61%v1RpNsH3x}vQ&J>|;InpekqJ|x{Xx6fC?l3};x-zE<w;kQmB~cdr2;fHxRIoyt7`?@YlN<a;CQuAMTl2t0WSpnOHIyI|HN6k!NNfhMHel((-ews>sb1!21ueUp`WEB5|`0Dz+#Dr>eRc$x~G^n<}F4bDVuxETo+f;*c+V52(H^~tO-W*epsicF1o)566mSPXA}0h#L#?Ua}*V$&EI{5GFnLwx9Od}bbZ~p-tQQt%^0e~RD?j$))0>=T2prTA}S|r2PX=I|7~jIF-d|o|M~#NC)!4sJXH$f1|hI>4bX-l!%nAm6fw%X;?zc;yxHQ$?OrYIbdk^QA5BeQ1e)W)i<e9WZwBq+1>>9xf`dTmQ3dSdfPv+pz2}cKy!(J~M93W&5`{OMI71SSPHXmK91|Fxp}D5+GkCBa@U#VZ0GHGO7@$@#igPOTelhUq)R|l%5={Elb!vGWTr=%~o<jH|LUWXJj`q)_n;NY5I3FvT++>#26Nr<cJo@&}>G2u-Tk;7eaRIg)Up{@>0`m8pBaYztPoV?=g5)#&E~oRKqxm9u0(@tVX~b(~D$E-H(;7eE;#kTa@f}311!jsOGm(Qh<{j90S5dchDroZ^cI4(Paoacu=aJO`4#t~s-Uf!B2wZ?>SliaDHlWV;J}*Xn(bF`Utix<O<Uw3A1IH<S`}g(Yk`@Av^_5i$_v;IT1MpM__KKk#7>eK?fq(?OLm9_FO?p#<zT#8CX!JClj$=<r>5A)xK=f2P9RF{Q%a!h0^3I5<qq<sc9W@8_ED6UfUx!kJ=?*V^IN}%>&f3c6RLU)osD);ipz<ja97sflmYJ%}MOf5a<y|DNo}bmPTY-1jU{V+G!>aAmL)BmcdXJ5g&b0Iz;iGNOyb>L1qP#XZ?)LDO<hS8>XfIc`_S@t!F__#JR<sY$TlA#yuB<2nNY9kx6dO0N+GjqaP6wun%rc#oqC=)EbZ5X*e6o2rQ;`Bq50%~%?=0_HVl%X*fZI7SlnOc4m&Rgep$i_@i}EvT^~2|gY`i+1m1PUDvicPWZ$l>l=1)jrVFDBd4`YjqN<78(b}+ESc!3Bb8NSKTr|KP$e9%5i|GBgbQk=kq6&=JOU}Y0+%N!1y%V-1Yn;8`1K8t#`#wDL2Yri>VhuL(Dbo0*C#xdleRn_^)8r;idn`5Yi26GgFs@4&vt4JSG?uHcy;*uOTg9yXdBwbwm?Ks!?p*6xtFKlPs85l~m2e@j>)z=!((EfUx1J?mTHFT>ef5u%b4%Bf5VW&fhkovb15ccoW$gkN?=3yH$+{lz-na?uyX$zbH){YWYEwRbxf>gDw;<CIFpZJ{Z^z=SG)Ykdo8oEXq$pj*JC|kf5ZB`X&ZEQ`dG>4}6I;M2t=u9x1;@xh3k=b!!cPj8Zh2elRCH^VHVmP#8BGxV>Wsku}h=V^Q0c9L2=sjUN=0Tfv@baGddd?u$Z`ucHamQ`o%%U7!>j-HYXd#Rg0Y<4}FtjP7#QDE0>K|cg&dOieTM=^4VE906k)jRN6&tErsjskFHRv9wbjW&=ij&9$pEDjs7bOh_Od0m2I1`Ua=^(Yj?Y@WR^qBk*Rq&iiCi|jJbSX6Jx`H7&qAiof)1$_W%f!hRS-bMGDnv+(Me^*;2;S1_KTldTi4}o1BVI>f7@eM8ej*<gbrf>y@<y)Y8>H)5G9DIbm=IvU1*53DA{U}u4*Mm{&M`=sOdK6ReacUCQRHyvRIxNHENw?qTuEd!&Y2+7^tl(N36L>r3<+@^Hqbz!EOvOUrGKE+3m_4LDZJigPx3Xt;7MN^FA^@bmrA<<0E8QbBo+@*_V1<dLT@G+pl)2<q{km%rCpaiMZ4Ui0*_S{T=%A3EmyLX1uCigB-w5bZBFZE)<6&1&)cP%hbL6fwhWPw`F1M+2^e4TM$-=pPnkE9v)-!45vC#u^{KyM*d1{n|7FhzbdDoWAxa-WxF$LPgQ4d(uxaK8yJ^0d)uk**7Z_t9o^0kS`3fH?cHtN2_+9}Ph;DzMI(^}hgSDo)ZPxtzx#1e4GrO3%2>zawO|VT#K)Y6F<SHt^l;MqHjv%>jTK;z7Z{9@HVkoEO1)k<F>(Vi9vMBNG%5?0H7JIFdV7iJOxBwt?I7SIhjH@(fc3>LK;ho1in=79E)t&$IS$v{6$Bf6qny)+_y8Bb%qAs^hO4v`*$a}scTCX~mUBdgNWvqQlI|*pxMBq&jG5Q766*!&iZ`Sv3kb{<5MZA`|f&8Q929;_{JSCB6b@-GY9}SjR!y!diFYf@T^UGL-7SYNqKU@3^@kP@jHzAkR=LY1T4|oEpH-L4-fC0$meA(bjf7O=}t`Qu>Hm&-M=;cx9K<Z9(>lnX3Rz(I8_Rvz<pZv<(TVt#G^&H^7i7f1u)RtKe@z{)7?JHX8LX0SG4_;&H?-d+#hX7&gvRkoKv0vN=yYQdJS5WmmoSfAq!ayuGC%+%&Z9xj^;XJ7_DE<$R-vP>fSjoUfzTv0YZKtn@5-K|#-0_p9gT+TzH?&Jxw=or&Rzh>t#2VkgN^G~0I|d_TfkCi$Z%&OR_Ogd)zi#R2kiI$GoCw;gpG(T%Vbq!oC<op0$NbCu>>Bt)GV93eK%XLd`Y03kqHyFFkX^L$b_fj7iRZoXr%KKsM4R1?FZ&FZO(VS=PWdKv(%%S)21`@9XmX;mmjI7Ol)7c9DQ5$6?)7@WSxje_?cLsXg(3lvZ^`Fpi2OECSnC63dJ6cPMnJ<LgfkKV$$frfT!(sIk$SC?GgK?jknHHjJ)JOFYrdi^m(3TAcUp*JQAidC=XK2|N)&{!>qw*xwFr?9#%yfp(}|T3DZe!IrIpv{SGg7OZYAy)q{%F^)T{STS7q64iWl=+N?M713X%RA0tT+QGJ|ubYmzDtbxJxi<ekUyp=92LPXhfL2<gPX<K7~OpzF9yxbf+{rmLEfCdVf+^~koi{q&0R<hO!1(WE8^w#x%v4bMgI<q#;(2MgT~t8u+-<RatW?8M|!8dVp^zm#s%ryBw4+j50A_w)9)%i~jjS(b0<<0=o=GD6YPTo3a1M}AI(3noEuL^$whFWy}l$Kl^5xEJC|>HVT}LA1_wNVFkclT_9XcfJY!-M34;E`X22PPhwf&UkXU8$C|Xi)w&=t@C^W^sS|eo|rr^k4GHYW5k3B1QXsQ=B(TZ=Vl*Q%WtdjZPSeG3Ms)BxABN*FYTQ>+AU6^o=MizGwdlyGaG+H+aVnHl3H^#i%K<j_ITKguNsl%=R>xG-sqeC6^QA_cTR2#=)KUlwy3!T9=pv~98z?Q$+rA955O)l0*#1E&=4{af$(Q9CcuWs>9-b&<a(qw9(6J%0zI(7q(MU@mgOfcC1bV_7KQl84QfFUlbb4(y#qNp&U0C_Hc^xAmY(-5r@ux8HDsmDt)HSH^?`lVHPbML5SQ-}%*AS7LS=CvHAq1Mb(SB6|0KT5jDEPnm|XG6Tp!Tt*_=jAM+iFUiN;41eJ*AjX$=c0ZR8FKb?Qx^sv7y5Q*=7orwu$}4l|Uy2tXxoO1G{|XX9>t-wqKeJT6*0F~v-V`yoEnlYSIhU<JgPG;z)1*!J@Zs*r@jN3KQ}g4+z}EIhr6d3x*Zl<{(pu^F9XWtzX9*PZ!JkZa!O&#ES^?83+w{;NY#K0+>FlT1_r<s+oxJeH*3(TWF#K!&E;!ofcTRUa(d_cnNek@}~EJj9;6e(B45P>B$=ayRM?O^14LA4GEKZLI2Ee_d7LR~30h&Hf6{euJon8M=*k@WY!@{fh5^>33yx<XDTe2m<_ff`Awm1fGm21UiR9ChFG;=4L|{L3`IxmTKRSv);ypg~y5^Q-uVN8^VoXzWCgUKrzQ>+`{^!C*ROjhY5bK1V{yeWx8aHvmF-P$V+iHDAEsDcE^#(j?5t`qROl&L&Z#iMnvY*wx$I4pw49<Jd??D1V8|MOmh8p%-aCn>6S6;&Ejq3HcJlOh|voxSzPyp?uAFFJExDH`0pP63Yvjfz-g=tBT`(-9hz61=C%Ej=JL@$ulG`|z86NgA_0ODAwb=CJ;5)OEQ!s&@w%;hU7?to3+<#Cvu0AK-p(j0ID7B%j59VRUmqY;M_+va2o$@}dple%uo1g!YG$f)Ds*B!J{z9{hZli9Db-klDIQl9=)<=I{fYs}aSp@-2W~Tn*L{YSdPzDiGz3D^N~w4eO)%;~=UYnu;nDo`$!CMXlqc@$8xPEE%r#*pkaw3$zxA(bzd4Fop~$$g9EE3OHBBc>lk&oMzU`?Ix<^z=&Ftek<w{63-7yA-?N<n<nYz3s{VOf(OmaPcwsvy&nmWO4eirQyElvgCGu!++MCBKMJV#|*tyOZ4o+R7;DGqxJBUJ`U;FgJK%52!28p8alWA%qzjhyf1Th>)(m9Xgo_h1uRW=fep1R0$rkA=%Ux2^75+%`C#saJ1WT00kBT?eC}qA?cIqpP71=A$A<c*~9zvDoWY=_OiZo<qy*AIOPs)0s_%Dd%Ee?URYE`b8s42fcACD}qV%Iu2!x|H4>J4aDd~J?M&5YVp(zImE`r0-t(m=)e@iaK%x<FMi^ceA(0+4$3eSFZi(q;QZV(if-(Pi4LA+-LL7Kfb3AlKMw)ziOdR}%{}$Ty$yR*M$NtP8*GRx5a*rd?|8|Is=E-hkTA7gGTxy>A?QmMZA!z0xzFI_B?LF)iTW-HOPMe6Yq@~xhe1LJ+GCgYpCl_HI=Y)PQDw(KKm#H)(wbvaQeNB-fc#&f)^uSP3Ig&{(JB}a<iazY|4^~>_O#6KzoHXRT+(~ZY|ud@r-pwVx`xx-c&vYc*av4$55Bb*5)}leOudu3qm)4>@o6A3*#a+sh-MbX?|T3EBZrF!svKprAg+9x5DMJfXehQD!jI=$F+^7thIX$*^^kzH4rvCWDYq%+NdW2Y;Auw9dDmumSYoO`i|U0(<Tx@*%&^aS8qtJq^=U<wkys3jf&!Q-Z?y%~R8*rt>bWDf)K060V-zJTfUS8r#mUfmxd6n~^isKQ`6?+si7<c;ag0&P6Pu7uvchUeKNf=JW^luA(PL|I6&iqS|1`vXc^6q*M<@to$CP?esjqSbDxQjV+OrAPIvcFQ0BovJDg&5eS+zNgSf&31rm05Rs@kqo1u6B)97i{w8f`0&YO?`yKQ&Y8ee+D6(HvZ316jR~Eptt7XoWx1+i9c?2pO@{oq;l5uUKh6KE<P^Y%q~#Y+8XFy96v7;T3B>e7i>)3@BYLe>-Z?yHb+(o(Ucc{I<po&$s>q5h^RI;PZ$|kCGVA@9xJRQ?^a#NHnRU7A37{<P8mw%tc}4>axDrv7Q$|il$f1+IU$=u1gp3dlTev_#gI&O;k}{=($;<e{Q+UlJneH6^U<3UJr{g=s}h5f^HnoB-4Rg=@}o?-pL2fws;4?R)>$<)KFesV*-%G&R6z9M86xD`EC?wIC%PeFVOtV6qlznkS1~a7zJmH`jKShl%Fv7w}wCyt(IWD#f$WDf>^(`7O%DPcVkCnKN7b?n$j4MSkU?gI^i%6Kif-G<PhwZzZ<|jnf8(Cl#HG;FAV4;C}RWI;|o^<2z-)qKK=z@m~OUE-djPSg5Tdl06VLf5E>~i(53v*bcp8RlTfOd*LzD^0$&*r>vW%$Zz<)>pa-?&n4Boy%_;VtNVJ8n4FlUWvzGEh)z9+XlJw(zA(r4}7MAH;=O^sediufjD(D9=fd+INk26*d9sQgcB2bEXD~DO}rUIZGAY%vdug<2p7((sxwGvJtZhgwlo;Cpg)s{f{j!$L|5QVBPz40jGV*+zn0sRRk!b$?>H~uk+NYQV;3SVrJ9R`3-%Ofy~BY9f7A=*Hw2H|uF)ldU^%mGyh5LXf(>hN}-lSZ~fNG~##(HP<4sc4=o76nHjB+2%67=KNYvFdI9fF~F9R;3!d`YFky5a*}BH$`ey1o8LTX3;jD^s_4nDz-yAcm2p;bHfo~jjWxw-*LOZZV4`)l%>rCA`{)0PO@^VjjfPklme)uLb?T&b)sNT6KWSf*Zha=vyAkmM^We(kNEMq`)6=-%`K#<t&2ZMLZv#P5!f4onGtuqHS<l3An4GAFJ5Q{v6e=6r0i?6YS&L*YN#CtKh<dB2CxZ{0<b}EQIaHPKuh|wBb0i}8g({UQ<dQHwjMrySRgEMgbJ4ySK}O&Wg5nO7Uy%}Vx%$^NJEJEf{F1(*`Dq}Se8Fq%vQk4&6X$!6kP~uvApBbI5;(h?CiZuY_*zzzDCDg;*`>&xTe@Zp!Im)BjVxg+W83z;Ww0;oFb~5q9QYD^JYX1b71QT@xU+&o?u>iqc%%A2|smL@CA7T2wS9s3r}G`<^3?=$x*%5je*AYX2Xn*r_&rx0h*Nou_j}XCj%arpP|0Xf<rN+Sg~m&I_uy{EY&aD1_-MXId*bKu#EEP-<}3%&cIM0u>9sPGQ5P12|uV&DiIK_4=$kahPjOp=%b!Z0GMdZAHlsgBwSAO%qi`nPAIj2YFLDC>c~s}YE#XT5F&e>P`-uzmhGWFqCkL$5`(yuCgO|4kH%MT;(IX>c<vm;;!dV>&0vz93)8|>jxQpKbwWcw>+*px98nv-TU5YR=f6PRe0>b8!+-D?r)-#oUq4WgV!W_?vXB{bj}wZs+%*)b;p$fq|K%eXBjuuPW<ankZeiH2*(*G;sk35h+ATr$Bd+ay1lh<;9OhBc?ktiHQZSA$55J5a{MEM{#_*3k?DyM|WmI-$6a?z}K#lDIk``~9h9nos(6|aBmZ{O+lMLdZz=6l};|BSzIa@adaod|^bT8!9oX!1-J|DCF*f^*iym)R=pMB22WQzMkD!;@d_qBv;Z7-0Z#`b((Jjr_5=AWTpUDLoc-bu`_qSPRGUzO9~|8Z^wgIpF{j=ae&+hIbEiod_n1NTdGUN%P+^*!>GG45Ar0noZVZbNayu>WYby_Uy-{L}&JMbG~wtB4*oAjBnd@z{m;)x-N-_n5idG3uhcV3_FQ>>8_(tit2jNe9YLQJd=#O-!Xl3yWG+BkCF#+K{t88El~%wW}z)fTumN^vb>kZT@xKdkg{;L2vOHtUynA_Q-3u-YJnJk2`+yDs75S&V&Y+`Y3~Xouey>I3H@Q2KhQ@fK}5eyk7}4d`t;%xq1*sXuZpQ9IzCvLY-UFWqc5@=F2T$h)=fg*Fmuza}tnF3`Bk}@Gt6du35Ssz&sj;-$6A3ou7&`rW_@SX@z<KSaUe#lDXLjsZc767C&SrfUW+7ZK}E2-c+0)EnDSIgp7^WdR~ZO4*()-Sh}1(OV{RR7@@rptwg;LP(&D@A9m#Tl|+f37hVg~(O3&)ICE~6GeUcqABfmwu|ymqUDLk@%Mk7SIxm(fB#=v51>S`XulgXsE+TX-EE$H(Y1Puq;B1y_hJn6yU;puPP^)YA*qZcB%~nv}322V&+H{7Q+vXe<hCDS=0}=Y_$*z|;wx}O<K_|4ED9;AJ9GLB5QaUfCB0pym$}Xu3`XM-L{5F3_tS(k;!4pk>r1rccGJZvN#D8$hM7K^~4yI68Y)eqrx7?#}-R8J~Dmh<2Laa6}dwv(WaNrkQkw5+o3Mu*1ob#{vIkXU8WqI^y1WI!SKsX>vHEjS45D*MNfW8@%-QHH&?e}mh{l;ciWPRWFecx4IDEB7q@yhO<Ql|8lwA5dUJs<!S90tt;5Cj4Q7-k3rgerLu4i3M-5B|`UK`MBB>HiE3u)#s$HFWxurN4*s#m5|>pqeHOn99_y|0hTKoKt_W=X4yQe2$_re*i{kK<LO!r;JTK&c_IqfCp}3XaP6&Yu`9~zB_OKGUeuxZiJ@C2O&cUyvFfizX1wxXn+n-fZ+nlE+ey~EhmJ0PVdRF!G~1BXUO2N@SwNj==Nnp6>-lQrCSW$d<_pjc_n{a_z*^Sicv`AT8mcf>d5FZQs@e=0R1JLyDIt}KIh%_CWPOR(zZ3Gq46l)sIi_uLol^22cW~H9T$a5_vg05hkp{z7`wgUH{1EW559wuLI*~GGJy7XZiZqD(&wc3q>QB<rDDif3Y|};=*yGFIyfxp8WqI{@rO8-4;)|91_sGc9d@mVk)guE+>eZPT+f}W;!EpG#KC5}+N&>&FVm#<W%=@$I|AMRL+jGhv~tGS^!@p+=O!VCIvJ%onLTxHR8B~F7v#rn`I40KMuyQO(iUMxM%2&d_nMLyGQYzErT(xzI#p-~j}K-n=yaos3idu1=)(gqZ3>r8Z%^50WTE_7Y?-D>G#@kim_C2DzI#2gS1l}8jElkrN!^`SJU_{iKFs+TzHe6X=0}x&%#JDVGgGuvKq?lb0{i5KygCX^DT7?_1y)#ZJ{GY?@p8)P4`KU%%jxU#wevek9gFXr@c}UN?!*b_LX_~|fj<4&X=vaF=y5J6JO>2^hbbYAkiR31uJCeyJ}Em0%?=<aumB&#aK1>N9d1)7cT&mx-u!Yqx=(M@;hYirf>SP(PJJI-PpY7BJ$?~J74ASwEVe;<ge>Dn3L`TaFOQs5Xhhwcie)wLd#l**wv{OQ!h;9Y+r3;+Qs^-Dt_pwl>A1UlW0cY8>!r?%iP#sjnvV)h-%T7A`BLj_ji}qO8_dRot{BWD0|BXHo=3ulkAXToyoZN>piSeX?-CaGqV@l_HRxXys0h}A(X|&F%Va*Tcu|qcMPlw!+d*mNin=w=nsdqd=9Ikl`9nu%-xg5CXI3f7J-^&tz1-`;L$p4sMV*Ye!e@OtFZ9@GF*oD<XDxTfls9$?FJi>r1>=Zz5{9K^5lQAMVprpu&Jhodh=^#wG)7|Lc6{H*>|~4sm_}IOZ%P+rJFt9}p=UR2sn9-`M+Sy&fQ}oC3kch=CUd7ounNmC!Nan!uuxLBii%40pwwnw$h;!#jg&VnKavazPgvhdEG~R|S@N)UCLWWG-|+RDE}~c}nBihk@(9P|$gp=)5%t6E1hMxRo!fN3k<8g}-XjsaT1&U-eU$g!d$770;cRSVB9Y}4ohm!^ZKD`_EnCE~u@Yalre>KgQ=4tWO_RjsftqP_R8{Gu<(R8oK|2}YY@`SWK@=Yl1hMbmM^>`fu|*#<$gS$L69fUcv5$5m>Uo}r?xmxOadZ;4i~ACYXMv|a72`v;1gIPqejzGQ>c9^?r9V&#ac#_MgPnju^4qoGV_`oBXQOdkrEjJhSO^c4sYoc$&5ul!RaBBjg0_9~JsN4rN`R=pFo0%P*RHjXX~edt@SvC&%xp#t_Akf;UBUNc<1igZ%LDRoIyEvOoK`2E&BkLHHtbhy93d9FEVkkh&c5b|BRA4=kQa0sP4uBU9vd1G3!ysjY-TfUS@h<!U#g?S0^#%4h?}XLOqHD7Pz!2w{-4q&V>9+~IMGJ2%|aHm5y3c00>m2|OR3Zvz(!^gfFuE;!l<u=?aC)5JLUQq!br5D*9=Iaf;n8uvBT0~d8?nwgN=-W*5c<>dy;FE+8AXeC@oW^jioFOLz3Ve4u`Y8iF{(ciF#tZiFk_M^fae6hqIb3-n4G!>mU>PZuqo4HJ%Kys17E-4(3j=ad%ZIJd??I$2w=dve#ZmM6tE2Ss)hC#MTI5+nB^*By{Rx*hD3>B)uXPEsr8~7`;RFNQqUSjVe*OHpzy>#l_nT2%`nSFc>B2wP0i>JISaUjt<A}MMND#UhGH$(T-hR?zmfvOeaBW!&Ix7i&iU!=75R2v^L=cfLUlQ`Qmp=U?}gTKrmL?G>nLX0dbZ`?t-<c!*3HHYMn?(Slp|%Hf7qDU2nO(9_tXZ^>iT&Lahl9m4&bo0g)<~y)45%m9}e5rZr6zYi5$~-E1BxC-d0(ZoAgTiuh9Q`0_v`)Q`(vcDg8{l*EzMDuW)>xLVRX6`@cw$ArU~&vi^(S;g}<>rt<tRWv3SRasysWx<%H2|5hcQ`tPbwK)yCc~fiUaF!vhH<k5RdXf6UnG!5j6gTMQ30|!rK){R4unR0`Bw%^(k#LoAJ5z9Kf=s%e#9AR#k(L0l7XY|KlYwx6u&P1~P#N|@0VA<11DG@8Gcqoh$z@}k*U~uOzxVn_=~yoBQs(sx@^0Y&$^2TO;aP#3)Bdm(9Q?hZ!<Ujqm4jJ@=2oE05=wsPcKVv`_hrF<=T!2O5jnfYRNUFVZ9@lR^hl>`ru5&1IXZKLB;Jx<?5<5L*s=H@U3~4`Oxre(_3Yjc=l??sdal(_htR<Yos`eb7*Tnz7r1~45FAi&aHh56YKmVk6rJ^>)&Ud+3<)SaMAsi350HQYv%#abWar7ye>d(o1rpG^>6DQ^59j2~5v{7_@uk*+5h?OK?GgcxYUW%Rhr_wBwdqOwSygCyjks~!-HBvYH`7JXarCZN_w1-~^kiEL))$Fr+qIITgX%4f)o2T?H*c%DqK<RM*p{v6J<AfsCc9dsCUG96Euqx=$kJsm@j|K3tDLuhq%M180-bs&^(iaisnBcK&eJg?BV(dj{R{om@u(R)sTuFl=iXKmUF1CnlgaawtD#UJLnhA=&9m6?lG2J!QqR*8PAIliU54RhH(Bg<GMPTvspmVMo;#fVwx(T$MtNf5fseP@oX;8Z-wNN_Hdo%GbiSjDs=%?R3l2oVHcJuJ)y&rWN3U7r$mN2etcXR@X1euI(DrE!+CB?mI}ISqZ}LQc@+k=2S`27V8&u0OPt<#r^Xg_z7F(5dw2l}xG&E+Uq0#ITwI`#dD%*yMt!piICyTcoi=9BvwU=3U&5kowVhl+FvM?$X62^nbh4)p??8`W|93I<wz|lOWsY7WLOeUPRn-<liYP&hbmR5@|HQ1;Lb6J=5K(W=4)zR_5!o$L%epqxYAPWnNr&Yw#x$JT-Yc;3fvG{RYaGh61oi*1ppmm|>C<kn1+xRFA(=Hdst8vj(^`6~$Gz6lemu<1-E~~+EEXdAHR8D<3wsP#VIGhPpHx`LyW1oH=tDRr#J}hC((#I^JV`1?;1cX(QsvO~!X$!h*yC{fYU*vkBcvdeop#Zd&^FNdSaipc^%}1{H*dsKm2(xpMRwqw+w$%NuNl%;p{5u(09bcrm?RHPsj2DDbtPcSbN{K?xSA&gPe&-f}p1Pil*7FyMR#TDW896?OQp3njYRXbH7Aw1{C^{Br1hQ;vEx3=}VygXwL~S_{u|Z8A&$Fo7=qI-`gi%K0^A7$?w3+R?x274r^EiLoWn{q_SxtIVEMmdb)^v~`s}@ls2b7NWWAYIr3Z*{LakI2s)v1)L6K&5d%7{ZZ)jNw=){2l>>co0S7Q}%po~0m5X*7w)QChu2c9Y8WS%M@W34Z9X>{GSE*Gwj?SyIo!-bI2me!*FeTquSIQ%8!-Gg+`8>IJ!JG*RuH(vluz#%wJZWxO{zf?4mRwNZLExiw8pMK!}X(`?%&4rRhjYca*5Gt5R5N?S~YOOakj<0zNO?&VS`&*gHtwB<x>BBF~{XWDQgELa7jY<lN40peXlxY}*B$9bDoRa+KUD~BT5Xs`*6XYE=Ot)ikxK@q*mHq@?-#`U>eE|-U6w^?#PJs`U1CMZD?^`k$Mk-A|uOd=*vXI6$`5t)p;g}>-p&n;%bC?gSVy@Nz%^C3HZt!oHElACC}$p~((`O$N>>H<HqqEk|i(h|tc6@yH)V=>N1In=YDAgfI%h*csJEKN8`0z{Q2psEu~()B@D_2c8CHpS{gm;A_`VmV#?s0e84^B5Ec;L4N+Q$HFC&`2aitsK2*irT41MUxgm`8-Fx(|T7|$HTo^r-=oFBbts?6xlVYm?UzOz||3}(W1PC@u1F@4AX2yni{bg2?;Wl!WRC3(_nzlISmZTBoPr<{#rk$TTSHen5voyR4ooJ0;p<O90G&_4lG{^h4NG)cgGllj#7yT%NHFR^5pn#J@uV#|3N$a$r~NgeqcvH8o6U{fqbAi{XNCni=_c8q%Lx&j<yAiFi|0y%3ev%B|v0oB2`lzY-c5{)_e`yvdku(PHdOHFQubC{Yj?rQFl+f*&{>hri9T&cg_AHbaXy{?g-`g1?;EJ)dxXKlCa#dyPXF;4AkDQ`O*0vCDVOx{)6zFM)`92UrsuiXD@|RzVDw2G(-C2Kiw&#%NUs{Ljn+VB<!aUHqVVza*Pkc7iIstgz^1*mkJFqL{KPB0f%>a7aJEI5`VBk=_=IW8bGKx2T33@+$^vF!@<vn;NB6KcAVV(lEz0J__l6>2aS#gw&Sr=jc9gBXe<y>(Ih}9AOMB3+dz|a<bVS(1uSGXo=&YbL!#D*3IYRgWH@L@a2z-)WI;5ZtyETtaILGM7JSX-tM_E|;9SfD0}j+FW(ff#NY<1N1Ho;=x!hFJju3n^1JxLty)7iXz1bn0uhU-LPY2<;^PIk|8PWjn`v)}=^!bz;hVNheSm6l2x8wfMj<EC4+fN9gJ9X{YE5_8}INc&3AbjO1Kmmtw#`v$_^Y|EYygWPdsW+?)q4S^3{jRyg5U$HPqhv@wvgG!LQ!aZ`e$Y1?4<?lho6dzEU*!JSvA^l#hciaX?vY=dvRT8l-@eZ`m;L?oCu5Y5&i<G1o1bH)8-B}&%d{KDpZ)V+<oTX#*-v_ubW_1d+079`2jAnPP{PRZJqi2&>5LzD(n+CvWcknE*ZJd<{jXO}D8Kt>l-%zr%SZd)be5nKE>ouLrc<AgUF`P9&&w~RoXb-B^Vo-SN_X}MWlzk8NA3CF?mfnKzDW1D9bldZy`AV_flhnJ`OfYf(w>g%M72N)3)CAn_4)18DI}wW@!k9RWLY<rNv&I(T1e&KY^X(8i?9~KaV!oMG0~w>FB{I2heSXQi7N6uX=7#9O(YQ2>qq3=sum6nr^DTgQkstUEvG>T1<|XJcWG!`)}&*i17eui-G_stql3d?t8D_fu*z}iU^PlO|FKeYWAEEqKLWBQsC1X<J(~dl1OOzXKmZ^fl8prNfH)kdaT;hJv|$L;iqItVXe}NV(IjITYKStVhyV<X00000xWstD8;bGM{DQeZ<2}fnl7RQ|4nj&Ani2-obSQHRmRmS-Rzd^{cKOaVDahLpsx37{6~`odP+R3Hg+u57dOp}l(*25ZfWX>0CzS#`VSGT(Z@{fvONT(t|6Qs2XO^|r))qTLQWg0a5#M!H&wP=MJ__wWsNAs5-m2MQ8OcA>zn<yn(sj>@i)l~UiE7Yj1e|FztlWA{nIt-s7Zp&1s0a%l#P1dm1u4^_NB_7CRCdyX64)6jy7iy1-aqE>>!&MH+K0el(DQt^!0>QSnNQvLR$<xVyCfX8E<1w0#>wdHREv!1w6K!Snn~_Rdt=3@+?g*<oA_djCFgLZi0>gu6L3M=Bw{2hiRW2byaLDVm4~$0dAH%Iz1i<HqS(uh47v`jV8~$aAH1~d{+C*Wog-LHPE2V9ECFwCl@AUSVG9Pt&Eg&TNHS~w^_%qFv6+Wy`^uuNBMQyV&`_x}R#G}TKjwJ>af|byOocRBa&tP^M(U3L7%UvyPmuCHPfy#Oh+@}<<-Fz=3O=U5C_MRlpRFD|%E4yc6;23rA_>HZ1}>xmV1&n-AO~AgnWZ`1<mScqe(<X#TOr-tdNRWCQu#7})E=y?&io^Wj~Nhy6i~xYl)(AESG=4zEC%L%`MMU~nKHxf92vbe_HYXN<VvS5T3Ik|-W2O-|JA^9KOS<A*x3>F_<1UD93Y^f>)PGGIV-WTpGXwhjee6)nM_FH{CIKw?r>2{&0H8e5o_Wu*%Rp@yR=+VSkW1Zx#UhBtCAEDP(jvSj!WjO@prc1T&4UZXzMupemqqtXUHCgnPNB)@P25R1*Gq@+go=+>rJ;q0J9swlCoOwo%6+l^=H7gf<6fdYopzCXghKRyk8wq{e<WKJizP}mO4Q~;ih2O`pl~ezKm@{;4wmHhw1>x(Mu&e@DnjNEj{fys$94AlGFW_ra6-h8u=W&fuEq|bcpCK2?bXwvmql_%Z;DTjNEzB7p=s50`fyS4m6|*#4YIzba9%|hCH}}p~wk~Uswkdk}@@NLZ2!~F-2!nX!{xC6rP@RwiXEf32nVbLVFxD&bCb#`Sy%Q725xviFU1TY{-+napneSF;Ej&w6M0>e->R{IQ%IuM#P-QF;vr4=4+Th;+LwRZ>p%BRTs~rzL8)lvcyACjNV9dZk@po>>kUpu}xS6xcN~h{6f@r+S=4%(}zMZXm;EdZb5C8-^%ucsT167D`>Rg8$-%KM5Q%Q*AV@Uhg-veE|U=tX-UBq9gFE0rdzX0H(w7MPx#};usoeDR$`R~7^NGF)fh$PhWUX{8DSNOg&TPqwgEU*pa~7AdSUg9E~KhPwA|flA`+bY>z3?Q@{(7e8PuN%0E=>%b-O`DNomI${6J{wmUJ!xq`<3AB^3{s7i2erQc6Z|E+CIqhkshxsz?m$azfR8sL{Zs>n_q-p9^UafM_|26=cr!mgLe;JEOF^8dstxP?~JiGEn(&!^vWhua46jX$F0X9^{xtt0Ef;=MVBy>vF&@jPIg2ESG#gii{KM5M4Eiw_+9|kw#-mmFc5W2cdGB<D5KqEPv_W{7UB3<5S3w7>9YC398lfw>~e8yw69v2B@M<-x<~y*J8n#e|FFdmXhnlWcW$?0b}3w70}?JR3iDCz*b@B^xP)XAfE8fK%UGbTrCcXXLPe>P)fR!PpjKrs6~W=&wrKm6&x|cEDlT>YttOA6YUp-yo^Y5G$N_UfcGzB=0HzVp>8O=!jMjDISNh-pds(<^(?(X?l(lysJ`4qL$G<2BGX@`Fu%k08-4&1&pl}`XE`2sYbOgC4al+yO?GcFfJkiL8&v$dK|!@g2qO3IZmZGaG}tb4d~a=&Uv6>B>XKl%T}qsC+>u``BhR^cUuEgtjOfwtTUSK5F@x)yd&AW`)G6YJri$#FbNrkl0vs=Z!_{L#VkZB>;V?5?87-Gsevs1XiB3%EYA;_3R@4Eun?+T!uE813%bJU!RuEClNxyCmE!5I!p`yCT&`mI+1Yb{VM@S~L>WVh$=IWi3KieFpv`E0Of88*~70j+s)d13=Qrppt4ND~LlrSn939Zf<W?pc?Bqq8jqyvJTl@(lOVYnuO!O8~|ay$=%px`%nNq=9ey4rQ|0naPmk*5uyYyOcC7ti+`tOl_44~t#ydj^|y9lCjCBm-v^>24C0rWdqUSUE!3p-eE(N*iNiI|Bh;EXpbm&$a9ACNlR-^kw9aEZo+o%)hr&=u~)JD#!?@`XYb1W6_N#C0tM3xN|J>&5L-G6QS9^>ki<EpCY2ljRN-&QV2jYW_*3FvsHq^NEU4+q1P#y)GvWB^>**80W3HeC*{ra+y@K$C+@(UGd^@Tn}Lk&$jpv=Wkz9zR|%1&Da%W<Z;Ii#Lu2)==X#a0no$MPaoc1}9xgB>I1zssG(=MqKGK#rGU|#$Yc&vi<WM2fT$B(?n$oj6N?4&zp%0mTFjjbGbdl;8VVZ4C)se=lh%uEz)t@F&mdgc9t<sCsch;82CrflohAUt+TW7A#drP4Rmd|-e32xD-VFjKcG0Bo3ZI0)AXRj*x!;?e?J~$p9WC(MWavh6kIqKdb7+FX+&bW?ckXZuTaRPPdcK9i%A4HT0@z;CIxb>lC^*OuEYfuOK7_d74VD}<lFOh=hZM_uw)0oom@NfjG4k$w;66MGo83-Q;y7_fH6Yn6jEv)4YE%K<qDbbu>wT-&;Ksvc$=zT>LEGCuYf{-w`1jdO7VF%9C!V$`Cp7dAGVOI>ZPmirdxZ;GJozP^Zn!7G6L)h{S^Zj-pCNVLWnM!xMrkVbGkU`Sq3ufT7U^3Db)eigZ&Ot9uiK=t+d4e(tMk|2+Y*KfOcYjQP9L>QN=bOiiS?fbV=1YJm9*!bIkkqHUf$$gckVeuc`{kh_>J*IjizsfKR1-+e8OPq8=SVy?WU&-!pP@k)&cX%2GIhm^pX9%VeK%&+%&k&80+ZCec_3FnxAsUHsbR?7-U6BGArAVhZ~~@dOfM7Z18b~ewARA{^Md^3s;^<+omk5%6D`4w)9(HD_K4@euNIES4%fHn3DHuWfcFEpXys$?Pnljq0|aqE3E7Nne+$!wi4Fi<)N4k2uYIVhOOsoHo5*I~*M|imrRl`y7K&>*!n=*bx_G5cxdUZ73)v>r_s~<VF~nd;qALqQS9~iVUQEW)Ro+KnzrLv#h9NDtcxJ<(pe}62fgsmIg%ZesGFej!y3+U;KiPk#?s=4whw;kYTxUHZ+YOMXA-5`}p2M|mL@*7cv=nxqJR!3{%c2B{I9b%>!UWFD?p^SxTp+};BSJmCRk>!)QlND<l2~Ntz9|JhL;GugWYJ%{h=pD2ZOtAtxbxzTf#sDX8AJXgGWN=jKgPO?DjnlSlu=_0_PX$RlVhM#79jVu^g#63rB=s>Xrlu;WLEQN*~25t0BN7<Y;|J8tqN7$_S2;$O610C%RkeI`e$c#E1%=XO)qd$>E4R@wExUcFWEUimyVwt0L9hK9<U$kZjlEll7<J(Bav}z1Xj>u+Oy{=dH7X56{PmZxM1!yxBfmudVZCHw>TtUKj$3DdKeJNWPQ6@Vgb~#RH@oX?Y#!B@(-WoR!C4)fJ-X`#$SeoO)q>0hahgy>-40h1;>=zn4dSpg$lkx5Do=Ejc1IDl^?Or(5#~+yxG@)z98ET-H9MkuiqM2f()-^Bkg(?j_43E91mPU<o;;(`oq#fB}@unA{+)1k^mc_O|Vuh6AoCM_wa6N*n`+>bqrK0O3PC*O!rAQC&*E3EGPfrQ~5(>&A?`SL@GWE*;4HF-8XSTIS^S;keW8Ag;n*P!;hJ?HW70^+2Cp>({z&qY`fvr4#zUt$1$~Sod-X7nkj~PB#`?)`oW8uX95dH_GQ$r<EN<%(;1F%*1!|d7IT_KhWH&~yor+pfrXSd&@=~+*ylR_p7r(GbebF-oIDU{Z88EDBxJ^<YcpoA-)Ev-t$#=>XMmeCA;XlPYh1Cu?L=%NnI3pCl||d6%fujXMJof7>d|>0dgZ-Y{LHAT7$OFBSe|9Ea?Dhx$zmT~E?}0>Bl|VXG3BCDwQe}F4c3_wXap~YB)^R4rzWTPZCpXCPa}{N;~@K+h{QT8CR@qvj#m8a0!Ti?7DsQ|QIT$lIcpC`axly1{MdKU%bwC5dtlK}>L*4`-Y5-s+!4*mW;1s2E!|%emLFz;GcSi>HTeyR%KsMq6~SjB*kf=0i9(=d+*9aK>zN~h(!=DUI#@D82Z_=IxMbTEskmOr2T>OyfeIF;H(l$*<!RZ@>{SO5Uz0j`2hPD&ybl$}yUgMI(3njVtmlrc@qo?iA`=P-hKVDY-rb?JBBtdhD=DTngrmjLWcyg4XOr*0!J-7on*#A+lR<+Yis*aiK3ldRNA^+Tf%x}E`=F9p>*TuT2_75=HAG$wRUgKsKlKz^IaL8pZQMa!>Ep&#hpOy>#{}h5$QiosAe8k-vjFsz!l+iYDSRW?(jx*t1jH-<07=<vCA$PaPq}S{nFw5vq?KAwsI3$Dh_4puxHYzzaa!1A4-S<<nVwbtw)*v>teX2BE-hb54gEEb#CRL3*Lv#wtqgVqj(kk;GVyePF<dH90wBHw_x?DJ+T{xcZ-s>T`pS3|X@jP7CilaETK!PRj;_Z8P)|=eB|jk4Q^yg`S(^=F)^h#*Yx3Y45--BEfJj_xuA~tuk2$$KLDaQerqPMqdENYph6_77(WC7=g_LSwwgUr9BVC@+1<X{0<Lx#{2=Ms<Kr)tz?HH@^?^gUkUotX}PiWOW9@mNmV-O2DA+L`Zm;EdKBkV^{z;4Mino3nQAaS}ZU5_U?z)H<)0o4pklh~xje<+n1549T|It5RBTp=gj_N=>%#n=TkT%hu;9hIh3R3-fanRFDD$)TyfbLS7;((-j_RAUQ2?S-wTK^3EwdGeZVbKrn2v0mcVn3b1+oj*wW#Fj+1YBZmoohsRgl&#f?ceX|K<Ax1NftUg4L?aHe6|@mqG*cELLsAXJ8i|6Mmhiq9GO^ta21~LrNH7Z=&<JDW*YD_>H*K5{J+?h0c}n`}(UHJhyBp<yOwnlU371$(qp&+8f4+K`qJo!WY5J;jcKX&7&Dq6<xcJoXTiRXp-SaqeZl~X>b}Iet`i=Gh+ehx5?G9ot7!LDiZwKOCk`Yg7Fo<bYZ1gTsG3KJ&SVl-f_2&0@fRm8k{5_Lm7?l{R*Hdv;dYIF-`t*7P3ElSZJlnVutCOYVZ%h)<TZOptpjWy+@N=wNWD#c=IvHs}fq3GSQB`4;CjxFq8ozUnii0Exgl{mqU-{Le2&`6Oe{IMzqI6Va_PG>p%-Lf|YS?=!Z@DAz5=FwpI@z$4Y)}Cu7Aq2ISQa1Hi#j-=2)Q><mO!gP@0NkRqLl9)qe(?lB^E5uj)yBk<4mT}p7U}X(T=LpP-3xeEzM$W+99dD-mK|{_Dm<;d_c%WZnV}GG3Sh&H94YlR5U3F5Iy3PZn|+t=_CH>WSMT)qYHlei<!e5g%;^JK)DfJ>sxlWV0AG3dIBoo6#HgUO&F2Vd<xv5p~p49QyDAC3JKYdM*d8Nfh`WJM~1bzvND%Z<&_=DWflkmxF3mZGP|t&VCFcGO{Ks|KbIwQ6%BKckfLNi#R{xO=RNhgog*tM3|X4PMI>>H@TF2Wej-{m1jz%%C~!J`n}^z=h`+plzLhqLm2*`bmoquByiAE01hXK&Y9hp^I4(Hh^t})g4t#;~!tP<afl*qK#2c_B+l|v<W_G0k6Tw>5c_r6z!)DX?`S*ApHFxuzVX%4{Ad?RnpK%@kU<1R3w9Rn?7jNu&3EyS2u=!fl!df$6+X{pda%%+nqU*L;_@`MPHsoBW4NQoPkbhGP&%aV8X6jay6);hGqaazWn;Ti~>r74VAefo75f-%xZw7oRa0r659wvXRS>WHwxbB-0_qWtY#wKg7dbL6Y2o-3+M-}B|O~@lOqBERFpwrgy)NOEw>zADyrOcKovwiG~3c&<m+*FQ#Y*pNWFHrV_o?FAS@}4V#y5*K&m3)xD%Tk&vpIDA4Lyek9)_yvER<*lrrtAOI_Y$+R4mh+W<-ZBK<-+ZKB(7PmSqgwF8yy1jlynewgU^!^98h#!K$6?isg)l*SL1apDH8<UTq}Y*R8!%xX)-yvSIA|OFaq9&#I~fv6MogY`u=07i&X+2!)0hCKc(2*@LF9_3|l>i^wM2xV27QE1KW}H2ONhjTcKX-)t%~y6k-2148j)RzJ+4KXyyVG{Op~=pxE>l@vGMbD>Z5tOhv4UHPjj*k69#+lPrKZ!04%d*(x3D{f`?xO$&sTHv8Po|JISXxmHEF#WLIHaj>RFMITJI#jCjpkZNiOw}lSRo?u+5U|<b<Hd|~9WpQqyor3#V;A#}a@G-M4)C;8yYqcYNcexWsj%D}AcefVDrLmz!-UYIm_es{?zj(X|6~_(~u{manOH~6x=~ys>nzThM2ua4$-e(#e90Mp(*(>|YtW5-Ajuz8x5u!1xTq^HV4nS4S*o-KCpCVSMKuKo@69d-~Y(}fLi_GQ#dL7_AQ%A08t53z9yAH5oOr|!QKmi3w7Fgf1OL>Z?cNKcJLMnqJ|6x33{9?QzW<Ea9rEn9)r2HL;*S>;V{kw-0K*&7}UgE4&I`_m@1wE*+G&(67N%aIldBGg_7v<an{4Od>fOyUW4(#Cm$r62mmZi0)0RiqH0u_7*cVC(Ebog=c+t`pL=jR$*P2Mkq=V_|PDerOg%s>hios0r6n~i}~&8QzFfZ@>R#*Nb%-_u4UJeyaTCE!+HxHp=>{_tmjDGx`fO*AL3w9wbeUbZg@SftRM#WJTNH(3mSN=Krd?1&4Aac<>iMqy~D#jHLc|6*Ym-~mz=Mi6vfdb=$p|KHln56l4I^}B$A5c=x3E=QkR`dxplz=K)uFob5KEz6%pZB&G&@UFbOEdtRJaW5czx%<r3PT|WUMo%vl+lU!sNO~tkwrJg+Q`su%{`<{qg%~a*;FsUTEw0uKZv6^AS2&gLHWNREX%Ik3U{Chh4dT7h_171#WjJE>p1U*eJZ+Rr@wu)a;1r3;yF=-QA(}*bQk2CSZOqo{H!NVWZg{9r_Q6dro0zPAyvc7f>a*P23~&dNmNux`$%!T6g*HEs(EZoZGAWr{rLb^XanuHi$;4ezu?XlC4Tq<1p`0NN;~w<Lk1B$&#Tpum*={n3NL{9-fwFA8;*~Xcv?#NsE?;w18;JpFG1oB^Y{E-1=5Dbygzbi>7j};$`;WIiM5Ys-9}vVt0%6Tq336}res)bW(Dd&hRwK$vfbyzOIZ0|`L!LvP@TIfUVk?qhUjUs$_gwEQL_f<;L{pU&S`3hQGO_9h7KIrqit7VCx2UaTn3htDf;IwZ7XBW)+G!i=I%3eSB6oOb<>6!z{$<HnUPfRh0?Xrp;{7Lw#SBf16iBUFe2>*aR<)dj+F_p~xLTTDqtQwl>!bz4CP=y1lbsi#ZlPN2sZ){%8eetMI<XwuW?rR?w%U}V3Ltpjpt9My=M3rwnYjZV$(-^rsGaEBN7OV?z>HQxwG<%;NOEnbxndMG9HmtSPFY0mx5G{n*TP4PfyZtllsM?hUNP|-0Vy07rSoxF-h)>@S3b;hhb6w%#eq+ZFo6tqLe`p6a-xnI*v8(D7<?JUFa~^mdJyP6t2_NqEaz~|v;ZE$nlgyb_SD4Uj97uk-Ns_fT>9I59*CCU)gd}GB9n8SV8xdlVC!apq@1*fwah%G?LxCfh11OsRy6TP`Js7JD&pnUnOk@O;18UW3xJ1O`qvj148|XbXd%Q*3cBJ%uf6`Q|3U3b;BX>Kkrf+Xv?nUOAR{@r@_3t-ZtZ`MYZ-nhB=o&P(2`<MQf|kwo6PJMxWAY<q4#Yv=_L-Xi52r@;(s+YF@mVvo%91+;N-O6einjU`8q=4_VT)-hbY3Ti_I1F>0vghr(kMMOVhtJ#7JI{5`HqVDs|u)uy6yd(8fpS-{`~_2GHXo=ZYLE8L$r<vh6)#cHWjt&dQ^=fL#NQl0H%%oe^}z2@>0naOG~zxC9Kz(^;K_>PYgI^kdS*I1fk*plcb%FgFM19ozfy_3HB&XwE%l`5`LfyPf0ptq$4N@E1kWA}p4M=*sVfROB`B;6WVM2hYHG_QLEjhVGr{7<U?wx^Yoi{SSp!_6qm9dQCf%ccuwjj0yop3SQUCLPziW4t;}*DYeg#0&5-;m@tnqbp^{c(ow5VFUj#3Q;W=Dso)2iNfGnPRs7JeNpo2<IGe7HyqEfRErg#}mnd*nC3l?-`-ty1)}-faZe&u)2}ka=9S?%<&6y=Tm(<(_;80~e(f52RPpQ5)%8NTZJR0eUgHVwLM2LEg`%%YG+Us2O#66@4YtrnV&JTQVj3iZFu_vblhK_gxDB`2(<%;cdDNl}-{L1l-X3G4l#US)5op48|Y4a9(HZ{VrLy^ECbr7oqY1u(NOwItX=1@t3nwtaF`=_Cbc)B!XQCD@x8=B^2KlftXOIyx_NYNsTg)+Zhtya7bNx-dcc3js%Mr;o7+zmVI(vdisyPs!9gB8;b4S_o92^j2(c4q01vJb6AK!=KH5z=Xp=J}MW_;da$?54HagZ((h7PY4*3iF}dk_7jRKK*3G=MCedN&1Y#^!|GdtCIUfzE8?YN>m?l{b8!xu05K(2dfx7?a4UsKCc?9lD*^j63R=jt*{-Gmi<vZST#zvZkqVa>Fm5-&oO(>>77S$5K*m*%ImSv8Y}R&)R+<xb4&9_zbH$FRJv@qz^$n2aC0m5(+wir62Tz*Ag{P8=mOUY53}ScvC+eKLnD?T;-|hAvoM>a-u(lu;UJfzyXxDym@vSgqTHB*@dL4%;7gU&O#~U?`%lA{go&SclYv=8h(AV#%F%Z?w1AFjgT6u^fapuekK3_zYJ#bzTlW~5-5E4UR0+WuA*UL{DkAzw9M8KgeS!&{sX{y9i<O0*h1R{3VlGGF1g*vI!J>v5cslBcxS~(}F9RwOs|JBbN)<kh6R2nTiXO{>NWPRGuZe>=fV<v2z-?v*em%B1>QNbu!YJ6K`xs>q)u<gV&&+%#Bb@WX$Nk5WhGBslW#cjXy?CE)_|B8|zeR^*O{(n|6wY77Q{a0SnJqk=SFjT-y6`wm<-K)Bj-nq)&?~F;1%gzx58@KAot$vGp^5HDM6Irya!%``O2~`ynI{~B`4AuaGBh(T77d1moQ@0HboCOshs>xiFZ@yLq4knT3w)w3;rF88y@?$>ot7P`iii<f)Ys#hA>&+nOs_aw00j7CGbuq9Kd}$wg6MsKk6PVt!)t@%=^jGAd#ph<CCy8xqFDjlvDm5OdD*5wB2}bzD6wMZPrSs6OAmQh37olzRikDKjrqM%3T_MHql(y*1q_ffc@EY88pe6~>Be=J@wgfj40JHY4<}S`Q(kV4-wLO^OZ^~>%*^9Ch+CkaZRg7U$PE}F4Uq#I8U-oT0^Wpx;N(+?yH`P#PEOIsrkT66h8$4Fl8NF96<n4h>hQ?xaO0dV!ku&%WAQ1{K!iFWIQfHCQ0BcAz%TE^-BdgJ%@00~k30_zG}`W)!;OImFCU1eaiLc4;OUzskzYXp%J%_=ihhQ847Se?HGTF0$9WWP9KFTBn`dco)Ox@nd<vKb4qi2!HBensovns303tUPCFqjIwTMN&Z+yYY-)qHp1^dyJy`%(ww|$z*mK~z)96YIUNLEw?R|Wt^gbb0bgq{2M2reO#Avtogs$qq&sL^knEvjOw8h1^06`pXTalAM#ohWij<```PN`MuKLavQA)2-<)dwRgILe&~LwL8iJ2IefIn#iSUGLMxr-z;;Aprp#Vx&vlY29O>Vx5^WG_B!(6g5UM>0w*01O@bqvH5Acgo=tq>6aI9cZ;A_H-nnL-mToeZ8>a3EL6mNG^Kz%57%0_ai<VvzMuc7BZbF?7WkLC=c7IaPxRLdk>r1&H6p;Um@|}sY7R}}Sp;UrRha#NAu6baw6^sMD3V~EGdI%0Fn&G^`fxo_&tMOnC5Hi{%1-cyWVN9#6@m|*Q?ZfDpFVKA99TM0|lr3}kga4)1z;LewCn?BOBb1m-<M#21=_?TL8K5O_Dy?FXD;9egW5gZ}5)3nCo7f%SI8XdYrvSRuv70<~CKFJGlyvI??qoU0yyBWEIc+U*+Jv{<`K6W`|8Z@DC@{8fK<*#b>MN9PI%w8`h3|QVj9B~1>6tVEBQsi%0^`)+mBCA<&!cuggwR7Z^ZQ%Iyy<z{*!nM>^CAu7&IL;1IbH!Fd8i}MT<I$T80XFOgA#<K2HkI%HB<><sLUNuzOht5?QlL{Zl_rwFMEEsu4i@}Eyg8lI>DFcU&1C?5nX1X%~I|`!DhNgI{|AW8a3lRwPIJ95=e{lUjsDC#64%pd*yZg+EAe4lJ4pEnv|nFLZnEYjlSrZY*ai9U4RV;7+8M;3f1!?yNc$x=|e{Wut+s+vQY^FYDA-@ILpOjY|sG{>J-06R6Q}x0aU>ePD5HhlP-3y7nbjaV)b)G`A+`*2~uQltfYX$B_18MtE%^q8<@6w_qoN6#o8brbpZNZ7mauPYD3a8{^zznVxfvItjfYVz<4O8zrNL9{}#Z<bfEOucN5gJu3S7&CuRys#~zj7yNeT#B?_3>XaeMACFByFi4h~HYBtRUmSu_D2vhy&2xw(x)8a|jSF&Cm-c*!At%chz<B<5g2l2%WB{8>TY}E>vVkp0(Z(K&(AX>mHd{_n_tyUPRu(9{OjiFUyT2FpZxQrUFiQoV|5MGp&@QOBx#MX492~x1I<#h5cYXOe$-oeS_!60_J_C4tHmVQx96=ac~WKUxlsLfXg>EHU=F=vMOi_~(;i-}@`-<KY|fcQLHzh*HKqn&YX7WN#AAR{aay@c(JC{&D@Asypd&|(^@3<M@k4x|V1a?Oc8Y6ZrTIiP|ep{xZV!_*TvlP+r;%^}kb3eG$JwQvqD)p>1UYoVGimY%mh0{7=)avq0TBOS6T;ny9?n-^L^cAnS-b{X%Of9RFw6+we2bc``0+*2blQy#<?!1hjd_x;+s7`|!QdiVQkZ%#+kaU{GhxQjVt<NgH?d#D}AQq8AV+Xv=|=$sR=FlF`y1j=G~JvPM_CLK}SQ2Hj+8>>|Hj^&h|c;!lTQbyseQ^gAtsW%tl;r_`=c7-#`(>dcio<M#2YX#R~cy^2M-mq$ZaGPXNn4H;H;gpMNtt;xeUiW%^$RcYn%#>r5bY7r7;Y>qa0EIhv^;o1O$J>oYQ-r}D4k)MVsi$mgsOhW7brJMD713~`N3~6%ee#SqI|=9;0kw!G19eOx*_ni$qE|7DK}*5TH8usC>%YLjD_d3=&{d*Kbk9xK<L>M|13VNERLB@ueflo9UrY>|j<>JkB#6i{v-oDbZK5L1-l$+R(`$f}0-?hcgB1v)(WXdc%0fZT$5FXBSswj6h=e7U%->${4`jquoEIA8)aZ<r685w*0(ynig&uQ{>qC^aU{6v2(hK~`90-o#WPVnlD2oMmGccaws&SFP*wew)rLWBia>~;RRIm1O=bOnGn|xZ*P|svk)(O!QtHnx!=;{PacXdC^bx?L{&pXvwrJJkr$k0Z0FNO2@PNZ-z80w9l5%2Sa_1$ejj#1`cK}AjPEKa|#cO^JqU6r47%DW~uPv5JFFTyc}dv-E7SzhnPPeh)eQ2FgLIwNOR)XoNA<54Iz0E4u~dnR}oezHTAAYTBzuOeqFDLa#j&>RK3ry}L{0>L@I<xe`*8!Kip9$Wk;jNl}?-MLfahKMYw9`weIh<6!hAavycfUW7|eF$^#%epNSG%+pHtyAv&Y-w{bu>sjj5(uJj4Ds>79J$#1z#P<AiL%iYmRzT@OEof~0P0nPKCI_Ov7X;31flIGYe077=&Aq-C0dxO(3-KlC%L{&Y=0!zh<*&FZ3bYSKob@|OQQ&`8>%Nd00wUFgN;!px_m)xL7iFE<)yXpQl?N?ATTB6h#@y3Pv4Gvnyx5!=*XVrZA(~&GbaJ!i^@Up7`7Q#mWk^8h#&>b<ozc?hoVnunMS_`we>iHr!WkG;f0F?b30)}f?ughh`VnMPv|{yD+}qSR=GJyC_6d*M{UIhTfS*otcd^)Ua9*U9{)<Hv}zuLs*5Zl%l+Wvy3Wc>{aH*KeeoPgS2&2V2whin1!FW~f1XZBZ&x_Q>;%RL)9A5@A#xg)lDieYakja+MiasBShZO}<@Qss7%jd9n%=<h#XwA;^}0Zc?nkx{)lag3Ey+<mA6$7_U{lhe9)qlv<}3@e0fE4vseWMls6@6pNwEhhy0;b_8$WhP>pt7f{n@irwtT_$L%}cbWu0I!y#S)ne~`2{8l)o;%|dZ1cc%pAAw7Rtk+nkmv3?rOtO((hLm?!+sd$E;2?K!9xA*N7i48-#ruxU25a+|RaUBlToK{C45K4i^AAn2A3CFK18d`q<ySF{adV9LGu?Zi7l3?bAvhP#wUL_t`WZNa-VjO3&35O?Hr!d~H&f4oG9XuE8Y5L{{j!i@Pfe|KUXda$|Cr0Wn5U7#@|Fk9<q0O09HT2OGZVS&>OL9s>oRWhf+R$TQ#{|a~RqQqyIC|YRjQAt6^8y@{+|RT;S*0*7kD{_IEsu{iS=T(QipE=S8LDT3OPvGr2q4xF{EkAPb=L<D<aRtcZ<oV+dAA!7CHiW=-ZHLF#p?*1?d62+g8rd9s?u@2`<Ui0Z}tHr_mij^c;AZTah&q*Nz$1R$Z80ZtlOQnE&7ct<vAh&d1L}h_Yo3SS@udC#(*C5!3Qtj)_$R}VmX5vz{&D!ILkrj0ksUubaawZb&to#%Ud1xf*Ob7pF4Az$pJp+GBkwkUF{@r(B-nREQ8bKG9<iKP|E@O{nPM-@LF7+FLo|>Io#2m*RCgXAl0wYW!)#;T~?rNSI~j(GG^3@ReK>VYQ&-4CNdWm=KQ70vn$L`HC5g!%)ZWcM*YF)pOIw|rRoMA)64w{nkIsq@WdUvLdrSOx%;;wg<>=kzc~eS+VsHjOeC!_{&#w-``Kn8tK|yzXaMPAfXna<9kp*){)aS`h4exG2Ch?3w9=l^V#`Wh>4XsPvdi|ZzXK!`KFSOj27EL84|LPIrq3H3#9sC4<LwpH@vGpQfg(W}^c4cnk~^T*G;_v-ocs`3oH3*pohOy6HBG^zUP0TG*%w6~igXPF2kox+4YC|0crn84;aoJ#3S@#s($_Vybe!H1ScCuxox7>655LbwvN2=wviyj}8d_)J5psvOpQ_)8Ep7bBTSHukl1AcoX14x<1cX+Q2Uork5TSF?ej-Pet}scV2KomRLbnt}zf4mUqAr+>#H+p`7O%h~C8gHbV`Rw!y?)D;zFS<=AB~wB@HJwq3l>dDt?-A|HPg4zdouxG$eg|gi(X8}KP}o>Xk)mLFuj)C#hlF2kg6!HBOe6>;y935x&g7JQ|kDr2~(pgIgaHcUiwiN8+ZbcO_R_GK_>l_+Dns`HcYYr{1_*|Uoq{|G=9m5WUR130kLYWpg+?|y2<+x#3EenQ?39V<f;rdtf!9dUo`3vmSx0-l3+qa95S35*c{_Qn<C+)=$nld2)lkXY=9d`U<rr#o^rl_x9~Jk12k<n_PpTe+yxC=1kT$n0ujX@-Mh)yrJz=>EKmNs^df+!(3QP~_UE)|;%)-&#+n9Mm?$K>sfrEQjlK2aZ2?2f5(-Zd@S!x~=xKE7lF>2_zw6qf4^To^BAY=xY_fmp#`NyR#lqM`dSeUpPm~dn=|QT?_kNQLdMUK3KqPQp^CCt!9am$!TFY?qf+AF<aY-?rOw+=0LW?m%7I~3(CyVfJv`DnPX+pLsE+*1%&-fZ4;=;vYCM$3e(=;zB!*{j75?nm98T!B^-;>kO%KbakfRZLm@oi164u!#}uUMgNWWk39qEKQ4RuPtjQ%R;-WVp3S#CD|OAgeT@)#mJcrFB6jyfqAH2am#UMj29Hfj&sgOcC|%v8pb=z^aw!^3w#FDj*R^2ZY`5nmZZ!4{oJqP&_+{__-yi?)WgWecIFJg7KDj=jH8gcq{7Gz1n#N>6A=iT-BdbbckN<^3(S`1bO=UXYgBeKxAMq3r(G!nwUF5nSD?@fUhG>0V|pr*9Vg(Y*5aY@|co`WGYu9w9pUBTc>W)+4R7~OP3V-H)+gtO*r87qSkxcHxrdb^MAmAMUd>k|365YBkhyeK(u|}pmlwm(kJWSA%n=j`hbikcLB3Z*axC&<!LCWK#%g}+Lc^VD*?(43&1^vlDq>~Vg;;*(&khjW5tL+p9@=z*xI?K^!8$A5jp3e%TxKRb7e@b@Q6FLYjYd4$u*6K#I$=q?j&fKAB+_&H=ONE-e}PUQ-~V1K-V%=1Ve`Cn}hD>ByyNOjB>M1*)xye!69cJAr}<F-^oC_P~^O`7uK?)=46SglH7w4Vex{2EO~I*7t)O{7XI=sOb%g<1&Y_|WKQ@9KpCuH?!mm4iOSI$gP3E+S`#yeU=&f4rC-vAJtz?BW6~pshHteOG%syDg@><eroa?Hq|foBg<KwT{Hq&1DUz@8S$m%TPBhsrQU8f_&u4QDEwbH0j*3kb&UvHIiM}`^!kG}Mj-X5g<k>gp0So{toO^QQ198>C)((fqWQInqoNWqt{kR}dlnB`9_FWXEP&s`8?l$q%frwU`xhsr-4@ZZt*v8TEFuB%8Mv33HCoko5jXI)wVIrNkXd*QM5^F({zUaL615~V8f@0tcx&nZ_6x2ASXrTd#q;P2Am)}i+f2=?~8Bz%^M@^Q;v_$4q9^0FbzH)&s6U!ctiO_kd<1^jkKBti1lBt!WhMbGMQ9iZ8*-`X-)T(m~FG52X(=ekbuvurhXA^vSv=;e-j>@b_Nm%OO_!XnZ22z)>@hB{@yks?4V|p7&Vph54tWHfc2Sn1*xX|McCy^qvbLgmBRj?hnJx8`aq5y;_mG{Rgi65!zS3c9su?n^p)2T4*#+~cpD>9iDV=)>!1aL`m3pk;vQeKUG7Mlid^DKTTYub!XZy%3P=A${{-{OxC3*EpHwC#m}1rj9fa*WrHiJlrZ5UooNDOeCw6d(47jge<|SDsDoBw;OcfHR^XoI+In`yIwa%sI5KZm2-^gAT}YgO7W;OgVa7g0V4u?Xy^df8_2@s9AJaASZ^P@5X?`&>}~wIgB2;n<gy^q&GMFC81g8;0oO$lSJ(eRGn^iN)M<~_vIO<D4^0=%4LcB)W(Rl*p0M|o5^V-PI}MZ#K&~YmtK<lKO5<6ia7(JXmZS2bD(@*U(E7dm<&?sHtpy~u!vU*Kim~Hop}xora$%|%++<S2nPrd=0{hZ+R)<r&AE^K30cwz8WER-L$Ua*0yF*%$3TrGvP=mBHNuno=irlMK?+Wh-OPJEm}SDjm4!FY05=Wb50Hn~nDuCkRtbh{M(j!Wv2<0{tE6{iR$7@*zNN)TrH0H~dXlV^u}$UdoJ;`fwct{MzA}Ro(uaUV)aCcgtP-&cJ<PYU;qa?R+{EZDS?QD_u0TVElfj(inBY)Bx1fmsDC6z(5lazTQm9)FB8zA&XXKICKG+fKu)HApMl6{>k!8LVJX{VT{N0$+;M*T$AP6thNp6W*W!=C@R8l6>iT22BaK_A|`jaUNlt35|D%M2QP$&f#O&`E1Wc>K(E4nkDp(B&Js86{PF($Q_Rw>NgcF1<@<2gAoAl5$<QfSziLR0iR<AeclhqLyXc7hC=P*c=0ky&-eKffq*S)D@5Bc?Eg){Z60YOw+RWQv5gtTYLZ(j~lO8SOWd0G~ki#4=jt4tBjp)v(Lw`?P;czV1HFkx5$S^5622E|EpQ(7E4h{WqV#4fQh#z$FvLm`o-=V9KZW4m&y%<YPES${{lH2E?g{@UTMWH4t&`7)$jo^H0&!i+=C;fd5)KtBbkd(xtPsin-}Atw=w+e^p2fV}n#LbiJ?4HLstTWU{1inT2kbR~IRy#+}KdIC^=s$9qtmI<rol_uE`&H#K3p{51Tys0<?&`zLdy+j1$lN12LCBZBwRB|e(3`Y}>KVNKteBnxh&i+B@9$~1Rq#*g<p3Fj$69R(-pjMF}$22H(KM?d|>`sy=ezzh|KimyN6Q<Z`5nAF(J4}2rtifN~faBHvEEwQ6tXi0`vj69cLz)Nmr%J41$^L;DZuR)p<ILE6W_o>JVCw-H0Z2W!tODfMB6c_0TeEuIJ@Y@N0TA{NVdado0B2w`3D=u82f=i*!eu=;2o00K72*xffPhYO8X>d4#|MKl9u&i7yMD{9X=6pkwA(F1N-a(<ewI%a1kbdamy4tpT!u4E4{$sa<aMe7mGegyy1{4@!Q$f9B>woN;FcoUY@(FU~K&?gQkwOFGunkEJ)459AwWGYENEX3|>49gO4$PdJWJDke*S#_qSZ>P6IF>G7;=(~+Iq2tG*i<x=$GS6f1W&a(+3Y#y>6<M-%1UM?Hu3NFU1+tsqYVrkvJu@PVf0~1GT|O}EI>1$5(~+ijwcw)9P{l|Ppu$5XvEO%LxL_ZUC}1AqEUH~MYDR6s!yK1iz0|;Jb|5Lxd`;~4je8O_T)hxk`HO9o{tXei*zt7sLz#cmkK=caGz3I3x#gnDy9B{3uuVkMqW1{FX6(xvOy!9U>>PPIG!>f{vx*pC?Zh@@RIl`b}EbXOAKw(BWz4w`4A~?KXbRy^7nGG(Y}}@E?D*e2^lv)5UnQRlFt!Sj0Gh2!T^^2w9G5e`#9sG+9dEYkS(&5A`EzS^t`OcxAP)K;UsLtiP!2bf*6UjwqL20Ppf|Vc3qBG0wN>S&zufmz<&4;2$yFuxgmZelMN7=At8sf_F@ohNMCtMXC@Tcoja(0DVgU{`w4ht1sOrQ3>V3CgB+pT3yD$fidlFVE5H7f=GG;Z7O({uIXFM05}a?Q0RQIxvRPY~`qGz9w8k_RSiU77l(8ugx%5%?>7hkBi?i}tYc3Ve3|9*zL3tc!V^@bX+-_QZOHC5CnWNfJK6+|>JlF05Q=(p3n!`I}=n~45I+@iK7(}W#i2Ou9)Y;k=Ik5(?3)SWPTjKesZnB*~>|is|kz8-j^hN0@xG_)_acIu;e>)cGUr0}r-dmT8yX$)Rt#bnP7s*b9kI%N55pji1PscsWoA?({*|%!ymPuutqJ+R?L9!ksM8i;g1VQ<c4+?hX@7!9%>F+5JDgL$7)=Zf?*AvPn9yNA@1QcV&xy2!3gxo0Xh!vIjtA<P$9J+(!45{*MDxB?nDGMrYLoI?>v7uV7MD=>LT40kN^<Z^7MIH_--hnK<A@E)B5L#|p*s3BsxbRFM>+J+aruXg(Q(>ynk^kKT2{;H;S;|Ua?eA@Sxa<o=9YHc94+ZI)zFBSaVoyoVv0$5YN147H@wZd{Fm=+B^_2~NA8~H9+Jo<mt22A4<4{+cY8nr8hHO&5MA&11tlzVY(1=K<4~G01L!xYFce%HmCd}vpki9#MF~oY8e=gyE_0`Al{f^(Vn~(RgAaSh99_LET`LaBv31xTSjjN-&6dCi1gWvl?Dl?etKX!+TO&p3i5izwU+G6?b+(Om}C**C+BjhI3;NZ|5S;q8)17*V{-9zc6;;}}K%iL{pg<c#=cs4yyJ;G!os`M$G)_WE%q9M9#J%&OgaiuM!xJ6hiQDD`yBBq?>%N+{8R=DU2H4KW11|AzBVXOm7xw$_}`UOz-w2fv@EI5Z!=4v^*7D4k09j@q>W)r97Bo{dRdgl9$_OG95gYuoP!yRh|Z_jBALzeNoOX$U<Ja&pWA}=^gN<;A(gb&xIXzD&9nP-E{HZ5fV#vYtDt|N<TQtDD6D;_Y2sK?Gr*8G!h_)PNuT?se({e!v23%p`m;N9v0>oNMD6(vxtM$ZDJAXU<fX=_A(g0RlT)^R2me1pa*2l`@NN%)uxo^6`3N^=$Xr<VV*#$Rq;7NQ+;OzIh<ovp5yw6@*bmo&+W=rVv2=io1+iqDG3J^ph%s~(0$xUz7S>pvNPWav+Dnah<K$Ydy~^FCPhR}rj<i9M?P%^=N*CPS{BtTDw5ah<kQ&E+Ri&g_>B8k~vZb^xMYVRF%M-c_FjwUXY>ohf@Uzm3gX?q+6<&m;^bMBAwvt3auL4=}z0qpVwgUKgzjt<8=KT(aWM6hh1&2oLdW?dOj&V#5yi;ec8nl-@T1e}GH>txI{o?9)oqbW|AcwH`$;0p}Ov@;s@^;{iy_l1Sg0esZMNgxLYI?lU@2$)jHi+zM%kqXH*~cbwRU*=D^7N=p3`K>{=XDN~iy6dYo`^ko`l+8aE!Yx8gVxzfLW(7Rpx<#z%JEVO5SuimoEiU~6y3O)i9vH<pYn#o@2rmNM6`=rY-vh}?F*yaGecc(iZEo_5f$H$kpDQ5gc*c*T3C1Lt>)hN4lpo4AMz1>MCm7%5p1Ti&2>6c){x&>S%L1?e!-zO3<wsgIeFvbuY#!cW#<A3V>H@63fjSehpc^%au;A>tWe4BA}OpJv_P4ouzUUh%R1+WB2y`EJb;YLx75(}a!qGf|MH|j(S-7nV$(SZXpW_Cwm&yBhE_+t{7osxEU2l#k~v&;Wz*WyUIQ2_f&80YG7@CNnUKTf>A2Q9grd!P$vfd}@Mw9(-|EQKWM!0`CU<(Mivx#8QIHP(%=`7@*mJk8b-#U}a=Ct=oT;z6Y+Y8C(eS8tu{)Z9mh1NB6h9D#G0-&U3QgeRF-HQ&4t=LwJ#l`?Bam-S|H;iCPMNo)vAFYHj^Bjm5A8EBems8ALC#(If>^kU(1!!uNjjYZP~$)1+@9ni47qJ^KxSGYXg(e4mu{6U9(>u7x7*JKoxG0$3V2NU-#DjMOWJ{FTV%`mcHtxo$j_a$HN5&QUct<LIxZuq1)?F$7_1>O9iF#TB{ALo6CeA<q(Rz=lTqvJ#7J2Pe6<$#}8ZRb9yr)k|BleT6IcP|kI9v2qH;2ka7HF-2CSyR^Tl1uu9H!JW|!5Rj2+Uzd~mMQ5p9LUJ@ED$g-h&vSQ>WB5qV(Hk!Cp;>Vk7B5zNY|YQeRs+HXZs9?FT)<I2%V9LyF4V%j%2VfQ=XtWo2spblc}I6u%_*XGACS#>rMq4P^@8)c%ax!|6}7~^+9ygs2gMW(;sCdz3_6*<Rar-;Pt+~c9ffO$8Ndb$FBlJTK$=^v3jX|E{$jl;2nNfW9Mk(a~KeH6cVY2xWZSYNYDnAYEr@dAi)#9bMckn)52&BwE_09SD=rzEO>u-b3Nt%)JPCPBKCv5m<N%c`+2NK>X4-xJt>t@wl_fd^?HFSSQGgkx{^Ccl%Dw{A%2_CfuKQS3>sLl)MVKy!}IN<69XXu2ef9&_`zRH@t2Sxf8c?zlp#czSTX30x(1j&&y;gxlZzZjkYb%rf+7Hcm61piTKnDa58_;nkHC{T-?>9%A?0`R3?VO<YLrJtPf(XHRnkNUi1B5NfEWF*U(Z2eJtPJ$-+VmH>hgkPME@=n9|JGAod4|s<L6@$tY($^6>tVe*bE5K@Rm1J6zDZ#8&8eD5`0Wx;D|rlbpavXrAj{}M|W%fn<V87p)#rz$std6z{xu2a*D9bbId>K=frT-1hLlZP?FZCxMUDPv`?^>Ak-_l8Ht>y`ov{Njxd3q`5}QR-q)9q`%4)klQt>oZ}b&)q_q#S-Dgj;^Nnmxt;L|gs&80T^FRuC_b~$o=|a@!P_1NA^!dQtHE0ft{&Uw4XIgQ#{uppd=9T6kSW28CtN|SW`tbumJK4nQS4Yi7eQxV53$$v%vUcSgb%3tgHUn3WK^$F(7Yqq9TH7M>f!IBL6X-@9;IQw;z9DaA`A3#Codw~L@8E>8AiI6liAP$BRU(9~M24nNUj{RFDjPSzw1(ajm&OCwHg|D4JBl8wL!I(7u2}Nz2SMVG;^eMYsX-H8r|GF*f4pNu8Yo5SSNj?lN*kq<ak|4QQQ^0wj8wc{#P~(cb2lW|gx6mpCp>KCvXIlMn9?-CCyT%WV}lk|r4W&AKLF7Ot~51@4tLI+k_{t=4+4{fl?`ikXuQ$xRRYFD(^ts>-x+txVijt-)UA?sBK<Dvd#REWF20i)>h}Y)yI#Js5-W&p0#w3&i{k)2f-r-7u@eMc9e%CZFGnpTUp*Z2cFPxGE5ag4UV%=rHLL?$2C(y3n_?25#Wd};kv35KEHr2qSUFQLL$jsx1z#oBeG_)ie*-hDiD48MlZOKPJ?zyZtT3niQ_XN|A@esM`$1}-R`%O-6xxbN3|2A03IPia4BZ@3ddGa=yHkA!@}XcH3)dV=8=fTR&ak&w_F;NJ3*Vb?i)<|M-ZzrQrLTHT|C@q|tFCMhRa1O>&(~i+6&m7ic@u29rAjdzpka5UaHnjAuvUZ>{|8OMKOsY7!PHEU!ug#9%*hoJH?D9Gj*LN3zMe+;N-Zc%u>{o(-XJEyD8+hi&|25!V{pJ8v&Pnrjwok)CxbyweoKvr-4sS`PIWanMROW1DUNQ)>Vc3vlY9tf3i!cPT!jdnhiIz>LCu;DVtkHkZshif9aJAQzl+bE%M55%@#}kl3(A{6Qai^7LG8zd)F@c4sbga)T^*y10d#*2W(9|3Eg5qgQ%@|=>Z{^*6xTLhS~(%=>^(&mN36KFF~#o00lHDtVJWD2%|cCS|6@|@a7>4xWyKvg&<==S;itp#d+2bCjrb+SJBK4uohDUBSn=WUaKPTr`v8+hdq^y@BgKW1`SCoq;yu~b&2}EkuE_JZXTM;Zltnj@fIgg?Il9TW21Z)B8Fnq3!`PxOIs%Uu!F>>O&m$Q9AfU1Ly&Te=*qnP+Q^qd;p#Zx7gF1HogiY{?6`4=uWCKMjx}XT9P4llI0=kS=$L`I@bZcEl2y@2>=NzM^@e28VS`~q>p&ikCaxQoOyw=}Y3kd}1vbQA>qU$5#S@aPm$wYS6B!f+E?+7SL^vP-Q+^W67HmEZCK@b1v;9$UObubDt2u;43z5W|bB!yExL{?$6!6&IP&s%#Lp%`EfX5Lq2_4LYW_fw<tX41Pm{BJXKriBIrJmxcGMPBNxGrF}Ci0bMW1))M!kNG}-P=t?S@GR680=bm^gv6kKH68pk41(?%kC7vZh*kiH+z}+}`_M&@H**R4mseb+f*pYWb&yutpeUAC5iiazD;>6$$Blx)QuO3SuE+QT_=j!RdK-}>g#@f&b);8%wk|*-^C!v-#s08L@F}vcV?%*YwP)ScoX~Al%+w!R{z{-G5MPe1N9zaQBJ8~o<9p{PqpyjK&I<XDJm6yFB|Y=OZ&EJBRh_)u9k9ODMMBA*zOG$UW2!Qa#4^<^BlplCMTy4$G~xI!*kk1zOl%RLNzM(+iEn~PzhSC8O)jZ1@eTyL8Wva51%tecn^zXwEJV%*dIKp4-#8{h=Q%@A71X8W8mEk0#Jn3Z{<LlM)}TY7d&dDt$}|d%Obh0BW&*hmz=9_v)nB3pw60aZ4z&SE2{Cr-a!q;ku^=4jPL$sq0S4O@!r7>q*O}iRMuL%xz%>CC0c;Lyw1r8xDWdTdMI15_1$|SL_!nt{m>=Dmh1;E6L<WA*8V8b2Bg2{y%$%Aw{MgvyyD;^w8YyFnRVW0g!s%SwHkHV3nH=atO!CYdToJ)ih3DT3SukEEdF-YozDk&Hu=2tHHBIW%v#v6|C7<dN`bUZRXA*5k#XT(TO!FQ<G)0}txs5?~-(5iESAqUnaMN?TLnnFam+Xhc4PBS*i!@+>yKe61l}CPIhwsSiKlqb$z|pzb^|N2Tm3$+%<gC@6E!Vq@^F{n8<K&KhlAU2>MKqj?Xr}$q0l7hHW_(M^qMiW#1OHlTNl|2V2bfTIJ-I74mVZSbW0#YB0f7uQ`lh=sR1=!Q4^tL;AJcx8EP)o1-~lEZ;Nx^<Uh~+I5J5m|1GjTcH~B0x>Y@3o4$&^Sf^c_?!X?o3O2EwBH;-I!U@_Ap4LLvs>-2FFOB@^kQlJ(PJOn9koDy#t-1CN^_2|cp{*Bn!qx;!PiFs2_Mn)*|>zPIj?}rB5Jr;}lgh<Ka-?xhAfr&%LwR`ycdx8YAX^cv~;5$&F)9fv!p1q1BcN<-fhvNLkN9gsd1QzT6RV17(1Yn}Y5c}l`0__&TH8eJU3G^ltAi7!+Y%`bQ+b4%k9@-Z@7p+^(U8>qiK&Y3i-N5;T`zj0GXVC7Ky(>;swn9zIedV%(KJ2<{B!SO|HV6gkX#=y{3JI`;`G3$as@m$Q5pT)3dF^HseF0CSI<PcO10Gazp3i-9=KOi&2JW3nTyPjSXwH!y@Y8XYF;~LM2NU@Of*r3z(YT%{6yA}D-XfEuCN#3j2lrEhL~fDcdmDon$Do4Neu=DmPTLrGQBtia`vBre-&jInK;Im?g?270Qn9C629^0)33$!U=b0($sjKo?Hy9O)T-Ec2l49U=w?a=CJIloYQd=$yAkX$f7eIjK`gQcFEDL5%J}p{zm+6EfNPg*5s!`hc3rr7WSh@A-FN%oNO6nd)ak$dus%rgU48dE@qIIQ}v@uu%%jz#W&VYYRm%xRZ>4x1;w($W&Rk$n$)@E-k0fS3QGHWo<OHT`C^Z1EI5!RL7k)a{GPG=yvI_UP~Jdj6=JP=H{+I8+O>RX^BDUg<bf^%jws4D+aI{A{>r|@8Wm7c!2G!a$nGzos1_!?J7(`RC_jWq%=%zU7lZsm(|=GJdmNrghzf-s)WWGFIU(#sVyM7d9E9PaL-{OYO`O-ivczgNq|=FPW;#uk!*B;S$zn<cO&ayJfb76b+Xi-7lv@)v$N2tRj{aF0}}@}>4mWx|U%+>35ht$#CuFwGnS$Y@L|7T;MC3`rct^+erkU!%!s(I;sogL~^7DU;f<W}s|dtUPWZNSWS^Tx@<=h|AX=^LhrlX$VKwhc!Qb3`U^Gk;o*{YPti3VH`Vv(=_`3g%yXMR5Ej(hnO?TT5n_duDxF09rw$RU}OlT`)2l8&MB!7201ypvE0WVYORc)D*z|c-99@)LB?U-6RPdYbD){=FBp$;dBqW3dqlj4o*dmDf9un&rjWXXA9stdwly(y;ff%$djom%zWA}Y@>iXEc~A4L=;%yImi-Lpsz$+(QK^?BAI5oDb}Yw}_}*Z5=JZx342X#d_8^s^VejaEQ}y2S+#R@8A-t`$2NAfQxSKK@I3H$cxZSLZp>s<20Cl$IwwISWLi`y>g8=;OfbM5Bfh3yTVwalj0mKAF@qNn}xQO6^E-V0Co1<g@q&kBYQQ37wW>3>{?6(+Gkl<jP{K!=a#sbn~JH%OqHjhqdAH(XR=-K({<T>v;I6N~*S6zb`4|pSsQ`$3srjcmBUJ{;<ArX*E(~Tv0h*coP{(b<QiHC&{)jw%H)}lx)Z5Wh0zZgkEr6MRLuqlJ6I|mt<!l~h+<8vtoWdW8wqjQ-L*cfoQ^+yTeU}k|>-g#m~45pE?$GoJ_U|r5r=R#t!rT8<a5maj`A7a+fyh8il&(XLg8J3LdM1o+LhXn`I7?p;l)F6N9Pfw+-A<4V&k<5NYqO1G^1vsyA#>5nM<O<4}q6Qx<xS9SCa|ll4<9Zhp>k)KpFIixRA3PQ%j_|@behk~`lI!2WAzU729x-XyzsjB;Sjg)TdZz=VqzCTd&~{N-Sqe$q;7{2Y$QX?{*EQshd_mx)ypiI_JYrfGT9vL-1_n6nV#VBa{(wcI{ma~>`<G&xL<bZilLMM5UJ5@Jn1wjkdVX85rhn(-FkBVdeq>N553;X4ko!ZXK`Ldb98w~oE6WSj(G7HMok&^}=yzg$;7NrRYftf0l!~W8y?oq0eMr`@K8-;O3to+cf5Gjluqf<e>!UdcE{?V7VSh40ny}r1W=@(}(HwaKojb4T+~Q#tv@T3s;zrP}+fq)2bEyI`apqHO2^bH>&l}V+l9m$54OkDvRymSN1OVJvh**^9^PCsXahF^~A;lhAsdzz8kJd6HN*u}4&*{Emn_f!^(|fQa@IuN4K5B?z;?_y)%C8teSJngvH><TW<$ZS$E{c*}^%zSRcaI%ylgL^aQkE1qMP05D^h6GUEEZN-%cC+a{^RC|qoKuvg(^^MP|=|bJGwtrye|k^DbtRFO!5Y^DpaQ|T^KGZPeN@up?CRm4{upob?tAMn`;_3Mze1|A=H0=TCnwW{%N79%)`U6kiFk9T24H6+%{bW?1=t<2n+DWlBv;Tf)JvX6-TlghX1dV+Tp=@CSU~#)!2MxONq(`86bn%E`>vaZVw@hyp~RgTm5lh%n2eTKI!N@y9wE%L_8oUb`7aAl>V#FK@x=JSWw0_BmvO=j<K>Wig5^lL9d~$4Y)C9o<t6y;GiMLEjZK|oQS$zESkO_k=SR*dS9MF5px`T0>pQM)XYd`Isg?WdgtCi)Vg0YBL{Z>Xw_;mg5j<O;Y*}bvhUFidSU5{&=Wqj2QVn4hP|$#fI;&rjr6|RN7oZv$VL0MF7E62+>2{PI^PY3Tjg1}&<HKaqw?$dL$Y<=wuBZIJHihjnNx<4LU3TZo}^X5FQrL>2U~4+SjsIVx+2VZBNKy{B{MOhA&FIo{-+{9QfeAP(XE9&kOHS@b3Rh_%ZRG9p^N%xfxzDwG<f$G0O-dZW~dGn`P&)G{M}6lhZosXEx(||WzM*V=lNLXHrP@E%x5cnsSuN73C&?la=J^m@U9{GhmZs{@b+p$foLjzG2sxA@&_i=;|x6_0S<%Fdabq#whumIDc%B)d$3rvJ5mUUxUBo(9g~eMoP%C2^z`($z$s^4kEnIO9UsV7xZv%zpb|n8bHGp8C;tywPSdmq-*r3o31y(>LO&JIs0h-!vWo7dfwfcK-WHNx>HJtzGJ&Y8RaQ~$lnmHB*aN$B5T5HtWzZQwP?%tpsjqKgn@nvC)@dG{0;(qhC~Q*lUuQ=NLd%w;f1EZ0f^;`i0!KCW=-L7hHbZa0%HBm;RFJwNKpn^XRflTOPem|^7njD5W;gdUHwrlzxYp2+i_*szHP1>5vg0Ezpu`a#@+R%Y$9kw*ImMf3#aJ0gQW}fNH#$>i-F|~Vv}g=M!yOE`VNdP#F(M|IFgWEnp`b0hY5}O=W$!KVF<eh7tNIfDI{8=P|LuiC!0;ZPFWeX1*lb}9-yGYph7Y;$s`A8Z`dXV>ekw6~1df1{**3dybayAm43~23uo9RWYMZr6jy1RA!wt}_2{U4=X;WFMp{F{{^FOeo(9owx$~85ZCt)fZh^I1H<0-zEq<bs^K$$U)@6it+yGLa#Y7jechh-Rn!z6i$3B@~z3Kh&xpNrdD!k&q^BxI}~XN=X<?lF}Z64u8$1js+a2@6MxHmSbW(i2y<05*k#1yM1+ND>tRuB1U}3a;Em*hM`()!+`la<neTN#zCp`3Ky}T7ibn8V07!NLzGa32P#QH?T+je15DaiKtcvO-s6C6x!$O@(;zvC%UQaPAr0<W<x84OXDs7)@7WObpvIrC8kzr!dW3R_!JZb_WB2aT>66;m)d1zddYo_=&?!_TM!w2V1!@0^mN`=Y9m?|;AlP6f1iOLP*X*=wG5gKlxCb?zFv@`zc_VaW=PJOjUF|RV1CKRXUnq6&D09<$;pE+)NG#L8{GB>X>aP6k-~Kt>YVTc=GhO^F{7>!lUptoc86?h7(a(Yg1J9M^`a{f7#)&tfHzyArMUE8u2@D~$&YYswy4eSEc$Ntb$(FNM#O;}o<@Q|3s&BC80stp2SATPs3gtk$V9Qan5rMShdtX)pskj(vk2}?ool?>?P0&4r<$TzCnS=?LAfzrc^$MK*>UMDi33?-+Q`zdDolPcp{CjYCz?jX6*L0vxz#nudXxPI!uBpg?Q%wk0h``30DO6-9SG$!@!3lHk&IP+1D*V<K{0nH#fxte3$~@FloCTKxKw_;J=P|}f_iQ^1S#TEja)2rj3xrnkfqBxs|R#y`4mn0426T3Fy=a8FN{QiJVp(lamBxJkRw>1P#<;;e*N2re6jIi-)(=Y_ESCdHjJ`DSSA!v1X>C>d%)Q)CbPA>I)q8<R@c`lN`kpngBRPaEcnr2C;95NxC~QAtaw2xB+Hhng47XCD3%c=N|p{+>&(dv7zMiqn$=r%CU9794@hvQ*7{FL%e8!jkcUjTf@afjCq2C5ckJ3jR#?D^KGDE!*8nr7$F-OPcqR8~)h>+y#f{VK1_TP2=Y|>7!D1z+nPm`Xtb5=)IAgurZkO*&BCEq-O%w}OfR-EdXx5b_G{qaOQOpiK4@M7F$+?C_c|?xQLcM(u`ROo<AQ-M*Nv6ko<FflXOrRXx>1wMn+(d9iVZC(#uUql)V6$q{irfC+Xs@a{gj>*E?GF|r5}U*U8CLGcwmV06KWX9h0pOE8iXM~<MAVeg7op0Ov8XtzGL*!jR&e$9F*e%xx0>Lm6HXIzy@EdK<&AZl3+|I8<|r37h9$#v1Ty6?>H;`q3cHC=G0!BX*ejHRC&H4$t5a{Cj?6DAvr1(dzKJ7cai|dD+A)&Wy+`)H?XuO5RR9c?6hsQ3(M9ejr{(8tRE>yq6anRlW<+EGj6VA08tQu`1LPj;)K!|CICV}q%|~VC0>y=rPtv&1JJY*ZGPP4|P|+E34OqbSd;%uVBRYq?w`BGB6rT@@T5JM*B7NSJ-uw;RI^_W{3EX&L(?K?SL`-_C!npveoeQ4D)NMMU<x4Xy&wwUYwSL?e`{OPhFW7Dl!!0XOBe%sXK>=GghrJ`50e#SDB|x!W<u~Oc9qo;b%0l%3_y361+%D3hAUC%qKRl>{0o;nb@;5|JU}6wT2}D0eTdVSY1wa=?79h!(QrS&6n1fqKr$>b~beXbyu!p<yTt_id{De~|4QgA}*FS}*C&9GJbjrC&@On-YgOohwnSxDrlkh9dt$#S1c+ONlq4y6`0UA804-{5(R1bbKJKn(wR4>=KgC)zWE()W(qIzol9uVPSz3gTWy1-`ZzY88M;av?BkgleC9>>WW2n+@2WHUa+PeTBs=bK!%WrV7==7R4>mC=Gz1>-)!iJ)mNC}-k1hELSGx_o+N{)=iqwb0ne9ljCWS?K-g7PD^#Jrvb<E%TwKgoMM)av*6S6Zavxk+#AQ$84#*;3E&d7*<dQ5H^YIf*SMG&!5I$W08x@rIU1kWGR0_>KQAZ3At|D+5bu;&&^W+q9#T(!j0<@w@yD2=Nbih1XO_9GQ29OAVCW#Jl>>GBE5YE0Yd*_K~`#{!kCqJ3vQb=2h{FK2vYb_guW_l52CM6DM2kb*S|{!FDFxi7hI*I3J1>@C|e%8=3&osb~7q5t<WC=Q461lr75|k%%ijd;hzr{IFG7oz*&<nIN#VZA(@1DC6}d>*!<U;c?MVm-m>u`L{i0CbtbvD2fy#ZqRw-Z97^7?hH>Jk%#tHVYDLDRsYD~}8H~&x{wAHq<$9+4io10vZpSssR1$w)$TUzEy)6}AM6cH+C8pvt(iI+5UWkyo@7>|~wcNjcYS4Y_Lui`=$Dx4h(LjJ|qz_O5^MlVFV7+A9DmrAez{Dy>NVSvTk`S#AfjGei!X$Pz|32^z%aj9)<#7?7WDRs>N8V;|9)z`B{z@;l2{aYC0Dct2CZqi&A$4DM|KX#6Sj@=L!`Bl&xa=~D1_t(2HOy}JYY9I`oFu<)NDtet;s;|iGEK@i5Xq~SN{@rP@J9h{_h~#-?_{8PB9gd1*{m2m4x4w8dV)*lkZ6J1ty-&|JK#rBkT<a9D89b<u*E_}7MV|xHpY$bk-C5&)OwHhF?zOkx83(dbYrMJY)g8FFRul~E;P)g)Pzl9%f9n#YknS8yPf0=ETadnjepIiH|)r~y=WM)15*I<Ou^mpAO5w&0G3ZUa3IIt`m@k1DYDCyRp=$q>-}Y;dEq}5G%bn@|08<0?S&!tevW*t?<*B!asWN>N(>Vr7UKhXbkB%p^|2+e5(*3mW`-NhEyoN~d9-i~7K&UF6=GZ0ozmD19&`YwBeQt@u(DM@dAb{Jd>JZ;9}%JCF|?4G@PwnD(%2(?I#|bWyfvDlK%my)hNUKS?kl1y6%&KUl75nJ$Xei8R+o?nN6q05$p2%}8dUoBk^(eyXI=`KO&9L}df}is2+Rg@+-@j4qj2|G<Xvi9!-qP^D#R657tV@hDH<RrDrq`4zyM(Kr1dh{B%>!`JyOjY=qus4{zJhDCJHN1)702274+b@GC(|qePdk`8Dvj7_itJ3rKQf9*`gO1mlmak2RlG9jA|^HwtKCMK7o-vj%d^Nr^^3~(L2v^a_XbxP@JsKMs@?rnJaRTE-MMA>d|o%JwiGsPfUJs%R8-Ss$!PMT>z07pP<HJ8jy$EGO;Vd3AcO~N^O4i!n0?7R-?%}=`K4=VD{{*I^%~14suu@?DE7G410)5&bUeJ<e{V;c5P1MEn)WL8&o;-C-_Y`;1vd)+KO|cEzEKa)G!1W95h{(!vPr_&`FtJh1T3nLg48+saT6`d9kbhV_t}mf%`XB%Ob)2kJBNFR6S_o=g12&;zQE|fr4xyzduwpWg(zO7&BmCXeRHv;KpG2xMz}4MbIPVA^3)GDbcc<Oq^07lc^<QK7pw_$+}I~Jzi=Jvh5O0CH7Ph<C+l;YE_i&@iB!?mi}vScoQzx`lzJG63f=YIZQZi$IbXh>bgyAacPxkyGZtQxWmK71)te#cV~#m4=lhJP=tOjo>Y41>flIY`2ft42BtO;0CHV{UHy4<0#_Q~`$dAy4cRrcl``6<XS=dj`$G0Z+xRKOzYZY0>7a}Eg)RRS3C_<Y6&oKO{v&*3hQi!sCxr5n;UCVx;NoDU<LcmaIUkVX^X5Uwt+O+IiE7*AKlmq={J|B{k<5)Yp8M-_Xm>ch0@IlWjeD&6m9^-dBi(fx8z~)3DVcT#epG5CI|R2FKR`{mHOsQdWt8FnmliRAlYp+5dh`j*wA3V^IjvibX{RBKTg8+hpc<*#v3TBSS4VfncIHtxfyoFX30PyAS^-z|ado{JqwA<*?6OI=bbgZHkign|q962C%Qa`@$-4`fm_M#nvT&nr?@HUhf>KTg&4!duL0Fh?r>yT6BoJ5yaNg+q@db=?+xb*+q>w0IA7EJa%}^>RAjOV)8vcHmyyR?IbZV%`_k`(NK&-rwej%`(<nW4mvw0b|+$cHmH~#Yv_I`~jG+Ch!0=LxXCVqH{Td7XZ5U?aPFZNL!hI^nKYNLzSI_4>%1)GFSq^?DjX$;d2qdlo`zfk$Sg=8Jr3tQupW__z1+v&7_Pcc9{f5dj0b_6vjH5NZ0;bl@Dr`iJKk~_;SJb6W9AbmLoVQ^DNt#_3w$isL95i4AavS$&Y6fWm5gV`3$Yug@^R<CaJbc1o7H9D3UYR?4k5s=%qKG_CZEn9RG$1U0S@~TwCwNaK=>#C<#u{KBKVI-;#=ajsE2l6bD=S=OCcK=v_JA^Swnk8Zp=#kelRJq-QwMeJ*a8560iVmU3HWdD|Q+o&VQ+GrMZK*yJgr>nTSkDP%A1q@&O?G{wN*7)uOq#g=uX@+2IUj=sEZhAcb$QLIhVkMH$1E&3Z3U(LS<;odr%VAht+DIBULgG2QCnLoNs>pnLn4YI3Spq3q|Jj9>k^EX=&wF988xl44KIp2chGXn&1Sj+AmI^@zEr`-#5$%<p<|!X2>fFo=+dRau_kjeV7Uu{;qzd`{saK!ArKTSQQmYCoB_{keyF;Iv`&$}TOc}FTFY5PFBU7OiZ#nTSuwy8pCnV&h^~bt%n)8WI}{UPk7^D6VpKQMZgoaXEyQOxMey}W>I@ar-p0DY{^V{o)<MK%H}2&1{FA1!*dE}c$?KXalf+PB**b~Sz6^8D8qW?gEpwCe1d`?LLopj?hH+7H7P(xF-X@+&1aUW@iF=AJpWC!sioh9vU@Rda`f&J*a=VpJq`=ebde<`(r`_M#W`Lvvtw*yk&?5j0%4SWoH7nKDa%$>C%j~R{iEV*FbZVsGH%PfO(M!R6X1dF~nS8*jq+dsT3M^1xqD+Mhvt4e3`U063biGp?M~*R#B3LuE`|rnlH^)f9j85402h$iX3<;^bBrhilIT~c!Eg#ZSvU_;=kRDe$8)UBKT=!miz5F;HCCbMI=)HEgI8lf+45g!r;SM$DJBD5%-Y&1&$#^ghv<$s`2bfJZG6t3;vI$tFidtsbgr(sXOQ$iWn15v*nu#g^LX^{!c8FmehnrjNE^EZmlO8Jv_}<qR0`bPj`!9ZFz`&E3_ByaP(WHki*bm{4&g4*-Cf)NJ2cEb{E{26VX%GBI$%EBfV8&%Do5BPt&^Sa`Wh<SO=BDEj09XJyfdE{<v=gAeB2Z>ag{<brczN=Uci*pu^7y$L%{P-7pfw!1bhE3RD$gg(I$1kC*T?0LcKs6{O=UA=iGhytvt2L1v%<jX!3nrHJN+!a|4B0dIfGYk$A66#b$y^`w2v!mrNc9XPT;&Wa#E(l=g%P35n+n7hti(VpJOUgVF2U2f6&u<xa9)F1|Oj~V8z%cYz4lM;D9RwtGjE?M0S#pP#)zV@h{--@6ej_5X$$r-k5^CvkZ({Ks#gnCr&U#XAD)sH&foK86y2%By3ZzStCP~58kjMaieVR+^%)_VV7+2nJR0?w;hKX|E^TXryd%CogNYWT@C+jZ?;CzO$rzb#DXj7gNkDR7WE6rc@O2dqA3^<I&%H&pqavI^l=T$0vGt<6ei93(lvM-zoZO+`+#QIUIS<O=$UKpD!;7=<*9HaN&p1?Cg_bBET}R6voqY3o9XOGigDT7v1;*^<0Z3PIf2wf$Y?IV5umyLT|8We|NjGbQ?U_X_N6gla0$z|`LMG(!;g_E{Wb>3&AB6By&IG?s;rXPmn2w5M0}~EX0X^oAg?-ieh6lqqexn-`R>F=`5CS~2LnTm75Uj`9@;442W6x}!J7=AMhh;4*GFrPt(E@FjFK$76+o<~NKwau2yJ=pF$AQc;@?q=CMBo#hb9{nVcg-Vc9Oe^&J6kY)3s*79A(yz3XT>Z5-sU0_=t)&0?I6%KSw_0I`~QXRZHUyr5C@;5si8t%ijTs+T_GhJuZOog-A}!X@L+HJ~6o12wxr9I}Y_X^foGtJx0pUddMVI)vq726Lu9Ld5>%@A#$WHsy>yFzc!4LY|0Y+<#ShHRqVXcbmrr<r*PK4<)O2yKA6w8TPpOTq$%wLg_RcD0cnGh4q<CG>n%{En}GzM3UD}L1BiDO;m9a;`HYKpVVqW#={!0UQd6DQX(+u6Wc(6FI@%^A9m%V9EV4v(0B%f$MLiLmBG-2H>&RtG{aWM$S_l&QlrT(4;rh>+M@K|efK){X^_ILsRjDM3`(4{z$lg6)H_!r5r&W-BVG@Ctq1Q`W*jP1SJ>85$tc9apVZ?7V0NY&H7s~$M%~4mG0q&T1gD4*02iGV6IQJ6oh)9={P4e$z*LAHo3<w=Jv9F}j-7w<B9NExV!_!;X#6;aqS@ow@U}ZDX90KjpNb{o^atIN^KQSN;k5d(isKsd9L)^V9M*}`wrB^k=U?g4z04CCB%-nwyU|>FcT8CuHw8W-7L8L5#rCItXVqUBE!46Z@g3??Y{)a*9_z<H>-CnyEjv5$FY@joXJ*gJ#bx9q>1S?FcG%O9aJ_9+u;vO|ktOJ;DXN>duF^TFSr4NsdA-<}eagLCa<n};@j~agGes_>&=5CLPT$Gj^5YBM{2bK?=ZOYXvU0PP13e!Uy;1a2cr+~>+QLEN7^DIR6Yq5;9P;?!_l2&?;;(V<I;6SB{uc18m_pw*J;+j-2BUFW0hr{@;1}u-T|8)4@fA}Sth3Ow80_;v!%J+#^A>FZb^niF}SA+#03{~GT&mTrukB#7Q45Eup7#-1G{M-1@KyoylB@H!HgpH{Sy23BDQ;JoJx!?OHoe<gC0z)Ze%g<N<*IcMJtf1u8`HCVmfPv}`Tm5iZL)!KqP^9lUspjp>I2l(xeYL$wXI**OX@}yGFK*y5UkS3CS(cqohF}U$)@}Hcpi4&kwHL)($lN2LZvz8;>VX-)+w>+($=3MO{xsN9iX<Awa6Wo3Q&sUjRZhWg^F{M&sRUd4sb`!#(LEw<BpbWij-5wW!sA#JA~`plt|wC<h8z9Wdi%CSS`$%SDmh8Gq$+|Q;?TCK&t`KPh@W|ELSmEo*_DCww!v1Z9)X*l<B$m@R*?@-AL?bsM=WrU-IALyV5l2ptqOn-%7eFj0d<GbBxke{x#^anTcAbunm+R5!tRvbQvDiFhjx#?58RCYIz0=?2e!@T<sLG`HYPo3f=}a-(KEhxMc2upn%D!m3nic!1kQgD6o2`=VDfC$RB|#q(ntW-W^NosM;zTv%30%yu8IXTx*|mJ=?rQx_FlZJO^qtikbZXtPox^_F<5Bb)&H`bn383#-m500`6Y$zur;;+^d%y*F4u(Hqow@$%V%gAx;4OAtd|CH2AZ~@LUrIU!$xfx3gG=)R*UjS`}#T!4Pt^Xe$B9X4+h1+nYc^2N#{L!%}x$-0Wjjz2RfkO6Kf;hh(85&ig7c7A7V46sH3;d|C>O(Gql3QDB9u;rxlMhPPzw}miBl7GJ?;G;t|R|4T_K7K}SE7h0e6I5IBV8lOEz-1BzXGxLFxAmoISvxJH@;r@q{y5lv3VnNWLMS&a1&d&a6cWH{MY^@1G-3POrVj4FAbMsnr@pEF=xG2?pbv8}XWEo2Hc+$WUBYnQ1$7zHp|d#ByfnN5E9t{&Ou>yRAWw1DvEQdrE$CUmNb;%<+~pqtmrr}4v#mZbv)b#KD(Nk$SGmN6Y&?|`|^zlwD;^2OTWYSsJ*X<-zLT-ZJhsRQS{H_Evy)H33FZ@qZ*rJI99)fee@o-j8;eboyNaHGp91m@e?*fmK2(U0VxZ!NQD86aC`r%78V*f+hSy!!)1#E117=feYvx7D6BDd4Z&=}k=x^`HYHFDsvlg-<c%SOpUMn@pJ1O1K@B?++nB#`Z^1to?JurdF7@lt5`z+5D*_Zh%xmQ>$y9BMef&gW`%#{yVXU7gV=&HCiBffXzXGTO0;<nFsZ4fSxf2$$Aa?M@`a+ivmz`6m)q$j3h~Y-Xz?R&iPqb3TgM%@&f51UtPi-SH#&zakPy?03J46=AIFs$S$^Ih!e+OCY80ZqjudZP{HFly{?Iqi=d&HobTxEgR6Ks7vfmPi)gb6BOEq`A|Vb+iQi<T!?uob?7LmYiBIWsZFC&wJGjlsz3=^r;n?RVr9?aI{ynM^5B&^T8i0i|x*BFYu>r(3k?jwh!!XNHIEiT^%sG>`bDeZedxsOo<W^z<r(8L^F<P?%++_R9wQ9RUTR|psbaQjF2rDroxlkz{-EC-8DZoV_nTu%%lliG_W-oj86zXJs6bARCl6vZzvzY~_7|~4&7FW+k;TO(Syh;f;(P$ffCbeNwIz>LZl$xT@Ll2zXhrH3x?x+JRjO?DTZB}lhm7NND2@&rTdbeMqI$RltGV1$mYEi_B(qRoOM^aAKv}6n1C!w8knJ}w*zi+lLL$)}v_~pqH_OuIuvbd8`oETJ4Z`<DE(;74YprT}><~Li7?G^bL(%2Zw4}T(dh7Ad@jT`UDN=@hxN%p6_iY8oqSAZ}%8xOIt8Az73zh8cLr$9}nF1A_lL)KlbNKY8eP@VV*K3lwiMa<Ph7ht*GC~*p%+Ryr<bwI^LC3D}huxHai=@~Abx~aP(bGzaJtCX98Mk^|`QiF^4&^HDv!}$Fo`J!=wD~xrhBT@d~NV&;q_%C#{KsFpldC}0o@iZxi{Cp1CX@XjxcjzpYLe|zE{1bRK7=PeajO3UB@n0l(5(PnUMe}%YIK7sxXdDv}u12O!T0~P-FE>CV9H<6C>^eeZUDj}rAYmd?(~2ZYZZvT7NeBduVk;7Z6#tubNx?HQIP9FR3uwc18yBose}9UU5vX|a(gUR$--1*Ag%NFnV>yr+89_|~eWEpLgbRQ~LG*mpZ|0|;2`0C^DDsagsE{snAO=jNUnrD{Q>@dFavDV~EeIe`2W5g2^FC$|*+wvYpkY6f<hobK{u8Z(s!iJNrV$)G35ALX50)-d5rr|qae?S|io2(*JDJAOp#DjsIvk`Xj4J`q^H}f(AkU~q`q?L-29sj<Gc7T&vz*c5NT}o+osCnh%LM9B1dLiLXKJ#HQUJ(H59f%X^rhb9!KzG&@z2It=0;nxj@!g({%k7wJlwtaBsc^Y*++V~=N09(%X>OlX&PjmgO%is2uPDh%+JnZV00&;p`;pk1z>T}hm^xlOlr{EmKV9%fT|Tzathkt9KeF=FU~P&YX)9}14>p20bz#wA*uP86yXE$WaKq#)3)3H(ELR2y_s;P&AukM#gC(E$8}5ts8rX}a&rJXaS0zb)_k;6UA-77vhuP#v{$aOl)y2AGA8Lj3u<UR%iYE?GGgWO!Y|9h6Ywm(^bNs`DhOC7z^uH=firU^0E)m%n{Wwddr4X>jL|It4~Z21p#Nsvf6AmM(&z%xKoe~;<7=CWXKAbek&G_ehWL&%&t(kM3<poc{+z1l`OpZTV{a4o@Piy8!@$#UhaE|ws+MO-tpaybltvzlp0#Sy&eH83)1gqG(wk~SYp%_+DQYr#YmW_hpa)$oq@s*>aJd<h8M%g~3G`cV8TJs4k$-ZgW>qW_Xq?Re<^rS6TItPYp%+41<->(iui|#XDe^(i#2W+@8V4DZigZp&wpM+GMTMpzh+|cM^O)D}9hWI+q2VbK5j|=}ZDh3e9QMt_j+H?}xnz{dr7Z$HtGgR<PF^!=aIgk8lLN_TiOw?$mG+5Gc03qDg<FK^74%Vjm>h|U%=85pX|O>{Dx?}B4aUl`OabSK{mvjKv7);;pM46}+_G!*la02MjAG4AUL_*P+#@KhPntndV!fQKZ}o&2xV9<}f$^z>pgpWwK7KtRf{+N5cgM@a$!GO>>?VrqYatxs5*3Q+uCe14>SWnR2rSRMx&&569_sQ{L1*xxYMyJWOB*NRZRs2X0hTZz>^739<Tj)RK8ZdGO?Cb8pjC3+>Dp&X(+G0|SFn=pN&4@oM}QC^V>o4t&&G3=F%<+oRpi2GJWm{6tm{O|z^6mRUKEikS9RElvG@3%YX6|rZO*SnMIb_apeWv$-SM!QkPXeFZ3<vdaW(?N_tOeW%`!BkOh7kOjB>!TtcggX;<_*&D6En{ce8g!y^b8GxoYI;ud(5AUND&)rxeC{BvL;tQO=ZrkDI%+%$6MYl3={~@aHyc7RVXGLu^8zb>FOYh!BNoYNT~T2;V-lrik@sS!d#v_h7qc!w3W2r-UXe>%C$DubRb7L{G?3QCg)}vPE^Q(S;@G7$|i;0m941`B_qxz43;i{m4u{)7abfqTBM>s-}3|lp0rK;vEs@J=Y~gj#R+YJI_f5Q#SwmZ3T^y#BMZyuS<oE8(yNOSg31QR@dL#(zTnW+!?6SMLF*;85uQ!7Ib_WMx?!}#*aS7W({?LS_XmKJhJ}@8LT12?zBRx=?^~Pv6y`j7ZoSa`Eg-?zh5E}+6VG{bRUnPXVs9jf{OtGHyK&Nz$1?M`<kq?GiF2#*TP44b)bU{4yzo38};F9TK^5SKEyIYMYNA$1|(DR7Hk33`%k_Yqe98K{c$mb!N3dRYL70c;1UFIgqtRF8+k$9FUnFvStmaU5zxedLYrjJ{!8LMHB)|xT#0*$O03UKI^}}pq=H3I>;h9K`mGly>6CY4SWS*%=pBJ$d>>&E>}J+dhf-!qa3}IO;$pBJ$R(UZu^~)GWdUTvUr0GeU>v}1sDaK|hrmg2{P0!=at&mFAUdy%G;VacZE}}S--x+VM)nUXy&Z&r*I5Ob_X*nvOh@nB7WWOFH$E}oz?f5yDq*BAYpSSLSffQaV9Z^MtIFPHd1<7|D*%tHg3Fq*m#&uPA^qhWUW==)OYO*wKRjbFxgZvt)m_4wxM71^YCjw6njRS69dx3fIGl9TYS_E+P+ERy=B0?3k++ecQS`09!_~<W<B=x2w)7W}Nm7+)TAlxo(7de2>b?Q2NM`l*)>NEejmuP^6Nf|U*O<c6Iu=QC1qH}CT)dE#yE=D&pCE>Ik!EF_9^3DA;Z<h<SOX{*4h@X}gwsAQaFXbGcfkW@%j_0svti$!P{VB|k6Ul<T}UqK)88`Y58SNJV9?>0h)_Oo_oDpYg>LS_@>>VLz%0FX<gEw$#xdx513&G&_!Ff@toZ#(;mH%EDc+|Kabj!NhCUq^Pl(%t|K09_5iv>L4)f$mMB)nr1R<jR6S~89%$hBI=Z9X(V~=TG`Z`xuQHZx)8=v`~vb#7Uj~S?fJe-2Xtt1r)nc!bfC9J9~E0oxUaFg<6gGk+CM9Jp*S&8pPqyr@;@ZUjn$A1ehy%c$0Yc9ie2))fF0+@XIAgO#7%41~w0#F5Cr_ss~6<V7yMcQraC5rhQM<)jPfn#}Jt+YdvMtD?#6;TDY;)C{AARA$y>2||K%WIDRjA4P|mu)bn$Kti1-ZH#Bh+WXRH+)+T4BuCm8!}qEKF*z7-XOIbyx7FTQ`Ao&FBjcs=zJMc!ibv>q?jIGGt6>;#wFiPM84cTk*>{CcYk(<Au4#&-md|-PH1I#8ez)lc2@YmH7h^k&NltkW{=CwQ5{Jh>4KnBNdhTFZ^_mMJb@Ol8CO1u9R$&@QcQAv*|NonK*xhZDF+|%$CI=*e|lV>n$Duy=ksl`Q|H*HhW~Dh*R&#hAL3Fw1fPRKr#t3i^h&m*Tm#lh48*n1f<Jd^Tc;;*k>IKuL6Mp|kwNNY<;}K$D)sSUn5~sBb1m;6W@0DCTu|I$2UfNM+5At1*kA37D^4*R3I}(EIAEXD|FIN~f|aPv<!8krDYAmE;IK1B5dT^ko@cxsZ4i=CJWNW~12-)YDxXeK|CJ^R*(R3!+Qd1|cg9IpeO`*)Jqi&D1xt|==&K7a)fb;xv~6(4Sl-kPbG~kFx2<LLQoAm%&EXI(dVa**w8kxStG5P2PtS=npd>~$9?$bsudSUL+O$@BBT$uLPeJOnq};`367yyoyNIQYG~g#Ss`xq(@n?zEd0(}24F0S(9KtUsy%N5ma=)aPP(gJ~+a^64w{m<z6jTdYnUl)Kbku~t^W%-LHhT<k>*+V+<7`!|hHr1bAl&OYop;cyCe92B-~}&xQm}-B=BgfyU^54{t_Vg2tv<G$j$y7$;=+>GIfj!#F9V)p++opUtH1DN2aJ7Dgch0bVn({ag3W~J3U@as@G_%!38D>PBIVn9e_I|L0&Y4fJ#7(?q<V9n8S@!^;u~+=IXYmryRvU3bq;N!+OpSVol&WX@xB3k-Jdq*Ckjq{*%W_=UBJ(}z3m2ssHHbD(8cME=;!GXo<Q&Sj7pvp>w#A#qXc;Pe9LD%jCqWkDYP>irQg_~{neT((4*;MD?GN;PNm2Ob6V@p9@TQ4`le&5-)mTA&;AK(b9A>CagIYPa>H5+K7~U<NBbt!+*xEn5c@i!$PCc!<XPKJyobZ?ercb7!u&zqnfm(G`)j?|?GY~zf7-!vu09(bSaGm@!=M5JJf}Ykr}cPFBaw(q&?FqdO@U^~gAGg;{2`-1h>uwqz27woFugde;_`hkU*+HF?;#{qtWeyA@O@dvbqa{lf;ysCS|%KrjLTZs_P0K#&)rvbkVu7+B*D`w5uBl~8BzmCG_Z&=vVyJQ$)yQI;dhkH-e28RW8deV{Rn^PTVqi;#>D2eTWpcA?&X%aLIJNMmovHcX{`HHX9H`y-0Ej2ABoh?%XSTd`_Xz2IBBNRdR%4!JnOswS7VgC=H@%2tIuXIWc)dxU?d760p~!sf6eylie_jZ<`0uKK(a_zvcD^dA^II=sde-0dRl*V#!X7aB|=<FEWsOP=w(J@slYC<O3AN4T@K;&5>Uhb369j{W|&{_D{HOvOaXA-_T0Nm4lIT<qEt6h+nM6tbnMSNE9eh4Qd=aIbMsMO3c7K%FlMRw!YOxGU?-vR_-WExAe@u$)S_KTFt!4wmV?8>AykRvTJGuKe)?tD3Oxo5a?go@;Ll44rhL*<iy_9!P~g#^<w7h`siEW=jzn>fS=LS}u$^+rO?{{(<$uq^;eM-M+;c6@$5~a1Y}fx~pSLddX5W5-VJ_tH!0+Oq%9n`1$DB=HjXRw2=hQy%ktxRT)<w34A!0?L@2U^cz-)+fO40tCN+SWnM5FA53eIti-UY!4alwPdl{GGK8Y)0AW$qPaN6*MS<!S=8QotOqmzkBXHJZ(L2}l#|le)oK8zj7~H$=-p6ue^MT@e_zZhieibri#-wjMPYC}dE&RU08wx}G5$+1YR>hgT4?&ynyrjLo<0j(;d5<|gPko}yq+hY5eu+#xqD!Z7E-f%m~g*;bFgvRzluvPrsv)LkWek7K2hdG#?Si?<k2q-kq)g%Ml331hi`G-v)%GRFBlnk@az%R^AEQ<4aPQ-S^FYma{$9tKJpxc@e_bpZnV9ymsqWOUKajFE%gvz7f@EXTRXX=tO*f~WwHItbJJg3()4xGAi55cYMY3?Riw1%yf3vo{d7=7fep(2ktY#^J~7|F7o!D($eV8EX6BXsrqcufh9X6p^*|n1%_zs<{N;(t&aBEU^oEcF=hcI+3Oe-bW|?kfZN2W~EETbw58$qltM5Uky=p7rD0y_$b82Jt!kUWDGS~Nv8k<)L-LnSXBnTjW4BnbRKSr+5j3{_r`n(7J9&|Q{<0LZ^EgZj&FXHx2_-}ll+9obQ@aA-&LB2GCbpi-zy5eI=F%bioVa*Z~*SeY25~nZ9)cplq*bRy-s%9LeQ(!k)S_6a{u#^JU0&5cMuz+!#>RkY(A`<c8+h))!;F^sE2d_#dlLt8u)?9F`<TXcQ;1WPAEcuD!YQ9WKTss0B$q)=qt|!xBtosT{{4Idb^vRi5ew|6xw9Ob_DBO7<rzZXyULc*arccvf{=7w=;M9UmL|;htVl0CEx5zxk}@?LsTn8{0ADX((hUgL$n@~OXL1-28c0r!H-EcphU`P1xscy5&)SmaDuVba)B+&)Dj~=gPs?)Z3UC+mC-L|<&n7AoJS{SqaOzH$~k{Mh|#la8F>zT2jWc%>{2xSPiZTy$){p&>FQz_kDPsu*U~&UR>UW~XnvgsI-Ddn08Lg8C-G`!F)3=-%z^T@*g7jmo`GQ2COslu2P&F{Gs$e&D8@-DYGFEAcei^@w+*K#52~#t4A`6qiD&ln$0R-lKs*Czy?V7#ijfp||A3FuzKuA>89MYK4&tRe!Bqs&>f23>6Se+z#6yzLQvyF2T$L$s>im}a5szW>3drM`bvj(*03cC4KR%<lOtbOgIDfqY$>!*L+QXGEr*>D*Jo(A0i)Idph@^XqtSelE^oAdOvKyk<d7{XpTC2gFHm^O-`@Z$tau@TpM5vLZ9>#&SjZ)ID8LF=iQ%GCLS)2`G{=}`$ak&*hRbe=%-l{c+_HC&v+<Ve?$QWlE%7%H1I(9wft{QfA1!a7W(<WwxwllpU=>C}XvbT4Ir7x79#UKGne@hwc49n!9HK3x9tqGzupHB4aWbN*1!qR%ulmBK6mG<*y7In}bz4=B#BRoj$aFi#(Y>YAft)^WIKG~7eUequEWguz8Pv`K-SU_(<_BLG{MV&!y@fJ**C1k9&$75X|(z^ME;0I+}k!GG(d$JSh+JlK!XJPo)o5f3`!f0C|({2+%XphnIfRCgO1j<HC4nlWXJ6>i&W!x1O!yOWKMRLQ|XLpPOUB&5HXlkf#Z-mx%=AV${GjCH?ZbS+HxFi^5kPBCxLgq?GNIQv{6Q$Mn!mM`Saz0PlE`*zGXS=!RV7J#~ti7X}Zg`yZQ7(|$X$jGvNaMYDla^M_b0!Rj4C8ratwD4<jenG8I-cK*sCx@oXhMweYJ`pNLlVS40%IFlnVEC+h8v4Rt3uKWZeGRlt7(;H%=qaetLwkZh<|k&ZQLK&@60L%D2`}fHL%i#&(28H%oXA^nS>kKIB&xrBI0EwP;V{7S0ThJBHoXo_E`9c+VP{CYatm|l!sQ`n11`+*_SJVrkk9pE5~H15(DyLws%2^A_n~~a!e0UYHb(HU?)S9P{&#EqsQBwb|V$F+hOGpHGBjF2j=mJ5c@C7$e0q0HOV&1S5>g*O+SpxNc<b5!0@8PKC7?&d8;@X%B3Nn<}jI;XSkz#Y%;3)pu0*CBH_b71AQV;nP%Jo$ezYr7e=(PlOAxTN?@?y?wlw*6OjEOC{7>dNqok{-RKoEIA7>or6=y!l^+lKVp-6rLI@hcN-9iHD2GGV@N55zDpK(u=M=Nq5F*Pa{6O;pk#p!qy>M@<UD|qK_|K$PMB(d?hgl}T78wV}NY#sx{=JRdFf|xp!GrL2Y<9}3O*PY0ZW|Nb$H#6J1>+i}bl<OoM*ok389=X6`JN1IEC<D2-6*STNFZjx8M!qL7FR9Fju2`eY5F*7M4kb;0~3&oZy-~GL<jAy04u77g#bHrDCLh2-Y8~i#Uy%6wj=H|9>3ABU-Ka*8hc)tlPY)3xMdFbG630%dzYDUbDE8P`1@T5ldvCz^bVV`G&U9m#WevTkAaIn{J;$0DVEI}+xo7vPLtyn;R4wE8^^}p<5+SM{xB>Hl{S@I<$aenZXFq_{jHQ^(tLU#H}_lDT&e=cP&OqjBeL1>m+mH#417EC$kyeFaMfzS6W>@SI1A;?FdM-YBN%Jk3pxZU)B`t4I$U%WCM7%d{E$ev_{>3qNIaX|W@*vmP)92wb4j%lZ3DgfN>S!kh<R3_!eF`?2PGo}=DzP|Lr&owrXNigM$WQ2&nr83XM$T@62@>BZi~ft1A993ra2@i9x>BVB0wVR#hZ5Cojb%N1k7xGwPRhQ{s2EhMjO20G){$xAd}+ysTS?>3)>XFhP^4`v8Ozd`&mJR5^7PT6=9M6fD2uFBno!zFg8qIpK{^wYOr4QcKWyV@e*QEjPh41{tl27OT{eKKho<)#hwwAMJ;Vwp^g4e9q5;rsA;O!8?uei3BEdlp>LWXD+WoT2{AxDSw<^#`sX1)JjsINKJtC&8h}t`7~*64(cjZrk4pa~kjL0JClotXTH$e{EKjz`@B8V`jSj??Mo$o#!Gm|Fkj@o0sAqQx1KC=E^`FW;)uLiBwQfNOvp}y8nA72o{N3`D5V`VHjKd%sHH}gQ_P@XKi2B|<WdsT@Z8%imZidqaFw9`W3^UB&4mKd68xNAeo9$P`Jg^M3h(tV428`n0S|Y>71HblYt<&U(|58;2b98iybs7r1^6pP%cX#hhX`3V>LNH>AB+Rfeh8F^f17rhC139<m6(eC}KlLUP={^b^-7Wq4+dPlToYgw-fUFIV;zbX@I?lZgb$@UuKyU<j5d)_~J}|B^5EX|J&E^v6w1@_TYmrPz22L~5C?mXp1S`P{M11hUI2(_41OuI*SezO|I#y<4WkRq^g9Z&7Xg(jB5DP@2xh#wi-+**5jfe&zmWL0<!2kx($l%d>2#*CSu|VEu<}nSR>0pcjG$KO=7a=1fpUp|fva$?G2LuR20~El~WF8GVh~QkEX@y`NOqS_DBFk(tQsjdHmfS0%`Opn0LxK~|30Cpf{pSbSxjGx@<Uj<*1?*y>U>u1>IwzkItE3ZReK=^qKG!G9Xh0eHL4sL?a7H?qr-KFy`xbU_!0>S4DlAB>5DqjOlq#d+$SLWNz<@+PC{_qah=_>?!-!Z|h^B*eeJ*PwMm*99!8|e_(22F-Y|wZ(Ak|_Xk<yJdq6z7cd^nyB5et+KiIEQG0>uOUZG}J9hH^kKQp)FOOg>s@LOhWN4!TxBTR=gqsBlk%!c|mAF2XtDT8hT4Hhp`Nz+HNL2ZEcjJ4$g@wUY1_U~Uo%CfzY*`UwBGUDl4TwGP?h{Ep_VU8P&UGKzhIb$^sLcJnb$d2As}$_2uZXf$&j)4Xg+`%d6m`R~)M^o~)srTvbp%dXS^WyQC`v3k#0r<~wWxGUveGyjjben;Q-mf$n`T5I2L7wLCu-mP$OzkLik!IWkTryWz0lczhM${(7{tIc|KDeHwW<57p@H|}h%c|99}6F~-~jQZ{T>+h0EdZ%n^>20*uYP&7mx+i=5KSe-bokkjByw%E=m?y*UR?g}D^t}num`LkBJ=%c0*m0arKXB<&&S^ltw-;4+YGoCI>t2EA{@s;M?16o^)9a*N<;zLpp=j42xV~|^iu2%STMUXOkRi55B9c92XP>wd=bUh7p%(F6UQjB%=X(We^uCa#-%h2^`L;2({Z-TXvSZC6ESv@o!+CHT&bbj$yX;xN>5F7tDXLP>R@%7lv=e%4(rxRs_2&^KBk??M9Zz?sLqh6wuJ&4NtwUop2B;xKg;*;*2s-Hy8AJyU7Zj7)NiSGbSWr-0T>7Iz+AB*e4Ixe_t)A2(e(4i2-gip|CH3o2df4^7sXMGsb&@CzZc9jK%oB9t^=o%l`;g-QS>Z%Ur+LD!SQr%5E=v3+#nH2S{xoRyjVa1l<@6*^<BM@Fxso<bC2SJaCYF!Xxtf@$yaA3DTCFF8O&#awY)KPE$#g6Xb^lbk$|u=!($Ut&k6PZwN#`TwNUcAMW<ok?>}o1o`ZH0jG*Q;GD){+CQ3r&dtiA<i3#2}u4}2GtCaJQ_JR!xFbh5r9tlcfAZk02Zlt~kws&SHRg1u0ubTqL<wMj%JZ#0!eSTtgabeXW;Z2FR>>PqSBfiRI(h5Eu8j$U1Db6xgKbtuMnXO<*S&e~-e%c7T>Mrstt5YLFrWMGp-H7Ze<g_I@cN%9Ky>Y0f?mb*PE)14ouy$=lO_PT?0#CWIUE8WgGF|F}l{9ZAp6wkl&I&Sx;vfhhv_4w7DqQ*++ynJk~f}&D;!7Jo+d6{xv>6Bu|SwSnU@?u^l21T?rZ7r42A=Xs}!!k`t9MF@Yr?DKuo|Qv5ASA&!q&97>*1mOo-&1l6N#Fz)JfMxI#B^Th_FfQ|5gBfFz4F>RX|*S4IdOga@<v<XTX!k(*ZM7b^|!RbD8Jn+XS=rGQM~Y@6prVGq{p}Z6Hob2q&02F5<ZQ$ql|W@ggm~3IGixk=oxhVtRV#F)3JM^#AV<xh;Ys#<1&K6ZQwvmvAz2-dOUn3WUAvp1k3#QP*6P1gy!MM9Cd2eJQ4Bq=&b<Zi83fW`UsYXp{SS^_+BhLQvAHUwD>zMw46*FKD5`tCq85p>5Oi4bzPkdzU|@u<~;ei5sh>~hyjjp-211z^25j^-Pus!DA6eVvC67G^)x!tIj4K^S|`N|J6;GH7k9yt&_wv4LP@}YGvS?s0zm|_Ix58I^j4VlD}0<zoBVo7$(^F6w9+OpAqs$;6yA$>dey6yRH-Udh|x1t^WY<cfwI=k!95Wk=kUk`hcEP)J~p3#9_?j3%?O6Mx~-Sd5G_1xz@Yd*a)7KtNfsx@cf8Ps5FA2qs8l-2_;8Wkshp8cI+rY@(~l(zbWMOj)X8;nWy^^MNTN<WHXapFOBZR<f0VkE(PEE3uXIl3{22eemRPoZ4))!{_(|GMzmh`WII+b3uTG5Xd-i&*W|XE8(Z2n9u}56RXQ|EbQMPWc+pE%6_sy*p>lKsS|C^jQCIKGUUi>LC;kK?OvWwn*b-$dY=3FIF8=30<o9*w)7!SzNBO2-BZL6Mr4|e&D;vzSMeZ4Dd&U48)@DzKSTAFfa(;NDf7-dS9$(9POSQzOo66KMlpLVwWTBYQRh>-X73e&dN*6Z%s2gg|5DMlZD&Ir-L1BC_<mk$*eutgBpL`I<_qd=iO9Xos8*;7juZDf+>Z1wW1RH!Y{9>zP>9bA>eI{S&pRMdDLQioS-&cz39E)~wYD^GV{ou3Y+obW{X^saoL@-~wDk-`0Ln_8-+l+K^{+V@&odsGiQq%MWhbfreAh23JIa8@Fw`2P-CS$i*2S<<wII4vuO&G>=w5l^>Ruw^6Xtn~(&N6Jz~j#(&X%iE*1BzFl_vhg;eG@WE9C)u@qr*$Z;>vAz;S?~Cs5kK}04#$BOEC2v078qSZmM9@rREddt;k);rDXFs&tBuU`HfVE#6D9dODGOblwMuKW6w4^%wKKZBR8o26zr~TdUzhIvD$f*0{$#)q1z96HgG<Ug_Z|vLw&3axD}2q8LFDRHS$ix=^T{v?!(?+EW%mfEBXY^6Et{?C^kPrB!G`V2b0O)gg&IRkKMHL>siPM?mnswkc7~Hef|G$ZA1vITCJh!i8RDcA(=ZtK_eQboStZRM(&v*F|4$M*yIb_UaU)nx>GyS76h)7p<ttmHmpkZA+iAj=PO3vWkwFvIcPXPZ%TE$zNgM8IYoc0K`cri(>X-1LJg07j7SQtw<wSxLuzH0O+5bPODa<47Ux(Y-u+Eb>avpiLy_=--vZ8uc?bYiN_4X#|Jq)>%EA*;6SFK@f`&4hE`s%^Yr+%Gy6^H^ywSfZa6BzF&q@*pnr`HZYPV4h8p4Y6;%GWoxtaDxUA+2!U*bW`u*Rx`OmA1TH?TBX`qE|*~?e!R`wN0y>@Y7zu>*Hv<|MWV>HX7sKY@~fYI?oaxQuQBkon`N7*LPVJm@F~<N;D2vlHI+Mwq8>5=$Ew4-8oAYEpc1hv|ge2n$qm09fA44qJ9`sMRU1f<lK$Hk-g6+)Gf--$}Knj_auua$If`HzkC*wja^HonojS{_oP>Cv_~;@MFd#qJqS1Mgb!NGk=$U9D;X>!NLX-#^*bLr{eDU<aKKiG^+_10B2d>3jxZ@89|aL`4tgYCwugsDy|N#5?#(D+2k8#-gCufuusM8q5r_z+K{j+t8B<x6Y*_~gh~u;@;Yk;4E$X~XS5a{rV#r(v+2e3B6-X=&FSMa`cka%uyEEhw-5WB7l;&D=Cm~0{y^W7{IcJ<lQpt`Q00Imm$&(`!OXF=+ScXqhp?Ex@kV(6zX>;?wN_uH?F;DMTX^jrDK3vE3;f4Zyzki!<XGfPF|MlY<{nN)$R1wwwmveT+xQS^V9?c`i8ChsN?*a5Cr8%EW01#X#)J9h*lojy=_4&U(-GehXE=6Tp!Rmcte?A!y;mXGtzkd}1mDVG|@e`&8wxTGfLtfqSlmq00DG@-YW2c_B+t^n|F3xwg-lq5cQw&1i{ig%r^$As#R8skPgy?bly~6;w?(0$sUf#ws0ad!lsg3dk_tF-L5d%6(LC1U@(j>HjB7_GE8)bCxkl_SC|2-oE2!Me`hYk<r4V};qroe&=Bq>EU3rg^yNjyMZ8G5Aj2X{gWRuHwULw=U8oOK36q81kx@m}D5AOcbWB4`wtS|9)d^MVR0Kv6Ah1vC&XE=r(42zHWi0S`uC0SrhWUbw&s&_D-bP#quw3@WM$=@(L|@Um{9l>Bx25*?N69_3VduSAIoA(RIKQh6R3Dx<(baUqlv>b;LCdPSt9VqzllshoV?=kr&H3DsYr+7h|2Zj7JPOA|>&Q585Gu_?@YrPH7Oey?Bm4u!18`u&++q-2W=7d~Xrtf6ti_>ge{qhp*Kro1pO+FLkO?m(ihQ<^zfZ4>u>45hSp?mLp>zjhJ37jd_h;^J2=bFO%;#NKmP{z<X?`W~kT3g$vJr2}B8%oW}$tA&zNZEtWYp+BY6T8NpjX_XH<rkS5GXI`B?t9*A@-__CO!<>-@u7kTc3fJ<|zgTPCS`g}|N6Jct#Mk&%N*mL9sn|l+hIU?mi@mYehq75&AC_>%^Tv<&JI;yD$Bq5Y=ol$lr!PIE1;rOkB_^>zBuH>BnbawsOg9Ify;7b?<(!W?2W0Ho89FxEKE(;C6#V6sI8-YMrwL1R<d}I+tDoQWF$InbF|_Ya_v-yrcC{Xo4>02+>h`jQ!mnTq--fvnLa{8Yv{>1#8UO$SgFpZr9wd{<!_i<km?c@7=?BKdX0WwhX*#Z^0P1<+oBudv^-vp~dbAx>;)+g&gu`+Ljl5M=(-P*Jy*!Swf^<ccKq+%8E`g@1p!Kt^bwXbM+M42umswSz;wSV3=jSR`3PgXAXqe{%Ca|lNvp6Hv0g(SRjppAccu)Xe>)ekrZ<v4UF5Zq!kw=_40&>6*v$#*gHGcrGA0SRX@KG}rJl|%DL(<)#wj7In?n}8rXtC3l_RwDCTkTxMs`^{Ue)9~>D=Um9kuojeFJy3px*dNt7+y$~c(9n7(3H;y{u@+8xW(C{1I*SF3$1L*OjBd#lSoC&&im^nke0prQpHrg;;&4Fc4v<A&<0?3$hm`5;q{8``h)aP!v;r@DJ1Xr*s(JU3&LWCgu+aX-jt8m>~x}bbTENN)bvt)l0-v4@f7*u6=?Fp#PcDg3@z6rChWvhV<LeHFT=i&!2k+a*XQU8@{LzB8?l%|{EZZN)ev;g4}8`8nR5V%5#G%rAnoZ#2+I7(3&E4)E;;K_g;(F&)J)m)|7HbYWq#ki>s(05g=|Z(+UdcD2i%9f-*498Cdmykk?vQVTTCPAo?XOKGFaZB#Wwg&)Ra`#!J}hj?$mkna(PH|;%x47yGc0^K@7HJQE2(3Az=7x|Dr(pO>16k&YQ$|BlJ-@J~g(UACeB)L_SuX?TQdD7vRcX^mTA*^=0NK;H+iNk&}jkq`?1xC~x7-+jES9IOj@t$FjeHuUF`FT>dV5asP-19!-+b&dqVMNol>Rev6jV5b!Z4P0;90L{=RKh#Qpuc;s8`!de#cz>M+<|K7r;zJplLQd_UbQ=<jfDicC{1-4Vq@C=$ajsS3KogJYpycwAfUMDHe^{YcCp!ze0VQ|7w3WbPYf?)8eJc6I%Sq9l=V@h4}|AlZvbBH<TpnFjmDCKBhcu7U+jCxCaDiFRyQl@gVx`X5lCN)chxrMK3sLXrzPp)AqgpfrQ+^7OI$(<oE(-ZGD6nJf#`LMPH^Sev^=LtW*Vyrd{M=FPCg|+5V+hBnavz#z@#^AxQK{~N|KkY>mPbbAhL&aG1%7!2JZ?H9<*e;bsnymPjI!-)xe*VWp2g3J99XVl{tCY&Oci#C(hs?qs1k>&6V(yP`Uzl&8%RrrfFc-P+2z}4?t;GB>la4W*jO|R5ht;e|-PXk?LQ)vW6)Q^Mmk|jD`Qt456Re$;lV}_*ruK<G)M-RVcRt8Vidq~ZiQB+>&*9$69Kww9ZMdffUf}F%d(u*3$}Rf+7MyKPWcSf)**M@S@I+gksppwuu-s$9A|%P(<MKIgc`pK+LZ`zrOnPaV5-Pz;LXg2S;%wN4(ba<UTI|#GD;wY9a>I+TB61|6Qp*%r1)_1<E0~!6cAa-WfDPd6hR~oMPtqLM^B6HEhvF3cg4z~Vn>~$Oqx+P9zWIZ!tMx?>mVx|+NKt0_Ttb{?>cN1`y#c`Y+XV!TQFHsqifjrVUCI_-M~HXcT!^PYC3lVxy71t=F==rr+JvmilB$O}Of!x?X;?sR$O&e4gWJ%wPvbho{ej3+GdFPgV{NxG7ha~6p+d6jT{;Uy+T89t7N+F(4=RH2<*&|?V0wp2v%P$xVL0q?=JqGsqP9}{^6)CqET%@5bhJW%jyJw<=s>_XSDyKW8rm0fmdI)p#v<^e{V+i?TTgBf41#v-))a>;iOU>~2PWaH<e?wdgC_`C8m5E+v0BlP3Z{&tpY5BaI?S2oZ|_>*8=6bcn_k?M{RC_Kxx|aAg!H7!Yr<`l>_iH)BIAw01yIov5C^KYklmt8UI!Ulf=q(iiW|lJ@(wPDU;czGe%b7*fwk<9n^&9oK4hb2rB*@$^hBS!tNOV4{XP8sE#xwxS&$IWC)zyx%iZIKHbcux-rBSuStj|54$8^H3C67<EQpwewKw=YnVwG_W`v03LXdcJ%zR!pn2<+B0P=jkmC5asYvfwR#1yD#&GH^6-h#L&hDgi=7eJ$ngI)am9@_{B9QtW3XzqBcR6|Z$s=AZz@g;J^4h_!AA-YOxxh?`-kY^t}cln_c(Wpdr;>>}FbMP!gJp~Otcoyr$mX#je9Kq4u`aWgN>&*^n{Kd+;8-kt2Gn)^;dtIB}m%2EEBV_K)`G)(n4w~9iCPwHbxw;D@M^$|4QqPAQ)GX6Crk`q%nWfjm!Cv1%CfGtx8XB|LKcf$ZP(y0ZF50@RwH~FidN@q(1in#%{7~V?c45k4gGAf7JisNJ%p46*O!iF-OZSB_dS?k6EY*Z3bbFZRE}W?Ckf{S`R3y;?Xq-0{u|TVyJDs`ehtKMDxed-k1}r;n&e?@QF8Hk7PfOYQ9phcLWbgdk`%x+R?TQ7t0X-bz8@kU~UnzEe;^HS^6$JVzQuL213TIkJB5mZfm_O2#w{c8bu>#kD!tBupY2>Txh&i$zXyO|}K0U$wSZqLO60x|G>5NnTk&*Kw=l=7LKJVoa9PcIDRlO7t+WqmO_f<E>F)zsxDtFy#YyVb45JYuzQOnoz9qVcjKJ4f|)bI~g*Kl{k+`*8~@+bkp(`#_SS47+_=`T>Sc^UcXgT+r$63ceKUb_JyRkI#{EwtM3MvW<VG{{G!AOoh8v^K8ntu~7l@p0!T?uP_~-8{(%h5{-#HJBV<9g48xM*W|GA5m1abf5xQ<C-R@Gs~+e40oN1CSkwW^cxhC%_9gwLGlr7RuamF<TMz@>oolJCekFpHu<FGU312<uwLGh!~X-Az%ZVE8<%6@CQuaV*{1Uo&S(wd?)`^q$)|Y_b0QO8Bo0df$x!}85)bMxnFFt)kaS}{PSVnxNe?cM?A)A_oH?vZ<~ZU}ZqIrRJzw;yGm)&qE(47_EKh+{MPK*T)pzk-@N|9vQlET{l&c`d{fV^))_$T^-~hoXg7Ern*GB|A??z<<gwP*bPD*$7XshC}AHnZxH?;1C!q<s~zK+G8^RN;m;l9o;GI6uae-Z83b)1D?y6ZUX41|83P0%#C`2{q0SoC%MFLSNvrl7N_3@xpu^&tgJViUo{IRpe^kQ4}u@X3EX@w~v&YXkJuLT*Hc=`*h1;ms=_V`yuXe%fRvRy9H-CQV?XZ@w3l35*z$7M^(Hrku{?i0lphi0O%SN5Jvo^kVK-yrJQ>Jv{dxjYCO=fv%_O95aF0D@E|hxD7^R-FVf8enTQ5sh}K>9F(Ur;@dFnLhX9#8B-%0zc)upst@+n@sT0H5z9Jy+#OfLq*DA7m(DxG%6*ZEM9)KmtpbcIo?;mZrA@>bNy-sg(evggQlj>IWU^xqB_Y2rq{cXL%+&01>BkkEQ}DjD`m6sHxtYiD1*_^9AmXRRdmpWC2-n8C)ia48a<5odPUx$4xY26v@k1$tcWM^2)8iwwH~(<gewGUn2Pwu_8DG2Hes{@RtQN-{YbvOcpaDH*alidZKyJI9eMVc-RO8K1cRVed%gq!5vhi&<XvuJgJ{{fJ*7zX_R6_*ZzVp8DOo<wS2uW`AlR#FjPqLBw^sA-~qJ^Fv_K+?2s<JC<p-io|+{&jP!!&L#>QmYOhRoY@6cCV!ZgTYbe7fD$#xZH<)9i;<c@xPAn@|4&GnNJuWh0c(96>;KH*e-s5-O_k@g{M7#=jf+l=cN`?)gDA*Li|}7Vp%^r^}}dfF}4)5r#bkfVMCi%;=znM{VCKkReDWrmBN>q9Yrr^mD`vs<t}h=|}%o*eEU{!?{iQ9hFoj^=t0fkdoXH)uEb<<~@}O{fdm0Sqpc8MF;MB7NI@cWn)L4v_G1<+hMTT4<+}oif`v@O9wsAHM#`s$cJ@6N-GWPdcarU;H)zS6<s#@geE6@utg&PzOeah2<MxOv&*;u3b67SyH1@*^d{$4P~f9TKGR;+Svo+U354qE&i_>?(V!3Xt0@U4qlNNYk#X;Noya>MrLoLO7g<|B84)6i(IdW?Z;s~T9mca}!YXMaa*XJbwD=$rG0O>4SwPT#ODXj1574f@2@sl(Ry6|kq7~KQPPQv!AgfutJC>wF6n0s^>nc^OS`0o+AEWLGl2$l&Q|)mm4gxEfxysB#ZA!}jtf!s*%)>MpOeK<02`biD2|As&Y37b*C$%m-1CIyJ5=rft2QszCCiF}KhM$GvOx~=phk(h{Cqt45y3xg%?x+W23bQ4p+~K?wRg8lf3?DHjb@_jmYSzEZ%{0=hjQXc;CZPSAz}gP!{&FDePy{&p*}1vcez)tSJ)|whn?W|O8AINm7>oO)nZ1n0-peRpXeQ<~c}#^uAptyNcy?o13%JRv3cdz1!e}N7BUYytdUc52bDirm?rTzmvkk;ifqoAY1}z&!#CIcOOQ`ImX&_M+O_KZYYH~NOY9eVU-a2T>l8P4r9iE49GBlkJX!(^VfINL)6%D9_I+}o7jO`f@-gdTy4J)BlMwH4B^7O*2TRq%lG&u2uyo4+zGxo71gB(^_sOHpF^++<TwLpo0gyJ{so-h>6-IGK7=f;d{Nb)d>ObD^?g@Ur|=rgw;B|KNc;PkKBRiThS(7Q97!v^DGt?D9NZp%_CCt91Wjv{%EHYR|X|L7*iBk5F$qcr{3<8VlCswkhuTIc4tqFj+7PIv$<^$kGEQ~@V!PE$<Z1Mb9ejSZ^=U~2J^QG&vo$I$Ve<3DO?(V(lZ+^aO!>KJ(lOTtqwR5hcGGcSk}qvINK6abc(TO!yK%!?AT3j;s^(7wBbt0Ib=HD=>K7MR)QyM@jSl9+Oj7{Oz}h;qyZ7QMe(vQ9Ke4V73<^!*7wgii-;OkmdI<Le8{4}*2}N{W3_`$cX$!;qAWSKUXeRtLB&wI@u}a==GydPrno+y>IT>E|)G@;X9Oje&-JaimI}5UDb!Hp;=vJ~F4doYg!lm2MFl2=r8@*91L^g4ch!j9C)C%FzBCDoyQtt;}2>R~DWk3t5W7%;X!oD#l;g`0zLAaxa(iy@!$e?Is$0Pi6-VB^YAM2GmDX@ptjyc?LyYY+S)*f9*A*dlp`-$}VWOuw4hBNxiRh5<bTtyM(VM%&Vtv_}DA|K#zutScx)r0^HD446Vq_g`(2(1|=3XzyxqgKZ#^=HEk-Z$aDURD@Dc2iwax6DOmF}B>qAn6(}YdQn)T<ZL03mr)Yt=*%UZ@wXC!)5elueDYCA5DxPWI%IGq^?SQ^EfFW?Gfq48#axtrvdquCJ!mnCaElHFR4IG(Q09K3{Cb~UAr$@r%YkHLKY*UgZ-doV#cB=W4zbzK`nE$csOD!|y(63evbk=O+9qQ%<aEzcU(JAIp{4U&6R4@e5`@(!!K058Dxg!nXTid)7G&o;hvKB7SW-6(pAViDs4j#I|h`)3nU}={!6|-{opePsH7P4}n&%<czkdeQ}$Y7`!c6Vn*I3jLD6>m0Hp()A15$Rcuw=8fv28F7ord!nTz_qSY+_JWR>MDpZeAOc$PszU3q{iK0OK;asoJ<%%32_YTCA2vtE{jYAf(>K3((OBao^X?W9lbQD5O(dZ|7pU`IIxZ5Z<lADlGrWx$<%!j?rz)u#z4o~I9@QX_9D<GjHH%&DzP^#)6i2#VGirVquv=+at0bSxB!ffR@{OaF6&aaS$*5v-J^l*o{SrE$D_SZ1R;2y8DBDAa$hauxg6}rLqQI}#Bs6Jv;oAC$@34aomcbd9`%_UeLc4ykW83mYLBH2lF^U8NTjxXL~amkuO6!Xu$gJIg38o})e*rYb}^%&NEeJ?%~~4(v^O3F#Ezwz4cTrsMvH6)zx2b_%YUlqmWLgW#d!mjj`L*ZbE)}oeSdMjm5XlV8u%vkZ=iM8@s$#OWU|)R27`+M!8k62hKXUOKU6$UJO1S=mF>EaJd%qow3#9=vnL1K<Lo&wuS$?aBdnBf=3-om*^A?x*7V^AMJwX%@-5+ZjED8U8&QtivDN)h;54B<gnJWoBWjl!fKDhy7ebiccK9H!wH$MMPo-O@m^2c@i|seq0@y}zcO`fu+3IH_td*B~Z8ePMLGJI5S;e0jRc|R<g7`e9X)!ZeV5%(kQce(sg`nn4HLhSP4FzT=?%)woe_W1LuH>q_sHWvGmi}LG<EL3<3U(CPvhM!bIip)=jUJCA5ijsw(#aJhXGy{bR#@%(NhB0KB<=?KWa9i@Ay8$V(|X7$3`uz^eyaRbU^Nq`0|*{OLFr^`zHazo`n&95195ZgALz6^Ns{SU;?2^FF%{kWnAPCqD~*}w&`~u^<EYkD;zWAwkVl+~E!Gy0X(8|Q-BlI{II|7-+PkoBOd6$&6uhVHMM2VTaDJa$KqV=@<QX5>bz^8oj$Cgn_uUY29iP-&1LY~J+g6Y-P|HyMB&If*xM7D91zJeggE2v1_+OtwdDx-;nYF0XK>~C>hTMqZ_G4Wpj^}|TuGn@Z$&Dq@t$LtV(&60|0Ha>DO+3gV=krQmwWN^F1X$CO^=$aS{9?*8kq4(!bfRn?a`e&Z7QUQx8o2B#jHRFrflX#EEU!(AxPoZBazOczfbrX3Ue}65Y658W5qW8ocTfqhh<YVaGELU4P#8hdf`kQL+w)ST_mo6Qn%QnTS$Fxq;0^h~K(25NquMpfH~;*JLB&rrjubk}M*L*0x=v?7^609@j|*#2$hP8z@F=N6Mhcf46eSy$I;5juj!0d0yXnxntJo#rBvH;S%Qx+0)>9D2YD^rVygXJFECGw@VtNcb`9nWu2Kx78D)a5+)1i5N4)G7dGA<?s#^4F)1PtzJ;6m2;fTVbG31-)IT4KD=t6&9UV)8LEG2)n!DvrHQa!}#8N`Y16iWHJ&+wg<PgzPQRqJ;e*%xV2>0FY_Mx7A7u^kVbIVy|$k*TtW>iMO^+$iBgrIt|-3KAtVX$-}q6xcAyowDzRq1Thy@S-gL=;s@#j?q|d0mjM7wy~njpl9x$>k59!b*^e=m%VuP{-Z@G(Zc`O%^A(?WU-2+MGs280NWx<jb9gr#MgCshffo1<WB#JvQV64~3ceuRxb*J35Yr^gY&AT7k^9Lt*6$kJ=&j9y9haYoi*qafWh7fOTVsB13V*i2f%9}&9t~(Jqn7aO4?d@k<qvHQXxe3BC4?0zwDGYP2$=!-=!psrzY2YL3Udnyz@p-*!s&FdebJr0pg#mU0|_bt7adg11vVMrl|+JRH7a<byQ^WxCM7Uby0EHwFv&~kxomQaeNZ3tDr{<In{boZydqhSD}xgQW+8-B<BpjUQ`=01K>0fM#~d14ex=OMv2086yM?~C@q+in36d)h4HMur$?d*k2hPyaP7um8&^UK@6{AQ*-zL)Fo__Xhj=AIriw&~Q*r0<JYs~7vHjPZvcwHzE%GrP<bmMM_k5U+%>_is5M*!Cir)ycyGM)Hu3}~i{5^&44a+O2*yQxrx#l9qd2yQsc88gBH&#@zl*LOMlTqohGBN5`SWLlnapEUSo$n=p;;&9LMvA%*J5TUCk#o~A_F<lG5_2qf%2TWDMDrP9R-yxzqDDu`l^3cW%<@&fOF8_oFQ;EiYxKExu$$q9=fom|o3ty3^n2ucy4{S^*ztXm*xYxYB?1JG^ynTQ+?qMc44A)vzwP;M3%$NcOhO4{^>NTVx!96xMYoPW<+Obf4lXgp3a}e#QH}=x;+@%MY7TW6`Q4<X0?+s8OLCq8hA6O6DBQ6&^TZ^!Ofpo#YWGNJ1DM3P8aGLe6@*Vj@lS;h#hA|bL-rwYzl)y8kcRW<O@~C@UK&(|LKzEymtgx(LqmoIJa@4X~4UFBN+M0TEhk0pXIi-7DY+}zdd8mF{I;Di}3#}NJM%@Pbv?A`mq~FUaCz22N7(}Rp8!qz`!`$L*g)y7``pxu+Syj539$P5EPyKqFAOfL4%oZ*7;FIwl3E2lZE7Yjzg)G&ls4%kf%Ummk+f1O0nxyrjxd|5~xhm_#J{;M(qRe5(29VDrh``d}6qt((=zeOeI)UUNvBdpHBY1)3C5WfB+m^B`IHDfkc10woa(&`iDAY49un#RD)EXYx?-s2(Q}YhGo3E1f_5%%+)zsC9h~tf$+r<r7U0j{Rjy(Y9Vca(g7gs1(78bZpRT&>!b1({*rhf@m3uUOlVgH?0WJ;oFL&`MnE&NR{lB|^(gS|G;p@;6Au{Tw@qcd9}2@N_c%dG`#ZY!&2E^tnA!RULiveAL)jAFbQevhcV{-87xFd-$o$#%i_1`p*`Wf+3(as=SYmeK~XjEmRcSDD0p#GBpRT3ae<>b6w*T3rE>JBP7DTdKF2#H=NYg{MpZrZfxTX^5=VH7y3zB+mwhat#7L)IH*TM(4COT?!r+8z)iU9)P7*lf@R?>J<PZaiM~lkjcSafH%~UT035yv@1z<POK3H6l|avAx=><#vs<^(&<$Y7Vc7rEf^W_=kD<6+$BS}H8y@|76(CZ$YlQ}*d_$B7EUshp4?K&D<-DvdO*xvA?5SGhjV^quqynrBO-_2mTxo03k^3x7k4}xJ#DI=CE_1v_@2ApDqyZJGOTrbrB23j+ZpaM+m5yxHu_rr3X0L<m$OIM-&HjS)mCgi8~8-6ao>s!lZVC5UxWIJ6RZ98x+gqA4OaV<Jhzky(G4vdI*lBKjT>}-Vu&2eNcPmGs)IrQCIh*Je|w#F`N%Uw2K#ICioXIWya&iND5spVc)QSOYltMHNb+MCNF{8-NUTr!IgEBOsSmRVyw>T3)$IQ}&C1I8fP1;Yg!+&#Aeh}OSE^VEsjwkZY5F`$4y}xa4sz~AGSL_H?TJMg>g1D;X(&%xY4{92eEpg^kH9D|-weQt^HJlmk1FZB&|SF8-Wce<>@KeQlG&Tmvf)dxKTng<*o<5D3acIEdF;M17#0u-m3(E(vIaE(DV=GKm*k7Mj|z3_HfN-tP2HZl|L74v74`a6*jq`@Agr;j2>&lQ1}G8m{sE|s=-y73G&U_GwQ1KMu7ojB*OHTpl!E=hCIQcosDI8E!ZRQ#WDoo@9Vo_yP)Bwe`B)-X=um==5;KW;y_)TOQ|$*ArwlpgvonucVlK&!7`b}LG&PfvIAx7mmQ&YNh{`Fa+%&E>5C9Tcs>x7HCq7rF0<ftee4j<7&B<V>CSS8#vD5%xZA82^h|#O{L?m>x4{8|uW(e&Ly~-gT&7-5)Z8B5nb!aiZ&b@l4!eQ_@I8@{c+7Ps=FrH|tvxInI!e$i5^o7l4bACjHtY8HgDM-EUmX5>lk%(Ram>16;_<q~RD><ept;Ul@YEloK9<Q;;&D&B%K+b_;6{?{uWqyrg04U9}v<^)O5npBpOug+V4ePZLuzMBZkE#Z5MT~KfyiY*|Dbs#dAiB4X_u;gpl<69nl!bQdUx`+WA2u+?J3?5xHf8521?Kh=U4vShUMZn6g9M8os_?Dg%NGB<Kj2Y$tNx{|KvhjzcnKo!j#P}PgHS<vLnoNT_J70RVIiqg*iB@F-BcBe%j()^LJ7sFoQiq#f@M@lvhHbkRD`9gJ<+XV<u|7)XmP}sruo^|qEk17Lk3u3pzt@?dudBNpW4nY^qhIq)S-`e%~y1e9^eGPLjjkC3<%-DAP8%OAFP72uN5QcQBGzN;<6Vfn;=E#uqP;93@xb`fChWL2q$n*mnOhiBqiF#9x@<g=)MEyFJK_f!^7dZ<V!FNMUpvmtTMHS_e0Zo^Ugo#4n2cZ!;#lOn=p_Q)V{_@^~g0euEdB~l8_U-8ml%CbQD!x5>%8U1g{$1RIhR_!O{@1fk1_M4|`gfSk-(4g9jbXOX*^Y^6aSzmP1D~&YIgKKs7SN5lONbYpIEtVGH+V@g-74M!VT|VaMc^#anRpGGN>&El28)&T=Q7Q!1F(D%m31fRGg^UaJZe45dRW{3alrCx4&*_$&xNpis2U{pT3=Sr3#cIiXJfV`J0U3_%NGp-vMyBblZw=_~8vy>F86s6*FpjMYuhF|LIPPY|COS@T9b;puDO9b(E~Wtn&0?lb#18r7(0B19@n7y$JMF0D>)N8RXkz~~XGii)r3(ynHY!0x}T<J+eiN0o8n%n9~B%|rVfy}XR!?06gK@rX&ACQydeiza%|v6SloJ<ogpBGa|E1-nQk=KBUGNsVp7$O&dse=U#Sn=~-)WtYzQF@bkqr&_P^+ZEGMgLEe@#IsXa`E7k7+Vx5f&bKXey<#`a_-uz1EP`gm%{vk>6s%$6E_ekBc19K-7DAPSJ<Hhmok}xLA7zPHPiFSij6zO2_<O_%6ofz9ftMUMvaLJzUVrSF5}^7A2|U<_$d$0f4gLgADV%2ueCi8Bp2XCH-rX2y3oa%@gsy*XH~*k5)B6*0c|ydet2dLf4CoIM1$4S*(z8cNU{NT;W-jYSp@MUBDTS<{YQ`b??ewr|b7Z9hK?)l`XDl1OdBg$F5^l0sKDskA%Dk-}zbIFq+Rwa)URD=18FuwC_{#0eB+V{<5-Rl0Hx^a13!}mFnXApsC6LRmopo1NM}akLS}5<mg9I6t%)%p*xyu5gbyKH2t)Nj!o3es7iNnJRy2U+-6sRQ(D&^nm&>t+QV;x0eRVWbpMiBh~&=|eiRGGjMGV7{zuocSmF)o37S5@*qKd5rhL~dI>HlElZ?|;Ai_OkhEYNO8S*5U;7P_-T4l@tTu+JS<i#DnP13Z<sQEtC>$dqgl}BKUodhO*EHVx-Y<tV9~Wz2Qg{H4j^Ft(C`;`|JTt9OI5=Xr_EwBt9z2ByZQl=~5W8qmk96F?%Crllr=h)+VOuIc@vDu10+uuGiT<w7ckNR(lYH#qLX)M6T+w%HE|)%Z(Q6SiOSWQdfZWp-omk6%gHQT8rOacFL~m;FKJULXG{m3aGu^P;t(BOs(NbeISFT$O+z(&<U6%%4XoRM~xgSpg<6LinN^P#iZHrxQQ}oB+$c7=m4c|C61`B3$frx3CLK}N>#xX_yc_#N@Kf^csL!zk(K^H^2$eJPcp!tlCKRUv;euD-3feN7H$)VF~{=mgNUc@2*~}4#xL#*WXD7Z7TTmZ?%t7zmne+k2eOkJ@g%%;7RZmHM-nPb|L1g=vyz8o(Wi`wvxx?YHUps<pBrXLBrSGcc0SwC_p@qkB>t*rrnpo4{aa_>h(gr=+*mgG=}wc4?_Q;O3!Z8qrJ|9-r&7EpfYYYopu#$!LW@SHH`7PZemIvrJMO*W;!sQWJ<QB}y5f6O3T?haW&Mp8vP8BdOPB}@f{m4akxt9`s=y>o7Gj_(-M(Z>xR_)nn!2w*+XtSp%9b>JfY`*t<Dz6ZGwE}ANWIaeyup}J*sE}P`$HtGNKW)4Ix6Ssa)KeJ*K;TiGygMhs<JCah=cok>}(BHiU%c^a6l{*aXsO$yv#qGee3`j*Y+*1UlqhPlUaRk;cYQU%FoR561!~e`XQuqnqo(d-Lyyav~fe)F?1k9MOOHl6h#YgfbmH*8MtvoY&crJg8tyMq??rkG(HaioFWifIiCz`_^2O)i=~}oK$#*n$?Twb@_B{EOP8z3{AE3)!+dP;Jm7~w7Yz&t;z)n!0wqJ*`FYN~?2d6Z4C}99kUKAHpCktRgN`$BK87V}vaM&_GCGFs)&uI5cEP)*vR(3lpTo25XD6dFbgZ)~hApaxXNKjW)watG1P2vYsX2!j{qf)M@X<)btkJB&%KJj<`EqW<M&808A^viQ1()8Ad-qJubc3N9FiH^2b{eC2oDdCZYVhi@gN6G~1|Tk_&kuYB6=f;rr@pRW%IKLJIxugB8%vQ8Yt3<<$@3C<jK`mA`D@7;Wlj>Cq}S0+v0Vb5eLOIPb=idLt!}h4>%tzvXI%>5F<?c7aDRGzfz0Z!+3RgIvW*jP>TJzoM&GlAf;-5ELd)cHN607!#PZtK7p^;UW5G)m0SCK|J6Y~>PiCj;H7F;2WMal*z?S*S!fTd33TMC)!6l2n?CHuK86OW>m!ausV>&FFuTbOJ(<#T#VGEiHDvLV@JO%vGGGM&<d^|Zb&nVma+)TUm(iN6^wU?sWM;QG0$T8&}tyo(nM76Us@>%ja)gvLau>NN5#6L3h2i?-Js&@nM-Uedh9rSthT&eNsst;KPz#KO_7!h1`Gua&^3RD4*FE==wvUqmRPZSLHT9Y1F*T5LD8J;!B%%%kxWW%+gDhZ~c_+(1m2^5oCUil#WI!=f>1d}O6@5}HMNz*GA0ZTG<4CbJyw!Uj8z{5fv(xew_tN&4G`Oq^`6C>qjWi7-IuLQ|Xfr%yjOi3ISd%P7@f5bCv*$g1oa0^{{rDt#*-CnxJjIw;&6@<ZF&El0jKZ76>Gn=SOh>NSZ8R=A^6UoXUV;sI!uuKVI42tP@4?Iwn!TTb$D9+aXZfFG2KDvW?cCA#X&-F=*Lb6RrDz3MGcB8C80x3P?kt?L%T>@{EWG?69Q>!z1dCXSm*afch8Cy)H%&B+HK9#}*tFcwTgg^lYz|svMi%wb(k;{%?CHbD79=pwe0aq|CPX<R<Fh$OVPyiCt6P>ZR@J^cIffOF@&6Zr*P%f)u3{Y5g!jeVU0%&w!lpH8Q|C^-lEcMtylb|BXE^YO=K-no{hElLerD4RHuGZ~o$Ri0?@iu|NSo5nj;tE1s>FKfW=a@(Wgcmc9ZWGaokS!D}nE6$Sd13-ghA21)?@bQEP4EEin&Cwhwye^J=4lco-CiVRBXUgxHri>#x<gz`={(SQG@IN!u_m4HQi!^X!Rc6g$3hhzS6wzaq&U&B8FAm}P->|0X-tM&EFnq%fM3|WiG75E^-JVI{f$l&i<l6!m#q^GDrfvMEe3&A+?W%L<T$bBrn#Z5i;JA@aWgyzE@xn2x+!n=#f%w@Z-Q9VCl8**fN@LL?#6>n7YEa!PC^~O)G@zz=Tu&&`dZYMhRA&AFIqN%WHv_^lGHw<U0OCjh2SI|iUS@Ex9IF8olqWSUPX!mr7O}=!L^Q9ZB&C3->jp|Ec4oHE1$OD{vt%k3+n;=u)1vwJvm(mVJO&Pw>b;Jz%zGjpH*a``r^Qsb!eg!cl&BKUj=qd-yWbs*d*s$+)@lP{j!RY>DQe02jFdLxBO4|MqbR5lQ?cFQ#dZvlLkdc&#8;K&=@R9yLCo_4a%0OTwNF-Jvf(m*Lf4@AHVxHyFJR^eLHekO2d#&=n|RD-~@wrU&MV?DSvn0vsjyt$9DH^@PoPnwBriXc==CKf`@(0RC-$3)gZCkFN=f*?}o#J(<q#(Cd;*D3xTCrP7>wKZ;oDTr{|Yp11A_s<41Nx@jx=G#?1bu`SCT+ETV@_lc!6RDA9^l0G|PhedH>&Z>r1jOFuWk5%^zRT9~zDJx3IZb2bFJCv~hfE3S<p<DQOZt!EdhBFJ2K%p$`oy83<F0W4mOqJU?aq4Z%B&pBVTDsA87`sf0n+%(hgTf~&iHWf9-sEL|cRX^}jHXH&|Y*`u5Hx$q9y~fBr2qRa3)1v#2-y^gA&&Nh$lI`_eeP(c}j8_d;T3fIj4u&Aly3!?{L|pojf7=+|fu~pSmM@BBV^JzM4!?I(Od}nVQ;oKo#WNhn)E3vq-I7{dMJ68$b>5qih2ax*^*1oOEz1`SwEh=Kt&mriQV0TF62#h%3dpzxPHXx4`75r0Sv4P^9pt-1Q#G{;I*K~hI3QrqhkylOmL`Y7w_*41A2~lo@BWsoxTwvM6q~LgmE&XARuxT3`EVPn3Lh?g$JIzfhOvc*a*o0#UNZE1LI)bnm23o>=!#R`jWeH8YsUob`fK%2PiGbGGj#R5N0Y=_W4$zVGMo|(R!D7RgLD|6r8{@OnDvC{cA3LHz)1U`);l93b8_SU<}!drH$%$Ut;ZqZQk-T8epA#QVlo>(ED4NmL|S#o4HjS}aBqURW{e}pZ{Njq@*_dL`wF8t7%$`>=43Vwy@AZt4)eRQjzd1mQOVlg@s1&zW+ZUWWlk1~71vlRGV}MMzNA>$prxTz=S6l(Gi3h0r`MiX^lw1VW*k~BK%h)rm06=purOsEaV2g-`Xhx#RNnB|#X4KDS`@z*Ee%FEZ4X(LFDhh|%*+f1YAydyJY+*>1h0|t1yI9yv7&de0<(o0ga?3nOzc1Erdsk~KZJM!P=*@Igt71jitRBLxAvzbXKBEqhHFzb8|f!Y1S7bShGx+7qENi`a)@-YZ$MO%&2iZ+3`dqPL#fNW)rJh7-7i$pc=^_457h9;utBJoW5W*KaZKG1#LnChsZ@IEgzjSggg|vfJ_08W7>qQ>(N9$8q<8%TTQ+lJk(N-u0a3@?8RW(?5${2_?F_vsS6>=P;_Im*Q}vsH>nd~%jcr)a<P(=(%oH=AB3dr+Z<k28LEWTpr?~Cnf~1(6l|%FJ_+qn?<zo~6(N7`rGIwV&*2Ser8dRwZgq}^^7I52vJxwO=3!hfZTYC{F)HawoVJ8w5Y0%ZI`dcq|Q0_2EEOJZ&iz2f!@QqDnceXFc_alep@RTF>B;B8(S1j$ptR$F-3FF+A5IhjYiY0kU4S)q7P7XhQ5sk||-csbDaTmp<z*|FOmjoUPSp?XnuG%LZFQ^~8)L$Bwq!H%J>Z+jLJsMxf*^()d@~RnT>gvhNxjChboCeUGg(z>Y{dykw7Ohsp3Of*0a|7U5`)nPBicSc<zj<j`6p5S<r#S}{D9aaV;8d!Sh5Y{y+j_Q;+(zykT@g<E=f*8`ZZYvniRe9nxuS_Slfc}rNT=WoZuZ0bl=1%MHdOT|B3Q-JM}$dj=a|Xph9#lS#sZ+=qye-k3tiKPcACsSw|bZGmlTXPAhMHeTjW5E0eEuciKb)6=_yz6EY<`F3gK7<7;dZ3Hkk3)F;oYdZf!{)c#?~;aENgH5AGT2@wY6wZa+E-F`LU9BzEo!goj^7gN^%WtvB;%fX|y!d+*6Sh<Do%m-SpULfRMB55hGeZKD~lr|?a$K*qM@u?uyc+2ot{$py5tUs7vLqmu?d>Wa+@6~DDT)2MS~FB=07W@F(L)6XNAM0vu{ixD0IgqXRp(Z(FnB4))JF&XzE^eD)b-_Zb>9@D6(_Q_L_Qwnrurh;5Hkq+Mg-iJFy+wqDLu)3&SM^v|MrL~Fyme^3he;k$Z>sp{<Oz+C2>tkrBk{C`|Z_<|Q>Nf@GkMIsHLg66~$tLe*byIVI)Noo2g9Q*pMo@{65rS~5GVX?}-b<Gh%T#wl#CYYsG4OZHNGE()d4F}bGnl-%yz}Ts$8u6*vXik{xd*icpU(6;OEO_NMfk5Rqkh0T&zhIf#AH6Ff_H@KD5_AZ^$C?+w3-C^q{D<LW5f8r2`s@>9R-_F!&uJaN&$ddR}#L4*-MCUYHkRUqQbv5PvQ!G@YHz@K8hKN>N|A6H7*vM#PD3DUQ0`FOs%ptIuNc==JX0q13zl;=)k*2k*c;Iuf{$gX?-$8MD=4@USQA#T-+LI^zNDu^10H8h#LB!VwE3)5R4$5E<@-_8iE=n>rfq9%=+u|7C*+!FdoZ%likCrRQ$fkX?bo*iZk*rvaX8=V?kB3+U&~;ph7t`c%TSHY;RRJ4n+w@6Z%bEzP<S+(5667<oD!b@T8Vv&nC3|>}097J#tFll1om<h9*CphMxzN#d%gHx7s|X4;fP9v{xl(dPBJj*K@{KV7<<utN^1q*?%zIXi(6=K9nyHTgtU}eead2(dC+-A?^`@`IfT1BH4y-sn@{uHPhJ)-u|7xakJUzzEI7HV>{Zmpt_)xtTiPLJI|w=#eoLkT-N7wc=*8MvQ(HUA9hzro@sC4;YJBlzwI}~9vd$8q$(H~^f0t?4*%htj<S?pr!K$UJ(vazpOd+ESl&u-%9;7XFea=;O&u|*2eL{N?ThQ-`dhTAQ*JiF7ED1giYp)aKW3ku3^YM*Q7EMg9N})74YzT5Z;HD#b&fd`p1-!!GM%zDy>SnEV5!#~3s|~xrQ>vg{nBVzNa#1RxUmZtM9ys49^l!E=T0n$e!t1pioYo(pY2xIllze)UQ-+O_7`edvFvCLzjo-W0D8k2;WVyi=Mlllv7QFwmo>NDCnWZjF+OM&F3wNu?t=x0g-6l@Lk`lp-J)WaIy;*_qAnKWQ&i6}Hi&G)8&U?o=b2A%rUefVR~BimmEwae{~)N}&qmM!BFiQ=*sy-~Sd<w^azS*yGH$0%OcYe41VG&(Yx2BN99_dq>k|rICQ{XD>bacDN2vdRz&D7^7=C`Lo<^BMz+Fl8?!CmIBn7p6f;%00rMvNT6g(=YvA>gmL)>r|i6eD(t01^D^%efrhD@KfjXcEYl0y2o`k${|Bt67OdO=orDDGVjZwwXN3x5O4EwyWzH7YVx55UM_wzkWY#T&kDB@c>tMw){ib%sCWJfL0JGLDssc16J{;N<>d+3zCR#tSbhP(u4kW`4az{t-Hf@EfJOT%UOf|K-34fQIu#@64-#GXj8|=byrU^)h-X4bfzO(4hcw7tshsx_(rB*xPaP9BfNnH#<NNmI@H#Vhq|XX3>0;;9F)q9{qyC>D39UKMqtt9zb8bDy^iT)=V!zm)jqZt-zBD-T9*W@t7O{9DCfQfDl0AlKECrp<${9wq;f(d59->2I#Sh#TmrW1xmnIfy)=cB;K&_s8+6bkaX<h3*!zY9dI9E@NJ6y;#{KS3uEF6T=`Vv(0)i&{6;Vn<<nP^2cP5{yCL$;8TS@8e;+0-3Ve0t{ru|5-%J9qHsV=a06@AfzwTVSPUdEZOrRI28Cw^v$`}sJQM9ezgPJJ;9XHHvOhFJoX;a6&xJUfzIW#B5wV9ibebHHVrHl0qp(+J@nIlt$^v@H!-?YB1wTQTHZyQM~A)M{4Edb20w_Pz_qy@A(BdlFEwC<|bk~tI2vBgL^n(FZfp-?bd0h~<M`>_^7<>mQ;f1;%s1&Y0y=Ycj1krJQ&HRP@1+`K4XaaInFbD+e4f_50<;{;{>`S@gQ_-B@g%C(gvFy(FdzqfMyX)jd(v@oU~4FJKfC*1^y02Hs7h$-u!^l)`;e(zirWeJm}y;Vbxn87cJKY*Yj+vPQk@EU(kK4NIv5DG?HnCm8`XVrqSI8sl$Nln3xZ;NGl9uo+9Xf>be?@q;__F*S#8z|a5vt37oKjNmY&Cm9jAiyGK3v2X5=!if*5fyNFq{3}Pg*o#93?MQ9&N{H>Waf=IDe-I|*L=`+jT@93E^eh@PCGOOF)N95r~IT0F>ijP7suw^krZ3FR(RM9>jdWAq>^k=CG3b2Fsam5&K}%C6JU@elHp|FA>sW8$gKYjRHwS*_(JJdz25H4Y(U4O>gx@<Qh61gS=tq2Y^1k5I2B(d3Y+sPK)ElQ`wYYZx*!cFUM-`wM9kv94odAxxQIC(lq`_A<KYsGBd<CO=?~l9`dx`Z<0~jLb`WZD@~7D$80*RwtARmbYwYXE;&KVYVBp$P7}G<%Z_>EQ#-F0}T@4ik37x8s?b)xBQ*<jd75Gr)C!vd>Ol1lUm(u$CvKaTDGyyBXH8V06qeTKkSClUx<4ytXU1m^%xeD};3dx-Nrh!%{&RHj-VH&*-@jWx2eUc|&S0OVtp6*Ud2qZ1$9N1W=aH02-nC86`K{pbN>9A(u0n&T}I4VtK(Od>HSwi>M36vi1v&aaZRKg_C(*#zR@X|5EH=pWM56{mf;N{VQsJYzb_)D;%7f!1my9`D*{U}jU?3tG4T$^B+fexnthdVH#7VfQr{KrO)OG$VB;`2b*B|dTKrfLYvu=+U%6Q#KClg&2~53@5zurK4ue)BvoKH0=W8M^qvzZr<=AXue(-%$Bt_99K}>z-*Y=@q^zyq|X>?*>#G@ngAI6C5($$06ETt5w|>)>ZN?Dl8k1oeEpaae2M)Z~WJl?fJksgY_^Tz}XTG#RLz?yMHWFZF5ZabaByCmb9ivI&MB5?Pgl4JT|@0>i$61C9K9Rxr-?Z#58w$S+l+3>$K7KCsu@v?<+_n)By~hC+#qjxsQwieF;eaL|v^JfWI?9yLTdjX42NzZU|dmDMKJz83)#r0w_5?Ixvm$FJFspA1oNI7H#|0ok?_L3>a9;vP*n$fTM+@d>iT$-oZ#3qGx1MfU8hN+}d7C8bS~TH5k-xqjp~k9XQqT{sJk|FV!uB4}7uq$90I}2BpD|x%_bnTL2#Y<Pli`(9_lTqeDsrJa5wykD)-pBG5dE&H)m%lAWSG9O6~8QJD~YU`4iwHf6{V0Xry|SZi8AswK8pwA`XkAMY<vODoXZRuTJ%B7S;rC51l%`<uz8)N=JyZJ4^--oadd2*eU}^dknwH|vkrPr5ENk<Gb<o3hF&|GHJsR>VFIk_O&YJoCi$TMd_<=;*#<YBq3+q=^aJ8&gK?>oz6oH!8rkGhBv=EN@22#EIA9B>EYa9us}V$C*d%?-p<$7B8=nSue>d3<%bfE?ferTo4564$(3xU>Gk(S9ubH89h#&ZAA(8h+WfJ8aW0oNpikMXqzGb3|=5ZwSCmD%V)~X+59r=jG}LU^cB)B`4^tmhDCFKPpO-^DBU$zr8pqlL*R&RH)5tPAh_5(1A;L&*|S`+w=lt(ADs-zmZT#-ZQ%bbn^OgaUSk}7b-1`cfUDqumaGpH9Qv@=Rrxma{*zP*yD02{v8z9G1jVufW=)dq*Z>Uc|3)8OpgAB^6MxsJ#p@(kLy8P~$Q^VP0r>YF;;c-rKH3|k!B_V16RXL&6~6JC_gN+))%LZKO73{*K^r^=!-xnYd*761*zI&!qlVZ#i&ECgqjwVfQ3#{{4icu`&>-O*;rfMOa-=xYCvJm)+=BzIg#V`%b0kdPBVqJ_H)X#Nn)ebewi6A+m>#6A3@#`5F_d|Tz)k5HO}M4>-IDbdndey}Z$5L~jfmU$?|Dbvi)<XZ!%b$io8Xq+R-luLrY^fqJ?IP3d)YgiLSB5G%C=6pvI1$;8tJEh@=Y|Se4<&hP36{ZIhvX9AHxh<cH|T)FP2z3K523wk}seoE42~>zN6Nb=YU`zB{kw&xwTI7CI8#D8IV@s<!qFftUK&$R&`6tpfqk+C#T&rbUkfF`aynxE!^?WoS-$=yU|>25F?w<(ma!uW`~Lp)Vi9epIZC|tZF3vp=i*edSqrnT{S)8g62r?-I)>*_?9-d_=dI@TA6uB3Oq~UW@39gadhy64+b+=!azb8N@=#IML&e8Chi{`wX^L^X-HLEx5zlm0(hz4zl-G*7tl;P>cclPSApZIz~%!*cMO+}HbyDnf?R>8H2|a@m^G4%MnP84-^ffq?)tE2G^h<GAF`&r5YMn)_I?33l$cY<$~SpBFY%ZOO3v?V+P*|@i_%3zq0Ex@!0*(@Cp9u2p7igo1F8a*3RFcQHy0c!vx%)%B@n#k8BTJPF$&Yd@+O}WB2-li3A^-fLeeGKK*&GMoXnkgAKyD-r8T^)F>N20)?HZ5@r@~dBoW{jkdUr7`jg2T73K-&wg#gMec};)3Sh~gGsRdXdDxy)UMBBPdC(pp@C_E?bSm-M$mHABZf4Ls4(R_nN<X4Anp(Z_<rncDJ5~=G&|co2?&0nvMbv);(V3ZmK?KZCQKmgc1$>^D8|r|p(aQ3}WX!uZRz~(RosD$0d9y)m$}#}T$K;hv7KP)Lki`LLR;6Mb6mCaD>V1num;)X=%>n!jLGhS!h4E>Y$oNPE+jZ4GOJ6r+B_!O}U^S!i0t~ukdjKOMV`AorjM;HBMwgjRYGo$MPxM>GK`?q^dOe=Gu~3jIR*MAPX4~ci=ys)#QWac+AbjCLk!f&uvSnURYwwiJ7IS3)A|;%6f`-f9pCKjt%7uA|iKuhb6E2^z$zN85Q@!y0XwDzPEKfQ0l*+%ky0#0A!)O>!A`deRVS&G5opOkQG;A3Sv(uo1k!GhEose^#=A;eGvr|(RxA41;TYOG9+9@!Mm+aj*6tH&-yf<{x_=u97+P(P}PBm2^TDBA0(spveD$w}WsD^c=Pic95M*qs=(GS8XVCzr=(tlY_JWB1F7h~N5h0zGBaOI%a*2${Eqq&+<o-pExA0w|&F~i@K8Wq|0a6$G`7ldfKRkD2!E7DZ%D+nQGV+@ui-<wkVMfbBmI+bMrYIGuA15&{F5Ozyy^ubzNJ1IHFJ<T!9Zx+x>++ii?8p)1@hf?xzSU7NLxD5=Ek?T}A>TsxQIyFXUjtFdy!(Po%`G?8_p?_uoF7X^zP@jayd|;z)!chLbG|PT6Vq-iOn*Re?&472UYlA{!pgw;P4o=HVeUy`Hs3LpwPci>>`;7G$gd+0)>|rl~w`C<~(W5LEphIO^*^n?gJU}uhz-3`&>jbGr?6#q}tR_Edq3eMCLE6xQ#+%@_^hq$`k{8eC;Tx~S?g$$JV`|G7Zn=X90(J@s-G^t*P&o0RSHv^w3kaU%Pu4?XY3PE=5}pR<k|3Ui)si(IZ`@$sP&zx~JYK~<IFNpgsMv*LyFinC&|AM>fsXn{!4|it>`AgQwxe+a0$gd#yBhgEl&SF)DQX-i>16Dmu`~0(eYq&DNf2vfRpN6<Q9H5KZ&n4m!iXm^mC*O<x9-?NYGF@Q^g%uD!A}kn(<blZU?$8g7(^1agQpPmi(>NS)4k{>(D}MU+<S$<H(^mzN;;v@)b1ei%Hm`7l%c+D#mP+pe`Qg<b|r_@bkH%&Qx2iYj({^lyg=lSkEKe*%y^G|_ma|5@G8g;#-F(a#}g5;U*yB~s8ClG4>Uo3Jan|^q-yjXmjzJY!ilt9!aLZCbQXiPK-(Cl5_b=dsKcjD{;V17+(UqP<L<FL=huRw&?=~hC?!+=&C<ra0~#*-iZ3fZHhaB|W1{t#TGz?rN{h#<j5R<@tm&v2H2MQI^;W|YCK}g|2pN%Yg^d$62{*2iY06)8p*HFFF<g8a&AO^&w#!Ow0p^78#SyM8y2snBbm9z=Ja0ZJ@SOiSd_)hX=4T<VkP&24xd*qP8lJgHZdZamyLE^rjp;OzM<)+{P(y^1$AuG&yDV-L0^yKB;h~@FBzAfz)`t=19?nEkJG8R+{(H&`k~|1CS5bcGKNrQuM~Rwp3Qv!7oEKIiE7U{xliwKSpq)Jz2AOt50hxa3y(h@`?hz6?LIzJEbg))+!Eg^cLfQAEj90ChI44)kgngzD$OonCru&e1e{5V-QvXTsyj)77b(9X}%Wvf$*50-9D+I>lL*@UwN1fv%NA{>$=Hz`-k_~29=!;?w^r49W=qd<YT#Uy&9mUtQc%|8^z3RE%CsrQQXrpPnKiSOGveAuCfyDCM{M+n+H<Jl`nrmKWR2E?y2zmzUEw--2BrUizx-t=|F@k3u{4X}gpf^Bl5Z&!TMsuZx5|dzM>PMdD;8*iGIRybTzAO$&as0u44*(W?9vkwsR`M7^<bldd@Ow}QNLcCPNx4V8$09_>1nhsh5{9}9S`JC#g#SmXB(fl_g5h%qJfm>Atj@Qs($>L^bMfdTsU_(;ojl9Q8!qTAEiEa>5!*nA3D>07Lm31fyV<u{#=L?E#H*e+ess8NgsoCoNudP1Jm{A90(fmow=}D#nWhNY`^N&9pQwRW*#PBg=yx$-O~;xGMF!N-ktm3~KN#=>iSV6|#m#%hl7It}ojmJNVLs2gyug6uKVOg{?Yc3XiOB3gEONnxhbA8?EoqKDgsxAorZC`N(+Ww7+QQ(cuCqG8{HYEQn)g=#dsd&s;KMm*lVp1$I%bOAbn98}L2(Qi<c`~*bLqG^a?D^U?bJm`=?g`CCvu{rkKmt}&!?lh2S&qXC(;SQz4zDi1r~1srwPh88mpx|AL6;bOr1pfVd&z0C#$>jb%}}c@5CTVnOh-Z)hDQK>wcweP@<&J%<B^tX+s8i2~vIUNp+Z$nV2w9(4vMzNEt`uM8hoTg-h!k*gnk;pBy)<R3ncd7GhK_H_F3NV7ybRzG37jBh|r+u{%<Z7i$0<5H-rDxk{<oiqXB{6h9{`zKBTUQ4+ts1tsjK(zgu4$U5w#o7Ljsi13%Nfo+r{O_ZN}Z$yR5<${2%*OTTzr<{OgY&nN&VeU|tz+5M#t6k|y>11=%Day>tK6a>gT64>K3*n=j>4o~_#)+~<G#g+)qvGoi@>R2pqQX=`Oi|v&#IR6wWy01mlgD<59(SK~S0^k1#8s8*sS}dDB%iAtgszU$tQOsHg4{GqJBVEnIWcT`<n(aw!d>ohme=1<v;c4|WK7m!yLz!#I@@D!Of{j%{*{-x`Zqejf|&!QI7WLT+xKMT1-Mr|uIl>l98y6SJ12@Z!7wLthLMCECG0DY#LiBAffmA^8XBuhKji|OQl6oB+SX5b$OW2l`c8O;Hn*FmAU^G(Fu$M!ldtUyl=fBPF<pwsc$<_>-6rpf<P>#d48|k@`adE{Bw4sAi?hMT#@T%=b_xKy8AZCCzjO&u97?|?{RMFR4Q*%X8aQldXV|YJe#S>2c615*If`3TZeGh3?FFXJ5;w7O#&2{M%1L3+X4vh21r5ssCqnvmtbqpZ>b5*(1-1}tPRRfuE7A3vR6T9Mmh-0X`MOWt3qH<?^WX0p&A!z<xB(A3eR<c~%+=}@rv{JF)sg}JK-_k<^f^KZ9}1RmWkv6oZLg$rW_41Uq?4+^{_A9B5T6)NV1~PCG~F_26o5P^^i6d|ce1HqQ3xwpe`fe6%DnC284;%Ctm^Lw_H(Y)CyL6xEFQWq9;ni%S(neD4_O?SLRtWWoOY=2<f!oSd9mHzvpt!NSGrs{hVLQQeoKC>wJZZGOa8^oavC{l_N=U&cYf;l-OXWro|h<Ve<sf<U-J3{-ITu?r^tV~l>CR2g9Q|oG`P=<RcYXQ*)XMhg0i+DC|eC0aZG=SmD#7WNJD*Qpbw=d1Di#W-7Yta=3dJ~L81j&&AKB@J@rYT330TtZ8W1<SCe;QkH0uemOgGwq{PtE0#hw#By8e(c@eI?CdZE=w2-xGl9g{Hu0*eAcI)(yE+^}EZ+D^y{xqNBVx$7q+$U=U^iV(9a*o{JruKWA80|T4N)$5;QwwXw(Igs~vQSkYkMKfIvX;oN4s_NDI1qy75;GB4%|(!-_7U3?0tq6T#CSti49@|V-6ZXZoqx(U`{5!)m)|whaDeSF{s_>-Wgp!dF?D%wOAm;OWL<D#MDn(egbp>4@W)w;o>L6r;8v%T{km8!vWfK?$k@4k=Lb|ls;NH6Zc1AUrt)XKSSeXk!u2kBXqJqSPVgQF4xn}zo2@wB%u8hm>wog<2y9XncJ=!C{U?i`N3^yt_gB3(7wn&m=l&<tg}B&?Fi$szb6b6KWSRUp8lmPMSEMd5V3@UmVz4RqfSpyf5lX=cS`V82m$8Xppjs(J_B5I>hCEN>hK{u8VkAYab)1x{73V?e>8=lOT)5)xgcv@(7)Wx?=V7c6J`yH%7*1Gile&*g-MPn@UeHta^d9hMOoyt*G{K*#JiDuz<TVg~h+a+jMsE5rE?qM{0o|f74I(9qhzE5p6(4HRkk0a0x7(t#Ub66B`Kp({4(uTew1jNA57Q(2M04=uF?vHETdo4S#jT~Gl$)Gh4V_uMKfK$G<Q<{dMKVtcpMnLnp=>9G)P0z{#sO{SPReW!O4OluO0c0f##;j!?AVKx#q(4}s3{6pGGY<M8c<Uv6r*7#QVbXIH|jA?jS(f#t6SZP-zve}&?tLygib8k`91(=Pi4-^YWvEkHc(J1k|{mFVoqOcG@IensISluJM{wbIjmY4!_Id`S^K2N;;(3=M^_O)_fHz&9|*F(xTFw7bSuqzzn>u3s(0J@pyaMV0es*>jwpq_FSO!HYkK3}=(+%g>4!0Xjlz8p#L$x&)>RDQ0cA4agDi@o{f4a-hGm+|*ua^i+AuMY+Oq~GYh@~#uew*P1^ce31DWw*S=$!%rzPR09obp<>Fvo!DEUb~>qHXUWjqT(6mv)g=?v<Tw&1$haTK@MpbkOM$V)r3^+yzx_yzw`-DAV9Rg6cAF^)%TkfXere;kWFK)7hiIqS{vGtV_EIT9p{B5ftY@}0qQ<{4EB;zgJ6WmbdHt&-asm+IqsuUtaT6qs<pMT|bRL8KtaBQqFbn*{>ONXuqxmCguCX1xDUH&-9Udey;7oTKo`D4<5ZHzs=xz$fYc*h*V4$y?RBbjNt=k}O6Jl~|Cq#O;G-rCWw>Tyo}6xfEEeNj&#y)p~>fkYa_^#<mCXnJz6Kdy7X-Ff)fH{4qJH?IALdV8p#)49SNSX{z?RB(<&A+71VYzxSuM+HjmMN&xV*-!6H!BLauQaIp|lw_1T4OTPCxTO7r*M1P_z=MXXed9hR(<LQ<eSwRKC%?|n@-Olc2zPBBi0$gw}_R9&;TQw6-4(6Lo7o<SSQR#84PmhHIe^*GnKPRQ*0$VHOF%kwAlYx794)_?$1x=4JzX@Xr7;QexR#Kx04xi8g*iD6_2xS%o3(D4|fwx&K_rzyVOHZN3f|?)iqy8pzpVcbku}#zyBKvRyKTBC(VgV!3rHm+E-yfy;a1bTrHH2jbNo2K(Ei2M~hJz4)#SbCV)4GNe8V6CZQF|1DNX_C8hj|Af5Q8T1H>~br&)_)^?A2hT6;^SG!XNRyUD)is@U-8?RsJw5zdVpuj#>Z{8By=cxtLSY!+Pm~DMg~HN$A_?{Os*4*5Gttb50zQeMAXg8E~U^CjNnsy4~S$Cmp~L4hqAo1SiuLQ$R+1ukbdzyRR&st(GcY*1OIc^xj94e<6<x1RGD#&GYXd!na8ULS!L;C0;KXH2F4H^aKlVnXxIvIH{1_DmsUOfu4!Vl6CbR<_L7`D$7`v_3MdnRpIf=$JuOJ<Ll$@;oWUG%LE4|h^}_&$MmRgKB-LE=*=e7L3HtCqu&tDi<d-nsIhcMveYjsI&|3_xp^9VFE2R=dR0-jV@);(4kuy%{@XHYC#qI{j00#@(qPteDQJ<YeMG6F45Rz;dKnNgY#VS8cf@8%&pu-u!oXBImZ-P$;I2WQSzs4A4qokvE;L24CA;(+8_;Ky7?$!dgEnh5NL&?+O6U^@T)Y#kBsm9SnlJm@Kk~+Y(U{_+pL%NU7A`CQGj;U=vi7+xN4xn%v_YAgk{~`#?jB<(Y6&ak@Duy<JpdGOhzd_)2BGQ|%_Qt4pgn)}7?vd-MDNw=_kPHFK-bwckiH2D^mH?A)3xX^?ziP3VCZn%L%`H{DWsR*MZB2LtKvj3Ik1gP&ZZASGgU+CQ65Xj5^!r0rZg|4^s2-vk+}Zajyz6<<d7cKzo>NFlWt?5U6&*h1Hn|7vV*J=5oNA^o+Nm~dluz)-I9NkDk`IKRsww8FKQax2aFEx8ki{^{;^bsgr?*M^lvSFS$E)@OreQvA-~1B5J#&9zZIjr+U6$sVV2tfFs>TConzMsCe!@kSATB>0sZBrRm9-Y_Nas`HL<)4B(zj`Mgm7#{5_>WtF5=H(d$=DIv3$0(QJLUS7&`xo9^=-(%`>{TI4|tk#0+D6OthZyyYsH3S#?qZJT0PR<cK)j;@*5C1EN*5($a7Y)wJaO=D)a`s@)%usIx<m|Zg$8{Su1PhFq0G*+@cpz@C^F4WM+@5?L@pvg>d%E*f~u;%YVp)2`rsh~zcf>1V5NPNaLT<CSH?Nz8I#qT5k9s+;=dV&uqOz5aQayNB1r^&;}j<`L=A_-8JM8{|nzRa|J<|i}lPL)@cV9)r+)4GB-EgL#}?j9-9_N^Z%xp|>I`y7FYN03cy>N$lN8snyqyW?Rt*}Q4>;@-aC5BGBz^a@B*rQepOV#Qg}d}S!v)^e*^!*34Zym%>*AWoT#lWZKfd7cBN3K0dA3@?pE@sNDqC2tkv=vzAWSXK)s83IBoZc8CvLc2qL(TDF~XDVU+l(v%(gzh&q;fqCX1=ls2)n7jx=rM){1RE{}<;q<#$Hs7l&8)ymS0otcPNG7cBBcfuJTVR>K9&#d6?t~t6q!b&9wc*^K!vB2EDF*LDu|f*YV{Mq9$FD#;FSpS!b!lVk`Xm|#<$WE%r0FXJ&|Z?TG%B@q0_1+_H+XuYRCsyRCCReMlDQq(NfW;bXIN`1gTA}Tn-1nO0>0t#nkZT(Oi?TShT^={V0ayb3B}@H+-j4GALn9C{Bd~cNug`mMnrGB$N@Zz#QQkm+XrgF*^5xGJ3yBE(Kq#jj{#wM(st#)T<;drgQm|$VYTWEyCPbet9LuN4KD;xHs#%Sl^kqV&*(*Z=QzQz%}=(Nx<#H#{L3A6$eF|F7Yu8Wxh5#OR|>yy)UU<qHaPYxo=3$=MyX0^(6x#!hj(iJjSaWC<)zD)HwtBC-B*i!jU_lza-E5!XLFT;l8?S+Gv%A&+TP6G&BXa=HnU2xo5YWSot@S&Mz?gGRpVR+q|@B8aV|8d~83&SV@2=-2i)b@w@#^6q9RV@Sg4l(uZYjT?ho}Jaw*&38ply2-6!gT{QmWB5(^Ds9Wj+h^<$+k{~d8w?s0CZiE}x<vl3^6d>wjcpS^OOp5<e_4v(cxG1?4Buqt0j;Jx8f&M5gSnP2wU4ouM&Gr+bVM>weY9}I)BN0|>bS6A>9qc%fxFO#~?kK-<lraHm@F7hfPJ|Lp@C!OGRf!G+;#Zf$9w4e)u!{$5fx|ZsEF(3D9m$G2bN2iU1;U;0*2@rN6HV~Ig{-iWrvu_QcJM$8xUB3B-Y+m8?pd7<aVrJ1IT@(U8|QYyd!>bXtU@=TOv^6-jVA+7THse)XeH(KQ8@G4Y%UpjQk$^}pa7$8&<7tR&zL8OnB79T9GBoOvIFp_*|G1Qnp#NATny}#)U(88Bg2+*8{hAbd`8a5i!}HwvmPPzJ7yQVAW~0EdWHY!hRQYHO~@K;H}6VO;}G^n7{C*MBXsqrBa|R$eHTL7ZWci@cZFOByXISOBrb8Hbd-8)**jh4=kf{Eu3xRm?j{k;L7uH)&E~dxb$*Ub(9uia+&Nx`>5687YTPFK3X;xk+((PjMh8|Z=D3b=FE__EJu~fu<v-15j}R^&By26FnFM^WOOd|Zgvr2jXC%$Yhm3aOV!~!~k#G6R1XoQst{Q4->5-OSWU>dR*IgcyahRTA_0E~u+=eg*cM$`uQ7f6!l@z(kpy39n8O${hkr{&mZmPADc9z6^7Mb)z%H5f<;0h5{VEVfPwUI=fQK73k%+=Y&MNZlBZvPY4Y|H)CNX~s;&&;oo7Yf&@Pa`HjOvh-R@xgV2&s9D9FJ`Kb15GNVlK<NxgGqMTZw6?(r010A8!LTJ`~yDPuj&kID_%7*JwJI;(J&5^M?mry>?pS9W(G#5Gh38)b#o154x__xq({O<k&RFnS}(7n`VbbG)Gcqky99qit?RRc!Vpn)rwBopC@ULrZkZPCI2MLiMrC;m2ztLEzMC=Uf*xWGoFosmt&>y&`_1r~TixZOQZdJ!za>|u=d^X&Iw?m60`=Xgp+ePDwe_0b^7$V;z$oWry=#xUQo+O|aG{}JIUleepBs2>%VL%M0cZ(siE#1uW2({LdGdu0dq!05uSn-Iu|g1r$}Ebd_++BD{JLqGOrZ)(3i_(SDwC6fsHjC7&Ifv4aMb`<)kEfrCR)kCR8$-SLZZ;?^s<MlCt%y9uRWrOn}OUHZQdjCqddcPU|%C&>jdB!jC%xTTav&b<~-x-hwn1S&<-&-(@+?1;X+>BmLGve<1leBC|f&adG8CWR6vB11c-#%Di!q<keI5((o}sS;Oev%sA#&mlH~*s@F725*tZ=L(e*_LWfptv+kLAk+A4E*>PhPwN<?YB0d}C)v>ISwO1((uTa2UeS+`N#09jl10*~DdVcbzBiIvoRYcV+-`-8={*#o4VCved6S^wyCutO#-us7!4?=mvI!Tp?aAeoT#Z;$$^h3b{xg}gE7B8emm2Vp|2#z8&UEP^W-7BP7lhqxW`1QGIsRZBJ*bRe6lXE*TjGVTn0`O2dGDJ{|%fY)x998@2lYgr}O&j(TkJsk{eVxqNxi`C>+QQb91XRjPyPY@`7+yI`8m$!A|9~wUJ&+OM`rw_J(h>r~#NWX?SmF_E-0-?y9c;>!JO|~!e{5DUSH<Rw%=HE-2<38UsQS}AuZNj55n0`zVygq4>eFx222*yU;!XA9X7YGxPj}jg%xt<b*HB%KLzHJQY5vtGjIS|4_$)1(yY)Y#4$D_W9lha;0Mh&5VVCVWcV(&4lq(h(V#j}*wj7C}6qcQ!-assA<UXz%WMef;{?p6d|>hE2%*#{eB`-bCb7tEoMvSb!?5=S}rV5*`EF2xpegRbh>s|hGGL5=pVY?4e1OGM7mBu&9o&fo)W8>l7ggc){OEJQ^KFf4R4a+F9kfD$`*OlBYB2-uy$<5;@^<~1d+MR$lE@tn!A@Fs!=Xsu{PfGeY48RDqj$1pBz_~=doxfqKyJ5RfPI>S=}U^$U=@^eA+m<25-(<;p+-1AIKLO3+LJ_Iz^a-vy7xHW!}?!fZYMQp|G*X+XXnlggYEMA#)0-e+PIyMI%y-2(68etpyNySL37NE^lI!1VvfRqWLcdRkZ#OBm#BA&qzU&Sfu6e9!GyRvM^u`;23bKqSOI273Rmk>RXG#t8D0UIOwHReg4Y>p!nuyfMHtn0H(7Rm?X3U9Ktj}=}`{sLB>>XZXb&TrWs^OEk*CMzjHo`8+i$D!)57XfRAZ^I7^BNA|G_?m~>qZx+<f)54bu%wS824Ht@F{_{dI>oOU2?pfclL=}T;$i;e)l-?3VMz|#@;gs}{*ql$!jYawU!wQr4c`0UfBAQt67#e4u=vNr;4eeH=0_3<evh;1VXte%rGC?kB6Y>e#))MD!k_&@*r4cQtg>_)QPhWKmm5B|nT<!GmN_%JQ4I|#{gt3|+ka5+4|V@?Nl;IrA-z*nPR91YHfDeQp?r@WdvGFGWF_U%1VxkX1$eFZ7>jy1P<Pz`p$MDI^cUtcl`N625mo^&%|*+gi%F}<Yaa5K)6A^*Q(>Ti@}PKG45KTsL53X&YlKQFc2OztEqJF&;}&+u$bg;y*9^S<8{vKwOlxLIOuVH^eGICg)ROCoX6nPXH5b5XKzE!?RZtFCVd)g;h}r)#Lp@34y<+HmPowl`xUqL(sfn_M4L4QOaZKM$jISW}a@CK>>(W^Y&Hz0V<R^mW78Uo@J|1dMxRlw%h+xt3NN6UM{qKsr@#0&X<3nR@&q<Jj8?e9FZslc7;+-fvQ^!0w=z!9}quJe6SF)N4X9&;}FSj$#yz>Y7ho}Zp6b&*=o<?{GQJD4PH*R7D=8og=-boi1*yzc-<P`6_Qz6_~UDa_4sk*YAq9CRLb*^5@N(%H5>@(^cSHAIk;_uV#oAl|!Dr2B?3L4b#+R)!paqT7H=L;K<aKv@|=yF;dC_!T&fECohK%f!jID=9>hsAssKEl^s+z55X^rbrU#=+G>N@VvR>4U3A5~!HlP9JX`ggxnKH6Uyzrd>}t7limi0f?SVci;Z&!KzSNm!?qLIDN#Xy%P8pl@uE4La>HP9Fji6x~bW4C}G{tVxMX>U$*m`_7llz8^+Xvzr_@piT$sbwbG_+!g}}u9gzF2z2pdjrjpQc$iS2h3P-Yr!u`=$?C#5^_CLt~U;H<Eo>fK5nAeW7Tr-pm!K|uKqC#nGBW#5Nc3SXFgwDxh+_TF7D?&@}3T#r7RKCPq$_$^}dx}`%FOql@R!7kHUJ3h5JmA6X!YN=)9TW0o1u4jgR8(w{P{Ak}Q&f%CPa`Nr3*9_ssK1tlMR1iX6?V)0yXzBkgg8PkIDEnW4&WNvnMzH2g;W7|pC_F7%+ETn?$mm2oD-|tT2YJU4(Fhr-_Bs>MiD1R>7)+dt2LMMEg-Tp=*Ip|0;PclYyt0;yiwwSq7)IRqTS=TSI(}d9Hd4Ir8ELyF2Z$^#!=5WF~cmPAjg=wQ`q{P9H?_W^c%7NMWsmdMQ7M!kxa(de#*;ho#svPG@NJaWB|i(vKx}l<gV#4pFQ}e*(mE+HotVG#h;&<2hHOs=4V(jiIL<8lKpE#-VHRY<EWpNSY9Y)6wNleS?W&x_5~}z%1c!sP7VmL1~FYk(hF@I^kD&9v=W2B(v`xI7JX_Dc-#{r*r?!xNTVY&F*B^cqm`-!w2lo!x`4DDTVkfmT0VgdVnt-ib~d1u`a?dLmX*|1Mtr@ZYBy#YlRV4MVfoV9+M7);89KT!5c6A^tDVU<cR450D@WP53Z-|82=MFU&)+Z_Lz|doDI37OjhaV6*qrnVAoy-G^0UNMPRp*WDj(>F<*RaVi5REZVy6<UFpQ694J7{haS~$3po@Wy9B&ds^ahcja8NR-i>|9#r73K?P3VM_s*=tcc*K&|zECQzF`-XcavmFQ?*#{L$qq|lq{2=@4AYln3m6G$As<A`T6`1<CnP8uC{1BS(_a~B7=beOx#=Dp3QT)*X+O0(uO3GSSMa6)o4fH}OHlhEmfNOygnn>UML+1MNn*?|Bl)+zLBV8>;>U$48H~Z4#5SNTi^J)sYqaBYz@uMOIRMN1z?0|$t<#N#YcZ65wCakOG0xMObK7G@Ih8;*Jhn$|?+xV?A&l^Ke1$NW2+ulJe>>}D9@T&#E?L}K6;#&Z8UmO<)uC2&z7NsQ{tifqC7?iI4ZmQhkCNeAyee-a#%^nq+<^AQOH#y~$6*ox-9oG!Ch$<t{gbLXJFCg<)z`zPGsKw(oQ?M8g|a0zDU^YlmfE{2O=a<GsLvt(?jRhR8w|i`a>;JwX_B|Gh3r~bMco#&{N8?+)<E6dK2@A|Co^im7ZiFi-4E5jRa!%gpBSq`bM$c3kVCB;Uw9PJ<mnFUobh52S#k)e%c4zs*8=&+6Lr0I?8!ij$Eo0D^u`9`-2^J7Vg_v6P{)B=jc)-2KpEK9+h8eRaSy%=^P3e_<cwU)IOURB;>D(w%Sd24X_&7ZqM+biN5vi%!;Q@Ch?wM;zSqtok#Ih34A}X7G}(n>2&r$^moq!n#9MG)#t8sb7~$!Ca}k?l{FJ*T->1Hr&`*QlisfkfAsNV2_p1OBl(S}GNaDTT6JeNw(wZp#sV$=UXL1Q<3uhz@ggON@=^BK8yQOr4dOa_ofwdr3(_xi@<opWRDbA-4w}QPWnKA3{m=<l$<yGOdW6iw?r?xCRpkgD&`M1bUW{Q&+{euv09)T!n=EQUh?p|g%NwIo9DSD*rOA<-VJ<9SOxDe~BGzioiiGxg57()RPJxtE;T%E&{tX?jrB(zSTTIbhT2@pGvI>B(>KUp0xu>h?}SA#bU$M@jQVkfq@8k~-^psFHFHMe7JAMYZ&W+MUR>KC@G0NUUnMkh8*AF&MY5H=HmJ3zZecKJ8Shq<#&AaQ9HOALK-gnjVX3DHS3K_v^$;wixTWU_lIu}6aJg-S2BR=|^xz)W)J1{-U|T$Y50l-&X_la)$ToR>QR&{k7}&!MI)VP%K-7VpuApl_Aetk{rnHc>V+*>yWVsx^~CVTS>#D17{%{HDBRHgXtJl6Ubcz++oGY@{VnMgbJy*y)||+-TR)V5P>vpg0#*jbatb4e$=HCxvog#-C6-Hu%S=rk?zlDj|yju=m7YN&!$9_?+bg_ul-~{&F0d{({WbW|O-)>R`u;t~qpyj*Z9q<73c%OkJTPjI_7UQ==&Jk)fW=IS9n9U?~Y^S;0z2NBM&3+ai~s@T`%Wq6}XyR-+!CZs$0dYb?uzGbNuqb@~jWC0RXjlwQ@q4%RBL)QqK3CqZhPX9`xz{`8)njB-9c$w8-}Uwq(NLPiVK-{;mgy+Hj1L#@yNt^yD0jsk}F(#QBW@*sf$TM$vnvx&*Gl{g;li`g{kAiok#tZ7uWRyP=4(nN9rgAl>F-+LN-#`rnN?Z?85>cjR^H`u6ZA{H5HNohv!50B7gjWsS!W#iJS2HGo~UqUzZ0o8%(4=1xOM+ccV04_3AQwPR?j$V5U2~O9n4?KHo+;N#u_zk&@n_ctQ-WSfmTRAWtA#f>$9@aj!l@-+zT3GstS53P*j{XXj3C7>MGEFz8O8TCZx`5gs5`MH1oQ0I_Fq3aGTFj-=NcH3QWc>Z&CqZ1@Eomh*JUNpyhZZ+X?(eLLjVg(f3X2?q4^pj<xR+Zl=eC4`K`Jh~88^-dM2UcO3*oOW$phIihgr!DPX7a)EpHYelvb;jVn9x5xJ59=XAvfn^Ha{FM~N?d?tT+!81zC!1S){ZH-`PBc-6K`rG6tH5=uGmM4lQPy*0#pFybs|8sj@z4b^69L<uB+sj*wp!4Cyj<#r=eBLaIoD4~Ux#YW-w7#<8e)+;1Xn-at@L4v47WBb*-OML>wgMk+rVt3Y=CA&&3^|wZmHi<|H4pM7dV1Sj2$d?@7Q9x&oo@ONe3{F<fDzC}31b4Lt+7ZGdQ(2!3%)FUhC_u0$O?pE5IR4PxeO07<u@P!w{}qv6M#Fqo?b&s=iD6~urR<ZBC)k(Jz@!I7C11{nduW6%&$Elr1TaAqweJAYk=nA`7GgY4{Xb^=+XIn-!dg#bTB8cN)dCIP$F6mBF2inIlPSuvG806)Yb?)HU<=T=p|N3iN|1TDqSUn@PPSO}VN9QGxews*Vz#LN0BCD0p86HFL8m$>VJ2&!<;Ix<>1G=tSBIkX8Vgv#ak9_2a7<_kc?ZFCnR4tB(H+rFX!t+G0_@QH;Z@i}R(eYU^D~1oC(z{s5m+HDS(VJiEvt5|aptOxA#zciHpD_cgPp>XN<?oT?FUGJjw~^8I7A@uTKZ{N5NbN%Gc{;`<217;poShkCB+PR03TADHxxPtsAcll>U)%u6n~GvM<J1lmGu+|6v;KQCix0Z^~r<k{R0gcs09}2VBp)(Lxhl{xBwa9Rq8v)ajti~i2EcSI}l@~uxbu}u0Y3pA$=qewsp+7+tB-7Ai@G>FpLB-UTPygu!88z(xvgKiR<k^7g>N8?sE`jLY}F##!s&fKgRnz-V8aRsOJjO=$Jgv(-Y&Ne^7!V@w;G*`{hHx<PD!I1n0N`sXMRk^4yF%=@volf85|Gz-$ewO|#32T)XLL8e*`>g3drI>B?X+m_v6}q(2IE;D`#g72LE>iiIpju7{4nyH&_xqc9QNvG3uV;Z@Q>!K&bX&I$eeLVtdEd(n8&)VP-tQ5EVXNLJDaYi;@$y)Hk4bAU2MHJwXn)<IbV#=Q7=K2~WtRu%UPFBKR*tC$dhCz!rbr13T#G=&`hF5ji-q#stRvIutxcV0+b%OL^i{QZrI{XY7myopq>IenOd1H_b;(-;LjG=^SKZ`8)Snm_p8V`c=jiz_#4OZNMt$@u>nB~0|D6hpx?$N-8R5Y%0+(mW~o+%pqcutb1q(f$ohEFfOTsjfto6`e6tgqnYc1PbLdue?h66kD7}mk&vXR9hw;VO;l*1?tqe3hP%7h~}~<9~lgV`fTg8H|&^-MwJ%kzEn<D#6Ez`SVe$fLjGAnWrATi?`6nP=izba$zl4&cj1z1W{DSs&;ux6C!>Gn!P2!8rj!ud-!~nQ9d!jmh`VR(8~isIT%3cKw3-v`EvM%N*C*#a30|rG{eqDS{tpuGfYjH`XylFpc+Su-@w)m%;)>aR#hg08LoD2fGD3k3`VyU^aIFk>0ip9~eW}Rc4Dff`&>F(_XlKx(K?r;x%ci+0QGnSRbhiW+yF+8pb=?kI>U{1ExqPlGm%w!ez@1HXW`e%x_@_fe8s)9SngN#l4gJ4+Y<3;PB0{YOqYs5>(d;d>@m22NGRkNiij;8>HxMy3_g+XwbDeb76@Z|sqj5rQ?Il1WGAP|xARYhWAIcafZ6q2ttsG(S<%J#4xkfg6fT<l_jp>2j00dd1CzqU|P|gP3q%RwSfpkGpv6LtD#~!nYoI~s13v@J^?<xG>!KX6bT%}pQX(ZLZ7I_ONs3nmbHj<KkRd5OXDW+9QkQ$Q;+pH9loD3ck)YO7@G29nYKNVYD1X^_7Vh28Kq^N^LvDDKSNR%iNE6PJXWyAVc5bP#IAY-^4W;H%FQ84Ay6`5bge+_Q*qlwF@%JgTuL}5Y0T|dRqW_jq@I;*6z!u^o^etU@y2!vF@0ni_Cn}toBF-k`)E(2a%1@VH?f-+lfZF^(xclaTdv!0V?xL!FVM+6U%4e1Ye4e2l*bT21}V{_RK?13q52+DBe1vRL)V9owsK8uqn!vwVvhX5VGWPbw|m7O_&XYxut=g~pJa51iWDY~R}?+jAblHE+rMzhM8OTa~|Qd!CfTo_a=)}a|7F@z5U?9j@%wd~*b6_6+0po;#%KPk_>1K{jl#{lm!XbAlEr7waehUV<eD$-(E>4|tx!^0qnufX7!<(d4#-T-xj&;}VcI<UUfD>mE~{9I%$B~&K?vF8qf#xHjFu5W+z6H~`D5Asz84y0%5wRznqmu<4pWXL4xqiRVPMVPy{5Yb3SixM(`Y|o0)?JyR&(kSj2@=+sDt#2u`BOvf|Lv=2%ZO&A&YTeDXW-e=<0S6CmW1SIyd2K{CWdQu@ttOvN`|}bH)d_7E0DE4J+G{eQ<|_7rj=;9H8d%4y(BDT4?3eN%J{SlF9V3T(uH2A$JzFw!-MYPd4SP(&UXX_HD_*-*fb+W)^`n$v6VpgY!`p@IK7J{)=<%`lx3CK;>2jTr))Ff;IH@39h*fq{6L=~hG7OV3L$0BnH0qx#spyldrcCMa7b#jmneo7AnBoBWPgT#R8G|dT)fCMH^n@dwf1#4jI4{a&C4~VJMZ8`)$$WpGBY|X))=o#PLNdh|&g&YKL=FL$<AHY#!4u=jZgIcO3(MNvf`@KIvFdgT7Q<J3+dJ>XA6wL?p1SL_iCz_|_ey^83xL?>8ccxKyy8RT{zl56NsMGT8F!Bc$YzKHd+y*zn9@Hc0#XP?{B@4NvXIu#B0`TD!uKT+28ewHDXbVo^E@{2=IkA$irLDnXa@f{^td$V+T<EV_Npt8A$2Aeg&w@wDb!;2=qAa1G(GuQm(%TqfQgTk^cmBp2w=*H$+%E*j5CgKhTX*rk3z0a@tX&KA6^i{tb-HC!kQW-Hagghw^?`h;I@)ic9o15)!!`cf%v2RH^k~PfIe)CZA_R^c~x1%fx95IQZE1JdA&+V&d~(`$;#-o#fJ`X2|92gd2_EvW)xcw;gc;i?&%_h#8)>vp=KeJgPvoHKSqV5P)xkYXKl)e=TwCBv!2ew_qKQx`L33Dx0_+I$Ve#F+#pJ=q1+VM(v*a=kJ7#}rp(UX)DL?kz%PvA85kEg-q@}@N6AO6+iIh`Ay-+5XERX(rmfzPuUUFua577;*oHl2#gWAX<jC7gzp;=i@J>Z>OU<*t5u<q*&W&MLdf`&U$5R(qC|@M_OpJwd;FcSOXPaWNgha}m_t}T!!63ivJP^F72)ipXKQN8Kv#C*sh{>G2>qQ04PtF7a@KphJ&O{i+6jWV-3;M50uAGht6q-0rWC|?;uT+~ies-Ht7-Py%Z`UFNo+%Z2qsi6l?SqK$+#I?LjjO0}BVWFk=3yk<`qqpT8&`+sQ?kscl+1a&QY=%T`H?sLz}Q1DRZFct%b%4eC+BhaK{OkvK5s!CfQCmUy1447bb0_9pzp^8Z`v$@AnXX*17zRCmuWCd^9Bg6S4aLHLW!w<+8|T!xdc;(?1$Et({$7jDb19Lv&$R~B1sZ6$#Aw0-$WdERDYset_IJ_E9{reU-~!7fzn}*`E(Eq#>lqI7mPYOc3Q73%awwV;0O!aP;i3S2ptt>NbK}!j5&x9!Tr`<EmUg+E&bxFVLEL`oCF%#KQV+`LZEys$~|E#WPgIo+7_Cm+4nJ$OqVrG6%9!e3>M$L=wmXlW?PD{XV@L5WG85uqCWbg*Gc_Hxw|9|mtmb1<o7<;Yz1{)9aZ`;1SVX+nWniZJw&&kw*SjCrV?=HV@XDsR&5tu?TORbT{gzUtcR+e8Ou48nE9U((y0oh0|h`yxoZZ)DWQy|lbA<MECR42wOse9*EZWNV1FsyU}UBBi!7l2-jqNTX^a@iqKZMvX(S4Npdr|cY9B|n47o5J7S3Hr15qb%j4BNU>LT4QTSpAgjsf!n^UJyn>+;lUX40w+PQ?KucLluD5Oy*!%_Y|E5c#&jDkq|;&Vt=HD7-Kt-=9vuk}f|Qi1+Yt9<*jpETuuAW{vAZVm1isw2~oOkjSbnoueyAz5*Wf-wos(3XFzpm#V>*pANiV5z2<0<tmY>Fo>nH3HhqM`^C{xf8XRyF<0SjjS&f)Y6N#q*&x8dA3{RR$rlsKR*>%(5OE4@me`-_FwG5hA46-ju{^G=cc~tg$zMX0BFrK~`o#rmxJtaI5IA$@*Wp#$u0c_%d>qnu4W6NZk=SE-VoZAel0gi@;IsfZ)|#*P>%6<%gBY$|Vs7@u4$8tMh->sV&YLGZa%t_0ZnyEREmN{3Y+>AV$i?YT64+dOh}s-fqlD=5_)5Y8L3{xmBu+Qx%~~JRGXSXl=U_ihbDWIY&y?QP)|$Feg2FFqr>Uy<Ya!R>?*@7`g2pIW9ftm(m13@eO2L9}hyiPD;T`RZ`?af*WQOfs<d)T5Tdg7fltIpm;`>aXk|vXs9H0%K{FI@f>vmJjne=v@pmAhtt00=3-p%=6HhBG4jd@G>n@}tH;<I$G><}}`M-Sd<ED(fTtOWU!mbpWip+#_H5e}XN=;oXNtoIC1CA}%^0VnKkg0fZaimZ6~hYLzKvIcJra)P=BO}fVRSudH$kpGzffP>#89}Z^!koYeE`hUI;hL;KK_~4Ljf+(bE2+Ir}Tswg}^S2j-2k{M!q#C5Hc!DUsg?k2=VW%@EBsXz+xVBSk*o881F4HV5AnZljU%iD__CX<-F`QpHn}eaSSwROe@x;;W?+YlnjZY7WxYamtNJ}#pOJ)O^X@~*HnrD<7>6)11z8ggRph&WWTclPk3t?@9Usm!62CmJ_gMgCh3XnCl@Tq>paoc0WL~Jhc$B&nnTNHN^x^N&AHANp^c~#hrw{E1mQNoAEwP8kJm69%1<W)Wd2atg{$a+PqddHoewIXd6O|VVrMJ1H;!`ch%)SN=WWMyOn*<Bz!1AcF2C2W@kUBm@Q=klW}pIhd;@sd7dB57iIH{M|(heGBwr_?3C!eGGAgxyWneoD3`BmILQBipt)GKuUj%<H#%-ymhIJ)A(8!bO@CA|TSFd!O&BhmK#_YN6drn7!u|CzwjHflTKi6)!I>Gm{rJkuGZEL<bFeddb6vp=te&1Q@-+y1N(I3XZBfM{T-|E=454MH2YdZt^5HAbTVAZi+69BNWDi?#zJv3{2k$4oFu?+V^0hVKv&+hQX2<$dUB44nQ*3Js*Awu+T(UFKXZ1diN?$j=is{!8FiX=v`m>s{iqftWJI$A^zLOu?L?#)9XQ3j+O}y3k%9bxKJ4l`80ndrF9D1@9r3Uhsn*xj+m)G7Na|ZK}ZD?+Fsh>wE5}X>%N(3nXL1~7~y-6;GRbYTSriQ8U&}s@(rWWYG#S{lid(vEvsXXJ?<7rw|&Hh4DkKcq|sN^1%<Ez2np60wrCc#1ndrnfsD+X_tNv7UFpOQ!=|S;Ur~EY#+o(ic1|}72gMUJp{TKfO?7pa6WcmHh*BV)qEn4-UB+r!5!_*me8q9t%yh3&XvM&8j}%p2j`Q8N-YUEaQkib}6-(UU-R-<NntJA<jZ=z{G=h62_pW`|#&#JdI2`9zJ!W5qVySc;3Z0RAFmR|}Y5)uMDrs!;zk^()%VN+1s{M54H;Dc-$FX$4`Cs-*5~UN{3-BH=D~4bb7xrq6cu1txDC_>mAa$!X7*Z6C9&_BCBMNA}dV{ZCv^%bv!RStV+VzL2dm`k}qKT$0^vn{lgo$d$QS0!kh3Zl4#WM;x%jMM>A1ymg^>r-5a`a12z&s0r^8BIlt+OX#%KkuTAhj2UYO_Iz(1M7MSngA2nRZ0IAB5Ay^D5Q<Ts)3?36P@KUtt{H(=|u{c^jVivzjZq5?bYs<{B=@B4iMD^}F5$))sj6Q?85(xFDsELioB7<fawj(*|Hj-7)X{_Ezb?zTa@Ry7YnttQ%0sLNbiI;d1X0oedVwra};((1w$a_6%FFWYw6`AP?&+tZ~9$l-r9Lild5P)xQ1t?j9nQI-kUm)-I?P#ox~i-_BLn5-6^W3tNBY3h4ozNn-<+S@=63QN(2O*jv|?9op~z@s!2j%786GlW)M*=qMld!X4G`%~Ij}R@wYXmIED+a2pJyQML3tZ5pSr$V`g9%GS^ZpnqnLpCKY@obaA^=_q~m3YJ#>fH5!CF&WR~I~%Nep_KwC2-}&Wz*X6f+(Wz!=EZ>18GEl2Zm~$}3JeOPhM7l?wZR1dnmz2-Ow3)H3_3Pb9q%L`eA_SVp0FRFs|VeCdU@=bp35!Qi8;PY*a-&?4Sz{^b}GQGb$<d)!w=4*cSJ9q?A{Vp-AfZuvk4Z2ZOXk+JnKMOvi&i}s!PP-YTF;GtDT!GKpB8fb@iI0Bk5LR3g6lFd-)9ymM8k98KqYOIgubIM7aH?p#L_;+}-;gA)DUs*;91od8{8ZywNO9?)MYzBg@w=rjl%R^i2v1NhSfyatezlPGosnDc37&Zpf<D=_^TUIWh&;ZjesDI<PB#>t^cte?$2K&-w=)D@4ry)+#p)wyO%2PGeA^aly=XbsVQ?oN9PAUl5+1_&j-)q7I&&$S*0<4Rr|j2fE3usw}$=OQ<fCd@&3bu2fffn-h!)x&&zceR6~D3c;DQTx<3xJJg`=+;>Pza%llEr|FMBJAsq(c$XeCHl;>8RDl@u4)uVoE~Qt#?3c>`-P^7*!v7TVc$a$Ve${Cgm<^iVtKH-b@Ev7Q@?!?@y%dPDbWD1j3cG)?XA}&9#*ZcWkmKt1VGdvl&kY7!9;AN8HyLU85_ohiKmNfEaG9_9FIX4ypnfmh6h3Yrs-Bdwwp|Iko&3NnEd?A{aMOl7<3&<=(aK9uZf03bAI?FIsm%EBA`>F8wo9^#8M1F>fCh6LQ3Jz<4N|86ytyGsfXmi<PJz(kZ0OCriAxx`S3@oaY1N#eb^rJBxmMCZ%RfE+k99QnLuBD#9lM|=p;}_>D8$(doe~g~?N#xnTKF)YE{+|}-1q=gZ;`sJctL;p)U86(vz~0QB%mSArqyy(d@wF6AYw1Pv%5q%Uvd;~lIunF_KpreArx3~G(kX6?AuoVQo45}E$q%=mr`rQ|C1Hb7bN0JA3oJHYHZzu;7%3P-8k2-POkp1{y41ZeiEUO8plc}dn;ui64jEWp}?t`S3#etRIVWDo(iW{51`f#!zjZuKF3)se<QfGyWs#2r#8<uN+~gOQKf!V+*?{jm=uR;JT3)Mb;I_sZ%HqKlVn8Nh=B9W*eJa+)RsWi=3{e0h*kA?4Pd&zqsFw-D4kxB7q-PSCehNU!)yGWuFFhKi@{5AJRi}T;jB&;FhtZW+_+0Gi97zR3=-aoQ(vV|Qn24$OAH7VPI@>-h|@U2D3*gNM11Yj*g?b5;y<&O4+8pSX_xcsccOi2qo)WB3VsTiooCtgTM&?8jpVSQqmE*w$KjrK0;K8)8Bf!ab%W=vg;Y(0W%P+f&7C-D$5?u_%6ej-M^|8rJmN&62xE7OR01<0AF2v7&934E1Nu;u453HRA~Jw0cX!u58g<5{*TO*!&oNIcB-VkZvv2CPqMPEtd{XV|U&gUXi`!A7<cn8OJ)%n@3CwK+;2=73F_#P|fnij6E)i5tC5!?cj;AQCIwHj1bIUqYHW}lY+M=;&hwwswMuYqtDcDTsMlzm}Z0zW_pRr&hXTD)JoKw|1FDJNnLqmVBFI2)1%&~lI<iPc+D5At2Eh{kQ#xStr_*9QXgqimSFD)&!Rcj~j%^_93Lc^HFjF2FFW*uM5`m`@Szv0Yswc}|K{vF>iEOCphVC<jEt<d1+7cGZhHwFJ|8;|?k;8zKkkhakdO&cWe6kd7PSR}z*Au|;cptk{uCXDm*lX-wgdJvGXc}fx*65gVDq1xLB`xJD~mOA#?%nV?&<nGQ<CAzd$g)nsHO@u|_r`JkgA#^R*-!fcX*hCF;;sua>a0X<spezyDOTv0S;0!P=5e}QM5hwQI&BhU>ED)IO8Yk5K;DN~`s32(#O$W&>f3OaPL?)HJX{Gy)W;4vAk96sijMJMV+~OZC36-uj(#Q&VE>EuJ8$<L0!miPuj^5@1`q<*40wlbW`d--xg~U(U=~B^_JnL?0ZJd(H@Rn=!)9#e?e=X0N7{oIM7YPz_;S@%p^j@SoY)(dJ(7n->X6EQ>)IceO(@I1+S^^eKR+t&<TEEZnQ2xYzAr$@`&LmcD#f3g#)L9x)`c*z&Ks9U?GmQ%L^v7QamYmydh;2EENUfk_CI7;m8PPRd`48xu!9r|8o!rWbjUDEXqb``H2x7B3*fLL8UEm7Dvvxu1=oRI2oqP8KYC+PeV9n+><a-lqQ&PSx%&vBZ{P;qC8=%s-*)QN`&Hu+8FB0O<(MD&@l?k)B#%Hg_pLyp@`hAsC`mpMWG0!2$WBtu~pyQ73kr#&mK2<5bJ>Y?JrsS*bCpf<m(hvo7>R!jw$h;0BECUr2(k0702AvQ_tj!Y^M@?^xOd_HowTP^1P7CXjz}=$`PD$Cq8f$yuSmq(qMSckr2&l&kcLqkc$xyJE1U3vRVf|8K?6(?YLC|0XP$q?hh;u%rU0!S92rGj>6_5dQu6(*(t1xD<+q=s@>{{5jdNT;ks*ej<?eSE%oh-OcgLj>OLMbx{aVu%<+oKh#E6%vG$DwS!@sG?FPEg6As<S)7*4s(V_*!p-B{R4tl)wg#HEc2kzL+T0TGKWIB$7z*84My3*?YK_{lE;q5VVQUFhB^2(^UlmFm{9A{_xWmiaja<U<^(Z-|36qaV$%j)No%i7aVYey)sW6g#}`nd-Y<KS_qTAq6cF~_&z8TwsZi>X8xR=Bp@*|*uMS@_LyR@j}_z=5d67Zpw`(h5-<nP>8|2!H7AJvtJ-jChplajOW$j{H+9UT=fBjdh7>^~xWVhG%eyiJkF4aa`^A4zk3lnA#7V3=)sAXtw30H6ZTIB&c?Z<POIJGtF~c=|5J_<_LDqct;r@h|+Qku^P$S22y{-K4-k4qw!dR5E<8%182}W`e^c)WM&)i+w>akk$`DqGc-iP)mgc-gYuV5Y6!0HIh1e!3pPRD~?{Ye6Undsg_dpKmw4VMC7M?MgDxbn`=_ayU)dK^p2*Q*)@&Xa1|=l;4qZE<g{!b<K(Hnix|Jj5pKd^>AgBO^tg#tJ~B`ebeYcVH@Kv_2F{i{n#CkSz_ELA-{a=MPfxTB$q|RHnybAe-14JB5AgSV@FyidM&ACmn8(KiCdwZI0OdmMEs0h-Gx8H5^N#kwf3h1gz4qpya^lPnFMRvj{7_A}j*I+KC{RVUJ-e{X(T+0S%65S`c&!@p&PE6l=JpaO7#hz{D!Rm1^GF95s!ywc<r9l2l|N_Uj^*p;cP%=%0KTql>7XV=jISk1(+{^F)*iazQOo4N^atv6ud@9J#MFn-Xmx2>|mpKKf?v3N{hV;4zVg+yn7z+yt$!?gd>ui@Rl<)gm8D)7)Q3LfLZ?mJ4Oh>&@ae<o%cz{@o)SUh;RlCDuudnoTq5$DE^_Eu^znO4|`mN3q2>7-j(ep*nJ3JNHoz9oK^^!T6qhQ2>h(?Gj2B9=(sOC3S1c*2wuh)J;r;7h&_n^zLtSMwN<%fK_#;zeG}XW<1=H*7IFrEW3L&2yr06+ZcdxZw>)rnnB#uO=}+s1xir#h{A8kLBfrgbVJ23n3uo(hftdH@0&$U*B0XF(oY|wrw+#3iUgD$CV6aN9>K_J&jtnvJMiz_HVo|mXSJH10FeNb041VK2O|^FO!#sK_;M~Cz)gfF(@!dPKBin%71!>3_>`&kWR;a{uu*MDB_kOVxXC3W*G|MrspY4oRgFP(rO}x87|eV0J4#G*8exTHJ4WB%3y&){jgfd1C?QIbnm3(Q&M$)#SiVR-bw)X%r2mU?AVmP6H|Gu{#M<gkyg=&<O^X8?LQe|TjkVV#+Itn_dsKcUN-E=Uzqt_9=bZHEKN;U+xr~qU?@AT)f|M6*D{RI5SK;Pg{wXT|H!FERFaibUm6#8v6!)#oA9B_UmkSGe<>TvE-Ur>ncKhp!IVbFlgeQvO`|nCW_v=PsoieOaLQ9q>UOPvUJx=lK_eRS)UO0qv9nuOjRY=k5^?M3Lp?9msRL-=;>@i2jR5|CA7karK|6S<{?_H8WZp1w)!T<#<A5aM=KI8{}I%l;1@?)hk#%fg{j76U|Eb#{OZ&M?!GR%poac-)dwd<?*E6|%xZxy9?s^|PF|IV)-m7H_#AZIqn&?D}p-U@o*bPH+wv$pCtQFT^Cn9IXkqLS@WHq94lD=Mu2k(x~@>Z-GE1;q{Z^`^0U%()e9DP6Xuuin4-it7Ox3LKo4+;bsMZ1*9`?gY%P_HF>TY<jB+)Xu2CvAc+Gsl@kb$GO3Qh$s7O=-!Ys76rkg)_R(Z1z`sWEE3jq4<CLkPqRD^WBtE(uG=}1OyZmf78(d9(17rqCW}JwA`l;#|5AxAkwN-hc&_}x2qTCnjBP#u005ZKT6Vep_roC}t*cjc3o`cshqF&O4an;#%C0np@x*(Osz?jo5Q=fERJm)l43jVb6dE9uhl2r8C>9mRaUdVAt`HdsuM1`eY7vG!Z^Ob~s%6z5g2ZUTj86+pw`fJ8qA1A8xx#fH`BWK>i9n6Q+lZf@j`upe+0eD-80+-IB(XV`+SLdZ86@oXMnQ6iZwCjYw5!1*y}5+nWy_z?o86t-=#Iw`HgOS>JIN7f9mRU~rwq9?e2o|DAb$_wf1kkz@Tlby53Dzf=yGk{XD)vo$=O~0oPB40_K!IjZ)}a!WOqj1zF$qJjsbO~$@*d}xiJhJ5BxtBWPIB{2}HNuuOfqg@^WkQrn^8n`O)ymKk6SfOeW^B^gJ1znYQo3M}QkU5&JbpD&Bf2%bS|JF(=_|0WX8GL{OXRXvxxuDGrLJNw<qJJTIg-QsrCtee2#`i|bWlCys!70S7}XxVpbEd-Pdp>UfxK%@e!SQ$Gsz<nZ%H4dC7EkaAK3c>N=-=7#(~HPfswd5MR=f3EWTM=Yz+M|eh1C0-(Rlk(-kG}a(Iry1V*z0_jS^e2!S{~&4z)+&S0J<VDEl0614TG*eRs&yZ#YJeX{55!$b?ozDB6sUgyqOR<JXj=Ch&%rIUPX7SE<Ut8KGd1(Pg}>Qbcn%5dhxQ2V-HEMp$za+Qn7rgjf8?rQbTkE`;Q)mry_X9950b|KFSS;k{hcH%X_z{Cn{Drjb9?w@2q%fbgOQXS#46}w&YPioGK4LhXWyz?6&sg|k`9}7l)nv)?~P1jYn-!`z;UxO4B;o&s;gQh3X2pY2h)>^bT<cq;UEXez%&Mu1k%9Bj_tT6CZRp><MIgZLQj1z4%WgwVX$-!`WotqtETDe09n~L(D#CCV%wCR?PW+cumNkaoA7Ra*ay~_lCsy~5X<Y!>{HMS13gy8lFAIfb0sWcA5NsVIq~|1N(-;K$ZDLm5RLW@GR9DFl|Q(=1Pb@<{`cGy1q~3LVh@cx+!edm{H5n3ZwzIyr;Y{fa7bwnKe*>f!H=K5HU{kbv%r<FdYfM)KE^eRd>uBNm0BrivXa<KaVk9s)|VuSu-7O_(U{~SWWOr$gYB(BX@FfQJ1kxap^J^SV$vTJL!f!;(66p@HEfWWh=!m<_(pKwny|X0l+CjLo*4@)v-h$@C-eZI3(4XvMBlhw9(-H>Ni|ujUl+_+lyGE&uDbigrl}m%w=!TL=)zChyCG>B+acF**IuuAxrL-88)o?%x&)lLx=ALF7yT7;cVYI|N0xahOE;Xi0C+?1UqHO;o#21N!jFd9ZyLw>E|tu^1TTH3ar+ymhQS_YjB7BqCUR^{hI9Tx;bp8~%GocVPjnU>dQ$xS7V|>SplI4$cAsy`E@)>xV5m8I*T}|_9EMxe?!g|h+w{B|e$~S4Smx8`KCQ)(RcVatYS`!6$&dKlGs_a=I6|tY=gW_L>j%xd`E6#)t!Z#kRXG0SKnLgawtAA8$rO6Y<~-e(%CvL#{#SM?Mp=&_Hd|DuA3dMVNdn3BSmz0qOb5bFX4-qou>I_GOj`qKWXxvBG|M^GOx*1fmd+S+kr`Gz0QwQ^ELW3S*zb_g2Y<#^yl(@Cs4){;-Q)3RO^`+HSC%Rc->Ew)aD#v2?2<H314mK<h2m&6Q{TfVeG%10R!)AH8)-T|psM?3C7CV9M3cs-DIh!d^<5f|OORRb9V9`fFG|O{9TymYnHOT|lUA>t7AU3vpfw9k>k({xfYcloQ*D-|AGB%mk@_e0RkV8ovi4x(TGRUHv~tXi@FdSg64Yr)N~=H7s*Ll5X0W>v-SZ-UDES!I&u|UecKU0-H6Z>~R$=|Y!7ryi(OV1x+9%@kNA9E>sEDSC6R7lhgD4Z2zWv+I5;sUI=#KB&jK1B>+AMwy-PIpD8zCN?jC>5i>YArB;-1Ukh2{Z^jzM%vqo7q#sG*<%Co%3VxdqN|!te^)=!33>vy<=Z)p1g?%gQ8DrtaiTrR-3JD?oZ@;6R)fiDvLQEyg0l$?i>qc*SI^FfU;ah0+KPYE>5Lme1To$?HIil4NKmp)hp7(<5#<OarIN1Xf|D!8jv`UmEL0$?4O>Edk)#k|8LI%P)J$GMg8SSd9Gtks>}hiiR;l@8!n%;OA|)Z9`rGYS9c0zZ8Bn9USlGDbjdbcGMmIKIx9sC$^m9hjgUrGgY1|1DxHAd$M#hBJc)0??YdhNpV=mGqJJOGQYMiYfU`!B`On>v3pjJRB^Zx$`<B%a}6cm{nFfv$j}rGV6adV^c)3PI@SiOb1qtH&!3%tL>eX(5A(+Oe7`7Zn(sjChoIDt2bv*^Wwge|tIDr#v^^+px@bt{*3`nYQ3g&%dHh`jCdmkUEVSCFjFgVaXa@LH(}zP%puIP8%Uc_BP}Ty9#D{0Bl^m;V-GebZ<{M{E0FjGJ=_&BYJ_JE_prF@_p>7`1&@N!C$mKBnz;B0K8{Rma>WlirlOWce<&xY1_Po;+geIfGl!p#Xu{f^6ChO3dCUZm}iz{xAF2tY{c^LFbon_q5eJ()hk!>?(p8U;0NfvD6HZ5NdAD}?fsc=!PiYcPAE23@(#)1TJJ$ScW1>_W=!g15~gj69~{pAI5O;XIm)sB;kwR1G2TsMddD!RU1Lg}uIh?5nZRVDj+?H#SxP-8HxjD%t$?A2Z)%n(-t`z%zw0K{9q*t((KsYkdU(0z0Q4mj47l7kQZJ~McPMf#oWwhc5+x&ktJ{r&cC@DSw+Tby$j#{laBz%qX_<q_5tu(R6^U0HR1e_%nE>GpLRI?6R*b|=NwEON$NT5i~KquBbwBR^;nHS7;p8#emd`mepgRFPB}yAY6R%r_Flu$I@!C}(A<Ly%T?f^kB?nm~f3KZ=6%rN0B?3GAyP-g@J%s1mqPL71bpZl7w%<O}t05!?6+T|;4X8SSa;nM8tp!UBw0QYRj@FZZl3d%9j<R5pA2l*WyLH*Ayb0SlBW{2Ucg7c&Yz3-v?E`yY!LPT^aWn(G?)1*v1<W;b#T=li{9ya6+>$Hhx&yLnTZmD}xMRzhCDR)v@9`RC8qtqHV+4E}c<fnFB17`WHtEXmulOyo^rex#Dyjh&H?sA6bw*5a1(-zm6qpGYw#zc<&?(o?2^KV<C`J!(g<Rzfhtdf@izU+6`}Uj5lloBbWzdxU0mZ16E>Gi9Bg@5ue_*N7^0Q@cK}&sb8M<iW}XiOPw-aY83jfokBs48BjI<KE`H*h1r$Di)vQO^{GjN|-S5SI4M7q`!(i>5n8n)d1^vk0G5VuOiq1m5*?nJXzhav7g$_LBCyS4upihYAmB`DhDi&3Xjkyagi%So8W&(RBz4Re@rL`6zz4}s3s>GLi&WbSTB8(P!XY!UJaG#H07O$G}0rl?fP!C0+eSp8Lrurd2J#!FOGZ!sB3zA??LI~qPQcHky4`M>WEek#V4ILic&r~Sno?8y(q}a!m9??lAvdElnZm#xae18LrnBEYV6=pVW@eO#2rYi^POQuZx?l(R}l!Ph1L!kKXi~{p0V;Hun4=azHP-*5Ulkgx$P-9beX}0HkvO#a0W;d<-E*WN>RvyW4cd7w(DWolCzoZ`t|-uua{S~+X#i>^w(cC0vpdStRPH@WhrEMCr(uyb!VJq)N(E%H#eoAqjNh32U+P|$e77}`Eh2*3Q^X97i56oajWlhYcqKV+=$!-r4TjB?oXBqOAesbt}|7D)d{N90?RNNdvAe`xu4*uF;=k+dtU+KFL}w`ELLG$<=~{VsPGC~t$6=W!wa|UIf4olAivZO1<?#q)+6RH$(oa?P-M!7_YQGJUx37|1`49J1xGCCRQZ}XK%Ls(1;jC<wjp9pNzly=gu@=3c8z~JNzGb}i|`hv5SsL7_%PkVN@_c2NygTqy!<o)^A|>{(OT=k{ud{5=I4*L+~z))#n8<8<U;V(QX*TZ$qZ6KBw7Y9(uY?|U!bgoC$^8`n#_)W7Se-{4IY)A_pl73pw&<r*y(qRZ_j|osk11HfA7Apwk0ZXi<TZnyU#_fR+3+`&57ZsMSkSHwkfaBbre$`F*K$R7S)vh>c{=d5dzf-_w*DRhFdNmuFrVDkvGGAkSG&Mqo&Vg0fIgbjUc8*aXZtDs***4mDL=Rr{3LGLf)L%VkcuezRTh!DZ8+@-T%4E?ta}*P`X^tG}AN8Io&<<H?QSd%?hB`1ANSr=G}5YqMVHHm%7GkQ7$n`Gs)4J-bM9_%niy{Hz?ki-u{P4M{gfXq1-<8ckMgxyZaN%p2(z`O7NNER^akd_YOlY^*_JBIm636YdcPao#LjsFEAr84dQ4Td87_~8-@Xt%H(K4J~C+P1wA!LoREQTTCsomiq6CsycUHY=(_(ab9pT9R<VN`mX~2rK`vujonW|~=~6Z4K#XbPK~m6-u(l~8Aw<0{!7P+eco=|WQ+&7@w39`kyajJz%>s=r+I6E9fBRH1v=?~y9$8$J0V6EaA$H4J(|{huL{YGGcW98%nUg-V-cUX<DJeN;siufnaB=PUX(8nQq~JR&N6bfP%g#0H3gJFpPH@}gF%aMV>f`*F@+XF5EFql(V(HWnNxSM;f|sK`)q#xZ#9N8VlsdjHQ3kdhzh|$$Tl&pDwX9li-3+Xx9XH@z={tg_mR*D_L1|?X4$@|N&96Y9QHaok>PN{KPqtJO{53o_ZZ($d>f;6Qjh>meYF?oCr}8q@jqzlkXlMAD${owvbv&*%Y$f*paN5*DpG1vy6_SEoW(@`UbETf9DxrSoL3sPzOdrv5PPEfb_P|q`=;}GXbHF*k)m*=)RqLbHZeY3&E3)w^N&LOe7|pJ{j+~2^0%s%aMb5z(dRBlWEJ+oKL8fwG>2u__vPu7$1Hl4*08mplF@)Rm2b(xg&$Sc*4@znAWDl}4o1Gs(oGZGTjG)_N8JD%_S&ERxbKx0#aeV-jEJgKvJVpcu3&5|%6L-OgzZe3t-zz^jUPTMs!mh3l@|`s=tQ{<SiZ4BF5{F>USSjypfTa~k+YX^#_a{S2YgrOq_U#eb?CS!KwT#*toM+ct+p>Yxi!*_s^+AL(yEwkXTmNjgDCsW4qX!;&If-)bf@XW7+U%?{H~K0(s&N|wiF(4r8Ubvoko5h$Rr*eu8!t9yx0Gq?M4C-U>A202?RLN?@b+i7C88$q;}Gj04JyU^cmT7==Jtv4|1{EQpLun?qbZF1Y4`&b0TKqW`Sd&DKSSivq9<b(D(%1}BzNz5?m{_F?-jtd)f|;)c`36SKIatceH1fbc(SQEJAKT$d0N1`V+*lW%R`BQYY1%U;PkHW#$`>i|B?8vXeh3Go8ok&Kzu|$0p2i8hC<`+qb5ozkrs**m8Jf@6AFD!1_e6297s6pzeOgFZ})F)Z8mNg*;bSEL9asjVmndq<9uc;fS+6H<Qqp74dJ69T2V_+P=?R>HSML6=yc4W!jMBM?&NIWs{P%I1FnVKlD|+gwPGdJQ_m%o`NgCex3(U8$up=CCJ#s~U1vV{@^+La`h{dRjuSB+B~m($<H0NAdV{dXeTF^&px>ycEbk+rN|54G-WA%lJa5AC7a#gdyPTJv9I_?z*^ag&f4$h>k3AV0!CIkp6!h}oOVIjLp5MpCwSXbpu9`RrP&wM$>Q{Z=1zaV!6#WKqyy{m@F?Y|S-fjOl*^2@AbkJK41PJ$eetN&NWVxfGym{}sS-T;Hs+~#4wN?$$Uw07Zd)LVP<pzzX+BTf2Y4f2?S0ueEtl1l8^==*akHmFT?LOe1JuNd5c_<_xe8b);j=ce(NLB`)xDu0ja0fOO8bG#+AeY^H#1QV}q#PVk3xstdMnIywLP#&6aGj$ugQH|)%^jd=IpwP11}fi@D^~1X0<9EotO1l*QaQ0i^|Q>gPs=YxfPdqT|K27QKo2YbzXwou5)T|V=!Ssn+bH!aH5N-z?#Kzg6Q>$sY#^MzB!x=vAPb(Nxh#Wu6-mr7HMwa9l`fzcmeEBNM3!!vL6*LI_|LQg*Vi~FXoZ+GycXzWdXUAHvUoAT+c#T>cz|@X32^Z*_)qqF62%vj;fAIHo{u(h=lE_AYOxj0D6AP(OT(Ak<^t8aD9B$aD@wOwm=Xk*)(NGGr&uK8$U5qWe>pN}ku`y=C0om7Md(PgS++uNYAFWTcLZTMBz!U|Pb=WhA?+f{rw>p*6_gf-1W=8>w>X}Ty(;vC1q0<-h^PxVDaWBJB+V@$bYup_z3tDA#JQifGRNO;v1$Z6j;0t<i;?eqjiJrsIKRu}<!)UtQf*RB`;U+3CH{rzAZD>(Kv~;$!EKGGKJgN`?~WRt%hFVWUe=nvE!BL(C~npHTLa_BS~^jdhBzT^!YH{>JK)|81||SHe`D~@-3EPY3hHoPrG<fY<CH?aJ<^iNxQV$~-PH6bjgh}Gm70+gN=dyW#B7o~cJFt_Ei)(PWWE|Xdg2`^W!F*Q9CO-AKn^OV)<GDf%s5~B>?{c@z)tj=D?hu63jUBkZCV8E6~%knVtyg|ebnd#f|*7@h83L%fskZXehvkIkJ(IPKyndla?+fg^bTJ8qBG!@3z@C7pFG6#QhsH_yhwDV1I&>ER-YJztp*6I3UK;@KurtUb-)$E_%@k*{Bw<V-EGR--LNGxyMzvHRhw+bf15JgW-&Gr!O3$1c@yr~&4OwKc{3jEIJuVTSCKqn4t0&QX1K=TFmTz_A!Klw-w<)BP>qYzr9Nkrh>2?td;J;ar~%r8QS<~-JhZQp1z_1zWDhihb=>8A)XIxH?e$#t7kA)p`9^<tgTh0AM2fAOg}gvIFXw_o=4fIMHKtPnTCKHXF?Vsk!H<!wwxGJ$D@Z8=A-x^!x6hM5VRGvz7Or^|Mc*fMg34NfR5Ca`8DmO<7f%p7IZ8p+xZ&nuY)FRIYN*(4l=%#dKD^%Cr`l{%hp#hffmxv?DOpf??{PpMe)ZjiT~nF7L`NZcFEx<(8)D;cQ6CP1GTAnh-IAV-*BZTgg?{vl>8u}6MM2fi+J1cayu4+oXfI`%|BeHk2G@+9E3ria>a_dJ4FeV8O$@p#i?-tNwLx5A#T-~Jq6w_ZBK!Mt)}+LKt$Hyu>ZZLWGGG)F(_oobvXDe@npf%5S|qZA;kQG<+!c@bpS4oq{Om!;t0pMy6<thn6v>X{KdIH<GR0%uXbKsh3Sr4Uw7skv1wMo@a&><?=#SrympqYhDN9~vpFdu&Bv6K@U`u2VMOlr-J7K0~qRujiXRf*Ef=&i$i}FYIeV;Nw(c!YPAtn#!Kirnv_wzuf`5J3KZ$?tJ=BWiAmt1ip?dGczdA{-wYkMWuexGG;aws3Xhn|&wzqj5y9H?$9h-=Ki!3Lq#m5=)gc<R!tbA-R+!cHV_&U#!7NM^-udoZ6OR!SKMr7wei;!PjJGfA7hheOeCYSVdy&&n`2`yEZ-)64$n^hg>-4^qv2Sb-W-z`+%4LCki~0RsYk3VUSFG&V?AFMD5aq-<l7GYB@fK;4_fvt9NXrvJP7!v$Amk>h%zm)|mqfaiB8x7F9X9fr#lmhYCKs1&P5kNk#xQ!|AAE?h#fh*{4IdTcR@UC4;7h9u)l1QTi)tQGQX;>!R!4?s=999+nldWE-MqvK#U?oxJ~jq>=VtNv0A(^W*#f`+1C@d6tp8T2v~ofEdlNWE^Sud85nsn_D~ZV5ntRl4fDm%1w3j29qj4J!j%m+i@aC8QIKA3IE6zT5<R=6}WiZvYAKp9)=;SpCb&s$B<|fMt;xEOaVx#j7<HP?lnr*w^?#Sg#oL540SA@Vo^FSmO%q?X<@a9jRL7a*K@%*eq*Fi!k(yqIV~*FT{z*_}QgkYge@|txM~|tRn*YYdSjirye?Bgl*#7Uu8-kJVJG4J2ACaPm);UEMYvQBZWzrJlbFElL-}LM1r7)E=LmfYS0<@Q*!klNQ8Arn4vQx^z|#v-%<$Fv~rR@+n?E4Z8a7fnc&FxIu1Y@36HPwgJ<$}xr;>f0JX^x&K4X!HDDCkH;OO55@x6t8)hvPkEgcyYG#F1G`W&llUqJxqh=d7rnsk~)VpD&0%lLCbO!tNI^UC<h~u_WZ~}Q=nTj1BBy>2*WpP(>90vE!>OfujZVztb*Z)5rEa;eJV@_KonZWy0t5LGAYn&hyJUGTw>(^qBP~0gXvp1vrS<fg7983>o)?hty&s-HOVV|oP$p<F8hp@+Yi!4awL1%v=t*S}L#M4)@4$r<9xx=`_N@%8|<D&V0&j@5IE>!UZ<hRi@+iyVXXy)w;PAU#>R;H6LoesjRWWg@we4aS#Yoq;jqm(nEcwDT-+F&7)R^k%V45DO}YsC&>nyyp}@FJs{QiY(5+A~{*fa5gB6yy1hgg{Z4p^%?8^OkKEufx6|s)Zt0vfMP>+T6erRhj#`46(wC@x!nbiB?P_bZ-QGnc()HYQ)lId=&z-Jfpw}CYua+*y24;&S7IQ@H-~pBIl}(qrOKfbSL^9<^+}Y#qcR$2|)SE3-yzRk1=V9fT}q>g8PyO8M6s90Y>x|l?=t+v%wq6r2)WK+*1pHVJ)oQX~v`3lTG*Eh{tm89`}oepfdy4Nx8rY<&!=2IagxEC1paOmeY8P5SKBseEzM?<QJnR>jA=}r_i8|Y-fqpCt<nKd#`4g_>7Cb%k#F~c>aG|CA~c1b9(sMh65?09>R3@76ZHLIsVIvCmotZVx4=#!aNc(`D+IFBx@Z`vEdETIr!oV9W;(y1isrh^(Cud^@!y4#2hn}$n)+D=E1O~^m;M;0L>7;1fDY-H^vfC+h3fKR0@JcX+LB*J)AM2{U3zs=w4Vv6<Cty4=N8z&d<p)+k1HpG3Xgw6|yPTl)iR4>pe*M_;c6?s#Da?J6py9{=}hF1bP^78UvR(MG^4?O-NK#pO`5^4ynzP;SN*_QV$s@;k3=plZ_<lhC(^1#|BDPG-21x)wnfwrm2(#y;!M)QgQ&{3N7S=?$}6$S%7e)E0$ASbooS<yb|R}gnTvRT#hv`Wpx%1UEJ^hhWxuP0Cn7X_SqdKmu~ycd`SM_PRJtk%C}k26?FuYb6k_wE4w!rw}cE<N=W+8{ow_z0IUG509R6++d1d%=9XSV7ulCLahD-Gzu72Z)&5c=zjmVhs&`C_3QWz_b|cEG??lpNmF}HNy3DrM{ckDN%C$jWxAxg)yV)?sz?$>5$IXVONzzm@S2q*zI~#2~JJ5crcUSLkcD5_*ZO}~1%D`87A-8M<Vi{kzR<m}=v=2(XakuAvpK(qgkb}Mt;i=Jxg2=-y>7Mn4tH{H*`}Q!^oHzQ?z%Z#d5(|Kr{sdWbZCb}yYi+W)t6y^%SDP~ffj1=N3071@Ns>y3N-S$*t6=u)+@z$|)~cWlIS#v_arocucC9B2t(UZ`d9<}O3@=BhSr+*E?friXf3PRyFxA;okG1ymbOT4~(vh-biGzwbxnGpDNmcz#*4f4D=+f-q(xj*o3&5T<3^#SMo8PbtrN%NV8`GLeZjHGP#Lytn3BTLxRU0LnT>C2H>w!~>Y)@o+QWW(5j+oH&+aIMWygyHXzqDB>)cKw5PzV+h5&~gaCrx3Zm-XuH?6w&8OQ=RS%C7%GwP$^8YSl0e+>DI;gZh`QVXkiJ?)i8;J{~(({@GGaT`>&9I$1-?Y{Rgd;epJHe{*dIw@>-CG(pg1o+QuyK7l@(a3|IuM^S6+f^L8%p=$MeF8a!1Bvf`Om6G!&6=5e4f-CY5?Z>hH9z9Y|t72+SyX8D@zIF>IdFS<DeyVBrH_YiQK|g8l3h!{zoK5R2Pub+!z-sQgHl4B%>6)Sapl5qlv(Z0zyyOVtV;1T{vznB$(ViQW%aT_Kw0@2CwG`Kmu|wibM}|8<L|J4*nl#hYId_UDP9l*+t%~zMqJ`*HygrwsDY}Oy$15D-^A9tbA4VcliZW0JU9*9f?biZqaKNz`4-gCl5S#}Hj>Lij-q8H(U~6)6f<1AYXx6*46aCx1X*P;+tR&fbX$>0ylRy9%9v+a0;~{Y*9>~KuQa`D806-ILZCVW@+<ja>Fv4r$TZIBW@UWtAe40pK2u)RQ@n59_8acsvN1xf<TO_>-fIdWM;#-(KxeSS`2L%jFg%6_ue;G8f()_<<-X)*%|1X-pL8EY`yg<|3us~6ORqK|R%9xTYE>cM>dz9)`SU>j8w7ih=085CwGxJO_I%DAgPQ%h>j4N`c(HpR9qwxWbd37vwy~kW63Jq*&Eg-HKLZA7R(&R@qEvrdlbmrDsD<rI_8Gr!eBDfruFxTC<CRk9=M-7NlXG4C-A+yJk!pOldgK)B^PGw`u$)wA(LsAb;Yu7vsgHV}OMrx9Vit}Sxhs40zthhy!;nC6cM`ud089AGfVgW9&?^7D7>ep269aDKjfT_kv?b0}}9;I~?ZwqOr?ISRe+KZvmzQGA0W(?Z|77t)|X*ZRnOb$q&6o$S0W#UAejcI3sajHy22-3y;xcmnLSt87BX*Un_#|UZ0ofBp!_T(we`;omDBAA7^DHvrfkoi}2K4_bxRhj~!N58RomCdyJC9kU#=!yRxb1vkgC&Es#l+GAfb)9GbN?!$oIt;zG+L9G}^&PumwbT;z_4??NcJ)FGz2+Ddjig`59PW&uoTwNV*lw7wha5n14m3}Ia4t(+$IxwbAD)<*EbRmY9GeAQD;gUq$U{((=${@rDs1$LxjzVfF3okTay(~OUR5wiKd<gEicvN^1Dc3il>P&N-j%GQB;AkCUY2{#G@~G#XWAJ;0gqoEYLco@02DJg$@3ELD>(_?AKuvJ9T^<QxJwP^72PsT;`W7^(#w53G6k^PIB2Fl{02F-rifgj%#QZ9t0Y)PE#T?Idu59#py%I`67P>g;wdcW42QMcw5KQ;Hq|AWyKSaW3(yT0Be(Mf2TZ)qH>o5ZZM_JV7kGX0*Ld+O`F(5@1W*;A%2UtPCg-#Yv_5G*AUJ5nzeWmvCpj#FV|c=3?Xq8M^2!5^4I=bJmQw^*BuM;<%EEh)svbL)?aFH9iP;oju_&@Dbv%~dnxDS^h2Vl@*k+vsbsi|g1|lTWV1w{#1}I3gL#RhMko*boBE)C40*Oxge+B#g&C)A)&Cq1hArMNU0^B#uxDim&Fzs9qr?&55vN=rhK%R*O=G#U$#+gB*Br<yOljr108QiBi93CjecVf;LtYRGpE;CyW2fhw1u^>c5#LvkYVHJjY=YJ5bcp9EJBXPaML4xWodcv_|DH@Mz+SnNUnjY8^sdYLzA2o+(URQk~)^YDKAs056B^S-L5(sfJ(`oFFNc`JXK$MO_f-WuDZ6_b9kEbVm1{+Ebr`9<fs*IL1)a#d<LD-Wj>&1M?+xB6&YKsxS&j^blJE#-}uWG0^K!JA=DaTbH;d^*{!xwE%l&0EHyecL{w5PrdMbx#x;PU{bA8&;gffoHM{Hg&lI%k@D5((ttyo_7KRV@4%hT6?FX~9NrxJpnGJxbV_AmpY{E!Isf7_EwL0oLTjc`2E=JA`_a?q|FZ-Apid^SeF{Fm6Z}K@L>hQ*}aX{Q4Z37;P;SfGGesJF@n7H=Lg%FmI?x4nm1|zaYrjmXJ%_^Y7Q^u0a@v_x~O*_jh1L6J5u8EegX>LIX*E#vOeJoakQ51X-+#t>`&*;>45vC?&DY12>P7P$Z?qFJ;(l+o~aG(W@nKR*gJ1c>b({C-sK#?~&j#_s5<RREWH2A<6fEs?2CBp>#0<X~frl=MyTU9ZV#XU<@LF(#M~wgF)>0%MH^O!rsBuY}VYv$K5evl6cu5Syi+4mXgNdnHb4#ADq3}DptseO*j_3m>&?}9b!R?S??nKdWU8ST0;giR5(3JXP309CUOQeb=O^pB#1cm?Rs$i2``(lPz+schVL7^B~q8C%@LgSWAWSQ2L3Li1%{%6#@M@{`cC6{a(a%!!=`Meh7~;(DLsUbLSm)Gl+qhnGY2(}9fqGZUg|dDiVOO~Vjv1js&tdBTT`_|3_aP+!EX*GbD?9Dw*_(eSU<cX-^mgdfYix_Ma~7CdX3GLp|3$9h`x+}rw@*MX_`$5eN#IB+8JPuWI$|Okn#b|K?<tEI`y<q_A=4e?53j5#oFK0WII&qAByW0kIFu{_UjdZLE=j^@AgpP<SP~9AAbYxK#yx6I!@!$<JbR)|9nyyZ~F94=uCwPifR&qM*0^Mb*2;J&P)I|rcD_N%StVbOOG;4vrDV?r)b?)C@fRk_c2c3y0B}^Qhu+n?TCeN(YC0ZTopyLiyU&iBS^C{U}-owGUA}~=I$XqhOc)3(bRJ4AsmDhS!ZzANh^wbGgJhRisyv&)FTW<_TLWaztn5>)aXF=ie_pf)0kte<qQ+8!-M~lf~<-#J_Q|HlC$gBH1YBn0g)5jUO-t0Dao9)i4#?2D2vB_n)>M*Ru#C1PSSO((OhH?LV0U{-ny<vSlX}V9mGgXKRk|)>8_!Wr5KKTfKL3xRM|4(8&^v@#K1NZ4d@UOgDZ5{OF0fa8-&MRc(-ujraI+A9nB3uLbn{N!odGBi!-r#mx;6aY?tf}?fQSSMqL;4?=xF!yRL5*g#%q+XP#o@j@Y(+t8Wl6U#&Dj(%71XHcn7}#4=h<SZ<*_S5+!`LYYd3E)FXu`wD{)zM#oSU<x-BT*Pu^BNSqAIs}^I4Q2_iM#r(;3XSSmt+B24%bf<$`Au9v!-EuWN$F4s_B<fM0eHqLsTTi`Lt9=1xzYm96ed&m7!aoMrCh6S@m7oQdM?z8QKT!7s>0>9*ws4Mkh*2ZhKJ`b(JK_k47OhHqKSlS&OX1~pakxwkZ7$7t7MKp!f$%6;qC0)zz~rN$c9-@eN^1}C=L1PYr!zbGEx)0+D1I7HOj5Z>ocdJxsLt-X+aoJD!u+>K(QNB=}UuX;c!VY^<)3I4OxkS6?fDi41wL^d7%_ln8|uS7lWE1&jgbdPRe+9_M}(Q1iSm!(ND<tq-!|fejptQN+%_4Shm=pFrIc9ye)wRmQ@Gns=d<n*JHvQP;R*&%G5eZP{{bVyaDgINz!iKV&c8O-5nSoR(0|>FbPw`5Hg4r!b6LDmJ+5e7iw`)PoQgLI9T}Qp3X_ZNvr+<z%A_w@gFSZNHp3Lbs~qj>w*Uc9uW=at_dQVvjPPpBJ<!b8$2&(X-^n9AY7oWMw|pgE+xUlv8Pz@RO@FqB#|DXX;HHdF#hIbF8k+4Q`&-(oB$E+5n(OO0fRCbhRuot`m-FF2t$-WpUiJie_B%b-Zn;5v&tYK?|#*GAnkT64|-#g5+l~1A(`&NK%$77#!at(UL!Nb3Y($XTj7GT<F7LiU%|xfEf@d8RA9B5_nDqIktzSwN&cv}5CRc#<=nRJt!>+jGZVwx2M8h{sGJ9On|re=X3AR#wxQL5d|gETs3QV}KCqK`fr7a=k}G5CDhqZdZA3IFJW5IU`kRmLh7<_sA9nrT>?*1A{=5tqbZJwG)xS)CL;{wL)*d^xfoTzLRo2zW4^M^yemwmj{M0g{@H0jMNIK?3BWxMO=I2H0gkMRAKxcn{m$6|6r-BwNG>1Fzwg}{y(j_|nxdT;xIN!Xl0~4#ngz~_|zmPd^jkytY*u0<gx((ihoKS0+<(~-C&C)-R37EACC9K<>xX_)M%#VT|Vm_Me???X3QopwBsKVoxTQH}-gOw00ZkEWhze~Z)#!y`6IqBG@7Kgg%LFHN<*q_((31$qey3I7po+EoO`S3=w43>%gijpCA&HuQ|(pti0i{Y>@v52}&8WFTAG6)2_?4TM_!-FkG>ba5$I4%H!>*0CNX90$R;zrPI$9}CvyHvjx8A0XtbNj*3d*p-gS$i++7CrcD4B{gl*~!B06V1#jgokl0L{jM!7EcZf`b=s1S;eap2dk(Mu`;IQQH2b2&*~T}s_Y7rJqo;B2lLEYcyPY>AkEmxif2&l5tu;tx=nRI9}3>5pI9W}&DZY{G?$w3P<t|#KUs><^bh>jMa8i7sX(&X;&UJbjc><6_6B+{abj^Ihx%gHCl@Fi<CW|<C<74dJvTcjbSo4LzBoKp_ti!SkPcCRlQy47?Ek!-x|UH7`^F&_TRM<aq$N4Ar}^S3g5VcseJt3`Ei~UhoX+0fiU1*dM=L7R2x!~|5~h{cYY0N#6hM#!8wd63QuvKF8~a__>i$<#XCWS|{=d}K*5lC_bda8YoF;YI{T<-cd(lIjVpGfP^CRH@mLze!K$TFNln`;Iev9kf_{lTJ<_E&p+1VNgP(s*v5!wPPYgA;^@%kz9Zk?XXKZTNQAf%jiolg^NpSilyB`^Y#%{!Mh9w5*H*}e+97o~<Y8@xr^?u~^Ph);v}QU4Hz%Iubgq57{=YuX=LrPT3Z>vghS^E%poQQa9YI1J7es)+;ag5<lHOiA_P1&O`<0>%fxAT5`L{ULHLmLx+cNv#@CoikwQ2aJfRM~sl%>%l`QYd}d{1TSYE)PU+!VRzJf6iLSjv6xg+AoeRR7@B6?X;VnA$2YOCnHx^RUj~(N4vN0fUvkoIko{cEFl`6XX`*7HXUovHvtS05Cg$zf^o2nNMWzB&HVq(q*lnmvQy(_uj<2qTjcV4&ZIvO=t_sC5Jvvwls}MUeX`sunAq7mBo?X;y8x=kfdp1JfJ$)RV;BnN3IrkM+9b*iERq9J(9T9RQG>B;p`G<%K1z;0vIh;Pon5v=w<%=JMZ~WFddt<i$Z|rh9Q#+*4M>B$mFb>(D*X`vVnsfpUL=1I9WnLW|mXqHg+5#kwhn2^G^Q$9@56iCq=WXm}yyNk7otC~VuLqiC!S#vB42_P*T+VqMMlBL&pSF-!QD#w8Z+WyRNL79*&^Jj%AplvT$bYLFcyeHDz->rCV>PtM-pY_uwvJ0*0Vs4u!uN=B4d!F_0w5)RgIKf<oN<6rc&SY=uM*HA17>ueh<ookNr@KhdOD(UEy11Gp0(3Mc;QG>P<T#VkxvxY{oxYb)3F?+I>q=&M=LcIx9+<;a$J%d{QLQ}KWL6UB=P4``t~;k-dt_}Aca^ZM<}@601FqS6aW)@)ADF>*%%wkGzI~}c>D~f9ALC6czsogmQ1Q8RJ+KRM!i*HYy9d*j^uD!TFT--?v1dBBE+}k<=G;Q@GA5->uGg7XPp>(#1xmH4i@CPZbD6TTmjX@CQHA31f*J<AC2{h7|?k8FS{#d++#oy_x<ko68P8#n*UFm5j52+#hZ@DFm4Pf)KVkN0;(D8&^+*4hHaikFP5Y>Um7eH_@-?>_oJe@VZ`9zKF}*oS<5Vhc##9bPx>GWxMkFrl~XJ8fgxoFF6Rj{a}9~}@uRMNpYzb`<SI>_mYlNb*n_QbWvLlL>f{f4Lc4C%>f$4dd~noS2Ju(hUjY`jry_Q{s^JvJ^Jb69BB#hO`brfMz;Xh_^xmaAIPl0~dEgAq222G5I$U0+LC0S^c9srwM)*xzbH|B}<+=f4-}ha>U+*oAQ00Gq7d9+$4^D=E>bNC-?b!zlJ(XupIHWVl2haf?2Cw_sx&f9aXh50iJ?cUU5gZecE|UN_gYyQxDow8(b}AXyfQ;HIH+UZMwsJn-W7^<W{oeR~Ta-pY@3lz7IuXwp@(F;;9NK6u^odc$zr3Ak6{tbcoZ{EAXk6V}^gWnq^0CQ`vK<TAJaXK%ZT?y!_!ya*n`zB~!+TJjq<*BS;EvWPiQKdS-x}7~ZEJ6ntzd__rZ$F|)7W)99V@fx{8bP+pM5#S1&HYW@6E0KJ|Qpdqdxpd($dZo^1-D&RH(&YN|yPGtC=G7QR0;@y|xj>am82|x%7rhXNzXk^=iy9QD+Sz&(<Iw)#hPu57K8_-OnQdRQ4o_wMU3<lTWP!FQP1#8BHBOR2E%TwC>GVuz*AH|LY+6I5#_=>}t;sIyl^Ax@EWq^Y@J%I+zDo_}P1Nh|Tw>F!h5@_sdDp>DWC)1eLG}J@3N6kr4;oje48rOy!IP`AtSND#O_P5>!cOG0V>o9LSZBiR5_gnd{{O&<>KcBB+1|QpeI?R<dM_gNF3ddcCi|e>Vpm+nyJF?hLZR-|A=M+d#YzSl$utj%)Y{rHIpjp5Laj?-RV?mxqNXBzlhH4Fo6yJM1!(bb$s)2w1{j1r!;;;b0YA>Pno|d?h(Ny>M|Wlk9D>K6P(O#L*r&0SpRDRH>|iB9NqYHKWzA3Twrc71>HgHGkS6Ym>5Zl$`B6_WE^{OlIba`Sdho3^66o>gj~KbnSpiki%M1O98vO*O&s7d1iOn84@t#wnZ&KCzT_|#gvzt*G5c>G@LE!)Qs>_FRkG>S&7W!>5p{U{MU$>!->%B_6!|{!|<@cwiKxgman}GSZ=r63Bc2KFM)=zNZY1Uyh)a%f0Yt@tWEtmp8Q4n5YX*hzjVMBZ0me1{SQ$RTdi-3qWczBsqs+R7}~Pg!q-!BXe)}#2})+sJxzRD9hndS{#E+uU!i`z9~_iDj=Lky#Q&JBXjZoh{8LEpuj?WNpvSuqnPi0f<?(R17j=(Z6P_v%%X2X608}0#l#kFsCyKp?hCz_@Mu)kPEGjS!ttyF@Md&rvdddPX(I~;L#i({sW4+Fi3eXn<GsV7|JLonncU9;D>O7jEl>k<1ifzh9M#_ipf(}#KzpFu~$eiwMaxxMHxdH?d$(AvQ<RE1j1=B5=qbqly<S@8HHdYDNIO#Udp3S@zX;KffGsZ6w1EPBvhQuXi+8Z{|TATUSdO+%KSJbFI36^DWX+(;6RGYWqiy5;^tJ4(_Le9@QcJUBxD&hAco+;x6n3U+?d%oIMAHnAXVu$F`H@7k=A|^ZvWHFGDN@Jz4c|7EZjiUQHowJ%cX)<3yJ*O_;>sN>nVB1D0es_>R!1$q|4!wKl(b&K@{Z`|AQ7C;UH4PJhqRD<EdZFSd+or*M&x@Z~UE9$r`$aeCl>z63ojwtsPIOS3cy9C)y#pFOihIREA%MY%K2G~%<JZ@s#JT{LIi*uxT?aACilt%Ht&V&c=}1V`kJ(B|`pAM_d2tAURgc^3J`MlZ@C@gT*~)#VTdGL%5T?lQ>V@V5SY|)&edul?WW>7}FQ^W&jNn{a#C!++|D@V2`W7ZG*W&Mz*kd?2u82pwVsCXa7;-Yo?omc`c^ly_%y-U-%;qEuP4y%{MIA}6Kx_o^<V0Tf?vZMtBr7tepT`LS{~p1da_S|aQD&RIm|4W5)rkyEX)Q0DQL!Wm#EuOuM#92FI)N7#Xq;=H?v!XG)X-!&8qh&AFR?hyG8H6ZM+WZNu#ht0(UDePT?-(DKMgNw3(A0mm%Bg32}I_h=q3dL6|5<M{C(?pR{#mwOwX2k^s1D9DMwMNZ(+zq&>*(<T_{Js_ei&nba<X{c14mAa3eH%)`my0Bkv_+ujX6>YwWl?nFM1S*I7GbSaL@jR!pDXk=MYXe)jP=vV_Z@ks4S0xaXVw)~3an@xevk1w;%s>QFnFh>M&IRd*a>pPeCyxe3&i9G}b~L9E}zjmb<@%F|iq4#1ciLn2PR?j-?kEqlM`)`(l6=<ybX;%lhCX>G>>`?8u44*B@=07XyHmtaOo);wQY&MGGT%bHt#7}X%A1^?Fib)S(onWU%FLUZ$q>lbKwCEw2ix*MmK9ea^syC7h2Gq8UfzkOv6J-^VV0O-L%f8`N!1;mv&S4!z5UZWJBVP>S%fYzeQ&9wERRmQ~N#$u~`iNX@Q&ha_5VMT}rg^f78-_V{>838cZHi5c^9k>F#;psItcG8LC(Oc!Q9PJ`)=2?L?XpW}HA@r|;&cSz&G9`^zWfzFDu+?s}qRTAG8SR_g`*sKTSg=f#3tB!{1{h%e#R~21CP&W;+*u)>3ty}Kg7>@Hh!(1Lf=z2y#EzX<)QaK@vjB`Sf}Dv3OTHFaEet~u&KVC?v-A<s5khgEzX5>f+ezKvQH|heSq8M&b^3sEL4C+ol4nvBXQ^(fCb;b%FV(=Blmg`nsg3TB7=Xk?ptO>)Gp?#FEUvxB$6e~1wHp)Sgc+W|0NP)UOX;V9QP$59nxqARs{D|aWKY+i#BN@2o>TKM?9IE{Or>Rn<qM+cd*1~{#<`n+>iI5+V7Qi#epP^UvGkc){Gu-^ee+$%CAAMOL}vzrvWp}vq_@R2j*^8DhOLeeRitj*)&LbPy>J+T=*>6E{;(_zbq~iPiiQ0!0xbb{)HvgL8k%Lya-`!)x~`gv)saE}r~`fdfHj*NSeri)79sNxYMAc;*}?Oa?_@@+^<b2YEHgNg@D8tY5wye_{8~21OFMcANvdbbT22fp-4g#>FD6lelq`f4YGZ5Bu%)b_;7M!^e@}P+^s{2_Dx^x^xWY*h!UZC-ZkArA=zU5n99d5#imHHu;9GwxUQ4fojuFZkAZ)VQJ%S8N+ExrbyQ-IQ^qVf8@ZhKAh<ioG#2*Ru{=+iKH*RhNYpSC_3-e9uTBE>&W<`6dcEKwi!0YsNfNb#ipa-3<@e_UDM*Fti6Rcz)zvx<g3MWDLfhEOqdS+$~pVDive-50Xp*};m%gvXkzSxhPkMprM@lcffm2d2!0fZ#AkSy=|mU}U);WmKU932G@9yJ>%#sUEdbtV1<1L>hDxL~!9Olc`t&D5%Uz&171euc^tt8EyLrpBv+w~%)-sumJp>JM)(&c$DGTM_Z<u;%JDE9l!zpi%{%pY#SZadLvpR5MVM?R*zb^&E`D!U}Km0=*W#tD>Tg5A8?YJWZr#%3(xf8@Qp;5IZ8a`iifw3^9>#Z`2a~a`<`&nM{MqKnNQMWLXIvDl(iSGo|$|<~xS>^)<RjP=!bt;^hcnPk`qunatY<h0R{jTO8{-8vKB20}TEQ6;mmbGTlgr1T&WH8qHdx5=)EJaPEPyWf;<vGswG+G}}lxZej=IxM?iAHe}W5F%SjAE3E7!JsoOG%VPbAZbtap=h}3!^=SwpB+~$OG{OVg7bJ!Qas=xRyS8I9LOcPKasq1b1SmNmiMTmH5da5J5P$?4FblJf@vz?*4*ZYRN8O*-I=Zj*0dY%9OpKspk}0K>B42Lq`Y2uiU?VULbOLe$a004LlAdp;*H<m6quw2*Wg?XYkOuQMZ$>GY6r7l-uu71yay^Wgc2V$qKFF`lSdCw)=gfNHzZaPs@k<(GYHPoMELUDEAGZ;RuJ@0)F;g46Zj3oaPGx-iwDcq`Sy#C>x~s6Lhz1Jmn!f$GnMP0|OqImxZJH*|^)xCR<j2y!GgE<yvEWOvkqnE|)M@&fT{d>?`%SgKpB?8&Rr{mJIU3@KUewQ8-JuO%YNMCfBN*#r0Y*>nx+8)Sag7sXG&mC^WUx`bNleR)<a!Te0mk)VV8E7>#}xonLHn_0c%Po`RV3+98`4340C+j8%e9<~g-%wpCYK9NEEa`DhM&v@np{vFE*4M50x2x=*}!xx4yq2-?&Y<W&qedH?3Q_RnLzP)v}j_{BzM-zOzps627)rKO)uU`-(N&DiTEv<g9yO(58{u0#XHYy(0#wo^Ej@}@_)=VCOKh-CY1Z1zS;AL*@G)%fffw{knGOJvYE3GJ%bz+&AVsb0_9q4vB02)v9zZU=#oK7W;Fo@P=!R3z=lAJfFht4vHaV!zL3Y%Bk4t~xXUOg7y?jO1K>J)X6?Rhm8E+ItM@8njBNd(sLB$<I@T_wk-m4c_;|>G49kHAp7m6tDt5@HHZ_Hfb5HJ6=Z9^sQ^e!)XqL>>cl}$o3!?#_<b5#Afr#i6!DuoaR@I@II`HOt_GeGS{2qJs-#ZVEg}0E)Y`JwUv-EWB`FqLkZMU_$d`~x-THsuVlbvMlSbwCf-7cLomF}qA(9_wooFM@QaQ5?%Y%d{j_vY(tn%S-Ip?|pN^6C4Q-t2mFU0uuVP8pYV^`EW70T^e4F8xja&f|_>8z@M3?Z9zm%(`ioiB3JkP9C7!^;fV+us}&{&S5+Z=Q}o8P<E#^T*`MjYnV~H;oruxS+4&j6E};c^O!$LeR<QFdTUyq1ZFR#V}4c2wI)^V%+Q@~R*dp`b~ee2qFh$vYgS{=+@amEiwqFFmosBmi&#j#XC2=x4!+{->B@v~Y;3INsBp<qky$mWeQLJGk}H$72Wx6R2HWWua5-oTRA_kGsgpfttl*n_?Cm$M=`CMl%K>f$0D7aH?dVwZo362C?|M02W9H!SObvDIrl@d%+sqzg=5WF3E)HVC@pv8&2TDu@z`siRr62=(H->gP;vVZ<rmGjm-b(eCl}*~S@{cVX5nLxl%0;KBPlqP3GDo%7<w7R~GN=X1%D@T{EF2Wh1@tx>oyM$_xx>ysvzPA74>vf}W~q-Y|1xCEu*-Ka>_8I_B#@s*$t<Nj)77ofOv>f0HSwUpJd=f?@Nm!q#+hIs1}HGl!~-W7q>wy&{YRsCO5c_2qmJ%9T6u1|g|?*vnvb1~0{AGPlg6zf&EPkuna?H3i>iIx#vXsj?G|VYFn^VFbI%X&a%3}o8xpMj<`OKo-_lWiC>bc@MAmwi_M&9;@yEfPwH`Nqf)y366&3v2R&qC4-_WE3qjhxeGFD!84IsKTeC%}cYi`#D5bov5<#d*#<k{X*Epbt`TAxaT1qQ1+a6A`=F3Tu5up4D}Z`oqAlPGSA1Y~F!1_(+hFJOd);@IH_eZ7Jbn*=1=#AJe1+c}R@u|G=+I1~i~`7`ygwz@_Ek5OM3M2LvpYjHc>q?^PgPE@RZbp7+tu&9~<nrK;7FWFAO>3YArC6Y4MnqN89lI>b$RZ2y5U?SI;&DJ(Ki9|E0=}9lY8F_u94nw1A51XCgeeM{y+{O==pCjr>r-`5CHg6(_lTlOp)U`7iOWpADZTkC?dtM*@Tw5xdT!NZvMqJU%scG>PaGc}l-PtSoM;~L3)|;hVe#_k3rpxbfv=HuPZSFNvrX<y8eII1%;XLLYQI4<CyLbH8Uh}uIC%0UeQS>&RhXyIrCF>fgf=z!IG!#eK^HbWk$VM{b*3W12S#``Fil81$p?R;jyLrp0O%0oNSB_t&rmUOo)Uj=t$^cRDMCHX~&la%UX<)^WA1xz*05!aE<CwiosFI$v-P};*)=|Dudp_z|YD4EgySk(svzxv(-R|a;jQx_qf{8)mgF5Os4-3LVPzZFO4h|p&>!1e)0U-g1ifRXlD5-&qDs8G&x_(ZX%IckxI2EzyCO0ZQk|+i~?Nd~;W~LQ?q^|CyKS{cg)1_2WUgzi;Ke$n^EKzQ9lEZlKu{XZ}K^f(PVVaj@b!O?9O3Jh&l8{xQTa}+x+VLn_WcI9Ujtz>>W>2!@c+9ndpou|)rhzwzXs{f*Rt*c(c;nEr8m^{M!N6d#5UHS`ff`NIG#MxYdSIdef;uF~`t)p?LJz1<IUh3OBtH!Y1!^?ZfHW3R9tnr?G#GI#PsUjf#=>GPZ7852^87fRAO{y94owJg@Zr!QY~)o5m=_>MePk}_u*ZbAK?o7LG>N_I*7mM8r{2_3n;EwzJ$pO9xzaf^zu(NcrF#2<bXurm@6MXN$8r@|Y&fQkliFId^1)2>B`&GnWm8V(#}!u}XU^4j?$|=8mgwBl=3aVL)yLjfr>@^sZ_WNCgaq<YNn_lFcy43a&DK@F%*jlLtJS4nROip8b+5eaF<ktZ?RP$Qo462Y!T}NaR4#3`V+N5?+}DSdE74NWDIXV}<@;4$U2@DU!5KrYo1gvJ+GP(IcJCYL%6!3kROYPX(d2Sx`SU(e65WR(=q_8@Bz<+KZe3N|8^)P$rk{{>?6FLS?VD%fKHEL3Jz+Id2j^jZB(9SfO-v^?Mt0}{EfY3Y(H2V8Wq)Sx+a*+K*B{Q=L;;aYl25LERkcp{dUvbU)aK^yC?#f2{#A`663M0C>RYdqXeCWeMU=a$de#2&N-lDBZ!1}fyLF>~Qgi8F^3t!n)5esOYQ=pIU63TMBPYF%#dTK0kdcv*u`Fmv6^caS!2^j0kLH3@&|OLJ)4&H25XW&Y9*GAHN<6R_fB<@gjNpkC>8VtpRjJ^JU@FVGBxsnZDiauy#ucbiSqv473bZ;R6fi+za3FoQYju}R**BpG3IZaUXdB6>lsyOpLI7vg9C`ZlRK}67CuGr(>X{FpyL0iR<M24=0`h<`OpphykIH>6`e^0d+WG4iw~Qf+D%(wtoc=~S<x-C=|7E{c8ALzkKu~Q}=1>}*Q7F%HeQn}}+t~vj#!+<YRZ}5LYG%%omN<K@5Y8HcI>r<(Dku;HhsKBFDYH>+m6B4OV)uM@^^F+6DTzlex$0IwNnT0P_bV%Z)El)*-8Ozu5q|`mU8rO=?R+*ukt73Q02mGsj|2jVK%fX}j&XhjVoB8qP(_qTArcp2F^Ggf$|wUIa6krTW`+R(<m%Z$i+PASk$`l_7fC>FVU>$QSRQnaPB6FUH8lpe8#YULh($I92PU<OONycFU@zkS;iS}D2ib|Sy@tR<8lzT_lIDhI#TX~mWZxp#>p7n+c}Rs%HOy|-O&_r{90>DMal<R{j5=%^kL{iu(peM+;)1w#TvvVg4bCZdbxhLoygRiQ3ei#_57irCi<7~JHNnx_a{a+S&>;gA0~D|~M&-l|cWeh<CHH`j=(-9kL3fH_gXUGz$B+*LsDa7a$Wp|T<oPgJQj^q9Zas737rinQG;mCGlh;7shuwb7J&)4X#sVIo-8;b}C$G+8OAZGS-l2exL<-Ff0Xv=TZxL)gr%m>egL4eMv_O*0=H=jWJJpeho!x{^&uVxVH3%NF_yV64FK7>ZG)*nmJ){2?z6mWzj43)e;|k5hB^i^o<6I&tX0e(NhZRXJYdNOhO#?#7^_lZX`=O1@?IIiG+l2R4cQe3g45dtI|70+ZjePc7`3S{@2rSBJCUA-7dA<qoo;7lLalbkqTn(=t3)wpt`)QbXrcA6r2}c&pHZ9g-OojPIgOBAjiE9+2&y2n}-LNmrXIk!eQWD69oq3j6jp*UJ7#u{WA!X3>bZO;?`5ux7_b)p3T89)gv?1A^LlQW3)*-o(z+cr!fgL)hL-qh^h%_R`@t>MJ!hLTUq*=WgJ5fcUthT(>Qe(BQUBW+*;veK>4-!Pk*qRj{e*ujSfNC0c2xF&z5L)nJTDj1-*XKNHOKT{KR?OvtrAQ152fLGpXjz5(y~!CvUlbuR6}E^#u?*2!GsPO8#-7^e@Wk_02u#g{7iy$8!xu3c{nk6uPHjd6H#|bioNvfNJ~n^a_)d?pCq<*OT8Fg7<Ye$0zfMCmjcRSoE%RqxmX2Dh3*Z!6$b=~wv@v~51+jrv5GF_%DA+hFHgwV|qrNzvxw_lhEl+-!>T1)^B+(J8xix>plzuE7kPJF>77v)kd;v(-r%w|@#8p}vNx)YMOle!fWE4aQU8?358gKXiJOX_4)4Yt7{Ox4flF2L+<G68#y-;nS=r9Tx%6OrgXo!g^g)~0iZ=!$!#oK)p`_t7;%A28hPzv4qty0pau{MkdR?8CCWSYq?1VR>Co|_&X>OLh59SIK=(5Zj)5Y9CodT*+#<z0^9U)j$o$79%Ms)ZT25`hN66~y>U+C%x;Kci;89Gb!k-XzHOJQgp$$K}o)Jr(8|_|xPa5*B9+3DQ8EOI>oJMFW(B4A<7e*KzMNl}jM3`=}^KgLR)KG~k0O-GG+BT$Q1T^bA#UIUxI16*lJpap?AOlj`F!XM#`QR4<;zuX3Lwpw<W%=eZ<OP}b>gXkf#8owt&7iKI<67=DRk8W?&3m|#MT=w(n2GQA=p_Oe42JGz_sD?m&=3Ai4Wn2K*EWK@Ygi$6TY(I9h?b!wyj|6!`R;gPWxmS%Nz-;Mj0LwzY{*3E&!hgX&~y%-HB&VotKJKHVZSn%~$Mhp-PDQUVX8*GDbhONNmCX4{fgBiTiIWeQGhjHo{xjW&2<&n4rQOiQk%V{ri1&}fgmn9B-G3T!GIHwJ{&sH22bjd8@&#|ueUchZY#|9`JlF&ao7<BR#(NY3}&Z9|>=q^hi8CG3T>NbH<^%nGv13-mo(fC#8>t2aKzG!DdGfE@7--;y<K?+ueVJK}zh(c6#5)iLTf$?OkvKmv$htjB|2pOE#n&lCvQV@I(z#6k-cRcG7Gb;YJ<WUL3=by0~m`<FoQcxMUNmQd;gwRQT_Iob<w*Ee;xYWG<@}5hvN^(hZDo0ZL#tAsnN0UoFpU|9`RSy^IH*|`&uw^Vy5L?b7oR!Pi%a})WBf8Rq<02Xn4s$ArCBb@ZPcJRx1Iwc!H8lYg@_+wbuA{MmCbGG+P%*&fh6kBJ<ZVJ<oP(MX%YF-9NAn)AFMN1ybm#^=T?ni&#EqqmF)WxxGD(FOj(1b|0bx~1+r~l(nr)vLaTt!Ci4b?m?h#2Fwv~+V7yi`QB1J3~S}K#2tyLa5p<UL{0PWMo?xFYD&SC^Px~xt*5Uiiyi_5vSwKQaethL!j&l@4IPR5rG6=7NR=CL8QE&A4p|6_bQpzg_F%sc~cYDl)x=2c_o=a+1+0dC~~&Q4olh(zct_O^bMC?%y>H<y2lVOG(f0<Q^h{RKN4JH&;SqEp;7qZo?~n<L(>>y~v4!;Wh8#p}}!a5l#B>1lJ&i$mEvC9s_YLoDH>mL$KlI{m|cB|`jA)FC&73*#|m56e(c-WhIv-A_d*JECU9=#Nl4@2giOF7rABbf&pzltd^|T9zLm;xeCM5H?Iv5mYwArKS^d;7Z;Bl{Vr;<|PY!@u~n<g<<>y=bfWQC@|jU8=ob{OgNXMo;0g>Tu${`nwO$3^g5{vYaV=Z9G?my8JCIJ9GW|Z2<a7OcxwdF@QAWO0LJk*0jOd-s|OgaC)OpminKZF>5NN&T$8H_$kxhMK;S}wN=F1WBsRvAc-Ja{m8m@$_sJ&VU}{0K#KcXCBPfbJ7B68by&xMW+8$Q~)X7)5G$w%Qd?)Pagz3}|FGJEf+5Jt36TZ;Wy1k<vm#V@L#fUu7x~fo>3ghRBWVcz_Y$={Nv486-nO!c6Fs_o2-LP*Ja`Re6r&7ZTB(TUHg(8Abd<Cvdi%S~$Q_*@hR<J4%OqK8-=HS)d$EM-Ah*#GDtE$|F<Sbw@&wu)6gaw;;Rm+^Xs1cCMD@EEhDpp2sQ-}mnpe1Ye26GK^XfP{x=rM>A8G9$ihP`SC?O{RUSq%imkZ%SV!`rU_B*~R5;KIQ&&kw>v`J|bL=8m#1;`3HM%&u|d%1r|9%M1V&4hSw-uw|R!9rW5oWd<Sdb8~}PZGxpdD(%q*UR6b*DECP?(UJ61Rowxm=W&CFq!1wli7zoTq!-oS%xH>84UYU*7n}m>Gf37}qs0tR<C@l>J1SJcahk6BfyhorGB*Z%XtZ0xvE1b`DtW9)rP_{0)aq{KwB7>N5e{CE^8v@Z;}}g(%xjI9&%W^xEtIN1fb$Fe*IGv2ok@>|kp|W$@u>z&HqME!)1eH3$XmaX0{T0OX-zdwWH`@S9u|TEOvsenFW!Z)0^Z>cwnUFfDn<b`>w=L~qu$3^@x3A3EFRMHQZ{E>!J*DSIR9b7o!;eo8P?$E=xF8g{$S%10@je;H9UrGJu@OTnO=0-^Cn<2+UbMphV(5ax?j~*YzoP^{<>l=r4-Ub_)(#%M0r*1oY8%VRI32DN_5G>x4(z@Zu<h-ZtZ?FFUUjsi%r?~qXwq1SVrgyNm(idt5gA3f;734!(-dw&<Q;pe{oDg{Jq0c-eet&R7AhK$=z5XGa$`S^sr<=`6j(IX2BV{%?qgz1us;)jS-~%M~r7bdBACOfKfd@)NfC)dVBfF*HA(>NnRt5C1Y5SZVVKYTXuz}10V9MOeb*;<Wvg>aGDU8FQo^030d-Sup0(kNUii;#hGYEN*C&G{8rClrk59@&9uy{solq?-dCY!Sapg?G#$}_z)CVc4zMRhHA4^5Ds9#}M+jX+2@K0(@)ds4b<PImP&(-0^>hvlDKF?bX|X+m+{k3=&rT{g`-Gi^v{gv^zgOJch#M(d+&KAwc&Rt@Oe=HRvPZoMiJ8-Ijk3)}CcAR$zInN6j_#Jm)PE<{TSI(dDslSZEvA9Z41isN!D(Bmk=0<`5=Lr#d<puU7A7-fmSU<bTUe*F8YwD%L>Stf1QI9^^BIsQ5Jf2!!3o47&;+6is%g&AKV@3h0Fy>C3v6)e#`I`u3EXL&Ld`>zgIgI3X5YnvSZkp!wpbv-F`?opxH*XdoLtPR&P2g9FIzQc<J-ma$<i|O4=&veQR@R;iQwp4Cv7fc18Ia@Mz80AUl3v%$1^m;Mf+fv`-h0U<v!gwc>$=1w-hb5O0<2IMqgQJpj{&7|G74h_K}L<YAa^(<7gj=FJNuT&fP%q`-~o`QdGgZh4%Qw09IOS-;vK0GPqhqvkMkO6#*iGf3+rK25d{wjR0X|fy}T7Nhd|b-bS9ER{%T~`xYt<7tCug4or`n1-jujOLe@_KV~99(sx>4#UPA)(}F1T?zg(vKKUj<x!1T~>5_od_z>MD#~ZYw6VD^)WWHn1j4z<95aQnq5QkM^-?D(UMRXcQD9UBZS$+U0kO)#-O5Xa0#7=suyW4!30z+U5C~Sq=gWrae0|{R<#oDmn-xRw>q5&)ebjJ1S6(p^km40xc{&K26nCSbC`nd8{)Zt{UCn)NGQT>!>p9<u+A@XnK{4BJ68m*5A$**Pr$w>g=qNtN?D;z_2v<;P^c2=1wW<)JT<ED4oMj`xND>MD!iSaI8f!>#kojU_cxz{d5y5&s6eoz-rl)-&jF{Z>QV3rXRC7ks5U?2q-=lgi!6sOJ`RI3gPb&w5y`+rca+ylF%PPQv$EJ?^giMX8a<VYs{bw)*{@6ZXUBD^=?Vb)0@`L3=ooB`U~C`072R5-K@X%aA|?YD71?*9px8!@$PeNM%4Np8)f)oq@|a1dj)=5GZis8!!zZ2!ka4S7TYYn|cJ2DMZTw@JD+S`ub~sRq7dLsD&8J|6N)UpYG-oH4xG)~OAZ+vWdF&ATVcX{;p*0AVcc(H7M}Fez7Ti8fVv|1EQ1@pTso`nJC#J*3eakeR*s&t2p(U5(x8X_#<TbD&AUB%SIk(xhgi)q*fNKGZ<%ik~$S`75@F99>zPA^stO>2btD)R4OfKlbKuRCw^ySuFaqz#P{QP7Zc*&M@x4FktOb#y}3Hna-h|7Dx*NDdZ@saJxS9D~||Wyt{at%}Eg``M&{&f}qNtHRVN`*~Sa5hbIE7c^N7UX&$K>F?GfI{}S_mJQPr^;~ANO13NR13dqu;UJxJ0H$VWYN3#KenJrfcc6X8Ow2Dg1rRH5IE0!2J!7$g$F#}r4ygytD-fxboyU@NGLxz1IF9N6E&h>Uu7&WVsG;@uVledvvd}LkL)UhcgYBCiF#8j`RibZ(<adNZ82eSm(L;M4>4-;bzv*LO6PDr-X&*P*Kq>GzzF7Obhb7i81#rhg+za}x%NJs!|V7o19N%kjdtJH)N9a>@s94!#Flhf>_KB&`7+%s~DDiGWV*BCKH>@D$=0((<iERw-|Xdcig0`0nL38$5)5n<&GgTKMjj3B3CMY2CNhiDqplP*GT-BM$v+SU-{)D;Lk77_m<9x~R(bNY;Ql{^j|@8`z5nH{SXPhp^c`$TwU>(Ok}x_+J67hh&7M!gt!93I4#k01M3Vu0`HY*H9FgOqRGDXkT5Ap>8ZqLijS+`l}HIq-n_5Z?;v=Pwco$nF{9Cpift3Eu|?F<IryaNT{WG`87i$H;t{#>iLhgpqG2la2}%Z#U;)nODG+{P*zuz>pL9%g7_NyP$llXcHV!r}$Z_<d0{gB#U1+<L0lN4PLa-+)CvW460F^XIl5C)iiD(d5&9mbuk$>oGhiY-DMqr>`i#98SDZ&$2KNd!o=#@3Nx0|2RmH_??Ov6WoqzbgDT1KA*&I7BXD-b-k~~=EAtn_@0X=nUJJ7C+|VDZtp!huQ;+PvLw4+Oes?|1{oN~3qNU9)?>zI!oR{Z2(XXPu@KjH9H!FXD(53U`XkD!@yk$;<%&HvApSQ57$lGps3D|iyPuD*R2lxkCK!gTlI)f*buFmho0A|drD#^u?&qGK9ZnP#-2^)cmAbi1W<=sRNF$F+zEiObxURKIp5eOm$B1U;LfF8_0Q$nD6Jj%F|iyR&fS_*DCy^&WuU?f?8+K#KI6{e(PecRxj_esxUfgV?M?5;V*U<VWu&K>rE<pkY!Id#?<Zc~Ym8T^^<>3)PQmF48;*)PochBcH}0fD3PjbtKb|JgKstA1t`nT1{vDA2;eoOp%%7m7PKc3-xEN)w#xiK%WAc{Qi2LAXs<WB`&0D_hO{n~SPLdkxP*UCj}KQ%?oS2!`2iYXdY#?WmO97*Ba(D>a4;ZzTU0^~D^$q7bv}Hk_M*xE^gOcXF7yhs4qO+MU61SS+>WW!N-Wvd)X56pI28&niVFhcNHKoyIU-Mggd{Gn2%%GF|6L6NvzFrBM}^v$Y29{o2Go4YGiWEb+iijhxJVAVgnhe$UOYWYhJSYZzbv+{NX3Tw{{7mNTn%WSfTxfG<bKV39PS2L{FW3{Pm<Sm4%yArGJ>ZLYw65T#}AL1fceMRo=S_?L|F#TC5*AKkR7;-P%<e^H=iR!!u9O=TAGn)tgFG3eT7t<<8%#mo*?t}33uV`U(=7D96<z;cJHP3X`g-H3#2Jse0gS5@LGKXmZr=2;R~1CHt>nw{-Zl)>_&a7zz_9jxGSdhgHMkEJ8JhI6935q#Kb;0l?*u^=DO*bM|9rx4A^=us2g;$x|ao7tSNk#lB>Q1AkG7T<Z>|Gp*a_~k~$AZF!ArWB`h{o0c*=tgm0em19y&l;ILiLgOIwND3{jfJsl)cKHiHeSF|aT9+szUZg$S1mn#&VnS^X@RC&f{mzC2V{x1sw_-<G#u65Bkej$^abKHidK-LicUzk948`C;~3n|EdGmJd~BNH59f_D4rP(Bfpb6+z55op+s+zfQ0bs*fC><n&MgGJ*u!#WS0e7iuyUexTuMBsDk@@S3sC9wJ|dmUhl9LR?o~hXh_aigSj5W3+p1rTS4pP`;rfb@tg3<x=xP`u6hhFQY^u<w(gOwEocG=`{Xn|zzr&<813p@V<a)r3aBXtvD3FcyvohV2Z82D~v%2IN=^_?<GTHgXk4!saW(EAD?G@TXafjr6d!#rT4|(b~zq9<meG_gd=_}*de=eSvJs{Ck4tie1kYPtNf9h4ikT|W5V;0gl9)~s_<lM1M4eY>dRbgsDEnFGE3q~GGv5i1I@7-7#!XD(d!$HjLFZ`m5aiy#xH*xIY_>|1Rm2P$#2N}qu)g|+$BNM(DlYxc~9e@L0WjC&x{4V(uq3k05UVv#7aaME%OlN_o;pcEBl4`+*L^`5Db=;J|RiPNES3%F#GQ}<udl~P$nEjeCl-C0FL#K)tI|jhTi7PVz<FCE4x*9I*aKXPH#sBJ2EbU>Vd7F7z8-aE+j_bsu$;pVidF1kk;oc;BoHm4un?dRBO9V=t$X1FU{Vv<8t~9|6E_NunpCuEOkOdf+Apn1mR&EVlphVNqzK`%q1z4R$I&N*HYt#xpStM9#Q6r|bB)HNnJnCwV$o%4PMRq?>*Hy<gtR`9}%xGzCuw$J0O-V%!SAe(Nn73fBip}Yt*$qi$I;_oCmvrM!pz%!~s)v>|@jrgp%^k0&7%#ftBbZ%5wntxN?0D7DUh;e{#1^wht@T4GPW61C%+g#t>lEm%DKUU%iH2<jnF2YO_6j(C_i@e4m|?%b4T8r7M*o7A0VWiL?8W_2LXcqp`}QXfA=n=dIWaUiV*Pj3I-668%35`G?=mNejANa;t#8>20Ymip4y$M6*#k}JYhDj+{o)l6oN*64xLYoGK!k^;@&Qn3NBwaZ3P(lmc04F4{u&z^oC-=w8g>_H(aJc4xed<Vt7+HMU~Ss2lo0}P$e7B(^Z$XS2s$|QR*ANH{(Ol<R|zS%k;trnZ=wwy$Q0~T1j1Wmv^%=UXzN$jH3VzG64Ij2DBtlYaKU*(@@QaxPPhGU6(02D&YCSAYTS|6-zLbcApx$q4grK?_d&3x8$8l$pEtUrEM+s(j;!6LDh?_`vjq`2uG>ezH|+?^AHmIkI8{9%Xy-#L+CP4^&OTzyk3|=rCIZ8{_p}L=)Tedap~&Da9{NKBV<i?}hBq3PyKi|N<BR-;8f^7xPAQ*$O^%}jpb>4K>1>U!L3@JM@3t5v5yDff1O0xM)E31IG*BwqxSw}IFJ*T7WEV)4u5(pHr8bIwJ|d_4%DQ6AtCsL$!qs00xR~?{w2)eH{%9SnPFr+$9@pQu+fN&<XTD3I0$CniZ^@691iu1V{=nyo6ir0Qn0_j58(<Y3@gewWo-Dnaij;?$)1v`ziX=BGJ1JKnSF#p8@Oa=>+jR<YUxe}bbM15suCqGO!<MCpTK+aH23ailBA=PsLsFW+j%X~Lig|&_w5mo-B`MKD5}EqAAT{jmWW%N-Z#S;kE3`S{&7S*9)|8mn(0ePD8^ag+1Wx$l2Ye;+Y6fmD{A8cl@V~FlMB|+!O0n9HgNiLDI*6_*gw~r+Mo!E6IF&Mj0BD3fk#d3zI&HBgG_k8S(8yDrEOWw&v;`lN6UItp+6hgOIvrqrJqcF?mzy0V=aWon7uZj(hm*G{ti?d9=a4^=9F&iUCec~j(>1>VnR0hsuGh7QYBLl{6I+%LAOxFUX+deb+TCjkx-nb%Pkj#Y@8Xjjf%bO6N-5Uzy@~iKdoI4SvvSG)(ny1aE6%~$yNIT>YYhaTE;?D54op8=LQdvYJ+;A;KLnCePbj62aVY{6@J-UIK!X#btK-tkBU5?BL*@m#n3Q8;Q?8C4?dHEF@=@-n)*WpT4e$GeUJi`SCdv!-Foz|^5LH;eh%&E40CseAsR98g;MT_29JyphrW{=W=vLr`wwJcJ6R=(f06i?Y?U;98ymgeP-yFg9qEz~;{y#(9z+Z*%Ml@ous;1U=t%U!|)MEn|dkB-@cwHIl+_KS9;eu`nmu8=I%0Z0u{|~y;Gq|X~tPRo*l>q!0_8leIIop-=6pVgNJFoShXj?rt%piC7^q>qDyss@Cwix1WJ%kG8lcymPA}bbegiy-#(=%YU%qz7S1P~&PO<qk3cd0eNXaBj({Dl4Dx+f|bc1Zwyl%o+L3fm91*yH|mf#BJ-<$%$mN8_U5oT_>~szXj%iZvSBy&EOebG#vte4OfX&gvZB)(HB?dv0slCh?q}$dN7=FJlFX`joacNp<DaQ|^puH{+`645AP=7hr6JQdqtO&_?!Z1aOPK7);G2u13Qn4j+`H@bxA(yvj1M=?3HE0ARKf@Jj-gMCX`CoTCe+9<B2++2B0W%Xh*(ja`jzzokb1;?XPX3NA06_zU`l4DgxsWKkHOil35hfj#s@*G<3$+)|@rXE6PGFWwwYFET+8OV$Jv6d@BRFpXnc#F_*Ji3~3G!1Sx<GDI(aa)t1G)C{IK`cVoQC!`2Yw@3X!=8-A5`86;>q8wW6>)(xClA2`OXdvnQiYBaa+6!_z+x2xf_~o(k08D-ZvJi*~TOg|f8ObxojHihp9$Rj4UxF?3keDOODr#E0B9R39eET)(ktOI(@kCLbKG+Q9GrVrKTn$Nyy6g<;#K|dOXp!#21cq)*a&Z({cBRA#$!(v8h2=L}^a6M!|3cGJNHjpjbQ?Ui!IWq74(%L;fyzX{pBrKq6Hctn!Ziv@;e|4Vg|Y@jp8|y@L{W3^RyC9ip+aibFHOBs=o5QC-)#^o)4yn~fw$rbqUMA5{eMy1^(fZ{sE|Gmowmthxbc6ojm9RjJcC$@Nxkix;?9!p;9h`#JTO_XF*Yd02N15HMjoNs7GY<-rP0JWlV1`3ex}&4&Jv}_Sb#ybp868!)Cn6zH_x6@LSm_G!g9uqAm@}gXp)WKv9p31t|a<<oKu-~aW?`iw#THh2DKsd+=L-U$1jgIt(s+h6TXs@L=pk5{H(FQ&7OBmO{A@$qMMA^PW_y7Otu|Hm9?YZZC_yyGknS4tV;cry%EnV+5~BfCN(9Td%bn`wyH|=XA}x#<)uq=V@qf$0T+{dns5=TOb@z<pa&X!k(5MNSt(?bbckyTO*!}TbJ#%|Uz|&11e<i=PmW}Q3*VH8xRM<pJS{~|1VY7FL_+{$)>`wnXCWl2GD%=+m~C1B6$A?U^Nc(7>;%~)|NB*+E99-|_VvyXj9+EEE7}A}fEA=69tG`VxSSiED|=Y{AkR$h{!;w4;|72#WSGNKsFwI7!2Fhx7sSXw1O`2%Oz}^5?(ngPg#ksRMPvA*g>;<r!3Ax!9`}s=l>7>d9IQiTNmE(gw1j&F)M^hE)Q34a8Ph<y=xY57bnk?XrOk^yKxDF4>LsKaa2WD!`j)x*Zy{i;2E&HZ3(1ZHRc!P_D$Wcm*3;8TpKh~)B9)-L0QdhG$PCBwDn+oGB3F%Mm3&N(iSkl=x#(UfHjOLD5tks<(5QifcMhaIfrrS!tDp>Ss0t(9O>*!@2^$_l&hZgf#2a>XlCOqi^{<c8&xv28eeyZe37#hYBkqo8aH+!dcql;t<PKI2Df3g0(ya$74y~$Ld?s3Dy3a=}0<>kH&QKs4@vZ|FPaY1iQG7G`h-rePVED2%2n;}UZs6ptJn0nQGVu28cYYPotxVteW2yF=A(1$tu?>*Q35cLX*^opTV9W@+>4O=8e-T_L<K7xd8+erY;p;AH>YunpDBKoYRoC$qQDs$_(S8m4li-&KtcqSxD)PnYe_rTVxf5MP+orKvfI%1r8#<cQ^J~SXL)(MNgziuB!=H!sAb<|&>me_kv?u^z&MAdCJ>5di;9cm$Pv+FG@HkirZ|_g`%X)>3VrFz<7h|Um5hA;aJ#{XX1`N3j37yg_5m3dKGG{}VgX7N&AUB&*aQ}mEi28`q5CCna-`l^F$BTv04v>Y71cB#P&}xh#-8>EFF;`w<lIdDbn_5MOo1ppbgnxggC%_xEIId!5a+7L;DCbiihNU}lBizF3O)kII0($U&b)S#c=6y%GP4td#Rqek0CAoct%C8ccW?^Ok3*DD`jcMPz36>V?1O@h4_~O23SNarXdRU1`lr6aLpG%=|B}3}|X&=}QXcYUgiox5api$A{+h~EFX9t(dUOD?^IM8hol}~;rMAY>Rcz-8EO>r#_lA2yW4T&oeRY2bqKe*Mkc1_0okF~77-R&o@EdU%@8^-8w7}5ahIM+DoU%`d$%KXdZgf*o_GBeESUW)vRBc=*_Cywp}Esgg7mkSHwK06V0zS(!-Ptl53cGl-ZoQ(KGN<T`ZpW5d+dC3u-m4?UeW3h^MX{X?;5KksE0v6rErl)U{sN8^emNwa;m1XJOdSrF_x+_>8S?I-Rd!!Pqw2-W%O%ei79t@c#7ZaDN=h)#>zM!73TK}wVEOjWR%jrn(kb3&x(U@}~H$>vJ<ezElbKWq4<oFGRxv_V2_00)mF)cB(hJVq{(aD!!-s*kLzP^hT3-p#9OO#%<JiTSq7idKuI?F2?%WmU;Eb}pWqzY&*B*cAld{f(Fu7lgJfh)Y8EhIe)4z9kIGlVIUJ8q^fG-GbSuX#$Let~sb@ZfBiIOAp7w#N&>rY!ZDYdiy;;v3k^i?w6Bq@yEeDl$-VSy?<mu_&d5+>tvDnxP*XN7Y3>kcq7L6oOvGi0G<P!-7vsw;K^%rF2B}^xV_+Jfts6<8IM7|EhCT4%!oDSu}21JCqiPvZF}*>OAHnd?|}lq;<yA6HZ<^G#J0^K>Rg~p?ubqSeJPymukC|TO{@0_E=j*OezQO(#Mq)y3&X}h{T&IYKkI06uEj~ZDxo^N0IRNi2tcO&Jfn?CI}gAbuX8h_|FO}a3>Qc88=w;Ee?9#7NfaA4C=VN!EeTOJxGX`yaqzMG5jcKsu{yB=e=Nq08Nm9s|17)<7dQl)Rs>&GHaTfgn0crSoKeYB;95)q#cORGZYt8&LLH~Gn!$WQUT*XvzzIBvx0>YwtHpjAA_yVOHJ4if=i~|!^Jw$;6!@@#SNjd$Z>#WG!MNQM{Is=p#PN5*lAjKLQ0b+m5p+zZq!QQXw<4sv%!>>y?7BHKwDTZ64l7-QaU_#0|<7pJMl^a<QQD^1x0wQ15ZK5g5<53!PN2MX1b`q_I0|VXPa@n?EBY?F@Tdz0(;;5u@9hkeV*U|pmw+2>4XL3JBe;)7-;T0P+mcIH+=sSG?^q+6QOcc!1OkU5X;R~Mb2FoAYrL-^WhQ#*Y@p)f%?ofw%fHe+;(<M)Ng5XQi}+ti7{7G)Nop%Eoh<5lQRWrllv2NkP%s{+<6OjX~x05O|24e$deL6nzFlXxXwY61Fgn#`WZz8wLm>V?eUyr|Ko^28yathf2u@0*0Z002$3f_V7zOe1IZ-QXmiyBr_xLZxKZu%plfASH#+DGHc2h7yM7SePG*xP@;3)r=H6X`2|nB#h+$f?yfF8i&Oo>KhzyPwyTc#fRo%H>_G|OMXi(X%7~0x|$B<rC7|n291wjCSCnEHa1YqC%fw(kZj<9!V)2TU_+Ib0ZAuXXIEeWiMLo`d27!0_~{`T2f%28YnM1bt^D6yw1snSna{bW!2jjiW<QB0qUVL6{!%&*DS-)D46jArb{`_F-gJpS=8X21B}&<$c{t=EXNfAG+>&3DEE!7|MjBK1Mg+eyN~nFEX7U7}hi1!Lm%aToFx7OS}dm#l$Y3S+XW@`e>fPapGBw&1D~Jk_$B_9(^LCB;EP9L>0Y20zlxMq*IJ6g>?XmGo+L5i>Z9Mec1KJfIt;Q?%akNxmZjo}}IXe>&P=$ZteBs0ZaY$^ekiC#uMPghCzz9p8#^I|n)w<uk+bgsAbAyMK;>lm#RI#Y>MB=Oh6+5D{ywV54nvgu$THnt>eVozI_sc{mG^HKHvF&tP(hi-05+=b9+z)WV(SdK<uCkDG_VgWx4KfO{v4&qGz;7zdd`<^Dh`@T}VmTXt2ozaJOwH3C#|f>`HB0sb-Q3X`~YBV`@$5I#)joFgiDxsL3`5Dap{G7u54h?i(p-E1NTdYmXDOOw3%6Ie%8m7je+zZ^yM<T|<s-wHqGTSxCv`20usz9+*R4#*xH26d$qQP3RTU53n(amk{k68YLFm9`{SqZafeA0|fCJP#d8($FX++@q2^b-v|)aUltfjz7^5c0DkC$@Xu7Gx%+MAG%S06$k8*d$lnZ%IGcWNK-$qu9Se@camvu(Zyzw+}jg@61CU3LPg`{e#6wfY&G4ne9@IfYof$wi~lnR$bM-nxCh7s!7Fj9hKLpsF@zp)Uam)pywZN?riNrjwb?I08Gl_{-{3BdG|pNsMRM^3E&pM*cX`BKup#*3=(>Hypnog4lb()XR5@jV$l|)-l%N_3Q~d(2|C06K-!iUQhwm9@c&Pbp1-x)7x=($Te4qE8@${`x9w6%dhrwJ%(e`1FC`pTE70x3)02QQ4kSnzi^u|fj0a^PT?Jl>3lc?t3{UPuTXr};VN4}h7P}lU4je7>ctUuasU5{#xyhAV<$+$Z9p|ThyfDtI8_`XI{)09|4gfzG>P`dQc14*)0>ZcYky*3x*<lK0mi+ZTNc4W<w_~10!l(@zEK?Abl*2>41DUT@Fn{?d0|5?kiZ2J@_CMw>MLGuCdG>?XZHqxxJ3SyjQJbhkJiX+F*Y;*`<Gd3&-#UA(|uA`kGzpj}xlvZ?NOYGc#v8ZtaRvQLlv#LM4riO4tEv^(4#U@-9@(EDBr71tYp`Z{L2~Ik|sR+C|fm%Mrtps*N^+AjCS=P7f&@n!pM1C}Kci_NR;m?V_lXtP9UN0o9szEJQE~E(pgcjYzb>}Ej#RLvP=U~b=GhZC9Hfi{bM-6~S!Y?GL0}%_rCv*~b)Z5IhX(=0agdl*GJh$cdfxymp#G%RBk@W%}&d8Gsv9;8UWTZiw^43wvuod!pVUVEopq<?TwSj$i6ha&YB3H2Ytcr9e%hAJN^{vx-@H=)xdygu2h9*l)M2upohjCnGP=a_wQJjj}E{*DbvYA+8EfB+fvai*kcZp5*OazAKl4UHJ7s$G}=ULSgoFb562L-lr5U`IazEAcKwox@b0>?kZhst8y=y7a#tVLoa!*C#5b9O|1J|9~BJ^@<8bZzD`L@s<Yb!=6uLn`QPLWu11EeUL1h{%~Ky?BYFLh^Am@N^WHlN3|;-Uq!sp2I#bsAt{lF8+Uf%bad{Tz6GDBw)p1^f>Dk^dZD?6dI#e1-HIsV3o6}DA-_<jhD+zFIyI!xD8pX3;$V%dQIvkqlb`?x)PKWk}`B?fz5>(zz0gy1y`CT5WHKd(LX?8j0<aV0Z`2NtI2X;!JKCUfc_LbEJlcwd)Fdpf^4Y<0fQBoA%3UU9pzVA4(IdVG|=|cHrN!IDH<~i7_h#Xt~{=N?+01h{Ks>y4!kAJk}607;L}`Fad>3gjn;PxprmA{eT2&@i4imVsxSW62Ahhs<+srm^-=-qr@;BtUz`SAjy$iLn;?a{aH;`tN7+|058VXhUx}mxAOW792DUr2F}a1_G~E@@s%=BSi`dd+P5vrS)ig7n0A`0*APKS>`ODmBv`Gj&N=d^6bqXay<$!cnw2c8H?*7JTl6|v>MYzC{aq?)$hT$;$@ZOUTQgcHU#@n&J!+b<k`+w8Y^nFf%L({dXKzO5=RRM_gemSK25bpChX%R-Jh&T}A`@aO(J&ssvz#C}vi+5^%Cp2D?X4TW2CARtQYRqfPb~BMf2SL}0udoA~mYSUc;8AXpCBqj%Erh`p2{7PvEc?q4CR0XU$QE|XrZba`T*e!jxD`dW`~AyR85+-iU?>s}6zU4#3tj`7I6bT<k)E&1%i^-oP#tBkpAW2G(WGb6bON!6My%*lb?6dvaa>6uQ${VafW;);Y!Gj<>>uY~Fx$fQ_$HDvS{*?`g^yJz&yV@5x7L|_F}I4<W1rh3uiXD15V+k3|Ji?~{ckk<j$S-0Z0pfNGy&i2v24OQMYjsh%$+hRiBz|VS^Pv%>AvPF&{SsQ8iO##tfEy_d4M<v$_(M5`f6RtK~0o<0<9o4MRIee*#UK|V+5Mx^sdzY_ibkqq4iQ4jw6$RlbUHV(MgwF1e~$~7$Hocp-VJvd4b3G9>--J>V*h|`RZP>O^|F7WNrn2iIUDgUto-*9m?iRQd;_5YN2PF$zh5r%|gWNZMN$C*_fkrq-7SOtX5Pr7gfbEsLAVb&*+X-K*|zBX^gT_tQk5ebfg`1yW#hrV#AtC|1q+;!OBqHB^;4u@tnabcsNXydL#whPqRYj*yHUC^^hSvBvo0F)dx^~zKR@NE!>~SlT%0lV_<MQKk|-ogFkBxTA``9R`TE7%PSF{3gx3(J>b@VT*>nMe>wgAM5pt2&k~(SYGVYne3^mk%v4%IwF+)T)ZnrK4vxC-Zvd~D4B|r^fu|D8pZ#DE5>8iwhPLN2TF(p;kUCQp=v2s=EE1AN6wsyHg(ymFhDwY~RY2$D2`FFMN7d*eU->h1R{dO;X>=BC6Hguh%Xb;@2DiebiZXSu5@9)kVGeg?bEi~Dzu?CMJ>k%Nzy!txF`Vr-Wur|>Ns5`Gjf}kiUjwfL`PJNqukuUB6@0(vM>cvg8L(8#AXmll_b`7D&b<)6cK1zp_nYu%ElmIO#k!KGWcW4OvLz<{KO$ZJgqdj7o(m_PQ1+5l+)Re&g60#Dff$lJg$8R=%y&)m1<4tcRQRfQu?d{;w1;w70uQln`)4;~mu{6SN>HTs)3^#rwu^S&*|s=xfq`PwJNG;v#bB-=4(ztbX@mPgJ<CpbnF581xv-yeNhoA->PBHHgZD#PSIJxPEVvHTgpHJ$=lfCnl3Q#pW727sAajRqFE#@WfBwV0Vk<Bg&mMCAXg3lh=dQJc)uTf+ie^7yQ+)!sVtB}=O-z2=;5Hb_Z><0ALV3c;CrNIJQMLky2p8;^`}a(QIZ4QXD_{7+;Nd?4v`FndMUMPIigq2d^gjO()z{zeX-W#k;P_mBOid{$0>#t@14|JhXp8gcX*=0qY@wSWU=4uti=rG1%od5h6CaSZBNHu=0Poc3jZF>_`;1)OZfNCr&78l*P=hoWdNj4PI*TkX{~@djbd?R+{FO1Ed<XQ^!P_G{!v^iIQfP)rC?9mG<!5q43#{A8wK8@XcQ@A|o06j?6#EO2lzUcFmjN6^wp?>{JHQ;{t+|7Es*z96RrTa}ArSZZuFLcq3|sJ#jT{T{2YFf^R=4C@ob8B2+$degU~!sNj-2890Ai;=`LhUjG*#^&b&!!`<e#BnFD>`w6{$g@X=Vz4vMJ?2oeQ1{vVZkwyQ&<(`3BLUc86hh1TLcPwOG<R-B$B$cvW*3#@_qiDhI4>XJKpFQZ5{Y6}x0?DSjA3^3H%p=C(Y2!<T;lc*M8+zs~~5j5A~BMG!*#3d#08wCm_COusZel&ZH-U=@#me>BO0qc9a+{LmHsVRqXRJ|Jq(Aj+%+4rrURbxz|Rah<gf-U)8|OFC-XjfQpmo@LgJ8l4C0y(&dM$dcaMK$QP=+rs<g-;IB!WsOL`e=Ezf<U|cWiHMM#Ffu4St+pBTp5<MAyk-oKdK87jWsG!yddSx4nX(ej$%w6w`5GbLS2z!#9f7*j<6TEI^QJpqH3{w@hvkqntzQ$i{J&+<&whbzA5%M8hcTf6o{lJ#55%ZuFASYG5_Xz%A!aaU6BOp<=^3wQj?I$r%S+u{(=$X20?+as?1gpEU2RS#vlQQTXaZ*l^u(>r7$YN{(Y@o@G<<RmfWE0MFgZY}dj&HrHd&zlTHsL17~Vb7uW|BI%TcOU1Wye-f+Y0vZ`pgPnZ~B;tHHWoe*{KHNIXOxS^nwK6fw2Yh_-<WGBC3T;stq=cmVY*7_tt4QL>1iNs=i4K+i_r;PIM)1`f~8ZL-4R?FnCdDJf{cg0&V{VBGVc?$>+5dN>j2rp`d~DKMtig+zUVqb!Nfa8Aakz5(TY<57{)JDc5m_xCZ#z^?8%U*QhgGe^~_iL5mjYrv6KRF0p3tr&XC0+K4Dl>R`1VOfrEw&%9@c~vlFO0munAxXT4=G%hS?fGSg1<5*K<*SXZ4Nu-p>)_q%T?rW8ll2Gsn4Xmh2R1l>d9(8x{Mnqu2Voa$Ty=4)gc%wIv5nbS2N2w`C7d!-ZWq*}HVxAQ0x>7E5n;A32z+YPoo#jKKoJ`%G7H!L0TzMg1?;q1e4_aw%mrzIC_C7+K$Ugq9=xNJkDd|4hJ5vtv%EEq*s1`2>MD!jEq+eC-Vs+^p37w?@ww5fQ#AIC!}8}Jo3k$uq0b*G0Hn2pn5q1eLqO7sQ%33m;Y}hi2c>`N&+4F**$7R+u1W<%n4JL?qF$y2z#4aFQ`o-4LO$W*-@2Tearg+1hzjRmrTt|cU3HqSBJnC&k`wt+qKPX<r<u%&)tMqlZL&zArtp5)02sMVkaa3FQj7cF)4TvBNWuodWNa|kIf<!?fLmxwuKxYdLQ<6Bs!;?%TIo5vj<DTH4AbNO!kif(I|-wg>&=+E;<L$m3C}{)EDYWN{r&oZC#8Yh?30D^h-S*d-k95t6c2Q*ExGE>GVDEV3z@t1XRVr2Z}2*2L<~Ky8s@7KZ`25e&ngbIR1y3Lo}sD`X89iJ?{pyEK(N0D1tXEYN}WB~%vM?zv0w%NIta_Qgk-=7F8|9r<q$6Yae2CuCp-Fu+?CrX*<RT(k|qW8Wx=3n3t#UJCub6{zYux$mQ`jI-8Z)iQEg3Aj{og>n9S|;XvX?Vd6JnK9G39f$n~V3vzP{^lQm$5|9E|azUmQ2Jv2t3O!<-p+;pFei)C9RHGSIjVAZ#2beM~)L>goEd5JB8A5Kux#y=vos`uNzrivvAScC%WdMHMTC6vu`pRk@zI0{M?zve@pWeaY6Vp~P@+@lky`9)4Tm43&w4Mp!vxRGY-(mHXbNG~9nN^Iod%&6Isxf0eRTQa=j3&$g$nLcm9_EZ5*JEsx9>M)8&(Wr}}_%AC2E|nv@qnU-amt<z_S3*Ymp+M;F%Jv`@fVRSVPi%zNY+8ms_3GGFxUarrff%uf&<Gb++RI`hUN&cQBJ_p%Xg4v+6MB^idUTT)2tE^tx5LJlSr?g)TTD<_ICUgBXEy|gI$Fs5ndRcDiH5gMX<d^iEO>(8mQv5!s$oA&)35l!`{5l9XP+9*qcWJSlIhOQ`9-ACGk;(=OYU(a^{s$7fRzu=$gdq#c=dqQ3z%dqD5wf;-|>=x=oZ2im5Fki>Neo#cKWQ1{~q1&!bs)8!97hwgxfS1KsHb?8e>8jgkHvJW~^SWvDAVZ{dD-y(B!c%zZvT0W!M@*<~Er3QDQCw6eZM_yAlA>5hx0tiLP_RY{5Du31L8yuA{)m&?O0J0NvA1)@pE|3BHTQ-$x-KppNG#(g_1BO|PfObbk)6c|R=5IcETy(CmY^bY!JIZ=zaCqry%w>N-(84-l*<zrP4-KfTG39^ODNTn+RxvF>*qN830klG<%FECjF<ey5U{POvbY8>>$m=GHrEg!TjfdBri+8zMAst9k|zIb}=>IDN8qN&i9{;2WZdDW%Rq7K_E^4bn<_-p$KTb?*68R<yf>Y|EkX@#$5ENKcMnk?b^F<R4aoQUePx(PQ<-^{5TEtiMXCbg>Y_R0%UzbqU=dZsd7k#%ux_I1t@K&w|w?vrFFdwxt;TFNbwl#bJ@zAa<4P9JHkHV3{1!w>+5%H`w}KpOQ3^z}$!A;u63CsF)c~`<IQ^uW2p39HSd#MGA$QPC=Ss?IGKYoqp#vNB-o~NhVZ*3zK4dTnj=*KwCdO+r?lO|1Zn=$abjPg0M=*I~$tvjyI{bEd8fL=uj^|VK?_QFj#$Gi3AB<7MSO`jR#rnqti0fGZE|k&$q07QlyksM&Q7V+E=X<-kslO#Xpsio^X((9!tsvIBaaCQ>r>$XVq?Ymp9Z26q~kU<D8G(K2<5RV>WtEyHUwjcWJJ|^!Sj_6;_xNPtK_piLcNJ#1u%=DBGCOhs5)tU2|yq_y%;t<H!=Y>s|%xSU62A2$gdT@X)p(71EYBdN3?rNs2kbu0x;0-&K&M<nNVLYWb}7HuXe?W95aSB_MsBab9pgyxZLNLuuA^8*;kc2&y<}W?^2h*6P(kd`Bbswd#ZvDHLcxil-$3sQ>2DebZrOS0i*r%gC{+uf%XrK!zvlBj6J=)P47dT<Y-dH&7_h8oHyB!yypi!LP7r;oTDcBgKp;M(se0flYlm)LV8Xtd6Lg-8K@%Cw5^1u*ch%6M})X5s*grJrhI$?3x;%F!)Bbuj2ByjnWd|-jIZ;4WHnab8+d(4_XEk7TiQzAi9Qzco;<w$IVI|4bk)1zClPNIi!!hJj?q)sVw@1h<SHq7x1z?$iG<WGv8AzJ3r}@Wxlp8!sm7^rs#B8K?*J*ufbN=KPveFTzy=6wPvSHLMG4rb3b>d@60JUaBG~#x7fz?&4wi*lt}z3J;wws9a`B`?)m8^t(1Ox%<$lwAqFJcZBkQ8S(Fk((|3z$Cetlg)z|1f2%j>>vD{U%FOZiOz<T>w6sS7K58m{)lg~<}pioO51;a1+Osi8h`$#WFJ^Y)x59)8_)bh5{8%<^{>yDrdjp;ti3~+PQ5s1t9eS0Cx^~l}!&~tx;MI-AwR?tN81lHHG5OfSIB_EAM+ETZy;&^mu>@=R0L2GtQ#&c~>*P}VxbOr)aR`uAuwP-NT!!~($0Oq6+J+0luu|NO&gVxAC*)SmZ*M`gQ^%h*>AT7Q(iWDri2A^r+QDHkjtL>J?f$a?ys&A6g7_~D-t{SftGokP=i2@|Z(zM%ovIuh!GDyO{O6FZx+@LR4@?40pHl=dSo@Je#7)Hnt25x78M;bQGcyMlmQ5ZbV@Vgo3U}j4w-hVFZR|6!nz9_7p)So3n7hG;_kPNoyLf|xPeXBJ)Bm-%CLI>lyQiG0bR<raLA(A;LeQ0}E!l?|*k)<rF3EEo8T77dazT|Br7^+KXfQKpy8KQuPR}8Z~u^FW_Ua3fh5G5Nlx1hE*X_MZW%Z_afLZN*o;=3^eJUpKT?Jhfi@Q$NlDZo=<(@GnHA(YeUIotLch};r!?uLjt)ewS17`fyfSVi+5IFcR3Zz`;j+#ZD@S$UjL&GY&rPcFe@xpJ6SEf$$SLr_<n{4trClD=1Q7*<$>OSAaFxCY<1T*V^%{x-7EOErnp?FFj?#v@|-15NY-A`nF6iJ_IK<w!y}g7X8k2m3m(NA*UkRi(l+w7`&t905|3PO_hB;0Aah!;s)nY*i+?4X&i4{ZJ(|VA+87X6E6Ly3s{a80TE`!9l7;5&1L+tKCJV{nB@>#n7JX2=9MS&2F})d6O(!RH7gcGyRT5zFn!4S5l<F9KQOKZ6lgi`m6|Ax(zNSY>OL}RTB%PUi-t_<#9tdc4{+^*w1z#-uei<9kM1c15E&bBxO{fe#O)UV$KzVf@b0E+q2MPTx!*_3DJubLgd+xg>H^@(}#d-{K{U|R?waPR<6vBV$>s$_}~bXFr}zHt-OjTr#1<i;L7;WIG@Pf4&-`jYs2H9f@mjlnda0zjP}$4Z|SA<iZ{(<regF)l!T_p-X`sXs2hsBM5#4bT+yFO^EM$875FQSm~}{)yE+U{G~yLe+ZJlqj&KmqQ3&3Ic4}c?UU9m^j#8z}9G^klxP|ja4x6@5OUm!6zWu1MSgert+cFyjkxC5eP~LYQ6H3qxltSUj#JEsL7%k_bqO+1cw*Sh(^BXQWZZ|J$AV7N<D<Umol|3|)T9FGm@Z!S59<^sk*3utnZyN3Xo&%oiK+LX?i8Hx)v5O1V6c1=qfRb#og7C?-KHFIqX@qv%6KtvclL`<0Z7KmnH>gT%C7-_m7&z_~<;i0bSidPaN$J!3z!A5ixHc1P(_Feq(*kk1sB3kDSiHVZ2gHLX2+e0X<$s8=GP%8^D9HYU_d(%lTr5kNq(>|y-IJ*)T|hNl(sEA?6P37&Qb8f$^}@u?i$)}siuWQRh*YY&u|g>Uw2Z_+Q@ASf@EVFJ$c9*0=_Itoom)AIdFf!SHHh%2H}01dD6j{E_K*@$HKO#^#)=B)jHn=QP&5n_)R?kJ9=xicICW_G+c%&6Tq<iU@jN;i+4z`3p4#}uHT-1RvS$7XD-(5t{M~7C9d}t_f+$vfkAZ_s+eQG#knZ-_mL|Aw_t+#pRVJUeh^eUD|Ff+p*m7$l%F(GP(?J_m5H1Ct05RqnG~sI<bfl1?#o{(6BpXAgLw(AlRHaO10GTQ%W{IEQ0EMC0;7_fjjNA55D7S;@g7fCX*b1tgnYi^n#whs24r|DnG(_G8=9>flFB4-^lYwh>M80j}rt9K)s1}nVhS~x*&43)%OD}XjyX(m0ovI*ukf+7bjk};bDGn^gA|+64E}yxxT|!salS0(vA)*!G_xJA$8ezF)wYWy*0%NPnV5Lje;)6B=zyxST;&*r7ExOlQpu+i{Vu<;HwW?edZXuUqzE47l@*Q@_@Z<m%W1^Qv6?3pQoV1TeKVdH*zqC*7w9qd@IL@;u{skrV#H)MqYm-@2X~KFQ+U~|~u?2)-9;Z9C6K(1(I10uDGHsp|$w}ixCCNNl7)mS-!=Ff-B9HdX+Mv$}9J`PPDC%U>i@LT~hRm$5MA*3M;t9Y)^KPF~vg#ASS!_&-<4T&LJeMxCAdIo|ER6%v8RoK{r(yBi32qDog{`Hx5NKQIfd9`TG+`3o7mAf9Fjxp$z`**du4eBOi!|291Gv-2>^9jsKuwJI_?w4c9mqrQG=XiJa~ThYjay~?Fe9pA(6;AeG@^DGRZ0SQvNiXIL0tOAkVhVfV*a{k-z_WvZUB=^-bS(Varn^cOhmAziLf|r8NDw}w&DOHA4@l*w+;7wrVV%ILNF?E9Su@vjpG`6eW8-T_3CV*2CDIx0h2vhDC%I_ikdVOuJS;$`ZJ=t`AtJ~*XKOpbwQqCNt7{<NmRv1qwF)f;cc+}?}KJ`m*H`Pk*qPrGNSzpMLhU5xuf<^y5d@U5N6Ao5(3)3#uo|kP{o&}z*PC5t_ChTN4a-C6PU;k*-1uO2n0ym{neFSyKd7<Zhe!02>U$bWo8sibTprY{d0(5mOYh+Wzc4vhAe|)|IlnzxlS+%vjW(<FMOW)26F0l0guL4ZKxk^IzmHtF;E2pl5#+iq((B>8TmB;cghKy9QuD_Z&RfFZDI$Ff;al+_K^j+%l|7^?njo^pmj=uL&CkDwyA}xCW?uMJCXy~*X&<&nm*IG*9kZ4|LoEYo;jvW(eF~8!F2mB`i+T?&$ST7UY#950=#?Nk(Z0k1e77xtugSEUDE1}j;Q%DNI5d$3cA4(+9-)<e+5d#Rd!17r;~pgms!ffN206QduF`Pe7R`2F}7o!HnR(2ddZRcl8;H8P~WZHINK6E(@UAGJA~e!WNKsAAR-{=VsK%9bWBMN03yKwy4IWQ8YyEVb}2)+Omu<^@y4`!KHmHJrbjRbAEy5qV;)w^%7IvKYti8Y=9wH9r7tmPmtKu(ZdJYHq{!fETofPxyvD^eXF=UsRtKpU-Z!yj+aMx~hL@7>A9PnFRh!WA9qaiQ=i|tFxSbq9#A#EV3EV!ERUZbobGZ?XitQvPh-M5H&)v&ia*l?jDG-35W)T)K+)*mZS8MH4y-$zQ5Gb9YyVWw>N2MtDN8+RAP3GWdK{y8CdO?mI%7K8mh9r(?iMKw@Y95dfBUFXa4B5c=SmNS>eYY+df)7Vm&z|S<W9U21v(YuMMyXZ8YyC94LHoJ5VgmcZrZTE8>fA<IS&5>ih#u&<*15)*L`f*!-ppL6*_pDfA099rBqanoD$O-Z;82Lu0Wi$Ko++CSINifmhcQ_kj(%!AS0JWgZ$o1n(MUk?X^7Am{kIsL3Vh?bA_j>FyN5cHQl^w-iu`hCe|I}K4`YlC&k#aS13Lpe11A^^hT?2CoDec5R&Az+#72lfS1mjcK{d|AHWHhxqa!_;BkgcBL#L-BWjK;Xlj-0CF_6HAbDQ%+DJL6@fanLzB}0v%n1=ej0&X}80x>-qb^sGdBldVJBoB|L<Dn?$P1VuC2q=w-VQi$+@t#olYoW<}7X%_dY{gQ9d=P19=yNm_?4wPNj&vkRqKRn$nHDsfh7S;F@?fDE`mmAe;$ZFN@yw6T5w0MTw2>JReb5sP+AwVD)G1Y$3K=F$(39y)(LfigKpbgWo)q(UPWIl$c`cjFsbU^;ZpTGq8m*(69D`B^!$c@k0$ERqJd;kHs`G>~N@5yV)uE{AvG_0w5=JW(DMlw~HX}3?VPk?oAK)m3np7GAhDC{hs5wV4rd0*!k<gsVs*Rdp0w(z2gK1V|EC_@q3JD{o4@!W6IY9)%!A5g~68Z?S&73S$3E+Z_CIu-oGx|ZXwh@gyc&7#$E-oz2y@>&10}U#8z@UN2FoD}sZi+>;MBn%Fg27ZSO_8xF?3%At=5GoHM#+3q!PiDk(k-g%_L!NUx8XmPFWqC_!jO9%JA97(oZtVpN9q37*M7y{-@7n{Veh)ecbl7eVukFnb$4SfPC5r``SP>(z3segadGasf3w?bFRsty<2&X&)|F}!m@@F;{@VM$J`pxPZ<(Xy&NHWF-TS4lwYzg4;l}_vKBgv0RaUg6Y!I^+&m=#~J!O{o&%MoR(|hZ`D11{Hn@49W#>*2M)0b~ow}xtBE!MaC()Fe#BOVkks-f*gR|5t2U$MZzi#rB`c@zxgv0LV*orer99>dNuY73_^V$BMHeU`7+cfFx|(CWs~Ezi*cy0-W=W0<A5GRi;Z=CHlx3pzi@L^ChGVA!zN)NQo5*%*xLsre&QFcM?Ayvti$o}|AfBEMXRi!Zm~vfOeVEWWPG;@u6F+fYq#S68jM9n^Ku-C&uR^jyZ;m5^K@99f!j!EkN9Eno9OaoXImzyI4i%ii8!3VaMBjQtPY`7i9fmU%9(Flu7y8$HHN*)G{yq~4mX>0#HzD$#gwCL$;o%jNYu2V<HWgzxw(W!@N@gb+F}+<(Z8U0)J@dw!23&Ky@gWxz#XbB01R)Gn~q(Fp(~LPF*=eY8KipP1;UaGCdETJofu*b-A;PKMeAN(C11AOjf-3%*#iCc`#lpy))s7EmC3(7M0On0|%1b!w)NkPxr*+@?q-evEmhb(1m=k2oF?t0u+L1xci$PUgtDy;wwPhzTRc(PSt-9{v5W6q!tjOeX^XOC%vPGt%UMtw@NXA|1i|Leq>$A(WP2v#tz6C`NIxk?@(H<}{(un;TFpWc;_zFZ;E0+s~a#r%-Nh+zuTm0WdMi6hJOVkMAIa@I~p6zxnrhGnCJ{`0}5>YuUWN{wxvm6)dg`3m&^3pL3AmLm6A@Zgb0Zkvs0?1-@=yeD>Jzr8ac0*;)2?boV5L?qU3Gehzw5zAgSL7cyjAG#{Mzn%n)0s|y#x|0rR*DEFU~F}nQs<Vtl3oqNmo(Vd^iX2~2W6&}4lCtbgHg&p77y{OPR@;a7oq4#?WwZas6IRN8=!i7<R0?5<B-LhB0htAGzFZa9m_aJnx<+?kl@pX*rqKmxD-16ar|5j!6cIPC2Y}e~Bm2L|HQh?cjqTwO~112N3H}meciyfu>-6&&x%iI0B-|9QBbnxYi{7_%Z_g>2P&+@IZKgae5JyO~|hfx$TfI5+y2Q#Y%qTd$3Lgx7JeRP(^2c0c<$rRU8=RM)pL$;x2m62fv!4iL26{5MyEEA+lVij|QI#%bM?UyF=50Pf&-qKVfFq4B{S5!?PINXn`_9IaXVNt98!1y~H?9eglZxR{_$*6Tak(qc<&L_f##55Gl;@(C&LN#f`Zl{XE$q>%oB$7rF<B*0rrliq0jkiJz4lowqM~A)+5lmB2eWuSOeP$>$Qk7I$+ZZ9zQ0QVcjFFO5Bo)cjNJuVlcsiYp$D_%7ScnK49~u}U5Z5qs#NiX;m|&oQ=cqE%)G`xDGqBKMvm;SWTTp=z=9HNgnWxf7RW)ErF~%s0Rm~@>EFf%ulGiDnn%M0PWr;?^QQ{cae-(zYNDtQWJi0CG`_0TdVVdR~kx?mwJqOvSC~i`e>c}}&4HSf;ren!NI5{;;1YOqsOp#HOxh1_xSRWK;7~jm`c>#k(Vone!qdRAtDyzl+Z6_1M0kd(jdku`(DzNEmahf13L)tkr8y+=zCL&mb$D<j^2Yq2bH}dEWqk+HMc0I?=wQbzoQ7Rvw&jc|$wh4(TK|)cW_eLTq$^4))0O?$GW``{ZgfUC{wcWP6y0FED(Gc>{cslZ*QR)fPk!HxCUMY&AAsrn`WkgXFMNt?kSWwi-%#fiWj42e_ur$Bsiv!HfmI$(3Di?Wil}*T_iA!P3qk#Wa;s+&uB|eJ(vPFjGrj&O9evLm6J@~k7ig|9xyDZQ=eoK@qF!>01U;G{9eMgIY=kBdk0ybc=pc;VDAP?xnKuGKi4!{8cc{I+w-~*11gwAP*&S>uE2z*9DvOBQdAWRg98`y}X?gb)hZ=F3nAAZxnWBv{S1QR$wegPeu4;U^m3FvSk2qAVqy~w!W9Li-}$e2Q(kjG~bCJ!h8LWJ|sxtz446XVkmJkWsdeMMYgynWp<Dxf1E(tsYaTn<!LUA7pTd!8UwisCUs!3W9#6bmQ}6!2i`0A%Et-^YJ&p?uHFvH!V_(nWV}_sN&P&-p*XUiT|GE_~mX%ifQfo&QA#o%`RvL1dt0_FXBXbk_|ZOZeWo=iKwkZDz>tobzMqrGI?a`xe4={M#?GTyB22Q7I>R+x3(0+%mei%kOsUK|05DGA&>(7Z;}Q==WR1*+~dZK)AOZyW5p5oyTN^oqTqN?T@2>Y?j{JGO9Pf2qV;&a(iD!Iv3+JT>1XJx4g{ZQR&{7A>@zW&mb}y`JbKTLb(#Ugm2x!b#BRT9cJS0%jR`vxeZ}+J9PIN^s?o*JG*6G@8;+DG{aqQ$?Rf;Qu40c?dI4Q^mXbka$%uCg?3@K2~1=ZL3PgEaABcxkuiBNfq=1=dr|Zyn|8b=!6;m;;UcM+*<!4NLz|$GJFnxDEUTNbKN7rq-|lm-5<I{?<z;4zv53hm+V%b=LW;26JI-mEm{elzmj=g_RwB&>El5BH6fj&|V8CRsQ27|Z#{k+1CUvgO-9jRVd|XV5T`E*lNN-4pI;vzO6W2ZF>pk@$&+qiyx60BvF-df<(tf`ahW-7v^(5BpQGO$0s~(<CYnqWpv*B2R#E13qF+GPfwNLwuBo3};$ukn6XwMH359W+17faO4k8oJUQgQf?U7J|O$Tj<=czn-MIW{I@Z~fJuJqV%X3e)hm3MXgJDPzf$vY>SILA28{Wv)w_Gs3E=-CMn{4;y=mC6VLNShPw6g5d+`L<8>8NC<4!r5AG_aNXTwY$fcwoa8JJ?Ez77g~V$Vyw^&QE1?97Tu;Q}i4cj95Q$5KMXVK>5aGB)BtWa(Bv@p=6`4G7On^otc&>crRHM;*Qo?<H-w55y{(acHQT^AoM;D)bP%^KC&&v_Ib8L_P@Hy$;^Z0f|z4d=AId1&Td%s`zBsYAw?vaw+8{@uycW{GLsjx{}6X@bdPsBW<IVT%YRVrN3!NFZ1$Lq-;O-|)hS0_$osx%LCM8&1oWmOh+Z!0t3{p4`%+~BXVH<lb@?_Sl_6HOpiT^*NYRgZa_5*i?$=0PMg8X1}9h{PZFiL6d)WUy2oKz&Ra+bLqjFuMMyB=aiCFz43CPqSo8K)tmr3Dq1C!2<z2$|i-LR9vl0d$lduYq7RsbxkmKYrRI{6+s+PqA!i8H5LYR0#mjAlmw*ny<a6DlBv0*gkQ-<l{xAwOHtK)m0Uh?&ytYlWp#0{r`c9nOh`LI+PuMd%&m@4^?rTq@7Xa!AaLdcdEV?)9y%Pb3PZF4kx|9N8P$qSC^JKu%mxTkbRvx?TdqI{&dMIo@@cfdI9{<of*gbLv55{3QPIJHgE|Pr=7<KXR63w$r2%T16>1}zt-|quq0;D0NWj~1MLDcG;CSNN3HR{r#4^|G8btu+;7(9mK~j0k>?HX#ogI}{u{uO>xHx!-V9L~_Lxg&WpeiFKMtM*JR1=4On5NG3ja3<QY8a~&7#WPr+)LKUgRux*Gke_RYh|68pT6yd+iPKe(oq$O&O?)q5K0n4MJVo+w}5RSEAzQB8;B&Mf(VFYG$1k%pePkk)P*tO^Wk7)(n?!MH=&WwW@D1cXeAaXP@qHtpj<}eMouT684j-MqB22QM<PSQim-LGve7owX@^!_(nY4tX;}-Qrj9-``XR17s6;rKC7J;M004l10;50x7#I-9MDlPr8cnk(lJh+zVu({oPz7k=LMSi=Llnu7m~n_GzyOSph!8dj08z`bKL?CYRvNOsK^#xHH){E1f?>EI{Hw>{>?WssXec8j^3b6B>)q=gW_+4#xsVsYoQeYCWER10*Q>w8;5DxN3Blz6K)^8ZZHxjGonB{@GKj#mqi;gb-9M6aA&`;)lW9i$S1lG)H2AUC)kAH%83Hn-WSSNUllhiJ&p^d8Gz~vmr^gm<OST6DL2Ut5HKcn_+^#SN!g6y2uJvwLK7^#JQ!8?6;v0)Dj(~R&aTEr@nuur_<^eO7i2t;2^MVs(xj}xHU(2e49=>hIj70&r5=Ku3;5cPx-CTE~BYrcT7#bzUbu!mWCHp_cs-f4#bN}i(+7AWJi|I~EB$LaVv4d~mM`?$Ib99qSADqP#2w2}}sFwr^<3D<yZSAM4IJ%9li~zQjvtXF(K)5;Ccwdwf>UBp}Epa#=TuFk=fr`~6fd78i9pS}FZCT7-eHHV21i93p{+>xmBZ-IC9$N|Jc-eY*C+V(G6EbPRj-3hi4ci$KF&Rc)i8{+4`CI3b<5)4BN)CcKcwX1P;slY2qnkqw#j*gaKivQRJ#f0Bc2VLl62&W^P1^P40-13Z27+9S$x+k7Hn#!zx9!}Zt<<1Vm<0Oxp0%+2&d09?3@U<6$Z;s6tG{;m@XfPxj_EQ`Dw_)7Tx+w%zXBra=^Lj~k(=~x;5v->+H!=aRNMrghVr&)K;$g%eWQ%g+1Tr507n$B^m1-(^tQw(o?aN|d*c3Frsxv78+<2gdaR8OLOfXq2JEuGlr`F>wG*~tSLDrw{M-;_Tv>F(Toa@@3drm@odf%3qf2hQK-8cc{!MoZ8N`TKGPPf82A@0O)@2-39Q7vqp=NCBfN||MzXk>xB!L1KlrNmX039Ua?yw_K&|@Qm&II(&rxY|dZKBMCWvR74kUcLPVG6agaOCBcwq)o550AxH<&V7a-@*Xq%SndTNHZbG?24Xla)~fuJg?Ebvt#jt91<?illZVKmq$CEkOgzoorfCy(6I^R>aL9~xDqqrJ=uLLupIyx$ComV!>kQP1KFBBTgR>)__NDun81c!ufJvTmq#b2Fn;$y;}yU%s@lc=&4=+NrU=%|GMqj?{RoXns-Is46LXT&ndfpLNfI+&VA_qLUmm4Z=fMe&JIn-EM#Lj(@oK~YS7AV$?Z$}kwt*Y3is3(0$8Zx2)w*pIW_m*a=&f@2E{gE@n5P6s+$4sviy)M2)IM`ZSokJ|7{0jB%86k1HV{o(2(tc>f!}$&UqQ0KmzLQHQ3ps^i76n66v6J)W_(I(b}1z3a2!gS;ioO3*9%d~%un5P8zB5WDoF8LV7{l8wlLn%&{PKss?H0)td8iMx2dTx#0n2gI$2A_w3G0h@Hi&pT%a(Rm4=`lgPKzgERnsvvm$DQM?lF)Ch)>zd!q4SSXN0XK-*0|$?=agTSs?|_pAeL;U3AC+i3PcSe^6vxFalTa|LHjeb_E|r$CV*3Rfc;ef~9)pAJ>wk(~r6EQe!!IN=vxn7SO#K!VmJB4ZVxWVQEmD<(dm?T^WD$atRR4kNTxUQ{UAw8K_M+4?G|Gk9Je&6gPj!h+n-v;&3dDKZXr`V<R$D6+N33Q@%G?0_CnBd*B&o5&!PxU8|fMW%tFhU2Rb6OZH-^%c;Y{86nHqqr)}7{|thm?!OZeyp0sjsgipLl*87O6(YgBT(B&$Rc&=W$IP+MpXh`ZHe5aPO5!pxV0;4IRi>57qd1mN7yccwVOH<6ID2bRV3@>v2~pi);R1P)f+e!k3-Jd_*(8scwAysLpE+oq;ABhQjX+&yN^6M;S&8)uCQT44ro8{_BXD{*pkf^gNqU*Y^Qaoh_LBqaW?%4sJj#fnAU(6Nb9&;l-i?+8mig9;ETQPhO@d$fOWsTzXqUhGbgNU03#y!q&4zCPv>8%N#r2nR>^^QgjBoLC&Pr!&C-qF^rpKE<Q}%t74!vxMa=W-o(5`w12a~?qyjDXOmZ4@+!ytPe4XQebbzQ_4hN^vAz}DraJM(U*0UnJ1cBCeG$Rqz^xGCGV^!QBXHI(X*$l;=&&3Q!t#daV-m5I9jrLe9do3yoFJO}lKj=J{l&{yEz5%N=e;CkC!md$)`^rDXfV$V~>8?o`pI7t^Q#rnpL=E$e3!No^()XF6W%YP%z}o&<lX*jhN(r&fvg^K~4+T-Cl`s~a24p4Eq?y~^lF_SLDri`MPXgQE!07-GV;aJLy#(Rr)!5m4EgJ>|O`KR_VHo|{ee+GZgm+<-x`j(M+yWy!fh&sJ8d_=jr;0(Ap(lzNi^oX~#D2u5g32dRb87TeWDLfdqpa~C<7y>eBjBV>X8&ViVwJsZc>$wn@g8hdeK|I=sE-a9ox0?7;hK_!RO`r2Y=r1<0jsSxFR(ZwXu1jhDD4F@KLW|8DKIuiV)q{fcdWnr0{l<!Yr>|Su?pZN@F0bnKa-GY2%7Sbq_J?T^*=LBv&6{m6s$T*jthKoT!=yq;}BjJYJyo}ymw(@VTT=9!(rl-;<onPPhxtbP{Yb5DC;yyL7iW_FDY^={&NG2!O7y`L|}v1`em!o8LRd5T0K!h0*rg!&68lx3~Y+-pPqX9$RSzr?HfV))_v=<)c`z0gIzgQZ+JLZw5QI>7YPY9WYD?$tS<RtT3zp&b_)L(Wsfp>r-EPY!a#{VSu<Inp+&b)REeG-CBcmps!Z_2=4(&<a57-4By3dNM_8s~U^JovN~UVBUIEf;n{x)UkGBZTkTS-Yxilwik6C1}Ib=?J5RaJfRhwYocGP@!pQa>+rp0`|?o^{<0>I%6+!mI1SNf}N6%#t)EVb%insc~_l$8r6Jr#q!i@Z`OCvTV>nc30i6aCjQNM;#XdrO-t;mG0ysf32KVDBSzd*#W>X@Yu;Z-;E)e$Dfr55{AfP}oM*gz4AJ(hA_X%q?)@*hKs%m8#HuqSWzLB)n8_CNX$JZim!Zqwl#x=z1W(2sBNEwBEmL!V>sEfnymTqtvEU6SpO_Vyky1D3vZ}R$ewx?Ti)x{eIw7bZQeXYA<M^;r~V2b`AnS(my^Y2YT&5Zbw+$yBWbm`Q@VDM)qF1j44NHf;`>=PiaCgO=%*MDwvu$G7N5`x?k0#IkMuByQ>Ab2fX#6j+G{8?)55^#2nPrLO-vuiO^3~VVdX)*Nq*KKM*7`%i~)DPNESAajq8Rs$DaPFW!-yJh1F*te?IldSYx@$cNkP8>L}gAHdnT|F<fc?_XLhW5Y)zSw*89@)-%qbW<KISdb1w0kDE`km%B57(XnoO}q3t*@#Nj6sAx_l%q8@sXmoBE6Su}81DcOvw$XE;@%2H@FJYdr^lmg@&Run5hpaTz#vV;%r(p=oJB=$sv<V0a8JI1&X5ydB3^;ewgo=`;_EM4U{Jea9g5<(n1a&L7}zB;7CF;mAJ+kx>mij>15peha-2(K!(2HobV#=0%*;FQkVsz(cbRToNN-{d5p;o*7X6c(GUyNa!YYzV2^BC~gvn&#M&Dx)lW7eQr7KvZgIzv)xg><qIZCq6<Z4wihPD{|5k5{(Pu2oiLNVd+5F}pj8n46#vXqaODDqiY8b1pf_iV#x+BBYjjXUX;dM#{>tzAI-SS(9H>Gg(@kM#{lv)wL;uM2EJLu34cmdQ>BY0hk<gug3{L%#ulAu}GRwwnjQGgA&^cJ;{XfT00Q1zNC%XmcQqrp+-1m*lG**U(?tP_JS*0dEXGuL{`pq=naIaA_Tdp<V;Ym4hyQus32<=GZP(?Pr3i958<b*gs-;aKG+~cE;3esJ@(U`bVG_qc3<07_{`lZEJD|+E0RrI8m3DesT3LjJ2!B>Y8nFX`+g-N&_FhR8Tu6tWC1>z?Bpw41i;TqMOZrS;w9uP~BTiw{6}!>aG`y5(CYY6EGa%_6ey8f;b-cz7hN-)Pz-rGx<cQA*cMOppD~SV5M8i?lt*u`1NXlP27gKk)zpjAa11nyvUXnM%2h)VRDvRK-QD}HN~~zv-=%1stL}8twLOiN9xwhq3yM5oAF~k#vt#13VBeQ1IbSK_>|~1VR6SxhHz0@@!J_><4L;Ybwu4MTXeO`q0`i9fm7&aM!eA%xTxpd#l_{HDJaub;X}y9zXe5v^#Oo2jC;hx`XuviDVESrA=X1C4Ko`u!FA6#gInDAS3JJu{>#5)?pk$qqTFS6ht*et&#)Dt=*mg772)m)uFYX_9ak`<)?|be58p?SXHY^T`Kj<PI)$7Z(&KnF4-3dOWh@K^3e%^u!6U%N&IO}rX$=0{J9h{HXkEaEQg2nORK4wV^ubLCYq#^<X%&P7E<uP|)>Dd@5OxY7r$-xoE6gZU7El*^(qqjxU{x@&g=&0X!O@bv27=Ox-LC!8M1`EX_oGI2)e^+JUA6ZHsPOB;ac`Cy_xh#>A=ioK6d<3`D4_Jh?}>jM^^;>sCfp1ZU|4CQ3g$mLR#1YRlgf<x!I1{{^0hb8ykM`LcurNU$~+t_T%asxITmnhvIpm@F8S+XwWz(N1dgX`LR0S=To<6sD5I1~WVP_I!sig00m7^lJX~Qv6E)klpE7PO8&}Hk^CPSXXtq>PnMR>1xtDP&t=L<gzaRPZXHr(a9!{QBL%VY|#kRuZ{8Kt0B=EB0NGJiUER=#uE|s`1{jMzb`0Yop7z?>q22OuOXb{y0FCZ@bw!$Wr56A*B8W0tP(3Kv0E@;C%SNfx914vrflpr!zD%x8Yfy8c;)j&T6Ir;c8uY_7t8C!+Wh;&*$LSeQ6Cj`e)M(Gh4F9N-WZX%MAb$Q@Y@Dx69G3`dcQkXm}Wk0*TP)^BaVRRLk_!%v*ME@u}FL{J8*Qww7{<QbO>AQ`+e(TG$-l>0gs>nfu{vfa5Gw|6fYzpoHQVz~=rzjA}8oIP?U%n3*Q^3QY9h?5byZk|)7;1WyxJvc47-fv)pWV6&&TtXddL}7a&FLK7L;#stqiq>Oy^Hq1)-f}x-gV#M%@9xMy=nGCx;UF3D}jR7r4LWOJ-*uTg@_jBS_LPV+W<E{tYLEFb6y){ZU82Ef0k#ok~k^0cxeJ&;0pAQ#5NQ<4A)IB03hzLknagyw2ek&DkiQz4^6Z<u?wIows2B9)#~65D!?JL`SBrB6VmpwkXs@X(!%5v*6ZMmVw{u~8rV*cR%-@)HKSYUR`+(q(!ZRbuFM`1@otR3eUjk+2|yX^#Fy6;E4JjwBkpL{$n8@}g=#>+>r)%zIqO<o-Dg8_bVU@<pV$SJl^INnD3ZV-tn!^3k(c9;&CM`u0wX2Hd?TdLwFhi`4u(@rDb4#((3dO`f6^U1T!HS3^DDg#)2c*5sebQ&3Rw9COIxklH{XCI9J8!bB;vTD414qj7jj)u$%tSzPcmRlCa*fI3%_BP<V)VQ)3|~f=GZ1EGDJ4U^K$12{fos_K}IcUPj0P$H<w5a111<1lu<AuX?sF!;uRkyKf@=%1<Ghfp^y_nPue&(Ag>JCN8s*Mn`{Ctf_pq#m?<dP<(PTp0*kE)FooibT;_~RBax)u0XY9b4NM!@1TLSdL%HDSAO3{v>;?A0?KZMdJw-PJEv^+m98T>8RqMi3zG(t`^YGEgsy>Uufho(f|4P5NF2Qdo3o+G|aekn$mBKOp;3`KggS*TYuxKZ8IELJtieHNEKBT}3ix$UoV63XXd}X`(LS(CuVNpm$3zr-dTFhBeC%}wh-xf$adtmiUg>@U4A$6RQAHWt99YNq37eZio7WnXW<X<cdoWU_{n&~$S|GPYNEkaY-b69qgkWH7@r6au(_&fk(z{T+j;AkBbtgjN2NoP_t-wVQ@p9lXZfoG>+L)WL6p8^e5?#c0$PlAPD#5+&`5`&$cBK6Y~eR1sbR9?dSBo;1=@}S|G$d_U))BG@+R?hK#%-Oy$?O9n$AKv{4{mreuDBSKoe}UPpXBY4r9!0<#-Hiu=uRGcJsse)Y%TS4^!}T2VmmQ4NPv1oA4%{hY=_es>?cVrJE{MM}M+UbWj5!lif?ER*tq_V_iWlBYVSsV<ftX0S?`4FpnRLDYK!_8|yF@@#ZuCG{l_5*qpO1{;6TNAS$I0v_+%2U6yYXQ&ZQ`iA@<f;K#=L@>oE#9#VVVN$U+{o+8MawnzTuz^mgrs~NK-x4eHELv*;)l4yr-{cAKni@^mHr9_1JWL&^#lkP~^xfP^b=TKw=*bNHbY&)2u>g<!X&w@6szDFZ4NG^CHmI%f+~f6Sva#UR{tY_gmiX?v(Il#ZL(W(+sGDsfdo<R)}t|OZ5CN<?E2h$Vo?W!qG+6ugp@oVcI2AjRpSbsYDJUkS6bni#d-0UK`ij^Ga>y8&O=M*{A+;BB`5zv}uvb@-&F}I0+7UIL|2ex9D%J-%~SEcMW%j{dHBW$7jx<>pZo!c&AH2;g&rU(y5n7)6l7Rv`A=@KP9xjJFiwzlR^E5ONJ_7h)6djr9@DOP^?7>S!G&4FlVd?!qJAqmZZuWPWsH3EFfK`-6OHB>GhjX;utEEq7_vb&f$vS_WnSNYX?-*F8Lc>r}ZsUC<UC`2@c_kU)@;pVVqeZaKC)}&Ot6$lD!5r-5O-Xqe|cWam)R}w~3T+5Qlt>r*!JcyvxrKIT<urj*2N?O66bNF2s2A3d)4Wl;mGGXFJa)j1l`&UXh0(l7}f&xe5=x-oSJ!QgeF1K;~hF%zN2f2x39-g}i*tEm<XEdGQm7&Y9n!W{^qg9j+brvnjjh4tNUXln@+k-N|tRzm%9?u=lzS21Nh=QuA7k8?T}hM8PwZ1i?UJBZ`JeT$*_{YZOe~&ACrxy@UuKP8(dsLC*&TJ#jHs$pnxvqhri4N1#Sk9{B7}_*iu%TRV1yE>1R<5b7jRtYqs475}OGVZ4S@xqpKhMb3}#;VPU3<L4FxG3ETrg2>?DzB2nK6IHvg+wLGPx=^a&nWa{5ZFgr8D{)ZwNj-(`C^9h4Rk6cH>v^-Xg{zJx-V8$70&p*YJ(E{EzR4{5Ng3<OU&zmT+^SAMss+zx6>$jNrv|?WX1VW7a65wS#Xg*6SHP>EM`$5^=aI`pUZh(8z@URhi>L-Dg9`Y-;MM5?$b$Bjh^o*-E;|<Amw9&1h^DOx?sv{GEAo`OPv-UDvt$+?uZJjL7m_4u?S;c@{r)Srvsb82a|(I7>6^~p&wQ_F@uXSe$f69T#Q}uhI`}r31d<lGAn7;Auh`JhKpnrupj%7!Lo#zfvsjdZwW(#d5~w)tdB%-O2eOTo`H3o#;DkM^G$~8c%2r+pBn_Fx+^fIh1k@HMglm}K^UlfN9wIAn=`dzJ{Ef*Ue^xD^U1~R(m`j0E3<cLwA<+<kk0(63Hi*X7y&*{=Y%xR}=LE<=e~bJcD-N@<cTOy$pE<UfiLYUZdg)^EPv#Qn;~<tVeyj%qDw+ESjV%kjyWE^5;@8~D$2a7UFv;9lz1R`Esh`A4g&YZ@y2Ze&AXoU(QK;|(_<uiU@Ms5M4xS~Pq@ZYQITxAuq%=B$f_TX|#dEGPoG%(dKh{rWy>@e7d!;<nk2`a6VMR^^H+^Xc2J>a)$A;hwQW=^11MZ4NiRS%{ja<5Jcw+~P=#$(T-W`65%C5bNuv*aCE$@gYZvV;}M`z$SbY{mK@ePbRF&ZVOMSlTUTnprUuJCT=2P#kk|NrJ9h#E~c<(BOWAyh{CM|2wCK2lio=rHtWcHL?;Ahcej!V4>)^@Y{6?I2H@{>zkB!G12L!`*Y2mgSxyOh9+&;@n!T)&xm^4O^n#CHvfd6>OgGU^F|C@zUVaOS4et=AV>8%DzMmLPblvQIR`y+A<TwZ4VRdyYCcXHLk0r)@OAgQd-j38ciUBx<RvR%XXC_Gk+D~SV30ChH1&U2;W>!X!e~p%IART4GuYIHQ_c_&apToQH}WB&^OQM7iMhEcUInc*JK*Z%F~$WwDJ{1g(NiPyHvYmyG$klLM2on-ht#Xv8y3gpE>+}R54VrP(#oOsL-riSiKOL+RhDy#r_&VW<+}V?v(cQs@cwU4=1t}p-d(4d(MXww@l4IyhQyeF45G|4qB2Dy<`KxwdR5mmKNon5+G^NJ#8M*smY@uQjyqBmjNmsKhfEvnyJGQUupN6{*8&;^O_YGOb+9DxK?O)2Suk@RH;^k7az?bGU3<54BjBPVudkc5KV6^jqjSTFvUW9oO8jVnw)=E!qh;3c34qGBNcVwvhzPE8Wzu0meZn!LZ?ddN$<CZiJYHBNYQ_pQZzz41pI+|P4f+4S?di{v5`e;vm9CyL@L-+cdTpWCLm_lwH;|>F#YA~x|e}OM5uI!M_?5%DuCNbXvXQhk9-3F^qes(*n3vD5BxfavfxOkV2Tlhr;tBdb-lv9l=@%O5r`P2K(z#hBR8s1(=X>TAy3t;kH53YOC6s(9Y8LJPa-G@7?DYM?F0hCYz+oW151OL9a0m`@83HFBInATfd&f@qdkcG3`HO`OFw1_)}^z#yZ2QZvWyad@J@`AhZ$5)BbH5OE&ZPKa7St;@!&XiYEy>XR`nTb7UQ*sr?7(>-=5Iv|6lOJqzS}hoPlPYjB2LdVu#6pI&<z!MKMx;XV^H372TgGX9m|Pa0MeA%Oh4blmVJSZvn{fLc!i`Z+k$X83;1)GH;_9+!bnwWAjR|kcPK!NiMI{h=(d7#!XjRh|>TBt9xuc*pH;`@t9W{xycem&Jm$Ro>-B0KN$ssWnl4y5^CO~Ibpzm|5=)u9ocR4NA)xSTEqP^HpFP)7gcg-hjHP`x5AFY-W7*Vi7Z7vr3-g6Xzojvggi5@l!8d>;1tjGQmJ$-^*~o=uHz&K4(c@!w7Y!E0$#`#(1r0WsO45Fa3*}d7zG1tZR{1X(aV*Bm^hc3;pN#T%m7aY{7dhI$x7;yShI?Ye{IBoob6!(4;0u>q-Vu?eps{=VF^_<k1h9y!M`$zH0`ngpBZ@-1wln{wr77*Fh<2Z&wLp<Ur71tO_;QAT#r@NvoMqHg|Y!)jSSR+HTM%S8A0Eak(2eyW>Ez>i&2A*5zui&<g2zVz?!CR)!QwN@uQ#*7kOYX-h$GrgTu$#Nqz=1Yt#Lkr5aTfzoVJTfX;K_WeFeRd@BncSzfcCn-TI+VZJv1pAFmlNY`lbp1%Az9TJ{$H|BZblMtB}#}wd|1o2!IsLIc<Pz01USQa!qBslUO&O#i?EEWvP9kXpY&6~v|>Pp=WVn$vGdIA$JAwqPQj)hH7Q&w}ghZnp6&a<S%3?H>l=M3)wxn>FlBcKz&=f+|50w9}hNRk#uNCoUqLo$cbC%W6AQwR)tjj|2nWSj+7y=MdE6%<Ldfq^`clE!?ti2X+za~P<>s_wo@l^mJECgWTYE<@F5D%52}_9!P~a7!^!4{ci{!4i9v-G4LURO5Gn#gfk4H$kVy=yS?lzN!{U>`GACo?d-mlk|d(*=$-5g;s>ERCG=$AaoQL{_}<qO>sRQf|VqK;v*>^EM-)I%bl1mYoj}!-X>i;YLs~ec8pj_*ynJ$r`A;i7sskU9lND~U|mU9Z|@x-W`{<|H~&WW!r9j)EbV10HXHc206Q1GQ|EzRDJSDWIPnpT>oxgH@Gf$$?^LZ3z(%Ea-C~EuCx|6v&QI<k@FTm3k=op;(=&mldE?hfT&`4s3oJQx-Jas#9H--A>0~lLaigyI24eOL`zqU^)J34N`Vh+uLl72?>^3}-X%);uS0fz-MwmycHfJM+Y(9nj=v+-drnf@_o$8SMCMpAmXyCyE1HXa$uG$W%E#V&bornAII>@jtO-X`)k*8nWc=i_!B3(cq7L?Kgh<pRYQJFI1JO5LWTELzVn%|%d@JzjgAs<IpzquN06zTxCi~N6z9%!yp1e(M96XHn7#_8tp7AryZ#_@&!-aGmm@W|Ob){&BknqdST_5(r#xd*$nQUNpMwA2K!P0|6U_$jjgW~#8VdO;Kqhapk?pj~U)$7%Rcp%fi?$r!Cg6w%&Qcowh|`nlG4E7SS6qT!3$`(s3!hHdyX@KA>0tHgNT;-S;jQ!q2P<dvM^=_lNiPU`)3&;z=y&G0qLP#d%^M$Asxv;jmK8aboYzq7|HEws@==LOC$I=H+z`hhi_n|8Jhq^?h$1XA$A))F3db!<EP?ewEKItvaYMrr4QwwDo~1L6It%gt=}p|C;819W*vYhT7}R4Z0bR#sf}?uX1)e@F%G%6YIR)Ij^rtl<MiNycFsQa-5S{il+?|5UN%2)#^<<W_Ivex2Srlpwp`fr#8sc*+KFK5MoW{03{E*aB(;BmfvWUfxx`=PzJ(!V?*{WEsjW?6C`FyagHIWQER@)xPH$`gMrgjnu%qDCV^hILM`NtwU#e4OhI2rAf|G$Z=>koF-*pmn6?gvpi$C@@RkI4)i8?iL_CKxnY!P(Vb$B5ZTBidc9IEajHS5OaBw<P~&KOi2agP233D1!yt;7G4)9{f1|Z+>2dd*LA0N3+GUk=BX_bjx%;V(SRUIyjZ1VdX$xr4k`%Rs)wM+owI~TzGXFLwzi_QgUh<xRTiX>JpK99m7Ywa92OYxM)!aW_wi0C4zCr=S385Hy{Wf9Qi>3Yk4(L5(f*7mU1|VYX6oK=nYg54HD8$Lnk4%~i%)L_w=76|F0D-#An+?Vfm|oNME;s4f?qVInBe*bKEVAi_d}d!~DGfS?opbzhaV_V$5I(NX#5_u>nSg2&%yh^hE){}@C-MfF`?nzaJNXZcZFyKG&*J6^q||d@26GrsJeo!c<`SM9-&wCL&DgffQDq^B$QaryeRW<1L5x7uJ3TAkXc#iztLWFOYefX7L2IlcqC*s6*)%ZH3Qa!qJ<}xS8f#t#tQFkJfy8I5n@I(gX48DKH0!h!w^ZAM#F`E{PNo?P!+=w<Nl!y!2$8`s^(^X)PpqKi+m^E9G{#Ya3GXLMV8b$hRq3L6&%{s2YT^6=VoIukRO!)>lFga^I$bfURGNvtwbALT0S{<johg=r`33iuq-Ns+QE4UzM$+U-KAJiBro}`bSn+wx`8h$z6Cp1h7f9j|OUK~KVs{y>v*YisB-s-i8|H#bv0%>ugJR+6%Nw<|PDor2f`B3PPhw4|Qe07VBqvEkC|*>H`sOdwIfYG~BQL*N>O!g%lnamN=NmU!FCAR*xj`D_PoFALLRR_C8KktaCv#Fvf>8%v0ik#I2EMz5#iK?{9K{EJMTU47@z61&mB9gJOF{*KcyScbg6Fcgdm}Dz62B<Wzt%KVHXOP5MuACyalQY+ra<+eGZ<{xCa~nT)f5G62(WLFLL|CHMt+Pko1kEXIgANZ9pG(++z=xne!vK&3<>)+5ULwua3W<Pu5Lm0Fe@w=Tdwpanx&c30kqY_FKwP3(}}+>6pe<uPzji;9`Z$y1g6u6It826E^w8|eX3jV#-(Z?v(2gH&DG}H3q9w19`RNDv=b#DE-(>u{>)jn2|`X<)o&yA=2Brd#E)qO)K4%4wUE{K&}w%N@4zk3++?P&f0x?O;aH;7lom9wnNf>IC%46;t7gx`{RV77qE@k$wo+FIfEuz+%?c+|R{+R^y?E>~N9<tVJ0=f3gV0O+Q2B$%x*~@LAu9ERh6iW-b<2*>{r2L^#@!fn5G`GMf1|Y+(P9P24-eje1^%t<FYd@Z96)K2Ogcxgzs>5gnn)1&2cWcOvb#hdNf>xT$ezyljPR2QBGT>o15;sInq+`|Dy^o6Ryo_<{AINvdhTKiWuXCW@PYgg`}O#ZVt^DM`OU57uW?os$?Ztq9mnlSZ-e`cg|J-K?CU^ubx*Yia^DERbb$@bDO9JyXrg-h$3ik5uqXv1)aQjf5mLctNxEAML%H&?KMz6-`|y>cz0vW1DkH@tg|iLaN5_OEy<l%`UHf6^BI?)PXtQy;2b&{RxLs|}gBW~F!l;w&&vW3+{y5Gu%2^Rw6ahcuXm_@dI6~P=0`#Onwgz~v@xkn~b!G`@E<VSVEsr&W5{?I6>cd;gv|^5sMI%Tw<wyX6IIr!Hsh9}cj58nvT4v^zg%-$u)uu`bqXffe=GMPJO>#;G1$60X0@^IGlUg%k3Hz5_&)1KywvL(TXrr@sjmoYA-EYpZ4EO3_{!qClEdBSiNlnd~7}%@Z9%i-@2bo)qibM2vcNP&ZeHtLYO6DMZp*r%}^?Jj)ZUqp6NVRKy^I(^LI^1IuWQTMxo(rix_`2xi<l2Oa*4d6Um~Nv1k-WGc+=LUtZ1aH@a9UIBNZ(>q(>$ZrAf$`|c^6x{i%IO7^UvdOasn7=V=Pa}Rb(w<K-rHw2yFe)WEr{rdV!Z~yo)AKiBPf<$eRJK4>>tjE-p)ltcos6WN#8FMa~8<R>Z4#UeunPg1$;9NK_Lp*fkcM1nlTL6y`(Ji0?Nk)~XPr%Bv75Xqmu+OC+x%C_2v5^U6WV>7tpki}qbojs8IkK!5t6V4ZcdRD+f(LBPQz>|DDFrQ-<#a_T>VdH8G3vj^O&bq-ga8flcH3Oo&LsXCxi5rlkkx$hHOkh%D_*06H2(*LTZ@&zyojPIw9+`v{NmS_~M5}w?9y#@A=AqqA|yh&=x<ZK`$gLw$->kXH1-|IfDjFBKt9XL@5eFdlu%31`m&E}+HIYaIuVFk!sVTi=N@6<#xst-u0HzUg-F3stP22W`{sO0!<ZP+|^oENftPbKfRk*iQCOWJDivflTuj^t1)I_7i(;{vQNs*Kz-@oPF5fX@KS8Vz=YAfY+?ek-SQerA-=%6d@j<PuuRo*#Nt_jAEB)VzIzVt`!)YA_TpnjdSQqtAcKerZ}77s9>fbQs|Iz8CQW#=L>45U0qaf2o83|KXJwP9&B=uae^nP3;5yJLd<<=_mK8*7;L?Zf+Epqn3*dYZ1(oD{(gpJ+!!WZGyxPAl%i~6`7%-CVjO!iHnm4<k$w{Q(f!fK!#@)p~N<<VQA9Cl-ELN*PXlITYQTg#ICl0;6v@wRGN43Q5<@f0|qBEO&pULcqq>1qLG*tXH?}sQYNj?e$eOzl!Fi>xe%?dBu{znIBwOfMp;lHPc1AnF2P@@E{7)2jJ7;z!bfX22zBd^^QB^UklSxQc)G+F94!&P^179c+_$q@62+X!JY+}N9!5!=Na|h4z>l3?=jig;&8n|unVQ?1(awj4kzu`erW<YhZJ7tJO-{UY=-D%!?Ei!n$5YI7KV@vp%J*#sxPZ)c+I<#Ah{Uh(pjt{O1QDF?&*!gox1jb0KZT`-oV3J|o2+?(gU@MF3B$lGX(%bKe35ad%#fWaKIxf*p#OV$g(Tr@v-@AjCm2VV@%W?1@6&~3Uf<HGO{0!5xB(8d2||gxwkh&L$?4^q!x&f5RL~~P^(oL+rD71pByKs0iLG_<BcQc1wF9_#Sw=j^BF1KQ^a|NSM&J-k-BaQ3P^SVU;&9t|1wCk}G7<k^x&urP0Om#Q_kItix|#`S`JU!Jil9SIy1`VKMS;dE&+l>&KDM!Ho=pf-OI!@B=D)(nCnXMh2DPyc9Zc87J?_ZF<7KhXPaFXQr2i2k0m+}}#5<2g`cFF@a|IaEptjcpRgmn!%VE!!)Bu!>L~pkt5=8DZrC#I=2*0I-2#LV`E`(;ak75N{mm4NTA{mu*n^Xv+sk4!-J==>})5Q-Hs89f{2-P5i!v8BMl^T?ki*lyNp@{DA%a}&tE!wuFYWjx29M^_&d|)OvJ_8UV{1YCNd3LZQp2i6VlpB4J`r*z<%LfuTYZ&icP?389_kmP}^@EMl;v&%)>=6nBK)7;U1B_Tzrxd+<8GGe)1E7J5Rsn(-Z6B#A38d1_cP>*lL75#r-^I5U`nw#+ZDaSP7+UJBNAVjG+zYhr)D2EqA_&lO0IJX5=}$CzP@A?VJVSO-DRSuhu<z&gy@GZ$$0&hgy%FzEpGkY&ValC^oKZmZBA#^VjvLu#LLIE61ByP*s$cckP>>=yJoWX#LDZ60O-pFTaC)DYScg(@!d#c%_my>mQ6RCWG5mj~mYpL0gy>-K>DV{Y!5!0*N06Md;vtF#dgD<Qd3FR(E}DuXHoZeGq)^gY9$~isj1ko`K28JgwrsnmlruWa3BbS6|4J66y~DE!m10SsiWJcgJ@Oz&UeC$U0PIMnsG?X`vn|7114(FME3jhkUOnu=sUt|G_{5hrE+>G`9<p83J^nXQga|RjNX4MZqqg!pJm>D_FG(Be>+v78ThF);5WFZOLASnh^9jPp+h#92Y}U?u7!+XX7?_xhu(d$2<IT9(U%kQ@Fn)f8<qQmm&-F6U?)+m=NhT1k+maJugzl;4ZuS_09hPEasom@y5&FAE6E)AC!ng@d(ULVn6cH(UR%9xEjV@c&m4mDzz6Z$!#JK5_=0%(W^6Uj=$MTA|{Mh6hi$*V7RV49@QH-S~9IGcam>7l;<>7^kTIVj7Ks@TMwNfr)jPu3AirY2Ovplu|7CBPAOzf%!X$Tg2ip1QQ<Z#)%fq|_dyQAi|lg<uvjb5H>%5+%WJBKe<S;#6K8R=;DtF87VO+mD5ZBv;Ie1#(eDAwKwod>ydKgT5mK{V4&DFsew(NZ1#(c)LMX9shQ^J@i{w~jVZO{L%cpJ!0|C;b)wSOXZ^;#I%ev0+*(0d1Gj_^IUmAn%EFt%5ltFGgQ>rrlqsCHxP8wEBWsDL+6Htxh3>n-I`GF59%;x&O2dzBvs)l^$K;N^kx(=#Y^@4-@!R)|i7*CysO@Mnkc0O0gg^+0{ca;CkG;7>uHa5oF@LI$6q)Y|H3H<Q}gXs!&!OmSI2Oa##O8ul8&HH6*^GF4M(h{rB%6c|9?m;r7KN9}n?fMsX>=1iRw*;1DEB+`SdCnT8nR3559@v#+0cg~T!9l_FeW7G9RpbhSL!Ek9Ya^^qsFw3d%7Ah&@DfK)16E%Gpt-%!RPWo;?2J1dr&E?YY(Cr=IN^@@f@Lz2q9F3MIm6odyeIOi{=pF)fT7EOBdlCT7w|Lv$N;Z+S7m1RO-vcx9>41&oz3k}qVjbIas1j`&gnU*CU=j;E`Wj~yuN5n6bh`)>yix!Wze^Q3X@>Of_61C!erz^)=RTMvvRqH55X*$%&t2hp+r6QWTEbuFo-_nR*N;7018;{Ug!vY&c4dF7&{PDWgdXtL%0E{O>HOqGigfZXDjhdU*jD-<W$EV$K+N`sie<%n*--|>L?4=_h8q|FjY*(y5cU95Z8Dxvw%5-LpZsyp%FHomv&?#GnwMLr$)FZH(t=PL_DAXZd>J!S2c@Z3rCvyOl!=kjkz&_!2@=_%FW#CV`MDn+G#_`o%F4lYkAFsByZeVAt;O2@5=47p4f3kr%V|H9hQO=RlOK>E|DWHa=aiz8QTR)WR`B0%%H}amPWrA=vT9kBRip@@v$?okma2{^|t%+MinxLgM$0c!|0#c1Gy_q=5FTj10;G=k^b~+4A7*MTz5;ANvhpgW&t}QJZi0>W|S}s`bVii9Y^$Med*R+|s4gYD4HDo|Nny^Y0A4!3bc4uEPakMp0!zZQER#pP#U-sb<@if|f+M3Tsx)5Yt%|Y^_pvjkvMW9+Q;f9CLFD7NI<1>}<?Mw9IXLQpoqsuy^l$+Mmw=xb)!Ly2Xq6WJ<Dq=9%a63^qq<3wc6~A^!3LloVwH6ww*ER|mh|>xILibR@3nT)W#x|6uc<3CV74gcLos2}A)(*#?>j}h`=|skdwKZtNf;HlK*U?aW1AufV-X%;OwIMEAqT%{@x;mRetqqm%xxr3OGrWZ3MzM#NOCP>fL$a~8%mJ!Hoa*Gk?ke%8$Ak%KVmERnMxC)Gn|(d2Rq?2UESZsIwJ}`A3%#{x=3B~(o(fvm;NIP_3wkQjy616dhE!u0#aJxtOyGPI@+sr8WM|#ngZqmo6CpleLp#7P{aM??%82;wp|lW|TCJ%<ntup8l38%Jb`Sf?<!~72z3Sir$TI3!F(y`l#qj??%LLe<dqgzVMy(%(GTL^Uz>)cDqWXG-H#q^cz~zcQ*~c{h6JBu|S8}E*hX?>O%Y^ebnhPsOnD-<ro0#ST%jV9L=7k@H=>y23gd1}9kT;<QVhQZGh~w{}-L8{$kC8U4-ar8?01KmoH7xXB<M~V!X56@GS4V3zQi#Xp<84>6V;Ej7`9U!7g}c`1Q-+6+U|(J6`KiYvN2>L`pJNdmN^(tDSLy3m86E4kNmtD%dh!~O2epLihk@5HsKNh;nxsFQ8|PISTc1|^JrkZy#0vBsQz<K+!T`E@61rm}DBAr3awLVpvvT6-M}C9GCIGViPKQSdJV2RRFeVg+CQ@go;;IUH#j1S+HZUPCCJGDmRfe>nla^HM!OnNxX6NwkvXL??l+VkcM&Bl&s5M&1cUtO{j2AOjN~T7aodBR@HG#zbVjlb7CH`6Jb$9i&+y594qgX)A{9Wcr1|Y!WPKaVA$GJi$sphK`5ff69+@H*pVGCY&!m16O#&}OsIS{koWwFiz;5yNT(Ac|IrqO`_k68EU6Z)M#T*!8|dgy^$;_?Rtf&h;YHy{I@)K{Q6U^fNl_PEK^<>JPQw3|a0)NCF%M-lglY^koj0Z5Md9AqgC8MSEd1IQi5T8X~H%<tH+{(h|*AIYu9nmPRT^kS}q(UN--FjKl~)0MgQMa4sori(9Vk1m*el;rrJ7Mh}rVgu-*P&mf1#H#4wLLmx%=o_QY9<eCX{9tZABcC!l7Kp?%6HRti3XHws)<Lc_14Uhb=@+=wCF+e3D~Tv*-Rh|3tM9l^OLf!JI~ZhJ+~bD6dcc7=SkA;yS$}?Vz8L_^e1F381U4-=`r)BFb0i8Owc%QYPtb>M2)?e8h|)fCHt<2jZ<M+JSduCx9tY1BH^{WyYy1pDhm2l#;kFhq;%U&S;P;YAq{MFPVwOEq${8)_aiUmfIF(yTF4Ftu8FAVjkF*#@j@(aKpa;OR0Jxpm&Bs0Cbzri6V`%6?=srMO9Dh(U;TnKIQ!ckkAVRh8a$pZM75_n0;@6N;4BaOiXw~^QTOik`|EQlMK6qcCtdNJ2KVGwZ)RFxfraY{!r)LeQgaC?8Gwqycx1_x<zZ|-v4}gFh;GyP1oqxzS56@61Kn>90_DchutcK%G>;dfeIh`V+rM9G3^q5s|MfZvuaD8$6arC@9FW)_m)<zDq&9~!DFm+YXF)E1C%qjr7t#$14k}S*OXV3vR8kp$5KzXU}asVDEkUjNt>su-^J7{8f#{Otzkjv(ubX9)^NWXL*dvD=>4TJM(fA(10Kso5c*aMrJ6|#7OTKx?HzD9c8aF?Gr==?pOHvfphO#3t;<DlpEoS*1Wsz)XO5jY(aOJvq3r3oH>2pH0G{_DW$!f4?}<)LGPX$s8X(;t!~OpsLnCLB?b#<#>p|MB(xJGB1-?&LFr6Hlea+cQnOE>aHI3|cx~`s#hxiUyI6Ql5eRn$Y=MfP)r?!;go2rHhYasQ~<vr%5XM(|}$#&Iju1_kNB0c|=UQx(Q7SzH3l|%^QU#x9#JJYRcEqFd!TIUX3WDSDZ;&z_Qhugs}p<R94Rx9z&rB7^7gmx8T3GyKp<Ab@B$-*wb?t7#&loKSW%MmouCzxy>Q}NRu{VFzlr1x1@A&uTfgU^h<)=nMHiez#jMMtdRrU2%7>mZ6iE%*60@$9B+d8(Z_-o%>S0H!c=9;-7m1$AAb&BA3xfgRLe&i66AN%+1L!d>?RC^bXHet`7O)CHP^SSokn@&O&~b$5e7CtWxUML-{k$|T`5pxXdBC=A%sSrpJ<R7&dpR%&Pl$$MX|NL7|`T)iy-br#~#`*D2OM?lKdV;BpkT+&$^NPv^}q4csMG6as-9^?1VyGLmrZ!kY0fZEA03*H1b{lt#FvT;qZZm!HXoP*O`j<YS{bfKe%A5ezmi=2nEjn1t8jK7H$9fFODQ+Bgie_^q1!~U;t!^H^wgW>j4VJbXNyH9*`rF%&e5k*vjqDOL&V(<R?x&l0ENvt~y7$DI`hnI|)?eE|tQDB(56a!Ch{KSrZkbT4G*rw4wlrXR3Ls9q-0mtxJ~XSJZru=~l=I3-;`o*#f_uUi?9l2?p-5$r8P>L<7&nSB$Zz#lf2J@m{{ZTEj8nWD+UL#Z4fZLiWzPtZil;n@uRod`+DDz7?OG@xwObCuZ0@0VZ~pDmqPxn^fCH=HE1nalcGMZ=`|-jG^^Nrv$73<2P0BMu4tYBpzxz1sZt;qB+By+BS2>H&Hul$5$GKT3LrK|E;N^M-Zk2%x?6lL`KpfnaisbCF^O|3yyu={3<W<mDNER`vqGeLJ8KLnxqZ6syr~XwI*^^HtQncWC<r$!aWpLl<~ROUBeP6^TPF9T_qT|tD1(+9tjp_G|3PJP!8tgqL$+m9C_8~BDYBN>dtHlS?Y7H1S%cw>Stbe6;pyTNfR@FicXXh&pGXCxK+*kYrhSz24C@N2-4%#<kK0j-!|tgn>a&Kqf#b?6m`(L5a!L;{Hl|$eI(Qw1O`$N#j9E`46$&__Z*44?XYIROz*M^mw2_HQ(K5;qiJC5H1ipN>%I!)!;L*>6UD^yIkT7CH+38IQbWO~t!k!J>2rCt>giSYNSp@592#(uX4CpGXrF5nfXY1Xm;n*O1>CN%2?m+$3hyG9ry3-pT081?{^>QrFJ*g9Gksi_U+_x5tSMO)z&@ltJtsL#_6Z0&lJ)wWGwWu`qFZQ81Q^W$U~^D)YtsPQd=HK4?sh<_9|}C-FMOmFOPnRQL>Gk*;?50nSt}4%JQjC_^qF$>LlTU4RWuCVTiRCd6ONdq0xZr;UJcoD#RB%wwl0;llObXHr;S1QdX~YYhLJw7YK!zysxrTpx+j-1II@Tj1SCh*cCLh541Br<>8JV&X*7gI-F%(G%NA0qtYZR=^GTm+lVyP`Tag(|Zd?oZ{AD;~l<nC<%zZ1K6d)D&Xuvxue(X5E-*_tr?{gX;-exun2pCwjQ0zyf$sRsTKC~fV#SRodCUJo@_i2_nwO<V-;A7O_m|-z+B`;_V%_tu~Oi8g**-3EW9MiTC#@a#-68h;flu@;CFhfJaa2skB(ul1;n2RcpF2L8jW-TIyAXB?y&DmrozVD_us6>-CfE0*->M^}`6p;4Gh~JK6%qL6w#AB>WDy>}P%X-4*sHgIXE;Weo-T^D`U%S2h8SgcRZ)Fl+Fn5=pW6QZN4uXK<vu{`FidKvr5^-!^Y66T%JRG6?fx(4_)%!_i^pEudX;Jp`R~zf6Z!jf<u?8>w-^2=vzagz4Q0!VN9`}GO3xYe|vbTy}lG6VLK*M-lMZ(CjGCW+oruC1gdG3yT*ki!Hik4_zzA;gS?KLu2?KSUO?G)kEUDR6;nw(^i4&|>QJ@vw%5=*|E)@i3{N6!Vp4viz_yu!=(h=}$csR5S$cERHn{R?WFg@8?duH&d|Iv**FH?hnnnaTxu4Kyov3&)n?9!n=Zxh?r-J<3AU+AYLryW#!bf#w-a$#}ozKj1Wk=*KQIvZt<~9QJ`D6hlzyV6<lTfiu|EGURI#&KH}BDCA!*j(-q?O)UUmoZ2d{x4nq|^|Np(-fTc{Wn%?fTFCGU|2uH@0F`@bDA)3uh)2wi()oWOjfP0j5Cq06-~DA#C#^~2@Z2NraT2&zNR_<w3$SdKHJ*JzXL3eW&Ls@$0n>t$hgdA|u5y|eS;z)8ako!j&`0yCZ>AhQ2Ym?;H<9V2Qj+ZhF)(92PbGPq(q1%?$iy7LOODhY4VLx?3%i%I%3d9*7ny&6aO#qxuUuN&7{@+}I#dN<QDxgzE+~<}U3FBd;(jDnb2x9uMaXi&YuF4xS5i{v(Df+auiIaX97z=<4zELM=y+{qdiBH$UID8i>9wkIiCICu9tl$QAZS`7+?R68SayTg+3O0L#Jq?9UqAM|gCu$X$n>+qHNJ03>88}Xf>uLqcS?e?vRa?CP#KBYShsOL97Nn#qpiR2=QSuTx9^;uV)1vidV)$gc)Yd{h}Je=p1RfUaU(SoKY#hWhPb2~Hz{StOE{N6Rn8%8No9=hmFigX*IJ{c6zV#D+5C#kqJinA!0G2!!D@1x7zI&db(AKjXmp+!hF)i~UL=;8KGDb0k!ZzjO;Ke`qnQ7y=MufAo;abL0%6^h17|f5Wa_>9^}m^a2J~Z(Qnh@O?4dM23HvUJYQAn+EVZfJ-GX~-qbMbU<Fi9JUOk)~8JM?JHi+EFo9Bpcr^|BJmn&-q^K`B?$X8g{7EjTGUpQpdDeSn)8*S&LY@1|+Z}Y>GoIAPhg&L{Bp+*}k<mNo6wQ4lOew)+Fe_{e$5I^bC_e)G8IF|nsaVptcurVN`(WgN_rCo2EAalLq*I0VY_2YvzR%z8&OR;2;Q;y5ecS`~&1RT2#vpTy~QZ%pJ%L^t-sfe6Q4yw3uC~JU-XjvkniKgjd&j1wpFvc_xKu`KE2%jJEjL;2nEM6(%gP4?OtCMwURcUD^d^+omBZ9aDR5@_-AOuC2n<hK&z3739`o~JE$qe8d7Ut2S2Rjd5+`%hiyVA2^L|+sU+w5EtvVpl4uj>3kuL0&MVo=W7n16^4@2Jl+c}mMghc;={{>9VBVdYqfTY-E8I>ys5mSkl<=RJF!Cmf8q<d@L{vNVIo1jbOyK0@Vs1I}l={u53h$upV>a9>8yq-|;oh5r1pIfv1H&k*@-(5AL;Jk64*WUu5H6PhPkH5}ee^!s85gVD$zFR+x$vL$z(1t8Ovf6@v|-Yj1wr&Uc{;$XqDn*kxwu|58CD;)?~XkCu=zKbuV9Z$Fei~QOg79d;<=87_-#9P`16ZDvVZJ7HN?Uo8A*J4&jzIVm+vLtI2M6l*aCnCi&;0iDF6S4`8r8+H&Q!Q2{gBoI>H(d0bWJjU+ahZ8FH3gwjq>XJcJ_f0fErR%%@%E5sQ8!a2_dvTN5h8q!5%SUAO5&VT*!qM%&G{6Nv$o~|YQR7Afm*kzmk=7+n~;Th-geXdX$E*D{xZxou|#h`+HhUTp4UR!DzY=-2(;0~H_LCD*Q=p<YEx+3(pV}t@vx``RV|r^r5*m%0JJ!2aE~lBe*(c}74n{kee@Pf-{=3zCz~c6+xUlpkksSwMEt$TH3f}I4h^XmY7&GZYSBTCZ`&WdAaNp3h>dGLpa7T1Ys&QtMLp1i8SFRHk4M}M&<&ZCWE-mEP<45NF96JhbQYI{R_A7+D?8~o5P4Y(e9>JKtxzM>3VJgFKYeS0z>bgA{1ehDh8?Q@8N9(#64}7a;t!ZN?2wepDGYI0uu?7hoz07ZZY7DpT$L#AA6GamvgBvQ4jszv34Vi0$4*!s@@0yF^dgC=4mnV1oZ$oc4_DEbS8E14I$t!WP3yeLjL_}p<&;BfjFA3zYO<^mKnOHkK{os`HM%)7;;}G5Zpl*ID)ZgAXJU!yXqX4cd67O_23e+#X3kHI<8E&HPceDJ9?Q~z@Hz&KQExU*EZx-=aYf*8G^lxcjF<>i!z{#T!f3z{b^gXUAK*=97_3G+Ufr}C4H$GkV~d6!e9`(0_gSU>@r_C*elY&p$!yBlF#+V&YB-3E9AtZN_~{AH<BAV!A4S^?$6C$vh4w(2t3R!zAt_Z|nD;IYOJj8mT#R=dKgM`b{3JpaHPx+=4mR)L@jD6iznZY2a%_^{(8nrUNACxU$a^5_JD8MB=R;})tRKv3>hnqaDtp)4*bo0LmC@{jU`ks)gylEpfeFR0G6mBH^sEbtU&REIJTKf;Li4ma6Cd=?{{*rK?+Q4_A60$mSS35ElZl9O(xc~5*Rt$HpxiM!cFE!dgnV32<#31@ZNStY41uvDegqKUT|CJ_lo&{)5JwP6;+}74&ZS<M=ufo|7h&L}Lbg0@pzqQ4SgT5I%T3TEf~$DZXQTAk4MZkqGYBsd`dzw1C_4m`?5t65d^w$6n8>Bk{%8PEoPg5|2NFPHt`BDI45qm%Q7=E=6kz;(n(obca_CiT6<^b?f*cfjdef1U7StEgazB?M*liWm+$q}CDnOfA^Y_(^L1s(pj3<%qPq)C<P2Q8VeFdy=j_g;}5d$6o#b;vyS!lOXZVEND>9s2xuH>itT1AZD`y$bf60>5C)>w|LN^b-Ur-#TbTX92UnyPxuoHAQd02mmR>AYe;m^&xXp}x)Ws!^V&itHnvwpOt5DY_fS_t>B8h%7MN9U%Z%EBv;}pU0FBvxELWD?>PW4)Fi!YRM>iM9>g0%k;ofPYism{GQ4+u@EE2LUYX;pMU6i!b0=i&qpH*I;vct@dCcNhekM^(Sh-Ar)|T`(tkUpM2Gm>-Gs?#P*L7|@;RV%2~n1${`f4G4^IqrMyw3E2ISyDwL#9>Z27H}CXKqR@!IdMWITW7Pd<%*C51_i!J_Fj8{s6Vl2P#{-uC)-F;!;JJ&uQh@+5sB&G2ecfdM{es=>YjP#6pxyo0h<8Z_N4+wme<#+ZU0RSiraNyEL3oN8L%ls`_wpLhaYB?mb`_T|0b>rR807v!qOw-jZl!@R9MHzC0YoAC#hvJS(HAuK<kE`eU_Fge2o!H1VfLTCrtf2+SH3rBB^*$haL9a$KWI!4NAn)FnLF1G55a^+ndeT*%sM3lNfm<z`{wd8hiExx&}+q@vq)dyZybS>EPq}3co(&nF&E4=I)5|o9Ek~7p(X+IaVbH2m@@Agtq^pK!&%p4E6j544_`YVcv535=iCV`UjuYq*GKrXigs{Iv5QmZV$guIq%i+INsXSm%AUnD>NaFlu7WD8d3`MD+>A_)kfsXSR#$u>}5g|N}5wbbHY-CN6dk0=Dvo9DWtV!?=bY34AXqD{A}i8B|I$RR)A)EAERnK*Zyn8O?I>G}h@A!*mMM1Xw|ab;mOqmvnyTpPvW%zH{@$Bz|HI{RtaBeI)sm^~+{Rex^!J%Dx@e+lkl9j4-ZT1UtSeEtH8%3N|*=MB2ejMK7vV*Qk360;nQ&Cd{F^RF#O9CkbE)NL?T&Co8qc&w=b;_S)|R|hhi5}A*@F6ir~-uG!|jUBu=!w|*Kwg7NL2Iga^oNuZ5ZteM3OH7DYgN~5eU#*%U^A9h3zR$)-GfDBA$tVkW%sQs%M(WY|9yhW>UA!K_FRc)PG<kc#7SYuG{-7CKeQGq>(3=}4ZdF}?o@rY-t?#!25A$ETx8?LDCavSoes^Q*C*pf?G<qq?{uyrw@%cq?2-l>ek4V-Vm^#V(C7CVdz>jR!6FX#;T9jE-yuhd6C@(3te+QhR`FlWGOSM$;)s6!BHq7)L;U;t-9#=xd1(ef5mX?mn;jB8Zw5V!auq@^|<CAKCVJ?XK5VTEO`<k1fK*l*4BU|@SrKbuj`v-9N86DTvqY08om(oC>1Q_SF7-(78;gi`Gg-LM*2?g~Eu7Wb^Zv6&{WKDJvslbT?ZIestZ{-r3!Kh(QX78PFnzVZWQ*PD1n?$b<jI0OB$Fd@WJF}4vb*0<&V&+X0T*xfA#8ZcGw{qg5sRt%)Y3JO*;2={WTy|{H%@!xGnJ5~$g$MOuZ~wu~_k<wbdyRoW3uYt3Yu?I4af8-~EXR)4@MGKB{lYN9Q1i6Zk?Gydh)nZ))}h$EvP{YI=r~b}>f0gE&NmQV_MS9D&|#gb5ODI&ls`Ag7hF3hU^*0`)=-TbKnjW4E%CLLiR<fm7;X)ZP1#74X<VbD(Q86;$&IVYTOMj+i_8Sq@Km%y2_ZHid@BO=Cj(TaTrbHt_CuxLF@5TwtR<YkVYWsnQwlCVrKq9^GB{!ldNin>-=N0^2Sa)TAfi=kRAZ|&=$0CmYg)&ADODZlR+5ftUGP{aho=q92AIu5hL>#T5qQ@E=weNd-S5l@q{QDj3mQjS(<C@TjDkcEH82V4uY#8ZN0!ZDY=#F5>1P9L$T?Pn1`#ncRzn%!8IJB~_ibW~2(cXXs4qYcCQX1(&XcHRo9Cm5mSrICuij1z38r<K>J6Uso4~9|vslSqOoF(pub!YH3#tmLEuU*AnAb!qP;}rJky<o!l=875@u<D4RSwHLFhagy)y+|krnB&x&zK)x@-|0qBv25F%q*NC&C)}+;VnDCp^qK4!f+)iANwmc#WZYl&U?V6YKz{DL73`iZMV-XG@vb_kq`LM`N470LZGO-Ij_4j?2q7n*A6)qkTLWhDRq9tt85+w%x5B-OK|dx9|W0po#Bb%_#P+sr&r@IKQ*jVH)1UJd3KlyNV2eXV1aX82Lp=XKI5cD(brQN0&m1%*>~&J)~YhE{_*>y4{@0f3p#GNfrkniXj(l3wCB{VteLQouDVgGkpn9?31^lxy!eQ(1botL`zVGu_Nj)<t=GcK4NU<^#}PPF1VV#Rd(r2)09RAX^f}lSCQ=+0uqPiI#vDMu4Cnkp7#stvVi;+EK{T%FE8d38)}56E?#JYRF<Qzz{XJqJw%>ix3}LMg<T`YmMUHGl7FU=bnhZl66R@;ok9|A_*v>KXv1;*aJNS2k_dAFh`=!8>8|Jb&40~1r=YmfSLys|G*D5(H+=pft{HtlJ>Bw+ah6P%I?Fm?(5DXa(JhSCAunm#2!}dp{X-2XazD*=8!c^$PIPF5#O~V}tlNxwcw3JB%i+t4kA?)K7QqP(|aWp|5Cr87ysg$Nb=(&dCyAxf~{Y*g!kQrm`n^&}4nuN>{WBd3;lTrx#{}yyKQTN3a`muLry9Xfyr}66R9~OWn_NW6a!~A27NZeE-c(`7>GNDQoMHU{IWL64hY;>iUHO{w0&^43|0)ZLPznEhJ7lLf$lzMom;HNxT1P0bOGMX0u!bl2P8Z385JFer&?2kCmPz;up_oif^D4&<RLNB7V@)#rY2+X2UQa@BH;~%v9_yj4K39VI;dMLfyPVzITxez(JEbDbLHy8-p^LM|5Y`1X60i$$$_R%L4&jk}<Ij#@_><Ua6j%a<nam`23U~$bO?=#deGh)p4U}f2SsE*OXHOprJUI2AQ$@8U`RA?V&-}9m=JvhQiFJ;lh>>SZZHTJSOJ>AK+N|GhecZP1v_@)YQ1%OM_AaSzw>(V;wH-(tj&UaWG+|vRi1Qp0E;S32l+Zg{6AF1nSA{AvnDYAIQ7V8pbSC*vS@8w7cz_^^s+-0|CY9rHc?I1{fS91EmWefzA7!ZI-D+_sMkSrQV@wWAo+7>^2XdlEpHh>KO+&O>(B|;(sa=Ya+4R>lrNt_S5C>^{IdJDY%cB));rLf9g>0^oRz~&LA)P`-~(7k-YOUQ;taL&Z`)P4b*+uL!I!s2*5J9^s%p8H)kU}9K4ZIr&7(z*wLT~*{%wxPjgBYWwcb(ED*%8}H`U3j>ZE(4|Fh_U1!WXXapCDfFI^6E(y%+OK#bK*LjngHGtJ8(XMzFH@XPEyC7tH(zW31~>f^M;W5RE&H~aOXA@SK&DLVs5|&Sd)MT&M)-WVi&NNolZF6@Fd}pXL%wIBqdk>8)}C4!0t(Xw26=~a{$tgx;aWuf|W|U`Y^PJ&|XpST%mHI|D9E&$WN}PQXAy1(w+bg@fOGk^ib*$i-&=Pc9s6xdwa3eE$>RKUmK>yz`2N!ez85J2?JmDiYKY1%f=iXwtK+!wJ#6W8*{^FL5ysZ*D~zW-O-8q^#&g;*#j^kAT&n$zOV{lHJqg&q+p+`VH7kGc`MoiC`N%zEY~3wvmBw-t6C>#MGpq5&QSlSQVWyWsz@!!QHaNvfew}?=`P4q^E6WPDQx7wPLc9#LcKP18$vhAho5vr*pu@Bw4=WQU8}z!)`*)SQ=o}iChgH9C_bJzrsc-M)4oD|^#$dsNO2K<h0u<RpWCpKz)11BeftPJlHWbaQf~KkZcaBdI0w+@lgOxEX>n^9!yT=EsDRg$zEo^QG>9h=WpVAyDgcEX6G~$t<W4(%=qzvu?1|-JVaVK$I18bz6)`MB$kJlfsV{9J!8(tBhmARnLw#lL03T@c|H0($&qo09?gBD*l>VSX(h6J?bxV`~l8)zubnTps`gBmrfDgV5kQJya9+9y&af|jJ_+3Awu-#eSiEn|4{{TL$kZ=!+xCcQH#;%NUsLv))GM%kPq}VaGK%L1^1_AUvy~;cz=PYNE8#9=Dk46zxDjOq0ONA$d+$f$BBgcZx?6oN!$azS9Xe0*d#`}Kz{F5BBsyfIg%z+sQ<N8t;2YSux#PM6_b5Nf}H-;R|bsot2uP!;9iyRZ8iv&NgF$$>(dndPD^AS7r<Nz0PB9dCrqc)TRBS2YPJ=X0ei^Huj)mc<EMB9`pCzH4*yL&$}7Y0EogtNfG9Bx|RL{Q>+yD>DmI&V{9g-hnE#ZB6f<g!<~cmSbV=};mmRl_bEV4&4kT|m0)uD~uJ3p{L}z>~_m0o&@?#0i#(gpF{$ROk8(N)0?IVFV|^OZvL4d6;$g{bQy`gL7xY+}^6h?%SbM%nz}ibSJW-NC+?&MI<|*M4H5Wr2{gaXPjyfkgcwWa3@0Y4}4qg!}v;T9VDbk9)v>;-c+uen(p_;yOjvd`t;;`jBXS#>$H<O%3&9iwx8j)@VcWor_vaX36TG?ZF~FKBBSR`1#CWBbxWuTiJ8o2j>36_=7tIeLYw2MaSJ7N_>|}B+@N-8aOb6O|MqNYD-0zwmJl<rDke2ybTJ{0BH_j;hsd6@CtExK&C$AzNH!J1M^H{#i;}2>@YO*<9*wP<V#jItxP7E>4ZCi9=u7%Zn&NxZJUZ83hPZxG4gmukhYHq>g(IwZurV}nrya)5S12=Jh0wGG45Re2abX=U?3~h>*8u<sMuIp@=hq?GOwTibhl*eD{pTI{TSYR;Qxm~{5rAc|qDKL?MNturBx@=@DU8AJn}8ewpJoJ8WUwd&9d;P&GoQqz`DAH)I=MJEb(07;iYuhQ1p+zZ(Ozs49i;6*aGay&>OtfWpycQ}#?JI0$25;}P(4$kY!zTKziF7lph4-Z82tL)7#Uq6E~}E5#)WL55cSKIK=z<ChX88YwDVm0m`hi*4VdkOM(rMC2@M$*gWDjFQ`>YFv8ilPiJvSVM#~KDaav(mq(0*MF{!xA@A`alJpw&W1R3My6V{G0MSKP}6q)1X#v_lD+OGKWAp+Npd;Hy!|2R5w^a#H@VM%Rl*c&PY{->Lw(S+q99d$z?QFyqgZ&2QzzAScNSjK?R*pdNhzzCK;LZ8EjDRGv8bYd&y_H{j)!kj(<eoAHiQ@**{A{_g+8mFX{s)=k#uFTh~Q=g>={2wTwKISqyh1j)d%fjm}CytXuv~(3^jrUk#+^%gvz)mR4g~S&}^yL>fZsm7X0U%<&mJICAPY}i+T*2?sT0<b@G1Dmn`3&H7e}p8RmiGClEOnlBMOsn_RYp<2rgIVk|FvPC7^#-@vNi7B1!)@pn5kZh`_E~<&7k@Tlr<j9AkQBYVFC38J%M|1#McZLh2HK1>HB5#7I`%L-lKFRq<g{H4=r!V?3R|Iv^2SX_j%$8%3{0Id`1)}8nu>nf)+E<558Scm<FB``|r}_g6e8owtSZY5v2EZW^^H&PsE;%OHutbFW^RuQ$)tTJbU?lu54d8$<f9^VYAlt!G`FWwc|%h;55>PA@a%|eJS*g{uQuD<LzGB%+Kw?0HT%bp^@}`g=FGGMtv%_TuklW4;YS~vE?|aG7I0=TVZ{Ny>HjJ_{?CO9LDyFC*QZcAzPiqq0ZIgFbn?pC6^#;c|aW)1b|DWOz4?WT5>U;ljSDfkXe64hvKYR`FSW7LN941gNX;yQ7vC_hMpHs)34;cPB>|-^<{T86xt}rjum)19YHaW&60;1$qw5>DBTLE09Ih5UsnCU0e|gLtw4?17{*l``V3sfHC++b!&?P*&J~5#+`dWXLNXvf?kHab;6!oQ;pOUx4xA=YRRK+fde{sgf(xYX)44JKN)euj0_o^q*;5#2O7W<A;RV{LjUzYhoi`TzkgII)8DIxi$Ho8VD5#%xdXt#}@}BzSSHsTw7cF{X`HOO>D4uh&geO=}jxe{CU^z~K3&1Al?pQ2FMW6zNw`%cTp%)kP!FvDI!ifn56n5))Z*TeKWR9Bu@1X>33*z=>M7D4!28bPj8Mz!mDJo)Uxb9_}{z?XKuo5opna7$OtV4F&g&V7Zttqr_E%^7M?{UZ?-AQH*x0S*ZDcD;B@M#aBYaSDA4+&0B*qVPKvaRpvdASX_lGwG$M9NR^T@DcOhFp7*H9!jYAe(2t3R9|jMj(tMs663J-W+r&)+(%nIb>2yT=zcQ?3k>9Mi|acwjisgn^kD1Nx4Q5SIl0d40Q5yfwzcn<*{&IEpz-fdPjL7yo`u`gzN#{M;x^dn`}E;DUv?%k^K|z2UB%)6za1`!$ECVr2yn@lC4}z7>@*R7&PLf^f^z@9Ixx5tNAqA<=U<T>f0dRWVMQ%2XL_*;tab#;>AJm%`y|B^zLmOlcr!_kk+Kd%CRgQPi=Hf!=99kBB2(o5P{My=<21;%p2D=WxASMg0!pGa=CVGRX52`DuPpZ-cJ6&XdA6II*(Z|Zp-Z=78`X7%RHTeRcBv%G)j_hFug#U5P&!W0mvkTVn^oEdT(KmhrofHx%*1YVOySEY|jE2VgJZ9>xgwz?K;_!F)%E?1bK5+jSkOmWw#UHRp)I4Bvcb_P{h+Wcb7u*32_3Z2+%dLFyWzbCU&N3&2v5t*jg82?~cVyG3YW&^suS|Bn(1LHxs3a3j|$>SKuPUZl`KrlQQ+HJ^JY5Z~l@wv!;apS;ZM0(%e{|ZHZgY$lNKOpCOso;_<d>q{U0AU~w%_aAKnjiOWRjNto)Ye7;K2yHjEN6@9z^CdY<PJJ@wIfkb*hezG`Ppbnn&5xe>770ymXJr^*&_X9UJmd1**?;H&S>Us=yX<pj~x^|L`ie-4{GF03g$cFUL;=GR0c=Q{pN)i>Sq))8{%HTTFsjA?2ti^6a_*&&8Y6J-McFzty@JgLVpe#4)`1l6<GXTUxS?>SABNh&OTugafXD_WIC_uNqh!c75gyeIsVf4U8X}D$?!(ULNv1eErq}e?Fb6hMGI8;|WQ+xsHdyyh9T6Xk{1ic4$FMN1K0JbCp8783|?)_l>qJX#)=FUUqAH~afa|S)ilb_p4gebD*Ud|EIzVr@%<}{~+lPLOptJbc*Jb)ErzDDsa1upEbg63_j=WFU=R#V{_6h*J#e`AW_SWKg`q4&iz(5(iMq0_aSYFJal@w;g_VWMVj;{fmhggPP2nyZfy--&adBof+Rq7Oms_T0p=L2i<ld?1zjto@%2VY71=RY-ona>a72?fNTcA(uF#&CoT(?<ay^64rlJ*Q#e>jSDx3w=y|vtH?6o06QR}XX$~bkDQ_MCmG+lAC!r?i{#hZlo>WDku1=(K>)GWQl{=qenjw()ui7RlhRBI7V5Quv_Vzr%;W_0!m99~XM>!Omes$wmF9zB;{&W}4id;g`;kHILYDx&_mfiWAhn+bb7uTK+{%RmLxIn-DW8O+1n$3L{AdC9Zz0=@E+z%_&h`{$&?Nih7E)m#LsWHpcCz1x&JM6%rkD4Ng7zv+u@izfXqV!JH8UKvdozLR5L+COkgW}i-|K$n)bkwd6J+Ce9y>da+*d+BUXzAoq1$Cj`Pp_p@V~8TJAzIj2@T(Op1U15f;d8$#`xK#Q5ZJ_Jzyi6YtCntMq(ug8-b<3?i6b@WormtpH@twmFa4?J%fO`Jf(Gmc&<@%yex@S;Xg>KRzWZ0Rcq#ID5IZ`HlXVHkunofUu^Lh{6rs<E+5PBV6wOgWi}FE`o(;9wPizu153_V(+LT+v)NS=Iv@8hh1kW?rj1G@WW?-xgy07pg{W7h+)q8B62MtckbX)ON4I5!JF^?6U2bHAB@O-2T8O5zygijehj25#)ux_Mm;Oz}+7(pnV|{KQ#k;Xn{5nyoDaZLC9O4b@BwDjPvwzA=H=qMzJOxaf#a~!)(3?*nQst|>#b>Ew6hhS2b|CR>fqb~QX2@Y)?6hcNi(v%F3KtTOgMy_uXjE+*DwLRzk0rH*8-afQO~^TC86MoYS>%9{Q<%8Bnid~Y)MP_$y~(v6>-`;y3kPlGJ%O``VX6~<U!iYv6z*1-r9h2)06c*9U#%Rpm}p~Ep4;_!Y;^v$!HY#0>rV1rwQzWyrCVn%+-ZKP)a+<#QCYEAS@1Iv=YXAKx%00VV9`~Cubu;&b2I<L=aBup10R|2X$0G%|L%5HY9{qag#!v-LS@>~7pq@~pTVh!;q(uWgz>ufVcDObJg}~4K}1e)H0*!^_l+w=GHRLygh5`FpdZd$^?jAty?l{8UhwF#pwf%J9ux3$z{gM>)CH71!ryxUQJ6x@)A!)LX&w-%;*Ax#4;ff;YvV?o-4?gQA!KB{aB6*YE<;w^u@qd=nu8ZK5mV|&yxo<qww`YITV+p0qr5C&nO;GHR({zm)Bm@ZHWj4DZXXF0?Ks(MYSGUS`@_X?DI~ioJw#poIwHf84e@G;gKpB;jl+ohWSk%<Uq;8!vBPkiR+-fP_mXWjWxl0$<}_Md4OLk6OyLw27Wn|A247gYa88u#+{JV(>U4f++bVJAK^V}<X6;33eMH5P;z<tT<+8E@dxVQ%b|e8mJsaqhYAY<$`NcjDasQ|f|DkX2feI8LwEPe@DBCY`^e%Y-*89(&1=<`mjJnVhybu+f(MNVzP7e+p15;2FAXk#D14LV=B1*Yq%~{MCV$&5T86vVv>4Ap)0PyVve*j-f_)*W+=A8alAn4jb-oY@+9~?_Y8VhQH8oRdZH|!%3|FR7vfcc<;fgUj!TfMBhNKax@%(Jg^Yc%8VcF}4}%k|w(3fV+z1r;4h!zbU@AlNX#D@3pl%UB%m?}TjSQ+XBhL6y0pnQ9?><5pPb;h2=x(I(?bg&rW8uf|O*pc?X#kG~@<)y_YO#+nzHQvMxW<*{QfFTeia2(ENbY8(KMv<qT&VaL0o6pHEMh;F${E$)I;D)BOiU#K@k>#GB?%mvZ~5L`Xv;3E+Gsj-7IbsK-0!&OH47Dod6_Zb#Tw^7~g0z?gnFXSyzjx}bC%r*8!cU@nszAQgvguA4}$2#U0d;ztbNGSUG_(keuHLBrC<(R%dZhFF!5|r}YcA?>mvX^uqM=PFB-1~k@>NSi&({>!a;mC+wb?$>T`%SRCUrU#^<s^>RtHI}~=xuLDh1qH9k>L>+N0l){3%BC+qg4A&V>@vsRmJ44G6x3@Vb!3j!Y+Vn1&uH8%$**rDhP`?MNF|^sOD9j?5XBBMHqsjT})_qRBU~Qsjq5^MNl%)Yi+2_FxM}gj9NlUQ(%K=o))KdnOuP%?jSR!DHCNy+r_RONO)zQB7RDHPt=Zv&(kW`6ThogJr;0aM}Y0xSLgLS^(aKtt0JT#*NCzzheF{;e}`3Qb+3i?A5L%Dkv!iV1YwL#tyLFNcOM5><pP{ffxWHAU8sfjLKn~rU?fo=(=EATuhZ{)z+_Zn@B%g-23wULUF>oQ!8FJ^x0)$u@4<G&4;9<ji4r<aze4Qq&1IRK)<QY$qkaKrLCIF>Lw4h5rI;h&heG*AIo_3XbG8I`{Q&zZ?pLy}&-q%3SwnL9FBn*<kFxetLv!54b>VUkD<j*>yRkF;60Y1I5WbUxe=R!xr~R)Y>%k>e$uof!x$1tuUni+3Q_s_i*_Q4akzEnEeh>YEQsG=B-FC_AaL~J98SX2>wcweAlcnD${KpSv&<s92*hV8UEI-{iZ_sC!4!y54Cq|7;B_p}^RC!_*s+@=u-;kF@)7xVVc<fOL|L|`Zr-OPSo8(u<JD~t|lgNVbeC6oH*6Bz@@vpO6@#<@#H*w0UHl$!jU;1okZp^1xqalxx>-rgQbLSv8S8xD!9-$n;m4mw%WaNvLzmrV1u!nr~u?#?*qu4jtkfl|YZF+AOi>_M+4h%Lk7smjHw(Anp_bpp|vvFw&4kK@hjoFB$p7}j`OS57#;zn;TXXvA`cGm`erG6j<SF8js3hbIQd&!q8k*r!OBK0H$y+a}wlncsTYe+f82||3W&~OBzln%+(k-VOz&s&#q|L}EaMiWh`fcrOs5zsCm#<oU{>d>K2yk~%w63jFFEn*!lbQp3sK4fDW|26n}tmEsZk*W1H80c(7fB@tU$mP(qayj89yDh>_=1Ge#)<UBVb;jFfzWw*UBx5Xh)K8qjg|t+@?s&7;X1^PL^N31~5{yU}S8%yNke^Z@zRhE&_i(J2@NR~RLcHJ_BHQha0pCvs28xwI2igE7wJ=Y_kHjch=6!V-ms1|JhThPBb<#ijPT!6@N)+@U_bim1?=C()=zzv71s2o=x*dOi@>DPA{ZkaqIV{~m`k96A;hYGnhv>#LzukWDhnc!--D<y&=JY=LU;QX9@L|`iO{^VEyj<(Mc-(7XiZe-t=JF4qt2qJXevj80L-ce&4=Aom2_zVB6#9yAeL!tKr=Xr)2n&ZvfQveT^iqvGmWM6Xkfnr1S2wErG0KiZji%2f`{>51ih(O_L`5LE1u>Q)^qR;3G{-x-2(zB+05RovA1?oocc<myh-k2Sxf{OOowQe*HIBe86@`WLA$=w<G*(xdRKq++ilAjfKe)A6x9ckcy9}CJM?ifh7DKNkIv;|hZ7Q|3ZY$xkzL+qj_tREWO_4+UGPtns{F(JhjC%s$3;dN8BDw_VB=K5DsYqYZGH4#YB=KF!PrZwBP)uJL_+pqvp!mK_+PW<U=v;U)Cjxuz|CM+gxwlrS3Q|6Nuhha-{0yn~CZ=QI=_>X7+%|?HEOf(5SRAFj00Ha-X#hBn=_Y7Ilw?rOy~$E>5!e(wOa?IR9VdqQdXu>6!7Q|visKLGK$$J6t5Y8N-F3`}32+Q%9(+{v;q=162@3E@_&GdS)diqIUn~r9(>wp_xY)U}rV2LuT9}&m!cm?38;yWNSWsUjz8Io08kif=g=}?Y5ks!?(+iiA+bK=iM)Q-}4=cPyCT(b0xg%J5;EM;h7NrDN=R6leC%c#6k9oT>!Lp5<_P{inP(_Ewiqw4;g%4c4*pdTKB0beMtPMgp&<HmzAMPl4!Z#9R*rQ46`m*q4G4ZeJb9GGt?p~uKr@3Uf&`bl=pKrG4t*)~A{?xrrHSsZ75_tlpH9i`2D^2rOW4Yzs`j9oZk^;YNwzTc>Ufl-akFCm{?p4{a52?DdT#&qf-;Q3fZ*;j`mg<AKxsZF?PW9<aRsHJe9;A+&&3;C|RA>@Y&D>kR|McLxCNspJ$f~-MCxAMxo}K2OF77vurj4VTwZ<zU(bUV{)ExlMqCO+xTOvqqF!dt*0||Nvd%$LKj{KC@IlT0>tF7zaIKL1(!IcYKa;9d$SGQGBS(zDhTz8YOA|!%iu;aF-pmKX4ZzN2wxQ@(=9{9AvfAXreJ%NuQHNcd?i9u*7@W!PZecrr$RcPjug`m{pxJpMq;k|&u1`-zqOTWQGrIrn4$^YH}{oLf~DK}Jar~p=<*RF>=h*@21$_+IT9my7JO)NDg>il7`niA*?sVQvA!p;$EikeG;n}tt~s~|`S*bWZ8*oOtq;4=Y9^b1=+jIsIYUaY=*so7CYsgikU2{EP}`sBRKQd2LyzFU8cqJCdip`MiyGH0Cn+orDzR?gT-Ewqaz<S)o}U9d>ZaEj0HhdAj|l88xG_u$%-Qh^X*x%IBWke!0%@@778i=RN_nyg-E6|cAN5)u|Bs3VRboe@odu704;YR;OewfqaNP^LWdH?;lE)35Xe<ZgwTM|3nEN7^cqP=u!91oT>*GODyaG4*di!^l-j=aOu={_o4l+xV0}K@8M303T{2u;|dX2tbbpaVsAkUc}?8yi8}TRwTu_qR!cJG28~Kh`KDq2C@;<iPrY!z>AR_z@|W@972$S`lf1^MF!UZ1j7_!eKyo=>L^o(UX<E<MQY!vm31%z_p1VD6kl5atd|>}l^f5!U0S$fgzQ8i)#@LS2)eDV#rXm5*QESD#@jX!>r=h{Ro?(=Sa<Dy)h5>v`hyUBpS|ST<!_{e0Kw5eQgS1VOd|zT**>^`iV4CzAP)IsAiNM#u-x=g_V=dPcz*HLLx+uCH0q!vUNc+89G)~ehcms(VO)6PIp$OkuxJEhuV-V_Ie5y{lb$P6{+@i`Kf=-pdkJDp(kJ;Xixgp(9i>S}4i~R(k*$dNAE@P`oII%;(Dhr!1Y#TRQh4D<l+_BhEiB!W8?%p>s;qV_KXn-}3f{WQ(LLSX|NFC-dIGtHR(WiD%g#83P^{e`#EVI>8mBIJrzxD7XpVTZC^&2!o6pcGabFQl;dlit8efoR<>U(yp6EDyFZV>U>)L*tKozEU;M~f4r4R18FtVrjz(`~cv_iohuAPBB$ASJ)7doa_2B|t?3xOkg@`6$QW0rvJ02N7D_%nZZSiE5vxeW!<MPa0!4F!~x)s^Mkg9jEogOgg7s=vl@FkmWcdp8qpHnl9u4wO_PoF1~Gj|oAm7s)bMur8SNgxtT3Vs?7Cdhv?rDFDu<@6J>>q($3?A0^1g!tM<}0`t7-RTEhkxYP#`KbhLqw@lr`e{n~YwUXqra!XB6xABTW0mjnBj{L860N5BmoR;9T-Mxo|=XJM*u8LV>xVJI9W1(}S7bw}ZS7e>V1syBs7ac_BOHf|@SoZI)UfLn^>HsYOCl+j1haiB8Sf@#j^B-fTjj7?IKS3yf_6(5*)_tN)To^(v>r;6<jT7>tpN0noBQupUJ;Efs+?LjI-@1i<yJ=3>D}rBsKstf3ERv6udnD=ZUbh8JW3qULlWH<T-hujCy?Z;#Mk#dBV+W6y-n0s~WoK*?haLyhjjwpsbLFQ4cU`)2t+11yCf@t>TIaF&Gz3?y#`S00Sy25ZFX>o`N%SZ7RvvHYl$r^t<dYWn(#b3!WdO}A2A*WL0p_D2Q8;qc(BV+i2FXCvHik;14z@LD5ksZKrHv0DFJSCn>_o;ANHb$}BfXq_iHX<6NQp=MZdrt49X^c%(S7QQkwfvUvhoqoD#k>!U|;@K`>dixo@@6;j~&-C8in=vJ93b$4`PWZ-l_FBO+<7suD7~>a>LN9N0n>hCx)f<iifQMPQ<iEl2nYvKH4ma2K=kxK^}xy(1kpBbr7&;-XVOJm>6+iYJA}{m6iqO!3j6NMQ3pz`n`e7!pdueZCBr)kxK%3d6n|o|7u7d-%3@|V3B9Q*A{spk_LksENhT~8BBBX9!Z!DnSI*^28I^8U{8vw9+y3>=9ECU&ix}qfRc7)FVKuUEcG?+xp4Z}^ynP8x_E3W<oLI@d%L9;kGY&kp9(sH6R>bZg|eGb^|`&O9Wn=HvF{WAdSgMWy=6KA4+Y=Fi>RlW5jq?-=yqa+m<%aG;iu}8Hc@)}Fc8D*ZA}KT-DVp}`X%0sh%<0tVi2sOZ*{C|SKt=<qw(gl+qL9=y-QX+m0a_;dvjIge)lXob9=zc+Aez|`%U8eG?N?=33|L%m%GE=XNE%AFye&=4|kf}?JDeCcl+%nmbYCDFkp`x!hOuhU|vLe^1o)&w$GAZZi#9!yccgbYb7>X7l_B(H~Dr-$MKS`c>C^>JeX9NdgARuWmck9-tLnQV9XC4-uyapeHcFDrBqxYwDVZDicG6l+hAF^f=kX8dQ}(7s12-c9>L-JkXhDkm{o-wQqJqyb}#qJ?a>e!(BuUFnVgLBb+Kc76h*q0=ac4b<^AUA7n=#jKRu2Jho&B<in`wmcU0tcVyDFZzUEiAlkf!mnI>4jKaZbnV9ywm)`&ub!J9ydb$W!SybK$q2-xjJtlja7>0o27xppZP{Ip~DjpPbi;^M{no2ysHX;>Ls>Gn%0WKI8S8RpK&@MYp-_?b@2G(qgraO0+M?}VH<k~UF@q88x+LWHzuO$__aQz;sCJkGF})q^Mo%PI&fWdgH462z3pX5;eR(W~|Lu-e4B#EgR>{K>7Aro^Cb@$?->Q9Pfu6}58PZs`fX{RofH2!RvH6ck0IF@)KF-lG5UbETXN1LBN8fX8A6#$OYXEB3IEuk+8M`s6f_(@Cr+pw+aV>R&?PSel=c(Z7%>erwVY!Xn7e^MPElVepO%G7f%YXJW=D%1zCBZ|C_a?d#yUBWUXY63*?<Q4|rsPWv3WC0Tkatd9T=nK<6HD+%_mUGAI`G9J?nLM|ub8kj~L*Inur)XD*amI7ozh)bz3XK9)czG%lKyIRc=m&lH`pU#CDW~Tq?%BuXI5E^Xg9f!huA?_@$viBGdJSCl12^{J+BiE=RMA#4|T;|*<HI;wl+_RrPnZ*5ct_An<)`>DDg_~Xt(@OZ(!mQy81vWDT8GhChX!ld`m4<MikjhIUfp))|K8Ag9N3^(Q&H;k_yW-Xhv$5{UvL7jZWQE`7RtwBBp%|dBu^A8b;cT<8iDg+pf^iOqW_Elqd#OIUc;TkDmQJ~#3r?ZbHbkM(O&}83wDF*R^R37*eCoZ=6rGv*pr@OK>4<MD?97qsv|uxW22t;?AG*L>AAZZIPlIOix}N{xT;aALB?iY1bAhv`?Xwz~V*a@Rgd++F@*g0;j5c~tWICb)2<H2pnpatR^Z<&+%seW&!=j;Xhj;KD9q5_k?)zl&MMR<x*Z6zK0FOB7=Pl#iv~}me`r%Q9+M`1#kvZW~+Vb$Of?bUi*`{yBZ#EnSaTYQXwaR6vRh+-I@Yjm;1+wv9!+3n>A-nBwFuUUJj3l29Cp7eMe1EN2yXh1shv(Nx<3NqYfR!GPBS%1>Shwger<<pDlHC_Ah((BRLsCEOsBj)t;&}nVr;wVIcPW=!U`<}1A;jsI&yMHx8ShaiLAQnDmpvYUVJd@kf*8`v6p~mWCa5XtN@5oBt1xnr=);fiD7gy)T$nXls~ZGuXx7<}nNK~OwuXp9Yx)L-L20PS-0A7CR1zQzxN*ti9!6Co^B&+w34nQ{VBcjt%P=4wkgpKtFEr(m*;D|ZPq$5^##XchfTd@kAKPrK?cXkP^8W1Gdfx=HIT#5mklx|<$R$CQp@3pU6rWAfu1WjByxP%c0B4Lee*p(2gKigpTQ81WWp4CdvFOj`LfM&+UpX>FlE<h-WE_3HVR4;SjJL7%Oex(yySf%O_}+JV&(oeYig<8<oWGuNMueNw2BkkBf^N5ytET;mQ6*0kIGqCiA8au5Fymi=o7hJV8<9Q4t-mcrVSh4+sE-_aB;Qbop)S2=11ZKHWiOQ-TlssKL$swvuu7f3AlTb@!DOnjBJpA1*d6=bsqG)K{a^dMP`_VZ_wxqdj$M|D1{hw=hN`uGk9cb;JN8Trqj2StQw}|{3B7v<Yl0_rxF*B5$o~?);n7BbKL;!7flQq+u(gc}eG0JuAL1v#_?wJ}HrL{mL}E(=`Qq~Jj)bKL!AfsKi7u%--a9ix#c=Hj@;|RCXv49~i}}eyMZnWzB$64eD6oVG#Seo9I>6w<r!G6iCaHzamE(7`koK@UJ6v|H(46cPWQ|$Yl%^DJC7*eST)g6>Sr~jT8loS}+K~<6PYyG9kiTVBp_wYP%vu7<Xl6kXW}B;mi0W7by=<o1XE<7?EmmG#`>f$`4`ddQpHx4VlGRDKE+Z^E)-&<<9_JN|>}4E_DEza#{p~ehW+Oo9fcr#EeXe&BEaq+s-x**lUcZBSi^@ZQ#v3^|*y*5Gj|ZY*iff{jRY2o%aklc}SH4GcKZg&P0nKh&8P)Z;sfzRW)=}Y{=dg$yMViL^DEMTsUdC9A0&A4VEeHQuuDhtxYHnnQz5LlcO#Mj0EYt*n0%BAP<#%ljQflp&?K2DkPedl_W(gQCyPgj5^yelYL3RRg-aZ!qXUm`B-v#s^N-CE@^oCoZ^-&R)#XD9#*uVGx4jS<Hba{8<0D8Fqq>>7+@$KbNB`Gn6Gf{has}%oVh9218_Qv+F?r5@$VMXL#d~qpJ)LQLdJ}KQNKP8XL{g-bw1hDn(#@`aohLrL{PJk^joSqTFCWP(;Npv;AL?ljpc%z8LOrAcDxc7OO1j>(maehODXsWd8084Z(bmalzt!a5GkU1>Ai`M|T4+`Uf5DZQyk>O7c2$Iy5oI7?)qko{dkMw$u`_wP>mOcZcJHm%Ftn66ouvPWA*#&HPIzFy}yu{Zt9!=Zk^|Q|qon)04f(5in+s;N8BCBtKy>;%jet8%pwiS7pUKy{!Xm<noV*h;ZYy&#=-t(~OOUD&$^E2!q(4EALPaBycU_4MQ)_9PPL?S8PfYxY}#67|v1;0=G?bwEGAZE<WH-xbQItnoLe5m3Bmvb|D-sa?TZQu%nU9ohgd-LcKnpHM04~W@CEtr)8#sQlqTw&Vxz$<_<<Wb0fbFk>8GZ@BGpl;?NUYfk(_uW8|(AaY{LXpjGBbtI`f-i>J_WM7o0Ao4P1*EbM(J}=_xj-(Cf9)4(JOkGd5BWz5Lox_HMRLGQjNxP-CKKdm#gA-5ij&3u2BE(ayectf2G!|6n01vhXZrk@y*~J_q^I;gJsC&4Zeq7c$bg+oZhi5oq&Ycwo=k=;Ki+w0%x{q*d`o`0Cf!%h;)#`)xC*QjMsQ=e-l(1>M6V?^ev|DtzR%%_vntnlzKB=t&UAND4}7g~P!HGW!Fa|Ip=J46F|$F&K~)GGN*c*juFVi5rN~8A3>^o~0owiC9n*Jp&9DsM8!$~Wn#7^!bd_dLf+BGY@{3;Cilr(@jmvEcQb=v1uGkV_=5!SCLVWs+BOt2W<q~PH;y7ubc6Wt~+e%BYGy5_<QPPaNHVxX}b_4T9fw^dX25gDotMdcxuYjF)a+)mS;Nu;y%JMQaq*q(+;%dC$=2|}Mn59neA;uUNI}=Abahpm_AS`}u*T_D2JsgF`slCqC27v*RNf2%>$(2XTQ+R{U^d@V<J4FKn!Dn`3zJm0DlyGkX5|8tvnStFZi3eH%W&RKe(~rn5D3NLLm=CpfkxwTaQLgN0o1!o);LkWfrp59H>rn_PELFOuA%y&HG?hk}@FH+H1b2r2A}D?rOq656h-};<97mDpziQ^xk-F*W3vuS9R0PX53^F%?q6YMk;$aP!Vb?E|pJ`j=tC)A*Lz3_pe4E(Kcra|vHQmRePm#T|YpbeRu3G8x=2tG-R`%m1S^a~yp<6;^Ngig^CCUFtZU7$Eu+Oc7$XJXQg4H~dHhGY(YVjgkRt;BYi68xy_EP81K>#Pe&pV?JL-X8bWS#9*K%PuFXQ!<)PbBS7L3sAWgE_yvd1Rm!`9}cr*0ziQ0CK)Rst!lV*4b9aWq$XRlX&Ypy#GDJ+D60PKSq0ZOzyXbM$(p1O9oVZ?GJ>VpIfqP3#|A>DEQ{Qx^q>j9t1e6o}@R&0OK9;$|2`k2Cgi$aRSPufF3;nX^PvNE*aito}hvVP<5FQCT%{TC-BpB@JDe1vLwRq1^&Z)yxiAxN**Y?Nn~%X;FjE!<V6smDo`~g#{uF2)&a4jiXDNQCMyv-5g|D_A`>}u8xD)COjfGYwN#?+ofBtv<n*1Eim;hIy}2d&rul^EvcP^hx;|50w@x_7n}mZX!oie%iEZKaVpEdD)}!z9^MnJJaNrRR+*6n9L>2FcGZFQE5oX?pp2_Z0%7|3nNh(0)g~9j$6qQ`PywdMalUwYpgzwW%b;%#LqsqnM@(@=vS866wL(0q{jppwfji%PLI4sN2X;s{K?c<s?TJ((h$?&LtDRm5MOVTmpqK0=Qx_pr`yMt>!)S-$=qOcUQDy;MPPWu$5)UT~szE{Xo`&P2{Qg_Y<O0H1XY9CT7SqdqRqNgOZk)~8q3TjwbMD3T$LR6`@C)^{T46QVsBqN>pk*xL4Cdx!96Sh9}l^2VJ{RdG?`IS#$w+jl?{v_{DJkbV}l=#LN&9~LVj%SDl(096$oaic2B;~XDP6ci3td_dg|59$l-Sm{O|D`q<zVA;x9_8-8^gb`kRb8kHljN7u>$Mjs1HH85wJ)1ZPt*2OO1{izeM;q5GyoK`X{8Nkt#o2p<wU8hSlU_P^pe|3-Fd%Kvr6nzP``XCGm6S+I={ZC!ejR9D^=S*IJ0e7hNfW~4A(Gz6Du%mL&1<e8fVCWo2GG(l{XKA7BiI+ZL?&z5y=zU5|%H?|DEW5?KF*|)^lQN-f3?~ts|;1vMdWb#i>WQG}f&?hTEVRA7QG8zL5oCAoe6gJP$`1YM3a3S|-9oRopD-;k~2}`4Xd!+ry=wLhl-Ba>ek+aEgJm*74K67UisRffoH!Xqc>N7#=IXDf=Rr=e7vml}g2fi98Mw=@%tLUNmWhBYNJ(;2MK_7&5eJ7ytmExWlG--mJ=m>ReU6cgL&eLvndM`Bf9<3g4#Ql*g!Htf0<RJGJ6ldG)ap;t>DToJokXEqgYb$&ri$LpPQ7;&SnLJnfkh1m(`Ku=p5X%o0+Vv5qRs$FA(kGPil}cR?7gxg$@HB#<jMAFt%ALdi*%JzLpXVbMbFYcb6A_4GB~Rjf3<X%B<g{Rn$7Hpjxv=-!hvZ<SdjLXHg_Mg#!?IUpc7HWwvcM1**1E0*-7<kn2gn&=z?1js~@cPC^g<*c)a)RD8N6UU%u*^~F-w#^dVvRO3FimI->ie7QVD(Y^~Aj1h(gAW&@evkulR3Nsv1Z1hY3qW8ankI)t2b>VKh;a)y66<YZLPFw25xLXpbd&@0J~d^=6yh4NbaMLOP2E49>Pg0`z|;2j2<L+e55n~87(i)o`2#{jXPCZpYcXrllW379A<@5O&?SRYkQ7uPfdtaE*v>jVmHbMy|30=4wx#uBXZ)?yUI<S;Erl;eVkGJSw*HlNY?c@Yq_etOlH*F{1%;&$+vq*5_AiOSoR?0S3-c%Hl|wDXbip=N6)J_Nw(k@*Nz^O+{{p3^IXfOx__J?M6SepiEW?#3ia(}M(^Orevo_R;-PXs`oYU-kDT*>ROp|JCY&0-DgS22{*9%TI?L;$JrT@ZPhg&7d?S!SDuD|5BE;Kl{8dar`C9kV7ki=w+A0R6i2{?TVss#(S4N^B7(xI+UHZfhn9M+Wc5(n;5e<eNfM@Y<Oo=|xb`&tQfDC$W)NG#H^W6y_K@tvfYD>pkln-vrf%sT&Zy%I}Gb7t)U9yyaanN03vjSb|wH5{-jC?3A`Col*QGQ@2UxzBwk6&po=tVh>8`7m(s&J5havj+5-QdmAfC4nf5p2eI+4ZGoHwVY|+U>V!MI{9;L8me5P53g`&(slys@Q!!RnCALyAP$*8N#?kQL_}LS_K_Dxfps(>0Kvc`e=L^n*Qm$40}uu(5wvBw_ym8U3Q=%O&5tjdDkYiN9g|_#*tX;AkH7r<AuY&t*UJU|+!s3c;JU7USprEY&WUpqx=Ay7dY;LUyH~Vpa5!kg$!M>#xavLdPnKSurl$~kYU~@{7JmSj7cCCJ<KpD2uTNXgR@H&>M<$Vzz4Aa-3*L8Q1Gz5up&l^U=qxXa-k5517X$)1gvDVPmfgDOY$8G-CNa#Cn8cC~dSlc-E+czD7FRi8&d-CEocN-^bMj|Gr`>RWaG~im0ub&{FTm-Trb(qIww&ZV3#)SPS8n52RW$?x!N##!Cm&D-Mp0esG!ralOtUdDAtB*%p710%Xc_h}Dfve=DY;v7;n<`pF#DK%kUK0GhGE#}0O;z>aN@2Uuh`FWFLC`~cdSV6XlO-K@f3e@gqJmw(+p7ng9nKS1w3egAi*P0s7;DA<ZZvLcT4xb+x4bh?^(Nov%A^$XcLr#)NQd}OfTHlr|@#QI`zFt+U@pmygo(0R*NrAG2J2!gq%U4VF82a85vQ;MG>jqi!-JS98&})ypuZm@=lhlI_EkT4(HsRD%e^$=NcgJ&syD5nI#k+8W{X(o>(9)FFy%n-_e{edfG@XdP>oJ&_V-WPBEJWsB{>*EfN4l5CFqK02myR2juZ^G#Cq_Bo0MC1Y(GiN>GJ}!AdAB#9|Z-k&to7Fkk=%21G`H004@zcN2Uluu{BeCM{Edn4}(xk2;Imr)AvPUf*HVS(rHZMC${_Xwq34zJLZLSf*F>0**iX=dOuK-M~kZx2rcl@*5n=#7dp+NRx8Rhh~f*%WNL&=ixC)32ls^Gsd#d(>`hZm<brVoQL7YvI$Pr4>sA(<SGx(ObSl8UkFffxB(Xf^=%X1Q4^i{A*(#EEI8TemUFVO7cC|!_85gEbnP6<Du7E=YnIooFQalVCBf)963n*6rj{R`s5Sia@Hl+<1h2Z4rsT|~4Z6f+o5;PIechS(cur$&nwPjHz%-`5zDgbQs@u}Bs1($!iNdDP>d(Ys6FE-HJw-G_-zWnhPd_oT90rzAax=*|^jK<DjxzDa;9#MkR0{>d!I_@mMW_$urb`W2z3mg3>C)1^XN9jdsjZMge5^N}l!`#<NeId$0dw_BU|a2I9o>W=&FNj6SyoYO^7^#&8wgjl*F`h>YdvNQm$)VY&eA*_ABu%}d{v4BLb(ZaQVT2!@2R4Jlt^@yxcXiO7)f3lA&+k<&0bJG$Wg(|{9Mb@Hy@10iVFort*}pCEl(!BhGe_{Y@A2ZLZ!?W0ohZ0_t!$^-xamtU2FN^Ln<x`63IkoS&a%`P<;Yr76;5Z8T_Q(po!MX+7jqqMByrfw5lcq_6mb&Yr+Eog&WXGU!pLHov(=FhvzPa5%vi*>)5f5A`|!0F53Y7RnlpL`3;JIrM4(r+189Nbg^=L-TADQe$c1&o#TpUet->lZ^;W)B>#XJs2M(wM&%^6SeyHF)Z$MFTx)J&$V{*At~t%!jC`zVnI;daM7bmfaMwJU@{x!g4g}a{OnA6paYC{W`G==O-$V<mO~<P>(j+fVMoJo5ly(c8)T4U;Iu@~guJjv65?>I<d&`QA*sh@UsnF2VP`{`{cmL0*8q{JaXaaC+=py~$3DS2q5j*!1d15$<T)4^<<e8d~r=ko|a)LJhJ*UB`vwRUISqIaeXjTBr0prIW()FJSu40@Ph;P9h)+-meeyj603I5b=^VL-GtDc?H!SCJ!v5i}lhewQ;2#WF$s|6eSsBaBU-nQt64I*mxF1ef~(xuri%c&rZ??CZ|pa}$G51)dIe+0+NtXeRS6W<8`cF}mm*WQED+)RRoRLdRG2|`BcaRquuwO5flA(0m?--oopk+Y2En?&W<O;by<Nz1|X%s<xro`-M?^1f43w>3YYizw)zx^~*@1Y;Ot@DhH)Vp5b+;5#5)9;*%{!<yX0wm83fk9o4Z4VJRSiT`$P#vn*19yMdK7LZu<&px2k_)>2yaUt(-Py-jE#X&FTzn@Qxm_<=Lf^hYr&OX*e%JR}80zU>Bc;SxeSlv%uW8*Bp6<bfKMG$%#XQR!BA1cSo5?L)!W=N+5)*YCyLoHXFyp0&ye5@<1!`ntS&1M!9p?R_J2+eYwzD*#i`ZPezi7XIXhGhhH!}viwnVbX|N-8~wa36T9-#pti18cTQyV9G>`43$V?^W#HuBGLivOuaRr+byq$(mS2KAw|^f3zKYPU@8FC3i)sB@_p}qCzGlQOtP3$fAQ4z0Sl$z@Y+ZUTFAcwxIU!e7%QEC0&{Wb+KmvpRRYOozpsiEPT%<%i=T1^R3N(3}mS3FI~XZ-=?SG^pCK#BiLXNRFqXNl<t@VpNRhgld21Fn(<S~1W-SJZ}|5+XnpxJQ07%#_18m}uCyc1-b15<-)rM6LsX<Hc*3-MIy_ssML;U<2bL%3+EOHu86dhj-r5S~TAOg2W;Zf2KspyMp%1(T!l?bz(j1bl@r{pH4Yme0f}Ma7LS}~5i&z$~gDA62U#wa98ui*c_!7W-1JhzE3`LM4nuRoNoKhc$>(S_bL<fFQe^#HgKwZCYjfYXex8WdfE0w!GF|(h%2{S!v_c<_K?HHx4r77SB0rqyB#q)M-Q`HxORqvzH5QMN}7|$7Fm*FL5yiRfi%Ke<%{c)VeTt39;+3Eg1ThgTe$RQg$dpPuGr{KBDUC$bEIX<Zejs(V~K(w;Os6@Iq<UK|t;0q>jnqRcXWI@-Oz~u$5dL`pvR76@W)|mlga!*!FI)Wpyko(?Cm|Cs42niLcdJRG=2PX8VV=Mb3f^`5cR)lKj;vyHLHd{jSp7Gi41gw90);nk#G_-O~V9SzIJNU#WltU&BDpLqqg1vTIQI|EW*~BN3J9%vjDe3dQN8U>~@!u%C30xA^)`FwJ?x?sckh4OO9`7qUAy&e)$iPp6ln^VDVQQcd>cbk7Yb!Gx6wg(ujS<DyE{8>8p*-s*Wn^J0<oR{mN#fA29dVUQZQH9{JxN374mkm7NR#snRUu~!O@|6PxxS8u{F_N3zE4y#!02>WE!F5!Qg|XVZi7ASLdW0ZelY+ZAoY!2#15wkkOJPRdU5<f%KiSLx|wa)pr9nEY&shM^}Q6$#x?G7mq9xpb7O<0%Tb9;OZ_;fj9Tjtdv@&VDF0cDHgU`aeq}g`h(g3TmWo8|!(jZb^jO$K;m@v%=EeqW-guc5r_K4imOOZvI3Zcp8@9_Eoe|GPehuE6z7M%^vJ2^sK}oX4BY9xcnm%V5Sifs;>?ZyLVyL%XW?MFf4FfKFS9%#^bXgs8q~M!hRmpDEa+m0Us-PSDIn?CFn0mF|T#BTwhz0&G&GSQ{*!8avAgHn13f_OjN)ihT*->;Y2P8f^1|F&ql3#>t*My)IM4&ni4%mge15=S|@Tjx*h`0G=bG2Sewgsf|5e>R&Ssz8mDl0jmTAH=A66~}BWZPRE;-(aa^^lq{p42-Tfl&FQiIQXMhRC4a<e%IzY@ZYDj8s;+9d*q+B89t$SL4(PDr(>;B_(tiix?@iT)ko^>g_<kM7WxHequbS4*NRXK#4W|=`~#z86>B&i`FU9%Idxj-_Snm5(14KCeSL%+NTIBfabm0Po&7=*w{Ab#VEufS+AQ#!an#&KbHgJWnsQvS|{a04grnC+$Xah9Rn^#Njp%&j6gEX>RtWX3))`|*xu~C{Da%+7UaqyXekbCD$_<)<l=bI`RA{&C}eb6je}2-&cN6e;$ESS)jK?kwv#%200kgGZ-Odrt6HgyaJa_6H1K@og*iPf%BBe(|8$9RrQld^SHi{)Td#s_Ia}(`44@&o>fJ5GfN#=4CvaQWcK2+&=$G6AEvGk-Tv9(;fVYowBNNp&)WtJ=0z0>8tM$V1E_y<!pie2URN4@j>e)@5LnwSZlP8jjb<WyIgf8eqD!=k%niPSZC7_sJTv=T{(PeFsJJ1b;a2P!T?dV*b9TAH%_e)q1)9-;Bw1l;la@!{9N)C@2yK<=lIS-KS=Ehj?BUZqzv$Fl*hmQ40#$tsCD`C?lv-@f-{<ZI8hhI1OT}q&k>VBn?lJz*YZwL&eqbtEEDJ|ZPG1nD!i29abJdrHk&aaMtTb}VQXjI2fg1?XbKo0x*<9Z>7O;8Bxi;xKEYB93~!Go?t<|3zYl=K^KJHRbcGh8F|24q%yBWHEp(22T$9VyL5jUUoWP_)dS6YZx$Q*IKfm`-FoJPym)b2w)vLds<&{(WUyc8m30t=>Gql+-J;ya>ZJ24^qn1CSWD6@m7X2dL#@jP>PqE@TKWRJd@tPhRXSY;=o8l_k|nW;j?yrf+)x83M!*TwOoj$^9RAEkgme>%A*r*6HjEY<EWPYs`Te+($rZx?|1ltb*5iK--|zr>BlN@;lt2!sZ$$F{{XDmjWJu4-E}umq<na8osf$p;AqHhE9}EGTQea+BdCGVpE`7>G&Vttj3Bd_&o_lEOATz`JEcaW=feR55n;jJHvzdZT#y+Tj#v7)m5qmT{vuSS7oV>A6k$HSLY+tf+SN0USF?}R$I~@IaSLM@8$qnFu5x?<hMUo4_sAPuLDqO^<;}D%=C7Q8)Wd#&(o;pe#I9NVyGTG;%=b9Y2FF*^(o}&7@|@8t~!?#2$#^JA~l)QcM*vF30@KBABCy}BJ5S|O`_y?9z#G9;X+l^*P<HpEUcCkMT|G-R=fb2dd)DU&>hOs?yM_@RX*r8$#H);Z7{c$p;nXGr)pm7`}l-lPcvX3Jr5I+-!PThUg3r3_!qW=Pc7RdJN;p3tm}vS^*#d{0Tqe?ltJYhnY91Xu(zpXgoa}KnaUY?Q+~+$>5&t2ftN`)gzT6L%AO3U^Ob6D`ozJPgo?9cWQYCip&cgAIv{KI%?0+;?B+_I?(q>g^un)nIejFZegbo&kD;Pd|0lqD7CzoGD6FZ2gsHN;gD`TL{g~I~q#hh}q95Q3#4u%oHrsdX{pD)S`^N$UKa!w^UxK4mh-vG*3FJ^Ur&$5c^iI;vsF%k&%_fMX&cKhjHhsoJmyBK2po<8_YsBlqd56LUY=fL?+%*->PMq=`3<7buQ7L^1w$2>>$^dE|G=0N(P#k&bn%?=+)E$;%VG}ShABOkMH4r*GnHxqn9T%ZDR&bzoJ%{_qz6ot4Z@5paCs;|vZsz$5VaI&ZLWfUc-|{fO@M<-NyxVn_Fj;mI$U#|2Yywf3sB=5((v!-Fl41AL7xV`+<66{%(iRLV<fWpNP%#`)qbQzx|D~IT$i74!*<NA+u@PP{m!VZj_h*Ex2GQ>_pu5Vr$cfzy=Ah=1AUnG>MjPZIPuvO2UaYkZM?Kz5<C!oEhnO1f6B>;1)dc7ahraSelo#>Be5XH5IC~fU*t;<A7cVHSnTD!SDTHA2pHQoVwENV}M%#B8BAmOzX=4?lJC$Yb&$Ic!FoIUZ2$v=?DrPML_Km@&@w_st5b+sIzph@j)`9?VlWnQ6))_97pBwl-9Yw(x3)yk%<L9G;dTp2JKBV!bIxFSpMp_};dXqED#-<Mlj9FKz94Z5tfY2KUG@+EcBaVu2jBCmGQ17>Sb#yPyqktNp{I^Y3vt<YJ1Lm#DsK*yv$QhECm~nT!cR!>%s6-^zx$Yu1I<YqkenI7K$Tk?<V2(cMZi1gM%tO^{XMlj~-}Zx@#|=G3#;m~~9IZ+r)C`pnussqTS6{}+P=fQ68`oO$?n^_+)GTynaQYhnA}bcknp4H|bG3@7P#iUj6#s_R2bPijlEpaR@g#eHTZG^Ua^r>L2o9z3nC!45@URJ_od-mPE9RrEE9?`}P>-=A4*9|euM^Bg2Ix6+&sZ|zEXs|6AIG3H252CvQn&Mb1fQwDh!4}RYG14iI}N8+RijgBGqDf;1}*59kY`j~Q6F(Ys@AP}yrNccjU(T60)bR?Vwc+(h_QOSCFVr)&m#TTWDVhd8Zt|QHa-OYMjjlI2<ouoy+Ns=W6+QZh7i-<0M5!u$avk%a#`UH7X|z?9$vk}L}L88In}Ig4%~^jG4#ZEQ;3S>WO_j)_>bNV%8Yh7<0Pgp;>>MCkn$*!?Utyz9Kjw~{(YL}Fs)c^#2hVTzh#4MJ5}BvM<Up|L5W>lTVH{nW{qM;(+b-SpE$azEwy<F(UmvNevt-aCf8a5Wl>R>xAsa-kbrgkNNjXsW?0pRko@ErGXC7M9%Ey){)0PUVc$G6$vXR(*@0(rL18o|{A$;Ry4o&cL?Bi%MP+je&5mDoO#xJJwJHW}q_a>yAscv)Waj)xD)GC%ZRnAN;>KZ5XQhbWbq!*?Lrx&QM)DJ#q`O&-sXTiyV)0Se49Qi)Iy#kjJbT3?5!Dy2qu<~&HyMF5fCN;a1Y^J?P)o<1<r)wc7`p8)-~J>5ykZ#9F`4g7zcGBg1T#~8>c<?YB#K6J$+$0XPq5<S;DUBWn}`wfW7)j*!E4O4_71fZ**e9MaXAE|i0N8Q6$iDdCkDML?Wbz7tIL#-Cnx>j%QCH!I*~_6D^PYU%5$zQ%T1%sXm=kP`;!8t1i_YFUV((y``aHV1=!h*xMA>s)4NOZsU)cr`~!|UTru**7A&C)@_C+YIuIY9AmR;!Ka{Sw)_@P$R-p9rEw@9aN**w+mh@j+dSe|axt6EW-6P4ucxJ#ECx`Hd*O27%sao6QStt)WyIgxV%q*T&yP_W*A-pD!E;`lYl_Ro5P>_*YCp(a7lW~`u;nSsfd{ijxCc307D~kl7)yscm^0_3a8a!stYJ%-5SqM$r4@j=GoC;zN#+cPU!B*T0OmAOuL6|{h<;(<_SX9zE##0^e%lXi-f*j~-W>Qob(HE&hLO$yo;9JLC8T_?8*Xpwn!*(*cyOmseKf*Bvz?&KjI1Bsi6rny8W(R!1^AwSJUvg>mG2Jj2fd@EH8(4yMzzMa61N2UqH0^z>OFu&YiROl!D|tE7udth&uoprTGPjt?4M#F=g@6;mU`Lq*L<pxca9Q{WTa{*gUqA0tx;d62?Cv6EjxxAS<S{j>EV>TZTtlMA&#*%PupOYHVtDc`U`!M>hW%;S8nK}<gCUw|V02@u`o!2nQ3yAySi4B*_;ZPe>|}#rbm_XSWGXxbCkZ<`va*}%|1ud@n%g&4Luo-V?bQzp03S4>_@yt#6T4NrXwOWCSZ;h1j}Df&trpiI^U?0d&mWD_VWDe|F700!nE(Qog5&vrKBKq>Fz%kgLq30dz$@O55Ex%sV79~vP5vl^tO&aJptpzJ&G`TXH=4{h+6ZF-P1~`BrC)BOZ#FfFSS5Jzce?4t(Mxnlb@$4M+*!&tsm;Eh+bb9iVj@8uZ}ravK`2(gFz=%!TE^?)pcT&PX~U>}WV9FtdWx_RXfTJJUzj`OPS;2<5cCEK!l=Y`yP8x<YsI4Kd<4tio5oJL6}c>{nO@T6ly~2K6Zu(n-+XQo-fMhrh3Xgi5roRA7(2v-k($7skuf)$G4z#7(7EBgL=2~>uO&YZ8|zPu+E@xAq03V1;7GQ5R3ZZOxA3NFp!Fzi3D_#TxSJ-SW<WD9hg(qPz$2wcD?YXY3!SH6A;zivBCmrW5whq-8nsGOGkMjB73*V}lN8O?Qu)MI7^2mmq{i!rTp6BwU`E-~4rH7k9lwjOVU?<(=ia?r4G)LUVNbks$r3(F$f(%;2JrVc(2vGQ(Da6@O?yMpjj;ADqxusfrtJmE#$haXT(m!Xrv2=bWK?Cf)m?19=Dg+Rr`z{k9+WQ$wSdANCS~)MF;pLT4TJltDSx5EIo`$tXdwZ0)F|Y9IM@LP;b=!8(H$RRryPa&NWQt95b)mU)lp(w!uU8;!rz6VToFP?M8$Nnvpm|1o*VJX(apTN9^MQzpU@Os*?@b~&>`R2b-owqWRc@p98X&bf1?boZ9#IJsa({e&|RjnohZ4IPJ(t2nn6T9EEg%Iu2J|8F3$5GWD9#7_`dgK+6H*xwnOiRszR*+<ADtkWQ00ddeV!p*g8vJKQyg03WLB?5}_xLbJRlNQ=fWCk%A$=vq~w54<9yoGSYxNEp-kBK(mb#%$3S{2Qw6@Tmh;bs~-N&O8<J#NKPLTof1a5oG4TsYlz%#>n1et%4fKxkXCkRIx%+gO98sMc1=0Oqo`%U?G%<~1c2OiE)_&2UWwr)5M(1M$$*B-S6izK^#r#q8hD;-TlBdomJvqu&tPUIB#{8m)Tt>`NvC2NeRfIVWLFU75UR8W0!q6V{bYB>E7tr;8^w>7`}R0-zIrKDNx6V8B*2i%<$<uH8L>0yi9BHv%oyYVS@`z1fyv1-&}<u|QsftZJBDz2Uy}3Ah^o8*8z~#*0TUjT<u;wlw>qIN@FUA^SHU&C5&|I-<D%9iz7(%4xW-6Rb!?U&6K5{Ut*7W1KkwK?<B{wU1fM{7>XFTu3UNVnE>i$4IAVwjmQqHk%F?-iO5a%nHl?YEw}puG!)8#+7Qn|=SVR|+dX^odEJdkduznGUCZtf>(!1vgp%*cUfd3zrIT|zB1A@8??KeB_oTNtrcwpL!L5_B?c*1!Q-ccy%N5}eCvA_QOM1*tN=Vy<wl|RHuM@6}aYJa9=T~kxI(KWye5j`@2dff;m`2fROW60>nV6&*AU~_E3d_byf%qv9@Voj7>?4MGzH?bmi5e3vLAW9D*|EBDIzB*lUo&^DN=%*5b=v>dHxBHmXu$VVv)>eP_7ch?nwqx_yVUxjltXl$=>MsZ8&bQH=92y}13t)lA%aNb*bo1U-6sU~+cx+tiRP{7tFjqS;g>5NDk01+->|yO;I3>KF_}9q|+zjMs@nltKD`HV{RsiW3h9r|L9eeKLEV1QdR)(xk%FP+|N$i=$50imaK?2S#Kl4IZXSPc*BpM>j#s)Hd*G|D{|NqoDFrNyD3O{YB?vyt2v{W3GSM6K=f75r$mBe^zpIjf^skKkm%NaS-|9#VjRR2-)2b7k*4h`RT$AVSZ>xhZ{2aZZv{x|;%tu(-uF0t)(v;m>P?5=@*9#&~mo4{|&lW=_+50G5!<x+}j6fR~~xPzR9^(JS+2yQ{y|I+%Y)oB1gmokb`+MYo+AS<r2Z5XgJ_|x@huicNZ1MuBW7z4EZoRvxk8UFf@g-vukigje7cS59pgPEKBiVpW+KwLOGo34D}3dOz`8q@m~+LgDznmqT!iC!2y#){?aK6Y>Wq<rt(k@p9qYP}^}%yKl_m{YIiF5P0O{d$0Q&{rqqq%gPFW)el$$lkf~)gg{IbDIA?YsAU#nRO18at0b}FZdgT#DtHs>11u<?wN>ud>}1K(3!U?TF;?z7F|ref=Q7%aWXKsyOFD)*3Eq7J=w^|))1fD#}cO!*N{e1)({kyHKZ-aR6#g|7`JN;k(-RSj)rvNdxx$Ncp<ME(w&=;eUyM578;OG?5DfjG>f7trTz$+?-QmM4p5m=UzwCXcITmKL5j{6#bMoD=_!3!&)Y8^e{(*2dhS5ZwT98sLpv|<^z61Jt5>i=rN}8TATpdA2R|=at9)vi=_Qg4J_w8(1yAUy!_@S6sLe8jDJUiiHr~Y(Qn*xpEqGRT9k)Q<kiRby#E-Nd9W;-fkKM)0+ellOE#MUfK#?B6_*<=bdyYF&&uwF@XZQO7Zw$dMDg+s@2?JjyVn#C?NknvBUE~NbHW#axYhqXx^$c=>GN*-gjMG5afiT{NKa&CnG#Hkj#{KpDH0@}XxBV>dZ)YHcDOx?AhQ*iK1Q%asT~D|6f;`BI981cwo{xFAm}#j=UvVX;1TgTFXqoc{{KvSeEy;H%<85HNoIPx4S-}B55O{tR20RIw7P$*3RKO_uPQzK7h~{LX#vi6>x5HtL>WwN+#0_j+5TW?&qIH)(3|DnK&yc~IDlVSj6{dRlDlxncOJwfvWn~-H*MYp%hL{|JG_w<$LUm7Aw>I+|i9nfPv3_S(%$MOJ=<Mj;>?r8*wRO8H14JA|K|(O@Cb>NPsti(&@Q1J?Shj*Vn#s+NicGrcS?~!Bk$}rl^JWWT>8PrKU>25q$8>AOBJ?Mp=U{6ku``zjSv7~vBju9a3ToP9d8ufY1QmT{0dl)4RO#&>?T70d&I5|hMRG;^kCa108JTH_!bgmgEYHi;m@JQff5u1DJ#gF$;YLM|T?lpgH(88fb?moHYHs%|z+G4#ahhmQ)SiM&v&7Tdur0CyqSW9Y<?F1sep;$#en3h*NH`nR$C4xY58SFJs^+sW1&>Tri8OJz&A@}MiPq{FkeWRyWw+1wXd2axG?0?=LdtR||L1_=p7@NQPtya?e}BS(r4)MNGoZxuz@+=_uFk~-P5%#r8{&rYiWT)fC0^f8H`^yrhQAt>e&tGa2PkKu3xnIy+gVPbq?Um{O(>xuY18U_vkwtu!T=|t9EbTldCmVe2CJ>?^>yTcs{iJktmL6=;PxqcSjbb1gL6i|lPlu1Xb5G01ab(S6A7p#lDULvA~CS?gt2IWeP)9ZT5e1md)aA&u(P-Rpj1v*xMg~p;Z9*qPHvEk%CEg*bKt<qV)s@=nEUuggYNhsGVf$m&w+iyqmr!ro25*yAI4zztH(U7G(sJ{`9I8&qjVa$lwxUQZ)MACe?kg{bZymK2D0NoV87_@&FK0lW%n#bHOf)08(@7VzU&SU@qMgjh+;SGGm0+ztXn<}k~E^|sruh4cr8r#VbUuYon-n??nFN^jN<gq7k<RGO(>o&f~Ip}@$!x(Ciuo+{z7e*kRz9e!Oj4ha)O;_R*vs4dvI!-tWdc<VMph1(-wHC7KfgfL|!IDEXdY`%l_2mf;Z6R0yEHMVc@2iA2<M+j*R)9e=h`2p!?s3rF%|G&rt?rC)x6;F6|(af+ixTqPrcj*#FHxQXO-4k4`j?J$}469LeWAVa|=~OapN(MY8$78dB2JBS|=b?vaCBffT~{v?jUD1XALxRstz(-$TIxls_A!^!1n9onHb$XaVoBWsPjOc!M*He{MhFlb%Yv=1e?;*R{h~WWrfFX<#nb>3vR_2-%k5gquhkyV^3M!igRODrknb=L!d00s5(!rC3+<KMF4Yr~+DotPSJ`;K_N|u45p&H?75|3eF)|_#MQ21z{jZU#^t0^4(I36J37{(?2BYzFGB|s0Sb)W?9nz_>})Sm-V*Q96W;F!HcTv!CiMG0{K++(;s9uoNkbSObmnN(vUxoTH@v{iPKYX1m(o#sf&~x`JX{WapCDNqY~VB07GLXNgxq1uLhAf0s&qq=F#`BbI6~ytnBZx`N8CH6y%%1Qr;M(Lf*_nzpaam$1xIa2$4Cr!wqS?1I#pfAVhO}W?MO%;<-@QprTr2kgqRT6mmQyL5xAoT=jMt$k<mXG;sJ0A0c)R!)Xp#A_;e2YN~%o*%1=(&c|YuvP|3PSQeXL@aR6|j2N6U?OmfnXYt{iFmN*ExXEr+On0vX-q@q^hIiVNx`J;cv%Gp;zA~Cv&}6b07R5i$XIjajt+m@Q7G6<MC-T?^H?^DD_x@Q*8rRHanRMk9kYcER)9F%s(JL^B43^|0E9U|UDLsZ!Q5uGjl?vtW^gYZszEa4j%0;1_cj1bR1RaF^I%d2NK0oZP6%Lau@o?WyF$c~|n)6qnS(jg8s}IN<k_)5&Y@%BJ%sOabMPA7YtS1c}r+YeQ%jF7=WpY+X8OzRVH?U)Mf=P_Rv!Lh@HT$I`f5F9yu_~#<C?B~A-j<<wO87^~=1IlRMGEmT_IfC1aEiwJTj9LF^?H~wWAk_tkxy<8{B5~0EP%O0_!H-#m&<mnSaIL}y*slVAJLrBQu_8j1XEKZBw?r%jYnTXWa_+s2P(W$L=67Ad(uK9Xk9Kmm2$h1N>cEUa1Y7!A_<g$Rva5Tm<Go_$i0nVKzE08^uw~jzT&&!x^JQqTMHHT)HbOa1XO<AKZ^kGxA~3IG3Z)G>ee9zKw9$J{dal~7rNqNP!M-@U)x_QvH1C+<;`mBhE$qHkQVoKjeRml-&gU5)brZ{k}V#1QOqo{ZBX+?mYnR~q^$2A*T1*QKn8~8N<HF>bq$jdcfcyVc5Rl}0Ciq!%cK_;s>3RePsM^K`}t0kfI-{TzM_oZBkEutO%B+Fm7hUpXk<scLZNsC>&_0A`VyOqu^`yR@~W?Rm?sQ)CJC;nVM-urKxW9L$ETXy)j1%)#fHmewe%jWeOY*DoRa9s3H`Sm_r%QukUY5;`#b?{MXAqsV#ynh>5T_CXYmJhGIzVSAOG+&osB|gAaZ#+cnfs$&0pk1<&aZ-%CWAmnIGh+Z`n@+@G$*H4rf`=%jO5Y|LD@`V`2FKBp~4j<liU+YIqE`3_EU$5Drd0B)$*iy5pB^2g7+Q&<RPLI6XMo{i0(qIA|6X=3qI&&bqU`k#`oy0IRL<NzM1P`T)_))8*m|DpUgRYn-PaQiu}rebwA?37=kS+5msBiAG*;UhZCtj(AL*k~BUDK#!pEqPq&W<vofexVM#FPAt@}TT;(&JR*VH@7z@v*mqUp8iO2H6_=~*oFCx|UKJ~6yeeJGt6IU)95b&91f|(d@b9icfS>$XC9Ng^fiX!~OpaZ9uq4Scb{Isiy4V1#ga!-g1-~wkf-It>z(Vz<tUo2vuhk;HK@mDyws7>B3*<K{w1!QE7a9a(ayC;TWfc5akZ4!MZ8G_SC6~RFYB-75vKBKv?U~P?&_95fP{w)^86Pi-)K4KpcO6WBa1VkQ-c}NHg^hYB_p4l{fzGUPTh$L$F@-{}NKT)-w4tb@Em<r+g)&^(g!)cp_a^HB-s!+}C-~TwW}XL)%g8oX<+xfAj@3{&a=G~aR>M}Mt_?7|!7T4^PbN4t{_JFS`_-E1=WM6Etv0Udi95t5SF82QUIBuiSSp2kDoYY37gfxYgZK-TQDnY~ha)^;uwt(B)m8AgMOmCV0U>(nIDyFwn6uv_ixWs8^;W^SN$bDc3)SDt+equ!27J#dze@V1=SQ`z{IyQf_kC2exa`>`C0lDlb>T!ea3^@EIZ$MM_#xlt%IC^DZjUMXsxMT&LC3IF<Uzy-ae+$Pe$*%Kvts#0Fmt}gZ6{9)6h|s-p(y-+%v``k-2dRXU4%(#g!o0QeLC01#b~8Jr@Zq=5{bXG?H_oUB*Vn!;L10M10o&C$&5lGMfL95r+gspVmIH2t+;|bgBieNahK~yqG1$?ezfjcwS(_{dWvt@r@WI@7)1r3S~$G&)r7>+yxC%hvC}X8Ft~X;^1+K#MVkFA<b8}dS&<pVmo^Qm&lKeUQ~Sd=$Cg-HVH}g2?4)KFxuQfppg$<Z?ch`AD5!gZgN9B4<V9#SC0486-&nIzLP}h)=+A=Oo;92BA8L!4X67+$K_qUN_ECrk7RZCI5@~%2k<tIGp?BDvv*7}U#FXB&iDop2DMW}AdVv#-O1cv6CgMGkgGUYn5WWgKLmL}oY9SRggp1!AZVACq*FU9HCN)s)GHv$QdMEB^$Jp?}wV9n`FYq8L>%xQF0~vYGxjHJKfpwt&AMdx$P~KuZ>!M?V8e^a#hr?{pmnN`6w?6!~!_nc!bWg(4CJIX};2)hGSDcYi3P)OT*{%v1BZhUh#DuK;C2<FL`EvlQBdP(WhB%BF?R=Vl;&w=Bf|4<-hD|Z=Ud2>l60qwfLS>`)>EDTR0p6Z8*5jqz=MI7Eol-^tSWEHS00Xyk1(+%hi3T$k0QGGw53LR^j%)9IG6y%xIq!t-)|M`H<_=Tn+Y^Dls`g~EpBubYIajJ|S<(I|>M!AsaT<3jI7V-|0xkX2Xw(K;hlAaQN<2GM{<qaZy2GsSIN6>Zgxijc4scs8oA`iKS@q@Kw<?AAe_;UT+b$S4+QIt%I()UYpFoR{!s*ggz{!8mh@mmJnzpc$MY7!M+k0r9#kP_xkd2EX2TSHap>lg@UWBvkhJC|!xM=uw4@lf=fBrylT=tYu;Bzj2Z|S1|qs67H$Z;{_;aP0&sS!803vhc=X^vJbCIF|Q_i4!HO`FL)Zh?>pFz33_7>gT)je?r}j{*sf0&Xg1rjpGo3vQS|-@USfb^7BptyJ3XAz@Ex+-TN$K5={<gK`pJ?ZSA!i#&U2rSbs;Hksnr3xRomHzLsM2mP}4)u0nya$4!CLPE<2P6g1ccv4BZ*Y&(7ErIMNOzDq{a@v`W5ZbklMjp6#=YIU8(1x@hHdZZ|e4q><KzDIING2E3s1OMV{@UWE9x3(I#ivx-9`p#wz!(DDi~Zr2AU*^K-YtCJd%2!*a`*ZS8|PG>b0b~pSWWLhv5cob#<`Rp6dm(f>CrTq5m~Qp($Yo!KW)Zt11?Y<oZqR5o)r4Oh<P99Zszm!B&zc84cK{ktPM1n`0+#g87m*uaxr3_l-!zeyo_5o0p%YPlMk!3nIf|g`R^z#9`Wj=eRKm+eH^r$9pBe7gG}fj>R5<YHscu-!F&eC=j(2^DfxUR=<G_b62Rg~q|J34=Fz2O9hgnjl8EIMW~<-saH_^X2#h7+W(xSpGG8$c94s?-Vj2$HXJiwWfSZR;#QhUje?p0>k5NGxn*g5Cu4L3l2*;FbH!2)M?RLy2E;1|_M*OaS`a4xM8zQAk3=eFj(H@E6ErzCdRlEy@D3<CRe<S$IKmiPv9>L<D_Buvfx9&3|1kA(G5PnLf47hH78xpn(KMTaSqo|u7EhD$26Xp5i?7vL2W+-XEPov`EVScJ7qFVcq(tVCFJmKuTfTnU{f-Mji5UWSZbNp8qD)F2(Cj10Y!%CY#29-N#-jt5<IZg?LZ)mX3`Pla}*@c#p3J5fXj#<3px%(S|uP=znInaHGxJH}Z5=IpXN1L{1n&{(^e)u#a;l$HtD>NTG%Tfc@74(j%nZcrycM2(#r{_IJB&1Q-uRkWTIVP*)dAkRZS%I}8;y&$*qXb3E8u^~p)(S_KQ{U!08`8PxOcF*m$p<a4M@FedU`?!o^#UJhZS5sh8W7A+TP_qF^m7dl=qIj(ygAAstxx9f#7;FKq^CvMGu6*xX9>S@zav7$BfT8~a6Ih-83bU7S4?s<=Iau;Y_gnC9?WZAW|_2DGglsCQnh_O7h;iy$Z4mc)Q^d51vFC9VN6#f$d)kx=OZW8#~-6qiF60QNhs9=kLi3n;Ni;?4O!n5VL&8VOOoasw~W8ZO>y4(x(GZDB~In_NI4O@=jnq5!MWQ&$Sn@|g(=(bdSd|37Qcz1=|-c^Z#zQb?1XHYkInZ65{6UG)W;tm?g#TBlW@e=V%CdJHkYq-{4oYK=l;6|C@7n2b1U$+1grhEICgIkWOeiB@3I9Rt<DfiaTMi7K|fZ__>}vtj}L`>M)hx?Wp|9bEKe})5|~o6&Y|lMn0uGwLtLi$3!1?bkpYk-IWL2#GFdv<!99l(G(qX<|AzQhhty-Cp>@V~=18H#H3IJGwlbu1@<{SV7h?2?B45A`{zPsfg=4~l>nrP9@qV#C0=u@8B;o*W2Vf5<y^WvaJ%Kz*6tD0XEA{idfOi9v_8pu~nyvl6kOo6nSQlu^IeZ2yr#_)uVW;^jZE%WW!i37$pxXI};)gEB0TrB`mg5ObY3nv(NWQ?C_>A3>07n7woM@8EbS(3gJx`y{{2acR3+TO5aX<qO;ZM&v*=0feTEcDMe4b$`e#F4AP>pxYo}x1x+$H~RN$PF}%`ln64ub#pKzI|_1i$;4d5k|Mr0M~=)pnd^Aj@|Id+bj@X!u%A=b(7oMJiTG8er$Ha)<5!lUYU`qtQM+vegwR_MrZlNq6bMc%*nOGkg2gF3tj+g&Fj%<gx4MviG|AZV)90&xj8cg<}X#1frvbh*}yB73ts?;n%Ufz7TqV#yAAr8EUxgn8mRXx<nlKE*wf{M>?j)S9W^bR^JqTmq)HdL`frQ78{@>c=g#ZN+2|Qr8~Ayu`j3^&&9fgPm|-UZ3y}TDVxOw2~|3v&*^9$atP>y?-ClCx!{j~vp|~5-d$0i$2-$?IaYG!@aT3qmBlU@7hrE9{C$LIqz|AYHGwQioNfZMP3*dC0?GcQMS@Bc7M&gxNPR`5x)qj}GY#arFN$}xzwG{u8T`4x{j4!OuSaiMpz@y5-byd^x*i!HR@)KkH2|L`KQy~V?S!`&eecZlC_$v+QM^DrVCD&meT6o~hYk0|5v|Eg^tL8D&iJP`X;wPxha40(BcB_>nYJwoWkt3j5^28VS6ntnBL$gNi3gvB!GeV^mI_8nQu^#Mj|ZCf?&U#8BHq6p^#B*j2h9G!ecrUMHxDSX2h3r#&t?d=Bg|{PDv)F_eYpBWm#rNV5N5buHmS<fqcmg+>A?E2UBoUntzjeDq^3jvTEvr45F#m;@T<E|BkNOkSOCmVj8()DYr+b?3;0q(dwOC=CzgvhbxGzDY;v%Jm`-6p6bDZj6!;)~NeD0v0*~Fqh0OlyG9f!`DH(hLfj0a4d_92<Fdgk4FgZut(h&nn3nhI0Pp;geEUAHc?UH27fd{N73Ih4#oyr&sc2xNovk3(n51@*g-GK^`B@c>9_JI5%fI~llqfR3ZU4$2u1tPpjh!WO{OQQyE(Ox@IX2F3>XGaUS3Csa86i6U#q6aKLghonu3az(4BAR7K78IWGq7iMcpY@Q(sJn=j2W3a>tA7-sZ=Iz<)OLL4pPgj(7U?4&4KEL(CAh$3&O`Z;7uNL$fQbN5P}mL$0rEXM08*rpJ8?=O1BK0x+U&6>jiN1tZA>9E!MwsPLw}abVDBfZ#(~D2h_KvdOZlYA$CxguJVkdA9I32$q@EehO{_JX!FdV4Sk3HBw!B~~ln;xO%jgb+Q%?IDXId>25vW$9rga6Gr<jkL_mF+}FE}5Ct$8w`C7YCBh@&6F*acnh1{#WF_2(b72ptCDuSr8Gi{wSd%0T|Ah=L89#bqH(A=ms*H>Dk3+p0%!<kkeQKv#a}0(6K`Jq^c;2yhKRBQi*nO$-)wm;qDL7H_4WRY7clmq~@R+;HtZbC{yZzFUQU8tl-F-i<e|iRNdl#*7^1YaM}^%rWQ;>UX?WP3R-q3wfO*WGn=H_l2xCqAMzF`dNLZmXhWAnMi=6W@<|ZLQaDhyxTs*o~A$$s30i3nxZ5C!%iyA4y6fc<qtCDPT3-9gb&B2Rc}JcnQ1nTh&c?S*w3^fnkX;RXK>5VG-OMhkO7DQ?wi&8!)R3Peqy%9wQqC>S8;+)mcGgz+Nhm4><@E_sPaJ>3i<q`F#+43lDj@>)o6|YEjUmd+fYAn1NI=5fT8n#v$mF$E*j(<D@Ndkud_`nPh(`-IJ5#clr1CTk#3L;zL)p}(7qd9+uOX0Z}#dF44M1aBzR#I+|$CCWAx<`nwH1uaN+ZPEMIS{;wdb$Ez`Wbn`2WFfhBurf}M-OxV$9PGJ;2jhctc$K^Cg-B{NN!L`lhqbX+6XatypqIlSuLOCQiP-AF4--kOLQ)tj6zwxD8F;ovV=_is{e4Srp)d({U4EYRChw}*_B#mGN0S3t663Rbm|nI6s7y3J|mp=fwfv@hUoSN8c)QxmJOxk`Y$4>H>$@5Tl6jpLFydl|oCqu74vQB_FZ)t4$*gDMlCe1BjtP5v%N&LkLKxLXd#f|OWq4a2x%+;K4|&=_yeE}%9}A$}(0a;w$aZMT_)=JJUIydYcqrK8sI6}C1~lS(JEu9CR8`Up$z6LfI8G!j(N)zC|F4}+hTo?+1EmoOB9Wa$}g-6!IdUJyGrMqGATd-_`#J1?I%qBtSs#NT&~P4*rm<0k#(;$KI71o~xyrU{}vz(UsRVMk;zL3Cj()u;;N4GvrNw_)R3;SD90UWayRuMWmq9i}q^=tk&qlx3D|+2C8Wc}L7}s|O)N-)6GgbSNX`WO@~On-4iKENuI$Vf3b43?MImbUs`FY5Q>N<qHQO^ES(1VI$fNyQJw=!Vsxi4WG!Qk6IA06rdP=MO!0GIH|$zCyX#VA)m~<6BM{R4?wDO4i+t-0-!7l0m1-kT>^>ad8S}~-=PaL=ZC$Ofep>LYWHi)DJKx-ql4s`)URuDFGuBlvfqfP@P2A=>&U@uo&nojHA^@FQ3kEC&#sh#xLBDcuW+%K3beu^gi-b(5;?=7Jz;zrd`k5_aI{@)l)rDZHuPujf>>++yt)f^ya1QBHoz$(F92YCE*Eb|=0^mY3r39^M=Ae%t+DZ`FnYlqh_lvGnVlrDB}yLUM)Jr+t=pW8@p^ggC~*jX84DKWO9;H`5j7nJt}~f>tO&=4u7>I3bw7Ey(fUl5G#sMZ6l7Od>8}i6V|@}IF-`d$Y?(75N8)&6Eb_N34r3~7#sjSs3*#P@2v}g1-X(ff0rd%yuT6zVv+~`U+{GBN?tp<L<<d0lUZ#<<$q@nMM*kiR^Ya9f;!Ie~e?<0)n-DqaBczPGW4?=0JgPuGnQKC@jx0`6oQ9^<<TZp-5H65R9%lI?Oe15sPfCUB*Dk2<$pt~~=$1#$B%v2M_>oH3kOLqNSgv#C7G&+rmh;3hAmPp0Nro%hOd0<0&=As3(%<F+<+ZI6-BAqP8<8f?LnGc>K=2@za=t}tX&LtMw;;?&7@*lz7mrKlrmnit=yw(Cm6sCpTtWztQjf(nf&tGnN`8&g7j}%R+}(_KSNN>_MsR8ed>XCYID7J85iR+7Tq^)YXL8pA$Y7j-@hD&}P20`<DuD3B3mo(H#N{n$Ebe-urC1OyLt>s&Ng6F=b*iGVbXeDm-hQ_!(z1jg_Au;o0(}Ft-dhF&mp5iEKj457sPTbK^lZVOgQp|Rlbg3<tDtMBD<Er%v^^Kne2b2GqMzxB5(nc-=(Vaa12N(&Y|Z-13F=^IRq|Oq16WI8e_RUU2zx}H2NMtwyQm+`R&!5{RH?vzXdC5E+`NIjl(;c}ad5NRx*^)niZWt=fIq&Hl5<<IdMg|e(*@;>mGvEJ(GtwFyMD#g+U;V^LY}ZRfv7v&!4K|1S%g>v0`EKpk6uRVV_cZZHG<v4QY-!WL#}hr;9?`@BvTOvW<SHUKOUx;1fZZ3LQ;wVIkfKqD6#vaf2gsG4j*iG1L`Gfk2+CcHs5g_oN|bcyMfSvU+`V2b`gH%s<$P#Q-UD|3FYF0<0z=mEgLF~LYx>yaSsk~6BEYX$)5PVcOj78-%SF~M#vATh5DqJg3@;^j;lDgOKsQy)nB28JFryzpKXJJbVQy5%yGJ4X<^>5y~lXA!B(}G0f{Uylqp?s{8S`hlxoRi-O-doIIgZ!?+4t`%46yGrwZa;B^NdDkh=M<H*h79OP4N~zY8?JF&e7$5qYGqb8T&Pz1Ycj+ZxEtkcdbICFMi;2GzP@>dt4E%>}&D^au8cCG|DO9lK~*AJNLaV43D&#t5zwoyP&;AHXI&g%n~hC8M@K-d9a{_z9qGsV}koA;{T6S^q34`D%w~WT9!(p?9|xl6MR$-g6yoz(~Z$<>G1zH;`<zA$=RTt_-!lWfIvQG&Ck-y3@8KuonFeWs4{G6cQc=xAXrcK*DNSga>~vTm!9%@+tzvhG^%#c_o+4M}}^pVz2(B8+a0gtKjyCe&^zk;XfyXpV-RugPTj}1`_4G($W+rxN^+J7PBCMP^R!N(s(5Q5u0NQtODKz&SDCaULPhQr@HYaibBdA$^q?sZ+_oZEpG+MoG0WY4>$GtOQ-rhS8v(<FvXK#9^IHrF<%X2$)?z`bkWA}^_m~0o;B0EW(`wx*UW-+pHgT(Don%?R-ZB^gT#^fAeQr39*3YtxV>_RUMM_@3ME&z@3WdW@b5SErbWlX4^Pv<6iBs^f5B14SC((0`3rU`ahBvGPBDes&`qrbS37Qro$|?X!~#=nw?2zemNU0;Jw=-t+?B-LCpye0iMZ-L+0VcU83ehUrbZCiB;60Lz|$VNcQy{8#gwXxl=L=@#<>?{N9b8ctva;<xvy}-E@r#uHzy>1;$$zq^h2}yx3rqF0R)bOE?U(sNb0;Hqe(Auh&TdLRfhH~048<E93<B;h@bJzpKpo>o)M6HaX<Cug~hsnJmJ~~T@eno(yHE^pM`V2_I8cw5H&<s-vMz4Qv^rm%-SuMI#=)%2JI+UsrEEzV7!b$uW7TLcuHIf)Duv_xNekfG4Ba6r{3oBpk;qAyWa*J#P)mnbM|Q0D1$Ki;znAn9v^!{Ud2k>sATF>uj^f#tRojE2SXSsT;`d7w=dL=!VQu9%42D5ru<pNb5-ce7wr^eHw~A|Fr)B1)}8SNK$?oBE!P0MaCZUTb9SDoS+Sz!ek*BMx{W>a4YG^|x>oWKrkN+b9z90s#yd+}W5SSQ#CaX&dfaK&2*qM7NZp4nIY3k44<7Q6&94A8p##2>=?AyUgS$RjHT>c4!(5}wh-zVD63lh`Ewuy<>g0%jr6B?(drEYc8TYgaT%T!9Pgv3<udN<@yI#_ZXHwmIcM?Uj#%3uzQKgf6<s}1gD^}m!SUo^%7Vh~2&#DwXI|))P!<<OPgB(t@k~V|e3Y+-Oz77TgI@ocPisx7)mO7~45yf?>AQRo9qJh%d0WB;-7q%)!i24P%DQ=&V)+27G6@l2QoC8xHo{eTm)K!30<1=WZ(D}IOZZJi4FU{}+O_CKh4{nq}J=k6}dE4T6o1HaL^->N`N9I(I#H6;r3th{Pn6!H_keTUib)cL<9!h`pp_E^gS(7NPs9wI4P(j;wz(|e5Pj<ps&aQ+gu`~~7OVhxFk`G|+XI}DII)3^NJ{uPtFLjVNm?RjA*rpDI+&B*lY6(qw?^8mX%zw%p2(?ZbGlf86B0)(uD_nUaME{Sf$Q8SXD41YaBk;8kZ>mEqeIle(A^VmHpm0(w<}9bg%lJ>E!$>h4%7)RF9Q^KID_bgH9<7li<r}p9j_w;XX_TXEuNq*E{DI)Eu%!Hx^%<0y3JQ(h+OV7MV_-U1TApVr=32<GYn{Cb3QFop4%k8jIYJtI_$L5~uNAD;^|8w9L;n8OT~v^{f*=VfEXa+)Lxp5a0*9pn7L}rCmLt1c(fD7agR7#X@>aVC*(wkvt77!@NnQETMIf`N*idCBnZe^A?26-ctsFcDPtRm4hJ!vS#tFX0mt~=xB)-f&qrHX9W9bly<G5!ymQX!v6`#=hv<<m;YPm7GW~tPUIt}?ovqjPHSo$eFE6amFt_BNe7Sw)*ve}pI$pU+h>>HFaB0~;G%Z!yvTu;(J#1^1UQezBai<AS0*M(Nt{?#$;p0J&<ki@Xs!Hz=i{IX5`{RI7h(?!N2u)|_~0hIT|IN1ga_mXMX{_$75|CD`6UhCMKBBfT>3^3|wd9{Gr-1uj7>GU<+B6BTc7STPFnO@5hoHK!f2o_%fs~EnJn`nO(4y|+hh;~|*Hm=Y*<K#m-P*64r=x>L%-|p9uG|#ok(0(cYL+eF4J3|>)z9&j5Z``m=z&E9uojk6*QbZx5<GW_>CYV+IUw0&d-)b+WG$bx@waa8MT`0EbykSI4&KyP#;IZiUVf?OfR+A)4qgwFc%cQA92zs=(lbX!d&zirI;vb@v4Qr9!E3BW?tARDSe^=-<ACN1#%y2!&`fl|GQP<P``qn!%&DO^bT1dygi)N_JFP2JGs09Y}8K+NAA6bwy8{y_%!EJr;ZWsV<y+DxQkQy5FD2~uB-iZ!b2Zds-&pO06j-Q@@(HvWLtEu!*d>IQha<37EX=5JP67@R<vKZ}D-YnLA6Tzo;9hFONK8$(%r_lE<Wc09_^P+?9?alx|_e#~5lm4jtJY>Ij;0|X=JPr(b)dhG!8*Uz$Ok`+5`r(5SgJDnCOMfCsu|eA|djg?fgp<*NewzDAa9UuaxM4%jMekVtv*$1xiao_EiqX6p$L|d^H^LU=z8;&~es4EINEh+MUuh2QSQ`r$d+r6%*igL(6WGM`xwk86u%23U(W?+3UUxLUm~Yq37}1n~kWl#j%H{q=D_dSnc^vn0|I~JR6uqfX6^z>B^YiGb2=&g4Opd*JN^paEi`h6$T;{}AICs6OhH*1s1R>h5-b#kqPKWWF7!SoF9FxIpH6+z3#$)}yeQ?hk`y5Bs(zoAl+g{4rr-9CH3$Q7$`iE&Zpb1jOn9r<TvcjNm?R~w|f7;Ma!N#bbZ(M3K13Qb_PKQ-x!D1jO6EX{O50YVA@kzNy{EMoc-WNjwrRK-B9)2K={v~69FvpMhMm#z5xZ_3G)*~d;AhT3QUIl-IFN8yufV}h@`_(fW_R6HRa!f_KPv|yT1{TT|v&eC30&C1O24C_8F%Lc9&?3kgOyIIl6?@RWwgB@35;;P$kw_Rq17#st=WZ!8GgV!PW;zAfp{uV!3QNQ2^2>=COl*Lq#@5LM+zjp};3F2Q2QM_QtQt>(XH}=6N_N1RJrQ(T=5@%~#cD%&M`@s1v^Nw3|CfuAw{)sF2#^fqKUy-jU$(8l#vfW#(EcrhzI$~!XutRSpipKR83r@QtwWPuyg)sm?AMz9@X3-NVc*<x8Pj7R>fMw|ZZno%Mg?mUfcrpqdY@cLG7VF-j3`EC6vL1MeItiXZc6Y{h2nXyTMe!%lv<)e{s>AkoO58INX+!+Sb!s~VLt?KNFHo%&LI9$L4>}h{BR(4S-4uN+b=Y;pp_;43_t{2UMmKHIUjl+E>s0Jy$|_O7GU1MQGAjN=@hu|E#-5+RBU5h1NqW&Bea}q3GGR|Pll6e8N6d;@9=8IAgc7>J8v6kQ|P6KGZ#dx!B71<OJ|<eE7HQ0`M*JsXr~s;WgA(US+$OiMT;Hzg1b3(*{|4%l<!nZV5Y%o5||w_=_`9Dhjp`<F!RLsu3g^3|Ga__QaF-CqPRUHt;g3hYQ&_EM}r3PpY5K3H-3E3vZO|a&;A)&MAUL4emVJNJajrvkAy<1r0z{m2A&alb6^>6<C>h|!Eo?SX&#XuEmFyg`~av4xJk}+A{E^BhxU4)@W3TyxS-iV4Lx`{v<`2cw^9^B`)%WA?+k>dvlR(*6{Nj@5r3Zf&VON4`+76$gV}q^S5T+C+jj+OAfCr3M7%PKm?}Z;GJ*ldTfI(iUHDV`^_}0koN)rK%jyjwGh<vA(ajwR;eK`}@=-HuAcubHS>7u@o^TdQ%dRVUsLm9ep}fIjl<&QiPbs`uH;~dnIY>J;;Xv<#tY5>#D8J;E04Ua|<gM9U5_dgRjC@L`(~*BUQACGT``7ZfF_(<1^4n9nIE!_PZ#3T6@cTEw5>a$7svQ%Eo>#uGXh?Ea*D2!;H5JB(k*yTEArrj*l~S^{-TAio`>L+~*4_cOmllQ`%xLUTJ{DxGwhE27(Jn0-A5#jvfLEbj7dwUQK!+Fw>A6y5L0tbj6>V8mh$_Ms2U#ST=^aQNdzb?eqZq40JK`0y!!VPYiuX6d6GiAdg`35ad+Izc1D9L+cE)sBaFBFQ)!N(Wxeg=qJ#T1ba5K>~&{sw~u{<L=)3-dp$@?`qfDWQJ%6jtp&PkMW=EVvnYKpwI^BI;SO0)DX`Dk)(L6LS;CnWo*goZ<o0N~E^f7}ZuT5bcY=?h-0M%sTGY8`Wefihcq*}Tqx@7`j13z|lC_EImIkbnme5VzaF3S?FV4BVf6hb7DBIVZ<pdlPO2cC3tIaRxY^04+OaM`|Q~Nu{K8W)uK2WzW0I7xpL{ZZyfPy%xsIjQpOBYyyX=oI=KmMG}YqwBr`L_*Iq1&V!A^(;<KnU;ptQDr{FlT|-S=!N&f6GZhW%>NRREBw^v(ZID0u1<&FDv>yreYa?ZiwLfAJm2&rk@0t`YGYBRR?$6$O9@ARN#?)K)_}{;T=4Q5+E?E>R8j6<r&{%$6;fj?@o}q`pdEg#>7ITP6`XeG9(s=D$milKE=ph(V^-M2+Rwp{v1;GC#R3^VmCxUliBJ_y-jqf{dO6&t0{%k-Ci+*k5#VZ1BKe+pP-)uvnlSOa<Co;5?Cfsy-e7tVFgP=}5xugS)V?9()E@0pD|4{oGNR&Y5PQn8{^jE%tWXu6td5{)6@Uo}_Q14xyRK_B+gh*`P?cGpg`Z&kG$9X<?Kr4D?7tRb$xXtE`g_KeznNno7@}p5{I}_PFZl*Ll0et~p0V_gqHo7q2@3kL9B-DDJ5pk#%Ff>I6Pt|Zi=B^6?7KDwJVy~;Z>MlfaQeXUV0f00VWR?@T(;Dn_HgWr164~*NCT=zj)O5B<ITOwhk`K$@a5x*d`9}MQa*fh$DkW&1Mrskt8R>iY9yiToKi3Ws1*M0y<3GxiW1QiWkU75R?k-`d6d`3%@|{xoc-w#WeD3#tC@CwGe*24yg8uzzblOzw*#5!z&k?>DpR7I^LJ6JLp7LkEk5w{-^x>N?en)q%FB>w9PI*=cqdSD|ax%M=k3Q$w^!<zT`#qn`Ar3V|?iio;eC)9q&W0`dF^uoM_!2_*&q?2#<&^V%<D@fw>?fyulO;qyBqz+2%<?t;pZ=4=r`&Kpr4v5>*Y78VaXzMWuaHNMGs-#AXzLz)_=y_@r}`1{`Gk~!P8GE&DIk~9G3zR;R#fWbOh6_po|F{KKo!YS)k%y?dD@}r@N|r18s}Vvtt{%~t}45p4!}w;?rYv9tqQz0a;xjIs;<gzwWv~x0Ii}c<Z4Z|SJgpQjZ9!=QK!0D%32qXgqY5fmgHng8{;;2@G1e5>E)6*VBl(sQ!iL80d3BJ+rX+-YgR4iTxOjrhIzz@4w!&U7A6I%l_bJMB2i`WY$y{Dq@-v-1}t}}gk}uaP<+i4{)J9lzoQ_-ak4QLRZkhoau45z%fKp!bwa0FOD@m~OqS{}NC1MNl&lPEl=1R%6?kEgWhJ1R0K{WA9R`|_x;eGK%rOzn?xt#8(Wr7DR~^~ZIsm3xqXBQgZm3h;G|}a2C`8c@Ij}cO-NL%INzP_OH$O)O>(9a=37&4EUs(8{;h8l^trBu(P|=ou+^`%@aJvc?FW^GV2t((aU&K&x0=<HVjs37bA1`9f3nr{<J8#754JC;t4RiC+p?wrA$O4f~;GvPk_zNq`_VRmohk}#Hfe(sBbY0iA*QsVzZ??199$DA0V5HsZs>zwSq$;yY%5o$aB_?X>s!()mRd-PwZ|p2{SV?nxdEB=~J=x%dPv9|YNEn!XkDH?saj<uKxC#3=HYh(EnyNc&Q>mCZU<_yb?q+;ixpwFuEe?Y$;<{kdjddCsW^t^%)%|LHd7sg;&tIxTUJi%FjS0Q2(Fd5<`9Y{W^I$&In6XS6Gh9_>W@g-ac4J((hVt_UvGa1Vw`=J66CHlA&w*<zE0Ror;NWN3T@Or5Oe&QL5^gt`y}<(A-+V4P_PzHRnY(t~b+y3Y(P*FFD0R(uwx`jh*3oRX$JuCa?GCvil$xl?2Q^S@cFO%cRtmcc3I*4!W;a{hT-&Jj9sl)B<aXGSM4!uL%myn{;@E0~RAn5taiK4JwPF-zWGG-*b*CDbgK@D`RN@J{h)&*ml}I#6Zo+EX4SdZIP>=MS$k8}$zDGgPxIN~uE2-+pbedg#)d<K015}jB<U--whWw}fNIlwSKOP~P1?l)K2r;02prSwdP|%-*{vN`fk*RbQl#G<$W1LVroiCr6PT8@U?u;}_Df$1+1RWnC|Ffx#Q$C(e`QwaD=j-V%Wy61u9sjk*=}*1ogVf<u3479RIOWq9VZTWwlvK9E2p?q_qvUpeIVt4H(n}&sv|3HMk`l{WnWr1ms#PkHT&B6y2qmD5R97-mR=v8?vRlW;emWeFs*=^njW9}SrodEFo&+ZC&3IZma-0Jn%ANI9(uie75lY&YnPjxg0WEJ!877nU_F+D<aq{dPqr-aSpdO7DC7oNopHH_va#QI4X4bxvqi3fMrtz56a1z7ZedWMh&8RF99_((D*sKJ3N+lWr0001UKmag2NHmj(W6@YBN)k<xd_s{;>V^@WI=nA1<Wv3o=h!Faytcx&>ur0XQLi?dVrbS+&|7x~f|%FCUz=D*oLsz{&ad;Xe))waqRF}fd;YgP0r>N&=V7nSQVQPAIG?zJ_)cbRH57(&+ePGucdvd<GV$oY8Oqs0`*D6gJXme_g77S^8o4vRTD7;filj9*Q?ew_$m0g~D5LW8RLah-m4H@nq@76Y(#Zm5wu0W+d&~zYD}w;kLtnL7hUz!INll~09B^NMq42r<ob$5VG}!X&tm4!(5HLtADiicf(k;b2`RWSWX~ClE89C?+%llBFd<VDHpA8J#6!rvv4oCiQZTEYJ%w4bG?V^`|sf$X7Q*haT<RA2esKU~7O8<K)k+%fV4=KK@da3%}=E?hYFmvF!XQ5k?CH@bu<^PL7DX6F=i`W&o!&J?yINLkH3UXQs99UGbe;OgGX3LL9cxk6{$Us+X3L&>xvig0%uN$UlwdfjP=Vx-z&p3okYe_<pM3mfc??i+eshtx;y{vw7m;r$@B@nzYfB0un)D!`c&UbuiHiJ@|>EMFS7p%5-lX%`Kh;0FV&inHJzX81#h%I!s{!t4EAEWcQVZa2-hC%Z;4g;u=zfoq?0=>`<LTcVG92bFhWGMmg^$yTbRcud&PCruXNlm2J{~_`)2=w0Qk=$b^Umt+8TGep|S&l})Ch9Y!KE{f@d%y^TbtIBH6fRdp$dlh(6CV(?FT;pNw-QLA8j-P<HpAEX<PApN;RdHJv`W;NQ5w~pzfuVGR`nL+pWXk1jeA28i0%mOW*+SkzGaP&2hyuDl6F7<nqGze1zN~<6Zkm!-;BwZ7#|3pvf1U<7AJ+)0;_}!=Yb_mhkb~ad{^i{KRE^Xnu*^p0&7k+k=E2lF*aR~$4DAlZWz{9yzdko_3)dxwl#qr{m>@*wt9P7?qpM%6E6}#8XCyhhVfVpI#Rmn^%HRH8ATup$<4{M`%CYFXiSp}A`}iWsmKg9jqJ$vo7Tz?=!2K8t%@+BpDtQJ@Kj5RRBY68&Oxt1i3{A2vWc($8Nfnq&6n<dglW1dv1M7qM51rBu&-g0N;chGDkeS<qL^vXSN3_T+NzjFuX~C?Uhg9TqnI;~tflI%5Ts7()*(}60qz0rXws3Yfs4Pa;3_`yDAkM-YV}hH#h#Ox<P)_3jA~jAsMQ)3R1J9yPrM<R<&+jUwL9Eho=gZKBL#k()NqCSU`A#HfUU3IB}f6+7gj-xhWyO2WUu=9c2?Vls2uK)^A3{jR9d?>P~Wmx8W;%;#ZFkGFT!JpzZg);^N8~#_`o$bdi-j|9b&P}@A@BEv`EOhc#T=_@WMPZqDaQrZask_2=Y1EX%Ft*Msj_<Z+ZiCipM8@`a{Az&#`AX7~WN54EQS6Ax!_0IY!iVFVt;DnmBJYaK&CT1}j@hbj+E5FSmc7usUqU;DiD;sy-Bo9`+_%f_BXB(a%!T77*M^iiFmZ$;QAF25xC~caM1JG(;r#qqqAZALN6@vVVhxHwjBmCwlF&z)(sGaBa0kR@?+_z^j7cmPa63^)efDDaEgE$ttY1C-F$(iKx@OVdtq9`Cj_)6PV~+ytwx*8Dzf>hA_qvxknQf+zF@@<{P~AAKLQ`V0_RzMi;Oxj9AMNIG%GNLln|`o<uvgVteUCQA}BG1!t}aRw7l`nW3p}>~Fv+BG2F;v-(WDGS1iGfu#fRB0}oa==^}5tY#9|7S-;-re4w4u6kN_NtUmMNby3`ZAEe~5rsQzsl_5v>neq0z@C>_1mJHFm2IpMBfo;qkhYgIq$#TjAZH1F)D#L*YC`HY{gz_oKwOGF1f`X_^Sw;yn%Mf*g8&Je8W|Qu?(^5DK(!ABGRME5=(|Q)SN2b2=)vjqVT!fJoquN-sELcp>JGYuWHGfQWShZJ@-@{{_~`0&7lZ~Dhj3}<=cBMK_zX@993+~gmJ3CWh35%0T1qf48u{r;qO?5EV_DJgtR&d9^>-$?oh<5$U^@H~h4ZQ2LMIM?oQQCiXS*{=q1}&!-Gw9Rp(5XfM*?DQJ*r6G7q>o&-%8xxdY$nUNH-fRkY1~9{Wg0F*#(D)c1g2<;Cs*~!0Xn&L`bUm+)Qf884KMjSKKvEKu)ODr2+0nRCCB=*Uq|4A$@f}ed}J<c<z8DAk-~rY3&gS@hkCC<zeVu`!Q*$CR<U7z2whTd33ATHr;zO>d21)uLv{8T_zwzoA8g$VCBtma7ezOcJGF=l$nZ!>pDMbJu=bkFI#W^We26J%_L=K(H-njU7zJ@6yJDFeMli|=xdM4xF+*m<#hZQvHy70%FM>#d1bM%SqW^-!(oA~X8^qiguyewAfPozYYb1WD1fG9XAA-#cn9xhxB^FsdzNV&xaA=T3l@-^tA0+nMS=m-jF1xf&Ny&&P-*crB4?%KleA75XdQq|1Y~=_;*=zzW9HFct_yDFZEu-Czq3f<iJJmC2xMk$HdA&96_Jq{@(+thjXxfK59<tdk{^5IQ&8gg%L}ViOsEYDN8wV2AgDIPt;EM~Amx#l%K5Yx;QZ2nA{~y6L^j%zZRpea*m)v(gRk=0wV3dAyZKkNzXmW>YpcE)F$sPMHl#zI4FU8C(}cBcCQ?fzuKZW2scsOap8Y5W5@9%!T89Q_qe{KdhNd?2(ZTWK^(0KL_D_OsXj+|3vB`86a;#p|E-dAcdM&gI?GomjJJRri6g5>u{NRQr0A|a4RO;IZqHv|nLZd_UT8^f+LZcRp2&!v98cjo7bsG*hccK3eQV03w(766Jc%qs7Q{{<s<fcadW}b=_Ra6e@<y8xMT>cVzs_!CnyCM5(eY028mF(#5*cX2$LO7BE+%cU`x6!3PE^TWj3EN#!loLnIj}OzhXhF^jEH5(p=rFrVb@qM=gP(PNv0S3<GTF=jPWHO5(18oYE&z3Q%`}Kc-w71q1uiMM0LEGwO`*ny!04sN>O~0p53JcCtya-@AO4WHKzj^70hGxTB1e{Sf?IP`t+up=VrP{LZUGgg+#?<z6~=*nF~I6VsFvYO2Rm*d7(VjQ5A1c<5n}hit;8#Ly#fUHARu6X#pno&5sI@buaTgwd5LoiGdO9GmV)^`PO#(ihsJ9xMu~YHjebX?doMbUrW!<>O-TsCcd=mIe0$5w;Zdp{TX!0i#34FhMXGw9OL<v9f1(54ra5~h-plqf{_#auu93cI0%nc_a}BgS`l0<4_~B30ep0rCTR8mp^TRw*j_SlYf<TDjM;G%)CR;Vxas8nm_ouMn=Low=q!{%JF^X6J5P|<xcwl9Sby%~qd1hu2FBv`Zf!tCYbS@AdPU7p=zxd%GPCaU#EeP1l>V=AZR_b6oYTy=3UiL$mIB;04Y|v}eJ4G~k1J)AX3b%a1|3Xlu+dlKB<2KgP2+-B+vY&+*3~(qD0AMTIni7EQZ8FlIMs7$i(<jgHtT+#}&L%PreM2kfOY{hk6Y%_ae5}zkcbDX!u76P1!p<31e|i2W617q+-qt_JJcYQr+H$lXXe;p=<f?`ZN3I$+UYMAIW3vE`c%{QP@(*JoB!9(Q--?V|a<yC&!!LxPq>CAA#JDM?@t}G(k}m^U=0!T$SvhY?%;Bx_3hmgP(r2Zp`w-kGgfkkp?L&zE88h7%DZTTM)_Y!<hFYR-gH)qkvEcIxKUukSM?0EAJV%aEq#b?HhBghLTH2{vl@Aa4FH+Hoh|g*ykQsjBm%iWR(?)Eorh21^P-!VmtS=4T?KNfhhroqY0+U7DYn|Z7?jYka42P1sApzuS(I8VNqChVHEh{+>2hmS+o!d8ez9r-QSpj1x{;bZto8?>0JTZWM1`O@8t4!YXiGw7^j9w$VG{Svzn@?;k59@m^>Ld09{h+)*4Et$Ah?DGzB(kOBs?IDmbAy<$ftea^&=Nx7U$9b@*oM<1&aSJZz*_g=m=oA1d>RjIa0=yu*pM+8Ht7x!!gqU_AU_J{u_{t{8$8+<jnj^Nsvn6%IlcOhnyxLeCo?H^T<_#SKm_bp?FFTFo}2;6fkG_WL2Zobx>w7?JdswLSpX#=#}6o&xd4DIDmMxpafm#phyhH%T!W#90zEgT0%^a6&mgw+b|yEkD6GT#6UzqcSt?hx2idBO6iA+%$qga|B6RGx=NI}Dg<zp1p}7_wCqoxhxaaY(&d76tQQ8P#qQwV4&2=yB2Bm8iX8MnXNmFGYg*USDo?8l1;vWmAT)j~sq&^^Z^RuQ*LM_PBTpQVO+Tb#5vbK#Z%Sv=_Kzd#yx~k%>bd%d1u`aABT`b`K(IY*MOQ0aWgw)<?F4l#Pa%pq2bkw?V0^l8xP+80U%WU6U{r%Z#Lvb~;6~yOmJb^5eVp`MVy)};<41Bm9WdGM22i7DFqm%waO8S~~U2i9V>>~`W`>PU{lsyKUPnpg#Vs4t?sbv1%f<IE>nuUvPKrkdMNd|^jqF0FG`DQ!{=X*aAnDVW!hGRzmU-MwbRo5u9)#`c);*4a&tY>G}Db3`W#AYHodfGJmHcBKt3KFF?;q;R5`WnS^05(8JR)rU3<rSM0!?AcN@HNS<^GjG^1~?w{wP9)#x1p&=S9m)FN)SHO49@?$z0zE)?Espz+)=a|M|2PGtFa@mi>X!FA)c`z<QK_Kb6!dVb#1qTIXf4azk<#p&^UCSNz#L@KDO%wv--N55$xipf(g1!)G#4_=_JBR3>OS_RrY|70=w{%Kyu(C7a`Xvgyj70EOn>Jp@l&Mtjn*5qvYpP$o15Ui9mOgKHcgpbyWjL<g~$GS)~tQuNyyEi3I@_O)}OKC)h^LHzR^+cJ01`QY|M4SZMYcc^p$>qQY}-@~ps@&<9G1+>M%A-Nlre?TCcCF{5H@?ztq?)D7Q(*k~O+Fa5-a(*kAs$?<n5SnDLNHpV8RNfj==dI+5YM+RZXsw2amnVpV0;O=p$$Gp&t?*F4E7@y&4A)lCCcEC79lYGubH!gxg>N?(}I~l{>cKZF`D=QsimZcrFB&^pD*vaHGa4=(UNm-M34{bDMALt}e8Ox1J63ne0R}V;Ze0M!f<lv^S5)AoD-AaD&-;3FBKN$(S>LEmpkFBez%7WLa{^L{UXNnk=IJ-FFu6Wr8!BJ9)Y3)VdewfOx?f+9xHM%#E@YoRs-ZKkVUjWo)c_<ZDt+wF7b717f8d5E_{d#5JAe0@5@G}bZ+<Jdf>bj8_b(+@zzjMrJ2)MyW>N^UxUHWZERL@-dT4x*QUUImf<y-L9+Z$1Q_vGa>#yK*RPU7xKr2G23C%pk7V%`%%3?jR~_DS9oafd7&fJEh6-IKMBYn<*0?MIS_b#<MRZ)HJ60ALSO66}hU!lgA6f_aui_i~+N9;)!nkC>I!g{f4-d61=18E;(@zG+zh|AxeLO$rm8u7e3uK6Le?n?Hg&208-~)8WG2xrdpkRV;5CvTHDt`qG;Q?9X~a`_GK_CEsy4GU*2+j2aUH`SH6}%!x9Zz~-NE#4c-C{(!CD{UXcqntT5$K&D{>;-On5{)Q$nP5GzFu1S5Q;oh(`H_%^y)4Rjfk>%hNS~}$d{>lC4SPXx%tlYHy-v)`2^sS$XG~+?OF+Vfr|0ah+;Mq;1oxx>%e772YCc2B48Do$YUe=D0oxpLT`Uy12?Fn*Xpt9q4aqRf7(tsv4_#1G(deg#9i=gTe21Z{~tm6qG&)0w^T^sY{;v5q{uo(EGy^f&Ot~;QqO4~Goi67?>v)?;+gF<zIvbj-A;^$p<8p+ou5z}Gm_BY1zPF^JP{-fSc!0q<V(z#tG*4Oc|VvkePp*No69>%e5F&+$Aw=Y!ckl9GaQAp0Wt#%DfaI^Ci5+fkStH_gpH9mVzkbDz7?d4c{gEvsq#FiAM#uc`aub1vYY1}srzX6$TDyY2Cluk{BQco(@0;&yno?tn>bcZ6-{9C-?tIOn0SAHp1l80ZxJK2iRISB*@zbjpeRZt<_hx4h@is#wZ+!8PM-}#J{)3XrpwcG*P=pt7;0|k#)=|T7yo#|ur59#ZV3IpS067<uVi|sTB`0T7Yg9fa?83i~qt{L{b=wbeQ0j$*%T&LDk@AyWIX~y77-@@apAbLM?U>Q6|MF<!n+<h_F7Uhdr8!jj=qVTltba7tr0V&_23+K2css{Y+>d+~Sln5KS<hsuJA<(fU_7j&}PLY(xT;kn}7Z1-3)XL^rp&XTPTv8U<jF#B)^CgMZ`&SBDDT&3!z2Lg<fld9iX-)q`AUA#4PH^+*%Kk#i2Q)B(3B(ExHA`H^2m4gsZnR}La_>Vxon$_Q_TJvlOUQD+KA`FoAR2a??f_HJ?HvpfnMswr1naIThI?_%Z4zk=K1Q;;KAUmb*z*hAx{nmfp3t9e`JM@81O9924lLHmAqznhE7FNsA?EC0WT^I&Ms_&-^@<nn{o8ZNslfB00BVICLMMcw{G>R3W_Rccw~rf0c8ASsWEm>}Nr?GOXtVr@TLF5n4Nyp{&)a>T!agTk0qkD(xrggTgU<<%viXT-KJ}a+@5H^I)MDJ$@TA?G9qy~xL09%wcRu#2A;(OIn?^rTBDKk#lXh2iU<`rksvn+~ptDf{$XSBmzp0ZD^D%x-OpFBP*MRP~9z@aWS%Ze#%2B0yp^ek51W#KLxob)Q=0B@PeNM!$aPc{VJ^0&>3Y}39<mi7WHp_w(l?o{<7rU2>ui8lG*t5;Y3!|i~H!$qZyf#q3&LjJfI=u=Tbik&;OR|1aj(i?_81Jc?6-YcG40}5!S&2x8ddWzmiF1L;;Q_erO+%Jyc{ny5a+9VcB9!$>IEaKEE1$k8Ih0!#^WcQAvqi$hWOwDRXEZEYUTaGOLPJGzfW2vE;`y|%J`l~S#wx}mSl4=sgD(3Otx!94bgAI|pLnln6h$87>2xT^1dx^-hXY5S4cPx|Qa<fU{_tQqj%)@F?`8Vf1wt!On^F=#6ryRD)#$`Z*^`Tc)soOTTh(wy0ttamHTDcUGgtJk8sqMiJ`*kk-JSw%uOYpo7et16QIz02PW>97q5J#(P!lP%qoUNz88A9EFewgqkE{<s+`aEZR`H6BIqCPW#Ug?yG8lx?$MxGchXKz>*H)v18g@9<Dg<8dWkkf@`5p(qTT_Xzvm>`G=F)zezo(IbII4d?t3(fO8XOr^KzydKTvLMl<7hlo)#COS4xs`)RhmHHlcBX7sg0vTd>jy1NYF}yO0^eUW~@d7F-1D#;4apL@`%WsYDiyF!ZI-~0Q@-1E8cYi$Rc1mY}tF68hl5_2`QA!L5={16V+ap(w7n!tfx)F1Qy5CP_dvr4sq4CVbjUmAD(JvMchY+|A90gOt5+C{J&0NFfb`65WsOf>)w@|v>kj=)O=z~ITnQ|DU+}7%HkB!-O%<E{i`h!*9ag&ui+*cc`F6;e4J7ZW@J<gfQZS(h|B{n?SNjLLCZwd&<JrUSfwh_-w2nqCV`jK0Qqk_gGLBD<V)FA5=Mjc6Hn)hk(#}H2SV7)3nkSlS9SeP6d}<+oj?2O1PpRYlS9~q%*B|cN%v)|*A%8Gy?!yuTG&>PRBs?!X7q6l5;e>i6>&c^z(^es=U#I=NR<pgD(C(JN?S$wR-rTpKCE+y@)S#Zd%7ZP_#SryyV<V8axxecj+#-F>!1c##KHirBROob!R$G^p#=;3xYx#>uSj&qKz!vuxpaz3wSmqTf{*YD9gIwr^!T5X0|6cPTgt0M_4P)$8!xc5sIzO`f1S1TSU@(;o~yg=3w?QJ%IaC!yT-#?Qk#m~VuHFP0yOyHg>f#Ed=t^>9c-l%1WIztv0ConOh$5_d)g<lxTr-%oQl;}^N1ONg5tq#Ybuggqi#D7hLz5b9)xhDlKOLOM7NHs5iH1!!quVthN6!XGaru98GoJtp-_T{!wlJS_I9gSo{^_L%ZEz}rV^fRNDj7rBbe?VdsKyq(`W;SGUkx}R3OC3dZ>sP9x$-W?b&V(7lZD4h_lE(b?0{rX2DZt504a%itrXOn9&#fZfJ;))7W6hw7?-_3jQHyG{6D`nA5kK)!$eWM?X(9t7}Y-8ANVp!CTt!XcOmaOK@9%o(rki$$`e%jj9d5M%Y6BfeE(6pZ)xc%EZzhHS>uZV~=_aCn`Mvd!!b!Gjr2_O<h~9S2~5hIYhKB@0HvFtNKQrD8}apV~Gx9hV?gAAJg82AzGkuPaz);l_K>1;;mkMkWL&a)jYU=+$bY&J=Tel0kxoAahM3va$oed&GGepnLYG-PZQ!=fP!E83)NDG?%L6n$sSVa1?vO*&~0;dwm2pw_qOaHt_%6rGl6ja>=>r|m3Tv(B3yyceWKd1V!9d-fE0v8?n4EZ#Yo}{7wg48@(aB4MUgqQvcO!qMY1Wk$K;E{e$R^-F>utv%S2km=8Nv2YA{JfpGQ6@{{G}A8c-GcI`UP#241TG@t#QIzsz!HxdCBjHLfs|mr)mFAVd!<WLbeWRQ|GCpq_tKQc~pD6=WyiVdknFX)DO%WhmKlAuGFi1ya(*#s5KwB)9kb!d`0$%Av!A%^4dzXDLSG3(&y_w-T~ORN!<8vqNU8%)xu2`7z2q4`YBnUx#qMNs=1d;lLdG-(?7`jF;i4j8=O&U_d2pfp;s|q`UpB>DQs6M-o>awSWli({!yR7y87PNEpRH=sf6K*$Z0`{l2KQ(%Wzj^U<MAj^}mY=9K8MU#n1bE>MuY_i$($Z@j}>|7WD<?-~e)VNOUjbo<&zc#PDW?sS+EqVwh5b4*D8QpcHuxb7gLs;LH3{)Oq|AhJz~=`V1pnF%E6Jm+8xQzwzLbi%ez-R<DE&dTC<e~Va;>C-HQN(krh9_f5g?KEO>z9=`Q+(*>-WwN-2#DOh@7KS13=`?5i#&^QK>oLxod7!iCq~Li)=Ht#QZz6@LsW8)KWo6!`m8KCXnDBD+oUjD_iJ6;VSyh5dyw(}9n=E*h@{8o~UvYj#D8-k7ZV)+iiVr1YMu|iBo8}<)DoTkHZ!i}7I~H5am>buWkqU<?<uycfM~g^E7T*z>i^=-Jw&}~KJpGiCb*<CgL088s{i;;{9oZ7v3>5h_Xhg_SbsurK99RUg);d|aI6(wCS|UzyaOwU=FEm*dM02}IbjD#&P#{RXAIJJ}YY=2+qe29c71;tlzRt-Mp+}_X$<-*?(lQia5QludDCSGoCq>`6C=T46?0ODDGQNwX@h4dFId);<sD$G*r0QXQYDzduRyso)D|9$-A(A9z-_z!bI<`QIMq!Kez?mE})gPR)(JcUC+<wYi{~nZ#-f6eTv9<;K=WEE|I0&f_3-CsV-iuLicJ>aNcbUZg#VAxHyKFToiK^?MK=@K_Pf`8ptqIi_h3qL?t#mPSd7z0gGGRoMW0BXy=1;5CpCNgW>X{`Iuwgc769}aO5!F=r!KV7g3J+VGf&s~*)a1_q2Kk9<9e`OG2w;N-WTRse-4?Xpms_@OyrSX2mtuEGDuMMFYOvcsx>~6BBb?hdQ~wjt4r@!h*`{V`2+Fq;HV7z_i)l|FDj+M_pEw%<lDlUR25+5hq1x($mXSc1oNg#;oPo+-p!$Fo+VD}Wf^mdiQGK;5UyU8>dk%?K5P4!lb_|WY6ui(LTrY4wHs}&RLJ=hO8q!WfeC_92>W$2K&(e}h>(6lDc(eHzH_;BOZ2}k<D|t#~R7dtu1)H4+7u_%CN9_7mrpj30C^*oaavS-W8=U;CUO%r{5+n;(1f};ebF9GjThbRX80!wY2mNSb)4;t}{)e`uwb0Z!1ab|!B8OwIq75xhABlLkGztL^QcA|SM*P0V(?xW;z()bz%#3ph#TYj^&MjFw*;^Li{t_<zD18*5869F)*SF*bmmv2j#NZ08Rc2jDoHSPmRg)oFo(DZ6@nZWCEqeCXZ4CUGoDV5<%d({c=9H%W&G9#C$zp}<Viee81UD2Yg_UaloOK0JO_oTF*LcnFZwwo52VhJygZzV<guL_ap-j6KSHaO8<VR<!NOBRaYT=PuB(eK`8c{npbUb`Z>oxbDX-l0G)3o^`_Xha+YWtD|5FFNiFA?XUqY~YPl$Ml)CX!}WIyG4D&-2FtSK0^qF)F^j|B?OymT~j^1sNzfh70211Q&ST;IyX5I1f%-bSX|2CoK<qJsOp<!V&EDGiqKsX?QT0#&$f_#)22w<o<lr-VI#q5bNnPx#|a-&qF84gQ78k;gNel)KZ<bSR>Q|0EYS1aOcw7K*|aWBfgPJESeHh>B_N|Byc!3(us^Aa!@nj?MfPd80s-g=joAB&!9G(6so)Y9Qy$Bh(GJy4%&iV>C^^TE`ewcP9xf{4Af($%_*MV<2ou?JW;cOt~(SLMMJgeL4yZpYYV3uM%~!E{w@P?nBjiTWzc1N-+h-*etf*sj((%#Qz3E-1Z8C!pJN5d{{kXC+`$%ecsuPpOA~r08%R8(j?G9tzUp*j<e1sn_<A7!f}82zW&O<h?*F-P_Kff`xAWDpjHS1?${oi#U0fd%g@t}0toMW4*0HeWmlmco?zq}8JMlq}N<#rxFO|TvsAqy@P2zBn3pqN)A{VpvYU_{$dkr5)YZP2{wG$1Suc{u5h&+HWdO9gF%M)a)Pvi3oEw)LGH3+fM^OUBhquOQo^U(?;el(3=y!|CxU3#Uf4>5VplX`t_N4<0AzE(_}L4NA|`Dw8u{}L*M@bMFn$nV@O4ahR~6g07M=7ZSrnQf0r#F?C-i8;OyiNAc9$sr{Rcjh+x`RJ<=XPyj{&Dd_0afsbSfiOme>e?9sK3Uv+_amUd(M|X$e_LyI_YZ^eCQ$jne#7aC3Ot<>VB|OHy=*xp6e9SY;pS{`f^`UU7h1%keN5+XA#0bs3r=$#$!^@|c}0_V$xy*n9z$|>HFssnNmhC6A=7rKmMXt3_wqZa$so4ZijuJF>B%LtaMPs4K`BPzp-sd!UoRDK_WIz6KG_>{d8p4g@nB)CYni2RdZm2-#RjQ$in5uY$m6pA1LKX$o}-0tPNSU!ZRyHFFS}KYcCmG>!7-d+B(({|n4SnRNJGxjmwIT^|M0^7&l;=X_3J|JX6nsdBR@HyoH1TDa+p5ot8t9Iw_AB*(^`5XTM1dNy@8CYpdJ?YA&V&~N@91uA(Y~3UnjI}#7}KVnBLTam?^_l%M{UIy)+O@%alg+I?dhL^)K}m`Z|O*g$B>u7j1c0nUePuh&xM<ig}OaC2RwgEe>B`E}7?%oHkyQZ^D0*{Zqpw7kHc|eoZK?PWWK|OqiZZRyEm}hjZU)f2_r{h<ptNym%Te50_biD;)|W@7N0#N62AVCC9uPJ5ONba{@7;vrr=)y3u@`Gl+h*@R^ygm1Vf;|M+`dzWK*_;d}2KQvqvu1?(t^pR9DmE|{Pz@^vz{Yqe4Vu~x`f(2MUeKwpD!s0F(-hsP5-iHWJ_$wMEE_yVZq)xzjkL6c?jMi+nDi3%{C^*?wd`dEwvgCEWR-Ya>h6qX4Sr?D~Eu&E>sH(Fdl)GI<(%~1=H=`BLGRDVZ_``VmH`=FI@`1hWFKmh8{OKm*7JW!D0n#pU?sTy6AJ%@qsgqS?w5!n=H&B+x~^edU|yoTD@rXR&H1^N)U<xuYh2$IjQQvz8xrg78IVia{0noSM&&QAZ5(ub7o0{JKpFmii~S{@*C43`MFDB$XViC#kAFN--0m*DnALk@IlQu|AY^<8j^vY*sw7w$=Fr0kOp2EvfO=6tl!K<GlnJaE=S3ii{=fARsPJCs+ya!c9#HM7$6xS}gVwJ2PDn_F$!#F(#{oXdOap_K)|XX+d>q|o-ps7jP(#SPrX`iJF3ByB#y7+G>sV$B+EiWkftxizGigO#Ce;3FoV9MNTbACN!IIiN<sa^|GzkepPjH|9eOIwIz%1`v6e_5FJpxW``aiMe22*%OCUL(g9tAQQ%)pry&MMX9yl0pNW{v!yVg0<1s$3_^3?&$<*@D}^LSN=<a=e4>TxNA_&54BlSZO;JCXZ2FBMS{2Jd#?EJVJRyaV0G7@IPIdFd;7)L(n67(b5USlJE-cCmBD5M->WIhLg1uZdUB2Ay#?*IxGQ?rt0@l{;mz92u$RzZcDiSP|0;yKWr!0o#()d-<VrL+RNajjV`iwIh87ixVxF3+z{fpS$=nJA~9!x(}NDfO4Wr0+qdNd<fgMveM<+o$n+`fkchdLZgb<^Sxe8=&=>Q1U^pg>R};{tFFC}uN&A*4wFj8pN@;+W`h3xaEM1H7Y9f~=oIFhwbBF|MtzNF|hZT#}_ll1<(oQi0V}*t?~o^}w8-R78~P;DCT2oH-8a1&$YMyf4XMY&h>CkaPPcRL@l}FKo8_gi+#79H8awTRdQ@2As&NhYXzG!b+^q6p<=1H}(pAr3d$PR=r%da4&ATl0z1)_YL)rMjXwKy+Sr|VLq~uYuSjSy7#M1^{Z>!4V+DPdX3VH?|bDR^hz7ks789|<&SqNxf-Lg*AWlUUy6><wP`c*T22bh003xL{^&+HnqfCuwoKNxl<zG4(_B)T>9%W}r#5z(5g$ibXT_k8cbdMP9@A$7lvDV?jL&wOxs&j?MTd=^yYz#2Q^7^lE*^XJqf{hT>Q2}1Lqkv40|LYWS0$7S-At4bw0KwWI2$e*;SRYN^dKH-uE!ehiUr5}+6g*YjYfgR9bM#DEV-}Cx3nSxN%ULHk|c5a1Z8gu_YxgldcO1n%fDHsNUNCNJE03tL0ihEP6dYbnEmnEKh*aChV5vNVl;}6cE1Ir&=5-DyAAN07~OG}allduhwsqFWV8sZa05YqMOjNSa}?FqnQfjf7nJ!9JnBFy=5agfn2-y}(Q2nzkMLgg$=-}839k#Ry`~V68~8+=UY8b@W@q-D$F>cF_IP7@wEg>s`WOvFQ)1t}>VzjOsI(hu2bSyn5ms>PrwfoR<Cnt(+lt?o{#%cNQny;rO%x7yb1VCGJYjiDK&K0x#{4N}!1*BNHFJdddQd2A3ZK<2sLMHH6yzw_a(~UsSExiCUza*g9Exn(!2ADBQh>>}s<aLowGg$$x4Xw<*(v5MLl=~+&3IDYqGi#LjCALpe?AVf1nr$cXuQ@dWLGfYyV%}FdLbt~FoJhEx%L2~v=p|7%o_%aL(`0y3Km<@1^t#;1S<|9K4ar!&)7ylVDS7S@6R^gA$DXy$~L0%wI;?Y4h-m17+0v8FX-J41A_@qyWh}*YNak{2Y`j(K(DEcu_#XQn$s6l#-gbeZEbKOCc$x`!d<R#fZVgTLV+Ml*oXaMSn(9T+bDcLOhq3=uBp?dRst(_e4!6P>krhXIy0x^WIE~WZ95*HQ$Q?HZJZ#5F@JW>UV=|B!SIF*|M!|O4>MsTI$Apgf-0J6ytKLJTWq2IH71*-`)AR?J7wAuA(YjD=uM|iJ(G6R==>FUo45^OXJ>6LQkvWZgL{>3QMo?7Q9tgXZrRX}tv(Id1>VV^PQuv5!bzqy7KV1VCoK^kuv>(llR)C@-cUSVEw+xZF^UaqH_P+^MQ;J6Y_LGvd(-pMYHiiIunI>Pn*X7dD(N<?T>X}oB~zX-+89!IpyQaqos0);Qj|Du(ncIN!;SdgScYIpp#r{=4j={C6(eDOQp~SyJu}?`#jcQLl-v$Nk!IU)@Jfvh*!poE1KffEOL2C)P3XPq{qH)xJhJc+U{s1Lwk&-D6gaho*Ss`GtZD(zIbT6?6yO$4m!Y@Ki@oSn_IGoGj(Z|pc@qs4B==X(!@BpNr<*h$11Jf{gtJPbFoNiD<$b%lS8N<+o=bwAsB!^&R}jXmgb${)y|UaS-D^0C2TsVzI(vQ;i%rJ(MkZS$Wph9maN$CcZL0^fb-=(%GZN|2a&TC1=V?<!wU?BIm2zp~ZWb;M8k$5&0iTx)?VFG&;9{?j_&UJ=a3m`;H-GjW&}Robo8a}I9jTn+JSxz;q3YW_iVNn#7t4oZwP)i=97yPqIJ9bcLJq=tLrgp~LKG%=p*nkm>Y2A(MNPovX83bpbF^kfZ8u@H<VY_jbW3(^dVbzW`^BY|EB^*l==Bbx?{N&OjyBrbND@)rRBh>kQ;o>yR-Kq8Ty8_sD9H}c&=JT3oGh8y!Q&8!!e+uB&=7&<D<VX_9{H>oZf<!DnoLlGciwzLq%7eM_os}hu2yaEW=}yH20t2Rd_L=#4BfxSr283WConZ}z^&zrcToy{Q6JhmCx|d?CM3>454ntTo{V>E1~MqX3C<=S>3G?Pl|{2`?(fpxE;RWg(G7F=wTzZ@F-x%YyD|ZeLcL>!y;JNQ=7$VB@y;EW4F4;<sLm{!N%O{l^JJ`Du`6wgWR-ZS3+CtBJIZgCQ0@P8M6Gx$S%U#L*&J=GaYTzHDO3W!wN@sl<GS$YMEs5F&cd6ULX2MTn&TImzA_GlG%o{zBs+5ivwg3stwD2Xn6^Z3!sDp1Cfxs-)w*)9B{gL=%+}K(bp(g<P~Hp1kL`#4nBV34#&sFp?!)U^T>B_;7bwYcFR;0SNniGcdBFAwy#?e5kRj=>_>Q`bQGxW#tI{SJC{JWljWPH8b^3~45;V?1hA*DV!)V^1xrn&6{Sanrjo+Wxt{iXLZ6P>3lUZ%BZ)CLcYUou$TFg*KY;cSn6r}+S5lrQm5y`tSZjjDNU9#Et8`oQsnN2B$deap?K@`J9>x+j{qelgcC%NXaH5`gTv2+P5KSm^79jC~BXNgyJ6!Jo8IH*A}h&EBY;(=rnEG%*fI<Qxl1mj>Y%>y9>CLlvNttF%sQe=Ve&u{@!qTk7VHDC=}9HEt2TY6<Y%+tyZzYUt_rhU5MSbOS>?wGBX^?5C%qnUFZ;catQT%(-26JyOh_bIqyIZ$~)=wK@fd`{I41Cy=)<sajupKgsvVli+*>+LBOVoQX_O){^XaG@B3HfAd~D*C;|iHY)qF3jaLD(OW|QnsN%x7-jXMLT2YnA`80<!@hiR4jxKBi#Kl=OVJA0&*^i-ch9D167i0bd(l74W-B>Uw^fAkut~3TD39#*$|7U6D!V@KoRo@tv@Tn8l&{Ob?%$Imkn!We0od*7L>tupWImd@`)YST-`@wmqWU~y(n4&AxNV1sbBg4<9UOx=>$yruv8898H)<_`-k>yV@LO$v|u7K$Ife!7+~H7Kv%i0OE7ocOO>BA3K7aD4m45HYZNq&K6I%lUW~S!gTt=Ckx~C&Q`InD40uV>Nds*{2Z|RbHM+y`5Z;>9xl4;rXoYP_1(Y2?2N}v%D<j*OI#`-^2O*?qgMq6giPN3vWc|%97{$$+No(%SSORK*D8*x1ch&7A2sf#MLg>J4tQa8LoIiRuoJxYnf^RuJ=D|Rruh3$#c@5V-_g?lBLEZ5Dk@ABZ10bLnK5`Q-#*6jEF3X|L>wK*Du_evkiwa=-kV<b_AHv@fWb_l4^?OkF6E5<dPF%NqMd=n=A#DC9^r*{rT{N{&vTK)&Za_24B~vBVJs8q|9>jex2Hiq47<ypX=e#$d{#_u_^LI&ee@MqQI82hypHi*{k~8(N|4`0aYgnQ)-)>-mcV0!IkWKIsc4l1ilr3DrKLJ8|(-3?XA~XQ?(j}!g8w;TGMPdgZ6*hGy{!q}h%WVwNHjsG`4kokEgN0DW+&-*lvskzK3RKpmVka-}F-7SruDU1H;p5<@RJ|q_(CBS1TYksJP<b2|BXde5%LVD}VnWG_L{dP34|C^pybgLwTZnxG!duFtw7T8uQs6BzJ|9C*Lof$?*XYqQrXYEU%zr6~q0fDkhU`NgS<x}LH%Xui?-KI89`GWH{fFGj$7Rh$GAj|FHB{PhVitVL;TVuj1TGUxy3d_nb|@NVyDm_0^m7I^3*pgkx~1z*n3OOeOL3%F!*9-q5@m>j_$UlI+#FAQ?OjYga5xtwJA4(6v3fG?cYp^4D2$>>O;$Cuv>th<Ev=$saHfB_g9tby#Esi{CpW>r$nEkQ5Pr!g`pI2;K$iZ|!h?>Md0n@&>d^JUJ9DSKFYY4kZLXIY$@TKg+eMPg^+NRTt;ryfbR~PDC&S<&_P+OF`C2#(lHdo3E2yfAB=T@o&ZQKIZ@p7RB7$n90=mw(*u8Wpdis2nr2>2pR6t8rT*XT~^|C@MErlENyXBHTWcjo{aaYO;3nYrnu-#YlDzt&=j3ZwQOA`k@sUrk8OuF@-2nJOmB_#lrQQR65?tK*q2%|uS^i-OtHNq&6e@)do#w%kP?F<E$=&0g+EA@t*X9RVqlT&URMhF9nCCta`?|lVSCsYW}TqBznP&YT3znmQB2oTe?(M;6YYqWY&eamZf7IjwnwjY^PfCk+|W;sGqmJaS{n1TtAkDgS|>yTPi7`#t`d89z`Hgl)1j4x%RbfPe}p6Jl@AVI5|MjEqz6fFAQ4Skclmb|VcaUd-2Dk*T)-V(yWDZ5r+_Ha{uq%#zaw0K{#r=7|nIh<<|(h-nYKwaCQvl~F#gxNP5aAdy5VKo(#<Wx;|tH}_dw3<dI+NmvRdg+O&*iQk%9Uz=>Yj7YMI16YqgGTbBs2co6lnC6<y;mVafVmV$Sn%XyfMJ&PIOp52_Gb=3JGD13C~yFZyk0)cJ_}!Xd2;&9B6TxU(++<+<Ta&h!cs>c`~-gPIPKMY$!VjmHB_7P=>JOnKW--xt~>zdcpENqwpi*86V9;gm<<B*1Z6hPaEPO3vD!1$hr-DL@-G!91yk2DB^A@`qWOWPa}D9lZ*NCFOgpr&0k>o@VwJJ~)1<e!+A8a$-#ULhyf*zv#~^uA)=Uz3e^2d2STkT11<RkJC#a>Xc_XLtpH)<3^`T)X#B4fw_B2;MbGXH<wgW3E@1C(3Ksse7SKbq7QiWwJh{aFdN@{DW&t)!tlwB`^7Fm=jRd_AEjasEQvI%_R6S@r`zwB*1CFkb4oKdQ(t&eW4EuhcV<|)&D6M`TTM4-^At2x6bHx|6>K;+P8Mw6aH;>RL|o_FP+^Vkl76~AmSj5)9cQ#AoK)_L#c{k1TI>k|ne_o>E0%6sGGHqTDegC-vHSPg%~mxb!)Yt3P0jV(j2AdSC?<;{)poq-YWUM^_>riEBH<0d&Wu~2hfXxc7MGt9~2g(l17mK;+csRU61aQ+&m91n8~2blr<BLtfKC@n$&OJ>{#oU7{l^MBUvzuyA@*4&2tq0ooE7C&MI^cDPpmhs%Y8l!P)?yiOwNEZs_Zm;Z}k}o$KrB)&S|6l#T614)+0<;3mAEu2MTT+W-trAeGs8~BR(}KJ5DeA4RRpL1(hvK`%5iWc~XUz&Rx(bbr%`!Vuw9nzb_}|iy!;Pi3dA`cR4pa{&1lm|E=gLw`k>SZ=6VBKYU!<@~sM^^lZG;wI&ayxh78XC}o!%4{zmOr=r?#0wcWfqhW^&kx!h$1S&3a>YNG6NnWqwF`cJfI3JP*#|`KXOnwXlq{r&GsKhO;EwSXiez$-9ZUqRJO(9QFoKF@Y?AFsRItGSH@4C=Uz>W^MCS2ed%9;K4wkhq~ZAp^OkqP}=dFuH}%s0%gDa{AQ!0oN>wDPrgi1YHr9}HEQ!rS4m%RR396={Ja;jr34ZtQFR?j^pV=?3EL=Z<808c+8-Wzf)z!0;0P2RKo6L`;Ks6<CXU2eUVaennLggAH$VH4;GsYeT-LtPFkA%fa;el>vB;Vw+AXutL7j$a7)xD-O@dYwt%O#~H!%^6_2T+S7sUJCs5klVr}a*~rPtb-&<R0HyA|Jqm!%s*Eh`8@4CpWSDee#4*$2*KGCH+V$kd8mkkzTEhT%@tE-aYNUvEn3!0=*Bn1t0SI*+Imk_ju$MvjQMt~nvW;Nc-U2+;$GZ#Q@en`6VuIKO+pt$fy`;5UbDWv<|`sILe69*y!VD3R#WAKR-xi-_#=bJ>x`u7B>w4=)&fBb-r$@8fF~hbs;;q%g}WmDv7%`HZr1xKdGpkhdK?_T`I@?>K9%yv6btoc<#H$1|=|o<Ad`mvh7F?2Q`|>%YB}ed#57Y!_X8xlq4A$k+3veWt(U`-wW;olKT}wJ}njweeNR<9$jcD*OBq&mle^eZ9P#Lx_mQU@#a7qn>vr!$&)vPIqNhhkNz_<04&_I~(hTLM_EqC8cv4HP?!oStR)!F9$&sy%yDI{-GwH>LPAfQBhg@UMonlU%BI*x8WqBRbZV&th6N2HyC!!XeMUO#GXD)6234`@J>{wX{pI2z_GiTnA?3PwOt~7qu2Q3_$+)ryvxlyu~@`NLE);6)!4RiNc?jPmt&x=gH)x+7uH(=9I#3op;~yUskc6bow86$5;H(H%Z8OxIXm$*KMQ~bJfPt!Ux|SG#laPN<5WEIR(P5!mEr+RL8+|eaac=+aG+zU&~{FW^0->2P}(PoT6#=*UUO28Pd=#CN$a3to*pw%SWG;{`O<w=)kum!ioikCRw-N~;8e(Jh&5CMp`XqbES)aWXdy=?Bz4iF+KP8GRMn9_ctsZ(s(&-wI68%@9anMvwVjh<3ijX#-j5cxHK0e7RGAloNkK;rkos^_Mnb*`JLl<|k&qPoszqs11yyND<-(~(1)@;r6qlp8s8Oh1ET>%>tWGE%$T(lv>e7BZ8UTbRF+AD=XOJK`Snv;67@Po>`jC{wj|8k)<o(410Z6b`YLM^WA)m7kdo`*F7d-1YSw^{xBUKcXjVH9!q}E77QJKtysSBWoip;}9%{mfd;~B%UybD&Qw#Fc-u6tkz>v7lvhdD=~WN}kB*IP>S>3*U8t}v{Xj0KaZRuWZl#KAOu8Un!4B>FxWp#ul1gtp(xA{zCafxPx(qcxQBFRH!ZHbT~NDsKxKh*oZd6nDHTc4<cIY2;8GPNXsV_M5V=l`a8Q_*!s{Pjfg7dw)vazKU_au68Mryds4?nwzy0#x(x4JCCx)=bSoMDAj`)RCz3_Vz4ITGod%Wl1#dOD%ih5RWub%{Zx1xM;@QJ4NT@~!F2AAy_WQD#u>e%%~6Q?6S+<z{@DtwK{IQnZTY(pKzCGNzo6YN`e&clzZv7zE7gjf_<OEqx3WmT0$pR?g@0jkAyc4`KmvtOg$p19$hKwW3~XltE>_G2eieax=X>ZL(}{BD#ZpSJqT3`n-Raa0s!~wBX1sLL-%^oAcapU1(neAwNghvx$*37sstgJ^5{b<C(R;S~>1xHU-Q^wkxp!K{tNpe)KhYJV_-)14d&zcRtrSF6;v~#2iBt(b1C^4%C`orWjL+?SCwcc$ziXp{2BePKB^&uJnZ&0zczsn*1|d<I1{umpAZpZ7N)94|fSTeYon75rYn^;H5C!gK8G}s&#RJa4WkH4^5~-1l48R2&!T~A5_e5M2T^cypSV$Nk58g~uD<am~uNXf1<tha(!xyeDm&jF?-NHC93+jT%U33SAqOet|c&pP{k6Q2la<DokQ(-K|1d9oY8hRAQmi@Bd1>c*K!h*kFQ~KnSF}iyMzU-e6w#Vo&KHhu{C&NG9(FcXJArroLobTz&NSqHCX)0er7-v%nf6jg?X9N-(d(6Hd7=*y+-sLWa$NQ!igxH)7X~ez3=hctd6uaOR<zGLYY{-lMA_GPv*h5~|Kb^8&wu>?HfKNs`UpjpWAyc-$2m_>81C=fNdY7<coDaYK86KMy^1vD%0y~0rgio)ZPb0A*Lg;f-KIz`CyWPj=Cialnd~_sI35kF8^&o{@^TOiC7^BN~5`s-^HuSe^_<cPp<s&jYD8<~bj<6Z937P#AUYMNmA>_4l_~L}nK@MT{GoinJUopn|xd+3>f*<i=u`8xRMuK6F=1YNU01ioY+Wo1UOV0prWaelcE>cTerHq}iFR6Ezs++p-&5n9<(?(g_tc4dvN$+Z@X360Yg`%BoPVsL1zuarkT@+K48=#Gksa!7-iU`t!Gz}`7#yK>#ft!2`N^}u65)3K?C{yWHs#@NtRwXcPF$zTmorS7qlp;u36cj?c?6O^6P*Ro=zPVFZK(fFE46x7=VNT)+EN!$3vIm{$6EWmPzyYQS024_xnI;MY?X(scNzLeRgjA|Ns@BSoKveZot8LcA)4q_zstcY6*A{AqWGU$(Nr@%k0A>e=2@WL6A;R8q8%r8w__i5EPC|LI3r|)f$x9?nvJ4-H`&*0@T$@#0$2nXUg;Fb(49X)Uo(_aP8)0#w3bkgNhWSQ=82+j)e_IW+{Ok}&uv$Jf-MZ*}lT*GcN*cYCuWd&XzV`+9_Y$w@uqUSJgBO>Di;8g$96da$Hbw(>`dk2GB7ox@5=f}D#lWC2IJ{q3xRJj1ikq<10!hNNy?d1aLPxg^{keUwz>X|mOY%jIa6aGusY;*iQhmdQfpZ}S!kTV@YP{=-@`R!~3)?wBU^ka6%QBgWN|r%5nR-O`M>u?s?tnKXB6R+jli!zz_Mfbv01h#rWyARwj0=1ZP8supeN;tV0tx&eJVujb`drJ`bXT2KA^fk>OE6>!OJWlf6IFXIhI%&vdt0aumtYD6r0^811&73d%?P%XKIiec1QOgcJ-gVqHv{kgdmfKRsysN=zN%(yg~65k?{=1ZSCWS-+L~z8xd{pvimt=#)I{`No!D?SBh}=)j}a0bYOf}huHn2*;EkIAf65C!wG9_A7E`C*sdn3~jou(CNmaX4q&V|L%WFkdg|*a0tF~DndEt1fYF=TygVts&YvFX!y<gBRMO{{f=|o#q-`>3^oziy|s*FW|in5~EtQX}s`r_(Sxy-h$R`aQ8ROKpHM%ko=>O$N8wbm!2c@~4>R#N(F?X6kXbTn9ZUu#)uBu87=R%$ekT?*E&(@+hgW<1%0&qlnw9|%0E)jCH-jTS^P2Dh}IVObO?%Nzp-%7cVOgM>xH<lf(-e9aXv=PsSQgnxH6uWhX4n5yLfKoBIOKmZ&ZoCyT-Xfzh3X`1NO2P;W;cP#N5P-T3$lD;_o5v&+DG_&>(%eA#YLgFq6r2?xZ&#(Qbo7JbuHMu?Hwj-v@-GioUm+Ddu9Yk~~r3DqF!m=vrAT~p%-S*S~l2<p#m#C)&1}pr#n(V(|{CIj1p2}N7t4UlT<Iy<yQ@Pc!4~y|Y_4|S~*<@l_O$Dv9W%$g&o7zUX8?~JCt}8ej%Yc>A)m#8#7a!_WJ7_G-KejoxWLqmto@y1}pMsQjV-|m5khaf}9oM|9$L?~vr`j@OYWdv{V2&cbJCNRH9;2Q5&VuhwKY_xK%;F9BL<>lnio-X=-@LK-@84}PUIDICCWDp=XT*@GaJ%jTHcFk83p?;UDXy!Wi60CZ4X1)Ts&)~ARbJ6a(Nf=_xtj}o;1(FT(GsY)Y~cxfVQWoHVbtcLMA%`>tSLUa-?DaKDSf)DX{A>+OJL<((KO>wQthz<c+n*WH9I%|{YVV2Ln#SS8slV06JPdl<1L)qUJc!ixhgf+Q%7~wDKJf{Qqj3VqaDJ%EE=U`puw0PZj_pca1a%|Z3WuEwNbm@59oxqX$_TClrO6V?HmG9f7<ezD`=u&wIf0D+XEahR~n%l#wqix_2WTsHm$Isq=(t`S9h2T9Y38}U>#9uA!(y@+kdr8)p;bshf0jO43rxBNM7f4Avr9_fzI}{_B$_(H2i4w4$T8J^n~Vio@VGYLS4;AD|-r3WYZEsn7HH6gS6)J!c>eLunnd7*6oR$E5+6X^pN|JM8n9`bq(WLC(|`X85w$g7QP!Sr(g&|ioyn%C<k#d!GEo=n6sTyQaKP3skkCu4ugqgN<$mF6%%uZAg)EgLjot+HG|PHTtGbzFe58|254f9T?3l_)ggl8%5=w=X42=yDJd65TOd=BIvyCC+rsD{wapuUTQOSuOaSm`c>zKR-?3d2oQWRM>QjpY<5_Ny{S@aV3JgZnLWqEuZmr*gKzH_mqjMDiAyfrm2g&)Ue!)FHWk9qEV*5XN=Wf*@X-T9nApWvMx`AUjHxSeJD0~FBtKF{r#dPtf>V_`brWwZML}8buMq7_UL@5$X0H42<+|2M>!}KXM!OM@&2~To^Ua@t{Zap%Hmb%*sEKPo$rX|**J}LZ@n7IQ-O>Tvlj!lpPyJ2`G$8|a2*uG)Sx{c9~zDDeGp1mNpvnmfC-A~~6+i=4>E&=yU;J8mKX1%+=bzp9kvvuZlB2Q$f?4z@04JUXx2Nd<^`?ieiv=W<3;XtYfa0ucc0XP4QN@mK!rEpz*$ti@xW`0O2qfvNV45QalI68r1+$Rhc)I%Ku5;8)NJ3xfs>_=6)8em0P9^=##)e}bB!%6=eHg{wLDTb>|LSSLSWiDj>DxKwj<h2V^mb&I%hVX4Y4(P-B{?hj)J-Rzq3bAQ{z0+c)E(XN#%Sq9vo;ioa{rz;Bp34)QJTE8^$&k_BIn3SCnLCj>L)$|Ji5FW$78iM$ui7JkqZe}$oZSd95pewiW)ixF0Xdra%!j~&=ji1aA%3rd>j~z=Q#qwGIy!#V5tN$)F{CLd6g1q=2LF?;YjDH`t<CniWt}D_fIOr?WV@;Kg|Qe-?!pNGxk|dN@I(N;Vqsdy0Tpnv02Nf(4rUxI#SjBns9iV%K@;$%MEgtD$jyeBbpVgwTe~ZVHN%(|63x(<=em6r3vhL~LjA9~ED5tkFV>$xy!vM=(d#66(>u4}E{oL=F7;h}R8PRZG7@j^xa3)!oIhI%erQ1ETN^K~YeUIs9-OnoYmCg$qvEiRVOZnW;#9~)aEkqe(=L-}U{NfhNND1|;yP5sT`6?sj=WYPZ@K%*3qB52>hS8tfX|dJ<cSJ~fI@S2xTXT`4~U&3Vp4R_)Br@MhOHo=jcDj!_~h_z-A7ZId_UjNsQwP}Y}28SQWNHq#h6ASKswrtz>P_^U{~I$m^h(|E7&X+zB&=+UvI;WLxL;SF*S9(YC$qa9Xx&%C}_}QwaZfS$mj*?{fFuSYCAC7_n9Z$|0waG<{>^7h(<J4)%?g@4|~u3b0C+YT_Xe5lx5a=q#?^R)QdM1%9aWf2URLlpwIhqrtEnlh*u(x<kOAQSBBeHP5^wztY0K#EpCM|&;EpLAZt^X)9mI5fXf!EgBKIQj=^?3Tf}vawYwUD(uDI?T@c-VAH!s1)%nk*vX4t$D6!4EM=}E7g2|A^{x_5gjxT%`Z>$!b?^XYq{jghGt_q%_^OZn^c4$H0MLm>us3-Ote5%1p2okORljXkbq$+L{8-n!hxd*q)rLZYM{l3ULq9SmO2__)KM9BE#9o0Q@b=(Fp<-3@LCo_#cx=#(mnPSHudjb8Yzm*|M=L0kk^S|s7G$JR{sw6{QPLjuk4OpcZn<FlR^1~oa%vt^fDs**p&w|~2mf;B6^f8%^#NaG382qicauK77C~i3zacMq-lZj>SVOvJ?(#?EX8CFcpP;vU3yz`!7=}_*G*qm&8w{8Lm7DYWan@{^2_+Jk~KztCDTn08e0A4FFJi3h&q)Jgt>_T3>GL#rSe(agZx*k!EJr4_z-H(q@Kz18BQO#DaQp^bH&ywNAmDcr6VeZ=9u`N1}F-wDQaq;z2?-pu@>T2l#R_{acTpA(2MNr$mVDE1W%On+vOCDgcr~Ehe-1YmMQUn;v&aGYD8V*MKHD7djg~ot&huqKD-_V_yfcVSjLQkJjA6)YB!SNwh*12a;oAw(vs<IgE5~5CJg~3RwHsO1c!t_P>)#KnNSi%hb(*=S|IJ2W-6(r7IXYx-c;!B<E>rH0iW5^~Qmn5dX`qFpc>12{t)F<Bq`?0t=+Mv1UAr|9TT;*Q*85KCB|Mx0}Ph1VeX^`~AXIQ;C{9S`U%>Sv|(}dD9kp7T?N@s&lPA<&8ryvO-pL~D@e~C$#QkcLW^tJyunZB=FqvL|TPO|WYMT1WDWiYolWK<^WwPF}N`PQKL59Z|#PW7f+wNVBRmEIkB4O1|tpTK(nb8Ok%j`^-RuW1a&Kp!eD(b+zaT6-kuS_7m^^#+0lseqJv*~n4!PG6E#jnU;Z>*61QO}QN}A^NxV(O2~SlsC?;sUIKhO=5mxTto?RE+KQElDhSvA5$Gib?l82)ZU#$P2b78o4Z1mbB^F$4M!V~_1xz(P6(86^0>F$itUb%DzyoDd*}(0Eh07y|Aq&TV8kCj7DtbLQcM7>B^a62fjdunkGn4zD@@%vrE+A#`O5@^_{hEaY~yP>vT4sd5$;IKNO4)i^wDH?J;-;qa?~uz>QLENDzm0flL^BJDs`rJwd_$Dst^jfR#+wbJd03)XY;&zXR=e8V%*hbufi6YfFATdA&-fLBStsi<)v&+?(p*bxVC{oV3h7{NGxW+kZ0-qS7y|e9CBN?(jr^|!0VOy&zK#JiA{w-KxC^>>TJ=TSemt~Dc~L$M1Zc-TDpxP=*HALtrw5jF(D+NI6O~!Asre)2)9e=!V2#wQsJ3g@K=p&R#m3v6Rm!+zbSR@?8d;-V}=epUv_1C<g$@wZ8j5>k9tVqI;a{vE1z(c!N}|Y9U<cOr_J`o&m0P&xCyB)v&-_mzDc{%t?kJ3{;i(!3ED}1kg;n>%Ok>xxoC@*+lE3`Q+i2|+1Ef0$IJ}#`x_1>*<x}jXqZ0Kz=FE+TrJaEnaXf|M0weoLAg0`-?UnAdhNl!2Ix+1F%KOZT(iyv+iUhffq?%n^Q{q3XI9Licfd!|m!fFvZ%dv;tQeMc##(%dr&vWd%E19;G%W^NckKq@IIk4*Q;2DS>|9M!g?ky!*Bht|5~Q5uot!Rnj4dg0HWFdN4Z_vU<YvJ|C;{ok$)<s+l+|t>2u(t4qu@8Uy^AD@)REa~CYzqmQX+HYL6KgH5{NHhGp1DV=_;#2U#ttNMo+&{Y3v}21Un3K7%96}4o%*9YIMvOY{_50ot=$PZlisNJ3XmU_DvxQDY=_MbDKMf87=gtll%wVLDwN8y+_b~o+Q1vBlF-`ungEirVT+ezdFDv6)ggav`ow1n8K`?OOFBlmq|IQx`b2bSOzR0E?j_KGqpl`cK|Wtc0vDU=3&T@nC(LK1qq*ff)`zlwY6XsHK?2`$AQqks1Z?90UCet;eqJY6Pl}5$W%vkY%!5_V*H5;xB~IRqg{}V=q_14L<?(9CUz`BLB^`Q($gNT&Z2}QL4*x;xUDDd=IAG@018fx0dQqAv~)4MGfqOKhkxv8^?F4Ed%Ch%EL^2d->ia(PcSGcR;_VT0gO4RZZ$@nWHKLl^StmmntYy!lAUIw3ma|}aYc6nkOUG-xO@2<_J|}sIOiz<rHJWvybkQ~aVr5p)oJM8pw6ry!lwQ^tPE1KLX2*Pwg!0cNOIC2p@|HV;0qRNl7|Ie(qnYP#E9?mt4Lvw3%nHgAA>N5aAHRY3XBWPxXkan!?D|BRW}sF1IF-bHwk|!8Wf((umZS&c#hrD8KRB;N-u*B1;h<Etcqt%;M1aWL+pv6L9y<#OXh?PNn0FOZ?n*;ub~$h=x1{R;o-<O=pk@$B&RNfx@?Vf<~0?ZyPAJf_M#EAv7JH65ql*%wMK(BHs=fh01eN~lKP<}X8p6GT`B0AqmakSE5GM}bY&pG!*(UzD$gNso&4sGEfh+O)isV$zzH^4>*4d?s49f?Bd-YkLhO1zY^Wnh*5ipF%W=;qmqzQw)La)oWt1fFe~EOm-J!;nBf5WSb%q~hR$8mE2+7>ozvGv#c+5IKCbP~buZv(H8!XWP)bI!xo7mBe!zgQE2|^wn9Jp2aZ^Zi#h|D;M(NM#zF7AXK*!E<z2$G5;pNEAt*ZgSw(bT?KS3E3A6h!7`5Y<2!JssaoJH3~0gqG)@2#U4Lens_1<ipOH?x!)hVV6jUeuE4uz#W#i^*ep~0bG#yrX_x=8viqvo9%#^XOL!1L35~yBcG4fhS|1M^R@%e4m2wM$!!Qh#s35?n)_rhX|TU8sR-U$%10r3YT<H0=a9FO4^5y-!S9!XZ^mO)3M#;hjO)S&_8?a?IQoMTB%sBigO+S3RGZWK8w^N9+ju^8!D=<P>Xwcw$RyRxhRjtA8^P_1UlQjL;GwlI^%x+11THWG4NE}^APwb}&(>1-YGD?Q5Nii^<0{=rcERNknONngWi<i<sZpEOLV2Xwt52`^_bYO*5dquSxh}l4!ipo==vt>qmE5aW!TbwdB|Wh<+JAavn;_PAUb$&uDYl1IFhcbU>^!Y}GxO9HF0|1uyqMx#rVg-AzfWCy1ORV+9Q%YD2yC4)HMx2!3FI*&g8ho<E5?jS@tplcc%0lC5jfs{^Kpr%XdXl-9%FcdG9MxTz*eL~d~v-0p&V%_@9rE_CoJ$9B7K@e%|k}F+H~Y}W`m;QCnTM2J4L6a(zdPe!xD&#s%UL@8f_3ZxPPpypEymnpt(I~$i{1{X>%DMiJUn8cyGRu_JHwwdQ!f5+3*Zw%Bw_0?-dR6zoOxGrvqw4`p%}M6zA63`KZ26vnq;~LTHFci3o_;<`z6RO$ne(_O$NwaadTRn+WR^0$w{Yj?bKNDOpLOqqc<VO5_*zgU7^a6(X32P@_)TufHTO_p(?`bOP7=QXEC@c#C(v#*3jiQ@nmbM1h{cQ7F*dQqLmdYpKH$*aU}5*!VB9<#sSAe+n|fN=9QDg9}dhinp-RCM*U0;@pMcDA*Oo(Q0n`5ijeSQ-oa*Ff9%kew~t3Q*8Vl;sYS$%u&VK(5CCOV=6%#m1=83c7Y7<7NAb-E!Gi^`9(;XqNsQQU)!oZ=8pqcsA|@G*k|10<jfPsg>4b&>;4Hz+*m?fc&IhUWAkYf@qe^L7T0A03t`pA5RQm#xVSGh$%Y-6&#c2|ca*jpWSG%E#g^?ZjP^BF*SCFiAV2t{B8TtHyOu8N?08IA80pfo3Locks1h?;0i%qi!V%Yh9qw{ENatM##|R2`)w964A@6Iyy~g9s-wH{J4^E>Y5*oxPU%8qBx2+&PIj^2<;0aD+PkUk#Q3_#(*6I_jC<hl^RRdj@)VnQp5J~C!s&0A=H=I#0PT?kUM9L(37ulW(<r<G3H@|Yb{4G54_y0BCH(yOB_#Hitzf4NEZ7{hg9SJp(t8DxghqrR=5r?fDb5$zA#@Cw&iF>^=&OFbfkyACX+NQM}^f&_jHZ>nMXtg1seyon%mgGpqM?4pZpY1Fw6=|p_V}?mGc2vIN7~HcCED&}U<{#MCCtB!#y%LKmFI!KuVSae%9M_a!{{hThkMu6#z{hl`wcm0aCbzvAPMB^IY{L<i4%Hs}uz?|L-U`<MfJiD;*4QmMAk(-~OcCYF`t{97-Sy$kHTlhS1)XA}bW(WHA1sQAk<LzU<|z#*iqr?dK?`%co268y+SLXHZK7}}N6=cE=<9RA<pw#D5rC0@yL1r@aV$qLife0+Svi>bs^HFTjJ?=d40hjKTQ)dDl;3uXTKH`>b7o2greE;=D4Ud?2d*K!*vJ~?F@3)}zUgs9zIqukyRSmLU@;NPlo?GsT~mEt8kiX86-41gV>B&5Q|^<wQAX-MIQ6Fcmlx`cFvG{?a;!cYiVBbHdcJ2xeo86L^n07Lbm2nWZq?TaTKsn(knXlv6+>z~rw0-1Mh{jlFQ~)8TiEY4>IVN_kb!8Nh+?;2B9U}%=)I#0Ob=z-H!!@w**OVW&hm0gl&*$XA}?%FrK8zgKn^yRU`&L`77ZG=yU(bizCF&b+cXY6SVK$elk>w<TQVvB889lS;-f<Pqc?+HKe#!LgX=`IA4MUsBv&w7K5%!Ozh%|r0=`=JGoJQi#3&{=)vNyFDeA4jTaK$>Zwq2woK)5aX*3;#cuR`NF<r#`5b>qH5ebnCC#ltRNQt{4M@ne{T5mu~D|u|Z5HZU<8<Ru8hxdL!v>2B@og-G1Bd9{aV!->%qKZC631v+mF7x_1h2S{G@yd*TB24H7Tv#qgwB{WZqo5;Qr75Io9&n?h{b{yp#^R$>h5dDc$4LH1{O)j*kl-k$+P&VjiZ~%?s4NRvjpJa1eZ>XB(vTW19ypN&Gl#hc7|)qIi&`a|O`nPEBvz<0D?+%4t)LPt;Q*bv8#L&R?*tCVbs8nP;J}K5mpV*1#ZC*7`}iO^WPf|qQ8~8{fEdsDGqY`cZ3Q|{?{_PVS1s3OG0W8i{Ww{hI!hWhmyuzc*S_p&g6k8wxq6x))pbKbBKA>>A2<W%vrV<qIfk<=2DO-Ie1mF@Q0eR~^yqr)k5Zv|SWVtQN_6h>Q==gQo`J<Sm8&7Tv3r~e$KrzEW#%+%MHLm}TSomA%4C#0;>QbDQu@JcoCk*{?u*1x5&DA)9$yVpPHUmr$EW3HBso1v+%cy*-`23t$zJ$18g;BxbU7lLa$5DTPLuH=C8N0l+#aanD;lTfPq%ti6KIJ}vUq&u6{d)@X2J(&w4%gwzjURR3sM;*x597W#9#npKyn@B03U^r)Uq#u548pukVYCS?<y9vqC%Y@6SiN1K_8(u+abY+AI9(IcwW*6P9zy<f5{yeNL1m#%CSEn6Z9di)>LQ$+%t)rU7IZ^g-?&#dcMyIA{hIva;58xpfojv#%<Vz^f0Tp=_y>|G;&8p_>AZ2B>y@<W5-a=tn9?e{Vz&PqJJKmwlUo=x4EphrK>Ijg<DHOnyd?EB8ujhA+w<Ye51Tu3`0x7qJ_$ppd;)kDWqHF1{8Bl)r#SVqhaF8_aTeD6#M{dgv!ni6Es3RR1%jp`n6ZR^fCz8kW6S<!C@tl78Cmt=HQHn<Qg!xgecyc9re@y4*E!O>>%!s(kB!$@t6BAFLRbq(;L_n*6S^T+Y7zu;GQjvxf0WYc5Bd_G|L>kx78d|Qu@q;+CXbIp}9HutUPS!;<(GEo7`nxAU+FM3cqBCBA&xW5jPNzfP_z*BVk{qj%w=a%FWSCH6WAcss!LH<^}+DgN=G{!H7D2+Th|70JFcm!vu%>{*s^y;n>1kLt<Q1L@pY9S>;XU)EIQ%bW@k&=Gwe*Hw}(354p40=+7n^@Omp{FST8vZ=+KUL0#fB(3|jg=*H=xNc+%O3}bObg3|jXbt12YX0+9gD1h~tWKRV4_jYcR?9dOP{U$5rXww@(?OJ6M?JYPo@8THqEHm~1j7sS-?Z{8;@-39Wtv}Y%qI~8S0%P4x=w|kp!2ZhI_p39q!eEDo$Y%#X1>~TPwZG54VBX7y7aflxRrXlY%(~j{E|m@qbP*VEAM$c4On{;u^pY+T8vBg{jWX9=h=)z-WBMG?!TfNLpsvlaQLGbn7;&uHJ8ez-$|M=Z_;?3xRTRfMC{Fyu^F{^LQxBjgC0htdww|i_YOK%FyRgZV6wG@qcyW#k^YV4qckQj2``pc>^sRa@_YTWd(Luk9?d<!^6!eEqDehbetz&%>E+ts=m<BHPVx=o`5A1Y5DWWe}j*&Q5vyMW`yrRC&X_a|-JBPnGc&mrqvtXV{S0B-F?ss#bhPhqd6m#&1N4v#U$&_rcxR7j881=h?I>)>%##vX}y0M<Ug7Sd9yf6l*qhnT7U!c(ZsZy9kt8oiO9CCC@!bKxgNw(gJf-dIs#b=(SSlX|vy6@5I6k@@R_lj(8xXBuDlZ@*jxA+0>?O#2N2OuM>DcFH`jvG!Vhdi+L<Q>Jg5u%=;*L#$+pdP#qW$<#~<rF8DCKol{`hxw4y@6ahe(i|RIUj|3a$RFbVoEdT^CHM2qCr(RE$boF=N7?-a@Ojuz%lW$#3ifZ0y7)q@YV1SYxrl2;b8KJ%t9AMc9Ecw4}jO-9yh?S?b)qi`S<W<cq0ceEJvyNEyH#@AI>?KQS8rmPL@M8lxP84-ZV{t^+Yu|5F{O#l~m&Z>Ka}2qn?iM3!r#n7;~lxR1<V<qI~sNf=t<F?i=_o^dku#m`wi$ejy*rC61aw>P->OmpZpfc+?Iq$0qG1FmHcAQ&0I;a2yz^C_84Vftt+qptHeJhZTakuikbRP>w=-<cNb<Ol}{8n{;l)-Wiv`3V0XeUtrP5&e>o_R2KdD)I%~*zL*-{U|&-I-3nHidp9&MzgBTv2Gh)~Y||-B<t=$PxmK))_%Ga?pSTo^(aN|Q8-M+o!(^P#LzKPuz-^6WfULmoD}JTk;N-vBH(?&IT)E}nI44PYg`mG<+A`IAHsI*kup|U1)Vinc{DyCNRg2f@Xb^C~Db?~2u#Ya<_l&WECxL0w#+|$b4Dz^P=d7<%6d_<5<9}I=XJx3-X{f4YblJ_ta!?$Yho5)iW^C^p%{od^G{=R+{y}f?6Iz4U*mvDZr9}46Ft3?7mEVjbRMNRn=>35}1j7=wM*HVTrnD;Ib3B#O7`&;9TJZuH^e)t@Rp)N6Ya{t$eW%<r)G;tSw-a5=FX;U(O=9ssFD;6<4ODXXAzMUVqi!|TIM^or;_{8!gB7NTq;3Uf4k%Rnv~{oIOfu*?*^rdE>fAobfE>zydOxwP6o<_&=`#b%CF(q98>F;3odMtRSDx~WLfHytw!hkd^qlQ9nfQDu&r^!3Jp4Txmo=;KL)NhH8_3A%tejwB05A~?d$K%t_9Ae6cVIZdFT6X!N4+uCHGxuYw`_spNdFe(663_XefuJ~O|rnpKziKYOPZ>PSTXX=&BE&{@T4TDEM-xL=e%E|^tR<^q)Z}Yf>jEZBPmHWSvg`gA%qq^lKY?oR&$lC`irk*U4fd=h&PwJ_ErdlzhOJPyWQ_}eUC5FoY-v49s0Npd3NY_(wTo?q8o}wchsKA*x_@Sma|i<X5_O*7ouLc78V*K@c+&^WE}$Uw0vy)6{{J5%K<X2rVQNvuXI-TO)RlL;%>WhAURv}B|Ynx6Qo|+9vMp_<SAZdlFOtIrunAGS{5<W|B+*c)`m*MiY%F}T%<BnsxWy`$dLH%X-ucVCxbK1H-<W0Xty>i7xHj<Rz}#6_m|o7eK|;|#FU7C_R3SIO$m*A0mKkC2xRYFAh+WgGjno`g@a>jo${q@Ck{Uk*w9!8?HZ5w3||fDnV`T>6NrkHSCdU+<V()Wog@XWfMlb@)5zKi5bpvi5nfpwCq5~J>ebglGW;faNwVqEd1oewG^((1W5W!vh(PPfz(khOQ>fE$LQsW;8nQ-Uw)P3O>;v;dBPh{?$J_yY+TSCXRhU3WKtc{!i)gc=DT*<Wni7Qo2IpGip*a!|x3E8V>%Yu1=%8xZ(w;m6(CuJ0G|^qEuAeBgCZH}0=E`Fq_AsATmW-}GP&r4mdp;O=p@h@Gbe$LIU@{=glIC_uWOxh$lEOFd!g4w9gH2}*kRTs-JLWH7>TROXR{PD&?fOzeMbU+<iPzK2p`_FvWKNy{$bkh<WFM}R%=o3=3B-ciV^yNBFLCbUTgFjiN7Hvf=qcDYYDIH$G!|EnvFc1~Mmzfnb48Gx^l0{z(I}odgej=))KJ(0xViMuSDaxeCj!Z<p!P;$%k8qjGmBM<(Rdx79&UnNwd*cK&`2V;V*_?(VXD^?0OPwrlcL;Zt$I!QGH3>{OhIB(PgC^~?VXrn$+vWrvBiY`U8^<Q`hCrGMycqnTF~KyETTl-b~gv7ZH{b>UJEL%*2fs)q{mjt0k9pbUbUnuOj4_am>AZlC4^-fr?o-E@+&}EBRIvK{p&nz`1f)_AU&v0_mjmkD;dgH2si+E^LF0A2S`<p3KQ_(F(*WbfwOnj9Us&>AS#{(9oz+@?b21y`=(|w8gx{x+=<FXez%-}eE^j73h-k`*%2U$0WKqbPba&kQ5J6ZTSk>@e@_bUS-b)$E{-QNv2+<CK%)k)`I0d0_mkRlG78+Bi3!47v1lFj$8zfx?bll6r8EU@6tx&{Rz-}my;5IMLRQWK&9d38$BW%Qv{GlvH%K9UJ`AduE(I(u9S^T170ml+RN?XYM0W5!KafK6#J?F#S|a;(;9cUit-yP(s`-pJe~CRqaz@xdGv7{Jn#y&VvcN2woWrDVHfXu1I1x~2LUxx>M7AtLXHJM@_!E)*JVtW7BEoDM08*6PK30W@Ot%o3>ckM4X{l%ae~NZ9s@ce12FR_WiGhIU3)3j>@H86QC!1i_hKs*#@(e9ne2Rd-_N=VM7nEOL3lzZ`P)!CIcD*VvslQR*E;JyJhp4{1WkSU&a6yYEeZAHCqxRi{@{&P)e~Q<cqAFmaDR@+%%rWficq|oRmX(XH(uE#6lXccKE=Zea>hl^Gdm6qKdzlTjvkvF@DDtqn=X5@_q=STCOo&c5F*nhgLyW~-n>K`KOuOD5Nc4ZzD1ZDHMTS$y%l>094(I^{@ly${$IHiX?^D<U8v?UBh{2fF-l`Y%kjV`b4I+M)NkqsNlQ{6yrxbx0wHkv;BR?dj3^YA1bG+87H7jz|&<>QU;S)HHi7jtjup)7_FUCPB5(+j0EF$!}BQ}qXl&|7}WMl(~?pUn6lh{S<ZWK`ZgtLNimfwJ&Y6Kie`9WUqp2l|ZZa&N9?AvoX73^@Lhjac*)>xBEonIkcmAAmgXtsp^-AFt}t-m<1rlxg5p*B|J0NxskCx4b_D3mXc$LNf+!T`2HaO#WbAC3~m_h1+{J9oU`Znu=RmGs9lc_{mHF-5m?2#h+gTtzWGe{!OW5TGe;6I1a@Sw=!yMv$2Iu5R8>WQT@UND29h=$?t)r=FSY0LK*2{h=saY<+E_osC6PG;B=~wI77Wae}N5gOEr;p3{ik81bc^3mvSU*Wx+%A&SDO<dI|s2q3C1O#EGpCeq#AR)|fc9>)%Mxsvj^;Va89x?)@Qb8_+GQp0>SjRT_?c0(IH7kHkfT<}l$aMNn3oDj=G+;XKhQn(GWs2CjGMsdUjnVd|pku&mx5i^-cUrcj4@S?-|To2??#;q~`JeH#;(EM}?ILL(2TAt_DEdH%L1?5-C@}0?<Y0$}|D(KL4NF^C2=4`P#?xE3F;TW>eqY6JW=MTL>h5cm<PbH-PUs09A0)C_pF{$l{;^t^;Qd!(zqYB3t3NZ=0^>38qNnVNbR92Z%G&E9Pmxy~F#Gvyz5{+o`xMwwpbQ8J75^;P$zL(fb<rX>xw){K<U1i+go?NR>M=7YF4pAto_>A3}V$x1Bn~f^pTRhS{lR9^tEN)C;F|Bq8_N{b6LXrFd%|7|4Dj5i*)zU66$cf!!Dr*AWy=jHSQYdwF;>6=XAJJJq!iRd5N@$|*=&r@Y7!yaVh5JURr?H{54?F#;`7_%lt%JK!gbVi|N<+H`_gRs6EuuR<Tn+k?Tlg+RLpMA8leUIGRvy;eIq!K4-Bd^hioUCmXZrP9T<ywI3|Pm4xh+Zv2?tmMu3wPSz!84slQ?(``Rfb}SDH)ylVPK-d>=arRWCDu)$p}n_k?{HDTxHh0qU7S(eI`@zCSZLa><!C|Bly2ho;0=eA@q!T&kJ620nh-#>}p$ops8~bU1Ei>IptIA(f$jYE;<7_5dK42yB7*W#)dL!S1O_%DmEq8%qaFG0#{L2aH+`uR}XUWbji)-PAI}U1A*#%1$jGt@&kcT!htU8uGA5>L`kQ<wzkJoNcmj%c$@P;&!IcCVITh!EBXf){iTYj|@u1!o9;Tu6low>FhxZ|E=`5r;+c}#o70lJZXmnLK@Ce#w2RKfr<g`-EYyGrBz)l#(8;ZOD}I$qGmO7kK{~b{+t#bvok4Vj`A1w&<8%!?6bke`N3H5)Or-ts2#lcyo<Q~>yHG(YhHmHbW;?;wDmfe>x#XI^{PNr0lj-0n)l{e;(z1m^FOP*b;*X7b#1hj`F)+%4W1x&JXXToS(N4aXO{Y0<rFtNhrBMYq%I%l&x})XP{C3#UsSwL6rMrsm-VZJ@z>2H&IWgehWc!|ed^ARI*xZcHE!XF{>y{<#T$q>8F<iWp78CW6+Fj+ftUezEfh6~>O*)UHi$Pw`<WER#@Q!D{X;Wq3=;H%$}-&Jqr|;&BT{()f5*6cAdntWWkOOlEiG}U6(b`2I1bh)Z#n!(ki|U(jqw{t39F3_KB*|{07qtdB_NM;v##cD1Z6UYAf0zjtBc$=AOf5E@Umh$YxNMhW*wwtnQ+>8(+?Z`4bYKSo3>J{cJAKadzXyB9QOvN4vb-o^CRt?Lk#HHD-(-E@u*xH^*)pG`hH~KYMh2439*Ky5;aHYHEr@7YYKOTBH;xR41>|LqZ**gP756Y;BjJs=KnbYyv;305;TIB0D5y##$zy!y%9L!e>`A)wX$eKyEhmP$!1rE65O-HLbd}^(7#e$Is|c>95&@DV)ABKh{Pk#Jpkw{ON4ZiNxT}w^B_4JRM`J;=lY&iuM@>jSpM*Xvl0Y6ZODe<xW_fYG1~$k-kQ_gunmpY8LbR36oWUO$x4xH+FrwMLu+bS$gAE6szE<K1xPe$acbzb@?-&CMQ)d`4)?8tDskD@AEDSI6BdKyVeav2KWZWShyLg5%DbVh^(9c|YzJbVVV)Kdiz#Jfg>Fw)jo%YEdDD7dR}K)L+K!h;I5I&Zg9e?xB0|NQ(-_~K2#AVYhC}K}Q~zr`U62ZKfC6a^JXLp^`ul^0t_!+Q&JqQ)P7Gw&Id?w(Q}C7S`(c(u3+5GJ%Pl>cJG_*HUmDvA?an{3(R(n|H+$auP@U!?b#j&t`(!F~f!bsSDe@yCQ9t~@>T+V^8tl1RDmorYITJXj;;@225}vdeXuX$YVJ2XP*~j#Yeu*$s6<FgQD29`-%HzdtFZM=e$Wu;I4AvAw?-gEYb~<D#IjMSL1Qtw5;oCZq-L2H3G~i3HLmh*5a%Yu4O*QkhMnl0abrS9_SnZiCurHbEP*aXeO_&_gb`<4U;3+_^WmxKhxs<f)7!}GquE7(`NWnPybDMKy$PZve8CWPmfF+f+xfXxhxE09o#RQIxE%0<>3>+nq2_6m8DU?q`nwD}&s&jFRj@c<JfV_1KS`!b3HY@yxXa__@?JAhF_(vv$HFbz13tjBgQ|MA!8Z+?#ZdlSQvqKnstQ%rU+=F@LWMIG|$}%WH0}v@Yl7Ig17$Yc;zd-CNEZCc+9L*6vymt<KgN0JtZ}%x$XS~p45qIeM!b<Ev)~m3>o2N5P#eXSqg{W&Dv#LQUa%vnQ?hy2FhPh<|H*3Y%pk8$oUxR~K^$VrG{ltcH>d#fc;wDhDJ))3yME*=p^;1k4d&Di?b>b72L6O3f2pM%m8T5M!3S6EZK=jsbMX(-Sx0IV^h69>evtinb=g*WqO)@WS%eqq?=3TJfOQzE<^U@dWpNs4Ih_KEigC(003nejTAicAediz=fzfa2AvL`BqHY<iKMDbLW$BhqzpE)3{;NZ~$gJ&Ye=v&jAgH(YPs5;r%eOE4YKd<*YZJ@)gG>xf2kz1k5d<!#Vj_7&aqGD5>SeSV!K^d8AiYEN8_He*|WuCYd;fjX7Z!I$I<YylgkV-}y0`E=AuBO)9sc&;_sJgU(6hJqy6Tq7C>%kCUTEoaYjgqXG*JTA1$9Wf%(&Ox)-q%-41@F&dG%yn`T_qh!XUYqiv8iF+!A*_++PyU-l_^$)&$>gq#6@QEC;*UDN_Pv=3xO+$ODzh~TVU17e*PAF-D&chv72}4z2+U28RvsN8D{#1!kFZZ5jo=k=+hrHI2K(n>j+4UW?3G@iUWX?*=6S$vE&%~znxC<ZuHvq-s0$T{AJ=-ipFbS&O?E<dk7|8`uw2{3){^vrMFMds6-yx(3(^1%X>4hkbWmlfM_XXG6O7QmjZ7O$fOM*^+IgIE{7ne-C`#gk?~7O01xdM;;SGZ_6L%>^`QrtJY*sR#)L!}r-|{{Us%b5r9*xKy>#A*r^&l<x=>$bo5T`|hZy>O-}e(G^}8kEboD*#`GJ11IHU3?r6_u-CY+8F3p@d%gr1n{f6&#oc#0q<^%E*Lo{<IfX<}C3e~-#X5auNFD4VK9l!wAZZrB_WOV0&y6?OR#W7HGuhqkV<+N4-6p7q}Ex9`5Y?I?8!Vmbeedhrt1JiPZKUGpz7q5AfST>2c@dg#+ap#IB$W@Qe;zt|A!<Z=9)RieiV*ZP0-!AN$8u<_ubS(@45WBQxEMqY|WK?g*;Kq|~s4jLD>M6D)b%9){V<Y);Qg5uViM1T+m#RJOL9@tXx8%%r8Mv_6u$(ST|b|Bk6IS!BN*>IfQ_;NOS5xyaX3Fc=62=J#r&g2?em3mVt#CR=;rJIL&Hij1#2!eB}dS;Twp3k?nK%UW)>^ZVa1u0AY$75?^%d1cO-70UdqmL;aHbhal57m$fMJrP`e3&h+C6g!1vUnh4CUM*ses;Q!X{!3E8sT2NoRL}p4I^QMbWXO<n*ebb4<F_n#&j{cSc;Z&c~)!M%CoF4^y@@I$Eea1D=Eh<Nw>7Ty2S7+RKC3ZwVQ(HmEo~(?sYJMMiGR1GmKdLdu_s`Qj1T}Mjv3C+3DEuJd<0%ilYf@4$izt5X|*JMIfd>+=w;92gEHxl>l#%O=7afA<Q%4w3FwiPL5rIuQm3k&`hGn_0mC4LRBpoksqWTtQ-d<602^OE=~`5?rF_mLp3l{YXOT<&IQli4AvPYM*V4#Zu<Y-_6_&#i^e@)gToSn!PV`6(nU<T*AfUeYLcaTzhRiV0IdV>%;Rww;MUhFnF}*NXoRPgMDf!=<YCjDDSO*@-m)25wzttCvEUaqu6)hlS^_jPF)pF@c9YO>GUWvyFQMbG`zVC*5B&On6rT103-I4)o}ma5ZL6=0+<mRVL+KoJfY#*Xk~+vG_qp|~I>qW4Q{?h5jU`Bd0j`;j0U}UCYb8#8(YFx-!FC?XrclET+<swtF-b{1yAZTgRp5opyQo0ikT8fAqxK$7EE(>ayjkpw1HCLzcWfiCd*~f&dFbs6ZUH!t6NWOnQ+^CA>plawg&vpl${ghKZ5*C7p;ZX|3i&HeqSiOG4&Zuq+rafmc|@I%;r?Di+=Pk<r=YHV#Zz}S>CQw@tmXh^9}8)-WfA|)P#(#Nr)3wW<@OPv-)YiT((gTu&C-?0-5(qZ{sc<y{_{f`#?g%=A#jjyYiZ}(2WJ_6nD#ErNBO>oJpMsC^n<<_stW8>s?nNHV(N(LNXWNqOJq4vr_Fnl5a$ox_6j`6Q@d>-E`9n$c?oFPZ8NXLtrd*$+`B&pD(TUFu>}e>RHA=14;5T`YLQiI(pY%j0ljqf>M=YQ8Mw=7#0&uKR&PvDyaaOm!wO?NIl<6FE8?oAlZy0?#FUAJYWd&;H&_!!`aE)|)Ay^Sj2TdrV`Pc)HHZ(081QngGbwZvAVPq$Op>2Z_9e<vEYF7@v3r!zXPgc3@#*(ZG2SABkI`ePHcwT?F*wQb9Pu=^J%dN~m_d6;M!W<hCKBcQRG5B&H%1uNYeG|Z`BOK30#Q@3uO|Iv79loo7hPzj!|+J3ihfPp<&q3_{x8<W-9^;+$BBKh(gsn*8W10ahr24!5H|=yjb$RI_umMcTIiL8(;D@{t1!kpWNBG}f)Qh_enl~v-E2alF3=X>V0HPYpFZU{N<b*-?t(HSskpd)dx+yz^3Gtz0!{EsuHsCAEy_WE(7vq?h>9X<U(;Ipb1S$-d<`N{z;#6phXU+E8YYQEba3x6Hu-7oetyd&2_HKUrWPD1%+Ah_nHC>mkkz*18K3QVS6$~D&ifN@nnXy!&gdOWh?k7Q*PIh6vixW!9|Z$u4h4G>A4yuCQbZvQ^W1Lia?1O-rvktT9kvD3dHidGE>5PCZ*2~oqKkvE*~DXAL)yPGQEMQP$P--&N#c0n>~qqlxp!GA!cfH=QvOl%OjXvEy>x$W<JK9@as%ILcMj7Os;#@}(=U8$Ww0gaAA7;lVlKhJ+1!s>)I;Q6LL4x3958XAkbgmfLWZfe9e{Sc@=#}(zpEpSjO-WW)G*ZqB!4P@1F;sRg};3wb8xEG)MPFdPkMAbr}sZ>=W_ak7_{6ojHW~1Z3EQhzxG42aLEo3z_74f%^;%dB^RkbjG#&o5<>sp|5*ZpuB&AWcUcc+#{*;v()&2;qRT~}rC|G<{Us<z8M;KqbUH_!Sl%KO=;A;mJ8pl<hT&uIi`ZQS*+;BLfMy$XR$@p&1{C~&LdvhR>qqfEtWhh03!nT7?Z9fl>ochyE2{#6EdEz`vt|Oso9Ao|=l{qdb!BnzQO1bQ4;gx`y-PV9rHKF+!WJFH(O0Ru@?767j^S;1(1_?d&?+;zq9L*hCX&7o65|+}UMW?F^8w%bs8-kzCPD1MH`?ztoJA>4g8Ev0dNQW@tpOgyT+f}9%=0|4_Pr<?9lVoz@QJRlbz+!pTqum}T_xVc12_s?rmY(<ph4d%l0nO<Tm|J_Fn?Ncs8!p8Q#Tlb0on~H0n+W`vh^K!4nXYe#P*aV%mpKAo&f|_lc?74wkHOmHe)i$D2#a4+4vWQ1){rXMvFFKV#_#vhr~spVQ%M{$s&+&Lg|k{R5iF)&u)!6vIBPJs33z@OcjVVS)Vfo#?j!XAt%&GJTXBTEB!Kfqx-y<z)OZ@(q$UA$eX0R&e{0rsC#<=UoP-gBm_;hd5L9WM#p66orKXEmr^U$r$~j@Houe$2F21|Z4KW1B27^yt0%(@kcCRL%Y&vptRV8u6tM#nnjq+?1fBtX5vD6Y;uC44y+Vts(ow=;DX#DkfuLmd#X;j{P33h_i!EzZB8k@X{7j*$$z*3NdbAVG{ryDKE=?;Fm9T`;)TGnT3;ls<sCInrum%Lj*g;s~I%2|wXuhHjF_b)*j3~RmT^3Ugv19vX3p)#pwlla0ZHWH9f^qM=3SLSHFtXavI~l^_f*sHg+&5CCmJ$<YtAAkkpFj@Z#$zTVeneo5MCEK-o5ahT8G4+lP2&opx)Mg&^`9F{ieW4OPOmlR2Eg)z;zX>t74`gW?29|#EH0ubiWA6pldfgB*RgV9oQS#HHaD)tvlzWH$t4k{YR2+HfN3&O`U-wUoHhyZ4a~T8Rv~5F<~+);eMWf3(!EZeSyor=(sFv3NcU{y#$L&%`Kp`%?gAATtYo<LO1cXHjN=~4G?#6_d3z)&rI>+9MKwZ~e_@rD(}MY!jtlkl5z8o@BA{eYpaaE+jc;Eh1mgta<<@mt20I%HfyOXKM0~PK=#93Unaq*?1EmlV^s);csEag7N(~z0yZs#CIrTEJ{hGuYEjeU#SP3mDZE|KJ&cBVzn%AIsqFCsMjlz~-C(gk4Zg;v0G;t#2*oq3G_4j2_aUaTMCMlP+!kGa3z})PESl*OP^+Bgy3zl|EiT24%;iiNm>?*>CC>THq+Ixp9C3UN;K7_9FHPufXFKlt!(*<Z8@)W2$7@G#Cz+d5W@6ZKe^Y7|L4r{w!YS512wO($%r_Q}NX9vpAM3u}2*IE$>Nx4>YM4bT3naxUzZp5x{uz;@DrSEJT2T^5rbo-_B(*i+7Cl1F`H2hp9O^_QFE=8g(dOfZHzKNG`c2$}+dvX<Mq$Ef_3bR^{JzJ5_HG9=IBwg9F!m8tobh5Ee7lnlpdCasbslnv)Wq-(?B=z6f=sp>b`VUI$X7@~#3gW^of3^A{=?dYeYYgF2wElCsU)CXX%`6UwSfpZNivF}Yj_)b`J-CE6*Ij)a{Y>m_>6=+Yxq$H}8eoV8Gs0M`2nvvtul29Z!YBPDw4BlykU{A{y)ZvQ85kfRUrb;syjd63#r9y!AJdF>>qo%v6_X#VO{ATlW{}MQ=P5rM3^AtTocuP)bhEs&M*M_rvP}NL#Q-WeSV^f~-ud*gQpkL^pLI6Nfn`f=?<1lkdA^iFw0ln5i#bctI%&Ulf-q<s5tf%R&Qdj1GR(b!pW7y9v)@sP9ufUow7)+1!pWf2+8$~jy}ktz4m-_Pi9E#S7<xl(EWIazc6DoN#r=i+@ivxnXT;_o71!vxhvOIQ&+rT0{caO|@LqxH60!)ahlLJ!II6p2*-&f9VW}c-xOL&@IbL);ipCHmszvAuTv&z=>40pjc5vM2qQx`Vc^>0KpcLnQUNrjC(Mc>ZnQYhINsP?^qw9&{j<%w@>I&68pkGnBf<GNwj@ZNYiphqcqU$A7cY7I+U0gjYMAXtp0~&y&9fk)DI8&2up`wk1n2eo=zL4chCW;A5V5iMaS?hU2$M9%<qcm*PhguP#u9~=PVP|6586vIk3G8r>Q0gZ<=BAY?=^3j_mi1g5S3)wx0-Q{;391k}*p<Mzt0Jyq4A6c_Ay2;v4v=P1H3B4Zt16fSf{@gXK|W!#n&3DC2!J$TTKRnopLZ6Z8ToNWW*H*o;EhsYMRaizEZAGJqb2_9!w`CYp5RN;4N>}hHKRbTl7$&_A$pmk$2PN`)bNN(86>UhtozV`SOh5gNsMZBrfjxM)d|@lGe7km6U8j{tkL8c$Epmq?8PL-RvyL9op|Ndew+9`mm|$#2fFx=s>zErks{w!plXR(_vfVv)B_RmX3CEXrpd~lnV32rT54Ni98-fq;HIIUQ_30jfBFa>qf2fvuCRgynLh%&;rlwxBXNu_pdu``eKR^=1AnN2U&0)F84UrB8ZR8eguZejT@gMUQbL+w=O>2J4bjLsMS&j_i7t#x(ZA{Ju|Eh`@ytvzC`?3P-qA5%(}5Drz*<PjJ{|nqz}DNYdE&=-1B@dc7kv2Y3Zo-o`hFry&54#%F0_~(Q6;Ep2E>8}RD2n7AoROGTDEvkI^>JZ8-~(mnwlft2v<F5BRwlHt#_aLaZmxX2A_zPS|E^;>gY#&fsZeF+7(H3__Irf9MlEMA}sd{#TWD1GI3I!=k$X10KZV0`5rbh2w}*Z?Xcbx=aPzx-DKzBqf{$wDcJG2t+S5lIC>9n5*d98^;}8>9SQQ|w&}^-kum31UdvW6d&!XFoW;?tE&Pe6&^`f<z>Tbw-G|G=iv3ys&ZSMN6MDX>SAZcNZ!*m5Q)+rkPu(aF<uI`p3saD_0~#6miwzE{c3Vj*TQ~hR?R#*b6X0b}b8c|ILhCP-G<DPL!d1GBCAsdcBZ`E{WnCVMmcftW>`HQ%+HV-Dxa^w`$}}Qjrtu$UDbhlgXQ{sp#2h&_HY*qs#Zze$H)cqg6I-msN-=YSZu-a2v`uU(t4$$S&I^>AGBJ7$ec4U#okHbWoa%DR)mZ0uGr2z)-78jLzMtRY(@B?zMPo-l3dz_^QN9+dZl1a@!2=#fphbyRPFb7Ysu;avu?eEAg45{-Y`3sD8c?lJCI-{f(*}4G2ZM}1&TV8PA51tobbzu)R(dNy6o^40e_~2TIudwN%fTnS)fyF5wB%=8UrqVveL^3&W!eDer!-tm>uM-R9o}C7ia<2Y+@qF?RVCT^#Lt?4kJD#KY3P^?^idG(48d<B2*FdPFs0uF;tys54(-u>JT2=Drt@$iRGs$9x2(jbG<^HqrKBSFY6{sMn4g)s1HM&9t-$o;q!Gx({UU4f!Q}pq@gfXsUQ?qzO)-UzK>p*6$gdTwzR75hv=G&9Zy#w%mGhwn5xpY>Tei!uL8%|s2Bh>q#%N45`9uD#dc&_KJJz+zW>Q`Dfg+Ns#jQh$(6jd(D=e`nvrUT(?x&Q(PwxqcxUqnMvMzZ|=hkiV1WrW(Hwj8~sezJ<#Sp&tg#Hl@AT1EIF5_OW+ID^<rJvXlG$4IJQDKGp-8-Tn_~eQY1cmgDsnrhNuK+DfT0{PkoiZ#`kHM<FBzAFFN}whGP6*Z!*j{%DpE9|bBPd*=Y)lEa<><bAzu<Jv^@3g0r~gxNKmW^6dj{;nkPEZ9>I_lfnWG8N!M~NFh1n5d2rMG{b790N3@%i)293l?%%q=ISPpey3OheD9d7LzCvF5_XW3kVw~!VA<G(a6+)YHeU~>8S1~Y=fqRqHQ)pYMvH~01HvkhY2$pzNf(6)QPZntsLAP^gCw6t{37T3MxT9H`OJO$lkp2h93swSlfd(?z=W$JCKO!w9dS?Am#2uF6OvAg$cUbGY9e|fYD)pPe<K!%)9O#jYr^4T0V5rnYwHYq3FmmYuVatEN$9zLKaTElq!6exq%Y^XArNp}YjwjKAp?x_?*v1Xm#`-VEsa0BbW^aox`C--Q}RHd+FVXC{R2`MvIJ*r$yFHALo1)jn39Tav0m-+k>SK7f(t6UFwFBEF129MKxBVp6s){$`t;~JCPdW)G=g(Ui<5@f#~WZ!pIgm)s6XiR;TXov!?LYDqYKdV$y8by7G$VUrzKVKG0c=8G5fEtBDd^2DaN+H+;{XIvbW#pl`SXEw1m*;*SoMtz8=VbPqD0$_mR=2Nq9!zlhx~=Sy->&FT+N$4}o68kPNY)!*E!QQb<5;eJs^|*{@hT%-Ek2~Q=0LJg>f5P6Ol~*KsTcmDMp^lBdJifTS;g-ct9YmQPWUEanDoXmOnM2SpCfS_4UEr^ZXWqXf8Y2i@{VJGxO%Ka8{m$Gy3YG;!s#+q(a_I|XN;%{&CI8nMT&YFSB(@8E}H(;@3Crs=-7RI&>%(V-KWTdWs9oc$?K{2UGO^k2XAn)Wyh{IRE$Zf3l8`T^^D))-Irss>*5(V5uyT2UFop^YGjzw?DOO$chyAfx;cU^WXC_f7xX$xLS88ugpQI9wkm6><+wJIfWw~9;*x|Gg%+mA46R|DQ60Yv4Vva!)Ih=Y;`!!)0&U)Nd-|V|G1vh!VPHc1KgzMqb|sw=8>cHdj|f>OYK)ZG=#MW6I8LXaPYI2Tu$Oc-u5o%O1PVgPDuy%?>z2-0;4sYDX-xN9Y#Y0j(MlVIDCL53B}~}l7B(Y=By+syL3F~&(U)A)^)p>b0#KZYe>*N|nlyQvOy~O7#b3cjBV$+2(&EZ#sqX^>B1+BzTkcbctqF6iCKrH_1a=EfZHe6!UUx2NwY^1h>O%?lLoNk18!*E1-X_B`En(&VU9^fZqa6q3bV8J=SvmO?6NM&&2{41?yZ|JsBEN#US#sOR?)0fbf4nCJ(d`PFpEUMnVRrAZu11f~{z?4Fd%hZgN76eUpR`<bBII<}iHw8r0b&(`;;ifsI(5<86oVfh_+V`*Nl1C7O0Nl40cSYN@u`D`>yHQKT-N5V7_rt`u70Hi;TelphC4xCBk*y{sU5b^`5bWd%gQpsLq1<wgec|A1+;ppn+j8&fZUZsLPdBNYBmvXw$s$BuWZ+BX2nO$P6^^Zk`Y6N_f9;^_&F}(DY%#QwEo`un7X$Hs`Y&HNsxxLt&I8c4A&A4ib(Z&$2f#HVdm;lW<Deg`1B1sSoconh(>&^Ro_-IVvv^ReUm3!04JwX7bB)hqSsag=kWkjjF|HHBFSUKxc+5_#QEOMSsCK(xsE`drq2W=axS`+>-3sx;)gVY7QQiNaTazRl0^oEa<pse@%iH35xgbV5Wd1u-x^Mct!qG0wdQvE*1%~+owI8iv>zer$?1HcabelRop3Z-d-)obWyRZ)5P7*1GWS*#R8Tm#%p>DYOf$U9Qh2~=07Xb->Cx)sI93L7m2r99yddtauf_}6=ja5MQz%_~0!YD7=9q7m-V_M}&p;t-=7OhS<AN0b9`+dA=GQ8Tyh_e@{^TL&y$mREx=kspCU{M;F1hkH6K<0hNF4&US<zIOZ<7ZATG`0sUMl~8qwj=|EIg5nfa9RWM;sa<Gc2<ngSq$c(OMD;m$&9Af^D8+jBA^gLQ64Yv>Mk7SbzXK69mihDv7vRs<kQvDbb<x?r%RnAfafGod_D>p~f#GCG=e04H2zyF65H5P4ifBPcN=9D9lK_+*ei^^0---r{3Y{&RQ04$y32`DIGT(Cx2M~u03SCe`SwxFdS#~9jcM#di3jmY)&#TJwsIFT>H7Aa>vtu*u>>(ey0KH@zy6a?5Zj!HSQ+b`m%zwyIGi56!Xyn-)t_|7sbD-;qRbdda5`Mn54<BJ<<sA*M>1C9(pA8;6*)P2iMyGj)E0oiO(Z-bCMp8g*q7$Xi3R^BeBLv#rmz)EW6bTr~r2%eZQpMa`$Asqsd#tOd9CHa?>rocqwB%90atixKJ#6Z0lVOP3x0H*0A6+i-erFf3mH*jaRS(<PJy;F1m(Km$Pkmtj*Tfg`&}3*rH{*m78b)-%}&?FaQ7MdGV_-2T+gF3G{-)vy^^id$gJWWKa-G-X4VHq|a^aM_ZafYr_5~mnEHWdv34h4L#|HT7q<t6b$9Ja^}Cp#Es4_L3bD$Z-h0~=ff_<`(0PF0{U`nTWr&0Xql*lvKv{Cpjs-Ro2IE<hfiZj()R*YJ#>OWd)l>Yn1U#_tEU_8;;qJ8Hd@UBT+9+iSqN_HMTIq`Zz0#bEB;O6YU<qcab*cRiC;Lk>hIR|W^AkyLB#?!NJBoFg@RpYm2N?V&}j9X!A7LCfF^WhXc0^!5;l$AgBNjPYe)Z-Vmv*YCQV9v5w|iD9Tl_s4;+B(>VFm{{6@P3*l>93*SO%re&NKI$SLqCEzI;RP8E1j9AW*Hh8YPCn}KNYR*bxMK8s-S+3(ZJ%OKHEmTPY_oEK++9A7{f(nGR2_R?q7Vi0SMPnY+Yp-hN~dK!rdk0zONJ_OJA8g*6>b?~25PN!^zv;@WE<m&Fa_icbnif>p(wi^xkNLiO{#gBAV`nD%ut(lp%<oA3eOj`Z3IS|vlG<t&Bv4YkOpFMLx;dTbOLHiNJXguzl62rI4cgp6+(zBv7Jti>I5jDm0nA_m+1Ps8pO^=_uSH&8Jc}k;5la~4Bthm}f&Bs`I>jx2EhW~vK&XN+6^vr@HGn!ywm)5DA9}&7Q_<$G~A@WznPlLRf4B8=ZQa!$DVIo>{Le>xq)1A4YvB~G<)&gO1cdaj!`E>801&~4$9HLQBxJl#Q>ImeuTUExbQ|15>^BH>71%(f2kJgG$Rb`Q=O}(Mri-`g3jw%YECg&BP8=M(Kq^==;mQt(GUix<KYA5y_>v5|1vk7xS+vK!fnSsXKw<abF#4Mzd0Tr{e!CEN416ddZ3lI?HC}DU?Dnm8B9W#XPpND~wDHi71+|ery!HNA0bh&nzykKUS^<t3Gx6y8d3-lT2OZJtg$vVB97oaMxX^)_fN4fQ)`@_%b>n3uVrnAfP8ial%J$!%Ii)XZiecI!L1vfN-o=f?psHf^J@^KWlQQn|MB+|4u@Sg1`k3-PoE3dA%-l43I1zUa?ZkHWFnQ?%g94hyzBjplEodjA=1x&$Z9}<R}Ot20u5KulK*e|RAaEimsuE>?93VjJ~LbA^${fIfK3cImWvLqmG7*vgoJ+SO9!y>?P8Z#Xlwax)O9b{8X*l!YhHvOAm$pxMXR@D089y|KMckOfXG6pt2@)@YqrN~(N6>$yLq%+YRS++lHNI=<kku~eMBVt>SI7fC4b}y{RSzrgJj8Q`EH2Imp<Rys3z1$7I58vH)0zA7*sSg$I?6s5OY2?Sq8;NkzZ&po3_2Jm_*$m-!NtT)>qWuY5KtU4PGB;5f61T*Tt&-)w0pX8Dr&XgzJdw6m=`M)J&{$z1Sr)Y*))`SS6CFiWXHSgFTLE5M;v{Fp*hKk+plf3ahi0^NeDg-jsEJY?c0+GumzX}&YGBMX)v^a!DYMI_T05<JL+{L1buFe!Z(P#)l**yRRn6(m9HZlvO_TYQW@vw~X$LYSjA3$Aq!yvXx|Alq<9+uH_-P(gu%lLr2D$kVG1p2zA?1-}R(Vf%#cAWYKf<!o@p_HNj}9LA<*8d@GR23hV}%&A#Ki512;tSph-&oYy5J^E7NXowW>CAW@VPb}L$hNG*pEc;{jnc6UXLdMY4ZYR2D5)*E$+WCK;2BZVgC^mj_)<eP|i9)4UzeJ;3X_gXAFjNcp~a!tHNn9qb6Hvc+yG9cTH7Yix$60$=~kgNaX{ehTyxe-UwyCkS;4o0)x)*6_ZppYJ;M3j<PgLyh`udw5_45Z9%#4<SnPg`U~8wxAxT?-^EkH6Bmd&>kjJfEr?&W>HkC6*A?yYvcou-0}ADd5qLxkbgyWsp1|x#pU3ePD`7QHh{ZKsil(9pXQ#}^ACP(wi){3sD{nHKoj;9``uYP<wLsPZ`2F7ApR$r}ZQ1d+q$^2V@P#zf0l@TCl>xC!aox_CL`os(6KepL*>mWSoSteo_a6EM!~jp>MeVJ5&H?k@nmQswP7X<eQmM&?Up_#ysQmz7Pw3g!W<k86Dei#e^7b_;#+MvjzgmICS?2CD159`F4`BXNxak3`9vu~^mJCd+KaZCCQP7bK6>sizpWxtwfTV*)Vty=E3$>&}v_>^&nD$&2O0oyHRE-f_dX#q&7IH^a?4jh!eFwB@#xh6iRA}({z8Y}Jzzk3{)VBtCo2k$q8NPHa>&>#H0Xof72Cg6Jd|j-sDy$|+Z+BK4sZV~$a#~XQln8R*u?hxqXNe1@mZ8EaDAJ&qW-!pD6z9y_^L@na7tvu0_o(VrS;1;k3jtEg94av^p67d_&6{-+k{$<wpO9FEhB_<Uuw9sp{-&`Oeqb{fXvF#?$9C~C<jQRfZ;mHghT%t6rI@W`1UF8a^B9u&EbsoD^kxd!#eT|Rry7uk)nD9~8r@QqbI11ZS}>-~;_(AU=`y^fzrz6-9#F+wT|TU9mze8%dcQ04Ye-GoV8|6vfChiv;u?jaaa>vo72#^j@TxV4Jk3hXzaj8`MBD0T_>bSdDNjvcB~(OWAMQ|wiNX_P=ezO!rt{D~<+?W_w5ZlH-<N<nu{qLj%bW{Z#?5miVDUDT9`p_m*NpS!h5T+G8@vc8fpwPwB8#|SlI}-TjE?;q*Y&R(A(JhJ13MYirv7L#B-npJ3}Q+((ARdz^l_A$!tW3TLl^|FCK@AZ{d`Oz8!kjDUdoZv=(Z1>r9s)bEi@|nQjy|7{*_V?t2G-8yMajdB&VM~50tkMbDj~OX>EKFTd$O>z|fQgJdK+150#Q|iXDiV)N;efG3vIH-q+ue1>wvHB+N1liZ!93h^9~$%Y@|Iq8t^Cz9pC_(#Av$OI|H6E~f{3lt)*yxTT)yjHOl-vmkd7%J<u^UE<6j(9a!Dg|W8jc2P~up89KPr#ZmJ<UxOJN&U4#W~MT@+&{Y(08SW}Bpwr-NL&Gh1(e4>alhyR`Adlb7i{*cLbnA!HnKJK$*&B&QH}ZxMjft_p3LGkoL~Sl==CU?vgRw9e#h~t*ecM{r!?m3NQD%Vp{oINyt&geW4Dszj#Npl#^b<n;gsg2wfYl@R%q46xz0L#=H%0hkp)KDb7w;<_UWom85Z+<y||QceOd!}v}sF4)4xpT2aZT`0;joEp;9eLLlIRT9uN=^Y^rZn<>_pBqj1b8mnZ#~$n)QKm_MWzmGZj@80~@Q4M}Vfz}TKcjhwumV<Q~*Z&i+MLfOSmb-q{2JiW|qQQBOY3u`=7>Z3Y`88cn-&h?X-X~7gt^CCuX8UgKPrtl+?{+P_K9$w6J1w!4bkWroX`}DfYfb<U49uURCPmV8;{Dhx8uGfNnU85t0dJs!+gv)RF;`n&zeaPNuS$2BBlXViAX7<o@>}yT+K+@7G<l&OeA}dRZC4B-Ojz^8x8+2#|Z^*lX%yRDE_-16eZO5be2Wc2ENPJ6axaKB<!!Jwk%ga35lr8|uCPyhB@y&L01SQuln7Ch`$NZg1?i$~U1aeve!aClG<l>y-6LfueU~~cG=e)XsaZe_5>4X)OyVwC@@%xf@-b#QKrv*DNUCYn587qmR1VAL(+VuDP5nPTEebEen&%&XE97hJHEn!Gj8gzdg{{0-Y$<of`@zHuXarJsM#%C2}_@n*r5cl2-T&#w!Xel1U>bv%GQUI=2M>0z?;T1pV72RN6<vmJ^fRN3Zqx<HCctxLQ)xU+r);2;ATvOM-gt5fq9^JopZ_BcStT+r=2eQBVbZ@JV{GA_OBE}Q8Sbopm>!`<VY~&mL*d5g9*)4^K2app9bV)C>o6#cQwUUbhgNc)oxxAz;>=$RCu(chhidDI1eJF4&+|bwUa^Mib>MNg`fwSfIsoBHNKj=>^i&&S5M$<>E<2;z~7`()zK1Wo3CHBBA_nbR}G4foAES{2%exNV{U`WmDMOCVm?8+NIKj01p<?O4G&ZdhJjQRmf5I~v04>xl9WcmK`lyzENhb|s=KXf)I0qd_n75olqaQ#?1llyx75ft^w84K+IA?2enZ99`Wq92`}MUp5grqYL%jb6Qo!w6oIwM?`YPk$e2%;4K*G_OvAIe`vsm&!h~dt%xDLSSK$oj~P>R7(aa6aYg1^@|Dm3m?5^96Ho4{1+MsFtuWvG0eE<i-aVWgOqi<P{144Z-tU)y3G=9)h<%FC`hLj2>tR$P~S;xs)Xi>PN;;A3B(9J7z!yya)UpdnzXRjz{XGHbOH`Qdi?df%o4eGQ#fFANo|FXQ!N`+Xn^rz@TG?zl~XkoK02OgrqfZKQswB%2hoO`0W`>PLX!&kdqDRYxtR3fFn{G6S|;dk9b(8C@(JIUrw$5%ag;!q?fm09Z&v4WJt>%H80&@Na)zR?=eCnQvV!wzoT{|wZDS-Hs_VQEzX)MafMwHg*fXN4xZLWh?k||%h;ou7Qvf;iW=Q`k7XJfkQ{QL{ITU?zoZMQPVn)ha0J^%P6Swwli;JHNp5e#)Dum4{OrRr1j)0Rpws|{lQBY(nR~=Qf3Ti`pucJ@Uww~V8D|i3(mGK4&6Zyv{gt2E-2#&t9BYnGLsN@&)@VmFKazV7&vvwTBTSFZAIz<okr7v(1>=JNQtfnH$YYoT<XLUt#eFS=S8!AG^7xJG39wsGH!K<3$8HfZ(5)EQ<*o6mpi9oQN71{xF&Gu9(<_pS9v_pyM!E0M4fp9ed<e1YbW3MX1Y9Adbu|0cu0*pb`cewpe^-z7$p5iDIW)NJybiFMNZ(!l|`Gk+4BCBBnu>yE5ak8cJ&24AcY4?*m)NXKwIqdG6B`*<(xVl#%9X{5;pA8&%&Jc;O@z-?&b*#BW>-)@MY_r;O=`;4($_F$YhzgTPH`HPK=>4_n0eYEtI2)KXM%6nj58xpwoUX6UjYuCq+{KzPKbcL;@kUj>$|zlo{PgGKU&FgjJ8KRX$8Voyk~NIlV)4w-=(w$U`JTFoX&Zoj*&msVxn#dDYi5K1I-lw+5cD_<`muwY(8iq3p)fRK3pH68KtG3ysXo2qN6k^Jij&Y7t0#W}THd!nQJq_qqpuJiIBf1R0QK6lid{<@h~FBc2vWdt=H4?=18+zX^4QO-eJ*kX$_2^@;d?X!;5!an!HUF*!O#Lwy@s_U-b)Z><Utvvjbo3%X6&MS_Vx)ov*ljj#OKj^_`%7~xwA~@08G@Nlqqak2Nt6`w$4~ql}|O@7(w#%@3oj++{xJZ>NCPEB7z7aFW~#uB4<)j*V8x~c4s!slNByH!(<I+vK=8T*)ZXidjGHrRLbs@4sq4(#BB1I+qY1ZVHWdiM5fX23OQ7o_*`fRbb6r78k62M5_Nh~bxAMu8%I1xI23_(xxvppRmr%d-5v&j7m^>4N--PqZ_TpD8t=O;4!#7tMCz?6+LJ^}ttsjFEsuCI4XL@j&*2PLwQNZ@MPbI53<qt3>4}~q`OrZ0J!422FVh-PH6--u<CQMh%;zAnL8rW~$n<2IvK*y&6{{>I_8Ks2A%ddjfQ@R0<DV>Y-%`&${EC!Nl+rNMbaYWouJYnWVc(H5QYCO*Pa6r2r(NrIF$bDU76^-KH++aVcbrym<SvihqM;hZ0xH7rD&9;M1Yt3lAJexXPd6tC7RoXaMjk3Yq4or=Xe$%m+C4yztAV6w#NQE&1E~I~<bO4Hd(>=pZXwJIgs8_HFT+z%y%`k>Qw)3BD3t1#B|cb)K*;$OG-qNNP41E`o_F(Ozh_%?*#X&MAy!4#@@J>q#xAY+72TUeu|n_1R46{UDL7lGGI2-g2x5W&$<u>Umrm|DM>0s03ek-*<@6w9nl29aDun_D4h8h|{OnMSo|FPTk*{qbhP4(l2uq4|j+*8!l~x$StNEI<LoG0eUKpu-m_oWWNvyDr9h=19&a8*zQ4Cbvzd${Y_i%kh*@4NOxu?2k6|U1KeRHP}4g?veGWpa!BvrECXpc<QgL~s9r9IeHIsHcL(xe@LPRGvdXz#gk{XaP@-f&}wbYU~wMROi(F3Wn+ovf{>qc`IrMs1rgw_{Jjz!U<}NSB9dxUQ%M^!>w<KSE4{cv-3_`vwz;LH1N=fw5da8uk$v1QcVylZbYpzVXCI7n75%_wp2cX7t&20rOe*)k>UtEVjmj2H!pms1U3X2u^~cy)&{U6fNgzASl5x-6iKUOaGS|d*jhOW(ftjO+oP)^{NgBX<=)jv%mQy27^3O*VqA;<t%`atO7{qJ9c;=XB~*1Ng>h6%cFS2RK8tJGC<+C6h97(bA8n%=i`~yh6O6XK*qUi=qwTL3`8*H`wn@};^y=&N_AS0XNjrg@lD_Rt!ZT3aU8BkHMn`4KJx4_?UhcJ0vL-V{KlRYY|NZsPf;m7c0&$>DWOA?2Z4>AI)|Q%2{pEWTpT`xo@AiZWrN$fK1IlE6YecX)Oelbop4@Um~$pN@1oHjgt{)LG<UYrui~T04Mr3Pd(a`uD#G_SNpY@Du9vA1!og{gmY@K<3LLCt75d@>%-eG(V;!C!nI{PUpG_13Je>*VBxn9J>QmjPEgCELsUX3nYyq9+T)!LWqKVST_mC#@tVDExbZOt)`sU{ukXXkGQ3j*PLUOYrWf$iIThdcpn>p~;wwEGZs}8Tm2bBE9gEd}V)oQ`hWj`AkMb;pM?G4!!^Tj#?p~46w5NpMKaSQ$dR%X+DZyH5R=p1J$$j?OCa^QJDN}v%gs0qr17y>Q;r6nPT8Cq65ZFh|3v%X^zH)z2yt~YsGzp0C)D&_sezL~2*%w@eI3XfKwrq`|5RlagA<_rh?7eH+)zhl;nd~;M6qRm85gzuO}O?5ro?8L4ULlEsmlGu?fR-ZxGVDGlsHDjrcDtFxE2thR$ccUzN@C*^0{4zwr2^gKycM*wXiRp&&c+BNAZ%$nPQfQh0goLTBsT-jYi#gWfB#bY>`XZ7{QA59xNITM6H7jmQ(c?_*TKkhuKM(m^WeF9U?u}6H*V*3nS29Ah?I0~oY!*M1Us9`LwuF^m1NO%aMUhb*G0j+V=5o_n$e|%|W)d>D`D!vF8tGzZixXzCYuM!Q>qB@J_=QWZqW=>^VH7?N*oo+{d7&o+BXfL#a5Y3~2ZAl76`dA0+_n%NdJH~lw@;rMX~YErh?9B{w_p6{)+k2eycUJ)x{#d`y#fCekCFZD(KtksOn86jp4`-`=WIb!JhP-?5mjf&nXe+n^sye6HBX}ADtPV*E?DUror0DymP{lp><n<nPxO2^1PJkV)WX<6pn%nDCTkF7`Xl!N?X0e=9V{^kj%Zde9bUnt%8r0Ou&-6zfY23vJ`4tyNf7%_tfcu0vKe^*zs5<h;2!4Um5cL-qq5K_MEod5PId_dVMvF*<ExQ~#Iodm>0c2m0)SfmUYo)VE`>+11v5lrBp|HeWIV1~oj8i;V+s3~HlP0xm-YGCYigNSCNS4?;!Kafd0HhJRmR@xZ5w8VH1YbU|A0e|Nk%hM>+G1CFX4KJ_xEz;CG>HcG<g9qvW2U$T*4No>yFEwP~}RV?@(w;PyngLq$(sveb4r71aD^6I?zg<wv8|!O*lc{sdEojJi>XJz8qPn-^4Dj<mL}K7#DG6bmbKFn~nwJdz!ELpJu#t&)vJh#uKx$vOt{)VyBwaR-h|3YRw(46Vi8!#u0KwNSMow^utmFkLdIqG|S_VXW7>%#y~#JQjGp+uoA16_g%>oVbxyz1Uv;;O{q<=g%wU`uKpv+TL|KFMjGPRC9VgeYy#1xcod0|6lPr2MI}_fayST62BQj|!GvaXso0r2<%G|k<}6V46u1fH<Aez3TYaGmnpCWniH($CeJvP`xQ|a`cij?#Jis3>F3n0s&ip$uw+{o~*bB<~d!mW1?9NU^s#c5(`~W^3r~L;y1Y!c};Tw4bfZdIjn?NN1$u241Ez17JRC{vEL3<OdaAwxM+W3MeYIh;bi7~D#V!kB0#v$m^4DYrxlJ=tokj!1L)bu?1d1~2$%u~}sR}M`=mW@=*Bx_^p8WbqlO_kz<6H(74Tf8Bn6_hFxT|mPIQhp)Lr`fu`vMa&{xD{bZrWjE!s6LfBP(Cf~T1ST(#p%<SX#MP8(d;f*^o>h1K^qNaKkQ+;0p20wIuj9+2R+l4l5ah`trZ6>t&s`>^ga@z_OuCqbR%j(9Uwj>{>VDk<s?XFx3<vM2CGN$cw1#5xzKv$Z<#|Rt%3z|LBCh_N4a@19-6xgB)efd6{8EdRsnG>0(aSU;TBQB?;R?x%7dnMgLRkk3Dc~z0!0{Kvo5_XEBTp?uz?_2qYj&*0(?8)3$s~OYgaiIh2k7)8}g(TrHlpv^|(GEYwAf~@q(>fuA%#*9+23moy?S(9IR)xUvz2a`YfF=1?8Y2B|lHY?$5Bjc`X(aVKB2y&Z*WPB>&;V<kco+=1@_ZyzeK$Kq`y^k9@N<#2sUpglI<r@5}{y+5+UpsA?D>Y3mKp2wRL4*NJ4Grc_7N6Qsus@98U}uKhya_t_u}7lk#?+afL$8xFQM31kLeol`BI3?wMSN=@)I70H+~Jq@Q1R4NBCu}=~64K@$dUAl#_m7VyR!VSsCSQAh)Im+GIw*I@e!&IiPCFOWq%!2V>E!u$OM)u20;*nGtBIJ+jyi%&=b^Zf7+l3IQG&n+T+(euIMakfWcJnDKAS;|?OC1(DVMWcbP9M7;dyuESGT=cA!&}nF#86I;O7aSwXv2w|6U#!Q;0Xo$z80Q0HKEy3<_3dyz(m<UQ}-!)7hRTauJvcnm&g?TZXT#d_Xu_Wwu3d;i7!oBL!`;%`;r&!(G$2!ipsk~OI0RsF*$`<){svjy0(k8bkXtzQE4_?{tcx{Hy=o_GDF!}OhVl`D)vFPRf!UU+ReITLk+Ib<8kU%*+=-akqmOtR}&4N*)5{P18}%Gm9U*hQvuT(;$2DhSr1QHn2ia#=?0#yXPk0B^sk2iQ0OyCXvD9V)x}D~bwRfR?9sZuT8ZxlcRxqLA5CMnbhbZYo3+jpuUVsKT9L{@J{;9UMfV0oL(&;aPqpzsAp=C3zMs8ezO3NOaiZPw_iCD-?PYBPF)|Unpm<nr!O3MN$}XUkV_0RI6~VU>8VYaIK515YaFXS%MXH`&lO(=Uu+edCb^o?Z{Jga37qE5I3yAfa=T52+CTogN!q?2R!g>mU)|@mZY^zD`FYao`*yWtI0Bkr0#2nWDtkf^yaDo)G`k9Yk0=zZQF8BvKdCySnPug|;Zfi*3(3iU54JDk4j`p1B)}<*Owx1EYZmv9lk|j80Mjn}sd48XI*lgy&T+a)I_+HQ;Gyhz!>0E-wInxMa9d#?bgNuV+&=M0&OO@Z5C)G>~-v7(V!bRu`0Zo!$zRmNrLJXke%w#2(<Jf=yE7001P*wc}M+>x1wxn=KLF%C#K7jZ?-1iKPowum;=#1~sOjaXdftGGAmgoowA1^?vgi_=n8Yin@9_S39opHUuo*Ooi_&&2G02A9@C<anf#mD)tG}&sgEd!Rj)J<KEdaFZ3iodHe2*VfdnZT$oTxzz$z&jMZ54S>BEMWD<W)$6y@x>)~^RL6`o2Tl)4eCF{h?3Bv1-2202T04rn;>8|I2e`3B#fLiB*IhF<|Rq<q=$$h5A>yhVjL0-*&!rg{A-@QF@an_`f)Xz?LsL}OH40g{HcipK-WB-Y9QR`@-@<ZMZ^rA`~)4qRC7J9$21b4=9txWZI#FiXo6bIVyw-i1V61|A^hOG*+m>&C3Y0##i!=@tP$mc<1I195?Z5o*yze)s@kg$<w~iEX;jawS;LVmZiN?~^A#?FjxKs(B5`VT`yuNHPWlqf(9O@+n-Zy8F3GJ>Rn#4rW6^e}+G3gfDe7&EXou^KG?@d>SI3K+8w}(Cq*vk#hH?Z`R;iNwmOG1{g$IQ1a+-*=v?5jmOfA%GXIdTjFY^V=sdtESi80yPX#>C9*)Pjy574B^Wm(YKRvy!(Wpvwy7$b|<r0bIozI!e6j8x%n!xc%2)Q=~bnykAly^dSc0#v%=aT-hc@Qka?z)mJ`jMR>2tk~6CpdCSPP1GQ@N7DGNBs?VSKrX;ka_T({8tqem2|?uIIiY1g*93sy@u6bZXzpQHq%Mo(fQ`B545;q_D#u?gyZ7!qW|dcv18PeK;{<F}!0<yJASe!Iaj!;nsdWKQz4~#w_wP7<+h1`Sbbd2E`2u|(SvNW~gxruW9&qJ^dtIX~w=7Hxe@uDl`Qm2M6vq&}KI4z#^&zRTnhj(W!>T5ORLYm*3*BYvH2~0aRED+hD>3rb-@!FfeiXaH-Zn$d73Z)e=oRU%`qMC*^LVINIcxbIGkdV&kte(NYz4YUl=>diGSp{vxaE^IK1(RLA(%alHzNDlzy8kUaPyu<(32n!4D;2z5Tx=!(d+LFv2qqlLSO}*$QLuyX214m$>N?9JTL6x4Gv6$a6}}`svF8)@^VWpkd^-(NjESwNogfy^aSr1)X^Ed$=vU_1zh{l+j1m{I^s`ue9vz`8hlFtWbK*Z*Z=H!Q4x3nBz-ae^b3+y$67HKkU5!aPt|Hef;agt_CL<H&X$9~nsVId(~Ro<`#V=Xbz47=;VYue?|7a(QugkO28eX2(^kgEFxPaMxn)+?EGJPp-dhSwFw=0AVs=(?*Tz&1fgEyUw7zE=5*Oz16Ifqq!;PY<Giw1yU~nt5Cw-%^8ilG2GKcv61#}2fHYNZ-m?iUJRMvCZZe&?9e&K|jNq7S+dtifS?Kah^(vzw2er?|X7D6c(BVD0?6x8;5R7;RI?qJvfTi>%Q$P*23BXo{N5HLQ%zrw?o48@_XB4@jXp{&)T4fM=JoP%nv0h&>Z8QXQsj=wTE4xkJBy_`INCxO0uJVb(r9moU?op6IzQ9MAA1O@zt(q#rLaw%tjt4AkeXLlfhm7J%5&|K4T*G{XO{w?N_<2-_1E?ryQ;4JmTYud*6Y77Ky>7yL}9I|NgEp?)ba(T{$toXS+Cy9bGfJaEjX!1C}tu&x6CyBceP_gre&6Fzo33{d12rSV1wpECfO|Uq?yZV^Tf)vsFB9#aJ6<_BwI-cF-YQc^J8?>FY0+Ug7Xxt4BHRlx^C=no3P|*#F^(GH|w$9mN%S``0r>AMgTA$Fg>^}^e_%s;g)q5FIT5g|;fJs-nN3h248_5+9uJ3n@0bmMh*HU*kzu!XAM~43gS9*1)O%Z4zS{<fy^x>2k*uR@JCUbTEjb7!FO%^~m-jr0mH8@EDWQ4p~Fks5$&<Y6^1-a;tKBo?)h#2=1kz(7BxNnzg&damdfxGz9KHn@j&kMGphlEp+=l7<)DRkFowF$@gMBKKRN$rIG*5f3y4vH}8jwwgI?X-P5j1vhqZ#r~AI>U|=0MKd?y!fpsib`AAZ)yF=Y*q{wwcD@i;(-kU*1@IviM>Rr2E#ze!@P_m(`SX1u0Y>9Y;XYlc}i6Wb=U-T&g%(kTk#I5qTg|LLt}WW8J#VwliKw0;R0ls2lI~HGmQjxc~9<{R66T?HdnCKeTO3omazUAA{d&uoyvg?NHmRIrdE3x?v|topFx@=nVM_WR2%!ntf;v%Hpvi!(-6=CRCSyv4yr(1lzr&>8<L~CNO<w~b6cAf?$-{I3u6$M;4rBG<{W>;O<?06N6pGcZ4ea%I@SElwc<l^>WYIuY+&C*Zg8>Yr@{!ORFy7=Lm)21phV4#%ADw1H%xMP&GCE&@U-@TwhSLS^NZ+jrp3|*4G}lv%C@N%PrUxC;y}+gzkS>V@54a!SQ2yN&?<-+!*~z>Fk;hX$B;nP31P9O10GwBwGvS^a1z9n%-Pa8Qm{dVJx>HV1S^rB2{&gf1{1io1RsYP&^A7&2Z|k+QX$K5A|zT(J^>gcZjZ^_M&e7=a0peMhXj;mI8S5^X!XutaB_|M4{JFH5e<ldsX$QI3qS#~GPIn>x(reloDXK}t~xgb@@}T(?&3TWa511d=k*qY6dLkX1{SP@r!9X%5L?&MSqdeQ$foZM`kKyLmXLV#i)|oHaC@TGrct<|<q^qGFECNKbSMVYelAEkCiCcIzS>6O;{ei6<~yc25^vz5Su%q>P})-m)vS!9J<8#q;ItYjQK{Qeg8?}c>ZL4E#|0lcVc<AuI|Yar0b<$d)s;A(+!y_0i^@sLI^6;J9ZfWr?5QfKVVl&n)qAlfTnLC}cZLw;_MMl+R{c?vcpC8v<TNpVelP=of%7@`<hj`#0s?l`nUMB_8r;hB@!&;*H=f^Y**;0{8>#41em;)fYOP=nWCe!M%f97+NVMG;<8GU~SHOXPX+SJQjXaEp)xd(4K+8Rrn?X(Be{>BgOZj-(fyy>aD~tIGl3hRRP%w!~JalwPcqJ0?W6R3ieG0M-8R-9mxO?KifuUYO7r4fdV`qQ_{jh8HueBQ;{K=!}MBuD=a}dDtxNf?ibxx6*pF1G$ew+9W@@@*`rG!}Z|BEa~odn-{JPjNfUcs2Rz(=OkM<XYRb3?^aA2do$MmH8YG`UrV2nOx@76-INzi7)5E3)uj_IM3&C|s5;IpC*yHUFPUS?4atpz}DJ%R_H7msM`;Ur|F#$^1Gp8HgDVN-**3-IKYwB3z&TPhDn0>CpcQ_4SjKrw}qzOkEK@sC*#tush1gayAe44MF_8ryIJmiCo7D0Hz2&K2sx7+?fAg3NkXCt_XD9&1<w}<Hy?*u@TT3dQRj(2B22C_g{H6l|iv4R<}${JNQ*if_yUFd$VBdwsAf?`H$*{cj}oFy)IUzv+zvgcaAFkNonW~ieQy2eMV?}N>}RNDw$-cHNy}+#`nk9xG<o8N;(y+EAc)}!l9R10>ESXw(PHyR4U1}?fvQc)M?7IVy)#Vr~_WrN~E#9;z5<P--OsPx9cI(2?+raz%XURD0>y?Y}p;pBfcFa=n9$%YR8`NvyeQlA5{zAV9Bzl-xwf$?7EC|k4;0K;yp6WdKeV%iJV%TbzT;5gs0<EPCQd@!{YAI>WW@=r~a_BeagT7OTQ2R^DCl<Rk0RC+@<<KVDxS^4!kSA5;@2isZ+WIDzN=M;3v$-(z`J>2B4pO5%rob15uRmhbHPnj>aL!Gt4_MX=J+2hW1`-NtwwmLa&JwiNDUs@D4l0;?fT~)@T-(L<ptv>0iA3*t;mEagjRqv(T`!3uppY4lQ9#a6Fm^TFGFwn@i)o;%79B{>0XON6191)l1kefHUpNHG@MvGT{Jd<|J-uE|US#8M)gGr8qH>7Cee4w{wKgTXv|#f}?~7oKqFx5j4JI3(Sct(hW&y+v-dHHK-|GWwoJPDFNl8Pf(hzGhu4Te^l>MwMRd}$8nlXy!2Hu$Gjgh1f~co-aLtfgFuWFBEoP`;F6G8)4DQn-iGj*kIalqx%ju|l~k39WE6Zc-JEh~6%~}?7Jr$_i3heX5_V3BIm6WjXFUWHiEq*foi(Qs><cgZgpSC<=DT|^&p~&BPnyX@nN+SsQORygSynUC7;#&^b~OvOq6Wj4mjX%pDHiQDbtgYxQ$*eA#lad6LP#>MTi??(AI|5DtB~>mi$@+5v`yNOjD++L(T*<mrJQ{^->kBb7g-6tX6CldLjJa%u~9q2?VA6r6yCw8?>^7Fe6({2i!-9f=PrhJg6`7}o>J!WF5vbDcWK79{&CMa!oVq}8}9P@85;;QUA#&>Md|*djUK{Q>~6>$x87(zFGU|{u>x3lg0Z{~5;_o75<z75LWvgsZ;eI1<!?Ya;oX(qH)^XNiS7D}Ad%RNb@YZ&o*d)blG$KuxpG!xj{$R|T4W$-UY;I^(U5f*u(mLZUs4~{*};*B&q+j|HqJV_iY`ruJx-Za#$m9sL^?TqDbo#PJ2;l8eu!q@$nDiyrqYjY3*2zAKQZY;Lq{J^<tj@~e=mQ47Fcf^w7;g5ppVik91Mt6rNxT77K(UaWdX!VJk-<9Os_6QnzM<?D>-V0oE77buTU$;1F|B({PaaD>B=`z7%bEH>!lT{L_Sb{LDzZ!-3w3-6ev<bBLB@-d7l^=CLRSxHM&!->zk4oB*tMmx4XS)g#{2W#uf^<2hri5XZ{qVg|cK4PLa{M&!&qD4r{C&LQN_EB=g9^kT7_;Es;iVNR?!{NQdP@HR^=jD1!CO3{0{nPMlY?u*av?Jd$d{c?g!DHW!mczQjRFrpKRA!W>XPRf`}I$d47S<{Q9PUNun<Qn<XBW40W)yd1k?ZVhNN59Ai!YJ|>b^Jkd?M}aOZ7+6e>uot8$oD>p1{QKuCX)=lM>8?U8ek}2KB!B4{$N1r>!5^KZTS`CdJdcEx^50aWV9Rk>KOzP?)V)|&M`#u2N{DkLsP2g!9g?k}*gE9F6`;O$aiY}1+f^?@s(c**;m=xQo_@bAM07TgltTDJS__JSgXr*O4$rp;1<-og7uY=mr=%03-*6*xy$@4rL0RR6?(el;tlu>F!*P>xBM1&((5%1HX#IrwMPAEaWK)z%h9$_4F0q&T{%kn1QRC!UcIIT7w$y5)zuQ9f0C?Lo$^xhAj$E=>n8WdCB$GlfB7J4*CfGJvl4PvbVAS*@a-)yz-iu2~?c-2&wzO?Bm84$lj9ja1Li859!6l7kssp4fUIPZEL!9D%xU@JVzh+3ked8azGj|VPK;)bhP)_&2|NrDgKMm0PaJ^W1=G#zjo={2a04+WhTtgmOx?6Gv-dmS=e>?##DDQ)WX=FmBF4BeT#UW&MW=)Cvra|Q0TqJ1U2dCnGuWo|RE>&7SoD&cV!P*jZ$4sCAc?Z3w=m#nO8Us}ByK|ieMn~6X4&dfT=B2unFFOobY`W`Co+od!hsQPYi&hDp?XURsY_{I#Fy_XS=-yL&y0deF?YKCSWD*wulcf}xNt(le;$Kb;v{yaHLuC?Q@mVfm00~G+`;&tlxL!SxAq+{6W~M6cWuG!(`)*r=EiTM)4r>$;2^FkBR2VHJGiB*ftI^2J?&^PoTfbTMW7!z;#CY99#xo95!)JJPF`8iKiM`F|JwzocHwczq@-uVYt$z!D`b-KZ8MpmBcFU2k=6&(8dRPg#-2%cc=^~kHl;^q>iYPvAKtk=@bnVg8819&Q$CZgQ_fw3dSzfzKZ{eLtZ-!D`3*oi1NU*oRC5Um}DkU$~m4eAmAX7EI<B|tJIfYV<@CZ`<%msU<$BJf(Y2r#K6fN)98>7Xz)R4l}BKfws7{Y%lEH^?|j+jcWfmaPI!$%|K8y?F;6%p>YF^LIlr>=5(>1D4mgY<Z6Cth%?#T~R;#ZR>>_T&Xo?Po9=W}AFUV9PI+x<<L(iE(&8Z6ZL1Aqce5rYn`{_aX9X=WtPP;>`iEgH%+CECdTw+`B6AKaT)=6?A(fS>EwsHJ5@Q9R3>gbZ+oo9$_;XnFmtv<nlN_=q6jEgaw>Of2&_d%<|e_+I4*rFORXa*uOOOj1dWIrANBuE&_Ur)W8m8A6?hhPz4_hPsUzR%z)kE83sgf7gLI95Y}3fB2$rGfjdnUk*b6QR!MhSEo~=;`Nhed(^)xg144WbVP98@%izN2Qj@ck9F8Fs;ogSSAGQ`A73)f@Ldf2}_9Y9(Rr}fI=OapYOfz0KO5NTw+1!D0Z6ft&1m5xLk3DK&K$0860eA#lM#j*&Tw;^=*dBUAOQnm}y-I5zdCOrKinqNwi>UlyWKV&J{<Hov0=748=H_zXy~r0O(#A3trO0s!WCuF6_#i^~b4;5!3vRbiv_pN_Vnp*4_dG;}IOg)SEC7M!Ae;MlAAtf%tI<mkN&LHjd|nMEqi<rm`Sp@wMiaH4Y91_nn)9k(o3<6f;h#mgI0F1GWec&);NSF8qdC|Xt3I)&mJP;CEG5&CRz$vs#~&9dXW!vS{8!mWcjJ{a49BMcH1Wb|NliFRU=5B5$OmI(O-+J=T;ss8<qb;zroMIt^Zrl9AXGB0(?J@ilc)#q4`SW;ZnZzx3a+YnzmQY}(?6fMEwWje*)dq8%cI;rE2<_OQ!k}!m>62cZU;(lYW5me58!HN)iO29za>r$HW0;~dL2Zq4WWr!9>G`gW5XZ{m&xQD=b*659X4Y-o$wih)1;HDcp*jm3kEu*pzC?Q*v+`3V{^I*rhg-mXBasyQI=BN(7OdW@CP1oF9>A-N6VI^>ab6c+eNdxni9;|5603gfl9c5fAm^)xOkSY5XdcA);9q%zA~5=g;VYBikV32GbTV3BDm=v>9hn0kw<|z+`3Pnrt9t3#)<z5OK7@XS&Xq7J9sD2H&K_o(;c)19&t49qYR!wZ?b?cq9Z|+k4-DYr5{lSZOHA`H^`b<!(qJ}`v-#9^@<!Rd{!9xFZ+jvGHhAb$vkoJCHPQYi0FbSXE_w9iG(+8I>KI{TUI9!xj1}4E7WI?rUN|F1O)pTY?1g}!&7p0Wyu)=`PxH*djvzZj<*yZ<HKT8bVJzE*a>3711Q*PYNV8wnLORcuYkZad8<+5tc-r^Nf5h&G4y$0kZmI8K*tdSu+7#{#5XsNQ4tPpVit9Q9yKQn!7~MQ3^z+O?O@pd<qm(8W(L}5$j?l&-3m1un5xo6oppf<AH?v90DC|H#co_$la}1>1XmD$E%n0(H>F6lb<6xfA^N+K`{6+Vt}c9Li=Q?oIO`%?nqVkekVhu0X!E9S2U321o&6Q%w@<SPpo7!G2*pixXTQNo=Q7H+vvDI<vk!)7<0>Hz1`bY5qR|SlWvxDHun>zTRTLGPOU_7vNLoG<-nUit<Nw9vHNA|+BXL}7^@2LHyi`;yu^-DE&G46zt`nXPA@B32l7|PxqPh-uG(RNiQ%ZodZ75oWA!A>;>nM|;Vwb`rS|s4gOwXWQq^+jX;o?AG1_9%86~Be@cg;5Ct=ZbX-7G*b%R3??ptmmm?N;2(vzxfeuUT$FZ$YHW2`1I0<Y}=HbgTnzu>o>JixRX7)1e8bK2Y8Xwc!FabhmQ<$4>9Y9M{o0^?}{sD^BI_@~lSgvg1mrI|C5N5;*3}_VT+I0bCFPx=Zv8G!T!d4S-bzco!;Qe)w-);2Tn>GHNNOn=Zm-?29LcqGq@9k;vY(GxB@WCQ;ZB002O6AjtsF0Nel|9NDNpk4TN#>wZ+aufXBSmX&J|(@lA~YiZMd2dgcxkuN{7iCmVjnkW!=;m6af&fKM{A>_pK=KBrq*bnmufOj2Hmx#jWa1DjNUMS1!x}<{-PA=)PF75AhCKo3tQdSht6A35=YK<av5e9?Ub_RGO@X{EO9#)x5=40PipOyT2PWSomG<xjr_}=|K)5>M+u4tSv!Z_ta2qT@|)uT&sCW$q%#*Dh3-LZ{Ux$6O?I+c0W`8hU8Js!H0{VgmY?8n`jmwnk9`M4tqsx)7e5<DyX9kQXrzW+G6pqGfkHVK8Wvp4DvB-@<vax{+i>5TDzsigmeJNG?S-$0aAFi*!xpIrKUEoCe%OL9c;Vj!id8UoQ(mAiYnAxJ3|LD~j2=jl8rG=*<$eEf4Y5@8y1WLRUTI656CZK&HY>#H~IVP<`-hOzj=&%2Cu<A;-Gfd%5HGMH?d$p>U*Sf2*XGAxVzCHw8VxO&#uOX^eGUIOwA3M>VqoBfsald7Bht{gTi^8QJBwhu>o5rh-_E?Qr-u9zh48G5wBR+}R^5kAR|$WA%)KGtZhy`6^nb95#lvnWmbxN;*~9jI~)!_zL0q&3fmeOmoUAXdO`p^|+HzLf3_^HHyU>^Md*iZmKVpwVdFg@%+g2oEI)OWgz`*^8>O2(d`l`lI!vBkIU-SmMVP;4E>z>8RE+oaB*tjpf(xFZb)ZI24B?ZPx8(>Qqj$pUnU=4Wc?#3JaYD;!^8Iw#mX_506m9Lk5m~u)vWE7!G96P&tAUsT7MywO|W}K?K-TICT^1mLB_Z#fwrZ=`Ic1!4^}YguyJNOlg#KVolU~TD538CId<0Yxe=M8?mQG&9j$AWwdS2MN;&(l;sY0*k!sj%x*Rn?xLaqKlIqk&}St^nkSS!eIv`KlVejEpNHVP_#qUhSPkj=KceS6!5R|ut`VGoIR_|ZSXGM(S5zpk1m#r}HekJ811Mh@<x7wMuqoujkc?mYq-sExk#JE#{3I}mXOcQLjnSDxo4yGtmGZqr1-~-=DaFH!Gv={SN=mH22PLE+Ned%m>l5270Ugr+D6;)P0gH#MRCwvR5<mc>Kma5jl}KdKP$UouM#4ZA`~fb!hLmAYuKk`YYhX;AXm&cr!IgJ5lk_Nq=e#C!lzvW@UQUdIR`j0c8@`X4Q%xee!cZ$VZqGp%JRLNJdeVR=PXs~gIbWaoI}mNFnqM~IQym8iT!G!-aNCi29qQ%$lLsR!tfe<+gCxEgV|4gySK`>VGt?C2W7%0AGvDNC`9Kxc-NHEo8S3cDU_hgM`UtMW9d08T<W&G?LpbzdR6{H`@WJE_*Vb3}0Zr;EL&1@;F-2Lu8OM6Sv&q(EG0ux<fLH2^M8vHsm(UB<S9X)Q0=xcDKPuuf6Z=q{|6+qa2q(-J{IvHrWzqDnG53?WZ;D0VEce&_7qeV`l|odu93ZUEmGhgE$2P$P?4}!qS2~KCwmNQOnj-6MG3-DbIRu~}>_(>mtBR~jrWh;hisTIuO=^)BrEN|T$9<9kCaBdO>K;4=%3QM$;v?We*mw8U5N4?g^W>^RtrA13XK`ZE`%8JqHnN7vz5Yhfw-Q1=mUt~g2#Lp6&G2UwMJ-6+N>w|gt{S}zx}-%DHM8Ik{{yn1<b+4e+EW^Of>t*-QD=vcNS66^DUPm$`0G2)s${y^k>rgbEI{>0CN^jeg#B0rb%;vuD0`c>OsL@xHfe0sOZ7gqDtIEtWA$)?lj#vc@g4i=C4rine$adY)OX8#qtRLCuMvf^VwTz<>9%ktWShZc%wt@%u|7gh|B%y5H$lF2*h(-BZx>hUstzuH`L=9kJrkV^S%WEta_>mgnA4_DK`UumDLL#*TeQ43MT_Riqz%|(TU@DS6@sKF?I<<6Tc}tA$0IoaAUXf1XP>T2^kXNXzK;wPVGOM`^0-^nD=2A!`)mu!qyX<ar`64EDM^E(C69g}3`hv5bfQVr--bSIYlQ<W7dtRL&f8%z6egmR*d>1f96k&OtTPQQ0Tcx$grG9}^M-?<#nOC{QJZ*JN8>y=F@UU-8n@{7i%%4k1Cj7-sfd*7n_^K@92wbQOK@YIh(H=dZ?qn*F8FoN#OA!SfZk5*NG*wRDaPjzrxY*q$Qf+DDXBpxg-8OYivUeJ=?#QDW$mdn5^(5LqaFXJRl=NGNsHP#%3wi}Gnz)GhrzM_riK`S(a!85qowy8^S_w;aIL82%?r5!B&;QYG|mUC@P>K-V%7;ulEy#7eB)fKay<^Dc#tRdA#3Ym^bST4rceP_IH;zDS!EZ6f8R`SXO(s?k|8ggqeCHfChd7|v&8Qf?SzW@ErYRNlzA9kH6>E!UKE{hHlB0`H_t=LTJ;PEbtT!dR<a1#6Nf9zXPtYh2LZ?j*W<MtLcyG>AgRya!qrqlm34g>EtH5i2-rX`V(=nFB^+TWhg&kURkKIGI9T5c`A3i%#c?Y5%-DN;0pbq)%WV?yw@8;xBR$^`tDIhE(KP%RT>exK12&aqijmg#W2C7Mkg0hjjDDIam@u401is$k2ZmWfI8N%ZR<0{Sv{P~Od9sv~vbD~zy|WT0+l)lui)af6h`!F|nyB=f0hO-P>YO|?MVZ_3YOIUcvFh;5*nln+(c`1|6O%UWl1OwH2<k*hY&Q_#tA}`Z_Rpqd1K#=fG~tzFd*Ru8G0CGpRR#f%HLnh==NhNu%fnTbbF4)r)W*qyCsvO}bgCKQD1kH<RVGpz1X68+QY2>s*q;(<2#V8j^k4BK^d*0}=)I!a<?FJoS6~FS*(V}-6?E`woK{M$L4KF2_z?zD+lr7M_U+uBYeSBs$G;5dDS)Z?Gva51S6BLq1Sf#0aV}PU9&J;W3y025Lzh59oCXgjs1*383SecclA#9c*<&&LPs~!v8silKot{$=D(%@A-g&6vs`1mQnDW3fV20o2^QrIehJP21Z(N~J?oNAoKHCDmPKYdJZkRF@GYIa<X;Nx<QGk0}T&M^CjtF$gkO+qYVY>%qx~fYlRG{(bh-3SDg`EA0PX^resRC6@%ta92?Dc1M=`(*39DBR)+BpA2^fqwE-j<%KIrg@MlD)}9lfCIS{GZ(;K{-gO?{ie`jROV%RSWfP_4eB#hVRW~p_7vQQr_isTxM9z2UEY=AGQlbq<>V8+X-FC(3X2CBwfj6SGwP;d>g&ATIyHLNx?Nqeu>N9;^o1*>P{-wC`v+x@JL~m-bqS)^XvHk5}I<sT8-_+a+UKoQ!K@GU6#hiFQBLf(x@w-C&g>dQoRbg4b9q}3Io)3bv16iL=~wKF}XSQe&cv75Nu%V;w<0XH!+4v#{9RE)NtLSb*9>+36`DFs0oy;lt#X5t8vJ4g)WgFqDMw7x%C1U7|njF9xgFnW2$_u_h`-!32Sc7o@vU5%(1qd1F$1P8aM#vREvG#(5w51{982%^u7R1^;qx_UilMlJszDWfIlA(7$=+*f{8$n-MVSpL0FnLiAQvQ#D~*W=e_T>6<TjYAMWY_?_Bg4t+$Z#;4xQ5j>#SEL4h?uR&0u-kI08g9%6XLVA^|+!?v=K;6G~YD0jI5I>RU>TFN1O)Gnn4J9s^D7i`NpMzo=(7~&91Ll(1d>1jt8{l|x+EzF+J_YlRq{<8*W8RjifZ@Cp*NSsM4Ene$cxH1s=k*FY-oR20R65SrtPC|=Bsy7{cLr8_^MhLxo@QE8I{U>8b#|%_~$M`w`Ndm9DfEu(SrSX%>2lf;Qr-{OzMA<)dWd)%F#r?M4>`-}hX}BY;P++JXCDi~Sj-XV545m%}LKPmil)!;8PnW_vCh>>|nd1$qJUh8iSUsTm?3ZT#$6o8tdFa*p=A0>sAs%#e$g~VUETmd(Bv`$eWOL{iP$~#iciIaEoSnTY8ArOQ#eduZc_<Kj0cjX{8xJZ(IbJ{!YQB<{f>O+C{g=m}rMAh}RpI&z<xI&bX#)&HwT;v|u2OR22s4CD!84#iYG^Gt{~_pwY;j@g+wdQ_+?>cjVv+6sO8#pa3eL2pE!5Z*Gw&8tdiS4egL!l>Iva+Sq`_W9cp@&RFbX0p;~!`EHRj3CFvI!bezp;mO!QIWeUGy#7%;fswPM8@Xdpyb_7(hK`65gs+Vs*g|ISI29l5E&uvS3A$;&kcj3W!Fh1p2J*<^eZm-~N{hd9ytBc!9hqASmsQDFpxqT8&*hwDEJ--)aed!P_>4?&b;<;Fmf0ET61EZS|)QQ`q+NVXvx%fKULf`koT0Kf3*`Fti`4(nTa!_RXA2;7|Ke>-r<F}6y(&1}97DT*4{5<U|$*|LQDSP2P3q+~k;hGK^+F4N5@JOuX2%QHVz#|uiqcPtIsUd5%)8nOt<3j5a~S^7$n!zv!43nwbSCP4nJAA-@;nbn%TmH9RGm_|m{z6y&Tn;Of<sw4qha~zvLfK7ofnVq{@W@sr3$zem;&CLBsK+=HahB`dr+Q0OitsW3AOwV3IpU=T2QFEg2rr*R-dITvf5g(WHi|&xU)+S!#%K^8i<@pUg%qw>=y%3$6%DRFuj;`!7V}mTzE&C9j=t8JU`{`=8_>NG;PJ*-95iLASaIZBO+#G8VEJHa3NeXa+Q~HZ)T*_|afTL?A`Gcft2N%bidYA*h>a$HCw=V&k;12Mn!{F%SR&B*DQdr7pHvR~&`somZ71h=N)_~76@}ze5s)m;t)s~}Iz8_$xdo2p5b~y|4bOTg7y>I$Is-+$hC{}sVtSuZM3RbP+FeIO{&9jpelqt)CA9e7U2Ud5O`t_K12?Ci|w}YfJTLa61K@>7v*``CCBD>C4vC%pMG+4}?ZdmpWMp(*;4wDC5khl#Ut8y2@kI8tSQS7#a;cdiqI-D#6<+lntY1xsN;)o=&xmZg_gog)1dmY)!7x^12VK-Okc5Z<RY=r;j8OFd7x}g&Ij<J53W<2y6FRFegNPt8()cvfv{3!ww;SkvO$dynKp>vRt&D@l=aC01HGQ7wVQvVeQP+vBofbyjXzgmGgaDcqPSk~uDbJQ+JKa1ic1ySZDJsg9gIg!D(@~)WzS*Ea!CnMm>;ctMz;vTv!u(-FP#f)7nKqetn!R7q8-rZb<HTfS6I~#J4Lo!g*%MEtq4L)H}xjjW9mOOOxE%;3=WQo8;FhOOFj1o*p**Vd6Qmzb<EIETLZ*HRCh*ws7(*9r$BOn``iZI|Jtk$z`jzTq)_Tki8L^j(CB7kl<7_>6%#Og?m|D*$X(X)9<KZmFH0OLpJy56nY8Z0|L+kizdz{q;v^oH&=_>Y=DVN(n4K={c=nlKNtp;H4g6Ip<-Qgh-z-NQLlkx+y@E=s!Y0?_`w$!1XTRVb#_#~d^gchWg{Q0?^%Wd#m#Kv{kUxfmrbt5)&r#hdA|Hgw0~n*z<)(4yw?sO_A|Z1KUiZQNWTn_=S_8~92BNY^i!pc_%&Jb+;NZ~mjpZ>>YFVFqRUl2iK9tSO3B+;JQAqY)fqeO<~eRpxs13vR4**UAUJ3Nw~^`~<@7Af$ftV`gV+Zb{6t1Hd3em3FEa9P{ApXbKz+S$@WV9&Rlg#qy30Z5G?fTK<ksW&e%zJhN!&k_MtT#&@%^PW^n}sQO_&HN8L)a%z2t(m%kF46*}c+3u=}PBZM+geSD*7@8S=D7(&X(_l?|i<x3p9vSnpz1%2*Q>+3y-NsfS&OceKIXjvZYPe9R0Tka?H@=A;DKOtMU_;*0b2;#lJ_=|V@<0o5vOZ(7vfX)!<tqc*>=cw)f^*Nm(8-tBE7kWh!HrzZv60|r@Y2GdS(BU=2XL|KyV3q9<p;a^T16y;34a3GU$rUh(Ezj&hCxNx04LRGUxH6QZ-9@A0a$)r5EBxx%!}TpgYrqEd}s!Pa@!XwC^b|FBAmr&Q@b{j0#H2lAab}Gyi>I3XQep*k!6XiEg`%Uy$46k0B00e0!TQPUHcj^YuS;OA!f}|K|Y%GrHATKeuXi4ZkVfWlx4%;$*D%($J=C*Eak8mpime-)f>gLdUVc$TLx{LvTgRIhEzSA`@0~;nLJ2B<2H|=tLMZi4(G>AvdGNoX<pKRRv*&(g4M;i3rg4w$^R_M=Q1i7Yb^{mg$S)iC-OI70raL2Oc9PyG?@2a>W=PQH*%L|1rr~>l6CI5aC~G4Yh5S4GW2MvxEL=)YsbrA7L8n4b>)T3w!pPzz4}tdcC8{-!kfvSH}?n6;vWS76Y<S<7%t&1amxhTQ$MKeTAd!)>?h<Vj=jX?j5d$}c1*Fjs5?QG9<!9ckZC5~>8$iIvj8rl8&5dm)C(%Ab)LH!^-EUP`AIqhN((3vA~HD0DsgQa{{eL5ngWEB=_<7QiExr4-iGaM{}J3iaCJm8v4GtFpidmA{W}m~3j!1btF|b0vYXnSyI%)ENyy6__KlEdGf9U$3Y4)+MU&BVHUnStz0OPtE`?dS!qmzF+}OkMveVx3E_4H7bYAE2O<nhx3C`lgTrqxr7!GIaly5dRkmu5Z9u@nqiD&_s`G;~nm)890s-TBp=(M*rpb>HVazw;z25(W2Yq=928RzsW?Z0D8y!K%ml*l(^y|j6{1qg7#83Oc1W<xM(fku%r5*##!$vrpdQ^{QCSIYFmjnq94hW!LGHesN4mroXuS1?9+y1;O&IuxZU2gd%eOhR9VXu_%>ak_*^I}jxL9C*#+EiQFtZW4T>Au8z_oQb!tc}C8#T*mUv@0cMn&_q__<dFbTb4e(<7|3UiU`{5wSIs<atBMp_=(%pW@N=?cK$hKP7dp#Mw46ag&_nxuQpE-!Jmg7ceC01%&qk3_;8njWPo@kjN|zpBkG2!%zWbqIYa(~U7)->#$S27v@m|1}N6YOpUnp{#NPY$H!RvjHAT7XBFBx*OYBs4*(ZBULW~!-lkb6bjK`a9Z#U>@z=$@aOQ_(o1Rq>`A=Fin&wP1!P{c{=->6$GvqLJ=#B^k)KDqG`P&r0GO_8-9Nk*vb^awXw|DFHe0#fe<>UXq$wzO9O(SY#+R2;gT{MZ(EBOHo?F=O+PZFXAF48T`4^lv&@@9BW}%Rj4!-!k~I|x*Q|BJW{5(*R|CKx!MUBm-%Z_lEr<yiH%5;il%%vB;4n<{a+idUHMfVJ34G?4HnIrqC-UWHPjOt-1d^EhA1nb54?~Ls&*7ExTc2l>ZVBU5hCRTj&9Kk7y!Kd=33<UUxTr)=ZAmBYKv6SdGAIYPz+*a+a}_T_U*BN)Mrc8>fS^jB1PilzJC4$j8TG(V9VYy6+9eGwcyouRUm<)E-X~-_5npR9P(gP`|=)S#2bkU`PLTTBD$W6)q3KWocLR~MDSvrywBUed*xmAsBmv>qfGMhxhby$Jso)^IA6cU=-0ksjp3-{67#xSW2`c%@#ZJZ@ct+&5Wiv0+7Okz1R>1hpeh`9Xkn5B5SeM^2P{5!2ImI!?{E_kX6o5KdPQt%<T{`IJMz*`yH@eR#TKERxbd-M!Y4~c6dnl5xzDw<`<%*yo<Uh-55*DxSoCQ5$99j98dzvfj(i+$hkV9{c+h>X_`qavsX4#yDOi^8QPPI0XZ^*Fc?QGO+x7vxiC=xAP4&V#NA13=&p)NZrh4W8Aj03L8@fT5g&<%ijxP$D4+k3ZZX(+tRRYX?oL5AM@>d8ok*_5w8@U}VK4PrJp>jARH4!=d@ex9M3w$HNGn;5-9oZNl!Hg-xL!EP3<~{c7hvv-NRyevKsK!S<-d;mqwtZ*xkqv#f<+rM`a8{bafi0~1w2xSFrX@oZ8|Wfzom}TAV?=+1H(7}2lN>oe-Lnh9#IUfW8cSxX6n6D&ThsFuAZu0WR3sN35@n@A0wk@%=We?x3oP;ZyCylkrkt({Z$^Er6am1-b?TJFMna@Lr~ejf5cluV$x<{t`RE07a{{Vu(G37nrY>W5Q<oaY9HY6Fx2t22OZ$SYe2_h4A#MFAc7<h{I_hor1}@hMlGvG`RVFPsex0!gkUenpv=q`gjyZ3-I&?JhCInEKma8J2c>&sAvj<nNLN5qkH5gw9Yb1RPi$?^bRDN|_Nz~FiS`?(^@{k*hm0)s<rxYogG$rgKddZLrduK$U<K#me1vs9#W5icgJ~^2CX;nxfDF<e!JD~)4yN@;6^OaQ86WW96JcX5%1pkt*kPEy946*1PUXO60n?#4wo&?9_Ei{aa%fOxAgvj^v(L8&5pSJ5i*E};k5hCs-kqSVI?7IQf2juAbcm(+<^_YK!)4_cesYUah+{kZ&UUBX=jC0nM#SA^5P-iUMbC2CLUBp1e-@>&&N%PvG;iNH7bkD{`Js(TPPO`D0TZhxY1VXr_AwSME3~&Eip({}hNCos#zUwSwz?PLkHoqTegi-}l6b#|$o_Q;@1rRXNVDnurfgz;v9N!8+x8;ZeW7wpWUToXgJU?JjP9>y>UAB8#C&2>yLgPg?{IlpJSnf$Osw&8+%E2NCRsA~+|9+{v%S#)L$^L5WA$X$Qe4|{om5#3T+lK(5nwdJTo2}6N;m~}fB7P0$4SG*jzSDEb@NLZTEr!k*<2+dUF!wW8UkhA`NPsw;6E5`S{)6a`sD8J*zHicHRze!0>nivKf+Eo}#ml8uYA)#k4Skr*l_w%#<94Zu6`v83B>`yPp)|1}X~9m;zrimsCYLiySxlZm++&JW*O~)_jXl>yFh;MQC(dRrv8gNqwuTdla2u)z`4}SaGjGus7WKGuDxrk#XCelUMXVMl02zhc50SVejO`cx@>(in#S6B*3^1vW`^5F`q$zqhB71tlT)?A+U}CLINkTW6r2&OFIl<*@1c?C3dDN&dLXeQ~#-xHi{ieteAc;=i{{Xi~9^j7p9eh`v(OQl-GZPCrhG6C{ussM2I)oAAX%Fw#c^nuaVjx4I>Pq>~)eu#*Vi&hgbqbuo!L`jatvq%G-ULKQj8+b*Cv7#Zo}};!q?E^q%~(nXEr)#C8Qr6Xg7&58p2d`O^MSm{)VA}YUYzt+C0+37J*{pUrBCnIQE&<zrEIkA%}y9oLn)-a7P5-n5k_=o^XwuZ5MRTvHyh>VuP5Fu&S_dgPtk%k0nxCuj3%tak~8pRD%Q94g10-5(GiE`M~U#ySTrx>jAC!GRp-57l&oa1`FQkPY<_Q3mriCm)V5-sF)(=GMRV0bSI7&t^@;QIf59kC82eeJj%xz}sU7gB8)7j444&*b0S}%Gp<a>;#^*80Pqk;;UM04LLh6S-`Gx$ly0`6YOk4(CjoHa+;sM7(t$WH{-QaN!r)R>MEfk_;m^y(`IM7NtF4Lo|WO{DKs$V(Jvs~@>ZS8+d!7npdR2Q~Tb5OvV;UOOGS_^Ug7T7koiYE7$17ML-xRL(Mvnq&Rqx~~wUgRmq0_Ara=~xwNF=7eniG`wOfNtB~V8-?EH@SjunJxvNlo5G;m;jd~>TpKJq;Lu*TqZDFBlgbu<(9u2y3ST?IWP|4xp&PWjrB2S;WQ%QgOAk0g`hK#-S;D(05EK#c2hvY^eGm(T4|wtr)Ca)^BQ_^TlUis10%H-?}f<9O#uE$5c5><+}8LeCR)jSUNWARyK-hM!adTB-C8NXGRt?i5g!pYMYg&{Nwh&l=&jf1-QSVlvD`k$om-NaUuqlUKYm7^ywY&>eQo|}`%I7)_cHo#decly!>YPdi`omBMFDW3pmdfsc6zE6uzr1Iz}GG9K-U3+pz$}%(OM3IKi%{IO+T2Z7Uk<>*Gu=2v2{S@=#Ke<_`}NCk3c7IaR(4D=u?rcWb^K68gNip$DzGZFi}sL5kbg6b9ZMxjj|O0473a+_mA7%*DUgcr@#|C_+aYwK+KI$Fy}aa(AZ``n5eL<oyMWtk?As+jbeo9H7tq*+SG@6&l;r4kFYwwXY$DzLHucy!@CFq=h4zP-$kZvv{ttL&FaF3NPieH0{0dN*T2OvjZOQq$zVWd!Pq9&%tnBH?9o=H^H6UykveUD1p!dyyTX!5sT0IziE!m~6~?TwaHW0}2*LFGD)|lBmpy51(Lpg+Ksz((DK~Z+@V_KiQj^y+sF{uBjaTBHZ@e7Daq_Wf`e~aWS`G?dy0;cxRg*h8-flvm(2GBswru4<G1B}|{vo`r+_4P&^iFDxIgI%O?7~tc5+%qaAeWu=G|1i>U~}=b3WWQcJkN#tMh|<PO-P?I7^b3e1s9DgU^M>6o#j0{CU2<T3%wzfqHl8j^JXpOg5>2$XCC2>(~=JA`FL%3t1L8dR@i9DZcw2&7yFIT^!Ly8m)xF2dW$H;*Xgwgaikl(ZXr-wQGhm=*DGj4hoj4ws1;TOaFmx5H`xcL27(YkAUcLdm*V)4wiz^&2M_afvULjbWYEzwZ7=Xn|6~FeZ4M}sKnWR191ta&sKTgTTg^UhDnFru5R^I3iWqiBcu*!2RBo=v!7Nk2We;SMSSmh-$en}=m~>Tltv?bHH<bc`^l4|4ykZc=)fGsSJzB}-On68#3I$!T%pc0ds4%&I!ZL4ok78p9#ym3qoFBRRw-Ydu8er%g(xA7XhHm*RR>)W<84l<sb+gC}Bx+C~(9Lob{ty0uR1>z2C^K9J?D`7%*O~^teMq-~mr#ao+MaNm0NeM?vW!(sqyL}*{Gc8}x`b&6{AIOS9uR;%EK2RXNlmiJTT3>tDAvw9J$aTounISqlEcG9_ZQ^3Q)coA2^D%-ILx63F(gIs+bP64!y?;4i?jcsyHb(uhaNe15IeARe7cIf;=AAgs8<Xgt*F70%|mU=MNBn8^UJc@al-O+EiS!e1dFk)8(+mN1m4=YLVz)h8YaI*+$!h9(67aiJng1yIh&-btpVq%Td$uI+5uLUB1fsY8>CBydm8X!Q@jmjhHs<<S-+nNc?>-+dL8Q+Td#ltE3mfI)=YPgmc>ao|BYb!tulbT7qsM;^dZ%9Es(4~wi+Ly-H{0|{Jvxj4Q)=3Z^9FxGPAW~D?s{xGJ=3cFcUQBtSixo1&w%zXpt|+VQmy|G`qLpMJx<B_r-sT=_f9GS{^gK3~#}M?gJes+>An<;;p~DY^%ask9nnsjq|4E9*jsVDf280yHH?%zs^({YsJMRbomcuTs}G}=cF$nn4`XTUR<bU!L4})?fJljwGKRq(<|)jepRjO5NVM|G%#-DMC)&Yw+iJi30Gkpt8MZ^yG~RDrT`j>JP{rcTVXk|D2k{?vBG{Fv5XoiWlBk=Qu5j@0RT{dt3Lq%0rUW5$Sz!wiDBVd+e4%?sXXS%BFNaB#9~tng?V9Ng%nncxTYO_$Y&nE-F2C1$`&p4{d=8S5>M^N`KnfHF(0U*Lm>+t&`dH!Cv!5sJ<P<@1YciJ-n}Kd#flS^Bs2H8MlWPVO4S%%hz1SQZx9V7G!c_6OP@vhGOn3RrzXB2dZ?mfs#!*x$T-`uaizpEMUQX=tDI34t%qvJfF<+!G~l48s$awnO+ki|oDMTmi}zI3aRf5;w<aDh&kAUTM;Zw6NTx)G4Y%!3@79P7fxrhX&|h$&elde0khwHiq2-1s0f!I>@B~<3fdndGpnwS`H~@tRP>3J_0|uagfdU#3;DEpYBy1>QCO`t!9q>W|E`R_)TWH~Mf($UAaDWNKfOGf^bFe^#04~^|f(HUP5P%0A!2u3h1sa?UKp3gwupi~pX`kiYAr+nSYKE(5(>@qA8r7&Xo&`vW9Iv8QT}JZYNw6v&77<|sPG>VS(k^_M;e)7LKFynMb6EF~iR%?r;g4M^4RP9_8j_$X%Rz}*>>wTMmG3?4SG$R-dvP-<<K?a96qZ_zI(g7R0|XM3<vh^_DTYg`T1LKe`j-%?Cfdp(MZ8wC;Z3G~=|-25(_Wd%Yl4H|0S%jz1{pq5mIv-oq-6^Ejxjqb(HkwZ$0rn&_}Jc0b5TjOD22>JN<&BXF*?%wMM5>6DEV(GZgnV=_+(aH$kG=#F_p4K#!Wjl(Gp!zL^7oMX-pTPS?XNVo&rCa6twF1oBUCw9#py`&3x!W8Cy=VT#plyh^swK_Dt0+kw#}quTBB0kd*vspLzMUGL=G|l|#SqfxKpx#CIi5Cqu)wJ<W{}B8!XTa%K}NMCn?auSmc6>f_kZ)P^K?Knj}2BqK-Z&n}lwMAlbY+0@jBzOiS^aiofCre0R^njC0^j5T<M^q}G6jd*6*)kms^;*%U{dDpG^@4af|;7)SIM2y5FJaP^EOL=(4Cb6c@bm}QerX{n4XFQtDYEcL^%$ibV)xMEr#@QTCzH%K}0M(QT)}zh1=yQ1(NgB2Cs>(7%rY;`K+BznDlN&K{sa$vp`g|v&&_GwIJPf}?RBi1;Gv%$9c!Y>m(gzzQV(A)+%*fBy5;CTS(ouHAmE@en3zO@9Fb)L>QOF)`l(^^c7h#trl0=N{UPZHbswqAbBaU0|+(8i@s9IMDSB@9J2`ko$(rZd`q%=X9GiG8q&?|{#ep%$qte!XdwCp4FApIxu2U&GeR3l=dm56T$J#)%iAs*VIbOoh0Y-QRQCDSTLK3mK6%UdS3<Plp;V@p}M2Rkzn79iDnGWB^{#dYk}EM~i7?-VtZ9`cEDJ<&_Waw%7HM)eG(Ohi&7Zje|L<T;Qm`ii<~gK!~LbBCL(V<%(5Z8-C@5fB&%O9Ih6k+aAcMEEeR(zj>cP#<SHUW7KX@%d>uj4}&fpHLim4|>3lYG<<r&eYvRtcM3m_vNK7sqpp`0^hg~?s>>q<Ij*qEXiS5Y)(6@o{;LY1n}<QLdnk}Y3n%F4(3hcczS7y<?~qfcb*;i`2Slu+0CYmZ<rR`jyB$9c2$ox&n{A(W^b$`Z1yR&go+E&BA*2s9;~4bV<kPjL|tBc=AqsOfITpbB0@JqfL_l!<Nf)O$56@$@E}@w0~tObu9Z2^6BeTYRe0Ugb&xhFx<lpd3jtQ5$=&`C_iZE*(e^eTolshMF#X)DhkGDMY?_0FC_WXSk1xm@=;Z=0l+#CmpVRjK^0)@QRnkqORUHH{;LZM&ZE+C+%0tXPK&vlN4`ZCioLd0?^(fAml?2al>^^$zT5OAMrnlj9qQHU--fX~#3-QuHp6wHU1H^!(?x&Fx$l$makm3J@g9~Yp4$LgQPXRy&cmqJGl&G0YaC?CWNJe&Wr3e65kUokgsq8-MfYb?0c9DMlr)W|D*f;!{MSQJzx#*WLrE!M@6;Vli4~l9xq_iE36y8e8!3DqA=0^iEONXYC1L$wQ5T=!+lsW>X3H-OAbgC@z)9Q~p^du?pKjZx=QI`UpBU_q$E}%7b!WP!&y5M39n62gXgIO!Q_DJ_Br#i{@*bW&0V$F<ma&pE1=-w@;VLnIb)i&YztR(${8TcQB!RKx*U=u#X0y;WQjxZ<Z`P-!h^e=7VAhXNAu$aixU%~YtSSd32BLza@@1#TnuqJqtNlQ2=E3kknqkuE|-IJi0Le3lD51K%?#O|;Bn*R+`DIp-AUheUNHkY7$Cc8UP@rUwNcqr4qXUiA<SSWW6Oge?jO?*Bifmz}fg>Qsk{im~%DTd%i$RU-}tI!-}h7^R-H1I&AVLmi<Q1@2yva(siaktaG5zeA;A?8F<S99+GZGF1_J@>0`3NqHhgB|g3La{XFGVDvIgdJA&WzPa`Y`r$F3Igh=D&LLO&420r@;8ZKXg9T+Xqr8v!9SvResO$LHlW^-t8Bgi3jwcbZUuJ-)b3SCx3Kpgm*`?hj^@SP%)Vma6DxJsEIO?d$aXtVocNE8=gOQmpi_&#xzUh5Odf-86t(wcG&$Gf7aczpSa<-=@XMrd*_7ARy1x;Bf$xKEIjMjim7lKt0&5Ga8|}ipnyux@ZvR)U&XEAlWg_cZT=Dz#sK}lJb?XljqKGDYaFe+L(NLvd!Tvo7jcFC^Z^{3GB~Un2sEYR?g6o(t+e;<0M76RayijM@PQU7YHyz5t<cRc+ZwG&9^SonyWUG2Lz~%prFg*UvN-g76xBe12%5H^UfJmJQK*R;G?#^g#0bKoA2(8oFCLePri*#trKwR2SX3w#4hO2leTXG(in0rxUU5~P*AriLxv<ydd&pH>B6@=zyrp=9@XZ!2Ba#V+L5G12ld}mB*^eNgWo7WGOy{L=Z@aRDL={jN#n!*UvN>g*fZI}BklTMm#LQe?7NK*UHNw$JNsV_!FazoGWPazpz$9LyqF<?WDzvm?td=yR4lO4u|rN-Zhnzarxwk$fLd)?Z#2g*7sfJ*@4&>C)js@dDxa1Cz3If{Fv&+rFowN-(L-?S?}fe6$#$8i2{n-rYHYLh@PILlU9YCA`)k!Q)WFyXkw=IUjK*_3EShYi)D(UQOSez`SEo&=6tQR3SQsWa5iv=V5K3h8FD$8g4NPwsDx%ENbSV9(EBN7qtMl}7;nR!-ri!#S%AK1%VUG$-OT7^P4nl-9LUO`hDZCeA*ZS#$u;GX@zRu|x3i4R#0=G}o&NWdJ=3V8+{)^NKWBZXCN;@5Va29|+z+WWWX%mq1|MXYL3W%uh(%$@7f$0_ZM)s+;8e69l<X3ZgaD=jeD4=uNKfa)N#4EV3%66)Kf@wG0|%7VLnq6EWsu5nmh0SYH+34^KE4MtrNZ^w&}W_@Uw}@_gz<i?}1rnGu_@(|}o2*VmUE?|zlzob(XKEU2D#ATzd1rpck#I=co3Q_iG%@R&$Wa4C0ipbr{B@fXXw?HkPJ-JgAN6TZ<ia=d_#mcRYzw%29`huu{ujN_rAmNVNsy95hg^faV5^D_6vrsUn7u$^uo`Rw52SLtqYq7Oa?g0VkZT$00XV)c$}0g(8)z+sHfD#ev3iPi57PV9e&x<(_F8^Jn;n(@^-1QJhSz4Zueuh7Ur(3H{JlzS`^-`2)+$KD!eo^|7oO2=sZFxVrrVB|Inv5p3m<R9JjNf7U$>g9B;4t3<Da57!5pISh1<T@@HWw2o%i6(N{LC<>&p-Pv<0B|IA=9nws8zqs5G!F_mS0E)IrkHIUR}G3F)B`4;*-OWhxqh2`TXCBeN(u{nKe2RgOaxjFDDtJ@LCufEFcmdFGG(96=?!^znQcI$lun)*Y=MxTEMPA}D9_Ou=>AQkEi1^SpZ0YX+?9iNkgr5BkM%i8PEG0w3?>&?#c7dlB2jLPB#AZ43y#_|Rf}$8$)p}GNJULtUY#b1Ugj9gV#3fO_h|y(%?PS3=Z_-xf1%7~Km{A*r;)ziULMoSn;&sd%%Qm?b5ed;QXI9eS(my5@a!Vx1RJ7C96uZUn@Qga%<b3Z6U5~g>i5qMklQ7q2dg-W{ey@3ZtK-rS(vQD0`)xwVAhM5MS*EZX&cpnYOg^+A{DJ2V?l&y0oqbY^zTW|4#*PUb$ga_KyRl`!a7_1hdQmQiUG@et4bvCpGw(BE>tD-_fZw7oQLc(3(Gz@ucGGJlpeWOhkmn7I2kleGR&tHc+h1nZ^S+76mKKSjW_C#1F(fSu1*q{RgzgC1^aIT?|8AcbRrT@ZWcdFbzxXDQ@EoF3+QIrsv@Y%wKw;#DknOm-NCe~R>3PE!V04j17Qnbdg4@<9qG{YNDc4y5E7GEdkDAft{(SlpU~kuT|{ECE5y6b<`&WFLb(pNO44)nhLTaJG=CgxMcv<_sh>HA4cln=h(%H>w|rEQ^%dT_xB$GEb(kOLm-<rlji3<*&kT<^qffwI)%Njz0OXORUHKA`Uph!nMpoNtl}<zwB$Zx!07-0Vh+<?EjqsI<)F<>q6lqKr*w`g<f!R}kAS;bP!}jh_zz~6mb?|q6l!wxa-2;w<b%NXHYft_X&F@T@KMH6c=6vXYnR2?erEQwQD&#v~wH-x-AXS_<yLyxbdd*fi#&-a$%>TE{Crp=KjdK&x(aTR1Mf@x+w55lq`|#|b<|wl>0#U9IqZQH*qQ_^eu|pz)NN5j&tWN+EeGl3g<m|Gr&710nrd_}={H241-!{nBp{aIjAw1#`t^Mg8@Qt|P*S8RKmCMe@)3jP=U2)U&?V8VxGP}OyJl{r!lCOtT#8vIS1H&c0*<;a0%#>>aNgCIb2j8v2!#)q<5V)%a!)=iv+gzSr9)Y+ICiMeN#06ZT^45%6d#8FV(Ofe*3yP}mn(j+;6?pzETff@S)29Rd+0jGJLnf^mwsFB0Tv_{UoLMsREW}!8Q?giDM9(gMqrbDfBZ9UJg0egE4}n{bhA>ECURos+dJufp|4*Z_Sd3DI?tU{tjWadssqFK={IBh^2wS?*BTHT0Ws8-)+Vc*42D5>VcPtm7H5N?jN^CWU-3pKK(aVb%pu|LHeL!bIqb%aGR7B&<ZmEI=OzZnmTZ0>~@Wl|)yLRlSHQHtk8JPYnl)0%^nv{%r%>eF9qV=Kg4I+-8n;zHuA-xgV5Fp?GcG~JyO}X;|T_4>&@p<!RuJuZS7Redq`L=$LlorQ*7e$@idy9!cwKoW+r#qlkp`;;Wg=ecRkjoOeHou5yTabyLv0DxtZA)A6C-FeC79~mIp~`KEOT&tL#<aZzSRVFhk?XpJu-b^Rl`tI^e=ydmrK#nHR>D<yG`CR`f6v__c4q8~bQFA{3YIS#a{duqEyzzf=vIN2O07zP^17W$;p3IK7KeV2E)mI&Irgr${Zoj^B>`;CK|AkMCW$&L*J&6Pm!A8NNkd6K^1L%IfOuWDOb}~sp_@n!GpnZJC0}Iey+^Y_>@2jYg5Vk#A|kWy+7deHZXoVCoX%bCBpf(y+wLKckRHv#R#ZChfyGyAR{0K+8Lj<0`u^MPpJMeE-+gKq0eSJ}MjQTD0S~IvM)p*hbH{X$`Dcft_T)?@XxpgNTh9-EBx>)!89tfCCbgz6$Cdhry+HZo#hP&{^+sXNPSz)&Vi;6pS<UQ+I*cDx78uD(1Vg(A^P<WdVRE|YF1*45wRQEyPFWo+<d4^hg5y4MgOBo&j7NwUm#<rA4``ToJvP-E@*6~~J2;5fj0<J&XQrR@v|UKPeE&?inqo~DwV=?4k!;iO6J)M^Z3t<-*@(@T^owF@Dt-t(D6862a!*IQ_Nx!7Iu+yyZO?c%WXiS@_xn~~z3wQ0NvjC>1x-SAgiX|M7b=esLAUR-*5i@a2_O^7HmkV+ln7|&5&f?f0~3LwEN93fi2~&U6WLcb|D{e8s07)Hnu^tDZ>cnfjx3LGQj-CY-tSML-Wopi1v<qJg(JvAg2_-}^8uakR_&}8AecGpFths3bQg|=q22Z`pb=l}=Rwyas)>Z^(DebogjI+d2GhOS`a*IxFUX>CD38B&RZVV2Wz3Me@|%q<e5%_Be9rl*Mi9Gxx4j6o&|4`^enjCkwH_zv_;p`3)(LNC*+))jY~&w76<jVEFEj~?!=KMB2pq}jdV`P-3>+>k;w8DFXyv5q)6=Gv9YUbpPGQin;bAHQwV0hin8^f5G?0yL(r=ciuEbcVfRtfj2`f;7Jl6a!p(h0m+F3k5FRKkf>ho%$%mEss=3Cv&q&r)_8e0SDYY_~IcxPNm9lE4rxicZpS}oilMy5RQ?;lde!>qR0@X_y8r(B_*z+Z`$?i0-VcpA!9D*nHHGwBMbnuLj{{ZynTjzlzIi;!Aml{5xp8U(&3-!y=Ir}u8P05f9~4+RZe8Aw~*At-xq%8P*<OJZoqD~W&jBrHQ?$y9)j*KT$M&u1%<nf9&xfxI@MTs-aVJ<n;ZYn8yC$y5{g=mMiBR$~`wh|h#M0eWVkP7uV+&JGAOLEhGJG5)rf9#J{u*Fs_k)k9>Cy(Z&wv~;he&|&-QhQ;Wceuxw~LI##gn*oDtS&B1jACwLA1Ntf*rx>Azv*z`zq(&k)r~=%BnS$Os{_?qGLa7Ki5O&09$>QeEdfdJ_NL=9`<1(0L0^3>ff2=tp41*H)nenoJ6p9Ue^Bf#bsaV!<+@>W+j`b%te`^4cepGI3q(Agp8oG^nRmphl7>%v6=6q4^crESbWnbI^m|Y}m_lzW$@Pq7ZC|~zbQj--#+Qukg8Ig+!G;sk3emQ2AJ-9f)LM1&!EEMCwlqLi|aEUqkSOkC0@)R{Ob2?RKUDPghn?c`ZPr7X(lrH3>0E(gj5)`1NAUR+t0KmtJh?FgpVp9mf837dm9RV8wVZ-T^kww+5rB(Ts`cgtJwkl=5ic(=&X%+=bhy)zPHp9GMXg6{fBN;cOCDxE-3&LK~DMNLJr6?m(vHlNm(Ye(RbWB|j^XDvKs$0ZDY^AstQbH%3lY{d(l~+JM8F5Jb!i}fCZ4~XuViVLU7b_wCrQHje(L8XHh(P2Oxk+Y0))*?<1|$43BT?8^w?`mF#VK(Fh{=->PMvvXs+iPCw+$ijaQXXq*BuMS{0s*%xyocjDgwD|8P&F2Aqw=SQ0)tkwsrbTD$c0k=sF~HBz=2zV6kqwI|d2Uh{?qX5@Rr9BY8i$c1-2k&r6V14z$8IGhL^TpqQ8-KE}qZ976S@+?<oS+nr>2-yViYmi>dwATQ;KxnE;rN9B4pJlrrYo=>Ppf@C5QA&bKCXm}ecPE3#yPh45ZKSMT-h*CtYSmZE@iRfruFa&XsM`3^gC5F=oW~UUFEOm#z38V7W{0dpjCo|VY=8NG3GK7psIko3gNBmqxa^f*zayw)cl6Mpua88fT2VxETbc36p;xK{-B>5c?_9z%9by0-m5`-G@3}c!=f!nOp-_c=OXmzoLR#7BN4Vj(-QBKZ};Dd1ACT{1Kz0@BVQ(r~Mj4Jd@B2Yq)K-2-)qq8_X93{Fh>i7^YbG11t%d2BCZ6#dZ>5y}ZBlOWu%oyM#RDcZJH9RAqrQ7Dni_?$9jNu<M`ca8zzDzVc+GpuNa5P-NoX!Iq{R_c3FCxi?Tqt~oAudBKqF5SBh(6b!g!_m$+oHZu;=v0u939x&+#}IzRwXpdVfLW!dh-NXNKZPhG=yr$H3m049+I*lW-k;XIjJB%rhC<xN*Fm#gEG|#CG>w5LR)6Y_<|2%)r*jJ`th(QX&Hqyb-Z;bOio00teS`*HS3{@#w_+=<?s+NR1Ox=-*Fe#*wC?DoR|?wEW%6_%*>mwoIEYb$GnjkS|G+Z$igs;2&0mihJsO;#d@jXo1ny(L_|6dPU;Y?j`)Kbj3?^rn@C7V8oo923_~<U9NNKgg{*r6%}}X?013fXL`UHlS;a%qqv~D>3r7-}Q4rk=$0`#z!$)vpXY@!zV(NB&A?DuDAG3>M0rQA<II~ZL(w_=ZQ5sS(FI0q(V+zyA#+I;!3}ugmsxg(?(G!MNq!FL8*6zS97NaPN*}(-1U%H8>9uZl~_R`ACq!(#Suwp?>k$G$wCOo!`CZRI}5`>(hZLI$KM1)Ki0&%8iztI!H>>j>Y?xvnc^2c0)Vvf%A!&q3@<9cKq4K2ayr*(}$ih^$XRPeN)?ZH);GX76D=4}47E)Ojx@QfsBL1=-mVqBtUvreVcUS<q=?=S88_)YQ-M%YD4k5^bILNM|n4j<A9-Z%A|l?jdz<fik3@62s6A0`swVIXIpPCXrDNvIZ_Y22hCMAkpTc%EV5X~cVJZfrR#b2@|w%Q{ZHnQKck`znon{$09v28Wxd6K0F8-2sz@2_Q%eBn4qn9H^3(qz7~G5dv8di^D<`l5iBnF&smzB8D&`5{QV1P)Q#6;(=70*%~vob^!!PTXc~ecZxd*liJz@_Hw-1X?RG%Zvz~nX_R57G@nv!qaF)AgoyiDu?8S+Cd7_fjcP1okPa?>&<sKzz){N9=U9_SQ)D`=^#JJr4RQLRxsFU7Es=PISk~$VWEVV&ejj+L)JJS*5PkI;yc!ZPVr{nfEz(Fb3|@3UN-~lM@bHRKhv=oOVpMoy5}*L3p;PGuoX8x$Y-Cbcrq`(g5Jb06^2m2h^l(JpF+*d_)K9<)O(2h`83)KQC+>bYYS+jX#sv6~0$K_7$ZL-Zd2vF}%s?rSbA&qL?aey;Z}v5dgEsnv930kwQr0kjj9<RosEo4*sfv1Wq9xzYOnl+k$7Iz6{K>$V!Xc?P+P#1@WlcWcqerVLJ?X8yH_q0&bnv3z&*Y^pgNPng3ZU%I_MJOs?8-0*Mae%Ol4@Rj#MtFm0GUy-^nye#+)qnWgNbNYLvBtT;+v{}yP9$vl0wp>_RKFaO{F&4sdD0=c?mf|I6BM94xU`+e7nka#bu~t<|ovDYBe8<Trpj3)S@~S%g9F0-&^5{HB4-N{n35N3Pv_{Q-^+R=^7%WhiiT<R!|eUqp)Xq6iymLjpy$mUd)mEv})w=H_3XRB9b&bJO3=v3ND<jST0nO{CJ+wpc_sz5ZQP&S*VL%K;-gRU#fUu6atB=2AoUn?O;Tb;K|JDnfy>etaR+@S^d~Z9i@#z6Isvn>vF7(#4pX@RJk1&5MUwJLojswfRdmYcFZfR<>|Vvx)c+h6M~84Rc*N%iN`&QowF+bi5Z|vk-|^2PtwAKGfn3p9eR$@#xCexo9jwnTBDoudTaG-5?(?<i~lzU2qdV<m_&U$PeCk3SE=|+dW3xh26Iz`pOXC+z%Z-<{6gS6m=J%x+4Kp+Q_c?@_@HbyG7IMQftck6FVuP#s5oU=6FHuJYb(tS^yd}ahIo6@D4;s1e@1w!rusg0bw~C*bqU2Jpaj`V3s8|4E%+>}c226+ZQ2`n;n}hP1GL?_a=1c5;wSSA1=9n3wm|_IWFlRm;Hu&n;6R$m0%1SP9=2ydnYABz%))nuLyUq~(U7FgRFH~}iL1(BqpU4E$P4&*TX>}$TW0LPq8a5hcHB*H!5RJ;dv=N&veQRD*i)HXNtgCA1-mhBKbIswBq6RmW?SMEP3cog3JxUv>GnWARCI4#-U{&&yti2-J)K(_?k!_=gZziUufU`qu&p^n18JJqHrFfQ-mi-HWYn^xs_g1o-a31ePl^T1kwuFaXgYVJXgQ170Q8apLxd5`h{c1*TTLg$RqVs*y2{DCm|bA4GO#Kh13JmTlSv;1oQ|j|)NaTnVEt-9t|bK<b^O&rLr#Qfqbxe4(d_hV947^NPN7*SL&fbid_nRrB$oXa(Asv`{*MjUz<7dDvJ--|C;vY^12IqAVzwWvGQX`#WHn;fhb@@rFK6E53t{ZI1C}G25RZ1kO3JoM+z0gCL-na4<Dc*2SeP%^M`VS#wAnm#V_ErzsbO`DT>lGUg4}swJwldELO0<10V9HfYFL7PF$0pbhI!$E__qdudO4UpC&#g<d-0kT2K$#TfqDd&ey<)xy_F`ACe2WW(G{gR?jDWdQ8e-UPJ;^}g=rWC^N$aU(Y(P3O|ovwnu#`Aj=LW_xjsqj;k~uH9j)3iwjV{jhzJU|x)4^5+UZZAIFI>(r3l|fOMKUA%><`jIR4O^9@5X$7dUM#=_2?*Ej$j&PI!mDF14Uh6DQ?+n2b`|xrqU-c_5Kx6VaPR58guFaWmhLNC-f)s)S|qKrMlVA<#TrKUzC$i%-6<4GUMADWLMzCI*^Itv@JF+Fe+>HF#cCf>irS6I}mQS<*Vc?wRK=SM2v={{s@UDhoqf^ZxCHjvFD!`0c$>X-~bP2|>B0L8_p*KaSCyyHuWtwv71a&AK{s`|Kqb(g>?y+bfaOB!}%4oq%SF1dsJKTJsK!fxw~@DR1-8&*IG|c*UQznxb;pWK-18K;QNNa+ku&n&KT+xF`tfyzwOs=KPt6RX)T+@;x%xTW{No=zGu*xq1pp@P>;4F#>u;Hr1b{s4`C+V}PWLRMj@9NAdG7)fJuvkgJd(ja3r#dc_(VHOo`IfxL?o;$X3`*bZ?z$bM}fW%(Fk$bv0Vzfgo)L3-Ud<ta$SD%3!L0)PCG3u#*4t_*dZa%tgeu_a!NyDW)!XAfr=AR7>^iUnpr^~2vMH;x#+6-;3S68&i<WuC5BGSv)MoH=>i%NOBUFe3e-gqkkkH-iO8E4;A@p<Z{ZhqlAqW9d2|;<sWqkeT&o2H!IxMe5#w4HB(W){m}k!H4{QF5p}%eX$onk<I)87#t$4=*VmlLx2fMdU<;G^>cde0<Mjdf8ux{4GiXaib$IHqQCM0`vlR5U4p9nB>~85GTYtyD8>S)8b<J|xpVwCBf9!E;0f0Q2m$xK22Tn$=8X8FnME95OPQ};8bGC5tk^wdYgeVlV?iW1g)}I`2s&Plgps)}HKwT%bCtq+K1}uRiI8tg@c;hq%}Ku*>G4<(;3V0eh%^n`x5K;TXf;~9hx?#l!rG|4`=drwjvK?>W6@U+TQP2jOA6q;e%nY9#968QWQUrZUv$XYvoK4dg(iFHkU335k?gq|X?4n*g-(|t$)h~{=`X9}y@sf)`S19gX|&>ExLeKCV*1A`PIlD{Ovbz-R36gz0ZM1CL2zLHXsE#7Y$0loGuhLFU0_&^k6OKgs!ZM3!=4qRe@d*!Jx?7Qj))}xm_;Ht7?ll`*GcB7B|SMfXlQT34_JBT0_S4*e>hc6ju>yQOo&%ZlLoIYSwBEZghe@@GjeaVr?vH{Pt+;)FQ_Q6taAzw*Df%{=zQY{NpltQ^ST-@!io*5+hO?^xum;BMDK%n{^!iG<0nJ-(yF1+e6KdyiY=f|o$F)%2(2A%8GtQV{eM3$9JQn9fRrm<ZS`y}h*d2sj@%KF*f1dnPp>Wfe39O2UvmLl2&%HRU$9s3_xw|>iEegT0_viFYRb~8?)`pgZGOU=7TW)60<TIeZ>95^^vlZUU9c>IKT~@G=2+ZJCr&!7ML1?TO$ZhCe+5Ck$}BX;F!*%OISEJ`Tp%D{NFB~wvIv6rd|1mu&6LR@zNDNu|KBOHT{UJiU$|IYh_xeTq{JosZgWM3?`})sRZ=}^CUljsX0kFgJU})nJD~aPai4zz#a*1SC8`FKj;47jkiglEU=N#KQ{jo$^+Lts+t8i%BE;A8Q;!`h2BEZt+`Z_r*8xfe*=*|=E-qqANLS-rXjt1YQdWp4YD-6_9#rU$J~#drKzGF%=Ito24FBX|4;|hDH;QHVx5Y@QB+nTnaNfgN(y2SM%S))&=Tq9^rZ>ebaw|*cNw@et4(HtTAw;a7!vhWnM9P0I7r^Q}o}|0(&sS!FdCwn0r_K9o^;q#vR-b5Sv6g;ct2&wiUzj&=f`PGobP4xPJV8`sPgf9dWuBLAB_j(DRxYI0aHtwYd!wE!t~^{UEmZ_&w(B{Y7P^F!*Hj23HkJaI1mFat<PU+O3e5s2TCHs>o)!Pd;=Bw%ZyGD2U~PW~h(D|vQFYxo1t<$tBkIHDwv+Nom=WOZ6x2dY9Z39d>g%Z?q6}*$H->23N7T7Caj`=zh({Iois%-7%0*M3P7Xxim8MaoXrZ;>@CFoV1*ldIbs;B0oueJ`>tmqVR|jijFBRWgN?idFHg&6l^G~8|T}>)4WS8EJBx6(W(E{Q}Drh?3*Pz3N!A|ZfiL>a*{l5(JO5D;Qe#ML9L-y-fz9Lt=kG=NpTcA^{%q>&ZH4Sbj^CT{`ewCK>U2quua|uen1i`m74zwo$_CE+75m<280y-S+ecU5?*AH9(DJ;2txGnuzG+;rZVTA;I6#}+0UC~oOu!I5~`MQD3&GT7!Xt^mIR8Ovx*o7oMeyd|ZFzJOIl4sR|iy5<o7;HxvgiY)ew}?<IJJFYgKsLP9&Jt&a7lVG@YI>6IZbH+?GwthB#r)@?%}z3+$xh@Bq|g4s4RXM^bm-x~h;$}ZzWv@unhKINxw^L5HQ+`Z@TT4$B7_16QS`k=NR8f@wLzayY-_JmNw<hZAgNLEpU*k3$rc-UtuB;<AEZ3nz%7s`3*>=GMnv+`K5r+=ypXZ}G%9<nzKZ-aoW7=wuzBwgc2c~Ds9>lX^;^wgZA<?U>KU4DV0%QR727NecNzPhes=4IW`x0{ObJ;kl5l#ITL1?kHOSS;$|pj28baD##YSwQ(N}t&n;9nlPh%(huiBj5!uNWtNvwIHf0mJ9QP0Xu1i5!MdDfG>C#Mvz^UW>v7Q8AzAH_2L3<F3*VnM8}mJ_!bZh7WobrEQ;E}g6eM^X=lnua`=oESu%JCL)nh*PAaUPeAlbkm|}<*bz#0Aj~i9(&<P-5$sX;$?EB;sJ%y!CAPW>mVEk8dx552}AQkO;+Qy=I5XgRS|`bGN?N*D#9%BTN+`a7ccK`8c0<64U}^zuIDpq)laT_OfqVq&8WtrK&<JZ#hCnJ#n=Lr#X_EfOCBVeIaQh<a^Y4qczMkyc=6|s2f{(~=w}x_B8uk0OVBjfA*D-uJij=smOg3se?F)1@9;836xz1t@sr(md2_=(9GdT&NV@QAYA;9tTaX?rNH6OEfzc5(N*z8|+1oIbVGl}Sp*bSAPpbJ@jxrGv1^Prre$j=bB@YyapO)Ytj>}-{rl;w@p$8Y0<Ub)^kpg#i9Z@v<f0R>1PtYh54!Y`xxIBo`hc%a*?agi>XoR#wD^2E}n?DA`P%%r38Arl9UKYSFA)YhShl#~MF(<v~6T9W%^G4%toXn!8h(r$-J99B~<I?Pq#>0P(|3(}tTFZ3(pCI8}>B3FbUa(ymoixkeAbh<*&+z4<x$0+trU2{Xe;rt0s{J|P1~8L5p&iiSUaCk!UMgvFb`kEy#dcF+u%7T##k_1DwvrS|3bWM}p6P*1Y2oE)&w9*o4?V!8;2WX)&X@F_OQ}Vcnf39DCg=F4$$ssvmDF#UX`khLB?i#>Y2mTtOwSu<DT2nnLjm~*lo<|-v?S_)uT|>*cf@Ni<nXMYM2`joX1d{<YPIL##+>x{JoB^U2-U-~yS5e>sQ^J4oUOImU_+i558#T5qD0^7kZH>VRd@ihLpQx)fGPR!=B#DI0oo;^k%^dCXk|e@^9OzJq7Im<#bfK2#w!j|llH~+mZV+*%7SPWD!`IaI-_a`5By4qv*D1G%v4o1bLE1{4Nj3{H`${})HK{n1VIoigK!ry0Zjo(0jE-~UIp!nq|8gKC9Codt#c*hQ-u|cbznq=(3(`tln?VHJ=@e83r8cNL^KdS8Wuc_-U1pC4-a&Ue*=wELy7#K=3;BM?QC32U?3MDARruQXdFw>actsxBMcN)??2zq2^B1q#0f`-3x^E}6}ve6JFJUy=ndAuXqGZ8Ns8&lWGUZ%YO~>>WVkS2UaYJ6()*UK<IGL&cF$d&y}7oR;_kh2;@@-bx#F*03lo_UdDrV=?{%BY@3`vRi<E7|U)$}>-^_{2*=rYOFJ$J`kGz<@lHJ+YK6f*6^7~@{w_@^gT$$?Ext>XB{-vmj*Sfv;z3#hw@3#-pJ`dL&cb~#F%F@;RK2PVyT<o6r{kT@MefxM_J8v)gGUngzuPXZ~rZQ@NvG-c;!~YZr9EEIBCQ3>M*~ZdLR(F<Ckrx{g!un#r<JH~yz5Eu>yB#`6I;3<9Ro?s62v!#7-oMSy&dapj?MfTNm!N&LBw9${F8bYi=I834pPxKBd-@?RY;3l^X1l$#ORbq!?Znp7Ba8!?OeT}z)xikawOokCx-pLtQBaYPCQ*>G0mGWX$qbGK0|Y42*o3->;99Nz_<fyUUElv+R3N#6G2!Fv2dW49e_SYyY$O_W7xsGRQbsnv=k1$$iWY0VxEyL8Uab2y(?vUKqecqDBPomk85k02FA>wieeI0DeH+f|iKWE&Dw>l|yC{l!lfotvresq^h%3^WpkR`;$y}llnY5xPV?kkN6^gx7tC{?f@$np;6?J!=9^z_d>jeb>rIj<iW!-7YRL^5BZ>+-*BX!uO1A}3k^znRPC51rgV?RA0?h*xlXuPNk^V}09U|5`=d8mK692r#|_QF$LckkZF{i_%6@8X0@JW0e<Zda?@b+w(4;JT_VO$rt$6z255yFXt2787#+WJ7UCwYlz?xHp>(hq9Cu=s+D6(n+ZBqCzNGITVF(=*`8~O>Vu{`LT&8@e~{h&O>OCI8i-Lv-VW$<#w6vy{Rc#4m+0)$wY@lovR}0+_0EHnE)9nZALwEGijN4Sdz!Hndu)YkD+I_rZNu?<3J#mgd97CFpeobi8rN$n0c9uo&3qM)y%0}$8ynqbey10<h@Q9=#LYV`F2yA@htb1lpguIt=XCv79*QXQKaEZUF(RuBsSU>+ivpRx%#hj6Z1}0xFU`>zjb|=+f`ZGt<E%K5Vl@fQ9T=kNQ1)#VN-!XK?MQ{88#Xqpg`H^DG)_k=~V)5QM{`t-Evz56S**Y3ZShehLp0Xb3*(?%@&CHxlXkt7bsOEm5Cyf15q0+S7Q;$hm<PAr%lF&|MDP3cq$-B;J^R`5mAN!9ITe!E;?WaG&GWi461XT&P1mpAxdp{>4?%rT{0etjt&nGODQF`&4>C>8kRIJ(T0-?=8;B>)l*@SAz{Hq1&3WMLB!!Jp@6`^R$Q#h-9+~dNK52`;XE8thDej_q$e;@DG_j?BI6mEIEB%Ogld#zb|)N>Wkd<nQc>|L%7OGWv-;uE#0zN5=$nd9$HS4)f$5hHO^oP9;=*xJfb4`Y=|mw?ahze=piz_{iWVq|x@1g9(Xuc8r-iGYL=qE!cbnPP+b^#(&b04yZB<<5_D<bL{O4TB>oM2qa_szE?8>cue!0)zy?tnjPGd1=TCe71THo~jy;N?_BC_IAK+%8!qFrZmroOJkrKBRCV$DQ;H{U!dggy8A@&b=Hs00@Kz7zlhVgMKz4$9*}c{mMY5KQCX2h_ob)eOzVM{-IeI)qXb$&d)53L#(s1V{u3BLG(Bu&4quB9Gg6U2lL~Kf>#C7=r-oFHox}<iBYnO}*|vHGL^7How^}hXBVbD9ti&Q|8WDtlaciqX&`qME!pr%(Dn8bq~A!a%nB)(lc?Z4vQJ|jj&?(<pp?kRJ>JfSN!HmoTEfqcR110(#Zc$nq>(}K#~Z~$=0g^BH2U_A=O>WV)}A_@jMBIjYB7&pck%A1sNl`){58x=xKN{Rlwtd132v+g-_bysuTPfs00^+(FOXh7|iA&UPy5LNOPG9JXipvxNFazuIaZE!C6+#iZm*Irg&KxPtLD`Cuh*D*bnIw&?l)2K2`;8bt$?Tl&50A7I5MkhlY*5(6QXrX3gD81oE2N?vxohxGRGv;%GF_rI&04*)o_?QE6?-Dc(ib&u9Q93^?hl5JllC79>BJbIv*M%wH$L53RMs<QbgoENHmUa$AU<-ylia>xxt(K0a?`GppjpUNntHmcuMqqY9U$+pMX}S`u+hkMvr9K?iMW0CJr`r@^w@{_Nq}zqO;Z_K?k}t%<JoP@<(Jq}l^~5Q7RryomzIjNP{2WaU)6wzj?oA_yL|a^zGfAW;OwqfB^Fk;Vb`Fi%PZMqv|l5aa6;AAaUcJB&TiYx6+lnV%!&GLvdiIuNT3LiT(81hs)WzG(xa&~i0r;pJj1(9Z8CL8qt8ELL3Am@^YL1M82PplWTr8Ve61JNln9`a%4xFZrUH)h<P&#AUR&fUtC(8qpbM{{`{W_2zN$NjgvIX)WoL6@_AY(}R!szje1nRmC_Gs8D_%blQM;1ej8ixB=IrLW!h*!NQfLeWcknk@*HRh^Ju`o6eF<Xft->2bFwZNhY0R5%TNFumLRCn4u60AO-1PBOrkuz-zWb1YBUaY$Wh6Gmu`msAlSx0#5!@uR5*p&5Z&ir(!3xPo<&ce{-Ntx4Qh4blB8(@R8PaSQQV|><Bl14_6piW|IZKF3W3OI2BYe*j0BNDw29ph9+<4e3s8R6C|IgE@Z|1zEoI)#$*h9#=1bfkY#n@%nKwk78cv;Fd7<>q*$Z1g3WL(4byo=uTu4Rsr@%`<IZ_Zq%16NcUGZxh6bH2RcLkvR8wqc4*8`sUO?bVIAe-E&Qs2{Xyq>N*z9o*I5cLmrilGf)KRMFdi%`^{;@wc18V`7Ncpf}7f!c$=_{Rrw8LgnK@+0N<T@s$EBqHIVN^k1e<@!8W}c<cTwY}9E{nFibkx=k_hBbFc~B(x$Tqx2h`kd{SOAPyvjStV13|_G$ZTGQUkHaU`Bd57jq!f0V<~Iwd$NYex1&Vp|B712>aI>+ebdvWCA?ipzeqoJqK6I&HyC5AC->tq1z*LmaLmu)qP1;6Yw{=Mz+=$UE6<d7QVk=Qq8W7*iVRdF#hq|`*w`YJK8_IxVGstWlroo}HoBJU&2x_fQ+ysJ)ygl=>P(!!m;lM*eRE_KMM27`V8)|IY+!V;jJIpHkC#tGs~<&ljv-J1$%Tjts3AN%+0q^ARWz{XzR&$!hz4Iv-{@@=d*Z=I2A#KKEnx_70nA05z>F8+eS_;YB;saXb+4+Z5rc!pq1c>nnc=`pzPejz-k?BV8G{5V4|9ziNAT=bnl)c%17IJ!ql@7oKdW&yQ<dIQW?~-X9C#nOL=LVQ1I={35U_4?z7P1XvYyHnN$R5Ca4#&PvUgI@F<mSTNRBJWy6SUdKIUs<hh2i_<DVo~(`ys!`6meZNU!~N)6BgPo8dtw#<7H@ePfyX=C(5!kZb@=@@0ojLYwP+GvFa(b>SM~7rr4Pa$BsL1_w6g*=$Mh9-Upj#OD~j{&{$1^>I5s4c>a92gpXXL$^a8S3Xea(ZZ{u1#crO?lU7C0d&C!O%f`03p;3c7P7OqWG6+0$*>-Ua<n|{YG#JZP^BscPjrvt0teD*jp)=}nr6{<a5*m+7q10lI7`Nh^Jm3)_i}B$qzQ3#C`u+kfwx^}7gd(z6wbg==YQ>OEjE`@hL+~ZL(B)=DBQU~d7mT=e`6~&MTD@%qUcKz6`?`OVXR~GjIN4o431K_9-HR25-ZEEP)|;WtC<QM<%8=Zwa}XnBXJw?26T*_2L>9vz+*BJIN2?tYFdvYF~?pwBHQXMP^W%TS2#si!DE^=u(%M;(Q3v(06)8M7k4uoc0nK^!yZ91ug`I7eNDiazbIjcp9GCFPE10AhAe#CZVl-`HBbQ?gtAPxDWa4C{%i6Nrwni;>D)MBZM!@A&bRBEV**RqSIYyLU`m}xb4ZOri>sTz;j0FOL!+xi9eH))sY-=8G+;Pl6C53m1}+a8>s2Bf2w_Y~@I~7Jej*v6xE>~#WUuW5+~&14H*Gff)vWaN>MgZyt4NkRMK1o>#c!4X@zi^~RYCe?aty@oF8^&0r!xiFq+d<!ipsqZx(UHIl5J{7^gY}-=4l9NR*kbD#7P{!{VFzPK9gR@SB&%!9^)yQV<UUFTAB4GAL9gE%#U$HT!*;>-2Z8L0m-ISdJp9MH^@#HerZZn8iCidSrzGViWaPZ2wpSvuJi4~O>Gitl)Ws}=%3cW=KC{X%Xp3-7LQ<t1^Aq%7+(uC3C4}O<;CWTigJiBgyL;!T;LcHtAwnAmHR=bN4v(7hKTZ<E*9da1j;*w7xbkYJ+XKFQ$w&x?`YH^B^FE@%_*@KJ7Ubyvjuh1hwh8ixp4)RODG$rxEirtDlhkRnHbn)LklwY8QxrXivRl9lQLQ`!-0=sy8w981{s_*=%(!MV2;#+S?2T71w%qjONvC7Hg32O9qjB=Fco1SR(JWgis{Kn%?XSvHMyp6Eh#JC+!o$CcpaBzl0w3=Rh=stQMBus@)8O2%dhMx&+PKW)2mh9jc&zyES47rMe$7SI(S^Z%}{8Co$bz*w!T%jccTKnzSQKWCst*QX*p!VI|H`=sBO%?B%Ez952%*Ad-AICqAxVw8ZVY*@HT||D}4ZQz2aznw&Ysao1^=e^>Q)^*%zc|&kS2&mb|x>P33Ad#j$^Cc;Gv!QQK3JTu&J_p0Hz?qvs7FE^Z1zwg_X^-3F-b7lP?cIRkenYpl3x9BoCJ<i=k6Ys$==A?BRc2ME5UQQkN<?n8*5ZfaM2qS^&=mxf0EzQzIe|8*Sb;+Nl7xd5<@eV;K%#Yyls$iZx&#Y~W`&mw8o{3RrSOv-#*K>{A`U)|4(;JBnBQVpt#MTDtHIpD*VQM*QzvjaJnj7jqjW>{pXpG)TyVL{zE`e3bFi?Vs4#aOU&IbxybTizej!n|0)I>Yh?#hPPN2@V=98q(2R_Kv<rFC$0wDVW%IkOu!#eM$FJgXvzRx_!u*8=KxuVTv)fg;?|XOo6FaypFGX6z?D?#vyu7J(QHE1`w=(eqQ(3l^7K4mQ19Vz_P63m+EA&6jx$#4zv^f0Ourgtj7%M4oR|zp$sSay0)OV7=ZAiom+u+ff&@$X!v-dyEM4?n6y4zs5{jAylC=GM>8Xl;SK{*==^4u%*F<KLJj*`jTJSi0t9Yiz@G^7)?8;;t_!&$Ilv)zl|d7H)P_svp+FWJhH;1Sl~n*%+(`OExBd3>W~{1n&Bh?=KN-ARk{D#z9EAkeCQ7d8m21=|+k)V@n&o@JMpbeVAL*w|@qqwcSyIn3c>uTlInze%xR^uo)>s6r=sK_zuw^$kb0p0-cg69wTSD)8O1b%ydVKO)NgK4B{Px}@n~Hg~-?{>AR_BJXZu$gl=op<JS}@{=^D~UZ)JV1!CTlDK?pn=o#icnSu;7Tm)QAukE)?B4+bIa%Db5D9EMy((KOi_yVqOB1?WNd0p$-GE8?M)XKC0)e^A=}?y2uuacGc$tYxZ{lv7FYfTVDffWU&nPM{5eh6#^A#d0JN*$_b)SF85VYN^dNag1EJaVFD(h+o~oph`@UP5C^BlRq!}o(gfSqB|D`{&#0gOA6NUd$A#iPHK)NBEBGddinmTm#PTrWq?ImCjeYc@oUm0^2KzTtb63Ldj>aq<kjqdm9^`F_Se$rq+*RfOXq~YXC-fB4mJpL|@>!){&rw|DS?jCMj(LzE#|Ue<Ehl8!+LEc3WyshpT6W|e!RG4&2fnT<mrz_M@&8Ut*TmZ8+LDqW<M|ruGCp1c2~fC{YNj4k(J$M084JFJRT+0-N#i7_*1M=`@=)Opk)ZoThXP^+GxixwM4GS~sKC^=O@aF0uPgCx4&EP7DS!&BK(HhuxMm%TGGW+gzo28oJM_p}b{a~iUmgb2X|Tf{DLthKGEr<%a{SbBB(No5te`3J5ncu$6UU1B3pcRD<x>n*wM78SK56^qAuzYb51-n$THv;Z{X=ixpq+(b>#pcuFL-2~bqaC?4Szz<R?b9fBy$w8)0f7aiaW}73<wSl!(7wmbeLqE9i<)w7~wg9Raff0-CK<O7Qix-$=Z1G-h6UgL*Q-ku0phLS>|6kqh9Y?LzegEz56nm@;%evdYLB=E;^y2oRBW$g7^@yg-^u`vV@1sG+te;H6_bMqBAI6_O1@0g1a;p5=bQLK04i6wJfMPB~?FERrepBgj8h8R-GCs$3b3VP(VNm&qw{s3LTt4M6iB-Ys@o-@6F4Q6(C8MjHQGo^*m@K(q(dFj^gW&(!Z`}TR_7E0pl)TayZ0<TD)PU$`JYNW>64qp;V*r6B3{s;&dtmdLAHf&-|FC0>BwqX5ne~h`^s<rpLxxPs3-G6(`6U{GeQq*eHHKegjIhY>W_k;=<A(EtIFh>ov=%Mrh~678Wp#-y%}R!9~YGbHzgao2mnRVf55EPOK^vm`mc%3=cyLQXjc%9iu@`cg=0|`F<db;BX;AbzLn4ppw+EvNZ_R71RdOCfA~gn1CgIvZfJ2Zfdj%e!VgaU5kt*|2U(xNcMnh9u+;t#?{I5ia4+|*YcU|@-naJPawCq|Dha&^5CcTI+-gq%kK{@r!a_BiOHFA^kfefIv*1g$7t{3(XRcLSA04`{Td@h`OdjYnPoDGg~mvm#eeDq?K)Vxfen-qJbZ1_6w;f_J&TjSBQ2XhF=6U$1&IVcPHjP6IyJ4eq7sy{F<F9;<cF*Wu{;nAIYMP48@DsjFX%@R5knmH$E{>`jHXTpE?xr6AUF_(fUD%&)uz#H<YcT@cB`fThRTS`bc#wCXUb!@#M7fa>2|wzA!>3jtoaY{M>1J$I;T-KU%+|P91D=14L<?n|Lnlj7IpaETMTYRd$01SK`Oj+Y&24(+KERIm4A|Pw&DMe8Z&!olt_LWA&ss%Dd}}hh<N|Az?aMvji2O8P5^Tjk|8C52a@s7<BBVJCH=dP32lL}2G0v%I&-ylQp9N*r@DV1Ou(YfeXW7RF4{e<%+#6yOTBo1=XE9*%Frbz7t-UK56wxY7?tCY&F9k0_7cr*el%8|`-%;F3CB4C)ce6Yf}e!Q7Sr)?pGbmcegH@Zf}TXZNrr@M-zbTA(t*ZZ>`HEfx{;Gq<gc8>xQA1j9f2r%MT1o|6Cmmv`TTh@)Q=(f&Z$ONi19-%SRj@M7pcx_&JSWoIYIR%u+i*2iC0;^g5cP)q?4*9++Wy==3l5Sd?_o9(fLT&S1UY|*Nc5vJM>>ibH{oqYegqWu9~TQ=cJ+DRjhV9Ms(!6D1SJkL_B+I-QDEYF%ryIT4$<7vp`)sW%_mKlr*Op9Vzvs1R{@^1zHMcjEKG}+=9~&T$7qk)cmaQLP5lnTV?9Gu@@#FZk4;9bn&xPKrARWeh~P4mG-fs$?gDl^Vo{(<z88oz)ysSqGf<1F+$ZZTyC8tNs>jhP+VrEio{Us*&Ztts$#h3iFb5Nt-B3Dai!gW=Q;CVLGY=-6}rm;xp_<A2>Q`7f}k~RWQCuN?II-Z5GdD>#Dx*g@$jG^*f!Lc!q-^kQhxU(QAFM-vV*9(#10lZFk5)~T9?v^L!zn^y^|xv?Ht53Z)Pw=_))0xj-+;FA(*()QVrGIfcPN%TFF$8h`T_M3|Kzk!KllKc*Y3P{wHdxUY)B}H7i|t6@+gdqqBGr$K~xNj(Ol)1EyKe7@Z3EuD$#Z(W?PjvIwe|nR&m<LB|7XUlG)9E9|9MXYVOf<B~mpU|1bdco>Ojjec1@#?d;lWmVdO2`IldEl^UWKEV2=Osx}kmUXHEf2?G1{oKI5owiapi_6MXzApg0m%4`uA0BH3uYH@n_<4}sqPe{h5u(FDNW`{8T4IO?*pFb_f916f^1hoF&JF_1VKbRgEBXwFntABqIZ)d|be3Df;9R6E4D;98p|q*qSi$;07>e$2r_mdD8w6iUuvN=c@o7`GcSC?Q-Fe|t2r<LTD55rfEL^HV@<ITe^ihij!}PNg^v&9SoD^+&28<ArHXd%Q$i#rLmZw<^-#AZl$Ed*#AwK{nx`c4GVSQ$(^FR@&LMQKVib}CQ{~!x_Z~C9?{y>z18T^u{qkdSZ4?OHz8pP>nWv&XvRMG%|4bCum3wg#OvD&uV(U2MzU`P<X1^ug$|EqMln%V&Nj2#)e08h!B@?tl#cMxfveGx%<-QW}gv9=cjnbw<Z6?*pNIBO5aFI#XWb6G^G_~71Eq)+J4jJkoa1wU(c8Aa@XhQ~|fcl7L}_UbI)iARGC_&%GeKDcL4Mo$GxJv2Vsb|M46UL33LLB@v$e~ep<AM^n}OYS^}3=H4sBI&ey+BVuKFo0nJ(?zQ0h@3q%xMkfd5ey2F26ln>2<FbG){yCGj*o7yU^{-*ID5((pQ*k+VnW~1K95hqQoFHZS*%+pvdrFcdO!e;7ic5G;--DEzQNs)D=@5X(V=SlORvm5=TE@c6IMV6_%bnS_*gPF+t&Z^{%}fkvfznZ@UFVnkHkn}*j8>Fwfdtx3}IaVWkfh#&A-A0C)cC#a^$0K0>9CQJK5_>U8D}z?pwVP)%ncarwI@qJ>Qo_(U9o}KW_<~cLsJ^)`S1`acN{+xAg;kf&wy5vt=ZWWrF*wDv3GHgFqrmDg*QGFLvUS$bYEcTqfO5Nh`X;CP?8ZS80;Hr2~*R;eqmMYkh`OT@vlz*^2JOi2=n*3L|ar`dEoN8ZAax<8+B+6;6D9;5;}@g>1znYK}z2+N||BXsPmD@JCNwwPWCJ=3tGWDrJG^5Vr`n_Y(H8z%2+#ot4@`bzoj2P^}My*nNAeP&z$X{I(!<fxX2lNRhi5Yp9WbtW-FrVn!LFcK71*+u_9<m>dYM7d9~~_f2nYw4205LQ}-?xQchye_q<YMIb{!vEKuC4K)^pr74p%Z{rIZ<Dpm9LW9P;GZ<#_OM#MV>w9sEGm=(Z@QCa+UpY)!m<?+$Fyva6wDe+TZYbiLyFU1bO$u6@=RScwUPWmCdHT%ml{7}sDL7e#l%|TzXCHbaj$;yaaAB0;2vkg0O}&_7CtF?DZVjlbXw;`WkeJ}*psBQV@rQ?oz<Ed$a*#OnP1*KF=8S>emelP=9<u#6E+ZYg7(IQDwr|{xgV`k`J@>;5dN*2h1R#1yWZTW?>tLRIY`r7U(h78dc3c2Jxb~{r#_41}arAHd0>k1=#!dLPEQ6nHyB2fKbo$$~#=4${Gvwj=MZ2XQssThsl(yDEgJyDy_8pfX=#kfzzISslKUue%Nr6fiWgc*2j5q-_mL34^d&ewmGVU76hm8LXI0|wFdsa5{$wdry8~l3t)@kLITxJ?4tC7Q!J~&qAkxP&~waThcZVGLRkT=y#$BZC<p3vmZ<iC5>GxcI6t!4u_89CNz`>dojfgp4T_2$>LM0;Q};SOxJx9gDn4jINxqxI<xQy<Vhgi@0aWf~Iu*9scXS(B~@>2T^W$O+LEnGBSfN_5K=M+Of^Msru9fb|x6n5M7S{A3RvaC)Xu&iccYyUUbp11yq#$)XDK>R>wxxT}v*(wyvSb#53zu8}#8NvU-lZ}iF6(0qV&YL!&Y@8BgEKn-HHKvl$O@BPu|39nDGM>=|`y9V7j3P-E&`9Z#?Np^*Z`ua%hETmU>lV&V0_7mm0m7X8l;|mp8&}9%5z|X*Hie4IwQyEGZ97mYp3HseptZ(f4ley8`j)9?5ad`(Lg=l}ZG31)GPhQM0t{gb2Gv3psG+$ePq@h<Nzy(Wkkl+;!0DB7hBNMg>NhnAW!2>NDfk4LtjpkvM%6f__y(2IOM|@2rG~1M8CSr{v`&Uce5(W{Q>u$?bgVRUgZ2}z>)seu*mPOI&@s{D}+-di?sH0<X!L!S~t%%avMH_^BT`@rBa*!WZ`3+k*1~3^j2^_0tks&=D<&I^vK~Ug$h_^G}o5A5@C&S!9!lRpI0GCOZ<J^}E+VX#-^t>MSs}A#CT<G&=iuB?pUV(^7$7=G(sR1O?Eptjz)5DzD$ea<8G36s+z!5G}G3~oyX?5n&v`D&J7P8DwiOseoH&>v_ivwS17-0k<Z@E&s<k&r-A-?YlCajI&%Rj#EgstJubwpx#I{)jZ9}1T`)SzGtU*E#KIB?=D6E#wK#*tYv*<t(}DBJy<aQt8(+a-7mv6{YH<tJ5^uaFJ>X$;C4`LX<)rP!)-pNU>Bi7&H&9pEa&8o|>e_nUDR@Pskske?KH2?Xe&m7oO=c7k{~U|`SQwZc#1BzXyhTY%QJkcwAJ9|WTlQIm=q9qo{gMfi~lS`%3uz%hv;{+hSE2vZ=!-eAQnyJrAe?Yy<;&Vb2%I(+5J+iHNDj|Bhu<1N4vZb9{lZg{<Wi83ykJFVS1wUnI6I{zkzQOAjqnX#6usyL|>w%sxCkr?0a326y_J)fAmu82*tGRBnGIf!Dpo!3m=RRQ0){ktG?)j-;c;+n8~pxw=cxs1brGSGkTDrPq!ddZgk1nrY*=0Uje=JlXD(paWj6X2nP#3gyJP!LcY6Dv^@-G&G0Bz4j4neE?-jTCcQDQ5%{X{9EG6s2HDJGGBQ{N5a*JE*EqCkiMQCe{^{praTa^L%dA;CzOnAy^_v4)bi7%pG31?@K=wn#l(~ihzVz#DUq&*(EAd2V<L28zdL;f5J}+UOTKq;Xz_1<rRQy-@`O%<!m~gRt<3IO-35!42oK`v&BdnuJV>yt1RdGnhR<YR*Q<lO;1A-yh-!pahAsd>#(vzB?wnG&#2IS<`(&+^fOLyX2-Zt?AtMtMXsZzEaMSLavMDC0&&pr5W9Hr6RuQ44ITH!Kk?zD`WsaJf;;~FbpM><BXOg*&f5S0i5$s~L$@@2tvqf{{&}Xq<_F{fqT9>}*829S)jEQO_)2Dwb9Jfwu7jf9^fY;ynQ!sA7NsJMsmBVM&7Y@vOpP33WMpp29R(b41H4FqDR5pgYTXlD{Q$KT&@rN*YOF0Y30xhDZ=aXM`Y`56lw8ox4c7eu9nENj$sZgxvXxC5i2_UaN6ZUhe)Y+uEv_DlYFVTA&BK>b5f;vqk`5WD<0fS`>%R^Rbz4}QJkCuo7kJ=C1xPkA){}CKibUmyCMWf7lJz0k+sT4y^w$)Cs`E!E6{HoU9`4q@a9x)SMye_T^H8_AFK570m|a?b^h8MM;|S6RgQ`|0XRW8zRMbPjb?~X`5G16*MSL$zhO$oQXuHD=IEmQV20c~_)GybxsucE7+1!WO7j}F)5|Np<LiR>$K{wIUkX9ZYQ^TgUt!439JAVrTCgAy7kdeW6%xj~=mEoMm<AueUrGn<%HHwRby`l;hj*_ACKw2(W6rerge_y_iImG|-2=DC|_@92iDVLYlilo5F;@1XH-3pYVoYskLafZF!A*bG_&MA3_EUL64ebu9_^*gr9Tb4Th$lI>-=td91ssiVw)b)6L*r@P4qhp$Z<jNmL!lD%_Ou+Z`9`C0no_|(!Io7OEbAs*nXJUD!Y93c*us>BJ4BlE0o4^fp_S)p_&4nWwfVUs1vMdj*OU0c6t$|~Ui8Sl>jB|i>m*vzYwVG2V)SRE7u=XmxJz1fBUjY}x4rn&_crY_6TRO|Tu=z%3ncrBmrlG965#8;<!er>Is|;9!BR(`Y53Imo%)xZG0p7zWEJc(hP`Cam!j+*Z%_7C@J(v7PgY!`L+VY`XH;l}31??s_t?<8nydW;>^ffJDcCdjn=`HD}rZLIZ7TbiRO&4qcgJpUcEwX^KXwM>)0NMQx`iU6Z@>GB89a<$dIg_5u*bc{boIa3DVZ&e)5XV#9*@L|8C->nf>c-8u6I8C#5tz8BDy9dB6;&4^bRuSXu0m>S=bqn$>(lhDb~Q-Y6=^u#Sl?kz-a!lto(oN><z&VSCr()aMPjtvQ_i1V#JfKt((kyrD+|YW76iCsN6fw_Q9eSJ;&i~#!{m2+pDI=F(a)Dnvt~_%OKQmIaBTkT98gBv5v9#!4!vQrSK>w#rv4?pveLPY!(^+<Uk&tBQJ>i>u&S6ys|2(gX!}%r{*HpvY%}!SqWXdd^4CGR1}m1jD?4@P6y``Igv?U@s%58d2qH+}fc`$!u$<`ukK{zEXFn0>%Dtn4;o98m5~dFnpu_VedxRK^Crm6kR;y)}^K}e`hW*Yl*#}ik^I?xxocDi6i%6W{-LtAlzEhB@ct1t~72u)p3Ppb5mFJn-lFM#o%({jhP498gajP#uE7TS|8qAjAVT{nxcLFj-7=j$K!JROIHVoz_ve+|URrqjx_cHN6T&Fv|>>;jtE?a5~{h}TTg#SKDi7^zR_z_tr*3fySz=&{(QdgP|uSw`jw_s_P#ho^jgv9VydT-;x#I)=h$ge=HBhRZ^^70wqYr0fWU93H?jx!}SWZjsOSn2@C!7+Mb%u--9Q)|ldr7pQ~FOZhKMmB8#6rj^OY?LH;W>j$}900E{_cd*%7bJxHNL|tvVO~25OOmCfczb*2qYRIImMRKe2U}LHqTOgew+eijJ@bvm3oQ?Q#)ig+$hC&;eQp2@je}X-nT|&Q>vKJD+-tE1<`>s#=&wj;zyyH+_B*#@8B;MteEx?*HjwBR3p);VJ^xjML<uc%!;9&NMzH0MIr$)+toRBvZLg^Nk&ZWQJuMZT@+i%-e@1diMb2wjAOmM2RNWygKr033t!<OcY*4kvQal@Ci*+|dEs`J-b*%tdp(Vp$XqLVZeQe_C{Z~I~ZE-U{{1=I8R2}ewASDu8@)M|iTZ=)hQe>&VW3n3BB!aVLp#uvJ`Xk(WJnURB5gImK35>gg&Z?d2y4BxL6Rl8y)1g`BDZ4e^pdo}b{u<rYJLVioQg^;p1K=am;3k6bOzdTL%aTAmTKr4TKV*At<(X}sLZ)NT<w}y-FWQaB=lgj<#%!ykb-kmCUxF5~=0kMlxH2yVsGO;X&w-jP88HzJi!AUDF;Gq}4vxG1p|A;LfpXs1jR`P-3`{I{$Y(z+fuW04&*!WbTx)sVn3+Z!Ve|UN{B<V`?2|EPNPO|?D0Mj_L1=!&W@s#$agmizKd8rW$JO-4(tE01wm>L{8w`h1gGY;`xJ4wVb;#aMWw-48NktbIi6OaYb{0h|iLH$A#zer4IPCsHxjd8ho{p4b<tKIp1jn?KaenE0#A@FT6tNamb!WdL6Zn?J#`3EAh8B445776g*=3Ct-{UI2&29>ClF`wjjv+Xy=V8pul<kz@u_ZWN<INmLkBUJbPpLPf=NqnVqyg^D=`+1Q!ueiuITyMM5fVUJXKjK(63pto@y%0QC9|7({T|ozc~}SS!No6li3CG@b`0HRu0N>3ApX)FD3S=K0{X`q&6wIhIt|0PmwN>MUzH}b7aX6tI<a6V2_bm=Yqax*vH-b6<?}LB2?Ph@6{`jnfIjWpDfe>EZ-4XXW&S<n%P73ZiS^x%<xr#l37VvxgT`4bfOpQmw}z-E3vb!22Ziyx{^SWzFaHqVHZkO1IiN1KaL10^<e6tlR8=ANcWqDkA;&Z0>Ka7D4t0|>0PyY0hzrw{P!bGbuPz-DP9Zo8veHY)z*D}~_p9~*YY@-KmTL^?gREli^3$(&cu5_=o6-`zApleQcL_INMWB$DdY1|QH^EO<Q>GD^$PA5!&%ZQu7h`*S8e{DRMPh7$6QFxQ7E~MQBXOC3(uKCF{-&WI$Nbv-J>bpyd+auhQ;@SVJ&#7Z3#hn~AaOl9@?=E2gVosTuJ&vX9E?7)a<2v|*!#H^E<kJ|T*L$(>GEPah>!_Ds-~#lrKH`C3R<&WxVL5SJzjp28AL>BP!dnMqD5fFVPyu$iFczqC~|hB6B?|THL05PFG8rtTCkbDWd9k8A%E_&?x_1=&EVikI<a`=Z@|@)2cZv(4MHZ84b+pe+p-1zoO=m~ON!T?HkB!vGPm}>UOW`E3Wp50Edqs<$$L{_@{86%_O9NO1<V1dn#T?h1AnG}L1m!Pfw@Um8<>e@uqwu~Mex?6gE@nt<|x|&b7{#e#xKt>al@^~0~NY+B6$Cric)x@$kC#-St=afY|x}E!{99Vfk^qIoQPs0tEEoWfLkI`ITu%YZ*Dt4f&uBMPc+-#3<wUwBh^<#1xIVXF?0x%3y~D3l{kZ1`lbmD(y_?fHi|~auh9>;-#(%B@Yrt#&e*(QvxtqFfS&2@q^g@hj=`uio8|z(LSJQWj$+7W#wjJGSqsmDX~{)>;CXl>WzZAe+*Jv=PtIX3A(Y@yVse%)MYmqgGW{YNCiLX6w-3eBHUmfgX|>fF)b^A*9Xs2>h{M7oWiTNp_Tk6=D(-ccav7jM8Wl>(+I+NmECT|HkLVdW5NkGW09OP&<-Z94Kzx|K{{KD^#<&AH_I>;f65He4U3>sG_~@tuq!!t|Gf_&m?T2*%05Av+1fc<f0fzzY-6w(HTf%LZH3X!=Lb|!;j<3I&n;RBW6V*?2@v|)ZiE|62EK~zyF>YK|!)G?L)-7!<9`J)HJ?Lil#0SrDpL^It18(nS6y@0329O95AV7$iVwe)cD4H^-WEwC$G_XK^3Jtm|2Vp>ji3bSYtw0-a>5E1D$;%#-XL&RX^T+#ftx5N06kFFt(P^!#F;m$zMa#=53)Q@=pGE#_h`#v9O(Gr`)(`Bu7;2&-2)37!9FIr#crV8I?t>e8RFkS%o&YpU@kH0Sit>P<P#QvsDBToef)Um}52v}T=!i@6Bx1^=^kpxKPn^v%#-6_y;wSG$C{(z%orA-ZL=FrV{az&p2M3FB{WjHh>V6kLg4P7<h`U+V_re@DX~rV#Ns}wOo<w`K7wdan-C#;vuE${QyGeq&dW!f;Zc836?--JccVFDXUHb9BT&lJV5AAST2as)G(D2X%pxcuBW2vNS0%D@VCVQ3|BMC2?Kp(ojfK<XN;d45`GeE4)zzLWhEw*06rE20jhOrQdkU&WbfT`PFShxjn6Z*z6jV<Ck+oh%7kBt1?zv`*=Ngn6F>!{8pG$%vvHF7ArZ_XyVLr=17x8QzVUGDK+V(z1Gy?aHNcKv?e|GaDZsr}^Tr@M;KV$oqw(azZYsjitz*6vP2q2VYfv9XlfQgiE@)?Ihn4|%0)^riMvD7LaJdm$m=5;E1`WVNf|H8k)<e_Q+h+grN#+Y)BJ%=xHFnPttFNZRYH;&?78J}qO+#oZmrI`p=^TG&d(QPCdGNS%-Fm0qlcf!>Wk7}SY!$ASWlR$GBMEWehPiX(@fqYG&gG3g1jd+aQG6OYb6wxp+sm-TfPn^|p%vn!M|5|&ht%5oDSR>@9KAk7fB4nbDJ0h5WxgOOPm+w6|V7diAfW~7@;IiZYZBf|Q)id;S^McA9bh^t_v(JC<VA`%lu`69<tKCEd#9Oj_MU(^4*|Lq;Acyz_My<iw-tE$4-BV{zzWZhrLOfz;**vsYGuht`W86UU$?Bq?V1|tz2F=^|ZV+78WPbFk48S4L4wb~>y#QL_oKLUiy8Qa<|iyM1;pbR^ixH>MFx75-I0CY?=2c~?~rJXvH1xZLa4gSgbWun?yr%*n{>p3gt5C%zDg;<5EJ1*NJ#fmn|vM?*>lQ0_cAaOi}|0w(vQJB76I{Er})TYE5XBA9S6g8uj9=ki1s$3V!>SlR1bIEK)SM*DkWla%`*CJQ*B(54SvzUp>jEImd)M<%JX(cU#5r(A5vdVjXt)+sqF-BH}Cacg`tP?L7-Tp+WN}RpOGGV!yCeCIt2~P7smYFbtnPB;8@N96z!5Ia)`=lDbib{<X#gw%X^pVygI8~fFxSQR1EE_VNGMbRY?fqjwG-|y19&N1e&6oOt-Eh1OGMR9<gc^ERr^M^$VxwI(hC9^kGEQLFRuD!awn|*l`tC|Mx)u`Y%K2*Ihr-toe%{As?m0CRIYLe(W37_U*BZyni05QX%Tjv^Ii0V%9*y`t@S$B}B%6LBl$WQksJa**Cxo7S0sYegM=~y0Xecgxyns<bJ3W7bheq&?)9Bo3L|>K{sjPHaqW?G18tOQw@6<wgFb>$E?x`a^p=~Zj1!4>gyH#KAMw=LZ*vJ??{|$DR@gtGPA=!C`13`z>SO@6?>2tUVpW`*SHFYA53nzZ)Xs@S^@LdOeFP+d%X9pXYh7$;8hISw$PbGX4f)6h*ELb?$(BL=nU}FOn_oP#u3egB=d_K+?yGjTy5lBD*WbB2aC`jF|NU*H#uAs=Q0_-%dxo6YWrLvm6XnkGQVkYMO^pK_7;s+KSTFM2Fy}+y#qS5JmrXTONU7LV*U@X&_v-*sY>fv*KZ3U}48CfwA84O4KVo@DBO;;IhOJF_{0}v|A_r|jQgyKV=W268yXdogy1`h%pAOHdaFt`^Mnv|8wgz}%YSFAJoGy9a);}?4|*Nh90_LR!5GfMYJT{RziV;~-=_^QKaG9YuA@qrKotMhUCoN`iI(X+*uC={C?esegyLq~r`$Inlvf>fQ6<zg-4afVI1c9y-URJhr>5<w9FvoHW8Boc`u;&3<`jY1TT^L`YfN0ZIWMau)VaAbvI6bdl|oG}9=03Z+m2mr*>8!}-|ZDI+TL%Lf|bvuMLJQxtgm9}%lo~!DUQido(et-+$_^7nSs`}KQY%XJxeuymMJH~VjF+(-&JipNq^6|d{N*QZ}#KC`=F2-~LN@4yqg`@zGC$WH&3}s-_c1C~|?tnL|b`VOEKIqVoAjm52n{0a#w5WuHYB0vCN??Zr_2}>E6R7#dqx2ys=W<t>Gz`#sjtAU3L6&HHq@j+%fad~*TZD%KgMH$6R^rbb2uMU3%A2k(BM0j6&1=J^hG5O8N*|_aw9dV7wuRWZSm3xHpQo@?p6!eN=^ANqvp>Pgv^L!{zjbH?j42#uu!R=NDr7Z1yI|>>TqH=?_=`>J)L`ySUev3Yp230RL#o^}dRW7XW$-%5aSg5n-ZRJ}t{?dZYe^zy=sS0B34l`lQ5smaDk7lAMAv!rHs~f_k;$NnA|2xURcBBl2UP!!fEm?#uy$`n@RE5V`uM6>d!9aCv%?Gg5hbtn4QYzM&$k@uoS7Va%=Kv{<#d_z#c!U+k_IHN*g76r=XBcXsqE)6snQ)_fGL)Ol}e>+dv|XHEUnrJf~R^x^`S)zjxmG70Fs*9c9x7dAr&*2qT8q_TRb#DUoj&!HnE6gMZg;uiu<E#q+}#YP78RK26h3&(uAv6A>*f3{3x7A(_&wy*?byEz3Z{QC7=Odl3NrAzo8P6c(jo7@&lm#x6|SyjA|#53%Q!-ji78vRc;3(u<?eNR}60p5^fc{m}8oWf|ozhU%to8EALUg2Uw;1h`MBQoEuIZyQOehWtecJnyqZarDdL0q4|iLtdD-GN6YEMKE5sGSI^ZS%vV5H0UXxo3uniYgkd8R20`ySkMRJT)Zw*RKZ;RzxC*ByOZ#I8k(yCKA^qA-Vx}Z5T_`P)FnpEa-b9<F>|cX`A|CbI$(p}CPNCr~#P_y)+NDX^Rkk<(I-h^6o$7r7EzpL^t`ed-Yfaz;iHyzA27uWTT6&xm_LtAmT9^<SjgUcom%gyK2!XlQ9<cRW-j^(*4y4aAtg^K!l-yI&&=~0#t+aNSn00*7alTO|d)hLRhUJ`+H&LGhJE-~RanFO2%qEA`xjuThw_wUnu0voCzwz2WAWprD<aG>#U2bAZ3CXjM0OU*0!6`sjhex~w5=-jA1H&omN(B_!E0@QD6fxI`>MzQm2-|gp*yyPrD^N_0@Ry)}qD6MSCra#$O3bZh4Jlp){?_=p)$)p1FX836MO1B<?{?wKK=({Xh3<r;CNIe_p{BTiRS?2mGT>lctnUW#saR`l*GtmcQTFGJhT}m{M-&XBl2K|U>N7xYg3=UrXJ)p`04<TmnognloXINXKjp`fgd0ivopRA#^2+jTB(&I;`Dr4T=Se{zF4){W52>=B^(Vp3Q86)c8jE|2vzkZGR^3E0Ar43Y%{C7;amhw^umn;m2ampG${WqItdH%`QO)xQrY|FBkoan1TPK(r9=H9Ym$Ksg1zg!W9kXEv;Wf=7(b4NHOfSHQyjf&(I2U%^@=~QN7-pL<SStPYjPPu&wdiVcQ(rarqrY6qx4R$HIcEuKy(3QRYnoh-<oB@BYk3CS=LJ*txM9GpG+_k%FiHuf>^F`T4qdCGjU+ERt83Tj?mu3Y0&&*~83c94VHQdb((C;o7?k{X)zqU`9-i;6AVk_t{X;8AA<K5=7i%exfwYaN$}k8>h#Xkt0usIXF3l(m`CvhJD5up>fwf8LnPHu0LOQ3}d5+pgi2x@pcm`52J-KB{WS|%+I&(89Ub{WI)apX%(_RIbxF$eXBivC;yOj*e8{WE~MtCSCTmOkN@g0v3ir;7<5ubWNB<fS!bw%G2-S5Yh)5K<sOR<(HD~YaEeR!yac&6Ydusux6=M`xFCl1-2{+j-yyG4xlLmnkLmh}i19bRKIP7%=K2;pp=mAT(#gj2p0<rN13A_@KGko1OK<oZGN9G#+B))!ix+N({4Rs}mylB{g2{0p)d6x?oQ(C0+BBs7BRKC!plGI=r;R_WXejMi~XymwqmLvE#^pPDm0u<6pm@{eGL9gP^2X(Z4TKo;ps@2>6ehMm~V13`qm#u4rtIu)dU*Fn%kq(S2XAm*p-s7(%kLJc?<4CVLbK05JkXnwCUVqQB^E}D_TB3HOEM1-jZ-{4_$ndhl+cXIpm0LTO*k~aOJ0NijA^~3>=HSC-!t%j)42xiy0{tyzc2b}U7xXHVROVs@P%7S@+WOz+wVk|fD8d55Xc;Ee{AK{q56cme#jd&8Axr%@9`x1(OH5j&;_&4rxa*>v{oIiL>{b2RHW#j-lCcuHeFP*p*$n7OmgYAjdT+~SmN7!_ImYvK%c4AsA)PlQ%a~!-$%qk;4^br5VQ_aMq?l+TK4-<w~3z~q4bV-@c^QZ)=n1u=8p0!!-C`3ZQ-9WFerV;7eL08#`dJr3eZMW%P)n-G9n<$!!PqD>eQ>zU+fv_OTZJnr{;akn}LocuzFL&t1Z0bY4N$;G>GEqES==0nMA;Bv>tCt*-h-is8Br(cF;4LI3Xj8E=GXQLnrC)lai1UvK_TeGdc%;@lf$6cuos%)IPo)X9>u}r6lEcem+g&QrV^9(ww$l3O{2%2|QIBj8%v4{6x#o<ya$sFA%%AxO%A<=5&O(9cz5Y_LY@_!EO6|%iOGxJ$rZRd#P#OOOrG2RrA{<tYZdudMA*cbtD?cDen{pI8Tb@#p>N_0HO~6ZY&Y7j9qM1(D4+n%`aR#dSks})KQ((<Lr&9H-42-95tmXO020@TW{G)(ITBHYZ#$<#DkdBy2#Lo{#36tIBx_<qMj5e5;^>PvxFh;!PnbhFriJ}&B&;J(@jR-}zOc2nQ09MTvy@5oFm>F@DDQQ72*4HjlO+8SwI6+j$5$(#7MTC($rWnD?B&&&=7u?RPfwSp%chsv>Ctv35xH9xFY?aC|Adk{qs=<8|k&jm!s*t50j+;)>SYJY>MOe5NuX(X4GM<h1Pg#fT3_wLUxfy4>aA;Avj7AR!pBxJOB<I=r&vlblvCym&S}U9aj4F4a(zPiE=|UJ*y`FA2yC@`G$IrOkjO}t}&>9=OUH1-loTov5Wy`Ni=mvhwb)z(nDcl)E%xCdGFn#mii-u1v*|j_exfy-A+MWLL={D;YPr2GwYZo(+yG}I;!5AY*DdSqqWehWC>%*O<wa|nh+iS}mrY)zvU-)6R4iax9oA7*Pt}%_=e!s2X!)M?ZHP5`+SlxaOm>2l`0myeDC`JrR7q8HHmLZD<e`le88C%k0E?_%-(B!c3({O2=cjVK31Hvae%gitX^$B_<rjK|e>rrlUJ$fJn+38X&F~8I;EMTedw);1hWgcV|1xwm#|M<1s(((!eLA2!oLYzP$mhsqUGzJB}igACyJ)C+-+ttK=CsT)`5uy#Eq(g?joWhhWOJyM9YEF%8qwE*{8g>ME-{?9_s<7r~Ed8<6vb?@JKGtc*65RQ^inAd64w%oRw`IpE_7ebLw!w5p@G~^N1L|+U7=PESG6?`~%8)JuRI75068bdpHo-`9gaBHw2o-Z1S4vsaGvk_|4n@}wjaf=-xSSMb$>4b(86#9@Pz5}4{H_$lYZ1(1v`pdIES~u4YlO7wZ7gM{+$LGdm(O2f0K5<)%DvGP11Ta~+PDpsFg~Vi*%p)o-R)k#_$`Q+qsQHFT5ns%s~;bXN`6|hhFMfGW;!FRfe~hY?I?MXpumSQbEn9P%{?<Nw>Gh%`C&uwosZ+!WZ>GC7vmXlaF5bi>tJSP2d1Oc!N7T00>mD>Du=)Xe{KzuS4XHVBoY6NJEhA&^k)A89c1OC<L%3~(mx33E&>6RKn^d7wrG!l-WmJu3yh-hOpQXSq)Ld=+Z30WjU+MD#X#`i1S856%EDIJJcW8KZMfLVj!6|qTtr|F%o<Adc6d?r944jNtS!S0gaQ*bM%aY`jOj&WcZ%1VUK;{*;j#KV>|F)g0zEq;rS^#<V;=7*s^+ZvwNchDNvQRF<g4D<L=8WC!0&F{?sBNXN(hWA$wPCf&JI@Mr*9dvVRr0tY*-Y!L|A|zW>XbBvkS4Q!$n=cTJ?BB%<-!bZ5dG_(0MaWdVEbROjz)E;N?N)qxpW98KsrxZ9igyPxQr^%j8zcxlW^tSNb8`UDZxGT*ee=LuHK;4i?BuOBhk-HZE51#gOV~8Xu^urY7mkmVAGzq(6!XB%oQx40*BU@-2}iGdNZv-*_$jDf5uIf7t$Fi5C-lWzwx;1w?pW#xJ{dIVh0;N?6qjr$XHga92!8)Q*ZRa_#OhCRD>eLxv+Gw4<|j!Q0%8g1eaNftS$aVRMA+^`NdWkT_Vx@ex<2U=L7#Vaa`U;uR<uEjzPfvGSp|>mq`I66At>A$uM3lO{;=E}5vZ&ml+%e=InERE^*`rnB7$&1J=|u}2$<w*lm25Yg<k?d$&#xphSa7s!+S5Z7!53EZnR-7qb+ZHsHN%n2q7PoUx5?-(npUIBjd1_D3ODJv6jsEw>@2HW=Hw!V{5R59}JArWiD*5U*K22VlCaf5xcf(`G<1+`0{QF_C1+iNAfTZr%2OHjsU5$hbuCgx3*>|0N>%}}vB0jHKJZ@7c3ljUpNa?=VY5pGj$w~y9>i;n<*{|Anb>;#@FG_5b6tBc*GmRLv{F354Ga>G{FXdkjKX%0deRjY=(Wn+GqgGYK&HvaDrZ(V4>r+ftSXw5CfELB7a+m{e9zyS6n>Oczs?rFqe`}cd#e`k5{mx(t-L4mC?lc;(JwDBtm-$zy5Y4V`j{#2u2B+J+098*GX`l#cq&=2f2Kud$NmY}Ewz0Ps9bsVoPzkDZK!Nnx!{zcc?sCauMUHOKko&QVB8&>2PQdPPI349E@fUyMK#@87RKOYCAt%QUh-%g&pHeLY8IepE`cqd524B!ibQDEX;uUr3FW;+|kSnb<(AyUyyb?F7Zi?J=p4I6L;1@f<1h-U18fJj*X!SsvJ)o7F+TZW@j;HXi|=WO%60HR5g6GR;&#Lyg`7fgE_2nxMcWTS-fxJ3(o5MFYd--kjG=|HPN4}_X2LeD;z`9PLG$g$&N_CT5n0`ZWTDp{_^BDj_-VEy<1Ve^Tc{gb`5AJ9^iWfI0CS@5;vv|GHVQ{NOMLZ<IO5a1}dMXqcyX2-YY{B=4Q_)mrqskL26v_zgPe%g(G79~+o=xusenE(alZE@g?WgF1bZZ_(^VvKrod|6qLZ4+fzG8EnVblJw+%VLB<NETTm@xVjMaawn^-LJaiPSw8h7?(cs%vTo8CW&ub9t->bCUpJVU$1e%MT9Ujhk;F)D8!^uEncp4f(ALJ5=}>@LhDS(hW4O61(e2;LrNynUfNyFh)bg4cS%R6ys2{P6R68`S0X6=&9SRMq2^%4CU@Xs{C<;A>7PaZUFQgW$?mmTV(TKGsUVY~2}=S2GufPF^n(aNFpRWf?sZdjvBgbASI%*9m^c`{<0*>DoafUDb~)Os;vvN|p2Gut3W1`Cw2JUmA)d(|_$Clho<sPoFU!^ae8pwP0fBaA39X#@?U58DOG?YERGX{(F&#q;`=gV3bVSMed7$8D<Yaj6<GQhYz&svqg<$`1NdnoQBXpR)O`5a67TLzGc@2wJgvgVy8*WF!8}{g_SK0A$QwKp<Nz3ima}6R}bC4Btj25ou8z>i9Msj78$l{LFB3*^m<rpx#wLz?XA9dPJGjSG_)Vr@@+9=p@|8S0d6OR?K#<w0P?c*?uo>OQfjKg>s3;BQLE1gsaz+#v4mea*8=yE~qZ(Vfu#cXXnJ81YrLk1D=Y5$@lJ9TGEOYlOO8qWTT>=uQosOC}CEbIMcr1%5PSx_zDRjVq?vgT)L$y>{D4wHe-FDb<`zFt<COO8IaPCbRm{yAk6kUbA!xpBp<!EpzAj;-VZ=REY??_uF-MVJ(l`qs5+l1O*>>t`la6JXT|lEii@?hmqBmjP~bg+{=YZ0$+eE;OI2Ch;2jelQAruo)VTD(I@NM#lD}N}oSye4T5Ik&<@Kli3hC%Wk2wA7ByKEHEU;rHkc4|8g*y3~djBIF1VpEY}cDFi@LI$0b^O_-wDR?7QRDe1v`Dh5&^N@pgq;H^HxWP}NGQ`-(}cT>f!X^4FDwL4_itZxGz%?t!$emdlty1nrEYAO<2q)_#_o5+TdCSPcc5qdu4h;d%QJKvpEswwV)`1Q}pZ^4$du^D#zqf_$38fT!c)T>RY#4s9E-(hdhKBx8695XdQ=z~Qm^=XPIzxTZ%yrEo90*FhWG5TCtL-3l^;$V5uT9_&q5pLdRDx@9?IoJ(27Xx^dJDB?V-dhX%SO^@Q&{Jg+ne(5iy)z2F~w|qP+>vv52n$7%GW$e<ZzT*;9xe7I!q?Rm2cMqknYJ6;PEqVu7YSv-EIBW_)@SqYU;khhcIz4#Ox>3<Hd~=RCA{ug#Y{%}yMN7*|y0aLkDRGGrsUYZed;L7mxdESDf&tdT8$>UdWTSgV;q-_AEhIDtaQ6cAc|Hlr(_<&$)NF)dm?LB|totxseYG~>o3(p~B;d;t+za+*FGt*%%gp>edO2FN$o!+PIkNXRz2+$2<h3F;ho*+6RC@qzewSSK49&5+X(3gcBcn|;@BkXjNf8NZ97TZAF$T@;wgRN$=6_Wgj%iLKJjt2b6xV(eW7CjsMK@#@iOy#?)lg)S|GSx{n>iVo;4e-Ex9-UCgop{@2-b(T(4nT40GRu5mA4s*aqYq7YbOdLG?cWgFe*-!Zi3;I=zjC;>Z&-5fuTcP<D~<lszvLhKtGC2vhAC(xcxGaBa+tedq@?5Tm3u5l*)6X@W64WV}R*F@fTQ^%oiu>K_;DY-qZt0i;y9!IhJsj4Q%dEME7TQrp`{KBStbaDmcdrDoueI&tr(2_~mGr2w#?4_i5+M8mf+3r?7N={d;m{ba5O$8aqU8%{92h%@g;(K8Nm{*W8SQu=IeA%oighV1>o8J0U}(-oRiHrj7weh3aFN0(3XJDxMpR9F-7}b{yNq(00_>Y%ccUVzb%tDqEqgu535MT31G^p@9PYeBb8vN<Yzcx&~>$(2$4+9_zYN>t}Dfr(a}7>ZO&v&HbsUbaxd6kBg};=dzJ;Hi~Jhj-u;+X6s=~E3*k#=KRbHpecE7=u;FVi3U?nFlAOLq>NO~A^XG<$j6R;ylYkRN9wkr>9bJ<Gp=QhCeBnA&pM$<v}17id%{$h)43)(HU~3h0|qsf0TkN((VrS4mp2-h?<ei0jVYlwA+gZ|@8CTP(cDd<vXcfID;)lU>M5L9XY~>h9Ouj=xP2n^fonq5{fdT$vu+N8`GP2kC8r+&={QzRh*DIn5-5pu0E{Vcfy{;*@%YV1Z{lTsvnIwvyESE&s4YNA_R!g)%KwNm>3iq75dxLy@uGy2ZR;J48mJjL2|bu4-6QVsQ;eV{S=ZM@a$F0y#aR&AedhYdkr3)>FJ!MQK{$F4EBlEH%3DIhpV1iH0Cl&VU4wLX`olO-P;#USJu8Q^ieA-(=<LcjsHa6~cfE%Bh`8H@N)!jw`?spom4bh)JGi|Z$E0w%2Z=)FH<m@BsvcD7v#449<AbrOCpp{Lwc+H!y0*=r4vPNntxUw)18Gr#=nakz#hPwP<&#+x?@I;A)UIUf;s3b>`96XYJUhak%K|p@2XEA*8Z@!DWFAVQu)69}pgj`<1+1L8<a1p+_yUWQAyuyb#O8(Md5pOq?f#eyQ4WEs=^*5h^2CSeM16&83XgU6jKPFyr~uR|)!)Dz(0Vd<V%(X9dU6T@4|Et_Aa(0eH1d@`rG4hgnnzc$sjh=?5h&W#Kv8Eo!raMxb>t>If@n?c5_@@O1WaFEW>A+xe{XBWfJTxT%?xB@Mz!{aATzosN8~Fn)@VrIY$4whh<-F&0Kkk=i6Jwi$0%QBG^qF_n{OHY1ypPe#6HQ4=Dy6R%Cx2<%>>2lEkN<>2;)ynXw**<(T?tVh<`@8mM^1nN6x4W{EUhh&z!YYc*U+LqL%(+;vLl2xZ}K05tQ;b2AF+Y%<zP-BZ{O6V@?--AOy<niaYTK;|Z0Q&?k0U&uOY>$TA3q5&#9WiaSK1)%NWH^cK>uUPMW1q6i@&;$%grz2>V(J7od~ND-okVixH&`wU5)N@A&!$}9!i#_<CO4ra0<sYfC^Dk3rNp=~&1J%oW!9?>W5wA?mHy8{)<uYvo%4l-P-vuZPMWqG1u&?>qL6BBkVpV&f{A&FUkaE&OcyMIoURz+rAc+vv{nQSnEqt31%dKi@jISK%GYzlG}MLj%efd!D5$$hTznL}rL7Y*gIBaTX1wrcwXngqj~z#xlXFM$wX&2K+|vd9VSSm7Yx*>PIrSv3jS(O_}Qu)>p(9to5=1BJ{Vh3^wGH^?nPjOiE1opjO97Z(nc+I9XrK1HbaM=dc9D&^M&Zl9va2IkDK@1M2BfkL}hvLoj%T`3Am*ZY2%gv!){lS`|;!OlzD$7d&)<7MI14t^Q!58DV8>Vvc*UPGjb_~up3Ldxr(j(*5GnmBihc@o3*8B12%-C*te3*z)02zsZGfnS;a$;Sz2obQ0bFI-$C%(*Qbg>4C%+ID&m|3Xf{OM40QgXB;s&XVMO41!TucwvZ@G^vW0oykA~a)R2`N|>oV)x1ujt+J0mxZd)Igmk}ZqzRKxHMC%K5RyM4oB~TSka@`M_~|sFTHi=QjDCSD+h!@l`vQ3Gg(B;%-t*zv*88gkUrZ&{4>t5ciwIioln^nxIo;9#3fn5!$L&|5GDmq+36kKF&!5y3q>?yT?XzVt{)H5408Sc>uE@2JtmyWax1woJ2_XW`e#jb9086Xd1U#jm#-_C)ax8BFNPoL(R>e6tW@KTDF>Ax@w@7(rn>j=e1$}myy-*2B_8S0!pB|Q|sD3emtSr+X6~y4hoXpv;xX6@%GPQ0pR~lW;$F;1~_;wq}tK?QHmpJ&%7ihS22)mSYQ9NRtE3{c)n%@IcDN0jI9HdB@aZ;sGk29$VI9Sjn*ds;I6pzQ3^9^9bLlgn^=n(#XhLINch#oJiA|o%SbHFigO{Qy~<SnT#wB;Mfkgz9KDf(lm3A9eVyp*d>N(5o|E}xpNZW{KOkK7_DF=3R?L{=Ml#X)ASh$!J0&vLQ3w*?u;j+m|{)#_ME&EYtJoy>rMBH)G^cp)lP9z`M#u>#0~><kN&yM%?%DgNw(<?8#Lc!!I=0&TFY*Un304s?gO<vGwo)eE#WG<N3HlMw@~!mkS<fdqDoa!}^K<}23(_5PJp($yjc`k`wrle;u1JZNdl>0ndSw!RE5*Gk^_tO@q$0Z0L5W^G91Tr)&lKS{7#Y6=Y<%{{F%o;t0OYzmw+B$AxSsC$t<U7~(4TEJ~>%%B9E&<ztzz={ElTpvdVKokjdTHi4*<!4OU7V=*5m#FVSheRUe4rVwV?F51jcGsbQ15hJoYPcpUHy4lozHx%BCW;z^&uum9!^HI7u@APgu~QKcq@jawdtxxkpae+VqB#dDo_3dFM75Ke4J#DEHeR4i#46iTaEu4!lYmT!qTB8MeAa`Q68ALKR@t&S@KHJDc`?B$&xScjRuXAH-f|EXfq|bZ-od3vJwmZ<eiT1c2VBY_`9Z`{SF-j)ei>N2=6+C|!Z&x7*FBAOuWtP5-?$K(<b$NGH~@==9!NE4cLlECbB7i%Kod7cQ0<l1>T?et+u2)rU~4|!{hB`ua4NWipK?EnLqnbFUHo_pT`MmjvYr9@Q1a5g327sMS-_0w=^vwY8cX)ij-WmT5l-BH6>PJkl<hDv62qtr70hjkN_`#-7CnS#^kxb0VMZb~S_^m|<o!cUGM5JKwZ-KUtSd1$Es*NA^y-h+EZ0XDe0;_;7LSdLEa+`s-lNflpQox{II9^;n8~%Itr|S5N~HjN5V{UV6^7*k@`&#2*;y%}$i$+#)6I({LE){_yH&;U--x1!Jhn3)>jtCN4DY@6W%EOY8=MoTb~^Gq*zYw4nuy4CZ%-3JQ%e?lGB2f#*x;L8cLI<n?R0oJV@jc?1s&k57#N^8x_`vWJRyxzOAG8u@Zo|GjV_gQfWo|@Cx>8m@GgsTh1M!BP*5^L?5^W=PRg1m3a&HATtw!Y$U)Xeg)15^=&Y`9T@tYHnn|GWL@eH*u^;M1CO~F*!f2-ivP2rtZ|I~9_aRhla?H4zZNFc^eXNlSV7<%pdqSEO9<V$MsrCzfBo<Hx)n+xBMKli2*=Y(I$uF)urkK-9#LF3UEHyc&A4w?n8YbtViir1-;9x@uHkqe3lhL;k5UakKZzH?>sD*HF$%!0G0)%^R!giz(T8bp;o5|rkLwQy*?S~2SG5bv;3g{kl0SNKqMD?;<TMMAIOm)o`u49KAaN)F7<*f(gkOV^CpMM!pCZg=}0K8*&0fWl3c$-%NG!(P6hwJ(`4NqI0)wdzx*g$1L^8~HsJ%Jn6U~#SiZivqQ`Bk~d3xwaEh0YK%@`2wQzpX%#EiaLLqqU^CD|Suh$^Ed@>d3&h_+%tohvk0nJAeqn5d6_HP1j@jq&|9RC3l_LAl%oO#;3NrixQt~H@7R=VW7qbv6p%Jn^b4E4Opqe=AU*{*q@3w@>v;NkF?&~ny0HXJrrvWv@MCTZ96E6z|+_-2I=-*RP)DR*QrA}P`hn(>EhMJRpiahF)Q=O>RX<TipKBD_rx`o-T)_3piTh>hG0}IyTgOJkia3}eh@b+r)}!92sPQ0kOOCMV+J)j{LB-H6g<vEoem~m<cj%Nr}zO<UsJ5WI5mRm=7#cHS?Z|}_d}=ol>iER>yY0-WR4lm5`R>?q7YN$zW-1zXw~XaN}^o?17uT+q03Z|<rTtJ|Bd7$>F@ACw!9%-KiYUa%#xrz9^uB)SF}tRF6(bX^%6JpNR7@&1F}EvM~^=|hQksqV^Ri88(3LT4OmCntga*Q$|;ee7wJR(5nB0z(<Adl0_l_w2cgf(rgaG(-(HBiglCn$oN&mq$&!ka6U&}l)=4#w4{FKCS!P)PD2C>Lit8pR5*f<^n-1}9pyyDv6A2x6;`Fd&z~tQ%;8x9gua2?$@3o`(npVz0aw8Mq$20MbS><R-Egz1zlk9S>JG-`C9^af;qMT8{eFEo-1bKM`s0plL7Bw)W7rsK1hTToReDZ}t3fBBg+iFpV$Z)|WF`LGU7CrM)6~kWkM6z2MJ+qQ?{>C@$o#Q5?krX`Sb_kPTS?;pBLOx|=68G|jT(=aSSZwzaDG1{x9(@SbnL<Fj59R?z5MCTzgj*q<8L}|GS<~Ty_kdq(j?O7hsUK^WRj@+6<Yr(*cH_zt@a3dg6|?OrvU!u@=Uy$5n#5<HkoT8=nC_F_Nugg4w_lKGgv~C#5;s(=cL4>oKFGSVA7AVmLxyE@eiCDAs&XYD>hr&g;T{>cYTI==FQ_Q{lDXa*jfG7s@CWrPCa~`751dJvCk%A6!^b1js9ieX0BI#uH4GPzj#z+2=ZBD!96D+S<}Xrqj@7&~5Az&y-p0Mi*+KBePH`aU2F-imzwV)*Z}&6O0(emJ+SoPXR4L@02In!B1TFNmkSbde9~CLZ9G{My?6Q1J5Wk;Szq2$1xr75g4G>CeJT*(A(OYgSk@2Rss3<LV;(`nB4kkX|G9kowIsr$hh8WW-qa(qjDU4_2&-t@0dk#@x9yyD*1+PL(NDPn$CYJ=nsC(&1Zoed->`A0D0p;m^hmQ5@Ml}E&#2^d6YS!21P*fj5Dy>~u2=|_t^MDcEIGFN$I?ep0G`4ij-AcFUmMPi8Pr>CFi8S{9KGq+@!cE0n;hw70)ZE{@R<yXu1G&vf*2ZK>TP(~>UE)_DjiNO{ozjmkW?qYq5FTwc5f!XWWJFDeU^jt`U3f9xvZe}oY+EB0oz(&-M&RR4h2rS+I-XlbYl2-iydR;S+aE~SMFhbH=XX>=a?2p(O68%dM9a8(j%J%uw;H$$PcS&^fLvON$@7(Ww)eC%!bJAt3mPRl;N(MP0S$d7&G`F^`Wq{1-lVRblZdanC*oIVHnyTdY2c<eej!?@I`WeJOIW(hcD;u`5KPd^+u)6OdnWNE8S5<NevPNA$%B*e%-^HU5dWkURD6<BKM0YA*a0`#hI*3R5>w5{Rf(cP8TLKdSL?Bn2_dz&d4`nq5T!@dH02G?TwOC<S_3c(8+QI#s_4<g1F(9WCJ^+!Ip%}kF@65nYMh|4-OT|nbjAn&EA9;~Y^rcOIelU}>rVJ&Jg?Qe7pCDRXH*=#$xaC81{y+N@pQaac!AVX8h<0zg8M4iYW6jf+LBFi#Stm)+t45J;G5KYYQBiT;1LKA62!wMljIr40)Zib2^V|znCGZUuh(blV(|dINcM$N4E&4<$0N!;@1j1eo*^<=bhfj)mKc4qKoGy^5edXm!Fc=zsmrwinF2~IDDqxUo2U;09@ZS*NFOwTqZ#%YcOOv<({l7VYuhmrl0Io}MvP4iD!*o_MqgMt{B^AqHuIUvA=n`hZA`Z4(-n#4e4ARvPb$oH=Xp18!h&`$YUu2SB+$2y^hX!q>Zh3${(v$S@#fXc70;vkU&#~viKB$=A-W8X?HOr5e(htHijT<7*IL~&en)ULWF!Siwws+ye9Ax<hRvVebJ*+!TAG=L6?}xM=Y_{IXlndpNUOdPLr_ws%Yxowg|I<pWk@lWR6;j6b*`s{2{y-X&pZcTTbZaNin2q69aa<_o4LBvgKhKAV(52i%sYw!#hbVl!_uoqKYNP-!cH5q0@*a+a(o|1$lRdY=d4nnW&0g#Vr?r%;?7q?O9m64Lh~|B%M7*{<rc6X;m>r6rv>;lyUN_BU3Vp?Wx99bz8P(D>rAn1Waj$#aj6HQ1&io*Hd^5TMncff>NaHe%vipX21bH)U|#3vKWF$s+yw9+?gJqWQ_S&8|FTl7*_{b!^XM?QbHtupv=0B~vs`QFyd6~|`~eB0Hl=VI%XkwOmAHsWqY7gK_&`G_D)9Ra6Apne6kFE0G6LxOgrv+d)bFvxWHb2vLY8ks_6f-Vmk=-p5{it?)B?1^BEU+)jd)gQ5mfi>8hmgpHhrgrS8?%7>*#Vl5us{+Zrt)-C847l974umY|Nri-PCEz=vzDG^oZto%M#zzA7zZ?L?&QcJFzAfLq7YMXgo`g)Ys?OgoC)+X|IkZD^CKOc$EC@?LLhj##W;<p75|sxMqcg0@=X$bhAdiK&T}i>dZ=~>wpG87OE}5C7;+QsGb|7hq<5J0*nEoJOK&Pwzob>E_(kxZ{Dp;@`@15fc9Jf*CCaTXuSY4JFX%1f|PaKg_d~CkF$R9Ng!sbGeP=*^H_r^;Wv@QIs2MGgZz_otox<oOs<Lmx^j+TJP7fb>Zj(zu5-*ud!Z|oCW0iJ69|0KfD1dk@}&duk3h2EjB0%XQ3^5AlA@xHVz_bZ)>V`&VtG%`8R(Qop`(VbzO(yym8sS%HxW`?D3#(Oy_7~tkf>bM*Se`D=EkJ=XHCG1%DZIE#QW-(b}I-n;SyI+*{2@BIA|k=#EGQrf^QB!3;}mJlr3IZQLb|h21k$et8?dgRq7~wx3Go@DigfG^babMqcMI4BcW;oS;nPjhAz0G6-i*I6}tph$G^Prbc4r`3a&c!S_lc`=%0cS&l;td4{`C@2@MK~tYyWrz597n%zCK68Y62KM$au%^SGjB&s-oa{}wvslAZc}gYJtM$?U#*bbK<mk&`9+G%NqIMu*9_o$D>rvDqaQHYrS~M@{@69<oJBF`FSW(oK&P>Ov*}PLGja$dJ*vs0rmY`G0Vguwiv4W9;?PMKn{khl~x4Vbbs^|4CFyT>VC*GY0hn#BGz!cq2^lM2?1=@Z2*vV|e&PB51mB_^em|s!!->=#yzVsseiYYoJ5s5<HI{W1#=#4_(ot>9E+Ra)a<vL>+*^Ka#S`ofoY7u-|Kwl(X=KwdK0%!li9WT4RRp|6cqyI=;(FG_$6rlQQDnq?_rxMlEICnVtRadz@>~+&0n9NKeWeqCqZ^{45VK=%kr}r12@)`$oFeT_jZd4W$Jo>0jKADY9D9YYncnlDB0=aOGKYoXWTJreTW8RV-!{+>nwW>3g#qi1#9cbeK^YPZFw}9;!$&isN#eQtnS4jQ%O!n6jLO!)*SxbL}!j4u5aCD52MVz}V00<OJ(sz;4MJLg^z_A93oq<(eg=S#*RiQ5lHEZUMF#_gtIRmQoGC<tNO3eSUOx`49%j5(vig@l8;uv}z<K9_79OtIKqa`ccLE)KbH8JM<G$1Ax%-UcuABzZK7V0{SXn=zW&R&W2{ym)$)lybl|?n7iRavfs{xu=#v1Im|9^99ZbSnMneWdwx*Q>CKn}?2d2J&0#Kz9!`xlXe2oXjfa~)SyZx;=!87X5i3&-6PQa6=Vd;Hq-ETg52+$!NPO0P_k-CIHI#UftH%*?`b`MgALTTWP*2eyt{5{sCG+a6sCD8$Rb#TLpqO)(@`+sx{Z@|zbh7p9XM1<vPd6ei@4K|Aa({hL7X9Z#RX)r?bdIgQjy?pFIPXqJ+>2CrnR}H<mhDgv4TIWC_{?6M6@x1Ct0TP*<bd!hv-IyG?IPAw%fT5=dObUVO7FuyvKz|o_~54Q?!v<+L`LG%3VY`KGdk4I%Zo=4_|i3XkPWX!#%T{e_f@P)i29(6f#bBdGG4=xJ%b`o9B`TFT~1@;%Ly5Op|95mEk&K$>%G_nkxwzW4!u`r;g_I0gjd#H@M;c<4CAgqjtHU=(dW-`{O!KD9zBB-XV2)wpB5h<0K+IKqyr3YOx5k=PDhGaeF0#4JgKe@g$dk-0%fqLILADcVoLFK_Z#2%s9K7XlBq|nJ;y<43ALUDUO(N9==q3PhJ=465N4@tXSx846qJ)g8unB)T=2-^Us(Gzt2tom>^JZzJd|AiYF~mt3@%EUcYqr+MtWXjog?B8IHDp}5F4PyE_yA*(sAn7p8!PLhMe=35j^oSGD!c85S$6cgWE2J76z&U{<HtdtGN~tIO#xwihj1V@28hg;Ku_u@Xh3Ku44Ce9D!B;V&-#ZZs+X%#)EGmgTS6qt$&_n9TbBY<A`0%5v!SJ3H_ZC`w^yXl#MvG((+cH;KyKEFi~s^9wojAFE1okEt+_!aIrxi<XNrYCI@a(%4A4IUh#-h?M%A;S=YO(vFI0oa2zJD5QOPEptr3(Ng<rBoA^Bmlhr}$!NSf*ra+b*ft=;GhD1@F&H>?w&nzwZ*|&I#52X9q2*Wx|^RduLcrMZ&0)xZ=SH3HN8#-RnK<v=Yt$Hv#5UURx>r^KL5qzcgarz)+lc>`cp)DUD7V=iCS)hM~t?)g1dqgj07^HoqMSMH5rP4ltxpBEU210VoJ1J1Jh<3y%ZxLJitIv0W^Jpwrz4?nyg<127Td_+Y1F?qLX#MO3C%8U@hvSxNfqmg^k(>+V=zw$#ViSSZMbQ<t<DpLN>qI{gEzx^A0#rIIrlu3xmEwpB6K`y33<LXV;r0#mTeue8`N6Ag)#8JVdQa<v%&inSR*X8BLSA?u=R_6EH#H5Pe+CGEh&30szf1Y!|0s^h6hkxb_bL-ro>TZm2{Q_KGzbsmuK9pp-2TeSw|EI@ig2OjC5=kDPgp)~UJzcY3Kp9ek!r>CmfmtXrX)<DEeCB`VKfL*JNw8kc*clSi|*=M;<8&70xDoeSL8rU6i+s(M=MiNO|Kl)^ir7BQ#RR~h(Q<pCYso;{(~OQztBUHH5MOe#2iXb409tBcOs#}`3xmfDeXuC$D8^C@l&-doF@T=)B}H-O})+wOl8254mWUT#XSE9Z5*<zy|o+_KdUUth_r2~4+llIc@|I$L=Q@frW~*C%|vbmB?x;_)xLkl%_mA9`|Lyv-~B7TA;NvA>8bFmxsp4_2)gn#JPMAfGb>ggYy?5pa#u-zI%S(N?tVA?sce7oCT1f2&AS$^VMoiIg(;$cAe)4mK}bT^=hb^5#?4G7NQT)>LG5j24;=)BC7JfcWA9_#HNB=I*v6r%V@n;&powMfcnk5v;Qw#&F-t_^cvS&gp*vKNx++GBz`$yG#qcsG6SbkGVPNJ1L0K!B)B+sl8{=i-o+G8*^R|`%*w!s@udLhFy?SGL#~yV)g{|1SsP%UbzMhUD=lUoEkCRHdVS5m%#(t=IrPkc=te3ydTtcD}$jSgqQfzK1RmF+Ema{1zYyWu0waK=u&^$kFaQFl{b$n}+J2WYypQi|n@ls7QgTy{}$JZbI9k6cy@lEojEQj)|9Qk1;;yN-5J4z7*?f&P53Ir0!;cP}>lt0auFEx`#K$85|Ono#ue$Gc6{)box3sASHv0I9WFB18uLg7G*SbZz4N(C)uG4~v|3d?Dpq}VL<KP716l<HAo0xPYy_8XrUf?MHap1Wx^mYj}l4XWadgC$feoiJxZ7-iz&7SfQ!fYYT`Qz-B$Rt}-npDCtj5BBr`H3h8A#!u;Nj_x*`Q62qs<bg-}{+}-&Mr~ZM1W3fGIM{(_kW-E!e*tljX94Wnlbos1XW}Z6!%|f=pgDNqFMh8cTw}pz>B<EgyNg7mZrG=uU>T^{W?y7}9;%JejV5Sb+(u6R3__IHf7Y=@(!6@tfJl-UY?%g7&})WX1xFlXXm=`9MoPFC8(JY>kPRA$T0jIPhQyMh7lrT~{D%lg6BEWEB!L3J+uB00tX>Rk3URBSBC-qDP+3NLWH`2p>jIbp$}S^Gx}%_iyNY&z^?1SF+p}dDG}By=*l?_~R2K2jQtcV`|Fx^{it(Ec470@Abi`<#fy8Rt)Db#P`GQy`3i|+{frEcSCh48ts3#J7bBG@Qw7gaqqn&Am#~o)jnhliV!Q#Yw$~QcI6~3?jV%G}SB6@jh2T2WoyVe4Az$zHaW!UZynJ=ETJ?@kDBiNp%aalZ2DZNF*!E)CN8lhqga}A7g4C8`*vN7J+8sk`1zT9z|qM_@_!3o>!$_AktNMO813bkfb$>`iFfvbut4bcwI#hbkO4Prit%LnWL9RAh+>u#RGZU~X9{Ur@(gcg~GdPZyca!nJ7*1{IM5pGN6#0Ku%0Ub<LP6mDR+&rjOIT<4%7IMW}AbE42rlA4u2}1HcWD&@=;8H=zf5pEk!&;BcAFbzNu_?x=mq^WDD#uh|0jAL?d`eAu0+zSt?cZ)LX?~)UCM&sM^Oh<B$07>>n7|7{S)RgSU<Ru30ix^cKWF&M_MIu`Jl}*&>-c3%6AwwoG(tE^IpC6#kba8dKx#Jce!vS6S3nxI%os(VHXSOsErBz>_txc?SS4d`m<lkO>%%Pvh=+10BjP)h5Ax&v+##LENKxa~CEEn8&tY1K(_?#u@P?$TlYd>En$*tk)o2NU0Ue><5X!pP0zh?RntG~rdn<;;N=&D)C*R6EI1D!`VVKJ;7@>}vd@*9S)fT>pZPP1Fxa5E&+>hd)N01FxdA@Kvo}HkIq_kQexF;tQiiBrT0$`1^aH_sc<>191jEv}|gqyRA*576S@ueCnykV-sK>V!IpzX+bMY?oKkZ0AeJ@rXQk4%+rGcAyZ=?wNtiE%^*Xq$dCm>D`?ZF2H-P7~p^tU5!`bCTVo>}rRsL&|k!z+eHB&&uo~0V_TD$pd(+#YF{r0xWyZ0(=pM0g6zhr6&2zuS?GH%QRJ)dVO(FDn)6NFjqs>xEVi&DVo^A7Dz~er0*m%*8L;qV&i`T>#Ad`;e*~NF29CtQo93P#BUWq3JbK|Q8=kvN}@D&ltML{B+jASKaC~j%2ApZH4H9K!(O=)Lk4I`Jxe9U+DJG;PQa)N8yu5!2R&pkr>ty-mWo?t7y7h;xxJGO(1Z+y&SWEE*u*EvXGgX@fofdCj+9$9mlNb-&M2D0Y7h4)DRCI1pZ%Cz*iHir5!gK!kY(4OKzUVboJ>%^hXj)m0u;F4$`s1PVAxo3@UfWo`n&BIB}}sm?UItVfZ=h)MKd1AtE}tm^&{Ga@R3r}HhA`ATFnr3I%Tl1R{az<2u$LDV$K(KUhs0c0!1vl&kt|`xE;y;A_RtV&Ie^|oev+ZNSHZBUgC`c`v-P_Aq9{RO5@MVkz-h=d_z8&E?`wyu;2V`t5X+dC*RLM@*p)?uV7tz61yXZ8~uRR|LnB%AJcl)3>7vIuZ3LnFenOaL(A!zBVX`__J%L?jV94@Yc|ogy2#b4yYa+rgifu84xi(u^yzw<WL7;!5pLboP%d1-pdVfP*iy%MmktT!dToU7QbWKr=7un~w~Pvr($nm>LNI77&6EmhRn8@UlVjCW9v~^j&+%JVN3m(Fb(a{*Ca8k#UoqcGeKbbd<|sbNW`o^XCUypUO@vi5C6&z9b5nEZQA+FYekVai7m~ab3GkwMM8r;-ZVDUqApgqld)awV%PYCdFIZZDwL9)Sy4kWqekLm+VnbOKB=rumzBGyDA`|1HP>pc|ZiSFOaR`r2RgBN%8rZvFkruU~Z@tiDgjNYj_I&!I#9hCLXf{WJhyno~sCO`HoRWNc<BzE}FX))&DgDw#G4J0}qn`LPmIRD42?luvcLOsqSk!UTzE}uB13FJCJwFyP7r$v=X=2oSGZCO~PLBz1(qaCx70xhi7h%>B@W3;ke}H`0E}9?#Ho<B^^5g|F1nS(lW4~yQI*6uvfvVUqf$mOtg|hwAN8$@`N*B@7vN(;0Lou0KC@LK}ENhsjauX3AFF_lpt%-ktTwY>T23xg@r?-r^exG&D*8A!@j%o1=BN4-m8Ji({X`t|s!30i=W8+or*Aw>`fyS@`No+=J-G&d@NB>}+7hlA@iiEB01FHo7E%0bQUg%|;YQwgb0m37IYfm74j!cxpPE)?|tFuCbN_-l`pjaEmP&owNJxexk=YXY=!&VGQ_NJ9bV*^DDA&w56ikN7~9MS!Jtf3o6b&<)^RtR-7{r9R1K)5Dq)lLQ&)(8SXgo!l{?5+}()}s=vq!O01&9_*OF{2R#O0*#*)g@&;;6(e0G|difqXu0uE9&n+Dc&WTiRE(o(np#eWXUbB@%F~2Goh5j*&P-RdTVJnHE5SWL^=WX@~1Tbw>td)2Rqvj2@hfDaT0q6gi9#XTQ|iwRD5g_i|+DSNhbEn-cm{_Wg_W5suH0~|9`23odB8un*ccHDML8Yn_im~|8$>{2I=*0)XdHS;C)f}Q|;9qX)*xv<Ikx5r3xApwymcERJQk1cZE?JXJf$u#-MtAF^aBo!ROOAYrRy~>YTUgWI05LT({~!_efkUsBTUD%6_^a@6@;YnS8QP_`WZ-H40AvP*_-WFN3coda_iN=|xe?L09`XO;Ng%_X)>xaJ2`QD+4H`Hc=9hXgG0Cex`JKCM0c0#66pd#PckR?Q~d|@FXI~Wpr?)DObq9;Q?{8zOHj)S^b@#+OKiZ!Q2a_c4mBMJv2HjnbM!pVBmBaO3nj=AtjMGO)+_vKDvysi|O8q&5DiAJ?z5VNRf!Ef5`Utwd6Q&<bljUp&m#1`c9gqgf@4Lyygwfk`?zMnwdvY7y@ousrKpln6aMwR+oQV8vng*=C!5e7}r{N{jUGs9;6ZLo4XEQ>>97>lj{8O?CYO};pU}Zb^Q6u1_%%mG6GlvvB`Rb77Mn}V*LWE1d`mdP17y(c03X!y~|<0hKMPiB2><ghqZ1L*YMM5^+r5`xs^H|_~Rln<0MBVC(W3H_|DwI9k)%BkMo8$w`;MrsKD_?F+T3jL(;!l6mPBv5S*zr8JTJU)wkxMI&Tnbdqrwp#9PB$cm1ky?(YAs-<4q7G5*Zd|Bg1(TJ2bRuDR#?Qj0>~;QL)*jAbrs?X=p8i(JhX+@H&ySzevHhl+^}dLJZ6g=(6L4T!VV&tuYE5?b$vG2OSm9B4KUO#J<{7SiVY174kjgV0|jK40GvoYDKB)9v`)Fk^z~HAA*vtunZ+1CGzAbi3ASKmmgw01ONVg`@(?U@{g0#E{?z)Bp?Bi_-*$z!6DB4iQHNU;qFB01{9D6Fsr9eS9X~(2);wN4-586X#IEdTuWZiwbP4eSm^=YL4oy`PtQ<ve7;o8q-ITYQ@EL8-oDu0#n<$XI_^HTr=Z@^rc|LqKA5&@9X_EQ9-KvGkt&|Hq&UWy@4Z)y8v!22Ny{FEIX$@wcK(giFj`bcHmAx6;8-8uv@XAGf1`+<jMhJKFN@`_&6iRc!q7(mF#A#+?sSu0!?YjC`yN1T+_wQ1=jKT2quh~`7#<_P$6{SCzzfl2sn9QINB=uDSF@V2ZD~M<4T+}7%pwkw6XrMH918>=8a*KJWp+p3{z|WmW+q7h{h{ZYP5ms1}b~D+|@!7h8lE%>SdV_asBjK9hGYY+M7+dbP4YpK>es?zw%dafuMdRW~?CtL;|Y8U0U1ImrNKK&{Xn31llL=YVMwOJbZNUkpqYQ%hbix&I#|n9Ct`|WYi4~$+WV;L$Fixs^aO&hRtjl?8;P$e5`Fna^){fJw$`clss@{`2R>Zk^(x1s?ibyH$y4@$!bwnbu^Y-Mv|_%N#pf@GfMr7ivWdKZL_jsCH>?zmq&1*-xcUdY=3?V!xKIMXEHzBffgT|sWArTy&RuX1Jty3i+~|vfx;Ktq4tfa;z@>nJj3G}hs)>1=TG?`-QMMhB}OeRu}6{k*PR(JqX2D@W*VMTFJQky9j5z$VOrG*aSK`PBHsk02`27h@@7jso-RI=kcp-ql0qvIrj?n*Ubw92hLUn=9*P1|RBvuX2@xfg^|fF!r!NR;K1$M#b3zBB`D;<WL_ji0-D4j#V~0Xpb!?z!d-lqi5FLd`SZ9tW71u3fFi#@3bXPiW4C%e=s$?=9H-?*u2-gd;e}-|?#mU{SAj^D%pGFYfF5AB>QHv_>$uBoWP)MvA^LIt@9&42mK<)&ZhVG7~J!zBS(r+tofGVM*_*S>bCP6bvThOQV{u2x;OhhtL=YhyN2MB3`Q*irK9e}kL18tg>CQbB(BPZBFKiQGLRtLPazu0{y^-1-*LcH(^1GKCYzAh_S1wD8ti1r$ACP6$UErKD_HXuE58CVi`5?o+64jw|Joz0nzi|d;Xq4!EP1{HutW_y_|UD(O8FZLSl&E^3&CRARM`UqV7JO)u+fGB)%D<LeF&7R?3pdIZ?6?`L_^bW;Kq)&zxm}Q(yDJ_Pz*X|JJcpVi;PfWa0JM!?zf!rSdDke^q6V-7&OiR2G3k0quu3Vkby!iv8Gr58S1Uw3=h7m+et!Tst+1i|hiA;d?+?CcIwOh=pd69u*GsqLZ_K{{`=|>+@V4EEi55!>Y&GCS3d4goHwv!{%_{_riZ?S?GY$qrk>@1XFF=YsD1zaXaPiVrsfeN@WJzqW}MxNh+6L#$1DKHTX{++Xx!+g)|pP%INu2p-x+^6S8o0zKdfLQc)w~9Hjn!;|bt5g3!5ko9M6O3YRUdCo7<H3{>X$~8pYQ+#(Jo{I$B<$+aHTD@tl8E9Se4$i_lBK@>v)EC~#DTcpVFH0*@N@$@v~hA=Vfs(AM<eS;J8>3@J?X^O3)v4}pcEPL6W|(rTg!6f2v}xWI{D^=nAfpFVg8cUd;}s>c!X*gDEO2ay-}Z3Pmb-V@p?-m;>XJG)&Ir?*NI)NoeRBmX(-IMbuRL>k+oY5_Iek_9{Wz$*94~mP;m9@5NpvkVagznh!%v&P9zeua+ZhIU{Uj~>;_nVfytN{8Q>D&mDc3R1$?0Qm>_DB?Hv(T@7vy<Fbq!oF+@fq;hJ;ve#G@Ck(hTjjTD)JnX%u*6Mtq)R5;JoqC!^Qa~@}n1jNijg+PwkY!@LaDt-@?B#woRE?8s-;hS|Em^xijLnrV9x+{_zc$sWG-s(aLxBx>(_xV6WDq+9{r>q#bSlFODSf7r5RA9+q0-Z0)B{bJ=T#?gO8n@#x!EaOvn5Y8xDz^%Ye`sNKtWF<xaD7KnfkiYczI>Qnk-sfH(q!-<v`gknzfNBv0IVJ=yWnj-A;lX$_l%EP-tqYD5i|O_*n$<dMVLO4a3D@<ONg=j8)`*HpIKIAQEklgpJs2*3Uy&WHbJY)?nX9c+$qxn)1GOoblEL}Oh&qI>eE|cQGKS6akFI;894K|R3Kn}OAUaV{7(PCLbD-cGg8}b`W)QT9GuB4U)J=Z2`pnU!3kjjlbtaI5dsbk<F~mOdCZwgpSLI_WYy~@G#5i~i$^Ed(l5KEimU$wi2jneq)yIOE+uyE6Qf|ol+54Hd6PZAaRFeWf?org8;fGcdj6V-06<A2{%e6IR2Qh&Rk9#{WdZ1)sNM(Ed^YWRDxK%8Td}JnnntO90Ckv-5D|@8n{6!``R$L)q)Uf3U|=p9tL0RG$r;>8A|=1fGg{ZOO0Z6|c|!Jxgh3YMmT?9VEXkEkG<QXW;t1p_KU<OTYzl4XX!bf;W+6>VhCceS5XZ3Um$jqW1cz_LH`JlM;}z3J4%0Ji!4G$w9NmyU*Ei=jz(7umgC2u=d<484pe91GWVbR?!2$!M&fw(&Zz2h<P5>-CW{WcW0NnIfTzpmzy#`0Q^L91BfXco_tKhAAJx=-4Ln#D^dlmzV5}Ap8XG`|=^jvvp2NnjYAP4Z$I>biR!~6LC)~r-O7&bs(_|J&8q1HE_?mNLs>)di;icOl57kZc&Ih;Ci(6-<NP=O(rw^5O9Us7tpm*W=DDu&oDr&mG?v<!^z10rT`d+Lc+sPyChz%!w4b^Hl)xabuu<m8GO<pSJ(9~(KFK<s*)`h5^@j~IlFkX796aK9YCy54lYrSNIdr8^K1WQ)qDE*3&Bs#SXy?Z2}8U(C;qKJo`Z`JpE)<TjaN<`4?19l-LsfCwX5$@>TaaF98<_P_dr-<gi{aKaGNLX%dGTn42@a!RYjjzVn&;Y@mxjp&bc)V2S}RK0O<Y8RB4wb*WVD7R~tt7dTc<!^O4uXun5&g-XUcjTtgg@qbgR}{kaqr$Ffv|{Y3{GJjSruUlBX!j$oy%Dmxpu7f{kOd;H-(1UJE{|Z6@+Y(oGz)(ZhSZIih=OtMR!|JBEG5*!h*kJuETpCYgd50L#RU+o-?cJaDL@-jxkHKohf!@$bt6}XlzytFdAHwr&6jo(H9eeo3UMEoZ`U4~mha`$l#7~Fi#_fIdn*S6L%#Q|e0jwiv$gIo`$jXClInldsfw(}rtL2!72hzZ>#<?byf#DMorkCS3O3yC85g+<t+UY!1D^Ajd2`H#0n%Flu1fEGP;xX3#w5t-^k7M|_7S(!K)1i_i>ao(y_GTsjiCZ2$%Me`m~qpNIh%_ggW6uxDxcV?$4}Pt&_cD-G!#Vf?UTXuSeS#_VjgRHBU$JyajRp(Qf_*LIjoNg_pB!NdPu{@gU$7GF5OLtD0$%>$i5z=Q7PA|RpC0_(>&s5^z@LC<w)@CpFOzjPsQvgU8-1lZ>M1)cD%~Lm5Nq51G$CRy59IwI-dGgD<B)rj{UP}3a`ut?^^|%Ly%4`zSXo#`0Ru+yRNG1q>BLeoxW+qfijY4j+5{T%0qb&sgAUH+-r==XjWbghC==A1yD=MIohoNs@ZMp5wcXWy{7fNSIET530ONQhg_{{f#F=&oS-3OB<nV?<#~93YQ$clyrHA+26zD3HD5y@d-A!g$m7$ET|<Ozfiycf$Bz>Ma@W=^JESm-wFvyVZ3;}cm`C#qwb{#U&pNMNE6fFMH8bTe4E=B;%chNJng8%s2ee6<taWg#M(M^`;k((IM!n+rH!<bv?7toBM6tk)gSsxys6j+j!D|=!9>r*9ZaL0KNG4y_QBBxKGx342kn>5h;zItHHP@ST>_yZQ9=0D>>>i+^$6r_SHR47Xpt`C$Ctp8!PY?W}o@$Ao=lV94<ZpR$tbt;B5o{)6mi(oA-Z?%BMEvI$q$)%W`}*ei6s%z&Z<|g-Pj!{y!GE2wq(~V4gp%)gH&)O$hOGPbS&`b*7an<Y$ae5;r`YVqG>>xXKqeckqxa>FVvJ<1H?Fe!6`UQU8WG0BR~RifKC2B!CSb++b(A#t^QIqlPmDGj$=!Kh;)y0tFoFv#VzR^zFJod4^mHDe;FX72%GJBYeyadp#4*bYMkbThBQiOJlxA5w<i(O_JmvgpS7sz}QP<rFD^-Vf$qn;xoTRhh8>2Lyaeg5xy(N*fU;GIWB1!t-^zc#a1a8T4NynT}a`tcQ<a12f-=B6X`M6Q2h4q%qyL#<n8&ziR7&5F=Wq4_$g$lV?fz?85gK6HM-sTy>U10z^YOeH~hXep%JsPBe<3v8LK~`e?rq(6teMdEWI+@}7Pt?O<ZHNE0aDtNuU^yTEgGG!q<<L9Pee39AG!HkMiI`ZZzfjl(X^4;*5l_x-t#^1qTUl4jxmQhW<Xkm%`S2sA`}-QHqG_uG5v|vjI_qm9CY9m|p992aa!rIj0Rq04OSH@|CX2oXy>jqT{gLOHoP6(KkxK!9c*V=OVYC!bx{_%6&L|!H&~G^)Ueqc<TTbu&v3Kjhje~@O@sl&5E10~AKLl^H%S1%51PR+VX1j0bp<#~R8gTQNmkI{C17l~H*@6adt5jxp3e@4Km1#>+WY8#0Dh1T8FhS^i@0@FjiG4FEn{IO|ei(CtyvnBvr6F<W{$H)uQ9T?l4RJWJFHHnwlBj)fp^3<tkT^*JDNCUzzQja}B6S9)<QGAYR-fpa#l7X}A`>#(h?t70wrnh_PHM(6>0rJ>WEu4ql6Qv>#k2Vt-3p>a5($FKOVj`S*0r;E<za8oqK5vPJ5{j0_jLlxoGw+wMCuk2-iHTGxXwIEk<O7N%)T}J*zdB-Bhw&Oz#KeR$f_hrKG|D<Z5&O7I^@4kv@l9NXhX66$#_|v(Me{22s_B#eWzvFrgEAz`fGHR9ufB<hgUZgQNpuXV;m<JllZ?|ON@|LGOzU=*m5c+&p2<0@N`zY8PSfBOS5=W7c5gq%MoqOf7B&fO~2juW-v8s3^&mVrvZ9gQ+e1nYSRy?^-6(R#MdqG%A$dUj48&3C26$XUpd%^yAzS%8mh1zN-GosrCY%!PX9u(<cgs-A!@o#g3_{;R&bAIwB*z^`5jsFk)(Ao?!p>0Ib7rfCM!-*;Ya}R7TLXWqL>o!q6;rx(0@O>=Nmi6eNBDBoTjb$XW^5<hs+}%wvh%8MCtsiT9|3Lz<Y|LeK^I`*Ub%33s7_M<53}5emm!NAx9}KuOWWikbUwlV&@Yx93En-`K9d{At{=SpKujzFpFB|owFPyFvN>MSykO_wnXoOdb%%68^^U%!ABF3&j;@|Zm7qMF#>Q~1`8A-UChpJ_rU?5Z?c9K?2Ab_OaJRf_DmllPz0*#a)|oNf2joN?6Tah+h_c(fuK8Kzm4gFMJ!XYbk^Q31zyOKUKu8X?5(^26rr-v9Li?gt~L3x!=-LB!PbFO*VoqYWr(A`hogWsm<FRaq*uKuz{-LCt}DZc=y*1SfFNzclS{Pv*9-c8cT%18PoxYcbYUlIezr?-4M4lBr-MJ62lp`d_J<LGoz6~;hULpRKSEDLkoI2?AnQyi2AOdB2U~59MYf4iNyuiMl|l~>A^J#cX|XK+Ml3M1ZG3z9eXOV9T&@(d34n2p0s4zml<=XMRj&cl_mhBjD52OyD)L>8;oOtvTh%^5RoN}Q$tS?4dy0|Mj{{+E_2bZPb2x*Gf8C%kqz|g}?Q0PmSxwgEfpV&88SHhq=^$NK2sk6K8yEh_n`*rug=y%JP(6<mkac1>fDSySqqCD03Y0Z-bK`HZ90`mjm-zAi8RM)iwtFadHev#tV3^?^@Uosy?t#yq<cB<Rq|HWGLoN+@`Jw{0dL~PvhO+3eF^0XqonR+&7{q#Z@%}DJECACyaa$IF!fORqIe}r%!Im-QU#N2LXXtFYJ!kp@nDC-<a2pYRegHL{yR>qQ^8rUa6@iv=g6_!@;mJ`_y6|zN=V^oAq8jG&LPb2@$@|o9Zg|Dv9uto;TSi-OB+rup*>)3H>d8;&DOYQ!Sve5S`50#Ew9(D#9u8QvYZeRB3UW0c2=yOeFp^7E9drxJ-i*pS5_{MTQr$!1&}L~Cjy)9PwA<{q3dS3>cBcMypoxDcs$-cq;2kkHq~+w8-Bm>31D4lK-AN#{%Uf+Ih~vJZ@quohfS}G(>6vxX*C3V--9_94A?;vJRAM;!#Hr9y@B`|_>-u5!tfo!F9+vD7|M$q6Ih{6`N9UVr(sEV$D2cDN6J^0+j+WruyD^6sLF>i)!-|Qm3EH{Q;-wfTCyh>VMw#*aM5HvkoniX3tnKhvNe?t7eIcx><yJ&-3(_1Eb{pE|9(y$q3TIp`;`SrbFyU0589%mxFKHm9wzp_(7JwTyLS%X+p5E=>UjC>&Cg^)NeoTPjT1Gz+V5^wN9PjV?dYDisf`O#gTI>A$8d&2P_H*vB6vzs^$2qJmIf#plTs}edc-Eebf#ebcQ@yzBOV#36-k@yHJo*BjOF;5!P`-8h;;RL09_?Pvc-Nb!GgvQ^Qp7?}yGq#-Yl`#iK}@B$&qk?~8L~@wi23FL6SSOCJ9sEh=H3371QFw2!2<>(*1!*0D?U-aq%lEaS_&_51vzapo)AkpUPaCoFQrdU0l+hJH9JW=YUN@^i5Ef%3-DHRw#t2H<_T1s?E>J4#JDMLi!_$K6W7Yj72cPa$?xH8Q4@A`aF-fC6yVYjgB5GrCFp{e|4GvnHx)|I(fc<Pcf<~B7sj$PYE^UN6>!rsll72xKd}O<r-<q{Dn=`MfD_FADss9>e~ns1Q<<;&$HAfw0h4LRWksQ7MSvI|a=(Si)tF09MzJ;ui^Vl&uDBGl#mzT8ox@2$`+sb(P8#8>)|e!IG+c{rA9^K3?t5*~utq!er8pHy25fHuz?4uJRvFP&CUFZhc9``%SAE*I@t=6+`jeQ+6V+&34S?B~mi$#?5=Y)jtVms04Sf@7p2$Uo_I8Dw_?6ORNjmWv5uBT#kfi*}mMz}&r^ch%EIRe}rPJ%K2ZagzM;z>(@l<+fJdGUV#7>>G^(QsE9&=hg?5MR2)(47l7DVylT&j;&*vbr6H4_`5<+7=2!66*9-GhFKaur4t;3&y+-zfSb&Zy@IbQ=OwrsRiq;b5CXa&5z3^U(Nl!ba3ggz4rvioq^&k^P=tTdB&OAUO9e?&qd~gzrcC(g-dZNc+3w0fTpq2*I4Fx2Y-mS1|XTP@ibJttp|c4FfJvbaW|UES#MX?QBxpXCIJR4S?t)l4^%c+t{}0kWRXIPldZ^1>b}+ip*PCMWx~S&~gg13nYHd&1dh@GHO?AEak-z0Q-f|8#7#BFSxgMh2rGTmnX<=yX%Q9tUF@l|H4V%+R&6RPoj+<hk;T7xyQ}o!`A?j?Ik&B_<Vww<%qR9%Gl#|7_E)meyfi~smro)Nk_KkWMs_|``J4&-YZ(3zXfxjlU~2*#^?@3DDU-JT}S%R`bi6}tK#=W4%iw%83}^$;#q#Ves<JGp7dwQ1v+J$W*t?CeD1OBkD?G_Nml>bTRVW*)wML3YDn?sQbY;9%!{7t<EtyPRm<SWJe(0Z1|+xF$a5+cjDQggU+O5zt4;dZM6foxP_?ppVqR8Mdmi^ZP*3>I>`iviLeKevB$kqoQI?l!D)0o%2qDx#lwlx{G3IVWJc&I^axXj-xV=D)&_?BJ^i)BKA=Xl2nhk|2Y~Tnf{)b}l==FR_;Nv);ezFVW(om@(K$7e>>BvR42*O@u-xG;eRbfAxgvxWt%5sU4j!s2}GPG?!NetC-^&LxN_^RIRIwDnItl=*3%D2K8cQh|;N>j{Y5$QWt+vpIhyQ8~Ge_l_kY@loxfBr#b#5sbLs*q-Qbg|n*EkFdS))=CdlCU&8r*jF(Rm;t1so#dlfB7Y66_@Ec`fQXeIQASq4;8}vj{I?fe??1}<6;DcQLY9#%{K&4zQ*1v=+MT*@IX5^@XXccS|x@sg&I!q=V~%^0H${_??AC`?}yyG7=3**FFogNtU9JMJ~fSyW3<UO+Nzs)EA}!V=De~nwskc<=qD1`Pz(o#Gqvh$(YZYIUmV0Xqs#uq;8_nXd#B7rPpI&}#i|kM`(xWgbQq#Nc2SNdI~%R$w%yhl4%*35PeJGggpWooyT4#HyC8!_M6MOM{dTEeef{n*5TJ6t^Wf%hl1DA~;4>O7s)ph5ka=|D14q~xsk@Zq82;W~5=N(Dd({>U@?Lp~QrnMPAYx-xcY^QaHtrJ0aGYUtfYqL*=Qy=@=t;So^(w2eoU`A^JqJl2YFGFXn)^fLz0WP}T!d}tJ%O>uXnvEkUKCObA>MHYQZ#p<%DQif7cst4g3>wil5t%sG$nL~fYy0nIu1)v8b+7dxYrQy_?=NmE=A*>VP^S)lO8a>R1Ado6mx+2z&m3<M-(a~IW5HDiTjSyd<!<gtYsuX(d;pi%ZY?d=Q3B$3}jL$Q67_^Go2#s_3WerNE)7q*g}SS56Bj8i$;l=?g(q4hn5N$>66Lc^7Tsa{zRPQ8)C)DA4bw%@_0BTFgyNuA$=cN_b;MM``M;QVTx#0gJ~vc&5oW@aAm7E@%2K`=MK^QioWo&G&~ha+7a-=+LcFli_kp0HFC@E8{Pk=*(7TJC`v%W@d0=M_b!#?o@1-b8O$NItKsUexu!UEvHyW_m_2O@<zqeGSI9wxP4`1pK1XcPi~y_m@4hKS0ti8+$OUo%NYO!xKL!SSOLKJgmh6G^W69CwAhWB&l0*?D5_sc(Kz46p${jit1(Pd`HVGEu<6ps+3eF=8(4RZ;>*iodDUp-848onuK&C(oLQ31hMxLd9?*J$+$u8Wd)CU|Lb}5?_$?!_-dz$z`NKfJzBZ;t(cvy%Z?&~Yha=S}3O8@zp3y~p#sLi!{%fPAl?ALr}#;SJif#YPwAgIe=g_PKZ26FkMuEWZO#tN6&08WKlX=6+@qHI-Z+2&{H<ES%;#F<<#)lmgeyhbSIq?izaf(H*Si_OZh@zU=R12svG2vYJiM}yzP3Ss%oaqScZ5ma^RjHJ}Od<M9kNH!Ia5lU!HT~z0IE$ADS6~>ZpJIKAKi8G{lCfp(Ja;!FW$3e!&2t>t?3!+CTvni+~%CB2V5vBbSnl?Y*r4RxuxV_$I`Oj0V1!p&X&w(w#Bi@Qu<b?Z#zLwVW^}e~nV9)FpFzOeh5y3MAyaWVhRPS|0dD=2#&)Re*JrEk%WC}5n=%o2dAK`A&Keahnz*asB7%SZgZRwzubH4N-pHu)IM)!#p&oYuYRY6f7Ub!kc=KdE(6(BD}zj+ntb{{|Cng<s8qO8vgT&7*O6QcD<!&OSH08JAW4zR*KSo^)aSQhJvucK3n1c!bUBLuz1-n(rvSL4<xLQaUhD>bzMoa~a-TXBd{`M_WJ5sP>7**YGmTRgi<3|LBvL<BCq6B(Rnm1mBPaWTu(Yap+ilp_??SVERX^>R2m+qrssG@hYGUko{erPKR?8o)DcG%R8e%Jwu_G>#90`R=jv^~24#t#D_YMl3tYPxScLz44TA@(lmZeB31p<7;~R+e6dj*Cq6~{h4s(n)2h4bL6XPhvzAyq%u3jUVa6|yIE@h_Kc9TQ!K>!XNjW=+yl6u2}W?yvm)AnO>dD>#=t@e@Y<PTB<E>WmVq|*u=38!LutVhXH-m$ERT#)K35MgUGb>UvmkD6XtxLZ4;s*C;kL<`H@sQ&4T61}7sXZ679RRoMu?Bt18jKcT&i(<fv1GNJo}s_@qzz=NKjLg9GHa!KDrf?`y!$i^qI3`UwF@-fO7$Lk-%ipJBn}WtRSc38z8}SGQ#Ub^?9k}jWVQrBE-o!Rym_CY~6t+u?Kwj<SVr-iug2kPrdnC?%E8`H7KHYwi)ZTq(XQ}PVZxUJom{L)BIU3)|ftmJouG<8UJNbaeHR#K;I4^+{*f*Oc{lMs*^s!6TxDc@B<&<7OsgNZ-&o^2q(_w_Z5;|a2CmJOP#Mfc)r&L97Hn~q)B4SwV7Keb>=7bBDYFds6JHKtnOY!3q}&sHN##M%zywy6AzBHfyd2{fl3p^0#y1{@QvlOxG#&LWrmD8fn_~=hsAwb8v)qym(tka)-lXYd`ls2(poAjHgdWGHK0%|+fQvD@V_MT0trg11sD4mIdS~k(=9XV1rYa&*P%PKTdp3heV?x^PvtU@LJ_g5vmeXWHj6tCs5qFUB$(ZwQ6|~bu(jDH;N=GZ>i7+@H4Nw{H3ZwHp4nzyQeIi8*`h*i1iol(M)EKW;l;y@;Z5h892UIUQcsh>iY+9RV2H8`V(2uIgk_b*>e9jmmY9(iQ|CBsD?V8q|DyKY8-8k0Q$#Fn>KUs}ZxklkOxNe)c~YFZtln)Nu%!+gpH@lsgC&#Hjp1TYPM`hHwo)f#lEAY(M5M){<%!K(L@yDgamo8bnrTWxDzC7O?MgD-=K%`KYS`5wSp5SZ-{*%!1{OITy<G3-YHL^7kq~B^z0OLczy|4DEGO9fD$x}#Y~&X-j3^-JqPd}v@wjBitj|pKiCO-9&p)5D$<ph_VCAS+$#U}PA-=C3BS_?*(^$}rSxv8%qpLEaNI=uLeaQw8jyRMy*6BDZYYo~?0G_aPRuDoti<ml+CV7<FWR`F#a4n-_82<G$2LPlKomrp3Y|eZnaJe>jiEQtij+&-6Jo==VZUO0i^fGEPyhmocoti-*PIhl+#zCe>HhI&`j&!cPXqwC0dSJfZqP#dtt`AEhAXN=FRM#B?vOFbQgOK(AegQdp347L04qRq<mR(OwiilS@X2J_53AlGW%s<SBIeI*FL;rF7u@R+_k5`3~m%P5g*qse~G{M3{Yt&W$L5tWQZrNv;s?ky!kIGgzFVXOT%QadwibW&BYHhB$&Td-?zO4wpj4fLbgx{;r0~1a`qduABqiWa@-pCvvB0Wwo(o5`9YX9)$kqXu*@ro(xI=ZMKiZxZzp`y6WxMAsM|HEX`!WQIMIO2=Tc&$~bqLf4gjDM|C!`Zf&W!KOY-lqG>9b)5r4uY0`o`H$lAx6GN0U3i5*pgp*_HD%&m_7NMxeUzenPY_^-X<9vimM??6<;hZld9drfHGlsXCdNKkD}k#LT_FhWBR>$i@Z!8CX<}?FZbFK_tF#DwO!g*HL3)KLI&9^`9t~Boh-YgF~hecQA5k;Z45_s!v~owONG4DuWVS=2{ff1YNQJH(Y%P&r6$N$$Dsd~*Ko+BH8}P-Q!XngcrH~(FtojIgp&bL<Nf^wtj@GUj^tn~tJM6#(B_;0C&~3x2o6O=k1XXe;)3^r^VrUnl-Noalb5z;^)ZbOgBW|f=vxgaMSpZf`O3GUMIu|_8;{@hO%j+R{sel0qMew22(2J}E4_pI2zwQoP)*ZNur&Q?C8s`rb#so<na&4>V_1IEVTzafV|Ii3rm|MCC=lxsqhGnJ<n+g4*pB&uAaE)MH&UQD*O?k_k|->rX9y1OHY)c%YVEJ&MIj?>OPStheN-(k4DEPnl6N53DJ}QD(6tO!<gFlrSq0d<oTtC$r(GELp1+ZfCzj;Ee^JjGOqkVTcICIWd5Zgfu$@tt%{3)YvwKE$ymN`MQ*X&vA}s2~k7L`@a=Q@1Tda8-M@03rgb@s$^$UvwE_f*J!0BfDx-FW&2)~|f=X{dH$1Hnqmdl#@(T?88`=3U=)=pyZr8aGN9a|wX_^mKe;-Rn_MHbq+F8HQc{Rwl>vL-W1CEW_YQiaK83NhEM8cOMV4l5k+(_3kY$FE$c%$*r}6zcTD#ue*dD!{9rF8?c(!>&>ez*^SAr>$;X15l3sQGD;A&;&O|pK<IsJHGPv6bCB^mJ~+{Gwx?;*7j?e1#FSdQI(QRpvwO2R;CYa<;5x`SU!m-K5HZw1>*EpX&$x+vh8*1Dw2pEjpww;+K|T{yI&W{E(MB}H;Qf04Kb9t-=J$oS{Xx~IPKl&`XRm2+J9MPWKo0V`qnGaee;?W4zK`8rZ<mTR%TJa7hNW--oh#(fPX5A22jqqJ4w$9)1n+lc6B}R23v`cNUmZ-Ex<Yf=Iz^de80MS3daxyxsN$e1|CSjD?tOSNdd<CwKgD6tOEdG)WP2X$O0tDIQ;Nmq!_TrTUHw_891wJaon+0?r@fB6GB9i6nTQQquL1t0ao3Zu>hg~qyX?y`R<=N^By7aGc;)1W<J0XBsf435wstBC<-NG3NNHGVR}hM&Ps}C8d8Cqj)ws^pRv_!!2~Tsz~Vq>K*jKdjGpAH%KD0QP)Hs?fQh7fB%J}VCx4)Kh)HRN4YNyB*9E;XfbhO>1|VFxZdmRvDW~1|G}FqZMp7$#*kyLEe!yr+>yR26w9SghU%h}}oE7DwKozTMBF4+2mCF&7w}*?y8U4hh-1?6x)<px52Px1-VkD#L=Pfu3(Hh&}Lzpf9{fv#~E=?+tgrP?B?S2{C6Ziaa9Q{<6qPC0XIj#^sKV(uj%dp5!2lo@pIOEQI*@R`j%(ntIQNI^as23P<*L5BRf_lhp7{C3lBw?8UF*dV)Drd{H$wUdaDc%gL)V}K1Dyi_(dDUVOKkds@WQ^_4(-}l~I;lHH+0mLFp}zs83dR(Q5-2#``x^wx%ok~JY{-<_g4ZPFpFx>eu)qw8we3BS-40Pxi~8-ihZa>)F%Zng*pRj*;4FLTA7aS+?^_Kcs14|unJ=(U#40%YZZs!`;~rBLxhO7Q_Ba4t7cob|yd1j`W0d~F{nTk)CBL!#5lIs*$e}%@iJEp`B<T-rEIp>1BkX^rDVZ~h%_47M1%D>-q!>hqu8%OJ)1>lg(%x<yMcf~m0v73`7E6OpUSZ-m#W%V%(P~oDgO^>k&!1dQ(n=kxn_7;?{LTZ4I6DOuM{dA=O^b48Cd}DrpWF|uDJAu$lih>X1tYtF@#RUUag)(4r*yqJ-dt4r>?F<X>FKJPJ7d)xx$P9^k}7a47;_$vN=cT(yQ$4_M28%x>I*W<GK(Z#u86^Gx7)F&bFeb@L(3M_xvD5B(8zYQYURs9FKw>{j?bu++IMXLb1(oH93&A*B+_s=9Huys3H~Hu#}X2s2$+QJ@bD1OQ7j`F1Cc?%00;~K1fv815W+=vHPBCjP!9=R?bO5Si@0<-9v2By4t(@8t}*%mrX~qm!Yz+9e2#q+dOV(eUbhp4;mHVZ79NAqtD&X8f{aZJ<Bzu+(GQ@lOv`-290E}0h)w_pDw}X;?*Pf*VC-~KM9RXAE~f;>^w(Zy2}KCQj>ck@Af0tF63mnU<SCrNMfz=0Z0ithrZ*1QH0`bu8a86>fRp&Xd1CX8ZY`q*nxw5p&=t?0`vX9|Ag1XaiD?x-0llMyby)4T1o-wO5H<2I%N7E?zS^SF`|G34v7h5wr%a<#0;1iSD}n3jCyx<>>gZ(PnQK(ic3{8lnWrk@iX-xDjcze$WQfp~6C^Zj#u)WGx8!H=h!JABn`B*Dt8$|mg6M>|ak<e(ZbIoTz<=KuY!!heTPEV~f$}fxbY|6>PjTMZpBwi*!?+c8ghsV9!71Nb7kNlV3{~!oV$8K0)d89Al-Ltp3aGYe>)o?We%BBuNIT(7LebVe;*;zB2Y1!9Ti^&KP;3&?<Zc`@pC&dxo@XbRCgIlG=iod;z-jptM{2ESgxbM@kXjv0+M0}Ut+9zHgL4gl-eL_~QeAneCB#F?S9_c=tXXClH=I8o92G`kEh&z$LqR>%*^CvIWRmx9ds0f%Xr<*gPIh(64$nvzi&a>7vVMlv(BmIONG7Mg>JJzwvc_An5(Y6bU)nkL$gD;2B}ZLPt3VUm<GOQ`6AUFZMA3TpT8M=pmd$#9`CHj#^oAB8B6E|c3tUEw>Y9#i-<>*cyC$U@;XgTlDndgw)+%IEJnL5n&yCwC3p8YV67b}!1U}NC^iL;r?(eH|2=lv6;FV^6DX3XET<l_LPqrkA|Fp}4k>VTff^nC7KaIEKS39dujZPIFywYkncOS4V*Fqt7=;z@T;>E`6KSg;w)F#9mT#RjS-~);};sE=IqPnc;cqDBnGtourKs~#s^P_^Zdt<m}7m(*kHN5RA-+1;+M|ocPh<fm}*J5~)Zi==CU)1=e<3#w@axnj)G@=yzYm9r*#D2fXw}a%>*v1EyYT+Y=qhR;F7#qKn6lIu7DW?7ciXzL%^ckyee6JxSZ5VX#H2^%fu?Xlp;FPRp23s)OE#niSfmQRV+pg%EVCDdhf1=z<a`x!<fFFBd9#P01jRABo4TJ;-4pg>l?<gXm*6-c*j*e5N%!^0v1Zu?CfkVSXjOn%b#`K4w36S`1!A_x&EIy>~VzRcN=7G;)=&M4x!1kDVbX1|0MliHoxp5qbxFQo?okKVs<{W@8Hxdd>#nOVUQGbi(tY>|8B5bzn_`DGiY{wNY0y&x|h;T3vChbzIa36ll_$T!EbX{;B<kpzcU)>kPcFT4~X!l}o9pLwN*Qqcjc#9u){PAu#<*wY#2QdP|=981@GC9PUQ>C;@x+Lqq%hBa+ws<1>81W&IA0P%wf!iqX_YV(%tt9mvMmJg`%$@+n5XW?Hu3QPHld(FMC%I5+K~zBo-{_n+!w=fe_cPuj;MAO<3_;VAjOk_V<jJ>e+6BD%vnTxJK&qH_d+9}hxOt(F@s$n}gkV#_V4gxQ=Q)V-gbC6VDbcJb&9w0++~Yx0p<ufnq`$Zusv@o+o^$5Klfn~{o}Ye|T8IwDw<*ZmW*v;ss~x}Tw_9DX9<v}YVJ4NubUy?2sPeqKL_wHJJu$eAT>~%tZ5D&w-(d{qM#dl<Bv>%wYOv}h!~&0Yj0NHb%`XO7-+O{l#TZ}8Im@c*F#%}R;zx8cjfcVa;H&2K9Kxzah^#(vjnG8RLl~VUi>O+ZiRq3Z-Ak+nA^#%@JT;SZ0AVaBT$%zY4j^{>6!5=j^2F9grqfzQu%*#r?-`}k7>yRycT%A7mAeOUH`EsG!U?t!3MP=~60<O-G@ht5USl)LXvJWnBi1OnBl+O&IVVR|Q0s86B!`LPN@xW_e^XhYl)6HTj-`(5OKWRFv^4LJK^oH#A<t)j5LAPU;irGW&+$<B)8xnRU6aNht_0RP;%TCnB2k`RBfi}aZAyp?ZCo1axXzHfO+Hi{=~6%|rvhE0lTba>ZidhX)!QAlAZr>2KyOTym{-LCYGnTpw#bX-nWiG2$;#D^MRJ>0>7M>HFh??%)4m5=fwPtEAFm1p==95%H&CcL&D(EVNZ}Ag{H7wNMc6U)iQh_IL-5DTmeHNw=hN1QEQlo~Yo>p8sB5+Lvsl17)SCpR{eyHAhODspKV&XH&0v;U{$$I=lY6n4>#PZ8y?wO{2M|D`c^L?X%1znc&x*Rd&%X)FA_9@KJjm~i*0k@s#wdvqTfi=^WB#s%qW8@ZSe9yZ+fKHndVXN}%n;c59-x{bP*GXn<&T0qj{bQoT<nnCn@>j^1ehj5Iwv=y<K2@PdCYQXt2@WpIa2_faxi*o<gsg=FN!E#Pz+&sDBKESVg|8b%2++S{&)j@KwKYJ%9xCv6B1s}Uly?#>)GcNdCkgLW%Al75~7qzjF<lez5rI#?a4)U0l%-O^7sV0!qLsax>^X<h~N20E~O!O6V?|_J~vX8*L-9Hm>uDpnAA|T7Qo?i{o^UbA4hE#kjk=@YZb`w@w*NZ*z`;-hQ5!{KoiEqnIm1;ku;Ewz>1_qdD@Wo(~5rQ2$v(1fmPxJ7gICn`1M&%Q)4SIny9S1*7cW<4q>;1PPj6VTR;VO@HC!)tTJ971taMd{<Z&;e)U14L4<>^Sjk5qapGIR#X&rtcFluhqFF+LGcwo(4P5mc?%jLTBkPe|{$)XH3D@V}I|Vntw;gCrn&)_oz`OqG6?l)NNWPkT7hAex2998ggyHu0QB_L<P>g=;^x^Y@U+B9nILxS%D)CG|;7$<~r=XKJfP_S(@?z*f*Z?`8A;c+XX@stRVmp||g<HcBLyVi~KH&Gkl&A)_>4vl>jW;Y2NgEmAZZcUTPIqIVF3ng&BtQL^VZ7+53PRq6)cLj(BpDvr<E~FxTswl7u?hh{D(>q@bA7oK3a<|XJPChKGLXZHYq9BSa*YK(ehQ};{bp{u?ojBfG{6|5bEMH}catHckeqysGUdiwiG}PM@Rl#YHl1#H1{s6rdk*9!3=%{~)}PImZiDDc@K-~!)KKt7SeW7yfT@WELV;pVTyk2_z}qj&i0E9s$TwEBb>H3CPw7Rh%k@fGqCKPj?;#`4Ods?JO#2t3gqFi0lwmw^x?IMw8#$(#e9AOqwT#f<JK6)euOd%THf^AX`H9ETdXfgMPP~uOW~vi{@Zqt80NIpb0j?HtV1b@w$m>*PK$G&w!9Q3|n$pV_b3SOwKAixZTNsXC;ixF>B$fb!pF$k+B*x$vn3$Qp*gC2|uMTNQ<PAX_{M{YqZRfCm+PTi%GwR#~qtZOvI4oilwQ8tJ*Ln-5NYX~?+fw0YnB-EmkD$S{q;Q>B696Uop5z;GJBK<*@?A?P>08H2x8E=?x|bvk8dYPN^!aC*@8Ls<<ptxa{JPz=gNsC)Nw2ZOS4M=DZ=Ih3_I(i`K^}(_)6`MGN@)IoS>gIMG5v_F?<!%i?)_Rg@a>dnPlt1!a05_x-?C=!7|2})VD~u-2>I~RJOgt}iQ@J;8%>WZ4eVZEe;~X2%Tbnf)}pU(wH&(|I6_QV2F3y4gS312x!yN~NLFKoBwE?>aYqrF36&cQrS%r{s=9{7V@<`0)Oq2rE55PK&(C)?CL)d$G&CP1fl)KaN)I&WIK@daF7{FV<?9y`XYFIHheN*pDsLgh4hA;8i99!rlqt!5>wp1aoATj_V-8X(b9+7aLkBix0AvY(@E$XS{E4(~9r*6t6ug!d#mde*r_$<t<<T8ArL@Xo0kC#GW*SQrd;Dvz5u2#XGF4PnS6CT(@?LYINV=roSGVI%SR7O_!CY1D%779Tj7TIMHT$EHVwmTj+2kDa^5MuXUpSd`ftJ|=MbkeE1I-H#hks^L;!>D8s2n8>AtkDU0-Z+S7Tp#K+MODn+P2BxTwFeq6kKF9BZ6Yal$clB3x^L6lvTSNke&QzXe4<x0TzwYuaQqm+rlo~jgl{#(8PZ`nC=*5;UlKV9X8K!xX3<Oy5wK8wgOC~>A^z8u$<6}=3}A8Ul!zypPwzmY{j0_h^iSndZzqG1zADP_e)Np?g5}^EX#obQXs;SmQ#oUk$;QIMsr~-)9}dF2!GW}gcR~pm+FsPPlITA$1Kly7W`@JL<cjPLLGEA{36*`B|pglbmSu{2*AB@?R30@;-HL`>AOg?@NobJP?AyyibaW#oc5!%xVdkY;WTg}A%BhoBR3A4zsd>${_i$#6$)rXGdkPTG7nDBz5Q2pXqq|v*s0M)CPX1M{md_mR<q!uN!?_L9aJt8;$5m%NgB&2P^lwpdR#v99SB1>R+G(nN%1lx)qZU$m{{??wTP8Aqcp2&2<+=zcB?`Z(N%x!zj;odR|H0*+20O|b?c}i%TBA?bNuK8y6E;C{{uo5WoFnrN5w?v`6PQ%r!vj{S2_-6pY*ztC01D-dmDGAr3>VqmHCuWVXGb<dAOY=c)%WVh4AW3e>sF#1yRq=!TSyBt}E!;@`;3>sNZ9o2wcwD%B`j>!O8V|v#lL@=T2;92olR(S$I;<=FTBtc|MrsDwhytWz(oq0Pvr)Hg=x~+(%xI^D@#5&W8|DBg{X-_T@EM$W+DHw<i!cvBIlbQ2JRg@FQBE)v454G}-RA)u<S#Q02Ce<;^F@?V^65bs`RRZOee*KP?GSV)qZ&2BBXd^kF6OPB9cy>q~ROt|1`T`0Fw0;-xD_H=IG|NnR`1j0W!DDG)m=cmVN(r}Az?aQ_I=-CZL=qQA>+Rd{9|YfAph5{kFZlc5sYr|=aVM(b1&iZZ=^Xwkl13er-Jz@lk=@szKWb1AC|Vvd`#syj_ddB@li<d>yQALI}1qsO+%(d@{!GSJwAWn$hDsI5ds4O_xiT^5C^_F+}UVZ&yZDy3NqvTvPRfNVV%0)SV7w2@P1{R1FyqndfP=m%KOubJ7HrwTCmF~7q&dEpm7TYN+Irs)Y?@gmp!*gxgOwu5C;q0pVkXM@G`x0Fy?qAo4<*gcvs;0L^zpa239@zh7CX=}*6uJrygYF$wUcGPDM^DAnYq^Fo060zCzu_RzXNIotiPVV6>nFQ!TJ({K0@-`1XzT}LZ)=0KrhbCSEZrYQZ<F>Ymiy03571K0a^{ECTYhjq39arqnUWWwSdRA!PpUAiC9>qYNU+kt8zgyV_i7~-!={xWy0c6?HR)sM3c|^n&i<*-H$8)=E2^WdorILjaY@b25NUHYze%~W;@1;y>h|7DVWC0}zSIjsaf<KC1Dwg86loFfMrP$L$|D1(j{qRiiXTY-qVBcvkOK{i)fp20ie!aE&Y>}(5aY;KSyd}(K*Tf)+@6xJtnKn&8thg(5%b-7E{l)GWjeTJ+H#c-c;@Q$ufAp)8b5M|KBnh?ws<7l1$GkT!GwxiRi8K#MW4v5Rx;R&p#2gUz(y}BiBt1A$HVAxPs1tHm#t}h$a0d5({sPdrR96e5R~kMZP6Hgn#%RD1{<XkrTEV8DEnJ$fO-h)ik-MQlk+J?)8E1N}H3<_?hv?$g$7=lPf)@Cn6F~HnrIO?Qbrp^ws)PP80&hJu_=%lU%s)9dsaRMsS`WMRn>8+sXA?3sP)J*5f%LgC**rfLN|R%sp)J06J%TbUSl40{?B|n8=rBi5CE6Fl3qt0-xNV6!>3`E{dbp;yaefd_3r%QBn@@dQJ(LXU^f+UH8jCxL4k(s|R6qF)>{T+SmN-*chCLC_4VFrZ1$8;hP-)LP9&vPL)pMU^i)6ZN-mt0>Q+Af4-WBY`tI;Ol22?qz2Iwx67W^-5VH{V6Bvaj%lXyAB*1tkIA8A31m6dfP%{6&hsz5Pw^Z%U~>m}Q6%uY3Y2qol*_Xe19?Vij6Ko^1i4V-rt7w{f-OW9qZXC-I)dYW>Car&*}b~9b+8QfcBDY^iz4W@wSO##&RW?aXkpRDngmubuD7v6|;SNH<6ajqb?m&@S;xeE*}>0P5Xi;;gt`i(ZNGbFprtRE7h#P}x*tMQ<D3MBp)=v{9HKnA$XW7!Nh;tD8b^eoTTdIX%S0W+n#h)EQGKix-hMQ4>TS1YJ*<tQ99d21;?_yI;t#KxDd-agt_L*NxSCs>09BSFi6x0DG5Tdgwi!?ii8Ub1d4aEriZR4~(fG2!}k|9rY(VFLex(d9kpte1sW$2_|?$yyV+QHWDU?lW`E5vvNN{S#OohlxuwpGl<pBHU{H`04=MI|Im!k6Art9^C?}wVGkJvK0bck?gQJ_yH3mmLiCOdsnyw_68epCc3KN6Z5Ne8@n3E6~gBd=vVhDv)&bJUIi6*NJ?`omayva+vX+vAX6Bk8b=q4F@<EYCg;ep<K)58U2iqnTn=`15VI%_0#MgQFl87T1&sJ?#WQ?>IRDro!ZG6Y6zq|PJkBdWg8?(T^Kv!O|D{5~o)7Ik3r64=EdkL8v@vWSOMyaWWTaR?!6A%534{oJmO>;*=A*`dON+j2*&??9w(QrZw5DU4MDbRBpe?@pKYTC+tOhk?xvyB9SJVbOP(u!U)XT>-0EX+w;;mejdQaXDqmY8eZZT>oc$?wg;qPhtVW<2rh_FESSzj*jT+mtuy<0+Yp<BCz>TJKuFIf94=%9Xs?ugiq$h}89ukSzr6B8~624npD|JqhT0j^aNnZlt6>&|-N%AUPBF@2-JG8vd~w+b>WA18hEKgMpiQktIdd~9muvXs2bVSABr4z44_;`2e&FUn9ebj5qALpjOXF%+gIBYp2BL^nN<b*3>+PNIhq1YvRPG-lzwOb0<Gl|D}1F^tsRT<#FgAWaZv!55r_trwUr{D%TP*qM>+kNLqDfrWHs00z3lHPk;^5)2W1-2|Vuq0MRv>0_*kG4cmN;z`<9thM+x@2xCs_w*y&tc8RDhh>11HHo!FqL@*6g1qexA>xW<ue3}LQgrh3=ybDFdvZj<RNk=v11}Kxu$(mf6un5!S_;1N0xWnQS=*|ayfiAqG)+Iq!Q{*<H@mgNxin=ubW0GiA9Fzp9a)Z0)F7s$swV?D9l{;=Jj^hfqporB*W&EW4+)U7jzkq1(^5Dg{&GUaCqmtH1$SjIwT*xO{CIxW_`@Y85?T3TU^sFZ-P^L+UeB;8cf+TMzttUNaen-NZX0#uzu<W(paIDS_h^m*(NI_F(FyqQmGkS{C&@?UFoAwv97)nZ)F%yh`oa!Z<EPnRc9*f}`fRH3E^FaEaqh5Wu*r`cjDEaUqvO%w{QQEePQf4--77$=bK*wF4ku-eYh7!9Ac?zy2ImzZWica|z1#rF{Xdv<NSy7kQb%P+T-;(^z2jXLo`#sTyzsmA!j2m~nxC!WmOSv{;=CU$8+S|)F6C%Fx8DznBoFIJ1>Zoq5yf3+rQbwh{x)L7(?fCM(nT((1rs`jo$k*lP~-UrOP#|iKlO?W&xWP-Ydtw`@LIo=y+MRm*t){|wn~71HV+9hu8Lc5yKB*;hz~i5%DD;Cc*w!!%r=A)_w>sRsD<+{J8J&RUgCsE+7hKJqyB1OO@>sx6}ida^p+uzN$~aVMaPoQI}<obw}nN|pg55Tgw6VcIw;oWny^-DXqT+QhDB9f#&!p+5Qce}msgyL_sedJBtr0#O{Mgyd<N9-Kax_f;X3dl*UHjfM0%HvdU4{=)0vL>7}jWo*E#Z`%{b1sY-1PanvNnIZ}X*EMyImFzQWaCp<+}683R6|hoP%T984r{=O2lv7;oh42(l`2xbFOoEZd`{%OcOb@hOt!VxG*02if_+Cp#r^e~+_f4c<U>CwmwF^8AU{LkD*!9P^L3;%@xvBi?$O+us_)(w}@aj&>M0fX@B=?;-hU=5u4|IMTJ1aQLVpJCuciC(kv#+EUgmIb*jDN224ivYQ7X0BXXW-{rA8y3Mbl&EYv=($y$m*#`2<RBoJuE(J2wm$XoE>A@tCT5^v=o75D-OC;G4k{MHMxZMV5$}gyf$EUcTDmhKHyR7mb+9_x_LpGSNiA(Ky`v^rJ`9_I7);URliOHhmXInjyqZkErBNohVass%THuDV70JhPdx4{zGs`xL4O%jLyL<XEBk@d5}!7gG+L+>EC<ihX_p#|0J`6@e*nTa`|-_F$xLq%tO9pRX2E+;4V1DdwP7&Kl8Q~>}n^|+Pz7Wq(*$n9k0L$)uB*CWGaJRB8mGu=eu=q{k#6G`CkB~vSr0JE)UI|<2SfMUbm(ZtOmijZ5x<DeoTlzl00shhc|e2#~HCdG#@Ths0DGEA1NNA3H{;n%`Bm_xI!mXzV>FUe^CTRX9XBQ2T(A30q<Iz(Vvy2SNivQTfb^D&kyHB8d3x{>h88!f&t@oSJ^Xk|cN5yXx?)+KQ9`+k#hJ2VC_MsOo&Q&Q-mM)yb*CCBKc4YPhrBLe@68IIMV{E59kA`NUsXSqe%SZ-gvr>B=009qH<?!*%(3MGzQZ5e-sp;O`w*yz-WYAu3La~C1b&RIBQftm@lZvsV~@mo1@3P(1X-()rc_w9Z`m(53Y=+R17K@KzZdW>i;i4_7Rs|_lD{mja*l}fb3*glT`w@VAeA@(=9>lyYKhg{emk;*CQt5DQkKh`2n`9s}G0{_j}M2<awosLV|MuBOPp}QF6&JorLl`_65tM?$JnPT8Mz+$z?0vQhf!`u{tSPNMwojGv#rLVJ&qIg=D+6|e1E(?RE@2aqMN;f#=fBUnJ#o&6!ZiN$`so3OH;l!bIayy=tHV~KNX*DwrC)m~^lOu<d$)}OnhLa;D*$v)hI%;~YYe4|4QM*XANpM&*HZQ~ZM_5l4lnY!Op!V16pjHTs$mhMLg=TNSLZFWY6HGZxSw{IBD?Q?&jE$PaQvpsXP-5ygz*H}!14fi4^gE$gph&$TduO~J{V_|s!$XUDIIuX-NCVWBU8wtOQPB0?Yr8W=oqUyDzI_|>+6;<k%~cd0uL_T%x){Cp`3>I?ZJ);g+iZhTeaAjK1!1-io}YRlhzl;zNOgmEXFr@!3`7%)zjhfiyasz<yDoTm{8nt(O-4Bx%&8MKjhk<HFNGa2x!1UtGP)Tk<X`GoI2_pg83^d%4I!*|c-h_PQM2wiO>@Z86U^C&wYu;W?-#OZo0nSxK(z~wva|T9OFo)%h5+e`i41r{l=_j%PP?xK@>C5R5j5W+l`{01!;R=3g&Zc~eGFM8iFvl2uLBgYaUcBezWJ<?W%luYKzlClm7a^`Zv8l<G@CmZbfz|r-~cP&Sii<*_!$WLB}gDL{&(ydn66`kxx<_?y(Xy@p!S}j6s2f(kl-9Ngx4gm8o~PvVk2@p($d6jtX30kQ8O24Lg78N0`8WW$BK#P{|QE4lnXR{W+2=tawKiGvF2W1H7$C|F2Lr0jad7%4Nf8k!0QG)0d6Aq4wg&Wcl6Q}cz6JWNT9Qv>P80^$e6`LKxWt8{^3vGm&LM{K^g>ko)b;Dy|~n{av%&GLb>9@vxxj!VD*!)k`pO|3QI^AKG#U1#PM>746f#6k#yp_^oxP2&di%XdtUt~?DTfkwIjGCZn4PrQ4Ob&zjYAIziK3wsK}CE8*rY|Rry7YpP>rmz;g%nP15E|NkSePD-fnmWa=5}Gp!RY=7?%2Qs}s^T>0Jy24TYaSmF=x_0=kjGRl%4bTH;8{_a(#v5JWn{(TpVuGwF&^e|I^Jy9VT1&LGpQ2~%X2|cWg_~Kz+i}J;D8QfGu3hr|%eZS-2%+VQ4gQ5P-u~V)>%p-wbC3@m)A2Xf;TqqQpE^XyRx-Z3u_mxp+HT>yCV&+#;o|0z<D{9CqAZaNR2buu(I!}tf*}GZk=cv+NoB`^e6JzX6NOGU|y$9;Sl{@1sZue#>jSK|fXQ}F_FvuYtl1uHEujU0uxp94#9OaPYiP{R^1Bw7W#M3eYjxe$aP;2mt<qz|2pW+-#4OoFT_a=Kxn<5Saqa=-dV^yQd>Uzn5TKbI4<^;`$xsEV-*eWgJxxq7PqUL&EkoPYWy}VO<luVT!zRY<6{hHcSHeQ~`W*&%Qi-u?t0AP(Pct09MF~Fk$>l@RBm^=*s1R_d)4OBuKu$SJ74kR^`=eOzO{2=>q;|=UPt$ie>@S9^3D>4Exux@Tgj`l#`a=+?~Pr>`=CqMZ#0>Nb6CKSrcY5?@T3fncdGm*!{`&uhaZ892fVIlE!|Jy@OtFs$k7dq39h=t6nARILkY1BArh)w#*6_@tE(Ozg$jc*>=O7t`H4_PY%B{BBF`blep%pr*qi-VAH!5E<AwP2%*97gz$Ix5o&N2XwgKGHMsA&JyoLq#b@GZ}o0iUz62Ot1XjWCMo!=T`i@s0WIYChVFtmx8s?1P6Q?rQnY4hk@xW?F*V9O1==L!zVtF-n^(7<N_nlZFl<&L7fi@jdT>Rx6^giw8Ib8<jaOnp!{G(qAy+@WOYJ{ezy~Xy?giCVOJdUL*!uC1k}l2b7>>L5C3LmrmrIQURf}eivibEki9e%Tp=UH0M5PAZ)!-9X<srK-_gA$(#k%3RHX3ejyP6%#1TwF>_^KJcnem|_~EzIW4|;gw7~Wgf7Msva8SZH9?`O-oC_wRy#5@*`zTEH#~|U-UaL_2fxlge^WSIOKx|Xz7jicSvnk)oZE(>nv}5)0V$!a;yY}qijokKtd`x_6@eDUMy7i5bV94Bcvj+omrqV81nZ!#-C)|kR{AD%v`^3=v)b@?O5V3{r5!tjk-3cPt!DM<+_leZ?ofblYXZR=Ni06hu3H8K^?BcP>NLed#njDEZmM$xwZ^wj%J8V^YcOVw#I#T0%Y8Z%`m1_IMX`W&vvl<O-jW;jZOStH4xi<G{Ab*ttxp|*z)%738TB(k+-u3B%-mGGNFP#aF-06ZJhkjv48u!dG+!3R^Y`p?l!tJ835lu`Xt<PNFssP*=p3$)_)xp&w_cN_JPQj0+CIwM_RZc2O4o1fDOhJ+K5flLR2-m)~&}7EK=7|6AsEJ7>BU;|n9G&x*-IiA*aq|4&1Rv;OFbYV)ZeANH=M2B}P{lGW;q!cmLcdkFTg4<wKfv+36dS)X`~iZEi8B9L6PO_-ImrKz%e#m~iI=ndjh3>-e~atkP}o`wmwCTXFvUqvSB;|ArL!l-54!lJlwcCZ65!*wVG4ZrtwMdGN*x3{NQi@hH!lOgW$b0pk9WJ9`3r@v9`zt$aPKe^)=8N@KHdqqV7Q&JdC1*H<XVfiHem6l1UD@~C|U)1_Dr2Jk60jgBu)x$j_ApfBsDKCO}3jF<gV@w*KkN?UnBZ?QRw4KgT>0S(XrMz)0`pGrT5=w4=?05LE@?M7;qt$BdkIz!?CIkE*jt!mRGn&Gq&cLFSa|fxS;mWcFXU8UG2OvQ!w&4qG|A5wSb4kR30T=*Ge_F4`wX*m9|&Q(y~eMiq))-8sh;BV%rUVL6h)QmENv+@}A1KnAe7S#N4kUh2HwBjU7&tBCX`&2GbXyIt3hqSx?QnTP$FhEIiQiF^)Bc#vj&FM5mDl16D;K;@0+9?jaR+s`6HO6pnerH2u<P13_V$iL6w4D6w-c6toO4Lr@uhn7>VL?BT9J<-)LS!Rguy36%AsJfR{P35jS~G}g2@c?;F44h=Jm!i9xAhmOo72C(hQ$M?++Gq2{b&zO$5a)$fSoCjJ6)*x!IHx^(Q^UEpWdy#cJ7V-m9o9=+@g&r_H-2?jfQ}(83C#=GBX{03vwIvSwFCDs)vm-Gn7-L>ZDBEJG)BZCLiNmxWP4w4lHZe`8x&J=B)-jX#XnE^v%@T|HQl9M1IoOv<=Eo^X4AFUM&Dp8svip(e>no#}LqrI(jD=`cnr&dnIbVFiL<QHU;IY4=#8_vwm4vZn7w5b4z~s`fn68o%W@JnVouo?`HnN@pK&)iP`(Nt2ZOT2eXlXcl{wl5`{LK7)7b#J$FUh2A7<0if2_qj%GKW~pu^GrDQAEk#Q&!crO+0{M5JXWC9ZN;x;J?3-1wkFn86ELh;p8Fu^b*A_E(QPYQat*Or8nh_ZSuxf<P6OSn3&Il=y)mWpl85b^Pv1nHPeKyTjy=XRIaUZvrhys^*XhXp$a;Uy6e=~5N6~swy?}ADahWkpG5>htnM%)53Tu5TA&D_fVBytL8((<HkreGg3@u8Zuz*N&{0;r#>)~h^9T(-F~(@uf^2tt!F;gLYn%*166s(+q<7g6Q$LdPy40TQ;BC>o*-T%M+h@4#?h0|t5Z5#RX{w_@0Xt{C`L~&LH^GYz4drDaSNEW02gkyP&93Ovxpr~DE3M;F{28rv3JA5uEcS?zE4!?7VCP7ebvom)J#OdpDo+MB<4@ZWwJt%wDe>6R`@wS(L4$xeJMY1}S)+7VX&vO2g|o}D{p|f68%fWulcSQOS<XGxQb%)KZqCRoxIV94i1Ktyym|Z?;1Pf^T5Z+7reazA_7|g#J@RmyD1NZOIpv%+y*aWNj>7+wvlkROcW+-z&KIC+{AKSE9JUSo1XAa{mx-bOyipDyUXK#0&EKu^PA~4y?3#fh4+~+zu!02AqCGq#EIRns$o8XO_*#4eP9fNog2SM$eWWZcS(M56C_8BvqMjP>vtI#J@B@mvOd>|$a!PYB%rL_oEgMxq`wSu?+xGweaRHDV*T<eAfilC0#v=Am!yarYXzSZfRsQ$jYXDd7BvVRBdQ&2e_LCCE7{fDzLjnQ_0w4m9o$`2j=pQ9)rXXWc`2l(9t_t0(lEICfmv=L|Ij5?!%xWZl*S*8IF5BIs^8PGYRqS|29YC-H_iJZ}!vr56M>-Mm<9COWp}Fa`kr{T}%=2O8>}-!m-g~&c9ScK3WJOuYOR~o)Ntd^+%-wmfBb^w1UAs<`l%pv>v!==Cs*t47u?cMOi{0W!s7a-}bL`E$ohixG_L+ZG(B$|%XbU6=JxcCD20$pGO9`2P>3i8?LVD8l_?fdiv3%&)y9W;>=hf&J$0zq$i^{sOL*LXyy`MDSn<`7=Ikf_OW1iHd2#Bmnxq|)80#uXQRmNzP%fViikUtr>F3$3#yvA6+T3OlW3_azSJTTtX75nm)0<DzjXwZucDoEA^1`}e4BG462(X@EDb1v{D{ccNe{d(^zNlaiQ6ci&SzX{22VZ=y%*^%VD6+34b7BMQ1)XD^EgAO`aHxMwlr6kOUnc@qzq7MUkDKFNsUvh=1U!+J7kITsVEO!vW-aZ-i$xbj&Rv^v}AIN9&Xh<0)9!_Uw91lsF9uk{LG;LEQX|iaBLN%i!KF7v!o(2hxIMFoUgCdeiRVCs$j^jA(np5U<xv3)eyPdgNagvFA0^467T)v=`4m_r>dvbU+JLc(%360%kI#-N(b&6kN)klHLU(cKh7xDIZ10q}&vT4jsRW;hC#sqm9Gh!lWLXkZeN}H>c+zc+WzKl~%Pz9wVlnT`iJd$e4OcDq_2EEBs5rV^c@--!+ytYDlk5``h#GNilC;(~8oG7FhI1?x0AZ{Se2dC>~oatfnplU-eizXD66Azn{sKqKEf-TTTmSr6jK~WZ2%4w*?^{OO6kp!=Oj_7fnwS4snu2vl$a9K!~7t0tQo>byt{@6@#FUnNBoameI;t6#e{##cwWCDORO-xKmqJQ*JB4)LWC@9uPt9Bg6!c_Y+QvrR7zYzLGr71=gBxpt)2~<B_%q4mryo`v)!w97j#HWV{kZx!6UUvcId!H9^J~ohHd=k@#Dd5}gAK_}Oz4-6eUsKZ_M}FRtq03%Zj;wGW%c)|`KATL1;2^=ljfI$?L+4Nu91;uc-{pnBFSA~3FZll6nX`&+W}KU)>`o<+jRiz{_t|xis}v~pId3Jwj*uh7o`*}wzL@&_8V^&$f6;i@eUSwj^Y8CfGvlm@)J9`sgw<h5F{w|x_+hK?D{a#%HT4Le<uBe(l2pp342Lu$$WN|h_7saRNCFCAU}v~O4IlNDS5^x|{@syW_>pUpIm!rM#*5_kNM;q0rfJ%LJ%9lu0*IFwV=3fMNhG-;yM_R_*%xB?|B`ZimH(G#U1m;s&?$EtRO*KD0wy0mfB<nBQQ~ov<4jgahzCf|7+E$(WLP*{SB6-G7ejybY&b5ix<>{Ak-y)ix=IcEtGs@%eJJtj&*gKuAiUU$*WBibzY9a_+rm^R69(ntdA}@9qt(&Pj>jaI#lVu54a<~3Kr$eY4$Vdg4h29MxUkqP<6O`s$2q=`!`&&-$*>G|3Ff$bm+I@=FmmJ$XMTB<BHj6pZ-)~(8TOr*qL31ehlOP(aM2L~Jxf)st)m?nBDBMUW1~ODj?L0_5oE*y9q!t*nVEHWMW9u|dmP=02C8F`9k)9c&#y#f!)-YB!^DO|yQElG=2eml$1~ZuOvQw*s_5j14wofVjKwcrznXPfCP&vAB8D73g!h01315N~qH_mV{G33cqXs(z2z*7TCu~>=@uR%pV-~0cBb2cJ7ViU*Uhplv)OHYL6=Ph1RRa;6FKbo6fE~(yW(eg*ZdEKu{+N9E*u~%NGB%X(B?%7+_F@<rAVzE)&}k+zC6bXw27v7IGk`V#x1spJX`t$3eIDn5(%E(VUT$(2TC8bWjO?1GX%{Z#a%8w57Rt%VNhb50m?<k7KQ$bq`+jdjw|b|DALQvmD*15fIC~?T&1g~8zqQqb**4}T3JQ%!6GbJW1vMNldbf<P@UkX|PUx>){jIC*!jXLKIklp#U7B{$riLMTEYivZHt&1e#hYTUp29W~6^XiPvTQbbomgMbz7pH0ADiCZiXB=zB?nXQ$j+DO8aC`*mDl_K%ifcX`LsprW=5m;Cg^!GXcI#WPqH{r3CTd(AS2zkV@ro}*T0(~uQHS|MyxN1c|Vu&aVvzlyP{=m$qZkBlaqHs;}K$$0*E;1fOBdYPm1JIxW5rfh6T*P<oAW@HRW5pXjw{tq*}u1e3Cxp^n}w4Po{xpH0S#OBMBvwVL{Kzcp(;%q%K5L>OduxP>7`Y!3Y~vMe_uOhUc6h(1e}_CxuEK5hqNvg5HX1Y@p~Srx%eFk|}W_1?59}EE8>o)bUKpvZ$ucmKLQpO;y@7OR1z#`AD%zfg!SiA;Pjq>5SMyEDHf%Rbg51?C1bdIWZE*@L0fNgaQ~G78emi1j{txy-8Zo%Q!kA^=KsG*`OyP@^p44)VArgq3nUCCs~$N@yk!s`a|NqloKaXG>S@i6UHiM1)ip-95*3oc3c>H_c@Z-?^f($xpq5hOYPPUvafgd5xqaSTkg)=IjZ|#&C+!ptDWZc$nw(9wfpQ+p>Dj*%o(-}FS#{b-6y?K;p<Bof5__OOk@v(&ptWO^w#;{JJ-<>Xahag*e}{@LKCQaC@hhXL|O!$v_K}GsL~guSScyf6f#@73lSX~7bz3c*KsyT=bUqfuwFp$#SyY!e3+c2bxCp2k%#eLw?7HFH9X$K5u2@rgGvz4(CBet1+2BGWLj5mAP6XvFaQ)55s2jBcsLl1rfCqT{q(>G&k4~3Ok(HI*c6XZKtoc-A%Fk_LNGueXaWGmumFJ54bmS^&H!c$J=VNtNlcaV0lCEnm!Duz*3^@;bDXxu9msmLLQUE=ul%Y<k>;onenZ$W%1CCTs$Ru<Cogl1E&%RQ2I!*1^E5+j3C)CkpdQ9dh1CZrT4wO|8gO9vPgOel*l30^!^u#UBpp(u(Y;+D(Yze2dpHpaV?1stA^IlK(zAQ$v0jF_ZBUL0k08(h6SQTi>PF$|vAqFe@8PslmOLnP)UL$UGbnc)xO5<*_W8yXOF^FkyKYtpppF_<>I8s50hgo;-T(b^aiA=<KsVTX?%;#>pmc$)@16a<HTAm0Cwts<W{OV1U}G@k+k^<Tl9CsPtA1rG9;i*Y%u=sMI94hW1##M`GQUa$PF5LK8fL>Dk+T+EAyyLElB5FDkP}~uHwC!*)A)-*jkC%`<I=K^m1#UwRGRX0qfgD>=hP%LXwWABieh~S{6QNc9}~V%DL|4n0MJSx`k|Hz?X8P6){v{K+=c_g&XU|j(v7HEop~fd5N*I>81Yr4N##+Vk(H1O-_w3Ft9u(^n$tS8AY^h2HPU~tcqq{%W`VR<2oWZYrf*j-a4Y+FXm-N6i~oS;W7C^I)~uS#pt?Yp6?wOJ@-SMu5T&CxHif+fDVR_)qF}&sC*I@&t<cd}AVU?ifd+L&ow~`S0ukVwYrp$aTf*UGqVp0jw48Ac2wY1ZX5W)sOADQqbPl0TFA3fQS*8u5NUVO1HFjhl0t!go*_hp@%P3b}Rs#g5CUON_T1`~GiaDS-Lgc^Za8?$2S~<!}!3&mpg=(<V46A3}dm;-7VoX5`odtpGWsw<doPQ9_ov_m=4xcpnRNaKM(TGb5fto1NfQl?OF#vk#&igibo@vtYH#iQw(gk;U{<vZ8^lKR{Bfhk8qBpf8YbaMic(+8;CfW(|yvxZ7Z21z{abNkw=H=su4uuxnxppfwC6YW|$XqO9(HY&DrB3G<NnI{BaRyUtF##5YV2ZSW2`v7a6<{Oesg~Ov=LOw`b*;mNd>ZpEbm}YYU>Lqt;@VpjJh^P8%yFe2FIi&n`(aSgoM)j|?XaQs-@Gk{n4%ETL28-uk#msKTy5~t9|-1apxRmD*)@ceHJ%@ch%%JIA*f(poCtv)b;_a{9^QJyvDRf7TZdAE{!J5SN!@5b&UV{UEZ{J)t1&q-pkKUdn$1`QBDtMJmHu4#j<dO-;6OR%3i8{yauL^v*T`5cG<p?`BY#JCHi#h-Cs(*zjyPu#QXbAdQ(!lfxB1qjleKYvPCk6xd(?0m$A%fVO)b#~XQtuW7Rs!7C#dFrkR#AXEJYE}!30*PqOHjg#+ke)+RLqW?#+ijcy1BA9hty-&*qwAb<H`%Ih9(3rhS~&iE|tkXJ%f#B3qs%A|gu1J2Eo?w^)|b?2%NfrJ8Dn8gF838go{Aql$(ET?|_wpFlS3b*be@|0<5iYjTB(Btzfng1^cV`$YoiisHo@btjU198P1$qNag8aFx`m-hx+4_ogw%rX`O)&>$Jc`{{+FbZVQs#HmKwZPOkf`0i2W7D|gcE_sEpr-FA66}keN8qO5eN)i6gPF}dAyzGsQ)kpo_D1tPkjQ1j{Bu6;+J`f1igyyi|*xb#*2@p=J>!3~@2b%inE0EXanWC{qxPe|{VN2?s(Z3-^k^?m?tDO1RpIkEF+qlwVjcG~qM84K}mHceG<|9wfh)S=K)Bg+Ior9Bctmk?IeF<i^WXv<2oNc)Nc|>K*A{q90xN>1gz5__#&oep9DDw}<QXR5@DVWj-x&X)~RKcQKP~xE8O32pIJB@&*&w&jYYX2a<Lp-@b8;g86D}0V_X)GKpQgYDJOc+T!LVK4s7{ebG=7=O78_6t&qt`Fxaa`1oq!a0@2%FS6?pvy8>Hx{`F{&@lDvO(bEbXDAd*$A4BEvISG(4ww8~kRBLuak(@ea}0)U;T9fyuos4@hYNaG>&X&BO~^?i>fX>+w7cy3swQ-$a0#70kV~0N)-7i+6xiaiLjfa>e+WdVsK6DCLwXqdGZBE{Bc1;`I!+-Y2Gv%k9SGD{!3Nqh=7D<_-pt301VZ&goq>rv%P#hZ|h_9|=;8V&D^lOYxSoH|?O($raE4?kyNq^Ta_@{4;Hp)x?zBjsG1Y(z*pq>@~<taYKvgh|%EO=7K4`TQQmBXyTonL!zKVf6P_Qz)r{Rc%mG3%QMRR0C)8>#++R$T2fMY&8Uic>RkkAGteM0MbFD-Pi<co3?dZ9Su6&NvRcfFYLN|p8d-6?CBtJit=a-JeV=gA)@)r9Dv(**?s)aZ9~FTp91M)$u}>sPP_)Xu)?2u&@4TLTG_)g*Mm^HOz(0d_rg;o9f#xyv;xNkqbZ8miBN~6Ze#y7TvTL*D+W5>sD!*{O-i#S=1>Ll_<Y9Knw|%I?LvM9Sn1l#saHa4a_rPv%fm+ET_S&!#AC6O%B5ri6X&#_ypzt#QyN5x5=m=8NpLt&kUd1am9Af*R#saeUSQ7VGsvUmTD>r6OY42r^a&GTvCYjR3QrX{l4vLqn6|tB9Pc<&geh^ymNuLy^P|pG7i0M}5R1aJ+1rdK=qALARUuU85_LB!+*=75sk7`tWoJUHcCjNLCviTmCX7*&WI&I>2tzNG|nRBKdJa%aNS~i1^6H!nm1ou)po!4z0X4G0<vNF->?>!|}41%G)tI3vY0`~&P8u+OVe8S0)xj=18w_jAn#u-dkj2LOuIumd)0`~kt>l5Hblu*nfwgi?%HiJH@KurYTqg)cWXKahMZ^1#&|CcA*#mPOQA<!i!w;){|leVcK09lXdh^gV*C1%UJ-B?)DhlrFwcEw#N<jZTKq+-@ZH9zT5KNveq3TxDFJZ^fxp@m_;7QKL0%sA{!<_LNmJp}`#Icf2#G}v6-J%q&bH5@2p93{zZVX8u)D!=wEk386AViOT3C4c+6OF9J>bq6x=Y>qPc9F|Sjj&k}CsHs-bA~P!S5UiU8v{B3J9(R^gLFIAyqb>_vuw5dHHtpdL`Z4+bpgbmbsxq$VYl5{0tj6IRCMX7-NK9c|^i>$Q9M3bZ-8OYoZ09yuy&c7>4W;NYcWhC{ik|ICR^uQ7R})u{FH*}^Mo;xxNsii>h<pBtMQ66JlL!zLuvYMO1Z->c!0jFIB^v`?vE3~cR?M87=Sg3PKr~1LfS5HEpmE&_K{u-;ZxA3DaKVLxXMd(AL1^H7iV0K!242}4hU10ux!2%^3V|)`eDB#v<i<(n;D~eDq{#t0uz@lk$HRp8d?>p$neF?(9J>mX={S_GBuxVMm5{c4;RIQ`))8cq#@<`jo9!!l-REuLlT2===Z7v*%u{-J9||`W<2E-ET&_!A-qFuqi91fb2iF23GD~a=hxyes^<*)I-0P8Wo2Z%u9SP|FB6C}3+M;g;CsB$xA!cf^roboWo+hl&_b(`iqcK40%4UZZCERqQ`d0)?Y@)OR(5Od-^;j`hQ(P=FVZ6@NdaaG8=4*4W+*aviNF}c0oVst4hu05X5&CF6?4jl_*YS}l#usT&ixmyuNQ8$F5@h;F^qPs-c90;$=v_U{w%TbxlIibw7_~O7Vg=hPuG*t`f}G>x101-Q$hSN4nN&2iP>V1D2{6irqKQjOMbZo5u9?J9-TtZ<gfb3NXk3dE@w+dmh^8<~EpV5Ri0Dzri*T0S(>HM(w%<GK{i=AV(j=!WHq~;MUMP%z(fAsB;!7i0SizXN;_;$b*kE^>T5`KGV%y69p_S?w1TinHU)<a0h0VZ8ZXk!5Jw7*B=iRYCMU6SEbD>VXjohJ@D&&+0BPZ_35l>Ej)fn1w?cSTQG}3hQ(;quM1dpLxy-chnHTBaeO;imSC{Ho*uj7<~OLQV>LQVY#H92CKpMw|AUVOKaw8zwGy5R<}Df9aT5YmSZ53#w!r+e(`9C~QzxOTib>rAJO=~h!Or!$Y0XSaDgTfhGb|2!BWg4@8jHqOI0&PSCz?wy9+T}7BZG&`%!cvp)fVCXso+Ie0XQ0O0GVXhPnY_Ah~8M8KX+r&a?CSlB>$J{jD`x#5*IxnGzR@=kC2rq95cdU1<>w&!O<T0o3R8*Bm*Se17ST%CgTpgdZ=!ZT=7gFUhR4Z7lGhH8|zCy94;Q_%~_Ihc#WTJQqA%#~H#f65os_IV5R<gliB-w<yH+R{ahsuabpW${;L7m`;O0nZ~%BA=Ja=mCYsX|8k2)RSU^HnBq<ulQ8dy%Oz9q3u(0iaP+cXo%GS#v%XEXLPMVW2$XInBO1j-SXmqyTEDxdhU>;QP;`FYoU6G=Fiq@$a>r%j?G~N>vRt&F%@op_}};@SIs{BbA$^l~p8<cUa%1Bv2eMTwbd9FX7Ds&mcjiRc`5tmVZuG&2L_T%%vJXYeAZhbt9C&G)hEOB7{;j1GuJK3&1G9Qwbr4qTIO{V-O>V23ax~M@m3;cMDDaC^|%FXnN5uvIRX~fVN`L+BL{pA<bd6ajBEK&ur`PKzE2$>xF?GR1a_T<0i6kWlR2Qz3=BwTNK@pfQ=m?8`z|4l{ZeH;hz*#D!voa4DbyOXlf<NVvQ1BhY?bwb<!CaZ&_DotC#R$-tWthT4OK(-eA^UhqHfTUBBzZq~VLLUqM<GjY=uHd}-T5)geCHRq#Vog6#Ed97azRFTmFsgpB-Rn5l#-zLm$M9plUU7158z>auNOI>z=a#xsyM1?UR{h!ne0CL;HdPCDJ~NJ)B)q~t|vaaNvyAeDkGS^pZ=9lTBwtoaP+xd7Z5h|48KA~6+x6YaF7CjMvC1I*0@2O3+w`Am9zc@knZi)9^sqZGs~zVA$?@`|FN@xGOq)k3QT@olCNPL%m@;2ordp9A)81)g#c6C2a??gxwoI722LlB_T#VjEuuCF#p}_+Pp4`NH(Yu-O<&FF9*U2BWqic<j`D%@$!WhYphBO7pXFf9&2&>kGOpmfyxC@*_Ja(jVCwSAi-D3*NO*Vgq6=FJKf+2Mb%zSzY>)0xQhR#aIL`(pjzHkwN)A_QDa@3(9>_O5L4+k%I=Pxil-DGbkthzB<E$vwjZ*V5~b|RCvTc<L~78;6hVcAFii};mz|n)4M`5rEBXQa0zZf0ksu!W>`o=Yo?L9IqEQ7Vr3{?gfqXm4CQB<XV_pi=AoL|uS_x0(eSCbTySV_^#+D3Jyxl8)SAgo&CWkOz~s~GB}6XQKf+8Zae^lzM#?+{)|yZ829GuesW}LN;JB~Y`RuoPeX)A$%35KmqqjZeIf9Yq&9fjrEfLMB5~1K_rjTfJOC@B79nS>sLKac;xv}VlLO+Fka+n}b*TzE+XaJmC$u&@U-+~vVc3JapW$={(15{@95PlkgfHmwl=C!`y3vsqvZT%GiL;Ls$GE<(ZI`)p6)hjOOy4anYLp0;JuCL}OIzKRRj!rxIrErwEd*4(@g{VZGNlu+FnQiK8ifRvEWNvV>##n{3AQQxX7!iqhy3|4*hD&aI``aBdK^4^<jvS~s(=xN2KgH59=^s8y_G#j_gXW>w6RcWrmv=)Nw?eHZky68+7PDtKgzCSoRzj%N;m+a6<_c`)hm))KZw}#4JO%f*3sk$at<TW+(Cy$QFm7!0OTSV?Me^kF%}k(?*bp`*gX^hnNDql|PJ*hT^O*lpKY7XD)tx*sWKJ>jY}L=++<#q3m>BTIMB9v#whNX`5~7GoxHmV83B2upfkI#chAzVl!2a~i!qNHcL)o6m2$b4^!w8=@3jrrp^+^1^n6+S?hR_CPWg>>{h-{+WTJ%<u&ktdRzD=>A#r=yX_TthJD8RHrw))sZ9;vNZin#)<?{%AEVial|FOnPiSBjFpco`?wch=Uo|C^h8wivF2jnRv${&;T(ok(Tc*AGd+N&P0c&~Hd4bW6fmlAq>%$@J!O-kYNT6B)IlOh(PU&s$%oB~h8YwuMp;WC-GUjPEDy^?4!<+SQ=P(l*_rR88boPge%2h0J~mR<GtTG=x%ehZ)}ddg)`cbC98o9VD!5b!h@D-vt-y0W5OKT1|YaSn%bh>Kw}&lgY&#XxTM<2N(^(&2qQZLgo4v6;!7$1X#aXZ00kw=^beMp0;=Hi~Eby`oc(ULGTV&4p4L^9l82vPMPl!!?27*_|O5t(Wzp6Vb6v4A96w&^6i@`E6l+i*P;$EvSGkb`6y!qya$BXY0%HQ&=X$gRcqvn-__X3LRqYqIAS&Y*QWILZZ_D}fSG$+qassZxR?jF0hC}vcnr4Ip0fbnhY4xfii#pF*7W|X&5P5dSz+ZlYFUNxR_{~ha{-NU_l}=6DjZGQw(OVManN2)$a&lv4lgrMj~m}8dp^2#Vbn&N`4HW(QNiGssC(~PM_4D%|A}pOo!TO{-MdyM%}$JZS<Ka0pYj)olz1&I2$NrIOeH1bzBszsBY3oJ90nbmKg1tzye_Txm@Zs0_MI&pjV7~a0~+s07yhgdro5ixM$ip+^qf98k>(ywi;k=h9qx{30V7U`ye|L*A>(un)eS>rXmZ)a5w5bDX?5{(r8hOZR&PvJfV67xqf{|QqCP9t>0m+|w}(vxJ}sIkvOzH%9mq~HYXHf-)L~p}^X`MQB=_oRG%r_35f~PuraX!S+U3$9zRu)MUy%HB>d^CjGb`Q6l%ohkMPK}{8J()D2b}-Gx_NUzgIHnMBUiPw)k>NAbZf<&@+9ha$a-wTDNiSys$HL>;_G$;T{UY4aL|t+D1F{0#vENjdt7Pe0(vTabETvF*zA>gHq0EIBPL?k4csBlu9=lZ%WaK?SP6S-W8pspDjhUv1%%<Zg(+~srZ0a4Kk<E|p!I|-w(n_pH32Qr4@L)@F4Z<f^Yu~CYh<|Rh@lEjr@Vd>xLidy&~zS+GGvAOBXo!8CWOnOLWx)%vjBScf5U;&l9`H<sta7rK9=GUmN2a>Jk?SIkXy6UW?+f4s1v9<9B;3$9QcGj3PLVn!*8T0{_Q+8C$=5S`-5*Njlh%>q`<Iw`<##mz6Stq4C>E^%Ykk!j001WWD3lvT(N?`E4nUWYP%VD|GajMfw}9w2N8eCwO)7LniWW;>XzUssU#mgfON08!@|)u^yIwpgTgU?p3uTre-~tUZ_Q)<Arw7x4UYO`_hSKb<aJa-^rr5iZAa?!uC8P`jg$HNtT_GJq7w2%)sKeOB<Bp9FWE|gOvk`(xVG>s!(Z!BzAIRrE^AUhFiP><@Y&GHK)QkibHw5KK2$%`E6q{>^rr%7q5w+X|6<9`OpZ4?BPlwi>tO<YMXCwjeeTPsQ<fOgX)%%_9>xoPPe95^2vaD<fSl@2NS<TbjRA(f?*d=^y&M3Ww}Mmj@-TG3kT}sZ76wV}9OM)@X7G@C%h!4zPsa5GpGi$&qfEjDDhFmx3=~ZNZ7N8OAWH~`&ogqg^<%f~I+U2<4jhvAMG6Ql0NuaN>To`QMqVHAz5#iJ!+(VNdATz}pvvU;d!7zNr$vw@J$u~L-E}guxt;Ut>UV4p$XNZ{sFsW#pv{J!ff)|~*i|R)$gX+0npBrn19O9aPCo8^PFHb1j+o1`W#JHnet(Neg5I`CP=<6$m?X+hW$SEOyWZld%I%WK4uM#j7!YHd&6D(?d6^60S^g%PD_%&Ev-r<VtqXRw<mT!;Cy?f!%8T$gu<Q)bIGBmOw&}vyU;s9d1fQr2$m8-a(x>n%_^&}L-~+zfQBqA&zeg0~4+>FvBk#+vg})+gp*79O(+SNGakkvw7Q?+$baHefLU$%&OdjwT;LdJqx~w{I0av6^l?7>z75HbU@ed($kVG+Kivn=~K96|C8k3;4IFxo3>}jJdnn3x2LX33G_P6kJ#`wrcG*BEF=SyaxEf1lDnHa+A^&ONm`Tmn=i@tpW{AeGy25_vJT@m;tU7ocEj+}Yq3S*h5F*`cSFprridL8}`^XaniCnfp>b(62Mdn<}#ThS^O08jK+hwOg;{b#uvR#rvhD$o{7@zymO<Ftt1NQthnVqVJL_pYQL5zGS^nDL9LO%~@CcOCz!1XI|0a_VJ6-T?9m#4bpKJS}-WffmDxCkJPQrT&0N=@TgAp9AWC_7Y2ydL@LGTAJx!>FY&8q(3R{$Eiu*(_z2&r2|_N<!@I<-A<;=4Wcp$#5i!hz(kB+w$5e8s`J$|nK{-f2I?ThU#S$T&{f*5y3$(?k?p~{<fvr2nY(rTV6n4;IXUH`C0IE8m^z!`lbD(NLUz_JpX2}2BqknW6kh>rvrQAd1&nM~Z}yvkx`w`@0QL2ir5>rA!*7RelJi$}Kx1^}mN<^hpb4~=6($MyZsQCiolqYIE+6ULo_DG2v{E@Wu2!2;a%I;(_STgwNMJ|c(bKH2h&iuh{dtfbZuUdP1HiY_=$Zc>JO`Jp8typl?9*FYC7OXptuxp{T8*<%7h+P7j#*c&++IaZ#BNyVobCrW^di*b!q$HWwH0qI=|lDdkZbxHxCWKXvy<tH(~tHkxUJvPgR4g8VZu<X77Bon^D5oW!T$<gWa;8gG50P_xMLVU>>`$YB6hIoVkZKTkx*C9<n=!QiM5kiFl;FVE0q!vr>g*p|6n)*fddK4k7=Q>jVDB8fu^Cp5m%2$?+Lq-djN0y{gmn8*$DwZJC=MqnS3NmmYNu-dEOW8Z^k5;aO(>9<-N9K;KoW>x<8o`r!>QMfcw)6yzEWrA!su%ZY*GoAgYA{$3*<vfQ{&1)Bn_8MgQwwR~X>2A`sPn${d$y-l-GgwnLIjPZzJ?;jKpe=f9OP9?GwT0$bdh7IM72iZlhSXOJduc3&83O0WPvNM)KL^tAKMUI$1UPqyNCE=HT~Z~xu@($>xp0T}$(?owkU^}=wl^~IOiaiZuqp+CQd<ccy;pCqbeBP~wk9*4{cmDz7b7q^pZMs1e4+Y%boik9FvPYJ1YXy`iHrCG=Sgotuj!v;>#j~+?egk`EXA=3;%w`A9~j%(tYc-TC&eehlP0)2&rrHxE(%wc+N!UvVw)YqpHY+vnhuZ|qYf~?kavld%{?J>Iwf>hmM(GK}5-`klRH}8|K>)Bvp#RP8;*u<FVwR@9a?fQlN@z%=kG>k1L$2G3>kP@7dl(&%hYmZ*C5{rHs6$@2M#0Zob=%U=w;Vda%+p(B*vP$SJ&jL(pKuCriv$)xlvA<U%x9o#9Oky%vo~x-f5m5SUocfJu0H}N;Z(|A4mLFsmKA#2;9^i!%E3-PE>&WJA`HCcPpuly0^7+fQ*K(TN(0`Nuh4vS7u-=c5e=0bC!R}H(tt(vwshMiAro`ng+xVP+cOsdML|3zqx+Mc-ew#W+{|^J^rwL3xS2T2z@>17+mkwyQXn4P3nW$5Iw^__Z7?O1drbF*M-2yv&YDF{E4qQr-F3$U*35Nkg_`(0=)TL|(`x7Fx!4%`&jK20SgWX2+bFIl&%_6>(zR=WJR>-{B$alvaGbJ|R8I+9ZLJ6<e*70D`l5(MPT^Yk>_pmf8u`3S#D><#UOwX9>|1%N*{EBT((`0LE$K|pfXQD*$@YllwMK48gx{4oul0x6iU1)hROv<6(LP8=z*xKDr2ggp&9oYan6zdhdWnv>)D7atsbUneC$eM2!1!(3MNOL<nokv6V_9Jr+JYA4PC0)fM!tx@q-{5iFWMq}CN3BRw$x5ZZyqbQ#4RFg<kTodo!wo#TQ8<DySL(dU`rUy%oxuhG`POaXOv(CeG2`3v@V(1wQzLl7JN?J+@^)byUD+Si=d?3;|5e!@pg+*Kj}LOmtVYEgM1E1+E~<{>(l{0q#KMb{McIQ4lJrGSw$?pbLaufADsgzN^AwzG8zN5l&|TU2w93QeZvx+Hn4$obd$+k_rMwF&XXUO;O%InW9&fG!%B#m~be~cp07)*WYvbl3C`yQ5hq(|QGEWV6wH&n(57hr4A!nvl=CxRWo(8Bgo7dT?yNhIT(#smm$hww02&(>fOFSNyrlN)YLAsR)o(&R%PpATkP$ovgGMVEVhL7I;i^b>t_b|cI6tXV$YNAp{o~?c%Y7=Pgb{>R<u6zRZztdIe#S*2emR_BH*Qd?;nH{~n*_j;9K!w`Y=AIm1CXYU%ZPnRYR<v>lR^upubtK3J$E$>#1_^EMD%IC!<&qhalMI2}C{1UAdy3E;iN<#~vV}*k%FPhh?FDX1Muf3ys$=re3BN6UnKe81q34uIM^IoS#q85Tm)v{6C67_(31^7Cy-zX&x%yDVMa^+fJ0(0B3F2e^kR*u#=p(SOF-3CGUEe5-u{dd{T@?)J8&^>RZ+ihxDLj5~vd47X*6!@SwyIfsDa~#9ej4FLdu;-W)1#;`Xd$_t_LCcgeUp~12uQX#)aU2vFzc`MG3^|#|Hh-l$oVTC>;W%*;xW82AtKG(*o>)|^itGP<o+4GwR|+}viG#4dDYxR5IkIqvF_u3Xm{bvCP=mxDRY)QYeA`)F6n4`J{I{;DX|6vd`O<8V6NRZl%R-}nrLt(;qfn^(n$as*VtY$RfL^WbraMBm4~vO(?iwS^ihlRGJKvI-Gr_%h4TSvH3E96YS?Oy%f9Z;g@{v5x<!Z$g_zPeUrM8w1de?5z0{#Vjwz0Gjp7h}QJFz?kFQNg;Lj2B;y9cK>5Q*EI<m%9(5BJ6T#rQV$Ob5Gj>dvB4D?des=Ul&CP`S~igsQ_Iab02aT->hF~ZCruOwT1Ht`o9H@M1?6vkefZA=*goaM?=;WM<cu@MQmn?Y|2iRI79^W<imO71DF3Pdo0H{}8ezc|t@b2TAlp81Hv$UfFVo>dW|Ab$Frqw?^VF)QATo5z_azU&nOv=K8$z{#ARlnL=M=CyRgO|8U-V*AHqA&Ygb0`9K~)K;B8HSLL{&+<_x!2<X|r%cL!*M&Bgx3%tdZmXh{Tp0Eo@&_}XO=(bqX3?_GjbUtpgZHJ*OH6|)#v&xa`DGW9OAo@bUYCjxjvG+DPY<3>l+H&;Lo)Ht{2r6@D!z;tOn_v_egA=Q8<KCNfFDb;{I6WE<IPTxWLC94+TmyrpdiJma0p6-6+!Xs8vvpIIYX=bR&8_7)3p}<y<WBq$yt|@oMV$)`qBFHN$j1aC%$qk3JXCfg~1U~ilrW<s6E3jbDpW>|C{Gdah2Oi?Xu3g1)L5T>n9(pFHK%5A330gxpE>CB>@}i8d@Th!{_zUqXHzo`a!8(MlU98fmwKXPCyd{6~-I;`<K8f02ET^!>I_*hdzwn;Hl6hQ=?3*;{ivR{pJIXroaGraIM(nji1f*;S3-8CVxIFD)?6QB_KpHV9*T@!83R<!6Kh}(dAm}0@+}7X<X%cIrUH10|Rdev-R<UmvcDJ3r=F+<n)DTlqS&Ku<mTbDOP32n~|0yoz8Mff-!81axdK089qkq!l+2zG|4!&OF>g5?Ipf+26#jC)d!v>7%`p*s=AAVF(MVx{E@_+;x~Ph_?g5Tl72^TzrLDFi<-v9m+va5NW>}DCj!}Q(HBs$$BjjUQ4V5spJZah6%!R48#&Vwa@Km53m;1Xp^l+ixQix=7O}oy-LV&)Rl7j{74NHyJ&qi{Nd|!*N7Qsl8U--9TGrAv+_yMv2^q>?qLzDG!_<tR-YcG4n~NK{Lj-a)ltiVLEdH1j^X6;Fpb=$vtMN*jQxOUALXfhCmIw8y5uOO-gET|{wj?7;38!J*IUu4f1?NJe`sgndT4E9!`?t<16=o?RT;kwhLk18tcVMZuEQust60~)3F=Dl{gjkj~Y^r>kWf>@h#;$37H0C3NpR{93nKp%X<vXj{lykaZm?2mi|7dr)!Gxv0Bpf5-)e}%4Q24RxL)=DXm7jW)!@LnM*i#w15~>#wO;<cUrMQ5THrS>y6G(z8&>mE?z?lXrX3$23HBGq`WAXJ9h&t_N(ZYi#<BE~m3iGZO6rbwM`!v}(z;Za&K3unU(6fhp5ylpkCM{Pkmu|yc!~8(Lcukk7qWI**h>K6o>D%2V0_y5eksy_2Q%UBvK?63(Rpf3<Lt)8mqV_xmhAYfZ&_I#2kj)~I@dJ|jX$_0A_SF<zO`X3O!-MO(D{5f-PG#3A-eX@sw0f_x^@?&BW*r<#O2s*R+OZrpf9g>u3;NB@$7X!XvtS3F!J9Au=WtZOD~a-yf3A<c2-&q*U1yeke=jOm9GIfi?}2e^V&yW(+`SIB0TC4_m?Z>S{6V=R$o`XxK~aH!iYe({JSu>u70=WZy!ZV1_QMGup+nE<`b#&1vp3U&Yd+i#JMluBJdgj=3;3jdVv!ejUw4$PiFlI?#XuOC0k;uCgbU(>3W<6TI16~;@H@56G3R89L)5L!>&}rMHv`0w1q2EVG!ha6|M)xDyFtnA4aLyz(;JwTsgQ=VaJcfqu>L;4A?t-pZ-g8s6iqPVMjuDniSw4$_u9~(+P0G^TQy))+E`lKQ8L!&*&qz72(Sk9X%nK&zl%v~XmAqe%4Q*WlH!DlTmTH3xceMt;glHd+(_o7CbNKy8L1NPQchNV2HmWJ&Tf@vqSpR}k{^I24REX^3Q7vHFNRL>IDo-lNgQt}>|OfT^z;R2DKEj`Lv55jYFx|8*#-EhnR(pcv-k9<Jf#8o0qw)D%Te=EtucF^QlPyiBnPij5TNyajbBU!LB;8JBp%ZbgK!;o8a$=bO#stk9?w_5@XLnh5+r|dx?rZg7PVoAo5u2#(f~Q6^vnBMc0zhpbi`sw^|8anyO_Y(wa=7#oq0tY*|GOgD`1Pw&fe+6pqo9S^<TsygQM}{2K__;lHwVSSSm(YwYR-PFB-eo+X9~z(75$L2EnBG_}j^;4S=&Dc|K)pnW}Ry(jxBc^C<I0%YwfYA4>r;wiEH<YZ>t%LzDx0$<{~Q4nw&q&)8`gESo6vi>4s?Dqeu!12LfcA@;=E3tF=tg@52Cy0udd8=T6J4rfAhHP*r{Okl0;Jg0O&_b`WTZe~sSTh*MYZBC$f+;mxUNW%a;Zz3Y3fzLXl61E1?IN3>QNZ4hzkJIFUh>U8%A&wELMK{m;0Zly%Ie-n|r|EHsP_Xs3pkG;}*=210msKn}Xm?BiigZu&1pUuEvnuU(H<zY)W}+@_e*G)ZG~WV2fXuQX<<UP7nT4_kaQpMYtw26=_ofwtIfawk8nUU9@iOFNReIIX+E%0I!vtm7dts2m`Du!UWMDK{tKX6|JcB`mni>4VdOvPZ!}_fQFnIx!Z$2;SQEa*0D2-gTX*vtyuW+_3w@pDm<iy*KoU;~!heEvvmWae`)%!RLs=mT-z)riDyUaP^4gSNS{uOqa?dRv(Q%NltMos*-+XSK4YXb~J4%#p)|8QYI$dzHAA@-lUHT;JDpJ&nG5%?ts;go^Z&TqjeEp-&IOV5}?>@v96+c_V$>pRR1Xv3N?-ei>|r)k`^G~2@#9ZEt;YEhfmv!rQUeBvf$>`i*tR~fQ6fep|N{id7A!9Mo`ok`=c)E1P3m5?PV&YK#9<-~SIWWt*lpdq{J@e4x!CuE-yd_~dx8I1}zJ*%T#ixk6{XS*D}v=|-d!@WQs*}uL?>ck4l-ND{4Tn8Nx6?&!8X<sWZj|`Chr8o^ZM~ys|#LQX2hW_j!Bi9uA`Fu^^ayxtHVgETR&bI0h_DDDvbyogx`@&ksynDjbc-$6YvWrTHw&0ZX;#t=3a2f7HZRO~3=T;=TFT+)Usgqeb{194{GP-aGB^KBLa%vL5JnV|i&rV$@F+?+{7GtVqeTXf_xO9Vbd1+z<LlvxaV1|>R+_~4d{V2SJWmxs$FZh_K!_)#f2Wk$*w&^N>fL&PQ%f*)KJi@zDivox?qU{SZX%3@0R0g)=QNqMThKc3C1Ok$=3eb(RQZ22fB&FKt7%MreVXUqKsZS@0E00<~TYxe4p3Dl=0O5>w-ESdSYY=$E=%_#lQ&t696{#vESs_>D2N6+>brG(bq;uW*1zro&tsdNX+N4jI25ablq0qeW^9tYCODYAPmhhF6$PXF=7GZOuUHYb|$N>$3LNW8!JZ!3oMY)#`Gz_GW5qfd~Bz_hqHtQpOGaXoSv0DL1X(=#DgAQ0?0UeAw;&k+o?Yf4hsFdVuuGc3y`LO}A*rklzJ~r8y<?6j3J^z<ZeE6Q%0-_*H*`BJ_LlbD{;ea?IpXWNlyjg~Y60!d1*{PH3rj%;o6zQM%B~Q=e1RTwE(hPjv^Xp<p8*`m28tetf);6?l6j+oTjy;G7d#;*m%Fi`nnJkFnE;&T^sJGM%bUR`uu9SSxqlbCDk07dN5n*5*CX<kdW*&u5_tuL5Jn`&Z;5ipwo;E9GHzE^}P~$-lVQ9}4?DG8JL9Z6)0#I%Q99+|b`5HH@6+ZA0_qt6$E2d3{rS}*jXQC!-34#zP@12ik3WzE~=IsuQAj(=*<XGcDuc+sfsW!lf;EKkqGxgQp)`S>4BUjM?htwEjjykVc5@)O|v4J?N8CZ86NvY^%Y^($@*_}ZM0*M52f@D*1XFVboE4ya_T%qjr2CUf64kO9;unTSR@RvY>H_Fq?^sqEYZTdPfB%>(c&v)V@vss5R(|RxZnHe^0Pni2dAK!&9)Ty;>mmpkn_=4H{tXU5EwG<In3}+BHQ^{W*-aShff0tJ^m8L*w$;FY`5G6fmqGDK_4_S<8WwL=h7VJC0q`l&-z}`c*SEcRFxci`}tWsfGt0Z_XKiUoi(M$@7)1Zv18i4-M@ysG<$1NECi8x7UUBw~+8erD#m8~2{P5mU!r=Dd!)!xl$Pt1rk@TGM#fI)wAvurDWzUZIP>8F5y#%^Sa;8v+w)|qvsu%_T)x+tGDRqgU$Lq4kl4C&lzE@siS>{&O&9s|W_)6VI}&HPrt&^#3}41)Bg`YsWy&-PCEP<r9peUGccGXbF9jhVGCF!9s0ce06ifw)$KyrJGnvsRUxKg!=5m{86va#GHQdn0f902&~TDtr%s^X}fa`WL=;a>F;O9RQAls{0=<^-e%MHjIG{i@EUzepGqFKn#Oo@tTVER#2Z>z26{tGPw#>FJ^@HB&nzY*}X~{82l;c8iSrxP^Hm*tc_hpi!i<dE<-Wdu2l<UQ0juJ#22`&PeG6^u$Hd(9E?Op*2*Wz$Kz!my6==xQ`*8`BJd1gzP8bM9sC*8O-`(qSjMN8NOXe;|BHr#!m%HB0Gb=rYL%m-{jlQ{#J!k$%QaW3#4)ckf{$BC<hEG_QYz*F584wv_^EE7?8O4s$7U6`FW#%Fv6Q^|Gq8dB9C#_;YBv!u${RAVoDRE@i=&~e&uwUy4?SAOW~V}xXnUU6k_`lvG|O-20X@l%JHUL!7}#g%*3J-bG>DM{S{qljHZ4d-=OtWT<sNLE=xhRZN~d>;$9ad@CeO#|w|<85v~?<xJdydpLRqvX4u<AX*x-F&KE0uo+F1u{mYQsnT8xULIT7V!+;NYYj;bRus5H<PbTyZq+KLgn8jC_#dwgTV!Yq1BM=qR;N?NAnD<Ojbo>??V^(HiFqs9<v-Jx1=;v6m7su0LOV!nZII{~N2G2CuX)z_^qxLgm6Iw5gaJs(9Hp%PyXZMkSIS{Lg|P${s$qA92^ju%O129-fcQ|ydo1?@R|_3%O8=)&Nwqvcp!%1dROK{XkEBv<uVJ0Opl9j5W@x8I^x3Rh!C&f6Uo7cNjlrDVfd**c+0V=kF<Wg~N@#T05tRU17gA4ict{JTp^N~0&Z@l9%RPfx>BC`laWG1VjIHD?Nw>>d*%kDw@#xYj7`7NwT|<wdWHn{ZA4FLS{+i_x_Lwn}=K?1oOQEf_rBV{gVhK*EjhOXoPVQ|T-%b<ehyDm=5V{m}!;;5px<Xqk0fNP>JM9rfjf=D26@H>cl$*xHnWz!`~bD~FkOj>O7_St?bMI$fvYiag|rQVILZgvRfpCi-KTluS9L_W)>Zk;0DIB~y;R)vNJQ5SWoPdL@uDqZvf)b{}dX%XsH0f9($(Tf5D$BG>@&LMIujY69X{Ml>wl3%XHHK59N}@y6soj^IAY$}LoYI;bTCSDiRemE?vH&06z~gvP<>F204LAbpjMXl|6GwE&^jO!ky)Yq2+D_d%t;#cz3*kKvenhcP&wBU~O&)aDI4c~duoQYr7y3TGUW7clgeOpJqIMI4@?481yIcH;iE1f{Hf0Fa=;Q#l@{yLTx#wkSP~cbbzMaSB5?H@Oho0)IU(n`}a5Nx~%z2;{UZcT~~r2jzYNWYk$aH<wa6=4m!Qhf`xX@PMeO53PQd=yuF;O;gp`!HVL`xV1c{fMy=t29tz0{3+K-Z~bP!qH8<4_R&aG@4#MoX(@~N)^Ox6L}PQ|fj~Q3YqYCwSlpGkGV0{X0P}n~rTS!j8PP9aVn4aB%%<No^IUY+8L_z`g;{#}5hn&|%g284{W`@ahLrCxLAtpw*m>X36_+czSb9%m5)Ov)YQw&7;=s5gNPEt6h0qU$eeUQtn)%pgpJXmn7P+TE8|KSZqmSJJjF5}ZIq|xw%MY)}UZl?(^lm!|UXNGlQ&}peHB69ivvL4T*pE0AEuXXyb}z=ataGE}3Bqyi32Fn*u;wNJvy^0<n;?31BHxxP+PvlfuO6<M!(uxf$uj5657gi0HSIt;DonCwGD9tCEHZR&n7C}XkimcJ_i51c0`Zp#q=A2+N)Wne2}TFAu~UJypC$yYOf2Eb#44bVhmQgNh&?ckPC*puEj5=ib6~<~xcfB1I}6St0o%sey?eL`%vm-M99WzJ`%wfuQPoJVfTj>4>ZNLOhwp}c%AcLUwvH_3mJnCx#*hzm6hJ3_k)3)`l+(Ug>Mg4(O_ap7dfS^UP3;ON9x_`z4ta)D+nAJoN=w^6aCiZbifNneKno1e=B#hZOSV4ETiMeCJu;UJR${vZoPIvF>uU-1%n7GB9!g-S6l^6%)-n=c5<R1W|8x^HD6HgHNz~b3wj-cX^-YQnkH<WhQk0VFAzki7)uWg~7orlp+$#*XEq?(94oere08ri@?daQykEgTH!FwJHZT#;PU~WFGh-#d?L=V`#xd9vll^L0p9D*sy!`v;G?Wyv(28)ekeHiRsov)h$0%9&UG$`l?b5`@f6U&6|R|bD>=VrN?Hue8^WAty**@|B}JX*<uMQ{D~F@%p(gKNGg=vJbCSSDTE&;!_KaJ}$jpdht%n56N@-ZiZ@S+mq-j51?fVoD|!t{i0~|Hw!~`U!w^xjGgdgjr>hv7}piBF<-8#kKFB%B2P(nCZEeYr#5i8r?S(q}MJ9U{n>??R^GC(BWkd52YfT;e$m{H9)t%p&=PXMh|=uF3ETwV!4XOlRj)U4uMLj;V=Uq-&4LdDt838zW2zGP6vv5uD4X_-JgmZIqUZJnM(r|@+e?b;NYK8p#NQJH{=@IFc4umb5T4_0f){+m`g&^^O-Q4Bdt-`#hxKTLU#D8ba>A~Fl>0ZaNA;KxCou<ZhIU{EUJbeH1id{%mEx9m4dc>jK3bk^_8}h=aqA(5v&U|lGD`nDIfn^a}f5<eq0j7p4L`bc1wXBT$x=Qf{y;gD-QR(6Zc>Rprriuy>SxqCA!mFty&?sw3`m3e%fRZ9^T<sN5J`9&R-75@Jr<e4okQy?<Ec@M;GE2@e}ZSiLZ&6h*+-FrSi6Tv2NIZ{`nT#ZIo_HV!^!3v(o^>=N8Cb(Azf{0_0mrOY^%t3sE!Ta?$HsxIF@`s8@4$bR`}oJ&EK1{c;{=eUb=AC}^Aj+8>39ZTWz4&2DjuH~eCjgd{yE$yOrN+18S0-kb{5teR**Rf$|U^A1<zg)|OiUZB{`0t{hYfww;SPPJ_cp4ktS-(F<vXN%_hwN>m3hEN0$3eq~DsVw#P4@(}RZe?4Yup^LXzE=5|G(IZiw=t!pXaEtz83hl2WG@w+WIil_&gIt^O<$5i*_KHFv=@17M`F&VTt%u(_32NOY}DwCVc(AzG>nz!pBPCJVX^d#><vBeOE+{+W(f3ke7}vw)dONiGI-Pew>`SA3FFw%u`M5wvp4V$7@P}5@-q5lUu1dz(<$jgJ!Z`-R|2-)0_f8{<i~U<sTejo$Fdl<n)!*rW|f~(#{&Ivk%_|-Wg+-mNdK+;@7_DT_o72+Sd>tQjiCop<Isu%L0n*6jd{i0m1wC1HM(1A1mE6|848sDhK|@h>FPb}H6TZ?oBwd2y<p$Orm4}xsdm9)!$HC%jCb|y9lxN)i`xmp3mPUe44AB-+d~`&K5$Bi0C*=~BcQ<ra}<pyOVJ|6;4>6(N_I03ouQz^e&iF%!>}N~a_AM1^i>WFt@thzhiJfmgZ~^tl+{YMIi)T&46lpNG*VpMdmImA8XOkI6H$|pyBg#6!wi`|anPbGd7@MwW<!{6b8(wqD8n~lr;Yf(!`{Onp9aHRUOSgG%7$*^32{l}nf@R{^$6jbh$#DLr<5lX<KrHr)cKUvofiJnhxR)o3Jl4-t@%#qv6Iat2*m?{E2XP$YS&`?()fc7v9~A5<9?lJp_G%v0@;WW1Z>e5O~T+~n*HjcvJ{Y}JAGpVqBe>vIG|UX9O^v~!;}2#GDKhUR~_dP59%gDkv^npmC6aROFg%pqoN;bbUU*wdLx4IhDmeN@i1P@flFw$Je0<k7PwHqy1;Ns$dr%ry&~hbCSgnJUh}SL%#?kDEZ`s}%OxD-#r~;H!}F}cmRDnd47is)zU~wMc7=$kqXynG@YzlSneqC=hvsn)s9bpKESc-+BU+}8_z5@<M^kZmzyC+Ud2wh3Xeh?(=Kg1t(P;AAUfur=P2ah%w*V)ngeLQ^DxW<ZQ5ytMCWCC_U7t(_BOv4U3=FtZiVR?mOr3iC#lo%@0$Q2NoLx1(M^P`EUnQXnG{PSSk2o|K2ra;&Q*Gu#gd}MZ;T!iU>@q+$B*|2T&`KxJZ`>oHcPTWk$8_)?O{=Fb^^>Yc=*ND97{I~3%jx0ZoXiPT==1ZAI#9j(S@6`Hci)TN-p&1pM>S{TEAy;$k{p*0<H3zRAC)tF+d66jgmV6rL{xkJhRXG#0lb2FwWv@JgX~uz>rN}_wLQNnU2~!RAohecpc3g@jW>sT-_W7^i>)Jk;dV2e2tS6CnEbD!BOboJR8Kk`zRVD*n~LOl^()LbaLmED1sU}P2<*{7<e#{63;Pw#n)qM$lRZw9aqu1VQ=KGGCL-7<nmMb0Ns<_3S^W^6M4a$TiL+FapM$+3`PtNqtBQ(*W88TmMB`zZ`1wCI;opM_J~%BOdE_$0hKtt)M<)S<c&<~=wZE2E!y457gb+{+2<y%QI_LLMA{;cen+t-K;Sqrz=0mpD>44Im7oK{EqZV1iYwX{oOSG}_N-*&3R3A2M7G6<kMs4r3@qSyVap$aKTmo%H(#-AcAVWOIUl-av`Mj4c#fY5MJws=;)KLzQ*x!t@7Ed9_6WIo=cj=4L9;-g>Jt*r*;GMOlkN_;{6%PD=eol_@tmyTv^;wV79-6KP%qj<~?pntvV%2g`<1HY38lx-HP(pT<_qCv6o4I@p>U+>`lBi~N47bC+!3Wc78a}9X7(rr5)(8n73|z>{2Sx8W^Fgxz;2$I#zqmTYyz378N^s46Z{2+!3e}!KfL8J7mI}hd?>l+`;Rz29;Bkmy_t$!d7`8#cR_`B%CDk=`ei*VI3u5Rlh`RF@%Ii1;RwSdA#vg(n@1XQX49g>{E;K}0wjz|fl<oSw`+Iq07+~<oP_`Qdbod-(6nScr-|)x~nKnc$%yVSuxEvY!C%iB`Vrel9Gl-vB3Jn^R^3myDwRCL!c0Eohwxc=@!}FAhmoOh{2Jlq0m)!JlAF(1hz2Ed><AqV-2*8M8=g$vA`;DY&i9k<hlC^CZj3Gs}!i=SQs)$XF?iPR=8rq5>YU7&Ky<%9OZOQ`npMU`kA>jHG=@aah$wg`?SrtKdb-~l`gspUh#=i2d=7B&tmW8^Rd2j}u8_7-kO&U&z2)g^psL~X8&V(P5%1vqIMpv&Iy61g*NBiw8#_$CVOQBmCCVMWT_<}X9cJu1Cw$^V&jBhqIq-P}TDVyS@nKX#1ekxj$%yYqC7&KVnz5HCv7)&WeeM6g7Ys@5CkPv+J^C5vX*3Fqnssm;?H$8uK78!0J<QSwDx3m`;i1>KzDF^_N8H&lUmF}X5QXrMONUborMI0s=(C{x!CARp5@Ji>ZBf^yDAp{1k<KR=lT|YI!W3yU3sY7OGsVP%LGcOTAJtEht9r>Wx?=@pxJ;61k1R0g#bqT4Dwin|s4&?Sg+wz7xgHGznbTu$8PL}1-qPl{p_g-eF7>}DV{-=&4KY1i7`4cOI)XB|6_@UapU5}m@Mr01|D}S>!dc<A9!*U%Q0FoYP@kCIng2}S>ISsS-0-gVy)pqHiF$v-^Uh)qm@b^#$TNiH|w%CuvZRqfO<P2^WfWS@|yvU`6oIzBNeON^RjZ2C_f~B{?J<v6)&2EWwzKx>&t|Bv7qVTq&aRW%sB!0*P1Cm5^aL=CtnG2L{CB>|R-<X{i$;#uBZpx5II;SQE;0r&Bz)5<Q#uz>zqEt*JU(pvj&`!Y!d9w}^clkGyk(LD0hwu%NXUJEyBR@AvkX0yG)o%qJcLYpUxX1CWM5T5~O~8G?O{4_d*>r4Ll76-c-A_iDkfX8kO+@&Y;tZE}+&!N(+od|djJA7xeg|=fbbjW=bx5bcWwcwgROZ>mEedK>px*b@=U>rllNACcU|k~0r>j3(6@xX9U<L~n*KG0v1|9%>m#~5>O%&FQD>bhEL0vvJkST2KD5Z4-ZgZ@dX;Y(64ZzM7q9GxtG89!!iJV4vw?okb4ki_sQr`-z>Qs#}L|9`C5m(6U-0~v96V;Mruy%Gr<EVPUG4>jS0rDh19Qjn;ThWsHK18PX?BCPay5tusA(o0W8N?66C_jh90UJ}KxS;Dn1wTCdB38+<3}6?jPsYPYh{NoT-Bh^()&2JYBEVNaSRVFOL53Q>6|!-A(vC*d)`2PDoT5v5R*;8KkkKD}k~(L|F6kNmZOBN$nKUYHL%ih12vo-Rk)g!6YO7NX%H^{smyjtAb!}o`9tA(~4llKZaQ6dD%;Mft-7wHG0U*w4P|&#eLqlVlLeQV9?0x~p{*_rgd|J$W$Q8pTYK}qaaEL;I=rruZxlV&bt`?1!ZUFfT4gOm9mmp>(?~LCgO`52R8c%-dB|%Ynd{0pBf>Q9a^fYzw+Qq1B&6Uv=^s$IrhgCcYUm5C$<Q*s`TWX0Y`pW2RUpxGQ=#}-bC-3H^PHbp}`S4mn+!AsfKXrQn_-B~0>DtyHWd4JULRQx=@cD>>QX`?W8|)}uD<oZndwtJi{S0Fq{y;fo0w;3?p!7z9LW0}b14X^@TTGU8HE!2vfoV_cB-hRMaXfZeY~EuIb#z1C*5&%ehzWwZ*ZZ#e3~h#ECBpz#UjXobK#k&93*fRAK5Bp~rOc5*k-br}xDl=nw%Lc^C#Ns)9e;BIwy2s3`TF!IRcdZj&4L4Ttfw-66-XDB;<=fp1SV}pr*i<-B-RAMC#Vl69^61qQ>%TsrFjrBp4(aRnU*RYDe;&Wq_k+o;4ipOe!B7bl8~oiA!5DXQjv0{6g1=Pw<kwLkww^1ghsD0Mv4uiN9)OK_=?KP$$KGR+kbBfXph~mgsV0}C%H0G1Qy52H*!Ujc(>m8lDAC1VU56>oZY&X2&)xx@WrV5<8#a5i5!sFSEx|@IoBi>t0o3{5L`;2CLOl8PoninXPtmpE!RF9ZfcN-t&2VE+X0hL4%go})p-FqkR8dV>~?h{IK!&Y-P8lcAx}<Hp4|G^=aK^ZXKK7LH<dxpvbbXeRV?mSc9v9r2dubZLs>38&Snr>R5#u65I<Bh^<?<~D3%iC&SOas6AP0Zp7bVV5`VljPTc<jUMy=0aF_tSb`{xC)Zt{%J!Wd|Ww{3%NSQ%DGU|W|h}<Yf!0=O}okVDFW(&k1$hWZGI`TsKuUI-GYjYsIwVEtr({|2a3DC1K2xVJ@WcY~}J1viyX2^|TTBBfp7uCc>t{<LthAr<}a81E709^(8_&Ho(WnQ1MWnHM%aNY{9G#XMq=9vrYki-4xG5O&bd?^4b#|Sb1y#*k)>gm9|+;%}<xYJ!%Uw0ujN6yWveie|a8kNRHku<>AS@`Bxq!f+gcTsGQ@bTgom^&G>%jK8Jt_(Qk9o8N#DgWZh$ubD>%oSf_k9{b{6a{J_-J+yFuZwmF>8CN>{3xR-8fgt9217k5fr4dT0!QtIR{WqfG3+yi|8rR;+h+t=rvT*`_uUceiIoHHJ-lucO+BqzwjlK43lz<0si^NOX?%?{*%j$*@lVW^(O8sB5d3i6ng9-UP-I|N^3l<H-b-A1_%WQv`lB(D%^Oq%l+fr&Zn1v6f6NosH2?E9=wmz3_MB&~<D<bB4Pe(4!d{foAAdd;+-&Y(=}sV$ojb)OQ<tVS5m{ZzawwRVfd38PILa{!3ImL;x&k8LFHrrk)oe!b{8+gZUOWD~Wj!4UDd4YnJFRfQNAb8+Y?Q-t$@svLK4l|bUS6lACJ_ec|5`mOFv5p{Cn&O_C0~rZ0itUw?nOm}zY?fl%gJ2l%M2WsN$Y@xN(S%*n~cK9WfYS&T5Tj9(1SceZ?bTjyJ!<4N5<*%=>d7hb57W@>w%JEBN27P{+8H72gs3BkJMHlVPV(PA=N?H_JR`F1u1&oc1FaitpKz?h|2R$)5@2NIxh#jMy3+@Y8=nia`YH57m~C^zZj7m0x;S3Zbd7ref$E86)Bq8ynY6DJrRGJf+{}w&160n{hyZgwrSNkRC!OS2bYH4jk+3u2y~3th1eZJc7NJ)JEjez;==W^l@_Y5WmowhS23>nIdgF$%nNX1ov{#pMlNy2=GCYr+6WlW#^aXQ*dO>uBubSO3zFADRw7lLQ4%umd3@oiW`odjMbRod=aP{hSgXXP1^*{hnt(WfOwh0q`qw6nnAXes=L_m#n+M30Mx`(g)`dm2QtjMD2mTNZ97Q+oCF%$@{P-27E=7xnm6FCn@V0X<?4dQ8Qi38_UFI~wdQKWIyic4VlZfi_(EO^C0P>9-m=;Usm1`G8iQ=pk5P!Dl2>Q9q2<{H|(P6W~jYH$GH+bz_j8;TPEC0b-ppm*|Yt3O#4D*>@WHDd+6<;fhHYQ>>6_A|>SL^YEgUw#M2BH;>`_8>4@~||k#`!HEY8RpJNv)F?HU+zt94V>%j1zX@xc0Esk^)hvlVFAoKfugc9_1M{Mw;+MX|(aG0q}F>7K}1=rKBAd4w@+Y0Iu;-Xxz8Zqhh!<A+b@zpu&n&ifB%u*9~%uKnDa97W|Iq|6be5yI60Ws-j8D7W5nJU9c*dzaT~m(cU?P=!F@aW;9#DHtws_$i!rYpYzGRB-6Ayq@Ut+AJh4KG91_sR6?{3!xA~$>PBP%Pa*bOf06Uq<-=t5LYM)*Xp1fv(nv0Lp~p&1YEtqWo1geZ++p2o55R4ZAjgs;=K3q!3*so`z!Kjv7|+7gO&EP+l|}5wv5#@QS2{}kP+^|YjuM_F=<sbgXvPe&n}PatIf%~62(r%W8n4|pzmtY?W_j(yC?<55Jfy(h;tJ+~v{oM-I*gAUy(=)v-o|*BQB%<m)a_3_jQCzcZ6e6I<Iq99@X#;c-qVlgB!7)xeb}PW@$uqd!+ZnkJ9syCaszys6jz-UNZ=+PpMw{qb_tu5iACxqXHm9^G9`KA*iOV^MLDHpAmnRGf|7t?nh#<UunWH%Vx}i>V)G)$n$Ap~Lr2T}QBNo{a%}5~{cYF^`CncP8Db30V-LaO_lebS{72?b`=hQ!M^8rohO{ssbMa5)4#~$IeEQc3<-R}C<HcB<Rf2$|D0yF@<!#VsS3V+mb=Qb>qYvkiL@)zvcP-Zc6XpJ!mP$-8&{gD{MILm2A%AhA+<Tv<kE(^?kop+nlLoY4Y;{C5x+IPDq8U}6ZAlxrUF`4wnM>CT_N-U^#1j$@6CpK{XzWk+Ju1c=g)W|Pm|17?r+B8r$L+q#u0sbord7m%yY8>Z@Mqzo)piYORn9>)X#5!8_*(StRVaH^$n!#kQVt(mJ$;sUZbvJDU}aUx9k;tZ?KQEnMBlQ!m7Yc6vO{3OZtBadB!NuCBuTp>a|}oSn*RgzxvYDON?(nVlJ3KKLbv5stqV+CoXG8%OMIBvO6O1Fd59AMKz$~ST%8DA?6dc~8Rb>ufDF(qy|iDr?;_*Ukv~fdGK9hz-$!B;g#e`bs%vt+vQX`K-#~En96>SB#nU&x_$@-_jg+@V_CrwbBN~(Ww@qT-q@O`)vFX-0NBVHd)tRb4TBZmH%;>CJqdi{n6paV;u^=Y;Sox>Qi?nJ%nw|n;jiZFNk@y@Ri@bfKhZjy87<ri$0#I}J*lKetmT#|nI1gBr0Y(cR7#QTp$CBksUXKRZsSIpDt%Hp(s6UXOWIGAR;)*8j3jNrcOU_ef(H>p~SaKmX%Ykj^kEEb~iIU;V_crQUq;(vwo|E^;lsdZQKYi~P;$EVidl5u}F5FFJjAFs(5$FUJh5)WD@E9u+oP+fy;6YgB40#^(z(fTFYydSLw$C^23)CjflL6V?s52U|dN+ELlS-F}X*4qIMwv`WqKPGy=g+8bi=$F5g|44`IZH-Wr3Ruc@b9VBvIq?yT^=fIK)Lki-yf@M^%1ysNr4#<9C;sQ+?n^=r}Q;`nz;Svy~$L<eHfW&_T@t@q$joU=_JB4Ci$}dZe~awx=Hr)kB>2#f({MVS6VxqbmD`cCkV$}{2liH+ykO8#yZlxdh|A%NaOaaN6Y*T&*a7sAH<FVl?M6DLOJ&vDM-YJB3Uw>fxmyfl(WnXA1B+9f0J1hz6lD7%!AwYZG^y~=2%KII!TViJn%uh8iQH!uFLWtoJu_Vp)^Is0wjAf_)j&Dge0rC0`JZn8P(hQeh*Xwkb}gM*h$P{JTJnE$kh`$2^0|-!*D^BeL!3ETw0B(CJOE-uDIK<(Tv{XRq@aodiok$FUGAcN`BMmmv)Zfa=!66OA%A#xZ50Qh^OKaHtLeHJTm;mq>S+btf^lqVo)nUH&>W=bJ^yt9F+u#1c+Uc8OPTK@{IOjL7y&>cRR9b52egES%V6kY86?j7$Vo?fMOJ|L|#9RHXjnRUNZq4Mn201J$d52XXNB0(;Fgyy)nI86SyFyMUP$y;Ex0xG80LM%>pRNC?B$CL{94ER`_mS8_Xy^<LQ79ifC(oGp0qrtup4yU&$6RDBUbW+_}^gFSz9!+*nh$(b&Vp<@23{;_Ayse3SH1Bn$*6t(`?ip80dD&zV%O6w4{7&n?&Mf~g3C9u2b*ltKZ-df)1E1Z$-CF2AMS;w^Ce{;z#ZVw^ovuA=|};J0x64Dw?FqQbKmo1e*c;=d88Vcs^{YCW?Iol^(TFvbV~Js@I$RhOaE9nB)S{?EQ@G{Q8%=LMcMWA)m4-JJW)_nF*V^XG?<TWfN$1~PPz$$xR+8AV9iK^des<3TQ3!}BbeB(K~IVG5^jH6vV33FgxJXJlXB;vpAuGmi)lx${J>;8Ll}JGq(a;V%-t&cWOf^9(M~9(-$1($G)d!v%Z{9cB>^H>+4a(}m!I)!t}wxV9psvpLW|X2y-%6#ug+<)EeR0U(!F5m(C$^fCa0Ti>5EtPB^QoA<`c+-x_u!)g@z9g-}g%m2CVxYz)*gi}@s+u`y8W|g>6vkLl(d#v;!qm3ze&f!t)(}E>#9v}A*J^L<(RKx9Ks9F)Ws>@<U0M2{`^Nv!(T53IM(IYGek(W1op|t6bTEm5&CB+|1qD^cvhTV{Em5L_}KM^rjN-0Kqw;>(EuK|W~lodi4^578MsGTdXYzKib=cr7_<9A%CM5}Y8(nLjx^O^+i0B|ZU2`7}t1%dUy5brdbl^yevr%QQ76wqRi5U9|#g3j#1RHw+)mY9B}Q@4jAXzih{E5%VlkG=v7e{AB+|0Fob$y>eUlUiAb;6R(IW6H&#{Ui}WV4*YFk|8xE#{$Wk$X1oGvRLl=bf$>cj?uf_+2oSQIEzO%#af6>T-RdF9H4^JJ=Ka`0({^ZJjx-hY?2v|38AbSn!DR2jh>bFo~1~WCCK8?e<+!b$?N=qrK1)%SX9_WmzFNcnTO)~JCQE+b{B5-=jAm+wbh?bSn)wO96U6d47mr3N~B2m-tGpi-T=eJy(;C6{xk{;gPYAS@DaOND&2k>!Y7DWhPA!hGWj{*#U1%H?j%Gw0&2HIfNd5CU@>Eea{wDX$TwjKFeVT;Tl&@xg9HV@pa5Y2nn}pZ6YvGU&S*5R{iUY^QUC~{M?keh0|!=jcn=Uo-?S*Y?+N--8EBXaC@S@k8WxS1tM;Xsu{ru7zt6bbLDooO*!(~1o?$Z1a--6WXmsI4(g@$OaBGPUN5pV>X_|1{{-0b9c~}o@;)?D|D^(0&9yB?ohAI0O1*8m}JU_%^cP3AlbvboU!>_s`W5>3=9~PdY0#AbP2Jsx&_e><8=M7m!ao~H4rRWp9iwV)k9fJq;3IDt@*cX;CDh3UBl?W@k@90}uUryjav9B$VNd!y}=d1D><|qPAowRWocJCoNgzivskNoYz&18spCnO;+N9eWGgs4e>oczK?-`re6UEguOZQ`Ea^Zh77RbN6?v?;>ub;xY)b74#?)Q&7l@O<u>^G9vBc@<ticj%_vKzO$RBh3v1mSa%{g%dB4sgVpyqI~UL1^)zn%c?(@d{R7+u467U_F88)_cf!ElZ*{*Ql5Ol)z1x^??rZ4pDwu-<Vd>n*~{|#3ZTTCF{VcxOcL%e25rI%?ZWN+6;i(kT5aMYKQ*Q|pbbe<{#uQ0-K6bIfItTldDENzoG`MCH~G`=tD;}I_-RFR*a>gv?S`(rY6mQ2%)1(Wjy@FCjBA@{@*P>3!6Ylfj*{hX{M-*Y`RLGaLUu+tqwnb`-48O-WO1LN{|`G-N`EA=W<-8Nt%y*(O%K@q?oQ>p<YNAjB}}m#-diW*eq9J6aSy{Km5?S%pG1in;$!{g-FU?UXdp8|@_|`A4w#V3b0JD{XtQZ-(~951@I(=Dw-see>nrF`H`<d}?E9GNTczX(cODT!mhC_5r6L|PW!_mGPlJQc75v84z-iP>l<T*#5yB_}4~aZj=S%pev+A8hEbVWc;V>fyis<x85Q&M5Z*EDnj;PM;I)Gn^4B!<*I_SF^iE}TlYcN-R5w00+_n&+!5JC@Bx%GmOFBly|S*unLzX*!Vt$#jXCj=*30YT&}nIXX?B7k%~kn?7+X(Lb@4L<PLx&E*LxHR?z3FW_ORX4pf&lA-F7ye|(faj+KH`g?7Bu~ES|24n=OVpT5ofRysOhdOO%*&6YE+kp!TDV83kJyMj2nedV1YzXG#*V#3kHf(2Yh+}`{RuCV{0D;v$Ran64aJpeDA#G-E)ZMHgMaQy!(+fdqg5SjKQ{Owv`JNpLcp|R&1$l$Yrr@R#h~(orjm%bne8!e;-(*V*z<dfiOPZdvKI}yLbI^1C#drLKzWwL`PS<U{H0Ay*;AbA2LAlkkIsy_3Lgcp&KKWU#cI9t8ssNB;gp?yScojP6{D0%AvgjJM__p5nfBszZNJtuy8)G!6mZgMQ6%rBCk<^C5T~c|q>Vprpi|clZo_V;?1EiT<2XdZ^hA=|$<0_QrAIWpU@n;e2hA>6+M7oQztZs<?kGTMWNZ=*eC!&GdsGI#N8o|1=+@m7`AG|bN$Z95%-@ORjex^nBu@gVY2cHm-xaWxt&B8K50fmR(y-yMF`7gUX9!#6APfS0NsOT`J@{LL9XbN6KTBNQ9a}xf3AL$(CERPGT2#Y}e*EXS>7)vJ68iGY@H~e`>>;7m$S#GX_4oNB>Y$IM32NT7Vg<DelDAAVbbAE9qoX`zK1O5r7C(rL4TyO$5D)wp@M=%fm(?=YEjI!8dVrKyaOtpJfu5P%c?DpObnDzOC0Ldr&wiOm-_4)L;NE^M2L?RQT=7bPf47wP0rHH&<%ax@zKzH1=_4|>WqdFCG*PxpwFNX|ZMSew(@~Vo%fhk7j~0g%%sgUg=4)u=QwV2PU@PH{{<FeiEcJF0;d3B~Pw+_x!qaoe1berY!Q;$;&BblLb5rcWr3Q_=U|3Etm2+MZ@P<TFn`+xp<hrzV;YM8hha2j1k-AAadPPl0sZSQgMXoL`y3nrFsV3JjpWz1%X$BROqLwrgh$<5w^2+yUkgH`7n2TCa)&7&$ilfP*N(1VO>N9P4tuCT6NOvi0HYBvUx&p*SSvBMyFj<mB3ZyK#{9GyxKi+9Bnq5>{O$W757rzciOXOI+UpS>O4hG=0W!}6ri}Kn8;&8S)IfXHx^XXDU#hK%{f)rRIMD}-pByd85+UA}vh`K%i?e%pdop{uGfOdA<47>1q{BCR<5;WgnqlMt|G4m~VD6#>Qe_$npN@x5r{(w%bwk~gqTgQ{U`2?93uw~L*W+6~RpCb*|*MZH6wjB;Ug%Iu|?b6~ZSsS9ZhPM7i7+qU4hk;-ZBg#+uhF70iw%4!bT34~<7_C0?IipR@1DTzXPT$qRWHQ(>Cl-I<!;gA;6Sabzmyo3=J5*q&V^3DkeY*$Ltv}EW8#p|r(415%UucMu&(-j7IWAJCN-b!33D#jq5qZ1Q!?wxFQNk1r@Q}nL&vfAnU1WzDN|lKn4+{gFLmt3XSG`vPAT18In@k-j54TCb>q;~#<wvM#D_z!w;X2awM$zlARt#ZXn!^taY9f=c0yP61#s*>tr|p@)VIQ%1jfT*1CWBxThuasacCX^vtxxVjxyH}b_DA$q#vkw5XiI$u(bFB;nPn@$Ox%Br2HRghMwn_)VTz@AGUt-lCyIXJ*ZbTGZRU2kXSc~DcOY;=GOR;%+s<4zz%$d=N<M91$k*uZT81L>D;s-jP+A=~`yYnwZ})dogxod@;n?lSrBQ2@j5thu$=xkgg0Qg)8Wqc??5|tm1B#~ZE0CmBJ0(_D`6smYT+wAAW2<~mo^M_XJ;9BtgIu$xvQF+W;$Js$%tq4Atx<bd%*xkeJfog<_$23O-z53Y8QAJ+5_{n+);_<y<n4KI0H?xl&X`oWl<si1j#w@RFwVPivgLK$&-+HrIt`Y3u{S%G*sPo%NIb$4LH|Q9T(`{o%t}hq4$-bRdn5J@6STNSu(KlmdEcvs<QpdL{US5F9<0Xk0h3x|E!<FEAr{m&K)xmav>etWv;O$Nt_a56Q?wPecKzwF5i^X|(m0&aRt=Z}=1B|cfIoU909huid2d>KDP&T59vW^ls+7BKuED7JhPWqDs%zexYkisQ06_Foy1~7b>L}Gt*TO@I>ixIz>h9+yM0LR;8b%cwhqM*AVDMwicL%baP;W))zGPDEBM<nDBP<}yqIdmq9(={v5mM?m>w%GpRq&!@fE{R*Z;_~d4}NBp9R2tYFs($Eb33q(dfAU`QOCi?{Ay_i{JKe0zlX%R5O!C|PNF_U$x8;<lFPt9_JHUh_)yv8Eaq;ds4?I8@!(W@8m7c#{_U!vaXg7CSlZPwnY`(eFiCaKLj$vno(Anb#r-ZJ%-@+U!aT%li8d~#unvU7z&Y+)$v2oB8v*2#Cf!=c%EZP6e#fW2y1yW9@Y*g38%gjd%Pf-lFe_O}ry$i5_^sfWpOVaoG=YE_FQY{ZYT}6lKgE^yqFKW>BMnFiP@CSOxerFbYp3W{sTmxlt4*XCbheV?=ZDjqba5D&P{;Z<VX%QarDyY4UKV*#L3^fmpC#UpYo2ABn-a93=A_t43aOZ~1>w*twRV(6#>IKpNZikGWoO((qNA|xx74S2hbD&58uc1k<I0RKQc?y-5PNL=5tD$jVVX8xt%+7MGr=|Lb;vo((Sze*TTMrpF(2OS^1MuJX&(L#L8c}qnt>T7w!up=$hgvdXx2s%_EO5v$fmqO!cu1_Dq-^V?Dk;XH`1K~1n28XcdYETHYiK)4rRUWnf$0TDf+X7lIIrB1Y#OV*!yZl0g1XZA1EUS%Oys0&egE+DuoXeJ&b3Jzm-(Q4p&{9a6;J&k;2pdreyADf>9YkeCUtgQD@!dr$DWu0iH*dStQXqr?VNFpoh*cXx=5X)avsR+TW-|Ol>e>Yx1s<`iiTqTha3@j&+RfOBGz9>~D3%fUMW*0SWaYJq3J@eq!;`eY^8cgbzJxNE=0gEVD!OgV{JE6oDSa@CXB06s5lcf#M+45B}5woxM8z0)Pch5Sa9iG?87*mQQ4fb3&~PK}So<)~5hmZL~*@#0RGq@CV!n?kXJ9A!n0si^8j(IHVVFF5g_mYJzfF6|u}%3mMh@n6AvWH$`c?QJ~u{ttC~h(&}_Th%r2T6pZst;sdi6cPguBX7Lsx@jsxaSFl!)r5=H`NA0I-zcK@Mx573(ipK@w7)3jpj(1h@luG*d%(%`I;)aZGC%s6}C1b8kYxJo<_AG9RY2e8aiVt!UpG{jx-^S<fIV|u4sb+N7U!AGYwW^VsLdO#u5uco{74-rR<RHGlU)9be6}7`akohk*q#>)JF>)Mzx@R$&NPNZy>o%`QP2*tjTJg&+A<>@bmnS$fq1tPFMI26XRpSd&l4&(f^l$nnM9zupwc^-hod(uFLSPA$F7D8E5yGD%LX&O4g*0z5T<6GOj;Kj>OC=RiAib~8_ROwTfGi_srEeh>d+FkWc+Ai-M<J8^g@zsYq=8Rl&;*J2pgsU0fK2Z}UxFJSYt?RUnLho>YdvtC+g>-dAXiu41_EcEtzZ>Y*&p;HOIL1z;)frrBg+w`5I%6(YPU$y{@_4XyD-=?aZ%b|-kGR6Oj#mORLkr`g6MZbUa~0Dd;!V0E`UOk)CM;BLM!P$;8fcs>-uF_je1TG#P9^CHEbXOPIHlw<VZjQ|Fm78%vFFps1HF)?e@C`F$sz$pEo<HoR}|yFZnJ_mNl>gI+@^1#PBbdu0VC!t04D;KrFDFf~6SRM;#P!)&|2`e$CZBM~55DN?08A7wV!~t2td63JxBCM5rnD$GJ_hkqt5ooXG>K&ZXJvsseUs`n+GH3OI>>63I*`sI0;H;ii<;u)A_j*D9)DN&msoq!kEQXE+zZaq(*eQ~YIx`Ef81g$iqls9S-3)iQc+;F-4A<$sBYI>0~`STxl)2s6c63#~*|FHYG8rsLPQ&)oPiZ0VS3sYC0w?8xr(o5DaTAlg9K#kz|un5e|`6m?;jXPG|LkISrpWOZlHgT@WXW~^Da`|DbHho*XY1M0XB9|A5kWjnmq<o0bV+O2@;TE*<M6Ag>Y0-rwLpgBHjN2n@C%g2AnYXk?IgjukDe=p1>r{7lA-mSV^qbn}0vPHP!xbpth11}j25p+R>&+E}ENFF`Og`*01#2}JUoe=Mmzr5+XcPU7pjlTK5Ai0g}epG)bVtJ|0kn2i0q-mk3aJ_?BuR}?MUd6YV-b=3A9t#zi+8OcRkm0_Q1$@ivQ1Cjsl~->LW%CU9objO;85Y2n9?)Xb6d{1lF~Kko`7<Pm`nJ_zqt(Htn5mv`0QMyJJt$iur8*tSR$2^_S4)ZHrRb$Ak`kpV16VjB<=(yae+J-P2>6{;hh>lTYeFI|D!p)`jHqplSPBrw7R>4ME4&tpaI9Fa(Qo4^O^V3<s0B{c7FDHUJ0&qmD6d&u%!-VidBhy$#-Nocq}IJG9rrGwO6s)*(tPCAP#Iz_R`%ZfGQx2(tv#j!P>Q(7{X((1rW&Gx_#C2?fa(n&xP}~(ZIA>RJVW(fXdag&?=OKlWsDRfHc>7BpWVFmyAQw`M-wD(%LWKWGf?)ZjHwy5pBG~J2N?^B7$MqdM$Ik6=H(7pNBsQjUIuwGU^>$9nVWkrnW~6@`{{K8Df$EA3{i5us8GESr&KOwo8hOojU`hfDyCd;yt(_tyX%pRUn>9z^YNFfEH&j>PeJCf@8xPb5_}pX2pC5ahLL%V(0e0;3=2?(afgt}zk>0ocE~<_=qg`Es<)As0dPTM4$4sGqQ4B^6M(%eYLcx>sPGUQF(^SDGT_S)kq}u}J0akxUG=KSNT+$U+i|g$RrfSbNHN2mhg4u0w>?o&7DrM`=TAbyGKgg#Nu!yu&Ku^OybqW-OOfr2Rf)tJE2E?>8?Zd86`L9_V=9f{=YT@Bq)Xf!o)#jz$S<KR=}K}Pun=fNmxRiUgjytgu>};7aTo7L1Bn(2&BK!_!*j_p=#POUnxr_I!#{%%%14L>*|rlwt`h_=QHy~KhS759PvyAwhevs(u*Omjo<}KboY8Kt-rAR%Ka}b?!{!f41Bs6Gzf2(WqGlPqQ8V6NgQODEs3`13h(a6Ug?^<f3)BxAc$>Bi3v`8A45ogyzx=nl09S803Q^?la@}-9Y<Hq_#F_g@A4B3zv`xvjRR;!=O-Si&A$`SI!<D>X4WwE!H|k!uJ;3g>x%H`Gl!s0-&!V<>_T6BNJivJ<4rybI&dCPh14t5khCW$*^16Xl50z&Tmfa1hDWUkMl_A3ms_|Gf@B_#@Wf(W!C2C$+#n`xA;y#PLeYnYLisH$md&WziVL&H9?d&zazy>x|O~o-&IiOkheT--4T<1=f^j7@~XZCKiblDX&C_49S;0Sc-xq{0$^FpjMMA(1NzVE!%3aM`Q0O<h{w^+b~!8x2w{QYu371mrV4Y|{9$*mq%km9)a7zRN?i;z#qS^K82x2g*iki9hD;FfeLF(@zGiBGR`V+tDS0C2`|jsr!oTGf#dZPq;(W6P8hnW%s6ke6qCM<FB9(Oa%Vbz@ziD;K(zhQxIK<meGkzYLGKsx|?^LyyH`hjJtK4pecZOT|AvW49Jggl1e?v!Ypa@Xs!~wGVSu*d8(Gp_(~+V!C5gW~K<^hu@K>Mq4HCfr7BK#Tz7sXi#%Ao#w*NV%&JqxfIx)z(Mc2+l-A@bCw%1ZG6xIvvIKDml$S&!!^Vu?f(Y|=xK6c1kAr7+yOd?hI0f8-k8QlJC_Sj`Ox7UXn8`joh48}+oFNg4v-IG8vSAV$zsHi!6*zDm0%%4sY9uj5m#MtP)Zhp1=29-L$^8AUlMf)zUoZi!<#3=7$f8_A66Au%sc#S<68c%pp##da3VjLIkKGsQO}B5WF6xrlv1)g)>uk0!CDqeGnxV+3RKsNSPo^{0=*jI5ue(5SUpuF)iuQWf3l4zD4~Zaek@TM^eYhVtLujlv1pVvn7*z?mnt|KGk4wz@=8xM%yc5sg$4Dg1i%H9s}eBXD3-4xlcHROPcD>u*0H->y9S4JWHa?GiL*coH{?TvAnpz~c7(g!a#g6nU=eRGAja~CW!%?z<@p&~M=UFm4rR8-m3U-$mu6q-!3?w-lV>zEJ-7R=6Qy3$1}=lx@qbQsW;5F{X3PLnzAC^XL!9pbW}_F)l7$ZfF(M9ScsIb<qotX1tNpN6E4M4)-s>bvG5Z5rbf%3miaLCLMG`LSoREaPU9SvUE-BqO3fKk7W>&x?!JhSp0o~Px5LK%I6z+nJ>M?-EE`$75nQ}R7RN7EC#wl}?WVXXGPGnp{C6JmlM22-6y8OY}zIi%gB1U8=#C-I3T}0m$G~CIL8*A)f%NMQy@Dno|IcfE>6In6pjHP+hZRQBwa;C0>pe!NwS=$@wLJ~hWLAK6K)MLqv?Z?bCZP<sz<JV!?yIMU+tN8BYAKYPdl3hK7(?SBN-gIv2zo9#v2P5czh;hEvg2^k*r5PUd9JnCt+1%PpJeWB4O=+ss+W+<mrj_bRDo3w>!IM2;m!v>?#5BR<zpcyj_zPkbDog;td8G0*WLRS?dy~stF+yDcub<fqNcfudw9rKP`N$sgOlj>U2-{y0auaswe@IYt34)MrZBA(o5iIO{g;}!fBvu2DrrXF3;ClzuezwHXoTgC&ED{P%vO$Ot;6Ug$!h%6HMJtSq6<JE8jxYo9ITLX|FXk2WX*O{D@rXooFqKcqXYIfpLO&~3+X#u8?FLz49TJ<4Pk@Li%5ZjsG|c|1b4GhF0E-YhvNN~IR2^Vy|IZ=iCsffDsl|^l5p(R)8h(}<xNF|%3JA-{h4ZPNYmAVy<0RL+xmj|12%ES0O)V_?`j}Zek!2^(k_O)5iEPae+eG#F?2cn@kmFT+cA5GwH9ZFEg046tAaL(Jx&Z1{68OBZ2D+n_N~lU+-X{D|g<W&L_--zyfNp&nnUak6fY_{{wGF$Vk%ABJ2^wbaLFzTqmc^aX-<@QF_@)s_X*l!=rP+1r`b!>A1S3q(J2JIH4PwV)>Zem%86!Rmr1Y3fa#JUhNV|lEFzo}?!V$K2Tmwy_T%mQzIPl4UNQUlpLom4?0zP6xNy4^KU|5eS4#pC@C<|1huAHlYJ_$;4T;#v5y?S>B<{FhTvhM@&Mua5BwtEqg`Uv1&LL}C$mA*=))TrHtKc1grgG#`{qdo=SIM;=odNs_QRZa-9^R3bkgR(L7p!*EaM3;}6?Du?<Ae_-eitbF%@i7kW8f1w69wl|gG56u<cQ=op5>=Qj%$WlHhTvIT6bf0`rj{B<bZf`6SX<O*oL5lG$9YJVrDYNoz#)KwvDE}POdy7=`Kz)a9_;;i^g+r8(aH}4O8B8-Z21=!Vi!dHc^KXeA25S>V5}y823ZayB$85@p>P_dGl$se0VW6~EVuL~d_sEa(VuT)s4#B-%L|U}ghGXwkb(mvJj{&gR`;AT8#psDOABwlW<!F34^Q4Rm<f#ddKe(R#xqsXbVe!S-&gt|*&ulrW@jorD9b0IQia5dRKBcdtK&oADt-+7oU<CQu|3HTifbGRh?p8>G)T)vg%7c)JfU|g1YL|pYgoz#+u0x36c~FLFZOV1MuKvH;mm$+Ot=?(+vsVPs5zyIkXh&%s83woO#*3t(*s9=0Bu&w${9TyqC7JNJmJU+w;wIaZb~o$gF?KJ(peVs1{}P!0;YqOGBE!(PiA%A*m0+A?SGt};|ptpKrG%lkp1A{9zyL_F6$oh^W_08x#^?E=ISQkSg0(4ro<5mbCp!Ti}TuFHwRt^ag8NbPXm2?O$eimpBE3d4+7q5uy1HCse@W}%qeXfSumX8PEL7lJ?YZ|C}k`mpE`{)L#`l<y#T15BLFrz2?L**@8w)QzFy+FJHf3hQ8YSF)35Y}JL#m~@LC2Hpd1J2|0GeGux~1Z_TjL^U2*Yp5{lt>sn>Dmn0l_>;i8=Yr3r0eDsJPAuro2vSsF_Wup;Ti#b#mx%32;#6V4NH89pLsh+QY38IlpL9VeVkO;kuOr;(t_KBi|DF?oY|f(`yR6;CSapxusvevESgUu1;Mi#*z7MG|IVj*D>ow~t<!B;M2|6%GO}hSYa7(guMIdGO#g#X*#jEJKM;0)LLuNHyq)ax%(9DE=S-ufCz`JRnCtsq{RP)C1nmpGnF9>(?SC9!rT^>mnt;dbO|1lQjt3)f#anpSV<UjOKHe2F~#ZT?|G*Jww&-JN_fV?l(i4f**w^7+V7^ge3k;E;bYSh%d9k51x$U>0yX*xu_WTzZucw?f}3FVQ2|bG0e;`UAC1xv&ZfN$%%%lGF96u=A%*m)j(@poS&;$re&n%^_g>x@jGw|5Y3wBm_4NzDT<oS9rA1}^JK!G)tS*j$|^F3b27gX<$)v;!2LD<#5R#wQ05<FG|=+^N-f5y2Wa>}mPPQV$^Lr*_x63!_2i>o2x_8zZM4I9Z;&~3<P7CEUdN)X!MP{&I{9Nwo~>Gk`ZIoUppD6@3$_#RqGfPE#ss`G2LeUqzi!kyc}oQlLxGiX&LIi*m7^$e+gg(bYtZ=6v<~<icVMM+RG)LDNdE^#c^JLuIlY333NR&+oe8z`<x6aOW5@)hxx7j62KzHNeq7rmZb0@01@-YdNCmNyxA)mVBV6L>7zBGvIAiI(D!_xNqA562j_>-z84mptB^H;#oy{ax`)0s#b#~~$`-)ysIbz&v{F7P6biNXkaUQjqba~Bb#b_`uM~a-cAG-^MlA-D<bs1i>%ULF3n92X4%m4E!C1{<U+|7ODe`Lk?i$YcU)<xmdiL`)cK`iY%HISa|VVe=X_yT!0cOs_T?ZO0$TR~;BLcc~SI<`WZ7P#*oTCShVVgba{O&|O6hjrwj$<qmDGQ!8a_T2o{^hDNMw?SPFYJLt{8f~oxZ5P&b)c4Skd-A<3sl-8IYr>k~lGDNmKv)hlNdo~8-gLnpD&k4zTq1klH*z6?%S$`tO@C-ppbAro4)R|&L&SqK?NClYeAqqPBS`OsN|J_bfs$DtO|>+-dHf(d+k%FVIFCk0Kls7t-RZ1xxJgHN9P^FFk5mFMnPz}HV04)2mj&w1ZbfoP0-d)>u5D6&L)n~8vp`^|g%o{pLnt+?9RHNjmhdaXnBnrYT;2JzW2*!+264z0swOdggosA4Plm%CB0kmeJse=x&_hq3%)2RpqJ=SR5kF8LAsR&plG;Jvr7hK9BUXZ3n5Pn#TCY!JKXY4z2ZK!OD8ZC`QP?hJuR8$*dgxoOYCls}I$>+9!)ZNiu7X_%+Rl%s$csgy26d2O;Kkmgs0sjmn<Il%B6ceHX=Bj3h{bTwE`QFK6&&n;jM%_D&>R{bSv`Wfzky)y;w3%eS#V&`C*)y(kwDKF?z_ODk`P>EB`+o8#yW<`Jd>E}*B%SytWic8vNDtT@2=SCz%<&ZQ{bzCAPnC-<RS_b<{x_3^hYc7l6B0wMCN=9V5B}4@4nj;c~sX3grYrAx5m`0TS+9`F6hz2XG-xIm3(aETl0*Z=}DlDdk)Hopx<&1=9PGy21=@31R@4(!52x1G+Flv%7F{Pj?sjqmw@{G$vHfv*a$$vL~wj3<TcE3^*jDb+3mjus3*-#2Z(onNQn5HUgr*G9b6Eus6|;^$6=9%DpbaqH)tTwI0CX0$(-b&-9$ku9L4>@No12Cmmxs|%!`X_vZ0sBO~iQ#Iq7Yg{aP{{nMBZ5qv)aZ;8M729Ld6QYiXdI3+WjutDhi<8_U<h9{Ht`#%z6Y0sP?bHo2^*WQR5i=4Gvmj|F#5q+c+#&Jh=$)PP9`0e)R&!BK{Woy#~X0SgPAP$Y0LQ!W|a*va{0@GA6(NSU`Ni^KhH)S0lcrQSC<PaJFG-skf)JJT^<**wgBt%w>Q*jFO7cMOTC7gV<L8?O>XcBPxR)TFUq%daHe!eoyVZtv$b`b`0M7XAvWq@br-gXmo-iY4=3ge!l9FAkp8TLpRd8(TS{G5@6uAC_EXfy5h+LidDls1xML6s3uW6uHZ_bZx0fbkwpjrIqACVTy!&wo`4N;h3_+`gcs(trhA~EYMR8f(T<uxuYVm6u}h7%EA0r{Oh=MXFR#f%g`IrLWV4=-1y+iR~7H!!eqg@khs`L*Xq2t+i-_9tv?NA@(kc#19dqPg5uMww1gs?JD#q!yq(u$lvz=$(#Ic0)`(iBeAxX3q{iyijxZ#r<G4+{4#SIw%B@i=+8y;3ZjZ6-_iJmYwuPvQgem!kx|wK;o5flyItioN{*OshIta2hV)Fu)vCZpmd;9jkw+o1?%41sLY>TV>0HQosaW~o26n9drnw&9(qDZ)t;5x-Y0^*zgH?K{P#J?h_G_2?-3qn^^-t1v<JsIZ<P)woWX~PL)&BhaY0tFiwF<yY!O0zkYpFOuZ-^kyOCo%eP+Gfcu5-Z<4yL3-zqK9i~3nzQKQ?a{G{3s7MJwu?Hs~HypG_&js={LbogmMt+(#l-`Mw5G3S|u-S^4{dhS&)ZHlmR(Ph5j&jve~qzHfV6O+8vtwL=RB?JI!vO0ZS}m&e#MvF{1!Y;<}V-`qXtIQ<{o01myTUesxN|pDa1raqBKD$Qi%2H3W}0NrrGCD)tBE%f2BEoF`w%XPT`ur?SpPP&77QseujETAM*asrJ>Ps#H{Z`&HCdPsmc3q{6v@vw6axu1MOp=5b{)Y#L4du_Y;G?#BlTWN0|*pFz+!?A}t4IX;viZ}eMp#mFgZyT2$+Gsn#a_xLjPe|M|k1A(iAceY9@c^#%?hN&6AXqud_*E;xPbHM-%eig%oYG~<r^_=bKK0>;-oE!@haz5-IaTTX#>CGKuaoo<9mEjc;e1+%X_tJfSql(~;ywj+!<)gkaR*akMg41fU%?{x!Ol^&;S7%)Ju`RAZ>CE^N*NA?PxPCI6F1W50fh&jya3u&4{6ChpXtOnY#uA@U;Zyewik>YGQ*^b3Jhfet_Uuu;?{L`xDAF&}xJ+aBVhX#cmdFGr3eb*fu5IfXoTxn%`B3$(UMLN}Z-L^ZIN2{O3>^B2DUlY=`YJ?4nznx#u^!Nyt$PRud#lj+V;`5flgqtl*DWBunnuI#Q#xuT7Q7FjlGTB#QW2iVq~ajYJ3z_u0Q%v{NnKEjg0XTBU_U&*Cr$=?HHFr2tuOg6h*(%|us|GNRZM+^4OXJwA*2c!Ht2=elL1|tH>!JzrNZA2uqi(;Dub!G_gw{q81cAy;O$i)Buy{oHfLs_hZtY|t7_<r0FeiVQ2gh09CKfq{v|KOTbvCUpgK2fXk&=I^-9S^2=dU~v~MortHQNanqfWu+hPRT_;uFenPHgAm+60iL{FACWI(LB1`{_Iu>OKM4*<JU@A`$!mvU&&NxS%7CQgn_1*^py@+!n^n=Zi4kgYUzYC6#1`DQ5-q<81B?qd+)L6xS2tVVIQS0)rGL>s%fX^k_HQ*dtTJWoXI?qcb5sPtVbI_Mg~88N+-S-B8^JoB4Etgx|t^bw{}hHHs!Qqkz0D`eG#hGI;I?E)$f5TuE7IUg=DKO_|awMqcynnM{-Px6mKd}{*)HRA?oA&e|Zp0@Ijnwh~6IRH5THvnhtiBQ?0A3Gw;Wvt}pzBaD!>&|mZ-Ir!>T4QoMmY?FLO{j^<d3VFTS}JpSbNp-^%rS@gW_lJ`b;zlTjz6N(+hexx@ecQ_es<FdM6r3+Et*=D`FLTHSsHfeVB_8!&HN?e!q!{XUOvTRudSH{ocMWb%azB+|I1S2@j0r79v2=mWyUMp|6^@;ht4;36{gL)=E{7UWtAn~t@WP5TQcQXW$dnm0p&zarNUTJK%gL0o=c2`VE}a|Cm~rh?=?@;5Sj;IVFCqHFdz(vRCwu-4IzXOLWqAW+tw;Fr~RlI%{Gp<EKJr5gIBC#^=^{VG6oVk0tCWQ5TkLF5n>RX9&h^2di`?%(fRnl#Ac{RE*DbXpF;Q&2B{C1a|rCXmSAX|_E>kQR^s+~yJPfLYcWj*J0Vv3(pYOi<CdJL#+>IZrWd2Ck;s#OqDU|1x`Zs9^a4s}%_)eQfN4$Y-B?&)qC6IGh|!zv&<T9ZFYi_HInO&Z&gsy3w<{;eMDNhe(DJxvN{Vd)MLzNR(=$AYJvj^D$n{>w!34?N;W4(_*zhV5R@~zcAz6pajUUt<o~B+fHP{h}n29znvBX{p;-v`2<xUrfoFFF)?pxxl$8L8A)N<jsQx;6xLB2zi+Jan?2ttOPGcAu3fKw>7kBflx)F~D+wdS}}lOF)x4wk=1FwqHaSfq_}XoX16NDO_~!PP&9KB2>UD9lGVtJU>6oRA6`%$xoe4k9_b%9~htV)C_V?Y=`&{(H&sS>t4MCWjx#N|SE2jPEX2#Aao|z<Yi}Ay?-j7FOnSV9gDMd;;x2-_-kE@N?{;>xyOt<T3uG(X*preEZu$s#bJPjH=$^4yjcyG9c<<vLvmSn4M6T0jw~qy`vE#i^;hzgByEI+ZrdcUHO{|eu=JfspbwuyQfOvtK!^B1d4&NQ5cH-1fjeD#2(J&C7BO8X=Qa`qUV?BDfe=g+R)Urp@VD`!nq;@f3RWHqkvhvvo&cr=wvqgPwroCZU$J+GQ1wv=K*T7QpJsKR{X9MG4s=)GbVPVns*Y?GeF+x*oSfM+Lu-HmylzY9ax}kTH7R2KUqvg$j;P>+a^H4%QpQ~GX09f0Il44!hL^{WZ;IdTkf|OjzHhvG~@<a<CSxxK1?f2O;$GYe-~}gP(QX&TRIPpu?;IH9qUW(`DNAGM);}q1ReOj3x#J;GRJq`qr*L}?UQJb1Y`t))s+WIaN4PKbWoO)`7$UtIFgzx8Dx*Wi3_BXZsxY)MvqvpCgW3^1u{jLLP_&L?@Zi_cp%(Huhmo!5(1smkdFCLN<n3Wa-=Fffs)2hFM*eme<I$4KbD677~O0{5#d>g@ITgfoEE(~T7b_R@F#j+S8JE{wPo|J1NNp+J(*-@W^qh5hx!r*(6zYpMB5vln?~nWqaS5W6LLz9g)lod?AkAc{>PBjnZ7)c&X0$^O-)L9$n$uDeG+-X!{JOlfX22p^DzH5r@-vi%TnOl2Es+CwqkFFG%A?a#H9raWD{^P1tvJJ4In<f70X;l8RVn)#f*iz8Iij{nxgB+=*)C8c7%yXX4b|(JXjsEL@r$~2y-fdnSKU>U~HMMx@~zt7bhqW>02(p4o5W11>rO^1ORB=42O@06Fnu$z#VYG@e*Xz4TrB$xC6?Rx0+CYWybjfosshA#6I#F#BhjD)gH6OEc70oX{u%2iC@|R1E{r^ts5HXi-2iN*`4|^>jWk@W-C5{PT(dS->1R~DuYV~e?#~T^Mc6d0#5)8yk!A4pZF#KGX&DeBFm0Mz2<5-IvlUCdz99mC1dpZNjRpo-OrS0Vn@C`c%av3T-D_J{Zx4LlZe7;B+pIX;gQLT92I>X(j#u%u-%w;ZVbCO<L#S~>+KsQOLUyr=AQtUx_BZx5>OHI$+<MZC_S4wT~g^2B*DwQCYv9m_=*lSPJ3P{%-0DE0M{5*$@%iB0Z@f<elo}FTmbxRn0H&x%W3HX@GMhttnE?l^H;V$7f&bVSg^<mZ4rr92-*BY_ZZN-qB*Q?HhZ+2MgPL&-hq2XM`XCHMw-))eBJyCtj*yAP%s8qGHhJXw~O~Z)YSx$wP2zONeeQ3I@2S!TI5<mE;Sxw?$ji0v{&S9en0T=4W1L!DuK|*hmo(DxWG@pa^3j*diAnscSKJ?rH$(S+n`qoxsBA$i?kQhh|p3<w}HNqdIIUCk|Imy0u=F0=Eo<4wMj()ezW9A(3T=WEbv;&Hsv*y1bAn9e>7J)g2w9-L?=5AV^#VSLeN_pF#{8aN=^2#q9@JLMmn1abKz@d1)L<VKGNtna@NQHq0XHF;utyg&|_1fyVrGkpiWt57&W@R7qGHLI>gN`A!u~pb|4R3pO1)&14`#rvn2msj%~RSEH#X#f>NCj4gpyMVt#_)anjQdIc3WLv;xVaVi*P1I0;k=MnYt9&6p3YHaQQL_`0FV4L++L6(KFB3h=X=?YZR7*Z}J8L$es2n!79qO+_ByDSOk{q26$t3?1-49o7H|vF@$J(lU3u`)f^EO%^s7X3kNljK;8M)no9dW~$kcnp6lSz)xb)p8G`P^n$R|eC3711@~cMP9ejt%0JaN_B1DutFS~4zin1S!3OA(SgOMv*1%!K$nRR=djeXRCSg2{xS6IB<AZMYfwF47KpH#!^XVoi195(pR$M{pmo=g`k@H{3oX`jOj$e*Q3!+MtN+N9p?WLVNd$p-dFHXbU4gLVqqw_b>HyBDJ4#ge1&E<Y#u}9et-aej^jG%iD-rn#$Hsee>emDaV&|3ykuyV$k&==b`52>=Cl*}ghrkE>hoR;I5+aMXXq(f{J^j1e@0}&zuqb#s_>m@EeQge!|E3j$ti<P782V;^Mcg}PyDj+tnQ^NjE+&gRh{~-g2dK${B%#?<NONH<X;{(0U*^91#J9yd`<SlAHUaeeSnTOjU1}zCV!(p{Xnu854<&tE%&ONUrPYyONdx=XaKnW`B_~u^Ro{3OGG+#GfVCw4SfAb6GN^7Ihtk%NtxTDP7!q{-l1i$_r3aAwD2mk;8",542213),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12941},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",36877},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88624},{"Mix",24138},{"Display",29322},{"Force",30319},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109718},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91947},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67087},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local ORDER={"pistol","makarov","m1911","snub","taser","uzi","smg","thompson","shotgun","saiga","obrez","ar15","rifle","ak","tigr","polar","belt","molotov","grenade","six","rocket","baton","chainsaw"}
local Atelier={}
Atelier.showcaseParking=setmetatable({},{__mode="k"})
Atelier.showcaseIndex=setmetatable({},{__mode="k"})
Atelier.Guns=require(store:WaitForChild("Guns"))
do
local A=Atelier
local Guns=A.Guns
for _,i in ipairs(Boutique.ITEMS)do if i.gear then PRICES[i.id]=i.price end end 
A.limits={molotov=12,grenade=12,rocket=8,six=24,belt=400}
A.cost={molotov=60,obrez=8,grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3}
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
w.heat=({uzi=.032,ar15=.03,ak=.047,belt=.032,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k]or .05 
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
local function giveWeapon(p,kind)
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
Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick})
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
local function sells(mode,k)return(mode=="black")==(WEAPONS[k].black==true)and not WEAPONS[k].pass end
function _G.NYDCatalog(p)
local pr=profile[p]local mode=location(p)
if not mode or not pr then return end
local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor")or 0}
for _,a in ipairs(mode=="black"and{}or aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
if not sells(mode,k)then continue end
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
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)and sells(mode,k)then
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
versionTag.Text="NYD R90"versionTag.Parent=hud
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
v.mass=spec.mass or 1550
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
guard("gang90",function() 
local Gn=module("Gang")local V=Vector3.new local pr=H.profile[me]
local t_=1000 local profile,sent={},{}local all_={}local place_={}
local function person(id)local at={Level=5,OnFoot=true}local p={UserId=id,Name="P"..id,DisplayName="Игрок"..id,Parent=true}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end profile[p]={cash=0,life={}}all_[#all_+1]=p sent[p]={}return p end
local guards={group=function(o)o.n=#o.posts o.men=table.create(#o.posts,1)return o end,alive=function(g)return g.n end,remove=function(g)g.gone=true end,alarm=function(g,p)g.angry=p end}
local hurt_={}local stars_=0
local S=Gn.server({R=R,players=function()return all_ end,profile=profile,touch=function()end,Economy={add=function(p,n)assert(n==n and n>0)profile[p].cash+=n return profile[p].cash end},Guards=guards,place=function(p)return place_[p]end,wanted=function()stars_+=1 end,hurt=function(p,h,d)hurt_[p]=(hurt_[p]or 0)+d h.Health-=d end,now=function()return t_ end,rnd=Random.new(5)})
local function go(n,dt)for _=1,n do t_+=dt or 1 S.tick(dt or 1)end end
local a,b,c_,d=person(1),person(2),person(3),person(4)go(1)
assert(not S.call(a,"make",99,1).ok and not S.call(a,"make","1",1).ok and not S.call(a,"make",0/0,1).ok and S.call(a,"nonsense")==nil and S.call(a,5)==nil)t_+=1
assert(S.call(a,"make",1,2).ok)t_+=1 assert(not S.call(a,"make",2,2).ok,"two gangs")assert(not S.call(b,"make",1,3).ok,"same name twice")t_+=1 local id=S.of[a].id
assert(S.call(b,"join",id).ok and S.of[b]==S.of[a])t_+=1 assert(not S.call(b,"kick",1).ok and not S.call(b,"close",true).ok,"not the boss")t_+=1 assert(S.call(a,"close",true).ok)assert(not S.call(c_,"join",id).ok,"closed")t_+=1
assert(S.call(a,"ask",3).ok)t_+=1 assert(not S.call(a,"ask",3).ok,"asked twice")assert(S.call(c_,"join",id).ok)t_+=1 assert(S.call(a,"kick",3).ok and not S.of[c_])t_+=1 assert(not S.call(c_,"join",id).ok)t_+=1
assert(#S.call(a,"view").members==2 and profile[b].life.gang.id==id)assert(S.call(c_,"make",3,4).ok)t_+=1
all_[1]=table.remove(all_)all_[#all_+1]=nil a.Parent=nil S.gone(a)assert(S.of[b].boss==2,"nobody leads")a.Parent=true S.known[a]=nil all_={a,b,c_,d}go(1)assert(S.of[a]==S.of[b]and#S.here(S.of[a])==2,"did not come back")
local z=S.zones[1]local mid=z.at.Position place_[a]=mid+V(3,3,0)go(60)assert(z.owner==nil and z.p==0 and z.guard.angry==a,"taken over the heads of the locals")z.guard.n=0
local n=0 while z.owner==nil and n<100 do go(1)n+=1 end report("GANG90 one takes it in",n,"s")assert(z.owner==S.of[a]and n>=36 and n<=41 and profile[a].cash==600)
place_[c_]=mid go(120)assert(z.owner==S.of[a],"taken from under the owner")place_[a]=nil z.next=1e9 n=0 while z.owner==S.of[a]and n<100 do go(1)n+=1 end assert(z.owner==S.of[c_]and n<=41,"the stranger cannot take it")
place_[c_]=nil place_[a]=mid place_[b]=mid go(80)n=0 z.next=1e9 while z.owner~=S.of[a]and n<100 do go(1)n+=1 end report("GANG90 two take it back in",n,"s")assert(n<34)
z.next=1e9 z.cash=0 profile[a].cash=0 profile[b].cash=0 go(60)assert(math.abs(z.cash-Gn.RATE)<3)go(40*60)assert(z.cash==Gn.TILL)place_[c_]=mid S.fetch(c_,z)assert(profile[c_].cash<=600 and z.cash==Gn.TILL,"a stranger took the till")place_[c_]=nil assert(S.fetch(a,z)==1200 and profile[b].cash==1200 and z.cash==0)assert(S.fetch(a,z)==nil)
z.next=t_ go(1)assert(z.raid and z.raid.g.n==4)S.fetch(a,z)go(3)z.raid.g.n=0 go(1)assert(z.raid==nil and z.owner and profile[a].cash==1700)z.next=t_ go(2)go(Gn.RAID[3]+2)assert(z.owner==nil and z.guard,"the raid lost")z.guard.n=0 z.next=1e9 go(60)assert(z.owner==S.of[a])z.next=1e9 a.Parent=nil b.Parent=nil S.gone(a)S.gone(b)all_={c_,d}go(200)assert(z.owner==nil,"dead souls hold a district")
a.Parent=true b.Parent=true S.known[a]=nil S.known[b]=nil all_={a,b,c_,d}go(400)
local function body()return{Health=100}end place_={}assert(not S.strike(a,b,body(),30),"his own")assert(S.strike(a,c_,body(),30)and math.abs(hurt_[c_]-30*Gn.HURT)<.01)c_:SetAttribute("InApartment",true)assert(not S.strike(a,c_,body(),30))c_:SetAttribute("InApartment",nil)
assert(not S.call(c_,"peace",true).ok,"peace in the middle of a fight")t_+=40 assert(S.call(c_,"peace",true).ok and not S.strike(a,c_,body(),30)and not S.strike(c_,a,body(),30))t_+=1 S.call(c_,"peace",false)d:SetAttribute("Level",1)S.since[d]=t_ assert(not S.strike(a,d,body(),30),"a newcomer")assert(S.strike(d,a,body(),30)and S.strike(a,d,body(),30),"who began")
profile[a].cash=0 S.strike(a,c_,body(),30)S.fell(c_)assert(profile[a].cash==200 and a:GetAttribute("Bounty")==300)S.strike(a,c_,body(),30)S.fell(c_)assert(profile[a].cash==200,"paid twice for one man")S.strike(d,a,body(),30)profile[d].cash=0 S.fell(a)assert(profile[d].cash==500 and a:GetAttribute("Bounty")==nil)S.fell(a)assert(profile[d].cash==500)report("GANG90 rules PASS")
local S_=H.atelier.gang assert(S_,"no gangs on the server")local t0=os.clock()while not(workspace:FindFirstChild("NYDTurf")and G.gangs)and os.clock()-t0<40 do wait_(.5)end local folder=workspace:WaitForChild("NYDTurf",5)assert(folder and#folder:GetChildren()==#Gn.ZONES)
for _,z in ipairs(S_.zones)do
local at=z.at.Position onFoot((z.at*CFrame.new(0,3.4,-16)).Position)live_(2.2)local rp=OverlapParams.new()rp.FilterDescendantsInstances={folder,player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude
for _,p in ipairs(workspace:GetPartBoundsInBox(z.at*CFrame.new(0,6,0),V(31,10,31),rp))do assert(not(p.CanCollide and p.Transparency<.9 and p.Size.Y>.8 and p.Position.Y>1.2)or p:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid"),z.def.id.." camp stands in "..p:GetFullName().." "..tostring(z.at:PointToObjectSpace(p.Position)).." "..tostring(p.Size))end
local ray=RaycastParams.new()ray.FilterDescendantsInstances={player.Character}ray.FilterType=Enum.RaycastFilterType.Exclude local floor_=workspace:Raycast(at+V(0,12,0),V(0,-20,0),ray)assert(floor_ and math.abs(floor_.Position.Y-.5)<.6,z.def.id.." hangs at "..tostring(floor_ and floor_.Position.Y))
local g=R.greens[z.def.lot]local mid=CFrame.new(R.origin+(g[1]+g[3])/2,0,(g[2]+g[4])/2)*CFrame.Angles(0,z.def.way,0)local shut for x=20,150,6 do for _,p in ipairs(workspace:GetPartBoundsInBox(mid*CFrame.new(0,4,-x),V(7,4,6),rp))do if p.CanCollide and p.Transparency<.9 and p.Size.Y>1.4 and not p:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid")then shut=(shut or "")..p.Name.."@"..x.." "end end end
report("GANG90 camp",z.def.name,"way",shut or "open","locals",H.atelier.guards.alive(z.guard),"of",#z.guard.posts)assert(H.atelier.guards.alive(z.guard)==3,"no locals")
end
local z=S_.zones[1]local cash0,life0=pr.cash,pr.life.gang pr.life.gang=nil me:SetAttribute("Level",9)player:SetAttribute("Level",9)
local shot,pics=shooter()VIEW=Vector2.new(844,390)local K=G.gangs onFoot((z.at*CFrame.new(0,3.4,-14)).Position)hold_("pistol")live_(1)local a1,a2=K.goal(player.Character.HumanoidRootPart.Position)report("GANG90 line",a1,a2)assert(a1:find(z.def.name)and a2:find("БАНДУ"))shot("phone_turf_line")
G.career.open("people")G.career.test.page("people","gang")live_(1)
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.4)if G.career.isOpen()then G.career.close()end G.career.open("people")G.career.test.page("people","gang")live_(.8)shot(q[1].."_gang_none")end
K.ask("make",3,5)live_(1.2)assert(S_.of[me]and player:GetAttribute("Gang"),"not made: "..tostring(K.notice))
local bag2=Instance.new("Folder")bag2.Name="GangMate"bag2.Parent=workspace local Players=REAL:GetService("Players")local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="GangMateR15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=7654325,Name="Mate",DisplayName="Соперник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Level",9)
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.4)G.career.close()G.career.open("people")G.career.test.page("people","gang")K.stale()live_(1)shot(q[1].."_gang_mine")local view_=G.career.test.view().root
for _,o in ipairs(view_:GetDescendants())do if o:IsA("TextButton")and o.Visible and(o.Name:find("^Gang")or o.Name:find("^Turf")or o.Name=="PeaceToggle")and not o:FindFirstAncestor("GangList")then local p0,s0=o.AbsolutePosition,o.AbsoluteSize for _,u in ipairs(view_:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("GangList")then local p1,s1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+s0.X<=p1.X+1 or p1.X+s1.X<=p0.X+1 or p0.Y+s0.Y<=p1.Y+1 or p1.Y+s1.Y<=p0.Y+1,q[1]..": "..o.Name.." over "..u.Name)end end end end end
G.career.close()VIEW=Vector2.new(844,390)
onFoot((z.at*CFrame.new(0,3.4,-30)).Position)local from=player.Character.HumanoidRootPart.Position gch:PivotTo(CFrame.new(from+V(0,0,-16)))for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end live_(.6)local h=gch:FindFirstChildOfClass("Humanoid")h.Health=100
local function fire()hold_("pistol")local r=pr.ammo and pr.ammo.pistol if r then r.clip=17 AR.held():SetAttribute("Rounds",17)end AR.held():SetAttribute("LoadingUntil",nil)look(gch.UpperTorso.Position)for _=1,4 do AR.fire()live_(.35)end end
S_.known[mate]=true S_.since[mate]=-1e6 S_.since[me]=-1e6 fire()local left=h.Health report("GANG90 rival after four shots",left)assert(left<100 and left>0,"the bullets do nothing "..left)
assert(S_.call(mate,"join",S_.of[me].id).ok)h.Health=100 fire()report("GANG90 one of us after four shots",h.Health)assert(h.Health==100,"friendly fire")
live_(.6)local pl=0 for _ in pairs(K.plates)do pl+=1 end report("GANG90 plates",pl)assert(pl==1,"no name over the head")local pins={}K.pins(pins)assert(#pins==5)
for _,m in ipairs(z.guard.men)do local hh=m.m and m.m:FindFirstChildOfClass("Humanoid")or m:IsA("Model")and m:FindFirstChildOfClass("Humanoid")if hh then hh.Health=0 end end me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)onFoot((z.at*CFrame.new(0,3.4,-8)).Position)live_(1.5)a1,a2=K.goal(player.Character.HumanoidRootPart.Position)report("GANG90 line",a1,a2)for _=1,45 do if z.owner then break end S_.tick(1)end live_(.6)report("GANG90 taken",z.owner==S_.of[me],z.text.Text,z.paint[1].Color)assert(z.owner==S_.of[me]and z.text.Text=="БЕТОННЫЕ ТИГРЫ")shot("phone_turf_taken")
z.cash=1000 local c0=pr.cash S_.fetch(me,z)report("GANG90 till",pr.cash-c0)assert(pr.cash-c0==500)live_(.3)
K.asked={id="x",n=2,c=1,who="Соперник",till=os.clock()+9}for _,q in ipairs({{"phone",844,390},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])K.card()live_(.2)shot(q[1].."_gang_ask")end K.asked=nil K.card()VIEW=Vector2.new(844,390)
S_.call(me,"leave")S_.free(z,"test")S_.gone(mate)table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash=cash0 pr.life.gang=life0 player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("GANG90 PASS")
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
