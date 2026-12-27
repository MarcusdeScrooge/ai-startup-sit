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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpk+870A#WPdd_uOQ=kwHaT~zv@G5T7<ap8jzP6aXMtyhhKD-x5`fS@jbQchv8K%~yrzOy{uee0Xw5no?<vXmnI9We4z>mzxX(Ex`-JMOLH>EpG@H)H>j>D@$S_O**kOddhnueM!b8+q4`Wg0CW>`fLx5$1_5<vsGS}a?PU*9>e#TDbX`Lpc$E20Df5oln#00vALL8${5C`}V6eK2L91Of(1)KVKvm<hv_F=<R5lZA<cs?}~@#VVc|EYbK%cphW4%%-igY8G2vtG=~nY^G-P)vC>C7<p&5T_0bsg)^>~zSNAhB!|q}iLb>Zs$H9uRc@uCT{`JwZB~1|#u!VoKCBKB{P+%4r#;Rr6#@!ap1=kq@WBFRP_w-wkYIww+Uq>6y%zEkWty?J^RIq=S(;HSs!=+NT3q)?59z%)f7URXHO5-5nkBoLrW(##YgFT`?Y*C6Te00pn+H-Y!un<u(=xW&#j>v$omj=!zV+m<v}%p5{z-0L_tk0btX1rrJ6~?q*NGNewtDuK?R>n!xo#1K0tqD(OfWzQ9%P_oLTLjf5v34H69!5dC|RI{67`u%%F<eGKmsKUls+hBXka#&Fc>m4JS=cfSyr+8BCXAr*<K(ji&{t!dTM;{V>8!kk+g}Cv48mSea)(PWN*<PdBn#wjLv#(w$<jFHKj01X_TrEAM6w{XPE_mmMI{v)!LLlU$thPueO=Cm|Bf9owi!6F`YU8#TwJFhGi9JpR;OlzL+L0mr`qK<~-hUu+F5nmSWl3i4MG;0$~9&n5OBXfyu~B9vvH)iwq6wvBxmIqet@9Qo+pp8P=@S^Y3q}Nytl7(Y-N!Yp#1sQqFYdd)bK)t_%5n>|WY^TcxhosH!&8FrBnZzGN=0yk5jvBI&6_4FzA>ZkS{m#j`~_#Ql4HonyFH=lu89zqmf8W$oHc$`sqHKg+O8E8&~3TSjl|fMR6|F}SA*x5@KN25YQctSuPMmy6}1T|~6xd(ZYf-VsTrPRPeOuG_$~xsT%FrlIx@jolX_HP=>Yq{iB+YOHuVBiD_*=C_J}oma9q$#1$*+&m4PvG)(hykPI#{3zn%7t%>@8~KHKp_<6;L$>iZqOJ*joiwtA9N&1tJ~EL{-}2Hk;k=#+*{DJ;5^`~}!Kv=iM*Oz0gNxqA*_}<OcYIqY95=_q-r0N=&Sr0p3C>A<$Y@X-!vsgF+K6Aqmf&*|*Lj@^w~+63W~qG<#WZ74$VYkyrG0ks)p$;9;`DwkcJZuQrB}1q-l}2M^R^AL`T6nuT(PDWKh-X^8PjS<ItS|O+xoO-`?}VgGcD6v*PCgL@5NG+K5L4obEavUD@o=%>*KeRUJAZ%y>62wm825GZUejN>n6^1;(z#fXPl^JafN7`DAw$@5KWw}PD_qBO0{YXK_aaz6wc-+MqKr6<3^uW9Tb@-WyD#d&(+$T&FGT!TAaxGx{xmHbE6tJA#UqL=Efe;`!u`wY0m5xNs8P02K5ws`<7O1zh0T0KKlnzseOEXN1^mqi)Iajm^wGrr@N~*ytF*UeW4y=P*d2aY9hI>^E~&RA9>P`UQ}r|Pn2W#;lELNHk_N43HNc?d7Z6<)Hi26(W%1TJx+CjvGM64$Lki^sWc(s)Pb`zZlB$O7gH=#!IiAt3Wn*LGZ)N7!<UOpM!T84RYbpnv0yYtL^s#_$cy6Ug}lf4xat10y@!uoXT;mOkdNDi`3ZfPeL>`2$XB^xA2)o%kMM7X8O!eY4R4W>qAJeoI+n0!#%|+4F@8MUG|Xy`#*k||jS`YwnY?Y&y~#vYlN7n9i+tT<FfJJz7k|N!aq$=#8y&BqQNe6vWPZa2$76hWPUqlgd>(co5D$L@yKo~u|7;=E*Sm4^g*ej}hDII+)oK;P7Sl*dR!|`Y6O>e#-UKa}R7hckd4LffoWSO(vy7*;TBb9GVT)~W&|%4dA*9prP5)l-0u-!pf)>2M03%{hf`JDkre{Iv0V7~gVnGW^sM__qVw-7`X4hs~Yo0JvGB6jo?(=OO|9lCR!U0@Rih%+~Jiq`WR4B=yG(}*93nm!2pk#uQ3Z)cG^8h0ZFam@TDU_xaN)ro8E0kJLLO}_H5f+#{mU`xTjd*9Q<LfPkI&KTQFl4{QTl0Claq+tle9BH7GHh&AG;nY1M(=~gKI}*)pZWj!|6O^@ZveYRR&rALR1oU{1i2n8Ak_odffk!Gky5khttb{<mGRY8RMUzp4j)6BE*!_olRV||wh`*9xwmTVu2yJ3%JjTaYuKeVi)>Ot7p5zQT@|5Ck{SLCUoS&fhONc!v>01!X-bzfm0^X>8(2|HYyba}(i?VLEu}SoWjm;_HoY`k(2K7pcG=Etkuhr_8o50oO_A?#iKd7gxfj`Jrb!P+icaiAzM4W-wG&&0DvJlsL}EGXidiVtiMFv)s%3n$?AlB-?Xha}C)CNX*56_Dv0QsWF&m3rnlBfb29sehEnf~|TWfwo{rk4pl;*5et!j(y4V<5^Pi@FO8wV$x(|O+Z@y=!xJ2-*cgZLSF&IaX3#c|u58#~12cza~S`9hm}VCSIMjZeSLi)<wOvqg?;=)6s(*bZdIv(m?x-YjJcU3=4LrnO@A+WQ)-_6k)xW0~n|bza(}SRqP?f+w~lu2<-3CE7k*q_!eNtCbjch$G5sL?KT833+`3W+&zACLB(N4UO5&Nli>paNQ=-gc&n@uy^md?mI5DNv>nz^Lqyu=@&d+=z?N{bRKvpH(dO>xsBV{Hzq}TDDvvWUR9RuZ9qJTo5@4jcoqt9?+{=|<QJ%_B4$v4QdZkW<QMQuIM3nq7dhsHo${#+W@B@B_(9X*-h`Ama#5^YJTQ!z429e{IFR#@bBr8=Vski%l8e=rS`2ZI9q8F~%iBxEV%cKI_X}{}iSzo!XTzA|*E6zytvHAMbQcbu(&*qCiuLX;qV2*&MR_Z3BA(55(J{FUZ~KHD1K4+FhD^E;2H$L)FvJle;$qgbZc*f4c(J#Q=}n#lpVH{^zuG_wxi_-R4h~|Kdz*RnoLh%u6tRjA4@!r*LCa(m@(=+yxJ?{cx3w4Ns&|ZCq|-nFqJgK{;kMZz8c2Ao>S252)fKs#w2QS=jK(f5^0k?2xm+$T+4yylE$lubo2N5&TR5@_;h5%iFytX0-)PLKr|$S+(}{E&ie!t|<6OV6={TJ2u{>+eGWXtWrLHDc+nlw|EY?`2)w+}{(OKH+sfE_9d54;ICsu96TE0|gjWunxrWw}R_q9q$jPg|$wv<!JiGekGFH(jpDoEH?NYTV}R4_i-8NZBbS7S|IYirdcoT<I`>iXGgd?l_V-d-}=Bw@L3Yl7XcTx3m(Poi4{Kbx1;duhei`&QFgf7MpgtZJ=U%~C107`@h__g)lVE!*+qA1<<K&?@x;Uto*fZ6QZv=WQX-#He;ha(?46s*m$9Wag}5_v(x9YdbNmn5I=O)Fh(B0TN1-&AHx*O>1F$X`QXj7S{{oOY05UK&o{mKzNWP7dCS*NUFb|=LNAxk84OQ8Os)oUD;QAEhvExN*}0{!s_)MsA<?*noqDmr9f!}5OSr^J}5y0mwvE;4=AR{=vM#~N)sYbxb?60wxsH-?`!zdl%(_PoXIR%&MFp+rBqifvl3ap@}#v|$l3v1^@Rmvu~<a3YBjTy3%9Px)&;X%e4#T|BKw!x&PoAc69!ofhS4U?nWPjDm#sDv($;x-D#~P1fg&U#JJh`ppQY2nQ!T}_Clb5t#1kWDS?s9_=~!7p%I><#{%p=Ba|MQ6gJK(9Y$~9wejD^{k!q`P)%D)1W%XiDvCmhdx?<GYjB2-T{)tc?c5sm|V~U7~h-{qy&_y(TA74v(O{vR9?6~ZqksapN)l#kT?jXmN-`0=V>DTRBiS0{TwI#KuUe-FV$sH;ACz0buH}ZnIpfp~{^6>Dmx{j0|A0M6Y>+*b0=R@jg*LgZ^%KT6$&kJ=x#@;Cn;bz%3(+o`$Z0BU_#vAT&_{IgX9HD;cyKk`fK11Qt{dJ%ysSE!JeK0~LUbkghsaeJPhPKy!zN3LF*tl_yNv+f`x%~XB;)<ap+d_s68XO-U-$7)`Jgc$WM(XCc%4Q3<PS-g&9T=)utn-}|&sD3(!n0y5R%7l>8haDW4JH9y6#)c{$d9#<k&zLq0vw=5rV+_Q9_P!TcypnVBjg%HUC1P{dMmA8U%$k(Z7&v!&i>AeF_}&6Y0WR{9m>^tZ7G`0wQ06$U9YcI{Ux(YKE_vOJ*e7X-`Xjgy1uPeBFik>4Ps2An8h<sSw_oyw@KIO^6|5Emy5ny%b8x*s;acsrD{8Ip@1k{x%iUJucM|DM3^=Y3F+j<d<p?0Qs4j=P$@uQg&1H;gH~w9>ib!q7q!_%mg~eAn^`=$5JWR%aKORIAa2wuV&~q%&}D;e8F334Dl?qKkY#$Kkz;BYiFyd4b;LanLeqcy4<p!r+81%ebwqalvvCjz1Ok2fIQEMU2m}IwdWW;2HW1~A+8gBmeceJKy-^HlC?0;0KY8lYLDTek-fLd-$_}L1N@8;8-5@<KgM$e^=t<Yd)nSI9P|~Y{t<B^ZpEMFp&QlZJ+oEo3<X-a}j<%>E(ah>#fv*k~qHHaTQFc{~N=REovNf2_ipja8#k`V66({@-{EwViN~q>#CH6i3Xn$tk9}+2gy?1~g2NWA{1P@q11S3olgg^oc8`!k9AYp4X`-j*SozdI)2EB*6=BsbSBaR$I36v%v!h{eu)Qj^|Aw%Zq(=l@+DGF2oglU$*gc1o#CFsCZLa72Jl%^3z-j@NKP?J3Y@gOzrM<LDFLr&rw!i|5O#>mrrJ~M9O#w#{#NoBqaoD98(mQjMpDltw#AP@&Z^gE8EP8h*YCrlzxoSHQ7@L?1?58Ot?E%D?k3uJQ~UuUW)irN75z(2h+IX*mogJ|Gk@@VJ>sl&W_2kj2-5FlBBzLDFwO~alXR)_zm@Eyky<f-2_Pl+59;G~O_qM+vFIt@IOa2(056&7P#FPz<b>G~k{O1f?HH}_j-q<<ynoDcTr)9$!xRa*ocJ9BpSH_|)1vu6lSAfN|M55W+uNHzyG@-pGa!G;<+hL4M2_}D*uW8|L(G34NH%+2ob8yhRBwQ_|Vjc~O_j$-Sql+UgpkwjCoReRh#j^?-jgm6!iNH0gDmm<;kaet@)fJ_Na!ovVAPNEWkv^I&V1M0=9v)PnbaT^bx;#|wAQ$hfogaAYds+uF)i0gL6^zHqHwgg9G_ha{UoT=NQ&j$H;_;48`ji&3ZdINQSNwutQqs(-}-pHtEz-(x}Em$y@=|9eeTgYn^*IX~j#x+`{wvIT{U$L+QKm1Edw5IpIy`DG<JDV@bn38OJu}5Q=rZ~Iy>mnEGd<o8MhGiNTL%joLY)4M_vbx9KIbX9{|5E#y#TUsQMM`ts7#SE#rP@kG!<G!w3?|FqOGYupmCJp7!$nNhw002z%PQ9Lff8;7Up%0I#S_3_8S4?UOeqsMP?7*vD+WBEnG00`3zS5ZWLCR5(=cXl)fiW+HO$glZ@xMEsl^kr+S4^sIlAaV8~qU;AwM-uK!ga84FDwwffDt+zsZf`g*cWk!<-g=PbgDpPh|HA?GRUoYlC6u`(Sj{$HBh;DREB=T<k1#TXyfM!rn(uRZ?>CtP`|O6Pzl-1FI*b2NQ?Rr%=%B1OrA)yx=#@<f%zbN#%-a&hYbc!d8p(A089z9Tek6vgafPB^6RIaY8VHXLC;t00ARXm?kJSV8o<CNd+YYj2OY>|MOX;is<IjW_?|sr`_(|*<PFft#x1CTDv*C=AYu8%GOW;pa5xpqb!i`z=IgVadA#60MvIteU+e|lAJ_ERhp0(LLn<2QjDE@z{;1gKTH)k!M;{p6M09uKU7^#b?%Cbo2I#Uh!3dDPKwOa5+yEB!Uswd7nnE+%EVI=CRkLkPiU4H+VqU1UqSD<Sv%~woHyWkud4E}a|<nV@{t#|v)a<)X)Q!hz(UHWq9rw5Q|F$Y1Q8_Y%|keDAzz!%O&xg24!p2hU6;)kn9bOo;zV-z&Uf}DDW0gmI~II|tFRK-;u?FeE~6N38xm6Z>0Qz<Vft)w0S%O(M1g5KAp~lQdz_rm$3Ih2jCYw3sskc~@PX0^lL?cMkZ*@jy`$kN@e_VB(=y71vCT4!X<+C-?q2or)t1UTQJX8qu!B=p7b+9u!yfrKv8y;~GK&ACk%$Ng1Ok2Ek~Dgdk%NNEYVi@Dm4zZ@$T^&oS9Uhu_U+$01S=4`AOadNVgf-5+#r?Jds`2gU1ETK_ma=&x!&aj?GRiC0*!13_==_kg#b7IrUeOBn{OnBX0N~=a{MxVy)${^l(GuJ?Tuap+7<yY*Y++PAO{>q9+gXiT&AZIH{r(gu|2Ed@siu4P6w{@E1}zaN<}W3xDQjZf80p6v~uHKW^+H0)tWS=b6*o~Tc6&|eqr2u0@@&bx;DtidH5Rg0D4XDcD*or_iZ8kBE#cpri8xB<87TBw>b-GaWx??=~3AU%j=@1BDGl&;oXM+J`|zJ&RbbhtVWwSEqL8zB0r&y;}>35FxX~Rps~?mQ9ud@7;%{@D}X@?I3^C%OKYt-Us|rEM!?nPI)+|A??>-bDTpuw>a*-Iwe_m|&exhy#@W3d%dlHEOqnHqtZCQkQ`G0Do6~5tM$^Yo#ZHYzqq+F{IF8dej^o!k`19PDp)c%~47xj~lD~C8Z?wH=d+?=}GYj_eQuX*@s17rXoQM4j$>8`hjGWqZAr9NZSh6{MNBn<`5cqX}K~h?EPWxHDyf_v{C*`v9+IVN<X~|qEbXV-BQsYarsCI=FZtxS*d`$ULwk5LK;;Sxk%aPToo{$s^eNjGN71#C{O-*Kul3}x=Oj@%|af2+*gD9N+6Ofd7X0rO{Sc-_mxt_$Kh&YrDda-Y=m*OUE3-^ia&JSgZB$3Eue>AH0=tbhBRG^60iXyMd>YHwDR)CYki~p%WK6213{^R2VvnnKLYYSHp)<*}B^ANTn#;x=9kmnu@O(4+625eS@6b`HhIVjvy?t}C(N8V#gE3_&Kh=W7#p!lYGi9Axb_#l0FiI)_4o77+QoXv|BmW2n&d(n?0=WODCmC|{IuhG|s|M2w3ipVt+gW44qo;W#7y9-}h9g#!E(l^x}CkIdr#m^>go6)wh!H@&kdBo3$`fwZ==EuUx@Ecs$zwPtcAon-rJY4jJkawI;V|t><g`<TG4lZsN+=uII!phv@{=BDeo$hsD#v@(hVQN;j$$6pP;h=W%&%(vw8efu0HrQ>jL9#nCI6_j&UM(g)bp`))9aCb!v)*b>O|{3)n_yjMh1KY+u(L|kYOJ;g=WOTYq2w&}*R7&ZGCeJOCkHuX4V<;8#8S+aJ?hK=002M$2;)E)Bp?+F#ZviT7u^Tc1q>2N&cu^g5@aEmG6p$gjDdjx02lxQ001!6hz+Z~7KKyci*Dun6a&a4o!ppMijm^ZTqmz)XBOV{2f3b5heP(sT6n%o*~@?rI*=RPdCRGR&Q(K$7Wlw6g<fz+v{tg6tR`Hs{np|5pga~t?3kdWJ|51kE8CWfy@AJ^avem)&gY__SXbj2L99epA(7>`hQy7%r#ZF67u6QYr?3khe5(qJK6F_6#ltBy6H?%8Z?7ZV(f+JjJpn$0+DOu2l+jWd!ufG6(58i>8yVpK2jj;`Uuo#r<gA-&VUa7KtY-8QzXrm>7Kg>Wqy$XT4))&f#H;UQ1{fBv!CgcQI-Wlmfu=5-qmmLJklYNYPbUgQjA@N#fYZ20$a^Q`AK|d4p4sVNu4)|{GfjDQWnskTfy8JE$Vv!r4u9=1a-&&(E;r-9+#(;nsS|&2U2ByMyoFzxEtpnyj||6Pb|f;{<QVtRoItsNM7dQ>8umGnYr=Z)ex)37>?s(aw%mvx<bv%B=8mlLGr<4)h1w>qt;_Ke7T?@)HU8Yhw5b*dLjnMy{wuRQy`5e~tB4+CTuGt)jGPPvYSODR0VUcaZsT6Q1Rz^mVr3Rd0<z>@q%wG?LD#Opb<b3KQ7p*HdjVFS0m>fzYqE9#fC~;WcT%Hy+L&}pP*?B@dSW}}#(EL{fD>nz%or$FbeWc$QMGa4JJO>l6WsA6%{&KUNTktxXg@4@7~IbHJ&G*4OKT@=PDI}XqK_BOy}E>0cM}W9U6r9cpE9g1#Snr));CymJ7<**e1B<%=1@i-O#SG_0EY=IB`ZTvHOnSK50Dg{)QG0y!fNMHJvOMs8cr13^?;B1Fme(qbqD0=3?lqbRD^8xp*!cpk-7|}8`e!_F1unbX?_V0tdN#5YMx$QiV*N>(oCz20jA5OL#Bkw1g^QA6guV~K|^zOK;8=d)LbFDGhzHXt&dw@M1Mr8*WyExS;=){j^q%_cAk`=MLTe4=d*^27!?ChH-dx(UEzw$DI&0Fpv4m^Q%tI;XI#-?-a)r%Q}i22(9p)%^p+T;Y|E%FMBXaLQ|#1evF8=EDIOL}JJIV6Mg-Hm%}*Nbi>Q=Rol#?y%cgpYr)2Ub&b48z(;v`TtEN`l2=jW?F0fx4IhA*e%3UeAJDpMXY0XosYd71rbP#PNxb`EI?qfOYk-rTeoRMWRL%(Y38|a&Z`KsP*jEMhTij~yR>;+M`>#9<{S@19w;ut@EqVEe1EkUhcEBS-^!$q^Rk%_gi;?3;$2_aOOSpMWS0rdy;&E^w1_G1$FwZ>Qv@5qDc;6vUm+7m)+J}%<YRd>{E@xh8cexEY|iO{PFr=d>U0OyJefv-Wn5C`zQ`ngj@nwOAND#&;40D)-IQ7Lm8)IHV&b*c1jjd{n_TQ=}w4`ne?;7NJ~aNc6*CjkLXa)ShyLZrW?WTE%}Ykht}^nQ8Xk=_bf`6M$-i^>JdHaN@XZ0HG;_0L`ERfLh;BIj8Tg6%yHbTey}iz%?tzHs|FP*swMg0T)Xg}Zl>`Ndo%kp6L=q{+VaY2##$R(~uO0N#xqq}_VF(B&#gN--xA`WGN>wcIDR5$A?s3vTLWRanWp4S=;<Ld<x9&@+F;MN|1^UFMLD{%)sxt9l=M5_;RlU>@wAibZ!;-6SpnhtR%PsnuJJ+0RFEAr^N<!LGuP0EZDkc{TJ?hX0sxXhvVttm@ogyL!~_YWb{0*i+aLQ}Y4Y(BOZc4bU?}4dUC1+9()`B<&gmNZVOHiEVrvnxTuLfNY_!Su_zQWW{Lm<`6T(b<ZAE9{rNw+|2AIN(o2&196ZkuFmQGL@S0e5~8dCU@WNPDvz%wP>?<}#HF8&w-LHBfEg>VRz@0~9nxEE+!aU)MmFk}L~6@OW@Rx6mLyA~*?M|x6%uv)MB`JN*@i$0&o+m6Y@5L4WS9Tq6`jGGV4bG*1UMNVn9&hK*D0=P)D7!a_+70%3gfM3&Deojp<s>MX$ce@Dj_oiQ0oI1xbMYB(<C^1bEI-@1|U@bY2>WWEv{8H!60<W8Oa?D(r3R?j?)%g1mubpe*BHLggK&fDFAUunvSwT%2w2HoyNC834%$ol+D`1OYK>>PiV`;sX$G<#78fr3j-j59KmRbCMQ<czMCofTg8$B<Wz=o8wXMPBW{rL51B(GCw7(k0oNq3CS6=K@zvURz$ao*VyyaLi{XWV1+-3Y?1qmX7tZ#lL6XC!uF%zf7C(gjhEwHTlN@<F7J0rrP4$8fMXX8Xp>^eT*p9%`n+Z5RIKC4u5&$_Ip3041H-S1pdT~IedWt8sYunR}7%m~2VB^leiv|Uk4B=Qz44oe(!&RB3VqD==2=|1_w}KM1b;U?8cB}Ip(6r&R6E`+o8KCK~hBFHmiQdDD-4L}JMJB=1X^Ba0QX;mc>`4%1R6(tS_<xqIHpi*HBDC%@nezMXNFd5wLD5g%SnW6~=JkNq^YJmql-^36)^x`|DV>Ua=0m1b2_0n;IRpqjsI!}Ha<nol2D1p6>7H1pZ4Jc0iO^<w2uxzYS7VYj<vy-#QdHyY!5c?xg%uuXBR2r6h3b`C?J<{WwzKZ05x^G()eQMF$sU3L1mBGP%U)RTp2kb4qWVTmB~AvyCmh%b0{NmXg7i242%3tI_N(Xdmy6`Vu&*|gvMS_ffwkE$$DeE_J8=g&od_R8mwOMOF-1x18If+UA_6Ir!9%ZO!hHEgUC+_oSy#np9o}7R-WQD;7k-fjNlalKdQylEK}n7pmG0n<-r?nB0Fa4=reMr-b<-(#ZGwR<8|41_BQhy{mcRhnx^D&)*z7&>I|4CBH%`MOaT}W!4(Z91*|_jjsIjbNqovVFVeYk4V0mO${vcZi*#*7_+!py|Az;knUbNuo$v9hM2;deNgp-FIzE=Hu!<lg0Qw4Cu9|rp8%7Mh9DXC1thl}3aw=t+<)JWb@+ztvlSM9>zgEct1&2<SZII5ne=}0CnHqmSIpq3aShfGIbK(W8}ljT-DEMJc*x|GS3`}#F^ShTap(z*s-GKRVNkPoacYlYaQT~|~F15erl1I*8|As*!WsVHneA1N<}pQ3|uW{M-)p`T6)M;FFsj4I{++553M{{i-Lq8V_h?T7|i)TV}zN9Z#xVigO^`I#TuUt2fEAK!0YNN{qScfWy;Q2FMsDfhZbF-SE502p6Ju&<m!Q}({cXEsHJ#!(4jl6z>PRrP0jqI+_-6X<c<USZM=WeO{bvDoMep~|jNsLE)7D_QMQt^xyD>iVVra-<pmOQ_;pz7=?@eZS<lt7#^=LF85c3k%LJ-eo}s_dyft5nx<?x}8x`VRfp8C!Z_e(}7W?26%8Y6Nq1F3Lct%=7`t=zMjZJ`FFy&K8r#=yD5fL?_M-1RSS;V{Is8WdU0daZN#uBV+90DbgV7<v<gG02WPZ}^mv)f9cgG#6U`NhD`L-v10n_Hd1fkv^*e9PJGda)tOp82_KiGCwbRs|p=~hkBn$$p_wM5bxau~X^O=<wv5ApL2gfGFK~RWQw<A-<ThKLi<f)G+lavjkXr@dWY-La%4AE1|vxq!Pg<%eJY)YVP9wgUdKl?-CK+goo_%@F#|Ac}wVTB7I1PSMj73*&gmPBrXa;BbNu47YO3WK1Hy2{G+zuf1_8yQ3ukwLGO|5QJ(4fajXYY|Md>=p<1GF$wC4``%6=(l9!`HC6sbtRmAS<7qNqRMN7zZsuw!QmBpB*ZcQf`zMFCf&ba{5iHk46e@bqjDW-szGU~8j*2?UvTbSEiA+cdaB}&BMy*#+`NMZw^J`;*ThjVb`qP+xTUz{Qc6C91Y}ZHdqwcZGuh3${_@&B_$Ep?)x0K3G<?7xQ&QH4NN<ly9=;Z!hDFS_H4X)py4q?r{o%igYYhNMp3fD|GI{t+To{}im@Gct=X-BJA>=^99(970E@s-t(fSktQg$jsIqav3T-T_C%Vta7ZDT~+PY#`X=oL=Sh!ae;4=p2}E<!5t)Hhgydk?B`-JZyjJ6nV%spC=xKJ@Ib37XZ5Kng5&R`?yTMn;vY6b5{)$b1Dh$bt2fxt~P@UOWg}d4yIiexzKGtWD$)*6lX6wG*{RT`W>IHbp&P5C#z>Ln48FwI|d<5*ZcW{u;}}YqVN269@2#`EQiy{KRuXpsuX4Hrx<5U-d}x<S8?qW8A!mO^LKgv4TKUo6c!zfnaOasi)`OCQ6*qHqQwGk^qD&2$f{%u$SprL&u9;c8)f*ZG9xatA_DEq%15t-`ynbD?&egWqN@Mpwl;U1g2cE*qgPsb=EK7aIRdmBlQ=tOs$gHH<ah|^=?tfDAdD%;lI$)letX8vfv))C2}SB9f_pr9uZh_+GdxCnWgdle>pghONK<CW;}=mE+5-Ng9r>?h1H1_I&o~rSRe|RF@ay7B8Hk4|8s6UC#=R9YFgMPN??hIe`KC~{;97vUqCSsiJQq=Z7voN18Xi<LC3phGNWR~(~N)mJ8v->*nUIL#RAR9Rm{s4aVYo+BRE4Oz#g7X=*to;v!eH<lkqrYezP8IX7(yctoYvVm5^&!B(ok9EVQ)S-CWbdbydHpeY9JJdbBP=BQs6g)ru=5O-p6cOS_bBy>xxX#^Ynen=?JXyEN)na(JhB=0d5@8KX8A!rIRpn=`J$Yfp#Z>z7xhLPY|HZDR@-UsFx>a)!VQWu_htvSj|}ff+l-ii4og&8S_;-Ga0$n~yX|U28|%_b6jC)Mj<0JA|ds*hi_$8%PKboi0^P8F;lRV1qWf$2MXgETiksSnUbkqgC+<6tNi8EM>7H=lBvmPLlDsFC7N`x3Dqx=1NRuS}4);i2$;qKtY$)!r{^>#sNXX8?S3d4|sa0!x$#t(}4}c8pDS^Ul_+<1w#lu@TBVqu1?a$N;u*~Jn)AQX+SR+{)9v1q;kkXDS<+)_!eTQ)W3rJ=8Qo4j0sDshI;KE3aD(l*gKB~6+k|X8a1<hVC_EBYf+Ba+hsfrFxJXxztr#>YP1eIdfRB06$PNq&Qp<H8s=7IxJ;-K^+1HWwwKy~N<Fq#(==+27#vy)j>Z@lUXs@p=xxRBc{2eQtWR3KkLlE2<tr!8u(ly=-CUh_=``~-<rysO=}Ax_h^H!`D)7znQouZJ3qG&|IPMFob#|z*%3x^uMq#jRd^U}p774S#zBg$KDZ@q7kroVE3<OuLM(Lr2lxoK^cKCi&%quB?oX#lteWWX{mGQ|#2f*6t8VAvTiTQTmQHPEnX}mpDk8No`Y0=xGkxcVMTacd@b0E6-pkA<FoIyO}XHG-vq@Frnn1H!&z-Y^-P>IL~%T-M=b8JF%2GJ`uK?-bd&gn&n<yY$c?HPBPPRqhsNNKG?@zWK?oE(%XR*`+L{-dsI0QZN#>W06=gnxfbdSskbaOHKkl!?mlfA(KdxBnJUs7?h$EmCDgtmN#GjX+ouRm)9WV<@h&$-%yoma%OW+B-F;pj`_of?A>G#8}-Z_|{`;8|)}}jRI8Xr?;|ww0ZYrQjeWKGzYfn_uIf8Vv9rfrS*zPS4y^ZLGUfKf6LVN1DY+U&28;sFTLHQr9}on9XDB+n?*NYovs(AU6)pov*s5^Ja)5qA`OrBBn`!he<AICF!-srbKSpEc6Xa3u(1&|PBmMnseZs4>Vlcj$#4o2_CS2DGQ?UvLIHS5xq4Y-4<`tGO)k-G7TgHeXvlp0&@At|lV18;fCwEclC_bY5ycAgj-zO2ma5F!0~#zPY0iBzz=SR{+Cm2mkJZT~4j@`SkhT|rnUAtVH`aL~W~N2<N?c>?N&sJI#1<dO2(?(R<LpN9Ru&_<tjdJzc73~gaRicuA59^-_Yb96<$wbpRFUc)K&}8QB_G1@X?T5NH4{njz(oRnTM%3%V`nC^Ccir+Sj?Zyv@Dg{G)ojKFCGIq#+oOm%)k{tl`saMkZ~mGm%6p=A>ij^0~U72-)}rk%RudaN$K)(W|t*|{2<E+=%~Wqnn~$})X^8?1PQWbZPe@&z}V@E2V^&r6EutEfil07lWRtk+^xD*m@JeIpDOjG);ZI*&T9|gpeXy{$Bd2yx(g5OUih~~iYn5VMOCGu?z)5-uWZ2_R$Gl5vOFVwTgC#~RDE{qakIn55X$A5JcZMB0gMud2y(a~S1RauBpFkXwWSGnyMrvQErYKHxrE;Z-$A=KaJSxkKzJLB!?0@~H1n7342ztw&?DQa@)7Ok;p#Eo1Jem^cS|}k|Fo-R@|I}=LhEf(N)esHgKtJzI`P@X40sEzzrq35xznJLexvd&7q;jrrNVHlaD^bDJez6=#$`d$f~mSB2iB1pVydqU<(7A9o!%M_(<w=11elUqS*?QOHNp>^h!_TZ3?q|SHnfU0Ip7hvC%e%>P@a9gCMlfcNz#o7WkRmMk@{?GuXoM80d&VdP2?1bOhX;Q&XNhn<pcVYpcZ%r>YRT=hQp*a*=^UyoEWT0HnZdSuXzI#N9X?Y6$Z<lW_kVcQHZ*21a0?MQ`{mTdbk$Oo?@<9rb0!ffwGSb7n`wH0LT5DP{<>LRrx?^=z%nh9t6q|`JO=e%87*MA+=WLCzxkz01@jp7_xj!Hh_&813}mYKbOY>X8IPfVWlhZx7%cukqmk+YQAtT_}(Pzc+eU|(I#Q$72nal^lx9MWPUe5U5M$gBf-Ljg<8ssL}VcZ6vc6Lp6b?X)4(*>ja>xk;b}C5rHew?+4G};F+Yzb&z(M*tusl^Ne;smcvALOZ0=a89e1Sa{C+F@7sbf8y>s`7{%bYSTJ|;gJf>a^A=u_@w^p4A-?1e}8oEPTJ5kz!q^?6uVuv5-_P7qQ+t9W5Kp~HJe?O*Vl#{el({0h-zv@Kl5ba#WVamJu#?cZ4oJFPb{rG-WQG?-&p3uO&Wk1=3T8lA5CGOxzv`7R%2-+2QvL6SIlg(Sm1e0y<HM%wpkE{n4E)<a+)0eg%K1EO*XS5qN@WdJdPvx`LR6|?E5?-ZBOn8_FW*P(fMuOiN8H)#74YM&6-Wz)s^N?^l6Irw(4S?H%wcC*E$i0&Fa5@(1wvRxkNHaOb+=de5A_O3v&W<{gsz?^hQf+!UUu1l7qw=~WJfOBYO^nlmD6}U=o{eE%FP4{atRxXOcr|Wt^2YN|;P`d1I$b{lk((n0c6>3isH2)CsSnt0uj12+O-rOkAG{CzDK5Ej0TznAzH?_zN<XZC_F{e*uK2^I(4wjaq3#^pg!~Axa-SEdEx3!Zl!tl{*b_OG9Z{UF*%*bcm6~V@n*kB=Egp`;E(D85Z>T2FJ0Cz3uFLWbfl_GW!N3A5mf9d##7a;|JE7Fww%#v={9x`D<^11W05(piyKKZ;Y;)g?&d0jQ&!to>KEBfEmRy9p+wenyPoMzmqWkkpt_HshGUZ4Fig0(kov4`X7*$?+rIP#^k|U^fzi}Hwm=#5X`UhhM`Vo*wg69PUj5qK1+egovWoGInkY^vtV5`{&66y&lME2_iM>u21<@NY7WLDMOuHl21VcRXxH9D)MD%b>sPQUq()zeV@c4WB}QSCw6t$wQhB5S!-v9Y?`X>>$*&g0#FEYssC@T|F7`G(qRo<u_A&MQwm3D~1QW#P>Y4uobFS>|McaIm8h#y~hvR#ON0RnSYti0RFsigqnmB&;B$El&0KvjJQcB#~+j!t8SDe+n|B@2k^D>|!t0`<()UjZl2o_hP?1(CSPVk2&O_mp`iKanu?%Noc|(ioEdI2U*2FywVVEj9`HPJSh$NX71QX2GDkYKnG#x_iioZgQGjJnFO+%xXO31Pw3s&r%`7uFW~?t#i;}1wD;6HyQI4yEW2Qg-78V{28p8>wQ>u7p1))9M$KeUgn9lROp^3_XkHu{j$SLF^7`58D|cRoosXZiA~(x*Asy-RvcUBZZ@<Jj4e765+3eCkil6}?Qlh0nP$T$TIqr5p>{W~#m%>Ye;6``2UsZ~kBJhqDL30m9x`n@Ibfc+Nb3I~SmKyAE>Va~8$&WFL!1A4iROQtOWy#I?#+GgJ3Xe*5<>yCvp}Mes@oQB@&3jO*Id^45As})b5f1&@a_K4eqt<<CNTC#*y^2RsUP95~OBGW%7j{Ar?*NBLJ79@tQRi8BhS|0EZYf;jW<w{`f81{A7;8R}OuX;iHkzKt9`V}=-h85Af3%eF24gl=N{6Cm1VJJd;<i2rzvE|E?%(w^HkO?RcOY3z?iOdNm?~8DP{#>kEZkp`S^xEVZe+su4-D%XI#~K6{vi-mO*S%(B8_4D&j+u~+wSt4kojL>9jD+DaSPwJZ#Ix{BZ|Kxsl-htzhGB>#bF?lTf>VW>DNqikIGdCkX-Fl>g}d<MqxM4fHX#jT=%m1DPlL=ovToX_m#7Xevl%Z&YyU&FYKq%AMQBwhc%jsVc2tRG@e5t<PqsC1lYYG>v*jM?|gGhA{J*2o)Vka4HW1x{MM3OIS5i!tf|FO1$UZv8I&Q0S^dH2xM^%4(2)zp%2Y=-jTi%id9qS{qLZMT6Vl25<|hNvK+e9kbsMX*UpgV22ZA+O^1><zGv;v(LM>nheq;y4q<EoecCQXw*BE&r3GlC`C;zgQ=jNDkCr+=+OJ$z4Cbpk6w>a_gzEUapSdBnt6$0mG`Il;ODgR58O7EGLQ_BoXCMKh2NZL7KmoFNC{7QgXb3;aqRjVq+Qi+8=f-7JNl@nq*xTO#rcTj>HbS?H6^EWYixu+DBA=jMYJ)=&J<S6##gY^$cW#8QLlXzBsYy={M@y3*)TP=Rd4OJbTx)9%uT*>I^C`RBPF(#CG;6VjZ&=W~`&mlZEYO{bI_k^BnKsEkqClt<L=MOE3^9l&;x0rvjW(zcg1%gR}uQIhC{;=}Ncr%6U0f)D?LtWt!Go_LS*8nOc2CXrnK^o#ix92D&Ej+CTg>ui#Ht6{!<X@C_86%n*<YgOjB;~r`d)P9-T!31p92Iw*j3mLaOlZb}m)H{6TfzaSaONCyJBW$#mlHkXIj(a@t#Wq;4oU4s5=eCykykSDya~+uz_|P=AtRWlL9Q$Dg3g#{Bi2fd=qY;!(i>hui=KLXyD=2N3&8sn`WxrEzazI(L$#vllEJw!0hg({TzD|@3}bVB^rg_9rCF^FSeM%KAqi5-k_<@HSInZS_TPi?tpLk5iN&p64FU(S>YHT{Kc@rjE3}#IU=5oHfY~DB20CeSckgRaYAJ_JG!@G@9QV|eMvFSbgdZ+v?N4aVanf}#zB{8sA7kD%s3nHM3~?w*Yp+(=w9rovR>SW4Zb-14uy|B6J5W;eVmmsnP|&$9KZ^6J;|~0r&HG8z4&%-R`BfPHhQOfeeUlBny(lWMEz-cDk|Yio8`szhAz4AA%b9>*%!-*LL0yeoQ60L~^`V#)9$z@1E4RR&dZ4%qsz!q11a*gHyFjUjf~ZcDL_x)%shY(bs7{Fp0MA@*nTpBDSO^r9f1jdxu2Z`yRgI%l>XIHwNM%fTf0KNlLmkG_H>A?(M!w14ZZY*vl1fQcIQ<m@OF3t%uW5!xIUH@coLlCZ*HHe?Y}{*dn464Lm*iOBr+%4r$$2P3{ueT20XGu|>R+^06Q?2c;#?}oYC^^WJXS{UD8kXQA_d9K-Ms+;>jp@X)ohsSmZ9@ReLhuX*OjN&Yd>~z&(Ffq^FYCb6NzSyvzS9dbXhZ~jxW&)hKdgie}mbB-chr+0ioIAU(*Bm>fBFOMfSg2**r4QK9WPtoCUU*s+DWYeu8Fx>fja0Lt?jP-pT$B>wy5B11?F3PyP|ScG@SIv#KVVcL;@i^#A~0*jwW&6FQwK7ijQy4(YvBq%Y)?p(l>D8B%5E2@oCZ76#n7m1Rpsxr5cOPiks|BA))zh6KES+cZ2<!-_+b#~H5LvaB3W{@Ms&Hg6Kvf{3`%%fIYm0quuGh)adFxbN~_Gd{#)ctRLXkVWu!{)NFbK=!COfR@MJ8B>ssvp`_Qk3dQ+Hnc?C@DE>V<`N;LEg_#>DEOAcVhi2t<mrj{E#vuq!ED^0gc#&lB~3BPINYYaaS+99(OKcQ3~`%@?G}2;MoF?VD7)NJgJ!|7SOYD9l~+QREc99Z^DNx&?rAM()^B`#30lCFo$imOasP1l20dI340^=kqFtILT*<|$&oh(i2bB``sM6L)y}4h>L!$xf=Md374*>h!Jcf8DDU=QSHrh9Dczm=VqL{I+Y?hB@*^lM_e(cRAuPAb(=sjzi<pf2R%~eVi`_yvNS%V5-CX^~JE{^@NH{^YnlC-ehrcAwAH}f)kp-p)tEG}9j9)n6&n1MuI4py-<?0lClpEaaMG0t|vpcJN$t3az{r0ow8;)WGBHOcc$OZIsAmRf@&b>O+2Asw~sPzoaA$-r%yHp7_(jX&*B>F)iD>w)(!akdzLPi#n%b{?v^CU5d?_%M^a0qv#<5YO^6F5I6W<+h}KLqErt6BskcxeknDV?diq!IM(Z4E_AswYkyzgbM5@mLMoLW3O_NLPp52&GCfOJx^HA^qD;fq?QL1+W?|k#Kj(N3C4$zOd!&P;p84j%+T^UIYt_Jw8d}D@FlL5?)9aL5Kp27Ed}lgIG%K1tK4JtQNyS3nQJf*E5=<xaE%Vba1CnVjSh_8gJHUz@Edy1EU3eyAyR8rnI6?k?w<|-kOgOP(W8M$8D`J><EKvnKA8p+$k3pPj)1ue3|F|9jhX}V1hzMOaH>-L)hvIZiGh~=lbGGfClNX?n^YMLIo^QUM<?Pi8O~@vc(+qmLQEs<(o`QSqLLFe8=hvzmU#M9h6EbVeMNnmi3SH9lbkS|>ue^T74~i!1wmyEsd!W6^e#o92!=GhscrGm=x{?Wdx0OZlV=|>q-tmp`1mKyJ|J*0sY;n~rFfW?1eO<;qL>hn-R%Uni-j_yz|d(PBO{wiYx)YgEGiaw6EwmOYJZ?>+%0u(Ey-b<<Bm<<BICFnI2-B^i3aUw0ePH0UfF@>yEM)w|4obyDGuTqcm@Wo^&30$d;?pLYeq)V7Z-_@mhvQ)5$`LFd#Q=H3NcpM;i@c>on)Ue{sGp{5Vq=m_i6@j4;J}tHbdj45^(?~;*mPM8EEz4smT%lwmrR=9WSOj!c$-9?ZUIk0B;D&P_O_MA^)kCB%Gn;)kKrPUhjCT;0QY7C#5bjM{KV=3=x9WD|vzH&@0X)bL~~}W5U^d^;D;kFI=D289OcW%ML99Js*^da&*xu4^!hpco~GHgeZ@RiMIbkU4bJlX9Bs~f>0ik!|h|VyMznw@eL5B)bkM*GHc?0(7}ZyQSu8ACHZnrSC#iO)TyiU4$W&3^7zV<OpKcIFT3(EeW_KY3m`H-8b~Oc$-@q>yMVHh`Q#~_sj{vVyEA(-73{v8=wWtKwWqd4(Fe|{lhfvRfWpL0V0k+&M8SKaz<<MElZ{9e%Y`vl;6LI+T(B=Q)j4hy6C+*~8Wq1qQGA&fS;GfrD#q9^>Fd8QTiy>r00SD~K-zx2(!1F8eAtAlHR#RT^+(a*6-{qIVw0EH9?^?XK0%dp>`Wdo%(h0;Q%zB=*^A)5yEe`{)*M+HK|4cmi<YWR5zbG$I*e3=6ZvX%l^|xClF1azC6)9zK}1}VTPA?8fi-2%(?=-sYvk8bqFD<q%d-b|G(j<wdvDFS>H4PC6lr9><>-jO?-u3%7xy}edwKuiPxfyCNIqVyrFumeFl8vl<Dhu5c5}}-t4b}8VUX~@mL7&%V-Uz4L6QIDh(~N)yZ*iR0Rf&1kmP4=KnIlnZ@_ucnSf6YI7+d3Tmjxi0w#Y|kEENR%93^<>@@|h;1*=iH>K^UN}FFnJ*dmM`+;=ybBpeL<)iI1bQ%7d0WU<lXP7}}W@*(yi0zQmnc*j4o?%j5uU(@fe%42iO>Y>Ax1%W!%2I+Bq{IwIf%IJ#?D|2$1qxEd`fRP6G0-G|1Q&Sx(IGHypqV)m1C)eIv|#j{k8qWFg6M}0-mIY#{hqWEr{5U-Gj>I9%v2y{Ik;qoa&f1SkT2H;Y6I+l0t9x=xIFBdCKP#Xj+TgRzh>VodV!-%Hm3hW@pL-L-0%->h9@8z0Z@e$qd0)C*C=*+wrT_+^$$ho&<xbB=CVUpTzC#oQWmk^zEoff^0>qlolWQq1>QXvnRzjW2KCqtE)t2Q34u3^Ic@3IP(6j>NG9S-NZ=gF!58`ZUFV0a70F42Krhh709Av)o$>mGL|=%Zvv{9uMw22{@k&JMmo)0Wdy!s`13sf&f-+VJP*pZ*CeFbbtv&1J!xdH1!Jc*oX)bS-+IEUH&i*hq5F_i>YgF(WL(m4=TVr`qexOB0hD+{ZZ6>u_no>3((1&0JP85pZ42uTj-$yJND2A!Wq+ic>v7Dc_o<?=zrp}Rj@ItC)xVre`db?KObCe0vP)G%5m9X?<LE7mc*T4<zJ|+yMK}T+cLBZi}Y2hL!09w^ubVaPnnYBJAC#~Kq;u#x%lolFU|0tDdB%`0-9<{QE{Y^{=G_x2BMM~#z*vE3zNZYOR4K=wkWE|W1o_H^w6lHS{agV6-0KN53X6sdbgiEJ~M7z*W;{S+Ov!C)iNzzEi){}uHdw@DBLeY*y&VVJR1rz<)`iM#H20WcD<3IFC{uDld;DcMa+n=KqmysA}_YuPzeVK5D6{IrE_G}vUCuDlm;N8M75>7}Bjo=JHjlRqxE}%`Ze#YOYEFgU87A(fjL`mxLY`8UkY^zXg0f=^51g4x2QoH^WsSu~6g1eAQyw#yRSe>IDaxHwp77hv~!A(q?A)dg99|_0Q+xzl_=H?DL*6+;~P>@U^WZ2y>e)Al0`w{p;M5SuE0XqjZ<Fp{%e&~*KL`Z?8S~FV<H)7Z_4jdR*sWKm<1VA@GCc<6iS<*l?p9-8m;Okhv-BE)I&S3nDr2aRJD|rXw#r~km4h9OlT_ur%N*=+>Z<LuHH>L|caKg+W$w5&rGNhpk%Mh($UyN4tt>?vc+5x2o0}h2cRz)wGFp8X7q;E?Hh4!ox$f8!_3Q?-Pegx%pF$g5oQMT-@o(%P>KX4biw=~@T5aWD#y#~oFQ4qkLUt@gvig}Oe(NYUn58eYz@!GwRptOKP9r&A7QhDthn=C<z5T3WEGFspcJ8XfSjHVK;0s7`Jv(M^R&^6Ay4HMGMyq3ncwD7OmW*&79<eq~oY?XtidLcgoRREA+0wol``F{RRm*%|$r#>Mu!~8K)&?YRI&bh#ND8jZf-`ppDps77uP=t2R+?w@11a7-jV?!FVI3WF}ohi;ihho^*hO{tvYCqiiRMxKB?NY+YTs32q8>oSgR{nPaG$9dsXsDH|l*JD%;fhf`zbb{6MjZ=G$6rzPhH4oT2*sYV@<9Lp=Vh($L<U?v#iSEBM_|n<QoDYxJmIX>!D%?%L<CE^2fs=V@A`x8N9+)7h_@P_IgHuh^dcnqf&e4ai`A@$924!d$bAS1BnFRC3|G4FjWbDUO&UxCR0;=o1e6MHd&xuduamhTeS`rvU|(>v(@fh1Fyc#D*CYSg`{7X4B4Ga@Ny2p(OO3KRNILN=v_&j&gkr$d#e!5!53(Y#qrvQ?(O7m(-)Gfqe!KO;{iAku4=UvEgUln0A5ZXu43im3qk4@H#yQ9Sve1ES0|nKE(2z(~52(6-ST;5vP=b|WQ_Ue|txVV#_@L;HV36Eu#N7sQ*mj8Y?!Tq(Ay_S)dx`3-J}%MujR<|j(~EyU*&}k<@s-hfpS9fZv+`?#{!r`>Da#ycNXnSL?tuu`b-7B=wloFewMY3ie>!_Qtdx;&*?N6NU*-6ZS{U|2B9j5x2~6TE&ZomTyo&?^i%`$Wztt7Oz<;paK=IG#-*RHyY{3AYEi(ZTKl%@f7Bma0BDZGs)QQFwCypLVIix6lzjZf~SXxgm#007ka1$XG39D?ptP~<`r!rxC@+$Y3yQ!q*#yq3W3K}gtp4^A&inhfqL2(S9Wv?_fq@j}W=u2(1kDdyJvG7IQ5D)#j<EO4__zkh8gb9fXXC3?3OPF-y9*6Qm2w*^Osf$v8Fc{1VBX+&TMN6+m5<eQiY=0aD2eYbxCRiF6Au)Xa${xVruQY<x*XdW{!d3kG;RovfP-_5Xlmq!Wdl7nZ*n=QoyGH$<L2MDBpkK22QxXNkq^^h%mB&WFmY}eocldmCs}-^j6uWmX0_H_IU`(Jv134Jp|6TAvOf{(aP24FE)&~`_!a)p(8@u&lr_Xvh2N!b8zf!Y{3)~(jev`@T>*fkb5t~70QCx?|cj0OP`yE2H;L{n}%D3j?0ksPri1>>Dwh)1w$hE_HyF_$XISD8Y^FRakQ76}PTxTSO=nt%m1xl&v#EMtvWJc?tJuycU!-EJ8|LB~~#FvHoJZp=h+lHep5}yUaxtmq3KE;STVJlOjoi805JI{7_zL;VY1{0pa)6pYR5x~Vd5wNyL5HiIeCR->*BE2*V{E92i>s_RHASod`T8|2)va;0Ow#U!doSd<w@UEKt8bKldhKI_~6LhHi?BUI|5q5zy=?qB&g7(x$K@bO|90UqP^gd#J!b+HEULyq>eO#Sxt>?~&DcDPpw1&->l;9Op4hH)F5}pFxMup|V0>&`y&hceg+zkzjd_s73-u=7O_B52ufhS0nTyiGsZgH_UOGEtWz6ScvV#NIgisxT|h9U%BJS|*h_R^#yVrspj8Wh9_K4QoGz^RT~W+r6v&1{Ibm{J=#uckP&?;|V=rKnsh%Ex}bYQRue#HslW5j|h>HmDN(+nijZwY!@k^DPGzL-!*~5yc=iU^&_xpyc#3b5Ld_@wZNd(%jFVfDwM93%%lS9|hgTs1a=R7eGw3Wk#+#9#q9K0}#UeB5FD~Y=~&RkD8C*_O?r3ka}Um3z-X9ee$vTO4_+eH*sl`v3{=FqF59VcAz{uzR!R9N-$A?hz^zX6)5ewKnaXOhI@ZI{edjr9nQpGoNcqf?2!brk2FsAm{v+_ST^mOs`Sopgm-V2`FycmR};cU;_f{_B)k%!o;Zlyw-j;3<}<#QZax>)?L#4G@ePKPiDLvr8D!Um4-3CnzhhyX%Vq^MP@odsSQp$49?s{Gv&oMu#r`{rzvFmZ8n^-886Un8awWGL)~9Q&nlH?(&NsS!h-4^CYoVuO=lD{qiUL4(Z$!PX7FxsaJtZQ>#48lf0qi6~j_$O6zzMKDc$c>o*2cd|0eX0LD}JFHU(k;A?5nXxJ-Ikq)F%p2TP*_9usGzg9EaoA6dGR`h-=04&#|A2&{Qb+L>m$^!_yc%_BAptDbn5I1^7;9kZcet=gv&Bx_dpaRnag#Q}<?vkgUqu3K0R$y;0%BbyYT_4_HT3bO5;mlgKic3VG7xdj>3Cg$Oo}Mo5OcCvih43>hc-+)mXye$lnvN8yaOou^|q(T8Y&C08d_dok016{ZrAHntHB+Zq7g1_Xd=5}|Bo;!finUmmbI4??VQ^nr=O#l;dyKl@Jv1L{xdT7Nd>oJ)!l=7D97$md)ClSF*{ot*hzGDVxqZ!I=dkb*N@7i)vksOptq(_8zDne|`E{KaAHFN_iYb<@Jqw8&AsyV-nq<WG-Mo_g5JYIGKRHP~KfL?`{Bn?&zwEv;>_Q8(EU2g+z!mmnyYc8!JnOaK^=^<hZO(!?16@d-7>RO4`8UU)~1*W>c=@EOF;YKSsA$S*H*Gag(t_Q`h-yl1bpXBAov1#V5~u0_M_U38dyC<yOZT}k91Z*Vw5{J^_}Vd6O=5?9Vju#gpmhLdV{2gt@1b%U$paQ@D#kJeJ7Qhv{IaR(am)3E8^+n847vjAf<h$lTyv;@T?;L@$RHywjhE=8xGZ5^ylYNWm937}kZ^X)y(;(F#d<!8U##ax<sTEKnOpuK-d1K(=(g_P6i$8q)Q-YaZu&cZLApRqbBK{NYfZJ)bjG+M4$;IN>(oXAI3@~x|vWaclCx4Cm~3vl%?fU3Ngc2S13Ctrj{DMYhs@DbtSKgeZJC~WcVX4=R%mV|Xl0do724mk!8(&e`o&E+Kv<iL3O0Cq$Wg8fFlqCpC%HIBA(x$qG75UO>~<mjl-j`t7Wbcox7Q6W~A)hPfG6!=;mkQgzKcyO7Se!@`>NWNS^AkBa<#E^SRZWyrMr=l#+3q@v(A|RcF5qd6UP<b``*Ddjq-Q_B5ape+cDD3rBYi9OW9{pjL5K0(I+!*26Qp_Xi>+?66CzT_Pa0GO7r4i~3Y=$LZ7MT<lt-juCF1shZl$AvZKn`lI1yuEBW=KNWW-~Nqu{mhR3=Efw*&&4=PXL-1?R?a|(5QZ<JN=PME039WwQldVM#Q?T>YqVa*DjY)WE)-lm0$$DksTQ%F=LYoVIqO_8#0H&mL{cGCq0Je6l>_)kx0DxT}2HpK|4<52iw8Rz>B%>$ud`ZY><YFKD+h8o!lp%`i)nk+=i^TicF}36Y7*_2XH_-rM07Xdx<f879wA5R5Ixl$<aW<SN8rWK?fZ&KPMm_>-8rQUn}RU{WK|u9kX#lU(aCe7t%t-6NZ3(q%dPGO6FV%0<^v2y-ai{B1<SUkMSKLd9%TY*3YLlW?U!jKqzwHdP*9peX;(yM0yhZT6Ab&HY&W@?v{Ls;$PP-znen3N|5Y(^m^ap7Q+_j><lklEBPV0<(nx*c&c@g)ikJ`-qP6T7+}yR@e3MkarLwv!8_h4l5Va{yV{*{g>Dmgzct*#v5oR&(Y?1XI2>f8LS<Ofi{csa+p!u>zE<#C-V%d_a$7x^I<03r)$j65Edixd7%1|$8xa|#IPZ7)X)V}*o_&gl(Z>b+?JV?h`=wXUs2oFFSeMb31ooo*FZX^VGgm=U8go74G&TPrC4|IGB9bU5A=fa}(h96nNW|YpnwO%O0VT5;*V4)3F#u^uGA{lc`EIUnK4m3WAbZFR<ot(yJX0t(E)2BN7(to>_j8-1MRJ&gMm2@iu@CuQEE*tEHbvke#qry8Vg_}f7x7I}zrso1g69``y}UT7iQdIVw5X5(3>pw4@PJm=C8S1c+w|Rw_;tiz3Su5XY6MVdSNNFN-bGcOR$5q+WaQQ?89md<5h*&bBfA8cr)1dwzLnR-v>|5dOB2W5EpDgFp>k?83IV49**}LCDs*I)fg$3gLg!8D>7N;&(RUjQ_@MU!@{ENE)O0fG>Y^N|9}X<;8|wrYsCQoIa;U1xG07oQq@J8M&=}ORhJqgguL6P2bpuU{tw|1sW4mO?8?aYvtt|I!p_fTpyNOa-j`U!o31Dcx*S_3HoZuq2f_fThYrMJah{{bv4Irpe2<zXZD`p?oZ!V#zA#cmjc#V{|DD_^m^EjdC0|U_pe!St1Bb#P!@VP<WVY^_v(hAZ{Im;VdFU0xKj<JOk$o*YBOx66N5ea4y1MV|95sbzd_U0wT4@RSiaFn?Li(#MP4kIsHgIHq^y15cH?uNVb`#DiI;88@aB|7EBHp;14<%+H0&e%L$R>gr^4x8UuNCS^4C!aEF#8q<?dY@&5W7xpCD^2v5GZxUVFJP;T@brfEIHMG=uS@h-D3giXXZ&tXurUaZL??13JRbI*P41xfKTl9V>DB@*NsvW7^>R5NA72zZ1Ab}}m}`vjLjYRg=lI?4n}tti5GGA{pbw#aNQS|^gZ-;SE_sJQ^3B-xl?47EE@EMvu;xKahxLwD$^B3So`G^Kp>jKL5oGJ)jOq5WcIfpAF?aWX;>5M6GC@duN327IPBj!m-c}438LA&BX<_OJxlEdhaF=5_EMKab!d>*thPU?|EnJgai=jw>iS-T-&)}#wlXW6_H0(^3$2k-S1K#72nmP5Ob~n9rfw)ZO*#}&^Swa(ffROoT>5K{z?o4VyP?En&gaJvHyutwXP|dXwI0~PQ%mw|Km<;J;$!AiF7-k7jCdpzxv#gDfh0^CS^8WgUdxr&rSnmMwPtH<QVf2P%wQv(%y(#E$qnh%>^24}e6RJeaDHSreZv{3=w8Nc1wbr7oDodRbxYS^x1uur7UQ?!)b<(5OB3*3kvOh;yO38p#gp5~-(4HI8NnSnkh>k@)i$V<vsf~i~!KtR29jH30@k<p}_t^kAikcW-xj~fCzFROe#H<W~>!<S}-y=HL0u>CpKgnjf=+(d#0+4}qx}OO$v?zw!yPc26f>H9be9+#fzz`%Oxl0%FNs<hXt|COzFkXBsgWY>-sD&dTD?x$JxJ-z+Tir}LgbSKV9-&qasRo0Hb(D=Q|9#_~S&NC+7U3882Xf2EXF#9MJe!`IReWEtDI`j_-U=?iM4mLz82COh#Xw*|J!K@oPO4+t$0rNlGWp`&wDY$Z5Dnie8P2(E%AjQu2vy<S{KW~oBuXCF$^QAil1LPj-h41&MAgpBl0TiWEfSyT#^pf<*&j1Zy`~SPH~OiOFsr=j^pdAC8waVP62hc*e@dHagp+)^HT#CUgaTWm&rd1_R<g7<U4#lYMjpgOu^-iYq`JnP8tAD~_*b*=(xC@B?x9`#WmFRIqsd&v?b;O29c)Zn^|tDdBc4L<1Mb7RD8F+yY)@;Fyd}sW+hPG0G2lfZ{Z6>$c^O3V?$+#BI?F`%%IF2S^fF#$08lkjZ*^7`p_pTe-}aBKTqS!mG<dc#u*haXn+;z?bBq9=>#jLm>cB_CE~jFM0WtP*Re>UQ=?^M1dMlCAniFdpKB<yaddPmbPks{h*mYKkIb{GXC&+Q(w=H&gShX8gE1D5{)-vaq$#!*<YG`hHR9+1Sk9{VEj8y0xLmA-GZ&Ei%lKGsE?TQ62L#IMk7W12JV+D>Ia-5ST=EfL!`R>;tkUjYN)Xm_CU@kg|0a7(3i!~Q#!LSLnp(U>N;t!7*o%vpgKCY5@8c`J+tpUB)U=DX<cA+TEMJ@w4VA(8m0FG=kAGCgr9k}p0NU>+|RN9U~8}Ecc8vwVWodL{e`-?-@v+6yACcy3=L(hMu_OrucwaTj1$rYxhU8FQspHn#X5&o*Y<U8SU>*{J73W<{qMJ%PEJMEjN*L@C5NhYI<c!|HePodqckeM<A&?DVRqh{W8>3dFKH9u!YR{e~HFUN{}`H;uVqD?ZOA#`$AGYDtUA6Zrj69H4ixiwGSebdE_g+8f*Ry`U8hCw^s%C?R3z#<Ch$M~gf{eTB2ul_nlWU2}|oH(IT2`nDx7q0B@Z<J3GaH*4sG=0<V1o99cfqln?7?CfVK-v+UJ~AVOL-k6V<XU~COTX=!_VpH=K+4@;`R<;p&b*$HgAkc28R*RUa%T@bjHzcBTb6JiW-8EVQ<L0>PfecITAO=GNZ84vTV|SJ$Y_Oz=WV-{EYtDm^(*GY2O~rKGhF?DX0vACbo1tbS;xFa33e>4ZJ#(Z#;RSo$io}qI*$Qrb7F<Jo-r1OXv3hQD&H$7UqLbsX<wz5*GupGH$$fi6)@!+nhoUQu$8e@Zhkj`hK3p-6ngOiM<COQXhE<NdV!xPN(PNm_PUyob9w>Ji|NnUbIog~q+VmC<Ysl<Tg*$ELIrKtE``&^HVghv%Ua0-y9Bagi3aicldLzH1^dM!N+sW~d;_!;(^;p-I@{SODYX+|ksHa1^=iG65Qru^8!ZStv5*bi^n}(Luz)nRo;(pdK6xBr!iBTotgR_9Az8z2CsPRBglEx6Eu3o-bNkMnw5A1AB#^o<7s-I5%iEXeJgf0HVw~gQE3zb-*I&{)pL&H8d!78|2RNXID%1u7$KRgB4n<)lDyY2G8~2VjRsMA@YrhQAnoRkKW6?v3aeXDYmgU)FJ+lMb&-;8%EmNWp!A+@hOYDYgqjLd}O^BG=wd4VCXg?n=h<FkhWtLuXc!wkzyF#I938N;Dq<jQWGul;48o5z3KPHXr{My@xiN8!=UdUZM^ukvmsWU_>N^_NKcLe@gESN|U6S)fghs#w=euPA;ET8y463zxcQPTO0QYdTkF6QJW@{dCPrT;EMG-r5}8$T29f`XZFG)L`%>C6N_2=o(yv`W`sz(xCOU~k=ufvR-f;Sd!Jt^?0S#`>UdbQ5+VqQnC-P)VtAAIIK5b&Mfm9<O{Cjr|#j9WB7nK2Pm9i0^jZ2z{xfDWp&0kk!KNX-25OdTJ1gX|~UkwXP2g8LSpFL#N?tZ}FJ-rA-o#7rK<J(wGCu;dSYU8;l6)WRi=G<R#GjKvGQoo_U{K(b2Wz$a<mjpp@X6^ezga+H*+>L?u-3rm%rUn^RW8hKa_j5G2zai<?r)gcPz@p^zdVU~<xsR%M<M07;?F>QEHN(U!_cQ4I#k(+lcX^h7n?uzME0ndfeR%Ml~g`P>CtpmSK$a{NveHI$~jaIz3u$K|aBvRQx#K_PnfhioGj_H2N%1Ha$UbDAGgyt~FY{sf{1&NagE&fY+O!j0ub1zwFe=z2{%y~zNS#_GQ<!xa1u=2;NvPXTTO6$6xz>gX(xeC0fL!8k2O>L(=pwCv%~4~!0k^5Wr|YB<iR%8Q;%6j2G`9Wk#Yu9^SnqywoSWY==R$ZgM<1!w>`ch##gpNxbd<67#gL81d#)@OvcvTg&l@Ynxy|Fep!>NJgICLh91a}LN`xDt0Xw};&SxH<ibHm>UsQfPBz8amB&7Qm%;v`HxUH}b6mhf?1iPuoQvj0pLP3}5GRDXe?@ShN_no)pq$sE%dOSUyuBs7?iJM)ZfbuV@m<TODwT2BG&!>58b~l^)34i^I^E7A}`0C5g^Trd_pDkOC*ZFiEmVcX6|c)Kvy}McY&gRY75$*q-XCrSGa}@n#<d>mg~HGgMgmO@ky|r1LB+4ctmOHg(h85PyY-Zql~O9UPdLTLuWVRYsGZc~$+Xd^eK7nmGPwzOYa2^evK2+HM5TkTCUIM+~5tK<ZbIGO{=Rwk~u9+`E5f_7{k}$1A0~K`rc(f^764JldC&P_Om&TJ#ciXQSKs^oX5r>|<S_R(RHrKE)>}i`U<%jmsw#n!(jp#aZZ_g#&=k=IT5K5xNj-Ir+uutFiBk=wPjq&uGf`<AvPYp_3^^HfJBZzDf4C>Js`rtJ4g82#ZOO?Ghb#O)Ke`r{kI)<T!s@{(;dZk7@pZ*^=nx_jL{@Ia&IKD0cD#1cw6J5rs8Oz!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq8gHUm|v1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{LeY0!$<C)gh#R^Z=PHP?4_Cs`&!ND2f@xh^y=?58+x;gvJ@a9`Kd5{vD5g;7wzX5_{!$UkoSkzgq57vnhdVy}5VcoFRVasKCcxk_<PePs^v4ex+f4@aOS%OGV#-XuPv1@$sFp@gGW8y18Y?iyFimFg5l_*HbGwO6aZ0Ib*j4f-=^=b0Bo?E#aRdNI(Ws6^1F1x<&8BHLp$3<l5QRYVyEmA03owE&9T8B17kU9;Y96LgWNUGFhd>6L-m*%COAlHNzi8@PCnDM20;bonc5mz%T#FZ){f)$`yt;1TzcpT(xOL&7Z*(m@RP(U4zwp9Am{n1TIe}32{h8U3^OfTK@zdh$?LD;q&FU0O3vtHQgnY*J*osQSeQp^h#rbv-Kk6X}9{>p5=TBh``-=F*Ge!V&JmbN{o`jgB|6}Fcqld6bR4R6}zqEs!rDAzG*YB1K;ay{z9p8X#47fZvNW_|gEBq!Z}e_8(gJpRGUA|lu4lq6#ChM{~dO*dnf3omttLVkKJP0W6fAf=gdlMQmri6M#FQtCw_&B|Bq?IT7#o{ze7SQ5*zj9-Wa)q3;kw>mA)v8*MIJ`hL*;eE4l-12L0T`pun)!pHf7kF`O(FDVc3Ovs$Bg<qD$$r<nj_vO*XTA&kJ_q?oW?Vl%KhtA6NHpy($xc;fRveX<GE{{uEr%(@J(4=aADT)g33B?X^ZRQ<TdC<W`p)m<d{<*l`;pAg@1NvoyZEBNyG`Ndhei?)({f0bS!IkKTY!uWRUhhzp^)=GkP}2L={m)aEkRC85`9vqw<-Dwy2ugqszM&(aLTX~>ijs4<8|7&C$ZUtNYTr6C+SBM=yZxP+D9~<a@Ybve?*>JEKPnR0)zwPZDnyrzAHV2C1#spXPet&ekKqh&W^GA!8;omA3B|cmbfKhSsWtYca>n5hd5zZ%H&Cu_&s?TcEmEQB8Pa1Viqf<c9brF(Y|*XU-_fH6-AE9j=UB5h!u&feTtqiwEy=-={u$Gls<j>Pr_q^<I&kB<7M>ql&3T_bjDMeM#hHQXu55qJ%!P-=20daARZeI0tPUVNr|MN(4_4rHqS<~Bl?esOk^reqk_I05Hc_sS_C?{z#^;Ank+-Z0qPj-X2`%I>rK~Xw0@C6hq)Qt1_KKnm?Y<IG7RWo!O#K(I&3mBG%(rCtf1L2+zSu#meFu2XlP^%mBAum1X2|kZZks;FFch!O@;*~RS0n$;d~gyl*xvYAJoW95r#UW@k?QeHb^4D(PW9tl03_iNwl{q6j50eO|tBWr%xoA3@|^>XNDiE6pg}A8G=BjDHMU$w)Pi#ESmZD9F7PNO^Wkw-ZZUcEz34fXW7%5<8-#=?%q!8a?V$4TbFrUrg@sCJI(XBF1z}6*UK4idE+j3HI1`O!`Y^FTZcD&HQw;`G>khA<1BOA#hSwxYu)W|mb0wWS;k$xb()vG>u~lskJDb(xQzb<#h8wW$e!LZcQbF(+{J%$*4fi;ma(>Z&l%yN;m8{%`;QF>rpoli8TK0?B7RF)rykKqV%Txd1vmlU=)_p(UodRZm5?+N&yj%Y(^Pzzz(t0!KPmaDtwNdhvp!P2K7^$DK|*a4=w4f_xL}3lCzOzZ1r@l{4=8ZpEi4B+FqU1!zZ9G|iXB~cG{P$3pImiY@4wCPM3P1v<hIW9G}`*6g<{H0I*rpC*KOEl?&Synnt08bhY`DL=6big8QaWq*K?W?!9<9ZxCzuLg@+~yNp|-3Y?l3Jn*8bG)i3(NRMKUU76e&cG}(?6Jt6c)(ZkR5kJaHd*NwYeu*%u<sfb=DM2{cCv<=(p*<FPm1#WnUoP;#Z-}Mx?@4Bf|5A|z@)o!vpOESa>N0Mpld?`8MitV^8CG~V&f1*QdDgBp9<<+tGiK0Ut`=wc`-IdHt@=r>yYU=+hrxVc6uKD$x!*23q?fh0%YpyTNbs{sFn*EDc1!bNc=ACPppC2)_Nk6}3M$XVQS#wIm&<atT&~K(m*}eMe(~25d&ba*gJS+9Ck|`H|umZT+T492A^XBCEWp2iAu4I%<Ru8tbeFb&m^x(P5k2*~YXaT)`Z+Z#(ch=J+M<dLKN+P)j-<vV!B%^zFQ)46<^I%W1!lgG74~D0bvAIdiEoU$dJIeQm_8}u0Tt;I;Q_Qe5^ULfG!!mZQbHyY<nu-EPbhxP7g)2G3*<pvX#zj!-T~-01bB(>`s`Fu5JM8tsP$O*PH~gY%y*hYL-E75!;c<E|{)@-=$AiAL-=-?$U^{yR1VkltcBk6=DGAz}1nqy26kx=^$AY8*+cj{9HGIMqzt}|inIRR!x?H(=tK^JTGEAxKiffFWPR#Su2@;~67?qrNr*?dIx-6q+<_Bh~AyKts*}EI{UJc8zl9Dmce?;BQz?dxhRKGx>r}|jh=TkKwJ*%K97j-#4RqpA^kHRntpMJy@jB<P`FUo`CeO@6aI*xyGVjRb+R;ldYpN>N1yuYeFtDAS5qptB{6iUlLtD~bxet?zeom!?2+Rp#}?G8R@(%BsiZm@C}vHQ2}V7y9ioTpjrF8;||CnwvU;E9o^<wvq2{=|s*q7>iwR>X%sC3+EvauMajG8T!fDgs@9^4UCVDUl`;rELlO`B)+m4*i9Jze7B!As4E$F-|1rCCXQh3SpJxBn+dHU~eJ$6Ior2@**SWEGZmOyz?xj<{E->H>@v=EbFXM)E81QN+c4UTb4CGv$MK)m^x<9#_Mib)>%fqoH@ndgB2mL$ZnUj23=+W)@fSCyafvl?&UVj>52(PFyHbOe}^PXI2D()01LxHHoDDHHa2QV*7;^u$cJpS{5nKRFzj@lEY5u6Kq9DVS}kE*eC2FE#D*p0Pg^2uZYD#c(QTT}<eNK;vF1r)ISR+G+z2W8hKGm{v0Zc!tg=`&c<VUu#ciQRWr^7=4uNb~<7Vy#)v96F9&$h+69g!v;0B2#{zSx;%QIUELGjB!dzO5cPzh)$`7R{(teim0$)2ZG^|kmzZcF02e7QkCfnKsngq~tnzJ$`L{C_6dbM{FlS|WX!YC9w>_q?7L86FpC(7;8gO96z95DBUp4KV_fu|QPFt~c~{&==JV^UQi)SKY64nkHFU)RLEVhbS-Yu~bq~UhO?$E&W@lt%0>oC9XV3?9>(_h$lQ-=JMrweeuwcLwVV4l63Y$TwT8?vyPCN3=FK$!a7IOj~XlevarS7SLey%LG)VZ-S#D|X%vPQEKBS8c2gQ+Fumz=Vdu4Jm+Q;&2m9!VWnN|$b#XU*IjeHx6T4AVR=pWtEEOeypN~vm3KY~mpY33HK<|GYD<sn{PiS%Zw!YGOaf1ggtZc;rrLSa*VO(+LMBD3C+bm~0Jk{f4rKK%bG|N>et)O;UC9k=|C70!vTo(}zTQYVrp=IayC0t(gLmHLFdQm+5X?HDkFa|0eRC*OFC?HSBt1&Kmzy&RymM#vg4N8~8YN=FNJhoIs3j?s0dyAy{00nCWudf34ec#~s7g$9Sm2u9lv&~|TDJL#l>s9CL`PzGFyozKKw!|}RamiIcRYHRQo+Ke8rH)Qmay}hO=@W`hJIbr>&r_PlPs(KcfYnRe0NXh$hyp=!l;YbSPSPWO{B9d%mweljm#XsrOPT!mvFKO-ZOX*Y@BFL}xf$w+n6N2E_TxXKpV(M2{>8Vt{MS=XamBx4vHLCce9Ufquf_giag6LQm$hZPxz68#5g-G^gX1G3Bfz5trezs8=Vh4HqSKz%S$0vqOyj(vaURGf#0RG1#Ss-Ekf4R8fdUs=*s}G)<q}Xq`V4sSfDS8I5-f1<mMwT8f(;*JOaluT6!36_frb}CoQ@3$2MA~Lk-2^oA0HTvb3kA+R!U>{AYrTDs8-#)uy(e1LZ)yN`6<yZJ>QnMyRs}tI_lM_B4KEnH1@39Q%sy5N(pye$tcw6M5&ml;{AzlSS%$jC2VOgBo!m6`~Q+el+Qzj^jVIhaFL%M3D4okOUlntY?`(Fi3t;)N(oz?UcOZ^JnTQzA;tfyvK{q79OT5fgFdrLU8U2If_0&R1v1!yW`KibU0{`9U6D!%jPh~}6xNp6;LTRS2_#^UVdJg7f$6*t8dSZBr_i*zTSc$kRWUI%i>b+@I+RmKL~%d)=b{UhsrLk{x}s?ToVKXsRU5)&1OPw)0)sFBBtS?c5{ZOjxhm>=BxDQHNzi1Z$SeqBG=~&o$RHvE10paG1_%IvikF)Jj6AxAI0d+rpa;P5C6aGC*6JYL_*1LO(i_S6TvQ4($59Ud8dhoScD!%I=LKj|M$7%elP0%5rgFjo(8o<M@vJ}1YH4{?lclN8Wf=z`ZmkX!8kyAvu&$Bct>yw~6S$%-7Y%LkHnR4Bi7xQ~r;?RRar=UFMZ7{c&^rAKt`gw=4~8!{niC&__{id=Duid_(By=UGQryD2$6hKGCuL&{z(fR2^Jq|1{WLP{we3l_Gqpj95M1RMq~8AN;7~D&p`+cgICt6m1_%1Z)2Cak$`)W{R8Vw2{?A(U*W+zi3{~0-#%6^0%+NPPf*VdMP`;O=qo>q0&r88$!P**oZ2_1zISbIjzD-;EK68ZZwT5eQT^9iwBy>O-{gLz!nZz%?<1~7I}|{^-$B9c``LuI?Qci_Z!r<qfYCv5p*SCItkZF4d=-@f`;-w0E!0T3FIuF>pwwXbHvo$4N$Ucnr3?6(_0X?C3_vvWSX+#k_O&ZyDCXbeU82u8eShD*=&6za4sdJ33>YP!>bcuVHMj_Dh7>can*~$xbAr=)m*9QnpaazfP6zNsNvjhjPYYV);lB|~iDF>gqTWlfNn>C0LMh9(j8(Sk5GIv;;}9nFPm7|^+L_xGloh2TCnZ$8mZIE{DnR#+(usc0ozB51uHt7;wRCQD$+{(ns??idSSOaStoo<OW7r59T*KFj%zyo#<pKt?Ew%p^N=WzcCU7G5;o?n+N{k@Ten4V3SnI}t)x*Yt4zjaNPH<)RyG6ccTKia#|1^`z>DAIA7Z_kftN;MKzZ6s^;xb<d-mLCcX|2#eK!&ZKSeu4zXxuR^RafX%kp&T9<5ox_V}v;gBH{cSPs+e_7x45r+WJTmoSPLhGh}ll4IG>c$3&n$Q~Y3uuA>%|yQXX759FLNaBkF5xoTT*8v!^%VapNINkZlmcWFlYsz`_<3*Fo*Kp?kZTSh)VyN=Z}%7=I>T&KPZUWk!b7U|;lFxdwN!)WSeq6+rUX~)wTWFc~#Sl#}f7Qb5he(+J~DXT)$0|U9HAr!&GvXFeBWyDd#@uy*=Awo>Kofbdy^%kcjla-059@!HC(cy^h;e;Oiz*EbG+m!W4A7)siFoMN+10)k+Q-(?bWOjOP_)v(ImUO6<;MVjK)c&CS*&q+K4E^Rf17szY(RbXUO7Uc5T%_v|21}BK{XSSNG3M%8*o>|O7JLZF31_&5166+!pkSYJ1bqI+%=yIU(}J=khiZ_ep3=r;@p|V|RbbAQkL%xSC2<?gOomo!RogYw4=1{bI5ur!;C}A}Ku}a<R1UQ~r2}XfB4Vq+nq}2aqg2}Rv*cOY(&sDHm<-UTz!7l!$&Tq<WbY7M{fz89VV(FE`MRpTcvmV^N7`QekDsVDh7WJ}2;|(7bTwzr($%XGK|Ld;2YuVCxIx)+EQVKPvvU`DhFj1S410LDqZJtKUj}5c`%}1l%bmC#u?<Rp>TK5Sk;ShCbF-r*zV~)KSuL7m0t4jNz{=ls(J!q1WRx7O5vX+MWrD6XNmS4Bvhn6Z4(U8#-3y^VUMrVVrARkmL8VGYQ#sh9T&k99aSt_v4_gj2;U+zZRZDs)ZJ3U)o}Zf*-=T#uHH4G|N|a5J!UuLSIHf}xNez?Zc%6Vf`j=*Hjb<ff<>Ly=?*f8AG|b4o&w_|SLZLO#q8Y$vy#@4JbOfZRZQWq#;!bXgt~?b=u{MT)loKP6Ttg%kj4&McY|E0$7*l_V|80OcOkcS_Wt2aN*lSH&A)6-9rcEJ=Hw$@Ez~JMH#FC?xGVx}X4qtOwvO014vTy~PBr?QaTePbvu||+a<f-wo+-o5(i-a_&bgEc;ie{8kiqwH6`N=_2Qn0C+i-u&80h=+Gu;V4GBiRZ;Y9@$2wj=f%8I8mxtPhNJj4Rc*k(f+V5atBw3C|Q(g^5*=9v%k-m!j#2jr)P>St7&aVkhB{D+WjZS!QB!n_>l(osHcSBjz*WNPq_Go%jpFU{oI}aLa(E>K&-YArx}Ez?~0^I5_6ks5?27>6kJuIwQ0hZud+@x9Jm^SYqbmRX7G0P|NmTvrdly<YjguUOP6A+@$VJj_s^3=P8jK(OtHTN$SMQk4lkf3)i>C9o~Rv(+9lN-@N{0l#up~MPmu{5G`i|yhXqhyNY%gdRnb1YV2$ZCwwgIZ==EK%ec%cEaVFZtF@z`!VPGYpBGb3z7B6kvc}IIBwU7QIL=Z5up$HjwIx0K&^U_)3F%UnkTCe^NQP!e#p*8jEdE?jXXV^ts|}(q6(8m_JLjqqgDs0?G}-*0W9v2n^G8vdk>Y2#EmaxcI_%RPm{ckL_mY-RW*Wc(Z9&_Q9wQLsqTvJJPf{$#gw4)v{)nVqTHR-w;Y0zpZT~s#lqw?NoRG2&O!1rc69O6T3WS2n-I#QN9KQ3!UejE%wSIY>cU!_cyiyP@@>s&d#7MP<5zYi!r2r|dhwl*tG<-g}--&#7`D*dFZ!n*#JmqV@qqy-S$M-dfJk8r@O^(ye-d*gX*P$6jDR6Ep(_v+CIvIJ_Q37&n){^4tQ+}d`ubpkP>oFBPrPD}*tgN*Sgw^Q>2qQ*piYS_m!>AI&{Iza?Sg|_zvpq}ngYv(a7DLUO3h&Y&BYKY1a`qglGLngtF0O5S98_t?#E4}?Yq&x)>*OSqX=O^1D#*?9nr$35^wKxG<pE|;Yh8RpD*^bPRKO{nnhED9+*X|y;(!nWAB49E3WJMufF>^;Gk@O}XN9Qj@I9NOdTh@7F#l!2=7P47SJ(wyQ2}dYCCfJqd#%|Mdl-sCdIZ6TknLZd0eE61MJe`O^N^SjWW^pPF*+KjZ=-;{NWql{pX0y;N1x1jgFf_FCA$ifHHgUV(pQ2fYGAC0X+9vt0Swash)HnAETqxY5=j(ed6pnl1c%2I^~D|&a`N_{LE~aoK)xqrdLjzm#Dzvv{b{q9g=PX|b=GZ@GkTT~c?cp$gQK03Z|($<J`SkwF^E~7K83K-q<Y4kpl_yEgDSnp`q)A^qGchM86tJ5M*^jeYwxUDMIBY%74`F37B?Wx=HnD22{C%pU=Y`RttCbQDEReJ#BX#5CgmriV->^JYNQ_!znewJKFq#j&Kd9G59y|(ds6k&#61H;wsJ=bq#KQwU!Cc+0PGy8Qk1Z9C0RpgB67G{PBTIt;??GS*Up<}cz!(s+<X!Vq7K5P2>~wO6FN8L@H(;|z*D9c#u;I%hx8D&ggM3AUnlZVakmVjSfvjf?5$)HHI9jv3Cd7ASu!9x3;;ks+G4Xv1ee}$|CXa8f{mjbc^{NSRv9}TC|njojhSJ0USonv%`tj%iL|W?99p7*t?5*g*oijYp*}#F3=*-VK3zU(hrOLbz$4%vTWfS6U5UW@A9Q#W^&sqBG{)U^`i2xj=Yx(VGJ^)ahdvjSz*O~%QclhCs5(%Am^%Alnx^;=$jF%33nZn3PCyP_E9lvKflh@gz~t}9?%8*NB)iX98fon~&oRH7GOW0PfJ3g!b;*d+{i+$8JQ0F@IT7xg*t#M)(3FmicNCb(A5dc+oeXIjn<P924Z{+x4tVp=M>EYN^n2&dX=fT`A4p4p;G+>P?4o!kVQWj2x<FLG#O(*rqx0w}bP)_RQwxlmr3zGqyb#+87?Dgx<W+7af`<ztXPyI>5Ao-II$$L!2+m0hG;Z>%;3l79A>*I^$eqTqYjKS~joZe}p&3b%+W-z09FPW0y#!*=_gELwvA-CYcO5YUEZSy~^XFQfHU#pd(E7(3UybLZ?PJpb==_Ua@I)}2DE~>(R4Po8rt1ak1>i7Ck5dSln4Rq_y4(REF+8GSu9_-w-+=Bll!(73taC-LSg)BL(t1Rec<Iw%$So7}9JgfC&htP85VRTU#=|AB+Es|1p&8>x#w_{pgqUTYK$-~_?c$J^M$$vrNPc-gstt9L^ur1$dPd+#$HITt<OlIEOt7Gib9(vAP?wkT8n8cEV7Ef3bDT?BKdqnf2ddOYtl-DLQW-0o_kYCvjZD3{=G8tysSV9TJkbN1`U{0ypflo`AI59c`4nNyZU-(MI)xWwsuUos3RWyHTItHB_yr{<^a&`v-@R0u7zT_}Q&)kjb^00&;;q^O{|k*^N^5q9{sRFB3A+lMMNiuZGHO1NXD9ynHO`Y)MybSHZZ*_;0cujNDw0w_d3E<SND2w^0{K0~H2#G)3)T`Pe}4K`dJ5lDa4^FS-l%GxWbC7z(re&>YV6w46o)hfiS28c{c9|Fn7`ZXK(Vipwolbj5Ms+LO%pG}F%oN3!ZYF<wCj-)3HYabT7`b2+A<}6ZCwh|xQ)nlV|2zjB>Bc8NNEcgu)F|<TC)Ri3w~?>3F0{CxT73HeNFmEn)<^k6P`Bb><4J^ju)M+8FVkTN3mAmG~WVcRPF$(pj=r}<8QAkzwnEBS6=NI2)FzTrMcqg=$=vcxN>mPa8$pZ{9)eaODQC5JsQsTcZG3s4&Y$kFv$XP3Fwjx0F&mQAb?PCASIqL8g7J9>Le6kT0*kQj<0V(`@tTjC#l+qio(p1r9BTUuV%u`3>1L#F?wkdazF-Ld1(x^r?80g4Fzc~kVg4!!sOamAxyf0i9%q_+eR14OcAoA1wmfkmk9drU?9TjW7>Af9OR>Zck=RcP+SU?aU~aipRq|Ks1ZG{)k>!V{1qKW+juxpXW6pmy+K+lla`v0*6SV6XqRTr;?glNkirazeI0TA4YOfKutI~3q`!RvN@B-MlA5w3(Z{7tig`@muLbZqQa_yqol&>~*PhsEuOK40YHg2$N4f}RmVC|D%`2%EqYL?Ug7Q-6Os?;AY55rZ7vuA;!-`xj95>Vwd|4qCEjO!nu2GT%rt`Hf@mxC-Ut9vxAe>{|W63Fb%wcJrlJ~n36b`i6>BIK!K`d)|LQHT`$H01I$=s%tU(HG@2VNe0CE-aGX~`lCshx!VB*Dv9JHmoA@o{85Pj5K<YL&Z@znet=C@*f?q`=EBvHYHTBj(>`ow^F$5b0&m_;btU`jUW7&=<+M&2qm+(<ZCUEs4nli^y4CdS3{S(N=j>CnE~NsKmCkfIeYjhMJQGK;@GI3WVjE90$ob?*d(68PZx1Ry+;&h#101G@SZc&bk%qj3X@OFur$8;$uaS^3snRMbZI`l028lE1m#vBUa{ppd}i(Wp+ca|E9>r6TKrw9Z*|Wk{W0(i82V>7r=W4xmK~i<(ASMY2_HSq7F6Qz%FwrCUO!K)MdDzlPl&T5}zl^Qql%&I1i8Zif?;e(HY|Y*mZ>PKzbcB!k{&Dqe;zYA_l0(7F3xn-aLjnqE6Y>{O+Eb#bP+X9&!$G!=Wos<|coQw$C@MWOvj6-e{?Z+p~b`hIjXHrx$^54a-eOo5N!6)cjB8qkCIW=yM+nWBUC&bh*w}d<vx1*VrGQs^C(Y*^JxH;d?LEz*mCTd9Ry8&WdxoTJC?`yx&4x+z;PRieGXB_h(YZKFbLj#B;NW_8PZ}&5L-VhYcb(!e^Rtl4D+~cF*?Qt0p~qmp5D)4CE7jPGKU57^TQ@^Kl-FFYy!mB#_6xr3p4l;?o4a!K(&^mJjZ1z{c}vBZFIxuMH>^csg`BWZ`hau!l%oCeZi-`;`nkb6-NY(_*CHGi|EfEhKEmZ+mslPTQahq-)r<Tz;!=iB5~zU1N_J-cs=U4zFhf1=WOR9$Aa&w@rkgr$C*il_PjyfSSOe`e!)L_S85bnDy`#D+IMFrx};!M_<es$G|mqB#FYiO|+lzg8y8XLGs))m1C*I%mcR=1alfXZP#pp>qI~$W0kDi0Cg7HelxKgsSgvt)!MX!nW4*Ti22~jnS#KBBm_!NFxtqUbxN5Ij33P%IpJH4Tda~k9hg3_U#k3~%kUs;qptCjoHF_sN3rW@^&vhG9VVOxLo4&NI6+#1z6CwiC(vsDj`#XvsTu}h7ZQR!xt|-Y1yrq(FAdlQaE0j7+9|K`c;pA-EJI~f<%kJ=W1t9&mfFwpA@I+DR`0;eG%Dpuy|NIjbpim}2X&?TUe;?VDOq67jvN!>ib~2;?_|)mHrc#QPv!0+xeDzLiwQH9ZAB(BeHR|4R(ZgU(yyGd@!|yQ<;v!QwNiy4^0<32?0yv$bTowt-^kHHBc*X6bk8+AkM7;hRsX6Q^GJ#P<Vt0?N_8eX8<B>pJLy<3IEeS+xgKPeuH(VxN~qnXp3@dfZy!~k%Vw_F-{DLSG!}$N>$oVYQ%ZAIEm}2!Gma2|KV(Sk)=K`8-qK~A(P%Ieg&^!3;HSuLBUSexRlz7x!n$J)HbVaPDw(wQZU)&?&DvT5TNH`2oOZc3<_?HO&w>QaKRMQG1aE0wr_ekGG}91ivIKICMWLe5)T7`;T>c0qQM<-Psm52!GUDW&2h*6BJWUe1uTI^doGa%d=BKf%Bbq`T%jI)%y#_<96;M;oU`q02S2J(|9%?2611oAsyIe|Uayd8n6R%cWQ7xnlpqE=@yw+bOZH8?N1{Wn-?Y8U{LwtG6mANW0z+xsu2Vu!*ymHSH^?t#N?A;(|5`^++qFO1hX1SGWdtCEdA{oym$~Zt_-mg?j5xQV;plY&Rx^(Skv~Gw1H%R&`oIE+8L)~XG!w$q52~A;O1dN`tHOm;W4_^`!MVaped`dyb@C)OOw*z_|vj-8;5lg*<pmEZ}q0`rgge)l<jP)mfc}_2CU*waHAJ4EcpId1C1Y<fq02~%N)d}6I^G&IanfunaKZSv678k}+%s(uJNepXbFV~1Ub*WttLHTUEL+dKveo(Eq|7#*Nzqv1su6tT8v8F8DthjPMCrPTSd7Y?;m(x3w5}8Wqu0gxl*z~7e_ZS>;`c;J~FJ1#O5}Ho^plM&`W;r;7x+K}6Ow*C34Peke2qFRJttb0qH0vi+&`c{IYmyG?@A>H_*w1d>pYQywJJLHTvnS6(z5=t*uzD$kR_X`jCh`P#iwO^O$<3O{5FDF%wC;%zcoK*29Aa+|R*+5c%O?RuZz@nl_&HQ6fNg%ARh0NK&P73#!6eQ-5*S(OtdMfsym+ELiTJJU<fvNJoEti=9=vib_NWSTdIz)4jw|*W{cGpsLCl7G9Fx@)Qt8cn4M6q&aV8loIbL;S+@XwF`4B2{610Ozadaf>!ILkXN$Kb`Wb?KZqP4@8ec=i4JVVF=+La|jgbtv0z>470HU#A^c2|hlog!nAQK(hj-*I5niCH6P!ABUbS+Qpo`Uc^J$d!C8oh9%n|9{T@fS|c0K+LeF{y#@hHfHCH__Cjof0Puo>-nHvA(|>FSx@65T>|Fk?!^vFuNiH@MnA`eC#(jRIo^uEmj|+!X|M`JvJQwDKOlX+C;uOd6U@zzb-k@A;(Rc3_~c#rZm5UVS%)?yi5_V~FY@rFg#wO0ur_m=Bvz9)ERl3dTw{gm-<qNPy-rP3?I2da4KD9fy9VSDgzOBM4FnL%qjqr}T)DI>`p6zmlb92>f3|ok7JLjNh$?5?9i%l2c(fV?!LV`N(yVFPu+9GECc4s<4U0qSGN7J#LU){ZOMw#CC_y1Jw%fTdm=>v=ls|c=HszlkDP2cv?Fi4!w0uL;oI%b65(k_h&?Jo*xyick7|$L;GiTsug!&`#zz?nEwaHHpgblp|w94R#$UB^4u^~>4xq@ypNW!Wv3*@{|%YA8JoMkvwWuBzfc;%XG9bG2l&HM8{PT4|02jv@|%ub&{y_5#M@AUW=ne*r4#oHI~M7voc=dPK3=p#BlEX6aTC=m*J;78m2in;MX1syA#1s(o)KZ&=_^B{$%A(}iSVURWabruN=sM+9uw!?U{jXncX6(lYL+qSB5G|nMl`>Le5vWk_h(EC078wm_L8^Y+M<5QDnq(P64p^qM_BZ(5%F1i<vtl{I!INn8YA6~}n0md>Rp)_lAOQKUS%?|z|lbr$jx&2sASIs?yGw7)^f`kZ>XQ#y;*xtN8uE?6L4z}5g63W<1rgh9IoxU+-_GdmKYnbf^q>Xr~nSgMQsmADDu0Gt_v=|*nL|JSGEj8Lul#rNyEe**`GdHsr+PUw27T(S7V{eX%#8zb>@<BF~HLyKul)%WFtjmM;W6dmpa|dUT7QqoK#ho5flGvunCI!Sh7s#c%JVQ@(XRRb7V39(lHwDl0j-O|S0tq)jbWDj*wk}KX?+TX_w_YYtQ}O1nGmDzUXK|)yde$5Zz7yayBOnd+3o>jUzYw4Flh5--scgS``~wIMbeB8m|2)PF(;_OMuE14JnBgmmaVJL3{w$3&cm5t-;@Q#M5Z7B(<R7p7Ei69CJ?jkS(W*PT-G2Y{+CxbPpb1<{6>cSq)}*y!0Ov{BH(Z%00hEx=^MW+!gDo_%g@(PBcF6!>TUL!0w<Ytw;<V^!{mFZ)z$x#wv<=V1foTycl^8L^A>x$NxX^n2_?`ZESa|{qG>L;MPuGX~!E!8uzGU<fIjRvB^=ywc=9x%my;P*-9Zq8qD~vwuZ6qk+Xp_*@2xS^)v>O*V&d6?lbc|T!-@k&+ur=uGYJ&5+Z(ND;bCj%0pf7WAF~n#SpaaY2;VWYrf8Ma;>)Wx&!xXArlMn$=I6(8KfOe{;qSs)tX<Tp=?(m`$uk2nf93W}iQa{*M8*Wfk&)4HJ`|>x#W<+#*YCL4-l&=vkN5Umcq)UA4*F|A%C<bU3m=%xGaC)Cu2Bf77BPt6?X2l!C>5efIM>HXjZK!S{`_C1vfVGz)H|+U@ZeiFb09afHS~?!XW}mpFe5bt~9=YR>j+TtcVh02D8Nb4{w8lbFTKomMVsEL(U2+Qf9;fJ)m;>qToV^cClNso3i4?;Gk;w*>oSdNn=zB~w4xJaiP`MY>>e&7$Ii9Z1dIUq=vJUVE2UaYsPFhFU3NSh6t0S-*1!wC3uZ~Wiup*PIl7-BgGbcIeK0ZkA{je`$xpA-1c2wWguYG^VTE4!gEp^!@J*oiB1?uB)AP|6{ltz*{4lRR#t-{?w*aUsqwjuY=K!i3^s*8iCGw{f^=N}z7U9@YOR)z_P=gPI^LaT_@o>;j?h?Ep*cST}#p5~c-L@W#LQN2df!0vNuCtS;z*m1{W&_#ciN3Bn+S<5&598@Kk4aS^j8WpC%OaS_vz)ICxls!X?*YHSs6TRha^u%n)^m5R>QkD02)DGV+KLhsTL0Oq$=MgI%PSyb=O@lPBh+Vl>^_~EQ9qsHCTT-5$)NsB8hYeX_J0#XIT&UG}toa5|+B57=<7H!jOrh{hU+D=Ntl7yf?SH{Zesyf9N!9IX<!3#CqlM<GWh8h^Au{l$Ss`el>};pf)bFzYm82d&K$84R4<GxTF~0r|C{F@t+l?CEEc##eQRw;>yWc@P<R9LjK3#{pGjhF4b(@V)o&_$GrQGdArl>eCXvasluQ>&!H-AR=b&nb>0}64%{EXfJy>FzRH&Zj`_S{dBc^BC)q(J)6U5Q5pPa{Xf326rcxw=jIgB&lqsO8wg+yyEw-czB17<@z{$1dkGdwZKaxzC?Mga5YqIuOO1Bj6dCrOhE!MntME^tr^|RYCXueNPL3dhye=b8>V&btiB=fT^S?C1QDSq8y;|0s_NB^<BLpkGR=Tt7b|N0-nI$`8Es_m++_4cS$i6S~dFyi+jA;`;U!O(xV}C5-HBkFIO>_8{y|kHfhc3T|vVN?42F9pgzffYwW>ysOtN<Kc;PUwa)bsI4RGZWtXRU^C%2Z`4SV%<C!Mpj0H|B*bFIFs!_4)3Qtmh>(sYWmIb|qMomm3frhPtK)zwEWHI&oBswGpV!c|(d_CR7s~PRr38!ObhjxXvrp@Ut<Vv%tKKG+XjiXV@Y|>)0VBi1u^OpgjQ4EC;2FmAy0SZnU5UT;>>OZy>UafYiQcPcTg7gtQGms}}ei$BXb}~G0r!Q&!BBc5s1C$w>M2JISSvnWgu;d`bt)`bPDJ+K4(14@!s2J>HW!Hz>+D1nk&Lnb=oO$-w)<T4Xm^;bd;9PKx(34(`R>LLb$6nTw(>6$l2?7cv-<RE|gb`r+o!%jYOxWlpYMGd_z)=p48Flg1!ViZebqVdT1<b<F`3*BYYn(070<AS;Y=~aOsku1g7tWYgCI{W<9+~le+0D$@+?tw8$>~%XBPKC8QLKOwq`;^v#q|!0NVx@tp*~YG$sV?zU#IC>YI3ZKI*5l<>Q99PjAoF+J<tOM04p?aZ(vel;9!D|w0Fxx#XPM2^L(fEBj8B$GFm`Uzl*@s%}wF!H+;@n8AFsnI&JI<ng}k)6eNrm>cpn8a<{56jt7VYr4AgKKUgSs`Gw&~>93i=LdUhZ`{YULfhUxt$~RdWTdFuNA)T4siE(x(1P}Y4?@L2ay72LDaTGJcq6iuJu`FW6vEe><7tHX0Tm~kwYBPpV5ET4@fK?fH9j6EE(5=0+!InUK8aw(VNzZ%lBj^PTxFYrV={WF|_@P>H>*dLqWTc&^2=kxY=o{O4J}LOT(hJlx@^<=l{D<ttPaqtXX8_KDx;|3cNvLT};YqEJHGm{|WR8q~l{EyCv2!eFdl}GMoneTWfjk*tFHYhtO>L+#dK_X(cw^jGeZzOTs#e_UvBBZ@`|v<ckxLD%cZ2LqP*mR2cH8ujGw)yi^fH0tCtDsM2$fY|Mm5#OyQxo1hADpXK>q<ZJK81j#3O!BJe-9N<5qH%dZPsRcx(J{SG@jNf-<WoMFCTJP|tS-6M4+?_p?<-wI9<ikoI<OjJI3HFh&R`SS|=SG}!vgt7S}D*oBC|vi^Ln(;OYbpbIk9ZaZu9xgVJ<Q%jrx(Ue=qtJU;@<S$;uY?wNY8y;R46EA{ci4WL%&qNa-%n08|qf!|r5`zc%6yd%vizo)XQ<d_-gPqQembR<+k!};xhyw%8>D<~p-za-9N~b{qbiqKDb4ty_3-cZEo?=M#{^wLa5r;`K4~5_q76TAx0ly5Mq?r!|=Np()VN32q#~}cuaYH%EW#Z*O4XM_)(@5|Y$SLbIQ&H3+=bGT7xfud>T=!_KBnS9aY%;h}8(f6`UWm4`Msg`K$2(zjzvt7H(qaT*>&#YiYiV+%hw3X~oGAhPS_9Uj5YU$F4#pSjLLJiFJAb~_={&*r#I@E)&E5_4(}^9D9v2+IbuhboE@oQ-*=qUc!|kOlj~))VJ+-J!24I~#S8@i=qDLGh{cWS+wd<LIELgbIHOpej#Q=bDRT37HGhvg~vPZvLSW)(hxdP;(a}wZJ*M4sJ&Y>&>P3&RLM1V2j)Y(AEQoOnNs3;4`IsYR)M-g%Nahm;R3m~6FN~3yfHEn$>-1amUz$qeWU0&HTGX;~noCa!O<MtbS!iSxOjZ9Lip?4NJByF#2I<P#Bg!#{TC0^EshhwW_ieTQM708+}(^7a=4qD%7SMPsEh7hv*CbY2c7@>{?I;&-Y&}=PSQ=$4R!H5Xi!&15D=kvJxXg$EhwueA9RuVIGy-Ge9q)IVL{y0i#nj%EWKs))Iq{Xos`20XCckITPO3Rn?*Q5iPt=B1L^%Kq4Dsyqfgc2P8<5!-r7THK0jec|~W{s^XT^7ydcbfhDEmHIS3c8XNgr)23&QL)!(?f$3mMkTJE74^I&8guNH?d~#YOKCYL`Y?kvW`Q>AWvkYP;fKW^jh{4Va<zqAk5uLWIfdZoZo;#`rr}Nt6_trfnc<lr7G(25EQ_lMZPDZ#y}$&k0I({ec;Utv&qUCUSR~bM+%f*mf9F+pB?n`kfl&;fy|eVzq$f<qfIT4M=@4U`Kz7+@S`{h-250Ji!7xi<x$6qaFjBEN9OyxnoRza)i+t-7OwgsV4Qmia)s-ikm6GrD)9ab2#<_EBc>#Do&8PY6H`<_nqPi!gm?u>R=@cpzp8uwvC`s&d-(?I$ss4=`o=r6K0XA;^@V58UbKBY#vW8+YmimImI4;V?GU~lv9Ttssjrc|!~(f>3Ob#1l1JN3k9wsVk_KXfGue2M(fouYNi{V(BiKUdiMa-Vv(HEwBeT^0V79b)tf5XDb|8r##>JsBTT9=X9YC;R+ODJPyG%Is0lJ7$<64F8mCEhER#DFn`4e`tm_ZQ0K+yPrd;jL8YuJUQ^uNGSv?X`;9Ljw=&+X0)+mv;h^JhG(GgUVYSX|~14m^263jRN9Q{j1jIfXSR4%Q_U{?;-sU?n19aMrnYRnK+>QiHV3YgsF12s8!J<f*w%aJXv2-`#3(5GO#A30?evp=W~&BFlHRNCv!Xm-2wtDk##xivPINM_gxcO^jK&3Lwf<g{Bq`V|btcDL_C8HlgR?(9G$C223|0#eN6G3Gve8!}8n0pEJPWoi;LSPfQe857QBxS6t3&rWaw~>DhDc{p~pNu-@!fUV4F0$-kEkd$7$&UH=-?pgTed_#OcA#oq?=K^5n8SS4eJGCXw^`!o>O)pCq!GQ<9wU`MC<S3Xek%SA|@9fbB?^tl`tOPPg!keyjmovy4^9Q54rW6e4@-0?%`<)KR!4nz`VwrIYnJ41l4k7G#|+p?ujI%EKRa_D==-|&M)`;^?Qi4AhC`qwkj3r{R)8p{*e2;Om7pErOEeb0grTHvN@pzlx=qo8odb)Owwj%^dU%G&KPGph?ojvv%-8UU#&oLAOLTs}|A%j83Op&Ryv+8j5V&j1R{{s|al`{s+-g-S|j`|Q-4)`EDlgc^(<q@qLycWPIY@X<q^H}jRC-N*r%K<xr+FTb_8G*fupnw<pIBUsbUS||k$1lb$c46aXf=z<v0&y)Q6Zy6ZlYQkppCo!OfHy@0^V1_w8JwI3$8DrEsK!T^cT~YD~3vmPrO;j%zY%SwJVuk=NR0v?(HqNW|f;gsmxuVK=Me^5@Tl?}Oo^0Rrg82AttmK&2breKKGtn6xmUnf!GIK-3&Cn8De#&`V$oYr%$#35B*c+SW+_fzZq+?&zp&bgIhtzN8FYaTe7_Nsfmh#3QzYVT#@Ft+r;zylj=W(}>I5LSViEs;eTlwxV@)LsvhLrvd<6)u;?NAF3p6_^7av0b{N5ks8P73hFHq?&1>V<o+aqtZgia>*JDL{&WBH8$2zR*a)YXOm>d7W8No(8Ef{I;Ul!~WoWNkj7iS+M|&k!W`I1Kj5^)=QdUsBwz3D|&AGr3&7Jwk!Lt{MLJJNE{G@clx(AiMmx7b@x3tVA`3CqP*1PoLP0GUj$3)9lEsy^byomY|8+$XN#^+aJ^KUTn7>Src=#7+VT+qDc+EqNRm$pyBV_*=s$H}*!fQoYq`b9xFnl*7j`k_-{MoJC;$b91*39v@bQt>XcNB+B)DrJOAF2;N+I=O(luXdd76fhMBs$%$|G!0BFU9)E5jfJ0J6xy-NVeAG~BO+iTKK+A@8lErLluaq<Gw*1nt3NfumBG0MYVr=-z2&9%q4J3|;3oUJDm?N=N|^c`#2;h}@1%%0N+H;@tUfh~OJ98pYsX4czpp!UE=+d$@Zr+^YLc!^y7!=AxvGCIu5HR!rSo<nm1}jQ`i94YEC_LoRR_rfUENmf)nW^=>T(i%B0QB(VM+T!*9BMR0khV*2S)qYwEcN;@EtrWk()s<1umDj9y}6?Ev}P`~91e1i=y0ob^d>{o>GtjG>T9Bre8oB!ki0bU1aqc7XDsEA$$Bre90cDZ>^Ip>Cwts%eg3B9SsI#ziibL4blXw0a#gH<$`&C76q$pPlR-VQLt+nY8UN(BNk@%BL%a6qLL;lF;($7_+&C^rn3!!$T!U|G=F6)xIA@f*5@?NR+^DaPoJ*j`ga*@mlI62!N)5_jA9#0czga6Yi5xtue2g$=fjS6sii<>TOw%$cs=PMVcX(^HT0)oZ$TIYP8@^!*t)0RFu7$dePEKWVFN#!sKQ0x(7+{7wyy6?J=*1rEKRih>BQdzguUKd|($NVcb;Q)$OL<sRv+<jhFHyzM|@dJnU0IhV@6*Lqb@lo(%!JARM@=`b2Py?n|Oqc6Ozv&+DJBbrkLpJ_;I*YAfHo@GrbKH~Sjs>1hp-!F!W;n0tH0}mfRO;DLokAp)VkLZd~*#{vaiH_C_Vyik)jb=ZMt7OXv&I|U;QXA`X2B&Y*0lV^q$gtpugj3rT)lsP-QF!Y8Hp{2~gN)cS4QJ3D2izP_3=zIAX{m=BIq=b~3(CI=rm?(fD2+pa@QgD1)=*w%L(6X6ZNynN`Y*td2dSfb8JKhYFGvEt)^cJ1)@trx<8QUk2UuYcT8>9-grGFi;1=x0PRUzl`{=lEwafFP>^qxV65N-gv92A}i1@#&_Z}Q>e@om;@GQbO&#js{>a08}CQ$XxIdOcHdVEvblImmL9GP(uSr)LSj3>@)`0~UEd*vEXWizSPbCvz84dWgnJJ<JmQoL6uD5R9l^!NnA;+yt@;rn`QOE%NmlE6Vyp&k!3$EL?mjn(KK*4f4M9Mf(&tAVpj46j}~`hXe2&ZsmeIoG$WOcO&1DOA8(B*wlY)98(bY@a?#GD;9h+eI70t$#Ub2P5Xig^}z)f%TYtAB;V?&pQ{H`zeOSHores3v&CY2Kl}(3A@luzG>h{7T1uRZ>Yg!v=c2A+tDadh+C~YEj{O(=oMCK3AhU}h&W@`D1VCvMqIPjfwDk>D1}O0SVHlOpr#NWV`pv7p0RgCUSDsswY~^R5T`}OF>fei6-PnljG_w=>P@?-gowgkspGD0^dM%n_+13H*q}+C>Xo^><gM1!*|EV8nJ|`+k`w<5jLyoSBRelr5dt`{$0M~MUGR`WyYH$@wC%sbyPfbxFklQMb|$zs+ag-JLmfk^^=V{s-u1T$+4@nO%5iC-L#*z=&xFYb@Ucy=I!u<@@{)Ey*+zh}D|>2ZW+?AiMLK1VEnNOyePZxw^%6)UI1<V+hoau`G`VrEuk;|M;v?_VpD@c4bGLz{9wp)rn_ftSSo9^3GPI25OXPql2YKbhsjm!an=~jUVA!_n`D1g^LT22duj$ZbZFciSIRopYUSS=xjT~e#dmtYd^WvUGsyZ&~CmQ%%=M@3+*<NQZyCCkCqWvEVjTO?zZ|i9yRk4Zqqdo65e(BBwQY4oQVGzGTmKS%UG1Q(Ti96ZOHMn#DG?GJ3@<aq{SVBrs^bL}~NPbFy2eSO_4`dq(gxXke^X2RTQR*EV&0fE*@0R%-Nj<-k5xsX&sI6EHG9k$eJDCU{Co+c57Sk(h9^6}AwmQnJ0eQ)+1xhE&6qc*l{Ne=bj0+ko!8Mho=OxL?G3#IuxNgHSuT8YDB)d5+Ms2TCvb_T-Q*qk%bKL0CX6B*Mr<aSpd=zGcrC(~MVy9t$)-H^KisB1rA1$w=1#KBB(>%2aEEE4ULar=zTffc<XCtDio8LR7(G}h<<ZS6}Trle%)6IopOk{?Udit~90)N$(3;Oyh$vf7t(GXy2s6wj#rzh84)?oec)4yy9qGo`tKsd1p$r<%J_>m{*TJ7PPK&9*>nhw9|R2Y$Q{{rWDNB}&7EU3nXxx+zti=ZTb_J<ri{G8Dc7)7G_9}t_94)aER-%jcWM_Y;E8vc5h2}TmWf#O~riFX&9xz=)G;7bfSuYeR^QHhQ2cP{(jU+*Lad)c`*D1_Bp$p*$)e?;#n7A~x@9B!O0gwg5{JF`_L+9o}Z;5~mVM0F4X)~{4nE|X6V1Iy&!yybHvIC4qS%`Ky5|0H9JK)0qA0HW%&?Dn->OukZUUyn5K9vJ@_Tz3OXChL{h2Crc=p%^U((wNKYI9aHTUt$~8fsP^8AsEuo#Lg~6?9bZ=F{#}<Okwnftaabj5ebT}8jTMLiu(tA2t}{=0m2pZ+=B!yaP$V6@(@JgF+7uqnAjlszl~r{VtUoe>z@)qCu1ET`}kJmJaZ9Y9Suu!xSACpHNFoJ;x&V6q)qMj{|LKdnAx*xrRr!sb3>F(X=K7l49heE)4Yman%e1V;fZ~uW$T2rtMvsGt@070NE+8zbf6e&t}~97Vcma#Xf0LQWRWiH62(Q~G|fIV<IMV4`PQ3GIZ1MtrM`FbEcZ!uEvN%q!&iP=dIP=hv=~+jH2iR0lR(LagbI_=hkIk3?RCmso(EKTt|h4LO&3$eP70ZE5Tm?Qto0O-(<jbZfw@xf-0&!XiMzVCKTSg1m(%2au_QxD{-T&c<fu4cmf2Tq`$w!e)C8|qGdlFAVsW|U_Avw<bpE`YsQOzDi@<Lb(PxY!D|9deVB*gReJJo+{#BcgTW9H-+Bx<;9<<NWW&Mdf%P#Xh3%%8sv->2j+?*i`v@uI7rsrF}S&q9&xHQ$W9V-Eox@?(@m}MQ-=R-N8%O8L3nH$2~6%~UHy$!~8|G_9BI8JbvCN06sG-_dIXZl^tQW5MS3P+LsU=7Qf4R3@Jh`Z+UYD)D?Zl+A@CP+$l&Gm4OuZh+G<ZE*7^se)F)fRPNo#|F$BbRISkjuI3?Kb~J0fQ%Z5)X{B8rh-%XJX9jTYP^jO&bPDlS=R_E<o>DhmAwxrsWZSow5D5Lm>L|Ml~JKL(qY<@(LPE)cHn%ltuXu1`~+_+1QQ=60TlqVz`4_bs$~g6D9_Bl#{Y(TJBiGkjLGq;o%?(X{jG5&HdCjDvDi_Mf&PCh<M!6RW0s99MU~q6A}So0Z#e-AP~?fw+Z`*QM#h-Z-4;Zu2)c==Yv~8FR?qnIS!GD-ESQcV@?XLzWz~)PVL4oY=Yl3xr&&FGALXEf129LOW;X>2UrWBM{68w8+1+~IFo`N8AFj=cZaYVA;cv8*CJsknk6YP5nma`b;&SXWT9B}Z<_I0gj(%vNJL<bc4<G2zA5HHXy{QnMeqxVppf+okD1_6|JMOV0Wz+D&>%ZGS?|@xBtNMk66GQpVUH}Yk;kJx+0u2{h=OHqN_m;Cb5@X{mClRv#nWa2ec=GK_d`XJL7%e&?Yy=9dc6y!1z$k!HV{Xb2eE@lMWwM{lK7$G{o5r1B>ja80Mrt5@Ezo4S;i(Qcd9}s7G-jKlm8SzaJR$BB-r1uC`r;K?ioM|exzV1Nt0R02V+uu)M`%XSO=EIg(G*=_|M4~Gl^-+H|EPh{xx+rKe(^K%DIDI4vG+e=;r<uBGsl@iDrP4&(Q%1T$y%-=LcUI+J2xyED3E$j1`$uAx+{bBnyj8?bXEF0n~`-!2Di}qXcO#b}UK(-HwTaq`q~SX-DIqVJj2h6fMB(z+Uj*B;H|zh|97$vbgr0b7Knju04MP*U2QS<Dmb!`1Q+1Ugz=Kflhxl^?0vEZ<|qzRJKH&c#mGWs_V)yi@RRXK#Qpd9H$PxBW!Za!^P6(h{Z&h1Q(QS2OeA{tT6;PQ6-$wj$Ny);C$VHsL~25Cq?(q?l94H!8fgpV0a}me>JTF$^Apz4CP+UA<$Kpb=W;(tZR_+X|ZNp6xN8E$;+GTpzGu(x=ue(()0QL6s3Lg)1u9T2PRzVFH7!YCnHrw_Yqq*HJ=El`&f3!JYszS9yv}}R^a|7d6_-_xmQ4h3EDn4();AHXR|zXouj&zH0bz*#O|9lS!q!_-Otnh;J)(gRI1g%-&W{tlFL=<Sd)dhTz*%aw;x&h5e*7*gy6ehk1l#Sq<0m8_)&|=K3V!KJWDcJFQqKmhuNjEZvw`bNp=S}w&naz;s-%h@$aVf*7wC>!G78L!AL&q4uK?+3Ext%Mk?i28;f<H1WAYNnE`<igCiOD6{=N*few^UF~QQ#Ec^uoi8mz~$F)3r`G^6@7B+YGcqs%Rt;W;Fdt@WWT6a&3@6Lp#_M{H0Fyqv&2&n9+_R4dc-H;C-P>8EhsCL_;7S(`ypFIUw8dRt*&8(o}Qo)&Ks0mI!P_1H9_sAE)A{LjIVZGS+>=mC<A^F}tyP9#-vW|=MxQmVy+uw&Vu)HFeM$L-VZcUtk35lJu4RNGkY^jyj-JY1s_u!gXWaiS6d?=-xdS*bW6jD&;9jnaqJ!o%S!}t>PSh64hb|OCTu&X-K-Y7ML8Wyl>q9Eiyw9}PtdEA=L;mouA6Z`v&vPgBBITU`gGUV~Ze9_A?C0J*u{5026k1^d8*3=v#LOIk-G(hx!l<?QQDj~Q<<oeS{QuEeoDtRzw;<Sj*+=;A;KK+U&&1klfyJJSRQ<v0+>NvEH624<=E}$grN;cOuLeRVcu6;tGX2j@=$6I@t3}^vW0{`Tv>fal)u1wPW<J+Y(6@q`G0eTC?!4@<uU@SZYOCpYXgE2xmtv;I3zJz2vNi$yI*Te*6v_FzzwS)hs@HRFc4qRp#Nj=$Xk=8P)iyZ4t8xcbeF`s(4^x{CZs>b=di&5*9157$TlgmmALtHVQ0{s!Xq|Ydcm8}y+ICgVrV4_EZ8#XkU_M^N8wCTEGNf}5p7KE%77f^G&J7|7nA(9a=%UwFxED#972tc(ENOYW}g|M}GZ;A8lH5zzl^qVP}H^!Wy17>lHT;`f&Lf5hYm`Z?qB%}aO$XWAFwJemPeJyD~Ak-9?ice!7GX`x-nE$M`1Y7ae3T<QQPADN|Ffi;hcGCp|x|CghJbeW`??oIkJH*m4h>ozRQ6DS3#{yjrKh20BNTl*L&fxF?`E`J(q;*d7WNh{|Ax0=;(vl4EnTyP`Z*l{EaOo9$=ftK%1hSW`AS&{zX|*sUv*}kbrvj>yw|A;w;Vnkjzz}seG#g))3}(ekiK_AKpb7_x`9U*cCsYl&vvsMt`Ca}Bzviw!(s?1qK3j8C`L9QojoJ-H49FDVl3uvo@7Pwa;{#i)(=G?sDFac30_P$Y(Di;_s%QDDe&dTL0PuS9Z$t0NPyjn~;gXBFymB31JgWJWU6R_UHD<J+9sQ_G$k?94+}!nAXWa;i6JNiP2qA`AM+llCMBTJk8iw*Pa&{5J@a_lQB&#p2gLkoe!*&V@D={@hM>HaxGwGr|i_<Bu7c6c}DD;?2<`Uco&0#V%VgiO-&icO(Vn9(%X}?Fcu9;{cvhyBBH=3_+$PZzbDm&)k$PS&Dbbl2tmDAg2h!=+XyK?~_#yO21Y38jufUgxAb_GhSV)`Vw>ACry#h7FQ+t;!VcjNk9RD;^(?L6YArHz=;rVU|3<-@Aw7{;dCz_{8Sy!6|jy7=7D8f+jJb_!Q4bcj+5S~g5+;tgu0v)O0?diM>1!FAUXNM_Qma!$*meXSk@iEz;Nz5~$gY{!k?8z5pi-MK-<c!i&V)S4G>bc-T!nNcNIx{cOwDuO(BBJ*c;$wa@5GM-U101*NLpQj-KQIWrdLyO(&xmh46)m8Xm4AF*B_KsYz)njMzNXir@Y%^LAmp~!fZ)A@hgaNe6M3XWfMQf{c9_1&tFnG?(@=5a<?UKV7${n_Zkb0F=uhFq?2#&sj{$j+aR<1moOc-N^@907NkYtO-#3qmVKMvOyf|1?-S16wib1NX$9G4T^@g?s8${h|$*SN5A$h<lPD2iO&z)aX;ljf;uR6UJ9xmWNR%u;zyPQ4x!efZT^Kp7&v64;hBl5Y@u*fFqzIRK+^!P%J#h?a$?MBnsNjy2d-ePibWgfv66)K}%&Wx)BJQpXj?sfxp|Oj;6A$8x775s%B3J5Iz`E0oGUzB2Yn47ZDa)f%-m@j=cJt+AD};wvvBECACs`)`%Nza&)did)S3VDu*3xlkZr4hK>Wic4uk-US^{AS7P3ZAX``z3|`cmob+&$teTTM|!1Lp^}iO?C!f~t&CA9wS?wth(jEzEvwQ$c;!5}u6N@U+STi?wu1dTc!nq(QuF<Q`Ic3=Cgg)ZsgbxThS3Hm`xJLdg0fdB>{yR17-A6zsJs&OFr6Y-B^(U9CF&8a)HmeAGSBUJkF!?9#GS*3kLxWRYn$}P*rpFDJ<CoZX8aT({{w&-Vt7W)MOq-));SUvu9}M0Z7qbrhb_qhGb0EyBs*pAGyk4dL*lue`2_}Bls7r-W*?)ko1tJjZl<vhYMgT$DSUSc+fec50xth5fzJzPUPXK&Z%)AVOr}qsI($tV)5rM|tx?@97MgUTx-yF^0pvn{$>74#T|#`=a2N>JT<7M^?5^B43>4=eorWrihbZBx7`y_;Q(BivXM~`MBnnK(fp$ZcNqrUzB)gq1jR(11cL~62kbR5+N%45OvOXGT-ZVloo<%R$OT}9Dgd#}t`2I?NC0L`#j-0ajHR8x^ut&3bnPPt4n9uF~$2)B2y+Lc>EPFA4UP3r=Nn*PKM=*t11A6v5;O5)O1JjY_Xd3>B(guniTdH-xl@Ko^DfO<9X?9)OAYrbL;Gjrejos_Lbp4*yHQcr5%i`-$euOCYMtu=ZHssX<wOnz1anxr_G%uZaiChjIQCk;q3Kg^Bpaznu209Tv+CLY>9)+E$X#}=5nL<l+C3kb8LkqR3^pYOWjZO;Q*plBIrR_6W!?a@rH46FiK4nQ=TM+)$zJvB}u?#+{H4*odJb3m&h@!GQrtC|%P2b<GZ)wY0ke(ON%e*C|1+Mhur0ryL=iIq&AB0fB`Ea$%3bN~oH_|YCHmpFBtl?m_k1Hf&mD;b?dZ;78m$kIGa3&g(5lHo>eTr^SIq%LLAyaHEfcMyrv>_FVuQ{4DDG{XrVe#)IT!j9l6B-k&ES4E@DtO6Kd^NZ;Rk@V}GO2X+p+Nj-QkN~gOg0hIy>0`$!&7Cq%dvVbi>D8pwPAy=786Mjrq*F;6xA;%UZ>^EJH&(mRt*M&cPty({-px+NB#xWf%~%FvvRyk2P|)%gK(2+$`LmjfPwlT-_yg!cBFcL-}hqUz$1Ze0)ZCJK(?G^Chd_s5F+kel@M@a9Rpnc@Y0x!P9i?n`jW&|Oh%{jp2+pkk_n%4NOyzOH&mnkm<Qx&_|79~%hUQ9B|BQ2{h<ho!5ZD;EkVOq7~18w!X1=>kFL4HtgP_GW&-(Oh8e0KFwIK4E3hk$ubW?7Bgmkg3wadg#rg^AHuoYrc`0rdef-F#xYto2Xqu|Uc@aOj#t*sF#o64^W(s^A6v$wTEb|xn0xL6%*z+<|;}fU^v;0wsn&4omg_eT!jXbnJ6)XF>#WqXE2{0wZV*72%aH}Kp1N7_dC7vuQ9|UURxXLC*B@&o2<`^4!3S4BaP%b>vIR1BNzPY%b2%ukelAzKopb95{Q2^4M&ZSvC(DSNyMMLesj4@2q>xwR?p=)kfW9;N;)5cYz)!L$g<e$ftD5R(Vj~O1zt#;}1MWIg6WF4)W-PW107Cg^X6*~s46{QRty$q%>@FpTb9v!lx`BA=M0jXG&E+Y7GTmu%-u%e$AIW3S>9)>PE^hBBGf)32gN_)<*q64GVr1(ke=D4+@uR@4tfVD*nb#+X1#vN+p>z}e?uz;`ylLq!T6@~-QTSjn@&)!{C7-Wp1q~b~F9Ib%Z-eQ{d8I_x65E9`nj?Y-|@M20D`0e>3s+a)BiZ7JV)fzmpvaEm2{|KyimuQ_zTBpbO9{6muHD}1+lEz{3sXpsU7a^)J+nxy~6u~k~ld7&A9yoX`*IE=P;L(;r&t8ZRV2~YBCbD2;4&mhI*rb^Pp3Q6Q?8EFcM=5ahrKbnXb*dbFGtUO^jg`NJ3pBvm)Cc;91cntH$;vXfstVs9r3oxmwTg{{VIpwD`+YJAWZ`=+d=t-7GF0Bxd!S<u)RwF2N^_NXfjc$=_$s)v_O6^&yLtRsHdJJ|a)A0j!(e&Ha^G}l{P&7S#*#5^R;=gP2CmItE;Ee?6g2f!KjF37{Z=m@VpEIUS17>N0_@?Lj~ZNP(g%|)X9zYC+dw#TY|Cbc+T3l44e$r8q*s&^(&WmQ7jJ}WQYDUtF(^U|B#fQssK9I8_8xB;^#2|hXVv2k=y9J%{{C{^?!kroT+VtrRImnctkO3+f(ftVR4Zga4~(bo1b650@HC_j{nFJ#=<I<BiGI`D{dDlql}?8JN<3d5elaE^jb!v3@T28CI)1r%Yl^0-ts?5A@4VTkWzM|R^e*~PGnmV>gIQtw;8>t@Pw-uE+f9Fx8I9ey^@qQ#*v5r!*s0ZNu^KWxzmXFIJTr?M%`<mWAR0&00<nQbMJ18^$F<SQ;k?t35QhIqGA{Vq*Nn|!?@VTjFIP6q$R%BQdBRrwD5w~JY(uA!Fm9q@6DxquYJo`Q07?|yl9V%GIx|dkfd2CBR@xCc{*&ZBR15#M8EyJou^Wd};onMyF*B90Fe5aY<ok2Yu6rscF2=iJJ5+U8Hp?~d9?~)XuHYJDdVCOnZlrp>#TTH+g}>gi&~B1j2^SpfPG=JH;ho*$EW0<{q*lbN-bWzxdIU;@@k&&nPz`Yo!0YgmEqEPH?Cw7QH%KIR^WF8i`+_-8O6q>@V1<2mo|bFd{<Ht>e;d}v?Rf<V9ZVqxp#Kyaq7IToN-2{_l$3--%@@g}$?<aZ<0Z_d1Zo7K1eg$)8TXhO?GrQO;>2K<>2Z<&g0o@<Bw$Fu3)@eyW(Xxt;b>Y_2^UNNA%+l0T%vCuq~L@QKtO<{!2}Gb1Yp51KXBoiRt7GVY>y5hm+EryFg@=8Pm6l-DoWP&p_>)MMvqdLScbXCKU>}(77iUU@ceDzm~2>Fp1JM}kPb`5J1ig{^J9w`RdR!Oj^60Qx<p<Fp^#hu0fkv9vTPCH#xR-+M~9CAXxLjs$@BmDB1`-{xhY=wGq$wro?>lnwOTvnuG3oc|IfQ=LJU#F_}{zC;Tbn3<z)4knoG=NCdp?+A&wRgH!=1XT#y0>tkj5&4fY1dbA7<C&hF$1jBtrFh(N;#cHaE5GBAQ%kqNg(Dw8>RmUmeah`}0h5kXJSp7b!;&FTPN>f4{s`ZAT;NOdbSZs(ZkY`jMQ_E@Q1h)Jv?+KwnY;_vUXG;EB=^GF*YXo0@3ql3Xtqmab$Oe~dJL4;ABw*@7teDl_ARZmUNYqggY&;OE*r@k_H%;}upy7h|bYu(n(_f!Zc*p$55Z*DjIb7mVWu>{;*ezM1S<Eno$&0PZnILmU1u|Ib&c8(+AEGQs`7d~rz-+G?cQ>hi800A(tFcVM$1UyShtjo`vcYg1_{Aadg1-X>+<Ch0{1z~e@*w}!vGp^W-@#J!ojs*y?c)`-Z!nLq`#I>thLETF1Qd20uk^e3$C-a7Ft$J(nF@Bzj{q`1p`E%9!dS`NM4P7IC<9|_Z*Ns<t@qexQ>Ete0-hvBIaEXAq6wO#eQv6e5U<}T3(QUi;h`6^02(4~=v)E(B@#>X1a&k6lA+`4Ty>*89+2#kkI2xdMgt<L>KIzFY&F1#=!-2p`7>&Jx4(<^UA|MFKZQ#(bOE`ORF<!fs)^K(T^+rvitc2NAW(;T3OD{!7pR=o!Z>KkF7V9*Z@wNZKg9jlUaL~cQVMAj885>|&DwK<i4i6g}<P+&)TS$t1by3zAc7jo9trK!Sk8-Qc*aws_!3Y~*f#nalH^Wt2x97I*x96Th+e-}bfA54|;`oUZ%1j}3hBuu{Cr$fp;+(21O&{p;d5B;I`H4RH_{7gb;qQe22@=yn!1ddG#L0Dn1TQ1}Ypt8peLC4o{@1BCM7UPd9~mpbg1_LF2FscuWW2e)bvtbx5FY>F^6R>sn`oPJ^{D4tpQ0zATdOU9a$2#99YFyW#rG`@RM%YJHQxNWjbDDI&*`fJ!u>DbtsAx-5V_lYB<Y*vb+O5BS8erc1uvK`gdl<!RBf%BCB33Xssv|!?;cUiG0*T$shZHrntP7+Xpgj&wz_f(+Fqi@gXHQ8*FTpqzubj^0p0?qU3CeN$nRHgrRTJDZROSfo)Dr9vU;hyx3upz`j|U>b9Q;TcoNso_Tu&Xch~iV)|{O_9$`G9FZ3(K285vyJ6waZVS{pAtXX;?XLGT9<D836_U4Eo5ClOGG<`n%LqYSU_=pviTbJ<jXf8CK8gkB=F&akzoF;dI-8qcXP6xx$MV@E8Z)5cEBVC!}D4rpY2$b=Jq?BJbi;V#pJlIBZl9wZCh0e$LPW`{p*PX@N=w=}Kh+KSBA>~M`<VZo{T?&#Px%XzbkG+=AO_I_Rn{zJNo!xS^Q_GZ#pW-nFeK*{^=A1F`1cx+hJt4C5|HLluJo%;E#^I+F09izUjh-25Z`@Y;wmR*o^l=F+uqn|q-w{d$=XCxYuC>cRZDK1J<2#g_W@XahVkJ2d0X%?gpv(>&Hu1WsT(0-Oj<;^3ccp%o_zNH-Mv?1z@%?Nc%TI-4BI!Hra%HWH4xct#Kdg%7qt5q??Izz(qz%RmOC@*UU|BXO9313Xxtz0qeCF)-kv+e>^xt-$zdJLoS=T#l%{*Ji_h-HGyTn#MruOPt(iO{b-OLnM&O}dpx%?P^VL3N-)lRPF4P%UZadCYvb05VYrXm7}SV`Az+P|MCU-5Taomd+^`IYoq?VXgH+FHxk`gP-uUW>(2tG$>#LMJ~j6NIyQySj2!utXSv1ebMkE<vhpKA!k16^f;MOfzAKap_k(ZLQqY_o;L5dS+bxYHjti`^@v3_R8j*rKa_64*Ju{dWO;{N>`K#lk&Mbq4IKbm(UB!Bu_x~_w8u+c6yyxMB$-Nq1j3Ss@`_Nte^MJ=PsCuo2Yepy3D%L9Ho-+?Kbah#pEx#s;hT6XJEY*JF)hwOPkt!CF2B{ATF^DA}dzLMR)hO@QKx$n{br>N@uaZH8?hGSUfn0bD(&|qBTa@9u^A6q{`Q8-W6);owx3<d<gM?a$09(jk1MRx6g8n`*mS+1C7V*a61?cBUedew5*Eo%V_%}Gnm9IDLY#Phr@AFO7zeESi95lPt_*)(}G@E-xfdd>u@Z*!E`fYbFR)z%OuUS?oq=Dy~h({P0Bn!^WZYeD6BlK=7E-B*}u%7pzo4GhGevx9)e~3-tBn^4<0^D6HaIqJa=`}?Y>_rFhC5jXRKK&<uKPbh0Oy7h`|XR_NzQyz->`!O!D~b=)FC7j^ix3mYh}^DKc)mMl_`00czz1gGuX{tK<KzwPrA1edT|vb-vtn&G~6NF|_*QZo4B6gXJxQ{(X#Tx3eAVIs2KP6|z4PNvZW8<Aq(0<Z48A#Jxp}Ro-D9Ce22q2wag!k@@o-+~R1%GNRAPS?tdR>|mOX>{wKSD6nj6)prFbLoFtD29p{rVViFsv~A?xwwsvAj*c=FhR6)xN;JXT_PD~;a!70M)VNX>@=#{Oi#YktdU(M+Y$8SB#XaP|T|DcWOl}_s+a^(Diq;mf3UPw(g|1l2S1Ls#X6-0{nK3Y(uDgkyK81&;*isWB(&~&LBMvaucjahpe2UcsGa0XA^PA1B8xJO?=6myX$~{MP(XCNMYi9u<qtR%3=xsVXp1nJ%%VT0Y%FVB(pZ3<T6LZ+oSvUV%Qdw8{k+Ec_(}D_6n4PNwa>O&Go;pJzSBzJJwiiVvW|$!?Bx*w3JC|u57?@|z&(3#OymBEPW*IS*8FKt8Phu*_ZK3I!HBIBN(GPv&w^E2%rVz7BcALTw6~uOk5Gl^iubVlu8#cl$i{+M8$*oGn{puvXi9iC9kX3={>Xxf7M;y<^{jb_r?~Gi#mU`10H_F$#SYD0T0m=89T>t?D%PpDH3Rma;k|m0*&TB*iVsL?QfXh~z>sE64FEuQ*ApK^`VO<hQQ?g%P;~9%C$A~+uFh<0P)NUmZty&4BnLxR67Nj?cZ5bVmmSJ6Mb$bWoC6MoMOH6w!uj{L0RI;uZ)zZnVl}w||o29^Tr*kchei}U$3RU2`ka&S5nsB;9BEQtH?%QkQ^2^x_T&b;|?=^uFI7<~dg*+^w_(Gco6ml2ipXM#Z@s*iuP)NeHx~Fpa)fD}fr(9T^!x$wU`S#-Sj7|GwAse=`)(Z8HtD>Dt`q)2PUTi7khWWkPQj9{39!4QRG(=AYZV?XR^qsmK$MLcuQjWJ*+9fa9)tp<uyf!>Fg`z2!atU2NL9UJ~^pViQczlPv&%9K8E)ya%vol*`eqpFV<086TEbCTF)ND2r#3T~A96gut^D%^F<o#Mvy=tOPYX*@B19_pya|)3y)<WU%g|<9}yBtRL{Pio9k}H*p=-b#r_sA>Hm0TGS-))@u1l=N$)O$n(!=*SH%?~+ZL<lg;R8^;oCgnwX-NFJ?Y^xX33EO+4P<4VA2}x*YFh4;5IAIu8a>GDH7(So@PLh!m+!>E^CLl*9)9K`IlGk;4%1bP%3HRvhggmM1DyegSM)wp(N^MLv%FS^C7icQd)A>LqIDrE!NI>EP1&o-OYm3lSnr(>}(!|v1qOauoP$KVhfk4pOqrEjDA4d$v#}Nd<2@xwqh&|^hN1xB-Ch<7P!wvG19fBJKB}Vj1+@y?DDC8KCyU426M~>nCaE#Jyzi!MnBI(Su&lAf$e(i6<zgm0~pMR<A<B`0MN#hA`X=FkqS5)jR1bLruhx20sBLOufE?`0gI8Y)5BdE~A3Sba{7$zJh5RXROsnaEtT2{=)I2}i?z<tpcIf>*W?^t}G3b{SBHCqH}6j~Y29uXN4k(-IB87vuc(Uzpk7m~bCNP~ekNOWs|fV}zP^~2>=Pay{o$fGywY<GBINrfzn?hIxma(S_so`y@2lZ3E#2**U5P2!@BbD)`_+#t0>Y%fG+e#nyR3SpiZhI<?lanVY3dzU;rwYQ@iWO9}GU;&oHKpAjd(9}Xfo!eq(d~rwb+!Z0#!AL1HOsw$8Lp~ZupNF`Jb;d03%70=yx5a`%?f&p!w+Gd}*1mi?I~#3$?d`N4jhjepr1KG4H<#^=fY7XnVJT`Lw5x61lpwO7TAdZ!V49^t;F8TiZA90-#TR|FEj`jC&A6&%JAZ3e`^jNjt2&BN2U%v!Hp$scc5_tGJ++v{hFLy-@GwDil5CPpY1CX~%BAG+EYWh!rw-Hi&JuYXG#3&`CFRY2D`>O<_bIg}{1WSx6tGCR019>1tM$FywcLoc+nu?d>cwNLCvX4ny&eu{`)<3-;Z5^sxCSZdQf6A_VP-x|r!?~}BYL|H4!fS0{tBm*y!M(Pb23Bb9=($2G3juz-Pvu+#)l6aaJU>DHgIro-~qBhI&`q1gFfCFl+@_-Yjt|_#)O{J`YDub4h}Y$RmYtkrJKZKwX4aic}g81K||@Xl`gw<v2M3@H0C6|&GxBw+I?>I&0NaIUg?MLyPYJIXMewlI)IQiN~jXbHKfnNyYzXVtd70{CUm8CYZ*&t?_wH~`EH$z=PR}!%=3M}o#cFe_`_T4Pd>-k={GF{lyD6+yQJ7Dz4c3Zq<Bb6jjMN&p3ew-d$!Nnr6y8HF%#uGNq5t>s^GqLOR}maL9K2Q%#h@F+gJBE9Nt!poXCJ_b??u?4Niz;wsyi7hx38><+_e&K?T`<MVcL#1WI7S%;3MHQ?Br2W{2Opbxe}zle8;I;)HMj3}{>;8ka5Fn5fBQGW~sQGI8~9wi(amwmRt7*9npIT~81MLRlmr?m-m<5@BIj$^VJ&oKpM2*KRg+f=P`$guO{3i*~*>cd9@Ekq2AuA`094^6S<$_eNoQJ_#ku1eedpJq*jxaeJHvj7ap|TRRw!$9Ga^JC5Mp8;^#yNO=<?a@4?rqGBWf78N2Qi%Ww!HMlA?z(fx+%`joobS@Y9xjYf`^7%L^X`SY}J$Gz%sKhjxNv$1+b6H$CTLi^rXKIWWMFbH{pb<Dw%@SO$!sVi9qfi*01(4Xzg#H0#@(iRW#O4G6CSvyfrd3UpL}^$Zo~m0Ux6v<*88Y`qrAF>@mtfkBnqnrU9p&yz_maxd#uCkSwV?kMazsRgWp--X{CHn65q5&!>OL`)$o%kOmavlLJ|S{Lp-TnkR!q!lgLbFn<Aj3~8m$!{;J|iGDDvx?7>uHuL-I?1c3SVnse7m1w(P0R_e2H}4a=|*S5%&wh(cEP@!R8v+7xG!Vv7ASnK(0)AkXFEqlwyIiKpa!{33-euNqP&gyy12%s(_r-vU95<85nxGE!$^z;SQQspDYA<B1oe4}cqh;AH{OF?)-3qe5bq<r<t?OM|VDUAJjK@B=~&F4*7*qzz&`ANnnzordiOh$un&paCjK4hi6nzz7TBN5XOvC0v?}7vk*Hhr|g!9~Z_8Pbj6N*hWWe`xrYaREXlBP#=~>>N5dWe8BwyJtIg*3lQ9->6?xl7bivzNOF91fuV>vq+gaOewPb}Ge0gB7H4nJM;!P0q0xA3JfaVWQm?*vg7<iJ8<V>sFUm!+6P>;8XKjHAC3rxr%bGWj2g0~IS}DUNZ-e0WSJV0v*Pk1#+ogO(S1fRmHM}_8Jo!_J5nXg`o+0+><g&+ReU|ChpYnX85j|cwJ(;Ocn^0b2$a0jmsQVNg4u%pDJy3RMU|>8qhzAE5sk?#F?c1U;0rALo1kxvVwPq7WcpBPWk*Bu%yM)pQi?Tm9CX@~v_u`+U6Aao_Dn}{y+6zji{6u5hU5^f_6;LR_2n(!mff0Zpg%U8JQKbsGN$I8zM!E_)XBK*xNo~1X(V-}5GWpoW!%^<{hgwYr7HULMe!kHtDaJvU#CWpps6=-<vYP>c00NUh02mmNNF?%*Od`>B-48@V%MnNqq_hwv5{PIJqA(H}gp2|MGC%+@zyJU+QB{yhMzr`-o<B9JB_8vA>s|g=k|R3gruJmv??q3>Ch@33F0g+$I2=9_1i>L(^+y%2qo;5#mT`eTW`xax<Q)8Jy4~TOz5iCI>|I`<S+f=_@~tj{sGe@V5;$WEK!I5&)+k@I(dDDI*M^_6w-{`bB|kDel^o-7D{es(Z6m&b{w1{q0?!}}03qd+kllu`6F?R-T<acTAE5yG1%ppV2tr6%G`8J70uk_)!$nacY{N!`X_lMJ5^HUzh*-=Z^Q`!f;!N6x1cU!80q`{{M8-*>gL6-#!cy6PClC5bTAZ!w55Ij&CmUj!z8a^m&@t?2jzd+JRXCKVY#2w7rJ&0K(p_nv=ga8arM*<>qDbj8Fy|Gx1WMwA>$!-wj7D)U&8Gnq01uvI${{%P`1huc3ZH5E$>Nx$hxy!13S~?L;&BpWb~$-3=>R%`LnMT58*MqcrRifW<GcDTOTt)wm*@+8wNZux@6tc^bsOb@sI6xs5Z7kbS2zy^08;kSYK3a3H*;@3^EnJ}Ca+AjAoUkhXR~%Yro352*Uw6I^_|r?tW_snaqu^ZWdmhZ3-KB-oCBcwtXjr^0$o26_Sr9&@PWW~l$71!6t7J*UnaCpNAFACsBlNZ)4`J&Fw0)**_rp0g}1lEyi)6NB-)18=WJ7mk9?p7QStX+X<95HX=qdO%|)b=B2-Nll43s0GNzsw09qC9sMyZ_N~lUimYJw7c$6RlBgZ)YyN7Nzb71tfhjX~qM?*7PYgO~b&24$>irT+`KEje`OdcF6th|mk%ryQEZ|txFw>LPfeI98qEgiR$a~}tL7q0nLm;8V$<R?P_k<f!xdCS7;aJuU@?$)P23LKT-pbbo3D8d?8hnzRI$#@tl-UIy{CJgGOD{y!MIV<%wefk$JCS|%~o*RQ*f4&a|X96$4(!NYE_@HpsXay(26g#PCBi*8@DoaxW+H<5>t09@QFFF|8U+V!=pVNuVY5~g0<gR}U%#~hcPU8dZ*h<p`p@(*n$)P5e(_?||FbFHMkHn~0{AlhPnOrvNtu(W7sfWG<clMVb!Tx$Zpf3A&QR=nk_2+}gG9ys=0|xK6JyAr-0?uTpC-j&mu{eeKEwmM6E|21Y<}>r6P1-}su$o&YP5Kxi2@DG^8KKICH3oqI8W1r2%xpqdNJni|fln6N=O7}DJhA`suQ2n@YYhLpTD+GeAJo-3GFgOcDbxV>(h0hV+NC9JxU-@j5ojvwd@+msE?t*lxoLEv=w=}#gF_*QzJQQNyWBl1iyde2k(r|%O>1XKe`f7sM(1^QDs)u#7rofa-z5>M>@yN$`8*kbb5<vZya@1IGE4t<^E!|egX3Y~XbDkJl029@f6?mWR7N#YUS*us14A4(GdORcI9ZN?6GG}k=+4la!>O&y@zTT8bef-iVK}#0slsJZb@*eAt3g0?=ej>dF#>!575?vO-qpaQ2a63+DF6X<eOLs?3PU3Q94x^JX&DuDwvjZb6KRb@p6zd1YmiuS#~u$Pq&|88J&sa)N7}0h6DS7mB)d<OCHrmHgto}7T1+DFs;c+@0I@1SkWF<e+ZzVivnpg<nZx)!dh{Q0x><meX3VohQRwa+L?d}yK|eNUm3FX@sJ)L!QfJBCsfM;!6>{SqQ-0pQzuLiLl3`7|2INyrA#+}X9wn8+P99=XHXp(Eq!NgjG*40H-<PD2F6wcYA~~xrU@#ivm}XVfo%I!OWJMgc14TlIV1gQ<Z-?Rp*g|-|FXXfC?#wt4C8h(6?sc4K4L0xv=twgcrFBS?GD8Gt75WvJrlZRB3w25mYU%R=$7v;!C6JO0Bcwj?qxmJY*;5uy+!jd@|C0PRwDeqWi;nU{W&-4s5|Frr#~sOMWG830M5oXY{`P*W;EC7e7sAjT`nO=Z8O`2}RcAMN3@=lIVn#9QiI>sk#)>#HpmkI-_?3}-APto?Y4pvF2@tWx`ZU2*6R7bV+<LvZoj91GqYP|-30=M7gJs<?N5`RTs#*iZ7P6LYd43~3Td=j8zZg;8EwD!#iKr<kNM9EjD<6Qd=Q#3{TRSKggeRD)$_g7Ajq@k;@nr@(tHLUDO<M*HQbR{Hv+qL^1ppg#8bry2Pl?tBN05i(P9dPzP9HY%oq@SB5^d(p`-zbLTY;W3?{)PP>PwA*iDb8TyoE~_1cO3#p;eWvOX4WysDnEq>}m~J{hyEk#Fs_2#RUC`%Y@DBS6VHSTI=!2m%wFMBvv>(bC^bZ4TbncuHB+7PvuMz{Vk2$obBH5TP1*?ZXrlYyW51$<v8C9uJ=ZAD~eB98;P6(GW7+@O@+@R0{$Khme~Sv?ArED5dpd;aCl`L;|4+CrZ*0AI<H2r;uHOpTM3T@#c3#m^gB3P-%VQtc)Q|>Tk8*HKoO$I4e$qUA-YvN>pRYQUr-_8^8`NUk<C$NHe&I+qEmSSw$z6x-1ZQ+q3dLMWR8CGJ*mRmPRz^Him>wOuqr>UG4bgGzZt~2INgoYJpxhOs&5N_wh}033ev$yWAf>|U8&vG55l|=AUoT}wA}manaaHh>qVqR?6#=06MEsaU=`p~d%Bj(5L93+qEGP!&j4u<=L^X+OcKZNu$ZCahDZppctR!o9~vw5NdBhOaA=Sa%OYeJlHfC)OF&Iq4j92GPwwYwU&h2uB#HF<Idq4XDNB{KNI9>n9|0-{hI32TpndS1o9c-Jjgl&&l0FzXB}qz4F>WJBg1VQI#K#&q$DtCEWUO4I;EMuyMseX$jQ95QJyP&g4)1nqd`e^M^{z>@rb|f2LBPTA!xpMrWS$kNaJZ56d2(U$zd}kLye8571x%<b_N1QAyvui$(twwOVK41`##uu6Dr8PDPW>2WM8Lv$!jN_Y&6f!Q)gT^SL~9`RFB?Q<y{s$LaDPZceg@>w2rZbgMY^odh7T*4jimkyUz`Meg#5%GXOBu7DlPA#<~7~0TRh5E$hj<UIFfDxQ4T?lWJDX3LfDa_3@3B9P5tKk!Mz?{Kx=H|hGNLICZ^~+WtuVHI0?qBJ@D)+_-_|CqBS7$IP>j6Or1j;dCvjo^>aO&Yb8&<51b{*yM7oknJBlq*P(e$2$_Wcd&#RHv}XoE&6Youcnh@2rx1-*i(7!UJi1{l(53&1tsNmy8j%kzE|vDBB==EZu{lztI6qJYRfvdv^$-Cl0A!dc8}HAN;s^Uo>PaC9<JX|2i~zHI-M1Sg6fAx=;#dD)i-}o*v)!w%^fz@$boO98a=*cRvnkFH{WK;jxK}+tINU{U+>HT<+QAr0bKHa#aGqgJ;RIQbgCG&})gl@T&i5X2%Z(Pm^o&Ays$W2)q^GP{`W_jnZ*P48)GlNh#5swzo#%C|CZ?}FfSi)Mv<Z$}W#)$tN`q<nY=U`orpZ{w>I+kN^t(WtXbN#*KV7A;<CYiGm0sPR&Y!x8EiD%q6%73h?$2dJU_pdTg2eoTn0r+a)4|GSD+*II!)flb8fF>|1JSloCD`YTjbi3WLu{-h>sM@uL<fz7IE-omGXR>_(jxu8VP3DbksBy4=HD<Kt>f8+ykLiH{c+AdT6ld`l$Ybyw6CGVqiz@o+LM1ot~2#c=%?ysWK}O`_h(LYv_zC>T>gN?0jy0De-FEOi?>inEo=6O{n{Pj9&FX(Q{g=>v>!!TO1EG?_1{y;w3j}AdW}MkFYr9glZ{XM*Vxoh7NdjFF01$FJS@ssOdeR1*PO$(;{DFk{!!3DT4?0|c%Enkq8c%a#3>O+>;_JXi+-S(4U1>oJU@Ta{&0}wT~zVYcdrFukkX12FhM2$VQ^3TdU#A{xySD>$^bx_?=R;96+yi_i2Ec=s~eCf&Adjq197$S6xNXrafH>%4A@A(oPyYChYsAJ4m@1W5GiSM6Ooz;B8Y7ik7olNF6?$`dXbhy%ZY4mFjP1aGs_Rjh{n_bekjzAb6YV09p=p6D_^8p5wX00^#QcM{{t<D)ReZ%*<Zm1(EN{4c;mq|O@Co@MQW7+t)%SDbV5b=U?q;w9=Q+-(gqgag(;!`m7olt%t2)cvZGsur?%<BXZD~5XTcdl(<0g<CTarmbAw<M>7-mwa+A9X$CqxO&sTz`N7xlZrsm8<)mMSOTU9o6*X@#NCH<^lc?$6xi<8$Ul<U>{(O@QyQtw8YwJ?EHYmCmf#e_)*%)7s^xKBLCdq;0z#nSumr>eg0ktx3?cs;YY8=HwkghH9+d{2r#FF#2`1~3w?v6g^|MU_B~xshvsvHD*w)u<$oGOpc!B}8k&!3)^$dck3eeLi`wT|7eDYTofq5+$04qbeDAHkXE7UEundXfNW(w8HYLdlfZ_F2!EJ=A=k~wS&gx<qCRUXi#I4knJ32nhz99+Qd`}F>a#f3j2(GBcK?KK()+1$~tUKhz($iOzaMq!%Tc;%V>+!VTn|e>c$R)VNCeyk1<G}i@8VpBHBC*jyDN{9~h`)vwSB=WQ?w1xz>^1=6OYO`Yt5IjvR3MHsDQ<O;Cmm?XIEOey6|>E`+--JTA~tb2aVLR4`Se=llB=f%NY%`W4Eis+Eun=~DaTC{`qH(rKhS^k99o-7-Z3#YW4l$JL>}=cbErtu=D~iSeN@w#Eyg5(HBrxwJ9_&dEUF=XRQGLDWBpVNM1vP@iDr`+fET+&IiGgb+MUS^3wHwgYizlaRjJY?DY!^QP)3W&lFzGoj2e&P$e!kiXc*%6;mk{B-$(G#c*A0ngH)$$e{Aqk0kDYtAmh6v*B6v-pqk3ukSr2H%vNt;jx?8~u0VK#1Ws5&MO6W*%6$<n3wqGid}9Q29(qVuQOK5kqA5u$e}5)(R{ZCVI<=<0K*cA_Nu%k`&lBuqnoiIwla)Ds?)KlytSmgnNC32A#BQ135=Va+4t3O|lsc_9aVxC+S27pBHiHwe0f5<_Y?$#hEc|%BLUwS&T}WhfeIr4ewnjj9pLM8)f_f`g@8SuOBy2_tk{xS)P>*mVB&}6(-MYF7R@p+J?Ng01y;wVLExy!Oc7lK-=GG9M}d;fW#FJm}1sOpmHB<hktpa`?|>N8J33wF6Np|mY_|pE$)G8?rFCw9t2>@7VJKNS^XC!1ZI6T^Ie$ij-z$=xb#upz)o1^AZD4qmpc!wBu~U%%YC@hMT#%tnS@nb3{|55AhBOe`|(P6{T;aJ@$#wjt^J(F=BBf_T@*HWA$QmW@M1s!3E{=P|2<p+qGUKBfYf>L2bzw+OBI>oZ{E_{+rNU1dsq?Q>n?HztR}wUV2H->bC~4vs$+2m^XtU1v4za2$Xjg6jNJ4z(kIJc@4rp0W@7gfoP4VrDrrc2C<mYOOHfWJJz3_nE>@Dq=uqX1;uv@SFDkQjiT?Yv0OfzGX<)u~r&5s;0roAb{R*uVVP9B)zcXI|$yV&tTQm;lIx}D$rM!zYyp)p>DG<_-rv3rMDwEcT2rfF&Na{g?7lu&|?|34&4;0yKKMGb&(mJXU9Nk-@G?Vx8H<LhG;AD(T(A^;xPHuBV0)jS@R2?v+LuuA<wZ8bIYrvlSBH7GlduOT3myqm_H4#Th{UdXpb}W)U=gbt@2hs)N%aEP$zNigZuSyiJaa_bYQ}8N<1!WG{Y%Y(=+kIS8X6ypuh+gh;5mDH!?9EsQ1P;-*BMhz!fav<%9Ue$*;f!@N=xN6fL+0%_C`wf-_VkDms)uDn*I!%#)fHF+8O8(Pl6G8E6+??9ggL5iyO;=9uF%yGt%hSa1XDz#f~wpAca|`_^N3Fv0y)JC6#l`gnH&vFK6l^+M3LyV-<+Ai$nWqtovuLmZ_uZgN~KAX4XMEJ^NQT-sF?VTEm_n;Ml>ZS#i;oG@clVaMZ2*1g#D7uYwiFiu`cC0;*xqM%+sjoXt<(rA2M4HsOCr#CMM+X`Ex%;yif7$2-7uBcw5mmz8}hbMjTEm+09vVM5CSlI60^o@>Fwue{v!FsX(*x_-*dY9rxN&ntS(|!%#>O9lGNl=2%#t&=BZyeW|$hx{AtbFj%QRl=RjzqxK#@gnkaIaor}oVbLC>c)E(?k%2k`K3a9~_27|Vj}y@SiHc?H_?YgR8VSn1O+*f=f5IJBy8*IctYL>w4C7)v7oW3*Rj~eWCT~;sfuunQ-&|RtTkXp|TE5_a+cN+%nu^FEW@X{(MX`a-v3jA}B+T!)>gsfcK?|M>z$pd*4}#5PjZhJt!Z|Virno;j0VDt2g!*36$qC1k^a5F$RwIx&G6JqRSvv0no2yC&>RwBOTrzs&;A>^p6-7D{E6O2%qp_B{asUUmxBDZdpQ9iO#c6cFL1ZSZB$w)I{m?NnA3j)BaG24YaJ+4`#JqG5P514^Uz~A(^|DxlFVBN<6gQ5B8}C1>V3*S&glsC?NGZxea2yy{P?bK`$N|8Ca6z<_C2NSl1rbDE+(-|d-_K_KfZl<SBcyZj*51bQVO7)4eP|c8)iq>QH(w|?gjg9jaLugJ&64gr=4b4pSh->6Uea}mtJ>>B7$pQ_2MTzzW@sa*xdyCg9&8s-;tzOLM4qh%%snZlTd5OEj4!jCy7*~ewKSlL!zl&oR2gNo)_DeJcPZYGrE5~M@o&B(5upzW&_f2M@W(EDKo4>|p(}H>Y&ABAKQ`$=N5*}izo#3(2sswT#^AzFifupXUi}roN4w2ud{qYJIc&u)QWs(yhg7c0(txQ@FcFH8guh4~m5Xn{bk&5?8sPKsA$41l(nuVB6mc^L$BrblLU2s*9L}~-WuDIm<_acX;P^=(dng|dz(yQ7<nuWbgO0An&vjihrp?^VbY8@N>o_OPZN9r-hTYsqv^pIu*8f<Z%xP+s2z9_z5WCAQNTc^Z-=Ismdv+tmIuv3lp9<;X^bLAJbCd)~p5AK`^*kM$580;NFe+O~dm~tuPQj#Zj!5&fk&cGjD4c2iYvK6moc5hd-rV!F>l&d0!qcQrG~ewX^LvS(+PZg?pZVt9tF^&(*A=@-U00TkHeEILfJzBE^4O>j?uMcUD<Lx*Zjou-Rvyg<<S(12vy(ksCQ*o5mdz~#MB{az84OOyFF!$FZ)~(3#Yrqz1v<yZ>>bL)?J7NkUTPlZ;8dMxJ-x3TgftT!b@{DNp_HUUhc}2HR)UaA`;`$78fTHe5OgI0j8>@}AI&EdhR$vUWyWP@G0Vptf+J23vH|6T-5CwUBL8%h=TUZa*pU_buMyhTYTGt-oSMCo$t>6Bky<!(V078wKy)&0Kc2gwLyZnPZ$kBbv0Nk?_Tu?2wh-K0qj~`NH{mu5R73vpLAMloW8tC=8psw&Es?$DUd%O|#3Gi)BDurCYSrZ}bkzhT=dIr1Ci~E~E@wxJxEHmd+VfUa$S@BS$kb#_6nxrx;L>#zZvo-LQ+EN)l|6*2Mmu@{VuIpHq4VpC@Fdrv+*MTRIfpdW5&-kskUZ^<Q|S!SNP7xpS{K?1zeBj$0IV~Ao`Mk@xt1?}$FLosk)kKee3{K0{??4>>ch09dl`xuijJl*g4A6Ti~Si3k@pyuOMpR2whZiTz_O6EVRN&0*o;dIb{2Uh>_o3+_3TPkx@l=SB;5T>dmi<wnCWO>XIBO%3-=XFimrSPU;reocu%3ET;lqTG7z;b6@szs4-P0J=n@)Ni{z+*NcGq(R&<-hSD0g!vk6!sIj#V_Lo>9`xjedeIOthrFUE*G(o;E=MCSlwMKD#gh4CRke*Mf?D}VM?C>h(^6&IP?OdN}&A3DD#dtuaqUR{e*ORHB|(p$E*{d4k}NxJE?T}qM!DabS5&7O3nh)Ll}f?MQS^Lt$%>2g_^jh53ov17otM6U3g3*ooqyQ&M|rIb%dm?ZBi0Yqd`m%bJbxqU+bg20-oe#598S$SB4-f8F)C+x_Zg5+#XK+&VNh8@gFRt2D!qq?PdC|N0I<6XU>OeHn`fjpAT4hRJ8YV!v8FlqD`9xi%Du|^OEBuv4;xFy@WiO4LH$$Uq|?Z5>TZ6^98p!QJ3ebxrKcdebze`>nEy#@XbSFVaD!O<TqeeLjHs8QjX8j6e6?r3YFoE;jKvt~qsm<g2vp#v@&)UDM*vk5<!D^HNss-hF0S8XwY(R?j`E`{t3hDzdP`H_=l?37je|I+RT$HqS7a+@Dwm+{Zgm8nj%2=c9mA|5_lU0%~yko7rWXx730l<t4Ga60sz53oW2l#a=yS}aX$-}HnYlDK5xegu|yK6M`7iiJ~)KoD*GC5AiKTIO=7h*P_krTZj5d20Q1c|3!5emOgvYWXe(eGe^x442V8DrhK{T~>B4C_ywb)wQ+Wtzp8czKfQUsbhn;Wz4_Dm6beQ_#ifcI|@AL<5_srn2?Kn%acH{X!}`mIz@#H7=>l$HtKhxG@owEPr^xVI|{@|`eiRBG!4-R=L-vuHlnoKUJei|`3y%X7N5)|iiV($zI}f@3nlub-yZ56MBgB3E@O5o-r831kf+1~WLx8qa;TSy{a5=IJ^d`fT_FjU>hjOs-06P6!`+9H0>&0$<ytvm-6#n(M&P^II-8+X4YN6L3NK$P@dMl8!l^8W2>^QzW7qP#<<jtOeVm(u_K>K|h)RSMxI`Pa+-h;EalL&%oAYC~al6^_5;n9?W5aepF<o-7o6L{Llw)hn5OYL`3xBAFvADxIEJ#v7z0ZeLs%WBVy*ZEuw-iJzWNMto;;Ai!jsav3<YhRF&;~Mo(gaWnj*jZT4l=;Lv|$*}QmZ*Ty#J$4p#1mEjy|sTGZv&8C^QnAh*;x}mPi;Ymb_L%gOX!p(z#Sr!B)N82dMVO+dRIKiz-d{r082aDb0r;E1F-ux#^FAHQD6We#OkwI`Vr5Q<ZuA!XB5xnGvYy@d&Z$fNv@jo#&py=aB71=ni8B_oqk_zC}UF4if<Shxq}v(55)brpFnB*>(X3g!YMlDMA=f?zOu-1C_LwL0<BZnAC4n)el)i^(H}}Ojr>-!pO%|<;He{1{{4#Kk9U$rm#7ScZtvgZKYj4_Y?xYNDFWAOrzlD)RaPfiCOui>Tm?EjxoUaE#h@(OQkQSfo|t+BauR{?Hf81wr6;miy9-$O!3yP>l$r^si2S=#z^dEpK97#vV@F;FJ)hQ`4a#DbC+hKj>KiG;RVBfo0Gw1jZb^fl1lDvEpu0$54a|=h7<50k~^#-y}k3=)*YMFC$}n160;hLCz=Z~Y@EL?6kErZYWPnHMe{~7PKmv559I$@Cs0Ou9;JuPHjK@})Q6XF;LwD{DK2`n3&u~zl5F+=aAYw@(eHYXWntohWq@DQ#7=lfD#4=!E0ysPs--a`I_dmS*(`I{o^jMt@bC3*hI{Sn8$2hzX=``0s4+0?YGyL;?%I=`GRpN)WuIIhB*c)l`RA6R2(wfZY2)>Co#06hyo@FXn)zrqkr=qKw&1z_&PFw~94^q4|G*nDN_9=VeU&U4hyD4HV+FXTm@y+aiDhB|NM`rWz-=`R21buJY5kaNi#VC%zBd)iacflxf!JE09tK-2n@ltFZ(dTPuB`V+6!dMqi_#t^COdM?!;OHR`5pA=`eeXR7bw4|2RMa$!iQ3)z=q+JE&kbS`9<OQLLF;haK>p069RnlDiXid-F8$KMb@ch-<<VBBCfSW?!hH9fvZt836(VNHXrwpok^a!O++W7s*5z7Qf`;pot*M-S55E>XbAtyvXLb%2LgR7vO<vLv8uZ`+9=?%SLL2+04nMBB`1^|hAZmDsNxz04B%sei|Uf}=|!t8=h(rnn~<3_eOLGg>NuM3Zl73SG2`vVz>xs5AW;o**(l$q7)54m<CJInaS8{0JqdQxC!$umtCxI0&?V3?ywp<Dm2X2fN*4NmMDX;drepd<`NSwW08^U+uT4kFmRRT7OJ<>x6b)-b3D|e(tZGS~Yp|`(j_x?U1RDt_bmk@IVUIuMgN=uW48v=Z?=d?g=WG-gujdg3G>ZBV`2u?JLnRn8Oo?T0_nnyJbh(JYi!m1<WDXSD5AXDcO6*sTGISS}*1uWXk@e0nCr*Y1q5Jljf2M>Vye?2LAyQ=!>FP>2Q>4DESv?=usY60Aa~3~Ph{`X=xL65&xRDnG5uj;BoJFD-DJ!L{qh?&^tazCGvlE;<v=gLVC-6t*nZmwQ<nKzC>o?L9q(~j~3Q6WNoIvnSaLyD#ij0EX=er3;fW;lkOSN3DbG^|?jPvRMoVKjpNRd9o1#Il}eGLZ^f=esAZc7-hHi_r6dh;%w?<0HnM|}Rif`C*BqEuK=Ml;1`ew6lkWKvNtfAX1C&Gw{FdZ-{l`3i`@d2h1}dbc83zOMBwId|bXu2<C9SHNlrCK=Ae^>^#%-A^`Gw~q|%I}+%rJ<<^pIC)mwdNOpgR5nm)2g^9COK6AC&mSx!v%Xdbp+d7ZM8<3<xK02@3EeQ{jYV7Mp&g1e9%4CCCo9H1<hmsA_X7iys?T=ef9q07)F7q4_8J7D`lq=$){!@3VQj2jp)3I+=-8b5oRf9UIL94n%na>4&avbZ^rLE)x!<E$k5>#TVC}xZUx4%dgLM1K^CfLj3(Z&~aXP0t`yCMn)3VG=5~~HwpwP8LoB-4>9*rjkJWoyyp3(GDnt)@F3wT`%ewh_V6-H(ttFiP~2nWux;b%cdlzC0pxK$UrceE-Q@q`qsS4okBQAim0!9b-6#^OMkKWuRW*YAngfuCe9ku?Tekz3P|AEVtbG^58kqc525{ADKgt<+Hm0TjHUJB+u&%%L^Cge_K`fiS7cOCXvKFam_V-9e8Dc(Be0699g5Q0UG{__wWrZRvPN+zBPs6$}7Dl;r!r<eswvT@q;@=KAp}Y=s88&V`@G^7DD3yir~A`SLSw;<7tcW{e{Sei3erWkNz}FL$AV2=L_UM#yi1B9`poN*}ezx%hwyrk2=)W5feENnL9?-pE0MBR4teF2{=ASb~Ijalx|+x{Y^m7*p<Mg70<|oU&QTVGgub;}l?d2yO%1!^rGcCwEl;pZY(;|90?}JQpa@uTkUg9vc^6d*E17Xj)#-?OmJt*-F_}`&_ZZp$~O(fKDQN$C|+tSSz!0Fvi-BJCs9?nSIc^C3G^KF_}qr!L6A50;&HqUoBg+MOcF&_)q5K8LLzb@^B>|+Je&PQB3qJiB>BA9-A#lR;)BzRqO}ah&nLPw{S=TWnOARqCtX0P$0WRt%rU|ypG#v8{9NG=A=T9Xc-~t;=}Xi3y>!O;;0N<()3`vIc{gm$7c;F;jNjIMF}!Wkzo?f&7FeHlY}@j(s=sP9j7KvSl<0B>7!n<G74UDw!t-0Cr@vI)FEQs4N^Glr6*~*v+c<m*-2>)V2^`GpTtDvW&JH=>EvOFsbuoP#iyZ?C$(Fsc$S>)d~kJ)AbS{f_nV=s<F+QWfO2(_N}Vw4y3MdB1p@}Z0`wKB=|OO^<vAzL{1JXIef0{BW8jwS1$H{yfz|boJ*FH>3`A&<S_=Y?Yk>PbU>s?me5^hm1&g_?Aobo?hwmcA{9Fv;9qhdPs5ufkt~D~*CJADiCELd0kj|k)k#5F@`Mg}#Gl}(QGy3|uyqcOuq+CN6&N@61kl3PY7$o#+7TQACOVuJkt4{%B>M-Zj8sE2$8@&D$MGHNPlmRD6#vudH5w&?c^LS?lI$_$!d;{7Q9MS^^7ETD%M4ZhXvG1tHa%7yQNAGdP<i2|n8j;*X$1A@*xAuYf8C0{k3O9>Asfmt9WKNS+4dm%2X0VDh+u*=qaFkA_2~i>$R9io%5Ev@WwY4bql;WptkQvrqF9EA=GU#$PMULpNvYosn=i_iX@<kq^W*bmGfEkuqKdCUs*W-5dr;WrCA6J;Y3`8n)`UuAUEDd-;Y@$)@6a<La?(!!P8ZNfd1ci@zioAeK%;Eo370m5DhGa$Nbyc)%rCl3<q{pRPYG-11WE!j~rbf3)qT{hP&&*C3Ul2NOeL%m!>{O7Y9D@vn>Nx~ixyPx#)Nv+)abYpg|1PTvXAj-vrB6xJ&iS32H1RD())sPBC5GcM=n5^oU-HySVe)f3T~Xf~*2<~Sx`dk4-BpEWqW)&9(_fGQ?%kR%fJFs}OIGZqK{WSjj)sSHJFauA(n5D(>+NH)79a&fHIPdw*AR8Dvl_L(cjKh<;%o%a$OC8r93&((g|Un4I!a3aV6Bf60uq=-klUC7TiL%>Pj_Vm9(WCFkQ<=SwFIHIUqmOdK76S8e*-_`bws|>MQ&lsWFByFqUvxLU|vaN@`rCpA~Xtb-J%la!MH$J;`8A&0pKY|GS~=Uoq<-4-lyAZx{2P<3hCicSPnctsD!siW?1hh2Q0Q;xDSomRQ0MnR!Pn(N8ttn<Kr_@UL=|F*RqV#0M3AC8BPGf1&y7%{~@DdkI><4n0{wT){3)p{)n6q(NO=~m_S!$EIYd8vKNJHtTm2h*l~A}#|iLm>A|6CF!Bj)p^;7)b&mkk7gcOa#$EFhlnl^v4E@boXZe)}`A0roI+q{Etc{v9#&pP6{~j9xNLoQ4yht@dy+S<$L<wUc-yY;CRTqa_R9Bx<R;u($AL-?YTNd`X7u`x|YoN#qnJC>))q8mTiKmAhdzexYdALS7p*Tu6H3Mjij_&b!&M{21BSW@Tva#^4zB|aeyMZc?{2hrQ2gTRjw<<WgE81hOb*on-weWV9JBZEV6OKg;KY${H9WX`7p}`P%mUKc^{G7E1(hJV(v64n`??lP3RVN)OD+wW2Rw<wZfwH|0F>loc->10Ok|hT%Ye^jG#^=t%acNw0VFObI3%SZ1vU?VIcZFAHULwoOoke!35xsK{ouSs){k<xt9^PmSNldxZ(_Ox~0cEsnw?{>uGNFA_;BnOT(8A%&Y`EOvizk@A9d`R@xFJ>-9IHhxjV!~_Br~APGcPS0wuChda6OP1yWwa7&kp3qLO~aFR+x)tf!#lH4z9nk(5X5{a+6%17FY)Gm;<|R5ZLzL!v6vi!o1eU1ZDiz9AKusm0LR{?!wHf!B2<hIR+pl<P3&2dE{-lyOfPz9`BM4=$?R+9DXq1k8VDt`hH79)iFHc^~O+7-z&7cmJAKgC=A7CZ012E3i}0TxDB)b2W^JDG)N6ja9+L`Ui-H-i)*sNK~-jqqu|#ZC=o4<e}bg%_GB&`x>>D#afw(1l4zLZ11HrbktSq!q7pZMoTrFQtrvOb<!PzKX@0=r<FlPjrg^f^IIO`z+;gT$l@uG#;^9FH87nL^S>T@jcJubyx<j0}RMW(KYliVf<b~3$mcX!hq;HW%PYd)8-zf2ehWtUkCM8fpOKA(`C4u!$1My6k#Mkm~|5tIWiUcV7OQqqUE=<S-^HsP5b#SEZj#cgI#3p{8JQrZ$)AE~VwwG+<11t)ICNyD#cQ<HZ(*#kXjvdO=dpg>Q{o9><w{^T25x0KPPtGNNn6QM!B`(I6)5P!$MgxfXq2Ug%mTH?<u|&5w!&zObrL6$@)_G@P#Od|wZsDiSv|l~|tVnMSn;bQiJ1y^W+FX=x&QH60a~y-m!0=Tz89qC&wCl@v)ga1d2-(ycEZE}I$g|cAKttu@fD}F7w=O7(C#M5tiOuMx$1-t&N=D||p!<i86nzH8>Ej`}KO#o~3U{Xa2UgnBgqE1qDg8=_2KrjC(x`MQwkN7yCv;WOKO<uu^l<Azh-l=cVqyT2wyXCta>aL;dk?#a{2856ADA;~Ma?*cIepTA-COK7W3Hf1?EjHeZX?t^QB>TNoJ^usgUqCqG@`doO@a2qjhCQ?UuQeHFA$r23$$We5-60#v<h(pF@1#U)V&WJ5kl+i`3LlO;Gpg*gM2(e>lP$zj#qm%6>|8fm)q8(9)X4X3KZ6ciOhasD#-v}*)W0t-r&3$+6Mujm%hg8JJ1{W39TwDK0Nsz(qGtd^hBzSQ$0z7y_JlM(lA?}O)4LTZ#+fX)x^&?CF5@1YuxFPU%tGGki~UKBFz%6%MYBh`aqxKA)G&)qN7bbjr@E6ov<TWhP$YJqvpo#>LDrNSXd;;GU=(_ld+m;4QsB)GarE=9N!xZ;kb2Zae*1giZ^qoGvE!LY*MtQ7kEvCsOXmqy+v?&&=hEJnr2S3f0lLXIdPSlO1K1d{2}jv@VYGAc?t00Ak{Gpq0k84rTXn@CA@f-6w8SUz)HDx*VZA?-vMTZmdiNl@_=(OItKtqCL*>-SYv9#;Y{y*2J7~x+8zn4U`-F*U6o@V*UsRZk;Jx`RFy_?Z3T8dU_*(P{)ac1ty}fZOS0xs8c+dPrK~MD7U`nYuKKwcOc1IW7?j(Hli1+zbW=V2X>CO)W$*(_V@WF8w4QI%)NG>twc3T-z!qv*%`E6s$rwa5^gZ;G4vVRoE_5;2lLZ4NB&M4r7poRKlC^o{6y68Jy8KcrW`DIBYY8iLeGteL)2u&B!*ngXZVDM?Z9Zh>9>2qHxmz`p4%e`h3E{+KK?38U70daal~SZyzz5oBx1{QeDwXBjcNE92Zwj=AB@o%fvwfJh-HXc}BtqD6v;qS4>10^U#6sS}hWOAWYf+bh^!%FQt9*cyyei>T_<|wFMQ(LI&+`OX%HC46%k9IK@&dXzc?=vcC+uQY|G_>CP-+mO2S^2Et|PYQbJAfLrIs&`RhB-FnxB`8z*i8Jr(i#Kig!J%@2kA02ffJ+o90SW<RU1g!-6~?2G;>&;snUx#P!XgX(Yj*;gX?M4KFuUa%mtrLWA>&j<+egY0C5^)k5S&0PDRG-@AvX?`F_!(0r!p+fFk6j&8#6ad5#lyVMD=Aahv}5sxX+1P}qmhH0oQ8N{An9urzt9g4{eJS0&m@p|aDh7<r+q_EB$qntk!A*P3HDgBsQsCO$kq}AQBktZ2CBodN{087Y8n{DlL(zmy_W#i7-vND@U3!NwFIdG74J2Pa9i!e~Gki%)GX&l|)t4SWmRTNP*NE3e`cl<2FqYR*$95!3Gj6J<_9aG!TCeDtX^W?Ub41tq;cOs8>tFHshaDA-(Xsa0RTdg)kCG&<LbPf3)$Qc5O^T(El9urtK8rgLTY0W3yo4NYoUE41;iLbrx1zzeNgOT6Km4009%HXqB7qwsRSrR;;v|$7jKls$E5Q+j5nKGr~zP{pakRIO7#cG(&C^+)g^_Y#EgXCPOa+YEXKoxQzBe9iZ<k_!zqimp5=E4BI27w^x*%MnSdk;^gUd(>CD1DlKyw>F=n8Y#idEO2f-mWa}2sG`JV+-H%5uWT-g#&W1#ajM2zu0%p#tI?rZ?d6$Ora(QUz9|z<0!XXLyfpYO9DX?ibQ4)H3>t5Z>A=5=7Aj&6*>z`NZ_A7cA<ggnIvu~ZpY@F{89G=P$NDhd#DGZKp?Y~KRp^`_A&-Sf8*$AYBZL$k%i6$IYLrxAmiRmjMud-7ySS!E(pS<k}bPm9lpZQ2hAx0H7Ak)9Ugm4gUwzrkR)@|$$=pDdX&suh^^mK-{Qv+YEhQ&i&!@1@tFX(MPQ^D<T6v!qb0dEk9lK@X9cW7s#k9q20L#J;2clrzcJKHR?y~^sQ%&25tCtKDQwnK#YaS2R?Td4))nXu&N19+4`W$|pPF>7T%6qk8qWXV&&-c8ZJ8lPxx5rjaaU4GQ^5vn5&qTpFw7bhbN8*eA`8u;_g^O5s1VD><r6hs^n(2igyO$FyEfR$+QNr>=`O+<!(#<Frea5Fxq6;Ba58q4Ri2_T@5HEbZNOH>o}hA8D+vMn!FMZ%8u+=^gGYw=J|1ZvgE!eQk$eO-90S*h)?kc$cqG9R;@en2F)Gmf{{H3&G_4UVR?cWzsg8*~Z3fjfGzs->VR>|{MaF~Z<M$EJ?mI1;gj!Mr{|$&pt8Pkwz_(<eINZQgR7GYDKGjnM&BX)|>%l0fQ;Q}Cg3Lr_-dkjS4pM^f4;`yJE;2qydE)PLBuvW(NEgvLKWDqe#}|FtMM^m25|@W0k7zO8zMp@VDvv`mHb=?_TLnNO)t=E#)wVBA$%NBkfn7y>LzO*PB0&`=v3sZaccTXwDmq<s`m;VW#!|hybo9_!w>CocL@GGg$V!9f5G)i41>`L2@h*NeZ<EPHr8x5xN$?z`rsA}S#77phAU*SCB-R2$!<*A`izMjtehM3*T)}K&of_@oBd8uPrNv=gk18AMNDZ^75hj%@O4@!&6yzWk5Z1vkK!&!i5peP;CWV60n4e;$H?E^Hfh4fbb0c^<tr<HJ3k(*>Hs?hcPzA3DidrN*<;@OW9ceFolZ2~*0}FSFreOP3*GMO{!P%9>tmMh<?|rjfL8XdWK9Xv*?uE^&a^U)xnB<<)o@k(#(*ELS^BAQ&$t>0+?#UmOplEZ4x?vN_c{b4`guht6A7dX%aysKFAF2j<Cn37p!`ZS~PPM@E6%XldtfOEt;vuf&05bnO;($6|-LN1bJAjl?Wgjh)_))DO#kZI>)s%TS6>3NtMRPPDA|_(4rTFadDH$L79I&1aLbwcGS0>NohZeUGZwHLakg~@nk2#8hg#N%?_c4Wn9hIw(_3%}vDMJP2)rHfBsAZmVOs%vL|F|<oweCJ)Eo(hH0^hN5Ax3UiiZRRDXr@ex<mh2m2+^|^6%p7?it0D0SZznIf7LKHp?a5>h?F%M+H%*ILiC;~&bq^QC+J7iZz{SA9Q;cM<#nTtee>1&m;66;0fjjPcf(2}OgX}hWOML=>E3}{CZXv;fGwL_SM95z(a8Hw&~STbir{hMi|S`c4VN6}@E~;8F{aKBYDqrEgEggL^TQ5{`QP+l6xk-lMJS#MWW*ExYKkr0)WmOlrMJ#`(_*NK-rixu#hNHHcGS*Z$^z`QeVoZt?#O&%e=OXhsg8o8Oi<f@u{5pP#d;^pfW2rUi?V?Y-U7Tkp`A8;u}0c}Rmp6So-AgIun){0SfQ|13``2oqbpcs{yh07KJB-rLk9HIm*%(xz+M)O4sYG|Qy@Ggh3~SeKylN-f-=e9UNl9MkCh_f3$zrVO0)$-WkQ7mql>Ov-Y~v(-V;4dbCmr7;NSLPEb5Y;x#O`?bZX*V`HFwAoe5U;bPO_B&5+_%ctXB$3FfmZ^k#!Vz{%mTNkKy$Oo=}NQZex-GC2w!%u?K~DJ{NsS|=H2z-PnElzG|E48p1PHOMq{86p<|4lDl8T0Sw0jRzf{NVJPE8OB_&l){@(K9R;?yqmN;>O*WfVj#qJb)T2pAo0Sj^ALyp=KRW<JmS2B|JPG=L_DT){z)csK>f1R8dLWMf8i6e!~G<bWJp1Wz#i|BLvahn%oc6^X)rnFo9Pw%f&J8NZe(&y?S3w@pS<H-xnL>DC(_$!7rl$R+FRjc*<=6Fi~2BSD5RUM69;fnwn%kZ4O~Ae*;t7e16lx}vY26Ga!3+_66;beeJZ*ysLco}Gq?*8W^necbjQ@IF__DRTBTjLqQsmwvGLF`x)L`#2Vk-k6S)jFJL9Hs7@*UxRYdErFc%ItrRgmjTaGHIga(TXt}i%&lx#*4TBGNsfC)EELl4f36!(<l&yZ9cY-l6(d~GW*eTAHRrQ<Gf8@=@ic?S@kqlMouLfbY;j@}3P*+?qf+q|jWnPWCM)kL7Q#p;qmYV)EnmFi?MIlB!g%^${TJl@WO8lS~(jy-QgE%3%LH+4egbgMSiu13ew1=Wshet2-SxzQP+L-S=<=SmI>jB+(vGcM~Wk4ad!%8)AQZbpfzeUrD~%$QBitbr|)nkT7cCp+;!_*EwH{(Tc{Z5H-UHdg{Ta!>r3y(0vNX+)D0fL7%BMxi^EvMqYFw*hk_@sohZ7+Ugw6GEmRG08u+HeAj0E^IzUlc#F9cy1abQz3U@R7ftF<JG*Js0iKL`UUlUMrYRmt8gZsw0bhgnVD7QG=_^Kjf(#cH6~HaIvJr|NYCQW)<zV~=F72ggGB+iy=^>Ih<FAtQ(5;@s;zhJ+EH72G%_Yr=NW%{{mv!P>9WSTc=Q-4>CfmgV_3_Q8ceL5i86sp+Q(=Ztqe-GKC2Oy2~ud_%$!^a7$ZugK1V#VCp4G!aUb7doB<uI=w~3Qp3mw)xZaS{tYQ|YalH;B#J>mU8aG_A+Tm306Wcd#EAs4cg^186J5M{^x6r4l6d2T51LXFmW%+5y&mOQUQl&5dl4{4#O(q3HUYs^Bo?WW#FUKb?g*A~bd@;DjUE>WA=6?Qs`@3YCS@F-r9L5r!Dy6%Gg{Cv;aaZqbAn&rhbgoz7|2eYD(2-<wHroQTCU@?Jzu7I#G%UFPuj}YY_EJ`1MRL!|2VC7^b}?N{F$?(bS>0LQy9U`DL@h40fIcAtQDmcW3#=BGq_92K<TjPJo4{8RzjJgZ5wZx`Yg1H9L4o3cdOvH^R(G9wYm7bM0D4Zenxx>V^@RfK+|mWEM~mx?PsCGt6t6=jk&#^IoGyqN{;L8Hmjd5FgFQAt4<b&vty_TjZe#B3z*?Rq)GuqnzmQS1Jse}E=(l@_=U<2Wk!{O^K1(YbX-GZCte{`msV;@f;wa{u@AO7Oll1_BhPg>b1|&HWh%|&#s#Ce#e{#g8N7^3GX>U(Kf?hx|3an;1DZ09AM;J^J1Y;*!Z%?HmH4GZt?ML<wSA5>X_nX|^_r%LW5VdOSJF-~<|I;aBNJ})llAhFTY>6RK-%~zUA|K`CssxNhGmKRcmR0-J6P>MSvVWaADY!ND^rkoIc+pQLp>l%L25tDqWpKWhxOe@*l_>@5sp^1llW5B+3+VuYw4?R*B-SK*F6yRc<$#!_(<6O-0?2hF3C+@qAQ>Sz681d5&TGwB^w1dDEh;d)Uc(xW3)aPzYi4%^2H!_vNVq%!(OfbpERrOn`e6$y<*m<u=&>%r_FfluP(Km?VG~#S(?qMiqEq@+pjlDu&*Q1MX%>_!b!+O?hvp25>O?m1taoxbI`j6Evp_^bf`OcG;!Cn772u;irx5d@_d~D>IYJu}c@MImmhPd8xXAKmM)w}FJv6TrEjyei_5R|SUab~)qa%<zfLQpMz<gCT)Svn|((*NS>TR7kpT3`R&-vSQOcWAbQ1d40y{)QxCJ>GE#)JXOR|~!(#aWvTq+yR!u2#UL#><>eZCw98zVXlpeat{;Ipk~T);RF4P^-Cjqq@S+oAesKR8M0&9V0F$DIWCdHhP8nc$d|2NsORG*R|qE3F8Pc-LGa8|J#1dnV$fo&Y{J{p!F;t({3z_E7^nD9_#IuC_`T8N19N_1(oX+OiF?uDB^4lZK<iDW?4=+0G&m_YO^n^J#;|4g8*yvjl<y)9Tj9IegM%igfj03yu2=OAQ)}ZQb`ZDZ`NC8B!GIXbRqKs4;>(_n&X^vipJj4FqiV;?z2(^U@Sv-(LHfrmDG@Xvf@bT&FF&#W@>N!w6En}>?ponzy57sjiC%??zwbC${LCAn06wzvX*+?m#pu)XZ&6)sbP}R9WoOB_`!5TR3&P!p-n_;vrJ8c$Z+FY_OM*1<ZF4}(FXt3FDjcWP<wBG+6_YkDW(gyx$ACRxUer?B&ZA`QKdays+NRsC!4Diy+pZ%H?q_Byo(X=!tmV8u4cK^LA{0PV<pn$vwLUmsEdUYfVEJP)IktPoeGI4K0^gi&?8Bn(Qa$N0~-%0$tXbFPSxEJW8@b)EIJ58<j+GP-(r8}Fmrq-GJpZJJgH<6A|Ely0SO2)3$)$Z_?vu({MiX{i18PREGc6OxU#~1?cKjzv=9YXcE6C|=<K%FDNWR1#%J>O-Dz3_uP`ZwF~!56H<=eB-0Y!LWI$Q}DKwo!=BDq6tdUGFytDk867TjaIpzX_Xh<U874<|VL-Op3t0H1q4M3ajCbu>#7Z_|8l_`(FsFtJ`%OUsy^~;W6ad3<7fYd^4b=8i#-^PpztS}W!yK~kwd!0&p^!$n@Aa1tz=Z@t9k0bA8akCH%@S3|FSw3#lC(k~jmCujY7|?j}$zjRVhR`hkSZfL7mFi#`u7m8+wJG8Et_~Sx0yeOha00~=Pdk2rxMaX2rsK8qA^QBZG|?Waiij{()95X9&xX_jtv6l^B4<V90QnzEyrADyfYfD-(JrqD4)x;-)y^HPQ7V*Fl&UY~$+e|ZXbb|YuaCn4=EE`ppwpBNY!H8v+^-dd=EJSs;(3sdF1=BesQ^#SJoYu9Mua?uA^{#5=scwMk){<L_<wL()J6gg14r1&5eIoDeo3{69S772jEU~}>sCPmFF=W(qCWPmkW%DPG=X~U@0Ro76r6jI20THr#>Drxg%PRXl#6wg11^lex6cS3E8&w4=umsJj~;ndcdnCLp@;X<3v(CU^a$|<M68wU84K?n<PCW7gZYzeKRK-eYjcX=aij#4=Plsu3H6kv+Z$-Q*BYu9OB__hWgx%nUnC;`fb*AdD-KV}(s&;f^q9kXlha3_I!yTJn;$kO_UJH#Zx-inJtP9xH^d1^&(hr_6&R@&bs3%}8>@DKAvQWdt$j=QkWJ8P%#sPQazC($JP2>sk|T|64az*$(Lvdp9+EHJRX|jh`#`DON~bo*WDA)$fl7vG>=r}ypUq14_0>R74WWRr!G?lOOIR;zw9@K!+=ZNAJh%H48SN4=Tm?32w)G@URJvAWdDL%0k=V)TzQzr_uU5gd4L^1Ar;V8>Cb-uQh|D_7%*{x7SoN1@`VKZZlb%12S&Ml~|N4BQnwn!ysD{!Uf>|PE2az%*<{puqw;svEq;r9jw0cgXNs6s&j|eVuf;Iy+P7%A$l%fcVvH+H!S78!Eo-{ZhceKP0(RB`rm2*6ySqMUy1cAE1oJJLcaXXH~8@>Aq-t|+l+4;eGF&f}^j0VCj6!=cq-^~3b;Rjs69zrFpS77!d#wz3CKZgL3K=GZ!vpvSFhYEU7`Rs$7A4=406=e5J*N4{q@AKfSS+tQ2aE=F>_YnC_$`dFYj}HNn|D#~taXt1lc62npq;OvB$_TIXpfLTDUxtSo!4}6s-N!!}eO7Ll?@38SDQa*c-I@&L;=J*e-RMWb?kir^3J&0Uf5QPCQW6M-3z&2dgz>DVjz1k`gqV%Pjdt0vcM&;fYy1iwEx(es^}Jb{;asyWHi$$XfQ3aPs!>u4_)?Pu2dDJuMctg4uHSZIsybiIl3~G6Vy;AZp5NB?SS(m5s>}$BHN@Yfi6Bk;X(4$qdhbSM_EvB@tN$aR$~8X^@u8)lO4T(`>gSq-4mIDOR7b+2&6AIHatI+>=0K14JAxlSwjfcKmkiv<f#S~u<adyL^+{AzHKn*|S)X*-%+Sc_x>Ey^a$TnauK%Otwe<&&dcP|~9uqinY6z861(PZoCED(8)2(+aNeg6rf)H<)?_~jYM=!fkZfIj#G8{RBU;+nUnV^8qevg9NBqwD+0HxQQlA`9`#<n{#1Y@O%h4CYELxMrclBV$$VPVT6SS3H25quUG(&8*)FRN5Wf=OAjgU`pkYa(Q4ZTE*8!{@|}3$HVHX#3Uvk;-6hV<(EHegr7=ZhZ`=r#!Y=vC=czVh9NxpzBRPCdM|gqG!EsABKk$Z{x@2CxXtU11A5iIEDzvC)D_?&ZZGgKgZ>|VhysTNm7t@up)60G?ZA;nW)KDEc~*!o@MMM9ew~&jg;H_e+-SA7SX>r%^#pU3=GxlDE0il!b!P{^sFg2I7gIMrl#TV1sw9Klr{+d4gB7oZNF8MxQ_6KrNjs>SPxqMvx3fXE#tz6$Q;wm9i7Aeb=;VX8)YYOJ`ujh!A97VhmC^nwSM(as=sC(J^6K&QtT{128LtY4iA6jH^ojxcyfkXxE+vbl3d_{#K2{Qm^`UMl={H(Oq|^fK#36cRX9#-WDsErRNj3B#%!_Jd<Cth$Xr`O*!BRx4mQ{AJ#Nf)Z8iDOsiTbBkUE5jhC)+o<(=3<FmQ|PZ5tV13E@D`ArFB^E$LJ%Tvzau)G`>J>#HNn`#)5Pk1+-2)KQ&jrO?g#7aL2-l7@|3l-59`L{eRdyEYkuxpUtO`J_Pv(R2H7a_O+2^ulrHz61gU;*lZ6A%JK{F>k;Mh1XX$y%PU`R%Pa<_}*ayV`{6G)qQf;>eH2i1bpW8%0WzSUeOF$D^S5rwg-8Jy)6eqKYX0}vjEG8>#L)DHb*K3&vx1POOdcI{tM{{d6vmrW!{8%QY6P6E*Ek#$vMnoI_O^^6e4d9+F;eJcvbHeQm=Vnbngn|Fiu}1GDi3!U4+XnY1zVAfQZJ(QEbERlY;n(Mzp$)+zozrIu1}E^$Zo3DE=Ob;ZIbOGy{W|%34-lq((O8)?0rXbHFY-5E!_THCnw6ktbsVSwNPpByF$!n_BA~)io84#z=LvSLxrgxt8mEyPCCZE69NEm`SQc7V=Q>D&@o1^suAS-vVxXVYdPkdeRQldaEAsQ(+<I09Q09f?(X!UZ0QFs`VJ>@Q0h!X#hJ^$Gm{yPKs3v#M@nUQtBx0A@L!FmsBRf=n%JMAk!O$;1Cvy8urOSXzWyhMeAiC8^iT(S|p$m1egu1kA25YAb+v1()=&484}5CacZ;&cIP|FXFT}=z_fUWa0NO~`j>SS=n#~@vYUyJ5ASL1sqO#LHV}olJ^U2B&}^h!zvsq8T3s`*%@Ie1IBnAED4Bvl+51qFO0Zj9Hkx)sFN6y=+iJt1n5!0oUw@Z4nu!uQK%zc;!A^s@hjFA)M^b-{6&@d7A^5oqXm?jz$m1TuXuV?$IR_YOd^B~&t9-5H)JmEB*q`5x=8wozv?Odhwx?_d=_tt<EFQZgD85PBy2`vhyaP@q$Al3MD<hmKiAeXCGDbi216)1)s9SF7&Bfv3_N!bGze)BbM5O=vj}U#@#OwPqgt{V=)vzfIB`r<GqtU3+qAeP9z86Y(nCUjQ!_*$`dP;6f`_gA9s1cQ>S+APJ9F2~~kQ$h!)u-(TNf09xh2N!Q?ZQ^knTIKSt`?p))Mko+GQ>s@Pyd=OQrXeZWz}-*ZhG$w8g~fR_6Oq<O;IqTa{=Tx@;GHj3lFpl^>1JynJCrcg?0tqU{8`%J0vC`Nx1^{_}y50!0QPg3(g6)Rzmx>n=xoI<?LeI)j8f3b;Mari$9sUc1uX7PXTg-EEGqwe33WZS7z1<U3RtB6)^bnMJ^P#?D(BtUp+b%?M~#LMqRi1fRc-$RD(NF-0W6VzoUi|UX;Kv9#ujF`F9QapcL?9dmgC*D{Y^TNrW^VUc$<f_*@g7tLsFm9H3k9H<&lXtx8any58SbLgOr1pf@Y=?Mh&Nhn8$(^}-p_o!xrVYC)^d(?B%jVq+44B&D!=y8KIFw$Y)^Ruhy^A6e@v7T#kc5RD#tX@WcfE19B--@lPp>;b;=G;?ZcDc8mxaKBBCExYV<g^Q|5xO%u51R4}rm%%p#tyDWjrGi4Xbxsoss?d$i#PkOa`10n|Ujvq?tj$3V48IO)yDijTN`(z9E{XcvH0dqJsWtqSz)f?&#J!-Z;xxZedvPZRx-;0f34)9sTNgyHTS;PBlg|<u?tA(V77l3qRTI8aQ-417(e7oU>ZKa&%}h2QT;?dwUTfDbNi-ZKM5Hxv^Fup!w<q``%py<^%$iZ&41zYmPRczA@R3yIpu{IBOSkjt9w`?8Wd4mu?!>$ob;MHQnUhqAr>ywd9EI!Q=haLx^yFh(t|MY8c|GUIk~f98xNh&wG|I_Cw~b@%x}$2M3<J|m4NO?`J_Y54552A$t;it>B8b2y^v5cCe$I;mMmHcO;vV={*VaM&r70~ZZ)pNYI00O5O5D%DR{PVu<xc`+#2~#7ZYaE{IGa|zP#~cK6j3rE;zfO6P7S9h1|&_!nZ-D}W<88~D6R7Zhj6~iRkP+GoiOM%OcS792=$1a)G|TXHpQ2iZlrzQLp4WRj!DNOm1s$qTgr7$Z^keX08HUj!d%-#qwpFb2a0l11u8L&vo-;S4)zHOB4*Nl3k8U?5L@(A*ru4_Fy-87EG%=Szavza!DURLbJPllXjE-0jtwc&UOY8k0vZx?mAm^$g#w;rqvRBmPGz+oUW+XR5um4>Bsh<6|Ha2Vcn>dV_Z5cYkpQwZnlOl<pLoxv*l@iph*M52WpIE&l{zXkFGX`dJI0~i)(<}%g;3Y2l7jJ$3!TaKVh&r*>4B#uG$N1Oq?;-B-cNT_SAw`87CH&Onq2SPTHhta_?;mbRKKnQMVcZD2wWyrIV-I24buTx`N(V~?#y6gu`z@bf8}#0Kj;3JdXXcmpC|~o05R`@k0GO1`*c(3d^dn?b)Bw?_SO{W^ClhtCRf{>N-OeCFjM>^lO&(#6(lDnx!J?qj#+@!h(;GYN;8^*{yVqiTah`1Wd#w|PaDr-R9w!Fa<eQ{!BOLWD6w`09rsyUuE*+%#PC1bDy7LgYV0k$=8Sj@nWDRLjDE%uq%$MuhjB3bzbq_GR;B8LXv-IFbuTx%Er9^FxwPlu`xxpe#6IeZqF~|TUd`)D@QHhAX3FM=qFMW<NAs{VebTuQr}~}$OU1t(3>W}rE(!=x^I?^+9VjjXR#Nr{_}aYq(OtJ~4n}>YMy5?FUOHqq3$1mvG+#`fQV}&rML6>|!!0i0I>HO&D8pD?If$heHb+El7SV<Vkzb)ahs^()UXFz-3nm}?n)6=x{uv1~ZXJ_L&eLS`L(5Hrg3b?QK^#kL81XcCBmM}l=MNj;YEb#JUmRHfcIaOfXF<?+n^XQFcc({oVy*ruW1-za;Ul<oYM)d84kh<$YLo6H3^46mll7E7{o0YzWTOG!s}uTa#?QUx6^YOUJ!Qe)tSh{ZY?2Q7LglAT|3|%cj6fteo)-(nzC97*s#Im|A556?s>c3C5SMply;HAstP=RdY`9rBWVDsCa{(k!jr(;-aebuI=0Z<9o8u_?C|t)Et_eici?$pxZC8W7rY>&R=%2Ao)0w2DIRUQf0VAnO{9FEc3Y0vFc<hvd|5<Ve*>B<<si&!fCAX>zxw_wh+>BNuvH6V(FJwxW|C7+MjC4X7>T#ELcDSGprtH#Hi2&X0&3bWuVAy*|$z@CE{dd0pxeiQvul5d@drF++ts5#;!KuVMoF>|3mV%H8F=#C^-4sI_elQ<<l{Ac~FvOT{cZUQIuS$N%7*Xuasi8Hv<&FCPDfWtZNEjbcN+{auv_+v1E55qi$UU}x&aXF&(Po4>PK1UlvH!oWg&xqiaJ-1FYmi_RyD$Rqj$C{q@z(TmAW|0LQ2F%kOAtQy3H11bo%v2E@7_s^xXk<#<#Orkyd3m$?ulfU@b#|h{c+_bIK2UiT}6g*&POVpcM)C+J^?PtyHE7$OsHR-btW*FhEt3(sARFBv5XN`_!5GJ9tKtt3EtgqC=*0p==`|b{dH@RM3DtMfA9IXW}<4MrWGVSFsYNAUNCEhtZrxY%DbtmPei70gK_XV6DrK0Olz7`A{*2mjU&E@kBr=CL#3WNNHjZ}<nZvxSoL~q@NlDsW|apGb;=(sY$2-vR-cj+zW#lz6{P+gpz`OEK_KwnDXv)`c)J3DQWLTsY(h3TGQp=fmxLc_uB-I8yse=`;Oy?bsJk)OBXO{l%G@8CPHF4TE@iQ{RqW*K(u5L=Gq_)AIC;^O0l-Whw1=z1ln+9zZLBSb+dl$a_Di+Ajx%$f9$ghcI4Ft^%<QK4oC=f|j*W<9z6(Ic#Oi5=G+H<)m3bv$OpJSR?G3*;VwLQUeCGGeM(Kh=LLz+`GIJQ~4RX(GzO1d{4+N!lxgp>DsRYF;%%}j;;qwxsBwua;wKscbg7k?e)<aM)t*|%AoMLMX_ChgGr4PhwOn=hSEg-Jg732_PEV_rg>FubqymLA=M9NWUbjAz;pHUhHAUl!6=P(R^+3_tnx%a0hayh;Ba^Q?Zws|Wbvp&?z{#|0wJ(gW)1t<AdZt1f^4XB^R)$n)@{H-6kavqY}x3}nxoUHY|i)6GOEA?pEoRXvy(rUTXTZp!!-~>jRAqxEH1)z2{D8U}yaSIKqi+OSn2pimFleXc$I`{6M?^<+7rsHh_a%-Z=d&-LE*X;1Y|8Y|`AB$IaOk7Y@i=$-!FsA2lG%Qw6so-I#jzMgm=uC7IBQL6$kz?vBiT9x$-}91yxL0o3TwyBUjc}AUuo4CWblR>Utvg&hyYtjvFYk(9!@5qkWnEE8^6I#c#RHZ`Bb`DXJWk}CRB37ekVrgWplqD-Z*%^&+RfU!M?1~IYlFDKZkl9Ei^;0B6l2wgPygA^m7j4{hZ1W|ttjh>7||mLp+VB5`v7wufU-l~fq$KfOrb>EV3W+1RzVl~M>DH-PvZGR!1l@9I<cqvgLRBxF-0s7PVh7uB^p{T_;x189_1LOEJYSA6XxYXnA?vIFudGvZgUXZhZ-N$C(AEYt<H_3Q~^`A9fxjGZ=-^E_+0qKpR#M{-h-1etcD{Dk)5!j@}{e1<%n{=5Q5z28U<Af$vTP{4C1<Or`sA|86b{fTm3^|TeO{ERg<*X?AcDgk$(<b{W~(Y{J^yAjtOz(cTsh_mx|NNpwN90!<s|PFh`66xOZ<q0X1Ot(vOLuP0%a+gMf`cXb@g-$u*<N4J>KD(Fp}*u4p~;71PW&vQr&MG<N7t?Er%vq{rVWCFDH!b()ui;@3$y)kf%qubCnvawd#d3&`CPAPlzrcTgU6gqp}dLZZ3};XZG^vG#CW9M3kg?>!E3+f%3m+Cwa%hhrNr9sRLJ#%AI8JDi}8xLG;+)KY${(RW^b6r(XIH1|y8lI-7PQU#OFJU7j<ww=W7bhao><IRtsZ&V2LUU6S@61YvpYe*<fbbE{vWXlC}Joq_cG0v!E#fbpNPKkH!)-u}>yQ{9{0Jq-#b)~uVJ$U@)U5hOlUOv5lp1p+4cpRL_q<&Ze&fBvf%f2A=E2$XM<^#f)Ak*GXd5d9-j`LPDA#|rZNsOr?;_Y6f{BQ4}%!|FfSALI}8-CAQT;~P=8m3^~uo;e3mwv05t7tsH+0M4(f-GSiz=!|Ht-Fj|j91Q9gQ&0HesoP1Uwl{x7>;&j3&JK_xs8zqI!$z+vL0<}5}#bmYo!7Y1en!wi=AANN)P{vhMG?&Pzwtq3AD|lsS1}KxIKb^wKu7&R;Nbf?>Zwl#GU@X2fYesyU9nx&hBb7hKWZ9q@^R#9wE{?ZHWUj;u<tqF~g)Xp$+?LTxQZ_JlZze=(q>=s${8+PH{pG5!eD)G$+7a{0l`Wz2hG5@H1dxWkT%R92?eAUMCSdF4C|PB6I*Ou>T7*9Z?qEO)yiJfp{)u(SzaUQWNtVIr?-8sW{sC7}gXE@aB0U&e56b;aBMZfXt0jC{%=?PLcwR-PGc&9^`-~r7o6$BX)$<rKw+uj^48IsC`|rWjVTXYPgpP2M6CMsf|93y9Z)9N63;((c}T_9Qfx#OTvkJmuR?t6xAdjIbNZ%SlR$JQAv!mw>=Ne+@as<&orhD(qcTkWc;Pso4-6pdUCMUOBdhQI%a~WI?N)21@ZQZ&;!rmr5}7s_gBqQ9a#6D|A1?^_@jDQN>fxvPdq$ar@V|K3Uv>K3X2V<RTV0%+WLV|LJRlHc!r;!a4~RWI9>iLGxWq6#o4At$$8LdpY<dDT~ES07A1F<ZwA(AK%W*E3@pd-*EV=KiS`#qX@=g8BKAf=IpC|<>!$7C3VTJ)ko)%1TgYomt~gHe#-fo0<GI`YU*>WxL0d?;x~327jhtqgP%ELlMu&O5RsSUS-lz1a?ZFrQK(k-~OhToj!g~pf9xwJVHViNXIm5HgLqXR$WuwzeTN48r;7IZSAmUL>0Ubp7iSkZB>+T$h1Lry>zTFN|NLav$6ZlM~auA?0w=Y&i!LA(;DeESJhCwa@)if^TAD4>GId@8ELFh_k4FdN9Ha@jNC(fVdadc<GDt);lmoDB&J1~4=7~A_M9b3s-Pt1TMXwtpP;-$2bJI>D(e7}7IIx7rnU9jdqd!zoj*!2w#$8+P0$t7u#Xjf5i%IGQHo^PBXH^3Fps|Vu}tU7{taM?afAVgkC0yo{VKY?+3fi<UU=P&8q(9ufQ;HJXIL!<D!5PZt$U_xFJ$OfZvu`}Am1qvk_dXTWTj=edG_TV<rC}onn2u!lujRu562kN=q^}qIKQayk>Wf!yUW4{^*L#n5}O)Q3rrB10)+3_#r5SmR}j(ll+ELCoIkOHa%x_I1v1KzjY5f^z-1F$ZLqbE>n8I*L2J4F_bmo+s-9}mFor_=6jg6`dZF*dTL-yi&Lm{U3~fb=J)QWqS(UY*KrQ1kPA%i)YWCZGaC3QZ3crh{M%7bIsW%tWMt9Z*{I$eNN^y>l_2zQ{3D0)0@Po9xUaT7pH^(jaXEJgK#JC^|5wPII+AuL`mW>NZz-s;k94Sl7`6U`Y00hcv!}<I+4fN=KC;_?+avW{?vg>oZSg_I~Ew=I<9KGlyg+3KVqy3op;lKS^!hLhb<r1qmZx;2L1QPTVI)qy^Gz`QT?!ZpOP_#mQ1Pc@oC?XS~p4$XG>Spd2!)YxTTgnC0}xK>&V^QKIToi(TxKdVsVTRnAISNyr+gLt^vxCAHbg|MH@!xfJ3G&K4Z6g8*inXb>utjzGoV^&L!IfZD^-)cyj}+`b?>$AMwj;au_wVM`JwWH;BId<d<C@E41Q=<kWMP9DYyD3ex_zzMAniL?o&T0g8&^(JoQ|9~=JXrPkyI{ojJ|78(7n|uP~PFuZ1Gd5~j8BA=Xb8QS8PpxIn1SXN>O7P5%iwQu1Kv+Sp4e7f)W9DhYySq?8R3_$Uh$yhZOfnRBi~>Zv(>=chFGu${*k6f{zz7R(#6WC7kq<crv{tpJA+qOas!5sy^lK$h8V!DH*g!EO1!caVp>YC2dWkgp6dBV8hN3oL=TZzq%Rr7E%BTURA8QurrPb3c*kr^jxz&=}Ry;tyMdPA|erHy@<R}O%n`EdZs4@yk`AWNgf|qRY^8IIdSfH2S?Wdf)x^$2>=C|sTb)5aXj@(~KpK=q|I&8f-1Td!_D9m-uLy`FpeJL#dln3eU(XJr!q=g@E`;orM4#8IVF6ZZ$!a@9r$8LHIkDaa~vhIF^<ptcln&xI~<S2rxN=etPlh`NHPuq+ky1y-TZnk)V(PnAFQl{Vx&8ANtkvLiJ!!r@ymqhu;RaUKy<n3SMV#OwQc7K5CrP~HL5VWjljtmi}KVS`pZ*YZogjY92s1?qj0FNI~J19i3JoZU25J?Ba{&jt~FSq{F)aC8lNdWstIRYly+G3xcV0oE@8E-dkAYp-4Ury45sSfWwa6P(qy>i-pWJs<}E+jnpVlZwz&gr}=XkfuklZOULtdJ6Al#tlyMo5(S=+#HqvKdBXoiBLVX!UffwCnWZrd*nr1euPqc?85SsOc;bHxU9lM%p8`AR1bjVwv<KvH_x>+0)4eU<@O)u)az`v$DEQZrRUmMNKyh+xb^ft?&3!_(^d+Vz9a&wFyZEsk67FW7fN!umlug>wqrTdBPbq)Lt$+JqZ+R39KLW2pl`A_DE{rZZ&W^_=Z%|GvWJN((QTb9t-1JTtO6^J>cJSxPRnCl3TY=kcqjY{K95p!PS&1!Owsi3<P*$G91bsS0UA4M5)oMe|Ox*K;2u83vd=wy@xBed6l3!c$i#=p2tijJk-EUP{d=EqAQ5jnuT1WwpeM-BS{bkE`v!*F9-2UmCT&xWea!kH>uD%Z8Q<1&3ZSN0Cb1Tkj*b&l;hdm90Qy8)eJR+#V;DyknSf??S0p;ag;WtC14`X%ot~lf;3X7Nv73)NHAITXYN!!tYs`0UrQ`*s*y(Rbx2S&l@Hvt+cp+J3|V6gD$bx4QwbJnWIsqvm|&}^quvE>MYTCw>So~D6Dh4t@5O<-ze@2=C*X0tda9EQ`T1Y#CoOP%SKToPBuGWDyxVmSnWL`ZT1_*<3#_7>#=E&`FK<?yut;sU`>|CAA=70V`8|d0DUy6Qkj1cWWGgumvR6G)i}kb9q~sM;{DL3a9vYW?@(HUl|8gC5zh|?$U7+AvX+aj?OmhM?VZo~cBOK<=3g%kx(A6FJQthg^(T#9}#gn~amC|Hq6)?kb45)|>UuWl|k#05bndkaN7)Vaf%(zjd_MuP0QD7yM>YIedftq_;-~e@~i3b2l_Zk~XnmadN8k!cQ<RCu`!~?zxVFsBsY+W;4>NvaVD<nD4-GFZ*E%Hp*Sg-HC(g#N$4<nCNS0w=`v>d@)DJ@02&jPWS*!0BA;{BHq=rWM0t28TpM>kdZkafp{hnAr(=)BzoS7Vyd^hd3lsMo}bGNnGe1)<4L_YiUEhQH=PO=>VL$>jko5V?nQ+Bub4T0f%>ZC>^wc$)F{B(HbS5Z(gRx}p~-%BYtF3<M^tWCkXG*viP-+Z-vNdvGxm>D&V}I0a+Pj7SEK4TKbVhuf8p6G>SBU<RE3aG(cr#l8A<k~qc*hScqXupp{hmq?3$ey#V$A>T2l{v^%e)3&4s%%ki&EW_?4l)@8PM4<UA6qI+?Mj&F(TUAg5n0*DTs#fVq?dK-QbfXN3Lb#?1YiI47J8N{-t4ph=1i9;s+rN7~^Lo7H_~gc;W46;BI&!4VN?cgJ+~<t=r4j_!iOdrxcZ?{aPK%hM7znbUf%z0TXksN}GPovvpI~<nCpf*6Slc7%GgyvNGsAJ4^8IbqfGKJP$^?i-L7QJtk&5yfeQLsungzBk8kNcJw+9vT04Az8+&+sN=FEhp@8pYEz;(01`BtAI$?TI~WLeiZ%2dsLS0*gvZlE=ajvD@f(Z?1`05C&N1Y$N85j_Ab!20e>SV*Y2s2gl0F3W{hqti$7&_D>oo#kFQoGpUa-%S84w9~qgV3pVxOX3OZhXv^71<H%SLaTw(q6!r0;Cvt*tt7_FmXr9^b4|%E&S-YU;FT0mcX`uSQ$^28de~h?-(FT|Kw^jDFj=+gZ3)8~g@W6FRRFSB{-c70rnKLv=4Zr#vJ&x*<*M)@ARkD5j;e~QAK;0A0L~s%tcSfvX7M{4;whhDROJQZVuiQLl{Ed9s=WlkR$r;wFlRcH4EaHvavEZ^ZR@oIB!EJ`k>1(xjptsr_Oj63EwVjH8VVREYBP=2u}HurfoM-R2wjh(2cQ!TJEkn`YB&3giHlV@Wkv`Mm6YAglgTV>pR(!ZkrB}%clZIyk7(8o;>v3n?JM!DydMe!aM8$Eh$Ku8FSwMH{eH=rCXZ8K<fZEfj75+58bTwoi8MTrNlmj|218WovpSSC5Iml=3{P`ytmG3{8gU$=mk8u($4aBAdgj*^i`OgIA-eUL_8KM+m}vOZziVMcE_JvYw#5elj9AbDz^NbgFq{){@AHYe?vZ2|_UuXsyS|44JhPzwyQ^UgpG+bP{YPZFtVBQT2Ti%n%*Yh$CopPatQK1M&MikPHgF0WnDWXuqUi-Y@}Z^<Z&X6}K@;B(sXH$^(eag<+wcsl&kNBLa1D*z&^}ddjtY$4Od5B~R54lEm>`k4kWiHzNlknQmNl5kW~Se}5~MLy1gPRQ9vT(`!UTir4GN{cL99i`Q>DEgEgiI;{jfc<eQ%o>6Lb~M^qJf{!h=D2I1qgW^QH;Q;KZxTn^(O6UXVFt)!(*xO6q7DME4rJw+mIMpFi{fys0(d`@_WdFf+z<*<e@&U>IS8V&;m+<r_To;<orVPa`b?+X&8y*Z|)$XP5;Szw!rIl(?(HAwcJAP()YSJx()F){U-Q3I4YNi8oaki%>6<UE>Wm)+q4S50PD@7Gb{NkR)&`)a@^Ook%rGUN5b>q@k@gBJ{21dZ@N1;Fdk)Wi_0me-#?ch5B!rk6U!>N+I^eNoT-Je={RWKf;=cT(Az%!txk7ZRw3in5TgH`4-e!6e@-osu;QhVd8NfDgic@3OBw)Dt(9ACZ&CBkf(Nj<P(B(jXEHSM*bl&h^OMuFy(7cDm+ynsrD(GamIohg=t;9Do(xY+4L&%X{?xJrY}6--)um+H;9WDSi@=|=cc=C2*K9&CH=k_F)8$FNebew6cmWb=8RLd7CVp#+LWpmkUY$Q4~PyU09${l@FN${M$o=}lt@)_dbt_qUt^}MXyCc)wuO#`17d+&+%cW;{g)_ut<Y4%QWI0zE^aW?G!aH$zyA&Ubo=;tMHybs;F$;%Pj3I}<n`2*zAOv9IELga_*XnBWXHd-0egtIa>a8x5Rjr|H`<)rFP4*brje1hM9D1`popp73f-rX+Sa2%YEt+T5(2wYLXk`AWmuPzi48={XvgCamVwBXpk{UO3@5JnO~|#7E%bJ2YeB!+h9o>&M8lJCrmENqK(mlqUOEY2XVxd8)wGSIlM3j9QFstVlcHiJiM?gaHyrzcJkZE)>{k+<%!F4Y7LtiZtMtBmI^9LAC7oOT@$%gtIyvn7Jyg!2s35E;gzW=Zk^B_}M>;}ZWkJ_S7l}6l(>~oa{2S*neO;_P@EjT5J0dZL#1!DKmn2W8ublFxzSa|8>*Y5DfuU<2*3qYh&F1*mb{8T6$U2juS<UIvx6y&=E~&`@A0A>3q^lq&Ady^Jq%)UWtxEwf&K_r2Np(PLhKLY?s|w*|ISxwd{GrzXG{~TL#x-V)+<+$O`#W!`ro9BsJCTF8>*bS<f)jByFx=gAa3Llm?eXw=){^eZF`EP6w&)EvK3=J@@oHDFkOIqkZLEYTi~{1D5cbnTN3*k|5*F+?V`dzwQr^p`#0>Wg91@eBX#|J18@&RtRWlI>Nj^AfDb`Qp_z~oCeTm$i_&apfqnRb<YhNlO6G5_Wv?B5-YFrcO&tl?tCZ^;CCQMqI3qt6(7<!;tzpatkl8UMl?f?ecp$jO5m?#{jQ`YR1AqM6kWlh!pLG31kl4v4473K_!aGywo|7sS)?T!6JUOB<w%eqVbyD?(@e(;Jw#NDt*Je9q)6er`hLB;O_+;vz@wjB^(hALFtY8|Dh`WQzNw^p(lyK)fAObH{?HrqU|7BIp6pPGEu>@sUeq2l(~%cC&MKZ_V;%k6kXt(R4%{&xKfX}Fmyn%Sullq}tz|8DHeV1!LXw_xy??27X=0T=R#g$lY73ST@8Y`(7Ob(?FP&*h;+&NuWUxmB-G<D<A}6v=_oE?yU8X~7%8P|@`S0VvDMBSETXEay4*0OzShQBmBbU=b@)T0-dB;0kw<YLuctldO+S?)2Kz!npE|f@}S)kzVMc*I-}6qAg*<#jDI$v>!^aa>T4skn`kQhMvmM)Ve1yFco}>w{1D)*zNZLNA_E3AU&$i><xxw2i!V}iQTH^0{4pH!Uv*LZj9*b-Avk~q(2bTX^0zTDi=TmoAJ*B{*%R{N1TI=IbcOV?7UEwOu&W2z^iDfc?`UY3O%l2-A*0Xh?`y=VwK*?m7hd>xK8dOo8Y_yTqXgyOUteRS6$!}OG&kc0uC?VB^yB-;NA?g8zF66Bv3x*)0@gCK~x7VU|B#`puljB8JNRW3C$;&apedY4<AcskE3_QpU5PnpaEl7z3S?|;iqRy+Hd2{9MM@2(j+WMRbw+j0`OU2g!;v0N+ZfQ=QXcCM)(gRu}uW(l@Q+^a_EqWh(z(z!;>p{Jw7C-<s&dl(9;x*V1_uVt#;!N?o_v2RG180P^ZXcllxlkSLQLBk)FafZuCs9Hbs;n4n*l}XJ|7RiDT46U1<5^_|<>s&6J;Bb}Ol5PR`8aIa0RLhnog&=g84!9aH;88xA$WQ1cC><?UEAPm=s+h!q~8jdAjGx(ZAA>qYyaA%S~o%Zj_yu{FAJ*VU}?io5DOa)fS;5Nmy7Ju-v66fD`IB&EDRZ(N>Dg3MaZo@_DPb^0&3pu!|Wm-!}BahH>EEA|NpX+NeBs=L}A&8Z8i{sTCkHt2Cmf8_EpOGb`f<^R-u^hHayQEOLzY(RH$yM&dq=erY{K?-`1OV`l~7Nn>aOte}qaC_AN#%t+IYUA%>CYY8W_$Xtep&VeWsc!x4J-LB&zpb9k_F|bJK`+VN1<0yGgu3VdhlLI-)AuT*jNtLbK8KUsKT+;G&A_*?@o1o`B}o{m*@bus@;1PyOKb7$E^l+Dwh2)KV&gnuCo+`CE)85S5QkO}8|qdgpl_4!<il97?%r~btwahJg5FW74X}7ltV+S82j-~~K2E=1f!6rcVX@sLDe>7X>IUw{#kUN`e@O8^#@ZVo<Mm65%5TC_sBpMv!Ml4o?Aesbbe`??=#h!v?H#d$OR`?>6W4?R5sf77;(e*tw|KD@2rYX2a{cNC=TXx=v3rcD1?p^!K=ZoOtJvP40D{PYOuibwgrL~lMu=Z*;wg}cE+y7wg<lDz@U4nwqC1z6%q+X|0o2pVtznpUbA=G&4k)Xn%9#dNDx)HOX35EBsY2XYW>lL8+prCeR@MChECA6obO7<XdRtU1ZRrKxtP&IZVHJ8X63tC!V+QnnUD^`g(h}0h%X!Xp0~4%n^b3^SrtMbKu~DOp7sw9jY(!&#-$xI37w{65C(FOPlWUSUobA(Gd2=$O`NlwQK`6(m4H_TGE>U5{-ns8L8*Rd@#w;LPX1<dixrdG|d_awBPNbn|MB>28<AXH?!B+2`4rd^9-I5cq)eJo$&_*C?Csw5-u;lG@c-}E&`=Bj4Q$CzK!#&|_Upo>I!wsC)T2WUCNd5^yoRGYr5n7vA{}!8N@;{2;{`zOVlE?H{f1Yj>`I8BTQqJ?ay(gL>5Pio3&mX6uHFE&mRHuO>rq9Fbhlbb0>t!V!%>!vkCU+FeF@d8bgJHZNnw)gMsIZ&l4{CG!iA@34tRy3r>Xm_tr523SkEb2f<?Ez@_CNQvdTdVnCVf=<VDPxL{Jc}*0Tk%MA1iJRln`4Ou9uRmiVkg82<S?0NLSOV0|6`$k<%=)E;VIyV5)f5>r%oYJl$%jLVp>Sq#;2&8Pbl1ogn~)83?A2iHB;iL-`1)Y~dl{h>w54q8OprMW?A+rTy`$8j#KKo|bE>k*Ru`t|%k4A_1Tz0X2q2dwAZc;Hb(5Wq(r=nLqI-KDjax8YfB!(NzGkNWxFZfKgLJ)gFkdL`Bt2@i~%ct*DV9e^D{aK>AJf3M>pMsl=Hf-85>;hx*gr5vP|z4H%IHuKrTTz7Rq^o79zzSA>tARMbS(nqNDVn(^>)L{SWNB}_P;szL1%kKrnd9fwrS>2s=CY<pg*N<Ubw9Q+m{fC+sw4X~leoJ*-4S91a|7@9-(smO(%Er(iImA%ID3SQ|E5>OwgdQ0FOD?+p4)x3Gn)`>Z?x?N}8Yv;%$=O->hLt`1Fx<$E|<<OQ7h{3VpG8IXPj#U>UslXxp-e^Tlp93KnQi9zqx2)_CJWbhc%w(CO{)P5pc844=t!-fL@_}16w}Lj9II8IpU0fpLdTav?YC01j@DT`ry+MBbIR^k4w@tUD3*Y0%-f+ZWo#TE1HAraRT-j~p@Q2zDMm2OQZ6~K)KdektP-%UnF>&TbQ(<Y2CXFtF;o?`5nTda7F2n)wqNF;{rYM*#;ws%pZP_!+Qf-E=tCork4@ZpPqmP=WGiG^m(iRo}$eWU5fuq*j-dxYxMmjCZv?lk?LKbMAkgg*~b4r)MKOQbS5Er>unr@eE$ASQ2rNl!oA{07pqAoII55Ah5_M3qZYbOVXCw39%r7g!IJ&gJ=%J7{`oJ?3ht}l4A!Yz1ktE-3-hBzbCkrAVnYIVGWCgP=jDEMkza~-uvdRpbt(HWbJw_Lo#S0`A!;P2^2rs*p>qf@Io0+)5`!~{kT2j#>h&%t%!2Ij$gsJ0(hlPX2cf*^6~^W2jHm9O^xBX=r5v9VRQU!sun+AV<Oq4k}fxHf{m)%^%{px$obX1?`h#2i}yWaLfwr6C@6UU?>f)|s_hbmI&hQvltw?-xQ{V(o4XA^u+~yL~VsJaECM1T#p=WSNp41~ifeL*97%6k(!D%;K9ZQeIS*R9@VH=DfUQ#aEPDc0Vu@Mb(PsYAi5Qc}qxTES=D(p=mUaUhuJ&@kf--L?8YYvGYW~vHQx`<4fVZ5a;%&Tj@*?>=#X7q|ne_A*6c21r`rOno{IT(633m0f}~(u6CuE17}V$rP=4f1<clUAH}7&D^dj;+|EQ$n*kpBa1VjRoM(A=8yceAk$KZ4EuOC%z=a`30+5atXeJ6@3;D1S0!eGACoyl~L<(Cg9iXZImkouXgBwIMl;qQqh|R(r4V{q`GVW2qDqRSasN!=MWAq!HSmt-|0{WpQj;?WTI^@!9ATEd!c94Vu(;UiEbe(XEZA!(CZ)V<HhZsG%Smd8&^vJcn`Xf%wvgEo@HpGc@5S!79^-$jfZ;=o9)-`C%SS)!T*cPCq<7jgoN-`@CAX5Gr7d!YU#7x4%D#Yao5m+XlS^^#p2IB%*B{8Cs#G@I&LNeY<t`_YgFT!io7W6)jNF5ScRL4aFNRMR)3oD)QnQ@W*bONogFBoaS{z#SsrWu}A-qCR702?V^@XC7)bg@;zx*XTRsLMmK%Iq|TgH$g{oMkwBnt3w(tft5@NIEW&*oL$iodrWHdk-I8QxT8ADS6gEeQ^3mo=H+=cMVFeMeSuLc#M`4HB1a|8e!sRUdG~O-MRP4j{LY%77iyBEl!9Dgdb|LA({!A0JyYRdJDQN*Z${?&TySK!X7+6%sp>Kl>{1Z&d<_}Dd5<Ugzg$L&idNCa``z*eL>0_(8i>M?;qmdZa;_IybPK3e=kogGaO8=FH~NiV&25gad$UwswQXIM&X50A&I?!6*h?_l>0y9Z+<xM;|LM6wU2O)f$l4GDG^-u6!TdP_pxRqYwANE5{@EvTfNA8=MZ@D0GJhml`B8!5*oW|I@k*HnCoDf9NuI)!f-npIB5mAK^VIh837OxpU(-z#|m&P(u<WvScJsHHd5G5hOhwWNgzgz=$36KWh}9xZ|3a^*eog2@CgbuGP&eCwS08Y>P>x43c{LaJsJE+&%|7fY$Kr9TOFVbP5alKKo)(7TeT@wx|0P;jK~p*1u{=eM)rgD^&*Ij4FUY?%P5MS_iD+ywmH|fmWC}XCsnQ8O>u|vk)I~-RQ7#cZ_5Ml%R1MhB~PT_4hb`6$FpQgERIul<RtU)+RZ=1pfj)XN{W%gX6VAR3$P&Hj;(|vr~>qmZ0!#r#}4bf9BMd=D%cp>o{9%pj9qV(2QlL_$zW$WF6G_^7jf<EVv+MVfI%^%nT<Zj!uXWu%z!C>lQ}7qUyQ=+fdU$3a*w08?E8|->#9j(`5ntTd3g@AudU{A6{FBbwo;?1SAdXZ>?=D0Sm#m=$m2&+frrLC@$fY6X9`C4P)!EL(ucROq>AdZVMh#A?04NhBeSkBh65=U*?O|59ghJ=bF?TNiAUH1I3(Wj6r@8)neTr?hLjLo!xgIcp7W#*x<!yXHZP>S`89$XuqnpV^zNBtBnDWbJ{_oeUz>WW(`zqJak+A}1-vQ}1wDr`@glh;W@AQt=1Xy78b@Dv@Q*Z)`{oxSW^5w^!Ja%slZtCAJw4;7Nf@`@criQ9d(j7p8cu30fN{5THgXwu3)Q=<b3>}kye1MUk^~*JZ=M!A!$(3j_{Re)8u5lj(clYjYVOih72<5Y-_cEpMt&-0WmmA0(&%meNoKpMlwCO!b~%R;D&evTPLC|JT}9yw69{e3hzSeo@}2y35Q>g#8G(v5fhf@25b?=>*qV_1Xme6+G1+!{Q3D&)U{!OPj;#zQS_vU^5z4||Y>|g`?*H~;RxwVfoFm?^v1hW`1NBF$-TTP9;&euPjJcj^`CcZYXZKCUl~#`JA(7Fq9HPk(KRoL3U;S*%JfYl;I^Y4rukPTg^d?*p4MZ?u#(fGaQV#NiWb$9M3_&EcGc5@^SeO_DO_(PMH>uFh61k@WgJMHSDsR!4>Lr4UzJ3mUrLts)J2Op3v`Kuw2e-J!UPnd|!WIN&Jl;%wpSg}fF^OU0gW;yMR5D%@v2=iv5*w_6kU_V`m7&{!mqOD`MO&@O7}`J)r5;8HM)9a?E7U4IZ9ZGePlr%~vyirV3O+7Ps4nsJ_htY*|DF~QaRe<#bk9GlWTgt$G2*z5kZdFJB{c$pPl2gUyuOj52o-zlc({#_0@J9@Jb&@>^2exg8G446bPINz!H2R7&`9W$@^4J(89bv2Jq~+dKu(fq*-Bvbu?Jo0u_f{Vn*g6j!bZL492>&~B)p^@;w0<P>rrqh{&7Z<rfxcqEd8f5ZA7Fsjv=Ny!7IqZ@;X%bH}&sEIJ<yHF0m<TUrkf>(~Yx$K)Yh*rXu4Wu<gM)T@OK8@xrfHg2vrgPmoiJ8Cg(gUOCBy@0AyIq0BDloyPWL7)6_82}OG3WZ!!TP-GNr3LpJk)1fKQUnqcysbct>{}b?l2d(gT@h}JThvY197?GCAigC}B=+Q+Sw+qF{-5T9}wu#qAXB)quby#KH2xddr;_iNtQF@+EifI(+iG^}6j1gTtsvOIBGisKMszCAHyJIDyBP00|P{m@5a_uOe`JCef{z?Ltga(r1YA7uP$snYhjO&Wjm?@k#aH6R|EQIshCXjfw{o3(w1m=%t$9yP!&(4>NidE@@4t90GB3$o(CuGzG`bbFnSP3;1{P+p-@?B%jWc&14Ci_Cd3D%|DDU`uzD0)^!C}=K^l6o_Ph9XNHB1nW+hL7_Ne9*xJLIfDvuO@e6SlcOfAIo|7WSSQ<a|)^&%K7Xb>x$43qyN{0?SnJ~Of^k&HZ6pUX%Xnmd!tD7%AC++>p3D+ap)o9rz{XTY+)JM(3_W~bueUSDE&5QgD3<y`_SYD0icc3vOpd`nc+c`uj{tJn6&(JjFb?Gypqbxj}pFgU{1%C?@PKu*{I=HRz||}40CMkn(ni53|^P9Qd&ZG1;yEL<#JdB#o<CVq}>#OZ&ZH@V``@u|CjzTTan4UiEVvW2FSypk!ME`#bn_au1GTE#^EOLE(6oMOucQQe)Vo%R3(Xz5=9rHX|HsrIIrJqxKJpip_XD0@r|5TNiN^qDN<t);?r9V3LSb+C&jc4dY3cD%tw!}ZTB6nj&i9~&hv>qMcVJe4(!m$+n<8TAv!{ED6iN6!RgIMDF$Sq6}`eGdSb@hb6pQ;UC?CzB&p{AYKpRnA3q5E-Ni7%$d6D{L4(R#QS5SsJ$WF{0vVFch7qNxn}z6Eijvv;7r89VZRd7#+W|K(&?`1osAHWcV<PK+1=HlTAO{#Sb=`5l>088-kEU3@odZ*}hwKm<lC!h#Gu#1e2VK)7ly`VV2B9nS1<{iW{uZ*M>tg+HfkaT01<be&I~h8rDE@`e70&i+7T_;I_SFOutftBYB7{xn1cgM{9UQ(^-MDCj9nWm~gdX7@V!^i!V6|h^yLq)8qM|o93#H?^8L)9f9p(XPNFIHk-U)!HGKOJJ%<}e(k!Q;-Q&G0A8_r77HsU*`3*%<C(-uJwz##G`PTD9@NGEV?qWl3_*rfsSX*+Ke_4RRrU>|rXJ6ccp;DQuYS$Dla!7Q=$Oqx+7gv41s^3bx@FqwIpd;VBxsTfEEK|3JSbE{%3pO43Rq#OWRxusNJ;KgKd24@OLFA8`J8<=q0hH2j9pMvgd4m@#)@zC`WYKgTYw-j$z-&1E<Y8lq&^Q-Vep-!=5INs*%UM%oz0;5JSaBpnk?tU1N#T_2n1xjVkmi<Vmk~Fh;3QrdN;*)zBuEq$u`!Qs$pG?!05<mKNF|OVQT1fK)OPzqPcPa1(#VMEx1q14M6&22jQ`9uj4W3K)qn_kAeWOs~F|iHMVrv)pIY)5IL~3Z3eL3lr=fOY@HaOJIiEw@}HxDkg0<YaElx~;C4x(1Pxk3M#7o}iyF%Er{xF%Ghx#fHapn8HI)V1}q(dGb%Vt+5x)x8xF#S=kJNZG9`n?Hot9$t*GoD=hp`0FhE1l3q3{V$;Az6>9YpnGW@SQ(M28CO{Pw`44pdy@f1)~u`Otf@u|<lR!Q!1(@#;yY5)#=Qk5RN&9BGy7gZq5n1ndYT@eyLY9A9s+cxu?$nlg8u)J9qpMt61in8QbK7v?~r&RL#Usl7E=3-_C&KLnPHk9Pq8AhqlY6H!E?Wv-_UI>c@A=%CAF<3<bWFe4i%%iEuF;sw`Fdw>}Qi=F~*=8^QtHn>rIdCyt2taLVu#321$Ub+u%8^S6JAGAF?RWTZnv-dl_z`=Bdp%f!vUZj|k(<y+;C8jGDPsYGDj+z*q6j9f&>hMX4c>e;Q=&z&QtOwL%yKQYB91(9y88)&b|61`?cx{np`gf$N}t>v(Zf@4*kh1f4alE`CXhw3RaUVLJwT@`e{VVNB{TC0k3}^dEfKY$1%FQiS4)LFk~`@KFU5`!VJ|*qjOW{i&1$2Y8>IpqDgSqczT6$8;e19)!-Ztwa4Bzbr<Y?r!$s^@*OJLF2uZ%D%sWR=Z|=ty62RzH=kD{m2=@)}-*uMTvEMUc^aF=diLKhe#nH8B3;huO{G9^3pf+DdtJPqvK!6cX0QL{ayoSDH&{Qv&q@U6F3Q0qtxO&Cphg>O*?2TxNQZ)Mx&|d+?M-oqj^b%rJt!OJRtRLEXYx31L?89!lbsdNlQT$MNk%41(cIq;0$Js-lph=u|vw?cTc4c&+53z-}70)pSY4iPu8CwY1<S?;wk4T#BuKDCN-J@9=vGs74hTnAF<?PDP^Lw``{cY;{s2+HgVSt&wzON=Cg|!s0$e4s5IiWX7&?Ht)4@pzKLPn_R@_xZjf8jU!0h+zUSF9^$a5pDz6A~9wkzTyJk7LL>N)w0(=6{+nh7zv+3>%<@B%M`A;PUz9|QErpvu0g_AR|8`Pln%dX#{>_DOz9_r}ZbLb`!2)YRXVJHNk+KtInslX1)*5TO@JT}&u1K6K5go0{jhM!a!45H!Jdc0K}SXzFKEIZq=sJya9_nz<9x&yr`4k_)MXfZCHl}WlrX+YT^AqrR1G3VwMh(oazl~h8rNqdqKrzhI=16+1OOAtk=T~F{0k?U!I-)M2`i5UO|yo|VNAYr0Ldw20%wbY&r!;j2A^7O7?j(eOFhQA-|U4IgGQ6%W|W?#Re`zQoy;m)9oz5Q)xS3LxKgp9ue`v(x>dPK4ThH-}AFad;(U&n;K<OO@}(W5%UwqkH(*Fb}Kk9HFWqH`UzGBAY}ul&G<8qjxOCY9xE|3s{HOyZdiK|%1Ilr^Hp7x1juzk6c#`>`%{$zQe=H7xbsA<hN|myvJ4W{c|t1hD~{p7a|&@Q!LaR26&tag|i0mY%G;FMVD_DxqN+JQ9O-W)%@pZx(;SAp#1~{2vS{WlAZf$e4E8+h~OxX5e{;t!S|UkpZ;<j^b8lQ!R0?<S}PeT-8^%+<R{Rwe<1328(O1(m2<va7EKyuk|V+@}bZBeYgJHhHaT!ES0Cu%9ZcuG^M4mK1?6cX5{((f%<?^xu`hzG`8h#`(94x&x41bU2)o*Y#o`UjY;EewsddXSDr;n){24VQi}pn&<D^3lpz2I$b#~Z?<IG`rGZ~@7u>E2ZMu!;=I#aZYu~8*U`7U9%R|E?Gi1=6{<k4lwv+0_&(w__{;xJ`Gwy6lmvRqs`{J&(6JrVXRKoZ%RmS~D+BnCwouBfFrzxValNSk+yig^1nf4j~YmJVVYi8<jy&GNnW;^z-y9>C4v^sS@mw3pCWQKM!=Z^XTE?lrU*{(>ItwXIl<EgA;&!`@gd3@I)lc9pNLLyy_imJ&16;&t#Ihe_)21+L$4RA~}II9Z8fy#l!s-ICTlB6}Q4wj@QvoQfe(%5*-Xkt~+V5R`EFp#7%(m43)03nA_M3+kk$K_e3S=*=vh(r*?fJ04&Sh%DG5eF&}^oMOcSWrDL7s^NGQEVbXj*JKgO4YNXDJNE<s63)TLR3^D0;{^Ki<Dbnd}aMvnqza_i)RYeEiJV%E-H?DA=bui!rD1&b^QUGnIGT6^6V<VxY{qjDtm3&=h>WJu#2yjDVRJ)6NJ`PCJ%XIo4-GB+iTy~Z@buKH{?9Ib=#g$m^yyC752AqidInYf7P{B-il_Y0vk76@86vnJI&2y(SFv>7eCJQR;azk?tkrXJLSCbUH&T^Q@&UWZ;NK}D6J~S_JPucnLc>4#kG4eHrlldFZ(W9T^4@@V;QmtgtQ@PED{8<@!*zkdFFPjiuF<`Y46neE(Qkj>bC90Y`M2ik$QaVEZpndG4G;X@ZxanJzq_(Xbk1;ecjI*y^2t)*j&dkHCv~!7Ngii6DDE|=C|;*a1|JSp}nsAEv{ql>{VsKdR1ssZ`uCI+?u<;Y%P>=E2}AdI|&aG#sk$H28Lt&i@mU59uPYmuIG4P!=pjFw&<)Wf0&#`Y}M^%uj_lS)M~g?gI-v+S+lk7<I`g$Jf>x6!Y$jR*D$#9@9sUDlLXreg8sQ*bsqlh--^!G)on^Zh=LIvyhuhw<Re7ud(4w{EBlB0oRu2kvMFoKnj6SR1rPuvOfW)E9+_fKIX>4ip1kea7D#ZxroS&Mg>{8zn~&%0@r2={oGjM9ZMAKsBBOw>FdPtZFw#;SVWJOB24kxO2aQD1VR2X$hbe^NQk;;gNf6*z>e!7NKIa^Ti@>;)C?-8n^Oi4hMeCzZr^Bf_gqYq$$(mRl%?8De21}YfCosR!i4|$+R&2SWDBi?V!l53Bbz((QNJs`yDmBsJ^x}7iLzQq=goqNS>OdSUsUF6dCz?`p*kg(kN}E6$V3i5FWZ00gHTtYL$l<8>L;|t_h1jg^REgS1&00#r<i^GZ+N6aI<x*QGTG8tpR)yf@a(Q5ag@-}{Az{<pfIuXiOUFys`rMWwY;D%U+{ld$M$P`R5e*HL!5%~Kg+SgFGggZAaj7nklTf`B`qcK{cG6M#o4&K=?%bChTla1H*f+k{9M@xxb)VkHtd;6hMmozIJ7(qei>n_P%<dM=Dr`~Y)(rzn@4F`}V_nrCMrwcWmOa(2)CzabtP*L_`fC|lO)N8u=~65Ou%h^YAcU}@EXw9NfvN{$nUhMZl^W=wJQr3~QM=SR{inoI11uQ_V1O<V09CMn;Q|K;0Sf^Sg@XwRR3dtUNy+o9j%P!%XI+>TsXt@K@|9x2qj8pg`pagFG0xw0=@!>F#XOMldM|1@A;*K`;U<`;Q;bB@6oOHs85u!*76rMoUmYS1Ytyx}3J)BqSoIZE(DlG#i>({}!9>`x)(90nn+jsXA_&71l*k0d28|AmhsmElqA==oUH}mVCdZ~bjYKevs%MkX+C15@@MC47Rk6(jLrstOPFYnQ(Zezq%v?G&Pv)|rnTv=H5bVH_r~@;DnSnxdqw{w0SnJ_vI2GqZL;v&k)fp<qfTpxv_HVgMsdU31Sq1qB(Rmz{OW)%%-xKG!xoPHa_Oz*&y4<P!B-T2#+3cRqv%m9cyOy9vB6hjYy(uFxqAmU1r%Y#7KNa=FR>S0+I`-}QzgKg(SbCL4CMJzg+ZaQnS!nW5FbTvaHxd~nqz$Ps86+^75eyR|06~Hg8}M_#J8NnLD4`a?)9p9P7ukM}7=aQrE;DV4wR`*B9|DR%L14j2lRd0-R!hF40ki<aKmZ^blF36Nfk+;Pd8+*?GjLAo8gusiS-JGwHKU=hy+zT2OQ*mHMD`~>)KFGWdSb%ZBs-{WSwKYTh?Bt!xog@%ss#rEiXBpC`28j?X5b6<N=aN7y|Bn$MjQl@o^UhA{J;0AR0KG*P)4$Am~6R(K?P~cgXh57uGl9azB(9K6?)M^$7Ri#iVN}%(?+LZ=V`8hC_(iDgQU$QK5)IWE`u_=`~zkmgOUEPZtgT~g?t6`kkd{rkn4kG+1_YCHIgRaoKbli;{amF$AwIQSSXWoyxoD(UYiRBELSgmMq>uB<Mv`#Wxon;B)g}4A~AT$Xz3x#9<l>Ee6M<v=aYU66gH$!>}ae8Bh4J%8(as7G;-56(L{;aytQ7Bgr<2O=1BMN-DM%$agrE7TX`=T?1Kk5TG1%#X<%aQX@v!v0HzR%gFo%!qg{iM763tP0sWa3z9yVTF2Whi)fA9xt9M!bTLE=R@A6n4mN%yM;T)ui2(Z~QY^M{Mtf<S&7=V&AEJ1+YTg{&X!%Sb^1k8{LEIBo5w{Ih_qa2*4EDdCepaAbjWgD0pUrt&tT5|;UY6%vG;?Y`I>VUgljh^hV--Zz)*?V|*B#c{L=Z@EI`75<3_y27GPRKtuh^t@AliO(nM(LJbm{qmL-9sSd)Nkj)P43fpMlrH>H7ziKi72g@{AgDnsoiuttlXYs%o`X7l}$z!JINJA*@XrE_fTc44<xIZ9YHUPvg03NEb%=+2oWjm3s+y<itzsuR4Us&IdnpPYr*W+{+gl{;a}6ew08_=)kDy8l(=u*1yn6NxtS*V?^b${4=INX$yj?`zKDZ|_0$w*LY!#MW}3+1-JVe8;GPzoD}8B}vLI)Q0nCel-E8qRaiAL(!0n!+1NZYJ%nT<!AS&de4j@aMaIP$JByN?q!2I+Q=ZbL76@P86(0Q$G$iw{)c;)bC!GpFi3p(fe<-vXY%RTnMJHG!kNbJ|v;rT~&KBu-uYH}&#2qfDHVTC~-P*fjr8fT-1jUHWRgQhqYuFW9TCO4dHHyFz$CMxPnS-mjb4JCIuvprh;1-u`xp;ixiIr2Gq+44C(<zdRJCrZuJ9xrJSv<PyL;N8&92em;gwWde!inkSH!R^YL_`AqKpcrqgVUC6a#6hXS_<(OuGv87FdVYR4?1Bjsg;u|e_L_M8x&g4UZ~N2?)Ip}u(Ixh7&o86U%w-ShRfqCd;p3IqD^ZoO=8<TrKmR#gUw0S(5b*dq4vjW3tzPJ0ZwT;RSPV}q8Yw}NVU+b2djB$eJ95eR+-N7Dx3A{naWc-sSRAg1S9dNV3lAjv<Z8buh8gh`rjM9M-K5K+{47UCTx$OsKPPwp%LZ+<*(zkvQUp1MPmH+byO0DY_Z7=S*t*oO!bW{6h%5%LT(g*P7SbK<7UEex&((uAO@I}ng_3?_60zJ{M9or>>Ek{$k8-+>gfz%jlizYC;BtiwuEphgeIX2Ky>Sg__E@&nwG!`A5+yF)*%o9BbaF2;r@vJGaAkla?k7EGmWtj{T{e-<G8pNHqX>7<Zamf>C=A<6cn!sDfh)gvELH=aT@^aZKp{X0e5fFq9xrhl2cxSthQPvm2ujxXK?EkX6a@gBN$i}7S4&$gjI+TACC<g7D2XfiC~wlu@y#zxsd^pcyP1p%7wNE*1#%>jibF|Vw6Me!Xd*%;VF`jp1BDCB7kD~q<iQ0i>uV&tBGijokOetZqq-;2%{@0`Fq7o!lxSHD5>E-!*F5}aO7e~x{l8a{b+5quS*=Eh8C@>Oppc0CK<3Gi|H;`$WPrS&Wx6HAGmc8I;p0H4(Da8;T<SE*0DpeFrH=Z3-+?726|@V)bnJ6?n|!%94U{bVz?J2KvQ|yUlt8mOWkiFYENn5Fu5DbLEr}>_%_ilRve2|&8&*bsmCvQk^Bsazvqu;Aw?hDdTV4?!otnQpxx7aW!7c_^fbZ#dK^lDYowpQh^DJRK87VCIHW$S#E8o~0GK^0UaKC#+xPzw9<h8Z*|F4MQ(wjwh-3Hzpcy?72!vYF?7i4%PwB0+g*IA4Ou*U2XeOjyPV}1B|Zs(9k`U%mJw4GcG7VC*JVbw#iF`8jNley%mBpI36YQV&bL9*oFIjl(T$YF%)V~WU5!M8(+p4NAhlyR3wknr9BDx?3*x2A6ErS`$j0zwwNz91{gEY}e@uAv2IhpG>782WmsqhGJT$vWF%L4RP_S8*ZWc`%@I$W`Wdf%Ordz$-!DDF~m_=KU5<ENB@6g)7oRKwaU!XNpyb5!|r>3LXG7jB!tI8df%k>B2y8;r8Q+l`eom_%jQ*{9%2AS_;c0F)0tp2&X9l0{p*AvysRi<x!$>ew!wzo{YGnvLn%i%IL~bYW2C|>ShLmQvpn)k-^W_at&MPP6Bjde~DeVGwGDQTm#G+G3@>oO#r7;lWZkZcGiZinn%ynzK-B?1V-NpLmwrjZeEOA`hufZ$f%+-wiFyd(;3y&<}rg|5d&7ip~6$bMoKvhpR!U$Hx5b~^RPhXSZ*gO^~=ORopCgA0<5W$6R59U<HP@4m;0mjv0<R2LM{>F*2Df2T8qllBa0QnTp$4-ouIpSCIG+N2$d;{(}Yy{)*~DcFXRZVm@W%3A>~NN^r5*Oe@}woI)b*Y>R@M8po73l4DHSUJV{)bBorYT0{hS(Ef*Zwi3&!QY*#s0^RS9Y`ix%<2trLn9JR>F)|M*q#k*1qVk!JwINgH`@9)3Lc0))td$H5SZD;^+rYrSKO=zkP3R=Necw2FT-)oy>!de)@_~CORFuqSli`;}owuzA1aj0NkJ9aV6I!V&2TC&()r!X^NI<HCy3pz%QBa;9sOeJ<)bUsD8OfWAiYMFozJXj`dPb61m0w>(0lnE{iO{h+;CiJQ%^u-8-nqU;w1S|=NV3zbJXiT@nL7XS_)%$X$o>XNxS-U?PTwqW!VTZrtkp|9b7B<$5XXi2X_U-x_7hTtp=+eG0gWofl^NTQRQSL>&A^LYbL?eV745)+-{~>irfqWid)#wl5ZCHGzZamFK-gcloks8A-2W6ToSB*Ee3zE4(W+oa3kZvjKN^;%kz?o~VOUB%1zsVsJ35qrh!mH78PFAQQB<@`ob0HSbrUa+rI;6+e-5!7=(f$Yi)%bg};Iv5WLWm8??$%%BT$0ZfCMb6_%stT9pQkcn(|Ti`mj1LE!8odsojf4;g}tR{SA~+@8FTFTx@Oq)p!)XJil)6pB8U|JO%6%t@bUY9x!UUshvtOYW`?}<L&DmM&_R3lkUa10B^M2SUIkzJ2BFAr@C6yk-L;0o@dv0*6Gy)xO5+m*^u6->(dF(tzFvfat9uY6#<US#&OoBBnZ;H7146@a#ApM4F4L{ry2IxNY(%dtU8s;@&(q)o2P`=nYY!xSh;C<C+ce@V)<-v9HXl~xJVr0$XbM4o&*9o-1S@6kCUf12FeLrwusCHIU5N%M-I+y%o$6!@1okoI=!DAa01z9o?r)kBB7yRv1q4(@_;E!t_ZTY>jbTT<STZVLxH9%i2!g=E<>&oy7)8*$4R%ur3P`dfqDW=qMNqSmn{sK28VFogeOd4X%d`WMHQ)`6<*}(-$BYD#gMLr5hx~b(I?hV~5Bwog4K__+XzFle1mqZc_&>R-!d49PfxLY5soUw=tQ5Xp-GAHj-eabRg~Mh+TgHL5hiNQ;_z)AvgXcDR&|+y1g3*i29>NeJ$#4@aG8M##y{Ods?UsVdFhYXW1mQ7sXdh92)VM~xZS0dr0QBPbU*P2)UYYY*Si$OtxDK68Mi4=8`Ex9H(6MXfSyfFQzI#fBaLG8{2d%%ONFv;~#+kMMBT1&Ow`>pH>%QHJ>{5+((f#oEJ<5oO#R~3X`@tw)7-=!CEX{S;zU5?_1XDwGXw?qsMKeOhU8Z5(1l#k?>Uk?2^7&Q(OpljcdDorsXj<HOuZi+y7g<L$`VSnOn5g3ITd1ELGvq$YBQ7^V$I4JJOepAa0Lcl%sj>KdZE`hmc?4b?U)~A}7(?M{aJZ?WiR>A{kHmDm5BMGM@xzIHZJ6Y~SaS5kkXGBD6rG!*)OURXE=-%mEVq>2{dc#lwTMYy1K{{hIv>3dmd@@XVyqy*@8|B)F8hA+fMnSZBR5wE6=QMvcWLlW&xz~h>gySPI@Nn!-kqkRWpvKJk)L=t)m=I&noX3;t{HDZ+F{nN6vK_FcRy%Lwj@m)mV2d^n~SW98EqV6_T=$Hv{}a_%m|U@`PNN|`Fw{R5jy?WCkE5J%SD|W&~fxh&_l!W+_%x(J*vnpsjIL^@d&_<GpJ0B)Ab>uzH#@`Ni}w9+>~~K+n(?SE`)KbMJP+nJttzeKyd84Q@%nMH~PRU=_9V7X20xf|9O9w!ADQ2CJPhdPG`?vYZic85$I5$16a_RUlsaG5!JX%?-3=kEcl^-nITXjB6467AjkX+r;`zz5wy9{G>*oZwvMDB(1(GPuHeYlC#zaqv{GuJoYcdyvTl2z`k%47q>F|jW%vM|ktr{jqwP5tKRy*_39^P2Y+z&<4(>rm;(>m?MApgG3GLv80@U0oSi@BicPEu8j5TW<W0et6)m@tc&iP_jj5)&XXf=Ldu{j;X7w!}Uv9ENHzIvv11<blj-m_O#=(yTnTd<GQ-16`Rp23e19urMnKuCddyCh=V0dpoMXkm!1oI8i{58$xa4AMD5z8+LZHSfF=>TQw*xiGly28t(-D~7SX9--~P3L@(PJ)^C3(4w;mOu-<;;Wa4)^O=()auW}-i;x3AVY$E8m{37wpwQ01jj2j-%wt*F#8)B{PSg~P7GQ-!ogrBm?a12F_>G|?Q(emaE#{;?vgtqa2I{qK@C{z4QmhiIx8cZBDe=IHT$4v<eW(ARAhy>XJP92I-b}`vE*MV<FpLZfKv5jN5?&dM><|~xpMXGEr(b+J18c@i;U?(a9B$fjAlPt#U;SFJbHL0p!r;cF2FrMHMSH3QR`Cak7vns`BPf1oP%ZHaD!VNWG1?KnQsBOSEJUa!MSf8YKe~xveXmEX5}NKKLiMYQh(t5L2)-p5+N8{^!kr)j%z;(N_>vw;G$QJ>6N@T9?~6ynh)w?i>tl!DXrKSB2>o>GP*B)m(E5pW&by`^JzV5_2)CpGP60!moXmgXC(rp{OHo$x95)K|=COc%XtJ8BVQf`}x7I5%*+br-+IPY^PbTytL~<Lw9a=$n!`K1zEg5VVU#xPmPzyST-2`3%K(p2gEBVvr7fWPQ&(cr?t7E?TE`@_GrEh_xC359TwY<IrA!}Ym$p_|uuS(z4UL>bV(Qdrx>NPKSIvp~A%C(URwIh1KC1m}j*}t39zyiQ))P>|ebA!VqN^i;7xrg8Y_mK>9I9e~>)V_rCzC-*2)g8Z8vE0T<=}z&6)wG#r+<c%ke!3H0kER(LVm7~;_0e3sxl}FhNA*7aU?N3~>Tq?Zrm{1P*Yr8{0Y)YPwJx@>%Fhe*oZ{$$(%?1?VT#bOHX)qhDrw=x%E`lM6k-sj4%O5~@!`rB#GJpyl?<KQX(6#)i25TKdGU6kkcRam!^x-6S{Wq&1ho1;vj8dm3^@=ODB-zR&UpM0df<tnDyaItIYy}D<7Hmf74bdn%_~&&p4<=vOF|w&T@&c@!cDtdX2ZEeqp=BcocZlGf^UeF0WsqfMF{2GT~ZKiKcL!pwS{6M!E^-Jq%__h<Aps-vpdz4M<B()xk>vK)PR9wXTAakqck5_HRDy}^YMy?@xlR3BpQ0$gFr97KUYjBd;od$AuPEcvy!qi>#WEfD17Inz>I~b!b)R=ab{cs4qVB#z%Gnx7SyQycIy;28yxjF_li~_7TOMZc3IAR3TDDhqDR1Z4+!TJ1QemD8<~O1@d3_vyrk>Z<!pF4g3`bwBN+I113EJ*yu>Y*g_ZdY(qe6-!)cJ`(&(F)l-Fg!Bz?br*ax{zD%6rcp-xZR%e1=(=|+0iU1h^8WDP^-F#^>+#3X;M-S_L(#XTk1Wtf^FeQQ{r&x7GJb(}eL1hYCjuhPLdB*yqsjsBC)Jerz++$>RZ3dliy72Vcm_qJkBS)7WYk(6Lx;|IcskKr638gxS87Q+t~v&IIiKoa3C^E-JA%YoLzo)13pKU4xNPWxEBLsxHSiwr2YOj}<fs@5Y;Ap>&|>(NDDx~Nks0tV4h-JYr_#05EO&Z!vQ|2VqIVJMB&F))jOyJG!N_|kwTFDcon_6+u;6_;?D(~hAVasgtFj(!Dvdfr+FR98g}s&u$4zgGq^mii!o*8iK{NO8hL=(6HmZbT*m5whJ_TyW_l6bzuc0$x=;VAfgF-MF&7eP<0AH)ZT&$yl3)x-<nlAXjx+Nbf{AF<m!%wuMvy`r1cquYQ4XS1@j=mWcVG%tg>bYjaeae3RPSJ%IZG+i<PylYSS@6Jcs{5puD(z-XJ1w_$GpctB97rEGqDCaLFjUxQ!A(8DUDH*3$5NZi~YmL-k1F8zoN3B1QW@V|VJW1SNqnkxp>s}ev%IVb1_Ngxo3F>|=-J8XW^lCbv-d#XFvh96W%UbqXK10{mYUB+*{$#w9X+leJ;(W&Atz-dmr#T=6npl+HgFZ$jMZW$jN#bSTn03Pf=``A6ZtF&|{<#YK=?onD@%qKZNJYwV4$A;!KR0!QH0AmEuCyuuWpc>~~>RV-Z>r&P=-!0~WC6(iDhK$gIh8t(EFy0<D<#kqpN=&%@SX1rrF@8!Z4E@6j$)OQ%i~&}3x-33({rF!AS0&fIY~~Sx#EL$K9j#%mnFQWyzDK}=sXe=i`-p0tb!0<ddLT^^2ckqzqU+||N!H_QpkuE7ekk|=yfKs9pdAAUGz)F-3-E6QW42>HiK<B%uc<uxbPoF+{`49x=8-u*eH)Z3iA)pQuQi{68p3~pk&IT&iu`G#!FB(XW)4R~5paws;Q-CljYNaT&|?V~e$&4jSN}XL)@z(%#AMmfjT@_si~{5$@0~oA;*4TYJaKi359zxMlyJN{dD^8$!BnyoH+K!0qgDM`(<Pu)GXNaqAg}_F{;@P9<623;gT#{7XI0<5#PkbrzrKMxIJlktKltwSA*P}%)9M&j_Q5XR>n{a&SU>pUm?-<^#3pqQPvL=AH@O*^^n+XA0d3Zw$aY14uKLD2vI5ZO!GXtheQ80JXg{(RBsK8To1MQQd%RzS3NzYN8`vBN9^dLHz5BtuL5S%)3_|{OFjR;qV+<Mwd#iM46l$yDa6>2&7YowB*kdA^2N(h8KQA(xZYf!y(%l5*p~b)?PK>uQGXca-wTwubQ#t6Jakax^FpbyI?{xkwp#bOe_HNJo*{PDFgVm57xk-k}3`vHj|6vK|cPmrwpSwMq$9{_~73=k0F}>S8{j~i#p$hV)-V!HDaipR;Ol%yQ{U|Eoh7)EFt?z>{5Pm70-sVa_+~7r}UUp;yGRD#R&V#FktE{&X4j!O+h3o*PvtOn9EL0`C<EShx{XPgfw3FAe7db??y9=v{6$xfi<eAdQIpS)iL`Ut9qpOcygIE{~pv=JK8CzvZ)-Q1%I&(A?K`YoMkF4_0$2$2EQqLk*9-5CsC-H82@QOD?6*(CHd)qdvjZx@(SSPukn?^t&Auqvoa&O7qw67Q>G5CKuPd<>MJz||A%K}-G4fBVJXUh!t4*k(}BH8Z6c30CxE9cna0G`xu5jN~^Z8kWg^zIdBv0{yOaGRFwplO-dUnmf}%SZ{J%aZ~Y#&3!!eZ?m}tV$Qj`)w;Dz^(zJ3^Ir^UFZZ@{dfCoe^p#AdApt!PS1=e-LQz#34oq6Wt9GWJb2c<gfb|YUWxJq->45quWrkogtO>(Hmk1W6~U!0%APqRqQK5~yBgS%Nm<UB_E9nf@7|jIx>d!Vu;0f24eAG<`e1y|r&Ntumxif>sabOt-M2~r-IzOe_a!OMWUeri6H&#0L>}b1k$>cK?ujfhLAScdRW)R!B23nfy-nw0$6-k&7o1_|m^uS$Qq%K|j=bga*^cocZ_Y0&!DPcfXggALm=ZBYccTP$!f6F?hSc^^;mA6yI>f;T936%i(n-ZtzX;I9<SDz}JBA}+pHZ=B3ztqG-ob=&=1tb+_rA$Y>#c23ASsfFJ3wUEXT`Kzxqo{C6clIEbz^gIYwRzx+}>iLPO#8L%_JnQLoh9uIqiW|&t9_O2;wx4dXG3}2=l#weQ{Ptfs0{*1zdqpH3&=)Z3Vh^qIcEz8DQfS_*3JE+Tu7{>!a@Y^E*GO`W?p921jLbwV(ZeRjf*zMIQc{A9UOnc+mN{!lOcA(94aJ_Qho$K8D@dfr#}?J${c1p2>YG`u=P6pn-l{R{4)(P-AD&&<*A|HsE3os%OhJj?Nlb^9*GvcEERIto=ZiAzg7NH+oFN$dDo!ilWpTDO9m(D^QP#FZ2Zkb5Q<DP8JrCqpa<I`ty~7^htFH;&K_`Y1>IFVmegbBq=}^)U(Q<1TMUrwo$QUN_(o?K`R!7i_R9{44fyOcxpdIn~}No=`GV@`WQ21%^6g)D10Ro-ESRj{r#81Xo<7ZWQEk4G}=*Nvj7oAZ=UJlcsL|NyWzCx;FPMw={Vy0K>(wJjj*A4;!+&9!?vU3dQWmCfn&g$*bzFXzb<*iHwBARLy@xH-HVycbbehxhu*27vzFr>^jfOQ5qC}7=1?CteS!;9hThH+c8SF~O3?<vB<e$8m{2b!lA5+3`14~cAOKguh2xlEzD5HVP96o06mSg&7dk*D<cf9=X7Uh6Z2aX^X03*<kuWEX*o`z*Ay`zr-BYqphSW%vjB43%m>XB@r&ZNoU7x_;1xZopsv~z;%f=TV3TTMn-u$P~(GFb>QR8TdZ5E$A95lrvPUBdwxu;&)b8_JN4v~Q}MiB<EU&Nnr75yqFvGpb6!X6rea9@-8(UA+Mij!&5KMlEMinVD#Q3mtta@o&O=@*IO+7LEErji`o2Z9m(iWyX4QF7@|RS9ozT7(512?q$7x5*X|n&91;&<pWv<uv+S2jwD4=)3%xri2m#qmto;Nu|Q6>WZxiDSw4*d+9%gtMk+tk=JJ&+sBxnj6?`Z=)GCiUVw*FUSP&9&jq}Tp-EB_nc;TD#C_A=V-yJZRTxl=V-Dn@9=?u%94yx@UWAuTI4%l30?-@)vSHVGqJdVb`_p*R{E07aad`#C5v@Q&Ne*vK-v4hj<^R&2Qg1UI5etTuQ|!mRhnp4--e`gBPGa`_Z1JVNvg~7auE|2IfC9@G#iCrwOjc$Un%AwZyZw&d3<SbHV@%iHHBNd#^SATW=r83!D-g>@#^3b-LxjlIM?HMb<$OvvJ^_vpy24e|Pu!i~BfP}kghIO^bZ!+If-xLIU7#zk@2ZyT?Ud9W3NzL1^0OCie%p<3Ds}rgG>p$5*o4569Ks=_#@qGLV2i$xM{I3j5#Jg^wUCA6j1s?_r=t-1qFF_n<Xjym!=eWWY}nUm6F+Fpjf)_URMGMk1tB<<t>kNC4@!~-?2RIJbZmfu_7x}n6tA)9&EhinXa+;Wl7kU_*d7DBglvOtuflSiNI;vq#1e)5g?&~9Yf4V9XK#WrDQZ$nH8GB!!!^e?rXNXI2vIPD!!2|erm$ihV+U)#dEo{w9<D?{+d6~=g2?Z<u$TL~o-kT%<qNyHgk9DbYs*s2@5X7L2D;xkRyg0i%84X9vE1=W5)iw)WOnOi)q<u8DGT7pupP*r##$c6FvFIZg$<n7n{%{twN*w};0Wcvd=?UNIescD&5g!^d|BL61forXk_YHTx`MCQw7(kkU8COB>5SgCg$IM{61>meczQL27%rK#*|2A*5y1_6!m&>&+^7Sc+xg=w>=<q8LuI&&lPGtoSg7@;`UR-PPWw!OM9m<8L}rc%DXS@ZIoce!<Pbh-^SBvO{J`r2{GoF&pub*$7i*)X2fbpd<*e<MAYgv4=4hjrJ4)0J|E$fT{Jmx8I~7L<9<YTNzFV=Fvavmp=Qw~BF3NNKRirn}R-5OgBb7&UzvA1H#7|ff48KyyIOs77S&t}fxa_5ixR7;lr!VDn2>bkX*}fVWUM=losE!{haR{b75MtaNcL~t;%>~CuS@|Bm#rj+CFDPTFkm2-PS_tpcd8CsA>U?xKWZ^*RrVlTY%e%BA!oc7z8ZZJEjJEylL6A*uKr0G*erkUmFqV~Sma2bANC)(XujykMrk7(MfIm>uYvj=fBql%tGRmO67soIk0_MNP+Ozy~K^HCi+-(3jVp1;yTQ?RLQCNzlh+(uxayP>$S-WsZ)8NIjB`W=u%{xegs*VhxLlAZ4cby9YGNLEU7fP{;#+k9$il84kPko*(AMC&VWtL45lX{_InnyaFrH7`ILOr<J$ISgR0t8jWUj{QvdPESkQmGK9iCVMdDxRr|4ss_R86R_mxfCbS@KKqHFggzd<xNqY0931F9e#R%Jod843$!_Py{tbTbdXr^{;$n!Y`li*^KmJs2~@Z$_Fj)*E1j9Mc_|cbUsm4#zG-xKw7D2WqQ@$C5dxw<=vB}Q_txEUNmALQ7(`Us^#X{vga}|%m)ghgTOWth{ClozD0T$6K-KtAfR#aqLvEI)GbTq&Drkkg!PfdUAX*KE93)^k$WEpBB~epThL*cap-6kVR4BgzHP9WFr(scYpk03U1G5b^6ervAKm}d-_z1#~T4Vk}k@6I&l@=AAvPw-CH_x81U@LYwg24m91_erBzLePqNX!~T?|Br&>*f6(4}Y`8$#ey6X1Jnqa=rrHi@F20C7*6pp#O3%SUDvT!T7^fli5Ej`CwxJ0UH@-v)_$<K8ZSD!Y|v}kZoYe3Q@|0&S7>VqmD&|s1}>JheV{0X0go6wJQ`MZ^JFaf3Aag72oGxu?}t5wtJJs++p#cL}e&dMdo4so~n$m;(<$-te0&dS2uq<?;rAUsRN>76KW!SFk;ly*YFMtD|qSAwdWrYa)sUn4p_)@Ny7QSViB>N!h?LWS-YL#+UkV|5+ea(A*Ku)>AREY51EzoqLI`Om<b295>&Vu46&#tJD8@34!<g=w_~uY>Fn)7g{72l1i6P3q<Bkr@4$QOh^Z4L0iz5;<4wdl%**An?&6I+WuKSwPyTix(WQ~iuDbrG)%s4U5dBq<zk}3<(;SqMP0&z`O57Jh!~V{gV4Mj@vUQ_CJx1CM<i_9Ge5uC(e_w$&^AxuySGF8Xz7R?k+n=5^jef`JG{~w2lgo!<;{OEykULWFU!}W+7kZ*438E%He9V$8>;ztrRmOEAAg_#pwME9n2X<xe)Izoi2X{4bV*{Omuj-8!NbZbfrYbM&|K_1K`&w7)x?^iC{_>9EuO1~^5z<}SZoLc3uFCM<+vs9j>oqrEwuhMjeS1|=XVQ$i-mt6e67&%oSH1&ak9kfmNb9oIq9OxXaINA{%_+JLZDxhzhoA`^INtP6;8!|K3-?7MQvVaCXU|+MKw97_6C*UkwtzyB;`xb*v$>rVKS|ZbQs1@sJx0+FJV*72jlmX$>RTaoWoL<=Vt*8!G`RiCS3t4imPwT))fxU~AnS;6l<FxxBe-G*3wAN&BL0T#3Z|6A^KwwJf~qMcKAP|k#TF;A0M0v4t@!^zt8Hw$%{-X8fMUlh;7y}}yLL9EKIJ)_+QHD6wYKW@xRXVEqGRdjBE-etvgR--sOQsCZ=Dh1R=e0_9HB2iSirfLGA%#!B>QJ99%k#=|F2{&mL5b!KI2AdnMEX{RF=|{g_!J~)orj|S)Ub6CQ}m6XaPd(L-N{Rz$Ybzfr@1Z`KRHRH{(18L((&;tpm~e+f0*FhgM|UC9ZYVbUaakS`7#NvsR!Kjz$^_k(I%77=g3Qm`3<pw;0<igFam0{x~7_DBh-A3@Aj8&yp3IG^XbnGz$v=DuM?u0PM7Z0LL2*tPX(7jw%Mo-~bbqPOk!F&HnXzgK7L<!A~Imch<N{wDbRLb<=4$*BQ0rn<=Pkr32`7pG*T%G4+324GpEA%QF=OZIp)@8nmCihxAE>*b0cs2((`14-zVq(<tDqohNDhXFvflG3F0ukbI5fC}oH9C=L?R>eHvKo?tsm?RiR<FE>AvgF>C2xt>io)HSf=@4mTugIlU<7X(Tg{FBR~GUrj;(ttBGpY;}!>~>xRq$t`AVriVVZfGlNL`M!SEp>g$$_}wVBCK9O?=`|ZWT8?CQKlXIK?&)+VYOTv>IXI87uOF@k2|6!s0u+=>yZQXTA+Wg>grazP$4F928CSpuQp~s`ju(z7l{ruemXoPVP$VvH|WlV@k&fZ04WZoR2k&gMc<GRjsg)!i<g1q*ZlP>+hZ2HXdAVq2Z^e-%S$qIMSfPL-C6F`cs(&`69@&{W_QKU%Ugg40vV6FunQH$q3f(skZT`Ul?sQs0+0b?ecEG4q3nqRybUs0G$*IN8FUmjN_5kJ${(?PW(oUTmQQ!k+aLjO<b8_Hytf>#PrVY2A6mc2Cvxfi@u!Q92-oeLVEVN{G34H${ajkg(@ZnvcVva)MWFHn&*`Dl^k6u>Ui+bgDo<j;x1&_c>J&6dTbYOJ2<6KjBbz35MrA>=EKn0&78ca-R*Ox-;%A?<7zkiR!M`lBaLF?VoC09&azqve#Y|J7BGhS#V_cm&--?CvXVzo{+SZ%M{v(U%*b3{CJg;5q_`SNxQu?4#^kR!RZL{(AC<!4D=Jj|&f@yc2!@w>7zyqOp+c>V@t#MA=IA<7Qbn&v*4Ivc5R&0PPX2^`TXe=5BeIEETL0Q}y4_UKmKDX}9Pljb{pnO-NNc)O+Mvw;YT1?QTyFlgqkALW$$Gf5r9_6`JL~v610F$S1$aKv9g<)RD?)yXbJu(3h0xLV-%Hj$aG07h!NYKuJzceJFrL!GS)9YE1*lS`zB>>DI=Q;ts>%$_4hhw>iT)C{7<UZe_$x;h8(Cqi|iaK*vh)?}->|D~7kunfUkJ|q=lp_PY<iG^yM5y`M>^^pN=iv{oW)y7@3U-Ug2+W=0pC`iq1@>Svf$_IWN_7LQQUGm5EKsF%D8+)drmCyhn9=8OeX<!V%pB-*PU%e_ob7G@=NGkfS<sLPpzzLi<YH%NDHuO+|4JxJmIlB?MW4Q%mBO%Q_+vY4U-ck(fn>bJKQDlP5NZ7@A0+55ojP<%Uuer7cT*9+KHp<uAVV4&Pom57r3t~7aZCqctKusi5O#jyiOFra@8eX7QSDw0pyrTktnDRg=N*dG<6xsWtR)BqMDFRfhvZ<L-03>z5g~69vh@_}o?vshq>_{JtwZPu_2~%vd9EM$e~!MZ6O|uTXRLqW0UPgxf!|6B=s@MW7ahQvLiCMgR3COi|76t(l7l;@sqM50&?>cynu7wDbTxuzL`QLem21LrQ=t^25f$243YsiAgqP!)xOr0k*gVwn%&ZZ}xD1`*K9yZOp1k}FN)zxuBPT@ak>^rI$J0^X24F-YaF%!Sa(Kp}E%1hHidK+T1-X&~(pewlG=zzz`hr+O(FBALCYDmy3k?Ut_o&ZHV?25tq7_@iP2pzP)HOQZ-$S8m0qr9UO@$%oQL};uQ!%Q<i?Y)4uBBgxdzz0%kfYCh8j*Zcg3hD|T3Jp=m%6za6zE)@R&v;#_t7gZ(EVU(kqa(@PjGU<&SKJ)ov`;TpvM^>lfvYvqsU-SLnSiNmQ&}oaIeBs(JPRgjI+ls0J=iTyyJmBhOZ|`vim^$D3Q&*0J$lR#zQVRj6_O6qTcOPV!(nV%?DH{2v|9i$u=@E5Tn0BRejE_Epg^NAO0cS;R{X#@!TxX^}#*uWVdrQ3;M?Ez^;BYEzIikN<NA@Pm}C?AdVxyu=n10he7z{(s;%mIfDUAk&@xyhX4JhCwgPx;hTKHa`k#($UN!+@EACtKqTKuDW^<F&D~XYd>3%$BlblJO1r0byBR{wT~>P$Qkrx0AimjF0GR9gLEE&+?vNM+)K^?SuUHAuhTSLHpvp%VQcGAppODc*42Fg8+(ZxZs?nE8d+s6?%o+^(i^g0RHeFeo?S>jTa0(KCX;L&g5uPP+0K~X$1x67m6IdXF((K)Z?vQagp)4h0K11?wbO9RkLcJ0khg>3S0j7uQKrw6X5mr|fY=$nUEkl$oc2QP#Lz}VPmMmx}L^O&JO0SXBO3`De3$@$Qh;mCaP!(u8kWcXj0fmejS>~P0b3cr8!bzynDV|yjqk#Dm>THEo2DzEY(I;-X{%Puyv<&yDF7)v&7rD~a0{EiC$R`S}vRZlhK&WlvUEO<YC=fkF_myX|b~IBVo`-v9`~(mZPY@V!A4j>bXMvV#bP-Q~WG@&^v@naCb`vH{{1b}CWGl(<{WD+bQh~zVhj(I5K=aok2f{ASo0+`y)lvaw$6OnyJ!IDGcJmc_UK;!c`BZt5AbVVzQm{?IJiWRT8o>*K@Z)k*fF5t;cqQ^#I_HNREeAimUhbT&o^-ZruNp0s-WFiF0v6mp+~P`@J_rUaHu(g@LWiO?k_m1_WfGh?Wg!*ICR#kMEZ0-Bz&$flf(&weFtx(b2g2Z}WP#G&=)r^@HN$jnpDje|HIxElwppDW@%8e^-}sQ5K)DD%_H;c1gbYYVN_8vkj4=9*$>*8P1y3ygl{k#;g7>QP4;FHDJEeTyt-|7AiUg`hf}%Xd9h`GNhSs&$6WtvWhg2i8AFQ$gKey(|B3{wil93Kc@uCUI5DrEbf}cFIm3qZk<TKMw!Zl~|D?!9)vXCGbhSb}O)}4v_hIBi$EmjovB~JukzAF84+eT0S`_=sWOfut38JYJ>4xx#{c*(ArkvaXn=zAvYz_bwqygK9WbZ1B-Y|{ES_@Nk`y<cG#PbS%dO8-}z2EhBasW8*%zv5p^Y@yP(1V65nehPrP;eYM3NyZGo8w}Q6{hV_E*RYU?N9Ix9BP*n<L4D4ZKlC|00*<Qyi!IDBL?VdV;XbW@cU^-Li{pV9Gg~#zV;3Ve7V@RE;!OBdTxbS+Sjd9KsGlabBa2^*Tm6ZBp=_v>bi-s7a}Ih0>b2g6)-4-u46}GKD2~by6&5Cu<`NpksfNXxcVUO<*7_&SBHko%<c<|-ELaR1(_<V)u|7cb@D*YuMUUApPmBq57u;Vzw!-0`x$>afg0iUK@i^S^2$4k};jxLM#%hxk64DCf+pR#MDcx>OoN^5?&687a(xa)yfV1o&c=u>09O?jJgh9BiQ2j-Y%21kd-oOV>1Z#Z{L%I^KJrTSDoZr=$3aj$HtIt6y!%5w8)?w#hhCQ2dnh1>@@k%<IR$b6yi*&ob*EWjy;DS|%A0WgUhF*NBED1eWQqp<HXX*juB6r^V$JzIB1v*F7N*r`%$+xe$+~F>ryjNESTmh7|hLe&f?pb9PZKM&zSAZ;?3CpyxN(U5VxWo#qH4gaGRM@*D+AQ)yxlWvH>tu9V<a~vYsT?FtP;=_LZnyp;_^CTRndKg`!SfWhx}N2VWdsjH$3t&ynH3y`xfBu{{m@Y&k2NHdT%6s_q5U&su5IN3I<Gc!hD-%%a#y`pm#*iIAl&fF$p=G}EX!$$p)3mQGy_WfDN;tjPO2syD2j$4mHgrhPbgwA=~5HyHYm2C2cl!yzxVM!@4I6o?|I(i==c9Xj&_^DJfW0QN-2}15?iw-Nmo}<6fIM9AU*{>1?B@A437;59*xv*DqO}x5G0(o@NBL$5<D<8xHM^ZL-mtzUY8cE85@jzTNdX<UKr-0?!Hwtn0VCm-j)X(p9m0s^}akIDIwv_dXz#2#zqDPKl5}ou}A6I8B0Kpuk%_mHa6L{)w<~cEzrUdVFC^Y$3%nzXlyhWfU{fat;r#rt9!BqDPV=phJ{D6MR%p4GN+(>;6)^|MPtLkX2OIHWh^TOVZlWDH|EJ=%f|EIgR!~r$UwAO4iD$!$=LXKY&iIu(awreGT{+{<DuZefUt3}!C%F`F8P2mqMKd|gl?(O@#ti1JfN^)aomJ5nWjx7<Uj)R8S5!XvY24VEE*mN5i%w^Yl;?*#fHNHitte?Y>QI$Ewbo>4HHpHm*}FB4~LOODi#RBh>OxiC!7s)@VPfWONM2sMWOS+^k&S4oyQ+QGBG$hEEX?|gi2FdR{C>yW?t9kh!71WBOpMWSb&m7V3=T8!lxKyzXTZ33kP_bxX49N<N#I~7ZwGW;7DBTzC3efVr+gC5ji=)X<3?DHaHwRrwsKp&sY`HFd3CiPzpNBrosk-=fe@<$LUzKh4ohISMkbbydgCv@L=hcyA68;UtRSsZwI0QWAlKQH{C&H#qE6+>Q?1XHfs5JcypchB&1nvWL&I#?JZU&uL=kUONIkWCu1|A!UjTX@NZKq)w-e9P0AjC@!4=Z9Gl$qh5dT}UE(^PHS=xxx&sLY5RPhKTx>obhLTrL`S^<G#CX=sF!G_*L&M|1V__C{7WTudG2cy(xtq>sqjbZ2?9EfuR@QBMhovLJX9L0}Bk`eiVdw3tSMAPaAS?i}Tmn!9N&wZ{V_}aBkA#nBlgf?nQ&m(%{T*IQLYR4UNborLY<OsFByh)qFHoPAtD2SHVyKpr&&U80STr^tjLqghw%EE}y|1ReA5SX-iH4QkJHU8g!LW0|Yo<?RwA*y7n0d;F_HGr-wLsYL=!j53W5c;^x(q^H{&Axs9+@@w7Rs|s*!Uoa^RCLA*JjCATl`5rkZibkX9L3LgE2vM?rGJ<)5}aQymG4I|HpX5l9iPb5UOp-*lbv^u;HPc?r=71m3Hy2-V6H0152j^!=qz!yfEyj?*DXa$<9)9dM+nk|IL)ljR%%Y#L)0;JmA>aEe=)IrSDbkb=G`ND?LaE$O-DEvLj%zLC$SflQ(zOm~nNF2kG&V9BylyCu1Xlb4>Om9!pu3dplF>I$45+`79nA5;h+UjtCo^dpx~mmEFykR8_O`{mVcyQgX6437ZEUmJEyzPKAw*rUT>i(Qts_`FJF3bX+bY-sy0dqpAD8saST-l#GQExg#SPwl}911&~0)W5JW*agZ)SfFcMW63GaO5oLO2$BIw8-I=CaWz*%~uG#UAt(?oy@}^$@U*=pZ{n0v%V8DQ~V%8_h=~#Bd;uFE57nVB9#>b=K!O{6_Xf)Q5Z|k^tRf{Wo`An~R@8WL#E14TN9_{4jwGZ#ES_|o2W}V{3!kmsndW~?=+2~NvsF0!k(@y=BH4SkWt=pKd*KEmos%C7O`zvu7f1S@mJ`0a+@@~reB4a4gfFmz}r^BKjmS8CeKOPPsY<xBnHWnTj7N3pC<RnTpgA(ta?>xVtL*sYu@>;Dn@~ygWdGEOKRv}D1LaJqF2k}`{LQ#kWrhp_==&5YP&EAP~<Q)oG!cNj&l-M4n^nhT=&V&mO2@))bF`;JJcwlfQA`2QD4>lhUj|31W0jGvmg>{U|$ZV_JdedB^^~SQYD&9UTAG2|*VVzOA7Z;a}53k2hyH+2O+p4v`i@Z-(EH3Puu_dD7U6r$Okqxo%%6a(1pK;Yn-^gZ#tcdlq-qp``m0a~z)VwEhHY%nvUMeCY*Pd>j;*XJ+>-uWgKV`)#y>96}+1@X#YZ@wE>65W^n>i8nR{CT+<jg|T7w#G>^ZU@)v`o)=Gql2Yo4zWUZCUNc`=oq4{gv76dbRwa+7({?46UIbGhZL}qS_M??^v}oVIpGjEgskP?#cS3&(p)h`?<`HcWM7sIr&#S?{67xb+K5p>R3_pef;mxkdJ4)W7EX@mfpU3&+{QG=NWWE?5m#Mez!WtQtW2rW&T=z5wjK5uKJws;=5ikE27%k-B|h9tZMOwH(X8VoY%fvdhy=g#aOIW_^hkDDkgsWYJB9aPUNf%v8-LRA!@+D14Z#NxImF|H6FgF@sP>7<l%BblP-8j^^|0p3^d?M@v^_zrHKlg37yTx$3lb12tW5+TDno>vEhK=!TW3?6rckmHx@2D6L2;#B}NfQ=Y#RU1G$dT*+4L+Fp<ilJ&HiNh)5`xs)-4E5iAcpE->mkEE9Y-93Kw9!h{DM7LN|kguBFqM~CI;(ZPVA9m}V4VP@&rXlz*gzGrv&h7BT7V%kgtDXAdh(#J(A9S)Dz@|L(}jarF))%&(8L`%JK_hs9quEfo_?eup|-r4=j+$W*CWtsM0O*0Wqqf&*fiAF@}l2S4&E0}aagUPI{fC#yOsJLh>BvHiR1bT&r42cE?8d4OUq>~JZ$wgzP(W8i>m6U=(6Op9o1X5Xvq7<mXN2#okM5mH2U!lMdrCc-=n7e>MOlmL((TGrBKwuKeR8&xZ#DL@v(NILUOuCpRx{ySYWyBpNgyt9&4FE_kiZ+~FxTJJ}!%7Ker6iM5f=LOHKxj}dBO#y>42mXYq*B_5t#n8!9a5@bC6fY@F1(sc3dINjD1bg2A`urAl?$mNB}%z4f?3I=U{Y3AppcUcE14>_ij)Cp(4>=)P4vMsI${EtxTpr74@KvL$A|?W84`s_gii=c2M#A@Z6P*bAOaPb00%S^ATEeLm#9I;=aXUiTtJFZgOd*(A`_F1NdzLn!SV6QpkM=~03S*+7X*MJfDQ@{fFgj)N5+SOkIw}K6cY>(iBN!HQAPqovH>Ix9~4|ToJfq|@cGaoT|`JeM1VR(C`dk>fPk2QTs&NRShEmAcExH)51B61ywDowh*JFp5`7KT{d)_E*!ZTG9Hzh+A3$8Qqp@Kj@$prV^zhN>VKqHmP(0V;J=M-vBW}7f*3%-vQ&$pV1T9q2no*ZmF?SV8P0IwH4I``UVLNPPMab~>WQKSb8WAoynUN2_nlR~|6)hJRo^+0KxHg&ed<hkk>ebJZae>jIIfaSL%$Vs%y}DZ<K-h5DWI`kOobU;Mc%6m^9XmGZHh4^bY>k)Dh~si6yO`jZAY;Q!E*?C1;NZc72gn2Dp_uP!ffXQpHYXRx8SwHr7qye-WnGukg&@hefI*+)(UC!6#N*)s9RNi_m@$YNvXA}H56=3i^pPJ}hL~4(b=BiD3A41NV)V#JrE5`2m28nkDM}Z7{NqGKe!+k-K~}9mL?l~{zwO~*WNdJB+JX>a&IBBbCFA}&&Uy3kWH2Y*J~UwgN(hJ2*gVLHU;*KFYPPvrIGaA|)ASrnb}b$V9GeGtX<0`)Y|>*HpNac5y#AiKn9x)MUEc|<-I|s$lzi5{o$aNyCbWjXq<823>GjeVOMiXe?s(PJ++@SvJjTscEz~nk*6A+QcCGSvJZ2@gHY=wgBj0M_>GD;TJq=f{H1BnH)2vLsJX`8d7dd&A5ATet|J9C@&$yY7wf4TcKfX2J>iIUiUT>n=^|h~TMYP7{D<@M-GgY<2RjZ?>Q@NY%wx-{o_IF>6%Gk@jPgAV(X7Z}$bslb7y|1;o*`B7Vdyp|Jo9&(J7;iTj|F0cei}8k~d72Q{&tAxh`D=Zcy!Xwsz0b(CipGkitZ93N_WrLwJumYW-fqTiiu`@y-5!xOUHH@NQ)9H-*PZ3Dtzj1bd&aE$+mRcqYwew?$Y-v^-^{XqP21Z-mutz&*|@mB>-L(RWop|()`!;5d>=O&W@_gTzfkJpncc7|Ur=f7-d|a~)p@Tv?!#UDo<ga2`??~hT4UNO-oLDTG}P?V+~Z8uGBbqog;~p;oRt5%Y3Y5_tm`0ayRPLe@oI?N)_19WmS-$({6TDpzt*VQsbO6oXCdPmA~J3w<6Z4;(kkY?-j)>?+w7&*%(%IThtJy;Bb&B;(>mdmjjJ;Y4S$1hd%M5?c@b3&(ayLNKGV>yRTm9+b#1#$H7&VqE$>#Z2qi;`uUj?cv%bTH?nnILi*LM*`{OoD<;|-a-tGNmTKLytwOOiZcBfhPDRM%0*;PMk8t38irBp0a<-Mk%LENp-&zoFz_+muOy*%r&?H(^7^G$mbVm8aodfGV;v0jzo@qD%A%VT8BJ4hE3R~6OpDed@bIUyb^*`80!KK%{qx~Bf9bv|?QZmMSfuIgBvvJTyUgldZ$^`O-5Gn8$dX86u)E7X505!ddtl<kN1Pc&mp#<KHO-)MH|i<_s4SBPb|(!$lCo}FHuy_&i0{lrvkv+l&5uCSi0+n10cGTWg-&#ObWY|Gp`A1{<=P2z=$*H9rmsNdFo*4D3c8Fa>nTDYjzhtS<Y+xCSx6*5&wm7CFihPqMr?kpYmn&QuSwp8TQeVL(RDRR}B;k#CEd_~2?-=X5UHj)3XYUMgR>%Ydy*oJ6lr)H=9MMLFV)>30k)3&-^wVw95l=*+2w|EtG_074OiDy-;{4yTvY76o3SpOgE8Ly?Pw&$us)KflcU$fr-Dr?o<^v%dwSg+br<ZCKs-VRHV6*<4jXvk=<`!!25nK7T3SeUrgjERb>S*eQ8tFNWL@{kelo%pN%eBXNgZ11|Fy&6xo((ZRfTjgW@8JiJRaqWuA)riP<J~AU?9V7DpmW+uBWEFRqU-q|AL{aep^Fag%hC>t=#$bRf9VVp{L$Os@Br%dOq!f|J0)<dOAr-a|rYSNem}C`7@c|>D3@#VM1{NqHkPol8=7JkE9a4u1EOW^QB&n`ep<imcm|UQIm@d|bPJv011{D~mV$@Aa)Wy1~q&4WmX|y3(kT8URd{mGikqQ!t1t&>FL_!30Fd8nM&x8nncKKnD!ZaWFaUv<NN!KJE=0ZV{v0Uz=6%a)w{6ff(1{r9;L@GDKgir}l=nXUmX*5xT%t)wMu2Dh21__Z94Mx#Psc4|kBuo@xE)@#dN=ZbKrUS}lBBcukRUyM*7>fe|Atg`<JVcS*5QB>*lP*b<G$9#G2$VAj0f{cz<V15Kav~C~h{#}4L}Vg~OT}d?RxDXXN=mvMGo7x91IeM(tYl6^FwCK%GA%j?b6F7~VkKom26MS|=#VsBGEqoc8HpIAjA&LyQc9Mj3Zf92%jW_Fiiif%SWZGjQCV4t5D*mNL_-=0VL{1CN`sXUn3WKii%LjEYG8pTp#~OQz@&tPgoLD|Ngx>%3Jr)8kq##mn2ZIf*ic3#m57ugB3({Il7<r$la3B0(1eQ#NCyTWC3+FZMxz6o5E8PIP$qNXgEUcv$in4!CL|I`Ljw(Z*?_rdBtk+cG&jJd0%V0Elak>=p&=xM!3D|@)1+unQizod3bX>1Xi`!MMFk2UAE!X&q=W)PNl8ga$%K-0LHa16Kq87zDj><MWYP!=D;ZJ+iY7|QAdx~uD9J(y<`N<Ug1JN%C_twWibz5+O*L4_q@=8rXi`cnSP*cz=#4=G5R=~_NE0<kgG5wUpT=Sx87@W<f(<|>tik0_)F6sPL=`Ng6AU5~q7>!{BO{wm&PAs;olXa!)jlq|*h!v?-6+QbdYQP;><iDPWA%~J06y@554>M+O-l9q5@~;#w26yZZYwfL8cb9y$Y7GmWYPsq5@AV@hcx1u3mLUcMnon><bp;;BSMoRk}kYLM2LkI3>YkvnMr9H<V#Oh)yPn1>MZqqMlQEj+Ruf4{Cpm86f(m)kdn(~|Ef@nZ~1g0JkW6A{`)J9W3}rS8yP4valt;-#0EykVipXR5s^JaBBi7fMNt$*r7A*%N=Z^l7eXjhEcWSw)3mJFk!T;sUr%N8WrSf_#>XQvfyRrqW|<MuD+&|lf{79al4LRxouGIi0Wop5cmVn^OPpKWCOfv%gPi2t1Eb^la6FqfyTMI|gw1E;pfQs>EG!T*JenIHCxf8Eh9hZKx_Dz}0*+a-(B8EMP}p=BpLXhZ@GLSs5iTqhlASxLGTMD2Y&1`ImE8*1VBO-|3j9RIgbj_PCy74t84pZQV2PqAvJ3z)ASf&uDioN@scJA>5OpdDl@Av64txv(9?JvP2?d~REE+EKr~!*-`x*y)aPW_O=&*Pgil71*KFQJn3UpXLgg~?Dv3YPZ5=99LNeQ8-pn=I`ILI=c%!&w&rBJW=54<qwfD(y-zLF+DMmkm?l~g=E5D6X&><XI?m)$enG&VduB6O&Po758{O(Y_d=}1_xP=HDziB1Y}Nq!xO(s04EPJPxrmD4YE=>q10A-QC~B1I_^AU>#K6sbvV)Zp@uqb9nLNFwNiWJE&j0W4tkP6P>XKm|M<77vXL2p>-;qyAe)aDfd_@NjHyASNtO)c_Ju0S83bSQw=E_D#Ecb{*@K@Az|}BK8%hn(pG6_lme{rOTOZx3c`58gd`;G^>~m-*>K`7p?WoRj)p_RsOX#Xlj<+y-&MVvNa}t@hltb_xtUviF$wAe|xds@@_xu-FK=c@>#O>v32n_^Lb`l$7tL9#<DuQonq>>``Bnd(_K{j>se^;Th_eAe^C+BZP_{<GnHPxt~9ZX)A5;|o;8oJkdezy^JhJMBQDz|&6F5{R@!S-zxST9tv&Y^?HctorYWf8kqzmsA^-pabCLicE|7|ZVwoTZnWXk~L(5c1lV#Rq$$<=n1{nrm00sbnfB*nN07{}Ap+e~uf+3`oXb5o$KQ_45lCnX$leTy%beh{n>W6Iy2nL%_9RUePa!=KAEx>~5KZ~*wY?opqlgWWC!(Td5P^xBqfifNeiJwt?5_1rhfOF}aOVl4<?#VMzKOGzXv8})Q2r@TngMP~%VJib24CHJXg*%{ioFknX-SVQzSwM$}@R*w=*3uZxH%9iI+@Dj}Y;ZA`bGsn%9VTY`&|;UPgL)!!>Q9b^h4@&=i3nkWBv{*AD|7U`h1cLY8S+?2>mLa!N;_F+$twM%)4A8ILt2P;uw*ny_j?NmxE-@xxI|B<wleRp5U)I2GVO(-df}ju7XI6+BnV=l74%73a}lUP<X>fY_X9$D`>!XeOVD%qXC->E1h~@U5(<nV*qzuUShhV(?gDJH1Ane>26Hyr6b|=8Pl_+PWBYKJleHma9Og-c&=}hw#c)c3Be#idNEG3RsR53KVSg(e(?ZIHLojjIfHFUc%Djig{w}`iKL9JTEaXmnsI2NVvKI&dNBBc>Ww}wx&ZNl-G#VexVkIT5GQ~m%C%xA;4|N@H#+&?|Je7`s)26}y&(*enWd#y*r(ja$h9>-=-v?i;d^=$HC6*>sS}$Ks|BSo*r>63)%*T>&`ZxvELy9I0MOgH{4S3j-4wq@Cn<v8nhQ;U(2m5Y{CA1^a2TCa<3Wa(5Ft7!8blACokoH)j`_gXiZ>@n;F+8|%t8owXs1CrNtKW3$=rBA&%KYE`_Fn4KiLK%Y-q=s0Bh{Nc*IlLIUIUo^3lYsV1*JIU+55gz!gaDPrPTlq6GH(1?DWuL6!ATcqp@$9xU}WR1x-~R7L{#G>Au?&@Go#4(6^vAq6&QQOzVLsv}A#AsYf6&((SlTyd3kGj{N^1dcuS;PE@t$O<FpnL6?=He{8wPFuJfv*EGL9zav#YxE+<QO+4h;^)c7^X%Q)sDIO&%gd_#5U$%xYCQ=LvC|if2e#1JQ*@pZCFAhuom(w*nOxny=_Ui(;cGz@_*m}14UP;yQHu-@dIaNfDVNsk!)KsvZ1!hf$fdC309THs6-L}S!pIJ22@NLkk+FVBLv8F$~F1eIRkgf*xNiuaGN6rJLYp%6HDC&6C3|j&%zz`9}Zlr7kSwJQqZ5UULO|RrwTY8R{OCo4xgNS*Z19dwRJ25Mdv9t^W_*=8EXTEC;e0tPFd@CMx%O7cKdlv$0L#d<hX#B@<dvXJzt-rC(i=Xp)@8P&ue+DjZzKz!3k&+&#i0=}jcKheNg`JcG4K^g1FK%~8r=rj-=Yee)&Ane{nuy5xk;-LbC3&Ziy;xmho3L2esGY|orzl9QgBuUq$MBnIX2InmOBdEN5J4g@G*7Hx4zJCu3kWIj`3C-Q#-@&ME~J!A*SG>6A<en4R<$i&fNF?RTFOJV3!qRNdm7IgEBuc60S+ZXKW$J;41!IssFXpC!DQHTRegm|Bz{!1pk&9m^5pB4$U)ll;{Or)UL(&c$H9vnydz}QjUU>qsz)+@I;6||0M^fe;kYo`texA9s4o%nvuIInUP$ek8_8(W0kC(Jo$bS%Qw@hGsX_v0N!nmiv5wvH9AZ}E7N)#H<;ul%i;&ZkjGWS7*x%1@@*%s^%&;AMz?Av<trZ$jPgjbtsk08iz#Hwu(d$dmfl6F$n+(OC&od)=uw7Xk%lZY9viW?EG8bI5RJsQ^y56G5CNkV+%d$X2up3m4Yfw2H&kHjj{XheN=u@$(TRB|fv0CXuWy{W3K9&r`Y>t#3p28`l<wR&Gm2N(N5l_eE={j*T66hv(bPzOn$7`4>rPr+?Yn)bKmM@Qw9#HDYCfra<YtV~~Q=_g>L4a#7J=%;ijX{ztqb-@fJprYm%2UOu(eVcmDsS7&F}A^Ui!XxIJ&CQBvXR;+v<fTZ)Jlm`4FZfp!!>4Wd9>_s5aIvxH^W;gvnE9p>pzX>`gZ=65k<>YsD^Hs5QwRcTtdf8C%YUOEFKoS|52d}<S{(7u(oDSni9J~6P*8{5BK2bty}!WW<EwcjD~O^*|{2W5fW|-?*{M}c$4@PSd$ElpzyetlA)6wWXzybCE73RQ1MOuW7l`^5$}}(ung^TcO+Ish!yGF?1(^@f8L80{H8Ltmc6ekCoC=3uv((!3?~EpF{$Q)Oa}V$^#j}3AL&O<VLxgVz>g@x;A{L5Q9Taz0YFzp0Et?75Fm>rpa3$|$dM~R$&@q@MF(~<_m9pul#2;~+!3_|hY<v)7J^|E^h6vqX0;ZgQZ4r96_TuGM%YKbiasBOj6Tqux6Fp4HE9l&+m5L)7fL%*YLnMHjQnG}X2EhmfeUT^8WpBSwfHpSeJU?Tw63T0;g^W(J3%w$1pn$ey=R68?)k(Uv5Ry>_$m&XDS1U0K1)&jre11hXBxQ&JuS~&wvuv{KLg`54hLRXN<azt@nPAY%f~@Aib)`GQ4|Y?%*5#lEWu{Um!QFmDxmu45VM9C2)p2ws@Qxhxd-nvE8Kbu&`r-+EEnEg6sCo(UY|3}|A#S#3F45|ynPje-Oj83T`6^^jCjAiS<(fwe1TmHc1)(IEP(Fwn>4}75sgL-Fk3$o?G5<tiM7uZ%IB>s$`W?HM@h}CV3vwt=eQOzhW$<<a^l4f9hO;-@$b?GgZ_2IasmB>=~eR&=T2yA$)Kwka%s&{4`82|Y!>s0oI)rwR<8Fg3en;WR9|BF1pNh5mIvCESP-z#ocYHsipNahGR?+EdK^6Ufn<8r$7&yiUg5CA^&q-R)54C-8IE8~)?HNGwp|i)e%4)YJ=6toMo;$sh)_Im$}$+SzGH=n3b+F=nRTrCE=k;=WrQqMe5phLdn5&7yfW{B4O}4&pC~DY@=0yqLZ)Hq)Tl1YR>>t|c-cz?kqhg0JO|!G;zg^frGp;`57vZlDEHZLDTXCkdz49nQ@N$cEQEC`H%VXQw*BP5U=``=V2Z$2Eg9nXK?zd}Ha-S8U}NAi6(u$GRGgSw35=k>gZ)kj=hW=<rRHlzewh-saRO=`4o1^^0dV4H?~MWOf15)-MaR^xvZliXG^6wT<Sg)^jI>*oTwV#d6Hoj$SX9-4mu7;RRa5{_K4#pnea5*gN;tJD2AAj7>GYeUIt?A#`>G5#D(V9pXH`!fe_v-R;xz&j;wZS0n1o2e>|p7xw;U@8+5Q8FEK7_ILVX6>BK&~~6K}fXinvFrVE1L2U0fvq$kmSkca^gwk^ZSH6>G?@%VuqmpmurH*HkmGG11x6`Fh>_;_DRW-c68-WU>H>;kP*fiqPzJE?u^o{xZ)@-#GWfL9lFn)1GHIqjTx6X|M6Imrq)7!{2iSF$beUB@Qz6Hrx!b$r84^jmcXsG6LIC^NZPm>f;W3P7t!kN}j9vgZ3vR+8oHR^z(BBxFJ#>o*Jo03V{QV)rbs52w8f2b&2f3<?4y7J~|3-M@k~IpK^Wyn=JZom9YJW=g2xdiwSTjv*ZFg3_%HMl1Kuc4Ny(u-$&xb?W*H(_A2fzHV2P#%cKY{WZ6!s?&Bw|{zy9|r`XwM5FwpSMof>f<tmDiL9`1X%RL6|su5C~A$kJB(czVYk^egVVD~zWED!59HWBe#Aa|{4!28bJXaOj&fhHaPD|ME2L+faam%ysAVsT6aZ7h?ZtXPULg@U|{(fz^x5s^nD5jDZNfCKpOGyP6?a`!0VUgvW{+t6)DE_uY{o648kz9%~y#%~T{V;n-Kb-y`ht@w&YW!9s$?%K*uozA3nC22N1j`xdc2mM&*t44g=H^F1NF%d%5DogIkjQgAQA}4?{bjL9r3}Fh*kP2dD?r&=8AG;3Gopphz`%YDn`*}I<cML;?K51}JE~c-bu#c%s3&=ao1Zvp)ch3JycB0&`-x6kKhW$bYZdEs@Nx9Bx(q*s@s+%{^Y{O;f`=z`5S)fb}Hce?%g8oa=<wwP@<zias#oMFg^dvlJL=yCn0-<(djmyHA;=1`2vEZ7czES7LhTX|c`D;W$Q>ZlR7sspdUccnjTHXqDp64|Udmwg~C%4hno{n<N&AMhNR%0VVhKuM`QPTXP<6y~TT$ck^B8ua+BElHm=UNQ9K#7C$=kSWEbz{JGI?7btz0V@%6A%&ST3k2;RjtSCRH`K#rm=mFnmM9Xa$=!g^HZA}fsc^ymWP?AJOC#Epcu@(#sB!51ug2j_{Rn<Wk}|FRn{k9gn;Eec%TSv(Z+|hkS{&oHLRAC(?C<($~AxbAFeC7pqPxdQ@l+0{6Y&GsZOiC35*ENnRTjftBVdhG<p63evG<NJ)4U(96mJ6YmB2)1X{<flY9Yx<7|RGaxy?<9x2SCq|2V(U0V1YSwJjvz%LX5)O?~wr%wb<l_mq-zPI6=1o#TR?xw70&~%AjJwfWto}1NXwzhebyN_(x#I5W=yWTn=0=OMp$tt<W(Z(Wo-~w!nYehmP$yK)Sm}926eb8f1kg@Bawp<f+!sOfGW!&GJ9R!aBzmE%XxQOMXPi0CbeaN)^2t;W-2<nk(BqfRYLW}uhw&rHV0M9PqHVz1cDxp&KxT$&44v8iZvKW+Z7F2`*!^B&;iOcZD;XM$9l*XTLK^-j&Z7f?;kO{Ge{vUQgb(9tmOV&&gQH1nqgP)y|_UszBT=S=ayib$P1d#l}4$iyXa1WwJG26=TPbgr&8Ez(qoz9IcdZ&E~+=BhYGgWC&h0<VR?d#SF^g4CsH6w&PvoJ4L2%5Le`BnQc*$OC5=|%o5xi(Tx2rriG#O;<`?z%w^gV2k5!D+Y6uoxW@mIermV}PS(n?@>ClH7N@4nm?gAt1;UmQ8%eLfoTAqy8Mi6=iGJo!q1-R2W5eL*b;xH<OO0oH?c9yc#hEQvQLiPd6A)HzsO}k>*Z1lEAl{|A+EwaOG|6stboji{8BcSwE$77)iG_#>)`rWb&kdUA<XMa`4)Vd>}&_B(!bl?hp6}(MX(q2WPH)0L-D#92L#ebtPK841PmJ$G8!a<uPJOy&Zu=1Aw23%sbhnChA<p1TD9na7CVUS3yA4g%j$YUf2|_$)PBk44KCt3k{N`rhcT1wrwZmLW-;$T;Esl@3)-57lp7(gVn2J(~!2n)PB?g>onG5^^21>1nkS7B&V+jyz>=+j!5~m!4NH76|b?7Wo4i2#ikIIl@*k*m)?ySlRv6j+w7X&#(#`~U|CkFW^HZAN^f@~vww2&Zc76U*DaB3Msp7}>Z~kUNG&iw2Z+Z~w!{oI$B7C<>)g92k+a{b9)JBvWb>X!s5;BnISYPJsBx~Qc{l{&)LSnS1EOD>uZLqN4Ibo<rx|OGfze9>BT;}O^^2F9Oy(`v=6tJcp$&6L5nJGt7GVy}M-~*;w~~tO1Ymmhk~DMj$k0wrK){j$<Q9vSXW=KS$-c+C6I%q}+9Y^`NBCp;rgc<;U-0|aQKZ5F@+8H+7b{_H7-@u@!Omdz!R!peg7BIzjaUVR{vxy%A=P>}ILOuwn|6xmx#8g)cF~N^y(Fof$brAsL0pW$Amhm8c#(0jgk$8TdI1$R`ShL|NlKF3Wob1^g+v~S2z&|TFAj~OHDkujmUB^WNleL(>2<)d@8uaZ?Dq@Ro!>K$Tp;b05%Vtt!qNl}pui=b{=>v_B5pM%)vjC+JW@raOOw|{i+q#X+uh16|C+(R=xvlUxgP<Pt`>FBG%zrM9#;Y9(PRd5=;zH!6v}Mdy&%%K+5d+0P2h856@k788(mlG*0*YUq3c-f{@-#Dty;hd{gD`KNKWqSuI2)mK~isC=sITVQPeZa1U2TMu!uP?lJIC2j>CQ=D--gf^#Gb9Y9}CMw_#{hA(yrprmW!tDutXY$VRsSaFW}u_s04fA{P)E)@&+=h)4Z_h2!$BZezlbRd!xoF^a2d_s^_PgoK1%Y)nH5l|o2EoCdH-BAP}rrwKCCu8tzTJoO-EJNr4h*BH>;oXJ5>PP9x&Xh+4I3Y4&3CqpvEAT^Sfq8do|8VQxfhcSP7JiClnU{p3mAzFNC|LJX&!~}L?T8GhFU+kE8!%{T;)j|4<2&U#5NG6(D1`lFCfy%J33z_3wg8_PzVHlzAf78wL95R&dL3V;&rL=`h1&K7E3t%bBS!BXhpSN#kY23A4kKyp|x<fG;UDmp8nn~Z(2;SjNXj&&I?_JMrpkXlzIr+7&NjUb~PE#eJ=q%u8H=2(B1j$gdlU$qaaJ!~N3BzYj3Xa;`f|_gq>cHE;3VLbOCWK6Bk!wfE!a1t#m_R+DGJP*~w<;^?dsLhd0qpFRIPPVQl`tvrA+-qMg*{}}#s}nDe=JNy;Af2_7<CO?xC>fmzZ{M5M%T--<Z=4c_P|+L)gRSOz9paxk^PJqS>mwVEN8}?<Cm<>6w58r9T7bRs*A=XbMsH-esijY?8nKYgma?RqtHsZAhKDX)ad1UL~~QVMY@MO;sLdAU&3v93?eiFS#!9s1Js#($m@PqgC<8NXgJ(_?r=pTEg?Jh80z($xf_2cF^!VLAx7_9LeTL|Lx?$ToqUGL1c*fv#^;Ymr^%ZgzUC}cN{3Xhe$pX%bbgyp@?X)C!x#gUiXZ)pDv&T2r%Mav*-ofDL2X`3;NYMQi<+rTv~Nx_7>Y@le9Pzzw{X2ZQ?~`rvs%p-Y)!)s?A?J;#n^Zs91wxYz?^z0=-VUl#!IOPV+T5h2v|Zvnx|SB_pXhC?Ft9+X%o1HGjP*x)0G+@YMG2Z_lx=Ko+V^bLLq^;%;7f?k_d7W34;WWAjc9CwDUxD(sGz^jQ4hFyss}<!hr!)9xA93!qj*qJ}lQiIu9{DaZ_56p<>lG_C_vwDBlFgl!cC%fssVMOS!>9ljtdLK7Jq9Fbv97wUbN@90^zht-IQlncKTV+GEEDs>tstMf<_(Cd=M2Uu-_cO*u8O48nT1+K?Mo06^4KR<5qKaz&5DEEoa4<;lD}CA0YVTz0Qu>@C7HKLSKt$)aY%^o#vh3wzXst`R{=1ibD}#A<YE6_*H_u@+bvC}Lr{Wtb8Mc*?y(eLWiDSBkkLr4O^-vQ3-3Hc@X%4L0?aeMFx7GbtEMf|4`^r$F7{lpYL49}oypD80-wVTCgQgYP|g_?P6|k{PP=3^eJ7WJ9E%ko*pfSa89ZlSu;KlnMD>A*_yU1Ph^=lhNbZV-J|>AIOnAEn~R(N;Qf?>p`>>wtdmd%<W!E0$7+fp4$*-E~Lcr9;S2Bw{KXF_C1V}M#b2=MhP<@(XFVlu3@6ou{8NwVL_$ry*oA6Ks)bgVsm791M!AT|KyPmSQtoKfDY3Rk!*79=ga)4Fkl<HnuEcAK!i;ye(O>Cs^OLWs3qw)HGLU%_(?$QP9UX#&wghX%pXY67pe#<Z`mJHriL<7P()mbbt<~tm`|o&pzZ@8ovBqfC7Tq+E^@~w{Vi)qUW;APb03ElJ+C1k{}Rc?`;Nb*X`!xP+Z>QxJkcN=Bl`sMIS=h&kem&rtirLAV9%gQBs;%=PcL76G4HOltpPIS1)nW8KV#yNQIfLOTH7X+g(=vyOu1<@uxXbm*UPvyFFYf52$gUM4IdLyHbpbbbHMa=EyM%2=->rtR4Q%5w0nZIBnHW43|Cl<T|2SWrCwQwA5nuKAT#h0N<AE{K}4v#6bPRU&WQ%j@yYRvg0h4&Q(PR%iV73A(99QYZHP)T^jDt0S3h_4q}JT)pz<}<6S@NXPuU}TLsk~j>P%p0QsaAMHD%whI=Ae<&H0Hm^EDRT5jA;^^ck_OfBa*#V9|SiH+rV1X?WM&dmn@<uG+|uG=|~Mu`mNIg^2iKAevL_<B9K49RE3@t@zh}Tee_;cWIaqB(Y4nz{+|ei3*^-+J2rFYBBjR^pFfT;mq6;@GB(@L|W<HZ*R^-xz3KPe68qnn+h(|W^Z*HFQF_zByi`PW&}wPPDh@PeilXI0vcLBSXsviesS74{{zEq*ItfzVT@a$vHY8P=%|Mp#9J)i)_m@w6=a((e8y{J`Ao_dPP~@YBcClj?BT~OD}30#sevF;UAkT8cx+Oik2LogqYgly#jameM%i#qmXB4e0{ze{hn5XHSN+*rYZQ?UF#o@fxRWxpXf%+j`yU`r#yfI6;OJ+=CiusRW1<T9Jqw-(1LQ)F2K(3RKNr@V7zd3vP|N9Tmdku%e_IwV66r}*FshDBeTc>)9|-XBfR|1D-W)7ARXt#f^d<$k>+?j{sXvLr8~6j;5mc9J_7o98gOF*HyQ28O^6Ol;EJ>||3S%_}C^t|$O_zE_@39T>SYj||BF$k{lHQ!w^~F2MUjalrw&hlLIx?V;X&W~4cj%dXKCTq|*Jg~EC=eX*)Nb>{Oc<}zC4J1>>^Z(sK?c8#0^{u*ST}s0BfM50ILc$2`L4umKz*qAQQ3#S+fo^_k`L1MC}U!n_lbfQT=2Z)bsv*CImbM1F{A@3H~~npO|0v>kFp;xECaP9>$)8W$iAlzrmF(6qSpg80&Dpc4}9)h8op-xLKj`4_y!Kp*BH`h+AIP$@D>^8w38~9<(wQAXkWh_G!L<@)kS72BQTJB_gMEO>}aOZqj!;TFpX}A|9K~=0Kp_Z7=`|ueJ`?(Kw)2Xo7Xk>T45~j(wY;s9$i5@;XgkHV5rAifhgh`Yju6J2|T=Og)-s55VHVA%dJ8%k8u|zzq5f-D4|S-&z!P%<{N7;A8m~X=>_G{PI^VUbZoH%$OA+4B9)UE703Doe1TTgdoQj-Zyk|iiO1K*-&%K@sTYX61Wn<-2kJkfpiSs#AcDT%@QoH6F)WZZ;tu9@%mo2%>spH0`T?F>N*nzXCMq`gD%aJ0I5xbiU*Lla^A00nuUHR3a(I+NJf01v-M<Amr103RH{inaFX&u`)NP|dI6p*b5!XCy4p12zJ7QRYC=qpTtEid*zl0|N!LLX)=rj#k2?HVcV652YHTIRM8N?;|naQNzAh;zwUQ4HV^Q;av_yhNhtm=dL6nxsZHGYGuyFp;mlFQC{q$XFyE`P(4G0w#@>sl|6!f2^s;1cGRhF;}f7opS7IK?kqEM$PRR#Z|?oFxRFqe46zG|Jlg(U$D}VpmC*TM2?Il}WH7?Pi>-k*t7Q(4HNHGOy#Y<N{mN-0;a5a}oDL*d35Q89DEt8gtpJe*g+4s-GYRigE_}y^1jEUfUS#Y};!Gsl)1eCeqjzwnJ>BIO9J?gC#WeqqW^hqyk}v=fYw&U?*r|cdpZ>%>0!R@yJ_gT=NttfGW@rAhGp{-BU1RdK>7nz={IHc?`l*5COzCBv22As_pU_VfVV>(Su3TwNfFe1N-Vh%f`9as33NF*>|l&r{>EC*Vw0KNCBz;#uaUs#4_QYm9Q)|gF0sTLh9o{uyL%OGkHt3X|{{Q!;oP(y61HW=HX+VKh#{nwyI@;qkK8act@V*V)LL>8n*Pd|D;{ny*{Cmlg|>8jOIraGnGO2DjLW4y%UMH@*8mQxS8XFSF)4NcJ|)LWh6^QZZ_FwRNHO(B1=K)oT{ZT=U6v!I}H}MoI=hmB4-k<NSIw`Jl*|I$c{Ahl-)-8Eu37#W4AT{ELb|u_)bzDOCkrbaam|$mQ#q*Qf2t1VO9F0_othxBf_~xWW}H#`%Bty4GlyRBfaORo)~aDU)o*=M^Ir_sOPsu+q8vjfTI?*86eo$Dw%&K-yID)@0VuQ`;w7xOy;f*><*%&^b@@Ys!1J`LDUp2TEAv-FqSpUJ8B_$G`EDWtLh3h5O)$FM-&@SgBM08FmKE7E86sW8D6`#&(l_<m;aZBQPJ2tGa-Z%w7M;n2fbLJ@V9&3kF6pbhZHwnc|&>zIaU$)R7kXCi5@rO(kL~N@bX~l2?LR4TO+HpDW#}Y-J3IBVr+4J!neM8zr|-Pn*<7nREhXP73eFtNz*PfBFr}3Jba_oNb(Ww{3Xe>(~G0LXd_Vgj<ISwasz}G*1AQO=WKw5tt4eq5g)mYxL|^R@FW9=NZ2d)iO*{F-R1XRR8;?kY})6i{sdy=jTrs#jq!M@v_~a|EwjEUd185UqN>f3DwQn@1*YKo4`%ThYZ^gI&|nNkSFHy$6w2}fI;@G7)H|_JMuEjPJ3F8y|9w-j2QcIv4l;k;#CzCcC2LSV9Clk^V}n8V0EhPNJFYai)QB&_^W2&lH_<y}>A!JHh@+$A>!d0=SvvnZ`><_38t#zzj~GkT5|UVta&<jM;7}txX*6m2Fc-$rk8v#xBZXo0wga1T%qL94Ii*0ru~*W1(wCYbNx>o#?TJG<x|oBq)?i=*f!zr4{N3}S&eo3S2a}JsO}KC*YNcH2!)QSW#oKdAS+|EJwv%~wQ=}5f54I1>=8J3wP#8I(=MGdCdd0qTe=388beW}5P<t?*+-92S7ZF+MG*=$Ui#rII<0mf0rnO%W6Xuj@z}nuyu*ceC`RG?i2yG`P*M5Otv)p+CyGQeB?aiG3XB3rv`BCd@VFdYGS_fUcbbr{w1cS_&u*XLLFbd%&_<f#pr75_|q0uafEcpcoov1L!l=Ql>vS0s7{GNLci&V|DDvr*+R`10*%IEPd4Bk7EAQ=Jo?AWN;=r6CBHC}n#@xq&5567h}7%U5<iCI48Ra`I47>E(ngs*eVv@T5fhKxns3G^AHr-p&rl-YMDBbADqGwEBk5NV45on$d>@Y5&mTO16{>_an*;s_1d!KMoyMkXff1?B9i8GOB9MY?Lzcl$F+%RtPK4}?Jx)E!bQvU?Ybw;S=%Uo0Oyt14u}5W_1;aWR<ikt5kroD0+G-@Uaf;YS$37wMAJgnmzwQZUB{XiVTH-6$5;skztAxkU7=m+?X+HBR)6oS>dArThE5p}V8#T`3IE?*o_^$MDzwhMnFo5N$dO0<Yh^H-^d7*|A;RD;@w9jbz*6gfeb*859m<w$-*P3Z9ukv$FTRs0EE}b@t5TF^iZEN-REnLfbjqCPpm<9L!irv+%mt1W|#CW&<eF5>`hZTG-G%u3*=kf4-V^oGw7f`i)knoUJ(F<iG`sAw9q_23m9kgmsH($?yzL*hX<{!}35ueYD4K<{qa+PVl{LtZ+h;HkyH9J$i3Flt5IVMj1EMRYDgwvGLwSOsGHdt1T$jg@oTR1^OTKP=PLX@h%XD#n1;cJiIAVg8eN}mRRW@b6G==uO1pQ70Fwolx;wsgpqdjS(9Y5EfQeZ`VR1h=vZJc26?STTZ5mP4xLX$qF>Dp3E&&pTBAgw5q68R6Ewk1ri|khaBkC31`+EiUV{}>PA+;vpYZit#;4T{O=l|U8PMo>^~=WuyXzid^ePo8aJ?$oQ?D0dmWO^^mGNQ;5O_k#<<(}{6}j|<mmA{fx=bXF8UC@}4c#g3cNO|b97!zO{ghR*Zdl(TmSD&{BuXCcEV=Pi5Wx~r8SmvFx_5|#`x~V5z1Atx@KfVLT$#Yd8)vHZW|k;c^q@tyf0ILn?26kX+}3Ei43I(H99vr%aY<^P_%W5a$F1u4{Pfd~yI>3rPY9>O1STfP<}ddp`M6PmFYGuRdgoPIMM;~5t5-;T4-(XW|7*Pw&M@Y;gdQ$_8Tg(3?Fk#WSqFC0QAA^XFSH88;*R=a=51NJM^j^S)k47+fw1wyKwT>S;TsEN98^%?YO#5^iB#1Ik8c7f_)}4%Y<g_|AfaM>aB6Y~?YWa7fn*PsJHj8QQIeJf&CO9*hGOnZwjQVse5~U?@jDM~(~21Ck=sc33}_Mrf$Qr~Bxz($!pyeC(0SG1(p#!qu8i4B^YmbWmk82<Ws!_*is#tFhfGx}jrGZ!C}4RNyUbkL-<q9oSOWcU_D*1xv!ZRCtSoRNvgJ?%(IU<0n!n@&;|BmTkw<A5*MUP7O{X6!tv-SOv+#3593f{<;huZcf>G!v^UFRgD|DrZj4T4JQ_VxY<LiyMA789y5m)0;V8c|MzBUyBt0b@iP`)IMR|d*J2fBq%<SzT?m3=iCjnaQ`L@0!Grgq!*18J0$&eD{?6_Df)qB=&q>RNauTYZ0o=V|*sJ02OqZG3PM%!^5h@m=bv6UHaX(>I&JXO7QHqX>}<Ii3tYBvPkaAvcC?ZdkgmtCq%t>X>HY^KMkj+;v6l{+D?5dpHsXAgC2nr5D__Xdr>?cmR7lFC*8|VsX1d(y;iHRz{5Y%AmrqCD6q|n2O6tFWcWfnal7Rk?oI_V0wWeE;zc%*vgszpIoxBC_N^h2+1i$z(xt-A^J8lRplP|T}tvxg~x9Kx-*CLteqv3&Im_XFg`%OBkW&O7r!F9V~aaakj@~cNXaUT^~VdB^Kc-#0I9qw7jO?0_7q7qJoDH85|~ql=rK6hZYcUo936&jq|~zNRKZY_DIQ}*q=C>lA_xKB9bE!wCy+Ll%5R5`+e7)GWG79O4f3ckF(UW}b-81fRl$lj4Z#t;1l5+F!of>YNqvNxO|9})>2DWIv;~#<t$#_KQo98C_d*!77#mNq(|4rbMri<z=H^2nty)zARs&R}W{Y}<Ifo_Vrv7gBa)gOL#>b`h&6Z=txTKJ;N|I5WD7CUN>*vQ6mVsd)Jb;0ii;p<(=k6^sG7LN-cLZ)w1J#d!sc;zuB(oO+s`9~ZtsY7~AJo8lI}(WjE?%Yc_q1mIU>!B8H!GVF+A)^j0+`r4K*HdnM&oa&gt7jmq&JmC3N9%t*UCw;ZgKz`v6(mb?gNwy96{Evw*mh&)N(?<cZQUUp$0J=sdRNVdb0%z!xP|H_NcvzowH6MWaJro30zjciHp=!mShtR!&Ot&_{{4!>$~`w?n+WnKUGTXTiC-tPCnbI(}t)T{?fI@fe$bN7Q&A`EnKi_^Cu+f9v+kRVlm_1#@xOmlL~1ASpw@FZ2fwpq~i!mmYW(e6@7Jw!ia?BzjIzxUbcA-j+=9Ev4VCz4Yy|X(n!-iLJ@=$B=jua$*`4wuRAGigw2p)A;sEfvJ^#I0vj9UIG*a4%z#3XLXx8@n`-vxmr5Rz?(t{$F{oMGIn{zDgCIk@B^FfLJArpfX|!A?9_p&fLO3Mu0AwJNIidH2Q8mFzq%^mt_oIxfDH*vlt-J_Wps3+sVDJ&0<;t645HsD*cW9LgOkcFOtA33k#`5}yZ3(Ahhv9cF8%F3g7L*LTo0@m{&4mPqI?rDcVMsRM!2QSWTkT#`Jg4Co!nJ>&vMeIl8$uDG*(PGpygY~)1jr5#vFSG`+rItN3(0>Gnd(3IpS}O3eQW%mI#o=dvysMBy^vO<Mcxzz<9d;drye{AbRX)GO|@?QPv5%{C|;gZKs-YGyhz^(^pqtWdT~LB9z=dt#mqP@r!LVOu?7;2#x4Kz^_veM@mpUkq<!<-PxUSL>E#<)DP%A%m<jszPX!0v;NS*3XCv95r})a!Qc_u_{fD$z&yl2C&k5Xfy+}@Zy)0*~g3o;}0Bv6ntg3y!sqZG6OreLND?%6Wj_A=_F+^$RKWccBzaTW;6%Sy}rW%pg);cHIw2sKDb=Kidw5-XN8x01}NMyc!nkfNUc4Q#OD%z?b5uw?7HfKI@8}bREtLD;f@}oZ%(swm2H40aF3T!<B&dX!y6s<E@1;#l(77!y97a?XQ7C}OBaY4#%UKe@^IG1hWGZn9HjcS)UWt}^;Z7Srj+&el7fH8&Riw>5L&*GyYQ{EZs?=%U<+i!V^p@c@;ov$Nu$iOnYsIEi~{xy!punILIyvR6~@_7^<K6TbkBlA?d?oV}g6rJQDoN!x$cMKNZfrx%>+&7=#AI|?TQ(O(@Y}xZJtGF$IQ&DzC%q<={&Ec}H6fBKWZu%a&|Ll0gvu$Caqa@G{$~22yAnnKb*>Y-^iwKfeJL(M|R`+=!oQ1Oc`~5l*2}gN6`XR8_6ahlpfdzRva`!i+Q_*aTBI#MhOX&8s%UeepNm?WgKjnfC8naUHN^;-hn105Uk;x8vwa*qLM4DNI1flGo7mez2kAr7}7Yc{w(~|H_UE%h`{ku3wUj(J98ZiP3@&?rSqUQuMg542jOIS{^Q15Hlxi8@-4*ak&iBe8jd!Owv@#)I;C^EB{HO}+TlBT~85wUvKh5GgZkk>QPgCWfsos?FYkSB-AA+;~fP@C3C=IDB;;(tJEl%5{Z@()o3duI)Vr&ZMi`SejJ7fN^@>LTrEei!S(PFau>z&=R5XPbjEF@z5@)(x;63Xy09H7Le_E$0$))4PXyh~HQ>UtI9`Ry^H1vXlG{63YAqj-G-lzD=(X2GtMDmHC9>p<Lq!hQg?VoDZTnYUK*}S}_~ov~91qv+~xrB~4LVDSJJ24l$hi$7W=3w%Q-=m?Dp(;8At+Sa^OvfuMuLfDvc6i8Mz%`;9Z<xP3V5jx$FO8!q|RfTAUxt849b%|w6rNRh#k4!)L+1&2*9WL?JCpm^54B5u^A^+oL>s3{tON&tWo$r*3#_E%3ZPPg4Fh+3mIdrJlXu{hcYV=k5U3droB=#&1hHp&KQlSV08-Q+wt3TS3Vqaf~fF2XExihGR>H<T(tAZ^?Z&q`xrC?+t&B9(;oHbg6hTSKXNJF{ZQ{iH8;S5z2maq3ClkKv~lw&wSQ!qWdReU4tuc5B8X%0M}J#oG28<@B3Qft@(S$XlbIHFV==i7AhRp0=X>B=QRNlYM%em%;Ev{5I!qp4Vm@Wnw+fJ|xEL?RTJ!q1=UVq3L>>J|-7y7|04^0p$CJV<qj6;TTUR<p+GPBIMdaNEofVrN>;$Ep?7*Pw_hxFOJWmBm`<foP;nOTRkzcd4`_-(YEN=zL7>46Fb~+3u5yORayKrwK_O%SrLgwMBHL4js{dc?p;^ilvT&?s^zuFw94W_3*pxn-jDB^p777pJGLRVXTT2Qc%4hfBg1q<Axqk{t!X0bFnw4DH0ZZ=jh1KGZ8&2x#Pw9qjrBxV|94gS_>9phh})!5O_gBylo;?&r@kt^n>sV27{rX<-sPk`L(qXJ|9bSAI)+6quLyEs2}f6g`)TR(%&BADsJStGx!sSu!<&~^RnsmWd&&{q8vC%!ah<&6Tvc6wTTvByr~P>W0HvGvK6-~2bxu2xkk{S{<8vs>KffS{9lx{n-4sJR%#%+1WJ%Cfdd>nce0nef#f$(9pb~1R`9MOi$UHXou=5%n&Zgm{J3_`z&3^Edj&BeeeG#RU7|@My_-%Vqp%tzFS3~JE(qVV7&CpAS1*g)HUChfY?ul5pkyyjIHw+qY1b@&KrNa@0#I<bkfN^=7yRImVU`86{AktEKT26Hxd}cn=Fu#ira=Gf5$wISW`w)cIMz$_WMK&W9WdBky%d8eXRM(t6kswX2G}lj5n&&t4x?6<_ep$u=vvlS5L6<_($0go6@WtHS^>D(Yo9Gwx6w!)SbJ_^3^R7r5VB11qLK1G7{_T^$u#Iz2+Qt(J6R>zLvCRSk?4zA-4`SuFoyu}Cym5L(hf7RQJJ3!<N`-TRUy6P9%`&VwSWHV5X<c=K4o}<p0iRQT6>QVIlp0J^iq8y7!m$OB+WXoX_|wTme@W<V!(AKU*od8F1Fv<{XHc_dTRoa>2s+fCmF3?IgfwkQ{W^1&Nkfzb@fx`9#~6u?bXqK=jU`JNtD$g03e!IMorG-rg7r`a!AtKtrNOvAc>@iPxNI(T5%tp5^zJpi5rwysO$le5BX|{9@V+}dj*(Tc5H`YAfy?i`4-OKn3?PO1FFH?m+Tl2z0S!>oZG%KW<U!CeTPESqA3abmSjy$?Fh_e7{pzYIbrf=e3f5^;82KQ3LRLo3?d&1HSi?Z@bld<kE}yMgCOa^i&UppDz}OF|!sc1++ql4?<=f44J*1+D)7R@-+dLQOhVC`)t#v>2jHrPZnYOdp!y}sAfQ*$w(yTw#lFANTrpiRkz57pO_9dMD5-TD04A*QCfn>3U6JAd8JAsu^`2EP^CW0Lz;Q>a?qT<3i&)l3Ok$}uP*jG(mb28EM{k=vfMv1%Vg^{|puwmA6_3#3z_(cQ5bB9s#3CY&=kUCQDMyvI8W48}>=@)}eK+EifXmC+t>Uy+Xhr~%w{E;%h^TyPCfh2^Uha+j|w=B?Qfh`|Zji_i*LCecakfT>ka{#0lE&GuYu+T&R`I4}|GlN2l^t^(^SDv0Pe8ZXlBo4ZiM4=$^@^=nkyVD%f#P0d07-?0&XiKqns?-iYPlu8xO!*c6w3gZY2SeCzf`HO8X2~d)ZnWxs$=0J`stE+WdlA=81{B#zMtO^L-Io>&*wZjbOzY_=a7I3%Q8D(d!+pJWG<rWb3eJz=3%r)GY`iNOO#<|mC(D$gV2vgE7VT(cH&2z#`VBRtC@tpF<crHvMF_Gl4v1#ihegFzQZ>badG})WRoqxNSw_Q!OX9y>qoD%#+Z7$w?Vto+nX0xABcXL_OOss%M^*<jLp=O<p4|X-2O4s>b(;dPKDrrq3pU<B#$B3*0bs0|BWA0gKWuzEODb4jIiSHlLZ7)o`W_yqY6JrJ6*V^A2U6_%z-e$&j!chrjL~PscO^d8nYY{vOi+&^*m*8sdNcpqpT`gqjbr-`1RV0;9WZI*EkOc^31mWKNx}TMUK@g+LzXv_CkxaCDTYKsO}3cam)tG{L|lCHKm?!pipj9;PKH?Uw^*d4Mhu``05pu5zGv4PBa42$FU6TqvM<#xIMTx~G6R>P-LVM(WY%S*w3>hbiYeo~B#*4teX(y_$}xZQ+0u<bz<L-b;|MKDU+fW6HvUn@{^8j#c-kQ4BrQP79+>B$%^>yl@xIhF0<V22j1I6wxOM3#_nGDCDM~vMz2OKzdUYV8jSyQ+N5qzqFIOKN;0m0*K1WSgfZbc3_1kT9X6_)9V+NzMeu)ch#Nc%$*<r^hwp9Ej^H;vajw2G?W)a8p2A{JuUbrrHC3tOpA!$I1LCycHu5X_i8mkgHamx)Z5KBI2^kL-qNBaN#785+hdy@}~g0>TCp<4V)>bYsQ3G6_6{H?q0T~d#-RD8!VZcz-x$W?4dN|OiQZOB{AVF%KC%CM!J3@GRHQSziRZOlgLoq@jQSWo(Gy^a_<-3nw}u(lGq@sTm&mk5(m7DA6e(LcuFK+FH01Ky)&Rr;dav8ZtP<ed~SUv$wJG!&bW;*0W2OF=L#!APTS(yO961<I*x*1%7vCtY?x80S<Le5$H+YJ$BvzE=nBZ~CLKk8)F*h~PXWu7_EKQ9I2FCO{fx6&_*;t_t-kO<{B8EJZmB2q;*T+t`VzoX**xljAL}BjZe1mgUof*=aq4Uz~f{OBk`t<@@%(s;wO2+3nVa3E)`iOXHw38tC0<AX826$YWer7=B|fe$n1`3)|qLzz|JoY5ls>lX@GC!yvsyfX2m>ZtI|*V!A{pN~0zDqE!eBM@!=~#4k~iF|S6T@$m3WARqCOjr4WE`}P0E4Ja%D4z5$mu4Tw#wfG|QNM2PjU>D!1o{8nW|2vfCO99PgD$Kg170<wWMDbdzvf=zz-6VlJL6c@*IY#h7xu>j^$Z5ARu$SsIxag~>wM$hKLbp3ZSVa8GMnM$a-M~y^6Ve7iib5uPk*(YQ)9C&hAbFMG7l&*uB2{;7)F6&H;sM`J8M5{Z?x(X8Pb@z_tY{pkKoq5fO?~GUrm)E?&!MRY!WJXr_5fRn`y6$omV+9{7mmEqlY9S(&IW|ouOlzg?Zx2B*86TDuCnU<II2XEEM+tP5Ib2o1|Vut&_c;PNgNMA29Ds4Frme=Hed?&xCQ1^U0(*rxvFK10z=lFa&2ymuKtF;818pGIY4&htH5%=fkTqjD$`jc;EqiGAo_WnAf6{SV8qhqj}tPn%J)450wJy{f~NrA7IdA#792g_hP|!L(kmEV6qcZpe9DkbyuM6Fi(Te;>QP9eQ_IrE`B~@$GNH@Od)a$cfNBG^pVfYFi~sM5QbMJ7aV<#hjx1`#|K;33&GN%tunIEvmjsv>cU*_W<Ohw_Gn$z^BI?zS(?(4CwieTFkpTyFDf|raIW&M|gq+$U9Lu9@*pk>kpqTm;&O!$GDUKqMWc^9_tBxk!m#$oNnl@DTmw*(0KY56$IVIvd;Gdv9QV+WQ?cOlkesPv8>V6C52-ggLTW8N#g!FNO2-F*c@I0ZJK-#xIR<0L5lddQmq*j`=gJyf%v1VCijS;QL2<u5SCdBB0KmlZluu-rRuE2wkM*x=k^v^G&k(0~hcwNLTP4OR<dew{S<?QbV>pR-7iPVsD7RG@oYoBR^`3YH@9{}uAr@&l+;gmFa_~QkJZ2`0H@=B`>{Je2#$@KEC`wE|F!wgblKr9HVOM#+#90NkKxVnUk`K=bm3h#PEV|t`l`;c3JxqH%cMFoQ0EDUq37}gVYq2%83VsZPxjz~L8hmz3Q=CLY3sw%;5D@y*@Dln9`6;{N81Q!U1Q~A-;mJLTL;X06-m5VTuu04RZ!AaC%3<p0(OTg&H2~hMWfr+r@3`HW_IY-vO4mEW8@|5s#OcUZs3GvI>8n}lK#;xIz;crVB=dH5X|F4_dY;vAi#5YB$K6MQ)(x?^9-GDWlBy<{sFrZP}c1e~fm^sP?9AJqc*$MnMl~b&jF;2elr6sWcLSG3?rfV=Mp%zv8qiC)6(jATCPXNHohoo5^v}6*@6<$Pc-5m&1<9>x?p*q9bHcPO!bV$S{qAHJlFb_8p8A`q@#wn#&OT2-ITbzi1KYk%(`9{0=x&{QYSu>}+fr4_4M}e>AlIDRPjVC(nqN`T`4aP4pJvdB<1RJ??hG+h1O+^hGv^I?J9-~j_p7!*@u@qKz1Vwz=fZmP}8W@_)y?cRu6$#u9rM})s-J^&=v0QLKuu^3uZL;pnS~8UB%!L(#(l8`~53M4eyB9o0YS!XLQ64rUmuB-~0fMuQgO(%byGxa=QSnWmF{5vg0}PbFU_Un_2IQKL+bd_JCPDl1*MNW}Q{8oT6QAcj(cPZW6z55jdP%sHmCt3+_OR?_sz;#=2=W;ol;K%r;JlP3znfZprMp-xkd}*C`s^!G*DS}yk?4PLaVeVaf3N(XT(X+u7g`!mp@oRU!mSk;0i_C_6)!jvKj$^i4nj6KAz<q@E-eQQ7&YZ|=c}qD3GsHpgvbR~JG1urWaeO5De?Wc;F?bV@bgecC`!z)HESq)DW6(Hom|0s2S~eP{(`5CXNEVZQSu2rCXK1k4!H-jJwhLptK)c9)<rf=Ym<aQ$riiPi8%2%*0zLk+E@Y}udLOao<luOm2M0T6hX)(*)Zil4}cXNJxJs1t8E;xt*q?PRSDYX2~b)|anJj4M+m@f9+7sT(5tE7JzBUH7pwG^sro)d(#V6Q7W&PX$}eXEYFmbaN)qIPB6^&~qOzF+JwaJrR?#03ha^kb>l|c27XV*}A1Kv=7*)T3OM8B)#slrlEUmzZRYAkQqB_vmj!1h{3<%yVW#aI?t!tEi^(L*OIJpZWo258WP7+Cs>@LIxFmoDSoTe&FGGLt>R)w2nOh9>4uN{MZjV98?^?~Zf8&f+NyrBvuuJWnGa>dlhBn|PV6X$tZ6Ud@YZmvDtL%l;Yq%$;wplKkd(tw+GRcBAKUB(BMQDuZzQ15xa(;jptW>T0}ZqMbp{k+`)E%Lh_8dzX!C}b+9;{VluS;?>#w`@u-_h#-!g5((%f}gJ!-E1tW!EIGgtD|6z>bm^Dvpt-pG>Ux4)&*ygAntpEyiom>Ye5D5qxXNbzMc3QNjQ^1ID7aB`){Y(4hn*l?3S2ocI9_&?<DaS@!*&hJ|bkai1<x(%*-HO-k*N`=>OW@rHpKVI@APkJ`d-J@Gzx--zQ#v8PU;D8sDnt!fv>%v=&sWKxKF-*&Wczm30KZGOerMz(F|eyn98vGBy=?Kipx43zS8bvEDOOb*R;op8ue0U@<75Z--{3U@TkD-MX(P_Nj8yYiP0~Y3&afp>GzT5J&jPlSPIPGcRT?US%Wgq5$|D(rsb5zzmr4!P&PhTgJ2}_W4GukZ%3()D%`lWh4<|1LL7B@htua!V+1*II~f?tkuy~aclDh-UiIomZs@O?wi6w14<aR*s3P3STDyw34lxuRBU7aBj)oUp2mCMx&(gX92=mw$kWe>LN(GOzzO_KhmCF%lgvRErM%dsKV`2sG6gANR0Tje`!_2$LEM5sHS5j|(Mx61@^lAf1Hp1#b5{jS&ME6Y2Zi?c&|-Ad{-M+-J9;iG%1Hg=o^kE%8h0Vqve5oF^#*srcr*nXsjlH}1UG@(sc_&F%{VH2Bi{k!p1FBx;C<PC*cWR(Ft2Se;t#npu}bZvKs_=rRz@T^G_O=?Vx61uZ0LZtvOkQKXD{F|l%%h#&JBgq#<D-(N^oE9S@!i(rd`lZ&B&o+jMgN}Jsk~cpBh~YuwHgL0If%pA^8Ke^n-@D=oq><8P7kbv}{Q<%*I0--IYT?{*N=6bFD-o0es@)WOPaz<n~T!FdAHO7pX9^(h6BcjxbkZ!HA(9ss(jRz>P}%ST{o+!bMT6vzDkBfn^*i-euO2L%3Sa?^{qumqNb+>bVr!$^s%Y5$t7j6ehz^fy+YP6^%6xa4C&=1U*9I0>=>WJVQgLDG!e(EQ^~Sl-0cHRLE|+nII$%@<xf`(uUnoU2s*N8>x;)%eA2s3^ng+=4cIQ-L8gm>$LhfzLsNnbjm}M2OE3Yl+y#@ywcQ53yJxU?bkb!dv0Omd?nE$p-2(IJ)<YWXO^1@^g{XGa)1tui~}TuK+NUbBD2sxWSf++pGJ}dwA>2&W?djdKAHy{!rs3NAao{@rbs-2i{dj2I?9rxHQYbuzq=2RA{FTu5fUEZ0+!O_^_?Kqg%D>C9y^{cb}E))ts*eVm3$p|kD__$vhlfoid~hvjI@-Lh#h*j9qb~hIU%Q_L#S~U-p=aR6DLid7LG6or)62dbzYtn%X6n)i4%676DQ{Xu0tcA&qF{LQf>gP&86F1jkIofujNq%{^%&;BI9Fowqf8{`ix60bUYcAXzzO`6Gpc{^E0$4@+gxnRcnZh)8J-VNF-mqdgxT!N*`l5`kdqbr&D~n%IFJGHNz*=M3GPjO3*EmC{2*1s8lb=Z7L<6b_hns&dzA;7FBJZ4?|ID82F)Vr5z{2h5XIL|K#xR$!lp)IhVde%znq}0Lnb|BF`$8S{#Rh#2Oro?zPF5mA?+RiJ}Vh4#YZ*6eTl8nV4{hEeh&lZ(khx9wwmVu7YThgE^6N9&dGnG%GaUzKlKUEdcQ=Vg-xZQshq&4ZD94NRC~2_*1O#w)n*7vfer)Vx$HgQ_umTE4NQD`)JhuIwlJL?ur2;&6}EBCIPr$e%E+*4kW*EcSLH==F_*ste<Qw2Ec}W+J#JZ?Hsn)nn)ZFN%PWXr#gawWc!mq+yS#{6@=YHbmj*>{gUr@7Aoe)R?8nPkmA~xoTi8CwzGQbaJ%Y<JPLEUvX4ZA*O+Xd_5*pi-Zy7sVb8_FpY4W)C~cPxEc7r^Me-9fDdCmyZH@2?Z}^q)hUZF$q$YFYbLJ3+_F)kAe+Y%cb2fb80Apuvn-e48GUluHMz$~tRN1AdrQqB86t(+gLvT}N_1rc0t9Y_)_@oV4vkSt&6fh}$F9y394Fy7!7!oaXWY`g{kA082(_aZdT=b=jhImN&w3!GSqPmS0O|VKyuGY`~s;L96KYbbS^mnGSXcE+TgG=2Ge`51jXJTi{4^L@$Ln3gBV+3}szb;aEMDpCB-Ytv>ExU#iGM1Y93?l}&ur0Ng8_U#q|J2mvXg0X}WLEmd0q6$OKfPWgxH-^$v}RYD%k(ra7-vpah-scJO+ms;68H-UcWQ)3Zi#F3O#{Vm)C$1>ORhu$Z|LEe&HUQ|qk7WNRMp><GcRyaucTo^*+Jhnxu*(;B}TXXBS7mFrNa=Mx0%d+i|LUqrVPN2rD2_4ET=*0Zp~7as^AI{?Rbs?6Y24894uTfC;nRcA%u6*-0cKaL-NX<hfW_WBoW<0I*(OnKDOzwi=8z~fwG%^@ZvN_SFbpjA^l;ffEu%ios$SM$=L-2<3~X+q3Asj(bFVY^yva9acD^+eyX~7k4cRyVCtu1W~X@BK$u?Z^JldFLUq@2x7-Sg+@fTwrO^9721+7%XB1-F;h}tDwTnnSX!q+1p&zPGLl!<oe81d6<OWygDPo=Q9q;D9n>NdZMDNt{N%KGk?-}8)A02o8)NP;pUlLknVp5Qmj8-J&^a!>AP;3tD-VUaD9VyfkPx)A@=H6C|&hKrlj4-FRgT*vcM};d!+T%uNu>=TShCT{q2Q2(CTwo`B&m*P|fM?K49o_Oc>|gcqYg@YWuU&#)_$BvKV#0&+j&6P%EY?ski|So0qN?EBqy7AB)Nn@O@J^SK6O<?>JWb)I9m@Y3v5Ta-C=3Ry74t=&EM9BaUX@C~<}|6zz_OWQu2qPr8t|otGsA0_D5?hFaoq-m41}IzyNs%!_a#z@QnHmt(5|vd8Z>GfTaTzG#S1dMI!e>eM`mz{?!|y2AzBI3fVu+TWcM~bGi5dt>4C&@Ubq>oa^G6}#HCz$%rWCKYMYf5M=h(4s7t_)DL1;7r~tDMC$sHO<+_v9WafN|smV<UyNl~9Y8LAaB)x^NM09Rf7vY|=Gr6toIPq#p4EpT6+?#+KE1gF)$TZ{Qh%M3L_=Y{b%`AUF(0>Wl8BxCin)9kL{p>fskzCBE8|`tYtET(FTUU4}{BptnI1MT^RT<s!%n;d^!E8vIvhYerjB|~bs6=LLwobrjW8hDF4Z04l5c&(WPLzu2jEsHE7Bopim=n>!tiY<=Po3CQauy?)#T4oN#HC!<$u?}cEUg{^^RKm{icJI}Uzva`+EfiIIj){dp@Q}yHZdmr+@^UT{&mNah;6EdQN`URj%EE;EHq){e3ONAIahp27E&0FjKBcL2oG(#f#!u>q}0i_E9)>Ibtnq;f7m!i&$BHrz4?ndf=@OG8vK+&OKPF3^~9RYD@bl@_GZu%KZe#5d(LR&CcpqWprRX<c+>$629=K5MpWu-gY0~&ICet7;t4c6u+KIm=-<UM_b>j96~};l0vQN}`~HiGoVD9I#}sP3^PgVeuFpzqRV4Qh>&-^~{*T6La1bY{^YbFyAL4sZvV}+<*jbmVA#P3WiR@ruU9iGVH0{06jde>LjPsK_H&UTWO8}8IRW{d9*+Ncm6)^~$g-nMGwSNQ2bT#@HC5;>xTZ%+{(I>h$cO1glS%%*rvf-r;7ibjUef$k)$OXtX%bQDr=|q$Jpr<`Dd9OInpoE?v1nUa9kaLlQ;MTBO2*Kn@C^GTRg<Y&)ZH2g3B6V)(7dk~D22tPxlB)zu-$s#RP`xJG>?#{1FPn6wN*r*T#W(@&1H%@g?vEIjwY+IIida2r#*zc&EV9GUgPg6ha9hmWca`r>3*S?DZYjtW`at{mslk!Pq1!&NPWR6zRSGl&go24_o{Rh-hqQ)+_Wmh9;Mgxv3KYgg<Xq2(vZUuir`g?@%Gkn0Evck*Xk~@(nd=2zApr$J{bstCncCwOxEH*A4l%C#lawW-c9=4scvhWAS9yeu)R3%M7^iOda(Qk7cFpE%5E+Q|2JF)w_F3#?4M}}$Im~i;=8Czs_w9wtSS=TK`2>KQL3T`U8N$W{vtajv-X=+gW{ZnNJ}3QzFn=1=|G9rix=)OM=oen=Hc#;cQ!iWmXL*N3w3Wn`8yU)wKr&A|Zgl_!@)pywcS928*}Pl6lnH>Gag9SYFGE*od;Di4*b@6-y~0DjRf^_#>R&&IIF6@xRRytQdF`+Xr>&IcyWpK7JHgYXH*XE+SiA{axAQyDa7YcMBAL=9XKygtbKHZ8$-3pt%odWOs@Io@;6bY~I~_^%><}gBc1O4!A-aLrG(8SOu7BcysE;v~W3_4rHqiJ1n)1t$h5*=aE{Q<~NvPw3+ccdi@wg<Lwm!0RE{v=G{ng5tmQ{2a?!&O6SedREfK;`8?31RbJ)ej#TwTo|0jKb^o9E8(>$8It9>t5m<Q)}bs45P^+!EJ0+P;f&;{~87!(RJt7>@vs*%pUYg!T<9<5vyG(1ujKLIyGFvb97R!ZNDVGrTw(y!5Z%7<9#B!EP)hObA>+U=scEhkRlK!<@!jt0+AFhbHT7H(?bPu~-rsy$^Un6-*KCYJ<d_H&HH2l3KP^As)5wo%7o6D-=-Z)#$3WcNpu*oW8}{4dmZ6yWom-t8YgjqQX?{s{WO;2U(kIbALKZSL51WuBuvn*|=HKb25R948g>iesx$RBI8<zQB9A??KT3rTt{<9Z57X#nfTPs&4xna{{Zacq5t@}`U?mxlq*dv2y$74GP#6zEO1KD4OQ%8=(DCiX<<6*JmbkVh}R9~Z!_5}oW6oy!5@(hoamujFJl|Kc#-P}Mt81MgTyc|G2B&bQ#luJzrXbi`iF_7+~()$*sER{zz;8M`ga%dDx`+Z+V}~_wn;*Q-i6u3$$iuSnqK$aQR64is9Vqbzb=efqIy#4;=W04oKU9dd*sPP?$$Evf4F7Yi>!Q4w<QagtfGP3OVm{fMiw$|^W`<&YN+mf=UWoinoE0F+%|)F{Yl+`0Nns){>+rVaRzK`6@_hHIsZ(L_r5~@(SU^O9Wo0W7me50)j$@0oq*p(LA$~W)>gl3OwXUqkw5JKdTT@l^)hDISJ~7=QQm$OaMQmQ79h{8GgqTb%S+|hXUjFy8q>2v<Q0Nj6{@s+p$uHHqpxg=wbempoJ~5(t-$qVw!W4U`=WIKOyO&N1t3A1Yo%fUmQHb@scE+Jwa2oQ-T)*l@iPwsRr}oXvM08cUtF!Ak78<VZ3*vvT{$VN9H}M(>8>&rzcE`pSX}KJ@>TheCvV!QM6}VpYOPOtDLiK?$_fR*)0Z*3luhMekp?xTG@F)IeA`;gc$_MHw6hAiz(0RT3Vp0t^L&tjWLDQGJy%Lw0E%SqQt8bdSuFP=H*<6N7zJOYnAI+3wv+&lEkuNbCQu3@A@oL94s(wS0#k0MI1$CfLB<oqt?u9^f-~X44`05CWviJSK($llFbkO2F%^t<Wnd0)(g~)!&&gcRt9(uUTY<5vXITprr{%HbxK+8Z_dnfh833*>h(&X$mt`rgVawE31evNO*&0z+p!}pqFYHu|j>JWgJ_CVyfvo}jfQ#oA_?z;zZ!>o<MHKo49CV0Uj|<WQ40(|c7zz=D$_IVhP?3t^tTOrqL}c2EwD^MVxmaL5+;FT8uz;wTMgBQc1_J|zYF&()j6KHQz*oArJ&C;3nt~9g{=MDHPUP%cu`GgK%?PB^#Y;5N&gv25e2a#?H1pBiH>(IyoszUzL^u?v?&0aIqdqL;r^NI-Ru44D#}O$(`6vTw$aUyZfc?@H_3tDWGX#E$>k(+FXv4X+?G@jEMpZ%)%WDS5N^!8hApDd&65+ugkgx<TD!k6;zOepXJ8;~>%v+kB&bePqoN5Rx!CwEuxilv60jumJSq!finEDhFcYt|vM3dwcU3s{F%wDhe7(F3|?IYHczc{#Qk58dQOZ(|(BFz|+p>=?AoeiIuFBWF$2RkA^J*ieL?TRC2RXy(Ww{dlMD>KGL8@}(R$_RYp0b8^I$Ra$bvbEOPPA3{Qr_HZggAvZR$jZTI21Ud_?e9G-_eZ;&^wLph|H3hclGS1bV-vG8-{O2t;bgt!OSKC31YL=K%waQWMO<}zk~>!T>=8p)dUqHWq<eaWsrufeJB*(>P>ka4j#Z8()xi{pOT=_OuHLlP(r`?KD__B#1w#UH*QhC&omoG$Wgs!RhuDO2#N_ScbMLAn_5<D}i)LnFJw@iEXa(`jjdlXMGHd5YYm9TI2&#{mNEGztYph$(M)^FZ<f0SwIAENvSBoCrq~ZejMH|EpB|}j+K^(+Gesq#wuygAMy_hJw<*#Xh+MuqQ0ptK~)G9RK-RiR8j+Pqls`LWYHzW&<ygLl}!pRVlPpNeWv?NxvJVo3Vvs=}Wf!L>;?UnM2YxT|pzB>?jgx&V&7HqY2;bxeaG>b0z;Erw&l;(3X0RCfyZ)w84PIsenRk8ksE_?W7Y3`Z7fH-nWA#c5*PJs|PKv4M<FFlT(tDxWx{}l~S#*`9FbR61>1F_*z)WY>YZxTrU6d%KWQWu-UTr7yDBJxnkzoQPqr?ubRHI;fR=gbO{s{DaHtP$_t=rG=oAk-xTm1^JhqF~*?m2;4>vCAt9gRqQDedoC%LB~!`@?DO1W;R=P!7O`g=F4EIuBti-zByB!NAK)bu@>Q7=Pvb_xw06*HLA61U0r`UL+c*Bd8=GLRL%Y8RICk)zY7OCquwH@TW!<vcw;5E#Ms8M#?goixO{lX;X0ff{K=zlVzN}B(!mvxd_$U|M5H75Y`yUBsPt%nfQr&*w*-#l3P8O9XL&UwssVgGqs<;mKOSc2Q5^LKCA8i75HCW+7#3#$wa9>jvou6*)6(M9NbDzWd#oa94!5<u#k_5Fc_fPG3yE>ok-z}WjPukgcJ#?^YovHph)K!yLb2D<f=WdGH1$BPv~kGYe+mjhhhlL=C%}LshqZlZ1c$CZrF-9QjxNcXN@lp3LWQT}-jJ|Lljb&wv=N8bq_IY;F>`Kh8bVg8LUNNg4%;ZH8L)?s5ge!+L+|_!{V95DXD7w88bIj5S7M;4KbnDbV6ADvX$Yhdw|o*l+qDqNR<1RtHjZEOVox{1(l*gBrh>Mofb|Ou{D7`8WS*=<6$lbkQ>3RLYQ(jO4Nn34)|IA(A0oQ;G;IE^4}b1PdL;=0$jR7<+|#s^6M_gzqgWS^%e|fite#ixO`Zq~K;yJvc>DxfWTadOLphi!SM6WYuDmV-owvUt^g&Iq1c3IVVS&1G`Y<Mc`e>z#F_#S~ttXf_lq2oWV0tE}#6Svq>-}_>^UNCel6IJvH1!0C<1AW=f~p@cIXbd+ac%3=s>M}DP8aE%fVgq2nr{!XN!LjRafSt7=M{EhtkrcSX-pSf0U?^$W6@!E_-eYeO)!pu#NlGd7)t!3A4(^8ZG?7rGm8laay@f%7|{{+Pq=nDQrp7XWpg8tW_$h9xyk%7_Zcnj2-wds3!wcgQ#R}RZe^xmsD158@5q6l6y%7bC>@nsiYjfVmvNQvA4moSr~zunxFazDk0=kR5CLlDzVX1<<~GDf`=MxPJT8F-c<QOA{_3eZkt?K>$v$CZX*&b}fDqNZC;}w{M*@{&OzI7!$jF>dKfM^m&~kye@G+!Ibu--a9d>QcDld0X8wkq>CZj^iom_SL$x&h((q>aVdD_@~U$}?g(N*qjHmnClDDqoWUnn7C>0s5PWJ%+M4_}0nU8P-!^JA3?XGWBx42VO~&~!Ye(Ki$8&2-twV11fcR9?kZmXw(<eYQj084L(J^8<)!v)}kwL~KtwBsv7mlfvtuO5*u)1x4H#Aeq^=tJk786F#O(>>VO5bq{_cK0x%xU&#3Xmx}$3-aP)U&g5pJkiFdb=25ll3o}fi`wO!NYpp(X@;X|%cTk-s?_V+$zIv<GB=Ry<3~8e=QgLSIB0&o4)&0AL|C)U+oXve>Q?40*I{NMse}*XTdm*(sPkI7PMl1A{GrRwuA?FghOL-LR@S?&cKZRMcoW(@Z@zT`92YWg<CFi^$Q-6r5J4mU+W^~fau$2%`2yKu!Hv4eFbr!aZVVklgl`@IN<~2HD>$vfV2xjA>^+A;9W>Z{z=xB}ZuY6M837g~6-sWbTvv7Roc%N~4U|cNPHcuVGq*n-09!i#QBf{>Z_9I>_oY+BqY`}C(9dmCk9A=G-wDELo>0vHgPiIx)7@>0usmlnnW0#iT%MUiMtn@tq6<MT?4J~<+A%%y>M`ouJXT()#J>w``)$$4`p>8%B=?O)%@?jMS%PfdP528&Aa)D&5rtx=i%vW<zf*9novZh}KP95(%Rn(|xveDQy>Z|@vcNA%Cx})B7hNg*C7uUHwOp+vN@~BJX7!|cj<0et-G!CRQ^#qZoBqz~p>ZvGex}%vcuUb{~qSuk6NNP&zNz~MZBwa-AB5F>4q>D&e7D}7AswwPc%A_fXcL-Z>;9G?QYvosvA9a+~7EaOB(eyG$Q|NM0M+**gg#!{&nJGjfPE%DHPNQCfRGA2*YRuo97s}Nlsz#6VG_B!qqNdQMqgMbXWyM7<KmPN+l_TiwF>I{X^>{i*eZ_|{VhP<z_m6P3b1r&&)i%}_TMq2Jy?YybY|>g+wy!&?w=SSej1!Vk$$+%OIx}2rory{JW+jqB+V;~PYpYeV^GJV6m(y7ZTayqw>yA~)qJ4LZIbO}KIWvSmPde~@o|{Xk;rJ-K=yXb2e-Ve=VMs76C<;IXBflrl+A@-Tg=;yAp=@mag;^M#_3O?>;|ZTr8;?S%G`HM!{jDjc)M_nGpzfJXx3E{c(P4X7*T*%FO{0;StSy~m%fZ~a^M;i*uP>$1>-`kFrEoRK?n9Qtp2>K7n2a#es!o3F8|!LYg~|}jD<+$*iVGGr1U4qHh#_VR9hwkg5DVyq5e`Q}s6*y@A(YYBj;t#RyW?H)B!p8!sQOz?BR(>f$LM2kI^^7AO@ShRL@){E>u>;AREIV!w7p`5_{tp>4_{*!Fg(?BRp!v4Vl$S}6#fP2F;)dlL#^b=J}|9yQfXzKHG{Fq(y%Y8*(R|#x5zEg8kJUzZ-K`&;tBgwe67SRK<|tca@w!>Ql}oP#dywJecnpn-a8?`4tSTAVq5K;p!7;QF_w}5rPIPmVQ<A!QY<gExXudOKD=nCe35vzV3vy8xO6`rlnl(8EQ@rVaWe{?>VijiB=0VF`rieEiGTnWNg#}v5MkjI#0CcCdG3Xo&KLkJXoMABrveWKC7LGhO`fr4-H8}D>!&sSNSrVUlYNpgnoVXCCPkc<COwfldcr=V@#smF&O8wgVzYLrkuzC?Ez0wBCIhg@d1C-IA>__semFcb((8F54CIXA=yuersL13?mSpLXNLk9TfXLt~j<Z=ZgyYbF@$^XKLZre$1D5B>AVryHyU5B=dxThY2;q;c2?EJYWol%CSX9m&<kYP}0)&i+qB0U1cq;3%Ase7*j}`l<GKR^Y6VU_Ru?f3os*G*(A#9?3W6UpHnF)l!OdbVc)MS$-i7iN;*pMZjHKES2WlL*hNQt5-VsuK_UcqXuu_8-L6K-N+;$a;Mr=q+L<>l^*;xe$#(5NO+)YE7*8mc3TgTo?qG^xW`qK+1IOhDXeKnaMi#+<L5L5i~U4|(Wnj$m8|^Ew?@Rgr{~8fOD1ay9Xw#G7b|C3Qu2Fvx-f5DX+jo6Yl8#=Uc$NrX)v<suv$Up<blXbl->0n-fu<%qu)Cnz?bUYsB-POmMWVthX3sL8(BY&M&yF{_xX(DYP13jq<j;88^x>RjktMU=?|zkco4IW4C0z<>!7Vy)3FjWy!?Ho`yB__I=K?Yt5gA`FOd{1MYjvBXuz2?q-%s09Sq8F-Wu(eFfr0tM)!Aj%DSfKLLK!WT&J+?Q}^;K`5?odHBxz;wie2uML;V447{KN!W)J|aX|P#{8qY(ay=inr4h)(NmMU@~TX;4AG<S|k2RFU7N`jZ3}NTCYC6%KG+Rd@YtVPM?z6pBC2{u}f_4oHlyB*r&y?N?KdWpR}!fNZsS~cRB04a#pV%WrTAB!{vq2r=0Z0S*KT7v3vDczq)LDt+W)|I;EWtqyMDT!i(Q$rP%GY6<!Igr1V;s_a}_f;(i<Ff4ou382w(aQseqV+a9mm*e)fEud$sIR#<J-A73ZT9yj)t)+vP`f`Key0s;jF+_gx}P=+Fi7~d@@Qycf+uB?Gw__xRRW*z^bGtabB8=>oLVc|p?hHgffe|o#kVrGcO8~F&67gcnb@L+UAV&M)G;K>iGvN69Nh1rN1MolJ@Sq2*XOB{cGwRBb~uR8+?7#cVr(7*tOulG)`^42NmWBXsF#Vx<m8}U!u^w!7JYrXbXh?C~Rk(yfA8Qi~%RUym<V6<WRJj^>*IXXr*WjG1lLe{K;F`rTWlSv`NKcvAmtf%xbIjK#?jJdK~CC{F7((_iD!|rBXD`U-UoSIh25{pX1s5Hrx$cGpolGdoy^ovC$8v!7I1oKb;C?pdPMIw<r55$<}9#q82Qwk8pq|hu%Qz&PcVMGW(KmY&)Bme-~XI_8w2|LW8IHDSssl|e*;k8~az%?kI%{#-=#UJghOq(O#6KU@vHSc_y($WeW;-?@UGiLbY7{SkIi5T&l7-9F0nB^UmQ{4`ik+Pl8L~Xc*`_DGt2%`11mB`=9{d3BUP@FvcYe}Bkm-=|rO?D9<AdJ-04l=g(Q%LttZb2#?BrFV+GGIuaULo37ybw{Kbz7EGh%6-qE^n<}Z7|FWvr#XS$j);{nm8+^<BdlA3m!yQVf4o8mR*j-+GRck;D%2|);K8fgVa&P|Ewc8F+i);r0%VW!uFds5*2QK5TKW&X{2a(wr?OH$7lkx2%SoGGW0Zdg&M*h=d|?ZOfM|}IM=eHU1SI=&^zD>cq2K*bn6H=Qz)zT_V~vXik(ah5Hk|=DXh@cW{lzg9&EUZ<J}`K6Zi}y+2FH?RpUoOpS)e{G&FLFySNagbC2<%?81BX>~FiD21Nug=p!V2#Q04I38F|Q!e((0%O+~6t`*5!<eC}5|AYTa*gd6jgOmiMNs6y>1XMn&sU4bmEIW@~E~hrSjZaku+c_DZj^@I(oZBdeq!HZ)b^9zZU+7Am=)tnVkh;7%l;S%Zo$m`GW3qsj7SQxlp-&5>gUl7(JZe~A;`16$i3beDNWE)_Pyy7zu70S%hNCHs^Zuw>P=K+kV<Q6pDvSO`$WZ-V`B;B7R{tbB5q|bjnZf)5M1R<D@Z$T1ryh2h1jlQJe-4>}UbNbKoGdQ1LVErh2NZ<q{)G#IATJAlBT~-5S-_?rA%kxqz!*t@EW`PHl7jhvQW0pAfN6hr&W&?+2|SDPSRWo(mq2)6!@{W!BOrMaHs^8Eq$v~GpsC;)LTb7l`>cy45c*oRg6}jsmopuy682E+%rc>Yw9$Kp*yIoMo+oR~<EEp>;)^Uma~5-XR$aJ?T29Yn>#p(!Ci2~w9LONY*a!rsc2naO!^{om*eyo^!nClbHtjF_rY=e>NltCo<r!b%tvA@pZ;u(Bb_eJVkn98<Ny@Qv&&IPiZJ-_-f4_mNL%~>e<VeHeag=%zq?X}^#wk9qL0bS*&n!_`&u!?hSUKcQU=b^J*tLl>_{PsE7zgKb=0AOQIH>fh<O>iL@|(XY?_U`xP0$fjSx%X|WDSpW3{<j>a*BC>zgxLCp@~x~b-@SW-!CQYsInYr;8-3kq{nk^lNs7jPSz+dX{f5OVKRd2e|=3-Rz|EKk<fH8eSl9;^*MOPldT7O-9j}f@~}+^x3y%#!Dpg_8>irD@g$yt65$0ZVZ(;&6ccJUL<%04D<5`3#YdF5&psb5z=EExZbFrp3w<f_45S>CsXTR0Nlu?_!W!o{3G@Qp-}|GHLWMhr8Wk+%4pC(VTbSb=&}^&3EQXH{b(cEWVL=}>?E^gSwvA(zRAHO_WjfMYQy>k#I(zcYKx+Rk$7)Dc)fi~{OBE`_{a3(Q_X8(+otayrzdjGu++v<HfT~2Bs`>{x3}L-DlV~*s-~RRZ@mrq408LY35_b@bXB;5&gt>7ZtrBOWGR{Kf4F8-J(<JHZWXUM)WIv~Kb3)@7+xj6x#rSPQ*)uuUXVwLAwuW0GLy;lk79IVAkB3<&jucY(R8!W`CJ*3$=ehd}Z;j#%H-Kx#vC@2dS_(9v-WFNP3BEY7a^;{7qF0}1PSZ3B0@a81lAc>lqwZ{5ZYEW&ZIxpyI&kNzZ;_0pFErG8F5q`!JMkQmeyVotyta~-P}YQU@y8&^l;~PS*nl!1G3ZpE;A#p1k|>xjO0op#vPXV#!v?gu+u;NZw%z;u?v`vZ5}K2O>IlBuyrAGU;N9blez;CVv-9dyQbHg3SK-nVN5Cqi3E<)EKY<FEFC3^LsCC7t<DRSIs5sCu$EVKw!uZ$-_qw276F+1smer#{?O*U68J)RS@^F!gEx&&u61j$F%c)i%H$!ELW;Q=Kjlq+4d=VKz;p`H(Lknv4wg)^XYLyCU<pLT-9T;?2dlddpwNd%HN2Aw*g8mVJG>K!6h_q|#Q5~^@XXmu7{O6u+i`ApW@<)-eMtg<mAjZext;yt{6-Vou+?;U^AKJ>6r}1IB1cSs=ThR-F9Wyiw8yzQRfLF7~G7%9tUhWWR23QmZlKOD*q~PsfC$R-pMw{#<;|cP8yY(WTHq)~*;&i|>QU?Pr3D}KiMsVi(A^ElfChPYybY(PIXw+SHdTG!}e|7Vbc!GhcOi`D9-lWrCLj|IV$XbWA#?m4oD9{?N;9``o2+&s22TV1rg@4{b%&+ksZ!W?s>G<*ajLwfg=Y{elV%K^-TP-C=KFO{P6YY?zwD|bB1OEIc7o%&-+JRLa8rTjuQFPlOvp9vsy~v8+M%UyP4WpCp=?V-t5IBXdi<_kC5goxSPEO2H%8SvEWZ5qwdMp|3^@&{~1kQA1rTo@_<g#vZP>N$@;x>^*^u#vWRQsTxes!6ttGhucoUn3xPcb!qYqKvePb2Fw;>>l)0R_OCjmL=F2qwqpUW9e!U@oh14Mt@`Y8J78bWwZvZ=^nL3@0`?wweh*7sya3%*5nV+8qlTpR8aDUi@ScUpr#X6Ugm?gv^R&_9El;Qhh<>kiEN_fuFWEQ$$@W&T?NG0thDTv|2C^ArTOcMC5vlp6y6$?{){6X*ynd$oEBs%X_W|m3pTX9Ghf*zlRy~TB(86`Dyx6Vse|X5JqdC+j}xckC5EV!@9F49~{Z4G{zY#eIV}2a(as^G$#!=BoU`vFSI=B$$e;vALq8qU6YDsE>x`4^B+WoV3)<qTB;W!0Du*povEe`RzZsd!GsVQsv6$Y5dNe7=&)Za9J+zhXsJJw)S%J(1x(N7STLA~H+sc#nAA}=U3H;sRXBH(jVH}QI4!3Bq%TG$cLIi3K<acpM5=ND>cOQ5P=pQh6DMRk%J2jg44^Uu*$?lOO7kdHfo->qa`lru6AN6naHn1owr2&jm^60Z8ntXh06hVTP%5O>W|&ijP=4NQ>Jj<kBpLAHZ7Hq33z-oWlcG>O5(D;M(9!AdJr4#z`+{Xsj6B_AEb2iz+vvJh<<EHXgM6Z!NJt;*N*=Hd3IFr>ij9>msf17i1sc4p2}(^5)igO~jKdG^KR_fRih*Fjn_K!lOY4>K^bLXaAB2LIxoAKqS<uzqkza8y!^+IK1|O<2o&LHvA3T8rqJXWWFw-X34s5#Yq8A7VZ=kyxfE}w?=y4mB^5zB_QTsGdpNO7>M*vHqE~3TLjYbZe{qU@+i#9|v)~G6f;}j(Ck^6tV*E-Dj$p<)zXfEduD582jx7_3&)I=bDHYYOWtyFBHUe*6<PP~aI1nlasJhU}Up3r8U0|#QpaccuK&Go@M@cv_t424Ujt7lj)b%z(huCs`Kh8Z~aH^uul`;@aX)ZyTX49vTf*!V&l860Lb=OaDAj(X(|DK)zh*-N_Vg+t;nVumjY8G_-m=42dEVLSZ_4VBmsmU@?SqOvQ~?-?nxpu+yMQE`&W2R0}ir`-;4Z-p3mS|nbD`uh8BVU-z;cmUV+nEKs0+jT|WIvvJZv>f^*Fd3~P@9iOMG<?M_Jt{Z7d!Gi(fjhrr3<3&M5a|einxQE(+m1`sD!EW$XYfBx-5lkt36{2x_Iqke=P@dDbG}rhe$b=NQ`lN`aTh&`@s8hoHM>W0fxyyt_Xnx1Vhy9sqt=_7$8NnVAp2n7Ap|&M*PMxvyfp%m(=QlZe@}4JiZU80&GTyKCt)C2a4hMG=1yUdkMLl~s)3G?9gi+c424%<Xkj~hH1Oy7bXp8cQnwRLq|vz@SmLj9D~|<_)N}8l#I|`dj4hk#5v3PdELf*_1&8tP?8EeD|5m@&Y-E<sZ3KNWvJflw&bE#bOq7N`;N;d6Kw#|V$I-jLp=(XW<Y5a#85V7LzX^<KJ8D{5rQiFyG{D=);&102d(1Uyj14h&BnUHNj1z-E=XG&CsK`ejU^(AeK#bU&awH-a2KfHlZo6Bm5!A3JGBZ6R4jDdVF$<3FZ=ji5XtI8Q%Wbvmp_d~@njXRZj3xqw3#<aV$iRjv8dGIx-V%$W7%aFCc8Xs58cuj-OZRRlVJ8LC`(dk`7klZ`gOBIgna>^GfM5++Y-};4U~^vXTQOA4pU2qU*iXOt;`0@Ng$CNP)%O7Qh$rv?<S3off-virVp={POBj-}Li}_L%huRILc^>sFSU2R_(?;Gvn?%yPvc+kWMvY-P%4K#L>zN1EZ$jO+w=*%kaibigSc9TzCi-O@dLB}p{jFVrF={Ao;i-JRV*`3QoajtKIjP%%uEDX(vc@eZ!MBH1PjH4ZI_3l#awtI+f^cXV*1V8aeBi|T}zsAW1BN6BIZ}Q1o$I^5Z7@?YJ?`zO&?wny*GD=L=)|@rN(hRmw}u#VF5e}6cNH#LIY7aQj7xF&YlCkG5nc77q;6|?~w_#*u_5d#_x)Qc3Ks&)>YlOmWNAebS+R~i&Bk_p9F$RJ`Uwo;EURRhv2q|pgGm@_-;{uc8JwOB$94@Hqv2sZ06aNGm2VB*fpXg434YwKsFXJ8xg~tMl3Jqw_$ewcTNDSY|=+M#IhSDX@vbk+i+l6_$~BBdL=;`9ST{Mk-8|Y{Pqs}?d4eq#}6M362fCm?1=}!;o%hs-pzY40yBFa)1Rs9-zQUJjD=oAin2POwwrSiL}UBRS_%m|5Y&VMFkB|sBe<BJY_{kYN^+!|h*L5yrA!Fn2M~L{io2_GlWjeNwluKRd@4KP9zZXSdNNs8TXf1$2sLx>B`}zb*hx@mNFo)!GKogr;wYPY5QW1tkeMPIk*@e%s}IWBDst`#x6(!X9*6U|W8Tdjr!MM_=_k<nC9py_4U?ZGmNpxigMDFrUueD?I6s}o4j%@3Q0j=!&z6FGO-ekuiItJ<_0Ik{*#@R41BW}_k^@f=+#L`gvriKZB!7yBHLF>Zqq^}Vdp%YHJn+A68n6I%wPBV(1VaJ{DxfMwu$^r0+ai8>iw*MBjnN?VKuFvp5*GSSU%e3mq7J;0L@vLD^fi#jYBcqa!R47)G>S%9xKW?B<QdNtB8Q0O9@OwZ%ytPq7*ywOF?dLw%cp43L7cGTK2l3b(UVVcfC{~(--Q*N`C(p}l$HLw>U-XWjZ<ms-QGdNmns4e_5Jc`onJE?JayZ^9y|3)VEb+%t>fd+zT>@7Sx1Fo-HgrHX`4DFZ${n(Tc|>#D^>yhmS6wu(D+}#R*x0|>Wv!_K>E)Ou@r#Vgvw#T3c+58qNFEPb4gP03`>Pvs`cF!CUxD`gr}6%)ZY>e{`p<tbJWM#L4{tETdq^jT&HU9qB=cZWYiXkbR;gcB6_%X-&8Z5KRGsv!3-y*avJ0yYo}9h2d4Top-N5X7ppB?s{vv&KYXUpyQ0$fM5*~eNao(jvlO^FGw!wKjL*VW$+cRu;1R?cfaB?LZ|kr#Itx*6ERtU4f>_W2{ncnQdpk4Ta_k<z6mk^pjk6TVM_b&G;|R;<S0Ks-!VW;wNrK)<^;#;`B}v;hJy;+$OdHG;fJu4gi=Nm*qw^~W@Z^%};}8sig<3v{z)r?DFuXVDOsubOp>jrKWeo<>6v2Lpn)!F-rJp?f|0@~;<-^m$C&)_7F~d(<Ov&i@cCW>@oaPPu?CE<3fj_ztf<6shsb-H1L;I9)@xJMTjkbqe$b2MK$}l=f)azEnGV*<^1qjh&z5fDBAWmf4LRxNHi5-KCS_e_bCnG#AF-jT&0(Y{U-#~>7T*xMLbGW?&AVMa1LC7$fkT)>>W!zv!c4_TzN5!7mq{D@jrRhe+cTFM8pkPH8?_`K$4W2p9-#0<_N%4IKUKlR4Kv|f)DBCnvlv)n=?QZkPY%ED#^j(9*q!sfy>ryRHb9E?e$NFUalUbFmmLWzh6&^~9G-+3`6GnOdDLe@>!4SzoS(?YW4bQl?3rtyQ?pyga!cOGrrYWp9IsMU7#-$sU(iDW8cd`RSO(ZTea=(Ya2klzk=IfZqRA&qX>pIR}^2sL|CH1N7^5Q=<k@yFrrpY2m*0*dkISm%OH<2Tn){qECT+NTs$C&dOHJkyC8?Wn2OVqxegqg)NeGbS$nC(c4x#|rgs^vb6wg*aOiH<pUh*-bZ3Dc2*66}bja}Ek9fY05~bcInhTo^wdjjZ7g9O?lT<BhAg^aL$KH{!0RB<CK8LT``nL9}+N^jLs5n}fM|$lvO2o1%fVl6?cgt<+?X`mS2P8>V2c33zOWBE4{hk*wbU*jx`rJG&vLsvTw)rW1i>EKP0yVS$+ODyIXcLvn))*~SKg*0VbLAa$BMgX{`JGL7kwy#aI+*f!|ubbEC9J&xZG6>W?iOZS~U0rJyCwoKIB8l%aB&H_v?1PCJDU_K|}QbRHPTWl5=@^_+&@<+o6pPyY(Wdz(3;_K!RT?M6o17nQTAe|aYVba7=P@px#H?x2FhtFQUqzM=%9yY&N(n)O(Hi=$d9^#esO^F95X9A@H6h!}f{bo-l9-#czk*z+dA3sFv1_1PLh=Oi@@lRITU9E&_$j*93e18Gd`iT}#uz@W{;owGTB7iJ!Xill<gQ_~fONV74dh;1Din`Ha+$4fa>Ch&o9IhGC_%OX<5Jh{#gS~GIX4T{4ieBT9boc&=C-{zIT38@&e3DsPaHnUklYt>6O?yeO9x+@A6MpF6q4V0~>7s^)P6a(LKZJC@C*F<i<)Y-W2eca{<2HJ?A}+0jvb|otgl93kqx+>Bv<b!es@~O#E(MYw?ko!$IZW+8F;=+K8<f*a(whvrpwBqNcl{jVy8;<0l?9TtOsgon7x-7iI@>_dC;Ol5d&K{OvCnV)38L_fk(N$fhYUbQ@snrtS_=i1+%U49j@>JRv?W#3EVx*Z!8r=;8QWJ@h&l6Yx3r2xFuW&cogBpPm$o-O4Ti=!#SqsK>y<ILl{vqWH@mo;P7<fEUjf5fhH}NIeD|<(?#HmfmB#-XDX>!~@F-9%ol<=wy`s|nraw6&T{_fzwT%5*v4udvO$fSmST@gdEBLXFNX3`Ki=7JGzf}3H{wsFUsa)%xKT9~3kg&E@7eBH$d}{r$A;CAKlgFtM#wR`a&~o}Ej4}Cok>1EH9K+lK#W%&3Qv@r{y=RhlgEt|qRvdw4zX82w1{*6k+7%0HjlFpbq6l$g{{uyb@!&%=WwZQV{YI6R6^2e~Ev1g#mkc%*SvlF9y9!bXR9H@9CiBNamOcEDSRfmCOW>1(12;YCMY3wnETVo`j!<DpyYyM>v(bkHL&|HxqKH}zJyF|6<S))4V$O*9$*D^eoisQ%`SXu`Qde%!^ph=2f7)M2!k;RTLg_oW_gG-m&sqt*AI~mc)Q1fEBk(Kj#LgI{f4PBY#X(r%LQdL)G3cBis|!Jlum{O+F_VPlozb>yi-QSyrB5f%NSVxwNvIu1U!0nLLI$s74GzoN!F3;De~W-0w?u<W$fC_elN?uq`B0vYBOe~gS^A*J3VcZel$2IQIUXwwSkmr^%my;kmO-p*6W>z9Y1`QNG*qXaKfdv4hI3gfRfY*8hO#fsH4#6<3`24lF(=&L!ZvSz@9&utbhw!wPE${d0;oTP$NdY?3?~)TcOp?A#d9sOlO@Ia?8+W?9)JWimeP($*oWi>P?@+1@O1d+1*`5SvIAd;Q0I>@DfY_TsOA~5T6SdzW7#M4TpBD3^G8=cM$%w@(q>qpX_@m+Lk6Q_Puw$0#T$>o>KN~@(f!EkG-TfV@CK;2K<!!YZ-M`Gr1~N4wRUS`^kOS@eb+qXp>dK1limRb64%-D?#1U1h0;?GpZ$AH3@<zpNvD`r%S^~ax;rZhzAe~{{g>>Lz;lGYuE)70p}sNcEksl;^2)d1me~pt2p8KP4sY8>AxM@#7D}pMNG9=S^@q6DSOxB*hqZjS_-*bsX&d!hJ+02f!Xzg5$ENQrT~}brCf;}TK@TWrcA8br#||KCkgABrnCB67MNRP_ixH4&#t}md#<Ho^EYJ_n@PyF{)coy{Q4sbq4~u6KJfH$)H#d6Y{CSW+A+a?xCfj~^k>FtXaB+eNNZVvmo=!aejh>WyLHv!p7w{Ou|B^zaDliwCc3aODLc?>BChQ=I=o~adGXoGNAQHHnee$M3qK(1hB3&DycB^KJ=?fZ`1;)OLY*JA7(?U~}h17g40YXY~IVRiHm*JTnGjRO@J9giY(17-T2v&}Cj%mmPCpK!c<DO#C;DCp!Kr1woO{dOIeK7)ilPX*K9@BUYxP!+{{}@?AlhaWRE6>?PV_>K-#D;uKZvA#6tPnLAe68TMv^pgK0GIVX#igp2rHzz88j8^XO6YU>Cyu7rs~=W8I@Nf^fr$*p&e%c%gviwy%qK}pt$V8EZ1w>s`#exgQNqnbD%xrWT{quROk>Pai>addeWci2NiGM8HOVaD(GuYVb`C~SJi~ql&-?LU<5icPsH#l<966x~)7_XkcgC2|)#CwI$cw)e`L5!lVJ!kkY9UXpWV0iuq~1|Hb2)&6co&!5lI|*>6Md6`GYuy<L2DQqcPPXZ^Y(U%`41}6+U03UDM=?Wh@NhX<+-~0<26gEl%cxQdI<J%dE&0}Cv0hNC-$+kQy^IotbH~o-YXcpwBq>qMpW{<Dx*%5AW>?fwTj)ugW)FzY)Om?I9k#eRDxeVJi3ussMU;B*5^FdUZp%7W<3UL9s<ZpJ~fjJ^G<!GFiRR3u@Y3#ab}1aepiVVzL@u&qym6V#Hzv$W<kT5HYYU6<S~nh@{r7FthXa?0`uc=YB2N&suteBPkIlCwiRx`R@@B|?U<2dN6BnCy>=v~8vu8rLzduC%}8kDPNNg?!RxJ9($jrLUfK}NN{%^o?Z?@OoAxAcu6R+as&X>I%&+ultyswo(`6W2_7gReZ6XdacX1x;%K^kZI6-3#X{lkfH`;iK-^WXq>Olbi(6K()UKZSf*zC%~Ioei|Qeg|iXHoY#OtG)hMK}=@&11Y2TT}FaVPqW)*N`-ytTfyNfx-yk)39kga6L^Le{QD`OB544ZK1J3yiGVc0&0ioF&oblGcV1_WBYfZLE3!n2h08YA&?s2jNNevB)T}P7E1*S)89zREBXzHmc82Y^DU7M7{LG&umVVIg|SdhfC{3>7aU5fzcty~!?tm;(|iI_UZme3%zr*}Rr;V}Eej%Jcf)S60xYM0fiuY_dHw=wmk`U2$0F<|`<IWN4yoC2`HKvLgG5{f06|ii%V7+r1?-@zK^3UJ3CDe{f|Zj27&*;A^*0VoBuM%35g12HL+~?vgewgJPu(TCrxD(R5U1jNtdU<1pn4GzWM-A8wAH3--Fz<i;UJK5-&D>_ZBTGWZx_*snk*-^)n?elG?2e4dG*xkJ#lD&zd`SS$Dq7f01%vkP1HQh4BzS@@Bul;2<&TscKsvnu(}ky1l&jnI}fbrI94@|J~lc|EFR&T8!;5z2uB=8IQXN?3m+1}JgBKavS4<EF@PXBnx^Az{O~SrA{uy4Lh^jPim0Rw0mEp5gR+!Xhs?#eILgNj)(D#Q*xzGUwJ#Z?!SF!Qp<qdDG@2z@#74k?d75CpHGp5!FM9b5_$gml?RcK20R>RMt+Zacd7d0k|LJRZwE9OO2}R53MiuMqvzSqbIABT9gBW5T$$@|`WdES!HOUBU=)gisbU&T#*i>lMW5zU71##VzK<4&w@71tpO3HO*O5#Z#0GA6VXKU_!#fxvj2$N*HzyMcjjUWj=om%?XqpfPY4=AWsWCP+j@!wV<!|})QrY5sJha2ac3)2-+EGu{JBfn?$EVRd}oS<odHLNZ>q-?Fw2(eHdivj^$aRRFj<~LUio7Sy*m`Vpi&R(aY#cQZtQnHRWdM@0;Wd>!7*(PD<^QD=)2~cWRUO9Do8%(qdbrvH|Wc}&@e&#d;VXmBgqywYY9gdO;BRRjk`+0hU#EEhU26?i<pl=g0)z7Mj@6kHKH6!&BxV7AtVNWS}J6vC~b{+Q^iM`TWNkm@wLxfebNd5(B#W(hhA1R^Jwk3yz>424%GVLhtE-|){Jdc-Ix)Ql~N>14akf;4s|4`T&m$D^!>7gz2q&NBvL4R2N;>FtZXb&a%>~+IWM>gu?pYNF&V>b;htUgVnsV=j{)Yrp{u7R!17VZJ7Z?WNfG5k|re+k!2w4+h17lsx=b>OU1Im8=_2G;(M26wMd^=R(j6YjQAAVPx}um`oTsCaE@mn^-EqeMa-$`)=V3m!nVO8eU21Uvi7i0*~Hrf+-(sriQ&#u!w?YPPzQ78=lo_wtV^#UO#k-dJRV>I#m3>3XP+#BSrnX2ZAYpB!U8xmezF<*EQ+N^tk^TSVm3!*L61B>M0mXgV0=v7`ug_Q)=DMKc-if)&hdfV%3;%0;=XR<Vw?2mK7f_*l-LO0wj22}%o$!Szekm7l<+lz%B8(p?pl6lf*v3}3u)2Ele5Fse6^<5J|I7X;3qN12HRv%44DgqDk^_QsfHy40-TbWAAdGE5$$H3!X2j??|sF5<U6L3Vi1e)f`TE>NfL%fG1bjdZ)9w!pxnPRkWM_yTeRN>4(<6wN0-2K%~Vtv8Gwa>4d=dZW{54z^auG#vqA*L}SDlQIZy7NKM>F?C)253mT?bx%w06}9(6gqX{{LM5)H)Lo8S?i-hBibyL^-)=8g9Bes}*R%p0X^sC}K@S40XwPjpo?!b_jsCk}RaP8sH_jPSpC_jzZA8|Hdpa2MPu{8n^?;%+AV`=4Cn?n<E7q00B@pzD(Z*Z=xB98QdnS&Qk&J6T25+rA!3~uIPjr;1Su8e9pq_w84U<rjx6s>#Y4y+^q5BxB;iRPiEf<fk#BGfF2JHfh2bunuo}OiumN0z?lgQnaYxRar*0^tkqrVmjV7(CzV~m(!ziwVt8iTfzbi4)&o{Q~+YD++6PtYUD@tEHB&Ah8)-1UeyXUwoFcQKQ7HBKpuaX=Q5*$eY4+mF^l1gN`W8?99ANV7LsC6X)32XE?wK4yKX8FI6H@M2g348?KZLAXd$m<`nN;S|#-9Yi7@Ue?rodpiucPbuYemUr<lT;8@G8uuqZrFJS4WL}h`HgKuP5C$r)1C=t@bsue~2s;6VKk$xR`KtPfj~B|Y9Aak*$SZ1Qp4*{|t!9Lx?-U_Kc$m+M%Nrl?ElHCmWhIgA^H(8T^ar^`OzhBN%dU@f!)T!=XRi3jD{k0~-VfnH5iQ`QI`3C}jCE;*iMo18a2h>GupN*PSkkx^yMudXT}Cn;4kt*uSm5>bUD^Ry_eN2L7($vA$2^pc5Pk2xra@rXv`kn*GAmvkkRWtZE^RpgprwgeD2*-9m^>xS@%2VnD9|f{XBWkuVR#a>b;(dPne9xa`=`ualNi+!E2A|6dBCjznFhF&ljg?wGQC%mcQ`F<AEib_8~x`;&2FVv#`EDX=t(76+0c^4MNRyDmzy^aQ~p7$TDKafoZxQVI9XPW&q0X`hRh`=lJu9;o5M5DU<|~_1Tn@NhK{TOf_>b&L^ZzY=kjfHdG&bQ010qZpb4o1yCaaeo|66(9D#u;q6%$N5FI3cEP7euGmYdLX?=wO#VLK;?>_&~Z*38o*u9}BaRw9r5!TsYfy;ZG=ovHOPvtFdnfvqKM1OarhvUch?XGEtFD@46`p?V>B;P7s#UE3*;(q1oKxEbbJbVUoO3h7u5XyJy)BXJE@UoGir?FsuDV9j_)50Sqfe?C&J`^qS8V4w0Pf+nmA=->Pdpl@QjMNE!65F2RRodKU3i|Kp-~(en>#}6w=?2NyCh4=Z(_dKi1QWDCArXYc%J_n+*t4_QM){^V1a3usbep6XN?cROAUP&ay6u2xIJUKOQginp`(++-bY--{@r$P-sE4$Q4afri$qXVE4rZq$JSHD2>c0J2V^h5htq3=k@HX^4HnJeh2R1_*1)qcZ)Y~<ZAA=|QbnyaT?+B<!Y$;e(dMpPzt}ps7%74P46uu?$Eck~D11AVQxZdGA=<QnGH{DlPK^rxiqiz3~?_;`c=#29OOpp{vQIA$HM(duG$}+S=#646KOO|UWJ2Y?2$6C$dsx;tz1i)NseUG{%$)iyc>OOM-vVe}~RQ-f`_eaFD^VqOKrfgm~?l*{!&C`RN>`>wE6s9b<27_6FgDP9e+p?a@F&J=zFOjVnj<R+LNfn9>>hwtUGF=O$U;~7xyltgKaBTJYXXa>sylf;`NF2f17c_T=*KO9vvsca~e~dxUuPDB_#NPOO=`2HohAC;YQO7}$U!nAJcH4E{lf(jT1b}{8ee8J)5+*)wfJ3qG7T{UxPg;A_Fx|++Zh$**L-iA`?alfaeZX!@#MZkqb&St65k{c9JS-)00kGw&xNM)m<nFY>wMhjc5XA9RzmAol=)*&g4z<f(mpP3zlDk`&)vGkq#9d#!qfy4P<Ui=3;ka=s(w9Ui(#hRk=;N};F!AL4IfWL36|6N))Yfg|ZO{!iO8i)Pso(&b6H<MteO4<By+erA^~pKu#8<~dH6c4lA|Ic@N%HG0p<>5?aL=_Si}o(TDvpOXYKJKL$kV)7?oQmrG|;u7s$&qGNE+okMCvUJ+*DT>R+iIR%LOo{R&TmlUN>T865*n&wDrq#g0ZfW&DvS(MU2#Ve#0<EvgAkPHc5q+%vnK1H)PSn7GgG)>b%boIUN3&s=gp%KYXNP;5B+UZN#0!dI@>rN)fT&1<!ReU}yN!ipuI{DMPB7t&M=L@H{sntCR`cf$m8?c-gpRZGm}8yU6}Z3L(%gFalo04!hlu>h#bBI|_`3^P{|xu=Tr|s`qVwm~Yta$<t}zM-(<qNYz&~@3SYN?eA0{Z!XmW?0IcU(pru!0cFoLMqc!Lc`!s#zjIh_zMRDtKp&gb*@;&jAVUT=ZLi~d6Md!~lFvuR8zV1bz_YB(<R4>5e0f)iVgm4^n05k*c{*Wgv<lFvXFiFj$-W^S_2p>p!7oa%H<I%(e}O|`_`%ABRPxrcN(G#ouX??55H$2|bUe2LsjTiZ9btFKOWLZ|EaPu9XlP;&lpo_3Q-&>UM*5*rIAywl_~r?n0$ytDKy;3(%hm)&L^r<DsPRG>&NZ)xvulmMClr$xnAI)Q)c~`pXOzKpf{5LHKsPOjee{WAsk778T!Cya<YL?yxt1%xYXjQb7L^#5Jo!7O$p6(FI#5KItibp$+r_d91IH}DPzr4~zk{zsZH5_??eUt~f@(k5@U-V%Dj-5UWH%z>&GUUZzS0<KID;VgeNB{TtGs|J@91s5I3Edxlj>e+oHzsS1bttDM|uUKz%_f<oSC22Z_7Q6(BDAR9R~U|NG`VMaoC<cL&LzJ_hT8-J%Mwx!AuSBlBALCa8zF=nr)Le#C)dkKJT%ZB$x`|C|~3oq!=HAi=&`;CwX8X<a2WJ*;5cia!L^=y+x;D?oK>I6b9K9wuEYbWrdYDw62y}&YjpyA?`NZnWyl7;-zMJKu$R8ezZT|FZCa`PO$3~k1^6=grq(4{X&1y#YQvCznPaaTW^Cg)OkYQj>|OpU_Y;J;kqe;%n$~~66s${_uIEdsG_is3Ikzi1652YwwjHx>Q9|hzt!$~f9V1>t?e&Ay~hnsKRiRaBE2`{YIrV!`tgv(kR6-`8JnC$b9k5Z<#hGGSdX+rgA7t_h;e(G`{X;zy05X`NCw4B?33{_PmB30N<1Q<;7~IgaZ$hKCWlvqi5j#l^}PCLB@Zqenha6StB$LVS;QGcM9j@|tYTm-sm8QV)K_5IWAPWu!k3*(h32SCjUNFbK|z4l<3;ykHr3$!1Q?io_0PKDIt;((LK5vZ3gAeVyt611kwDDVPV@ih9)3|YJ*lFkm?VQEFYPk1A`9j~VU_Nkin42MA{86~T3f06q}a|QoSN)^oQEu^5Xhm?Z8Uk46}s!FWq+{G?d?+K>2+h&d4x{p8`YtF8RseNviY$eNrN#bN|SMJL^Re+3FB=#&0i%*dWJ0WGGCQWwf137pd{|8F+|S$05>}lX%Z#FF9ee4Pp>N~UpY)WTXPU`)yujigHn42%ffIj9^>guUk~oXN}{2kNr}L5bnH;Hpp|=JT_h-tPSyt%bhIn5F@g!xHyVsO(RIoqgS&L%@}B#YS%A!wTm&H8XlPW=elSmOhxKV&n2`JSL2K8LZi~5;vH}nSx{XydtopcYx&xe7jkeI5WEu4>MIzNsZNbpyhA#iwS7yepAFIna5hK?^)GvHMZS64-5b4b*?fhp;-~rw_5azJJU%Ev{3J?`#(U(OajRD734l&F0x*$)!d>3#T7Yq={a70L_x4bH3kh&3rY&();0&w)<br@AJo#$0vrG4pt5?MPs2c<;p;lQjxUIJ_VFd38jsCM&VSamUN`pz3+w_(6Ve3eOMvuHh|^H0Kw@l$;ppfCTFn>%-}APNq4oaoOFTzR~%7(>k!=?qczGN5mG#tfiUSjga0(05nfR*3S>c9O7r_!Jf0@7GQ@WNm@VHXQJ5o1i|s^QAvD@gouQZ2?SO0XlTp6)n)JbQ=SQsy_2$^OKHb?>?9EV1j=Trm82MN?KakJ0(Gu#fuCC5Aekn;P(Pe0Z#!;0WCqNd`wC-`R+dHQ%&1!>YUTk6>s~JMj{=K%Q&AN=bTe%PfMN7cCVWJuHgP+o&Id7nP(j<+sc_u3pO*&GBL+IRchK#Og2>d?p4B(R66!9H<7Bg$MYHerc-)_&dJS6oobnMO{3ox5^uZAx5qql%BP*pscCg~^s|Xg3-(=Qq(Ks)*w!?Ss}AMlyIa{-ZZ;dqM$)}`X~{IGl+$j#by@BDeX$bzNQCk*7)%AD*}P}%SPv#K>(r}b?%t98?JdDju}l^;s@!B6E*mK3FP?QJ)2L0!G$xg_mZ?-U1q@&=7fVIER45vz;Zo5o2^vk&C^*0isEe#<l-kd+_+WmUV}a4g2ZSta+)W;XW>uu>7NC&&<85>uMAx^0=cRC8&4w#H8Lo!92qY2%nT<r_uqg#3GMR{Fp`)PQhWkjJ(*-e;5(M1+UiCUz8A9uR`Qrh(J}S14|LprW1}VR{N6>}x0l6FoYz~JoQ_Jy~7RKiU>9icj_4NtYb5Hn?aj)TM>jGIE$2B07j)-T5kh<ka;2En6$H@qJPn|+N&p@tVr8#{xczP-J_X)RgUj#qgI!=XYWRc=ec>L~weDSysP;IZtah#`O)O$4gB{^Uy)Eo-ki>Y7N>2!MB2cS+x=VmlMoU!0=#Sp(nJTc^xMY71i2O2Ghi55eS7&={2vmaQtS_-5pngRw;ccKvK=b3!;2nn90F{02!Z_9ux6bQNMep6=A8(3^H5=|A+$_10AqG=Hb!$4*C(Krr1g!5?dpwA5|N@Wu-=M88vkP_J0Kxf1+cC*2{Yf9axh1O1|YezdOWtBgzeQ()t$^M<r#<2Ocy)q}A^&NZHFsw>WXUm*=XK712CFL@%1{}w6HS**rW<eq#<a3sUTwDx==GGB*IF65|%fZwF5Kx?9hP`0w#EglZqr1FRgFYP6-6{ho3n?E&5UeH|r<ABeiMob6kskdnFmo=7<5va-gwA(>0~r~dfdL^x;ABE{f*vzoQ^W7s@xgHR?2T3wZM}u?xh=$)JF8x@9M{VT@j&YVTa78>OUcKpBoAX#xLj|2o0&UE$|!UwDnu1KKhKIvVJ%G9JK!Q<QmVn&_1Uz1K*b*&7p&GLeJ*_nXZUZe3!z!O5bND|Pd0w^tdo!!oE79k<{(r2UPL}VZ(W5^#`kSzFRN#m|I3+4o4GYXlZArg@*fbo50iw}eUMB{V(1V3u|6?$??osAV!@N(ne(cJ{hm|oDCQ_G1%-7_yRCSG4=y-?AVe@&MofsZ?$%*VwLJZ!OP`UQ8&z3Ku8%%yu~cM@M$ozwnFHR(OSo{DEQk0P2^W98#>L1wHK=dHx)GyyM-!x(dhbT~1Hi<|13`T6#5Iw&iwqPsBcRamg@|-HO80u6$aAu|G(-%c1CWU%w~hge{&<KF85lJV1s*3lpBRqF;fu)Oz!U(8hGl}8V7RhiCR|}G6O<J-n95RdRVtNUgm4g$U_g<I8j*;vNW&Kb7eKMro=w?iaoT9*`;3iMao!BBkzNec#ccFviltKSJmp8p?^(=Hm#Z52YOO@!Rd1JAPRXfB6f%YWI<i=xF8!;5$U@<vZVFDmm_?BJdT{vMTTOgoyIhK&_bJ`d>3&WSc0Uq0^Gc<X174Qn#ZCtw9vmEa6GQw7_l*RAK9E5`338{PyQl8I!R3r5qtR$|NuyA_NHM=tLamp(C@SEiGSYaphi&|i(lH+>SC)}E?g76a#@72m`c6bZ*ysU|-KZp2`@L<D0P|rOAR3TIL?VeiPs21zezZc$&&N?ilo%-%l4DwkgILB$LmVJ5G9p5nG#~&}t#QM`p<)S><FDfCC>q5DgitqT989e(^dvp}MUH2tK|hV!T(LIsGv;loqaoOj_>-#Z9w|ePt=QSAq<jV{e{gZw(V`AP%~r}3Bl68wf;jH<E@Fd)^>Nqao5g!kNIChS@ZF3ouD(r}e7Sv;2P{J^U|*i2*di*k4Y09yZh+^e3yh<)xt55G<OfLMJ(Yo`6VI9z@X6n*rOEoW=}busJ1G1kryv`Xc$U02d}tHf!aKqF3RO1(ro+s!ID-D-0?ZyXncsd<e*;or6Hc?J{E2Q$VA6hOya^Wt_L;zqd)KhfF)0Mvh;S{H8fT(g)MaWgDR}yQL#l_ds&Lw72%*`|PM~||3{$`9(Gvx#&kFDb&I*5m>iZ3KD>8a8eEBj<j!qp;33GRKb`(S8X{EJ3BICi}qdU+F)?z|UM;L|nJ(Th{%5SJ{!crwJOl{0SnrQ2@40CuUa0$$Y0VFtuYl{JsLXb7rFd_FjgJ)sv$52t3<WJD{OLhDo6cD$dAyIYz12R4c4DM75{V0OW%?2x#pVS_p)L+&;MFs=5fmwxW1+o0g>UL>jQ$%PM(x%TLZinsevw0ZP?Y~xJ!#U9LZDE(u>^NsWGkz>lnH)PF>7w8fO2nRH>Nl-K8inF$QWZk;`8ienP+*a@dEk0Rk}?CVcD4zMbkiP89{K);Dcbil(Wf+w1bb!e#h%|yR9_=~OjPdxwG$7|_cBI|a2Y&RXlfZcShK6XWlrb>q96*%QWTje4j}x|Pap6*WbR5gsNX$EYbtYd&GQptBEh9gN$Li_tYG-n9!k8@h+PRlC4NV^%2oT}1$jA}kWc{S1wvEWL*>q$R-E$P5Gfrj7Zo)ydTXyGH7Xq;8C4N-DnYIJ=PC0Og|kjbVbk(p?n9(IxDztU)V;P{6!3`L4&D=vb_v<|2oxDaf(?|C%vx2PFO((W2F9;NL^DbKQaHaC(WKM=*(NJBYeS3`PY*xEiEyqI>IhfaiOK@7Sc&JBq+MlIHtmqrp32ipm@|%oY12EGqtVrxn2C=p;21OJ_EV9foEJk&J-VOUKQd3x96dsyC6)_mQ<UedNJCxH>!VykE5$-9iU3#0OrPqRuPba_rx-L5-C%Bo&3#WLNoC<!knMPXF~puCs)UxwucAk}k-MWuA^3TM*6Jy>$iif}utAyen#uLvev8gUMKX{riox~oeUj{fWsaa-Qv5-p94uPr945$-7(No^jpRyk3}NN?7U3Q>(xeGjU<@<#)|$MyXdf>XZLLbA*mhM0oDdEDHV%-1AE5tku)pYB&SMv!%6co;*>*4xPsT>MJl&VnOsIZs(BCYczbVv7#XRK)fhb4zi^sy|_;KuzA!40K9>%BWZiAkVIa(io|8-~6xKG5=4zz+@Ay@B2iv1Nhkhtjj{Yx9fYfJ$Cu>D%n5)w8ZbLCrI{K~joABJeTkWKLG+P^hyin~p4LnVkA??W?ZF*zOCWe$)8(uZ1E>)4CI#Zw^d&pgoaQnkBDuLTbVfj)<KU8{64UQpkyESnPAjq~mq@0~@WR{Hc~ojar$m0>q9xn)FI8Vs6`$FlExPE9v0?}&&sJ*ux$3l*D(>~=sV1uYW{d==i$^T4)fSd$gZz%g;7<z&J;`7;<#cYPr?hf`L9bmo!^*ieO}Kv*u2(`fc37Y9gW&D3rrGt^Z@_d{w?zRpy4*-Khz>6P&T?rBApxI$?<nK~5O)&qM4hOPlBg_^wD`ia#S+jSDyTRjY#BZd->)z?yhM9X8XJw1MR*W1Jc6}$yE7w2ViZl)R;+7}nLhaduBVfkq6%>T-EG?-vC8v<y(cCe%QvA_pY>IKuU%sf#xsU$$NJR5`)TD7ohUtd@_@y;b!g%a~&KcO+C_#LyA@;8IN9%U-{Ao{9QfR@a&&xF^s!u)lD#uN1gpVwjwp=rVxOce~EUxbWiNvtXoBM6Z;FWp;=``#1Wo_juRA_Q+R_qmj2EYmp$NK2S6e+4EY?3P{(0WM1OcN-KEr|28A7#ya};mvtnGbB5pj@z*Ll-NsG3UpZ0xB|tDpz4tk<SV~3NPByA{<p_YB12^14~-e?YQpJ|&!&syYeyKAD04HeHb3IuC&rrdPY4`ry*DWTD$x{W{=cYowZaHvg@a&rxoSiYur8OoxGG#xTGgChE{F$4=kWz#nx$#cmOKPca;F-wOF=%ZmU|uH7R|wn!t1w1wO)93LeT|q+g%j0(>JwbW<8z3``>!y>2NgN7m<+mG^xu);;)mw=OtZiqL(YFUt&?-M&Nj+#|*(9^}NUdQ<<l0hCndL42tZeoay)n52Yy#++pthFCOG7?B37YMdeq*-x<6>2tOwm%)L6TTnX+KF%fuq^?)Ok;cUJY)rX>#Sy&OJ|Gr(njsGi-Oos8v$6$_%<Mb{*1Z+SqoEZG|wIV=*LX`{I1+K@@F{Xb1j961pcDG<W8?J>FB?Znqc+vN==(<@=!}7cu@|0Ej?uuKnlAD;ZBR*3(os!;z;5?ZOsl>0etG{Nj2RJ8(l5f7tVSLx54z$Ne4=?|~xt>M){7D^J)XphncU?%j3J5blh=d3?0lhs?AfcdTyzt1N8;4Vv88Y_h^TMTNcIhPm?<#^&B;?r0K=CIBTo1ZSq+CBLhKd2?rI1W2Z?ItBxWsnp6v}<cB@6A?ZO(2su%=P;AxxUT&oYjIK>6}lvLrlVb%VVI0#njC`wo2PgT1*L3oszlzH}qr-(oqXhjM1^z|95_FS49%*|o6etQnwU!(P2~@f6c4ZDX$``~n57&%5*(nHz93N@PcF4mz7Et<7m>P(9$hR_9PaKXWtBYElUBLxEIpSiT%=$>T9%WdPz%Ts;010hnC*S9rxFFj1c7cyBnY9x<d2=}(Ag7W1lgL4)}ZGEzSSOM)C8i}c&wq<|t`Wi}jQaN(1W`L_HQu=a!9Va|#jZ?qK!6cv4=$VVIm19B49aB+8^56Y^uhl8Guk0Qv4%>-1gW}qwCew1U%hIYO{ipzRS)s|RrT(RhowH`bm_zm=kJZI%_FBC39NMy%5jtQIjBE+QmX|0F5sqvymc&qWT)iY8=(UfC|lc#pNRZLl|<_-HW6w<#-f)WOxgtHv9<+<RLxbMZxy_I}Bo=|N852@hjJr!djr`z*Mz{?j4v0&=B{&)Sz$fc)xn?MC!ATVGJa;klonHMz&JL){dAk3C;32-Jen*Z&Y>4SorLlsR7cs74<L(gnC_)fS$oX3Xj_>o}{k|RM>vIU<jSoIjZlUWYQkn=n;Nb3qOXWFnQe=epBub8U;2v_!F)}J)!fueMREm}4W9^$XH&&X^O75tPEDN?x@Do$pKp?WGF;+730Y^~?Y%n|ZfF*Mjtm&|2II91^ab-jdo6@>r+#xM3+Pd}x9G3$EcZbxeYJ~*R5aDntn4yFpV@*%agAvP213qxCbanO4=ksjgWtcpxw$dEKbZMT}C8mU=nb(P#@i<W-g>T~81cN5GL@$%b!CS?4sjUMs=BUO?@B7zJk_DTdcTlevuJ9N-{2^wfsVYXlUUNjP=p9QFfGFMytiQJzgmfLE|8+ENE3Zvv9gBc7rEp*P3m{-<4+E3tdd&Rq?z~iTy+Koj2BcP;bPCPd%%D@oTvv4XZcxsEc7TZ4Po|lwwIy*B0!5)dTRuwfI%SR5k^M+EpL=ag%pG;H6An_7MmVG>Ofe<X#Pf5bL0}I`<nX-RoVSYFeC^Y&CTcWTy(~%t~lGc$HyB!oMfFEcO4Usno%_YbprnqW|%GSaz_vs|!K5~s!;-%}L0oXIeT$Knee=2@D?Km5SI205&WEqWhkP?zcXcWl>Kq<L69y`k^tbTNNgSl;LispN__4#SB&?Sg5NIX1fiF14IrCE3E%ilMG*-qtVAoVEcR?}+h-x;3GJ9)uxPT=Zb(v&<R;aE{Z%k>;mLg5D4903d(q~-@imGlD+^PQ)j0&OHlIYe@mxA7Ea(SNhj34<HbBq2xd4om7O=n1tkNb+JDX&k;I(p(^FyZ>mQw5PxoVCaHJ__hM&0<QlFXh&o=_Yaq?xBaK?1WyYtmz^0I{n;Tbs<gANl`sR*6jElHEz-iObLO)tdxC<Jfu942pD~b-UXcaeCJ~0j<SG{KIq+q-1mTbkXrPM7f8dq&x*uh<B*gRo$gYo>9{q7#F<U}OmmHyshNlI+Uo3xl&3fKV?whj3g>ly0Ih2vO7K-|^YN%0S+SCU@-iGwCi%Sd*L>xj)zAR<l@Qat;nHPm&*efUn=CPO`gpXS8%s#+(Y^wzes}}auSagmq=O7j@)O-#EjuBa2R8!dMygs6YcNXT^`s21h(tnSt9*7rlA(uM<3D5w1B1~R02Q<d`&~YY$w;lCTCh95<z!5W%_Ny6n=O{4bXR}!a;oX!b4dPi3N;|$rGviNjglu(mA&M8Eq_PRG-U3AJPbewLS0LOh0}CLI*MzvTyM9-IvdMsvfU-sWc!YZFDjYz~oCa+*ZtJJRm0;Yr^1N;B6AhyL7(p;YeMm>NW3gZ$s8mBwEoZ`7Pv-SS7T9x^dnOzPTE<Fjp;Fua;)}ou^c%70xHW5QD#Y=0;PR&lS0)kdC1Zxi<PC_10omvj<`mCRY4~>$l~Lwesen+^KvW(M&}R_i-^lAwB$iHBT%L5AnX4UZI6&t6*~coC9o+&{m3TRr;`z_#DWXnIny>i6`j`Y6q}9wsGp8fHjwkDMlxudYSXmqOYLVoeAG<TS*Jiu$m?(ZaGfBuR<vV^&+lW}wX>fG(#!QA17z4(UfikFh-gwQ}Lf5+d7cB`?C*aWJIFBXbnXZd7-O5Px=&3k)6b-a`)Y84_<rv*rdr}pNwO-}E&PS>XI!Czaxx#~PU_4;`)9BDVU9gp}ei0CXz6S6CGkb?56q5v%BvBF4MBsNH+dpUr`$X8S#NF^BAwuthdy=KUhSw^m5FD|}{GQ&22Nd9l_yc$l3)cKFQh022=%6zaW~15bwE9@&%1z4ZHS=7d&>UF<PJo|C&&`tAc|UU2Er?JS=wzBp1yGu?5jhCuAlWFDl4~tTw#{PnvNTuyEdbabq3}Xuzds(<CpP+da-Y7<8hZd~O736Jo0^<<<Gq>&mo3jNSfWj@#JP62an+<kbyo9;fu&Ydp&n8O+T@M!YMQA#pC)%W6?h8Zc^C^Ul1kl|G2MR%`@v#9-zaD@(%Ty~I{DU)rmB*~K|e`>6<w=DxmS;8#DzpS=1pmWpS21T?W^mvGt4!lbS_p5(faskF#4v&;)^M_Gxo%%p$rjeyFV*Z<Bt83fP!y2SfE2Cjy7c}Zg0d4_o^Z|p*W@N{ENF&UZmrZ(tP@Wy`A4K9O{HvdQ)5tK{-%8z399wql!bMLvt;Wmvc)(Oe6??`DFag`LTe~g2AQIuvv*zbaF1orWC%S&~L$JGuz+O%Kc=Cm*pjv#!wB(+4(subgW()w6XAE0R6>rQr#->TjWn{r<Ov)!*i5#$+Fw<v+K}jk#BdtE|*Bn={_(~VkZJ|+YJH5zPNScZ`DFKsgCGno(GNSh84iKUc~c=rVm9KEU|kyScmn&g69Jvj8?wFg|87l9VpQ+#uP|<!1+?xbe!38X8<QQGfG_6Lx})W@R{%3Mwop74<3iSsJYM(K~xW{jCd|+rA=i94tMcvt6UNflPQbiLR9Wj^I$KGv;(&qdW=Sc1oh)YJxr)Vn>=)wcS^IMDupjkJkRD7dm8TscT6L4ZThNMFwjOHCFrq&xPj%GNG+kmqQbYY1giWk1t7W)v53Jn0v39P7l?;nPfalnS*4wep9EuPpAdE-T2CHvPOF+xCg<*Hz`Es%;TmCl!QR{3kHuEhz0*p^J2z1?(+a8*^%%Ya)FTc(20WaXBH9{$Javjy3Wa`<l}c=voS;_Q!ewE*9KA=0c%2}YM0VDejOL=^SD8=l&_C_>%;88Ho9~V-<kH(zcdTm4-6BDgh_#skjkcE<dN%;-M1G5^FDRMgan2nms6F76{BpH%nM=k1Q4#aF0l5uZ>ijq$!wH}>9^a<U9OFGWGti81?q@oK#6(sOhTaV4vM5Xy2@{O=4kNt)CUdgeT@hdtiuNj?fdMrb%~0wX9?VycerAO$h*Qd6-R8H0K>dQA6x2~Gd6g<K$sJUTZgE9yp^ZwBD2NG74ark0iUcI)3UEUP<!N|IC;ClQEAPN$1kt1BwiOb3V#HeLLXZ<-IKbPwfH_!*;`kpSPmDhydrVn;cqcg=HxEFbyBS}0Wi~ag7)qkBKdA5_*6G{$;4GG&IEqskcUBlsUW__Q=?#uHlgoS4as}0%W@4C;QVd>Q`zl5x))a&ZR?GZBsUVP;Q2VSmKOLD#@FrfPYjnzyJ(3i7Q0RE_1Sep#44qD3n-fUqFy9_T3RUss_G;Yywpst=oj}6OGU`Lq7nP=ODf8y?KAiREzq}<?76e3>T+kKl&^#o+&11X7SpL%xrXo2kKB&eV#6sZcnLtVuPru7!IyOOESSi_3f{DWTll?3n7}|X-pz*qfvI-eda1dYXedgsR*fRP8;w7ySVoN!o8Og8>D7o82IavT3kSL!-)=JtrGOp|ApbHqWa3ljE@<#bh=CrV|rIKSN+!%=E$$O=os>K#iDq4SGHGeT-v^|>b4_yOD^?$o9Tb_ITwTV6lrBky44y~Pv8#*6BT96w15-T4CD_U>)2EL0yG>wuZ3hVcCAm`}H<fLoypxTSMxr$mwk!@n|x>mz>0-y$@HubXiO9^<UDZcm<VzHkt7I1GcFN2bYb{|Bywq1RXpr4cat?>>z_?$m7xcx@}l0y|y6Xu+$p(09Sfq#j^9wV?E5UciyWiAiD?D5$^-~B8YA0>|4v`ni+UUxWrajj#h`homa2ZsVWq_|i!iyD-#@pPs+(?P{Bi8(^Etl@~f-hL5~(5xVW`XQ2W`t`llMu|i5M7~Q>Bn=aUCDqbVVJHRM#s+70K+7;eMKJx~!N)%Kk1tpGfXL_jV4(m`d8xT;GA0WBE3@VFkLhSdSjYc5<2T$-<RvRHRy;|Qr?afH9?^A^6I3&G71XYD?5HB4*p(qWP@+JlU-;{`3f0n$84U&kgxKTf=zZDWl{4E<>9W@h@dWD`Ufy=1SAn3av`r&(?XiUXi#)52d_z;}|4Hr`6c7SBy&-|JUxv`@|HFUgzEDy_O;ags+y&pGUzj5d-g}ccQB2JH$YdB$n`<cV^=HS&6MVa!Dub#ot{_{Q$c@w$Ey_(o303<rfj1D5z`jjH0;U#`fLJfLRz#BSMtlTGG@1kn&~1nuWr&G=0<{nbbcWj)B(w6uAem#PGL6i%E#%VJiIdW`_do(0k|pYjlxh7)^_Z!*iDC2*Y9WZ7vzpks9jP6+&Cv!kSOIPF#iC2fp(6G@)jbuo(X3L!(GI0IK;nZ;CjZA~NZMwMw()d;dZ!dvHuUntc%oS+MUp(I-AQwJ7%Y~bcO7?Mn6p#T0}=Pra^I8pYiui>^Er;uo=lYFvqke(@e5d3k?@KEGQ8WnX5c2cIw}v>`5w$|I6S#4P&wtdaq0*F0>fy*vqcj%H5X}I7UV$@Dq^W`RmY0<8Lgx_A3IfycFpWQW+9_$;<$?O<V5a&<f=MB6R-SFXJasojG$Dj3;>g$FxR%ts?a~l?DYr-tXf{r3@)XJj@q>@@BmY@k~Zz7-xUO8LCIJFg49{JjjknFY$uD2Ro>;FGY+*|*i)>r{2l~_jql}ntczWFRsI%)DW&yt>;;<{=`eQ~5#=F5sm7<g9UF06kd3B<TCzu}ii=3jl9%K~^hI&@#NBQi&>89S^R?4TjhjiPEhzlU(?X{=X$yw!j!L_4UCw(!CmoLk4;@89tI5YBp33AUmEoCDAij_vIW`qpozq(ph$2c30;U<ZSm`?-khd-1X7;!~&M1qH(|&o)T`TFJa%{_SI9Z3@6lGnsN?&R;h9QamQs?vpK%W!|LS*%7y}bxAD27AWV%Y(&b44qDX__;O?acrA&Vtm#sPsr}JuALg)o<LapGv%kZY77h8kng2fS!fQ(3(xj{P0{K!LRI}nV%251+M<KJ!j`SZ-qCUe!uJ}C($BjsibIfl0HHl000wWld;YJUxhE{m&_Ios}W<2g3g#1sMyYL*PvBw&K?vH`;v1(#^N#ofva_j>}LdeW+&kcf_+QKTw1~IGwU%^F!>bHG$R{LQ<$DnbRt_$K_`o#jO%Ybx?m1PdXV579xQ5ee}_#v^zd;h3h;wbP<#d>ViQPIFbG+ekwjm!;MbkALhF}c-d`)IBCp){`tn?J;7?uG+pamCSOsLgrW2vi9L$)rrb$LogeDX)jZp*7l=)g7VebhT24vQkUzk$x-l5C>oQ<hM0`@Qco1i_BA4#UwFe!YtOJ3ol($mwG63z~Lym%2_;)f^0>C)$Ia9)Cd3h+c}RoxL{3$k2&^sw$ZZeed$-yw6nz1MX-d9aWT04pmDmi4Z;5B(x9w{PMF(+IX9or(T2t9HD=+`U<-XoB(Vs8>*~*3lo&k-Q;NmuA5dpno&?1D}bzyRAGv&=M|(GM?7Q+#GX`EYxEMmQV^?BxfTD<ZNTZK8kUz%~NjLeDC1e7A;}M7+l>ROB}HmaH6K_egz^Rp8Q12rbk$>?pg?S8dd3oDe_gx56T%NR?4#m{RK*L3ktHyXDgDiht7f7%|z$MIr_l8$dn5sNuC6#@-Ky)|6!jZRh;R@fw<IZHO0EMD<>|SYT4DPV#bz!O6eY}!)`vDVufwV<BydBfynDkM%B?W07U{FM0pmZ`#$q6R=h|4muom#rM{8FVfNwKU=RpNNp~u<fZ(9Y+zOWk@>HVhU(4E%AQsOsPrMaN*suVj@bX);f|5j|br$&(Qv&vsU~t{urx>+@Oqn#CDgw!RpB-}uNVv4iFA`4B0-jZSNC6tq*r5(a{d;xyJRbv?9HlGGRh*dRq!j+Sfi;W;GDQ=yBXn)lEN)5SsGIu|NO75U<a3)Ro}s(PbOmn>^t%x$3}YJr&5Aw<lvpR``k^-)kpDaOHsc+ef+ogiE0i9Gv7l@mR<|n3{X`jvRe?)zWjMKjuvSsN%>Ha7>lK{&=60qz&&zcVVFT8j_O&rWCJ9QBNrfd{NvA^xTt6kqDnTSo_AR*Ubp%Q)!|T|S4n*#1y`n%~n?jVpJBI50g@f5qrf*^hD!4s!B935FcN~>>;CYI0d0VjtY>EgjQ%xR0h}&?iAs;dbaZEkd2|^4G)WXi<bD$TV*E<scz$s$=cepyzRH!fS3Oa0!Kywa5cyxW=XqNK{Es$ZVza#ukwvot?a7Z<|wS<l6WzxDh^oU55{h+#pX^e8C8MXx-iN2KFG#d>yEdlw|03CuHhUS2BAksC__*shYu|uLSPsf}Ck>yqu^$XPc2%bqwDoqc`qnW_Gp&l+?w}INfnRwqi$LOl@q8aBT$Dkr#WO8nbR0X+kbm{%N70w8q($t%HN=3>l5;>)^!i(il8U|i!aXUMcLtC1PFd4^x$1GH8!gnOtr`3RH#5$vb8L@R7*zvm|_6a!Da1{&Fa`aO)RZ>~~9A+}40{hmm&Fh-&3(tJn=j;z+i^LgV3e>$Zd6>>E;$ZBJVl^B$9Si|ep)Uajzdf27#`MJ=`-md6WP{BnjTC2l!@*Wnxp1uc1#<*P*i!vQMa7;d%*;E=@FiQUk(&|rk5KK5a@Jx~EpPF3t9x!=5>mcI*P-H~Zp_Ks6T+7}O6p&CVruKxM%eROsW4SAg(cQ~Fi#=U;x&x0hh>+H+8s=^K;Sq8q5kFpC>AJ7XUua#hhk7G92?y&Ww#-JPf-sko-auu08t21<nEj+kr9D)MO6Y2;wzrJQL-~*!#b@CcT>q`TBi3@;7HJ^FVFuZMKNcPeCHr~7V8jo7BN{Nly0;RO$q6pp;mXt<T_0`-g-(Oi_oQy4gPwHUtnGBtM<k7AUBvUWe(c8EdKUE&TF+ffu8MtdMKos$^myBJS`EtzmFTEsPq8i3q9^(K>BXkFE<UAR+L)IOq{?Md30_qg*@f4pZ15S$7V`*jw}6H4U+;T7lTev98IzY=kXh4TPNw&62v!nv}!2U9pX>$+iza-hBMy1j}2N3SwkuYf^jJy$f%HAh0X2^jAcn8lPdJ~H-P+u<Oy|koSFQ2ISSJ>vy|b)>s(N?JEP4?L(7x4Hc1nY>>73O%GnPS<7Ja7=oI&REIkoE9e5l6SMEl}rc@-2Xi=$41=)8UEJMGL5)N(yh^)iZ19;gpiWgbh@d@ciNA*ao*uV@yOzkcjDPEm*ici1z;uFI#7wPy+#MEBJTsZabt<xcz{!4CVL|h^EaQ+d$57Zt$xKs})zEZn`QrSe*fEVrA`!-l+$+Y2JQS3*y>^;JKyI%tn>Ymnl1r&{l<dX!ASZ3K1=2}pMcSpxap0+T`c}zxs*x^1{JziLo6W%OMz%|xo<{mU|O%3x-KbBvfmTXvAw6>}_?sI##Ul7Q$T@*|3HUU_NO!o&ef=a*!w66saI4k&{D?nJ~J?rCvhd1CxpXKp>`zyZsh0W1B^Ghi8!CU_NcQ(}Y$~R)==8MVA&X;;ChhtQADJETVZ((0aFPDDmsK0Cxrb`@+wr{HjDk)-ttkFe6t5)ig!ZO??6CR6aXNK$6E7EHG*dGb+bO;FQY$|?}2$89VrzX5h)ksAkSFB>rv(6dz=EBw&8nR-cZ8>NFF&B&2x2Xax$pwH2s)>?NlXwfvpro-850<o;ZDC7}O4WAjHr$?Vgq?-kQ6XV{LM?n%yVNrmjDKSgJV66TxA64Rc~$sL10d6hVjbI+aj#d9!2)rL+hao0vNJ?Ech~5IHzo#Dy`BxpH`!FDOR>T)x^S=0!U%uo!boP|7K8EF$z5mtD-G;2$D8wQm7>&O-602;!bIY&f*Rq$gqDy<q%VS<$oyu$SX^=t;dTH|WVMY3H|!Hg_^Y^^c7!vibWu)NV1aV*s&DkWY2g?^*$q__AYP&VKSDjqeW>g~h_%<o;#PCon7-_1lq-v$@pX@9fp`)WQbomkjZ>uy#QG+LB5G;C^gH)i+sEQN<LYM|kD_xdPQ4a`EG{$FHe#6LCMGV+!_*!kt0hc`|7!O!+8ryURd9Ho17%2tU>^)M;HLMX4Blxmu)S9);UV13EvGwh_2h{4<rZj|L8)nQK(Kwa5;ZC&|I_<ap5l%|6q2yZT_8;<!jQv3>v@f{hmccvM!4S!t+|_`z7OsH>uHQz0jAm31{LltFQhzmzFa&+><qKjMPGf}B#K{R<(@RuK8^GR0X6=44+y_ea0FMq)pn^g2}Y0tgsy<r#r?=cA}NtT5&(Tw3ZIm>EtM0j|5XiyA{XC5b}#urhLde#Rz8f~O~XM=pH=r~6EI{R0^CDiv94R_f%Cw&r5PZUpKV(nKF616ihRJO3r~y44R|<46hC>VB00L3Qo;ypz&u-!880jVEu#%C{6c(eiIp)4fd;k{7^bf{?Q77~y+lXGFT|X_Jf5w42>H`WCJqU(2%-?{KgE`kx8>F~Oi)kE5jX)891iXPg3=#<a}Sd-{uv<116(5{WXRk2^AXFn6(nw-gm|F+MYU33Cf>^wD3e~PkH1UHDWHpW|2bXRi2%+xnOdw$_JMfa%Fc&_Yor(8B^g@ryw6so>X=f0%H329&#q8CjsfgYjwvol`>>qRo_UO1aW<SLmJw-5(_2Csv{D$7zx#@P%2h1?w?u|pQm$s{Yv$8DKku^80ecI|vY7&-jX|oZq*@jTa%1N~OvYM>u2i%_ERtAP6pn9iXuXTQyBn|UKS<ug#&-2lp*&<i#IwouCR}~*^-PS7z{ePc_rY&xyTkE2J9h!;&l!x0RmOw7UEvIpq!}8!aRHy)+K>ed;_AQd#MTG`=aD+F1N4oD2no_Su3JTGHbd1Oxir$bUU?v0LM~KU{&m^ckxmGmMMRV!p(u6Y!};Nkj8JI@jsHQxCFI3UX~m>DdPzj`=CT+JsC*700FppM?bB;|Q}cdf71A>@32u(nmYIlBEH$am7-m*%bbw8%ls)oXjexq#<6=X^#SSE#GFAF>BGNZYA`yZKqBD2KvCJi*(&Bp6H~eD*56%I`<v)il5$!{_z7lnFv2{`aj!IEC!Js~PZ-@a1bwovDg7S<5PSgs*aM-9u(3PET)u#+5jC;veO<#)Rp2X0xo*Gcm+R^ikyeXvT;=gpf&0>?XryUDCajkkgDB!HChtWhQjEGE<>&2}%E&)>I-$k&LtXhsl!d?;-vJ@8&wsNDNsx+}XKZl5zP+=$opK$(9al}K9rb~4y8vR1BMamcE2YtTOEO=zAf77^QP^e@<2ROG8S3g5%+Bo6+v@MWVlM%cWt62>gH)3ZLoW*_0<8|w>Gy{SRrpK-g@bNV-N9F)~V31FdXkr9&ormpLj-BtTnz%WxY#4clgoiQ%H~^`R9aYn@v#4yxcbl`FnFmtuiFSnlO$ZEKXqpE}n$tN=B#O!H#AUMss0f{O>IJ@X{lBjb5_58@(-85r!FN|Q(j_N#FUKJ62ST(_)!#>b({fZruslpc0h%9uA|3!;$a2y$I^~zqs@nQylS?U6N=cTHKk@zl-}(>&OalJ__W^X6h#Eb*jC@MUCAzn)?pMcF>XVb~AfHClQlCbHkcOMZa37zOutQ2A^=C{ZBQuv*S%gjpnrJ%<S5dr>!~Zd;_zBqvwWsQg86zH2#dJwA6sb?S<nzQE8sW~|a(pidt##_YaAg~mS<Fg5j3E=^2~XH)slkU$OC*XP=~vOSdU9r*V)Q0x{!A;b@~Mop9DUWasGKW7VKe*#50jQEB|~F9Cnt6}SxBoZVfuK8YEvOJyMl8*f**OuZiJ*rh=wcYxJVs_GbUGDQj8HhhzyFg;lY;qlc<6m62)pqByp33EHTN_@6Y5?3QsDNr!#h$_@jz*K;7ItLKs^E2`jX9`e^ugeqso13VOI^;+P;ttUNtjmcayv#-ag3Xs`eYAuJ6mc$OSz88u~BedDqcmT0eY=)K1GX-IaD&ns%W=^4{wLoIHysH&=+swURrA2d-hQ<-hFkXpPN4s>|@BUO?>0HHuAp#+y8CG;SKP!yxV$fSf2NH_^@JfK0ej+bOp!loiwf2jIT;!@a)-AcKxj&Y`Sp(%8ZVrl936rMN<rG!R7nRd$e9^yPUX*8+?5Ei2lGC-jtAxNMPw!*;{1V*F<9(M3V?U6!EkRr(7InAqup@~GKh<;9^MHx&Y5?Bm}k}rnCW+;$hh8bFIn8VDNS*;;Ro7wq_2LB{8rXp#>!ZQ~>AO|cQDkwkz4F+gv5P*e40t6fe2qA$UfNA)K00Iud!a;!x4lfX(Kn4^La1cO%4hkSZ1prC{W{1*oRmD~Gktp%dq}-I0rlnY%tIUSgSClf;x+&_CucRY1BuP}ZRHlb!wbwxoqtoOdbeNS<Evb0rVtT~dr=(V=yvz=JQKH=<igCZ9zY`Q{#mr-iGCA#H)}_RAhoeMfC=;Sbbl##6c2;$5QuiflWPE2jvxJm>oseQxN^Z0Mm~DsMNxWHwG@e(MCDI*&I<=2Pono$WUX8|iXu{5A$eJ^&Ru;pt7!tx7`F`@H{Yb68+K8i!VrUv7^*anl!7=K8Y)q^=jqF&s?dLuOS+dG#4NhsBNP7PT7F=%;NgVv5GaDyqf15h)aOPgDS)FPO8CIt35QXeCkx0K^CZ3W^3B4?_7EvDMuFN|Q#&{O&hcaVFxfxT+zH~C_@znb1AwscqK&J%hW8a-6wsnz4jWx~~FEvq$q6=4wxGqX~GG&T#ZDoey{E8G`jiXs{?N5ll`NJ<C(XV8s^3%AJPZX&(Cyggl{bNcsrAmC#y|CF;q~<UCAr_Bz;CQ;Bs7V`ZXctw!yM-5#sEiDqxY46lvF|{c?VUzkMKWWzxTyx&QNYFn8C>wyIG9OL5&8iqBZg;+62H&R$1a;xUzhFa$82E~`77*^S2i6>or*ptvPefiNSI2fs3xCIhvu^A>qJE*F8X$qsPa80d-ii2Z1{r~3zMLDI3W`w=4C`VS;Rv08(V8e%EEV)!{~LQzteOsaTeLBuT+fxV%12A)U0Ha+SFW&csE^9tjLL`Q?GIS5pC92FepN@<i&g9&W+WS%%O60D26eiOVvHXt|q1|d0qbVZH;ImO2`#)ae^`93CZiP`W150voI+(Ckd%Gy%iC$9TGzl8GIU_Vmd}*YB7a!qRIM~KN3WHMIpU|N^DKVYcU@-dfy}wV)RryL#nDYE_oAIXvDtAi#)6ohb)UuBL8b*7M*NiU1)?w4z>0W`9ai|?NP>RP&Qf_rN1V7(IX?Cm18=~FO4nqAnqfaOXhJ%xm!eVW+rjANdCt}Q6$1q?m_QG3oCr^WE^6vb8Nn6I94t$wS+WskQ;G7LKLP_Srs!b+8B|if~u&tTd4Dh(55V$shFtAyyj_>QN+l2H6&z3NO>a3tm5ezFXLYLuI)mZ8Gnk^UUg)6DaWitmq91-QZrsACQ}$Smf3@dCTG-dHsP|K%}nE#emrG&iqfm7*<?t?$DA9J*b0ZShUd$Ch&ngzlIoBi6Z#?*RWfeOogr;C2dWdxWo?FZemv!6OQ)!ho>RFpbE294ESWJg4VhTDm$p=ASuAW1A2gA(HlN}*B|0Q?++XZb;9V(^b)M=>4O^FNI@9$60<aLm+$)qUNC;~{0}BFp(RhSb5fe**fe1c$z=8%opg;q1$O!R40~Ba5g9roy4MP~EAsj*=*$EV6kiifSqeKKQ4-q76gbx-_;e-topum9-8d$&t2uwKizyU7cK`@Ym00J10LJ9+r1QtA);WeBNJ#~O<E>C?egsHj@O`}{Yp|Py0M4q>EykRT3u`P6BGMN|>lSuc|j+75kRrTH!GM{33M2g+~4(Se_xfUuZSHjwuHT^&JV|Wsk7Klh#mY7Ux4pZ{`)Txm#L#kC>=#5MfX30U1!+lZ4OjyK3v(gqg7Amf?DOMgmOXJsN)sq<yDltE-F_of-brM+Mc9_kwT6dipQTpbhR&7S=bAGWzEr&5CYEg?}qLpOI!-aIiuY^=GJZr&Iv6`cq;KD;eqbk!e)}Cu>(2F_ICdMKzPJ}U~{U>i4hS2(zBMb4irG*kJMI)s}5gjgk$=$KnIwZ4G)YS)vL$8r^(`4KeZe=`W$b2jj{h+aHA(c~kjTmgLc#|tpV{$}iWoq0CZHg^USsHFC`$gT$=s+98k4x25Y^oquN{aqdg>}rMEHg>!Uqe({;E>K}OmQ(ZSEcu~KROgTw$rG=rI6?iuQW4v^(HQ^miCR`PA}?-@n2>V-6BMEpplj3vW`egs@vy}DiV?5*O^T`<UvAD5v7Qv6lrYAGO3gqtS3E4lo~Sf$;BVNg0!h7Xq2g#$tPZ8%2iU66<gEeZ5TBZkKU+sjZVy+8&GrrlT`r_6bgd@0zFXlP9h(qBTW-Y%Vfil7!FH;L54yS0YZoY5CDw~5dc64VZ6!bW@zf~udRTxwO<=yVLXENh7-lF7&Jl!Kd<6!$+44=F(@gn=uq&)epu}OGsA`Nh8M&_?w#JUNS~DPJCVdq90h>uL`a(khxpZ*cNQmYY(b#S`p+7JfDl!tWV|n`ix8Rf>K1>dHGCUTZ!zQsen3$Bm_dbt*IX(_tT?-Suwb-nM<rJO?+lal9E&EUvj5;EJ9e5wy>A1{-po0qIr7BLs`ca>{c^a};Z*+r!2`~J>_&icv*Y#m(SHY4e8m2;tX9JNAgTg2eIM{PUDL>$?tQty#eEw+fnzf`Z;e@jZ?YuG34J*T$6%tO$Bm=AQoVjV)~4j7$cP%M7b+b&=0gWTDh;OOd^W(LI{`oj%S)^=Z3dGMdGV>_jOhr9#NY<ta;d6PRK8gG&qrTLEgzYwO9+j{h!3d3AoG?#ss-n8g`*sPI4Jm0x(uAo|N3PeSHh<_S5MO@ab=X912rjwM$Q9rh9YY_N3el-hMT>bx=l;nU_U~j>PNiU(oyjf5Px88iDU8jYLPA`sIW>z6LO%;x$!HBiK@frVVgj6bx6=iJA#sGZ2vi8U+X<u*+<nzaAKx?Sg&o;`r5`WY|Jqt|CKw^HsWfJ#_bT92lcmWZ=g0nzSQ&_j8#3I6j#WD#C2E`<Z^wqsEh1uxeA`AR}jmR@FUZaylWG3iFAD|%>wDA8enG6lU|JEcnGHaiK!xnKgs_qVCe!{n1R+RIelO^bh#@CAxIRlwBP52E&}n&Xbo8r@v!2UQdZ~yVdYzpt*ccR|Kf9GW32~75iw9cAQceWLzj-C^!=z31*V}a5&P)I+u)}`HFGg_@ABFfGGRNi1PJZaG3ZqSI^O{vZx#|Y$F^rIKmF<4sn!aPfeA{9=DMnF!Ln)qF2ow+dqx@dVvD5*`DOglk^jpp=>j=bHESe;-za%xe;oV`^_Be`WG;<aSv8KK)uDf)jq>^=&ya<(S=M!mxfXM^rb~JFiX_DB<UQOvx@C&{FtDlOW!pL9|MseMTe;rEc)}hlQ6{f-YLoiks3oE|^L6s`GSx3LX>H;65kx<PXeaN;jnx^lQXT+Kz>BU$1(FgSs`h2dVz;qm=jFtHGI-4X`7ejb>*NB|^yeR^a2f-$#*+p9S1YOX=SUk3$MfhSe4NB3k*|fb3Rz%jeH&N_TbNpz51^=()vb2>lCTsZXjl)upalcxsk1v9UYj*|C%i3yX1}v!QY_TV+0Sv*sOSQ~%81tN-szxV#IQ`^kd~IHlcDZsL)Ol;0O)mEBOsPUO8ijl1miR$xEsg<>GqAd57c@!&d8>gySBX;0s_kN8q`*tF6h?Sz6JxMc~RADm(*b0)iS|Jbk-mFRc4lO;G}Cz_uSp2?So?HI~yOz;xiW21{rvrA7Tm<6N57b5&$SU8@E1)t%&ljvaA?@I`dJ46K?L<i2(x<q0sR3Ze3DW!*RS?zH7hWnRjA9E=;yWA$%}GYY52S^<36w1(1o>PJToW5I>~Q-Hj|=U5vwbdi4&2_#XwXkO}D?>C!mdI6IxPdFu6$qj@sC{<+{TcCpj%V(|PhOeRO!2d}WW1A3w-GWs#SxD+wD7e`5hQnYD7679-YL}SoTRr84rhPP!@=h!q)>gr|JH)$F)Pc1X)B~f2>;*xvO3yPc8Jb?v>9bdAYc-pGcF~^(MTil(`Vz)=(4ruwf6B)`V7BRbL5-A+W=4{=jRx~VwFx{dV{~=3){o<J9k-zq&f`Y-FIg#(zjFxfc)pVdSnW%Rkdv0jQfb*3DLx8`oJTj4xs6csN_|9P03+=bSSpfox(3<5>ebzE9|8UTAnNZe-F6Qmt9WgNW5s3?3D7o}+E+@pj5m2X6a?OL)PERilsI5!v{xT#z5g-3T!h})MNdXOB3`z#W)V;ZN3OdU$lP_MjeIh4@uCqil66OiBV5SZ{51q)8sYUk-D~8wr?)4o8;5n@SEBAOP0;ZUb0UYxICL0c21HysUzwM17Oppx<Tehat{XbZ~TiHE*($i!IkI^Z6WrJB&NDDFZz(s^el*9`HCHjnOTCo@=M?s!GCbB9dp2hm}WOt%sq8yqNu@0wh(mgZiy$F%uM4wuBt~Q=feHIhyDzMxLDBIesL_2)JmATijm8-{E-I^x%#EBhhF#{+#{Ff*atUs?I8J3=|z$MBodUg|9mi^(sp|6l|kgOymjLB69sF5y0WbA<63<i<F&`kAgki%VX<idvixJ;*c3uRR<a4dm_^q1B@%yU&X)fe7tB#%f}2sL9vZ}1*IjxiiSO<S7Fr2v{IyVjjy#7mPw5(k7D_1uEIRM1y$$3@#IC!ysrek{wyHbi!q4J3p$1>FEJPZQ7fMJ&t9bPj?9WZ_4Wr{!<66uFT;sOW8|xkd&K;;tEW;(?CCqojlfoKTa#3|DUm(>ISmf0o3$p#YU*&8GCs9$Vs%1sfgGrswP)3p35Ldka;YB-Vrzw8U)62&F>PV(<O!^y)L`y-Iiu-B>XBU3_fa8M%K(oWy~{BrgQSXwyrV;al5^x8o4W<9>5hlY3rSm^X;!9YZpBH5!kbD_Oh5`yF5Dp{thV$JUqt3&@|Pa8*v>7)f+E>39r^weoHKha=5chP_LacI*dNWU^37T>twLw0y}@%1%yd=h>;ksXBnMgk)>gSqX=kP9B%6(IY_aohi<oO`b=7p<$n+xjKf4Vt@)aV`!L1eH;jUr#UmHrd02=<=mKdBGW!Hs9Oko)lrm`)KdsZLqL_>+pfKV%Eznp5XlnxSr~M-Wz@f>F|B;2h6qevU^xmbQYq##UEZV0Cq<+&ZzN1*ZMeua80u<A&7cy~SNAY#T5NiMn?2sISA+=*oLbnh_x9eovbk1dto7hrJL`8(mlZ*I(AuUT^^HZrM3(^0<Ng=d$PF4^p$e7Dm29moZwpH0i2ntwPPU{x*XltLwoJ|jD7O9b$r@f8%2siXDSQPa7wN4XjSg-LEe(cwgOOu@Th=t@cGKv;^q8IRk3zNNdbH!wB|2Trmeg`nh<0_&3JP7P+1;<?QcPg!s6~>vZK9zIvE0MsV%PL!WAhpGl!B!8y7M6rKctD8fe*r;qN#NSC6#9hyr>Ni<v<G#*TuXRct%xurWoLbH*-fe8laCQt%NnX300`I5y9Q|@QFwMUMFM9WX`CFHP6D;qZ?8ACsaIy5U=4Yf$zQU#${p$J+-k-oML67u<x`qB^{b0@u+2tjVGw2TS&nkI}ikE9wMyN(`0-Dl!B~E;T>qC|6Xx3;^YI~V;v`FGD4l>`Xp??gGMkDwt68;2%(SqSWA7UtKA{)<is+wxNP8#+d|7dF$<En9$r#1l7*c`{GZm`Ym#WeJj3Nsm{@6@A`6pIAVU|BRvkraX3!ULZB+k-ER2e+J+=W({SV+S@K9_X8S8@=S&NBBZgLw*W?7;e6!qwFpq9Nn^Y~v*=HV8K+*p%}WemyfGYQwC)#08qw(iaT?jknpFmOxo6_J!yBtyj8-!pQ74&@fQ2xU&d^gAmG^-=;lECBT<h@qi%N307Vw<45v#_~9=)lk6F^}E_i;wXWe8NsAIPO@<fHf*U0fJFO2hi;^{o@brLQfey|Ok&_t1;_ek{+airz8~&KC`h1!b~^PihnxswiEN#^`>Eh2eab+BUYz#jovHLY06{kHL8wSeC$WV+Hvpant^Xq`Gv@}v!_3;0C<Q9M!ZyJScG)DKhR$l~&q12|NJ%ifd-rt6dfRgqgh*KdDuC^h4lY_vbp_!`{K!)GuXuLX9j;uo1z>1)I!^HL_aEO~`{7O-z?&gS&3_{kkCX#r22$-nWuu^8vXwphNxq)Q4{s(6prMjs${e+S=!r4R-%e&IrSZhmHp5K_F(I9@)_7k-89q1qNG9pBUV|3nOTWE1m%!2^2v>h*SR1eAepGTy;AMZIJue*<){C|ap-=_h^dt%DI1Xa^LOBREQT_g?9C>o}G#HoqAhNmst@rkHeSR<*QQGqo#I8?lO`)pNYxrLhP;_AZLpuC66V0-hEAHXM4qHN&h4uGVk6cN0sls@7x6IEwGBXgbW3;=*WvRD=p4*yR>$(D)hm(5%TUDo%0^o~>5>K%GzyCY|-F>FmbVTe%Mi#6t6VdxE&+;LoZBU+ZOXszCi+VmhISNPGjP4TmN$#d6HDUtD)kj@k-~k~m9McMvPUN~qj$i`Eh{7)pdwJszfo1s*5bMmX7n1!3f+dN-4@cvUuLR9k{#f)_tV9JN>;%!VV!m%OWaF<nnMz|-udzbAC1ydba(&rGBdYg<aLFjkj&gK9>rjotwU*#G#V58|s4u;l-!c42w!9IjJF#*Wp1QZm4E@*9wf<+bV)09^KdLFFjoki($C3O<-#ZTatc9cvVFyBYl^i%zbYy8ZGpWMe)xd{)`IoQIWLDPN8+lbI+&@3S$SMWPI9{J`LzC%x%|OwS`m>;a_P12-92q|-G@bQ?nXFG_4;!dH<S17AA1qiSnDzlaw{jS4m62Ow`k}h}X63Je_#fI3n(DB6E!OGg^1t@(6UlSDCeFx8-6InRf6t9v_Mg<MSh-z4WmgS}O=4ljFXz4-;D1mPi_^CQnn!1CGXn(Cg;#AF=cTi3Wf)P$e&I?Y;v!<6#FqXsgkm<ya0d+K`tjKCEdt`YpD_WP1PDBv7y$Zhz}d~_P+4k_VNwd>U{Ny6tf`1Oum2xXxMF6-Jq1ehTP<>866grpy5pTB=jn9b$^!2-O-|>>emC00-ofyjz~NV|r9%INQCJya!y_C%Q|7@4UiBhd01puA?fcisd}UJ%v%mQ9hq9I}GjP2)apBwo$m@V{K(KQ^w{F?jC<FgqnQL6<gx9z~K@1j_Wt~=B(Nsy_IU*CCOY1u1ns;~s<~b<w{QnzBUAp2o(3e|)J8^MXP=rDyK;r>c4?IW%ghs7#8w6*MK}^F3J`7M!U_gpU!%J`nSRZaF<ql~Mau$DTUyyp;g>s>OiGArrA;8#I?@3}z18D458`I-6XkPMJk9zm%FagVKUQSd|)~W;jfgVKi2MYw4%gIdGc|xqOrENMg`?(2I2xW%HVlpDtA#7L!EUa5a2Fz{wW-B@R6jNt<D*X^NuV?vNvKtYwiq#u}O9nbqaQlI4yuwSv3wOb;>%>$w5D{Qiyo-f?bivp>-C}g&KZI{{4lZFQ;{reDtKTonCQzds)Fk+?1<e8CTw9KbY3rELbt9V4Oy57_r)&#!+r;u@y9g|qOSojbd9kt*bqIThj9&KLKEh$GRe%+Ha*B{&#V}uM)LDRPZL_%}lNM;Qu8qxU(!s54yYQU{jQong=56|>?@2=3J1B7*mjPgaB&krL^vKh_HRf1(khsV458ipUkQXfSyn@_$mbI5Sw^_#n_c@(L7s}iaA}d|vu{E>l{uY6$YahKn7x?(IU(_j@)K>fm4{YHQ7X5Elfbi%oFAF_!vuwuj&@;A5`#Y;GI>T}z;(NZZyc06HfZL2SubdBL%DADz>G8W)d6+{NX7a!U@Z}1nhT8QCt!w_I3B!KKC;6dOa|yaC%h8!k>?&C>W!TIq%PR2UutBrjCxC%CmBJHpewN=SrM{$-d!4Sy(_c^^<&l~1Oz|AIj3?rzy@2R6#3+vQimBu+84diZoMV~|XcTfoP8ap60}v|<agjPmY;e60XQ~ns!K~)tAc(GSHCJFEH=9AGquWc<t^*uy&g7ApjqrCq!rx4p{h?J_hPWjbgsCWI8qPdspf02+j6ik)!i+w>(F6*B7eDWtRu=e^{Ub1ZZXVEXbUFVfGP<#NY>h#_vzenxT7zw@Z08-1T!n4Ln?)$GQfBi{ms(C_avf)~zp9y_;{71nL=Pyzx`_Yv=bf1wYn^v_#59w1h5xVaoUX5dF7i7tZ;U#ig3+J9YjnXNgCQHQRMR>%%$4mkMcRlKXO31rAVz+|=MuyEZj)t+)eLnI{(a^^nCqJPCti;*^FUd{Fozd5gL6GF!2%W3;b0Lm3W}LNZIl7vU42$;kEuYWM)v)7-GNvB=F*yRo`IR_$_8h-JjH`6da%4=y9W<7v~}i@Y^J7<b7E#-$OJdTpJw1-&jEDZ1Gqag@_M-;W}N2@<WG+))mxo*E7S?jn)HU_Nf~l@S2J5D$UOe*@mLNV6@m?uhMt6-QvOApu)8N33Hw}prJG&BV-`GpyH=tVV@wGEMSfyVR3Hkz>sY_LSmO$TU<ACQvH07Dc}Pz-X=ceRRaQhK?7^UKl=AiIJN-@cBLYvW6Y7NY$ciVjWjy2Pvu`M$?D9}oE~!HQ-=)PlTDOI0h`QVmZWpd+&T5Clq_sFxDvDA-$}Tz<VOOb}36UPH+#JwsLD1w+8?u{$Mqfs?xVFpWK))4hzqiIa|1K11?IP*aNLeS@Ih->D<O-LS?8C16F8Eb9fdhI;i0uWLU(Qv!aG4h?#evW#eVg~wn46ehz3R!$9x+z%aRt;cZ7aehq-1f~^9Kz_EuQ-Lzij)l_SH$X3sl0wn~N-Bpa)Hz)sbg-BARu>L#_9ceoBWgB=r<`URCHK+0MgH)u9?@5v3pXGDs_W>b!PVm6hXXYCnXC%Qk`KL>?f@tgJJ?<vDmR_he~Vuy;;dGzHOXg|1UKXw*oTZ1wtPsLaqicS^?#n&B?(B{p9}q!(F>-!ah}@okZ$@k}(RwJ$*N#${W=3R++bI2wH?guY+=g|aATVVL$EVWY2<z9eP?x@y*Q0QCLEiAC3jn;X-`08a<wnlsPXwE*eAbaOj_ohjgj?aF0_quh;rf>D1?q_+1mXjd+H%fK}|&vh%yhLrHk0x^RicRbMCp#NYvo&61WvjtW!i~KUYGY`aP%QJ}ij=LTV+)}*EZaC7^l?An*NhY};p-a8SJ)#rIjhjV+L)z=aX#(MdKpLU7p)r-25D^R7DZfu1n~GtSf1IEEBoukkM`*xiUI({b_1`)TOG*%!2EtNp7)74^_^|jTVSr($MVc5A=W}t7NdroMNIFh?r&Kds>B#Sh%w$tHk>2|JYhE^(?!R|w_u`eIS4c6^emeZ3N~yzUZ4=Ufv|2vpca&|up}IsX8%k_@z1l(dFRs|ojzyz7I}4P{vtewED4P<H6xkqWR_sJZI3~CaGcgvN$)^-ljzFF|YB7{2U+UI1w_R}@{JfB)X7`|Kf5*JdwMhy#S59N)?SU?M*aon!vAW+SdzI~g(&Lv{NE3`$)&5#O>j<9KQbvd6*h8Uw*sFuOPvLN=1v?M{2t>e%KY*YLWdOgaowI)kz3w)ELKW6`)q(jLM3)3|`6mV@`Le33sj7+@<esPk8m|G!UOEQA9P(T!Xh)JEUV#y!zYH+gRh@}Kut4aT!es(GP+}x!wscSAy6)%M>PNFZ%RKVBV+h;duKG|tuY1>t!rhgcM+P;CCPb_QXnjMrEP=Uc8FsAVniX3)O-9vTU7dDIpi`ih@0GPsm_FyVSCGw`ebr0-b)PiC=_Q!|>rBg-2Qjo;(rUOTRa4AIH4Qbud6T(l&8+A72Ft|ZR=!SrfLg?Xd(E!p%dT|zpC2RoLpp;%`eDcEg(heFbCe-?iW6vJP&iu-^ylChn8}%y9NGuZp<eGlnc2@i;Jsxgu43rU%h`XJIDoQF_cCty8Tdw(GK5#(_jwY^1kj<*<BUvkxN|^q{sLIS*?#^J@0i$^zqH!+zmDVJ-!(sjC}W=@GpH-`gTeuw75rpbHE;EoGFWYICG~kqvK-YwZABI|V>SFd!%d5}KnOokUHc6S4I$SN(5lSC=M%5L#h;Esn%QRI=NJ^PGxpP6x(V(g^I3`i$t?!zy$4NRkc&_9iezZ0pKTQya4)J7c=y*C2I;F64~^=l(OCU}(YyO%CT-;;0Y5rj-jzQz8k$F{=-aIQ35KH;huLw3G~*#hj!>}>2*G5qAWs4Q;aIjc272kZP!(qz|DW8tt3W4a%?FzQr+XBT_+bLvyNdHjmR*$l!Nmj9q|P}rV`5Rt0NwlzfboK8MnuY$6EM~{uNH(LYUSSk1T>}|{RUk?9A56hG$Q{M3{0p$Ljp!Z{SxId7dWi=MLo1X=O&j<oP+>Q)zIsl0<%I+a?8N55YjhmqhFBB5)2sDx1W3Z`ay)*BTcGp#CHHuUz7o#$8RwON#^fI^WA7Nt%>XxcZQ>l&m~L(xDX(c0%Hi;3x>Dc$etpu$*w*8H@ku~S>akAw=Cjs2FkE0fh%t<j|v2ENw9lK(!e<*0B0oymn-?vb&8*<SSpc8&sGCu5NBgXr-tEi>@|cYid0>)S`F}hd|Lqs<ozOGAA5U=B^|Xe6@Z?)w;>#W!QmfzmjDI?jD#!8sWG_Q|7a5Yp^tGtMGAlagYq3QKKHcP=b4wo0Osd2M4)_h&e&-Y@7-=Kr;mm#L3Z&X-3^X{*$3(%3LY%QU;8$I-F?EerD68S16uc=(!SAo20;QwBC$B^|7j}#;_cvb{|yeluW%BEQP)qj9x8HC-9G~V+#|;M?O9>y@b<q({Tc0_tmQi$OgzYgWwYr41d-5K+6M;(&?uS43}dte=`Dt?eSIkQuPrU~55zk+T{QiX4;KnCEB*iNW`aTKpq9v#!-9Y5T#Zyu%VD)MPp%^<4a^}lvPlHZCNUstgKFt@j!uhse2^TK-|=yER(x)j6s&tg;i>QKHBZla<~dlO65Oz;b45|4e(YsS(u{>m#u1o&K}pCxV&3nI+##LUcvBnMTuj=U7`9>GikC=zZjV;7MTLE=+Q@A|z73krN~q6vI2t|)>W!T(F9`$Ynmr&faTcy9KiaUaxrVi>!Qd^ur^zdmL3c1dL-2IHvbyALpdE3F(jd6L79|uNw5N}POzrnGEPY_LY&C=c3Jnver@#8F^jQVEoPrR1ra%59arg+JBK(L`HHBlH3do^P#GfEkQuI?R2VsH?dJiDuEp|r#+2Nf3r4k8IVgfBsGFoFu_QSU)z8DSa1H91RRocNnXpLSS&h&6Fm>V{R8X*S-bkVTl&t-|oarlJB(0k{*!%MywCo;e~S7KS>XXnozzVF$&YX<a{gmXZQ&U9js`PRPgL6VG9IeG-Y$Gn~Aww>?d6ev2N3Pc)>%jCu4DefuW@$jvbsFW;Wbw<db=YbG42P~h94(I?7?(r7!*h>nFgo4#G_QAu2u_J2LX~*uPv_c*4&LI){P}8443mfSq$u;`NIn<rfNQlPxdoE=yMFmF*V)urpGjZ>`u$Kh74RqorCQ*&3Jg@Y+uTX^rX!|H*5!1o~Zw|`odsm&3x)!EucLI$eYE{j8vHOTHqYRE2Sc5y&YZqTl@juVm3hjJwHL|czyReSc3imom@d|alWB!kQ^52vHI0$w2O^JT%HRvBm)NZ+U;ILu)?l-mEc}o5*#!HO^OKetS%s5d9qW@N8M1dJvC7G~65(p6u>DpBPn(KQ4n1oEdrkj-XlK7Aro{fetH6<!{KqOKhxb<jKfo0igWcsOGr8Xw0Q<*hx6MQ>lG3c-?0l4=g8>Jy$gy&MKHymbh;T2*l+oUtjDFTTkjq@&1x&v9srNXu7p#M1A^#&+*uGNV{ORdWG*1vUwHMf~5ElIba`n9|HNf2YBEsChZY|TKkcTyQ!hC~Ikhom+XX(*gJPZ1lB#!UlLSXxafRboLLz2L4Ou}`^cOOV)X32!`PUh?>r^M*}4a9wv`;~eL>u8RqTnST$y6oe@WNm8e{#7;=M2=wA;)1?a(lDILY>uW#LNtqQ&s#15#@L?HYGJha6fHHDXS<G|GT_kpM<_Rb*%j18XvHz&zoB@3TC`~mC24{b88<EBwSYxe0HCjG*P$3R?mDr>0>**IpNqxg7P6LE$Q~A`vvq~xg=tdVz{xzg&`8S7wTCT{5>SYpa^5RC-+Nq8xDkP?14yEV@19hWGX0t}Jah~F_pzGx4GjSy!MDi=Ob=je!9)4?-zGRi$Dd<=YK!bNt`Yj7UzfW^Ut>yKu>wyH+GRH#akem;#hQ_t)Tsyo;t57M!#^<C8=7Y>tlJ~S^79URLkFrQ4d@w?a5JOkfTG&`&i0G4muaW2X=iza#7=xB-kc!oMc&L_86G^Iyawd7XBF2PMnr9b#brQU5A7z=GdNvHEEe&C@sGk{CjRMOF-!%BI&C}vY!Yui_gA))4>^mntVrhb(ta8+D)*+@6;ojGZ^b|<ExZtCMvzj|**^mlyWz!4}zYY8|^KM<0ec2;3F;dV4pIBDUH8rmqnllUg*J2j~jc6s8CLgp$n+`%XQrp$1#9Czv6R<wlR6kr}89N-LPAnL7$QJ<0U=_RI?uWyCS#iWN*PZvW3BE`EB=ZL15%QYR^R8eQn(A8Vonp%)YH$uViw4B5^B;Dv65DI5yqpK?&7pC6S~#c?<>U+Y2FA>C^F>^fu>1+Q`L><FVnB>g1iEhhKt2Fxrl<}4|3AV!p}X{d(h6%I{Z(58@zk`jA-skTGV?h&1a{8zcd<snPT$Jz-YFw!QxdAF87=z%Fa3uSF$AFl69hDar%RXAG5B<M&$mTIQVIKOw>Jy@Q4HJU?70@z;e47KpEd);gM&lQ{<hTCDEa^C4{c*RKwHuHSUxPZ7V)SM+z4Nr{o46g4KboVr+g0&z8)ADticEvM-4K&QPn8-$NAWEaT-7LHKdw35U94tiYU^?MhM}uh9h<VFO$SN#n&4UZdUd1z=GodW)lnUW@3S4VWIFn!Vp=g3g@6K9C5JQ=RhyPV=Ns)@-I#WXfc`E1lxUdx%4^I*UlbA&DG!6_-K=}*-HA>wxifWL?XKE;(_3d>4P;W`z~-eH)<Tt#JQV<_TZwUiEf0{yO^e;*x{my?yY2GHkP{;9KeEi!6+6<alVAUxEGvp6%-U9#&8x4%5oWlBOu6)DpJLxBpQ|AVZ2D{h;$%Km~TbF0T01NfEiFGuEHT1&=BGOl|meXFp^++A7Sz^!4p<X&_DtcjVoz^89h9U6gc?#nqy3fFbX-X(W6riJ+&;hARyPe3tH49TqBWSfkXmMeeTcsragZY<^3g?I-(F)QKT!hZtK5yOH$=giXsWFNP{5$<K~<q>uV3~_iRd`f_JUUwf&ektdN%x#jfypz@~#qGc6>;a<uQdc}`RUejX9R<XZc#%f#Q0DQJA|<CC>PNoDJZ6WRr~Af?B(U`z3aMAJ8$&GhHC+OjMOwpiKUiY&{iNF*QKgzTk3ZuRC}s8S(>KR)yB@DdTVn|^?AM~C$;pPWZl_)qEUL<--n&uAn4?nw8PKW(Kg+Y-P429`+BU~C5I?Oq$oX3$vHW=tZ^`meeKZxkbKo-AFG;-k@LLj<b#(~$5}!8&PujxRNL=Vnm@f(41UNnjI+a7AW;RzXow?1FKbf?EXzKiEW4dwicnxCpMOpf1I&_{=-^L;*?x1(;JHBBMZa17So^%t6q{6%alRqD(L@h}*Gzd{j7`im}Oh6pPE4P$~{Hp;QppS&^kufjXQ)@%doP<xt!dhr-n#8HV8d5U|9-X$_{1)qpjKI-O4EHn^P7nOdYS%{mva1Nywm1Oj3~V}1a1eJ;;cX^jH9CZG>bK%mdZb4gcIQ30Z$_;9-#5NkfH@mvU#_F<uz2VNQ$0)Z;7RTo>=vKRu^1yxi~P+SEI<<VF=cNWWv8fP$H_`?-dAvDI;fduQoMIs^cO=VbBq#%)iP4LBqt#sbX<xZ|-f=Mpdb3qv;E(PtJM3E>BFfd`@-p+(Om#DR<u?^=&0gy=0A`B2<60-$NF}W-(?^=-gKi)HVDBD{4&}mbq$DUT!31wm-Y-t-#S?h#y&IzHk_2r}!O0AGW2&=<?hdrUl@916IDfQ?*VTd3AZ$u&Hkcim6UvQOT!OhnS6)r<@BhCZKK?Q|yLlnHrMx;L)kP-I4@xT+I%c2I+qmA$4L#n-}d&Bl^r&kGGg!bv2T<d>)Na4HJ*p<?1V`W<D``Aw3Y4holt$o`VQ}zafo1G8;!tj)b{*rn_d-ubf*3S0->U<RU|Fm7Jl#@nxJ6lfZ_Gk5%k<RMVXOz=YX`g%@5PMW^a=wH@j<L$0G{#D6r9Qu{q+b2&cb&3H=(TBBx^x<+M5&FCa%-w9S9Mw{GRoSMMoWEG8vBE3JHJ{vX+wn6M(Ev9PUvmIDmz9S)oP!|+iaWvc52_Yt2jH~)U;i;3Uks)`jbqC(vB&Z$j(lkLO?i7Nh6%rfA-7x@O?@c$!`(79!o2PmNtCOvQ(<(RYv)h&N<(HN4GKlbV@1hpVPvAIqTcE)cU(y%=EImYfISTw2{WPu}XJ;pY9wxoP~|eCl8OGaaKAfg&w`5bQu#a=03t{KJ@O`36m#BcG|MW+hE#vik7bpxKPTOdsXa&vY|iOPG3Iir#}`M;7s0-Gtq=Asv6G5nzCPn4?RAnzq)tVYEibYXm*64YkkL#{mo7C@a+?-`-}bjpQDisgNH}YX;X>T-jh=MA0304)5iYqb_+Yo$uhQIks+Pa*`>dY@3JBEkF))3Z7r3yr>sw7OX}|vzJ&9iO3Ka}-Fl>ah%?gK)l&Q3-?Zm!c5a7gA@s+O!c1;f2bvAkF*f>C$A{Iz$Z2D@;xemn7F_(}l>IG4F$hDYL2glNhhbdrye%?OY0K%e|L3&d;K1-+<lX02hjY4oYU8_Xvj5pSy=VW|So^Du5zYy_Rr*%OzYe7R>M>{2e>`hfmtUFEkF1duKp0^dKg#br>Fet4tE`o!g;B-*OrMimf6XQII;Vslol42zEi&QyYQ2=-d^v+z=G|=ubt~KeW~y~QXRF7h#pocdcZ?SPjIFEuj&_RNHbA_QKt#vKjp}z}R{P!jBV_rSQt)|{7$9yK{lX6hDE`aau}S(QHDh(Gv78(!85_jSLYZ()&C18!?QPa?lk<D4@=+`bbzBZ{#zzNK0C5Mmdt0P!H0&9B2$Q>E%|&P#3oU*(3f<c_uZ3>3QStR~d^9YUU`))0ErGF8i1~*TroD8(7(;Az%Iefoe;w^?ZwW&~Yj+zfq#qf6wQj-9Qd;HfnB-e9IJ^Uc<Qt;b1_lTT>$I|^gi4^~!XOhcllR}J;TGM$(dn^$!q}$K)~61$&R8eg3>#z9r$77sC2ngC4;WDdB^Wh3B@I>ilXm@|)z+6@|30g=P{Y~LeKIr1tF=iuAHw}#euR&3AZn3_M#^L|Q=)u?5Zd`O!Vq6&gS&l^Xg$(cV}zYfYbBE*h0t(BWJ^S9t@9%d9=--8!%O_)l3>Fl*2!QUSW;mw5?fj|x$Q-?jK_yYHQ{*}mWeyjv8V$an(G7O!+>$QDwY8nO{mTWJ1dpQmXZc3`Pi`m$|~tc2T5Cc=wC)z=QA)cNciESw6#u$>QHS%WL+Y@UDPg`h%XqST~ytwSt<+`kXon$!b}r2ilxGo>bfol3w&@s7?r8u#;`@C2=fJ7G|(yv3Lb7%)D3t%xU3c_Kx@a$(X&8UVD|#Piy|rV2D)*Z$vL<G=tXI{&|-8ssqO#gnw`;OQT-{jcL)DitL0!2H;jdq!^!BWrcMAwYC>z-a<se6*#c#904cJFLXEWr(wMiSTy`xe5I>8GEuN9wZ4_hnQYwm4ks!$_&=fNf6~R}as9FoDp2qGlswXTijsZ05&v~W=SA2?5Myg}^PaX;GI*l@o4kfztO!T>;T<$&;f6GTr%_D=_(>LGK&l9MSZ_o7cr%#ObRa2Z(r7^MMME_BkYpgZZYDQ=3usJ=K^3Y(Hi6tv!y_pNPXxtb&pd9cA=c8h=`(aTQm*Kq6XgLVqqwV^pNYN}|7+Ego6Ll+)a}IhMQ~`?mL-C0!_hI;Xn~8;m1@lPjll}bPoYh%MD<h>fc35yUjW+rud_N<{XX)csDR%Cd;`9EEh+AZXF(vb~!SjIQfC*tQ4tPFX4$RPzXInU*<C1{iYj=Af$fa132!<FWYRnoM6yW?(x^qNs*DAiI$gFZU-osMOgzLJW4VI*>Kbu)D8>XqIhFLRLy_u3t(T&S~I;+$NT#Vj6x#^Rm-EXJQ<Z<-7X*>`Qc>F;7xE4DX7#GSk2)~Qy_cDofkzf%Cb}^seCeqtY-UY(NjY66$fk2|6LBywW*i5{)rBO28o4m(NW2urKQj<0LvlUTPbG`twEDe7=Cfm`nS~mr9>t8qjUDuJgLpz<;=B%K&b|R|1&g(?&TAd5_Ei80x7INDXu_Y$-n}DJF<@j#El-E78<f3^{>Af8Ha`eZ>8Q!s<Mw}?xq^?bsvFUO;CZ@)di_dSPTE!eyxo0ex%Sg9nKA5F@FE=A<u5$CBGMpy+DF<$95#G<n#<e1)6^}XTc`z66WvW=7;Mzsh-UYk37+^$991-m&YGPJd*ciR5!*-1wQl4GYCa2gW<u{A(ly+P|re!V%0WL?x8M@YxFf$0hZ%?tyMWex~Pxt8aQ5^2#oTcMd7|g+u;cRGFE{f-K3KY_98E#Tz1pMD_NX7#Rd^rkKXF<V*vYBuNVIrx=my^Cp;W-1D#vebYp1AcN)tbqlB?$EHrmpvO^CdJ8C~6;4byh7l99Jomdm!UdBDLRR9UE!XXX_j_7$D^sp%GSHLI{u$KmrcH319$7k^!uxn#49*Ym{@YvB=&s;Z~|Ead2N?h<IR*rh@yGn6nzF;=u*k&7lep$flCq8&xEiFUU=}I7)14)MjG?ufz?Bn0Tbvfy2jQMKA%58do}u;Z&DX!Q6{+9+0Qi%K}V=F%?@8!sKEm_u}gzOm1uL7@G{<Yev78<Cf51bOreqHtZ+0q3ZL@jShP46q<ued6<Gm6Fs`CP#vfEt^V)rG4_NX@4t61Aa}-7a~VuBU1JJ=eez48ISB0n=pks+Qj~V|J=Xee-AViLg1Y*<B2}rJt*@v1hIk~5|16<|ZeyL)^U)i6^uHIxZV1SBD}W~LZu&24b34BGCQKWOV?jCjHVGh5gpIBCOt=c1IVbrTY|#^%ihjV^1&(xGRp3w@*J3w0aVQuk4_mm?=hNT9)Y`rY!(}T>lIn@$<a|P-;4}OKEl!uaG8$%|k4>&6c>u$*d0^R<_s&=kWHc5Ec@ih1VYwtJB}_lyc%Xnfb!vf)2|jL1oEuGae_%KfV=x#Dd<{g$z#|aWg=Fu7MuWpH+*ozB)*+CPr-I^nJQ9ZoL~86&U6O^RL2lhNmo=3u;hc(*zDc@h%u%jU2=As+c=wj_U1&SxCyF`gYImVke4D#t3mp^RR1)UG=Feq(87+g`^<VM9HXLS}Nj`rb>HFMII|nH)thrpLuN63&D`}#TjP-d-j-I)BzrGI#Bxp?+_<~dnVIpZDvo~9w96JF8p#?&2NC@Alu}B1R#5$m_>r1uh=;UVKg?3w4EP9Z+5DY4YjK)^1Dxg&q5GGezkl_smVJK%bp@E=pWw}ygb|ASLigJ-_$xy*v>l1Qojj0JI^-8%~DHUgM=EA_(;A~tMSA(er%so6z(@d<H+{$?=*tUu|pG0f-iPp)%W_E6(F2{0B&L_%oQ+!#F@&)Yr?ZzfXVM^q^3FdbAVOVNyVhwhE3UHyiQiZE4;md;pCm7vMqrl9=Tnwd~rMutNT#7joNl}P15K5gZQJPyP)C-$RlW{XLmkkD6p<?0c!iu|6i8cnHIiS)NSlzBL<l7a)D%5SUaCe3;oWRL#2`UIl@P<4LhMAz{VIm9*MG+2hL~^MhVAbVZLd-%J1mjY!#bpIlQOK1pW!tW@n@7e#`3tN27zbl96d;{yH{@0KQYP;~CL^6b3ikBanTJwFK0UVd7SXROeeYk0V^hk(@!*HFt4}EXPOp@9c>YHv70_JfGT>ocQRZ#}u~(=RHwwZU0RR91!!Q6G9u!GL0(m^1W?4Mg2Sh@Ok_pe_#4t4;Q6VMcj5LN3P(T0#Mqq#e0s!O=r%k?N5^aNwC^P*k&2&b~)Q(ZYXd(V@+5gK>VN=%wquYZYicL~OF!K&utBuDI)qwY_L$IS5a0DL@bl~+FftWYdm2bgD+9gqeQUX*>f6pI-#F-jJ8le#odszU@%Wn0;K{ih<rD2&rp&-YdcIqs`i9f&F@1GH*SQb>T9Ea@!em-jYy$_+6*;sL&rBc+L>M_%1&5(tg`o%X4(v;jhAO?+h5keuekg$fHW#qOL&mSP6B?k@f`ho6nIy0Pjz&8O1IBu+Q-%73yrh3mpVv1~UeQ=6RCb6y9LQ+fQ(vJ>nmk{t!f}!$Zt+>%ga_&Iw9N$-z+^`re=%yDG5FpAWUYqFWB2t<$T)JwW;W&epr+*|qugc@=^YqZHQ|BN%U_9&7!=vsW=)%38YK0xbOA*QGo*?%2Sx0)_i^JZ`@}1E(Wa(S{Q?I8Cw!Ui>tnHve^#@I;?^!W)5$2>W;i+=eEC|Lfagmp|*L3WeEY<dV<^103fi1HkC4Iqk!_z@$_sMKynOZFoXXkUz%pqvA&FXT<^BsE@&r7+~cV3}OEAX!e|LS=11|ly*v12b;PUxovkUf|4#58!rG9jw9F-9H6k9&kkfcU=Sd=b))7<l$tBLYM<T7e>Z0SIH8I7iz$w@9{v9p}PdMgb?}1r(A1nVoHS444F<0x|y96Ci7<CBU+^y1VJP3W<_8a|x2C9I=1<MSNROPwLlNKKI$qJRcvvDOZZbqFrg=KBo|)H%EFGodluWr10a{3Lz$BWsRb5xE<08g#*>{`C*8l!6WmGL*r(sm8{~-O$nFE&JnZO^4xa=4#*<*s~XO<1}-3dj?OeH<tv(tWYdOoDI+DS*l^77HF#3+VZ*~>9i&4#1t3{Jj8rBwdCJhOI0DrWnA%^Dzv2I9S43hG!J-W(Z)R34jw8m=_Mqq(-e{(@4HcIMJN|#u>V++xzy(UfD|o&RC~%U+GH+SoN3iLg62#Jk9zz;jZZ_(jBQ2h-(ue=?pQu0<=&*b{CV4RijgHWQq4Ca57iH-jYSd)2sQRN@BKASH?0}f@opZz(dLWxKhJTV2hokaauai@m$Mh@qKxt14?*B*-XzA2k0fS>krGG%@_`^Qn_L0io!w-=Ncb<qq5urg6-we*k3;Kw3@y`m{;9P(!hIrITnIax;)J3oGNg5#bH-H~;1DvMX<1|AC!jCETwD{RLN;bJrGl8(j*+UxWYY$dpEyfm!t0r6oNWVP<kxg~-$1ojOy<|V1&R`kV!`Z}mfhvS_RC+|W+O8KSDv}4WN@sIW>oDzV0NqBy4qPtW+70tO?k?fhT;%pFOOf>*9?628PK<`i)ZslDX+W%Re*NKxGF&X`;6-<dzGlfVrqAJY^H6I(1VaykG4txc1H+14b9a@L%0-Rta+|@IdrHqd5=1>zGjp%FiOyb>zIk&c8EG~HU6K<V70p}AmbB61=`0Gx1XxrP&LJ>|3HHXjbrvK#(r0P~GgX0uoNbFe$-eWNl#a*apn*0OR;IXBD(dGU1SKoB)Nd?sbph~+-D3?i=v4k=b8zKT`<-VYC;^njId5C=!)+w&0Eh?I)mm4zYVeasq^Q3y;43NzjEZ~MK%khC0J=L$q1*Bp*s_a*PRBsuaYdFbp~TM6biVd3BYXzzLPd+f#4B-lzVLevuV^4Pn<J8}V_XGG=w~Tx?3qWGY&^Kxk4>BJW}joK!Y9Pgfu>73ax#C$)qfMm(-P)iTxDETi0XN@*#QLA(NQa*Yon&sG82VWs`>yeQ%A?o1kg9<Z!A&4<sEDN2vuJJ4EqO*?Ow5v(smZ}t0*}|$43IbLta9KO10n|!3xBVHuIu$MBlJslI)ljn(-_dj@&r49Dg|w>q)v)ELJCwc5ax67_sjvhL_ep8Bqf0o%ggHqU!~goeno_0|;NNR*fw5(m0NU7C%32rYyVpZ+`1*m5B_8q+7!Mg9B%IDBCFT&%KlVyk!f^-JV*rvm&d8q(N)GZM0x3hfSwh8Y<yyC=KnHz*J<jC%9k@lq?!HcxiwM#uJf~DA<RrfgTwn)amObVB}RiZ{fJn_LLQ2wXj^eDcXlI2@7+!N|4DE=rJ^Z&x;|0X=tDHy}N6AUPHT3D|*VP`hd*Nrv}00@DM^^9E|Pw67XM5Zuk@4OE_GK{~02OT(}wWYu^}ju!$FL2m=%8=I$d?v$@xcF}9~Kk3!mOKddOFV4G1&ocqm`@(#uN-8$o&$5V=ivXMol=z~EB!_1IKZM*FddN}gnodSUnUpZM>AB0ZFT0$(#2*^yJd5SC}r9OZGQeX!e?TB;=H<N4@Y&xYNej`E5igne7zc08$bVV#+Jn?-ON8!iv)wL>I^RV~hsSVs=lT-c{wP9$mf2}&29V#*lwY8(=?&^GU?pS;4j|Jiek$+1Pw4f6z#$0DgEAEX|z+t@^vS6FHqai+JS#Flr5+KmE=X;NBhl1A)xrw5+vEZRz!mB?>6WpD~KfdEMUpmWg(ppAS%-B>Flv;0Z?s!+8jI<$<C=|{o^7Wrg$UrTTyjcTV`jwQ5-Cjknm5J<2Zy1|NKkP>fqI#kya>}~X!ZS>rmJOr*sMiL-_ZRItU=Ve_qqKMN(L-LNdXc+V93OG$W%Y>L+LOonWa!K~Wi{)3bwt};uYnE-6sKhn=mWwqQh`WM6lhTWLXJO9asRbBXGwIQZVSW=XW@t~&knqWz{08qKY9_L2SH9-P1{6{21aU$5wToXJzcOa4&|j~lsKwgFJgq$t+xtriNwTwRF_&)886qWkVLrR156nl%ekCouBpW(MG~UgO=0_<Wjc4S?E1{Kx^FlVJy==7RscWoJQ&9<!I8#rg7X_&DBL)Fvjy2nw0vZQy&$0tru^9g_fV;)ZA_Z$)VP}Z2g^2oG_A5#cC(FZGmPon@~xdu!H<X2r8{LDj#qWZ^<NH>jRDJbxe-qx4W{F6!nE^adx3z#qCy23HL*rKPRh_5dl=Ups>kt<Je9ng5F<^*`n?RB^!Wg~hZb#H`+t+@gBw@kthKJzBWH=5h2sV?a}c4pNNTFwQte7XGJ$Cx`jLYF8$7Y?ge1XZI0xhLgTWTK1!RX=y%SGWX2EVu)K8+dsA7DNy6W<wIvDB59auar&kyTL(;mc|S=$2tNMP}@%!CbZLa+#4g7y~^&8p_93?O-q^w~&ir<~G$Fk#yiK-LVmsLW{(x`vb!ZKZ_<9S{+9vbiQ{Fa4){ca^%aKN?dB?;rm-Mk`_{k^a<D)E0NfTx*Ye{g^qqUVitg+8-n`j1o*2E*RlI5e{YlP1Qmi3s|ayUT#F#93N1k#@B(vL%T89IjrGlvt|xxsI%&kmYJ<6Ig8qmQ3PCZA&fykER}(ib`t>(;dpnRskV-)-#-@Sz;Xx{Qm<?aeW0S#Ys4~uv>l$e(E<Z)ppwyO;n<nBcuW#4mZbsYR0?^r3FB2gH+SU;#H7P?)(>qq8v~!{sj5IQS`yg975h)(T{&o`(aoUK93gc6Hu2H`Hg~Z2F$3<zzUg*#etw=sz+&9IiUbr9fCeW){^6-AUGg3nG^En4OAaPX!j8{`Li90$P^S~T_X9L+gWwRUww9>?&c3BqOi@v6=JDQHSI!jOp%t*mDa11-R8{005Ej(FYDb;aNm0fvh6YhXJln|BG|Zq`C<9KSj3hxIy!#+|SUU$v4JsjO6Jm*6xoXr!htC@%kN~BB2ahRA+=?A;0)C*hgbIDcki;0qdmzLw-t%s_vY+vS%4l9Us7GkzcwkU~{c!ow&G<D{X5?nWoT5zE3dPB7oM@xn|AJ!?Q-#VqgApO{4IS$Ar$Wul4p*j&{!kS;F?Gh-_jDipZc1l^lukCYCfujw5$JUd!q2+(VR-j)0I$Ze-hYvO2r&j#w3fbe-R-pb01AjTHUYwhJTR2O@v02G4kdGusetsJgy5%e9hdOU8E$g05FfB_IhB{c?>lSp>5TI^D<jRRP*4_LNphj8L^e*?v%r6tZoH6)W;_-Z`?f;j3s4-)XriO;j+_^4=<qOZWI&9U^R~!GPyuZg1OkN(SmK4G)=C@FiaAV@X?1(ZMb8;#B)IQfZoD3{h5^nj1qEyiTqKw%EtnWm(X`OtGFt%%MASG-?N`fz=^E}{fKV1oKLcbf!lxTtv^kKcz6MO^Mua6C+Fw!}Xeva8p39wGt-JRwD-U&Fkk^T-FPFdBIcs$3l%YwODT-LAJb`P{Q$_T?&1c&3rsm&udJLY3e1)1&+p$0jpel_Qg%HcjY)NWwtkZ+SeFYs)PLZ-4ZSJt^d2K9B$0f;Ds+PawPb9X8FN1(EPzYbJdjB=L@oyVFwwj3|17yO3ITJ7Z6NB*x0JVKm_FoEUc6<D`-lB8N03}dM3B61SF+e9m<7X-f3sC53{R*dYW%FqA#|jK;?kmx0zQ*Xjpa{KvQ9Oq)){?j#EkPuDrH&I~`}CG4VQjKC&l!5m5Z2uf5#92BIjbIcuo!b`)lMtdJS1u+uw*qHBZMb-9APc8*Av4N)i<|j(~5o<Xq+2};MBu8-0K0+X(LPmB;&t5kCt@0iW63wsBsZo3>p%%5Hu$gEDvL4<b7w*Is*4RMNGC<`wtEf1?wE`@(!zT&=P%eRXVE<F>5~KT4&qs-`t%^?x3C@Ne@j|%;RS9HsgVg?b}40fFIe2|Fko`80^0JP0d*B3THsT|Iyt|pSj+0&o*0Au0ALN*mPj>lgozCh_XLw;U+h>Y?cF^guA$nA!$Pb-04La9L3~va|>FM7km8Zb#Ymx(G7rens)np47=%GvyoQKNKfU$1V1VzPn=h|iI|%FU~G;dLTyFH+2jXMzpE{2DX(ZUp?jrHz)rC8j3PBA;!w{x?pgq9ZjLWiq`%%9$*Uu{7*}nR?nlhLXu~x$S4^Weq2%!V_B41Yd}ZQbz*d?UwRY@e&D(J8wL?JEX$}J1*n>$Q6iqk;N%lsL8yiW^0h($}g$L%bU&ZHuE`fX4;}zpO0R)hJjc>2R;?_R-(Dh5RuBNHvt$SshO;_$<EAV)0J=x2K3YZMF!W|Igbecu3vQG&oSLB>Nk>*rHT^`8cBNM~ypbL^q+Z&HCj+%*jVE(MI<NjEewS$z73>l2`<>LG8o5ZJFRs#TDn2K_^tBZAsu3_ap+{-h-Hd@k4-BB&SHSd~p6QTF8nLT2hL5xPD(RYo)ES#@7PF&SzK4xjn!7if_l6n_fQRsIc{yKeS8GHv(+M>kjv^?SFEPq@G<w{1JPKplBBRq%z9Ntz$z~4-pCbj;jr;Ca<p-;jXM)c_lt85!x>AdO;wKN<gVl5cE+g?R=MTg#l8LDYF)UPIke-9dl+kT!xP0UYxk=pzg1&^-7#(nU9Fn$QJgHxvn1!%KAeYnJbUq=y93P29(ge7`l%3#MF1`G?379h-R|LuHZ(AEGIjAGB-3V8(ZY+g#_)1EpV{KNtO>ol-Uy2falnO3sgFx=>$&=F*oBia1Ki!KImXl!_N;Jsz{;}=+Ctbhl7Vi!0&OEt*Z{6P1@0nw012(CYlNMux~<B5I8LTcCmX2b2<W4SN_;ujr`USVnoMZ8e;5RxO6t!s1I%Mf1F%i9z(9Jx~8{qaU7_(mG1N?{<Z5cD;h5<@~q`!4Qx36fI}U%qt8(X2#g1U~4vECrN&-K4)oFa$<&L$=2C0f#E6t;=fiHJ5*}1DW81Gpd0X-y<O{+%?B=Q|S(&BpOjBT-G!%)QbOFeCH;oQC#dl8ry}b2nJx%Y1!`MP03cZvh&1|D9o(;5nh!k1#5zd^z^~$BTlJM-SDaJV=C+l-L7e4X6BMhe5o74`nV5X4`r-+uPRBpA?;e8z+wpnRaT4?D8sRpWZKWDD-PR0C>voSj+1QR%&cEy)8qe2eh<ZA*Pq+mqTyf48on3Z%%xl!@(GE;Qr1|17i?fYgP|A1z4YjM$tP>BSE8x@1IbXUc+7x#(M<9H6~pE~GhTI{%o773uaj6heir6<_*-<>27mL4?JO%S4=y801_}u<ceF!d=CSoI?keL%2>rV$X%(x)(m`xaA@}fSLqUdm?1X0yPJ}rXEbFT+_n?p&OKfd@8^J&{(>sVN)6~~SEAWb`*xRBCu29(hF9E5cga(fH?@rvC<foO0?=~#iDwGi3sY<rmcj^YWQsVpA&l*J)SM;O2Bg$2c_DXYXqNQw@`DRIrXfiL0OovfUIoF$!@UN_Q^j{gV>3Nh;K*lqBi>L|dPa$yog_Dc2X$m@x-H=Nl7VqOP<pd;yYxMrx6eE@jM(=pO7nQphl^F5-bcHXf)HOs!Kin``nhXM9>%N6eOh090rmjrW6&Nfu73ekGm$pFm$yJ!am!trqlki}3LBj`tf`i=HJ>L~9nMjY8{5DbrL0$5dcBKBYa2x4{<(B=c22-@V?|gUwQ7}*fMG=nv261Z)W35J%3XO;Z9$i%ycSg~)!4;GBu*|+({b6x*HH7#~E%fHVx<(19ie<QQ#BF1gwP+e8ehmB~FL+MS0Zd(CnG|>Q?%JExlTg+vhoLb7$cV_PCbU_hX?={Y*46)Xs)d5|$z(svlzF&1+<32sp?AnN1dT_(S|xDr<h8t#M>e4!Oz9KP!VZ2Z<Ox-S*7TxRTAb1DXk^iDgKRQB08ma4BmOaTko;sECfYwy`gkxzoS8M0k&=woO<|9_ynN%3=@X|fu;(Vd%JtrZ;kVe6fR5)`SM@-9SK&jIxgD6~#>>kS_CW=Miw!Z~QPIjrfh^7fpJ#%%c5f}zNqgDObICzp-~qMwT$HqGK02i3#FA1RQ1C2inHv^-hk2{`Z_{<%`7=zJL{x9rs`<r{F&fm<1{$MiGEgI(nj=N+_u7Q{IMOX;)8Fq3Up!H>Hvsp!JBDaTxC%;P5)Ybb#&at<i~ff|01o_wk;|+%i*~?Bv|b~K)&Et$jL@!34Vwh-zyu`4K)h&9v8W-}d{x;t&^fM3X~(1{d&tqQCI}Keo#)JiRsha#;Xwt4J+r=FKsqK62{#otSfa832zIS~mt%^8!Bid~iAR9XhgJ0Fa}g>-n-W)18$(nV+e9MEeP^hzxoC&d{5QT-DfCNZ>(c1XEzdN37wT=BOtBMNhj6uYN_f!@cTZ(-*_@-n$R#MoDZ9mS`}8+Q`6h&w!IE5X6f;ZEyVnu2Ri98Ann-9>+hAB7;`@hLig}UFH8L&MrE4(Bb^S2B4%L?{i<<wLifty4P%%v#>OE75KE*}g0YZc^&ZjIk;Z)K~i$aqD1({C7z3&CMYZXkQc{bZtbEe9v>4ibS;m~EWg>WB62}w<cuN6S5>4eXKJ(DC?rrn&4ys(Kvn&?7=|1R3mhlo08%Grhp!I2*lFjE}8fG!|{o~@PffC>nrtEjb?Fb~n<Pw}G~bD(7q5%~!6?;aQ5$n;sUB~TC9EH+~g>6y+f(wa|3kt?CxwX{j=l>a%B5e|fNEsi=qiSPE!B(eJVNG+vy&h{b8D24Uaf=(dHgtbpzqDE6p6NHzCeztI|gUpI-13q2P+V~L70}Mh%$E5$D!d@*Np$!9k>QuxN!NAj`;Toj{ep(UF@BG4tTB<OvWdG7<yu4y&AxgdpxP};Nf?TmUZ+=094Be(<;a{XNAM%Ss+jPE*v8iX0xSxk8nL*7*M&=UhC>adS`DS0`Q*=@AC96}=&}_|);)L|n+ho!Rzd#0CTR7kN0{~+A5U29tq(?kLrs<N{0Ky`3GCi)PaVtUY2WP%e3yR|9*Jy;^vZIhRH?CEi)Q|VX8m5+zI&N%w!Fv*u!viV9EYL(>B>zimzIf^*1&_}OH`66a+)RI^rqEYA5j1IDZY6Pd=xY-#&zp+S5hk`GbrOLq+9m{K<=qKQ>Cby$`*a?TrxkdX!uX`>Y01vwio0^5M{GhsWWS@JLqQM(K;lXhJ9V|uz*52V=|IfANBQlhs6q41fJlqSx$Jj8WWH~*%>1#ceMyJD9@8#zUqvKiVjUIs=U_&1jWPdN7jKu@DbR(g;=^63Zl^ns!$F-+-4)0NTT}V9eD{^xShOm@Tl9>*W&D)&tH5;f`a0Lqn}m0Wjt5hYnjqq|phs<oTq-TGB9L?vpR9e85!E6QP4dtM_uZ(f^8XePJgXAz1WC1muf^A2?5TAg#AA~E>*8JwnW}!$_@ni<g6;gCg&IVp!4%^CRhfc^<=UinhCT!~ou`6=pKyElGpDg)SW2Nw`hDFW6mEf;+6EJE3cq=nZepJ~*&Ishwh>1kO3@605(Ii1|1a1LMXIZ?O)h-dG$Z+H*~Qd?-nx|Bk`E!)%)StebPgGf;j7wM?l5)qp`=2j^%O&%e|Y3lG_N6jf<w0slai{aJ#;bw;*QQpLY506WE=OzQGqj3s~`*W+188p@xc8=Y?^kPRh9GV4GIj%hq^OIs*(%wR~@J|oX{ZjwIZ^f5RIHqwH6=1B@b8oR}mtXAmCSI{B?5M{<^%J;WX*J_Hvu}Q<V_}L1<<!oz#Jv{lURHv2xj_lOMfQ63p_zX@dvcru&|4!)b{xf12aP72>kn1&mn|K>UP}ovb9Gy+jLfZ&L}1#Ks{%was${J+noN-Nr0DjASKy*Ght+Q`2ucY&vaK*bpIYs<8U0@2N145JV;*c#pS_bi=|1sAY=cGm0PdK0j-O(G;SZlS!*}!zJZ$=Q*X>GKj#wZ#w4R;Mh}?!|#<KN<@0kS8mF^;SyGQ*PJlkIYV-znw~q#gS0)C*oSf$`T(jgDArwL4Yz2tP5lZA{~kp+MNIKLx?4Cp;r0`Wdo%vUF1<qKlk(IFLTqmM2T1kIXXTDP3cr2jtgkPRJj+4;$`XKLtgCX3T%4Bbme9N%)b?n=`cnEBflOq`iqnqgK?+NvfQ7>tA!Ywc;`{x~V$*E({J2@3-4JVNFgGk7M<6N!{11OytG%grL@6`m>D>ms|E3K;MM)*_V|x_ih4pht|7nfR^kxP$*xvP6WXK@O5*bj@c?_bFHy-+Ud^mPgHoLy=f02^OTuW>>=F?=s6m3&9AeMK1Jtk6xz4m}*Z@4w=W^fUUW21&E!0O{!CA*l^wPrSPP@w^bdY!sdFLK-sYx=^i6Gucjjt*d6Xh|J<7R=FdK6UKI;pwhbT8=}hr2eSVv4LV+I7P7!@42ZMHGAKNbJjJ!pkmFw%?N`i8p4Yqr@<mRSEFw+?*d|5?ZLBl>)k7M<8X*q>|Lkw`bJ;NIu<A@$q5HP1BEP=zWY^6Ig>(Wq~OPI+HrQTgfQBC0eM6?8eX^y{2#V8RmpSOlYGE0jcD1T27J8Ndo4SjhphdSLvf!RGRH#36IV;HrRc<il`TVF&N67f%}xAO&3<w^u2HJziH6k`-=w-f#~kZ9nBa3ogtck1j16vufc*J}!CV;7VeERAt_%H*4x+5t*)bDSU~_ugZs0guGRirF=tcU1_d)>HW-)+jslwyt5azj8ywZ4GH{c&8E0z-C&+QJQc;Jd8E)F8o<IbD4bu*FGoECdTF%2nfL2P6V4V_Ix(6gE=6by2aygwf28XT~liXPf#Q$i1Tf3&UDM#{V+Dar1^`UmIQRA!&DO0pNT-b0%1j2&r?V$X*HNIL3+X=?tu=6bdAu^<FYn5<IVeP<|5IzBBaethmO^oPN=V)}@{xhzhYK#!v>u2aBt`c@y6F!spC<7leK=}O_TT|C3oU)KYdBRVWs1Ed`3zj!}`iMTloK_-BhnO0xX60i?$KqSl{ukxuhvH&WJ>(79$a)=$bQ1E$J=<ip+(}LC9tf}n@6&hrfA4xAXA6h`S7Q8LgcYsb!R3jJ4j|H3a<&u;1D&CCLXi@(=krgD>DKcY_{|8|_!lJ^pzGC50AWH6qQlPjT{JE3vJl^IQQM{+1uB(Y99bO6MOc3lS!DyLDRA|s`enqW3;$%)ChAp9wNC?`|o-K-2LmuE4k0M<OF9Eu-Cg`GKm7FgIu&9||58f!e0v5LF-?M7O**N7rL=kZrc?<<suJ0TuXz}Re$9*vp!bk~0FRzhxNahdyfi~k!so3w6AEQnaADL^ZuUMXlBy_RAXBRp_723XI^vg8X*d8Kg1+5so$HMuLr4Q_x`_Ara4`Q_2gM${oa@b3GIGrE50Yp5O@d}id59+jykg<VWof)Z2=aP!3os{obz4yY~!zY-dn4iO@0&Y&-2yVbOz`D@fo2Auz^GS1R9}RJ)0F?KDeTgr)D17;R7qG;vKzP$t-VXEXD+U-%S%fX?lSx>WZ6%5EszzIWiCIRAZLDf%6ocEnK!N`_)NxiU@&u8OD|{!h7ob633XtC~ub8ACw3<V;7>onQ*d2R69A&j`HliQ{WKXwk04CGDH^?nX<YD%DyF$JKeAo|_M_e=iy^CvWp`5)PkUpJ#$PMPe&@RYZXpE4CTjQhA$323z1@2l#B*&yudITN2ztc~uW8&8W(n{LXEtp}6OhW3_hgLqb)G$f*3l200q{%)vh<?2@Y1N^Y1P7;&^@1W~W5=`Ymcgi5zw3mS+OY2yUDvV-YEx4&+10xV4t7f&P0)4$DHZM3VCKcz^zhN_mxjG^SRP8`*{Pw#4zR*fqU6K|0#D#4)Tt%5C;oDlBB))7EFUEc7kYMSQW+(oP_^+A_g1fzD?f5{JqPJjY*xz15)wlzzuc-C=m)T9?xg}lxBwh(SG00#;GiP6ua3uTXHmbCsF_gOZ%kKsy{)o|e7FvZRiRc%foUqw7Cm@GbRfT%;(iY_zOTw(g@XqBNrkW%!EWG_kVg-B{fNv2H73eHLh4_Gq8Wbl1^}7MuJpKO;pc*MTR*^HfIB_UHN)l{NJ%VAsi>2(s1R(uz$#453qBSE7#6No3yTM-jUNSOLJz{EK{Zl<E{p>RYpwu6uu8aAk;Fx#ut&mQa#097K*1)6+UD(ov84vFi4#^az-t%3$S=^eS)PFr!yO6>xIuH#h3%ew%`j@C*{}gYy=C*E*?)#UUTJ_1&gyK_j*n*>G_97+)n_oz6SGI;m$*>R9Wn<Ce(M?L<{NZubgQLK?ncFRX_zLC&Jz^Ul;aVTf*IAVmQ~mHohElERtku)%PR|@f}s+ii=kiP@?HT<Vn3A@nuUPswtg|750!vpdtgK=bZZ0mqi*G{+)`qimRf03IYdH62pu9=nALckHou4-SuVww()ASkV2@AVJ1FT?+e$-+@P60kg0-B}1n~9$T39A#J%~aDTbuYEnQxlPal{a)EQ46d%~Y}GJ=tPOF5i^Ir_Wq(!>v#~n9&0|Os5a9atZQa?+fA~)og{#61V6kbg9pN4I*&eH@W6;8|!z8#$V+A1eLiR5>EmI#y_^`_bb;|b}Gk87=L6gcpy|h-ev^Y4_x{RZ)&Q?FZYU|vfp%{H$a>a?!9>sLGf(b-^TJ9c4b$SWNm(7IFjV8W*!LI9pj^)8WE+s6Pi1)a=(rMk)l(~l0I`<4MnV5RBSSe3a%r70rXIUZ}8GP67B(i9jG~Xzb=*UFa`Pv{bvs@$rBjs&L}0^1`|lxd7+CaeoLGE%>acsG#KR2!5OT*U-peMw%6<ZvDcgK{Z4i9O+bb?{A+Xaz3#OCN`-c(=+-VD{)FU6u-y`E2Q1z9XtdsPnc5}I^0vZOz^-T15%%1sCd2LMvs1Xk0=L}!WwA9Xi{)B+=9k}@*g9mu^DDb_Z!S}1>2NHSM{N?8%9kA6YwSb?9%>R=@}Y|e3yKJ{M=NU|9cr6xHKNF!>KIl5O_jQ|>)C~3N+dzX1Icuxpb&0KIvc*6=Xb2(xWmG;7rk+_^oTLoKjuJtJ)3u?kt1WMg4+~a8<J6xNP={bX8AnG2rm5BxE))3QyRDVVH`_BweKa#*jKh8)EI)q{k7qV=Lyv+Q{H1zO7B_4G&1khXlQi-^_@?xjk|;y`w3igNQQyqyU^{P5=-CI7h29m%6fZ?vCjK2r-d+_AkENNcT|kAa`&-oFlPb|v=x0I3ws2T<JRdPdOs^nfNHc=*yY(w<t&#S^OB@y2*9r168#S1_}m3<5mS<mL%rM2pMrXg5@CS4KA%%#xOXNfT@6nNsux~aPZ}+~r#lj}rons?A3gtppu0%K9<q^wkrN%}E^|sf%b|LQjp)>6IGQB9%Q43&!P{*|S<1wUuK#`N&38drI8y_{`jK2I-{>f><;otiv?m`o4gFpvFO}xW51PO&FZZS1;=b5VVJky<Vuna}+}BQugX*I8Rh8DCIl*#I&snYO9Ip7h_uXNg*2X*(>T{q-7M8*;{vd)nOgO0(GG)>U4;UJ~xfRiJN2UW=pw)7pq|?bXqo^zuv~wvb{?9ne$BiKJXE-H-dg|MA0d_~n$v|tOHHp*IQ$@Cp4jzl|ZM2Qj2*tezC~|-giqlPPRUxFRHUFM;qfXKC8t}wF5%5tT(q-NxWvbHIM(VS?Y@Y8Q)z;RDKNJX@rwLu*V>6&gwL<Xq-qq}z%a!SnPWKn&@=3iNf0Q_sZDx90H0t<0+oq*0<@8BiHltN1z_n~m>9+x$kO0LEfD<cXawD&kZLiQqlC9DBpt5~c@S3V^(B`}p|A;eX&f!)=H%LSsgXMc#?92niM&TGesDe-!0;)tZ7$T<7|0yttFxm!5B$0Bl;1M;*Q=kU;Szl<5pes$UcIB);4$=jN_zQt?&u5>I8a9O=z(0Wu*+A2oVJ{{w_R}ylwZg|8&4iSK3%W<V4WXeJ+h^u6Ro?l5IWp+Pf`bfdKSx#6nNz|ghmM!7XhW9mkqdl1{|3Ybk3+d_K3KNb1f?2IkzvJC<@HXtO&%FaD~Ovxn>1`woV-k<{VJit9EZ+S8tT9lw5Gfj<HO}?>oo1#fnGP~1pX_`%Sm2u*)p$|r;n>5@H&MQ_Gy8yHcQpnXgZkS^yTI-aqQZQ2I`<)S_dENCyRJRB;2x-NPgaZ^P8oz9|z=Guv0(p@kS_zpuz!0=0NC;9^}L**S!<47sv)bh+Tp_jwt#$fN|cwuRHhDK^XB#af1JmErRf08SD}Umw?7aa(ZVXUMw$3BOft~=Vvs5B^H1(NL+$LPM1Hi)R+BYbo4R4_W{H2Q<!^~fa9h(Ug;{0xE*xw$N&n6QQ!OSVKWu22ek?UC>ljU!!>4tvQpI0mVzECTbgG4l;yojQtSP1P^%TSmm?-x%oe0rNlUgFHpsL)4Uuqoq^G5H6VQYc9F(0CBNiv)Lsuh5+-N8Uhw3z~B)X*lCR7J9u^z4fet#r|C_$pB>pfK_h3Kwwr#=ba8vIiqOp@YD{7+O9c8$z|h4O|B<%v4h#02l=1aQ%1ZdrSQs&1C65}=z>RaZ#U1WhIntsT7c87_B*Vtm7|eAC=F$GmPSjp-qebCo1*fLp{|;#r?&11_qJg>X<@lGWx`_kLr9Ml@~69F-a;mo#(;qF7Hml8%dBOO~l2+C~thLHVD+AOlcAi(eURLieP*murbn%?27v6C<ItV$&eZG{@1ITewh9FYgCWykH9sBnJbc|MlnUk%qMXc;GnIMglelIJ{BH^NE<qm?~cm7b4-RI23Hpn*|dJqc2})!8)uV#v9?B47wZjb+qa3@8GR|PXi~yeT=qhyNopg{BLIyd_vI_?492LMiYPF1IDEDy5iU!d5xWwCU`|60CIY1GDx3ZaZ;8?SEi^v%e#nwr-+&rbX0M->uI4%_h_<F1PUO$$i9)VQ7Dhc1_c?2#3}AVi7-u2|H{gFm>1>)pAf)HwN|sa?sm~+4BlFq>Y37%F%G#B6q5)jzU>xaYt5ZlS5G?#ZOEqGgmtynoYvD06iU#Zu3=_^5T-cASRc2O)bc-^`n`}z!8m)qoS<MXI!}(vCv8!p1aMXWsT34kBhRN>IRW~0Od~`nE%2Oh`<WCT2qagU@HK+3D(e`U8?3-6$ykY|b`A83`C2~u(la?X+6Fa&tb3dGbLBF~DGn;61}_4b-OR~LJa5raU&?NH*Z}Tvq#Yy;hm^5aFhWomdMv#~LYAsNr)uJ1PTZCoWeW)+WUtl?5&y+%v(m}ZnhI=wN`UA}6KS;h$SbJ%Js)rVdEb@zzgBY)1hTE?`=1CT$AV!XsyyV~h+6JADsoi5hKOEuq&*~h0LG6u%wAMdV))D08`b1r9#3S`i<Ty*RZn#4e`8FfpWb`zjpUI7SLX<QQ3@_sDaJ;CMXtYXT`kGX#Nbn`NbFR4zDE59sE($7gTmFSzYGkb2;C+70_j(?I>pc+9|OC~pNySAx7>a{>H&R?Sai8CdIS-i))Ln0v@LxR@5Q(;<!X$!?TR2NkuVnUrwU&#)j7*-&cD<QiY3$%>ECXsNsV0~eX?q&0*g`fM9498#Fx^4r@ptEjW|a3n}WbewY4CvFgIfQXH$T!*Q6p(QD)i0F-wg(&|3e$i?XR=(4~c674M~}`m_&Cn6Vx`>AfkIt;t@-qMnQrEYWTS5atT$<gduhEfUn6=dXB@5CA;yb?G2ERL}eSF0erVF-u{+B7+#a?UDg@gq(*L{%Rc*kV2?09XtWnXC3Hl+zk2QAOdWvEQq0mwzbE*S{W!cD9K7fQj-=wl7@!)sc+7<ks2zX+vp|W(psU0-~LCh&J(Ruu@r;>ajE;MGwn_72(#HJgSz=pQ-`T->7=c4!uYfu_mmp^SEfkp%Q%}8<uAcUfL||vRA{QuuR{$e76eNWY)t&7xhzMVKR^I#>rPSjD?@#xMwdhbU?-?E8k&dlxUbo>imBe*ND}y1EhfFo45BPvT&iKHk4{U_qsnS)2}|3HV=1%}dGZ|rgfDc;yQ^8AhP}d6@{WX<yY=!Uqt*3gTv0coo+nGxh-@G5K=~X6m{l5AV{3#-U>eU0bHigM*8P8sAYoZc+{?;=^uvxWid3fg;obh{Jfjk_iNRqJX1?%{dSCD=`!5#~8sbi$(ZrW$^MU`?;~i#OJ3nO{W<+`gV^s!WJ<QgbQ$E9h)XMCwRw4U8$!;42R<-9$W*kGyA0y+PfIm`BF|zf7#&WcAjw(UbxRX7Nd#Fgg?|F&S`F)~lZiQAi%nj_Ikqe)B!!zGl=otY~55CxQw#SI%bSWLx4v>Hxl81jW<0#`wE*?A=M@PcsmK)98CkIPjUzY1@Ss9B2(@%tz;ZE3%=uZT-SuQ^-C3PEvwQC!+O9#JDK|#>uDB4=uq8_k*kjq#0*YLj_+s7#AmCS=RZh53so5|&=8$Y}NrX6QNsfWI^Z$`guV9l16xVNBg7O59L^^DUE%b`$l{ER<}RWDITBk_GJfT*@1OPTQgt#@QADGW*R+Hc*+%Kto5@eTLYa~;*A_%{TpA>x3vHnOVoYTa3(R9o{2^}NxH3@7jqg<3%adBBl&tMw4#l83UvT>x)@0k9ETLnxJm1@ssl3uX*!bU=;5tltuMRM9QB^r!X%pPII2Uj_|B(@5=}=Jb&h=msjjf^8cJd;9?4MUtf?BEfA|XcIGBM%v|T*5?7apjUroXpd8q!nI+ni^^t#50N_y`*a5V{!g6}dL-QR<X&&1EY1N{y!f-Tj&+jnetfkO(<MK3ZzEV_A2BB8g<;8<*0WtJJ6G2TPH)d#vNgQgPW%U!Ls@)Ye@H<2nN@HZH)eDmh*bgHFjUmkFm4*NYD4$$-f;G#Rw=H6rH^qArj3Moavx<VLm(ca_JTUzOG?3G@05C}!Gz={XI7l%{XWAP*V3?|3w5e&!|I#lcw&5^{z9}l@!!-`XA*U{v&saTk(v0N;KX@yQ2SkbF#oFILS^yK5C#rNXB8s@y7(%E50F$kGlpZgeb4R^;N&t0J4&84Cwx5HsmanPBVcAVnftN|M^3pvje*czu6Q6q>0g*MyrdVq+w2;q6Z7UMeKNzgg1F7w%~~;=sW_Lxq|kO&4D@Q3tChG~nak|A1&U%U^rddS0y289)6HX{-jmU<)Ug@N7+&Ch<eaWuuZuANHuHp1MuN29o2At;Z(F|pVZs<fAP~RKH9LVDv<X6yLAAxlu96z(>(eR6GS<d;+%4YLv+B#|N05Vw<an$awky0tm$`J%$D*55Gjx6^z^~NeYE4A)ji-VPy!46iS;b(hakdsCDhl@$!b~?k;NX>t^T3!#kw`J}5{=c2(P0m?4VT2UErV~>U=?XxN=n7v2&4NYRg0IH+y6>6gYSU@^ErMtR;Li4Mkd6#iSP4un}9a9qL{Qw3T&Yjd#MVc-}N&?Q#Di)2~bvzqNK|mFTd#PGfIB4gfDLd5s@BZt)FANvIXKyDxDAPIAOJ4dIJdrkR<wiu?FK17q5JWpq%f{-}N&ZVKzw0mV_mu7CJ3FXuO({H#*@Z8;fchHgd2|veo2~X$Q&j4$}TA%o?%bD%?@1GNOejG>I;b>yr_x#(xcRi=!Cd8|X<+hUVh#=;Bpooc;%bAT`3qJhmTOc^cQfZ2Sv`a7~mx7GplqmJqSU*FtB1-6VLn$Fo;Hy|>n<Dr2BC?Wg%wE4+~ds5Sq>n=Q;Hvbu4|5zj)OU`4QrQA?wqRn>JKy^;@Oib{6Z*M&AC(y^BEfzQB%-y6}~tJ!q3llUy=rd@)cE7b<OzR!>Q152zhva4;p2Fcv?D?vf|77(jQU$)w6_e^j{*D~bwC-a3I!Iksc#LLGQi95d60ZwWRqT{BACzx8<O7CaZIS3s}KS%u;IZ`N%dMRI@qb6ko1t%%MTf{69u|@Iqwzd}J7OiIV-WfQtDizAREL~8LTTe^bB~I^yosC-nf_^|M_59|!*z5SIHX+mpqO9G_9PtpV4#m^zY+f=fBO1(0OiA{cvg)&r^;X5XH~9Qtr`+s{Yv$1yi6)fp)}IlKx?W8~;YEw;EZ4<&IrkRU21XX`X?*B`1)-GCqvR?M_imyg4$8ypAqfP~NC;Y3X8@Y?p%Sh{FJf;&g~i2XM9<^NGQgQRup9`Ap;6*Y*r-DD!o`F#mqwz9IenkS5oHZ|qK!;PND<`B7(&pghB6u{qE)v5!IdYLtdKifl|qe`e9XTaT1h(`X%<9%Ex;5Y#FWxO;ZhtDjix~>9tX>!PP|J46{5Q2mqKJB<53i=(+}S^Lgj!@1FB;NCF68MMrlmNOGqN&zZB2@L$n(q>ilO@c?cPvU|TKB<e|@!l}}c<bb~-@!aTOc`Y-xq$eyet>BOqr0^St0d(IApJ=y~RhR(W1g{gb4pd(I0mHCC%vtkGWIz0p|Jy~LzAH4%@jB!qwa+S*Ruyk_wibjAE`Vb-O6MK^i2yg`i=r+$UW$MDqC$5G5717qlj3sTJirqW())ZMV?K2E0HZw1Qf?<0}&`;XWw2%B<wmx@(pSK+5_7XTC`NcW0KDZwFP>3wb*BcOKOs5{V7j}uOmt?90Km9hxj#p_N0Kn=-d<FNSLiKMO0EpLTxUvq`w6?H_c68!EM+=`m3Fu9`inCD=K_{4BH8>csTw~Qu<f=4$#uxAP6s~_`RjZC_6FGOM6{Q-pTugT)iedFEyxj1|1wf&-xenxBAkGvX(_6D|Tgo*1woQ;<F&bHqxtfs3R;U7>pbF}5<prBZ8`^L1FxQ>}{a(M5MXpYVc!>i6Q<7<1XTY8x$^mDgI-R~0ap1Z0>r-<zkwlEn_p<Af!yr@X6Vd9Pl+Ljy?}wqxv!c0lm@qlM*6w=)_*qHFjg~3k9>~GE==&HBkEr};2!i)?M<qfB0)scP!^lb%B)aMXDg$fF#c}plo6NDVti&28!`ImFw^Z-#n=ud0&;#G)$LI8{8s*YtQyaRxLUHCmZu*}YjVuNj66WKGquNo;662TA6@6b42zy<!WC11aiVls81guiCBuG>;%@7~KZ$jw9a_9fM1O9Vhr*srUi#k*9(wY3h0x4>O!y;e)-+5L#ptuP9Z(<R;z`68fR_k1I_-11HbUqosvW}rhXa7q*LDS)Ah9;NtWupumV$6iUY9syU_1C8Gmb^XrBO*4veshm5k{iz7einDuu13sqS^jMy#xNCq%{%)yPfo^0+y;_@h^j*5F!zheJ^se{b0~*({3V`_$!2@1l4cOsT5jr;at&V<WesgyI7Z}I8j^3dNkg+fF23Os5gt75subs@_Hpne>8j+SYGDToT|#_dLRnV}(3L71_4uO=!C#<RVcld;!{$EN+fvfnSrtA$IG{?VR`mfugBwml80%XW_BDd9=Sd2ZSaY}*K@Y(~%i!v|#>Tswr9fuFjs^K}qC`#r(pcl05pbLF<DN_8Pl*#i8Gy~sKuj13;^i`!>VLiN6oS(Khva`j`5>km=?hxV87@JU=A4#x>s%o&_hU1G8^A+d71Hyo25%APd9h2NPWVzQShg-98x6(j5;6y;M3)fYLr}~*)RH#fTA2C<Z03}gOXHrdE%u0Z7UvK`B-hj>$Btw|2dR;|UL!)Ob|f*^y>A=VphyZ6Gh*?1$Ja!iC%3fx<%>-ym`4Zbo-4(u$VTwk;fQDX=pSTv+u8C-n;vO+tYl~P(G;H^Y&ODpx(k=ErSyCMDcUL9S|YN07=GVp53<?m<f&UhQTLT<(5WxKitwrJ^4a|I*wMkB>H|Sb)rM^IH3GJt=4=L_2@St2{^O7arxn2>l`LBey%U|N+-y(?YUmLFA<a+#OVbr{hO|!;Aivr+^%J0MB6?hHQ!{!ci9ji3LE;P*9R3AB9~H&=JB3_!bqOus|7tEGG_%@ppLYoBH3My9E02#9nEdp{WV`=fC-b6cs;dqfdma>Awyj)3Iro|A6}3e{JZu*mIc_9ewH)KZW){QlLtdsi5$JiMvbbK}>Xmj=f?LLw%nD+XauxEI53Xfl4ws8>soJD^;{PxrkAWg@5&$`;bArxVFokk30}G^>ix(|vKz@Cd1FhBX0BC{Xm8&eawoWxp_ideOJF`xp4h0SE`UbY2Aa#eoZ;-I_+vcB{-aP#dqO@D;ROQB|uw5mg%;ZgaN#uf00jCApffcZ0OxOK0y`ZU-b3%=vCMcO8_uBcR2!L_%Dr<em2`dW<L<$BeD;f%ZsSlh*4}Y}w6qv#yw1>{V^nFazPSJp~aU{qPWy?K<*S0Np$`ma*!`wnK?uBG`+?K=7kx!o}P8tj#E-0HWVGw#gX2yEhM(|?K&uf<|uihD4*%#&{niBhRfS>M4|D%Mxh4MF*vf|sPyO2Rm6r7R54K9JtsPni@)t+tSMs0#s<DS6pAeFsxm$mK73#bU_&3uJTHfiY?wjjKQc(kMU^n1U*X-ZU#N$Wv>9jHZLC~M0Q!y;-p!|B1b#XKTwr^zEGFw_A4rigJ@0P5{4EA%lM^gx&p?RsDWfr<xXHL~<h-Oe2ysp+h&;6uyx_@P|61Gca}DKnnh?<g|v^ltx9$_1+7vYZ7?X`<rh-Q$|%XRS8aXN{dOk@LmrzyHs4p)XpDtZo$!p6J8h$}xa=B6<)#;<wfCB^X%9We0J0pu*6bvXiLFU<6`I3X>tAyY6KpLkfHaO_hjPf8ZhKP)^{O6tBc2E^HM?YUVzG@j{CwCV)O`Gq@o%Pp=R>&t$6m>~zMa&?9j6glFrZrxYBb9jg<AaAt$?IlU^(%h|Lvk?W3rXK9~+(xk%&zU*>c%M_j-&{760f#CIrcnj^gucK;*s~Mtt%hX=4{unG?XF<{8FIe))co1<<T?&7NBL<W;#o;3PM98wFaM2GQn(y@Sud<^(+A8{M3)iqgw=0xe^X2&T-8@H#2rz(X+1%PgT-O|B#panFkM*}d;$k%o-ViWL%-N9lhE2x!6W(>lzoF|;CN#)1QAGHCasgX3#H)OEX#pcMJWuDKi1*CsYZ+=67bG0&=;EC(2>UWT=ev3Ykmvv`K^$RT9_B-?p`=Q>5>d8Jl$9>x@b|!M=l6qv)kLYR6<>@;lA5q25em9R%Y$tyMf!A}t4#!#7b3mlaCs~cYp;<k^*e0g;|sBfOASG9yf|IFlCcV{82lJ<QH1q^qC~k$=2rLOL!=N?+hVbSd)%)#D?a<dd$#}}Cmf&E+r9wg*IH_I|NNR6bU--`8qlWt076;C3*$3MehBL!^!qD7A{h~i&<iU|9PF_Bq$6O1B2e4+BT4L8o+>Tw7J#QzJWU#7O)u_=!#aSddY4H6JvZ6k?B6`m9ue7KDwAB|ay$T3+0T9+n$65lyNG9y21|F;iDL3%vo^7?xfn1S&9EE%x4U^XMJc}0YIAPks~G@Bg}@pGrtT)KaO0KDd8N9v8)dbBRGxa~Gg%Yg?#YCj7>G{p%?mp@wtqm+9my~#QqJh6b_hGI?qwJ~*1v3|eRwX-%LQllks(lQ-Q?1+O%U~WM>D`iF?yLze26`(xV<x$_#23;vBk_4KxKk;#~mMb^E&Z2gN{$KaYQGDk%NNM)(D}_CqrzgHH3fBC8}dLM8^|`!sUXAGh~!So5g^SBMkxx_~R_7kb9Pp6VW(!cb$B-6;;5pGf$eqwl&<rjkkD28SkXFmnAR_KJL*NN3m_NWS2lXk~YT7oD1GdGxnIZKMSI~hNj|8Yey$#_I#S4!ZI&Z^HF>F$`By0Wv0hFC1dl*Xba^j6l&MGgY+078WiuBOmOV+zn$t%O>O_AACj1p(!Z=dQh5WXEfiW@{;eUvr&ps(4=Y4lQF2u+<EsmO<P8C?ZZ{lF?0irFNSq=i32|!U7PT#QrI~L~fhk*MxCo@4H<Fr%g+>~rIY28>xWG)|aSA*i$BM-36`EzY6;MUi&T!A<+}PsFmA68e!KlUJs!KH?7o)uave~b_MiKn!Mp5BL5h?LWo5EZ_iAmOA<`AxXB>g;_8zIAL{-wsOCoS!h9xxdu2q8M)kXyVS2C99B;t$XyTX+2H<Rw?veVIi_Z~Fz6h-J&A7D&weWi^KF)b%uV<CS-WEG28Em+7~;XRBiC<lIrB&W=y-khoa{Ybc+_Tvu1{5b9k;X36Dgirs)87&4}Z!8Ly%QV<V>g)M&w^5WQ+NDJ8QXc;?lH@G)f@u+!@m;*TzjRkua<m*^r4x=a{Oxu|Qw_;xr!JXw|qSWyIg&)7M16)I0V$QGKLAl7$f(puNeC7BKiE31;uG&G#uZtB7;hRE%Fs<_J?XfOaOBkf@f@u+kcDZf&x%BAx)AjE28rfBOO(P7ybw^7_-WXZtY@AE80yOKUo=xeF-)9a&EL0{MFEqmeFRi-P<g@j&48b?D-wh6;`0B%$v~=cY?rdUh(?9ijr#b2g!(x$yFQ4I37+mZ;9!9$28)Y$s2xF$~(x=sdQ4H7y84mmQ6%cYsKg!EgTL?*fj&4*R%G@LN!GIQ;M|>n3MJGTFka?LxG=Q;7ZcG9r*!~kgy?URF9VRF5bOvlB#doTY@?wio)fyfVgb)E?t;ff(YLt(d(e3$cJhT1?VJnZkgijU|$0qE&AqJo?=e0YXYK364j{M-S2~~r@b~C~p9re$du1iO?V2pQom{9O9U>*H+1$HIy4U#!KW?Ob7Z)RpCJuUmfo74@Jk*j&C8qR|QgAOk?V+YetVmtI==T9HrK_2q0O_?FP`jdQ!Nx}3wd9-qiWAYfWO4dR(frtFdPZq(O>-TpfEV=BK%fN$nb}jZeiD3X}2-l`l)6nCSRxjg?-Or#fGajBO<F-wl2POW+vd!tTgmp%NM7$L=e7P<jYyfoM5DXpuNaf`|S2|vyq3mP6?1_It<0gFC%7YECL*E1T`k4)mH4g4WH8{WOBzy*Mxp*>{tUM!so3vVQ?P2o>M1rIjSd7D{GZwSqr)OknwS}k}Wr_3T8WRd0YwR)F-a%Y+mhJfFV_zKV&*LhTcPIs`0LSxgB?3_Y#ihF#NyhcZ$Y^kshwt`KDqS0J3p;_rwKxa|my>I7oO3!$lXHR`V4Jo}I6fY<Dt55E78i{yw*7a9Q-Q#;H7Ap;p<taFNp-TtA~2KkWP7OxKG1wWE&LvnhIT$SK4dZzcUDCs41`XOZ#6I!qs{j`;T=<J%9X6FqP*&_zyki7d|52Pi^`<|(K>{}L>;gJJlo08Opt!6WLLh%XFOU&8Obz7xg9YR-ZD^IB8upc7t%t6?Ez{g6#UEAoZSit<_c9lOR2R_#FB(e55PPUY1CYH)xhRU7LikbPDV1qDY%Ibv01>%T<Azz8G1Ec)2!*C0ydoz)}|)`*Wu;f3K)6Z0M8PAtn!F_Mp<?soY?g${n<nWF7-HR)|CLOC?$!yBE^ctU%6(QU$nc`*LLTy-dX02#of(Nf4%|~P|C?<Iq`0e?0p59ueVO6caH(CRTUcM`tAGtfv>1yN|iR7xT2vT5`<lSp|k9V2i@zEAFB!?qt!P%cc9!WfVF~9ArsO+No@3cuvb;#o{^t+;U{>zn4KE&-XAK3A1;r&h6&k~bIH4!I?sUEx!PdHfK#!l`7?<DcxhuQEjZejt^fGq+^;+aQekx3x2yISM!{)lzv2)^r*9aAKO1i*lnO80!^*qXJv<vl`)#Wqr)h+TMbb>4xRMX*TQ4&-Sztx>(F~ron!!MYBMTKSFyH&nHal;IeV_F{Ct~u^5W0V9V%djA87Uo$d*dthZG471`EkHc)0r09(FuuO(ES#$QSW&WI4~s%R{^&lx+dd0Dgez2UAv+lyPgvRC?E!a!U>ww^ZRy;z97A4E51Lps*oTd=)7(EBfH2jdVVRS?gxl)aoudlrRe8S?Bw(3Lrl2|MT3^WQ4|HMu7i{Mr-nN%*iB%<q5T|z?cpU_)>CqTiyq}6z4+Ki!=Pr!l`W<J!~KSL-cRRAdXP5-)l*zibQbi`RCZQ5OANjUH5l+ex~G@`>Gq2@6-ni&KX4Bt6(^WC_5SQVgyV^2tkVLF<IE1t4k7;FnSg~y#YmFbC?DE}@T9U&@PUNSDIns~qJeJA=pV9N-)e|D2eS-$I8Z3eoHbQLEhl#jP1ZFMmDp;<RDGk=)fm{s^?wE4dGLlc0F<CoHz5gIAc9)XDMSf4JCBA}J4k{t%5z|hIbm?jCyW0FD;xsViztS9>CnI;Js1Kn1b(s_t(j@rHUKlo+7(Vb^V>NXlwzBFz+>stpA2GPn5ohSRe&Ix5zKF>yIlZ6U#!$IxONB1S%5=DGrJM5S#>nWl$R=fM9l+P4{>?v7$W4D??c)=ty0EaOQpif(4}k&|GWKrnIQ|@ibGJYCjM@NtFJ*>R<BxD04OTnlfTdn@661g35_zd0A0u!`vl<a<Jttj3pS|f$_|uaNjVG;5e0&=F8vV&_8De3z;J9w8NYBVeNnJJaHLlhCUyT?C}E$4<+2Amwnv3S76FYf>{m5!_zaluodS72q8)j0b@hr6)e)1FGRWSdTEa(DW7D-0Nqh}+l%WP=2(gB4b)vE|Iv@X*HmxNOvD~LbZn$bM)vO$4Al=66F2w2|)+3M!K~LHaxX4WGAIBu38(gYTm2Vh~zWE1iP-@v>cRm>WcH0jiFHHjP6fkMjaDo0q-}du82m6wH!T$VwRe(X$+sGE^&RB*rWg^@7M4DHPjr+YdA1)~?a8uQVEaTxkeLI0R{JJ{WFRz%Fj;fx<enfapp|i~hHWVSEG<7wckNgL5JE1}^=dV*3s8|Cjh#x;JEh-hc=b(h^_oA;m(4Iz6sUV<5t7v<5o5n7(QESGsT_0@6%zi{juA{NW#;5doHzPthZp&kt#Sbt%^oGFuG!M+0#8Jv)0vbZ{(MUxB;IbkT#@96d-X$y5L^SzZ;v{3m2?zwCkjKCHHGj1}xQa*<5N?n!Gv>zA)`Bj4lAk@^JAn&J3o-MN)qs_GACb$VH0XsZj4IvEFmJr3GfCK~vFhXo>wCHII6mH9#fEIRvY4~q$-TTW44G-LMs9L)y}d4ff~2|zygfJ&2NACmFV4E+vCsYGta);_s1}gyB4D*SO$g0xBRhpvET;1$!Xt1)*si>pzsvu8^(_O$<!gbFk=ri5m`Xz$SSw#m2>KNsz}wfF%Jp_xLsc@=!+ijjy+pXcP!Nip?IhOit=OnMJ0QZB>=O0NU~DUK2cvgRcV9C`E-ciM{`To}J7$ACqgKcD&fykLRVjKdu!Ms>y-fo1mEvo-vRb2;C&?O(#Wj-E8LOvLrx)FHd^>1IN%quIhtys-Ambenj`k#iAak=tB%Cn{bRLuu2oeT+VowTOzKE;%WI{NH0DNhFEc-tts}#^nt*EVaY+R;2Q+}}vl;0}hpx1Pscbqr;?Ntbl%vFm;u6rMsq$~u=^?LYUc}DcO-=X;Y$N6x|87?wnVcgKikW_2e+sb!$*?&v~;-iuc%=+_Vd*N7Ojg><eJe38ASe~jp%rHa7H7AM0A*{a0>QVFP%BygmwJMk#Z`J>Zq*ReJdLf7WH?_z?$Tgca0>1Nd{Z68a8HB;cbe#dd8^Z;Fd1LNv9@*CkHldd&$vCYMZZ23zG@z|TGaNxnzdB*IO+d*Y%ZzqbpVWTMAqEWVpCL+LxaiWhPyC_dl0?-TI&&B+1x(1JAK<H7D4Yt=qj5X=%F0n}27Ry$w#H~D7xoO)W7=uw#yCR|z6{s|187Lr`c>2U;1Tu*1-%B<iT2!C=6<^v=i}7Mf+-ywGP%fo5oUl{Oz>uQM(5{%Ij_#(#*R9u<%pjF@c-`y=%D|gHx_}(=X?IS^l_%AT-h~5k^@QbLNn0E5AA-TO4<B{nf$O7b_rJKI{4NYrh8=O1y8I^+9s;DqE8|?Nb<3~gAj=JGuy{u290K)C1-6aGUzgxidI=s?4Z_nDIK5-Dmjq@Ky47l@)moQ+5cM7g(_0d;3!S6p(i_F43a9Z!p!O`Zu7B?UvbjWM0M=RRW^wtid#My{-4(yf<RJV?h8gN2y;eq{TP|=3&ivTws*ijnd!$6f2ioc{ztzbtYJ*Wh|GqzQ#$GEBb)X(y!64YAwiR=2K0HAXEsFK=YQ5vdh)YEa<TkSUUN^k6zqB@`qvn`7@8_unh_YN`aTH!iO@@|U4p}xKW7g$fX1>;a9d`R6RDvn@D$eQ@CgL^brcPw?t_5XB{GzJwW~-~wevB{dsXHX9%Xc#murF8jA8y1WBkz0UTKLIeVsy=XAO(ev?(mg&i^CR7CYg5^K>c8k`#Rj%R>2F9O!X+PeW39nH2i-K70K#z>zLMGhS%)uZ;)@Rjq?z`lAgDf-n#JIPlmB-}xyAOtLjNb@Fg1jcGLEMZNMPt0dP2aKfiUsuV##wSsSLYN#OU-8SnQmJexh7rj#s&2S{$(q}2E@tjJDCMzZJJd@1xqKsLT!K&^niXTu`Px3-M%OkYs-+ptzB;39sg+Uxp1nj9qF$VH#iD!wW!CEwkZ^tF!x;8?S5LjejRO=BJ;xR-qcIFm`@{9=?)!3pqL~f7OPMfqVZM+>XekVaMDI`5SN+C=vuC)^$bV?z}+*SKhts{NldBf50kC`8wkI&{>a{7x%s;Z5PCz&j2XPuGEN}o11ecxwjk{&&Gp~wn>s_z)pZn^Gpk;}+D<swMUfJwO+c!)p8k;g4N|N4X|phAK+Zlh8O8jDSWI%xbWOG?rN#5SQg(R856#hk+Cip&*yU-U=f=q6}v4Q_~~$X>eX$e#KEv0<db?faA|*D*Aqo$qX&1R=eyCyrCKJ5ON%a{c#U)<p!(p0=yqbwtQIwrRV+MiaV0h)O^%#uQ|6BRC#~cj1rTv>0?67HT<!70W>fHkLphjA{sIyyrrRi!trFRSWi$ia1N7TxSCsbX4<<lG=0v#RrC+net>p=&P0xdRTN^C}A_;UbAW?0bhR=bqw~>#bancVFfV=Lrp>Pp^fCkEAK=^s0_C7>PtJFOxs<!Fh4K4`tes28^HnWwt6p8<2y8&!t*fwQ+twrw7K3G-&T{r-F0bu67FzO6=ykvRj~I@ilzgQfcjYpheOz`kSSS5gE)>_vL5=9Wc&A#<nxCp>#%dP_oIeU0P2UKep*!V?nLa#>^`;7RP+_RgV-rtDweE))LY2JqYVZT8=4&1dIr|<O#U$?NY-iomwf+%2q*(E<Cv4<>;-1YD8e0bsSIz*?^UMtsH^Cq8?givbE8}?Q;EQ>(^dVTxGZb0>BF4D8*NFrC1T<2ouCdqh5~Cu&3VCSLAx}5YNR(yP&tUwwAtm9R(}TzFCja;qX?BlzSG~5kO*v{H*zZql(pgIkyizTsV%&v8WBDe;xB)(o^EgPnY1185d{PTQ1z;p7n=$YOc69e!t5Tw@=B0g<Tgw$(-~c*f-@E;XqBUAO`mi$(|cV6KTZ0rFMa~6^G3vj--+q=;==Ds+et@fjj#k$5&2p&FmlQnsW0!Q<}s)S+Zl8=lE63D#)cVQW47zJCzdLJL1`@=hZXC95m|O@T;l@C)@+A`WCZf62U8rq2616m;6}{_NKieLS&V7z+;bXfW1veyr0wzC&@QaEjttU2UE^S}n?PI%UkFGWj7sUU5mkgLxJ9L+Q4H%gDKFRQzma0<>}Q6VgHGnO%ZZ$w0jAoyi+ntj4MZmP&JR9?DffFNWx6T6oTMzPrYBh<@<c}s)c2#5@WeRSh-4mEI=064S-EOBE8%Np7eSjJ^j6yqXhw3?Y3dfZl64>UOj8Zg6%D5KpPBl$0f|WZ*hMp~<^}gD_V~*FFGdXo!&bHwtsaKAONwyH0vS#-iRLH1gRmLTN!U0@%2^*yejB(S%a7c$HEocT|2Fl2)S}~{W9x_4fP&8;oM2z|p0ZX$&bUcyddTPEtcL{(tRs(P)UonNHT(@P#Zv_fDMp8<AVqEg!j(%^;ydbwD5cF7tNvM4Ptak>xRQuqXf+RzM0TZb$YX(`!*v>}RD7lwU7r?WT~XK_BmcV{itvm8jJlee+g7&}$U(<cI?8~&*GPwTvOB}ff?Xl$mMOO*c%b7hMUMz_4zWM9G^?gRiCWD5GWqBO%okDDywGJjH4^POf!VLhF%O*QAptNr`8N@_rRP2N@M?!OHEqINZ8zehY`6m6p1}Xd1!oS0`WF-66Yw>k5)%}K6EJKesJ~;FQey6yQ~Z&oAIp57cM!kSRFX1KlLfdQgSCg74P3Qkqt^G8;)Fiu{xf6A+DOXs|J>p>dk+KN3_QYQ0#wAdT=qA5C_$|dbDk7QnQ|C@2(0PA+3RbDkniEQf9m_WL8Db7FTJ0aYx)digp-s50B@QBx~o1mmNUicnZ5el1kf)x6{$4(BgWm2ndb4mV^{h0f>IV2Rxm^j?D%d=6cCl3Fb%wJ84w!b%Fv?96`7fkL_*UqPC>)6<r+$4)*rKtGXr=<EL%WaqK0>`0Dws-2Y%5-X3SS{)h%1qiTLQW-NafD{7Ed8h{63Jg6*%bRM|OPz!a9cq}k;mlSAL7JmWkb2}t>|iM*CMa$zWlu5C%j?I`K%D7-+>%Mb4)O*dxesz@T>oqz~t`5@AJP^7|Ns7G2XzBZlFB2>RU>`o-edXSZ(g}dp1kch)`KA_@M8@Y4yG*4-(emfA9IQ_w8B@<6L1ZT~W#XksupHiJ|0#uyaF$kZH^Jb_0*P;L2693tZbphO~ZvUGQ-<{E9<XkMDEq0|Y&qC?e!7=&_Q*Ek3g17Fq2ph%CZi)oJN^ydOfmBce^14=pilCar;MTQ-MXY0}xQm_zmJtIN|5jJ`eEFiZJGK_e85Gj0YLkgCcb)>arsOwH5`H{?Q;K)%L6Pb<asuo0tAhwxU67*@aZacGp2L+|7HlxMfj?xqgB?AjhZ0M1uI|a9rjc@GMO=ED0P(Sf5ueToLYQtD=M}dRavhaBW28rzbH~(=DeVA+X%ds^{G+VOpM3#lGeG2L*{i=M*+Q9=5wDzlkV8YY`j{r949Q_1y*)>t(}ag(8|<dnixaS#z?NlcFlDmmAG^K1iW!>C<ISUk6Q5QvOsfr|Qpa0-@Hr9GV5Qht=(#(HPMi$2af#%@KTf+VL1cDPLU{nJhKK|Xt!LKiBr*R`Vhj%G6yPW4fxOd~?`13<w_W6z#wHi}?){=pPcdan0-luN{po6IjAj?GBYfD%m_C_L4O&Q^!3wVt7@QHUqt9fr+W#%S;UJ=hgMN{YQ72vKRgdXD6RbBNZK2r|<`Q}Ieqz-|K*fqHWzKdh5Y`%2X+jda6egXfv(z{e?T>VDQ<Nn0({&55RWHZ+2p?K2H$*%Y>0mDDJ{dyA&an82Rif3rRfETy%%O>#*>lN<{8TaFL2;egW*#wW=g-STj2^n1X$faohs=%20!@&R2|$B$gft^f5Lx$veL*lsvma4KB!ACGCnbFR*+toH7`a#H6q6>dKRfw*g6~Fz(A!}I(BnM((Evlc?)&px6Ix06gWbyG4{wT$=5WJGEjehVGwB)+L;yauP^{rSBWU{Zxo)bzdKb+w5AtALNWzV+L1nL_Dkw$BH<H*!rb0TWj!;HCL4XrJG#}_YiD~tdOl|9qE+j4a?BIH_{$OMOO{V6yrr|VjhE%&C69~(6Qx$!TZv&y$Cd+wXJQ2G=A(+Gm$`^d4W;7**4$=QNT*kIpW&+g;<fUrUG9t3N{$2|nR(Q|=+oujqLln*kjClEI4pFHj^jl1CE<4?*U$c8Q@mddCOfFs)-9$S#QV#!OGJ?-7hQTBFE!s8c(<`LV_~G=Dr6Ev1OUX#!INUqXSxdUs^PySL@iKJqc#ZdV0pVy3sr+b^EWMxZJxutj`YXxKQYUQ{0uz+nM79%T_Sb&UnG@!1S-^GQ)r;eFh--RpM8)j+c*8Qg)_Bev=x@U@*go+e{=ZgEKcSCVR|QspnU!2iqVLRCkp-1QpvZ3}x-Jz9_JHS=t}T##YYfyuUhXbDX@s5@t0aY*)K!fhav{cJ>hk|t<sQjjS8hpf0F<caBRR}u^tHcn{KElR`KuAdaKNNIUC;gjzZTND)1J+JsxE3xECbHW!+m(;5Q~K!73_aE#iL5^9q>R{Z3GN3!DBkH_>wiwM*wx*7JFPa{fpfk+aXaZns@)wwU`5@v^%>?iO)08qy=Cilg==ZaWE@h3RS0Q4<30MzY?Xz@f#N{Ayaz>L$yiDgppHVO|8)4Q4`ukSdRUZ#(52D0>M@H&)pV8F-hf76mJG|f+>QR(?P<h+}XwhUK4^wjF{$xXvb%uVKZMsH7*lHkWb4uRJKaNk<2>Mw@HPydz7p8#?X*6lJ<8@nq`bFrL^3|Uw;^&E@o)RT1FT|ky<n3c@qMKU5?{XK{{VLYmt$TQgUnS0pLJUTMq>Aj-ondB{NGkMdYG&6ZxsRam0ob-K6>WWeZte0(#q(xxdA}M*~X}FNsN9SH$yRczFOP)^c#HIpK>ZBafEkSnaBi6^60C{|S7UlDI1O>xjf`!XOE-00M)A#JiIlAw|M@_mB|KQs#bcjGa5pB}O;ty(tZW#2&pPH-FVTbsk>-6gCk)8Wl$wDsXT(@_}jTG$w+cY$k5-)-g$njRO~u#d}&|8*4uH3d|P4K-Df6g8wrURDrx4gvF@Bd4ML$NUPiQrSb|fR9*_9>1;nee{QF3dw3iHb>8M^E5T*V#t=Xwf2#6%o@0qwX0Y!>(i<a5rSzTY$AVlEEDTwCWOd5dk*cM;CxE<ZHHJ_-^+Z6UUc#kN^cC&p7bV@hfOfPIWD|vcZHc|rx`6%^ZY0-#=K>mq@ZJe<{3pO3R}W+!rTS*vY5{Fvh}B;VRse{J*R_>ajGwy$(s*ShX}&Myzk!LhePIGG%aJ32Z)9K4%#jkTQ8_mq6t7oy5&^{g1t~A_mK%81)kASMV$y|iPL>i5mM|^CEhmMvh`ydsiKg!#C5QfdcI1KHq9ciVQ^{W2LxEY!xWRfI0_bs}8q1T#7Htc=vxSY<#w%0O#Qv~C|LIhz#}c*@-;lG=MY1BhblS8{ITi5a!=)i!CIvc2_Yy%aCKarn_rJIm$Hb@RjUp3r{>gtw{W(k5G4~oBJOR8Dgojh;v4;3#Lu8!de=A`3plgr+9Blx!ZKT#3;{mHpf;W{u8J;l$mNb+$86>~!#RJ7t5(33oD?|V`!;JdHJ_<4Z1G!t|3x-W!pvGoFFD$~UE8}HCWKV2aRyCsrpF@eX$kKO5fscD~7AJL(e?0QZFijR9V}1GcE0G&1JS+jJbv?4R-`GnXAh7kgrx1n19&vz~aJt30*?K-c<S-L=J%VpvyQyVZzMdcjp`^OWwdcq1A$D{uIDrWCW5_hwFXhFB2?CJ@JAs*#alxr5h#w_PL<=~|f+?o}kr}hkt*cdk577`Hmu<h}E<MZwVae6wq4J$dkg)vVN>k~<j55KBwLlbNfPi2k<pVAqV`uy}LDw3FHG(5Q48SCwV`RS=Q`k}KeODA6PbNgADrHxLk!Rk{^&Wt;H*7TSECdt4#PaRL-F&Mz1&(brp9H8(Fr0k{SU<^b*U)xO;kMC3$?(EN$vPCF+$D__h$g!ZiD_XeHmTv&SU}G5nixYmdM&JC+S5`rkMTmy`x)fdeRIs5Wyxu9n^E}59U?04Cq9ynB$QgoF*eWk3gbX$^smrCy%?!M8e^2;dRfUBxK}<|oWA;}eg2WT#^h~9^M0U;u}$)*^n+K~sneHMIau!TFqTTks2t5Nz~rZ7KxNjc$(5*Be%s7o&rN`?O^Wv$=ePQ4JyU=-K9>Wc#9JbK82yR(Ce2h*Jx@6E)nioKx+G*`nvTQ<edt3pX7kWOmd{grF-&dPBv>U&KAdo}b}ZVUSG2j2lDxFEObk^c3Xo{0)^XF2RK)@y>W|IaJ~nLx3x@0^?fg(`S+IaR3t@Q!HGx?^m9Kk6M(VzK;`^Ym(D=2Z{du|eRpc4Yr(kX3^n(TqT1A`k1#NCnHZ&+wW`UPM2>I=A@||YWa(?b3+8OR7`&Sbp;o{B81rd8eMmBw@UYcaHO1NDjl)<N9RF-pLnN`se%fc|wCb6jvapTM@`caiBN40?;LVag$#!HCzDD@$OjnY*snF?t5w?YR|N<=oJ(<m#nrhH`_#xDzl-9=A)xT*x=gNB5Ai0@YpOosSdm~!~o8~n8QjL*xSY>@n0hwd(1b|MZ`diQ{Q&w5EYB*oh$^(V~?A5aY+>juVd=$se@e=GcJqQY0rPvHyymu}Uf!`h#w1VUirPedvgLeQ<!N~F9oVC1vC4RLLCS3k`)Ee?ICTw_FpKceKiEo&(Sss0^mh(fFSsimp<6Hqe+;c=N=3tt~Uo-D2RQ~qemw8%OMAEP^(6*LuH3SyOI^o~jGH3Tq4;Ihy2>s77dg(27K&!ehnmDq;hXC7Qj*WIc&B;VYM@H!jJPF@&sB^M5V2nVw;sYHM_eK9X2^^zavWfRp>*_o6ffuD8;1IMNtpjUaUo(O4Xwd9MeK!a>}FUMV>HVX}%QnCXn;Pc{?`hxou5ps8MItb%;GXZt9WD+rr9m70CK;ZPCYb}`6fE}k)>_kpqDU1H)_)0}2JF(8=Sj@TZl50fA2SnI<Ife`a4*(q=GW8-NA)Z2rAfcAtv~VFroP)XcT_0c^`eO&})St%j6>y|5Ay+&XFi|HaxaAS0jCo&;ZSEr-i%qeuZEXiAg3+rl9>!BV0DTH<>m08S(W`2Eig?L<oZ~$zuDt4Nj7SDZsJDdE2OE$N9p*s-n$9WKPsv`iptH$UA$`wDq6ECGON|nsnmIJY9fEVbmD-?LV225s3b%zKgUwUhnDApQgAc4Olxf}P+PsR!-}?P<S9zl0PR>&8o$Z=<tB8`Uw5%-U#@g3?*n~ln`Nz3K|C!xy#Wsvv@+07(vfv-D)2B!qcuG{^VSY;Sr%!vDYUN=0lRjVf9KaR26JZ@9R3mo&!sb_%-im3nsHj~BvcNIEd_oXB=Q>k;`j;hCDW915Y<3$gvkFv#5QybV*@Oy|N%O$5+*qugPjOg2+O8)`kNk1qI$>@Nfl5|Uo;4$|Nz<p%|4u7uNV+dC9ihqodt@=73MDt_AHh*o&;tM*a-D-~&&~*s*<!;Ww!Wa#Ur<K6%8!T$*tDx)Y5Zon3byS<BPRreAV371D*%{ho&EIUJ5Z`rjv(_sDept>Ynr?@Mvzt#QMg*dz9P<WbcHf1KoJT{OGImk0_p1963RWD#9na2RnuIdJNlI|11Zx4LLc8`oI0@B2ZpZ0J3wo63Bfj4C8PCGy@JIvrZaqc6DFIc)JuM!72Bs9&%~RXP#nO0Qg};Oh<7Wncmse8;5$2pz+0pQ-;)<1xyc=AbunIn>IauRCAfAz(qtf(2qzg>#Q6EPLye*=S=^tjfas_KUz}oMi+2co!<&D;nw_s$qnLJ;vumIAE`7e6i)9+@G#Pb~(jNb*r7dSLI(sp&yd{Y?Wsa<G^9U-BjOgD5Gq%~m)wK$Tg_oFd5|pX5?Wkx_!(LpisP5R+%32^&F6hq(^6UpSw`)x5Y++GHG*!@3?$&4feYyuTiMpxJz;L@MiyoIZXS~MoXg;#8kosQ{m{|alNYQCtx~ZIHS+f}^0Eo2)#8_;>05Wij-(!Tn{=#aFvF0Z}1env*oghNeqCwS^u}45ZH;(`v_b0R=WM)8ulRLW2mPG(a-7#eZQx$yuEA;N#TY;7cd9TiD1_g6{FX;ib*YA{YwdaK-eDuQtWo-hwzgSVe)9XiJ7;_Z;XF3tXrY|#j5(%Cp+tfl|z?ft}8Iuw3GRbAg6`FXzBpz9S=Q|k%z7s?MvQRMUdtx|DI>bb-5K5S<f-$FJP*p(Xt|=5$NAU?ooSfFXf4A)1Y+59l0HC0JKIK?cnwz_?RemYjuOH-=c+hsaOH*`2u7<PPJ%F({kYC3sCNf6ppRy4}E>&w831iVvuMzO5_LKCTSIB19)6sjDmc0N}lgbwA`~6GF*#bq}rVM6;%wIk?N~eWMWJXo^|KSgzqo+l^!2d9M{zkf9ZU~X`_~I+>b?}9o$&YoMx7Og?&PM*WFlw~FX3{r=|DjY1j@?E0(OC6VBvMzJg%PexU^q2MSU@qcdzFPm@qecHPgqYDMSv!%Ys70H8-YYO#UX~nKHJm+VmslXSTJ9s2#mUbd57xzoAE$25{7e~FuEo-8d1Tb2=Yqes=3J4nY5glN%Cg0dzxV~@#I~?Khvl=3Wc&7FJnnv7`ykzRulI3;$^0unGQ?|t6!-JU`hy=#34t(CBNi4$?yww#t)66fZ<QfEoCi5qpopk@)(6=iPr|_2o^o&ub`#7(b42yuE=^OfU({15s$kzoBC7I0>zvWDZ!+XpTguhNiLR?>mmiNuu*8_bTk>0mKKwo_6cVl!W(@eG7KHnRqGCMsNIb9rbN2A#K6m*lHMde10E;UfR7(x)@~cjLpeIvhy)ep%?vgRCL=-f&{&TNPldxXy=dm#GTVEZ7)i^ESXD0zSn?P@N*uLOh9n>zPM|s@*#>@;M>@3dWie6T2ZWj{L!JPFg*ICojI3SF*j@aPACk0yZa4zaUEXNO+5m^LSqR>Y(;$*W%4&&pTWuuEQ3w@Akge;`kv=5snh3_0B$9gva_fQM&}<SCV_FIz`X#l*A<7{*ia~%={$X}7NOOy_{pIAskR+d5iB~3p(jk$q3Q;UUi2@%?@Prd^VrV6jYz24-c_BFy;Q$zt-e!doRDI1rsvN;bF>H>PDG2+0$|lBCLt}px$`dF*5>7Xw{Om?kj59S7>gm7j0g!Q9t&8_O1+n(n1W3EK3K(?ndjx1L7#pyZ$^&Q6RSU2hUL`KIvF0|BpOoA&k=br*fCUJmPLqe}az4y$0dr$^ggh&<Fj)|=Y5vuaDx~ywtv?vW&uy*kkI&Vh((BlW3G4-1{Pi<wz68LmVJ@(X>m50My#^@HjAW7Y0al3m+kQ&aU2Y*CGblZDBm0qC5&=KcHg^Ry2->z*k&z7c)KnlaaZFL5fO)4Vr0Ak;483UVVtFuMiglLZh$Nq1BiNzqfs!n*pbCEFYMxgDHm^LE`IQT7Xq+%E_j+eH5GHSfaNwUNy8X<yv9KT&qrBnnwsB`9TMer<4kqdzyi(`WoF<%xNy}dFT5{`yse7LtpJX&9B;ZlHLKqA^IcN&ErU!w<+d(W#CH8|I9Ttld#hwuo<oIrzf4$nnEWtMdC^=U_9~n~rWJyTA2I-#>NKJ{?QRUNcPR`gQ^Dm$jre;8CX0<yQmTOLC6_-0OiX}WI(`>t2GiHqdZ3M2lQhWR!(*wJLvteb*4>c>EE_$H9{FftJAcmhDA+z-=yQboQo{P{<vi>(dycgpNz*^;kheeDfksgDr1_Fguv!IJZsdZbv7Fz%2&;tOP<`&-UdxrRnXTUM}6c0e#<^Lugd4}&=Ymi*h;Lr1%Ua?<}1FKlB_H09d)(Cp|?{*}TkT2;7WYfR7H(Er8tTh_@bh-|DC(tIVgNXBP8I1{4@~0|}Kfx?#N>5QRmWf=Gk{(?o_8)imiO<~y*mqCk`OM+2$OPS#V$4`61(3k@a8ZyD`&(MqPr$)X&VSdr0Qf?n>^38pSLLZJL|$#Cb7=zQ>>QHtl?_A%Q%wAO<YR4bO{bTqIJA}z=sWxC1%vxNEDA6>ER@rARU`ATVrcuhX~G~#TGJupbd@~N1P^{bNv`g)oZFLk&sFu2ai76a!L2GpAb7A`F%+B~$_f38<)<@4<WL*k*|w8WYMs(Q2^>CAIG;@_{B%s;w=|r~C}=J!2q}^h(SJGJsfl{dS{PXK&-a%MwoDq_<Yly7z?@_%j2LU?DWm&<XDmrmCKaqT;Yoik3t5a0lC6CF!H_ol-$Xb}kq`)2p8UGxM~D!t=;8?SeN(Nj<Z1?m%$<KG-Bzf`(;UxMF+FhgNM_rz4}p`_$<N}X=mZ%;m_Q2x<AhT~sFW&}&*x-dqZR_cp_AklGYY?7r~(xp*dalu9ncBKTPqR?gK}aKS7f8Mn$Ia>RbryM&%7i&muA^Vk{PykSzY0<+bzbsA}YbfhaBRT<cdIXotCs}&>K~Rw|JKHD?yB8x;*7$q4z10q<DU;MTH#>KKPA*m?L=AT5Ngv4bDWdgN1?j+ZK%sq#AdFh=%eT(K|I9_pG#~ea$V29Ye%~9W)H2r~*m@QuSG<w5+5ydyzmYh=PE}0!U{&1{nu&8E<CC^`Uw;AF!DK*I$%P83t3Ga5EyO1+t!o;wZ(D+%E(RMKI+}-Egyl+o&oarPgQ1!N<SJ-|>;UrUxQ4(?)6Y4{1U%5I{8ufUzP>$7`+fyKd4?%mV^t2kV&QNXd(ckhUa=y8Qy&Rf1T*?0^Ed3d!jqB^BCws3Ex13R9!v^m3P`%6?3PyCQg9j+b1_Rv7&rv3`d=06_Lmi(Cj#06|Y7Y980PbNGz+HJU}n+x>%c0%O-1X4X)R$NAA~uqUXpPllpkY$c?uWDAURM7^Is3;f|^Tr-qVt<tu`hSm>Lp=&WPw8xlT9LvZmc;OB+D?~uv?3?;|?iwoQ5C(5f4|{07k0f)53?~*MYY{ti|I|}Q<u}WmtL`0;AXFPVRDlkE8N##1egM+syhS^nCGqaicFNselt~dqJI8ZJZuCD#`|=CGiOh(m+@8B%LrX+%y{Nv1%yo?*(xaX(c0B?wCA*C;6B-aZ4cMsgCb*|lokPP986z2U0JB1|8|O)6skF~3o+yYAaaY9i%*~#EMc^@N?THf?qM8Q9>DP$jP;6726))h$5&2<eZsLbHCr46<QyLA?IwnIU96Yb_2_0cn#q`>;;?$uq{G~3JD0(kQ=&OXKbW4v8$?<PpHT1-7;sjivPSGOaJb+f<X!ykoByx{}Qa>qry(1n0!If*tXT9tg*oE49+#BAemudb5z(%pkv7NVx*XmA1CH?EoZ+L}P$MT{kctDr(5yXga1poV$BM89(1nX9?z@R+Z)-Ai3W%tY`0goJZLeSQd;u7OgJTTyPl{8;~1CV9C9eR0;0{RtMn#CsjbGyUWEJrvEc4!uopn9kW_#y1aL}icK&;k)ze@J<-KX^<eG*p5V?30Am)Z8Ok9pk=4U^x7t>8Y)UTrd2uQ=(n4+70R@zs9odH{EwB1hk6319Qnr$Oa^OoYW<(qUrGwBNN==zT&45W%tD^^ss6%0{{1;JxyRX)B@qCNo#y?RP?+uwHFdW*jZ$hnU*r<)pUXQYCTw-?12X2oN<1Svn?&{VMw+s9B52ebX_6gJb=#NUYP-k`^NJUoT6{bNyaqiSau+^@$#-AHscCm$&s*Q!^v163q_d41*v(_ES_wMpxL2yK}o{>)F8OAVDaXhQprY~^Qhj8S3llImkOTjjWku8f@G@ENcR&Ogd$FjbUlk-v*#=gbXn9X%J^qgvQFjDmEm-3|0F(fI@Gh2qBto}=8F{sj9RC0b~3$!&hfX&>W((K{IE&Li4dRz^r>R2M06@$0(zDN35tcvM5pLIDZ!6@R7Ik*PipRfVkwAL;zhL7gZUX+<R<?nqE#p+=i0QpsXw}S#Ef^iVZ^N_O{=m^@1$d!TcePzf|u7<sSKr<FRI(90mWo|$}Yada9o7F%fmLSlxQ9A9Q*fwa%&&|B)-6(<`9LQ${+Xf3zP}DtwVG9$VZ`g4~_tm+!A0V+gi^u-oP;%zSh;4k=<i~p@mrRv_AJ1<o^W6>CE2H91J(NVoiEz`jpK)XAWSM1DJCiX$;cK_7C_W1oY^2NVq0up1?cRif^bsE)AjD@fUo-bYBI}%q=Z#P6n^_MS=UtubX?W@8Yr!tpAtT4qL<W|B28`ru*nm4MbO&GW#FozxK<9(yQ58Rf<(7<TA&H6s2S;jO=?ukNL!l4z+>xLHS&BW5XYDYUq(1{g*73t24#Y_~8e}9MUmq2xS8(SK~KAeA@VD7%ps7xN`=3u*k-UYn>J7tsZ5TBxGr`olGsZ-~Q|~Fv(7;^S&4SX`l?!Bbj87?$SyhY-S?d^JY(7c*p$M6ABeC%F7t6JW?Qg&=A{A55?PLS2R?AD|c=PL^NT5lRQs4zf^S{1)#1kc|Jy|J6mBJldpu}yh7ni2DYb!gb3IjGGbLNQTHZ1bwe=nbSQP>GCwVJ2Rkb={uh=UID+pY(hZ1~eOB{VRPeue|7oTzD5UG4;h+9^7bOeh9rshVi*sJInGNOm%OR1BB~hxt78PQPm;)0*5>Qr4nE*h#yZxwG=SyhW1d-rM`fwVwLVzHt*Evvu6@Hj}`#&^dfx>ozaD;FNTYDWi{-_td;9h^4yC;guQ$B=vuO|j>n+N4!h<6uY^q)-s3VI8>!bUx>ljyFB+qTSRzf66IeMgP$4^5Y;X&%uPR{{VG@sy7}C~Paisi)FXXR4JfoCE^k4WX-zNp7AVVIR&x8oxrCqqH1b)tWY~$lArUmmJ2ejzXj6U^CJOMF!ohc&`HBP8TtA;6lZ;2<3bOo>7=Lg$ZIifceYenMRa@?+OklOd$tPFerRw8V8gmFV7f7?Bt_BWkm$UyNJ5tt%-eMZcqTwJp*!vXscN%qU3lmu@~OK*8G^VCa&)@e7*>h$qAzyo!#RA0q{5QddSzXXre%>)3O^f`b22KX3PUfHX;Y_tiM`bZ@1as-N^y-_{QOBj2(Sgi8owY3IF;KjC=>~AA=J#k)Cje`EIL9?6ZCt_qS4!Do*`$P2HctkOF`HEf2*Pn&*%*+P<=cHV~&&iQt*^Xan)#dTj=`K%OPY7Lq#VJjJCEp0Llwp!3Lu+xf7mb<enEnSqd>_fS?fh|<Cp@w`abVG?;1%DwwSNStVXex%;tGhRQSZ-%K+2f?n;bd5k}U{&C>zj{v1b_^pH;yHbNYOm^%G?Ot#JfBh@pwJ(r){>t26zP9+*-v)W6}xe~|CDy+x3J`<e07^0Bype2kUl{$9^O6g?1OvG^r_=Zdtts#`_FZ&r;KI|tjX(GWV^ti>|8G{puf05@_J?pZUyZ_VCJnV_?6dxlF9m!Yp!_=?(1X)FzSR~@#LH5>&1iHZE9MdgP!bCo0}X+7oJ>*#R2lhQ2jkQe<#qkr-td#A|G{e&C1w|qi7*D-<s71C8=W69z`40U2%@~E&idK6rkXGrxFm4!|-J_5J<W?)O4ZN2=2_75y<b5O2q)=0b3P(BN5#3aDdC<MeA;DWrs9uk`z|N&_NE)-)*J-WJ0%a#Fqir>q9t}MEUAr$g}ccxT-LyWw#93?o!@iiwop;x*B>E&wbeclQB`v|Nce+&}24K-?X&jM<QG+d*`$RT%4gG?x)uy<0GDY%lJ&blNUlMX=%f9q_HwGrdS^zfkNH#;Z7|qKgr8VrZvdIqrw0_H#Jdo9E1KtZ~VbwZOd$GI8I;LBw~EwyOu*-W`b9OsWcE<MBiH@lz13o+n!8MMrI@7l~LhgfKxdnFtC5MZM|G1SMA_Y)diXEmCooYJR3zuRqE;;E;Ew3fuD#wL$<?<(eq}*lwt0Tq%xEQ3@!z|)qnL}8O0u|`KXKqJYF0i)K-!JXvVJhk7F8J9C9@|iXhIerQ~Y4Ug(TTA8vwYpnrcW9|8!1LJ(nrkv%NP2!I}gBVE%mr2-)NIhLaso4;-FdXOst_GR#sdP(4|3b|!1-sxH8qn*qLD$hh7z5cykT>J>yo5h-QQr?wRNKm~d8yWETF<^5&X=0NFioRH87}!P%veMUSHyJeAILnMtnl`f3)(wI|Pi|)jrPVg>_nP=#PrV^T^B6s4d5JFs{AC0XquZBWAhiRqe|<P1cB-E5#OYk9-*Q~M(1s-lFK^M3!ARomxPC!AT^VAb-ROQAoz(#D_B1Qc(xeZ+d5Wwxw`*x9qh==Yq6Em8G+x^|PvGm6bSy+fj_asmxOU8Ea_^pJly(DY3lW=5p3y#k^#5zglxSKy`N^n9x!AQDJU>ez<l)dHa);Y8Z={k1(<!Ef&Kx4DeOqn~*jU<DP8CMh{(F$mRy?63-0>@2RO=y(ASvV}WEbDPc;%5)W$%<q5=qM6?RCH|Ou&B)oaw@$=@R>j`&}aRbdL0xcJ)owDH1p7^&>2pXY=E{)7Is3tdDBlTow{}G&A|W45Wajtz36DbFaFKqQEn(XG|aQ#wY$P(&lmYGFkG|dUYglBLZhq1u)jB`O+vbyV|4&yMmY8iapT~;rd?NoBtJ)KJ*qA)G4)|8D~S2WhZa06!WyR<KK{jHzu8Gm|Q6O$ljenCm_qsbP{qf8l)Jvj^@ForSf^ITHKV&@y*=@#n5JBQBLRic<_1?*~bl1U>7<;0Sk%;cbTuT-uAg7*LViR&_d|5X=#PX05Ym2aBqNIdXRvKC@NC$&@|2AcY{EZmwLUB6G>PbS?B2?ZTRP+WnPpmH7x7|xUS&bK$gmYzA0AxEayl1ra!mx3t=Y=AZj#{2avIB8#5(TG^KM(;gaFi0hWj(D%Jg<G$Rbi#b!cvn2ptgg7uEOe-R{V?Aso*76Q8cUfsNv-=I`a(tNrYcTaJ}rvl5hL9IzM3)S^zxD+R<W8lWZJyd6ch{{5RG?)fdq<zCyA@@WH-E!2Fvw&N-pKs6j7T1|t=xa!=(y#$-O{mv*UTPhNziN7bUUSSw*y#-SC4fr$EE>ZM#bVPqeOJK~XPZTQh$g?aJdtrs28A-9V*vGrpfL*c?zJkU(1MF4EFl$jHssFQRHnxvSBd+2Q;Q|p2+pEX{>h``a-&<<Mu)*Ty06WeI)Oa@<M~FVBudSvpa9V+BBeqbw%W&0+t?mb#@o68VQ~TEQSydz5tG;#QVH|d2b;O&(nJy72ZkyfB&}74I^Ql(Ge$_dCcYu*{lChFK!1KB0$mM)a7YJfC7Ms;twjdhG!|rD1S)Bp!sTF~B9HO}k-`rHi{*|P*X6q0l>olslC85ldLb(@8I!S<V{#FXKQ;h>v-94atDwTe=X15**&;d%@<I-9h$5$dOqeO$Teg83xwXnJ(dE(lRM^KxM6%HhIm2}7tX4@K_RugbqCbxlW%lxKO7CY0z5T3e$dd4k2veC4SX}`YQGHLA5ot{>n5gQ=hRJkc0~G`r2EbI+C#ua=*cofe+7v4N6do%{t7zFK=EvGlMFBxYMqPzQWY5#Ui$*!R_$fiPUZ#&YERCHWyKD)7tm%s<<NRP_8&?5D6KnutY+|L51#7mu4zYu5Q{9X1V;l3aK_&pE$R-Z9PZ^dK+Cbm7mW?#5#Ok_FLEO=Yol2|cE|JqAeHWD)U+xg^g#SSp8`u9MS>oe#wJ{4yR&$S(8Sxaf4AX!v2R4+KDSF!lA_}s<Lj@Ty8C=fwR$bw%YR1gIYu)q&`R##fY(bX7qJPcWG?S{MNL8r;E2Bj(C7X5L3lv|oZafJFsess;)@@%?!0-W`-WF0|Ov2|jIr*{mE+H`?C#`M8$YVJXEVGLK3Y?8I7#?22;#R(#emPT9R|s6TjvGQ&MSeWvh*JA(#BH)?Wz%%!-urFS?mR1RZPHbHv6?vjr;+c_QCZ}WYsAga`!WMaWdelY04h%?4mnV5(*ZCuGfk73HkynD?gE=nop%ro%Gl$;64amO_5*d`Cwu>o_#i2zOev+5MDE-qpJKUc7!?NC0LK8v0F#`!uwW#hNLrzLw7#ILQ^(uejg|RlbN<bj^5f;U7<^A!Y~NxCWSx@F9}vtpl=*%zSxL|f8|+CMYfvWayOCOpoZ5bBnHU8NRYoO0G$(Ri9!r>x^Kg15v%zJtBl-36xkmC)*!eCaMxbP|a&a;qTSx=jibLTJxi1K19QMfvr1`<Q`hHO|-_`?(##ARG<_B=j^S?_0nX?oW8Yd58F62}iKd?%qjGxGbl5xTlKU6o_7JsaxnZYU$(y8dWKoLo`5Yvy%1&u0+mCVZpf+z_&8jIN%Yo71N?(LI6G_Dkf!W==G8!zVt8A=rE^II%U*JUry=I8l+<TQ>0Z57ltlkEVhaU72ocKJl{E@k&vTehiB^)S|SnAQ-|QG4&(6s>b7xqk(7)*6&1_V*$$Rlt=Zsh@`sNVN$*O7c);w)a?{mrpcKTh5*Ot_PzCN)&vJYVF#;!Ayl=0)|R8Z(6t#$-@ctR@au*^+OdtJDB*ZwR^i|c5s5d?tg#1yT#tWcK7;%{TSM3W`*4B9lLL>+N{3<ZlO);CT=((8Z{>`vdTg?8TQ(LhysB7>+`+)oLoni=5^d93-y}ZtD8fYy07c3L);GEY?ouM8@pxZ{9=RO2Q54v&CUAh=CP}>ZqM=af{>ZN;pXylcKzlPHBH=Faw=1xR|ci`k8=Jm;z)|#H|W+gCrj`Bwx<+Xww>a}yA#YIK$K`Kq7od4EF=@$+FBc02z9+*TOAYlwD$FG)46DJ(k_X1OrHDtst2XJqr-Xrq14NcIb5(=S>L<WySwY%HW!$c8ZcTZPnzP}d+ho7FLPHJn82vmSg0~+I5tccjYJ?4p#&$V)?vRGBbp$W3>Z@7OwQKiSsa`V4qi*e%Uf-uhKB}0fdv*97F0Av6-(nH61kl$6_$SnAEO!<*^=zXSgUBP7$H`Y`)TV<lCjqyMjQf893h~Z5TH51Y#(c_?6GAa;+=#)NK(1*t3r{3BP(s*R4^ciMQ6h%S&W;Ev$cUG1`}CJL1ao{0`(i|r-{K}(k&iYOl~)~NVaN0BsCuz-!9Jd$-^7Y^Oho63osy4i4-bd60P!O270>`UW!bKs;qQ3S-vBR24gS)Fi=P;lZZtkVU~q)9Q*;7dalD@E?1xGVna}7=pv>XtAw!%VKYw-bk1UT;}Pji1JT&wT2=Qd>MXQ>xjuPmK_c2mq^|)_QdoLJb_?3H8Mr$b!~;QZ*%>y1p77z3cUkXblO%5;<^lAyDVxltHn<$4oa}WTq+rDPmTL?Mu7mhp)nSGACxIduQ=<H<hv$S9T<%u@3oEN|<kpnL$9HQ!zm@)~K)(*v_Hz<!pBQ*|FTjSVM`E+|D*!vz!`ILnlFm;Q?juKucv@k!0JhFMxn$Ddp(vE<_2R*2x@Fc+aKH*zbH2L!k;`LuC)#05t*;3&AO=8$RF*Ctv~=CcEFz~jqUASU=mH6&{$}sU7m`Ft{TEaVQKPZUWTHdDOm!^eFu!Cq0x?h=BGmM+hGmFjeq|Vz`71a{T7}##hv_~DoP!vrHjrUR0xekD4ZNLk!5HW{?#OaZKhWy>6ASj>pwKYHgHDX^klK!9nAvCwR(kPMr!^3PyQu7X;l~zzO>5A}1+BQkMnVqEshd>!mv-dSGpW`keL;T*AUb~g8c3|J!%e}HaQ-9pmX4^uuh=J!gO*Hm>-uuFi$wx$lU&iF7lmtKj$5;m*VT`p(Z;PYze@rKD(x%stG_`Z=|;?1e(u%BlOB;OXJ3g$Wf~x^3COTrch3YjxMm?T%XE%Q0GxLc$a-m|MAiLAduUn@xWO>ltPuCx_Rh(lj7J3O^9U=(I8CwTP`6RT@HEj_wAxUBFl?(XI8b?{4f%(Xitc}i3uOch;j@^Q9uBSz*<-5wgmEMRGDM8j%vpe_R`5$QS{Q9bidpC3xJnoDE>7fkL~D2T)oXjNz=E1kW>6=2+bA_&JAPR1PDUPrN5i?2LfEv%?AC&6(&(wRpt;r!qMysY$sh6M2-DE`SJTQJXrhK1^Sz%rPzX%~s{O?Y{PTE<UR#LH@BI-J?0$g&<OGV0$YYTV9V7_Fk~f|Vo$W=)?Y<9@Pv!j&z~a!PpC&R8s5L*-Z@__3?}|AN)2?b4$20bmvId2k2bZNFW5P!8A}^8#PD?>5dF_!Iz!U*R3&A<3u`+AaUR<}uFqrV+-LY##i5q@Gv@oF)-$kEST@rnfv3Li`tnHH%Cb`2i7DP_Xd^4h}3dDA&yDO@5O$d#(MPr<z6i)_0@bQ%S15#Y+b#;SmD{z@V%%p!a641|qH~0M5kzfJB?vq!Q&3X6`Czy8t{QxpBCsk-y`|3TrCuJYzh5_|S*YH2iVD@fFz;U7&?4|G^3|~&ilG?Y4MuI#Mq<j@l39E+6RR%1*tgcjK4KQwgeIp>}gez!;fdVPy&%pB;c{dr=LxLHVK|QW?uteXvy!czmQb8eDqsBRGz{{Cs#ur4PEuHfb7;Er8E>a7*x;N(6V_2&_G)<9@9apJJg;iVL7ilpe?Z^<&7q#+s#9d3wvVCy&lR+eJ<tba2m1XrIR5-}P6PgO&Z;BA8*e^RncQFQd2^xn;o<z$5bj)8rA9pJ_NbhDHRFlNkxTK)<9*oXXh)bz-k==^6rl#aD%2ja|gp8j9%Y=m1sReIbJbk7z_I&#due>)<1Y_p_SB67s7Cf!fc#EfSsTU)@E!(wq@+k#y$4RKDFZ~L34qb(2@-_iR{vM9twtpT1d8Dmo(PEo2S0@f*2h(I&XC-|_A_v-;maxP{up$3o^bDX=?dD%z>ZJ6awFvsl#PFvsf<IeYw_6gC7+NjapFx`Zsc_>k;Rwtnf{xTRdob&jc$$k>E^ltN=35DOw@9u|auRHxttG_=309q}r$3X}WX%}Dv$CaOHFZq){`Yi#0ULqFRc6WL@T^s2cj?(0LFh|Qfj+d_6~f0hoPIcf{R!j?ENn2(LGJPwxp#?cE=c?-8fZ`t?Vd(4x^pII!9j)?C;bfBF^b&~Q&1kWS9XF%CLtn$;#Up3qQfqU28;n2kXZ2F>Tpvz5KDbKGnO<VRZ|F8k5Py}M<B@EuD%PzNy0ao;FqP$GcVw<i5Z(f38$|n<9G(_k}EIzC_CkuwUJ~VA|~1)z;eMU;(vxC*>eQfv!@DQR}#3z5M*8``sO<=ng7}vxzPe}IH@{u%b%2=7rB6Xx!!HSKn4@U1BD-~ed4ovw=z#+CgxG!d^r%n5PP<j-QIJnXHRgR|HY(>DDLFnA1ReE94HKBCn7Vp@kczY%ma(9ETxByc{77U7Z2zC2+P-DrQ=xkUCF!YapAkkFV9jyUA)kabMJ;-i62CDw<J!pHqAN~GR|ZclXTQ@9wt>Y;uz36zvAl*+d%i-91MY0cT$tg($&(w5HzD>S{v@6jW!TpMtg@LMsz)f%&t$)e5FbFA4YnwCIUfwShNU)ow}~LGUC=K!D)evtTRb&tajM0u~C9MW?+8`#*_y`hL7z>$7!Sk7%iRZsR0B3YB}AfP&9u$llxZz&CY4QFn6(2r(c<cFKA_yXbT{@9?ApBtsE3r6r0LFLp%s9Po{!)g%08HzRf=e0qb{9?!X+nD|{oHD3r7L^xx6vh)o)7I?Dy~SQbFnW*>L*OkF^b+cv+KXFAYKFo{6L82LGL%)*V=VrHsYQTd(Lki@CT`6bzj%vJiCl37#n<hE~(RYZjC(4LkVJvRIAtTq8Hf!*ftb078zTfaADXpYb~48Z(ufZ&-UPPMZDi%}uv&!jzXj~i2vmjZ_5Va^r3*lMGnw3xl)V5w5qPG!~5Dv-DpOqG9bZ@Q1q$7o?yxH~MgVnNmsW*bl?{-O%Eoj99)grefPa#6`;<@97H6Z`lb7vj3t>m7jm5eMIpG&iG&%BAWs*zO=Vx?$nSo*OuG6KO`W?_vtzfsZ;FATio$dq2WwO`^5_ym;ejozO+M?6!iC5-NOiY#_4ExP|&!?jT#MkeF(DYQF%xo9j#<fSF4a^!5vr3<_#nGw}9(nFpv%<(d`+h5o19=s&b2cye92ab}S`i<l-j)V1M>6(w1yG-BD`V2t1)hp)uM#$Lmm2w|1vSie1QNuov^TN6F^FjbEt=}JaK;9j-1?SJmu78H2<<7CXiqk;FqM==|zOZYtfrbkN6@hW{NHPlYUCMllFkZnX6i}iseHHz)}JdiL|7KWu>FcD|l`SjE$f*lnISI4#(PL;cuY;f&jrzu&oQyBrKNymQod4?hA&ZH8LU@OI;R7ptz$Vq%lI0U9G)jbaou0shBbZiNs-O^A{O#S>xW#Ilk>z`bl^e8H7+?RA=5m!y0A0}Kru)CT1d2MF{_whLD`ICWY{x&7aY}8_(AHn6{Ul`Nt2$Fek4qion9GrEd?_;zTsq;_Xd?q(w7;NppS1EPIq!kH7;i!Zpv8BO&{imBGcO=>lbR5L&pb4wsNqKy6%YBmbl_B3bH?bJw=;GU#E6%wkDKhg$h=r94KSC5zHF_;4-;q3gE*t~5M>W9TCWf3>YcyRY1SJ=4cmk%{3Kr4z2OcvJa*SQ%AdXAfE7#KjZzq5baV{j11T18Uqc>w}22o5iWkI`%mdX^Jbf4hag#abgX(s%InUsE9BK>*-2XLfq!{l4S!?_^e&%OKr_n_d+g_U6jTvcjwotskjAgF<sASh`=bReu#pk>)DCMO|gWc0u~n+J2RTB1BlZQTLVVLW*2t=$1tsd25dy3mu67rPdWZcB@FQkH!q3=#H_KLLvE1e57IS-TT17;rfe)}C8RHf!tY&g7Gf)gYpodeg+0LLxdRw)l`(BtT)LyT#)Prm@pW-p!GOd}=}xzP;w>PwQ-SVld4OoWtBZ1K!6?dm%NV{Q^jEd-wF>ZXm(!05Z(8-jr&6KM#nviz6~AQWOxj5D$6_S@IY}wjYwv)>h;H4BfW61Q<z$qT-(vH!>J}p4FhmfMul<l45dxg&Zgtg6V)YYj_1mAgU|175Cb;Fr{Fb=@WS?3K>CAqT_8S7m21DUwzEJ!CLmmUFdGCcMkhNjW}@i)-H4v9+^Wd#DihrTazI&c+|=ld;ib~FK%JHiL~(C!4a0i9PP}YC99ggnwvvCT7L^6FZp%t&oz6KDRB@K;#p>fmgbx$VdWX41sT(86ai5)Vprtq*K`{##^Ai%`-8@w(a^4S#K6%;eW|s$R>HCbCj`v;&S{itI`7{rVMF->b{}}(c?U|a&rCL;LNH1vuFXog{DtYB`M=X+I4a*MI*naR#QVp_6u#s$Z4vdM4w4LF-`^l`Lr}cJFgpq_52P^3MgAr_1HhLXSjbY+FEuD34~qiJf#1ZYNfhh3WmDBE!h-zT(APqZUo2jm2lOYK|F86Gp+$3$nl+cZOPdW6f9&acZcYx6V@TUfw%Nfvf}9g>>ttow*%S}4v5Ie80UZm@2{>kHXiX5;>+w1++uD=u;N%)!sTTFVNF-7z;=L~&6IbdPeNp+Ce6e=m!qUhIp%ysRvfwZZ3hWiL^Qy1w9EZX&p>uZ|vI6SzMi$4@{o?EtMLHCZB~0&>SsssMQz;5iZgNK?Hp>Z6rZ+|N5VUv4kn>JRj1*}H)X9|7*i<}lY7q6|8bpZNPT9R*eecK(t%5_6EEK7YmUC-6!a%W|{aOGWH<__1|6f<ofrBJky-Yw212P)7eU{2VVz1abUz{qwMD0PFBA<Pqevhi<j26!x8M!iEOdbZVG>PZ)Y+DXHMr)E~oyv}o0kIByxlKz53#8uM>8|4iIEcsVCeAwlD*~xLVKQ&TRs;_6J)-wl-08TVVhCZtlmE)7SpZv)_#=@1TO#LMX3C@7b#ej#6lF&YbK!5`71adj7z-Z_sh@*nJW3D**<of^tJE-StM*!Bqk`jE@nU_Q?^DqF6UgG{Sk|e#rPGNlrB+}CoQVq`!@8a_OYFC`xw5dTOo#M@lATO3ycFOUet=l^IvsK6S1(ME<Va(j0s#i3we$YHL8_=865!7yDQ5u@Y!?Q0WK#VqcJs*+2Erp`S8rj0)UKmT)oYSWZDyg@Dnpwu7Czkl)+-F}T##B;zJt_ucVddR=1^6}S7?3lcD3U6XfqyP|Gu>k0Io3#f;P;T79f-u{usFd8Q7;mu^0uEa2*~SB-EDz06<hd=8qA;rlShR`FNNg6_g*f38=Joj}j30XJDbMF$Rf5<bT=CINdI{T9NGSP@u|$wqRvNd+gjUVt3fjwa~`uCA~Vq{-5OEDHYtM<UjKBMltO-1|_jdD(YQP0s#mLy#MN;CX(bcH^7-EgaI4E0kb4p)i-S`YDZ7EqMVNC*)oD{N-l}6y`A)8@N062bqmsf;8{f1(>~$}kjWG7En)7kk#JBT=A67!rhQoiqBcj~RkQ|0ag9<&tO4fbYptxhR;1^Oi6_-`q;oTV9pu8QOxeSMz2{A`<<;XFKuVuu>`nz%+1xtw3b2^BT)pDqM44$YchSYm!R_jP5$~K9(AyrOllAI(e|@1L4zeAy`Kpp2lm9RA)7<iWY~izd6YfZ3ngSe}<|9{HY;0Xdj07kaE@|dV6NDnfN|{GkXXDS%f6eG*UsM5T54P7p={o3=pl}5aqmdDj8%H9z3L&q_6W4lyh6sK>qD*nE86a0D)kSY=0PGNMh#u)*D%qhMzK9_3Q@TvvU=Tt-H5szt!#D<bKsf<SqhZ5yMTT4`CS@mtA86?oXbN{M;ODcB@^d|T*&(l);c+l|9Pgc*v2zhpFrA_2VY^HlblcA<9-3U@D^2i=i5f%)$C7Xt_^01eymRLD$RDPO+{;xAGpU2YI%QR&^h@GY;u#5UQZ&4suT;UWQ8A{j!kyc!sTQdiOCEl5FO@jzq&N+eyz9PWO5mXL?#7D)+mP+q=j$O1TLEpI>|yjj24n?ZM_aJ#yuqvo<}<OEspu;UidLFSp~EP8jGYYC^2;J;ZLsiZ#oYsQoS>~+!0l%y+oEkI0&BWTGzD6=W>(O)9cnW)6jRF@DZ3@>7Hlbv%eXZ;m?L!BulgMUfu?Oo)(X2d4+t5mYXYPX*i)XJ?|Ibo3zwPHQ#{51im$on)Jy|>p{F*{FCykWeFY?)SxYAx*#D3bBo9B_VD^u@7&;xdP@J)6FNK@oXyHDGB5{W=#8R~I>vGj@=>oKp!$R`aDW6;z`BdM^-wAZx_@EMZ#BQPuSUNk_sJ49Tklr@CgU^y*GOt8Gi&}k!Jpa`_we@-ort4QV&A$vFz{;q0kita|l*|yY#Nt%W%!1NwG~L)Juvo8X29le%1^fcOhuu4`mC(At=X?UviUd?rF42%S%Z)Ei=OXioD4zLIjfE{b1BOKPELvTnE1@9(cawEAE(eqIJk*|eC@U3t{e`wgM|Dea0#1Nd{S)9e^wgQ4gwzK`@SH_k0U$q<Wyc;QOhu$>$JVA6n1)8#eN}?ie--N?RWJ=Yq{s#0Y?_tbygZVYO_yPp-uw_~-WmB@bnOsg*QURs#E5~0))(pq$(Je1+CX~56$@!=aEBZxK|IE?`tF?MR0_RoLvwWVrJZ;%!|YnaD!;yqmONzcMOZLiPS`*YJ&#36%p?5oSZ8$fDaeSZq0qCkt1VqN@UhuIH?1I2U-)^0&6bqhGOO?=t*9?1xoBiy^c@$ZP$D7(Tuq2^#C`*JDt+>Ncwh@D$WD<_U2f3b5_ZKEsq`mLybq{VKSEXZSU={<{XJ#P;;hn(xdMdb$=%;Kp38G4h#zmEKKuZNq}%NrNH;bD?|=Q*0}dJ-qlC?9P4DH3e&JQ9eUai&Ny@L@(j(j`U|_Qo%7Sh8XdT70jzMm8QrJ=H!$lzHAone@lHjKd?z<V>FUNy?LqzSdF)4KBkHjI)!$rjpkF5_gu1-n5@vTse|IdQ(?$${)Gc3qmh@g}g=uODz5M;E;mykcWjG~CO#mfl3k@^-5t1i;9{juBtJUkA^q$A3lg;cEg;@{c_dTG#bLX1I%*JY7IbB}HU?Mq^kJm-=nbt#e_5{37u8@5m&@uJiaq0<s8;{}yZ9CFK|0VM$`EZ1n$y%(125+`s>-ij+OoGMc?ayO);4{-1FG6_=2o4`ajCBJt@Eo&j#S1LKP<Oxs&pN!RPIQORmAG9t$$9+>R#&^ie$&AFbI&e3H;ErlBw^1pz)g9D-5kksnRVA^QV4-lo0IVP+?i7QDcpx1qNmc}(&NrJVW**(>nM0`F`4zRUlR|n$QN>*r!2x`nOI*Byu$OW9mgOxrr~nZnDh9Yw8XBbxQL*}{Q{>;O^6@29Uki_JJ$pz*?%-GD=4H;1;Or-2qQW&2-dfGjA>gQEe*A3;NXGF9SrMd!^~D#1Bi|<pHU)K$Aels9VljV@!Yl*9qC7*hQ|0H#bTY(c<_>sS;~EMJz7jE#bFlMp*-QBmwGOu8R9}Ubz!`MdWhoN3L#F84PLqO&yBOb>ij?sGqr|oun{gybm}pogPUjJZ<^e1;>?$R9m{jlDV9xAT`R@ZzC(2y#sK=!q8(j(@Ao8W?4k3WS=eU2<Q%exlF6!dBN`s#u_6JS+K>duDvPgs;=BxD}98DA%rO(D8xctmtHje40s;5x`h4W-)=o!gTT;+|yXJorGC-@|xtQHmCAS4{(Kdv}$D_N3ezdwZl9O}!*|4sPVK8yQcI6z&01BSlk;N^c>sObuVU|g(AUAnN(a8~y{BUa*-hAS-yW4^~>cg%v?>P1*kqo^Z(><|w`5nJ?>NWT~as|p<BK$J$rnWPq01m(Uyy`hcYSVK*JWz{ScZQ4o157<WD?_3jex43-HGSx*3>(I3v*N}^)g?Mm*+;S=hvF96PXmgWQUsK?FlO<|5l9<e~Gru3Pb-W$J5I9j$#j(V%=ejux6C!w>KMLL^)oeDw5-?o_#@$60sW}n9Z?oGch0hTZLmL6o+tG>RvX9;>dIB&6$nH?v?VOiFqzmZ?Cn0F9NJIO_(3)MWYGz5Mokh)O4Jutj`qtd2)Nsm2Nd|P8RhviJY$uQ0ZY*yDZI}E2cn^Y(0NBo@S{`p$92q?$g|PiyM1N%@v|tmrySGXBrqJw;kd8~kQF=J0bt)_H+}#D9yvy1H<=OmK`V~0p%8sP0NnQ|u$bQM7J^_YHu>|SfY{mlKG5MM!pVEUSB{)=&_V0SgcmI821#I9nJh#PHBOM3v-~^FM^ZQm~jJ9jN=W<Ru@_}0oDL1jvIyCkJTFos>KOjellLNs>2tWux2m(Y0#sg^q`tz9S?p|pM=N^u8URgTh#a3LSXKfn^0mE%dN=lNAmPkVTE{QG(0F@;Im;{{!cLdHch*C>oeR{U0dxprQ-`@>FT#qklS!YW2Ia`~fiMSc!BC_{H=6n-!EB&{UPn4-GPL02+UHfbvJ<M4rJ{}4>b?dy5pKMh)Y*CH4U<_m&d?0rXU9--$5*34GA0zJiDW$xtnf*!uhlck+*R-{_@k2NpRw|)r!o(@1GMT7ERErN<VkBd2UF*x2>hhJk*fsy;in_O^M458Ybx~|~a}*d88rn4!29DfARLpRVMX*%th1t9HCr&Dpl<@CF@e@E6P~oB2B1Y?}ThaS*ADSl{4-o;)gLx{^A#578ZCBT(bzWvLd=S!P3D3q9_a(`+l6;UU(@u7Rj5Rl=I=0slM+l8`4qpk5y&Q8dsI4fy@)bxO49(-ZFcdob+`b~Oi%;>PuyOmPjg0Nw&?(cRWnz++<Ytq53OAc=ly+H&qO0l4nx`LQD#Pi!W4Fk0T_4ueJC8oorV)%ON@Sd5`LN!W*o^P&3*GKd9#vDq#@{&1$w1MBjqft+bwpwE+`ci^KA$CSx2-p6YNKL0d(BAQz0k34=wu$eGC3EvKT$`Y#wo<n0a2E_WE2r;$k5Eq@Ymr1<iIf2x@h1LO-x9r(?pO21wtCl6KNtMD3T&N42+75paHU($$nWBE{xbRMgs_Ys9X<Z07QfwBrpcy2u{=q%$-AXT;^0q_Gm!@>A*RtC}pU4aTs$7`p-P=$)xZJ#Sl>dmG@pQ4OqBHLWIHG5*^u2Iw@<4irFzEpxNN}r?x>afy}467qWb)ZuZ2BDo}6|1`G~9Pz^X6Er0<-^Z?R;13LS4P4?ek5A}f2`4}*;gW6W}F|hSuBC8qgg~L!l+hz&jSaC)%UafwKPrF3qyxilnE7kI`-3xSn8me;bitMXC|EXVJD;F|UT)3;{;&3=~K|HSyuV#0>@VRh&s?*WjWqo`dN%*yQyg7IQf?miA5tb_fAyesv%L|7W&SJ4x)C1Q7QeIxquIs3VzFeKnqnhj8>3F^&1Opsau$T}<5FQ>64K7q<h$w}D&~O;5l-jv6HZn9!i|#y&5EvTpp~wuEQ;OkS+}#5)j*G^c07Z}kQkVxhB8($f;{#z>LKumCA~+%p4rQ@`D7tV#foQ`~XuzCG;9=sSA%ntz$!?7Y4Gu&V77cV`rLw?6W-)L8f`OsZIZ_H>Fmaz32@x4fq#@GKIK{R-Qy-RyOdGTjxsHy^Wdq~QkX=l`u_1$D9c?TX!APK?6@3}=IUm>m_i<4hXClk}XV)5;CVT#-_@BubrZ;p>whbFsADO=~U%qeFZ~f17Q#Dcdz1eza+jsqEsV%u*kum$m`dj0FCu6=;PS;)T_WSAD*m`5Gxth)}w_7tmUQX5jL~r`v_*1>T(O;J}+sD;Z%=~P{WZqaacV>G|&1|TMiu&u{t;=*@AG0$t|GjN?Z!-2)>}AGGyS*~?&r6oC`OK)>ytUp>b?wx4T-4sywqMh;UlS2AANMmmweuObvo4EZv4KJZ59zV_tIZtoamqn?eHWQ~Hb##O2tf}~^bq{$HKr~1k1-WzuJx!0QV~c(MnDoBm*arY_^1H~YI!NMMnG_u%v=8QuSZVyhb8UQeCT}J*M9%Dd`_k9>R!WP)J{&#Y4OsiJvH;a<5aBe?-GT_!2vPj!x3?47sKvs%UN5=l-d?IhpiKr`X+LC4{B3yIAyA4*{ygowaHS}qh69*VqV5=&Zg8#s^@CCt1Wx#sxG(f)qLlo;fd;UD&%!FP-D1yjKAtFoqCyz5p!#HNmn$Nf6felEuu4ql*Vyv)Qz*)@_}Hx4b297doN%AZI!O?ZyaRD{dQf(OxlUF>n}sESoSh+v;R-iPTE`MF{2oL8z(nM#duRZji;xxpT67QuSYiMxtXap5@CH|W`xIEh1@dQ&{S%VD-{tT+T~*|=q|!7`YQM0Iwv!)>pp40kIQ}g4XW|c8RFZ^Ze6yV3!83I_j1vuQI8#UQFt)dLyN+qkj}${5hMXssPKT^_8BVYc1eGcCyUL^7b#!d#faz<S)2|_gcna2bb;VBh7k#&*dacQd5rzdE{Lsau{{5>DxRu+RQ0e4>=`N4@AIegFyWv8!T@9e#6bcS$i#ueQFwDiv5ONKB5H5jYSi$#nVS_{m6Vc|)K14#*6);Z_k!}3Uy8P#=ktk+4iY*fh0Khn(7l>g288zxhY{$(M50s)aXA(xM~8VJP9Vhu0t!SAQABA;lYIBHwELB2@6P(CibS#!n_g;8`INBX#9Av#X~`vS&7_r{vJ~d_Fu`0SSfYbv1mxl0{98vVf}vVY6G<N%Qlyt0v%I};kMgE^ef%(-Uby%U29%nNIOWBdOEoi(_n0|LU|v;15a7@hLS;h;<ygnv*XpyiY|K4Z;@-%1A?c^9pQ&s2d0A8JG|uW}FU5uv(^qYrw02tPrtB1|J2B^OPRcwbOIb-qJ+Bj|j<ZTd)=?)PjYO2nZ3<kuN|F>HX-j)`C6$t*61QEvx%e~!N|_}@#FN=ZTqt2*j>ReV)k`6&L*n(8dZ%v^o;-ymowNoG(l?1Gi8N7I_qS}7<`QR8n^clCMe3HCM7QFs!tHlz?Ol?ljs8+darMDGk!wu3KlK-%X1%7lnC8uw_kNY<Gv|Zp#fP+YHiSO)e>>axF?Tt($OyHDnf(i&442Vx-KqAIHo0DyIyNpDrFjf3LYN36jEIXwb4Pt+)LI(!w@sGY@^<rg=gj>B5(Nk<lm-$62@o`pC=><_7%-qTkRWitfWZL;4oDdA00BTC66FDc0}=+(02VBm6i@^pF^~k{fZ#xb1sXsGFaQMz7(gTh4<H73fWQF*$p8}RfC3B{phyr%6Da`*#lbbe0SX)xFj%l)N<achKv@eU5CAwx5Cjb%5`^MF!2!h;*~V+#*Ej#q?!C+2uJbw?*4nGvF?XeXTPrswgZPK)zj)uszwEsbighbzXc3=;Ane)E#zy%Nb413|M0bDH&Qn>N)Fzn?;YBCf%<y@|bxzgwr;-x`hUnN!8slL&M++GF>UX{S^vS$AyH3P(8bl@nZAKhxdA*mS?({`0|M#=e7a3~{86-jik=s?9SkvVDg_=b;>2IgqIdMvB-FhWPTDE+C2%9oL_^P{b74a?^nbL16*L$@)_cxWsdo5mj<j#BaWGkW6R&||{SsbcEcYe)c)iERWm*Zhxo>CWQ5oM$ZSlnS$TMPEh6Q7PJv)vG+Ii@o|szra+T0;^KK}F>k9(7zrK>4th>U^kQ#B0Cz-rBBBF(2vLv~8<eZW7dm0FfM^pK2>fTI1`5{Lwt^(O9-jkVumEb#9i4G^SpUIwWN9HPxB;n!b*S$ygKjobQo>^ZW231&G2l>12X<+T6Fd?YC>YIM|IB<y=<xjHTZ*_WjabYEw!sI^||#Ge2k8kGD901B(MtEDrF%;s6LN4zP(ZmZFZUoQv1}dzuI-rvQKK9fj)fqw!%vqc#e#K;F1INySSxX_Pc&@~!pMn6k^QsJ_0;c9Pu+&^Ve;1pR7AL61X<$fQZ~b-%j0|1<HiaYCKz9&+}juTl&fTx<$^FE-ta)9|7ipHs`(yG}nbIrXwVS^#Hn9K{DWTRUvEL*+LAiZ(Qa+Q`a0U}&p;m}pLjOXMe2vV(UvPtVt8#=Lz*Vt`5l3l=~i3KlG2V1NS(P#`2Y;J{&8Ab|t|89;*tCJq`%3?L9mf~?{^Rpx`r#Pj-*cd`l)BmkLsN*bjxg!!~Hl}PWWn%BM1Gv_{LcQTpwDdl@|e)jsr8Qe|B_OScsf9uIv;o@D)P@9~OHZLX-u~bAJpza~0*wA@1yiUc>(0V<5&xq%Jd%K@{K`R>bRKbL-TZAa@ze<%!;)Yf$91G-o+p2b{xu;bmJkAGOMa5+}n@@(L8lvHXKH}_y84a;%f3Uo5xgC2LGDe%)7^EFj#MZ7zDtSq7<CgvsQLp>4T~qS<dpo%vGuzX1?54{2>F?5_Vy#J5f}IQ?3s59T0uI*>TRX%WLe|VcP3<$wILOcE@9SrNlW;A+`)_pTroLbAVlyvZt2t%sm6E?(LY7Q1oT`avo?b~MnWi$<WNjCV2JSnX)%W{D<MI52ljcmTNSAXkY*ms>CY@_hveHVlwY4^>9X1DZJdt#5%N*F+|4-IsGvyWP$DCS{`b!f6;`Jb8q3i0IiTkWs`a+i`)1%8#*fuO6&Be31mFz@Yo<i=AN<a`smEw!Y#l>k<V+k9o{m6rT^xYqO(NmkU)P&Su;>zj;gf3`0C6cMN<%7@NoDK93dCqM-eKMLsiL20~k&Jqn;gb;RkgddLKp7Z`NX9ZoL40pCFfFCj?u&f(_<FyV9St+~1hG|)5cf<mS?hK@6C$KzXZQ4zdSl*=+q7h<8n?c99{A`c+w7*Os^1!f5brAG4RtVL#D*f{JGN%~ED=gYmigNKs3PMrb5+LIZKbZHrKG*8*YYqM+eY(w6eD8#D~`a^#SlNmr|#x9nKbAe2q@Iu#<BQlj(uXD#-D4b&72Ei4kM3RymkD+=X0Hl<8Swh8|KoVUw4@(Lxd<1j}cXKUPoY-!w1Dh1bmLzQEV#c<srp#q@f~1#q}n$WWSsU78*oW4{HgH(0FX*ybX<tL>7nfa5&uobpZ1Kbk9u>2g17Gq((F#Dh}KfRYZvk8JC46t~yh+oF}WG=!uAAp@KuHZ>u%>+eaP^d<Pke5>P?ya}9c6gppB1hhw|_f4FsHf2=x~?H_@#M6dbK($pv~LB&av0`F2;uEc=?#UX>a$K#<Q7K`R1!UPQxE=t3M3>Qs^o}sd^fHqEr$YVi5Rgj<x_n00jy6L3LwPqoMKwV^IoaRwzW;`Aj5n~q+T7WLjf|^`~x(v6`JP}0%%LcMUL>@$s#{&chhzYwg0eC14Q6zxKDuvpesGxv(l*-7+$Uw`5$W^FtNCApO6d+Vb1d|qugK*Mmpn(aI;tHp(Aawz`xP~c_5HVh;s9-D$1x2LT9z{e0BSOL{#w1|mc`kZ9BpwnGno$%XL6M1Qyg(MtX7=>Q!^8uM6oB9;_81XG643?wZ3e1wgkdL~5e5`dtx<9%lV+r$kQlL^NMo%NB_fH3M@L1ZqC91>oPwxR(IXN?PsF2yYQVzt@C4u@b&s=XxQB^IodptAc--MBr1Z&TBA$wliVe@x5m8D-BpepY1jMOOAraAm5)lwY27wjeHVz|}Xrtp4M8`cc6)epeZHP833<{PA0}BlZfT6Z=vgFic>2QyY{WN7KW>2z}Q&*zDjw&@(W9$<{n&5M<X2{uEDyyUOMoL}gosP;_eRFL_5v7W1^JTM@FyYaxLO${QYz$TN%0Hwk)AaaFz0>vk)mnHgq_2h#CvY}0yY*twCHLZTOnmH8y1A4nYn>n{ed>Om1giPewtGn3pE9L*vB*l4fr!JMAQN14Vc;SOjehARzb#2DO%it{iGO)g-K+NxA&6gh^Ze%F%?s+|+S)CxqO$}A-kV+2u8J~`8Z*1yt9``$l{if<!N$50LPankOo{jRhAt2$;(?LC^e*U;c{m~*6#SB7YeSc~zB2YR%lFUCe`NGr#9ZfeY{X=k2^@h8bGP^HH)`%KvN9w0-z(i)m01aeI)OPM5}dmkf&8pL5ZXc_aB-fE3mU<XZTJXCQ_^1^geCvvl1Z{H;p);vG#EWmL?q!H<7kwklK2<rIr3uti<cQQ^XEQH+j^CFaIRm-Fi=wnhRhLrDhZK<2MCR$i>gz)HYTbkC#HlOGwZVbmeQ_<v~8%*PKs+4VuFMD2`QnH^)z8ccR{L?KQ)RpTB530mIqfl%svZ{5)qF^2DH)PY;;tt%}9|W5ynyxaW<X~j)%kHcp?_2aolY364!Qx6mqY}4<B<Wi}~5I7k8rHyb5rl{^}xLB1_f@Hv}}#r$mu>qP*0Yv^oE6i_k@qt?c(#z63p+o?;qP@?>U*1un4{w|vZNyEc>Iu~sy_SO0n*Gih0;VtYurMjIXt#;kFg%UGTf3k!u2C-Hf0j=HNIAqh*Y{MeM+?&j0}`dQ^zoCOp~SPEgdxjTqPRU~blOl#>((pPqK3YR86E%hbDCN1_hfH*@KaA2mnd7TO~7bX8Iy0WQ?u&86=vH76h-`l1BJ$JtAF;f(g+uVnwP|1FT*lI7U3#dd@Ds`<Z0004W0MkGK7#Nd@#PN7E9MBUzt~=C$304ab1f)1AAQC|#1dTL=5g-r%0RR9101np)fbarD^NnL7pU1IxBK$Bs7%GiQe&_oxVQgSjpSGqc$ME~~_szg3S#yI594p>nY8gb$hDwQUB1y@&8HU>$Jq@ZFKg`8PBNN<Rd9&Ud!R-+I8~4fxf#3ANQ6U{JzbH)X&RTvDTe$tqa{xlTkhpYcLE$i*mZ!>H*It$lp6c6*6m5m*M0Kk1bpH;9jL4k31qU8E^K)qWA-YU*b=7(Dw6houZq-g0W4(H87{2k?W1xGQF;U?ocKlM*5?)-q6wZ_6o!CQg^w(Dps$b|2kn?B)!5bEGdv*nxwAD{7(9T}iM)Ec0rVz#U?PA7ctvE}lSCO{JiVVv(U3+B;GVCrt*bJPKC&6koy{2|n-gfk5gbWy^v{aNkP^?%!v$(>fSF;OwM$n2{V`?;)>M_*uxRM;%nwq_VT8TQJE4Lf6GE6H5S%vP#4C9eul((@z215N4Za8jx_MyuIk1Oj&Oie!kJc-w1^<PGZLwRzc7;wd&9vdp+35)y=qejZ*0Q<mC5QpZ$J7dM?%6MqEyDtI-?0)@c_O8;R$~6OTkrP?!tPjTNU_}0)_LN_9<yFjrL6n+CGi9mYp<;l$?na<)xi5hfS$ViytiH?-+LXOD<qzYVbnvn0=C%Stj~4VVI?U}nE~W09MRLSqyfWOAINR{l?JTX$yB6$G!;t6|ew{I)sUJnA--G-rJ>&l!tSCxvnd|y2e?(<IFP=<ru2V=L9tcT0hLD0cWaU{cbiXEy*a)(V{rNDmG{y3O{#fV61gHE%<~780D_g~BNty^w=!Z>CzAXNYC<=X5^&ZT^)p5CkQYX!%A??J;KuHy7OK7jHCX^nySxdTWgJ*XDW+r^yFoqSt;TO-_<Y)+;8FQah9%#<k+m#qNkiJC_d{@GE%^P^C7IR4DfH#pqMfAmyo`ueY2)E=s2`uz+Tpd*J`;z|ZDTdRf<zxZI^%8Va^ds#z0GM8<9k`nOWGcssJgLWCXkYo~IpkPF=K-8)t$=s|e5Zmf@RP*|#&?YSQ;Az;TFk24#Xh_WUlXGxNTx4VzK9l^L<!E#nc8Ni2<tKA)rIln%M<a~H4U{i?tH~q@QW3ltc4k>=9*h$?+^X^bY|8I>|$dZ-G>LHdxHR|PjxnrImEC4JD>WUpQW3LooVdb3=e}<bSh>J=aL_D%zkAEX-=75r>YjxQ)JMxebJ)#sogJ#HX?RoE0NF;6NDwM3pNGmQ6w4J_5hl+OUNeZw`XD?Z-vT}dn=@UF0FBKXObEcnL-5f01FU)&O!ff7z`~mwPnzCcGs<uCI^=U>QeaQCy~dM6q-WUHT1lRH9EHEVBn2P90)0}O(PFH#VQM<{5-Dt<)Y$M-_AEo{%6hs6qhNSx#Cd6AOHa-q?AeIP|hj?bRKrmF_-YlLJ|(zS5oY=kiY%XVrr+i5G9Fnac|QierQxML5l$e%GE|;TD9apHjkDQp;5(F{l}ZRE8Y?<%rJh%EUSqtTIRXzV4qYrSsh>)UZtsHVFJXyY6;+C8nhU0vr$6@5qFwFCGUvjP=az{U2Qo|SFEeg(Ga>w;`#Lho4ONI4i$HzdwuaZQ$OCdD*u_LGy5z8w#JX)F$ZGs!)WE|N^mp7Lw@O@#9hHM+(u`sDh7jlBN0KBg<8)Yfsfe(sOlX}pj9mTV^FO^Ys0Jv?o$@>Hj{_hO7$3@Hnxx5`40*pTG0a@CA|sgY5|s&RBGLi&0@QpUOkpp&~3qbBT<lqTxV*R-qvA%dJ-iq<%{+6ILi&y6QxT-2w_MBX__YKh}+R|5GXxGtm|UBi>PvEm}p#{6nhaPbow5@X_R|ZyUk#uL}NrVcp_DyFfrg6wCRq@<5AL%g<*P3qK^69QJ(>(j*#wRJ`lVBcmAtH+Y#h~NrfjkE5n!6XlVrE7OW_Yy~+fuBTRw7ci0E=Elg!hxy57GHWaNj?>UPtc+D!poY<LDqCGiiPw40<YKR6PnO8Bq7zQ!0f2kiSI9UOx6wfdh@cq!8zIa<;l0ng8rIQIlZQLf1rZxVMy{@?~R?m^J31AbZ2qo)~{wP)mowQ7AjsvHavfu1{P&HH?-f9~O(Qqf2MJRoA@G#2a30<L=_YsrkpeUia70xz_Dx;*Ry_ce*af)(FQQ*^uv&&dnIGTS@TRPHzC`GNmo<Bv@gS6>0X;&8tC*d6Ikn#gbQ8jN5Z~xh-eR^Dot|rkpa_)2{Uveu-px0=6E>JWG9>SEri~@d~in>}XzNPM$%d~$+{A%v|0`1TKahfOSgjs{|u4y*kcBPa65x|Td!)-)YUvbr53D*}IppNTNst1BWhgs94`vaBr(Hw1io~)^sjNuNg!Hiz66xJeGL*a4CmlT;uykgiF7ntm*qYSjRFm*{pAH1WV=qyM?zV0ZHYC$CSI9`42&@mJMaB$AO<v7b{p{!y098B!4B(W?##Tu$O`@M96p@PgjND@9Lknc#F(5^T~eu5)zDT`1OX9MoBGg+iQiRJ}tpoN19BI1cEzihbPFn|a3hYLkeCGWAia_TD^<kh-Z>LOrH;yQyr<3fSABtqTY$+3!YzSSWv#Tj2h5{3m9TtkYIGwB==JY(CF-XlthhW&duEsjnUevd`r;<&|Go^END%92&o=BG@oCOPyVdy;_sU2(KW&K?u&tb(`7{-8)LpiLZ(OJ91sY5&na@Ff2}`-#f+7cP3j#_1(HY!I6Qhca_K`!m5jBD3NvL|&r`e$Op-i(ctxmAgNJbd!_5YbC#RxclJV6~NMBL`b8Dfnn-i1>HAU*t}-S|679qT#q}aik}tqsjG!a&GfGQ8n5$e+zbHA1K44`X;o4sj^9NrE`vOGU&yk&1T8tfU|w=|LOrB(8yQ`~4#g4rw+Y;lNV8i}PNj4$%beaS)vkF0@Cb9g3{rtxm4E8alQ`)Nw>`VXHdgDLxr#JP+!sDL%8Ayx`?7}rK~V1TmT5$lY?t;26NQnOHmwn}UUB<B+3;qf=Krgjb2={1S2WJaBl0EqE}j$HSRUO<JYPo3Gvg}p#fRRHdFz$za(Aj}UJWo3X8#*a>R=IZV<<AGlu}`S3bdZQzBR=dHGnKDknE`bmZd&H)|5)}@^zz}L^z^`xAD-1u_<l@>CU4?+e)yJZn!r@H7Q!P3(x0*h0dus)E4`5uXF5)b#IqLyX&8%57g}NEJtI>=fRw<dHU0MG~=)>qaMCO&jjdB8I&QiWjt9KLvKl;Zy>$0IAsFMIdz~Qph@8wy|sxZI}D=Dh!g-~U}pk?6KS39zP$3-jA^<ejHoqOK!*l_-H&&hOB<SVl4eUmK$GW#;Xs`%+eU>Oa`)qggb6i6W3Mk8XK<>e##jChn|MDkry_!j0r3t4W?Er~%2#}}@)xbkMjQz#zh_#8hR&i%&sZGh2tA38K}Ift6G6+AkbO2JIg53jTV%%RlNbL!AwdI5a^}lpF#cGg3xvd6J60BRtSq$(sS1&Y1GQP6?wVQAu+quGyS9P1f=g0c%Dg`>H&ey*NAn!pc<~X6BKEOkHAqUd=;}xj99LP;hMwXUD2DstZK6GTvU<vqbhhWIL<bI_Wi{HQjo5smtr`H)(e|XTsLoJF5^{QNATH=ZEFb;C>MA_{KvpZ^HvKOE)AogSu(k!z!oi9>B|vCB149kvfM?HQ0QhUcohGM45C;S$9C$lj*23eZbZmFMdDhXaXkR|j0MMKMHYqBSgps|;$}`>kLGztevMNzH=04fD83++3kqOeMkVJb`%ZYFot8uKBtE!$T=+kLnxf8+FpYT`%JMv7wgeAvJT01$iy2~qI{5V)*2N^GncXUbJ14%JW9T-Yp>-CoR%0*Wrx5t-#2Y~$XP;AE&4UgW<PLC(!XO5;ST-h+6+38^p`JFGWrAJniRSP0E5G$y8^KsXPh9ssxw6=w17TfpZxYd)hg{V2JFQO{?FG<sBUtw_v3hc6A!}lFajL&;=YJ!w5vxR92Xz}q1YB`00*h&eCeRnCba(y~kTi=hd3Z@N+vrgzFOu?p*uS~dzzhUq4j^6dwVAR_f{8DHM50oF^ZOUI-iCz#5n!)L(u_NYlF9pnW7B=A8S6CZLttoab*9l+8mChQXk_>(zkh+$Mv(>>@#3fDQMA%W(qK_}ZJgn<RSx!37ZRVfCrhnX-0fZjU2t)=0W!l(*B$k>+wy#tZqZb{WYZ4h8CIDVIV-9@iTqEZRA@LMEC8yk3FF!@28x#d~EG>V97_Mk^ePIDPlP-;eDeL>A<KGB%w^2E10KOt6=YT%aLzz*Jeqedj`95?_%)kJ{KW$FRLqQ}-a|k}MfVdSL-SkgkNR(p(5a{R56(se+Y4|aa;9s-+^f4<nfPGANX0dPo0O`w5wgR7xwnt|d)dk{`me3j5QbURfqN@_RSGk@F@qAbx1wXh#_m8X(`6Cr(`!VrDdie&biVD^|y9-uI)G#VBJyO7ohWDRv15}%BE{1v*F)TGFfJDFSwDm8K%WOUwkkU)1>GprcX|HpU{%<@~kR=tU8Vl~wL?Xc@36snYcomv!$-+>GK<YfS3!N3`qFI?}M9hu@JaVBKPQW)!$?CMo%)_0-O`ZfDPqp-BqzZn4u9s@uWi*3|9MF~K`IT8GG#y==C!7$(h26nSTR0`zTzc-Ye)S6KgTo?AYcoKUsBKrGMdf`NF~k<o<MmKnJNY0#)2%=lQ<f!!W(JaWOC=0n+P>vW(Fwj99cO-+OuKg9$s_3WMVp_^CFS7kJPV6?dW3O2U$3;hZ%BT}hVY9vsb?2jnCH?3oS$MD#{<RBl`J#3g&7mW6tXakE9O6fv00_SDivi2d@@|`AYjqpdv4+ogRdw$M|K1VeU1k0Nf}5RD2O2BTBYl;4#Fw0YKN$ehsB2l24rWl99l3CU{~bF7tE?3Jh?NbHq|8nLEv~as=2&N3_S9qrl89yyH^aO3=(X^RK4JLAFUN&m4u7HC%oqC$|J?GrGK}*k#jE$7WX-e-^yf%@Pg^s<C!Tvp%Az4cmTvvaU-`Q4DI({%Pj}r0+~1%_>PIln6fpNrCTC+?)NwXyPkuL3oFT9&>-nQFgSLVMk=8o@<63=@`_WgrH7ZneN63pH;x3Tr2#TPQPhB%SsPicL&4f^_5-3$mn#Hejxa)`!RUR3$#Il#H78bv{B{|@1mr9#Ww`xge^#>%Jy8v^%~kv>!l1&4gb7yY08zTinmy~(H-f<;k^99x5aC&c8_R#e;1FD~^Kj0!E>m60oqyJ=!tUFRkv^x65o3aBs1X?gP05BO9Rb{-DGwx0DDBw7nH#<de31^O;YQdJs$@$umF72daPdc6@Vhu?5L!j5lvV2?+tFb1u%BW75ufI4`mI7=P<;k!BGs{32G*IC7BrMO?yBh5XyX5Fu9cvbwNMMS+&rZkNrHVwsq`74;$s9KGB~A6;Mc4)fRiUtn3TM%%dG(n<B?HZE`@%9)(3=yz7TFooGtw5^sg1#EYcO>Y%UVeq_6rRH;OeWt(^KSCe=XH3s&Bna)qk;vDyXbmX|h>w%IaEhfOt**&|4l_?~J!*6u2eDNoe|G=Y4iNk@Mq^e<EASPePZ>@2;7%^AuA4iDu4Dm5x(tuvjcTGC{@#`8I77h0_S^C_RS=1PSR!WGc_Jbvy)7jbfiG9M-_C#Xl*Nt*C)!=q+CdfSQfF-&@1S_0o~{g30ch)*t1=(G0WpczIOZ2%>ZU+fmDUT+Xs{N^w>#Y8&?Jx^Y?aoS$dQ?Cxw10Lp!HbexXgyIY6+JJ@TT-PeQ%x{I~hqu`Yc@$l|@F96O$#J)n)HBLlZSuKZBFAH@;_i;Nb-FTYKbC{ue(j!ezovB_p$*tuYJPB}9z?iw$U>PDKNpvQUY<A<Jf8(7WAYHn@?hE*N%(LFX>XBfOEdxFCgd8IDgZ>n*$HNB=W};1X>BFC=|`8qU7I-im;o+qk21iro<l$Y85o<ups;bd%B~8br#1vvNpM=GOn4&Wr((0+l(XAjd0#OVNJ<y;nV_`m?qQTg^=s-@Gh^vS9V5*{7@d<wm};GqNgrtb&MBnfghAf3LuIQEngD3HZmmVKRz)40*)WN;bYnp%t9r*O+BFRW%}C-JsXF5lmpWC%fg{Z!YtN>RX-y=7AXF1AI3i=-P+#;<2r@cKo=1f9%mzAVWHZ<JU^}~{4}{5hqdIM*{#vlCwL;lSG{=ROS1}ZK;FOPD@I={kS;oYNVud+A0o&TkWrK}HI8L!I2ewAK{2b8Ci>cE9sHKuLl~Hu(le!uHDNzBj)TNC*l2|PD8bK6MsA59V%i0O{f0~YdX!RU~JfmFF&LF~&_iP7^mLZJB0@R&T?=*865<2)3Ll+A&qMJdpdr4~~q>#h+&qQGM0o7Bfb#&|_mme$<E>UDVw%WU_hG<hYsZLAnKGk>m#VOktU}q{DQd?$Zig>pN*PqLG8n#Q4rKE(IpHbcbyZuKw^hH%ku5IRL067LqKuyx&*2BAR<$y=nyflzpNNSI#;sdynqt23m^uc2OpNc$qDA}O^|3SMb*^8@jXi$$_MC=^~`)JM<ADi~uBl0}rXAw#~(TVH_G1fUc0+!6p&Y&^tkSB$akBBuQWk*WPWZrY26FkBN!C@ftEN$0?oyAslKnU`L+LRP<`_hC5q)g|YHo4#Bx6M8TnY^aw*5E<w^+T5O7#z~vXmyNbz$*CQsSDhX8<)}LAr8ChCc*#tAFE&Vw+bm6AJ&@gEPftFIGET4eG-kuraW?s<WR4^fb^ALH*$U)l7gHSD%*bf7j8yXTA&QS58!$KQWka2C>>=Yg(kNZtoqOc2)WT(t27%X0UZj3bSq9_lJ#c9zTsiRCk02hw*%?tJM$NwSW<raFW^_Q_6w9{q;3k@Nxp1QO<-hyfB4Mv{2Vd6J+1wAvW5Apjy|(9iU`76(Y!bM9#&fMlK09RSkyQal;k$e;cG)tuC9dhRg__;W|RA}d^c&W0!U)tb-E$yGl9{;W6Llr$b(p^hC5kKS@jc($i>taTA`7@TztyM=#Ae>*Dm9ZEbY-%wW*j<X1Fx!!L^9-my8;R08%t~OM>_CR0c;q+d~owi5x;HAc`FY$lX!8PN(BA^mE6w&c#xuv^rz1GNya`IfreR;EVEfZmpZbOBZOym5aZs>_nELzSh_tpV7HOS7cN~1@-2QhE3#PWRky_DV5%TCtvv8N%6BsW&5g|It4U|>W;9eVv*m4L`S#*X)ns3n*eRX+vXN&9F_uP(hlLS^C5%S1aF;ws?Pq_^Wtg7KrU{8)%l_c3^kyotS(b(t>SU`Md&y=#6h}kU2WZrrhyq^9KcC=!!}i-LZN@Ww)BkCWmpHGm9}(U``1ZhGg=y*N&uGJ<8Th4Davj(a2FA19h=BibJN(epH|=r@zQ>qbe(n102=pJZj>$mR$6W-PgjDR8&bZHSoEw-9rhFnMJV;{3pBDpJ_b;d`wo4dJ;Kz_d15l9wk1(*3#idfZIHn}SlVFEF^ApO6rdLxNy39Q^V4QAJCUpKS#MtvfaFjceAO<%9!ml>=aBUY?d1YFs0ZfZDHKS9@O=yxHT42<F%107)s;)gY7GDLFJ^XwGN4y=@!SBh)HZ;4E~Y7LBS4)Ku6#P9Trv#7&TwCJI*P>Nm#l3x8Hq>5aB}-=8<(=p!7Y1^#FcQIGOh)LZ~Rf4fQ*}Q0`l=^Zji>{lByU`pD&p7Fe;lvD{9+AIqekAVuW{3KD<8xbXyhl6J6w8N^Rt4`y$4FyaBM4cok{R`nAJ=EuwtjnM%ZilTpzTt}zxOhne;kRNu<qMumsc<WejhrumK78POnmRUPB6EL&r~>N<#CphFgtCK)o93E+`9$A)nWapmq<{KA(WJeX8TzBsL5F#SqdhES7&y1&y21o<%fv8DBvcbGYl8=)WfoZ(4xf}lnUSA!O$8I}s$U-FJ;PUKG|R``?WvGWh`9s4dsMpVz@=o3T%(%*&Bri^QMIpu(RNp=XBO|3`i?J)iY?n8w7_Q?iBKv$V{KKEn7>t#dG#@b`<aN9?>wgnzVVxHRzU?CZh7*OZ}grsu}OY-024g8_BwO9%X<Axj&#YczD>1vA+$6h!L7-@BV;!RGVi&@}EC>*>uSQaX}b6kbor#eFoi?BY9nh>-;ZFe|2rk4j(SAa$aocB`Cdm)CO?14edGDye)PAlA~!Vus;JoEpCCRemH#KIo=K71!HvqphKOBG}v;<tn=@Zh9}h-1Gh82z%b>$$wn1x*4!^a}J+e;pvd)U1(7VP)Sz96^?zQlEgOi{53^51N@Sl0nGfXPE@7!5Fmxk(JD9O}}KoVx10=IiBQ3m~d6X4nY(Qd6t4R)Gj{}u;flC-6Dh7!iw;NaSt6!A_P#TS+3t8jM?`3Lg3`Gto-0)(ZCd#rDB@i{1wfQTXg6n>!jd9Ad|Qv70zrLLONt~lK&u>iHgWOA;@#?w+Y9;%C7y(+|0#^5W^8l=^z|ix``b6v1~2CkONMAPzarxjT8a>FYbwZumqF7=s!!BvpxO%%qu)UD>(b;pV}cu?aY4vTnUt|@b6stxZ(vD_CI}plZ54WLZ(n#Zah&LtNEW1e7p@-9jS}ys(ev;K1Uc$Y0=}YnCT0y7G&OmWhO?%L4Ie&EOFSDUnB5+4;={!K=9Iu*b2soGhx{Y<-L}7knlQ(_`(A0uzZG1;4%L^|LN&$t>CVVYBDQUmlTu(6hq)RJGW%tI@X!P?_LtF|AbIkyudAQ@5IaXTfL#$QPk)L`hhflyE#a&Y!M1!N$Z12!i?5~+05pjCdw4M%Gv6fjYZWov0P!4fgApo#g%-L8Tz8A$$2W8QEC=^bu*xA>%;=bN~BjRjJuM?DVqiZ5KuIpu}n7Alosxz-i}sOv)_J}LYA@78b1^SMfmoO6tfk>0ypc(J*3_mCXC{f-}|aUC$8{YYguE01*3;IN(fBdkzAH5_M%#XqGl;cI?<;hjT_`2$LdOTd<KYq;AP9J=wdz3(8GX9d+$!J+^tAr$4~H4=W&CIhX1pia8VEJw=Js)gO&tSp)$XT7B3F@xFmhOQe}V2G2a)Nnv~I+Ww@)msu4q%&3aSBwEZ9B3_9*%?%t!uMC&syaKj>q9&4D0ZMgMZZxRw{c>kNYGxQ)Mk0I(H(1)jRZgn*{<+P_unMXnpT1Xbnl3g^Lc;~kAe7fbggk{GHgGH&vA!HTI!TdOY|AxW4T?oRSU5YLpcX4rJgv}EAdze%yVLl}%jANkoij3UR+8_m72Nr!MJ4K_cK}03|BbuV5xw~og;9!A-?%4lrdUg_WfhG_{={#Ziwn0LzNOZZhiCFsuy;FduU(2oB6HL=$>MC<5<`LH+WG^@fR7uOq&CW(YCELkL(~nX_GG9@nMF<|o4s$MI0~p6$GSbw=;pr&zi$iQ~XV`qqgpHY0tFQ(398tZH=<gVWx-j^3tf2D+GWF1&??Jt_VTu6VTME_3XUozS|BiD&q);z1w)F>9{icxR7YR-kq5dQF#4Gbe4j6~1&`6D49ZT%Gj9UWaq;c8Sy~yxR5V(M+ROl}T4OT8r(`ilt7BsvW|4r9<b0nHmyY-8&@sCyYithz|3>qvWm@eg%z8X{V@y3RQ!hmC0yeH-*5etFRYJ)atrCGHsqub8o(|+a`#9+!^or|OH$vUx{ubWFnSkwMr5to*WBfne@##t#CVyTwVT>B&CFy>%d>OKWveZmWVSx)|5%OsYAmq+!(Cu6HuJ7BZA>=OYuX36>$?o;7&ziSTLxL2@KAe<qHZ!a}xt14j%6}>s9*jbtH4d4-eF8(g<6A&7rn<fY=4i|4~f5lI8o4q(^KPZ1Wi5Y#SKCz*IqMoh5{^J5pt6M}x-)<9*7~;i8`9YW_3@7-Dsx<Y3^<q7yAU$GfF!qX0`b&&Z?sUPT1AwljML6_HwOPyEgRrY1%SNJCqFN=H2FF?>56Phn#2l;ZS_=2Ui5JGkrkmh8PQm0Fi)%m_nD!%r3rU%tL8B2NhN!hWh-<N2h>$4@M5tqf#|WT^eN;@A++F+_1QR>4fuKJB*q<jU#j8AtgeGE!G(u4_v*b7x`L7dxb}OIWnI5Pb{+_M<&e`2;@)k`DaPMIJvRx$94dQ6H*A_6#TgC<j$<s%vQC+HN!LEBaQpA$Ui+c{!;8L`#>9jR7<=Z#^H1Zzozzy=Y7HL^`lp8j{QiBYRd-|}jX1l@FH1ZyI2bt$mw0|dqLyJkM{sUVS1E^B;H#U?*ct`9?ss5q41{=mNOIOmi8WDeIO=~z^%>Qr5-rG`Iz_0dC7l1cGW>(M3T`fe&LuD+jKiZ^wW=));pO^^$wJx;sx)+K>*CdYJ|4NJet;PrMYjmeE8<2hSk?VaQGv;*~l5FK2Y-l>qeX?&0yT$c{-YC@N7U?l|m?-^^))zLbNYxt@mY)ignp{!(1KWe8DBEf{D(>T3-EEW0in$T2fqTfB4kv!mc!pZ5*ZY~}+-IB|cM+Wx(pZ4ub-Dfvgrywh+_P|j@}6*?pSL7A(Ed)FwTIu`(XI5WXVHS-4nG=0DlB|))FlQ~55jvUFQYt$2zV>2*ishCa|gN7-2Fd8mu(LMKYr^Hwt&T$wEySxF>fafn%W{@#ImjQnM9%Z3Tzw=r&{TIq9Y#;d}vP6(>()Z!sV7FdQKx3C3p$cO`ihMVL1^lAO{czC$7VMieMV5e8Nq~GeGKDWf>H!W%buw;z7G%^?eY2Jj9;2F-?%Wx0c1N--}QIh;Bt4|8HCZ=75gvCZ-OcBKa|o@WP8RBjmv=Y%FwilGz#Tc*;1uQy{$(rT13EpumU`+V)Mlz<oX2jO?I-1MQ#27VW861n|Mz$@#xNr}ee;rlME~{BV{a7%!^*Q5iy0%{2gF2)%Ke0qQ~MvNDa36hsDUgGlrv1Qe3IYEnuuFX585Sq*jMZVRwVE%sKQ$|zTK&=bU|oKTAt2t7v7Zvn8)F1?-7FGCgHr5rw9gEXa?v7&Ir=d`~=7srSZC<;k}e0NvA+Yro`#u#v$M}g?CRp=~g&9y*?18smgaQ{(MAG-jS8BvC_=RH9*_@3X44wUE^PKKT~cf$)s#QAsVqKFqFI7&&eC3mJhxA&U`1~JKOH5$~td%JxjDUI>^;<js`=I&ok<#Y@p42&xa>!P_)laB>$IH!B>oaWi;k4{NQt;dnba4X)7Jx!pq3{$BQ>Xvk<mf~KWo*PMJsdg%tSnl+&^h}xhb3t<5){VwTtHzw`;#FZuIa%i6f5U#1bZp*Gl|d3sy=HAQz!K{ewE+AsAu@289xEhCWVEw(Q0B9H3#$R9pF{wGJlom-Q{P{AtM*=?+Ku7v5<WbS!4U2M4)O(oJ52fY;g~JhO(^OXa;^<U?9}x5ak2dRCxD6F<*coaU5d2|vjeB66IS-+2+UD&B$R}+jzZe1hb#4yPf=ZfH6rLG`H`?7CTZJK5Z9OIr^@+<nI-#Mq)7aS7jq7|tMG3tpkKOdz;Fs5w69__TL&hO;05TwAQOZHd?frbP8R(7PZIXir7JTSeI8bE<Kq7XuT07;8ka5DkL|=MV33i4T~4FS^DV^0(N!#i1bh+u`v<#vOAj0v9fA*?E_J8Qx#N9O+j@P`gp%(Tom)tMX%sx<l?I!G&q?A+i|s?OF~WTF;z|J67#UbI?66T+5E_zKmUN0zz^apZD@I&Oan2)9Tul+%o-jJlW5h(cf*y;#Arge_Ix&)UwnpSqVHvwzvq(m$gSG;X#2N7AfxOT-C6PeZ@)rftxegIPL=S8dL-&172I{~QzE$8Cx)nw%VXyU)w~9!Z{l!K~aW-#8!C=MUlX0(N3s_m!>in(QUq*<U<$PpMYySCk)illUdQ7QMlL2~`HzSZldH9WqTP2$~`k`~6%C-{$!VFlXKfx{%ob*fOY=Z=*T-gzGe#c{?2lDx+8D2MFW}o%SG(R|LERqs6xK-od$&h`}CcwXDjnNp!S6La`aj^npImZ1Ga~Ve(;<R(Q@_j5DzhGo#Y-DE|C~pJFqf9pf^dBTq^E-!Zl}3ACniMMO6a*s;d-{UW36Zn}bP(ENM&cV5FBpo=O(i=+LW8k0_;Olr!#-p;iUu@s^^8q7{gRP<iaJe{XEn@6zETke3_r`+>-J@X$N7c9-*LE9>ksSPOcdwc67!UCeW(qqO_e1&S9nz>LicjQDT#+s>2#lzFY{E40wqV?fGN1cfi0GCZOEt<RS~9q&H+llxqLJP6>*V=)!23f8=j6YGzSrX!BHP;(T%<MQd;s_anxcJLRPO{&e*q7fHuM2_Y9K((&5BTwRTlere(5uMmY$8pOQX_Z9uI!R>Gdk(>9sDq4OY}3-@D&lh}?Zo1MBsvGz?Hy@4n8RY&><^Vu^{A)WU>Ykgz&1=JBOd6(-5z!w5A?=y8YJ3w5c5V|&NW(9&(!chd;^Rg;wNKBe3-^snqd)zLi<uR)y<j&;@1Z4BTolVK6`bt&9`*~ctUmu2V0gf&6RrlRz3ynY`hyas|NS8!z6;ZAk5U?o_Jk&#ziMznNztairN5RKgiv=G1@hZR{J;t{ZE~7f~slX(AoM!HJni!wKdC>dXS1vR0WRIH5-;(4gofiOQ?P-Lia&VWt(gpsv#Cg7!!P3VzOD2ekf;0*UQB?p`oZzW+p+gYG`5oN4Hyzrl&)Mw5rnq&Fv;$F7<4n~(v)Oq%d2uXnj+q`r^HLwxbIb@RSC+4|*C84NOePW&ol3mTua_~+`fE3npQAnbZC|%3eYlzw*^)IuQ($DOWI!5Rpy58NrFQ(}8gll*+Pu+@^KBiI8j+MF{-}WWRh<xYmOm_9nuAnDns)6}d3SXys`8(LK6r(3GD0@fO)uc$y<QEpHzU?n+HIM@No1_82T&wn$~$Av$+oXsyHx2dz?T%F>;dh6Id@gcKKH(`oxn>d(YYwXk6x|Zak+uQj=bqRNCF_~BtO%Og0f%DQkg8nPk$KTBW!^o)r5z^lPOM7@HUL?wC9RX<9}HK2STno=1R#SzcGnkDQ?8)ghDzeCH87(H$B^`6687%Nj7cRi>B9X3;?7nvlyy|IO#G|!<G+<Sp*-$k@}Fn(P&^zWGCXjPW{C!X6hvhqDWK2)5tnb83p9&?kF^{g95+i;BMgSj}omCW<=*zlPxD@zxQ?4A|pMlhvaZ|mT);c(z;ahOV=C;$RArnL!p^a+bqW&l_NL7!#85D{A(kzIzo2tg0f!!C|qoHckftG2wVuO>ej2JR)dxPYHqmcnE<W|)sttI9bt~f1<KAs<=|h*V9(9>?i_Cs=rOa+g@ABI=`=;4=z(eI2}Lv$=nL~T3O$G6l-dyO5X6H;a#HPm7aP}8|CbYlVu^F26S8D@qF&!XnNc719rq((__F(^i}aVh#~nmld&z<_L@z&8={Y}YBq5@twK;V8!2}3nvOl?1Og=uaH;^?Rl&x`|uBww13%Telkn}+fAghEiFxwW#i@IFhca|BG%1FY1qAQe4G6q4)>3=)C1l}I67C3WRow;MaT~^yOT8J!8HQih`;Cw+ufomT6!~4X4>zV3(d>z>YvM`(m>QBw@YVi!(0IPZWXC30PFFc6=^^zs9IVVEmDwDP}lTJ?jdP>H|kwAQMXcKJ-gFf|O$n9DhMCOrI8&!c6Azh3#CmF&RZ8_x@1+Lc!#4Tt6dF2Eem^&#MiT<ZDT|lk~t~c68*Sw+IoApY50q$Kvru-NxBD=bh6xfNqXwZkP+At*({VZG8O==epK6c+pXp4;~;ow&M5Je7D`UEzjK|)nrci!6M13r=XyH@IYmGleU;uK}1wKm*~J*-!p07kX9=bXWB<_1y1rAnwaF1Ot#$_z@AuSL}@dX!>x!0ON&pc3k!M}W{96gn)-GI#hp1|swM!J7VwZcQ_=HHo1KIpiLr0L7j(?=qg1KlKKDJqc8_q=qq5i1;)#cuoAtdz19#XbW7as<zjkQx%NO4M1t>tgqM<J2MwzQD@8OK^;#B0UnHVlu$<M1@@aiC~v7MkKkD1-7C)7a|uEzdizEBMzuy%4|G2o+h(RaE5O0pptj{otl3Y2U9t*D-VIF+-EMHgvYGU&RcZB2gLGB0223+WFM{Ef9`RKp6pfdLqY`!yplhd*qn=Sjkao-~LG|ScxCWMn3M3!L5{i=1lob+(0ANj3c!Wh_ejal7BIzZy-0HGTN%PMS3S!P<2b)OS;i<u}G5pW<)|MH($oR|28T6F_Pj)-0B)rhupQA@zDPcC?WG(A%84n-|CNtD7moR#ovt%<G##9`<j^H3waT^{F{!rs(Ba)r%&7W3?Gi;!k&ikWLL1B71LX_&m(-;^0xt&zk4exnk8AtV8=jrYB{+dH=-#?9>rR~rXsNI1K22t~e(msleYi#yTSv5?W#-YEn8d`#H1FaACgDiZF;`A*76|NcLV1f~grC%=_rVbnA*GY|m1sqLyPsN!D9lHRMw(f+4LB786n1l%^zm2JN!YP+(IJW5xwBMOuR1A45m}RX60NHg&!PTk4JUayoL{PFg2-h$VdlM_y+RRDX_OaCAf`6|SgD}EpIqy;CBN>CE2K0TYf&MFuAwATzW)C*_!ExN^qd-r*I9=4r*bXKo)wh9@%7uM@(dRw3<ZR}=P?(ZDfxpT$n4B=e%k5mci-8u}qRLAD3+;4vZQ@lu9UxGY>wJ4`Jk1nHq6tA4J+WTPHf&ol03N4&!eLyrmLDL&U{in=1|yJGmh8jOm7#Tzy~Gjf=xO0>qNf=`v_^P(%tCnK)+>kFM^~Q>W|+v^NlFQmR(ncE8=FH#@VQ*?+9EWHp3_H~335j>7PRY%+tx8EQh0Z5fyI?w@V|xq?J@Ent&(<zAX?nadQMr5V<fq^V2cgAUW!hZMOG6}Wp0(p9V9sEVlXiy_y=c80Q5U2xLIJI%Gan_5u&gZ)Y2FLv{s`}|Fi2~!+e_)WzMtG(Tr&!)NE94^|kZ%UrsQC9G;<TpuOvXP8bL+(FH?tY89ufwa#d;*%AasFWmu=L2`LZMOrj37%d4c>|Y^adm+3jOjy^vhSRnBLRVn+!v}ZDYhtr9Js+89E`A_+&8d6>Ej7&=5U>v>Nyz06OwAxTf>7HgJRV@;p#6NfPQ_;w2Bdtj(K+EYNNV+3eM)agcAx8N0AG4jy)O_>oK@*~;R#a;YoT=@<&9J86s6S1iL5{p?Bk4KJ4uwSdcYrl4+ipurIt`6G^H>emVj>kN#2J2$2j)CTP~$)={82JmOJ6K$sOOQtFn9Qk4u*_02aJDOmi>VS+1xOZzb}=1T3)x<~JNz7y|JPy2t_uTvo}QNY)`E@q93b05j1!{*fhkdfl2RX|83}lDvN_-18WWWsOZn!y&R>P{WZhjLrP3QJY8Tblhxm1D&Nt+db)R<C3p`jVE5_C;5u#1vDQCY2?lHuJ$z*scat3M%H<%rm~v{O5FL8AdJE|wt#-JZcZIJ`fC-K1(8-mbtfHU+Y0`Xp?FyZ>ib4%0@23P#svgj&p=`^%Oe72>}w;Fr3gCVkuSOQa(Q6su%_Spc8PK|U5cOsNl<h%CKLKutU~+A%VZcj$)9Yo^O!yeiecdnz?p?=$Zg9VQW6ItPi3EJJ;wqn2&=Pfcq4>-aunQ(c|JGiU`1vDtIRR8;kj8`;9f*Ngd5JeMlcpfI@R5wS}M!v=#By(z0pe^<&$06r>>@BaHU+CcOBi-^q7wTat)&4&gE431c-mdY^VH{^CM%`UcS$=pMW|<Xr@H<nCQl!M&NjQTp0U-3T};}fx8O$Zz3h~nf|*+lAp;RCUhTX8k7z|`Ct^#Z4|dFl~YFt&ryeKN_4#+%@M6p0@@k-g4PD=oj9->`Z#>3>B9107li{z_8N-K7^Y&4E)-(k0eJa>vaXW@_Za`y9dhi*C8P7{tqbKxG+W%Dz}Fs^vQKE>ehYSNjqI9%^Y*r|$el(N`S?mfP@e|?%FpWtL{Q99+-WTbA@~8K7~65ID;LkQ>lV})4jb><HY4W~9soW{*x}u14DOq5(jHv&&mNpO;`GRf@eH`|bm*ThwmaL5T_s?!N9n{d;!e;X6bK(|A~ZY9jOh2sE@C7UF14_*AyRsm9ZvI4Czrt-`J?mN)(~-su^^l|Zzuv;h1V3@jp~J0(WnXyM<Y}bUb}{>PU8>T`=^JFj9UQ10^uV`*7eK_K>?2wRP~TSc&Uyhq9zsnX(r2$(#*yVg3dP~<ftEy1sd*lVEZROPol(p3JX7Z(?GAujJDrHx%v5W_M=ei^8~CHQaQqsEY>s?f6`a1^Mw<#v_R9ZD=O|PDQ_e!;{!GtTM(@FGoag6GY$JJ*SaF^vV`qpWrHt4jU34z3%qiT@q#=BTn8G`n*-!5!=lgt*7Y1@bs`LI*9>TN&U3Dv7z@E7E`@YP7&iYob3ioQFw<riU-rI_{zs*mxLebV;Gvwr{aPJ)-$?aqDJf$WjZlUJ4$K`O=s88-{7I2X9k^%KqAxcVY7-ra;)8yCJ&2X39H*HV$-kqP*f_Rvysjj_?2Z)Tae#<0c&FUDxLN==QPV9gM^k(&fj-faXhHcX5k5y`lu>1Tbxon1?<OH25@=1z0~&42ZM@0>me5M}_K#P)kD=;^35BdFSmzMEGsZ+VrR)kiI7rBq9+#bYAk<dOGR)yZ@hf0#?Nr4VSTlT+bR}WuEoKeKzR7zS5UNLIrr4@6^p|7_F(IRq&D4p<@}5V{g78UGHgF+!u)Xe~d*7=>vz<_6Cx+*K-xYnN(W+*B)U%u0gqSGunZN*5jCz1WJVZ?DHWV}#nu`U9(u*9@>BojRRh=U4emkVA_=`{h3p%qp8X%8klDljCp0K`Gv}i|kQUJKGx%-A0mOHhS8e7av`*|Prgmg7D$ia2c2>!$Q&1QE>9xQ*D0So74J%7k?!B0T>5F3}dacCDpv1ZgIImJl(*EJU?<RE447$Ls6&Q1oXmwvzl87Al&1O@ZsX*#r}8VcB|v`sVJm2loc>Dy?WHe@H>`503uYloEg63(a<*0TEJncdFjY`9;BvGPkiERQ1kX>9Q`#KayokOsD-pjkt>Wa63+UoEjihK&^H?hc5-z_aG-4^u9R{God6<c<IFSpb9vW2g7!d)b}ocdcE5wMX><#;~zp)B$=Kt%ASO-md7JoqZzC=JXt@b*C%6?eL`9)-%BY>h2FROZkkyrZ=1!$CPxt*^MI{O6H#lqvb~oWl>059Tk08SMi|9cy2;5X3o7r8+LEBAD<p}02Ub!6XT3`{cRdHx*C!AUFMtZ!Wa{HGR{4*8kpqM3+3{5nZ&3?nL`*vH)L1glouV-=%beM-;PBQLNc$`eOOec;HUZX^yar`73CF<nhGr`D8qD`SLWd?CfETIK`KQBRt|p{J(WE;d5UnxU<Av&r5xp)caKLlJ6dzuN+}aTi`BZq9vx07qRzy(fAteX);bovY^6eWmz>#-TA=449z1LL{vH7A%FHXFH=Sn0UJ)YM%X%JXJxL!>zRt{4mlxnOlBIa}M~YqRW`iu0ytLZh6al3zvg)+gf-8Ea8LraV52p{iB<PmpFFsiI#(uA5ZaP`NTf`q+S<T7}H%qXCg~xyF>Td*s#d^t;C(@X1YRsOO#ZU}%k78$c-&Fhi*Ync^-T7reJ;v>@!FeOE^mWawhOSarB(7lmUNdInM%y<F%riYOz$8dOCcfFNdrD!i<T-5gXSEI6M|p#eicHTam_6VmXvGv`MJT^ZZt!XN>8OWzdCq>R<NKU;mZw4fA)nAFHIw-(x!{8yweMTQP8z92F$h1rmSl{Ey^k9})nNG1IH^?Tek$azi78TOy_=#0g<TEi2FgX7;3GC3U=_}TfTTR#i56=PY2Es3U^keGO$u5gr3j&km4LPnxY~4?nYyq^jTrR}B<Vr?$DolQl^@hpjRll{(%pkjRz!aNGY^g3^KvW9XmkcEgu{t08O!t@dBv3@p6GL7hAx>K)zSRvM?V4VP9-M(3uFb@iPGL`V3nFER;R-0EAYTHgIswcLZXLNzYvG^2y~l|-5C-j9SHz5=Vm2zBI%Kp{RfDxMq*|dWTwNtf24&G85jijPr4cdx4gH8B-1{rz;==52VA|S;Lxj%<aEy(Ao*2VnQ_?#EZ%W-|Kh8jLlYuc!Q?-merlNdyR(MY#Tww)i;i5%yrP}bZ_c6qVkARx=y`UEeqM4ml($lIKv9)6h+a1|`jX34vz@hPEW3|YP=2L`N>|-A^lNCs<o6}LPMr0K^5#&A=swjwZo!g~yFvo{^#@5^3HBF5u5GQ8jG*|XR&*nad?J+Mt(>6*p2<roox5PptRr!lEsv7h61mu~OC*(BhM(2Ec;qK*JV=4b@?@Kk);~amdEzq)8L{Lan~(_qm}2qqy*e~*jMGc)gv4f`vc%~V5mi}wH43=%I(k|C)qS1Zg_}#0^1sr=sQrXQGFS%a*k@+GeeJ7Mz5YqYA|kPqxl26T=Klyj6j#9tXJZTS^M@RbL4>EHhUo3TNGX5~IDV)3FRm0tae*k$(F>P=q$4`g!8+N_7mwwVI84OCW(ubw4+nA5HPAVQyA5dYOM*jls9hL4qd(}-ykUDK`VhW)Ml!Qr#>?{y_&zEMpQxk+%S`jkgcT~M_83+wSpH+<SHhjkP-`9)D=xiB$(y^?`^@7|bdsBL9UAVIe~WOpegh}n_^omXsYnaKu5VzvdSbtgXU^Iql?p6jrt^WPXsWb-f(K~J6mI1qGgk2+m^9Al*rbdN1M@SP5g(aUoA?=6A6}S*Pz*(nD}-XC!FXI;B=Dkf6dFAOdl3)_<iT_#20fy0LGu?F^N9C9iThPFoF*KvTg6tT8gD3HzF0_H%NJeo!f)d4y-qJquFln>eG2j%PLVp_nU|-W?aB_oy1Q96!mNypr>5RfMnoQ?zQ8ul6v2t-@rA@2k+9>*%?FCm_vzO9bCss?z%W^Dl9DUCsf~>z>aL+j?K~1OsXMWnO)OK2fCSA~;1z<cCbQRY&%qMBpXPx9FrALj05-vPveKy+!Xt|ie{wUf;QgT-Imq$X#(}t-MQ}mGU92I6UJ%#(^$Y@(NNlrBV{>{YVowFx*L2u^Fi^939z;`-klBn~_hE!g6JDKDhwW2%lyMWjGc{ztlL;=nCg6vpMd8y)G^zgdDAjrk)=UmNYB2QDt3~JehnGDZ8ve-e-11<^I4j8MvT{Qnmun}@i;<#8!7!^yw1hi__-(?DMf6tm#+TM_fL5_vth%q`B?ot72?y|i7eGi7dJ2^DaZIzO5&ov`TJd4njoq>(=9{{3f#HRkwexbp;(H+-D3My>?ME=9r}U_n7{S@>h|-rD$F<ZDW$V?XMvx67&l0DDKC^5vKYS4ebTmyWOhE!45OhV7JMSqh!R)246R1X%r9#Ee=o}#<R1ORK!M9z?Hg({!`Ab2_S<uL)1|h$cUNgw>oRB}00}Ik*+&LQ^n?sk3>`6U~0_>Tu{`TKOJaUsmt}_a5CXBr(Csu$L^4s>a)YYi<3+;Si4UP*E55o$>#gdfR^}A#jt@eS~s$@t8$>JHpMSdG|H-kr?lR;&m9CWX!hRv3%L7%_ToH1MIow1dV>MTc@ZxF1O&Fa!X*(EKlNyt_i@D+TuKv(95%grG16A@fP`lQAFAZev-p~0S+x2iOR4cZk(-+2i6$!xAEf<RpcHcX@nQV?(y!T7IkNPCGe3z*Gq6WJ`s{^a^nI~>=GoDHhLa|+EtHV1sw1{)J0yZ6+srAXw*_$E>0K18*m6j0#1n;kVw7TOg69(E3%ktA6GS_g5Uo(y@QH&*SdTv>^%-g3shGKE&6h;x&xXhP#=DYL|`1vf3}74yMqQD&Bfp+ICZT2x^PCvX6!J9r;ZJD$e*uO4ndyZwjsiL|x&AjJ#@qO=v@N)qZ`PD~{R+P8<PE>kV}lBMDwKQS_3H-bYb6g`_h1@~u~D^sW>XA}uW3fF6II!xO*q6*K$({^TA07gr7Sv2u4dKxXnDu*Kexd}5-Hl>SnTFg8)fk=0(z9(@+nA12oMOgAmF>T5bn3V-fZ}t@ruJ^%3Wg9e;3ttE_z={X?cxAl;1l2yqQN{2k)guY6EB*~q(C3PcgYQp}0xeDRrjMdM6m31iD%V}!p+cU-ktk%)P_*L`a7UEOGC0KaWh+c0+N~)kpM0JqXR6mf7~ANWzKeliCXT<m*a3!kp~I0NCLhVmK3uvCPVj;Tf$OQWxbXNGWp~OAF73E*XP%SFaHf5r&SV`#@RZ#JjFCZzw|7?)Z$I%px-8pARvukW=rD0d2_SF+y>nV;G%8?T`$^#TuO#up|JQ#lQDAC*30N6?r9F}Bvs%2PozQ)yVfzJ4odUGF;3SfrxpYMvM!|Z(b9+e!u!}QyYPS3pW2B6GZeXinz(fDWB(Asr&7Dw@sijV(>gJWO#IJR3u}qDDvrEO$PR0(0G%=P^ab5U%`-MIy(M!K8$=p4I7iff+8}LV$oLdHxmWxL@&`1f8>*y8{rAk$O7HIA~AgiWV2j8k&F)8<SLGWBZ?hJjKMvv5%+Y0d8od-e%doZvHIQ=`sOgA^6cXH9LE;^*)Av^j3+aX6*8JArOzGM{XR=eDIkwiwf7!H-P@spp&6q@JMtL^R3D<ngk#qcVp?_j!z2RR(g-cXdj;f4t6Mj+f#ruaUX#CV&v&fKH>H$5Odi?A`{CMzHshlfFIc@Xq1VWfi6Zni<nL!oOhrVZYYM_`kD_@_hhVb_s<#Vv$Ge_s^~XE}TMN7UXJJPN_VVX^|v{Xf$7Oc9T9nh1>SQjM|-6yd$e8(f{6q`GCCoSW0OK88Au0o}|Vdk=d7u>jBJy$pk|AVRsVcF`64Vz-jtclU;sn@Q>{x2HCIFygTv6XmXblhp*;Llc)C&KnxTWz04$(zjHWRru25d$IQ4BuL1MEL6%MYUz&jLdCa?*&&a!nuW-BLd-|Em#>+@CIb$ZIJt@XJ-T`!3Rj~a@fmrlUO`kV3faz@VEAyY&&4N3q2`VOTE_t+L#71{;U}+@Oq{y^!;v*Pcz|d4U>F|E58nF0*mGc5C`EDwR1EdVPo>DxFI8r}9n9j|Kluu7QY)tgMyBUf=S8|}r7+Vtuvq@jWq`APuuz0}p#nh2Hk3YEBBO9c!UjH6PCMMWX-w(ZQ2z$a!UBVe-lz0P`7DrzC$<<+?|i`RB~-$*dE(DKM4lGzcX$s&)0c)=^iT9`2o<Z|3dG~6LOB~skRZ)8afISciJo2iFzK5`y-Yo2#|_(aYnVI25%iA#UkvSmvf64Yy~6r*395FMS@$ywXhL;Cjzkelh-K?pc4Ujdr#5{=eVv!ehnmN)%U7d+%_CMI_1G|rbJ{FysWHP9K}p*qp0x9E4;Y{t=TBnrt-U-cc9eLJgmryNjiZ0b=)b!qa<2k-smA@o>C1w#=yv5Qp!uOyuLanu0azj-te}Yj5ahjJO&@952Ak}t7=kbtEa8;jl>9T-ogX{UL2&gAP9FiiQ#@pD;PG{*8TM&x8w%3q+P)EPXGa+@Zxy{Lhw}BfxA)2`0lB&;Doit>s@o0MWE5qCE;<6`+CmVzcmBDUaOTeYCzeJ}5^2<17TRcTcX*n>#&-J+_8<_0VYgZQTt<VezI8UE6W^YYe?vY9^4(<RYdVBo5EAK$Y>1%QZD_;_r74<r7JXmZNE-XzBX!s=v~i*GcgdK<wH%1P=j>~j@7$$RaLS(J?W3MnWPBlHR6aR<BaKSE$A|SO-#I@~Tz`+N2$W-P0VywpCw0RrP@w512MgN=4Jx^=H+vKpk@5ctntl`tCRS?aiH`zNq&r%|X);`)$<rnqUjV?0(~_AZ9MziF_xDWs%x4c;pdLyeogf;k4muHvGiGZW=7W;Za*&!coSH#PQvA&Aw4YcDJFq$yJ04wh7@LRxKF<;yXp)9ZG9W<a%QBm}TaY^4My-KU94O<UQDS#|DEGIdD(Gv8=ZcY?EtI>vjJ7UI1l|%uY#woju^y4sbC=Qcz?cIFJBkGtBS3{G@eY;EkxF*Uy%*PLemn73g8-ygGA2l{q+RvT3(B)f$OXf(xShVI8P?|Co2O2d&@k{jH{(POBaDwOc=9_VRa_{N<yC_722V*DLvjE~*G>h=APaB+L)Fjxd9JC|MZ;}2f3@9+Y)dd=5{3=qRrE;L2sN*+uYit;LN#pk5xV2wbyzh#8ou)99&kK?jF+{jf*$P;P4^TYV%$aLcMwp<4ep?RtJy@%tPhSTTMw1!&^b<3%zXdvxNm~P+!)mt;o4&9`FqxKgnQO<k6QC!^C_+XjRO3YaO!h1>ao-~PDs06H(1g0W*aGiw^xA>?cV1p0}F&OJ!>+=k}~~Qz>}PswkG5a5&;H!R|nVjq?d^0@r=9a3WaLI)-UI4Cwl9+dwe<V-TzkQZM69WWiExg7i~jVc==<gYrobkY3U^1V--izVZW&2_MI$UrSaN|(*C4}<u`Z?o{vOU1>Z`hXaP=QtP%{A(<lEv|5+|7B%X{E_>^+YUD|H5X3KDGFo5>+v!)@=cdyXZD)B}V{<sI2T%llP4OovP(1z)se&H9CgelulaPe+mjINc^rZA(VMDqv7BLd?#ru_k+qut75>tT8fzfp`#OwyxMQoXsmU*q|IS_~WbJh-7E!NVlAgR}4XvJcL^X<#@2mf-ZKjgL|OY(Z}+Ovd1ocp$G>!T%#qU#7RYE`uu9KSIgoR(;F(Yo!y!9G+vK&hy_;bGS3^ingqaP00joU)w?|M7^=Et(`FHkbBSs4#KFlXF~4(gHFj>!VN<I^au?C!%tQg94{Ns_G3s3auFS1yGax>fjnO_hQs6l-9w1xE|JDA%mRX#*^xE{2fDQvUkeoXQg(~ot&rLuz+F%l)Nj~w<2W$uQL3u+5(5OpK}5x2uggeDTtK$1;00T!cYIu+8~#M<zs5}{;dzHtZ2Yuf)R%svY;)J6>ac$9PY4zVWB~3Iai=&8vD`3l6C%P#1r^HvJ>-Zv@L=AuRa;({ypygCQ_zMX5i<rk9qEvd6byT^&)g=Ul4!0<Ld9IJ71q|e!dS1QLYNIlLR2+$sp5zigS3E2oEy^o%RXd;9Qr}_L=VHS>Y5}=v&}K|19)tH8HD0=;7sP@^;@Zi3}ZjTcchrVy#a!|9l*xW18v4DE*?l+ABb<<U3ccHrmz(;P1O@~mS>B*9ZN?^0$XL{3kxAQ5kk}bBpho(rDUlsQccc2Exw=1@B$9DF`Av~0D`6@GhFHsQHeOjsh!~GV7z8Q#VdpBrDoJL%N!9tL3D=LMy3qz$sPHCYKbZZp|)TS2OX}lwD@z1FN47<X~DL^W`tsn!D==ylmRkP*tKzU>eJ|@gkcz^m4RyYQXlTtkzxYUEaB&z#T7|HnwnG_ByY~)*=t|!GTHtIH@~b74F#4ytihs>;@sd1?^;^T@IZp>9)PxBph?d*YuEDP!*`~dSD+k*qCtbS&lI7+sw#F^syb)YfVWKeAncXgMz$jS6ub25UAhY2t_tKrqimqLVv5TjtbiB$HaZ|HMFUIKA&gC!Yi`V>mv2eJ99PJ6;&a5-UuZV+dhkPHj6<GFH|@|<U0dAjhoxpOwy$&~j@SKWLDtE_yAx*tRBD<tavz!EF9HjrA4keT_$@Ai#L^)Lh?Z39N9f9?yiS|e|K#JkzNi&|WQ)s54oxEs0;0DXeN8MjTq6!Rxh<hB9lP=!kRVKBWnwI_G=pP50YbrPcqK!mD?xK*F8~2p_3wZZ`O5*E>6U*YfARnlmJjMqYRU_!*f|oJYHBE54;0A|QA;WgjV_g}gZHzIQ+DxG#rDkYmy-QJeh^@kQ*#1~nuBV~aTIOB_h})PrNqRkMiz$af&$eJ+PF9W67;Il!*)7EL8PvyHOqmQ9Yl=Hq^%HhO%|knY53h)gQHci;vWYh4JQm8T{`<Q)Fq5C`#eL=rsg?797+Z88JPdEwg;b+eZCj|O+%MO`UxeCXUlMzMF>HA6W*6SiQiLDB!`2NPajWnoJ6~yOzQ}pKexD>jEFyWijgqzbA-rLr%HNmRCnraCCh%s4n6v!y}o1hp*%TMR>K`2c*O472pGL1=MGVPCsCJ_7d6`VbvFAOF>C%dG`Pjpi5%l0I4zV&#lU*3?)MRQ!@m|Ch)JSQiPHb;{%`iI{zu;ENNDc1^&bY~CA?Wshd#s!Iy7$SIMrHNm)^T)U_sG>k8i${JB0b0_;MvCsh#FpMQ{zSes&weK34oi48JQtR_u3R3JZCm>MjyoEWhMFyN^t)P$|l=u;<!UT%XVmvx1uF9lb%05XgVmr)~P{v`ajg^(mFy|Epg#s8-@dl?MfrH9v0Rea<X@Ai>fWkd%sUVs5I}+F<SEc)CCTbTzLSFZ=Wxxc|Tn!Qkz(b;gOR;!=rI0j`J=VF!-BiF5+SmMBO3%%iFh$vp6{pgqu|9$=?cPD*|8AJpPWx)Gz*gY;N6RT&+`AEsmcXQlYx{0cZsY(W~wV&X9wVQWcpkz>_;w_ZrOZqdkKBu-V$6Avo&2=$V+E>H!If-Zfq7SOF8`eS^p{^rQ~(d54DfNpPkHwT38R!P8j&aDCcTlD*giOfQ;x=iT85!&dHR$6pf+6d>c%6h48Zu4$#@AAaaI_u7qkNP%Sj0-`Ux=nW_r>kPsNFG&LFR`sr0h?tfdR7dZdL<>ClF%Yx#o0Bu(dYb9{>>*7gnp`W0O=H=_4W>D7H-ap$v}^dIN5sFV}mF%)W()enk7Q<sWs1TI3TH?YybJ&9j3+3<X<?5A6eJ{Y6HW^a9ydJWDU5F7i^9-fm>ZUyqv)hrcf@fU9|D}PpEBXAYAl7_MTlCl<3Fi3jhfg0e_75G0%I%ku|gngv$YIs?D|5LyWwy$OF{m8j-(_*eN;~3vQ8pP4P4+B!fJhe(C~5{U`e`1W~99f|Qfr7hrHlS(O@sNe^1>BW(0?FE^cXr3xl>*YjPPTU#CGlyxha{u7tL@X&lhv|EvW&}P|r5tC$G3=Kf2)*Pns{49)0W8ehFG<t(4WSc`EjT_fK0T)J+EE7b}Am)Zb1<XJ_6BURC(Fn{YqZWUz6Ux*_F*@0$Zvfu2Z8HqPbprqSEU!mln8y@HosM>Mj3+*3tcN7FW)!uX2eH#|G8cS<o>V+14`PiuJgLg$>v7_yG({6opprAj>x|Y$`NQ3Y#&K+m9hBnn80q>yd%;INocm)Gl!pa5c*pmk7f*ZenNZpAw>K;=_PIxZEKjOInW!B$lwg7cdfOJwfUH@qFhk7QD6s=!svRSz*w}IxkTf5hj?;}0Wf4d+PPZYxBBruVyJLiUQ%>xZjDF7FT8Z!rMZDv01evydecz7>rzT*Gsgwf}cGb=DZegw8VS0q#1e{Mx?^Yrg!~V66ah?SYtZ34IQY&p}WCqQ`7IRaeyOQ!d=Axe3l`{9@s`wHOR4la2zpNTcsSwPLtMqT3)^=dtZ?q<9ZQI91=s7WniW=(8Pu_LoktuY7B#~bre&I#N8-vRRCa*Xq{Rv8+7{82zkq`s}r-wAF^^YN&s~)-+V#`2s!7&;S7$85jGZQhYs{+=X^R3K^L%_Idr0lmEnAMa}k`$(pSQEXm3a1gGKuWcMvizAJ&_sy`Hw~j<s^i8qz;1-HTt!M6@Jx<Fu9<%+8#yE^B9syoV*-wh;_9csE|6WW4C(S99J?jwyDDje0}dprc{5(hq2VSYN43JMh0($tIx0~=P)3}I02P`JK8_CHbxT4m8vLNMLjg3my$yOtS!!UUX8ZO1<AZNu#~0Q&A_a2Czf_b^I*l^tXBa?k6|M#sU}$^8IlD340$6dyDLByjS<i&2BjO2shlM{GrWLg{%BiVzBf)gvZ~uBKU5K{2f|sQB_6<5RI4p;MeZzYR%vXc5rd(|}2&;m0`s3!+@|ke=H4Kd1dq$KaX-7mW(!;54ZNin5Riv+s#Sh+1F$Qyv`_oPpYyxL+3CK#k+;~N{9%18x=6fextC@PjrE>z5kWT>qRn0`Y?c@9<7`MXmp>L@9bSppVT3eJ5#}7*lQph}c17!C&04m}De+eoX(2O4rpwbHeaG9_|RhR{opaE0<Le$3qZyUdp$OCYG30Z-v?5q<*b9Z*dZT^#&7yf-33IlY0f|6CuqLtwO<U|pvAS>bf)3%AC+bejw16v#dmsLv|8Tr&g{{NidSAj)X#}T6lUI^%w*4MD{U~lQ|w?jWt2Th=@6j*FZlv{?10#pG+pCJZYm~_gQj7i6(&a~iqqC&7DIMGqK$6ln44wW4N&jIyVKRJ717eQKr4L3DjSPI!lrNBCESX>5hGW;sK<K{rj$u;MMIW45=i<&FcNkV*mz`bb#5jWfyKLYS;=}_JxYHpck3%MK9l1vdjEV=liv_V*#_vu(8!BZr_2?NR+1)f>M<N6UQPuH@u##~0Soe400YKk!{Z&Sx!$@ZU_ev(=W=xIKd0LnMPLYm*tR=61u$VWO{-L_##)Io2e8!eAT;~z@S!oGnO%q5_~ta<T%F<XXngiZT&2C{#I{p2CgN`gG{XL~k-o9E{;4f34fo6KmQ<|CK1Yh1L$ZJAQY3tEA;X#@a9XsR;t4NHe1oz=cXtJxO9$5`E9VFX(}nYF&Fu>8|@4&3I7GO|9(7yz=x8R5lAB1aGm5M!y&#sveV;RxrM(Ziy(xGhspLSr;~3zAwrlC>Bs8cH-oyu}ssPmf+qY7mk|{}2--@UDuVzMz8#VujmH-}{x(xvEc)nYLq&e~M;&MZB?!T57iuS)`SOpPcc?k;9K_0Dyi+8{4t}#i|$2x#p1HKN5q~elJ!A6f?3#FdB^6X7{?ZC^Rcwr}w#F9B^$E<6VhFdA*YG$0}N42&16RDDvIVMXvevCd(C_!Fr$q&@C<BRG<*iDVVt#VikO-)|MXxb3BahLI*z7{NU&-w)u{Rdd(wMm3S`(UN5R}_kw~5FenO3gX%hs_7%X|HmXtGDfAa?>aGw_j=RiF03bkzIJ#7MyL8`#%L@Y~dEI_9F>a955-j_QYxI@_S~EY%CkZo*&Ay)dAjSl1*3Eh!mL2-E_5T3tNDKZD8dm#Wc>-de$B2SAJfJ=c*LfH`c*sHdLKGD$ghh+y{ES^fMYF!qfmuOrkg)CamKJS|TSNM0&cI8v2wBHN-2<>w?WAaG&lo8gWeg^{k2djsIlRWP(@HR1?!zYTu?T=}K!Zd;+F%Y*F4^~icpm9f!lVQje>eE796dD^D)INOQl&y_UjwgbST7O81M|`Nv|qmNAmFyb48Ko6a2!VACw_karqji}#v^0mMy%nRLm^6Xf+#|)fx917?es7OyHqGZJ6Zd}B#BZ^XiZc0KigmCCfu3{FcZW>WxaMqYePaEa@5#TJaZ4Zs+8RW6ocD%HCOJ4%yq?7>`&k)GZN_XoDiR;15i~i?&3O{e>|hiMt-Xd#akc|^^D2<SZvq$8#6PuFmN<i>wv`(EOUN~(;nBf|C3mQ8!<q*sKddKy0?YExgD*FJaEiESgL)qe}#Zk;k|A2X%I5aYLGN1jsH1S;ZfnH3e7diZHT!E64#ds-_VRUoI()Uoa6yNJt>m3X{}+Ed)XAwG-HZ2ScA7VTt9Nl>ZgJ_f3cXAODkW{{&z$MAAn=>3<NNN@Z{s$RwP>rfBJ#0p7qi*#Y@P{`USUq;*r-K!WfkwHWlApfP>_dnmgFMZ^$5UDFt9Xi*U<CR7%1+PI<>vVtuGv<=w6Wl=Q?LHgOWZp2o@Srhsocf~z(cq@iIn**tf5WED*`RrJNJlHn2|cD%VhSdQ+?<@yI*$tlPfI3%O~m4tnPXDWDB>fOnu1Fi#Bo9<dcH--}o|1)MHcDxNYe7|w+w+UxzwpkI7)8sHIi8O)9JN;0qH!)HudSF7};Q>8Qz!5mf%QtxHCA?i~3=t<J4GnEN7WcDYLl#^?P6<<#%}LNUpVDPX=qftgEZg`K<m5x}oG5{K-V33MSg>lF`|+lCm%qqM7jS&%--DVcfL{MXjt7_9n*eEp;NxqWmmmeE8YuptJYizi-zzLiRWDtYHhq|ofDqjF`K?5Wu|(hdLY#%AHO|N@=_K4p$~T<?DjgOO@pdx`tV>FH#Kg-x1(wM1dRPI~#*UNLR~LUlRsk^AFzjk}01R*bTaG@p`;^9=0#U<jqr_$Ue9NNXETe+gy-ZbWUMyNn+K}0B?0E2~{-rq|_Z+ULZKQ%GG<pK>-Gz#~WRd<8==Xfs2Ias)Hp&}YF0Pd&Q`VQ0;W%t883Hw!jJb9on+YaQ)h&o^35-_)*$NXAa47TNy_v?jiHs55;BVA2>kz5o|HbXA;dJ0f#La-~dLb`MmK@$GI7D9N)l0nv!9G)>Wnz}9jH1*-=QC7lVUa3L)!1F0be_Xf=C$k{0x8Etzi+wxQ6}zQK+fq6DEl?DVHPP6d8CVis{*J!!znQpvxipt=f=5lvTj`db1{LqHg9^ZN(5=v_L!)DKjzE;Y+_rHe{avo_d!u5DG=3W@AxD8o$XbENZ%C!m#F%L`@*^hwt2I6c7|aQTV!9z)ehsNnDyJ1)=5Jk^YJ}uS3lzcOH<60v*Mv7?ykK&=SuJZW81Guz5_q_@IYQmNo<g6PJ&3CHDWF@d!;P?NT__4{lSKezVyVWvC5o6*f=#|YRD0%LP&=nbJqwRg5YoIS4C@AW&v0Tj7x2mU-`)<-GFC<86rqo*wYlszjYY>RE<cYm7^b%BvSinKGfn7jq237#7d`_JXQol04G~}%~ssjvsf5(v4^m1PyJjsQ#eB>3m2Wa9uDZKoO2VFaf#7_%yy`VwvVZOgp!S@hdcUWU%Iqz+@-!Vt<BiL!8qg|MT;dKeYE^{_<{~6Y!8AcF#6kcL@`N_ZT{l`4Nt6knJ%RU;s#%Mrwo8k$j6>!?I=ykt8;3*N?uzr|J$WmZMSg7?k}*}G@_>CL6{d<CT=zBq6TxE-h?PXX^;u*!~qD)L5I(>G(3-ha4QipIB7~}I0=U2dQNM;8c15ac4!u<4>EWdJr$Ax9)<hrfX-1XQN_7^R-YSybm~-EG!G^{t~+~=gKlHJQBMdyMjnoGiAVcqbyLI2J%Zy<lbg@uc|vfqX-D7PIX!)bM@vr1BsK%MvB=j+TflmUaoPgR|AUwiLXfP7-z#Ckb2KZ0&zLvnn1a1aUg=oJU#(dNoSmgqj^9B9Juo8|(PJFMYu<sR@2Wq$b_M;2!;#<VOdBQ#W;U}rur`SaXQFWWnY~L84GnG0I}NCt>+_<I_djQoz54fdH4ok;Gq9o3w12J_*KQ$btT)(FxNp5M7MTVPfKE)~)oKJ!76RhzMbtS3ZTb!A*cF(1N27-Xy30HlrEy&E0itKb;rM%VEK%val3~V3-QLxV?Wh?`&vL}-?1BFiitoBKn|#_aJkG*OkLfg6=uiudp^jRo8##1HS6XI<4Wo*vImo*(ub!XSFS-Jcw!x%Suw`}k_n~TZ04c|2l5RV18_S{%$=pC4>PEYEK6jh@mW9|bR%kDOwg%dyG%=jq3oo?~m;-r&1Fux65Txh(iPF<HB;a$3rPHvXrCm9d%IuH{TX$zL2R+)nCy)eyraw&wiMIt88nGGVQh4jj8KecU>Pt7Ydk`%cpUd^RMEztq(jBj+nPIYpo``&fOZTr67*b@UP_&9g0Y9V3MK_GW_Wm=l(?Ep?6Bs^~(5GgN;e4<yOWks@1}Xi3*6I%$5U`eyHq{*NSqf=~=<5s)(VvESHq)|QJ2WV?V>XT1bc9xOGqu;NLbp|lm~Ex(#ZG%3VM1#N73?b0Yo@C(yhZnWiuFL09H#>fLsX+RPW?=Au8cu7!l<O!E}b)LFVV(u1)SB_veDnZiZ(aVVVzpvRg_zSHCWslBNxK4Lk}S;w-d7e=ckcZW0}lb8-DncDaAW~%F+p&bFyEjlqw+c+2Dc{w5_rPJP4-kIUBn4KDnx*_~G8S)UspgBUY6y$VISM72R*3nN$fwQy3jn;=u`KVm1Ze+C9hYWYwJ#Cf})q`rw~(A%;U6e6e=<sca2CMl5`wD(vc<OYfo4kq+8~nH^8bn|u$o|E9yBmM?h&Yb(mRSr5pWffn>gF*Hh*nBiC%r6vAlY5oaIcvddx-%bcvkIMuRjG{DDt88en4SmtARZI3juR=D2D*jg_SW)pnvodK&FlD$Qg?c<Df<bC%H}a3y)MGMA6v#T0Ozc4=Q*@!C>k9J7j<!q&P0x5UE)$b2WbK=ml`qn4IVI2DDXy1}{(91;NvyVIGlCzn!RYYxnu`z^)DdxF`VjaA>2=no64}SJf&G>j#gP?3xL`T#y-+_VfiN*VI>0U|IBBL0hcvUaYFPWXz1h2xKoFc5f<B{H9ZVB|$EZsr#HIi6EsAFB<F!)%c$<aF5u;pDz02Ia+VNpPWNEzAx#w9bEdXE%Z(B&B{ijolrQveEC>bDqxH>0_Kg83n*PKDode}k{R#o`!P4Bfe$<oSKa{dRq{To`G*30aJ9wgOwlxiR5QNga{R)kOYtpG1zd_w!OACxU(-p`!%QZ;T&MJ3edagg2a2=(({b}P_1wIPL2`T*ve$O)W<R$E7=nV9UR`65P_vfwY2gM|RHncL+ne6HAGFV1OxB^n@_Kz-cQ=tmAVG|jVO^V6q+-6}dWX3Ry{_oS=`+mzhXwOJzrQBkA}yJO}Es=kxu&jK6gO+hVg;xr-f@qZnc4j@xY$v>$~7hkm4Z<Pe5s}$e@K<wd|KR7WsrChSlX*4T(o~JqIJHoFH`yaUYNa7qb-WzKkvpzH+rot^;xNQ=`ev&GG`M78y)v*W!E-vkRO;egLpc*G$N+#sx7t||ooL$GL@1G&g{k(+oTIPoBkD41ols54!JJITk>1}+RE@BP)%4NO$44@v6(FZ}1!7LBj_!+hfw?*#OF01hj+CLv~0$XnY?T8^3prHA(0heIgl?}J09A-3k^ckU9qX3K)oI2~6gFZq<20`rkQrUnUG?h0+tM~OB9p6N5_ez$L0S)oaOjGR(vC>_jDDD@$-q9s0xOiU{g5_lwY}sVLSh-#Cx8n0x^*x~+S0&a!tjs4#V&-ijHs@i*sB$F!ABR5^+HqjXz&=0YJMDIghmjIooG{#Rj8V41M|U^0O=cZcX#OdosWGu;X(SxmZE?qd-e6~tsorDLeTi-S6xFXQJsr|12N-8UTf1{f(Rdj5lMx`K>%9a2GMHV1C6f6Oc^w2@M4LVn#Jy>F@B}NDR`wmiAL8Y?27lO79SG4Nw&Sm#!73M`m&ug1L7kL4LhU)zkRU3Y3+xhL<w&S588zh-K&D?^9uJGy&SjInx49up0Ca$4=raU=GbyZzK~Z`N44Vd_VI#sBp@BG^cQDixmGKFxa(q|kuPfOt$IY8~rPh3hU?`jauyFy3W4WLN1n76omrfLPwCixu#;IVE5ANQwD8Wg*5GcPi@Z-uunJ1|gR&Ge{7bMZFzSNcXPt?gWHpPpemJ)ddT!i2No}mX<oSi`;({<R&!(Nh(bn}LKd>os1cJovJpdn@A-|lJ=^dHN8;~x5*HSQ`xZL0A}x;@scZ9l)FJo!oF-7~kzf%Wo$#lv&byBvbS>l1~u2amJf*K;)cUz#zBlxF{nj+XKgc!NgZR@>4-n}@u;G03aaty#AiF=7?N?<2Hm@7GW9SC;&!f(!N~h&~Q{rWbF!jpM*>S1hfYg7p2OM<ANtb!d<wVk1R%4*$IgPJoX^ytaZ*$lX>fHeY$tgN@fqw@)=dYU`Si*1n0qLSamHn#ZGU?sJ+D1Hpu~5OX}YgSpw|qVU@)URx<4L#vhua6xy(%*$ctLL1yk_h$N@o&f<0DsBS=d~PSlf6{7>CbOtaXOE$s@og3%zRQpm)T_M0zJuuf_>zYE0rZ^stv%9Qg2ndgyM~k=W76t==Ao)CF~p6C6f~rnxI_4#5EDS3<Wjc}y5w@AjpwNuVvhvaGu6nJie&MVgh`rOh)?l80tA_AiV3f3cJ5ftai&fdi)PfM>&jEjX81s%;+eA2A?T;Lk@|oLDvIf!Jl1)8L~^k<5&&XxARh!2hsL@O_CJXSQ;(0cNldO$GS>mL>Ys~wGZ93a!id6RsRHkXGt$Z;DB4JP5=!VzpoeN?3TOG!ZJ*xph>?;=;?-0tQ7YZw&CbRz`CuKQ<o8gtb~44>4fi9_u0MY~SzwjHB_!iIYwYp!N(v>Rc#u`l#iMNoj0{f?)I1$<J4Xz?#t5Qw3_Q($WZ!kZ6H1%+S+}ZrQ+5UU63goA&ku;sV#%W_s(7AM+>%naJerWekR72BwirT$@Jj&8mL+v-B69v()5GYG)i1q(8Y+>GR_-^wIZL6^-or-pyN%u7OUwmD{OlmFxY=LfoKNU(@OI#M2d8<Hi?a9*hQ3!uf5uuO7C~STCkUjiAYf0ALSQ%?vVdPJSgaee2=84-*%J7MoU)Hm%}P~A><k4itGgdCHh$Zk2s9IUy>FO()a4ttm%{|2l^DDsu!K#<bhX3s8+mE=Mnfn8%iL)BRi2nBB8n*!%TU#+X2k4#@~<gD0;u!$*EW-h9EWOj&q$JAAM^H2ce*^xT8wxb;f%gR_hs~g)fB7yBIp7lj&!Gwa9p~FKZ<6o2Dl#U!gLgu##Hl)+q||}qq!{e52n48n(T$~RwTfWM94|{t|o}3A`CInH(qyTuPd~ZaiQIEW7dmQrr8-q$Fp~1o^ef6$@KvOba1N=0H>lA`cIO}95!NeOu%gP=Kap7*T>^?Km-wJ5TzQ~nAQWJ0=@lqV7W0MxzB+p3jultIXv>POFK#@ibWu_xsfVA0t7}O;@qoL6h6`?6#4WjOnDOnz4cR@O<F5fbMmMR>l<Jyw>M`s3yWSG%MtL5Y{PWI0VyvBC*PiWs9}VR)a+cXh29|5d;nt$xU!;Tn%T=6o4-;u&kU~TCvGQguPM~s<~OP3Xa!LKF15{{Q&fKAbLSZ2>I`@1l*#N^2H0CbQ!u2|W?6w|RfdYXA?$s1to{(z<mkmP%DRBBY&Ko^&rSh_S<3HBAk{bWSfJkH+v-Y7ZDZ~!dTOn$wKMCx^*IA^8e?H;bR{BTUn8=JQ+BKf$8J#vQ3faF5n5*Nfl7Q^(mS$5Iaf7mcqWjoUox^R(`#9YB}{^^<`852VhqxBM2v2?2TduJT5Rrz&%kAYN4>0cU~0>7<w?OW`M{O@X(~<*3^7+a{M!Nz|A86B4{5~2F=nCh*EEHItX@Pl4*}PSjIPdxId#w_4SOg?h1z&<HpGS!=UwIRcnOPYT-aDh$g^I0?@&?<^d*mWFJR96Hgxh*gd6T?eU}zf<`eHG=7s8qLm?qutXu8hC#xZ}-OVMh+G~KR0YNmRHB(bkJK_hx{9mfn9AZZa1Y{WE|5l}5oX+kK6$Rc@P&53ZC=<4o_#bK+I*7BW;nG3ZNSPZC`xp9ahRu=gD@P$wA?B1pI!D_N7-@-;1|p$t?lU8r`53>!`NzL_xU`V&?wbWe%x_7*!0kdqUArO0dA_kmbiFY29X+Op1Z(RM5s0SgNHJf$kZv1zGwRS?{;6RJ5(?CxUw8<EqhDeMSLbQa6S@d*81;@sYhaWS*j9PN9Z-W&je<4L?YpH4uxe_IqDT#F{*O}}GWnhhw7;gU%E8Q6NgzoC;|LrJ0<}BZD7G{Ut%h`BAy`g^8Fq^vckEB0!A<fTL)_nJkuB;7Jri~elNXi#DhG&)d!U_yae{@tiz*D9q8f!N08{L#Ha`%nWZ-}Su2D{_wzVohWp-(Fbkn9r1x2Y`HjuO@IF@>^-1HcKLdJL`t2<@OMCEuU;LG%0N7^xvaWZ9#DPzJFYrn^*)Y+5`rpBaAD}Z;GfWaOvns(ZOrLiDo=Ed^?M=*M~laTJ2fZ>4Od;ITV^&g&4S+N<%LsTLqiLn9-dfojUgEeisrOLO!RM8?5Xs|XHC3>qFi~?Zwyi`*(uWA<VWg*9u*vHciK8M4+V~?a!MQx?$MjZV^;y#Hq=f)z0_NMUluxO|CrhHv><H{zPP}@ql_~?BnuRPl#J^=PHe6d@hAaot`Kn6Rp!dDSbZp2l|wc=Br%KRsrUztkwbjGwvV82emNkI!K8L`Xt=GS%)cuuRStgCpjZk>Q%H;v-Wo;+>ro$PAu<RM=PHD+UNm_UBm3Gst?iAoxRH21F_)UDI5`%tUVZT(RI`aNQ75bssxVO)XCsGZ}#5F92QT0rfs5)koQst_~J77?NqB^dNSf8gMvh5N~rcjbX&lTb$)iHSX!&#G9oa*6=>TI5W=l<x*a@}35C&0UKG$trs-;Rl+}0^ADlgEvF$`Qt2%ka^bGup9051K&r`mukWa(lve>Y+jJ3Os3_-5Q9-pd*Wk8SqeZV1+~4pRdJ;b*=6e`?1qf>i2?SMgBh+)gvD2g%s^tUK#S@~y)||Kd?OD8nwFq2RV1i=yNR`()M@ioz)O>C5SVZpPy%}tG0{>pBM&)gxH>~1hUCyMj%J}lJfB$FhrE7SX`&9loKF5Xjl%JSnv)wtP0&@6o_)LHd`xtQYEDYPE*2zJ^)a6NPs_6u_oeWoMLNdWeYz~h(z?G_cL{+`w`1rkU+!;c;}lS%Dd!z?xh|5MfQ#(qW;@|1S$F0n^zM#iLw$@GV9MwPW2ACVC~(pf?Hb87Gk<0*e?0x@7y1Drx@xA6GbU(pvDx(3g-@hvQ{5yLY(l`rE=|u`Iukq&n{W{rUMYiE^+rFZ4((+1>`DICP~HL;)MzRhzyq-cV8d;yBuQM27V(Q9lr1M~QAV@Id}Z8RgjlZQat8q$WGpsz$;YA2(Z{Ox$nnbM_lSH?{S6`cOA}+;Glq8PvTz@DvGak&G0!gt+B*(;>9?2FIOFQK*vV|~4ALqO&;<RE#3>vLmU>?UC~F138_KiDW6mWh<8LUwbb3-ZCD}yl&8HDHMS^WcfCIxQL>;cl5n&VP_Vf)%1zeCfBiMF6I7SsVQ{?3^(qp`S41Dbr8^%1NoPRiy0ai%}Yb7Q+nRsyD>7-lguWN%Q9J{F{U$Y>gr|xT;+YcK7lCw$MlyHyYX-UmlQKi1ZSQZlBf{kfCOl*WQ5bzEz@8eeUhOdKBx)%Z;3@@ax4jULQlst37WBE5!E37p$@V7Vi`d<ZX1a*V}z12uwVc$kQy^knqaIlwQ#nQQZkv+jp`)$UPF~I{Pm-KETTha{1FY-ECUOoKPc(y{=w4=fggaPSkV<ks|X&T$oub;#qz%@RD$2^q{Q+w}$0&~}s<&#}9V<b)}r{+E(f(cjejZm@BhA~=k+KL4P8*mF_?+QY}826n8UXzMq%zk7k4=bQZW`e*x3elZ~+u;|Zz2%`1(Sv+_+=nsJkg{KWT4WglRz{JddI{8sIY2s0wrL#nLKxjvLC!KYTy>Js5hM}_JVM-A-ZgKP(V({dQW@Byeb3qa(c$?s+K;_}+F_$~T;<-?4kn|&uSxktyuEJ;xK4Zd1Zp<Rr{o#;mu<ZnWb0Z9r1DMze($1<;LSBy1HO;*(hcmg*m5LwZrPLyIch}yMw`=LqU^Fc5bM3j)7o*_Ur#C5#c^9^4vhW3_V%^>0G3h*S^qu%*K87Vu8j~^-^HUP)H{a)=L2kK1bTAWKRF;vHEjS45D*MNfW8@%uWzfiSu9{P;cqRoBJ2CU@B6O$Lb*3-k5_i@lrp8aq^0i1S_2FK!h!+K0}2EP1PTt$wBu@uUoRA$^`lk+)C3F&C_F^h9~}#TKmxPDqqbz{$<Ti{?)L-|&|^29GScVaoV+<Q%n%SrojeE!hhN|ae`v}e6+FK5e})Fw;GpmtI{nGg-^2Oh<A);@R1<|EW0~6Z|Kv!YbLtQFoQ@-u&rw+B3&4;DNJnNmWo+tkK8Dl*AWUvzXaP6&Yu`9~zB_OKGUeuxZiJ@C2O&cTyvFfiKLH4EXn+hzfT04)E+ey~EhmJ0PVdRF!G~1BXUO2N@SwNj==Nnp6>-lQrCSW$d<_pjc_n{a_z*^Sicv`AT8mcf>d5FZQs@e=0R1JLyDIt}KIh%_CWPOx;;pfaj7RCljP?9ElBsny039yvxF}q@Kert|{F89T*zFC!+0O5M@Ewd4Ixqyf0NUTV7>X@OpOfN~FqU?diUDIObWWL~FHade9UPYQ4Hd-~@sBu_4;)|91_sGc9d@mVk)guE+>eZPT+f}WVoYmH#KC5}+N&{)F%zXWW*PICTLRtxLkrW>v~tGS^!@p+=O!VCIvJ%onLTxHR8B~F7v#rn`I40KMurh3(iR~GM%2&d_nMLyGQYzErT(xzI#p-~j}Kxj=yaos3idu1=)(gqZ3>r8Z%^50WTF09e3>RnG~c3+>GNmnyVoOo^}=$+xF}qZ)ZKZ-^OGFu!<=vPzFEbaA6fb_JEpwPOwk^xSda?rlN<8tC^V%Ea={l^Va>-P)+k<1IsGAQ|8F^cUA}gHC#hrcoiUyPGw)8Ea4tj%{~hSlpPhyVet;h5g2Ho9U~rfc(g^uG(&!2=_ve$c18HsmlE4Cd5X1Q*eRjA_q1;I&^Lz8l?dU$eO^0(v=nGD{P&)N}a6PGl!u9w?7*%)!J+asZ=@GJwA1RE?WW+q#9!aUlh`KkH%WB^DR<Yl0Em8CZ2oR{Zd%2*b&|&Od75?ngad-E|2&2*0OPx0pv2SKKJ}NMMH*s9#ORcjtqHe=(G8z!NW-=5F1f-sM9tj&h2I}ze9v=RIHjR_MOI+NG*8khqpnpxEAXp1V*IsN)qxrZZMoBCfi8)Md2c?xO>fU(PoJ-C(r{uNIA38ewwty-=vszK^`Q`5F<z5gTqV-WN>SV+<!e@OtFZ9@Gu^Hz-Yq>k7ys=Yw5hM047)P{|GAu2NNHSLuyBgPYj(BK9L_|ZTGcpsm<NJPQCubVSKo<C$(goQLEMH~l*$rDNwD->Ck%6HbpyLMP0%RN3WbRZ5R$&<=cvuz|7E0<?Q4uUcqj9(J7hUVQ%`6zDB%-Z%k;rU*WT&rn4M9k9l#DkS;?|lUJ!h*h@FgocCDjkN6U5$QbZ*oAMlxr^d6z`&YAxNS_f_6|@4@P(grlLMkwlkQbgJysw~b=#wQLcG#!h_Mn%ZT;Ol>v|H%$_l2WqC#QB|drmSe6q1?{ASvymbk1W|lI5X8QJFWJdr#}<9eAh)W|QXm0vV;}8G)bl*=UOK86M<-#sxIck-6nN@WBYen~0F}eSFGK}O9r%H#^an~Iu8mo3uo5sxe!CAo7WQ*+HXDws^vx6l3-Ul3%Y;^-n=hFttEi+63EK9__o$>ND*>YZLI%yQu3c*%(}-<fBPcv5W|f%Pj2i4;5eb@t?}e@@8;9vQ@`yZ~PL<3Er`3sPv+-Dl4f_=v$B4x)i?w)!v#&Yg$c?ld<c*E!Lv=hfG9(tHHt?)wHEmh+=Cfa_qvHbM^UjE?sT@s}oZZj|H9G%KX@jvC`#79vqu6F63(}BeTqOZw4UMf>YGt6Ip)i;vKv)>{ov>Z`q-3XDA44dKR`iMiNmMY0OF4F2IxcVZV}YQdQP5iaoN7;Utx_AStVE?%Nn@#ti!e!W4u`{8-$XvK-b6hy-b6e_Z+e>3n!{Pm7H?WN^L3z!d^LR9o*GY%SX2j-Uk7ui*tol@6t2-|ykniSUfFA}L!#K))h-c>Xku%Oux)JOA|!O`X4r&9vnIVF6)le<br`)v^+<_TAB`$exweUh#Kpzi3n)Tkz%m&%>AghIP?myGHyj;~-HV7ij=b2>1fm_g<&L{G$#fF5HcYjexoEXU*f4<NFs)HI3^EI?C13n*i45hPl}Ln@HZ4L_i2!kyNA7~Psl#s*AZn#ZNL<{jwKiqimtAkUydLWiv-NbL45Zcs2+M+KL_{PDW--gKj|J0qEy}beiek-d^1YkQ1Lb5MJKt^B(pVB-${k}Kh=lsFn4K<?C?&CEwO1MR;D)Ouy;BkjHFHonocUbG#FbS%Z?hit`k5tzf>9O)c2buJ(=<V6!Fnv4XSX(|K{sz|tsKsBr1i$K9!pPBKR8o@C5z$)y)412mIDTOkr`Hjg$x8P?>!Q(Qf_AoPEC+W*OXW*gi6v9Aoc<PpKNF#96(l82mvaCLPla&GME$NF)%O~3Pxj_*U~uOzxVn_=~(hEWnRx9?*{&#%&!$1o)x$`?GIbQ!QUG?d?{&EIhj>xZUxFLq2z~dr?2ULV;1~(P9;AWk+W+|#hvZjHgqsXk94|bO8;S)qcb;X;yvlb?i$5{9gF|b#n;}=v~BZP&+h$j{y%)sbL|Fo2px>jN%`E25tjFQfeDZR(!jG`Z#fM*CWu~zyelIEvnU-C9T3CB?miqG9UUAFTW!Mt!zu@+gHdXfaQ<VZ=EmN)wSK62d3>q0phS{9PrEe0qnbGw#^G=<Y;AhdepVHlUL$U8cPWxt-Aorj$I-i9-Ls>{(UWa0Sf3=KZP!YU4yv~@Hlr=H-n^~qiaO32V_UYO_pD14o9ud#n#7rp(w0!_ePju<n24#==T**AU{aS|LV->_mHL&H@KoqEZ0G5Sfq_BUSp5tA)A6VnOQ{&|(dXWFBRa`@4k(o8CwHS#fgGVcOE#Xxj+c~Hbdq|WmT*F`rRuT_FFVR&w-gFAow8HUcRW3JIQwl)y9$l+#KZ$1Z?id{bL77jzO`+(yjSUbM;BFrb5VW4fhgE!DWbZX*?RxzHH$34U^0~zu}IoXx1I^wKCMC9XF;~pAhP@@PxL3Bg3#@yfCjZey)5$sih8edUfnFpVym)_))8YyM#hXXGMZtc_GHvlW!o^Zb*;tjWbw9Ru@vaJ_B89R*|DZd96^$ZtOyngDFOruhWAz0?9({593I<&z|lOWsZ(haP$-<Xn--;$YEre`oMKC>#g`gv)Re(2%z~iUYRT&8fMDTaQ9mp?7LbL7#nVc1>0ov_n6;Wy@L2q~Ex67rqt2S^7|_B{bd&?gR<@0=(lQN$al9FrjjG<W8xQYDL`5&#V#{GxgXLI|otvnf`fzOJ*k^G#6RK`5lZ(ba{XAAXzt(*?v-EW=ES?8}tcp}+2`^1s&|TX#0R;OZR}96odZCE~ptYR;nf#9>Ej@2Oa=phcp;6)}3A1yON_on&rS5l4dfN2o-$}{p_$1A3w|lx~ydb1ftj_=wN{K?xSA&gPe&=oy=&9?;Xgz<DXf+i{o{{5oC^d}iq^@jb!(wGO6-CG5lt7kktp)e7TTHc|k*F;vA~vY$<9QZU8~x;Vjxfq-eBQx-i8ixc_trF{cOK_&OUZ&$vYPa!nB>9K)^v~`s}@ls2eE!oK4Mg<)F(P_mX@nJm2!2W?U_X>ap<OcXOhcW5wc62SZ~RKIFQA&RAi})Ch@pRt9QtbQn@}$kOU;b4;`0%s#f?L6bfsW)Vr{Uk)RE~;4Din6a$2*BZcOnY!)6wy_(wCh-&YYmh>PqW^2I+<Gsm}%z7uSjnccxt!ZK^sv5?bX4^J#DpO`!izybJWj3l*+GZ*TZbf>X4OhWXb}^V*c`z6ZrY$F86A@jsI@5*|VZkaGWz##a2@vlZ!qrZrJr3Kfs@l4^S~(QaCWB3IJZsmQXciSk3X14erlEFeG_DT@gTXu;yUh~=ssYhOH$e%Ks2}|jjnoaRff7M^I<vA&EUp#pL~;}(#R{0~4*shW2%RKZyPo+`wu7|0Ke~uH!}_ix(z!}cAUBVSMJC#@7-ys$>RC{c)g~0gERqS9Cfp<eqDm7`)rtB*R{i++s7<l@&?P@|r&vx`Kk5O`V^9!)D^nYp`q4nZ#zaEY%F&CasGWLLL}?L}&vVo}t#@^GJlv~wqFf?yMANZ~BD*FPn?!CCxH@7rT9vmVK&Z1N%QRcjMvYjFL<E{zVGDP_WiY_!Tt<Y-BoQGjf32U>?MCF$JErOe1*#VZ2LV(wE)D{bKm*ISQmH(a$lWo9psQFSWci|FL!KPpt*5@z?L%mXKY61=+7Ijq*fes-{(*d;IQ>1v+KZI|E2J)Rr;hdmhD_9mrm|O(a|sX_8<M(F9c*VOt=4=E`?Aa^olb0*zAvStKK)6i@lkhAyV)Z{>ZXLzMR(2qB6M^<f9?q7_XX^y&eaD&Ym%_svAdlIy$saeuldpW9wpO#Z~lYun@0I^`Cm>tnP)GBRKD+@2sA_b<UidhqsthXDFXrzbR_Jj5H`<^RC0_D!WU)#x`grldzT6fFho=;E&+#!c^4WN9ut4CLFp>g;U<X1IcNf*;r8G`1P4DG#Jxk9cAVV(lEz0H__j`hhl~yfw&Sr=m2B*i$WS1{vXKChKme7>E(2}S5(5m#5U`-pcsjLK42fDJEC&d{f#HxL!ExZIkrl~!)>4^8!nJOOTJSZSuilf<gL5+v3ph}xm?bbsn5-#X27=p!bGfOc9U=Ip2C6YOds|3&d$U70U#GpgpAN!x=Q({_bA$oj_YZDJ(C1TbFns^wM+-;zy&d<5c7&aW-hM&|-KlHGUL#B$j?*m!0(r|rKmrcqjPYN;=kYP*czJf@Q}0+ALgzo5`(1N~AzYVpM#+$VWXbIfr(E`?{Ge|%AWSM3Hk}JSzR3NtV}H|+aK=d4J@SiFHg7O(fBQb)T=w_RpNvsLI{RP3Z+?!JZul)9F4JxpfA-IRk>`7|Wk2ar(v2k}Wj99%p;HIn<D*c*$niZ1`~T^TA9vD8p?hTc&)?Vi<CFcbS57Fu`)8Eg?<vbi``>hypc5`rrtGFupO9Vb_Q%i5FQuHzQu_1QhjL1H_6TLqjD|<;`QPq6#&*U?_qZKo9tgdi=s<x^d&kM|?9L(W>9|hR3#70>y<t<I-%g!EGD;ZVy`N8(bz`B_y0xi|R1S{DQVUrNSqpI-i$g_BbYxVFhBM_O5s*isk~~k+SekW|2}Je!5jnT&g=2%$;qFB#O~)Iu8mNSK={=hP00aOevp@hK9+Hg&;&?b5$8j2HAH+dO)Jl+K^k69_P!S<R8EOb4Qa}I%Mlb*X09FN5TE3n*gKQbe4Dp&%es`lHN-2LNP)5(nShlIG-ci`MXay^%sZ$*XL3F4xf56@9+8h(`Tl!2{V!)`UHQY+#Rt{~><e1XHM@D5-S(QiI%qO27CyT%}JBGwEE-)zTVd50O&_I3DtYxR{ulEB;QTJ^xN3CTT6Kx??mh#Te!D#rX87z9pfRW>4RWD2|^T0pA!A1AHdM3Fb7|O%U*USe{x^e;0A_n5_V8*DPum4CX(roIY90}0y&_DW5@4lJH^0b*q(>uYF8aK@K)sF09TeuJ6EQx$kO>_PtiN-G9AhS^BR&RE=A<@XZ`0pNXg2eCEC{|B1N<7UZ=s4GByoQr-C29!Trr6>QlyCsNaG8wRZo&zTLlJI*@nZQ31B<b4k4oBn5RI6nATeccf_xs{ml0vruz7;_?xQ&)cwoU<RsHgx*;Jh|k2|aSw@ZrEsmFm3gG2&s4AAVMLqL0T5Vu~@+NVH)Yl>E)ur~ROz-f~%Rt$p(`P(rOhx1b3JZ!pwLL5<I`k0gBU_75lK-a;UM=;DI4OLNYAYoz$v4wRgh^YBR?|+|rSi>cO^Ftg#N;G&Ah8M=hTd=eRI3g0np<usl<&XmW43pYeLsb7rv4<30?rMGrWS};K!<ckR5djF9ox`V6+x6oY=#3jdcFR^7{QSQwQvb{XyfvrAe30aj&t2?xU7#~x%mTQe9Sq98y|eq9%^)N6|NpNG`X;(Yu$WlblRi-m8yZnQt)DepKP{6`XY%p`YAF?+76-9c0%AO6>i6hA7lO)8HI@VWkRnHSOzVARj>`720)cg3Y+{<8@68$9@8$d@9^Wrk5Z{Ht4C;s@=<v9V&JMT0fKCf*6GWLL3GE#~N9D%9IPJt2yU-wq>xuXtwlo2k(<Tj#L}WaDr$uu)ZZCN#%FcV!UG2?1jX2E-em`|&pzC)9pA4n=SC&QhzavGLh+wokF@+nb1OR(fraYhwxfm&K7CSPcS@pm}ZqiS9LjltRDT|@b6S8+|L!}{Bp7qf=l`ja0WzHilnQ%0@&8c7$sXNBUV6)&k!6^4RecFC=RJmy1(lvK)mSbo~;mJ|&`t;CR4)*KZ=%m1R*FX$-k~Vk%8D2LDa)BmiTbiCt?p%ED8eegV6;l7!6XVA}!Iy&%wM%93&hKtC%z%WO0!{d#5;&6ds@ZeJ(#X7ycWdDtiy0Q1Bcz3ceNKg(T<7GpRuvGR55GDh{%W!OD38rYP)pSH2X)L-slkEZ8ajUWMx1NH25X{x$bPipKLy!C5|4m%*H4@aIW@y-d=~MDyS$z&57|Y?rRUY0kIyA1`Kn4nDKQDMeK|7Ov&PTag8wS@lc4?M?0fW^ot&k6l3<GAOTf#}FiS|^Pj0W@gx0MbiU4{wfGx9H&pPL!1%q6|)`2T$2zw6g8l`>66TmxDO!_%EH|cP(6JqMT3bT%)WUDu4D@ZxEMS|l9oyDYcAZIPL?m&3Nq-mk}=BVPutapO0(U8s1*;wRP@c5n*t*1jKxMYj&s04>hbUZipbQbJpP%msHpcANy<(N%FZ6Iztl~)%hn4aK)35HH3EWVEBO{mH=jYEEN;A4u;VPT?Ya;5ML(mc12{tvN*G_=8f%{ap}@!{Jr9y@8vsxtbtO13dBagB3zfbnpbz@-J*;s5Cva+P42*cp*&c;urRzfw}eP!g>xX8lhgbcAa082B0ur6dp!P40Lj&2j5RJ+Sb2jooO%@`KYEKjDW!jnkf{CN_N+0!_2yE^y~-EAjTS6EJn)x2+J=hNnA3FA-5%1Bp=dH*tK$WxA3*ajqqV*K;hQ<Ew5uD&>4VWIW*ym1J2I_F3VV)IY=^CsvCKRS-r#d`hCFDHb}Frx6A)s{+khK;{aoZFM1IwMOOc-i+J9xley)uhN~$0h&SZnfO{%ky*D&>V-->n#B(Uk1k2)^`8PAI+YkbTwZK9wDM*fVn^0J@(=$6Z>!2TOui>gb)iNN77%)o%KF^eAi%*wDt5X#cTAFFpNfyt8aA$6eK>xzQPf~mQic<_AV3`_@6rhR0xihZi&ps)3Wpf-(wuVeiWsX#am1E<q7)eh*CGF!B*9}A3m}bFNXqm@rzfB?wQ<fscdWGZk8CC1+GA13$Hif=n3>vY+_%myjm*JEI#1N0mE1j7q-)`L%s+ML)kobru@ZigWIzyiTm|&VAd*N@joDUV)%V<n-4caZXCMQ$QdR3i;=SL@%+wRr<X0DBNzEdH!*`y_S`LnqVZ8<>DZOb<$BASMLYRz55{*bXGT8rRJUg)5kV`iZp)efPS`N0;x@o9os=X}UAm0*%XjI4UdOz4a^vHau6al|%`qh6R7taB;$!<9YcYB3}Oby7g34P{op_occ-WxlAy`iAC5rX944}YuC>U7o)a(qu|lV2{H+`N+o-2Mkl9d5m^7N6(bT*S(1wi&eOC#gG+kb4H{gGP2cqfW_rXiAu`mE)%rQ3bRBPPQHs9Ww|ChubslWzu_M!+VsDP;{o2ZdEx%t%4OGyirRf<hsh(AG$dOYRwUmY}Jr(z+WwK5z4vC3TadlOW-SwI-xS5FS=;^F;(T9irD7p$RGic8sW1sKx1~ryaq&vN?ndLX{<zRr^KV;NQisRFcW}_S}@UtH%$a~Fsxud3t2UB9*a$*u;Y2igo2^tr5Aijv(&Di4~<??g*;EdmgXN>UOW$Ms%{`rnk>O`TsT<Pb!hO)2wTr8bh$}(O)!|Ru=NP|L+NUslNw`~?d%1-s3xntwzVtSSTy(i)MdmFS(x^zc)#~|>lEdBT~G?AZX^#mEzvcYl%$lnQs-{UITx8Dr##fZcO`%uJw?Qb8#V1Dr4ZW5n8oq{$yP~WMzXk?L$4?jPyZ$1=AG`VVG$fqWb)?O+y@KyPuRfwGY05>(SXF7{mj>USJr7oTM4n$wBHKrTe)!DLt(wG=e`ZHnpp)_vu(0Pp7Ov=9F!lN4bjYn9kjoX%n{_6+5*LxIy;EqE*b_)I__DWVW*HnkV3vc5GmqjoTtKAI7VBv^}OTP#8zc2>R*$8Lm~udt(J?7A+ha(4<>XM!)<1OTQ@ALjtGttOqFxy5)z``VZWaFH<?S&!W=K-esdN1L-|DQ1ULc}WCP}|t_hpBK^Sc!fDXYJPr#iQtXY!K0sVDocCQrk9P~#BD{q*QE}dU3$MY#xR>O1vtz}LC*aak-8*&-VtGkHi9D6uC+!=wYxRo(<2@`Sf1hFFmaQ`=+i6Vsm1)RLO4jvT>O&q0H1#OfbtCKYt?Oc(@5=3Q2P+pi+0%KJYcCazEAVazRb^5Eq?22vo>D*fkt18&pKQ+9jxvNt#ge_kh-)~dLBy!4?sC0*H?hy?SGD0*<L5(@hmW=dY$6>z}Ib{pQW|LeYAGig<kOl6ZIO>k(SB?plhE~|(7UVITn?4joag89VizB8GIPmE%3H+rU(&+R|czLKO>VZ+~BPtmuuL-Dg#*267^CX_-SS$t0XRGP78J9>|iY^B9leSyfh>VGs+f}b)0ZCnb4-Fdl(GI0i8}8iTEMQ$z;efTTBp^4Q^)et|vu62GQ$DP2{=H7F_4?|&-+9^0g#<YKQMe!48uPsJ%Lm6Jj)y3E!d?Lt@RUF`+7wLYv)BjGU4m#^f;5xj?`&FNqWJ^!^|ENMtM5Z~S#>MSJ+c*i=OFMaJstAgLgx-SyxTumV|S*OJ5ZwQlWj|T4^6676@x8LU275a3Ac*zI~lB8C88($>ziO_7}|1;?i*AKdtsw%in$Uhlq3u#lQprRE4_d5ll>2MeNQNP2(8>L>x?n7dEjB1X{%E4Tsdr;02BO_miGI};|vS5LP`Z0;zfBbSjCx{unV5%O@c!^rl3a$D%Z?iim#3g5{KToZ>bQ>ka6u#59qJ8#Yoq43)W+XAgOs{$XmoD<F;jpjCpd(k1@m+qhqX$sA`PcxEO|Q<^tr&g>~P`4tR&%+d6qT9XgPc$YLI?`nR}AkiIFJIT1EtRYBHK{b;mAS$4<U{Bs;puY2Y;jdT2v_bS#@Wv`gK{7>`rQnK^&lJPSDKr(e4N$3}dTWo-$QQSiFxDVV7s0#uPd-ncH3Tl;2&D8$56m*>?u0Lf+&%wp|7Kdai6gfxAy#_>eB5PLze*iCzT&gzT&C)<v{&Bb59uoQraA|><@yW2T1%>b68pL;cJw0h@<@j+M^Zj<<QNjNR!r@GdxWu@qu)*UQn%Y_dlYJ=G7iMvXoe28i^;?3k$nbhG(oO=x5iJoz!h!2W?vFTLFIZYA$ovFM^ooIa7#AaZ6VHmjz(G~#?b1z>6$5+!$EXuYX&K@M?4NW<0vZ{uauP30BR@vw42&&Fxcy;>H^oNH9g7S20cixKyJ_PjtV-UwJef%=Gjz_2&98=Pnl5C3+c(VWa0ruq*i+lqdBB6mkm7`O0@>cDuRE>t+(1~d;YaNfewtEMI;+81hn`5CnA37{>30aqGdW2JECgnSO*3c2ZvOK}uCLdBr^yMfNjQO?klC#uA&)6tn?t(EJ{xxx_Cv~&ciTdQu%aBRN5xucCt^#%^nlP*$hN~T69>Xztqf39kKS_VmHn>pPDVXo=m)^S@+@8S4pUDf!9Lu%^IJtP#n-Ui7=;c6x#7rdFklMc@j~jF{KBc98nxn(btSBKk1i6lgKShH^6T0$S(XTQbm*rD9Qgj)5n$7PhIB*D!wMP6SuCIP#NL9A^%NG}1B)c3enM(@M)`Ngokg6qHJcK?)BV@5{96m0`6ujDlg~Lgr*F}}5_~4efcM5ePRGPrViY<Ee`cGY2w@VW4z|dlqmA+@xa9TBP%KsqgSiXQH3WYHneIIzbXvCb`gwx9uStcylRLO7>qA9mT;|gJkWHp<>lw5)!Lbp)2z3I|#>A;uFYU;!h)j69ONw<W;q-7}**-hd>C5+jYT1C~4?uk8$+*XlR{GvdsjV)^kr@elVD`PVe<o!XyIl8ng8Rqm43XE9`h;=&O@)RZPW6G)Uw0T*`hZ#0AzypoLq_=&YKE>m4(0fxwE-^`GOAVh6#59ZE0n-*0x^2kLsDj1$)2;H_r<npnLjRqBnK^k2+IjCi0_KTv^CD2p<I|}vV|U?fXy=fr;6yqRSm38>6Wi#octonGL8eaY9Vx%m4h7_w?8IWl8`#U0IroN0f-NrI};rDYVw7Ex2n;6OUuYEB7<-%GvXtRZvRlXQ`dd~;LcTYN^=nE)5npRRhtdGtmXHWYjWF4iT`OV07T3_-mnoVAv(G2LDUVV0Hzap|8*l14fi_=p&!zDI!}TF9~|N_0l6w82bihwinlxB5a9Vk0MS^c*R)sTca8YazTC)YJR#XVNF7QG#;jPb2{}B1w=}N|N7(Or0!E%^bcm{|F`@3Vjvh1M;*~Q|n^jYn<YJTB{7_WB57jk7It5ShxWXbmZhDuoK-7W1(m{T$t-GdFA0_>SGg=fCnB&3Ux&4QfWBKCJd}Isnb_!cfLbc(_yqB7-de|{rmZik)2n8O49U_qQxkh0&Xu@hwOD)(4`_^hRX|6?Jard8s0s#kfY~#Mw5oAtO3)70EyHtzfL^FV}mhk?D?6KVh1MP3Hq?$#dXoP|KjPFnz(1!OAJxd=mdFsjZs97;2?*^7Xrg9s5Y9p5NtJ{w1&-b!368sXWsAlS9oxdeRlXV3FAwD&whBFs^^N%wDu+!JqjtKsC=Og}*@{y}#`%cW44Tojw?V#Z<`HH8MGBIsKHu{KEmY^JF%ojqg`Z+9K-bqMD{w{E_j_Q<ZYhG{`y~ycXr@bD*<K6Q6j7F)kRnAhv%Pt9)OFbArHm}qT{K(g>K+r4<Nk&>EDV{jmQB_gou?M#!@zgoTNRXs|!Z&2@SN!iG0wb1K*9}QZQMyr)`50wy=Ij(C&-a^_x1kYuF_WMM&L=GWI;cp+Ive2(>&FLnISxjOkk<<oGiWsczkRS*O3x?8XkrmmiIEAkgz#yh5mjet&*@Z-L?c;gC{83*+p=oS&X80aZ`P=_J=0)xI3Q$|8Es^Xm}W*~ngZk;2+kW~q({7zTOHhS_LzA>Stcm-=-!|2st93@Vn;flVX^_KbqQuHusU@A>f#@8ihKL07K|{`e2VH&mfp_TX^Jan1y-^tOj;SKfm;ODDw)i4pP9=-;Z;V-Wf2et$ViEtFgpYJX?`qAE1STnemqE~D%$P<kU~WM6e})A&iA16ijJ(<7^*uCcakhxB$G-K{Nzy-2uY4pj6&7ZmONA)ruxhC=Nf6FSW#EKaP>`<%Bz=%nObJyYes}8iVLw5-r|c_Aj}tP&)PjKeAsFgeLM(Tt(|u|OmVLmni1xz=2bGm4fEvxN<81^Q5v_&8Fs#h0`kov?K7@r-Zn7oIvPHAZE=V_H{sJV3$rZS+Ns(_ZCgQ*@Zm(T1iS7_=)dXY!;qYn+Q4kc80<GSk^Bo6Vy5m$Sq&2$)ZCdFyGfBHt<Kaa4wK9zo42T*pjg1K8HXUe;$d=J%~$@dZuQqFYrUoBC)mvM3QrtUfUrvqD3l~c7Mnam+`9eqsdQqSin<MQah*YPo1NKtWxJ0QQBj(JlhfH@hY1sRpdFOJr{^}o9Nu%8zE1g)sS*t`@xGDf8bEw0R$Bux^0}Xm&V_ZiW!Lr3NU&U}tW%DKlA>;UZn<!Kqm1H~Z;A?_{l<xa4kcF!0piC=33n+P7?7l#X?&%e##iHQOTGz$?5+D*4k=VN>>2q(?iF&Li5U&IJL3#4!xOgDh}za;?g1p>kYN`o1b<4=^6<W0Q48B0e=_f`rLcpr_yL`fsqBu7mMuLmN@~OEKpKC48D?NBa^FIWF#0M1%6@LAUMy~Ui|DH}n6(+X2UAh1Rt>fIk*BMn<0RBJ9w>FHpKKAt23dado~EU1<=QHFb7XZSzO80aZb2XSi8vssK~V_XZ8>X!0_2if!fm08XVn--EZAE!HrFh+1!6c4*jB_b#<m&-K6A{h*7{B<wMyoM-yQA5F>X0Mui33dODW0FB0Lvu41JOXzh6A=gx<45AZ?BT<x-_mp>!P0pe6_+7KF^P`?tRX23-I$q%14&4QppcxT1UMwg79)zb;MmDQ8MmBsL?&XDE}RB%t_AK*2e`3udELLzL*uBAM|b9@LTRvel<@;Hl$$HIk|ATM$4&@&?vF>{4dOV>|_$EusE;c{`LqS@?KlM7xg<c(gQ3aT|Xbn6$4T;s5@S0tj+XvzE9k9q2oE3q=&_gx;S#ki1P$VP3G^<)I?#Ie{*^@50XmH#p(NnB`<Cb*<V>5pY}6D;jXH{K~YX!>^P-Zidc<7p+1SoAfe#;--b1daI*lhTf{^4JmWk>li~-s`_nI7!HnF*;t72J&#1fxOs|M0-pK;rqRUX4|)dh^3a?5M00{5=c{AsbRkxOBt-_NB4<Die`-RatL%si0eEgxibsKArv;!s{Qsh6-Qod)P)z`I-g=}cCH}v4%LB{+;QYIQf)Hx!w=O}S>-$}QtiUr*?=S>nqmIgt!){cBmhiZ|yOjdb5^*mee5w1))ehmyB1JDdl2HtZN0dn+q_t>Wp(rqwoSdbf0)-gBCg8W-#Klx=2Jrj}o(rAI*FO_KA!!gGSzr%8#R2gi?E1@}-!>faAD+8M%RFtTq`=$~&trwk=<HBBgMyKik6c;I%8ju$0?7it1PQ^%1vTR9JCO0zk7w;RQ#V^ZzX9%}*V2abIvw#^WFzGV5^D5yG=)WGRl5qDRvf;;Ihoidt~~*rgW(kUEtE5KfhqJJ`5HwITSK9dpN%HdheRs0?0{uumA+ep=ZxC16#Hv_PvdsrQ?xjSiA<GJW9}~oh0T5D=_T!P`u}+HjsW_}@B;#ch=(negHZLx+Rr9yX8is=p4Eu35}>)lQchAEWyo`zH+<<uv>-(iejK2)UQb1e2szKXMr_cOjnj}yF|q0lOrRNtj%#&1H{4gEf<`9+1uX;+q44+Q)lTzJmk<Mn6#<2(D$i((C`3!DvSbLw^c#AI5dP<KSS)JsQen_4;(N6hOKmZ4)XwuA#BV8_jfRAi*8(35YbunB7j|9_atm*{r#PEDP=cz9p%W6&R`V*Qd9^9;l@r1H(#i(QJ*RaVWReazrO)5T2;oFKABEVgSj^5mROkqSm!xUz6eOck;V6|&z?tRaosIK!aVdP{3OtrL;)uah7K-`55t71A!9CxA<uLf+bEV%rcU&T?o|5unBn^ADGpyE>vJ-Wz2l4Ff!*I)pPG<-fJ_mu$w?f*#V=0clOjF=7r0Kkvn@>%2am1Q^+;x{v=hEQJ=jG}3v<_9F5ma951U9f_Oj|dDBzK_&u4U#i1s9mDC7kYfFrxV;$`2HqQr{>a%G?S80RDhExd3>-r9b;{!BG5xi29Y-V?nS^^h4Ia^KaDS0}dS;6kGCf*Y*nH?=nn+tA__!`TYIwHIU)QR$}WFE-oo%i8y!M-(&{1+CGNiggdY&r$=2F%|g$YvEEmcT0;W;?kohh04*Yc1BP7kLUoFQYs*CyHf#&45;j*XM1-=b{{&N?jGKO<QB;BkDG?eHkCFn<fEhQmYIS_{=#7ro!T`-L60B&{{(yaLAy3}^%+5cy^p-qRDcgnMDD+81$QeQ>mVCGU$SXH%^km>f9`5W!rz7ocX$O<$m_49E0DEK@_jD5RoNN!Q*9+WZc%31doex7<xtPcC>;8~!3b`mniZI4Bbh-RSso2+q2M?EAA5I3w?uFU&0lL$qE1dg)l;1sIEj1KMW^aMl=;GQrQ6(35H-w;2R}ipXmKJ*FJ2X;VKDnDAiKP*dw1qQc6DU~V5lgK;mXaJ-OfABlO9c_s%&A5;EnbCwO`D6r;A}>9+~4opHK6<XN1}jZmE0C!*hg@`u`1nNb5WB@js|jXrsGlgf;m&MBT1WVz)z}yCwi(L5-8O#w7hWChwTxP;xH9i0II0o?mtQ-lty;0OX4_8gozZJAM*pR0nk7dpZw$$#-Rf)0JVGc|6DQtmNK1YMZ9vvteL`jwHOIuN#_UAYuetzpFLpV*n1>!95hJu08<uM?<3pe&beR8zvfz?darB>fHk@d2;ob4@WQ5fA9J0JTUeERLWx=Apdjzp6)GX#*VA@GnzxYa6djs_CU?W8SUQp>b2k;vs6WJj(CDb6bOHwP)y{0lQ8te?1JEHeE#f~7B6B`X5r4v8g}6z|de)C)ib8u6Mfp%pFoJt>2Oqm4wA1lul0wFNdcR+fRTo`ZKquwWCXR2X{(z}V)*e0GgMe>t)?{>N2dl=ZWRE+(1S6u?4z`03Sy$8^td=EGH%(*abS}7FPy0RR^Twl;5m8NsdVD}>WuuW6qD&$po-|-Si_G|tieN4Du5@V|*oalKXQf0YO9V4+%3pDT(FI-;4>RJY#6gDd-p18H7tg{iW|?M^V)GwpdXVeh?y3prCPEy8a@U~)<8Rq&A}j;0o3JoO>^}uwB9j=ADO0M*A^7MFWwY;4-vXXa8!jOY0K{EdeH@IfQ-E4GOx@#-?B2gY;wHz=(sZgxR}tw)c6#1j@(JMU%mvz+UaSP_EOg@CCk}8FdbJkm6)X&>(e0=Q#ucsAzid>Abv<YvDQL>+fmlBKBzi20A^8&eDklzl0PT8s0dA->fXid6$&k`$P@`aXyl0dFR&jQQvi9?tV>st!H*{jAaE3)S$_5Yedu2b}FiE;E%11#jO;Ym<^7&8u6r9dQ<}MHC73>O&E<6rXd#~M*8|X(0^vY_#KoC*C3|#_-k`p#JG*LW>s1<fo&P$!vp=?k{c>+Z-XYoZ?hHl0apuyCf)A2wXnobV)s2MehMLse+XfGjTktOP^e;FvKIx(Ksqp%~z8ZjcY`ubuuWCY3~_R7Qs2DF?E9ufr5CnA9u5ZN8Tp&I8llrT7I(!;55b~Lo7#I<xPo(kX+#zZ=vnKlLAQaQE5pLIq4L?Kq(C+LDou#t=S%bIC=7}y(caEu{Rs)*N9P=JK5C>H#$b)2pZ-EeoYk4rP*pu=|jFhB*b%BSY|wc(U^fggnNK|nm`a0`&T?_9YbxicaNCURlJ20{v@`zFK#%sz!Ddj&mdNeVj_joC_T2!j@tOa!j5<&u7*4$ZuR8$-h)IHb!Q`xcR6EYO7D#6PycO7E@zf0+^vQxOd%SP4G9!$VWPMoIZ*4PqcHsSkv5anTBTcDU$_OIM%()qQ}qiaJ9)=G()9O+EX7a~_2=6`WMy@X@L`U_Iajp902#gI5jr8EAx1=hk5i2jr%R5@boD7IBl$8!tHZ^;+?+V7qkHsg%IBwomh_Wut04FC`}&N&@Qb%D}J5m?3Ic!m9d~0wqKVC|5nnX}}@8n)-FvqAGBe;BJRkUkL6!!b{`QltkQTj&WZ=<772g$Sj8(-45zYn|2H<DqGX9wuUUAK{%`4CUSI{EQWID%rfg17OQeHcL?3w55z~srgEc8T1Q-5@OOIo@hk$!Ja7bN=OUlXTZ<p@31Qv)@pHvnJ=g5tv%ihyxv8^5kkZX=U-0oL26*w&qPv%b$sw<Bn_s7YMPNRY-8U&{bYu&2eO7*ix#IugHqS&1qiG?}DV6NdA(s12R~<BO1p|O>L8uIe4v8UIvuCI5z#m2Bx_I;g#f&xyfi8#jKx$Pu-a}>i_C1#63*@};jtth5vSZHh;Q#&_INmF8Pl}Dv2qY%cls!<Q_y`2=*=kiUl~%Agmy5mM7}-Wc(!xw>6T1U%95g?IQh;bJ)lCiulM_rdW!tEkJ6U2Kf7~*Irh`eGl<;;pzuo2hKi!=qBE&XQ$UVk_e+k7+XU#fkSiY|t5^IxldafW~#0Hy5U|h@m1-#^>ywr|mXu+uN+#|)J5T19K?fj)QEmE28Trwn{1riWahdTo0>b?k|vEEEpC_%V2sBlAHL-7#G%G?Ph8fymBj?d>?^E8{}cjj9Q=gbadF>X<^5Zn>|C4?X=3ZL15vNzl-*m3v3PN;1}t;u+UzU5Y~0||EjZ3Xg7oao?t9Y5G#TMelA&po+#CJo`<jrU46dRXquh<*$`4;v5wSbtj-3+&Lke0KXLg^q$_xog^$QM(5nL?hC=%SFw2(*ZTqxnl9CdN+Lsngox|g#>#hC5EmSwu#PQ^;<=GwEV*Xq~zWZNiT=X5IXs;s?0-V{Mzd8bBle37C}C712A+=sJsj89JwyR{}lS@g{t(hHH)MGCcW6@`j-BBg8;s(382Ro&!HYexhSGe^(oW~(^M6@8&BLP#lgg06u94&ko)LN02l$SJVq`6{w2sGK<h`KfFf2lT~)dh$w77SsI(hut=4v#SK@a)h{k6qTfOaK%~tq|p^P2*#+N8WVsvtq21~A^&kQ308)UvWG_-oK_pk>g%+7exJsc?&!plqXZz+&Sz)d&w;1x@9PNx-REdue~kvO{^3@lIAQG<?W>07?(5?rJ$+jAxcdh^v&`nS(H=4>MVBDCcaE23E8H`NR;89$*Hu34;u(O&hNwLK>y=oF@e4q<zn3Ke6Hpkuxkv|IO=0m!h)f#^}Zge}px)zCOHmsK#Nl$9W4`04~+>DE|pbI6BL?fQ<dFPy}s#-3@|s;*{B^m(sG;2>U14%JYL-G(ey_;o_D=R)Jl&cS;&J;t~5p!PJpA`}n>qA_ORXKEzi=0WuU*rq27aKH9whVOQ^{&Ib_i4R9pE)q^h*u@;OwSU2b8fr_zXY={mfPndIo%47s47z<uPFZYN_fK6blTHpdM5zfS#44fvu^hQ4UQvlomMFXhULlPY?9IP>xbA9v9o5X;bk6YUPN1%NHN$Zno}nVTHLTjtJDw_fydT@tEcK_L>K?s=2eJMe+GNczLp)Zoi!V?|IEg~nMuaW66@;`vanMH736WqAhtBCb%_$r4tNT`R2MR_Uj6U6{WYuPBpZMho3Bnmj-zuU~Kq7awJCi^i^y<T=WhvO8sZGHo{TBjwB{2$vO(oj5dv31=aF^bbi$eivMaIy#Pk)E@>%^kzaQiBr644ej`!~i*J}TmHj|wJ^UV}-g3_4D6S!FOHZHmmMEL3v7lIq&Y<6*yxB`~pMkVJ*!Kt}B1yih0iM0l)$(4Z9~{A)<H_#_u`AA+qV`=2n9-eXp6KyWB$L$d<4Of0aNf$`l}&P8`dg9kU~zjm3-DNQL*yISXcZYI-h6KKgtJ(F3i69Yu-h$~U6t9voso&9j6gF}9M{HdN{>91PHf;O&;ayY+tV#mEusyEn2bSh6+v~CM-L@)joT-3|X;t=~<lu!8TR{2Sbd^uuk_Px5<2aW~av$L@XOZ(FNH17!ttl!lC88x$_;cNgSj6$6UnCTQ>I>CPN<qjYgT>wL0O`cYgpiGWR`{H(LMaw+}7R&h?J?T@wP|WQ7ZqfG<f|aO^&b0$Ke7B?s(Ah8|IkNl%@hCe09+H#)GngYU>-M3b2`Cb7k#XabR-B7TCy?AEOwbfqh>ZvB$ffw3;6aT_6o000%{s+Z%wr}LnqC#EA-!D`wfT*(5!w|pCS(UFR|UFIg4$9Q(%k1g$?Dt0@<-wrQN`dTVgULDngrpiFbcuCvpw;0FzoGpFt1yI%Qw`{lnYgz=vo_CWD1w54pVlg1G##NwfcCp=?a^7TJ}J3+j1ir>rg;ZO$x5UK4X(*!a5WN(!_dxfFb?8_o;_6nyF9`i6fY@VXPPzE)wi^gBcPmN*y6?Yif7`?@?Pd3T36r<%5K|$=841u-M=|GR=0K0l>k+>%QOPUodq|HH$%`kp=E_Ke$%c?K-YM=VrFPxJtT21hI3y<jG5N7>%IM>EQIZ=P6htP_Hn}4o(c>^sr{STk2ben|Cyt4$ydN!4!;c?|{9uHd}9F199&q{si)k3slS>vwkQ{$O4W`Cii@BSkl5n!Otr&G+Jq1v7ku_dc(8&fw4m+^J<$&I!LM1T5#idaZ{~($1bGCo@IdK3sxUu;sUqx1cRXoq=oP|LVL-AmxyS#j^A^qMR*T6#$~(M|F@sfC!Wn%#qmkSC*{;PhM(7QhEel_pQXf`kx;`42S$ifdCqdJhH4I~LoCRY{^K8jrsSsMmlMoFKf$|~8DzaubSbfkGlGUN^MSIHBX_S5k1S~0Wlu4VL$C=WBB?Vp-kou5(<Pl_E*;Z!#SJ3NhGvGuOvUjZD+T}C>MlBHB?W)cCK5v%n^kAnlPTN+&o@tUN>7}w#t?1lWnhN|xfa>&Hc5<LB^U-Mh}`N0xSfzQEk7|an3ms!=9ZS<k2Q(cW~_?d9osVOGr=O8!}$@ctV!P;<VS0yR9(pZ@yXU*ROuy+o##yS^=G|h!JG>92pp4_6A1;1f&g#Tu=j2=-n_i~4+_~;qKfQ&tH#H1Kzl`?GhKq!xd~a@FKb)r7g@^75sArT6)f*>(yg+LNgQTDE6~Ruyc~`FLc@yXJZdZ_%b(#a#~cU`GAPs0fl38EUL7wlao7vW4|QMf%w>iH-ki&jG2MjPNyR}~v+*Fy*yXa^d2LbL0rZR6@B}4VT;>wHWG)lj@iVjQ$$rodU(m~48r)r8ylp2ifbMcIYQ-vh?<VR*Xu&s;*>t@upw<;;v*wYv3Nx#-f$=~vu3;=$)dYR(;-KdKt_!Q+8uu*2uE6A+sQvzBOQC>|ls2cYPMc0Rp6N+z4E}x7?S7UpleJvIK209Im-ITGxv=)_K>yHlWjP--2EcCWiLNz)^p{zpLpQ<Ci@6NeqCLR$!grqm*?^*nUEyvT)PQ({qecoyRk*!s@ojlm0fY9mVL_p$SuzJ|4InQ$u$CXK>h}$s<yizLwk9}ufE59o(!`=jLh<)uz?M{4OFHyHf<}w=G@OgASwUEEUHY~YI}ge`LPiMi!MPji+7|iF%o;PME{k7SkfG59kHkAz{-+U**p7!E*=h(Y>0u;FXQu2XxPb5rdC-TB3$dPyHaBu?X@yCgYhZscfn-ZjE>)VMAnG#LO}sw6w0Nz1q;zTxKgOdhO!HgD)-l^PiO@JyGlxbD9dgn1qP6`BJreu2dsY+Rg;ZwNU_TdM_a}sQM76jq2rSAaFE%GLBc!TIYe)(J0U$DI7H>daam_kDyFy;5%0^@P5J_K2c>@Lj*;>hAAqdk?=`?9_a>KAcTE=*A{1q9|Oyd`h2)7D*6cF3j3i?r<WSPGgK@P&wKJ`n{CGN_C!Wu_(KeW|1VTnepz65h5)}rJD`OQZSGA?p!ioRPMM%eRG!xFfQ;RKeg%#`0P*iF>GrtPKA3(n77kSq%9cDscLqxiGFo1R??vf#=(;=fC;;>$mD<(F~$v(_~AXu#bjV}Jvb3eIjyumSrFZ?CAkfc{zP)l(e*P?{}znwGlcr;p>R>wJ(_E1}jXjR1sf?p}H{eSPGy<Zd!*V+1^8%!tVLfYD`ozgZ2fYiL{`(&?yqftI_JYx}O&lb^hxAXRDHrTB4}Xj94Gf{(~W?$2i>d%QPVq)^_pA$t;zQ0cMHh(-)r!o`ti0=Rh17%nL+aJ4!fT)eV%FJVqWo@J<(!*!@3pS(#=e6N!W4~5#ONvKc~S)`zWm=`eux)GKmr4**Q)#27lVu$2*z@s#x;AUpN(vd7Aq|Yz_8lu8)aN4XT0(~gXOtJj-_(+#u%0kOC{%PQuDqNsS2LykJ&YfQT&seG1Ih>sY{N0irFFx)v8tsYpf_KZi6N|GOUKi`u&F;LS{FDqBt_sX)I7F{5@zeJ#jCuM#E%+@%L1ciJg|_ge&YC-+nO%o=xCD$e1ymFp*Uu(RuAm$T^O#;0WLBj{2%sO9Q6aoZ*Yp5XUK$~E-D%8fHUWTyqITW3sV9i!@c(k4gCHp^|Ir|6_}celv-9@(K}#uNW>3Q4AyA%w-2)k2<^onAVNi(b%hT{yfgZxkwR>_<qy#88Sh)5SN=j}}$rrF1l9^L|3@eI$nj~!LVyoqP)7#9<V%nU8&PL@w#g(Ky>d|{@KNxjT*c&k(a&7mNq?4c}AB@Fa+~n;JccY~a%pFozX<f_CArBd{)f{xM!^vTaB$b=>P0u_cwd<UDm|al3eWx9g3{lLTeP)Oq15R2|E6F{pG0#}o+|h+D!eMZ{uVR*u$K;S`EReiwPando0F;RY<{lYm6$XLV{KPzL-<qIzP?ZriX*ZVi=>!Fu9-H*Yo8encf#&5BPa)3NbrBf1i*z_CX<^TKj<31V^8}f$nYBmiaiU3SiNYtEbbR)H==63A6DoGCaGo1QPvq+vk>=fz>cD3rfbZNpYHJ5@B;Avg?*>=9ejn%4f-_PpK3isb{ittPjngJYptFurNKRiMzWqOSEHIvCu2&-l2i4&!o1%0)Np2t{qx$#uWJLK~Z3kn$VkE*_gi!h+-+GUz7oD;9qdB`pP^^K1ZYn?-hH6eFEEFV>6t!CF)v+l+2`eB}<}U%|GR^W>NI;CrW4YOzE0<1L|Mhr05uFD<KGA!-b18{ixwUJI%emw<I#DZ=J9Nh<qdLc?BESg>Qbkc=v#xS@lc)9AG4gev$_PkFSfAi{4@Mmyq_)2CD9WQC%3N9FdOtuh>qH~8(wb(Li__7_sMsA&MIq~Rv{$$O*f?;zn{3^<bA%}S?hhQqkLT)#pJ^7dgtit3P=)QrEmHJr#90{oGXeS=a7m$olSn{8uM9qmSA%2oEVd+TT4V!mJwzyztvRaS$&YU%X<&&n_QKx+Zctq~lJ#Rirv44Ps@@@`FVBQSp#5QfH1|P;_aV?p*5%+Mn@A8>2bJo6NBdVgJ*>+aDtK_vd0lRpxtA*?<Bv-*G#1c4OZWLl?dhbMMTh=zX*T+2L^=$ODpF0odgL-TX^}7MxS44R&H5Ewsq#z`Re!1=bd4!}%}QOAXM9S5eBYNVII)suND}{o-DTw=x2d>PdVT^v+_8M+nB2Fzuai&A844wmW7c*N<@@$vmha7EkchTvoA?Ok>ryz=KnlYQwSO=@-3-D&Tr@@4Uw|Y(Hu_Y9u7GaN1LRNiC5>F<xFixN7Bi6xqlIt+)IcK3R55TP-MN1{=tS_1h1y9GW#%;!%qrthH=&#7L46Ex6v&Irn1#Y<Q8k3{WlNMDav7^h^_sSKL|<CjDBsdzq%wBQTbm>+C$()vcFsNko{n+y4PWhq6WU3bMCS8*AB}BH9r?^Rd_Z7tADImF)}u3}SSmouEo5My6DBxf&@C_Gzq)rDe8f_YHX`a4gGeSDA2RALwjFYEIV_EcvL=?yJ(Fdo6g(_|5MITYa_rmNLbRLrchXoYR<Ad#B`Q&n^N#j*VsOUdQN6~N6G|=2oF&!-=`oZ-m!?1B6q4Zhs3ZU|Zn#5|bjhc_6fx?xmmVq1U5?0htl~L2xgk~*Nn~hzm_k?cI|IiQbcZwfnf9{|ey~5Pmz;fd$Kzj=PNPnt?GYK6LK~1JUWML(E;q#lTh?#{$M53*v5d4E2>_ZP4PqHbxkE|MP<!lhiM|Nkc5kOSTF4|RaQRPkq&w++U+8-GT8qrAZ*%-iMseW<_eds_8Zh2#sKaJrf~XvhG20Ls^#kJYaz3o+@)~3~N8?gGnfV9m=@m04Ip8Ez&Tzq8OS&9g&}(jLPB+lQB3D-=UaHB<7n<%XP?}#(4EdIncxJ=e<=!GSusF@;QPEz4YxVAkQ!1^z@BJq4#`_bd%+JF&7nP)3G0mAbxUHk%793NtXk>CPLgLZut3@Y;omh)HlOTiJzQyN=@0&senu+mWogR3ooDnIV&ivE=6rglfJBBC&@EJZZqXk3N><_O}WjxwVYCOaTR!Db5+6h6pmFn4B?9dObBkL0*obn6B@@QGu@c6(?#ftHJY~cduZ0(MJD(`WUZc+~4->LRXUSR&UrSv|e^I=pQb;82F4&9I<Yt5q+5$cPCap64`h?zQGBo;Me!{m=gSaV^yb-85mKyVWIE2(MqvMg%JSoN40C0&<MD!O8L2ivt<5CNr!eRRQ)=@Ocyk8|PkA9F1v^Yf57Gi2~Ipk|Sih6_8k!OJlSlRoWaD?zS#&w69{lyGPq(vZ|;I_Sn-1oG0$vWWDK9vA}ZZnvfhM5Jk4=gPUjzbUV4u@HRO1P8*(0zV(u#@$TR#2s!F1m5c2rpuV84{q5myD$^je4$I}soka?ZIFD(HXw<#>4qg?LWk{Gh+`lmG9_y;POxak<b_fVn}PI@8FToD^k80DM;mgTs2Y+TX7yxVpSt_x;2|XS1i~e2o!*2Chd;ocEXXDK{twmj>M#bO4)z9hy0Yy~VW>Pir*dn7(|tRY(_fx|#xE7*V+YI<?gI-O0)!j(k!l#nQ#Rl)^0fd36*Ul+jGxkYWlcYXp{+JT#>p!`k#aw0?i<ej<tGQ59VYi;iyqLDzYYk1)#P3f9q~(0K;JD4!R%jvyh4qSx-P1TaWA9PqIDHvJY8kyje5+N7nKSp4N9EM-S5K3;&FESN~veM=%-Jv>%;;glCXYe5&{MshYvyQJO<1Sd4@=DfSef;bI58hMD>Oem1ml>q>z>7gJ!TKe*Wtxz~&Xs2hwpkp6PaXlDZcfModW&pUS}3pS7WNJ+B2k!9_NaTx-CYDr@S8NMJU*k)@_}7m5CuCI*miW;7ieWg3?j%1*tqNN4tjt~G2^hfc#K0Sizb3jrY25J0z<Hq%m_!8S8X8@h~sS`TvVQ8A^RD$8+yhiY6x(PJloDm-_ZD!M5@sen3**<y^{2Jc%Pg?~FZACgT54v0JwJ35%}Ew^8gp8_VCRQdVlOjg^mWHN(8p7de5T*9vF5#KtOsQ(muBA|UX=FAQ%lwmqhY2HLUw_~fSsaq_SRTbp|lSz}4;60j_;wcfJA0L`vXZa2~MZADLC6TJ1<7|<Ysi>aN5aZEFHAuiEW;7EVf<wsJrX7L5+BiVSoWbjNK*$g=-{y<+o=e$>aSO8}2;l~*#T6W{bNdxG=AurfQ>W7Bun`iF<$njh1D^Djhdo=PWCt%kQ>%J7fx+SJL}B`uY8cD^dL>5&fp(L!r>p(tZ4ZO{0%;-$c;umejOi=YHShT;IXFUelVp_XoFe`@N*qm{4bq_$cHc*z8-4ZQ|Az3CUg}8emA9G?0-XZO$S>jc*sTl&a73ua<<tj5Hj5!WWT$62qMSXLu@9gvd-!SadguOJ?7#ZLk0IGxZduXCl4XJ2S=HvkN@;W-o(v^r48Ys%QC-c)yi&(c^M!P8ko13aNNIkKpvVelwWfQq#$#@7te2)mZN+ovCK+%LP91qP@6<s<!DaoSq*1X^BggCB?YPP^4kCD7J&?TRNg%4a(=Vkh7N)1+nkW0df-rH%4ZRcsUMrzv)pT;EoK=MrGQ3V+bR;%xAQc^tjUu7f0n@peizb@`D0|o{vnxn&vQR{{;I|e?dqokh$c@dmq~%-}K=^t#dhIQ0Urd1Vp6^u-C4=|oqzXfN(C(6GYBUzcPI0y5!?WaF6i<aP@!Av$xi?EDeQ?vJ1Bjs91gD6X$f71u>X*q1ehh8vm6I4X|K1tiR{8%Z!U1^yV6T3Glx*Md?tcJ1hW4`}<rG`M*PuSBs$hlM%F^`{)~nz?&ZHmTw%$&fyx8RldDcNMHO&ap{51G%%N4O6$jwa)u?S@*(JaHxR_P|KHG9t`ji^Y)1h4}R>Vo7dhWiwebo?hJt6~d_a1P+=*Zm}2$xx}`GXGizkn2zqR{B!qQ$^wv8+z2;M~^gV&8}P@Tl0vSu63fSn!BDvIk4Xuq@PWcHa}VFVsgVf?+USR>q)QYXKKCt|Hj&#1){x1B&|l7(8g4MRYmIG0}NfksM9S+S9+^LWV1&<m(1LmgvXT!yVE{f3mj2KP}1SDe9*ecwtNjvEGF-C>eBd^MMy7AcRu5$?nE&pfcjsQ=MgF=9<ULY1k<f~AdPBGjc$o`AJ4IxJbKTSSriJ<RNxE>#|ccBE$TN-K`9jxq{cL%GWAJK!RGFzbvvs}uYkxlc>e8|E7RncyydjtxKD;4P<zXR)LW3DVrl|u!RMxhEG8bI87EV^r`jmvK1mu>w#?HU+Z)h(M!4g^LdX|8K4WR7Vzi&gJzYi~?1c|!jj~q<I<zg@?2eRF8CpIPh$%*t=CcvcFW|0vLc0@xpECqwLHDK90efutNF5g*(g2xgRTl*|+PMr@btI~QgYboL0Ewe}x-%L@M{mcw#(Ow=0a-wk>sbvK?j<!!6c$YpZW$IOQD<^=|Ilnu0~{b~hIT!B9p&2N7n8tnN}%H%r`HQ--~3SuilfAhdaYN2c2|!`H0RO&4*mO+X;~V%2e8;q@qjgxHvj&^<|R>K4DUiNyIk23D}0Ms<F*K!T7Wd(bEA$}J<%j^65<3A%PKvwSMeWS8+EdExsMhi)Dv!U*32G$`l#-cv}9hzeDg@0Cxo1+%e)>%(F=*IhXPJ^vk@`f%?^DhBPyR}AZOkocvWe;nU|vluY}7jle}YWM3~-YdxHG$fC~1C4nC10bNMhwPYayEJstMc;rqZDC!?~)JXdi0LfqlpXas;NBPMU7!${a#73|mCC;577>|>*~I$HK~;*(NqKNE5n^vH*T^e13^ocRv<wH>Zrm04TOaF0JHA47511E{RN4u8~5Q?oh7x@MepsS`CME{u%9NOZ?Fd0#10OzApZF1i)oj^U}|83qMZ+3$78Q{sC#5Qyo@4RAYHe<)bcZ}!Xeboc>b)KsEDF~mht#}x-1=xYD-=NXPLwtF(zkdeZ-Qzo-6O0Y0SpNKMZs(r$hZ9x&O({^_;CxjK(z6uFYEN+~8#@$TkVB?bWL8REg8I$hQ^Y2Ka{N=>S#mc!T>YcVWl$*_lu1CL7uL6j-`m;D}^^$qHG=LTWa{QOZ&brFy&>)8lGNOn0!e69V)OI!BghTlt!5_|Y;l+ffO%6ao0<__6ppdgHxE*=9zJUIwkf5?f>_@to*CanCd90u6_IDUzl**87Z%X*=dVvb8i5d?Hle-K`fBK6Dzg61+*9a;LC6<foE^{)x#rf!>5;iy>+)Nn^Cd-t*gbZl|4}_->M}&!|L1wr#Ui5i)oIAmDk&VI>@=2-}Kmd3W35vBZ;r#)Wt6>d18Qz`UuNsNJi)H9}xpbqLWNZlPYN>!G8W1tuEU{%HM$vS#$yu>p;k}b@<)2tp$Aa66e-}C{124D`|Fe+b=WYSEm(~8}IfD=EVufg6%NeRC&}(@cPo2L2rcVgqh=;ATA_47GqaTo?*);!6B65aN88wRhgeNm`GTynIeJArA<DWEEF&sz0)n<nh6@7{`4HQWD#nuuj^{O%>A@#JH_+;d8AiCHevLwZO`a*GyQU-R@CdK`YqD9SXZCSQ^wl+I*VryRP8k7V7hSjt@kdoxxZty!@NVlBgmCzD>P8~x{vV;5oPxm;O1}igA40%QWW_&^~C0-HMpbh}l|8UFvHn9R#Ra3nF#(HT2t=gw7v+_<^K&Q6NN7P#qM{B@SLjuUwwx2x$c2A!L-G~R^?6=sb=jB%Z!;&Va@DK7kNTkeUx2?LFNtt4)hO!mV?gH}5s9~o<A~2cZU}@s|KdK#G7pDYAVSDk{X~B&7OFrRTO01-~+tsQ}aDeMHMe5h@ci2q>SeAY@9pMtta%>8sI4pHk*)8c;6|XmRek1d@&3F93Yss9G_8gQfFFF-_jm!Bk2Cx9Ophc}$7)a!n9<%~AlcHnVnNzL8NWrVbBr|8jzdAH90eR)vn5fGtIg^?3sw`FwOb;NHluS79Lcv}Zae~Y{0ib?^F59M;L$AbYuuTC<$Zv5RpeHdXaIg9V6RGZ**80s+!sJWp+q_ccQ*0HmurgerQwj|O^F!WR0Bci!6PGki$=XP$)ZUI?I@Oia_&YS^VZIQr5{ojz9{=xXhG8>|D8*#Sz>kLw_2?hwcz*m0KP+ShGGKqQFs3ynwAHk&xQM|D7K|<6NgGA%TSyHX5B!{JX5bAJm|0V;+qL1!#5Tin#e)xb8(MhYgnnY<3hyaZ8l&i{OUmCXm<!d_)2({%?WKABRj%+4wCj)-dp(Sc!3FKvQ-Vvp6~bB(uJ|`H1^R>;Iu=Y#gA`8eBsfm4nfT!fdH`+=N2T>_<SW%Ufs!S_Zt&)s<d>8(b9J__3nPOh_5(_?4CvsTc6a3tcp+K-1V^TS+MGI92^-C+<AgbYA*&mK<Vo_OO;dFTQ;jRcrVepZi+g3)3=lINpYD^tNAE#>(ELVxW-n`HGySjc&{R;h|42<b5CnCd3#obGTvJt#rIa)BH3o>M>&_~EENdy7n|6L;_*Gvub4R(h@zR$QqHON~VFAQ0-6*}-Ya3{rE*;iG%WD#9N)bQinH|nH49#8i-Ka>g;ziQa;cRu{y^8-OnQ;yWsXED^jxbv0@o>tnpLZOSJbNf7CL*^LnSv&G{K9)$b<ehxmtB+RuV)Rx&WDR<(gGWtn}>Cij2dHU<<jo@n#2DBTeSOPU8L}0>_5*E{p6bI+YcLZhp`^_s+t+^{7`}OA`CiC`iY0)6Gr)y$h`-Oo?TGnr~UCy8v#5+KV$b=$}|&Q2ZcyuWMR%Q(|EIdO{yM%uR)*a{X3Uae_jD^tA&JjbeWPQ5ux!BVJW%~Vq_w3OQFGLE$#@&P4r2A@$;&^m1(Fl<j_Mw^zhKgYXFP_G6Vr{YJK}xO#b<l-;Y&DX%<Op1Zib2-xNdiLE!s5vU=Jj!TnPFyG(k-&-`2J&bQD|f&BRlfC!+@GU;186&zdnoFLRz^^|}72f;TWEpzYlArL&WpFs>_vFXSy!yuGB<?)Y-sAoms9y@}zd^WTQvSTh`e_`|{NSI;ppCHmo85TwCRT#qUWJSx<^SH4#z7%b}D)b0{u=*I=wT@B5M)3&_DIPhW*49S|Hh<hrN9>QV2@a^IylJRcLhXq)nv*RpB{M0Mmj4lme8p$S)&sM_hoih_`SC4q8R&~53tAyhArGMMnv>pq@Pi}Qqo_`P?iv=pg(XA*PhYF1CB{@iR$^6|m65B^AT31We)@9!cI+YU2_|%jt0c$X<w!X}MBXq}lqQ4JMt=tqu7*V`>6$^_<;$ziZk7XQbFl*zWJ?_Xob!AwsFms}x|UV8DPjtZn838Ry*0E`=nT^mBpMopMnbFbJ1>D;F<}f7QqkYl2Ly{%zlqv_v4pa?f^bdY`dB!Pv~<dE)4aj9hj4as=5@W|R}aC~B7lW}iW9a_H56bgHf1xqqKM@rwLstIO4LW1OwW(kQNplFE~1EEzs7-7>q(I&2{Wge0sg8u?_F5YRgDxr#VS@sx?=7eo=s))wM_8zAxbmzt`t+P)cWV&a1?|u`#d_c7GF%xH%Py#K+So2X<AoUZ^;(AB>Pd~&;hS)esOY^_W!)c@TMH5LWD8YkZ`m?MH(=A7G|e&>fuJ7swF!o@ujZweFf_caPynH<;r`n<M8`gw+DZLu55G;p#I>?N0!BieKDA{hsbpR!TC-86MMa*Ma|BDT@hX9E}Cia=m5eXF)+R-N2Mni_=~?*U8KlX-9houUEp^`O7e9_DpYrpPffThx4t>m#Xhlv@FT!N+sM?$$dXM0%QV2)0z{ls=DLqB2~`j|ZGZ@_%S}F^jR7=I)FGq|92f4sRSpG`Unelr^yXooAH3&AB&I7-iBB<4@`{TCz%FV5;||Ko+oSZc3{JMO>NEPgqd$T+_Mjeu;>x^FCnK-zf9#wu2ByRRxe41teZm^DnETJi^N`|@yY3$9{rx$CY#Lk1SMUxLtu(txso~E!$vs1t18AHd`-f&B6^831D?<urOb1OoICQ^SBT!ExNXfYFkf3Ii48&0@f_TVPVDx#>$)h|)zoPZ3+@;pG4}_|>T3I;1Szk`Ts~_42**mBcJyNLY+%MZJ=*q8|#*Oni+6LjHjvSahq7VX>EB~4MqLf-ah374KFs~mr(R<9(F$8+%TEGKS&huNCEV*kQIjM3dL>Ks&KFy(_2dZ?(<vNr`_Sq18g5eI;F<)Gng~IHJg12bMQ8O7?)q@+SLE`?C;k!%V1rAiu48FuuZ?0`%T9mYOlzk$3(lVA%0RWw)+`>NxjZ`e-mO*(SD*=eZ^LcEFdUmeJ*8k<^B9}FoqNJEycdPn@g=D$5Kng!+vC6Ya-32hxv{a){Wrb@>#Yax-ZVeo6BH{PqQjOxrUjQsYhDrE7{bhwnZDjYbpu_dAT&vd)ZwS|L7GYKfNil*Uu&k&><P4l*I=Wn_0a*1NCIlalOd)?`pjCULcQWX#RJ8_!etJz|+>Y63h~dU*N+}YA>vT7R+d{X7=XyM__>y_fDgtG9QDK3SbPs9eCyz6mY^ppv>EuZ_F>(jc6lwZqFhtZEpvm%SqFG#>)Sn4aZ>*8&!JJJs9ohHj%yd3$Nh&&JEvEPBHd3kelD?>z;iY|AilMvv+p8m-Xv&nW#-&{*wza%99J7$rl^mqxH#Nta2(58=vmj3dtO;Itl)qHOK^V9Jg`*^H@hr7(DjMET;aBvdY7Czd=4s}#Kt`n{VEVGMfJg!<uE*nEdjn1Wg+6Ir4DL<hsN$&|UIEJHAm!0IK`Q6X$kqPCy1aZXIj?8n7ERwS`><N#C+Y|~I70J8eG?F98{WJ_Aeu7&r@HdflY2eqxs-XGS!y?y=i2Md-NL>Y49160$|h!?WsQ;oWdIDL8`9g>gPQukl>%_?)O|CT7eu?(HKicAJTn@V{vwbVe6JwVwQS>cfs@z$M{d2l1q`Xg|M*+vsC9{<3u+m%tv0|tZ;l^JE`L?9mtQpB_KhDX(fWrsamo#tGG4o!$BCVXeZz8W6yHa8FU|pG!r(?sum`X*H0k2rM~~HeGrINW9=6*`@6d^B8FwwidW*#j8n;WVJ~}k%9_DA8fxWk@Gy9)IaS)214$%FNrW`~fSnN`>J%E~^C{EuJ3K=4Z&_xfxgE=zRPbyQfA|iQ5<Z(1v$4;3sMF<Wi&R1M10a!p{Y=>B?(5lc0?Gsm34tjQTiaZCqYX;9S_Nr?ZV+-C0;xKn6i78Rque}5r<6ng3(ll$i6`~H*THz0<Gnom2qGEckhgK9v(nJD<!7nVSw^UwCNf%}CbmbreUpTcCba*~#>@A$XhjYdG&x~;tH(pc}j`<cy*1OJ3SA%ID?O~S;9O%@!=&BNnWk9rUGw!yg*dS(^Jg<=D{Y(tEjEc3Qi%1Y>@nIoHTJO_%oEp?G+3KmZ4oSv4KN8y~k{*0n7dWphVzSLu*wIGVG)2sPEUuaU({l(UWI25>CN_2qW-nPVjUT)qCE$3Wn19S^{u1f$;E*3jGa@l*l3!&P4a6_j!EQ{4rlj}w;c)Mwf>|IXZuWoU7^54F7*`a^jf_CpQvQ$P!~AMmS6h`Xj>jS%c9_M^<R$@xJQK>!gxDW`8gK^=B9nUBB`gU)E!TzAoFMpZu^#v?%VDfWwEe;;O<rVQdl2mpfr3;bT`vSRp(_CvsyjE3)mo5|oS`IReRw(*3fdmTPYbH&1L`I7eKta}9`z3mCRlJF5*EUq^TT$v6=5H3NpQl^rVIaDk*0+G7c@WH(#mBXj4kfG^>gMAGpM>Sj}$i$cD3?2m6@dq+{BSj`2%1)1wW65&X0%~lDm36FsI7VLlFREu@Kf#Vx;FhHQz0{dqj$D21>;vH+z2zRHi7ABzaDhS1eiAQo{5eJqfdrQh?8Rz%akH(4y-ihRnq`S%sV3+D5tLJNmW)vkOjEy^A}sM%ze1Aq-zjipQw@aU?wJr~wPdD(k{gxflPT2Sm=e@?hZ{sAaF{fZH9N=oO_O1nsc-ghVE}5VJyNPfJ%t7nMO&8&%MoV>ywxE>@=Yf8=m7u?LRcH;4$;y{{E)nLgjL4x`MYnJpCJZxWVcA9kiqfd$^6|5eHYJSURUXeyvPU$ugfXpy1&%cQn;ked#yU@tVbd3jbQvjJ6vINQZNB)I4y`bhDme{icMhr;XucOsHVotK(+w8)8v0g4$Rg^bcqwR6A@v8V}3i-{z_`Q3<VYa^fx0deR_XtV(f?8Z&xfHX(!1*1y`H6{_1ri;Zq`w;>AjJs-wXBNd=04IRMP9T~Y)0qx%$3XADA4V;Lhb40G)PJqoNm4-XS~fO_^g)U~nx|D*x(WpOQ<DJ<+S>OoJ4`jGlS*IT6ZO$FdK6%^Xj=wz9iIwu4K$tG!!T%h7Wx{EL||O}+UJlgx3?|FVXD*d19ox|5E2p&EZ37HS@@^)qT#_tHk*@MNO2-eAdF0q=_ND5LPHV5+x}rifTU^@LZREvJ*Wf@A#*NHs}F*zG;N1eW6goTplEPb7Jz8QooY}W@a=DBHT%1hR1Pn)QZ4^OiOWjk99HHS)Z1X=12mr>e5q79$s(CnOw#d77njS1^N+0rHIr><LzFa?fJboXLirOQ>IpVIx&jUx`Wjo?<?Va>Sb}X8je8IW+8r!tmAH)UrX7347A^#@6Vg4s-RzVJu1A`8e-;1F7s%mlkq9M(By)gqSqpxrSPICr_{ViSlF4MCj&AcQph*oLYh@KtOCw{4Nxd&2y;1_OM(+Z#GpMXW`DuhXnKwUM3u(Qj3`!M-f+U!$_4RKoN~Sh!b)ZJ4z=0D1TpLAn>Fm(8(6XrXh-<M)kmPPAvq)--xGNzeiiS5Ud!jfpLF4*Cd>yS-)6@V&MX<idMh%B&_s(Z-0(u3|)6h^BRgW(M&Wax7h9fRu#Ss_kBJH@vUWn!e#hX`)F&<1)ny<+>3{z*f{i5!V{nHKxmau#`%oyEGm@w4kL{reFvT6a8c)5AU@zGe-m9>_Hmz(?n<3CZ9AYhn=XBF;aib-H$jX4+4u*N94u%>cXYx+Q&S`Gs#I6@uZWKiBthIF};V?dR1OzH?ED%4IrCC3i8<7Xw%EebQj#%WWTMng|v4e~#!Yta0r1j;oRm?trQapHL@!#kdmbID-GBGQ!^Q~DlFf<k*#CYH2P1Q%Gt2=sD@r=L(2gD9(D&V4SPwI!??!7O3CejM~z5ex-WsU_iA&nK|;Bivay5^|Hk*V<y@%5Y%winNAR<VDg+5#UNWguLKNaRd=jx%V{S!>=sS6|{0&fpPxf*kw+j{Whxcgv>}FT_S=E%iulqXg~MBCLj?7^OU?L-5y14^40f;;?0TfdAk$GVApJn2+?f>^lxpB=PVEaRas&R6q*n#)L36S>cd_e1;~XPbH=6etxPo510%RtrDhkb86z-)+AgKz^p&c}tqRbAP6s#6z^`0$Nw#MUnhi_P`p9PO>xE+U7e*Imc;u|%y+_S?p-MjPA1tfPzj+h#o&4iM&B60~&uzy-+Oz%QQ@9R>&I#hcmVL)L=1mAOxk*vs-*0V=n3Fvu*z;3V!*m5=+9Ui8Fx3@Y7AOAYvSq|2euT5h7B$qJMJKZ_<ZDXW7>t_3({_MpK;<omL!Lso0O&Cc71NBankZJAsrn=D?AbO2+G_cDEsLEgO<k%_J@J$BRFlHuhC~t>lpEteuY<ym4VP{rK~U&Si@X_Dh1C}mDmBM{qNypOpb_>yw+Mq;Hkr9V{C5%TC})cf-{^(`=8c$kAeK*;&sNe$GIr`4=%rr`O1nELL*ko+P{I8)DKUh}rSjL<V{I}9#utM_Vo{xH$;GB)Gzk$6Tb<HbeS%ItrYPNJ@EybyXRf0gQYKXp3C(PaYkhWyNC5oY`mp214?sXjxi(()>Dr&_KTigX#c0($Ws*Wg8%yc52i&?#KwGrChcG!}bsb|>C7A0W@uJs~34S+FB)d;$m-W;Ui!Vs!Wi+X>NFCvZ!ZE^xRmnGMot1xZqaf5kv%sn|A&2=bmINN6(|-$klm<s2?qR9}(~k}}=P_;M*skNUwgL+1V-FB>4LoUmkHuUIS0Xtf^wM}Kew=1SA?zXZ+@_$8{VzFkgoFSi{T0vw7%7qMb{8{=>?4DvUMx@p`nW*|W?e1)QM?F^A;zJnHS|z%IoBYRM<#qMCVGN_FHKBS4tL6ygl5U}lPSHA0Sa$UP`ez%p+eM(AVdf7$x0FrJ5`hLyX_Cw`Kq}o+~Qbje*_5;+98f*ymEf5+iAQTNp+zQ6qM`{cu>+6a=45>x2nvHk;KuGq2z7U>Zo3hv61q>(*(Dc@ZFfl9kiw1wOP0I!hND(Y&@7UECfSG<yY3?3BUnWkV}MWL=I?P8=(YyB7t(aI5pJiNcMP=QK=EbVsgZu!)YNd79)w8%gBD)E^qBveSo17p-2Jrr^ub>v|Oq0)u=&7F^iw*P{iZG7#dHm!@eMM0KtQ=U8T`ean1=)*>ucYAhl5P4~-AKsCu(YruK>r+Ru=~fCW&m0%7vpqjSg&OCFC;@%fRc#U8;Y((@MNTYCdHmU-YIfg3h#I@*SgNTkKLI2S%+=VA<(x^XA8OlhX&GoUF|t&RI)e%!0$1$&yqa55!oWWRVNDg&e9uqFs+R1Dg*gpJoL{-!*k>%0N1EDRFh#ef^T+d0hx<fc*(fd@4_idut5eM9iYDHz0qF!W>eYgNuy0Hjf90TO2^wW8_fb8zbD@~F6mZc%nW_pno*^eRT0j&PczL4CVC{gYH(DVQ3Y-nh#p>gO~!$k|g~XRxUo>1~BM2@dD>o)hmU^yonfqrrnJg~E>h^1ukQpB)%__1=y<wPa@MLNH1}R8P6tlOYS1Zq?Z{6u`UwE9OxvT%I8XBE9Je$8o{{f%ybFaT=e9Y6x8Qzb9iGFi^E7T=4s@Dp(+G!K@}=5ftPieg2%o#B{H_ODL}ld{y>y6iyo1=r<}m8_l0CSa#juh2r(iFF$FKN`HuY9V8CG;VzPUj}G(on-a^5)FjUr{d8df(K3-lKr#>JT;<iK+7kJx9Ge)+NS2ZnQV*ec8{|6EoqeE0@)$hjV`@^oMz~Qtep|4Q+Fp|<kFa?tvW&1LZzpJNMaRW04y2!F5FF?~fMxXw9y_xoV4-X?-++pH5dvU-6me0Y?Ln&bF~2Vh&TV%=CDP(b@PgC?bn@UE1&7EpR|+h69Bz3fCZYOgvI=+Uyfmv@%Dh)AkdF9Zfqqm~0|+(g!uE}KD<n<%C=f?J;Kogj&ogcq(2|Y!M<h<{Q)jZHJ@`qehyo9a<izt<G>ls<Wi)|tQYpkwf^Ch^Ghn3g5JzJ<SLrk5R@ALSu{*v|hLEtx9A<$j>2+3ok-1(OL`>J4$5#MV!7kqOeV7jB*K)_}bwN|CPoUioI1YPWkHkY2AbkM}m@hmBL+d5vR#BVL5+-IbVw#UFmV+?85aI+cu$S2N{dbawKsFy(^v;Rmq(4xSq4G8ZEFi4!@^^c&q5Y}I#r*dm>P%iF>7aYa<PQfR%Q7Qq4_`6kinGhmGB5+FN}b&sUu&+p@1%(Jejsm)2sDh{P;3*vfka+w2}2y*RX;k=c3a|MxRV{=X?EiJ6SHE)?(kF>r4vk@LvkEe?i97^ZGoQ>W8SS6iuiuThus*piO3e@*BN)|L8J?Yp%z_qpQAHd_so4cL^o*LgSRAOc=EMe+(DN{x&YB7psY1tBElb~R@;5Z!17@5!tJjuyh5`)IbaP-pELxhZ3^~|7xTvx4CYh9HizU`xxcG4`$939o6=qaz2EOO3L$*JLD59<<$uJGx4rQ3(a*dW{=NZWM#Z8BUKDBw!jjt%f&OsT-7~fvS2clwwa>i=xG8ZI%ZtXAp?YOEQGu@Yi(DG}*b@)njxvkH4=eTc`HZ{af?rMw-6J9@o{cU@rgm_^U>bYikPg<wjGLwqR0GvID7Vx^%Y89di#G-FSW-gy20kpDmlYtS3{>B_1F}jiTC_^iohm>x_e@=UhW%d%{%hx#<{&E@$VfUM(nc%YX9uRiqTt<>s4IL=SXs<Q%dQ%4&M`^T4S*2C<eU~Swn-)q%Q{zyYoH#&ef`A;kpL9N7mYq+uaQvaJ4z7375423&m{hyWbNOwR+pAKG_ys`F?QO23(x8R1sKH+Fk9}mT>S(F_c&|QSWa2}jGJ;Q%*pwTl3O@gw;vzd2xk<^K~h)}AzhD-8^sZ#+*p|Wtc`Q#0;z+k9P~j$4txS755$1wY|F&52vgi*Unq?B)r-=ex&4g>P0(F-E&{VPT<jTjH0GN_`e3prSi$8}P?Gh0&dH;-cGw|vs%!}p0&W)N5S!$m=1A9i=ol`R$r>?BbfAXuwcw!2sxTZ7;f+n|{5r&QH_Zr7@2z4^Waoul^`G<lZw1`XN-Y}+@jw5a4!i16ub=DgSi~}F8<-ig<+=SDYBEdz?qC>3j9EX@(t+(OmX8|)vh|^b;1R)(x241}Z!)2HZH&xJ#M~dG?j##FsrGnvGRQU)(VFBAgBb6L2q?Fr?5S@G99{Zv;P57tUF$=&W|uZw%fMkm!;Z`FH}DrX1?HupMcYw3)8U&ZA};Kv&h^L;k$12Fa!O11z398r1K7ban&k&L5DiS1fzX<$8h60YV-H+u75YU8o6E6lsO;4ICf{~t&XyC|kD##y#4;T~MAJbp^_^M%)e)S}P>M4?9L7gfk{MdWW#<NkNe#a%po5QtNXON+!*bp*#g`-p;kV9id5G1v1%B}VCHV~%(hX~lHum=%<<J%gwgS_i28{t(^?<b|og<0s^yyXt*d1ArK7Z70l8q@@j0m76w3=mE<T5(&|3{1b!Aa2Tr6ySc=8kF-6rT3K=C<<-<HKVv5KyhGmMa%G+Rl--=*tw!6JQ0xHvy$jzgxf+wzxV?Ms^)FIa~$FRL^as59YtslxS&lmGjJb(Io2yCgP84jO^WL-MQMf$tYz|&}=~BQx^;L4UujAiNwdNfI=L7KdylBZX3QJj*Ln0>nVoi-7^RT1-#i&6~os6Cc`;P68#7j$&4`l>=7&Vp^p!?lL20LJeyZ<%MC3bf4)EeNblEZMw1o0AaEx>H%)}c+(311hP-8jdBGdS-MB~NP#ZeDR_~jVd1y&`MT$J4f@f>(1dNlC^$g3eTO{jFYBxTCg*RhkJ3#+;R|ZJt&(*HX&XWp<npF?TR~aP6sV0hC{@1j;PhQ~|Nk1`zFx1u2=KD+)`i>a@87r(IZ)Mdfg)4DT+iZLJwJn`VD_FNNyTN#6jn0}Nv}ZzkUgWlIO}4p~mMyHT<F@a6d36<0l_|@swd$$0uZ1FVWF)GYb0W{sfjmQOKXW<--LC}T#$gna1{q=zD9CGBs+{#;Ey^jqoJ04Sw-2G_3<cBdl<L7MygQ<KZK+B-LQ~!_So<$!|Bo@B{ky)|tP77YCb``IFNdqs>JP*MmUw=Na`(-gc6jl1;!Gc$^n%LtZ09;{QKrDwRvIhRUVQ(Xwyh1|fusknLt2O;6~c~TzRj+aq#YLx=dZRS*=-8X)>Ra1chHQJn?ZE#K*H@k`i*ahiT9Z7LTjCwNccyll#&{NLo?-Mz;YJ?d*#8P{|O1lzarpSvaIPObcQFWnKso&rFAO!9-`=H)BnyQAXlseRT5Bi$;ALW`-Iu5=Bt*JFy46S_#uu6i&cAhi}l!gyw#y%+7X{U6v3Avss2<<JX_ME_a`6K9S<%;Y~1+|_$OK7DtjP?z^*^0!V+_d89fzgZ1plM#u~L8WE$iq=VX$l_=jvX&TQq@<!trS8BtC=>j&Fzz~t~j4u{*ELyENy{`9fl5%yt%7S~oQ+opgg$MLT=5@*aGtIq%_2^@=Np+Qd~FoekZy!NiHkH>XkFKu>KA7b0$vMCs8#tc$cOLTIW&&1uZ-b@nnD$3VgJcT-_uTNAVtJp4KvVDQ%3X1F$m)8ePgBpmP+I?~T?v!I2Ft2Y~^ur^DD{}>TnUa?yMGg*fcgsh#ZtTJzBFOr+oCcY7Ro1;Xy!1a9{}AQN0Q6qREs-chszE4J!%&1~@*VS3JH1=0eS$8y2rc76-V&H%8!rUf5<djEqG?vg7zDo5B9cvbDCYmL&S#>^10l-uJ3HW7$HC28?Mi5lPNhfW0i?H$kvQ1+ru@fj89Ly-radLF*PPhnG}t?Or!zTDCgbk;bpsz?cr?SsI%zrkM+^p?S42D|pqs+XsL?pkwaSJjF=SKfBP3V^Ispl|fZf}U{tC^^mMZepP2iQ}9n*bN4Q1xJEOzN9GeBuLa_u5+j9Q*gQ2&W`dR-skk9G%%k0wv##1a}Eb!Pjm^0U_9@6!{Ym_6)SbpOeBK6=5+?~XqSE9%NXqcn_H)-J;{jM~6qIPR2AhtD^ULJ?P-X#qvgfbW{hx59?l(qoQnJz~mT1DguMU%(&hCu}WlA;Bhx!0I0F+|3Fu;ZL5TA@LjG(@*C-w<WpVwLVE|{N^+;>ZNu!_;2Gdl;$a?q_2_R)?pa&JAK%uBw8bj-3O1OB3(vV?p#l+v0{6y<TFR+8Q=CfHE>sx%cnjs0(%^h`Nf;2w>^sk;+pu6&=8IexQ8o>{RQ{$2XQpYp#`LXKePz!v-HeLvfBeQcuQ;`&net6>r3GQcKniz0q(z;WqXM@>*_OCBj^023cOC^kq8zbXoI1jpOF}v-Y0|M_T1ukN75aaU5^buUpaXq<jP$H6Bv%>zzqe>mF=Q}b$H?*yiTJK0c9smZ3benb`>9PuAZo4KBdPrAMz_ZLIMQr0kg(ReD;Zf)iDtvb^GcfBzeAS&(5D>jyj6u)M_?90V#41*OI}&a2|zzcG3^;i5P|YQC(ms1E|14$%E4<Q4=|re-xkqnA{5d{!d<FX*eS5F-jIUX(;VUr$v+CM*Bm{#(){8{8YPhH_@=6|9;x8xtM>6(NVz>@r|REnSDIY)J7c283Sy1+n7^&Q+}myyut0mcR8+1&m+=5Bk7o&kX9Q7kXMLA$Vm?fapx1GHU9n8q1=mD<4tcn!gzi<{aLTcQdQ0OLl$Vu2-Nq;45UHF86B8!8S-nxD0L5dz>l8K)u2koKY)(axasxgj^#T_fBS>E)^^KCFPcAH<e*CFt+fViH>o~s?WryY)j2dIaJc{nBO4&d4h~1QS=UdnXxH=6*%`>AGo_j;U#H<<GLRLTFcL<059vr4YsZ@<42Ran4_Ne(5fr(cs-K-)_Ra6VJV;A0*og_lNGS~aIg?97UInC1bWo=ZFH}P%S-*eU$|Ls9^K}a>07=?N_Dxd^9u0bp)&j*=3)Udb%*9$ve1*~casb$lVHKh5llPLkssX5qiHk*D0e(PzmCm`B_stXOBHJ|6UhL8Z4vCQ<s#8d1i>Mw(3O31&iN!surA<sEgk9CO)Cz`c4%$9A9UU}k&2<bRGWsV*r{VDwWe~OS?;c`;@5;*&g{$<X1~MY?3J^f5`;5`|n?MWZ@i$bfrA!Nd$`ho>BG}q}|3nOFL!R$2fiKlsw*h|`G>*>>n$(20Yr$WE;pP)Mv*<T%!C1aj9VS@Pq_SZtvGp0m=@s{=X~G=9q$gv%*Uv{(k10)zjZmGasD61l1LP!eyEc=jhW~!Q`==?nNXJA`g;EX(bzHzi%LiaK-ttJ7+Nw@P_Rv7SL=fUBW|>WERjp#4W!`=*tRgKE7b7f54K0J5ucZ@styEC}RCLpR^p+Q|NrgQ^Rp56xgzWHu<+shB4kb_@eqm-|`T~joqi3a5@l-1ZcP!H$ke%!vW>yA689RonhY`|Z71$Aj$chtQnSP%Xlhrin7P8L*O$|lF#?b|-;r-fKVwYmtui;528#|-GMkO)iXY&ACE}k1!Z1(1SA0oU!b9I8PevItGY;O-JsCKKV5_YSf#H_kSm2Wp`p32iYwU7=u@dh4}Y%{r;N9%b(2(s{G^@cxby2P}8?YYJG_Mx@<HdyQNJus7fd&h(+@v{Gt&wqs_ABox+&P(d$ru5VED-`_RFPe*#Dr`$DYGd>#b|KPkvatcbv*&%1Fj^KRB9n!in#q)uaHFv_UcM2L-bB=v>S{?esR}Sd9Jp-iGmSY7eP)_FA(0>R?8*>fTeG!QkHGPB9Kv1MRdf){L%odGfeNIv8T}?)oazQ)TY<!blHoBZpcG@=VvRO(E4yXc5NLh9?u`5h?M|^+TfcbI!6#b6u{UO4iw~RmK)vBTv$BEM26#`Y;?r0%66AX)?Mh3yl1L)=T?veZH2eqr^KZ)wCf8PtNit?l8VPW1RE-<&CQ|LB?=+m~syINSx<VA&z={=PZ<lw&w5&r+YAEmbM5%Ec^U$oj(%(rEqq_W6mI{I_Uzl(OT0{1qCgn1_NlmYPUBaKgS%#Jjw+3jzlBn}%>{A(Nlq|dnDAUMOf|Gw>^{f1$Q~#Q90(+3iud!-ljzRHqrh6&3X1u4b*~a0007j_v!89o7)7pqP0>ew4f@K-OFY^Fn*U_`@e`O%vVOn8o6g}~H(}G7DE8PQhOFO(k6~X65v5JT<e@g$))QJgYBR1_UW*x%fNgd(SB*lilHj4}-_>)zDlf5Uw(s<%*L^F~&lS?P7g##*j&zfouBb;Giy*Q3JLP(3rP|e{_Ba+G9=Tuo&Tys5X*H(H=3Yqo~_qoF3?=saxM&)b4o*``MgpnU*sz;XjI;7yPBxn(2DSRcg2~DY3ppT*VQRek>&PAAcXImh+?#=yUk$H{`FHA=ZIbdG*FUq=^TCk2vwQ4sZZGl29pWded>V&zq8zr0y%|~40$`OyARqDW4_1UI&p7f1SQMEAua3if00{QJYcFprbzsLO_TgyCLvxhCSqNIKWTS4y#@BT^=@iip<eR#m~wmL5S#cO1DYO9Z-7wkynW#?1zC=H@y28G0KCKGo#1PVsobu<K!vi+HFeIG=u#tJjjC6JXZmp?VT8*xfu@`{@0qadX^h_Q%B{!YRdg6f8mMvE~IFq#FpwUfz~c@Vbk)H6mH()y^W0&!6ob&f)w=L3QyY2Z!5Z%C&&i^ZYlzSLhJM&v^zk;b*NeelNHC<pq(hU43FNhG>siv^o;Xp}XrjXk4XcMLk2G}o<5FTLHwd&PFYqwO=U`DLM?CNY+xu`PgbqbVa2;>r`jCfeQKx?y8C?J`ctl)iqW!x%Tg1*hh<^d|zxHJ$_@@9607F_36<&&lur7Uu5NHs?tTAXuVKc%V9L`!)vyV&iZ5REJz-GI1IX4j9|nN(GKG=cqAS%K@N7_Lm#E?H(FpnZ@y$`(Y)t64Q|jRdLYW)}w8~{Q{<3TN6m;=T&2*z}au8lki84y2C1QxUN}eRxo9W0JLDS`hJwUaHav7)#OCO(UY@!4TW+n0+}VzI71IF<K)ik4KuqV16Ub&_xvifayxzOgrJw;d4tfk{vulU%8x0dcDJUMFjg=ftbqxVa!yQtwm?w{?J$*vDWbLeW;643ixbvQpFCmal@KV*O)#o$6@q$WS0O%~0u}%jj)I!s;;Lq^n9sJcF^iq_=jRzVTi`Zs-j48yDp*Le^W0SYpjWz<f@Fj~i0{wlT6wd+=vSD+WHPl0&0-H(S7}9hVl+eSEJWgLfdvp_u9mfc>58g+F~rqA%%7?GHD;8|z01NTn+9TsxOvn~-HFWYst0UOZU#D9QP4^aaJ+}!7_6M&+l$B-g=Jh}tV0hMQw<@cC8P0d;gJWj;U47_jRuZalVZs8IV4Uq>i@h$mr@-RTYIpaklBFo2M*#%$_$8Wl@#7YLDa4v4-JR&Y`rSjF%jeHW>nH54yydp0UCKgDTr>@5s?B#g@eQ?Q!YtYBzak})tOH+<LDGwk-Va6aMmR+U+4f%=lL$6;g`2@*(o?2DMF@C#f$2AU}>yNN%@yWwIChxKxX^|bSJdu_E8)}02Bj+=Bws4KmAON-0MP>e@?tYhtPo-+ampfGAgcSod)XZ5TW2f06}w5rihsLk!Z-a^yULi^N}Qfy|nvJOdXW4(srvxRIry&n&@n>WFLws0}0XyL?=b;EM=YdGj0s(pKwu;S4X1~9(o-EegWjsYn&dH01CxYYzC$!ly-oP7Pj<^{BhYhxn10#%7TEASmn$m%fJ(eob*72I6dvx1OH%EpOAe^oJHhnOU`jkoY0?5CBws=usq4Z;R2T>BGbGQMRr2(gLu;*{mHE)e@QD$^tVgyAkL1VA{~~gfg1uW&U`32{N{-tU7_*(tpGj^osu8W{)QhcC}D99w_7vV6%G(4N(icn)ekA;V=@dMWGAEcSerJ{{)gg#dhb>VU?TT5u?;_tPS;r=8bGDEo|aP>*!e;Durc?e{pjk&cG=E!@X(KXg{6d^*}IHMLJSI^tK8iVeG?1i7hX&jo`GlSrEdsktRP@JA!X%N&p5@q0Z=_Jt-fX2+D&P}VV>?xcu3aqC*C*m{!?a6SECDDgO6Yb%Bfb{pQZ8wRPwuQ6XW~G1edv}8FEM#{5d8-@~u%^^tlb-haWpchH;Yj#!V!JQLTz4l@i=NI*l9$dbX2EJL7K0L>EE?N^ki<ja;W~%hY7@&K?_jpa=b0NJSYav*cLVSaLQ>6U?w6F6<!@(SCAEkEvKhYYa7D#08+v66cxA<Sj%*<wG%LDC6Z+g3sZUNi76$80CzKQgl?5QdK>AMTLV9#Oz!@_zAT;c*_)ko#7dbjiYLvH!_br2Xb>?$0|<)elif|(xQWms=K>>4%KFBuoD9tQ<~&+iOz$X3UrE_Iv(&)VILvz6{LTBYK|mBmihvqWZs~;#<vC01pRTWDDWducV{qIob4{iL!Zn&LUb1T$(-#c@A!w1XCM(|{1FuHxo1$6b1o;`T0LbBe4)xXFn-h^xB#nXlD3`@=|%+l+I{gA$!F;q;{L@2i4ab*M8!YpPPyZ45x!VL@|Wkh-Un7j_;UGJLT6AV)ktV7p_baj+eSMU0lbfZur`xKso9WX`MmllG;QvW^R1H8&#}*BRAa#noamKowdlWpNU`xAO{eixEE@Z~jj7t@RBI;|<5PGDv3MtH0P_Lq_F~W`tZI&(*s0??RsPUzfYtga7$}coFi-$CHq<fGj0T40H8X_>r8xfqGxyVq=4L6!EE8xNR5Z@8uB?guM#al8#f+BpKX)@ZV|k8bfw8ucLtmr%ao!3tX`n=bn<fHpSUOHA;ioniU74*L*|WiT<KxerY!>!2MAMk2TI<GHtEnL-)6}*XI1#?SW^os5dRe!}oA1GP(1sfW>W=_Te%71h0v^@H9z;)QRQb0`uWgI!R-+5c#_>6ItpN$j27tV*oW1ebpgmnClPQqtdcoZC*;c1hH(!mb{qPEfLC@?<Q6&|q;Iu<EgPHt)`L=?_NJDcpZLgPl#SIVsQS6~HEaTcAZs|%%Q}P-8MT9bmmkcX4D=s+3GK|Q%s)iPQ)?-a{Q7{Mj*etF8-8GmZh2^w@+32rY*<9*A2-}Ji;C)EpeE$y725oBcjB!Ut&`oQlTYaiy38xuZiohd|`0XC7vlC`S4A;VszXA}-4KAx3q8s%Bbdg^Ow9dpr<RfCncuYH<!e9#!?>}5&_b8Ns_Q$Uf@c`I?8$P<UVV4fTfZXioHtqy<zhFuUoh|$%TtE|p4Q-Qo^&gC<p{4H&<4TkzCAB&=>G}kgQwtU$wTo??++w|$NvARx!{j-GL1zsdvv-7rEjKfvIzXFchM%mXjf=rXAeS(KE)LZ&+7pl%PWhBb0psfIhLm+qSw#7R<27hy&@hnwg8IEOAi2ZUGLsv9RgGjSF|vPX-upoQjh$7@yic8OV>&9qwl%)NNA`&|1fI<GsK_IISx1U$H8R%VF&G=(VtLrxtS^n^`3miDRVG;j;N{%XBm{BALu+weaV<NN>hH`L%r3kHXDv@SQ)$S=E&XR>yQZez2?t&6CssgOv>JZf2&g>~%|KU(XXJE9KootO-RsxM;_yh!E`j?C0D@8^(6mViAo097Z+hRr9+C9W7qQuLGK_0ne~}3u_3Np^LOqsv<;n>NEnK|ZSrT>b#y&v}d$GmGI8C;rH26w3K#&2H!w=27u*hlO3~=bsQ*^@v&I)ntY_m<+p4h@Q3_LE|+&oAw%F%y)%pY8@o1vM*UlTKY;4YmGeM`JtlZ|M(dVyPd?TA+o`i&2up8|DS`SNorhPd!Dl-9}9ZBsl-A39=dSD%J5E<zBukpKE`1tVgUyq)FAB}4)w1_(ez(og7)KbbX6`p#G3l*f=0&wF>&>d%l)yEZEGKRtJGddwN9oIIR@09uhM5N^T0o=dn_3oJ6)g>ato%m$IVVW1h|!mZ>UlSpSujPTz<^u~WLF5MY<pA}rjMH%{@4F@wp{W(&pB#_NW>P4#xzG0)4PgH2bV+w@Z7M&>iZ=A~*go9%<*{!tclD1b=feTRuCB@hBS8yA5pZ(N_7RxJ^zmwtr;56G{DaIl<q25{E9?~x85I1})4=mqT58FE$yFSkBT=<dE8@yD-#ZyF3HZT9dXJ}v<T0+uY10<9l-(Jmf0OgWz7b5$2PZY9gCRDRworygm6!&W&cqhsk5slDvbZa9J-YSJJaPXPFYO}}w2HlP_j&w=UA&5YV%p*d5+JJgc6q<1bO&WqA$fpz&t&d&2RO1hLP=e~<BlGcOy5`T>>r;2JRQr6rTkKRQ`&3uHyZ#YIgYP3rYWL@JFzR%}T<l-T29|4pT8Y6lyDaz|PT%5tgqH=b3Reb_s1v<MoiuE=N25|728P)f^JOl?CBcko8RZ4VLpFP5E13D8#%K^nU%cTIvlN7OcZLI+75WceM_sH$#V+6HSmaSF_(WwrV>HS&%h>Y_LYzSel0sop$6C8-+p8Smbaf|ficn=@L$6K7<KfOOS$pQ<gxJLpp%|D9Il;2Jx25vpb5)xchw$Y^-E)%O&1B29v|qjJvfKGW!uj#rWQj#I6r`g^0fz9I6RVWMyK21F`6jKcC1t>9t-wIwROYclowW?VizPAU%?EuEYYftmPioZhHQcM-K&_|W*UcO#K1+|Ikr$L|2_kI0Uy@85P+j!3NrxD>7he#cs-0h%Lu2DHf<oWLdE--IX9FPe^e5q?wd7Z0=bSGHzsa0-_rX=eJ(UjdBG)}SSehZ2zX!t<x&gf_!f3^1A9M4{AW%U(JV}!sO`tf+2<|cPSoGNTUwqjD|6LRz`6c8rBO9?`2$8<Ru?9uF%;-phTmu-Sd|TfiEDuh=#~`KMEdn)FZ<OdUAHUDA#+y*i0;KA?_pQ{HL)ELcID_(URA0pSKmfn@(^l!BE>j{mP0{HH_?v7G+<+o#>9Ggs(0fO;u^WUZ=le5l2G2Qud~2X6PoAl7<TD<UJjRm>ZNx^2B1_PIIZZI=6uQ`!9;LNYwXngESvyOQvD~A+>BH3THF9RpM#5SOx|{r(BhQd?!?FdRh;`0K`!3MkS!9k7`;MZ>WW?>{irY@7$Y*xH6rX>R{-8dP`U=kbYe(<)Xe<w(<+L{IkPQu193XhZ<N;Bi<0J?0dOSstJj5c=lnLPGQnTdN3M2)8ROrd!qetjy!;k`PJsu3yvT9&8<=8oWo0(3mP!{}rAFoD(0tnFpc+snt5@y<r%X-;zwmzpD-j_b(n`wb3!IO>%PUmZeNCA`%SV|n}z^8FGj0B)SJj$SsgdSI8Kgga9314(}t0~%IV)Ndu8IdUWXP3iK0oG~A5xbTv*11(@V`00L>u2Z`iPS1(yN1R6XfzHuX*6m5KeJw#bzb+Ysb8LQ^K{VF<1!d6{u~a_8o`k}=NaS3(60*Je*cuL!HVNe$o{$`7^37bW3QW6^V7O$XIv@OI3vVXXbFHTL&Ih?mI~}btAhLr@Wr9=aRO@F*Ts<v_ypO#cx8~KoGbuF)ShN{y@AW1l$7d1)D|J!j*c6=v!LbcFSUh><C1;UuhMT;D2yrQyx+XVJ=jUic>D^&El_vzO}f%9Oo^?~rLW+y;K)|cd4fHOzn?w;Y(<1YhAiEGAh`Py!U{jL)M7}Ha_D#zXlW_dtJEFxhNDYN#+!9Q6xcX%Y1lptlcT@IaNwTRkHm8g$R}b|cDC!~GWEBvaI+ge!9WUm2=X--QRR0;;LFOUPu>@f|K}7D@R1#3Zqa#Ig9dS%LZ7G)k<)Cb$wbBcH!ThG2$Ko}3Kg8-81(>xv*E%8x2t+u;9ODIa?0FZ$_~JBd&X)4T~Ov6uiclGpD>zo?h;TS+7;^8Daj<fB{M{YL1oZbiN_HO7JGetm+Gk0q&C&HLQu%af2%gkUb-SG8wuV3C)F+=RMC-eb7<wa8Ph%#g25(Ob)KTQr^AGI>FUrn?H`!asuFkdL@7k?T-i=R5W^(hNn@{)$%ao`S-hiQOeU=ub>%Z)PYa`Dy9uyN|ERY7qfX=DJmOmV8~lN2Tvhf4!0`h6EeplJ5gmqB8tD19*Sdh4xgR(qmuGZ=X2z(|-808NRxC$#k$Y;RbAhNIka~k@a)QwhyxbH%b`YLXDch4`5d?(w+oLuR-sOa1AZQ+YXya(^_5W9M`jK|n)eJQO@Ud0}gV$tz4a&wE_DzozU)6w$H@0%PLzWmAdiMW3h=EAd1@EU5e=rcB`D!J1)x0M=jM2n=LnVwV{f*qC1uhh#iYLkl0b~qWv;?mJ1Kh50AFWja+6I;O9-TW{b~b?efqMfVXoYyB3sdBen6Kkxfv#>^lDAGRA|Cijj0rZkm7@zM4`p!2sdm>AjOg<M3)FL;EnIBwxSPcvI96Z``iLn=Vm*{t7DBWO;i+&wF|zgvCwUHz`FC(4Mw=elC$KTRoYWa_o`T?(cTs1Ob0JO}nrM_{Ot^#^Lfzd`Njsq`@l#m}L22TOavAWK)j?l5Qg#1VcKO<Y)l${n<ejKml1Nq^LOevUPAHM!aZVF6ssI=W+LaO)CAytC?f>FS+*KGsfXnj6zw3hlEO!XCl8paAi&Z+VuwnM8)8x`7*o^=ow=PI9HinW&xqHFP3`P(@Mgc4sTZ1w%X_?ya1?bH4qM)K+(wH(jtE@ayp3QkEb2ctkAg|o>*Mky$yOwLuMZiG3odS=DM*k@-vo$%mm>a!Z3_F&~!SUM4zKuxn32&TVKba0^%m%=VEh9|4S|V1d+O-r=9y(iRh~TLc%vx8E2<Sj>vv5zG4cpamgiN(%A*;K0uk~8P^~@u4pPvC6h9U7_d@z{ArvQ*-0L^r-HcBy)QttNf+qN$wJ2=CIee?qHrYE?53N5>}L>8jf^LISt|2#-)jIpUqSxH@gse5~j7q1Q+E3XsengYO&YT@IvsArmW631!YD-b?M(K9++X>e+ddPc>3t-1tpKroi>jpVLyK&LnC)F;{l#rcVC9hK`C48s!IW7{`7zb!;DA5DZB9_wKtSle)s>NH#Z>Tq4E!s=)ZLjJ^U&+Bq)ovOkBrQYgm7V3LxwY2vnVW>LJHc|~wi#qIj$6Yn<S_Eah7^h81rQ~LML+x(k^^#DRkEIW=55rJ8l)kbu*marQz<i+HS#lvDC_T-Iew<t5zcyZ4&wKJ;DxuN}Yc7#a?a|df7`*d^)Q)0#62Qh78^CJX`)C_Ga=1keGgt;vQ2cZb|BM9`3qUXF#p%=;B!IWzyIG%%RcJgg^&u`J-*9VC+1AC(;}&doqI`c~q(wj&)Os`b(WvlL6*B2>B5&Gb#66&;)bX!uev^YzT-J_@OsI^#!eWp^!VXhzSaf!i!RRUwLkicLeEq7@+VcMiy`Ope{A!9w>yL}tDC5I$H6bupx+L1Em^m#fy*FjL1D7j$%=WU}U0a`<i<r2*lEvCMs_B+-(hqPk(@v|>_e9#c!JD+PZzhs39D0loE^DoP+i84KY1SQnheV~@PyzE|gwbO>zK_K={^gBrgmyNcqeIs57aHcF6`a2n$7fB0_?Ypb9L#gL%cwF{T5GT$V&7TN2vA(meO0qM9zN4Af$~>~myozOty#|dr-+D$Xc#*!#I+vODk5GHL+zRQh}!X^l<Oq9c+_RAy0yFg?tqse9z>^`Je60D=~5E|^5OQ(;ztn!JRoum2H4c%63hT0h99ZOS#g{mpF8cQDr&cll|v+a2oM~o<0C@UQI?T0B^dLh*X*cbXkQxwP??brH%KqXi-3GaU-a`;0b*!NLw=PrE9Z)E$6jbMn)gA4f-p?NhxZ0DLZGr7a&aKL0@&QuHXXbGSIGh)3+~0C!ZUf<AF^Wcp-AF0X55W(;YIU>?yL0Vd|eCipa3lkVirPN2v+ixaYA8uWDUIbKaL}0?U7A2Hx_xa+`>PY7X>+opr{w7+QcTW7j}P4YMEI0nlj9?1F!{FPA3{5M)uv?IGFXpHCCtyZ|5wotlDfdO*yhL(S3Z}R!A_eG5z~~IhgdnI=TQfAeH9H(4=-y%=3?KwuXc>3x$zeW8rbtDXb6?@bT2g|3*{`$dbeaVd7hF0wK{cdn>>s)UbqOSFg8R;R87ob6f$WJ(INw72$C$8umkd$c)~f7Zyily^MR)0q+jlR{ZRxX&lC8V<WzGcWU5+$S+n92gb(2P_RZH^bxq#4Zr6IT$ZwVV^rUDcF{yNY^BU+1X?h`I8@+nhSLTx%wWO{GtA%)HXxxJ53<Q-`;`SY8!qUWA|5D%g#o`=lAs0fZ-&@C(&UH#QdI?WbQ)Ev3VqbL4R1ttckfJTn<O<M7%@c>X4n|R3jvM;Yy(jP*K0N7R1p#F+piaU#8rHj+6*6M>-M_6Ds6S=+-f<oZaK;Q&&io{l5=ZbGgC(PQ?GI|-A93=yQN=$oabSgvs&k#kah7Up7a3B<DACpQTIn@0t82Z7cq1?<Rjx6`%rBd*>ElqPm63mxE9fvWZ*U<okGG3NU##TAjAhCti$nWN3ak|iq)wx#A9VAmL>$dG-%MU!3OlP39&*Xo6ExZa1Myb=Gus85Mp%zVH*r!0F4YDt%LYjArlMaeP$lh02o3dGGt&OGBN_<pm;1R3z2v}gg&hS3a~(DlWD*qMCbBMD+KdoG7X0jnTDg0A|MRV<X({th;l+26O2D3K<S`h6o1`+dXS#Wb3rEuAuujr7%K(qNG#$(0gYHDo)8PPK?4T5K$&I}(#Q`ItRkc{;=w)~G*sBPuxkTG2Mb40L1Kk)u;HXs86C%tiDyJ6BmzpYLO?=9PCi&h#KJ;09IOj;SsO9p5l;x_p#g<ZEKcWQ^XY(8i+My!Io8M~#6tq=d^SWXQamF@JQ<6W5A?Sc23Z{10m(=yzq2{{Sg{HDNFF%oS_N$Z1(AZnJ&g%RK{2@q=ZI?}jaza0_9TJ3^!Oo6*&U}it6D+u7GQ1?3n$%CG@XS1+b(Oz*II{caehm4)~?d6Un#{t!MZ<68@u_Lr#!Y%Ms$TTBO29Q$2Kop(!LY0*UEpNZl!mOvMud*TwQjZ{x2)O6^_+=&N`(;hr(Sc_nP^Cy!Bi9wzmYI($`x1e#1z=bMvmHgZu5{5DKO=UpnoWlAT<+^Qru?(Y)HMSC_J02s0jaSbpPcUe8A0L=b|MZ|7fsmsHX_Wm8LUqqSDsUE$V0+2j8y@&PJoi1Ah{Ut*sOzgsyg?<?P&kj;s-?$ad=$cr6&oK8J(=~K>SK)$ypRd;G-6@u$tf$09-l}_w|eYex=q+R99N%EO!*C4pQaXO3h;AdMLk|vNLwl_kOJ!NN~*b?Wg;Lb)J;<>b-RC>?%D%9wGBTK)XN}uy>V{H4Yrt@XTnnP4L4IGB+;53|bBBXZNvwqVT$+}WhrJk*{ao=et^w^}^=4tECV@gKydEPvqZjWcg<ndhXwb&Ym#%K&s1BeQ-R(LRk(jf8&4jn8eCbg4ZsGz8rn6SX~2Zgj(nphe@pio-9sYU$KC1Skqmkdhk*WvWACk)NyhLLkO21oWlpiws|KP$J~^xvB<pB!8Bu^#i;NH%sanQB^jZ@xFZYNI`hsT+c#8ox<#^z5EL4O)Gp5@oEi@}^JYi*+!$nmA1*Y!lTd7tqwXlBiI5gA1+pqroa2=jUuqScRr&JXVIfgQ{F*lzc(yXlvs~FK+|I1DbNA*573#F`+beHI*+7lBiRKvYu5z5J-|bAOvOgFEC#q1p<NKyWmurs>{q0Q*22q*0+SUyXDlavc{S|b>k%Y1bd?vwKVZWwMqy}-e@|7xM)PtG*Mv9;q*0Cs!P<@3uPp$8uf)WilbLo<6M_LQ$33D-I=H9liOt(%cP&$W@;42kk5$JWMGwvYILG73#m)YmB}sCt7|IsvE1!Vn(q8M?SWuOx7Qx5BgQ)&U+H$niD`}Z;`fR%rFj0G*KxZ)mGxeXtH-bI6E#*kC+1^w6cd%&3r-=YOU#t>N~aSuP6}FSl@=2-aY&-QX=|yB4zaE@7^Z1z;((tFKaJ%P_N*Mj0U-&-F|}!Hwf3#!`!33DB!LrH@PIa+64QC1+j~D?L}a+x^~!7Oq}86F<;3;v%NuQlZ{4NDU+cH%)!)(zqx_t;d*y7`7F>cawH}E&pEr^o-}+BH<wKFyv>i+MG~SLf+9?`&d<StjVW!bD==xa$hz_V@w}eRs4nqj%Dl#x4Cfo+@LnXF%KSqy-uLMnX9E@<8|6WSU$C=PR9GRm|&6*`5t~`1vK76E%36D;~<z*%)W(B^O3Xc;%F)u6rP75z6l?@)+<KPk>GKzFYH@dnmj|SiNaDQ{3{6;p@1tA7F(sA#f^2!e*leC9Jfup2R_+yn-ed=j+q;pR9;<avy7j`@mG%)Uh13??%0}BNK23j)VorC&-6tX%h#OU-^nDr}s9Z#$HbrX|Yk(yFVo4^F=1wc*;@5Nhr)vMKHsVY>6(KS@_pnYhtP}aIPxEJE%94?vQ@P!_gkIf~ZM|&A>GlFHVZtH0@#EK3V7!w{y4v<wa$>PNLjyJjhu>r&ei>0Lu4;I;-%9;tqgULcX{dl56mqaK;p<F0ezMyD?CJM!a<6#N)gqbG&N2yC0E%x~HO6OG0kMZAYiDld0VBbBApQP>ds|f^-6HDy>>cqIdX9H8>QLQAbOjy#9qvk!Wety%(6gV!#(7rp}tM^mc)qY4kz>E*6+shXU--0oG7jr{|4{R@fMKa;Gt|YRH-hFkyoTuhoHBlRy>OOt5{arcZ0XcePGkv^m)wBP>F27A!<c6@XcV*3eFc}9fvbU+FqC1=3(Tie~qD+%77HY9F(_bdaBTql=Z2PqmWlV^X_w@?Xw%69{?imQjSluZ`AAZgN!J)&1h7TAI6c(_>50^wnp(CR}p+6lvd*0d8OC@b&lICpn^0Qc|EorYLXN-5MJGd%`b@mI9skr$(qz<pvoQoggU@Dw-SD)^_JU<;uS-};`EAPtpDQ_dW9~#{6w&|r>O6h!wuYK>OwMX@^L+VmERqoU%wXk0<6wWICKeV#;UZ&EdX&rT1Rt}r-1LGr}e!1YwM$TF54YJRaCyE@iQOuUNN2^J06Ut=cZN#a9lBJ+z*Y=&(p|q~cMU7>><9kN@*gH7f23oKH0Ej9ux+KezlBuFfB<h9l-hZYh&qk~^G?lkOn-y50CVw|&qpP!4X^oa*8D+e7MwgdLDzE&vI8yiP(!F2hnc~Qx3^<}8OGIaY5xsNorKIEwuI{kH%WIeXAy==;`eRKSP=-wyCY$TnJreSWT(W7)W~*9xv8UW%!}j&T^wma<;iVsiw%^p!lb%l&iUC{G5sm0%A&v(N_bU|*7CIT?%w$?7<Nn?wjbhoeN}4~U&nGSZpCod2x9FMUMzEaH@AEWCiXK19SH4Woa|gMD_Oz``_!CNXC?#@e!umetly>>bL|M~@f7+^0Ei3&>bxP`&P$DJeIdv<%gq~L^C=--`)hm=_|No|@Fpso<9d2jCJa6J~Igh;B-c90pSy4T!_UiSCdV7`WJq+2CEA*;6SFK@f166OM`szUtsD71rRfqydwUH8P6c{fk#H1^_E3X}XoYv=GJg-@wm9KAX*Hs_V3g?aO(BXYOEB04u%iGnCc-Es#uZ+^#>oHPmn^rj?sJ(s{$kBHH>Gh0lG{(Q#NCSOzo+Tes^&feiWwh(NEQ(B)nSLdW!<l4v&!nxJm^}I>t#fzI6Gcnh);6uz=)I;iduc^vJ}{{t#zYa`pUe`$IG7{=(3^7y5@Kz&CtjfSji%Ls4dF+Gbz|-Ii1uE^_#TySiIU1V+;c8G2s!SA4_eHU<Y13287?A5Sn$I7oe!OUKcyBnU@OG>CJa<K0(I>m36lcyQ4j&=piA;)dw6)%EBjIB-i#A=knSKqI3l+T4)z8QPx>H%G{{Bwlrxo8$(D71fVfV(3zYCC47L?@Vy2^@xD7F6u7m7#I+_Y3)`mB_Xx*K=bL;L5Sw#0m#vp30MTatS6x`eRXqR)=c_fu=sR1CsK$<>TI<Yj~MulbgBvs1iGa8+=dz&^n@2jMjHW%~sewEhfA<M&cTpwN(;QRgCbUQn`^!V>_mHz2tNurQy|I0Z$X57p)50B=N<CH2iE}r)Qnj`8CC==iVR|>V!RSIQAEJ1<(uTS^r%#BM?nO3lRpx7W#2qRqi7~}V^M4-}sL^^)L^uSgW?R3biJDzfYd@v;f=ydGV({>yCO3B6fuGZW1zJH2A=)3=PAiO@Is**}7ACn-xPQP~;0M~teD#6R!SSFxKCpooIp5R{EB2i*MODX7>uS1@UE+#;9sIXE7hYlG|0QBE8LO=ivG&pd0DDUWmb}$7NTrf={*(@l*gC^+!b>$0sh}wfYAq6XtTGk;y%U8}?gE7$xi;8$Ja6J$KsQ?kQ2}~;x0D*Zy1r?a66}AEyh!qwkP(TDbL2v;NMqmL9NFZLYzzN6z2VzhiFaiuJstV~BVyW=5ZX;3tTKSR=%XN>kVtKEmq{1lWfq+<^hla{1bW+?X#e{nAqY~XBVq!TdIS~O_P(Tj^`YYsw>bFpBiCkDW#?Q)66_SdgDs(tvQ<(Kir$7DuUcc@=8d;C^`!lr=<%$azJY>+Up@G5hkZ}Q{W1JULUYHi`FC8j(Fj3bj&7G?@iTgf|MD3mXj^y~SUBvE1+--?m{Ho>76|bEVd(U0@C&lvXyGNWJDVQ5oQ3t?MnJc_iRtsf^Qdw<ZIDHBIDW%rJ%!Ey=e0{NFs`&}C=GE!5%6EtLT@uE_oRS8PgTuH9*YeWGSZm$>&ySRq3W=}rt&}#V6;pAAtPSnF{uX;<uMcIjvOYZFisy|V?{}OPIv+RoJELc&Xq~?FkQEeTFqN3Z3XK@i!DLg5KALV0JbR@+k;*wA^}7KXdv=BnPPR{VLMjD+8L={`q*&Rl8UX+TgFpZr9wZXT!_i<k7$#Yq=?Bzd2vo}tCB$$gBv9cPMMBaTW{3g=ATWag1_1yla1%>#&XN~P8MaeIteAwLn<MI_)a}365zFlI74gyXUV(A6ZOY5T_RPckJQ~Y7KM8^-S&eme^({z+zM?mrPSv$#7(Oj2fsDTxqYKk;uSv5}sRqsw{ujU?V^l~KKv{3$8=%-eHq2(Z`~#4S^VX7P=oKa3Y3Fe0$z&dIO0Zn1)caLUAh3YzVQ?AB^4%UHmset^OUe|6EhG60r_8wN4*s5Ra<axIQvy=eHTA0Y*|P);C6sLR8Db67f5t`P@^s%%^dfMBj9xzWe?7Eu!zqi@18m<toTObn9BG*nwhjZKK<7T7Y#!lFJ|rcc4O$b>4Ol{S&NQb&cY#IJ6W=YEiCHhXdI<71b&iTm<gh!#oG_HG^txVtT+Sc__gxY{H#$`!Tba{H43uDkv=4(gJryyN{hvp($zE836=eb&52`7Y%@LAgnejrZ5JTT6TbWI)Rc-;;S@BI9zd2_=47+^FUqWUa26~_>Rib4Fr^)~JD+&Zp004>FQ5du0?2u0FWLN`9N5UaPKR8{`Cn=pI&%{ZV5!+<)Mbqc)20V5fJD-#rD7`?ggnm1K2^=k@0XEx6U0L@z(lJ=hUFzD2H1|sMpRau79atIFB+{Km%$SH8&RSWTYEly}HC6ZoKYrDEI!7lKTC<e6T_;|{VPQcd-KzX(DfrFaN5@$~%Be5K#ZX}nKN8Pqeap2@zE{b%7o)ElO!a;7(=#>qxiTn<qJN%f*q$enstd}joIRKTME$Qu(cUK$5Y2S#JWR=v(EqZF$Bj+75hpbPop-hz@TlR+AGp{Lq>~7If=mTJx0%_HayPi0$fEi;x!qvg*cnLsH@NbNsX$_l{-0)W9-KmDA)`rC#%lcO7??KPIoAk7O3V_^CYc4A^7+7TgQ7mUI9qgpWrxASQI?lU)t31bsc5O3f2B*(5^E@`sHs;BYg?fSEE^AL0Ope%Iph#tRw1o(NDrKBC?c|G?S1|sJBqj?tdvS9^wj7{9C^!?PSl!$2{fXn=?;^`ANrZ6z`@;mb0kazFs%DCNRwES6W@aw0dTJTo=XPhrL0!T(VgO(1?@*-u1okE5_l6L=-wRoYK4BYUlLqB%11yTxgR~s{Qet)bPl&UM=lEw1gNQ<f(ii6TZHE+5O=LG1}Yu2mg7dyLrOhhjCN69pTiO-H|`qrv2|_`Msj9$aj#@-1c(;eV45VQuqzK4M&?dCZ&ogk#&Vl&P`9L&0~wgXoa6{)91R2`|JuzICcSASu*~H>G3KW}QfhLBrS?OBqx$T|x3kR{Qq5v*d@nM@O2>C*9tqAG&$65ID2N~Yi;eQdUj#B^kQs3D-88;~IIz7!ZHfHvN-6m7B*UYFjLzBdmNbp23+lIgIO>P6Z*q)Ary{Z%GC(X_`Y({+;&H5{RuO#iwDC_8Ht7vwcfBp$J-+D$m#Iw1Bn_OydPYoXo_a#Incd77MD5m@L%TvsG3O2)n}BMb2L_YEJT!eooDL`Cr(y>Wis$M`<Ne`I+y8}bhSxdZbLe!Uh%V(o$(u<{T>dnTNHY)vRXd3#Q}`WRG9YP|5q3#@t)M#IH=i8fsgQz;s)2zKU^1eikg;6uHrn&r9Pu$T-T22vJ+pa2elfVR7#hVDy~3z%sV89-5|cY&2*#Mku)F(LrA^DfCcsYhMx!!fc>RC}5jN_CJ+Xe3XfxR_np(6vcCPME-&KU~j=FxrG=(;m*j9XBBTbFrdQeS=Yl=6>dUs)No$eu+{!O_Ye!cqsZ?`JtkNGvmpfiGEPoB89qHW7AK9Z7>B$U{hq+iUH<>%k%a**l9?!R$PF|eOrr%tzYl=R^x5!QnDY}}CBs|Z(CW*sIc-<tL+;{|kwXHQy(rSj6n&&k<bQO>enLo9};olaDBc7?YSgKWRwb|LBJo=-(#%b_&UJe|JCFoC9huTd#|62hCyh!M;-a#!2uwK%YKS0DL?mTn%674esLm0I5QEYJ|AF3QBiK<upe!J{|FA8HWwSh*H+aTpSlbyU6KcSgvtPH<n86}r!d{LKXVrmioVU>V$O;6P_qnoNqFrXK3E?tKRQHZ$NQyzuQuR_50M>149-eu%u8xglyDD+zK8jeLue&!qe1RZ>@7>@{o|#ojnz((oHe927kD4o=Z&KgFdN_vevyo}1?!T@|yku3r|ZfkLj+8*!F-Y}~IuYPsabO;$wcnXeXV!NdpENl$tDU^rl5h7eE^#kNW}ANQ>wYK)GoU}=SZ`bUF$*MNL(F0^4C`PR1Xan*%f1g_$K$d)YfWP>Dw;M(1E#bGSU%;_aCvCIZ%A+QTP;T6I#WesR)#k@}hr%7LL-=<4LTNxkvuDt>1!i(N~P%>GuDQzw5si>+pl&aJwXq!seq_BuK9ykPmiV_}jV2Yhsx5?zm#0aHhGsvts&|NGq;J=FHnT;!!z4RJbSL3*E*op5x?)y?|C4`1gbV9_cpX&qPTL`{IE)$&`5`q=Q%>(J)JvNjm%D7|?U;DU)=U;F>z7~2jY7I$by)3M~!5_#Rk9C-5Mv-Ab;gcg;7_w0oInp0lC(_VGrXB7d?=L3Cc|~I?kGA4b%|)7vZANfK_*fit{jfL1=Az)Bmyy$QL_$l2<<z9Aj4lxmI^ploFFGBfd`OK05=a;73X8LjLv$`1m3XJYI}n~L&H@eQ&j~EfHC}8Z49n$BuH2{Z2h>bpvtxnNS()+CgSc@!^GWOuZ_`u0FYakXX7QX)-Y03$%sFLJRWGMD2Ecw)>ntW^a&$v=#CiMqGY6S5drCMMGdrRp8+yLcm~MTgeXtu6WQAE{yOGuQ6cyNW4e*~p9ZJfFDxa*JpnS8Cu%OHnS4UqN_3-Ls->>j-Az`6oO4$0TW`=}5xO<MK6J-x6yYg&`1W<YQ)S>d1w92igL)DC7Ozbc>aeGLf`Qv`XyO8FBZzLkLs;vwhqh#yAeQ@6o5v6&ZEEw5D57`Ew53cn&Zs!vg|Hia}$`b~y{-LFC22n|*myU}0Bfa+7IBq3Y@N*dEfj_V#EU%Z&k#iQsX9{zA!uDm51wuJ1v3sVxcKvxf=%<mXPYpfhmjeafOKivf=^&l?$BV92T^-jCDMx5do}XE5tVDhgwbDfm+~vDP#Rj;>(b=YEJXAa2?s8^uM?T(BPy}k=;6-25<7Q)eNyz}tNMWH87c6DGY{#h!3JAxW_1?OSw8l3EcJa~x91BNuCr`rD*yBlBJ1f4|DukE}3H^8T0TIk{xBt{vIGRi-!r>b=n1QH7&mh-<>S2uwo1nrhzveKv>l~T{#@wf$b3xV}L1QV%Wn;5eFWRHiP&cp>57}F0Y<ZQ$60o_Bj|XAB$Wjh3gJr-l82C08$MQ{}u)k;<=_g!27{q-+5M7+3=AFqYCSH*^IK`8p^vf3>v?<*KuhLLvV=k(Mh7^+}E-!%7EGLO|ghJa>aZtIcg8zAT^y&{HnP-3o3N{#?0wasQGQg}a|GeP6d>7;?`Le6B0v!hwLm#ZIoqd7RD`f;#_1hF45d`&)O4m=Jm-$~#B<ZoJ7M&lh_|*|w$6bZ5dzZd0`G4yH72Nv1j!TyTv&_aKK4)6|g$vTOI7bHja)zIvB)K02T)rUsIu0*OS9hbJqoSk*T3W1w%D%}+{)s~r3n(L8NmyW6k@2GE8@RoKr0*3*BvQ!GV#6pN5qTX$d(wten*1;tG$L_0UCR)(y#rBT#E`W2#ELiP3{M@(98iJSJ+Tpj#&=BJ{I^2IOYmA!x^wL~6fbn|`eV#J3G|av6y<&kjuA1&Yl;^fFg22L|9B)v5|u5K90s`5b}HDIu6=mgtT3q_^!0#0nF($`>lmmeaCMQ2+W%(xLsqQj6%_Q`_0gl+1dKCYs0@J82GUlOY(*GIEpI5ES2wry_Qoibgy(*Z`tPKU*@v=19b#}=;-#eZNsTRXdmW!rSPA1a7KE0JhggdcU1J?c&ya(Byu)4e?^yk^b=D>LO6o-b3Oi`s8#H<}sSI41DEB7{Sd1&gx`G_vo5-JgCRU4eX{Ac;Q(L{nMDYi-oY{SLb8$&$jW)B?tSM`Xn;8lK!rM-G3*gxLblby!;%7F{>9gGGEPkPpA+{(d5^iFn5~+Is@CWzlolP4=3#J@LAo~h*a@LNT46OE&cT;pXRpu7ol)Y(nxoD0eWU*pOZvXS9hXLCVlbJVtSGCH7$W=bxv>M1|_h?bJx0dEem*7kN#G5LpFbAtslHIrcKkcUI<(P4qf6lnuI{>PnrfD}VeU}2X>a`<mv6lcX7aI2W=7oFxx7{_T!o|`-v(J$YA)$^40V}x<6&LEC3me6YqT#G$evoRf$9{1+_IBHCL~`Ou?s-$CEkv<2Zq})FqUe^prbFl#i)rljla8sWJ!TlJ@lc92A2H|!wsg4iY<<?i?$EFfMQObUXU$cwSmgtw*P@&EQ|JK0F-T}S;Q6D^a8;;eNT$R$Q#Q|ME9lf+=qYIw4g*tL^I3PQo}vo+!O%xnz4tGnWI6iaj8945j5f*dZuaG#*okC?DeclMbP?3T<%y8BSc25Myg4g(+{G_4uUZ>7BAP}Qk;Ry^4U?TvYytNmv1Fo$$^elIQGhUfw00v97qn4r-3e+$2Fjep^Y$c-+H#lOx=OriK4L~k@iFS~EG_-io1o5eK?t#E^8a@pGB}jNKyU3Nc^*co!sLPhi%|KHb?)l)njlQeYh~s#0ua5oES>_7xf$Ghr1LXzv<X@$$Ig2=d&s?*`Y6^%4sQfI(||r~cViZzL2qxG56)}GCef=gQOy5-sb;{JKc-Qu1{y#uHUS0J1n|dUg-{Og4n<!MkKW8hisr8R-vrv?R17wGP4Yydk}+E-HIprEEL|`PESe#*CvQq9^y;rVqarCREBH?yAvQL^X^eJ*7vebB&|5)d!R=hZ1K&S;Dmz2mdH8$3Opw$lBEB1$E%(Y!C=KqmXy4q2ACnj0YB-WqitAvPkW9RY=x{zX*r5r3W6Pn&NytkQtXNnZ>VcENjnQT0K`hg@409!o?TBh2B2OTpb?=A6hz2Q?$WxW&oyb1Mgm**#f~OoWuSQC`!526!B=o;AD`C)2crSQ<_5n$yVFOhqRubLu0Sn67QQB=+lrT8L06)>{kC;M}hT+cM59`z%tL#Sj$$ymtp=k0)H<EHX!c9PY{<NCj7|GM5Mj85djf0c^NRciU9GwH>iuU|J94G^{ZEuLnBmquXFKvI6hCYdtzP8N?Xkz121uP1m&s4{AWB;*oi^<&Ga_`ls6NuvnT!yF0tg5YCxYi*~j*dn6Q84zl+>Kx)7~_!uUle);KrzyVpbEfM5ixg_^)GG1dRtIt;MdMQ9tdZ~5jB1Pujl^0NiZ=dHMHX!(Nj-=5}q=BF*1f8I$sC0Tw|<jL{hv#92&Vh5w@UI--aKZ=N<6Qtv#)AFNgG0{f9(H=;oLX?4JkSzSnb_3Mx13GcV<S!cR5DnX!VG-pFL<7UA=Z=gUP!AW(?1i=}fEDhwmb0!B&rEkokpz%p$n=9mQ+Tv?VD71B^pWX`*x=N0eZ$0tcjm*TRNKdepe@ohrmJsIaTl%5bf8nB;Y#rE}@=vgBH%a{Uu{?ck}@2N{YRj8oG!r~l&VCa1>Hhc(w9235B-dBlo%m+gL1$yv0vC4bxwC;um3ABFS3niqbBOqARlZZi6N<v#?z!a>kMbCS$xLQ?mEGk$SoI0$ZJw6OIU?43rr^1znZ&QFC<VE{XtxfUjt3@zwDO6~=&2?Rg0DUG5aidFAv=|MyA<2nDimS(ik}FxsvsZK)DMG8+H74YWs1wV)Pq1Qd_|okupB`UFzUGO%Gq7tvEXab<?GAWMa_(B3g#TmnFi>a8a1gTg=}dF4ceI&TH8G{Hgb^l4L2lvls4$A6H^SM&%=nW{_d-7H-`e_4u;6_Cn6-#PHn*hilObB14R9O<qnb+h!Aqa*O^naA2ffPJg_G4fe;#%logDnNC4=)`IPaa6<A~*>R5+2V0w*K~Muau1Q@Pyf7!Xx$PPfP+f@{&<O64&9)5Sy3iKqLXJVAVCJf(04b^0Q8;_Pw&>5gL>y2<vfRe3Z?AnZ9dxMyGLL<u)3{pjUE#bQ^B{!fPxj6=2>kKQ~pzED%S4&K=p!KKW$uLt^@#{Um`)kn*$(@3=KQ;ERCvdxe>=69|Bukp^fiZjrLb<53|v!a)>s<KK=&uX&g?$k}Pb20yrQzu&DEeNS|ezD5?(s5@mUeNr2ylOcd6IU%Z&IZtrB%6%%6kN@#3aZccv8&jAGR&!zlYR9bAB_U^-Ws(YP`g3Uy~1q#VV<bX_KQ~={txJF>!~rABB6JJMRoZAklb_%h|^SWHniT^ST5BWJavez?+2=SZ60=e<nIlXfzA^z6sG2jTl+=fE%bI9-N2W{!~-c8ps&(5B-3g&G7QEHd>j`eT-cSY`h$SSiTY98to^Oe$rw39RGY<cN;a;EdzR0Q^Qvx9MNcoeE93rCjIX}Q$)Oq^AetBbUXV|>Lw8sQT(*zh4wbrZ6sP^#qr{v4kv)}K<x^B)Tqb1ac1m+_wb609-XgVLVr10}PpRKF6kubDyQ|=hl&zm`(@(C}`=l_|gAUQZ79M~8cfIXy?fH2C$-dl6$y7S*mgyHI77}qy)mk#CGm&Oz@!+zenj>U2;Z`-gsK&w(3yBoCgiaP!1v{qNtC0}xJkZHmk;#*9i1)U~mup2UA4x5Q6?S_+i2x;9*4;dPB62LYEO9dG$v1PV{-``%I8`p|j?IME!5t4WcDmGxnn?WEke3~9d`BJ@{X#8=tI9c9eIw?Jjg0OrCMC=aX&S2mi5{lGO0AL3%8TuYaGr`6t}VoA`R{<&bSz_ZW|f7%TZj%*k5axCyrKV!Yqs4qp_mLqB{|{bp;X=~W@w}x60Fkm-Vg~iVjWulR5(^8uVC)6mWe_<Ox$>g#11tqG#R=FC5ymLdzHdCv9o-!wm2362i$y0+=yY@CSBg_>w#TB*oI0Nnsz|90<c!C<GU-^PW?2SxO8Lv^IAbQ4x-L(b<{G%kN8@L#&pmo4>vO8SvFhZWk?1H-%mOz9Ci#C=g<c5SQCV$*jArc0Ez~GlH3J=kM^#>Ykilf0Ls22g>2*vLV^`hs}#WAChNg2MD{d*VS$(a42m<KC0UY&hQ3E0qrUgwvVvkDK-eKuU5{ePFI!_k_$h<)j?M%+NAjiU=|~X@x*iW9!YwJLt=OHkTk4>repHV5uQ5%X|1o}#7}dAT>3m&O>=MgIN=6aoEzD%5C=Ici%Ge~IUr#+rW!H2qpPL}LusZvu5=C<C6+rTjX`Z{c`qz3HTeboZn*!*Q0_$Vo0%G)rQY@l$*%dtvWmM@8vjSmeK{47q;#j;>W4{x7pgDG!U?u)V>O`|C;e*PA{;klW!yX{u6n<!6$+Q%1#Y#JQ>G!60uZ)H3QRKM!i?%gnH9$zs4|6ZdKbt_H>Ra15bFIL>J@s(+Fu7M2)jz7`{``Qu+Sl=GDF83?ar`F_WiHXqXZs5Nqmks|8(F${Z0U`Yt;*c-;5l8n80ue*+7SVL!~=?%D{(lJ{yyQ8EieJjq;v36#xAV>3qmk*fbKh$w@F;aYEOnnPL`Wq_h_Ydt~~&fKR*RK<i1`sW8@b*QXV=fyg3U8q0-*GK+q&p%`oZ@vcd|NK7Rd#Vdllk205dM!8d__GUxT96E0+X1wru?-W&-KF5{^}=vUcJy9HkWGDNZz3E+my&G49CI{_f@NCH|l)GDGoc4|ie<@TK}uGA#E<Pm{ghI)^Ms8hXLY-(CKx>RhyXM+QkK^Eq+$Xlzy%*w;3+k8u)qQ&-C4_d6Dp8VjDY!mVAWlFb^!+W>^(k`zK!C*{)?fw)la%^d9h%)BU7`qb{D?&uIFVe{6e)hB+Jjo}F4QC}b=msw)tW`ny=!E1j6nqj+p6+j{$%ZKf%WpZ!LSc|9O{Tn73r5T~BFD(K&?&)E7FGV*Yb>9#t1w?;<9E9;IoWUq)lZHOVqE|3$Srl^<#gy5r1Cik8r7tSmtoiJ#)<1YOEdopA4Xt+HLp3xBbR+G$M!7`tg3c;2<z3{yM2KmVo;=j`G`&n+LLSG;|B5sd~+unmBV?y@|5CR2@M?h{4U^%8Z#Z^vw1%<L3>03Iz><C?Ry=DdN=pMv?-HSa4%eD3EF~bI!k1FL72(JV^KFiE&|rwY(EFe0+P$6cxt^{cTL({n8xfc^>Hs<VsO!!j})B&@O}-60z3ppnTfrww>|p0M%lW^Eg8ehx=2d}Z!Co+hD+j`rdGg|(I!<AN&+fgC*}KBI+My*R0?#eO1l?zn-sFKFTub=g2<G)6(k5dX{tvpBVeUiOITZ7KzAD#vwKdj1Q(kCtSCR)Kd4T5%zcTwb1B8#Kp-j3`^Wj~ZRdm<03VaKJUBf>Ked|s0c<(u^{U@YEMjK1o0+kNmwbTu#gz~UJA`^sZIho&TqK-6a0{_fFiviCIF;GSYHH?wDLgX42-Kuk-^fj5FUgYZ<DBG4`iqjgokO5?Cdtc7`*vCWF43(7>GWJl(L|sgkP>h|%VQ+oLI7CWuRy+jM!TzT?B%+F|GQwo{DOV-0-=02!Je?%hNjv~5avKj)~6o`uB`T6Q<faB&HNF!x4J;P7324Sl7|hbQGj%XFl6DDyPR4-wl2mfC7upU&{{|j6o+3p&1Sbml}J=3MUSS-FSLa57(;^ooR5xyIlZ;2LPpQLLbCJutRA-(PFYQgH*>*$G6B}%0mw!NDl>|r8McU48}^{ICtyO8omY3k1CS4;n^zcu?Xm=9Wz*6Y?)?^<;8dBp{fPgtxpk^klBnBKrMZR$=zoqfhqh{Ndy9frT>VZV{aa~PPDVt=wyP8aFq20LMlgDTs_KsR|6e+7sa*=b_gM4PsZTpstI`S=Jo6RF*IY;lFJzYBPQsXVM8q0cXU&yZos(gRq8#WjM%q{$#@mrtm+0IT1o(d`rxz?m{5cembso<Uxs8oIiw_?|Z<H8+6SfmVx0sZ?AWtxY$`5R&n|Qe;t}Ms)zk<_7nTAz>((OflzaQURjAI(!MHlZs-<}rL%@Y2PQuzMf-zss}2LWu0y%KR_b?a>TRojl11-6_ulniQU(Q3s<h@GSgBy%lhenR+!^x{7M5i=WNFT7s#=pj}s(z^eeAdRdrBO&)IOJJ)K8ybxqIZ+NW{&+-gW=wn1rm8W9f1ZKjjo#9#oj>v>qTv2Qd&Ox34h#fDjrUV@E#5I`C>V0b9+HAF3_%huYaZgKys9d@UW$*qm0ycztgsfbH7o!B%x&il7FuY%TYo>Zw1Sc~QoR#N6=U-V)wRkUI$-pRR9#@SvL}vS=<H`MCSaaq*)XRc(D?PP40!V4elv$S=X>GDo`FgV!g4FC#DsO(5k%{ohc|U&JueZ>Btp~Jds}vBS9_^^>{L1!?wtum=ClQ>LH##VXLZC2A2jZlP^a3>F`U^{&{6kyBjTrZuU`;&D}3v~8Y>RrzZs6@5&^1v03#24?DUX^%Ys)+)b$&T&<S<@IB}C4*&k;mFb9dgkLcPo1A+oSzlW$2F>09ua=`1yLPkS}c<2T)lgr+#2}t;=(XDezRurF)ei=8tR^(v+*IPO!9yyhPjn66hD_W(UQ?Z__IX;4fPim4W{u7@CsSw!2d*aTiX%@cQI?E>B3ZNu>^dddbL14dD;%njN=xT6+&H#TqbY4t6ac>E{+el2|V4}s#8Vf#6YYE|j-mC~Dh*J7gE}j_gTH;u5>sS<D@7svx=8r`AzhcU7QtW~em&RjQ?1)mZ3S|HTT-trWlOlJi)&F*-CghpvEgJy2$;T`LKjT`f@IRD-&cA&OkU}m=*P&3sw#i(`?rnuZHO=!zmV4DGk2VMI%+hhtwXmRCG7W(iDmv3HZ%ay3syH=RE{plrh>I4FayEA<9$`^@!DSC`1r~f7UCdf8t2Dne!w(ZhJa7x)7oq<I5%4Iw#bgqkpt960yxf`hb1Fvb5E9~&di7W?O`<M;bK-#^yQk2FYU9kQVCC=W>uQ1(<?ozIcr$`!FpwnaD*~xVV<3BSpv6jT&Q(~H#7Csn*w>N>a|kvGunPk9H_70%9hzrV-EQ`L@&44|hnL~6c!0jl5rfZvV3wK`#t8=*))5B53YW)L4GpH8)+gw@D_%4KK~V%O=#GqWf*)8J_<9jrrU0fUl;<SXLvUR;fK?E@L(c2KP{>0(Lvzb_X&4$L1@TzDMuc}l!+y)1iR%t$6;wB`*gy+`NE}qt&ZzoiEE?^^L1B`(XQww-;uv(=LZ}v0zT*Zj2oB6%rR#zv1LB`B%mg2{LNl=${s_(>I-Hke=nZAh!*ehPdU%|r(wBhbK_W*~*u~J-O|$`<Z&xv%`0yF)=39o3##vT6%2`^0sEO0;YA&6j4=<!1vDoUwB5n?mRV7}NFi?QiMJtmzA>5q5+{sWDL?*IK*%SXc#t-U23*~Rp<xBry*OECVK%MkR(HTHjWnoj+MP+|_!c#BiePcXt!|JhKMtEF=)ySlR#k-l-k#~Y_f6X!P)XQfc@MzdRJ<|)Rlv7XHr2J_m-8kwNn@XWUs48UCqQiXf9;-Uhf5tOV)pUr+$<7rlF|kl~KmBql{_Ev!h7}Z(;+jAsR4)<aaLLkH2Lv5m{sm8C_TOuOlxWxongkKs5E3ky+v~7vjF4plqwKtNdN>uR|8=?X8oRnu^m35p#DzLLr7ORsPe7Ty5`yzDdD$!G#*ELs*}WofR@~hoB6Y8($6d4`-RqES9+pBs2a}eu@w>1nPv2$|^<Kd28AhQwI`}Jz5d{eG4iUU7;mEWDqB~is&vXH`GDwd2hGS8}PEGk!3MIgwtq`e^B;=8>=Hx03D+}Xd1|qcOyL18w*G%^`g_S1(PF(FXNrwT|MxtP+OGbJ>loS<(Qf|t#(kN7Lg`H9Wm8zyu=9i|AidjHbI&f21bHzs)kj>+}KFh?aqg;fYDeb>a{f+2OEoy_f1;S8W^fC<W$0#rNKO;4}>I7!Qa9*NV?K>9jGsRQi&x)#fW_wc6r%nNjxM|lUd>26W*EI`<kpvC_h*lki4@Q5+(itK8lS+mp^ylSvF<ODpeoTs>KzoPO)Sp#}6)8znfrV#V_2Z(u(d*5K0*lDETctBrsL&Pv1QP13(jojo#Rjv3+uGa*i9HqniJaui4|-E;^5V50?wCi%?tp)na)PTI6hKKl@E$Id4g*fKEkT4LvKfki_ps>J9DT%*hW6%(^th#qBdcoepx!c29>@{2F_v{qMUv9Y{%RpU(J1q>T|A{jeymO-n<ow4Mj9jab?D8ek@Y$4^uDg%{UxAlpFT7wPhP8)9fVnjZj!vR7+LMSsbc$$DIBsILGFUCg!LhZm7houor2a<Zujj}Lp9En3XVd3@z4UYfjHFSiZ<Ra#%z5gqVXJ;ZabF(?uh$D@GiAR!s}Kb=tYqxIQU{Yk8ymIGGZjnVaJ(~Qg*P8m~%obl)eQ--;AZo;0oRVe>11C7om8#2#~MRQ&4^xrm<%ZD>~#0gFvVpvuk(WJ_Dd`LzT`km-5Zvz)CI0c&;LO56^KY5wd{xUXZ)E$ocSlrayE{>}fn@ZaFjg!J_Ph%IItu9pbl=O0pnRW{=r`1xds}5+2_Qvm_5K_5t%XJJi4|#&M*Hszy`vYW(dvwBI2^<Uh4oE}-&GVPkHup~(Ty+cBklh_<j&2q&3br!k<$JWZj+Q~72_DzIUkTg9*TqH#e~OQQg0=C*u1{3z{#zeD0Xu^F=Lc7o|m1mK$orT;^x74+(DM#cv-f~pb)WvbDc6#HJ?>EK1Qzm*D5PhVU3@qc9LWDHp|d85~Q8$x-TVMh6?aOm{&FRZvutaWx2{z={mmScD)hy;`Xs4efx21khM?qBI_#Ih6*!Cu0FSS0IuLdLz!oxgpo04Jo+Tk_&6h|nst==H)s?U0m%VR`8Vk?cAUymaE)j*`3ijml|oLzAO&AcuA4`|f*1Q|ACjY&7ZJs?ON>aKA$T$fv1p8U`pRJU~=M;I@M0{#u$*L6C2^JO^VwMKZD*LE&}z6#`OSK$EeTWkF~B*r4)&Pk~%<U>L~CkkC~q5w!DyrFq#qg8BT_mka}HURf_n4CpnlX53+aB{sDUGqhQ{{>s(klZr&(B{SkKNafBK?SJP<s0^8uv8KN|tF>n?mKkaJmm7eEiV5bNIwJk&Z+JA-DCT{lCCrm2LiGOq-G=?%qJjeAa}Nuax*oU8Or&&!v>UKb5NzxjgG46;AM(@S)x`!2$uF7QU0M)+au;OcQ|z<)+=97oMK@3y-i!-N6_MYXE4xv7$q$TAGMb;*<XHAeESaSL(G9+rAktnlLnwcn0Dr5Ce#x5i?Dq&u`G5>qQL(2`PlO_~YH#-Fjn-l~Q%T*)yng(?GAOuKK5(~KJ|RMs`x01O+wF1PAUA{)v<Q^2Tgu4}zA(saZarO;1WY2v*hws&f82k~+F#;qNJRL2?fpERjw3<Akdo4QI<PmuD*lZ+9yxbPDhAl=sgTh^o&)ZiKQ<HK-`p_<o;ew1gNEHK?|PYsrP~1B&}$<MJB8%L{pW0@t&UOE-)H36s7|FM;i_=0Gxz9?Z2!aX9@fU)1l^m%o4;iHJP%hY5xVJ60Rb59#Do2l&b<%saBiW>jy#s}(G=Zg=k!KtvdcG-^1KGrBGz$d27z)K%Rx3I5DNQX#)}W(G&})il8B=ZYSoWxtqyUMOp(|!z9KpHN+zgV<wm?8icZ*fNd%xh)WIb6Vh8+x6i_~Nj<jr~#93R*7~)kjfKvcs2|m*cN2L{hL~SzS082GP@in?j7fPr9U55xu*ZZhDf3#9FET}C!f@e)3$Vj|Kq&9qG0XIuK0dikTCyFty(^^obe4z^QSN8!yl_%W3wHC<OdWw(61(XtAsN610#o<}+xM*+wguLyP=FeRn!A{1+O>%86c*pTZwwOya_<XpWJRbNJk}mO3Xt6?v$(*!WQ<hSUVTH`=H#{iq0WjLY7Uv|#Apor<tm^OC=#StVuwupKa<AaXg%EH!5ZaNGy&*n|mfpE`Jm8S<-rSM945h3(v;ve>Cr?>~MS<4&q7=X#^zZ=dj{X-wG&PttGP13XVNen@CLAp`<s&1!N&PyEsXWT%LtYm=T&wDR99|M8J1`s9;Kl~ZnO+Pt+6tl^BinRcz6=zPd7=bZ9O7`aZ!|d$&8q;Nj}4Ej+%nCc<~es`yNyiBrd2lWNbfZHiaoC-|2)umG`kgpu_k=^QpmddEYYz7AcC5xTm|49vOdu<AMt>7C_B{dv`2=sJs}COfM43*f_;pF^|JDyem#{1iy|Q?E~T&<RHXrCx((t*aat#op}JsMDfos&7neAl(&d{DI%GfyyD8m!aM?v$gqhpdmme%+glo68e|)el;fxOb>L)jtxvaE1i}N~e(xRv|HWP?~%x!`T6E(V2QX9B<`2hbEb02kp9zEJ-li_iFLfO*1qEe*ovPd)q-Wch-!467%%dc+S+Mcm3-2Q<9OR*$xzdz0onzkEM_;fK%;nxm@4P^+1Y2#!2NJq}t_w8`jt-TY?2%l_%8t#}vL7+mJq@2&VrIxJv<#SQhuhFY>;-UC<AQ~ya_hds)s;5<%FXIw3Gn)_{Z{V`0AuNnC*P%ylkhH4ueUC@llP;OwXOf@~L*ZLz?6RWpMOR`e#L)QEC5BN068|QAu@J0MMiah2#c@7HXTrDr&~&x84lHl+?w_O-IQ`ni6v}(6aAY^Z3_cIuYl{b0mpJ)MHk!>AK1;Ejyi~K`+(OolCse{3C>W`4k{zWVNaWS9+P`-{#tD-}_6TUO>E3l@AMoS&**mcvgG%M8fd2e4ou)df{Kb4<WJzoxilJ!E1`6t5$KJK_z!;D1({XA&NKKVh_D4u|k+7o7?Bfl9{vs79SW-0<4jbd*^KZt}*4vV=6#$d5S#?&4ctf^1E#7HOTo1R3HZk=~LuJP{&ecJOvL_95pt&1Kb0s>n;r_cpk_8ri99>NEUboX{I-&Y>r}Ec=f@OUrgV11>*7UAK4WAabnW_%_Q-Z&|FDPx>p_=pf=q=)17kebZkk%TNSz7GNb?wuZ)J07)UHMQq1Q=3nk5NaS1EaP3dg;Ndh>@yMdHHDz!BLl>a|Y?{4d6Ya$<fSki4F|)a7OKHpL)Hj!BZeuQioL}0X@qETyJVAMq>D+wTsxZx?Q_-LL#v<YmP)}x_TMMhnuZJSxWf`U93_Mm*C^5lWc}d!o!YbgZo`FVpl>Hk5)l-gr#&fA@62ZpVAa#^6vV%h){1z0qHaNQSfm{#9NFl4PXJIM8k+AIFdgewtqpjydONDFbKO>ID2HI95(8mwlG)j5|dnpm1%0Gj0N<#L%>84nBf-{-61~BhWsUAERBe*4hgejRa7-9=wNnE<PgTYD3n7|8GOGxN?+nd^;2fm#;ZQa;Q6q{8!JdmBgfku>KzvttoBASsW5X&9a$~LT1nd9t8+<7(GhHhR(p$R3c6+fBzLiG1MMH63+!E6E>W;Bud2s5<WEf1kGPUCqy9*>kuGm|b+Ha82C(E8ilqS*oNz<d)r&iuGBPull(BL=xi7NOAHm<qI2)*ey;ym7u^ibFWQ7N_J|@6lv?&MqWpBFpWT03!mU(CU02F&;EWYrkoXTy$n1*XZSQ|M!OUzc>T#knanpfkG2rK&nL|xS~W^fDh%5ua|G$e2JSi$Z6b`#C|w-NSzA7alM)J_?%>Od36>4qRvb7NYi=2R?n7V~BVY9#UtC~`=~j%Cb!D4mmPN&swi5{`3Q!nF;E#`Aj+Gs{HG6S`H*5J<T?X`tJ$hmOpwguAO_(6P6+ub|1bF8g*<#6zUC9Q_|Ik(k?(Lk~{j+Vwe<qG476$3x<OXR(qG1{gj+?Z|7`jWtxWF2$!oja_V1Hi<9bdk1EbOazv78a7_^<<C-^ZDyXH2m-LlT(ho6{Rl+)5(%+LTS@7(63f6a<|^;m(q`WmA<X$~lI)TiG=^S98d0>8u#YP2a<_5>Au<k2vJo|e1$Q7hTpO*$g+si7e6?5|C03yctHmoR{Wr4I!As3(B^<m6Kf4r<G_+5<&6fgI;akrZqr=%=DUmQ$?`P`NY?i+{C5E&KVDN<#yS=vmd4^P6t?VW2@K$Y2;b6^aD;jD+AhfmCOD<7V;e6EQbnc+Ad~?H66__mSL~@wlvt@Q0k>Kbf$L*^%UUr3xmDQFA=m|I#t&*9ZjELfzvSIvk5PoDC{4WcsS-$~-w--a?n&e528OtOrPU`Y(GiCe@Mw&`-%`!CY$^C<?nFN2m<Y*HCTgtX&A=F#|5Mz1bfM`7TV+s)0nm!?2S!-Uytr6OK8@vG;YM~QLo1q4Np{4AE=(7LSP2YO_)@AF)rH?{<aQT?TrHKJd_*MU)c^`@NW|fBTykUp6mg1W}85eU||DqB0`|kfB+!10YniY8pzA=g5Y~+G=>Can9*o>XLLF@k|KjhOe|KO##^2?xNpa0H3b%+jpv2F)nyp<#EG-8q{ABJ8Q;UObL^o`}Va|9M~D~5=vj25z*j&pwDCU1HmQB5)@ayk}DAQ-XJvGj@b_6E8S$D(bI8zu5}`E?C0-L@;O4V$nuDAoRLcg9p~f&Q2dH<zdnoKR(GIHhuv99%bcQ{W>kF0_n>hoYnfd6`#d&q3XW(|!z|s3_vD5}8R)!i}17r#1dw;bf#!84sx`mP=xH-X%yn8DL%Vz4@K7X76(Oqrqa!@mYzTWRI0tscHDgntrsnr{O6=W}P}}FY@Ia1R8B?^Xw>{j+jHSW~CmOtmO`?aiGsSuvS-Wiob`zYM3f2xV$!uqjWF|9!7SRE@LrALTb{@4gVAM>}~%F(c%ZN&e8B?nvqbSO&zG=6N3_yk*n_EwghKt8C&Cm{*A(*kjZHTM-5Ad&sPySuzeR``v{QPlcATY2R_Tox-g(_`ABPW*Eq{(aE(|h^e!u={15|J1O=ZA5g8hyaa7l#0$PmpCkiM2=l2v3$^d8gY*hjNzSgv|+9V+|lDNpHTut#`vsvx?@&eGA9D5)TP!SAX^$rv*K~+M_Qa8RgKN8x+^Aq`=H4J`j6tQ0uQYkxFsska(^S2CKIb%JOpQK@g2PAZ!dC81z%;`f6DKhOz<xJs%@B(7ad=y|@XG9ftc}^JyvmXr>G@6hy?<Av2^IGq{oHe>O&(Df&5K`Py9aAJ5;9J@?a6NN-wl3{I^f&%iC3+Pq&4O&#>=yK*l%!9XTO*yh^9KN!m^cv5{e7n^#0fplNA*n=V66q-GiGZK2P1{{d!niWvjJ7lpvAyCKAamhh#xlKa53%5`SShM1LM(f-V%2QO1}h{9iA_)QH8xK<8=aC54$RtXkV#^>ThFAof~YTWH3MIA!a!8P|7}9Gw`9@ld0D%5aDj38jei&UIlmKh(t28y?rgN&lI$^t91|VjHQ}6X0us~rqkPn{n_*?Br<_5@rVoVik$hf{Ya6-Rlr!7CBK3mi6z}i9=AKeleZ&BkWOvz_R)YMvBYSuymlC%GJ4~TaGKsK(<4HX<24xLQ`VffPssbq!#+rHEY1t)?xaf?i%rl2mzmNL05#%lLp#|%*cq1mOsbqZu`&Me`a=ZYq<Nn(q78a%jPu92;^haq;=x1&k}VEMB1;ilz~>|T8g(rs$zROg;oAvV6GhQF0ZZ=WH@Sf^4y`Z~^6?ZelQea@-F(mGtIGaB_YJVG3V%NqtWh=)a<fsrS6@O2BUvqf?wx_Z(lk6&Dg|n(?YNVVtx}j<#PKpay&>FO_7#QI)~2JD;Xs70<RW>t3E@{ZQUekt?O*D>arbV5hY4@(Refa3muf=U64jZ_2e9yAPTwVy2~EScvJF~rMyd@0mGmL<9(aw~VvZX{+lm4~(A@fP-bR;b;>BurnWXlsY2JqQL=uh_@oS~eSfAMge%%8101cs}-kDtkr^x_0l%fiAcV@I*vToGMPlsY<0@w)UOS7v!KzkiI2OOm?U)Hn}7VbfO!Wi^l%=Y*up`V)(s{P_L<AqyWf9R>|Ilw-BRZLMqsTpJpFOx4IR|Z*Krud6^j6dWxaNOm31z$joOBP>AkHcdO?B-e7=OItt4?w|siz0}l3zQe10+SO-NW3!xfInPoXX*GmJjItsIx;@e;QkcNh;vmWJjJRMh{LC}nD)i0A}@j|oaw@n6u2XEb0hMNcy7!$e|=0Mq4+BD{rT6EPe};CRL*BX1OSP@{7V0J0Wwb<(qh3tTu4X+sJ#G~-}JVs-!)U7blhIUm~s$CX+xEJ;iLfTHAH0#wiz?KCZ#h1+!O0kLRIQ~MIcj!_FMS+Jh{G~h1&3WZy!mkS2zpPE!6L@PcOWw=m@mJ5FC(=K6X{EWQQc0y<()xP4x^aq3DXn4lZl{euSlq^76kRo><(BvSe>v^FT9(Qwdj}D-_W|bY5!zP^_HVImmQyN9~B@<J6L*Kuu|F8hMt~%bUv4J>`e^=UWj!va2i5&m}^S0^kzbQ*5%V1d2)|3uo6U1)X{`|E^ua_5~}_JgOl^nZYdl8NhH3cZoGv{u(=fbp*pWgqZPP%5|F=w35<TBnYQnQ@CIyw?%ZG<Ol>bXti1cyjp@j9<e;31}gl*P!d0jpDR;08j5?u5MbKx4;~3dD4Ew!l)G>!QXC{v4JPCPfFLq3vkq6IF*9&O_*yWKMfsrb#sQZbqJO32O*>7_u$z4DPDyVyTx9<71=;YstH2g05W+SSx&bP*L}^zBg`F|clqj2c_5c%aFa{~Tq)pBW^(25=v+{zWYS*_zzuUWZ_e|@IQb3Q2u0sYWN-}KVhgA%)d4}@9TIf!PP2U+H-yb;ojHUu~4^t=J09&8LO5wi?rRGYwi0KO@E2MgPfQ`nH*XTllnQn*t4&$347<9spi&}yC6O0**pv=aaH6pjhi#(N-vP3%t{9U#k=8-%=iZ&|!Q|f&_Km`^{rx5jbA_s5c-*!8N4@vksYHcVJ%>E}+dc|K>Z{zdBzzl%$j?7!Mh<NGB?JrC3l!`u(6-t3s0LZ8iik8?+1f4`zbt0o=<r(4g8Gzy^d6`~SXKaM6_q0|ZiD91t8?}UU!68}IT$KoFqJ)>#XFPzJFJHnu9NA+d1FsCX8}0;>M;CK4LL{{*32-oh)jPd(mf=HAaSDV!$P(~R(1B4z-S;?B_#sf^R?kcWsZ#xjOYzw$mS#c+<S?@xraG!Sj-l3`t+o6&LZ+ppyZ+)7AmWoNxPViU2|C%L5vzVM=j+KKP{gnG%;oDtc=BmIkH#n8;ZR;tEa2=*56@-il$AHsbdl(!DS7~C;+OslR|VFi+vKIdUt0Y*<{brt#@po8H%oyY_m)wueR~KA4P>*?)~Z3?!2iv#-LlD>G|uCnkmql<fUH%(ZF$o!&{Ro{iLfrFwM-_hsM?H&ixR|{h)s{X?6bN*5C;@in_%x!v;qgs9b7iDSNuBWv~?5~A-e#U2ovf$!IODA48qfqaqGr{L?mPYIs<tD4XpRIlq^=-Ti6O=OIX?w$T-h|6~H4(b2R{)p&XRg;-&}Rxmswp-}3ZgM-uhI8kyzI2XdHL9_1Xf{!t)Ch>*5gC&kVcCEB6e%cX&iFw_Bq97t;Gaih~yZM7k&()z_Z<O#u@@BgSZQ%qPIDy7RGDkBQu*&nyqIshHNddpZ!3C!o)EzKNy1z41j=L;Qhf|f!iohw0XYt3#a1RPlCEtyOi4vAm~9TU@<_7Fyi9Tg$B=!2vl46u_B=y<F6LPYUQhFeK|AD1C#@>a6aofjGw;I<R+>P!T&aY<jhHvJ}CHv37dizA3!w^Y$uIR(3JRRbrn`-dd4cNNP#{kjL3ORsSfft9ivq>waWax#u7jWGw9Qu<A^J$dmq0wRGnW5{vFYa!{Mky$@UU)-R%JNtzNt>?!}^awvtGDs2<*s~P!5fm(zWO)aaV=JJe;G$EW#0ZT3ODRI5M7CDZbbpT=iQOd8t?|&d$^YAn+K@s&>g_8uo#{MeW_@t<$%?-4Gm|aCr7Bct>~BXtGfvyxaa92ZMgr@v*4>SBrI!<2TBo)E;2DcVrB|6S<BvQHvbS^uZW~9Dm(8Kdq}Pu!zJ)QjKk!p<oXf6%1SERcYgzgF<zPvngz2Dm@cQvT3xG!Telcyymc$6d_N1kcKxj@aD$G+iYA;;^7Gp(&qO}7lF9A#`MO@L7E8O-DX`n89_{FkOZpH4P;ruL1q{g1w;L07FPUuXZ1Byn$hu?Q285VgRc10mpW(}-XzHSk#H%@Tw7qj5e4=@Y%y67)F`k`O?wjL&KGbB^~YUTJVS*``k1zRxn3^<i?2rU{6F4(CaW9<FMr@WLC!p<-!9=HjsGzM?lu)DPuQ1zTy<gIINs1cbN|CLdydsiWrJH+gTz6_Dlogj4*mdBKCRa=B7bVo)o+{ioCDGTb<omQ|7wK_ueFX<a*P2n&X-+J56Tu$9g2&tG+m2poBrL!j%ja7<vh-5Qp$#Jb1?(P_16&*Nwq+}l3R${@_Os#*rlf4-Id!0@2WZjXztg3sA2&Jp{l$LkT*Y%uR(og*(&T(h*#04#6y=zGX$rxchMDrk2qEc1F2iw&LK&r1B0H=}kD2iS!)g!YAxT+}-UG{2vuMUNXzz?~xS$JsMd1Zn_iokOmIukn&jKi!FE)>j0$sh@tE``*NpZXyrl68M|)XovTrEv)Sbv@%?#K7gz=DhewOF{YMp+mh3fByAS1;!7=a(7&HbZ%Qfme&eAoz~b%QQ53vCejBNihZGgA-KU|KkA`|GPyx4@4CsSI_dXi&Z;mU<e4vk^1M<*6L_9`=(G)JZi}YHM4>=V+FKgecff9}9!~Y|vYM#sdZ4K4hdUQ%O|o<6t?CTC-VJvbD<gK2WXT+#`aM*Q>+*J~V<6}f;sDn_#GD|P_+xtl@e?|{r{#x7E~#Bz%>@-x<~0#e*T`63@AxktHr~S%LTwH63jJ|4`f|gPuX)9|O7bw|Q^Gv(FX@0svTuAAS?9a$+AS>NWZTTZy93bwn@%quom+jqPt>HgOLwjw^cG)!uzSdhTVnf<xNb8e3b?%csq)vyNXgHX9IQGpFs@9;j5@*V5jQe5XfC9!%};#Wr%V8ZHh+F6X;H*p=rAs`#46xsMTI*WKLtTaG#T*d0L*RW^SZeiA{eipBI71;x6P~eECm4~>!~?k*A-nfA^GQyU0IGMva#|{WV_==_hn{*y)UyYibXG`gct&g>5%?=WBGzG0ydJc&3-Eg=vq%7*%Mr*eE8yxB5=T6s~2Az_U}ZL9l0DyAl>74l7%(zZ=BNZx`creQ#xm+V7PK@E5ED|vg;*9s5t|tQg)B)$%)=~_4lJ%d|B65B4Yd$VW$UOrwpD(Bsm?YcFNyZUhRbFk3zX@?Icq3wbMFWw_r}OTR7HH+v%+a%iZfcVh?<aM}2gP?=46>vAYB=7|kZe5OF8%Gwvk*f`i5`SSR;XEeCwPZ^u1)T#kZMhitClm&XDrC9HWd0^lcvjW`513VdzPW-2Pi)hbmKCQt0%=#}tR^>yRrVAp*cWLeQ6gb-ULp67rai?TZoA<FltE=>{(mwG6=Dfj5<Z2r;cc<@?@;^qfbD@p5zVtoxv=}h`WZ<zi>eR7Tton+V6UKaY3Ee{7FkxN4d5FMGcQy6N9W1glQY=mv1!Nw!(6&x%-G(FJzXBFT<(V=w%r8qnX?E)wa<KLEMnQS9A&0`3LK=4a1c$Wq{C}su<S_gBGF*D+4rCf%#mRIvdh2QEkR=gn8smNz<dkLWBR&ukGvK#?pD$~n`gwe^vBs-2=hN~+BNG-5;;>~4NBUCHa1^yc`%{6Ft3T_-6?d_lZl|K)tD3*XTVzbA-w=7P}{of!kCnU)ZPmys%iATvJp7yg4mdKyUE)3H^7yOj)fDT^Tah|I8)qFPHz(BKf;0=06T%d56{4t`Z7e2c{aVykr?G`*8O{M8N$#CpHIqTOg#tk<Zdi7laH1b8vE!x^puAZd#W7v!>`~mm-i@GM4tPuc-S%=)B6QkNn3d9wKxzDMDx@W(2-xks(e4^i>>4rxYI%sj7{3C+vre?_#$^4x-B7jd1#JcbB;y$T!f{(x6s|!^Ku5FeyI*&%W^U166&BqdKMZ!&C;<Bi-;z~jTI@d9aDTkoRQt=ysN`c_P$EJ;9Msp9Ldr504&#I72l`-bB<3DlVU-e<zUZJiT4^*Z6xGrhYQBm}ZSq%W)Y6m$)g<n7w))w67g1^y{@<#}Fu44n5{MgClasY?%M$`uqcGZGO*(zkVuyytj@qR^oAZRi@7FV5k9{YZuW8n1mHM)})+ZLM&FxH$ytPQ9b7WyNK`BujkCaM)m#6!{d>1-tS6CB5GM&(%)RU3!;SUsP%MO}kL%0Z<z0?SPJnwQs>*~4z&J8|ZdsyEjQo7<l^KcYsiv9)jv$o+>?=j|x_hiCATcS!KHrt&{BOcRMN<v|Q80)Tw_f58uz1)@lC4umZaRa%e0j()Q~!DsnENZt&QB8tq!PeCA!Ls@evLX3WaVjpECs@p}_Ks^V=dM1*V0Ug5r=D0H1fWj~Yv?Iiui7@!?dxh_}tfAvz9xFqKZnF!?z|c`6l~6tyMn2QPmA*6pH6;S_l|)lofu5GfaMASsPbMwqxEkA|JMdG!D}PvP)hA!A;j#}~`2ji|<pXbiPGjR>(w35KGJ24mVj1*l&qmOlCGfHsjCnnZZ~N`awgq?EGnG#m<(Lt$ra*sEGn15#4oC_KbL6H@vsmA>5cFsy%abgEY}?vsI1H7swSSCp={?iVL<h^Lkvlj}k&Z!GaKHvR+6Ue6l?rD~GAvVB@W2kb8tKJp1Tgr_3S|Mu1NO@Suz}C>kq5B!)gi<`Ky!oNwF)K6N>I=B_r!XfLR3RQ;`dWRkngg}L$fm2>o}bBnWPG)>bwBYoF{jU<wL1Lb#TeLc!Wt9rUr>t&6{Kl-*}AHO3IPVR;?ZgHpzG53{nS+fKt}?ypj>dJa7F<fK9^|?65LK(Y(c=T0jfniRo-<)-8EWk+iqJ2C%kK1Fo_&m1}C~g?8~SYn+PyxuXJBaQFTY;0K}MBgy)f?%7rXK5H#0tw+fmJp;;x!SN$}1n7W%V@>#0wWGHJ1{auh(9E+PuI?e}(7YZH0*f`RHBuDDiyz3r)Ti@@;sCX1V7X<On!bVW=iE&K?-OBQ+w{(@&zjG-F`y9_Z@)N2<DxWs2P<=@^dN;=pbkxuUza{}{lqk%|Lz_#8Y-R0HVD`ITCgv${}vu<g3tn6EsIMg9s?28xps&l_C1jN)$!2nCrZo92vKHkGZ3l6pQ^1JEp3Am+?HmbIJy8eB*dAZz)zhN{GLo|ZW59fl{wTdJ)$`sdqS^u4fSIi87>>;px~*NSA*Dgr)tF8!_EQYN-6Nh>q;)KFD@&4Eg2NP5k$eVlG*bz{n-i&n+*5=q^uA$GL5B8{Pz|>IM0yZ0EkT1zpihVtV4<AU(#{eN)~HVZt;WB2$y9Nfzn;1UlpCQ2U2Ep=GlG`N{%vhU5I+Snt&q74o94lrOT`AG$dS|A?rDXx;;~V8OcdSXHAYtg*s2g+&?3|X6@32q2`>TV=u&xMaos#e#Zne&dl^M2-6+*v;;ucR6$5x7WR_-F5r;3)U9S2=l1ce)vWJ;SV6=mqalu~XL$D@=bkck{>iABKYbw~vhIu3C;Y6rTgEXh3dQM1NZ#m=F9eL;9B9We&l?t?NG`7)jn#P+Ab!Kv1)1#TK-+x79K<uk3(b_UYI%1%9_ov(D|>><ur5$a*5K5mGslw~q>><KU5$eTCk$FaU6F!#u+PJUgLj#Hsvb2B7OclOX+7q(Qnur&y(?@}T<$B)yO8dGXOu{?&=0=K2JEr2Lu%|40CqEq<V=5QBe)Whi>>{P1Nk-m&N`_1v?A1q$9(lOOu(*J+Olz_uuJB4%v}+Emh3DkO}%D%SZAU86^1pO-oE3|Aj)te0B^@)VA5Ttl)1ak4>4OV7xE8FxV}k8(^f!@-!z!@`&5pt?A&bk{lC$utmgU#I9SvdLu~q9Eo&KQD$rMpV*G;u{i`*_(IHdOV##c@dN%}#%9ArTl+sY2)M5Hxw`RKf<iRIqAWPrgT?Ul{*s&Dow4ntg(*#SNunrV8LpA8kOF!t3FyM;SB^tS(FSYufC`$tIVEhGw5|W$M^BghA`id$98!^Z-AeA4N%9qclawMkRSsGRw@JhKjhCq)$ZA;;3+OGjCHNTjL{u&uG)8l8(IsZO>{vctW-c?-M%eLS={G5GSwJ)TNkJ_JWB+|giK?KUS3GQJAP%7x1gqhN*!=-HurK=&ziC{XhvR!!=qELr2P(bN9(q<9RE`JZ?-mGrf`i*AYdQ+i3d5$5DuD1>6Y1ZB3UD<Pai^$?oj)|HWT3R6b%SQ#9hF>CtmZy;o69KBvU3$s7?lrDr<*aC1`*WGo^a4~jDGmS8h2mOHf%1sP0s-`JpL}`x^x!7($uhcd1#<F2!v@o^ei$X_gUJ|OmGIb9_9U=MrpU<tqaXvZ(PJ^GKpcMrjcQ47V9{gT7YlK1yJGO)OxfA|Lu~Rh(`Et2Tl6*oXGT)nQt@XDN54$cU1OlkG;WDRmxHVsR9=I;@R7+W^GEz~h0+6vAxv<qGl#!mt3~p$UQ?AFaPO#qilmw`cI>9!QdvNN)+KMq<D=@}CC6q-4EY4_jNyPSkg;-&OVYf_Y)OzL>qmo4HX#AMp6!ujKz>BTJ?0hK)#fN8$yNrE<UtU37=rN9+$P;+@IkUDKaM`tT&ve<lo~LMSy0Ms%8&N5st1iydW!5pVgKdKBr>U11J^H&-WY@P(kRs>E&3YIj%_{an5s*pxV`l6NF3j-thTxrOs^#+IdSwbP6&>L<uHfut#-Hc5GF)KJ<^Vd@=x#kE+6Sw{76$mno6tb%_JWT@$ZFa0&X-*U$PrCD^)UEq)Y>)M5FQGf~4XI8x3!|kM()mvjZm!@s*HT^3#DG4IKm_`|zfEoZB>a+dP9l7pvtfAboQGw5oFPu({cpG5NnVcjLoXia`Z>o*PyWKpSlmFKTls%M6*z_R><;^PtG8dMADwcJ+E|LJEz&s9iiys)+HXaA6}qQFKZ(*@W^OrU8mMB1T60_mmzf0k>)E&g)l#A%=7k%n<=C{SZJP9Y$q(A=Z|Z?>$g}faC&jO?b_~d^A74RU`gjD0bU}^Ojg0WQbilja2q=VDztwq;Rh2C>>{&8aNw>gz?))D@F7(t-UYzNic*pw-dT{m+t{^noBMO)Lv3(g&Bl<Q~2l^2}aR}ImM0gX%Irl#T!<i2GRk1LGUpv+M*q7HOpc%45_jK-lN(%F__x35tFqtBdHs|SM($IT_+H-zNSmtPRdU!8BXWnS=rMIIUg%M$$nNE5)^nnE1oZOC<$2$syWN=(^&NpT5K2zK+phrJ7X|{_>}bv@|6R0E!MmktF5INLqEYk!ZDSUC9cPy)6`P2H_78QS3uJsNZ7RAO2P8ow|7iRDrPs8yZ<7Osd9NrS&aogaG4jbkP`?dTxYuJPqj(7A?UEfM<L+_dJ;<c{95ICf)cm)-w4pvKe}GQv=XNx7Mm7OL!ZW4UKSvJygzn@FqmWzZ(ZQoc?zDqQcOh_%rWufrxBl)oftx5KHfhCSg;b8x?}Zx@Gn4WVO3}MushSgEoARaWG&|M=%IhWCE89SgC0-<9>yTqgx03wN{~dGxmw!c&{z$8no=8z=^`ljD)-y4vvv^Dp)g$>#@4MWFvXISeP>fgQI_a03gH|==|A5~Ri(|@awFMQ2#&PFG@ET`cN4ti4k``|zU}#aAi5af3D+VcP^M>1kMWvp%ot{4G%Ms4uoBQEDSd&B)%S#aDe*FJUFT1su`FB*8uN;f@=2lF2yKO6d4kb4I&>GVaBroIPH6$hMj5a{!#+aswB?cyYBCuM$14fqgccdu5P9S-_TZ%N?ZD4W>vy<dWV&TWio^A1A>$vS;G>`5IAQ6qR%CZY9jrKu^RHe+WX82Voc<aa1^;!^U?w&F#w2EVh0&<lkw2&HF8U4rev`dgh|#a-hJX@^$H0ZMfrW7Tg~&L1$^5xVT04yaKxD+frOq4Jq(>y_0h18Ov?L+fF!M$Bw^&8f0enI^Ix<d;kTRfhf6V?PHg@Bw!{s^vZX6VEU<s4g76B$B@~?Q!Zp>9ik{3&xE^FRSqj_)m%D+U=1%ypY@Fw^V9MOrS3O!>LV9j1H%%6RmSM;O>=*-wr#>iDjX1TFTfq|ZhT1j;E9R|b)?3NH&m1Fu7K{e`)EzdIB^l#N~?_ul(bM`X_4uCN2$&W+2?<1)=;?YYcu0fpeq+Gv&j;}e1i}%>O<FM3ZYJ$sbqd7ATE|ZrC2*9?@Y!?hk2VN!NnEyH&Z(vjrf6V9Ds<>d*^qJ6NKKf`>M@geI;t|qAM0Ohp&EjxS20ii&JcI$%NLspU@PoYuxwU}D<qUbHM%1GzD=6uf+#I7my*ss(7!2xpD<Zi~&}l+PIWX|Ou+m6Bh_R#Fr{|bE7KB!akI>hXihyuQ`JbsK5Rft5M8(==l{V|})(m+YIXvt!U9pf*Q6+w)KaT~IB5vkLB1W4_uVv;dEdgukH>}V-(Ia|A9Hx#T!3V6)X0e9N6428(wU{n}#<;%RLn=oHZV%z+#tS07suc0n{JE+Dg7<-Z<jbsO5P(!0q=w{7I(7kKlc-8lLrQBcRuhThwKf%x6ObJ57@VS&&U;>Lk!F`DiESY63tt0~HLQrzs#K9g5O@_*9;{ox0;OUz8f|2Nhw@Rl!p(<q!7U53B>*HA3lY7P#kznq%DQ#Q{>7x)WQ+AZ$CYbb)z*6(%5QAG!jE~rO^k8bqc>uG4R11?4s`X$Bnap)E?RxlCT(z{*;0Z_vqPF)#Ixha(o*ZG@U>cUUX7)GjoZ0CA;Org4ZTb{Y_yg=L;4A*FV<{VQQ^F{)bDt*F@Wc<(zu{DZNFZa36N9vW2e1!5?f<T`qz`7PV3Dn_u*^IKwF=^1Us0c0r6&xM)Pms#l8}t?D|ozu|YtAvT14mP@`vnU&^>tQ+6UJyOU?VQolNfPNd$YU=mgm)VRSu^2yK_L{9|dt1?I`HjFf=3Uu;Y6IY;+zawq=Z{pmTreUL9;P#-e6QIA&j)6}!#Lq5Fb@*AtO|J^d*88v3TAu$bQs|WK23@3nS`WUvNk9?yQ3HB6Lgt()MG7G{mYY7d$Fph238)p{zMYLf^zbmn6cDNkGh2#AV0aF5_fV2p%k;zsFCoI1@Dd}HIO-ecj6rTOJgiI~5z$l#Uam#4g!$|xEES~h?>pjHxyy&SeuaF-wo`mXyM?iQVEEwpD&fj0Rct<x=5H`NUyQl+SaWC=ZD-@au`y&J5V07F%Xt-E8}1d5akZDmC&3isMAbXRj~W4Z7#;lh;)JFr$*Fi7WSY$aFX?6iQ7-6VRHpH%p!ywZHF5x(ZC!$qQzC+tf#gp%qe2H7Q*BGo({&m5#B1(pIh<7rSFIlRrzL+#R6anW8f%iISz)4!C<+Wp)k{01OU<<45IDWHw)+uyGg~(vMVjQC1vm!DfZ{^J<88ij4c{`wlu|((#XB5Q$_$;$QiL>(i&2qy6lek0f+um&XQNP*Lg}(omaA(nfQ>Q%M5Xb?G1)8SE%sgDOC;oU*dxM-dwyynh>rk7QNKT`>jJ(r-(u!^WYav!HN{oA)dbuox8)z8uTtMg`z0Erp#a{p%=%!HZ`dVrZdAOa<Pss>ki%kCJ7e-73>$c-eT?z`0B+!Eih54@02Ffe>8pv06zg$Q{!tSXFDu7z8${Bm%pMX%1AYNOzL!nody17iQfecw=LAFF_zEAewUL(VMyFr{6VAAumEfa}C1vl7qP8|fu~HCpzvl}neIBi9ow(qXdy(ZadmHtYU+WcyPGg%a3ihD2ZcE-d#($Iha|UC(7C;79OSm7<+#Vx99HOX~M_vYWQt^Sx&Tm<mi}G$k>b6pLI}ClUOH3gucNlbOJ@lNY881W{3Kg@iL=-_z4&jA%GVMSkr^g`^44oEPj`mmh@@*iMnrWK)4d?&_b)f^&mgwL>!Fm}s21K<lyI}xZRDYPsGSUvQav5jmsr@qpG2F>6JNQnd=^J={<<49@?E)Xr3$N(_>XM<s$4=%$#Lm-gyHc~wwG?gYFdHX-E>zSDFq8z!sU-yv4`TA9HU0e;))Ijqy;iurxyjfgnH>8JTBmgraqyIQx(0(N>V6>12@LKHI}oIsU3|BR&kIB5GEPtF@KaoWd2^}mboiCz(-@C@RfA_e2MNZZ$0XUMCH>@WuH?rcRXOy!7`artT=f(o2NHOMt9})aAT-DwVHgVQ5>9CqvM|8h`}%6QWdXWDVZjs6(o}8BO>`x5?#PFBtksI@L<!5hf41^nrnvP{XE8Gbg<LYVvdd-oDKZMuW<8cyIQk>O;EPet*rQVg03#Y#<<bDF2iDG#A=I?(Vc_iHv87lVaiFc$znn#Svd6G6;7F;_hr2pgYtFN&Rd{*)me$n$w%UK`S(bLXXtHBY&#EF5@tJmERXImpxXm#BTr<Wi<FHcimK2mKAYFi%HaO}rA|#mZH%YA}-TCM4^I?()DV>VOPzy(PX}Yt5@R2!G(L`4h%%j=+uAGvbZl$Me^_QuMFlqXH#EN}{fhbc_eYkLaU}r{S(Z>i7o<sF3(U`1z97x$js^py(XH0?I?^cbLTzaa-f@8$@)FuQUQl#Qx=MS%d(B^lNI~ogOau`UNBX@+>V>5pi>V&Aa9rL(?jAwKpvGfSKC;}p|K<oT?RR72&CUu!NG%mqRsHJ-Epk7=QdND%mB^p&9PG$D*9fy%&$0!e1@JTNz$#?nPxuu#}`;o+uwpCSAAe|X{=N9jJ)Je?Y;y(7ubgs5eUnkw@E`fkM*(+3R5?XCuTt4x^lSX;KuKV$boEc2z3G5rfEY~1=O>u);`%_k_GH}ZYEU6Z2I;NujyVrtfYcgWt|Eq^(CgF;(o>hy_7n#RQOR_ty;421uQkIOHw<|fH2nc9V?fFpt-3|tTcJ(M-#%F8)U_@OFAjE*)c4ziq;_PJmAKFVQ>>Fs3nq~_Ur;JlwfA;eOw$^Qu!B~&Gw<UmMV!rWQojxzKiFQbGGr7XJmkUqoc5(<Tjj_bR_}K_9YwX?#PX!8>lAZ{$ZGKTt0r9~TEG5<MbYLCMfkN-jv1Ix7xLf%@W!F|oB&;vuRz=vdzV)}7S(($>#vsb|B$Ny#ly<!eJCspTHSAz2qMo*@7^X2g+gQJiSp&P^klnpWT!tjU_OQM+B`yw!P>JtZJ8NeH+(6~${IPUc%uHa@H;hZ*<#2iqkWMj;-jGy4NU5QP6UwjaSi^Pk1W8#6LP<myC;Q-8$5Zx}+4*L)&>m7R8hO>TmO8NEfpoJ{%iy(iTmbZCz(*OVAnP$uqFvoesC?XqTBTXS4>)8JLs*wZUON~VE3EONfNp`E9r201#*m-E0Xd0;FU-UeSA5V>wBNGX5%!@oJ~A{SkPQV$zhf@Zr-<Y6@)Rs}-V!eh?sFxBmu}YgFP)ypeXTY5@I^~I5wL+-c>SU{VVa8n4)i{RVI#ZC9ymj0D-$QO5)P5BCu;nv!6qVrKL$_t-De>Kg!+%Z&!Q~*`R;wh_%Qs)370M-LsJ<LxF#N%_plOaIjz3nSPGQUUR6YBd?K=t9n^7=$)HA}&umPyIkB0-{9S|jJ{@HHh6AY!22iMWffrQAPdWQwGN8*B%oeJZdi6g(0X0!jqkUGL<ht4uanU$Qs#KKS`as&Ec>%hd7g~BFQjq}k#c!S*u}2zMADG4-1!dfmt)Z{O_F+`6XtIaC!+wa{Z-*uS8MN+daTJl9GX0&%Q5c(wao;K{4VUENM4PN{it{>w;s7K^5uN@w*__O2<)F~Z6oSK#i3yFL$#Sa_O-7U^8`zPJ;{(`hYT<iu{@)cTU0fcbbeZ3X)^Q-p?rm+ZWen^rL`On6`cW$E>{%$=m2upbmf$24HkzJe*Yj_JBEiHEA}1VBwylv7Fi_bN(J^X5+2<g-BCQoz+v6a5A%$>lJLi?J-t{e!oZHlpH?ME?y;Ra?_IKw90p@oy)sI_#c;b0Q*ma6ht0Dbtb>?07I}htqUcq_Y)Z$TfjIMd@zj3R_CL^lEHK-nat!zAiC6#1x2e4KyQDuZx)BTuB@_4=Km&Y0grGUwcMhkwpbB$p*S==btwbmoiucLqdVNnc(LH3qG_pr11KDR;uZ?n`7lis2Kcvu*SsCxpEMBVTKJw3j48+99S3PN0?)v<7enJ_{dWQfLwI~h7wA0tKS{_Hx@)W&R83q>E^XdBi{VCt`Go!S2Lb<$8*Dg1&J8qM>k742mkVz2S6&_S#%Xa@i`;FULviZm&_fCm5WC?R72G6$-zn;?r5PQv}IgiXbd)-{YZ%9ph$RSTmiUU#)Qp1RBwnTIM^Xy6|7DGT{%);`F%i^UqXlUVOia@K;ra~ZkS=NJik==(9F>lH{aF$%kl)x0Ecp|L*3#xS$w0O^Z5o_5aXI&MHYzeZI{03?3NtaQY>e+om@q|+Ubk7zya?@>0g57<*bR~J65suyjUt}=#ODYm-ij})uzfC{!pdd~CvgSLGccaT29$SABMV<nA%E(nqsNQ}7zEX>6z_-&FFo#H<yE=@O-LSdVgml26~qU=Os^Ps~690!k5CS1WSTNxSJ&rh~;kRe9@V#pJTszDP`&M^1@Q4yYD%71T^c^8bl4j1t*cielUKHQKqqHCTii)4jY?350EW&RXZP44QPm^!O7=wtV2l(4VD5x&j;YyLN!8D^VjppXjcsW#iFym^hbr6~4=lan@e^0~w+r&xrBV}Rodli=;pD9tz%K!GHTImnHK545-&b<*2QI_r&ks0B&%+3;8rRrd>2S!y@+4eXUY&2Ms(aHbEjr(hI9{#5`g!AwK6|HVqHozP1k?qA$K!fKD!2^NV6)eecGrgSf-J_B`gh<~VT0BAW+S65%wIGnx~i90fn(Ke!s`$&qN^q95RXg7rA&`LT)iT!k0F9mH%=HRgMmMs>ps|~eyF+<f|GEdQ70DC>?WwI<q&5t3eotDaG{CNa35~`#oZZWBFBL=LgA?XaAE_K|UDE>_?TRPQ-$tEciHFIG}eNvNhV4FW&;_Y7@+kw4Ocr>xVgV=>};blVxqn34CzBH+*K1Pb5QO;Xb?O**$P&yXCQ7@=xAcjRAy;jQXp_}dAOrhf?VBp}4GM<~@^4Q6_lI6;(1vhBnx14-EUAl7X1aHbCQnou|^EAih*tpJ)=!hG&uWqT3d>AtpTE1I+hiBxCWj*PeW^~@dQhM^viUS>>?w}{slY_Zlsy|U1D(a=uh7P)X?>vpeoyL*zZV{Or-S<wJ4s;4Ev(*m-h%Y*o(9Oeh62^j~j7R=XEx+UDC5y5)6Qn4>(eS$)*x&q_rieRTFCf(`YNB8Q>XImc;$<FL$KhDuZ3Ry)01?!luk!&1{J9RnpjA%A&}bB$E)8aUI-@@XBO@!~u0UBH5dE%Jy9fs_TblJlWjN4EWC1fN2$5E~v?w^cCq%GOx$_9hk`YK9mf<)ftEF7`?8`8qhuAH=<YlQCVCP&B!C>ne&`SOwAE+g>kCqXEUsipO!^R?-<?~@xF>Pg>4Hq&~)WJt+r!roz$vL|0Q-jlSy}F7BoQg7L2IbFgUyV`E-kN#9j?x;kGt{rwe3@lS9vHq^KGmwVD}z>X7sR@%is&NiF^Hxqu&k`<$N4GJ;(D9}WtZUvFh@^Xi57aRuqct}vDJmgmBQ1M=WS31!b`lQ_YFE?@|t39#MLLPSfM-935Q64>sZoHQ$U!^ld49OUzQpYeOHOrAQlu!CP*MOP`$#!7*e@nFw!`{Q>yc~C}?jfrCso9=^<`R?m+V<Yp=$CvUB^vx|>a&H2NWDlYUU>rZGdmeCt&RzcE{BY^udS-<5RPVeWTJi<qV1i7-&qg!r;72O#%-DoOE!=yXdHT@0AAPZc1*)AQ)sayvj$#$C{YXIas0kN&<A)koa*SyUK{SDw`s#2xU$q&c7&O5B*Q%9U^NbO9(gbzf_P&kvOXEDe-2NT4WvJ<;x{H!1L~g(o+)+14^hzOsl#f;wW-L!T6&t0tTd>WOG&EKDs>1S=iX3mEYUHFM^{->1EiqU_gA()!S-g$}UFv0+>vitCOXw-^qA1{2a~Vq|{?o47JIS9bH^QGJSy-#gDzIq-FEYZ=b~!>k|hdnUg4_QR52gso}kC!4A;GzOeBWTyteBc7AI%G<+=E`6cDr~Fd##?>Zkwm=f|M6q7G_T*iR>8bD>koC#TtS*5B$(WJYwx}Ms`BK(b#*}YJ+XjCDt7r58RlW~Yu_AI2Q7WNe3zurIXk&uu3}Sp)iK2{mCAQkIvmFK1SH~pE)C-=~o8<Ad8w5oB@n**qGf&_CcCB`5E^vXqjK3RI5uK-B%N;kI_yfF4+jqsCaIc3TAIoAF#6ZfFzgHnFINL^G7>+j?EP}0qdX^qOnnsQJJLJ-|9A`W`0aZBkzJ3N}c30O;!HT>^1L6X>rgL73z7r^9Qy5Mk28Bh@FjLmnELuLn%4_9m|C%jPK#fTCfaHug|8L=;%&cEtG$BH`ec)R1yc3MAs(a;ZB~`w{QanVt7dVsR4JvPS5QwaAY0y!(C<qOoVH5<USeSIc0h^;x>pT=p**fltYR9k9C1CbELV(i(r15n?Yq46Bkp?GwIqc+?1t_r@H7FX>LG^GsMVOAN%`<EunN54Rsz~``eQ6_$c%0N>5bUzKZlyUg-a#I%*u%deWac<+g5@vfEO+Sx(Cs0oPBb{ubd_##7D+&iVe);rC=A*Bi&1ABLy{+>!2CIS<K28^l`PqhgboTID|y<e9|uwbNLFX_@S~oNRLYU~?f-y>ra#-)P_&`9Hj$H=@LM~_)Y=CQ4O9cf-P~Bx98RJBvgELc$$H^cn8#LjIEE4k2=Qc4-7%c!iOAdOw9<C7T5^c-nj7W&XcLbpwn7;{qkf@Eru@;Nrp)}y>OjQ+$nzv!GLI;8d8lL-KBvincINmn0}S$qolSOg%H)TYTr(J354*aD$8(1J6<tDyLTTsWRL5KO*+d0cj1jD$!6Kn>JcHHz2NIO2#1d1o@Nj3yq!^B2+EWAK&U6fus|9f=C7b!E*KR8&QnJDGD8**I?k6v}U>XZSz=VxIZ(*Fu*mph!0F68f#hXuo*7#uXyAD2D)zFQ>y&&s@j#~APuDX2cesc`Z(moV$sBi?wSrAjnmx*by6_Kdzeb`i*N}jbQ8YY<7RyROk((Qu*i=f4|+<PAw4C@K4+|QgERln~iL9l6VV(BvIq)wvOp`@85Nk=XPKXOU12Q62hH>cZLnd{)S7^i*mrvtAx0dEDRIKbg|%@w8~_Ujt<!5>^RjK2@MYmw_XB#!=akKu&Smb2Xl0WT*pVC&PYtUe>eeifWp#`RZ6tgpj#Ctkc;Zh~W4T7robA8W%_{7|y#v{3ehxz|Q;Q7HvaA~k+l`?wb<EMm!NlMQ<9Icq!fJm*exxLyscHzi9dIUK@wq#8AHW9VLP+K37owcLd>@l+(d5(hJrh<{zYDzc#-vraXgW9HhrJe*PJs#f&Rh@3)P8-aeGtW50AAqldcCk9yIJtz3l)aw*W?(&85_;@H4!GB%n{*48Y&sBO2ajLOG+mM~i5Az^#jDh6J?lwvj<aJvL)s0`wyO4#~<c2AZ$A(D?O+o?nWHYt)(I1TD-Ya^j4fYH#l?<t+&9EE2&-(C#$08NM#A4P=Ypu$?uw<ip?ZcUp4x-VPVwlKi*Dpoiwa;hn?c^jb2tZd=<3f||2DkJ~T0;>?Y_(5}^S&+NQh1Ox4<`|I#UGn%S+9snXJbr~O_8a1tfKjhh2j;wE8(=2rJdyS9lBI#^eM2#vS}5G(M7_TUmIfm@Kj(UjXSlCrNfK{MWhbaZ!oIee^^aXI0lDJ+r2{Y?LvbuYqc)G%Wx1!LLmpw#l)|-8k?8AuO%97C^qb}6J(yhNKsA25wx%t##NDW!PPjtHYoLd06Lb%aF-5krPD?d=F|Gwa;2dnop&QE4N64rvH%O*3-(EV4;vXF(uOdrke?0f>z-x`y}oKWU{loST_SrZ5xk6)fTlk01OjA;Y?W!(REatqJ?lb^OCYVsBZuXzArU|;?7GvjL@*xdqJ;!Dn<doA7SRc>Q$LMPLcJJ1g9EKl;#ih4*3hA!L$OVp;Dajr4u$>zl$%<&`i%0};>RP<Yt*D-2S$Yg#l9xKNt(eKKWVyqI~f5+oM6%p>)!*wh)`B^+%Y2)-uODP)6R|&RYURS1&yf`WSTsrEBzpE(o=#c+l{%qO$mq>2++a&j<H@?%RVTCcn~{$v&@7wv3muV5lIsRH5YOs+}S~`!Qj>P4wU_wH%Q+nwsS)IyH+ZClVXe=i1k1}N7s@Aru$H~h2d44z0Dey;?7J&Jx8m3x{GeBC^tw7;A4ZL(~Px(C}6r<9ky({sA1s1SjvPQ=49#>Ek{+va1;Yqi<@qjVn`O<*P~-K021Q+6s-i7cz)ny7++$vtSfkF>1v86w>?E4{zp;QxJD*s6{(SsZ1o81Y`QOIQEe;PIDU(Wy)4bv=|AghU*{X2tU@_%lJXCA70`G#kVJ$}(SD<*@m_jprg8jrzYCXIhrL$i7e*PC#SpEz!(sx|>5v%x(E2F{N18BlA*OBxEZUZ^7!^kqLzk!rZ*yMJf8bv>Gg<Y<Ny2Mh))S>2<<Hi09KoREP_!~A2GOVx38Y+&w3STO6O<4bC6L~tiW0q84843*5{RHY+9OjSHkd=aN?du~QQ7r*+}}eZjO0@ImN9QR)<VpJ_-X14ryvL-Y)LI2{{e;cY<KEudQ6g&kPB#UZ5|fn2Jn@=qJ^6MD;C;fF>LT&UY>EDA2XN?O|@>9JOLeRfzb`U{5W>f{qGly9im9M3CSmb(|+Ai0f66m_p!$jC1IdFJ~*|!IZ>eedR}vV0L~}tN`CP_8&*yLE;a$E%P1H<rBStWa`>HfARi{a(YpWhSBELgV$V>(Z?Nt!T`XyTo-w#YFh80pIXKW@Ot-IEjM)cZ24FWM-1k{#&#hq1v;XUoh-PeX*dPMa-}e>@tko@}zT*<OuE2O_qrsRU7B&85h&ZFH>o9!2a=(!*@*dN!BYQ+>tHIKz8?j7$3pPF-SK7<cXk<dpysI17anG&XG&A;wZ+-<J-PLg%N1GWFAUrcDW8{{Ovg;q{#wmAs?Mli&VPrT11n8jy`GvlEMu)<bGyws4#n3}k?yxNDP2JRR77<ck(6un+10RxSRU^L+0JY)KRKD^FAh|k~F?Bo*zoh0ge{9iPI;C2w24*wX+7&#P;8L+0C`}rf#A=gtqU2O~G`y#_^2R{zYyIv*(h;botL<nJ#$sp|1kt5hPD!Fl<prWixR8A8hYE_^2pD(<Du)@vr|t`eigF4#jMBTn?eu7(bXqbv>+X)Q?$qoD^hH+Id6+*-GPT?vo*x*TxHW^c3eG^R0sL{<Mny&?g>ktjxK*w~uu^DQTcOGT<{iu*Iuz;o1)o-mLt?|^qari?^$U`2zz2|=4S``U>~enyrNO&2e5V0E!bDlEe?QMwcFM3#Ewe?ykeRHK!lL|E2SIUNDwf`9<bf!o!>Xf5&^tjOQ>a|YwJI84W?o_qD4r<!jG)1|Q^jDPf&f27pl(4+5Z3~);g^h<{zgLkXZkKv_)Y`Itsg_8hm8<C!7s@bO&ppNJ5<E*(@G5DB_I&9Y(Rw+TxyEz(*gQ?n$;tdpg2V;#@LO?4Tidys-vJL%G^O4w@@(4_-*k1>};l*n1}b81_4nTd-Vw#%CW;?XbfuC`Uw5v)mP?r{SYy|q$Tw#K&2-gc{_M6Twy6R`uxZZU^s9ct`iZYW`p<S`c}+4;+SvE(<{rK`hs1vNUkF1!xTKSPG*4T^4kiZ0{aX%9`G5|8-UD=5{3E6NcC4>4IW9`dbI=`S5E(G48&69rwcKlGCYQaQDM3Nea&02gk73_1rB@6Vg1)e!mGvJ3ZwXU#SKWQ#wH%D1r6<;*r;BrjJWJ0Nt9q+%cT3p1+9TjbmXicU&xV%(iV^vSPu4+nIRY5epl+rl{|XS#Zs6H`Gpm&zs*`>J!}w${P?Rr)8)14W@l1<jC$Tkl}52~NKT6#zN89*exuY^GQ95x{1ITAT-%q#Q`Vchq3$|%CQl(8<0d$>Ej{stoH_7wW?}s)GPoc+i>1#gS%i1%+uq+34|&0CI5F;oP12`-<5?=DV3viH!<qzqg3u4q9CD<%o`g`tAme_d-_{H+SmnO>?~?)8J8*-1EC5U*v{n#2K!~`-0yr{RIR$1EhuFl!j6PY9K*U-Yv;?wQ867<Q`}W8j&riwT#Wq#nz{m(J*hP3*iKmB+tKpxtTlDP|`n+5Q912bhuB7Q0G>hDlub8YtktLl0gg(f-o*@h_>h!)@NdQe4G6cgwforY%C{BY?2)+I6h6>s;&Dc6JXi;g?;6~wJ@t@9BX93^bx4baSMzsp-H1xA8RJd}5h|>%5VF|}J0qUz8X9LP~02}GsPUNwBNSV=@KSbngsgXuk8v^Xy`1ErY;i>eza{icmmV(a-B!jgn#jgvX6=k)+XVwX9Qr*3o^?qmwvdkY5xuMULKf~j@uf0ii(&EYk$ruznji?KDO7WkV_QfwIZbY)7eNJGQTGKUh?gU)CgDIF|a9UWdLzD6zQE4nwAsZHv$>2|DnbO{#whIKRYJnA1MBO~8R)sWN=r=$`)2O9<t513U!gwJgJ^6B+L!io0&EvGv?$x9=&d)!@6sGDj?t#dlmV>v*-9RI|(k9Ivaw4NxEW9u@)5w7ml%QhvI{(5?$v}(-jzqsr5+d$Qp&-5Grl%kvK~=kn^Lw|Ju9<a)%Ci`m<ZP}G#;cr5KV?L<PufVnXiAMCk)*T6tTsn7RSgpfOTVaUEF7mB%d~w?JvB9D@Q8%>5p!S!LZfKA&HY(tI~j{J8VKrNK7$FA1L938(S?plr7i*&dHz09P`a(-9Z@9No;0&7C??!34FUk$&MJ5&6>r~ag%5!X?9wFq076>TqSsN=E^>yCn5GJFT{a2iZG~x)xirlky!#U&vh~!g7{|VoA=5Xz9WeO*U;&7r#*mC1fdNJAVRdSnG%8*w!<L+YEgdMLFruY@QVGP98_Ns{rT9AlEOvAK2b8^v!c3PV7AHx$`d7z{pO|?+*!G^-sQ9}WMYcU~68>M(WMyUgUV#%O2~y6_>GZKvtl!?&*E0|QT3a2988;~X>1*(iPHw!^7xo>jw1B!sCEOgQ9Z&D*IHfOOwEkN`Cgt7D#-A=`D!;oZMrc$t4|xM6gjTs5MX@sB^CT*`oPq+@bVQ9Pn{rY*hye5Hi<V%kr9<rTk$JFx5&#j25q9l<`DX9~^2@*tX;xZa^a7grHk3qiWrSxhs%WHUPvRvCcBZ_j9ub?%5R}tl!E!=-5Isx9sMHANE`maHq!hw)7+pSS>efT;T@}pR0z+$`;2hr4EZ{VTs8|Kl-1l~e?sHr7aw6M8F<|cl$x$P6i|X{p`ts{Qyhsm+a&1%!&pj047?ylh);U(sS{_kop)FErRDc24C*U^QJF>VavVRm2v*yz%Lw6607$U5hXbAw0L0gL~<$CSiD(>q3`&6FHyV9$CWf5uFMo4C7S35Ad83_g^Gv3f>1s2pKg3~h-L?1)SHKZBKoM=ca&X!(0`Z9hc5(htIwGO!4#xooUQcTZpV4DEIj^IIT_rg0&V{KV7aNYD+0j8;s4Xm+K0Vcb=IF4%|S;U95B^S9KvBPm~omUg8cVC`ALHx$Iaj-=#Ezx?En(YkUSnY)139AW%D4gUZcsYHnYG1miErj~Eo-7WzW)k8T?GJN!h3^VBfYl)sqK^-pK51>n_JVV3*dr+=Lju?<i01P*9cb%C(gz<6e#I}RUx0v<Ko(=A3S<IOfo}ca?;+*BMtD8+<@t5Ko3}TQSaAapYg;Z|#1IXzJg`?DT-xqG@kq;}sLnJ}l4X*T7Kp<8lhSl{o#PNPlfGXH)<?FkHAMsKUBq5xgBram(OUv<3?-2-{<XWe9bzsV5VfC1VS<o<gh5KuvI7iIPoyX>!sbi3)%*<LBhUDH>BS5>oJe95Gz`@4&5M_da6z3=LiW~(CwI`G$>M6CmAXc0{*UShob*NmbDsT2=6^-r|93tZK1(3ZgTu-Oqae*7S#|av?S%cAzhokKiKjRq=>KfR!F4$h?gzjO4Q5WrYN8%-sixMjA7$XV-?6ZO-m|p7VisPBQIR2IIM6CR2Ls1ug&txelT)$(T~V+NpQaDpm2qg3mU8;atPLdnBGP2drz;uhn%i+SH;5FWJ7@`7QVUT#$!`SlE1n1jk!F@aOqS^*kTpK|siDMi|8vx2YZc(vkBOH_%yw=%FhCm0M-ZQP7uc)^ZAf*aM2ETc$RNPr%RBW>t9+mg^akP}^-NLqE_NDgMT#x*YnxIQc~Hj3YZH+B=2R^v>x_+Hmw;YI`VP!II6+qTV;3MD%ALx4ewpu8O8StIgq-OecP9%ulrvHfL*ni$;I6e6pO~!vl<Y-D`WHb)w{4>{iBK=aQ*QUpMv|C*U`v>aMVb^tK%`BFKEqWHbw96_L%X|~z0WE#uuHL_na;zuULG$~lKN`GTy(|h0%r8M%)@f8X?=@~9PtOwjv3iX7j<^6&3!vuU37u#D@63Xi9!6oH(n}X8m<CIbP^9DfFY#}Oy3AjTT#i}cg-AT+uYO@gE}){8|j)l0CC(i+A0r2a!vBh(5#GMwVo+O#&Q1@H5dXK5kl8zyXyXUrie2hISAt|b$r1zf9<`XBL~xhzr%qt5f)TNBmL|Sl2SK?p}ITB-r)mgRfouw8o|<?u@Ji=j*KtufZxJ;aNRcyYuVh{g(T&Bb^Olb)7D|v#}a_k+I$n;n3!1t>XmE=J<ICG$H}z?45?A9EF*g|ym1Q0x}dOb0i*_Ni7nbs+WyhPVfr!u%{$V3$4fflf??DAyrr<;*sx|Zbvs_0g>%!18C&#Mw^98DtG{jS0;uYXXI{Prye=cjR-o>%p<i*cKQrB-1f$r|?~xLOms7M`BDTteO)CBxaD^5(<L-8397bLLX!}J$r*Lrml6%J^ww)cy1RsQR2alObQa@V14oqj{b!arytQxQe_3AXvyw*Jz;vzL@3~Il5o`Mno%-I<ST#;q}Dp4}Ay_nGhM%sWkgK9rkrdU5(*|R!%EK+f;fi%6MQPYl~IHDk`4Y$YZ6{!xWZZXmM&c*)F3{SX;HLjzXg^-B^7H_25xXC)`U2%aacG!#pV!5>n*$<PEr}_X9VHtd>Qd+bpp{#4D3TTcd#NJ;I4J7WuP^~uz;XshQBaQu4MoI&s@&hY5qF#{t*NQ(Hm+~0b{44y!`z{BH<Zi>edfstmR|;$Wi2a7|k%fS^bKl}F@ZN>zzUc}{1m7d#kp>@Sl(?=U{KP;4ad*rVzeZL1FGy}Uxh}o%1nUM1SxScA-Y`FVL?_6?Nm0_os%hX9tlfh}Ej`tOHHg6a3Z>n!7H9UW3~W>pCASape7A5&*$#s^bhR5<GxvQA#J_m;BLnU0vBs9pT;U_2H^DYQZiS!NC5R?6kG?fiK&G|+0uM^etT@<kdh)!qCPMj;ez=2mZ-gB_wUTE3P1j+As)M79^yv9LdXk{9Jbws+vOzyF@ICJw*A)?UtUx@vbiBKY3yPILVmUAT2#vR}pCy97n56*XZ`e#Z^M=$W?jgzyB#W`zGj6ZgT(@v{h1@zug`aoZ^@s|vHhcKEOh8?b4B~I5x(1VC{#?Bf-(f$j<sQVY?DE2{=<!~zlP7%HVke?D`duc{q4NZGp8FFD5RT&Ddq+s|7~d^%)V(}M&4waN*k-Xu!g~PHe)Pw9Rgp)0SG#Vou7JB-$uR)S)W_RHBx9?@pm}GPCE+*xhD_X4nn<ri!9>3}A^vxxg7+gDf_LxN2<Y^FD^H2q&D&?p%rctAWwG~YAKAPn!qjN1o!TVS2AS+3%Lxf4cp^(_75H9txFL(Ap)W*Isv}cG<DSb*b_I5;-;|n5|FtN8<XJ!21c9LW3!&Z`2GdZP?9+Cs(Bxp|ru^%vM5_X^!WM+76F)>=rMIJIE%KX(+@_90>nYu2RFq{OgY}sUiM|o0^3vccZ{`G}g_hWxf45)*Pa!yUEU_B;^e$>pAom^8a=E;Km{9uTub99|a(t8?Gc%>;P*j1~H-~zNuP!ZGzWT^zgYIpk0L;G>@?e*`d%x;zH<wo%1Fbhr1~iWvDDW`@FI;vJSII8Pp33gF+N%oGK#P_!`6}ZQ`!Gj*a^{90SRp07$8-p3>|ao8Ex&tM2yhvn`M9ty{70Qs=oIALD0DdSBGq=K*It5zH+G;5kfVYi-G*$#QzYHO&yz>7yiLqHoU$LS+Vh!31}bp>F2NM@U%r(O9*i@h6dM~BPMLn_W-EzA*FjI9brsO;##vcr;IRn<cL?%{ATLc8Mkmy79qLsBR{jYekXU>3UWhCn%x4$aM5?98Hic+=A(RZFw}mS9s-+#~>Eg)2nOjg`=od*>>o0$szGHD6J!=UJmINZiZfUj8#Rree0{rU2d%>3amMYg^60spv@9608-@`>KRT%`3g?+NspW*If653*Q*h1<9@&EB4;xmc(ks7DkKn;a^K=afz)jiJgDvDSCj~{<;8k<A~QTQ#=q<5tZ*1jrR8XiVDz6#<IjLH@g-z!PAdZJt7FqegT=g!;_7W3}_`+VOvK#Hl%+eRtzb3S0XyHfklSD`1hFpc?3LBPW>JoatUOK>7mrp<zqd^0G@TV=H+?6vvuCIJMg`n(1-9p6#ozBEdwm&n&?@sUZiT;Jh0e&5tB=8OfSBn7@cQIO%xD$@@U3Knj(OK;EJWY)PPll82x!a}OpAFd_F4oy!cb&R~JFJW}Q4=O~;_DyWsz|Z3U4$6NJ`crI|YK%MWGHRn&0yPRFg=~zM=u|DZ$QVXWws}(bywbPuwEY2yiVOV?wIxpgFTq-?8n0!Qi9VH@Skw3M`s^a>ib1*po5`^U=|!|~r-+PTsq&#MLD%fpP5__}6-=S=$VNm4sU`akbYr{jw=}GC(d8V%Y3#&WU7dEDGrQjO1m=#4R`O&V%y7Qpv@V}~1vx^rQAlL64dMu*L$z5l007uVVPMIm0;=c&esBy&;nor1?>#5feNrpMhONCuQ*x*;=C?TLzP7^lxtA=119@Txusa-^MKkd+bKrog7JP$HQm5tg_d1~x2IidNz(x*oUvm*9rlQpgzS$UtR~%n;SY(%WukJ$Wow>ZWd2b$91(-CjSj-RrLa?pXi(X*+Ue9kBhRk<tD8iq~dkDYDkSgc>uW>hN@cl*0Z?0*;FSU(_y>G5mek603w?m5z0$hYp?;0zKE@=o$MIq>I03rrse9Sfvuxbwiu1lUpLPN5*XdY0}&A~p!)wAW3XGYE!0FZ252fPzoDy~8p$oz|hLPBZB5?C^0E%LXxl`d@H22H)tq2JX28f-V~3hxi9UeBEZOiED0?yJAkAn|<Th!QO<nC)5+>W;^Nrw~+-6%I|=bIT934u+9wb8lMTb4SY@^GLxQ|INgE=7<OJFG`Y07z}yzQ9hKXqh`d^dI7P~*t=ucOF2R!fo}&$cs%vRvO$hq-^)pk(O!ZqYH97>lS$#WYMH0qgVS_v_G;LMUltb$K!15(MxkI<q`Kx$IQP;X=Pt_R+#niwm~a{tQI3Uxg`f&^q`vCa=lII0v|r}1pUoe4lc;E=5176!X&rodZv(&wFT_k>g`TGRvjxHD!WhDBIq9f1?^p@jxHAj&l3)Kpd-GakON1tmz5<Lx`6bi^I}<@XRtK9U2CHkIfOrzG-(3bp`7?3v-a);`UKOm75ks18u{OQs3KwRN&aRI($P8;#8V7o2nQQ+4#V|w|zw7OlHDU)cW1l}i0DtB;V{$i8_UPlNC&nHLDaXQFcYxj<-^{!?g!oPM^fn<6oG?XR_kZj>+fxkTKez5?JdNb*<YAej!Xi0w##7U&am1Q%LJib(W<)sx3sD!4<@dDkF$o+EHCm9Uv#@$?FQ1fo`~*k?VIBbTc;TynVQefYOi3`p5Gq)|D2*LfOIQ#p5FwM@kPsD{hp$U$)twP#*r|{`($oFko7#%FS!{9lal@b$b33<qqCItGAxk@MeAAHyM>g=TQ=w1?hUi~OBhH>6P~F7L40}do&+XBPbKwMI9Gu#7J@(w7DB-T>rus934~BATz*574E%3$1QlF(|Gk^*t5}3sy`U1@dXmJOy>I*?Le1>6xkXTezFbiQfc)gCFzJ!~k8ICcyDZSH|OUJPWWKtv7m<v8S!d^B{9PJXZ3@du0sy>9d-`oecBYfwR_gg9faWjAJ@^U1Z4E70o2Agg%*ii}c)C7NYEKoK3wRqU!azt0-Ry(0b|FwKTwTqT{(@Wppl}}hnZ_IxQdWIAQBe<#7QxCcFk7rd;rLl|uI{iSV9^xccBWg$OWVBLvoCX2&RvrNR<0VleS<G-bK7pKAF2Vn?`*6F$%lt&bolv8jakg#x1KNbIBw(6Ux8s}sH`w`o5j3<t^D=kOdG#1NF+ZXr-unbP3eATV`xT%THvk<WwLp3$C*SccS3gBTl#H$SK9AKI%aMDVu=gJ5T32rS`QCFrRgVKp`8TS@f%8pO@cG|vFk9MNtFn^XBRg7jYSw2HR=&MustJ@Lh2mpDPx-v5{0~aa^}dwZ0XlPp6*=&dwhhdHriq?Dkl=PAyH*3z0Q!$_K#$OdX}|Ss&m@(ZsEe8{2skUdyLYD8-fRMW6ehCCGWk?J0aO7*0rbM@7SeWS?Q2(A7&B#;hu8CDyOd4yMOsXS^*>s(JutPbPMv)*1a7FWH;wPH2fdHBlrGy+SMM8m%ysH>PWtqnj1SVdjQ*a3hr1MpW=MI#7Gp8<9Y&ge`6uxF-F)(*II%LX%t|mNaNpY8A!p6F7$`ume0&|t+YWjG>)!3IF>_AX8igy0q5JPjKey|s%CJfau}{8SOOi<TSjDg38qud?2ZMNAhxBDtg%*9T-LFj8%9%znd(6?ZD(9T?LNC|jyGwOElQsh3qk&^WmsRlfxTwG_!jtN!6-PR%{9eViM>@R9R^;USY^b2|G^h<BnhD(UhLCHoSSiJRV$o|Hp`V4$+-I3{^gGHdavI^ovYmvwzZs7w%+@3ux1wT7p(1ZOU(W6WFOqzry6Vi~#G?MMa|G1I0@FMKc(y?K-}R9l)_g_jmTYBdV)=tbh?M~zodtI-kXF$t``=Ev<h^UIYGlT+j9VF@kB|PyWDHoa5P?Pzd^~z`-Lz6OempvNXOEOfsijgFs>)T1n*ubdZnOXwJerc66avMT9z@yQVRp6G1a8^%Rv6UIslTygAikv%-=`g?Mg|R_PsxJr1zDRkRD_0FjpNWX5N@Q<Y&27PSfT+%8j#C0|L&!3NfOB-l2l@Vh!-3poW${&R=6nwiuq4@+LJ%p831)Mh!ZU)3vVa@0DuuiS<2CWI}8F6^>eRdd?XY&`z3LFxSpbHOIsLU&Oyr}F}%RNQxu96A~|Xbv4Vl15?&p$13#TJ+JE`6QW;~_Jd{jBpGH{XEqk}sNFRbZ=Zy2WDrfEL>ivh}rqlay^p4cK)pLH8f9F?@CFh(~vQ_~>Q@EFUF#*p6d(R=QJt_0rqI*1Bt(66+(Mme;t7HA~ewV%?i7W}Ba~ON@Q-wq>^3x#JJ)Y><lezk)IHULeQu-v7f2nQzzNf6Urc78?uXxV*l)k<6f&=tv68uDtM5>*VY0})N(Uy&0<ZAsXYR|zOud#T#_h0!Lhx2`6rOoO;<ZvVh$4-;x)nB^%G&eKj;0Y^znEn68;nh5mgw7Ma=Y%7A5bCC&Nj8z9TWF;tu#I~1Hs;BTq7x7RIQc;iCr6>bEjbs*)v017SJkGtTqnLXjr#Esn%*xlDXY+wwl2{rG3_~#jEQ8-eWZ(U|9dZAFT0K$DO1>+*9EuXmMg1d5>Bj5!iDpAZO%Egk2RwR;UUua7bt4Uua9dNUH69M+F2R9+;0bIg~}ftvvvCPEqB67i<DB?b3e+L;#x=_R0Ka`S9cF2OsDTk9<fs@9aE3*PU&OZHDn!H$B$|BN~fjLWqliR@=>l)ht^8J6IbfA4q0ym&LC7XZmraXXiC?LW!IFD)iI%7C%cyAwxZ?f&Gb;tqoF-k=jyzOa$<q<(?sn~uz0D}<z>z)AI{j}>2TB1Va*N=A1Y!odC;n`GvwPiw26tywy|-0zS$~l9XBe|4)nH>?#|0-3hf}%nF{4)Dv}LGPytj>BgI(y9tliLfsEH^;6TB}K^N$Z1`aYJBtS4Vwlf>^Q8;jz*p^Z3WAa^FXL4WrP<nnKp~6hgz(|@olLcsZZ*@8wo~_&osX{_R986QFPDp{&V^Ln8U*o+5T9{RGbP!mZR>~5it*mAl0X0bE?%Lv*U3a$0JT}>Tq~2ubUX4{%RT~t8bJndYc>&Y#<a7&_Tg&~N$CIaN?P!$7tOOZ*WeFMzlRy9%9FPda;ea#}4aaGk$RBA4vo6ITX+AT?ndE&Y*t^5&P5a$w?YnT>UJCKWVDC+oN}2;%_f!F&mA#{fZsBLHor`}wr^X(e69j?eJ1Y05#`4tGC=w&+_`K->tMb-ie@=yqMjTw`Z}_^?HsAlA9v7-$_$r_A64r8;4{j$^32Tx41g0V5BH%)d-jP?EC^ubQx^6P~Ixc38eD*awqB(QcEl=^F&?CUzn$iXp$dH)1@?DM=E1*|vV9^5B{g0jZBtZe~0)^z9O6t0R+CvHXhj}{^ZmFRXJ!wfo7E{A`*>iwv_HW5tT|fc3oN+6+MKBtZd@T&Q@;XUF5KV{OFd7`|v~*<f>iwv2lX$pI2zmx(O+mdKhKE2y4J{nethY*s;}=Md2`bScMq+{iS={)$-?;8!f`<#Q=j-#4xVk3i<7ES(ECoxzVNgT1q1G;rn8*FxQ<=^#D!ENj#Y9o_S&#Z${f^8K#*#*ze}*8a37)csEGI>s0a8j^yYOKo(#K*0e7s-0w$PskO2*H}w;7;IXioJuK-GGH$5a38+RRqo7uJzS=x2m#JIcE!Lms($SkX^8*gp!;3M+TJ=)<M4PU2KNc2U3$b%`r`2bxxx1y-X~BdiYn#*~P60ZK(#3uy|%__9-?C3R9XF<w8fne))m$s`CcVJz*1xRQz*?G5T1Jrr2tg|7+?;bRtw662QI1Bfz-z*>CbI6rDemsW{sV7~EM(Xp~Uqy(rbf|G#<b6gEE2`B~CuVa*28M4noWJo$bj4~=U2*L-|QF?3yjJG`dQ|bVW?P7*u;4g#OXh`;{$UFDfAsJYr6o+&xzQ>+E{-lRCAm^{Nym0isVAFmMyNYrYOr25z>NZC1OLMXcCCyBvTC}}w9|5Nj0~t!%mP9Bz^J~*5t6;Lrxm(%Dg(N*w__fQpuugPknFjWb)9ytoGF|M)%d9dG9APCWbCb@0j85|$pRjczfj{N{4CXX8!dM8<4n`&d#9tNZ=e13JrFokkc^lJ<erD%>;dYg=p7QN9;6f(J5l()tbTWYu@VwV)`#N+`$KKhNF<Eiy0<!a_Pc7z9JBzM*QJrdMuH$y)ko%<oLT(zATNPXdHr(CUH4fySgS;o&bR<iJVdyw?XQ8-EmInp|s-MNO6_ZU0Vk_vGL7yr)D*1(C+%srD*U5D&H#%1oEu04|G*6X3gF1LNns~M-8Ng@1E4QNH0Eu5lS;m~%n#Ko@vMZw+7^gi%vQ^>kP!OVO&lB9I<TQi7?z2r9UL5N-OO5jt^)juGKZJ#^@x4~E1N&{1Hv_AF)BIjjv%gT<Mm7gnk_4lcVgkk+4MDV^=Py91fXIPZ85XQng%6y)r?U*Z{%e`bcfG6yDyBq~AMgbMCf<&lP%R$Kqy&SMypH|X4yx3`_<O?)h)u(!aE4cr+G5=LKDm?$@I}RQX$lJ7Jssejcvmxm?AM(<PCzq^2wf4V9N<TZ*U+NI5rMm_N1?KP(4l$qvde2yuDfE-gYqYMq*GQj?vR8v)oe-EjY;?<LaJV{3xh$yHfpLSy%0n4?!b#IpOxrIbdDk{sJ(`k!W1||oyuJxL_`;G9|F&fL#<)*jXj(%z0KvX@F4>6KNlG6jmZGS404j#LDx^t9W3Pq>?>T1;J}9sn~AXcI}VIxvMW5Lui0in2ph!jij1&E=iagKAhJ7M-XqMqp4{k3b%So>*dV6IV_r`;#?Da>TddSl9r?jEx1Qc71hSrvPhm1fxJP?YnhRW()yYuNv%h`;I3oekkO~R;H2gAl@`)NiCH<2rReI@Q%puw|nnHv0QGPXJ&nemJ^P#kFUzNO87`FtC(GO&YmBKs`xoCqY;$5y?t?;#h;aD5K(Bed0RUQhg_%5O?=-^VsMcWCVhai8nN43by>0b-22C>sQE%!;*vxifN+$yMIF=7~-^vl$XrloL5vfg8(*k*ztH-&0JeVZJnDn7<)QrCImzj0@pI-Tyec;WMrFunVCSqU(lsEarq*lN>tvJd+;EaDpNmrk%KR&SOb{^xGEju9AFagx`GiC8X3X>N-l6PN#Y^^4S?X~6reSN;F{t>S{ZjxQ~$PEmptB-enu_6~T<J$VQcs9H#J=humxC)cBtpPh%hIEvholq<TFb+e6;hM*!hI^3CHoNRdV=LhW7y1<l2m-Fs__jttHcO|GKlLb`AEG!AN#RzyMg8PRup{6e~Nirb@c?HxU{+2r!X*c12m_s3qA56DA%U%TT5(sbS%kILex@yxUjnC2-BwKR%2K!jCbWU*3vB0JEcnBYe<zg{bi}WTM$r=wG(r2hJ05+Wmj;pdaMWE1KH%Wxr;*?74giBEQvX&ON(*<rE{svS^aCyER!FjGHzk^!vgKse~mn${)(1m4pD$dif=Lj1$Wg$GQ&JHMoK=_EKSTD>ty%B9bS0jf@23g}@w=r9B+I{*>qHr*jZpgYUXgq|xC#68o4LzCoOGbfQK^4S;gDayt>DU5LZo9A&_Mol5AvrQKG=OZTFU;?hkRx-O<`YZbKv}?kATc*yKr}Cii$Iw~io&p0>e+<s8DH4UGeiZ!STfZQ-6OTy&GmF!yAM)vvL6J?*7$zMy90MP-EGA<)L-l!K)N<Xhh_4qTmgYZJ)akjx2^OiI@4(aWi=5%Bbgf)JF_-%XPOZhi^UAi^3fQ^;YWkXkgio#Df;$Z5oU_&o~T)>uDQl={^Kj$KVqz2w1ZU6CUxGQ^#vL3B?wS?TN)BhuQ+hO^Saij@J=mAG_@pk5XV&4Rhf=^DvM)(a;@MQ@|+*Adf=91_t=FFm^NrnS*ys-pQ!eE<FbvlT#?l}pZE_(kfAicm-DJ6Y<Aq674H&8AUa96IV#IeCK-*k??p{Dggv)eZ8bEI84M0WC-E+8^cKQ{9s;)0^`Hw7rFd9F1Ogh<G7n}M)1`CBDjynPK>HuXq^x4(Tc2Dya9|q~DRd~4eJ45$rH&vy8*ay5szY(%rTSu^jt(0D*V{Skg312`6-U|hBZ`CRY!@aCqd<UjnfiQF{j=}2EhFA6K7;NdaGoH_?&oj2b7@2}xNSj3=xofQ8Wa>=+z-$ujCLuH&MK9wfn=7Pmuj<5`-(CSUl2MZuu?-IhQeI!LfL$)Ls&begO<SBcpM++q4A5AHT2VdHEPhD-$Z9n1DIj#l!ivZG6#$&kTzXq-(rvm(5qZCK5YRoU5WFLKSEY~Y1*pn0Kv?r&Gj|rt#k)bRT<%c*ws4stZu*~v+8-8=@tGc5w>T5(cy$^8qF`!bRYpLtV`?Sl~6;Ju!}Aryj|0gU`XBp>1C#YA0;{JN~sa{_2<;Fm{bwi`~x3YL*A-(`>-^$!AF1Kv;YUgO0GYVb^KOAen}XuH$|m*Bip~X%&h$SjQgX|or$gnzCcBFX0i<Aiy7xfaDpzmmGa-MBHOEUfI9zwMxF9?mm?0CK5z{Qwn>RTEhDz78K1ZSZ%aMDRh|X(d9M`rJsBC-DO`p*XDS3B3#t2-^Mffj*<d$Bw0TcocL(2F>45p4CdzvlE>y9?R%kIyu7p48Lb(_9P85+0M>kkVV69~ZTKWeBy!B#H|4UGgtVa%xKs&@xr3=D)B1f)y6U~*?f>BTg#^<a!AIj2D2vbQ`=B-912&nL~Ah+y!Uhtd~+fBUa5n{C{HV*U;=Qv&1EJ%Zz_9U^RfrcDmwahC`Wir&86$T5?D*PL-OM1Tk6QNFPNj+~HkEmvx!7Faq!7Y+Z8uwLtlcxX@>#-zLm$o5Mn#pm;{68=2Qmodd#ef1E4L2ru2Gv)v6~l5VubRqUle|6|^j^I9pE|CY09`^5Ij{WMmJRK2`^1^C$-Xs^4{FK{!VY!Mzv8&^7r|CvK^?Fg;Ey;VP_&IZNfs2qBUo~ES63amGqXoDOF{VCzON*GG=#nQiT(-J@z1Ut74OfGj3VPY6-xa*21vH6f?V5cSC)k_!iti)`Yz<jOu$b)rUpNxm==D*Q9ykakm3kq@7Vm%Eq3C`9P>b%-)C(w^Wa3A!$SWi59D;sG0-?ADg?^|)jxbhCV1e>8qM4u_-_<4!(U@A2HigICxLFxO-NTYc*6Y?mE2T31N{cG;-N$Uxm#VjBb@xmMI)87!CiaSoJ!0R3#7VxlH3JV0zH^df%;~KEDm`o$Y>q}{9Kee)@jjF_hC@4tONfGRCgxCNUANF!4^4M5Jm-;XqLe}vCA<Hy!!kP^evrhTqe$+_i9V<WTgScc`Jj&iECt(Z%93uBT|8$OiZBz5HCGcaz5MHF%X3XozoB4${1+_wkRNInt@?ISm<OMcQf`q&Vu$}y{Q5}ie;x6^{{AoUGO~Y)It(mkH0$kBq%GT-56s9iE~F(C_LV@=>lg3y0aFDy*|65x2ys;lfisHM0kc5A5Jljk`>Phf>(;5yE#pDReve&wwze%e{<g0Bj&(&GVh+ud`^~TzWwmfb>%y+t~fz9w^}&RfEE}(Ms}56O`IKZVpn}fJmD(nH!e+f9N^)^dOt)bgx-)kG#9Z_^^R?9?R1EgoVXSi3FIfV)cbhqsVqH2s~o#HMbITDICKM^A|k$(*hfvd0nq&2;pz|P6&MfM9rdc*6i`PDBq5k@uiXx^Q&4<TzdICTrTErtR#w(+D>OsZ0juzCW93q(Q6FGeZ(Eo9(Fo}?2cY!R+RZ)m5H@x5KtGEzZxdU^A5;lTNeS_p8k?>+$GFcN<Dc{EXGbcjfD#V)#kTcixKR;Z&imMPH$eI1LsaO|hO$D@>Nn$F=l-v&7bPQ*`Q8ay*aO^KK<cZQa#1>_*?n8vE)<s+3?a<*8`}>&?Q5%t;r!p_>hyx@Nuyin)m@3Y#^Gr1jY=3V%rJO%Bm)ny3({}BnKIrlUNEup3#=D_LEpaz^PI^!ua*oKIQF?f>pTgASztu49>fTDfe*s<)&;tai)_A36&L6|ao&FDk0NClAuFaz3f8;g!nxOMgf`#ZVZAN|@``Yh`BkXo8FX12{WM9kUiRltjC5~`PI9J-{+mOcygC{*crc@YO=a_DQ1}|4CbYTuhxN-U-O)fCAYN2=VN`>ua;xF2dsS$OdDh7kR+V$#ZGj%cW<8h?8+OtBZFJf|m|&wm+|%iF!i}wFn{&CMxi>~=KTGXMq%(w^_kjtnM&H42p@8ayzJm*fFo!zCV1@C=@J%Q?r<Sqt|68U^T^6e@RThmfV;Dd#rt9qGqFy@12}HENVVhT^PVL-**{s_dM_3SKz>4db&WBI0|Bioj8`9*F?eg8QtUBy@_Y`aLm8(4+OWcz9INU4}j!9c2dP){Css)c$WKw-y3VcjbRS<ff6#4Jt4IX!J8%-NXG}g^7TD3C96wJnLRX~NV0BpY%bh9e=f<ix_!Sz}PRv@6G9H&ii7*b}30Xp5c?H<5gNofxF+&<z%pWx2e*4gPyUR*M67@jvb#{amUKSZH>FwQ}WP8yz+Xah}!slU5_N|odq|0>7pugwuB5<I3UeR5N<;0peaREVA72t2MoLU7_b0N_b)l<FRL4b!p=!USNZ>}Mne08>?`*H>qoM$%t1+Bd$m@#Z16xK}s0B(I_|q<sFyJ=jGQ2L6@}JzJd!A74mwnN_D|)?=|pUSSLBEI}@w6l!APip5@Rq5#KJK&n;vQNc!|0$pxj-0sUP%?)tmz9s!O6ZrT@^MGh`j;4xP@y>B<#)(3TR%*mNfU<&pj(7bwvyHFOr(jY$BpSRB_)e404aTCq(UrgeKhU+3ay1nae1VI}U;XJUIBe@H<<xokI7qn)myZM)hcJm_!BKaEFM9yvB<%#9j=WCOxyBmm$_Jx{)C9kQX*SyZyo<Lk@&%~P1mdTkfdxv$oLkDG8V*yM=N%|!cAVc~|0~stfc*&&?YDKhQ<z9L(7|P@SztmbAi(954%Yq($c_-xX0+e*g?9{MEJqpm`OwNNcfYqQ+9)6ExJYBfU^u=0$;~nKYj0v$=<Saw!ck^|G=L2-9=uiz>-Mm`Jr3nwFRLTvd+C_;beRO$8hjd@HZ>i3LHN<V^5kR1y@E0;ZuM`DkCBvHXW;Q)w%CnA#7iSJbt02s#3cq<mad~2kWcK%Uk}-wpu$$vXb!$#g-EcPPxPIXsqxs)jQSkKY%+6P#x{Q{5dn-jHB)Jg;KzI1#YwH9r?7z5;6#qj11dF|1hcJclErWhESts*iKo%I<4HVZ(|Plt@-+UghzTU3E(AEY6CQ<}*+=@YHc5Nhf7B-HfSOMH#pA5x{F+Ip`G8lV@Ucc5jW1mflhEC-u_2NPNUx^B#GExdd1!+es+JRb(?}1zc8y{#oi)X_Aw(tS^B}-CQ(j7fO+_9m++S7X@90`U!|GxG`<r~c%|0o+X7Ymof%}ebS)#$mbxQ}$&BI#!KIpi5UHB-(Sj_2uqO-JTaSswfh1!IzzkUCa7YE$~C8x=Fxdj^fogiv9BmB%2R2~;&S}F#ZWeCDXay;)h*Ow5`W=_&JN`VMSWx#;y#hP{wUeYDj(|7%WMsv_&_FV7pXAo<A2>n+ro2XlZ-#<dYlnq0nj*J@+_npMGyP5#}O~b-Vjm?ElD*+mW9Y@S0U!WW|v_~k=WTMyMa70Cy@)Ji@zKpY}mkn-lv3pBU<hsAZ1!A}KUMC;qRogs~WFj>qE|^tJK<U*YEv_%lcEBxOu8z`XI{<wB<F?4qbH!pc1{tcDk~0i-Mqavgl1aTGoYcA!Zy~MHun|3@gm=baFk@}e7toB#(Qac3<C<F|rg0jE>UC<;(M$SUW881#?U@)Lxj$bxoFif~WQ54vGe|ZZZdLzUQY4VQTkjgMN8WNH0Ap^%2egIN{+Dj+O;kL_tNwki>gES^@^#yX*KCJ+GU!!y%iuHWe^Mj~t11`u*DZvm#zaD6sL{<B0UtL9K2facq+|fyKFPP)$iyS?8>O87W$t(V!6O?x?#?%pNCR`w^jH<hQi%Dlqe{qFk2fE(YD9p|;|6fA{f;-yPe`Dr=U_phP<eq+T|*(AD3TvyY-Q1xJIqnDC@RLV)*~9g)oXfgr&M~0JPCGl9BhxL&-F2?K$>`nDRw}25ZLs%>xQns3(>VrAYdi9*xqj>IF9%{C|XMEQ>E)EveTU@oD9&iRy0A{Ekc7P-)V)vu-ys)U9|0s<KkZ0X64DpDQuiqnt2hUNgZd0n_nshr1~(FAu49W8@AJ0_wuc|0;7WpsPul4K^FT(gcQ-=QJ%lS<x`hlr4t}CJ3nvif-M?@RBuU~Q^rZKKGA{ZnPFSl1RpUFi)WBVy_MyJh>(qeR0uLMGDaOXkA~dfw7Q?sjjHKzoJ>Ddo!#XD|B70IF}A^nlMb>D968+Q)4O*YFh=s-uhjtG1f_3D3BqhgfrD=v9V!;_OMB4wSh%xQ<s5D5enkTsrEnhJ2_V9QiN;DB&yC5oJ5Anv+&o=q3NTP!$QeGIcmZ0JeHTL|PMMZh)hlL^jWkR$=`ai<Nt0Oh!@W{6V(jRZKpujyYW!{9o(BDOFT?X=Ht)XEcNfV%2$R}(ZKnC)C^HxCUB3G_4sl?NA5@RXUUR-U;#ottxC-0VyKNH}DjU3*5I-EgscdSya$6ln7}AHbHE~4yZ)36x!>_bNMxO*rBRI%U{YH{g&>Ddd`;nK`c;r@;;ue|Tue~8uvPYXv1$aqZk=fQ?L>BR2oyhAc)g)~)DxD-5?5OQygf~2DPRqru8ixe<IVEC*8q67P3-n-_k1g(~oCpblrv>g~SST}5(UDY~*McvEpNDI`1$BTcn7fxThmv_vZ6?K8qO3{C`u%oXmre<>$!A-AJZsC}eX*ka-J;EbOM|BDyZ&x9-jnT)K(3%LEJbRUxbdAl-((x?!1WNgS38C^U;*BPWord@7ANy3m36ek3i7Ad@0x2l)V^5eFk$o=@&Ae>cWX0P*#;OhPf+2zY!Ji5o%QYzWj!a&)!l}eoX!vrcLHr72YYi!S?V|OVs}eaDNbM2<U{~q?FEM~h2lmh@8`6>vIP>Jq@qyR8TF3&cI>q;%Ytxuh(91u1PT`fW)x~87o0LpA<|#bB=nw9XA&s*4A5Awjcv)q1)Wx#kXKZ_P|H(uLm!~I@g24^*#nKZ+2Y>@)4pvE@h_y^5_<lkzp9Ze1xS=6R!ZJSUJE$i59X%SfN#aab=;cLDnHS4W3tue#6ZKobF7`|FkDK%w~-9*9%x-EQUHc5o5R;|J2%I>?_OisYTAT&Zs{);*Dl<~JcEt~2gpc}3q7cSI6V8P(Mcmr*agCDo=4lYh&J4Ew|!G4QC(&}p4Azp7A*(MvJLRW>Y(=iAEXCq^6VMU(xj`U1HoPG2@Cf-#Y{7d#%_AP>D1y2aR5&mK@>DjlP`*|3WXtK&hrmNvy^AiF<YDm+5o`w?WBgeC~H}@EW<f6Ep72G$YFLB=q%06S#3At%isQ40ylee<WIR$f1{fp8<&^}msT>aaTOcO#pU1QUrAxJ+G9fVcGOu4pyP|WQu=dXl<Jm!W@SN;mP4f(>;?2k9?r|qQ_Z~N!FiH)foqwV{5ABf<acRe5O;H*p09W`7(sWSgQ5hT@j^2lO!UPw=zP#rt#(Zi>AXu&^dgA?GSTANwOBF2WK&18igbLtHHeCqE+dU_f#-Wgf94XC+;`aGsLK72p_ZVcs2%a#t(j%~-;q8{Z>=PkmGl7EngZSWfge0HTN|h%B7$Qf&{_QfTD9q^+sQPX>yfNvg3O?S^oU<)7-;!4n9Q=lnszkC+EUq)WnvBa%(z6V9#7@~DS3qry3W>U!j^1V!oyMxOui)oRF91X9k1dZ*6h_Nw_?+!XX@ThEyIcR)QzIrC<vVJQ|{GLZagzuiU*i`Ry&U%W=Z?~(zEOFG7dkP@CgUHw;Ul?)=d17y6->sh`HfLxc*fg1ye|$>{cpDYx>plR81XTabsd<tOEoC9v@;C+$w&eq1&MNza8C52JuV8;*S0Ha|<k4+0z@rtRdN61CpWO<Qh_p>el$8To)|=^!b1hLyCu($*cTibal2Mx$20#qn?z-{2F(z37a>h0L@9vhGi@qBSMXdf5Ad}Sa3V5h9J`rIjdr0b$F+ZdTDo5e8g&{#7A>}RTQZ13XPkDL`?nX?N!KJg>F`W>pK0MdhMru-wIR`@K~kZOcW<@$xIP}I<wik8CTDKXf3QBFz@{}sJp7jeS8)_XU~(aV=3}08VP|L(lTPl(9f<O{>pGg!uL{3H=-ON6C)E7s7#SijzAXLqfKkU-#2@)-qpDe`qsMuN+?x45JCWqitIDt`OYN6`)Iy75qb+_cP1%6;N$><K@}A$rb#|GQnADwtG7m@s8Pww=5#m!QrPl_^sGvGx0cK%3CGfQzyP!w+tY^3o$drt$YaHrofsmJS~H)X&$tVNuN^o}XMg>mOIDJ(P)8Y!p@9O4`9ZeFx+B+iyzT1Bkue%|0rvqL!m#o-Bk+RNvg(I`fTb`&Lks+DTx(Ac-0b8_v0z^$NzG&8PK{D(R7eYVc^}@;#HR4{nO5$0*o38a0-+)!PP+vTMBMPTaP&sDsz*(4z4+8@{FA;PSLl|?w0^>ND%x}BEP;4X%(VWLolDnV<J~)46al(!GDU!1%X}O>Xf3kwj_a<L`I)4BK)KuOoBi1vwc_U38&Z>PndyD+Kb@+odqqb(#z=T$5giXWekvFvNq?u(n_ZWRjOR(}LGya06Y}lRtH?J4=`=JxukqBZj!rqb=&2i~5A2ZoYx&1PYmHo(THNMw!tVnZgAohVCQYm*S&Au^Euu*`Tn~8rNpD`2Z^M1-02(_7sE1CRZ{G4inAjl3{RI@zE8I^*!X$1D*aa~416oh65>hjOesfI0YzEN!Lt4!i^1sdfa9?hp^PVhU<(D6^OjsY;jDTH?Lx@d^Sb}MUgXcNTx3k2j&qUKNL29@`lnh&|45)h=zWk+R46JBjhkZ=vf2ep8KZ;-pCr)zdv7RfX=)sCv?c1SLw@jZ?zR-OA1H4**vgp+5g`(EtwzLq$Bv1(5zOMH$TPygLv_Hioq$5R?F@fi31!7vzmLvI;TK*5v#{i6tt>XHLO<3(yb<{W81QUuxI07?H-U2d4vVADVoMN&Y#(Ty|IGty8c(q~}cOE4Pn|0AWlsLY~Lyd7RSt)^R!?X_J=xbG|Y6YVf$#V|&Wh>I+9|HYH4q_&82?T1C%)1^jFiKXDJ@B^j2>ggaT^<K3Nuw}7+ZuE*byia6$^{^HZ+y^qnrvcbvgW_?lNu=ATI82_2R7J;urVcbkK&MC*AKH#zPAE;h>m4zGrY&EPQt!fq<5@z^(vJq9(R$Oi1U-LVCfhWgMa)1rx(=8w<~7PVHB7^^vmI)N{72{+nB%niSnML8CFrpmP{N<?a>SF;V97ZyRMBJ`+gKSyUStt7pccMmqqSkD9oT%;wEEU?8PH0M6>HlvqU~NN)Smva_P11s9??h_&*hP(dDq(C7mtipu$#XWR^zry+UeT*J{`RF?S6?-#kNbcQ#>5j$CFJBA=mlF9Y|oVo&I=p*s<av&i0TMIm^FegkZ-RKM>qQz^%hTylKtSEH%$s>dY#($ABhlsQADWYxNa_d9L97IPO;4%kroaqJQR$<=YZHJ0ZqnWtn8#J*kLOLx}rA(y-_^cVu-r|(7o3k^qm#=dAA2mw>c_Y^SgJF&GtR%(%Z_*qH=Q)z1IjalbPFI->7<foFG4)i}~;ZjffVz|9rNF)@!I+r1NwCv{CjSm>iJ9=GYGprIr{k1!?N4$*b$rXOC3BapcL~Y#hw4wy;W57tX!QS<bAmTHgd54IOb9YDwQ9&{Vu`p-yvds2Uo#G<0!htaVAHFYdtI?U+DB?@9<>eU6Omim#|G5ril-(hS%?_$Frk-!?M}fp%tW)xCrC4F7Q`%cngb2Gwrj22=`p=4Fb$1zqv(i?BUuNLtMh`3S)A*4wF4u%EOzM!p2b*I{pKrsVJev?(9Y~6>a^VMCkfl!!pL0iRa04HWbE<2;%fLQ`Qqn#cVOkwz6ptc`qe-zp9J?BpjVaZAePRZi<I6x`#4d2a`via!hxo{g@g3zs9+ai)8Y*5iP#_R-*AuwYoEw;u`#~!i8UrQR&;U|aQcSjG3PjL`kdG8UVNwa+6I|BI=9S&Q;^(wzW3JOl&=xwBv?OildoHSg;Q`}em(%RAMg9cy$x}ZoHE7GzAFA!A;@66L{s+H}Z}NyL#UQSIc|Hqr9kv0nD33ULW$ZVQVM6sSDETb;gR~+w>t4=?$($Me<VW&d{R^^b;l1_B$8e#J_H-s0bGM|>d{<FMglaVkvIPbF6EwCt2CsE*fwOQCE<9m<99dX7`5xIiPV#hFmx&a9ck*b+uB|Wykk|||q^ceEOqJ6zvXQxtvq+6s7{3bn3$v_Hdcqr0Sp-|QZxapD{KWR;Ylhf&W}wFq8yyC~#gz$XA!)(HKoHLmZHl7zgXxyR=-MXFG<M|pI>j=(42%Fsi~n?r*#0bPJ}tb}8)t>ht8|-Wc{7YfQ#AYn@S;iSyi31HBhIqpUHE$&cjQ;u5;Z{N6ixCJS7BNB?2a_avYXNQ*7vPG^l>JJuzZ&*!MgeU`gFSr$1__~nHmqsv(cHw0cgr4nCE$UXi)Q)0~`^^haSL#VHWg!4X}Q!o&TKpT6IfvN^LBhZ$5fI*fS~fT~Y<p{5!25GNgVaHAAtMG0TQ&O}|pn_5*O!Ss_I<sRh`^JUA)ocwHcTtJ?MRq4VD|vdv6}yx{U)AAV-a_NI_qHg3$bTe~lk+$CvQau%!IUW)g~7ik^?%(}*up4mjiCm3l50>QoLrJGu!*?r22=S~R%>~_et;a}lYsHj_ea%SDRDH1X;?>n79sGA3?oH;Oy<ai4E0O{07$q_j%&Y2%20fVmKFc&BFuGG)9-nF8oN8rq;F8O%}rG{W*gCoAEe1NJ?r#8e<HImNHZnhd1W)@`shhX$AA|U4h6;5|;k3<y<)L%1*MkNLQueQV7#hxQ2<vLSb%;??gLfm%Ei8vFvRPpR<O71B3f*N4CcqJ5}9-gi9d01Sn+OzQb0(1a-q0tR1?-Aj?RrjODe&Cq5l-zCTx6243{O+e=H#orS>3%`;_WPYCf<c$AZ1F)|`~<%5gJtrQB}4dEVE%3kc^}9#{ebq7Dd}~(8r3w=yOVF$EG^GmBHQtE<Aek_Nf=x-HKebrwF&xK&R;7CQ|nYAxDZ(Mus0hM4!hO_lmi*5I6&)l0(K!KRv_il-&aBU6Y@Zh3G7x8FVc-W_MEt|gD{X`pFL?<3T#mI--T__3zx(&25#*sMZ847^@LT2J@wiqweml!3&6S_UzB(D{FK{`foHKzJOu<$s+uy=Q5T{L4r=*Bg9ISUGhD*A#A+@v_!e}Hh11{21#xeWJp=Q5t?`dPKIF}Unw5eriCK9AbBzIB%J-iDuiILn4bK28#U}Jc)N+M;F=t7$%3bGgN_nK>&*VCoBT<vkLc0Z8${#FHM;}gs+1@ahjHU0{19z}?4|>!e-y%&k!^Xhv&%V&lioF_@oi6tG{q!B0;b?<PXAM{m?j&394_z^;)P>aPf!$(dY!U)ij?HCG!Hg5ckqXuW_X6^L9CW+`&Wkr1j~9pVMQ>6{QFmZ^ia+S1ev(~Q?1^MN^z{a!pW_VgG&vXHXRQ42ZL&($=D+r|BLj20)L{@Z+NyDau2~(hGtN9hzlDp4F>L}+9Z}r+u@p?`8YJ5Jwh^42D4p~PzF3d-CSim{XT2t_uk`di^Rc2uQQFyPY1M3>_2+SoQBd0i_^$gLJwQ!>y^4YM$3^~FBv+<Hk<KF;jyF%5HjmvtnPRP#KAJ2PE1PQ}TTAkl&1n(l3C2Z7X&d5TPs7O$YCY9VX_Gk36hxoz;W<B`Y7SuNhJXN37`gEyq!csQoPPWjVGEnLjX$%%T2~LZy#fwNFt~ug^R~~x0d1n3gLwin3Tbgn|6kQs2Mk-95NoUB(jTe2c~!j)W*D|#{l$E+e|@3&geirPLgqbYQDTtR0l;Avc?o$EDFrDyH}`Rn0qjC9kK8xVWQJ@HWyQZBuLY0)m7v>`mv=Oh$nz*g@<ti%WYRq4xDm}OM!y(tQDwWZ3{HV^O9=gdDKCvt;N7r?#^L%UuNauIszg+dc{;cX+u1q`hQm5oWxvV63#OQDO7o{M1tm;rjKoZG$7C23nf2qn`8}h7`n=V~PeBr~3NPgTAFOH_c`9loBbISCfJP8W!sTcn2IirwTkA_D&8`8t5w?gKp|W#^5AJ$hNeMIjWihSZiv<(#=YqN8EDeX+e;n6MG)HGcIrlAC*5WtA9>OWNlzohz&9+hnO(%W$CH@_&esEm!S&K=o@$b=^-BIAX>1)5il%kkgP!>2H!tm{R+Hq=7W$}e}-^1GyasQjO4HxTkQNfnPiP>_F;-^l2<U6}5FHBF0Dc>1aN+15!l>g(yKbIpmYOOWgNfCqibwFJ6nB<hUbRPsmq{@EVy{qhCORn@JCPCb;TE?n^ML{5A-TkSTdXkVoZMNvoEcpr9JhqM1cy1TV60#S+?n{_1;Aa{@Q{nV?4?vpN;5v2%klg}2k)g8na{vUk8t`}M1_W9zZy{&$urqjyQZq6~%2)iNNNv8o(@W0|L6!u#o$c=-Q}8=VEEXJO&M=kdGyhNE(d*eeFkR{{{(^xFcIsIpx!Rl7O}f5doS-m>qtnP;UG0s_Fw|0+tycUaWte)rT!WFxDd;Y({lmQIhA{?L2gmHtwZB(JyDXnlu@g2SFEd8PqsA->!IU`DVrdS(s7xark{~t0@k~()q0saVV<{mkVE~a$@l$-zpo@(3EZD=EXfzbP>!42eo~VK-gWp6NRfUo*hOoCoG_8JSwjRhv5d-q>5|gE~zc5zkCSRC%N2*>bVMQ#sK%RlV5K{7L_`~HW_~-$%%+11P+-HRoke$3H!UbggnI8%*fuSJF+I7IIIyIp7t(8{G<?vv224%V(t*$bq^j}-b$hJwp-_yP11!os*R!Ko`hK<xtGH@39Y(jW`FMF0bYM530`Olb3ED#73=IKH1Q3Ao!8dVePx?>x$ozBDhv>Etj=in_Fqv;^5JZ$sE1o5BfMxn8X{-ooOTCA075#m5G7XnW=7IKgr;Iaz}l$Lwxb5+axbDoph=V8;whYp?Uvy(YKrH%@oX?6}h4gi$v8*CNk+}n*e&43m8UP=-xMrQ(jSRRAv#A|YEBh|g-fF%Yif+Y2*N|dmva8U6%a=PVY|BV9S1b%?-8w=eP*lU8pd7dhky8%5%F3xxd(av_{5MZH-d?$=gdn&72%S%h!)_BHfWzWD6;Acxwpnvm@+QE19YfHopr16I-hn1bm5B%n}&|Y=+`N6(7<|lX#=GwY{Wu`<BZ7eIF_fmfh(6$FcAG<%ai~h9tyV*AvZL^pVxZ^T%F%a8cB5hYCt=?LMUhDk~Wn1w352l}sZf&}}>_II(BKsw(Wf%1EMCF@lm9rVDz*mi1RFFioJd8lXrju;nugpsylet!6q3j2uwj3R2GnDdgV`Mom@YgY=S+fLS1q-uy9t0c4d&h@-RuA94Apd{F)$~E>(@#eQyFbf}-VuPUU?4~RDmS2+Jo<QA>Q<6yK!kd((u1Pzi?4|-yL`V$^Yd3>J|{=(J$*A^)z+wpGd&W!aaw=@R=c*91w)B}JQdhcfV}&0L${`rUQK)?=}~r1kDgBU7$1?Ce(wg+P{rf@2%%F7@u7IAVjI9W+tMfUFwnW~fdtn6J4@1!fB%H58yfdJq^i(9aBC^w4Mr6E*lLc29(W<00CrUHA-*&qU2Lfn+3-1xW!@|jIUO%lvg8mNck+jCbxV8^X4iskVJwtXTCu){(Q6;d&S}#8Mq6)4S2Tzxly9gZy4qs*RBeSO^%con+Am_V12te26Tn2r^&Y}52pAdy$bTbI#JoiSg@DwTb3hrbSECh{nts#ep=HkWDjQDB1RVpQ{K;dBKYnCrHPsU2bkN&@SV7{CRRO<3bOBasyF$d#sB-XI>pz1YFNhp*6<%=Q5?H?+CUc3CdIfvi$#zq~x2^-`Fyrm#HI?s2Js%yNSgq>*=etqp3b0DYs$(_TA92K3_-_9a=f*J@b=_!#rp@_S@{Jdk@)c)wW7qj@rf*aqG`Cshmhp>($}Av9YVQijrU_6sw}a2FBxLpkNsT&Uw5$go%svHTsCuQ8S&o(k0<8#YJ<?q((@PnyQ!uK*E%>q48fjW-IeF58D(vP8-rj0ME0~rwVk{IY>qw(-mXQ#C{5yiB*b4Bs%dr4RoywIr31!*wz^jyQ^y|P4f?p+~#ZuI`I=T;T1o!O`gtR|u9c4e@Gf6LT6-=-q$FZq7a~_^o9ecruP)0#M>89cU=%2lx!Y+_q<49NQ7327}pjOp`Nuwz<MFl*jVC&2>i7q9;vYxB|o??`Ec##?Z(7>RI$pkede-KKKW&fz`jB2aGm;9ZAO1dc6SgDDkw2Zt2nEiWluVN;;1#p%fp~Ans7z4=Kf&G$|2(#k!K5^D7qYE_|hu?R6a5?6wfcYB*jHsXesB{s1#sm_bvI_f^gI{C(ZH}kwFQ4Ru<pF6dL<cT7@!FwlnC6bi&znIhwEOvyI5@LlnmO_=_JIu^2O?(FD(8bEEmQaa4ud(*A+Rn8RVXQ^p!}?PA^v5^K@`1U;J3ED!L6pC`tV3;A0IWoA*M-Oy~I2-pq#l#qx_6{Zz?$AdwrsqG^BJ^l%rH1dq5tf47>xnE5&}DJK}w7+SK8AUoHbf3@Y8jd&HS}iWI|J#ozSSU?VqROTCfLkx3Cpy&McpcDmQ-mWw#%;K@01^2A$9xz~{^OXh5rU=yeqAVL^xGvi1Z+SwOYKvvS{_zK#w6+HY8wc+c7ugVf?EB%7#_sh{~PFOmDY%Dr94S|_g{>~17e2FYI$<al#Nr`htgYz9-N@qLgE=*%-JNe_1u6!wrd7$AC2k4^*6g+8%jm#ldW8gD|#Ck0xr30fA@(uKd`A5hibW>8^@P>^evtyTN^ZUsL{w-O<Z8F_RQBIypfMfZ@juq6nAvCYi4#*3<eieodb3todHiJ73)qz{1_OQWyiidcrLWSy_E?KNgIPYy7A?iavQ3jNKLeoCCC0?d1*;nUp{27O$Jwy!FS5xL_(7Y;)s85g)@yLHmeg5AXKpBA*ooF33a#%X=<^pEfTw@O#lk_B}b^&|WT`x)aOeCwXXcv3*kz(Ma=Y|RQJj}aGZcWRXHt%k|y;~=3tQGUh8^cpyQ;Ki#3U2l&o3h5G@>OG-kZLW=#V$vii=5I&D(U{G{A9h}p-Dt$9$F7+L7B$K_I1P$0r<6IE^=Zy3JJE*LSvGMq1=!9bS9It{zcY;^aR((dC+swdAfa8eNY7hQr5P+I(**3(lPD*Smwql0Y|fKM*6DtqOUuR$@FW8&Af@&U60b%t+=)kwyf~%=_11MQBusnZ;&P*-<Qx!si$r(>XB_nF-Z&-cq0p41VQsEpRt8gJIFnM6u@28tN%eV6_T+RB3??Nutje%*&-55;(!vUzfBRJ&!?$>Jcx*;HqfU0jTAa?#>n>_7^6Q5A}{I0t-|W#&i>ww1F1X=Pj^ga4~1wWi!efV_@3@F)N0v$o>C__wWa9i5WsKifUz?nXH!e&^B-Z$jl;9KF5o)ZUTx;j8dKST><%Y4?j40Hk%6z=#VSFGb)v<xXQ#?1{Gm5`PnZ_t9cRmJrJtBPCSlWkb%oV^0C!tC1|C7g;andMoa0^>GmF%8o2H6SsR+eS4AVEBenPF~*fg0qqew#0lc~_0gug*DH!)yw-w;FmpSHytMLuNOeHcX=#h*+o)<sOu9tINvx)}D1o_S44H)8VEnW<!AvgX!m_JM{sIb^$>8&i4O`KAo6nwB2@ZD0OUC<3?zQXW6Q_;#2US9ZSJZ`f4K9X-Drie^4D`devPiZQYE-0DylGr5Zav6foMzR2!EZSS^Xk*xR;0NMdi%ajm~K18J9XQVhdm_@p@8fTn3e%Y$O6qV_!*J?p~QQ+|c4IB*`$kNOS(PJ#9yVKMvb#<x8;&0mopu#GR>(-YJPuisypk)n{0$X_BlX;$yvrm5FyJLPYb(ZHJq5jXMkoZ46UsgUt%*wUV435#Vyqpy~6>P<6G!<lLGHct{f{9kI85{;ZiB{!#B@T|PhxRPUW20|HtNhLPaS_>MEd|7Qb5iuagpeTO(pa2b3iaPr1z_xQ_at`28^k6Cp#8yJ2&|?yaftLv%VxIXT(y);_0wbcTjL<Yn&y(i{F^rJ@4b=<B6cFN)rl_FWxPP<KyT#gJ-UQ-)0izQGw3tmnm>gQsCDQhHQJwXo@}-DKAGH+uR0DyJ}Eqxxdj*Jn|v3^SplkW8gY)+_|*4NINvBKK1+Z{708Gi|2+NyE3_j8RuSM7m^HQKGo6mL9LA(=7p4A$RkfJ;+Ddo7Uw`yAYAO84EelQ{=9O7-@<GVMNkZ%>P>n+#!J!<ey-h6vALsh9Bl8K}T{g@$YmzD4E_E7__UTC*BKL#Lr~!K=I2k>kV!U5d_s#c=F5!m*pmZ86srK1WRao{R{lfOlv!gIe{Vw4JcRiSX((6?v5;7Tmx!2)k^&*d6JS=U^RLpS^PxKjivK3KPtd5-PB}+RDNS}jw`~9S1N%F~##JS;uFvs9xH$I;n<MovTh~3xASz44R)(&l$8%g8j2@?yEzgM<`zc4NSlpP{PquN#BQ07?VF~cCEnwUb~%zH#2LTg&(pv~e^+sw_evNP3kd)$-dM>DsSb^_Y+fG9X1iMTmH5da4O0|3wGEX+Q}!+v8p@IO``byr^N=)Tqm#4Rl`F@lmwrj$~Oe7U*nqt*)mSc^@C0(Am+0*>OQkbsbefk03~c>y6T3{ZyR*x?6#y@C?kgGaWANdzkcg|>4Zr(%DW6mTet1@dR=V{LVfRGTC{-%hWuT2e>7I|_r-GLeb`2!pqIGfKgvU_?ZPRf2?->mkInOM>6?J$~)QYWzw)XIA0A71}o9mo&!I)?V>guDn=2ZX=KP|A-qiwXy5Qm{a6b#<x#PPtuZgm20EB3X6hZpun!_+mD+m1SP^$Nu1uMY2sWDW5PjxG%R3P+IMCqFfkT<2sUzIahf_!U$e``j(xwW_V=^n9I0x56uCx28qtgTS*tsg;Y)4w5_`mAbttgt>0S0l#3JGvBe-C2CP>I&qkNN?mK(|So`(XA>jQycd*tMC1prmheykzy)6>0*BpoUM4C$ah0KA;l<#Ojjp_A3D$>o9*iX}mj;U{x}CKuF(3&oS6KnaR`GB6!WgK9&ydwFf;bJ6^b__Dmro67`=hoeOkiYB?UR%Yr31~U+pacz3>R{FjIqDjPW$s9xgwto+Q^e5hV9)s@tb)Ls@ZI=IIj*&RY2{SaI-2e2=o=5C(WhjuMLEw?y*;qDn7NTcRL!x>2%v+#bi!Bxy)G(Iz^Z{KmNXe`wumGBP&>mnzpg}+oP=i?hZG9h)sYlX_SaFw0P%H$Xum-?o)~?LK{erz$Enc?nP}IiOE~SyaccbWd2tmkt)>DnD*dd?V)D$+(J-Jhz9k#hn5RZ$aSu#`K^>5iO3kH0W_rWmdA)-&jqRDJnZD^(qyt$tJ+0!sf9wP6tNB_O!;8=JIxy+WAWv^wHo~}KAFWJ5AwpN$#=_XSPoa=D1lgu6KkCe6BrE{jz9Rm|S8gw{x2pf4-0_FvXQ5~5}I?OTQZ4g3)E=^+Zy0yKl&8e5#%-ovv?Ct#KO6SbwcBhQXy86%7;Q)-YL6`off9G+>uM85TyKdmPGG^U0%S5N1VJ8pJ?fNTNBv_y%Hs>rJCf~8ig0efU;ZnZKS;LIl4gWTl&2s%OnYdXjoyYu1>dTwXv`H#&P0N$O?4@+fuS&Vrq^g}6y0eQFqr9G-P4c2Bm(}>1)z~v{Xm9Ky1cLW+UhHZR3#s>P<C~@1SDZavnGcPOjMW+wPGcgoYE=8wY>g#XCTkAX)O-uJ(=Xs^&=#oB@U&AWd(Ku%@XbB;_8ZsqmannZ0Jj1Fz0uBgbgcPJ*VwXmy&A7EYiM{ThPrl3RH(phX3QEYINilPL^vGJ!{I=QsQ~y_Nxu|?pm&3`(-HSr=Q3TrF!ole?~RpB+OzVHEgBJACq>Fdr>IYdCa^L`dtEMcN+3inSk?trh+xr>a4Mj;+2}N8&5t9QJM8>3d+E;nFoQ#FmipN8FGI!*yL<=34iw?w0rJx*nWdCxy1F$<xxBR|91@skvM>@H4qCuC6AZ+F1O}RL-~@vbl4q~SbTo>m^j*n5>ge91mFK2gXj>|v`Pj)QfR6$?Y1|sp41RN(`CO8`sM^PE?D2=(Zh^J{^H)hX_x$iKM>f*}moEc?wci|q<@Q@Tst+XtWt_-b&(dC$j6VJ}xU<${#!ql!!gXSTU)xIVChHrTY*@67?p?;p%Z|ZAw}y|MPX5emZdV2m?&Zqmbe5y!+1^quaZ$Bep9%wo1*<k_To}46lhD9!l-<2$i_HNNXRr0aSwm3Am_h~gpn=ihc*<;4TcxB_r`SE8U40|QZ%X2kORl=rPm))X^!>`pAN5A9Qn!sARKy*RQC}8Bh=`ExwYZ&b(oNzLBPLcqy8dxsSX4y-MNCxHOSTd4OV|6|Es>P5*8Iw;mTcE5t5Paz0~5K%Y__(^NhF#{O;39H&B*H;bru*^bJ*+*?{mkv<u-n}{2LlkN7Ka5a+^0%!^w!!r>>pJSn7s%mv7VGm)!H}@aNi6E<sH-Bc5pH)TDR{IL>kO?(CKPqmMC1>&;Rwzh!TmF2CkzAL!i6+T3fTOi8NG`aZ~%!+Fd*q8vYZ_m2PCYyMXD<d*9)ieAR!z#wJ1WL+aou+5(Z4aHIR{FJsWl99}~_4C<$Rvoj4A}9w_Xx{7XZay_^+Fdz*otm<4wo}KpVJZZo;EBqM$(}7>xx>H;k{vA{Z~!s9apN|jN_x_Eb3>6^NBKtW`KV*544wbnQq$EX-I(3<t?70*r)2Dx3lvNX5*^f0$8lI45Eg<yU;}Mv04-PtIj{!^2|P?xJ3vH93|v%cQ?1hVbFNHf^-f8gir90L8<ieO)B>OODJoer(~3J%S9j8%B;CmAQYtC0bM%ZI+^AQUC^tFDS-khyn_qySjPk)S%}cU6vvf=)Wx5f`$Ewh+%Fin8coZ!%d)Bo^hQw#HCs}Gd=Gs8ew17dwz!^X=SPoq)h6QT8acEf$SHqZqKr9v_6BIBI!;*m@pav!hAZSB+tWVFTDdd3ql+z(2PV&=eNFYW-3<yI3<$2&xo(3b1<;ghf!B9}Fr3?iyM4lg~6V%|s!=bpeVMSzSSv<`^VaCDjaH>I%@dh?yb)bmMjDwj(v<ycyNz<~oB85_{%sFrB45*s_>^bLJ)1|w&Q>Kld=bX9jUVgusb4&I1_2{Hf$KIVadynO6CZNc0OdBV)wPxjmndnPgQoYNjoXn3au0GD3+Rh!@2h|dtTiV=9uZoMRkG-!>UB9c|>|a7iARontP0|>5AI|J^8_RCCuKHz8W;$H0zo^ciP3vBlJ%)?dW47P<*lprIpa};+<Wsq{)sERiMsZ&sR<1-#L8o*)ba~-DEZ?v4>XKt-3C<XD-Tds&)-H3vuzSxySLO=VqcUe5jwY8o%b)j&lBj}x7=rGyrA^XTck0$vwViS1o9W}j%||-+SSG{v%`<VI?pf^#%hF669Ea7BxK3g;F`d{L*&zqCOxV~&TPRhR{h7UQmr$i$cQ|Je1w<}MKDqW))jHkl-K|zro143%l$bgBS2dDIB$s}xZ@o^Ul{7UKQSPehRr|{;xyaSMtz;?g){Xv2&82_IOTX?esaD+g&;?22q_?rS&T1eR7Z(@H0)|wfNFF$F@W8>73A(EX{4me~#KUo%isylY1|K-E7!UzHLPn@aPo)B_N(56`&IJKOL{*8fh%~N1mCAxtEGp32hyW>If&^(GeYR_LmrdC>AqeW>A&O`lxu_nG2LYd)RdeL&&r=ykzMc>TL#k&!eC|%glTO3qoC=8J0ht~SS|64BT=db(yS4MzEp8b@7FD*J969}sbjqb3TmH*_t+I!H%z>cVs?4EeJfl#a<@(yh3%4@|K8&O2)T^dGmekCgB^{e>tb`TKd^SRnBm+?Z6b_J%1oDVPA}MN+aehu|01iG<;y)}e-(kAiQd?I8D>s)v#g4soFgYy7PO*P*!cgfrVw!F7o95c=1L5Jwf>Q08uQm`JAh8M2&81xO$UKGp=}e|I;n|bt1<W!Oe46gvS1|BP34;MZdfRyO1kP5X4}~U$b%=yX)ViLN$W(jGmpeT;(FZfiw;gSB$eRURGzVl(TK<km6hg6Xj?Tak0#i3K(Z~#WZiPc|B>X3+_-T$PR~jQ2+yDUGT;EYkaHOsC(-#(*PALX)Ctg-gg`%D$q;N&Ubq@Foy3c>Bz_ZZ%fyWHNU#QZrDm<`J&o%Y2Na1Dg+Gz`f3#$!Xk8<U{w*eq|vDiNPj@^jr`46+|QS!%JIe>5D+UFofWGampifS_@Z3GBg6|RUDQ-_<n#9?aDUbg(%IdC%jysiFCn&&u^)wo~9`Ib0ynnkWe5;_!wYftmc`M(U0Y*oVh$o{*wR0GJb^!-s$H%bl~wql?8g_L8d?fY6h5A<!LlkFd%z5B?$>(J=!L24(L>Z|W}*p1?n-5^%PMTE;YXVje~rMk~>mI+CUI|IBp;%!0BwH!zBLE8u-b53LPJPi4i#AKDrW2hW-0$DKU%jG5pcSJVJHUxJz#SJFcimREST(-CT{RA&H^+I;AZ9gZl8Dpdqq`bT#R57Zjnn!PuKs`s1C4|iIA<vv`rrxb~zJRbU)ev5R=hS((P;9>fk-k+l5LbvR%ynfxKY^UCqK<{!=ap1@;nku}<Kwzf5S-wfu!&B&<q8LdZ-<PPF`)k0SjNd&|FP|SmEEMLB6?>D@+eIongi(o6J{7N2PPvRdl6@*g3M&)o9uS->v@r1%gVfxFc#5G-@)n+iO0+7U((jsVj3`eUjj@HVwJ_VTnnP`g?FFTcAA^&emYGKB8Pgip8N|A)?<yO<t5AH<<xgO!9P)|(1Z?XHQF~d2*h3S{Z5Jz+Gl-4V?Ds0xgZwqMGL}aia2M`gk}Xv0B`L$<%&vN=X?+xk-l$@Pd4MzRITI&=I+k@Q0d%`Tw}gX)V|e4X4{paIxX$@niT(V`Mg~TBZ^B)*woWZp&%X*_@<ye3&Qdo{^|}4vaH@6Q}0OR4@37eNih#e{)%_olvoq84)gs2Z{{=x)+HLlGI|qqLtL1X(UP!rNuXQ&{<BoBMsyXc9dnniA_!hu!ahR}>CSyr9Zcwu)VOU(-g8KU95HlA<wm%o8VREww9|0)K}KA(AZUJ|3ZR7BX){QA^;YDBieiM?VpdDu*vh{!{6N}!OC=|l%t8i|ScS|lZBbw-B*zY^I#_}Tk56G_j)iltgZ+5y)=-7k|I0(8NN5)jgc3ruo(lQB*c&r0x**ZWwWu3n8K|zA9>wQAPhIEmgyvR&re<D6MkF>@gNz#L>m41tHzRKjk6Mb$D9td9HeTKs2cl@FjH&}{iN7)a#uw3$J5a5myJ-H@lMkr1EdWm7g}TtC)QE{gY+ed3Eyy@@HwYRV(wtOAxHuk1Tua)fCqHs^zjNF4l9IvwoB?7Q1o|$JKnk5o4=7>?0i@6ep@|2QotEGvHlAY6rzhtb1p%Nyh0{X!+WLRf0d0Pp*Nq}ioh;O(h*T=VF=bCmlYt=8K#T|($^@V$vX*X2@mYz+ZzjONW7~j=!P@Wc=Uo<W#9mH)k44h9+bZhXYk7>1hGs%^6d|W9?=2o4S`Ht?xFbAdY26@(P0?NB4GpNO?7Yhf{)PRehmY~o+QJDg>Y+iiifbTF+Qv%TwWVhE8#Dz#t4UDggIv6Pj$J!<Ocf?Rpwr7cV^};tB*=?6XJh@bMJp}`4X#ZKf8nl@?Uz6{>Ct!YgmtMV|G|HS-GHQl4W6L^I}JtuIiRJjDq58QG0J_snCjofjty=Gsor>UpQ5KTM}<@_PQ{XFhODEzp~MJ$?bR~cB?2GQ;2tne31H|&euGI)qL&_@WqNsXvDa{y*g<Qt{{k_MpV&ZDB2d7Y^H3$GUi^WGqruZ6E2fRQ`}c@-gL%dpM$PIZy=KdyrY1KZJQXE@4<9np6ft_CVtbdIvu)3LW1S%+?Ga0myy-4%1N00@z*S6``sG0xd!>U94I_t24HRkuP<||NOHr$yoQH2O&;@`Xt+6HUiOe}i<#E0ka;~j*UeFyA#GfC$-g{ZofQ}DP%6}*YZZPQ07g41I3i^WP8qontFE6ZL&eR*h#8bDRqv9o0vFNI+?)F}(eSC!uLvNG{c0ZG4EP`Bs4BMcz+jmo}>KYKwo`Mx*D~%cRCm(*iNgF(sMgw|8%qj@h2e6{!*j;8OC|FfK&Uz?eIRCkJ-09S+subSlHc@FTt`LIK&mKCe-)O!MCoY$*zuj}`s$wq2PUYaSzjT4|eUWm>(FskPS#{`Q-IS+Dz-*bE6MRAIfD^ck8!`?U-SF5&I3_;WfLBeW&!rTY?L|rtd|+i9k}L_BsLq2mb0`|_*o04=g*yYb8y*}OB5x=`;{>U3S$40W1vc*i=tvQ~Ml0F?$_s%N26NN2fl`H(NRX)7!YS^&A4sk$*A}yIiH7%Q8aABnXM%-hvJ6DhbFF@c|ApY8EhZaNUrePWbrQ)Vfq9pK8ga|K=tSr-+gT35Mx#>E53b{P--T}+S+F!S1XOLdSN5jbwv(w&Q$-lGrg<!gnr8fp^mG%@)CDtWnwP$&hIcgD48~5eX6IH5U`PAE!_%!WS+Xn~ye}Okf63eOo7-!m%<Ac<fNv7lf3UMvLtFvebQ(!BeE9ybdGh_#;j))7469aQx!&0Upv735o(l?XbeOwSGA)r9t|l>@+wnP2r{A0MMZ`4JJ>)$&--ROX$`2C-K{^}j*}d`z!42a&NAGgF7O!6MxH5Hs(@b-LQBo0EsS^PKx66E<rLaN#SJ9oOh~&VC-hrleq(lav1s-x$;GM!a_`>sU|0xt;+~$|<62m<X%h%vr`a2q-(puU~kq^B#(_J!8G&yczh4fs?M7+Df!;A<W6lQB{1XO!OxuqH5I&0dtf;_7e*hJ6HrEayi(c*~%m#}r6uO^7BPg_pHg^tt{(c0j{_;8BX0s#Xy$o%6TdU0x;Y)qCobCYmHKf1^JOISp=%*MTLk4^#V^ieL=7{H{56V`XaG>F5?wKN4Q{<E?9f7_^cTI-^!PDahpO^jYuE~GdANJp}7uMEW$5l&J_UG=1wrUi|w9Lc%oTlGitSkZ}uxdIb&vZvFEVE@Jf)zTh`cm7l(&c+I2euAmq{lgqQ+WX-vo_pcz+Gtf3)sSFtECx(eUy-n4Brnx+*$Gt=lBWW!VS8Z>|2<Qx5HDIX87S~*kf04?z-{<=E0N)F0IkO-3=c93g2-yH4u*_8Y8W1h0+8^E%ff)nUe1C6St$Mm>Y>wC%n)(b64WUdCFE*pWy8xJ0973@r?g<hMWBTB+9k;zLmtF{8BW=Lskxt4%2E|yMZJmlC7kHWfl*Z{1-|p*Hx}I?vIU9%21H1&e(`J)h}aKDD)TiswJCkD##N(u(`?T*MO?$FP!?BWy6k{RU8q~m9>D2oHzWnQp-DLuV1Y@s6-fo{F1rKQ1`N!xx`^|k!**&gnyP}{8r{ViDju&WRf5<;G`1|L&@a$35_u-cwpml2kMvWunbJ5Pe4PVja6E6VlobBovC*1pq>%xfwE%YrN{W!_p?BGZXa~GQWxB+?Nvfu4CGVJAMkH15#5kY%eh{=S5Gl2kX+5ss`22IbI}Bi_C0q~45q`WMt=cFtY`A}kHOzNi!n&<NhD*)hmPtz>0GRA@`YRekda_XTY}Jt1z|0u*H7HAKO8by!W1&)tl6DBo=za*mRsiiv<7Fy0QcpLs@C8KK+Celk*#jP(P2D}Dc3hbxMph7#O{r|IGPj3>w6K@M*0ZCy9eUJ#F_wgAdxw?0DL)v1j_h)i8~)48Q1Yed*p<ORn{?`X7u<g2ycqM=V_qAvu~^z4%veG>4{U_q*dvk*M)HXuZ!dZJ2%1roK5KAxGlt+o9ycjpnJB(q;UUt89#*EaJ4-j!k_wzjh#yJm`IwMZWHEM+l#8#Gf~-gr@s8<&-VLPlIgJ<dI=xxA8A!GJDAXHZ)C@YPPDV{fq&`@Qti=IZmsX5I!7;AQTjU6#h$tbSLMLCZSh@^lh5Sed9qpdZr6F~Op0^X*mlrgdrXI>9hwS|9;7MD>8q%F!-;EHNqJ@eRYKRwZ6LWK#Q^+2(lQh+wGSyRd6?uo0yX>2#o93S(a!g)31>PDaM5v#qCn9GW_slBT6+Td#2v_H%?&^0^Gw!SPcb;LG!=h4B6@-N&I<|<HB@_T2hQs2<0@3PKe+9z2I#OGK;O<o*yf2%^BK;%NvM${nL#LTc`}NB3=r@v?()va1A<7nS8(U@$%SfTrK`o||;nQQn`lI>gi79Z3#y7J>6$9>LHU0)qe{qzB>%xCg-3^V_2eJ}5wQt?Dm0~<=1QdhS^W*nCrc51ao&|hbGzYuRdWZ_;?t|m#q^3>0MTGW8q6=whcv&qCizT9{kgv`8vZx5O+lm?ZIN3*vI$E1nxEn|f)M)%`RD*SM{#AjdL@K~+Q~S=lw~*}wB^qu&8OjAYk-K1PAbY`<#cl-W=~x(37AMIVaJ9D$`FXiP1!CU|B|<^WkmKO1(OIrwZj)5U^6)ny^7{B4A89ct3*Xclt-kl`9nj@`Gf?h#N-!^z0GtM%-6n?(T5_A`adZmbt<Q|ESyl+)?=y;n5FtTX<J#vsyQ~zY01Aae0OF2@6r?4KTr;tq4&iKV1Wln57;+f49PPfg;e3gKbu`7**s*=Zmc2Lt14(oq5A_Og`^rj_x=@KZRVqxBAn&MTm22Z=tpre%f>EWEXUP@FbRjae%9$**B{y0r2ua$_0G*S7C!(m)ww21EdwN!r^PE-kJvZjLqJh>sd82UEuHBCQr2lyrroc#-3yj<RlDChJ6uYHY6H=+`)0N?Wz8JYK1Kt_u7%>eAC#OB`r(hhyAICDqDTQ`?)hAk=vuT&k;43$#-H;Q<N*fE6a!{5i=f^)-Gxs|GqvE@TLaLO}Gw@JiQW&OL*F?@)?d?8e;Xz;6woD^U7;oe^t+W|RiJdaBt!z!6iZx2PHE^rj35#JWaA@6cRw1aQ@9*3LNPJUyECOo?$E68GsoL?5aci;-0?t(HZ?`k4h9w^l>4xeZ`)T|bKJ(S7p(?k6=S{6~&q`=YO9KGHi0lb2su9Lauh<fAs<=g5=ES1wj#%bxvm?Dtqn998URcXrEH+(@$tj^h;i}$1_ke*p0xV2QT}Z3%5K~M-64XunsFBQBvAVi+$!*4>hXhI(Bv#jmTyFSLo5M)XgTHjKqOu&!lnvp}V5>P>P#0VZYY!z2M3`1`4((7dXBcRlqq{=Y)yA)!A#@|VfHIq85y;{v18qt{m03RJB{uV42(AYaGRVBNoD7+%Q#GP=1?fMNhkpzYQT^f>oCkvSk|5Q<(xPE-B2w%CVXOOQ123yBKW56k*LDQ5Zp>x;U4R`+yq_RY^yNJPEgUrvM<=iU#^cs$A8SyHT{bU5fF3XFu}2tHyONA?8(A;iMhgG<ndj6eASDE3bRr0@ax3+La_;7w&tf0AN5~%C&(J;tiZw)v=j*%6+RhkHD8VR7wi!YCMVRF984^(RHTZrVf+3kQ0mR65X%H$|1{CH}a}*t^V&^g~5Ve!jmZg4BX@1Z%_@b@}6@=^1Ha+jH{Yk66sfiWI>OM3M)F^J3e%0KQRMdEJ<*klig{7|{r_zgzIW;<C8Usz>gxujviz(HV``i^YMu5@8=Ak|^WRH#8^eJMC^f)x^c?O1=5u><0&d~dIf%KFzvOCaRe>yv2e3{Cz<buv|*rpcAdd4g<gKvJ~r{Fy!t`EC+S;j?%yj|T|DTk17zkA8VPr!UH$wK_|4tWh^A{ol9odlGGkGq3(tFooRk;z<X1isI{$b4o)<W|B4BX5o*BHAoCH)6rEDUvCH?uGM1oh$NmBaeCC*>j#nD@sKD;AhpTKpsiSTbXVgfWKliC};yGXew(NRIhCwMR=bUiE+aaD{i#6#FW!;GBV(HQ=0x;z6oS~IWIW5#D;>EC05;Bn6cPCTy+&LGc1iHQ$;5mcS#O}tdQ_qH5o8AA=L?AnPV7!a}>eyX0ClVqMo7aIouUIL8mT0`%ck$`ur|_nn6deh^&t`ad{BWlhuED&KLDAfefBn^t{>f2^`883QJl?Yt(zxe8aG6JMn*~Y%1<R0Ny(GHk*<=>B51FY@DBaAd6G(oxXK`WCzx=22~}Sn5=LJy+B%Rsu%}DXh0&PI;*_FJs@WHwCNrf9`q|KvW-uM(}NMCq$;2cW`CnXtu7vAoJ^D)b_rUwwSu|jy%9Lox<6&d4~vB<BdpIOct`%}S%fdhwE%WkOfg6Ug`~M-&h8yS2Vzc6>Wsrw;)xahY!2akhov$<`FYqWYu|uOYA+yoiE|^7_VGxzM!YX@sz_y-qd}Tl#xBFdQVSGt=LYg+8|*d7VtL;5*axpBa5a&H)Rhka3HQ)e<NuA0)2Cj;vsG848$rZV;cEn&yW4vFJGb4gWH<g(X4(3&igtVL|M}sVV=4O1EPRayWk6-3EtMu1W$xvEEbn25G%<_qZy6(;hMNqjsi?lApy>?qSi%pX_YA0kM3=<?uGL8$RIy;kIikx7U<yX6vQ%-cj(WfF`6t{LQ0ND1ans(D*%8dOuha3c`D9a@n5*h^fP2$&y>(+!e#=>)y^iEzUg69AFij*4>jDFzd%iYWcqDLZb;tv}68I~w9!T_kdo}4gi^9&hz*LeAU%*5I2tu`1MGBM;zLOOA&Z=P#SivNVz$LzDMI3|nF$b)uQLmzgnvK~`;L&&x69^${iln)_;3jkik^Vu#PI`C{IagxNugvQp#uY^;&7+OFq#`?WOc4-^YvGnU5VlG)<aDkdN<K@D=<Uymh$E<x(ZK1M;ATPYq7exQ?g_vdfzeJAKx|~GfSDJcw;~2L6Gy=k?$}`G{6_{_qRn3zIx1pEjwF-f$j+}lIe@N~_43oIWPJ8!@^~`?1=T}epu3_l2E5LEdB@cNG%2p|lI9nE5r5$W>+|U>!B!Utk|hv{nu*bp=tO0c+C#@m<%!qp5JR8qR--ivBBJPSB6CcNggD1g=ggus=7MF@AAk64T<uVmWCG3wfUMLv-EKQ&kU<cLs`<4*SjlUm(rf)B8?v?*ym44fMx>S!8Cy(45i37|C7oW1)~Wt*5Hbi~HM>5dTuT;4EC#==_MpK<ItddFQiLKF74%DwgdyfE1Yu%VA%1EPP!RgOD=iZeq{jh(OiCc&)eM^aK5$t$yBwMavI1|c49-bh3`l8KZ+H%-C<e1k_QxqmMw<XzLA~0(QTsXWu=cf&WTEk5Hgs7VAI-zJLrJ1C4)%X}j(b36R$1!35kvZl%}Cj+r9-l0C&Z@3I93|kNaNuS6&ko^YOB^0NiB>vKu3%;RxvFl^?caSF=PaCn|p(Z-|72BKXEOrqMUJ1?D#jCfm_kqsUgVVpJcih$~@(it-ct^K}pOGaCEP-WNI}jX!+B%?4tO_0)OO;FS<acQGhGq=fO!NZ^Xtr9nrWQ_k7?sC<f9KrKxXOzwVmlFaWRU_nBsk*E0P>(~MUlMpc(2SFr-dNyf6hYKVJ~o8n6){(L<2WfPI+4dCT|1+?^-PG@J6-8}22I+rwtC2ZMC+e$8)lA$}bL}*{~ug?4^hU!+UOJirywL|Il*`BES4!|_*0OW6mH7m#h^`3X`zK&&8%5`M90kngqiB4t_u;f5!E8>O(NqW*TrtRv6jsBv^#0-i+-ALUZR<l)^L8GNxQO9@l+bH#~2ha#_Ic;%4|0<@_yI?o+3LjYfZ(`{N@Fj+Ckg1-5qzN$a<Fw7?dbj{Dj8DL4f_wC(UdQLv_QDK%nOn@Pw$>GcHWl+h`44l7Tc-hD)7St?bT%w2Bt}$)+2P>yOyio6F}D2zItUI7$ejy1IT&~lFYxw{rUeOb?mH|#gc|Yinu%f2QOuvYeP;`wXt~vl`L3KHktx?H*gBWp5v18>-{J9$q<(0px4!A2aCf|db38gX1U;8dMiBGno2-3U+PXhZ5G}=c_>t2A?-&|Sph%$w3?Zeeuq(YrYw95cHdlJDFsi4)Ku()4<56=1=2U8y{}W(>ptDCW$=OydY{8A_U9)6&B=GfLz@iONiN$A%0C6j%L+7%lReF>)iD34$<FV*A%21#OT)3YJdbIvOzw$k|njSRL&bmBCYFw+=qm<O_RRIrlT_+Nb`34c|ZX_>teZuJ0AwQd$^kf))RWYm#*+mcmZQaraUS1O+9>GA7ICFmj*s+ID-M>+^h8!{B;8gR0&VPz^ZfFyZm`~e%hZ@HHAoOD~%t{<@66$wY&aUO~NGz%lsKHEsXG-zuYW{F^7%`f5Yi3JAjiV=e{jLwDd?mcaI`EKZS;L~$KpCY%z5DadXsL79r(qyfN1m(hRZvlM*dxB%R}T<lV&%Y#DO`V5#Kn{>AX{t2mZKHaU1rhWNnHQhZhzbdo%sSG6v*Rty;VeA$@vv@`v;sWQZsQ;8`I2j)&Q$XiVx{y^yDtUsmyp70o{`GW>~vXV@WZAT!|#Q!dQk|EzvCp`67(JKNlmexz5qZJ!mdP)cv<X9RjhSf&6>s9t_c>K7v?zDg*@{NU17kEJ-j0tUqZ-P^z~VnbG<>vd3uVS13D(7xmmGSxfI;!|&-;o}X7k&&`OR51?Y?GY$AQ?Np7OY|<O-F3Xt+sq-6&s&*lvyeHp;q#p?pezP64(+=M3JUMfKGXkMVLcwm%cJ&kD?5eSAq^eGm@D%@SVaEW40qn7N0#9{LYgl7XY9WG`J`U3INglLk?BCbJ*WPUA&akd$ogW!2uULrA*;(D_nxg?iLAox=YqjcYvtVilOC`)aj!jY3L7QFu@AbZs#isbDzKTE;<r8sOdpirH6yd1Gi362A$FSKcu4I3Sq`|_9lNt7qqOsy31_n^)o%p8X&`%x7Dc)2sUwFz!AjRtmjrEZ)#Xvy@Cha^N=Ff<o!SrfZRUYc9LV@ls<+#z5tI@mP{DX>o3p$e@(?3Kby9~jW15*VY<z;%9!!0a`9t=rDxi}GkCpsF1fq)V4vB{H=95*q82p0foXy6s#rHvZoH_ZHVR&d)g$GJG2W43;?4(uiJ@DGkZLTr=2iu6YOWb|B3y}MS3kY;KQfyo~3Dp+1u-aohC>J=_6wuDPaN}a}uIsgA(U_%;Q^k0?(NuUydFZ&*b9eKfpvoM67Ug)qXZyW;@#P-6CNl<JzM5KmPUP&?;w&3FK){F|u$mbAkRg2|6BAznu=^3_L_@(+8FrOm5LEg`@yAZzo?>{fkPj!sj5F;f6bf3O|-~qv*FiWsKcoe2fUgTXHU5sb+&|Vp{QxEB*A`++Nq();Fxlw4(L<)fneX22c_Nso{snGvt%dOvR#?PruKj}^bjg7I`r&QbO)U8v`<7TLxtE<`>L_zo5&e*6_%)SI;jcj2XIg1|Ykoay~W!EEiK05TdxpjG&_`?QyIdCvr6Ik98meA3uNBpPTb&Lb~m^U~LK<YbOJq=B5x6q}w#qsEsas}5B&kss`j{<zjK3N3DYw=T@&cS{btLwVr0{S|)?ll;D-OG255x8!4f%R(Q5Ktx6=nlQYrmEEmDoYq07R>aeau-DR_*n$0>QQr^B<@Rr%UE5d=&5p4A;euG_`q<7l(38zX`N?d|6h~N8V%sjuPZPbN2KcSu@hf+<h?wmF#xN1K;{ZrbPHsAka2$^nX!yW&*OiKXD8T81QPQ#t)e_{VT3{1=cB%-9x0dZ)K3&Q^ug@$KO_29Q;CpTFv~SWl}=89?Uvy_9D3*mK<>w)?k;FSAvfu>zAzZy7He@w@+Ej$N+4vZ*tl)e$vuru4?Ea3zA_p5pY+_t{r$K_?mjX|fwLLrLPmpAODRdy?v%mvR`ryA+(fE~I8EkJ==Z%CUK1+xrGEiW%Vx#%i24U_m<Xd$=wYo5Sd>1(^)ypP;l{f^H9}8;c|a{PCT;g$#J$HJ<6dAc5``&X)izLz514I1F+DRi)~3OFDVI?>9JwM@e>PQEXZ<MJ6d-7<rzPh(<@m;KzGt1vlGp_{VT<8LkZ>wWHc3ZO-Pv>=SMuh1=QN33lna4|?IG2!L2U?y_FyE?@ykG)Le0`|!nbOYu7^h}QEaS$v;U@3lg=xsHIfm5_s<Q~eA7N=CCyO_{#RJm)?PACRl>wqPnk2GHu>ELm)aC}TyOk)TYNG4Q#}Pjd#M84_+L{>!i-5`1pykX0M?gdLVaj(WD<$qWThlSlA6|(WdH8LtP4UQUGNqeo0B>)C$F;ie;>&jWspC>HF%0b1j3HkNJF5Z*`Vl6EX%`<is2B8VQ1@tF+|{*$wR)A&PK$h`rp|4*)ngR7$Rg}FifSmX3^#d0%RoJ7W{o57v!AW+~>oc?E}r~?T@l(I~f6jB##^(IkjX-0p?mpP9ReTOkxn{l&Sscz9t|$I}GtEEjGm;f~K>c57=m9)}m&gr)1e!<ZK+?OFBIFraA6~RTBEBMSTRq$vA)Ty3~?5(LK#amg-E;0P&EiQ!oFO+_8rH>Fx~OzqKALwG$f(|BiOdt+Krzvf~*xw4Od?!!+Sf7HQb>0z5VCATtc7s}upSiWFfa3@T)Lv&w5Z_oDma*>J9C1h^8ZmVXbN$T`B|30x|lu|H+-jH+<f-LXR#r7iiQ__2?`E?$3EP6BB-NB{hlzTFFr6uzI6P1xzOUyE*8PD#y>$IAl6A@`27r%Z)>Mz&*8(QFar<8z@@h<)y170E60W%wL40m{}J7Eh5|xi+?W@e*qqq+s}B$Lv%-blx!X*00pS#}HT-Ztr{)(P^h|diZFz_r9Vy8%Exc$^uBCL}@RHQejMiMe37}09z+qD94V5@(La;zWKV-@AXdz5hSr6Tz9hpi`clH8eboV{R!PAf|;)uly|<XEMf~?D|ezs^zk&91?W?zqM_qRJs(4CAl}D8nebLle&l&H7y@>{Ee<&c6o&#pDmgZo+g~mOIbKj7PGhHH2amITdVAuyU*Q#!-kFdKr5983%$l(kw%xge8DR4=OF7cL29+nil${M_A56twKy5cv3Uo$zO|g#z58)7IWcfC5@}00Uw43U%u<*F~7+RB|s7RHDv(nX*_#$op*-|TUxT(|UorUiYlnJ0B4eC|wDL3gY5ar|wAS{PoZUp_U-cVB9+U}_QKO6Q@(0tev0VcYP&`{wkrQWGzGttk!(G|W|v&^qtnWmfWFru-=bwzh)HXqI2vQQJ!93xCzBdRl5D`cEN(O;i*gQOEwY>d;#?}hAcjsiOMsXlG0#DokoZobcoasN-DlMj(v>DWi$1DfU^mjwB?tUZET;2MJqbB@7sIhu>Uod+BSqVkD$LKI(1a{}MQsoB=3q11d1#u)COr~=mw`ay!?*zSnU|28AqSAF|wDkKEEmQ!}@%bBP~9Vd*F{`U^m-7$ZenDZOWM+Sts^-H-gh>aO|fq+{YRi)9&2Y0bvxSO1PnUe2y{1k0ouV%Ho*-7X><nv?q`uTj${kj#=M=5zUuBWHy&Ugwk6mrhw`oN<8>GU=?i4YHXm!!!~98XJ0)}!>&k6d0Wk15{`<`Pv+iHf%3nT!g=dyr@DTx^8IpJVjc`4W7+w*FDJjnPmeK?+AUiRxK<|IE*Y-15h1vC8{uJp*E*)4dy(xhv=BYAYu(F|BmgfA`id|A`R6qWJrQWPMi{i>}YI7bm^KRK6wL7bvSBohg>TWqUS226fnqq}XXLG*aX_J}vJdt%EzQ*`i+09TJ|om{a%73G7Ugb2fwJpK%F5p`KDazgRpibU10pXZkW3+dl;IDa&5$h|WM3`d(x8Vj0=4>gdQV6&WzO3;~`X&24G%cjS-^-ITJ8>lh_p;(Xsmg}AF#Av(~+?!hOwdn-g2yj~&tW9}b&9@3Phaks?4f1)!~4p!8zSM+UKTh$9>`4dF@!8|6~3o46SlKc9U)hDmin2%lth+hrG&Lt0%s@XnXl(R|ahQ*9;f~$etOe(auh?y%XVZYjX2gREyzKSB_EM5p|ZM(z4N0IM)bg05tXIS%5AqW{Ab>Wj4!DoaoaA%E^jvHKpE>1`OkI^n7HtaYw;d{nKWBlGs9{W?fo6GL`G~vuHOT7%iVNH;tRlbFAv}ZgzO68L?ofXavgm_&xtXdW!w72bahz3NkJ=6`9<j`vFhGt4msbleL6Ur3(&cOl`@%s+e4F&_vHBA`M1ozhNnZ!EU;KX@yVMB~7_-`gnP7s#AH|}qq2B42PdF<G9Ti<D;jhR%2HchHla>tyls-6v-w1>ru$pAXFxj3sfU(bOivRg^;3(gWR5g^oHqi=BGQRUzYf-F+|jhS2>QEaSXf!YJ^is;%b<~h6%UyO2aayl&Pdl;_)y=M2s06=ax+g-D;xZZ(wvy}gE2TG{{(Ys+YefpDcp_m1Ys)9)`I0;xTsw$va`2<xj^(w0^$r0haDj0mo9L9FAriHrBk`lu%jq9gn9n(aZJAunitFi@m(Z=S4hO{aF1VzorxK+O05=FYz;K>QKu5d_!3L$}47m?v=oFsy@TAGtc6!&IT7zO3xTaJBRG<qH)-gtg0ZysA?{|_C>vthv6CupbDB*Ox8ecN($@Bvn<eHKvEtlGU0+Nm$8eCuvOMz^n-@I;z%kg?jk_c!^1vx3k;%iR>`4)2VQ_QFBu_-}WFW4f}p!*V}?|JMhJ@7i81I(ba}4#cS2bw&&Us3xL~Q3Jqe^H6aqr5q*ixNC>Uf$sB1;KE$mN9rcP^TUsmXb}tuniU+`>42ktsy_pE(4)FMfzskn==|hJdPrNNe^#B|D{FK9hFGmRT$9e&E2){067Pk69tr&8Wu86o{YN)pGli~E!Ty(&wYPpo$eCOjiifyeAZR<uEXeEtPjGKnHHUza<Mp-|+Lp{!`%+6fAs2`-uT*(&i{jYF8I|qIs{EX4IZZ*8VvR|$8VHOtZh~pvpzt8MP-4n47>wR}Rb4bQShpe<6%QV|j1n!l-l0iuAYz-OY7v00gJ8%-L>asXoez`&MA2`g2y|dTJ_BXA4RVYR#1o}|hvjIfO=!EBhJgoG$sjV`buZ36B6=WdtmMEx-Q*JnK<UQ^GS?QjEIr363l(=nFBKlEa)^!qT8rtQi2T%sd74u;K){}6t^+4SMr)wjPPAbU)xDVsVui|j2X(z?UBtvb>fQ=sdIDqvgII^30<|%q3LA4RZe`trkRn`X_amy|T<`U=OAd0CG7y<rL;%*R{?kMzd2lEYOP{}xYpf%snV;L9UqnYVGB_4QK8+vBT8HJM5D<|N0T3u0j`%A$0Cr0^v7j;&MDJ(MsY|v<CCcqbsbfnnMLE*b+b%{6dp0=K%Fy&|+@nHv21(0T%7r@`9oa+!?Rq%yrHH>pQU13<JaI>TO$^w6ZX?FMDATf}(@}q^hNXlx-!Wl)ixsxiz}}Mx7Gc}nl@E-U?wiBsWxwf4?SoeqR?}d4hV}m}K&eUtz&+X@qFzaiX^3VK(OBq#c)7qz1eo@RHZ=?~s%pgv%Jg;7KnL$^V0Kn;DG`eo(XuCI<J3op4FU*mHM&N;%Fe&_-8rJmysF&gAo4J}f?80GcvU~k^pCk7Tu8@tc*6&b$W7F?vH~6vs@qQol^~zen(=I{5lJ9`_QRlBLe%y_ktn%5%_@i^J>Lp=6-QV25YWfTrUOzvo#iioz)7FxpZ|0G26Q*Tup@_0GVYaPWP@|Y)2zh)x7tL_iTp^gg=8y^6;w*57BF%V<#&BfY8p<g=Smvv1%iOxdzs>D*?8)3Ca!aFJ~_t=Y67g;<c<t%EI$5ToYMVRKkg|jWY#5oIex?^-h|uTvyiny?tMRAQ!K-fkzx2Z=xNBQd}iLPi4nvUXLS0U^AzhJKU>IF0OQ24a+T4_K`+-;Lf742)^%#jiI<FX2b(qL4Y1p=NauO{=$b&EBx<pzi!C;9Uii9z(hj5iUceOe`p6xm!)FmVaph6+C=N$p#;OWhs!l1s#cszi)e-WsC1(u>8VY_;^qpE4)6@b&dQ&XaQt(3TBcy1-N^;#TMG4H$A?RU%@{OFA_$NsQM@!)V24vDgf^rPR^76!~VyzmQxrJSN!(4p$VOPv;{cZ%<sX%im^HXIRe7KPEkm!7=8b~PeoAO1X2xA-I{KEOOsEwhJ0}2KE27Mu;0V2I%PeFxnC)?h`!OBIaAs8Kl)82(tM*k-*(FTHQhY_Q!s-R@{+*R$2)ppvk`^je7k$pi3gUl>egX(l{vX3aRJa;T({!`SI2_3+ymGBfThmRDs)rsi;=3?12F%%qC%M_OWAtYQD5#~-K++h;$EKEZaGN;kwsIT+O$gdILWrnW(FGHN762lHKYIPrl_(2yUlfES$8v!kH?n^Ip!K(uKIErpM5=z<(uoLbBgdTqg6b!1Mdxa2J9^WKKcOF+WRZbbWa2UPLS_OTG)j4gAQLUmX)iNF+w22t}*(Do*%aANv4vWn8u$T=8tAi;t=@Ld6BcTQ*C{&YbJ_dm8wAsuDTI<4Ln*JiFAX4KuK<17MK6AxTjK7L#;wb)fbFL78x-N)a3|c7nB|E(d0$SlS7|Fqm@=mmOly5Y5I8T49Np05KNi#k3Yd$VuBJ~Zq=#BRMDfYDAk4GIHWlPE$Dk2Fy=bVP@<j4>Kt*<G7H<K;$k;GMsxSAPXUHRWySV0UJi5q&Jo&})#X_CI23(@G$sOVK1gS^5noZbM~J^Sh%Ij}GF2a(tV5;3`_W#pbD<_6Q7?nwnyyKOG{BJP?_f<FZ)o2KwY3VHELD?!&s!kAkcZ6X1Gv(d1nI>kb$5MmV+_3eP+<bOvr5pMQ?CG4=|h&;Sz!<m;K-t5US)C^mN!gieR@HMci_Jrw?fuBglAqd$>5K1Ygx&pC=yb9cX`0MlTw3vUXh!u#T_>BUTAJ=Yb0OmY;YVK5-(?u`meDx%s#r=HmRLn?syV2931JSi&<Fn(HmKu!#phIqd7Ir~`ibaDl6=3#s0`kiUkW3&i%#qy+lN78MHf$sEkw?)hrvK5JhIZq>HHv70LQn(CLh1m`ZV$Uiq{Zv9RY@*1q2o8$!hzvdwDfs5T_hF}ADw+F9i9479J-`5D<QSMU#+9|4RSN9{gZxh+-)V}0U(lswH!}k1|LbN+aK&nZ-mdHR&Et1Svxy9c~Ku}KmZ^Xe6$O4`;QmnJGpo~vhAaVlmrd4$E+x=QzTcA>)a!k(%R~0G0OrSl{htj98EDBSG$KXf}%k}PSGGvRXaodQ6;{v?jXL&Er|*cdOf+>0{(z{)KQ1T<@Dx^M1BJ_h(7H=8cqn3fa{tmRu@W73Im+51B@t6=FsgSZHa~F{vJ)$4kaN1wYs{bZW9zuf)YF7-$c?j$`?Q^6i*on(@jhFMlIWH3pngurHxQudYiX8dOPO08)-&E6w$J5x>1=p<{x?W`kAR%1=}uhUWif3i!~+0Z<T|1EVm06Ywmm5$VP@AM0r0vRLgP`gUdYNN|YOr0{V_}YP0yYx)+VR3LXOH@S+C7rTDx@4`LH;^PZt8B==rz;KGl*i*d|+mKiEfBawCFKgb(aQ9Tut$Hh7at^bE4c>ZUXK6#?MmHJK*HACuQ6~z4dfE|WRN<XuVbQJY)=?$`rdZv#bFR@HOhfwaPV((-6{zD|Ruf!~^k;_%pN05Ltu9WR`mK81uGAFSX((QXpSFD3Vq)c&zjy3ywzW<M`6%xMU?O0YiW=-GLpWdd)kIO|l3|I@dGO&uuxziF+pWm=0ch%8OP1L{8#}OU;tVu94{)A@mb(^ZuCXpnGPFbJs`Hy<O15OU|i=q#9_)AAFICFp%*+|306t<QdzKV<S;Zz9cUKL+E+8rqkPM~Hj>~jB(b^n=?ZR-%&C64@8Bfaf}IR_q{^*}m-$0e)ST^7#;%_qnLKSQz=zN}3#A2$CNq<73#;l%;Jt~w!KABwsJ$tZ7IW_BQ}hMB)jm51%8&niYxk9xh+ka462h8oLoHtu|kp)8TOv)dx}2KSiGSvTP`3l~&`V*B|Rg~H`mHy$@d)*#YbQ{K)5#?sIwv`amDK3vEz0mXuwDxLlWkTAcbbe{p!zx;6Q*@^|Cv)&_rT=@}_Abl+h)1y$Dv$H?9X_o-*5}yC3iD4l(+z3O_f%V6?P-M6AsS)@11FgVe!NpGa{bNmp`6gs&;|r8wfX0t7D$+Pk)j5BpY<DR+E_seHs)OGKH6=rd&N;6?tfoFF+GBdb&~}K<XKB7YKd8uz&#M_+)BsC<@rcU6Fp<zU@r+s9EYT`4@J=l?>f|`YmJoHfbwxRvoD#J$1hqC;37TY@MUIpk`Qf64E}%f>*on)O)&aS7u=vOpur2#j+MA&{D(<>B`2iE5K5e#VtzaC+=;mn3rtHs!q7_sm<<5%jGRme5)HMs;PP$`eSRRB^t@;#@RoBLsZn}@Eb(uX@yU!aE^vb3O!9qr!c~z^cjdIOOzX7*Iu;`mrEKX1N;T2PWp|c1Mv?%Q$h3v<9grD89V_b=4J*geq`{g}<uvPJal?xs<WdAB*yP`RO<PGyfEe`bT2-ZN|i*9W&-FC3RVNJ|k(D7*ERl;4{+DzAUvNmzF*nY`WrRV<|(i8?1&cWvN_f-0;;}Kuu|2|p}Hscx77eP4k>r*xS(BjeG`UTUXQL55Hu{|9DRB5uzpTZdU_@M=YY}sHd367_|2cNSjev-YwJ~;t|5hq$J%{u}8ysLZnj)pSY_arv;sSz853VNlW1zDSTn_0BLZu8kEN7~y8b8Ce7{~Peko==ohu@OO%fD71J=DaII(`U)vk=MKMKt>ffHj6PYsC#{#J%yZbj*mcmJm!b}4w3T!$`Od29z0{i%mUpp6-(iMJ}jR()0&x>0sq$p^y6B1+-KDI)nV2=z%CajS#udRlHAZKb;QoqbhgZlBc-st{NeH9F~u#e(7f!)HSt5VLRFSWg1y5I+ScX-bq)O;787D2orlMGMnL%>8CR2{&03S^9)1((kCW4os4lRw@X9FaM+k=<jr-lB4o$SeQyx<{M)2^VM?eI<$F^KAMaPJ9{pZ+F=^r`KK?pff>6ZVV(eV*&o;W?iAgkYK0`R8n4eFWCwr+LfsSsDA7NYzq-tu@u!)soB6f4zjV4B9e9Da5wnR`4qu*9EWg!oTYN<H^`gtYmlDknq~7|Y^9+5^FvlQfNC^v4is0O0U=@TN?MjY*LBw>HSH&O7c_xNGods#b#HRqb-O25xD^ef?x$V!#|0WTMP<`eO^m9_9?P-5-0O9SS|uopl}(lI1<vpBQ{Fqu)s^uhaq4Uu}T)X0l}*?dg8rN2K8f8OLQnapiF484g0hq2$f=YbWidK}!6-uE^V}3=GX2-e<NNj|9IV5~nrO?Mn3HreWjR6tRriq%qbGa*%7(ZIe56T!NbM`wzbZ>Mv~nYB5t|Wf-@l1w?j)X~EL!kTCg<bKm!j02*>IpB&_^LD&8PoYs|`oVUzWdP<WxY<Mn0I*BA0UtLB-VLdFYNH!zCJS6fT!eB^~4>9<NC<h3V>ej<Ms-j@dO7GTts{;y?8~TD>AqxhPJA<%AJsm8-Y4Fax@Og)y{J_PT$XIViV|{YO>Us{%ek|W||7jwLT)oYb+Q><Wri?kldXs6w&(s-elWT<l2`|y6*XTCWp{GJDwKM-+$_t~P@Ff7=+XnMr?pT2raI@LuuJI2FlDZ6Eg{lw=B>dTh%=#<EFf;cL=8Q(zSs1xkeKn@XpAFJW++3PwYVf}(!blN+$^b~lxRfG~pqMh@#vtri>yf{;<wSM65xys!kiT<jBTh@h>+>VIph<OB4k&S=MsQ<0$3TOMa7(ZsDt~1ba3CFg4#b!<?6)BKNHlR<XDK2FKr3DiUTGpWPWY;WRM-~s7mOhG1-<J|;Zn)V>4`kAs9ywEE?Ox-njI!I-k>`VE?!$~`jI&qN#Jy?S-f4X%pBbpzw+7KT6bdqL&&_#3h5!1RVF1NGg$(buw}{BBeAn4Os0#`fY2iH)`mW+2flh}Y;b@1pb18HO~%C>FGAIxJA1G|*)%`q$}3zW;bxH7(D`A2TiQk@vZQ+{+Ly1GFUBJ5TeE(z#39LjG&jR4OrJ6ePSp+Pqwg)-iIL{LN*MRE1lql@;HT2%dHbPA9z)qQ#B*txI8#i2BxOGT@yBv4dk|M*h{$ndUS)*~kk9wep|L$X!s&4|LZ%K2`6xtn@rM6pfjCUls3e*l(1U83dHlU+d>jg(?M}WP9s}rVAurX_(6YWIQ%aRde}t~?r|Yy6BR)>HT3vtT!m*jnwmD*bVZqu#o9+^N&jdBQi4+LFrjEBcjW5@V6pnNZIbb-M$ec6g1SuVDD}FYFachZ&U)xQc!xL&fiQ$%B(%Lq}K21|y{BruCxE#)C8qRGQ3`tc#qFu~bB=uoEUB^xP-yVJ|l+y?T@ud1%mqchiV05iX#!QN;P;yl192ajvdvS$mr~6<7pn%V3ee@s94fxk4vkvZgdPRs$b2PI-C1{KY;6wDXGLW%CijHL-)Ci?BJ{Tj5eD9fwZFYsNbfihdysr^+Fw!a^z1&qX&pLv2&P$rLL(LZWwoO8tfi`P~;Ef442^Ejs6N=78IB@UxMx)z*BO!~9v&rs!7E3+qR3!5FMy_=_>dHOLJeyDqgSRU4i5~5<S_W5z{V?hlP}3YBTW$R1BBp)V&KbjYAz!$`^UG}1sIfKOh@i-qb~O77AdUP^ATi~_dh$P3X7_wMe{>A(HqR*$vl7@Fp?&(uDG~JpKT6gLkH648NPj9#sg`URS}Zksk1IK`n^&i5v;3*1x!z^99dG8d&%=A4{V6_N2e9F|Jg2fr%v)Y2a!nooef@BA`d8KSG5|14a;n@6QK8e%4XnDbcw9i^2O@j!S<sqfGSYk9S&Dl9<#rF9Q}uBpM0b-}w?N{nER&W#h9@(TquqD=wWK)+D%BY-s45(4F1_)9f7*D}IISHD?3aVY8lh3?Y~2h5Wu$!<MiK8r`x9VSG6e!I<fFE+R+bq-oql>THw&}e=$5mR8KI0&!itR7In|Ujf7aMC`d>MrL&N+f+d9+0h4tO+0Bdvs{_#Ak4zA$niilMb5qSTfao3(LDy3Z-IC4P+Dy+h5=Q#6xKgDEE=+2Sm^5~)fHqN57Roz2pdZgXUTGUkmn|3ebOk~qOV9M-*8@*HZA*t$jnXbaHe(;m)UzpJ+@l-j)A2$SI7o_pXHZJ-hC49KA(J*~s1AGK>EQ`2nt%9|^L`|$Tog@ap(6&?+QatYbU|i}-t@j8w4t*78#36grzaNY{<>l)|&{G1(*Qla-E`3GA`Rslav>EJ&l4;iw-)U(hC^NE|d7-n`?5mZ0r_nfUHRmS$$7@uEkU+fjTBciE5_<hI^BK)2$Kr|`Vf9EPtnwa#pP8l-9d_Z8bMt=nLbY1MNK@iEG!pDS`o*|+b?_sNSmv~`9Y8;@R6&QTWp|A6o4PsMW>yTn-2(tgynMJqAksE^Y2>lzLR6kzoADVF-$>;>ULI@2CbdI2M4!Ilo5`KaM{n{$3qqm5owqei7r;=PQLS5NrqHYr4IJYQre2a)`<&1Bzc7{>=@+7+yAR7`&*t6l#q+nSSeG#7lL%jdEy7}Ei@2A%)J6(Qv)6Q@9y6N047hN*#MGuhn~pcn7L7i1{nj&EC$mlWG=ar}qmLLYDNsP`PpwoZsLRx=Q%S*38+y(6(~t}gb_}un(e6d6Ls*M40UA~<<~Z4qU{yIm?=<AGV@zw_N+tt&9DtP9?4tS7IbK2|CoJ;WtQ3Z8iDs}51##r{KbM%$GU@?-9}*BLO`XNwGI@h%Q9<a1%BV8o<1=II4%HOm;`(y7kXd`=5RtL@72#Z?_1yt9Nk4(ZTGn^`b8pDbG?7y5mQ|v%4o$PhdthqK!)H7Qa?&a}=W%R|sIw{=Xj~Ho0m^K1YU5$#qoOCV+h_K7f3DHy*cS>0MElcl`JKMymvYFO>V0G0_{`y;3Kjfq$Xn6`HZ&x=fs+!^svYQ)%b_Z6Xd8!<fdGkSY36q-En;_2M<m(OOC}l9x4lFlvSmN5eaX9Km0D+Ab85%4Ol}hrr#*?Q@rE2OBO?ND^h-Wja%T74-%Bs}*I6WLVNsBd=buGFePc4IvNGbLi*+AZpH_PXBw42Y7CI8kl^1nvplFt95s^8OrH>oD64W*@M+N1MCa%WHVK+Qy6mHk9ilZz61w5LlW<Lu^vyv>^Q^hEyu1WyxN|f;MxrOT5tW8RFE{o7c9IF4B7}UKw@Nn>1e|K5Z!3!8onE;!?rfY53givCp!!e36>2m9RZnlVr)zDjq&UzU=*odM$D3b}oZ~Cm!#vX(sy&QmZ&7Jy#PO9K}eF@CVIaaBkzENO@|8+7W8?7aAXe%l~1he>l9FOm}S$!#N<1Jdql{9B`?8V3d10iBuh9(+<2n!-g$1vN}viTE^6#D?sg@^9fT}!HJrQCDqnGi@0f>Wb&v_C?C2zae>kHAp-s=Ssq5SI?=P?gVsy%z1vOwJ+NqMN674iC-U0?CxF$8s3Vi)K_@=95hjD})^@iud%M#!R;+o{`+WV5yLYJALdTA4cZM6faV69=iU?p%F_JeO7%&-Ug6w*j5HA42UC0J^ZA%r)G-}*3u?|dT5*FwSDZooqdDL11<yocFNU4z0^c22n8L3Lg~Q)+ZrKjMDDA_1R~urgyM{T3eP$^Pqzl%*vVe+TLp4@bzPaysMSOuUhD`|wxuYHgrbTFeLo4<d}T^rIgc5F(6K&hOFPQ&+u}~RB<GYk{D11`aOs6#g&w0G$R6~-)bq;6T;Zng7sB}1M(G6ZY4J}u>usVR705vvfq5ZenCnRL8HaB}om%KlJHtV{qZquI#i^x#39t4RHkV8A%D4~W<pNZF3~Usf8cCiGto9SEMXo}&LuR%Fk%%&=XR=>x%zMKd7>5_z#L#A!Fm}tiUuY$4tn>?Q78Qn!ayQa^AduxSfg~-CS6(ra!bC0)K<tpho|?x-*5>_iZ&tDUPaYhv0|^0!ti^JX?p?&sA~x2(mq^*XBb=kn+-m)_vjEXO>YS!BOxY$~pN89K1Wa1MDKSbde>E|1wpaB1kBKca1=PvfasP?Zt>Q>P)E5&4D{4+@=3O9GLexJ18YWmj*Og(a(jN@U;UuGCvE=rAqN9fN9pHp#sA3AEOd7>UvRh_i>2k&3)UO?3m_&&fW!@Ql?(2cx&npA??#eWhp!e=-Zg$<8gqBSh=p0w@K89=x-k@VvjR|q#^;Yh|yo9pW8^i~QH~E(Y_3S~sp<+5)aIb;1++OovhN$X6;ULZbr9c7ARPN;A?}B2jL+@{ovfJ0xxyBL?tdjzb-z4OOjc;57YnE9w|4i^kQTI;KJ4frdLw6>KLe%$|i|n(`PQo$sZhyDZgvxjIeuqi-=5sJI74g?Uw)F%qw;w>*Zz_UBS$iAwx`KFD)EiN8@!$i}ZqO=4^u7{%Il)<2gdOVFAEhKIDMR1nqsUMEjs`da!It6F%3|CK<WIRRq6>PN_uN;|FdLCkG*;ZqPh4C>fk^}PHt>Hr_->Vo```>rs{_UUALfD?k3`kcnDHnmfT@?0Te}e9#j{H8%3P)LwFdH^lyvJV2pGj)3u3VWm{1pg?pBvr*ZHK_^oWSoBK#(0$qQxRcd{`0)pP;Js`hayDr=O3rU5_)6fg1h3VO@?YoS7+uBRBaLczktpM!ODNkLwvP-ck^J6(7tfCQthm$nNX1Sy2q#}+ZI8<St&Q(H*rmqU&7jy-=`lJekHUVgsG$Y^756bpo-;9?yLgzc{Ao*FD|Y9u>KYJns)N=0Im!6I_I{dF63Tjar@NK=aZ+VQmCJe#?IA=%*6skNiwGV~1Dm479h#s#V;C>F?D(bV5!BQPYfiInJ-k|+r`UC0hWP@T3LzeJ~-HG1p~!}trBaWEBPl?IOxw2-Zy<6A^ijqGyq-#!6Y2wh}`yg2L1yY~}K;}Bson#o7H!2w0Cnxg3V01uadkgx62EzEKS7NZRtk+OcRj8tQwo8Ta}yLOV*qXa!!VDlfqU3HIdVpa~t)4D#m+4RUpkJ@Q{R(QaQ4xz8H6qUF}Mhfk6cIeu{hmV%#vBQ0DXhSdG7A!;DqQOhF?!NQAFBl})7*DcDkIF0Jw23tH6s5Xt&rL8~%%=pgodQkw9-nV~gn6?IAu=qFDdtg&bf#$(x}wv71~Q&`pi2|qyqGhpb>ERHa-&0>!J$8qH)?Z3D@>~jMRvO>cA<^*d{IXwEkCkUHkCitEdWiYC{ND<0t@Dl4=PMn3V?X<oI2dEg<I>TSZ_E(!p;wooFiBeU5c2r{@)-DOOh$?9Z<wL&AS<nRg!Q?{G9+A4-_CjU&sLFW@rKT3Jf5yXcPS@q}!Uyi(z;mC@9CjCbf0S&eE^(y)%>8#FH};dl4diZ<Fq56eYPlgfDhLB>(5R5<8-|W`RzC9CEW4eLz@b1^JzV*!dekd2j!C&}cdWd9Q$A-TIE=JW@_`DK=e-4ooQLqGYQ0JX4SM7%cA*wBX(1jyPPDzI3bMF*OcX+9g-MbtCFL1~$hORfac6piN}rdEHM<?J8Rny3=1xjXVPZEMWp_nphk}@Q^qi%)rGkI0ow-kUmVF!!Qpl9_`1}hQZnczlat%M8H+=VOv-Srj&t*mQ5=-7E;QTl1!0W?rd#j$L?m}`Hb_?jRD*NtO4&O=DIR4ZIQ7p?3%4r=5Nadqht!chT<sQqPn)2nV+}eKb0@tUvGgIhTQAeAAF9_`TcKumTul}ZS80H`+FF+Fzj95_-=DEOB~l?kFC4=!Z_&$Z1u0t`h7ctaqhW)JGa(iTwln?cg%&X>(nHWHW+b#?fqLK79~X9GRMfBXU@yIcS~PucjrFBkpeotNt#q;hPITl!D}<mB)`f%WtaHRy{&4}d+WD0zNw7OqjMFb<%xYY=9|^+L1oyA^{cjYy{U?mkPVD_w7H>+(e>DH{~4JJV%)FGa#<d`Wp4WMkYVO8c9)RlMJF+_BgC3Df_;{+*LS_4d$8)p(J#+216^1Anz3swuFUd}xjAfa*@DhrlCqf=V?c1&Yw9*$+-$!t*HZIGwp{YMU>@c(m>2z~fZTE<EVkSTtMbZ`sMxZsig!m;ZUiO4U0to_l2AuNcf?#)rKI#+#@eYs!9W<gv;_mg;(S}SCdT5lxnqC-w|ADky}uUt7)BWTAG-5j*lTS}C&t(`F{=4wR0hKKCwYC+xryE0P^#E$PN?w9^<M_NE;59HypZn8`hGL>YDm(YD;kYHu;-M;&1q5%Ij7n|Nv3H!jy#2vQoAg4SyyDD2&r7xHFY?gP6{6+Msa4xiU+!y!C=MIIuheVY_bmxsmcuLM@K*C^hBCYwApAZF6f{I2}ZchIieO75ho;S;_6^D)5^s3)9)A&aynX)!1QRC0wP2q_INR(5Rd1>GfmDM3gm(hrjB_r7Sic>RWAIs&t$$^LLyBp#$K410CjZecQzMnq|J_o^m&G&2qZBNlDVOyd5n-mQV5&#Bf?H7i-2k^k7tVLTyZ5?iJ}sk6Oaj2@lb6Si*)ML87W3X2n`KYnZ6gTgi$4(NLrp3^LI}6-p2W!HLc~8DN!tB&IRFUtfPTYl4CIXxEKn{?0BM*%3u2l<dJmhRGlh}O%d~8)W<YUPez1oM3+(ux>RGsS<#P0iCI$8K}Ri<q|pZ+stHBOH0KIqN@;LD`OK+|;;0A{XrO^KF*H>KAL-)4iljjZ8B7fj$q5#kB`hCL$%k>~WFKk(4i=glnyJx|i8T%=6v8_@cyMrBoO=_52N4}K8~~!@3ZcR6DYqpPFVQy=wu^HANg1Qde^0Jdm(aPld>`HUd2E)<(UQTh&q>$sU17&}b}uS)j=YYgTj>4XLd{@{v>x!lv0-`8uu<Xx;cnS0;X`NVwwL?e`+E>N*K*w*)c88ab<ss$W^VcL!GEhVdb@LyKep?2S4Q_`0TV6}77vaOAg&Lwy_t8nUF<03??xHpTi)*1{Z`+3rGqbD<cIoNzV}kTf0l2R{W-Qj=+V;dxl2oMU{Z;i=bBU_(eH|1A#;5AMn0Cs2c0dq3Mqc&ox!Vzj5AH@gN8W)#_(2!0h+7qq7hjU!<Z}TSe<`te>6*&zez;7uQt@mHBa#Cf+#704)<fKeF)S{SX8P_Fn$mRNq~g<+XWPqQ2X#imU4i0L@Y`~Y;(ab?hPZPCmd6YLhM$eE}Tr^>`9;~6fyqj2V_PYxA9h(;efIDMnLp|tY8~TL=urAk@@+AR3lZ^O00nN^TAZjLr7656beOZC@36Gcs@Qj9?wQ2!cth280qi;B601Sp%czdNGvq)Cn$|1HH}oF0c`kS^COy?qCi0kQ_@Tf&Gj@2scMHS8V3b=4FlV-*uz4hn7LvMgn*`@kUb~!<8^#dRdqA=2g1Ae?LOBE0Rs1wmzgWZD<;dd>wRlQ6k)q}oRXA5(ulQN9*!raP&5@#U?6}E5F8vJt`HkCMhX}yppjsKI@jiICXq)t=EN`>D9OacMBSv~L=)FNX6rq5XO5|sHgFbf&X0+H8V9x-QUL&iiOG~iv_HDfkfEQ#W!`tSWJx)(F-UDW`Dq-c6Dq)915GBwm`rapY(xl)O4CDO8liQ6nK6wS%&l`HnV6V(M$hdDMdHU8^GNF?WgZT7JRnBRi6agX3TjfB&aK6uNmFQqSZAZT5b@}*iM`NhQfNLj092q0nyHDV0c=rxEQ+Enyg9VZNn~Q_2)4=!z+_^R0h|jWQ>3}g=kulrOGd_j>-@4`OSk>pxpWHU_QoYa!XiLQiUt9>96i2+5W*LwL;mL9=gm+)=i<wM{;p;7{`$Mb>osI7jtwEZ9-niN;X@f)>TYw(b&)$RW`zrfuiF=&JvMx)4c%*Ymi-;wJqe+E7=N3egWi_!i@yvGAwFO>Bc1n}+x?5H3m3xw7@B3M6d7728UX+x0T56ClRy9%7>`Fp0&zSVk7ijWM?bW|M$$+Sg@{6Sm^2K^a3ljnjD!pWj(|Z7q(<8m6M57_ON|j?zkz(hy)IN=HF%SofUZlf0B1|d@`tID(~6L5D%b)6vaOk*xOpOA<=D4RM_IzF3qaot)KU%{)G&P{U6iC|4=Z>R)`=xBv6ZL52XVWM1&xeUvU&pnXa!h^5ag<(zzy^HnJ^P_Q~VuG!$=`9E=$sslAV#*LbBwi5Vp~4hueZ+b1?M$$>Tv8tM#krNF2g#a>?(s(>JD!jzC)!9fwgA@)}tOwMfbjW77a{g8$KvD<nn+E8+e7`iem78O+CyC(wh7WwZLZjiCcbXuLLpe~tslttbp<;D^I7@*4zUt!!#XCaw(d7*t{5FwGhIO`T~Mmn$UI*LQ7T$0vkdq7Z<-myiM+6Q?TK-$-c5!%KJpvk`Ytp%0``!@DLhq%~TC>J)EKGIq~c$!-(=Iw3>Js(bYQPG9e*A^uri?yg{2y1!2$1{r{wi@eO!4Pcwc9aD^%k#KF=QvIs`A||XK!Jn%sAq$o^%Bk(6#xR>?;DH!Xm&L{lfSsaG(%8$mOq&G3FtMW=CMZvzY2|h{CWwkVOUZ-jHHk-fB#;3n^;zp$KY#*3`?|@FamNN7^c%-Th&OjK4=C;nW>XzivrI<y91jAqjH>Y7Evp2K?imJ<nIPDJ{C@ogLw#Dm!{+e%^p>OfqDAf{PNp>3hAGSJi{1#i<u1P09$k!o%;jvM+E+zUiA^!0g<cuQidE6T%i?b8;bP2C_G(eWvIP@vjy%Gs_Ccf`Gv1`*HoZ6=I;rHk11+j7Dt-zVEk->VvE^uj0$VZERPh~`{ISt=bz%%cVDfm;(icER9E?0MG}@n^AK&cpGG7qnc~3S^9Q`!WorWZ;n%b~X;Tq^eQ`Dgh$wn029)pAQ->7l#(<Vibc)Kmj{UD3uzWQcRXJ&N63pf6t6sW;R1spH)k&;=1joI}~3B|}lkBcB<>Qrtpxrq16Mbc?@JQ_>TYk)Onfux0H!S~J1sm<O!E9=0fZC|0%`r$r+v6%f}c7kr;PtTraMS%#t+a+WV^dG;0s6ekFQ4A&QaG*u!L$+|NPvES6&O#Ho5Q)aD(tY*34)syT_G{AeQ+1`0<wPZFzjT^2b1rTPlP{Y(G~xI%1=T=|%!S_mAsY&KhTsODQHLjA4|EV3?%QIII>^rpiujgFwq9)tt?B~ZD`voTuoueFzxTX+dvdfLRaqOq2Y0X<NTJVgE2Ye50YKHFN}pF}S*}V39gopy8|$N%o%D@A;GP26v46e3VQI6o+0JFO9<hUTbN&L*`F23US?94LIp=2{{9gNKVr?7zhrVJk*mSJG#eo~$PZ;neiq>gz`5n{a*Xp$VM+|P-=bI@8D%uhI2?lyRS^;Q=b7SHynl-v<f}0u&g#0TJ8t8sugea-<?AVCLmSQ;8A3QQ(kW}<dM5xGwZ@ESzP>1@<4oC#taTtS6Po<jUGyOy_5)N>2+CX@@EARUs8Wa_~Qw)r3LMI_78*~^LKmN)Q=00SU3fiwznndeQ^V_-+U(o1&@56ySMu`a-FLTpkXo`_wD~Upy{`Rq|njz(A_=iP(?}^puF)#@QSeD0=u%r8>Vv*i+rVJetux|>2>{k(e`-o){{V8u$F?_m-i|DYZ5QT`Q@5-R4>^59-O`0@3BW))Q)25eHdnL7Ht$3j?!?P^LWId}7VU0{jkq7A;+&0peXN{hM@bM;gKlZv%8TlV0OS4Ky%ismP`HzrS+6NxmqX_j;Cy6AWbPThG{-zV2lFmvJY<{=$aE<LPs|Ofnq?<!HFA<vg;TVF6;s5fEtLX_eoBA5(k`;_b=_T3~hI8`{$`0XOk92HZEi#4N8sw{VLB$hoKNR9=EVui#3P)`K`#lKTeYQQX(pk6`Kz)NkX77Y{uIW<kK2~Re11nVVX%G^4zf3sH`EvMNW$==c)1#(xR5dJqVJNt~w0>=;x5xq~`2rA5w5PWJiZ6~ms1evLAPkx3R4_GJ0*%qa_<BH(F<mF8p9kdFN@hb0Wzgg=>8Jb?5*j(|9*M$xUYjnSo6}hm;#!#s(&Znup`j}nc^n}3Gn+(Zrj{aJ503vIo<tK=m4r9uK#(lu`ic2owp-;PeyiD0#E$so_SYYzCRjp`Ev<-+A+{eczCh@MT5fk9J|5!Ft2LZ#I62_0YtaHkGv(j8Dr=jeW3#A}nb#JVe4nTw(RenY@sSLhD3fP-NENE+JEe_OwPEvbX7=HJ#SFax3)(lftH)hRWdf{LvU(i=bQL2}udUPA$dw_Qx8^`;=FHxSLh<hFt|3z^6~^h?n!4c;xKau;7JX`xG54^&yy_G*+Hh*ZlXn3BO}d>8xT=rxqph$-U)~+Dpf2R<5@~3u5V@)(`_9EZ0!^GiFbX@#1l&Zv=MgmVg~?SJclHBYtKoVciHS2>EW~3E6*kdW%j5`0UKPH`Q4ziR2Vg?>_~IRbGK9N|#OkgFHH||SRP5Ix>zZ7bX;-y>VX>dRY<N{midWfV9<RE}GZ5gmIlH@w8Ay#(Cl#`Xnx6&wUPb0tG5GAvQ)loW;5&*}%?%l1?w4=&iR;&}CN-vaDLhx@okV$B2s>3%*zh!6a+d3soYMo{p0g39N$uy%>)+IBMUV9*e416Gq?JCPS4%vXe;tXY0cj2`8)-fbK00i7Z6eQ4j5`*gJM^~Q)hq#+$ztGL9!R9?BIIdD_vib0P4NY5FSeN|t}!lNVW#C@ZUJfzfqEVVPbV(|hL0`x3jdq6g))5;_8XB5^EFrrXz6vZ!|Qy1jp9+6Kq&|XF8GCCflSEOlDedelLv7~L5@cSLJ2Ptu@HY#&OT9srLKz3LW-6HVf-XLC+UmD`RhoL6{e1yK2)}=vb-cD#Q!)Qgh$>cXr^(}@75}@FiPt$g-c<mOPLh9#zXY%Q7O!I<@SqD^MDsrwF82NFl;y1PY;L-X(j6z!LEH$GHq69U<DMJ!R2CV;rd_1L#CjfE!5m+@y!9~fRCoXCpFrS^Wz)mh`GL*!RgyvnPDac&K-)Glr;WE!sIg?{8_QV(4`U=&k3AnxmWu$lx9O}&@0ya^fgajkij&g6Z|ll#Z*)?LJ#L4wuN46D|e95zm48THQM7y98!_C(!7vz3?H6lR1VMu(7v~>MdXw+)jUK#D?jlST!cX-<f<0*m2~Bc>1s#QYu~!~Zb+Dxvt;<m#=0NZ$}9r0Cy=T2<N$P2!xY|2TzM0X+uM=xYCC*?llT_d-Tu5l==w**3B^sn9V!;XdWLSq<h*PG498y_5wip9YY{8)leOg^E9>K;Am^zz*12%7Lt(7qEDhg83B^xntss&!Te2|spph1YE9bJdqSvYv;Ubuj*RV!d^jI1BAFsV4iE8@Yam?&7psb?P(az(HYtHui>7(|V^{O2jIE#xi2qGvaSLqPg8p`3gFo0u0tkgPtHf>R9LHI)>wVYS!IqQgM&@*ia&<I_6yz0F$?Pl?PQ?hnSDo5udhjFZ3W*eqFAioOD%F)8<D6YTKNjsN{L$62qB40CGcx^XRuDn24M+{ZhCoc*dDX;o5?2PO<TtTfzaF${Is&p`~XOG~J@albqO*UBzS>iPRGU517Akfu<)r~7ufPULc($Al}kviwkgD!2XcuNfDUYREmoQ*)`R2s^@z>1g)^Cbb}pQ)=73Azg5^IUd+x@-7?)40xi#G_|YTx+?wnSQjEZg-70E<HKjSY_?XK}BlD;3SL1K;G5fyolY{h>5$S{DR&Wulg#}(Q^PQ06iu$@J%J<91sI0<UCbhjgWTRL?SmP0le3b?GfU{KiE0FoE5veq~0%n@5-rbihgiu?M56!{(Y!gfW<I-zj8r0R{vFJ9nSsO(&#X3$Hfb|&Rc8-SXa^|91D9C+ONZ|#m!4;MAEJ!{Xzegn%AqpkMfGF&7>bx1$0aU<QK6>RT)9^cvO9ZS!R|F9?uF>a3CglxVt)J&jn7h_m4;aGhFlgrsds~0ra}ngm$NQC@XpElj_VOkEg?JOc@Me@B4wKU;p#s?3OX~#3G7H)IaquA#vzwZ6O$`ZGO$X)r{;$UjEwnz7R>eA&XFE@eG0xT$KW(oOc<4dleZh&v9B}reNwiy4?I~V8!Qj)2F-7t@*C0%Sx2(jZJ8r44{EYgaOg(Am59`M(a&%H(i2uiS0sE>Ch+^*X#LQ?<o+sd9IC}jy;-e+JOeqRnO-AUzk7f=*QNi)<#mY)JIPFFqFtNO|r$Zq^?5PD!NBJih>mEDm&2Hbcb6Y1MHT{SLWUDW|HS)pSTqDSC&=no(@zGd|$j|V_|WBRETo5_PS$7zmlC6h}$@pfE!JoWYo#^BWeT=xHadPQ#ogk&Adia?vf8Z{D&&Qv*#y!y&w}K42~seR-9`2eyMTJ(`d$_pGvH^Rgt+mHf$_>%=H)38n373S4(CKnp1$npYQev`T+oP9cpoQ%c8okWS0?`P^yS^l>|_!45CZ}Eu>{Dm?mAXi?smU;22}-MM6&xUJ&*@elkLyw=C{6;*p+oV5^fOX_YMaGw*cvL2CU#+m_ehHh=`JFs~;&<fZ07_x)+5kvDU4p@(^{<zR<eQs;0-Y}ltb41bIAE}I>0LY6qU8#tyvuG}N@=%$ndPUqjFBgEL}2%b@M(OF4P?PZ!i4wCChw1IpKALGexm1c-Ozn;C$@(#vyb4qACva~TdOJUH>&abgZ1J1kGK85E;@}!ZdxG%y%mKa)>K!09h1Ysw?XFGfwe-p-yM_H&1*{fgXhvu=V;fUFnzy60X&>aQv0$(ZkBi&gcbV^rjOm?_=lkqrDtGYn>gXL;&20KK@cOU33=g4HCU8G)o!CibXGkKyUSmdE|SP0=lxl)vwTiUd7O3-7^Ys2HOXqhUQXpLDNsd`SIr;%r?hyr*lod^_<?0Rw0P6%jlS#@X%fh~5DQ7jCs4U&3JoGO%}E#G%sQy3dX-eIi9Vvv5d7?V?`(jI~+>bBeD!E1aZLO9PHE+4hn65X?&tq)u^Cr$x5mo-m2;K$cMEl-QVAf4*TAeVU_PV4BWv9%Hp8RjSf*Bjt%xSnLsR3L3t-Q0QvB6K;J<#+s*^i1BrDd@j6%#^P@tZLzCOU4Ol4n8#iR2&t|BMV<KJy5Mq-Sc3A^3?QY(1+b>)1<?^^>HX9;-v~Av@R-EK?2Ye@zfo40Ub%VXmH}l+aDvSRpg1cam^cuP72KOVtuWs2Ldo-*v%}BN6Y}aIFpiiOLd&FuFBxm+f7K;xU^WE{Sx}dlTHBPm$kvw;+p&eH7Y4+Odv3iw@xd=d|cuOg-8`Pg{tDg8&XSV)Sy{10XM^_Njc=fkVXs6)S?{O%pP!55=L{S^7cYsEx^l5C(6(1P%3@M8&q}dCaVB0Q$?67@<MNsKuY7r56GwWDv(^QaYrhMBDk5>oRb;J+uxLf!G6_9e{k1iU;am#wUI$K@-a1poDX8Ma)6MOEz>H)z+TS8#?VU~l5$=M9)<*2h=};?r{)rIZt}Y~dGnZM0l$2_34u|MaV8d^)fL7`;2aEUae53#MAy&}F;5T;7^|ABVdZt-R0@MdgvTqNcB7#|_ukkl62up-k6Ga=YeL_!zVV}9|DE|Eb2t;oWTZm?Y)??p<M6Kv&#Q<}Ibn*nAC6U%r~AzmX&wHQo`!oWK4D&6+)a|{b<<*S*iadxs`zDvEGAEg%nnNF;E`b>*1seJ;pCVl|A4R>her(qNH+8UZ+9e>A)`Rb32+a&>g4k&{wh=G1@?<WOJ#xfK_R7)hY$#C9(Z8&Ri=L0LOkoj{9Vi>o)`a1XmVl>@j=hRq5=`*yJGY41FM>Ser-qVG7*=6^xJu);L1+y9cXmj3R#GyRntYfhC|?J6QqMMreTM$+O`0i%;b=b7)YduBP>Z`<{LzFsY4L`dF$bp22LhC=4nBFAKcTVDqUUf$chHHb@A~?=>zu?nLKnRyh!Kw9EUrQVA+2{2NPn3$$AsHU2K1jC$a?rBXmLSkOcL?U1yM=tMcQP`=;2$&vyhoXI|3SWNa}~lBo*j;;Gno=8qPR+lJQRT#9b@HYfq-pJVX=O-60p7nC7nO5JA+iBx;JC8gb$ompF~I$F*_<f=Z^%P@Gc$jIR#+UcpaLJedW+a<!)Nu_(X6(iohNZOZHvqC{@WR_Lo0kACf5UX=5fN9KECC}!R-b)JT0|Oi9<?A!rIk5?~*qozAsSI1c&wlr7r4gT-9dvvb8)Zjkfgyp&3cyO^)0_N^Z~17E>Hme!5MISe^>4jeQnN<{3jyROAGoEGfz>L%k9S?w%*e^tT$9HeX25$QX};g&qd6!Ybpy?Mlh<<!GiV~Z&-$;Xr#CY&fu{gEbYOSWIpE5?koiyE2`pVw0wqB>K1=08H6|brl1$2h!uqLhP_`|I;*LT|6C)a4!|Mduvgr3C;oo0OVM1fV;ZCzPoJ7;46uib)cfDPlkQwWa%Rs?ZlI}?}fHm3O0M+r1LH__0Q8Mu9pqMU$(Mx|uJVln>N<k@A4IEg~Fw{nlPFmk=9~b|}`#=}NL44_bIZKV*%?|{F01iDWzzuZ(*l*8(UW0M&6$g}BhtUur+&Y0S0n0jFIm2Cm*ye0OGzheBRX4l;i2jV(9H&TdL^G<2jTBK{(uIufa@7@gm3Qs}87Hqqgwchi3m%=?#s+gOzN_ugJR{)nz-w8q1(=bv&*3wWsrmnjr5y+5oP{frU9Owx7<#ieUSdi`{!5ulXEWo5Ic9R{8BjIpLAM6JSalhbNs+uy0FoYoTzLyrE3Ukxw6y@sAuZF&{Equ6;?}`mBvmqz`RlxI&{h}!JZKJ49s+2$lZB4k2K}x=nDBL%S`G%$?|t`(36S0jw>u;$7;$GahmRF4c&#Q6R7@hm@xZBXFzj<LX?B90H=gGD1D8Y6Ji!wEml085VHMVsnbEWvW$(<_N0yz*R)Figq;;RjTbptFoK>!hb(21TWR{^$!Y;!w5zU8m``hC4Y|l}tM^beD2S*Y)6~9;7PxU78)^WB%4WVH+CEUlSHWH^Uv#V-nclnD)>n6Lks{=U4khvygJ`yWIU$J`MfPCgAz=|PbV%v(ut(wf|uAI-H`OfT7R!cMx@QRMm=<gmi(?h6UCVC6RM+276&6HGPc+7uH(MzbR^F6R+0=jtW1+&WwgqjEL33`YI64D~JqT}|mLAwqqxh38%ME0+8RNrqMH}8KT-Ga1BOv@gh_S>FpKheKeQsYaN?4JQ#h%Xx9-~duk>4;=S($w)8)0Wu+GJYg4Pnt^>)uK!{ZR&j+u4bgz3H^X0o1+ehwNxpUywFkL!v<fzQ`f8t#6yh`Hv+P0nN0IT**GOSPqchEF1Qw%#P~@`u`svSeaLCkl;s!=-I{UEjB%qq9O<dTfc-+LVn$rq)wKzZNSDfj>;p{kwMfviX#8aEi^7Dng2WDb&4WW3){dw-BUz!%MB;a1<ZW_ElrA@7+a0my#0KzWcIw@8Gv%$B-O}#*`15=qES43Sv@_Gmk7InMsN7eg;Hp`0#lpsfn|NY%c4tSBzSYz34z|r`g>aB@d$+W_lg<R2B~m-WgT0Z18~Y{%>i{;6=xZ>84m{G<5kewpjaa!UTI18U{`$pYG_d9YU`Hl#&4}1y#><1cX*=G<m!xB?7L~R`$(V1jzI>K%h5~t=>gPClY?R*#k}pI%XKZw6lX^x&FF=YuwRG{dr^)n9!!b9FMorlW>|dS674&4HL4h<#$Xg{gv7si*X@pv>aO$!$A;K$?2PZ`Um2$V_8w4}Y^Dm!z=++W$P<BnDTTCe;pHcwSX;wE*4SFz^FF#MB){U!v0}RogYE<JI8g#J$L+w4IL+~@#fliimRL_FPUIM%`u#;mpAbMD`ozTs21khzB9h>KwnbC@`a~9-|Sg#V~OpFAH;Jm2>Z5D`Bf{5O8cPOKW%k?AqE&n^#xCSXU^GQSSHx0)WrTI31i;()M2SPsP;K~9na>7JbkeA;;<W`k<QJp(ERsk(3Z*Xv<-#Hddpu}qO@=C<HyFtN?S)3}UTfWhsV4g&3o^;S15jmPTO8MMu^W@&sDxdcbY_~7$-JGG&1`4kkJoCeaynj^9lK}~5mdC--EG6+aD7F*)9q!12;-4glaCapwS!$b-?opCzLNq!IGOG5-_F=Wq9W7#_4v4M)136hnpqRUP@9q)yLvYM%Uz-XDivEhFI*TAHFN4_knT^d$9?QUwlnkwl{zS3Af09$mt1+=3Q0vqj8p^((HB2HBV3d@rFqg!;2W6$K{3bJl{xmHXT2x!Y_oS<Zs)82Yc%memxU3J0EjM#XGIe_(5IAGfp5{QaHq8R$Kx?9rVz%@pTqS8(@fl4C$Vs!kOpJa3RSkY_8q39QXgly9M;Odz2n}^IIG^btgL`lLYqU^Kq;l-^Prerz8=+q_=DbD<j%lP=H?*V>G!`NluUsb9?H~ni)#QI5ZCReKTTEuC53p$d1F|1-qdLw{9Ogt3r{W_fLv%+0++4DUXBtD<&K&vJRp-~n?00HG9#p>n(ofC}LK%dHy_TTdh94zFPgh8WmfQmFq4^6g*MBt~Hk_4N0<FZJ0v0F)v&WifmW}p2Aa1P@=&LkkVf>75lWY6xB4l8khA*q7sUI1G7<d(6ok>`^d>r&cWymX(J!@da(SY%k91Ss3dfPay=c?2voLuYs$v_iCv8PX;LA2#+JS!nzf8g_llw!dDe^B<t0YR>i9Xk)(dC)l?X*{N^hXuEc-TMHGI^V2O03WImAWzI&CI^Y4bTttSqxEbzHV*a6Vt+1?t?4H?fWVyT%EMCv7l>^RDwgqt!;cNH);?ZyWOO_J1@jd0KUj_oO}!)~){|_~P<gGD2Phe7q%GKfRxi3<c|~Nd24>No)DP7%Zfd*NjG%@x(M?sX4nFv{+pm&fE;L7x<?K4)4+dLS<!+)OIVF5DAj~D7>GUV!xfoU$f-3}fu2P`ki08)}Vm^w1+h))MKa+r|i@j`u3^Fz!QM_7slz=)z(gMh-C67)n<Dr3M-*arrlR2`}OCgq+ovR$F#vq&7xt+A*B)Ri_XDDM1pW=rr0Cbz?rV`b~x9Y6l6(WYtcgGZLOADX?1@b4Hp(ba)@g-t?cKy_<YVAi^jyl=WC}B2d$=aLQpM>ne<rKfmT+e($rr)}Q;QFp@^a0Q?z)uXw1d|+=XlAgyQjq%C?<X%CKjuLDxWH`yjsLcD06ma|Yy{+e_4gT3YDOeAA2LPhu$Jg;f9F@KP<1M-VydKcqHECHGq=;A0Zi|$mSK|G@aW*Y*&cf?3FbyRH(fkF`q^>4-95bDnOr8ukyDT8n-6TFfW`HKoOTIH85P<~_pCES2}Kf#QSRanQu>&9iUN~~e|(cHt*Nd|b108eQin}Mxlnps<*Nx=Sm_O(%4MFdb<mldu`%i)CYblIMx4+g<h2x|ZW1KkhUO|98(z#A*a0;OaKMR9e~oAXao8b(6OOede5;^I<U~?3v9uv7ye{l&>-!|agBc0P7WL1RH3^owRQ=pv2Ldh6_hLxpo_}&yksm%ejcsl4T&3v&IAn0rLZAnb58?)4M(BO%Z)<PwA>eW!((~tGT7;aE&^N)dgCt?l!@puXI_;90qeJ!{_<QXaW4&Q@@T`K7Dfn83{&jc$sb6~V<%m7tAG1B*G~4A2o)!59B=T%%H4LeVSbouln_{eev0MnL0C?oitJ=6{g>(kOoY4QJQtN{GsYtE!Q9uQjVGoujcU_RDb~<v6Qy|Iv4bSxKV!bwH_DVN6nV&Fd>^b-X(NQL;R4XL#+HTCKZqO8&Rs86Ym`}QZ3Uwoz)BdlHJlmWFDf;D?9)hii+lKjpm&F@;X%TqHb+<{TJo1Y(Ct@C)V=OZ77m86@>Qbqy<LD0+-+K0Q27O#1Kq5wqYkeyM6k?jt>_f=e+GC-!%pxd2EIz_eXFI+vq@z|AQHJ!=!mCsFH<5soFLo!L`NP3fnY+;sp!%2qP=Da7>-@W*uN`H3tdO*}*TmXr@)XnjbH-mgF{3__G&$h6mqW7xU5Z&4%MrJ}{1LzFp%pe_>Yb5IGjVjlj8xbhWRbW*5Et3qX55m+hY2zrd<Unvv0*?Rq@xTbh-!Kj{ix2_&dFvo7(kCk38=V7MpmB+pM>1_o_0yDHa1g7*ajfC93TNpjAG+q`1ZS+oD8T>k?S_EB`J(Ikg@>!H$T96@f7ILdltnFZL0wWkO;H7<USX<P3SG+p1{UXrY6vXy=~7zu``j%5Y`h(^g(ZBP${rA%wmRPE__)mXN3vZ!lOxGQ>d6sLYvAC+DF1Lusi`elT_xQL%|7Tx#{h@@F7fZ>x2~^M6kuGS{|{`E8QjZoL0I%QINi2n;*^7jBnr%^<s%V@CP*y`y$|>^4!RJ=Sz^mGG2jUx0i|(pDFV(UP_E;5^=&_w-sf-p3{HK5a}W(YMA@3%E|opHkpgJUr*lBY!t~r;^l}$9^}*Hy9)`(_<Y)_PMB>~MRKqZ^1sQqwE~T==oUieh{Rytd+;O(yBU4|Gv4<iG(p}e-%h)^!92B-Ez7|X$!=+Hw~%soJ8NGBjtS%T@-!Rvo{Kn7nF=g?wh~L|9O^;l%|*d>gsX)B1HR2SHE!`zw~O*nc@Ao`w>!?hU+w~>?R_Z92tsIqF__%Ru8R3_sDvAXPPF<!G)eV8Xti~lec4n@k8nAu)+(U_A>p7qk49TfvD-NYZ6D#mu#5T=ef?iDDNe0s=~n+`=nz@+k_$uvU^wWp?k3D;#X~BCyPbA$ov$!uz&4gmn+l!|v=Q$)g6{v85}pYFR~QN5FfCqZt20H)JU*&<;QI#&-4|$lm1ljD`9(P59gH3U+ZKF9bY4=P`0Vk^-|aUX2)x1*jO}1y6?B-C@Li4)>+{KK<J0NxbMu`<loMBG_KP79l}FnGLGd6{1G9rf&2`5Q5`daB>ljV;gFvD(loPL_5(`7cl9?ll88R58pC(~UAFx+OMXSr20%my#8KJDYWlA6utFS*nh!*8}F8Dn}f-XA4u+gZm2U&GP{q?Ih$X|7=@gjzn3YYkC<-=8`<sP>eG$Zv{t_UC%2YWZ?lXC}pEC#9P<&)e089hD&FN4f+8hhk%Ol^Ra5!wLS&3C2Z(|_Eqw0K0=PFO~k4flkK*#EQzH8o-Vk!PHtFe#*P`kwY<qAwEzh82BKs0Gn53awJl-{^DHni6~UG@a-X!G6K%DJ<hBFi%0$Kjd$&vhvsg)wsjGdNGl`<Vpp4#tb8R<DXyx`Z3q*7|gDP374-skvLkmGolk;Ydl^G<E}Ig!h?;%nM8bX;b#2ez$w3z0RWBi5i%eFKRClp!mQsad1?qn9??=}AaB4{_dk$arWJxe%ewQk-d>gzyvk4;YIH`=#6KMNi5P@RZ!~fDFfnTE$Etb>ZllxujX`A&6#cQ>X6L_(u=s!RyucYX;#<QVMehKS4!CUgQy$GsdlXy}QU~y(#N}<JZrub^NaT8N&QP;_#irdxH!7TvSuG2PmBS)@5V245G|*wb|1PCmFbvwaAWc2%A$$K|hznbeBJS#NMfD4`0D>5zDELtG?7>@9$-QvyqNjs84>TpzDABcc$B)ip(3mw$h$ndT@>)XtSpnR#fcH`|-=>TK;3$zvBU$zeC+|avJ_DPJ$-DOxhBLCQ)Y5a3WtI|Od&NHv17o|uxfNeD9fr7-+TU-fv93<Oq5kV}!ojE1$0c}MPWr%{Jdl@ZLN5r)MJ}>A*@^K+8vkku3g68L=V6TydZ{MU6OZjjJzswsdIrcbU&U)U;gmz`V_)>2bZ|XhPe6=xI>kVfETJ$fr}--!({rFY(kV4Avbz69D(#U`u`Fu49f#&9F>r=zI_Ovrs{?Dw6??0ney(%z2WSj;6lVcA?HqO}saog2!<VS~KvN;?@&Ch6;P+4Ojj5&-Js~O;M{}~LlAd|O3+si)qMSA^)U;t_x8MeOvf($t7FZq01~@WTKf7*|9SFjI>VvIehxZp&JrNNdZ{W3_Gf5UCXqg-lZ!0iooPzlPKNsAIc2$bE3K0FJgkD%uE_T7X{pFt1zXA&P4ssXMa!|>9&XC+!1kKRmwtp)a913(|M^qyhnkXeNvKba$X0*R*^$n_UVL$z8at<G|cU?8CW<gD%x+DCfE^d)SmfcP=Gq`;KPc%wzjbpdJkgoTb37$wue!}MX1Io4rPn}*aR=h#hCJWY%^kwOVh_})HMH&YKT-r8+c~UXF>Y1f5u1WHQ^@?-gp$I}@P3?F)#l)6x=w|0<4V1%h)^9<ow{G^<W=%RNp<FR6G-ZgY9}K+30xJ(E)zvb_ZJZOO0eBghencDup3OM(s*$v9@uk>{!HX#z_e4{5PbBbJs>4BHs#2=*HXd5J_70KEpxskiNd`Js&fMj?fN2U#?XoDd1C}<3##sYm&I3%aT;m3-@A48LzGfMlk--lehpZ8*FQ}!oz`?QniKmvZ(y%83Muo2yO^k5(1zjW4nK^M?_ZMw$Cn{Hw<dWdpZr&tCsR*J5-%b%2rEst5Trgq$aJvh)i)R}d6{Pe33Px{*=%JM)UlmC~+8uh1Ku{V9p_ZVz@QqvM#Y5mApJ;wX-JwFzt|Y}koY{ZhX3c!vVN*}YjN#hqL>|!9gMcod`*5fCm$EEd0x?U%O@zV$e1hg_#*L;3cDz}5;-Yb8@O*1EaXv3t85E*u$4Wpks3#<PzzhOXk)WoYqlBqI08x@EfM*!)R4s>;F8J7Sk3KpOF0Gf?6xBcDPqdsG(7n&R5n9hoT}t0H#%f;cLUPr+#qa38xYoEiv1_C6xDqOqHys|I7mMDRS=bP0-!8t16$I2)|MrbQV$&j@ERMXWgBg89d%mlMLmg2VW=!vgj+Tu}whHaTN5IG|Btr$_v`vR(Oa>8W86_^m%*_$O;2!$S&|^#t(9qU-U16Qi*IH0MozBEpdH9tpb}RnIR%@b0V@~N;p3p;CSIS7>a-$CeZ?GQ=<Z~7N2Qp&OPEW}agJ16@00adMqv__5y!Q?Hc-Al`uo-QG*{k*uYgG7Qw1ea}Z2ni7y%6Yhc|5>;0SLT^x7%1$+FG)~gS#I-yet6QBp;bPfjhJli~8vRjuQ~i0P^oCW{iC{7UfBS+sZ3ZujO9Ok#Apq!%O5;uG^#xEw@#y{dgV_jRz{AwO0xp?XQO9ZQJ!Vo;j;+crS{k_0k{BgAy!hk|Co~o|(#O5b>jHXVi$Q3`ZZ+OoT~jZQ}yx!*6v$;LOz|&+lZeo}{$VUn0;^yJO!(eURAXH9U}-p5K1XmU-+vmn!^dl-#%+1Km;bHFC*$w0vCS`F{TYl6dBK2vsk4QCe;w<TIgYE55zpfG!|de0t#M5qoO#33NL5<2*6hQRF(><SWacFbZ_Knh+y|K;4;i6TuNIuHr3jrJ2+hYJUNL1BiCf<j{E`o(av1jyfTNr2q95O#;D2*05p@(&j<?i=3l{&LhaZBc@`PHU2EJnDGt3^ISNf#7dT!e0HM}xMvk({sH$zfou#fCPnq`K?*bXJA48Y3NY*t>2%{~zq^D|Ar!pmDH<i0TDc-lLhv{3QYrxQuod<JOJIf779mdA3Vpi!#e+jVpUbYMvhEJn*?G$z(LCZcsWTQ*GE-1tv)74#ag7=ax-cX(jM;g<4B&!hgj-^?Z<j&>Ziv3X#>X`|Vv$;6sR!FVN-}o}eKd792%b-?ooFp}DQnN*l<8;nv(Xo69e$TVQ2PECq?#jWfnPQLoJ3?ak81-a&yVU%=6>nYG1NwW475B1@xb%AsRD}xCU!B$uA*kkvk%D$x#@&G?DPVbl&g;+O<@jQ+GwK^bi9&XUl+V?M`1~4DNm~>ydUuG6VzUm`QuxL<(bPe?S4k4e$dMM^@ChJ%jyR)bnw<Dw<@S7WYWKkSmOoJcdVZSr1&4ZWOY<jY6n&bgecz7f^0M+Hv6T_OdcMPqEld76aNA{Ki<@VKx^Ido}VR)v6oR>@&gIn&dHXGM~2Y^V?&K5O|ddUR?27bfCE^1lu@0Jq0(kTKDT5nG!^=pLqbNIWptk7wkiiz4&Mgu^e?`ZNl6rPeUl6j>zzjw7dE!?g2P#?D`qFAULh&#C>1upQdq`406l>AS1k;*m<K8<kKlT{?1n#8;2RO9W>vneEgYTBvaM5-_H-fG*6c0CsH|r3Dm-x!+k>6M>iCxzxY4x+Ur~Y0qmX~7&psu;17aq8HHEeCu{$88Y)}uE5SQ@YDhWq3t$1OM42MNzPj}@w8?QSMmi_(7lSvhQK;$Sx12LegrgaKE-bfQ3dC2b?bV4xK)36h}4P6+VAw7DXRr<)6b@D|Hh=4y~Du7Exa_?bVs<fEA@g7%%=ItquKcvVjQE^ND9p@n0U9cSvKO>8UN7iS<cw|LVOTmZg<$KLcT(cwb?*??W-PDGIxcbx#Emi}zR;m-Y;g_u?|6js-Qy2C+@{w5V9oM~zix~|`$UxjJyeu^>Vb*mq*36u;1jSmApbMAmj@-?k!D|5pBGM70cI4b}3nR6{mty;R%$M)ZIW67Rur{lnMJ8i;Kyo{wbK8bblr`pJb_zJf4(+mv&peO@bmUn}3AFNbaU=lSft;{AzYr(Fp%2^60`g{jl9t(u?Q~<^?@Qc2UBiD|A3kgWWg}rc5(c$ZJUDun%!Bo!=g-1u4#`ektdfj~{LcI*yPgxDLx21hl$_2j$>Bfj)<iU==-d308PBmPilY;WtR)PB7Fs3mA-GuHlM*k~sm-3#Usq|wry}=7IE$B#Wh9M7uwY%L*=rj17k<BN9Yn%>F{ObvVKCmZF{(Vl#4cI1kLT7*VGP>2))sl}K>KRQCK3y_bVLmUe1EcFL-}~T1y`_q8Xpu;Xhc47R=^olxfM;iTI`KHlFr#@iEnizc%IzcV<h@&+#3saAv12<1=nV^bFE}l@C$6lzk|3u_S(zKJNOL*SJ<=sIDitgr?BeU@otG9#q=DAJ*G%y*pC#1cz#F{>M6<d>Hs!#fu8^ZV}5#2VklJYXTmuoB!A$2RqoqOEP>7KlM{Q<sLo|?qA+9@!gx{UB9p+XYlKdB9a99pxY1#y+$F(b*zp(mWAAe!o%Hipw;N4u!j;N1UH-TY2@5YMRd;(&!?`lZbZ|3TF{9)j)GeK-VQ8i<IC^VDKvzYj57v8`V0&LncQiSPx91zOd1`@eZ#>S|w_#-Xt+%h3VIXoaaUv_#rfJX4JgKTRca>O^&@e<Lt7`9Mbn>9l|27nPO{<#9>P?wD_84e_RlA*P7NH19Cm_Z&-BBXz^MYa3BBDV_xn670G_OT}X+LW7x2A9a(JaVAhRUi3*Z&)su|KgXtDz{n^2PEBN-KWy_mQ?8Wr)+NX;0K&HTy)!@K^=d{)a@*>>hOy^%aHGb&Uv7@lYt#ppOm_S_x~R+rwjXIvv{c{x^xS{AhJ+>JEnh8zsQ73S7!sM}=BiFS!ssz<6Y6sGB5;y&fg_ploz;!K<Wrn3Sr{=z@fUifORYyf{-ndcuanM<_PbM3HrjpOV<FpGyr+PeK`)qdb8VpoCBDk>xplUJm^KQQjXV)0F~KfpafEfSnR6f$Z9I_9=Pjh%Zk7gO8pl%Q34mw7a-LT#iwp+1{s1Im0zVZ~q|d^>FZnC*6Gt<Quept>Y1URvu^r1w7VZXI*rro~4z|On2>gSI$tsn=WLc5al4<n#enU(QTv*cLm`ZS<@1vDc*EK1pIJ|W><JRjTSn>{J@Sw5T8vRx;$r0HQJj>D!KN;^F$r07?0Dkkm*GUEE9&uK9_h}{4Hp@a7JX)`RcHPHXyHwEQaSZ9WS>2fz<E6P9X4aD2wYjV^#Z3urXgYw-X!lK{2CIBFGT_jFj9t7?O_+Kz$JsM-ne^>opm9>&p+2Ot|up=kYAQanN3ALp<_rmB~yW#KO$AXJA>e@mm~VF4%60$e<q%;+tiVmY{CADW;t#(drqU7Svk~pWenv`9}?fyH@FynnLJKu@<_zvI}&3NkLa4B3N_?U2F(aA~7M$1#->S7CFU4gzDA|9DUtN2V<K`UK{7+w}$0}d@0V5jqX_B!W+S{H-zfgj2pTRE&5rb0eUG}$P8+xy`x#9%N<K58wo$Kaq6)sKdnX-`PZmJ<q`q9lUX2_QQ;L!iJKp65oVoTX7OTU+GD8mv8Le5`coyD(S=R@BonTw3gn%~n~h}lTYtkkDz#ydoLyWo$_1kQPy`^kMRw?iy<ev4X3Q<{1=sZ7Zm+yr;ASw_It|*@2Ixr_=9&E?Ja(2dx;iZ5YyoY?4Lygpy^mfjpvX~v^@Cg>OEjN!@oP{DjagS=B`(k&{5`I6^=@y9qGaxMX%y1W7fu5Q5mb*jK%P77MuTw7z|{O!&wCZ83giDGqPVs<?DC2Y+3UyK?d|@HzGhUs1F6uMdw{EE2hq1{JY@{o(Lo@frIkjO;0Y$`E1CL`zxf;k@<7z_harKBeL_E}j$_M%#carPsYVB(RjOkYoMQw{Q<wC*V|9yBJJT}tmeN>?rcV?Ajo>>v+GO{2%9%dx!`=B)-KmNo5gAr%s*i8HC+%ghwku4lm|K7pQioK~Sc%JYjd^ZRFqZXIb8E=xuHOfC6~eZDf$&TxhAK<@e8|qYsjPh64nqOHm?ul`gR7>lIf#~Na3O>91M54FYXQKAm9DIU>=Jink{pYKvX=TjaEqHM;!mzd-FL(M0zB&1FN4UF6Rz9xpu;4PIry^ITExWTgtt~*zuEPma-}{V=VxB+MR&)-V_oVIyX}gLSTG-_fP$2I06e-AWCyV4Z!mEu0<uAQ#Py@%^5T?+Fi|k=9sWG!^-1#A;~i-IJ!O4d6~t{xG)(2$ch^^pOi($MdGG}y9_Jkn&UiFT!ruA8sCwfb`nEH~!`~s-<)S?0{!und9+<MfNK%dOC5;z{@N%va_g*!obN&%+PPU*dxX5pOoZ>NycS=jQZGKX<cn+^!q@7E*bzF`Fd~xg7q721#n-5Kh=I+HeFmH21n8qik4Ks}nT+y*TBUM<T@EPzI%kA*npzGU4WP{K?+TYo)M?2!5K#1Tkd)%m9%~=RqOys!vxyGTkCiu_0Z`7DzXsZ$T2dsUb+)rJ7ABF-|D{Ux?Jx|!=<Fi8VFiyTdmRnM-59@PiUH0p1OJj*M_-)`}aa-BqyOo`a$mvOOL4N*y=X=Fg;L^Oh>GHX`r+S2Nde}>qEA45*td7}dKSf_k+Q-ys-h0pgbk?`Dg~XrE;JRWifI4SSj^v+y^tBva1V=TpWLX7h>cwyBCq~XvA|nB^L=b~u>gX(%2+@x{K#yBTmX>Qjg!;lI*41sCA0|5;pK>laV>95XTkdyOwhoe*Hwof+MW6<N-1`dm-M)i&9n&i{A@kb7v%Wf>yi<!7_&%gSobvYX5Gn}X7#V|>hnF7?ngC=koLYFT(m@k$3umgpokc;<H*6@VeM__CEk2-|NuKuU4W$efi17JBf5-)Abyq2nsZr`kpIdADKx1a7Y{=@`KzB$@b}|brMBXSW`Up1#KKZS}I{_6Y%73wE6^P-(EhM)JTObxAYSN8EeVwV<_*&FV=Is*VsNHGiOtLiNj3K|hV2loXU)B-76%&=SkNO*`>l(2cYgLfrV!&K2*+UnMQ4I&uGs;6ZJQb@m3GIXHlN2vVHP*j(K}XgKY?t5q&|7E%RW`Zt$|{cj9$=bUR$<EP$TdZDH+s*3n&$sU*BU7T<0v7|iW=J5ZQ5{N@XW3FdPE0~$G26{KoRa~Wq^*vDTk-+S)=|n5R9JG(h<XkEA~B(<Ts-9e~UpA2Ap9G0VxhkLjbrm7@2&=?;<p%<z+j+zv86WfN>uF1-v$huj&Gg4aWnm6I9#x09PY9fC7q2<A`De<~i4vjtoWx1VeJf`!=N7YS9vhUiRL5B52>nbRE%rhdRL(1;i~x(9j*m>gnf%E`7fsfb8TT_4cnOg8o@o!2DA8^H-iCP9ZnYBCH;~WfcH52Y2mH)mC7JzFkkgpT*6!6aqpY!~8=r^7xKrrIF%nHg>pw=LB9I5F_AY2P_ELaJi6F*6OBk^7tlT548)jX!4+#7}g9H6O(Ong=hLW!zlH{bKumMw`d2`dp5=q>FfZO>E3!wnewahfsdFLQ`9AxF&iccIu}iapLU>ZM|PQ4SB$Ml-3scQQBF*j4Uqb;Z-OhByWBXMN9xsz2b(Vd%2QePOC_&zEI&taR0&82(9y|mJN8E;n)(yu=UmdEcrH8j`NGBe8o@6n&46@jDyOMZGf}s46P4gR<Jjez7YW+Y7{vvg!a}!2Dl2E8(E5rlzsB57sa<CjbHa(5Ui)(^^-7=K=fdAl@A)H<1%yt5KEyji_8f0Kv+I%Qjxx}jfwu%g>G^&~b<5mi+5$9^@$l#Jov+a6h2!p4k}j%|mM;{LDN7>C95n@2V+N61U5Y>1aZqBav0XJ1Ia!4k*{zjy5>9Wqf@v3m$qS$=vY0JU?(p2d3}W_maO-h}=qWZ%i|;<I7)Xy>2V^A}icRhf=Z8PNZC7sAG`Qr1h_y~i6<sFx!{6}|1#?Mq&$*@E*SVf__=)+vWshGI2C!TFqL|R<xkK*(&ueVwyHxQUgTtC(ZFgQa?gS%o_2R8#anZTbe$n@JpA3pij~)O0-AAirnh#Kl;s1q_%@DFc4|T`nI7wg@v73?_eDu})4?rcOs6psweThqkq-9)r-O%xM5cJnkDOlG?rR-r!;Oln;?d|SwtzD_+bS|ynZwW{b>Md>ak=lqP&AxB`htm)(7LQX60nFY}6|Y|B9c8LaZE>`NU)#TFE04r3a{*614z3SeD>a|%hGPHgvQt=v9ekQl?O#y6%Hn@`sz}GtJ=@t*J#8+Dro`U<BT_4i2s#y)390ZovwJyZ4)QX<zyb<Aft)pH145$E;iw_}A&&>i&`ldRm&iiiZ_sB)r6QEJV}Q&n-M<DC8I?eS9qUE<H~A7n+l#>xk4QVUh++vYA5EfbHY~;row&+spU{uvX0yO^epS0`0E(2??lptp+5M%Uu%f>s2fFpam59PKwOpF0ZZuZUCT`*4kGT;yYxaCz!9DEQmF$1R*54EHrnDqY!9s@?9O?58Rq$XFLTqMfE_kI0_zdRpl+&3Qxh{LY2$(9!0tHW)Nuc1#i%Zb&m>7{}!A9BY_?nn1oj~@mXUXwjSEO&}7bJ~)Jp)Rti~N&}@<ubv8fIVy-5hm~gvj`rXts?nh7DaXM#2#poRzze;M&U;*pZULc<=m<z)$ssAb4SIVN?7ZICVjg?I0X61MazUZGj^oN1w_Wg3quQQIo*UGs0l+-9t9TSnR+JL^Fb*u6;!v*z7`r#S8z;$rCynXnJ;5oSF;?AruK>b~<V39fn;Dz_$f6#P-KFs-_tG$`)sU0tJKMuzPD6S$73!)4%Mqu!c4klv^#Hq0;y$dP7^~64fkv>Mwz();s%+V!plKeD>RchWDCFFL%$}%LRq9Ply+;5^mH3w9li{0qsdI#%|mFz{osqW7EryOo%1hlOJV8`!Y-FMkd;4Aa&3Vr<HYhU3n1N4e~7{jpOHvgLYd<UKOd(vJKixWv;24(7v5!($J5eH?y!_-+<3xw~E^dO*`hSb5r`&-d?UoaBo{!T%nDX7VMG`O*1BaAD@H8=Q;x^2jT3~%kgvL;>apAIehv|&VRn{=@_4Dl52xM>BOtNcl3I3KrqzM;~?`1^*FM@#C>l^k&e0bI%?cYmp*$|F82wj0WZHG`D`mwM%%Pb4h^1aMqZRxLmieZx&RpP>_pbx;fwZSlg3=4m5OQKap6rE1q~=(9Fdpu+l<r3auN6JwGnIe$kIfZ-W-0JDmV0l$uiXuo#fwGE^MVl&Yh-BL=dbn=e+Qs(?Z%s6H|9*P>O18rhDv#Fi69})Cs^!D`3_T2k`)m*?8WF^kxNoxJj}uTc(B~eAum(D#W0idYZ#g%b!mVjapB%Tax29Ch-XP@fz!GEwgYtwJ`h3yJ(zTS4zOsfjCnb;PK5s&uap9Mfxlh#Q7hhK5-p8dYSbEXq(oG`<LLJrDZl5-U_*VKtBzE=LC7zf8Z<|7TIwDm;@0!%FKYGK4z(J_OFj>fC<MaGO8z*)Z5Rckc@&I%p8kSGR@6mM*@MX;uw2+68K4X*}%Nz&Y13Ma!EATFe)6l?w-J)mYWz<n;-)vE<lAjNXkO^LOLdPwaX<g)^^7EbTk<T2_n=rulz4(9&An*hXT_D$!D3!K4aX^f=jQKW!7yvSCt}=u_2hb%<EI}RM|*4`H`OM^pEsg(?RO3*LF&HZ+cYIN(iil(1x=JZ06Ez_$njCt^^7|8j5@Xln>&Xu#@WnD)y0?-}03?4I}wu#m$!t8!wWqY>_gZmCHRh1r>5YgoDC#%ygBNvt7$HmW2tDg!45tYo-UYH$KpL6P#*eW9Py+IKR|3^U~;+h!k0Ej8MNuYiM9J^&Y?!f6NmZ(l3YUdW;p$Nko$dZ$`Qxn(Ot0&-m85W*KPG)Uv&9U_VyZz!t)w!K1>gKg6~5aXT<2er^K7d;<vlhX}9=NpGvfgy>I$Q8P=;e`-A$fuhxzM~Bd`_^4ZgJougfdPe$vAdI@G;{4~fat{Q+nUnr96@8P{onO;GKo#hX4h2O<{kk9sSmafx(?~(KDeeuOO^y=1h>Sq1qz1Lp_;2lh%|>5<E#HgCBY&PW+OP(Tqj#r1`Lqt9g#zmLBlCWvCssPVI4A7_@%Mq1fQG|z0U?38C~tnIc{=eD8wIh#>f4~yPe6s#r%K@&5TpblNqL94Lj^JN*bO22|8F}U?=v=SI|(0K$YA!)01Z<l(h1}cl}y2Ig~mY5<Vpu-Aufb*ArhH>e1VhMb>M<T+FF!B&}~yfJ|&^)N3<1+HCoO$csM8x`{uq&gQRj-7~q{t)_dr+MutAXHzUCKje=$m;lsy(hcRE>>gC29A{n8AC&}G5mKtP5o7`Cp0sZ1LM*Z1#ksyt*b9&!|Ko3SrAdue2dsLY~n?V@G2-4P8qu+M>!7;YGX8?tZ0DJ+P&BAN|dJ_sxb7pSLUU}&c!a@<YM1HwJxI2&05?%`XC<-&{DzVze*)y{F_9<eu=>fw7>4A&(v|7Xu8alr`k6REf&%H~3LQuQiZmpV6Ua%`UOCY#w>KoZCCVj@gEKZY;(57`=IO`9hT48?=3EpSkvgG3yV&T%Gg+_?(gZWZXVN(8$k*j2@CRioTe^P7gc*io<gCqE+S$K1O^cyO~>`MO^-Mj8jY}V#_HWeu`yq1P|wEl1L7E#UhC5PFxmCLRiz77<6w+}MdPDF4`An6ut_#hbOGy=^(NL3FsnW2HLBs>N50yZwjy8jRy8Ocxbb-2Hl#!nDig6?!*ICrFq%qG~Kcu{mab;m|9X2KoUhRFYqMnRhw`diG6^{EIQjaVa@z>4ZQMJW3PG&njMTw}D7EjEFbfdchCZGrIbVUSpdizhn;J;p50ln*7Y<p0+q7jk;i%ttO4%|-{aEo4KcnZwL0RNOMR&}^D4vz8I-G_#Qfv)QO178>gVEs&_1E!;_`ZB?&c`po5UC(SJIO$zg%YR#boI7V1Vr)To>JqRf9Ot*3Dclas0y{0>UnGXc%NA43y^-u03P>#DxzLQi|<Z%ZjCo1<=;~~jGcK_1Nk0-KUt!u(zE}%KPIEb80FyH^&&+i9R2h9!<vFSs&O^EZd=h%ME^I7DUNYfcVs-Do(%eog*fOL7>UGRTy-Nk7!Ig@@k%U^(j&5v{+TTN<6Cq}%W^u*T8tl55<fQF&BiO3*s)}-TQ@O0p0fNn7&{7!iN?Zbo!SNTVsH;f+oy>c0HZ#Wbh3l*tq+#&8*uin2qAN%%p^3EOGFF$}UiE+E8y?hgyk`B<Ey1m>Z#RCIF8A$r}Vy&;zMcHj}AabEzT<WxHt%{%Y3h$AhQiIER%eQ6^wk`ns+o>~2rTkkZx~~~7?+Bd|!WKc2x;n$e6DPiQqsU^W@IK0U?@5?M?vK`S{e~jJ^iI_QyFgm#00K;_CWcZW<*-y=ydKOxh#d)lxO3i$9C&huldi7)+_6#`(dL2sTCOM4*NfD<jtzXEBOnDK@m1CVuat4a9IoLF_;C&L5-*(b@S4pl0%_HA>ME}_Li#F=kj-+4tTqcQ-MO3V6~P#<iIWGn+jwo_c3_Y%spp@AVbJN^J^D?bt3IbP@EgZKsCyp9M<+6cn+B@-Yy7VxNiK@FsWrNA<euq|0^Fv}cm6^)c|^{H7J&&O;UM1Bb0WYAP-yddD&-wZasxR`G#05@pfAv6>aEg&q$ru6L4(;V@D*UV<O*Z^e(>&HhExys-|TGZrKgAS3=W`q)0ZaQ`F%c6q#JwL?N(&3Tf(O8n~+(5+td2jR1eIOql1#+9zFpK!*aPV&Tq$Gbk7(xhIm*!GSH$NB^NOB2yyVN{1XY*+b`cp!-Ooq|MOp!Ulk7%gL!Tsbj_6#K7Cp>dj#;$>?!|wdUlF->0q~91lP{>FTD7qp*aIQr%MJWAMdI%rj00pbc^3g9d%!&#hc1Y<P<R?jQBHLT1a>{D|;=X@%v!E7oS7vvif(hd0J`h-gxXGfG;S+1AX}X42;JL$yrvdE%l_EagnO%4UJMbDy9KcAF7SMq2`YNa|hnNQgrP*w02oW=_@lG?;+dJKYxv9h?gP-4(W(~cEutWlH+pWF-)XRs+N2SXy?Zw;`KTDk|Q7x0p<MCe#mhf{rT^DP~286!EW{$=fO)eJhVvAZf!Sgn`+Fp+7qHBf=6c^2C(l5gvS9olBgO$&~j`#QW3d{7P}o41Td45i;Ti}*}_33fF~#5pGEvJi1kPM9f0e^c>D!GDP>AYrX(b{?B?)iyB<cV&myk`ZUMsqssWQikl~P#Kpv3C=MoYL3_^%D57njAI3h8=<^l;0sPDU?vGMkG$LK&;5CZu;WVs<++g!RBoj%V`YcG7zCJf0a1rU=2QwviE3`j^Dn2eP9ef$R(%J=Nr%d!7yN2$?Ocb|Ou`<(wH?A2e%apC*6T=ss<?EEh(bnbuu4xxdP*>|Ok(zP2tmT{FkN(tYqKGo-y+su$()%o%C(m%fTzJ+j=fBQw2QQva&!;NiH$=ljbzH`gy-Y&me_e1)K)G{|<Txf8ZzN6o7k+Vt&SxmThTiJD2w$u&_3afl}hV2~vW3%+$ma%#Bi!j3WQf}|lNYxmh;mY^#z2)VRPLuk+3?YB~eh#5&k^k9QE|e>wOZe6mu5(L%>rfL{Hm@_wZ3vs&q3i3<%a-5ntjoOK%|GI4hP&R9S!0A!@~+(N=GYeW)#fhJ$S{Ba$6-1Fm}mq*YjZ9F8XGQ+j6^~zfw7irX=qEjm;0n>R;WOv0ij@;R+uIjtPRQI`QRZnsyR>#0ik$8LRd5zr?O#y0j5l-fJrqW9chz%YCc$$#)!!-0U8szWG+>NPNZEP&ZB8dz){wOhQ>{4nLC+g8<l7ph{>GomQ>Q+rF!mCf^mi&<C__t96DHB=KOp#ZRd0nRk`@Tu4Q6$V0c)p&#@8R1zmeCO4Ed8CU#DZN2h@%h~=@Y@JgoxGLjGa!hSmP=nlgGe_dxiWmUJ1oh#-lnVuP9c61b%c}bb3&$~;RXeqN~3cy4}Lu87u{d_j2N<X*jcDF5b(P12L;^BC0<UgZqEv${2hs^X7rk!v^FxP0BrfHfw5RfrVEz?7$fi@%%$it%fHCrJtH(SJy#l>|YFZ_iNPzNL~hA}<`{&&R^O#CZ8jQ?_mhi2C>PXm6ANr)so>l(&$L*8ux<ndcX$pT9W$os<IJurFS(L%nud$*|p5G*pL2sZjNLVFyX#14Rgjmf72q8dX7BO(&2HW4UvrnjFf@SuQXs|ed&Lc$<|5E7DYEt8OY>rB$|@RR<P`P+pO1kkX+jF|iboDdKlG%y<As0l8_?$<Oj9DEa!`<NpttY%piWzpQb(#+SN9o9|+*d0%3W9;=&O}&uxVU)$Os)~Bd-Mny^blitXGeSX;CdveR)DyX><nUl|O)!;6Ew*cj6vL?fucb^&MZ?r9{i(7iOmC|y12sng@S#Abv8kc8R9M|u>up`h-imb<DT{)!ZuKAyTJbXyFKvN@x>BKCAW`eDrF`0aDxVaoSw)5YpGrt;%&~oA8KRmk70V^=sdCc1+%&HBK-OK00cspjYYy3X%qtFvdbd9I_vB1aiOrm!&YL3ChsXy;ZG>15jjj%BTB`^FX(mXc@lc_}42fDMP#Rm#U<2pIB+v4-xPfuBVt@Q7gYq#7j*F<^baXWTeAq<cVAr+5G${`zX<k!EXu50jvC$?*kHP|PWomLriJ(kjErmXOOF^+rd(}+}FojDoZAA*@PO~$`<J#n0?y5K|9aaa)3Tv#fa8?@0%5;s8*!0mBphnsRAxR?AJ1R3Jw}F9?!N^Qsa+63Hi%^@{V<*2|>&*Px+g`Z67VJ;zbX`OqvT#JS6cJ5?amRcH><oF$=ZpQlW}gp>+Kg8^sx^JQ@Av})z{9b9%PM_u_1$xE*S&YGuZj#?Kk4fHq&|1za)Pnrbs;I)DnIJ-p+zl5F_T~E={u^LZAzRH^--<guY|$=e!F_j9_B+rY#T{O#5s@=2#AMrhD%9RQX>6kBRP-rjI8I0&Par5JxfF+%o$@YEMn7a*ky4!{Kx7fmKkZYUyR5192-Z+LhP-7^Jfo2DEVR>?zTb6+0({YvNmN*Z3H5;(z3?1ReFQMD5>4Md0QJ>iYjr_0m*Pw$fU!k#Q^RR%8Au1rX_IQ^)a>?_E9>aRfz6{pt$1loCaQNGr$XrtS73N;^cC2a<N1#s#ZiH8nHx|&$f0K7R|S!$<heL2j#+Z<wdu8-cX~_ds4!Ee&5&L7NNfE--o>$oBwKi)cE9sl6fV3UXIY6V|(<6Po=)+@$G1O>;G7C-1s5y{eJaHZuq+HagyB|<35PM#C0)AR?^4XOuP{5jOLtd1a)0p!Rb)zqr4pt6LUjpYulvF6_e+vq!(%`nn6GS09wO902mq)NoVqSG@3<8lIYn7wBiXCiclrgI3Z3_IE0vigfK%$20%c70R#j9fryg^Pl!9EPDT3{71D|@M36<)GF=0L&6FcG0bj4q(M7zHfN0<#rZQME0zXs9%Zsbik30^Kqrv4O(%E5`WV%!W(y;BNn|#d3o1S+UdN&gh3G@hP^U5<4C;FC8IC)-@gYI-(V%CGR?^J5(oDAiK#7ir0PrQ}olxP;QOFWvKVkpw)(g|FKRJa3ONdV{b{YO>76z*++&~$+pg=p<hj#}S7!JtlDdVO9ej_+nL#SYDuI;S=`nbIT=P*B9Sft8op5DXqazp9pO({s+O!Hy=Z3QV6>iX|V3;~4>JM=>HqVu>o(t)rp<Aj`g@moIv$Hq26z)LzPs`Hm1jn{*N!=0^*^D!wN|{Tt(kxuCDAZl{8c?0K}QQ5Lrxj0)(j33aN4WW|JKY+@?)^XiM$99Y6^!5zoTG%MW4dDV}0{|ZQf!nA)TvVriv>78hb&qjjD6aCrG)MGZ5-|gy+J6ZP+mfR{3rpqlR6%AE|`Bamik#mKc+hqhEIFATSpD3Mpz4S+=9vVXJoJ;*=RG{0^kixL0@@E6l5etCt&0?pI9GFs!d<P`qP`&8*F>Vup9%T5lz*%7OYmFDLA87k7-mjOdY)xobH9l&H3^%q3cQ@{FeXH^A-!augBW7^Ms_OB&X861~v-VewPN0XK)bb=Ly=i`438I6-C#(ECrX>W=yCk(YWdc&T4EkGUaB`YcaEKuz1bPMn0Q-mbH_-UJJ2I~}oPh#gGK<Vvz`83jFo@?!f^s>Chy>@%#wmp8)HmupHww{?wwFDZgB*#AaY{#%rpf<bOKk0EkZiB`5NcCKP>vxl+Q3Pee7Yq1Au5)SY4}e?%{r4%eh&zMegmrhkc;+myW$g~a`SAf6`omsW=&U&t;jP3CpIfqun7@<jy9T_h|Xo)1503u$WZ+W2IDM0<Pi3EUT&*S&G21XXDm8wE8#>kq7$?O*Nu!>bnjVpqUtDdvLokTN?E`tpA3CKMWSD+hw71+d1ddGPcqq}MGpSoeH0@koPb>)`sQ6vP{jJNAv_TjVsZ5Rf3=^L;tn&jJONu)GXZ4T0pbGKE6^zU=ye01wWQ!EvXWeFjy<e-LKXQth7q*FofZxDs#P(sUXe@X^6x`hhK@W0!`LI1jz_2mHd*Kj?3GCiY{N56;A6W@0ab>3l&GV^kv8gF%sA9AILV!GkLR=gWfKle94#MJ9<KrZ{@Rb_eKNY{a@pc962<igd}%j<4l=gn7`V9@;i$<mHOfVa^O%+0Io+*~pi$Tt<WcFZh2`Rp*90)AcQJsSzKt%wbcb2rJpDMvJAu+~>yeYjmX_TLzfrVroRNzPblyPWfo^Qe>foh72m%et*(P1Q((>&_8QK)b-k$-irg*`H=hkMh^^4+Jz&LN%?$=RzQK4hTce1iZ+~`QelU3Y-9qy&9j_kCiVZYdE++1*wPeqxSF8X(_36fa~h{QOPe>}j3N^ab~rv}~YZ@N>c0>;V6t9`r~{QU`*F5|5_y3hesCnGW@Fob{eOJSgvB^VJ(`PvDtARQ6+Gdng;dTe6oL_zxJ{gOFX^p?J~!Q#GaFW}z10EDTrorO8cd$Br!rhbSNUl*Qg;X|dtk<0KSg^}hrA+IP(`EtpFg>ls8;4??LfoPEGJZpatm+PS&pQr{ix;qQD`sZUK>hCa{57IR(u_)M;FYq|Dzm6|0s>56nDXeipe|z^X|IrhgYS{pRUe|9a#tYw0%sgNFzyk|lu}b-c8_jGekx`^N(^uT*A6G&Tf&cR>jIq>|%sg2x2TB^!>(}3p`|>EGc^*wj=;1`zWw4F<BGZWUq~Ju%{Dx%VZKn*8t>FulNb@F`vUS_=W_+vx2s(3E5#?ok0Hm};+`Pw#(1PdL(mrPn!tnPBj!(64J;ynFo1>ci6|DL*HAnIwFa6^Kp9-d^lsZ5}CO$xLF@oK{&G;9VZl#bu!f^o742UfT=@Z1-o<nuK*#KS6fr6Cs25xaSrfn$=1y7r!fa>TLUFYbS^PV>qR<puG`=oRg;8y$Kgr5<7oC|=(^!gP{g+Yx>0s%0+J;)+zb4Ngakj$ylW1BJ9hXt^n5e01&eoBr#t=YO!346~&QGoaKBJ<^*bmuqx1HwLTc^VreaF)P_ZQa)digYP3u-fRUUn7}1R0R_@BtUtr5^r$ABl$N}*|;JkXm=4AQGy}|;m?Mj_&{wT#(3KFd0uz0)`ojgb!F3TL4e98Q^9X3&xeyQ^GrY+^x>RozZ9nb$v6ZTDrV}3BB1^Dh$0qebMye~;)<qzlV&VS963<lqSJvPtmA76K|GRB_1&Txa!H{b=8sm`QQgOcNH*H*&atY>j^b%VO+MUlDv6sGj@Gu35G1vsml;X*ASwsCIuyAuT5R7@>!H0C_Z!e@t>3kYzLo9j=DUdlW1{obTSfC;9_mu3q&|+KJ1qR%0(a-Z+gTgtDxbv8C4M*L<;I%2Q8i`)5}NHkr;?CMR7bf&yBIeNq2NVqGQijp%L>Q^5gvwCD<%_VOS3Q*Q316UE&xpjlmNg316pc#MbxCQ|A5E)Hyh46x&V{^VEzq8eapp!Wvj+t@aNXZCl6kTsQ?~?NT^B<MHW&D+ddg~lYq-{6sPyt+Le1mN?TkQ<ckjedaPK?48{)*48eXtMGEwVMD-k*mrDXrjqpDha=ly*kJ~^Z;X0|l+kcz<SwUWc*4XbTwGq@b%Pta=vF#u=r)2nS_G3>ZV}=9Mx%&?971(LB>7QINyd)nDZ}538`$}K4_QAng?(`ZB?<?6y4XA=%Phqc=v42G$X_uq85hcwx>X%kLNWIT|#V`45gTC$WE-5Zl=!pip<-Yq8I^j^JZZ=(X#3R9*UYc3D&>6#9GBc~CLW>1h3B&*nToC~=>jC-QQwqU(KRbI{kPWkfCh}ckh1&(%VfRfIfp=k|xFsq++%85qKUY*;)6ibrKLr4x6g@FXvRDSG@p>PiRB=uh1}_>{7a7O5<~WBUW6-<(Yg{#{4)VyDJ61z!aiuZE<@aE+_TzdHx(#)k>ohp0J)kLtrFsfZ=|u`YTj1SlG64lfM5#N$>=L}7y%G3*nnKJLPV6pFa3AbDWPpE4p@~=Jj5H%J!33$MxrBsdBIwjVUB=>Ht+-|yF`wAfT_R9N)1VVC$K(=0Fz(@{`AyJQOtW`NMA;!%n?NOwDK35A5z@$Kjv9F{(X<}8D5zk_a#D$+INlr3o+nHERs=M}XDnO2jj?+8uhpOu5{BLL&R??SB&kujeYV}x>kcWEbNjaRed|k)Z#5{LLa(@T8r1&6!5(|+!v2RO)T@Ew{;rz-B5!utYFb(N$Lu-EG&vRO)ocya?jgRCg*Q3Y5=B+?L{bT6Q>Y?@Cq5Z_LYm2dT`6ayJ|00a9m7wW3Ye3s3(pmBu1%XWynP@G&<xKQ!$C=Ng#MUmHf>JLi4WS5CY&~vy2UI8HiEizbuXG0qgSg_4U-9>5YCWpVYzVS083jj+!4-js{ScCKNXQOjDqRV`e8|lyd~ZzZ(xp095p(|*CiVCCXH<3(pXDKS{yZ%ZuHn!eT2k5zcK`uXvZop0Rqcvwt9*fD_n&_KAlU{LYv8|C`FmM0GEy(i2p&U3g=FgX5Wfbsq0N~47gG5$lTuOO*{3jndBE-YV6Q@tQ8F`0Rx3h%lHQb+U62*mJr3Z!t>JsE>~R;`=HuxT!5nn!BN)uEOjAsfet(W7iVw23BaTuB`2X+e;{#p8=T9?JW)Tm(eJaybgP~Upm)YC;S2&C<(7y6$t|(!+LTN5Q-j+yPOqJEK8{D)!Xe?P<@I0Bb4ySK;Iowk^{}ZKR<JR7>Ze0_ODr1K)?OkH37Ikr@6{1bG8Kf?HC>|hIv(OzI+B&gDf><FOiMdYj1D>S@%#4e5MkF*Y;D~0Ez16TLchw`f4C(RHyR{OB&1#Y;lX~<I#wa3g6&ISAAOkIG_LWw^bOglMb#)Hp-3)AE7qji5fXgLq{SHTq#>q}rhekyFh}q|oy^OQaVI^MAUg!1Ay{BbJDK@yW)FNCkvmjGLMhy^uL#ZAiDUG<g3)aY7ZQjYOxYqu+7(++PKOjIt1iq}x<qj4HvRXwZZy|+SWbaVVQb_FCs1Lo2%_kKg2b7Ux7j5@v3l2r;X302iUkp2j3+I{6Pz^Z4>1L+*q0J|18fnhY~+%EA^4W*2oPN&aHfO#9!o9>q|`Z@KWy@TE4for3<8uNH^mcJLr|GYP=5%X*Sler7!z5Pqlx3775buR1#dkQGg>o^%d*Bfy#h$6hM~;da9dX_i$Uo*!_W#rdE<P$1r%%wwqT$!0-znQOQ3wsj7b89D~w^>#=www1XLZH0#MtO1D0K4+jUUA08?`|-^AMvlE&cT%&cX;n#cA2l>zQlyia$>;5jO5*UMXUC4&x;qcHw!V5YPZWe3+0;F&viDX*V7Ox3pLj|}@q)<N8FwxVE6XdBA02~R)zFvOIA2eh1)zF){DOGSG;Ln5wTT4rt1)aEmls-V?XAmeiTCSietSo>0)Q>n1ClNC63G(bNE;5ebcV#7~cuIEdu`ySJ!mNy<c(qbr$&<t6z!4L#tNI_5^$D@Ufy)8Y{Y-M=KM@2QA>3=G_G4ukf9A(H}zy5|Nr44{Nw;^ZbXyZ8`Yot9dGG&E{FtQC%KTB31r)2M@<C;0!=MJjYB+nID1CHA}+;X#Ki(GB9e5@4=@?=jTLu!kYN{Y`}2VOO%a$Fg5i=GN_A7l$9-O}nvx}#I1+x8)rU`_#D=;lehTggat`RL-}x_+jRaq{pXDB|BjA;RiBfVJK|V&9dMxoEKX*0nv&!;pd*Ycjzl0*>4*T>R@F_1~Z2?_ur=m^wwE1ne;Ijr$pfKqvtj9&N=opWt#oEU&K@3~3}8dEr4}-1ZFqY1IBm4Mt`oCp774u=az?xM2p`(4~k#RYs%$^k=$2iL%R}-hOkD5P*WBIFtw#O=;_GH|tF_Aq;%@e6&g%0+&UIR@PG*ObFpZfTuH!P*|8TSQeNT7pIf|n<idL1XLS(EZDtd?~H(B*zHKaG$;&K7aVcxvX>w-W`){KL7gpfEZsyK_fDQ3v_(#gDKHpfp8z5dzqbB0={MgcnV8u)Fld+P1P&8D6B;t-ILb=>c^(D{es+#D4+m<?nZuRO%)`kO7rLs$8H+tiDC2yYOY`dz8Pr~QGT;uI&~ySEoZKLY#*CsT6W5aW89wA^e7>X(@;L0V_XrHrYIZt@TlQ$msO?8M9MBo5oHET?RWd9Gscfll1%28A()XpT)cHg_XAkwx)xq|y$8A$ONY}uNj6*^RP_zYeZdz)8zVsJou`Go^x@7FzUK#!Ch`}HR7vexv{q|3rl)ozr^lU)fDW11QN>RBDFWl(I7yY&&za_D8tZ~=3dK`&ila)X*2D$_>-btbct1?_g%7|QAJ^`2?=@SA|W941|JWB>lpclya0-<2aK}1Yossop_8|h1NMzXH^3Au$*YTVoChJ)hgCzq0N07X#aAHAi4T)!IP4p6b%SvugFG+o@OKc_XVK`;D4=77)cu@{mlxWw!l#K4{SK^ie2UD|fe48WwY5z-FezRSDJPoKCw1}SNi>N_E7H?f-C6sIy=3G`bf#Q{0vV%?-9nOV@b%yZvW9(C%Np_Gi{J9snv#0qbkm4`N*&gx1)3DvB`cW<FrW4<uO!mRbw31$l5My4_hV|=;RhMODcI(mPj@%2eA7HkDl1hBtO&_^V;vCu7CZ@u_|L$il``od_aJ0dGOaT$K-p~V}!z*{XgM&i@x1`GW*IHW>!5&V%R<i^TEu8suH5hfm5pO!OUU!=5^z?K-ajGXx{Jl$e_b($k;|FZ^lg?jMEo9O~KO!xmk01ycwuD!;T*tADPY_(ZK*Xx^F(m;2wk5Pzw*ELpk-VMd7a}=;Du}fFm%wV!nHUWUs$`{{={D7l)cj3$ge3TG;=aK@g9`NCE0G((`X$^;hpI`~|lRCr0mH57hlJvxKT7AN&`d|Okv&t`hyi%%f`GyQ}%%Kh;5yw77(4&tK8g`4ybq1?*l405~c{P-E`5JvmzD)9V8XQPsj=Tm%%3xkRFDabR4Y24HG_@uB?5#EJCK5?C<iP+LnTHWW*}+hnit&N?GgJvKs79brD0nwq(#Aaoq-~)6CEQW9$&)|}tj8nOAD$9ouFfm7&)J&bQV_xPZO+Iwl1_RDB=sNUVCTS4z~v`(uLKAFpi4N&Ua%bOwvlznr|8z8g*_;GqoloXmtR<(H%(mLJg(Qs?4QMNf+_#9UqS0$mlDC0B|Ga1=f$8;C<Q2f<0=d&gA1oE#Ar7!frKozwMZ3xBcyN+5f;Zc!Ps1Vv0|z~HDukAp%X|2`??$xLll}z9b#FSecOt5_PEYx3SGCA3{%A!r2%_P1agW4U5w0B7x3ZJ$Q6ZJa0A<H-sv|f@Vi`dE%c^eK8J-$l~mlbg&PDu0E_^*2;$@hl7q5(6fv2OCPj@Y82Y^5qd=aWM~4o8g?=udLL9`sN%N^Df^CTd1wb*T+NqBG^Z+kFf8OXzs8%BAg$*AxuZg@;=`y_=0<{$`-<zF5g$aG$qbzuvMd)sBtw!Od;Jgbgw%%zH+_)}6%;;_(AgBS94QT)fO1un}Ssf1Lm~*;83;Oql=o3R#%2;w@?bZf>Z&!!-W<oN~8;~&<ntE<ScxYiLat7YsO#Up4%U9k+s(de_)S5Z?1t4^u*vL!7Q*qOCc&ZF)9RYo{51+bBi)AM>kZ>Q9GF$vXHZ5`0x?3iChuxUR)ZP+iwH$N`VEuxxT9=J8s|ytzbT&x3uSJ?RQ{4e#k@warUHf}_e%<<hP=lvip4KVc@#lGVqC&wsus{yRkO7^Act8Nm#I0%-oGMp&`$LzKigj`3^oUQmbeHDg7$?r?y7yrrS?>3s|0+(2OT+IefiwxA5<x|@-o3=44X;GE@lrlPxEnca6emCk&HA%hx-d*TWU9JAjh>UT8dgXnuDE2e4+w6U@4YIu<!D6Fc4wa=%b!yh$F)s|0T9N3y1EdQ<Kg_LYT$ydZGBeFu>m#A3?H4X&sa(E47&WOts!^14ob52yh)e4P>pn_UbrZ(fj=b_x+kyJ5~)I6{g|f;HIYa&^>!iXCqn-hC8%XOXlc%P2*U3thz-D$HPkzruO;BqOv50t=_mD@*o0#Q6Verxi^wN^p!CF&#f1(i66xme!miebPoeHh{vUxS?*G+yZ4TqC7%lg+ci+wC@@Tf~fhKDMt9W$jn*v-n3gVm5u>iz9eT<`q)KgTKFOYIFSi~Gv&3tJRf4W_Sz<VSpIvP_?e%%E0dj3|7xTds39+JcvDH@%qu+-~aNT)_Mr#b_fYR-_UI-83js0Sa#%h#UD^FkD(BZ04_`Rio{_w98Ab=aq*FrFHCinx$PH_FzOBM+u6Qd410fTm8;|6kO3txk>Ij7~7b&(H!xK&X-bZ70t5`)mtzZFSf6?)VG|NRhY9KnFPJyda}F^|eZj3kfG3LnS<f9#rMgXMfgzthZzv4LU;aBOC1z3NiJf<ShpkR8#lyy@uiZA8IQ5#fbH}%CBHlw*_ISoL}b(864W2%znfKYsbCYCB#KjRCRl1IYj7oXD@;!Vqku<r#Kiz2H{+l6P9TSG?VO7b+r5D1<Mm4LLX<t+7ZhD0zWCxy7mjoVLjgIz0kbiE>;<b84cC=G{M|J&#Y|6&K^eSSQ<Eb^}dnptnY$y`S(@S`VR`a2rQ!NDAp?Rq`_C}amDh)3ma9T5UF}BzL<SiH^dcgUi?lsFJWo%WIhml_QFzpU&t}+!a<tXUL=1G`1cz`dm9ZkFE~(ldJOHMZ*eRAm5jw3SyZhw(LhnGgDaF-Yg2#(`TqvQwhg6>^!P1qoMEzG%qs)8i$$leO+&ktdBt(>e%+`7m}snQE2)wc6ZW7<lQrO4wk%2t00b{|@9d=nm{OeZrLlw0$1i_TL{_f8j2OE38;=k9o3#*lS=c0bziVX-FRr6vp&>vQPZ*DG&}mvr4xAI=bR2OcXn>4bROBD5+|P#XoDN3!=BO|eJkF49X_k1!4+I}fzvUyOl_fycR(!IpS#RwrI5&c>F^ESQ@(0Fb?sFGvh~16}a%tqCJE~iCd=+U6cR+<+JjVZD+n`5}0jBR+_T{2RW1Emj!vAEX<1<5E3P~{yH8%NDpz6mKR$1$Aj=a4(o=M@(N4T&B$Bmmyn+S%Zmx0TMAc&?icJc?jSB(-)|8Hzm{p-ea>>$c~k~=fq;o*^S@garRLiKJ95#Of$S7_tt44vn*Kg_|%zyKy#RFYSu1%Q!qq0UXhyBQa#K&<=!n@b34^s!gBY<+}Km1xlDSipVaTO;o<lzrJ9)MzYg`9&&jSOHEiucqw`S^D%}CU3<v=VGSsUfR@J?qy@lJfVvLx>~U&=<%wvL`7#iuhZ0mY$9sH$U2dc-JrZ*+DDy}U#S!-?Mr*WEQ(fZM9M3ty-g4?JuG>xamB=H^0%SZ=lViKUrFP+S*#4}Vs~w8suW2h>JW|1V)ZsC%PLBEJbICN?6kp}0jw9&#4NhRGG00Nsxr@9r16GqS#15nxrVcb6F~zY9mI(&LHqUe<x2*Io@mNTF~nq@*>0N`N~i*H0J*;)ph2uYb7=bL(Lifu20<slw^@Bn>m|l(JI5?6zVFf>I5ME`;iglsn(e%LTamRqC*t$0^>n^&Tn2Ln<T~_+;*vv)Y0%O{(hC;>Tt61{XK7I>6o8}w@AlV-E-j5FO+|w4EY;&YF02cTYBCTeKBV0%`x{g9TUshs%nSzVa;=E%{(`P%t%zzxGUU)dA`7}6#`F#PSF8w>v@GgPr19OEwQP$<M$XsdqUuiaD`BLNA`UCy(TH<hxZwN`MO)~(iob8sgh0$l`Lu+$hk4D<(o@{EOc{>cs(@!sy(Z-coH4zDByD7k(ky2tvAu&$QETs7=mJD<U0W%Q47)F1T}MFx9ttYW;SsbLs{*c_g#V!Dm*1%=VEK&MO3!EM`S=_MQBaQ97Bm<?@f0RMxSJ(&Zqz)EI>Hl2Dp2iVEi(WUwf1r@3i4Dc5$?-2M|Rv`I>4$A$BCX0FuGd#+8G0~*&6(}lX^xc%XDxwXQgQaj^@gFPJ;!%p}o#6n+^D8R$-PPi1kNzuUVxbn^A(KvlH7UmBF!T!~oe@%LGh34wpw;JT#7-kSIftr}Y^KiwQl<Q#b+|-yY@kL#6O?tO<7QfI-_jSw2&LVuwj;pSh<~#TW_rENpu#EV{uezW{p*+zlGXmWEXgETdoGMgVdJRWPl#x7iV-U*H_}3ocP71nGO_F00`qThPmEuQU%W-shDTiD~G;>XiEg9-@tWMUIC?jx6`fIYO7n^Ht=7C!<!yvf_sjK+Uy_P6$-N|0K=K%j|}MQ3DHyTBCTm%`IyA#YQTwsuo`PHo$R=ctxR4B1=2Z)WQX&G*=}<ggir6=!-~kaN5{8^s31!>6s2Rx^nh7mx^<L4QQLI@s_4}AyYsp<5^G{TB+wuV12QzXS4;dm-|M?Duu1jQfiXi`I9g^W77UFV-hAasq=Tust~W*h|NCR3<^BF*iRJJg1c@QQ;KQ{RaBsG_YQ-iGKms&&RUUIe<r91Xf&Bd3cM9lF~EQF6&yp7sj~Z~ed2oTu%3l0>4ZcyaM!pbP*HQ|Gn1O>yAL_N@4!J4WGzO;KSucH5x>{PMv0n$ZdF1pY=fX6EiO!9Fn~y@s?)+}(n&qWQ?)7jn|zHbg5QDGFaTy>zd{Iz7y`<I7ujo;zBQ0sAgpd5{Ly9ed8ErN-5<*j9@7x0oP)WEASXmA!ZGD~?E~?ALKo_1IEnbP19q3fV~ry(^emernf=0KontonY2J)H0%cU&6C8OZ@^cgy6(Z{q(>Y>eZ1*(u_M9UYAiOmxGw@Nm)1k-dAlFEt{078Ae>Z?cFVMBwVC1JbP^*9!(!g*){iF{OopHeYuNPp$IJ69BZue~5H3j|TtDHnY$0UsrY!TlhjmZa8sR`zYRH|e~)<%|dwLD&&W~uT)1LYs3kzuQKOcY5ulq6i+A7%O<r@(2HE*e;}hsF`;(HLzX<t{z1*7N`-s4aVXbr?5E1#FeghC`;%C$lkz?sx-2Lx;$3=*48~(GXVp6DS|=Y+|0Q3Y?B(TI;5EaKHI?aH-wYD==uO7r}RgD>fCh8W?V@An4d6@?5hkX_o$bPlyfZarp3WWG;62x<oQ#wrQh)KL9ud(HJ!eXrA(w2fbMzVKA?KUV>4{bNLR1MiFdO0b>YuSkQr3(2Rdl->@0@izqU|cWUi9nmup2brN4763DeDCozAd^=~z1ez9<JpP!g#SNJ6{84FsKBt$z3G+WEW5<>XJLX@40$4oDxSr|3a>tlpzN!7-tkz&-R(D<HPqK_l?qDh@<QB1MGz@cbhTwv=q?BD&g18e2(QQUF!WxWb0>q4fM7<b|vHm|7pH<%n#vrPpF;Q`9PGG(}(|JBx7P>%+c*q}_NOueK;AJ1Lsxi)qa9fI2>!T+WQ%j+6ZahQ>?9SKOxp9W9j62^obU!m{T(cF+jc3@b4N?tX?05QJ<dJN>AH>#DqSi<&8<GOE>_MwcQGyAV*6DxB!j0NIYx)?tVi@^4A;(kR+Q7A8I-M0w#7vI(P1q2#0T!Vfg(|M_)5mD>?RYbaBnmn3Jr6Go1V!{vUp)=$qnwf0zimjKY%NV*osTOR2*Nj@5S!fbk8&o$~Xs2$X8zU_ooc-;<^UPIRj3{m91qv>fbzj`#K(pwKCr%AWU2~n=C|IAZRXpm-c{_Uw=tnv_%MVDbq><Bkdztt+gxRJnH<RCoPX?uUK$lE<w=!0u`nP)6WhJYZ=WMpLLn<Ne6*keCddzQ<;FyM#_pRdn4}IT%e7qEx#><?(+_(_GxGrgD_xB|t4-%frWzy%dtwbwW%gZgm8vqM{0Vw8O+Pl{RW^V<waf^uI{K6ia;GQk$y%QN446*j2XZqJ6rZx3}cmKw>jo<*DVkss%>5@+I?wDS3VnL2$wBh(t2JSDB7n)9<;ZlP3Ygk2Z4XH?VWMyuB;QHuZ^^OopLMEO;3P|Map_9|wK^>ZZ^!C7&l&sRzJDd!IV5p4gs<!#j)_QE$^`M%<K4zzV*=#UEDO+Q>W!Mpmko`coMB62ZD708}irQoi+v<o~6kVRoNzJJ)xYiRdd7#{`Edypx+;jm13s9V+V@Gy{{ey~GqR$#f6r}7zFhE|;kf3+yX@LLsT7XP|&3kPPM1-B1K7ToO3iyuVJNb!`sdRz+W9pzjAU;u4Aa9N!gNXz3*Ye&W1{$X>mTdS37a+wVYpjs;I!Ca~g^nR$96MZGPqrue=jTj5Eu|W2vLV4#4!Mt2A>??1%^>rA3%sHyuVH6fEz6E9TJC?P?E`ACkLlKERW+DP!*|@AUW_zj<SxhB0s}FVYA-QkdUXZ@3nH@dia(fPVE&6@M^@LE5?nzicuRRtPQtPVDANiLKJ1xkEVzwzTiUJ_Ea5;BFuJA;X{eW!I7epHm9k~CDM&1qfx(cFu^gsNC4Z^|6d{BQ!v@pL+oqrZ;mc>r&L2pugopRID{V%euO_<)?n(J4oH=SWKq~;UmcS6MRey+GF}zfoKi}HE^=*R(L{y!bgMzs&hfh*N;{xECfdJX`<ndTEsR#1TM2}o?Ggj|8!PgTzq&gNQ5&o&;9+hQnjn*m2cSDct<(G<aaw!*xdt+po6%8ySls}D^&rkHlvGd0IQ7HkFD3YTW3K%bpMb-J2{+xnP;E@L%GWApiE#=wkIYQ#@)TJ3J)|{e2o*k=HhP>uGp+WM;PMb;L$Ba4z1=ijr4estz0gu|H7{3qBoeUP(y08SVR-ORGatRgIV<I}DdCs4`>&CM{5d6Z5f0s16Vc}rKPl_c1z)kcAACRi2o?&OhHj7-_E-h8SrjvGAoclz@1LX5Yvx(Oia04X})qtsLjeABoeqaz!ECY855VDUT_i3XLM^nT*%%)1CEjN4{_RP{9tW|e=53>6BO!m4@Yz?bIlGVis`67Bs?gW6|PuSZ9*hq4#=N5dnR7j*^b9Mn;fx`CI75ZKR1&bePPq!a#OdLozd)7OG5D~1ZzL8LK$xx6wP?`kPuLA|U5K~zespUU-hbehh1Bt$VEnPytSVmJbU6!!fbH&zdsl`H7r_Tev9a->@6+WUab=7=yLX_0Z!m0J@5adB9pnfqfUkSMy#advh2E}o={Xs+oQHepwA@zh13f7qKq8*`-{a|A@?ZyCtXyMxXn%5TN5Gx$}!_fz@U`1l~gF7+{1i)J)cO9MB-=3;b9T7wh1yBaoWMEi*Gy!l*fHbY?l>!u&4O#a5QB$B+PkF$ukh0~$hYaCvE}FL?7F;?%l-UWi!Lj6rtm;J?M?j5K$<HhkQsaW6NTwrccbwj{*#^hiEn&B2l^}prdJk4Tw$B2XMV$tP+blH{FfmS}vXJEw8$5JGy(Z*&AspPFq@-083M|K>Iw&$M@K>_7)aw65jP$-&jBRLo7ED;~f<4quArQM3Q8)HR4jrdEsX4w2H%{%j0D~P<VeI6W=GlB^2OVdV<>s!mC=5Th?e8oRam4*32_s3tW;tD9;|=X|P%{fa7gxu$4PqJQgabl0`2a{nE0jSmPJqlSM+!#n)Y?KqnH7SJC?FVH3}eY+bh@wFUMZ7NGUXYAr7X}^PPIXxOHmWxPb7B9n!lCWzrFR;_;@FE)Vgeq)3+gNigu;n9JdVH&_Us#bWN4k^R?-TnhP@UFxv_<FB8XpYDS5MXcKG_6W{o>rTd!L2b>EGNG`O#Xjn^20C>o$P4%xsn6xAIk8O>eg26H_`g_IiN|XH>VN}NHkflkwJ(zVe)jghxB&0g#qp^Tnq7;(`04SPyHtHtS7NfQ=-qH)h*9GIV<M91mu<OS|PaT{D0uaQ&oj=}Zu=Pg)Ci(7l$X;&g?n(e3A+@5(uLcAUCLN?}yQQD0yl6)zNg{pW)K=4qvr6bS`Q&VL;ed8YEmN?A7g#3%oxWR<AL=4rSH-bbxd2t(Do3EbL#9jISdl+=oDq2yO38WYnG&NNVltcl<V&C*dibpar&;tt6Cy2e&^GJ_S3#&FqfDI2xaJSj@2g{g=e5p(!l}VU;erEClPy(m3Uh#{F0SYMq%X+WQdJ&SYZR_u<xw7iX@LO>-v|+BHExNO(UN_=9)c~fWh@Fd92`xQm@n`l&;V09u(E)-G<PanBcJv<idg+WLF3{9R5D00TXAXHjsJ9i7KS);*&)vNET;x$#N0|k?U$$zaiP<>Jc84DQSTJGHHIPHcX+|e@xHN{?n+e35`WE3);r0nA9=f?7L{)F#Ig1DOGd5|zs<q$e737Bz!f6|{mt3?4N0s1oGj7$>7W>xl61+QF?+oBW7zaQZ%5S$u#Z3uTH_e=OKn{H9212|Q<<qV^d1M75m0~MfAM4E+hnQ?5II0gN&rwD%KI>phyYc;<U)Ny|J)_OI%a3jYYmvn=;oZb903?nSPM_Sa*F#r(7(K6VGBr<jp0s%?jQ{FnuIqGBy{)%y#4<`58c+UdsWR`MTtG40TR;mm)Fwu*Zq9KGZZdns8@4k!3Up9_cd?jqcHDt7Z{XGCvkAaREOe70krz;W=0MF(=whXwujcMTaG_QO-Hn{C5Uneal%SxSXnG5Pn|roAwkP?T^1(DJZ+I^VuD&f2;Nq~SqsIM<i>ArfBNkUj*$pLncYexJMFCAj+o7vhx{m8-zXL*n7xq@_yW^IG@TW@pABporRMg)XdR&u5{$1SQ%PHZEn46=<Y=SQ@t)eqPD2<LJXNGwDSLN@d%rzU3>2@k+OyCgf>vR7Y$@|h4+QTE=dZ6D9(&oJQl<wjjsKAa*1Y84^fc)d!&WRwM|ANaw}~N8rcjceRf5;PwtSP1*~arfo=;kjFbn%*(SI-wCezFH1=A>b1~>fT;)2leC7xzVr~<v@FNy!qR4^o0{R*0PsWg{9B9arn*@R0O0pXYN%j9C2GQwSpj%-#luMiSsCJw={xLWx7^^`pjuC=pQ(BXtC&q{>p{^lhBa4&A}l|6EG#S{$rSLS$%H-}rgfnOp(LFJVf#hi8@L5np3Mnp0RV}Lk+FRz}&H0)WfjrDvm=`e1~QHfxdJ)!R$X9B$Xhe)98Yde9a$0#KEPE4)@hIDWcFX1T|5A+;$Yf1e=saa2NmpmWY8MzOFqf(;7KETQau(Id_RiJ&jp+O{4sfcfq*^KJX25RkDo|r`vUxYNLAfn<~0~OW&3jkUge3FZD>w(6J-0|gdqmrDq%b??l?TJIg5I+v&)5d49N%B7-lAL9C#tIr0FaVM5(c{NFtM~(NF>9#Wdr{fH5cCVZE374qE)s?07ctoaBFha^A|hUWNc#JX$x!P8a-fl#a-dM#M|dRhthAr!igF=YW;f>)d~2b<%a}L{+f~Y9Nw*#tVZ?FY-Ik;Ks|+p({BnTw&o4@JGcKqb+e4jE5S@rD``+yBEVNe;kmhtHaC92-{&<<=>khKLY-5Q6j0+0s(m*$|2MH@!Mh>VxuvM?rW2i{(98ekN$B#S7*E9;+UbEg)66=SP3ryuQxckbAY;=;MHzuXbX6cKD3DK{?r{CX5|8;OA2a}v4*vN&Zwg@r`F-G`FAXCf4riJJ13ni#31m?@fW>m`oIAE>2*cN_&4*?z!_J5RpRYh6r@C+cXSQb(eMf1^Ng7fVa%M8uLj$}rmW?fCx4s*@n)WSZ%io*Bm=m$=naahII-@LQVV8K|Ii+V)<w>GSiYI2}`*bT6AzBm6%+DP*se{XAF#$iBkQW@#)_Z`^hEhAG+F0b9(a~v-Npg3YDCUb2qHtpDeWcA^$ZvzIuUl@u3!$Fk87kE6`3~o6Ti0!uIIgChgs+spa2KU2K4mGvUC?N<6S))wNGlzCyLb+&aj}W^=NYBcIMZDnyQ(eW&HR5{&Vvus1mNf6MH<0HqC`-$9yyf3buq<Nq62~KHFvid<)j7^RsbjefuNCcu3peI2_koDkU0YHvH!*I-lOMN>_GU%c2A6WYUP~+^gBb+bJVjJDJGlj<<9i@vDEDZ7Tl&AIns1u^ZVh<f;=AAssnMw)k0vIxv}Zj<qnzu5G89w~heXgy-v?lVthuka)F)pzE%-pFoENRw(e*Pvpgk5qG{!RxhRV4cc%GQ^u>HILO9O-r;32=-d18%9WcsrGpC`H>rk<codpLjaqCwna+8;|z>Q@K^v>ahV6Edy>O*bJ(U*Qb5-a)_II#zQU(kngo)g`|97oZ`Vf(g@1p<I}Qx;jTb+;Rhco30cDOm?jx2BPAuig5;=9FWcIYL6&G9NNJFjH|4nPG%LlAi@9_T^;(U?O*dWBz^5&t}J3rZg7Zqx1)>KesKnVgxJeKEJZlMc)wx}O|vNXRt%Xr@u93Dgw2b2i*vY2@orlQ&h^CFJ(YIe0=ZmuB1l_7zCvj(AFqI}P!PD&);=vTOi~%L|AH)83JBI>33iFwX;^qKy_XLXR}9IN{`#sd{S*)ftX3x}<;y}Y1SY}hEeBY%6#$q2HI7OdM!m6b8=@XHK-dI4STNQ;TnILzNU>e`kgu9}X|;b^my+R;o~oWV5vGj5>ekOT0xMCs*p=sHcPqp1)@EsilKhabzES9DweuWR)PoSaM=XJreT6ow&6T8(gk0WvQ0ORG?xFw@E~B$RUb9+3SBcGN#rk5hAkTrSWn+-%+y}hB7ap(=zJv3Loe}zL4<M!YCc2Wa(?=v{)gcycIX0L(dm=jkGUv83!`YRavt9cNbUK@kk&I|<APJj9jAwI9sU&S&h(H~MYGP(5hcn772;~5nwja-<a6P<cL}dcjNw1Io_IMp%(3j)NZ{PWW)yzQJwy>QmF}`a>!EU#y{6Fg`hbZUq?lO!p3x%!Za!~@_lU`RI@u9MXvhs7+3C(ae<z<vL#ZmxkUgYf&d^nC-sCmmU6Afwh&ClUEi7Ei~_CQcH0Ps_1BgGqPr_;ov0oCSpAz1GPSieaTXI&!nb&tr`bFp0TDm@mnT1J-$w^_#x|2!gV$gDlb-YXRg!q-aLqrAukX@@*$E0v0<vhu>en~+Ds?a{Ws?tM1ig&-X#_mUS>0taKPIMwQe>W`9NEDG}DW0djtb;EDUXxODjmoSW%Zn~>)2?8)GTPr#$HR9?45i@YZ^`p8G-F3rRF6>aV{IHU&ebz|DzCVB<&N0Mi)cYj(4`P^Rd!Y2<A$JjKfmedeL!|Dsc1P+2l0e*-PP9d`wzg?l@KQYgkSl7N0+4RX?}VwTnYkz_8g7TDD|1th*ie%`H-zMru$I`~D01++hVgwq%oAI;A0TgtQ|ulKRsDb3CqhV1+YOJzC^EJLOV_hD6_0q(f*)CMG##$xK;)N$nMpaTPDN>SaA~{rR&pw~U1c24hO}-cYUBVr6XzTUhhxwc+3^?d0mS01AuI(s(hi`cAJq0-5D_bQC_5shR(TbN`9EYK5(f^2>=}JyIXu(zUX}9zL=$ziHWRDK7zKay<acafqPR(Pbpi^poFF{_X^PvNE*aito}d5$0Kj;n6l-+izrjz_!5_d0l_e2=UU%>{ozGAddyt*GySq16a7#8yvrVC@3RF!A^#Ke5@c|#F{HH*r#^p_O-XTB$%`}mygxqZQv}a;JQv9MkzotkdEz2y<EtzH0E>qQ&SI(;tS54gu7Gz4oWkGXOOH>FIQlV<L_(f!?x*0qGnJx?o`G`;w9Og1UDbBk(!@#(>nA$>`Eb`~`=_xyr%JqbrGVE0*5yRqjvV~@Hs&PUruX3lAn9gW1rSNuOyG~O$@pQoq>dY-}67dXk36o`^TFR3Zg3qE7Ln3Dv5|f1le2sBEDNAyV?W-3lzQfNL5`H1!7832T)jm_jTdJBVdP`FV(x+UL-7$vN!^KDMLm)mYlkovED!KYcpVPnBXKm9~`teg?^2qF|f`Pz1RVy3%Hk9}Ap2wpN=I<N&I$q!<<Z@{dUNoqq^Q+7o%(({)c}$Q_WAy9li$Xh1b06M4aV=xs$IA}k8ySkui8QXwm@&Fk*XJvR^Kp&Qsaxn%=JzfoALmayC&d)P2Zk)8mU2E7r=5|Cb($VOYEC-F7cup*u`#t{Fbz{h(#CMNh%)6MZ1zn)E@bEQ_gsb>8E&0^n?8(XW4;u{iJiX3)n~&(oPQsESZ}-w@OzayH}z8=&k;sfj)4>6{HKaI6UvF{^rsB;fkIpTDdt?2zJHt`;YNRYD}^Lau4IF3xYlWm)MYnBhlpwGvM~W3sFBeCl<>bw`s#}@d*(D?Le}JtMw37JgA=vxO$gN*8B(S4F|Gy;vZQ4nwa-l{8d>bnoFFqL6anF#BOJo>NA%S*E<QlzfXU<B<FaRJs+-CtmNo613*`FbkkwHIGmW^0N0f;XQ4#-m=X`Cf5GPAqLZK9L$3HGCdc&{Kv#yLw<l#X@#DpBOSo*OD@@|P`p{mKUi{pV|7pKFqj^{Xy>*8cMWYESPJg5xYIOviykOSs2mRWKGnPf_ATl4>CqAx!kCx<nJ6+;RqZHI|WlA11;OLYd1?tn%oGx;42BzF9isV16EmncJB5`+mzs#B)0%rsG$X39*J%P!G`^e;|ijGNkJ6PW%;O`9w`{5w2$)QpKdoR7KJ@+rWke+`z&7}f!r?;B5Pl95{GU8z(+nF-{;D<&;D2oq_7aT4M{Qs&^8gM%D$lwlbF0AO&44D*~_Dir*&<a_UrOVEgd1p;L$=L%A}s<fjwb~iQUs_1j&N6JbkuimGH=6i`tJS4LR!o<lkD4Uu*(LgwK$2U1J7!U~5AZVi~x5vgiC%OEnNaahU%J2KKJeJ4PIPWc4(N$#@$<QYUWDQQpE7_{xS2>EuBh6~U>Y5sI(|KL3t&hL)u3WXjq>H-fPnSfw?rb#Z+#7ZvmCrMAklljTF;!GhAr%!=*4%|;;VJ?YrCHfouBA(Rh1L?)pUWhFHnFnN_*g^Pfs{AbW3FHjF>&F50mVZD2=0IZXLiz&_xzsTZRvk^>kOmbP<EwyXf_*!dBngMwtH5mHFEfrmw%+JmfP`nW-;0g>bQIyU&>iA9&5~|4Hdb=!h?bc=N=x@q)ihmDXqE22(R%0q$rFn{-f6;TWcRnNNbJWN}U_6wTFuOP)eWi<%@-h2M7O{F%&$DlqH2|ev3JC^yMgUKs!N+lGMNJAbkv9u2IqynDKg?@Q&^ykNZ9+5%}2N?kFfx3sRJ6=_649!$Zp>4IbK)X-qffGB!yH*o0kN^k*K*pF>-C5=;OA1eVS^p}Ze$Km9r-s%Mn%+T*E=lScJcnt2%;8F(2#GrtT2uU%SRtXCNyM@FRToTQI(zV$M-^UoPz1N=^$vBrkkST0ChZ%=$J{)PW<i1<P%@-<QqoA$kNPFsIrI#7!l{3`>#SGtW*K1f)7%C8r~3!74m8ScY{@dM<+;T>$lbXAfZ9S@v0dZ>n<5L8<0^H%$p`dg>6;lb<tsAP;T&$2oby-d!y0k6VwfJaF|r9eTJNhAm4dDJrUz$?>TxmxVJf<&YEsY1j0PU1W;Q*frZrc;6PXljTj-Zg30uHgifm0s&|)u4z65e*o8=)_+s#PLRtj1$@!V}(#kDea8#0m(>=EsXw>-oG?H+{kcTOkcuEA3t7*aG-EjN@Ja{R%o-laZWoW&VMbv4{6Od;)&^m7gqXJ%9yGB87Hhb-aO}&(%u-QwGcxY?_)?|z4T#>5F>n?@oS~{FO0H&ocHJ32;-~}!b<JOKfM=I`O#i`sq}jBt+YP0*TU-&0n-TfcCL-l!pD?eNiUuh$DfyCOyNU%@vIj{j9n5z)>v<~7sIgNU7?T{NdlDx9_Wh&;}JZKq-4P>hVP{5N~{2@dnQvYUC(w>hy35?k#~t&x5RMN&rPY;C@jlrNy-Y*iyWl11}PXl`bw?|$&ovSYqWoaw20HuU{Ymil|<p8Y^8kf#|C}7I*9kI{Q+PkH){YBtWLJtvO+yQU#d@(e?oDc>=lYvHF#4Hj>NKB2vbCWbbeMwgIwvFC6Pp4VQF5k>&kxNXb;9DQrEk#%exdVPoli9=%MD3Cq%Q#Cjr8cL|q=N7zDnPLzD<7h5!(E3XaXEA5^$U9RXu?E*H6%QfXK(?RBJ$ONG*}8pp4yYKg=Fj$cqxMk0?ZqoT8ID3{CE1_T4+;-cj&L4p8*c`oUC)}1p_L5AGD;qZ&n8Q1*lQDhOzbzRpLGJujW2b&701o+9R5&#4M0K-5492^ly<nd@Q77L;zPDMXNqDWJU4`swiAtXxy5r#r6W1umL5Wv8I3^WJ;jkAHXevuiZM}D-p!Ecz4g^SsHHZlZQF2(UG2<#7VibXW&JfqY8A)w9El8=KzWLLn~7mx{9GVV9Yapw=%or(J6@JAWEICZU=xKaI2fzagiC=0Ug;NBrK?m|No&@?vZU=o-5cLX{T?hq2q@fI&Mw^$Z=6NX_SFdIC30t?<`Q0g9s%y``g430)*Dh`Ds8S*b4k<O`xs3dfnUEzM3(_F(<>o@)pvufL0^*QZi94kr||1;BTk@Ys^w0H{xJfbt2@s8PT(}GMAJn%uIM4%eh3gz%m(<L-3_tyV(v(FFlpH>IpJ2K$0-851QRO$_HN)t=iVos5Rg_1r!W5EE)i-lJbrDR$Nv&F~a1Ft2rHPPb27d|JF{_E~f%6tL1ir&pN^#(dY!f~r^ga3aA94|Ywi!NtWSGA?8>)jS`xb=c%>SG}Y7=j4h^jtV+7<1z@Z<<Cq@qXf3d6lVcz@lc6LIrqTMM1W3jh=rt7_=Pl!Bh?Z9_xg>-2W}iVe%6RK>S698YSI$IUK3e^wbku`&eCP6PIh%4XMpxP#YnJTufU1du(5dDV~9wSE*d$em3lw)W*#zGP&5LE0nJKqn%++{)Xnw1UES*Lqb6U72v4Ykj=x)Uy<?M#1#r`n=d*`OC2gF$w6^2X32(`OsBF?<&BR8MUE%&e9ULt9*cuu&WMHm_1_Ew-v<7<D?KSJ@DcxQiOmo74GudIrB2V1Sbx~#Mx)a*Yoq!(ITlhvOA&O&TkZ3(--aJIMnkXmFv(Ff0jm1pRkjm3$HRN9OOx6c=Ah#J6}oTR+(0!^?hjeTEQke%oo@9`NEfu2kOF2D%^^W^NK^qN)MzYdx4!fjoRtLAWh59go8SZ%@`R;vnTO|VnNJwit=LV@-ER<3y4r}`)a>ie#K$EXYm>ah<pNBj^|kEP@svs#s&7g|B^nXt6j~iks2Y){sh2drW$Zr60FkGk=wpWg3Z2|$WUM=w;k-t(z%iI<D8$5uf`CcW1xbVoLfo`x0~dt+#9+F#TQyoSZ_O`!$dsz<J(f}wphP7E8_R;Z2Gn4CKlQE*f{ErG*XBPe3c3_NEpP*Y5DoJhf^JJs*@9M9Pk@UyhsRE0VRpS0keE=g1v>eFXYTFBX&|;lcZ}`5m!+Mwe<Nh@S5CQg&IcYAykwuYSyIXe3s`X*QPda#mG|k%@Yj-$_piixJVvPW4G73Y#CPj91e336Hq?xiVh*WLD&CwSNQTwe_Tu^k>RKMaoE-4mvjk22EBs5KjYSIY4PvF5kW4EK7SIV_l_>m#PDqKuq=<ZVoD>|Z7)T(H(yWu=g^tXiDD9*z;jh4nHo$4XH!ijKY-N{yMIruGo9l?dTG0)C4)5}<jLaUeVd3q~P+s_F22*c_pHxwqOI`E;J{?E(6GG2A2Qg$O?cMd4xhF0k>&wAikVa(LIUv1eAt@i-+u<z0)?*YE*MSoZbI3o3N<t0lSWQjyDupcJ#jm53LkXo+9VGRL$cz|9Oo&(di6VIx#Pz%%_+zCoC>&Hk*VB-~;!wBzr@RI=uN8EI-WtB3KcqlHXf@2vtBX9vM<El=mx6p{IOL5kL!9iS%}V2HaHg0q(UYt_Y4$WLJaYt{xxRKias%fpPTS8n;2-M)S9HB(`THJH)D8JnpYd}duhXAbcY|0?ew1UastW=X*HD+m2v)CeNhD9VXyFa6GCOFwTqe>r{$CcZS9jxqFc6;aoAl%it_mU;rDny;`#9%~`!|cmP1e62M(2$sD0eLZkj^q0rCTe-JMn!(?oKB1QWQYsX&pHsXr8aBe7tF5WQ@{szEAYCl3!7TTQ=-FA-X*j1AUBwF6t`Nzm7Bv!yI1XAS@n*V*~~aq|4vxPRa?Ao5&VtSMRCkj4zNSusEUEju*oOx<w*wAZtJoi<s;)$?9L4*%Qa#X*H<9gi#>q@!ap^ldnn<rH;U(e5n7A^}(||mB^!8lk`{%cigMNyVMCV_TVid+Lc<wW2P}58$SGOf4r>BYk?AibUI+&X?Pu;x#GN+aoy%)Aea$eimb(K_~r;5zsn<xQiJ;P38D(i0bWjIv6N+)|6t32AB0YF5(HDq^dP8x;CuaE*``CRDXn%T;au$h(4BBc@JhR|j3?6q)h>!Afg7T$$zBn0a}tyvjlSlj&cfeQa@|fzrADVx%7kPZ%U>{>{$L8%nf1^B0?rGKWK597{+;=IETyE2aiFfAr1dFUcRB?clXc;Rs&h8~6}Wc%EiJL>$GTwWuSrj<<{yzK7VNJPRE$vE+wK?#|9%Jq)yf4p3FC)vB5*%{2V4Li^v(RySoNwB{@28rg6zmz5~4A~$06hYRuEGaio@c&Q#@N)=bXCpi<D>Z+LA{^T7hmk*V>Rnt=YVBvzi%smX5hD^beAOShru~5{hIXe)D&0gJr=8xfAFljLGmfd5$Y|AQ^1wi|GpAonCvJT>|JiFriF^38fUdE=Z%uDMi(AJ&|-jk_3i|efCLksO!*MXT!+VlXLK|l@hE^?BSDlZ>GnEM+a_JyG&^`=oFBI09yr|f$?_OrK-e2htsPx6rHdS7|#P^21ZI{*atbHlq;TFoZ}dexqM3(v~&3rEeewUCWjMpuJhstk-~IWl)=czN%-VMIuZ+)0@~_(!-D_bQ1K{{pi-E?YCerU77RM2gz+1=@F7{UQO#s-u>@vc&3(35^0A1-x_c;^Cu|DDg)PQW)ujlBOq?+I3MbglCD#FaTFYF=i$vc1&uj^~gvM#S)~QaTj~77G3_=w~1k8|1wP_rA&_6O^6Rx@vyw+~RjmsM7HStNt9jag@ECYQ9B5x+Z{j(G%1TKlOYr%!Uc2w$Bh_gbm|KAnq2rEIhh>BQ(a!ZC}9%-OT^ns4)pw*F1>$#rY25Mp!mBp~FoONeEvM^)hIlt|4Dba79NR`8Fffd4N+d@S+yN|X|^x|2F54mz^Dpt@bESN3S_Du?8egaQ`QMp~U%tDuvFi&uCY3$*M>as!iBLlD=325}fX1G*<GxWU`tJ@GHZut+@O@X_H0BSQu2cyZ=*V8CHuKgIG4FBe1N0mXj9Qw$#yp(gQ?OJ~Y=8yd$%Jb5qH8OO8LKP=DQ79-=H<8797>v{v1`B&AJhCqr-S{AZwv<WLwq~CIlLwC!CnTqOk?q1mXGGtXUrG07^p!VIIWD?3P>L70BpH6x`pW-@xD#y~j=AQ5-t;X2vn|N%!{C&?E4U3XW~>hEWAII_!l!rDESHd2wSXG?QKv1%h`_Z*byFlX5euj;KXZtJ_w~CWfCOT<<wE+1Wi1xF>QNM34oIAJ3_PlUA>)W|I0``>h^>knT(S$d7G~vc@J1BTgZUQ9=Bs*d#uixSvuAXyWo2$UW|`8-9no+xmLR<qAgv_pAU9pbTo0-QiE+P^?|3eMl9h?NZolv{2e6a--jH)Lol#^JpQEnXBYffR>FrLv45tQEsg<I&VZ?$!iz+a71HIq;ONv&rn;&gX8m+IR4wQ7)A9%0Jp@XEiU9{?GE0ONP_}=)*nh@CTFb!02K~VAC0J8VO@2D|*)UmlaFL@Bp(R%9_`SKte`Y9i1DhrForS)Jw<PB)7d!Gf}<QS-8p4x%5_W+V&hW8fQUd8<KqwRI+H8QvjdO<E7f`-auQ|H=f?kSG5#DRVSEQ*UZIs@$??U0LIA;x;4<G;g0EWA>0;AsJZ=zUVfyj3d|ARKPyI1SEDFFe=Nf<FQpUVA8Ya6jt>H?pw<pjVJ>;8KU1K+O+U*KHvNZ<7wUsM{85H{nK2zh*7a0(!$QDs`|0coiu3icoFIzPOqZwv*TbSr;5HWp7>u=1_SvafZOu&ra|hg4@d_JrPvcIc0mv&^0q;{a2obBo-*Kgu(gsnbj4JE{k`)1HQZx4#Y009Y-ncn7B%Dzo>>-C>d@*d-_#6P@AMr@>2}5tA%2G9ujQlG{$l^Vr^~RW<)GLirXhKixtwH!g3=A>ua|7mxmrZ@4AogQXGU-y_H&r#N*h=Ltx+ticWH*v{pLCs?n(5>pP3_wAbRqtatq3viNtTUUs}1*m~?2mmk<?)*HpJ3FR2W2w9Uc3&}4C$b21OT;$Y6N$>Ms6K=sZV<SQ@K?b)sjK=H+(W?u%q|z?k_&r&I!kXzSX&=&N%1uetn?$F_D{^C35_HBLURYKV--q3z)O%jAdXo}N$v;eHP8i018N5#yV4uOO5$z|>Var!L>$}~#&<9}Xkjv#SdE!~vtU@0u{Zub)&B2O{e}nfk&=b27?Yek(hJWCjj5qtP%dUXKdDzF^?m@e+z$#_{iV~&qW|G^J4qk(RScj|kP90nGhvP*B^TAFcTRoWoN<7dx6adIBaVYsq+QycGN+sYKhC%scQv3dWdIyIR;|RLdl|<xAYHT+J={}*LBW}{aTT<iQGt22@m2g;LM|m*6&Y@nkIWHeu?GB{$SykJM-!An7)d#wO9{8-Vv|}8B*LxAta>=$wtNC$OZVrTzp!}kZ`BrFk4Ob8AbsD7B^wjXsld8uUMwIX3dD<5DtN9V3!Rj$7?yMS4tCV5BdPGDVLhIB%Z|9Bz;nFWyfRYLJ-h;^Q#w*VJ<Iz(B{hd#H1A5Kx9BsJJN&9M1jT{cErN<E?GC&u%t*TzbHxY`Svb2cBIJL@nbsL#+|B7}<B*{$9$>h6gknw%|TC%5>VGPg1?Eg1R6K=1->T`TLdyA)*30ro`oha6Ih5Pm40)hrAoPU@>CK;JT{rY1EYKMeY_x;R!MiB&l$l@va&$%G#+iWnV&IPEQ48SwD!fX26;7iJmGw^1K{Rp}pCT5LBg!^6t<EGiPN*3TjAGonpP+Vl+qcbvrMdf3t2%<kEz^E2pIiwWsDrE_uS(FjNYGwArb(dQ?IFR{!fG-4LN`gk)=Xm@@+BWEq(F1-2MhyiD4md$<*mT}x_B12~tML0ubYn^we|#ikmdG))X)<<nk>RR7x`+s`ZA}->EfkD~Z4g*zz^Qn`#E{;B8^i}irQu5J>m-h^%tY%5+M9?To)Mqc2oztMV24`^n|Pi1pmbjwQxRt;K`=6?xeVPK7`$Aw%i%upO~gm)4AY9WIxVS*5<O?KO$?v45ZAfjTk_`D@|?ktFJ~AfOrWC#@-+q+Y-0Djp+huFFi$GeKg0Lu8tBhwNVRg$KP}kl0GSF_!pz~6KSuFfjW4AJBKwSYWaAc#-(b^)ebuZ=D}P3K^I+wT4s@3aF3-1{DG6mL$tGunhGoyy@&vh~(~Cg&;0Vu)sPW8`<B$QP>*-fwaGiiX0|MPV(UFe2An*7d(CXf;H$)fh7^*JCYZ9hv)Sl=*-VeLgLDD{To6&P!<{syqKwqpvXiixs%K70F3~1<x9c?MSQ!&9s=)caf0X>dm6*msSr0eRcHC2#p(_~dCd~;H!$@2>w>QYf4g{>at_|W-SU`d-xtrSRUB>*ZHdPe*x-nx~*WuyML$;`Y9RSsbQ6Q%Aw1?^Vxzav;hIFeg3MAiFkI63;fI4NM^^Jk%`7k~;tpNYh(42-_u>hh4hxs|)!BO;JEhe}q$M(Zw2Ox62Y(TgW{LsW?826Oj=<|g<##5@#BJNkhOTDI$)g=}zRWLO=X&e7^Gp{Ab-G47G#u*90rLsm{1cTsD}pezmXpjn96!6`QYuUTOS#W}|wolR7TPNPLmy?x<7hsb_qVd!@}(H+ooM{oph4&gY&p>%&t)+z}Z)&+Ux0a5*G9BAvhbwWDR!!^Q4Rv1y_)bgd67-jD9N*c^kx-sKJ*Ggkb2M$!~g3m`pm3%KfWBRRDhg{Inya~-?wAAHHxPxJFAASj0v^*<pK&X)_Zfl+oL@iw7fR9cfQx%=a^fpFwsUGxVPHbos*KVz*L*GxM9kJ{-JXC1p0UL?b!<^n5ND(%JpP9G_Vg3zJQBFcVZHNh%73;VtxOv8tI5<qCEB`!BH9>UXj>VgahyI)GWRaZEBZ$Q8k@uji)k@Cj$MVJB*~bofM|HKeM5@aX?SaYf({y}t#jI%9Xd{a*D}UR`EB-iU+18EM?BY}=7<iyHih?i|)e-YS8du-frWyWLPvQMCdFo4UwdD7tB2;ee6@x_rJN!uc=woC+uZ;}-+*6Us^atxP=!3E7xdFU?Gs~N-FJnd`JahAn(df{VT^nKPOofSoLWg0?=5W6>ep%xgs6g*?nAWIr`FltDaXRWI^kbdGuj?kxM-p;+PlL`?5x;jgxb_Zyfw3E|cUDTbfSOxjd~#$?>^p=grqE1Ar|FCSt!#pv^@UsPU7zNjZRib<a0%2fJ`oJ!dK}4IgP;Nve(t^7p8yN5oFlqq=DVQZELA)s%v6W=BOM4h%7?k0abGt~ihNX5!AutL6L&^v+4IW6Yv{DDMvaPW&1&#_Ih-)Ezg82pOf8`&CR`Hjr_R{bm60IvOTQLfPK8Y!l7pZzlpUM&oR3Ret5G;L@Q6ldQUHU2>J}fbd&2A4?FULJ+1bT8HF#|aTBU*1nAB|^6Am6Y8Tn%ic9ViUo+n!a#K!~>@yaNV()HpS&@0<YtbM+HJ7m)b0(X2=|JOHftm8|*iYj3uk}QyC2K>i?TEBWdB-Ed(9*im%@8FWl)$GsA;)zEq8lodL9pz!G(*rJlB8#id7^$_IQyw)*?`jRd$Irw^RYFhFB_*Kp8wf1`|53s(BjLhe?Ryy$6jnwd4s2;bqB=`s5S?iZlY2RBet0tm_YD+e1oW2QOkf;KCAMBAs)J_v6%Fgk;jCsRZ^wvwk=jp4b=^Rvb&r+7P|MM`q6#^kPI#%bl8!BRIOG6$8p8vfg(<slp?*x_0TTmyf)yv0%#8HmcbEr&_aA7gIm|k(B_!E*`p$Qp_V)j!97Kw_VRF!wpGwn>*-d=d3(dxG=J@P}I`Y;EfifUUM-c)d)S|LQS?&j06>VL<`twt&a4a>n7b0aPWw*7;1NT(fw4XfET*u>Q)Q5n_j^L+a`0@=jCQ494#xzS$Y#7eqm9~WlxXM<c=-8-6g{@JsQDmNu)&!`N02z>v%UGV-IYTE2TPbpOG}Av5p<Ej4&8sm{hY0nYKdhvFZ}03FBhYmRS4_O=K>fyB!hO>cPv7F27$1$!G4`V|GMp97(N){d7nyjONLV_4WIiLL0k%6!Hj!5fAMoVwIaKbLTfmv9N|Pgi&{Tvj*f)Z)drJm6!;LX`mhBoAkP!x3%=_7sv~u$xb}B(JL{H}^NH3>D%e$AL$^B}!Nz?56ok?NtV2>lz4XQsw5Z74#b!XU=6g6I(K`V?(4+f)t+GyDT;jhGkT!i`9qF|Q8HBkfCz;+r;`3)|vNztSpu~r-*&PQ(iD{FMht-poiW_r;x0p7jx%^cSr5Abm%ywmeM6{<&AMo=^l&e%yL48v#eQcQB$49iy@&*#PtBr!zL`U(_#7<Yi;B8(*(30*0)K1Q;2B~UT8zXirs!@2i<kbp?aj9c?0)Z%&Ok-{xl9(W`M=oP<EU-X*G4Bn1k#Ti!K6C{cxJV~Ke=}nZEwOFw_E^{i<kS&#SZiTnlcvh)^BO<2<&)qpqdh~%&=7$v8CBUo_ybHRIieJM>{d740?_An~j|gO(0KkDt0uKDq7+m4r0LmHPFuRd~Ycq-=OT=j}NaP%2xyx|-^G5CGt>3FEC0X4u6m;igP?(VD_fZe}mxK!0VGk3PmCP8m6@kMLuWBkl=x`1>_(*+7P>aR}i5*UGz`^X!Y!ERXAL=OOxG|D%?jr<!4||!EiJg#T8e4+>MFHU&E=c^tbV;0r(~C}ITBoBMM)f?rQM5rp)1$Hh7)?=!n0L?jnb0{oH+peMwq770GNGf@IOV4>sP#i%FpbzmNk>jSTs@5i5rwi`R2tnw0wB!H^KY;V6&(1qed2aXT*NP&k5S#M-$Q4<>Z%~`xszp+M|{Q8*{!;vNxM>52X>vv*E|81{p67PyiE!T0C9I#O9OEDu)$M(M#$5WHrxSW+Q=~1g3!B+QAptmV&k!Ce+q0&SNoSk!A2j_--J;rBdQ+?0R=<x{$WabWhG82PLu&{6%9|uC@OER<|!BPFKRWohr-g-1CVPjmkLtlFL`(g?Xz)860^tUtF6^rJwe$PAw2d+Em|#7dXyCX6DVs5xxN6V^~AtbA6T)qKD%V#WDk#Wz@fATqPX23eX@Jpt9t(A55*x2_?87Ouf3EC=Uj^~)bt7n^AL12<A7rFI8N9<Glnog7M%Vz4B=6kQMWx%DIyjBoeq_~U*o)!L8-q0m8lWRLmD2{zAxWr51r5$@M+6#<L#P`PXQqU=b|Q1P!wGjT**!2b!;{t^Jgx@t>@?%M>NYso005EK|nx~dd7831#^%^lPO3G3pGU58M#obYC4lXrNe{Krep!}7LEAKqzr0l1iBbn*3Cl7&$3a>Hz+I(<}*^zDhs7adip%I{|_fo1^-c1p)tDlfS~C^+s=-eC+SfE9;UfA$UPlHPq-?;`{bMUi9q%$R_JJ-$g>8beHMfX??YDUsNec~er5{9f-{Oj5lncYqQW)2ts5aCCo)WB+!;Luww6>hZ;tko9~re(^Gfwhth>p@Pg9EPCw9wGqM+qk0;QM=_wFbC(qYyUIzf)2swNPf5^i$ljY&xW!}68eVs?K=f-I6bCav8o86am(4p374<<2?PHWKdf0pcDE3ml<b>%)<5-ml7hSFO*v$6n_`ubR$W{evmsQC6O7E&$lW`h_v!6n==WISgzG2<_r2g-|p^%UxE0>oFK66Fr?jxcpjb+k?^Dp`F~yrP;~qO;jI;f%%7&oa1h*3*r8mtQbX_XJ(5UGCNi~?a=NY)u7&dIs~;dZE5RNeVtkK9+jL9mhQf3uX5qW&TJ>%M?Z(Qlf`njo9X}E*x*EetoU;dhSqe&_k6=(!-6}4zWoCSQkGBP@r5D{&>$~SgFBk>FT(8Ez&=-3Y0{G5e|=5CVT~(f@Q(tsqB`P=DG}~+X5kqoXC?%{MY@ITK2Dv(2<Z5t7{!e|$PTkgv22HrI)-(+9ui0R>F&Bnz)5g$U_X~o>Coh?FK56+$MdZtb0sH4st?AtEmk;<5C*{+_hEPC+f;~scp;j8FVU{N{?+6KrY5>!@VqIO_w=zJ+9&n6b7z1*SX%y;QZ&mkyfJ6KIJ;oPDg%9~rehC($RZdJ*Jk=f*KjYSd>N0GHIu`CCxO^WR~+m2Ot49%oQN0?g?&Q-hW9A5dMKOVc7BrY8fecY*o-@&it8j!P#04k&~{^-d;vOfGZvKnbu(p-C)@S?2@$ZBudV_Lxv4VZzS<|G&wWBrU#zIKh7fb7KOrtApL9(~^nLF*8v=_$dO}po87UzpY|zvpsu26F7NBNLx=N3a7_-K}@R|c~g48!n9LNqJReg!FmO}MvZd2rnJ0yAAq4;mEOfF?`;A5?!<#3E9%D@7&&kn|i^%7~Sl<ZCgq9j;(Q1(K~DsM_4d%53}l>*Ex#mSjIPEDH!utW*D0?DG_M1VEH9WIs3?#jyh;HIAk@b5)}I3cY^K=1weL~qReI?}eKg*N{sPgoC~{B9LH%GnrcQ*12nS%o>6XN^XS_5{Oh!df{KNrsq>#1os+E@DZHjgHk=Y?<hv+MJYJXqy|e*6?Y`*nt#pJb|Vk4QMcxpGJ!Q{C555E>HR{_vp$1C{lFec$(Lj1_@|<nTno&KY{F!6&X4y;|tGqZ<*;QqOUk5=lz{>Db;!By|#~W=Pg!mFuAmWJmu_F7<;L)9!Pk8#0Na7m+4&O6rMs8#eBmllTgWF2;;Zjn8INV*r;XJ`cyc>4P3ieL)z@Sx?2o2kh=j}kpY|9B+~0;txEIdcf8J&$o%d#&Ne#7nY~MeR1aR#-RVrBx=m_Zt@9gEq&To1zcWw*GjtHz3v_(hQOL0$b%#?D$4h+BP_P6PojaEYPL)AA5WFhv5QbQYN5@Crk^GY095dEPBN6a$gxv@MWE~MRP|SjiYdg&@6NtE+&yl(RCYCMJpknUObzq0ITNPHD#JTxQB&n}HN&&1+29bEXP)Y>*M)4@_rRo?FO|y3>RYr6P>hN^Bhs$NUgpsRw)@MdU-4Kou6>jnMYzTvH#*=Va&9VK)56zOEA1<clMbtzi-}n?_nk9g2i|X01sN>3u;_P65##A%yfK(?#IGZ7k>q#C~{#CD3%_n3mCt0qN(`>lS28YrVjqe$d7CkAIYwY_Y=yx}oz#pXx%5sJHzo4?7!Di7X26pGaJXruTh5U05Q)2otk$somnGRTn|C?|_9Eo{F!VOf3LG34Hy`k(v*YHNbuUtI<0ny-ackl{&yA`9H)K_s;x<}Zir1RH>F^7ZoqZp!)Q-wXb%KdkT)l2pINC$z2Bk3GsdHgqUTZJAL<|M|!b}SJdBYK54gaSB(V{XrhRBVYPuF^z8_{ZtW8jGmcnz_sdN44B|w*VXf8dL`0_4iBV6eBWI5{&utEGeMQE~>A86@p>1Sr&Uz5n*D+KSFZ52RXEpQPdLbejb%rCfzJ?UO(iF^e2mHZ-1OSsm4En+M)Ew{F!2DPOq}%-b*G0By{b@xiS)Q6|lF<y%~FLXk|A)ouTOK^c$f3C%(qs2JvM8=0>qodKd~9`qk|{T}cW?(F^eZ26!z5_<`+JbexU$Pwu4$RiPlg<qPE;Z6+0-E>!zmoP6QOGV}n)sYF9fPY7v=heWIZol7vqGmFUsmPdivOinzvO{}1E7+|Yaq7I(tC2xxp;u?o!vY>w|a#Wvi;Xpj$f-snOsvl^_;f!G6=g0Dynkd>ohlMtt&d#A2V<;J+Q(f|5tAZwiXM%1!VzvjHf21<y>|RbZk34>Sb@2YvdF`(=VSWaxmLmP~f5n*4)8k1vK=To$bV?Lv8@0|UF)2~dEQFLOeLq;j0o41LD82m49m!u4Ak+hRG+QGcT)f#I#(!o{_@qZAUdK?Gi3i+J8S7!?jq3z9r<CH=CR2f%NQmofGE0RM1q&+5YQN{q2k<NAFuW+4&zh}&Rd5MF&1?w?Jdi35PmXPSUH^gdpT9jV6db`a>dz0Ung8(mh;9_oTf0$;({)afAsa#Qi}TH#KGHq=lU9-L;qT{M=eE^xJw)%QW2b9p-tL$}@0{qTA7Zwvbwdwm4TGCN`KTSTu^X*Wr&k~us*1}EU8Drb{}iek7oJcuDrJm47}_zp1eOTY$`iQ}7_oxm$GiMmi1%5`<bH*lQB2mOK)exI0*ql*K+QbZ8y&HB97#fq5dCujJb)@@09I2u)H8~+5ZfwK-WCp8N>rml>Gh>UQ8gwK#0;v5RU^!x1fYK62Jf&ngxJ?*6o$+az}#@H$^MR1#Vp`d9$P47?YhwtT@aXxqf_V-F<6xHca1y5Z;!(q?PVLd$syEg-Mut;BY;GWAljaI6of&}^6GuGGFrXOcS$iU3e%#`2PKF4YqzZ~$fKYXE3ueyY6I-I`e(s60x_3+)0HGhG4_9x?Hu=_SI-g|AkRnYD-1*x`50MH8pb(p6$-1<_b6^`t3w7z6+;{1!uKHw3K{!#>~Syowdh(aoE*EvU6@ZXAe@)Fa<G6mUB|?h30N{}5lErML^aSeQ7~L5dCe8zu{4&P?iHO?mrEQs!C9>(<^W%Nf*sq#&iZnm;+4aW*>7-C2rfS2;5^7t?f6OX1_S6!vNTF&l2mL4DMU}5u?O-8r%2S_%HaKt24jYd)!dVaWR-K^+&0Frz~vHQ&pHPkT(;Yal@$c|z|Zgad2>p?>ihSho2EvUWEz{s4}YhV;e2CMRA@aBH27-|qCBdgb&q<g|3+Xck-}4yd`O~~B=iI5`?2d_&L`P7dt(H@#XDTl4-p^sS?hwC`$j4uU#Pl-cyk_!fn3x5cM)LzHoH+G22IMy+>BNLL`_~>|DE20v#>ZxoFb#$_xO`aGLApY>`*ltL6GJYsKib5vDefQ^i{km^`y4kvV2Znq?*OCjaBaJ+R28}Dbp2n{a}l2lYt>tQttxB*1+V#9U~KVt<8y9Ks8+LNA+^?-C?!zsVKxGukU&ZIBWa6G|DnP;zZ6P#URXOWew<z4;+hEQ)0X(L}Z?(-oDSpjW2~5xhnlg^SFSUUV<wO&)OvU&<v66c(o>*noi^!`i8^I$lfI|@YOC2LlWbEp--0MZfiY&+><?G*iV36G5UFyKjqC9^hP<**=bNG7H-$V;2%a(c~ChTF*i^B*aBL<ybL)}IsU5e%k%o~d7E773;3o%r~UMc3@upzHs&jR|Mm6hn?U*CC_w)QLw_X%4+IT17<SGT^EgoUP(L4-(;b5NUpUVr!8swF8P&7w?w>eVkAse=^&G@M**VST&8AuG>$JAoe{8-JJA|QU-t(bDkh>E2y~b(!4+^mg-#6VIm(0`4UK=pxo2Ydb5AMziFjhCjDcQz{4EG4CTXcKjl-~q&38uC}MH~yWb&;w6H=ZNlh-!J&27+Go?1qG&tD-{H)9eqpORsA5zg{(K?o}Zls9|`o%Gc72+3+tEMu1uQvo@`|0AQG;8DfsFJy@@@jD-#&^Dh?qI!1#l{i1ILq(l~D*up}kWg|M#>#!A#_)vs;IY-KJ?z;4?r@~}EsxZ3<K^@eIDqI}}PYW{bsu-k9z_4_xA*Fm$B1_gfke)U~^LN!h<9H~mdQy|0u0&EWkzwAP49#>8F(+{AM3$pKu7{eea%pbp%(Qk@H&+$?D4a!dQpu&B!cf0tHwqQzqJj|=_OZj*^&k%HK(G^2Y%9SILK!BkKUSw)O+}E^Y&mjy*1#3PR(%}@sI@VP>`+HyI18BcWa4(z(e$d~PVv$>u4yNZkIh%I>s@dG1}d?nBgFO16sS5?RMZdgQE{V4a~01ce8NDCUbm}ffr4^bEH*(&^hy&8lgVh#b_6<3utEm3rE$B|w`DIxzjtY`f@2f#?U)qG<F~{iRe1B)0+Ci|NR=bHJ>!G4HP&SpI_Z|7gomO=<d%oL+4p6ABDankYVNqr3q=@oY`yA%v-pL-KnCP~`nmhuS$;vCIdw-7=jj^7-2_{x%gK2$Uhe7=JRCoYVT!yGf0DJW=UOBgo%>_6cQ{KTiB#H)M<pgnZ{8e;xqRk;<7#r+F%p)l-Z+GnZ$4f8<vXbrARcJ2iI{YFP>>{I8zYf>v3ri~U`OI}^c!xd-DDL_t^jEc2NKQTkhsEcHcwM_CSMSPr1#5w5P_0N=@bjx6F_XDxP)B_Ys~do`}2PVIeb=ZiO9-nL%HFS)NJCNlz0wUFsC@2d`iQ}x<|gDq1KVSjCoOs@9_6`-)vQx64jIbNUwj-`jY#=>7ue`LEI8ziJQIr^^9QH^Hg{uRWVV$`kxh+4^_RbQ4$`x=}jZHqk#YrMG;;p^bS)r`l-^Iv-~c}K_M3dl4pgTAs-tfejyboii_VeH<iI~3Q=jEkvgb$x_<WX)fAUOz}WC^+vZxvUcjTB4#SJwr}dWHgaOd%$Yef&Uu)jamtnY-C+nigh8jnZg2Pd3&;T4*3s|50*5SCRW%~b!rNt6UDfEwyI~T(1DE-{faYjx?8M}w+TjFb2zmb<Y*vZ!tq(@YDqcCw;!W8oK|B!!3*#s107HOLT0Kf{U!xw|sQ-#VVjHl-m<>L6dG-Ods*}$JA*OR48cd$Y6+mr^DME`*&aY(WgFbUL$SPFd|)P~nSeC!;IA%_JRx=33ZH8j_n;?Q2N`OsPlvU9YO56`)ljIw4?sHk5G*a!4LH{Zv|Pp-hKpPK!&LDt2=0eMo_<r!^*zTM%A@X(1JI}W#<9$n#$T$?l`sUAL@d!1K03K>=|Hl)G9EHTow?^@z}ru|$rj1+)NF#?<%OU(eKc56Hkn=KO8Wuv_Zt%+(YJ#V#I&>Sqa1**8)O9~_$Q!Vzr8go(6=ssZ5754{vQ)Z8d0>6Cudm?28D5toC6dkuNvYkbc{l2<E^^9&$W}0_#7vaPM=pl65ynz{eN9_9|Am-dR%Bbr`>n~>F|1v{@X24DTzE=YYmVFEps2gF~RUPNzrlm^T#2WVUo*O+b&tHzO+rpdxs8yx!cSN2strTKJV5ua2cXrsb#1X@NKIn&opa!*Y$q}xvs<gGp9IIxn_vHSVd%EYHZ3$#&GrfOYd}?QcA)@_tB!Ue0#_k;|1xTcwW?8ih><7960lL2PL0aHKIyI64!C(9L@>$e^U3{3f?ExPlG1x2saMVA<p2P=URPd7aJ>d1sa`0Yz7)w!wHaC)B$2$2Alx0^63Lt{FePBfI4c<@yJPReDu%tyAHTtw2yUV*k<zPNbO;S=opW>L)`SO`(rYGKtjc>x8hhvSFV4}2sXaTqK)le7TAgAP}$NVl23kRdBZmhOSnYRO$9keEegav{iv?sm4ALRHh=YD>z?-ii_4fO>a<)ERQVwtbDeE!_c*fyUV2c5OitN4gGi4yC_!5UpkYXP*qP>DcDdqDfG2d7H*f`F(sZszevSvD(%m12*zPAuZE!HI0T2w{4C!gBI_KzRMXFTtcHTFamYu-hyaqdo_@M6Uf_u^4)+W5!>dW3dyzOYj7~VaQV(XG26{2Q;Ri7^!G6JTYiGx|g^i+iA$gVYNhlnYIA!>TxYzYR^!_3Dy00g;aTXRKxkHw18KbUn$|D@HvC{$`Ex)DFymSnh|dNq4v+|t=R|-?!gi65+-!&8D<;!D`jVG2CP+_SE4CfOcMmkm}hk-f{xFrzb1}k34~h=w6@Zwi-+Y7<iMqa`W&Cb^hOK}2s&0xCfCp^rBVeQ)G=;qSt<&Az~BX=IR}i#B-GTot8P>g&Ae$dNbn9LlHRD9x%_xQU!}T-hg{skb4CvWn^{Hy*N#7-JpZz5L?qU_4*i%&%wVz_|L$HvvN5g|-1}6G9wl-`)^K}P;W9Y#>f<&zS~Z;uD@k}@lY9^Xdn8IN0=mX3w;!x+m|12Fw^Rq5%wItmN<JFB&I#zJTM4b3U@)yu{D;W$H!`HzE$yjWPrG&qg6DqQY`B-O5rEXLxg;6cTC)5uxk&z1B)FtCw?(rRVFbCXbFG<2776J{s~$!yQp=Or2}1Qvk$C_b33R~aitIKJTH?e_aJBX$mo}kwM~$Sr>H%ML)H^WG=XecWy(w}dl7S@*jgR}_FW`o{UAr+6=v4xq%AzAhDMbJ2Ps%oRY&e22hY8loUv}IzPz*g={3b>>jYh#Qwxo+23Gqxj{N@))tGJv&=8p^DL*!waa6lYmwi%rQE>K%MUj{YwPZJ6Xf^EI*?0PfHh_#07o*{sDbIIRj5fJvyP^27%5?Dd!R*kxp`|e|pLi)$(Hw@J~CRmn7HSIVihgl3rmk`Xoz4C!~rjf|P;0eKi&L%nJf|@c}P}RYm&k363)Bc~3Ppd<!y3hn|ZadGU&`_nohhnx2>warwFIX2MokYnMPz--MH<6uW0{GQmFR=K**dI|HbgJ1Lz<IJn2Bo?tc6=}oq!jWee~#IO=QXf<bZ8eFLurcH{*p8U>Vj3bU(VBI>Nrai#%h_85o9ZE74w@|##^hM`zkXu1kQ|M&gtk-;4M?NjTms=_<YlnjYk3fIjxgB=vYQHJx{rxc?G^$o}nYk;+U9K;RiE=l9>hcjtK+7`MkVQ0gi!@PmL#-)kBx&8i0I+lGIj~YsF+`XY&8-KzJYMJ^XGq^BDfvNL2uGO52|kM3!GFZ1F!N!v5NrhFbF0jWk;+8DJr-Ge_Y816hU-9*w@lnJ&aw>{9(Ps4w@>D3XHSo!RH}baAFa7UrnHlFxGxm)gLa%LertJjZyTNP%H?B9IaYqBLnZ+!H8%5l2V#npWtUY>)eJJd~zvhqS;(Jf{*cx^Mu_%XQn0uc~V1hOIKOx<?kHcX=dfFd82681>nZZ6K5kOjq=%m{}6kE*IA1l7*uQ9NZ>;ui#wi8oq%MBIFR~4!#RCaIN|e_0~ZpmtC5oJmMFoYp1T{is5ncl5@FVvckgNL_{${V5ARll9~WTpy=fUwn^OKZh~-re2WBhGzL07D-g~}q{%!i%U};=C<G}6l*CPYy&F7vF)Uo;5U<B{#y~@!(#qRj+HyTUJggQ*tJjFICL63(1=oCUH91|Y=|O^4aRdWFyqe6@#sdpYhYuThZEUg0i9KYK8I%4~SDKAF+pL5_<dM&dM0;%(iyl(lkViCMCOzmj=c<Ctz2Xssg$;l;Ltl!NDJdbghj|&A5lXTwvqj#Q8TC-wRP2i<jQ5$s$lMQjKkQ4vxX-HyHa$#lNh?tGVtVR!n=aFBdIX_dFE+FCJ4M!*b{!OTpca{mZEM&_Evf0Oe}{O|74jqHl1K0E=)(G~50&72maHNaG+wUYnt-p%wLiv%gn4*9&L%j?T!vK+##5+M5rpzF1_p&`urza*FoO)UdvbBGbD=6^N!yLV@hs5muQ#Ei>cH8fEd_%Aw0*B)pi`kFfqv~$=9Hxq%xesNSRCv?8Sz($9xud=vCUUi$hfjmpmPA#h}o~e5t-hg;9?))I|EMiCV4b&l=?EllaYPAnh>30i(6GCLuu~?QD#xbK4%pz`U!yKb0{z|Z6Y!(-w{nHJel*iZ$HsQ?ocO$hpTC{oqr6I$Ejw-@{OP)Lar~&O5f((1|iY$83=TesVCAaZX8}Sh{xb(ht6x}M}b<`FO*(+#*u{$9|9=uDO9r}jlIJxkusv#SkgxOd%_rfg&<=Je<zq1di&+i(x@=SvWhv-vXcQzcD9sgG<l5kEESljD#F*wnosK4>$#~>!`U{kNL$hgy$Q7!1!w8Q$CVkC#aNq@T;rEkORECo{nWJa@YqxKbn|XxNe~7DM8Y*sX5<v=1XIoeGTgf)D8^VoQJ4NqKr6kAK~YtxP_OCRM7s>++R9JxE__`6!bA$N{%3TuUiC@!)pg`E<ST#zztfK$!aRCF<3%jc2jG#6q{(mw>xu7xvC$R}uAh%V><#Xu+J?HJoUuC0V$!}uLO;o7qB;4EH?9}Wu(6vCosq9~PT62V)PCod)r4@py-?S=O2$Iqa9_w$Bf3O|P5aqryR<piPn84_YNl^d6I2aeB%b{Y$D1NSz(BI_28yHr3{<JTJKPha**|EIYr)pBAbc}6t=A+<TBhA`L`^Wv9Z1ux)kK=SKI836)8@Kyf(GaS+{M-QAJs9Q{T#A}qrL?|T<r#(tNwR86h>Zg@HFQXpYj3b9P(XD6OOju?{<A+*T9SbK=39wwgIb(8|2|v0*0XY$+y;;VKh=4Yw*Mk31?fbJZ&V?#`q|1pe-X(lWuT4zMuGX02d%$lec+6-|Uqq7#cS|C3qwq+;tN&hwIA)Of7Hb$z_Xl!+g10#Y&ln2D#(p2aZ7`0+aONQa1H#@A6W(meFRO3z1<la;RPves_t*IUlMD@}ZsR$ZIAB<WUY+eecnZKhxLJ%CbTyLW3KeoN|kb=2iINE7HN;DjX4C*X>?~Ch9Bgwq(RZFJ*E0Pvt6LQBxmavVPFlW+_I_$*!Rmcro1f`EFPG`A?IaRVZA=SGo`CZ%^mOA<rA-YjI{bB*{jg{SdRLkkG?0HO>dsI-pD`4P&zZ**`hsF}zxB4x56M0s$M|kH$E)7@po3DLcCWL7X&w_#AaBZ;0C&#)oFWbRWH-GW(^AiuiV38(o&8Gg$PKxRAJaF88wzYP~d)ooI2O;e!tsoE42>F#ecu3WE%-z<nf1#FJnko@}hS?6#KsTQ76o=Wp~*A<X6v{u;&XJqF}W`*QJExA6#DW&)%g={x`vtvAEe$ROqH!n>+DTE-iX?Nogm_VO%NfU;dDROM7hX)R->69<?OdIrLn<#gG~Ei$@}-EcpHkmucIg5-2Kj@D&*9(o(7J$5Y2`>TO<rrb9`6`#dITtT)BadY<zFNfap_G017+fAvYqSZvOREn6GV5RRK9N++W_?Li12b=oA&sngji95_!=95*%q89E}6G$=I!6H|v0AA81KurLk3m366&x)Gg;dG_VIn>)puv>PQW`88Pof3p6ba>9BNV`qG*imIa<!mfoDrRs!2q)P*I<^&rmoPS>43Wm}#Fc@_SV>jpf9&-N?Sw^`QO3!itJQ*`AU+Kpvc3$7woBvr`!df4c=o*DXzt%1^MWySzy+>loYI#C2##Oi;svb25kv`m(N^Oq?WbpJ)+Z~BwzdbNU|WhSBoUm6Hb0#_q}>IOiPT#j8Doz;ce8>B`!NR=ZcD&u)gx*h1x{u%-dGXG=dOmyM{qw4JP`d{cAUsXwRy42Xz4?;W?4VZM@-<42aDyb`$!URjBWq^GKcZ`nx{b9=Q3{Py%pA@(wRcv3D}+xG3_ni-0grL7WQq#+d&YCe%5bbq~4KaV;7~(8Ti2z^Id6>piBUdA4Arnn~XjIAzY@0W4_BG9#ug;xj`T*5LpW{Ijwu7@=_tKG>~;He{N^~bJLBn+b0y_l4<9QZ~THex2eseF_2J2bFlVG*xCagO)LjEb4#surqDbE8jv8!tCK$jY!2CfDl}BmpZae#0OiG`l7OfI-A-Q<p-dyHpg=&_9{dyvmOinMN|Z3qV{mL{b?YIs&2A;7tG%OCQO0M>b5O8F3K%|Vh62ELN*@~Bg3&=bb5~5>&GWhWecr15)~Qjuv38WgBBx2_(bJL>r{sPDDDgOzQKZ03nudq>tIwO_P4s9l%>@uDoM!eR*J!v5c=w#H(sDvpKdr`Y*}7hY9C{m)mc4(tcVV{?hz4l$-a_!5yzO(b))<V;NI&pu&z6=s;DEwB_q^4UP^_lV0y2xpzqyd}TXYmt7osPs0fq{qYt^;*$+S=~Y$G46xBfeqGJrYU^pD#BWnqu>=~yrWv4;A=d^9i`Nd<BGLy+iu;^sAEP~zt4ivztq)g7X~zi8gLAVUJRrJ+VpZ-pJfbirdVvcEw|FG1xGuLmMgVJ^x{<b9A67%_*k3BsW$HxxENRp%8s`endj#?2SSA)tFKv=V_o<Y+V+?2Q0KGPyf2OJSH6#D{4<j})|_Fija9M617}61$xHr{9pvt;1mVs$Q4&i%o%ZBf{3f`GbPs%CZ)z+w4l$i;ybA+Ll1$5)3kkn2QhY=#oNbNIJY{qM$Lv85`gtCb3wTefeFng+N|@n56x$FuS8sx~Z_8lFT1AQpq6Kgkfd;BZV3^VX3q}+olH#M6=-7xL1dzDBodACVjTDR({_F37vx|Yq`e%v_cq^Xh~{a65}GAT~~ZP1djhfw)F6Ogb-87g-JX#H{Y2YSCSFw(%v65u(^yS%_5I<;kg#3u2*alYFj(<aY#fXgHp!fK0tesn1=nWu{k3S34Vahb4feRan{hF);D40^h}lU2r~K>>+zI=aK6C_n<9lMr4(!Sk3)D9R^SBCLfx0{eh5;=LWz8qI6rGg7@BC>XbavIl*tQ-ieGGc9kA!?aYff%<qZs$t!H=x=U0XTY?-7&2<<S(weM8392i)?&cfnJWeSN1gIn8wPmxyNTdd>HGTdN*O?e4`_&DOxIIohs`NW?#RA&31bc82C$d*!%=yxKDGW`EC`0TB~N5459ZYE3TeV3r7g8N`DHa9IuPJ57cjm9JSkI2>%ZwKI+?>SSjZuVgkbyS<==_pj(3~>TZQPS@L)$*MnnP`LtJ^oKU&2%<;&-$CqRZ|Rg%%h3;Q_SgsAU<M>To-R?em!!HskeA~-LDCY?u1K_uBa47Muib^EXF~_YY;o46U0V>mX|1~BDhznq2rK<hj3E*Xe+xE|F*_BEoU!2nwgH8;LlGu3L_}K27NQcU%2fO=RF|twPd(IH?_0oYUe-6>Yp61<x&*v)@M!*%elc|Pwim_x1;86O^4HEBQ9%CAVqL`1;GGkM<Yna#QWi><Y}7io#i9QG^MJM9>I;K@WfEE!)&Z`s7_CS1ua~q#jGCu&56jL(94+K_@R~-FRg}b0L~zxo2}~SBo}WQzS2aTd>qo02ZlHn04{n0gG@Egj32Zt&_~4sPb2xixTR9$g=HK%n-FS)IuqJj8C7qe5n=0mOuNhLo?7HvqXQB4t_Tn-Z|xB~b#D1+qry>AY5t@r7lFS}JkGk}@szY*$f|(DxYH<qVE!zDy0P%`cgp_kY##%hyX`M?&^fkUBRs-5$Bj32^9k*lxMCk&<gBU>(Qxn@w-C8uK`?|_;nHW0z5Bv@DV%S~uejx<GG&}aJn%wqb<qw$_~dYvnHNgOu`Z-<!0=QojdBL}3x^5tUh~kiH7iD1jo*R{%VA@s3WRK~KzBO%l<BexZ=)4aal>lqc`;$WuVcIp+jH>xazsus6{Mcg<rBclB?C7+030PeOvsEcF?#m%iy@$&tA->pz1mzO%Y4;eV?@byei@*G26mSFzY<>rWra$;+>EjKm506+DK@0oq(J9A*w<eY$H=_C^?W1>V2y2PctS^=piA@xaXS&Vl3`U8tsvXyH^f!_o_0(!%$gQri2oU4dL<79x0O5bUEeMY$U9h3QYxkQNUU`bd`HIXZXq<f6-9%*!UJ0Hf{wom)kFnVS!K4LTFWMGr+Ywb5qHZo&(%g?NYoBs)d?MpEqt4Dx?UnhHIiod7EG#V%>$~-pmxa^%?X8a{IPzVsQyySPDh5TM_MSI_(BK8OT6~J7|`7IcpNa!*d?a_0CKe~chw{ks2MKb(NIB)ch*|t4U&BqS<c47?_8R4vvGuB!k-T;UP-?6qa8gR4=yw<uAe%HG%DEyicDED^3~SECqspXKuYUyB59vK2QIIRXr|Cjn@CW>6AMpmgox&&=)JxI))O7fz<_$~Gf$nF+?((ydu88Z8k9?lkZ=|);hX<lfsFL}N7++s=fdy&T8UT%%;0O#Q@*i7ztIbMCUxf+jH?Eokv|Of7Is63vSv*sCJ%+b_ujC}D;t<*EzJiHEp%;RVSGuvi(Zj>Zr2F9S0mEY*gyegeC?69u6dQO51GaBYDOje1%WxBFwb+Jh)TaPNm4Bp)K!XRfRHRx0N^J`0;*!1NELm9Y?U*m>?MreP>P<i&9nQTJv*Ul@GOK~!G2w96rMljGm$vMSxkzLg0IESvMPhsaOMtmcoli=bTZ*M<O~+DR8PB>CX7>VgQYvQP>im&E49l`<Mn8^^%{no>h(!n??8?V$^yj})JDT*CVPBRR(p=P9j45^t%oB;D=Q<AL@1()D>g~>gCMr~8#u_vv%(f|9n5{g*2RV-+G>rCLLM#7_J2VNN(^R*3|6v31N8;z_vBo%4cvP=(yop2R{;Dei<`W*wMSxkOnX4;Xc=t*wHY$`aOuD`+(IT=dWpzC+_+v72qbWUng|w10jprXo||Y*85~-+@)2#GEXBJ*D=;M=TFeE1B${bEv}@`8VoUROmkjOv(0^#5NM~&<<L&lDpRW5x!2}#rs@V)dR4nB&ykdM44`Tqc(EsbchFKXxh$n_LC$4rQ8B8a~2D1PRo$QiR(b+sJejgUpHAbEiyfVZEAI46aN}kZ8oj<7wZ2fQfiz$>PQc4L?dNa6Q4W5#F--%8Zu&MB6viCU>xVGMGyPk#XTZJuZmdJK+>LvfAIYTXSvGlh>?NeFAIBk3Q$Qhj3s5j5GxXlvmsR6L(RDfoN)W4}m|2FU9J#@&bD~2?l*C9M)gnMzI=h#4(PNfaYAyH1Fd*PRumU1wSD7CO1bhKxC<5-V3Nm^=?vRtAI5jkrK3tb^XhAwMP-qN%lPFXSPUOw=4@`pOh7ugpdb;6b;Autp}U8w%N;mW{dt%82m50ZH`7|`gN)HjI~OO`F=scbxG4x$B}$NVwC`GeKd4Y=crR;c+uoX71^EHtkuZS!hTj&EppJ4gS%Xc)e2opoo-o`_Qayyg_nH+HMoLmI@FMfE}^U?8Ud-LB*&Mzv9jUSE(!zoQ?EIb0W}R866Zgo1R+mtkHI@|ZHIHhAI1-?&qq=w%4CV7x(}uSO5hsMm00p4jRs>tNKo&Bjrj52w3gzn4{Y^KAel0N8%zQqU}Mg}fudwG<m{nT%pfCr+ZY9-AqrzvlLJ0~58>jZYNgr0Avo`!rd0;~1QRwVx(i18R^m&iPCgH!JMrTU*pSeWDHR9&C(Q`Nk!)W^iLsGLBg_5A3T+idmvV?jcneSBvB7LCK4nnbXC7fKrZQ(^NlT)qiCoCYb0)0}SY(c|*sG2o~cKDhso;_rC-Gr56G{p8<IZVf)z4$ko%FL;)0^`&5GYv!qvM1ncvsCSX%N<M1(oAcpP@2`${55i%}a>T3^Lcm-geNajfMg*0KX_C6oM#@t?J2CC|eX4)(4Q`J{Q3Tu1f^-J?Im@9yl>aCOM?hI}&;1L&~hfY|nY<8YxEjKem4?F};{6x6Wa=#&S7i(b7J46Q6Vqb$v_)oYPDaTHs5CJF)`Lra%^OsW>2MR>LE9mH#Qo1KMf|zi;OB4ztMk?&9vCq(?H!o24g8lZU+guI|2Lbsj_c%Qc5WVw2$yJi&Ytjds1iMdSr;mTGWTb{kJ*p~ZRmTK|0DVQ1&SEUush;q>6LA{6Uzdpnm0nOyF){$Fj|8qamjXDVvydV9-N}Q6-qpe{72@FQ^M?b#m&Lnf(00_!VqDbF&&(10@>&U6e0`<!&>ub7R$=5<00r|<jp7+e7ej-@XxtQ(bM=94<ERGmkb5H-k7@}9NTepisn{~Dno3y$XNkF0>4A0L0^d)erU&<2z(v7NwRJ5$MVeS~Hw^KAtQCpwU9iNrkzkJ4I+_-hI+DtN<8bN<H$wHqV<i};l@C8tU?jmmDKOBR^pSWU0^KYo10ctDKKuXjfA&uZDV8LCT5wPMCK-MiG*JlisED5Zr+j(f?X7-L;?=m3ivN^yBC1W}*KR2>XhbSUrez&cC5exgGVqKHn`36=mI%oKD<XkxM?ys0<ejP>le^?JL6%ueCy0WZWex@H7|0YTMYvq!0$8umaBhTuI_$lTHL?)Iziq@e#sxxmw!jo~jfz~rXnlO)^V3b&{ta6DfZ(38m8?@e89q*E6vX4X8?VS>EmeZBTDYILGO&|es7meQCZXg~(l|;ku^W<{%qzKEhdYm#_cNBuXWwju9QuCG6|emJdRD8Koeg+Vo(W0J<mPylFK<kk(%HR8kOrc16iIASiPr^L(T9mQe#tEXP*hNfA7^ouu=OiC^0N?h!}R3@&>fE8lkjgwE}10BuUX|}6l+1g&EBzp-oI6DM6o8Tc7_o>?B#{gL(W+Js~vZ$sTLo4wxIBa@`?SEEqQHy&)Z_=tGfJKNd#D`w4giqiP%Z-u?T#&)yc$-Ab`@CxKgByZ-wr=*lEuM-M6LmWO9xnRLB7;X2cUb(9pOIXyhNH@F|m?r9t#Z0yGnL@NL5<K#151zMiHyMZz!nozY_xzTWxn?(WS=8Z+<w6J9*PcQJ!iH~}vKCjmCPoT<?S1$u=uF&HRKdeoo(v97aVrSSr4UIib=<n&*1T^RORfx%K71RNhPrDSQWkmlv(8t{Su!%9BS@zK#62Z1)?KO;6D2&TJJ{|yRN@Z<WC?LPzNtx!hHXbyFHPP6k?EmIL*Da{i?&y2g9t%EnpWtBFhXEiaY2Z<*LPXQqVg(_u6v-RQP2_!;zb^8jjX0;XCLI~-Tgo!F30x86)E>o-^fkNj46&Nns!}54k5er8EVO`CMBi5EX5Y8nwY`EMiXzi;rfJm}cr;G?hses8NE_5oVt>OcBqYz+mXxXe0eO=Y{-85x(e#uH3z-K0=H&${yqa4m=x!O%~Ig_JVs&P1+H<)4&5|6xf+iW(<%`K}IHM5-C^KAgLps^OUn^}6X&9TxLrDyDVl^+SPU$D?QBaZW8bd0fTFnD#t>pCH!qh+4T<vg{@;cB+?W*lwf;)cu4`J7ZbrB}1rjZ~wV%bBIej-?`}C}n19t@XxPZf0E0DreT7o0Se<cOcINH8Kf0ri9VeMfWk#G2q)qIb!ku&B(;e{Cf{ie|irPj|ZgWb9z*(s8}DU;-rR^^^Z!O;K}D?rK6(q2)qcEs!k{*s8aKWw$a%b!88bA^;Q}MuL`?r&UmG0JG$(yMfBP(_gzC&e~Y@SMwL<;`9YTn{7?C;ets_Nt<+d))ae^bSv~4BAaT0u4#t$41i6!`AijplRBw}53J}0g$<)jHk`MO}3BZf@)<5<Zgb=e%|6T_PRN&-u(lDvde+POX5D4@v9WKRz0Tt~-z=D^^1e4^O1RM!F(YW9Ym)IqZ$z;WjZ;o7`R5{&R_&hW}9tt(;#)@lhpH_ON6JtL6N;|O==ULQuE#Q4`!ul8wzUEmNEa+~$d2D2!kp4Iz(i|NbiM6%qv$S`e?i(Q|kpdnR3+TG8tFO~zm2W-LQ)78u_ro{AlTqrWv|y*A1jMJV3YGh-|L;zLvaMqne5DNb)q&M59);70Qd(RXn2u38MkNBNH|~I#dcD|EDt2o63Ex(UOc<0Tv91$hTXO|{(&^y>AC(-gi+a9jXn{QoW2IW|@&6@OjZ4S*@{`KOfX`kyXt(eJQoco}j4dx^7T`)PWGs_~jC_%dj125fH|Yc2wJhUw4UI2oo#aib^w>!~&r{&)%CaO5S|Ihbgx7+TlS<?uB}^o;vNt6OH=UV8BE_h&cnv8>o|q79609ErJ^1=*Fj&R@(T`9p>s>EaQauPWvP2?_B1a&UYQ+i!!X3o)O})|RvIP~py0IG#W;oUqRJL4wllpfRCx+t^eym15CK}*TCetX>SWjJT?qpkgIzY7k*zg<xA&_~X?2I>}E}f2TzEgy{Hp@D##q`dM>#b5|eBHX_*zf?!GUjXXjS_p7)ne-zN5^y4I<4CpeOf$go_-_ElUB#so#I<_wA3Tcm)?ARQcGi&)Y>b3%6f68vjnn0-SR0|QetTf>$tz{tx~CjST=eFB_FK&6|BRm_$w~WZFsbYv+1a+TZLZE84EFes>5N*qD;rd?PhLhrML0N??N&r#GsS~lkco_Svzwe04M-+Kmag2L?jZ3W6@wJk|gS)`LNMXAxCp4CKCx4GB)ooP%o@fh>3YZpz{@HkLCc}Yy!l1Hlj#;LVlI}h+A@;5D9!Azi$|-RooPNj8(Q!<t<!GqYS_e52k>9JC5=W(d5OhT(Q@t$yr8Ci{|*PcOiBiwIH&C2iZg}0w);^z&u+=5#@m8qEv@zGl9E6TIVLfLZl1ocBCb0?qGoVwUIwcac0_N_%J4_ZdpBR)~Yr}oxVWj8sh#$7~4-o#gbj(OG~difh35mmeAy*he~d=rDcAX5Nw&z{Zd*4S0_EQMJsJgN9z)Pn&4}-U`eLXE|k%o;q8xN%na;bt&#gNivb<{?HEy<NkscgkMPeZ9y)O)VklWKMA%gV5eAOBo0riF5y@Ij8!QB%`OKn1yyT2@%1H~BiQlSFHz`wwao)UEn$?|H{%x(~t24VzZNU<kwTw2y=SI42I)AQ5hMmbl9?({G_V>NMUeYHsK=T%<Xp7CV<Pr~F>Vdx8Iv7pS*_BSGL6b>aNu@LHK;RDorsw;<FUmh<Hk`W)(e`bMlEEyOh>S>%yYUZz;%4L(uBuEm%fY>cJyoK;RF_N;3r8?iow^DKI3F!o(+W|C7@8VsdB?%W1xo2|<^GRN@5Y!{b+0k~XlN)-&F&Pm8iU@+3o$zb2qaoK<`C79pSg7p31maODGm7`*sC+~ZO%Pb0PEm3xHy7c%Sl0)V-M)<IA{>_I@t%B*b65Y<Qq2WdAnbJ>3dOpzXE&gn;inseX7SKuc4?E{4qVB=7RWmP5x^C&2rlU`QhzVUnlhP=pQo-Z*k!`-8np1i~oWU6<6Zv5noN&X@^Hrh6ZkeSkB0s2KIcS^0#Z;626rH`8UE(6t;Ad1qO~oZ@Wh3F|L&WBkGwE-z=T#H`HXXYcc1yKb27UFrVkV>?9*>n}=2%0vZf3$oDc6)UfHcV?1>k4cl(vV)c|B^ft>o<1T%N6#i!$r<<br$T3HNKb*rL-vQ^YpDMfPabD^U4#+9G_#g65n<>iVUXJU1FC`X_Ao_8N@2**@K3c|iuO5OWc%WE-ha{CojMwS^Mc@>q){+GT1*R}n+ZVTXP2hscmI4=9QtWR<hz{Ar{t_NJGCB1|^DI=zHIb}-B%oc0<gi+30zmkg{5Qy|kTGBSP$Y2&$QUs-MSa)K(@ec&paa){fc8}qykbB6AP8%UU6CGkd`a`LQj2JC!3~*4+dKPB@92qb0bA#No&Cz8*8;qkoozzYg5qN|gBu2G!`m=O|8W=q%KVL(jBKD6!V=Qk`-N2rwBw_avoD)KLk(h=GAi_AMNe{wX8sRU5d(?dn?aC!j8*yp%Boe-XOK8O0)$a%Zp@E?TJr(uFV<0>)X}^{5g`lo4%vJFDuRYdN<@}G64hw%wWKi!f=}*G$y-@))kdpCOfyO!gzK;M1o16!E5`4mf8EFZs|ZMOfOfM^cz|yiB`BD^D(ZL~*hbT{<X_<aY&W4HrT?*+q@Vf(0W|xB$4OhY*Ga5pJ|fxAv0#kBR)42Om`fpgC%XAxGjsIoWX-9n(wZa+*7%wRjP9Z3kYP<z`%$3|zp2gS?+`a-s%#VJ;Bk^N4N{$pmYuUH2_cXKM~(*ax*>Y31|t*)ss98NI!_U{LQ;R329MjjLX2q|&V+y=CLo<b!AF|`Ioa}$X*gz;#Pu5+xF2vWONWVy@QS%ES|IXN>r1K#RV{PyVnDg1P=S<n`Rbo+EXCb?X_g7|xisF~O^_|gjdv2oMVtS+lT>8u-dYj-fk?$nk^VsPRCcLi3cv0F3p%=w2u3j<*5!QFqC!w(DQ%`=fd%dW_n_~%N2CJG;vYA-N`bCQHF*iOyYNHt*(C1wM6HxjIqCtmg?EA~d<lAg9>agX;iyWb)$dvp?K(mxNa2x!;V(7h=DsCk7XrYOsJHl00M6Ba3LW3i94&U2pO2#It0*e(BV_%9PX*;x+V-(q%FAWi&ggN%g1vz73q>r(Smn9s$Q&4bO+a71ihl<x7;DY`v(}^%vWowj^`=~?B%?t3FqrMqAf6zfFP-+5q}wFY*VB1%fcbcQ73#kP6ElY|&4V$l8sqhq%nn8QK<1#(Shx@xuQZXJ)dcaq{sSvpi|7c)5ihMDp0GM^#@&Sid8)h=ilX*;R)QiP0nyJI)_9=ck|GW(barFNiGiC`%DP8rIvYVGbHBH{pbv8A7t38L*_xC|Pbal@(ZJ9?<xd1|k<)I1e0fz+-SP<3&t5JLUCLg~wK6}zJN0oi@`O3ly!~SMi+saA{MckYu8V5?_5`wj1cM0%c1A2y5!`*X6qZlCr5%D29zZfUBu1C334~@X3^<4mn+*Aw-V-1@MtFNEqbQ!2$byg61d3U!ZufbrAEO&^Fpy=eGgqIDSIkU0mS8Dwp@@*<8lA(oC!dny>Sg0S-l<oW`>W0zUXmuNp=-STx2?!xBciZpCAC;2ZC#~<3{!K7MSA`Qp&0?>*!mT8hV(vX$XfA<iiMb2baK=L{wOse^&WmpP--A9!8u5#6|eHWOejulhx$Q)$aRkl%!m6t^(kT64+WV+A5e5!L|Li(nQTnKT{}RE)y$oLT?Ts3MTK<pxpbg0S`uQ2!7<PA*b_edeBF(qfnkG8>DTj7`380dp8zisiBrp;B8QxJ02)~<%?tYc(2^+asaF_RG~6tScx|0h2Dg*@zIbUMEK#^m^%iKw;V(5BXL(qiNs5X6NYV>O0-%bV3y<WKa6JN%u2pb7)ZaQr#`U7{6o#A47Lcyka6QPLf_K3oWe}-ZuYEoU0C+vQE3PCpO!Q0yw1I{0C>r;ha+4FPjcS0X71e-Y@p56eIowwVO<BB`R-Q|>{DiuN3tD?C62E9(YA%i5weO~Ssg5DNi*BgO@~s}*Y^P&X{X7O*1=Hy0D3K=^gig_b-Dl;>X8FRad$(OFKU)iz_WUSB1fJPnmj3)py(*8*B!08#O84|$pKUUVkGz)LYawI8*Z#&<llkyTdHk)wFnQIg&c?XCvY_#;gaG_-sLI!qK<{Ir_!>kapf*Qqk|$TRKpoi`{s2FE>-W0X14pm>jcI&x;t-&M1^jcXpDH3F(I&%8Q%%0}#&A`tOjsI`p*U`m*7YBWjtvt5@~&KQ5=rO`zVtUH3O7ALxU5>Io+JU@rU1#AbHoVOVD7adGL6*wktfFEPn`H+1%!KvXOC<Sl(+n4wOq=X*fs=5@sz<2pN%qT;`0e)cH}MOd>RZm-x8qF4gg~<8x55)^y!E*J<;UMhkAD1iiCBacnpn)Ii9L5@nJ?h0(e+AWS7f^@Z1U0L$qxsSF>td*{98@iV~*M^-&(!6XK|>4h;@wsbGZX4Vn#I<V*)g>(@CnV6}hBwu@+LG{vSaP`j~u!H!~SBlQ~AZc*#Ux7DlRMPf=SBAmFP@wUxnK52cMizvIoS!g;q<(Q+a6`CQT3co(-tw<kX5>~fiy5=rCQ%350cMc8N;s#gE+}kP-kb7ooG&Pgg<Wef-pn+ZmMURuS(VKi1F>g2Ixz;ytVkmhFt`_+|WfQ^z4{%S>VLFH|Ww^8*Y8tRS71=m#)ci0@;{q~Ct0Z1D?4vu{b=2A8r2wJWc_Zs8Ei;oL{ojeT`)WE~Anhek7p|FZ-DuAYD_>ws$p!YT6?fOi3=XKg{7AY8nf-r@Xh_R9`YxG2q!64Q!v;W^BO!8@CQi_rqkFZbmn(L5eQ*mbmdZVv+%%^yn?o|Lu6(r&$UD@%g+QK3FF#b*UDlS}gWgiET>BLuErNh30*eV17K0(Kpq&8>f_aG`=NUcRAZy0*3rwue2T#*C7Sk1kNCPtRAW90*d~A+%`m&7!Mf(p1T{q8ffgGN0m9TZEMhQ?w2Q*~(%yYq46_ise;0-Qsq{MsUT`C@5wDOho#i()S@JZM}(W4*eKY<^%RQq|iFx-OX-w)bxh#b`rIfC%Q@S~6UlPz2ITyp&ZiTgt=_z}f?j}*gPh>?2r4;=Up&S)<~WMa)~)>G^(;@1i$pW#+lK}rPT2Oh~sBb!(SMR(_Q3&Mg!ZheHZdgU?ynL6Y~4M?8J(0J&03WrV0My5mE$-Bv0!<2Y=+%gOQi=!$Nedhbc&ClA1l3T&$p9(Q_G_Xzxa8@?Eb^>HX8F`r&Y|*9)RGtZ}I0v*#Or#1NYpV~1Yy?Pq@Su8djLkDsSPFl-A5ho+${DtOiGLJ{uu`Pk);!3Xh4ik{jILy8D{UGgfQAkKUNw}WjC@OmT?B*qmX1u8pTfij{1pQ6RtP`jYT-=`Pn&9_SQ%@CxzeTak$PApHRGq47w*-pQhc|Ov#4lBwd3LxjaWmMXSexuI$hX6AEw5iq3BMO^v*6@e`1#)7)0IJskB|OI?gLX+KSQ=?PztvISP(q`O+6|Xxj-?i=A%i^5J9uMJj|u#2+*gEs~%3r|UP!DNMHIv);gmQ2drA_DF+=J)1H<cd1pGJdepv=XpJ=5bfOYn1O=2j{IZELvhZuwiD=(i&%dT*Ab55Hn5J?J357XjPGY;j2-c3EsJi}xSFYa0QP~y(B{9&`0Fz-NREA7Bg1zze1o_?u~~wwzoe)i>`7vSa(o#2X~TIZ&59nf@8haoS865!Vp0XueYlxU2vI?>(qC-Df+G%?UQ+nm?ctc1Eaw-wnKiNs%w=m3thP3(%SZ^>dzn5zx-5uPOuP*c^gz_zPWh!Dtw9;1`i_W!T7<ItF?E<`>IGATN7XDrMLW-GfY?GI2)Cien0)tOad%_2gA|Yr?c}onGgmfX3!xi@S{!QT6deTb!IVwW1NdGiK8m#8s^?W(dY37Ot0?T){V`&LwSOw8dJox{jua#mz@!fm;t=%Cw`YU?$(CTD?CD+0rIVrDRJe!nuolmAA1DS8AWe%)p60sq?FK^E?ydS4bW&5BNeb^(MR2PkQbPSyDXHHm?4&+GdXHH%o`j<7(j=N>;xw6CXR_XmW6nx+*?^Q<!&p_}g?lFL-F97!30W-V{<$L=Ixaau43E@4pD(vUN3v-HSUM6L>IE<mB;Kn6{oiasTKz5DSVN7H<rOsSZdA>BNvpJ`!h0(Ptr$$WHjqYwZ-fv>5~||;*TM{Cg711PIm(_?<n}zecgomf9)F5{mYw7l6T3=gphMx0Biu_k`5us{$dcq?c<oy<7tcHKILY_Ek3`D<xf-T2{=W$ZZ>=&TJ}qRdm-1&v35PylcfGGBr#b%;-qF)KENqrYY7{)DH9^lse0{YuInmi5+^FhLl;u&|vxj5-9|p?g*7%oTY{YSolN1B=^_Xi@wh^fnrx0}@OaOmKADravdL?|UodGqle5yDwo^u!;uEw0aE=Q{}p*)LVvo6w%&w1U1<=E~EhB_D6mI{&+fzs2fBRL7Sdf4t_jQuN0MzAGf22-nz(L`AN5|s$62(A|D8m0jlW$(gjIEl-RltZ>t2rc<Nqv22Mq!mX4PRp;)QIh<V91)bNE0W($j@_DH4^@p3k^2U{WR-cyzBZcDO1Pq|XpwO<v2J$c^D@LG&F=FRfU0FyfW>R!$ZawO78RF6MV<<L31@RdL|M^C)ZL}De8-dBJu{{{37-p-PrY;z2o0^9m+qbTI3<zyPVR{B1Y1|)iiTw(JZb7u%ZJDpIBJm5UUl4;$e6*X6V*K)m^c`^virx>?1DImN3D~4mmN2TXwIKAUj`>Ax?hJ&<e4!nwhO$U`^u&rBUx!bD6y{B8|a~02yHME^`uPry$88z$`%(&A~E{>Hc1$_dR%HC#DI6so5-`9Ws;imHB<XO{3la!Vf~ApV4xoQQZokY%9||sQPnGaYD}4!qwl_pTkq;E&mkp%RN|@jqF~6TqHX&xs|Oown+WdK1p_Zj3s?6IsKY#&8C5IL@Q8aY<z)cKt=oPBWZxyqepLAP1#(5bzj|Gp6QjWJ8en%$84Uxj+?x6Vp4uM$He#;LT#K!<jo4le)6a4!__sh`Ug2~?=EtM5_1IQ!(}~sDm#34B0c3us6J6Zh!@qQ~(@8Y_QX&bWCU&M1VaH)B(}}nvK?Lin9)&0GfieXE6jLg(ag+jZ{UxC$qKNK=^|*PcpNtNr<gqRypvux$uvjYNO-I6a0qZ-{;Fx`ETB42XAcizqSN-_WBiM~02dEBo#MzfT=u66C{j2h^VZKBYDMAAcv#Borhm7XQfjCT=Fb2rcafwa(@q??_$v7H;&5!?xUCCVjAiv)wMV5t}1^?B>vStj3vTotqTZfo6<$EccAXSjobm?zyAl>?#elV|&zN1p;nJH)elU<)<QToXuxoI7HCys`s*C9-#vMJ&h^K({6nlv~lUdK1uj8aB7cdG<pqAOm+jMuF2GCHE{#EWyu+k}bpTCfuXRo?82wef!dOqd)%qQUFcn{n>)3^k)L4D~fpw=WGk{V-v|#n{%r$}#eL#K2eE;|UVDt}>bi0I88Dew+-<evs{kD|LZ_b3e~avujr$sb2>!wj<E3CkF72R88bPSN(~IwA*dPsK1vOT&GaQ9<t3(Z+yZ%oXi1Y&K$CiTyfN)B9MHTK5@h(x;4&%8`mLEj4BvBQ3s*dfOgD)_$FxSiy`TaXVB5aHXFWractw-VZ}HuwDmP84M-$XA@N2-otkh=t*I~;IBmG^2PRDKU02?3@ets9$=db&B3_wof(2C0-k>!u363bPbd@DRg*XrAYf7(~XD1L;yk?^3TUSoE`cc%920){WMt261eY^^vu+=&ik0~3{e-agj*U2O(IF~8yR21+Tsuc|fESy!;cUE1$pmwol{woOZtA|mf*0b&SjD8~vCuqRJs|nbW`;jY4;F-`$z^E0bmKIUI)7SVT@#Hu>ft)_|g71Z7K5F4&sibD$*shLBQ5A&`TO}fkJ8wGzQHf9J(!^7bBtn(|dhuT2xj8#+{?O7<2gin#np#asC_mpteA^$%AS_9IQtAczK3I`r=h062Cs?@YpF07~+$;O@(s`f(Nk#~-6w6Yg8~#6gN@pusc7wj}G@2sv>1$6RP~n4!_v?e0`q^T0w`nYx0-W#Q``MRVNsd@|wPH-3aBd?hV(`h!?qVX7&Boqb;ARvl)QHd@!TUWE+TID*ehw@)7lkaPCtp-bW`*EW03$=mv((w)f7dJ1xc9`*%};fk4;fM`oRakkLq+Q%HQw%6B*Z?=qP9CsDFwH&0<6T|!Gw<GztIZN+Q8xiQ+*!O2hBdTNh^R|v(J5-_UAyGn3Rp(Xl?J=M30^9z#l)%UB@`#lCy)giv5(8z244(UNu;i=`dn+7A2Acx!DBmstzqCP+d*>X$eG)Lh{cN#Q#I*6ih-uNQyRL8A)xg0c9449qRaT4fFI@4*MMnvDmBxTw9TDZ%W_>df3*`CMa6rxWFDLZ=&qqNfldK5LD+AQTi<3Me`I^b}ZtiTpTNCbWH=c`C2zh)cm$E+?j6(bR2ACJW?knVS{$T4IWhOr_7O+vWMxOvaUe(6Y7cDT(U@vbSO2MSDFY(njFT*>n1jeQY{Z<vz<F>2_hm@|H^ep>LKFOr<4Q8YB7J6C^%c-pD6OKoCS=Bmb0|B@D*}ZBzLvr@Jys_ov1^iS;ni$c=hUPw#6b>0V-O?K6P7BLEk@TyoLi5`5&j#Sv4jAv~(N}nLb-%|8uQ;x;XihhUM7F)^K<)_hZu#B7vHll34gcv@}^wA*{5N`cd#Y37wr)%`g&(-}+P|5#gDIqB*HCZbbc=W_P0PDU>ks{6FIbkYNsqD&&rn6-avMzO+ciM7r!SiE1V*tV|`C6bJoB4+TNo9c*Utc$EaP^n3NAD1z5uj2sun)>}|40?*KRR-<qlb}rB=1Tovol*B$vkApp1=P+Zw5oH#0nmP^ZX>>#6f#1)1>7ASgBp+0Ovhu5riXdk>8vjAHDT5FYDp03N;|hEnw3ZbhE2{0s0rNt(SQ=cay->thdk3PSG8oPcu{mHx_^@FE<(?91iEcrKpS8RwvQEG)0;c<wy&F`6H^a~)g=HS?2yQ>Y-DV(tsi}+g=UJG4iX)ArSdNcF9=>fL)5#SQ&jnZ!S7YseNU;!RY><t`kdGq<4toNDG)K^NFX8hE2cJ4L-}ER4K_SZa{NT`npQ08_-+ttOwSKr70p{kZ*Q983=|~~K+66I7&{_Z#NF$A8zG-y@$nEr}%sUMYqwC~Vsx|y|xDi+h+^4e3e;YrGgjgaVin2TRPduS77De{r8)(9rbAc>Ix#|NtQMU4bI+ym-xgO+{ORBJG&BXwqNdaW5*IK5y9b}9XTd2_EcW<z@d)mjvq}i|$74a@Jz~`LzoO^`r*p(0f$eg!%OKsg?+5;s-d|0Db*U8%qcxp%16*PDQr*7^B<YX`c9W{H9+d&lEQ47cXj4Zds#L#o}Lp~L@2(M{9&7z6Uhn17bHx*Z@77+6S@O9{+V+x~_-tJTE|3K_5g7OLkX5AES-vVpRe0B{%urn0%j<Rv<T;1xvkd<cztX`SD>jmDfssy;L59$)6FGFw+T6gWGgcv)*9Spz?>6y$bdFc+Khbkuvto>&jBh4t$pjZ#;YtbWBmOL27)cTQcA(c!Ida5K@5Bi(Dl4?6PVBwCdcr3_-;ZwW)29u8yiHE~}GwwV2qfo4bv$yJU67QCpZK<ez?}N<+4kcV2r2}?F6oC5w-KdaB*#+(X+tC^!$QdV3MMWjU0~T~yFk{$oWv08V{w=a$?s$#8w&3T3!y}YKMR*G;%;*KbTC|79cN+|r7C3@Kx`9Xtby<K+arJGq`dgL3qMzSpQH}A$3Xw@Hc<CD+A>+Jg#DD7tiH=kl{6XXWsM@${cP*q6F#VSJ6PvG6G%f9sBA@WE!Jz)*0O?^7nAAXaW}p1m6l*JGr4iP?JVd3OBC;aS>f1e0n3CVErnDFftzRufG3L4OP{B(z1%Pm%6hiZh2Y%*jpE$B2k*fY<Mww~rBOqpvsf{5jI%$WBJFc(oWUsfzEWE>bSQxhiB#P4CZh7wO#*Jc3-r++WSQ5xdx~s2_j>8bit4xQ0TPEMQCVn`LJO<MGy?7fIBJ=_cpSaFkF)WQPNDo3u_mKn3S|!MOXH|5S{BZMpipU(|EvQ%S0NRw(X7aUVf8-^n7`U^-Cq+67{6&dTrM9J_aYs5CUuW_I4}KCrI&xE7B0L*G;(ZS$yo_DUl9@1D0PZQ+mmw<1z+xX(nX>}XRK5zgFfslWnWU)USCCcRGsp;!d8dMiSw%_P@Gt=b<rSPw7uVWV3JD!~KUGX#OZbHjYjbr(<(w`?tBYq3K1hL(&FE6o<VZZ^jKCbq7laQT?FAH;Ll|}H^8PKUaUbXR$p0=+XfM1B)5;>+%b5p_rAF{>rrBmW?!OLbJ<+&ibk9U+{U#?Zm7(u?iRt(q!u>&nl@ss(=trkmlin_Hm`||=@^}ViX-;!v{90?<xggH=uJNI1yz?$?fIN>qe+sa2n6ZeeLAS3$!qb><3T&&Uge@Y&PVOh^FdA|;1I`_!1FUMO=3npZaYQzkHGRpSnwvqAjdT4lOq-9Kou0N`=x&GNI^dJvXN_h(EuQA`RH7IaKvJWt+9AQcT%mmGxS!bgxfyzG)K9cLF2gwJ>HMAz#rHRRH^h`TCj+&s9fPL^(pAq8T_&k?O%0nib*l%IR^}rEFo|W$IS~=8mQ0%<Syh6O_%R-_fh~Ak`9<sNUjb4?aK)E_kr6o-i;r+XX@b-Eo93YQI&Fd@a4>|69E;wWQ9b}DBPE9^f6P);vPB$-#cy&h0y;1#+BS>wDXV=-tG?DP?VwZR6;4(vrH*VxZU$9;uYd?$lrn-iFb95ujANawW{!+tez}43Y)0PS=|z(TiaKRC8(SR=83nYIvEx{YZVggr+$bW5yu=pJvvsc33Oy3Xo=h`pmzL@B9pY#Xl-7I=e^QhS7scP+39Dy?X~sb_62Cc?$-pk`AXb=kl~ldc1FM88C+8vQN>^ytyoIYIz4fPEsXDe_i+x~+1jS5lnJEm$*I29oF@`_oT>^uW)$6odJk~b6KToO*jDrY<NDS|@_Fn9T^YVANd6&k#ctoARcG<uM6{*)jl;KPMo?`Lo?O*s26?w|G2f9c<d4T=eDU4_`7I_t#`6C)E`bXwY^$f+tG|XnZ3B)fDA+(tv94%Z`y1t=OeP>zJ9kRFp2Iq^s9e`OKIN886*$CW;jux};%Mn|*X3=nGgvYK#Q(%p)np^h0(H3g>2ndD_{u7u2*OtD&P0iFmP`XYZJfQR-CX_-{0MHX;a8w2I)V2zk!#b&Lv&9EtSWUn<-B8DH23_a{sxY)rfse`_z$5fi_0{!!K*m`3Ik2of+GVSDjEK81LXr1BcEu$hAD_Z#4C{Zi37dMOme(^{a%s(U9Ec;!ylbLPSZym-f?xG1m1!E;!;U__iOZw+oF7%|O+=M$07#)SJGZjr^ZPORp>+L3!)=d*jQAghgZns)|Dk8?0S|53wE0FL|08nJI)pPEgj|67$}9V;z-WsUV`B9<;AE1|p$Qt-0J*Ir?qV@r_M<>J&5WZ)VUe30iI$W_PF)see+ic#B_9El(IJ-5BbMC!5^5NQSgp{8G3!eIy>o>iTC=0=^EhWDB9A!INYDJbO;m;3ZGHmS8f?D=Q>O{&Ccj{(gtV@784b)~bQwfUVYfA>9XLYNtSymRu4T<&Y}^>=2LUE%cJu>mLafafhSIp90-D3AWZa=@Bsq>&HT_8K0@#&TRw&yW+Y+IBd(9coq@*(=X!-QxeuG;1I;vm;$Oi-@KBO>`Rat%{OiP}iq1H3&9W^xjn}x+YQ`#r%gDO6pA4z`#?YZ*!1s)V!<bp*x!I8qe!Qq(N57_D=?S5Hoy1aVz+$c?jBSz?FXm~kkcp)%t=ki#)1uti4`U_LPLb_Ij>eFXVwNco7_%t^UvX%sf33(%;76sPmiBL;alHnoX&RTB+y=@^F1lT6=m3VBGi(}-Hz`fb@Bx=J;FK5Douh98n=f^B@SGrOgi`o<^RImIT6C`8EJ`4S#8cwg2Yb~snAacyni0W73>B(txb*J|<(<Mu&xNe|Zn-v#zpd$CO!5`Tg8%}jZ-PlThmp6NuOFySHD1`OCZGxrzaomwfKiK0_BBFH&VrPQwv4Z?W0TDmlv5Gk~D|f!Q)4!9Aa^z7rVH-Uj<aAs#fb49P9*}=vW%_sd2D2{welC1|M)+jqe04=*0`?AQa;&b4511&-^cDfVAKdDXg~u-~dMdfYee-hafgS|2=|5Xyz_al4JG&;K-yqi>b&5`xdabLi3pTbINiAAKzv^-(8v4JwZ5k1r388WjmYBr}vbC-@>?OZ#fEUh6YzRH2NnuoH?D%{f-pG%o(F^4+ncdMVeRtf+8%|pIIUV)r%)DMPxdZv}`SXiK(?U#02;pNVXwUClkp`SM{Zb6X#+U=@@txhiNi+d+W-ao1A(D!coM2fK7FrpE_cQFPA<AtAuFc@yD&dnnNr6}y@086m1dU(ZEcq)@AnHkcRJ5&|?`~m1xiGj76gDTQRe|f&l0|+K?UM&|0EO$nGf!5q!8zn*C1GONET(fl4$Y<eqX=7fvKv*7?AJkEGHjETud>|TG_EWyJgj^%$+SUPx5~GNTkIY5)ukDnx+HX0`^g98xarUWp%n95YZGb8m*Wb!@6b2oCu3nAA@*5E5tb8Q%M8Wo74yMOGNl%h?Pk*Q%Vly&<Go*CM;r8<3Nig-+bauqck4S^%ND<8ns7KHsed4kJZZi|nyf7G)H5TU4Il1*Xt2><U&#=j!T=cr&;g)(r<lzG)2F@|9%Jux%V!KqOT@_FUCp&3gt0jFmUbVN$Wjne?3fK1FRqL_kL(KQsmVuitsq6EQZ-CdWDC|F0<q;x=_p>*+?_>!X}Ch^Lo87U`%G=nma6Lx@t&R#=5!a#dxmFV5vW9S_|jU*ynLx-#%oT-{+qK;p?EHsz-fYHqOm%i4^{;W^Yl|{w=s`>z9aO26w_-N>LqzG5iYOFSpmX)5Jsru5{qN~Fp)P*UV+9bFgaX-*u?1giQR}Kc37fcd3+{KbhFGLigQdz+qXR9<Z$c#!P>hwJO!GY#LuQ23s*{zb@@6Fw#!k#qgZ1kDx`_85}@xaf~eheXX1mMcTx@u<oG)cjHrOuQlkaw?@UTi^5Tx*VIowHQR)8^E&3K2f#xEb7iX^wzf!1_u};Il;Cal4H1=yr2m-5!zBEU%iSurOZj1KscX8j55ZiZK+Yf*F_{#*q55cLujjMrzu&xvH;5yx->&g!9z_*1lJz679ivNR?I8w+ene+t=7}=(wijfyW2yA)K>IELw=htHFLfwSNrlGH>Jfj4Hn&EkUk|Q-961WSbMpuBA+1u9g!^`nkB9x;*Jp(rS3AKML#^F0y&4GrR(P4ppEMe=rP?;!2xkr1qr<)N;PdbzWd(kx~C_)203uT|cSrHTrrInxZ0lnSFtJiZwd;YXp$$Q)!R7T3RT%Cqn#l^%}WHULad$!v6irOpW9C}iS_BE=2j_{51Ipq8wE{b5>eClFw=cHUTRB#(!@Y;mdkO2-hv^JiPW|MP7$?=U{2hF)+jesG{$#5e1My=k*|66oh%u!@I@(AMlXKry%-MuIIf;p?Ffm01ke`%za<L|^0<gf(<vEPB<ed*Z(ji4g+ALbZ@dfYcS4M^*KlN<@m@zxha>#=+GY%MYXy|VkLAWXLBjnlNQ`-@oSvojq;#UxQkISr>0i(<IpL^ceM&?p8`qg|?%1pHfJDs@TWY++xxH=W-*N$9d?O&_A~Z2`;r2*N6MF(S|CCsib7DD}Tufl67(;ZVb|q|`1-3?|u;u=|WFkZgiA8zNJX4Ee0FTe@-~Ee}9KDwKjHZn{QdsD8GQi>cs{DFW{5vu>yOi6O3msm@n?1Bo0jsqUn%Mhe7S@X+)C&Pij02E0I;(tuGY9x9FpdHR7Y2i(x!$RS|(b4ao%Z;SDkf2D^)QO+gV<C1I&#O<l(zaaJ_P?I|jq9-+MtsQ_PR4kVq?Rr6)cR1c77zk~!<f5Xv?dDVyRWChkNArp3#Kbsw$`zNN!@LF@owvSh9KUT!EHO~T@Hsb(3p_kQ)nl)^O}3Cy+#@@OY+COd^N)C3NE~~nM80q_vVgN}#93W<SbH$5Th+Y=o38XCrT5}{T>|tnIP6hv_S1_QzgKdAQNGa;FH>ZokD*VKeB^ru&NTA@*t-3rJH*jAyAwoW@^;?7^XR9!jKrhc4sly;z`P@_8DUY2|B5%8zTJNQM^P_{Y6q9kc7T|9md6D;<#)P^2tucVvr%3#-n%eLMXa`ey3&O-G;0qSt_Ol%s<}{NqKqrWJHp3Z;R1}?8HiIHixJ`VsHI(paJ*kL(D7k3<glI5MegFjy;{Dd6%jb5-x9hciD@VHep6UVbbr$6%k8k}PFO{zLhL09y?ElJUcTH|VAvM3HR%31{~o}h0_iA5q4Uu!w=IQ+Diyv{0E;%G<F;&Si;8sku9Qtir#-{n50b8!xFlc)y=-R^^mLJ}Om5HL>rpEMTMdqhpO8pbJBEA2;09;}&j?F+(sAtpE)m&*Pedw*X>~k1uk8%AZ8*9|2GibV-T&xg6gxeS?dB#KUQ(mdrrA!7JVHlG#I>9*R4b=fDX>03e@kGuvOv@^3tT1<U&GwQ`}KRmyje%5xtbyKC!hiA*8;qbfiRyGg~CMmEJXyW6vAK$6ck$Suf9bkR6@pA&QKSe^GzE-4E<Q2Z1d%72QlqfpZL7*fmL?SUj`Kr#c(s;%UOPHdFqh{{gcWqLLi~3W+OFT1AxMH<M>?`ZKHlUXi1ERcf(wRfKkv3+xzp@!q(GNcus}k(CFI8Wky=dTjVqM@UbUUgdYY^&E%c)8eGUR8DDHxv%AKIA#A|_{w?FeM+-~5=`|o}%4&xgSfN&+1KJh9GCojcDkC7pDSdM`0hO^NwL;$yPPHUB(5nzsSvX8?A=yG{$YPFazX*I^g=c*V*8(On1o@2ZPKP7DSc?+0Hq32`-s*IXOeP%ZZ%3$e62jJ)<pc!S0%wQI5Paff5N`u8=h=kTy%VOaqkkxnS;3|8l4m!3Y#|0}OgGE+&$NScW7-mSWut-Us#E%&*O}8`{uOvF+=gzPY3(X0P11vnBb9EQT=!{g|Nl_UY(Rmnaslk}>vFuNWc$9dL55OK3}tRlx*DzuV1#)mvFlU7>we)DTTj}hTN{RNmYD-CZUMc~U`4j~PUq9w+8S(OmHjR>p<S!Ev{zWQ`Q;`{rW|3U98&kQl*~YZv;sD{ltpe*evX@=+Z5p#M6e`edI}}cKniFGBVlDyETwHR*}es+T_KAgxeSDc%<barml_?g)uXH=u-XL)#o3Om(4FQjzH)lGn~xiisuV0Mtmiaq<p5QbG(pGB6k;V#pL0Gy_M_;w-d*0@wuXX-Q?Z|$)l2UAbr~iamI>Wo5fOH;nv9+_I0n2K$Ap=cqQC&6ugU{@b$DXInE5TKWTJWl><vZ0TghgFN*m^zNp=6xExJFwC;997@hSevl{Z=dI#L|eN3VhlHRX1Hpi>8YtTf}FE?okLTXmiczgT<KSXjZ@i@THXbI9HVlC=5smA7xgMFEzg{^7Sv06>|njKus??jRas>|DdEX+6@Emh&di`-7@4{rE4K0$=Pe{>L7(WaB_W&)`tH<%xp{=QUB{nU-RhkYv?aVN%bWiWaqMF2#dy12*F#Yf;ZF>?g79!lvNT+oojC8@^wClUC}IFzsG-_)U*v>N@TbRz|Xq{K>2>P$o4Z`>i@jDZ$+8GQes(fRu8~15~zx@+{Ot;KODD?`Vh=^VOK5-j;kKhI4Kl2j)Uw$~zN1A;OX*#r?y@)YQB-6xtJ}h9T+(fzMVQllZjnF%f@;S&*hCusDr;-CcypFTF#^&JRl1WF`k^%!1sJGD{xZnm07)HiDxU5B@mVhZxb^^X}K`t(#3Q@9c&r_X(pVugnrw9e8hflT>}NvePNX2>c;KPyw^EU&AL9R<E;q^VvM9!4(<n=j=*fx4Ak-${X{u-aDnuLRI@`olq+}E?HVYKbtNaYm(8Dt5lod*;*evQ3cpUI29&ZrFA34SePo46UJZfx*+`4<Vf=~z+9jXrR-1<4EDXIYD+1hwxFBvB53RtpEI+zE>LV~nm~rxd31_O(xiAukcIBY>qEc6U$XMk*WJS1yLAz}_DSR}I0>=Fz)wXYeZ(H-k+<i;{ij}ltVVwM9km2T;nKQSIhkZgcOpntQttOl`4#pgXj}?pf%l0z?D`H`KN0t_e=1uj`2E4`UGh>kaD-21`qQU<BMK=GNL__&NU1Y&|6^=0l=eJCWzw{axbMQM9qF*urOTJ!xYUxcS3#+xmszQahGSA(Uyzj=Es$8Sb=}9-SSc34R!XM4Nu;}@bY|UmK3~=Glo#szpj?Jt8~1qc3ZfubT)0Yr#2!Y*8adbfjul`|<PG7LSQ4tk>)$h+(o+KDuH@_nE%e$jD%0^i>D=JMpjmF(r<;z`q(<od*=p&Y*8&yIT<D0cjqtWm71~9PH3zwB0>qY+mD>pUw@BejS?%IrLit}#7$=?i)`;{LgC?}xJ!L|h+Hlk)Zj+OgIAXeEwknSFe%ClDetu31^>UU<sy!z+JG+4>SB4XxJ4bZ7?e`@R;66D#6T&w|hx=n4Tg0paqEV98qaefwMv`h!mKKv5x`0coe}&S;xLu&S{81ZwWy3C_{!YPCsuU@JkovRo_XxC?zjM{=oky5V#;0NuFpmtjLge}J%hF)SIJffAgmR4(w?`Ki0-=^D?eCZNhVk^^+dBaxAC>~cK3A=RO8=)0&Gp1|rvpqxpRx1$CkANjGSgA4RT7BXsjkYk8^I7t_XloODjE$MxgP?BrY=HnIg1`lWYmYQKTlN`Bc6Haq}?##42l<ndb%_7P~n?Ab2s$Q^$Odgf)(Fi2f04HRa!Qrx>YR1p)cuqdN3}T=toa<O8#aRHgU5uCD?8~mVlW+Wa2T)UA3BobDM-fA>6^Or5HTzsUH|_IQ0+6f=4<1F~OaQUtw#pNeQ=td#{pH%=OvxPXvM+!%v_zKVU9g`mE>}`^H0cY4)J^u{~z*U6Qa}DDE|B7?Nj+6-SB7Dmw`H3FpgBC#qY%+`2`!8aLz<#`1Ey_^ts7CD(3=fd={qWir9Vx_v_Wn&-J=30bvx8p9q8E)#MCEPQb=MIl}4E*I&z0EZ>!&`%R=14pZRw11qjMhxq9roChU2JgJ~P!>$^f;-beGGsZf&}T^y(NXuGg?L=ZdQC_wFzXky<d0%&j?#=eGw9Od+AiChM5E~=HXOAKG!OD18Jhd%J<Vd>(W|<wnF>sK1x6`cS8>HZjV6dBno#wcd_kkNdfD<nK11aRyX4+eG7FbrI2RL2UPMX#O?r5iozouBQQDpRyawBrbCec}TU`pgMfGLT_ppLwz<2#WS}q8(gh<JklKTSP2Ulco$fE;0c6WdbxA3llFU|vAezAY`t-R8#x!kex0KvYSj_YB8sV0v3-Za=bpcH+kc1nkBneC!E6dZKpgD|HF-qIyxf*2W)#kg=-!y8#_5;8<V9>fG4#u`uJ_AW*jIBaQ2Is^*GB0ZTdG>hjCC@kYkO=dT=wDfr}Ev*7{aHcTaMaX@GxYPG69@|CSF0=!}#P~#$xoZSuX(F_+Y0!f0;&i6Obe+Y{8YzJnccs*y>m$>0y~XG4TH@w<Elk2O$ZFE<+HNIic!*$sUofCtTDWx42NlG@SJhQXdpP9pQgjQrE>QOo;bT+*XXguaFO_*geIE5x0Ujn5&{5T{;w4LYtk6m>iI4eSa!G&YKFyQ}l(H(M=!-}OyRT$aXlv<=Q(OzHfl5zCWoffMz9K|S8GfablpsG(aTVgh-j|?4;}8^~*Vh@X5jue;Ys%NTSjI9IMHJZ3=?as|sYBMslvI2>#`boKMi@%j34FSKt1F-ip+bO0J<_fS=eZjpY@(kdk7!&QMr2F9eyxw%=VMKwP)mYu!y}V&Y|zFPS?>E(5#tWO7kWSLg|IPWklKEU)v5yiy)i8)1>A;a0evNYsdTVI!q^77lHx%e3NVdyENd}XwAUN-CNB;0x&pz0s9;t}c~yG>GU93W$iDjsG!!jNieGB&ohq6+=#wI_CU9K90=8-AA^?60jZbHQ_4qVZXHtliQ=Oh$iH5LHO@U4XS}k_c-z&z>ehP8<07}Mac7VV<*!&{|$^rQ;K>$l;)drla>ihG5*6zRG0|3?>XN(EUuK!>9t5&lIr~tTf5Pm>vR_vfv8?7huy|l7-O16}VP)fZ?(*Ixj4<*9_;sU?|@^=pay)l8E!cY~o+eQEE(|W5{suL^m4|&{K&DbkVq)&maF>h$$TbEqO5+peAKtgB&^M{)<Vr)q(j<rJULusO3-H@0S+?CJRS6!>bb50J$_lo0#3g6IG(`yx@o50xEDzhU+`y6hI|0@kS%ve@A+dLmtVFFaoWy2C7P^MBjQ<m)p!;-xutl>(0k;3X>wX;v!2rGV;t18fjqT=Vg(|bel3;6*1Y?~?c#$sY)riPt16ddtNtT*OHM6wrN=7-TS&rTj`pU1&fJRjRw)e6fvdpdO-T{uTHnO0q$>LTwZ=85X$izM7NA$cr#Kv0<@X+W7;nK&#SSGCPkVFfw`&jkWGR0Zb=U4$57(v9bID~H?^DEsB-GaDUcj7$E0vc)n*sktFD#i-3Q9VK0%L49QG^7B^2mPFNcBGE_csv&G+)yB!7PqjNZG=wUWz=0)@-~e*CaMpsEN@kik634^KFM@wO)5jZo^Ru4^9tLvYH0>G9!cEXD7D}xY3Qe;_yI~eOsM9X3;!>&0ut~6rs+MnFA{c9h^^q=!_q|bX^54(uoq9{JwF99Of?jK-y^8NatI`aiTH%%z1fd1=mplE$-GMupbzltUqEo8`Or6+@+f<;cL$P+@4%I3um(E*nO4+#ZT1=O8)yW@fL<CZtjr{OnSu+9x0tW}}4$(P?8a#YEf|sy4GOUdAyZ775S4{@Lxoa!)1b0PkHQ4uPls_?nM3??ozvcn5&(CE;`m+AHEw*6vjc`U0zK^d_9HuzPkV1`yLW%9~md_|Fhba>j2zi@<V_&}L_>Qwy%2z6H!Ras3e>~$l<@qy0YB@Ko&dh*V|LvvhOD)l(#TE;73xsSvOWJ4pOTM3|)7`;nG*4}elUHqg_3?P0QV7aE|HJc#Pe)rXE$1-8!(IZGdks2^F{8|=HvXk@wL~@&NDq==P}wA0l^D3mx0pmHK?VYX>LMUarCV98ys=gxE^Q|p3c3oTW|Sn5G*NHG7|lOS@~JN3h7%K1wePipBKwp#-gz5J9vTH!$-~Mj!mukwB4Sod?CH}KVGCo9;EkY6)3V7mps|~onA?3NwOJl~H+qdfjgP`d`qU5aa`Q?m6ftf#Zkm|NRE%wz2E;$7V7UkCHb_;9Tw%Q>paHA264VMWn|kX{*e466BrybJb5q%{aw=yhp5|u(@PG+09OWzEZfR(6h2A(6kGvF~CQ98*fHxGBtvv2($q@+9sZ3})C!0K`mM4?;iK3PsQ=ZnGl;e{PYIV{!NH9--nKl#?^AzVx_Y_qlX#!~i7ooN~;X1*D37Q&W2{u9Kr*j2MU8K=MhD1o}A_uh;?_wC$kv?cewF1NX7sHLCOQ6~@71v+eIT=qb2S4zBq_B+vJz`R2UX6l|8Xnc*CJcmp5_Znh6$2qR`)W05(gdS)ghH(|25U}%Ce-=Ha+``8sujy=*2GmMn*v~*D{OUXKOPyt!IKsoZGkUH4j3%>0#p{<0G547M&btoRt@BRMS}r6s8(W-@4q3Rvkq%9s0kISbsUX`ISogmHj_+fnWWZ8f-wwcx>N;_!vw~`p=vr0BIDVjvb+ivrnbf)sjhQi2kUWH19v$$nP_6BW}5Yuh4!1mm2$B_5>-lK6hjzH(}zI-97&?@gAp=tAWCTaE6qb=&moZ3eq^+UQho)s7F<TCS`OuHK>(ta%ebROu}d>nPa}tMIFZKa+i%LYR(b?PVN1a=KF#4U?ENWudn(5Hn%bR2(u(YIG`DIed};h?cOGSY&Z#qHLOqB<l&50Vf+a3Ko(Y}tR7BGCGr|58Mv<UM)DMNXF~sqS8-O`so)%2!{@7bd?`E9QJKD^WD8&4UTqO|y?8FtpllaVOJB<eG?rSY638~Q*wv`eRja>=Vu9INRqGCLn2A_?1c|Qm6s8Z`1ks2+Cu?6>qw0}`m45ZOG2pT315EKj$6bzGle~<DdtZ2D!=PsT5gMW8*!NUNWZAtk9+qr;?^^$>4aqoN&-CsIU?vx-!mo-UFcRF>0Q3|Tpi<eINTNY__CrQgLZ6rmK<nct8i+WL|x}bm|5Xg)ly=SSPu2Q_No#h?(xpzuMtNpe)Kamxq_+7=dXm($v6ht-RBFr9vR0;kAl|fuA(%lVrzKgtjsh_n`K>(zV+9R1rK8q&e(<69oRgWfu#4r(HSdCgr$wi1Bpq{u$YpiarwMssjhXVIB8VE8Bn*ulnmIasv2&6(VlN5jjI|2cu2;T#7QDljLL53o-@Nn>IB<jS&R{PY#N4FfMz+u?Jl*JM`%Cc9N#$`cWz&w-4UG&C<O}L^^yw&NdM=OW#-*T|}1w&b^#WaN`h-s>!M`3K)FZ)^Wy*W1&{Qa8JC!dVb-68O0|Afr;7#&8(o3G(qc*i^Hppf=s!uR=}zJ$c-fRLv0C4_M{mGEajjSf2J1$oGheK}@Zj|)CvbkB0ug5!O^1>rSkLke+c@M*PUHoYupMfuiGC;Rc@zqoKw$mNih^-rg4m+fMNIN+0!&X-PK!pD^D53&I1#Xx1tw%#S|80W)p|AoIMeK;<Lf53)Z9pO{!=Tk^zh!6VQlux?%>u&ckx_LR|H60C!R6gQcZ9PaI*0iqpF~;cfoqSxgzu~v_sFaSl;Gpz!w>rXJxaMQ_Q#j+p$7|>C#R;K<9J=afLVx|fUVQa)j)e>bJL0=y*UJP<<hmTq7XwuR9Fpp^`%^cU{sG>|%+WSjq?Wi!7dvBHQtvLSnY!@Jj(T#_#;R==W73;i)+{+3nrzz1=8Sjaf1YhfK`Xi4vi>ayf5wmQ9veEikSBc^-RX?hi!WLdzW3s^-f2IaOHD8a1jd%g9rC;C(x~f5CRI@@i+zS1o17LFb0<G^aCpy~-6e!}*=4)5prkA#d~>I6$bckiU;_$RScxttF$9)2S_PU0o#+!W<YmADrU?L&NF<pic7b+Uic6$kbT~pPQ6EuTT|^>K)l#W#)x^`jP^78~9tYPH>P2LkLy``V*a8w@ZfJnOKw=FL_Kw>)62XN#syW*>qsT>=M^oX^)F|?iNQ*3dAntE5Zn(Cpx{hnGs>!5MDAEP<hfT!Od9Y_6DxnFrYBH{&U7pe4g`aB6-&MOTKl=e5R4t!PuPQp<<dn~fl14A(Yuk~8?`^^TwL~jA?0ISWV1-4YqF!7BM-GqGwurz^pAA?{25?-10}m)|Ei9M?hxaK9H`4b`aS)a*kRm)A<$!~ZZY9vrpIbP&-zl(Lk}q<E^ZE8qRr+ie>KnEToYlfhglakk#(3A1C5&|zwrilkW-J<w27`H^XfzN`rvA|V4-Vg>OW;k22%W#><hSLa{U;|lfI|>y*>Jwa!UErelcZtUk$J&BMp5U$1AY-aMpI<^Sj*P5KyX)GRU!PZ(nBz0h)P}&5fM~-E{1y70rsX)8xFyf2vEXHs1zE~!Zjh+Qu>_7;~aS4p6S`WzP%TC|KIa?JRXVS;86Rhda;xRQ|`apRqjnm9-inbqEY7}HZBxhhuK*~^j?j~Fg2s)Sd;HQK0tJ+otm`UrDHg65IEx?z@O5B&$gk$rDE#TJJfD_wb5GyN-}DfMaCLWw7gYBO;pP&8nvwg$%@7^sySux4pxh)s&(%cbjz4kQI}4%6!q=hd(tU=H-W-b2%uOM#a6v2pV1amAIf32ZLOM5iN-2dxpJGNKv`(px3>CVBwod!xRjLsT6=3%H3P3XtfW}F=>R|wB%?q892}cT1oCJ!7Nu#L=+y^tigu*%<lqkwK4I%yG{c=!bfAZPKBa-597wluJ75*v&^^L!F512eW%-JjR`@~FlYx3@<Ps(YpvvmDJir*+!?K2B7d6QC71MW4sS4b068X$DFg-4ks^I~mxR)wi`!P6q@j`PfPGyD$DWoWBJK!v)aG~{Yob`W}tW<=1W{>1J^a-$ZZceqInxt?7^llB;syM@wX9n4W5WcuHYh+n9D6#yI)0x)$xjnJ1OE3gn3JSm(Yr8S?8Yb1C^Ga#jYP>NtoZR=c1aQ(t+`!bO?_fVO^c^cZJrF6W4bla}HyS9hDKdc)EPPU;49K7NaPER!&_k?aO}zpr)}gkPW5uG3lg8>d0vNQG1^_Q~lcn{Cbmp!hS;K9PqZW3`68p&aB~2()-QUo*cft8|G#ELqNu+N!t7T{ev8jPky7p$6p#S%lMZN?AYvjM9=|?EMSmc0no!V5jKDm|L@(6X-h-B~xJZN{qEgEDg-WvL4TPt|$alY+gC%<WxfR-am;xNm^TPPI0UrJROleh>8U8GVnE=R>FN2_B%ijVT%T8Rrq6@kDrh|eq&)?VsKJYr#j@vGUoK1D6^6AjE-PE=9`@K$mCBH=1O@3l?g%}MCacjR~tSQ+1J(ie9df)(Qi&8%Gy%hk6)I&v2zsK5%JPP3hfn-wj{{?|Tau3M(>_yNglmx={7I|zTZr9~`A<*SJ9Adp7sZu@KKq*wPeoT$Bp!506nruOGQ{CMUIPwDi8Rzp}JqiG!M<J@Wr@r&_bZ+yWTZ9?I%rsVBx;od=Ty0;O=joN6u>k7}tHi8vio_gl4jygV4FFf5J+k;rLjX2D}+aG@l=k3O#y)e*MU`KYM@cSOSQ5rF7RgBj1P99Jdg?kuUdaOAGIrX3|-<f>^MJ}1C8m5SdHf1>uYmmROum$fw+U{Qgc&AM6$s?Q*y+pX}x`WuLbh2!yfhS6Rd1HoMU^X?#6^yGYi%^U5qGpSh>!#Cgdf{uKz?xZ>aDB@bWP~ql$IlzA?&~HgAJVm&w$K$mD-^5OuODjKdxc`jMhPjJ20xTkrdttS)F>vKsN4PhV1T;gDGA9|@nlE@U$%1;7nU2s8oYqHDs--whu|txpq@}r(Xl~GJA?sQWNNGd8!<h+C^c2#ARgY9?``0HW4eC~=nAX1hMqN)SXT=iF$6TkwB-(~NU}53q2>9l5{H0oBjmuiu@(ak{2phMD{R2@VOIa@F6TnWONR)oJ(^m`?pNLRyBkr}Per&65M%y<QZql2{CWK(ho!m9V^81E^FqJFk5+F;9w5diRM>f%q0<QMX+EUd8l*OumJr9pg+ou2HLn(?V)%e<GsV}OPvou?TN%*Pdn^(aBU9HmjK@xvYm72KwE45}wO~1rLl7jE8~3vu#LwhLaD|1K?Uc65fsl0l74hOKm`JS~+B8_9lDmE8TEsjg(2`*@?6Tk@)#CsOS#dEy6U?|XZILW`798eGcd?UI`nFGL9t&NAthm+jaJ9Md0c5|<c;V*~W8P;>gY7IY0A2V#@9yKQRs>d`8tK$!X_~dC7JgSKu&RDVWUF**S}+9C$`G7Bu09Z~RS`Q-$sepN&>f#Lmo~x9&Pd*6EQm;2YU~UM@hp*8unFg;(J3_rBEhY_+f@jN^>kC*Ayb#h^GjVQtg=+}7%8+YMFJh*^RAL1GqhDXeF9DJ|9CLrNdOQgY#kX|kBoMu4j&CmBdZg15-(Gq#Qh`|-ds_WsRWIV4Len~rg>k+ofSBK-mnrf%jo@IBSM|M7sN@ds{coK@BF<F+~6rLdGt)6hSQ2uzmRVo{QVr+I=ed&ATpHw=&Y>a#9ht-r6Tw~EhD>BUU4ZLO5;eFA&wq!{hyU&rcGFi?<JI+)H*QFPg`{ch1bkL`M!ax4NwgHNw0>Q+yRS2)+WezAY$G_P#vfNHz)|kI01;QoT=^kk^cpo8QI_$!xhs7SZd=k54e5>XZaL)+Jz{`TyrlXeA|tITeZHA;C)F4>5d|W*nEl2X>qHIRbu$%r)X3kog8t07af!5mIo(?1qEC(WR&q7zHf=n4GYuIhR7gs#TEg?MPB5qz6jvx#he5uHbPVcY`=g^LW5yIl4id0A&}r1^m2@i->czzg8492PHA<Qj$d^I<>o*PVH^$zo%gfnf70U`thk`HnLM|s(}aY+hbRykw-HD&HuTDcDgdBMd0s1|5OCsHn5O>F-JH0A%1Az@8HaQXVPv7!9cL^w0S6js6UiDJvxJd#fY9l5)yp@g1}FQG$7IagVZUGzTRrNb9%wGx!xf@X>)}JZOsDne1unVhU9sURYpNlp)E~e4#ZOpS2`$Gjcu8TK*uO0?{%}#vw~kdj>$Q;4{3z!vyvAse9_5gAfC_6nxK0IHM5MK!y~4qf4a{H>#RN@UOpJ~SitC5Df5k&g<ZW`IdzFtv1sq;|3;3-00*I(!-nBI6{cugu0n0fe1fYZF0zfof*vdO?M8N!oBQ?C6E}6<q^zaRr2I9dt+C<w?fP`6TF*%T^kp?$ox5m%b6x(UalN0cF1v^c_S7L<uOdxTC7{L|8aXe~#wX+zb&3MZwP#?ti+C_ToBXjry{|BXka67;o`<W;7e!w|o&2twE<Q0tt!GdJA=H65Nwvfx@tkwVvw9L9YDj{DP>LnB8Oos}Sef6m+(DO~lyLwbd#w-3JU%GM06_t{!6M)K?^`sKA`Wye8AH+g7WNqr0a(43uz-5Ki!N5eYXs{h0t7e_!bywq}G~slsE}+}LP%#;+>g2gp-EpZKMs4$MM^YnPULP{-f2*kA5a6?TU24&JSLM%4hTYamjNsu?zVZ#)A<p_R>Y=nlJ#lZmoq?4NNHq1EEcYcRRdu7t5Tv&~S8}`D5jG`NTSb-+D)86%fObMmgf;$nPj!!f7PkWMlrG4Mg&U1Ny3c`&Y+jjuZUB9$zm*lG^8tSzM$u-HVS^;6oa8_*+`%PP(_HtimeEgS^2|$8Nudisuk6m|GcrfRu8&E+NDSVa!5#Penva+|qO0ZI5|_qQ&Jjz1N4(7aOIz~=ZCEi_o`{2MYRtU_OKz2qB<5s`(7G8eSXATKY&>m0;(t9tKv*CunG9^S0(jxTnoEikc9n`KZG}AlnNak44BFQ~YZ*~4lmiw)y9XLU-gX<wsb&S6l4pbz-%~2Y9qT4i*nD<F>_xaS7N4>KalQJftzD!J=WA)^toC^GTxde30YPp3!rqT62P3IVZl?h2Naa5R&*hcR$$5a`xZPTC>x^Zj`T0WPskFA#9q7fzuCF_>6XGuk7XbSi1^bfEy+^TO&YyekHVu{9sN-U^ofG{bKMh92`w4GInxZe#wjKwOu#yZNCl?qM;S8l>|4E#}ok=*I$Y-4_khh41kKq_kj7rSAy1nnfv&ke~)F-(E`yp{@v_S*yAy(RWxT?SMFe-4T2z(V1G+Y_PX%GYB6RQ`TAOZ(7#5`Qxo+l_m#`Gr!sC3r}<)~x!K>?BwJXHvY<t{O?PYP4A>8(XQB3oXXYu22`N|P+WYJu7&eGW#$M@C4`dTkCHdHM~?+fyjFF3#O*R2xZZsQGnlt!)@&x^lt?FbB0+x7)ev&1=DM3?x;><?U?CP-~9>`s+j~oBvNxPo7Dum(d=@i1j5&jxm}hvo2~j*c8st!PD<rA1$Z9OL;@yno3so-AEEpJi<#Mo+706cT3l=1!VFesE$)9LF(m|DB3%D=;p2f<(##=tHN%%a?d>tvmSvGCfA6Q^AE0l+^RAixJOCR$%xq8`x^rvnH+zNu^c}3p<w{9meAD<c<rCq9qzuygpP*7DV1jvgD-p_#Jt>_Wj4OjB%5~1oCtTPC4|0t`e@F(9;`cCJ&Ffpb?A7N%Jj~s2_RvF1$6+uS_ajgRN4x;ERK!=8zNLP>pWXLO01P27jAJ4SYeBaW214Nkc*XtBS!f6@)9=Zg!%G3T-!iW!b$gPNGu*O?gcvLl^G>T&e%q-qyaYt@W{yAWEKZJ;#nb(R^<p3G=q9DmLA=uHE<935Ju~yq}zxK-59Q?^@Yo0Oo$4+4*N+}l@4JM-02c#Vc56v>b|yupK)X(d>A%!y87+(n<C0hY)CCV0_Y6*a=Y6j{V~!2b`wF_+7BrL09Bi^@)fT}7>%8aQ6p;ftZZ`o%po|68(e%ZyI(%@o3u9owjD6<-@08sL3ffrU%Q63T%I+t)_%JL+fcBFG<1y2z9ZytB*-wo!Vr045jzK^VKh*KaqG&rnycPQx_Nzcdiu<*Wc$>(Z>j9PUi%7OgWGv<u?`&@A@~Y{?N4N&fam|u`PRsBycKh(cffzrpRjEgYD?A;Z7~e%the~`pdta?D1`$;Xj;rO=w3V7r?X#?I5mXz!XQ;xDnq`4gv}rr${;U^(`Ay_CMWSmB1m*W_}o?8EC3HBAYPnoI({bQ+I0_vei_@yht6%?<(VRte75e5Ko3T#CLL-4N;pQ9k1uA^BNd2umAq(v*2TBccWqS03bO8%!!VGFY`MWwQ`X!u0PG9el%?PHi|v;o(1yo*N%E-VrVv9)&P}1Y`%dbN7CQ2z1{Ll=>yQDlM^FN%B(2<$b#N?D2HdUFW?wTWKA@e77EAqDriEclVdhMr$AI=_y0lYW%&8+R0}~KK7ogWnO><wPKqy9Du;|R|&Ke=lCa4uBfi$Mz@hbdDEvO=bDtQeMAgC9G4LlW0BlA>v2zosMT5Ii)>d2if!vJ2=oTxxr1~_Qa1?(-}CG59(!qS9^xWz$`vD8&50gqy`DS@CNlB2ewotvv2{kRH+z@sArPVfyaUd&63TUO~o9(yXbzRJK}T`UVWTe-$JD|wPFV^F45>td;PoH?mHjm1G?p3loXFPN8}e9D7P?8~SJ8d{5J+}(hgK;l+c%6upGh<Xo(eU__;zzm#e0ec*9bpW8$HuRsb?^finU;ABm6;ewg)tjDP0~$EBH|dYtlO&hmOa1g>V5|S;z)n&b;Jb|71hriPFRA{IS%@N>*mpsJc8M7m7dFlT>1sB~4efBf8A^4Ni!a41;Cl@#Fl*GxTuUcq<z>|EvQ0t(VZg<&`m-kBU3zXP^~BI*)<t#6Vq!y&9N-ewEVSu0Q~|^6*_>^7xUcQpV=|3?Rd+(2(MY$nrh=JOZoU)0XlysO1EMryE2+~^G-#0KoS6ZjvC>;+Ka`a0K&z!I1*5<v^0<WZc@DT!1_BWGcO;VX1{I@|-vP#!4<*3ra*R=c8JmZC5XLuc6+#lrK0>Ncls*g_(%6*s7*Sm3xZ&ALLs81qd5hl>CFA-OMLHAj0GldD#6H5+X*6b5bE@_clGm7a?3YM3nYFlGW^qPdXVl<pu!IiOP!t#&FGn+)Rn|U7hCB#3FbCzoxcA>rGUEWEp^95w9Q++v=Owc$l8Q@TN5J?-+a&zaF#1MaOk9+BAhHz@Qv)RS1HKCF^Wc1wTbukuz!uBwSCT*WAJU%b8phxzpAy&lMKCA;?zSY=@ATbo06`*}mf)#sd}b`SY6r|ZgETcI&7me7`Fva(X0Qe2+|CO-(CGLle+WSc{}WoY@X7QvL!7!=QGOSIBZcCri*muR2h&Qv3IQ~+;V)>Ii{DfVRZWa6-~xBpgV2p4^at3GP=W&jtplA<JxuEtKOhmx@qCWLa5c9QD{&9&9i=H7vIw#ftOHI^j$ifU5s<w7YwI!KWHixW1`zAH6_^I|mCv(9+PN^q`Y&q-uKtzoiJi`JVcDK?fksr&5mLZ4#NzXCM(@E_wxPX4OuP9Q0t?UNVZ}8)%30K;lIGRmAlsv>MMrE6AD+IvwHF_EM%;vh6x)L#=2o2zJAdUdAK@S#?ZTHS_GQ`u_WAdzNsj=4*MQqF;RXs@r+!U9q>`p0Gh*Mbh#12kQmV$MM>$#I4JSp62n*zX^GW$0G!N$WCS%x2%6w$r5?c{sV(jt$Cvqf1-nw&8x3Iu#9_d5Onui+QDqoV*hXsv_pKdzcX7v4<xPMz=RYiCps<DaR>BXSIgU61QbGM8vuIA>LaUXSCIy!*>NqD3B@jjGC+M~$>S~hv3VZ+mn>CO_x04|!yiHio;fjX;s>O1R^QVX|M{$u3+#2P)?HK75ZQV|fn%`Id%X*VFU?J2?ZaqQbHoCxtLqF&iBMP!-n)8CTKqs%36qsZ^I2iJ+SRfy;8tVW%%AA3ncrf;#D<P@&=6_JkI@e_t|jVDs^P4W1WjRHLfHz?4c={Sps&{C--Pzer~9^=2r*6m<W{w2r=D;bR~2B$~(if7=XaW6&nf^`={D46OiXLSku5ijfFFTw)|;8hS9BAoWBO}X{H?*oc(Mq<H~Xt+YTW5l3l)IY}^>+KNlETNn{L1pl-E<$IjQpLL))K=`VTO7E;R!jA>KBIy2&3QimqRkt9kUz1G8%wRs$06yo9zJbv{?8_|g}O|$5Z0VK!g06_*Z7`0qObyH2X6R0U1__U8Ij7j;<DZQ-oA$R`nEL(@*(`FlJT8v2hxGgPQ`>dBRa;czQwtmHE%|%ODJclaN+t{S9ST#(s|cJGjgyU-hAMc$ZNCDPsCH=Z-rHKfQ#24`4wW6Q?90g+t&W65=;*#8}Pw(_Oww=A}TM;Qw(F!DB|GKrT96w8uV_UIXF_f9?=(f3^!O7SW>vT=ZJ)n9~Rlp63Vrcj^jTrbrq)Y<X`+X>~p?anp_!r9B*n;`kuk$aC9W_IHwu$S5&Rawe<&Ex&5ouzZkIh6$)y0Wt@7RM<dYuVWpd<KIm}-`YqLb*rCOS1SMm2q+60BA0N3~pkr>jtW+DmqfFbIWZI*$gQHmQJ+MIMNtl0VuX|eP<5)-!bwsxQaf3aaAX4f(u*)pZUB6V9upwhQ^wJAC4%hf^#?L5&Dz@Q%rNckSJ{(RVWH;S409chuWq%D%4#+)NDHe-z+_D2_9^DRgBVq+-rbV4%eE=yu;6K<x6C?3yznR@gX{ZAq0QxM<9X@w57nNripT&vtlKZ5!YND^v1s5@ho{Yde|6b}2uq7;vBH!1=m4x-gL96y{-WXGx6E4WpG)}k-5K+=XK-A@T_AEP<4D`*xcS<&|DG2UqcySVNl*iY8)w=1iDfucDv1?y#d>f3pWf(IcJ6)@PTo~xC<_bcIMB|ZifG5|>l)q}}didO?DsMS7A7Pv)&E;6=He1R|tbM);)t{Ga3jTW=)^s7^Yu)0h2vX-~8<1*StVP}=rr-t#9gcp#Oem;3L~>Z|HJWYzy&3{hTf^T!qlgZ5ZeF~jF)YDV+czM*z>%HAaxUfNc8IPXFd{F^GX}`mdNYn^Ebp|a$W~1>{<_blqP{g2!Q6C6JD|a+HIoy=b7V4!{U0z&RPm?M`ujJ7VL!OZ$H8@$)Q<unuqIcqwR~W6oS$;Z<bq*ZS07K$ZW<LcbE-@IF}UijkPFAHz}^N@F-l$5bJ1ur=6p-J$?;f>Ni_J9RtqK~F8E4~*h5Mo4cR{b2WaJh5u@bF<Ao@!y4jd)RNm100o|o32I_3fqHL!A0Dl2I-bJ<e^;an0{V5sqR~RS9A=bWS<~|1_{VK?)BpTn23Tx?FF5(nYMrCkgMYuod{ZlG2U>dx~NWw?Fcet`L!I4Zgyl-n2aYEV9X$+(OP{JtpiWPLHv5HtAxS<D^r@RWrG0vU6RS9>~XVRX;8dTX9z=~!oC<b>D&`Iv52EB0{aBy5Fq9nH**s9>ARuN9w(}IM3K*)a0C~J5&gvkQngvb1uQ8&J}l$@veKM&(oxofkqa%+NSoUARRN*cD6Mux4eGw!Jg&Ocy9?bHNmtqO@m>~j`BAO_4=8yZOG7<ADY)acOon(7`HUD|s>?RwkqwWWC(QGY)rLV5YA-62AXfyF;fS5wWfdms*}ae**0hj2>@hF}yfBfb-5@FkB}<AtjzeK=Y}pT3L4?;84R1@^Iq32tk7_VFOOQNx@bQ0|z+%yZF@*AkihiW|c%favnyqH>73PMxOyL-E$t6<iysiaki3(0?weZzm8C5zAswRxHeFJ8K|0n5qpE>;KaIvW7`nNH{C^1NSlpZ43_A!AN}6o8HU*HCWObw17U*tX!9%8{aCbC4^!7RRw*tx7p4Mw0;iWH^WmU9zQ_~(EgG-vLUUY0xO65l1xxc##(nT3b5HEZm4g%pfq7UYGHn!D<YWg4eyi=jI`1e5gOaD7jna_uBNAu&c(<N74bgir<0s_fQBDKPhR|q6TH7DFp2PaXuOTd;@sw7y)6ZGnLONDQl!Z$F%wxdz6=!#4bC^pV=;VM3KhMiTpOFfDwDu+m9tUI50x|q5RL}FR*g3o`BA6<tPwan(__$t@KA9rYYMMpRk;^5!1`k|Wd!GyM5asZ%f-R@Ym&QUYzYJM)?5ag{?<=M;$w$#e@y)>k%=j}{~GUELfdcnsIZRyNp4<hq7QCvVa$%07WU9V6G^j7q5`f)ZzZLoJ*YiZW)q_4;DcD{JaTZCW%1-Lt3!O2_{r{DJc@W!I)-N;9zPQPbB=^d)tBbf?Qu8fN;U8;&lL{f%(-^~%7?AK;DRALeE{R)10sgMA`=P@_x&Y773S`Tw}!;Hu!vlA__ErY%;_)&-Dt2xMmX}uC4YFtdB~l@M*lZaP1jo~c&Y8$I|lmE5Y*8^1HCE#4&4Mj6h|MLtYIwPH7GsGq)w#Owi&Z?M-;Li1KATXBjL`yBs=s|X#Wyr9Bn#BP`j+Mi7o_(X1q97o@ItS00T!prV)t;J8TS<IOWG$SaF?sLttz>?rny`Wm?B%?)2&$s_@+5A@kY2pZYpXVvXEC6qtY6&_zw5yduB~LS{4Dg^<cdb0Y$CT}WQe6vko3gH_YDV`DF5uxIAFQ-Ro&c1)l5LYQA067<>(+t78Q6TcsexzlpA=5Lb86S8+uT|GEGL2(|Eq0d689zp;eFWDkZ)%6TcS8IKi-YHF<q+nic35#=FZ7HlfQ*>|bz;ic~GH=!O-a9;1MF+igZD-?Wrl4gyrRuIFXkFb&xO{{)`!;aV6)Q#8dtiw@bBMk$xQyhaX0JFeb9WFtr#l13+X?x_Vb6N#xq!?wb?sxFVDQcX3@rQdW-X_bcmQ**daGoELkr2S1cQDT1N_5o{y1i}7&q1z?m-?smlu+Wdnw=w2a5A+m@tVcjoTIRV}vOQ$AnO&XuT5+dYR7zpLLdCX}3M<duppw3kz<*D?-!6O}0y#Fs>8w;`eZO|3-lv0J5y6xE=U%+;DPo$eVU2A1S^KvU-A^_b6vrJ@`44!_$G6`@CwJTvWb^3sw<f13Ari?TEB?>N;{B#dC>aO7F9h5hN%g+Eq6|Nqu$*peTo~`YM`;kFA!hu8WwmF?L_wZ&>83ErzqNZ=@fJ64`Bnb@%}H{`NQz!}jIkhV9?Oo9&HEz%U)9<|rAqOVfNRxQsb}YJ9Ssp`k<xSn#H4gskVQ!9gJDpj}eUOi<T~B1rdi9A5xsiDAr|CQ!D}wF&ptU;Qv;o545mU+6^=JTRI5jeLcCtW6v>KdU!o{4;e9pXz8HT9!=GOF_N;!M;J|i`8*pq@wINp$2MFYZl-J?-N!CIA7hYvw#r_?a?C+LNPf!23ykEioJ7J0vGTl#*YB4aT$)mjA*0%`MOU|7*m)UQ_8-i`@0o<n9H~8K))7sTn5X`MOoKrPK>R*o6J;<Myu%UoW44Qi@^hNH733Od`~hw=R&u=_vLMkAwU-E;aB`>dV`h!KtF_eKtyxPsc}t`@e09;k7>iS`E0=3v5_YP7HZe1?ku0%@~FjwbTp_v(samp2*`vk=s{)bgNB2Xr08xg0pEM<a3|YVDT<K0hW@{-=d;2L>oio=GFoKL#X?XV2t$m$;#Pz38<k3!qG-j1r2m87hbOcEv)Fe{NEN3V&kkNQVUi;mZ;YM<kkt26K}3rslns>6(adR7QuX*I-Bj>WHK+m!A@<#?RYB*DfzU=9*ZPjxSKbvcAHP#y%oE~0ut{QHpBFfaw+Vf4cOkKeltz73lyR`j`jg8yYA+V}A`-h5m^)CS{nO@i#+lgo>}02P=Bjg>Bm;6N|7rd8wo)v%Tk?1Z*3qT;4BBUx&E*Vqj(>P+GxJL(nA!H##-!)$&}8CAsywe#RPyk5*SL&X)gQ8^3eka#<oD{i#ifauzYu09AX9TN(+OOahfuNjh3igW-)~HX6)3gY?PH)g>;Hv&);Kw@@V-##OO{+1XsGxLrEv-uE5`mg$UGneF-n4MDvP==7wl^^0lEA>WwKNzS&d~mPkM^gDjBOuXuaqW>j53GhTD|YegEp+s|tlv^k#R%Zrwrn3-+<nvwtT$JAo_B=UA(p-^V7EXQgH5I!AyZ)ljUwqZEV;h0pCVn4MlV5zqEih&sbjSZF?hEq8awst>%c@=f<Ewr2pI24p%)dCdC1>8S22p-%k~cdBzBiOA<mrq5qapkCUB7?0rOtKLCc*`$xH^G%T@7C~mkWHyoPnM%W@Etv%>;y6=&Vdi4U5cbuPPNxay#4x=qhN^$Yvt%L+Ie4XC-gn3|O0EK!<2ypf2#J=iQhBPfrJ!-9?-;@Yar54M<c66Yy3aPZkTP-V)TYQ5;qa3v4F}AijpE09A?iq<ahCn4iC>t>S=f3WFqv<;pGlwvkT*)GMnEc9@UD$Sq@2Yu(@7QDUVRZH!^en|BspCo^_q!WYpfxT70dt*$b1kC5Aabwg|ZA!44!C%kll+-Y6b9RcbVTCK?(FcO9G&${$hZILSz{Mi8X=Q#7rwX*kW1CDIpHCdVXp=0Pzjc4%_lR;LAK_AewGt<7(xu+sSNcBDv;e%=~R}5hNDO?ZGJQ@ii)+jF9~uzp%8mz9PKx;WPxgYYys&3_CxiS^8<PO$OCS@k)2mK*ssdr?ZB7K(xJ`br&%6Hc{Y1`;D#qn<OnsV1a4a>yzd<P3>vy)yOe9==Jez<@&k2L+afDb+*-CJtF-Ql{#IpI5kZ+eb0cNg0oR8x|5@|xXPHv!nAhmwIA6(^ZfPUYCo)vp63w8={B~8LK(o#(?ef&hM|69&HO>y!xNKl7h}%{t5ovF(=a7tKz8q3w*)mLtlVDVK`<)}V^2%d@4_ubDak@2o$_a(>86<inXjIX)klDfV~X2v>1Tb62?x_xYpeD9hT4o$fu_{pNQEr2A<tAd*DkVvtV*vnkXGxR42h@5R`vkcR8_A+Qx)n7T0-p^*2g7;A>gz&56{#ZZi68pRXqC_C~Syzxp|Eq(4)h_@|cy3<m&^h@T`GFW8ekgCP#&7`*%zT@b2L3nd^?PYaI|3UqAzQ!8E&c4SL^X+$sok=&;IN7e5*gt3K8*=>=TFqpTAb#j;EJFZ7e0ol&OYJvgAs{YWSUUKX!CP%asqr8`|VSpcuW>#tOqmhK5p#TkVvXJXVaOgXJXidim8#r`!-`7}+@iK2?)C6*|o09V#7G>F@8fim{?deob_4|}Dee0wj$&xhm+;))B4LvUAH(oDE-;};&EPh*$wFN72t&%V6^u_dxNfOiF{ZAIR570n+!juLw+lQY6EE_^#wrP+PQ?GmtP=T1P!+4SY2f^|T@hss|<0kE?SRY5}}MI<8mgE5jriwLt=9zv12eL)o>65c{&!V^Pe&{8dn{3+Q*6n7)F3`A}n4UG<7I21t~)O$2<Ga2W@Ho*Rv6c|1?trvl7?O9igXRy6qgq3MZGdxjbst%Lzjr!xDDS<p>QR*#&IaYydS~SUP*4Q6~?;f<54C?<WyUvt&0SivSBLQU&x3A-|SA<!qT(pxe1fVn7LdkJK*E~~O>A2X_@U7VUETsK;IOj)^4a>H_yrG2-0=}3KP8n=DQHW;70s^~c2+;$(-iRc+a@Bev91%i>6Q{@h2M~_t0sItH35ABsN6g-*U<+&mvwGLTm|c6T2I?V`<0Trz_~K1OgKe!M7s~f3lXf<T9_z4mC)Qy#fjn+AXHsab@lKAq@Ia{p)&R!=VdRbb)bg+PEeYrj{-vydC72d08hlKPvT@HtM%0bOh{eiMiByf<jTI7=a8{6A<_JAgC<IkWQ2hM}xoqF3wu=|~XDZIVNt3p)!;v1I+h4NoaKLo23F%5&3~Y?5sfMH<;W3)=P8uDBuM?`UeT5vrsUb)Cv*<#hgmFAd&InTj*b3CC7YkiHx;J^w*N6=qFQuC$&uvEsS<*f6{@htT*Exh2hj>>}<4RXK>mr0(E$)h`(4{ORCfyMvCVQuw_qkXLq!nUhz9PC{!tUcUlRc1j^CLoF6fV~OnrK&Jp($3aDRS`i0(_hxl3@@oQjmuf*KQ27w0D6GtLH>`PECj|a4NMXnV$s^6%>AXb4C^UcenM$FR6>M-Mg-GlRJDzWf-m4w)C8whPakB$E5>+Q3UnT2Jb7*!lWGhF+4aXp(?k)`q8CasW%HrCN3&QtZt(od526+uh_`KWN3s-Celf(xejaS1Vh)`yk~K1TtANm;fl{kR{@n~!i3869G=A*S7a`>k|Mrmm%$x$C933y8fsEePQ|=0R)Kr$eU(&04CAPz&w%rXA5e*2X8NZh=!aF**<rdRQn;C1M?|F@nKvmhF5IXQ32Kv=HnjCTN)oPDs(%{#Oequ^5vWU~o`=w&GaZQn(d2z(HORUN>|u!-ADHAN{!&R!r*JJlZ=$ON_n(k!)zeY(5!6u@iWEL$XHD_3llah`6~X2fNqVM+e$S(qs<8B}?IG9$J0aniD1zpLI;heO1f@iYCldt{yJ=FW2D-b<Gl`{H=?Ib&6M;UMvkoRcBwqSP6IDd_E<loGG8Pu~iZeZpyy#}w+SB=!{Y?rRB#p9H*(+9w8VsDMB7I($?p$zN`aEwzTn2Gmp_1Pg8;-2bTyu+q=P|IUkQ^xbW<<~Q)Nf&J+RPZR<?YihN*<DVC<b)X!o`@0D<=>K2avCZ$IM7`VLuKw%F6e!lS*}+0jvhA_UfLn?;>T7kQ^~s%SsaOOW_5Z6^$-g4e4Kt+Hy5fWi4(G9+@R`sEhr_s;#JQeNDSlUK5970n>}%Qv{-fgstNWE9>_JX9<5($gl9bDj9M*T_ofcj0v*9Ve0E92O(or4dD*G3TBl$Y(#A$q};W0L@hfN_z1)^^W&n2pVb(LJ#wR12DluBJjmN*#aIT11QijOEhfz9$F-c9t@_O1aSchxpp-G(`|;wd_t8ve9*ppxq`zSr`A%J$egC_hc1SbQa1mupq~;r_7*J~B7O`1cpYJiwCtTT59|lRVtlH?Ea3L9kGKPl*=B3Or@zo!82fZ}=48N2<d@L}-wrU#FFJ6?4IPU$6kp#n#uEhr3s1d>FH60*_#YV-9s(?^ILwFn6w`Vf(zscz{tkpfb$%c}3ZEh=beM##EPx#P4Ry%eQs&oA{tmRzgV>dewY+Wj;|2S@$8E3v!fC%Oo6`~VWmJs`>ZY^P~{A`%1dt$+%9^1M<*$$1ml6N~zi10)&<$?daA82Ajyn7%uq<PM78T!Ht3I?L#-GNB4DZUTkO}#<lK!~5o88+EIDc}hjN@Jm*z@jYE8Hbe28(9(2tNM$?4cway5+z|ss-Uuynpznbam1Ox`sB*OkC9p2gVGp(eFR~(5jILiQ|WMI*6SRZt<Q1w(}rMP#+2LnMB3Not=W{csawva>a3E72tMmzB3+}?hLnETlfO2EF56!U-<^N`lflxikmKWU>X4+ic-*Az36Y16?eD~MZyhN@XTI-nz8Fdd$Tm&`FniW!szli~U3r_-#+vfKP$c3RL0&MD;;05S?8u@cbsi_mZT|d60Eod0EP}Rw3D-FnQSoZV*_i<+_QwOpS6>#*l<p0}A=&K8&;s|&Sjgr>3c6P(N{6sF-Lq8JxlwlD$|MU%B))j=0f64_X`wSn;?)e#qj!x^h1~{sj`JLFotUG-;D;YfDM2TBKqSm~PnW!m*@k?$>Ye8PHndo0#4^B865jaOR*Eq8dkw1%ZPbjAS9&9;25o!_5Y(*2DWIXs69v3x-Y%y)_**Ab;<BwjLcvES3<k+(?nf1Wl#=~J=`W`%9cEkW94V7*2Q1H6o`xaTsgcNvk)Et7@e?@aP3wbQIlw+OI$l1LWP(fv4SxEH1hi>_BExqwLR91e4uJ;^^kva$`6#4c%BACYXzhO@?GL`WBy^X#0>xt8;pee)%&nQl!wqA96?2Gg&nxPPTRK3##t>V4U8)tdB>xmZd5EF@V0!P9@7#{my)g2y$*MvZS%AhkKO&lRb^TY4oY;qk(O*knUABp60tX8{tRUU6jP|ZmMy)MOmd@~g7?S9hU}mZ$G%$h`o_wi1Ug+<E+PLjJ%t`tom|8Dk;elrDi)$t))h0$zvQrLx8y(r9fzBySSqZBR5+o2;X&lYe2%pv%DcBPy;ROg*I}?ozlkJ}Kay-z~uR}6n(Ho16f~_j3FRd__GIbpjM7i(!o`=m87?XQ$bBv7qP^>7!3MJ@UQdtww;%~c^LZ!Z#^0TqUo^A}BY$STXqhUIQ@-1uA(mImr4BpT&bH)bA^UI($DT8S1Pk>0Yu^u8&fl3ztfJs<0u(-+7#l9Z(SEZ#>6Axg6^?v2aBvUU`CqTtL01gp_&@EP$L7g2vV%pK!I!E7c1f}{HNG8UD!fY1p@qP_77Z%ubzZFy#lJP=mA<@wLU?_36m~dew-z>6fYM~Q_x?x>0D5I7Z$kI4uai`+JD$FgzxLK>B26+&Q!J+7QO_XBtdxmnqUs(Z*B2e>mw4c0#Vlg?zR7{n4%vRv_trPvhq7w|!8HGX_H1iY`6xu5q`U-2qV?SM&6F1F`1DaU#)U*}nuav!kotGA}?o@_(7eQ~_S9RTa=^ysb-F1CdSZ6|}$!21qBr!9P{`XREUu)o(ld_(AqEh%CVgM6Dn$Arkpc_{gq|ftwHITbVI{;@%BZ}C{U@WReBY4&VH_}^ook9Jz25y-EhV{wZelp*M88S!oylzpkt*$Lhyp<q~%r!$3{;ND3=wGQOZbiGIp~qc|OiTIM69uH0U5CKANrBwdnmhJwt_@j|7KDA{W=Q#7glI6RJ1q?49T{ZRncp>%j^G@MNolCqtIyJEkJo-GMnj<ot5<4UvQ>F!KL&8-QP96*7}y`-Z85Xi{KS_-V<e+F7kLB+L<YILh4f;;l@moRj_55g)NEh=o+{nx^38FBcL~1!{gs(w3wwfRJP0KRS#RX+3<ERQMHf;6!&;O#y^{xk<|B5jmz*8{+o2}U%0av37Y7CLZsIz5Gl)xeUR4`x{Ss|6t$$p@!Y%Vj=tb2RB@sb3T=%q{cy9(4!0$vU(3KDNZgfEGR3z*nkhKBmUaU>n{V~XaxY(H^dOS!@%ZxoA_$tL04SQoIA`;UyAeHT{K}|N<UHqwiUVl7T3gBSZOQ+z8IW|>FU-ej!lUQQL4#@A{zn`wFZx!w@tM4r?2K4Ki*k=6{HPBxjBIyJH!3ShwjCIWXqnwiPP^tkhHJ?J$fQToieNFrI{R1D%&56w;Z>kn+9tV4QWA&2H8!$E}OY`%xYnWLa+Ld9p8DPZu{Jo!DkNa-hQF=jqB>gk$g-dAi!iL1@nyzG;kwj0uiq-0`1afl1@-!e1&i{#jY*l^oFQ$i_ARK>WC2a;^QPW>*^j9Ayq<2}yuzSty-Oh071-b%xxxos$kKDdin4=stHnSxfOT;9+Lp|Bi5~hfPTk8~|L>LsLrL8TorGg(|+Jo(22hz!yChhDPKQKKE&)V78oY2Oc-**w#UJ5hz&j|M5fj-V+4O*3!Qz^uGEr=z}!#sS37ZfD3b*g%1lIHT~+qXcT`bqZOSXV*nNc~5#>(u4dcl+Hcf3Mod)Q8QjsJ#!>%*2$H@jkrX7WWpD|6*BWhA|VzyUv|0TE_*d%Bptsa$U~QIe^Ag7$KgM5#&ukEylwObB>zwBv&cLo4J(Cnt<l{+(q9ycGeN0RGB*zdjHEUyH|!7;R=;0x4({2@Qkr|_`PoF6i;)9(13<P7XQ9uLS$;t612e$aA9`ZHaxGW7jR?)WYYsoFXDt3Jy4-w<mYwbruhN)#(`ybx5%EEtRaVag*ff+xvACTy!%=Mb}KYP)VK%%wNp)13pjE<w^z$Y0ExV+Z}_gvb31#I`D=b!lc}{6mwXNt&)uLM8m5=}Gbi0H{BFQETuv{VPkfD*rxJ3j+vKDplDPLG+IZe1R@MCmkOuy_1Mf_ASLo~%eU(5YI6Y|Oq)&+a)8JPysh$OYiyL0-8BuQM=q$M46g5u2X7Dco(wRt0s9oD6)Ht2;f(($*ao9T?qWA}HAV3O6`+x-eH!IIj1j*a#QsC8nZLy&o4#|Ypq~)GE$dUV;=vSSRdBzl({!3vAQfz>WV#mM|sG({l;eOLMQG#H69*R=vzzy8CFuj<tq|RLk?y4$4A&Xa3AYv~J;$f~msuN3wyCz`*Rp}rU`>H!-G4LMRVe34!cfpkf!j!@wUU!y0Hc+?Bz$(%stXK1b9Q?+ioJ}|=(7(d^5NBw8L-+u==6u_LeFQ#;x~k#6WwN*x>jzT>R{9EZ-7R)!qJg+t1kk}P%%Ei*=r^5tWXoPBwV8IuM=a^eL0epZFCW~jbS78b;82be=x+PZhcw7UH;{zzAm6^Loo@#?*z;jpSeSno`yLW}2I<fbea$?o9CoB@bncT>Itn`?`tjZp9}cj#c^eW1{J{>cfTz5=s{_O_OdoGAffpNK=E1nNhY`wL8pv>y9__Qf$~m5L|Au*xeCY{aTD4}!!v7=COTSl-fp?JsYEHZS254t=V}gQJz;%axknQAA2)(h0t5Q!Yn2tzH;ULs@4nF!g3@Px>Q=K}oUL|$UC|Eg4OU_)=&4!3PFXwWS0z3hy1StPV{rM!VELi^YdGGn@$rF9FY=4jay4SSm7OOebXcqi=lB|Kz%QN|iPq6LXJZz5zcm|of5`ayyR?2c~%0Z-5D~<9m#QL9(<WGfhrG#>r$(i&4!~NJ&xzLqXdknF4tLTI8P9w>1{Qt$%_(ep`F-{y8D;<a`-X!)0c!#P2O>u)T)L1fddjA{urnbM5@Uuq!@hWs|g)A;B&>1n-)GsI|voR|qs^v%l4j&``tmyOdQ35cM?m8$-Nk#hg+Xn;hlV^h!dp8iT0M41hswfBg1&OvkAS8;Uv!=Dx=RV>Vu^U9N;h{-2QYhFL*)SOhM2qp>vy-3J@aMN$lJK|#Vbrq2!tBWTdDG%!{5;!sUq)uPv8%2D1Mu_&8;c0B(E&RW$@P-49~$DBB4v+Kt57g7%}FL8H~I+r@rx*@FwgFul~bX|J@*8HfVVB=Jdgj?;Kj*o^sRk?Q}huqHk)&R%ZNl=CJJ{tje*Iy1PF1wj`kI6(>O$y3aC&;esA$;IWw_!B|RWNw{q(YXUXxLL7k6i+S5dx)zjyLY7-(j=)b-?s*)}NxHflbE$T$%UWM#*I$UXUAzZp3fjvuRZ3j#{y7CBzMFgy~M&IlgsLGaVYA%0zeFGg6$>47SkvV8%1HqXK+9y4*&uPLR=2}kWa17e3GK}n@@4N^u^Iuyoi_5jG)}}EN%#o{cBO>4>SN5l~QY9XQP^JdSEI-l}`&qSdt17Ic2ki>!y^(dr<DH+ScJdVxO^|g_0J$%=9CcWED`qH&%kl8I{!%tT$6#8F$trjsu^<IBYoKQ(&K0CV!$43-+v;o|P#g~HAW8z^(=EXkSTW%BVbf!!S3t0r|CMIPMRU0L8m!^<e^I6GlM+5qb)x!5Os{QlgX3eE2nbAW?NA&gm&vQDo3o?P0)f!xC@K~!bE=}DOl>rhSVO3q82VT#!XM5A-&zm$u8~ZFWCTCj&(m<0Qk>+pX-7I=OyjQs7Q!6mPDss@Nm~0lC>moPlX^Dko?z?mn{Bu#Ou(+v%)}44geYHzOewIiFN4&9Iu#H3c^B+Yt1W6(#KGlO=4Zh6@oFNweQdVSf#(2-fgNe{CJCHVq9zSqKbu6ojShQaur+=rvxUN_wVuSkC@K2gMKna;gxOd|-kT#XQiuULKqrfmbHd*r0eU$ktIln5b!4zDSvYuX9gY@0@9wZZL=22>Ft(vM)W|hr>WP(PN<kypc`r*P%QER&bVcM6^J~o6bae5?b`IZxyrrIkrk_uUOpLf=GAzTuXbZHd)srVM@Cvs4^5ud8%3fz1yu2dqTbZo63^5QuC32K)O*=wC?AR${6BC*M=&1Zofchd#R(?zvY4qg^EsjcK35QdFLRcgOC9Bg58p+aBK8RY@tWkyJTTk;dMO4iMcE;LIJJICdPc+{pT4ka#mQX5{bmDnI1HcRQ9p4kq0m1QR5LRRz@!>?&uc*^vD48-Daddxs8m62B$4-)?h6{|`$>0gvFMwN*0nir)Z#W6CP;D3y87_+x9nb>fjwDMh#Z8zk@UY&$Km?_iW9Cfw(ZO(vE_>UG1TPQFP~}ov?-k@PL(5^~ha1Z)CP@LXcdZFC09priK4RrsQG9OWSBwc~c@p(ioD3Z)-E70XSd|loIp*fb=4!PV0MRS^U9m7h&{&QYm_8*+f7!3t-zEV*ae-T7D*zZb!H)8fj~DK^EK?^fHbA^xicTdY(hVEwuvh#EU{y{6cLDtiRwje>`rd`;yi*H{G_`GDeCm+&v6z9BqC!2FiV{o9bAb7F9T$rBOG}$hkwIioEDnW)HC_<5igC6Ab9?4$!Os4N+J+P(avu{*sGqh2B*{qsnNo-V^fLPzsP~(shx?5#E|WQEd1RTD3^pk^S{20ju)<GD3*am!&fk-lYF=6LL@o3~T!qaYCl0XhT}isfXlf%ASm6r-{7K=XVrds*u_;up!T|^S0J!V}x^9|h^#KUB1tZ~>nu5xVXYIU9*oomoBpci;+S|pIGI6V{mxM0ZHq`{CP}us^)5Xs?1SnAV!Lf{BvlpKphpt!i??PL78~=LgKs!z8dO3a9I``rnduk&Si)S{77DFH;bX(06>I4?lY?kkXg40SW1(dz+<<7PTh$`FWHYBCL57r!AL^y`R=I3(OB)&kM96{Ufc3cj=iMQp_RX%I>%vPWsNs#+d_-#41Y(>tuUr^g{*Obu;8;UQ|om-E(C>KuTDRU+@n0S|UVZJQu@JYx1J<oKXup{C@>Ezj4j2Z-SdGW$lZz^4pdb*ZEMii|ME;cUfCtb5<%%NK<CZ<TAHrMezCAbHR(B|H%k3&Bb`z$>(YpA(^p%V-+VL_R+SZsa;NQ<xaRcqptwh~%4v~9qkz_b@Kh)@)R=EqlV7!-GGqIyUUWcgq3&|Y=~biQH=1v^XHSz^|i85B>s;B3Yimd)p7lg4V61J?2=ABb~gI_@E$a1H&GN?tu(A1fM}Po_9LYhyb|XgD8{B_!~RQV6d+$2}!gypyISoe>zcx(IvCI5~=;sz{37(9d0SvDwd7qQ8h~E!smL%(L?0mcGBYms#K95e~cNtDKn6<|w+MQY`H!fwXmNs>J<;T=q8h{%6GGADwFy-NVlp{AcSIyz$*C`arKhmxL^W>R}-aL3q@-W0_D3`f$9+8*H8D^BgTY-m1nB5~V=P3Op@CN5n(6r*?2Ky2xTqcOGo`*eeD0ehQ8LNa!TrCKR{uIpKgAt>`K$?r8p~t`*Q92QCzS1HP5|<J=FcEoMCg6#-i^!MEsmFvb<5LgsuQZM6aD6JU63SYw*ny*RXysLR+n({JLR!t_X-49>J!i)GFma1tI3F&vSN`c*2Tg{!9Dw6KFAVugtIJsCPYE|jo@lcO0kX5=L6H_RFb$Cc;^nFc3_?4X)L4t5q8%~Vvc7$w_lIl$>R%mM^kR3(DkZB-*CCUS4%G59KMR;>;f0s>~uhAY1|;q$RMKO?{4$QH9s4(^u-YDE_};rrgwK6c~3#~|Txv<bd(?oOZPMT`PElq?|3g#*a;Q@0tve9I$hV(8MUUhnw<KS9{)r!vjeF|ygbwJc=k7Jh20nW#@@&$`ED90y9~vS%g~TPZDe9?KiAir)n8xm@mJUeL9i4bb0k6R9^}OT0a9LG;oH-2<_BGbP6bQ_0FZGqE2JY*AaGj@@9ebJOeRyyc9-KOKU-qiZ|0D{Phpi9Z6*@O?e_k+`7?s1_E`Od3_Uf&a~bI${2Hbs7Rvjm0{IIf2aWDMn*B)P;Hik&g?d+r!8?2!S7NCb~#X(L0w$_V6)TCK<*^L}2CUC_~c$HqF3;q-2i*{M*p=wu8m`F)jlPlZp$zKXoC|6`Q_)k#@yflqm;v&5kGuS~Y`>VSS2<h#YAB?xQVRj7W!kZ1aW?t|d*yS+&_!55AF&6}Z;>&XVza0h0}%R7x#~qNF;yBfh}Lx618`Hah%iMTQ(41<E2C)rC?o^Olo1*|z62g!Ta5RF`}Yrx;{8I-BjI-s548W58_i!6y$}$`5(mUp`<uj^4||Mn?ZaJy#Mzw*>ilWqSU1WXWYKUqdT+u4GSfuEqV<7XDVH&_^Lh;6|;K?ZaikexH=TlZ0jI1OzXvS1=L;&ofx;)4+>Mn{O0L%3-aRm^_iS<2|y#%We{?_^nKo0MP312b@yT72wshIR$aQVC(Djiwyh^ywzzr8i?LogD4UP(YibcUIxEK_nqV}MgL(aaoIN;l#w73X4-%FrN|q4ou%huz~sc+xUhnaC_I&x#(*bfL~OCvu@qw`sH1;}rf6aly4n<SO5OqulLB3@X{hX`nUew6;@4buy&8e}<s)AtqmxWE;^p#tz-ZFtU9_7s?(+Q1uo%}OfAdsNlbFEU4tj3GN+s*1w`#k05;j3FQE=ya;q5gnj_g#+*_DAjdfF_XgmI2<kaHMW0SD7VIdpEmZmjf9C31>E8UDmiMmoNDQZ&XV-1rj}C0gurTrJ-ISq!0e;Fie(a9kR$OzUzGr4C(R6-6L3Q3F#;-KsjW-o(%L1&?!P$!h2jFZ59t><YoAjUe<XQ<&0k0ucu>0g>#PeL79m{W2}(zpGe&WyP`*uY36Bd6h~<uGW-Ugj-pT3SawHk(wn_sguTtg8NNbvl5g0MT{4-uqLJ&?S@k+loj%yHAH@GBI8Xio}GnR%a=hri>|yeHJa-kVNBU+)z2h9S#cn}?-<vZu*hZkH}^JpHQD6XE*_J)>=(shRIRrTC5Vq_b5tl&ql`B#P~1-w3%uSbAmRWU1(a*@nlsd_iX1Qx>SfzZ(r(P8Zi_P&4o|m7xL>qDKy^|6^<hi;aaFouH^C(7dqWmjf!)1k6vR)ixRR)r-jQq6;5`(erMUJBX60gmY=uqiOV&p9U4jQ0b0Xf3kYO!Zl*=U4IfCbEeq@UMmPz)7je=8t*9)XkpCU~~fBu)E_NhS#+X%Diva>R_XJimy5WYT&g3OL+LSV7#Cx#ILA?Ki~p=czY6e;ksLT;#2U6lEm?{GuslEh6Fc2>qZe+vN<FoZqCg*$4LTO^myJ(v-CE83wosysxUitMpp9@`+RJ&M4Z4{hTP1$G+`4nMZB!wX7VTimgdYdOT4?CkI+c`dGbnl;(qS;fq(E5O?8X}=wfnt|jFd3j`aald=Z^P;gMR+NXAp?ZSe<!1;X#h`HJI-lmkCeH@@*CvIU%k%M<yaoc4U?~E7qGL?trvMzZrZFqfGkDiP4BM~HTV$pfK{d7XR(UXDi^I<Y<9tY3IssWErdoQaPN}MUpAhA_#8Kr&;3-857WloF?~vAQxUA|+T=x%d4RLGdnO4*gGk6%yH%?5LT1SNAvVJ68>GAP8l?1e!O2z~G$@!plgHG?nUn2PWDxqAI)rBmlA!C+4Noi8`A;O3j?ipV`Ea6pCC>^DMLLAjtP$(~u7xeel#1&&qa{*NLArlV?9vp}42EQu5lK68}qc>;m<RCb;-Gc0U-?r#tZPgF&#^qitBpV$9=-(y9$Fbaes^}XC@jxV9tzo1z=|F0s@M~sLOcF563#s~QiF)~QiU!zbS;bK^R&gKko%o6gG5L*#nEVeye^)AX49sQL9D?MlkbNsD^47!v)qSjJ8Q^|ET>$!Rvgk5Z`OweOGe$@yW60CY5~J|Om5UTF361IMKi=xOIsU#9(s~iC?^85t*`oXZ#OrDHj(HvZ172`4z9X(S7skn`3$}#`HP{E|-Ip}kb*Iev2~nX#U8y1oHMp75%=qM`Pjw7--Rxk8gX6#73k<W7Vyl##ylkYPUuEIca$XyWMA)Uxfux?bvW2;0hP*x|H1&6JfChGPG*B=V$HxySFvmTQC;2n7`%Re%Z4Ki8v1?&Pfo_;syTr<Qb!6RiW3<aghkHrjI-Lr9N@xS7At{n^jpRciMw}+rfvg3kW2B&u9=(@>!*oAn+qhE3cG}OPl;hWxP~j#+*c7QCnd1%={1Ud(UviDEpXWv~lHx>640K7aQBw-{Ifs2+yyZD;T<*#l4OdRYyANOik@760xlh+^RcEX-p#aG!u$w$;OPqIj-TOdm>~=p>QYYLSI5L3WbQ8RUoAB@kLWBRwx>k(sdK@&@6{2K#<z%jy6*L*_i5Vof5s;|Cp#^hhin1fS=o1LNcrOLfzpH6}g4o-H+5KZ}8a+NlB=JZ0e03fUj6@#)(y`Eqz?rU0rVc^?6cmCJS*kzS?IKUFFnyfD2kWIHq4>#F>JqFlJHuIwPXQXPIn^-LTbs{u#9GmE^)Dp|G4^<6J`&_L$S1cP=dgvs&jDAxtgH|o@*^lk=qYDHpw-LVR1oC};jYXODvobGV-tU}ovmJd!MkQNn?hn%lpu<!jTp*4aN=2+XE`FCGXt`oD4gyeQzut$t>@%A2||`)<z|XHL#Dz(UZ_65h(ow2%-luN%wfZTXzzXpYyIh*rHHRZ^-;7&j3{Z|jd`+G2g=C}*N8cjNWn+pJcj$$h&d{wKgdSR{RkZ|=X*a>!i=}rN`f_to+kvyxz;EBDJ7oAn~Vls31p0E7Iw`qi;OeM(UjDqzs0=))Qwof;R=GjHMAq9tN{f{HaGjXh7c8XiEH}k-jUZ+L-~}(h2TU^V$sO#<r^uUij}IekjtHr=~^+gg7R(|MZfZ;+%908Ks`<a93h*<XseS)t(3Bqp)$I8tsJ;}xnG$MAl^9@s@I+X=z}Oj;M>k<6-k5VXULj<!Ba!HpenzITLfP8Yjvh#CD!-9)1>fTIFvY$y4+S19BI@pk$QGGXSEj4f&w0n)6{@(w*`P&*$93wmFuV9$HQ+nnWl(<;^6TS$46KTmU)!H<eB)SE@9cqSK}%E&r>?awFO>i2bnPv*!7MUApXz9hP=GWrD-j-w<`q2=nV79TSFgEzQkk)&xOc<<(C{MIuFwgTw8$$0<&$C^jKlmix)Dc%*Y?^E2A0m)Q-!u?{E}4pzMHLR`AjlmM7)O9}=$`hwSNZFRBA`<E$RlXk>|xP4_=`hQHc?ft8$#%d)7gSnfZq{kgi^X+Uti^=Kr#s+N-)SC6*7h#>8*3+uA<J)$r(1H$!1_Fq*DiO{o=h-1+uX)-;JbRzGnfwzet1|{{#q8{|;(KL?---<9ci=?uHq=$E@nh-%)RvW>QSUOU16xeDu+-jvNz&&30OXgedP8m0%d~5hgRw|Lpjcf5GKcMi)7ND_lC(O06D!>~1)_+EBS`^zXeK|7gB%pOOtwaIj5s-Q&6kF0|&J66>d#$exvPNdW)|wEmTuMW#o?@u<-v75F#qY5W;4MlgzzZ&CDg2df*lGgYp!`_8&Bl>qJGVn0Witb<3E1Dc?4j`)WMO&!<%yH1wM++F!BKiEr~HdP1~lpkdZ2+@BO0r*4+~tL>3Yo2=*yjJv8|B-jv{!TII;$bY9oYh4pF=GP*$O<ZzQT36kdmBV(oToG2uM^bi-e~)pW~-Q#62!>C-67!EL=tVU71L<l1({Uuj%5oqK*));^T@!E>wLZdq>z$hr$uvF|}T=WST%^qP@$J5~s#xaU|jf}}MzYn6E+=oyhMd-M`68W6hy{h#dh^o}$XDUDUUv@v%CG$W$m5ZU?qvjf6!<Us)5;4Mgv8#C;mR=~ub!qXB6uV-Z|hZl82*xx4nFYwfqfbrT}g#PncEDLDw#aLdq5)E-(`zVHU^pU{v7=-a=NXEoo5^=VetyTilWj|&(6H?kwFNOpV6J?ngBFB5JPZmBnIG@B!*K>um=y1yUWbR`2Z6H6zxeXv2*@k>Cuh3Quopws!KJrzcG&4O3msj~o%Y9;rG!219@|iU)X!Y}F{{a+8JA()Tf&~E@8uzZj0Kny2#O6t9C!(`~3Bc^gj-o8gVQ_fZ1Ym{fWuLpJdX1Dl)juM<WxfuqICyv96Rf;7#PQ_`ojwTsS_!oTW`U78h#+AP=~T>*hajJSGzjC78=Etrs6mQZ1??tqQYOCnFfr|az-oy7X|sQ5km$4AwLqnKyVeP1KD_sk9%$7Bhv+C2uG07}Ka%U(b+2)2A-k2RdIqj_q3{pdKx>`T16d@xS#O?+ViEw<MwJ4A$>9Rr8^DaArVpb&L~1q1m%iP(+8KX0jGWH$tORJF(c8*Mz*On)OcPTB#4Kw_DvDVFU@bG>u`h%J68LO6kr<x(?NEK@jq*bG&tW;w6wCfLcL44z@r!*1x?B^OJc1^X^#f!KfVJB-1Lg;1md(l2zfL3O1&51k8WFhn1-B0A1o)ZNy75kv{X{9R;p|81jDq*k`Qoh8z5^7(A`eYqxs?CQTvPq}eSF?G3QM<WA+38GmpOXm@yR`2_|^H>J4F0S5d99rakL{SKDS?#gX4Yb8g2q{DUh+Lz@J|BlEEvMsn$~h0?!X1^h+!Ne{q=O6;$<9c_~4$knEe%Z^cSg0UHIBAQr^=2P$P_PmA|5BuqGoCDWl*DGBI#K2@i<<7ZQ?36@{r`K+VXt@PMI9*=7uySh7k^^r&5=PoU*^eg2Wtb{Pp+*P(ejkAF2WJb36<8H-kQS=<yDeNY!$X#HElrlz-nl<?unaN8qihH>YzmLoAz7}|P55GTDu#agcpJn8O$eVn^+HW$P3WkS6_SuZ&cEC#Do4EKBq(QwRwAD7z6mD;c$5u(?&<`h&MaZhzNBknv?-Ht-#@NkXScsHGU5IrCAef1!Mpeg8K;^9fvn_OzGjeRAKOyMQF@-BKT5Z621Cmh_u@1Wt`@!#FiXZk^jsuU1jI6}jWrapNt!1Cy8KCRBOe(#Jr1e3ELy3-=(@r@?cR!o{`@?2vQERgvWVp;Q?XpPyN8NWR&3MOa&^VsLJgA&U1*~Y0lU2k_rNlz2T$a(&p6*$vjeFJRi_-C^ag!fBJh0^7TVln<hstAxRCL5d^(P|wTAOmJL7a22n=reKaxb|N?Y_e2*mMl7)h*!S%XaXG9=LHXwgzOEi{FgRfB7x$y)n4qOt}9HgWe0@<Hu0G2S5$LTy5Y@l|pX}{yO|N^$n<SI-k#xRU8)R639(g&Go_hd!PJ7HwQ#MV@i#dNFoO=(U;R@0V%M*43{y$Y(qH`h;zqH)5%M1Ut7jnAKw;}#TsR~=f|()1GL{uRR1VEF+uSx*ZIXk$327iWmZ=g0vsOEp0f{00wz$XNsK@;9zS|j{&av4(h>N^Dn3h@xezEm_EMB9ssMG$aQp%34{yw7@wpOez}bna5v;E-05vUe1AyPt+xthB=+^c-mWw<k;V56IV>$pBUsVQ(jTGm07DqG*L4UC(VwpYg8(WE?xVhJ(UqA>r#;4hC{5c1KFHy21@^EqpO;AeK$M|w^o<+?8aC)<+l{O2KhotBM$u-%dQjAxE1^Q~7#aR-&&n%d3f(F3+2HZ3Q&J!IKRFVu#a6V7h{+KXYf<nr<Z$4czJO}`4Xm<aV&Lb!%9Vm_eofVmjA}Ciqpi&=#Y3bzNMQMnGs3*OZ3;&(zrU}a&wV_2r;rjyMl5H~Jd{N(8)7z{_`+a)p+9x-Qn8tI?Q-*oNF?+eKaV@MSwcZ|99H~#f$#TD>geehbf>@p7v$Jg%nhk(59VpTOSSlDmQ#o^{*RiT+{}+jM3x%X=O{9&LiWXWaEm2gU2Rx+rq|Ezc5}qEXBm6P35E+VC>4x&aWHd63byx#iKx8B9V;kGcQ_GdhJ-ivtX&L^nNTvAvk`Y3jwDK4Z@yUn#1CnVGa7+6s)#+5jVW}w$zU=7orsN&lzbk=MZ5DDLFxHiMmj2uW@Si{x^K<#IxiK+!QS^R4=GX8|+fCsopbQ$!+LCLOn5KBwEmV}T?Vz;QeDb7~n3fU${XlIsXZR1^K9r{lVkIdeZy)YehM~gW<n!J5ex?&|pR&0(BDAQMFyFU<;n*DM@5h|ve~cfTNFt?cC_UA2Ji0Q@&(zm@pV&}eL<#)60EjIA2b1g_`!ULle<NT2+hm;VZCFfaj@qP;{&9r;Nn&6t)v%7;p*TN|s;T@PdZ!5E^3~)uqDFM3vR4fMh0)~2olcx;`@qW*l*YG(Uq$CD(jdsc+6rP7ufeb{h-Cld^xyh8c_%T88SyZ!^NY-SrIaN+Q#ioWh#UVFnS?|8ftX0GY8XF8T{Y?V`a4(%XXZ(rdxb#_Lugpj6dgIDkknd~OGc3&0h2`9(5h##w&iu?>4784^Hj5VzGwO+<R|jAfUoHMeiPuh#9$Cy2*;B%);2J`L#=5}{Y~#QD&XkyEa;7-{$?U$mJ?k1^xhx<5#!R#V*(h76;N2<<MFTR7Zo6XA35N{ZmU)3Q9_aJrrvpymEjxH6n@L7BWlx=s<?#K3_!>NA7y>ZQkcrYbbM;G30m`%$6TE)szS1?8sPq0cKpfMl_Ym`!mrhsnh7h7(o9U~dn#(h*=d~bREKX|zNN%dFr+;vcWz@}r~8~@F~ttXJq_1~K7f5qTbi2wZE*tlwj`&V=B9>9@=F@>RZV+AK&YW)eIJ!GV)+~8F`pC!>A$PbZ{PX;Ar(~0?{Xx(!!IC`S;ZoPy{a0?cv+5(S$MBiIm!xUGo9*6t!;T(ng3$6In`WP<4~!y>>MT&b;&yCPG+hFQ%%l`7}hi*vX`;KkJS2O5`8uQ+N3Lx=T?P$!f8LN*Ii@K47%GxRQB+LcLfjBrLf0!8SE=$9r3dVksYp5`7L+H$5Xiv8L8GOQxABsP9mAr9$GW}S|2_EaQz6mlBBc1%93kEpMa0!QFHYMJzv2a@LfX+JNI8?GqP*qcr@EV8Xg9T-%=XY++<|<Wm#`|(Px{o5`r?x(a1+k<sBV?$h8J$?$^w-k!X@*13w}GOfMj;wcMhxxZ{6<{wENOA_@5!w>vOy^A?v%<qFDe4eii^$&DwNbj2xW=hM~Bvv9`2QItQ1jkb2v{d5$9qiDKlsK;;PP|CJR3UnzxBr9{epHTi?jc1b|X0lOjJzlzc7MoGCih}*M!r$TS{c>Dvi>|0D9?kVp9C1K^!&0>P9+^dooOZz9PkW=A?bU#+w9toauo>M8bcq)uJbr!%OKk0N!5I4`jU0!mYZm{d-j>aS^jZ|Mj)H<Kes^m+mUMo;ix{#ALH}31*C8RdQRf?}Z+AGN8D9!98$hu~$<=(%H=~U%u@zMcY)qV-&XtvFw_g?j(C%?=RZQ@nc~(F`;Ra7PnFog$s5d$_3$HC%rv~?j`=BwQEaG1#8k|1jvAbjjW6O!hd7KgYmDoAAKXW9;KVEeuTzYoe^>AneEF?d5BURdxiXLzL`S5QPl(MCbWNR0pq}30|LtHWed)mlhh~;~O7fGjVje7Brw!_|_8e2cBUGQn7x%XpXW4kZUA3<$RhDV@l5bhprZtG0ui1m@}S>(iZW-1{``T6Py91-v}*(edTnD6)JF@v(&OyTWJ90>@e{j9ugfldIc?~gqREdrGfNF*{yfh-VuOTU=L|N6)?+v!l7`k`x}M5!gitTE#{p9&-urlhRc!gp`Jx)t3#Z#pY_;dbGy>)tx8%zN6d29=Y<^So%Aco~&YvVj;4JIJQ7k$BV(KokG=zSug(yJI@+K*`eIH7#Mi%h`a<3fL9qoN7&Uz|hx=iAxW8RKjYo_vkQ0GlfT`qLuU1Cq$ucrlUbd7)-YEkAQAs<ZPNUvx~}YXhBMM&=8Yy$YmD5yp)=uenOIxbXXSl_|EStSp;Sg^DsuA;7|^gsNDI|3AF47eWs=cE_yp`2-T`i<>A*a%otz^X_({*ZWW_jjOwk0o{ivqlI{R7LN}G{UPWP*>%sMHz0d>NC#U1qvscVm-aGH=&ZxMxSxa90y5Jd<&!7-9LxH)Dia7%EGuTGt7@mTnSlT<P5GSaOU3<7g5#)MmP8i(nOK*%fMA&60pNYn9Qz7B~orU!6_TdP>>*dwGorepuo_&tuAb$--_jO`W(3j?d%@D4@s4`(%Ag^0NUYz|D^@}PvRbi-+j4!-+5?Db>r~|Let!E%Q;7nK%lM6Jw<t2jOIRWW*m=haQsmKqQndliMrVM^<Gzo;&FaT^mCL}GZOrITYB$Vx`@&s5&sy=XcnCfxzqREP*<R8xvAYI@I7^tiQ?S~!~Kt&A06XGy>uE1nVRhpaMuv7GtNvhpg76aJTHc4KhoVXmXk{Jxa;e}Hin9C6oNaM5H2I^RGiPqb7!u)3rbLn$lvz0Nu5r_&#$nDml0?>=fL=HAG@02$%<p$MTR(EhEDIC+U%^#6ImhHtFO+cAN%<-nHdSoed%PT)6O{>zfDdf%?4CPqhXLw|dP($n)8HaRS7NvYo&BT-qz^3d^OvW5xziBlyLIRx;KMMp~Jq#MNi)87?+`yeOHjxWeSs8FXi`wHq-Ni)RQLK-XP_oyPUxIqyx1gxbE#J{sj0YAr_ZxuozOV}7lB$SN7;6M6m~rMNH4%q51PDRR&#QedyC2F0DhOd<G=lgY2PiCO;>3oa1(?!sif5|XGV=IKrj0Pwp)<DHlY0B~GPCWjspsd>d-$>B=j5|Y=nzcQOes^gtOY_HU$y)$tEwQiZ;VRvt9uECi@TI;Uipl0M?@Hch!4=)T7;a0h;_`J4J()pvxfx$onb<Q3DC|7Nj6OKN<BZUlS<hYp+l{@>6}e|bNeQWwq|D@jHNfLT_MOwwC6&7wx=(aS#;^G7w7FK#m@FZ{)WKwg)<%xEjRDXsd68S*=?}6p^$t;sr0J>^46?wtg)fnTI0vTE`h!^rFxRcS8ECqzlByknFKY5@-r^xss;o{vZkArI7ICn(i6==@}r>lea~o%7gUYt84}|4acv6*<Kakb#8SRcG(9(`kT`N*jH;+n;u<h*{GhHmVECHr;g~E^T@SKbzan2+U1|6cKDua<QXV#=n09pRcO;)Hsw1Id_iNq8m;+6d1@fX=fF8u1yU_w1Dam7ZXebR?K;ar*inqvu;4_2!JN>}q={}N@AvF<U$WiYbYELvoTaobAf&qHjtAX_H2yP2fea+;50(aXw8|b$X90-K?Z9bIY*+#wTqV7@&2<;V4_OpXeFGS$&{K~&)V&f)vj}gyz`mr~fExJE~>;y8aqEo$RC!@kH{r8G)N`i{er6LtdMYze!S}199M_mc9gP!Ecd8kVVcNUFgO7g@(8?*TIAZ(hh+qhyuX=M)uH1Sl3P>gsg1yh!<y&xA`3%33#MO=%T-Z+)k2r1C~6R<-O+aoxPI3K19eUzjZSVsh##2R7NCOi}aW$<61LXLOB1{!6D#D@-~5lN*eRnsSlaZh3QI1ABaDy_9jAR3*?RF&Y~AXD1AUu9dqk%6Y|02*@ana2=46f*M30p$~5?28vDWcxhl!MSyA0o_e?y*jEh-eTt8gk>{v5+>XTL>I$66is$TmFfEjB{n5u(&ZhlIcyFlnuFLW&;rwPO=zJeP6a5|oq!R)fYaj1WiPfK+Z)|eILzq#stXu)c~Yw->Uo$NuL1a2RX!nDgwn(b%J$C4KA7&<r-70L33N-&vMfFBsj)9a^Qa>fpf&|n4<oQT&ZPyS3&#G>ml_PxQZUDkaLY;!Oo^KS8Mr1!NY1+VRz8I?ke4AvV#>*O)iOY_-qPAQSkCqJUOBI8T9q(RA%P6!uAwbfxbrC@n9@X+we;Y2oTOy6GnL%4>1(4k4Hp6(CrDNeS{|pTASJFpli8)vnnlbF!)N)AnIYJFRNBXG$YE+qXlU|~V53*$(4)nKT3SGe!vjLQGtlC)!KLV*A|%;_d(DkGQI05uJ4x?x9w@Ll6TWu|Xzy*kE+?96$7rI!k^Ijha)Ui+k;Ed!cXd*>Id|fdnHLy$j|Id-VR?mx>BTDe;w!ke;GM{wlHOzo05ab(Q5f-brkIn=?az2?rl+MEEBCJuwM!XOI?K7=jR;5+#mM(ulX<pHmw9x0-`o1;_YA1Cj)f?LF{SE-`5Lt;EVY`ZxK7u=|6wl$^LU5vr{Uu$W(%@hiK_)~m;Dej%37Qowny7E6&LHkph6YQUgBl^trz_1S~&vqJ!?!eA+_)uUcWKQ>cC5eluEFwfD@GA83GqZJZn!34Rn0i*f0k3S>LvkIA{Sxnq%S+Q}U9k>iUV3nec*`>u7ae&RIvAo~UZoJ<Ca#LnZv54z;QBj#;(SH=(%@yC#B08QC;`)b&(jXS9FfM|36?z)rJRJtxBkheBpo1*M8J+;MxX1ogcHn7t^oGn8>SV~8v#z~Yo{S)|JnxeeRqF`c&roLIx9kX6F43DdHvd#5xO!`9*u2wwpAG7K_B2!5lYGdrthtZccWm+w@Sv%fu!;>h1h>!;9kKY((-XM?W4su7}vgS0iVS>iqa<w8T*E?3?Wu)8$$P8rq6Ni&<6&83CZwu3W+EA=!HNi!l|7rO%7P8PdrOb*x#(6dnRq;M7C7ZE&0;roD{sLlnX=m|A4&BF*+gQr#^W}~zcyTy%m3(=!Whuhjy=~ELyoX<DmLqEbBjDPeR#gv)fB6EEgvQx9(27ii2#{Twe93o97yb*#TH(Am10>L|;9Z@-gs%$;;Hfk|_poe7*l~B0~3O>QnSGvYp5hslMCK8}L7u?1Yox2+XR-_;0V;dbPbTXQ+1W}Ho7ayRVW?kFhB1yqPp9<Cj?@a7=M9aktv7-S{iav|aVkVRG+0RqboD<oMsR32(La?w5hIEySgB(XCdZUo};T1WVg%pG>F@0}SBQfF2k_(Q11x*Amwf?;}831k+HiM8G(jYTHINxM!T(t<^&B6?5mo|@o$jkcr+3U2->lT=6KXIm6zj<0K8a-og>1|81i$K2q0UU5RWCTC2XgU40<`NDqy?l95c?q9EO<G?74D>>2EGJ=$^L0mha8fxZ&&Mbf5|oD2Vp|m|qrP?fHvXG6Ye6)WXS6eik5p%rcfBr*29LHnO({k;Yu_aKl>z1{5)8F*le%(b^Gyd4D16Gz7C>cP>7H|R8R8(mtUyDZ9<aNf)K-ZVyQt<)x<eUvi~9(<u9h$ciu4m>;T4$4E7>fKmOP7gQH&XMK-Q%Ep<-o4y$sv%Q$<qy{sa^ru!gAtI0rMGIaGaW%UhL$inC_%GbRpE>1-m=nJ&tukzix6)m{moS9>_HD}%}Fp22=+bis4KkIPBkdrq(bw5MP)?Z+uM=R@@g3+MY-D@P5#*M3ScTIkZumEFrq2$~JQX&fDu3KQlciP<>}@xuO@E6yA)%g*mNr|Q6P`Bn$0!_WSM0D%~+Ra^v_bkHU4u3W<#4@=zroU(7&$KDXR(C!abI3TfCOJDHB)-H56F=l8*jH1!?7lMwQ86O&q(!N0f)JD)hOg;~7o?4NRSUxQPJ(3_~_fd}#SwlkC`as@pq3k|5LAox9hc|>PL7|iAG8$}P+=Zx>W@{YEE(5UHv?8)(iX=J*)t55|K6}!x0qF`+l!3;C>SceF)~&$;?5k@go6%5Q4tu0G5O^}KkRd`o(lZ4Urq<qVZRKFnD|JCY%j!ZjiZ-1XZ=^I30pe-vU)HgoCPDgZZLv0Ouz!qWZk0VXm;H}v%Xl%cuo7q={oe2{%Iji0k$2TA*^=$lbzFdv3h*HkxJ#ym8<YY%4zXMXfd=0P>p10yM>CogJOn_^Iz!7cKp#|ufds8Jl)X_^K$rL)p1oGJEb(Vi)}OO#F-}5J#%K^w$Ms8O-JTQ`FR}&an(j!Y7D-X<1WlQ9bv>)YGM*;aXAOfX9uAr+`FR>}XNC#Q>s3e=7|bl|5)u;qY{W#*#*{e}b(%b}Pl7ioj2e$}ZYj$hV`hzL{Rr>0j^1to6=T$L29Px62583?huU_cR~UzC36%rUBtvy-%2+piSRX)f5Fu8gHI-`?$KwqXrda`*EUhT1Hm40jCc~aJc%l`_a7~9Gs1K@@La{Kvg3R2wJrt-!g2vWBKAK`F!j2Io%$YIDuzA~Bc3rDguD<T9*li(Q!Bc?bf_6+Mxg=GF6aM3RPN7wzI{!hO?NSMlXO55?IMJpMq-225u0F&bkQGc0Qx`%`NKrEbr;lB6J;;++8Srbt;jQ%)F?8xjbI=Q?Rl^C$#FC&<aA!K|widQbEoioEa`8c@fJxc!T#XgITPsV~hVsu|D(Myds6skNO$c>dWe00*r)-+EY9oP`@6|41CI{<YCRTefCUu?MPCCU&vX*`hXh|tn?E*J8Jw>sp@o$)|eEb}OHV^&zWD@fovSJ@*wo00kq}@y|s5Hj{S&vh*h#xtOjTDHBzI|i(9OfdbII#2P6yfZ7Bq5ky)0!no-+H+9h1sOgO>*#T0ct5XQ4sbh2#-4#MH9Z>fL-D}u4~<vuty~K)t*c@Xnu}TqiGro>TDgAEk*0i(lEne5bSd*CLpvP4s{!GHYBT5>6wlH4+Q{ef_TE_>#@b#94Cmr(5uP&?47j@L6wO>7gWO%4T_eTEp9fYoNSfthX@{AXb2?W=;@N8!N~+~Bog;@S4kqD%1S!s7U{QTfX<stzeHN+L_oZC^W2&hLRo}_n*W;O2i8*{uI41irdiAV*}8%myKvDKOy(W~0+98m6iOA+pCEl!f84`K{kH~QrQu*F7n%I|lgiTX@_>qXqN^K%))rH((VjjXUs_&=MPaZWpet*lxPx=b$WyVg34^BIyqgo4_`JFnzUKon^VzOj1DAjuXBvG_XrhJN!9_taw8WItQX`4x$#JH2_y007;6J)TH<RRdZZnWuAwJM?V|t<DIB54jr>(7YRMnGjX`%DU)(~cFk^0Kv#y<Z;6IzD$`;DC*IQtG=Vl}c=pw(Ea(g70f(FFQUp)5Qo^JI1Cfk6P8YAYHb+^{(le{?1QFoD`aW{{dUK2F+|cDs*l4OnilHg@IYt&WHkVW(oiJzp|vyzqSCDu;!E)hvn@ZVA`1jMdxsqd+<qR9q77f2q;8K&uXB(tlteie8Hr$&J7yD=ia~f=IeSbX1<2CXz=(G@jxbFAb0<g%%U?z+)P?_GiHmJcI-kzUB)&CLjwzKhAgaRjB)E8HX~KoSJyr<r+26GvpV2m_|AYL`=#j|LLJgDWk`0#xw#iuCH=7TO|qcqM-J*7;88wS*+Ga2uAc>d=V9{R=Wy$>9sljXhdhhu_ngMgktpLjjmWsue}<WT6j#>qIyQmDjmsAE4*mVSEC5}y66Ro#7WWZud$Bc)0e0W8T@=5MWk*)m)!EID(X1qShU@#Y;h)kvw9mN+2L{<8`xn6i^)sH4MrCLfL7w`i0Lb)G>S`pTb)G@3my>u<+MHWV@1_gL`__`%`|0jikPc0r|%FIi?Q>+R~z1r&MGY*fPf`9sl4=f64TU6>bAKXMwZRw-e>eT(Cg+IZ-i3@2PS=5KN4%$#MaFR9(PI$xL?QPQIYcD%dR%K=mf?wqIwkD3OsDl)d-ZRSp$l_JdN*|l8~^YQUOzwgXUqdrcY@}2ny3L5ITM?!~tkuFar*wx#M9`@hlzzmhKLip}rZSa{h9wy$hYk4|z!osEvs*F@lYLFF!08rQ$FZ_rzwG>l5&F-;V`)!{^-_<2a|$;5TC|pGNr6v9X1QaM9Ss1FJjX_A9%^k^Is!6;s~LXWTlQ;?NR4`S{UC{X(jyON7jF*wkcn2EH5si!M{R13;XkQlY-jpOG*84$cM%qu58i<1E>$w1q7zRiwPtpAH1hOhRYXQ4a0I+XLHI`FU^WRiHOSsgWFAP@mXCD<G_K_@RB3EqZp{q-pjqh-bf!xNis`hLr%r6*W(dk~=7R{heXhT)HF#vY;pOKQnFY*X}Dx-g5%zg-zbz@Y5ich=f_$u>*K_9ak$;<&Q@;3@8dIt!1;$1)l@8?-}d??r*xqWcqQ)aurq`L7(j5Gd{$4LknTY+H=cy?6XHuMBts_DWg#{W<2}st@vw{IZxu?(IO5KytiG9ew>AKwsQq*y0{(TFCz4>#tG%rEq{It*9&c`#q*fo-d)G#P>c%FN@$CQKVz=JGVEs7PqRd#azt+_q+muZRf_qn<gSj%90K|5Zt30s8meUGuo$2L*M^2Fs59jbM_}z&ri^@}T^fbH8-yT!#RDiXqCSQnK$R!ufmbw{A8(|WWUS|m5R-5fEIX?wqkc7pQl%Y*@gB?s^lOKb6-2s{KdCee*=#*6Z`{?egl~P%C<7))a7L&djlf`h3jdymC0Rv>whI068uqeQ|25E(SaA;Lat#osm@<azBRl@?;5Z;%#P8**37#Z;_jqs#9(EuT<aNS*t)ln<MS>LY7p2Q>a&jq`|5Tw)4sds%-<6zqL<$$dQDLXwO#{E;k@u_%OkBFgbSTb#NgS_1i19EO8?dFPb@-#jqA76H$(~!{iKtvfn0T}#ijx4;G96Rhqi61QI02y~)=lS%wLXVT5$gBoZMMe2KyRO|&JbsUB@W*GV#Y*6n%*bI5m>4soX<`?JJmI4c4*rGi_?mnjN10N8!Kzh|DZYM0e%3|;-S8#El_Wrr(w&i`rUp{sMS{{LDPQ!K4_w&!4Q`2W!BMhswx61UBDi}NqB!D4S3kTUtk4bE7Xp!y4Q$fi<lqT`2<>NC{S$*RtuoI9_QGCQ$pM!*L0Z7HT>6^rc2HwfUcxfQh#e~l;Yh88O4IVgUO*G3*|cH(n>rh6=a$i^ONEY*&$J)T@RgiOR)m?g42w=k#?TfZ(9(FqDP)uoAy@d#11YJs`-grZZRP3yZ-!HNhBSVFw${RPWIbrdOJiH6Kw2WhRfZCAu9kNv}k|vTlEx`_Vy4<`y<1w7$R!7uc`}y7zErwr22_?iGl{hkdcRR86neW5>2`(ed}yt*Tc^XQC%;>CW!Qao}jJ7J6wvsjk6n#QCrREpsY^5>HDVyAPX7HbmX3?lh|dN+%rz;TIaK@U|IJGu_#!>`sayYXpB3RBQ_wDY3wq!+F8xx6seH4N%pBhMNOyJPw$Gj4aO$<F*pqYTA-+oQ^tTT%|)CKU4tRXR2K_>-hR%tS;GCALUMr&VuhTM2w>-UQTzoqUL0q#Kez*On9>Q#hhB#`0A^JD{BscdJ}ZWoHUBF{sG(8(cOVgRA}6(bg4Bx9*T?|K;XTUpnXsg_9<&#K=#&w8KT2ABWEBk*#>>{GT0?pL$Hal|ZK~=WCf;8Rq6b3EHN@E<qHO0q{l7+2^c@pE?knXiR%sK`5*xLWmsXNi>k(oKKU*q73e=^-Jc%Gh!%E3!LgX21cN1_Z9kksBZyO)l!=jG$tdMc3el6FNl>po}w+CS8a&$`vzy)RGY6B`Weov$TS|#N#(Q@rNqP3uc7y*Q~sgSt!g6IKa3_s$>>OfZ`XKpp$szfR?UVUk~1$!Q82LMo=g?dO%3XR;!z`|7OSNTuKHv6=$T%p(yxe(4ER?u0NCG>}W;eV(J3WKK6t`xp#agh8(<RpdX0XUeF3^Iw3WUS^6QG)PnU?BL(+|4vc;SC%#izAQ<Dec35dOnb}CvYTBaQ6=s`|9@Uz&vMfy_A{xzu=oE3^v!{cD~c+Az6OwN}NdUze8k;%1O#v+#vcLO)DDgEtQ~QE2U{GuV78M9EfH&g%CdVo!8A)eW^)&H}MM0HZebcFoQJ8q|b5BdW8T)Kp_1Z6F;aRZsmDMbs9@8Y0HpF`jI2$cZ$HrF<rFS%mIJs3wjy79O$ANjIjvWxl<H405uJW_3)90<FFc-q!QY>2RAS<AN-HMF@=<mAj_6)!~C_F4_w=IED5<toZ_)F2Er>v!H*3w3GY*oZOEXHG6whLk{cM#2)eLqh8&AA4D>@#*}u?k^x{trlM_L-R?b24mPgFj{RMQ29bE1Jf%|Rlf3J6wldCQ^q5t2s98cX3h@TlWGUx<j_zFu+DL#!nR1X(aENYQ#nvBL`C7P__Sx~^#zPzZk)<vS#D_D^Q`t5O?M_M8*8&}}>V`2Uxlg!TT+CkEkHgCAzW^}6DWV@nlTFKFM7Fnm^A;eJPtJOnOb9uO={GZZFgp#uV6}0Ckk)T41yO}y?CY&%p(q(tVBNwreO~hFvV`E@Z$=!hhu-))A11yow(fSV(c!23tG|=_*y+$h=Ki!@%8UfAFvqTPb0Cn-d|N5(`PnuYd5Rv4b`O=P+s{SJXu6r*;Y<d@+k1oHZ`oT**^R3s#>2((FZ2Yc66(gw#w}UyilC7T+n@>%p{8O_@hFWtNvSW07d=VE0>WHM%-@6jW(@!`&DFy&L)3#-QStRl#*Xj4i_d}y8mX$SvV~7n@i=vgr_IigJXt%q9zFmTcoNSS(2yTW^5hL4Gps;l6SljXKL_qG)nqYl&5TX^~spddi)W>pGZTiat_(Mi!oclWsc{cBnNgc$XeNS|1QPO$$gCqQsPZ{w{em{%LqN_7{?XLQZGxnAK`mdc^2qSvED%KK?yQJU<0B)Vjff~m<@iiGEB(GaK%UI$AA;N!b-3=FGruE5Zo>wB35S0kO{X|VNU1a3|VeElP6Q=TPXysa9Sl)7}8z)joOV23hJ8bb)qtg#ca}pCs<8gYC`O$t+%(63e@UzyCvkU0rbvZLh3~)TSKW|d7f-z*D6ETUfS|jQ3yXq4Wp)#Dk0MoQX(@a-A0{sDDM?$!zf=-sk7VU1cvzYCvCkQz_gd=>!Wiu-bPOXxFlSY6?Z1yEDz$LC2Cy+FCtB>`sL89W-p9xW^5;a#YK;}PmY1FWei%(0w9w7+6a%nad(^thd=KauPo+1c6CP5?|ZZ%TM1zQg17Ez{PD^WDPH?<+^jG7|G1BFUwBAMVVMwL?*OQQVf@xfofIPs<qN5Vl<V&3lRf_5jtgyT(@gl>$aG>gKEC(%)~Fw^cHx--8{@X-XBD89;-tyQugC4=E*8lw|yTU#-wtnR_!O*Y2Y$SM6}Q+KBG%}3N7XvA1!Y6wx2ob}pO^TT<$xe5&*j=tnULffP+iD<U|A>rs^AIjO+^vx;@{g9QAF*CP$EadOv86UMXZ<qgP#o-;yedFuiS&w#3VsWPE@%d<ICxm?3!A;6sZUx*-<u2W_zdv$0hZH!?zTp<W|FMAp(*duNtsvchv@s50E9tE<m){!=&P!1Ntroz-5QOb44{MS@imD<(WIDN~xBpwE$okc`%{dk{OD`VT)HmTo`;Q<uqGH{2!$6T7Mr?_HU~7$O5V6N-AH|L}5F{=4(9CGYIx1P0FpE!#yX)-uNRtvH{FG?pjHGJ_>2;XjlovIA3@h0OPR3ixw1E~K94<NxqWL#+d-f4i;YT+K|5<QAXFfFC;p5v#bOna*^^H-1b!GcB)_fr7am_x`Ih|EBwaB%jPbff>vVju4Gc~#tA)G0O;gO>p%zGHMHWn&%6hKynXpz2L#GZVUQv;)q_m3ro5<Y)XNzi+E08JGr*9&wh`OJTFt1~P{R_Y3c*fnj_de=9oI2p#L5^B56)5Hs49(7nKBvhi)^Vj@JbOL1=B%Eg5bsy);JIpjzRH5J~|DFZ1FogKQI6xu|UdKujQKW*RUX3be`i($6Sp<`~l;!7@QTF(LIgeyX!HE%;p9RP6Mc2T!lYxx`W5UR&Uw=74QYw#LEU-6YSKcb3o+?~byf9ntubw&X!`%L10|+cRUNs5w*`cva*@;3>3kH&GN2m|d<WCBzXw13it9LRf9(Awc>K{usI+9xH8T0tzm}8I5fM28^b}nCpm2ym~QE1Bv)}M%(9qMN5(7m_fTqJRhWYD3+j)Y{Z9L5VhxB{=#F2e53<@IYHk*=?AAp9ij{nM{Xi=r;nkVw%!)K9@8crf-nfFU$n3<8Or@wx2ogFe#9(NDNt|K0~tYCsu%q5I|aaIN1o{IPM_a(l=hU(o7rg>n6ady((*8?r?xkhvF>qh{hI{E`2gBGf$Xmz8PFDS=v;`n&y5Cjj1H{{(P~Ze@}s%$)e6kxo-cPOvKTsYFkbD;;rF*)T}{qImSrt|PdVnBfV*O$u47D?vq6&t8sKZgvvAWkxM7jU-P5X^7X@fvzB~=)_!FWFX&bEQ-E861~%PPZ$u7aSC{?3;qDWV^K(d(ED}0SZpcffIf1eBtAfcPX+Ig$CU1tpaJ$~67LvqK=%^*Aj+A{a1a-J;VFFxNp(^hhN;eH(^!5tB^k8OR4b<;4d^pNNz)JK280f<wv6tWArv6!ps~sglkE>PKo$Sa<vLIvx_0FN-oG?2>r!;>a9z>PSzdXb>CYbi?8q+~CPdr66zbW(^**7P8_#OTJ*DZ(vIs^Wbx0c~kpP(1p};G#I1FfXS$j}hQXCK0NF0mjyo3R_K<ZMCoQlfz@)8s<^m{bRuELi_X2P3y+g53Pfy+4*cp>M|FdbyE$%M!fC_TIy)z^6;{~6ps&axNF#*l~a>z*b&;|ZHI!z;Ma1dR}zcVX{AN22m0ustR}GkNd&8}-xoUO1cF_66$59J#CRi|^X!m|(sw*zJ<Othz>xuS)}~+v64#lor|79+AdyC#fW^OwMed;!c|7unRP=_d|L%lxkWCuO3!{z4AzmM&>Ol=~vgmEIR>D>iLdB9sty-PBp^Mkv3=6w_iRM`swc`T0#Nf@_ro|EsRSIxvmz;vBhN({vSWx2u0VbD7gl&8m<gS8tHF%U?!}HKt8r5G0lv#Dz{WGdyN^Sjwe6y@U|n|+0AhLRDm%Y-ll6m@rWa~`-1{oTu@G~%Q2LU!|!Pv0rKKOpbaHus!ZR9h^U=I)4hpF2gDYvt5SL)ShC~Z-kSdzB<s-u?ITI{j?b&P6y@RIuR%zM2JZu6DU<O$xeDHq<Nu(8n?}u6!0i34MglPln(xjj`XmxRMlZ6DUgk4O5Uyr{m&>IO=%o&Z9f&@9nXREpJ{a!IyP_(ix<z8NiM(#9WN2XN{6#9$`|vrr$q51xsUJ<+D>F}jXeTkuX-@7o&#-Wd8$$I!<147t)#f$|YAP17!%xx-xVNx+?AF5B=(-Y7{@B}FzhvFGYIk;cKB7zbgPxboShshr`tE?UHrf3FfOo+9V;>-P66u6$03H#Qk<~jFj4-yXo`Ier<mK|chiB~;Z`lh&^KGxZB4T$CYb6lZ>)^kPU?v}KuJYfypX&ySv?B*%K`9a<!3#ukbB`L4{P)x*=0@2ql<iP^wwNdd_nrr;5W{oTeHN(XwDRbF^+zLEqzy|KM1j^vI6trMlF6HxeE(`sVQ!*wp_=z6pk_Grb)-$bw)l^0yN6J}sIryV@$f&r%xI3*vZpVLsqqI96N?Oa+>%K3G3p1sl$-KiB!0>AA$zhA8aDHT2{c_HlB60Pf?*9NXv_yTWz82sM(*&yNGlnDZM=6127H^$aS&R8@c9{>RYb*Z{u^KEcT@f0tkKnFNMNXlU@qm87=+ErojFcQ+Ic1heImyQn^b6q4L5~WG4O#xnVLPv)dOg?GZvYe!D?wxgZo3<2Sf(>#e^{B;$2Wieu5m_>MLV%4n_R!=)g*{aHmGbYnpUy6fT&FEQ8@eENC;&7alSU`q(TpDI0P~xC|qEB+5V)|MhPD4g3Lvm&jK#!4bQqR(19X$#9A6uAc!j26-&a)Ks!<(2asshab=KWr5t1%6e=v#wCOEqVUDuUC|mz&1(Y0s|ap-k91lW9hp=h4sP8CPt&y-X~T&Dfk|(=eOL}yM;yG9Jd}RKSGt4TMnN2H<W#^jl$$Kji9kA|@-g2EL8%92AcO3ef)spZR{K@&M$Li1q&*==3ZIp6<7NL)NMXzRmCSR3PC?T4nM4C@4*?2E#0@k6jcOZcK)$@kIm|LPVl%`t*xbO-FhKulpY&}&k1kHJ45P1ww&a#<?9ENN!ubEc`VS?^0MY=-0GLaM`kUD~fBlon4qQb26^5%X!$P79#wC=%9meI-@*n(f+xmL<+&}JD{QjZw2p(`XDYX2W9=rU(_e;)qam0@gw_Zq_BGu3|wEC=!(lNbu(LLG<KLUnWy<YG^ENImYZft#H{o%ZLf@xcxa#-cA^P(yZXzAEgywXWIT@I-jC|dCuG>1do9*2i6RTjz4*ZPh|f3L-M-L|d587H<?Sub1vyP^3|kVZsmy(GRPC=mkpN_0Z$!a>*xG&g9r)G__MG@73aR`-^-gC>FGxc5?bgXaWd8Qt5dkD6$mkuh>;sL+lL6526=0!0N2w;v*o8?kU)i=Jo>0-z(&ZfE3PC3OqkthLoz*jo6jXEnAvDAv7`6={WNOVaNUE@a^NPqB)%NOnGK1fgZiXQhG%Kk1q`Z{yOEeerL(s(fp*#V_ggPh?#M#etk!HdeMz@$|;lb-i5b=AjugtL$b2D7-Ey;a46_YpVtmyXeWbWLpnhLNZ|B`3SE=!o1#S+-q5FJ|8%BEbO%N%{vZicL`ly4-hpubxW!2h;<vSX>G0XA+GrnOTLx(X_3xl@T@gLB{R-CH>Qavb&h2OdqYe)?Z4z;k0Oqh=auIbRJCr6qP_E7*Q)j)smh@(E7{GlGw-={m^t}PrK{6js_Z@G$_~CzbU}9kdK>8R9;o9&?}jE(8)!MP)%;qed>GH&JT`19MM=uCE|6uhlBtik;ODe}EyOSnu3VSJq{8Q(=NL!gXf_l2&}j?+C)A1-tlrBo;FO`!e1<!E{7uSj+q6p4CWhRh0@;K*_3(gMNFId((I_+u?7<b1H-PHP9GGF(J0ygG8c6^7bY~>eAQ@7Dw7PCsUGX?1fSwFB;gI<U6PW+VGsp3r69&W6wzafc>_SxxdUuj>EGK%<=+MI~UFm_?@+yqSFG6Xe@^OUw(;sJ{EDyt-P6ez~O!QAloqI}4LLJ`LtZqrBT|c_pN~0Xjhx8#tqy%Rw^!G?nc0^~UDg8b)r8Np`dtTQ<(iIZh3=xS}#0g+|HvyI8D(U}pi5f4e>#q{KndvkRDp%CefvW_Ic&wC|**Oyd0i#d=Bpwt9WYJJ45Q&DeKo$G}!$DhML9eb2!Fyh9lTiXDRE}M%oBnjvrf1hyyFSQZW<_u22z4kQHx|$-&o+e{kdxT~(tk+N1Kk$GIl4#HNfJ7I*HA!N--Y#hLs>=ff6X`P7?4c@1tOm!wHVn0u+^XzsZC_Xm<BDe<P8YE*okf;0QS)<e#r)|9x|&D8Q#}Ec?rmrBxds(V<mR};jgFn_9QZO)6Kfs*87H6BHEs%rh&RP_AVZ8@4HVU+A2Z4GS$UCdg|yQ+1MpD#7&qJ<j+DK3~_U)FYPixhB_`rX>&ZHqWG`1WmokO>E$)q&(Ye7C1oGBdZ)C}_ht~aBV>?L+T2|-Ez8Ty?p63<PDA+6IWa=b+YWZKS|7>ngn@fCQjpUfV2peRVHM2>;*HT7E^eaMBTqSPK;j@~2Gc}(>WV*Et0fF~t=z=X^pE1nI^OJWSCF-=5qC?FoTn}}e-HqqW6HkK%Lacmj~SHONyd(W`j#~3OIgA9qiL#su{Rh<TGnn{k_)}zI5(`&J@b88L1ddzfS2V*1X@*a`^zz%J-8mRP(~H8{1HuQq8T4RbM#q;Kewu=3Es@98ttfEDtOSRL?+#qb6t2{PZ`Gh+BYDh8QEbtz1iFt$2)I)Owt$zfBTw@HN9@qi9Hi~(3ajbPx6VVz4j%d7ZPfLjoXvl1!9b*)}A!5c_P@K&f~LWrz)bIula=uJ_|fh;4|0_i321vT2?<|Z9Eu`u$E`eh5`L%3{>H-F~ovxX9QE+`lXpXrV{Sb=zuCT8^a0>WTLbF#en&Q^^tJdyL?A78leETLb&j`s1@;4;lNMk%C$!K8B0p}i@#k#RO5pE%Go-g*<?MYG0y5m!1MNGjl!LXE%eamCMUbJV1Xk3;7O-&_Za)o9g$x%9fV=#3yXt=nDRD@ZqmoxDzVZOi(57m#O|-ma$Ou{?`>;<&^(#uH;Md91QWK~!gyThackPDHXETS;%|#t0&(;sxCz2;l?jwG^o$-evG7+UU-&htRpPpA<%~EsBugf!rF5wKc?wiRvk>wJ#z9!q_Gu~1vJ3MtxP-UzajfT`HR*>-rPDToz~t85M$lp<ghVe9mLYW3@ii*^(TT!S61b|@_o-vBEyD>dqRwX4RMr2O4JA$Sh<S1fBu~)oeO5YaC5j|`f|sJb5)!x$U9n2e&5kU_7=OP*kKAa3=5PCm#R`z9%t-fcYsx$hf1{N7#*t~T5A7L4#PNuGIOp?vM15#$ae8sU15G~^UjUDmWxio9tn<1^tE{*}ZG?2&euNBX(qM4dVr}q@i_<^l3Du?)3e9T|*9qKZow}06<vY18HSA!btKl~gm09lBDd{e=xl>SSGAN~!{b!5QBZIzTFbUd#)!`Obf~U|tMZH~`M0XJtYmh#YvoTEbmkGAhmFabq6D98>PeZgoYejx&5%ucJ?e$J=Mr{m0LPxf}zbz_q7--4WkHi251ymGqc<b-Eqqf;1<`#OXlPtR-TS|qAKoYxq7kDCs;Z}2|@jig2FmNH5TmPKipk_gOD!!g9TCSot*mDO>Dx@IP@~7P|KE<Q#MCKcpBz@Iq?#0s3XiTRO<HlNdA6XW9qi*!-Lc)BeHqOfkM4@Cy+!C2fF$f7krFf1=&dTyHNNwCijtHGz0MLvNV4&nFd@rRm04IhTt@IOGi9NUITht;cgI<v{xsH$?25GgCt~5dvnc0OG%JvA&|6=w*NAA~+G;)K_-jW;|r{7<ABR2ps1&Jlu?$2XBYAjZ^rUQvz^8EdfwPZ1x2-_l3sE{jEj%cu~vV-_hZ~kyYl?)cis0in%QHY&Fdmhp(QMn17Pyv3!uh_57Y>X~OiIhcMMc1;9=hH~D=;7d4z0tp~q()Yj96R<zD}@zVKbU%`0A!{*Yb~-+kVRE6*YlU+xEi52T_4tllI;y@80m~y-W8&oSQzrBpUl+Nq;zqR0xc?lGUOitZwyBmUY@bt_yPpit8URGuq7i6Do5Je5Ux2vX2sGl-oW9xJxV~1j#?wV`m&K`!UTh?7@95IOo3M6BN2EBhaXJE63BB>LA2PdgxgKU+?OZIO-eKL48c1qfw$wU6j*i}b$}}UYz{`HZ!oHK@m1%<Br3`*ZoB$bBHH1humO@7(W0XmI+I37CXsL{wAG2)q}@PrOY@LR@t;G&P3`TJlU3xD)&h?70-8tPf(!zdYP%a8&oz=Fw#UuY%z29m7zgC&d~B7*-efi6XbX7>$|O<}Jf>Pr%UsR|QvW2%2$CVp=s(*;NR}70c<rRxE`HfotUzu9ua7%=m1e-Hi9DsYso-T8Bwhgq*&?)nRW-L0764nj`Y#JwH^9XGiTIh)t1F!%!Dn1^&qJp^Yk$fLghLNPH%g#^Sc5@rPzu~YVzjd2S5ZUHW3bo~DdzTejhXs^ODj}RtoLkE5<T>C)%7zth9D>z7}Bqtana4*4PDnPZd|7<?N0J|KC%LQeNvXPN=*5j8H9S|G#NFR>=Ag=Jyg#pM?|zuNThKA;vI@I{f0|DRl0aUh+|v2!o+@^B?CTr!ia)M_oy`9^!xJz^!Z!L*1PHXt&sm`?WW`PZs4BNT<>NgZSUrdaPL;+`QO!ZI&c7pzE6PK+iVN~5=_-6f!kZHo5Nero|BT;Q(nQ-U}mPx2W!9D_RtrIxE^CYLKC_+q3z^S$bz2Bu8v<lc{?4nT98t0QE=I1Yl+KvRpr4$H7Ox9(xG~W$fk=*Z-o-y-SyzVgdU=>MrnI-U53BSgo)z1B}-#HC!lBo0x%Y2C;PVcRIdizLt_0`g;lj<ug7iXT;3?FS*z8Cdowud3C1vXt69GPO^iD$bN<&Xb$5MVJ2NDye3qRpo{e-xhE537^kN|OPnVnX-Ge<Yx%Gf68fV`~4;P2mNEeQ+FE!`)Pk$T#o@xGv%y`>!7KnpF8gPJHjuyj0J*)fVh;G#wKxYh^>b}4Xo+GAhv_2Xl9DW`N*yiFCf`Eb9y>-)F2Ppb=5+Lk&^sY-{MD{+z68F7rv?JETg+obXwEL4Y@NZvpKGJ(>4>dN1tQc}hAGC+!J;Wek_q6wThi%nFHhu(+y4~e0Iyq2EWXU;v)FMv}a(TTRF4)ERb((5TF*eA~A?MKV@#F~@{l>ecEv%mBo`~w*CagbMhFPgmPv#X|L|mnn7VCNzIx-NaNNCCd=cDnfif+%OCn1q7)tg3c2#5E$5nk^ee8dfp+7sgInC1-d0I35S9(d&in{ZmLG!m_Rc%K4MlPJuhY`r;mhFrgWcAyB=!pkUBgw7s!oGTRCPRCdc2I63qD!*XbsXtU9WJ?YB9um~`tz-5cJQQ`jxyloS3jyE(U7W!*0nzfpa6(S6)|7K*wOkaT8zR#(@jI~yY9oQFivcc&dI7?RK)ATQkmnP)_gCe}AN%-UbwD0>VlNOK63*s91<#Hb$ZX8lol@cxv#R+CWAxNU@^y_+f4iJ%$&|K+;lA5Qe9ToyZXAJ+um)vgH0TPgWu`m?eUt0E80Rvm7`S9k<d9fYw%;aeYZ_9^v`QALdw(+{#gx|k=Nhg&x=lJ4sg=aTUKD*IoBId_x#0DW$$s_uq&m!Ss&qd-goCCkH3jaS1``Ijlf+gOYY{pcS%AKRH!Kzi=?Fc&G*04kLh;DiRCW++TMV1LTxP&Hnv{aXBMIc4U0sBQ{%@kki2`;AoBpf3^2`vWRzMrwW^10uj+^(LC?$acO`&^NM>(!G1d2p6EHfse-Rv169W)O~8vIy39QYFyX@`uJ7A|_uEo~#GuUZ>4cy55bo8$3s2O@C&n$K=mHs8GgMGZ@Y&GSsQv|xG>Tz-&H3O9kF58{f;Zlf>{S-|DBk{>qW1#57%r2({8aYwU;FG8}6-aI5Ld?hMj6|dXn9?@SDAb9I%d!wmKYmH8$_%%gM7K6dQ3OhMAweH8F$zfk}Jk3^eQ{bp7n!7JE^veR^VMAjx^ZHsql7r=j3?9_&UoxlN4=@>~e3!J(=ZM$1-1csIxZ{fnEP~XZh|kOXNB0x(XUo@kHUhWD@%c@mf2_NoPM4<EX9YnRhgNo-u|XPo4f~i)bYWACRC%@KhmVk3uZFW(kCx-+>Rzj&+ypU5gCQ~sk}>53yM>BssN!#9(6DRe`a`X1GZ)9V`7nn8>H~X&+#UmO=x(6LdCD=4TV<79q-D3!L=)03SkxgN3aZ6?9CI%~f2H>GtNIJ9R7;dzxkd)N4wR=BAV0O4lBiZ=-ELy4ojY5YR(T<23kT1#Q*97MB;Rz_v$F`&FUx|V+~6?}u083`^_a^S)Y4k>1|Kf#1{O}^lp|buqQmD#x)xo<77q;2WSmvq)v{mN)-5MqPacT=xeeD+S1&FelSCiW+U=ykK_rO|Cs2auhpV$>M~;u#Qop$v6CDx3`^Blpme)$;Zvn?{ev{UZ1Qn#G|4tajHxar$B=DWQewPw?xH4X>v=gMiDDS6^vHVFVB+`Wp_GqOnh!WiOU<3ZdQQJ^nGZ|1+2`N+(Sg60=Q9vCrgrAFnIg&efNptJ-8*|hyxqlXwB?WzjNIi5qvLZ$X+t6P#MNFo!U4KSEv*K^uf#^NFv%n&tjutapS%5T!P?3}KEB=k<Di!lT;%cpNS(L0%R89?A;4OH<7Q{W36N|;IWy+%85FslcCd<T24+O|!LfPmb+b6xU__82|q`c`71&7sFMN8Vd<a~jgvnzTA7a=CkX7l28TDpc=Wf57fUJxMNa7b!Z{S&K`8vT<7<QGrND18-|UU<k?I9IV-{cF$weHMTP9Ke(H9`x4DHE74ppKzE7?nKDRM^cyvv9t5HWG1kXgQw<1bNAs&QltetvWr5m;po=Cld!NreAOS*s+fZWv>@r69JuPhp_bu9EugHILE!7c<<N3=y?CSa7aO8x_&}f;>sTc4c+`&+nk<Ojwp?MGfANelddCD{)I&S*LKNQ~c()S@<LGXzYeAx!K^0tbGEr%6iDEq{xNZMvgfnKPZP820T!FaY#wy*}`M{rL#=?XjVB~fXslWMIsotiPpTw{Z0Dvd@v{S_}tO`582Afl#W!R1UaMNR>SP42bptY0L=u|NA*GVNIi&lKnK$K!(Xb#<ZcK&5lJy}moooj@gZP(5K0(~ZflR)rnH>+qg!zh#Rgo_<R6T}aNmGg5NEM&JOQyk`@I4|35jp7W8RS=@vhzZ1bU<=-s9i}qJTk*jJ#U8yItE10K=6e>Xh=A$2+5AXPH)t8+fQ2}fo`<nwv-8sNm0>&Vlt^2GbDe*o@8pMzAB~w<4Z4_@lGrnNT`*`CBu*<Ba7y*vRUwn|Js&!&q6xpUpMdNqPpZ{uKzXn*C>-j%rPhmGK$6eX;6yP1NU|<iAqm)*fiyP@z0W8gm%(5yJa}q?8u9@VZm1yD{tPLAa!$c00oFQiAd2?msYw4wk!R2^A*6}k2O{*xC5mo=zc`k=od5`y{E8NGJe#G0AX@XK2Q8rdf@7*~4Xf?)Wn<gP2_x^FZ!#BH%2^2vD6C%A8^usPa%bT$gV0FX{!>>&jvmepPLN_IoJ>M|KaYrp=injAPI@L;!p`XlJkmIMA4>jpV#Zj1Zr7^Fe+crqxKl7zLVzhjRM>rVqNK+H*dzo~&3Q68G<Z{l>DX*;H=1$G3MRmRB^yg}VIEWq*I)a;6mZvaCw5+l`;Msb6^(56>hwbNzQAQ==)WN81X{aS4oy24=77RK#6RLd8;WCtjW6LY!-fflUIX{+nk|2_cOvH5vhB~MS2troZB4N<)cssliKmoE=y@){=`3l@Ow{h8+X3c?V;!of1u1tk>6eUH=S7N<OABbG?=v{+Em6~MJ|yVK(LpjT0%~L+1{%rDfz<Y<i3+zj)H|Y6D<H=N^a&1L|K9T8f_Q__NJL8=y;8dq_v@I3CFIqYeQSx+l3*jU`-A|hsMAHA1;W?w(=JnjwlG_+POU5|E`FS`Q?{*4En^@o>gzm9)OFar;LI{HS3jICrY_lf9KMa+vgcC2M_v3ivGV|L+C#Z#N^2giDyR?)?WMMc&!C6L99^R<zVjX=R!lf4)N3CRk6H8D2k~tq-)tDn)^Q7XiMlfcl!BQJA<_bkn2Zr<&=~8T1=uYu9Otl<>4%%I|4t423uJ7<t#<1^YbLLNV0pTvwyTOQZYl`R{9&WDV}^>ssvvT@3_d#$gnmv#^VqXXJr1{BNzxFzbirT2Ti3icXIMsK`Sy3r3~^{8<6QMf0gYV}0(d9*tRt9_`R<W4Psvqbl7kDYL!y4JF)}RKO%AnZ*?E>cWcq?=%hQV37@LQ@;T>PQ1?jX=vlMv0t59jmE<;rGta6NT;xr686l{w9Zx~oakQ(`9{}Q3{Z~0tq7p8<Fx6tHQ!VF$70!nD%$9zetn^m*H1Qjc`9!JocD&BIh_#DKt8$+>4nH=5o73WkmeA23bbB95AHMm1q>Pde_0~4BZi;Nzr!(d5>a0&p^z}qub@P=K?5Gq7rVFY1GPGL&mp>b<gFXk^tRgrg6#b6Yv;u-`nb5_M+B{_^yTH;HdPH8XV=8`c6>=ejcY-Y#sH0&i*x++poz3^R*0sc$MMiF*>-UcIfBSt(vaw$nMfj6Nr(rhAI&I9_PA_McV&2Cp7HOG!5&o{vZpDB<;RM1pCp^lp;d8#pp1r)j$3a(lh>Vjcwn5!5?aw!lg`$Lq;VgVHlZfUA}z=lI_(VzIFxGic!RpX5(rx--%Z9mN$TiT-vsS4GiYT85}aEk<;d0!y~ESe4+!FID~B6xUV>e;OAAIt(piU3`Gk6*g6kA6;@dyoa(NN6ftE3}J512a}J>z91_>o0m<d{W-meedX1(R$28xHcjtc>(yQycskdc~{}yey!#|{)YA8Xkz0`cei_4ou0;<-L!K1Y*B$+NpsfzqLMca?T&|{%5aA!l_U^6n3C+kP*-3uJca%gKEWI&uIQs?VsS>A`|Kb2%kk^Are@sJ%65XQ9!pk-$&$BQ5tFd|9G1+_{Y#Ps#WM4FPRm(AkG7$G_ek1Er)J_7NBixN^lboQUH}&#m`o})r!_qVhvR!Rq*3<FrR?aC0oJ|oegLoc?`^aR;&RS6cHe#R|I1J+*Es+X;O`4tx4N@v1KQ2_qJZYHQ0sR=+d)$DP_9cpq?IV&K`4cMEt2x)_B`<slUf`SfFI06gyD~W2o_tyh6GRZ&?`%8QvfGkr5m+s(^)seU!PMor)gW^ZVUHneD65f8uD4_ouEfH9K9{hDw+#ep$mUnIBIE&vE(LN0yu1Rip%TdhQ{Wo=-F+I644iFRO56{76cO?zyi>?$P7{7V6-h|kG4ShD&?d~I(w`r@f22&86m#u@1|K<?&q<Z<e0MLJev4c>oHRVa22loDG6NINyE#cmGh{s@DY+r(ct;$6RF$@s07gsT&9e@jNL3<DULawELWacPoQ+QFUa}S{b0kC)1%T?WvYBA*`^A{py@ya&c>GG*xx+s6duTX;E1VGj`%oIzUi{BTc~FlK#>s7h;$}u=%zLSM*|BDBgC%(=Q=f7`nWSL3%gSJmbeB9m@H^f5Dk}yl3*nklWU$*1hh%hruXRZg<SZZBLwf04?|Iazr)=qehcN3jq;w3y_pu2q#RBeijaR#V-0t{(kz8~`)U<bcv!jsw#}F`cs~FD{=CEY5H8F?BoeYG!C!d`6S#=PsgsO@ygpBclo#y@Z;f)9FeN9#;9e3~{k+J!+X;Pl4zA-%2<29fnN~O*-d6$aMc;wseiMv_b8*8sg;Eylk_-yfVBsFa*iA=`m{$EQg!+@oJWn*Vt?9|*hPjF}InvneH>taDddfZ-3~uR(jN`3e|9_W#C3*p=Ks@1h=Q0M!vND(x@JEU|RKd^$tvUMEyp>a7n2aJ$(p3~A%QPO-TXFKX93UWtO-dBPw%x(=<ExltK;hWovtR3^C9tnIzsP>`h?_OD9MVgr2pP9!LLfo4f9LU|C3Uw^(nf2tznYxZ%L1Tp?bWB!(LG!H5YAKzVaIjm<(D@fYN@HHfx~&bXm}O>^jwvF8`E*)q4DBV5SBIIedZdz1upL7OdO~IS7Nz;I{nes?>6D@n*yDcFwW8C2ET$gBw0xD9@I*$lk}K<AtoMsB7!$=R5vll5kjiOfcDj&=1(MS=Lh|xyu~#pz{5Ajdo#KSYJq*#wZZ_M%bsf_8KYO9C(gYgy;ODqTSJR{6E!pp@)^_j0o-CXsN``EB_TL%L@Hw8u}EZbLcCErBSxfdnZkZ?q+&~sUVO>+Vw6c!?i1r1fTj%A5!rQ6%tcpP$R4zkIovu}$tqDuwkO!jMpzNRsg3<=ECksENhY~;DK<sq1_G+UI}vbW;$d~SU`O=+8TQE`!OZlAoB(7RFT5W#hK`>EN#Db#8IeIwQp_YnYU{2J&ZUhiT7MTm<tzn`Kq0_32m&D#2X09sWL^to-IF$%dQTc?1yYJ({K{DRf`UUn%o<8oLuL1+@biUA>iQw?iNq;*QEy6mPnajXmZw(rjk2dVG$`o`s8Tjydy^v+X($!dunV2>j}RYyX4`TRc!;mbP&ON4HP922b-_uIP(NrvA^}NbY1vI!^^!BGha*;I>*b|8>&t--%j=xQpMk3va$&L8g;h&#7`0ccYo<I)7rng6vP)1(4vnoSgb^5)@ZzAaQ1dx;jUlmq{?Cfi1n!<y;&E*{K&ydg(<0Usz~J}C3AiAKAskL}QKKNEh|N74zA5)DG#(x7$pmBst9$>;#su@w^|77wBph*m`eUl08*JbZgcG)|Tj5YvM<+149V4moWqNT)CPp*F{EFQh%+-GD*8Xx#_|1kT%)n7K=LW1%5Ag}tT6oE~+_bx2p4?whfHoPbjUX|%RY6*e!p{!#x=a}sDF1xpo2t+h6H5%1Eb%o9cH5$OX1um<atp-*gcSBE^YRR00yat1av9V~VN59c2r#%JI`R2co4?zehE;6&Rvg0PcflczgK^ZtX+%7RkF-drpd**X_akorR@g*gQz-WKsY`Mf(jxm#r4^0ynvdzWxb_g^5J`)dN2I`w<#7<c@Ko^MwtlXOR<zD60hrb*IWq-f9BI{VEw*2o#+_}9jPPegHY1`W*FlBj=J4}w03*MJ{69$Kv?Sq3)t2ZV|Ad5j<y6P_<=lVx<A}64+4~XhO};`6tGzpgS;ml$mYx+frL&~*oylkg{HU+Y&~-~#?An81GX5L#q2-_j=uXep`YVZQL4AF!Al<*2jSngZz08+Ss#eZ`2y_CeJD^pdPYr?6kMDe^SO<ln4sJCHX8Tn$qG>YFe&brGQF#Srpk)Da{{iU!YBCQ`!NZ^Vs6XognrTq*;W*CMSj|8fe6Yj7#(~{H*$3c&VuaP@P_zZwRQ-@fYskuvU}nMR=gt|S{oIIwcM)I;(xTbF%X8Xj>HY7m-UWNg05M8{11}EZ#fxJ(Y}yL&#ei0nv1t){0x)f5ybxbo6f?6S@tJ(GxYCBRT0G5Tl))>c>spi0Erk>OJwh(iX<f;uW?!}lx<&QPTwmOonP9ms*5E&qBGxe;?V!f{EN`kU8hz_?5SKlVMfXhGbo+8p#L~TEbrn~zh|YZz!r~hKXueCTrG}Aaj`GiTG6;xeXs36sZ_MG39$=T1B9SO3lH_ppq=$F*1_qlLm{#GkzkQr8gf)7o=xpMZl#v`2P3K%Rehs6+@px6<vtaV3(7VtZPbvB{)jw~1={GE2j<hI@xN}ohK!rA5o7>Dn6Uqu3qU?r_^;)sthnsBvxxZw|BvSF|5RX;8Fd>f4Z*>c;ixma<?ee#RHWeIQf{t2e0)V4%c(ut6KV=NU0|L=NX?RujL*7o9IC)S#PuC4oL39ptp4)C2-Wf)KT(s#PLrSRf7D@a{C7VX4RKM6SLvBhR*&-2?8IqF>yX(HIviFnX>v5cw2_nP?3P!Aek0E|1>Gt4q-MdzZ5E9MDOaR}MbW&a$i1Ou1Zj(Q)hH|!?kfecvt`gZFqG42kw|`-oF};VxSi)wH48WZq0ql1Z&_WHQ>>Sc#Kd7Ow{E8LA)LBPW=!QB|kUH-tv_d!ji>?GzL;=b(xgs4vGbkwJ&s#JqkVNSS?-mkl=cdd}h;}a<F2evoLINEE7Xp?_q9QVCEHNXCdYc3}m*t4<$}@Vy<h>Il1c{&sm9Sto7Y-F^_pzsXpMIDSPN)$oQmyxf^AKm~*u`)&vb2Y2YA01#(-|-TXBQ!i)g{uoRc@d?7)Ddga3Mm*QE7-|gM_*-Ckl9gc1A<%Fy+10o5~F_fie}l(3wj}hlSDg(J7i2fZ*TYnRCXWZG$SpW`aW_BA|c?MIs_WDs&(cK8Jrg^;HQa8HjQSMaL6nLM<)N%O_;`$m7CI!y<@+20@J#XSyO<BljQ5Gl_x=o=PKrXpBau!r=o!0S+(?&;Nm#g>oM@BrH#8Pkd*8iJLtHkJvF(3K=^n-7(?I43C7V00a<7e8C1R!A%27Sp=tx*A3E9=T~VBk%JWvi(qLh`|6zg6~rM%KnYn3l%VT*e54X4Y*(7W^ijW?34Vi~NrEsqrlmU(8u@j?{2}|;m);TUc&a0$zlD%vn)eHhi6c2gP!tRYRj~z$AC2}w9y*5wDlh@D5oOl~I)p{lEV<)QFC1r$v21yK@=;;yFwbx}3hH12%3>B^z}1KRey7k(dIsv}OPI$B3sWY)ayG#~_YiTVqg5d^Tg=c4RS1DV=mQ~`xFWi7^=7L>IwB6rNU*|J`2<QoYUomgCORM~W1=B*htLTdPV||J0}2qZ39(oM!2;+H>-i3F0vq7NABe;#nEni<1_&8jf`g}`0B}MKAVl>L{sYM*Q(_1Qf&d(Ffja{j7(2Rf1B5yWr~nCo0R#XL^H44%LBze5Tuc}>*_OgR{bCZ4nY=>V>0O8*AWj&HavsVI=a6=9#dc8W;gj<t{4S!Z`6~$_Egg(mI|<?wiJ3(tKE*<XT<~~GW+XlS7hZ?mlog92m~G`Ev<M_*m$=Yu7)y+=6GCi|inF-SiA6MykAEK_=t-z7oHJv3e1&N=0-Y5{>PgTnm&<t>bFulh?&Ts=#U>FXI2exkVf9Rf9t7*~Q(36_f5?&L>cSjPRN~)E&|wVx$8}^8B4Lkggpf`!qaL4wyiNS5Lf>&676t)`FW&0XBDiX(6++ALdxW5o^31xK&pucr=#z3xal;}u_>i3t(=<2$Q*44bf%gcvN$?UD;sp^63|4V}sODx9bwkg6y@o7thu!u!4?;u5d?cd3_|FWnig;m8h{~nFb;4o}NYhIT6T;!-AuJN7V~082$ycI{UfP((<S>dTVgZODtB|oOoS7)CMifMHgG`wTc!#irDJy{vM#I60o#?E{V){SkQHFgZ;gx|#4+VNcjQayI1=W7{a1AZHuXV;aoGZ0Y#B#?%BPX*dt10$~4(au+$grFU28!?=N&v)oaI-Iqc<RygT%00K)(kixJnBAE{Dca*jPzB85PzdHDJN<_#upUX&Wxb7hhUARL2?<%_A+1(7o`uqfvZK~P(+AkkY`9n#&S!eN6IwqjE;IbG~rPUF0lnM%nQMRAc7gnWX|Bz<z(!(mqchP6?=zZn1+d{ywF$^EDS}}-yF_S7xFD4!gG~jQH&Pp53^u0vV12a6k1qv*-&PxRT}G5B#1r*%{x>Y91c++LJ*ncS@<L9kZJ7l%sV8}*&=2ZVi!t8#{_q#m&(<{%7hi-OunZ=%3J$2d`$EoCJhnh?qo#qX_58JrC&>?oa!O-36_blpfrg|bUEA(UPlvRLKxzpCVv$ik>p0q4v9&aX(Y)rnra9kVKNH`DrjgrR*-t!5V!6w+Bsq7-kX04YR;JX9x<n;6WXAd2zM+pAB*&tUfa<%fpHPVOpAM_UEt*|&ku-}$SYPkf7hvk9M~SeB$1h_w|h)lJVJC6GE;FQSddK)&HZLYQi;k;ks7_mCYv>>aDp}7QZDr&%99MS=MUc9A1coGq?nnbG7N==b_rr;04P&JBvW>=%VTCA!h_<GB2Ol?h#K1w9`|_KdBc~@km^7g!Gl&HrX@3R%61Vc+ppu#LaOPnVde5dhVmF$GUF-X13~2Qfpkncz}e5hm~wASP@YM<GEXj>?}p;5JvZj`8jiZ&D6t@+2tnBpk%qa?U~?v>X2Eh=3DKGa8KVBSH>UGU-PJJ>4%z=7DCN1#Kj4w>yQF_9!H<X~ok@v7q}z)hZ3ItvIZ=fj$32KMCPbk>O7`7J&SXze9CdGebtwFAyihT-wDh4Z?cGkp&co3>YCFD4&9jPBhOb?9y-@xgT1PYs2_9t=xSvpjf`ewbDZ&wk(?R-zCWPAIfH)9LFm?x-)Y?>J;l7433mrPaQkoK0dmzt<N(e0~34AIZ)<OSVvZpgVBO3m@Ag^I<LHg(vG!YlL364kvQZb##MDVQfX0yU*up=yeT+4U~B}K7oOcYTmpyXjPWGoXAv}-@?m|^%~O^}Hpq!Dv*8b+&(NX!_)GY3MTcw^*9=YJnbF=h~~Gk$%tG73`jl7~#pu~265YaU^u$TR*_43x--WrCeeC4$W7Xj-9-1y<e#8T&&%h-dvDbEFjMU)kdtH3FI0wlPFWi=1Bdtuh>X93J~ItR}qwu<7fUwii`_kGaBrftrGV?X^y?@Tiwd_e&iUL_sabl&km5MMC<(2!%{TJN%gQD`Bz-9@XJkG8_~^{|fB;21>XI;aw?5Bwok75`rW_vkc)-EV9o~r^Djs=eG-ARqqy@mRk5s72+x+){t!^6g$OoF3L{`homfzh8~1rrmP4=#<@($6bHues`%ndl;LC2iqHy=I2<&K=wpL8T-U;N5Jjjd7H=2UYs`DrI09RCtWKgcqoMsDDk>5)txokpG7F`!#~+#cZ6#*f#-iJzNm@osMD#{dJIWqBSwr!vC*eWR;7O2({T?wTV;wvaUq>^s5EX{8k2$F13@xnt0RZEq0RR*Q%E8Dm&;wNg3_TP<$d#TL$i`7AJRF2eaUg{<5SAGR7ytke01!akP!E@#F5+*Lp>p0rW$|ijkbxx+)c^AVbJHO6PJRh!;A5#15EIAMo}8PP2iO0d;uI;@$#6f)8ad^?n0*>n>`tya02*Y`YzH`y->!nnO^ci@P98hBV;QUW$|B_JddWFMS95ezfrV8v<6O`)I&||f!~=CMCt~R{T$H^ZI8<v{wi%RgE8ti3GJK-i4<dCI<%}O2znV`5Dv3yCu`d-7ZrMN%)P4X>r0h2%DF?}>x)ROxInos^4gs$eNg;b}oN>u-Y-)fRt$O1j+UVHVz8?MUbM8Hy(CfwKN7$F*$H1NmcN<~~Yb}hrOZR{hMSnqpqu8XGi9+6$7M=#WT-1=u!z9R{Jv_E*$bAUndAG)+;4K6%w^ag`DXXZ1&{v#qAA--g8GlV(ZoNI!Hk8V$o#4F@zZb5%A0dal4+|j`@7twHXoUm}B|M;{E^4G=p{_AgKpTKvYKy$3rkP+(VNy?GA-Ehi!D#r^;PaF?ME8~^n$r9zwM}X)#6FI#d`jFPMSRJa9Y~c`k`U5in=+cw`Zeh&RjxVKpa6=jN2>xra(+VV|IlBL<U`Aa5rr5<d*R0Mgy1IQac?zVIcN}_+Q@$}Y#6gPX8SDv^JLgc^c2N6lBjV7P!0zLn|!t^Tq6=dg5S`IhhUui<S&ae(PX37Wo)IQ8=^eAsR_XfTp}|pi8-qYqG<xMRn0hn%#v{TLpZud^kYnzkAEPZM}b1wsEQh91Z6&m0&?z|ju-$o0DmN3f;iA<I^`gTfgZUr-Le?J$>v6Nm^~GBJh{jB^ZlIpUpNOgug3`ZqwGt+k(iH`YHJ83kMB`yyG&2QcHTSkZ0#mg!S9Fkb(e9E9?T2a?6U?Dkr^f#nNgG|bC0A_j*l2Mer4*6%9&3lDt1rCm>PP4c1hu8heCV|nBT6*tJ(#br}l|v0mF(q+5tIX-u(MIL5R(=A}F5B_I|r+95|N|MBJa&1?(P}MUF$)zi3gN*fMh6Yj7(tg05(Ye{VZEk`*HVsf#7@x4I65X&xG#&{$!LS`v74=neXnV5ot}I~dB8WA_OZ;sX@vzK_RA8VsF(Y|Dd-dSW3LW-dR>QD}$<X93GxyqXYt?URj?9Bca?oQ8$K`>F<}mfCSgR8Os-fz^Auq1-FCJGsywW&vAu6d05uh0+>IwdFMMS5!a=)I)4&F$@$`g!Evj=cq}RA0zmcv|p%e-=!#tKSsDAd4p}PMpE8Bi$b&NQYAAmO3D7`8>O@mgR{TKrVdG8UyjF#ThRZbyM`>A)t|;wQw1^jBM;zT&>m|N_2%uW?ol^m_;jKP`}i%;DJ1;7?6={DZ32jGo}RD?VxTu~NRWV@gbR^?ySxp%rI|&}Kt0RlhA=^&MIYziRujq2zJ0;w2IKn<^hLb)v{h7xSGYl0swM#~I{@6Ye(GEdUyeHQ2wMPRo<ZnyXr5n_r-X)a-U&GM31EP?DJ%zVB*g(Kd#Eh9K^Pm1<9y}r77DkS7Xx5FJXv({vz=<&GrhC2`pYbw&T#4&!D}%{;w-_O49A34L(Yv-rXd5X_{S3o6lJcU4L_10qugNwc?6f;!=DPLgEmXH;pm56Rhj)jQin+LZ;UhPC8_c9s{6<NPKI%VLVx2Wf&@L?wjduc-J4RqO}s`Ba2Dsn=Jw8Rld)ex-X<`kG3jc}M&i(bnR%@ZAFcN;T=B+VyXux@Ct-Oryl*}sg9KIKu2)z*H?V6r>MSAw8_)|4X#g1EAt@0u-Ky`xSI5Al>#DnXkxqftUZ7IN>(5pWcqa8n0bK_}Mc5fy3ak<bQd3euA;w>oadIMdK4oz-8vW&WY?~AuW>mA-K^4;-@P!?pTtwfNdeJPo9mVm!^Z%fh{%cKGfKkpG!J-5022dTZB`sag<ZDP5Vkf)7^hC>9H(+oWJJEvW_HwY7c8Ug*MVE{$=j=WhkA}p(L9$~JCGtCDUDkCrwaBsjnZwj**%-OP%ku;Uzi?9^`#Z&~;Exs&f&^e{6Eu`rK&qcZvkxSiYBs1h;8}h2v5M-&8$S%cp5YLvM{7{-)noZvsoO{s<q-@3RGPf*u{?!|CS3j-?1Ge$bQD@hAr?%xx(b?1%g>s?0IgiT9|~6cqV@c_vHO-*(HQ#y;wKc<aJ()w9UvL(Pb%k)GR8i!xmsd!t+q*=u0Z#%-}TT}Vqt+(Wc&xP>g+8!h;)m0?Bw>o8jYMJ9b=Y^PK@xb>S^}ZiTJPx_%C|AHDJe$qM<aTE_qcu#;C$~0}FmY@67e5*;xcW<%=B_tu$Xv<tyz7)Rk^f(3aY%dS5jpUe$gM@~2?B{+q(YIydGs??puK`3wjTNDuxBMYlEY`b(%w6@o0Jnl~!xsSzR}DC41Os-T__j~AJ{Kq(?}0}|3T>v87xrk8|~w0#BJiv*H79Q$6;E@;+ZaA#kmChx*O1{P1GnEVImhZsVZl<Jxim~-(oG*7nG|Jx#`#yc{Ei-I`FkFlgd%gsa@@WCFEpwO56-8Bi4_wX@cn)tp5-k^R|BOrPEl4_G4b;yZq2oUuksY=B3lpeS0x`J>3ae++SS)Dq#S9CJ^Bc7@S<ckjCAQn+r4C1fRNrI1*=7lTyge}Q6-AR=o@namcmC}K=4?%zt*!*bpH0`&<8tRp6zVB+O3Pl+`L=ul6dN@OqQ;TrOz|NjUgLrjvqg48>&^R4PMxgcFUtJNN+6NxpG$+qwO&vc4BW7L`M-E6uGaNwLz#9w2>Cd|QG<KL1Ub<mZdFT@Amzgyqgrm;Dc-8f8VPZ7=vJ71p13U98jB$}m`Pg+A%!~T_00f9Lt>`Rl5qiJ`V|p3)?0a<D<GX)tr1Pf(T3sh$>?sJF?VnOrL4|!1*ugGE=>E(Bh{QeJtr*dSeU}bezmj5(_s%G~U*iu0QdmyFjWZ1`Oyl|>kevr;$MdDk&u<z)p0TmQ2yzB<Iq`Ua1*ZT8H9VkWuSggPu{1wTO)6JG+Q$JXkAGCY;K2WzcW({yeL(WZdiI<oM~q(6Q2Ud7>5*-tWv!hL^qjD`!7V!~>*7ae;cmX~tM@_7D~C%75WwCxVugHxRE{AKpFDYVu>bTr>rlb1<I({^;f5l6f*PsylnaWjB#yrSPkURf=AEMA<K$7<X#^!vO(o+~%kYa3aq^B<;TZFsp>kz914N&>EZBi*072#d#}=wR7^ndmEIncMfSRk>!2GKG`xv(;0qdXA)nkpRSHclY%#XnsG1*bMRDPpm&TP_?4+mxU=8=PyzcT4ugfL%Ct(GIO#+8W?$5gA~)f?;Mol01Uzf^#-?LHdA6ZMJi6b7p73Jfhd#fC*#VAT@%d?F-KtdR5bv(tsOHpDaki_%J6V-W9yh9A59zA?Js__QiUHow3mVb~|=v*G$;8&PY=Eh91pYdCnw#X9VW0g#Tyt1T$bg>%(3;)n`B5-BEhj;GhEmnF!&+L7->TPPuHBraHG;VN}>-00T#)u_bz`88SE978`LEyZa*qlGZPI@#-=@>@B)CJkAc{1<F{&C1lC*QDb&)0Y#2v<Q2iXpV_WVF6MdVVQ-39|k3Y^_+|c5-zGFUwIC9c(MqVMpbLs9Ww<S5MRqLSr1qirH&fU@qnK!_A=*gie%z@Ulok0fT&{X=vB4~2b0jxQ@UrC7n@t!q~9wsy3hTfB%%I`m0F^6Fo#3aN)RhzEq<PipI+9lCz|9R2j-<TI4yw?f7cK9*f|g547ZSVUG!apf|5&{?dotL8ge0RI>3eYrC6wLs-Y;V!Zn?Gpe;jv#N6-0yip9pJS3Et_<r)#fsTU#Jz?4JgIAVTi7|sTK=(*+z3YyWpFGrSTc)-MXHGHZwzA-`b&LAr)pICsQvS@glp7F_`EwTy))Mi`V)cWs#hz8JnL}usp+5nP^-8i<Mnk{pvG1#>xe(y1_YKS-in09c3HQ!ef_Q5xwjh!@^Sq4Jf#eNg<(7Vr%D+JzCaLH0ToD&`!8rnJi1j@Es4mg$Rq_B5J52$wV8AK7^ou~8pjRAIQX_7~QS2+*!lEPSJ$*%VSng+<tA};Cqpp-NyJLYOIB~cxkU3w5YXo>TgPOac4y6B^j(8o<R>24`=hwS@KcWiFii@_zg5s)Vvxss*ST3S`wlff4D79vhLWTC9Ym3cnrB1E9v_P*!fEn#l?)-j(TW<u*U$~a<g&QG2VVhF_s*JcdR)`rYkJcsgBX_i^N=6F^_ZJ${_G^$HRJ3nZ5#j8!oaLpUQn4&Qra=qE6)`3YW}m)dZ<@wRy!TsFD)#GEpLU&s+o4s8i><FZyL}h$`}eW}Vmd*(^boPxmj?9@<b{?jSS9*8JRm+^C3*Wo1`s}$dK~VS{;9oV1~Z=n1HQ?FC2(D_?n1EijV>(?0-BpgUpTwm1Rc7;HG2bt%<ufp#VDAx3Om#^tEK-U$<k%h9q|>GZJ6A`MJ$tDU(Q+`-bAt_w&2CU1gv5=`F1?CJ^D;XxO9;3JPgN4Htn(#x)aiR_vfJKh%<*?7Ph1jZLGi#f~4v4Ze8G-o2{i7W7@{;pUs3&$O5VxTq9HlZ~Sq?aJa%`d7bClg-Fp#YIOnfc{cU3#VywwO<~<ZLYWk|h??C09+*@K$uryYPU7%51a4e6NLqbw{4;0xgXqm+^AM2j>j%M-g;@XZO_kjq^$;Gof5^a|rPA_kv)%+Viac}d0u4>k8%*$)gtkF=6&__M;RvlTsk-tRB|Nze?Z$H&Tb%rr=eb=;98}m&5?%c(y9K-T{7kI3wcbmhR#c6dPo?O+C7#XZd&VopdEyZ%_ZCBdK_8!o{xkrkZx~E&gALvOxj0myNxXDEyGX02PtB%xE+<A}P91W@BH|P{P}h;(?DVAxpAsX}kn$3o*dvTt7v_q*$MGxTRlB-)P@!~Wnr!IT5)OA5mxn86kf~}i8%~d(V<oDeD)g?PJYG@ko-VfIJXnp|kyH9aL{*of+<Xxx|7wAHa*hu$n0pPQTDw27iH8<?^NZrp=$9EG8^`6+CF*OSR9r-7SJdvGa}01h`Hu&B%J8WEi?;b_^WZLM0@w|uVIHri0qv!@?*14(C;hHiV7hgUe9=Mf@s(-D<;jrxKU6oS>IeA~(20MJ5z^xa>2Mu5kIuGAsdKoLp$S8+_`piF3oSe%*+~^>a+D1eQRs<|q!eXCpFAKN_(=c<s!tJYLG&zm8#<ngdjEX~^vX`rxv~@$@oQ?)T@^IC%d8@O`bwH8hOuVv%UkyqfktHx%~CRAZqDzHsj8PaF@}ftoUwys$=ic8ePDuI69eEy^BiCvYBwsqaVtgRx<(JJou4wa*QNRR!q?-6%XQg{f-v16ouI?(<uCNIOWx=jO^EM57ku>qJ>$eIlj)lQ<p9`L>sPlUiL`%AV*}Ve%+d~j*Gq-*c#TFr;XPUk_NaH0G_X$IROOC14?SbQa#yxqY<YUPC}qbTE$ojO_J<Fc>rXcm29dUX&jPsCril5mPI^&43Y**B>WEW~SP*t?Z!ZA$e^UT0`RV>!SfVb^cj%XYznEd<lGf|r2>D9m|Mq(A$BNI!mfUENxBxVKvt9o@9L$_7J~Vr_8D;fg+|8H+KM5e8!C_8|1{*aA{{S|+qDZ307mQECpo-j(?BG>@n7s=ATUS98IKWzoPcm7G`5ZX%i8z+&D(X<G8d%3Z!VuJ?nzv)jS}oT-W4^1ckrf6;&@O~DL`QkUP>4W338IJRRC$}N;ZAkdYCVXrv;vp9BIx?@25Y+>#_m8k?cbG&W%q_9jcA9$N4EbS;JR=j?N%6{-|gCA0~!Z^CNGvWx$JK+I`A0)Urr|0<_$Qef@I_5e$4KwHqGp)?KG3jjqpiNs}fc%=^;t$JUoy?y)|5V*cH_k?a%?$SV!z3+GwY^S<zmbHv;8pB985Q4zz=eD_XD3UUgsnK(_!u6I9W4rDI5Zl<5x5N<Rr~P$g&ex9wZsG#U3cP>hJV#9)lRS?6;g0Ni|$*c_jV;N$a9#aw=c0-Sy&{PcnQa|tvE_K9IctDpfGX3PGeY%x3%<u&O8B*L0{_{@3MxwXZAWYIGQZ^4T`a)2H?#G4_d8Q36Sb*zmj9k>AtPw1n8yfk}J4$uZ`d0zM7W^l;`B#1viX5Atk9j1Db0l+Ho25_;I$l4{ozCb~e;W_yC3;=PUBMPObiM{g!F8m>KEm>Kcqm=^y;Qg7kUkol6V#bu_5|W!qCI9CYB^DwUL`!?JlJQt&Xl(6F$gCwzZ{=g&d>LUS5nmkvI07GUN9okEikL=g)crV80A!`)eGCqH@%mnx2X}#f?Jc~N)ogLG3H{_+eB@Yz!96lQtZk>19-E|K%WN>leNJ6|((V$0{(K=V-L(k=WhJxrY=Hk>(lGZP#VAekvw*43$#Euq-rAEE5GHNnMYNNDS0}1xC}2B?6GaX`(iZOcizh|^R&husV|`E*treAK10K>ZT5BlA#pDKI%Hso;nEY4%i&w=48)oyHWqYXE&1D{z<#-@8v>VDp=vCpKeePp{3LN-J3YR%$JZ9c3aY0&+@JWBJmRQ*k(S*!eFGYg>QKt8Zl`66p1dD(V<XY7I{QFVaP~miVy1{`{#+Omf?SOUfO<OCZE<99{RHYVC8qOr1^LsRBF7yZkguN1a+0&9Xws=Xe3WwBl#P=Vh%@^N$hCe?r&S6h!G0jff>3{Rv-K_%3M(dqe$4Ua~?7U`MWoSI0Dj=2J!r|MgMIyU=^1wZYou=VW;I;chqQ7?nMWtDM%i~8e=K#<L5zlVlCYk)+Z!{83M#EVTrs&d9ojyJ${0tOHV$mS@x7S>T$wmkS{%yK_pP@&twY59Cwybs|qnJ8n%aESk-sD$Zw*&kVBJ0|=wf-SP%3=pP+S&w+G>wqBslPxpQi%8Yy`UBvhp3=o6<<OU5s}FOW_`#2+?inQK*^Y(T4IV24<!Sh9&_^h^w4pp%0usjzo4N9;GNwe+worj_WL`7cnozbG3FKBASO~OdwG8WM%4tM`wU<^r?_qe+-4nM>s0i~D%Z(^IYNPvZ~bIqU4)(pe<-VPo|>3%5B@Vp*^p)u)~&V-V9`_ExzOeAX+FcWQX1&-{(2yedQTj<&nT^WXG|0A6z%8jGewn??9~E3P?P+4o!VihP$RQSGl4<`rk~<%P9#ldOAmY*%c-51Nv1rO)P;Ie{m?^Xr=ZCj{JSM^f#RTMOkhcZJ<>Aq0?7lyrl!n^wy57`%h(Zf(Je|QP{gQE=FoU=KBx&|w_y=%L0oC~M4DkowI4P?gk;)+Rf34{%(1fnEuKO?v5#UQ7(W(Rt)`YEB-gVPbWAv~#m3d+3gtM`QZqMe`t!u+;{CwzNcKDOTLA*Yj-odIP#w7E`iJbv*z<CVH`fi<Zq*Xo1KM#&S5O{N`%<Qc7n5&x4?Z%0X<FFEX%%c}AyIoZDstQImsD9B%`E7^BjJMF?72e(NtoOr<Y%ttDvXe%`2fb*wg*?FLd(r&_ZHl_XD9OL4-%B~k%~)btZbOG2EPRN=m_$Fcu@&-=kNbb{P{a-r(MVnPgtZK&kaS%bu5>h&71|Zatl+LVy|4VrI^DGZB4|JDvS69WYT{fg8yW|-x;y4qVy^_7~u!iuND&4i8ugKie`-13@8W8pvp;p$>O{2O3pE#5zHc|4-lTo>0p{-x7N#SFf@8<o6?VoTf#Q(;PA<4g#Mp=YgKG;?Tw$kxME+86W1@`9p$#4x%LbgjAvIF1-;I(c>M9@PL}e8z!6lEnEQeR((b-ydskBO5q;#>_gXoD0wEv>h6-9-&V;?e$|16;ftsHSc#KO#m12G=i7gOei^Y2k%6EC@25~#4Gh_R@qZiM&Qv8r$U&+t)uc@Qka(|S^R}$e{1<69sEKeyPQZs2i8yF&MXKXgxW1RrrlAkz$FhNjXnOmkdZk?fY$&<g~PHt`C7Dv0dWG=y0{-_c;J%$fQ$BEIGR}SbQ49wBC0M)OS&DuP$alS*QfEaI_QF7Ii2*!56aKc<mvzNK&&hl-|q@0!7TEjL`8o4kL)MOsyn1+L=A7JQit)iUXebT1)iE<jYv68y9Tr&dz81tThiUgsOPRG#m^FT0t*me?Q-wp0+lpQF2SF*5Pl?1*@{b`!Yg-UVxqnlG@`;n-{X@wp&R#l5(<9A9OcM1MTm|sDY=vO%ouozLio%{TSubE%9J5h=d_zSgMhC0}g{`6hLxR>2D$<0<bsOU<8Uu`^nt5&?tyINjCB7o=<sfZsD#ju#s;En%zeTv(ST0RLNzeHO813)fJRgOD~`Ac~DDEEUY3p`2%6Rrmon0-WL0mu4xZAF|+_fr58DWLECT8a?lq3uZc{=J+@H7Cb#dsQi;ckq+rXZzF8?W#n}gGIr^Hj>b7m;H9cDzWfKb+yW;@s}BWOHAj*#c;N1a%UQueveJK2&jT&<-Rs9O}4d$jC+g^Z!hIW6xN>vngBVQ+l?!*Bwtc>`)41BrX5r-5{Ae{-~U=|T?sB|;~>qOE;mu5pegj`Cc?`JHuCgflIoekv`DDUs3IV4My4ky>$Z-poF1%|h<u0(^Ep1m3)|%=uKi)5vvImT5>s<#-sPQ39<2?_rBGH&a;@I$jC!-|djy-n%_wx+R_7q1?OOa$9-*WtLlsPD9(M)}h>2MzeLT<Iaw%j?4Z+%K@0ik_+%VC$5LADTBn^Fu*eo4r5-V!6qOynpaUvYs0Le%2IUnd{BYS-@C>1YY=?C96-jjfECAwLfmHnY#`T=1#f?)|H;892nZzn*hv@{v_BayHUsXfQnB6*2`cP79X58Av}A6#ILN7oi)O`2JypuWG(9icpeR1?msdL$M43Qv@07{H!oe1J^C@w1%qCfz#X{iii8`fM02=fiCyJZoYW7vm{{7F<S(_KALg5T6z14o%1~qg~_HSG^?Efwo|B-m)tboa#3%8$gYkv0*cj2TST+hwGrA)@(B#5gFFn^LpZexM|?n5uuB*?3YBF)(&nfZcFx-ORtK}zP^B#z(($=um|T77a)3m43~rZ<B7J-ZyMHZaj{`zh(Fpbpx8dVBm&%3=fj<$GdFYtJwh=h%|-GfE>xoCyhg2`6$BR-X`NE-xZ1!iMUSg|HOd_j68_bKoeOn1(H;GLeh$)(<8fS009TqbNz5!^6)mI$z{VnXWw-y)0otTHXY)+E%Y;&Pj{Gv9n`0vrq$J=~N$w0p&G?L59cwm}LUfmLoY1g@zh-3{{_Cv6z5-aZiANRyWtZ)gwFB%O)<nz()^jsK>Z{X4DnF_<@`D<FjPE0TJrUDOpmWwH^O>+kS^qs%glx?guj2l1+A7Oxt6cU9Tyccd>mQP~p72})yu9BfO2McyT!7hmSq847qg^@uxJbEEA_MDH2fada0Ep@@H*KudiMwkk!O>hqzw^8ewL+ZWM&*oxu)ltgN_$xD`{){bfg}VfNeCnEP*T~RO{&<g=vHlYabY7@^A~7sVK76yc1sByT&*p!O7T$PT3H{(LzlMAPg-%fgRJcqjLSm{tsv{#hcF}W6mPgzh{q0K_oY}&;!2=lBF$M#)Gw)SEnp!gnBk3(AD=kD;nI4ncKb=E#iAXu%R@xbyNyo|#mA*D4(H9fgo-%!?Y-LmU?!%<+0>jJJ5LXp*mPEBr~OsTeg4i+8VvHYaOYUUUw3N8XR&T!n<z~reOJ-O92~JJWi@vOz^)*4vJDY+U#4#fI&^K@K8L7td&da}9@|bJW*%`P&HG4~4qadctk!V(-U|Y>mWxotzuhw^)@rfdQ#YBh#{5}%h1mA;elPjlDaAaEU$7^PgKc^m_0L&V0)K#|YJ9S`zo;eu?mm_dAaU5<j7i0X#Dnq)Xx2(s8Q-X#)5+RIIM+3BDT)ij?>~eqsuw=_ngc`24+%!~8j;6U%xF`p-R~}LMr&6Gr#6|LjP6v98yd<#f+8VkS$+{rd)SJ(<CIk`!rvc--9ZQ9HS@{R-o3v)VVicLZoilsjTf4SkXkwQ;q7hr@e^!byVYoz|FvW13~at@PsR9#b7R`-W)JAO$4>Ra0YMp6Q-r;xx*IZq<4*fNqF~)Y7eG*|nEl2K&`3j_@)F>c#TUnhByG3z!p9*!-AE>&F0+b+G_nvu$4rlKPK$wE1S*p9S6QSMK<D7$Y%OktOA%2HQ)O3c>VrPJCG0U$r+DTeuv>uAnC${6ZxoKx7wGVEi6a(SUlY_0phHxs=SE-ktDTMoJ`=bOv$EMCA%tV`ik<poK@B|0pa<7NRMVUlk1i&DFjyIM!;l!vR;jjp<ps}udMGsss;VZihb_*;o1&a$3ux_bghf&4tCa$({<||Qf|jl<#cAFtoSvkU6I}dtAAhV9=J(4!eIFVd7O$v+uI=ReU8y)M4)cbS9k-C~nV`BsI6DXqi%G<*Z=prYLbyH!DJ8Yg+U$0Mj(coqN=2-p&`zwGS%M@CvBEY1Hp>N9j-^noQMRll>}XDqex_LnJ>059>|O!tcw7`Kz>-xCqY4H%VoPCC$_xo}x4ZB5j?wE(-@76rBFU|65*J}02!ddNAO`_B0W<+B0T+_%T-CMs=PTFMpB+#0h$RF)E1Z$Fn60(%mB7hqLV8nEZI91H!a=U{foUT?j<xntA%Tb$iOx;Uduplc(p0LPmAhGTsy6RFTTlQ{o_%jwSSH_Yf|hPO>cwebM?=#&4v0f5w~3CU*Fhi>(=y$%?-X@=+-{z8NT*F#{AH(}oV3D04z8LsYLN;edupKL#J-4Q@o*%`gA*x)VbR3+p5S<NfTCo+G8BC=lE+%f%N*aae_tCBV24FVM@L6SQPG1J<%A?7@!%xC+XafV`jx8JN}y1YBqJFPm<<^bD4J!|;=nL!!)G{#hQktS$Wo9yB28JZGIcr`3I+>Q?aZ0I=c-S}EPc1v|CQQiYQLBDGuG~0?5iu6Z>M5i>>1NlcU5n;n7MkEz3oeBv+{4H1Qj1Td#!Oimsu;-W|E9Y=GeWSnTl1@$XG0u2&!LB+9J|>*K@0Gf5izGll?BDgFv>}Sy}Ca@L-V29&{)UB%nAD0Ye6Z0~09Spo!MF@|^@ElUORX%l5CJJn**Z+#cl)Bg|mD>nRg&S-tgDAGBhwGM)YZa;|S*70bIhXn=6I%Z@5b{YoP|S(JaT>|Ohtd;R|^@oPLU>ZO)d+<bPc%51f}wt1yWHL_H>T9v9yU*GZb9kX*W?|H8oN3d~KyD;$a@$msU`&?|g*^(O${%e-TBLT%moTDg3gU0#d*^9?=;X%|mI7t`}W$e>RU#gYA=I2_SZDPHm@$@u@CMa5KX-D^=BYEX!`mKJO@}aXj)vMl3Rtr8`U{ZNgG5EiD&*GKxE4Os9ap@w!C7)_(iNV}=@tZgITJ@@4oom_O)2hzO5=byupo;nXzRQc*YEzcgGdb_7FLkN|-Nw~+er~E%^j2oNsnlwO3(R-zrt->VN?kdnKGS4onM<ix|HYnpuWpr)t0Swr?5`60SIizqK(rMzGu{amC=~ZqD>GL*`&A(U1249h(lnB>skfEV^Y3&znPdr>_(Y$y`J5)jq>Y3p6>ZvP!}qo>?o;@kzZ|`)k|p7hcvhqq$p~}$BEG_Bn7gmOm+vg8AIt}2@&QSgiWA6hhD9X$2ynUU58l}RI3}`TxecgyS9z#FsA~6l6K-svC+e`AdN4WCD7}Nu`|ebCbJz9P*Lsk>dn);{WXsjkFZxyQ{L@4$eRbWld-+|{lB=>CySShCc`X8ML~>5)29|;SERYqQ%W)hQiJZV}Iu*%;;-SGw9B9CKHl$EG2qw$4K@*CN=P6lO`9==4cT40B<!@>bOmq~NK3W6Gj-&y%IoLov+$Id`I+u<wjDv#!Q8<90L4gM%8ioKFXS{{k3}68ajLU!_ee&~}d_ED{Jt{_{9VTHekVIp$v4MAYjvbD~kudNuFipdV1>Cp~=n0~zxI|E3L6JcWB4{4ZkO>D0G=&AjWKRC`m<LAVfi~QRSdsnQA~30h2(UnLfj&$!X&Z6MNIAqD$uzvQ)5T>?-ic!1pm%4L%6Ro$(Op$9E2IHsE*iQjS4Gfg@_{=NOeR}^{e%$tv=EyziFz8iH3Y3GV335lNVwLnTGu+J&FVZ>S66qxJF<nVohAA%u203!tj+%FmwTzM<;&LD(q+j^>F-+Riv9Uh<@WOR-vN(0sC3rax)T6HQ2-bk4i4loc{m!zAQ<Px57fa&luV6;$Rw4BJOnfx2$2A?$S6<%1`0+-n*jLqX<u~fDQ0pcD62p%@16!-#_7;c@BHXPdO?vXyJA?n!xQ{B+I^4a8Ir`YOoHi|w08p=6&5iGw=bO)Xu#^D^uitwn5$v5uh^Q_dm|%2b3%_9H8C@Pd5<kHZP#Mf5y^yS<RC931e%KKC?`ljl>OyHo;(aXP_^NXZM->FKq7bxl$Cr5gpS`UY}G$mTzmnl>7wf`OS|>POC}Qy1xhC)%$l}S#Ry==TSpt4qr*#(%Yd=?V5^?(11V$YT*`VHp8D#V&EgmU^E<=MLTrX8=)ln?gA#rdXZ2S#Lr>f>IgepPlhkR%*5Q9NeDseAQ~lc|rASzj53Gv%rzVePp4X%JC)H-M-~i!w1J^hqo}I&@Bb}xm$FKfR98_D%K?F3~Fp4Nf@9tiAc?ym!+Z?tUu4V6Y=FvE=h#~$)hi*6~Vs4Jyel}S{mx;>cWa*uR(s=zxsQy5;CJN(DU@$Ca(LiJ^*8KfO7?pmCN>EY>9BboSt{$_J(HQ7xD<IWs%DUi0;}hu~Ik+tW=sIaH;SSvJu5pT3uFGy1+4Bg&#)oNo-uRFkO0{*+Vd2Z#kERb6H;1n(s4w!p#_Q}Eked-+hr`MRSPxBIppe659O-7=Ge~}^Ioq&jI|TxuuEJN#ENYqQj%+?yk5zeacu!>f(SDvqg}Qs_?6InYlp8VenH@G4Xc|Gq?h6dCdTn5f+O9zUN<2r2KzBHaENMjekD0PmHXvaJ=O1lg1z2pNzqm?jS**C6QoQY{u=VNmvfyw9tUNLFu~rlZpa-BQuYhOQIlNjqkd04T(N!lnGk`bTM`IHdiJp+!L;R6||B==Z6L<^(fc|&ACSC7u=OV?d8ailTA5GD+6c3T~f=4pko$M!SbLoQ_3qF<uNo_Ia9!jYg3<%=5@_}ma39idsgRFTNi9orNW+%LngIYG~qTir--lk;hwk@P76&P#lBgJiX{a^=RR+rO{3h{kcu^b8}^Qm~bYxMOUKQyKt9A|I>VL?Oi<+fPs{3a7=8x^UhV0>QmGwa69OPhv%mP1Wg(;6;|R@NlYT1>cRp!8a2P>?pYwfrFHC|>rus6DjxZ&mr)9?%(eqc++eT(|UGW_zIS&Ov3C`{6(`x!P8@IGsw1t-%F>h}DC@7@bNkDT=t3l?f**GM2<1*seryP}md)ar}$%;h3zx!#q>sI1ey9Q`eMB>R5}9K}c;VvR}v3LmOc?PCMI$R%}ksrg)S>qy2tlrR0<hV&PPcotf}iSVv$5HF^uzSojuM0)EcW2~=l&RYlNN)j<0Pl!eO0bZPN50=x151=^ot=b`nJbYtm(>ZVgr7Ya{E56blK>K?hOdT|8GKn?%tiH|)(5M7eGzy(YQr6zyj3s+7*5`i+2u>v~csT##5#FETBjC;usV^UE`rsyL}`S)nH0o-EDkSk?jLHeZ$mG1<&s#S;}R2VKn5?n<-rWgIGnX0GwEB_gFoi?lgP(ZS**vY)9#BBNBI8et?7Z6@LY?yWM>E=4@W)JP@Yd3R}RA~GE<}<-Aw8dCBHGVPJnX4-mNkvhHM(ob{zMk`El+TGS7I(j|@$x}Kd9qw&PKp<qtopxs0Z_WIK(1n0L-_ohH50qD+5VDGJtImpRnL~%-xwwLKF1ufxOuyam$j2`be<gb>&U34xam1mkIrKpg2XI0-IkN56ls8mn^MEsTgBk8gUOoY_V}iAaMATGo)wPcpKK;%3(!U7(`pxvV&bL1oRYW`WKv;nM77fOjj1c57RXGhpx3^X41l%EB5j!$X1L4p88IF0m&SdRk{o;~CHDypH!5SVAH!J&#!JjZnxwmc79EfQ8;@TAn_u!s*<OlxuX+?@*60w-8m&){5|#fIfdE!F@PYNW4wOp-?Mj+5{n(d>0&dJPMwC1igU9s0is5&e0*{>?w}D#7pR|DWB={-~DlhXkwU(_6J1UEeDN1o?ZG6~Bhf5!ae}lIP!&NG*oSZhg)+(UqM+SrcYn^CCUsl;noVGQ=-{O61kWG+sP+rtAt{Y-Q;S4o>yUTdIeCS*K6GSQoz7=35L?n&ccpur8ZX?v9HLYnsOGXh*%a&H#xzWPnVM7^oeAq#@5#W-_smv8?75(Uq?A1%*ro5`2s;Jih$%0UPUR#_PH?yc4@y0F!`UMP<oEduUXB_zu=$XF0-VU%Jb4S_NAwO<$H6@ka;>;8UnR763B)c5wX67uug4}?$!};p^|Ek}tT!~|yRV(|#Vy=5M1%1TDH9>OTyR54t_bO$+GICf@@XW<0X+Is4WW7;?Fp2b8+-}CWcZ(SwT4GF>Ev-G4#y6*%!2tLHG@zG_ISEY$pEGbx#_IdiICc33hsbSCYG6L_%(Gb}flRtw4m+P?H2Nm(m6dkO`wf1S=mCf5+5w$IA0!_re)S1gMT5?gmBP#jfr3ongL(;NjfI`torR>_$F!3ot0H1hp;(sYbfN6S9jdR7;|TU~Tv0%T)*21_6>8RM2bZe_W8t-6^;xr8sDvw~zn5_9l9&(|JyGfa$8T5PE2^xU5}5(g&;PvJvTiPgfO4J(!ZDpXv)gkKfjUYWT*mRyTq0B&`!6s>aiM`I*HpLR8C_9Q3=Sh&tJ+ta6)W?ufP$;Tp_&R1=YyLywYi%BBXJ4i4ba7I2Ln>Pz&kXOX|da<YIeRQG45V(BI5J*5M{q8A{@A@m@wuI>}*)pV$IkbZnF#9=I+WU6-Wwk^$}mbeSW0!K2Uxr2`8qHEohA6#AOyVkiu_rYsfOI0T%2RDAY83Bc=)PO%tI>WdJDsa|?sDZTRT?Z};&W*?-0#!L?16K$11kXEM-YsZ(tDss(L14Ju0+Da83yweTJqosL)pM+b%p<YD&=l|hUl42Z-XtnGl{KO_{H=lYUt!u!x|=xojJhEl&8j;B|<qt=S*IKor7)OUdOh6;I31!GVaGQN}3w%9fB-)1^PQ_z$C&iN_IL`Uej0(~Ux*3RtrL2>N+aMY|3Vj<j?7<>Dr%+7p1q{rtw(!+?xlaR+o2DPV>=1x9l5^6C&B12q<xB<HLGUmn2O>6M|&-rgqoi+tE1)?+pPqSH7=jlWPLje(#=76sAHN{O68)}#(KGe8JYn~14Ghmzbv=57$b4DI~PSZ2KCOrv8XMa1zc7=-4@i3TS9b8OOF(L*D{fLz-$Uu)>Ba?<GlYSEm@kdGVoq`Rrsv9fWyN-$>*d%r|=z$UoPmSiBTZ`=}<|s`;9qpmJ5jr>GX}Sc`q3sKC7*Gk7b9h#h7!Gpw1<`y4$1Xa}Uw@>=24;ZaUL&ksfWARM#w;Urfp&KwKgD2{VZU^dkWllRNC3Q!n;4=wJNs06MX;-Afc_=S^kfv~#KlTOPE+<KAj<7;i+dfs<03vuhp=c@=gK3>P<N*I0*u4_=^Vv@T|Ps4)!y6vtz3@<Lt#>kXX?M#<1+b$LTi+h=rDc=c9V$|9w<7@g#kZ(s49z0%V|R18SwnZwxQ#3P1;6P$jaTFZm%le{8Yxg&0_n(<Pi3(^Z_@W#SsZs7>B~1#csT8&B-KkUyvZr3@h0_y|+C>RT!>{1NztSFmrZ9+fznfPiZ8}VMlIo(Hr?(+@u8AlZ}}N5Wp%_1DnF-3}+~7>2)@aY@kfSd#}x-lQ(BJYi#QS7HizM;y8}hhmfe7+Ku|Cb}j#<k%jzl<H-999!J*r?bz2*01VpWXEFmm366s~uzIx^TAb(=5B&MRo8`uu5XntToMyif*m<F(mt--Odem7W+*`^4#72mE3K8WF^ka=oZUtfn-$Pw)>YNq}?!(cCni{?+n`*5U<j$pwMfkT|n5u=(YK3aP=goihPF5w{8NDW?qi!0Ts7BA2Y&tEl^G{0yowpgOdyJUs-dtVd&H3%C%uQhgJbxjsJ)a4a>P4^P%Z}pxY{@uU^E85_1~t6H4RpzCq+Vdm!R|&Py*k@6il;4;k)^oU80bKI=(js38CN~lT~|lKK<wq9M7V2<JS91X7uDT@=M6-lvPeVZsnw)GzGL#}3srZhbn@cC|2}MuR2jZ8IEBt5v*b25@D-Zu>oA<?qzWX^f&pKCm^T-lVY;OLiUbpfFynJKIUlZEv=a(su`rE4fUjnP0@h+N0lRI#eZ4=~+CDZ0e*Pzqb;|{xfaRlL;o2;!EV|5ca}jVy_>7umsDPy^kGX{OFjKZ5fPXcq!;^0Ow|}QLc8|t6?8<<7a})(kmck>uk>4B%xEZi`sCIKBz@8O0-%^jDSS#s7m6N&JyYyMzM*9u3q0NA=otV>q#)ggt_|U>2esUqhNZ~nnQ@mtNJ-|Dmzi^%lc9c{yH8lRq3uP#0y9R<JitwYBh53hC2ndcAY_?>w#~a%x;xN<hhI{<yb73*dYHI;LUaAX)p6Y`EYgQtliB4;mnk&qXJu$)lIGJjX5JAN;5B~~6eSrAN@o-gCp(kik(65ge_WQPTBzuWrFqrTsHaIQA0xYTJnlNHr@<3dAzWk~AHr18Vx!~kelS|qN?|hSB@fI&7Vx1Ta(F)C}F=V|cXSd2|e!YIdPq*yUHD=L>Tn2Fkkyj~+#mmJJ@8JIL-2%h)EIk!#39-}8pS2!pbK=F-b%grtum`E;(6<I}K!psdTPbQ-W{7d=vm>^L8=fCb_i@K_3FW$j=jzy96Z0)p79)a;{oHfn@$otGdCR5zN_P-dz$(864EZfUlpQ-P$&}2ny~|=BL*>R0KDtk=6%d=>P-ZZp=i(P^0B>hEh1K-e%)z@k*&h(1`wLbnuyUhFqlW*PFeBP8_&KpTjAd3&gGKt~wmSrdEg3?|>_v)+s%5Fr&*YIjt=Ni!hLcC|4nRAO$MqNez!He3#Z`GlAvL?lHct<Mt2KW3yltxmXLH!ozkMTTYZyw+71SvtkJMSi<rQnVvAMS5EmGr{+k~BlXee;pF?C}UacqXfOt;f0Nk#=On^b^p>Hv0hrR{Zr#mGD4E;Ddd8~;gu4>>jvcq_iE{?E3Y`mYQ^>AP~rvV?nY!V0Ebsp+rY%@dX@x=T^+t}eufcpR`RsCaqAhrbe<GF{S|U?&&iHYiW_-UUJ*cWIbTApKbfDLQYg1ze=jcIye$ZtiEBygC<LwsW~KMnX7^qtnfQ<N4*rvYdlcjtCaxm??io-zMcV<aXF3a}JgqP3l6>NQ^Uib2&=UACl&E9o?1X1X9Dt@;S0YX@0GOR)u$nc!C*ZQszmjJrj`<)KcO!Dx|Il#@%x`OgG>?l2K+s=%0tcv@vqBF&J6jv;OJ{KMY%-8Ak*azn=jJCBhU&*doM*f0h<9q`~GkOOPbAN`NgqGL4^}QAYea7Ket#0zXMrhpRBU1a_P}4GNUUxHiMXS_WxG@@E}&kUDnFjr92j4I?;yApp9rB!q7TFg{}Z6fsC)H{iYAEdz*2?1>*0U{msdG|PeCp{!2VQf_G<w3U{EJ#X!LMVs7uIoV^eV=Ub$A|qYi)2sG#v-U;;3gUU;sdm0jNR)E;y-&-jI%0J&$<tYr?4QqRhl!6iaqrS;7kGwO+&Dr2G%!bbN^%wM%N!B=-H{eVMAa$AMPcdI2B7ue__YmDNUzY`b9sx!O*VhUMBUp8ViJg_wjg8V)U;Z%Oi-RN2BnZpb=HF?8)#dO5W$F#+ok*q%BhI(CJyJRB$*wR)MbIZOMn^)$fOV^m&g{rX`mb7OcU{&w=~71ZD9DF6BDLw%4=J}>CuRtj@B+Dom?sHbz1ZhQ|3o!9c4QTI73bJg5G?ilaLS4`j~A|F9L6n!L7pIt8fX(x9u!AK2-yE;u)hty@h8}{{N_{w3kK+%b%X8(XKPgUe^R{@jr`K$@-!3OUTU$;&LG~KoTlA8jmgROre*>zhPM03q2arU$XKH;x$kwP8UDbS$%LA7qzmr!7X-C;%Q}1mI0P}1^S&0hEWK;o18>QJ#RjuoPc7qB~>;!XO~EqzTM#1tvsC<Y}i8@RTEgEjCFwhE|D$3)l)aQWld-RNM3*tM?D${@n_#iI=xA28F#^#X$nOVO;R6C&q+=k43+H&L~>U&cuTVYQLD)3`6r{1Oa))kYlLPRKd6Ixhz{V=YT|W%kb=$$$Vh^XG4HvKRdOeW6FxgxGKeiU_^8^#2#BS@)JH<C(eE;>UJbR-(O`DQNSW43$tCrRsp?J|W|DN)L&$@U5n-+_N~mX)+|M4Qm7ApVenP1_P{y;^57Ek<3@wga$-@efkWy4iFpR00fb|(;+Uaq^mpGm7n(5PtM`i_PP!Q`38LyrLdOZQswrtmv2!2!pMM1HhI|A>ixyV)&`wl92&V6t#)GLe1_Y+|m&@y~Tj7abs1U`~19fi^bPF1u7wVs}dox*p9zZtHVj)yzB5EOTU4S24ZXA1;8PH3UK9mon$fy3&h!)5^&+sMY8jqPT8w*gkYIEsr%pC^U~;$Z7{Ukc2~%O(C;CQ*bsqsZt;qKO?C3}CkK^|gkO8BV9FPMMM%>l)`EZhJE$6UWB_$~!>Xl_yuiK>iA-b^;>ZV3143G6wDf^&fCCG0FzxDrMs~BbfeAgq~g<#Z%=`?|7QQP9CG<cmURn?e<6YK&@dFv7P}e74Tmd;2#8w23*-9C^s|nE|vqu1B%%qoW2CuPZejg(+%Tddj2qO9Z_)~QM5+yNIk~qI?*5Tay_wuA+}gaoBIIMzDx1BD<K7`DqLb^gX?IL_AT0Kvss)jPW5^L#JTi4OhD+0EXe5FytJVQOfMQ-HzK4;Gr%6PM+gLlc)R)$Ec(~H?jX<k{KVOQ+2u7)8?|E2C}=Z>9-ITCEHwRc3k}zbBw(2P)DE?;iij0_=3yvW_dBg);72t0rh=^}ri!XfZhtrIs43M8RV8gB=0y?p3$t*#ZQhs2@T6x#8;sh|PVP5?`EgRKaK&7-MB4cGvC1gSMHhf(F|0?{GG$R~2AB*0Oe7RSl`_Yeq4k6!PJ(uYl?aM*d-p*XQiOCL?0!U)0_nz*sKtKR@DJQjUmCphO=bEiiz)M*7+zUzdD}F{NzA@>TNozC0t}c%-?o3za2uDdiU|$Cdf0D<u6rq2s=UWW_N*hVuP*|bSIIcVTh^vxK-D58TgIM!?eT1b9c2sVWG=O~`5r=VMfQXqt*9GlEr6>rV!*Snn>}6%?{vTU{i_qri;e~x?)z+2eHEW!47~^cdNjf7q>Tguzt;=uLCwY({zzMlIq1HhCC5C64{V5CkpjPaF!Qtl&jLe?Crug$BuGSv5|DKX#9(j;>E1;R51Km~wFW3j6Hw9ZO6cg8#<z#<SRtkGaj*5A)bmvor`YWh_By%}i!75OhX(|39RkTBEOgixOBy*FxB`1ji}kCv-^a$_Ty)$SmtlopK+dqy3p<vvnOyU~7xARmxdS6y+3VC=U+g2L7q)WZsMQntaHQ<wPa}`h)#L&$*sAY1W?6q^CGh5IXvtom)P;SNbYIe*z}xHjak~?cpXhO07LJB&82q>e;NA(iY*~l+e=15N%iU@Z1WFrSoWvH#G?t_HSDd47%n1x4CRNtp-Rp2-2kUqU+g#>Z$VpgqhdNPM|En~guVVpdHsMk5YRf+6sV0r~A96*kaT22pI)zK^y@2gS9qpBvt#G<T#}W7*=SdIBQvrdPM5!auVw-hPJ}j|wRsQG`&2)^b&0Om_6ij}2&VLKWc2Z(<7NCOA>a^`<sAKcxK(!ujh~1R8W@&0<Io*QQhwv8bmLhkVrJ=h2ajDo$#mqOvNdU&rXopuCRC6G>P@Af+>`kE9csIoBq0fsGQDxn9ka=+=seqOPT5?ZPHS~OBlBP)Q-h(V^41B#ZmJK?rIK!98fB}?|E!B%VoUgWG#Ybch=IO%-i{obP#YV2>q?X=?2OGM4b2hL1)A>Pr@tgw~=;t`HGH+h88?mNMT117W>eOfF1SAf)N&HWSk)08!FjP%_F0qpf70~XNN2{EG2#^DJLI4MCPZ&@pH1G%<1>v_UiPO+i4!T{Q4Ti~bn%v00?HbUlY3PF0Nz_PN1J{>gcD2*9ci3g@#xr?Cav>y|b2HL)FdxCKcj9teff3L~0|0n0uc~RCD$gfR{<fdrNbr0SLJVpdwrtxss&k&x-+Fzh>w!2M9d5a_TjobKfW#Nm);ws?z)jJ9!Zi&Ol7f4C-iZ0hMv9pf(aHuBp?${42&h?lhH!U0p$XH}Zbd$1e7#|zAXj*kbb%>dL_?^-Zf|*=s@&44RpSsAIjqrBqB@R|xvEpythDH+kjhHluwn8yHt_=p>2)TX-G|K7QVX_v2H<4bSd(W=rIv{tp@&qAUwb}!f{lSD*j#Q(iTOA<rZ>$c(i`^iK#_!!N+f0)P5ak4Hc;e~u43(Q?ii*E(YgE#lqDl<`imo=?2ny<SAqqL6?quGDarg~XMZ5{I7fHu&n_d$l<Www5$#JhE(lZyTP{SKK3In=Ww+^E#!9(H^DUD~+U5Aq3B0BG5OHc9t(xzSD>9&9tZhL{5F@njSAwgw0>~a6=#6^~u;FOO==!c7(Y(K9H;>5nj>MuMz1AW%QF*bp5ZA5ru-n$2)dfSajMM<sFo>p@MFZ(8Lpk0lM;>NM(;X4`R&+?RD0<tcV?ZXL-hmv2B(FA}?mF#>7Bk>=*dl~7CS{l7#BB|ch90s27sARxr&p*9>?69=4jrkGMuTJ%Jb;yyK?k$XK{Ay!MU{F-%MY^nB2TEal+!K<G>(v4OA;^)#%<RflBot%S>XKwJr(sV0g9GI+tK;baCFCMt-WxfV|l`}E7wdhw{5Bo67^iM59V@E>z?;<p*#kQ7&B>&)w7Wy6^^><4B7zS;CN8CQ<2R8f^*?8pGE?9(_R3mNhj>NJaA~QpC=|-2YbQedN2BFc_T|E@yU2Piiw6_k1nU`_RHl+`T+txqM{9VF(Lw;L?X<LkX0(qdu!$T&g@SB(gofiv;67MY)i7{3NXCLsw?afD--gNYfASo>~4<`KN<=qsmbu8&`6Smt()mOM~h+D{;Mq?3ivS8aAOSb%dG||;D~F%v#8l&IINfGJt3?DHQLVsS~;lRU#N^Be9-rxe5*S7+SpK^#-OXwVD_=OjIFwon3!=%_A(pn06`(vK|ekJpjjqlPIzAq$*ghbL0E*<2{w4(RpOzxf%O-d6$cupKo@A+qUneGl%6a_J{TQZ#A{RlYf^h*5x$Uo$W$#Q!1F{4iklZHl2;-^Cs=W5J2(KXyn4agIKz?qa`;Nen`ZEvoPv7%t1o~B7cTpR3tyREqWnm>=h3ZmcL_Jy<lhCDqBtZn_K@YO!b@svWhW2#3`6jH1hnw2XDX(?D`Io9jL|7|4nA01=C!)+DoRxj4K#ufe0}JP>NUrEfZWYQKa4{}GM<+3s+!$^dd?PV7VVFG=D{#{^HQk3GuF|q3-EBEI9<d~I|Q*};%}%~hh#&yC8gmBMSL#1(Il?1IXsa3Rccc6VhZxG(@9Ij96N_-Dv~R*X?BK%>37A{Feh$n<`fx48BqrGkO?J7lR1A)rafNR@CAbk?Z5|&YRf~+1Q0V2+M!p4eWNWl1Z{DM|6lW@YjcNBCJ+)?in9QO`nHcbhaTzDfz<#9l4Zoe8I+CPkrpEb;^-|?w#w@1YmOj8UM)clH$51Vd2`^8$BoAVb9-h7WC*t*_KdXqr?+5{{ybyJX+g&Y>2b&OF3KPMvCLix{hh_bPKg7+Lw)cOACD4JHI(}v>JHaQT{oywz##r`0OXwYEoh0g&bI)#L=Iq&L#~=7t@Kz<%=@t)r*hMauo0LMxyRBgq!I;v$M+joo%l;{>v~gEgPtdn8Fm)`Xp!M>OapAC*(5R*GUMbpl2HXy5(*q~!-O{m8vE;vno%83km(0ir0m=lg@UMU>2l&~H@<y*JJyF`PeSIx;M`!BGU1rRMlA>7_^n%cI1)iDIy_>&5A%6k6T7zRQ&CMF^wxQF$SA_<JPFr9L2J6%%ovS>NU=Vnrn)aV_ehe5#3_KdiD5}8AG3%CaVSI9t%iGj8T$!Qpeg-z0$+94qqu`Kc~>vZdJVrilAYG7YG$Eyvu;1tqZOt}9gi*%a>;U_!62*Zc=Fw1I=c!|1eD34s&;)s61ao!g=L_uU%cAFwE;=Oq}$5JT4edlLsNK)omV!*!xAn#rfDK(qpcBXY0c{<dK%Ko#b9div$ifQJ}Y9}$_sNl`i;z!5I*Mi=5Wf;9piCh#btSIgLM}X2+Ll<g&dCE&^b&Njg`~-M||r*D8~?AMf8XwZ~^~Mo4hH!OSwfR#mTs9H><iM^h4R8`DNn_!R{wZy@yRNSc|k(Geb|+qvv`M+x9INr2ohxR>QbztcV=}9GR)>0qJ4mQH3Io$qa-l!+iOtd^gaZ@_(Cne=+esvvMuR)MZ^XmHqlpq@Ai(c~!+OR<)G;4;yh+xRz5?oA7KdMhJt$_anuZF~C~CxLr^^aOO{$X8j}91z1;CsV=>%IW=GNv;|_{O?p%EF#Wy~RSesy*<6mym-SgXQ_5=cjlMIFUvuh;vicA)=z*!p8mt=+Sc4)y^z96+&<0y-y4zUhJz16__Y&w?|8#X__(;>00{b2){?SMh>b}b##O#Kll6PUdv6E5%+m{@UqPExU0{#v*JChzl`l+UgOl`5dB&BsZ02nM84`Ut+CeVA<wgd>ta)6k4>n(lqm(Dk<tl2WRof(|Nv(M=R$sjI_EFW^bmph6eZz$pN4@CgT%r!yfMmhp}L8^+G0EDa6g{YilSZu<PT3&AOqZ$1)ZG&75Ms!6Qsc!VUdVU_r$E<THP-+QVUE$TBECAQSc<w1@#|rb#g!uJaC3gbB@lgkXBz8o(uRcm@B_j6;pnO>R?)ItDM??JdY?}4jtof4~Q=7GXAN-iapc#19OlBvENn;Lfgfr9?$5$rP^|}&URZlh0eeI6XH<6kit!h<^x|!ChYS@pe(ANws_mEUyngaP>QLd>JOD({kI!+36k_nN1N>jDu^($jw5qQ*p)72@R>45;b)75h=v7>9d!%{a&t(LC!ZaPvNWj_8hi8<$2e6!G6zsySB<1k+zc&=klMm3F*8Mh+eh#QR}hy?%VZA8KsC5rHV>lRk%ON9g!ZU{$^Vq#iec1xzw^)Tb~lADj)atSC$nxKr}WB^+6I5q_1=sN?kBD^Mt?7vPJe+h%3u`3w!RYx=&oC1sZU(x9fFd^k)RT;E*8AIqRs7DI=|Cp4#fg<caLS@D!bQl;cHe5D!$<pD0Odo45k0x!n>}SHp82&1QH;zYqd3S(p3Tj<{u9hV)Nqny-P^IQVOq=L1Q9_~2k3qx=1|koD(sQ>l1OrNH{aU`%0IuZ%Y2|Cck^(^i`nqAG^uaSH%AK(Iz=P#oQ+s+r94`NTN%b=IT0pX-C2ij8)H|OAJoYN8D7-e<^3ECUviN}_@TKhe7mcG;9{LzIG(Ii2KeqQ$02nmZW^uGQ<p4;+^#EwEMLR}8^u-X4l61fffdKM3H<Qe?7)(6>M9@4Y9>(gFLu(A*hz)1oRxqu)G>?n`>o!FBE}iRc1)2&jn^TUCHxE6T6Yc#dO<jKWa!CdAEiOO=r;gMqtYAQZf>qbGu{XO^HEyaN)3L>(6Bag-ScsZW0M=;FaLvv5qoNOs_=o?j1LU?u*5e-~QBC*(%>=z8u>~_gvZtd8q8HAU>Q|FZ*d`G(F$;~h;D8?C*0RAI!a$+nM5P(nJuj`wU+-^7Kl->Aex45Po$VG(yg}R$B>6R3uHG?IO+vWyEeiS^ndVu=A2YF^a?272@l5ssJ?m=rwaGKvd<dD2q1je8Gg8$X(aw^-LB`{}q|IKV1(=ZgNF_76R_`<~*Hq30hR@T;mK97y>>wNXNEm!47iV*~Urb;IvV9y;Yy%b;m<9sM9Zs`-Ds<prh5iDoC)HX;8Z#HyuGzeTHM!jhN3|OH8+4C&b$Bjk&<M@Xvl$wjnMql(@$-KS=OO>^(6Xo6NeHN+xWO5m8cYXA#eGe3+G+N-zPn{SPb#K>NOA3=;hqLfRBQ#-8<Svu#NpPM<bp?r@EWNc>zt`CAXt`Gg1=r77;F4$Uu`I;5mYsa{f-Dt4BUBDMP+TD;U7@(?b$_#E54;we7kQtbCStJ<vWI8t=>y8GZVC9Hn%OovW_<+CtxF1Ki*Pr##(N;%1Q%t98RC5%m^pVs-XhU-N91{NNd9|Gcc<+<~L8PUNT!c==UhSPlq{Z2QON|B@%q{V#i1p9rv79RBgZ`QjC{YWFe1ELr>b}9%KJE)5KuG!F60G7RHgpxa2h2f|)1FNaWIuoqJIwIBt+v);FhrlzXV7EWP~$=nT)oY#nt>mO07CqWrrh;i*bbSTu8yL(y5W0j8XNhBI1EmQvZ82Zfcq{^khSGvf$v8?mmh9HcLe{Kt+)BEVBQT33PiI{=mWAto~8Y7=6@4*g5oNq8;Kh^y-NP!a;5PH{UVv>iDM^4=RG1CP?(-GMR!)}Sa$SgskNuWb?k<==Gfu+$FVjo%WyEwEnwyJCW`BBPL&dg=uKGvz1i%N5ae$qb#x=N|#x#hBc98soS@kyvb?2HZa&J82_*aWsT-x&V=?eo4O|$NC-q9^iKUJ$4($17yVvuk+$Gs5f6pO5OE{@((c{lihC6P;9#Uz~M)ZU%CIGP@`&2u*PKDL_(O)Z>7smLg}s}V98Z;MZ6x~+>Uv**2=lJGy6SWj=NbuifK?%;JG4uz?=jwbFmYP`qVM`kRW;zGycAsswRCQpp5jj2Qw3q0UGEb!)dJ%{0ag(lsp?hAWhUZ0Bj)ahky}0qcpEX!8-si8tgageyjbe4VfaeWZDLVF2*G^&u5~;lba7B64|{|n%rFKzn>L=AV7Jm0gwTh0r|hZDIAin7{?oiVYsR)?D@2hrkXJPESag!?hL$b8UMu|J*P81cO%YXR=EpFx#)|mF@*5pVvZK?y)AM>tt%!Hc+w8`>lyo7q94S1)I{|&;e1W|4EjY<7fOP`81^8SCGi^8F!oF1jtOtVgzg8QIUz=Jgb|~FcrHebqTs_2lL{3mP>>Kk%AryW+vrNIl!0)dfVjx_7a+PTD1m?q859(}TS61C_0};zi<%^h7m33#f4m>)T+SNxtm~p|#nyY2Hcj&qHR?h&QR{f2AG@M6d<3%#35K-<yDo;BsHg&GN{UD%nk2?KXUvk<kfh2ghhGK2;f-g)238eGMWxb{N>u5l9+SMl_>nlyDMw#y{j%s)Vx=#9RXl@O(;oJG&J~}<Ou2v|<AxIxQ6rjg=;-$=O-xK!kL<ar##8sh`H{3TtSK;STIUOcSk@1Vuqb6$bVZEzi!;{wx*GB-eYv6o#t$b9>gp+aS%YGG_^33}*t~o54!E_1g4wFZ4ixRO;s^*!JV-qD04TTQ{#+`l%BaY=veDw@&d4Ha7VJw8Im&oK>B{+PdXJT{C+~?r`@ODHGxJTziRipn@)}(OnHs%X9~D2zy@lM?SY6RZFFx|IeP=|Qex{_`(^phokDpaSk;V#r1D~BPdbze!Y`-5G`NNOZb8qxnKjz4VPN7;K^nN3Uq8w{&raKhrqwO89V^^0)-1GS^F*#niV!kN0?|1zE=V8;&?MU-`x~nNMHX-(uZSA=~7dEpw%>@YDsLTdea!XCVv0|9rZA)mT5YpM=T&dv7vTz0r45#u@PEMA)B%*}G%jj>6<9~Zo_?}yXsZn!2x{_vD^))nHY|RphPAgvV!<fz89SJ-1xczouizR|B9PVYE*7@mv?S?N56f<S=a3{(m4HBHa*fNP={9@Bf^&*G<MH!^*BI|6nrp3%B^q;NK(?!%e!wc4|zRcQJYBU;^q{6SMFt3C&DwBQ_#|}Z*qJS(zB6(=mhWokWGe(Y$@G%r-l~zfk3Yqf8S4B=El_D%=k^&(J;w+L9DHv5w8YB2BjaUPjKny~Xzo!2h8@`yU&W4G5YiZv)sr$6Bni9HWDk!KKugj-CB(v4|NC=YG`B}YIT5WanB@4}dFW=E<!hW6bJzpKElGLryWyARK_>=BV)V6OsmA<9&Vd@y`|JAizHXY`D+}&S+!sQHh?Uwc2b4OtxIGf&$WMCd!Y$pIRlHnGpG*Vl;btVhKz;Gb%C+OQmHN<Wu{f*eQUd$m3lCUeWd);yB9%)wAS(b%iTBF9JCmALb8j-j1<AtB13)8n#NMlEjT&0+M8VA!9Mb(L=_}m=|Q<iI^takX-W;P9TG>3&T)-PF>HC;TSn`ol+DoE5UCc{!ME~JZfTEi*D8cvgx2i?##ON^cI1p~x$Miz!f!_Zu?Gc!E8{h890o))7^27b*nvpS4vPV+#Rv0#C*fZqdo74j&Nr%{l*SIWJ}VY!o{9)&3!K~Hfml9R=4<aIxH;-f8}tu(5T^j!S-fNTVb_kH4dW2`UrBeQO1c9Sf7-4tr*;jI|4Bb?55<sR-(Kc|zzFtNZqTuDix;48h#-iKKV4Ge_ffd(9ug=`UFI@Jo`5qE%jAE0UiL8)`^6XAh2fWd|PPlP!y2N@MALVbuCK_O>=`#?Yu^Md=3O%Mb@JdOaC!eChzCld3qKTwZwy$ay80grg*;}Gr=+~>h|V9<djk!(0%0p$Y_8hnC>?XM1fY|zlq{JFs+gLb+;1&@v38@Cg>+l#&~ky2slx<vmm!!_1{Zr?4YAYme&L)}wTx=P&S4U5Dc7?!KfuOV(?-phv0==p~{cRHU!c_Q>V|8O7~ks1u8eWZ;MSY?bv$a8HS3M9+vy^OfnQ%@OlMCWX)#MK`^C?%MdS;cz}9YHB?sf-npFY{|?=zvl}!ZU>ePX#P6Qs+7svUNT`>zsWl1X~3dL?A&0lEE8AQIg7Sv9PS}=Gf4%1gC-hx;9;HmE~{-*VlzDW@6$`4_&&g_dvr$Q`+Fuq7kUqLUy{X&-CNnxNi^86U?PLwO+52Qq7kUdd8Kka%Ct-#(Xf(w~p)5Y5LNM-2wHH5}<&gzPm@=S7<)=-<%czh^C@Ke4q%RfB*~#;PJYl!C`8#R7pQ#e9c>@|9f6(^>~)}s1&&AITJw<0K-54Bq9-sBl2)K8jL~|&GUW~qK6ZW4MvOOl&~~KL>Q=;0g%kV000aC00IEAEM;ZnFW&9vpq(of!!|XPcTlqmTBC#Ix<6iw6^ZolM_2j#(o6%e6)w{*^7swC=>+p3pNxU(;rM>-G(vnIza0WYidjM(@lf>o_Cvl`9sR{=Uc^kNVaG98llEE~=RM4B2&I;_3R@UUCq_RSL6VVLi>K|N_7&usAeUkbVXiaOxHAfZnJvR)&5iPT+g|%=`B2D+NlU)oXAP?51ptnhrs}MIs5JP#(EkA|0#k}$he|dt<NnvYu?r*np30Gqfh{>u74`fyVMfdBN(Ui5rT_lpeX9{>HSjchO$3i4IPOfn6?rA#QU@rGZE?%(iXd>Y!aI|QN=oK%;8~pzdBA0d;^a6n0JPg+)&n8(Y<u;|Z68DX$>6fKVl;7HYVRM%daVhGl~S&0@H(bOH)$&jQR2g4MQpsS>r!zFMip&oS%Wt^?YF{DTw$@9Lb~0m8KCr?b4U)9x|P=V@za>f)W|50N<#g>AG-cojG$@{@=swpy~=*zZaKQ}X|h|d0RW5s5uo=_!USyCo?5XRb$kV|=X78Pf+g(=bMo(^SsP~Sxa1Wr96@@?i7L+@u6%P7({Pm%=1=0C@^K``f_YxxD$O|-L8iM-9XEgWXxuKcHeds_#ESBDk)owQWfB;b3F;w+lF}Y@zep<^)rkvmH@Y=QuNdyXEH?I_9?A8<Udi$svVa4jq$3Slh<dKfVhCS!!?1euoe@E|SVg4)%+KBZQ&yNb<v7aK^&~LZpdw_+RjdFiSMOlw;bwQ>HN7W{7*uBI(G0D@14$sBnh*%L5hmUfd5(9>1M_#?fi)aCK}#pID~>(4M(>!CK*9b1hr;nu`WCBJ!bi|t#%}x&S*-6EKPqA>a65<bxvnPUqgw@(oUaiQxBZAN#`FQ|!h9eTNx`U|Sip&g3QaOQ8<-XDfNDK<XOtuj(e;O;kX1}Uwq+5tNLs?wU@R(5w{BRv)!$<&&_~Oo<mxQv#H%vt4bXTVulG*awP+2bp$|mXgoWJw@&Ji}eFA%yNNBK#{0t>dIGt~XwW!07sSVpQQ<{V;@p000_J85z%XJggQZ^ubp3=4QY}xhO*GR+7cn-)&Ym?4=aYJ{(IL~1Qo-I6904ZO((UN|-NQh#SCN?b+2HmT2QShVj435)}A>~RE{2I2(;9Uf^HJCT}LI{btR>`fKB?bzhhwKIkB9$sZ3BU?kq>&yIDCY@n!Zs0(N@iOKbtvaoZ$ZiOUj27;(5QLj+P#c`P3DPc;OmTP^7I4E@#**nLtg6!-4y$tZ=nz`nYoxP`lpTL2)y$xta-a84d}<tI!?!-(@vy2=FKvx5q20DRBY%Ln@+dpI-NV%AvZ+^&)4$for@OSE^~eXBkOl&mJG^5Du9}z_)*cM8)(8ot3-Af=OWTe0PQ~%lSb9>Wb|K73-igwasecp3HQF@$#<=+7EbEqVjE1We|jjrt9o5Z@E*aWkti^|wI>X9v>5U7!=bfkr!YnsRUnb0nNi1nL9uLA?gVzQt)G}{h9zVKw@PjCW|~E{nLlxHzN5`o5>izJuS#P?Ymyw_KRJ#IBNnkTEVy-T!8Sf=Do?Age#Fh*&#<%6a{91wcuV=}xr(WI5B7NgFdN3;?D=dMc0<CT1YSEE4`5Cm=gj(1ws(g^bsDum8$$@!JkS)<qunN~Jo37Q(%P59cd!~DdMITh83few$iLl;!0U1r4ZmI<m)+B84eQiod&^R4a$?!3p%*#?8r|%w7c^(_AaRM<Yxp*j@0MV_ryI4u{2Z;#50McI-(M#PYa@j0no@?XpX9x=h?bE)%UsIV3PGFLNke(0G1p3KPiX2WgVb0-sgMG5k*)6alw68S>yuLFna6#g%KDoeFys2V=H3!%Jh`)k)`sH;ctD(zFR}!94%2Q912FE;9uv%!o&z~R*Fujt4-yO1gX0J)s%;fexHOk1VmC2Ui^`%=hBLP79I+8^KWxxVYP4~J{_`5y)t;{bXJiu2X`6U4PM}-v=W6>FF$jsuGqJSPZc*EXare4s(g@wjubccm!z4)&|5Paw?&?MdOHqACz^9^PW4rGX-H!4jZ+spJ1(jAXjH|ArRu*yw$SRbkn*f$f1Psu6tFh*HK%c!?N%=?Bkl*q~a;Z};+Dl#x!Hu+_w`E36<kr102*hd39pxb&`%f|nrl1N6KVnQ@i`@cR&7;nDuhDW41rp>VlBY^sGO#;XvXtu4b>T91*zdgD**bIxngxQ<<;c59d?L}@38sbv*#6NBc_e{>uY69V+OSJ_O|x-F?A0B(v&xJ3U$53=XQj$$a8Q^pShV!p%Z$dcwQj9dOiIz*k5F6*Z0>%H=bWWd^^Q1<uc@#e$>qOouf-T_pB{W^^SVL4(u67Sz$hiuuUAwSH+0L6c_fYKtZpnuw-<_4vTm<aAHzC{<}vYyOt18VV9=oNA`zHg6Q0aEX^6BO^$$%Wg^cGzLDnWP#$_A9^bF&i5Pi^$21ry%w&+_i=OYBQLh@Ggg|sQqGeb5{d^+bU@|>j~2}Vx(S<vcYO1w2n1b+<P1+)J!Uf0OFRC;kF^{;{(AI4v69HSOff+mBIgPm>rNG%jG)_-zT?4`MeG8rPo#izOvzWUUxIMSlT>?`)l2OXz!DV!y;m2PZDOzE}|PZs!uk`dD?c?H&HiOsS*O=zw~cMC7t4?!r&p(KuAbXpyoqg@ae*T`@4OkfW$n}zbFepl=Vh-7xmA&C>a$R6<yj!px-+7~WAvvJEAOP?NSL?)(Hejc(H4sW;5=ySX-<&4z7Pi%H>L!L~`s`u^)M(a30?;U5@xRcgESY=QD__}nm{9&-eZXtHS9tj{7RF3pzbk~`@VV7X$f+a#8aD<Chr{31zb;-1WGz{VZi0$DWHI)PVQ2R0UzTCguc_-ct#@?&!z-wpZA~jO@V1>&Jh%n_~kRCP#d!FikPU`=H48_Wr5S#S30Njv7J#pb{4Lj>qBL>H^^xbt}e~97hfj>%%xR37PJZQGRj9^%OWO7r17RwETwqiz+<hh@zAK{Xq1;v8ImMIC&dy{|py!MiRiSf3Q{7dIJd7UMR3J`9+fAD?Y(&dqk38I0YDxI)e$jwfIz;;e+uC%1>And6=pP7t+q-t6$lC|Bz=?4KNwmXBD(Bu4x2hcC0UcyXv&od0I=`;Z$g_1Jq^lT9dF*_HGd)B6jC`6<p0zhM5O^fU0f{-%%fFX8?eSp+IvCW2HHtL$)Pem(hQ#KfM=MTA+v?kWhuu(gCWiG51Q4`%D;p`9!p?8kFO%yK{@_+7$&_XIbyQmx@i)bz5YhtvD$+y%ZXp=!RGuUNaq+e-dh4YU?_ThcjxD#u=Q)P6ARO8$oH3Vu(xQ&=4$5mk4MW{rNHMTlzr1eOUM<0xLe(WF!lGx(RpvYX&wp1_7A_8p)(q+p|`62qKzZ5QRqbGf(cG9B#taIH!8GR8@8L^efzEo`{99D?dThk{HlvW=iKTy@Cc#NGb0)57h91aR9lj)p;pQYv5OdtE<C`)jDhMas5h{k><Sd&MrwE8R`ucxQg>iNjVOpr6YTMkFsb%WY>GD1_XliC#V)`L<0WOsqq>wF@k5LTz&aKr*fCtiErHF$ZhHsXZ`LRFT_l5W*_ppOBlCM-Gxi55sAam=P7K`g7H@sMglkpSDIQ60w~C`)EnMw+Q&1do%fCIT-(`<4dIrT3nr-W$d3nKMGmP#%FR<=C7(N@G<+oSUdOewnC3?mip`Nith~2~jMV1Tlq1#ZI^JY>0o#T*4z5tk&*hoK25I%Si?#3JiWG6qq}mXSe^l@x8MkPqQwr-|_URs;a=!wJ8TFS1hWQpDrewhe*1)pWF_D?R?8X8Eek2Ljb#)XH$P=ORocUGr7!lBQ%al-8n>D0QnzKee>UohEFZISe}FI8-0=5o#o{VHOUrFv$bt+7xOE-PCW@Dh!G^YF%X!`C^Ba&hdYh5(DWcg))pS7Wj*a>QKQ)!NFb5a#NAbSV;WQY{SJP?p6VcKp03-NMf-WDFE;v{#J|FZju_G|UJ<fohGa4Qoo@U{wxoweVpF`~<PhU$K=+)N@2C3<<5PBcpW(#(Y4;_julOYE`7*g4nDC11h=!WGUQDP`VX07)JJ&GFdZZ%ClBQ<=xB~Rk@)R3&w&lY?pg<wa{|Fyw3<{)*c|t}vG`9J2SMc+>GIf<k6*mpZ<rw0$naOlv$Y2RqiE5yRT3*O$SR<Hy_1yzi-8DZSVPs3qa{a51U#AR%aOb0q(t>I`0lP_W`;G_DcQ68G%6%E(gz5ZFioO90{;sq763E<?AzDaPb44E|WR`dvaik{F2eq}(j=AmiR@S;_T<fDlG5&|fakYjsbTJ|a_dQnFLseMx5}r1{8x--{9d9ZvXZ<6mE53T!pqz6XKWxfv5Ifa(!)qA80U@IJ`yPGDt7REMYp5jeNiNH#pdjdOxBACVhrB!;cSD=O&5}lbd{irmuqP|i3WhP$uks0O)%dlGWQ!yUe3E4Dh_GVQGh=3j6q}X#uo3(K#__>4a4iE8;~70^oipV+*z3WB=@6{Jz|Gw9u+Of_fB<Jdw<g1@xTroza-GDHvWOW9yLo}zvzo`_)pT2FDTr1Ufd<PY9Nv3dNJrS6Jo}E9t)fsV8--`bCJpVjDb9)?NwyY{frxKfjEE5giLKIM8gTV**!9bf^6C^SVrvOz@ZT+0y{M!mCRMgMn8yv=V8XIryD+RWy$EMAaV5kXNCp$|SYZnd!hyDc&(09ipxfB9$h-WiIW507GPVs>>T1{h+IcoD;b%$XyEB)0Iep?30{v@ws1;Rbr#I^9TM$hlnQvG<Z-p-X10m;Ss+(taA(}cI;`-I9hY~SIsk3MzXiCHyZzh1p*CK*B3p!6>NyxlImiNgbz|y=kO(M9D6;gDW_$zUU(R70>@Idk+_LSip&WZ$2VZ=6YK$OJ8h`M^?B8o2tK9l2PLF}$+)f5=O*>Z{bl1?VftOFWidaR0FF5hG=89ieq0_wG}pp2|0`A6v&`@ER$mBHSQDj=zu7vk*J!a<3ol(6<!IQ6(209!F7<xN!VxX<)#OePsRW`d3ktr%Ua3l0_CSnoh?4;VueKbj*1I7@m(Jl4Td$VY&rDA_yw5=u@PM@FCmY1thwMr>|qZHh<*WWfu*fb97@KaI5{Z=Z=Oi(W+9`BVA%sQ`kLDxK{j@8$Z!44@!exdYM}ggZNN{rf+d-@0<Zh40BES!p(dlI~SHZkX(4TZ}c?{RH`h=lJ1m;uw6YGC`nwfFCHj8P&V8dVynY<W^JBwxGAkoIG6?qhk*#uo%-eaS2fG6s)^7=9?%_>-|!Ib_9~FH+Zi+47qs=&WAl3#iK0T|4BAlzEdTmWy2}1cGq+2LVyjIc-HCS8n=q6os-hr)S=t&YJu+&5WN2buSe1>Jk?WL4>4B<dRIKLM18pQ;Ctl;m*{BwekfASLK%%yd*7B#_b&%8;R%!Yzq8r8&=?=*2pFU_H=JszGG5sB4gmw)*%P!5w7k2&BgUHE-#Y(Y?OC`?=w}q<w&=57C~=0(k&<?N6w^&ifoiU~8wELVX%*ubD<sp`VbBWx!K{IvBnWFcC~CW|lPPU~2ZrUBN0O~TGszi#L2GSP+CGHNo8blL&jk5~6{ijrl(t>MXv40=Sc2sDbpVE+!~?1>t-=qsot*2!+Sm>3NTmgd$kwG1Z<J{lxYz4{mJKTM;<0^eZwP*xDKUD1P;P7sLc{U+ssdcBS?<h$A#hw+={Wf1y=!htiOuq-Qk?53K)KQRUPaKP{sh-!#1Aw_f){vi(aAK=ov`V4e5z<T6v7)~^YKt<I6BY_=%JBj4(j=Fp7gwQ@1?eFhL9Bk$9S-2b628a5lNOS;{N*!V2cnr!MMG(u`p3IWfB5M6ZqP%L*)FyP9@8b#7$TH+rv@t>R{Qj%uc=L-0SJ!vz!beskJ#pwB?m7zSNCAnj}$B`jB&1y8s1+sS`wsWt+R#Zsc-bZH&58zie_34<QA;DvCz@YGGmR%SI<?RW4y7;cNz_LDXF>dak-7B{C}W822B!9=?k66UDdQ9-jTLG8*3PzsNYKBGk%E{=iC3bYKIhE-W_zLE}G?M9W~Z&=^3-=KR_y1In#c2IT>1$#%UW;u2c%yZq6wymh#i5~vs12_b0z=GggD1xRJZT6Q>RVE<+>^bwl>oo3Fy1XeYvp*q0V7$uXK4ofP4JyDPaO&~(tZ9>8&U>z)VvEQZwC7h4AX6!}ReCFfj!27xhaEbPk-XUcR&w&;E6e?g5xfKzv0-4F`_$D?AL5CKoc^a(j>B33IF{E~8hnAgr=|s0kc1%lrH_jF8u^1x``_UzQI;yum98mrfIT<?leci2mKp(HOLa|>eNg(CV0XuJ`O}Lpti$W~Hyg)><0?LzBK4*uBH|*pAs_dXz(;0%ws<q_H=jtZ6hMpD68=qV`QJ@^vj^r+7A~QQuR=Q$Wmk&_**3w}17}Y~LH3SYQaq7NK*+0R~_2JylTa^|4mv6mi+{Yn@PO?T2l>-%w<+6?Tl}?IDQjycV<pAN(@*{#^ZuJ7(7k9V&RM5Z&85u;vzW$4|?3&INe!&YkW;hUOWQ#1UvzkZtHXa#Y#<M)o%mdY8+gw$5S=OYjU%YEMhH}lq`S}$8g?rh0E;-QHYW7gf=ZEzsbM+L%3jP(%<HsF)A~r<}41b8ZR00d{Boa|birH;b^Eur~t>1uD?K-VaZ>qLydphuMU0U4M85->(vl+IsHA|o>IPn?^`@snMNEo82gYKW3EVC!=b+`wO3~-H=r{vTTVK&6nvNNc&^<fbx1q>B%>APGg1#EyOL*55LuVaL|`Wh+@jAHoGS&7y-i{C4nJkXKHeB|l4Aun(tM$zWhP2dh5R9h)^OEE%~%m0o_zPpkTs8GalEd)1dE|A>T239a?ftBMZ5533~Bb?=#M8<P$vxcJnP#DvoHE&N3kX0{eYp(Gn!7N^soQMiTx-S4ZL7{UPQ_*pE7Qb<V!|M-NRT2aiet>xi5WJX9;H<Fu3%k!YT+?Ad9dR!z*+C135T998xAMY6WV)1!35KPs@39;oddr7KDjF%mfy~K6YjMs~*25qU(bQ4=s^$f#=jUr7m2lqJ<d!d%Sii2syW9A`s*F$?aX!L?DvJU@`L)Eo=x%iW+JvVKuJv`m%FQb5AcvU)YFmMLaGuNRkkg|~>ju)E;Y&K=*w+v(vmFT+F0r+||IWEVO?M{-`oyCbXTnOJF;jfjXa}rTNr)N+$+BV?g~J*F36;>40cIeehxyn<K2x295@wUb%N(^eH0I}d_3by1Z?sl(D7i65o=vTM#vF-qI5P8NF6OAiB8!Fv=P1kgJaCRWlh@+gHgpz5M(*}tzZ6g*j@7}&b>kdOO+t<b&?-cf(2&AW*zb}t(0{vqO$uWEVO9Tw7B`aFoT(A;@2B3HhIA>q8M{bSpWW0?(Rcvx=DJJfWK;ycI2DwcdyXd?AQUmMK4gf8nl|J>SBI&*LXnQ^cI+Vu(mtX<RRk;I!mVKv4D>{7`<~r|$6+}bI&2s(oq?(@GENGFQEW1AeWxoHWClz{Y1LBCXR)`9yYp9=zEB7NN4<`}m>xlYf#qSowo(6NvS9M2{v+*&Y_ghM!d)U@JBM@KpWm6fl_d{MW=>(6JdDVMm+|~7ZsH#&z_R<YoFb-Gs#fTAbUlS7<ofpvP{xY0`_Wh>*fpBLC0b70zw>PC7P;muoUWMy+8CcPf(Wc&X+J45wB!cMi!f^p7AgbG!vl!B(AD_aVDcz>M7kSn7oXcu6j@W<r4_Q~nm1u(Ty<pv+_kQZvxa~uQ1d?C>s6M}l~10m0YlppkGR&gW!B;R?VcCN%-%{X92@RaQQaOWD&F|rLz&A)p*DJLtAe9zwu$TEp_Q4Q>;L?$Ni48yqM%AN81n>Esn-Q1?a>qM6EML&n&?N@&XYf|ZyTDijVhdREdpqwhAjSfPLXTpZt+*yt1vTjO+?uI%#>9RPEdwCw2!@mYBWdQ=#~7sX)paw3H?iAqcnaW?^$BA5E02v<7TWd_^YVL7pe2?B_eU0^GRs?N9qUH^jXD14-IbJUoanb=NAvj>BmEtV@2>?ib}5mC2<G<`voq3x#1Ah-%Q=cxA!;8hVk0Aru=iX1;|q=x+to-kEkVm?|~bkC5e77HT!JC+R^B+6e}mm?3VN%amPwCRtYET5G#^!)xx=P)=a&GIng*G74<YMvR6nTjy;Iped2;h<hv`CHU>z7YA9z%O*%Uy3?5KW@To$cl|w|US7k6dyY&r9c~P3!bC{3Z>?UrBf}ncOQ*~c<@Q*hHxA%{Llejd3L^*&P%fjiGgH-Z4#jJjaVys0l{7ymNaBQ%KT7|5GD*k>e6WQ&7G=iPI0p~+;M>l!+VAkG!snjMl!r65F>3^ZQ0>1<;N7%#Xf=#W%K~1nYO(BUg4*(rj2f7qU!e*di-kHms+qL(3pdJ~b=9;?Lxk#R;WbXSLWGF+<Ajnu9RGwCz35XP>uYJvQtn+8E5vDu^z^DZH#z;WxmDt(IGu!D&6Dr~8NLz48Szu{o8GVp_=7={BV6o|H2PRi2dWWHCf*b_yWD1dqxsJFSCcW|Sor3}&0J<4uXraVwu42G@ZAKSIj5edA_Aq8Mx~?NYmGd_mQr>JOp9Hd-jHttCMt4NPn^EGpx*0uETqB`mMz;d`W#!|2wHf87o6#APkQP`1TInsyBFuW?Z?4g3+a-#})Af=NjaKY4qbszY(N#7yI`03M`me%qzoLk=^xrS=pibk)f8Odr>8co*^nEbH6RvVZk@-`%0PurPkldA2;<~RVv`hxGCQ>Ui#-E{*L9CR3m2<Z4ka$|<Zev++A$x5RC0&_Xp47ycij386uOdl&j+#V@&^0uQNa%f-tbvt8Op8-yyNeX(7C88x$>T|!iR8o?*tm!EFkk2qEnMI%8W04vMs(UyHcP+OzxaB@aH-bo&b*aXaS?+Sbrl{=xLQ834OxXGzJA>{qNoo0ImcTS&N{1;9<VamAbFT1e+5}VzAVUa0FLZa&<qsymh%I)u!(oB@=Bkh=xooRq1?=Kr98w|RXzd7U_>V{a`9`DKzOJ5&7rX@YJh$h4uX*#-iAC$$dVnrlik%+I~hqzxcfXPRNI>hppdUYMj;4izaXTOW`7=U;k;L?O@HwzP`$8JQ+i#hx*NEkML`3Y*$9?DD>V)}0VGLtI;-ePBTAX|{jA5G4~sWsTFnl2o~J%;IPr-|3zXK7WxziEX;kPqYek1`Q4?L}w`rtwh;`KAu%mG1%D_(|zCIBltAsPGhyH?)zJq<<xoY6x)IYsAjgF({kw%J(XNAda3#asKg3h#^o;*vDQv}&wWLlk-C^P~j+0hOH8d&_m5=h=@j!Q9RfCX}n@3P_0DIu!4SD`Jr4<}$L_lIWQv0-TfGAG}mFiJ|24<`JAB_!)SgwAo6azty|NK$ykfs1al_{L-bJP%!ptX=T);jE)N^fVVtEvg@EX`>dA?A$#-5ZGMBY1qWJtVI_xY^`!owo!s)NXeN+>R*CPG@yMpCyc2>3M;_R3`4|!EmS4CY0LX$+9M`|0Ou{T)DzUkY99<9z9-aaJr<mCN<hIsq-t`+?7MAbp<tY|VR%|}ufJ~&wS*?V%fuIoMWud^(9)-F^)mNg)_@=j>m%JB{0EbC_J0y{90X2cNplTM3-oZxvW8cm0|t|v8KpOlNWMDmOJ}jj68wsv#NQR_6dhgYfOU$Jwd^M*DH~6!1m1AQ5}^*3Y7oMf;;iC{?#meuU<*|ofY}^`zc@ps4LYL7%xd6~%ds7BtXh*RwNHXiatZZ*DKa$M6Y~H>h74ot9D84-M8QY&|1L}Kb#-yLkxzb$M0Ub>JQE2q^1y&VuaLP4AUw<2&OHWX9F)L3GzqJnD>Vn>0A4Z!CW`>FX~86U!#hXD^?*$P#rT3@w6IH9qdLWRAIMr)+=;!o=m9Ja_J-Pd&%kxu4b*)O3SFIvwsObzPk}RHFf@N^0wmyR_h+|b{=4CF_0K4NW$LT%GU<n%TLUgUP^{K+lY@ax%|m?|Hm*J0NU0{U?Q#1C$|^Q=cz-jbtDl7Kk_|8e9Zf0M8F!u51TkyBGZaYlWK?2FpO{277%ez<ZH${lN<udPCIFZLEqHxg1wg|SsCVBPSLMeV-WH0z@|U{bL5GNh;@&eHH0{((2hr4_A^@ndZK?uGDP5NX{<?8$9YM4-%^%ciP%)F~`#cb~+-Ikb5Tu@Wa1+G%!(apwS4ea9-8^N60>`nF4h^{!8#i7+6M;6{I`bG0+$Mq-qBA0?XS)XxQFIDd+oxqC!$(E@9L`1j%w>9|?$;QC>8%ELlbGB=E*13%<yZ3@{h_5`S<=Z*0Y_ce>_@5P;d)K{&*RN#-PNcQ@*KX}@vnd55@01BWOD^HEE>dvj!|`2S%t^Dxqyyk*w}(<57DbH{`*|b-eZCF`tj}=h+2R{VXOR<>rsp^?o@AT*;{B*dI7JsI?{)dmbgzyJL*mWGmxkM^D2xb$%sFK*cIe_;sdJS5U-)k6(*WOjPjm>i5;la8-hVcPkBc8P6a<NNu*Zkh3+S~M?I4aB^_Z~9w<QyC1%KNP$Nsw`mUPg1=Ix}o^cc&j}43tdV|-iqZiK4ldvwF$!H~-<XWVyKAzpHQUJ0Dn?6Prh{po*h;HH85jmmAvV~?Jn->o!;UT#fQZ?rPwu){TJZId)9iLiB_4gXX<_G0JIH5<yaw`8Ecdsz8M1<G9{Y?ZlxTJ_7dHH3;oZcY2dxO}uO9tK<&592#I-s*|!B)P}O)jp%<7AXtKtQhqpB)Iny3`S{JLC0LatMZVykwBGS<A@+cjX8j)g7cQsW(pv5S9OP@#AWylwM;5U5B^`!Rp1<Z{z0D<c6~Dv2{b2CDbNN(t|-*+D`pti3F#^p^7ow$L`rbI^$~Gu6{+(x5gv*@-7eA)o)f+3~nZ_IxN&A-d+YaVDFiYoAbTIu_-L2yQVuPi31{u*DQ>%I6attB#75*cjJfZfPQb_V4IqKG7Fr^sLc@&2j6_csjWMV56HWugp4I>fhu?E9whq4B&mD5H%8AG-AYgWFhO|C9z#X}*C#pw`Z}EGky@^y08=cJ7snHI6tW>h`nHRl>mfcQS_tI3www^lzFjmA?_|1w*5O&S7FHn}VzHfJr~2dPtF7+WcO&uH;I6_ef>!;Wz@}?9*x1l)&9lA&R)-`BVx7@Kg9IP?Fzlh<Rx_F{$wQvgUy`INcJa{Uen_Hqz;jA`jz_krvTpA?b_8M2;iF}O>*0OGj-Fq)SLGLMnPW(F<x^RAQ6^@$8^Vp^HK0SaH<riZ+jP_0+N};Je8cWd`&017`K;WnM-=#NeW$B4=ZZx_YFh@eZ6hn&!Fv{Q3>x%)U)YEJuT!@_*pzKQ=||KZpvd#gCr9Rw6D{vL6^*&m&0Bm<SPV{N`Q7^zLr7hex$6{lae<V}{gT{Hj%(^OJ(TK6$dzWmV0NFZIP*jT1?SF0t)s$=)x?CYWFe!}zm5&CnHs;kiz8IFSQ#lZt%{ReY+Jnk24bs~;Vi*NH!2!cMDF)5<?>doAgoQaNnr2<YcW)j0<^qBw(38Ne7OD&aSO}8*7Z!s<00)TT<7s@sCh-9gF&<Y#-?7{GRM^Dh%{UF=Rd;v<McQz5i%w`j@v+%OXeqAh7}=NNBsd%BF>96oc;x^`GV+?n6U)Xs4x!dnbGaLgzisMp}T|%Twe+{<jBsYB7liSGnavN%|pGyHF7*z*5DgMGniU*lQe{kWFe+Q#0~WOoU9$^<3#54HZx#YZU}Jm!g|lsSWWucA-;lM&J3fG36%fLmyO9pH>K>u;lN8agf^I6^Ijf9Czb-8ks*Bo(~AT_aRewrtQ{?iZ%EI~8Y&Ij==pNU7m6s~@iR2lB4k8{(U(Lu^%X6u{H7|@dxJ-UK)E&xD(7^pZ`3>TCd?chJk-+=e$BGxvJym!c4Ut1orOGSEj$s|_NY<hhb%n$aOq5;SKgtM7g|wsHqJgCi>K|SsY4cyK~@dAmL8h1zfmNGmfud&vWjM?7h5b^kv-zF`1<Afo(Hp#Tx3;D#LwNMWKU90-ykn!PBCpYy-cAs8*Ydo(GktAz$tFpSnu)*sQ6&HGE9E)J;nmYX8k0_sMJ|X(CKGnvEd#Yw@UiDxD`}X*~rx1n)Jf0EAYScD=m-is|gTD*C!0lWxI?YX^d7n|DeuFc*ut1M&~<dicX!702VrpCiC~l>>Nhk$(4CJpEm(t<k8v3#_n*~lH%+=7FqZ3n{W3OsS9{;yS927aqPx!_k}a)Nk9?yv_(NL$()Lc0vVrh_HdaIG>FxnW87I91G(fgpEd}JWuMwsGj5i>mPpmrdK0B?PkeNEpJ3uM1Y0Gi*9jQGYQRXYGO{cth3p{X@Wh?6w&za@jFhv3T2K*-3GV=Dh`B`YSKV)o<OfOeik?J}%qV|YJCw|?PrG4u5ULb_in9Jzp)gPc&1i-&{J0ll&ZmZc<B7^M+&S_Wb!>oa?Bu%zP(EhMD+OZ57^gA5x3T_T3-c6f3xiZsQ*-tVl%nxBc_7<sY1vjRr^S-q)I$8CX%tNno+<r2V<u|RLFmXuLsl)YF+kM#25Y*>OT)|VTAI6%FSUJ8(WxZJ!Kil}-%uRxy^do`{o1sY4KG|~b0cL9yG9{+gTsz4NY$VUJGc4~R1#y{C<h6tRPD;$g~uQQTS+cyO8>&jy2<#oI^ik%9~QJr9dMyS<(5EwrX$PrSNM6hPF|6&on|a@UChMaq}f<CRB1R(Z?GpkcNQ7<{ZHh(%r@4;9}p=h)ot*me0wG(k_=3;l$#n)^N<I-<2}4rywfL^QhDNAf*MEY0%8UD*ES_4k(;<{j-*OBRN%0`oJOr{rkRkwy$u?q$Up`>+^4Y#p4*$6IM5mZ1+uyGPf<mSP0WGSWcg5nzQ<#tFjx%j*O`rz`|Z9aW<hFvT>g>0@d{gOWG6G9n0nudofzm<ynD897{wWt8E>j16!w6I<TzTKtql!Gok_0WsI%Y(2V2idM-qZgtb81irkFJSDKWl%a`)#Lk@Gyh00BR2^RvM#<G4J?g12z7_Zs6I9sv1@qb?Q{*$T-%p<;kwt-*M9-4lKF@%d@s@zD`2=~~kIfe%6K5{rN$jsP3++n=6PK8O&2E%akBerPm(Ac?u=bVmx)1mDas!1(is`J9%|&ROb?adm@A^F?Bt#UT1>_Ayt&#3!%|Az?Frxm2@`3$)9}Les5?eewlZ89!)Y>N-zP%Lt2sdpT)mH|+PuK5##>flBCP!a3FLR0Jhh6Ek?eg?~RLxU9wLw?{ec!jbmluRVyR<pZSi^-H%5+KZ}>SyEWa7Pb?Jw>Hofw)s=y95$jrNi(z7>e6B3M|fx(2pp1F)VAEk5Tvt&hoBf^g#aMqKghdfIiMS~;_Dg01l!r$GugpqM<gowp<EK@4O@HX<k{Tm!QHF382VjM=ACAA#+!%~rS$5h-`#EiaZVe*A=ETuaeW_1Lyoe;JF5tv!<_?bs`Wd@x;ChxnLk_Hqj?$RB}TRwa-*<su*O3~bqnyHEsx^|*ucuV#i}ppP#JBq9j3T!WD@kZajD}*3xElkFIvn2427U$8g9tsmt%A#4J?T6z_JGBJstQ|&>e6*y2AuEOmBl+-x@F0{E!)NgTPl@ey{mytu;@4J+bq4IEwIZO4vn}!h0;k?69chGL|$dAREAk_(D;A5;$B}2!s)5Ig~5oPuB;KGCzy_mPo2KgReqFd}zJHk*IKqIb$Fdy*6_oK)DwIMi#gKtX(3c?zdy`0qL>nI5l3~6=-^-o9qdPs%Y9^sQ7BMSTz_Lr@;neflm3RPD@4q$|(^q>b*xzmuCH8FrS^7K$NX616W)>`xs7mevecJ=h(Od;5C>19c?a8J$7&@xvt%TBV_uReBIbrQ6-063VJI%oeel+XSWyiVo@z2mwBliueLS@<ft}6mfX^TF!tOa)5-mWEP!F(r6=eDZ2>T+n$dgMc^~WUAusPD3EZE%Q=C}rkkJb;!?Yt(!H}}&PGt#*`8VsA<O;-0J`$u)b{=bTiuQm~hqEsrC=HQvaynf)NeuTTp!?<+R%roEooB?iMpRwrvWfj-*W4t^)*7dD8>1l@KJ`LL2LdsIY{B`d^>LCb#4V*j(|*P99@ee%Z?lNy&7OatLRLbD6<s}99(hg7qgP%fQd|a<;*zA4UQdu{vdyp6R1@PKlbXUcVV0`L$$AI()v4@OAZBJImLSy%>p_8PBesbxld{{~98wEHles8s_hHIiZ8Z!W_ljn~GzY2jkIK7+-I$<S)deO2Y|%m*<M$W|)eVIBPtOqSf-4=I1bUd1C2)-V%L7ked0YpR&grSTl0dHh6wK`GKn{lymz$l?hM}Tna}wIS>ov93L#^RoqEQ$nz!*y5ir{<ZGIRc05GIS-sV^F|Ys5&P_|@}KD3gt35!t7Ox6E2KOorfqwoLyOx=HBb#)L{W@iFm`2|$Xi8zO!HxTDD~WK{>;k^Y5DBWYY5N4ZLX4`L;3SiQ*@drdmI_MR<(v4t`08K%q83Dpp;-XzB|=X=paT9byn6{a^UN3~5#ZYG?yJ$xb(a=MCqw$6W5QBpKC$#gbW0dao~R6BGDQbLb0z`rwxt~Ax!F~Es%2H`O_-DofsNtyOJFF-uFYiv{JSomtta@`0}+Ggryb*Ou0h#P-3o69Gt+-7!@Br0>XgSwf$choj^c;<(_dx&!l&$rFK8R_|Wqkd3Cke`(lqfMIGpN;#5Br0;C?v_IJZYnWSlAehxJw@5hw^mY=wg|Xv$!=kb(5bvzf&!+fkVcCcC4VFdY-w+HRN}qNbRaVh!;{3;_CuXgbX=pwC}s7N=j)&11%WJQ;q2qRt@T}oK*Qf%PAwE|zlnWsJh>XoU2vfa4METl2j`rM-0}kw5-}a|>r@u9sEoii!yYg*?=_|dQt|0!zbk*R+I^Tpc?l@v8J!7aXfPThiKlp9a_41&qMo55b_&1Yxg5#~<pAt!ftB*<DL0IzLqI>OV8PG8lEX){IAwRX4ezpsN^>v#F8A$Itu_buk|WB+XbcN=_CwGgisjd`nVv}#Yj?{{x*5%_(b!Z622G)3P~mXh@5ww1k4^?w-K+AXm<qI1<ZtF{B>j3V^O06$47$(2H;F-8eou+lKrKJQeZK?(TUbsLWa=pb&IN3Sr`f>Hy0y;1r$CZT#hB@5dq1%kK5F*z;uA){ej;<Xec}-X>Arq6RpoUKO3}YNP(_b92rpRRGol|S69?9G<h)2l>vivtWFma1M{v+~37;*Hv!a43TU)RDEfDZ3jQzVvY!T~`<=}=UJ<XlE8SZcrSw9uJguJQf>$D>ak<P@Y{TJn|*bTM7Wz=JG{L*zD=pPc1CEtsgi!fG~h?`W(f#c*>dDl~s)qp}JzNs8#y3DBhT8G9j($@olmb?y1d)JfF;ByQ<qIWGQY!aB7;WaBMyh1}!$bKV`J9*WJy7?oVXuDT0kiPiNv!`+No*s@5qHh5d0uTO3rfPP+s3S$-ykwYOhN-Lf!eq45KpBW6f+LNWo=$wH&4_P&7tP@0XR6a`2{`3_LJeeTlb;LY&q5-iy^t7|pb?U-DqXN51y$up3!QQRJ0Gz47oMJDdIuciegl2wA|;|<9Ze8Az-B4)0*hgWNzcw;(N3@cyi`a%pn;+ubdauC+DxzTOGLCQoN2tplTW-N-}K+u!YRl2=Zx?9XP_$XE&IQ^T9pu;lMW-S=wgfdB6tA>XLx)A|4t6?Dt3^LBarYfWnR2#OT_Qr3ZE;&t(*ZEJpJ?V!xURy8YK3Rkl0(Egisfk*bs5jO4*3ZD=*sm6jWbK3$SEcP@-r@i2Xu>F407Rg%{f+f>&z=r~LPFeI0j5_>Op3b6dA-`FhvtlYWVW!!y}kf-qkLdZs~+6vB<ViP0xod>tenQ0RP(Q%+d`$XLqO!7tV+DMgTYVTtC?K6q1-M?%s@80;~nIz&z|rmXh<fj9?ToPYs@=@798v3NV2Wi<`Cv!@E!tJ8TIg$N)8r__gLne?3Y@9lUTbnjrHR)qx=#=_ee_L85c;o|y{eB^c{k&3{9F_O!K83+kG?_`NWQ?w%jdFMx$TFD<E=TW*`eG80o7iQ>*Ws{jc1X1uoQS9smA8>uRfxEnC6|c|hek5O~932=PJMO7yU6j~yb|C7U1;**}kQTis6d2MisA{U*jvzXe8}IoM64+1SWMAIlLN5c*59Hcb%|AAl@9A=oa7s~U?YX)XL#X$`oTzW^?Oem=-@XENV$GR?+fvT>YZNYEPoZgq?_h&4IwiQH<cuO_G?a<l2|REI#=Ejgxxj>YqT<jl(*2b#3l;LuTZNZuP_g$#WXg8EWsAl<%HfIsOXubu0*4@Vks(<yW{ijxYmWA<!|axofCgykN;i-qiV~ZE)TI)wrl)E(6^L0~&?b9^&FhkHzlts6qR`XuFB~LUbL#9z%xA(A$qY#1PJdMR4TO?O-gYF-^3MK2|6wf)KS80;V_={^)ay*jbQ7r3X$Ow2_}{<njKlG2FDhrkn~J*(m~G4ZL{K>Tfi+v8`k<5+%Hfc2CR!^faM<~p7wIctc1nQQhepNl-My+GYP(NKikDI~*K_9pL031Hcf&D-wR=*Ra*ZIsTJG9uttc~$vGTiNipuu?PtZo!K6tOf1?*Vg+44l>hKEULGzh5+`@CH*M8wWyf?$~4;$h!bywFjpFre)DWSDfkIG=0UNk_2Y$HK>!MwHDHOJV#9@mqNByXP^>4P$pV9$cYlRFHo6CQYcxYAL~dnVJ)|ahWwc-GQL!Dl4f4)XV_s%N(C0T%L)rdBEGPTVN(xx7~Xsf#sbCYLg0EQx2mZ?P`2I9Zt^mMi4wzREmZ7z@q7mTbj*Ub0fHyceS|+jY{DnLvbSC_|;YOFnWr3Q_|a?a0bJq1lC<VKZy=*v+Qns>pVMTQ}WNlw#JY(r&&{URPO96h8{k!pnv@A6{ajS<zF-T<0RrdG8YI%9R$-o`obv)B-G;UqA<##ddXM91ZN3k#`_wrABN*T_{hTN5bIz7bqgB1rTicwkwg_LD6~qdf8wfCB5M|x0dcEzSk1{cYoSU>t@eBs#|}fz(`wi*4SS*f70zvZH^Cf%6VcWsRZ(%UZfNBaLuCk~K@)Bv6+>8AmejC?!UIKw5Q_XvF{=K-N}jor0n3Q^DQP-K*bVtMh~Es^X-0ilaq<ttG8inABXMdp*u!(eQ;s3OemJ~50X8m}oRI5N^4XD7UIjF8yuIL+zg7<{Vu6A#%cU9BK_V5~MyH+z8KsH0Vp={2s-@DYG-zI5A}7ZU<~}in*D+|)yu|GV(V{q_I}K>2A0B!Yf_RLf>~v<Hl<+eKTp=I84H|%IL_{LSCW#MH3UMC%^#}kfUWh|T0tF8?s)d_br5R{3>aTuUCYSnDS%xwz;@B$N1rjBdy&*{q2?Z7CD!Tkwk3$}OJFAg_Zp;N06ppo%a;k@h2BBfs-haYZoaO64g(cSZI!5c1NUZiv9ijM@Z#pv}&<C)4ApAgNV&6#$J-w%&uIO>B?isr{l1-~GH-Oo{H&6<LRV3b1KIr(R@Qt0LUaK&n?K<0zh&n#)wH68itE4QKVF>?7zIbT$cn&Tf!5hze%sRBl^xht-QEnp82>JG(>u%3u@Fke|W8pQ?7`nkC<Q*p*8b%?<%V3+KXb>u-1%^6Jp_`*h3IbatxUi_w9<9!E8}{(`jxaA7b(TJlsh{G%h+$=L3xRpH8&m_aqeX^a8E-8=$n=J2E#%mZ0<v2<)xd9fc+$Ia65Tfs#RvP!sS@W{;8d)I<h}be4GzFj5DMQjv4LzmF%?d7N*rEg*vrU-q;-cHo7#|iBv}56JEWS7B8}O?fAq@JwDQ)#f2`~z#Y=S4yOSL3+H*?)SY$(#TzFYaNoPT%-ht|J;7NV`tu_9#7H2M<=R3-JI>M=L@>`-Z=@1?Xjb8#Pgq5QJNJE?FYI22k75-N(doAhHDt8Me9>*EK?00#<TO|WFOhp|{wBeRL#1KN1i$fyHuJbcGH}s3FW@s!Nq-|QFa?Ez;cGzAqykCZON^@AJ9JN{SYIJiTkq3os^mbirWH9oXCU<yrdrOH*OYA|Is}E!zT#G{hVVI~{Fk+6IdNH!eUF%!ayy=6cyL6f)c#n|j3>oac%)P)bgi25aO}cAO-aE|1>gNxF3ivF=a1y@U=WKTnqe%BB8RqQ7^>=zezHSeV-$+*BOMb+3EN`XuAl*6+2$Jg8Z20ukBU7c@OpYpI>L7bZ1g{|@u@)6}&D33B{e1GY^@-T3{GA~v!o=<oVc0{KA9EcKkZb{yW6R<qK?V8qlgD8zFG>Yw1zv{e*>npW2W+*ZrPiO{mztd8U8<|peU+lCtQ4h?Wv&wVu~{XC=~n#k7RW|{3^$u*tUt$GAKpqJA_W#<j;%8uT(gMlC2Upf9k3I>l{HjY`T3@yLUYGANJ*;El;#|Y;;t-tSdOxL!ESIB!|auu7y?Vy>e-dlfB7<voPbUz3?oc>ImnSQR#{<&=qYY;ROk~3*6#5mp!ppx52r?zqaL3`njN+638--`807p6Urqx2f1{{7zP;^|Y^6Cy(d@?r32K6CM4tIv6`x%r8Ov*`<7CSI9uhVgp;X|0JjqZV4MyV;<KxlVzYpJIp19dA)RdGo8spFvJLP#GZ>sXw>yPjXp+`zhcM^d~T6rPrG|OOtrTQsONUS-aIO3MBKzM<71&SiO4<FzHoH{D{MQDm5-w(=|Ej~V29WcqGaQ=--?;qZPb_IC8u<z$Z_Oj|^_a>k21#C!C?KiLAs+Siw=ldxb^MFqVv0xy5ygPDE8hw8BKcTnuN?QMq3>B7#<sldG!vBkH*pQwT%h#(*yf-d=V<=kU$R;`k6uGtnI6ldZkk{bQc{vuF8q#*iNX;IjpsX8xDi;o7FiqEf2B~8`N{63auTgKj)F?19bD|nsWJc)%>G`7F3KG!R+LQ`|Ro*=PP3}<>9w6zApYul-k0MlR>#iA!O=0!fpOa9P@M)g1%~O1mj+EWW8+HbJ+k{nPkSdwISkWRbQcCgfeoJAj3n_~t0hVzUBH|Er-lZ!Qc+#``L3VgkE0`McUMvm2GO!IlR_d~TawcmTVog~GBpwd30yL6xkqzUbGL3Qo*j@;qJP41Dp_pKD4e0H@NsB54x?Y(xLT`m64^s<p;_(DF0j4gQH2{~|{QrkJ62vI4@#>pmo*lX(#Vo>`-2#_#i}r!x)c<#f{sAJ9-MzWMtvZrj{r^+x5CV(<jsS`P&T6@hV9!=E5`pqmlWB7F5Eia9q_?>0Lt=Pv?jQHvPKrQWorJZ!uO_ceaJsyfC*&<(-%Bl*@5UiW9-Bi_1;$-AQuImpHmy{<oE~PZ<-QfdNiM}Vcd3a}dQ4LM(t%7JrPsevHv2Zh`=W4%uoG@5;~3?~pHaIrIFNAIwiX<qvb}F`6EI2#HkTB45gH}Qe=F6D;u!uHtuw?Vn%UShJ)4_^vPUGD+)MJqJ$!9upO3pdl=sV-U5jl7#?G{nYJl9GCeptd1ZNNxuG(o_A)R6`ex_8;74bD>;`8Q&GCi|Cd_pYjW3k|Yh3?5l81Z#zUQO25Rc_3xzw=Z3I1ajZo1xUojBo2l))SK{{nl&c*<?>!;VueIhcVr^QcTG94*2_DGNR4d=G~r!h0iHaT)w`c*P{15r`z$pAIAmJ>xgW-T4icmfA`-_%d3paF|M`l+Fk#>M@pfH_01fIFZK=!>5}T)(f0Muu4?kqt~&1gSpowL4IBWefDf5^232bHpi2Ei%H)-t=0=`oLf`b6qBq5PLF`vB0t5k^YD9qxsCTRsMv`LNppamxU5S+HyzSqd`4y%&#q@>n{A}v*hOBq>t!Y%}?O|;%NG%M!^~-hFuNr4g<o@6KoC>xfu9unm-_T}Ss|`obF`vFKwJo9!zMaNKINq|>POHVxxYcaE{dxS6<JFm~z_{?B_gz6RRKH$wJe;i#j<~3VyT)oj0dpV#3=D?^rSi#SG*|+}fZhkxpb8dC(nRNwBcz15F^miV0SE*DkN^Y#KkvKAj`W5tieZoEue7WaeolX%E@h_cOCnO)Fgq|DlT-Ov7EI?_#ycNxhn`P@`W!&&+TuBYp$yWmB04s>%Td7ZZw#)~E#%)vc&u>ff|5@!he)+N=Wl@#7m>%(uf$_p5aV*Bw3-q71pYG(M`(*WSaV=zP>v9#ifMw;F2~!7S*|I=3kedz%U!2-P8~s4qV5JZHchKF<orkml@vrJV}2Hc5z>5zm3k;X?_`c5+5+~1C=gPo3AAN7%qOJ--o3rJ^q?cI7(SOJraT-Hd?Ku5yLOJc`@a$hORdIfMmQ54EQflRg$VzFC9kKwE(dRW1;A#Mpw?&9cDh2iXNaZDflOIZ2C(bIn}6SQwFv+nklV}3;M$W^56<O#Ok?b&t9Fr#H&Dk(f3|C#n$S$oVoeNm#LH?1>T8!Ja9fDlF*c_eFL}!v|J@tW^kv1HvK$xhOV3F>2jOaV-a*~9s2X~_4!l+tikG$jYyl8OF0%_bR32|Lb5CLFVvY-XXD|!a&*ws*AI5~i<6RVZ1nd^AhP9t2%YtlwkTzEPVRWK+Jj!u;=d7u5nZ;l&|4)0pponvKNk`Zh=x+R%dif-_Y5EgLEZ@5(Ci=V;Ie^5nOQ^@+xiU^K?q_ySpa8@|U@@$SK$==nK48U!%v#`nY!wdTgE&RFDWqenPI(kc%g!hxbhEK9q-JWsgp0(+c6=tilaUW$M7@v3ME_7WdhT$9bq2PeeJnxNXigibt?bH9nP4BI8p9*W#0$9e6uSe=k5gNLGgg<yubE0f`l_%DL=VXU-^Y5uMEF(bfb`*&*rL%}`@bWMy8!AgM={bX%T`k%EyGetmfjHo2Hg2og$X$+?0#&-T5u`FcEyUA&pGEU4$g@2ufbGn2D{lR*Eb!*gC;i~pUlduYZ~3T`a0@IqzN-KPm<!r8A5bJ!6K#!f-(<`McZn^lir^Ek!quHq!R~!4EN}9ZLEK48K+s0Wntkm^QQ`nOfL2R*7e0$(Z(w?X!HeDA4=-kz^Vllj3(#;<Ar8IMCHk|`j%@e+IyS$gG-2RK>3mXd=){x9f!<H%v=Kv&@fO3M`=?}Z{ozj07}UNEzq8AlcwWY<M4gS^9>yB7o4ul@pzmL=XfpIp-_i8YHuXl1)@yNwu(<s7Gl=QoGSw+>W=jlsaXCk_4qwV+EfIW5d24#P`jU7B_mp5b_2@xtEoi;RmW9wr6!4VC%`0C1C7O%Kp{rE*_~pkveEMQ5zGuI6`0D{-h2u}<vsytnIYUbi?_`DFb3LQPM#(KXj?l(z=E(X;fsl(_RFZsi3I(bVXm;l1?a`+Z^y^*c8Sla#xgR-Hm$ulD&qkZ%1fk?!gJjv_6yajbVD7c={lus(LHbEUs0N%b1!k=Z0+Oa;`0reg!Ql!TJK<5%p^IJS)m$Ao=Yw$3N%qibC>rbN|yC|Oy>9(Q^@5?lE%53Lm>gSI$k1>*`y9r7@AR2h*r@JjA74SI}>W7FoAWN;{nALgN*N!fco6)oi|oL@0u$`OxebebBS=HAnRwain@xq8w$G3SN-+`x-7W;w-Px~Wu5$9sm%m36-68?_V-xpr{!bZKzr!!S=ygA?_D}dZKO~otd!(XFtQfZC+TV8)87BDL4~`BeZn@0to{IJO|VO;FS8R^d;QT<qGw8r{yp-?PV33&`HOHMr~Rz<nMu*NrWNW!<_>6oB*eU6WG(kVPEgouo|y#mlwAaTCdz;y#4TY7?<6?VZZvtwt)00u8~4!k9y0en%y?gb2AS=0PgbZmX<w{1T$#<2PE3rv=<o=f{Th?8E?_8pyOn<y>vm7$r))biOU33!*X||7OQ}z0Cva+zOerOX#n&bXb9S8xR3~6wRUdhV$$@;v#43hZ<;3fFYbF+N_yYmi67g2&y5Bs5Q6pE(0s<WcRkH{#rgJoMg3LnB!}KKn_1s8{40T!z)m(vr0~qWRJ{U<eR+=ymDe%nhiWkQqd87V9Taq9ltgPfnW@LOJD7sjzKU)V%2keCcT1<_Aw}4CJcneKvHNXyTO!CX0h_&<Q-~b&c?9@dB)xSly&@j)Lo#wZryo<GWl>0|+q8&?A9uV@}+^za23MZYL(>e+N&*5+{XhQhs<~1<0HxMR6@p#xHRIONrMSTCI7Rzp0y4XI(ktA8%K3|clR<hSuKZ{{%oh=~Zr9BYH2Ol@c3vFD*D@^OD&7;r#obI_4ULWgi>-F|S4=8;`ylA*HztyrtIReToH7Ea{<nt=6K<_VEp~oDOKqHhqMZt4sUd{cfR5~`bMv7M%5l*ajFB{+36`j~cwY#LJE)8LP+v_4<Ho{@6k?wa{+N0a)Y;bU90}752CSqx86N(u~f@nby+X<??tlak)NFh|smC*puUj!NBM%G&b{H-;bTzm<%jX5WpG)qT>cl#_i7KSN_bA~8xq)T%(zMm%^UnJ(;*2q^<Fw^w@e6mfpL{I!&QCY~p_j2QSk&v8OE(oNW&5bKW>x$oRlSBt$8U@4Hp`2M0noQk=)Q|~`LwAa#mMoJ}kGC3Y%mo;W=rcbzWFZW%;KvFmR|Z?HgRQ{mKME`vOs@IzxrF1|e^)+jP2wgTCXz-An+YB1Ue&9xfOdXYTh7d<J^0*Fl$r=9VN^bzD~fNcUYacb5N65H3Jd8g<bl<R$`4*rPYCmV=lu9!+x-r{JEFm_%Lf({WQ6r2372`P5tbOkzX4T1>ZxVb64e);VKq(mtY;Vgz$PfM%OJ6(Z%fj>@G73kl=SkJp&uySH>KQLnJ7O1h`JeP69t@++cB^)zpV{`i~j0=EODqIUUKYPT73?Vkp^cHmhUwk&;&a#A4ohb0NEK{(0{<yFy1+bkVl%S;_^AA#8y@P1ad)Nw>)%uEoQajtB@2?0JL8cdo0e`$fQL4K7kD@;uGMX9AmlCoq8+4#1Fp?v@aIIu6=$A5nX`dM&8!~J*X~xu}8@U{2Bo0p2)Tj&U}{Gb*DQ|P-!KqTQrkXU3=;<jgU4PS25e_Jn~x$c}kbMHh5qXH9nS;|I228M?#<cN*?CA-YO+H%?1`SL}U~)!MLSNWkE*{*+jUjPZp<z%zU(!R1c`cos(xTO2ro*DG|X(B4&OJMSnSV?3)1cjeOH4G(O&P2+Lt~!xmg|1<26_X{5egwgCj>HALujV929%Ift4M%#ydt6a_~NfI3?)7pO*();a;a;n66{qzC@#>~Y0dsrDLEa_5b*1_KJ`7OkCO^;FKlNB>f2Hm)55>Pqwzo6Q#T*B5T>YX>Y0aKR1mQg(=qu*dxPz1*y`fVgZxU)aKkXoER$9;|?Zm6IiL9*a$brDxAD337OM;vhu9A)o?<?)0J}_FodC+PCajz@`{J$aQ+1v;b;g#00f5d%JwWXthi0?++Xc^`+yVG6xjBf|nesm{kd+rj!b7(f><X_fwe<;%$gcvJryK-SqBf@hh%-(3c6H7LB?ShallPe4A?_IHMl5q-en_`uxS@xs9Dah$t(1Z34F`DCYZ>g7yL!N&RpZk+$sg7zP{^nyvj$|G{gfLwPuH&$Q$usv}pRL}$dMRZ~aPW}P6NmdVEdI~_IFf84A0BL?hp6YEji4To}dO}A=N9Nziekn;!++`x&ksYQ-xPrI;&i0kSsyg!QBg$k_@pF+!p$Uwbk8;y23ajjKg&IR=vczg@Qt%QCp1L{6{sg-{hs|%tzoe!y7X;b00+^wb<Grl2A!U$A<U^J_y=!O3vpXCB{to2&MT`7hr_}pNO0Ee%3PIbsD;VS()Ja3m9VoAF>;2w@Ph4?!z-<~`&MgiutN?%RWi=EjEuN8rrLB5+p*CiKcXlou{w#<-2%KSfyzKX1;PTM_7lHM$<`(kU*0^AJUXdXoKMc6!dNxaB)t;OgZhCohi=FQH93Zy6jtSSXUgI;PF*(3(hX@liu?O1PTM7P)M6Hsj}`Bq5`mPZAW$wF2+W^?w3In9L<gWA36nNH;D5g42E5K&Df2!)*R?K2U0jLp%r#RAs!XIU&R;mJXf<u^SlbJ&dv#B3_|Nu~GU!RDcYl^&b$E6Kt;NFOVEp;9i7Ro^?^Q!3(T=X4xtz47G<L-ycgKUJ`!HcLB1S+pg4ejwh~)~x~uavre><>O0XSLU~h`j9tk`)BDX2xS7_Z$;TGf^?hfTV0nxZKu)fx~kkQUFZN0`liE8h7qkvLq;oTLP54lbyf3_*O-yf0(~_ugIef?<t#;Xv|A+A>~>)b<Z7j@mDY2ukO!?MU_FqlTXz+N;a0Doq#?k_*`|M@=T!j~#7OdcL(01Q^U$|z9w342f9A4k!lxUNFcB7I*6ddEZ=7bxEv;K%Na>9=O8mL?6gZZ{j{Yy?v-j8@bY{D@nG2LRL(1Qre)J<t+@`(E|9`6k4{)B=dM7N7#>ZK~so9zey(0TJ2BqTczY)uU;*A^AU7uzYN5n<}YXf|5W01}qyv~S3CVlHeChX#7jzEYF^GU64L%z*=)SHUzMUYt#cIZxaKcJ${Uspyo;&vaPUR9ApzJ9uUZu)k6ir;?T@SQJ7$?~aK1M$;KunEO1{3X`&eq2x><UhYeRUuS8{5H+)U`+#gZ8{M>b-WCE{MU&kSIOZ|Ao`AXV+?(RMYUg_A*oHlW01CmYzMb?imh!-vrtaBnmGaQy)S#W4kl~uhbpTbz}cayMrb^IRMm0=vfA(orE3NMC6Wezu2`e~h~Z|(tfluQu4wYo5nSj=uTFh<;V^=yr!(n-R~|A`uJ*L<`&bB69CJiKWilBbB9qcVX%^_1yr_6)VmYXd<6XXP@@k5(vNf<>jA0%wNjgi!W0d9t&LPw`v@DVU#^V4XmPj954IhPG;FgI~I%WkWSYM$|zQOeWhH8Vz$L%rH@=c_>$n9buRVR0b8`hJuxVCXZJucQ~wF-KJo!y`QiY<Ozp@WVF*YM460@_&lFw)R*Qk839D<OX)3`wfaq6R&SO#1#f>dmmi;V;r~ZkhVl<FB`@MOQiWCkK=q%^02H<}4A2h3X17yEhG$Br0*{+*<Vxzt&dfwfwGi#MXXSjV~V}#O(jMMqZR}buD848vj?_CpuL@dQ!|m@o_|3u}_#C-`f+?O;t(3*PvVu3V(m(#Z0t74a(&b2Y{?Ng_~Y10gA6^Oy5Qs!4LD6B7{RNlSSfe?|*u?&P2{jD7M9RCUym*oA^WUoewk7IF=wiP9xK97(Fy{wkeF@@v2l1$}JF^Fhdq}v@NGB&M8!<p_ZquNs(h$GEAwUHpK)(>wD)+lbFz(+23?fQ}F}HoN!i&KruEX>)b0Qs|8l&W6%(^O>DM_oF<91Q!Yf^s*4*=Zk9qvSRARCsG&&J;GR4|P~6osuNjBWPhDw37DTN78SKom2vK#4W{4*R`7(nnu#+I;?!Zv&nD?$*6-p#dusW)x@3-#Fq9`xJpb<2rzG+dD`l8<naJjyz2!DoKh;1J;O>oZqnIe%RHZZ?6{JdXzm;a_AU53wQ;$t5qTJtTyHk>AeBB6X=To_CSw83kCuYp<R=yWl_oZWhNiKpeXspw5wiyK{v9&vlY;_(`~N8&y{<BsEu$@%X^mgLBPm{<A^emNDM=btw~c;l<L8MDPm$}B3Vo0N&F<!)P3KPsgk)6MR<nbaEP!A<T8RDh1HDKBhkwdvz(t5V-AVsZtZEv`<tv$ZF}fY$yik$kvzA`Dy>72<|mOqoz(R<Ic0HzXU_8fsgoW@ZvKtw~h{cWDMd&NY+Yk#Sy0o{Oa}?1(1M#U?Nq2LyNgNdagP(rZdomBbec{NnZg$g{h<8F1W()fb!7u9bNfzV1Ho0_G!)(vd*XZoevMe!;E0GaPN{P0YK__5n3KH8(%L3ZHPeQ*vEEP{Qvu=+zC9%ub8-`L2e;_qA%8a=XDKEK~6louWPOqK3J1j)N2o@i%a;s?BCT=^d<I!K-USk~g^c?1&^k_`7j|0EWZ}h_v_?Scr5`d#=rZ0}bCCG_*k7x7`f)*I%|lpTS@Tss{2%{Uvv)4ANq7P@o$S_*(;nYQp|CrU#43nZD8!d%AeMu<46s;Df9LPW>BD5u+{2=G<0mGG&=kM=`;`!Md(5z2Pjxc_g+mEDcnH?HkgYwEQpNz{alJFkBr^KA!X=m9XQ|*YWjW{qH{2**4FVfkT&dqCRK)DX#5kk33z72YPTX%6)$r;lI=8)bTKM8LLN%M2y{s3Xo)uDG4ABoGP#-;E2iw7_AGjtV}8Iffu6hZ+0s(=-7A*X6nYfAIgshG@JuTF`Gy+E+0@{K#dZ9wAu3-y}p$Mnu!vOO)^C`)!gNt6vtID14Jmh`5S%``E**09Q_FYc{vz|YMWIVTzu-cg`s~?HIng)@sSm2U7jY#u9ih!hi?qdby>hn0*kruLVl&z;!!w;tOUUG2th<AA|mMc#&kq>@__<nY~1Rn>J*wn;-QfxzTXe2j#VUR4-s6H8zd6U4|g<P@qCv(@R5_m$ippdHW)R0(2yryREO!}@lIXE8yiRLdFccwkwX|`vWqvm1T5g|=80{&fdW_+0dhj8o~tc2<p-!z)z8AS88?&r6E(S_va~khiW|CH*YeV+X3mEj^<o4X%IUtRSA?rJ5$M9lx6{*jzvVSN<As8FyfW{V-8Fdi!99kJ^1X~+c_hLoFV=x_SX!=VP-iZzoMshCoO~>lse7lJRV)ZI>aK|;Oe^JTiV*MrkYSJuuR7uj%iE0pdn9OVCaiu#Mg?hUupNsm<g`#0w`$BA`r1SNkU?{M$EglH@5DQOZuFL8Gdn9H6atp4tGhEH=#;k_R}jVffW|1hc?Us}PbK`dkJmcO7`zLh3A(kroTxG6`Y2Q7O!x!srE~Qg)Uz7lh9I`kVdmc>iRN@#z@wu#jX}$m^>GDXeW!<oiaA<>&AZVWFP_$m^o13l)_Avb<I77i?N4r;B8n39`N@{@>&Czc&a%eB<4%11ONxfDOKV&a7#HLMD0Uli%k6$O4n@njf)TEmZZTo1EHi#A=EkJ8N^Mta?5&Y%Bnr`XC0@H*w7tHg@;oj0j+X=sR+G`KM~MjFUCck7NZfU;5Hb{yBqg<u>pZ0f*7SyzpL>iaWQEw{d)Ahehl|#@NP<N?n@+}{SH~N!dfU}8RpBqPV~SxdeZl5(ki6QR?~V2G%>vGgcCU&XJ1KQI)gvh#CYdLqQq;WF;OE)<Fh$<J0;P-@2TC|i?9ICpY&@kl2vCa5yZ&qn5o5ms0Y*Y>!EfZ~dlbi{T?EOp6m{Y{IZa}G&Y|Gal`SB<9DjN~02H%&e@byta}qNqju0ip08hZRRqi_vVxXem3z$cu#=UY|x3S`#fGDf1@UCFy>>l|=joIbqU4s9#flG~@QoP$PVSu^wCrvJBD#VG7-lS06=N(>K7>_ebQoV^)z|CyB)>rL*mbXr7t5snu#zHiXgB|@9O!P?a8NrA=WwYv24pu#cIceu-)uyo{K+=aq%EHfTtfZ$(F&c&K;xaH->=XlwyPDqQBqYq|AGNMhiyqY)OPoKN*K)mMUct!eUYikNqmg|nN+r26qY?lm6q71RwB<?MDviC&dYG$T?fd4R{CWRLIP$R6=u`t%_Wf#cwXVbw-?}QIFRX6C<S@r_38ANUH7BM|8MCAw@o@xKFhPc-^JUo=&+=#Bk=v{W_4dkK@9t2s3H)*#?2>reEHs{G9^(S1j<$u8_FbPn4G+xMk_E;GiZu&R@Dg3BK#SPQl&RW18#z$7sl1>QF3s+Nby4nu5luK6r2lWXk0{Ql5e?iHY|4~}O*;nI=J;G^_!B%-e*D-dHxn@3YK{N_kS?;5rj;u-y%XT(zUUsaIg=p!NY@&Heg$dVDe*IS)`*0g6E#Zy#IO~7zPn*4+TZ#V+FDNl2lkFWO9;Yg36VG(Z|Cg83|kPu`ayNIvuTrT+diaGz}j<dFPg#^s*G9lva438doHb<3U@(?wRiKISz3zP>Y7V=a)iQuIeIyUW7)TRPe-97IsfWO<hJyBW((_vm`7i@V_U16q913pE#kl>waI;aSxERAAhP`?CtaOS@Y@`UR!2Fk^DahfKex@wuc1`4Y*jLct$7(yr&fM6PW*=zExlvG(BuB5uYP0nND(^qj#*uo{P6el1gb0dcS8>88gN3Y&53wjhjPUNs9h#~T5`cQCE|QXl_Uq-{r9_22!f*9-}TlAAb#pvioAMJ+<PfvFh};HXZg6-6%>-%;K-cJh^zr5Y_DtKlregM7lzx__vdMvFU5&)8}CBtvN~d3*-`s6KGG-(?9bdxRL~mFbwLs{l{cZRooTe;$;>z_lR(79z?lq{y9n_LdyQniaJ~fgY8s&#Rm<oRf_8?lrNpvr$f$(^cTz+gir_WtDI^iO!xS1gOk%U$4%cClJjX^AxkzEa=^y)^+BJSt`7ISP5|gYPl8ANa6nq#qScNBv)g3Y4#c5_l{<#kHG{M;Ut2z#+Wy}E0t684uvp`1rBUW>J^Sw&x?xa7Br&Z=_+J!v-I2v)5iIgh34}dQ8djM=i0nKHIXyHlN#m+RjgoIS9e`CV8dGk#E2*rx~yT(3~B?F8-XU|(TOpK9L6}Ud{L_44BF(SiAsKHa_I{=heV_6k+Vq^XA@SGcO=IU5i35zh1hK=|GHSTT~rc=yr;J7C85e)c6x;}T1UhG?R9g&q!<&01sZFFH@)g8Qbx(tUs=BBW~y6RxzXA;0ECIQ0>wZd%C57I&|dScJ$V)uG@T&~UEDU){!Rp_^%HDY#uhs}yEK%B;|iO>*#Y}MwsRA=g-L6?Fi2;C6jo2g~(0j%aObTGXq+5rp1E+|oby;2OEP*vP$aKW1#qXrdxB+QFyL4$ZeIJ)@*2W^bhCQ55A{;pC9v++KnstbnUidc!P+mC}FN@JCLLioy!TLf1)#jrWO)t;$yRkwHIByP@nb=O$V=KthA1t|@+{)H0S(L*hH_m=KlW!um>0cfF7eiO1@Fm($N-Z33ge|Ol*a^LbHV!Tj-mvb19G3i!l*X;~7Epwn5$N0AKA_+FZYwLLk%9tegq5;ob+7`i$57;b41_GO6E^)KpnX#xN3cO%2hFE)IyQ5gYl@jdiU;B@|_iE(Q9AP{52A&85TLnv$q9o|<Q>3Avog@PEhXX_?NSxl$vL&{ap}gq^oqkZ?(kqN|IoSz`dewV(5To~rVMUNXMlvaNyc{IjHWv02`pQ^HFGiWUyiIZ7jR=+o(^}J-g`S>lh1R>?dm)_d4x)age?i{T@L7_)BTx+yR305H(s@|c$PK^ebx};SMhgGvE>Xf~2OI$BE*9mUH&tR8>o~O&;R+95Q?z;0zkw;LJWUH-eLdb*AqNY5&o5Z{oZqq=K}zokk5dRs5TZ)a<#R!jYJ)U<3}x&sNipn=u?O$RG=2LZ1674(N!OEc;Eg+g%(iJM?!Z<QC-*KE60C@+en%s<^AQrzpX>VTmT5_)$Wwm?(K$yzMFv6Aq6<aVQmfv<h$~U|?Ne`9HgfGD8#-deYuoqs_{pzlL>|>5x<Wt$8$aCKS7w&SE`^k`^E2lpcY?1rYf3LeM8#(n{?6`Bwd)?}ZdN>)x(tR=1zc#r)^F%~1=^=%g}uxIC&DeVu_u~|NU9};^fT>pls+O!lV6n!T|rpV3L0{n69Oq9z>A5+=II!`^t*zC+A4<*DS0fR0g7P}SZ3##^ArUERjN88nF8N@X5CICm(V(A1ORdUea>o?-Kd;9My9cY+$@?HevD_<o#Sp{<*qw!LA;N^vY((}3ZcN-h8J;sU9=Rb+Aj%d#p^B_LSX#3*SjG9PYRV_C8h^W+2T{go1$So;cB5brJ;tecYW-c$pLft1r!nJhNKtj!c2^WojsTq>DZiYI-3oIhCW$pDn%rv*{dVr`qcl_S%m-xISbe)9Uq$GRGoi|&(r@EIS=D~qTys$lA5Zc=zy&ZD~Y)mV51f!0nu+v1$euZpD#^<g}f*l@d8(9clim?0;J)drDlP?MI{fgo(@<CU%{0+J@M_1azkz>{wSAz>H_bGwwN1odn`h33ip-1TJ%qF$+E2qVre+=RV`u$opZKe2kKU>?h*s63qc~;C3evcZsp~f=%BcmB{lCrZUn808r4FUgL~-&ecicw5_&u<N4%JG1Tz`@K{$YC7W!0N2#MblvS|E13}(Y)XCe<b4{e28w+vCIB<1LZUH4|Cl*yU=o#*4eRTy8@>)RfhkiYFif7?70PN=CNUNVe)sCIZwWR6?4Q>OnQP<5LX12mtLxOS>Syd0J|et~-q_cO2v9%@Ar@-lkY6cwTrN)fLWDdsuP{jw&uw};1fUbdF%mN+xR#>i4+LHVe9P<m}fWw7n(CX05vi+=7vc-B^!ECuGx`VKs@*BM`2lJ@g(aF%iOwwvXQ=+dR2*7Nk#)YoXAvqV0WKVVO4ijo5}F~%o1baMY8)Pl-m>faZh_h&dCnl2KkDojU#Pn~k)b$mm}MJIipmxy>S)xxME9pp47`8~^-??TM(s%VYjyKlJ~^)!f2vxD~LOGmTKoLo_m7jT=owS_~(OCa^m!e_cq&NZ6AvTO7(-z>HG_xvSS9E#aG)%OMvg0jBqw~PvK)kzKk2SK?^<b%N{7Y@`xZ&u7$c`MH9eJf@fVp5BC8xQU4P&~@D69>_(2x-#1<!%NMrOr;JhRAItE>x-}HtV}@s6{aeV9hk-CuTncqKL=ZxBNlyBXOq*VF56H1?MKgvl`15Lqmp)(t&CEOdcleRVxCp%dfS(0d`emzQi{b;+CzY@?m4D>u<vd#j=AP^)3Iij=Yxuf?9Bu$7@c^xgD`ZQ4b2@UU+?xl^-hI5ozE5D|B|bL{dTvS#_+$+P13V&Z{XTn4}~n_rDxT_FRu`MjP;tQ2zA~Ks@^c`uPxSYb<bkX1j7p*(68JwkOoajI!8fu7@Gv#WQ1gI|%9HTONkG^(k_buoV)dU#g)IkPW;}g@k47O4DT+1;&_>WK)-M+HyZv(b1@v#anV3P#b?NZF(%mrzg9%Y?kWt#Pg&CHJ09Oa5P*UHttq+_EU;Uyv7h!lo#^%*QJ@wN-Et49xz5#<j#ij?5JLZTU=m&oaRP}G?f(sV!M(L2gCt|MJr~yp(Fi(H$UnRi7a4pI{ts?N5a-OWy>newt}6VNO6q-ES8+AggT-M?kFf+P(Px8tV?i1AOr0Zapj-cVj^bQ^Nss_GPa(_bOu9?dNG!h3!I=^>@fnCex*iPH)b$;tu&1u#^C~u#`>3R$>E3}WcyCX(X)o6;RHq#w6ky}l(WZR9w-mb5N$FG>Iz)j>_-@Xdl~|O<gYXE8UBz%R1-Lnn0q4&B~GWDGMk|ePwZ*|Np|!yY|`2zvprMI&LivDy)DL<j3QfaUo&gaTzO@$AkUL2KFvjW^^;tmnna*h4RolscMQm|OKfLC)?LUiAgtH7XMLLEWj3$u`tPLhc!jHzhA@_Z2gn0gtoW=J<ROgy<4%LVZbFove7xA4o8-(5#{Af@A9NZXLe53?AA%I(VZS@Wx|)Yl%EPxhd_WHmqnsidCjuo1sB3e*b$06@;Tw~IVzlH7qWZo1ATY-iFu*5Mu2u~P!k5gsBhr=VWfX~h!S|1{Gg3FlM&y|CyN>QXL@iAvMZAd%x-=~P+y8td{b)h%!$+vM8PAd=RFpy-@pYD)YA*jP&e<0<g@5a==}y`>ALFH#uH3*x&=4c{9;1w*4g|?BjVzSM80x*Tni~(i@ys#g5O35OH^reLrnbIVH78ZWlL5)b?$5qbjGjWiAD`YlZj9*{{~LL>dzg$m`$X<FQk+(=v}=AM1#48vA%=`l0OU7(fj7%9$C>aIHq_7|Gfc%%=<u7&pQS=d>bDZB5>E<wJ=CD~ENfn;K$j<oFFr#*p4V`gNo(Kr9?4wBDabCBgfM=+Z(=3{Q{(;p3+NpNhaA-zR#w3Y##Ebg2Alv_6r`98wVXx)M!U2$5N)asMF@*a#U@CR0)E6uC4tOO-agvH{2lymvgVZOeb^g9ZYiZqkq`@s<UpyaYCv!xtpKC|rU2V-lI?jkZli#Jou$iEB!unH(-TO1oz<P8Y)Gd|^gCWuvA9C8!Stp_+&@U=wSVT!JB+;l{9bq)I8=BV7|?cnF;OTNQ+Okl3F##nIb&35I`W^l>2MZr^B-)x5KLGy1Rx4@25cBsAR#CD80lB!qak?!0Va~|Led!kd$Q+wXPC84pfI~bq^RdD0fYA?yJYR4?k*><?eH|$=n}F<vTe*+-0V;dfiwylsObkLlKv3J(PO&V`rj#;uf|>sZXfus=r^8I0txCXepQ-8mnO|E#ta7cR}#cM3bYlhF3&?mENx-$Bb5WD{`;Se#XXu-7!rOOO}E>9wx#U3%b4-fw$p@Vn$LK9@A)H>ZLiC!c0RJ7*2Nchrn@97(`C99uwnFbjEe2@7_4a;H({7E&%F$@c<gs04D-LmW^SJ7OfR5(+Y|3)RhkMM-p$sW2lU5*VndMEbx}mog@PE&YP%X=Xbe`uerTCCggR7&vZ7YokZv1a7W$8{w_uScGhO9i*pVqM2;L$m{}1KC<iYz)Y{C8_vTK3Sl}?X6_K!{v8zzET2ph6s2l%=^`iGeNu3HTo*c{L^Gb^w>(0X9#J0~W~`XN%Rs0QWz%UlLP(-_Q=FfYS)KnSD1WG`tJEy{One-&vUg&vll0@x)s*QPN_{|Kg<j)759Uf52-S|d;hZ;a8_fK+t(SngC9Xi4Rf43Q|U5C<osK`H87$35THyHZd%s^ktNj#GT0M^cRuFFUr+mt0Cwhjv%`fXweiG~nDQGUNs9)TEU=Gcl*5eR4<8DP{GplPCA+#o~fsF~v!*5R=fU*Sg*rZ>TDLYLRC4yyzI`P8gdbx1EX{a40P1Kp@*B*^aoVblP`q0CO+^7#t*$hy>DbIGV*UkSTsNp@))*PXtVYX3!`FRvgJd#z<orAOHgcFu*7TKna&=_?~HH;5wEj!ATgjqn_8cg$AclFp5;)L>`5(#?ZIG@KW%zUt`!K^#>l21z`DjT+7;ezW~gLb%MrP_b>qVUXYuQxs<L3AmC@80zrBOjfU@bI`StBz7JqX*aNkOqUMi<;?T}JK*yqwHu2P{6%-T0Sa}8fC7fMmLI(TqvO`?!+x&M(EH2$K=kb-s6u7V<3w1gK0A$$EEktAnbf2<O-8Ggve>{K)|2&ozEPUd-3Q#0QJe8>1)+eNo#Lj6o(8J4DzE?FgVu0p=F^>P(jAIr%O+Q*@<%-FJ0ji%28z#Q~tyl7=a*!9+P5U@Pzv!p7`W*Jmf7>7excK!PJTrW@<eTUpAlXUhhK%4j*K5RCN!G8Q^8ljz<6Xb7`BI+km693Xc%o{AqFTjrdXpimGGyZEk?ahCs_A1*eT~|OsWZXNx0on8!`=)wOz|vUaaO&G6k(#aU5IH5Oot<!Wp$pjGj@~ks1Afa;}wZH*Wgr4d0<vr1fV>=Daaq&(?=h5H6-AgN1Iplu<{CmG@+GZOegB1kf&9kiIj3FNMZkGH*smG`u!vbf0XHJHwPZ+sHMB((IlF4SVlj?PNfeBHA&P7x6bwHY3`fQ=Xmyf-A)jOcVxWTJXWI5LJ@yzS(4a%KatL~KcMV1EzBu@2$7x(nE+;}Y+~;|3MA7_y{T&%DT^V>#WEIW*Iw>R6dB_eEsj;fmvyliFmrH3PSaYN=-?63NU=@dXftW=KuXh!l@Mg3nhrSM_{|PC;;y?HHE2mXIbyGPzRzzV)C;KW_egA12?_Ka1^uzPw<W-~C(+dioh(~e@9ZnYDx~@)gmuHQf6}c}3aFIu)dkI!DDt%S6eEL@HyL;+9sjO75KVdJwF>|Eh&(-_TRk)~$ZB$e$irrQiu#=p`5B0?Pb_y?UK(hp)M$nPy6`rzZWQe9QWZ7@Uf=gLts=PDG9({9fHDOiJ+4|D6;}{za~t0W*1bZGkpFfj$n#(8G9KEAQ<Xc%dFI;HJBX$`rAI~=TP2saKJxffb<Oz%(VDoE;@dhBq2_wGf-*JjgmF_PA6Ng^<SweSF%#1PzlhVN3pm>CFPztae_D3pNUy61fpRbqKvzc&cFGaG)|gDxajt<OT`XZsN|l3JLQg0GYzG^L1Z9TphvMghP$1;i;?5Da+3KNo$+p7jPV%;QA*D1JEnv=nQYBh;prLiKP=Uka^C#EZ9si&~GP(3q{(uoke%wY>#vmqk5aQpcBor%O1Z$vE18Ii!xNeQfiApJrDEA$^7Rr<SGF1PN_D6OZ*P%tombppAh0e%bbxnQIce~>@;Uv$s{U_IqA~Y^)Er=~!rZztAX>AK<fyT!{0_y2{-A4#N|LKH$uf8fr(q`9*x6;gKjhcnS3tnstTa(lguy=tGVt+%*Fv{is&vj7w<&gRhzI@7_46?cr_dyTnL-+G<$qy3{fj6Fi*27~|zlj^!Vtj)EDD;iA1G^&%?sC)_x%6CSNf)U>nx=a?yC^t2jRZG&Bq^ENz}rS-)3ayAG*6Zv!3Re+Sqw($rb2tyRWU9dCWdbv2l4Nt5oJ1&jbQ_gWyidH9waYKH=3xd7Vaw?bGzk>+2VI)R1BY3#n>;%HFAGUpPA~i_Zp>a8%74;1|Z}Xi-2;O9>;2_U<&}gN8YRrtkRtBZ&23+_yln0Z>=Or&yQFSpkXiQ6XW)_C4g>}KuApBK;?q=j#&a~1&m$qNSH!?UOb8(paz{CII62+3`fQH-+L9BaLyH$&R2yHmb4zL*J}%!1sn>cuL^j9?Ze>F(TNr{g5h*!#&Kx=q$a!~tUMhM;K1W<3@9_*(n6=k;Q5fVeopI&;B41XdVS!x9akR>a_BR>aWHTshwD~hnGKgoCEoC<BhG_iDr{)X2p{tclJ>BjRkeGrw+@^4rs&jxjm^bpJ1&B@o0?RMGA6))#5mx}bcW1i%y~0fjxNa@;>*$9He0Nms1EU=A{rnPU#e}iWAT3vz*dra&Zb*gFEPSg#n8jFZm!Jwrpv8$EZ1_O)I!un48HL?ZHMQyJ&m97jt6h+3}sZbie%U>vms9gOGswG!?S_$m)ldtsM<?c0En9}P{;_N!vw3dsW{402qE(iQY>MDp<*fmIJ}xReT36GV7B<HsKMzMcSG~!TedU1IaNV;o<6A<qH<JpFi1^7)=JjF&<)!0Qz_l*qV(7!0m7M>6w~@2E*rg%-IWDlL&6h-L%nt1!{5zfF#8?GAZ}y~%7lRhqdGl!T1PApgJUcZ^k{xDSbgdV1{H(*B98*w0zQJH&lQuSlX)@>KEiP|uWxnF75P|wR5U{4QV)AN>yFa7;;pPZhSa@S4IcW9B(OC~g?xvx0KPQB;y8d<>?`1Z^^%vdHceM+EqG&W#r!Zz$?wHhyx&Pd&Q~rc;ckBw;tMAzN*YWcElOok)i&<DPrN3_sCg>}U5;3ma>w3-hv!`F&3n4dxe|95$AP>Ggz9Exf&PJ0E3W00020l#CPam?;25MOG(_ky4++6(a4~ZAFUUB$!=ENC`aWaQSmH{cx)V>6yV48g=^W<U{oq#S+HB(_p^h^gat<PiinA^SIJwu*oh}KbLNay;xdY?w913OAC;`2Zti=2P4&*8(ky|glLeDf)<TFj3I-HYS%_`E9SU2ZLYB@drAtCSt#QnS1aRFMhd;u5=r_vn!Hh~oGA!%<q>2<);8&L5ROP>?`(Y2Fyr!VSs8G$chwUQ<K&!XxY;{7x%NFC}e^4tE^9tBQT&HSHtmtQxSB_Ar;GS11p;e|SD(r^K|`U3}$+GyS;#6jey6yVJlb+o~r#F7Wki5KK=Hr7O*Nn_TF6fPhi$G6|LQ1l)i0@+IS6iARAsh%Gc@H+(391;NFA@E-pcuAzb&7*%hH!k)e_a?uKg8;LsjLykjboM(>Bo7uBZH1;TodXr1Qx3MC8hN?a+h`FL9~4Op4~0)eOvFHXnG&g|1An}PP9Uzwm2zbdPf`c3r=KStw3Ru$le}itR*7}xjRf$OiGx=>!DxXMUSV>f*TL`msO+EckZ^?NnXVRVjTxP*mrKcT-lPHH1niBlGM?ep02)BhLnZ=6s{nXB*U~&iExWsB=~N<Eu3<)oCnxJ5Nlfpxil^`2S)jzQEOTUhcBEmXxO9?~o+CEov#l~Ww`I8jnYv0(OtC#iUB5o)M9kQ#j1;xx*Sh)z)e!bP=%fp;a*KiBqMXKa%_^VuQ5=$9A-vXlQmdZYXt3<y%P46G8BaVg;E0Jwe^;L67;09P3dTEjAp@7b$MVM>^$k`c8fyV%3CEB8ouXxbXgkoR+T3_}KD$2aD-e&Q9DN1<E*`Km0vt7p#2njerWVUtC`QM0%I1v(zwq7`93ATfDIuXBG)$D@6h?qI7(ycAb}`sSShXC`C@6=MBZPka#CyQh2$e(4A&w>*h~@iWd{hIq>4q0`iZ?tFsYH!1XEIp}tGhs;HO=iq<OcoMbiCb?0z#OE#PazGa=J&>!H!B<j6A}sF)*U+Hy06huCEM*wv~H8Ce8NdXrfzjXKdP^jBSDUoJc7!uH8-70LlTCMhJryJXkvIBr=42keQE;rrdI?TFAB&fb)ddR;L@B!Ap65^MRtNgB%fn_2&=B+pxT1et!rdH5AVg78WcAV0&VL#G&kao19uVw5MeOBszDM^#|>@?n@b^E4`9+xnL>gzGuAu8_3i%F9bcpO#H<tpyjX#VHhVU-QkyH2eL+hC1sl3QbuU|o!fz2zDQP4wl>g4{lxQX@sRee6VI|V8`Y@@e0cjoz>6|0!)gp%I%y9W@;cNRP^82`a2S`9M)Z=R9v@g&V+H3I4&&F*DoPKFWdQ>-g*Y*aF=P#Z`uM%r6A9w8Hw~YAQ4oy}gofd;GxDEy6b1CGa&FAvGtUfd8?~gB=T+zGRXTRJu$}NWtlk!1Kf}1MOay%$AI79`b}CZ<2olUBM~K_G&{HMfwS+Q#>j-o`ZRiUVmlO@!sK%=F`4^b)|6^3jeCbO3*lz5Di$t4MFZo)qa#O#UEPEE%_as1Rd6bH2W`%mJgmFKhyRKgq6Q9od+LQ8iuiye5eY-mv(BT{&QWL1lU|BQl7$i&uAo+6^L_g!QYzFYG+eA&AjdsM9#_caUeIPpr<tW=aYPGL#sWWypy2L=(7K5?igVeOl-1rT#hSgZ*6JlO`9CM*LDbGr6X~`o)RhkR<u_O*B5-x!W=zn9CpPxB3Q$@@cG}IF4DNthnN)I&WFyJH^5rb0w`s-I22g*4nNs<iuIc`OXtq81s6M1WmRw&86<bVOf&gCP4W5fncY`c2yhZ}5a0q6kWfx~79%_q_nY5+CnCjG@JEj9%2oJv#Y%ct%rDW%od6M*0Km}zHGY?Ob^)i<Ip&{SE-Uty*6<h^QQC+V7dUtPa<!Xi)=lQdSjs|QN3Oox?puJ1D=MGGH3Tat5(yQh*}q(K7GMIB~*6pi8i4>Z>fG5(opiA$;cz-CHVoJ>@a0XlV*o2<5w5_f8-YMVU#&H3dcIs8S%Wuu{xgA(U&%hcif1AA3)r)5w28EaOOCgq}W=Zoa`(lUqL6{8d*n$$$a4W>P#KxxF3#>D1Y9FA%Q%lrIq_EsW9;yBn)F%%|Dr}>!t_{*A{mxp81HCtilWKp$a2g$_vz&R^a@_mR?P(Hvdl4UtcLHH4Y)N-_9Kn${|?2;DQGC>PjOX9Jk_IK>D`6JaIlaU(qly{7Pm1iAJo49l^qn_2ldBhjVJeT}r0kGYC1ce;EH*TGd1yKCb_%h=z?k(&JAOIz)>*QGf3Hi(&rFVVz?a-W#Ce-ui$To5l@AG$O!^XdS&0EC;^rRWxdRq3y3Hnd}!DB!(#}_*_m&kA}#N5w3SiILP*qNv%n}UNPWI{w%wMxxc3Ivrp)uz|sneR^+LcvPeoSM6urNr#F0tzfEUU4mYrOo)w;)KAS+Yn(@mm-$`V{gu5qB#{170uogDArA*itO>^-QMldOgY-^75)zhRUR{O-q{p;b)LyG3Y^L`jlVL7VD?|qmA0`O(J@MJXIi+xP*w&<85J1x@MyyAER+ZAl|SUxXL{ujw=Bqh+1ZfCfja6$bZt2<;V0<#bjcc*bM}0ziAr#p^WGe2$JM!G>kL5{IZK{u(gJfQC@L!-_<EJMh~k%NkO_bc%UL^|0zs6LS4F)HeuFauB5H*F+i727CQDGE82j}E!j>%SRV0$11;yu}Wwtu)P%GOfZ2e8)sVEM=m0XDD?S_vlAdGYcBMz;$#Y*sh_X-)fO$A{IsQ?ffr-qWqDVN)Sj7YxbWUhAIF?0N-#Ed|lK^2ocVz3!1fJbtHuBqVB!*8cz{@Vj7jqV#G5vI@Jt&w<29&3vE$Px-~9ScDv<SN5A7+|zc(L%K4_5Vft(oMmgaw!(g)$>!nr)Z?CS`g#dludQEB|$-q?M;R(CHm+bl#U)72=`=1i(-Va$5v7EM)C?}yBaPDJ5_NIs@grP%7G0fU#hTXEr9$wx4^&k)(`+B1}PG!&hQU_j|~O$Y=#F_FTZACV;*lXWN3b3IQi$hezwQ}af~o0{^EtE$)|tFz3rx@U7*k{5iEig{I>+CG^j3xc%Lma(SJT@nxIesFWGbpsNUDay{-U%`ESKj3yjpK4Rgk7nA)WHD9q2@zIRCrC0gz!qDuF0_J4BqUp*S%>)v)@l|@PS<}ea(UWfY64MOg%mE*3BiHik|e8n_8fACcPB5SeCi{lE!v&0}qwVplR_b2#v9l02WbHCiQ{sERvmKf8*mc9etBxG5Jn^g!4ZNL$ce^N8)eDU0xL&8Opn<@cJ!8U{G7D+U`-v?==&tDoT4blFORLv;?pd#04N~ke@fr^aZ<Hu^8nW4!;^zd0s*E7yWnE|Ci&_0|twFJjquzV9U|9aciXNxR_&D(ZNd{iJUkR}Fc0;V;t%e1Qr*uwqRtsOlzR?^rV``K6B;^yvZh?Bv|^@sivauo)dY2eN|K$Ru8-r0MsGHcHzRXC)mG$x2EBa6crKXahvF1^LHxb)y;&S2#^zE$L|U?-yRa0%Sp{EJevR9($yuM|f-JPmM%?a_dU1k-20u7uWzL7}SDZkseP4V7DLp~g%--X1?)TZ@YPIY7kZhQv_z>CH-tpFShH`clccemNEHgz+GV7=ybW8YR}w>2RRDEOQjrhh|6n`|ZSq5np132D{MSw@G=HSdeY+=gl>_;0$eqin&*RyI@@diFW>iyq&H%dLq!$X_25@X2E_Jg_1^_PCJhK_jY#<tO@r7JZTf6kNiW)z|SD(45<06lU2ZH7P{)mXJ@aH?cdVeR2H-*VnVR|P@d)GNJgc3)=`P0Gr^vw*&<22fo$IFsu6?c%!_*0-ig;;o4|<S;p82lcP3eIzjg}aqRd{V8e2|^<@B$eG|IJ~U%w}nEk?TQ;4Q4AxV`!QPL6fSZ8xS<bv}ghJL0`5Y`HcjL%`B)V6O&5KZ|4V9^EzJktm4QyPhSEGfsc@xZU$BeWv@JU5bw4+F&=}dB=hJq>&{!`iX2Td6{NfeXxuuJrzDmHs2M*{`_+|gzkcz9`Cv^)RJEKS7VRaPC8JsWP`~QLDU(mlxgC4oIV9SKN0BAfCk6~`E!G8t~dG$DE;r)XXtta2CJb?srJPrs=t46=|Xj9I(Vw?B&+HuV4K4>-S|K*3~Z5&9Z@}gwPr&w6ZjK8tOjdu$8QqlU7=UQ#Y^}%SJ4aHoe10lywNw9>Ajec4oWpWZmPe5zZbM}4>0S;LTj9d^d=e3CO0zUV8}gZt~tV9p)~9XACJRS(pVySQawksI=N3BU_8$N@$n6-N0PWC`qZ_$5nES^E3Qa%*c@B|69Wih*sfsT72bfo`VE*8omyC)`PHPxA_sT9;&Tr4lex+fdc_r9g={+Hn>j87tZ>jctoCf{zj*R5kr~m&N=%_&tbvGkcQ|>#b=TKUZR)`e9mH>ngEQ255ljKgMFB&xTk+%$ec>Mm6(Jw-pSJY~hTh~JUIqgMy7SCxa{o}VU=JArdMb`!kJfEi?9au30)>c){##GjpA;fu9`<`lI0>Xi)Jn^@vSqW}qKUNIozmJN(<BG2e3Z7Y?(>E4rmwoy5ahmYabEXUz=IlK;G<r}*jxp!AE|8Rdg?u$pGvV0o!wX}X`Iaf(~H04_8-9VR}ulW?lb6J5OhInE2^V}5?VJ{9sq8?pkIpiS6HBy!>$9d9Xn$iciz!JKnP4kXBkFh{eRO|B#*CEKFqE|(dAfrVdJ;4A(*}ew#*Y2xm$%^%g2F_+DGjaw25gGEM8WPbZL|~=&;RnoFjok?1+4jMujpM3{m2}=2%X$>=<T5CL`^=g!n8T$Qs%hCo9q8AVFBZb{acT;!8;(lZttqcW`)Wd%k-JDM*tDtKthy!q$sdiwZ)4q<521_NO1DCx%E@8a#;GtA=`JGkb_Y<R+Mktk%p>2s;i<#v*_CC5wczkljhYa#_p57AXJ6O)0broF)dC+a%gw<dj*FC&6v+NE!xO+tLE~ApK5CADhl_YCK1L%S!V0L+S<V7~4$~xT48vtmUAcJm8jRC!M33@=MMIK~p<}TqI|{2fSMWoJ7;4L$~1x=9nu5At2KcikbqHn)YOXqca?glF-~l1nU}M4t1TqE<*x9my}3F#&Q(mDc_b5)Kh-7y24!<jO6>je10%rb3EV@lK@sOJYl#onC)$xkgd^kQx`ZC63&*GY!#=S2)ae8p7;ws$tepW!S>Mv2Z#n4QUPc9!&gpU-#(I$%FYDp^YUDhn5ZZ{97Gm&_{C4N9_%i=t<s4T!n@3ycj(+<aNxS!A_(sIyvD(!;L7}hRzVAfcXST{YMnD1opd-UWZdXlYXiCN2KryGxLX#pb=ylPNbV<sp+fF*u2wFnAn5BYZq!q|3&Qgh*UT%vT2FV}aB99(6}L-)7a!;Svux{QK@6{r4c<N`P$YG%IaPc^Ya=6eoprwnF@?8wt)5<ag-f?I-4Vd++nq=`qqMr^AFQ3DU4E+JE<EO&)-Phoag1yIf_Q`2p&01o<J)im6?=AD$k5ig-~g^gyE;MQBrYc<OmkaIiIZw5z!B;v2&maPN>b7Mm*Rv9k+dR8*A@N6drgKU^tHXo;Ko}1k$3R5(~D}7uPPI!Nr($;>A}2f1hQmZMjg_q%@qk&Te^9y{-#A$n2hb3)S`uVn2#@WLGS0gh#dOB#}<p}Q>g{&w}#MFuhD?;f@x(bU_^Qgc_TW<IRzHSjxns!aIbSzq0P9}U$&AL=i;XX9CrwBTF;^HORk{x8K7c}K*k6>Hbc9sAX;D|0Y4IvZs_Ffs96=M8~XeqE8DHoWq2oZAQR&)Pqx*AjQHe}kx$%T7+JH{?-O*#$>LuozUS93*s%!57DuomGXC5t)AqI~PaWgrPre%DNZA_j&Yk$)L*o1M8H}Yvt!sZce4K{tzzhbSR0@*ZE|v&6V}6IH(K}hY&4Y{r8Nu`0y)&S0i_tLW);!@EHF~Qo^g(1&cANvOK`7LNeWAEwFiE%a+~cs7dj)h7S2ohkOtTPvJ1|h<7u2}pQ(T=)P7{02MgHd<K@JfXlMQ8I6CUk3`G`b6@;=7&wBQ5=O#F#*Bz5)#kP-`Mtf*sl(+louBr*{|1N%*TelV8E7R7xLTd)T06A;Kx650GH9IPQWRkQ_F$)tym#z!F8-Iv&Q%)me2fD9~^@-O=A>mtN}aM?PME1(lg&Onn1)Mtiy7Er^;t;bp9!;~hsxseYUT^R9<%(C$mRK(6DGbf{iM0qEYz@eA$)(pZ)n=w1v2xEYs!`?oUy@UipszrlfAeokZHr{4ybx~euXm(1kl5s_vZnKslsf2lJA6_0Z3zuQapLK*J2se-1qWy23#0x&Ov>f<&>td=x1g2$(ZeJe@fh9Znbh(m#0IE@y39q&<#FrGm24{0C)5|L&;n>Sw0_VB!H@~;@Gg6}~CyhKMg%qmg#zs-v!1dq1Wp@b?P`{Yjtq!H*gMZw3YW|7)(NomMau%y8J-tJ`&@#JrcgZ5;B5`=NWqf3+O^=7i=2IuovIxB8E^44Pa{)slwUk6NJO7)wjQ;1eSNLs{`9&rRxcm1IEOI`ogQS(NZaK_umtexUBv%m-uQrgp?PpdfSgC|5ZlfXm-;NWAgMYqBcVgJ%5OOUB6R9p0uEK?y_INJ_>^F961pHUI5;>Ogb-JFk4N&Oq!YITj$3CqSK83R>scvLQGjk?7;B2)hmo6my53^PX(i+uCx@K^<v5jY)E8^*-?1qfOQVNS>-&Ij{O81=Q3;e9(J-Ob2w89BK6&q!%!bw@F5FO9DJy0(3v`#t>Cva<#;gQ3M=%+!mIjhr1_KJ6z>^8mDuyP@3Gy~~-60C-u=VgfHBa}o1g@mL9V1Az#)QXG9=)A+W&=ovd2(-S?!IW^xWRyww(t{}~71Sg$3UDq*C8nYQOtnDzJB?>Xe$N;SbkQ5K_w6v!A201L!CLg^q{R_QdbzGxfV#g3wXU;XTRT(eL{)a#lWxpwndx>iTt#7L)g_7w+w?c@YWRk{eRl$E8yW2U9ktkLJZAfd{L~3STzk?V<u%@&0L2NAAZjk&n=9er!C(*cbQ{Ahw<3th70owb4wk4HZ#u(!g$7E=P~%=I>893@fBmv3KJfB0i20)!vZ8m0>vywU&AMeYN5QKkm@^34A@R}mixcDKku1?ewF{lfgc*K(%ytH((iMQrenb4~0Zm}L_Xgx?RG^8>^IeVY&^HA)O!vroFe&#jBuJ831M8Lod}HGtv+v6KS-y7ncoaZ;e4&fog;KhHo5{Ou$}z}HZM2XBpt8B}_7jn1Na<Hu;9>s_dgi>_v8q~CEHk}ErWT;zIp+;d((IO)B{V#*Nv!_DcMN{xYdc^|SMBCi+h|d<{WMYM1+XG-&E{d)#50l&4_K5BXe!RYa*7;}Z?@CsB3(7DJOvjA&2Jt73u_y;1Yd#C4V(aTqUjEUi|0FL^$IjS0D?uJz#P2c4ob!trH6~mZm#`zq3?=fsLK#Df_UWwWpXcgo~s-P033X|9G*oWNl~{ScJ2anaw6DD%Lizo&hxoOlM=_qCSuT<xfi9A30=Rat||>MF~G0h5O#X7+Ts!1vRbTUYp4cm1ach&`>*1JH3wPr#Sk3ebiJnN^K<3`FP=M$Z)6%GOhOo~vBaBtq*JA#4!=$~k0PoYA#LKwa)kr)0UZ{}$C6!uukI~q%bz(k;$dtw@%KDrhCVXa@DIBn=$bvW2?E^xZlZq<^N?P$+K&oB`XuM2%7_sU^J<QZ<g!KNCC+f4v*`Qz2WPNh7!6nUZ`PagdeQF$dNJ}iXCr2nQd<P5Ea_>}5$V1{6Yonyoz<wcp@|uXq&%g}9B9<*SIBEAa~aJ8S2j<I?XqWVr5}?@<|PNce@-fzaYD%Z;d_tcj4M~hS$OZw;?yAs=$xf}tisqr8vV@H3t!FCM7iO5PB2Pck|*O7jKBba6GVIZ@G69n+d!fbuUP(l-0cHab*Y&t@bU3vFzXivFyJUjTP9XDdUk{{8K^p(k+qA%`LLEFOtD!7M(i_aFQ}e<^)+OfvH!~&YKcXph+(U-=AfTI_J|s_^#JFudu)x73W6loxH9#zdlmy636#F!fPvX>_$RPY@(WN!D1mJBR@5LVI*H;>A8wP`2M^xBZK|~o(s3=L_%uc2LHIJwZO73btXu9UsrVGUf0gnBjz%D1SndtQ@vb)keM_Y?sfX+hn)r3sN<%mq;bEaFF|1JU@gM53!sW?IX-D`XNflFDr9~Q4942Cu(sLyO``>~I?dkE&@pu^hX!(Z}mte__eO?_L6eKJpQG~@o1Y9sukh}_LbkWH&|529|t!r8lEa*ce(+MJ^?(V2_F?!vQF%ll6-fMd0*EN$HE}mPl^P(OR^jKiW($ot28f`k*NW>1HONN2DFYPN6L<w2)ePy5zBKu_-gUB)Y$<J<|?bP|`&`8HwpE}W@r5%3gn|xV13zQ$MNc6?4k*rP#^80o|?v8t@6RhoHes~%TTbVlf>ry20`?zmLW5zy`$14k1xv;`b1^Gmng3~g&2;kgP{HBKR>7dC(^p5T!mR9!RQjx;_9r29uh+{WNEk{ej;H!HzBM`Jw(0$)P0TkP>_^VV3hocGO@O+;o-CV>HrSgAJ2TEbhe<%sA_F8e~GWgq#hJasj!>*>z7UWDB9JqX|i{PSOD2~<Q-K1UB>&n@~>yhuF{4w!8;?XW_^d>h(-jTVhW)DW1O!m5DDT(1BpXEj>(~vFM@54`HqqZ;4+LIQATV&IX>F%^*2hR3<$|KU1?=<34VJDLC2hR<Z6K|{zi5L#FjyyYLJvkCpECo_N-?@o}JI|`jaUevP>#oN40MxLW7xe^((!6;kGfxfdylJNHnegeX!P*VcfYiAG`Lh<)s?!|DTB-cE8u#hd-nhm5Mmt>{x!MIk8vV>b`g>-ixg(%mwk`lz!u<tE9h&??*MxJesF_W8JcGoxYz_txxy`o95(+;WW(ZpCRXN`%bD$gKd5E&oM;Hm5(aZeSLLnJJ&9VRQPEmWOO0-$2Iojl^yM>J?BhK?M6MTT#VC2-n?zkE$4{ou95uP(G-g!RYgjA|yS;c!YKfqsHifvgLZ~%d(#5(^G5}=flI>`Uf=3Q8#{NyZFqm8|y-?Dr-w%HoBmw10)FzriEyJpwxq_ZctAN2aQlmH}*2k<SO^AxD<TUlqKIyeY>BxKvbOO*j&7xv1j&o8^%`qe>K`t?v%a0f7`>ZEi%vdszi!EkG^d6?YZ=2{Cl8+`F5d#*bn6q16xaHevyoLEA4`c4Y_9ig&ONzKSy+MAjh<*xaLYm7|x=SKQO6awK(y<!!i(b1`~#+<{~rMI#(ABNyVka*4EF@OZt5mvznk7HdKTqNL?f*BO^8QX$0ZM!?N;78TG#KrH-uD0hfqhRzo;?(N9^%y>UT8@$~=1V8H`(`Z6N`pf!D`b-o9MUw7bjE|`#GD=cg5h`ynNqG8_MT^NaXAe=VbYzELbUp;mL2|0k*eat4+{uTD+0~{?ulkTvskK|EU%W2ldv8OS<7qu;U7hG`pDpJsY0E&wM$DCQhDHN+$x3_vtvw_*G8Kz1g6nqrEsEz#Fn9uFuY8U68d4b-{i#JTY)5mAlrhYx7SrDt3&xiMKBWPYFreRX<+gex~YJM8C=7q3VBwI%=894*`3Gtot<J=B;#S2R~C8t`_WbdEsiyGf7mb<V49KSl%Ra|x~+lyfOe!iAWoqN1cUAYh4?Ac)3bw6VH!7bKL@pH9Dd%(j>JG<>~|$0##>TP{4)<bws!C+{<Zx!D@>@VaUZtqRAl_Ry!90gl|_A-PK_Mw%Lx*K(~{8i;!=_D*sRjC`{C#73k)%bfDmR8hw!WvKERiAen!D&6`)V*ryoa&|IR9tgt2fI=NILHDW;F?MLNEJU(O^#GrEN7Z|fOYK9KD6-&7JD?gRR}fFefVa!PYB%+L&TTqRLK`wSu?+p?-ERR)P^0;9E#_31l~Z7iar8unmI;c2UZE**dQDAbiZ$&^wg_NLuvKT6Lq!z{$`3kd=c0xbd&zKj{k?UBSRqAbg_-+BN8NCXfpyyJ>WA%9dN$qm^x1h~z<5X1j>%JEhHXO@{=9`wn*23DyajrZ6mkC})5QNrd4@)eaIke2SM(9JIx7CA5PZftW-RgIYxO8jkmhjCrDd*{Xd{n=Gi<akFNK(GV%Yu6awFu}-26i$Tv_}!soXnNGz$P7C!*7>k<ay*Yw-g~&coT`F^sEU%3mSm69xy;*E=H|Rt6i$r3uG^M5-DLdCSthgRs!k&lUi52%8r)*Xc$7&}>FykRF>mKd^5pr<w<u_8{3+T32cbu)J;(qEC3Gnv6E1x(QIK%YNspg5yAsQXZoPX*;ha~aTO6O<=PW9#haI{{S9G77?@3g}@qAhVzAK*8od}33NtuHE%>qz!;tGv&HQ1{X^5?=UORG9AuP@f8U|{w+Lr?jgh{m&;VqdmgAefSE2F=KzLdJv`q6iemT{=*RxN9!3<$kvvT({o4$`DdWRJaxsAd{bj<hL+ZNPXFnb6$#_vFnPM2IX;rnLumEA&1Ha0;XptSMgz<I5WYh2M>c3DWs*mSI2(I)TN%`B1t+fqw2HVK?M7QO&^S<;z^3+9X^te)ZuU&DxD2yVjB_XW@m(FC6YGJROe=lVkT5KLgIgTw9Vrfp;6?34$^!tMN*A4P17_@x7L(3U2VPuQAw;|$3~0ZE#oV+s!5^~dTUqT)08K}k^JWqjCN*aStgrVMao~1QY)}|-}7X=CwA(m%afuf(MHV}%|?%NqG2Z{9**fzRgFB8W0E|M87m@aLXkU}DVwX4TnsL=K5Rotkj11a)63Kiyc9~hm?;qa3wlz=BE)9%<m*XBX)V<P^V28pbU8u+NKwpb!o9GOHW3F=18qh&8wcA=51I#68+uqIwY;!+(6B@(ssbX20vf?EY=a^w!lFtw4s}|uItN8=LTmpcdfHYkTU~;wRfh*y7&6L?WsMKdsdSh}G_Ms(%2Uj+=$p{u32_|$S5`B$0)U$<D=RLr^+YB5=Ud`cwTvw-)kv#u+NP?Y_UDBKbSeHq=oxiVj4C*2Mj8oIKi!H<^isTwla2?JNh66*5fLQY&gg9!P`>wh(Pl&g8OA3seU}2h?fwyN#@UPiUcEK5jGwn;=(5+9<35%W#fm*Pc?$6{;)DANAwh@!p(8$A4D8?Kg}*Pc-fOKC`2OCRF^g?pI5$h#n>rFt42gU9xowXr7bx{PFXdoI$Pr$z!zHparapg%huOiO>F}`oq6%`wzrRP#3+IkFX*x)NR2;R~J-^K2cdf#wGEJ+@)Fb?u&v-xQ)M3)ahno@PCs#7NOT`u>0R=FyGh9Jw_^7XrS$QS3K;+*Y$%P+zCYhrQDNz<dEDl=vM3lbBrE+nRB$F*eM2JU*%gLOOzHQ@ybj~@a32O!fyTuW*XMB*HWtBOhPb$j8_^;dfghS-b38F!vK`IDn6v?PoK70THA_G$Lw5dsziHQhF&lqDoKsGQOt}DYULW`llb~Kt6S6yTSfym$QQe9;S`>V8mt$i)g>QCmAu^_a#iq`Z@7JnIr)pu1vwMZ2$na;aaX&S4LZH7Ef$!rBw(P(0(BO%#<L_#_|LVPGd!axSbV%WxlE;qjMg&S^82?x6{*d@Gi`7YJhw_)VS9LC)8C{LR69AC~RZm{b)?;;bGj!sO>Odx|J0(zCIRvwOqXo%1dkq?jl7&~^%w#6m^Ss=t+dp0w(?(PY!DtK?BOU*ECF|y+}2jlsvyl6Dd$BvNDd}Nsu>&m>ElKFTm9u0dTp{p-CKcd5B3H6F`i`T7Y-I)2Yg@^%%&gMgS8d8uT;Y*N0bnd{4j6z2ZHU$W5MW`out`g!$X<Zhm1S6EN{}t~8kzVjEywr9OBo$*^fmH($oULkAz<?dfer5>eMqW`YIR8t&{LA9+b{QK=_;Q4ZgT0r=1_%(312(;gJe^!PlmQ_7{0xu{pm|Ju&^jRMQ+=N1VbZyE{9bKt7*?ERS&ZyimSq_(<#J@WBvlIw3(E!8DKTAOIDU3;jPCor4ZZ4>B8D$zIF%2Xjj@Na*o@Ug{Z~s#6&{aPX|9?rCOSGDQBH2ImM%Gx^Cet;!(J%=U-s&Vrh*f5EH@?5x+2HO9WCp!uJ7*mjl7i=X9;9?xRIh_WNCeDhw!r4;^lp{m?KBot81-{?pHg-RE+(VztmNSyvlK-vuydi3zx-XK1H$33yt2Bpx415O$;$SS4l4>8MqBDr2BSk=}_+acQfQwmJ4N!@oGz6-p^%x+zKJ?wt!m3mdx-4U}1SBIz&QvTmTUVA#l!Y<GE<cr*MCxmJJNJamnutRcp%Mc(JOK0H>;=>3mL~YRaPN2G#-1XwLTmMy};zqiTU(wed_aBBw4y({-Ru9SV_~AB^CEsA#g7=-@dg2{fU{u{oiRBcjBLQqY4@4i6LC)HEY<CKn|oTv|rlUl-9@I8J9y6$UkRqClaOCsTEvj-6gkyo{XCoH+5&5K&>cfOt$Q3;`ZxQDN{52_aEAH4@kmSpWk>0SyRueqdxo4G}TZg!d#_LD*)~328^8la2>^CnrzmwlaA<DtRb(AnCcPsw{r_Wm$hlyysG)go{Q|2~W~k-K4;h^i<O(1kH{MWA8r4{cgRi7;Cqqw$yIjAp36KA{pCA^d8}Dxi@d;sP1od%(jKBa+=p8>&M!CcBxQ3yv@wmwG1t}G+5m%y;0%oJB;6Cb!sHAcfn_$8)$m#eDGc4C<>&39&7CAMN3V%0&TB_T}rH&s6<*<ZvY4=0)sFB6ciGO<l%TY7>%ZB5U2h0pooqMPy|c@$FNZt8KPi_gp4GHfdMjLFc@e80AFwfFRJz9a2W19<CN(Ykz*%iLd@9H*1Ja!YAa6M=%htfMKf&kdVrCtm0%J)f(bsmthqvH9_3UrC-;9PhedPM@t_xNd<Yg5yB<_aLR!+H!syO}MDpb>@itibec(g?Ko)RXMTRPU5=}93ioM0<UHuaz_`>FE!a4r_Z1UZ-P^h36!IZv*%Quq?vtiTs3Ec^A+6i#R1aQtaS1*LLp}dnLPZpEYk&M1yszAOZA_T-Q?q)`ikcZ7-3rsjIXJ@#Ot6M~&2-l(sm8aI8$)uk%hH;{!g)%j#EA6aCk-u?<-~7;m_~J66;ed@#h1HfOu`2m4XH_W@G4WRnjKqOKD1ZJw6KsU2=Ad*YVbQEr@8<S*_1B^9dc_kR&D>7Uw&3hih{6oU#BXV3Z)+b8F+}^u1};O`^g?_dP=(=!7&`Vjk1z%vQP0;haOhuYnK~qr0LGAsX^tBXEm4Kcv@*2>`A$w1<>3|*+J2%zf4#yb3S<+s4pawb?8`v|4O}?x&j#8Y<#5Wlt>t9#cz!sD@8H37<I+w;Ae(MEFq`H-B;r^IzI4U&0L(B{8oYCD0z;|TAfb_<#ud0u$y#gd_5xEX0k)K0GX7Y<xF3&KVvjWo<~=G5#4VIq&$5w{j&9(FXook97r=49J($1`cnLsuXc6S$Pq<hv+87e``0-u{Vs;2>f>btdV+m#FBtR!mWZ>_n{aIGVfQYUmf+yDbK?N+$MkIvd1ls{)U^3H%1zFNS+J{PW_Mmk6t>ZiA_tx&#1vqQ7eP%+K@&scL{_lz+&}vr?nN;;FyYWD5qKJ=reS{-tBnnQooeJtz+MZcuSZOjFGKgBR*$S};kkM-gc-r~;g>JtAeCIrUhSWGJ05qK~npk&;CyQZI{oLT8=Fdnq39B>P6O4&sRaE|UnUPO@z7PU}g)jh+Bb53fLut&dizsVItgGC^nQ3QXZX!v7s#en<2_Zz^Sd6s&D&ltvIK#+F<idQk70WJr8$Zp_5y}bSxVm-0k5fEsXo9vd*(-VkL!)Wuy%$iF`8%7PSly>T#j|oV)Guo&jRMro?N}0>yxUuO6hgY7(g7Nr>Al4=&?y-)VnDhRMRH-s=pajwq2`3}q+bTw-DF9D2<$gU+kKddB)rUa-oOjdW)uemj$MvtPA-I_1zj7XLjVIO!EW}aY3sHet9Qa0TelAZ6{O-D^ZRre>Q$HBKybPvt>vXvgUV-#1FC;Set34nEFnZISGQ8|$Wo7BNp_k6_&I|-QEFM$DafH`L3AyP#~^z1&t7pq?lgApQ#C)a8?N?w#1TVyrx+Sg*N;&R5EZ(+zE+&4l8(RGaBwLB#GR}k|Lh$%7_?>6OPly~GHr@9Agh4i5x!}Qb_+i2C8=syzNB(UM?Qi0NBpRY!URqqZbjcjvR7Vgi#1qumgY=dPS1>_Vi)^9VJs9e@fU<(jl{<Uc6%Jrp3;b@wf&CsDel5n>Tusr%)E<=`U)QmgKd?VrYs5qT((*(U8(Vx>`;*KVemBP+10BS*rD}`^0q)?ipKLnehmdvm~u`#&4LY2^v8a_hJbbeJhnqli+IOC*9^rv2r5_?CqhlnNm)SVhqo^0*mW7k)?cZ?eA8~Sq;7ODXUlFW7AQ<C(;$#o>@Qz6md!2#kql9yDtInjjx%Kx6R5&m*>xLM&f*%Kk9W6)a<9s1<PYf1RWSgZTqJkPrE`YZvKDUT0-Hv>5w)iL*0Azc`M_~4qt;_I8fI8GwE!c(8Q}C=X!M%5i>keH9%S*fRA@Ph2G)a$He(=MnbIeNOG)jN<wJcu6&SotOl^8^><(io<{YAc8droI!j4w@^NY%qYieFpDAf`XIMRAYCJ}JwmgOa@lIpzRrU0n%n#87AWVN@cqGymTY?=4DY}jh*PR7_*r6O&UTvmA*`e+OOUMu!n1fV;`trhQ13i&wbW5?2(2G+_|qF;LjuLjneR2Z8^9z{ii#LUmri|ll26I~aldYWz1J|Fts<IugLr9XOjg@7+k?KTT70gu~jI^W82{;ixWdwKM-F9eGf_sgB=Zb&P=&sGJV;j{aEAbSsc*ut^CTLDxs6{_oUj#eCD`n(HJALE(tgdM?v1uzz}gAp<lL%qRFOH1cM{A<^25NVu3%p=Eop2)equ4)15Xg)HpE>)#z<P7gByK~?iK=4*KmM_KRM(KH`PqPi2|3y?*)>g(d9<I=r<SU>w7e@?WWd1>Cfg=Yn1)Vj5&XvOnwX*0I32_kMq_L;yo&3=BNweYD_75Vr#*<rXW0A$cmd|NkGQsoEN{%4Sgj#7&XfwhFV|cSLYm&qh5Shg=_3ouS;=TG24I+IdVf&5aPD2%y2C#(>&+&DriEe%ZVv;<%7u4<E*`2|n<DA}I@SDb=^IFx63E8r#jhOg_lKd?LlhT4E>F~PA(gp6Cj)Ovv$d&KabyK-?!l{Z1pl>RG&l};%o8<IRl;aFip>3GDqlgtsnK!vmtxuB4TWha4e+H8869eGw=5O*T94Eo38Rpa6Wg&P%npPJXdRGN0cKPkt!KLpk(bOpBATv-X-iDTt36)5${`B8%i&5cEOgKf-(^i%y_P_oAUmn^TLR}N<fXuKoY?_XUe$FiqUQYsw#Yy6m5$qgt85Q(5v}y)#I(EO0a`=oq!$=?CE=N)m04)U7?r!Mvpo-{Sgs90z#c7IemGGWyFAH&^+s0WLgT-g}_(ZkHke@~dM7<@G_Asp43!Cew;b?2`r3qG8RNL+#4CAXwb`%aKhXL8M$tYB`vOc8SZPs`4KKTf@Bd&YT(c8d3i%LuLSn2@HW9fxqmO<#DWe_bIpFjGhZ;zF0TX}6fXCM_wcVBPD3>JZIVz%VL?~*6{P`~fqYM$`!5zHXh<#60N?1tL1Bd<oZVKshmTqQ-^LbqvtLeog#XP~-=!LY9esp;pvy9-`LFnk<>>OqZ(XYVl$da{&b{j4u;(4NxY%O2(3-j!c6rJbZQo$(xeELUH`UJ{O2Uzo~p86Bkg6edDBpbT9L6XdXrkzfUtY+s@d{ZL$Ip;7x}G@s68Vba06H$D<0_E1;;${Ygv9u8slRMRVM;<jb$IYU7=Qx7aYv^^}_^N-UgDCO09xi+2G4IM?QwM4MC($Qb65;aDzq0rUj$29?Wfx{a3*WN#)WGXIl+tTGOD$m9N=!&uK8_1nWZ_x#Nf#7C|u!smAGeLU{mhWTG&nHkoG3HS&0yp#RuBHg9@cch=;(T#(RU3Mx<mBk2s~e<kng;b{6^(UjbhyN%;k{xki|8XzN~MwSm4$rpo*+&^)CCDY*;2o0Vwh~+<Gx4JWRpV+%)S;p!JC*Z><nOjJ&x7}gVUU}=&J1ZT+I$4EPZ_n3K<u2@U{-Tkjj-`*H&Iu>@v8Cr<0OfZ{4&r1%`76j`2)b8TcA@yKBcxKLlv16)ce;l{kWR!x(L}c-?bpIU%S#*89k1feW&h2)}7BvO#}Z-{(V~n>%(j&a0XLt^zCJ;DiZrhAu9qFm8Jl#wq85(p~pW-4x;623Bg-RF$k0y#PlwJY$7+?5feIMc|6b)xV02*h(;?dc~5XmL%dzJaOiU?du`}jp{Q}zODfFM*rO2u~@J%;HBl#R>6Aj#4(;5LkOZ+H2?@!Q;`AJt&lprO1eP?f&uurz+(0nPHuFAbGw4fg%J$At~Zc}7s~Fh!Hp<HUf6knC5%=Kx0VZPw3Cn~S?%Ns6vjB<Ka}aXY{6tRKYuwW6(~PAl&*P_MEbQvYj^<->CjWXPLTt=w@iuEAD!ptZIdQ>G?VS2i!jPj`rHo%K&8O8I|+X4vN-Q(X0POm6Mw^{LIf4-t=>^w$&I`kW5_Xxghj}oiPw<~$Dd>#b=ED4&EPG{i4zh{9j_Gl#N3R#3i<uZuW&T>DNU*BJjEX0+(`6qaO4Xgt>fj$A`v}?j&%aA!%Uc1A6~Da!Bc4q-K&vRx;4@yC2@w=a1vM558cj%G@5yc9>Ug#$h_ve+jEP}jBh0Dp|~VHeZ*fwJ+~dfl3`_CPxG>N_b`u+IB28RxK&23vBnh^iY|yyRDMc;dq7OJi_Ap4q6NW+3B?7*SNPz9X;CM=oamYf1lR3veL-M%d<boAanQaRLPaEoLTZh6$cZQ(MNAHnQmuT`t-+)BPAgs&&#yGe!UvnAf4r9Q7aCt<M|^1n3nm0JR}iQa3)|j(uL`XYplzKJ0KHNj3m~Hl>*zK7yl{d#$!+L8caP7B`sUrCIz<|DSVEz4xD9cnmMR352ct&wlq0uJesyu$aSh6wG5MtFW}{zgJp>P@yMWB4B{lS?)1Ii>bW^-&;vfA3gN@K>X#yk$2#Gk?n4h~8FEhSboU|vgjgY3sx+z2P38~RP9WJrC3}Ixg8g}{#I<7u%&UdC~W4x8?<@l1blq=p$!*9R;DnBnj)q_c3Tp#CgGw36C9zUBFcAqq6j|IwV1-x^%2nt<UVRmX)bd=G5T2OR+IPbX%ov%_Gjjze;ZrLzK4KR1Yd;f2vCFer)0JH6Z%D~He#T_fS<$Lzq3Oq^rPM=ie5wxzSd{<LNW!U4BqJEvDciAZCxoX9(x~l6#Xe)#j4G&bU<&BrtS0<{W5K>^xQ=*GeTT^%7ZzU@UBQ2XS_jZ@v9x5}e^eNl!EvTD{sMtPESE@Al+trIakt*bEAEA7NJzw$Xtwc+|wuhKH1B9NpJwOmOM{IZK*P0W=f>rstBL-?Ap1j%j$M{j2Lkd7cO<o|aoP9qVeJRfUGV>SW8&ATv-1C0CrBuC9(`;M_zIPKH6#AJDHmY;}>s3{FrySNdKm-sU!|9hQRuSIY@Q{hMw6d%=RQWBj!mM%w5@D+5vuW34uAZUHPm4j(74)!lQ^2W|8^QYKcd8)Fq$u`J#u$hLg!`2Qn{g7i9&Ve8Kb;N{hD`=^Ka*i95Ri@xS^<q)*Oex_deriX_SSy%5c>?-Y8PSn8fEc_KT{&?-n$f9MfPR*^ERq}Xia10kqx+|Ye5C4+wf-tszBIt<8b!|hbpz0S7Xg9UWX}Bigm^rhHu3yGIorJWwJeHh^>)1KrlFcA8A&#*nqp@k+gcTvnxfbqDjQe`>)3KK!4a|+X!lD;>oZ*UpK4*iWj)+)F7j7ac?St95*2`Ny+#!po;m?LONcX@{UP-*76C`S^#fhu}j;4%jJk}(xOh^H&T*>k-T1{NzR*R6wFftOD+U?HR@|s!S>H^dX9uU!`Ma1c-lxs-9%44vWMU^A_8+Ox&w{8-h5=S%8(+m8c%nff>H_!mBQ~bQhAlw5cIy46OEyzu=qA#gcG#^4!kB((DT}*L;~L(oZ82<Oa9<qfG3oRyCv&siP)q&xa`D|2>h}v`Fvsb!ryG*<BlAvC4-i>A*6rGn`YH8NPrHUf~UEDB|j!vX8$!x7PHvNB!;gJI_r-tgH@p71B(o`@FfFci4+*KHV13Cyj1Ia17LBI_wZN*L+how_>n;zH1<LVt`~t-T1wrr2qOmpP;&z-d@~q%{C&&e!40_w0-@BM4@7{3g7IzgU|(qJ)z|Cuv8LvAlewwT3~dqFb5q5)pn%GaZ1Y-316ih#Zbmhj)U1q(i=azBx4L{%^9&K@NMq)T*{%6TI*NTNkGqL$SnXjZE4>q7A8NG86TI_%>p1x+a8;(eoQuO8lK8NRh*34~diz`|@u<8qZ&GsrCUD$Wc7BJhUSq7#x>nvW;nCY<cpf%de)BBN!DY9mc|bIHj437B+`I|m;JjxVz1T&_{N`BhP-se_Uzs~(dutQ*2p#};mRvK!_mNPi)MWK%`zJq0NCOGAdgcFtK+9^N4CZ0Iv;wi(t<L-|0ERqK0a6T4J#{V}H`^yls9K>pw;`I9pvgD=D4%VZIA5Hue5D6y)EjQnq;69Q$<c3tUovCQIbCfJ_m#OpGCyK{vLHXiOjrWBdq%5;q!_Q=ZT7czWI{95Xbvx^ZqYI`f}dvT*y=}Yx9r2gZHM*=v2R%A0IhdJ-)^~D8lk#|eG2|(L_(<C{#KH%sp3w6kywFO%mGfWEZiK6pU4#48x$ydXIqP*@2R(g7e(9{h?jKIg39W{!3ia}pIsEHo1Cbpwh=vkBT9n$K_`#@(J&JAzpDoaV~B-f=DVuL+}w-1I%Y8tfQfn=B^?qhyO~G%NE5w*GA8WcECK~MzD~IFGJxX4HS0v@69Q!iCL`pu!>dVr-WY@xs;WEd?_Jb_pay~l>{Asn8H{Kr+U;E7>G<>cp_R~xDZcC3AH-EWhIHKQJgtyfCQiwtwky11#6ausx~;op6{L=pr2fEHXp(4uGbhULEW@||e>9&u5}g4~Bmh-kc(dvSA0_KdC6UlNnoi+D|1X-*?Hyx}pEmvUF3v?fH(lgUWYk+TTg{!2H@_}MM3WjJ#ILkJ$%fI^Mb~Qw+9z=+?Mm63uua!eC&9!oPJxD+h0F*FhF;Cg=MYNi4)c-u^@*9S0YHZ8^G~yK(G>}>c^5pT=Sl#e$uK3>#e!coRY$vS>@indAV1ge9RxH4pXF{lfyy;dDyXih5MVLB*c@9*K3&rG&ic21QQt9)vK9oRbM^y@U7;ga@9!y(K4R9-C>9?&dp|l=xfkYy@cxocXtdwH4c-dVg^p__2N<atEO$356ak4mA$An{Sx0(;E_u}=@Zpn>`xc4-t6fhl0{%-PnS0{~``PhxnQYWl>P!2$z_yDLY>$t@R=4LE@ID(z%SNv#g5a9wUwvMje9W#F&mmSTOk(vuPQDe5^T{7RziswqA&G4{Da~=vI8V^{E>n3opHewD{<QjhoZp4<IBEVzHw;^V`X$PccS@eD6P5poeRiD=TG<9&D|2rrc6nJ$9<x3*IB=KPi5iE=&%pX7M{(CUy6y2EZ4-w9&uspXnF}fn`7t%V@aa2eIsZz=zX6(eq;L8A4<?|V13=TQR`eWXoUU>YhfJrX**)(@S~L(ReyJ}24<V0TL-oZFMOJdj#aFAc8u=BCT$z}5TuT^}ts$)xe#9=uz|`?movy--W!S?a@OjaHk!chgnLy^Bvj)E4rH<saRIet^&biW`1_8K2`lz`W73EP0K)Z|x;%nqPxd+QXr`(=D!C2|`%yQH-RH*cSP0Xn}fWY}Pteb5PC?Qq@dz7;FU%7YkO=qc?(|e*Whp&&#N%C;Qo7(l?sQ64a&_T^wR~+OJ1m$7d#8{(CXo+jgT%f8FO0F1`AGtr@&n7TOw{Ifq9VQ(j$Te(PoVf5Y+Dd_^Hn8Z2z@<YuE5aBir|^*rHZk(=<kMU(3Ys)@za5%}S5GK9-f46&^iyr;8>5c=UlYVVjto^0&b$}#y8e+Uo0!gX>0VZrKk;{n#X`8Fr_fxfV<3Pf`rn>aX(c_Q^z#DF>|+T!b@TcF7DKf(0pvF2w7FI~Z3zyD=4WbOKRNh>ODX*7pO4>wQT&5Gs3-CWYxhSIDb0hFV@rWtvwh`+=D%;WZVZR>A<Ag&1$uysB)JbW+bd7-Ptnywr?!s3yX4g_N-%#eB!sAi<bwL02e$$#Q@te^qALlj9>CKTU9#{}4FNfO`yemolqc6Q*7uSb{wVWUNC`y`QG&~z6e8=tCwU$6A-b#kC`cf+g#b+~NFy%<KbuM4v$(4~;q)WCH9dpj^%7($YA*{ol64CI<NU%oDoO<oNsK1-F{2c-4IgW?=cr4SU=C^c`j7K7y(+LKK&DkdOQ4UE<G)zSGLr-E&R~faWj#!MUr}qaR?jl!RHtSPZd%w~fez#4UoJ<r3c?h(7(iqFag5jIb7Mf$&<p1-Wo#Uncq@`cFSo{cG0hddv#^M%p@W=iWCn^X&#cyanq>?~>@&$N^vNWWgO-7ruYrPm=Y{I2!N?Md;`1jt9{t!lU5Bv9aDxx?9>{2fmd|c3XSH(=gXilQoOM7<!dZ(je4g!W4l>!%{XVZN=%=x>Eb85^>h7wsY_7`lW5p`AGctWYOH!Rt4p@?*XJCQ{k?g9IQSGhWxti_E$`A96e_Ng>(WW)HA7{r6Y*|u7MZf>ADAC&{i%^Dlzodz>Q{DPz4e!M8R9l%zRE9vSP7FY<8uuidkaFe%d6o!?riurR<}BXacI!g_4ZFEK6A85br}AX)43-`68%L9o)i%8(%SnI@$Y30G0sCD39rF}EVE#4O1bhIpUPH<n^^S;QCWsnT-r)N3doCeqFSLec@;Faqz_G3JH^JiG51kx65~2Hw7}GKMi$Z7LHQuX^goi8gsM<oB*RFmTYS=>f9VF4o*rG$+j8Ce(f`&;9pd3o43f_9--TCbq1m+oOqV^X_a>hi+NC;3Io$_T0(5nrh_$&<}z*R<;GgJL1p^LuV0(>DpuJM>w&29<!B_W>m21ibC<dTM&Sd1MVAMVRcs=OetPAqic36xqt(OdG7s|cuyv0BX(`he#(yz;vHJ@n7=HB6X_#w|cwEbFanym8usTg)oI!bWl_i9XAbegsemFu=Ljtv1={7I}Jn%^F}Yq4{o*UU>r~Cs1WU8gnr>5eDQF65kt~oi4Q)zNF!xkZzu-`(-ZyL+XhpwDdE3TygXlNrnFOz8`ZZil-y;-j{Ywjg4Otk6LT8KR1HPq^)t_8qF%4Up5A1$1Ud@@4y^GD%JuZ#1c38sST(EG>a?wi@xo_?(`^Mx*2=x>}s*IJUO}2Ma#NySW(qkwgL}krW3NW5kCbHPy;h*WFz1e4ghGH?f@oo40^L`7P5RO1*PI}U*X+Ig*^Or!X~+Ql|y3`MoPM+#_=6`iGD2QfW_FUhGC8a>ifePm(JSrn3c&_62`C9#308mu(e#5S)Nr2iUi&!&H9R*^Gec>2iYNJzt}u5`F4~(^LGyDV9lx#i_gwNa(kjw8ZgaDhAp<)a272?Oe)tghbqPGg`*K%09(!JVE`OlILAHqpGm3Xtqb6A86U0#Pf$_wFr~rl)zPND$n`UN>}zx@K@7!L016PouFc!I{#V6|p$>P79ye)%3&Z$v$JyW~LX|ZEI~LH4#J@5iuiFMB1k7W>P+ibU%#_$V75OOs8&L?P1tg?4fI^`bp5TfF8d80es~*w0C+tba0lZcGl<Cj2(;HggSmJUrekM!AH8IzD-uCRTUlNFN>zG@rdu?Ul#(}<c`@9mDV}@<#`;+IhN`fyeXgi3T(GVCxtVIFGM4VLw(<qovDb(kVULC&f2YAfr)=Jy`Q5DdG*JKV-ZX1$ZWxBWm1l}U|PydA(<NbIgG}z)EwUEQ*p-5BEdWK|aue;8nrt%8l3rnV{U1bDcT_>@0d*v6$b6B(yeoG|&Pf-0sRC~b5){i+xDi(&L>x)O3<HYaX5bJy%QZUPBejQcGMyWp0G!B`nmDxw=D7W8wh8|bJt;o|DkeBUmo+6Dk1=Drf$XQ<$3lZ~RH5xeOb;=*M#(PFWGc(PgbmOMG)+ZINi65SaHrQW`Evc{6u(TP@?FyzxNch04pZdIadu>>I9Nv-R{2;6S-TcH>OE9yGXF9bF#M&V*;Ct7}$IY`{cHJLLtOdc_a`v;BM%vqxUj>DRo$J=hc^k$CkmGP%>9!JFm^2xZ_-nDAWaS<GG&C0~HWA|`Gtfl2>DwYw#<uH$NvE(%Z+RtPOanqP?8<_fg)-&OTXIVhXhDt1AVq&hZI5vOXXC^_qQOtE_wdycBt~MvJW+ibJcz*c@O+qw`dr6IcgtTSg#*Q1^OH|?+fH|Aa>IZB6A<#hczM2`c-}g}*`M8E2eodPMW$wv#hUI<ux!J0e;3m-8-K25wz|a&$O1EU4y^+NX3+^u7)}#<n)p&9;!B@uT{LH2f=tx0?>4`3QMCklfa#!Jo*s!Eex~S)+S^F!!QyZnnp_w#G#TN4@47^KVgHJVemli*7o#sbWgr0P$XsiJ#Agu_r3`c^{tTHj8~MmG2bYp^1Oq3J07A3tnbz^JZLP8(U#G#a1$kJ#D@o*#|A3tKyG*Ff_17>GfPMw8kJcn6wPv}j&J$mvfB1X%<e`^3II{4=&&KJ;xC@P;!@@auqR{zF5K!$_(Ye~`)W-opyyDDzbD0Q8MgsSlsjGv)MAm&q{2{r0iqv$prHmZ1pBVeh<Vi{IC0#j*SIY~2S>r)<Q;$`ZN3Bzm%37zIUcG+4Re8%?kOMC6n@f81fp7#duGINt{T7D2&cHSRed{(+rfPk*sPXNL3DolZ)Ci9JPXF~?zSV}*{~r}E?F_H~s_!14?`zx#*LumcKm|UOH;Nlwv*Tz5L&XFM^184HKgjpBzR1DWI)D2l*E*Lv243sfQsLSLnsY?xt`a`25SVm>fNv$C*Z|7qZLVr4FWur=Ia^cH!z;s(H&=!u{Wu@lpmYsD();S#Xs`&1De=#t@s)=Ztl_S_qc*~a`XBV{%yf}?txwX>@K2QS@;`NlO%}N3vIYcMUvsx$3HLsz$HUTAbfF(i)e<qiUorR$z>tFSGe{P-9JgjrO734QKiA)x36@64y7a4QP1WjbwF^;$0CP8HLI-r+S*Ra7J&_?+B~-PW&eI=yG|!)z?1i44v2zB>jcqN&lbO27a}~6$$mh$7Eq5@f90hO!2@=G3m555Dx#q6Y`8ryqFc;?}n_l-Z(V4KGB6QMe^xfTWXeL*kR*2j50=F{T(pWXwFnQ?2ZA<U13&yVf6Ef+z9T-V5dv?%M_x|FN$BH~*4zY#0Pl<tCCX29X9o$o=6eMF<yfJ@psl>p~5mwmfV{(ZY-~76k)8`NA6D;f-7j^=X{e%Pg$p8HDb19>(-3q<7+_Ux)5I36pHo{B4X##%eq@Xp%noe~e+LvV<Dbs}k$<9FyCr_uQLcq|awZk<E;Zfe@jKrf>f|mwmWt<v_DA3&4Kq*jKD@wJ<{W9sTMbWT}Do3OTs;h}Gcw#Na3=c4&UBj7;*JNu=&+(XNtwAfMOL@_+Xp#Syl0U;~hf9?wDVaT~gc4S=Vipaqay;V{P>C%vjq7?>Oi8ENRNEBBKwXlv+4Rs2W_o9FUPR8*Qceb_r5S!e`h<X9vNTYd<4W+db0NG{y=MXe>U&;b%$I8GrR7njzE?hknPd7$M<@=Tmw{PT3GA{Y3-%N-uiC?T@DTX5r$(qaVb}!C%i%bojyQvM^Ed3AU5j2iuF7lLW^%#`SGx16by*1y;WTVDW4tFoUR}2MY@$9sZrqe3nTx#;+nBD5oTY}Pf*slzGL3|0ox?KYI_Vee^VC&2mE1F|N<=h)H}3@!emT<Z%+>Z~E|e|AgZA+Zc{oLCUVKvBoTP^XN?6IwIUeVpTxZie(nd8-6esidBqzkk*wxaVn6-L;ho!vC3|Wk|3b209LBTZZe62m_bkIkI3k%?2I!!1)TI*6jYqjo`^DA3Yx-!r>yf&C|YKp-G5{b5aZicZ@{6dyNMKX<vVw8(yg|FeFbe51U*6Sh)VTc35_7B0+fjGnuX~+tHA-u;Fp^7i>g$eMv+;<@*+$n~Q2=I|2Bmbu>(0FkdB$-vMFFPI@s3=ImN-klq^Fx^X^3IdkdCr!fxo)<(2k}}9^R(qtOLA6dQVeWzOYcSgd=j(ohQyBC`oKbL6e~D9nxr1pX+V#Ah7rzrz7V)K&v(RC&Q(XtBkL9-A26nse9X8s`8)YkW;L9YE1oDmY=Fk|645{4UY?%MLegsoO54ilB?Cd4h5Snat<RvK6}PH>34{b#CRIE?T;mT=q=5pS-MU9=0AumePRi^D4L&l(9@qm~c$7ET8tKCh*||DTKP&3{8}&JnANePAXNHg)w3@(}U-^-8*?s{oSY1Z0N-w9OYuC*T3xsFed7b7szT~mqr2Q4vD7EWum}m}g3U6e`PMDUa+TwDK#u)avA}rk2?4OKgXegg)n!Jqd(rWUM>JVSm0~}fO)vq?Wz@HoPU0nmi$ZIOed?d(DX`tUE)l5tPl6d2`UtgTj@}jY&$?sB8F`iSPPNcVWMK7xMMu&?~A_o|{-bc-dC6m|30A*SNk+rJ7Ah8r8nj}<^E`Fj|MBG!bB<ux-%8N;VDSZXA$B_tcl2OMm5jWjDjsh41u(294TudCV1jY2%qUB)LIGf_rqnqc#Q(&VO#7=TY$=KJD?vKf(H$e<&F{13(%)Q;54ib8AZYjGj4BEv<co$F=lEMPGSVjU8#({MgfG8;n{*R_`p?@muV#+i2M&IsNm>EE5>EKAE14vr#RDs&Eu#%{)>$(_2VuP}NDocwuRY<dJZ3)@phqzWrvvq+K+OeaUS%uc)JL_i3Xu7~*cq5HJw7Ybbgr&9}j+ya&0xZxY_|*0RyHVL3${yu1UxSN1m3mjg8&^crSWgcWm%>RKwCM;U^`Hz$)+#?Z^x^glS_-f*r`%+*Onx$e&YvtA+3@%UNWiYJX4Qh4hcm~oq;q>2Dvds0x4uZTr|vYyrW=!O*Dfb-!+Zt#fqT7Jm#HP6ph=AB$pt^3x4ES*45}wmxpOwkW^61#0CHui+m%r7U^d>Kr`v(}?k8M>NbY2_Gi0oUq|R*#!)E)kCTlAGFBUoYp>`4bXp7q@Mc9(}z0aaN_6q+vZ=F+>lmc9J+Q}Ss|I{6jEUY&(!UpgyFH|L#!5a`junhvS(~Bimd5UWLiH%_LS}b<Y|6BZ`8sfnGQNP#6tqJRz8BNA3c=w5@?>J>g$YMFl3IqwC^br)PLR9Q9-Q(W`Xy2QrcDBpIpOYUae9w@=#=7Li9e2TEdP$iN7a>$&Xr}Y{kMG5HMkAI_!yUhNF1s$c$cKUu3T8lVgb{It_^4UB-!oyQQ26#Xu+E0FuvJTUYw)^r+@qZ3^cIj|>VmOJz_a1U#zA!>2X3#I(V3@B%1YIcIDgx4onn}=Vu1J73&+ifGZVE<kordb#_SY%_wx-*^`~VsWvaOvYA7w`81wj<mFH~u&uRhGO8Ux#fc?+hCAH$Yn*-S_L}t=4p`sJeg64If8!uE6qs>nKv-V~Ai9*Gws~UPKC!iuB9a$-oU6n*pgZYJexKv9kAVrCAN@laKhHiT-fWco~j=wDYk`8X(EC^^quh1t%ZOT7ttd^Cdf&o%<^SH5R@9F3AWCr;G_+hZ?y5_|LV`AP++P@~V4jB^}pw)d1Tl@&Y-f49tBPKk9C>_Z(K%~=k0H*aD58ZxA)Q0e4O@4ucZ6-)9YAFvlE#v~Fp?Aod&---Q2{ToB5tx$dS4^LGu~E;~Mz~aurr@-9&Gl*YUrLCxH0X#y1wNu(wTKdfmc~0o&@}|0$35Q(bz;;$J;0O@a3kV+qv5kaj9U+4!p!c!zlEH-0r)VS=do+~tJ?8JQgQz_2VlM^IQ#?gSq}cTU9&B|mT4X|igFby+4>pPVL>;o+B=<?Wrbyz&=gNx#q0EYAYbT4&+uJiW40!0x$v?#(TtsPw&S!e3~?rOtFac`VWh8>&~xhca|3g@yXCE^Vpc6OrLa!)j+&Ng4p|3)S4_k~H1OeOR5F6FHcl;2wvk;X!7P~<XvicM9Oy8&T6E*Q1)<q~+s-{Z`e~NW848{oTF{3^noSy;Uv?EE1?~2102}u-6RCfFWlD>1S7tX2K5p?+_2_Sbr}+m6JIX8@P#%_w$gEvn&}t+Vd;sM$qu-1e40Jd-0HI{6WEw+00!ptMLEBV4A3jr-y%7efou8Icpbd;BNA+9!p)d#$0?pv|Y0q{$!K`0C0Fy>BX&8CepkhnxMsXzTZ)qtYK8mv~xNQoXfF<6R<DAj(J_^=7=ti4ntK#D<`0WaV2us?%9F22CF^~eA@mE+Efk402{zt-rFlrLF-ENh=-fChPTJZMx@~^8fhFm808Ls}h`{FmG@_BMak3h7b5>92Y+F1ogX+B2*FLuTf0yn_L(se$p#^X$EKue(sD~((Xm70dSmS&^ad`3wkwOUlI<XIA~E<TxerF&EBbzFw=PGE_;$zUUi$-yCnf=-ih*wZ4)!M^#F6w{^#+5N<g5drYQNK^P&Lkb3weNU-Bai2v|wv2@eHyNv=jpuWbv1ohstF#!x`B1c^k6K^9oRp5Wb$2I5Ny3B<$`93?GGbkKe<q92BT&*0z~i7IOC-!$0jiqE0e{z&^Z9%y;M~@F&(iAOip#7z<gR-3iaIM{xP1{gWIm8E-D=#{B<<p@r7f%_y-4u+JJbw!q;cg;v2!c@?w2`6zyU5+#Qz{3&5fb-2&KyB;rK#u*}|?^b04Zp4~A&!NQ<+z>~Cs|H7?zxIxiIry66NzJCMWaAV<tK?m5-6u!&aPBNvBB)M329B2Z%~ww*}@iu;A7k#ez}oku8CsW|}AENBWsCQUM`LnE;r-$FmQo5RG4VFE5;g94<XEaR32+_t1`dW@AXs|{IQrNK}qE2ShA;MvNInFqtH@(pkVE!D$?L|H@N5!Iq*D@-a%pzT8K*sKthf8Ccy7LlAp3937tbI$&GtxdPyapT;ZKd~Gv=Wjt_wW8$}+?bZM3p~mDRg3sL2nQ^M%}MUk$te1NHUtzDO%LLMHkxg8de8t5AjEv8Cs#B)qcDM69|~D@;Mps&0*KJk?Mg%U?6cBE+AmSgDAAqB=Z>(F2D@I4$jMI(kTsDaxcwWlG3oew@5=wzl!x&hDaG-!%uH2Qt;SWLS(^i5#IWb`O}*K9Mu|AY`0P&gcT-tfsEqVae#z5wc!{HVoGcN0_1ufjXhdA+hz9H6eAxy|8zmE^Z@CBA!Jc={d*LrmD8C9q*=2$VJL+`QYGOw!UsrPY-~tcxijM%|yIV299Vn9k^JdQCaQ9XR0TlM^44B6k-c8yG4|SFk6sR4cXEyZy6$u#-;z9Z5<D%ot2pnkW!DJCPLKU*~k@bz6LMzsu7p0pq)X7u=)(_E(#rIT!rV5EI!s6}Xv>@JE0_3dmh>56^r+RI+h?t5-bemdxuQ(yxPSI5~5=b@1k)sSIA;lSO3uqE&lOxAn=VL~D!HgAd>hR9m1XU7rPKQl!?u=3-!piO#kXtA_Me;i)vsWPbeua=14}UR)|3-N_CKl!l5?^26Nboc^{Q29AbvA2d6wKd?D>EmC?Y&R`sqw{iLx<Y1ZD7K8g&&wi*qX_aucauj(BaI4vtay!{@yci(dP1M#GhLT&1N|j4J+yg?OsI0`G`k}QWM$GW1+AIn5-0M1z{h`_l6<wjE(?)oCTGYHFpw5@}KRt6wTz27!B$$t%3e~A<vA0FkXkHfe0Oi)|H<%K(okLaM?mJz`1WC5!N%oSu)-%^(0JGJYibAFi!Ui;k>c^Ad3GCxLb|>8L0+%5pGS6@SPcL%4&KIA{6skchxR`PUW*Yh^Wu4t6~;4)Sh*5q%knkHtm{jOv7)T8S$qgHb?MpJ>Mk&+tJ<$H%ddCoc(cC_|C`Fm(j5H1(P1&_I@@|F4`PxFl()MqM=nK>=zby5+{f=t2!ws;oivj-Ubb1txbF%WgJ3vl}czgk^26P>J`9oP`&bouHLnap3E`OK`}S}#*gY|8Hj06Jbg{0O)D@>4TaxEJRP}&!j}RGy%ejcp#;E60buZ_D{M&hgu1y!HN+})c~$iIg>fK{IlPlupe3mSRf(0m`kt7e8^BtEPa3!gMt<oh$@}4rz6RaIQTMclzl^XiihXSpZ3T%M)Ob#;WS_=IKS{Lhg#Ya$28GHGN&wAwswGa2j`OF`lyZ9MbZa#u@Wk;BUxoQ?17hE-0{ta$2IKk!C3!kGP(rPc`=eaNE%QCA${>ZKzL;#FCI>>wnMa!liE@TaEN2Mc$OX#a{@FR2>!DW5(Avr6>CHV)tNjTIfg`2DgCtTDCuqL;!0yv>Yg!=Qgb^bGS_hUl8eWhr@Fg5yl`PmgaoL1G`qc}KtNECGB<~owZ!bf+z5!QKF_F_?p<JCwD8A@WYj1vFmn2cjEnWwGm70t|&83H<(aDP#-RY5qqw0biR9Yqrx?*LgMzIK8QB9#MlHb@sPZsg1qbWFhB`p*3l@MMq&GH6f8wgF>r8uMpcDNM;IyXUE2tw?)&G+xKlmPqW7_Qq>(CZqi;B@I|Jq6;fB0M5Af)DZKz;n_1Y+bDFfFy}TL|33bw~Mx%7bxSzlcTf8s^4?=p6~(n=)y1ON6Tqkdap9h#AY&BNUj=MbBf3M4byl|^*B*Og+1&DK$}K&gbN%~0kPq5zm-s>4k+H~nk92!&J@zusy5UnAL}7^sPK*Sk|rj&@eyk8cTWS6m?S#z^{M{O<Mn8!HWHhWQ&5yxwbtmDIi*(i<;BZoqWoP0ER(~?i&4;lUnOI^?6#@a)=0kFWADTQrdf&aPM<Kd)1)meJlM7ksC2V$|L6hF@SLBeh`erGO2T|3Q}*R$da4(|U#HnY<=T`_;7s#vD_!S2M-sw=JjyFc5wBBOUmi*afP_77LbY~LcKLonN=D`BJ%Cl)wE&hc(Lkfa>Q(+I2xO$6EM=ue=(J+z7Bf05%h>Bts`keOp}S2B2!XG}3qz^?<^)VRaj33zF9_p8K58}@;$@&8Kkq(C_AL}c5!4dwSDk!Ym1G^%w$^+OUo&I9DBsFUpx2p=s5eSdS%A<{1VJ9XS$mU4ZVpRbv-9&TPvMaL4#PU0KT;kRJwg&LGvz(pOlr9D&H|i8N`A@E+chyRK32qfhO+(^O|ujF))EA=_Mt)I$fWXIn4Zj~fYk!69Pc-0?}(Et2md1rCF{vNuBJdz3a86}Xij^%!=tiC(5S?FyMz(X+81=Md{uIsn(Kk5R8fBi{PB-&AH;QXS7*8?Dv^wV=TQOZd1M<RB)oOzU1xUdxA_%a&fhimjEunfHGr2E2dNFEJb)n~cEmFMIn-KnOLar!u4K+gKhHdv=f{=mN$-n<?)nnj>%O@*eWxY<(OF?)%2^eH(#yA<RY!Xd`$fkq{;3#B?GT-`2zbH%y`g0;SLn&os~?l#4_(!Uot-#LK>K&-eb2dH2whNN^4)`vF=zJKO`B^qhxxSDhWWQ@RJ@x!BV_Y)Pdwe!rIc3;Z}jI4%UhWgug81#DGC*XI(*3;vXTgxu%$bc4L<1&-(Q3Wf%N{>6U0^S30G`M!P_Ju%)cb#I0bo8*L_<WpcyqEc=e!7a~7quJR)X}32p6dUXKW*#kg&0B1P1I#v*@!4HNf<D;fNket!l%E)ZXtFEucxa)5}(>fkk)sXC=wJA}Y#Wy|xRybW{u_V~Q{+u4B`og&frx71x_=3*p_%IxE_w<2(g1nk7Cj$*9|=PWxJ9QZ|n&7}yU2w}`uKoenYeNy7bVPpf>l>euMTAwF#Q;DnTW5^#p3Lxr(V^6*~%4w6AqGeTKiX_2uHIO%1wC!4JGnh*rM{G#Z>h9rIeey5OIxz79;{nr$YzGn<P|aB%e_pcbr+HJOr{$6P*R&GPPGIrXsa=yxFz}pkGI%HrKm{;XV#L7*sif#LMf$r&f`%;IdVNBj4Y_s%BC6e|=<p9>=Q53zRP)m1PE-jBQ&^Bc@Vc&WquM%cWZ<>wiU6?cWm|iC*XH9D3vs^ZWuc9qobt`hr!As5Irz}SxHppn$FO`4<|T*VBzc(emT!A1GS9IH8(E*9o#K2gTtKv%%7%r4K61`#PCW6dj-)H_=k(kxL2px^afgcjO*|X%rDLsD@~>!*Uok_~aB5hH?}@OL=#!O6!!`7c>@%#q@IBD}+d4#1A+pb!7Wqk7K1K&-OiN5D#dOF~5ab`HHKcO@kcQG&bfU}=lPoO7>4_MZQz=~g_xUUZ1cV?x*Of;ISCN4F2J-Xnl7J*t-@3g=p$KTa?7!_*WHWu(6yg+g?>7)6qY(W;PvepV-iJu7qOpnoxf+KNB^2;4hL7&?*c#@$)~#=5gpSS;MV<d!>iqsl#Z4LO_RyJ2&joozF)Gk!oKXn*y{a1`j&0~fKv-RrP+E}Foe{w%x%X)%jKh)ELd;^%Fzmk^c1nj&**69o9xehk*$OU#1KsUE$C9_IL5OCs3SWu>Ziz~RTQH2j#>4gLyhCzibZj{5YK-KR>iT@e$yLjYy@5Y2cCkmYJ$TxvmV+yA(L+#G63sHjJsZb8I1`i<6vH=ig#2<5^=4KpBrWZx98y2gBZP;^_*L*Id-nOu^%;I?+I_<k^vZiRLFI}T;=cO{(3bex9wt&cSL#jPRw>p^!{u+Cg?0z5+Y*Mnmd^);k*(+!$e_?$91H=YHl+2aJx&X8G~)94^(}IbKsP#TZkfIkJHkvNqd>o$=ijH&{s`?zR6s*UVUk5YH?HYA?(l|diAhK!0J*l6^y6$l$WGr$1^S$?Xt1d=7sTAvU*jVhhm{v7a?=3^SoikUhuOAko72yL4;0S5NUyU+fGx!;)&#?Wf=SKaI@(kgbM-fq93rFH7Gv0<M=PwIfJt*nto#J`x8fZn`lv*?!yj3t;!~LqVh$ntdQYd%Nfm2rQUGm~U$%2I2g8mcRrWtk&m>zA&lppFU_sa4Z~h6SB;{Wyp5;EQ6Z~AKo~I!MS{&c|Q^%^%o{^Ze>Ej1IYHGrSFmzN^NTkmV{C|UUfauXzpVW^mZ}{ny@u8laNXnIXmv5me>>lBm4mlZHjLs21hQ%^J8E0lym((VpD_vTUrVQi!(_GS@YlpS>&g~O%2x*JLVAvQ20pB=OrxOr|o>#->xVz#leWvCxDy?g`H{A^dyDz{as@4Q6A?r1rM{le@9MvDxHxUED(!+G^g73|PMA-n|O~3E>eWw#{JqVUH3OIzDY+UDdYsnszEA9a7WX>Yc!CyVPq*N$bu%$4~;EGdx)jV{DM2DA+C!7<8&wk|)JFw<e4#<>vZW9xVQeB}whp^0B$$rifriNhv@|kiL@V)1AKuH^hMR7S6HFAG0Za-EmHWMl}!HP;aN@h0t=r(t>>9q#F3A`R4{#Mz080e5;n9J*`glKH&CTt@vSIzW?N>pcrYa%6OA0+gBGO=6tAZ3eB*}Zw-KfBR>SA{Y|GjHp}rx&Z$OhN;A0KkjVReX7;FTWJ*!G@5AWEhx!&#+kG)X2AN1oQ*8Xmyh?A2QAUcCIYNr0LH2*kETH#RVMiYXL*=9h&ttudXrCyZlvKxWvP~DPc<AYvNF4g_xwCa;MVK52LybEIV&TVZ430nT#l#3UlBv8aWT8rY@}lh*4co%_15IoqTVP)2>NVm#!)An%HdIH_!ohJRv0MLtcyz^tZ6(+5nd01XtI+ER*X#vEQ!nFm-gCmH`6WIXW|*D12yZlL_Umw;CsN2|A+XYs4R(^XN5Yk@x#6lzP_|S^+r92)}VXa~F*~_1hEvSEcE2J$<$!&MB3i`FqO;07q`)2b5`>ZBNf9({coSxjmE(xbj2>FmPd#9)ES&RZO6j*+jFe*2$ODYsIhX;R21R4}<ZC279<TZw9KuT!>&xiwNYmpMo0rkd~5stHL~yPw2z$QP%4e8rNew_>ZR5lPvWU*(3jBdP59e;oddza4;g^ELCXydB++|ME$JP)SQ>>MQ`rr#^6zv^Zv>_d3ur@v8wTKSi)2;(;Dqnqb5M~@~6b8V5s@1+z}1nh|k+cg^sY<zXCa~b4oAo`H$_IWAoTyC9DB}NZ(NN=CBkE9TM?qJ%ul{frpceVmL|RN?kgV<;#%wq|=%s8luNkq!5dI#TN*U8jLK+sIh%u&ox94#GUg)&#w{i8`mcnoG2sIRS?=bNhIGY*mM$;vGPe47-R+hut|y~{IZx+BFWE!9vYI_*^et)M#50eOd&*~AVGXEAExm6Km~rNj~+3ts)+3bs`8_gB873*sb}56W4K|P)C~)v>`ohu3<5g8Fr+gaY-?{6bh7Ri(Hc3j$%_L@%NL%S!HilY8{XxqqE3~<HaKqfN=_U0Ft6y>j9T_uubdL9V&tsbOW;V+pLldx!w}EPcM{cVJ_lEqqW7~}!Z3+iYH$xo+-Ov+;h_-34B2+oyEGy$kFlNh+?4fHdS|Sqkbg@$*I^c)pMo)-0eT%kpH(cqMbqMh<>jETUuyxyRbvjGy#++b7+qWqi^i^fUrWnd7Q}o4!w2amiOMF%aJ%lo_@GZfj}JN=MnEIUuCK-i%LmHy!M<@6ebDz${)1=Z7s=Re-Zflb31;HHPsM!%g=+sIXi@QK0taE-zN0N*c$~mb=8qWW|M`H#Fy{eA9U)>ESE?^@h#?$w5kuiJQFmndZ_Pu9BpLN%{SXM3>tro4)UVIF&`D)27Ga3;+8B9vr{W~TbKNAvvv(9^>T__vsHuaw+a$v}+EDZeTauyXm1Nkz*bGBgnq0%slK5E>vYcIIBNI6jw>Ey$HBXA|ys3v_Ib~u>n6EK2dMfTES~h$j0@|G3d-~b%!f1=0DKR{K4l&HwNYq-Q;OXqNc6=#gc+OVPSZYiaao*Y8LeT+3*<x5~TssL|3<YN!YfQ&C_JW2=Tz{7P1Pf=HL~ke$3a7h9!l&)9tjMQzUirBbkZ6W=s*Pu||3P~~a{YdjW~~jUHNc<8)x!04CTJl>C6hwm=$fRVTiP#KG{wN;QKir@F7%yokf%w<7kKuyTMlDuSNK(I{06Z@dUk`SvN`ISiRq~7UeS^Yo(p<{xxosp<>zvbd88EOd2Kd_WhOp^1oqWM9un?Y4bG%m9kA%R>G*Y9WH?fSCxg^7KJCRlM0}EavH$=Q1?Xf*rd%3P3Q*-1sTC$e=Jy5z<^83p%@)6Kjq6-0B215igh1aq&RA3IreOt-_Hc_QfynH{tn!`o$|VKVyXRUJ*B=yHzh<oIr)5KWSw^?=&D83vwijI|UitPwE4<-GLMKsWSPgrLlPoe?R8tW3x>xWN<DoOguhgB&Po7rEpU5HPw%<$?5dyTg>uL1niOk_><!{$UkKD#VEStg#8&#1c5tNqI!jjtOl+98L4E;G#+vNj|NfnQAiF_ylfkPb(@4nlx(E~hhL!192XTVzkc5A`_h?W+TK%#okVHMGhOK_e9WW5a=>1o=U-2>}<|BCiIL8v@MA*zbTwk|o7@@zB)B!{@ctvWOEYG~k;h_?<)Gdntxl|M=%Cqwe`oSMkM7p5qZ5h`u;0Qi7n2_fx&MUTUQc8w9P&6-H=@-~yiMsKFSi#L?mkTky?vu^w#E6c8GHUrPN%bFB)j~2Jvo!VVC*6ah}ASFQ0rh{n7IBT2Gl;rpcIm&pxiEzH$%W&bv9s4|E8><6Av~^G5cNp(lM$Npq2pAH0q}}&Y8F`}ILRFI<_5M+xvx#0mtq>-%S%+b>>-Mu%G*~gxgEF3~oc!>0iH~G5+!RQYCW?=7ec)0b`I(P(nZinnW~_tfwq*4}c+FMSly_cmLy~QsdsH7X<aCLTJQP>LVE?$TdQwWwr0PCHe41cHTp+V^%8TSiN-L1TTG<IP(CP)x)N7Cj<jLzK`SjUak;;9aiA-<k-yXGFvLu!ew~8~D3lPKd&*5~yhHM=dG(RXz4bT1;I&u^P*qhWRf@Z+PVHxL$Rk@Z!kMsc&(nm>H9-Nh?p|SZ^_~rDZy-zg8QK`|K$bCF3$SPEI^!pT&-x)9^TZYdm<SRH6Ma2P}cu7zpj(s0l52;R7<rKDbd2A=KGQC?}8^bV<*WXKrmjX`Q{rczex|cD#FwlttRLW^EJTCrvr7_KRP^Pt`Uw})0U=|NpZd#vvA7K+6%8Yb4E~kKX8g~BZ(jd`^7QnYLfXx-!;98eEK^!XY+4o2TO;lwaPkz>Jf@1gh9(%bh_4B0qX(Hcj7qV>4I^7jcr~`K&s@N2M3+e?qKv3LUN{J|juju^tI{AWHl=Wieyg5H79$N8yxLFX_kK7-g%0vP9OJ@pQ8@&eTkUqZJQqYTb{z{>pNa*>HyQ$j>)jHt@z2{MKo-@NADECa@6E1&%-AK@kcsqNb4`^@2WO+^rynmKjyBH=}Z7e*FeHb;#J~>o}H1oEZ>lYLd1d~|rJ8);{EC&${11P!xWd8xZbgadYWi7yJKr|hhqk$r$bb<2=&>6|uhuSBPDDX3Xa~y0%EfZ?@>1?So)}v}H21s#FWegR_*jVzo8QyhV^np%W0BiDRvM45~9#1^DK~BM}{luhs7GpgBTk(0EDjkc*TnD7I@WtS7xKH+Q<Fh5m)36X)?YDG`@=Xew|L5D2E3(L<$1z32Sz#)QmC<YIXg7QZk(HCDA>W7o-ZE*AC9iK%QJGhEFj6EC$Bu2}%7S>;Wqgr%lD|R2;thYtsl~!--8}fhFH!Khzw~y*NcLA~bk3FVWXcLv)v{5y;!g?kNr&maNi-+vtP@~c%k|m_PMwO_B0q?o902mkA^aOBKwdzkvLjK9-LCZF8CG52rXHIOd6FaLN$!6=fD{-K6Udvrn%i2E#T`jM#NvX0lw}Fjv*I!aWjz^$Y_pgm6>i7Fzz|)_km&=U7Roj5JQ9MKES%)<<X$OLI`yS#aep0bVp*e<@FXY2nzEyy41osSOQ>lq%e`AZ`-1`|qdHaHa_KXITI3on8ln9oTOivY-*)!akr2vy#nN6`8v)TRz+{<=wsZ54fS&y<lr4WG!-IH1*7Ddt(>Da;R|)nxQ8p$L=izBhu=dVr*1%f^Le=^4b9H@{N&l2JbfIIz`M(*U(FpS~_gq-#W$#Cf$xpz+X91|>j}Ra3E$X*5O$UzWfD*LmP8V1mUqEV(BsuH<RltR6JR2AJ(wcK;F*GTWQcfA)o?<28>BOkR+>6XEKVK$;G3u0eHgUA2)Kx;RKoEk1=y<Kk_F=!H$m@k1i!%M;A=+V+U%~YFqZ!ka)*7-IAbJu$3iWvj1m+j^7?Rb*=nyG0`CJCuJ|n{VA}OD^?~at7=sq#;ku8|m)YFJ%8$vrRknN3@BD}AX;%hu*S2D20O)=NKhF&t+Ge_2~CO*_D(F40aU`LC)mjda5hj57YM`L#yBd7>`!rF7$Vy(V^9G<Xx(I-`))7wGMv#eZ)3=P<5ptLDOKv72UKJ>AF(|X65kpsbZI*bWwUCM4E@@FYaCzzDeMGl}ulp_%o#uK^@ktyVNq595h9*y#nu@VZe$NoRbig(mM@E5Zk@G!<lany>9w8C;;d^+nvnaj%~T=!E`tO5F-teyoJ;loI#4?~qtzW8JVL})ASp?QQqKGd&?`_{=aV;z@FdyA#N{l5WDM$zIT;3jLt+(^36qdbP*WcMgMqb#%tM&;wvbA{RPoD6Q)^C>f%g47OMUCT$(jye>BLRNt=Vb?=^sskwYf}yetKHBpX86s9)3RL-zTzQ_E&UCqms^tK4WGc_JHx7wPYbOID4M}g&=PgoA29tDq6SA^s=hw$sII%fB>1UK~?Cz%_sKSMShwWnxe@w96Fk9_MmBW-YUYpRnm(>Cypc*l@#qJ8S?P)Ld@c{=F$Jfgi!f<u1eC2;q%D4vJnM*)nUe--IWBK_RIp>T`R#8iRqh@`ShX6XsMd2(+l$)hMlf1UG61g#pB_Xy3@P(zC3_{BmMXR544hDx{We=Cu>7P*11jHxugobU?H+M8*=$7%$murV@#XzR?l)`wd3)^a?A~=XH{~?}Svu?lz)e#o__|{In6^kg<ERBWtw*9c!r97Ezfg+fk;4}eQP8y&5ew^`3MAh`c!&OKHPy%^4jmXX`@)eH~`dKTU`d!fxkawAV?hZ25VaJ6VJ0#-c5PHu3Lo9UVFSG`uQogKO<)DjUKGKV<;cIunmuS&8XzZrGZzp<w>v8X3J+EE=8AW4W=3eu2SPH3eCK@2>Md%f&)%%6**KW-rCFNDRz}}8)d$wBM5jAf(Gs6r%vI0wFK7)#rCcHnnwpk4Tb*@}m?2P<Og6Qj@3DpPC$48;@-XNa@%cuz^8#UDxRbnvlbqd{Vm}o>h1Wh~e`+)!ZM=GDOHX&6DEiL=vH<;9u6jxe@81sqtPFX~AL$06EOcHFPcy$_ACi~2TWA>7a26UL8d(Zo@=61+1qkf=@&|VHp#DuMG>=qUZG57n6az49gOy&i`DB>$!bXn4Hae@my2yaqP$upV!<WF!1F1_}korMH5EIG!hx3UisM<D~24j+Rd6v=MF**8{|i2cOvF^+)fD47q1+Zk;r;TeGrKZgTW%%If_IQQj1^sJ1D=zOi?wS)ifqzz)0gFcM1md}?Gz~0RYMz^%m9(@lPA3K7tplIA1TmDN;(I&9lpVd9$dndJt7)Ce_9hwUdyYSolhVp#0*Z9#FibjXXiv#WQ4am)1Y1v5|$eq+Za@Li=op^i>F_54@Hfa^};z-Vd5j7!}<PG^c5xZFBl#&6&UsIwz77Vi)RUNQ8`lk>*J(Cif=^bmTNqG(*EfY_}rxMBWL>B?#h7jN6CGgA;BX34O1dr?ztLONSxS#fC6#Jl`jK&qUFu)w?zvK?d8$0;4uM^67f28dNmhvg(M^coxuTbl2(C6Kc2twEUhgqW!Ya@xEZu{qI<Nqhh#cx`km|#E?k#8FL>Hb2MI8n0D1-v?{0K*vdF@z@#XhHQC7yoP;L)HsJ)ZN*Zga__|y#Hsw0KOo%uKGY564FUKYLY}_5xehi@yRH30p`q$l>$DG&lr3K_U@~)OshERwrzi{;9J8ei|Ap}I-Dw_vGZeWf0}5)h=WVSa}$;49>=s=usaHU>UUPqA{E%Ulzivn-JXjzo9yE&kSDw_Q5riqT6mNCGD;Fi&nC&QR|J4zD{=GF%%4kRz^IrvIy~M7=<IHS=b0`QlyO2=$6Pdaqt&H{z?X~@LBW0vGl5P>F8;M4TLB=ON}$X&OAPH7XtBw-=m?*69vZ@{jBheA3LvQOzAC_6ue`E$nQtJ(^BjRP=;Gby*L4>v^A<}&i|lGA;3XR1`PY@i&W?V#wAgfNoE!8%ldJQi{%BFr?J%QLtHvU|awk+IppRuEqL1C5Dldbo1)X6Ck^C5?+(u$^d@L;ajlM6O2r%;FD+Ji}yT_8uO?gV9?&Un7R2i#iq1r(FD@bM^O*G1Da84>S#;kRrL4igAvW#q}GHP7ugS)~ZS#u#Xh}UN|mklQCNKJ7-8v4U2<6k11@gxlxZC|7X9j^8t?~#`o-BMTIt4qjN(5<Xck_!hG^07aB9%IL`We61Xm&a;KfLF)(yv<w?KcL-2#qw$Zbq$;0m%$6vAmzxocQ@(?jTqmJVpcAtp^yQshTW*KDGh4kqfP-DdHcmD`lZkfvX--VsH#ALXrum+K(hsDJ$zJRsIW!l(yxAhTo;Q+;QS>X;8AdFe%0KFk+;te-1y08_n+%drV{ywk)dE;ehWqVugj56az0~XQr6QpWa?0xWOD@^k0vH`pkfEna^a*PKLV|RL|!M-VH4&aGzAN+BNNr5z1k)c+<q5mnQ){`0{riT09GEQ!6UfI$^Gt!L@a_POUY+Q>0eh7FEd_5+jg|ucorRL7lW=ofp)zdCw{28fC;RVq&cQ0A7^<8unq6PDF1;e!`Tn}ln@IL=O+Vx(maAhWz{9n;hc(5b;<8%Q0)LY^jI>T#4HZ-Vt9!|J(2Z5vB(&l39kJE`a7^o3r#eV?GEnccNy!#a-qH|TJ1ogCt~GdgtbK}^%`qwhX=y-8;?s_gc8B;Hs3dZQ1QqebxD37MDgq?W2^&q?y!_rZVS-OE==^eZ--ks0)j-c$gW5pj<2QBfA+0ppQe#t9a&|B(zG{O5fwOd6*-w0;xFXn#3<kbUf!eCj*nTdmjIaYI?Ml0hsxWL<cvu!8j=7nV0vH9*+NS98NE_%{}ymaeDs0M0>C7r19J1kOfuy)_-?)p#!-Am(}B&42w{FRdW!%AH|DFKm94V5**rkBT52jexaAIR>>KT9tTk~75l}+4`|=sSNplnlW2KW;&LX44{6WFzl)tkSeJP4MG1nErqzH{3O`s8!14_ak-|B4wYqa#P1IzN_-#UJe^?gi0ojqBuqL2Y_vT%3?eK7$M;@OLj!~{JQ;HYXCyxpRz)w90xtAlVb76S}m5Ha+M<3g#s6oi=mPXsl3T}r;^)pXX33k%70GynhH$GK?c&oe?&*XR--pwK~5|3eSgC_<_SWdPa?nw)CQfDB}kXx7aTAwl0Na&S57Q<t_Xk{!4g4~deS86i9*z9({nm#RU&elpdwTBN;wlsjTPy?D07^8l@rx$h^-Z~^6pj`@hk!g^*t(}IY?+}>ykwYFH%*%0U-GbF}s3Sg{BIp{_A0F0%1`qeT+y$ryx*z0kI7so~RCcg1YH|x!jS;>WdLnKS_a;nZB7c+`kQZ6e1?C^OZ0wpfc^ak^i9V;c0`X(nl=VTQ7v|}1K4`_IZo~{=|4#N)+RIQX!)y1?T0Fl3fse#lG(MFrx^=KXkFy)QCc!l%_ppgqzB?S(q8Z`klgKr3MKNnBfHIHz<lrlx?XvFo{HaiYJNdZ>?d3ZF<sFjsh=8IU6bNWihnKY~Na8&7$N{32`LpKRDGNe>o2q!ZIg22MH5XTfgD>L9F&tUS37-@^`G*E$K1)UsAu1=A3D`WZ<V{Z>NXblU~Dp#X~0(=E#e{3F_|2fnkhqt-qQ;)Jx-GgeXjv-kXv_AzC0t>Lo)(kyba%Ln3m5)xzw=sW%+L@F%9%G#C3nz<+v=a~4DIbK`$X*odlwlMcgsE0c5bOrw!9xr-%4Vz)MQGHjrMW;QX(XjQ@+>7RmP-~#<-^YOAg_}NEM332VWAE#hBf<0o*Ig2FFHrn8?(FZ&&!MGYa>0MpiBqdEP3~6BF|YY3Wy>ZcvIZsdIK5PCaP4DhNmta2Fu`IpknN1QM>&F5Fh`x47Yl>1=i#|dq1)aOOxkwg!67EY4rmT0LL0M$pLVwAn%=2V#WmC*;24}7z9)RR0`}DpkYGZ+Jvv{#X;j{?f*C(c!01FdP=H2BskDxhe&{^M2q8Sexf#l-YpAsK}{2}duW73gW_VobTLHRAM#fjmlwwx$tMZ<+4Kx^R>!TBy~sGcFoJ(TUQt<Cl*A+>V7R<UOf+scm|R9?tOqu6@v=cHReF3Mv=UPvk+K&#Qx}uxAN5!klYe_APTuMLRaf!uWN!bkg})8}PvUWdXh-%vtCG*tLM~C$3ctln(I-gM3DNjM5QO?9?imc&7dbI1W&ym)l4Z|#^e|hWg*Hv`6D<&<h_Q!LRFQa|qYRunO>o8J-UIxG&Zfix^5un_fz;!jq(NSc&`Ze(QFCZK`32v*xz!E`hR0bqiJpIh1@P9YmI+n9rhM6J`-(lyP+nR=e`GNLOS@;ikD6w4g1ug-&<%w^coTr}s2ir3V~Gh09WMc@gabozbOpJJSTeO~;h#Ewn>?7OgPa))WoI_A4x^Hjq&A=_Pd@Gn%<awhA~UT|mkx`%Bw_a1-~UzyD4Cgu=ur=*vO7>jn;1hzaK&Cr?Dv2!o1^HbVCa3?2+k(Ie$e}$LZ1n~oel&Jjn7HCwb>^B`OH<ImW%&GG<%-#eBN#Z%cDB?5P9C!C@dtYh{d?0X^!uJwZrbPKI<qM^u~{mos<0@yiUl72xnw~^-0b_M&K6r8PfkSc&5{jGSr%p?P&;!R@hX64ck4dTr^zFDzbNlL;2ono%?IK*zjEplT<=ZQErk`&UhcSpXtUc9bgo>43ZB!;4@%CSb;lHl0&CkE}K?f3mqqlU<v7yE1|D==U_BK$zs7X(zmG7KHPbD^Xc96EMZ2xn%lf9IG)CG=ZcBO)%Z1vVwB^zksQJlfxkrFyE|VZo6ee;M6BfN;^7effm#E5B_xwB#y7Y2u@qEeb_?3DM2YZ<0Y2y}g~ahqtvjEqj$gPo1gGeFB0+Ej)Ntzss1}S3pe$XIhhP7WTI(OOU?)gUwo)K+bLLHO2{-`hiV<crc&Y<94F(@L>k9v{UH>N58VQATYgJ!f8u=5|-W~n~e!(+ef*ab6TXauO>HpPO1QXrHsZ$^eZL;Qy2y@kul%OEHYzf@s=p!5=`3i_kb15>4YqN>H8S5}mcu?dJp8I2$2>b`x^dP|8xH1$OcRV@Jx^KbkbPV%zlkM<$n)kodwf)=G579BHdK5a`A8VJ%YQTW;7sa6TU6V>8?q)J&-ssn}4<MV>Tg;vuBHu3>9Vj$x_Vxr-m=6>Jll;6j>c=lV=#;(b)SvS!Sm$(M%vC};yj#BU#&S_Bn%4+F`3a}$?6E|$IIS3!{}e(|VC%>Sk32gs{ITtoZL`dv(pCXyofZZ1LU{JjR-y5FFwbuMvCshI+EIjLbz}$Z1WS%Xq+5_k@|>KCAuT;dp9N);DKBVxpz&vFbRYm7&ncWelx6~xTHubQ!MH~`@Z|*Ft7^RNrrK{Wgt4vH*)v~mCa(|<e+?!Hl&0@bUi=j#C|e0>pmLXNd(yZO#>VJQ4mS|CibR+w_-m>^rGD^7pLXa+9sDf0c)quKP#$Vi%R6DHN%*LShxX$UA6i$cv|`+s#{g#>8eu63`9?MoDy_Zak0_hAo+g%f)3}7FUBKQlB&gd1pgOwc;am)+-C6tq6owV^E=G{^3*gm~*fMMKTvyQqkF+CG<3J2U1SdT2+<D8*%yw(5FeN*dIp}`b-S6VhV+h}VlLM=CpnUN*gMasz_c48@&qdPwPF>>RDL<lY8!5i$OA~;}&b0t9)~X7(Z#v4Cc}5)T`_ba}f^$c#V!rxA7JIUm70429)qhrS*wouj5ab-VT}OS=L22l@9l`e4t?Ql3emS5i?A(NPa2KF)_W;X@PUZYpgkVD=Zn-MuUdC-FZlrqu5bSf&3;gvE8u=j!==JeYTol;FMIh8Eb&doY=A-?<2{D6;Kr_jcfarM7A$N`Ev^n^uVP0?5s_3u0ZX8V(ZW<tBRHtdf?z#whgIua$%Sb5Y-YpQ1uxgun0LUyGDWI|BW^x@d`SVUsH9OR4^)}Q(d1@UN9WG+E(!!~191LV?%QW)RRPx&Vi^Iv;$qAT%POAAHDw-T#$-^<CgoydD(=M~m1Y~=<nAF+<=yG3YsuPc75778-PXh%$n0RAus7~|ED>4L^fq`oArQ!z6kb^iGRBPjpfdiTu+bspkZhe*H;1gtWPs?0$p+?L?KP%z#FM&-<Z^aOJ{$qoD+Qs2238tgA=6U|h!n(EwYYYU7jHs3A+g*Jor>DJkx31W$G;MWl&lD{(>tlA}QAXDW(`vlNoXPSFPZ9NCB(}w9UaCP)%BX0kV=q?EeLw~jy*&(u7co!eR43(!FEXOw^E^Co825Lo8=4rrA&U)Ca?QICp?b2y)cZvPa3ucinQmuYjO>s@sVcF<IScr6fCDVlRq~Z}q{SY|O@s;6<u;kyb#)h&QdelUF)K@z;U>~GTA}JdtQa0$r^63M%7c>_flmSm1_oj!(>5Nz?ni9gM4zDgOweG12sdX^t)imZO|B9_SB{?n_vcD0!$0p)x1}C|fTjD|nPm-NCh`B+BDcSIjIgh%Ffyfh^7E2ZOoaW!Pp`ROE$p^|zHf7syCQJ%WcUWJZ5zF8+%uCvoNuo3kgtgDVuz~si!AomG@~2a;P+vB()znygxoL-p@2K`1k_ry9&!KUyR%z@5=7&A(J0F{W$xXAVFL>Owvn`|L5Y=Z`6re<_s_CmVXM%UfNx%MdIE>4BT}=3vJQ`7)VgkJ17^|=xkhbL4ASd$ct(dz_|fMG)o%0R^tpA*<a^;P2|mBZm$x_i0t1F0#5k&Qw7KhTt!O!3V3+Uifh8escJ@u*ejF@KJhm2_h3%aW<R-(?bp8igxL%pHJ}ZGpBBIgd*~{v4S9`5Z%g$2y=bT<0hwqdy@ti@1W#c};q?WN3P-sM0o3{<i4|$$u=l$H?EdIMIf~1R!h7h%O*&{YO#Ata8b!0TllY&7oX<#}aT0K%;mic^mZ>K%L;gULxQSJg&%6+J=IY#phF(oC{n)l*br%ZOxkabG8wYQSXiE77X^H50C1+npKSMw5Lbd*ITO!JMisZtea!w=^34%|CdZe8WRC)0?LjC^)Q7$0U(cX{GGn~E`WQ_5Kh3C0wr_F`nfHc)nFi-NYHz?l*B`OzJ~q$aZ1?PNFV0&irC5_LAZrIz}@ui3=wKa86T!5@`8K?qwYIjfN^nHz+L4~Ry=rw=R7V&2?Njrn?AU=9BU42j9&?P|P1p6FY!23PN73hr`clEMD0fdL;q4Y@VNtz<$tl4q6+<{_#QZR}2Al?=}V=PtLBRG2h30*p#Vdb2iijExunj-y@)z94S=*;FhP+4qwxS4a+F*13|-jcQ5lZ5qsZF`4l(f#@1uhCnZ<S&0MH3y5~rS(})VMqL8Pq}OjIf^V?Q6s2EkW<;5RO{5_{OUFU#hoerqm@Ju40sA&Fv=O`Zv$!oUIw%@x&ou3`sD7l%voz%9MGGpc6x$O>MJrp7i&m*$L0Npc2)%~${f6T^V+Il(U3LFjpMr0iP(*72rnAN<GtWfH5SAyl%DP9S1pE!tU?EqFyv(0+1X_a~+RobG(f?pnBO#p5hj%Z`HzT$*C5(3@m}o{ePMr=ZML4fY*U+hrs{bhFAu6K0LH<%_NLIoGBU$J{cHd}q3ecvn%G?ot$Fo6By@Ql`-7}m=o!RNnvQ8r{o+)D*3Agvnic&??{XU+B92iSPajpcg@S0xB9QM$bF*Yi1Qaj9DO5xP^Cq$98=9^k_NAsa93*r-?-?5T)mumT1MT2!PRc6`IdWX(tj6yHZgRps^p><53H>m%W5|wL<6D#Ch<DXaLKe-iY&j`<4yjcRn6`uJm**~<M>as{cFVdsuQ~ycnVfWp+cYZ$f2p~-;3WO(2;{o=*7!}(vVdtY!kmV~K00KpZ>IcNB<vR;I93Oy1m>}{AwZ@R0fvuOw5~K+U3!@n=v9C`lU2QxbIpPyet?dlB)nX5>PKP$t-#m&aIB`O^;GDF%3M-c3%of!*W35DYi}yV9@@(`>0Z2Diaog1%mR+F~n~oA<?1qna@qAKzaBlHV%~3SFF%B{I2Z%;GSZjT$?R~b<-DwiR%qZ4YfJ~1%ap4O_5v)emyLNfrl1jy`mGgv{oB^NY9Wq@~jE8B3^3=PG77v;BDjCAwASdm!VT5#De12$iKqsV12NT2UJVDn|ii{XTyoJO-PUV_bfxu{xR>0J19~I@^VF)ktL&Bt?S3_f{xDwH`7|%#N&7iHTRHR0ZK6n}US1uuOok)f!5Hg{9I({olS@D3zi_H3D1*Tj#M<pWT1J}64&t%(1+CRc&38XrAXttH%&wr)KBm+E}rx?OHvY2CPQj1c_h$tw%@60x5*J41HaYCR?u_qSqB9nOR6UQ9xMDn}L4><17NMv9QaPdJ*a3}eh9$H`P8?R|q-P|%*{o2=h=s&j}Gqr-%b!Y=+ndd<u1yx-hbT?~UZgKSk8dits5v8!Ov}|U#NTEMCK)*Y_OURiB%wOIuT^(vY5iV5AG|NHsJ7*U$QKm_OWZVj%uq1T=FAq=F=9a^$*(DHu8UDOBuqt9GofDUkALkAPnvqN-3<m!BP@s1e<TmKv;Zj5W-J_TU<&*C{ogf^|i*RZ3c4{(_ff~>Wdruw1zW}a4R@r+`?mCZXDLECO81rYQ025Ihf5sN`0E`bEU}#q2l#IW?bop5?#+AL`;7PwiZLmMaZ;H({ieVsc9?)?vjj~DeSfdH&9-S)i9sh)enSfUz?DNC#BD%2cxIp(z6wFd1!qH?6$YN(W{l>QN>mpM8T~YJH14I#6`!=*kfi3Fg_1u7gw$RVNMEo6KSeGo?&JDuEX03--uIjnd`hn>v``cMJBD^gf^+463gDpFf`^2FzbP5QUF}+x^1q;S1u^yt%OF17?z56jJD^OKO?0HSAA=!Xw!_9tO+v(6+Z_a?~^x@;dh31bP9$<2ZwG}=q0Ce9n`&EgC{<2`apKplkMuP}R%2DC*pPM)0kM>3oEly&9IsVCr%1$~oF4qo<`&9rD8XRX#u=?Vqgkh&<K>K+;dJB?YCwVT%f@we;q7GtD$)7#C9=zDoKd*0ICkR>N%GR<!Tv<)1eUs~|5LsO)Dze<M*6T1NLT2JynpceLQXxVGHSMttINZ74fCZcKy2gzYog=R<OC|aZm^I@=6b5KucpK27E`(5_=NM0$U;h~rZ@xQ?u)&pJQmoZ;X^lPQy$2JyL`qq*l`P$orwfed<>S&7cZr264-6NPAl*Ise}2y{#Q9EQ3d;@kYif}eiT}chLYTHOGAoc0YdKe+33_2s<U=tA?A=mO8Z)x?QG+MyTGd*`N}d=mDlhvvhZUhWM-c-<#_&QMNZNZ@l<r}NyVN@eG?~G!)E_jtfVPq57bFi2)0$x_fPBOy%v+Pq?bPrCcjsVHUY3mbkd)+jY>;#yc$}4ap;<Xe-dh6Ulri%9*o5-{oNi+6b}xW6PzfT{=mG>|0HEwO$7nM;A9iAS8IeU4F^skiN8DR@JJ}r&qqy<De@PJJwK}3qST@g>gs4!!2k0e$6utvMhA3$Qsjz3^rd*ct=<xm9h&|B5iUJoj>f9Ar;`O}8FD?SY0erdoT90|)Dabokyj+b(f-f<G0wYXe81bkP^EEQ)aRJUSj_*(YuN_1cUhKndRe9`EX+$0yu$dFic7w)^?3YWtHS{uiJGbt4g@?dnP)O>Kp)5nh#<CEv)W4(BvsIRne(3Ryy00SZ+`~9|V1}nQsaa(;JyBg1$0NHoKZyZiE_^dm`NUrpGGM;tedypA4B4KqN~DRgiY0BS1D4xbk*o1~t~BcO9Po<aRk8j>k`^NB$}dqk=}Lw>U=wJ=xk6=6gk~gs)&kPVaUbxU4vaPu+WXU%g{wG|>CKxhu9o5;8UFb~R*n!wOB+uFxlRzXMI;6|GW<HB|CV#@7arw3!y0|#AQ+{r8qsii^-90g{H0W96gGc^9!Rvq{{{nT7U^Xek|Mo*KQc{BO_i`WD%#tSb^0~K_0P?0V4mDEI!(9Iw!+lg;)`^v|BcntN8NzbRIQud&UOlPZY*;v3}mQv6Dfd0YPG!sVVS34SV;dN)<`GMn*m2EnFH+}*dCzhgl_%IB<7*Vm}eo?JDb>G>=EF+5f5o7W3-nlhyXBg?0<R*`sBYsruLO*F_ztFQX+vrlkXu@3)PTWH1z>QUNT%X-Z3>_qYB~1SI8HhZXe-fbx`r{Q5@q5lNRU+Iy*3rFUmnSRicRhtC?-qF^{p&bC%7?D!)~H;Y^hqEyufp@QvlF4}2b74oJb>op}`2*$eg`=L9@&`y|!bI{<Y+L{t<YUvQF&6BlC%u0okRO81m=yac%(FsC>OIp{}nCbY=Igj~wLDRNdzm;&XLro3B{dWper;TnE=y);Uqk*;da5a)KF5LXR9lDf^>En}=rrGyjeDID?)!ncr+QHb=Gf2eMR05Zx2ywVW+wmqSHB$XJMu8xut!83BP-b0}v797=T(yj16eji{9>p~y@)|8-Gbn<8TZ|#fgs`7eBEw6sVKYOa&o2A;&ei%Pi7NkbAEqUxQ!jhLa7)=DG(A?6*18uuPmo|1M0;+f2ZDR8-XSqJ6txsB_c7YAQ&N6R2Tp=!Q{hyzJ?rIAoT>plA572)!1Q#d{$2>sVIYO0gPw)`n$wcS-L;-<|2I52^d;rwwA=6Jb5rf2|FfA&<o<MCD+EPXp>Pm@pyW}ifoNO5SEw28QsY8U=nHCXmR8Nhu6aI#vtiZ4CFbA?~McE3X;hNBiT!NY7?-a6nR=gsMGF~N=0{^i_6<U#N8D-_r)H<>IdMk1lD3d<tSEB^+iN;^;sa!_a=rI7QY7(LvJv`m9w9{a{K=56+3ZXHhp;$0|;XXb<fH$V(c?;AcQ8aw&MC64FCaDDY3Mf|+FyV%luO*YB4ux+{l#97}xZL|j$uY+g#g;@yAWaPUFr$b&^u~^~x?64)D#XwZPzc1f{IIOu*9hHOV+#?>GSZ{W@VIhHhIwhSF+G@$R$1kl5{u`4-}OPO*VMpe5*zx@g`IiLcKXCJz{F1lnAi~UJ5z0}lv$424_*cl!!Er0VC<ivnNzs^umO2)Kf}G1#Aajm$D&A~jdE}uhCWUbO2j!K2(GBx8MIuOta0S93xdk54wHm1^M?_+tIb1HZv!aJbvXunn9?jzdAH=Ui__>eGixkU=B97f#W4=cak)z%jrSoEVN$4{4<hf)*%1>35nv(aX2W|DeGWCUNq%|OcqYHx$YRYHIUDJA^|Ds9V$>PS0;$`)@Mo*0t^-q9VlmlGHxfe<G1nnm37IgAB^9fWVbQc<I3%vFi;I`BdXUe}ce#Jq2l7cQ_0W(O5;}R)8PtFCTT%#&#Q&_vxv?)L^_7m%@W^tYO<_+FYg6F?G`4RHyHfkW+b76Ws!S^9um0^(9xy*i&3MG)@Xud3B_9O_We_SfF>oHQd74nHG2-52V6KdQ7ht!ac>)QaLQks*Q64_>WuB?$_R_`nH^dCX4jCLm99?!L#0W@TwZ;%0y|0)nS@?-r!944!JY2p_f#7FLlIEBXYk-<iyp!(?(HI;)z!9d+gQge(BV&rD#QO*<6JI~#@$+IfK_5a6oF<G2x(iYHR55D@3Lq4F?)DpD<IrvpE!F{)>G<psF$EcCkEG$^C4HP)+zT8MLPrJW_O7Y}jNAVcqx=L_G#YC0Lo52m{=Eilu7*O*L%IT@VC2sDR9`!mjv{c*AilX-GCz>x8*nwX>~zrMr8$u`dWA{$@z(Xj)`&UJsmDj{IA#MmUjJv80o+ov!a&`2#Wewf`5k?iShwO@LZ~h%2}UbbTXk37-uqC6U2{J5-CRt8Y<(_gN{aXR_g8uKpShqRJkHAr8aU`-+iUFB+o!(^K!Zf$m_{X};lTIkY*(4<#M6K>7*##*Fw+iwH}<7%pSJSKjQA{yrN{r01Ds5S*Gs66bRK=K$GE+jHSUrqSG6t&4t(y{!mvKz&?)x=@DY-gl*2X(gY_7myeu&{Wx?eQ#Az4MCpIxf(EcUf>($PHZ6=Iq@qJ*c5m8HwOt6TsKdQKwgaf>4rQA|!M$~S}A48!ss#5nyWw#7W!2Vp>(u`ME<9u_yNSXHWKQOrsw#T_o5t?3o)Hi-ln*<>i4PUfsf{v+haMmD0_xG5(GrFv?jbhl%Lsqg1b4a<SpwZYrqsyU?ZM2Pb+$h2t`YeDcE+hjK)aBzG(xB4tf}UXrfP%Ja0){65;<Nl(ryS1$KOX&=@<H$S!+<S*A4Rr|h4mALqy8+2ugv$?AbcRg<&ScfgWPGuRc07V;n<nOt@_sq0u{^c%7ibUWIb;6ZXGI&%<I0h5h|hZ9~07ziV-@Q5u;6`;F!#F5IRe4i(Rw9=Y<cK0%))W7*``RKwQQ%NTc3HgU{!$v|Y2onO#_qsq|VF6keqYp%n>vq@GNP5A~|}A*^%mf`!KZBtM3%aS(`2Y8=q0NH*?wh(*;2#oq<!JS<vlDI44-1Hl%-*u(wB9(FTil_L>n{#1=g_`@$mPp%T1(^P~yOV2>a#I<CSQ}c^II0}PdV|7u^sM*lwnJLH<j{9)?(W2Q+0V6O_;$<miWigpOf|sDeKwh&lu=Jb1TAjDM0n$!nY@8m=3v1~?)t!TO4WJ^<5(xEDxu|-`1uu7><aR@2>*i<Ev5*J?<zt<TZ04dKMlFikU-t@l9pW0hubw{oc$g4I20zgU+fWv^)zIP4ic$x4b<9OVQl!RkhDgrjxpkyIEl??AA@$T;lo<*IVVtC~#s<QeCkKneZN6L_i{tA7f9^WCbqk9|M``+%w77FA>G!E+kOoQ#iT*{o)PxMlGH4eLOUpHg7apM)az?$@a*in|d#BUdNm5$SrdDz7z6diDA<eM9#6Js@PQz>_CSF;~lkf*T@s;5tV21QMVXh$=5&Ch$88uOr5LRsoy4=SEXOYtl<~wgNv#A`Zr~~tM4AI8~5`3KqHsZ-6mK8KOi`=*@_|MaNA#+Zt&Qv&%UD&DbAomR&TLtkTQWT+-!2#D@@kyX5N>RiR$H&PK5}{}wgxTsFO3arb{hG4zO!Ym0Ie(_G0oL7L7z7a|dbN;NcHI{r;B0GfW5YB`l21g(0Y)`HOJgSX2lEZ`ih5er061tP$8N+!stiApSZJVyGKv34BQ_I=#23`^gDT1K+AuC%C@(UX$T4!~?!aP&Fz*RXU>J9p=G97`++){}+fhRmlxo;2*2yUU>OkvH%$Tbf4rQe3^%-+%^*hW90L_{-*g2)U6dTRvYk5vN^SHsEOR&<xJ3kqN2BW{(^*}NKxPzB}Vu%E@phP~#$f4&5WLgZS2k`9!;f&yakn-&XaN0+fuBW6L!s#X2H>qdiU9%Ix%P<NZejR_dUUCo4cLqU#y!+KU6!GBVAsd{t3+|oNVvoQ;#)N)nj$K7RqSn|^LQ8ui3c!ju=kTif%5f%fi_}YlM`|oItz-Ui$57};<K=`!>;J>1Jfi9JT$f-vrcKFye4pOFstLlJcrihRE6-)=4VFzDR}+cVseZwUK7I>GMPbPsRQ^A+OyVdF0<sbgLwdjpxJ}fZ6u_b!Uur`laa1Krl#jts&h<M8&d|HMBVr()qE~#;ISx1eNjUp(zEaZPM{UYeUIR&EEG#ca<(#*nhUL%~7j=~)gx4~1C=)RR>Hm->{`1unv;dvl@;(yW$cp)k!d&`RY~d3eX+dRyjuAV>NzYc4(1@-Lemqb?5#!?R!sM=7K_ywCBe$F$+p|psxbLzc&}Ro(ED=JcuUYzG963nl=>s!Y<6~ZzTYgVHQTg=Sv&-?#&!HWot!>nL=}kv{;Q+ZD-%CR!j;*Z;>4N>9rZ@nCbC`!32*B~CWA#w+0-1Bi)f?N$g|=|{jegFdje;tONF0#=O35l7v}uZR0zAXkwnqr3O9V;I*{aU_JeFTyrt|oAJKIeSALKk5>HJv8&r6oIadg;@&}x`(q#yYNAT%8S?$gK~6Df<*&Q5=F1Ok)W=+V}cHA66`(^A22?`HcT{4}c^x0KP&|B=9$%oN(?2>WDxUV@c?SorEy8zY_Y2qD-f1MwZEpXyi~urX^8(AQd-$K?KmhGW>G-k?4LDvDS<wu7>Z->n8OSP8<zJoQ7}df`)znQT2g7(T3{tWxq#!M5bR?rI>=6K}a&`#J1NC!fYTU|^^wV|F1*2zy*jUVI^H=#30RQ0!enRiNtI^!fl3@l?Sd#GrjfET&U3`>ZT0*wz0E)Os1OIXOJO#|a8af?#~bOG<|4>cC(al1Ijo;+}EwyFiOc2v&rV3SU4-g8eg$QA}dae|s$OW~$0~1}igxdz}tlrDQ<~@|~hUp@BF#d@{&&4k*mD>;2YGDa4rd@O6m{_JzRCmEZh6$tyj7ub~K?7gYZu*W6oa4Q?0ZU#O?56&d?{Z0N6f<`(vT6URNuRU)Xjoa1&S^rX>JwF^!xu~G0XNnTCX9S(C~x4mQZgY=TxpFfEQjuackB1|EVZ-cysnk@fnvr~VkJBK_Y<w9jeb$^E$^_*g#i2cO4V7I6%y|`v!5!_oUW6N7%$TLO&Q;1|P^Po4eMG#KO{X#18Zb-;%paI^+!E3US#K<P%D}|i*{_TD(GDmI!3hAOZQGRd<?@Ni|=%BS=!0{OC(N|4BAtA=o*MW!@OQpt{67c`{f&8u6vVzQFG|Jya*By^jJ|{wvFlp^YT-MU=Nh4l<J<o!pn+S6hQ8XXy6gt6Iz+F==@xJk-e8?bD(qlS>+;tVJ;T_ePVbrBIcyQ8ltfJoM_lXbF@mblt&wZ_kni<$vK(u!(iHQr;uKcEzM9J~82XZfst+4!Yk~&PXIN@eIry;-;uw(?Va3=-vyESNNYN9K*&_z)Ahxp=vyx%JDXuq+bwgw-TI($In@&F~?cm%m*ihnw}CsUk;3To%~-_m(VhoR$~jVZFzI|@^V<cJ-Kc7|ih2;<)|h1JndO=63t8o(FElnsYF22%u+I9ANgZ>3nrWi#V7T#60NkQP!csB$BMD@a0I#x*#b<<i2%_PY8~Ja6*_))f0`sK7J)|8~%Y!3bjKvb2OQ4Yai1`sS^?44cl1+D0FLxb0EY()Gjcc(>MAE*)Vw@g@xCW7lE0JTe&WZRO2TUmY`uE2mCn|0%N&Ju=}dS5pU8vtx5vYsCt}s1p2XxhkDDG9e3Z{4%y_HMqT9{qIQzGF5quyl}SSD#r;?;;Oi9+f@BKDGDYMZ<;tG+)2QvI51;((}&LM^|AQU2<n9$FUr1ZLn7MjVUwQh#04mc*G^d*9x`h-!cbfkY$U~azV%3hIB9V9yn4Sy42e#Y$1k}>$HFwvv*-y;^k*%7@ebTNH66snvwFBG1_R#{g(G%oCdV04`{Xzg3OLdwjdvj!OVzW)(ci7fev^l@AZMyn21n^KguEd!c(z$u$eJ>^C{9CDF;N>tb#<^CDE1PIGH2uroS1QdCgFNab$RMKwiYxMr4DlV{QBw?uRmFO*Kup@SdcJ&^m>BFla>sjf>1G}%9k94G*CvqP?wsm@0`lkFM<Nye1#Po;?TO25lXdD7gbZyk=w7rTRn53eUb`KNm)}58(xug+k$ds<%Q!+rSp=;@@|jW7s&9g>YwcB8+LIi2su8KB5(9jb48FTYtvs89L#ZXa}gvucJ6MKWfr&!`_5LOw7d?fnF7=dJ(@=2>op0od%9qpz*GI=LM6-6ap*ae=yrsD?K}Ae5^@B8QriwL);f9Sz}$}88Ll#<qAP!er}KO1KfkJqn6YnW6xZ@m-`Kbqr|yE2^|DPg!dG}Z8rSm3xC$n<xcbVOsU@x-x)tK;W~f4N)h!ELT^Ha=5F&_vENe^6R{5_belDlyR4A13TOOu)b%{JxyCm(}qkI3h%Siq$3XMzvhMPniU`^5n4>_uBtrW&CcB^wrk}Ee$*8c57gW#+<05<?O0C}VP`7tVtK0W6fhiSq(c4zTo(Xwe6p53o?S(XmEJDl8?ERZ7QuN#RymhRP0Ar`W-GQGc$RX@ZU+hz!}e>rWfWsBVM8{vSK_^1aO2l4L@<d8#Ab}Z`z@7yydJJ>v)*C#8hve0)|H7@14y>VZ&@^pP~o60!W7aLMwPgYa(oAI|@>a?af50M#p)N{J?RUJ{CwOJ<%nTrmgMdIxoI-&#v5)X<pF~M*c0RjpHbfpFYfgk`>B1!_p!g(66Bnd&%0I*O33P^zgg2917R-<;jj4{R-W6bPIO0@sVHisd}WO2%l?0zm51A}d-V)bs4(lQ1TIRXU2QI4W%5*lL=ogPwPKoW*H21b-2iWox(A&L+}5RnN;L`JI80n-8xd9k^S=}BV@bcui%9c2g!p~~Sq8>BU?eTVOkK?(fy=49W3vE1#VcEA0Nv4v(GOkc9}>3QdXOgcKF8j2jO{AOr}2?VdwtB+lh$$ln8@68zB5JGOKd1#C`5`j`Avr?SI3BzQqns)?s4Z(@(EC4vqIgkecE|wpc0bsF*kO0JkfBGog0#^@v@?@vPS!)SzfbZ)Q48G+buGu=i`uBS);^L1fS`GZ~i2gy<vx>w?yK|YEG;r-L4qy)0W5%VOjzzh*0cy(H5@PX2ySp}83~wKMGM#pT58A0GA|s)MY#0FK@@gA$s#*TyCc>h6i-kbLHF?(ZBZLh`92QLGUL{tZbiw3mQQJ%uC!hGN+to(HJ3%RBowYYgU?&mVl$Uurzlu^MhaKx?E*yjcHzk7rk!WIsiMerA!|v1{g{3ZNF6Tzmj*&`E25MlBLei;>Xc-0`Xr)Kt!K@xAV~Y<=1dla>zi4XEKjXo40C$vB+26f$_@W1uvU-V2HF&+ou%)1z$7XO$+Df?ww)C)$_6Z%D*PY)>fWq;7zRQI9TY}r9L<3rh3c9gQDOuINI+}C~Qc5yhrKiG40%324W#j9>(b%q*_6_LqHXJLe?wk(-fWiv`T#yMNE2{)g*rA-XfSc~x+A@shEJu5p!>F54Ml9EZ@RfZ@!OPxQg|jzAfJ3fwzXE70RImW~P1-h-5FtBO!??oEF)Ly`A_=oQXo1_7+oswcWnn`^_D$Wm?E+YwY;SL)>4#Gy?V7HIL%Lx!XoI&~yR~p6LE0$^gIaOl=|&wFrWDFXn&;afx*u43ym=&J=V9hq{p8eW?or$Qo0bWZ$4)|G4blQYc_Z3YQVLX^z!w63^$`bHz8%4-Bi0<*XKHX@B$t)EW)HO~q*RPH;|3aMBpiE<d~!|P_AJ}Fi)jkxCwkjNe33Hrae$7ll4qyToaW&$I&fF8lY)}^mVnS|bE22fPl?NmcMh?H1LoZfA34Hj5S9O!<TyILImUnw1{h5A3TTF)7L9L{EoC*Src9!kQEDX<5l2jcu3v-R+;KWa(>3lGWvPIi%2;r>eZsZ<B0fKcRoG1sM;xY5&@Cmd$#?Yo*{%`CboaKGZ8Y;(=C%^xeuuCWQQPR_V)s^NwnGhVBsD3uKpQKJ6kwFH&KsE*AG%_h)l+8ghaHMR3dGG2xE9kWuAj3r({F}En22_Eto08htK%#INmok4ye@kPbp}$5v3p;gY<cR7vok<?QkO4;<2KB9JIxjXXRI5wUk|7B#AUD%Ai?oi$k2o{){yRhBul&s4-s<g_yKyNG&!+m01yM#z^ti=#VocJ&m7gF!c!{P0>JE$^6YG}->Q#8Zw#XT1UZ4wjS0~tkbQ3ceV-$m7?qZ25N|NU?R$BgnA{Tr4CE?6<iy{E;~CItK+X9ht5Gcz&*`txyWy>cC0iG}Gc{G}-7J%-iSfR1JEIrQaWy7SqJ_Qp35bGzRI_Q}sG^C2FksfFhq#E?BGU#D77=(AjlA&4)<B{=ZHu2wr-7n~9S?DtDdSv-z$kl}IloegAbf%mn%`=qAlfTRVc=PM33*5-Ou{^4tR)x1=Q4mQDA$!avCdt@Z!w!~H4o2QRzrbNxXjd!_D!y=8W)ul9{^JrS3g1`D&+ek^<+TvqKdAc$R0Zy;1BHHD|;nD<YLv8x#;8@`4vcRT(*e;_$!h16C2|DxP0EB&Z<*~A<6vmy=<mU?-#kISgxXD*~E;Bq%nDao<Qak9##sk)LQ!psr7K_HIaw+RW4|~<>Ca$g8ztpL4O-N_1Ay%l1Ob3#*27{F`2Y9cpK2pNH?T{8EDkyqX6pf=torbpoGua8yi<)xbhG;h<w@4DOFUK3&Jz~<8_rQ&(>U$=(3KFlu_adS!$y@IbD}jg^!oFsOZj;xjVxvoYe5PDB$|ys&T5{Zn9wc|Iu?F1>yu8tPo&R9mzEqL_!&;l~@lKU3R-KQ1X@{GFC4HPz7&eBTpyK|2J3%`T(%z!=Kc^c)8n|a?ky$w-*_|dTU60)pjkO46;+s@Jj-VA*&MK3Mg>Wsk9ggtHlk%yk}h#T~O>_YBX62hbl(Jnxz_;DI(iG0m3Az`&O9f-we#mzh;iloqKh>OPTnb3bNoJIW(-F9sZ1kDC|uz(iNT-2P;#WX{duMj}<C#tbV=y4Eiff9J=WB_V;n*s+VC2?;Fcueq%Q%CZcdz3_er6VsAb@R<kU>e9qTh$`n8eWQw&F@Jlm@Qd&~3&t6MV<TULzPa}nCWUB&E^lk#=>QHdf=u^ht;M?x=HPt2S-pj2awP`sqif%&x92Z|Mk!D2WC{1J?>Gn|$Z?7GV_Qjbo7ySdm(Rml`m`bDpT&)dZZWhA}b@@@!(fjw&if33Ivsg-_VT%D@hOkT5<**Tc($8#u7qa<w7{n*jH@`D;Wq(jxjzJqlwiF<y@*tLU1VUP)fHKqvcBn74&6`Rb$Rf6rX)$M`)t7|Q>33kO;NeNONnwHDf+p|6p~;2vhKNZky|{E>W?;dhrzLB>>Ew>ue1^wk)p%OCVa#N?!Qet!OjRD9H8KWxj>}%jFjpDp&6E8ttOWOUNJ^^_w5}tx)!_z}NMq6Sx=EOPf_OP_KjXi&X+-l+teuIVZyST&OfKYf0MlaZKTeSJ22FDQq8vkt)#R0dpks(o@{GtCV-sMGeB6M@p4^tMO0VfvDy)DMYTQ5BThHLq05BOx?liMcT3<kW5VQb%I{*Lx",542029),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12941},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88624},{"Mix",24138},{"Display",29357},{"Force",30319},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109718},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91947},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67087},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
do local m=folder["NYDTurf_"..z.def.id].Room_camp local t1=os.clock()while not m:GetAttribute("Baked")and os.clock()-t1<30 do wait_(.5)end assert((m:GetAttribute("Baked")or 0)>=3,"no picture of the camp")local wall_=folder["NYDTurf_"..z.def.id].Wall
local gap for _,q in ipairs(m:GetChildren())do if q.Name=="Baked"then local b=(z.at:ToObjectSpace(q.CFrame)).Position gap=(gap or "")..string.format("%.1f %.1f %.1f / ",b.X,b.Y,b.Z)end end if z==S_.zones[1]then report("GANG90 meshes",gap)end
for _,x in ipairs({{-3.4,-1.5},{4.6,-6.6},{-8.4,-6.4}})do local n=0 for _,o in ipairs(workspace:GetPartBoundsInBox(z.at*CFrame.new(x[1],3.2,x[2]),V(2.4,4.6,2.4)))do if o.Name=="Solid"then n+=1 end end assert(n==0,"a local stands in a thing")end end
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
