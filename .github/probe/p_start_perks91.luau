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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpslSQ05op_YBGU4OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxC3<N{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR{tckj`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aW+qlWjw9jn9kRQ?d5?02*!XCBOIq|pVvbVHsnCV4m~*V;)jwC54@OOhY|%Zd?@L#!wGd;uPe6Lo)o(_(^~UX;?kiZv2h?T<2vY1s2U*Pq4YxpFDP)}1r8-3N|OaIc$j?Pp)^AYhtdtxgy4k(FD`gdLutyPH0e;vp|nHEhSCKuLZCdBdgf}4x@WB8Yc7VkEepADgulg{1A5EFG3(-UA^4P?5-`BS<6@$BBR6&`?DZjMLIKTx(EszxWBvsAVPqvK7f=<kA)v?&!HColkOMb(g(Bs)&|6hDxGH0dtEi?GSDikFI9xc6mp6Ip(`6;pSCePe!nvve014CcO1&>j?+t8LLe{10by*rAPLddY3|lWl7KW|8?z9+NYta=hXDUMtoinham)`&XlF}P~wpvPS{>n0-Vd3=Byg@I%oycW7`9{9%hG^V4g)~VXg(aFKa@?Lo<4lw<95XnPBl&6yS*i`eWvIf0bSU!5S=S3gDNdA)mC~K@#jtBL#r9v-W>Cn3VXYs<2!y$ogKDVO>~(3*a9|t_rnz>$eFe9c2?~9lm%XMm=UsQz_Tm{hL0_NRuz#`+QhJB$y3FeyZ4^In0(poCD)|lvWl6Pd*_<A{0p96&iPrH#ym#Q&!HyfBdfJm@CLF}Yt()LFtyU}pGUHk4V@qeYl7%duZJKGVSH1SWzN)oCmCjgZ`nyhR&x$2f303gK7Ky7BdRmDxP#3Ay2+?XWMjq;jvKnQGvx7q2cjB_M;&GHt#{iEJlbe$Y5h7#bG7%^2nBjxp*Zsylw}mpfc`$wc2hvGC5}z)_k-<f{kRD2{iyk+#F&jURS&^TLv^eprDh%&5kq}XvJ{7IQWPqGE0D8nuf~qcJM+PWmm1$znfPd2YPUm~^V}`I(KDE(!@J<g^Y#nkfq{Oj{;w7U%iE*>ZklDuu_8#_+v5Uyyoxb8EW3{DLgvdt@{AeHMZRUc(aB<{64v^nz>pl)pCSs1>w~_U0)juqV%OLR72$0U9SaU8T%1DH$DsRP%<fCOAAam>JGEn%H06)H&BNQ$qqH9?v41J7<x|sE>Tok((a`4P!c2g(8r$&78zdAt*dpE*NkPcq8ciOyq&dl>MikC(T1u7^e2QidU*h2?&uo}Z`>d4Biy*O7N$oP?PCNe|-_*6X1G%f-F#>Y}a_(xu?k*jHEET(Go#lexU-Be5_!;!&8?<2`V4n&fDJR_Hd0Tkz8f6x0c8L}J25Qpla3i-K1c?$Hgn8Yj;;RG2pm`+lln3ZxZ1?H6JRoN_@3%}ON_8FY#Q&q4<W}yKeNXFZ$>!8>@PBhQdX(G)Wfppwvf}s>a*(he(DD&W8C_g8Z$4CD>=;C!ypGl75^m$%uTJuT{tk?=;cIZ7JyR8F(2|kM_St%?OGh`7;YF)5J8(&t7G!o6uQxoNUqjJl*J?A?ey`e#(m<7cKwoqt@vbAiCFiT@}LgFG5&cSqQ%#I~3?v*sEI^lERgCqrWLOCxh@#Eu<I0u<X5d`!Q$k0F!RtVt*59SLPfZ&1&bb>ZyrtJm^TSoKy2DpZ2?6OY4_k}*rS6<0S91{>TC~2^P3k)>s#R<|F`^X%DKF!o5)xifBOj8CIr5H*ws4$&S`rw4p<iV)(3;-z<g;PXA<la9DamFv~q<$jIy2p(ebsW%d#!Sq*#tAN|jb}i|fbR=2qZE-9W2CTP!J>mK=yM%Op#Z~AC`=qsotgj$Q89{K2WBNAmw0ZKMTBo3o@c5kiXs3E>7dUuKT;_0Tm*oS>BFHZNGPWDeJuC~@&;JQiiJ0VCiwiYp!k0Z-*Fs8p88CCO8m$GDW5p03~J7e10dvN+e~=Xuo&BFVeDQ@*B7x@(kz?Lx6eE!-&b<Z`QZ0`;@nm(6(<2l&zv6am3$uV;WGp$5iq3lg<uF)Cj5gMb(_#bK%>T9LQ*6eQ1=+SXF?1+_#RW^DBeS}l3GjFkfRZ<mT{}tI%@^QHAp1U<YW~ev#!JW>_H>FlO)p1(deZ}^xw!qQ~)9qW5Wm;z}he>0i-3vs2HGLtUMa0#A?fW_*CcGPMsJ6Y#0KF7*sV&veCwIjmhKO3vmgKM(#(><2oD{fw%}L1hjRGIJ@c$)cGadSj|S6=?U)9aWSFs(3%&3(PXCg`W9v*zbUS{UX!eIcBQtC7}H;`kOM*ePfoO^_rATII0`-5pJYr;xV`wJuS-*mUF&_~7V`WF#w>PWyNjXE17>W;&ewImVzvII_AiSq6F!QR=E_BMXfT&*FPDum7^WKyw!s;UVu~+!^FFPMn!5GQaByK4iy`4&aOQyyEY?7CWvo5GGNoLkP|Dz{b%Y1#CPRHta$$oL%<h}9jW2tv#<*I&FH38^`R;mQd+mGGs_VU2Us+=&)D5K{CU{Z7i|@V<6fOPK)?BI1wQ4jRACB|X_i3Vvx;tm|;hF+EI8JiFp@tbsI7~mo4igSF<S-$4@c<10j$WwraO~zyEfLL(0003X03%@-C>|I~C36XJ);^R*4H5}XqCu$SSV$sc5HkY;00IC21ONyCs|M6@qMDG9=tf~dGwd{NSt-nU_BBQ{uq=G9G>ZI0;$y*E{kGG#$)6h3iwwnqP*&cwh-;bQx~rYhy?t*%eRMo;{kvuW0C18@kzWN({>y?HJjf9vce|jjD_Uoek$%O$F0vh<FZN`)2pSMuc5Hzc6>f}evKuk_kldEBbKtIx4%S^rfrtcK9^|!_2D&PusH^R1{$E_=N5tb~kEsVjx!Vf%K#7x_QWH^xQ440)z}F-|Iv2|AJidF1)(3WQ6iuz6ApxP>kEtpow`5-jGd0l^bho~mjZU6-VH%_HfUKQS%rg|gyBv%za7-@*ULKBzBznfG#9`j_r;<NfT^fQlgX-&An%K5}aq-Or$wP<(Y*{d6wJ+W3U^yV`L4E=j%4)=|JI~Ch&Q?3T7KV%gjz-81tdikzMS)xvK3N|s;2kWz7Ae&R<Pse=Iw4m$t1}G0%+Ob2WJy$m*V|c)x3(D;UTrehpmE|c#dhI}O~x3oygTB}xU6<(bX}oa>x6B<K^Jiz!~xNKHh4g8>~V(m#4ea440IRAJ)b&4kQ<!xy5`qLcurF?xlvt9xJU52lm%7wHK!-oGEBG0(5!c|j-Vl;0)NAyyfp&2VK(Lw6tzJQoAG*d%S1*hI`w@gy2jL5Eo*Y)FjG-JaWlfn<zrX@-A`K78&p$TBDdrmY|w%L$7X;Bc~xqi8hgcNkL*fMlWh&0%i@!Cv_O5_$i4qS-r;};A2muG3)tG{=T%s>dq)<CoYokZRj#!MCq0!O-$C9VagEl=dQ`bbg2D>ZK^fUxY1+*3L~_foA{jM}pAdS$m*gZm&;BGp+!es5OJQIOoCR3pC?QbgSx?9PVK&gEG=psKJcR?(O{Osl$KY%Z6(pFfZoOx;9~q!8K@$pT*aBb*F=<J${abe~ojWeTto1*-c83b&`}F~);2`KkH=aJuU9`#~O_h{`SHcr2kp^U=uJZXyn_xeamuSZz6B5JhNRA$&My0*lM!@o7S&S5E#EAx)GuP0&L@m8V1znRwi;<&p%));chbJ+A1rLV09q%b(g=qK<Vj`bK64d)WLK43G4Wg}a&vkRUhLAkgq^4OR>>SkvTdO9bUD~!&&l#p)LyB}DlDXV}Zd@hcXIXF_B$QH9g#Agm?pc`*jG2*Go5Q=`3%Ylou&DJ1c`{vy!+jwrTUwS16%|cj7D~bWiu`(A$!6C;9+dIHP~)O~=2W?@o&D56+2JO?!n9Wisk|8T{&{rLT!bf^T$eleXn<IDxGTPHjMA4kl<vfd-*_oXD9*=7y^?0ve_5#LvBfg2OTCP#0T`j1_=*?bhlrLeC+KP|D`W3C;|{ygms)8AI!pdQav-qQA<!9cHcP|?w^v5zqV`{`90qD6?(&<WwZ_B^ip<|cnmiF5!E=@v;D1|NGEEhMjty_^1&ft)qWXENvDieCEPxl_)Fj7ao*mC^245d9%2<Z2X!;0`K1XmZog(J&;NEBA7v(xiL>SHmZkKhP?f}p^0hC=~tH86i`F|4by}Hl9@ejtKQT?~UnTA$BdV3+-zVds2g%HlxSk6*b3}-$>QKQ+efN#O&G9xBv&tmlTya~4^33a1cG+jV)|C{(*nVbd1h)j#l*SwUL4~?3km<6seGBUd7$)wIT;777?<R%F+_hfEtqmZGMm~+!$M%fwVRT1(~;k6!L-x0tk^%U@oj&|05gyhmyT`pBY^A$24{-PvuxsMdG8yhCZiCs#wp8?d*$w2Xgm6Yh`EF87^N-l>uVN_R?L&w~VYP^=}<!Vc^w9(ZXG~r$C^(V5zDx_uCRW22)n(<(Ep5>yw@`Z3X9!!;)807}z0`l}x1~b^+9VaSx^+vXi7gQjY<PBX1DtE9O0&xK&2h#i~`8NObT4Yn2jllM)3cJLTLO?ZUHUe%GwL_fQUx+xlBMR3(hGi}qn&_T1^{X9C1>6J|1-Bh@-34plXENMIL#dAq__}C!#)1}5cLzO$ed$Skf&L&O^Lmw<<4#>6OCf{}cA!ah(Mbfl)r`J|_XV}ur<tE3ZYB{Nv1%w`2AvS1jZroeWp-;iXvi}{k_9QP^^J(C_^4$2X(AwVUKhw)a`e!uo{XjN%`(XvDqLfb%vx0TM3MggT-D%3X(+GqM5V}4eZF6M*LE%uk=V$;0rR)Jrgqs8eDu}Ikj)*Ta_ok8u<i$Wa!e{#P1jAqnKV|EdZ%#&bgq=GO;Ea4Vw)dkx=PJLOmLT#I4K9t^cuHWqX3UjLJG)1q~^)U`;PrmPCwS;sXWM}R7Ks=mvaX=C)l>3-OA+0-y2K&1OB^bt)F{u5%^ukp);&CPK5Hxj=CkIRZNln0YNIhL1S3FBCAsJbV$-?Zt>9mHm7A*a~_A(DH#CeE~&HUu_|z91ASv|dP{{m)}0h^#SoSAO>OD!xD8tJWod*6-6LYG-&I&kmChMT<2e>(zC<;>z~;Iy))p2T@fD3!xzy8N!z>Rv7*xNPa1#(1wY@IGD?tYk3V@KotXbMh;*Nr%2C9LsQt?Df(3R`h7viwOvZhHvl;(<o|1b8dK(ds`G?aAiFo;4xzmIZ(`*3<OVroPB0BO&>&*zp0-=cU#06jK{eid0j6NEv<6kzvFsKmdC$WQX6UB#QV2g70dm%!yyvKSgo7WoCv9X4^wyM+LU5n{B#ErK)645625!(EI=iGHwr+}{?rY0_6)7lwf$6f9e(yaCGi(sXh(s&NDRTalF%h-foLX=WH{z9W7LRbLoIA|Nwh2u;%`JP0b+^B<Dz1(-p{UqU&9&5>8jlwp71iM&4G=nT8N_Uo}e839}Hz~6W=hxF}!vSU-ViPoqW?29nG>R2ajTKwR>LgBqzq*qO-jihv0w!oflPwn%Nlxs8~qm6+h7-*LSq_bWK?sAY2-40%U=MAAh(3}h3y~j1d^!HC6bJ<SrT!MewOn?CqwnvaQbp$HKZzS59&spTbQ#>MzSBW<rT`#3Ty9i9gLja9jW;h4d@hYURV<D}r1V%tlq{jd5noQPa#$+n@fE%pMu8q=60CLz_2+y!f9c;-h2v_n)N12r)bRl1@@C~;jA9`U#n=0e=QDwylGdcsjf0fR*&<J48ww|sc=tECmj4cUwHf5#toKZi>=)cj4U<ab!JwM8kkv`aj*0{eu7zTvMN;TI#kFhXsIKIB$v5G)T=sN1+ElU2gn1&8R8ZfF`9T!?4a2UgYAy}t%5zs402%tk4wT~Y7TQ)1uY)iffzr(e!^dJl_R<&uhPAiE^dH57EWYq3qF@T(>0L2mk5yu?%bJ`2=#7_zYm^=viBF68@VJrh<1+Pp!zQC$P@G5l6c^6t6`UQ)HFW+DN!zd-$z21d2wqni71Kep)?#+r9l-v#?tzerC)<zt?9P-_R1^8n*c%=lYu9`khpPWnvtQ+@1N@)gdM@1c8`og&e`*ESL{B#ZN*ltDffU^q~L&PhN3a9mAIPaH;95pAIN)rGyWRKc#J-l>=Q-~kHGF%v&RCTU?ug(R1w9e-fbCettiL&Vfr*u2l79#O1E;8M5M^{Z;6o_rVuG(t~i0fi2RUPeIdaAK=DIA^`r+7&T6P{Ypu{4MhCQY4Ou(lIGX<~enJQVBEm}k+r;^{`L%S}HGO6HCxM}-qsAN9}n?bDFR*+)c~oyqSKH2H4;s2oi|K%I5Zat`a@f^eiW0SwTzw;qM85AYq#U4Yp8=+q}H4-?H3DS`IoD$lityTF(NOoD_rY<!avdc~B80TO?SqrjE%#X_|}Gc2_e^A10EUBlwA5LBEOdl$l<MDGT8DyUNQuey3a78`hJ-ap-WfQDIgxj(M>1qDH<$S|tY_E$uoVcH?4kd5kBSb}rJ!Ti}%!ro)cvbCA{>Q?B~R_9eRzu7nOOQbj{w?);lU$!zH)b;n&*h9RZFN23!1i&`^*2wB^732_<12LgvgQaSbHjS(t7Y9H%UE3VFDJ3Z7iSTjzfhYcx-|s>tIJBT3jADofHp~RD6Lme2ae`;BxUvBNVeS{TaBu$@TJN;!v)vB+q>PG}9FWxJvbwKyY;e{)r)8K}C|Rtp=r$rA3hHrGu}=7_pLQld7XW34#@Y*%@aLipn3@cCD|GsGS-vgIWKo=0vk2`m0Qy7-9DXd6Qp41z`6ewz;5#}OeVJgMVkgzEVWN2N28_k;0!kW(OZq^C>kZ2I!*s{&w(d9-_7>k6Uo96SO87yZJp4|0Z<RV`%lR>i08PON;s$X+&hU76j((Hps6)Q4MgFeA<JSOc@SdFT#@CfRZc!dyJ2hXOS;cP$|4>7xFsQ|zP@Llmtu6{Iw?iTd>}m@dp4ov%L?d`@@bqbK;6U`AZBgLF5rYYNWnlr#yV72-ZkOQqapOttKo7Z^uBniV=3?Pch!NESZyL!%p2$Haer=(@3*$*0=Ka9>AqowQf;??>Gzo!?k%V6(<&w0wTUY_2(wRdWLgf^mC+oi%1D{w8NoH!q(BWFD0$5EZ5OS{z{I_npHXhY|=VavyZIdNc6hZ;0zgg=z2O_3C+9w%epX6*%<VX$ZlX0qL^!uvqo-;1sb`ZuS#UUccmVB64ykfQhySz#)+qkbQnl&Jd4R``wfkW%g3=A=OdU(K&ZxCqVGzX^K9ZNw8`P@ywOVlu>=zIyvWtNmj%+qD3_}69s%Oi9Ar5yX-XhfT&-%@OLK?Y}Bf64M^usTXep+EbSyzPyWdHJ#H7N(1TbK^A7yw1^XxmnKcgy*iNJb75ly67xn)lYp50Uanq*AJx?c4=*wW}wN!HB(00P??T$hgBowk0JnC#vWe3Sz9<G5ie4cM3pe^1`GSCF>@|57d~0r*`ZLjhWllhYsSAwG`4rS2kP1L-?OY*-GO@tdWc17ST7Bh&ve2os~dwHoDN7whK`O)WhEX3^q<OYDHh^{FmzHOcGzXSWo(u<%4R#f+RIuIYWemr%YCvLQxVv&Rv1{Bt{_ciz)(z`cn-@!bm?}8R~z%Gx}npZ?h_WpG|JAf#7Qo3d&4ohct3M9`&m)!3YX%Wj<6E7iR@p+MO;lNAcc<pd0eTuyr^SyRQw{Of6K`hG|3+c`dny6GX{#rhGpT>hKOYKZ$<u7W|)b*-cEn8kk-BKQaEQ?-54q+?}-`3M9FK`q;Qr4sS3)#ZNJ^O4Z+5ebe;Z|Kb6XpG3ZSfS-qBADp_a;aLO;+YYe2_8x@NzN+fGH+IhM8hv!4RU7tzZamwtt?Y_AkSE`FkOeC$g3L?b%!gw8_eIEVbhIu){(GOm}tb$MlAR)xIdJ2J<lC8Zy%i}&0H^W&;r-DUKk_-~R;{9uOzQnoQ11-(D)SJTptr{@1Y4EIvN8(Edl)O{rXR?_W>&5Z6Bb~{iUwi<aV5N;!DVvc=V9J@1!>W@u&1-^5f9J~52cRVN*o4?@W-UqBdR|0haxs^7e8TWZ%(iv>z68*$Xwy;lqFME0Y~+uXzCKpi!Mgt;G$Q%3GJKw4uUxKfkytd-EBX*Li0o)93DBE{2_*@tAC;{t@--<S>+|s&r&Oa6jD7L;E*v)~0%>w8I@qdSVHfHBQjocoSbGH~x_K9cX`oLm_|1@`4nt5|A*PyR3H7)#8@M!`wujQY-N)FU)#+n|?u_{<Uo@7!%HNHS?J26su>gm!gOdQd9>6gj{dHZ({G9ab+qhjJMXuQA5b%#A0<9&GPghccHU$!uX$b{wxo&x+o>MJvxEPVX^%-u)IcdWQwGLeQNdcM!>*wEd&Zw`24O+r_1k=_1)|+VSb)h}X1?fZvX1+(!d!~0aK5^~NenG2}&*Z>vrtk6Vs#jKWKq+)fYo5b}L2<yZeze7v%ZHSi@iwk>lb311-TBkd%|6_3ZnyAmXYjIEyf;0?zN(BAJe+$*p?1v630~{&tpwufLfTesuTHscr{;XmtkJ7<#;M3RX$H)cV%Z<{PqPI9X5^EhM*ZyehjD=u50+#OXW%$_LB9+liG;rU?{*(2Gsi*lCg!@uE;VBzHGxD<;_wtSfNu;<YA>nO)0nrBj-{vqATh)0S}uD(0oFrOFk|7U-K=<Dl$ESP-;m*r!GV1%9O!RciTTo)J2VCEHxfx6ZkRl4b=eNR55+Ge4TuVjx!@dfyiKAp^BpK!d_2@|bJELr{#dVXj3*V_ZMn)`JPCQ=tuiY@Yh9XPB<60@s#n-=i2kB=dDI8vpG`N$rC8q)RXrK?U6O?8(yUQEqwr)EZFom2gZxpF+&_NJ=gMqAlrr7)!`y<JV3|`+G2RgHBSnBa(1^l!vN<Rb7vbowb0B@S_z8Spv78SI#E@rHG~l9>)vgO=`06;QxfNR{yrIm~4(m`&Va_gxsv@=EwsaWOG8$$aBKm=N__|xBrKo8L2(Y~-b_T3aYgCq08^z0R^gmcicq5J8ZYBolKj_Yl{~<0^t4XK9U*mTRF^ZW6Wq=4uaT)$*vSLkT{3cEvnY_=2h-w7GBL4lQO>u(IhY&;-eptetikj1JKe1WGvfbD&GsRV=D)I)1N80?NBiphKe!jCEkh&saB$Zi|<oWDM3eeCPR&FWH2iQoS93^i8i@VRs4i+n?K~UH!ELUQ*y-;^n=Ddjl3`8h53!SpD4R~r!8E@;k!<mP<DiOHa(){Gd)=*`*Rl2D<tD2LSj+GT+(7|0+8ay0lhyq{F#EvI&r+xi6uN3!nmtbA3lL^gdTm~oXF}N=Q2~iVn2YgQ<ck27(3Bxhp4S;SE<gMpaF6ZTminKG}S0#b2mX5ywa5wy`zstT^*km>^B5@>rp6`P+cFzWtT&=mZ9OBo_EZ7eS{?IQ1GR~Riy3)ydw@}FoQUsBK#-31#!m)?F+{WB)KQM>JT?xbL-Zo}DiE0I;%lGg)edxlWK;Z3bcw^{2P|(0s02pl2I1cxb)(z`o&2%6{Pdz+>=U&JKfKvtm0uwD49-+XIZl)$gf@$g4I39Pa4z}6jHnqGluGTKS61;dw=Bp1zyMDr|J(7^cS&C!#2_utd6YR*>Cn7@9f3JvwjZ+gb0#N~GBTbjQtS4hR88d{^BBE?`WrDHTh6%C&S&SS{m?qw`aE+i?SUUpvd9IvNsnIK!mEjz>OeU_w#dkc|KEoj5BosSTC4@{SR|t=8c04CEtQE6WwO*aFT?%Zr;KDGB*A}T2PkPl#o$fhg_DLI7jmB6-kl|J$?B~98TBqcgx=Nh0Sb~sXYERJ~xX=W!1C~UMYpbG$4hO(?RErgr3sI)!-4vB0W~B+7CG|vLhbXvKt^nEnm<{$quMw`WhHReS@fBcg(I(Y?XFe|0r=&UZ*>;~JLqL<{X}X+E5*r+_ifFB2ck#81$*|O%rd2|Spe>&*n}7yxb@b?v?{Qah2z5wJgF_<LMK)A<`-UWD^$xt=I=nzullw*<3;G81Z1oMOSii{mNK~746&&)5yec||u3mkyn6Xfv;tSvkhcGqF$+)1sUwoPN{5BLs`@P!Xh<@W3nj-<L3d_v@o>1dZT8<9zH~S()YD~2GwuBL(J(y+=p76COKd+C=C8OFO0VXNcYw4|)Y9w-%J~@5-G|jfgA7whs(dln#b5c0}mxZ%ux)-HnYh3)WilLE!#%>~HuzBP|Jygx1{DaO+-zi5=n}uySOI$jDrwR|->Mgq<VWX<=VzvvrP<PIQwyIgRUk7^1HwMbHUsSnsIAEMLE&KyygsoWG##UZZwa<!Mx|KnM9{QTWr8BYw6OzDDie8ph23a*m9`Q4^h=v^N`5k<0Sd~rY)gXOi)R)r&$JTjK;23T`Hy-BjtAqOupq!qL0TbOvs(T~8(n56`OmuV7jzf@!FRYdz3Nql_m!JG=cfHgG*BGEYpsC`$-J)dAv2;USF&hClEz=S+{MCP{hvrRGW%h84#Aj&8yi8vS%H-YAq;rsj^SK?P7mGC0TrHN#^II_&1TN|1he3@Qc?mMKw?()zRK8M#8S)9PuY)mws<x(hL2&}3O|Ti-R<(nFN6b=YPbK4VwZwxJFE*V78DCR1-Ho~nh1Oi@2Cz3}gV6!D*v4}(=_`78;WHq~p24%&cKJ4T6Q&RVGwV3Rjn6!b%f>VIdiW!OJsn$}BU0<=+p$t_6{$wHv|5XFpbAfvQ((d+^NPO59w)7?_9969Vkl_|j_$(Hl&&it*!0b87kTo}2A?9ZtPTp20oqaWq^)J{deTl9R)u$_p4EG^@D-#8FBf?Qkc`R8Eq<4PD1(N_xrkp4Jp{}bXUDufeceS63mr-XpPr)%!9YCSNVaM6Kz&_V`%ch~{eTFN_XR=|8H!*9XeS^72=Typ;lN=3W8DJ2dyGVG#^2ppBo}_vBlA0FL=YrRl7lpTIV0%NIUoQDMSSe1*S@xOy>^@mr1h7#yTnzr*AxGnMo?LWE=pg9_ISmZ3Wq&q9rsaDK~L*Q!Xjig;X~`tvdRw0l*(=yJ_8?P85+KCZKtwS6RX9ql88S9Q^!|M=AU7y*|~0e9WCqSuMwLav^D7ySjM2R3!Qm<BXH-vo;D7wf_hN$fW!#z4M@KBhDS#c9>RVF2&ZT7!kSt^?e;R|50wPgIn2UX)=K|CAjYE{$SW`UbF_d|16meV1r~TXWqVMPX4REUT5AjZzF5&ron^mPBXFJ7#|zm#+@hM4x(bB-tja6KY8F&XRa(Ug*90o3xd!xn2-aJ!V0W>aQbiZaw=83hsj3rR=fkE06FUvoP0SXo!|GN2LiC+;1A^j-Az7l$H?$!jwV`S5f@E@>kugF75N79WQNuj}u!h~vM;Md|Q_((J6l;R{_GCMopaldIklYtVWpLBQuSyiXZv2D_=VW<hoJ5G_yHc%Ee~EHW?e`rgzz0+jc0e_Li61*GWlhw4d4Fo4AK`KSoh?gn8KfLY`R7>v!`@0&A%JCv?GcCW(D7G46R|X97eZmv5O+b7{ASDwHQ8_i&#naoh(o*b+<AIZxz4Oo5&Xk!B34VObhUWx80ifJP&3!6HVx7En(s&xHhp_OVk#(;SPP3&2?O*|l5)d~qFq;^yJz6fix@-D79w#IKlEM2`XgpqIeY#8n{ZJ7X}9My?i%WBEtAqn<p0tOHRTAQnKMno8b1YiLNI3>k$bzUJ+r_^LqB1XCW&h;aIJd2u>o6gQ0%Yg38LNLVCi{kEDgQC8>S2XB?*uLTT169j_H1>V{pgZpK^K{Eihyj7r?rCtk}_r-!k9G_!8E%tS7N#OAmW$GmfYy8p4L=u{^Qj;)UU^)1n)=4WDrf(J1R=S3GO=Qn1{Zv(iy?nZ}Kt5Q3OEmW^Tw13bWriP<yg$)~wWM=M!CmBOavj-;O`VBMZn($oG>@tS}M(FUcw2_q-6S8=7Tx$N&#5`;v&x04WcAb=XefL?<^5|Bxe&KFZgSIA6iq(g?o$-E27XfC23-q}4t9+;<9ws6=8yan{J7NR43wp`uGMS-akUP%{{>1g0th&EY>a4GO7H_|NhhKJ!XJNY$^gaiAr^?q@T0!`4u;Y1R~cX|!5CIDKFD9|%+1avQD@Xj(QMbu9$<0@PSna2xGQ3xwqi=jn0JCF{b(7DK6P%n#>8oGqTLVIZXDc>PgKYT{hk|RA8_wpyZMHC^{9rHACb#0HfMMx_oTh^6AH-Io@(<n3KimTB%A(f#pS`ttLvx6SiRS9uo-5#}>m+p`L^HNp7X<thwslqNs4ijIPcJ{~WQUCvnW~=CsgB{=nrCFv`Y4WlFFV(nB)9)kW+n^8K-yNU!TOQ;QN`?$)b1hReyvP^35Vkpmh6nm%^~=c@66)k6{AVEHf_9nSn;7ZL=S}6qN7g0&hR2?uYfk{VfQfFC9FGLC;%U__a)ji>EbIuf>beRU$smc<q$pz=(gdjSf_-C2E&lup2k++5svg&-)?v;H=Dw8X*7)o^1Rjw_8@Bmw@L!}C$syZ1hx!zzi(#XwGVkP{U-Nm`><C%A<al{LOi%DM1c=$?wwAx1n5|7H*H=u~d(6@m`N2c)O5Snk{d3hTK<kB;6g8kFSex?qdKn(I7md;HVtd<1LOFJKI9*LlTxyT%YJ9_V|7e6CwLHHw5g5l&)IGOJ%nBi7%l!t?@pIcpZouK`X16_+J~#S(HXn4#8cCvURlDN8O)7cEZJz#+lTjA8ut4f4%WnVoVZH<xmEE<Atdo3Chx85e;a(fufrTiqE?!+}?a^EGPOFlf9lyc3hW$iF0qUP{A4%YjwmLA(hyyUpVLd(^Cm`XId*QKO&}7IwOjR}h^=;eJY&DBt>F?E)6FRTZoN{GjQ}OTPAavjN?3N;xmR<XW0Aq~d8OA2!0p9`I0hwo>*5nmIRDV_1k$T_n<V8N{>)Fjpt<mSHrPK3X^!P}N6V+y_F?7fQu}QUL#S*FqkaP*{Vyj_U-sFAjs^^w)PSEo%OgkH8$J$dbQc@VE9unx@=9WO19ERgWpGKOEF#Hj|8T<6cMFMMd*rhwO^Umbn`%}|x9zpVSF%>tYBO%CT_Hws7*&CYZo(|Y$f^u3TxtHrB8Gqj{b}_6-=Afa`LDRwE27I5d*-t3Qf!yqQ7tIHf=>=n2c0KiB-TP5te=#sv!*r-kyoBdqBmhnhoLG@LM(Owk0RfRL@IV5IK&no|Z_Kb*HZ=$k*oo@oUe{i~u6dnMGR|Ny8vf0%zpzQ&p5pdq4%!~d^0<bn&SP;McPq=atD4-Zn^hgdtgZ5L5`i7#?X~OpW_8POCMkA;vCpDSgI2GLi?mClA_rzN+NDvl%v!jbZpBsRYS<z}l@fNju*~)&_<)KCMb@1TSU29K6Dv$$U<D~f11h+HNgeFPYQWm%TlSX4+r^gM$1w1QvG>f<YGf3k`83Xrdq4QInPvpon2_e6ad|U3Q_P1URP!K0plz1+hV+M*=(cn2fs)&!Idh`e1*skvIbD`zS&AD)_eJ)UWm%Tn^Km2rbPWYnrIxvB6?RKh9R`qE?@Xo`Hi2@Uad+Gcwa3XcD$5QLldqUm0hN;)%5&>=gmgTJbL3i?)kIC2%?^=ajIIR=L$;+O#7*n8Dk#h$+d=+u{H#<Kj*!qnj-vYGP9LweZ<*d{mWO+|b@X!T?l(xeVhPW;Dx1jkTAdrr=1du#zTa#}@Z%IkN%S-yUc!7DzTts;<U}!hw%&+3Wi$__20t)7PZQ;kq0uLI;fbDyV_rU=S@e(1d3Fd!Bi9FRqgm_X$zK;nhJoxZ#JJm~yhzqq{CebI`A8;`Nl<_dksKmJlh#^yy?(ovNPDdk;_C<On*O^fqhKh}?pH9yeg*%<a3>V?ru;$Ktg_ghkY57JGW?cyrPbMS)OM??`K3H=qNq*#3SVEZMaB26kLkWdGLavVPfmAe0^7HISWI0^ePl_klWSG{7N}QQax|G1oiHYqLGY6E$050zO{A$iWZ*&<oJ+~wF_&XLt%f!1qHOn?xSe=*QLJ_+7URuQuAB9Ueylb_=+Bt(pU>yReeU5LaDOP;<=BNO*Q}JuIJ#=UXAR4&YR8Qo*SGA|s!DO`N-nP`XE~0siwh18jtcbD+R@SBF?X1~e|X%K9Q62z&e}!LFB6&nn5JqvIp#*xkwe^p!>gA=o)Fmmal~dbbZbuyigNZwjFIdpCz30!lm2iz)Q~-w)LTWGwVy4Cmn(6DzdfKiOUg`QM^+{=dL#U%BTDZ!n6HQ5;K+6KMFxl4j7mp~!|{F3%hysdHd$1wa!lAF+-G;Gly{ra%SVGE{9_a|q!IpWs_Hp~xbr!LphQx|6!f$QuNMpqYe=EPMhJ`oDG*qZi7qL$V1g#vNM13<XQ*N>+yQoRcF~jtdyV#TDFp>DNWN{3S$wUVuXn9WGi<vo$Evw8BEDu7b4;_Fa$S-<bDO=c)4Fb>=>>n+b=}3dQ520(6h+7VVV?cQr=z(s88+{4s?K@HFvK~CbJ8m%+b|QanX92AhSf|BRBLmOoea&Wfoh2Zrkl(mZ$9^&?!F-<N6@dbR($`lXVt6qRTKM^h2P?|Cu3jL>{2#YvfHX*7R55<N@ZqJOuLRKyQo}&ux1%2E7wqEHH%7FG%NGWs#uvLBqCF&ZSoTpX&v`xF00Q=>dP)EYt4SEllzA$P{?O_$VY)bDwkf*9P&9RV_q$`>qY9%5YQ*W9tur4<e>AZi3I68QPrBNoo&XHuaLj-)5VF@=!RnPj*gB=E(LI6MT##$#R4a&KtaWc6(dO8Mc*zLWV5a~(=5xg$J}-03|m=`T<F)mIpY}Pyz$OmLNB?K0LV~w&Pf#sKVZb!@$~sG0U-GSl3xtf!!Suxm!6#rb<$=Abl2<=O{8Svw_-^unmwjnqx-pHc{z$cXA=)d8-A*0U!52*-~a>_78pbxW#JuQfB*%G2R;i$sm_$MHB{>rd!byFP0-6S5!heWG;!ePOw3C}3&TI<im}I*2{MS>Qmfmus%W>n`=3R=U;+&;(6a7$+EShJ?nNMJRgknMcd{&;Gs^^Llj~1O-MGg+*{T+^xSl;04dPWW2FzlidrukkG&zn)$gb8S$RM*|umK4oL?|N2=zr;`#jkdvK@A<L0u&j90D_9hKZt+=3AUuu8FNS49uO{_qB+)$vQZX>;cdev6f*VEyR7TjrD0pI$l|Pmnw$JOdAR%rj|?(;CphU4jzof<?jfPir!33TcitkohJ>61nn7Qy(jlFRz)-cC`qN&$s)rMD<A{i7uT=zdHpz*cT;z!bR-|C=k|ZTEleSJCa=Y`pZYVwP5mEHL>zCPt2bN_BAAnt;ucZkx>+v~Ma^j4kGyOf0+w^oM8n-7zzt+hla~N_^nJWS?tQ=-EWC5EH$Hl570*+p&#8k|r6xNU+C;+oS5F{cK3PmEJP_heu<b(^;2o435$S6reFoukR1`z}Z1^{3n3;+NLG5~{!EkC27dK}tB@JKgk(?F{fn^r+Dq@D^ow1CPmKs|Pr8cQm5#GPUPhfRg8?%F>6`+cH%?js|L-aMn3Ant&$pj1GENkjAl5olFj*iWV@yd9NX({;C)>pSVXb4b!K{$wTk_dOK8<g@b*o`s14pxtZ}gR!3ir<8HeO(h&7e)|z9g4jrv;3o#tw>(y(g0GmtgDvIx94+1(3#9pYSEf_l|Hf$m*7DC?l{xt`6O>f#>G0RqG+W7-W&WwQ1X_B*bb+PAssruTo19)1gva#!B(lo`N4*I5I`9A*aZe6R0OE16$}&w#17J0V+plqQNyq&M60~-8oLc%hReD{d;ndedugiN&MF-91v`eGAPTnw-mCqjr@8sV{_<#s%Ia|`r3DWR-Jnt6NYm2AFfev%~^;0j+Q=Ze>wF}*@r%jEr72F}*ZGM5yiY6qcMApy`k{s7JnI?QVq3B>?$arPb+HD#w!cG<tR|rxA;hpTOr~k(=t`!)4JxFh$Q*W19{A*<@&Cl3|?F5&s2h^0CsiEG22<@Ytd4%LN?K2b?6bcRn+@0`u`%g>-98Lwn$ZahXOTtF>eWR$~X7B*OgMfy~T-Mo!k|IiKHEf?9G?$?7gCzvCLk0r~J;6G=Ul)x0nB0b%Qh#s2J>K`&De;;d2CK-`f7#fcjgethe~Mbahmx7q3TP7TsQzlE`}DXn@{~o;b!{{wa`w2l-Hf+R&#hTsT>mi6NSV!OE10bGrXZ+k=4E;m=pa|zD4Ax06DpH0dEQ_tdwFrM`~8Lu&V+5=Bxn?_h+AD@;8N3LOnF?205!Oc$#X??Zl|y(nJ7Vad5dxv@;5!>+zo_vj=%jy)sRs>vi~;mdV+OE1hi)4n>y`<JX+I{Kco03SVX>aPdivwxU!~MTJsddvnp+s!0~|>@2gCuT!|ynXg#C(0Rmo^OVLvNiakZG-jQ`Nz<^n>5$i%Jj`F-z(}3U%`ggS-a$1$`;OE3ZF@E~45;awmJo6~={wd%ce;6h#<s7T0rCr@Tl0D+yo4C~vDZ&C94=3XKWA0D5An7BsFk~F+LijW|3v&!zZCEU0W6E0jrYokVVNj}81a-HVcgfIU9|Pg!>3~PpLZM3`r$x$3i-ykLN=Hv?6;1+Cln7aGg-YaZrIFK>8-|$6T!XV%uSAtm5QI>_V!e`s{L(aZXyB#7pDxf;@_ZA8lx1fcsB@X#lXON}Y8fqeVECdRQ7@4XeAhBKWm9-r=F;LkYn*e_`$#V4GR@0_BsXtDYa@nhhP1GsqF~f_*pkRsF&sP_f;H;Te%MfdJTBq=>GQxi?g|wzy<o{1FLx$S%WmfpNXuy7G9gQn#sI_<v8^0fUE){-MYP<^<RwvXeFDXui4v2;Na1KKcF$Ebo&uK>p3>i1%fYS2PMRASm_f;I6N*|{adb%^;m)=Xd)WG{WLheMp%_1%^RS~y^zd2o6W(~ww~)sY-N&_uP``{P!ikj}PguZOUY@4zxk>E`?-iG4@o-DjZ6BFVU9Yl8z=ZdKFZd9QiE2=#UiFPbVwNi%apQ__c~0GHQDq&82qBk4fI15P!(_u~hrvU~1auay^#2K~PeKk!LGD5_RDB5ndKu&l#I<^JIa%|-8K#9j=nH95V7-C#Ftu>t_#`T+6vB2F!lrrV$p`K)WmSq*QwMt>2ptF6=<TF`uzB<20-&Uy{NbesH86$hfR{X{y{Ndd2L-wz-(4<X`H#H8NniH_nbuh>O;=-}x#O=bEafyfwX=oCF);IJ68xstW8zKtX!NEJe*FYI`RtU}(x220lJki%fjN(?B-vBU0~Mid3}9K3l7}miR6>>b5B~@}5=r9mP|}q|XfE^^WF5+D)<%|)dNqdik*K1juZD2a?=21(kEzO-h)6nZAjat?0&z5Sp@*N2MiowEIu`xqxor5#)h-Ujg)MBJ^v0y2dE_*HBho_3!#W#2$P_8=)W9|a6L$7X0qh*3(XjF=_a=byafl7WPVuK#tblXPiMm*2_Ar0f2~61coCBgpgd-5D3o?K=e)NSM?K4dcuw%AmuH9wQTr;LmhlbdEf`+-EU@$<u9v_MdF0)m0ug8agA9%<X0s`Nbw9w}+OJMSiy7LHK*C8^Kni?Nn?;yzvx`<rxg($O0eFUZ}rkDs!4gNfvqmhw-p<Jz}fy(T+{c=~5UuHz%GzhMWfrE69doDUGoUV+#Fo%ni)!q)^<yOF^h{X-X)EL0La95EV8JRhDj<yYf64y7qbb$aV<Q5x$yV(CG%2rwvbRYr%>-z#gb2_{Jn)p~xde?cfhKYUi3-8zT;*mFxV9s1dNU1rStgtB$0M&`!T1mxMhf0>*4l3cBdZ;94uo5OMJQjZ3@0^bE%*^xVHRow|Kc;8xBY+j9NyN|&+qY-Zf~~6eidI|%xTu1-*r45Yl2U=VI=qekJ1y~*t0<#%zhmW-3&I#(_s4B`YCr;KX#*;fkP<6`#+w*R)kD=Iv*gbaAf_KI1;~%R^1NgMzD4(n&)5X|P;+3UQa=uzsPtBya15Wn!caF?rOnv3%#Ds$eZ24_iWYmgO+unX<AvIUf>-ZInWdDkQvB)lSxF^dCfjH|G_2tIIQ(9Le?askP-}ji({7yLk;QJAWHV1vMrtF-<0oSvIjb6KzO3IVnvWODbLOKIQ^f9H^hFQk;fYo275aLfEV<Z{?ZF<7ee)zwMNB0rwr7qa_V0~j{5=LQSbVw$cu#%Pf-0NP<Jy)9A-$Ou*VT_?>1aHzzVqjgN=xWK86hc1r&a&!a3E?FcOI?8BOZOG&ksgYO=hn+q*AsIo1S1PR`O3)wjzLJC!<~-4EN`3H9F)}w-1iN*}}BWmX`qz=-=#moj`GPd~k-%bwTQqW02O-`MSQf`xf;BO_lEY2XOAxli$`n+=#ec2((!5Df!^-4K6;qE=e2$)HhvToz+|wK~jDw!?DohW>@Z3^0NOx-p3fRx8E+Ela{xEQZ}T__d<h7!wTpkp5V<)Aoifr%Wfl;w4)<JL-F|hz*7JY6YpDDXTJcdX`P%WR>o(_pzt<st-&0uQwh@{^L;g8>cuKyt4wGy;zu7A*2Z=mvTt{{w&tq#fSL+qNmJwx3`bV0D((>&{`NjnkOWcj!M`n8pK3mSeH;@|tRJh4RwL{MVcv3&wTKDPg`tmhkl@FR5T7rD+O!7R7^~7>m1W%4m)W_DRSkO0Yv%8si4cGTP^6$%oS9ahK4XonGiuB^q|nX?e=bBe^xjcTLZ|bkk|Dk_<|xOb4=9XI>?7~M`U>H@Zb-BaX%CpgTmKiSHZZN!dNqB+Q20qO{mK{W@$l8KdK8^6le1L0pLj{!1ow|b47VBwOKgk5E)fq^hExtvkJX6ul=67B1{@}`cY}znRD}{JhS0gR843_8;E@UR_#tBM)byX^;#06nz)Gci+tDFF#u)wk2w0mjnn#QlQD7^jfCaJO=gif348@u3rx<CQ@#Q)Gx6BM5zsp9oKquWQvnnf1q0|a2-|jJhDSQ$UmrY9MNS&pF@^PGgI2ihzP1j4Tw%)2r5Zi7s;~=ji+SPq+0=aNtluc?R8d~)|3QUFPUDKUgO$1qTDk{D5MTbG{CW>KkNIde)B<57|)^{ritJFK6pk?BjK5YWR06zmUG))EnPalV`p6u?!Mb25F(eoXyxu<#&Ltr{>c}oMHE|j3!jQ3&Yz|VoiH8Qzdlb<`rVH$=tYX>*&ux{H`wbPM%ge5^^Zlw-3a6<4qU7<=%6n>lTHz*%^BZ#8X%V_tpxczMQs8u|~nD|`rv+wZM(!_`!mu*gW(P5mkZ_B#hUHewpTZjhS;yo7>bS&%?D-xfEf}~*dg$GqTtWkNdT@Lu7#?kfPeic!{`;gh^(SdzgryIU7)jHt%P?A#91=Bv!1R<8yRUlm`3X0DuhQ$3BtB*7pkp5#zJXO+iO@RW0Z1SvB>Z5|2&+rrV<A2}*7L=A#E`kOk@g~VeN<(u0u5EVU0y&t$TI&Xf!jB(#>8{Pl`9lr5#Rs760W<-wx3`IaT*CIjVrW;c2I+B<g^yp9Rrp;es4e3&?#DhWZ}yb*FPoCibDwP~*T<`aTSO<Ap@A0^KKZOrF|13=LyhMf!BgCMGxfkg5P;B&sE}vhXLVMfs?CQ179c|G!Fes1O+Ai@V>A=>t5d5GLfuks+f`pZ$FJJa8IO3VynIjUtu+PW{A?5~4}ZvGL#Z{Q7E76;3W;H?!L!B#zt8x>uo_#W$st7<BK#KGCBU=Ii!2ZW@c}|sJUO2dtIxi<)WLoVpc@V|PI&079z(6j7vO}<qWkcJNJ~^0mIykTKO#KG2CIiyt-n2@ChB=v;|0&w3NNNxfsrBS=%_={n(HfK>;-Ur)_gtmk@?CX9J3$rl^`p5<6aRY+xWl#U)Rr<1>~R!qORKF@3J9BSV2+-4d&kM6ViQg_8QD5QB!&Uu-aK!3V};uveutB2Z0P)(pw*TJa|{)1t*wp)#tav$Y|)3mZn|tQjUzRA*Z(v5F3u`gj7BM1>(A)XkvlW{*<Z44{2LaC|!eN`f{brIx`00O5BtfyD_hwG<HN2>VUv8!Cw-sr9H0*qqGyZSJpTuKC@ZV<NN3ErfbLn$L`)F>NOTYJBq6971aeC3C0%;9i+!)0s-W>`IA3>H4?;UZgZJMqBy~n+870s!_964^=Mhne<(nvu+enP3W(+aX*es0Ch98;>d0r4vP0I%4_@Gy_z|S}m`5E*W>Z&Mh@eX>+Uk4~os(Sx_cMa5Bt4NS8zP@tys4a%bUPeN8xJJnDNm#coG$*h#e|hR%`CCSzOg_xbT;uHO_<!cO<C}*+yg#vp~^icUtm@Ou@nB^sKO_rGtnHHa-j>Wf<RU>fJ}eZzv0#gz40GSYQm?sWUpX-#raIWU8CeQ@9gSO-)RU5UPr!?ZYRuh-lvlhQ+PX4HpT<C{Ao{-4BU+KO}aOsKjaPZi!S=<IO$!04Eh>7aX&d!Wi&ejAZK=kjpV%?34U>VpapN@1i3+x1XTtVMimO13zT3a(Yb5eoV9O2tT^-BV}6c9bRUoASn@K)B2`l_-xObzqIIHyd-*B^+hw&$@bC=g8&}eFRFCHFJ(PU0fqw*$I>OdUm$op90uy9j8QxLK$Mwj_M1GI~h{n!d3%khQt|>rb=<Dp_#5kfME1IwamK0+mjRn*8{eM6sXIPh!^HeXizERT>8qbsI5Vw;{x}N&Y1y=`66Qo+l!-<J#mI!=QNyHr{vQMu#<$L*B_ox~WsMhFLOL@Z!WuM|Cu$Gms3Ss}I%xNm$RYO1pSe5+TT*qw)8x{ZSw){jausR_@pO=ZQ{iM{oS~#4-BfG#?2(sX9kRY9QQ>&OD2Ngk<*s2aL)6fze;mqKn1jtAbCi@nkhzeOe+g&dGt|Y(dA_9;YLl4GzQeT@y1a^?n7Dxu>lRvUg&^=0(sVBVLrt+Q=cu$F0Fi$RWTZ=v_{kWAe(Qx5a?28`(O=6NNH6gbbkx^*6qFmd0P6Cxu%l13mtMQ0qaQ3fm2kQ_-B)EVeE)Aduep1UPPx7F2mPxP6WA#&m4Q*y106EHI)DOr8giRD6Bb(U|YO?rEm?4U;_-cwRt1x4c;gk#Km$5K@I>|5?%7PqWb5Wgney7(8v)?GE^pun;WCE|_fsj%QwQW00WJ82e6og?X_0dMdK$?}t6mXbdD;&bxk;@Lp%V{L$$YX)0q!i3%ma|O2*e9SDDWDT9P)T;~K<)Vt!EGm9m}6t)ejcx$qUjaKh~$Vr@0G>qI`D%|>2qtPU{n4@<ehMs(+7ZL6(~>(-CJX%vGE#vQ58q-amDSNZ$lz3MFISYTw8T(Uy5%kQgtUokQ0#itXdTN9FRHd`{J6=s=RbJ*{NDi3zG^5`{C2V>7gUr6)6dM!tcsFFC`tmwz<{t1UR>mOzEEwB1U{%HTr9pf{0qCZNz|wZYVev&HA|-L=h%QD3C<I1dBI)SFUe_JxxDkaTvQC8%4!puj<eqE}7aLyejepUSu?t12gCltCD)HssYolA77wS8}y?3UCXtb5?mW+7liJoM2IP61a~^U=0A7eP7~Y_QPP~WA^BUW*_5qL_1~}a>!+KB4jzQ8JR@9h+zTaW%bW5_(BhKutoH;hGIMMtZ)l18#pepq(6qX#pw!NTs|$0AGw$1jaF%W0?6F~)4o?B_Co|?OO{gn)7r;PR6^?h700glj`H=)zRL7W|_tspjiMcN!9irezePy~yQeo>#JmfdS+d5lt(_Vl<9t~Ri=)*AC43L~610+o(=f9c#Zt*c6;PjO?AK+yoje9?5J$hP+=+E-7LfR@A=hCpf8bK(O#t3<<*Vng~1&;5B-n|W^C6~j8%G&?^?$-FwK~HA7xR9Mx={Djka!YYpAUJ`DYWBWk3q-=7#fdcLp&XZ!tcb8V+pX0Kn3owl_vDuKg3NmsV^0~?CihBc>OQivHEuc(%=K>|dlA~!cA#S6D#$+|vCK+3dimC42t#@lh?_>65#_yTI3Uz6H|lNEulsqon9&>&j`s8fj7%e5)?EnD0+Zl0PZ>etWf<%#r(Y3u@o9W3h81DkG&3eTIp6R%7wIOuW9qap5GB*BO)y&rVSCJCIZHC=a*zblAMvOrv6!@FK|}$8ow;nFG{!vcUsPyQD1#__M_NcvMRL&~04ej_dEMvq7H)?>fCHl`d`)~Mkf`db8z%%9qe#GZ5>C*$8I-|IfC=S{RjZ?u93-pi<(eF@;C2L4h;ITCjAeBM(_kfXU)Jw@)?M#F7!V(XtN<CB;r|?Qp7Xv040A5-oxD!u-x>qBqu?H@1ld~%#|*r9iE6?e^qMh_hf2e?GqX315<V&tG`M2oKk)P=Z~!)4-I=kphs7q(Ob;(BZ;U@w0pFJr4wNM1KEhh3IB<!w@)J3${-q^!t{(uTvbmJ(Hz72r22aYqF4A`xWCq!Cil_A#j@f-`w2=_Bn9a$Woll8;&U+37i<GAXl~z!s6`=BEnho>64InZIBl9Q+z1dbbR_Yhm=Ixr*tXWS9%rU0`7Z>8x?C})iboy*!EwY5bHC@BRjdmHQ2C!s}O{Hh5em-~MkXVr!34ra`T5%<Ff=PW2gH-S);bZr^VF2WkVNB(3?A1Ad=C-aZg;*fE1(*heqp=Da1)o?=0PKUxT=U5fSV{zSM*~ZQCE|UV+G1~e*etX%Sr~)vMturhG?`VZju3}^l5I>f>PNVL1zs`VM=REVJ6tdgy*OJ7+Eur>N0jg6$jo0l)y*IgmuCzxDKXF2@QkvfGiB&fcjnTf^sL}N|M5A7HVjNtWL1;!6uz{0d*X<OriWgTLtB@@O~B?Cz1Zmx{^Fsu#VnT9Diti<^m##k)2U;-?Bsk^e;NT@UR=O?3Tj*_Z}dcfFMRyR!L3JnVUbA)`2OjOqw&6+^;_c2xmHdt{v26g&M@#i^|lHWqe(tt8!{v5xaLL>NvnR$2Shia%#OjCso+ObKUmEv*?0MtV}ha?xvZw#c9<d3dif%ZE?^OF|I7a6v2-j?7U3Xm&AQH0Ry4Bu1GKUNvVz2ZClHj%fa7^gsfvM4OdVrJ33CXz^tzjns_y;H0Q*|-*vp@!U>8*DAr#}&$hr|XWz#inRK_9)2530N@+I;0qoIn}A;;3kyYo4ybP8xA?kp4%RXHbKACK`|eG#FL;~cL+S9YxPUu(hnqooiuDA&u2T;svO^f__`(9u=7!l-ufrrOazAVq_~e#!AqQGWM+TkK-m)|=`FAMQ#I<%Bb%HHKr(Fqs_;80r+c7tg4yOW>S4Nw3xSQQ!vE2gFy`m#R~j+*Qs&f<?J7<jn}?I1fLjnjNto)m^|6#ziT>3VAe8m7O$NdT-(o%V~%TT7&3UQX8#XxQ^{a;_1TN4EmJ#S&6|lM~VLJjO3g&^joMTGlaBXT<6KSeU>}p@W%rqL*#Jez&_jmM&F&DiYRhK6~X~eU4>o^OEnUU)GPj|U3G)DZ;jQcFPeUK+3H=nF1)%`23NIiV>7No-T$T0nT0*-(Pm4EZKfxCta6X=Iibst6>maTuQJEtISGg@56P6r2R>4p(P&KqEm#al(#1NL$UFo+mR+*IVH<<%O0WE|5@F_}l-Z91qbw0o>X{CE5@GB4#Y-xN6*Ltui2Kj!dqi(6=v=WpNf?So3I?IK!fiKLYnl(8?jnl(sP*axhw5d3!le-32Zxb3pm^q%DO}@6(aC!W%c7~}u~X}{@?~TwjK(M#@9t~;AZ*gL)YB)TPX|x@Nfh}3XgO%wos`1Xz8nnP-{{;l^-PBK!&y?b^<$MIs{~-rp^F6Ndg#Vmzo4Pm`w*fAFdZi5elZRESqwjoipX7f>l0dqt@sH}WHUyhWd%30<Wp<3Z}dh31A?m-tBQMyhP<?SY#w;gYUs4@_H}?39VqyOtaHVz!P!+}kH6|?fyoR3b6D5_j~knJl=GKLJC16hkMOjc;K6bu63PbQ^h6Q4O)_a*Vw<@wTWDbp7YR)n<gz8YMAsCm9B1T9g}$Md+hQI@a4Qt~d6yvKS*5LAN~<ow5~0~^5`Ul`RU|@Sg<;$JpLqD{@GO>YAL87ST{>^bO>KdxfHzJzW-{6gVo;fhIpDyUFAX~LgjD!SXz1*53MgkJfm&bZIVo?IAH$pA?=gQkdBAcQnq)HajB+B$A=o$fC6NK^oq-vK`SHnVBxV#l)eqO)sur}ln2RNyTiE2QCchF$Ii{S}Yiw60FZ&xKezONbVs*}uGf>lkC5gl}2$A?nXk%7S*`jAO$Y05SmLvvf%mBwX6#>ym`NF=z!bVnd9QQAXil~qR?_X>b$9LVBWD9@Y1G2?3tj_-ezKp7pS5gtI^zEdj$bLdev&J{kksE8UiahLbV~zcfROIZ!{NN?p-XCtK7gbngwiS)4-cvsSWn+}0Dg0hw9w54<y+<`C9RadX>$#%V3~?%?PepWdTJRKN`<)Uf4mBxI4}2qt2(DZNnrQ_dmQF4bpiJ#H5w$a>eAd*keMP1kgq@WewE~;@uVW01rBQks-dAz11b1ykOt{L3D8O)q42jdwi?xzJ*GeD(#5bW{TiGzkJqLUv_W5wx8d5^^e%}7_<CO*7+{aHDX=G{zn+=0K+nIAw-R7lo0@n}QktGRGoNdr+o(-@-&XF$i_HU_Z3wDV$6g`^Kr@d{F!TOhd?e!lyJ|Yuq)qdi_#R`J5C&(4+%9BXeqy#$(9p0xelB!)L2jbI~ICIUbekV8BDn6Bhcyt|7b=K9c)<ibzJQ@VR^=AS)^yJc7w~UkKt<rBvy%A&@)Mi8yOP6lc(J#>YYD0@ZeYBzI50Xq5TY9}@_~iCx^k!wj)tG*51~48bGI$`eJ-w5Yk1derkSN7P%W>4FJIzo19iD8H6ZH`A&a;zPB652?BFm^~3m;|%kb~e>@C~Gz#fLK%w<pOL+*~AP^S*vo0K~UQ47PNA+FbLn-!h<S3U1<F5bgMnDe3J-#fQ5Dq6~tui8w1BmoaIz#mKz-q2w*|@_9Dq*kJbyi;iglM5_;tC5tyHzB&uGUGUWc(n{JfqlK_qq;WV6j$?7`Zb11>(0Qt}voxCE$Q37*L+%qtpKEW#HQ_9mC@XT^=m?Y~M0U<cXh|JBJTx%qC*{kAoE_L*9M>M85YgUQCmg}?DaH8@i<9V+KUNV>$7Ggin#~bcmXt%H<$d#_rc1!M9d7STQT!B;$tPV3YZG)$nOG)V6T{leKuUtJZUJY+?D)#MGg-)MQkZ!GD#PfEblQ79bFejnzG0$S1>$FLwUr_Qm{QD|KNPcR%U?EcjcX_)S(?*k^v9kYs%^w{8SpO)gBoLF56uQ#<w>)kCy=ano(=2UFLtg@I||jHlV5p!bqG)HhQq0+K)m87d0~12Mt>cAkn+=SIrneocGvY~90Aa#a(m|dd!3D!D-CbrEI6sNhy^W--TRcn)0N*OqRXP5Fw4q7m4fgJxxT!NEZFOY*Sz=;B0A1{L+OoD!ctNXusZ~M@W^AC#OujLGm9-1Q6k?Lf(+0mNT5*P&RmNzupeAGMs)f}Z1zYUp%~N<%vykaGAdu=!Om6o0eHMLLfC2>)d;7W9@VGR`E7$C6N<XUpC}Sgx5btPYYm5@UNpEc;(k%y`@%Z`=LQ*c`b|kQv4UEh<(jfj#H_sU)K+WkC1TqqhF?iFpaL078i@R^_W(!!l-c$TdZ#Nal_oV7Gh?rPgcRUfHmf=Er<t53L46rSLI<br`W<a!#w1eZ6NsPL2IJOICQN4Jo(e5ocE}ZDZB33<mHIYWE&)yTVaxB`Hjz<8<RbRv)U6=o>JxfX3;D$yf`LRd;!l_iR%D4N7y&lk4wVH#$|zpOEwvcoz;P_baI{T6UT9Fd%eHE@-BGTQap7eMn75;SP1qs3E{jpmjh0H`979sf8v83n#})dz^1WvngUMtRAhFhHa|nBu_9t$8OT7NIsN_Yn8`kRVCTkrLXJ6<Z0^zo>iG@Br)%ZN1h)?f)Q14I*&2_&i25;WxjSV}pc`o%3t1}#;Wc3kr9jt**Vvbr<4Sox=_3EFj1(ac}*o7q&QYUBBJ!{`n$Z<Hrx20^PwgLp^-l0+7_>0wD?z$M`6ez@$;Qe822%}kp%xXBlkefE9#3Ql>kzYdy<Fx+k6l3?-)ot~PArky+b@I2Ovw&c53@eB<%uk`FBeWK1#tV_JP`OULTr6XCy39K1C}t-4eK=(8u`(1?K|u#y*i(sGvJNXGCyy%@`a9(681?>^V~ukW5|+K58AE(LT>2I)jaSFhsNfzp5K{*E9^8cj+7Bf)OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<OX!g<J2pE+{99v}xks?(x?ez{wEP@~i1cC|#E(19OKm*$qO%w)^NJK>&O^5ZEB$%OP-MKbL9k+8TbD$ckSho1J-LmWJ8*xO!Zu~QP{w%#vSf=n~o3r&y+B#-kdp1sR88$O^WGel&e&JQP@=ul+)$BNCI&%kBZ-SIr*(!E{*s3BTR{<Q(vZebVXDh-Q*pi(BkO2uTuoa2EbYFB6(VJdn0yLIR?r8$|lsSemYKYFRJBgv!@oeVLkdI?Ej%5mJ^UhVS(NkWG%DIO|j<a?AA66L3TUF$Qt>A*Z0#n!ffMS8700gqiU~IsW-z=MuQ>8z;)_Diw>(?*#l9wp;YC`^BjeUsaBU8GUeu6AY8>iT>t{Bm<Z`h;?c^MxfJhfKaJ7MC~Dd%RaQbjg%VUAszs?}vW=I2PG;Vh-XY`$5h^sC>VyXjtiIr3DdeP()d#6}a&ELLGImPm%R45O+jHNz^(bv%|BjJ2(V)t?^jtoN43pfapw)RP`aa>Bj$RmI!5h;GZ70`lZsjv^wS(@<!^nuYR}9Nm1`4aBJ1Q$22aCCkftj31<vyW<wq5(>4Y)G9QVmPhXG;zc(bkGhwzBsNnKJrLWe^=8xWWLBQCR0#4qVF!z%mOp#yZXVm2?goFXzN*9y%MZ+$KGV#=E_oBO-tB&K`2zYr&-0FpW5(5U(<?Wncf!(ca@0&DW<wBJAw83a$}-3z+~TM~{N?yT@+Q;!Ye8En$TK}N<6Vp`trsdizrQ{F(BIv%@bWz(Nk?fjA*!4*#Evb%#d@aqXhIK&`QC@wp*B>RA;*#(r(}qJh|{|a-8<EYf>x8qLxLKQ=0#ByE0VT-3JnbtC3-i`481t&m`<@J<AkNt4O5`e+#z}5qr}JCiOPU{S4sj&%Py;3?oH{9NSH9+Z_X}ib(y!GmvH1=KQj(ArxXSmWU#^mzy%BF))sTGdd>ljI2f_RS`+>gg&O@-!_eqYF7L_GBa#R!5hTZVr~5yliSTRapQ;>3^HY^dSZ49X#nc4{XMjM~7Zm}DbFEVrx_r?95EnYQ_f1YMwUug>%GxsI^&(@7<02uJG(D5I(+m`61r9y|ml!abWurlatX(kM3nNBk3&nv-0rb%eESp9SKhWT%++i{>Fquq*;z&k>7?w;l=*T%iB@57_0f`<9>a)Ml_=zLxQ<9@ef<~XcM<+;u;hDp*97#<`^1{&QfYRG|CCH)36ZDW^r&Er=&qsOShN75jpUIr)z?8P`W-ZfM&M-{tG?qK9w@qVO=I-S(F6Vr8rg2!eVOf`Dn#;Ow<FKnQce|XimbL9}H`5ryGK^^%r*T-*S7Qy|F2k7HFvjwxU92~JamHN^V;RFZjbYo>8kcq1IS%J;>o(oxY|HppP>kuwiQH)|Zx`z{y<Pk_XPvw3Vi{*z_Zbu&m=amDVDF*vVZk(}FUGFl01@%4!aCiA4hlhydoI8U@Ia=8G9Tl@6>Yspz~p64TcAWx-~xuPKk>Xto6gdDlozU%2ryJVLgyZR?zMv!9*ht|3l%oNzyfzFqJ<B<g>U~jE(|05OTik&f+`CFU2lPZQq}$by97yNXvDuw<GK!$fnmu_xNOtf##yXki+Pu?u=?*!yk;!Kh~4#ayUX3}cJv~0iIjNANn+t(NivR_y*rCx@0BJ`;&}Cnax67eQKKa>Ru4y(qeNN2z>W+Z^h)PY9A0zPHVllbZq|JIp;cuc|8->=uASYJ=g&{W9w!;g@^>}E?YnO3bVI$`V6}TBO>*>PKruAh7^a6U%TZNIDyjMt4dROEUqn_M+cZE!9eb5k?5-nLj(<W{|Nn_z4d<-etda9ub>_OlRHX58shD+^CU;$Kazf7@O>dk^qK>~<j-S_xIr%2tl+Eyf1@wjq5ZIyP(hL#xeY6~nC9VD9JoC==mceM{Xq=i;=_g3i%%*<VZEmL+%V9Y>>$BijDhjyq%8muC(|Q*47(osKS@;D<8<XeIOr`JgE=-|D^Ad?b8S^N4cI@))`p9&YN>$&?aZGFLf(KrzoX#|^?R#hjMTbX;5t#lD6s4Q9Ukq!mWt0C<p@HHfgZ(#1l-O{PjuZB*ln83Y2(3OZOR#E~;&7#+I!2|F)_eLSqqzw=G6wup<Bw!#>}2c_MHRco7$w()cq9qU1~pF_57WwFuhn&eu8rUDd)8Wk@SCbxYjd%2dM|#AjdMEaTkCBK!w*)2LINKZG+Q(6{dDZ?J$Cm0Hwu8_e`CM#fbAnNhcisVmR}rFg4FBcvURg&<$PHfrqs3N8eb&y>YQYLfMn){mGjnAjc*NyWmK&6zDzMGs`e{)ccb2WVHZis*XB7N?q*<1{&1>S9dI*osEos@nTw8Dr*+TDG0D25D*t)m6O&%V7Cs%5_YC29n<NN{isGM$qBzy5l-+yN&ok%kRqa^SoYVZQ#EZ`i`zVfz;pj1LzA5a?EK~oi=70Zo|Nb-4Y>oc*H@S=0{o86R-K4dx)9&G)Jauxit@*7Oc}jXAd*WA&g#TgTiEmH5=S!dee5ZdX-j(s^L)A~G`V)@U*@|c!ji<IMEQj;Kp06(ObA%@qq&lsAK^iX?QGW8%bJdWCu8T@?eTC#n<8(8M2*@`}aV}RAl&fJ~U0_+~jGi7y#pmbqF*Ph}Y+`10&Qitfm{?s6%NoOImocXrjNm~DCSaG#nF9{P;Nr3@U*5t54({D9>H!5Ph~-zl;@6C0Nv7gWh9C?rfVwV_4NkL^jg1PDb-ow{@*o-|Jr0qQ>mpSoi!s->PWWY6Rz(*VS2^1^u~7ke)2hgrd%=w0v`k;}%^b!U^P!LgfuculfQWp<K~9|59{Tr9Ijk70aohLdrcMw^S~TnV(C~<Rxw}(qhFyE7Q<CU_lzzJtrudW4svNVH35r+lS+m5$@RWR&5)XsKnilD+kgRD^RbPua<F+X(j3@W!q|Zxs3eQtY>q{sa>)$iUo*iFRglje~-eWomEpeNIqDqK(UddIt3DQ-SOg=@4Uy_40ED=^=n8Qk`9EA%&wC`NTRraWF!?46;N8WyX#C|^1Hp310zbi`LDSfB(>C^ud9UGaA#xyS7MPDy@X~YP9@e(#7Lu1pxaGHkpk|oQSKTS41Iy6cUFhIzq6pp?^hqkZK91HzNJ|UMW!@!`g1_>FKj7$O`YA_*RpfOm+hzF=8yBRo`khKQKU9_fQ1I}_YHthx(Kq$wp)3`JM#0xb<0E9+H#s~{`10i+cY8b<u$c<0zHejM|#u(HEDtw-UMji_TsBb*0xe$R?(F%<=$wG_DH|3EO4Lyk90)=^ifatAkFN`a;PPDyVGtF+6V^cSkYT3%{W>H$dtfE9-Glxs6$}OodL^fQ>7e+{incj;qSy4_16pFQ0ln`&)T}2vvbwq!G2NjIF)~hcnia-V}MAZkB=x&#&n((+{g_H(gN30Oguhy^frf=W({dr$~H5|{3b9Rks_Hs-iZP{9{I$zJ%-U{PYB!}1%$FRjERRL283I1!6fRKndG#m{@!~sL69As6uw;@Ly6Or>(ucCc`)tL1=zi$Mw@OB7u+=Lvznnu|o-&W+JiTw9UCNFX*>eYW+GBG{Vqu%2ljYx=P0kR&y0Xd_amsl_U!>73X*Go>Z<!@E&{z^6fvX1Yy*JD)t0(*>#(z4ZD=jX5pknzz`!XpDCpreByt_<72w+_3g7M$+1#<B~w!!*t&8(a6GVZy`0@!<#z5=_uS>rg=rGiaHz;cg0C5b_S70RkXmpeA78UM*ul!wEc$kg*OX+_1n7j)M+1crqLsA0<9A8XlPI5ApD@U_3*@a-m8Zdq)a8{YIs#)`3;C!;_JPkH#;3Hre^6y3LU!Il@sZO%(yba)hyFShc5wm>Y@;cWveKB#|if`dHnc_(r9o0z-u*-?SJc^&+YJ|AsykFN78HY{m`nkDFc!&mhQ4NY4$>GF$nRkdTd~!cL}>@Aabl_h`oOf0`^u{qPUd;@<JfsZ^1!!wa?s2N>8O2)cm}6qNy`0(C_!6BlIV7Y0z;MFVSS7L3qB1MCv(t-fL5IuRUHt%W48q_|r{uUuu77n#M><WCKSr1?<XN$&ZlIxqE}Tvc0HMrP!U43jgb6a*>o)BycrI)vS;uQqKs0?XKzUz=v7&RLmqu?Q-Ft0@mw$Zpnr6ury6_{|nZ$zu&+HQHO}3NwV~DgSAfm9O%7^}clSbI+_M2xJjaLm}Vbdo#YAM0C$y>Wd^_o9jtpsI*41x!714mz$*2^5x2~pT0e^2N@Z$U9^P?u~b%im(5*Q#;$d?%CUo~=ZAu$Y8AHfC9_SC!x`fzD0L3ANZ?#!51hTIB=#!8WCQ>d6aa%T03<+2CX$GRa>1yodsHM#lF3iyqu3~kQ#7X#Vn!JQ0|Ov15CjMS_Aeq)A2Mgn;2|x@2?+x}9b3?lrug0!#$v#Q<L!WWE7g*$lawDC>#G#I5rBA*bd+oUk1=7Ju*}D7%{cipES6T|`wkZD!$|7;|01PDp8|lsK%=0GpwS3)b&=};_>vUw8e_ASG+%3kR*T$!nc;ANZ503TcT!P=sGqdb$W19W5hR2JhZV4eg1hljfgFCvlf4RasXhG~cOG1Pc66m@T)bonpNS1?4HC|DvMK~p(gQv(0MKZ6GJJ>r*)l`L-*0I26lKasSVxhfj~w3LCGvom@HJ4UK6|Hk!DoeL*hJ#JEtJEm#c4D0D3^dbkwV7XbvwCpJ8R}^#k5)TaRg5VZA>Fm)?R@UGySp&!5~IL9L>fsx{zUDt+yeDuFllit_1y6{%3_@;pV}A1g#daAhrBHN6d`B<D}4QD>?@a!LbClC$bxEbQ!y763V6W2}u*eynJPwErqr8P1f>28&p=8)=&Zfwu#j9DIJ}O$tXahI$z>c69Pq4p?nsGk8}tiFS#;*k`_lol)Lc#ilgY>%K9+>VL?e$x|dhb22D|kYlJ7u+du`{6*wMrDB9=|86N^(|2_`@#+uerxac0E+=Kzc=J0Ll^EiQxg17}4t~`8>j3#cWWI!5p-lr<ra+!Q2BKm7yUC+%2V>r{yg?I<ZkO9yMVSHn%M$=m)L7C-YfKa0j&yT3DEunBi&o_}1?<%(6<8eI^z@E4DgRSmQbH&VQ<{{%~9jlzNvmls<BQuMuv#JgFh7%;~1wmbzLBR90R0yX}3b4!sy{)+{<mf#W$FhY(Ru+`Zs9TqB#H!S#BT08uGzfVwWfKUP_~Hh7qx>#~Lqe=?ngHr^ptOA`lBU1n3)9%u;H%(d6zO8%TCH@^C3v7Qq1S47%~^J#n2>H(v*(0JJ|QuJRF^xJu-AlmdD5BV(azp=uSN<RH^drbCjzS+NHrt%A-0-x<8|J6L7Nu@X#0Qy%sQA8Fa+v+Pbe|v@QBG+hbaRUI2^g^p%37(gwNtlmn-F=`dfxdMD+)vcPnuuY9)zQ3(D#{95Rh{*ct#N`m|ZRgDcBX{Z^-+iIE_8ye}oO>e!oP3>_%+8Nw2o=R0q0>bT4$e{%8ljKFnYG`+R&*TezQgiol>Q04<79_*>>r1DU|Q=E7N`G1TUFeFNZJoLwhW=z2AmX6w%fUtzY^q}KJW@*y=E6)@>G8Oisc&V~Hssk!WqRxIoPbktsm*h1sFnYw<0r4I;pYS@P0L75tbVoMd-N2D#YB`HUTCdJqPw}VVSLRI;uI^hK-E+DB_^=OWtk~lT`!YP-?OInx0F#4`^<gL=79S8{o&@m>4<;%+npB8ZFW$^YCc-lbnb|qdSuiDR1Hc6kyV;12U2K)f|Jf3jF3bS%a{GDq=xiPZngj!h)FN?~P91`CkJayNTj7Y5Dk8_1n-@HDATq>r?)uPVil_5b(uUxewPfc;y-GazR97?Z=|6#Kpmr^2{K>w1ZVuv+^q~#wAk6}Ap43|)=6%m^VLSF0AhtJ%ncJdj7BvU1#c9DHPlQ%_tk>m!UU=x71_91bPl)HmaM1iGrKQ4ZNom>6v!fOeYw6G-<l9WVFT$k&z=PpHGjvsr#4QJO@To}r=V2Wb-NyPEdWh>I!sDr%1|uh#a5&>qSksdSUO;0rd^SEv0LiX`IKxzof}ED*<155r^$F-EoYX^y&NR{ogr)i`c|`WOlPo=iN6{4p9@`dQTl{4R3}J!|Hk|2hA_2al^prpllLa&?f1PmFrtisQ8E<V5H)<CAv}g@iXtT9t%il=IHxpjasY&f+KG6wTIKy8%u=0W;)cB$2H<|Ap#$+4JrHu!_m;?nTOol{4_KH;%IbFLc6rK{J^IMejyWbO=7@qUg9t8D9r|;AC^JWJAt9=AxYaX3U9|${-*EixUeyfczT=PxkPx04k(kxz?x{|A8R;`7E#;sjZB~Aes(%qk96(r~d<kv~jATQd)HkX+E^Sr-AzHoUUzy)q_W;L@UqaSS-Ub_yXWTl{{I>~#f5W^#8_ZAS7cmVFm1Iajzw0{awLA-Ej!{&Gyv=hQG9z4TpyRJu*XrfTnyP(gPh`MgSwjh1b@QkE-1AWHRljFvt-cM-{h+cqz+Wf%e1w1yh1noEH7$V025P?1&Wj=IO$K}6%Y66V6)2q%_7g{9jHV!xJK;bf(i?8D<NnW<8k?0wfar`phm3e&z3oUk~Z*1|C+%vymP7H2)ShOck4kBhVpehbqjRvl*jRKWd1pqi;*p%uzDf}b@Af)(r5L2if$c1Mx4jZ9?yc@-amXJ|Rk^5AmeX@s_Cs8n>LTPfH^&=P-qnShI4~of|HhPB=oFOC8yogxBpwi;7Hxy`XH^cky2V-nzh2ZE4qbLMapgH>i*DO-fv>>mKOBDY*0wA)<kXWRT8?2~TccOiVRxgE6di95t@6{w)s8PrRYl|toPi4Otem$HWnPE9MSk6#!$+WFAjC|@9-lfS}<HQ7p+EM~%<e`<=N0KF4>jN|#Nr&u{!zo&|!fhI@&mWg(RbZ>oy$Gh^wu+w)=B%!|5Y&fu9)7_<)@d)<s+Co`!Ct<W@8*?kMaD(!I>^8DVS?(rjkFy5|9^a#*RNfk3g;W@or2xakg0pKopY5WvD;`7$Bv!RVa@{58qPKE`NAnd^GLT&3Hq+YKOGO@>1V(0A^i1u0#5W%InYI9iFuRmyE44Y-IvFANi)*8TJq1pvrh7QlI-=Bm#`R{I2^Ll#SPzPnoNEq-%T<w%6qreDIsZ?Rvn*N1OIDgth%N*2=ih#zOGg9S}qwUs1TWM1GxnvP4n8aEy;XofQX#8v4@4H!p1}N--trM;4xZTz@M;jq=w+50;iS)D(DQAvjbh5+Xr;T8l+(dZuR6}9f9pgO8`h#%UOX!J$|GMc?~D4K!CB(r~K;cQA8%-Xp%Qkfr=;Ujl?RX5BDh)$_=Q|tHLC5p-eZ4Q6kXe)fxs`Ns<PE4h6WML69mIx_s|!iRd{UoDz24%0VOKWI=1EP0x@ktY#!?PLz?P(cEwf8SQmKP^NPMc&?0b0+Ppr){>%j4s1lyaRHqkA>D#I@@4=$h@!!6gxzIm2Ga0DF60`-nM1dh$DjH&tX|5r&W=<Ak#UO!m(C*6eedewpf5VV8Rl;KOpfDZ?H|O&sP4^`h@U%KXr`0CWiOlC#HYx`Of&T3`xnS7Gt6<DB;V7!4l+WBU*4-Y1loj@tL6R2x%(;!s@wbi-To=hbFm0T^dm^<LF6~v(q5}o@OU95dN@Fw5qE4aCz9NY=jkQn45~@&Pw+;8!5|R6LsXa;MK;8ucKntFjFp@d_XL;ex2Fk;B?0NlZSa2DHk3y2I>X<DXCuQd+pjGYid;IF95PPOrSm(9(;(2?S$t$K+)9YR^irLE7=;Gau8=~){(XeR+wcseVb~==ew$?FLiEYe$s_)loBDnG*KM@CVH;ATtQG3#E+OcE_(J^d2sW1y@!-(!B#&nsHcklkK5V`V!OXI@8TY}Dd(73u!2j&%oWd_BdNtuc{+XAdRNS*##}dKJvsW=F%4vkO4cG$ai6A8}Q?f>b+yzeiQN;3v-Vq?ewW$CTp?g6P^WeL}QaKj_2ug2Qvyq_MOq~bT=9+sbxvw5r>;$o4+a#RemHwh;@L;h~bi$JeWwaPaG5_FkAwGy3OsED!Zu9hW!f1njqk1|g(0)4jx66;V34>4+qJn*CKex&PYTL-k_3Q%RL$pg*msgzw`vZN6p}wfn9&3|9oS=)A>}MAccn%P*{ld%gZhg{|8U%}(fyegcy2L&lPFpIJESs|j4w~p)$#2xVMc9(5m$9W62|s8zaxsa0ss{u#FBiEcj++12D1gaHBwh@&Uc_wr*5FpS&ErVU!>+Ad0hB4c^^HgetuT$t2mMhaG4JC=y-=n0NP)e|lG0)wcXl>6A}nd8z*uZOi222H8Dt}s;-QX%P}7!rNVX?se9*cMO}^US0b@R>7bySJ+RJ072#;C!T6M!GoDeh_S9FvoluS@jt?W9x7ut#i%GWo7<|N%ldEJ>-!OT$Q8q1uL2)^1tzbN`{u4!Z9wV?#|J&0pCeM)Uu4k+zsK|`7zj$+>${?55$*idK|Az*SIt{FpUF$uR<z?HbXLws0AjT@oHhl^znGAvA<nio8+11h#o+n_uu=Q8F$kKQA1raPLyPvLqG2{B4QTh8jKsgs>E07RE6ON0fM3i7qNl<enpZt-7UwXmYLkP^Tux5$7|f0gtNwlx-9M6|3+QV)iY`IsvS6=WdA3|0rR<aNBV^C|Uyz{~sJ*k&?w*LbE{xUXhNrS90cxLQLqUaTl%0Kh=DG9yLc0_K5oxLV@^+6C3R^${*0f5dgG<bdh94!ak|g+7x|I0m+rQERtm?i}m&l>#+b=+2!_ncs0?VF;mo5*^2k({1^oSN{q$2LbYd{(Y0!?}~;Nf0w8)0mc3`xd`YFPT1GyDOw#<#TYUG8;eLaL$_0W(H3I<uyrrpio=U1E`szULC^-;79-#KhBXD&zHR}CxO@U!`4W|niMD6i|4HH*zqx;msC#OcU`ScfI%4H~B+^h<d!4C>AO|>;4*wMrUn_Wlw*jZUddDyh(k)fgJY+pih@sx+E7Y@@6Xk#v<t1?)uio7>EybV=<AwyM>@irxXi!vbK@*}8925^OI4snTV6)$RPPX%mNn@_-%wCX(%!{o624vD7>MRdPRq_Pu6{qFtlC3lo71Ely^=FFW`6sq-KExEVU4Tuw$R`pU=6p~k{&NhM09(~MGnNP^=OUdb11HWP64>$SY^ZYEq2gCP5#pgY<*4eryZzFuUbk``?b&D7#o6&Hq|wLi+zH~$qDR-JOt}`c%=gPx@2NA1^^#9dN5)+PeUT5TA}8THNEEArWA$KDn4C%})-*(g+Y(hrA+`*Q0^n)JoweIVL=@E$K=;84TGO^Q%DwEaR0*3R$&j%Xt%?I^yqpN*w+>3(2G!so#eDVIC6JPT5*Md}sJZoiOwoL>9C~4Yf0tXnta;?gQWiaWN^T(xq)Qa|_K-nWj|uR5u^Q8CN2491^ZxWH(vuDb7weX(#&s_Dd`VQ`GwZm@_;J$roqYPSxL|JlpzBPTB9#wjwNK6r-wixQok6xKXL_U?3drLsEg9VAz#55D#S`7xp^c=YagB9U_tFewQyUnID%B7xl7P!T(y9UR8!~qD#Kr-HU#cCsUV6F6k3JA%o_jQ>wtqbFlm$Mdpcd6moEoI15MmW&f`34`ZqA))ioeY?i4t9P$!?Zm>WZSC<wLiXcXEId!YHXCKRfYWKu_qroa8-uQa82q9T}9Pb9dC^BC34dd#FYsfusON1RA>*j#|m0dW<74r<s%T354QFJnILqd5Os{K*$ZP0Prw)c6lDoH*5%x##o>`2T8|eTY=J_Yq<rkpTsh}RCyfvYG}D0SVwOs(-8e)A6J$qkU`TEpGBw7pnQ}D`QY@pDl-1(62+V4@C3ifBIiz<W$Gt&IxM;~!UK_R^uU9`{qBdc;D9}bA`7DYp*0b2d-50`4>OwdN_r;a{5%%z3aC=zU)<@uEVj6D0|>s9feKsA)i#>2%)XS;{O)2|D)inxnvFAolZ`O?+#RQoj5M}Tarv>bRG_F(+9mSB!E3mL`-Z!O_rzsfJ(yW$D@s?XzXsld@$KzjxVOX8&*l#6vZ^b!Y-f;c3lef9HhB!}!`n*>-?><GeK3!`Ohw+me6Qm;r7K^=X20%}TjOtkl(aE3)dNKOF@<!uPwRtj(|pyqJj&l@nA8v+MS)_PXQ^3c+Txf!e<!*(fbrch-`?ac!k-${kzZ}|O~tY00}FVscO4Cy4A#m3J{6obUW7EUB3ouIvc!gouWbUdgblg7H&LC6ZgiA{8x~?viBphr-fg_@%pgG@h+rx|g>`ia4uEjw;?gl;^D0XF>jW5(s5=hQOca}ZvsnX9(-v{VNI_Pm;y>Y2bmr!%%i!CuH~u||vri*S{!i_QWJ=)*H6Q|X#J9UBiZMrwock=6Z_56bC`o6Eq>!d3mq;aE+bryIt~hH9&OfUcyV+euD7g-l>;_uHb*gZOs_5*kWd^WU$|KB`2M5T4zA^8l`7A7<*HuHz5Z9D^skX3cs<^$6?_pi$6^EvALv?TOx5OKsgdw9vC`yd-iTB_q#kdgX^&3w9@o=W?cWL@aBegGlYwU6y!Z-Q%5%H^05$c*A+3AIY;9IRobad=vpsLXQVA^z6!e=ER!x7qbM{zffJJOQfY3e*tQL5vGOCc6C>dFX+ckZ|z@>`?iN?=^(TCj@^69z=PRfWSob1~-$PJBZqKz|sdGNMarf#L#$cuL8}HkH!=ma*buiy#6oVa1i9%Z0Zhu`QN>Et%oMN9tK~+-YA3de}^&i*;9vY>w5n8YEvZOcQbAWAL^ptqmxE1`D&cD4D$Xku|`o&tODl9WsNl3C>^)CBbPE8QEr*6WO&~$pZpf8A6_(tdBUwXzM7%sh}l?4x8_^r}9<o?Xcv|bUHp~Od~rOwDz#>>eMg887V`D8plmJtn?k<`IX-za&|7f{iexa_NGTlZ-Pu<^O&5Jp?&B%UKl@e#xw1@^FpmzN_2fsW6wsOLT%Y{@R|eXBCH&(n^pz1pR?EzY>fgx>i{c9YM*|QF;{6rX2GmNu67^&WFtSzOH6LK3vqkCZ}e;Lv9p#_4vA_m{-kde4&;$@YCw{prHzOL99o9}Q-#&Ra#i%5T}%ee&V{z>9BlCD8={a!upP0szf{*$;0zYXlq<4}POTgJw^-m>z?5{Z-S<SwnVYM5L|hkCqWXZQr|t-;eO$_zVxtZ|ND=*55YL*lQOoOlOQ1@4n`zG93?)qACjgRcVNKc8$}%Fx%<uqpV{pqHJqv6|b;;DdI{w33(vBEceFlEwQGsk^=M5D*oU{S_rV*ZY#XXr?y_F524vd+_hLp?YJlrm^d_!s2R?Kzm`Ssc!W4-~@_DuVudie|xQYfA2Bb|bVA9ku2|G!+4?=M@5nCe<u>sdr_N&%y4{{+7%<_uusijqz0Je7vJ`~D{hI(}R=`A0My&u>t}`kNp=$>-Y%BrYy8-{{KM^~rbEfrbpPdhcA5y>*1h^oe849q3ES%k@|jZYM8_3R!?1`5gN?I8YLUXQ{6n)nG6h>}6mVRn72zU<z<EO`V$y2KVM2k^KSz=Q?SgcikdO<G{rEvLgc9X`6mGtQ)mn%RS*x1uC22VnV-W`1k|I73WTNP9<!;&rCuCS=+QJ^`@F5;u-1E0>D;AU#clo)M8&#g}nah%@@Gxg`a)QHlypAJ<0WaQdy#u$ntGQd0OQIh!hWbT^$^GEVZHc%oOqqe9b<n%`hjvBu@v^C5tIU6efLi^^Au5pA3Rek11L+Quii1JmW^0`p<|F5I<LON94NSyB#%xK7C*R3B+q@l%C|aOuPMReHsy{#N%d3mZ!1*5EvLamle$I1SZ}LJWlM)OHeEgt;O}_CrL=w*`&Cu*=fIohDI2sGl7<^dwX!hQ6gXUdy?xzHfOy$NhzOht5t)3WECbvYKIqvL*pOnzDUMob36BgP=ka~!VzZZS+L>%EAejukR*oEh(6`jp#cR&3`kR8X!Y&bVK2#c6`?E)nnkDyl^I+l^uY`xXftAXhtu@6d=dWqM}ujGbRvRWKscRAWU}Cp#!Yd#Jz*^4e`q*~aVpkuG_vc>wz3hTjl&YTCI_AkY>Q#SL(WfPuW=r_2K6M(VW8QQa^1_!&#4UZy&$+R%V|iK!<9t<%?+q%l*mLy6eF@wlx>gJjS)CaX%m2OC@?h<O&+2!_3Urp*RwjdXjf&eYsQM~l{h8mGk)-lVRKiq9^FVk@1rfdyXM<}?Omsh%lMuW1KWyC6G0f34P5_r*h9*UKt;KdawCZxn*F-+*Rrd0AT@yatg3x?2x1{H*W68hKNLu$&;+@`q{N7W2`{1X-1oM8SeVaPPS}suWX<K%fZRD&n6AyK;_Gcb$?sfg8rhDocLkKh4rCC7j!rwVCR{l~jWUiY1dc$yicD=5f7Muo0(C0?H5y<EVl6^H1=90q4MnEq|CA<O3eUeE{NV1eoL%y&7WU_zt|62zPWtZ}%|fCm0bJ~cWj<6k&CmV%7aokuU?WPIK=})G!T&3;dKRsb^o)l-u$N?~1d;)3M$~6cdL<&ig5G|>HK&d@jR=m9zg8?R`k}cJ5$QY*)4|S9`NsA<4;FqwqbIAoiUzZPo4v&es;WHkfb&(?%w!*JGc9kfQHx=XQNpCmt@W>Aw?OhH_yvhT0Q&ASjHDS?b|Iz3$2c2TJ6Kv5KxGK$j{AUbU_V#g6hS{5dHk0z&*vg@$;)`Rl+VOm_a5f8O^qCe{EI1jD0uyH%Zp^8qKD`zxtgpK@=4zi#G4GLA3&(1=j4e(Xzqz3_b>^&m0$JUD7HQxGv9Z`zMoABvm!qVfL<IjSFQj?k9+>sB!^PBHElkoJ@?iP?c5lb52=Sff@IQ%lh0Cp(u5Iq5e_WfzwtU<qXUf1!B@3coDF7I*1C&pLlfv7bN2D-E}@y>)=_JIsUvBa%Il_Ms}%Zt&`Y5rvZaa|g%BM@)fpll{3lltj`|u$(WE;KDRp?&>59>^q3UrG6he4PG~i7giA{|+79Q+E94ydXa7z4~q<NT5zK*<`3~48PJmqJ~VJ5Q)A<$r92E-HN*XZM%cefok2PWuy%k2vs!hobVU&oM4xV*uTN=fZ>ZF~jW6d7i4<);Woli|@A7`sjv{gU<R;DQ#X2ZoF9=th^7qzzb*Tw&5!g=TL5Jdrt#j$jL&jcvIsnlJSDb0ryPrVxHgbhCO0h?9N(rRQn7gPdvVLuCXHVtEqcKx@%qPpcMOVkeTvQe<X!v31i0w`C#%Uo(B!yanat!|}Jr7naKa)k*wHF4KiY#kqNeYHWnOMm^yX#3F<S_Yd=H1He31l8hPPu*z$>&H#m9k#oOX)p7M)2r$5vFSpz|iB?D(^psb!Y%FkkXqu=lY%YG(<%K4k0}+#>5nKj2ZMRtgpd}$tqpt<FUPu+N9-0Gq4M}^OSA-Oqf>LYQKn=6G{c!K_VQ29ytW;v?o3#x|?`yd(EZ3Wyfagewd)mMugdWJXjB;p5vL68M+~cHs3o4?+u?$b5E1hITZh-mvdJuOczS<`i;?HQ0B&E5o(D_ohln^8=(|f2s&v73GpXh>(1?s4h*r6LYod7`siV@-uC!rUAK{SW{lgy@s$Ey9aGt^nqTj7*KzC`j$W62Dw{V}7FD9nx4iIZ)V!STy~=7dLP4|TlyqYHrv^h@!weJ<Bm8y@~xh5ZrGs^1{U*9nWjt72x5(SX3x83_avjU3Iho%;DErlW5Zp)OY-uH{o+=#Y7ajA9WA<jLZH`C@Ijc{e!zIbSW<t~w(#@(FIE5mkBxXY4Z&QkSs=r{sq78|0Vx1rledX@rDG=UF-dFiYW0S+Rj(7=e-{3e_0VF{ZiDoG$Pjb4MhQ6Q^U>Ns;>7+4~D)_i3f-ZPMY<MFLnl$gs$RzNCcKG1N!#98SpK|A~@O1z8Q01?z&H&pEuLhng$qFeD(Jm2n6wUD)}df$dBOC1&vhiLhP`;u{W+HzZZ-D}M}8h2yt84VrLUC|K7Wv_|lk3+~q$WApsJ5dPVX{^@(Y0=D%UWFoU2z(Tx5g0x#VR(v%vO#%ubD6&;SUkNMuS-at=<5x}6Z*1h4;~3*$p6SxDrhH~xlI=}(*8pAk46UM2e_C9o<Q7Xe)UOU2-vqm8>N1#p>zl4av!_}FZFJx+1K|sx?yUTvwfN{t-ToUX;N<8(0b~|G)ba>RF0Ax@-#R*q^&c4U1!2~l@lHKqaM!@w>bP^hZ3i(bxqvPe4MUtEjC@Lf12LZ%$^Xn!q%faD&S3S)gI(!`b$95RqBmc!2uBAo`IwmFNc~*IYu?eAooK?I2v>7uaJcHb)N?=p5_5ugCg7D1Ep+0@VrT(A3QAZDF-rve)pYxs-7}ACbYO;&WMN8`O9oLURRj|&FN00!Hv|MYs=J}$H*{bOp1V<34)JQ{)emd|G>C}v5Q;#wUXC%c9=Jw5ulSxjM8yX2pq(&}|Ask2{zaUGUZMk3b>JQ{&>N{p_9N?E_W+p${0snT^Eab>(8f7ztK`_Bmba^Sjw?)kw}gxxgJ?g1>ux9eM{XeMuR<u@j!pYeZn?aZ!Lie%m0fh(oetecH1?eN%m$sC&bUZOo+UvR*2B{!todFTpCQt-4+dta#gbbm{Z#?*U}$5Isyh6;xWl#CoejjUIwk;v7v5a}F=i+}5nST3-j@$)`k>rfG~wp|q2I83Gu)B%Syq=<*zK&c2OCUlb@h_ogQ`&j@Y+H(WWL_ZcTJg+{PAA=VSlI&#Lb@@a0ycg0eBg6C%jO=ky>HjD)pv%K_C=q2Kxr7G!Z4pebsWml~8W`0Ri+kA|sRW6G1V;6t~4aF{|s=$|Pti!FqhVQ;{#jPdwaVMgE8l*gHo>UdrD3rZ^aY?yHeM34<1Z@cjm+Y>4y#ufdRAT)8b05O~0h$CNK4ncWf@dkp<1Yh6Z**Do?P!~EO0>~${&sTii^UMPAN$#KhWpUV$;qBq>Gl<lurNlIS%Dm)n<p_A?`UoQB|4~ONhLYpp6PtF6M^GVt_-TcJMc5SqCm$x`Ij$OJAe2fqraw0Q$wqrbqp5}xF78ZXLX-M6WGm({6J#?0ltS20Snu(AkQeMK_3~-l_r-lKzPzob)A&Vwpyk2;Pr$t&9b#h3{Lsmnsy@m=fxNTf>&GDTuUxWCGDfyrg(6<eWLGS_i;$HNr5Vc51!aZMB9GQlLFc4nR&0*gRFY?Fyv`6e{o(OH4osaisj6rNkfD{O9_MV<6e^4%K?e+t{8$NhrDibF#OiuNdO|AQd`$pNC;3jv;h?bfvy_r8E(IB{Rz16pt%091##E(`Y({0hh2{)K(<?R{ak$39mh(0JmUGZAmtt7#c;2X8rgtGoC)4&&eU$ljSwvIS($@b%d>!s{lbm|mcpqz<faBd=cJd!c0g1eMN?(k&i;9Mjuq}WLM_*?BmwGi3}h+2W=s5kgYLi40$Sb@+&l`Ot|FnJ5Zl^jf2uWSuKFPmt~4vZUx-3IvcEtCr+mFS5Itvv_S!&`z17GTHNb(4icD9Y!K>;sb3;)w%+5~ukY*zQ&wM*j&(-Qh+98#Y*DHeKYR6hW-Ao+6bGZ6#gChk5Z|hLn);DF%U|rP_NUSATNd|GDrWGut#BWPyZP`T$tq1a<6MM*l#rNbo@i+3DX$0j};@X!zIkb^q}VtxewFUuu%lPQzfh1uU^Ee*jv>Ln_e{UJvCr`V$>y!OGN%OFHuib4Ci-9L1uGvVL<w4Sxq{5fShVouObfBqoPeUpc}!klTiW*WkDALanW0Y!;b!H9DQdg#<p@!`>S-=1KsM@FwF%Usopc+neYO<t-dC-EA=z5kbW+Lhw#*1Xz(0lENxI?5<GJd8lrYE0lwbS`E6hcyOfVDnjWYG4Tnpo1;1(UFplEZv%S!M7MVkac<HQ_I#>32$rT;C}mvr1#r8U1TNS7ixU)^rlsyTN(^!>Erh}B=<729*TUS2<w=da@N$lB#`|7yMei7(SerUsIC+bQ1<JmUE!7UkV5v9(ZvmBICO4YyAbH0-qylNJq-3Pzd}B^I8wO|FH&^5Ne^-vK9!m+)nMrkc3r%uu$};0Daa%{qVD-krDQ?5lqDw@{C;VxLeJRl3sJ*IV?~#tLhKjN2CtIP-fquV|dWi4kR5HZFgdyePr81kKxE+G{zfPQ0ZBRQOq7j@Ul;&#iTzDJ19)HR{wLi2x2`*C<fbcpu(ebF}kO|)Wgp!D<Kq21ycPXAU^#kk!dKgXC&0RfmBPln|9jBC}kQ&x0tJAm}*c_?Wx4z|}6nf&;y(0Fm@p?TUD@DK58^QY{XT(tOahJtPbywvNwsL3t(tx!GPu@5d#|srw1FpyNHK2YXSr;jvt^YbWF~@neHO;;Vnp#J?)Ad|gx4_`g{B5KG%EcPhDcq_hBJ>PF1<JSonfEym;qQR#DDt_n07qs&BJl)F$|%U02fTcWsffPLQ0bYJ^4vlFX~Wn<&d%<=PMYCD9-<|=nP;CsQ@mU|78{%%Bgf`v+X!&@REoqyEH=2PE~Sy8Td=iZ1upjCP`im<CC*x&Hx<>I0SrfrW6m75bGNQa-cy*6vICuJmrA95i0|vVkBr6&M5K=2!?;zu#G2oT#|5R39b90NsXCI%1NYn~oGHgPR?+?|!->}Bz9@9rzOQa};nUsq!5t0H@G;+k!!)UVtTKC|VNh6(x}6{ioV`S~5knM&H3WC%S-+!1u?R6Tjid(T3uIhH4w*j`N-%=vLXHjSHq|Z>1KG>G+C10Ss1g)xQ9R4{FT};@pg2QX>KMq=fv7YmF+9oKuN!?UrZnCbfm&>ECC_}7ue%tEHRap!Ziv}M(vak=zrwCF<SH+r*Sv>d4eS|7jZ_!5cbk2$x``EgQ+SUjWGRLW1G$<Bx#k$K<?&GT$H3|{^09aKZ9-Z<9H%l|Y3UHEJ2wpk!a)AU{W95M+f?p=BoZjd*1K?rcqo-vWn<#E{C@siHT#RxY6=nwaOB4^m_+>eG)s*G!XIYJ8bu!!iAbz3Pz2mKNbM3I54S8rg=BiUBhfLAH50&yM{nQ(!D#sc%{ya$I%mm1|F;;QWS}8bd{i_m8+j#-D3{7oR_|6FIED$bIy^APl^$}BGQE>2g+UGci|<_r`HWc$mYo`RUD4hhimk=%<4)xXB&pey-%(^ocyN6RabB`#d$-Dx7aY6p`HiTR%~IBs&Y%!x`6gcu;rw1`DX~RNyR55I1h`!>)!INY;jz`mw#|3agH#0)nQB%Ceoen@u$>+Ms<`WbgF=2{HI#`bZ!6LQSG<-pV95$!7E<rp+-lKL1`T#4Pc2ZUEE9dMA~qJM*cngI_y`DRJI%gB%f^tL_rbO7F-#6o*ofWOi-EvH6w020c^i<n_?b2$eKQ-@wNcE)40$3vgdH^3&e$n!6R5aIXCC9?3l7yX56#e)lbQrm0${l~U^94ismmHMD=yK?PCes?hnHQIyJ(UnYU1LV?wuVfj5c~QjKJyVehcfXv|PaW-ig*R${-CLpsow4=|3&H7KMu)J~LE<2V*2OnqedfAwQe&Y}A86*PgbzL*J5_;tBXyf@oEcQ0*l0AYi07NcL6B<FG^|Bj~IyUX=#lrDrJMMUY!w9PzBuw8llt7fnjC%x<{UwsS%mEGbh2=A&a2+(tmUtE;S<3S^AW#8REFpzs@Zv5DlW&c5phxKdoYS;m^IRJAM7hIMFyjT$NL&>~OhF#VUECEqyR)t*}TocnB_JrDxUB$d#}WHZF@7LcsN@*#_;Ujo!kc%y-TG!8m>tZ5p{DABYWx|X?2z6jcv6dIoHjrR|px@$;!sFN6;S8Ox8-84EhdOlbCTd09uQWAxt--D;6weAAP4g=F08GbAwAVFN~OT8gW-M5D;482!mP!(ol{R2KTQDuE`EN6dD6J|AZ{&Hhqgb;~f6UWP3V1vj1$if$34P7grerkeF+<ib_gEF_Iw;Pq)c1KrB7TS{WC$7Afpeqc}(*K=!_XuW1t0q&OE^jx4v@43t9U4z9iU`dsn@jUL8l8OG7Qt;z{$xj>h@tUXbe*Ib$0Fb))6!M&Xf3T0QWULQWmkLB)szTD7EW(%hh~OxpO|ra6EY`>@UjeZH$mn;O@*5Jz~2zTZ>8R^<U60n0s;*j&e9|RnZoG6bovnA7;t!<q$}?~R2rein^)BxL-62+Pgw|BUUId%1jOsJbv9>a5Ih?^f(7N6oOGT((5K5~xa+3Cf(evF;Xn{sA;1xdMuDx`@mpsQOf744v!A~3rFWbIfl1Z59n`tkUvOAZf3B6i<c(M$Vi?d?d<NiW(|AjtrhNQ%CfAf|reCF^&;D~@s<=7xguCqitkPDD&hXNzSDyQ^fSqY&0h3e;0&=lRiqK+`6<P^?)R(|k?h0nZ9td@evR3?c@N5$1CaEd3BsWsg1QDL3Q#jMyIHjtz3pDk@OW%~(xMvYdL)7FVqRQGQYj)qr6cDF0*VNRYd4!p&*Lgsa>Q%wR_n$?yU&z7a&{GyQUZXA4z#ONaLPxni3qq{q_tfo{6Vd^tD4;~JL2AnitWOuwu5+}H<5+uba+>(^eM_N`9wY1#k~i6h<im(<tmn1w&ycb?kIhCpd{$QQ_yw`ig^&(Ve!=IVUX=Up*f>Is7qX`ZD_gDb?VbsjqoxYUnC+SxnmmKZ{i{v?sE5!lpgj@A9@a0Cqwa$CpDBgJ`a#?i#(6ve696hen*R|Yn4q{$Sf4*}ZOS^#A%MT@I#I^?vIGAryE6f+#c^Um*&4$amk%ZNz7H#<p1E*}KU($`dNfp~upB7L^h!5L3;|-Xx&ew-QHH(t<UqVO>8{2i6dc#qAx1KUn8@$DNV>|}DTOZM0o;cu9O`;n!$mH|_J30;pGk;NMLNq3njw4LNaXONSQX*CNxBxHvl9V2gP#yU#U};~VuU^ty26ik-@!;aR}GW2kQ#Utk2+CKdcQ_5lPFwMx;7GHm!Tl7Ki%!7u6>u37aYp3hYUw`3|lZ=NA$!WtjkE}Gtw(`X~Jjx2)9K3M*OG)BM*p(RC4sQCqIDRYbo19-(XXrLv2cfudbW)ht1_Ih#h^JlAMX$g|xRyOSEut8L9tC%T7r^nhDB&G?Qu4tHA>n58iJ7s`iT1l1)h%i)za=igNb`&Dl7Y5eyd-5q~yx(jvoCjrG}<!JB-(wIKl(++n3$mhx<5e6lHGv5f@AWIC8otFc8qgr!i1CBpck>x98(WX*2fRiT*gsFynzcq~Q$9pp&UnEIQhQ;){;%`cHjqdoIv1;?wOG+uBng29(_{kVSU?~vWtV{gb}CqribI!=$ztFHeW-zXLs^6+_^S20EzgXV3bj#izzryjDl^4@J6hMym2CPo51g7im%B767jjU+xj7^Y%jA`Po7)xxWMSq6#IrLcjt)c2JO=S4tTnKp^67E^?jO`af-lQIJ1U?jae#7fF@faGsU_0E@5-BJ1EF1Qm5#xDC6`TPJO4^ccX#f&B7)Ll8`ql{2w>uhlGhjrH#P^z<F(y_jLWUhP}ReqZ*30<xDC=WN+_PWB0=pBVuB1BdJ#5+VE(l1B?9ncBds}XMo3RJbHbb0(@R?f(ou=w^8+nPPJrl*#x@uy9zi{=`Rz7nH~2XL=0Xk<_l2#=aqa2~+q_flfRhEPcF5Z?9<<xtkuN+E{1Ouhvsllc@$l9?>Gliel|-J9^>@ltqPiVn5`Kar<lRnEO{>tSDP3eDxN>pAjYdx&+>+{|@1E+OZC0Vb&tS&NJm(xDXf*iKM)%=(-MPFzfxvPYDp4l7MuT#IaYpe!9@TP(QG;Pouvf)vCn*-acP){>#=ND6&7wfT1<v1o7@%b?pXhfx_T<2E<y56aP{jK43MIx81J{0KuaIEL{PE-3}ZG5W^Avb)m}@FoXG&Fj<FUw@_IZc=#cNmvTU&T{bB>YIPx?Z#b=%)l&HshY0VCn?!V1FZsAaWPR1Yy>!rDC}fz07eZ(NInrky<$@Ohx~1=a4)UHr}VUZ1h}9YdW|sZn#Nhlu#mpRkg<phFc+~93Xq9Z0v%=FQn=!+5Z61CB1nc%_Y<xYtf#~0Uud~f-<_}KpS`)lC`f9?h#TV)?{^m5%2fX07O6T&<h}Nx+1lK0+P`M|GS;#~>93@^e;vpr_ENQ?<VOgk=H3oW2hN->xhkp)S1z-Zpm+5BRy!m*H8(bc?xx1EPc`?EG@V3K_g}g}Q9sVo1VSYn7qCVc8CvN+_AM6_ZbtO%v9ACUZh!;5;~+)x|Irybc2<AI1=xk^>Ma=x5w}1n)eIb>a&M{lvjCs@e)HP;&)s-zjgra;Rjk~Kl~H~zn0erNOEU2)3>Kv@cykvsEet)N9b(rJKt#%S@0Hoo<KxzRH(0u`iCFB_nq7U!r7<9ya%eb1(Fbvfb*y8-a9neEEDmsk6*e>=erg~HAnG-pB~}K41OTqpFQ9dde*vNQl3^0TGZme$E#L-05LjIwC%Grkg>I--Wr-RH@`<ITLGyjv&heR1j_x&WB~S;tCT{7C2te|1U0O!a?I+BxJuNPll3H<bZiJI?)m#M#YHl-D)JC70{A=;Hy3xu##$?%jpc-+b@*%@c1>t#g*eL#x9N;jGO7~$Y06mU)syU@TFmpKtq9g4wqh0qCWU5S^wE?^s-!W+ZwqY;Yu_cF)(B3AZcBh~zffyN``CI_+4eyAaZINjs401=LdDd}>6+xs0!0dw>UHYvwQPX8`@ao@{Yi>c$o$81Qepv}jwdA9+!1Q=+Et<2=z$Bi#%S(kOwAGhbJKGh?1qe%_1a*9Jv3w^-gh)C@+2*Ty$;EG!tz?4NLZNjB+dutDCzZ=>JP{sY&53AO@9TQBAfBX%wo(%#NU@$FO=u{)x;U8&mpwLlV2AAeq}?NGN^2WVCtc_2Bw<&3qctFM=t_43i3<)Uu;}7o8+CpH4`m8QT*V4T9%jJd!6<Oue~h^ledR$9_lFvf68Ec6^nRbmd=ABfUp1#v^7N=sRAFsYotxyh?`NONI6##}8Cf0SQ<5e=y&%;zsVa|XuX3C9Xp6=0pH43E-#h)QqBJ|PTY_RSNNy*2azNXcaZF~k%YH16%J~Ggm{Iq$OBtmw-TeWZ>2+DhP&SMJEjjGE+PCToLid0}p<4c&#!f3i?}&f@!;}*o83@0A_`tVYeQC>|)cG_<KsX>8p^v263G=6Aft=-qyI^{Wjqjmf6EF$RRy`=0PVE5Zczo2<>OqhP2YGh`#_*?JK)E3=7SNvyG*!9^HK<|Y%p5kMOA}Qmqg>q@gZ_|xs@^;?ubp{|GtLFEwA%rU44QqFgo?UtzEHkUT%_yINnA~d8UG!dE^}D|B^c43gS?>)+fw2NA+kQ_Ws$fVp!CN*2bY)dqc1>RsJzUU9Ddr0@FpFm_VGdje_?3@c-={v7~#+hpw?UYk;_#Li%q-FV5(`Da5hP=CQ5O(!qpdXolmut!tcmUWE>=MfQl<GjRj(^L@=~0(}GQQwzqK;P9-Z=5@zG9Es~5MBCgNJ_uAkdkIdj<P@A*7_##sV%?H^E1?|A%GpNf}r$-;n?S8~PJ-CQIjs@L)0WXlH5Vd+Mxx0Rf&hOM&iSb+jTmRpXp;zo*a<JDacSO=~5bY0ol}nlFR|^^2pl?!7@2#2c#G3yR^j&NG@a`!uySV&Llcb9|ssCeyitXPhJeB%5Orh@*^He|664j6-^0#1E8q`#a!rsoHi*Zp6`!XlZ1f4IabEfM~-%AEaCa^39x?T^dm^Fc_(|%w;x^8-Uhqm`q#gL>8Cs=aUFB?Z3aDcLuG<K(>7Nxkz!KUNF^a7GZaa#iuyUR!c?)sm?Jj|ZVISY>*mNXW?Ug~8kbQNBp9ifciQ(HpaPz36PbWCOsMc5RDy!6<!;IePBBw>XZC1P7KgIFy96ZJ?b^lnD<(oMXLOuLjW$`L$)2cz@3Uhj9%KNNMtNOUTdre4w7cpT(7sckb_D>?I#p>F7Gw}t_P(;AVq<Lsz6`juThl#q=<WJrJE;&roTn|X9Lk83vULeQ6|hJ6MQkOTQ?rH(B8EaC7LrR26JoU4wWMh=9PeEuF(UfE%3J=aylHUMQSc%5#kr4S}J$IZy%_s|KEwzRClxCXqzO}4r~xf+_$|NfpCeMSoGJwWAsM-#{~{g0}+i}XQ}Xb`mQTTb2+z)}l^<Z7GpBi!?-!9m6sWRvD3mfDCH(+|tCs$cDT0PRtPoySGUwe!X%1uHTQw&W!Z&x8x?4ARr;kS6#E7?MO?(NT-Pi7>gwixL6=7%;nrFlKu(#R&|k6F`x>XDu%IFSz_EX35|i!yWn=FgBdm!jwAybqbO#dS77*GYERb05cxHpCmt9^hPH0$5lCpe4WZM>g-QdXW4@?1<{Zat^Aik`l1#npgPi29Gx7+a=^IL0^(33y7Jisi_)gd98KU>ZiwTf1z^g}>SGekqP(|PE*oO2cL+#9IWQN!0)`f61~QCM&){5(?akAXJUd;k_97a_@>Y)HpzgZ;>47Yz>pnP0@Ai2T2s={Hfsp>zm?%f4#U^Wv#k1tgR&=7O_5RamG6Eqc{QEpxKHL}P5?k_Kx6`Cp-Y~W>3#i7sQlhM=@QDl(BT#%JJ4!nFeFRwyn6SPRvgAf6D5;IJ5o0N*iT!ir95LM^mP9jSs0aSc@GXudmtoYG#Ymw5VewjL5y#;TAaNaNCh~Lf3?@d#(1<t@YMxP0WB-_XyrnDm1YT9>KFN_k?$8466Lx~nb}mnEY=aO?L*!lOhK&lLWk4Sb^mKhj_yZb(d}^aMs(YJ8L>mR_t*>~Wnski8sm=06{5(8!a}=Yj*;XXkq9sK5jjHTZQ7t7ifZvsfz`Q>1!f_T#AfNj&>~`I>O=a&kivrek2y{RrqJ;EAA(7E!eit~Yy2so}aj;ekAigo9R1&VDkJbP5l9U*+sUb0MP~TIHOF|m4|5iuBLsPdGRb0giSmi3m*X`G(+3<1u(NKT8NroUe28Rlw51t-ShY~|ck-==D%Um%!BiPdMQ{m9*q?#VuGBMJ6)e&N(n$VdZx{vp6qykd)*m~gA@GMC`ymCur$S3pYdXm{9&Shq(TWHmlF$rfErARN4mI6@M7k%a`KRd3?6R4>iuG7TrvvAStQL?%;8)uCPc2#$h-LHO^kuPervT=isBfH*VXbA)^Lo>sBh3Q*#*&v{nbZP}KM3UH~`M$i0^0jJQwVg3RAwnonF$ey<8YSZs7Dw$aT?U?2YmaY&&d4rJ6xl|(*9iO<wzH&x$^{F+N7<L<c~r%R4MZ!*lG+p=3XUFXlB?(QHXE)g87g_|jQ+c|&xWf)?CYUb8l(;w(92kuz%jb7frtoYuQ0YtK}}lVbQtW&IhYfV#HoQQ{MBmx-yX_aQ%a942%PblXrOKESSuL3;xF=Yv2xkdalNyg3bvvHojKZr_(mKt<K;)VHlp40>U8dMN_|<Ds9c(?UoWhEx=qf@W+`kn-3!gc=*6jfk~SuV`cAXi`-YK*Iq<`QwY!eM%~?TBsObii#)qofFWqx2Og8G3r;?;Yi#<9cUyp@@=5z^gP~<Z8?N<u1=q0KC_ckE)q=o|KUb!mW(5#Q_8DJCRGx=>9prJYFGK(pG61$x;RSx6X8E<_3q=NNc{1C{CJ?~pcc4lymm^fkJICopB-?e1YX64W^1ux;V65CN=2<M%6N#4n8J8>RDXCm^8`k+R*dJisTLjkgrPLeFfFIwk%x7X4uwBE>bhCVw`L6kosB6vfq$mDA6P5V|ax=LX=Loil1tSsEb;pG$iaJ9=#5EEOoSOQ_{mx!NJ%go1^z|$S5Iu~16^lj%xMnkM&_gI>z^o$sCuk$t{jyY0Rh5clog<0Iu-X@r&@%nT-E2gQqe%|^~asqySh|Bo$3E55)X<_G}%p7$LU122EQl__PS^+@8>bK<1k>@!$x=&EG$%~J6H;8k>&eUh$9DXpA^Tcb3Ywx|b(84DA?Gf$w#r;x|y*w$#pjT1y>!6k-A&KiA%F&8fEp=^GP1>F*oLu4L9M4LDZ0s26#v?s6Px;b`rvRow1GaQ_tW(C72;VqTbmgfEz`ClGOv${7YkYxW4sH>6gp%OVV(u1}6|mS$a2^ac!yEprT5Welvc&<b=@b+MdfJh09>u)dHbJT;3!*27Ldzl@9%1M(A1kt^-F0!~affR(@z>>NHa&NQA<=oChx+@1c;bW6WF~yeE|Y13=jqpgO6a67Y*^YsI|}f79=gJS7Av;~n>7vth&n&x+zoeeQ5k-kU4VXvf#5@;WCo$s#fxt;4o4CqW0yhAjNnWr$A?Ff#%neLBf(VHrUl@gQ4$oJ1weHu2JbDm(;PM7GdseC>_b*oBvbMjc4GFLP&}lx;eMD#p)C@bYDj@XF1JHI`(-Px^z^>|=aaoO9kuV!lLlGSaYtO)x)N*X=Q}`|18S|Zl*xh6fDUuTM5H_UqAFTB$2U<)xd!@LqiTd)y0fFg6*bMAJASG3@@mNFQO8y@#EDL!N9tf&2VX^ji6opntTNVjqVMO>X8=hA&!AU>aHi&k;1D4+`#^>~n#Rl&j^R^$)lGxL!6iFM)p(G1CQ99h1+8*IGv|-#5uf?vUmudlZ|$tWvcfo1Oy(=@3!sVzT&idi#j4i8kd+Ji0nVjeJ+Z{iiqkqV$KxT|XqB8rL!1RquCDsA@0HrCk8Q8$XXJzB6HTYOc6h+#5m9pE5$^g=9iCkWCTIvrG>lX~<qzG-Wz6(u2c(_+Rd#^pvyYx<rD&LbI3Uzevc(^6BOd0=qu<{NS0seB)7$tZ%l^8Ite`d5{GnT6sL;8<L@-zQ*Ki1vQwZkFB@3_FS*FmRKJ*e?%-;QTgOWGsY)&}cM)lUw1X+nGt5U{%`mB4041Ii7w-8Bji*W7}Ife0MILHo5lmnry$GO4Q@=s=_SrG>~ES^fJr{XoE9H@s8vDvz|B17A*DfYvAM=`kpDKZW4q6BhP|2VStbIZm?ZDyqz4KSK^pNJwXXi|9&a0##_R60)1yf?BbrO6Bk7B$S%aOB27V%}GH(<<Z*<53+D_`N{g;=zjd`OI44c#)(RfuAh);S;-$=dNk{llCvn6Bq#3+0#`!W1DZ1-<YEl=KZE~_lXkeX^k0MlJNLnP==FXD6HW)_&UxTbcHQ^GDZ{B!Xg@_ZQkN(H)Lqt9yG4+lcM1mgPqhq2rS?YREbWc{h9B;1Do%+=-tCn-p2WEc%=F5{6AS4A#51;RqM`*#B)6<Z2k-D28t4ir<Nq_$Jr)g-?<*O)2_F0lM~REJ{HJoGJSmI!eNG;Ggpphtm2=7nrlEhB$^E~Ov>CU0cg((RPgUPw+5KLq#Yx`JeHKMIKpGZv?bqvqTGl2;Q?)<pZ->N6Nj6u48)x{LpS^!LXJh|@+Y913GKgVcEt(;jzxdjg$Gr+Sbm@Lek?<h#BvTO^>c#^vCmU;og=|Scg{X_;C0OGa|Ail1cPmz6m`4<TN2n#k2k5>FpI(o4Sndp(W;+{4t?{b!)ib#X;s6VZajiJ7Eat6=`1K7Cy2;nOPXkCKdFVbdn6|rps^#hk$ov_%AcD;rv=t}Vv>qM@4HHLveGUM+6N7O1xUukXiW4ma78C_b@yN8{n~FUO~7kD%p59eed~1wmr}}2lOn1$<hXI(G^nM8oIOYq6Dat&-N%i-?iMoeM@pWAkho^tD-L$LN&R+qZ>3PnOj(R_xV*<X*O&z`zD}R-o&KFQVg#WyEJN*FHf<Dpxq`uJ^OwdoywXfL3)4vnIi_{mf*pg~+*y)51fT}zk|%pz)kiTl_{S<81t>|df~*A@LOA({qR?rmMVMk2<O7toqL*^`-<RQzAs|hKg(Wyi=cr8^_g};j7hteC3>;ob@ACcG<yPRML!G39TcF$o+HokEdD=9`CP2Os40HfOlw(j2GYYgZNh~UH?q$7+L=)zR@ZmJ>Zi&JG%yQs;5FfUWFg7BU-wPLYv}z+^%~-gbGJObT1%Ez%fb-=9R{~^&uQ%VegPxe9l?lh1trR?L!$E<Fnh{<mP^5lL>cH4btf;Le+RRcefa&j=b7FOBUfzP^d#W-?k<!K2gj8X_l|lY%ajgzatt}$O2qMiVjj5&;^d?^A!_~yx&`TVCSj2?OTLoUxE*j-(qVE~dB^kQU<T^Y{BhNugq!;uR1s;n+=Tp9DAxJdaeQqZah9ox$(I+d^e3i;7L}w5ZxZ2k1g@<tX5_<~Ppow5S>wu~;`q6nD5H=wBVB}pNZ4SHnDPNhFs;lfqT~Ujoe(NzMEsQva(9==nYhYEKIvBY^soi^)umqauFh;oGD-zAnhvJ+Mul7lyYaH$=DOcS!bxZz|i;mX(QYAY_2*D@;MNkF?lV?JtF46xX^*w~>;H{<fMI9u%5NZ?y478RA6p;2I_r<`CMAljhQs>29z9JQYjm#}Omciu>jKE>{+eF|f{}K79BskqQX#c6k&^CgN4Cy=wWmFuqwnFNs8G5guk;Ss5oa&S8ivaRGl3%QO1FL8SpH%7wRnik?QW+!4S^*;iL<H5mZEe%VJGtbyh+QyDZ3Oyoc}Gj2*sOEF>+tAn0j~k&QkWw7dLHS#p6R?#yf^Cq>+f#A|Ihb*-`Dgs^C;xUX39kLzt5Aej3kj#$|O?dX1A=lNPySjb?{!A!U1RmP6S{CrEX&EuO5mR;sxvlL!^K$A|honcsAOj90ClNxI_&mY}gs5f(`ld33+`!Ee^)XFb|NxV01dr(=$hMG?``6o0SJRFZp4gbSp>8Pi+~q(LYV~LQQHT(T+qp5`TXmW@39t9F9r^1ToY1r5Jg%Rw|s@>y<+XDJ;)RM2$+mne(`+=cebi+e?b)f6B&FX8=6zbk1+xdd2iNkMrjH%Q-;7zU02!b8b2Ob6P?vE3pUeE=!ijnCt51ZlZz?!<=I5-`$J7>s-bJNPO1#zV$q>zg|K3(1VOAL5&UYOi8gWKXdN+y*u-t8Iy0SCYMr{yi<}WU&!C&)uhdRLd1ZNow3Gdj4`*vctb$YAp<iZ<91*UBiogFp>8F1sWX`m$$yu%lbMsErtPir7-nSrNErL=jr#KEs`d5J6xn*pV0_3wqus6{ue9U;TlH4UXJF1l5k6!c;O<2;4v`eg5B$+>JiKl9HWBw$;bN=Y<~sIR5pimkMRJNb*&#KZmaT;860^k3lJ;ey6)48t9!Z}hSunNer<40x>Rf0mkH%g>2e*lf63~V03_xLGn?RnF&U)OB-)=>3*wP9$M_DbDW#!paW{+soOD~5<U$iSP-%fAdtmf%1<7>YKiv?CFkU$C)CqzOH04d;Oqse%Hq+lUZKyIl#c88?e>8qo%_OO_birz+{=;LH=wI7Q?4IMsUVF=7IxcAf5%YDar&wckC+GgSk|MyYoE0MQE&Ju+(b4YE$oX)G(w*6*_T9qtWpQ-bys38aWiH;fh#1CuX@6CV)jfp{U{dz5|Bw{iYB-nxBUpc3{)v}p<kq)li^hnlf$nYK<Gl5}~gN!-Xw{k6R<bvcw$jq}W^A4kJ&Xq$w-})Ji0o_{t^jVwFw47E=V?USxqxe2%g6f*<cdjw#T7S3k%XgWx&PFcWzw_P7VLNh>J<d~-K1*g7v;2D1R?mVkVg?5_7*VxN0lV2#lHQP43eNi8ow9Ult~rR0Ruv4bV0)&p)J|zDZ6(VtXq$;37P6~%rTOiy5EVEPPCcNJ->>FY-)ZaG{*zEp2FO+A-qpU`=wtTq&DmwA!;!dtwjQtF-@DZ@v_4LGNS>jDOdbv~g@<Ge5XoE@YnGf)6zX6h7j+!7w@5sJAP9nBskBQRG+&OAc&T8W@FRgdG@c<Ksc{UTg}E5)eqscrqd5NId?KTVpDN2;NAWz7P^OcV@+)WONd=xb9&&mvbfljiG#?*?AYr6sumCdpMDk`KC@>x*I=tu2CjzCA9+m?SHRPS1XLOgO<=jrs(-q1A$1wb)3lj8{6hSQqMHC2rkV-kd`va2T-dIZ{0TWfJx@{53BV)ioGWp=|zC+u&<0HfoC`>Ut<@Z3fLY=lkS@KyRD%c?gHlkEJb1B!bI;-B5k#*T9?W<km4d#2Z8Z%}l$34YNh#xZ5R&{9HsNvh8aqM3>PKe^Hrz{o<)k5MjzCUZ0-zB#CF|}9EmDbp<^Jea<2s7>N@_)RC?VRORJG=Um!}#NRTwK4)-AD0<DT)D6Tj}ae`}Z^ED}Ilw6K^9&enon%_D<SOZSCf3{kpM7?`E^9)n3mwp_reYNz&QOU9Gt>uns-|!DTl)mn0Q$KA!kBn#{&~Og~}xap_k(ZLQtZ_vOnc{c3IHr}q}pbJ{C5=PWg?mvhs%y4tdCac$J4tBa*c`CY|OdAqq&s7D5qF{b+adi3q|IxmWYL_3?U93~Fe(XgNQ&hIX0`N@f!m#53DE4s^QGQJ+?p1ok+!>hWwhqDE&S7R~Oes!s>_6mI|<0P3RF11Y}HQ2{RcUR%z7^`)M=`#NsZ(~2I{?D-J4nbjn$cBZJ_=${bHd<?$tzwfwfvM!{HE#{I^v+xNYg(*WfOgyHf~9f?R=E#zk9(GBpb!V7Vj^%y9up?ns$|5l%P9Ol+b+qECN)gT{X!&i)l2l!E@68#@>1O<_|t-3!M-hi;x`guIOOpr2<Kg$mdzq*o^_8PQOJ3W@g`-SZ(-rmV&TB@wA%ukMYH^O5`=@kOAfihLcQrLw2$cbZjPfoi%$cE8ybl3vJ{oO@7WIyB!NBSZBuEdxxOxNF*uL}3iC^0zsk2<s{`(iipDCE&ymJ+9Oufl?6%d&Vd=Qc#DohmbUd20j=MVk-&$)1^VM1Yw_4}hW!apcw$nqaKlZqr>O5NJK<MB1U~Rje9bw<u()_R$`#X`8Vm~rw*riFXn8=a1x2RRz(^yPuF_ABD<wTaupYPxnQ=Ik@ea^09mpb4`1C8Veqte8oS$?a&FQyOe*w`OUgDZ`5uEoZAINNffMS66UuW*I5;9EgqaK}Ba;A%B#?VWOEIr+(A!;YlySr0oJN5e=|*l|Dka~+O#kVSHzNZTy21lyu^5i$6BXpPOhre;85*6#9``2*AG+MC$vbFg?0?zK^ZjYg7G0v_zUa>PPD!Ow@2BJ`oqt)T^`r{;U}b=tj1bkVU?h1L-T8A&RYnjUgCog>oTqgSQ^V?A2C`E~Wv)~^$H*wR@!|C>_5vT)>s$<c@hAa-bBjxrcbNK@*mEiL5g;f$bd#$gdl%#(H!L8oqNxAVQTY$`r9(w-%XcfMQWwOherdRDmnxQhAFzA-;8PLH-3#i_z0zei_90B8syK@Z!pS)&!ECRV92!-Nfx;DAOZIv2qYC~&X=1eggODyR^E2{9v>kxdMM87W%@0xLR|PKU+hxB_@~)DGve!nhXRtlG$-)TL(89OWf0?~%<31VHfoy+MHy!MZ$i-5?|>HX2W{8QCvV6}iDXrQD#@i;<HW$xs{xPAA8{g-f#%wb?Jgt$9Ei6bOtQU}EnVD~|uqM`7aU*-bISpRuK$_Y`YutJT_RS82xhDJcBFj<NRt?qv*jvIZajG;=E)XCKTqg{oSeq{;m1jQ-7MJT~6pkCc&o>ybGKx0Ng_IBaFD8tNlig?cXOV=rxavE`7Q=J#sLkwO_+q)<pgL=xyEPT#4^aU3&?@^ZX6tG)7+U72(1ml=nr&SZ4vW;&<LCrOqf3*98dJS5*IPHA>7rOy29&kmVi7@7#_pgJ84yHx~*LX(7rLXD(O`1yF!KJtFOR8D14r?mtMrI|P(iqt~M8@tJL*h6nV)7|bPd;a>Gn#mfC2K8;cp*!W8?^3dlh%Yx{e1mS3-X<j<F2z)8jz}0VXwWcLrPAtbQg)<QE^MG`T<x%0+TPpcsuRpkPB<HYIRg483d67>xfCv8h=BzsA34GOA-O07nPRb8Eq|8Gvdmwef=N)gQzz0Z%Tm0~T^ikAn(DPZl~HaKI}`!ZNYdyt>9E5E9XC)K5ljGMdb0fjv@x-xnw~lx^`&H=3&kmACJ@ASYH!fV$I;{QaRfndqXa`i*>jFERr*|#+~naldCCsK4T91mdM0ia$m?`+56T^dRjee(J>nXr*?!#~&P38_**;IrLh@{X8~(N9+xYx@WhIV^Gh%^A;a!<*l;q20b73jm;T+k}PC!tN6HL(Hg&IG65QB#xj?e%J3<?$r2_)`Us}o8st7m(hj-!)sAGJ}gQhCZp9iQnUx1Tm>zfh$@>_gfnB_<^@G(EM1qqbCazEH(Eoj|5-5*^zkCe9r3I^r^`t?-1&#GyB9%TBSt<~1>l?vE#ha@pyaoDi2NKS9|juAxHv#8Dwn05n5cz-yyy4$5baq-5ENG{bN-DRB{dd3&!sJGIxNn*@_ZKmq2of;&S~%!fL6$Ikd-kKVa2p*HeJDJ_~<!6`p^YD|5;!bNQ~TJo-7I`?MtLG2!4VfO-+eXV`@bdEyX_}klQNn3}Jnu+How1zsHW8z}7qK2iox!CT;c~iQu{M_oST1eY4?E<f?1>8(@-CKOoQybH%O;Sr&x4gHz{p>0pM@j+9XSB%9TBJ8q7w@UnIyeoJElhNt?32%G1a;)grR-9+oLe5I?;eKYoB(xHBo!%d_FGM<5V%{fE!HbVz(A<8Uajx#uI)^$<?d`%kH=PH-u~ZvNgdAi-Fmmf+(z1PEkV+_la{<9Ni}pn#&_y}j=uIR=2ExBNvWjcsf(1Uts+N`6VBy0d6Ro@cKg_C3f(6!jj=iBl<iqAS39?yx%fFAW7Bs-&TG#317mPVv(_6WJO5AY^3IlD+HoCzN(0C!210sTTziMyR{FL&O;PD%97+hK=$UWI6~jfIe}`-JEZ~N*8vOAtm$Rk@lfuP{>`)A_ATb~_5jeq#nMdt%z5jK*l^Z$P>t~AhKmub#IlkFGmL*Bwsh2Aj^YCzsvvma1Y)0yQ&)9PEy`?H(6xnDp0w=JINCrg$dDbrH>?5B$%Z+5uFE9PK-skVmjBD2QP8-`~`lf1Eq)NoW11W@LB_W-S3b81Q#bW(^%wl!*Z?+#&=C(TM**97t>ARkw$%UPmx;Ism38jT$MgC*7=akwKzBUx17|$!^9PF(^Vbt>tx-*6dC=$lpMVGdB=GU=o?(Nd_d=OTc4xLiTIhyvN<0iQb4+{0&JMxfJywur_BX~ok5Zm$MY?R1xfDVp}i2xm!5>!Vvz?=hQmjN_!flNzmut1|uN0u_qi`glCqL;KzbKM+wjE$(&Kp#x4o=B8+bVU0_#^q>+j9I3G4p=4_K6s%ramYMI=BVv*X?Qjuwfzabg^T3?NK&ZHIfEv8_WmYTnJ(!H!BV{HMoDh;>|?H&d%IpKceztA^+ruSlTwd%_ob&)(Ke=Ru4@PVzetl3lxDGW+h&RL^@ZJ_x4KWwRWe(&m@93Cxo?!*)2Vau+{?zSY||dCeB5wwW25yV!wcI%A<DCCda#Rbkw`TfseYQB)_ZZDS9954+}<crvS}7=#MPDOhT@Rbef;+Lxi-ZXNioMRu~?!RN)xHm@ziwfFNL(?lsr?NGOr-j2L;sGq~;?VrH_H2wl_9Q7S(8az;SO-YvkaE#1TDGGJpkuU{(U?p1s8?a*-N_xe2EhGhr{%^EeO)mNr15hz)+A+MtJ2qE7_%Hf>w*qJ}C03t~tS2;kPhL`L}0z?{Yi8R)|~iT0~RV~0{{#^^x`rIb|T=%{fcV~UC^bctN95v=1?+5j&laF;;R2-2|w1h;DXreny(jZtKhB2RgEGAI<%GfWh}PDdn~Bb^H-+8gwg$bF80Kq^8cR7sSnS6__5djw%N^F%OLL}r;RV=+2&yq}c_6GkABSeG?(B+h7CS@4RpL6G~aY5j@o&ka`YW?rK;C3IvBGm$r2{#1HIM_rre3j1_+Sp|o^#iC#Ti{l}XNaBQ(BR>^aD3qCa!d%w6?sJGlnyW-q;j$a#1LL_#R3rfMx&~0XeQ!cABr3A~K=p}Ut=R+^91!&`%3s|5J;JI5mf0gBm<$3U*W<sVm=Ee{YDY8nT8~W5JVs;dT@?tta%ceu7$xLj!wfErkb-utE|QbdSqhkV7b&MD^w1);?e1m7u>x7-Yn_gEzf07DK(r7fin8>jMoB$x%B06XVkkl6_*FPkiy?Q%rfc4|?F2_Zbdl#)p@y+S&tBQh3Q;PkZ4{JOXXoe5Y_Xh{(lCqVmX(!bl^6G`pE%dS4JRk;qUq|kt1nX`lE?k8+gBf@T)UQ<(_ELz7rR(qkT^2Q_nT)7u>s~Ai_;3O_cOWT;Ofj^Sdc`v!2_ACG*`~$zXZwPLHf-W1$I>`oyp#LkY|j_+#~L=f<2-~q?TKmXx&z(jb+NUvnI_+jRP5ZHW2H2tJ_B=UzvP|TWZ@|nPp%7Lz8v=s2fk_ZN(a8<}8PXJ)P@n^w#LF(}{$vL&FFRwc&K1P~NFuxo<O(%x{OQt)6cd0t(%xmYh6H;rLD*$P{)rvYV)cH~KA`0U&??lRy9%8W2cC@{mj-lJ(&SG($_#N6^Eh040)%XpX`#(jcP@0s}KJ0x-Y;08B6ZgR~M7$?cz#6D^4*P29{vls?nR1k|zR2oVhVc0coZA!s*|UgiTt^BpHoSwd)$biOJ(1RxpaojX}W_rZ&ss@VIDlE_0P?b$vhi8f^!_mRWCx<^ThZ87JV$%G_nlnc*%QPF3VmK<gC-q776#h>`{PD+i>G_I{$O_Ec(bUTi{I7m2b0nH*4T9J;!`B}Rs7pBM+lHP%C(#T&xi@JDE>LH$8(pK&w`ckmc(}Hf!QmUas@{w`shhfG*EQ|-}i68KMEd<nV@qYq*AXfrz(8_AmI-!PTT^fjIKx`VJz=)@&p7P&NT5;`2ieSi!ldKCRTkOdDO@X7IHd@rgOh@4s7tK~MmaJtsGVPEU=SXhZ0S>2${?g=z6XBK9@8J6ZBO+b^cRD#kF{D+=A^T3uI;MS`1juVQn%x=x*Tn&&HM4%)xGm%-!eyqBXBgl=3a~9<Udcnd0V9&U1}sLT70N;Pn#yGjq0sP8Uh)t^yVfB1-tv`=w=OLE;GnTpaqD<XBsGi;TIgD`iYk4l5!KP+nyy|-bUzBR>>@?z`JtAfgow1Phe$#J<oILBhChxJez1?_-8%CqejP3P5%J2`E_VY#!J=g&zV!dK|0p0Fqs3%Pe^ZcDWe@lvHyjL_O~Gtd9mi$`y6W(Q6FKAtU<^RiXU15}_+(aq^S+y04P?=YSwu`!1?MejwE3z%v|9ko^GNU%Tmi*=<F9DB(D=yJQu9kh?U2h5oRdss16`e|#k8_VjZ=!ALh-(aX8!!33<pL+k7FKr(j<bkBEb~!eiLYgrZBwh=P8qSuJK^E*yq~I@*%g7rTYU*4wucq<GExCTnJ%ukPH9pxrPe14$jzqqd0YVI2C=iHkzo%;M=xN8v4)-U(B#fLgW18m14t*^q@0{TcZ}t1I*JlDKf$qUiA3H@{02E@=eER20y#<7j;OlKW^<2gx9^IybQO3zeXJ%w_$kDp8nStoyl+JNZY?3>uKS*KOmw5PND?l-v`VVAT;s)Jr2fO#I}VH-?K;Q*PexYo~xFE72b%@PAvL9zHRxbyg1e1SLu_m7anpj29r=a++5Q47&{E*Wek|$wC)j{r-w57$s5<i8hLB38s1>E{}=j^7L)uR%@cNjR1<HJYD)Bv-KCR)+6)x<;bn|lUgmH1A1<W0>mB^m;I$zBrlF!5OduBjJGiGWT_dKu*fsXIvz#eA{|gj>+M(WU;(iXM@&=trqtgfxZ@lh3lGRT~>d}g229{2OakE7lQ3sBM4n&uOK#K7<M@EGWc4ZrBuCoC)7s_3iUzjD)VrEVm3>6%yn$b|U*;*(*^>!S76<fq%$}ExkmBxx_<pq2Pz^<Sp%Pof+WV1}vUx744{=ZRZ<H7iv{)Os_gj3F1t?kX`MMY>35=Ur{T!td(frX<mB|djDlpz<ZuMBytM$3?c33Z{SJ!WCwoFTWmcYD|kO+Ywl6Ud4T^YprY!>?cB%jD;iD%xx-^A*TcVzW~99octRm967C%wh*gYhM09Hy(6xvZaM`ceXyAC&y7Fx>3deuaK<9sIIr)n0(^%P!<-}#DnVX=q6gR1Ty=hEN^_^kl(c*XScN#p;>xNOF?tK4~kxDr$j>r@Ch5Mq7WGiN+9Rjak>9d`iG4=LWA}_%=cg9M}xz;4$khH++YRue59{Ud4vWvui?(B3Yzyo<uuAwS5kNN!}RGv$%yE*Lg!U4Vo`Iulo7%01?mK{I%ujbSJeMP6Vz+6vCU+r5nZuFLbnn|9uPH~-Dh|@BFbo_mE1IJ$YN_Ms##oQ8awr&R`Qv{M&6tjOHxfZn=OQaU*`!QlVDxB<{sS_S^1;Vw@dSRf=V{bYl5WLhzgbq&Y?BZjkjiqmZs^%NX>8!-prU1<*R6Sy_guc7W@EAxV^yRejQbsnIEVMhVOcQwqF_MD;>@&73?0gl3rLiYM;8qs>Dssi+YP3uX}Fyb7;S?(ZjNEmF0WxbP?CuL|#aYTU}#}tB`I4LN=sb3iJm9Any$W`7=>Rl0`aNu0jX&I-j!n2f)qTcJJVLg{9$Ti*398IGgfmBxRc_TJru;2bTe8OrLo)$0%Ha7$MAJODOuu*LKtN3({{mW5)|i1575ZT}1VAx4)jv1D}(N+Y{bb=31PiVH#Y5?=}f}t`YO%y$1r0p_$T;k+V3kk;&WQ>t_!LhOFkZtBDhLn=B05*qO~Vtuqxp%Gf4)XNcz{<A47G3+_e@>>B7G#%et78PjZaACL5KwZ_ohW#t?FoSegf!(O?1<bG4pjK*4$W!s52Q9MXXIk6gGcm-_@`gQSu8bhV|M?)zF5Y9t^zs{TAQ>hrc;Jx>g*gN`b9k=zLlF<0VlfYs5+Xjovtt%A<RW|qL<pQlh?b^1GBCKs}{&Ltp%N~H(e{VRjCYs=yDnI}SuZ{l7?XNx`;+_6=K}2UH4_9O{cbY8WGPw@92WopyDO52NfJwJ}>j38V|CJD7D(1{*!{j^v*4^cnMjM8m;JZN#^}d%14=tr9Vr}I<Y|_Q%7Xwbh{#?+gQ7VSmFXVj+Z@m5v{PcPGH2GHkd+rjL&aJl#Nbmy9;U>U~vOwU47lrvZW(gR~Fr5JM?7{do9k7ln@`%5Q(o&#*W#W$T2)l3h<P0q#zY!=zgT(__oIIe>Y6SM@#j&@A%t+1iHf08GJdKPi%h38yp;jy3eOyVuevBz;h<zxho%1QFc`3nIcC&6A$s<eDKt^H5ozzhtKOb%X<63~wf2tfXpXE;FjS?aC8`FNVR_btHIDnx$Ux>k0?$TQ%9t<@zFnX%Y#~dD&i;om!)9~v5R5SvZ<`)DP6KE4^F~R$cQRQ?z5p*A7*_<CWtyHzneFSG=OY|_4vHJ&;U^PC;eJOH(9}6t^2jYwNi2PM&0=Z}p6uLSXemowq0l!Ihs@c)9bmfbw?2lULBT8?|Tnu9uQP1fyMF@i_1R{^{op@jL09mg}6vuI7#ClSC*Q*6(4%ifzN10lGJW81%1nWp%?o>fhAY0ih*5MtN)i#EhAs1li+WQ@pMQp%~^*HHyryr)|Ejg%KRXp|#jWMkUHiofTTtOZc&>tPe1NahTuK5ZS3$H^u7q`*xL8|xDwXIfvT06mV(<n%dD!^S!m<4%66RJTr|JwXNvueJM&g5xbuYj-P`c|406BuG-yuZ_B2LGvP?4eR~$%7z+7`9b0=0&(B@-Hwf9?1A7k5J5s@B4P2>8EH6PCsW8<Mgr}u5++MJt8iVX9AIik8T65^X|TEv26Twf-rPKQP2O#;>B>PMb9&#|DEp&mFN4h%x`u$rO0j}&G7*3wBqC!r3vub>-!~#olm#N)^lxZvR|s``jlHb(c?kY6cHhDCY)m!`jv(tf7SoQed)?!u7}ww-yx*8fEjh|sUfiUX^r;mvs#w*K+5sST>6tzXJ9njPG=8x{^&DV)1fNy1dWn)T{9`6VU;O02Z<-#VPHc*JB)Gc5TL0l#t`v216a-M4?F}87B<bOi`F+YE4T4IiwDbz+kbloW0`spNy)61UDc5{P&rmtR1Fe~Kdvf2-NvBRX94J@0q8*xG|d+(TB~sSEM-$TNlxgp_e~h=1#7u_`$+F6!)Y}+i9^WXdKuHyKDfWQwM5Caw2(^$Z=An=U|ms!GO-XHj_(>`sjK4ez-G2DdGtpVa-r`=hh0U6f|XyUzTD>|!~5{}tAd{yJ%FOxR?*N)laVCf+We)S1Du#eVt7h<$c{qWG~9?@bU1deoehu~VtiJm9N5Rfd<B8i$Da+r17z)UyICxS3(yvEC+YZX&$0LqtXuRB3>-=Kb}!r8CO!-`U5V#5YBoR&Wzrb|6?Z^Z=LU{ZT6wah!H(}4(I}SQFla9cy+n5HCqXnx?btB^&kG{92WqAR0-6lA3rYm+VdV;POa+pkB<j|~#Nyb^Se#w$23&;<pcQRlh}DrY>TxzY0B7!^dwWaAZQVO>?wsV}5gy>^Et<2BF-vkkltx2c^Kg#oHm_4`=0Hiuf<XTdH%u8he6fKa@RIztU%30SmGlt{Q<{r<KuLhj-E}a++4hi1GFj$26+#|D4UF&)sUvvt@19;lI&A}vfBdYj@F@+$;rA~-fgy4$35f=gN1tQU7J!)N_JOm4Nen(e3B(@y?*T}0MGggH;^EO^wfJ%;7siO1OBbCt1t8zgNpqWR_aivvjjC2hf@P|o+EXXRs}eE%G46Ogt-vQwOM9QJrP$9T&SJ15<Y`e^j6qx7dQ9pLaCo}7<9M~h=(m*G+uJi8X;Bxsj^;;EW18Mj5F>skD&6va2PqtK-`mPq=s~zex|Qbs{zra=Y+GB`iLx@^8SpnZ%sM7Sa0(hr%b-mF8+*c|xJs*aSAM~{`Gfa@nZ5Je^xjvV|JU@(j=bG*)L$k#tXf9UEhCxp;L4l`Xy}HYaHBWZZOd6gi;@D}f_L;;0pjeX=hjOdz*-1hBwDXG%nni%h|Zvx*C%{RTB3!w>yKVy$t9ho;K}iWyuS$NoD0pXBpe@gNS#B6zXC(zQvJP3?WVjJ>kPHcG7sHZ0%9?EI>EU+>mGJf3aM+PE^x(NP3=!@ujFr*AIu}24jnkUjCBy5TepXyUeICdL1!`(+%J~RixwN~JzamPJ84u*DBwN0kOHu|e5}Mp<uZA9qeM^E*s~$B<Eb|Y6;C>1iE~JP8?0k?`H`;fz~%gW*Ep#Ux#_+3LW@+7+J^RU5_LPwg8)`Fty0rZcs<Z!UG=vBx{#66fU@faqjsg;R{U+^*4v?za76?pw<$NHX>~4Dno@~m+3ii6b_=Lr!C}*A3*}&IXyG?KGyxCm?4GB<u}Wt5Cx6F|MD9olI&*sS&Bi=y2AXNb7@m8@6f@XIb8>R(E@lf&EQe_27#5lUM}arGW&6S|<I{#y%|69u3}LqC$?tJav@=6yR~_<=I?Ew(+|MUap(m(($Auj#3PUXXTtNc55;?$Bm$bYv5JXCgD+iiEaWz&V9h>>!tzbATq-9Gln>4sok1b?{-sE4w55rt!ur-<ClEh7#I{Qw`(_O<s2vv6R7=(j8PPDY71TawqmKL?({K4ePx{zh|2RUmQle%48!P%XO2Rr(O^LIU<c4X<>YoWCKf9)OB<yzaH`om13slMP+BL1+8V}j1Mq$`D;6oxrwjVv^NkNuIp%fh;8k*X6}0d2GcD*&=#>8>1ebpcw`k_icg<Q)|Nh%73oYayRofdnWOWSFW#=(+u*+BI@BQG8Sag}l*(oc1ILdemx|fw`{=fnYM#dQ(q=l?rz}xi{FCyas_lQj*;Tfv|g_y`eDdgDS_vx|vc;5d?~aAQ-B#^mE4^;Yu=H(IF!pxSFCZyeJ6}y;9kq&Or`aYv<E%b-`|LGrz;FsG|J8)XgV;neboixY8Q#D>!9%Xe&6JMHv;avQL7b3zhP?0|QEQMH_0k30w|Wp4V#CrvjfZZ!v{#zIYZcR_q-Dl}2SvA~!a+k5=OUUhW>p7PQ6jh8?b5Ce-wmwNK-3>aB++52IOKDg&6(`V&fU(}S6n?%x|-b^4TlutF9n9m%AYOq%N6^n#uwvHH*b43{8%98ZcBOG%3$jW$LkzME^Uj~q(D@w#@B{}enKQ~HT_LPNj=>p1%r`I-h<GPYU|?w9m@FJG&?Ms}bpVQFMaX}iAr4#LA@7aNd)bAz>Iq`t-FmF!(OeKvs?5%%cgT6hqdW*3oMBjI$>jt6pjqC$2NB|XX-#azrcd$(21aBliu9>mCquD=PaL$Je{YAd7lmNxpAkp&t&V@9GyQT|*39!jHck3X;lGrj%WODF;16r@rL8P!T9n%BlkHKH?Qs76A$7`F+`$A62)^UK>;v<gc#_-SNrEkA<mj?q#9<B6~mtsI_iUji)=h&8*R%>WVuw@mmI=Cg3|lfADY1D1o1%=^6v_Tjs|MM+5Y;Wve?@aQ)YItYn-31Do0X7STFynSf{=}Ai;{mgI)!SB1a5d<iDmyEiZ@X-q8q}!=xE-vmvhpKzY;ksevskhWCKEP1rj^>c&fMMJceYOA8sGV#piVHh)7kx}@eiD(QpU9-ktx`}rs{T6Y2;oHu7M`$K(5dnMAN+taU*8h?xV3kppx^+Plf;Qg6?Zf;i3w$)+ln<P#YcunTg4&RqRM@`+Pe&PNlV2O>iQ?OWorv*K9^Z#{J!^1F9MKc<63*t<)4(1pLr;%a?FqPcmT|qt%@FOPg^E9Tri>V+!@In@V@BR;TUjVg+$u7A}Db<0nmrdg$8pvX}N4V-k6VVbK4B*?)Y~jgzx2ki^_APq`#QuQ~QiH^No)CC*!C(*$9;BD1s@h+_-vfY;MrN(NF1%PIuJQo3r>Y5k1g)BF;x%q5X@wd0WpkOgF!!Cd-+6mCrmLL*Pn}T?{%GuX8Q+zU&WlzjvExL^^2SP@AyMhPOm$%$u1CEm*&9G*M4SS!Eu3+t1F0aod0;Bo)4U?%MmDF#npbX(oFleuf$z-nrXLrnA;~Fb4^x>H@2Kdev!tabjCI0rx=z;uR^#J5p`k*re)tBgqmZ(@>t$To7R6{dGCLEn&3|$ElL$#eTG!8T&Rt{#SHzWu(?o+K+tW-N~K$5CA87O&HY_7xH#t@C5VVv0y*e?dCT7b?sp(OnB!3@MD{#*n_DCI9jqg8*80lN<-$8PB4tkGI{Ko!Y%L?FV@W*U%NE{Z;N$q?eqs_BI&OQQ(||FJ-K{QPK7G<$+cP%4k<u?xT%~lUNtuxO_x84OG4qLYvQCaS@dR>DJ5(iKCd&iutAl>2mMlO@bsfh)^x;gSxqa*pQj%ya%vuzGa&`Bd@BG(x8fOftggY(_h>Gy2QtG^7jty*=F-x=tl~mok(R9Qt<{pRG|T%e>uNTT#kRf#MZ4aG+GE6IU#|JA6wptsgWgu3voq8~&3n%qylI(0p;QZCY&b`YOnYrdksiLH#~MnU@twj8g8RKX#eCJS$&*MGb8uNV=TY3QY>`O2UzBIf6%@@&w$|(I<0E5_lCEwR(RWlWhAc<RjlV5g*ZvFGUjC924gO?H{Mwd$LSq%(5ODNZbs(GwG{xEc`cL&7x~BS)=QYjaDe94={2Ij?@Y{oBbshBj9%#$QSn}&8T$%LS=ba4K#W_#6FR5@bWAbBp_e<E3sX|=zDAC+ZkQoU0WgA0l%z3xIsoi81*Ogw`FL?~GC7;(`%Tgq@j{q1Dtrh<f5!aW3#`;8N(kLNTRPU*+cfJ7IT=cSM&jNf>WN8c~VBhs;Rn2&=;j3I8R^;>&x`b0^^Ah>62La`S-osOd?=^sZd%MzecE+jK7q|sBqM8i<TCvYSB?5?%lb3isLRiuaIh41>n0E<X9VkXz5H(YE`Om{J*4#z+u_Qz93^h0zSBM!XFaa=V+;m)yy+IC;LNirYD#{V;WsOC&{}(=~4HzQf;Dspea!kTX2u94msEPnKE3+&g#a>q|g&j`g+QJEm)gL=SX3};7E7l2;Qh9jTw-5`vQZgGLdIACCPLo6>J{nF0@lMcU3bH{)0ni8C$47)?@aV<Ad@oV$=%fI>I!L1JI5$#EAA-UMd-toPP#k=akUXu3D51n$rJd*F_2#`jzj@%rsE3{s(i%e+8Z5D($Y+Y*dLivo$fU21{!d+EHLK^N^s}P`WeteTS^j1?sM}&O6Upq!;LL*OK|03zzCuz%uwXa`uP1s;Pv7XhI*JHy-)5jy+9S}ANXfHe>nXmQvDj)vJDlP)J(e9pNB&T5CdHjQ2;`f!47<5Q-{%C78nLS_H5N!)a5>~)<6*ZWJql&y*c>K_<O7#v>?r;|{I4yQ1Sf`3Y_CDUv`;QWmpT$=EP#y#?vy1IK}Yks&plaXjdK%_wveH<#F-?Y0*@+<nHT$GJz==CfIs(z>H?gIB(y~_&lk5vof)$S;`}?LU5o-3O>Jc6q*;kYHboRbdolbBQ!$=o-+%HJP>t?8lL>hGiNO(J!K7JaQe>O~TyvIwbkJZ}HoO*evSqOCqQvxKccWG5h)+ndeI;cV7-ia^KgJ176pLBPd{FS|*zTT88TgyIB!@QZMmpNfdn_%J(TwQNOkc3v^U+L94q`F}5WspHhQskzcpB8GMnJHNU_eOKTLy^fszFvVuUYhT01uuFhXO^KQ+{`DhJVWnY|F<xt(n49<!1osp(K~}CD&pLww*{DqV*$@uvsY3wF{q$1DzipAB*q?*_5RDfy=0&&Jd0ma9kK1Ym*Gbw(k4!IiQL8qC&P1)K=q%4SpDrj^b&D_eK&K_J$LnEU5+YjI2ouGTMz4S~^mF`T#2YA`9~`=$~J9;8MZh6MV6w2oulzeLGCTZmb2%d=MAwJ`tI<$mC&#09N^DPd%Q&7~>e~OE!DPyGQ+kkKUk^$))Ad+DUkHzn6kmbe~IfJM^H=2TG7C?^rj`{@2Q+9AB~Ka}9E>!`ydqx#W{6LVcPT+)XR;Tl5w56r^Qp^o+%B8b1W1lI4oRR~5SaB8-TQJ1I|wlSakSO4o0(d10~Q^1`)k)3J6`U<FE)j#CiMOL567l$Z#sR;Xw$%tu+<7x%&j{mPEnXc5F(#yO3C`MePfKY<|{%V15KLN0wLWwv}K)`AjbG#yivu%t8_CIP|pX{bC&5Rwu7)8!ALI&s3~9epKbb;yb%*Cjbf>m1mX5dc+*pLMt8VFs5Tl;y78P9|<g_hts0C+zyvJSuPNZxK%?9ZN}(Nx!dDpGx|xbwEW|@r)_r>ew#&@agdrLf8Infst*<rHd5kL|WI7R$z4)$o$IK*L~A{<H^?H<ZvdC@SEnVp|g+ZBG)6W<6i|?)qm_E#jzZ~qJCvA{N2R>hqPoI6`y~>e(C^=QLG@v(-(m6M%eybR_@f@u>8^-DF^SGnQXfUF`ANX5HTzK(uqiSPsMyj&w7euLD`JHey;CR)Bk4|+l7;gXEYkP<QfLE-7OZwtUC4*DMGQTE>N`&jU062$F0Kv9T!b$QBNXe_9PKF#C|#=nzw%*5@tXqOjqQaV0-1rHE^=R>Oqah*$@!vK{fv^;~+h~C(JY2-P3Lt<em{0$L+b@K;dV$nmtY}L+o*<3zm?@Mq*Vf>P+N-TliUvgpR(W<VH3Gr=Y0n@^gm3PzzjANMSI~zf^;aQF@>(>lIU`O}OcXqj{B;<Yits_Fjk>5014Y0cA1_vCR5F1tz|3bU!@3IhJU(g5FD@CZW?oSnN*(;CZojqnObH9I@G@PaxDxwo)hsK6y&FK#7>^|5QaV2NDcvzL^E})Uv&~HUOuumU7U}w8hBuX;Tb!xBAiXbZnl_o%T@>659IAe%z)kfMxxcjz&I03R%U;DZW&BCL%+5G1q^BRRyz$Lh;fmK<XELj!l~Vb|j}4NLM8d@!0puD14=9XeFrkbA7J*-mBKit8g4YC3W3Z=Vu1~W~J+|$w5fpnjfutgCbYMwdBFF=W2#i5p}zmcci6-LBiI*Z?P6!1w%WKb2Zl!x{bRUwd38m4|#DPp)qnFF@OkD5>3J8;u?*hr~gj$aY29t%Ms+#O~F9+%<Adv3&Pf}!G+xPd@f-S8u$WR641kwo)<T;X1qN0l`i$(S|;*<tBR_tU4ZvWqQ}3oC6mV}?B*UjVRW7+!erm&)992=A;}a3RCGpJxmW((uIU!nLKDOQOtu`jR8aD6UuKxqFAlgRnxQhR)TR=v@+gxOs>e%u5a^4~y1c+1($CUzmNal>yz*}dI1|Y4^iB|Z6?<=mwx{&HgC$mMou&89gcyc8)yC8nl|tIF#+SVpXXB8uD|?#VgELNnyCDwNOoNM00fdG+VSGFSE-0$VEg5dvpF>HOmMiJMY8}*4mhT^Dbw~30HO!x@RX3)i?f!e15mwR$0@)+Am;ow33=p|;5Fv}uF$!;-ZBb40oRX-LE`9XO5e+SL;9dYLAFn$I6#(Vk&z$$_=`$uDChlQW#q8iZ$qD``UDX7jE*xF>{W)u>Y3GN&RI+5?UC+DLx`JUU&+(3`Aq|S}Z?`HszbnK>dh52YNE*}a{AAGo<VO;Vn0WvnV;vAh39rGaJasxzrG1XwfjodCb_}kOQP-l>eyf!bDLX<~d#gs&!N+XxA}qAJk_#p1wY246OIi{~y1|)lI9wZHA5Ae@@gg%fNBuGU=@q@zSuT;la%7Ra)W*7Y%k?`ncDh$BRS&0(Q3+pWd(xh-Y}ku=we2yGCz22@W5B9^DLUamp>%-kvWx#qSP#~EG$$IX!^B1&uXfFFAd4k{|IC3boGo6A1fmH{RK4Mx2G4Zl|DlNpI{&@uaeG&&Ifv`tc<WTbJGl)PU>9fyiqC;18-!>Zfbd^}1Szl9GRYp_Zw?F79-`Ks!gm8()o|0{`CSG`2swkoOU@b_4k%@{FE{0s+UR9>m1I9o_eU?ELVdBN;7ZsY?Rs-i&+HY-jhYMv&rKV?GqU7?mkK+)Fq;InCJr=1UK%(DcM@N%GQ4KP?raHXh4m`U7>C{m-JGH^9Ygx1Pvl7>rl)5@`{GoP3nce2fdFH434n+v?eX|;I$aMRn><%(<_+Dm#(jT4!N+sYMjCN$A$RcEL86m>liZc?*bbWq$z*Isj%|T6{EgIGpb3XKh*Zmhd2)ssL*&KKt(F|5@rY%ULa)ZrJMeSh*B<hpb{jZ>5|;Awl=lH>V~y;ZlcT@A9$#VclyVeTcuFOtgIY4N3X4~O19chFHo>aK=>*t)kB1jb_;laRi|ZvJ_W_(-<Ds0e%-IdX*fdp?7~)2GdPzr%G=IA*K7Abv6B5HO8pV0^K8D<Ik&lbP<#ewgjky72{Ln(etESrK94ryy&3smutzkECza`n35Al?1HoX1kOpoF>z!K7h!6xtxsiozyUz?5dZRKfKzZ@^|n6rINhzyUIR}$zYeKnhc8S*W)3}6!MlmC`gXMjU$ivvXOeHmJDF=cXrn=NdRUb<B>rc%jVE*H8#=SU}H(7`>zB{w4?nxKGXy0P%IElwc{!#MT93t3HFPgklhomy^on6o-T!;0z|St+4MTaV(WhEeJ{<{?Q_HIQ*@J`dS@*hSpH=#;}j*~BQaaf)MS6ds&!@%oG@0yWJpjriuaTlY+&0)(85r&ZP&J}HS`KTNm_+SQxWg|Hv?Hgn$>PWc5|_p}WZ{T5RjajUUagvvkNpB@pw>+I+Uly_iLchwpn8$jzu2~+#kZMBUYM)%7t`>3|Sg1PbzYh`jXUx<uka7to0FNv`*H<b3O!?)>c{P_lY34XG3w}lQ*cIPzTv|KN7S7pja0<c#-lcjVitxqTOVg8Lrid}{7`C{<e&2E=lDdCIns~u$V4#|O0&V7I2wySUdIUd{D*r}y!;!w(W_2LC(#+H7UYTqulbfJH+7Hcgn`dXs9PU%UcPJ{`oxWZ2#U?6P68z8}S>Cts-JFLt&B~J<rZy3(-QW~A;#U5fX*DS~_SC?_5Ktq3;iH3!;n$yTttIQZpq^W5Qd`-eru<)?USg!?J4vw&cXyaW<Y>F1r3tCBWfv9k)Gi|rzx(PWBAQH4ZViDchZZy*F0pMgJO7wxvxHfdkv=%%I?zpM;AC1Ku<|pi~q|Mjb8MB#G-uCU(rX$x@_^tyMK%#|zZ3aVnR{nYSulZKPOW?B1+9Kw+HpR#tA2Nd`qni0V#brL(RhLfA)gyKJRx?cu&xgt^yNW{Xetb=2)7)R%X5j|ff+4F_gPv%DL%>_cvp-3@m`ZgaJq8<C&@~}By<)N0L9xfP$)j809W-p1EVX|7L)H*Vm|j=&7Eam8GQj4TyJdGlAv31UoUBak_se#wUsE;YX_hjrBN+e^Xa~KbobT#rKsp4(ppAtk6}G6JSnl<X!t81b@UT~{B0qwO2m2Ud?u)B7N`-{ZAxR8@dgSCo%mkCSDnp=U6B1u5fdqMP@f9&3PhJ&aDiEF?)-H0T`P7)_)Y9~pvs{i1TY6G-dCG%W?3~vw&iFI-F+jJwfOSAB+#)TJc0M-<!wB5{n;r-ipI?fflZe2V1eT|ylRFJ{n)DPbjdUaBW<S$4wgVX#brc;CH1siQ4&V$YqU^{Ga6Ow=2yC_JD?My@Nv7n|AjyqJz$1X~vG4&W!<0}sk=F+5$RE}2qJ{utgC^RjmwJ2KNwvXUkTR+pSdeFznt3%O6k?OAF%wPjxlfq1joKw3cJ@=^LDN?cF<B`OMV3fHA2^NC01Pkkt2ql$P5>kkwL?xO01JBByA?Mw-`(QygkpUz(nOSF@N!aQlh&M6+MCIuz~OA6L0x1<=MnWxI0t*qOR~i#c&LXkL`0_rj^6*(uv4KMO_~}6;2$Utu9n%OOa!ewHkP%FfgZVz#ck*lvt#DEx@|)ZtxEo;*@3svbx?!r$>VpxwyJVvtJ;=Jz_;9~SVZ1$pq0o^Pewjt3_(G7x-CsZ>pOLC=9-t6GyrT8Q)S^5JeI?-z*o<&t*Za8c4fzHs|(~8wQC9VRGKCzhB@C>^AHLE6Js@{-oC!Y-QYj`{>7@84w^Ib6Y4RGd<=Ik^_<{W5u*vY%LLlW@%il6bOSfg&eLyz?t{P&dp5bP6xze{s8{tuv{sLk&X>Aw))RG5Ay1hjrQ5Z~&H|VH*4U(t4dmz0M!~r=NGN)s6f*Qjud%w07F0H%d`!KG;1(62*CCW!)zF@;QM>>R$;E;fn%WV*xNio*oGI514~33B6DSOlll5U>lS~pwiu-h<O#f_f0vL-A(fL&!91z%Sg-(wLnJJ7hwQrn+hkJ%ZHdyG$^_@Ugo8E5n;PiDt#x)x#m<x)(Hf789tFy1L`k+5WE^{Iu;KXCSG=|s<;*#WxI%x<-ujk3k4dLyRYF_*=CL+qhzGy@vjGqZ#wFpy+R4y~?HQG083p8(0$h5F_KnUt9LT=}|0kq-w{3jtX*y`N8deuI>BQe=^qy~Gkn)o!d-L}k{v$jcha34b{ksvyZ|HMi6x;XKUhR>OD{)1Zt`!S@JS?0?*rs$@tPAO#ye(gxyLf@NV#$?PT+?q333=++MnW9ETFMBJW!0V!9>=_k`ueX_Ku;puV57+4~+B3#>EpQUJnP~YXb2fHv_&KXIBRlV)sPb#@SB8S1QdTPmI{d+PE5|kXkLW={hD0BaJCE_1yq}0Z!q<-B?esL*Rh}P7zXba>_O*Ww1iyz-IRZ>;l!Fz~rsc;m(XV}|K1g+|@8gzdUpXQHpI-K@Wwa}@WfQ9|MUZO%oXmPtLJHsR%XL@-E~$!WG$KSmG-&?QPKSY!O`{eu0ujwi>EBz#K4-&;9w{z^85e;cq|l#<W<@`l{)KeW%lz`~R*o-1+eH}RP<fX}PA;cnT=xbfHC2p5V{9S`_w<USWZ#}~`Q*MAry=2VcWPIW<DlwBOQb5ry=|IlcADt#LPeO8Wh3<i32D7o7ZVR1`qm)P6Wv2=BjfT!#}$e`f-xRIosX9?V|p@~EYZEC$4er`L7Mk>k9&OLF$>Q#hlm6p7&F4{*rP~-1MJDLF?0%wP#nu#Cm$qc@G{(EEL@^!xuxD~771rknWCg;l>}@89{P`s2mHx2ZR{DCe2P(_7&h}$JoQu%Z5@yVmU(UhPQPf$l(9yevgnJtx&c&ygrF#igkRk3hgS#n!p~B;8cSv`F2NEUZ0U6_gnDpVN$f@6n?1jZpf3!lnCTO!Q>}YC6Kg8CjuMk>rnCVSt5UjCf_&~oX+xTdeTe%2#0e<+-R_UvgmRv8v>$;F%Xb#`;i;Ssr1GIO$c+To;d^+9ZPL}sJW25c+*ut(U`BwbOAZj}zjFepv(X3<g0Qoaa;vPCg@d2Oib_<8d9Kdk;!UAOYZUowCLtvua6HBLn@>S}=;xrFItVZoylZtlllfZT0@4~bF1}?CcJlBh3WAqMcb$w26l|$n4T|<x<yM9TnpcTT+q#N9957q$5B@nVOby!oeJzms`U2g2To!(4;z~saw;-%iWiM1GJ@bGN^45`vAT6V^f0M!5hR*mS0N%DJ+l*#VvEV6a$MjNs<C$`;+wYEv?vDBlN9T@%|M93<-Mq1TzDj=y&O;a!Y^URHkTgPJgIuUK2M`$KwVW$QXdS4vue5s^cr^qV`RxRuw&!OO{AS!&c?+)zAJeJ#9=21Y(Ua9$J}UcEg=a&a4nz7s_2d<4NO658sv<J037hJk?K9K|H9k99=k#bXgre7b*i*4cz>Gb1XEQU+@*25k`X+i*oDc>Rmv17!pePH}u3Q{6ZG5qA-ZGFcHqR1eV8d^L!ky40$zES0+JKg1)=&P#>;RC0*%Ma5tW|7H{W-cWMK+TsX~k#2TM3v0{#2Pc-U(pCqJ`ldP(OV#tswax-xbDgIyfkE`E3hdH4*z%Mt(to0*Fmp*rX^_4B%wZ%guYsx3;{<=xPq4A7H@SK7^w#4`!|(>zd{!&LFS2B{sWYDNh$MgEavu=n4(UZkHE)o5H}{2WTi`92Qg15Cl{5N75)J+#)MuX3<=V^SV;>Yp!*RaXx4^Xq7Uy4o%#WT21p-B$^@c-Ns?L{~6^IJ=u7$zfy@25%#{G&zF*P6V6#A$}Du2q&f;w8<P*XILX}qyfKq|@#c9rp-%JVvgR3aA}Rd!3_6k-({%p;j~r2dST)a5_tal#%Ir{e5@y11htSjl?-`TYA&l1+E%y(ws^?oME2e`zrQ6(EIi}kw7a1wsF}+-{dPG#NZ7_?jSY54J;ra4oh0()dzA`LqH&?~|0!aH-tpkCpj!I@Aar1^Zv^iP)y72)?eJ3p2sf7ha^?};{NTtkO&|sF^Z$;^-UX8)r-6Sf}c561~2@`XPj=3x1zB|B4yfJ5#n6n>l8jhQ7xk$x9|8@5A0GI;5eT|`|DwS<vxx+PZ4oSFX4ijsPu@$h>re)}1*^=gc<n9;^#c_w$y3E&Vlc^ta_9#^eiMh#VZ!C8}@W)zMOgL>DF>*9L$k#?fY0K(q;7&5L5v-1bEG1$u4XLRVg%_z)`DysJnKV@y2X}az2?{P2FXVW3L-hi0Jk-=|iqb9qQ$1|b`k<(0XEVox%i#ut5k{IPXmu$$3|5sZYt05(!+DHgok~Nh*=00JXZB4eg*IdFIx`$wj5QaiWo>qLejckl+5g6-0aok3lQ}Pu6T9vHMDMDC8XNgbDkcMYmN|5nQX)j_?G3>Upok%b$uel+-zoNlx!E@YSia%@)9YUUDL-~t+cmqXpk;-C-%*{uWd5bbM4}+*$oC5ZL@YWX0on9SY|;w3ILB#Lk<+3qj$lgupwuWiE7RGFb^>|~d$t;q*s1;MU^i~k@$?(|X>*ikxG=SME2_2}wG~iX{dHulOeJ6p-}tYIP|pQHNM}6mNcs;-mw~X>|9Jqia+J-4(`YZ}VU#A6to2!`Stff!GYNC}OL`|<{d*3@$X;sj)(4T_2V@4w^I@Ocp>CgbJHn00SX)moZgAx=jMsmRnPW9vVzvA6-N3T1tF36=;esQA;x!-NbiiUVO$|V^?ho|a<7ekHHa{~#2&ARf{Hu_SzdL~xBJnbB-rs<ww)Ji*E)gp@UDW!#PlpyBA_~y_m+e1KhRT<pa}1WGe)wgm={jH$!3{d&)yNh}bgK^$oICbEM|C(2*<=o~Er!kJ!rV|ayH=T=I&rk+^hnXEt1?4!xyoCw9*gXzzUX6C*B=_=+3~w%u#$Z(uxkOI&;iluP4x+^7Ne<VkEPzG((Wc8lLWpTCYp${1MW;yTvK8~QB(Sowb`s!dfql;jVZKVW3851h--qOfI7En05@F4UB!ChBHfDD(f3diT<4rvAPa6&Iey#)N|VOB*uXo8DoRXl(e<jvR4{plIwPZ>Vp(N<qYyn1!AzPD4?a2qtFJ(@?G^f*k(|UURgkfQ3StMjgo4SlNw|=vxT>M*p@9ZaUx^HO<ya1Ej-|9wxs?9oP)v{GJzkT$L-EADfWjtNU^(fkn)r?oIlc?JL~zBSK#Uaw9_;@Ci^CP0hwz=YZ}&g(A_StA-TH1eOa1+{k%4(>f>-K4&ufj$;P*WRb0zc<sr4D!ONwjZ%3#?BzN&=C>^SVpo|PH4p>B_rQRj?)!m^~Rq#3k<64x&HS~5KiO%p1%sCr~|B-$w7a<YXwfT1*?;;hD+e$_&pQ?5KAoSAwgw4Wll4waW%=Lpgn!O^|vqsoOHjztSvSGq+Ji|;kna1^YI7=~J-tVTB-z8S%gGP;2Yy<}S~Rp+5Pag1YxTZ{Q(FfhmVDi+pI{|^AcA3FBg2&=uSQ~FiFL-lhgJ!!c$^X(y~HbU=%@(j*tMifw~cVtm&*6m6=8tOs<=a}Efm1JrvKnD3v0sFJ!&0u_#t!-R=Z}vY~5{Eilk%iP`?7b4cKAbgLwtRBq{W;$_^Dk1yK_F^?7Wi$(>{aETKPfoO`PELUFMV%5`akV%bhYW$PGzkq^48LO>!RZ1B0AX3_d%ANwz~qy*_I8It;esgRzQNsrJQPRT=Jd^+S3PvSZvVbxanV37)Gla)tsebJIBvk)ip?}j|M!I#hF7q9x&oIiro6Jm(^oQx}e1B+Iys=L4=W<upx@<+a9_zr~ajI!IA4lt3qz7-3E)xuMJa9*4rylfV@y<^dUeN)DT$#8U^{l`Ln?Vrq_Zl$|BVO%o7Er4i7v)>9pG!+l<j+4sU{V$S_0y15m~wO^F}$_;nT>!T6FMN_ql)NWD2D0SdD-md6u#@&OXoDUXL!C>uK)hEi_VKJz8<W6^h4?Syp7NT92s70HTrfSVDd3D2s%UTN!>`%zK63H`RWWh#<7ow@Vrh~^qA;o*3qa7#yuWhiD(aL@2}x5UO2OLveG9^wa8j8aI{@rH_sQldJ+29CrHCfOV5ib<^issBvO9wlfTT!HMp|LN`+8l)Ik)8~-8HNl03cv0eMc1Bg@j5%A<VVl{JsGcpvj;egT%+I?vmlt-(&AWg9ILkIQ(1EZfX;+y($?kaG0Of(TxRdIj9LlgI5#{JK0VtJ`1kWh9rJ&C?0~CM+5V|K-cT2Ig%Q|ZvJQL%_PhoD^zT%YR*ppNMHd<$?SRtQ}!1cix1PT7-&ex2a3=SFX1aMmTQ;RG#GYBbJtbIM$-=)M5WuJ__kaZyJ*Rz2pliA#pA@S4hwYFX%9fnuf!&7V4VrHlCcBqdGTtqQNCPxvt`8!T!&(RC%E#GYMH>VUHW&r^OBo$s4<VGdO_U!Ui(YnY75CProkGC$coLd(gC{M*0PtuF!I{aYu%c@|}e2Qd%j4!qbw<ChzHiQaaW)%#__1!cToiaFD=Pk`c{GRucT|VedNAx8}v!@vLnzJ1-A3yx(%xa<q&W|(r*}uu>QejLRYDNOg+j2)OQVv$ohOkPjj39+T&!D6uw+PZDw0^<~^JxI@uSo*Koc7p`gy>}~%5`{jDjdRe(qOhL&jyhNQg6H#me1ngVex-MB%Vk0gpSY)QABnz5A`l8sl5pwQYt|zN@_5_pT+`EC{lq&TOT(A1YsHIZwDs_Od(>DUXqd`=R=^53+Evl3!L04Qw`dh2kv$t^a%MGic9fmn3I{>8GQ?M;K$g&$QTM592^Og#&ZC}0o3SSgEH0{A`38c-LVYf#EI$vDL*||^jD>&IHV{tK-K>%60uX9M?kF{fdGw-fo}i<q~Th{SEK}37?19tFg{io^GQIUwzJQ-^fFJ{o^D3K%B63)i~d;-v3+A)H~JO{uL-~r@RevO6h%jIK!vwBW%W36S;`v~5O#LxQ;X<rDE0de8G<G9RYVM!XZjZslkej0k_y!a%E}@zV-ik?c0Cg7)3OI9RQ63UHcPfm3|Tpg2#5|g+*UdJiBta<drBXSB#d=2ai*kJ8H^zsItWGvOE{QK{HZyTaps0T!UuV>e@G;UIaV{UIo8!t?I0YaV7j9~dy)HvQo)smZcb7>F`EQ>$hhAPzp6U>J^Pw&;9LP+eMRt273NCV4a2oEdpksf9Pgi4`V?pFUKy?xhIF=4ZH546am9ResI)?kS?tlqVweiH*0dphnjxnRvnMuXGn){x9xm)1qOx06nrDIw$ef8ZKag3B{QG}BxTr$8s4$BC=8e*L;CziT(&jD2;C_&u+8()NQV;ZoX=B<=#iG8Ow<s=hOWuJRSi$=n8O71lWpS1ttwwzw6d>zpIUPabycF?Ie**k~jp(@%1)$8v6ocU+96cMmC=4RKQ=%>L>B-?Wl3($fYMMy*osh4Y+*<<t=U`=BQX-s)`N5rm@vsEPh3Fe#yr>vojq^wW4p1ZZf$N?W$%GYRPMz)KYmXkXFLTyl<SHD$LcF;ozgx@18%LCwNDY1>$N}6taQ04@j<2Mi7eN`3?mSFc@9Qaipbp$T%8?M?eaVOGoG$KXb;mNUeqtOqishHgIh5T<QOlAoUIhgQk={2WKzkQ<m>RRk+65Zd+=hrhZDfRpjU$3~eA~O@oEdxM4mX`%MTdIX44%=ya<7V~qy<2}brFH69129EDOsJD@zAsDF`2FtZ$nm0zICE81W;(M^mvvJZ#<exvVVHEtz;|lWkxI!rpF3XiG2Uuyx`moWV1edL{RSTbY>0{Ns3oHzEWE+Yl!LdaZX&+2s3+&vGM}N#GnpzIeSM?jP>aNBkzt`YP*N!pAqkO_<HrpR8*tc9$Hf$6xjsE$RKf}2WsW|)e60?kHTx~nlkM3t`8iOqsXZkMW+hH^<|U*aCeWacZif0Z1}|R-fp}sxP+K6ghg9No7K|c9vH;WoxCzd0X6;}A#6-s6_Ep|qeglPBoEgqTZ#x?_O3=heh@PxfGFG3T(5BCVs?X7BG8NgPbN?o@ggoqscg74{gxemyvA6R3lVdlKW+@5k!$r;<Od7ee@{O-`hH8|P_deEgoEBakLG;1$CeePde^TcGFk^f@Me|7cnK{fY}n-|+Hk^}__25*{Ie{O^xuzjsBqk$()WnjWZ;x^tO#f9?D2ahVo~{_J;y@Uh`Nj=Nt>1GMKaUtn1&@K<_EYmUKV(Xzl%X!CT8AY!}$YEhe4xSg;a*$7sc>i&|*%z=WwXm9yv+>{dXv-YM>3Azro$x1@4M+3hD@<c|}ri0Vd$e&kFdlxylP4H2ygB+4l~6)#2@}xN*cp=i~492lg6k4&w?f2E2(Gsq{4q!w9qU6aWVTG6ERf?aJ`Uehcl?kSEVjeE?%8O`eNBk=_@LFq4;6dRZqK)BdDe4PFS1Oohm_d<!MI`m9%82h3KOHXlPPsXo`12e$nI5SU3<{0H#kZ&*$GCHlCqKc5disZXIbTKO<F5;<m(lu5r2F(JaHFG#0bCnwoYH=HZ@Q`NE}ma)}wv-`&<KDYYjCBnFU(it{ixpe<hWvS@U1nd*08j!TFR2Mj?Q}SRg<@W-NG}Z=sZUHCH_S;G?ig#|8_fSO~8d4MiiZ;S|1B`(E`e-$5_nb*m+--{O4wEpZMAh=(CpTSv;40k3iP4_jjLEkZ`7U7vzWM6>7tWw;Ie&JPj}tl;2#vT7b(+t81&SSut_uD&BwPplMLdLnoa8q$Z&aQ($g!%6@j96h92y%<v|k~Tl_vsi&YV<O74NA`uknL%!WEis3|Ip+hPWXI%JEx<tRb1IsAlBQ+@tMx!a!v6)S`~`cb#_t6DW}Nj1j^V>Q)w`E9z2O(Vzj;FEc`xURJ_wsQ$d#J|8m>cE0IqYrU2Z=<h~ZfUL75jUiH=E>O&LKGls>$EHdx-gET1*$k}zy-hQ4WmdeMVxas1NL)u&->sS<y@sFlumQin6kN>m{%|HV9;={rbCj5$ArfMn?Zp)+a_L_7no6|3>W`f94>h7u+gM4OrU09J38)s3NRsJOa!1D_nvZ-g2})wPM!9jJ6&l76VAlfYgb~{NXrSFq0$`z0!FBw!Nb3>OI~zDO_W6~-P{cl{{U3p5$m;m=iO`<A%y&~a?^z9i^y1yfceSa~7IPOeAb|YpVJ3K=a!$5?y#GtvE($4hKLwf)MnsUDb*CGuxbk<SLlGRQs>bQt$I28F-b49NlSA5Dk!0jM;xFtDHUq@Kp|Ge9g1`MP8P+Tld4Q}B@xercc@N{et=|-Vv_S*7zd|tUCZPSb-~yOM(8Oq-YH1L{leyGqjWk(1(A0W#`Qtwsk&6vS(6|#`=55fN0#=kH8PgHR?1a9_<hqKzK0FVcOu&jI9ac1GGn$buAYqIi1}eCF2(WIs=F?BU%S}|d>F*|4CXjsn&Kx9KGKymN<#g(*LRRdibn3M99FI1sN&~lL=zQsx(}2Bk?3}4ZT|p&x`+GUQFP`BVM--K2IBF8)Xs8-iXkfZjsjVMaK~5+Zze|vHu&t6r53__^f%1uk)x2*u{zYh{{{)SMt)qaIRj;axrK)Nkox$M_!4CY*USjPEMq@5utwkeF-sr=Abz$Yr6H*1BB7BvHpj*?EV70Tv1Og~GYfrxa1}3=6yB*@)ptnlV-<LB+A52*_4FH`dC<>g|bb8?NA~O=(64ilF0Oqd+=g5JJ#G!UBxwAsbU4?Zy7;1bx7x68-`&!Bk4@iZ^lGdCCFt;us_5~a$JU3Fz@1|D29>ateJ-{%TY(p@lZEJZr2b_wYV^{Lcy3aESBL|3+wyHcnPvO1I;zY3rXx#WSDP0LdCD04J-s!5M@K&{2XjV4qN_2P!R<^G7Qg+szTliCLL8}i^SycR@Z&sBorLdZG`Cnmd1fot$6RlCmSSvmjo?s&oiwgA(aZW-jaWm1~Kgvt*K|t96b7s<=Yoipnc!NfDyAiuWr`0T7J=~1$4brbm=>~#YRHIQ%KP0*IxCzjzu(^H$<wqL$a>J?LfEKGvm&1RIWgT>NTke0^1+%Tb$l+(E$#Ra9u0kuJ3g&=@dqJ;wf(q_yuj%B!a|XK}-3E!wy5vIIHSf~uZ`N-E#Ot>X;b3;}$~uLZxX;%==LMdqz*N+7KYR4ImplsIBu!~e&k~Lz7Snoh^E((@ffHmJW^2@+WR1$s2FM0zDZ-u^06?nMP~tB5L&MAUmlQ<fWO9u4?|NRmbHq2tyPJp+Ij(rCOl5T8pDKZZ^hIKiGU~?{VVwiW>Mn&K;^#k;X$+8uUK>Z%c1Nd88OC?F7C-p@z7yG{pI(<6+oY0QB8tHzG~g<F%hZYj?QUqY!yZgmH|h~G1PC26ZzcUlSOMH<O3**trg1&8<s1S8>>&6bJR|%J+YPyT!4#n~7bgM<>P7m4IUzy!0~k(9$YSwbcmIs0DP!RTk#Mx|)dCtTdN71Fv`;W!*!;kbpPt}Gn<S-)Hwu~ee$7>jV{+$8al9mbbIT34_ZKL52U9^5Ll*6z;kj~=Q%3ozYLz(YuT7Pqvn@ex5d*T{kpm)N;%IsTa-iA@O<tz4D6y3e9wB%J(LoBM_EuP1XJ*?!wxUR0!PR&=soKnC?G88<yL^%;%TnAqmHq4TW^AE|0AA)Kz$uaZ|36;fJ;I>9h`?xw3fw>=R0iqN308Be8rN#Os?D`1gWz`*s!?(Nl85_67-np`enjIa5;2WRez{y+sO4-$bByH-2B<Hg@_7_Mx+7loA?coUB{@ArTa(~X;(F6@^XX*CZ;?V$@5sfsJBoBD)J*EdnQ*dScL$u3Bh!+qF@yc3{SXHCjK`h4bL+i28^;+pQ74cAV&3ge<E+L7r)Q;;uweGqb()lJcvH7i=hyzt<9E|cttd?}wfy59NvY>GX-rHyBo6}vriEB5Gb#C&c(g|Sr`r-BIKoNe6%1SNY+N*>HhDS9&a$Ypqs%3*#UfBpBA%tiT$ZcoiT}-e^d{cGG1=BQW3p$+iVmD(^fHdwoEc{rnuAIIvaIRYDpf>?_Fg#bdl`aTy8Lfj(}r;K-Rnw@I~NpXukwY^YS>iZ)7eWt_GivUtda-upY9X2&!JCB7s6EE<Uy%;W_1G;pwF*>3N`OvciVxYaR4NJhXJNmj7vBq!w7O_xT@)>5xhy!Rfl)~)oKftCjBIVUPO_ol4Ty^5yJ)KMR?vhmL}_MPW}|Ze+{keC$3%+>H-v6441Fv<&<4zz4Fbk74C)YCy}tz)^S|&Jxydk#Gq+#bkaZ$=~!YziKoR8b0oJtYuvso2b7-)Nqjbhv=UbFQscg>oU$4eue`E|t(A%~X5XcRad0%L9h<srklZWa_wCM$fPul@t*P|s)Q(z{%>y2jPAIE6mwQzzi5L`o$-?JZ3-Jmv$+z;AJsAZ3#OtOp_|7zngIGNG9e|L;(mrd8FRCeFHOLziT`wyaPer2T&f^onLuTzE9|f1Cdyq~w-l4_d{fV{>)E+oV{80r}oQSU#0fc%?+SEw#osRgLAb-0riRNgUGJ%%QV@;t6;-?A;v~0#-xOftfVh7hh9~vIC{Fs+bO{QiyxrZ*~#Qp)~YU~&V=65(mlkv9vsf0jf))OqK`@8zWtcL_oo|k?TAwW0r>5bX}oVvS|=lia@)p?ylcd(;(*>{u<5}8%?o$SQcvgATluI{w$lY&eWV%+R9*w@V!+iw%Gv<c3LheOPv7Iz--kg0rzZ2ZWVxjI;NQeK_?o?@?vnL+x#9>UOWNKzM+alh5M2dQH#uO4<E86m7XO}Ny=&V_g{v?d*eb4Mn6haHCX3uEH%{zkYGVNEXqYSiVUrcdMCLe6>Y#f^7-nY+63&I?+=WnPgeO^QFk8^RCbo<tBCJG-j<k2gb_19ni5D$<z4aHO|;SE^94lbn)3`>tQlQvK>2Gl5|@oMe<qC5sG>WgOVWmqIKCqfyLD#O~I^Hc|URCC1&_Ubm`C6i~n{cbb2rOjeh&?GNJrtUfnA@Teae8975zK13ybiZhWLJb+O!p;7^5ZUCNEV;EFCT78M907E-96{C_MiP6u=S;D=>y5w1-TQ{m>))HuaQ4U^b^QYnkf?Az!`r$F2i2U<`H6cR+0YUgqROS6Z+7*cN4VP}5!==T~6Py?4g8i)Oy5+|)w>8wl4FA}RwH5Q9#L=cy8~vejlt!p(ev3x2ie1mNnyjWc(bS+1ub!sctY*wPdk-hZx+_G^rW9o2RyME;wN0+6nD?B=Si8azj!Dt6F2MmgXzvupCHyJt_X3$?0;hqZ^$3nyWn!WXMM>Y~cI6k^SQoo4pYt<dE2H2~NXuUgwhqI11LTREUu%1nWrI+@%#a@bgR4@QCl$=}@BqoaQ7|z;{m!8ws?LbJ>N#02P+#&WokVLpbptnk2mcWIm^PHs^|Co<UivCBKF8ln3AX6nq|Ud=fS^`4SSW21F>ine8La`OIq0Wzbh2M1eGp#c?a9Dgj*7jUYQ{mPJmmNAZs@#!n>e~xtjk;Q=1k4C=u`L<YMw}HhbJ5Vi6i3Y4_E7bdu-&`Yu%U<%_1M#AziYfgd{|I_LfnTrI><h&9E9ic=4i#7(8n4MR#EcrJFyv2W|>+_-($yuM@p<?0b#5C8gkSBDw6NeO~iHyc@UpF!;E+vbhD<yCt$yw(<eO!w1*nwc3bfK`HStI)}b?zDN^Y6KnY;XC5<@c!>wmPXF5$THJ^atvW=iYYcLN8@>|^fCbumK)ot-s;+1)8Pw^#^=q%|Gh5{ewc70-lCq|?y9x(WGRVPt(P9PbGz5@R2Ta9fRVxVlr>u5fG_Sl`h4*ej-{?$Mx#dZ+?^>tWjNwzuski0?S7i?it)FqUzKb3m46QaPU0tSj28U4V)zSE?zX<k9^pH*mg|(3ALd#!e)#fQbAEDR|@q6XxDv;$LtA?JSWrh=EZF`9Z;fw46m~x4@zIztCMbB*$t=vljjsPZEc7;Z3c2wq5pD^gBYq}qfk`9cfc1*iT9V`_DtLNegi$+|du+BV|CN(G@2>Nlgma>|%MIf5zk}moNIt+x9Oh6b##PgxM)LCebat5}-F$>S|Jx6XP8WtuI)do6CznVYCp!++#+W&hRsE_H-B_bh;wWF%gBbA=eRraTW9P1lmsevIL`+TnK2-?*@VA<A#hQ1gg{j!+SBbO<S4ml8qiZ*$^;zDb~n(8QNW2flU4jQFfobj)v#0uiR&h?Uk{dLAnRRJ5*1WEA`NQCCqvT~9Hwt}tNzR#mvSrZjU=BO^Ff%E}vjXJq~E_@qR_9F**$1wna*AScO;bTo0Uw^2eQL%G`+nwd#(5w(Xb(Xj;&Iv(u6wpW*1^4pBE9GBnnglG>H#n6dwoX#dfFerMkoxiW8x>Tevw`l$d|y+c7?Ma6&HGW}uVMHdK|Tk#4LTaE{t)0vjf9UbdZvo8uSmc>@77;`uLDPM2aj{QYp5ka<-)a*6PVM@U}qA16TpF(b3jjH6Td+9l{!6EkOMq3cHDPtcPH+Zuzmv+rlE94Nio&(_rcs@ktrR@Xk6lZp)VB)#bbD@f9^D=VF=bQDno8%=(m@-nuG_ut?n3HkgJdLi11&z@s^SF0nYhq&{h?k11!qL=SC4CkfY^nmDmI;x7TSj(}eLUM!QYzQl6}|VpiaRnX#I%?#c76EK9m*Ws`IQWxTLBL0mlws$f-&EFcIVJWK6u<yBk;(wd-_<l_Es*mH39dA<jBfv?pul1>(&me`1!043^oOSqUp*W<w&#3nTa?e!~r&D4?ZXm8Ty=8w>((nD?79!m#bD_B^w2~zd%C_?c&?(r@k4J^&pVh3?<u}J0l5OHXozD0;L2H?{DSD+(Vvta)Fw7ceagF&KSmJFt(CPZEF)j6<R@yd?dWwFx}=Gh7?URF<Bg$gsn-1LQ_H3E29DX=x+7UTMd1ByG#RH8`CcC}oA7foLnw<yu5)mLP+V4OMS+^Y*440qV~E?&SrSvhu}BT>n})W`gb0}oL}DrPFEz=to7tZb5#t`IAgOG}NARk&EVamnCFIsC1jo{F3yEj8;G7!EoACc4Mxo*c6pC_`?odob{{&@AF&#KUG}&b#!$<cOV^|JCihe0z1?Be4CUf0Pm=HW(-4hKz^fidW@FVSZ4UIk{g=5l|sZtPe0HBsl})7d{_=xqy56sr+Be(8LzV4^1ssi9t);)-PjaJrnQnqt;ozIFN7y>h)lZZ+r)T+Tg6b*GHDpOyh1w?8k0)br<qUP1{jtadyo<@0im|K@N*~aSrlPfoF4$r){VIgiEjlOUE=mN=!XuWS;>-O&_IsQ2=o+)Gz1uW`axD-g!~O6(&SxfJpu5k(XRidl4GOK3*vl8UAq(8ngiux0Skr8pbLE7<0UV&W}zhsjHVVr|`8}x0NF?DOo26x4TQq8Vfi%L8Hl30|AT~!*Mu*cDYp$*(?S^gIF%rsF&`UKb8Wa$Sjc*-?ycYGYja2vU_>~o!0)0;=(JjvW0mN$34h(HW+FddcNatcim*gD`RfyGikD7ysf&C<Lo&-9I1VsJFC>mJ?~{Qf<G6CI|_~Q-0Q`<NV>beJOiA>^|V#b$54iGbQIO#B;&%YcsNmomjo+>Ao*7kxQQ&gNNg7~8ZN6AbXD&j9WA;BW-4S998ul{mZvNRJIk8<8%(g28(<gSU&w4RfVA4)*wK;Dr^0?xtCzc^Ow#y^_5+BBg1BAszjj-s$@Xt>L(am-8-zk{iWh(L5>Ko+Z>mu=>~QxI{a1UGcmZ&{1^jLyC9XuWxQvcV=GV_L7O4pnXecEisH-s<WU*M+b}+M&JAFh|2LR^NboOGRifhF>I;O?fAC@-^KPCM@v*C0F794}H5>;Y{XFVEn-RXfW3|;gsxTp?dBV4EaGtwYIX7hm1dL7;%`bx+}wtY+ouLNF0*)rnijC4U3SxWC|vnhPU)B!f=G;`bYl_ZM3{ZvW^bfp3R_8Ls!K=K{zBVs+j7U;imD^wrI=lA;{Mk3r`1Ckx~F5iA=-JmC~I0gFRWQqyFiZIj1OEGQVpxYU<KN23i3^K+Xp15p|SPLd-{3FZa%R-(50-dOv5cvi3Gd^pY;*=vXxG|)|wO0Qi%q8~oL45ziC=J)2EW40NikM$BNX{X!X2{p5Eh86<dt1sq2+cp;6?hGvx);U`9^-r<gfQL6PS}UQ|8qeloOXKV!?L;S6{-1s_;Si~c{g9OX*GnA7Uqr~2cLY%c7zze{22~ck4X;`fL9=AsO6y(xSkVJ6N<Zjs9xbuh{&@8W3Z97rOtKwzE@t6So&<+BtN}|f1q^euw`yV=wME;109$qm|_ERhvFc3Rtp>1-axH)A-RpNZEBg>UiJjvBiKoqjS2Q62r=yX2&|)^$MArj--{&KN#3VtI>(O!XlJ4V8+iQ37X%S?&1s0Ccf(ZpEP@zO>l8nP-;j%N7m|Vr{ooNN5e0YzbSUD9KTP+0;7X+&hE{_d6&O*&+LB(63F}@?Gq(~GBHLI<R<$AkahLv&8sN_4vMmEiz|tj6w3w7GNQ&KT0Cjv9gAY7mm4=1XVnK;Jp({)0>1BTLxYkGRYx@xXO8m5&2=*cLZpz7YA+Vr9Y8eaBKcuygygwqO*8_c_=ke*UxF-V1y7o*jRFB2;@2*9n#3L}p1j*Lc4_V`WqkXB<q|8?{$P4t<Rg<J*&<W@hr=;!861m?Eb+B5t;9GyvVU$y=aK_Um4oXSZ<oC?ZyMnmehIgoik$n3*xtM4E$!`FFzjU_Dl1EDs;0P)r_d`u@2CTD$SHhbqMA`}~DAWT5G!hm*Y&jdC6b#TorRN>Lo58K@WoME5@+5)&GaLz%W`D6FBQ_A#;S94Ihl(l=WpMc^39AlIbwCHY{OU}Q`|yLgMu?F235#L9i!ps?Oa6glot+#$lHgA2+vp*&-Hap#Byd)J&MlB(0NMFy*2R^pAj@B;PihM4yrhsy=$l@!eM<$!5{ZQnr(>iAIRGNs$|IH<ACa;)dXsy5ECDmjPvvzhg(ub01#|W;HH&J|FwD*|q3qr>5_vD3c<Ny1KiW)^EKY50PB*N5IguI=X5AAswoXF3Xki|&E4|?9)nuq8jSff#ZL=daOt~875qy&<+XLX+ebOym2p1O<txVMm94KVpaPT_vK1uHOnxSKqB+FoJrGRWIK`?EA4*L$CoB0QHzDZ!!^H>CQ(!b-gX}k%+9|_h90KEs5qkcgjJH0}%S<kzn63CPZKr+%RDcQ!#N@NyOOKdTC4v<HMsJH~<lleN8k5$)m{+6xIQE4L6bz0R#5H<6iPXdIprstcFUsUUvdYVJG#|6C>w51G{YkX0A*pfTzXEZLDe$z5}d~?ZjJWbY;faA+9mmrv274mi6N!(6cCrR&Y@t~`we)Bk^Qw;}%v>R3c;0)Pe9*$eWnYw)vfz2Q0CM;p)bW*F`zD}AQFigkSWe}Fzv`>Xy$?ab$DxmXXDY|`hL<W>AX@6&jS+=pd{S*D-f;X<4VDdy}>8hmFg&ClM1l`hj*G+r%4dNOD`1WExb`~vY3gywT7dT&Wk{6(1%u0vM<kTCJMUk3V|2)l%$SS}!1fl(KX3Jw7=~eD8d$n#d-7Pl-dN#6^WRK32P5>w@hEd@5Idg_Rx8z2su7KxjABubL?l$<8TnbiP1$0)-yx$|MYU%hYayEbIPUmd=sUH;oM0_AB3~K!jUTKeJ3}p3q6zcOQKLihcK!%$10Eg=u;%b+C!P|Q{(*T*cQ4|mx%(%i|n=kxLuTOc%LTMO3(r`F!fR{iQgD*iv)_#7vHwS9GH&2x=z5s;Z@``b-bWFRC1h80;Da1^l@-NqMog37z<YHPC?E3cWa~lhHVA0O*$6@+zt1qva!TCJ72Vk5fNquJvezTSO5&F{6r>X;*!GCoj{Hvk;=Y@#Z=c)8*oy3G%^D-8}%&bf&qu%_E3=E<&+){~<r=sL-pi8QiZGHT~P)6cy^kstz{n*_Q(DA)<As8p6Oxo&6;IF#qq`RVNOJ$=%f{FtO#-Mfy2v!`f-{T@99f}aAF6aURYWDB6i08Mq*A|%?W9n(j#UE~)d|JzNuP9Q)TwEUhU^@ow{H3V8C}Re9ZU5(jO2DiuIFX74aMa>2NJqHEVD=$)4`>aX$lxlY!OpTIc{z|*Z1HtljGNcsESGH#6>8=K>CuNqO1Q-Z<NeOr$d3|1ESt_m_@BKBJcD_%9Kt@F87XtxWV6Q3N!EbtCuD%Np-~SB|G*6(jh1zDbTo#c7*5+QF5tqP9sp<&%;I5FHT+1+-6RGIli6Ogc4!05(SdD}VXiaO{mT|mp6;T?#}Woo2C=j&3Wsy3ZzSUOlzs^q?ZD!RHHfH5Y;EhI`kRdlgKtd#ne@w~!8t`3l#%}!lTk8250*|J?XrSORIK1BbRt;DBR&*nhzcEbajJLKzS<=S>IEs@EQi&5jUKK|5qXfj%GsH-A7-utp|uR$IjRe^Gm8`d2;d?8yIi~9&f|DP_D53#hX<mA@LoI=)P(TZLJ4;I;dhN88nbLz&zK);`pNZ1isKC7IlY+{!9Ya_Qb@{yxQ#F9@&Gh5Fgkk2Z4ft*{cQ7EX5K)Sz=7sHa3*g%|8;G5X4tC+L(IzpM*gGoOxo$Yt<MW3NU-hsyqs=_M!AePbOa8g%)a44)<6d+@!0jVHGFch7h*4P{KZ1K67oh08=*OD(d!iqDk2uOD3j2;IXdy9f*9AlC10p!|F-mnDGZsfg@y*j79&MFd$7;&VTuSMMx#5xK<JURMN_$c8k*huYQ@Lq!eCtNH!>o*-+{S5pc08M9A^HpFvEC-RtWd{%Lc$Sc9G`t&wz!wthW*0b&^H9q3YcC4pH?qePh#>m^B&W@OV1_pZ{3EPdVYUF2Y2;3PN-TyN9~wTLixF>aNwZ+JRZ#aqz4^WiZNkm|oYiNOFMqWrNZ~<+$5F_ZA4PL?G}yg?ng5I!UwJurUC`2=%YAK?2asV#8mING3ss(^cx9H22MA20CXExsWbNfJn{OKB>GpIjqL=a5xJYsRnKL{a4?}ujAO~;3djx5KGKdZH;yD@_eFNuC<%)9UA${NjA%~S1v5>HBiJQk<k<&U2VZ(LoVOP{*opiNcXEyXfS7lz+gfkLMVwk38hIpN#_$%NAvjIsAcW7vP|~P$0CRcYCo9Q9*?e*^D|LiDu$g47v9ImmuQwH^yQ?-!&L)~N%MuEpNzhMvR`Xei0A+80Y+0m$S1>=@6sg=4F*ap1B5?t2$Um7DBE68H6E7JXzi7+*Ko}t$g}^ohC(RMa@aFIxRoJcU|>M`Nk5h@moQVD#%COgZDa@NE~{SuDZ?pdy<w(+zz+*^^MK0t!2zf1R-d=gIvz#JRLW9D`J;LpbUP(eYH#1FKUAMGUNsX$2dFwkk4@oOo>f%l&sM(lZ#ms2q7@O+$EFw$t6{Tso5sJVD5??M7zEFL_4F}VXCGEqJF!MqjPsLd&sbd<PpyITrK8d)<VIT9V+DETb17f#+8c!fOti#bjV*Y#eTg35B9q1;2%L*XGT|Fj?Ubfn&6x`dacmP`oVsXJ@sL?JfPDXszw+E%2QKJcT{<of4j2Xd-2PSYiJ5QG#A*U+qGgh_UHYP6-^&G9@j!WMGf*?Axnab+K!dBm?72awMDs5P*PbGzimTh17c!dPhdZ5T;Bb#(4MoHYzyew*Ctu^+XfTMakWk6S3|UoP=3&)r;t_tiKN|M&?JMwZI($jdGa)FtEda^M)x$y(qpux9@<Qs?Vdw;gH77v`$sx3q)qllEyo#C;=^_Uo*OxUnjWO~vCx@xjKuuIDaej~{qaxnosxm*t6nNBvGu=NkU2ux<d&bmC%Rh3n(BW6ZbCbpcl2$GIfY&DKv5Qj#_x;&A#Mj#xjq{_EN(VInx<-EKm#Z*2==xHvEBg|m)&JLHf&}8&v=A*sEzxpBYi-?gPy3~{B@jthKKzSta6Zk~1$kSfu5GfGHLYR1O||?O&@?LYF_8%dL|o=@)#Cw<_<^vwPZGST4B5u8eSBZ}EuMSjw)m3c=feleF0$^u5n#{YlG5YP&npRt?oiAn(}&`P!VHSTK@iNoN8AYK*?|_<6IR*^C~xFVtH|$&*^9AZLPAoZfFRewZpSPCWo(h?*NA4<T@8yuA{`S}=6>#y6OML3tVn9%8kue;q3ETOKg<zVhnjtu3DGf{2+WGQtLDAr*Sm`eHOyYkj|Sbf(S<GnYzH(&+#rgm`#)UH6{REW*7so7-uDBR4>fU0*KZxGPs@9Gnk<HZl2axKq*NlB_@dx=fgSZdnD>QhCNJ1?RE`Ax=W0g~R0v_L8MB<muJuMXjg6*99@yWV$B#u}hCkf|+UxbzLr$+p>Dnxs=k7Dza?U!-zE~oQzFw&@Ml(}Q=^^k@CKKuT0)@rA0~{74MA>Vjo~1$f*2+c-OH4cA437)+@6qFW^%9wAmr~P(0D~?B5PFKe(HXz?Y0FC8fMs4Xut%wk80oPp_s+7{4tYT7u8G2JI_1tznWM8eYin%$y{R0T7m1Vs1~G?agx5rRT|V3`gya|YiKNY3tS{pz^_}4nE7pPK->sG{djzSHZZvhWAsff|K7_l53j6i&-a(W;;}*|Rs;Z9%Ck^i<b%Rcm!5pPglCVC`{Pu#0?BBKvsNb%ZFcdwokCqt<vu!bTqpZtHkEr6#WU8m%Hz187^HK1filD62E%<jM+YDxOa`YC^d)u%uSB0uTBH|Rt3ln^SZD0dUW>2QAh8fjf62y!`U=nTW%`$#47aEbw1P<euLk5dDhJ$2hI1Er*7#_)#4YHChyM&le^=Cy}opx2Oe$$e$t_3Q5WTzwkL{0b`N$u0qTThIEeaflz6A^V-`&ESf1&cO<iKY5xzEJEThf_xoJ|#NXzBvb1oTt`Fg}0VdLx@SSC#d0y2XJU(vjEm$cSzm@B-6*O1DLR^8ZKDzI5b{C^!}<B4d~Iuy-)gcS)DQBCUU77Kh9qKGl>5fS?>`CkTEyj5s)o!B$;yZA)5R$y8f=oe?^s#3x|80rx~`zIp++7U#yYY_=pvcIiy~EWh(T*G^LcU8mc{FW-A*(qCn^HjP=#wUe`K2@i64r;rcbQXFG;v4GYHW-E<CDaVwD~Woxb~-W#)A6Li2a_6H)s@gnqoDf>^G!{d~xm^V{M0DR#VDJFxbk%IDGPvgbPJ4KGY+AVzwTi&>+ATSt4T=U8%gYC(8GsOHdKkHgr`MFaKN-jgxglE^Y%2N3mbQH+KQ1Hi}#oqTaaGu2L?@<;r@t?o2)l0ZxIIgo{n~nMV^N_!eGG7@jI>$9pl8$XH-ZCxU=%fqs^1<gXq4pDnMB=4QF?$_j3;DCx)vSS;y=1;1#y8ZM&E;5|>|h%OYocmN1Mkrsm%FVXv#->rNfh{#ewr`9&@%8cPk=6-CqFLWuW*+pY&*d|yv1&gU&zW2bK_x*M3d$brI%W9p?GWlcl*mP+9X{yB;~>8gBaJSV_KW9I|MVJSPw|)?pr~ztZtjeyZ!eOR$Vz?9bfi$2Ddb+TuXvN9Qy-<z{98$bjWx11Au;)F>QY1Hgy-j7jrkESHXn6wf}shgrJ!Kcmpv~jtqRbm<1mmgCA%HyZunK!O3kTq&%DrDK5CA{-US7HMhIw=PbDWtsWRC=}CRDphN~~pu7RHI0H$z+8cqhUF~l!$AbCyR<_v6RJdOCr7Camm2qNJiYYxnu#6b%7n5s>1zPJ<Yvw!CV)A_$y$26UMlKoIYs&$!MdLgGEB+%DqHii;s)F3p$-4_B_fg99oM)tH6bbl;S)156CD}*r({<wj_$o^@Q1KFeVm*}w?dx0C6>J*TsGL`n?&<C^g*AZQVuaP}CV`5<9<m}53lz_Y<DUp>+^`8Hq0N{AZPcZnmsR7H@Oz)KXgc(B*?EUKmk*pyuK|6=aYI+~9CzruOY39<xkOu4PuffVG29AyN#R#*0NHB(<jCUoKfnUm`ity9S`#%uo__$TRhqD$`GgN<rin_HK|r_Py&BS%UMHQryu84kalvZe8yTaki>>)>;(1IwI$dI%jl2!;nDj8-0*0p?i}-J6a;fw76Z<M}-ndvV3`AFy1CUk@v_T+~+$Cx=_Qv|S+Q{#gF=n*IG236zs8b8E_y@k+)rd6bMnsLgR1sL;ChR))H{y&?fPW)=4Tx^FyiUXul-kQ(Q5s=1mn?iH2JKJjMI4d?5q8LOuLb|v8Vw~NMmMueYgJd-$>s^c7ee`)Mv4qMF!!~zn2+Vx0zOjT=ByQ(Z0PFf@th>7zhtO#a1U!C{Dxu(TYm7-=?0Rz7_ffBj#QuZRtpUQPm7m)Iw%L11xT(_oYV#)l5}OY3Q}=Wa?yK}$b!eV?g!uf^Oz)zJ@-r-4yu=0etZSI8cMl4L`%^2U$4!=X4H3~iS^{49jU(0TQn`=fEM_}a%(!DHJ#hG)V5VY6ciqsmC_sNYxjk)$S=`;DoyxH@octDCC?fyC6<7vs4$dNVjoRVNRUSo$<yM`kXC{gIM~N@j6H}{B#A0pu*`UhaVc0-V<@IO<hyL?=Bn@-Q0>-F3k*6(!D|epYH7Gg0(kZ#p&1r<f8M5&zzgN+e~PM2$i<$9VrJ546qK;3t8{S_GDKO0V*&>7vL4_y7VvJU&ylmW8jj48S_Q8u|8Y^!K-pRvy6$|x9j3xnbG^Ag!LRsiDa?b0-C*|DIrild>S9vN)LId2^kk%_wL%l2qO}<b8AlAgQak;G_Uk&au{%(<s@icZ)!aXemBs2Q7FgPw)ii<&ATnmC)@XnvMMPCv;<%a<yula*s!uH!!rp>9mQ~(sE>Y}^kCA|MK^5l&AZr@B9bV0O_54E5ebISzOu2S8M_s<<GAx{Dc&lGmv{^sxbC4MvBW<x+g}705U6aZHA?%KJ?+R@i!|^@r%W&PYS&FFEZXh+yU{oY}1+zC1s<Z8_`EFsjFF7%^p>I)%e(2b#au>(vxHVcpU<!XgfRh^p@I!Op$oSbjD_vm`GnU<PUEXPWD{+H^1J}vBPY*D`i`6KIPVRfKy7I%~iTsuJjpPl^!{|JgGAn5h=!lTV5E+>0LI(C6BrnRedD`S)rAXlEMzLjwEz8o3mR++dPCOVfLbXga56{?1a)Mn{!U?>z6E2QCeSJ-P`mRrU0kk&X<1Ah1heEC#Ik1#E_aj5#-osrFx*@kqr8{M}v~W_k>eyk6h=GokD2R-0gI^|xdNca`{d~;fbz8*rwl(i4h^!B&ku>PyGsA+!LV+tEYx`EL8xH9y_F199h`1+Is^J})<1q33L)q^rK=~rgYxlt9@vJ+TjJ#Y(!B-?$tifycZKR(LS7MYdv4`18rq*xUS9Y+b9LEwIshepE59~vQ{rFv~K0OSjNL-&SCPfvoMCX!0d&h^z@M&zV3Y<Xfy&Ou!0+D{FpVsEEaV<ZB9yqDLz^ZYX9AYjK0HJoLi-sY-fy6nBgKy2S7BM!$j1-{nO!2i*m+QjZ=*9oG>n^ZbBquWPYEg5q%&k(b8Gr<!`K6dA2f!;(k7N8|+z{)Du7yKPzj(3t<0H}MUc{ek!7|mSNYmCLmMS%Wm4eYRPy^NQh;Np|!?Pk*o@iM=u!4wwWt1=G^k{dhnrVa8qBe<iBigY<q!);=_&2aAioA7x^V_8kG<9t&REqq<Q?p4-A4jfZo!9;-u->k?A2hiA1%Z7CdQn<V<Q4NIcBJO_6xT)ui!N>PbT{BpBjgI^i5AM4NYEVef+_`1Yrsq*#ljVeuqF^7s{aa_;6tT6q{1-Dva2Bj`g?k=Dk}Rfx`MT02ryC~vn*qzIbBm`wD{`EgCS18!F@b%;B2551hqRzKsnROEE428Fjhc{>=xe-wz+gS+H<{08Pn6F(^T<CmY6o1yZeqyZ8p;aEAPHcAY%(qy>0E7yI>P9&=#_!duVe$l*m?IV_J6m=6**MLIPpg73GCAh!m5Cx8Mb*+qiHp97g9z8qkctA+GBswTr{pi;(!*UI!Z##4yuuK7*kIO7~uN%M6`l7`iB1prcywT-ZcnEJ*c0`wYqb5#P9b06$A(^veInxY)YdDiIz#Wx!CxWOhz?G4+KKiMHJDW*!)OuF2(ml8$90{NX#+uhG&d%p8VKGNL1TrI8h|4`BER^E6VnOLO5``&;S+<%u~-!{s2;bQizHixOTIPk9yDVe3mDaI{qPxnx@t4kTp&;7;cR;Kj)lTPnI;6m2nQ20M8o_8ah6z<GnSCEIwLe^boBVVrf95I-wR8sKhJ-SCm`ParS1HpVBG|C0Wmb%aRG%kQjj$MS6TVYoDSq0al%WMOoU7qJOPH9_n;YA@6<CiWt^umKdu{;$R>@!@ifqo0`ndW7&=2wtI|iD2wgSkB5kk7bZ7+uqPzc@@fScUIuDLp+9uNLEN#VE6&1vGMWK0R-9ySqD^;I8xLR!U=6;q+soa!1D{rK?)H|=bZ3-R`|vuyjaJ;BHfq>uQdiW%{xgw7CkxII4YX5V}OLT7(T1RCd1ss<UDx=QkklWMlHgjv`<sRlB0#@DNlxU($f)F7PgU^3pQAyoY8&*mjVM+;#GBu#_DCWlK6cB;thG+Cey{DeeOzPn1=xM6&(dJ;>1~kWxUh6gDvNl=cB5rxYZe|#1;tWElSgVk1To1XWqLO#(64C-rO+5cDyH3f95#26_7H5*9`x;%$*H^Le?04i%Z$y>^v6k-SL=EiYpNh6<68NGF&3qmqQnODa6mAg`aBj%BOsY8P}+Tf|YV9!e8NU$O^EVW701|1DFg}8w@@V;gvo|MvT-~CZJt_GnUz$|4Ew0gW<O_xQWZBm0)97@9jW-d3Uo9l4`LD-=mG(-@OqwRS|NG(8|03`Li?vdCZg44?|;0Xn2*QnXUmnfc%ok1AVaW6eC86!R+-W-nHn~7slvt#Ufiz9wj0$;7ul?0{^;%OF&5j9svM56*2QYK*Ytw;3UAqzV|+G%4{rQyDAr@WiG!F<X?vMc<S!<Zb}-)665PIgWKrV`HfCs<%-n_6kR1-9}jE|7<{dn#SBrrFG<Eko+ABuKjN(Qt$U2Du?;l}_GqalBm#!?RK<~kH_Iy*&>~QKO{A8!S=B!<O4t))bOZMFtG9e|L!=qPi$q16nH6bYAK`X}3_{n47rjT6@|IxL_(yj>xXVHnTH1Q;=uK&!ouI<y#xdzpeia6$+)l{aKFWkA=Q*L;e_4|UevXN+X!M07W6NX6<c7HUPGUavLC1AQpwdeq$}u;zf8tGUlBmDC?5TEC-HxDi2pd4ctgetKtSTq!148sDY5NLWl=|A@e@-wfYmn&AG0d-dB^31u^H;1F`pB;*efD~cB1zYrUbaO~<4w3<FqjTPo6(~kq93*IB+Y=NKQsoJP^d>up8)6G9{eN6Gp^_YxeY<LJVmvsvHaFw034<atl-oT2^}C!%$6py7saDg6mc2cyMUA$k+RB1dQJw*0I*+QhO)vI*#Xf^(|%+UuiwM4zLC_?W`u?X;WZu=Q{m4f!r+6%`rv_aLzpr}tO;9cr^Zn-)`-KDXyvT+am0-Qyju~y)@lrepkS!y4aIaOc0j+qO^-3kR`9w<NWer42u}om*DjnQ@$<WA0M5C~4_9(kLk=9r*;ca23O2X$_=}KoGrB@T3W0Rkb>|y?$8)fpb;jWvI0X+(WOtDL3!s-EC&weyGqI{mJoSbN$u4Ch<IlilkN{<5Il}`-dr6YzE`buno_Hng>qQ5c3lJSbO6pNxvY922!vxVGjbDc%6NB*KZyMq2x&cmo{@W1sh>1r!W(WWLt)Rx1&LzWH3$Oy=2pM3x!KP&Ux|)Um;;dZ(jEcFNK`MC&Xb+%4npV)toQ_cuoZ)lT`>s?J$O4^tjZiO0puFsbI)iaYGPcP<BOolynE9CzjyJp!M-pKh`P_5$33U+tNJ4Y8irU}MKLH3nxC6cqfH`tTCA$EZ7sVV%%6)O*-7aE}8+Pb-uj%fMO=5iL+JKW-LdA!L?`a5=L!1>}FCYaN6j?e$%ZpH>tY`Az2~20L#$#8gq<0~$6m<mdFEa=5P@SW<Q|o#0CyqDZC<#<a2$)?-L(M@6gHq+J)-|uOafEq;i^hc*f1DXZE&Su}d&#$vQiH)4^Q+=^KA(gH(Tx{-u&4ta^Y#8iB0d-TA%tBomp@#(zIe!gnb`g@COA8e@FGkeC8Dyv`i{B^NyGBg3Zy{uGs?eMb21d>=#WREr!qUv-{3n8t`Z{D-~d?rd&^o!v7lHQ?L>$^ER?mNcc>lB54Ix*9a#f`54rm&qN%c}@w@7bc$gL!soo%BvDwGeITrO1=M;yt%3r`h6vBr?WCO^pzGVlOJEJ<}j2i?{k>jh-<jMnrRGx+Z$etPd9(|OqQ-DeSD$5uNk@!_9cy3$4-u!3B(Hg6zTOT}i@iodwbbQOe#;Q`~tg6A)0Weh*A@kCWi0hkW{Od7oRs>Wfu{Y3IiHx<Y#s~a<ge<aa-q6>s1|aBf&^R*@17bz^pQ{+ze!0L3JeR`B22-7z6u<r}FH5MIzl*Xh(G+#t(|ou8H3}%?(pIPA*NjuB3Dnbfz}U17eC=V9CC89TZ+i&wJh?s}_<XGnK!$Z_q_VExmw1YNLkxrL(hK|y2m6#AG&o6r@##W1@9UU@x!H?hVaYtvX70wWhgn^ar9bq<rRAdLHVPU%2)`+7F#JToU`;$~8P@W!_)-{vhHQxqpQe=(<rXqbakA)4onhKO$NGNv>rrs;l3=h?{5tB+O*FIwS1=OOiXqNz7w%U^$t)0i&BEZoOfkYHJ|dS?u$=LGn1LHG`VJl^8oP%|1c`*3aM~`pgtNdqwPoH1kjaLs88CIqFovONiu$imuENG){TGJ{zt1W-wz^g3jSvE?6^;aXXz@UpeLGbhPBJt0CyK*+{7T<x5Yz^-;Jxm9noaNt3&kJLpvYLmLi_`1Qay?vdCLibGZMv|ywcn&BXiW?6e#87w<C83UWdD5AYnX8JDsPY*o{T{NwtsS6jD|Vv$kw-oCbHN`BaQLQoY=lXemWpq6p(An5^{QViGWK_x<$DNEeQHSAK{@Q+<Kuu;#vT6blK;JPo0}!!ECD4y^egQ=DMsB&C%H#r$_)UL2P&6J2^8;$u*Ph9eus<E|D5ogrBC)L5-Y?E5HBt#{IZC%nM0&mvvR(vSCefk*+19CA7;L+mDMrP;(mjVj>Mwiw@iC)1T7eBU)p<L6qB6mm__nah+z7C7;_crh}^e~-3+3iLl?r>m}cfmP3w?De7<G2c_)1PQ&m@C{JX!ADT}PU$_ma`&7vaRWy<AZo7<51#(MQI!aoSV2Zy`yqnJE4czn-NR}ZT|7|sNTY=ts0ySa!!FKy!cwcnYvT*0@6!82vXyURSU&UeDP~<vO^YPk30vg(B=119+KV6XT7SgZ_n_URuPv0+6_ZH2D(qF|+3h0<>;s_j=EoFc^11#7lUh18p6xaE-TypT->tx-i6mzx2PSug8siE@^GgV&`<nt>9D4U|9S**Q9&ruK-Ay2v>Td|YCw3h9N`WFC{@UN!-m;|uPNt#&Ihpbp;_y<+b~CCo$ujpviT55F9PvA=%si4;yCza5Y5UkAK}Uu#KSnL7gwHNCQR<TdBJ-a*RA!lnqZ<iJKbIiUGV~4#?t$=FRS(EX87(*zXqF3N(%IOBz<%OKCxt?WhH8hZl~gQF4>AM;kzElLCX>d)z|zM<>uR5~L=NvP`tZ9JjWP3Tvp_ARJn{zUAtO9$C2o;uqL~+?YrEB;3@+j}$pK33{YogsLX@}7=<ZP_EIc-DjM<xpa99rg2Elt32*>d-ft!2Z2LSv~mJ+hH`Hs$wL@@s1<<eQJaDKXGOr8Q?s3iDMQ3lR~!{bh1$5_e#IJGwU!LOJH801qbQAObjg;E<}u9y!_Hk5&e0k>$lq9K4_*`1MtP1Vdo1dTWJQH~qM2s^{~<L=6zM%;HGl$~!2{VQ;&d8=$281zZ3bRpno?#&O~=}dk<L5cx2<GI1;H}tcD_84m(X6-x0v4A9Fku9IbiX$|X6nL%a_?AvZ=eZJfvd#^bJ@#(M8vlDE=<6F9S(ym?F_w27O2kp)p{Y3mu$2|2!mhsbxXQID)A3kueUxTcwz21PDk%AOs*eIkd5l`0vH`tfjI(UnfRH5}5TV%EFU<ZK$_NP#4yJnY4VPT(WF1RVSm#shH)RC0U){nq8sq??o<oS&W2pyLvByqA0Gxk)_9QHMEF1EGnHhQqNy(t)&(FW*U;uCpnRpTbVEKWMJSP!((_WXpTCBnlT-pWkcKl7F1{y>)%;5t?4+GEEANx86JY?R-^(I_FG0ruM*k#Jlg+GlVVcj#oHR&C37h*!tQqMK7*22e}i*F+j9#A-n3%tV}Qnu(bmRKRkXJ?5iy+sJDWQOuLixHTFEf&MCPzyG&qTz}@>yOL_jAiMBNA1bZK~FUy<ZoUEauNB99*{Kz*2rjXWrucb?zdB!{`Y)ZFCu95AqBdsnlzBpHi6XwE=V(EOi?xcGBWnR@KV;TvudtB|7odl3r6L@V8J?Q1F3>nW3YTDC<fE#a}Y@k7FLM^AS$mKwDjB)UqW5y-r|Ex0lWYbtN%6Dl22J>)XN0tgK43iRW5aRJ}=2r<rPppm=|CMPgvZqu3zbH;8QwJgW-XBRNsrq#vA8@vxY!|=!fnxx|28XwMWlM5+BLhH2xOzcN50#lY@}Z4xF8E!kgFqa1RWYI$Cv~MQ))NtX^$Yx{{KH@T*8a#)ml&SDZsF;W?xr1nmzQ6ZoAyX1$wmA&W{j+g*54FETU#A<^>2F$KXENPh_UlIANCW+Hi~DN!IsRK?)bfGQ5UDE^z{`Y!AfF|l=6D;hvDqg`nmgD_@U$PY$5s_}XgtD`QvbDQ|}r-YL~?5~6>;<1AX5Y=+!(=-Ca7y-ihxo(LVNrm?(Md5HSyK{QSF*}*M6v#xAHr6;(i<dume__^S{c>g$JW!=N+^okUX;2u7%-U579yImvJr4QfK6Z3&9=YjM9O*74&jUJm#K0g@tE*CGj2HZt7xD2)3Y3CSH{WDk2a(B!enw*kpl<pvEI5o1(g%Q!7qpbD*<l6(n(+|2(?5v>Yk5@Ln=Zj`hm#!0#Z@=j#rS%K)xC=N`8P^1+!>k`ra9(HkwVk`#@0Ep5=D-pE4#Jq_(dB+Q>3oKmjDO=Fk_YjfOtYd2cX6STh`{@hAkId5{9Sz;qQ=#4*-6gwfb~MUfQv7*@tN+2*rA7dO{&|oO_r}P}V2VJ;QJ#Rj)D$wME+sYrawfn^~&HuK3BQ)7M&rl6ykQnogC3FcF@|85(SEVGx=|79-(U#w(owYxjr=L+x^zhWYo*efPxavHO04r>0>sCcDiBMlrnWjO*2GIcd0)tPUwYZMKE9!g-=^%Pj#s6^Ra1Kp;HM7a^_IRLVAJQJ3E&pAyCTo51>;Vnffq289xjZ3U{O(;=iNL*)?e!`pIVt&O-5yDaBACodGEy>iNoVkUM(3|lI<bWL-L#jQPc?VOj*+A~8{p_gH(6)d5q`r8$cVZ!6B$B!fp%qyRzM`W~DZA66<l2gE`m54FzfD_sRCmxJM_`AVWivv^LC^VBE>3Jgf19P(Cd(Du1jF8?i1LgFZrIrg)VRu%Lau^O&P;C*HQx*Km*sadmAwsYSnLja+3<5MxZUR;-fbEf;kRWjblE~8IqXgc;96FQQn-Vg&&(VfNLY@;)(E~!RkTlfQc|6W3>WhsZQ)n2}8ky4+JpOD>awx)${;6JVBexN=A`G@lRh%1Sp4^lv=C2<^G?BG-Tmf>ug%rU1soS-q=<<RX58+zSC*YOY$TzztvyVMi9)p3OQCG0ssCLwiDH02gdp%!B$I-85updkbgD9)#wAZ26as_^tE%%hazKqBTze^7z*%JEhb{dy6Sk`c4GBHcs|0RVpV0QT79tzeI82D?w@GDr4{DhelU>;2wUmD3|^E=9AfGnr3_6fDDYLl*B34M8kf=WCT9UBj9JgPSb13-3uuM%ZORnC*)7_~eZY9vV>`@N%D`pz}J@bj)@8`V%;!a1_RfuX+$wl`1@00*<i%=twA)52pUDL-Z@>AqQ6kbXY>3wT{NI3mSC63tPZWB|5SwNVEZcUrX)H%yZiOy3I}2o&y&swUPwr7|?cG@?`BILd<OS*hgBSr4+blj18YF;CDp<@oBhn~wbH>D~`%^}y{6`fB6b^mUti5m%`g9cj4T0sBOe;QZlrHr6@c`#5v<uFgil(*t5U`3<q+*2*@-VgQg;f*NfAZhEFr<M!PSA}~_8*^tv)lY+uY-1)u8I6`@+&QxxHEH^DwGdm2$$z*mNHa`3sHkyFF_yw<ZvE{s66n*C<2FB`|sJ`Wed=G{ioLyAAm*@U^*)M1JlkRMVO0D-Xo&gP{Mm17c{iYd&ZTYppJ@cS(&G1s+IClVYUUyn(1S%|qWXK+&#F{A*!+~)QPB}<}-wGw}HJDLiFXd@#logCtetql(SV0hphKaZrWkJj#!RIw7gaj~UZ!!B8%Zn6cRjZF)tdRT8l{AG?uuV_+J25Ej!fS{&eLc<wNGf+sOrY8l8BovkB>F=x{PD-0A<d3-PGpca(=Uar>yrYHkLM+pTCHxTNM<SR-OCcf6DKYUa<B<SLfK2MR(mD33052#wg2|_s>tLab=ey_Ra{2|)sj=%qysa2TS-#FVN;5W2FN2ramK0!9f-5KZ!6SjGZB7_77>1AHr%>+Me3gzTq)2-(oLGvf)n#k?50Q!QEXJOC)8nFo|cY!?x&R+6B+6*_CjrvR}9zwv-NGlUd2aM?Vsq08|FJ!Bte690sRfrwX2d;S}otE@*WJrAw<XRQU~cpeQ*HQxbNhU(~)FGt;cv|(C>N8=X*~iTfCXErvFzQyeyJ`4S#y(B74q}wkCNV>60=vc_mpdnWuDfKFYEyCP7Nv=@ufAf4D->+{2Y*_64d-1u^q~c|@yn{9!D?4wiD3>Ma&~;#5n+c(0WgMI~L}hU<26=ne9J$c)R;f}R`OqRi=fKxLzO%TN52Q%lA15}IS|<%FGp4+>KtV4)(80@nmwfC8H3G$}y95*2l#M2ex>hV@A?Rn><=)E|=y2J-cM%+yf)!gEgw+IdWN3jrAAvVJq9lqsc@BBR{d)+1kQ{$EivZPS6e0%Zbe0_q7Hgov7^1z>g%IZ3~`(MKoM8wiAP7YY$kv|L5X6Ot59X08jPs%Ej7i_1w!Ml@Fgo)(sjWvWc-2Z@%>Wjvn}*U{v8!VBBD{eUH(F|DI%+5rs&X~dz~*jU}-)zKh9B18f0VS|GQ4<R@@IyO8wd~oX*0h|_;bgQ0px*{-ec?dB;!vJ7n(p=Rd207D{$i%3RrsK5zV04-uOaL4vtY*fhH&N5-zpBugc%19y`Df7DibQ2HP$F38^?fsc`nL%1P5ApDv*vEzDXU<?W_*1DCey8UDD)FwY(oeWtT469GjfeI(TMZWl^J21>*M2N#Ift0ro@OwBO(M^LMljCC_@FCb$LV&vfaAV&*^O7W}7v;CLmVf)RULR*OobJdgGlIXW{lbZ(G+R)?w$bb(GKFot2Z7lhP<zFr10Ck#@pH5<`ueCTX`>A`wdwOQAX$Ou&t%3=<_zQa()VYU%+9B|O*FKqN34c|MFxuv`<nG69psBntDCXd#JAa)lE($N+9Qa-MUmQ%3NC#nI`&;m`qc?7$T^xBx^4$3}*$b8zDs5~Ro!GUy-$2`Rh)zZ0V(CXNvVeCUv9aVIG0L>~~B4<#SEd7KDWU9ql2NF!vhf%LIRpNsUFI$9weT1#1eUI)`fQEoEqOft5f>O|g~+)_&Ux%na4=t$8Zl}M#Dks_M>BJE!+Q*;|a2B?m&>SKcMX?G*++X`8A4pI5Nj3ly`P2_vhs;d#Ddpc2@97vHH+-HV4Pv=^f^eCJhfegBOK1?Kp!F7pP`=6{DRj^Tp<eRkxSzYMm<djJ(W>TreOg>WBMr$=apaPb)1k0d-s`R=<X>yrlK;Yx5SR4Zai8>OKP%luyh3CDbv=0`T;K7G)C#i(7u&}&^$VdB-t=5N@(ozDu@!q^mv^d`hOIfHo;msY_?#)=uTgDQ!5u_K0@pCfPrK3<}J{b=qC5ll9zxJJXaQC`guZETPP@(T;WF)V$-Dd0<j0-i{%Y>}YxUd(xha$$qU^YP)eYLTsGnBVCc0YT1HK(W9wy;FiZe0Uo?qWn$A&N7YA7<<ZYBC%{dtrCnT<G4}uWRF)z1IGXS+kwiw)^XLqsw8f;Tu+bWI`X-gBcl+^D!1<<32J$V6q5#-{ZnT!?)?~DW9mIQf?LQwrh;97JJFmLoqtrt{qz_@-1X5LaOD-!aMsiaa%vnV9vk8sHEgp;r5!QkMLKaLk#A@r@8{;N^}?JRegmF#^>f|Oe4R0bl`)W$Bjh}a~w8fuN5DS-ckG8zI^Mv)8VwJ&dSR9j!>g5vl`fmN`%@*`3b5|SSK<#7#s+rXJ6ZW-^&epEFtE%=0NRju7i=xnNQ`3+g^il-{v*fdV#jJ7-q626DAA}Bc=`JKVxj%FPSHw12MQ=b=n5mXxlDEa?IDgq((=wZ7jsY(mFbHtN-oE_uW>i6<?};{Hx8{j=Mcw3tsZubLC?z&XvS;wc<EBRnC1XGlI}*JHO=>R~2Ptsevj;4P>n}P_^zI|I?O`8Dtdf6y|z&!sgo=x_9<fz$-GVRk!Dr579}}&~6Sow0>h_)3SY$)~!#kTjRp6aeYYCpAScjNQgQ%WEiFFS=3cg*Od*VN{U44$(9fkDl8sueO)9eo72_rEJtNBtYW2HX&(y|8Bgd#S+ETr<_i=jp(*1*c_W;Wm{P@EP#_RU3D9LT&+<*T-%_N=2s)RYw&fbe{q9F0S+E`up@J!f7H3WW)^xY7aFi)FjPNI-lM|7V))<{P*RAejZgf^F1#C~<W7qshL@1a9Kmi5`QfSL3Tkbt0d?IhW?b;PY(B797<9frp=<c({WyG{F*S>G{Ek~pAVcKthafF~$GHWpvqC`qGoMR+Llw?RG*a&uws7ze0rDAe5>3|YUJ^S&?2qC=i5NsLCWiBq$^VecaMwLn>m5ank6)jelS+G)x2+dMSt~6hSexw$R^5|ZUIkYaK#brgsx=gGVjLMjpXfQRkEJ`Z<T~e`DR2Y>Rm8&$Ok}KE6J-sNo$QLV^SCN=-S6*Ptmz=HCw@W2eRMfj7k$k3+5!-H>u|AEhl?k=aXEcpkhmqx(##&U<>mz59AP|Uw3>O&`nS9zl6G;Vx4RULyjD6eJOdP|E7|Zr)pATor{yG#-$uzY%4fko1(ZXc%zSyx|q=-Z=PO^Hf^y=-$Ej3T&fBNp8J9J-$Zr%53bl(|cH~2hRbdYr~y^&cj)yJTem_LTh%zkr~MKYM(H|;pw(d5_Dy8zSs?v2&4u9jpd(;go#dsE1oY8*Pd>%_4>YCXQDySi!lCgVBlvGY8i>$8>Wo!2@8g9EvDVtw3<#Wie&(}`?m{`^hn8FGG;y<dJ+7rV33+k=kbF#cNBz!EuGa$0z?#N^L5e~aY4IQ9Cz{#(Ydbx+V6x9-~(j8n)_m&5)W$EXIA|Eut=@^ZA5H2L@?i~sJtP}?@v(SBEI=!_$`=B?9<&&p-^&$iuy-Wfsv8t9ZU0xisKo1ug6-$Cc`LDt`Y-soVAzv~>r*qY8``1Ae9&Ak8awP$vB{E2DJ1UVqK{eFlHj13GC9!6+<Tz>!EckO<!HO7Yf9HBaN{#S)+@vifJu$QB+b3@*A^f`Plo%b~a5rwpgHJ}4xdJgC@xz-&66tKae@z88KIBYmJu9DH^uiCts*LUH%#;tIpzXzYX_p#xsi;*96hOzm5Yya)`@067r<c;%oeJ;J?$^N$Kv}F~#i6wCjF9}`KQ9iyBrgs!DImQ7Q9UdN2b9kLJ9UM5Ai-d;_0yG>Q9S;<}D%V8J>0Ts|*M-P5<&+nOVMdph>AFl#)N-k)O&83?T^H4!=~n%>3T7#Yjz$QMX~V;`p##Upi0Ocihf4+ot_C^-%gW`#KrSMhd)5%6)Za05?G@7@<f$<I=CQSN&T;!)*x)Anwp>U$W-(H)RjCr95&|upH@`rks%nI@qyz;e^D?=*r##p;*zPnTiK21njM|{R*(xIY5~31>F%*lsY}1jWrVv|LCl(hX*a#0uiTKr1R#K%>9DusWR$`k&r5bQaT~wRcsDZE)VNCNvLRNM0-l|;}2z7BHP>MhxB^MFsqYZ$NBuJuAAlXFOMAJxjLQn|1sFbK&Dk2{Jm$<L)QZXPJ^LE+)wOtISUp~qziO5Ll0;d)~*ZH<U&uyb-{&rE@icOchDaQ)7K5c7uZ_rzRYQwIuP$-6NBaD@(0wq~=ea+v!619l+TU1wWJt_zlx^LM3%^pm~nb!<T<uWMNKIWiG7|Z3tWlWTW+Nh$VBC{q}sG}kzLgB~&!3hzh@PMED-CbKPtS~hT-r#<mN366q8#XHfpaa7|02~;R2m~^DNE}T=QTYLSFQ=bk!`>yh-6b@)Xt7CJO<f+g!#gm;@ON4ocLx>qKIh1aZ)*Ej;(3l(^_GWed@9h;glkMn-jPP}b_%ahL3~Rj?^2kHc4bO2eGWp1W5wBO-+_6XX8R1QAd!08^f!X6(W<mbB)4grPkW1{e*v|KS9abVe8bGmVJ;4YnhWb{e2(KB*XZ3XD|g=J=6amNS@R63+`0g|a=Mtx{y#0Y)j7|AZL0#td3zWQjzV3i9E9_!{JC1+4hc9`H$Z`-2Z-i-L_dne(r<dEE%Q5)JjxYN6TE@<nI7Rxu3)ib{F9z!L)x`fI#9;no@}_mwLAl~Cy0Y?0}@X}R2K~eju;1VSJ9Y)f-5Vbfl`86MI0p(n@VhZ&|=!0vZb(HU_0y5P*DhWL!5Qdd0@T>GOiY1v8O+U`#mYBRaSpbE<MaWk}a583aLKjGdc2(^QqIPS+`_fiCaBg8*u+++ORB%p#j{5fvwdI?~;rJrh{^m#ob34Ye=Z8NmEyep*HS#?RwS@OlD%Y@|lLL92MuLa4WP8yBcrWgJ5h4RN0W4-*FO(r+a9}gjX2M(UVRIk|8x!!-yL!htP#hQ#MO`@K{SHioKEq(9t@!=8kRosa=q|5kIzxAaR@Gdn_=%aj*ndHLZ+ZN=lOn`dI6jEp<yyF=Rg!j|S{bAq7PSQ0j{F)T0$X7M!w#ktE=N%u(K_P7voEX<(iEivlq)kzs?7lfWw-RC<GCGr$q!G>A9G!!r|CFC|H_n^gN@Gjp9ULNvPvgua~#LM?#gZ`W~GISnt8Wj_;l5X`b6XSzE)dZF4MZkp5^WqO3tq1#s-hjcP$oi$09wC~c%7#|)Dwd^2<vV@qBgmwS=V&?pD^h~6CDdI+kzc55McqrDKWYACWSXZoYfffVC<0FsHG8u68SURcGEZC}aOyU?4jJ<NOc>J?Hn}+1!bLq;x7<0(=xEV%VMB=Bo#w60za?@ql(e5LJ=F@G-EK=*%&mHx>FUbNq=o!W664SVaDICHa1V2FJFehz1vLsqAB`w9%?O<)WD$kBnr$@?3{OJeExlc!fMY{<_<CT5^>4@wmey9PihsG6>(<GRqQDniBlFB55n(%6R&L}T*BNSVr?vD1WT-1>SnIB313z{H=*{F|dk-m8|ggmhal~muCTyZe2aGKY$hiMDSQgi|#Y-xpT050=ua<D=;^SL;nH+2xmLq(hMel~uZgcCJcjqh=G4~h?N@5D>L%x9mdlxLo#;Z!%bOAErL;4|#8Q#`oZ!Lo$kVZ`gC$vH<@*vA0?9?};fb2k<$ikyE;0k+p7gMG<`m-SP>4cNB6*p=L`g4@$Sw{RF8ZXnvakgX{PP=|Y~-i+*%a1RuGNGAV1WfzQ$o4VJ0g-@UGOxx6u5>LBbtgJw2c?X-e4~l^e^+EKZ+5kq;dz;5TY%r-u<0Pkn3TrP93lIr4AOtUe*2PCw3`Ru&jI0F)$E?AdFfn2&5rQI5hv-fnqNKArL>!`o50+mCwIFl9EzXO^n;pX{V4?&Sp(hH1X7XV&3GThE{+#Gg>+h4W8FB|pvPRKrNO5$;m<C1lfYBl87?ldx22(oaq^B73_;fF$Dc*&i?0<)kd3wAWi#^_eC3*Va5)BDY$`ye#QP6ZM30+!Lh63!@%@VX`%N{Eam)i!EM7IuM<R~zmAL;^<xQ#<Ykb54?FlOl)BZ0^<-O!i@KbH{0bT@6|<!&)SyULbx8D-f#U>hx0c4+{9SZJ!{dK?z?2PdYoP@7ua&q|;N@)6k_1m~#UOGS9*Bq&!b)fl>$-@eEA%KqA*Y4DG)y|jZ2XXrr!OCKSAvZB-yyAdAH;mj462-f+1L^6k8QZ7fiXntxk3}if{vz?$E`L!o#9NyD{xDp`EQXUA5g+spxNt&%zS3H8@P2KKW<l%gt{sEzDA4E<4{D9KL32;?Ij=WYy24+z&`xa;C+=LJ3O3qv1TDI^#@5*7Nz{8`^fImn4W&Zmp<{s<QJBI%tVN!e78ahztACdg+8oE_#O703*H%>?m2E&7*?`*K0^>k|Vn7SJR!>Ld{gOpKY^JcrjS1y848Ra*#*QsJCSDD%N*yvB%et?Fwdf3Ym&XU(J$Lg)Tl)auUH4!aFNfR6`yPJg1h9-MZJj7yQdS&u0J4cp+t_fYW%MSu)<Be~K18hJXy_2d_0Xa<L3Z@qF{N5e!LK;>dt(JxN8kYMd55Q$l`_%BLmnMEj|6Hj&&mha0lMXMc4mC$zKnVC2r7B(T(~V_0|3O&A-F^J~!V&NIDQyCgdN~Uy6ym!rLM3f=xzw*f&ew}{mRA*Mr#s(#2p54~xJp^7)6*ZE=CmS6ySxbG0FZ?BtMsNA_NbvScEl8Q+JTEzl5#TA#%4zG({+b-FK9E94cUX@OOU&KF%nDfIwd@^Kd2sS3*bKt2I?zG&~3|~nhgtCwA|UZe9uugogNgTR!<l$1;Y)@p=H+i$n3CAADy9HRG&K1@<4WXj3nxiq*7!cy4D^0HLgrN(kqiJYi@aK)zp<UO1$-2SiVpxRCx|?^U_0c#Y|wmc#ccYP@&d4_%ajeTmv7%ZJ(e)c4MbeMe$+#AzkIT@nf^<$rwe773Qa_YSD^P5mSO^oEi3ov1E0^=nbGDuz`n2{sf9V{`vul;8w<MbAi)&SX=ZhMwCc27RO0k)T5vq*>I9y<eN#h;8W319%tz=$O4RVjxiikc9a6GbN7bMNP%W0S3dMN8iR5a8$6zc%8xNF-kuwo>p!EkfY>Z7`4&*#HJ|-cKt`kHaA+P;rAJ^+T9aS^z6)jIhXe!&WL|;%Px&4qQ{lx@Mu7R`fT*yoAx^Bqd4ISu9!`@tQRuV)`bKT1-@%7T7ukh29ph*BwqBkt4Um+5r22AE8J6q`BujIsvLl0EP8Or1u5#QJED3VpYDpIE{Z+NF$ZuTUD6UKU&Udb<#u#GU6Agnxy1Z7I9*DL(rS`8<1UnZwvbvR)1!?M|J8vnh&2t+CI;nVf=~Tw#z3@KKWLPPz@K}I@fAMlx3ADBp{%-*>itSOyh2+TS?d-_PVp#MA*H*?8_1f-#V(%3fkfOv~2di0`DvmyUIq7&}Iz=~y|JwyA0|rnXpd$r^VhiMa?0x^M`g8cciWp8aG3<2Lgh!oVdE;SZ0}b9YDR?DNAzH@Nk8R@dMU!yVVX!>I8~T^*JkHbLcGe2vS~dj{tITSS#&K|Y>N=!-Wy;X$LyMht;ccq<SZe152GJ^=vgm_RS@gRt5IK2|vI1UgeFwA+XSO<Mi^-a{k!zfho@~6!`f!>Uoy>}NELm9t;DvF@ErV54QBJmcAdGMW{GTHpk|3ZYOHTereM2YZ&Lt7!zgELEMHv5NBj$W&%n=D9zXotq&8a677fN=-2+-lMLdwC6tTbYt5jcfnW{zj?-gs#+2;nV(RmJdN!Qsv$%ZeEQE{+b8)Jl`WX}+YjjN{$2k(DHT?h+)_`5X&^xq0fN^>|H+@vLicv}nE*;eTR8!ui2X-@#4|2uu=N9+jE?-(DNcmn?{)VKUa@ilh;nqguY-_NtVYM4@!t&;$T5u#&dCuTAemdEV0I2hbexK~o_^%5e?&{_~tqds4~7ewZLoF{32t|EmPZvwruZP=lhhZln{ppP+>bM0cTVL7D-W+_>FiPKeR2-@HJ-&H`JBi>1AhzTgBZ0i=5v;3DaAp(Wuqgqfi&8Z_7jK2htdk`z@ABV1(>8Ir1%kFu*$A_OcpvyByqs-&ojNoK6i1ugDD)st?~K5i&jO@Blh?1l!554zIAYR;zWQBXr7mMYFjg1%;g92P1?8K0jY1<cOBp=^=h*jFa+r<4+rF!iMqbrQY${gUPJi<17txvSl*prZqE9GMJIksz}ZP-jz84oUn9Y#fr<5fTnbghYPbkc45bYC{sy5Xs)RiDZ<CWJXjSlt@B@iDcd)Ba5LwxfNkh)FqK5llmiP3^?jA@uUi8C0xOdCkx4chWQa&oll+FeKDGymo?nCt2!=}Q~496eep@Z2b|Zhp(;k(Bas*SC%MObLK}?7g$^H*I!W;mz<Qa{GSxTK`CQa^GV}rLL-~dp7W+|5yTm@6w%>DkLf>CSG?XFT$QF#`Mq)%}ZlpquxiN20^RIu(!Y~+YqkTV9sA3sbmY1{|Lp6CQFPyS1$&als<_3#21Ql6K;{-eut?yzt8ym}x+8p?B{O8jF1C>-7idno*>rNRgOG|MB{5djGn|@15^8Arh5e2`g`mt){ld;3XEynT+`+I#WL3^=*(j%$2SU;1dnnU~}P#_C=a3*v;^tiCs&&9gu$b3TA5C7h_`a2cXdj$`(MXdhFP_uDOt~J7mKhWwlemGHB6ysY#xXOEvA93IA^%x3HEqK)6K(FKB33u6+t-H<W2rb45lz{pQdbMi(9KI}Eh^l7ff|~3)7mdfhwph?uH(qhB*Ki9}Bo<ffD2mCl>Hsh}e{78TpnyGk4%rk|n|<z@ch|v%Wz(bT4(O%OJ#j>6>ugcPGWYxkb_SYrphVGh=!#7}A1l)_B+%HufMCN?{>&o5e4P~#l|+?8>}nQD$~G?%%;B~WgeT-1APAIhgI$J$IpaB+;G>J$6x6Cue`9>25FwKoKQegQ;esg2%Ek1>CQ?q;Hob1gc#}YS$T3e7<DRn-1DQe&8e#6r&8}u)+kL}8^N(#+;gYfo=~yoMWZ20=X5V2?z4CPA|IgNdlrI@jY#E?NncjZOOe8DE1LaO0(1%u{gNP)mMCCNrqi}2Fk)^rJbT@UG+vThbMo4PSf$%YXtTDrwTJghWq!RWHfnMC()7+{6$?X};p-I8gomweW$18{c#Dk}nQ=VF*IlZdhmcpUPM7U$y5`>HXi6W_pmApA?lZ!`VpQa@rvH<+u@Oh-!_CyxRZRjj9^P)5E%KL*Sc%fH|*|Ojkw0#Sj)dYD#+w!7kNWZto+uzhD<|=IPGfxj_Y1$`Qk(zEP_Rb5gh0D|Uey+K97FCgzswsTP$H|K-*Sv-I$<dBPv&iETKb5SALEnVpm@6drlXnao7i$kP?88R*9`vo1u)wUSfd<qY%1xx?2>WeLhC%U?Lxc1<F;*yJ?!!vnJ`6V1-b7JxUnxxxYpM&ICS!c)(}(+(RS&Hm3Df|LUV#QiFG7y9yD&^_(G?4RW?b62+XEMP1OK7R2GzyHI4b|Z`QO}~SdZlAdBIPWcyE{2jHlvgAu~mB{k@1$Q4K@6<(v5mVsi+Hwf1U@dLK|ba7)-k!Jv1x+=OT4oAI|5onap1CEj(^VMgFh?>u6H<YyX?WOC%UHaTSEUB*+e0Sb;^DM{*1m`rx=?h}agr#6He#Y+n$oVj#ABYh7qE$To|bh3`!KpSwoU?ZNu`jMx0tH(+8#*`C-^>$wNePNS>%#E(iGxrg<PR-Wr)&4(x+QUcjRkNa-W1!==*Wy%QNBox3(SkjS=bq#l=T{55pKnA-#iv>ELJ0A>qC^fC1T^NG;occ>LxJLiZo?b}R7RXILZI(qxvm)LfU$)=+pJS+K2fcQC*j%lM)jY@s$v%%NXirgB_s9Y6f%U`S+O#lMk>7;X_6zk*|Q$R1dH|Z<p&PM1gZc<E<l6d*7#lp1^&D@VccYOG*%@(s!jA?RL>XP1ZPBT$1y~vd4=tetcb5y$=svg@8k;<0~DvbOayzigkIleEQ4qD=aw3Z$1|)mLL$-R1;p1VLYGX$EiB8$hL*uR4!_$mdLcJC8%5k<@F)>{sPis5k<v!Djtl}O*I@0IV}JqMURtQWSV@`1es`jxUnjqc<Q{zIauE85fZ2^?q8#ag!6K?3LpLl#HUFq!J4lRXp2bwh92a@nRpKc@#w7}BpnO^cNZTVp?bk>~Cqc!)6*xR@larz|=zrK5NN2R^W`LL@szZ;a&1`K2_JJP?6wVK1ihi2{LEPii26RBYnVjY<@kSEVFs9&Y0^<Bncn2`XTS1N<CDQ%&=mO~(H)hBlvxh_GM2*z)V8e(N4i|j?qF0P5Ex~ZGrOYlv)Al2*<T}PLRyV@XQ0$<=Q8KsaTj3re=ZpZQ==c5ih|ua6F_UEf_<n+QMm^L{Xr4cis?U)`^s=v4`L-*<##IB52gxX&gN07}oTf`uQdCqilpG;RtzyE$LihCU4tv;R+44ZwdN_==etMCQ!7pg6Lu8^M++PNMSsk|HeG-O~xRu;mQ8L80iXYc(M72|zAT8l4#}*YMwY$VEFor0=G9Nm5Iut=j=@=B{Pz>Or)QYhh*4dRS2zyXHV7TCc(9e2wn9rYBfUqLlddtSd^7*miExQ921mt)~P9gzTZtBcs^;q-kN+RialvMgnjbb%SFJYr4|5y1SAFPYBb+9&)(AumAqJ+F>$@On{8jJ&Qjc5i#1;t2y5k10!F1+C<_K_g_t&1<bRkmU9Is``~ZeZ~(k65pyCPX?0bumqahmzOTE5YX?Fs6|cvshNqjAo8ZS!sFy#h1E7XMD^^1unzZ<Zgx`LE%oJ!Ldoe)=@7^Y$W73*Nm>ARMuD%uEb7({0l3<sA-Mfyyj(^bjE4&U?To0K2J)J`rAJvMSunm;VO|A9s0-HU2Z|S-VbN!hX%KILG7|q&8fIL;<d`aO)u@28CKyf1rTzOUB*!Q-Wj5T5+U)0LlPfvsgPFQ_aK`WywN)trZbk+2`_9+?>v3DwQFa?>r8#g2{}ajKfdfw%*j}P#;5p!@Fm#~4(wY%qp8?zov$F^9>;qpMQ=jrft(PSJ|R%oypm#nMYF*G?wRi%?jFromQ&^l@%ezGB=ZcvT)eGbOT_D&#3&OJ9EgED>I}$Z{RO4VnJowF4h)39rx2Q@u23gQ=mvyS0`{&1gdp$jg<jRYjdRNswtqPLn-n!58>Q$k((1B|Ica}|t8tH!iv%R%S1>C=^EI;eDkVbj!q6oGsdi_;iwXb&vw^|jvJH5bk#I`ivRU|4+KMUGYCB|uTveWik4SrUpSA$>wYT76D5)T2`0n*^Km+&XHi>EU*4^r$Ob~}b=N5s=55yETt=+j>=*T^#+cNIWWV=;9+^5`4I+{A(xi3ciHUg!JCe%2sn}b@?IPiGKzq^^B3}Bq98XNkoA%cdAwsTD54YXQ<ot6I&5u#}|K&qe#+p(~DFiwb?-)5~9Zh_Y+W9W{=D|&bEHUB_ct-LwmPDY{dyX>7ABW4*kP4+QwgC5C*Y{b!7uZvYuT4$QLFqd`)+EtE1z)0!ll*VA;53Za%2EAO*1Wyy9$6PNKz8H|;B^DTkT?*MiamJqk?5MhO7t(UXl`CM7IIC*_DJl47N_Rv=+zk=qn0Q<xLoJ1<;o9-+LvUsNn!;BDQ{KmJ*18}trvWDOg(O~?^)#;&p<N6<zCqmYs6jxr_5Rc+4HeUrawBlOYa#q1&nk(h*x~9U2AWqnVzCq_eQW{o=eJlX-7S}c0$P=z{^pz6o~{8{6s8C-<X-J>&lxQSP5puVMRqXCCi-p8>m?7K3bpvnrO&^eLx^h-hXL-;$5`-2H!c!qZqRTfWT`7YlBWyJ@elmBOi7(}0&v^zM7eQRoQ68hwdjw%@7%x~n7%{r`<Br3m$E!(XEglP>Tqj(fecW{kqJRls4;OV&w!D2SyY98(U7P82ZNX$N&C-28N9&}^a}LiE||hPQ&IC7dCRT#vD0?XQ_{OxXY$TdxrL3n+QnjMevf$=K!L^l&7h1~2Oe=Wh#$H{!b8g{E4eN!He~X|yjW6$p9I4IS{4iH-U|P=K7KDzM-H^~gy;u8C^kOClCFjUz*1d357FN-L?SxTb5bAkFJU3XdYKaiE8ao5vdm#m*g)0{G{(Xs(P`f$4BTcIiM9qAvJqL!tw5oAbSsi-b;owv7V-6=W2(Me0emFLy5dsApqxF{s-w9f1nzHHL(mPDUyvw)Gvfuxqy4!namlCiz`o1!LKn(d$4T5Z#cjFN&7fSW2|PibeEs1sIJe*Xk8X@{V6%)9m9tl9J~a|_z}?kN%yj3|K|Nf(@u92N1RoqGxfe7sto)qF9pWbsvwk?rGyV^2ed9yuBkKr%a!#K{x8OIGl*YKDkNk7<&n)yy<kfZnZq5=c`DlBx{7%L>;}6h$M74eZgITTzduqoa)a&FcZfC%P7W%Qv4=Xb<g`u=BL*NB8r(?+aIWi8^V4~NwQ3Cz4W$c`i6(Vyh7`Zw6J83P}evi3ECdxw@05J@X^yJD;{Q{WhHnm`}agR=xs6dk!9~!a3jQI<Rkjc7$YdEmUHIH2@tQnfLM%7~~%EuTl8HU%Yd}tJs)!Y(ZGU}$L>~?A{5nvpQDC9RJ5{f=4T~K-0jCqWPftwDDDwz+PU=8p_K+H)AIyJo7AQ((tbu^z#RAW%$0#AUG2ld(YkcA$?8X~1?)6GMj%$<H-3CHi6+qn}H%5Bbmds=FQ=>y61_V;w3djhH~<f}j;oQUqDsH^Fp6(k&fq$5GW&tnhR?n7u0iIj5OCeg3a;BC992*@}#iyy0885+9RFIO?&MjZTrg$e-+h<B7@@587XUa>7}8FjE^9hppCMs|@OF0;_wYNDX2naFy#k=PEa+xh0$@Q;+}7<_11CITqSw5}YjQjP0xc%ljs>Pe6x+Z3;K9y%8Aj^ah^4a^!m=tN^%f<C~?-9b*_e|@&Syzz{p71Rl%+kGG~qpHl1Z(2j`uWH`|kmPhI@twSgB}#<r(v}56Rxnhc;s-$)w$VGfyr+g*VR!XRIdV!xfFlw8s>06w?bHTGHu=#sO?_Rw9FA#;Zm&B5aHSpPL-)u4Qk@ildGk1Ri2rTKa7&=C1jo~fbz`7Ehh`TYT0(g@cF*04@AoRM*6gHJ-M#|r5VopANtx*ND1C*)eHud|eUrx1q_4T-w|m8&{0*Ld1k*E3on|iyjBeyPO6^251xU0`<PQ=MAKkc>T5pj^1S|II6SoySQ#025^$~pYgHKL$d$!NIG@iOsG<UkCm9TJh;kDR=q-=^EM!;XccujZ-4ImryXH?2aJ;Ggp#jC4+2#3r9raBBZev^mWLGFZ3_ZQ_<VOEKYH-gYjOgn~*h<K6Ea26*=en*wMVX8ax;Xw(pJ#_enVf$=mEs5H5=;8yZP7^Ub^RM%T519lIl00SZ18Q2bK`kmu@7&DtCDVQ=2hO!B`R<!yYP~7no=CM;rV&MkDEp6gJ5A-p@GRx>T(@?Pc|?NGBzr1Z-bMDgkapS0F^Ja5Og9>3EkKsvIO?6`QICsbUtpf=%`b}T*x>S;VN)CsZDYz^{kMRiD(PMHu9pha#U<)!P8*6i<>F6LzV-9Jsrn*C+sH?&MXDp>f5lUELT24q-Bf*q7C5hb4F2(8IqsR9$#e_39em7)ob_X|fT%CNGVcTW`ma^@H4lvciqO;rfe~lp;@V6V=5M}K_X;jk0ptHV)yq<Jz?a8Z{DJ&%U2*B7rv-FY?Fz$<D5VUzhp8^U)=GmCpp0*)DC3EQ#=10>YrB(cviW1>q#BZqSyWA3<$zYS#5N$3EtdraR2huJ!Yk1>l9m8R*hoL%#exWE8CjDRO0jKGwar9xVzwaN1KK3$gM@Tg$zZ>t(3K3oU-_XC_J4-aUe8MUiZm_>nMj4o3vh`!oE}0ClZ(7snHJ6OQpIJuGtNDbS#)?9HuX*5DrI*_a7SfN;u<R=qTd=4y77PAaW-Q|`SuBs{NBZg!OkqZULl5_?Ls#!XNd2$=#&%hz(bo8eb^5L7s;64i%{4fi+#vR8>(SZABdQcrI<Wx6+ggX4Dydd7HSaXacdsPRD(Dk1#+nc^IC%(oJ?p&+aK`q43C)j_EXVN4NF5pMjA0Ql1MSOD5>2L?1e0$weWFH-*9ceY44{G%fci~<**A$^8zG{oNP_yB}OZXhLU?@d0VOq3o3ttrIw3C@p<BLQ+!L}4P(tF^_r?~tk#<lchNBufmC}D;~!Vqu8NC|Uvfkan|xJbegtwMui}2M^s$hX4A?i_D?X?+rq(k~?K7Vg9D2EO5xvQQ@jx@;#2ALlEJ`!{rRw2raEmtx=b?ena+_!Yt_cXv1WO^lR{9GXNDnIHOOMFqyU>*QAZRKX3``0joFZgF=rRXwRESFPr_9}5jdFTHj-&b*(~}5UN{`_4X6<(HDdlNQ^4%Gbr5Jo9g^igpDwMb{?E+p$g7hNT@S-i-cwPZ@xNAAd5xFLDG5}GbV;PhQM$_9Fc<=pz3Y4vGdq-EppZ)LwR}vT;Vj46q_r}%+{l~1V%A5Hm*0%D9fF`V1hJDKGy-BdRX@a=#L_H>51qN)-!9JDe(nyH8DKPVrECEbYk~J|weT2$o_jZ`Jj>|pcOxI=>z9i)I1j=+acEUjay=8asjO%bC8VIq~$2EAap7Wu&7wUz22ZT22Pu@NIBZy#K)X}dcG~|!IW>I6(JCKOi{i@F6?T`^$n?S0L@&gp^e0xv$N9yX<HQdZU*+g$zxkSBT81t^L(iSa%lGy6R@^h<$YD{dDht%-ipAI*4idH%)#<}*KY(@Gzh8tfSCMzIVY_x+{tBQKBh3-J6tUA|*0hfSGX&bTVz+HpAG>|(%sAw_EuNG~BL)t<PFF6B=_x2dmCFmMF*qsXW%IBRfNWYk=7j|8lTOW0L*1ZXlrbwYCkXhoG77ZVprX{Rqixyc*2|}qSm~D#5jh)c>Hilc|c&ZY4Wuqai!9>m;g?-%*^@P-_D__ve#qP4_u*@t^t{BWoiu8TMK;bOzY)%B(N#!x9B!al4$IUXYL|ms6_>uz0uiAmeX{zNq*QPaX^J?G>9{<L1@w!fR{WYPN*B&vt3;w4vF1ZmjY&K7FltCO$I`RO$QA+T^8u|ZAU+`)CPEXbZgXFXKVbc5bu<R8zW4L3c%?>-XhO{$$5BJiHg?r&h8s<2*3bqWa+iI0DFJ52Spkn+iB-P<SEkoL81)4U)EE3rqRsO85LghL`Am<S8q|I@A<ky+{bn?&_7?A%JHb!fc*n|DzY-UrR5!B$lS8`~r$Q_iZZN9a@;{f|o%_XQE$MrUZ=<#ktLC8jNBAi12E0Uq-E>|nRu%?Kf=SM0V&F_jJOQO24b`*XE@>t(vCS^UR^;~yZgklepUW(CnuZLrQ0qu1%^KM-{Hvd79&2WM#kC-~#(Om+JGDF-I>W#klY7z5>0JVEq0IyN{3q9f0cRuapPJJKu%!0Z??q}V!^S-2Lmn7_FZD>yeMB&2X;$HP&YXmA4rLCW7{cr)tSy^_elqZrUK%n_5J(i98!1e@zZUMY@9=$@)0OTMemeZjO2;(8(O;{{zvMC_;?-ZIV_0SiYbbtyuo|*=fRmEz=pesk3m0>Zgor_NsqG;)&nEsM)R@5Ntj_l3)=tDqVi+KT+DbTVWV_+5ItiYSWT7gs!EZwF9n?C=ohNsd<eP4xI)SXVQLPKo96S$gq=KkH05rX5dYhV_kWEmt$Q6s98r#R-S?o?%&yaJC@i#f)e&`DMKC`3gR9lL=dr05R-EWPB@caqT_TR4j_qHPt@ws8(uCl<wjuCt3T5{G&N16|W!70Zgn*F(}uTj$JP(tVot;LP%BtKGjkZn*G&tZWytK2gPbrS+2Cx;-w<RCW;zqK5aE0I*z&0Qjm)`x564^Kt&mQVan&Ox4kFwv`bM0To#Ki7CHtTith&H!9l+jr47U(GL|G9^kJOTqL?^N}}a!DQFgyfk=)6if<1s-aP&;9!J#jZ4V6FY*jF|MU)!q`N1P@A#F|i(e!-K6nRE1YK*dpd6H7jhQ-3t?kI#&D}pWlTSwg~!zWPrE<;Ij6(sA$_GLNP(!~jM1#J+ft#X)r^>wfN8Zd)=%$c^K<=~)Z${Pf`9Zp|nIazs-VonO!0i4}6H+K0u>Vklb;(;yOjb#<SB?Fzi+*OQnD+&=U;N!k1ViG5bl_ysOpeVczDIC;h4kAnZn-j#QI$fK&JL`9;NiFTuWis_HtVQo4RsfS*^wfS5rF5crAy$4I8q89Q!whXFk)s~by8;pRUW(wn9+5ReCKu+8g)nYd7BA0(yv}r1Lhi)OW;<Mq?_d?|g$GO_0dwIq4!?E23WxuwizSF&Qnz8%8<bmG*#U<kTpY;=QzjCIAHnGq-tX!pE4R3@I^-2W`bgB6-{N@K5lx+_4Z5EQjUN%-y!S8Cx<OA=VE5sGF3d4^Hl(^VnC*t{e>VNyDeLKP19>(`T`)~S8Cg$^r4BHw!d18bA7HF%rC0$3h(WDb+C|Ec-)ZjlYX$yjMabtd&Q4c!ie+FSDzvO%det11jYC|?Q3^~Z35tyWGwnmbNCAD7wiaAS60JUnf=ztd5piMX{~%-8imRSqnUZU3(El6kRPXFowtKI>d&RaG9)O$beHOs(Xe-YuqwRm@p&t82&hv_5t2x>8M3cRL>`)BSdbG`67j}M?J5%rSeYa|>i2!*IUyJPKLKWQgMpJUbkF!D1_h?Wl27rc}qx|8q>Eoz0-p<Tb8+|k<ofg}S!_Hmkfb3Az&HBuY8G^W5rqK=}sa%l!?5pi8kC&!nIu%XJ7V@EJB>ls}(A-*zPcS9TD*sjReJa%tamDw@>w_u^{dbJi)MJTe*#4;0X`qC11V-p>)DNZ)XU^baAf_XFhsv((W@u&yW_NMY%e02p)u(J5&%;nr2NfY@bC2)^Wi}^#0rWes=5DIP8jH!<HbRA;>?LhpL>k-2{e6c5;0PRzT7lU!x;Aq4xOa(uiG)bn^uVU1v~V7%eal-=@8VkSLrPz`L;@ikWP(_rT!{YJ>W6{*0RzoB#iEG$H^?=Luv-t&q_U(wS&RwyY=@%)!l}>Bh|O9ec6gZ@VvWlQ{=!MB0dI>12c)mjDKEl#==YA<*jmv32(h+;Qr>o8b3$Af?T;z7Ne^Wr^Z*fhG*f(#B9aO{d`j5xF-iEgc{gGE>q~xzD|UQ5oISR;wTfjGtaPX3A)aURu@m%00;q}@atOeF#7h9;opgBvz_b7s18_Y+-Elalfcrdm{|)c~RiZz^gJ#4%Dp6qmw=8_8nMwc9{=8wKq+bVEtSb`@P*~`vh|)t<t*3^fWyIqv!eJYAV`GLoSPvGY?Kh2^(aBDK6s>-o1_Iaa{6@nJ3kpD{ABLL6;$_6A6dc^3K9@l&MW3qt1eNR%&y#TJz$l+@Dn#i~e#5w6h6tCy?*HB+Ju2F61^|rp4u6(dboe|Qcp3<XW3!9@4W#@QMmkiGnmgX$p;4mvP)w1#;BAmSM6d%ZIS{gX2OVsB-cuBpxm0Cm-w$R|-jUL<1g(wwK^brOs}IskcSI(rN|ov9k#j7t;j~i)?~qVw$>8Ih5~6v~=4i(|>y`5ZsC&@aiSr@wDm!C;yAE8y{Ot=+;llFkR%L|6+_|>?2`su9#;;S-(hl0H*ht$WadIO2CvkiIez`hIQrK+DX^29Zm@*^Yu+1Zj{`*_>1lTgtTzCVOpf;(uQGnMvFkloeW)46B=FutSI{e*>1nd|@l-|TyiW|k@5Q_P|x5$5~eN;31R&Bx!(c>in2>~dS&P<Erl^+VZIG%4h&FZI~guI-heXLk;)C4ncCKPXWLqBl(eQ(_osmswJ)Mx<A>chX7fjGdKdhL0gf;>?TexX*aOimI^V;wGm3z83G&aThOxe*#_Ssh6~Z{gn!Lx*l+7EJs1XWOs|YYMFgzJqFAoHzA2(RdKKV|bVhGyg)TPn|T5nL5>w4BBvX_6#y+ij26Tvol{Vt-)1gz3_H`vgc=B1EIR;0lo?sNN{9zC+WyVZ{nv`LvvNN)w*2njDp0p5n-NBOkoLZaEpcdimlVW?#_k-EEer%%m-~}L^?)r(w4*s{?dk9_*zQ@%qv50Ky6eq(9+r66prAXA$iu~WN2LH-cUJn^&ewrqb*G$b{^+pkr?PFTpEM+A*C>fnS2hH-Ns<1_XApS09f0&e|q?EC-2v<AkhOWveS^ibYTG)o5nn!#l}i9Tms1%cz!hEx(DzQaDa29z?I{*-rV&aXW82YWghs{^o=zz&sh<CMg&4m5Jiuvfzj!hy~gV^X5a|L#?v`A)IUs@q2JZL!XJn0UVtDJzBq<PaT!?e54#{bvV<+bnb|dpv}5@}z%#wX32qI4YWBM|Xp$-|6{%IVog3Z#*lH`TBwQw6w-edqgH1`ePFY=ptdI&oC&Hj;%6W(du5))DDra5SQKcOe`r)pX;Ne75(soNT0HGT`P4eO2$EY2FP>Z?bEkI}KoIyYBQliX22JL{y#5uJ*WQ6x3lxaDrEF$zWEFeH)VLme!<6v2Z3)n;Mr2acbmX*=IX^<HX<3?w%Pc5cFIBkeF<Oh&#$(SVlOLj4XcMxwsBA%O%&^H;5=f3{jw=4q+6IOZI1uMJpK^?o8#zWl=G2O9<L>-c+$LDVC>pJ<6L-X(mo_p9Un+Y6n01!h3H2-%`XoH$kE;)=A)M|;q7pIbxi5p#KLod56prgSmn`yGBszHuR*Z^&tPS2t`)#Ttq>=72de>{Y71HcGrWR8}SKZCk{o<^HgV-ci()F?`gTlqpM#X;-1#u8KsuIIZtVR#6k3mVSiq@qCjNv_*4hCMABBep3OAY$oB0~A+b1eVslKCpf~oN0ubJroE6c4qyPk6VFL*yC|<*zfdO1qq})Gw5Ge{+dI4<sRVEq*mVT1i@{L#?g_@QPrCE7cgQ;?UD>1OMfj0Q#GwGdY8PVK^jpEsbg$(nJf;+#(kGGx)zfejt&+ZX2??Ie5AN-ItJ@SGWN+8njuZ)1i2Ooy2YjYO-Cm?$YbByuaFDg@%kr!KRGW=IgH6JXGkwevVYx^i$SnGyizImgI4%=_LBihqdhqAr1^t!Ypu9dL&Arf)r)|D9m;aXdB;j$ydAVPMNTpAj&}{}Sd1H^Q9s6A<2SrtIoVHJE#H1#$+lACgp#>Q*YQK6$>V{0$pQfxml!;<8BX}ZN=^bX{rgQ%cpd|@wpsJ4URrF5hk}SX0|$(DONCyvCDaLd^ULA5IcP8AxB3^oqfIqbvCU6)7_u?wfplfh0^r8=3Ep!3?ijC-dqBdP(?yEAuV}v`A6YYVt9W|9>vS1(x_IhD9>j#v+!E;5g)JdpV5)JSP`){#WvQ|o<NHeIJGA5oXhvpv?btyA8?+CY*9y=kbIj|-UqCGfON3S{+((JL&;KrCM?izUP*s0eK3`&yz?{QJpaIqlY80QS8GSfy*ef9r576xmePUEt@@Uw(f1?p<Q(EpRUNCAxUf>anT-A|K0U#X^Gbm{Rx{NN)=mv~bKXBOYq^2Qllh_kh*m%hqe_G-MxzI?!6N8v{>4)C(_etkCCqX2R536DzfDU}`63C}OANjzybyrvSYUZI;EH?@w*WC))DTHw#?{J^E7of}qM(`uFuLDY9X-VS!lf_2{#^|;S1#Ya%!+78f54hU0BqZUVJr$7>s1V;LY360S>;-Ufx>deqHt}}|37*q8%t#T**e8MOWVhlD^V^a!uKB#KGr384JhDU|5*a2m^iCsJJWpieF;5nTd%m+I+NOyBKZ(e=>n!43r}2KOeVA##Fvo&IIgeJ2OJnM!=b=VryNe%Myphq2m{3T$;wzJ=*f6TYu>O@Le$uG1`zU2?=9J}#;7%O_!80ZqjMNz%%L<1f=uzpO#*5`hHJpu6{;h~M!ssnuh#!~hOF2IOak_jE7x}S{o}k`DVtL}dE&KD>g0WJvLa^R2WQSCxfN~Lux<M(T?iL<IFGVEUqY_1)Jz>!nj}?b*Q6}CU`iC@HHVwMYMbMo#S=T}-AXr8;vfxEb)>iF|W2V{dV<X#&F|{EEOz78v`1fy;XfmSpK!F6<y_`Y$zUA&?F;}uen>BY%AoC%=weR3bspiBGT{qR(GJB)u=v0qFncM$fFftjKUZLlfL6Z&1bJ=K{bMOoaDfmmA9ktJAM+^$1U=qppHCyMA_I5t}Gjjj=++2waSyOu&G3!^{t)zsyvd(uM8lBnd4<DOQ8NwBwA7UYr59lE|Bzjn&b!>SA*WX*|5#VI<+?>Ls5keb-@CUzC;<_G1mh(#rYNS8SsIZmJH3{Ta0<SgapeciQ4JaXl<Twj9Nf;xB?-JZ!Twif*Zrnq;i8<I%nCG|$EG*ceAoFGZCdU(kNLhD7Cd?^`l1eBN2RDRtC7_PpTkHotA?QsrZUQ%uodxrGwC7=-?pF|Kd-ya_M5-8)-ieVpN<5ACF59xkW9H9}$3~nDAlJC1yS>R?_gZQ~4aJc2z*iFl76nQWnihmWpAPHi)=7{OU>6Z=hM4yJuJhj)X1hx@VwCD4T;_Zh!U)}dNfE3k(EH|O(pqn}k3(bScU98VSY2V27GgcIHax)?&M@k^`Gdz}bHu7MIaxx`mD02|5T<>v4+2?%>;Yn|dbRk3gY!MLT%&}{r8Du7v>f3Y+0z;gBo0ZQh<3}|c^N+ODV{j2o3hhoInfNpZq_yg&8nUWr}-+1WnN)Y-kr<Gf?eh}(L|Sj|C$K<7fIiWRY|1xPK<R>xR0{9vPJ#WnWhalC0*yzs0Hn*&Z2hqp~h4@33QK#MfqS55M1D9`-O`ZE!L6ZbFE8cIPs3vB$+hg0{<Nb*Tc;z9W-KtM!V8BIXOC<37zP5Neh_fuCV`JckUO1R!daS{`VIsxdg@xd<FBrl6;;y-oyW-P(G4Kpw4wGv1lhU-4Jz2mUu|KysUr3WEE{W{=7`yS`NA#4h)I=Di!aSOvg{jva-S4g_e4&dlKhPv=~@jPi|gL9JpxCt@g_3MAg22f;*omGxu7!-?jE<vgri5ncD~P^4ZFRYrd?r^J<i0v`k*56L1G=)?@kFO^v!6Ff$EUN`sqAEW!qOcQ^6*J60xmqaMb?fTA7S-}pb~>}h^Wapm(-g_^j51@KR~&FfuzjfqH-FAV#D`){R`O|mgFJVCDeFmr1>q-6u|vWrHo8>$Y>X5Wx7LYp%ZzFeDHK&Zk#+ZbKXu$gq=Z-7o7TojUG|Ca_QL4X|h#S)C{dW9EP`~D6Q5j$qU)9U+e@sm8}t{O_~H`zPEhnNMy9t_k|WeVsDdSRJH-lp3|Ca%PBCgewzS{!U5qp_$`PX%oP^wsGa1JQEf6kni2r&6}il4xbd9>k%eqoUPCSe|9_pNOksep7oDGSXY2Wf;sT-M&@PZWjtn_;#968uyD~eidT(yo&eiN-2wYnWrHJ>?)%)-Kt^sDjW!}zI1>qRoGNP1BGG-@d-bYI(`4`V&=_AfPK8Q^J9k8kY#>k>qT(=>ta4&%zRiJ0%d~v-r6Pe1>yYI$IB+<GQ_Xj|KAi`0#)<Dh4|Vk8!rgbHIi*p%Vyo+Cc{sQe8DZ=D2=(J7Gl^ZEA+<4lYccG<t@<5Q~lK=G4IBHpsSnXXj}gG9KY+PLg>)gsH@W&P0%X*J+_B1WedttHm6|{jT<8rS)vIdN8Fb#hfjRj^3lO^h(A0EO2<eGhsDiEtJT29-<0^|X!JYhzTNqaFE6H%+g6vQ{?(Xho#Z$buwBI9b_37Ce(%sxlKg3iEWvTkiMG3Q>vayGM8?@DQK(N(a4)T~)Wj?0P?7?zTvb7JpviT_PvpY}?Y(s>TP!2?Jc1nOT(FV-Bx9z+Pz(;7WOU)-kiS!|2##VGdXo(9MR(T9(dIzsU|0U4J{Ard^1d?>X_SI7QIs}kCbf(W<Et(lN_x=LII)M|_k>Fi{!-NVZ3?Xi(w7?aIlcJha$A;s7&Wi}&U}gU1+bW??qO-k7<DqK)ai@*Sfc54N1flw`a{!~jB%QC-r{EslyDNWaD;iuITQe3Gt~<-qtj)*{;(~r0N2pIGDj!pUt+yR#m|etC!7O3goZ-hK#a=9_jojeKsv&Ql;9!Lai)2$3mcH9w?t}D3$$_G5qZkiN2m{(^OFsOqAy8HQc(>5m~Wf&L?B!CMGDA{cg9)QV!-B6FEDNw(gW4j1*dn#68Gfjx2!Z2LD2S$LTmR^>o-xyzQ-E-W@7`SZR=S1SIO2n#v;t<RrWMPBbzoaVp@zozxK;wY#J(Nsy-o677zdq0sbS1otEt{Gnwa(Sfp)s(a^P|@dZ3>xp-3;HzJR6Pb#ey4Uw4*7Q<05!~T3M3=IQus-=A1wcC=Zm$UMyl}K8<YWKQKZJ|&6q2g`0k9}5-<E%b8O}Mh{%1L?w&<qXzKnsr&?Jr@MNl0ypbVtzA3b(It1NNQacGYq@_)k~*w(%*q@}S#y?{MqH#?!6fEvnr%dLMQBh;y@<)NQOWh=7T_ICu$X&yqJ(Dx20AmnRdQ?=t7$OfDz|Z%kWR%m}02Va~#I7L(e#?9Lm-mdBf=ZqMLf7d$)4jLbXaWWFxyq|Ihw$jotg<_#G%C|&GR7>i)u@sxxZtmK!uks&MZet=-ZP%;o4?Mywo-HCF5=eD14wsMG;frJia>SLG%ze*1hErW7(GOlsF1e*bNc|gc1r1CV%ok*nx=Ij0~?!p0TP5E=uPuazE`fefhXOMd2G(+7*v&=5lq^~R;JUOAr%5n7oZ7lQUC|oTUAECaLi&@3nA{8%a$}z_cu)p>&y4W`bK7f%nU#M7DCc>9gcxT<OJCfD0y+*Z}0IYdTJA{321ZJG@jSV9mt7NzF>7tt^V~a=opU4xGn=j1PS;ca~O^+SxNH%#i3e<NC1d1nXnwEVK+zO;zDhCc1Ih_xyxMVhtBJc0%?B#s1CI9k80bcFkSFD6R_hN@p_t1PTt2Gc+tCeY4SjT8-%PceoQd)~lMuC|M;t_*GKxK4U`Hv-2yR(ahp%@9vzlh)*AyB=jn;qsE0S&)wGP;{=5m1Y~-2{(fs=sb)37rOgAx<AiWaojU@O^OXfamGl?~Xf-^6QyyR%9w))rvX*gy4?`1y!u%$DRtz*q|F8?>fH}BPLw9$_>9%9H~Z;_NXA4HMGZ3?qV73;K}(8@b43#C(BttA;<KP221gsTu2<H5dqG!Y80DO;q>a8S)yENPU^crK{jyiDu~QFg{4%&lh*lk@QQS>x^f_7T~Bj$`ANbCy$7A=b&#1&07i1wl->{FcfXW`aE`AkcFw^koF^|)7Sf9&v*6SM>X-D}B$@Xs6xl<ot*n>zp(8TC0>W~-tSRP1Q%ZPgE;u@F-Tcrls!*6ybfg5$<Kw*!0{v13|Jn|!mbtRIVgBayr@`Pe@sN=SnuJj<GSAmZ{kjw0Ojt0f3vG=ZJO{0mPOwILf(s%$TwXX|GhR5$(E1i>y~)XvuJ3V9CKaZ?BW@F_S0E9YChV@RFv$N1Mx2z{ty3PsqpYYB(_o=yyZgKcpC#NKK@8H!lzAc{DK+e`w+(g83SD}TQdQ=5@!Pt|mx*xOb^g;iBRYQufh1yQ)o^G#@0VLM5nQbG_+P#&HB@(=JwvJ7pJpaA8^Ce`>yt(JC9$KhQeZl)wU1bD&|<OXROXCLYOzv%Jw(=`pQ&U$I*#?<6e9n=G{m}W%;U3=d$ci|rCpMbB!zpuRFtaH{MxJ7tAnp<pU1HDe&P4ESXIu&Qc7t4l#b12L<n^(<DquOYr1o=G8`Yc*j_Fj!wX1$fSMJWMjwPv12MjTU6SlHxEGds4~%NdOCzAlZG^k#0^OOtDEM&1UGIU~>$&Ft7bA0dd1=A?GB3BAaJHYqL?R(W*)YZx!mRj!xBLpP`(3x!WE04NLfFyhn#8*$HZ*xFQR+grCG}^Unfh?MO(AaV6vVz&5SzP;p+ezKXR+WhOjOi7z)%_k^I}^rDkCDEuMc*yh5$as$JR+;w+N52QBGqfoSd1=rh`6(g$VaCbHQvQU1%m(_IXK72j}b}`z99oKRz{h;uwU#@u~;-ayKDe4ZdvAOWE(Ob|w>MUe@Y~vGf<@!(J<;(PKf6zwtK^i;Rb>L|3F1Sh~U8nB%~N=^L?UUV|E42V~%I>;tmBWYlS%QV!t3oAiat9&^<9iKt!fEAas7+YFAQHp+jK;)uG#NVp>Wlj4nZ3}l!)_YEyA{dZ3y&@ehR-qMg*s=Zv|n<<OD)Z*8^GE7J9sj8IGrh|N4xBen9Ax)CN;BjApR3L~|)>d-NJ<h<aD2p?&&d7FmkV|-ks~Jf0m;h&kp^hZt$5*i6a}KWvjc7E}iiZIcIKYp%c}x4#p!DAc?AilnjD5I#M4K{+i<)gu17Z)#IypVX2cPF0#A%zBG+!@3m3OlGCObz8`3)*lR3`o9G)GH&$<25`tbv1|p{3U@DF$G2X%*m1s>qk#8y1HFh9bgJqNSOcho<N%u$~@^!rh&hBf+ZbcVLZV!Ij7ii)l)*PU9-MX{}Rx%O#n}>g#SnNuMp;<nE*kaJq6fcmy0KRg~Zz4orsy)ManC42>|C`8!^*CClA8eeO_sJeVz9H7a$~mB@Lj8}%sd))s}AisP3BUeB#DQSdavkT9gXfRY0u9Rmnmlx-7A?2uRmGbS@*w2{OJy@*uH(4g`ln30+&vpjhnQ1jyXD1$38by5@H?FP@LFp-cE=4Yalt^Bf!^CA=5+EMfNmQkh!CWJo&={1(8wH27%J$d}`2-#w`m3ep{vtJs4VQp#Zrcbb$053cW3(6S=VLv_rJ=usOsv+mciwD+A8)bd!$tMAHY$3@T)=9a7M;;d3T&O?HHQ*#nNJT=(+~U2>f<O3}E^_J(e56Td3)rPot%<eM^3$U?Eil`G=MJ|k(P%W+yp#IJ!^(FdRK;UxrW5n>L-_q@QyOwgC4>R)H5fT~#@j0dfZi!b$O9l8LLaUQVvO|c7eSt;fv(mS7<)18k4tGGuuABAuQ&mL2$MSVNLg>!JUPCGE5SEeAa$K70U=6rh)R-z{6zw|x@9m9xgbH(?m4bsC>Y#b0ri0N3z#C2-(T!(`29DuA+N`!u;CC1-CJO{oNT4^v4vPKx@EsGoaM-9=;GhVyS)E2c1O%v#S^d*ZnfULt^7F-8XkR1YBp7kH{*x-3=HnKGhVr}+vgX@%VurtXnM1ZTz{m7q3=xQu)~(Fi26FXy-au*sHfUJUjT+X0IZ!=tqmxz(GSr+(_5~5prReces|nnb&1ZD^Pbw#2gsXCToUDJ5%PQ{y_H)0=y6JoH`QU*X)+H95dv&>>QhZ$J8%q9>GvQFnJf=!NM6aOL7+TEZ8e!BrEw?AHahV)wCdAQ`8oTmP+5sgaIkLqK!RQvS<Lb6-nWsR0|Br-W~Ewvr7APErZr!}oO^E_gq#l0eN^&<$x(-5D6cDhg&O&WFXKPwZm&9PN0N4jHMxCm?%gnp3wOWj`97dZy|WO2XsC<TXq(NH*d)hG+#jLg3cLrwXERW~_yH?S9a6Q8ZIBpvFKu(y0;qqTfg=;(lGV%f!oPqwNuoQ(!x+=`=WHmLT;s!F>HQ>ld=wrrS_vk?usf-+BQw$Z{3Uo6?YBrhS3@9Y*Wq9+c#Rn>CY+9DR-90@iAMWds;;~%a{>r(jZIfc&}(Sdm>ghZiA)x#6b511_AwVK{*JjDQco@__4=aNxZFeEC7*re2Xnq22vC=*uTiQR=S9$i$VWyX^9{qu+omX@4g<~;)DyFTCb2mMIw-Xp<y;=+CR*LXD<$cKDZ>b;sJ^{NCIJJU@{z~c;LM;JMh8s$LQ9*h3+ZrF7zAe6`%DpO<Tv)0zgtmuUZYn3HP(B5@&Pt=F5NS5paQeN?L^#FqY+rrI4~>1gn&zh<qNQIacRUJ*8fJpiZBapns<dv<uyVsw{PxQf9wbaA9+l+qpD6N>1eH8FVT+9{sv9W;zuv`@^g}iB+C;?yL^5eK+Uc$V|Ed6S292S_QZ8)(WSWPaw~*5FG+OpZvm^ZA<W-RsgV(tZCO<rM%Z|8Vt~#+IneA7(gdUT4=ptuzw7cAalzEibA3ndoZCs+#${7=_+pJogIIQ_zMd>2QFy5J|Af)eZA0lL-VzlO@(-Qc7Li>cH^bKlO9b&YMqzUhBn@Sjv}%%P!<07XSKQ}fkIf~dmwMQH93^-M->Y)NDF!|y;h!e`o!c%5ZE0KaViNLpm1_U*r3!&it12`K3WlKCDjb$F=j8VoQ+mY7Xn}PScb?rXg$~j|3@2~1;m7H`)S?y=w)Z6Y?9_92-l2(#Vh9jZf8PFewe!aW_nJgWkWVbYW`c2#-$`Ld8DcuaA0hW7-%c^qJVk{6QVD&#C{SGz*;(nqU~Y`$nq66U4oo}<Rz&LBDXJXedr))w<WL+P7uwEuA$XSRompHIGia63<&Beuz}k=ic$#szwAC~PXo%ESA>RU#b9CdqOQ_Y3`ZGI_pMDMs5J`L(k?^r6ns-90nL4)vuALMqPbFpxr9bh)=oq=kG&3{}`lGw!j_i{PdqKndT}+{I{ZXGQX^7YN7h;F|jBf#OGa`qFG%bEmY5Ypl5i=5~D|i{rZU)3M0d2)4Bd?5tucmB`iRBx1BtT?_>w^U=GN7AC?3TSatsH{Tp#hsQ6tRBsK{sRE<8ZMIqJsU417v2mURM}`R<+HOtDcju5}5XlB)SyzPG2iBhF)}dY8+EWZdIY!M9EZ2tSYShUsEWYB7REjtb!_ZonYboibNF6!0)4o0t6cbIn2a^r>}JojyML#kwO4oJGqF-Zw$<)j*SUsE_MW~-|F&|VH~O`SeF{bC(=FaQ0+DKE*MtT#jC})E-8w{r4DxyVUp32g8zvI;K;Jb(4^3hEHa@H_ER^Dq{#Gu^A+t%T;v^+?i}c7ZH7Wak-=_FaaP6^YfBx1o6HNx8!K`4?Sepp7l$j-xisN`!SvKfzD7I7)<#ZKXir%J<;cPh5kr5c0~^YqxJCLFwITvT?QnR)93y}tAe$2o8;2LEUd0!+FSo)!5~R{{j~niXh2N1m#eng|N$YDQ$VG^s8z2O@ZMs#Evc9$Fy^IPwo+m;idn%~xkl9G;?}-kKQm{^ahQh6WxW%rCwgjs7i~lR>#c4$}km;}?KkhlY#TTG280R9gTW|M>M=Gm6TKH2ufdYIeC5$whHJ_7BY?bu`NtXf*+xkk&{l9Ki?&fE`BwK90Ev7qBf^aY_MQGaKmH!N)0+S;4#x3pu6g{dgTT>E_9gp9#N#-0Og@<690=z8&O1{J)KOkv}Isj%MU|b9%M|O=I5HbQZAGrVn4QpS-TM@~FImQCDw0&u%{hC|CJic3Hk}0K>l6+H;^Q?6Rz_i!|>H+xy^8xS8rGBPQ#pU6=4g2ME$gVXPUGrRh%n=KrNvQ`apirGPJ!oTDT-IxU$LiMI*>#uIKQLs1J{Fe5<pFh`#bYd=Vb{iP?v1StpThS2`kVj-Q|Dcp_f+>S4c9eaZO+`P@;Xu&RVcNl5=dw!AS7cl-!fgBzp;Ji?)6{Jcg}>nO&kyCQ-RTW7tQA|Dfafd@7S4@|GnEbs&~5ZTzvUnb^q^mnf>b7Sal>a>c}X@!?`X^1H`E1+#Bz9_ai?;eARtc=8sb8W5nG}&jM|p2Lc2S$S)4_?cNdH;kV|iNNHwb!hAHK&r{AMW89l+vV5l9zFA$hbxF5pV(Mm1$MQ^2yi|)eF4Ly&skrH0zY|?U8X*$<!*&fk%j12``&+l>`P{rIFXj6?T5ir=TAOEaQSP^zmC@h*U31-z>-sIG|D8Y{i+5=#Dm)jpEY~oxopZm8-Mz8Z=~5VpK1fZ|;!S*}jplQ~@L(z*&2@DoG}dKVcs>-$iT=fzbE~bLH}#wKGjc;Wk%&TbZ+$|5f{q2j+E@~78HcJkBW!fiaDwTZ$=a#8o6ffRr?=N_E%Q~``FDG&eQRH*s_nm9qN^f{CQKkHWjc~yFjMnbu8PSs6Yg|b9S{ZP@^l=d@;Cnn+P&VKJqUeMpFcv%iu!HZcwRef=)83ZTX>?Vpm3;g(DAr;aA^&hI`7xGEUxxX{D3hq9t)`7;v9Ce{{<-pv1Vv~oZ+839*K8x;m?@(BNiN(>PxHfr)N!EnwJ4>m=ha?b-ApK=K?*7U-z8)PV(UZs<>DWEDh&LcwU>cTlXPCBJ$^&g(;mdFd)pvGx5M<QEp8&OYd}OO2XoQ^L;(UEDlfQ)Uh}f8wboX*V1{qSUjkTwPMIFD~3+9%Ibg)hl)|Etv*DStE@~WigU6R+lq8~e_`#W`O4ffW<S78q-*AXvg>`3P`8HSGg%ZZO<@Hc6J7P4>+W^f`b49`hiGJkWPya8OlZ*F;=&I#Z3Kv%LxM5~-Ovr*kdU~^SR6P|G&go`TmP|J^Hh0bgCt=cv(qQf<&t{AZ1(ldcjr#-XMYe9q;`53k7HdF6}lIU#aYrdY}e+j{+Zv=ody=8tG{!}?&KHMeYZ6?R6+A5zWs9;c5aHu-Vj?!&jFt<>)&FW)l{Xi<LAcMirls_c7HPoc}yFL3A1?@7?0yBtm@Je-BFVr6$Enu&Gjx8#p~xXsp_k`%bV_Bv;DdYqY0slcQl!IS>Js9_tp8mDTqXzgF2RkWl2k}C3RUn|5wwMyFCp0`=;z#FJpG+0V1SO2qZ+wDdRDv?D)~2{hOz{zkAnXWXE(}8F|q$zX_9p>DfuHB0e+2WaZzcyz1EV;wzqIp-@69je08886D+HrEB?pg6?`igIh=8sy0oH&)4+r%RhLH$cR=LOGAb>4|Pa}<B;YZLLsr#_uIO=R&>nm8MP-13-<$qh%N4%?%CUWbE>_k23Cit`CFgM&fl3z)@0sHry}$H&%dnA88csf=P8r1m|pzy_?o%?GInO}i@MW><Jsaa$j$%%+)R~yadqNwp2zE^PF|m}GS=mFoxGIt=dtau(se%_Z&N4jUB-c;!N!vyl#q}RkB|^5gbKm`)wVDO=X#_}J_X+1@5b(!_cp4xXNzI9;h0bY`fMJEED(s2z#AAc7gUbQjF#aU-<W|cqca$jxfgd)-S;<hatYcn^p+K4*q>EatYQabXvS`AOn?C4cQ;^Tqn+n#bJj((@ld$VHnQ=T2A65ttSatB|6SJRpM7&mIanak@W9TS*i=|Jn(LWQeY!lS?Aqz-0n*xJaVXvdFKh239~49vUR$}j9G(W`k+3@L+8A<sULF};oW**J6$_B2^XSZ-a}=tME{fZh_s!F^x@`Q;bSAkQdu!@UDu7s?zUrn4imQU7i|V#XqmR+QX8D7S#<S6U+PJvt&du7KdcN{Ebj{z`8q-!C6@vvK5BO~X#{=tD3DLHdkch@*Ary`Z;|O7>B`hN%P+-xS(v*_R95CJm=6Nnlg$>bbH+}S~0zC?j#e2O92Omv82pJEv=Bf%|F3kjpA60{Socsq446|y=8AvD@7zsLDw5^yXKp740XQH?+uNW5-p9%D_E>;^HK%Yq&gwb#uGhLWW=A?NYk41M{ZJSHcj*f>a!$#H2T6cy%FfuHwK(NZ#%H+cGe#_QuZkdi9o84klmx#>SuKCVwyWIBHpqcM-T~{l;o2%OX-8Oh@nBA$Wp5DzSi0mrWNyR9vB%)Me92JO&QfWkkG9mz_GL5Qg0f`z_h!|B^P=QqyiIE~kAe2gG#rL7AN~~l;rD7F{GAUJ63B@1-O-iF`O&CQ>4-={qO637!IUpFKD-as0j6gIMA%Fp>S}ho<YE&L7%?L)xO2xr8*mSZ=f}x@iBozQgTU8w-4hmx&9;FY6(nmze2Sf=5Hc}y>h%ith2$B*ds+5S3b&9fdft6ff%z#ovNr+LtRVXD7A^;*#S4WkBVq(I<1SqLWI7ASoh!TjBQi;+aQ7A<qdJ0fdVI+-LiDZO}G60861!Qnt4<V3+5C!%CQgLaJTp)RnGF^r`AZXwL2PUYD98g`9ioxc(Hq(`%oGS*T5)Y9J6$r=!sX`4D6dBhhf``O`$VUW603-o?B1j+!fReGfB4k{d2oDzpR2vSOtRfmFupEGSWJI8NkQz=rE|Ck2vM~~=pgtQ9qm2NlRB`UdF?0d|1OVfr04N#_2ct5fRMJ9A=>f!~ijjzrh9$`$MKY2@3@HFY0x$qTLI3~|0A`l$jyX8j(ve*765Es^Q@U#QT_EAwMLur943%QRGPP!LunhaT_e-~4)9!nSrJ4)Yt&Av^K%hjwo0gdvoB7M_`|sVQ$=Q?&cpPPo@Ij$mjV*IRIkIZFJ>_k1*r@cb7>+f85SbE_)kdnBje=P_LC9X)XSECaCv#LNtrc!uv$g(kAU%23FM!F#0e=L#Vw=PmrgML!>h>g&RdtDO_DBipgob$Bx^Pl7bPd%w8vyE%&9O<FGd$ADn&efaPHnc3O$+v8>_N(&gT}z)+;0oqO<K=yfF=+&?9aF{zw*jchK)0PEKd|rUgR)`+>e9wqAp@+Ld-0Li+c<Q!U7NXEV-@X38QhD$kcsK+ZLZ@Q8uxTM`VF~n&3N+*3I14Ye_=gGWWla$35-B5I<n+;Aa4$=~{s~xXqkY{UBZimLXYo^<n|*Z21;cTShB6%-rK*(}7YW*ZPi5mls8d`?*OcKza)H0V1CZ9th4x>?)*%lKcWv6EMH=6(#yy)NwQ~Iw0{dy)R2<#cs9%>!Xj?$S>#ra4UGKj&hbRPp{Hf7okGsg?$F?806cAp5*;wLLFAC(Vk43tXXLZ47?Nt6$L6|6Ti7#kt@x?gi6ZS4}M7Ri5g;4>2^K#`0DDP?<!X9<2h?Y36HQvLdz)GuPxrvO+^$UA$9`NGi3P}RdKr^jnzK~GNqC~R??k{!0#?AoAusQa>njsxpc#Y5A|-z{Gchf*E-v$SX2mo4d2B6-i4TVpz)JA(Qrg88&{P<^m6jlI>MWNo)8IFOYD=x<F=!E7RggOu46nYdtfvc_6TDLY^v1CWXW6uN*DmrBAp%Q`;w49m>KB79Y{p_Wv$9A$=q^usun*A$DY*o3yQ+=IuG9jG)i&_371#NudfSCr2zwu4#;uH&{~Y*icRjwYdhhsf*9^mVq=EbOe-Hf4PcXtyI{F`k!OxPFz#tx=cl;F7V+j3I5<KekPfH*AloVR!d+c9zq3*3=G=!bID9B^fT5|S;Ja6589n`8^Ug3YFwQ&mBDv5l+EA*FWAw4Kw=Hj&yJHt7*Xe_n(<-!ZyY$0Sjm1#wL|R~0la26X@v(TF=H>G9$0gD1uI7UzcCe&T>Q&&c?Q!;*2FMDNZ0&!O7ujajuxEl#viX!KJE@nx4gZH$fqzkyC1!~Rs>~{=l(o5e#uwNH04We=()MP)YK)*4?f!_|aAPT=Zn>dO!pFf=R!0hf8bBnn0?x+_ku1Rp!hILOkXQU?&oxQP+h8UIP%zy)Hl(b<nCMl@!<r|0G$P<Yp<wtM@U)@q0%Pz1H3VGn<D9Bs$n!cf@%BCeSJTB~cMOw6O{GPUYkN|cAL(bBLl;f}-qu>uz4OCat2qGw&q)Evg??wGiRZ_5dryhX3h$Mw8W?&*CCsKzd!5qdTeleq&D0}G5H|%$s*lm(GsBQo{Mnqa=teK=h8TKMSJ%8*$E*uAJuCR4_|3vKN00lxM;A+OKwiIYFKPexiqcdhc&@wAAwU2r)^4&|MUiZojbxjsA_mB1fgLzvKX|m8VoN1|9XQT#W*M@pxujHMgOY=>j4wT95Dnwxi@GD%M00c4vzFC!S6DBODO}JwJh-l17*xIO%Pv=u0Z>>l9t;cFtj3h#pU?!$|Jr3fclt0J_D0Q4YNAlkwN-!$D-Mh%A;%ck8D!=*D^&Hu8dX^|0DlQ|MFY)el-IQC8v+Il`9gh~Fkhitc%qfghUp?)9c!!_tbLuU<>uW9Af0&T$BI#9B#k19N|4q$<m=evEH_8IUrfL360T*Ze+y++!IAiOGD)un^My?7N&_#k1F`)W08Rcy3f-1Jv4o?6Kp-_W#>DeMVYx0Xi&_(SU<3*G5Z$$ptX4q`#u6}f1{mQvxFORSd0P2MY=b-Gs~bVc-ypraOLs5NGRUeV4dS<+p<`AJf-PmGZULA|kwFSj;}(V>IFXSymYM?-NQ$$PZ~k;<NI)BQQGZs_89L3_hHfX-{T!^)BGg{G5^N@S_8d97L*Upc3<4SqHAge73C57!3Gx_Nn6-~<#LdgOVNbF;Ylct|>jI$==$_iuf>gQuu5U=bR=!480FuZHBV<*(bYQgegrN#yRslw87Jp$WdTBwZ$~x}PRtxEZEDqH)GrO3jlHN7b*cCVpIgoDhF6i&IatqDs47Q+sDhz{&+20H}*P}L$5g+?F=~Naw-$!%A-YnfdlRGJmrjuNhIpwgwDlbetE>9C}ZR#-2o}hTyWpck+P~O7wj0x=Hvz0ReIzkf#wQ{R1Z}9<H{{h!^9eHVJV;1uaGE_Pd;sbUPYqu7k_We*Xip$~fIpRDVO{<fH29uD&evkL+labc<)8=Mf972;kiAVL%rNxro5ykk>{q|01!W&(KhCj}}LK?f+u+$POskA6Yp%a0`A(Rf#13_`ntVUs>c3rP)5i;q*!AE-VRIxUnh+_<tYHM*r%2kD=L)w0dg7g1!>-WZ8G3LBUu@xa!Ys^rY69|&8Vb8-5;%YsmqC`tEP2}y<=o&bmC%#X+|6X6tiAe)MupgHC5d~YV90BZirk|*xqt@l1p1c~%-edhwu$0HzU_C29!R=qu%7j&0xB)^T0E|r&eeza&0Zk@X9+`BMRw%JANPNg4FjRhk6jJ2JSD#6c7@+b+Fl`>9=0a<zjqv-KBPr<-iAYf80-N86^NSTQe)KK4_40Z>b+yb4s-BhctT_KBm%|9(^~3@SN0L8wC)_e#gH0+HUFys>OG@}NT~5XIFAm8YL$^3(V?=pmOdvCncgDW_sPw{}%>f$Bs-hLy&S|C)N@+VV<c6FREGMp0>r|XU6t)ft21N^!@&n#?(Q@1v?GTm({A_@X8Mshg0A4Wt&aRxf+A6bu9>+}eA|eDbZv-Z<Mb!^O2Vxdr#686BSNva$R^P9%`A{;z>YQs{JXJ3O!_hjRW@O6d7OtI|wVkY_7QtqN$<VrOKiez(-i<yfhk}CUCYq^=vx5VWkBFOG5Uv5ksmp9G_b+)AFj3M|#$~8)FnuuK(i1&JwIyGN^xWNSr`K(|DAx<EQI$!5q+a-&U#qNR!A58oGjfpi<5o{dgV+fjbnR-^N5C+w`Z|}5))M}lwB!$y%*8d27c8ipRqdQxJ2ysgI_Jb;ed!DghGsqtZxGErP={>sf?(~N$y%gakC)x*M3dd9wYEaH8pY>mQcw&P`wZ;e$s&K+R<7XGAD4<5@T`e5dhP~@rP|<P(<u--PVDp-0^vvAe#qgWT_79qs)pY#q6`4|rUY$)A0k0wYNNh#`<LM7mVnm|;qbEs0AtUCMBYKyK6?y_iqaTHCcSUM{KE9zQl@HnlrkBqMCgI)pR^}y^pi<!=KC2kN1=JP^T1)P+^h2N2UY^%flNK*`okM>5H(6FNASexu0LjtS${=4eX`#U4isc=+(of#35&;%G+UlpZ@thB2_gp?Oc`RNm9s#mPAwJdIGAyV3Y|Q;c&DFceC1oWh5vdFIY%Nv<@E~P!``q|hXb;U*Z%W$IRRhEN}#BAQZT77l}sAp8u}N^VAH7pDgs6@e9wiJdTpG)#*5mLSgmfH1g8#~>k4@SYY23uQSLZhk|w7gUGCGzp}1j+x_zaUu#{|^F_KQgY0r|%iD!BK+B86gAUs7hwpOfi7?Aj#_P}V9wf`?R16PtZov_MXm_<<(Q}&#?j7#5K2Z)uHg_qittE{En+7uv8bq%`lZQ0vSGX(A^$fE)VauI<1ZjW~dyaoS$pgriHOf{T}+CUXO9tv_|HOWb#<i^1jjL0Hs-a%<XB-$r^(MWC6Z5Y#IGr++r$zSo}4aMo}%cFiPrMckfw-+vD=>o9SK#q>OTH`*|cr-*mwOniVJ^Xb5x*TOn`NN8|a6?YQ^VFJ*ZmC)#9FU%vF7Hm$m9ruLjWE21kia5dKI!FTM3FUY^kQickhR_}mR01@3Q(0wB)Uir8!@hAjtIz8?Y6#tupNXf;_p&AT%Bl)fXX;^ypKH}qLXr1t>&o~D5*<<x`I}@6x+yxFqsJTGU~?U5tPH_CBGVNjRmktV~HbHpn->12u#liszcXikEWGHTnFxg-sH-+o2Ws__kP|est9)74StJYZMebj=!vV1o?yjlRui{1#Hw&L@LCt!$5vWC=-!m_Cj>UB**xRkaB`~fQX67MW2@^OIiK5SIUhh)V^iXB7CaLY;d}GVIIE$H3N4_qBTKFc3GqXOtP~YW4*|4{QqE$ty$}Eev#@WLH0Oj`^X`YheD4CrhlU4z;)f0dAJ+(4O3t0(2iboK<BU~5BDTevjSx=s3s?dgAMXWuRYI9OcvExQd+5D{wUlwKao+0?9wp*s&c@{WdDm5mBe^$xV5$<@Awu54j*>#FFe(la#us>F@w_~ag+3i02@>v`vhd@)NGbN|{JRn#>`8T6=CZsGIW?bPKy$R*Al9bRZ4KL~DcpE@x`993i5_lzjLa%D@Fsjfsl5{MV0PLI?^LbmqlEl?J&GLY&{C!jQ8_`4jO>}UdZ3|>`YSz_bi^H+q7kh0awX0ykvzjUsHGw)VZ%Z*a43x=r46eWG;B&rJcR%wf)6FqS_mJskMja3<p#c=tsBQP0L0(yg9`!ve_kU7>2&FfX7)o@M}+dETAprNYB_>}G#L)Y``Yq#PpktTZa&UmcpivZjbv%JnTcXT){$uyz4u7ZDnLC<y%erOUt~f~RK>^pY%s^o1CU(C%X-Vz{EEuOqOb<@*oe#frN542&x4#GR+%l;#0|He&WH@BL4O87NLM$voCEuK*#1Bm3pb=zZXnG9Y6#6ddBHXJc%Ba=Kf>h`>t0<=dgq&82P}rwhcvZIFHZJ+wzyv+>kvs(X=<n1f`FgqC&7OGXVrtlZf!a@jXC`l-@;l`q>1gr9|(%#_mUiU;d+@inN+^3_8CoK4pv$3Xb_7x_=*qYmHBWt$6}8x7GWj`3ka#XII#HWkx|G`4oivD_;z^h7r*iu?a7elDg=^Frne8cKp5AD!Q=nj1X<~9)!`r&op}-x<H{(q`3KIoNGkraRzxK=hpmsNT^*a>k;?lgnYh2><hnAS;UKHKP-EB`lUm4PNKyCH4Cy#_WT{v@KcEe|?~(6nECJ0IeHla(J>!ez`4)LZzd6<0XO${ityY5;Ll3y-2ncaOh=6ZV0H~1(ZcSe^!16=S`kxQZHl-dw-GiqVd^p@b<2gwkWZVt|T394B?}ajTmTpcxBPLzvOD$sgGxg99oBA*926uViQQw?`JjVR$^(e!wWKh5C2EMz@g_njga8jA+v-;9x{>*4cUnt{fjNpPh%EkSr28(*rax4e?yXq7C4z(PQnW}B~Q6b}+D)yWHY*=p@^?FO9cNz4}<1UUmUFV+#d7>x`uFTtQw00x6+~P=Ki)RB&WnZlS#O5}a?gTB>BMSD52-4FIn6(~-alCNNjrd(@l(_07o}&}gQJ;;}cjP}9Q{oG$Yy|Gr38KZ#8g?a^e6&^G^i!+SoXvgkV6P%0loD3Vf;vZaW|9jN5Qav%pOyr5;JBaO6zRh?P*O6IZlASHIC7KfR58>0jx(MXXR{Xlu7A4GnuzMf@{TggncV2iR7yeTuMK%tL%`^UZ6yyyuV^GeDofa05rptjzi-F_^T9L9@tLu)Cr{Cu31!Sonspe5pOCMZ>Uq`pks)+OBJ1bY?oa#gYyYKhs7wKc-JESjCdCri82PRqsM>Z8^U9-eDqayWnKi?$esnG!!peJ*+8x#eSzU~Z#p-000NZ6EM?r1eVZ5$tw($KP0w7?@ptn%n2)VFaHL;6mI_}pd`5*l9zbVP^V7Q}uZFBP)Rx8Q=;(XE!&Vkxb9-rJW%02#6BLzd5%p*}KjNL*H{>E798Lk?!fZ{8>us_v6g1=Xu67@-Y+G|}lYRvV7h#i|a(X=dXKn6t!1Q?zxE2KvC99gNUu6pDnrG5}zMFnNJQ|qLcIxOn}UwwZ`QdN`Fgl5W|46R*kqM$$rz{*lr?y(uaI**=w#UwwFZt&8X0X^5EHqdz$myfyDxT?xDM;(4kYe%?CkYp`)qorv8_=C4&?31PLWTK_jqGZlRv1WH;)1+R$xL~me6N>F|8PV&%ig3$fr>0v^a7uir8T8n>*qbVYm1EltEDZNJW=nCjXxM|S!Qww|^iK2&%4GxbTJ*D!e96EV`rQC;^+Gj&4cw3zqwpUQ{hJtcs|9nuk7ot7FU9k<BR=u06MWjS+9)XFnXT$U&n5Mz)pVEZm4d$@@<dWh8_BniiOs7;>K*@qS+VJG4@%7KoQ1|dM23Y^T*~1%UCp3PW@BV${sp8|Y=%M9&nyG<ruxVi2lKh2p3p0?Y4CA7Ok{z;)Ez-0`VWUucVc9f1VL%S`FzW@;2gaXdJsJxB2z3eai-8p4mg*#w%vW(@KB0amkOyLDAYL^%H1T@+m+9x9fJy=ND5l$lsQUA!g}kOgm5WH3TxOi527E_T(Q@XMuG_#+yS-a!^W`$H0UR!s9K0wH(rR(;VGa#6XL|{b_Rsub2J88|9+mrUf$bO1L|GYfe^%o`+o9?)akayF|9uD%(55E>9ch0Lh><Tz1he&;%JBf2UAKN`xlWzh_6=3c7^%0&MHtw2pK6QWz&rv;4Q@ZX{b<spj+lKjx86VNTr4aK;%~i%{3J+<OF|+Rpcy2JXEgzEi7oO(bsA;1YIl>r{)ViF5Odom^O7xC2PZX3YV?VcWCi7ns5dXQiBngm}KtB$N52WZ)E9S(_`EdGD8S?6ne&UQ7PlCS|fy4q8k)xd*`N$Y1vW;Zw;xkLVi;!Drbmlkx`b2OW&p<{hWG&<e{~xnI{{|of22Fh(aTU-uc;r$o@&`!?A5I-BOz#0kP!hbAi!eL?h>C*CZBT?$6iUuf->R0L<rd+JhLQvDyL+EW!36dwzc&s8YoxKwFpq_IxM<<b^f-p7*ctfbN!|6tx(~M>RaZcqP4Br_tsclT`~vwxp(_`zYXn&)gF9))5qRe43e+Or_C~E9?gb>K8YB84LBRe5y=QGONz)evgp<#bjEw3=1E!TwXe0Kh=C`-9SyBu@8GlXT2(KF!jyl&{v=Co>T25gQtY8Vv4JNBGk=XH>ORmu%Uvj+`W*o$pC0JK#>r$-%ken(`o<b11)I{G3r5lw)Q1YuPdPkTAP-4G$^(tg19!6nEL=aEfEGS1$qUw90rHTbT;z)uNKr$&fem%@@42*+Y9<Sk8S86zYVYZ#v7Wc^F;X68KZ*Y?y}xBA&6&rr+z3?bxLzN-cJFRV5g;rToC6_sTSJ1{7&i)xx<PRlzUBkHtro0B7x<{Zn5=P>f@yy^|M(jrK3HY9V)}xPTG#hhrm0j!eWT^I1VZG`BNEOE_Wae4It2`JPy(jXz@)Y(_*YmDnW2t5u++RuCJ>N8ly9Tal2H15b8#F4#;pD<RC%H#IMY_sBL9mZHm?v2EI@)vJGPInywqe9a~=~241{YFRq<8g=1(YHO&l52uRvOM49!vyF9X&jx`*&!ZFEYUd7w<e%aL3zz?k-^+F58<!Fru13E*1uvg=l;fu4gOTU{KOk?gm(-`TPaH)V888i8Z1EMa&w#FM%6rNN=Gx5zPGH4gUAPP<Q0Ix=RC{sjc8mSJ50WhVUfg}~Sl^PzkgCgeXnsbe$V*}`=$y7@_48zHEy}g>vOSYR`W5r%qw?i7@uoJuPhC?sN_-=|Lg|oFawqV$*T*zem%Sq4G0_jFYu`@mA!;p#Wst(zWc*Np1@OZhw<sAu!&dbcbnz<E~*|_k>A6zeZ$p6PVg@7=ykYX(KI)#b5OIT=ulY(yf(r&FevxJit|5II_PyPU6y3zkFI~ymWuh4J&Q5@jF6y3VBZRF#T*ZG&btg1n3xM5<L{zW$go6omzVQl<i>L_>Y2Q&6ZRz^*S9Hy<ZT$^lbXkJ^v0R!8(PtXr-HqE&YrlL^k>8?M1BK5Y;G7qgbmn9lQD<y8AG}4YTkA1Vz)HM#7<z%=RK}9C8r!?Nfb*nNUk0shzf`>sSbR+r>@M;uNGTEUXH(G7Z{88n$D&jRvU6~5HA7)8s3LH5jK(=0CPJmprx$OokME#}K;Mz22Aysg^?xF^2<?nlYS0Rst7miE5E1|`qJI*_;2=<CY2p?ru>I4*)Fb)Y93UJN8dKBQfS%51u)4ARFJ-L@-t)Ohya=e0ft5%hkS<66z=fCQfpsluBB{ru4Y>q3BMgLk3KaExjFrO3pYC(b~Y8i-eLtaZvo>-yFl6(|nSgukH4vYJ&`Lz~zS%q<RQ${*E7g#3vJJzMBY|?XGXd`g&EmPr%*(MEpWwMJ`=YwBj4Wq(%9lf=FBfW%|ycOjk0vLZW%`e3s9Mnz_9$Y!hw36OdCX9hq4P@7<@l%XRC@Bx!V!8TYVA8lXs!gsgKWi*y?`7#zsEZZ4-|4tSuJH2J*(@O?ommMGb0PA#@?xQqg!-|rTq7L-0xq9moM4!9Q1$+LD^}ganL$Xl$&`dxFJ+aY3JfHN)gnS;&L8-<D?}c^4?wao1>ku<Fs_E00$~)hDuqA`jF#45OUiv!P%pc}R&{l<aHWH0ALnT+9xJj_RchW6D=Sof2C5h1X^X?b)r%E2DlbAhz_Ga;ZsDiWUt>0Nz$&7TU*MiYlu@qM3z+Xkz9F#0W*mWgx1pkS%vp{4Ws5Rh=V>MPT&$-hsS=1W)8}wqC3b)iQhDa;qp&y$YzbI(O*MIKj2S=?$q-Ljyx<I&!l}V%-0pOoXZGE&;1#bRm!(tkNin0{;h1va)L~;XPwKRIxf5kM2I2aZLx!6Oe!h+bY??pf>z}9|Xpk=?x(_yG6_;V85T`(=O9%c1E@}$|mW}gK+qoY7a-QTIV;cy$3LDtGvVE*f4onv$x#g@L9t6Q|3Ep*h{U^WJe!2j`Z>#+u_ocy-U+fSm4Op1VRLli1rjxK&c9KPn7a17W+B6-ejGQCJY(>}I(jOD#B|>|ih%kWv&(o1|k6jiF<*;5U&#s6p4^QjxP$ApoKVRg?(kzfh{x{r9ZS^`QimDpiSL%%`#z{Z`MXL_WZS8yJ;<>eKYu^eyjG}ODWuiP1FskOeYw*YU1+!9eY@Uqx75=?%c^{3B=tXuXJ?XUBoj(RAa&^BMdrD4%Elwo?a+6-#rK+EB3+kd@?=Y(b&MMuWAGaT$6Wt99VP?a|b-$o+dM)t`aO!7_Jt_{Nt>QURHcoTcZoH9(9!+cP8RmiDUEbRFW=O!*b#RKy(&XeFU7QcYa)VX2`8w@m=w{2!Ka*sVuwm6DlNFf`FhN{t!FG+VOSIdpjac$9J54d75AU!Q9@e!n-_DKF10Zo$LeM1uX5_lM$n#A~zX&3lS?qk15p5y}QnZj(bjow=CYGFJus6HQ$jLr+9ff5tkOt^C=A}8`vz;0kZV6Fu<XYD=VaN}*<x#-G7YqYXdy1^PvX`)MeG2Mr<GYm`B948aj4p-0_;>H@{2c;;r@gj!&PrFB%Or#7x>>-TnY)}fFeu+#2ELDk75=-3fJggtxk}N$bax$}F#NscB%p^pHuBntpV72X(I!>GYK^yPfpcsW+|R$r@ODW;ks+3brjL6Y^i(pP$Bq(oX8?x3ZVjNNumhoGWK*^S0Otg20BHbf03jHE1~$y3EqPl8RNCsC@|wxXJz-gHSHwz*ZT97xyU#dp$D>;$-nA^O8`<dBz2svP8{uSU?+YVXw88XZT!^pS5dLpMHmwBLL4{owbk5Z8)-l1weLg~(F1qMgf?ejo1z`Ft7NlEh<?Ku7^i}5zJ9c}=Ause1>fLI)No@~GE^S;3C%uHaVsYDELyzc=@8@Eeqha)2$@9pZJQk*EmZ(d4^2!r_S;%{^7g57gXW|QNJgo38i)g3|Av{U`m^&7ql^zwbnCFnO4yx1`jpAmJMgGd9QdK$%uhb&3JE1lqo`ii%>1J=|M$`6K(A=0pX-k6RENh(i_J+51C+7MJZO?swU-9j?(b149zJC9hzX&X#g(?)%C;0s1LDgPAOy_ZypTw-N_8}Ck&Ga+5tE*uV4{05Hh<ou&ji@X45+k~xS$wW5BkS%OehX6Y#oc^Ew85YwxC!Ola=a1_p_vM%!!G~ZWFLK8kK13yBHisuHt#BG)Uv#{@!mVjcFZodroTGOqJ?cNap7K6O&YnM#T8-Y-o0$(jlQvlfT)vdg0~KX;s{XC$%v+>amjHy)6g<v=#bUHN=8IMYA%ccaOmBjb_IjcfZ0w&v)-3M58w#D7<~MF!McblOj1N$h(r_$0V2w2V{wS~?<>u^{o_dFKLVZohu%;BL-sBFU(sYtAVr{e=t}NS5dI((WOX9OgCD%2uV{UUbW;8kgFXkvQ_4cb%lFSSZ3{q8Ct~PHB8i@prYm2@<@}V29=RAu0;;X8{QZVE1Ha+o4D4HKo9SEb<>p&vDWrST%+Fsv2M7O2gBxr&o!elLCunIzR#tFtPeInBQEEN@PINuMg!6h3{jLa>`#xv4?}1#PeMPCmWKSYJgmn>S@J8;MQO#x2Y!$-$f9h?#>q7XOsphD=)*N-ynu+Vq8oIyA+TwD{iosb&hi}_6@2Mq<@lM`o3nN7*W^2Wq&w*N{i{^>w$fc3xhdve*!j?Y`agF6+=*FyU9tpFpUAh&=U5qmcUc<<XeDeyz5D2rY4-#a!FL(qc*YIb0aCUc7P01;9<)J?_aYtb9wNeZern_(+DDd!1zAD!L{x%N~cT&)`+fnKzR*er|bAWHPHhXmHl76pv<l1rGiyrL8wR4W&AjbWQ!oZCW`)R{ZZTTO2rURXJZcgYgI>rV|8}qQI^|OJPRf0YDTf#>Kd&uMZ>=wE^*UA#D3xcNhb|#h!A5S?`>y*H2G`Iy~Nbd&EBR5+4F%&BM;fic_>w)wWJu#wgBNW7sSF06XSl{g|&s)Oly+4zWa3I9!6Nc~x5l(qp4e4uBZxM{cY}Q#(HVVYc{g}+R)S`FO$auKkF=(v}1CYF#%aG4vapdQ~4k5O%AU+w&6U1Ww_PIMw4w%?VL4_5~X9*rtj6aV!+EGpPWr+G+Gz0)xqgt(~k4Cn)yPG_01Bq3V!WGwN5rp%WH;E}sBfyY)?lAQ4B|Qp-EPva$i00wM?f0=J#t76P`pBrbI<uy8r=3wpNoDdlnNHTVPc4-*Xvv!$qr%tk-(XKZcwdL9><|gQ2L1W9HvzmB^Z+fWqedT_zQfe!w|-svxdJyq_GLn^vodcjAe@w@A9#@{M76SNu^6EI(m<XboOwg&@ugWM!7tk*m)=28@&}igc@a6Xi@buXKBZKCF?yWCdBd>yW#eC=In@nw5Ozc)XL!^VPJz62U&rSWReJ_4RQo73oJw8{BC5X42Xtm@kNn!A;O2I{nTJTvEpgUEk^z--6$<G`JQIu<a?@_W>+UAKz6%kS+E$9BlT$6nkx2TQkE!8wFkHFeYhAqTn!(Dt|FNtMYyFTLMUrl17qOZKC!hq>Py!)M;@;m8p^ENoSA<%&CXPJuufV4xa5yqewP#pRxX!dz+cJsnLzER(1Ai?0Ne-D%YuGJMgn-NgE{7FqjNIeZZw%bKyc0YybOcPkPKnRnrn=HwgWef6W~H8d)-1Mb3k<fO`ts+;knqxpzb<g$=y%x7ffugbIC1DQEJxmD+g>-Ee*LtMJ+9vf5e=0U(#BdA<pGtNa@MzP@~TB>G|q~Sv%|ms!=G!}_|2}Co#Sx_2sr12oxaJ+)d`E})Th_jSnOk<z!|#_-*<Lwrk&^vo;3;xxPBE1v}uSi3wVQ#^9@psWIlKS2i>xG`u0iEv}B#`hA4X#L_nB1ld}w?8yg}8hgS;pg~e26vDwD7ZV1wra-572@32&yvJZNjueh$V>cge2AdB=?kzIv`;PGWo0O_9hzymG}0jd(*LGG%PuR`W2C!su-6dg0VKkImZ+Y<(gZT-m>ZoR@&`e#83EleubqkFzuVf&aWaZcv8Y}7NCh(8ZA)n8}6{I<F1%K`w2f7J3u9@=vshS-*?)l`OAWN;Oj4VESLi(4&NL~hb_Y)3nP?3j~{SCgl4cX+@@y`Ko6yBwwwSLJRl+C93yurP%FdKGvB?sVT(^v%QyHjTunwohREh>HEG0=a?s3)V+L3<YE!1E1L>+A6|N7z`!uOdT=Td4+I7Vdy7LsOHR@$KE)S(QRuDQ~wZwNT1F*KpZcKYi}axd;|Itr|@l8w4wO;iH4YMq=_GPj<YlfBua-~^A4Mzh|WaXCd=y=G<XthpbV1w03obeVxIa)-LJ8`n7EwCi0DE3QHEUg!>b2c_cN<UBXU*hO(--F;2|Ha$ki^+$TfPQ|BHrM<{CYefH|~C@S}R;l>{kIcxWYT!*oJD8S{;l%I(xeO1wCGmt;f@M__#u7=4LBbt=EQH=hQva#x`FV6wbGNTu0)u>qXJjq_N#Q<Fl*G&Q+N0Qux-(p?}9-@}rUvwR1ynD+Xky$QAhmozGx(#Lt&w$qvkcHGznhLl$LK!@C|$AA^5P9=7#%{OR}URwAQrwNamTc*UUppUL(+}6l_4>%i<3<$ugn^G74_Bsq`djf`Hmnindisx2=eWSD-DzOw|WvXlphd8BH<dCMb4C|keaq`3bIr+)p%NX|AYbZ;xihjIj%$V;}oEO4_C3?a05%>LS0%dLJA>?Y>k?`v|y#XX^KmZTzT?Zi8>M0jM*nvX$hW3YOEZz?)RJNx)&2QJ^^ipWhvELhH=^_U~KifY^rJti(USnzE?Sc6Xhi$l;;4Tbu(FFU~rbu&%&E+<0uB{%#G7T?*%kd}3)A4zemC?Z>9m5N;0HR+~<(<`p<hiyn9mgr(nSqzkR_>|(x)_1y>>b_`;%;uSN>8C0rIAg~F-{4LP7;Tif+71RGomse<^D1mtdoB&cS{a(jTLbAP&KQKKwd2MEFlhECaF!q_40!s1Y1YJQyDddHjC3-_goZ{x`Bp=`a-B{^Cz=?58JlHC~hGYBV0>dKWi=Rm#5N~g$$;naMhF$>eSVK>by6NwutMxByOqn(JU&}(jw#u;M*n9y~u^~Li#nMZa%~9(40Vp@_l<m6%7>@D5^kl@K*@^8w51VkU*sO)&K$AZI+fM*bYSC;u2DH80c5-84B)EGPnQuoa)#ENyCv5A7SrphJc6(2OAZRL|y#F-@1VyZ8FKhQE56nJczOktBxTmYtfmXISA>70Q@e@>dsuGFO0fsvN5}CZ6m!4^R2B62-&;wW%(U=lViZn?jTX!r3&Scgf-#gu%camw_tQ7YgC6fLkk>atYo{oYX|@=GwY!OXt%`W;z<j-X;pby4ZWn02J>R^bLr@GgvS*aLS}X7CPvz|D)4HC;C(VXi>&ot(SioV_fe(BX%Jvv6gol&Kx8Kq(B3qr*8fTzr)rRtHFv27R0_2pR;^0I`b{`ZVTwUu+L=ZH;Je2S3R*UE7&j=N*mkE2MMfRP1DDS&=pfW))0Y(Wc%~u4_3$D0y38Sfx}1PdVByV-ur9{J%9k2j%^8|~%_g+t2K=djp_pOS^G6XvZ`&k506>^H&*NsnlfW<u9}%&wn415KHUy;U%FiPbo;0Y+ZO8y?1PhqRUEvD=kS^5>IB?Df_|nyZ7%ETuKu13LLXqmg4a*pudK*#8zvcZd6E-i1RZ1|ZBNdz-7?`m(a<hSU*Gz7U2PV%{Vl3wox4etKeM+CSAiS~T1oNZ37@=E~^FmP^zJZVO@n8?f0$vP$hy|BQRM_9I)AnA~^_&J81%T{+JK{i^!j_ZXw$HkrMCpc49}s$khXY!hBJ2mpeZyrU)Lw=QLGsm+T71aAr_q1kwa)Pv0Ne4|Ha`+$t{WEkYO}XP#vom0aH2u!I8GnTm1D5S%jEWEGJ|vm9DV?+StJUi0HFY(0DNB|15c%6*U<qacxn!4SIJ{C2?_M3S-jQS_seI*78xn6IzY65+Zt%}P%{vRum=+2643==2-Vw2+6mI~V+$Jb%B$FCFEnDorX#dVwTgwTPM~Jc6k`g1h=obT4G|$wn%om8f!jY=2NQ~YNC=VP&QBnF0PqR)i8?5Qun-|ILWF5o1dOv*r;fmYWH2E%!Noz?f&K8t_8^3MNCtop674(Em(<JvEd8^XyVDRcIl|wOY1zqwdLIt4kqCg!k1L3%(Jg{bm=HGGKCK;XFdhJ%NHiGiX>`UD6BM?DJj8^M<GF!6a3_w#Cp!V-K|6N(;uAXKLsa~c*->)1DXeZ{6(Yo82|*$x(7gnt1Zk@!F6^8DaTWGwmS_YI!NK;COPt<XhO(QFnU#S43y1k5WJHtLWx-7;y6$t#DFI=d(EI#U7mIiZ_nWEYtbHJ;qb1Ps24^Be_?W2Z+c1957VAS5G_fFdzhBZVA|z~<n8gH?3Arz!(;4Rp6TuL1hzTOF5hk+0hekylWb7soPa_tzX1Gc8Q4mhz13S|V9f--9;^GLE7?<1JuO-kjyojxcXdqKX^B`MT=0+ld7(|G9LKf0F+J^|FI55IqJ@nCzAz%j`6$3AQ162f7%{U+efE33}NXB&)$%DgviN5DprRS6sljxYTa3U8HIb{#==;`I-v)ns#@N&k(&s)QdXZ#|3p~*s+VWbiBG?N6k5$XfNl?dCxjzeo8h#$gZG2s~<HZz6#4f8OQaJ7%f#})=*M?wn>4iAq>*d7M)%Mrs}d^scUwuv?9T~roYf@_S1g>NFT^5I7ISlD}w8+YYfVyMOfhJmPa$SbeuladHPxGW@;O^CZ-Qaba%;)2YMsd!3B1Ko_6q~-gZ7Cv_1n@|Wr1Owmj4(*JX6{r)O2Q#FZ7%<$frQ()mcrH-(d#QdZ)+^e*s~e8dL-Y%LIx$}>lGSoO)XB?H43T;^s%sey@Rr1E#ya5pJOb#XCTbdKfLzfiA-QgEbG*wK!H5qJjl#T>tBP(08>c5B;5Pl3GKV>hp^Ti6ui#v)NR5rkG6oR^KgKp`xCHOudBBABn}_@RFbude%HspZ6e-%*H$EC_F$k7ZxctmF?Y|<1^7C5?5a>5CdcE@nMHnM%SYATz(w&z%-69eEOoD#iVt1u>Ks`}Z<FUkp=a`G<8%<W#C2ea4l)6y51G^!ZTa5;*{hPraUb47bTtb*asZ|bqr?q``V~Wg}3vgFzWM$Hc%TE8PmCLQ~tSBtk=Oc|Gct@iL<86<$L?{ROCm$Y1*)<TYSr&_l(FWw^;`3O-5{?}N_F^-Mw;)72mpiL5oj{FUl-Z};{VQRW%(ueF{5BL24fGfaVf`X|5<(_yAle5W1zLOTX(=p#f(<xohN1Eqd=j>ncwPBmm9E(esRGzn#(l;4Y6Xc+e%W8uC8uU~r*!zKw<{po-<ZMnDi$SGtae#$2W`&qTIzQZY&BL|GSNwc?qP^yT*&w~CeNb;LwhWnjJ^dR6euT%au4w0T^Gy+%Lk@3aN*?tfT~=xzLAoUNAHMgzCM+ylx_{tK<s-)igx-966T_rQ~gQ=X*!+Vc2KxvX`JPp?c=F#b;B?P*qky-Aq`m<znxYK1E%oPBHn#mE0o3oPyg4@g#Jh;$i_BEw|HGw#4e3x%vcH-ZYRFPAkG=tmF!?K`@m1>iDCGyP~}J7LRTFFd^au}5&T*|AM6B6?FoQMM0%wTOfpbZ`0_Iy$YAiS9G_prHYwBxmyjr>oIyT}Rb`weA7gZBEDf2#{wNu%G5Ne&vNJ`=9N@e+yChMRNopKL>%}Z|nX;U`{TEWz22SX`>Y)%wTtPsQC<1c>^3mz)ZRB}HNv`?k{)#=1QY8I<NQFV=*x#8~;k-oMBJv<Ho)2Hp^9B-%9AGatU3oBi${ZgOZU!EQNAexV&2sviCSWWtnI0rW)V74!3sP!O>;KK5mn1-3oBMs<bOAgYWm{w6z#<|AfIz8<n=HFfjWB3BWbiHJ$bu1#&ZF>Yql=1?=n#1R8e26ras%OoXlKXzoZ7OG`lM_b$G7#sc~6kQ>kV9y#1`x!A*;>rMSuCC0;#%?(4H?qFA&^bf`5*rVq6oHVpL+kn3ZfWCf2tTMY|>LRQ7jZE_B_fS#XAPJ9LSNVsNiGKA?Rli&HwsqKbOQ4U~|wSh(6yTypzO3*8+JVmKl`-xNJ_F{~PLzyVteA~!U$hrq;dx4nm+Qq$?8^SLxG?$Bch<9|CK1c&tI>tH~1LOR!jeR#2F!*+?E5vW8Sq2;xg#pp5bLydk)($oc$*QcYm<be#+VW7ILfrnV;H)=R66j<I~>{j^>^aN?cMO?LKf;i$Z2U9Jrz-FG^R`V2=_ku;G<0)X$+tvi<lc~0H#eSv)5h|YEsd2R&_Dv_sS;eHXoC@|By7@QEphu8}Jcq7s--?5Co0a8249{ttvq9szY16PT5VPWF&NGtWaahb@8J9uUCzr;A`P(!o+zSh0n*E$UpJRo9by~UZ1*SENP4e@$X&%$AIFH0ptap2g&pTZy>n~&Um%YxJIdc#8Fabv9;5vd304^d3f+zS~IZO$w$VL=W8p-)PaIcaRQ}cB@vL;j|{Btv5ajPbwVtv`>>I0djd@<ir9qvZb8UzI~kWtd=H&iUpE8rbF-h@NAI%SuzfH@kvNfQ7El*T!jhxifxRXDS^Fl9L`_OjEr8E{9#5!)1Q#l%V_;S8H#R|FyvBB-HkWr(4adE%akLtL|ZNDCttvA7<v@zevn#3U^{&YJDyBWE?Rs-?Sx&rD_km|Y%N3Jhw4^o}fMCGpONfc!<lfhkexWQaNPji*5miA&%FZT!N{&s;25U)ZhCgzMs8Ud@x-R8K289fJM<>Nwyt-69fRY7W-Uokw)%f4fkhMsIx;FYBSDIKRjY{g$G8rMRGP2I$7Q>{klI`uqhtP3JB^nya&7$dEf`z-KRVa2<^>w$Pwzzb=Vza4ZGcum@6<t(h~kdJMA&K?CdcKD6UOL;Ng>yN1}L9XssA)gmb{>yajc;9f)Ef}NfL$O{YWCXWCc9%nSHe%A&cHX!cVm^4)-UWyZ6PCi)4^x}k(v<Lx$yVG=Wc!d+21ot!8N+^h8(SsNA$LUEL@qF8LxUi5m#(*XtD_xIs_*f@C_PF}4QnhH~$AJ?itmfsHa1}F{1ooM~{evFb={7Gmka6HJee}+w+*b)CTly~n^c%R`JJIMv6P(J$B8shz|4B({H-4?mX2=o1w{AIa@{TobG4ty@+Fkia>oD)6NcF3oFaR;b##IT_2JRLZB`6Wkj(*26adgvma3Tv7-?A#h>9D606aETkh&9)Ioif(b(+IHoUq_~PGmqGM)ha2t+LcVv+eG|v=!vV}7WY7Kh{ff^X4Vzi`sDJTIHyZ0(Y?`$HTdwE;;v9ZJV|$nk=@alKPw^cj*XO?Y=bCq-0SB*sepwgco;9?Np#I(#QmS?l-FWUnmn~-afKPY-3X|}hA^yqRL6MOK1=Qk9T!;^F|g3=GY~<|!;EZYz`d&h@}n$6Ww?s?B>M5go#4+zN~lo7+!FI8^AFW$<ug;4UBbA0^z-UCw%z8kszWQ^7eT$P<;$41Z#vsbo*~y=_{X@+g9X3&#)`Uw8KoQRTV53!#HsEJceamo*bS1gsu2T!RV1U&gLJ9((YF$Wb_i2|YZ0mLiInRI<Np8}e(HEiiWmP!ENWdjRC5mk(4B<@n7u0JOBQEMlI@Y^@hvT5F+j-X0j9%_<qRYqI**<;9-`{`(XzWY^nxJR|5?l<Srig@+V&5hS2!+O`|(hf&2x!gt`#H@AUYx}L1Cnjjix`0@&g^)D}O6kbH#oUx=h@fKHl(6eE9JWs-{^@J1&dawMlRJC=f;;uuh4RNdEfxg&d#J9R`KX0D)=hv(<{1*l_qi&qh5tXbSEeT#ZZNZZa?XFj@bMB9COz_Re`8T86KMxBn95;lj7ZPi%CX!s{shlub%LH&$+w_)$45XI!|wpUA`f^Q-#QvezYS@Ng8GaJ-PV_=kR!JWke>Y!Hb02gN&nU8gLVBAC9k!fP%~;=aa@h`+6Xj=U~<*5cb7^i-PhMa1J9Z}8W0$l+qLBsGqM<Oh2=DSJ!f46~6+*LiEI@gTVl_^dOHo8(bEM5*@@e<vEQEC2|u#?<MxUF8N$LV|BFuU&u<xoHt)*Q8n|zDkud1l}>I>|2^HGz*Kc40fu&WinO6k3^LCtKd&H_JK7lxRW%bGHL!N2{v?fF1AJd#VI+kVJ`e#pC(NG#=~O?GL6*Bm4^ldTn}k<i7u1gh*ny>9=P4{_5bcdRYcNg=EekTz+{*7SXHYJ@wr5gaUv+B-xeV;_Fy^Tdv(BbP5-EY`7{2va`2U*IE^T280AP)nft4x8^e#c?u_7%wB<&_6Viguj#dG=5bznR&~t@Om!TJ7DFmAq1e{ddc0^!<zi2x<u?XAd3%EG17;Pah{EQ?xu3xQ&=YU%tzg;WQEw8{E{!89e|0NcBtHN+gW1A@%cffR3r!j{rbMskP6@ngJBqI+2K+)een!0<TK1`;)|M6ZFQC|FjKJcTybdJne;#vk<V2_~uf#(#R>O1RF%pfw*2Vm+;ecbu8`nPb!(85F!kguViSKk*?&BS<;L^61fb=m;}Z*46@7u6`^jU{3R2iA7yAF*Z<Fm)I|Ft^D7)Mx8B2aFhiAi?knsOUyTW!mnG2i8r-C2_|qO=aP?Zm0(Po^6`0hYwwR+YY>8@iz88OD#R?Hz}m#H#Oi^=Z%_`x%FE(r}<*=D*L-vlb&^`kV{RkC1^l%lPzJ-(&VJea4Ma~Go_iePyAxPk_3n!l_EX0+`DC8kACW0Tx$3or;P(Lz?2a_y_%=R2pCcR<Vl1SlcgnEkU$tRAE+WkOuzu=A&(m5<S=C@Fp&h_sgWo|$kClfLBc4%bYD~tyLq0(6CAwTZrAODD6C#3c+4aC5c`pkOeo}G+q{<)Wvmd#<l#Wt32|TpA$1@iqnE~G{|^R$Mv5pzh_h+3W&FT-D2Sb(-QuOQxU8n2Z4i5Cs|JIleGjRR(&VJ}d8ln=sW@2TKrBQO6Y5M@ya}?B@}Q<3qn)BAEV&LUrvnS?hl8NO;oMoyZCZy)x_!>jE)`hw&~4WbdO}PYB|mHtuVjZ+VJI8+m>N6PirpGobbb0HeFMC?0?JJlJV)Sarl<`t%rF-s&4hp=EDjO_X(YrmlW0mvu>PT7AAK~9Z~Mq^CZej2BE4F1@HR<i?jJ6@yL)Hk_vXrlZ-0(qhJj$-3#S9D1G57Y7|bPVRwjv8*uz}OIg~3by3$-EWb0lDnal#F4G<1^!NCCo09OmEb~^L}gk7i&52#E6Q7MLaSa9%Y>4v}p3$RT2Aph`3ZL4$=<`HRQ_VmW{!NKr2=Nj`m6lqwY-(g&J=R(f9VBW_IJ?qk#pM)rjOQUf|scY(QUfJIsBc2yx+L*@rAdz9xdaU@Vh5u7RqCrE2?la1%!z9HoW1KZcBpfJcfRX?5KT@B-RvaG!Ld3jCK<syvK#0I0;t@?GB>PiQcYoxZbI!5WQ0Sx6AB~|t80<GlZF?)7pwlh#AyRyy^%*@v;^88he(j9b-G$_z#MzCt+?tH`WODVXkl`Wu8>s-axOc-d$OSrKCw-U=wBactaCnetc(A=-7v{o5gate)y%P)(2N4hN{mM)41u7OM=t^TlJf02`G`KfI#nw6kCM-<&l@&LBhbb8%9w>l_RJ8xaUF)4LB`8>U-%>`3u>m05YU7o5GG7uQ0m6f>pOG!}T?Hf;k(_gO=Rot2A`u^r$y%QVBx71VJ~|lUQ$WHQ@DOQmtHc1H1x*G-{TYGCgT?<8(81t8GZCTinSl#55*^6^1spID>A=9VlwzSlmC3mwMM)J8nv>9-gS$d65@-EN-!d76<C8=0l3FrlCNB6v>y#3Iga?L+D;6YfbosR3A3&g>s1e>1pU(Vp$T^3|A~FGXa^%n;M(;=I5jSi~$Fx3;@@c*OEXu|-)-o8yKWR(SxzsvyuAXRfg}vqH%b3o{(2@}{Cx+kvwn~`+0$lJg5utbh!GXksLqz=lNC7ke0SR0H!9irg!vqWO9+C)*5ds2iU;-B?fP#g{o#K6eOI^yRIR1>X-uZvytaD-+FRfm!oqw<WI;XWBtG)DMpYPG>OIdwh{Bz1mW4zbrWBE7!UppPwzc<E@SYEgP6~F1#onDOXQ~w(2bv)^OJEc=R<I9)-{uf)Xv&w($|L-4feW&uToY>mOv{pK=bb2fPiKn!bK9%k^$~)cS`*=o=(%)sBw0_0-C!YS&tF^Pv|M)ace=O~-RNDD(XPvX(?RDHgX~!z*M;R-f(QnHu-DUk-sk}1IJ8yJZ>Hn>=KAzKFmt85H9xJvU<IBfZ*6Y@vT4|?CJgcnst<SG7pHe$}dVTQgV+yTH>oxj?^!}~*UAmRjai!4ueA!jXi(l5Svfs{F|Lfy-`SWYFm0EgzVoT+nmfAM^jgLuUd(tP-BQ#G6ud7@V&zCJ6VyD3}bBDvWtM{To6d}_k_5?`U{Yn}T>5$KK{D02H{zh*fe<cg!W}}e3Y<>H<+I0ytOriVBTB{G8ypCS(9#y;0Sxw&Ocqn}JUQ)A24yIyA8;z7JG%XGV9jsUP?-u@RHo9;&_l->{&G^&NcbE8cg<@)RzVxLs8Ld*z?EZVMIG4~}&C_6q83~;H6lRO$E-(%qIbAV?u&8rua?T)``a?|JK}sFc%dnLYPgntwI5zt*;yMf4#js7;mP(oB0`wZ4uyq8vM8a%*w7!bwx!D>QA39p2`zxQ6cf#)Aw70q0<}x}ycf8LyKQJ;9ZJ?(<VbUv_NRuV(P}qIchHx@M(W43h@xXM<4azvo6g*TX>ev|_Dq=2MPiL)493ymYp^Pv)#%T(^3}N%i>JL;?2Gy})M!sa|@bU4KX<2bnG$dD{b&sRak}k<DpoO~GD5WnB&B};vCd?yEyt&GYG>kOiOr-Yl$8pT1<{(vJ6ONQW{X7uUkxg?RpGeuBS!r{YCLOIKG-)16>^4oaFxABC6VFkmHErbxq@;;k*s$b0t$k9Zjuur4V{=w4q>i8bV{_wiG>3*eMk^T|WwaH(q_vp`q+U6jIez$3qZt(qzkg?4XgaH%@%;lMYu;#1XD-xa(P((l=nPKPmrH~U9omLDNJz+2I(yls<j*oK^3wEQ|D#hjCP^;BB&!oB#h!2ByzouRrsa=!Z=etAIeafyT=enp!-A-KGv_LPY^2vM=f)-#`W2&`AIFDDx>=jGLT~NP2`*Fzf+UJDq_}4N`cbZdK2M>hEa|mE?+R6ye1%-ILM}&a!YZ|s%iAZG)$FIk{k17%Jf!b()umkulPF<hS15E@8?G_N!O^vu%T!;POtCWW%Ctp0t&u^GNkDjfE)Tv4DCg+WK_Cc0)uuBbPUo^J7pPsJ#y+S?S2&Nt3J23HilV6Q*OU85&!f6<R8n&sS|^6?qhqM8P_ydN6C52Vfq5nl%2Z{ZVBx_8lt57zh3-oDaz(aaFQq3V>P=-+*+yee%A1Iyr1t}0lj)M2g~6l^MNt@}8GqLMH0W|4c)`xIx+7Iguvq@$qv}YSPNze4By<|2EuD)f=Z{8)yIhA@Tp0a%*}{k#ls|3pp&A3Zsj+M^0m=$Lm;U&p#EP@5tMjamMZ^MD-zk;J^YS5lxk4R=B92(ThzIj0tbJq5FO)o&3I~TYVVR<sGy%yAkyL4yGNTo{T%m9PjkT-aSI!xRt}8zvI7t|zonK)Rd)6m2RPNH34k*X2@GljR#g;QV6zU6VrfHfOof5W}Kx$1vnlhSVa10C#5wkR*OY<zv%iWj8X|UF4RimoveLkO0)l=2cL3uRF!(~h!ZSr84xT63UCN4GRT*?~Ml&Sy8Lsv6}!&w~9vfOn|3yx|b5M;;~!-ETtp%)~oE!u-kA{tCMCb0qnMSpqRTh3V*3cI|@Q93&QdL3=i6+CVNM|Y%>DWCT6*CM78n`2(YOjyLcCOIa?=a?Kn*+C!>2sAajn5z{`Wbr1vx2~yG(*;BU)T+Pwt?p@}0P3C^)VYGeu#4j?PQ)mRqAsuEOpaAkyFTtRH7hi+FpZg9m`6=YUZ&U8S5yA9^}%r7C0)~-o<&g;)fLs3sjCb{WhR%II+P<SGf`58rd{0C8uqg0(pBVr!Xg@clh8nt@=HKH>NHYYh?y`wVP5X&rjna_no#D51}&k1gjD7T6pH&?*C*7fXL%}<%R`x5jrp7NLMgSWs?!U-Pk%z8sc8k|(b5A<%8i>`j{N6+Ql6l<$FQ+lrN`4b>e9m)v4rlV`$s6Xb1r&&)i%}_+Yao!y?YybY|>h#Z2Psx^`uP26XTq0Y&ItCu+9zFnuTG~y;+N-leQhT$C}hO*?FWtrOWB8gsn-4opr~mWYNAmi8+><mFCP9{Q2U6@AKSTRvM14vJ#zMN$Zc|6?YgGjEkyrfP#@<6wTTs`wAt=H8!8aER4?jwUv2Zb)H7EX-;z2^|z*&R#Iz`g1Tom-NKgIjSgGHx_acA$M&I+nXE0HW0Hfpb7v4Ke_qoxdcB`ww-ibZvilRsVfT2vMNCFWX%{9x_KkJ5ZByk4^NY!5l10UY&qId-0>)wmQp^^5WwJ;Fy^s<LNm%iaxn5XdZacERC~T`)JPF~Huu}a=O(h|o&1;Xn=@sW5>j(~+NhqHcs$S_>Xj_VP;!^goc=#Hts35wYyRrpVWb7-b$Jli_#;68Chm9PvI%<hg3^O>93m=2JRX4*u-(lC5pKV_Ds6dg75RMHCDqH!oI?9n^9SQ`xqKxT)TE;zmkG`@60+C*Y;*g(IHJtEdc(Ch5nk;FY@ZqC`vfH!^aei!5;oO+=v{4CZD11B~)94@!YY>Lh(XfuWTx{OPZ6wMwU;1pXbbBx&cIF8pGx1@LWHJ{SkC-XwnIq_!DJHZ8Jsso*ko@4`p~1w22MT8~0*4AB7+@mQOhJx3m@0RBAXI!@Q?6JQov%rAq44Y1ex1`|DjPIVOvGBFTN-P`_pQV~()hDdYVEuW6-YEl9Dl_0QY>+mkpV&k1Dz1Tbq5~hLiEcZ0RcfH38Dna4L%=kgog+~bbrAmgJ?raIy)elz|oQkB+#L%fPEg2I)qgnEkr^h0zv{JPoQ9d6tC4AW<4NPAcf#7?N3@G{z)&zvoRe`z13Q;KE2BN_FjA~mNZVElG>jZ*BP-(Z10>ldcD}Em9(~$KWSU}kh;g|?{e08<*Z&kb}(FCD1FLFZ=7{{l@+^JkM*m|w%1Bav8_|u`7ruVN-ezjeO8LyUR&Xn&`L_Lb$NfnC@t={asI~}rHs+<^(rY`e`wp|bsO8Igz+`D^G2@{R#@%TAzvrVA2-q}0tp6rf+7M57`SVcnk%_7MPhs>RdUt2|5nNsSjOXfvyT7JnS0t@=Znq=Q5uGBMwowkyX|7;3XPZY6ecee5k^xi7Z!IM4@6lu$4jr`=)?@;$K&xx(Sv`9<Ik^_&MM_~cQ8@G0|*Zf7*z1}-sx4|I^}$9|EsjP<yU$m{%M=u`j~pH*Io$`^WlW3Zq&loaQ`w=oiO_VqYY#EkK-My9UUXXY&Z$sLe^}9F`rfaml;9hzf!>~NKffw@=}|Ond8cCn>>5YOV8Uj&0%-5u9dN7HqKAmWXr{-VQiXZTI55FZx!k$PZok{t&>VC>#Q3MyHqvXEE&!(axXN6N-M?};xUbQ!oCz=yD%Z>ozX!~`xRg6)MK?6&v~oUc`JQ9?Y#{0Yr|WLZMBnu(kto2Sjq=Vr-jqO-ioE9SYB#zot5*sOrgxNc)nmAPIvU7+2D{aQigP$akB`Qbya+{WqEhm>VFvrm<I^hWPwmZA-V8K2SXD@_d-u+3<oYc9yCIWNWEepA`H!hxx9CI#+tP?IdIldyEJ`DyfBI*`z3RHB2!;7yD(}BHFfC=<<S@Ro{#5Edm;&h*sL8=$ev7rNt!5XPj=uU=T1X4Va1)p99a-aN=H#7@#M@w(b4UyXJO&VoNUQdWT7&(aS_pQ701~!a>R91z<4@^QbDnBkU>TiX;4w-*^VORN_&KvQen|y1wTc?OeVQ24+RsEs+=v5nC=P_0@#?U$|GU4kvJfkfkS(|SO}9p8K65hVOP)Pu`QmvsAM#(m8BX12mlH5Pyi?*kxxY;nK%uTDEJ=K<BHYFP-Mi|D9TbSW|U!IU;tnM002M$0J8dy3c^N+q_$)a54ZC7Q&3@CMVu%~MO9cCMniSt<2ejHyvaRbqqr+Wr0+45>+^kFa%2nKY<)2ZnPj;PbP|jgn882oLR;9HU+M8Dt4l$~3|z&oMrmloVAQzsy-Is?*19xH1R12qr49O7lbB=e-hKqBDQELyEmwO74(+0^0Vor*{5%*De?(_PjlcsCsn?@qI)080Ha}JF^1EI`q8M2n94L1ML!l(xbxABGYGMXWMkbD&GCfuEv3*R<A!~P@YLGDGrf$-Z%&QV@uJPC|;kxeS9z;0^9^0b&d&oB((|{7ow!lOj#?5j9n@Zs_q!>)4e68n;0t3Y;e-zz3l_<dZyf1cIk+zq(#zUuSmeyd?Bah;-Fb!Wa-!v>^QPsyaDBistjIb@}D(jAGV%etEp*wMK|Dxv7eq6q`dJ;~dKX<JW8V7~PCTDJY1AVQMhb>wIu90@qLB^2htYPTY8AzOBi%mHc09F8H*yIZ@Oc8}m=T$Ciru&k^L9kLM+c);an#zXCu=4^Hsjq0UL@OrVtUvXxxxYUDAO$n!&d%o@bnq#RRyRldn>uoMk=F4}4A5%v>3*Y=*}&%jH)El<fjD=rGK;%eablvG15Ln6fQ=+5!zC#*OhD>EqwjgsN@=tWaXUETMZL2MrV*Z(7m8DIi9%d6uUfS{6oNakKMRT=LWRa5ot9=Nf*cj;!G;|i&wl#?dJ;lw35*M|vV1706P3jdKtn+CQw4H6v6d9ZFVw3C{mpBv(I_j1Jz>ZP;;bA@5J>VkYX_vfEXl-`pz1WgwuXP7AQz8G?TKjv=VEX?QkpO^IPN(^EvbicY^!vo3#o)P{dHn`?qpCdnm?B_rqb~wLbwomT0=z0?G@ixrtoSGy80Vx*Hg*X`;siNH?GeaO#Bq+)9R`-=qRsI*_Km53JF#Ifch{+?~WWDN++{hKMSyZ)RZy)flQKBfQQH12m-$?%7GhcvIE6kcc5k%!5C?GB;F`xD6Rp_56H+YZ2<#UlUznV%jW;@dy(!wZTC@=S?^;Q=D*ki#bB!+hD%$6iniZq!|!tn(e!CgKT>NzM&}3d;6CVMHA!;w-=p4ZBL<i3?3FteYs*d+MZM1&Fq-i4aMmKs4)`SjIqd$Baz&JhT0%2jGgE2`9dqa6E-)CaD&iUPotGU~?fg6ss}@YCrY7PTW;RN=(Ub2aI&2nte?!YOnk~;QCz*?w05rB91#cCZnzS3k^7OsR!ETIHrDobp(92nJBi91Uao~RT-&0K6m$_v(8hMsf#bkPo9#ZNXt+FUakD?u?3d9*ZPZB^mzL7FDYo&9Xi~Bj7^KS63j382ds?~&K27J$fs4~kj?bMMm$fYTIjM>ckYHOH^UZHQw5+$^+ET8a%b6x|+afd2~-b%q;pq!{bY&)b$Jm2S%Jta|2pf#GB-R}Ba(1i2^8Ctt?0LX0hti(9E1YfJ)!(;O)08Mqwzz#&_H0cnMLLFD+^KYn=3=qK@C)EF!y2^U*wdN7Km#Zg6ik(zv)MYx}){nFTQA@`bMA>0uy!=6oI%Qg8IghS2bvVXN7?>}m)Z8-6R%R$Bb;PDRKDoMd2O0ZEVDV7<%w*&apVM1PDbmHvQ&<uRER>UZz~;5QxNNdC4tEmt1;51?Jed>`ylJQ;hu1O$fd!cz%ToX(xz<&f27YK40I|a=os97xE=;hPjule{N4D`8Nke7gFxZ~yzwLt3|K{@B4GAfXv7*0ChC<1|E}VfsuE^`p+z#mT&^A94q7(@NN3@S&y>yNoi@a(=)C%`rHIMhVQ79x0TqU%)<M@mN0-02Y=O;N$*v4d^rOO#u?6Z!v4(>MoQDY(d`7ifl#|gK}*L_aT=W81i&l+6s+AnZk0MIO5CEjUwK0*aPL%I$%Qqbe;+Bs$SE`Xy(?U&--*gTUqWLIlRY4(1!8vQ_MYpLS!$++=FoEokUbqikke6Y0BXc6d%iI>#YLX8qItP79QewnVQ*YaPzyZYM7nDHETe3AS+ZW*J1@W(m<lOnliV9SC|xd3A5GZTL;xM_4SAkomdpTr@OCS*GpEODZQ%fgBLQbPwciMI#p{q05Uv)v7EgOY4csv09uZgabXLmeg^mj>DP6!DxFLB*1BIcE5YpARBm87Bk?R)7kqfPLwKUO}xoMrrOrG>&=;9lLxgsV^?abli&v>QC|Uqhi1|IIj51`XDT6PK!RA&0@=i*MnMELt$%dtvYq(0jKGLG7#bKvBm&P0l&zIAhg+q2-y22t4c#WBvUa9uhN<_g#xzlMs(#4m<kW6e4ybI3I^~2$3z@Pi|u$kSIH5=c<<0TQ9PG(5$9Yb#wEEpc0ML4f5h3C-G&(`_X4P1Gbd*_XXr{~;fw?>QI-lmE#`E=tP!83k37xqYpS4`dLS!p0!ORT1o~UE#)70V6gfTgjAW-K#Tyk(u4>~(@!hoLxTKZ$dyJS9;Bo4ppiA=Vb`i^RnLf%jewii<bYgT#Jz3z<c|SI71uJt3d2@S$FjT%Y2Yfe~(J#$4X@YubN1eeokZ=X+vIsR7^%nsOx9J0b&Za?`cc4g=(8W_xY)?J=cD*PLBY9lLtrs_uCl%Wo3sl+0Ic@m3KaX$mp^R*N{!c3#YKYLhlR1jxXD@lGd6CI0LZDs*z;9!-6U;zhS=s3dB-c#5@~?~4(vGO|6VEm)8iew~PnUZ6#r@=`Hh&6Lv)SiE$M;4Y<{b5Z0@NB~2ytu5v)*iZd%0!P?<|bFP<Ow9F5D>LZk@Ds0o)qQBIUIhN_FWh$Vh;wMcunQi&O{)$q-&>bERNT+yDnv&_c|WD51N^upbT)Rd$*ayZEb}3EvAgP|>~9XhIqy>6^f<a0b)#WG%k#)ba_Z?V3-=GXIUL8+!A7U3G5XPv~Fg;>(;-KX#d=T|-0#pX2m{h?X4M3Ff}y`eV;ANaybk^V%%&DPHyak)g}N%i)y>QRWUkf&4Kq9wSLhMb()oV6OCaK8X{Cu0MTwF74$gQRZRAc=CL+&#5dDXWWQzw9I;H3ZtYXj{!9-US7?i7L^{-(i?}GOR)*W@_DK-krvPT{Ml26&xJ5mKXhmN?(1da&6}?|1_4JQl2z@zCIj&#`zVpWA{@4Y@@lr9#=gs=7YvxT2Jmz~SFs#py)2~`!@inQ%PQo%f6nG=LLkK^?8zaHklQVWyg>+jk^+*k0_MRn5G-XYE18}|FC~6L5JyjCz!lt)^_b@3YBJl#EeG!4`Ah`na?)c_STuxI_{5yCf7ZFPd<0m>UjnPRx#d&@TO?s0`1$bb6_&`w&+r62&1o{}I~}z=8<~f!Y<4jD1u8pnYQn4xw54{bYAIH=#^;UZX6;?n>i)ceJC!3MiV(zF7jfYg!ct$*DP|w?|J&~NP*>TOrv*AaGy;&A{X3U(&4KbMi8JINM(BsPq$KDuHxEOQOVnC-4H|B!>3)}ajTFbW!79+!CwLXBZh{okJnjR2fUTggr0LlXcXIfm3kdLI1F+VB&!(Zwd}(eV5T2HT7*e(=@&2^e3N8w;^v#k|PHzfG$VUpw8F3pgnwOiZ{Er)#yelK+@uOBQ<1wF;B-c#c4I%et^v&gl3%4d7@sp;_1m_-)orER&#oT{3!GPc0$Nv!iNJboY9ynOcHn6R35M{1uyCd&MGw{HyO0r6#YE`RHWbQq~<U)wTZ{J8@sK1G?mJYahQ55qsBoP~I(Qd4yOOUSrj&_W2a;3_QLPV2XvK~r(8HM(hVK=d;{9#46s3kQ2;=3$bCEIZkPjD<iR@sZ8ipDi>DI++g0>+jL+hnB_0Y^l>2_pGes+^qcgQ`p<(Jz>dtwz2?Y-Crg>+^&R%CdGAV`KBW6r-$hK2(<e18RES%NiUKHF1~IL(rNd|AYujhMjo#(&bc))C@{?R(*uIK2g8+0V?wdxM#QF9y@`#Z|5euIa3NxB?Hifb!Xb|)fyBFRd1;-AjQqypFI~z1qRJj_gXYlZ@pt%=H*smTr9R8++%rc5rwo0{KPF?(pH$!ti=0qeN3v!l%-6a)z75i0(Iks^?*nRPo@=C4GL{9MIArGNW?~MMznVJS<KIK@u@FAUWA(`Ql3)wn&~JX8gU}@4I8iP#;orVTQHq34R!KIbxS*aKL%{vJY}94T*B}2Nd;akoK06$jamLh9ObqnfV}Rej9c)3Z|fo!BQy)e7&h1tk_gPT9RMvS<J=9(-T>y0kiV`1?Qg<UqEU(y9aOVooS5S}!w^2Fg4?(N*?BJooQW$ZP{gOWVSsNl>@K$ophldKnEzR5C`C$dqnN~fW917{6HaxE`4)_aq+IaQ?CqNPHyPiVNDQ~)ptcWa=%0ars+a-U_nRQ>6uI;VOzU#3o%cbA9TJf4w`v1+UeCji4g-QYU+#b$RQs}af$jALVrR#2D;{o;6COl6lrnZLMF!-<ZOPf3$`erfIudy+W%CwT8wWLZ9Z#`Pae;Gx6~hm_9KYn%Fb=T^OWSVY(8gI$iOJ^)FF0c!$}kGbjh<s32O%2)EW^&@N<{c}XEwQvbB1I=z_#0;8D5(Vw_k<+GBKL~H~obzwVmt$Xo&t?E3?Ojf<h+9khev9P~s3E%qBAhE;@u3V9<)+e!yp?BPz0T{rg}{ixkc|`G-BHge;?T{5x}>96Q7_T@%Bv4<XI@O+L&;v;b*hqaVHRi5^(O0z3^UU~y&)7t#NP5(NiSflYAZ(C%3bE}-|CM_SNa4tpTSm#d6cOMw?@gmt;lP#}5JysakxPPJ)VB+!`D8gh}InIkO<>p~M-;gtK?JcRxT5DVA_#bSEymC_6|=`(3(EcSzWN_r)=8229xCM{t$A}%*p(Oa^&DW`OeS_AA?NW^L<dL#X4^go|XR`AnrPVpVp1yZCWhn$P!T)?fMklXySFQ=4kUY+49hAWy35YG$;2MbEOd-JeSc7|g?7lQIi@gv<>Fi)w5Va(t_JoE>V5=Rs<W(ZMf5ww{*ThWO<ms_F-!fLhts*`0}!G5hz7~vxkW7o{Mk@g>KZHoUj6~~tjKs=z0D+%fJ&vI-OeJ`%~%?!O*N9|MWx`SZ3y>f6P>E&BuM<!~8ha_ttV@q+yND2y8$zO!pjF2NEzBUfp>CQ;4J42mzXLlvgu-<!*V&y>ZL^!*c03wo**lw&{<t6amlBsDWJhLe5coe0S4iI0Qq{=qZe66{sgcko~M5u%==s;qtJVq^I=3Y{~!@$+YQ`cMN^iZvg$fys9`@dn2djl_x5M28lja&nO2aVb)6YO3{(KkN!ZvZ53A4Ae{#7_Ij!KC|O-CW-+SdqvYrFrMsRZ(f=U^Kz?#+B;;3`alN*hpuA5k;#-9iwtq6KWKSD&DnOa_e$r51v|FZ_*jC;0JaajWnwQ2TH!U43*iED#9XeZCUC~Stb3h_{58`>7-Of=hVUa>V*ahL3~~M&Y>O`J<x4K#%@R@%bgh!oZ~oVpTljdMq-Cyk;VpdECBELQCiLC1)i|D13>A&?peI>*#T<J`N&nNHaq|+{}RRVfQE_a!rh>kyZ^N^)lDr$fz@DS6X};~Is3)Q-H0?P^kJRysEL_>P#5+bO`2S%@8D@)Gd8_X<h3VPzdT~jcoGFWvT&jj<@#6czmE>^S!JX&Q$bW^WtM{}?skXBh#cLCFbbcIbg1E%1YJXUDFoW~7Ukzt(`Q&F#V|jdc_KG|OMt}qP|Alo4Ym6~s`bB0<_auxm{6V0xA^Ji`OFeg=o_QYjx<xr>P<CO##yl{UbQ=P3ch2H#F||F8S#x4A5F!{{9Bm26y@|T$dhZ3XAt===xtQ#0_)l60VHJ`FaBmR-)KXRcvf_)XotpVIW*@%&^ig-KmudKa}_%o7S7p4ZWb{R`LG>9+vL|&cCOd==CEty5x;tg)^@-qeeVJ<5G$pNAHn0Fl3pCt=;IJJ1=L!%Gl3rpN&wLwH)`WjnQCE3V!-?%WyCEMb`jxY!_N&1J7j<YS4-Q$kQ_5hme*c1#2E*}co{bakLg!?K}?Hq6*CDsf_eIsC0+e1>FUL#OE9yX(vJl62rmeGj8`+TzJtv;*<MrnGyzwBE{vbXxz6SBgmHEP_Qu&X3kjaQ6BZU@J-TUYr>3YD%nWWR+wuZ5Et$eR&`Dq^kqq{H_C4xMB*S9396)=ay0xm#gGZT<KQ6cjV|pF~-;4rd=c#-!-ZR2xjjmtgxmo|Y;e6#s78dk?12Lf8W6Vpr4_h>D+pLjAz_R&LT*`-RYawJ9fl;1drcA(O5PBwl`udcLJ~*w7E|W}O$7ecJCj{a$aD+8Iv4mti2&lh!jKJ2+)IudwpvJDgZst6v+d^gP2k;wtUdEu}94OXFlg!%Gi;R43cMT~SMx|mSRg*Ac$TkBbLQ@4`8V5t{Vb-TjM~Ss>^?u|KQ{-xj40LFMGirV0SV6jGk5ZHnI=b(*a7~jj+<O9oEsk5<A6rRMD>RznyWNB^kVf*{8eo@m_FF>0O8EJhQ6psC7W|_pJPPes-5&KJ=G75)S%CQSha(4+V9D&(o^G$`PBt^I8nzPMeN#Z{EE~r)-QJkb(L9d;&Mh^THqair<0`o_nxhmIwPNQFIJygCkI$$%15GQOtq(>L^R*tz7TZ+V6B@$2XhMI|pCc;CImE-|R|<uAsYPtpcM4OG0wtV?ChEQC$syk|)^tT8d?QVkmeivmb_#$D4~zOAxWN+?KipV)J#`k+Uijw)?0wOyRF&9e7I?kuWkP@NrAsTS0Eqc72**?G{nYQi>3Ok=c_8Qr4V~)cI*jHk2f#CWz_&9nB6ME{V<VmTS(#);`^_te8_?r)_8}g#r<Tyj4!Yhw5rle^%QKCxc%X-7f}f%{DtcMehM`W;4n@?Lc#;c6N3<)@EdowJ#^J7(DM8u<y8Y_-QM|1If{0r5pZgMLNSl8fW^uuzO=t244>u_pj4xJoJJ&<(npp;=tjnh$m2o#nV?&{-lH#%z5D&vFY)HNo2AOwgf{_W6jUwhoQi}i^E-#1Z*W!#;$-@C<+(<Q8nG^GbjdLav01dE1K)s}5d<@tP5NLuy07bvspTe{;Yo+xjsAm+!v)ENnYTV~mwws;^3Z=;~vIk*0bp#Jg)zK*(xbs}vo;Z)y+TFW(6&KZ^0GdLjW;PQWDCBTVD24|YViBIL$6qaa@j_C+0}}n`JFV-lhcw~~WI-Y^&AP@K@Dw4M6`6EI>P3QrW5q|$>)+F*1Fhd9XvpP<80og^<ud1b2TW#xA`wCGI5(@zxK5@@uW-!eWM}Ti-a|ir9q#mEIDzEhzWSn#yrkL(Xe@@a3V!|jpqmt4q-Qw8pnfj#_3SFu>41D$lT=vV3-AlYIx4`chwoni?~#v-Pv3d{5s5-ZBOy-s7*dQ3E*{yWBV8z<WTO~8&vmaWQv0R)tC9me0p}=LW}LcmhIl{8a{Af>*0jHL?{xisKXUqN3@{Wprz7yMQPnH-MwWWAQB1pZv)?Dew_h<2i;r?;Ub(n#r|sti;M(A~VN%%JOrXyNV~Ln52faUH`!$EU(Iq-ecbqad{ILa%0g7h1b!=Q7S{eKa#|`4!OpDzYv3~=3sruXR)cvW}`F<8`6?{P!M;D<vj(=(Ma5;keaEoW4SrG!_N487JOVB`k`V5pHpkv1{q8CsQ57ik{e-orf_e22&<p(;z07@~lZrIqiso3h4E1I{z6d@W7aZvOD57LvStmMBJp2^a(GOm*%o>F!1OK4+?tnf|F&IReaj+ZH&5--7!`yTel5=ML25)9{Z!qnr@X!Fc5BYH8G!&PbqkMz`-4e9j6z}s4MEuz>$Psa2o`5fn%%>iKk`?evgMdawd{3&IhM4H-*v^G7pKSetznWlP{LXS=Mdo(xdzp)a&k0)hb{D%y$2KY%kv2l!2W!<1##6f81DkAN;cjzNQaTbCwv9d8s$5BEBGOnGq#g&8*>Gzs{wV%(6_}5g`7vJ3IFG0RyKIkZS1vl9dp4*?ey3I92|L3lUXpavim;)vII69ZjsL}%-&$9w=_7~yNeUf~*=`%9Z7EEGo^u6_7qIEePY|~Gp<#h353Y=%2F6ORk&Ru_CX6YHrgWq8|5+9cM;&%ke?`=-zBMJ}G`6=)DS&-cy5_JDUG`@{f-N~!7Q+w_eJo!wqn%%y`o*s~sUA(lf8OVC9I|TgSlRO<Tc|ooF$u5I0OR57vWGU9liE;Z@dQo*{F=JVD^ju4qg@lZ*`+=nGebP3}x5x7GPr3=SE3)sICDNOj!3sN+FX}?R#%>6!`C;HvCADc-Yi>c_beXML(eH<JW3*E?^)#;_Pq#75hHAY{2XFi!<~=E&KME6$dOSO^G^k#LDO^rTN-cmP4<K+>%K475{r2dxV=m?>VO=lhc7h3vNq8Y5?Z>?ZPA=0cDS@-P?Qw)7$`j>lG_WwUi9#~Hn{7NnXhjW0xtd}Qe7Ap9cl+ChO|7S3XJV9y)%zpXcWG9R^+KQ&i*?X7&-wYbRL)~Q%33PQK;!K>Ol{Ob*@!^|hBD)L5v;;f$?7H`jWg;*Y(EP5LuE8k`vlBIF$orMu__ridIQ3FsrUlZRmY!QonB<Y!9aF#UKESAAyHpWJn$b(QVa{G+w@8wqqmk6Ca3~JXoA}sY{42H^Jxj*H^u9qLAx1HW|%|*PO{Iphnor=I9y~>^Hlpv@U;4>U|E>-RoW(%?taRnxe=F|p^{Qaiu*Lk0$5u0g1^OG4EUsxt`q>wx;A(`=}6{_Y@Il%!(Tue3c$ezH3M29LN=v(zSK7mPB*F8w)cG1Yaky)X!<Y7x}^z=3>Xl|5=9Cdt%hv)ipk;cae633iG$A*@#3LQAp^i_D90(as)c2Z6lMv<5CVYo$$t}XQykE$tRJ1K=!$xYY{5>~2M-jA)Qrprs-=2+jme4LXDT~LAVT@UEznfd%nWSXq;9lgT;TxY|9aHRZa5@32YJwvxs;>XhtqUUX;Sd(L1DrBYrxzgE<5e2e*eC5vJOLbb27JtxudJ514omW)F$#n1tr0?a3<+c9%>1M%Uuk6M}5oX&>w_TkndJM3;77`n`E5F5PXwK6V#+$A&0Tf>{HYYs94zrza=@CJ4G;h$QEJ6)j5wbEb+>%s>zNnq{`n4y_%dP64gE4?avN>vQ&y@hbA6YF?MXR@g2>y6f{>D&R~FHYDN1L4urbn1VgGxjNdsb`D1_t{z`aCqi&)0eXA@R(+BtZ^(1Wd*v34#Dl7Tda>B-I;YXP-rN@XRYDEo=dzd+0B^2X}LEb4Bm}hge<uZsFnifgI#NA|hTey^KGuN}iMc@gb-SY{CUb1E7@&;w1p(*NnMGdycv|QDJ8Pax?FPGoyR58a0B&I@Sp``GsPussVLL*gP_m4@>&u7G=$!G*|ie<_QXSX!1dp>i>7d35N(#%uagh!9|FjhRnh_z#j$~4PrfltRxvhYM*9A;Hr0E!2(b}TVfF^phSJ4NEB^b)t~KR`UQtdwQM61t%5`}sNL+CHUJDuEm>`g&0#Og7kGAn2v;vGTVs#W^KIz<Fd6;Ch0ZyjJ?)1fffW(EV_2JZ3#bFn+d^OJ{@$s<Z)Gk%tYc92qo2Tr(TeJ2Ee(lSk|CVgb^0v^OBPDG%YIQD(u%!9CGI%~P2rSO~TlysGdvAWBEcg~GQ9I<N(!OJE9MAt;RTIU!U%5qUh6sPv}8CevHT-A|(g*1RzB2I0E@vPuFjh{J+->`L3@NC4IMFKkZMN0z@>?9gN3neFVgN&519Mwn_g$o?u~z?Voc0zhy79V((nEyx&DE~x4-HX&>7(}8k=3uXetRsCfH(*;tr@dzB8=Air;ybsMehG+6J?Wx@BQ{t02e~yv=^O|<|)Yhw2IHs+*p?aor!3qve$}vghZqx>3J9c+*Mue5+q*^xP&zc68M&)w72)#!Qi1=HHnEl$6_Xw=R#dH(3>zQG%s;D1vlH+szb*c4wM0HrZ1&>+KFN&WB26Z3Hj6;ug9p`9|AU-Ua9$e2u7)Sd2k>Cqo5<$zTAx#49bc8E_U}yYl#{2W(?N^Fuh&ujez2a4v|7{2?vp76!9<+MOTm*4cd?*A0R7#Hxjs2=E$QYi72QD3|LE@&-(lm<z9ZbE`WYi-a`2BoEcaj15<xWO84)PF!H)`+8(l6b29gZshG&3ZzdQc&OBAV#772D*qGuRz*0E1))ImS4WV*tLGz9NrT5FoHa53FCwzNa&W&DyPcl}(c)2thngXNDRXuO>WGSC}nR4gB5*fSbZC$(o0*c<WoRhDlDv#yWRGjk@SZtFS#zB7GdT4+w-UGQxp4?FCkW!YES5Tjke-W+P9AfV+7_esSbk;2hg*LViQ?L=6DaehQ%*i><L}4@8-6E_|4oJC|6Ebk_H(K2-(ME<&fK1&h#KQUi6o6l<OCrCZ7@5Mjg4=c^g_CcvOw$#53A<@o5e?$kz*#d@P7e!<fT!Y7zgc4MLzaa<`$B3Vt`$J6x&w}9d!`)g<Spvr`RaZu@QghG>+<K@Uj33yqG{r@Kvd75Eg4q6>Uo`##mTlG<1aNd8tlm&G~fE%a7Gv<*JigXw0kboYK%q^2danIYZ1@s(*%$2Lw#S?Yb0|0q*{A+-+n;lU0(4C#z5-+`6{yS)nC)qewoklyZZ=R|9t|5qJ9~byOh>N?%_`l)EwCk#i&|>HTYu3e~$YzlHT&=2QbpGmiS71#GSTi3Svtpbu)J3Xm-<66cVk};QoIh&p-XsG+bN3~-+g|~o4dR$RjD3ZQH=TA%sqAq8B!sQ(c-v;Ml~e(N!vS;Hqkf6=UNCCC`x!i$whD8#H(_M!Z=!_;k)ad*^s5-iqOl%}%vV41@EROzX)N%YbnahcU|U}EPe#xD2Uy<X=C0t>lz8k3waC#&tl>7HV>IDGKx#194JSqHGFR-ntUV>;9@<lGSJh5ueXf(s1}Vl@dkqI9c!DMEDf=a4B$X7vaB90LWci7jL~Ab53HqxjE$CasM$H$)={*#WQ>41E>)vgT*@EXhaugEDVYK(onTU8gwY3`qLoQXz#t~DkJwm~)t#VbPna7cTg>r3@iip2=!r~BQI<DYt>Ud|;%O869X1HA!SfYqWOUuqX`1u4uqn{#So12dZ40h&<1>m)0)PsSk$rGKvR_HC8G?gDTDF;~lGpRv1SOnd@yiqswKOi_H*S#-!U)KQ}V#QqkDHPE4PTdXaHdoIvT13~4)ZqKwTYPAB{92I0k=*#7T_YeOiiWriQlmqkYS$}1cf^V{%dgVRNexNLcuQuD8Bd2z{;@LE**qY-1w07m(2}m|aU|=Snk4}4Byrqa=CnFe*Y!*$)Fcs<<=out9E?5c5T3A5B1|mAJb~Z^ba_zJ%3`LVXC`$*DMHT*wuZM#<CI0h-v->4=w^@T&<h8>bLbg=(gN3q-SWD~v{w1R#G2binA6|D0&;C6Yz(aVlwTvHDuoU2DRg$IgNM@CpgKjMBK&?O>kYBnzD{uks?4-5evHW^yj?u%{YEPXHBOgrGEo20hWR-eiiWyf8Plp2JDi*btFYd@(ZJ0ws7w}^8XPxE4qhacrlFE{b`Tb|D$G!<wzOj+Pse7&pVKvHy&=v7%my`jx>*AJ&rBg?8Z@q38tg_XCfL2iftpl&6c7f|?Ov6#sQi7Ge@$I16tci;aFq!%m24@L134GYXhdGQng6<n9TuD&3o=fTDnfwAR#e@jg>PefaL85i#ZtWbC<`Z%n`3r|GRw#M=rfG4J!#DqU2?@ko3Y;^93IgSUOsq#Ru*Gnj4~;sJ{1nP4;`@sND3?ujwJ#N3YnFZgnu~GfMs!xOVk&2KZ|c+8x`;n60A6)F~K+Oxcl=4A*_LecnWY>F&_a5iYMmsuqL91ig<;Rs?vH)rVF!N4-70AeTA0n1MMlMcOhlu8)lRLo2lgfDU-fdmeK088-WbumaI%qD&Ez&DSY;RUMI($mJgTtLBtT<>POX{#VfPtjVS1p{<896v#6+)cs?%Yk%lRT2C;6}>QxeiyD`J-vI1~4O58OR0Za>W@0`)RmId|Dl)};=c5K7YmM(C)duX>>_(yy4)$VfhO?Z|k4(MAn>9oi)NTl`DRXt%Z3|keiSd&z6P~&37)F)7ylS|h+ehLa%dZgct%~7{KKLTQZ!*IqK^v7o$kw+Q0{Ktv-$izr0XUm90O8(mr!yd^ac>R4l-<#o4)v{dgvMYfYno?BjXxJ+%PPvMXtZK$f;K`h8u?PL-^t<%+{`+)rr4ibv8DJ7B7TZ|8McCWC9D7q1;_L9T8~Deb9>k}Gf;;Y<>fl~9#t=Fr_9`4tLv!;>bV;N4{KnoVw0fiII3-_jk{W5pc7d5$CUpTKk+?<1IFhQkShvZoeABxCZe4zzO%nfMuaU_h*ZZ)@SKBi?sA#(B`C+?wo`FS4;rM4xMgJ9P#hOY12l*VtHHYg~K0HKz7RtUIw+2^fm8uATr8*ydf0iup`Rs)uxd6z+e`;ZE|Gk41ZM8Vp*V`8ACbj@jrE`-WiC0D6`u@Wj>Wi{OJ_T{Ob<ol_3yK|n?mwSpiizb3>)O7=Aw|7aD+l6aqa()y=B=I@Q4b0SyEaD%44<K9({=wvlwhKiNvJsNX2d0DH-`=lIDABZ?jd3emuiX6D7jIexdB;xE^w#nOB*3W4x|c?4RbdMlFxCkP<*(R9`snB-aMzUC|Rb~*|0dc<!P=cLv=780Ic{DyAj7xW|txvpwL5ekGNeXUBZ3Xa}f1)EP4nYRYLgrzN1xIEX0NMR^YdTK)3*SyG&~3m|do#RpLEB^%YZQXkYhp-+z{QMiW%LhN9ze<O)=Jsn@VNm(@=Jgh$)EjanRH8iW<5j(s2iud8;_TEm7RM(uSm?vHCy|L5Ayvv=hO;j|RAidrTS_>2qb(+-b^#zf`_wlXd*YzGLLu(Sd@NtF|*&lv01O-RuGXwZA0=5{YvKA*NeBZpaioMr;M>w|YRma*dhkCN*=8<+6BZ$(ffFLx*TlX*#D!o<mY3RDb6O>3^Hy=>cigZc=V;D_|3`U7cC_~T3S+x9Sy4m-<T|Jp<fzS9xmweDIH`Se+xBn59tE}OGt-CV*g+TaAYIEu89Gz92F;u@O^yTmT)0r&1-jp5})LX_L{HMXc~QwqYcQqGmpTp*NM&Fnt-I?pQey8%(dLX~EIQW6+zELp8F>L?UWP0ME$hQv$$@vavYPc_e0Xy}8*9wdQ%Q|X(3hKR%A7E|>lBih1?I-<zv#ba{Z?q|$iS|yJAk;iT#t}_D*)0a+dRzH3+DAdf^Y=Sahxv8(JO*jg@zwN=6z^w-)<PV^WbW{?|L%Y2Z=Mnj^Ta;8+3thFN_I0>Es&qmUzmgPyAJD_#r`pUs9Tj}4umJH?-Mo3LKb_dF3daY6u38|US5rwC%7I5fF_)>4r}Di81B6tXIV|KZ1HKG&VzcS&_7yP5kg!b`*>P{8ym^M?%_if4BeOAZSk_7Mn=$YVTa1=u0*z6iFu@^qx*xTpit*ITIG_@f{fao6ZzR$K8I)9M1jKU(xZl66ha(!e7Os-F&?*%!{P2R+t7+$Gd!u>yiAVryBQOZL<LrJWv_@BRnLwi&JGcDITl6!`cr%g*DdBzvNz?&j7!7z<X0f7R)P8T0B2l7Am9YW}?PtcH9v!>Ih+m<MY_Qj{JFaF_B|n!9tYjko?`zy!K^f@#6w63lLNfv~W$_~8A##+iG*D}#w_UVn7<p2A@tD%9m-|?V#WM^$xNHDZBvc&lfDb7UH(Czgfvy<>U~Q)^-IBIepQ4*cz+yn+@W||Y5uZSbsQF4usN;-E@FUb4$J$j5R39C>vBgP53cSkqD#aHa&=u(`rF5jbAS$gXdA(*PYkd#yNrZL=uB!6Y7tC|9ImR*Y)Cs2nPTaU<A?_)@yA4IP*rokOZY!cSM&D@3u&ptLQv1Z!MTg+OMMr&+HWXu+jx%nH;=<+?2O;N4&ZjYga#~YrmGtPZxYjzc<;cQ{YOE5#ESC}9_uDE#i<>)RH43rZw9h<{brY{D%Le2ow(cXw2S{9BK}+6T1@V9pLL&*iAG%HO3z}>MVZX@ywQ*Jv)OOuB<j=ay3m>fKtFzu5iYPIp7-KC=uNnPpt%*btNDehkKw^ki!Feb)H$k$9G3Qyyw>uWT^od4S<jc1{z(S-Skwa=Yy(|1TR98Vs<#}OApd}oh<(5RHBE@__x_+IDNBR`{lan?oxP84pTQwx-*O*{r9vvn>O2(8<p`1XQo@3r~=*&h4pc5s|{wu=9brPLBS}bP83YYhr45<?H>xv!KvIrEaSFEpatd!ZW5|^1|t5>9~9r1sfIUkXh3fl5UG6@6aou8^};@*3=HUp|SMg*?t&>rSs1@gWVLNfjX9`MPMZCDfr+KIV}Gk3RikN-YR2hdcPFY>v@OPe$mzBLiC-Hlb{X4`|9tX@W|LT4OlkVnTy9Cx1N!Avk`jc`x=Ojn4hqaOYclGQN$RpnlF1GV$&Qs%4ZR-EzzM@8f`(0(KZtDUHoac*vC@S`v`g>{;EPo*ZMEVBFlTZ?wVCM#`0t$K8e0Ux<NxH@iV5>3L70hEPLZ#pXX9H!yjJ9#k|K0IbdK{bPAK{!E^J9(!s`tAb^qEVYq&BAvyj-h~{4eo{P5jTWPJ`uR-Sh#zDOA+3?8x(%yS*DOdIy~aaZo;w1ODez-+Hz>znniDZpr;5HZHR?j%!~^1z`9$E3Ms$WKtkG>8G=4wx_>}}MwDoc*+hLIc8GdbZSgyz%HsaF-q{}^eC!8DBIH#Isk~tyhZvwK@ufEov{N#(@?tT$9)ZLH7zZ4Bq>!n|iTXhF%n5KdxrP~+S1<Cjix4Q6LxBW=Q%4kZu>eKW4KW8XQEdk~2ml;-&=2bi1}Qv;=dx1NB97#W<xY5TM7N(JhV@^yjJbEzys>Op)l4=`%{$Aopw2~2g_z3Q7QMpr#xk7vQ<6cEgb%4Hmp`{c1ui;*I7OXnxjuW2(FnC9QYO4!b>r{BAFBov!t#bIL10)JuYBkI`AOyOa4bi8#$OBnP&*cgD~jLQHHh+t_Sf>+XLPddCmc<tO9&c8lrkKgViT6}6NY5+?gTk4T|42`gb3Gc07b5eHWDBlnVW*=+Ule8be1F}fUd2?NFd`NAH(nCD2PRY7pM$6Od<^w`P?}ar7c4QSBaWz0lc0OZP9Ju|7TiCa6+2u!)doSK>z`>G9aHoj)DjCCe}qoI<Gd)i>A!NGQ5_*#ZIhof4G&6Y<Y6OOkt-0-WJQ-y<`4jr`iTGs-w&WlIFAvInF}Bc@pC|5pLwSoVHz#A=~yXJO}X;ri^;Hf3Oe$?R(DQQGt^{$FqHhun^B+8yZ6Tbs7#wkMb_e8>+Ug0`~!hS2C2WzcAwq(F*OM-M>)C4Fh$+G@>=@Tm#+z0^vh$X%zZxVu~QxN5>`JNHJg7f-krIAPi#M(2mZ+8y0bsf6wkL<J^6<^Wobgh_IA;k`af`*o7fcy3=DErhCRgA54Q3$Z57C7b)9Q)V#yB0nEWjt+D8ma;+pH#)SAm^^`>Y$EY~mM_cQin00A!0P#N5!*m+K%R~X3{PRh48ESXu&BXS6Zid@2ltdnZcKF~Vr8Z7b*FXJkvQjd?t3E0=t&;2_e|YCAM4eWtO!|jyrV$kW;9He%0!Hi-M}*Tl+cD=Lwkw>~G;Bn_c@m`%k*6d|%!(Q<;Ev{1E!~g~R(*@EYy&{`s`5%L^3rtDPp}fl@|x35X*>zcTi(D9Zl$A*g|_r!I0^rCz~3r?b|pL@xg;BRl<P;!pm5mj>O7_rsT}_b;KsX`oH#m+ag*t&jhl~)QyR$HfHNzI*;+#-#hH3o`lu7GF}fnB0bG*JfXC74n((4A<L&U-H#SBPP=21M%EqGgjM>J5BZ~BiGB0cuhZacX3x{oQHe{K~a~xp^6s8rildO1_Zlgxmk5H!(;Y7P2-lSE6&C~2MlI~_Q1ImnBdHT40E;u-oula~-cROl;x8=vNjPZ{K!_D1MXbXX*LS^HQ1x6@kYXQ^>41IodDqkC7r$(3H_-{L1)zR2qKnaR6-IZmdO@!_aP7g13M_^KyoPvRM;q_Hc=xQFYmRQsgQ6LnA9}bqwv;0(d!-rW+lmI#Gq&78(9c0{w*Ce-Q7%4WDr!=ZUI7dEdy18H72mu|n)L}c)Vj1cz01wDk_yTg;Xik(QH@${p1@yc-mq;oz@ch}Ij=HVp#C_*Ax4MR<1sJf93MtP#voS53-G}idlm%tWG_}tKaBLtW2k|549}n$`!$imbM7^E>99hM0!p*F|GA_P*)E7SY#hWB7{J*sjwp$D4?e^FX1=!SyzBu_I<U@f<=UKKV&EzlJLtuG4g0>+2!nUS`DEHOn!3pVxZR_)ZEL=oksaXKqg)uQrnNmf__PXfOK>P?E_N;M(-8qC3EO1qztOn-LiDuX552a=E9oM*z0B9}>S8WRd@cfriwA04IO;(w}FXgd}!tpFS04j)X$DqD6h#fs)QWgZG%UI?L8X0#i1!N0<5M)BL@K8)Vgeu;k|FpQ1Dd*&zcprxfg)H5e5t}6_I!(V7=}7*TYH%PpE+jWUayw^}hLpVvDJsZIQbOGb895zZ;{NDtbIh1(*hIb+9?No%4W^!Tgq7zkvyW;`^%W}DE*Fj8r=c>immXuCVRe%a&^??NIgSHH%Rg?+G#s8*v4}UHHD*CJ-n-3<7(M|N+qIC%i{;GM$cyOAxvH#IsA;5bcVn~-8O|Gw1Dv7WPGqBuN{FnuIBrE3Q;v|J)R7OyuYuN7_HqIkry{3rJ+dIgU8NJj7I?8vl?aHAj#eHo1gpZihA6^@le8gvk%V*dbnTw30My_8N>~VK#v&L?;p!HGH9+!!rkAHe9l{H1Nyei^GY}v(sNE4(je@zGH`+sx1}?*UM?<RfN1s}`y!6DB5*@AD_h)CWfE*?k-$nBDyxq$}(340;ELJY5;ZW9(&{dqfVQivD%Q==1h&I0oy!B*O#fd`Pq_M3Ro2@bOc-{(;=pYTTH`Ss3>Bw=)&k?0XV{y>XszQ)XcnF{uT>U_fqJ<`vpa(U6^i3reX)~+QW)VaF$jIg64}v21)B7lHId76rf%cFA5G-<#5*5bSaUC-k7ZcgbW=DaL|FilE{Lx;?{M=|O-9%!M<*(EA6URP&)7P!D<AmWSPQ|LOhhR!I%kUapJ1096$p9uQAD#FG4ZC6o8L?#u2bokmC`D0F5lfi3#t#9WI4}k@$zcdaf?>E2=Hi1DO2&sA2L(qNNGVgAuK}Sws`1h9pbr0r$Fe^Ah9*q#)z~}{*&8eUN874}vU?>IsrejsF0Yu+dHHV$%lB4iLVOeX<++tlrGILnXG$&eHpV42cA(jrhbmd9_z{$5TIff0rF?qH^n2*J*4eE1;g=rb(166|@gfF;mG&IytK=Jtg!mH77F&^ppNG#3<-ei6WwDbMaf_ak=f-S#Il_l0;{pr^_#Y}ff-ydH_XGJDzM<GfWD&*4V8BcqV1coiMSWr3yuf3S%V9EWJ%Iq9SC(Swt(V?CA2m3A7hp79vZyTV>tdfCTR7HjAeax02qyS$d-kR({O>(&8+$5thn9He3OU(XSyIgc%R5F<P!`ks=_mg~Wke%bqixp1NNWXt>tc=5pKflHi#7Fcr4vbwnKAsnGH2Do4!3^=LOem%4u+IykA3X|pFw%k?3{p#VS0@NhGK=9Tp28BEH0c`*8|psiFUtYw*dqW@N(Vd6xR3|sD5HJWcq$d(C)Q<A%vcw!W6hgj^RG5QIy!KKVXRuJY&>R;HdgfrxX@WLJ%hYE9xU=L$^^2SWJAm;KuMI#`4}fM)jCt05m;WK8vGhB79Iz8SHnM0d)Z>6U#tNmK0nf$KVAM+^Wk5lW2U;6i`oqIeEYpvr_XZG8i!9`yk%X)+2MOS5riy>AtP2c-cebd-zU7AU|L)xEhC!AK<I8lK)(8Uz?*CJY^zK#{8#EGm<%kiyStSuHc=YoV4Ry-x^HU+2YZM5Iz2dk;GQV055IaFp!G>m<r1U=!68O2k+QAYhYM(auvN6yPQbShdY)&cz8b6CBpB58w9-nCJyNvokWFQOWOrLd}rIx(F-Mw4EtI+8VSG?GyK*iq*m*d*~_jSP5?@Z2|<vfXv?sKg9(@N^6s$0-{k7zz_Ny4l}&|;I^5HY>X~}%>t5vpBM8kHW61S$#9&H*#krw8Iy2G!GkW)yY;`KKgLCcOa0ajHD~AsAdeWY%tIr+YLb_Vwc4QheL}60tTNTDR>#pUtHrJbCgS9SI6=!uiB&xCU%x|0`MR`>*0)h+^vIF!smqn2Uy{bR+KJ8z5nz?1l9<c><CvBqVc_%tI_~+VXe8+OW1ykfb_vqT9p>V3Ku)oqDbq8=Kr5ekT-Ex}|BuD+_=bccWx?<01m9483T{k~yEkgE@LJIdl7RBI<MsOZdi7A!m67&(-smN1$%f%9zN(Fu*YnFokIl`03cq{J6J=l(Nu(G4Y%2AP(m`;#fo&<Mv*w+(2l1RBcuvty?^**vY;dniJU5Zm2$VS0zhb9J>rE$)r*jDnB_s8BT{IRovLqa-RKCyI+O;vc2aZRby;;DYKmN%)*5Rrv-bgnW6cKFz74*V-NRyxlHrx7u@xxuy80lA&*1|gV0f|_)1|68-@8xpwmIP9DhOo-2-C6ls|m1{APH%f8H;*WW-c!ayrQ<P6|An*f|uMY9NtlpF<btou7+_*NAOWLqHQ-U(+)3RTC&ZUBXfssC_E9c}|;a4=?th3e?0#myZ0?c<3Q#Rb-=`oelxY!C+`r7tE@m}{<6qcdv_IMZ6NycN2fbn4w^E#E`RA}~nfR!n769HS3iV4?nR5BC_A6tr+PX0TlWubGm<mN&JNi=}md+7)H$`fQQoA}(DoUEZT;$9MF2B?V3Wr`WloYtD1)BXZK3~H4d5OFdLc(z)rC<_F&!Ey-L6rjIXAeDJRxGwL0FD_+FiY70QF@~TB9K2fzJ>1FTn*5akf~TuaeFvW(6ZTq4v#=osn&QFlOp?IFk9nqGtYtib_B`K_uot*<dBZ363KUYz+!X9Txu}Z~1|~6ZME<FOg<#19IxlDCglLA>=$(;}xeQ-Im3AEBG*ilAvN6U^58bL;@mX-T0>ssMpA7UNZ7aS<r5Um?jd$nJyCYi3$q41j&sW}Pc!VHXo)RzZ0i<QT<jY?<f5>_f4N5=?EPVP>^JiD}IssGrTvcH=ZEF{8H#(()J46SV@3x(0sh~rz`?EH1y(~c#gmLy#Ubdazj>A^azD~CZqx8YCcMu)oA~PcqsP|JA5O`Ew=v|#g+8q7|oOS#t7=Z+Cw*?yr@i&oTYywBnqHP(!Op|Usy$ZMR3fa~XBf?N90z%*d>d+_TsW{1|VqZFxk~9R>AM>UTn>H!Yf+vESv%j~hEn5a2tozr7O?E{nXg9B$ib7r{UlLbL(R8ZkE_yt9*BuFc6HT@kDP}z`J=hCl?0fA|dy3_AM)?NtWgLa|E`qm-uj2xL+k87r)?_#3mK-G7e*Be05d<~qounYK5z}IlaeqhX(QRmqj$q*@R7WiIM-|Mo7X-e(1O<>2^g@36<HE7JsSTwfd5@Y91=$?8pnDLIH;}w)+L*j~DEcrM)e*0Nn3*%r0vyuCR{r>pwAgE_73)7O*gg$GRe<yv>|}k`O-H|KA+Rlf1_{H0H!d@A@0|8cfquX~^`An}fI2&AR6%Lfrv&!atIKszUOFQLUo+agRM<3+5==|0FlFsHP7&zivu$&;sdl3l<>h8#9CXFW`oJH$8jNw_41uPUu<(SiFaSVz!fDhtV=yw%NrvQ?lT0*as2O&Lb+E&pb##LYS5mB9qM$CviO!yid`984sBh*wpKFVsL+qq?#4yqUfv&&%r`jD?v`;(a4Usbv$aiz%p|SfnkoO$Q@me6-<?7C7C|!4wE>)88xN&A=d(m?QS4`mGwU=TlFBzO9)%4Q4e{3<9ID-q$=KnyMb==FgK2dLjLreb9&hF$8p)TRGCFgep^rsGQDig2cZU4$^*@-P?i{UECTvy_tbW#gd_gF*fk_?e%ZAxZXKdd$0Dm_Oq6K|`Kh#cu~1?mm3@rf=RK`97zd%f?9Cz@z?gZhZ(#v3*byGa4Q2C|YGXZl=w@WhwYiUltMtBEUphnZ$-*~Wd?hpV2$%4FoXG_Z)6f<GnHUBWe2$6uU&3$uY+sb6L^#J2(8_w0YUcweL=2wf{VIY-yWrj@ZQa+Vs(3~{cn8Vfoa!gGkqxn$osN{ZpXs2+#;fZD6QI*u%!jK7Il>`hi}pQJZi697qqRNzwng#Gm<)Z01!r8(xw!<w}&2<?LL5x^pKke4wTm=>^Q`BuTwW*ek90C37?F=y^fTMgGO^JCi&(Dd}1B+y9Y%Fm6!zlh$AsH2r1-_y2rZ+rz(iH&eo1ghrY>{!ETu@~T%dnfk$W%QC~U8pO~9cWlE5@7b<RRmNq1~rc`_emo*L7@a4TD(Yg(v4tbw>&935hFHuz~te5)A_<lk_U2NqZKF!|0ZW4{?<yaizRl*h6n^qR7>|a4@Z)c#alF~-dCZUBLTs|?zf4ivFY?s;)3kDU`xU+Eow=W9n;~jdQmVasM};4=2*<qi_{J+I;o(Pv=at|)h%)HAC`|9@m@o(7MX&0K~-F^G-(f7<T1%z-EBb2?qRV>Zv)Dtbp+6cY2zS^!hntQo)VnLfN^~2Tg>j1NQFi<d2cxFlSVoYUS{ZVKXlm|sIIiE%ZJhg?>M{tl0?&vT40I(urzGQ;n`Q9=4u%-gAz?r=Y?gANrp<WLRFFRnNyokNV7sYtUntM{7jCA%PfhvfDKFgb!)}kzL@~l(2q(*%@zESAWe4yN?rA(79~jrMB_EJU`c*af53A*+ttNPc(EFg*QLh56?Fgf`&3GRN1Qsm683#@HO2*Sk`$PRaZau;lWys*_RhYv9D58KZ=}L~&}%vZMfiyu`dXn;DkSbp|B!MRnt^Ghy9UKdQ@`T;$oZch{LU*X)y&XHLpyUlhfuAKnBh~vI@olpzix866pn5oTS-PF&^3c16D60Sf{;$Hu1z%UYLeu&fo>8G116k+yxCTS;}qa4+zIJP9G1#JX>dAAXR(D1jby=(>0Bi4_FX&4)!h%YhCw_7#lzycl(cx6L&H~#k!SBN&P8I!&<4ycRXcO$J4#cxP@5KErXZ6pf$C;}IZ5qV2_I}<{u#QBe6OitMl1sqDfF7Kf)rZrNd72XOuM-({G{67Y+xvk=6mEFLRJ$K#?M0D*a<eTbV85P%dkix_l0oc)`i~QisIHU3S;Ys(ji%`B!N0EIM%hSK)4wlp(W+YjZO4`R<`5k*L)lK22xQ@*JvaTg(hqxWBvm$GE434h}Z-<4y<f`Ttm)Ux-s>NNK(<7K>`vYc+|h{Q4sbYYSi486hO>Rc=-QVD>B#xj7hSWr<)(5NVoM_!(?V&BeQzBF#rZ!|Hac^E{ec}(Crbv_v{A0Q%t->iHde|(g>Y@u7;FpL@@X8sh6;qVM(H7&1nA)uQ>~zm`L>14~OPOr2rdpZ2wv@jKNUi|GDvdNnq%O(S*yJmcT7RHxJ`kWAet-XVMgH5tEEeViGl`Q`g-sUf0Pu>9#ODL)EO;)&vrtfWkjh7Qy?tLPT&?7T04)-v$W|ubxGi2UHlIVFiQ&e?QFQ({b`>Bj2Y$zOA4hpUPAtOs51-wY;Bwi5JNZ?Ta!HLxw20Lf}gp!k^%M1-OtESAr3s>&42J9K_^5q_ex^>wNbm9GsEzs`W~m(9**`0I#X&JOEnkb+d(3(Vp!;jf{El+oT80PKKC4@|2nCRz-_XD?0d3cddA^@13GfD0K!?66EO0rOaUeU<W`WZ>2G^tPK1QJS$grFAq4pez&hMK9=E^r%Wo~AO)~}O=R+^u<y$opqK@9;2Y=5*9T4rb5%aE-R>2ja*N2lH^ivk9D@z3U+i10D%HI$>c?IPxGDJq>vs0{?gu{BBIgt=#!9zLM#6w@3p&Npww&_o@Nc@a%HN<=DvYR9z-j92_y>kdO7BFnU^*T&=b&Dt%z)c*Ow@Q7AWp1wm}!+2XMq0Sn{j|olA!_cp_*n0N!OZzK%fc<;kZMXT+n)ue8IOLLP|F2=3pZf5O;f?HNa`?fwTT$5HTj+jO3UEcE7eBM5VnnA>FyYH7yRnJQ*b2*A=?RCi5Qh;465-%kaL3Q_`pam(>g<I!w*Sc%z(&lJFrFCUqq^6hcndY{brlhS6;W0M7H1rvLg*U`~-3m;rHqS0m@I{Q-HdqZo%GRKnA}tsZ4*d2ssFHp7a-{uM}d?^8>_)(6x>dIHhfRhOI@IjjUfPZiN)cEbK(4ZaP)f^2;9CPmGp3uqV-@J4S&N?DIDo04q2`!7y3-88X1uZMC0o^e0_+B)QaKA(eT*k3gVl=`i_qanL+0$2U<5HHbr*WAlU364yX@>F2yKmzdrrnomf9CF+C5+!=%J<cv2yH4_thep0Y9#_WMuQTG{QRVA|FSo{JyC^1a0w7{f537EF?ZzXTiJtqVq-!Kl^R3<;K?CtAw}<g*YDD7t#_g_XZ7N>U(MA-zi4vm49J!1F+fX&8@5)nGWtr&ZR5nmU=H5f;jxepGtUf=NoHV<T2uM$!4~O?^8h*t9S~c5LkKJ<p(DEIu=|S>3{h=8;M923fHD&Cub!-{6Xl9kDO73BC4Y6O|aTp}ANq_cZ(qO@k-*0ITM`&@>?ev}r62pSABZJ1+3OdKK7w9Ql#8QS0bCx(3t^38sX^#Ft@i+U;>jDD;$A&(T#1)i4D{DlPWCM*%`x#c4jVaP_Yf<;O+jhc9*&b$*rty+$cf=$p9Xwx|sp9lDCAqvNdrI5DC0z?!3GiX585tx<!;xcLBRNH!Tqp${G~%SQRnVPGoAv|Tdb{u(F=a5aGHLx^b<<v@{+x5XqcTd(A76By+cfPnUW^VU)0H+zOoY`bpEx}X;A2Bp@MFuMhOJP*(g{tA6Ot}{5^-X}#{==#de;<cXErRZFB6VEvL7Rr70E`NT}leCBqt&SVD-O_M?2x<CRMHb6*lF>e@Bcr7^yZK3;%%PpsU=Jm_DZ!16ZH|Vfjn%KNYAseo%Nw3e@;i=)lbU_<k60V~!<LP)ll3*h6WCA#t9o%K<0LgM5=?fHQpYsWJ;2?(R2-Lntq7{jDzo6Xl>f@SsR_$paKCqKO}bI-Av1kArpy&56xjUH=MovzmXDJ3LI2I`Hwm?>3@ifpRg4n9h?)kmZbBU)U+gRUl^AmOZ1Qqg<30m<6Ya4n1j(XSa;?^zlW^Gz)U~)Fu*Q+A<y|mHlxfW)EPa!VOm#)x-=O)HgWHQDbfQ6noK#q^iXARQ(nB(HI}rn=~_s5<$`;hlPpFb73>k(uKSw?{7>BXF2{AFc$Cut_T893^!k=zdy<lE-X`O2UMSW8~}e$2O?c9Vg<6!8+HFR9rhCZi!;AY`8G^Hq-F<Jqz=x*!{IcqX_KnqaMWpb>;%;a0oEPs-#hHiP1Br6Ox@jpTUo&e)>&xoUhaDe(hz$2j5v5nlYl9wlca)-MnW(u{_z<N>KZ3jXx4V~D4HX%Fwu8ehJbV)bfwpX1^L}ltkih(BD!#bwF<7qgjCrE3+34~L*fZA;_OlfLyprmiJ0wN^JG?92J@%vznqvFa*y7|JF?HpGY3)`=}dliBm^F66how1(?bQle(hi2k#fF9>kha6$*JtIrIC&F`+sUa2onIxX4FtvwEqBGRoo8=0RjQ<092)MUg~s4_u3#odR%^j>+~lD6+6aU8LympM%alP7N&Kpsj{Krr>*qe>jNdJbo(wREJ$k9Xdcs#bV`?i&Uu-YI&Hwx8ye_Gj|%=~uupF_bIPX?&)LvWXNEqWc1GB*4+}RoG&HmXLof2(uZ&ktm@wgC!b6M`UPeqrsFd?gamwHt>&FSMw7;+rNk~XYAVD#CoE395R@&>-t6O)+$oSD?1r8*LfRGTWa>7K!B?VOCCvY4kn26LE!9--zhuAP7fdmu|4J0O*AVPwM2_%T1L4tw_Bxs0$5Qz~`L<j%_kO^eR0tq6h@u|<odXCgbf<j8iDh#I1L=GAxi6lEj;0Zs8`n|CZxeNk{_sz@YqLDO6#1TP6p=VEH(Z)vXjg9=8`g>L7GAIM%fyq~7(-(t^2RAy3z^YkSlIJtQEGU#JAR6FCgB#TZArmCs8sQKk0fj>YkPN}F5F-u5L$?4z6cOR*G*F19i3|xMA0uF_B{4=*V(1v32`<164|pYm4hjh<B83bI2UKP@4VMf13gs{y{l=I8^Ti_(lN@*;+(`kQ3qHY}Fu}%5q|}{O3?|kL%}^<;{CV$tloQ~8r!!hRpGKEpPCDzmeQ&U~N(wV!r=Gbq$~z^!;7g@bzLgIR^4)#XrwtP()H!EFl)&SCNf#C{mkYl5)cC~%)rAioXDX1EO-UuQzOatKb7<k=_mrvA>H9SC%j($rznoZJ?6-q;d>A;IqdkAhMs^*NW#{Q=PcyfO8)*YKat>`+E;JCHit3HgcSt)(Upl$diCou2zmlF<#3WQ1*1|_i%Vc@NG)28V{h>>ru)QNlZ7I7(G@`d-j3P<oA!{>s-Jd(hx;l^P;YauVqh++;qr;5Mq^rCN%GA8lO~1J*eQYX5=jC#V?<em&PG*5GQKUubWk{FHCBm3&mhWbay3{5;B@<jO(js#V0f~HqwS-A1BAW(QMIr6cPjVzjmVP#6D31<~Pe=!s*YRKxm5{<0HGSbflx<qjt}S6-E{=VSY+sL2C1#H0;zGY%E|&^>UZ|BSmJ9h8NmkwkZfwjcLWZH*!|!+&6&(?R2N8I)>pm7zbxXiZ%S@25p*(q#G^jpOf?x)da3WO*g$xLV3<ViNI`rI4Wf02W^<iN?J`jNG>g(g9KP+fbd18aknBgYO9Wl-b-HbC%v=gN${$=bt-tLI2SCHC!2`d^Vfm(`838N6|p>&btA^MmY@+D3&$L`KB&jbUe<3T~v-rv)sb|eOzn<@E0Po5Bt2-?2KQ*w%=AGXJ;ls%hFFTC0Rm2!n*m@870VGfJDs6-e0*=^7OV`3N}7!F5dGLbk9vn&jLRAPz`2NEMBkxD2chD8~W!5L<tAw&T(Fe6igCI}rbY(jW)qLrwdpQ`I&J&nF#gxB2o5b=x=BDHc1>ty*IW-8{198e$DObTi5rm7$vC~X#!Mr7M@N}Gh3c5n4>M?Y9CU=k^KZcgQ*U%JVV9KiJ@4Hf`LTpwG%QmoMj<V}~ZLRcFxdK~(k%S2M4lqZP~v5~Sdv;;s+JB~Z&x6`ShMy7mgXn1U--XPCRD11w}vZ0Yj?I1i6y225n@w$uQAD}%3qLa2m>;Sx<$dbg+%O_(UKpx0Sjyu*Sf211w5hm0e<WP7x!H!0pMjqhUQQw;FCV%TmcvWpKs47mE#F#)T9(GF}NW)qmW0oWES>ZPrd*YHEkM(B8tx%Rrf?!s(-29Y|ISws{mHRlT?tFLA>M{6W!GXXj5|R!^G}&(JD`?ZpOo|1FWe(yX+xJ9z!pDFsT*8p77B3}5?chOYWD>s%!)4_yA>FE*=8=UacqS6)x1&tRm`B^A<O9Z6l1_=R3}Eb)mZRBnns0jYgU)Eoz*bFb`|q@)5xkQi6dYl=I`=2iKur;Dz*-*2^_?iIG8HqJ|8%C+<SdDK<@(}&jGTM0cRK>lpUSD-c!F?YPkKn=xwi5~R9NSxQ}N1&ub^c@J_H$!Q|-*bJSfQ7kqui_8N(q>{KPkJZ*mnVy!i)UnmrgKApvJgKe3nTu!!fB{mxasP%78Am~BH?O|3jOJ66cHC?w&Xo*7r9v>v~MvQ{7>n-h}K({*u-{5^b)l2IA$*?mu5nQH869#p|ovTvq%yfjIw^D3m`Cn;NWsKlv}77^OO)ETzAG$Kf(Isinf<DuVMr^N6(FO|0J*j1PB<E)=%A_N@?7z6Dof|m5Q$3o7#llb_J9~}Qw{072`s%U;1U0t7B-;GZe#LNjwJ204%VkC$bCEDw@S4*hj#jO^A0Xe(y$D*R?XNVQTyK1jWy2~&UwaR5r3bKguW)%Uk8&D*<D@i)AtEY9ht<NBB7JsDC^rXmw;#CR_9sq?u3$7T4=y-%+E0_hrH83G&RKAw}q1iI!al$z1mEdySbu<(qa>F8KyZ=iGqYX_dW!2fFEv!jrJ~m|!SWp7pIpD}22BfDOWg(?WoDiS5<pS1h_~gLY-_p-RRiHt9kpIriR-|N<p&|j~|0la4BDVyIJ&D?y(G|z6E<HR`_5Sy@2=H0YWxlY>T5+|`jv1v&KkHgoRZK@IO3Y!F!s-oP3Yv6@VZ2L!IPA+B^YS#@|K*yZ!KQx&$Jd$@a{KVH<tD}%Ai}mK;C-=)9|21y#F2W4g-kUcGqCbpmMLC!eL}YnK3RqFAzOcLUm(-Jv#TCRM~cW55Wug5z>6YGa3cq#>-Z2+r&Ic#uPYOU{9r)JF?RB`QSKgkU{tBnQx#deNqiav#^GmbeC;KY1C=AB{n16+paFqO9J|UhaP?aRqohkyfpAXEz&UrU!KH)!GXt@Aj11y|5c^*?3E7hM0_SpUX{*0yzo4!b2xo0M&SDO_Iq-|Ec@u0%=YO`N-T*|(6f+5|#96PxPaiAsg|)VbI0|SG!?K)*+W5;8F^4Z&eXnCJy8Tur$5WkSn$E0D7`R7IAD1;-v}-OrC&dW8ZXf-`Ni$8ikS7(qF17f|)bTK=SfF{kB%=8#zd_o;`(!APh4B4*w4=H>dfKYK?uanQ6RpqK%LN{iubIN%F{u^g^07o9-Bx)WuT-}cjeBN&Wo`M1$05&ofzF_Xz=t;NTKuBHB)i}^#jz(hhZs4n4&T6-%^3pY=O!L#jh~H(*T4#N4aD-~p~sBs&}V3p<gsWdK=FyJ>qX*YO%vhdK~miC6zeuec+6da9y^Oja?-0{b3U57XuUa34X!W{4czBpXgLEbTM%qD^^49T5YU2iz$M=y$zl$hN<zd4tdaN$TI;4Oe_7eABzL1V3E{X4K~K{7^|t#;KH~@)m=R3Z?iZT*RQx#>Q}}^WklBiop{Lmls0q$~^#M4P0YN%xWlz=_4O5LVaU!_M=lLuV`*ccJN~ICXJtvdx+D2+K8j*>iG<Z}|r4(8Vwrn#cy)0FjfKC9g@Awmi_RtPrKB2{M%R_p}HfzcQ)aptc%=)L{ES0}_>w4K;tAsmDlXT<Y*`4w-n9&rgO_#|!yewCbr3~1(DxodBG&Bh@xPYTz<4U_<P>;HC(R3ULV~Bx(7_Ft*C}Od&M08ryTCGYV=j<dot>|DR%k6hOi;Pedh)L`S=E`zRbWl5?Ng(D3qOdh6mDBzsCS!8mn=fYQ&6s9<9Li=wyZD46H6TdB0u+O(b_@Kfz0Ib~*v;2iU$2^iMJU8mcAR2SQ&s5*lhV9@VD;Uh77pb+R5n+e7y<>*%=FT*UX1LAtDfyzVqeb8(w8_1{NiWHC+8<iY0(C~rJ?2ce<^e>fsFyaHtFAjz8R12y;mx;^hLjfc?E*YK6`4;CdZ2227Nkw7;8affK)FR_+glzcuOrl4%g51%&KK`$JXm2&LWZBz^9p^?ns=M5~BFh86QLN%a=W!`xZPSWdQ(Y{PW<G-M|94*~>g0(W)qHo5$(62m7QxnAZ8A7I%ZMOyQSvF8U||n3Pi5VwnDm5)X^E%olhN+lq=Ww@`vVuKK_`QW1@PaNF-8)YS@f&O(#`Xt#I;l)P;d0}&VcY=BU59#Gnfreo_(wQ+XFCOzgUpvQ6=Y>7Tj<U5S!XbmG_=J(e%$tjj%k%xx`1UDgadwBCJtV6Qn9u!8wnt|gQIFisYsNmz{1F9%o3*4*;UqmL#fK!@b?D4=z{p7x*1NZdTNnm%wO{Cta))}Ijv%$@%v}1dYfY#jNdFG7k&zrwv$TBIsGxy+l>YHdqwDO=TJJ!!KP>2?BkWic#(8wEpY&8H@ITemZCc9<$)nunO)yV)wgv<F>M6Wo<lE@8pNxxhU{5tXJ5&CZU><Lbj;)i`>tCufzQ4c{E*f3`#O<uXOLSoxXh*lfmcA$N(=IKmASCjPE1jz(^V<L;YD|4H%QxrNU8<N|WRiZWr8k~Toann4q%t^$Fnkfhfr>R$G5I|O{8{C^Aw;_s$OTthaH#nx0Zw_MWcKwLKLch7nr2&D9-TJX7$OHM(bU5X*x=N%xZ#M$%Am7NPEE09()s~d1oeLihMt*VGPNDXCgmgsc<|M8Do+>UTiw2yv*ofUXrLq1L)+%W*nO5`$v2F2pxVg9%Y9L6jhl2&J(_jvIQOy0<dgAz_Fzl4Yf(I@oa`URo^D)v4N$SPiia|As{DZK4h<?KuAM|!GMJTXE{N4o)=HZTxrl<?TCNS|c!M5j(%n6jf@7=nTkjN>B_}0d2y{QUFd%1na^nSWecZU=2zmQ3iTB#5e>I}F^l${A7DafZtJtrkm8Ip=?K$082jq_JS`t5T4<MB)gw`DwsR(&dM^HSyrLC<T<q03ek5)d#6Rm<{M%Gj6@#f=iPD5Y_5+YAX%QTtzDCF=iCMkVH?h0A+0rMT@YB|wU8pTCJRa0O6`mhejk)hrp!bV4XNDzac<R|saKYO?}@3=J>VEDpCL$B16EkKARj92D;rw3|;-fi~j{5;*i6*#oxp`)vkd+Zwc2XhHt|Xlh8PU+Af=?A5o-i~W%4O8=$Q902f+Ek@$@G;i3h&fJD<i^?9On@G(-$!GKghhmZ2XTe8JMXF^#3^rudCJxv)5Z4$mSfi|8$vb<8_XRI8r|N>IXi=h<t2l^c!e9d+0MWcF0NvL7Hb3?LJ%ROOR8>DArZ%E+{+LE9q4%NLqiD1(c;6!c<%DNi{oW3D=OPS#|A?J(z%(+3IXYE^f5UH}c;d{;2$cic*2X)Ft;vsf1;7Pq?-a`|5(hHvnpFbPq6|*mYYYmxM7Y!e+yZ(jYOR?uE}p0Gw2foa!D#qfHwtaW7-YoWI-JLdaO-C$^6B^WR;xoGqZRDkog%%gDyR+GR>h%caNEET?)X-3h>ErP$AhCjHjOX(^HZYm_jN-7K&Cy<mL}_^RF7GF)CXxAt){A5jwkyF?r%Y7Vi+suuFjG8I`$tth@BNxGptHNgNNJ$MJVEXJHw4Y6bj$It@7Epas0!60U_4$bG5##{O429Pl=4l&fgi1*Oj+SlbUa>D5l9E2>mqLU$XF1?7J*{-`|*SlwSm-H(UZuZwAKocH}=!&7;{xg=mQTe?8jF(fdn_)IH&x117Hb$Q%r)6(igGDK$Q=zdMz;BF1nCc`07Up{^j963tjBssD5=Apj`F<^U+8!2lG=d`xHoDAOo|n@`3Ef6MArdgCx>-<n!zaNc2?`oxH}s85QBxC}r>4_w(PZk~eEB!$cB<6>mKA~6VQddN&&O$=_d_!7ctoK=H9$;<>3To-Lfh!v0*QXRY8mcc2+3&Gcl+ukaDkM@0fs3qfkQvF||m*tCLe%y*T`I$?=KdPKP<CyUZC=zVKWbf9%!^E7QcRlX<$Fmbbbur~<X5Y*2*GNB|GiJ2VJ`yEl$Fg**KuI&<VwLD0D2KT{b->;37Aoo1+4{Vbj7Yv4VROQ-F@_=l0?OVcQ7xM3kYMEF0FXzDD2qjUgB;7T&xJ9~$@)lycInnqGAuPf_fS#`LI+*=w6+K`W_R^JUmk;HWFw+lX#fjOMh{6w2MP5g9M1qaV8!zCG6xqv)oIs;p7vN_B`x=1_a>%*6BOYp079LO<>;F0V#~GIGVCsY-?D|>A}{rV&Fn$2*tm3u)T-wxNae>_n3&ZYS4|1^86BA$l8EsR<3G}eORTIK!d6y=qE@mm%vlK}X~}c)^6iVt{e%Ozt;&qt_>$b|po~YX5f(InSE!I=7Ei4OYeh$XKR18>f*T!=Wgfdoet)MYLp)F9)glAij9OTed>48ZF*=NMU#QZScm)i62l51)G9OR1pJMi&O~0b@A9~Mu>AObhkag^6azt32sTj*V>5aIwgSaMEGfH*PPk#m2ic}!UU{+Ts;``%u2xkxc7<8`fYgvV@tIYLssLo+y>S0iN;J2RAkGkr|mFkZZ(*#%UQhp*#H3CDDL{MmR1XPWrsgK}Pg#SLDrEi0)Q8MT3y6ZFR4acTm^px>4kprWoG*}UK#kRS_3j3%<xY@6Q)o$UN#Wk+cOOB$+m~*I9pNrOqt9bC<22k+prije>Wg?L7@)XFB2(;Huk}`n1g5X@Vg4Hu~GgGMh6y9l;el*!Jz`jb-_TH*urh+np1n6k1Im+&VtZ%rt$i@8`Yw3vYhux*X?+lRhX&a3um8jS>a=7*+s?5SzW0(~zzu0r-VxgkucE1jpK#)B{uXepAo$<sf^H~pk7(G5mpE+Y@x(!jM3Plb0zc&wrEHaPi_u%g!V!sxLDNmX|+U)C=#ko_~CA^v@=rH&Zm-OJL|Mgw62_KQ(Cf&)<`w;qz3*e<;R<xom-Pnd|1Xrt64JG!?eg=OFeWpIW?|Kef*vPJFsv1wjf}%YSSh4{&kuQfCiq|__{n~@m--qk|eB#y|!tYq8sDn{F<hvL0h)YpNFVuaAQfdX_l{~%v0ZXiQ)$|Xj1doS!nAZB6c(*ue#}F^+VYS7{7@%<LmpK^eTbq%*JsjRa_!er}jLEtx8cRK~m!PJm>b8RP^`JH8jKt{p+`22GYjOJM=V+QEeAb%=kXH7yO4avk>{cRVBf{9IF*$ogWXHU7?{nP2uE@U&t4SIGYT1tkiTXi`;%H`;aeP*ak${A=a?PQss4;fKs@Tv9*tH7=7KQz;$zfk5-=mM5$k7Ea<j%w$?)ofXpRtazKu=@ZA~p0}g4{ra!$yZY19|C1O7lt6!YBuD#$C`Za8kjkTUj9vzh$g!>IAH?Oojyr1)ARjC@2Y3q0W%FlU~r7k~FUM`>C%<{*+PU5RD+`4EV|#j%?Nux%_T`1S4Rerh@!`^A2Te;sOl!ZrHCiNlsLY)m&*OyE!q!hbN;Cv2IZm%!818$k@r2xE_r_Um}k6I;#_YRysoZdrV{S)=J)yN-;s(EK=!dr3jrSg0r7<p8?E2-j9Ozu}|B{+o`g^;}96JjRWU8&w47WC&#L!@_8XRA(US^82oHior+%PGT%U-9nKSe9WAnA4IsS*MvG)y6q%;N(3DKN8s#2KF_~F;x>mjmj+Qfv%C_R-_9O;zpnLG8cvzeIRp7;-dd0KQ46M$dFyfZMy)z<?B%wPpnt|m|2GP(aW=p)&39e*KPL&v~&>2TwIcAScdN>84nn1iI09|i7<vi!lYG8=La%yrZbp*MRkJ7<+ST6!y<_}TkK7BjbR&TA)0^z)=cOde<B@#SsmwH;utRtETCfkfWqJxTj(4xRevoPxnn^GQ$QP#d`7ALOzA|B|vibU1pc2Xt8B%QhKE=5gehn}zHek{O0Hn;zYeW-O7-14qFD-p7100OW=KY&}eVQ|@JB6CajD0=r@AlO4?P-47D*14Hciyk@At^2`LI0@-+(4yd(770@XIRVrPm!;LK*{l@ZmN|CN_T@7sxgi7FM$2{a9i8k8)%P{foKa#%TDsBOLF*7B7|ttPrHW~F^^=pTq=0_zYiy)Cd~4ZmEHLZa&V1eH*&CuCT6G|F*zm^k!<1VbnsyAzL~z4)4EO*{Fow3}YnHJu=GY?&*OB9Fz;L9AJtAyrv$NxlwOB9-;CixG!&I#7i2zxmA;S3j>DFy!gp`h~<vehf9HzQ%7<H?X!8A87eDMEJp)CcOTL2WHh$>5<)g9p9`XV9wd=~V<Vh(Lt{4E*g-Eb>0tY;5fv8-Zu2zP;CG#aA)<`Mj7Q2R6%cdCR|!sboJqU!;_3jS14ZBsl>l92&gBsiwKLq&-U<XP*R1<@p)f9@sa^Jn&r)Vd%yO|mh;%`==Mxqg#8UAqLtOLejf0{*1MAto$tXob{i1a)0wX^92&+_0KUEz}tg&Xmpz(Ui9DOS-wg9Uy>hX$3lOL~^P_M9t;Mn}ts-(f$_n{P~$gA9hP~t`A-kAoh|mxPL!3hCoH-HB)}v>j=#5**?Z;umUlN2_|_YgGq|IS;mo1(q@`Cev|%JUex1c>52)Ibmh9heKiRb=OMzdX61damXUAJN%JtcJGj0=Z*N}mYUOzUHa3>x2V!#!KI76elTiVC);^&#AcJ1Wr5g7(#{fe4%H!nfXf*kCIdVL8=Az;R%Ul2=v);~1v*j_yHa3Z4xog1Yl|2R%hoVXKbxL%Q!r#Qleq!UhEUY-HW<_uvNr%XiB8MD`3pe@&{W~=hq+lvM05Uknbd}%R0lu=M?!@xd@F_FrW9kUe;Bs|LDMWSZ$0T~ZZ}TRZZ`9_-+-u~~8{b19?3VgqM4&<~c8-cK4U`2mxKtk~P$A`lqHMD=VB|h~sRnaOj&c(4?ioYomd2iE9vs*37pl|lR;f=8A`K$(C^lv`(78Lgta4l<5zoU|tYbp|!*)#ANq=D<N|;(2={2W|)%oicr3T_5DRxU9sy5Ip{HE3%mRWhmDCA(;CfzN(xd&_2Ed0=ji4wp?J0LuPX64_x!iPOS-%UP{=Jw3>d3NVF9p+L@HmmaH-9hYhw>;{prh4g>-_%M971PN-FZJ$?*r;Hwn2vKVS*5DCHh=21zjH^Jg(n*VBT0G}N#-j9)Z1gG!^s>USkh#5!Kf`M*HxWJWri2uv68?$R{_MI&Czd;MC8|K+-QEOn(8>>id)a|Hafdvxd7%%lA9R^Sm-$5ZMSHilvJRV+~g493Q^`Hn6K~*`Z6XpU@2?10bp)Q(zeC~+fYHa>vbB-zYNKP&ut8;TDhngRQy|vAZHrPb!+}h7ExiE1}3J1{EqPoySLf#;Hq(|U5TOf$C*LqE*5)ofW-8Q+`yiAYd{CG$ArwCl%p|>RV?RH%cVmLg7E_6&apn|NEkEk&1ttvFsPyGkm^QZo!+VdBU_jptQP|PChA02SJcwzl2sAD0-;2I+~~PTe<<N;MSj|Iyxh{IX)=QaPB|<%)9<#;G3?kHO1eS3<9%5K$qjO)vP6lsw*%rTX9cjnf5a#)6JM2dpLJ#MBplKci<d4^<sGv-^hY9Lh!6T52sE}M_*!I@ywd1Fh;6xF2O~5u9fO*XZMkcT>u{N}1&S(yx%NM!J~o?mkF*NFb2*S|vOVmnSHo<2MP<lWJ3=W|M+sTrev_`v56C!~#<!b^P%)TJ!z6-=w~MIvIQgyLA4JPcR|qXEe&Sli`BDa>ELtmWd=yli3NxZ23$&vADfjWv{N5A+tOZy?%Xm~dxgd~mS9QL4%5fcLz84`mDI~>^ucdx8)HaM1?`1P&WKT=gXtaW3y#ZQUnFMW5fljv)(Bz*sxWb6qKM3?x<vM9ER!p2=BaVy+|16@!Z19FA*_n(VQ}?wrb1etjdtN;}pCq68LVE9WMTKsbADJJp<->q1?R(dFbQ~=lDYMX96f29pdTISkRBL^&7#Ghp&543_tDfzi*%bQ&mNo1T|92k~TxD9J6+Uu8{1hN3Mgv>MQnG-*2uwuby$0{rKH7Y&NgM|6gRv)gQTdB)g2wk-Kr!Kwm`>m>Ojv;k0gzM85St#+VTc%D%L9xf0LqZwIO7rL7v2&{076k9<}j^_?spTIv9dbk@y&^I&yJ#Cf1jhw&XOHu&EQE@^+UyrQCA+mU1Jc4B*}pa;C<2}1i;kBPw|>+gEbYn$DuhP6l#EDiN5u}cjY__bi6{pi9afp`1O{dCasKwl(DI%&n$~wb-Q)gDlE-&LB1}Y1_Oyc&x<?gQzIJgBa%7b+$yFWIxa!~@KX_W$pG<a`j>=pEMjM)ANBfsV{crM|C_y23+_@?&G&%0r3~!bb8k7j><|>S0orHcpfkw5*AdU;LXuD7(tB)rq(NKp!f_%g$>iVsa{-}q>*-CI1*moAV{g`d47e0Qj{vmKi)0&;Kd$B{x<1wHK3d;Y^0&)07o0qldtJDWn6FT(-tvWsN`NQq@;bH9xS<RcD<1NK@C74tm!u?riI_j;5{!CUFp?3X&Z2SrSza0?st3p%{DDksw*9JMu9C71Q<<6%u@x;%%05-@9@#n#l&QX4Cx4W!l}`e1s6I|a)um4)V%G%W@f&c==K{ua<G#opa%003)&WsVkAoWV<~udb*bi*5bvXduRr`V8f)?*_L*O9nh_P)zf5uTGs?{)DVd+>7(J8@vr2^^WCbXrXOL1{%ZjMp9o87Hlp63SdAq5{ugxFBTJ)J#sU1f|Cl|yAC9JYdp!gyo2$`<q*&bl4XfY8Y57hQ@d1YC&#Ci|x<(6CGnFfI&4&>$*{Tml>EOUF_yIr7d?l9_T-QmLC`F*Rs3gIs+Ie;}^_xd4U$olYlO4juzAAXo^k3XN)-3e^N?I53O(_L%Zt>&rE9*R`~^ZBV>e(*SDi3sbSig{W3@sY?9ypr$02L?pW#kcb!$4Y&&FzQiSOHV!aUOqS4WNJO9(npQz5rJ0n1xUgtVieQG)RA*&G8J*^78J=mndw{4()ai5{6NKXtEeV$C;=;m0HCPo?LRz#5fXSFB0(7Pb7)$e5GAD3aWfR$KHjT5Xus$KBJP_vCjja5qjM=lBA#22dp$t5V;vr2OYe^o}CgrHK<){~9|I$gFM@1-5pD98zF)2xE@R&H!D$_VNo5|5K|CriC1o>F3{6Ibl5jlK58;9pG*Bl(}!6wRNI2($h_5dFMWIUG%qgu;Qng)mRnM|5XV4*^3I1rCcYnSNa*;wG<pi$FA0i(gu0un_pe7IN_lWA2v7~slSa5X$uMSWJKG68VlFcFbNBubi)M3f|%h=3fcLLx~47Pfa_a=Yw!)fv+~#{4~TS^YD!CtFQjPR4d~6&F#v_c@hmIxA|j+*QWQeyoo@H9sBwG<&yKd6~6q^C9Nm-d`wq=oLxEb<uJb$3P9mSVB7Uf+|$3?~!kFeX0>atl69YLMwC6%y(zj-rIKx=3T=L>XUJU!tM!BD73#!uNxoNsR!wZ+sn7OnO!fH`8gl^#$?y$dWX+?6(>p%s6D*B3^yTQxzzR6KV@BK$GUpotBb$9$BCc1?#R#D%8<VqGxk>1MLur+TjtD^b+h(;MNGW^|3~)!KHOL4^S;0C%|=AW%g5ti$`v1T=dY?$C{MXu*d;H^l*;?{q!aT}v2cantmE2}%eK%OGeHm_8k2{^F_ADLjS{B%>ysZCNreVnkg}pGsWe`ionS&LlAV}qzIG&Zir9Ct(=5HUNRJ;k1l^7Zq);WM=-!}j0?GK#7)R6EnXwB_E!S<CSMZ=|?Ir}BO2?7UzSf(Q|4RwL3}(A0jx!5jQ8QRr7bL?Wx<Rfb8%^(?igqxRgrM;0#Ke+yLsjBQNh5KmMS<&Qrc5eGYaRZu^i`j(a0XDgG{LL>z^wF5k-{kmFK4<3GMNgDU^0SS3|EslYrdckD-jHVP~p($5Dwx1GM)uMZP9iEkh4P+{#+#@r78+0EZAIOOzk_kZL}ypec&oHef;b&FO)#6LtGRGZFhrgpc-_~JTkZ<J2HYJKYaZ3MmT5usJpREGmF(Tu)I}bnTk(u&l-Jio%q>^(bq3d-b@PBl|jT?t-eek8K+QmKM^UjdtSKh20gnlcR(8<jb2mo*?&s1ikA*gU9rL<%va~$GhBL*sm+BrGN?eWHW5f~iF*46_ZJFY21B+F(Y5W!qgN>ywH^b@v-)J0?grSQx)bQlw#<=ah5jL-4VEA&ZfdS?ntMypaw7)2E_lb_9z`IS0C*T;!E}v-K}2PA0Vx7JY6oEpP}GnaZ4C{GWegqU6z_d=O6Uco5|!@cWrg&J9GG#>v1FET`@-h(7cC}yhCTab_WC+!ywwN)!KLnneR*-(2SJ2v&WqLg5|Bb!-`z)I&-rhsFqXr%81NORIoC%iE=xSWdkl{1wLdr^rg=&#94+@Eln&2{#FEF6jlja+=Ql88slVqO3gCoOyWZ>OKxtUW4Z}32|Is>`@FBC~-$3~1Gghw;2otK0pJ-+`vHn<PkbOcCsLC0bpqkvmbkKDY?#&HFiRDEkN~t<I3@f~HS4pO)Fc<2g9I3%FzDY#rBz9hsLjQ5)wH*{sATCuy%czybm#@0Pq1&RN;u7(oJuJ}tm=giH6bfqsls`IF^-iLWZLOo1-a|MRBb>&-6zHCv21nnZ3(M`4vWB!Ewim(*5-tJvfCOP}nT9>iGv{WK4Z8tlp9&RVBVk@u_=O1RT^jJEo2NjakS*{EG!n>a<~jLgKooo0dR!8O)s6-Ll#)_iDA_-EN?Wju))ax}977rT7Ek10YR^n=+{O9#hShr2*hu;x%lnTvXRRS+TsXa)!PNI--Po`>_+wL1&CU~6&(*$X4a${oy(pr;4kn_7Su~ZnI?XDHZ9u1@Onz&4SpK1DAhxnqRPF7EL*q(n)$fQn3W*z(L!k~h=#7&y%M*!khwZbVD>wa~78WqE<4QS^9WeLsw^3vyZ`_z;wGs`nML3I#jHVBB28>JTt{ain_9YGX6dWJ$Lksdcr@|(Em$(dz;v{azS4vlsLt9ph4}t7p)}9n8fVz<}RH*_q3TLCwLamX$!YqT<0B^}zYOjamw5BwXH!B*>tGVJep`?*kjOqsO)>4)Udp6Ui?UZ0q=VvTd^Fuk;rbWDV$>JSh&))?}04lKSNzY80{KzV%Hl#zFi7@L{B&0wR@#^RxtlV+lhP=rAtr<<d4MK^C|A2Z};U%G=k1qIHR>Pd*s-ZCxxxJ<s0U4V9(mK%^krE7w$gzIySc5`gqCp3K{jgy&HhB>6Wx)*Oi&JG_>_XU$z)e|gh=r{adRZF=i2Nkp08o$@pPskCGIWeOl@;6An9%Vzo&m&p{2_HKk)|E_AFy7K#wqv0Q6x$V3-(p3fGr4dP2@jeCZi>hzB_qRwYnM>eqsrK^jC5GC`fTZ)(7U+3sW-+Z8r^n(DCF9ArO5w_abS(e7?;&8mKV)_p458WM=nnJF)|ba%!Nk?=DV1Wa{YKZ1I5@(cFyM#|xP1A{<;;qdRK8q1g*;DQ^Rc(=j8-6=xH2zT^?r08E%#4r`r5%tb`U2AIjt4Y0R?CdS3lT*Kw0Xn@Ss)|H{FQxwB>^X2ot7C?4y-X~S%o2|?c#c_>q)R~05<bC($8@LOvKF&A&#1^~`V!qE7L|u5W*?^q>(2J@JNROIu-=cCY-L?fO0Pcqjp(L<QFz}#s1p6Ffil&V-AbaWSOuSaO*Pep6(KlUsh^i{5Z8{+i+SyF{Rt%oT5kcsc1{K_re7|-Ue}e1#+0^&9^ccPcuCSX<okBv&-f~_;LpE#mDIYGu#Q2#zTMECJ5Y$1Y(3b|KY>So~NGEWq!;94t@d!Nu&4<3s6Of=^5d1J;f{(<NVxWp6c+q_~9eWuwS{MtB!cm#DC!F_7efbYWAUL3vuChN4$Z;SRxG%5yqX+~x6G^4!Dss{=Q*;m<i5{z@2*EkJ8l^o5COVelUx;lM(zpL{+@9^CpJBs%(>|TMx6TptZ>zmbM#m*C*fF{n#l$QPYEQxA(w2ITnKmtnuGP#?QU#ypemOM|>K4DVd9KOK-ID2{>5V6d^BYS+vB?NmOIfw2PAsF9NI(lsA2E0)(%u@C@l92$P_gJd-wTdd?=m<kWa>PSptW@lLT@`Q;<-?$Rk`N?oSc(0iv&3?C|#kAe4j^pLfQNi(Qe27=TN)s<gT>8EIRyDj1m+WF=7JL5P33>RP6({2$yW`l9xn*iU|o#Hiz*$cUEz(yE#uO8Ke|m!uZyDi`MY^m}FvrI96F=&27(w&Nni363f;mNOPA?x-^l=5Tx!g?4p+=y6)0XShkd|@ySuH5Y>XJpfO~s0%)OZm$cV-b5t|~+%H{%&l+yhY09&;JGH?eR18AOODY1pQX`MR&eo}hyvHXoxBO@+c@pUkD9U2t2d3ahVJ>aH&t(@~=TFRT#}zcjjJ17HVisbx!(-ISp}QsX9Q<EPyyjwohc;UVr|mTq@&6z412%dJw$cbFgv@#wn!9xcu<PI*O$2E$fx+f7w6*lgx3oVb^6!2&pM;|qC4YlFHW>62l?%bz#a$y*N|E`IL0~1_Cdj*^gQG3$kuMohi>Tnv^QK^WV4jVDC>ei$DN>_#>ky_n^1uO890cq9hv%OU@CEb-2CQlGIlzTy{E9AUfGsO;v)y&?4>^iek@{Rp@LXN5G$*b3L>QxmeyPED>-ni~h5f@)4E7jo0L;_7NKK(?Xr2DHKyjl$?2CESE5N1V?2#2qz}S!EB9oykCIsf8(5(<9u{2_Yc>Dm@9aL3~MWx+Q2k(l>e+siKDzHP^Nk?mEAtRnA0siak!AV-<nUi{5t<}ZgG7?yvVN8x-aT=UJTUsy@ibFUmA)2ub&2%V}(`lFa8WO$`01?i_UK=hR#5p9AhZR^mG#$ZO({;gvevtZMzcWp`m>1M$R}PzD&y6$OOiec=(OtghgM~KajLNesLvBe&MnHoWFQIZ{jK1etPAnkhS)y7wLr}3kg3uqdAtUK50bfmer#yg)(_q`GxEu_i-Re16oXi@~=?=Bf$T2roD$ZQc2OBDPD=^CifxFF8a?#a>FduQ>oJ=arx&wnsE$9rlOWs9>7O#08z(cE`4lZcZ(^IE&TL)@Rj6lvBApD_US9@q;G{tr^JZfJyXcB1E3c@#*Dr4$`u-MbjGkd|Fmq1%k>^q!7nY=(&8wYwbjO}TJfuOdlaJVevA|d$A5Sq;r;G1^%`4Dlk4_j<~Q!6u1<Rz8Dt{(9Y;VV>hrIMU{BRRd!CAdQAz$Z^aLFYplSaXQv4Sf~tj*+Ek1{HPaO3yI*iDvc?dtHGKoqVa+#0){O<1q46LGFenfv>KF5lLjgB!wW&VoM0f&$cYC8DhUEqU`Kju#tHHEA~Lw{O9*q$WDok^kTcRQjZA)ValAsY0P!vF#V2+&b#~}1JQZh+MCZhCPITihk`}~icu3pY%JKSzQf?)7VNTv3*WJVr<2A^cQt*n=}CLhEA3M~M8U#GaP*46ePWX0pJ?wJxIwkfJca!0N!pb?Gw1#UtBf!!IMc_JV2|gpF50^zn1i^1mk4Xed0@_&Z%H}l;fc1`An;@~=3y`jQset2-amo~1bB&gHQ%CM7kw>83IT|!i&EDKpqgnSK|SOA-&zTaY);=JDwQyvudXqQ>m;oSapV0&;8&7r2|&k9aPS}C!-#*HP}euKY9DkK0w6!5o5;@EIqDIisv`!U#R&6Tz3iGt%zt3<!be|S=~{+>d^RT~@4lv6ipVLZFcJ3T=paLo-E4Y_3JjvuB)KB${ymO<tIBuIqqFAzK-`3*dd6sbIMEca5>R!1eXKB~pkL*(&7#A1O17zDYTAS^SG$`4&)RBGhDU+B61+-YmJBze@0@tvTbQzv-`!~|X7S+}>mQ$~$*!`Q2-;69LlpH(rJs#^?Ez8cP~Z}210%kpUk7Tv%oim7e6JYNQ>{!rP-K!*7<XMRyDEeD_C^3A3<>B=vP6mEbGa9y40T6F4l^GdBR?;`w4SAx2Ux!%!y<u!4GNSvIf)*0dKABq><p}Mg)yc)kmU{5S+A$*B|QK!sY%a5lf6xQ`vV>%iZp?F*8A+KI~5|m@JN>COvo(upF?22JLO;7zZTv+*Hr+*FCI$Aw`_Jz=$J8tGu<I}9*7s6{l5YBVNVcoEw07QkWE8kTBTNH*3w#_YJF6e@F`{kf<PDx5gkL?<E3qxbh~sVsK$0M(Q9rbXO#*8=sVc4pO#lEY})`DX)^%s)?EbeitrG7|B6j9walq$>`UJpF3?BJ!yy}!QLJLFTQ_QW<I9XO&dic#b7A&=Yc<osFe+rWgphc^S;u@W|M5SQhE+1SA}eniisH1a<t-``houA37Hd2&mlF-p33Dv_rN<Wv!f!Ky%09@jo9M?&;o4CaERdDr%~EZ`rEpdVp*#z4DHK2;Ps<`t8Rak)r<jG%fCtKKasXOs7z`JnsnP)ezkb!Sn%!VSN||IzNfMc=ViUXozyP-ZpWudMpUN}R7|PTXR$PiHS)Y>PClfz#gm@+{iSJh6nx`&j=h{)uVrF_+gA<eq8SAj=K*GjFM)gB~6@JTaDOMRxKA}}-e$1gu!mk<^xf3%eL>ltYFxq4mhgQqHo!EI2mS%AXePoDgQ$d<YMdy7)KfG6ONGu}JbnYZhR+!ERi7CZu3`K(4pqLLHbxHpcRgeUuTK0$-mlE5ev^D+m8BdpesiZx<v2)^&>Hw%qH;-UrJ0R8pCTso@c~B^$g^r9j6gAqh1A9^Ky$gGiVGf5*-RM!P*cZx)$WBA4BF>1ox+zEN4X7hP0Rmsmz)XM>7(vHTLnaiaexJRMotsgrd`pSQ_#<Vol7EHB@aD!NtW(j2^ync}q@o%>9uLjA@asfH3*TNDRdSh=$n5V(^xzL#jKW0JDx-7wDVCTjzHoJUd9_&|UlIwD(^_GD90x2-A5&7^F+_r<pye|{#No{ODk13<Xu@UBLaItx{A*A(9Yxou|FIEj)oCOW3$gvVglLO1M{{&s5h0>4Z?Hh>E-F!?UwBf-iS{o-9`SV2y;`$6)f$|7Tr&(&aIX-N{(g=!CeDg<*VI}>$;yj4_eeBGW>J628If=|Bc<z`PSVPHGQ;)LgDiyy=w+0?`rhQVSsIx!e|^-1>Fiumstg&Ygu<O|&QQExmEx;)m6~Fa6@BxE+<k;Ux2DPRG~)3SRjSQPBjc3+7?Y)}qP%ojh|~)-x|^bDY>LG@b2cr%!sU?bLSZTXD|$%NwnVN?C6%FB?G+eCr!kPi%#GSuar2bQsI`wvE{}UoBt#abinxek#9z_xiIQ9~lhsv@r=8L|i!zsxD3Vi-M33;?6|84vsf~3xqlW7}<4KDx{dt1bGK&|f<s-E{^-h${%+knYu3MxRf;_bkqfRlYb+Q_*lVLsQ#HMvKT+7PlV!Bp?!G1r<X@6L&uQuw+QA~w~O8&wGh2N;Nmb2+K2eV}fP*5Zah6puT^9bqz(-Cu;T#^P!2ErK68D$g^5fPC<Mx;qWA;TDoEpA2H5RPQ@hYtqHA8Hn0qE6<C&6AG4HetYYRpBN~Az)%Pg}gH2WopBRbEua37@*7Lzh4PHKz}}G9wbOH?+;w<qJ}_1tc)2P8i-gy>V}E&viNF#U5li9&WIFZ69}vbZjoR)UC?BnMvhMUhVU1anoHP?W#OAYx5{N14>gLiCfa|oXpZ^B_*yuGuceHR6Udw)eNPcT^(sJw#YYRSOJGu$IPg#A+_KulLr7ip(?8#?4SFpL0Uqin=cpE8g<&D0j;E;B$}t?-xd63w*V&RLJ#TD(0-1C`jITyFZz*Z|IwH9D58`}YX5s*|R=B!+0^{D&ASDkK73%9Bw4b&x7?^o>MXVu-H4EU}EgKKapDAZ(t2BmiW$8-u(aaFjw+J0w+wCPg7~%K$7m>uG+Nxu12wQl<Zt}hsAZqlM%BLs(hs~IC6NRmMk``7+0o8I6{GM+n@6W#$m|)~el@lzPLS-d?!hW|JhRH@MRmN}&AY?;Q0onqsd)APY)rF0sa%)hTOUSgcERo47RY{#hVT)W@E=RHlY{fFLN)B<ZfoGogvuF5dl;ulq)q;%6h(W;%k2rs4wtY-7o<lP&=0G>+vP;%0h6F~k!S+q%$H->U(8x77oysvQqFCvT-S$o7biKsJR282FGdw*Ug=mJexl$%jHCREbE?O$F%&C#!T*&Y?0^xj!{z)^RK&!h9*<7qj6AI>1Im6b1Q-Qb3&k=}RARL=zg;KFK{-gpj%S4OZX9}}mjTWXG)xpk>XZ9Fi+07GGVkk&oQqFrGLDBK$%q)ia-<ivHx|r$KO6&2<o|l^0O1!gvrz!!_s3;7iEm`3{KXb&Y%LtFLa}#ah|2vh_oAKjC#sKrC{R7Gr{S~_gyZS9A8G?_YW7s%y^q&j0k+RO8TKRi-z&qbN0XE}8LlX;7)G_hvd9G$=IdgM<J+1P9aRy*EL|7O%`oMCPC#b{Q^vo!@oar5)#{iMta|Sn1J7dJ`t|}bVK61{LA)KB6b5O7Wz^&(NE_WU*bF}=?!IE$><MW=HY!(jrh=WX%q<fl7gY68ExOwTJm>bu3ESOo+X5@`tUYBg0#tAiWG%9oQcxMbj%+$gJC5Vz~Jr$Qjqh_(Waq%m@Q;WZ1iv@a;$FSj~b-Is&hsK!Q?fbzS?caKoF3C@fbi&eD!*qQ!Od~~N1i^=~Eu%jX=7gSB(abrg1o2$lT$hCgfy$TJcLD?FO=@FVqQt+3krfAqWr)mCQbH-;WJJFyR}VrjzDuiMxIH8KbS_69Hx}MJx9)#s?7^H9CyF*KR9Ke-P*}e=(+~Hp<ROB^S<vLAGgO*Tj=uP{Yl6b$aYYpuBX21<KZO)Y=|v(JjdXXC@xd9V9!t28v%jjYc@VCOMSR<j!3Y5q;da91QmoKwpzk?tUSRf^SlvHgVw*zVijPu3{AqiCT;dTgPAvcDqO_RuF%P@DQt?*nWS1e?DKsmRT0!r)0~TMVTc<I0rJGc#xWiTUI`lljmrW7H^r(=4`BiTQcfFRMlD*zS$Ii=Lvnbq~^)lHg+8!D|4XBl|=cILe4;{2Jf#p>G9)Y(UD06uZi87b5w1z63S6TEJDy{JM<AWBWVKv@ZY)+Rvx-*V+Nx}@p)|%UVG(-UST4TbKbfYB~nZdZ&Dj#JneZd(VYN%!_5={U7Xy=R{{xI#0WTBS8YWSc^6UFG5ibX)jZ-%7T7RE(6=n|_0Ou9(*gDZhFXByo##N518bMw_?N-kmV4@^RqyTZ@C%Ac3v_JmZxlnb6>;v5&`zTL7|CFfBPvoLZE0xd7J6AY*H)^O>!!sW2MF2fD-z*5Jaf#rMaoiO~SJWTt{_)@Dosl660xnn{DDj65STiEm7J>nbE=9z8t9ESvwISFmXR29)eywXl(KKY-@@hBfeUe1%a{6*oRt2VVh*gojb;B<B=K?sX~X<>|_OP)V4yqqU<uW}=4l*E!&na2!7DYHpQX<?N9nVpXMj)-xY;6*CxGsnE`H(klz-QG)%`09`z9P|eH1Q+TRh_y}3BGU5tM0pgaI7etiH>D-Ex~z5u{8$w$(6Q>fvsu5ncUa2;iJ~ff0>*Uc%sNhFqQEBkU5wg-iwI(f%IAq^1X`S&lP}11!f=*Dz`r0OwaxBe;gWUU3L*SF*UFbjISZjnJ}f?^i&I_8SzHh&!6*wv(*QX9bX&(mt(c4so#QNp!f3DN@4nyLP(1bo1YAG>@NNe|ku$&|s-1U23jNC)0L}_)D)=XUW`}hGoeGeF0((eSmm?zU{qK$tv`wM`2$y~VU_gEh1%E%JiYq)J66js*N>vY~$|EKOc^IulxNNyYP7F(DYY1%BM0#DuvQ4QBQmeYl(}xgN-;O!dD%8D0NWu6kwHbpVHiEU1aWEaA(#K|NM%zsRmqF_%T5X4Us<E!k)eY`=okCH)7h#^E)*~y2fk;;GtLW{}At{N@6j%Hoz2h=3hv9BX3tdlYsc4$kwB!ISBx0kztcS=Y&V;XQKT~=@PsFk8HM7c>fyDfyp9J)WSdf6<u;Yj^eS!UH%i;rZ5{NPm{Lex5r`46lnyM-Dk-{6=!2Z)Pv;&WZYf?EKHXC;p>)(9+-?>06_vcXdopbonvbdDlx}#mWo=|2b8R|TSErWxd119j-`^mrTSMKtTAtm`$)aKmlI8|=fm@zN`_WfXe`I8}WYN#4N0b<P@{o4apvbU_hc;%BLDyVsa0VW8-e6{I&Ko#-3>>91GZwQ@_#9lst><Qm1UYnmdQQT+E=7%2vD1w;npIG{H?xOaw5<}Z&3=Dr?B7Q_IV6I4y1NB{3p$iwZDv-OMv`l!{w3b#?f6pV<=M-(;FE*(QCkFUc`4X1=sTAD|Q_;jE@&6w}%{b_!6-CfPWi!Gv0tG_Y$l9L5^Wp4YReL5)xHlC~<Ng#`>_MQDV$HC<KVy#ym<AKYeOJoPvOHtCQI!3ej)$|(6qA%b2S7><08Lhu58hSXa;RyeIVxz|HZ9-YM*wHX=+|h0R9?1#p@RIX7=S9I7J)vYerMrHse$o3vVOIX;7#tCk&FOLz?fCT;bFk{0h#rOgnR}Rg9zUUGkQ@;>XM5!ps`nmmej`3y3MY9QddzQVTPK&fzIDjl`j04|B)uW;WZbO0+Kbu72|*5Hi1S0kgZ@9L6=~f%KeMfaW#Drz<--~==KTEIUlfy4o4ywoCFl|t!1A^067O6Nj4cdKLuPzQc$dLp(_h5RE|AvS|kjEpO+$t*`%2a3&m7r&{P3bU9ylD(#g#;0zlhIBVZ3J{yH{Wq4N{q5Z&9T4}gjAKYLC<Q<1UEk~(D+P5W;<K11}mWr!94_Www33+6T^3-6@*EjYk<;*=QW<Q2%8#^T=jrsZPLTuqR58|l&^Es(vS;80d}Q2f(J%<K}=@bOly5eKC4KXtq8&J#5R^dhl9@-#Gt06*JNvH#ya1UWit1*0mGXq`}i3|aq+c`=ASwHHJx!#HsN9rSO%zmcq%Sj5vMNeQ2t;^;-<0G_KvR5jkxW5}?VC4Bc7@<|>7#sBNHCcL`JBAiY!{dt9s3SGMUhoq5#l+t;YEGZA>@623{LtoLFx3eX#pp@?BGTaokDYI2Eu(e^Q^qNg46^~bw>$Uem4j1P^u1kvPelEORdTY%$JS+tqp8yJ-R1zL=ZDBc{k+4@GZ?Y=7gJZ2Qlrp6xQzG9=YyE%o0uccb0Tuy7@kgn+CVgYo5s3)?mxVb+vmKA(7SR}r<E*&Yv7&{_geOjoG;Wc)Kc$>`9hw?RsCGzHzK%blC=Cs(;zEg;5Td?<s;ETV(MZ3MygL3BkCNR}nnWfP@x4-~krlC_iL}eCA2U1*SE6o-c-$|vDP&ry`A)AIGQ<vpOrlp8da_bEM!mZ@h*<JMW4Sy!oL>G<xEsG8j+kOtsi=$Wq@v@dyd=(yXUIgQ-hHCE%eGc?l0(LNtEk#LA)TKjQZG=MSRI!9B-29E^PNLJMY%UsXD0f`=1>{`CnoDC9=5BIE+pEX4wB6*DTUZv%vnRB*c=z#S#2`X*Zg(Pv?d=ZJ1xoPt(vup{6(z+vdYA(RV#@}aZ2|UIir4Aa6KP;e5EJEnYy_UBi0il!}?bpJ;D`)Tqc$#358v$%fLrEMCrPQc(~UD<nXMbUb|TJ)mE39$Vy()=~i*sisCHjndtL!31175TqYd!DW4!&bJ3M`q!aa_@>HFeQ=B0qugd*6QjgD^thqef^h^oSBWl#yT6{46%7W&yYwC)b>?KMHxk)2UOP<-bwy`*A6V&vYD;r;Yx^kR}WHNTuUl3a<ij5mI#Hq9Ba7o<f#JDbLBaW$rHLGgq9jeGWqp$VmqMl{q$zhRcvt6<pPX6AGE_#dmAB#NAv?r>AXk2ZD6V?PLLNbgYyJX^Gzpt0!d*8vThu)4H0X>B%HgZ~Oq#>ghjt_l>Oeyq=2PJw660+e{WkWcvbV?Jf#7!iRcWY5L#)rf<>C!pgC`K}tp-@M3+fA^pA<l+H-;hKR6+C)KaYI}(r(H}jt#R-?xr8K_C1;O0?3Nmbi1kE8_ttbK4L@@UF*qefmpY4jNg*<4uXko7FHZ5*8C)6;4Uz5X5Iq?o5k?(e)n_eL5NEX_+ce`e?x;>mTG?Y6@eVwRG4Z1GXDK!0F^L^>jtvo$kfFno$P<;JUpg|Chu4}Ru?Q_<a?zL=v^^<_+>M9|^hxzI%Y2(LyjCOP+fhZ^PRsoAaLhqtU&PgEM6}^HA+Jt0tCCaM6vh~u*k_qn3%P=9sU9TUD=u>h2@D!EII$p<AQlI7_&^+RumFMw6c~U(0S*XQ0KotVg(*-00&JjASOO~m5I}?o3iu#`1rn-Jj4{|0@{mxww6^&oD_0pr<4cBc?8<3qHspPiVd{H#iadWcqC`|h4@XRMlZ$bYVLdDkmG%*xWSyqUnoZ6kWY_sQ`-(0~fR?oSvK&q|;?pOpLp6G7m`T+T^`4Q2FEXSE=P(bM>~UI2WXGTRDyqgnF2(K_`|7vi$nC~P3cYkXstu*al9yAmZ4yRhF*3{!MMPuEAk~FTRxi9}*EBDodZdynj}@U(L^;%8g{N3z7=Lstv7QOerabVY&bWJ|=9n>*Idr$4@}$PZFs<B#uwEL9B9<RSK#_v99M()nM#_jGOItKm@^5NNT^ynrp79b*(G;UZGPGBS1gL~7&@EpAgLVlpNFWLVQWhtoR*?f#Bh68YiY23n6b=lc^BfI91%M$2fB*<U5fBhCYyedq`j<WYK8w)YTD-VgIep4Luxvq4%+T?%{<IB{7vK{&lI6=ft(A&n>aPt6OD|riNR*SULJ*x_P`mr{1kk(Shf%pMk@jv#F6)Mm|D;R3-Q_%yHe{IU@^<L_9|#-u{}5pcDKh<qY!wB^I2FQC0~oS`DXeV5E&QCad4@(Um<#l*d(44EslSL9ufodpO4k8b6OB2|^COait64LeRahXTD)W&WMU8l1)V)F7CCl(Tx{Gl!=?pMomRW%anxQX*Xtj#>bMdl5@Sw|g7r#vE&_zHSt^|=Z3<hA+Sq@4fo-IgiV}4w%-9y$vJ=^89z+-Qfu&cWNFPvSheK5<w^T_RDiK`s-2Q!irLCjRO0F&+L3LYwx<|HzEc<W$z$uAjLB?&h`{!mesUgsM(MVgD<tX#Eyw2Z`$-hR6SIzjlPqA5TOABNwY?p|of4WKy!HGl-t3Rg6;tuSA#cjbOAhaOLX+>kvNVn<ma?DhpEQD0ZPc{vl>0BCZuOwW1ARAP~SN_4QJ>(tkht<tGg^q$}BcNmxt4T8o8`6242(A#KnSs!xaF4LgQgX&S%0q$~IhP&xZf=v7PFry~h@*_z}wgs?OfGl2VEt=m1XH+5}ahJ**7QA9i$C{r>u&Jdzh_8s@`~eO{+t_+*iG6bo8D&@3CjG<A+rD0b;?_qIyWQzF9`*-?!`#WO_NWjs&nD%wwfDU?a3+j+zDZRNkJ*Hr{Bd1K*0{Q{GA{0jEf<ns;Mc@#l>ErtBrgY*&!^vP@B-=SH!#B#UoWojcwj|d$icb7zmC6>%5DK>K%ljAP7>H9UEG!MkPK?uq`!Ta14=AGa#lb-jt&x!>()B21NtFP_sH_BO52OSz$WD$phraH_5ra#*aKWD1f|1TC6gi$u?22C&iHAJWG=GlU1nMNB`OF@aMDgqK`%t4HPmvvL0r^a;P}&qQgZI7>o3kxrI|-|HpK+X?pgg`%W>7gy%k}PYq4;X4}rhUmwy{ZoG4Xoz7&JAq)ce=uW-qpgRRD!m8swuf~B4lZL_MwTckXh&GNQ<bGdUhZPM~Ew_3zIdBG!umBGvPKCo*lLDx=A3}43DZ3Q|4<DhD7q5xs%)KtoyyDSz-fJ$&)Ry~-(##+>a`F3%&?F@FTWn2Ivt_FfCf(IH%Xhuo4D1IN2RZij#7xvc(rf4*Oxxm={d9DBE>$$S!%g6#RB}U`@58>BvGTRm7OV%lrlusixu8<2n33v#mkC|H0Un^=QYOPkGA|paIq`~72ZZdGLCcD-609nO5&!q)m*}K0?;>3El`?ZXk`=x-ojEKQIk&eUa5y~z@+KS``voWxZx4@@`!_aA;qMFDh@v)5)T+@*IR$^T=|JlmG_%4mlqPV~!5y=p2SzfNN2E{**?wt0O8%A@FMZyKp2q7mP>-HM$Sz)#~aFFHnm*35EJ7*I%&hru;c7^B_@cMJ;und*0U=E<JW!%93`|w(_6o7ht$>U{aW}j1IJ(U_0O>Zdy)S|XHsTREs&J#G6uQ<X<@ORT#UWBO%8WupNxpqb;`8s|`yt|XwbZs%U@6*<|`Z)NNvBecvi5<@M2Cz0yiO&DYnDBE^2zC)+7a&Od)RhE|vfQt*rcs+1f{bz-aS;;s1!tBX?E7b<A4^VohB2t8ZkTbOtEh|`wyn*fcWgW5fF3ljCNm#`Mvybycr73CgdlWJU@>potJN12%LX8?FUcaCOgcBG2)%`leD>ls>XBlzKaKYGxl!!8O8#Ibiq<38YY*WcHDpQDDa%Q|Lvz=7p)+LWZtty`%nX><k-bJH*$tm|BzYm=T<?Qi=shaKok;9f^1cgr=Ogt|@2_020xANb&BvcOqB8A06W8*_4!jtRhk7KgoS{TlO1hl?2Y>*ZId~<nO^!Un0#GXiRoXH{v5SrWu)+jpWm2&Dse+Ptu}K!XUZk}%EW6<??Gs)ZbUY|hyO>W=3*79$Gps}gi(0Df;S~TB-Mc&B;kbUeycq8Utn3ulioTPB$sER>gdHQb{~#;8$mYqG_tUtfXUmu5_t{L0oa_f^bg`~XP_kiK2n|nc44!y+86(cgtw1_Y_?sM2{BcaKs;|$Y*RN<loKm|SMv<{jYd2{;vm3og=-_Ohnqyb{bm-k$LdLX~O$7cUI4duR&%ss9D`G3xG2#zT$rC3I5{tE+j^KT2yrXdNg=7f>U0s%_ne<EqXbE7;I??DEBzF=r;AFf2)F>#(nQ8%jgh8coY^Ikt$T8(_1YpAgx{REn5oKkd7V|}$)=kX)twF^m_S-NXQ8gfJE(=Yw_hu=^aMA2-e_j3q)9h}#?oLEJI{i-^AZGt_7xYprD0OWVtx+L|WyRxTsUc<&*~RTs2+JqvT{BO6N!&&3sZ4a<mK$WjD9J<UA3q^-={`2mZ4eO;Uc~8>PUu#6vVC|E88yjT$Q^Dmxy<9`AA7OpEP%>bdoyjI8%5}2X=o4rIbuAP9ad`ud#W~StXTm?#OPsrN+nBGSpz_Nb!dGL{ayp@244Kdf`K~|SkA)2JRHWMvBieXUAjn7&8=E9Z}Q6_&ElHOminmwBV5+RK)H!Q5Pl^Ct=V{@L&H|J6rKr<ozenAGihA;EgYMv4oB1(5zAT*z~jTP$XHh1WseOCcDgiKm{7c3FM-4?SsLeLx6E4GNnxsLYb;|C4~jltPMi36c^m=C+128i(@JA5qG4l2xjK=JVSrXQ<7_dHrwe%Ur8%g+rBt{Wa&93zF=ro>(WMQ0-N-<0U~y5k(rQgW&wg%YXX`}$>wGRN@2R0sX%{Fz4pCx&wSKFttEA{bH<)ujTwRetr!(YjO+C`~H*W}fliz^EaOzoM&^`&eGV&$R;_dr;H3LOw)j^T@5k!?1f@yYn%tPnvYU&?5uYijZA?4xDY|Z}3+Xbvrt$9R@r_h<4b|`lLWsl4HL6rr<I#Y)Ol0;&2r=v;bz#Z$rM=?4W*ew@0iQIG@m;Q2D{82cVP(2d5P7<Bj%p?_V>V^X4<8*OQ#=yWRW6n|S1G;SopaIviWIxR!<R-7eXB{WWwXN6776JjD%hOzW5IEaREeI;9EEqKPU=!z|Va=m6_x5MxD0kOWUIemqBqV#yv}+}PoIfz=t&In=!`8n88GW5hual$0ye!?HPCYJ)N~VMmte+Q=zv6(pa(ALl!Re{SHf^Lejlw?D!t-=saux}<TrJ9hN}eDEVc6LbAa}s9f=bjI1}HgXbxErL5dZyl&CyRDYZ*(goN)^l>}O3_depRF{;6u2tOm{?rol}5PJpJS1%IAtvsz=|B8AjhV*lBx2=}ySXF2*<Yc573II_t2@{$rO8@Xh0vs!q;&<W<Z^wbTb4fMH|#((*>Lypx-s|}{^jF#Q$SYzHI1cR57ViN43%GWh>g>(mk^c5&(;>)I_9c!Hq+@80GvI|+Rmn=0ia1*Wev`>!RUjowFvh(X0O%ei^x-PA#i%|>}Xr5E5mOBftm$uPK0WgIjZH3l}H4i}Qs!(Ph%ipC|0}4dk-$7TBwG!ExX(+V6s*OV#+t?bdJZN7l==jz)d%Xw1h#dWbdCC5v=Abz9C+|J_ekmOBB|&Y&eXi3pa+0D~WEpjD4MDE@l)?Fk*+IoSq3Uk{Ts@T9q4JncqILG4a`LvoIya;o7F8i$*~aIZj|yhFm!b1Clp2@J93(Fu!1}|_-yL$5!1m~ZkT}o)AHb$7`zsPnSJIbok9NPZAzc^#%7H)tm|@p(0*|0x<2%8AxRuM`JzY|dvFgNQ%G?c92>~*=KGrEXnn?eR*TV$rc~Mz56#gxq1&;<|Oz*dYp-MQOLfU3ff~*sg6KjF@Z7A;~%0~)FT|(KdWOaM1AKcm_NNN53u{NA>znkKiP?mk@_j%7$7+cyzO}&6uL2ZKYpL-QasC+}s1f<qLM4tAjSV(kztyl{G;k~hBedjUqcVo{p7@c>1O-<haXaNNc>|;n!zs>&Oj7Z_dJrJCYZIfliid3r)rleMDqSBmO#_JtuD8=h~Xm_4wsmHG{Y(6;<1_Imi%wz9cAO^JrV4de+jI$;Geor%WLB=w3Ke0Peb-ud6+|q$oK4Y}GP$K=LkV%jA^U<??nHcUskM29No8D%^1mMs||E}nmkoM5%woa<4y}eRr!!h*muf$&e@E?)_`;QW9Q`T$2eqKT8Q{bn4-SKomN6kN+NbaSq5|P+$!gYOr8Ksn7IU$vbtX^A%j!HlVwf67J9vt3bw}?M<=fP=5xf|{m(KLneX0n*XC;PhemtxE>P<*#GCh)~`x?xvGbT1npVz#4QE}!Pc;uo=g?pDkZ#Qv~_Bc+nRG4t}n6q0-hYA^bTE?`2@ElZ=81xk2VL)sMQPrX7b6tdQq?-j#oXk#=ZI|(fHqWbWvH`5h`0)>|P!+ih5XU*>1Iev0!`tEmb{`0^ND)IWr+>-vEF<2>^)+~Jb<}gHbucLVSVU+o185KBuSwax91<+zTRKAe?Z_9ng`Z?Zz-m=nOuWiTw(?;s{H#hjM93VmD&h2rN$i{!JaGy2c4^d;(*qk5D9RO^zB(3PvtA5*g(ktjU&3^6&g(OTWqD4}~>2E?Px!}WRfbfKP-(A}jn9zQ03#i@<;n}$XFhN(*-5vl`Mh1yhN>I2QO2)EUVqT_!tIJ}Ct4CE8Q-G;&Ri^8Yz-~eRHqJs=dPeQ7Kq#;IpQy)m8$xRsCo~Z>F3^v_sPa!01vn!}@VFlzKIS>itE7graRRsula`f#qvk7nG)4NeUj8-Kl8=GoRa&lu2tW#eetF0?_H*VXEl3$Y>6Jkg*Nt*g^#?i2VOb&y;^j?MqMds-(J@;l35&%5Av$VZ|8dW|u<M{Q{td4liQHg2S`9*J#==a-xWw$>v|z0Pu2<{ahCH`z;McI{I0HmE9k2_r4%06O$i7?J0|9ADB#YH<W00!yLiJof2Z(fTCWQXg@!!y$O|?NgdB*WpJ|&_aQacEWfoP_%3p9BHS~t-)HUMdi+C1H*|08|q-}rXp0-FttXG4Vb%3i*eU*Hq+t_7YRpxoWPQ_9HLl!VkZX#D@b^#4kr11$qH0}Go$eN5~@t_+<{jaa8cb!vyBz#v?BHuYcSFw@4W_TjRLYOQ2wSjD+owO#=X+{IKy(nrTG6r_uKv6@yvK@nPvX2GZ|wKA!Tu?t>EjVe-w>q>%E5e~yeQb(ktk}%n=6$Jyh1a%uwCauCD3E=S0y-J}Cy%(*-zUm1Rh>4xJSi}MbOt7`21R{h_kphoyYLtIbsO9|rmK$<;T}wkk>Qx!Ah)MKDB7%WLM5o)e<}lZ;qIkOqsv`=m6-9VH+TKj3doxRt)h|Vn2u!p|;BHxK3Y?Dlqt0(9N0#zUx2|57O4;phToE#&=L!!9Q+yCvYFLB}x=+0^Z=|Y-bskZ|M5>fJ%!OK~knftmgOfcdA?x_~D8s}6p+~(QOJ5^Iu{j)0Y+t_kx-RLlpWA*#*VR=df=+Tm^ui(4a<MW@xDa7KGF;=`@3J7`7W=@~j*jbcO*Ig>p7qS<E~WFleBQL<)0fU1VUExvosuEb0|aPTi3s+d8(?$y<OjI{TR3@|BtA}ev!z#~f5{scwj{li-;o~yv)LJ-0pG`ZGs@}vF0t-jo+5_?3=)oGzyv1}*$Pbp6w5dj6jn7|FzQk)tDsm2oJit+@5zF;U@I!BN>M9Z<GnmVph5tFsUfgHg8(lBVJxVo_CTLrNcb>lf`LI$J(iD;N~dE@6LmR?rDaSgm6n-MECi9IVu3uHLGk(6Ozl+56~_XGKQxPAt4pvFM~69}JPsxYk;milR0nkxJQVxt!jtF1c|admnIJ&GfK7b>g!y1VFcroqAj|~x*$D{r`G8=gx~ZrDQBZuA)eUGjpWT395+>}!QcWNavzbC5P^B?zuX<e*0apc8R8UaV1xw|@7PfAd>x$TB>|XY>R%IoyX|Dqc*MW<KLd3bsxU6VFB4V1@i;D|7WvrD;om9!hB*DB-MFPGAMgh0>B#J~?K!J$@wR$G&xkQXbY~plk1b{>Yi!>l$l6GRS6cdbvrCx8>KV0<&{vcB-{k3FD?B__~oKPn8J%*HDgmcCRV~p=XIvqwiq0IT@dvEr0@5d7gbpGbaEoFc6q+!7UyAe$+heWj0IYXNi6$L|!ju$GLhC-@Q2ZHpVqDrU{5I}Hk3f!e`L>NXU2o8vy2w^OyjL_qK(-nr8P#{G*C6qmxz9%2ohXEEypa5clh=~bbUoWIC01+_}vP^4Audw%5wlbSB0p1i09Sd-gay1oGq48B9zjlyYI&_uCcGD}+p_*TZk_wn;ZaSPRLU#ZB^?QbWb~Dd;Rg^JN<bTf3&(6yv5YAj-cDrZS?wX8f8az63Em=x1ZjMq?_lF-dnHcG_J9E>=597k;#{51RV{gNDy8K@IM~{ptoh%{c2&c<uDBC+ehcCKISkXAYDF}oRA74(MR8nttmK-B*FF!neuN|{nS7oRcX9Gp*_@7Cy`29`#qLyr`6?MOocB*t3T-rZEb{48Oq@lvzvWRiZOgn3=EHW`A!`PACW2Elz(BNFeyQ9y3F*bBb-y1T>?&yrok=^G{_DTO=jE~urPT_lf0I5%p7+E@W>~7=a+0f@o`GNCS!F!Q??+=}8l#XXJpK#8(kUkn!)KBb4HEqWlzMe6{*WYqN*uX7N0ps&>2%TSU-He?y-c2*ATG<6M)SS^ZIz2Az{{hnGfBHN=;|ZOgQon2iv>OI2=<wf|?R6tg>de~zEp#la=lUTAX!-fO{;uzX0eW{>`5BZBR`F+>7>v75`U*bN2Nf_BqtGogH;dDmH=EE^Qxxi`8`_MFkB+wh+K#QYvIygBCZ8skFsYo~)C8uX?^;)*P_315+_O-PHmv<<Tr0tti2PXce#)0|e^iF~V+Xr2Q-kzuMmSqi*^Zw^Zk9ASFz%*5pY(V3N!wx>m2yJYK|!}@c<_e?i938xhXw@j%}60biIhCar2#5rsAjKjv+TQ_$=KgihO&G*T|UGaf5xR5^q-|mkL>M|rgO@SjSU;h*3c2Ivqc3;_}C|NGy2+9`xw;=VyPChUv!)LF1Y~##KQwecBYcfm$-Xu2&T^uk5)83md{FzMLeto^`B#r9k+JN;Un2GLig~{*y@3Su^O9T+K9cKYGg6F>>u5NTw4A|I(`*T4FsCJaYYnqV<VJMce7tr_c}?~JLZHeyDSI@790cYG{K;9CKyN-7Wup*4Uwg)XpYLV5yv)l4df!+w6GCK+<jbl7B#|zV$|d2(WOSxJxs^F9YwseozHg?Mt;cBDdkp83=xT_P8Sda?gADTQ@@-JvTJuS&Rz&9d@1L5Sadc_I{2K&-*@e<*}G=nh?Ye*rln|HI)Fgn7$72`mj@dmFb~_n|Dvz=WM+^TQm;rvBzmC@iP%mK4g%=)hus{%+?cf(>UWx*4fn8EQ2~RgpN*9uogR6zbSl%vikqEyYO{GO$d%+YWS4PDe4za|H`QWOO)@*BJ`_lk&eW%|`~!agqz|x9WAC}hG!9vJ@m=dAxh@h@L}IELS7;O1+$QcK;i5*NO_fL>;oxAw$9mvQc=J*+oSQhe)5bF4`m3mmYTqlWD%P3-bX^qXzb?jHh1BUTx~t72tw(x1jKx?{?es(ya~|i3xUm@-sAFK@$y2B)OFT=&*EM2acis0EAi~;wS8~}vn6g%mS~=LCZASC6(|C%4McEiNO;qi4Oi*m8_O5HJm^D$9Zk5%ov6z}hs+x~osYX)Gh*+D;JSt6xLH6oFqu9Ut+1RMpOIhKjCVjn7m8%sRyNKMybb)Drv4G-Oz?`b6oh%Fb@6EFxH@5vKzD;#CQ4l&$?@i$*Z2%gk;mUD9<%smY#;hUP-H>(8yqYc-4TqK;`@O%Tt2o-FHA_deFqVTu)7j9lV5*I-El^06X_iTB6Rf+%Y6Pe0@2BtW{Z-r?yZJF^8hgUm{!y1P?ws!LPd@LS&r`}tf3BR;`EyHe$vQS%N}V!Bgv`NMMx#H!G&sdyJCyCf%?uGEr3_Av%-zlCs%7^`c}@tU{B9Z<#@E#2Y=<x7?AY;Pq!LmGod>iYa~X^-k#GMe^eF$QoKtpmrcnCp**=|Tgbco(Y_qUo%a4+j^q-W>xZ=6ijFt*~I62Cvvg4G`pA6GUqfZK>boeLfzh-_IU$gio<bN80G>eSm&Mm1^Zk0x(qgZl7R+$=XQ2Iopp>SJD=C`+H%ZCW%zew97JA8j0;ftWN=v5FZ=X+H0bM3NJEY=ftq&{VI>OAQ;{rA{XO35B0ee5t!r%okp@1_~bAu~^gkA0*spXpE7-QKZ#zoS{uXH9u{c>FjebsD35{mro9D`2MP|ETD%nV%Kn#{F%{a8?JA29%A-hU|ken$SqV)v{EH?LLsyO;xq1G2FM%D((1|F}78FQTD9boD^#@7#JI!4a`N=*eaSDgv+oEwHvA_jFn<3vx<*SV!4}=lWNuD-PWk8b}SgGHC46cYBATVn!!}NGMlK0vXqE(lT7uj%dEtx>G5<6kHM-^Wvwb%45Mf$k9tw{Fv`=oOwCZ3S(w??O|3$_8;PVSw3_!MPn9UV%oAb;j<w0C8Jf%Eg^FdZ`mE(jCE6%pGeCta&#GM6SJ}$eK1&KQTP(}0+4?4LQdxQmLei@d9LAKPp2cON%oK_u8`_BEQb{mbwQ~t=sD@xvO0}p{09F*C!iJD3Pspr)YM^+1R&`S+b2S72yJ9thvudSG90ZL9wsh6w*v}e&QOACU-3!?9l+L*eNy*XiSbvgd#|OK{o>F=?`iCV2z?udlfWyE<n#zH|h@vOGh|vgTXhM(j{qr_Y_c-Zv*wd@K7z^=>{M~VPLpW|u248dp-R{u;dBTB+MIswXqtQf(;{V>G(PLy0_=FJd4eiiPUF2!M{P~e>87Y;-eG&mj1hPbA&KW)8z@K9eHn^lOE)g3ZKVt)ZSc#RnNNZu%q%yaFX*@nOtO*c@VVS5Co~t^*vB7*`d>Sw=n93!<W)qsxfyOB%kfFo@O8og99-L76KS0T_AI|6v4Gofo@P~BH_%I(Pb%>l>#4ej?FE)W&WL1k<Dh(2lSf~=R)5cO+iiN>o8YJ-1`IstA#j<_-SVW5KUaZ9etg^6BS!UIU7w~|9xmbh&iE-QA$XO&XO!eY<iz2BVB&Ttx*4R6BCovR;4D7#Ql$70FV>CX9#ca30ydT<sPRg+v`et*34`NZQ0QxFEN|$nQtE?vm%A^4)vWP-#;wywr&5cs0YEgmKSy*dnsZ~}@6Ri}hqEsMA>Iy`?CaR+63ltV(5iFO_o~hyq3k*jA&5zM`4J2A@rKx}TmFH@wCWUSuCMOLK<-37U($}J3x_zp3hOB=<%%zJC!mbsn2+kmszf+%o>MZIbWob;Vr=&ZNk1{njF|OFm@KBy9Mvz*0XiS&M1uNjJnv1ny&HElyjKV$GkIqNsn(D_@S(>Kf9sg?Yc|YapsHfnS?29az)>Kt3P;2dhFsK3)@rU9QS?#m$<2VzGr)#K`mMX@Y0RR910OLRa93B)2Bm#Lro@P<L*at*n3R22Vgw#MS9#K&pBN=HBQGkE|5Qqo{lLP=D=#K>O`F}x0np(dZq%wGsIF5I5uFzt^D2mDFC~IcABC2)G-h9H>$@t&#W%TZ(;((|EL-?P~X(*cfAZ3C>!4A`jQmBnP_B25hrIC0k7uRGPmPK0u0y(K5FGFgNE|Gy&IB`ACa8O^bRs3L3AWHf0Hkp;-7%$dqo@xmv+MzEcw%!<#p7U83;sZsJC)fVL3$&2M|LTpOWZd3!JrKucO{CWju+95ag#rQ%N-?Xa>ZJDPXfgM#Zf%<tlwMX6LwUSvAqDD8SIo9q+R&H%n&V(l;<AsoN694M`l!xcp*o?x<qKKcR3?suXFz_o@w|mbD@1K810WC4WF@_I8dcFD-#-vG^}#Qhl#G%u8U5@Uy<~i7MiUg=<0VBp5@CN8B}MUD#&dlijuoD9kO4Ax#K*UY+u-e{eu^+s^s2arH1|8oF=><|?NtdS(htv&+?3PwYpnFvEIGG1W8?-{&o0Wt_Ik{Pa%;<d*IXaK7VKpuKUQe_xNTyHpa6+Al`wA#dq?*g(M7oZK)4r)|7D_ZDnlt|cd801h&==F`G{5J9(+5#rGm3^Q*%<mh<s&_1JsU-Xt0?uC2N*YUM#3(V8CBc+A;!-%#bZ2e-7_%Q5DcQjKNp-YahO!U>R>t4;?rbm7Qu-%W7Ea$`BS{fC2vPpI2*C@;d>%Hu~uc1--uqP~9V`bQD+;pwNYNcPAZ8SaguLKcJa<S7IYmA5j(!pbO5m6OA45%E$DFb5MnL>ofC3+AMZnVsos&EJ6BcA+<Qcx})}(Dy!O{0+u<ztzyk!I#?Vdi{8ytAMh%nVN%^1;Zhtl9B|OlmrK=&oTXvSAe1<9n3Y4_0ct>9SOCq)v7g5{g5ucTu5g+;U{*;ls>riJba?FfD<ON<Rm{3QjEM8gHM(eT?cBhD06DD)$3mvTf;d;f-(u*2=#JH+z{i)6t?s<TW~{tBJ>~a~dXsf7@W&xnD*w@oAXGPALM<Z=M<!EopRc^rbgzWvQ2PahYE!9c4DjfG2-Aclw|q~60yvDTb&;&<fn@<{>F5x;?+3ccM!?9#jL<HwIJi`0j}KOegxrutvwee`PN;nT<fgaAs-8qNq@h>?ivBv{*BizJ-?|>wI@4q93sD5b|6Li50^<%3>MCh3Xt#CPh~+H>GX7emb%7us$DC4bjuu3Zn=iRm6EF{pfl8*(9@mcqpBsil;n(FXmV7ewl#sjJ;28x4t~_z^K@9PI@L8ihV6BFDu~=rLv7-9am)6kh8dHm9*A_vkBi8~z#H6_cfK7?#8L|lmPM|7%VVhDLvGxvJA#VHm&wkZbg?%(CDMR=B>a~SacHA7bJ`lqwn3v4qZ@|WSxrSOdSP*sQLV@bha59wqk(#XD$A>zLglC8<v`<5Lrco2nqQ{{Z*D2^pDX_YZkDFrS!4?O!<zy9X*O9@D*Ac?v$YC!E?7NYyX$wGmOaRT{f0DT)4rI-X^h_4P3W(bbr~z}c?SP*pp?`|5Le@Bkq7<A1{n2q^GId&MG|c2GfZ<fAa~Fm{qkWOVb3j4|dOk?UGORqCV57cViIZlvq=P6e3VUa87$!YQ$T;#7C!TPTG`W`7E^!m0=3ZC|8y7<UY@#?1Z;oZJnH1FKz+}?_GYT^(1edSiJ<}#Cpmf>3qLoJ+*eP_nCDVxaOS_SIi`r_?0UTCqYT?3FKt<l9QB|z6_Ql{9%J#LJ=Sy5z!&7?^H~4@~Ufzik-O8iKykTPct^x|BJlg%OFHSra6QT81)>9O68q(j!W(rHyc%PgawJ`Bj?4^!msuwF&Fbl3AbU9UMCui`NBW(N)g_zG;G5sDxL}~u<ma`{+wYO{V?Lip}sW$AT_AAhePDvtO!#EU53mO^OMr?_y7p(r=>~lGuoDs@*F}=5!_Ry~a66(*fX5z6iVhe6C4LC_;_C(+fu|!LAypD$Lra;bnf?CF?*;Hcrl`O!>K!Y^WRl;8MYIlqSc(Q~oyD5`slx^zg!D2%$ztA9H`j9cZc`gQzy+Ho@bFAZE(bE$+K2?Tm?3Y5rnM~fVrPp%zBM8mC)1Oof*V`R?5gg^VZY3fklM+wY%stgy?+sz&5L>tBuB*}&U?yi&1H`qoKU!SF_B-O;(ac)>866+P4VHTkicVm1%y*?4wI8^KtR}AI#mcdpzD=N`;5#Kobq?0HfWD*^xrOp96#}7moxzoFL#3NO-qVLZgio@k1BC^eeoM8RHt`=2J=SBfqKDrG71^2bg}&<~Ej3A3R3xUBy~w5(kjYN6%^!a|aW$=@+b`;rb#1|mG225)GbgROl*8Z9(EV0PKYMotZ;5`14G26VKcSYaazF7ovlQZ1PLK2`>E{U~rQ(=Tat!P<UZU5KD<O&%IjyH%x)c+d60(HJC6qCNs#W~}d^C&IR~;@`!EJ)p0SwFwO1OPC<=X)8Ov`1l0>)*=OoZ1<-6jzY*AT2&)hZ)Q>u@&G;8#R9`1=O;Gl0eW3A<>NP<o$=mtNd;qZkQ!Gmy7NWcH{t8U_+x{|_k|>9H8xZZ>w?qnyHtUpgm0&7cZ@dfq5WbuQ$44&G4I6|)Ej_CVZ<Q1YT2qbIBmm)Xw5pCQKAtQ>*E#!wOz7*m=eZblQ~sY*y!@z+HIxJU9^3R-A9AnqqvsXgpM=hGSQ<R_JG;;Jq<$#bCz!<~@=!<`G8{Gp2ILgD`Z`u)K~PrwjCKl~KIpM9oguFOsc4t2Igk>lAG?J$gH^@)$E)bs)ECGM=}4w!?5x7DP10<!HAr9vGncj4f=n<-5&?THSvu<0*JK|JVID`(fY#Z7L|R_d2f#)}VlgrQm{#h_kc>RvC`JLX8$W_4){PN(*Y9_9dNeqh9Pb!+1{pl;>X#g>>gmReLl8?M&GMmq==soHAp<d@GcDVMxQ>3X6$*y{xq_7CY~2844OB*Z-WR(s58WUc?U<xJzcl+jWkmKyw|uN{#plGI4JETCA&ji?&sKWxeWymnmt>sMRzNl}}&z(^}P_&o#|83Yeta*OaUip4^v6osv$xu%{SxJz)lN8@m98|WLyaL~D62}ij~B!;;Obn#}C7<6f0$(2PV!d-g0@K{tnxS5fnpI#;~cJL`+`RXhz%%0Yr?*Q?<)VbV)D6#DAG#g{2OxLxVv_A3+SxS<Rnt5JmQ_atQYC>G<PMllemykXYMKF9YOPFI$UqMs;jm#zkNpn7n6F^xM@(nin4k<g}A&oU>sIm+G)z1p2#a}qMI43;TtwbaY7ZY5v6(J}x`N4OMf58k%ri6^49}}*v7gir+Y>(RaSFdMZti6rmn;3^k{OfZdzV595Oq+J^(hoE3Uqr?j5wlL)foY~ciSp2TYVoI8e(rmPZ$fAl##G&eHC!x4i>aMNV2$K2v|1xqFkMS}erud5)fodhzOuf_=0>UP(}1Oiq&7~KSZI*T8s|~rM}3F(i0C2>B29!NM=PEW^G&R_9g*(Rbabl_rAnO?*7HK~o{dCi14(wIC}2RxIvY{W^TjVFxN*ZzOU7~9b5;|w+|5*ZJvFaHV?o|_O4(Vi%{#|VM53nEn<a<=UbxuHuk1!d-Sd?l5Akw0sCvFkg?$AU!lNN#0o4SdJ3N_KRh8`)k+jK>gdzQ%F^5_X`TzOk*w~@)@}EEz&PWj0xH;V(t;BMfn2~C`NQt-h2xsuFaN53xqNHu)QP;p2i!Q&)gIBmPPpoLo3c8IDTHN~TQB9341(c2shh1_^b<Wz^w=7BD4EwA#USICu$Tw(yoN9^*-w3y!Qk<x@aoX?@)8{kgq1W65+*Ny}t@T3pFR7$K?{P=ss&km9<g@oQAgGc&-M=sjur;cK?rM6eH8p=Q+4e88I7X8QcZE+JwS3Fw1SvMg3TvA8dFdWd7UuUrSSOcN_Kg_$DqQhFp|<cHP+jjm%1b?&TZdb@<(R${S@hOE<J`*fpRicw9(8MH+o8HjS%pjRXOCbN)N_*#if<(N3HLa7aBplrd-XV8MMag{SwBlthZqNBg&eo^)C1FlXs9H!5Uq4_gD6ApF>8uIOI7Z8iGD6-it9<%QfEaHiCaHDu8F>TF5`fsQD99PZuky!skYf{J>@KJql$TqMu_AdAkOh{-KbgG>XDJE`SJHe>za`q8So?ySA074A<*YdLfk54Hd21b%l{({@hEMb<P9K@(W~%ckHDbVYDGQPD^s&40bX7};t4NEyAvjKTqU8NT?BM@Db%_3RT~Fd$|{rl*$b<kK-8if*<V7>V>p8;$^?3`qBPLGF7;oA`Xa>|@h+!cBA=NuZ3{K$@fG0(EsU$NIdp^e)G<K5=U`_SL#z%s#(*k%3e&wxe5j+%6b+xkiA+AEAod<h7O6+&f;{~+z}pvriiQRzn%eDiNqM9TOyDo%PI=H<LTXD3Ke*(CC&>1jv{Tzwf!4cgp*hqbxY11i6s*@h9&ZSt;@M~$b#W9I1Eu0ZX9ZHYP`za10#$w*F4<|k^m7>!wE3sY`YXSQQqwrO+Yox?t&`wX<0{BjHMqQ+=?uxofYMC(ThIiCS&DNnlSRBrs4&Of)Rl&CD6way-(u{{jJ<WtqT5`3cfJ7<*5O>}+49o(6at1Q;KC7_hia3fGC}Cqr%HX97A794JsUt><nHRAZLJ;04~SG<_82DL(ERpN`S5@x-h8~pdrS>N8K`iFktqnX=LWgY=)HGN_J%Q2=sHVK#)1Bynof7<dsg?@I!F*Fr!)K~xgyx&l_4u(`x4*@NKV{pOI-XVdHJKYnCgs1i^Nn=imOWzS1nJ5wEMDOILdvE8?rNJ!k$~Y1k@6Ncr~gNpn&M!A_Gi%i=W#d!)DQkCH55r5NQ$uZ5FYG%XzBMfHJn&SXz-#C@b!8Qp@@hK&zp5x}+B9W|OE`^dQ?HHkg%eSp<cvHgcC*RmNAJ&{A>o2fF$(;<ikPPt<yFL(nZ0nm{MB78c`*NQ`81v4t?LG5dAKQw(KCS>BQeeN;mM-6UE5%hQW$c8Od=ZD*eFO&YEhK;zZnQE+`jv=6^?nD^qH%++$xxl~oeMqNYe3f1$OpKvJ|_0=?nF<{ld-8aEJjNjDIm4pU$NgGv)@Y05dLbD-nFgQzYDlSE4o|ZzSY8DaA=c1fj$K^_4A5FnBi(|7140XwB)g(3%r0+mP3W!3fR1o9ufq6ssEbX<uL>B%*5KFV5P*<^064EwPFz&z{qMcq|37#;)Em%k{N=M*w^5e$`qUI9;Vw08>;E&eevL??bLN!4_nW4VIB)S@IH-_FUypRfgeVs)GT0`77EM!uYRt+3z)7GC1?Cm`PG6#2YAI)taYeekd&f~<~qdoMpacW7qcjkk$@ATEiao8rcN@Dj=Z~6gHx=Rz7`t-xY(H$x$%J5m{*&Ld1;hm17qH%kNcyFnC0FG$T2Z`$J>V$2m?tW~b%Y{hTT^Gv1pmhCbxW@=dkUUUXps1W`^;1_@N8pUXP<gt&Q<@TEMeLrUY;#5Vtv+mn+$Pq@Z@Z)#<l9|nk8e%Vdb*!Nhf4W1DJK!0sht>e=eERI{)ec3A2TUX$esrS6tqRBAC`N*Z2^?c&U#^$0%Fj}BK+U>%gubo2NA?9@H@EpnN<35C!<a7jhol@b=J*wRp0<gM0u*r4~QlHwR}Xir+jWWKG%ZMo`7n1Yd<}&HB`<E83r)VnZA~I1Vu-Q#49JHzDebV!JcFbDPvRipn%UAV36#TezDFtuOFmo;I?EtJAh8e%w&0Rt4CIT5=r4|s?Nw#a#jUAf}#yaQbDcCgU<ZVR}GZ+T5+EVCx2k2K|`A-BW6A%RO)$A6txa~RJjSY#Z_-zM^AeNt1^Hd>_v`6U@t6(QBAAkiLe`DsZ~g`&0T?3-1{#@w=IOG0ubnuN6UI7^zcRUB!a9a8*vsg{_X1~i^yYL5RFh~Y(9=l(Qm4HdFm4iAFU+IKvNC&WTY?be%&jaCXJ71@O1fo3+oUSt=BhRHt%c1`{g$gChUFdroZ;95%p!+35V2_Lq1vvD|SnXuCYuw)y-TIRS4oiCATF#mf%T9dz(YsHtqsfkads>1xC@uZQ@vxFD3Y$9Bx&pOB^dUr3dFFs$?RE`+<%~>0nJ1@YI4V%N}NXu;;C{|GvcG1P7sP@T*=gwbnfCZwZs67hrnVisg}Dw;3wRQR+xErT~%;LgN2bwLMINm|Pa_NZ|uu-3Kb2T@G>d{`{&VNChTSSV71j&ThMAfC210Zs2d%(Vr=V#~1|RbITjmeK&3o$Z#+sek)5EP&mojbFo^?+_p6B5<znLGYs*(>Eaw)&f1qcgL<6r-ZSMfEZrX1P<M@c%;#q--hiANU9Vd8^ZJlkgKjdU`OqZbwp{6iR8@u9d^=6fLKJ~bQS>ONMmow=f+HI*1pckiUZFz^Bqb?{;vg7KUP%KGj^;mQcjn+4k*rEXUgYvF$%>ui4s-iKW!4~6hfvf``&o62JLZ`Yv=}TfZH#5Hl*VxAi7pDlW>ao$Jzxn$y;+YYDNp8#03IuyS_Eqmb~;uw{P+399Ir3`jou?)_9$u?>LEBp70LF^2cG80jQ8L~Keikge#QZKp^{6}=G~u0J{Fd{#FZHL$O3ju9kOWF4r9TxWHk#RPz*3!FYWaRpZfw;nYnVoWQd7$ZHupvO`qp?hiU#Ef62l$r(%$K9%s%F(~2^uDVxIuI8AivB&sB!L5(P@ei}?B4MSfaGkDYx4^q+@Sx7+xI2ydEDyM2=${zL<Vwn36tXESF6(Og;bxURIl+2`&7pZyUPrku54ug~)W!qD1&uhqqD0Rde5D79&9(+P%_R|q|@sN$J2Y|mUxA(Z;1C}5~!5BxP4*Lm$ej-y1cX2d=l!(n-gh(mL<|sHU_F<PF{Bj3{(k9Z;ccLwBUom20zru2_|8Eve$3(A^GqB<&K@_!_Wj5npBpER8yA(=wo2$`g8n2Bv8xEiTn)Wi_x^R7GoP=1;L4`r*i+h~(L_3efc4GlT0_fRf;aya{graTm*Icxd!#)%IdECV}+H5lWn1<q%1cDdAMq0aBx$tVQ&A(Jz|AzIvkK`4X;GczB5Yzqv9DS?Z6^Y4nS8!d;Qn&&zA6j!Gl^i?gY?Q@y8rJYQeKGtj%pEVkWx1c);)w96tpoeJYG+h4OYa0lWl1wPsrXH|ZJxEBnQD1lqrU|Ad%WGgsT~KGuX3Lc{(@S<O;0@HOlB@!^kp)cg*>F_S#C!-<>zlBS<^>C5LkJc#G>#HDAeMw8djD~z8UfOmJ-Aj!aOO-BTI}7WnQd8#vD3_x<3mclE(BjoXZYsR@<q6V5y*|ahne|Q2x&fZu&+Fod@**uI*zyy^3l!jN^;5>WgBl>q`G<8H%G}>FJ!S0j=<#>rWZV(9##BCRN9+ODS6BGVyszFku_XxjWRnVV@zVxHSB^Q2AH39Q;lGB#j$sYGHMq9BzbwGg;K_0%t-2?o*sQ!37_Hu=wqJuokJ|j$}W}5YZ0!C<O-w&8p`LKR|K%TMXa)eXshSaD6xzHnQgWt$IAox5;)?6JX|?JovJ`qfT<mv90RemTr9k$uHa&UMkiFyueW8b3XNGK8iz%(q!5?wb2^&HiCx1q;mJa4}SH<tChG}`OR!=OO>)x=*8Ub4M>;X)6j8<PV>QOsZg^FZg}qd!AD)CUKd6{E2orpSpaDvWw=XCP`{b|0~=%DgFs$8*YQbW(0&khh-z1Xo1CWS3-33IWlS~>zFW8$8Y`c#Hi4WU$>BR>^bvel5|$@1AB$nt2V(P~0IsTY)tc_)`$Gjzc!~S)8U8m!4z6BARG{rCip#f>c5Q7Amo_uGB9ZgX?`Sau7p3ix2P`Q@xeQ-@$j(6kl2j^Eqgo{>DJ?eV+{9PgJiRwRm@o16vEm4!H<>UaiG%Pe<p3J*=*x(zq`(R-Il-#0{jQ(8Dem>gwP3IoDa!jR4dbAn^+W-m{NSgfAYr8eSfJ-fq?dy7i*=~x92czfOX?-j0GT)2FV^miyu}OJ0?LB!jFf)X#dL~>ltU4C#2Iy=c0lpwM?N+U%$!424mPshPBO~IBO8b6iYt)#>S&E5xv~k?Z{cPkVwyxV?GW79<?x@o+tx^-csA=vv_eC3gOYf2VBG$7-U0Cy8-rv&DDmvyV%fM5DAJnSP%|Wa_Lf+$rVqo?y}N<+9O|bk`Va72%4@HIlG=|zRn_V(3{WHdg<rOq=i{0~w$q*koEQmrJ4W5b2Uo9O%E2}tpeiay*Oxzw%{0|o&gb$3@ILF=ldEQFePJ$T^-Ws~A+7}qb_I)C3Jffw!XT+S<26!plQ?b&FT8+gB;CN(=B;N+92a26Uz%<><N=pd;1Vw@zR1>Nw2ok&ei%?UxqWifx}j7)v+B{QTbglHGm;ae(oo5tAZ7A{{XtV75R1tVrLWE>ueHB`T_~H;M0XX4m1j~O;NgLy-CkenjX2=}a7NKW0R64fHqQLPU94B3dWL%-zhz~ZxqLj@=oF9MNpfkvOly6Wm?Da2>ceN{*jtIK*e?0M{@X<0FX~kU?Wr+Z;Qk$A<k&Th6<&BzXSqei+k|(1Z5TPN&$%HQEF`5gJz5?}xHl#msFFMs9g<cHa)h8q(QH83J_Nxve1QxLDiaqd-$oy=cR=85gy&!uL%i4hV&e;i3zsNm#56J@#`M8xj-WN9I@*9ZJ{CVS<M2WgG;G5Nl~z>>&Ms#;`f^Px5J=g#;hCj;RFd4OyaSGSgC2jx$qjN^YWARZDb5lNL!hM|2iH?4_2pKuX}<K6VlB0Q6sjqrhHrRNIf~Z6YB5(IJ7$&{#H;#9he#L=#Y65B?LVkDKWv^D!om~Ktd=vulV<YC=@>4hD?ldU1JCZ%8r|*ZGm>+uy1C-YrQIDJHjwNd0PIkS-P~)s*9eKlNp2Tlp*;&(AfWC;%t%jN7%V8O4UQC?^9!yr;|@zPcjuy!KdMD;$ueLctlPm5g8*<Y8RQM9IQ0pc9ovH18W>|K&#9PnbNnPk7AN_94JafTXVAi%F&R>kG%OgU;#Y;uy4BByXLfQ1Ey(Yr=co+`lnYUSdG2{VA<U<fs=FrahN@nERLPcO@%!drAzK^3qC|Ylcrjm7-Y|3-J(VlZW|gi@AN3q3!C;X^c;SOeo*KnPES%Gc)K}d)87?77FO1jBm>#`pbtoO1EIVwQ<PSa~Db*kgsH>2@L&GoHazjJ10+u`xwm|M9wU!YU-P*?hTD0Wb@J+26(g+*O@P<SHp^C<cDuWJ`S#LtykP+mEUyBa}?iE!Qx#M)~TQ(4wlFW0xKKA+pT=>0Fqzp@Opqr(BwVFFeND1it$Gg{Q8Kk^f1hmSlOdNZa{5Xol4y)$7a8Y7Zg|au0WL;NoVxWL4Kn@V2?<V2!vx<c#5j;+JaUzTsz<86dfm{TGJyyMg$^^TMIDXa&wbd*(pXldg6E&9Ka1ChtHsygb_rSktA%CLPs9ZvAYCAix_^O`C6KK9fp~dvd;}}cV867fSVK_~$<-Lv+?E=V>Efo3vffTbE44T!lLZUL7L48_5U*P~td;8-KRL_BoC{%+qxT<!wRqYE_NKsQaw)*m=j*8OBfs61_z!l?yfN>_XrE@*!8_nfY`49m{>xj#A_KM!wbz+QWP?CUw4OFoqpiEFzTUPqvw>I~K<b{%NwX-$)jY=pt2c0MO#qn8d8eC5{3vY{B7A&|m-@D%ohBG#gB1lF<RE6xVsOwBVbTIahgDkA%m-uk3Hp@<xG#OlLXQ>mIHGENm2)m||jOcYb|6c}$hG1y+;`BG<9O3uiUG)@3SUhKEAzk(ER10}k;D-cJxLR1WvH=K=3*c5|vdh8eKH7Z#0xgeq%T!ui^UEzJIkvO*xc`s@s$Q+?4I4c#E01BU(frsg(WovbL;gk%W(5Rk2&(OSRabsrsctQeG82*)<b_CyiUXjb#<wQm{=G&bl*mJ+C$_G^Vmrg9q{qdJTu|zN#TA0c>8|rducZ6D?*D~92Nc@htwf}Pw1hR9bBn!ouIG6xX}ts~t_QgU(lcvt@&o6NMrc633BN3ah6yxaJZO*@yp4kfoP7vH)1m6_0hc${7sdrHBwQL>y6VFtGOn{jAW3plB}WjJ2{qFk>ITLoo(Mt0+<M;xSXzT%`Q}P1)mCE;)Ol5<n;Z$5N)3h-fjC#fQn3Y*v0Feqtx_M`vUCO4m6Uo^qg|JGyd!+3BM7|+^Wn)YX3qS|e|iJMsUb04(~KBbnTK#XkSamIQ`~`4k#g$B+GCPxYm)?HArHa&^Kf5w3f@SW%6xI$-=WQbK%w@WtJwAu>uE(8NhMlqA-O+F^==z1Kn>TaEf^+qz<g7M986*>4wO~IGgS@@0P-OTw)u00l)U#>eUTwUg>MNQh@?V}?8gw7o#W`q0>0Tr#L!tSN6t?W_1Z$SuoVHLHO)-rHd$f6*Y2k+Wb0}~gCm48Cfj<D^g9XG^m=fyj*rQgGR_ndwOc`Pyyn2LJNNG$0|vB|5M3ybluZe{!KW=`OlH;@(nN=j%16zzYz{vb-{#PyK;+p_BxAs87jDQkOA4lbF8G!~$#Y#qU4{-pTL+-&eY3zJ*{M$2oeeJ>hwo~#3sUQD79~RANSkK^4=2yu!Q2-o82t43YohIeP7hHMQ-}bw(I>1>2~mc7lioA0d-SFt-K$H6TRX;;8o5b$RM0FrH);g>f>1K=lbv^NlN(Hr@z(F7X{Ej_>19Y+5ty=}@1VbR_~hDuffV-TNBZJRabw6fkcN93x*&rcTf8H&wi&U*qiDGY;tIVymy#{wZXdKKpA?jvbYrYk!An!SA@+Ru87prarWU&kpH8Y6c)#NcESM8oN=%yr!PMs2O?x+G%6Cy#O1fX);urM+U==sd;AVJ67t5y<;x9>R?4NYE=CuFwsf?TBZ@8az!0<rtHWpe6Q<INj4&iXT(lL4wx;)>lC4nQC8if`v_lH}c-`Yah<ggWv;q=Ar!#wJ1!^|V(Fn|EUC3GWG@ao;f8Kg7Xpun1NaD}jyfeHw#FtYS-y(`AUq3Hx#H9=|X38q|m1}w5ZIa5+Y`aoo4djEE9tmJC*LXHD<BvC=^MZ6|4YTY~7q4q|Y6!R6t-`|g^3M{UStbP=Z)cbJa3LRiwO7t*&N^ZR|+ET#?lpUPzK!TxXg_?W<TY7P*<P%<i?lNL8*1w5&x%0GOVGO2)@^C`4pGrpi#4nt^Y;o#7Ab+8k5+ho}Ycsqo#HU{ff(~t}e6|->spvg8JMud6;Zuru(ay(-!CY_|4zgY<%&Tr%wi36o%4q3gp-bN(0a+Z!zGNz>hajm=mO%A^LtKRRSJ6kc=xPc{7n!F6eMFCU#xlu<E4rL3bjC!#lwx*@Gl%j3aR73>sCiDMU2H|!^IZDa`?C`wJUTNp1y2I1Yrr0GeH<U=&BGD00t4mY9MKkai2W&B3#v2uSUdMe;;L!1*)X#j*M#+aN9J(p>fLGlRI~|Y4OGL-0to+4vcuxzPp){77G`E9?g=^MV!9FicAQ^>^As!Ef=Ka`zz@S?yIV$3h|b2!!XviJgC(dFN?Nb$K@`ymQ}E0b_C4&d^D~OV4`HdiF1{8;l1=&h3*~Ne%7gDoB*JtqV-w*>q0z2*c)4_lajTI$nksA)7mcQka<LFQUL9sQkyqi0DWYj0d9WbJdhS(fgAAt-J_-S+OP$MJ)i?B}^{fy))`Ne^=(tMV_GR3(J*(9zQQN71Kq3tqp@Dk<K|sah;>0A?kX}Hj)@?%KMQTOZ)}Bcm80=o71G?2A`nK=$6MHI~lvc7Zp?@kClpM7tjFaABO-fXX%dm%<x7RmYLq5|U6;oh(03-yXJOE5s*!|p^&HvZvZYw`v?0SZYVzWj@voY9QHl=N8kRJc7Z+2D#>eNI|#U19=903rauhp~Q6in0G_(3y&DOK8UR>zywr!L}bur|QUWI}revXfi3!e)*;7SOvRE(Yh+MY{1a!H!q=#7B?RUhZih_A12<#`&Tw5J*|6b7>eP?4ilu4X_VKuPPJ&!1gHPNRK7l6QX2fGoKgGiX7e1j+?qUa%m1jCrq|TaYh&gwID*sMfMZT(K4(8alH6MZh^kE;pJlCVw*%0h)gxIOxT(q1_56FxcXIid6u9OHXLi`#r~!(7{H73lV--WHGlItD*rN$B-H6;Q7)ix4>Qi=48)Auh3GcI83d3B^#t1NY`QmIZ1Zkt&o@osk}?f?P&s1M+7KA%^KmRgL;sf<!_j1qpC+SD-?fybQnJzOZ5C6k_-@G?nwQB<GM==e?I+>K?vXNIDF8IXaA2SXUJ6|EssR4U+CAyvP7JB?4(%)?QQXL0RC;v+nO9US;RH6B3jP)zz0|hzE1iymiUwKl10#TWxFQ)m<(Az+yE>i<h5OGGj^Vf02gz`-`cSTGPeYe@?JYc0W{-J_tGv4erKDPHkj=7qFLAgsKys7e;|_ZGsV-5WqJ)O{1e=<vpTWfRV6wNn0g^t3O+d(Clq9pk`|FY>uP3*d^FnkRaP$^o0S3Ij!{HB1BJ(>?F`^~8?3;IHB;n{64I+$Kxv>Rj15inLA_x9c{KJ_cgsgXKU_AE^xLdDcJLTMQ|IQ8s-C_AAybNVOs*JU$;AuiQhIkoQJs4zw9{|W`ANa-kz-%xC5Y}1#q{&TIlW2PE7RNGj%uC*4wc?fL$!87tCYmRA*uVp0aW5O~MjUBpa&L!x9phk|ONiu#ry9cetqznJ%!%cHy%x&#+X|(eaqssCoCm5URdrnws%q_2FlaT`5y!}9%vhx=XDtaUpi9)kWj(mP8qy;nti(gVKQ$UbYGlZ{*EIg{TRob`O3==W*~4-Ue4)E;f*^xe|N9mi#4_+i-;tgR0DV{5n#Qtt$PfWR_6zAz4ecEtbf>dLhbn9jHPAmx=X-Ok9%ck$v?XuLp)ka99@QRQyA)UqYlq2D@9C%2bri!h;Tc=?#puLyu^+zmzKF_Yu1cp{|1~ucdtShR&7&WZLQ!!*{boX@Y(79YyzQZM<4FC{pL&rEwZB3p?Hmf4nd*Luwi}KQBi|ZgBM3+YgwTwSUe%mFE{>h&cjI5>C)Z<V1IClzi(?jc78EHky<?i_K3pNdrEc+n+8mbrz}8NCN5R<;7n<cQ2jwOQZ!zT<C}^OCT)qb_+_WvgkseVq^G%H6!Bv*%g*mFRoK&y;&J9uhgL@t3EMq5}9ds+YBxk*dVInWaJ+g?!diC#EHY0#-10XI?NDVSg(zs-eD<YnoUmmhJ4a&dEQ-R%Or!Ocz&}kvRLs|J$Xd~WTcUz;b?|b?Fh)O?3p`o62G7QW$0hryVwQLK#{738PQPVe2D5tB}>QII5z{5rJzg79U&sA^?sw`VW6O7)k;*krVQ~O|B=#%%A?cL0#WXB%dPc`xsU8Tm{z}X6Df5}=H6^Ka(d29bSZ*h@GN`b{V$S=lfwqMXl7Qo&}s+pEJVXZMr@|cg=Nc#!Hg<uq_Z`%7(s~^Ty|L<Ug69vxU-P!<91EUv2Bgy;g>$4F@J)s_+ccnE(C7}+uFA|T1*8%}iq9S&<TC>bc9`xH|)$Wvgz|`qbzeX<REVj)b(Qe5H%jiZNf2v>sbPRQ}g+%0@^3?W{23}44JT06)g2CZ@<o?+CG>KNnc!ekyF!&q*Uk!biE#5I&y$7xlE6UUK6&~PkrXdQ$e^Ga7G`h|tSk?g<le#yZk%>}*3l+(HoWr9bl$A_Tlsmyi1u6rzC6Maq89WR|xEWApLgjyc$=S)Bz)=Mi*N>D2`!J0Hkc|OvBN1aw8dtw;n!AKJZ*#JIqD{e+co2dLR<=ap(ooN;K@G>6hk&t_%ICJ8N^QTzEl=gM?PfBecA?5TwK3w^M8w3dhV?u530&2q%%~#-ScsY>>L2(ZP2rgM{N5x|UybhS^!1uZ7k3aA>wL{Y(^Ae1%gIJ_1nxLAU-Nek{WqFXyHAi~uAkFOvS3C5@2fQBs;7yP5iD>d676h1Eaww3C|MO~Z8U}?WF&fj?P9ICD{O!CF_H(35YS##xRFuFP(a+|R%a&@nq<(Z=Y+Neb%j8(t7@8e?bDuJ+qu3oV_CXl<NY%q26&mT>UJ>Mhg`qtrKt;knuJ&%9d}pdXBhocaZ$`e)`&iV3ZKrnflyE|q=$6^m2G$qE!uxjdN_?L9=3&%d*n(wQ1#af0+Y9__>v5wEulfUF2a$Js+KLVyxw(QH({T^djAx0cG3$pzpmBnAEQ{6j>28qm70Bg4{@@>EQn}t6QR`&>inDfEfoW`=TR6ZH~(G*kNkkl$8V{&v=Q}=KJ}n=+XX-kFaY>V@GCw4v}0%p>Ba3&9I4fLput2dyZtIc*C&hf(~i1_crDPzW}{Y$`h#Ng;C(){g*)V_HEXwJsf*SQoCLx|Sw#zWF>*Y4D6st>qGbS8P`vDu9@4Nr_8%CxZEv-83YKtpcITPUd2XzR!A|wWMA1b6<EAnpO7&?MdZIdT|D%422~t7EuBXD0eDgumW?w4SSf7}L743P{80${!FODzZLGKH3J7@AHJQ{u2Vx!JGBB|i8KA}JPJp`d}(&8A+gVC<Z+J9?q>HucZ=U1fAO*zZl4P~B$kW1DjbSmNNimv<Urt7tmguD3^81Y~gZVV|gT5ggL8w7w_asWgTJ3E6cuM$Z7ftBY~EP2xFcqB`%5B54_q_;21Jnk*;V$>O;bqHiz{i&Jb!!~3XZr+t$@!YE(7>cw_8^Gh)r#S|R%gt1lKvjWo$`OV(lz6iQq1!8AKGgbw*esyzz1;-(YC0axk>w@Ah}08+qJ+47I)*ZG%u|y#y;ZJ!X`pgmIT<OtXZ>z^FK++a5t_Ia@sM$(P}4V-Wu>oHkKaW_IIApFE}faw9K>111VH^Y?MIm=msPF8j~p9a{$@u#?Cl)rLs|ey>r!{3P&>jb2^bz!lpS!~pe_pctfZ`>VAUJ4g}yh!oG3e)oj589Wsz6L?qMLvfC_JLAZrm__7_K}*9YKWWm!s(-&-H0SDIA6u@8>$HIkx?%Z#fK40LlV(wO0UX16pk7<q8jKB&2&ti9l8<*tDj+Snr@mgz;0E#yA3*>=q7F!8sVE1fq(se%t}lgRs~Jpkyb)sAKJP5icCKJ13!3cUGa(zN1^{D**T#P_W9Ys3pU@iSVP2%7edEt=7Px!Cl9Y|lJWSM?0{KWBb&q%29hKa_~#;bDD~dBuE49UPA_IAR@bK6PR5yneK^84C6ap?m53HJnqA3oHJiLPyB|r!WUI#8?<GshM1K0OUeN31{@dq&v(JV^UDT8;jOzJAX|vUu1J@#;KYQ#x-8JQrXlozhh%n`cyWlhjM<)gOBA3__lhpg#~0D);kG%l@kE!43a)Z=w-F$3FB!Rw|62cITc;`mi)t5Q+@;lUMP!SP|yEaBV1Rs2`FHYhZ!^CY5PtWzRAx#-dTYQuTM<5wi<~t2qTg#N;|lCuu&zqgP$T;-YJ_>w^dZzpkpsJ!rwPu2`rx^BW7nmw|m1FN-u^8iJXlj)_b*dg0;E|fBQzO2W?1#cEz>8Eu5?6Y}+(AQBfgzkNcSQjD}{?A$zJShNkmd!l$!Z*jnDq-&G~doR-u?NJe6gk!t928sek`j^$U<MhNE<0O|uz6+&G$K~*)>OZ#Ajy?9@^NufAHlg*Z(*a#Clgu(}Ki4xXexS!|<qps8VuPc*_-~|HyYVC8Ev%4=UF$UTTAPbK*lqeULIEZe1Orm<R^0mrX?aa$=QksVBNKPi@Zt?JnbqX(Nad@bs9rm)vOTtmRR_YHxK$w@42o{?te<Oi83UEItBqGS~@8K>5eEGiniA32s2RMAWY6Je-k}V3zWUZhiIQB0?oGsrE3-oVwlAxtJPiUMI{nn5KN9NMSVy+u%j0_ec;5Cy)d%@#0*-vh*K4Ly3M>a6<nSnCuZ+NP;v2W$mU45hGhlHzSNsNDeEJGdJMq^uajiNFbVs(Rrk=k0jZc(`ACcyxNr4|NyR0h=1t2EDA)hfPN^*<!6RHKZ($U%CVdSM{MnGLlCui65?8K@!z;CYxXFoAE`a7Li*nX9{z-NoXcurD-|0a7))d9#q*N~D(UIU3`c!F1N1Dw4riGg`!csal=$c{}RQM|Zz)6w)?7{E_LB`J@dLci0RHH^^Vk+&7+3R0qn_y6zatDyG<}+G82b8rKgMc6QY7*lB+h%m>K>yDb&~I!K1e1?cQ9c1wVQDvUP>mRr#mxlW?Wv#wNVbZt*u+>QpX8$-=O5-?$X$sFW>=Y;c%90w_^vMh=;ziY4IO$Rw*k$67S_RpEd`8!3Gu4k28go7954mH4k@HINh_5yzLQ?IamTE43PTf2}>2IE(Q**&!(RNKl=QXGNNftG{N8okoKk9*A-&7+d5I2HA3S&vFs!BdR9*1Mm6DDWvc&kvxjgt3YhJC-?pt@T1nsSj{e2AA^54jTrQ>J2i}(-m8IALDnCbakM5E6K+uauG%LA58rBfkgR{lrH&#5h~id-yDi&&Oaey<A9MZ@RQ8OF!5kLyW{^i@gIALslX!;&>EOde0^k>JPvMsp!UUZ5&b2Qd8uUPaNVbA$rW~xA1Nwhlh!{qKtY6e()ljXCAC!<DkCaa>LdrT00jtPV5lVs;N>slRlsg6F$WRkL^FTw8UZ0;!VaJNb-#$BL1%nrh)a}Bp#hp(3Q~h0qP#?v*}@B$Zs&C?kOnbqff7DHWZ5qeVbHfPboU5y0sH72Sh$^@_P8l%Ou+Jl{2wLuF$?`dsau@v_(r9n)Owluy8t=j@jmA*W7)h@H2P~}1caj2x0y`n?t)zZvN#lY*0*Q(1#Kz9HQ3?g!fGr(8jr6%%zIGK3(7^B7kL)Z@zflD&(sp2?%l@pU?U&>V;y;?L6~VJZKPp*R4YG~#QHjm)u!ac$%}oA)p<r+-qV_Z)Y3^yc~%DVufd}9wvnLE4e<vdrxE~hX=6Fc6)?{NdX9`}_isCra04lEp}2i{Fsn5T7pT6kEcR`bpFF}sMnT3=M<d5hwKH9I1)8_Jm$)8O#u{|d@)mQHDiUk++NB3QZ4u<Bs_mK9S7lbxa}<4v?UD15vpJC7(ju}}Z{uKYDvRuVXDmI^x6P+dA7a&6qh}ZwDTY8xcC@u~Lb7c6GNtv#c%)|8cVlKABAeqdeM_kn!7&OdC1|NYTfAOlRfSCw4e-hmCCNVtSuboUNi^nSIVB?$89sVn$j9<{PS9AXA5pT%;ghEG_B0KM@`e>Id`t#%9p+{uGGpr?B_tR6YuxpB*B}BA(|?Cdw*KBeW!FIx_J|Xvb>JG&>LyZD#*80DkboQE@TkEBNOaR;kaAd>$axiu1}b1I4?Y-pbG$Oog_g_X+LK=k^OK6jCC!S?L1;8I^^7<*Hv-A|jah?oFbh3#5|VlF?RTXb0`S{xURmQ4yS&VmDP-}K?JTT71);VnP%3CG25jLU5Z~7oE^fjW(q?}k<iP|3|8t>NK3J5HQyt*?Mj$=T!na$Q+R3B-o$bFiEpmM>ZbIyLP1}5eC*|SMzO(rXR{E2eya#Ad6<1o~xIrUqp@0cO$G4G^LAg?G|3#CG^pLy$ca-p!gcVDi`Y>eR7M;G!az3$j-ugFHUkN{wnbPI^b~n&gyd?i|&mgSSk{eILJDGT@2*WW=UHtvd&nX}Xr2w<-1$OUVP$iWmbVlxY*ru;uKCL6A4v}ahZZq9I`m5*G3hw-f3xtYGu@=(LR6t9)JBdo78I~4uUGK5VvCe8bt|%?Am&T4ps#yY-gXm5Fs%d4)ilX^7?iJMSXg=hG{(c{v#g<`3e#LBA1HT-+cFjv~!keiPh(}tSniresdEd&XOD9MV1{Lcig4b(;AViTvf_xP`a_1}E5Ib(*8<!d}6Zf@a@lLDIMPKMwkWRhV75GhEzxZNwxPIb93GGg`+XpTLe`$j^1SN#EGgak@W|xuaI>jmFy@JQiss=nEwGoT6n>ILw0VfbIC$?C20!%Np)R60}3`S(PIFzdjq-3*QVbT)Su(_8CbQ|RuQUwZ_>l#=n7^9UR!quuxkuJ%|d(`_vdu0fOl%y|q)y87OKuIRlBp`LgE=zDDfGJd#7R6knV$rSGypha=LYCCol({tyn&t!<C*pkuHZ|?31I33;OfqshKR5~@-Omll*?r>8rhZv%YXVb3+R^s-qDD-@>nqp}D7wnRu`|yMxq5dt=ikIG;2}HwTWtk)nuxAbJuM`XbpiH~rdon1%}px-nHsDk84=>J#tgybCEVuhv7dc(jHnd2tSp{erDEK!(o`*%2ArmqV$jGAs!x7Fc$1Wr6Ez%G8<I!V9_O+u+6c}+XnLT5(M3QP%Fo<@X?db)FjM}X4z0${cyw#fkw0;UZuttJBl)uLo8<8e{}(Q8X(g9*;pks9ilzVp-9x(sK5|@Aijvt^os6o{qk~TbDLP<?(;q}4of~iHXl>C}b!s^(9Hz|N&=<T>5yL=^8uJ;-Kcnt&q~;;l?j;-!B!3db#5``zn_*G8S()k9|5=Ifi1v4Eo>ZkTm+kRFQSle1Ng-p=m#M8jV4(H4W}_~hsikNKc$R%{<P@)`SJI+0U>_#ZRC+qF=fgXhwh2OvGT<ipN&_e4Eeu@exP{0pLVAS&ECRaVr?`Vcd>4kD1$8cpl#<CEA6E3z+huN?H=$o@R1%9R&>milvmS9r*4?sM1<;PAINRmijh|n4Y`jQf6?7N3JrOl9Yh4*5FEBJra(=x~e8qBwOiWp4%4$PZ@k0^Z!d?v@iM%#H^r@pE23=M$zi9mIiVToN1|>+T0Wj;yk~?i=gLx*nwy_t@83a^if8S+w{Ghl$o7NpG;-T94f(NV!R`4@5>+u0uir_6hgf#fu6>B*n+}ua?9#dG`l&z^)TyMi{YDy?S)|0Yrp8<P~ShzqGM-5(Gh#l(;0dcO#0@&mu2U%oM8WHbGC0RiIPc3B)1F?fL@9*lXvKO3z6wtbi)#bsClkPG}#;H9lkRDc-5CJ37p9l~8h$~hxt>`l;+{k4N=XesY8((;b?k~j0G`M)F5V_D^lJc*%BdxF|y<oHhs!|=6`D?H$acs4CXy7I!Yk0N*P&ukG?#yN~CAqAw7)X~mvA7`f#8(^)SYygU1)|GOn{y~(4HxPeXp-g-vZ(%#(IoDc{+t<PfNiHsl7ujHXK13n4wla%rtOGl{!o(0E<LBH)?FcUTM}4=a_shJB0;>CPVv;4N|IowYlu)Jteiq$nU+v!8`-Kf)t6>Kw&UV**HxNtTg1bTGaRgpj<l3CF7o9YDF`G$ro_o-ntII<6Rmra`nE<x&a|KAK|!kCb2uY@^rUY3G*gAix32iOA96xFNG<6>$0BETi3~J>MT*;?I}Ml414ew*BM1#CP9oK1f!3z&!3L0?o6ilLS`yWcJWP^FrhJS(t^WI7HbaAt8Ov7mpSTxlM7q4#izNCCy6bdmgAAF{n2dDadR2Sm!(^0Nl(aZ40H9uToAIbW;dTa9-1IkXsmC5pzqDE@z5@E+GFM8vT?IdST$Q7x`JA5rGR?*HP!^XOF8AMG<Uo|2oi=>x+hJLeSIG6uOii*`{ym&9O_fdMD}E|Xk<a}4-Y?S86p^!e%)7k!2{8*(ErVN1;YoSX<#W$tv|NQ9RfY`#)4OfdU@dVB)L`6F7<6>JA6*ho%7=b|h(M<>z%y1S5q7zxW^@v+H|A|Yu_<J*>6I9LF0y+4Tm@)wwoQsKYv<Y*+OYO?sl*;T=jl`1A=&`n1{0v^Oa<8L`{N6Sf31}hYV?l;upSE5bf*es(9)+f5!Y4?!QCVXO%$d*`pjBW<?-y3n+5=@i9w<7L62eT8T}-j{NyTRE*KVAiG*YTTAkyt+4$Pge6G_A*qNg}^(Xo8_a(e6Cxyi1wl9XmyBb9?DV5I&qH-7LZ$xf=K<y2;|M`b4kY?9ypTC-bl+<fTRF?nTD00@~Zx{do1oRB3l|Bdg`V=>efhV*{On>}ljS5`th=v=VK=)0ejr`7NvpMKaQ*sGx#M@S=Qa~qT#pS^~K<&_)0NoUuzLNx)SobN`D&iYI>zs~08|QD<C=m2fhc7GWunVH>T;KDvjAOiSeF`<$o+FPZup97#xi7MOeXo@Cn&50>_hph}$XO<Os+HkVV3NRk+^7DIu04vrG+;97Mic4i455cFAE)GWHDJF5vVk0w)95(MB8S&9WJ}4##j6gWEF<;oU$jH;xq|I1hDSu(3w_v`6u?iIUc+-LYBasIdz8mT*tuB5O)SC9(1)fL3G~LR#7o|LUW7wj!+Erz<fc`AX=B3j>PJWRgikZ0kUe9qFy{HG>u>F#11Ah@S)t2$Ph*bpE2oi=kt3!Gnj$)E`R9TDY8QKG!kE4ae`SWsX}$IV9WEVVw{i`K?<8DN9hE=+NQ1T7kf81D@p_{zy!z4rG6PxfYCmZ_lG^HXgr=kuhQo7dhZ^WY`uF9c%n$W$eQW@%tnyAooR7!gf293202;srBz13Nyi2;1z6gE>5})bo2I6ES>Q-!xL#M4+4*=PEzTtY<Hqv>Bi|&;c*RM9_29@Bswpe_|vO5z%bX|=-q>}y#(@PX$Q9j17=hAhWwiLFx+_9a{Yu2Qq_VgETGH~dyDI^Mt^Zk#>$QtYN)vfrA4{gg-|AWET?5cvzYGaCLxsT!xy=5%N@B`CnflPs1UZtMi7NneT;z1HW95KOcg2bo2mt5*>#)Dq7!Jb73F<E*`4$%OcC7<z##g*cCAlk5vz<O)-)u7muM;i*UNHrQ0D1R({YQ1F0IDeE><uU&5C|Pzh+i69En`C24@4;t@+8jzlVjT6dnwSkr6zH7-!b<BN=>qo$q?3T#y>4=GQ<naR=%tAyQq=sZh%)WpaP<q%4s5*K;|wk`e+$fM2aBd05=)`}@64f(HxAeyp~be-J99o)Ns_ZR@>t6Pi+=wP-n}~V#_qS*h<*m1c3A+~YU4@TiDo<r;9Q)ZtZ1oO;TuOJ8b2;nbR3O&N4uDt-hdtsowyfh8-x}(la;e#j2PDFpvA3)ct5u*15N8nRR6OIK4(1sa%A3gGT8VBU~L8F5W!^CcH(gX)M&<mS>Uuy*EmdU`Ay4i>PNLK4Iu^u{P|7C_1X_|_p5CeC=t-g+uXG-*vjm{LkjYoRnF$QDd}Pc@?9j^2}$Bx>h}-{gqL7dNV+5Y-+b5E$C`h#s+%S<1hTy+a(B-YQwo!=XfgrIWa}8Z9AemXT={hr0(j>b8t~t&IkAmn=*Fyf$XsU$$>-Svo^_l@)1oV}p<~SIXY3FgnwX;Qibx-&;l}(hTB}vf?ASiQDAis#(F;HCColt&xS`7t8<;V2zN&REErY8CG$(V(CE_tR@Y$w^vTg*hOBqhq5*U2jDxr5yzO-m86L~F75dWs*pZJht9tanjlxSEgPUap8$5H?V);ol$$AxW-9~a|ni`;W2XXu;Qo5Y5Tn~R30AEfN&4l`0i{>u?&7Fm>fRG`Wk0N)N5g*XS%A61f93^^DnUoW7af?I1$040}Fx*q3mH#_QIYgt}WuW^qjNH{_MR1dG!#4kIH#T37)0!o%`eEecj2cTucV6B<juUsau5a5%sOC#Vn_-dvh`6)IYNS>0Sk;!q50A@3kIx`uIK>V+#Bnc%9XI~(x%~E<tUaKzhWs!`?S(eLfSVY}WB3<PD-FvDgk?;tKqvjtXpCqP94w9q3__NALL8^@fjuH|PYHe5|j0XZgL|mzup+&?SV2U)hxOmR~j|@4)jS^Aj@5AoBT9B^?NZ3_UW+jjanYRNAcPyxZhRVnA!C460#U~zt$eM8xn8^Uesi^OdB9438mcN22<mSs3S*KXL3GgC3Wq3=@-f>`;rGPF7A-en+(M$?{kgP3waEmhG#XvxmV?dy@lk!2Bj_EV<nxxe#FdBn_87&Zwp={()>sfCt2X(jVXsAV^xGH7c1p}aOCwfio^Yk`qv@FzdAf``3dz<s+rmWSbV@t4x=fs=hK&4N@@6xqF*0e2=P~y8LQGzp+%DaSJAEHUXW8hlJV-sGiRhPiof2xB;kT?`YOna0h>oH!gPd}5qZ*hSPFP1z4+@?r=l0%H9_Y+?lsqCsY$ziHzV}+p&^n0TN-MAQLfQ2!naJO~I7~Tt?EPGd{0H^{%xS-_0Oz@hJKDT}AsD!vzsidyHRzY*!aq%t{&;A~|Y0kyh%799`6IYa|_)6Q%X3uSaVokF5gK4FKpxHCSXv5|*UMjBxfe*4c5mu)eQmP{eXZ&!CHn%RXO$_sq2+@a1h?c)RbS4#Hm0pIto+xgv1gY-rPM8R<o^)M30dlgHmak<{tI`R{#MEk5Q`Ttf1HzT)>Gp^o`>=9TL}b)hiOv7L^qwoeqJeFj;b77;u_9BuZ#?=F$X!4b3K9GKozoYC4QJX6-CHEyoB(!c`wE4ql&F^FYSY*ZR{hJ=Q?EnTDPb((cjwc<XsZ@<Ln&TK##uRcVAm#7ryQyuk|+y{GbT(K<|$0d8bmA;BRXmsXRYT9gV6c<zY9fOF+&FuI@#I8^A56jk(_7gI%L1U{>>_J0h7u(2uC7`7#ajEb0wZMFv!0w_;tNL(d}kv`j0USp!L7!fFW1^iJ5YYjh*H(lK#I;G>r*sKyz5Ki0lj*2#D^%uV?Ltkk1lvmWnBx8LK16|3wBSfl2R?(|@)2c`@(5D9Zb1zR_hj1JX5qnuLo0P2J`$kCH+i@I^~2kI9oy_c#Jbt6QQ%gFJYlZKh?TbH|Ed>q$Dqa4KUqWQ=0wnD)|CVoI?R1rf<*EP%mW-g2^-;Zts^czUu1ky_}^(iK#dE{MyRtH<Iz3puV)AaEJaRrM;WX4L?k_tT^IgKcCV$h{!U24i_hJ0$&XjbIw1Mr5>_yiylRKXe0MH6bEgm7*~fk~)$f^|C3^GT0f1A(6ipTL9=pZJ6Ai0JK>E^F=^+!_jz;%2{D2=^#pAiVk|iPwD}mRH?T__b?Dkjo+GhuF}Ct0GV0o9giXcW~#`d1$K6_vLC_$v*4AoSeZ&dD!Vwg@`uV)^P(uZwvO>7x>YXRx1ojme*z3&=02pvM5a(;*Xu<@TJVX8Pa)U#nhyZ93Md5aWa#0QDNX{b)Ku`hs*n>i!rnrm>%)CvTg4#Kd8WYlwk88;+i1xy9#g1zh!_>vj|^oQr!CYr6d93=%6t7LK#Fc_4A0Hs8%&{x^c&CwQ4CuG2A-2sKk>ZukKH+c58<04qRg#vilUk+JydjD)M))bAb0&i1lU;OE0O8ysl#f2GFx^DCKqme_X)Lm5lt!4t!bM)3%qYhInA9ld-a_XB~%vsN4Wrj<$r6!IFj+>oS-Bc>JyF_hCE1?U~-T1fjHP)Y~Tu?aq81bn&e<xHH}v2gP_H?1H~yw5tQ2VARM$NcG$v#mODM`X>C^|MmizJQG6LdFn1;mRo@;21_G)CClx=H-Sf+&2`bA8Uhd_^gg-YEDsXH!mKe80aizYgAh2tXFwDA67&b%rCy!B{UlF}YCr?8-T-TXM+AA+NglPSDfCZ=;k#bOQWK>*1xIl3zE#Ii^FmoQ-o(N-RE0N=We2sJ%J%Z0*6I8(>@Xf+5g4v6ZoV*Z?08tOJ08Tb)=C+r{0ouQrbmRqiZC`eAO_T4~A6VgEXjCiG7x>vJuSc5B=#25#>M@T<Aefw`gp!#;WfwEJI_3rSoS$YhdTg5PgBnC*v2YpINUH0whX-Ia3@o?8vR@y8SCZmzAcjv^f*I8))yVW_MGJHzD1+vn=u*G}usWxBw=x!&!`hK`$B<mC)~`@|ZE=-YGGe+dt|hRe?siQtBD(P`8H^+X{!A93+kE2(<RvDJ_wOm{(bmdiKqO_w1OghK{BzE;RTY=F>9zDo-|XVd=QwlmPlI)uf-QoHCt3@x<=}?Sy3!0F1d%B=>-9at0)-=Y_#uN2+dSjunC_heE6%3iE$)>zZ<nfU?7kRAK*8MJqDIhKi-)MAuDsc`xAO@oSV?#8ip{q^(cgh1cy~{fsRr&OY2|w-Vn>BEj+%KM9vzFv6)B5-V5$`EKpwrv0X^LDQ9E$nU=%cV@ewTSo(_5#0zjs{x;K}&O9wh&M)TlKcA%BQpX0|~wf<FzfET?#1GZv$A$s7iIBfucktl~?M24@lat^z;#e@`e@1dcZq(cbdsFVP;i=-C#?)*%S|JY#+Wl0xLgAS#mQQs0JH8IDre`XXhcKX|zC%t--@=T4pfSG~a%9)JtlgU-W)zCcdBbU==@X~p$=2gJ95w@Et&vP|QFcT9@!qCEOiDw3mK?OLKzw2If8pVqhF<Grg`(-T+CRu8Mr>%6pZM?H`>%RAeBES6Y7x&(h&9DX8)Z&-asbPM*=SA!-^80AYiwvk^D=`L<OS-R;-Jmnn`>^7+S|L81S1s7x`5RbtWiJ**r*bpZeo+YWT=1E9b6ZfoX1^jz7+{J!Csc@kl@IZ;t)g}pBr_NOa^^*=d<!=Av{#$!J}glq%Jpw=3UHoh#53K+9`@Cl_P2<C2I~XXhl{3hUiDxm5}0PWJ6y}JQ^7)Dk4#y-+E1cU8kFpzSOX}zTrbhw*=x{_IFnNOAsw%oMb=V#(-NeFudg`>dR>6l&hT|2dxf}?keI948E9cyGUOZ3hz3`(3k|dRPPOFBb}x1+>C?<HpA`0T{-*JC0P=E86wA`)VPh}J4^QUr>GoQE4e*{eD^|%4pbT6|F^{RNN3oP5Cj&81@1G1s=}yP|n#Emeq^>D#8@l%a*W_hI0meI0uK<O6)X{`pE;D;34Y3VzO%LMQ?2xBK5Q^cENO^jYkATTJQfLj3r$y?$!X`786V?<k>wHLZPS(lNjF)=a#2o0bNGtP^6|32+P}EDN$Hdj8iEol@ibQX8-U_erNqULM(#mmwMm(r6jXwAmOx;3u-A2?g<~(;U>Yv+G_8vc@UYRf&LqMYNF-C*zuMVN_C#7Vm0iBhM2_z_fqFGXyo+0`hpv}tgN|P{AQ?)jZ?JGdcX7GOs(qaeRr2H*CsbS=yjLT*(yjiY-sO(8D?J41F(E*^$z^D*f*Ex_-Pf*n*EUdDp_VCW01HVH+OOSw>^{V7R(g}|9cf<iV0<L_ev$i1M_GB$URfHD!AM;hbs|l1#iWFgp0=p%Opa)u!a55ni2_s1&z<T@7uru)m;5g|mjg>L2+w4w^QO($6o9!~|*)J*C#24W>w6CswDdiV4Zxh^qn<5)$$4H1!e{Jl58Cy-wr%&1Ek4Per9)ZG^_=U2(w6&Nw9Fr#pnV<_PAYwudvE0TKC15&GsS{wDNX|SKun@J6Jb0bSVPYZRf`Jpj7lehe609~I{hhmrRczaY4~DmL+YQ(<Z#B~(E0Np9UhN*zABN`J1hnNf2}T{cQuEhaLwWM!26KpgMfUEyiG)i<5+aseGjqxm`u3Vh3I8=(aKt*rb;K%?d-Z+#$w?v4!Z2xMLCH#gt--eAK{7f|a~NihrKt0u%5W;853nOjT(dx4Ns(pF;Lzoaoy(b8pD-(In1yi1=uM`N8Je{%&*t|&^daja_>N+d5}bXL7XdBYIZR^6q#CcTy(L%;t)Lh91r8u=(S|NdKmTRh0PnIAv4ikhh|oX-f9R2<DWIWr1~a{HV_DPbhXaD=7*C}43^60;Ex`N(wyz8qmSkVDE(*GNl=gQR;h7wK*IC##X00P8lL9=!q{s)lX@AbLgWt?Ha4>RT)1%Y+(veZW0NrQZ-!5*<Y!w7#rJM2*ZFo$@m<^7J^~3X(WC#AR88wU7s!pHGeiDSR=$+!4D*pL3?sDH)2wxk6$A#%pCU!TRXjpBrsD4g}0(yXiQcG{M(o7uO!K1I=jC$}Q%hSLhD%7w4dA^UIU%mjeDmU+S`)ZE@d7YYSJ(94dSlK=(E565i^|jl4^yq|5nmPd@L>f9_68G%Vue%ly+bP`TWFa-yA*UIoBawzZ1gO+f73t*8q+s55-Pvv;N67sm3wdHe!858O93_g5P<3>5rn(}f>n7hZvn||Vh}w`vSs)=KEqE9Xh|5t9>o^xuwl@Loig{{YR-s&zdHK|xH?eoN9g>g*8x%pNLH!5hW7#4D1zwKqaM*poS2%C`_k8qAAYF|D<266?TQLyh+%m$$Z@U=)9^&;kYzGhioESeW+s^Ha48jZh$jF<;sagFZ_-P6eko|i#I-NR;4Wl!b+bf7kf>)=Z!DXi28u;)e=*Tv~^Xmx+1*T!~e0hISQl1lGM8}%~av~0-K*C`8Jb$4w7&>X_^Sp_uZo@WH`M?0=!o;|?P?RJofG4-7S1w14Gk!iMLImFV9D~g<Ad66vBK(k_=0fk1u8|#Bjp6_l%Wmzt%T-CDzYT}Ph{$eK!u$F0G3}lVRb|dV;Bnb5$rMa)VK`ME-$!U6tha#9y27jCmrqqqE5M6qRmD<Jqrdk<Es*I0^QfvygKl|DsiMIHFM!hT0t<;){zE!k_$&>P18|9xDu{j6%)nY#6L@Fy-Co{d+9oYMgfK4auBH{GqI7$O1T1E|&Dru@Zoo(tm!(u^g~wY-)C!(fK)}FpW_?@?&mtyl10|Mr<76N=7#L#huy@wLKD-(T!gkuRSbTc7p8uStSMZWh7z#?bhvw$))h2l$zH<CU%SxLdxHJ(XU3HkeP0|2=MASSD^7XkaAC?7U1m8q4jpiszf#(JN<SZS5)A};<K$(Li*zkQQvQR9^nw!PC4Zhnc$39CQKK@IOj{lqq*s&*V63#UNL&j1a2(1oMjF>w7aw>i&n%BkogRxPtGv>JImI>wzFBPcMT!7&v2xrL-cSEu`oF0i&p%JYR)H@4&SUz6P6dIP97frMYQNg$e?V}3Ym&S1I5#YD72Y@XCa0t)~?HJfX+b(jAxd)OQz%|g6qRt3<Ae^zNeCM1{EgOO(tiev(A_3mi(g**O9mtxX?wI~2J)6J}$ggI8jnKA7G$LYrxY-d+f}xR*+2@s}yn@G7Zp=XhlXA@8Ta?WISWcMHdDgOoBiu<b5}`U}5Ls3{-)Q)o`jY>yQ&n~U0jcCKa$$8ndap4*YqAHRy)56h+fx#lpJ1WLS7e#wDO!b|VB}W*4~I4Yiv>doCzp+l{FrE&ERqMx0#fc;7LXn*s}~ttNL>7+_iUn}eRDtuVfo1U)I#Sr-o+4PsYB`qT;mh?Rqa&mAxo1MIuV@|88Glk@Sg+hjIiQ<%tI8)xu2>{bwAS2`_c2x#~)#z+rUR$>nG!mv3?NKu&v1&YC0oo2t}lk;!NS<jVb;wUhwEFDU-@8@I>|4!5uH2QwRkBykL43*T{(yF!!`7yEy>URyT19l#QxjEam3AwCH=wDNJ0YRyYIgAJ2FYd~w-_d!(AcuftCztjtT}p52PWN#hR~xLjd)Z+5KIcVq=X*UC9DQs(}v0|^lnKp4X1RtA9*j~3{*WDK&$?7?ah^7j%ua>W0<ze67S;9UhOu;8AlnMa4@{g@u0m2+uun`F(sgRikk1~k~v>>@#GZ4a=_cE%ArN4HB07DDUs7b)Kr;gDFU6fA(;iWeq&KiZLwB9nsnC!St!buTu>tW(l14z-p~Z9smo>G^ECIl+RW70uN6xxc>>@wlros?~vJM9n63sf+jteBx+x+b-H4QeE)=q@}LV)i;aw7Nzwd;>w8E6eDL7B{-XlG9?qUE~CaS1G|DXr;3SL?WnZ$+uFl_;ZxQ$#u*+Y$*%73+4Sgp)jth=DU`;WzoAGREj1l=({4Q4Otfq4o1)Rn%x_lgsy8z+3q`InZi8BY6rK)pRp6v??LU$4)Ec4CffK4uQ29ty{cC%vuMHFPEdir)h%gMaHWy9P*V#B;?V^Tk12v0nrAH^PpqDrVNjkcj484j&L9^?P6r!Mb5i^P)&xc|5ce1aCG&Xw<l$Db>Ax*6BXtte3)6qouEOgpVHL`j;61)U%OL_)HqQb{1I!%;dBR~3CP@a=+!&}(^9AcFb{mo!Q4gFBV5sK&nR2ghGy)5s4Q#_K)N8HTv8plVgs7({Zv69<bWHRohebe6R6x)kVA*y;YVM_VZF9}Q#Wg9FZC{+qvQGmbw{^#26#-tQ)&8JhL3&z>T{s935Iyd!D_fBTHs&i!cfE=-eL;c8EEJ6(kvB9vq>N7HaY%kmt3xs_2(Si~`F*_ap8~&)^W)*<>7gqqY8S9$MQRN6IUDu02VBh{TKZIZ`y)OwX0NW&lP8soISfAyVXuV>v9y=QyrR>buMn&Gwb>DVaYVhmbUXXU#TnAk6%MYH{U{{Jj@tkQsXjD6PW5hGpBjmqU!3M)CdRi63%;$P>etHt2gckbS9}JKEkxur&VxfHHc_72L457$K@9K8fj_CYX>e%^-m=!(t7!KH4N{jd<5sO1?y}`vBukL4Sothi<!sXA}^j5F}B<UZtD^AARY{9Sp0WyhGYOy^B{2|<Vaz;eX6Q^(`PMZ0Rwx7YI<vq&Z_aG{mf#&(CvCk&(H2}kQt@!eVViOG*n6huy?iA~&tZ&n7)0t3Raujx5|C@C5RcB3ixC3+4U$DJf<hs!*>g#&5TbD8#0Ie@VE?7oJ>hP~(wfDGEXygegG;=DIA{S9PAQF<n{a<MXiNpm)^LVj3^AbN^^{;50&8+OUKU1B7b1FA*;jA&R+gKzBg*GE;*GRezOr6|A`7~wnY2JG5k5o9d#5wm=-2QLGX%QEK+`F=CNexpf;x8WTYY}?5k;xYhd&3Om9=`E+ya4Q>h|RTA3ztxl!)ER+r=WTbkKD!kNurxyy^vukY|&J18`X}5tg2bF8m!%eu2ACPN;9>}jdS6ZNmPdcpz^1KGNer?bSkpzOwzfBU32)nZI5xu{|&CBc`d`S$X7raf&tvCT2o>$nb(;2raSQIz|ElM)|qU<kUdu3SlPKM1?vqQB3)3+p{{|YGwwRTflil5a?%}XR?siOHh_Wa>MrrZ&0;4~cF9%}ec{APO};M$Ze-+fd>jWa5E~5pLIbxQfb<wyTM@iRPT<jYxV(w~|0~WKJ9O~){7sa}uAwEJHDH#otiO;|+(<b@q>3%6LJN3g0*aC+j>bDc0uyqm<d|1Ec<(TK^LfuvaNHb*^3ciiz_USuT`U@!rl8qpstf}=pNeRZK1EVEORHd&aYlWizoa***4XYJQ}+|d@4ImJ#N!iWXY?JfU&=-soKtEhc&+qLxS-?&!r)hYdlwozp^gmUr*VX5(z$GM9%DM`Uf<M3^cU_q5#%#7>Qyrl)p&<^2-SingL=l?yj>Wh6EjUB3mtpk>W3|ZDLDCo0v%{Rj%tclE5PsV;M@sz7mD~URmtYmPt^hIvoL!;i-nBPfyQd%NjUR~z|pG_Jl<kgmt79i8vx~!TfvqSEv^&9bu~t*dBM`KVPFRVPQ48Jc2VE9X8wZzyY;)LM>ES{3uOOs0|2u+V;LXtlD}_x?=v#n<rA^+@A?%u#Q_eJxFXQv*BpQq3F(q-SLLsmM8Q)v9D{>{>!g)WX6=xvO%<RZPG5)t9&Uc080hY^%@Sf;2t0mkb=1}2FXJx`qgC<)WUq~6Qk{FJ4KBPIOd!@5{J|(xfzS08qBIvy;Y)iU{6ld_E<@i)-I-Gc#^;K3qx$)Zpr!7O%<?zG(JONl8NT(qy@2_pZ$8E_m>gxi`({NygOzY>TE@KBN9Wi@`2xzoY?ywzI|cyIR|_)e0f2rBFv3@_8Zsyx=Uev^wZN2L;p+iB6>M-nakb)iMetjB;@%1yx`8O%7J^Qqk1)1)Lm{jMAM#Mrm6mx*&$)ulbR87}9ew6;JGB7+Efd)AZS@GR`A_$1Jdv7cVh42O7<sQb3`5U38e!TDgQRF~0}kgn7KSXb$c*PC=Y<*D5h6KksCaL@HXD<+gtbV8fu~#VjlfzbHM|0In{Yos<W(bN{4JeA0b>m-j;<`<%~<V5qf39V;E9154i<AO!`#C*_ovF^A2=d~^&y)Vs0`;$--$&vB7$BV)ID0D0M0Rv`<;eoUKn!Fw0kIYcciXOUuW1aXvYPg2mkoTKCA+L8)5^oGFGBCpQ2LDbG*SkPAS~VOcByK=SVj_h94M9Kyh5bYzqI7s{-Q^XX}JGN^R`(!I6K+oT&c>HBB{5YFB2>DhKa^l|@urQ*R#fP4jT7Pnx$I#OEWN-UYVIgsg9M&gOgjy!0|ltfmbwYFxuR=uQ<VgVeeg_plg#v+s7RfIjA?JU)rA4o&n-`1<xmEmtNJ9_IeB2AS&j9apR$VOy~+o@<W<!S^lN<VTX%cBmIBY8y~268q?!26Ht$pgkS9;DvaV%>&a_&3jn7<EU{3yyHYmh8j=W)pT8ru96(cwH-$WM=;`^Tv?ATqTTGaRcdsNS9U`Gz4zMl*&D-7&UDWSHha>~%}LIYPv1eo>@ZdvHyvUw??#;vuS2~6-=P=^mL{#xxr~w6|8wN~wq<fKIuyz;ickP`{q%VWg&w-{>fz^=8FqgFNA^Fd+;ew;HuKqw#H(`A^wO%A{JS^q>H29K1&HCRS9eM6lU|sNsVCPV-@(k(42Ue1dKeOwY39<t-bo=UM((%(n_!_1c)<=;y(du1VxIL`1TzO%>tsPq1E129eFTI@C<jfoq5Y!J?CPcn*wy6wYyPa;y7#7UZ}(?`Q2$$4V0@egg4r9oh~v_Gg;l1_Ky24C1jn4H0=G$z-4cr!(+1()D~pwar?K3G-)?SVznL(_gB301a1)S^B-oCwSrp^?9M9uR#e;nc=SPyFkz=fQsytT?@6D9g;F@W`7*0nbIbmACnI)r22OA7X@*<rPk(Yrj9%yMs>J9|Soy_!dp2)#$c%SkosDZw#&|IcLspY^<lqv_*1~OE(2EMuC!V8^=Z~i$9Ut<+wRb5j+-Y$f5r<|ylov1I%ppu+bc(^g&isCH}rFjPAj<a1Oem1qii}mI0Kd7WB?1vj24^DJDk?t~;?^Y^q(zYDT-S@a~q+%T+QWm5|jF53MV8vP0Q3qq8vEV~SDj*#eJQS>9`+l=fVXjL>cG5lADv^EEx3+oQ?*s=c(rHLd@8E|zXOI^<6KnyNwKD1(l^Y<r*z@`JG=WOZvmMJ#_r2Z}@U_xKq3bMoC1zxZL(Mqc3x8Q(hY7+C`Tj~A_qAs%$^XmDLkduoB(9xpseFE6eTw^crd}oa67ses(#b#43fglAv}YPbdnMg?#06sh&x+9YGEtDvRyMImy8$cQ)L9>=)dr%qndpFH#^RBXzekzS4w>kFkVv*)-`mVdmI9KKyQpwOoOItMpg4t(YsC<fsfh%5q_Uy*^YD2ND*`rzhtMJ@D%xA5y)NcmTE^ZujTV{uMzncqVaQXk)+Cn07|cA<7k%@jZbeSnk;vw;{y1qJG3v=A=0Q2ohr&$(&4SRr@hV79^;6-F=D-SwBH<hlpg>2}-$LcoN31dgggm1=Yi{Kc6DHbUIwGIwcCcZJ=`(o~0ed)3i?%iohNQ>*yJ_xc3DbU-FJz&zYl{QTH>(7LMX&CkG2#s~rAe)@g=mfi%-w(9Sqv}>DfwOxp+vrTL<Ize_tT|&nS6(HS;FUlUNn&>7)|{t6tU#10m0f!ISNkcH$&{XENi)9%h?6(8hPS1LC=1iUKr{#>_<D^As(F!ZW06HAZaznrq7*FbJS0Bg$LU;w;-(J42_1>qrV;fg6$wV=<PqXX^~~UTLbYGfXwU8pfZE}qv<7={ckjL0iFC4*L+juekQJ^fY|0cdj?wILxFkWa(bzoE^mQo#m*;va`}V^QIdP0*YXwHaFs~8+okWU>aMn6V#x40lej|Bgc4_kv#YIW9O-En2&R!9_)nQpKseiHlP0E{AwE^ux3qv2HR2VFDtO$nuf<%xe;}DI=k62!=M??PbM<g@yu>wGRvukKE<Dc!_tNV|?MwvZeg6!jgCtH?9-P#k7q=G1^n#YH=VBdp08=(;&mo1)P`2`~j-X;rXEC#8F_3vWhk9`{)(sUI_J5%@jbR-axB=<vW*54WVCOYl*rw%{#Ezfm9~n~W>&Vfa0m)b&{gOwU3P*n{PwE5AQulob--zpijCwjm^3!b|Pn$BNYQvvT**0~Juc6#G!i7#u@;k-grPNPMIDa2}0}7tlj=>0+5C44Hzj1Kzi`%R$Sw#GSX1*|?j}m_S3$r6H5XB^)MY34!Fp@g`2Lap_0ZK~D4KFZrbHI~=5nUJ<;otYM-fn$W*WP<m(<T3!sqs8TkcbFLl2SG)Q<8k6&`^Qk64C(90MY;^pHJe?=kuX6qs9P*PRFD@=Yf11ys-1^wn~ahD04AGq3K^FlrnASnK(3-^7eYqB_8J^qRU#bNp&oYGA>5xgSxG9@2q<6sn(-P!Z>;Mx$XGZJwmQT;~jU?=jr;i>ipObUQbnJOd#lE=uy`6=@pwOkJ2&H3vc5co4tMBPoAV=)oglOELF_wJ^K?F8n!WxKc#~Ln#uEKjW4e4@Ss95`q7A=S_tX_0w_a&?3Y_3M#Zb2+u!b>G(z$U6`cWzr**I+Sk5M(`DucL1KUPQHBK}a_R{30BUX9MvdT4&R@d&#r>Dvcv##wAb^j=2(OOk(QH#1(vkR-<RrRJ`z4{lyABm{ey@@WYyRoXWvQFWS{QnpVBtH%rK^Tz;LaUqgh57BfF3OsaZgos!)>~E|h#L1zAG7U~U)<VjQJ<uh3NeQ}HvRI+QQO+2JlyJyvSd?Sudl+aq!rU@U@PT`9+LOiuL-HxlQrO>0UFWZTmM(h20j+5jOO%_fM|FoYx?wv$jAfcn9Gxq39UAmd{3Vw(Iy=dNLI1tTtN&d#x($|u-j0HC}?qcVPO{rm{v4R?gT@2SH>6@R`#|q&*}aE!JRXJNMM$(&HX1BJ1fde%30m4k_n}Nx`Tg-bMX8rkMVGwAhi+%q95@i2#r_C78?|ejzk?;TIQVa=j;CCeEvT%BnoY|G4bK>r{j(!p!tvHJ?xnRn&0&Z;RWe?E{q3O|IT8TR^P12fne2_1j%eV2$FoQv*WfFFGFziJg<87$dM<$@z31b+iUHMR`shnzZ1DbrZ#@SgDWoFs&~pg0hd9-0qywkD!3h8@O?8GU2P$ZzO}P!k(mxBYi65OX02Kat9VH+eJ%qlGTM@ac7NpHR;#RaYO({pQlI4gd>hlTuDRh~h84fo00yIFb#EGly>0x|=C>vE_(zm8VCqrIVD>lSe|$~<8ZxCE#zKx~MoN>{ls^y%KTpr?W-?M@Rzk+`f15nv9yT^04RZuEme<O<ut{yxF-Vq8s*7rg&#Ecgqr74(g?e|(_x^ZI%!)+Pnp9KfFyjDyG23W<;Nv#|Sx@*{jE}6uII1}U0CO+^7$PJRiUb02M4U!ZocurhH5<Th4ABqon8KbSz(fT2<-<9Lir=B^VINXGG=Aqil@IU)3h107r}R3TlP{7z*ae%ecy+EbVQ!3%6S2vI-`n_ccB*l0WvOG{cDb99C0i2GFh3iPzFdX>{+>Gi`Z}1FuDZyX3?Su|@m<8jMIlPq60q#$iEd`$#T_=4GYW&MZI(j0%{vs|3x1BZs@KXIYSSw-fs_<D!7_kDkuH`nUr*<7^1V`=_ezTJHdqFngX&kUzEf91g#pJe6`O*CDFzQMIvzetMS}nS?Y4o+eVv*UKsm#rD5Bn+3D%H4Q{>_sy>$d~60-BzLjb8r-r8PgQvt>^$_7>Y$~p~W^>YeZ&KwOX197(U@ZB698J8{nusGfV5a6gYa<)h%DH%PRexhUr1_xc))eVA2SMm*uh!#^SWWH@8f>jVJ$*Q*SofrhHw{!Fn4K+m{UvkTXz53_Ht6=qAJbFHxs6${}GaV)_5=IG=7!z3Qu)|F1QwSzjh7z%IMFVV6;fhhAw>E021%9dFk>yKonLkrzQ|gP<FC77lUN4@^mWW`2D^4*7_D|-1q)$d^ExkGi8P2%XUw0iQVJEMMJ9gRD`_R&7l9kKr&tyQ|pLSwdWf5IK_o5;n<^C-4TwY}Y@A$0L2YSFTmflXKl9`Rb;k-C{;H9clh34(b$&_62NW7}T7t4-EHtuWMnigj#uv_dnx755n#v_d0YLF;SDp#~sxCoIGEBF@0_{`jTQ>|Yn2X8~P=CL&j-H1nG`18=$_~9$=L;UI>MOeP|P2*=-kiO^0#BH@K_%4p1bX=&IkVzqYIFdU38gM<ufvbpj7W@WkJU6UjX2;gZk}mUbXB=~qe)V-5vtF&q+C%}2bUPuN;N{B#nqo*4IQO_oc)Sz?NJcKDs|$b9!>I72jb;nP#P?541)cs`%~UXW2)Aij*i#-TEVCjeC=0!6oZftb)$;PVHR-9Y$w*!yrSSn#B6%216~YA0RA9-(Ii#!vv7fTT2~3oV{;y<Me?wt?I(UJ8$G?kjTI*F+@l|`BSj{Q_fK~oI7jsrArLFE{{)^x#kx;FK#gqbFp9>TPQF6}?CdGq&q<yml`E<Ft;xTLJ#=klA{LW+4URDaBAiwI*vP-4}=yUlruBd()^}c1f?Fg!Cgf+zsZ&ba;)D3BVgpMw9r7CRRoI2ozrV~GV=(u)$Q=@UtEGPK+lQrGo)`u0MX2cg6Eo?si?Fp!+@z7`yQX=RJnFlBI7eT;*RVfW;x^QAK`WA(u0|8QbN^eg|Sb5KhAv`nR!-E+&PuS^7q!Mqy4$!g}k`OgKY`Lj~$29Q|bUbD$oZI0feaoTAFyd~Fujx!m%>ScgXqeVI5+B|%td{3^WN?!KRv_d%B?4HxcYH8s6IS)l$Lx;bTzQ<}QV~}~6}1Fh8tzaA3}%fln`2snR2u{dA78rki7|hWs}H1~pi+8>&|y5yAB1HRy^-cS<q(#4@HM)F5*$ly7!Ewo=LR7o>lCNPNjvfxg*VjJL7(Kx>7qiRhlCR-+ZD&wYE6>q_j0(>K|J1=-UJ8j3(1}X2NdgAU>u4T^YU#A0A1D~7!%ATtv<ZZ0IQqy5r06(c}U@eU-!8FxouDnye$@_6b;AETjH(6GMuZE-Y<f|i;H6*L+Ma5lkr)RL-#oB4Ws-9H`MpLsn)(|;hjV_>Tq3oM;ffYHDI>8T_!=~_I>}-)CGRA#L9yl#FkS-CC&M>g9DAVW-DhiHY5rfNjrb+lBbVUGY1}I2ssgoYPN*qQ<9GiLkQlTGpB&Wpix3u0xPS4-(83&HLmgdUkf-V{TwFi;2fOZ;v(k!K0>hQ#b`uzyUVlNahJ46_tr7M5Oi1l#NY{b{avg=<^q$bhW9FiEF=!%&!QVO38#cgazL+HwZR;MJAC9eNb+_AtKIK)c4Qn9usun2`+x#*)cQ<3!|l5`<VuZm!TPB$w<&#7X?7c=^L;peAD(30j&#?@nC_a#TT7wTrhkoom!sD0NKe(|1q6J~=#T>l7`|d9NViodqgq!06Co_k9Zjg<P&DoA_0YsUQ8$a5Q*A_UR_~y7Q|Zlt2&0*Eo)|B_(=Mc0&N}k(R9`QT3Ax^BXxrQq6GFzHcKSn&ILqPGZ=-}i3b_hpUr5ReCb}M5ZD{-eHlaEM19Ed&Z9|Sk0-j$NiyZ@iB^WT!FUB+_#I!-y!jq)81E9K;0HUS?>mR#_b6cN_XblvvtAS>xtuv}n!c%Kyq|HWm^0(8X&U#L-uHR1@7jczk!N8ScNhRVpq9(}uHauf9lJjJiVrr^|OzAj7|NOXLc#%QYl4}vCaD5@5S~83YMYK~!mQp;c0TQho)F>|*T*;lxi1UE&7LYh@yKy(skR6Qm#t*qKvV&@SiiIJyt=JA&O9ZG&vOzu|4o3<2<ikJlm>-Gdhi~V&Q03%?{j?y_ydVoekmS5JS*J(`HG?!wZfxN=IpryBB<HKL^1k}c&}^X2N%(*ft3;0oB!dTw_QEPVI|T9N;ZJwC0{YPQZb6ntgpy`YE-KrC<v{31-fX9R_Y>Ugz()1^C)E5bK6=0$t7Uj1IobnKF%d3iiZG!=J>zn1_p7GwojW{WHjMhk!Z-X0I^91R5zFOk88Vv~S=%Z>368X{5Vz<0|9xKip?2pL6s;I!Js4S6t`#nZZBri-WI3guh9Se|FDM32Z`fKS46bGuVEjb_s<<uYcO3QN&p@LWUh9%muePeyW@5k_wjpk|Eu$?Gkx<#W1mYY(PA{Zs2?Q5W=8R=RF_>jHUQZ6MsUlA;TPx}lV{eqNyqSCBWQTx${&2CZJ~^G3uh-nsdw_XBds$Ngzb=cR(%|w?47hi>K{;EL5K@agGgb<m3D>bk-y8G}frau#734`eR6>KB)Cq$|Jy4yfHW8#CB=qGi)hT-4y`0M;HbC{ywAN@YE`ZN8DwwaDax<f_;RHlR$|S)CBL0Q}PeMP6{5#`c!R#wM%le8OPkR6z!bahHagp>M!|;D){@>XNxQH9nUZRMlEBDLgZ1??&nDU3zi0>uH<*~;9m$7>PL?_If5@QrRa}W@Uz-fqgIAd_@#LMj1nP6f_bIx*3^-i%R+g7r`x~p?@V0~9-;_NYBi7~WrWE_}Zy4_KfJPZu-LW9$Wbg^wXSxHPNF~f;-JY+^h;f!-`wkp_hRT6XWMm3+ZKuZ?&Sl~ht>5WF1=XeQ9A?ILiV>lWqGA+OMM9+C5#fqr)m3b{HdpL-u1zQ~nT_E2uiC^B{!y4wP*<e0hOF)(17n#3onO!~eaXZkzu<k@h4)hkVVaFn%@&4U|t}kW#uVjpim<)M;FkBqr+unWI2WA~uSh7q1Jfw4t02x*Ra}JfB=#AKfQor;fmaAZO<kI7Wk#Hl!v7lPXE2UC>-oh}Zft`GvE+=4Ez8R-K)a?NhS3cp46q<k>M7aDSvC1BC?YHOa7g#b3sB;h;eMoJGK|0@NW=B{}Y#I4;!dAOf?r8K5+Y{0pK6-kQ;NYRE%pK(+b+(!Gu{T$VAlM7^;jD8R%|B$zsHDe(TVTZmTdML;-<XpT#__ESixKUjGvUDu4(v!9+enr4?Vys<TRJ#PC{eY}R9f+ClHA7!g^JDa8|_@H0OV~4qhZE4r$1gcEI+ko=fMXr0QLMao(ifl8<9C|h|m44+iM*R6L}{o@5KWS#fFFRI>!vWjo}PXA(so?EmvWSx;XDt4Ah#UEXG4=JVSpY`=v|xHW7`MFJfm_BKUmq*W>W4;n~^D>w52<YD(DaQuf;uLHE*lQaB!)k9SjvV<dr}!#vMgnRPqNKL_fc9mj(K%+prsT+WD+KiXd;1eJMI$WY&?<f=JDNtbG!Kuh^VbCm#E`-vp3z;I#RwcUoQuN`9jp~cc4@Q?~S`~1}dm}*y_TfW2bp+ZxA1w-OsVnLf(BRQg(u*FICfP`k6Wi`h(PABfS7XWpVau;j71g5YXR*4vaYn^Gzx9^ImB6?ruEfvG{j?0S2{kp0A3+aM#7QrMC$KWM}Ux_I|9`jqq`+!2$;gq@;+-z_*EDsPyG5;5stj=~dEK@ys!X6+i@g$kn)W&bYmIa%ygc~U@G=LJYm=h{qBPJ%qZ(T0J1_2tF1U-r95|1VYDd{$Y!#X`M0{mWe(S0X0fKOx*6cx_#wn{#HsliO4EeA<c&(mZ6rWXT)<1iiH_kCy6^GbZ7^x`SIXg*|3pSuQ^4}}2YmQa0HB(%T!m*Ka{mngr2+%p0UIS*#U{&;s#i6%bTum(*0&D9LgnGL^Q4CZ_KhIGH>;D;nBwYrX;tZUU~2jEsrwWneHTb0z&6iJ&>2Q5Q7WHJNiwLj*e)v-9vJ9RXKPvm3;KN(8LYlK)g1Y}WZEwv5oLxubSoThx4Twt>_4@!}2Vi<J_Q9MTS9h&Q!9#p;1hTsYX$UC9%F3!9kOS{{(a8**hAFDRL!%nXJJ9Gfr;1JvK7<H(6Al25&mb?0Vx^u^>UOzjKiA1t3>Fa{AP&w?HXS)e^J%DDtaI)a@+v6dgD@i$yj0t@B==lrp=K4ECPL81HGc<pwl;G1JlmwT;_y<33`i{5!hS4(Q#f(qoR+_)+X1TZQIZYd4h;G8+quM<oO-K_<WMJ07B)_s<#Y^LoGO2y4dl);#>JH)^Bm}21*C>`d&8oxHp=fk6M?C{T(_d)o=ttDhNNI0{rFA9bc#(ov90ohImU@J2?QMo%i1uR^dy9o_K^Rd{1#J-|aVnDnEI||@Z;$jGhX%u6q&V#qbg#|1N)Y&TbASjq_KZjx%mZ%|ut2K8`7hY<pvKAcrZGy^!AQR`do1-zsEfxJhag7);T+XLy~T)WBr+CU3W%FuX-lfD^RH@Eq|<KE1iS{vQA^H*uV2RH@q|e2X3Z(oQJrJ`gZ0NWw*Q`@XQtwB1^F+1fG2KRG1BNuaBiKAp_A@-q#;5Qkf0_5pd!o%c%FRIT^1qGhm~`!2e*=10Nln_n@4ITKikmTY->7~cSHH6>Em@e6`Ha<$HUZdjg*Vv$I#+BI@r6U!Qd#HVD5u#YasB|?5Mz@>b^>HP#I@4Dz;Fc>w%9fPmJhp$PlOTYA`TH|3{+X&?3JL{_ljc)U#l`5V01Z#2^V;@US#zMro6I6Q|091L(9R6Ef}lktw7Rz_o4rq&N~E=!b<Zi+Ah*!@!fDYPDd8C+b!ag=?*xZFLp?AwJ+VUh{tfd7xx08&&a5#4WzIDMIk&vdl7z4SCI6Vi(vb|HO_;??eemo*DXVUufscGG;J&FI9jV88B8kt&$ib<t!x8GTfmqQT}cUU*@Iw6v&>XZfwX7lh@khmv36xr-qFftH!kMfHgMpP#=S&{x1CL^xRACabyX09WFHZH*7+Ce+bh;<Gc`-LN8xX!g490vH}jj?Zz<Ru)@!##~jdhII9M<%$f_{8PkS45{I(4jEqXZuvm-pacmLD5Wl*ED78DN?EA9#1r`iiNVsyUYH7!LFOuOuMSYawUd+)38V9(SloJ2T^h0~0mgnFH4;2sjRqo-rhz+KMN*#v1&O@6G;{qmndv%4|3om=1;|M|Jnm@=UH8n%RLjy|JF7N$;G|#z!j@|AsnJSR1$0g4O1{;)EMVi4A$i|^f|1i8vH@mmO!c^$XvVTcEbx@vAfH!#x9Dn2cKhSeVh2o6IhE)aNxurIx$Qx`1zn9e|#<bX>ELgak`Ns)06d(@I1*K6B&YE^9Ix7h`!a6{+g-tzRUYHFz;1w<BQ^KThk#MM63*7PYWV;EvlI&)hN7Y6WiTXqWbX5@>RUDCw2e`+`KtpYYCEzw8%lJJGI2u?q5MK71*|e={_zl7rS}h*v5ZiP(eiZ2BtwNjJY|+V+skTtO-$jIqMF>E0Y}!=N)m9mE)4<SMPJd}ApzL6x$?p%TpUbTRow=XR@bB#u{2;B!*06-7DTzT#T?5v$?fWpSdOqN<(<$#y%Pt8Nv!ohp=ebUD+BK_#;$sul*f<AMWh^`j8D6L0`&nm@9)S>M3Y2jPImVlmU4_=zhI=G4r2tYdjE@I%Iq#N{Mw6dP`<Fp35ufOkQ|&Bi4*y3PvS`M4hx*or;0S^BF3lV|{jMuc&bpma16vsouX7$E@-bln^C0G<kHI0%2k8xio9p)BtE`EkoAyws9v)_7v(>r04kDR_0mm%0a=7(jk>I@}GIgNhnL_AQS~)>5OJ7UztK=XJ8D7f(Vv5s{0zEc@bFPdF46+E-@xu=ktA#_6<`1Hjc{@OWTlmn8s<4gk#xx^iqAJ4W*8oCDpH4llX-;qw3-70LTz=M(nV$tjpm!mD(<6|b67su85zq-i3gT88Gf?!~yW6SMm1D;TSRN2Mp5P<wA}@Ey{k(eKt-2%A=x@3Fe<IpOe6$V-k3#tP9_55Og{dJ~8yE$LutW)vjG`<jmDyOqq>VBZP`HW)#&1h4nhy&U1yq-F&PsH6Rx@)Ro=O556cnxB$!Q})C|>|RkgUT46RC>$IA=VA%&#iX1qB@vTh2?^V0tA%ClNebP4$=&7*`|njCX{Fbz%=OFjByg)tx`kjPAGUva(G*L=_K9ZiCQA=q`^bYhivp06gQr`9+(#8M)vhH@boog2ht~<kG1_I2G6tn|nsLa5@MrB==G0#iSTN)Vy$IF6dZ##H###`5-#N+P;_wzi#&*%moUTIHbw@>sHWYcsf!>w7Pem|2YLV25^UFuruj}dP)c`={ao#bv~uVh-~UPV2nJ<|0LUTM!4^ISjjT06B%Im@#t15YS>%ZGfv{l)e1!{8)8gY<Fa{HDuslE;5N=jnMXkD;4auPK?hHOhqnlqF7}%Mxe6r*>n^g`i2Lilj~*Ot+S_R`%&xgCo2As;df+Q`Hx0+N@LgG3q0uB1U*H&?YPB;C5q<!k_pT*Pgv3<`-IY`yu%#~&>I#hsL*g0txT}DAE&`p3_^){)@s<s!^<T#{wM`?Vsg~8w)gHC1ZX)J@r!}yWS0)Y&oj%>Uw!<guX~P{X(xBN1cNh|&?;REe?s?~LZ&V*$uL$52ZfK1Fui;yM72{f>0+z(yikQU7AprZwylsb`WB4pc=O=9&1ga3;x{zKFb^de)DGFLzpoC}Sfr+P9m=St0od(Kv`Kd7lNfZ+i)t^#%dfqoCAOI<^Tuy}VsE#ltg{&3`^Y^N~^2uA)wsb3Pvn9?41#I0HiH}%8nK<0lE=+Y$^cC#7#L}=rPq=r%bhrbg7x1W-F3Tkw>UKo$VKRH)I17F>8ire*6tUf3bDcQV+I2i^YYuc7KqU2O$hc54cuwN{6b|@KH>GU{gW$D_=V$qO;VOc&Qjja=@r+P`0JK3Ph=83jI#1RqpT3T$Xl7T_J&SgqKv`vw(Iw7RXRf8e5)t27Qrx5%HjhI+63l28aHCdD#y<@jquZNtp=Nhae9XP@9l&Gv(Z}VB9vk=&3<k=bBILBq^5|bPL(q1_CrT4;Pu*C$+DsWRn`K5bRWboo<(*6W+!(~FK*f*PmRcdp0ah^p)xc?0qr1azYNRuwI*6guOn%AI&VP&k$pAgoCNY{j|L{bVaj$K7JS)s)`_U(`h7SOb@R7o$rQ)o0Kv;d@<b04h%1-}rM6B&y-8-?bEWCsbAUEem89^_MbI^+p>#uMfLY?ngJ>EpBavIwlOBlkSdSjY0f&*FVoF4#UAovEQQx!Dq)_qh_RAM-by3P5AP&JYE@M06Fi>o-n2xf#Mc3c(|X1;E!ZrvDyDU91LXnmlJD#+>$Nb&{ZU+RNA@WB~tSc~TojM?uRI9#-JgbfhmDxfYTnip85Uwq&B!RZ+;_9ezvZxMt5m?p{op5d|nu?~KoSRo2a*!`tdnMJT3&TlErkh!_2BlBLJv_>Jq!eY@a4sG_#l)Jp*)dBz6zV~`SN<jF$k_5C;!Sb3cX(gIj>K<hhK36i$es;UK*#<(~r0HGe9mU-lXJ)_Sc1wQG)nOf3+1vt3zeLNwS9pCAnl#kJ6Q!ruaz<FNuYBg(1Ju35XuZUeUFBC=#_{K5xYP~ik!sOcc~FFLHvV%4Rih`7fDsGA4*U$4c*MQ#J_iQ#{%wsbEQgmS_S(N&8uXwo9%f!^-bJX=_k@sdN@1&*GwcLnZ4}a<_d+0WsK>f^mE%M-Cf;&vfpQNVGDE;d)C7byh6AUE&~)S#`vzH`oB?44bg$g^zm!u{h57>usR-_gDM4$?z1XmPqCs8o&b?%dx&4C1#Xl5O4l9GdU6upwIihFNXsl>XL9`@6McXX7y{~)lW;#?kvgdlgF#l4tqnDNuyPNk+2*~gmD^5*TDuv+cUAV0%rfEO*%RrWdxM0P9z6mG?SHu2MiE-S55kC>B7p5*oOPE%kjDau8=Q5+Botp?&9ufecI=f&K(9dP;b}JLMLP!fuXL`5#QWcSX02PAy@)D3pJv?A+kn96*aFF<J9PTJvT1StZ`E3Z7%$lVGnKAi54sHV`EU>?^(f#9IjtoHrd*=R4Q%R4ugcKxf6CkAxg)ZVC9C6+Ar9E6WAm&Hkk;z@Fe|5Z410LFHPH&FTHD4&v#b$&9#x|r}Qj07#Y{2?Bfe@OrfCbdwqJQr##m>?TWlY=~jYVoT+G;Agb(RluZgkQ*u3Xh8C`blO_LB6ehp^*~hiHv%xer6YJ9^cc5^?V&uz`apivoS7r8DwE2z_3N1r~d2B!yln9r@pT`$*ffzXkUIK&L>g_Q%ARta2tyR%)WH@c>8AWVcWOWjGpSg=N8%X}hpSJMmPcuVnP_HIPN%iZGqb$BQ`vbw=!6g@<P5)-YL3j9;FRi6|I&YKS|dq6ifQ3@#S9mI>GTlDlwl+G{*Gm;CiB4^UC-rsAuHPKPX@2I|qln027G=7v#uhmly-4QyI{W-yhg`S*cn)n@VGjLOy1<3ZDO8F-^keTtR-yF9|YRixX?kiQRwzXH^O{RUhuxLlYmv?gxCNH1D+CYvdFRQ^9sAnFVdM!i|j5AA@FX%0XSmio(ETr^;&$|gZ)Fu{`9lw7pB2rI-2U#+5zZY_}(UTfQq0$|jH7b&Wz+ni~nd`KS975NeNq~-hNPsh}}-lpR2YM#x5u&&W|g_)u-0LW`1iH+cs-^%g%j6<Ox!VHE%=WW$3<3Q5gcc3b?LMOcp{Kg|7g^mW<x-__R=`syPi+YovGvLG&ujibYg!i(>%npOgFcce?xdbJcUw@3;K1eKghQUB((B*<JeyRrddL2UhL?;M_fC!E5HdyZvICz-dd|nLW8o4Rf1$=PM6W(DMrEx?O6-K2F%)xR?oF|4~6K)Eb1+pd110-H!0ZuqJA1a_oA_}!fvwe>--a`YtSRj*co{h4VKdEQ(^u!<_*ReD?hLFHd5<;39(-lCqnOTH@og!$LZjzpt^sxv+YUl=sKMtaMM++<^d76B5*$I!9Vx}Mua50YrG~`V>lw9;^1ypN?_4%m(Q%tEwLXlA)A>2bp9L)s;GG8kyVM0TdCC#{2kea&*YE3{CpArgFOX0M*P-T}GFhw}^VvNT%@%71`5R2@igq8bDxX(bM6w>w+afm2|i~hVs8c~x*!ixa?uC%VJGg)>@zUpT|d|-zTFgz4aNzbCfW@_=gYlvV)CnC2F16wT3AxZ##8ZfGm&wK@Lsejyu|C(pa>s-WW7-rJ(h*73P-r6h9;5-^DLWY0`Fr3>q>+ja%EfZvTZ)|G46y~Rgm&~c9eagq=Ih6c^XTNTn=oDCrfaE+DCYueK4NrilKBZ5Z;R{r-Rf_eE-w2qM54#Emr@*j?GDS~flTl_PYig6F53K~_A8ew+11N@=-{uJYjTQ+Uy9~&!5DmCYtU*AR16!^@48^9v1I2I_OdKsx^QE1iXzI%{+Mk%1QAqf5f5@llSB*Vh?Yhv6Uhd=KFj2)OH19eURS}MB<+~8Qq-{zBK~F#PRO10^eoVE)iF<RPt%Jv@p0Mq#^Zu)!y%3uQBC_5@twVtvW>4aVNeo@7(V(`1Id8alpmO@Ym#cy3jXB8K<JA1!h5Wv+n=K$&Y9FiH@W-5j+!G;knfO8}^f`P<{$gCt{U&_*5_iI4Y8j#nK|9oO93s`};jW<8cxx&@<~y0Y-Hr+cc!(#Fw<^w2{{^Ps`s?tC*%dS-(&cR%-2@T5g*1yHVLNGwn2_s9oH($keV!!9HfbsgUWKEIZGIMco=M1Dg7mmz)5@VQ?Y*h|#^Is@Ul)X&++uOk_M^;Aee1lPg&2Iu?NnraQ8~iH`n6L}L#s5JPHhKAqr&aaXREPh@b&I7>VI7xe7l8>+Qt!YibkKG*khl$*<4cUwl9A+lyycSbh`ukvc*P3Kxa7V!!Ya)==nERcYbgo&k9CsYaGpv(bi#!x*w#iijn;<g+Am1RT&W@gzN!YgEgg;Qc5XhlUwdBRIoPfnR9>~bOe0_Fa*sQvTK*ePT3>#Xcm!0IG)ZjZVM?KSj^7RSlcA3HeS0Jn&|c3^f#wrAvI7#f;wRVQKiO0jddE!!otEr=|fI4o?Kn#+o_HEYu4FdIGM=2n-9nTEL2z<7ePh_2(kbHfsmk4!9k+bMFdCFHX}?%w$ZWCLDK8S(Tm7*IOhU#uw<suu-0;(=3#jx=kcfu=R73M1D}hA&&7l~5*`^3B>@C!Xh47}SQk26s0AP>ARRcU4Hw8vK>`D)B7*|vt5hCLaA6HFh-5Mfdm;5e1d8Qo!60$5fI2`N97{FjMog#WKOK_w@o}+qAU3Z89u-_J8bcjSNiqs_;Jns7^hG~y_dC7(MZAXU-q!QA#OCXt=Z<*&*NaX6_%!`?{afoU=S_ch#Z0_ZZ*JO*uiok2Fdw&V^Kb0W=kL6^*r~ewu8y7GR1=k3W9Ij#`>$g*H(z^d<ED;zn1`*u@h&62FDBw&-sPohb81WVL`FPx?^k4O+nmR`ZCmntwrp?ciN1TO-~X(R*~ysPtpCcM*vOuEcZYuJh>XeTZMiqKIgn8S1Qb9b1yOWOZhZ$?>LFKK^;$RbK@bl2JP;5BVZqb{7Av!`Nr`3mw&=Rov@;1jK&WhBWF)v`(3mI}X#f!DrJr<i`sok^S&GAg1Q4W*WYWeOhi#BlWI%QkW&l}m#s^ifRAgKhU?8D^g9eoYP$tn7RagZFkf`q{70Pb=wOAD#sEnxe)_9@<gAM>qC`^Z$Hw1tnk^xAd0AwBlu+#&#^TxTFx0}F#1*|r}0qRd=qCpZCaMyaE3>j2rC2mYWcq9#yD2)x(AZWv)jcGJx0bwix)YbzSCVP-{WpS5@3{ecBU_pKimD0w+3W?(<p&Bm`fMo)DAfqg@GOjF--$md_So)p~wKkv%Nrwe3)wl#|nFeda(wuiYEQr5lt9*Oa)EQ9{PogSOCc6|SOV)3-Zr5q+fUaY+9qZP~*oRHgAp-0vjAq$mI2noA(n-!Z#x2<!7ui1|ZvLr5SJbtv(`1^ES*cnW@$70Z`TC@FJ;F$eeEFL#qC&}iFBKt5iYUtNQYXlG_kgGX1Vn&aG<l#v)FASJmn)z9U#IEJFwHxh%C=8+M^j73A`8>F>glbFh)fKGkvO|A<zY8{_K6FZZ?n9+W825g@Yta;yf~YV630bXgd_qH;z(p<itO>F39iMZP<UOtN^}-|qrONe7GK<RX)YJ2i$tP+Os5GRTiD+C+NtGaoVLgbI%LG|%Tsi%Evas$X=8qALUo6%RQZ!4DV;-ypYZfPkvL?OVs~7NOq+{@S!*vn<{w2bP2PFJ*{REK$wYu5g3P-3bbpb^{=?Gd!=;OYwbn06ETCnas@aFwKYd>BYP06MEAx~+IzG3ExE`}@V=w1giECM-9vo00Jcx+ode!KZy{=x3mzRvI=_+nr)`gCT%-Xw4terD_I8Gy!tHWWj`D{8CDpS$CLPUdl5(E?Q=k|q6m3C1TrEHB#(dnWbPl}aIqe@A%$p)R2NR&e53&&7Z6g@CKOIGNC)F>mQWVEkr74;lmpmG~VNH`beJ9g7{!yaZCQ6JH2bHpn7PdjnSMmgb+R+=J-(wP16E8kPM=%tJ%rbNuqPpOq|m3>#~-#dyVjC7Vyo~Co*NY=Mpc1+iEcyoQCUVMM+>T*?$zKhNU>-m$<`1d%byE1aGUo6XNdVA0RA+ob`IIN97ww8LIyws^7eRNnZDsk<j&_Njq%fxr1oG%n(9n$qDy05GJ?cIy0&R}xTphA%_HBg{|gor|kAR$5o%7m%Gga{2H5g0&VFeLy21BgT-3WWv?rU+324<1Mk9vU!^z<`8E0tq;15FrvZpb)7*p}~X*QH3dD03kvHl&L{9i57@ZCM*X$z`=uq2oD}e3rrCODD1%$0l-5PX&@mIMJN*-FwkG7-ORt;ky)2Tmujyzn8wMBf9-OGTc2~kx!n1>Y}a$Xb=_u-P>osjJ`$?wor6zg8yV_Q2>oe&x3?0nyIuV?=H^E~LFDHwIZ57jj^}AFW-?z27dLExR`coi)`rzLK}Hv#D_7>-l4I-dwixfQ`G||;QG`60u68%9p;;}WltRGxaW!&cHw02TJO6XXoMw?W_Qpwlk*_rvXt~|#Ww_>z*Lqh5)C&93s3nT@dJ><j`t^?Akkh&`9t5JErIz+~V1<RV7Eq>yhStEPIVZAKW6VrLUVEpI_EIWWH4)hrgonT7JnQq<BN~iV3MEhmiV2cZnM@SkDLo308El)JOq;FSOxA2YCTr{4aVy!)i5O8N)azsyFmzqWP;}ttP#Zkf-Q{su-yE>0P|I%fv*S%F6P(s{lIQ9{frtbVoU5jnd6t;-n*9`lagcA_Ex<U3OX2l%k5T%%6yq5qf{k|0J&8Nf_$^O8nk1djxur-t(aE*O%ZF+;T`cK~;8^X^I^m&eS-Z?02)p8yCz}k$>0}vojrwvki6`5Y2T}K{jBk&7|C%D{Sx9Z-2{ABGmpTj#eac((p`<3Zwr}j!n&Pn1yN@60(@v+o^2SMT`6<y_-o&NBhE8LBJl^x()@P~u#4i)0<K-AlYc3Cz0i#uSb1^jWegD?p(Kp&(%DJS(<jccuo|lN3^;wPonhRtZ;vze42m0W}vGVcwh$xF?K}Z7Xz=3zUo$CXI=b=Fv#xzg>fhZ^@)WSf|#D#k>7ze^gNL;`R(8^>g(18vSMa1UJLY;0#LZm?yGUusqch3Wc)*>shcu8@w*2DMdE@t00^gw}#!J1IXc6pX&FP3`zal<dpJBSyWA~#4NoN87ICV((NP(Yd8$Lnh<rKIii)b0XIFJDUk@rm1AimxF=F>m8payf9Yq756Gqo62g6k=e*28cq0f`{wo+KJn)&L9dR!{{3}Y;*aV=o=byE+m==sm97Y@X8G>tW|qatrwp23-1<{q0(JV)$*)f9I22glc;C%LSDYU)MD3(lc(!asdMc%UAg-BGxyrPBfV7Zf70m~BSaXWM3DvVxu3?*ZQ|v5rM~Ub+`4)?qJOkevEIle?HwAJQ88Whc$Y2HL<yfY!gY?WVatof#7Hm>>r}y(m~9g`-;zPWaz<X|><!_7I4<3U_wtp<vYKWzO(xtsX{4Ob`O&fSdN>m7d|i*%bDyw<ycExe{ZQfw(^+D~v&^|CBek;;@zfhPY<3+@Bqv#;?mIFbj0Oi|>7<i<T={f6Iq^IfsnlwaXwa}Q>NmPSr7oeMPI|W=>ow+Qwntmh)VN0j!#GV6=c9AJ{0+wA9`S{!mCgpY2T${HQgTtwwsSB-E#G)HE+!-!x)&<K8H3{jlUW0L^K;z>v%8L^M^#_M@|K5<Q$L&x4qzW6bN26Q$HI7QsD7U{IFNH%DmF#_yv)33Rh4RfK05ODyzjZGH@pY)8loq&lX<)N8KzE;QL<*P$92f}7>SOf_U^D<t;8*-w8YH&6A5$eu|Qp_zK5Q3nAIE)7p9%{m%NL55=S-doa3mChPD37^DtUR&g*E)NA<ObYS9B3a}@L_$%6qUo{103@`&Jo9HL-?(q*}u5*E5)>qpmh=C`=*Y?O?N{;XDRrp~U9zNom>a*k#(QPQ*UvBa%)Evij!?@8VA@OXC5@sRYx++HzX4`bak9?Qm%tXs~m&;FAT6*pv7JCS~(6y}$>9PR3!eq&ZJ8`-0>*KJJA)O}@5^u~hONv1Al#8WZPw^QX7jJXi?pxucpm~H1w@4D@yFikrc&G98hqxa}U?pFt<W1E{<Gxt}O+Ugk1ZJ#=KYTFj+q_@*`A6E@ocX``g(h2)r)L!c^?)T+If8N40Hg@A*t}Vg1Mny!W5^Z*f4)`rqw~tT-pV9j<%)5*Dg?`AMwH#P_t+}kHy|}yDsSai=#IpRo0>$UI&n{iaoZ57e-6sa7S{8)CmuvfyLEs$vv%w(12EsW=L*$uwB8ULu`qkU1UhXJeZzp=ZybEeQ)suiMkVW%hAxZXFEHvLv0wYvgcg`NJJ$7!EJ<hbS@O9nHTdCA9mD4gbzo1-w9UBOW2M3V`A`c=H7NA5X6CT!u=7lb(9t8)9(xr^AgQFrMR!%cY3RW-~`!F}1F+x=h6tB2al5;gWj;Hs4;UiMFySMULt|Yec-13KYlE=A_KnUSN>jH8|aTh2SK!6}1h{DrP&g>hhdWD;JH+HEqO&T@Hqi>31bbnIgtR!;O(LT3GBc~{3_aP`+r^HTtG?a)y+Q0o7Qj&~%lqOO7{Y5^lZMby#JGqL=)9IDb^Ct5k1|?Q5+e4PCB_giXwXJvJ!c$?y01uxL3jZR~gBL5ufBe>sI(73k)d==VM@**btL;@=m_~CUZ`_~M(lhxcoQwh6(A!bb{q`F5v={sM4%?vuz2LIT+`QEJ5>@p!cW>F3tJJ0Hq7&*e!!AZ97FAK=*3ot>@C3NP(l{L&=|HarRp1hlSCKDVk%sG1Ptp{fCc{WD2RRr>0>ZHRqQR&<6|J+y)wis%v(;_8yN>F#eC9a;S!B+xT|A!=?RKGUR2U!(5D}Or^)e;w<ipFx#lvZTcT=1CW2B5Dr+?|Fl$sG4nhVc>6ABwk(p6H~qZrpQA&BGgR0Xqej$yOSkpMU$;c#p`9Uo1{M+H-a@>T*}SX4-w4(G$e@n}38iACdB%WdLQCwD&TmYLJ*{7@-+==jKbI!WhM2#c3`x9}QnPWBgI91KR3XeEkA-y)3FuCMo4Cgg0c&d{f8{9Jj#hf(A1J}|KGnC+t<u2-gr?bc=`(Y0}H)5e(RkLrXfa5&m7$HJ@))+ouyQ0I7lUn=9iXWD3U{XX|q6`l9Rj;bbOWjqiDmhCXsS`mz@Os~!5zco_i6~$QUSmHU4>CxRsdaM#6y^#hUwk0YqMs>(2=w8WGk_LTHKolXAxA!khU%rgqxwfeblBK8+cp)cs=+03WrK_R4I`Xx)XV)SU6L-rmwNKpT`f!78!u~6nanh83er9-*$46g(?sL~U&s27rcWdEZQ|Yfzn>CqHT~T40ncjN8Wn6xZn4H-uVar&T{jAmNGc@})FrD?S!-Y#J4J!jeC>La`b)jA}8qfJ~F3S9TANH=F(ra)3{7iV{@>FX$*{8W6cO5I$5`-w%J6+zK-1&J3!OqWDPNn<PrCNwY6HcS)e;4c14#s(hL)Rk16iwdR%k2VjNURNgVA$C8iV@EfTl?^^Ene^PYZ8LS)mc3V9tb2UCzJf{Yh`_P?tDvg%xB3(-R!<tu=j>~M=#-INeLDCxb^CG4DpNtOvoqzC8GcoG78WjqW~CCW|fkCnv3kZ67NwB0em%Y)Mc{}J_w2oDS=TK4_G|Sr#ZpAg>Aw&F=gWaEd5ecm-Di<b(>C*AHXz;4)my}&*>-cS|mlCjM*LW{P-x;>ePj;DmP%99#ghi?^7+!pGEOGOX(sz9xmoWZb*Vf#%S`KQ+#fk=7&P%bp}<y5lSWO0+C5p3_-z*5esh}RJae#_>GO;^!i;gRj4fR;6Wtf;K2h16CNZ66qq8B1SBvpnIIvG5Q#+7H3wRwLZncc_^nRVL4yS%lg6j~K8Fr>%PI0+nYfts@z%?0x0}o59V7HcbYyL5FQ<xq?`*fD`?J)mvhicLp%fRL<YjF_Vo@QXaH;E_yykX`k;5}{cKP0|=A}#3F(p~?yHe#aa*<qh&!{3r%a3M7V-a!ISM>`q%lS&Q)KZvc(YddvSR0L^v(YGy_+yVt8g*`iBQUrr=<4hKs&LxvL5le;l6Rb3iE{FZ^_L@Gc<jd=s7|OPb!wF*D*ymN5G2Du02mgNN#qfEI2;fJIm|oMAqtnvj^wi_B_t1V6@ms5LkbWGfB*sj00AU3qzkrV96F{*Nv1hG;1Gbaq={P<uhY0qSUI<e1cH4OJK>tx6()kNhz=XInBf3%I!v{L;(9Q-6QpVyNnJ?Hlz$14k|Y`{;Jj`uB05M_0cm3(pSe+PCe9&S*9D^K$*Z1+^qTDQOq@EYE+bs5Do}JdKk<9aAxQWA3xb#%^+0N9eDp1IhJ;r|c!})V;awpz$Z3b4AxpDQ;DW4+lgSv8uw=5_i6CjqIXxhP`GaUD6tcUg0#1}<(_Mw&tYg`>17XGA?Wj=J$W`>E8)9zway7Lj;fd<MH`)#M@rIW%W)RaqT6)rxjxbyNjUI@`j0aVAC-VU;Mi{9L^2Z`()r@Vl8UbqdyB$b?Gq{eqTtRM}$x%-zf@paWgFkXGFRZA;%56jekD21}pIDf-&+W<}levm>Nfvb=Tm+88{f+)-$~w!U-OJAPuM;XuAl%Z-9k;x5)f;XdaX7l^eE=x8o24q{{iE;_DJ$4nn2~;T&1{B?Buuew`FK6Eu&8kZ*8h((y7EO@Axt#0oG-03`Lv?>Cd~q_PUf2v2?Rk`B4ej}aaWd_vTJz&0(jyXi?C_RY2n-N?TA-3YwNRAfiiaIjvv})5&p+Uitn6Zi4r2uY|iH~3ZppY_r9V>X1Ip$!mK6160?WW{k(OMM^iHYBEbYLoSd!1hED~o8>CU>>HsnRWu<w0*^Q6+&^ccd!vL<m_uEkJHkxCHJ$RVs7=z~FqoSPfrUFOFmh~+|nPC4=H71KIFAkR=kiIUH(Rb}o;Hx@ArT-_*GS$`P^AFO(&b%oC-~W%@1{trJY3n7+M5~JT@hK7h-C0iL{@c2)BM2Qlko!%%N%l}}8aV>!V>iURx_Xs!+ECI!fTG~4kgO(G-V}a3=eAG-dMnMR;~ENs)l!X%{wgS>`LT@t8<}ytB;=%Bnum0p*2N9%oF%UBUz?PCk&;u(fui=(VL8a=AqDz%DQ=^6qfut!n@ZG?no-i3-Lx3Et3cv29{&>AtA$=590;Pf<k*=uu~V}px?LsRcCw)N7P9n1q?He^C0<NjZSJ&ivSqzY0teww(gr58lh&V-Wv^0PMQNAJx76rf-N9JToGaxx;JC_-G;DTwE>`@ahEZEFn-6qCKqhr)*g`Nz?iW(j?-*eTLygubK77HLdcg2K^vB=$tc6Y_h4lEGm9&M1<Aj|Qt@Yfh3**s6h>1xr%Tz!9A8EtEd@*uB@<la8%C*&@VAuFWCFqe9k!>Bd%>0C`40s|!e@URxcr}|2=M>POspPuh<egV@k{=vfKP(@A2&!J`Zpp_${W4kU(xo(1oo63!oL4ans%61Ev5`d77L?W*v;jJ^qOcNf+hCs#m|YON3|n%Zk2-Yg<afSSAuVA|L7Z-ESdc<~g*q6arC{MmwIp}V+pn`{4yLJlDFC~ve!<V-gV_uwv7SXesu?g9u1wWoFnP;9yqq#i+b<5*4IVR2`I@6$_qaL*I%){wm!%%oYDt(Xptt5JW-BvV18OU+N54xO0|*TVUlX(^?w@XIy^L@(l*jjU+zU-kqLa^bEp{xRtz|1fr@j!U;Y9*q1-Hq9n8D(s-XLfb1`wy&UmfPb;PFPIK)tav`;=`yC?|X<Zo1a!aDCT;6b|O7wt90nmbL6`t&#ed=+G_G!(naYc{$PnF||!ytIT}>?hCA8vmUt9Ql4{F;~Ib;y!43Bl%&iE;Auo4i`?xFG;Envh#+7ML?E3T$B1qOm~>2*am!B(f&yFFKu|H-<?hohnE|7efhJ;i8uOIQ#byPC)<j$NwQ|UJrZVNu-+fimIorTZrlE;}G5Y;}*+w&OOCZ{oYkP;~Ex19s^Yj5TI+RNP_xw*|6i1^5e-!e`m8m_$kY;SAtg7ukCEf!MxWUHOgiP^{0>w2TfLxIz{>>m<vk#Dcs;9`S0G7;D1pYCDBO_gE_JOS)#qzS$H>$xPyk&M}TK{cagQ1FFHn;bt84)3}#;=|34*U^h@3y5h#IG($7qHlc9tbkPxF2(ohl5YAe|MVh%c_GSNE6B8>~7FXcc&Y9s!1H&^JpDW$;OA$X>=6?0FX8ABSU>}HJMi|q|M6fx?!2;jJ0obxV87xV#%sMd*&EBmMFnTEABR{VAY!>(q#quO)eb#f!%`@mC0&2FYZ$a-Mz_{#lVQgz&*I8ixM9+W<sr}>HW-_?g>uL;)~AW8Y?A_XQwB<i2~&Qyey_(zw#cwZl||%@~Qn@RjcOh?(waZ-m~%nPwD>>*C}9q@&8Nwu5#`@#w>|#F~s*<Y1YBB%z199D`UA}dXH%kn8I6^t_44gN#>uAnmI(eXmu6=Udv|nXL^MqB3KExoGOs+iC%u-6{)w$pj&`3;YKecNVJrT>Y@aSgFcn&wB{{b^aBXA5!Wf9D}u$Oe7Z=-Qb5tNiY^o@Lv^NH;%Ym3`<5R3IBL(cFij(O&+R5w7l1pd@P;eU;~^1J9DQ`0l9-@?-pDUXgg3t!1z`+c0brpG5(?VSzkKI#ID+&HN^bxdg9=>{TGyNO{(EJ%Y3Lvn1MOx=i~G}JB;~;i?EHVL?78VpK`3~Jtj6@inM438sx3l`fu>3mK-~~Vz^#=YSSfc|AvppOL?-G%<XzHYOuK+U6Xq0s2^X`?+NdK_U4TQ>V!->9c)34;9?DGRWnl<q==lu#4N2JSqF1N%%TR@GDVKy-AkAlHEL6GTTfyIvnq%xM6m>?zizg<}$Nlhz5d$=C0Jq-;MAljbVo^)Q0)ZB2vu%t0Usruc0VY_sGQtuR2aSmL{BnSy!-GDt>a-B&pd3o`Vd+X7heL3Ak)BykO%t=-%~FL6$%-4YlimrteT`6>R()Y1FfP>G{h?DiVc>+}OC|og+iaB6#{xFasgs@4t=6%lQ&ObXBNB<ziZ^CYV}2HSJlF=@0!h`9;a8`dj-<v_JM|>6n;uSVQ>H4tlU$y4I~)t!Y0eGXs^B*{(KGhp+CM5C-Wv*ePok?=)>;P`%Q;0h03RWY3p9C)5lJF~maHADq2khl^8vV97J!Xzd-MyXkD%M+<-V-8NlWsQB|DG6kbeN{`CJ00gZ#P+qAu9>ix0;^s0~$hYW)1T#b^kEBbiv!%-a6g8d$3UUy`0yZ9OeVN(U9Rs9BnfP`J11BUe94DoPJO@#xW#ADjh&4cqR7xSl&d_MCrEPWErnqurmYR5A2Zg`aSNYw6OH(kUF%zFaaJ=n3ghyjLm!&`NHcdHbj}8Rr>%Ii6!9UgJ@YKkj(EapPY6tKu>dEgA<^u;0`Zr`kcL&UK^4f;`{V5GqnK3=%{m_74f{>Y=@6pg#nJI(>fVNW+cTlaw_~eTvixcLcQ1MOqv1{#Y7J1T#_SFkN6Df{794TNhWN@H5FFm0?qs8ZU{H6#l=nk^&SsnFnDMs!ZryPsLT0v92oL8G7tal)Lw_Ae1L;$y*L74@JXGRtw97dq~q{fjY~Y#~=<{E}zD!i3F0%U&6TO3a17lDw(m-`oNPbQy-J+tpZx;B{EvE3tKPAR7A&<8a4utU!=yM8L(Y=nEv8bZGu^P&BWhc{FQ-_QqH^bRQo?~R!v5xQCBJeYFeU~zZoq_Am_)K7*w(midS@BsyKE4!8AqCEbFgWj)Zr5sgm0u11XQ~i0856vC{+j{8S6C8}elzVr6z8yi-ho5;a_@5#?kMfA$bqb+jC7od4xU)^=Q4J+jWQi;1~oAc^8MxLj^?P#TXnW6eio&a^|@1`0}<P6y~er4i6~j<A(R^1hVQ=GCPL2I2JdT|g5xX|Z%B$N-AOmKIMl6x+xsJL5#dv$E)N9&IBoWWR_pwFdRf6O9LCB6ERDns~9okL7-X!adkL3)!m$8pd<>g$X~GIAlo%>wZoY7u*u?l<{<^{i{tVOBPpbRT*s8dBUl4K8)(qGpUjWPsQjo9(Ai3L8u6}9Feu5%)6<Ih}t<PDf%toqw!=B*F99k8U`C8Aj{j14jTKXzraj~7VRmMe0eDd@i>05Du1hcFIVqdMX%Lj?>ocz0O{tkQ#D-G>W4IWo)r*;`^VC&%eLedXZgJ661z<{RMB}L=fWc~mL)bH%4UzKP^>leM(6yAZQqgJ!G893R7gkufl}Yh|0X&jSDqyp0q}+Z27IOhU<HU6iWX=;$gFl?B{@oVdoKTyCV)wUu(NC)5sxI%aw+P^tfnFNKTQZro5!lMDId4+vMLOxqk3{*J`{{)H(RD<WpQ7f+AWC?0KOq29JbsFR=K7p$STkPSr1K}c7dup2q)@C!4j7k3-J8o7116&(eNN&q#UG9fyq*Fn)>ZDL39RZvG;Ye^_*f~-;m2ECkc$5S1x4@a)f0ta+jQ@+t;_G^ZaNPOP@4jn4pH($3lY59LH@Esr}6dc2)ZhpX*W<rd3}KvtLZB>;Aa|5&Om<fZwWX?!UiHFaAI=WEc8sURH=It1<#7MEEQ6I@AUM(?nX~%Mi9P#!CnH%_dz)cIYSX<m+Uc5A)tISE!~(6c~q;cp-xeW87D5YR6Zu>0}?>F{+Nxwz{vY(U2Me#geGT0Gg^!G_8>z{9PI~D!w#r%z<2YH8HCAUb2*WcxfX-p3Y5|;L^Tcy4*JduB)8vV}R2wtnKeICt!v<qlU=#Y*G8B^ryfd1W|qoEx4SGYE>V_U)a?F6Pm(Zjqv?8Om}|7q0kX;I>#jeVs+Bp9MBQauU6EbdCyPtS@6Y3#M^5^r9u88rWL%0(_q?j*r)BhP=Hw>HC;!g<gADSp8_2$rwJhyoU?_!zOtKeZq+#^&m75i7CTZ?9UIep(pwg5LRjv(c<ROE1Euyr^(<5kLj{Sf*%s!p#2QU;*X-dERUBF{F;m0q$U2H{T93P~8mOeeA2_(d(E4NZt%L#1D~F^^y0A8@s&JD564s$}c*0t;pWPT-2Kr0(9toHC*J7&Bys0@h$DL+0H#NZxp$7joWMX85>`Q{|uWc)swyJgSEGPt2g!mH3%RH9mitoU1OL~w5SNm&_S$vPM75D`TXrc1#U&++DL%utBuL$_doQFc-6MN}&HWCV3Rm~G3hfDw<%*QO+4@1xQ=GzY22jis7z0Wl2^tSQibpJvViZwkahmb|k6IJ;e*pd1W7I{BT%a^sAE~t0!ChZ`U+)J>O!BXj<N{6VOkh~tR9^awM04k<1CR@N$F?r~MqCj485K4`=b%ik1Sja1LjikpK0ILv1VXRvmnCf!H?PHliDkE<LYOzovK7b*9eu2=F3%u2}m|6r|=Ek_aj`Mc;#AFl|S&#s_S;hb#mcii~1^vU0=fC5O=w-N$%xPKE&QSH&%|EsnS~pA;;Q9oF_!@3wilFC0CU80@66-4C4-nJk-uMNdgx8Tkn{vR0wqRp@_0Z>b7aByQUdKH<VGL0%TQn>TxfpE`axIGXYqaB*$$$v*AQ+fSD|3nYQ~9}opcLGVmKoRF#@id$vi1T~mc9TXzVDS~U`OYRrg~V^EmbnTS+)YXTNexblle{>T^yl=udw2gs3~aWyW5EH7^;%o%4-t@G@PANrzmwEk^bgx(Nso2+t#z#Yj_<EFx2;!s57_%w-jBR(u8XArPetG%%895wL%ba&rOUje06XH2!%RS5#UNg4@XG&<7+dagvg;TSYy+691zX4r^yyg2nO_+MM(Pa8<`y}p`4Wu{{}2~5>(P^Ei;I*q2t#bPwt(hQ$fS<pjSqD{W-5Q`Hul;lzw@IaIpuI5!-Fc&@Z8hc`dk4AOY5QN~lEj!oQoplUse2Z}?K=ohHsH4uVjGeEW@kV`H-s540c;-~dn9;7=O@a1blhAcBw|s#7+PQ~@!+iMgR0X`E0vli_N`GN^UVu1c#q(oBXR7}Bpt25Q8)@k(+GZwIM%6)AEImSG0%j`<UGHvOb)m})4v<YSglFfkg;^!wo4))e2lIP;*-L%cUWy{OA=12qSg&74zq$aw%^6Zv`5uB+QHY;5{-%UjEYR%HBgatHe1!4nxwDk<*tH^b4hD<$a-ID(gT!Hfs5f)S<byM-9N4_P9BhVLp4)d4?94a|lY1b?`D*_^VoYO|{q!VDYa?C0IEXA^NR2RWp^wJ4;sKVNnMal<E@){~nm!P5!Z=3YmsZ8e{+rnn3()oQ^Y12Sp;fxeF-#x({6G5Z3OIPlQlSp_Z89dQ-}Tbf^AKRkW=fr@&D_)jpBaw*7L6jO&8@-wReX7ZsSZX`Z4r?F`OGHaSp27>fzZ?|#*blVxT0i8IhhAlL~L+3vugo;6Eg>yN30Fc!gQj`r`JlQF%fGD@{2a7eTVIQ$FNt>Ibu{@UOB!hPnHjpBmH)kJZr&6=RfH=1mqtU=hZ90VwCV^-iC6(2QFV@Ai((XXoqHMF6M6|FU5%Ynyc+MEk3sI!BA@KJ=Q`i&6bh#Y?cLGfAW?orM_(E^bt|PrKqG3MG8(*ET^JTD|nU=B|&I`IKA(oDQZ|3B0h+oANyl9~x0Kl-{1bU$YkQU;vGV03Ea@1ae0e|$gJT}3`0f1<MetJA2yhv6dq4tUfe;M0-<SikkByFqR5l4ID(E9mYu^lW#5Q?75gqmRuOuV2LGD+5&vlZtMIc50n+PbhZJ&^wv`Y~psKU(FX4nPfF>6x>#8jB-I86^-so?g06meo4esc0hDL=q&fpY9(gBUlV)*H%9t+-R8K=D|LrFHp|9i-hH0OG8r7x>BF!ScAkqA3o2MIo_oMj%i!h%q+K&&H<p-T+SGS92b$3puGn*ogi9Et%K2Xk{GAaHLqyU!CMHdHQltx$-F#xkyJ1*ln)54!LJD-x)4SahEcD{l1_I@p(|~6TYpoO<Qi!L?;}#BX|9z`HSzM{OKq4VfqTyZLq533&r`GUI}$307t1Fh4uFFXuYM}ppDZdl40KKi1j$w}22ZKpB)b7!4S}Wl3LVxWsCa<8dU&dy!YYRjB(dYvB}F;(fsqx|IceeCHY>?-tKJ;IU$%kFV5tpHOq0;Dj>|&#dLqxT9|mLpaNDJ1TpA4`8<u-{Ybrz^yRAGfAO*fFE-ZvAU}}HCvmEovbt_8|CYHpC%df3sKnMgADCQQxu`CdGBCEbc8ko<R%t00k|DzM|xk3uq^k|<|i!fb$D9_`H<yW&24QFgUp@xG9c5EQ8M#lk2rwl{5jU3h{+NO<f8{{>ksUb>CKTKJO&d>`01PSSG&-7yKYo7;52F@_6F<4CVsJp{2n>#-rv`iS13MhWo72wE0cCGp;h=eUvD^^Fgr{N!o8`UsoglSI`sFW?-d=sS6HUTVVGXS!NduC+vfPs7<nKPrPXbfc?N?b+Zj3`S?S$TJWaf&UEiOGfDYT($cPKGHGJvP5TpL;GK!>~}?#2Gy_<XbFRn)x84v9f8cL$-h{VdctZe1wqd90j3wJfELFSm7>!E^|ig%{N#<cpAwcC7dj`gF483IHFvHhYEQvk)XQ>nCPjx<epECEx&3(9Gfa7fz5BsjZBYrgnH}O4Fcw*N^TI@Ddr2x9~gdQzWMSt7R(dfM;gsyR8K%R#>@yj0FO)JKTxS{C>j`B!SJS>#087Jl1lQj{b6bMab_AkU|Ck`@HURvmC7O1Ij(8ywex7s`$loSGae1CFbJaJfXA`r{-H8}<>#(y2GGzY%}YdFa$|I1jd@2cU`ATiNCzAh|EPAz(T63@&-arq)Hj;XzG3RDJrHHmqJf?k+}s+ohXd!wY2h(vNDleXOF>wfj{s<jof!mfR*DB)%Ry0pwiL}fjwh#zkRxq5A49V7-eof~c*5i5(=R&<HX5jX(@HRgZNC_bI`T3Zr_n`hM1aTBA>?!|SD*S8cL7_sN+%c*$3uU%hX(8;2th=eePu?RP4O0DBv?wVI&9#S%(9#9`~!$GSP%ZlxVE9cg=I7e4Nh~3KyrAUxh?XFI8Xq*qTXl(B*J(8tNDoWZ}uE~(S~u`!LU$MME$xRp%6GWbZm9G5Co_nqtFjg#OGwoj2faebMObD#5Zgeg*)~)+*E<czx2Fxg!@h`oXDH5uPJ7PyGO;2=L^zhD4&@p@CMk6A1a==GvZI5CuL?=H1&mKWTaWs_i?B1qMA24tnk4^8h;L~{|*e=Rttx-EZ15&U6!~3!|h<+0ED1MJc}R8p`YI>)S;@bLx(h%0rr+Ld}sjBdZMyiFb#fd2DCQ^aE^=^3zH)*8FNO6_n-Wm00=i~+wAt>sFLA?vpw^nN$8)`d%sSPycb<PBuX;uFzPh?ggLkbZ7aHMJSh*U1LPcBbT$ihI?*xcEXD8VLkD20v~!%6UL?nky2UhD;>Rl|{j$qdh}V50g0_dQSY1^L#`2kNq;NDVTWPfWd#!Bi7*UX)vul(YGrrrV(8k^RUPOXzZ_334ZIT{P<q1oOPxdF{2f4>kb!0-p*AxhFh=MZ;Bbz#R1%x<A_6p;&BN?$wOJ)hU=0X7!FjUY~-4$3!o-{Ee;Yuy0g^|6<_b^zmM-@o1VFSKFgC@jO-skL0-G7$TJlaT%PYT2+cefL_*F7TRc7!y$3ksBp{oe1Fua7g@Sk_0RX)_}sCigsZHb9ISEI6dYmJ!`DRbv4QERK;{q%2)NR_9b_5pl^|X}gPo>Gwnhe1FR7$b&o*EqBfMJyd+J;-ekIrhrI@=;se+nC{wAvTnIE{muJhAxWzQFWE1QK?Bw{HcKyuNF^m{<<4e+%J~QpKg3!~A&R66iez&-XsHVol~OrFP60XoV9iy7x!sxKCd}7B$38mgFa6L3xSAj`5R{}J|J1>+hCZPNz;Dy(hQj$T{q9ElV#7o3{xsQw-f3-~S>TLHuvV>rT}}hGsNtDz7%MIDz%#<`r*DXtBCUGVaGKYWKuXQ{lF7HschvF?={eGZ{5yvZ2EfhNeHbiJq%-O<8*lvSX8}IiC9jqj?}cWr(>-^|4xTb8llOhUfCKb^TZPL@U9ZeHV}7Q)X!RVQb*E9mq~k{&tY-+uklO*YOF6av%59vP!j=5e?56OZ$Mf3>Bd!63<SC@qjfC*mRSsd6JU73MnT)K^26H%l!`Fo!00+l|#&HI8f0Ty};1P|#GY=ec7-KR{Mp_S@fz`;BVNl-gml$7h=B9*z0r^olIt*trQ>dc;cj~B6$lz+t3Hxj6Oqw{J-iUKnktX4ATxh?QGIpeS(PwbUwJS=*S1D4BYKI4LmOUzO$|lqP7Lvh4mtIJTJP$avvl;&SY?)Lk5mk$IxdP9(#S%^D$%DRniy?zP77U`MLb@io5cpl%z#(4rYB}&8AZF^$D>XEoXvSWVh=j}9C<j0BIpAh5@+930V<d0O@a}u)z>PN>te<T~e{CTUAkMbcL~<B%DLn=B#$~rz`mjbpH%>t5gJf@txt3h{iTyVBHM3eZt2599oCRoKxud9l8Xy&WUvfhtm*~b}*3n8bOu+LfHniJJHM2hvzhscjZ=qNFOp6cJUU_A$8;KfPA+5xU66ZIRQK~$m6c^a24m}KTl@h9vKD$Am#q5=kN&qlL4_jr+_%iR_Q6=aZB4)2yf>TUqtZ3#h#0|#7myCJ{Do)xj6TUxyvvX;XKk^ASp3O*4$@MGr$g;k9JF#Ew0$#AwYe|AIxqaOIRfDX8#!O+G+eM+7nvh5lvv4aJC~7yDN40X%;1RK_ahanq%z4~_q>T4O>#RdU%7PrQ8?5S5S<reHRfR6#r0mjzeLxsGB7xz;YH7qQ8)&Tul7AdU0u4V{?`o_F`M+@gz0aabo^zRphMmoLD+H+v539Drxjgy7^g4@*t0Nv`b9sR-{Ega>|Foo^{Bmc~BL3@h0se+*?=^U#CT_TUcM(>sz%)x&4iXXg!)mAy`;#B&$j1h7RVj+Z22|%+5<2<vkwx@Jz=B5NIMg=NBi(<r0VC+fB!)@CItFg@1kRYI{nvcE=$j9CVN1bQuL@%6o~(dmMY7VWhq7I1&y~j2U8hkHoKFs&1#~qQpPs<fZ#HWv8>lZ;%R!J!Un{yB{l-WoUyMK!2i3D5Ne$Ld!=9B59VjYXw6Eq}qc1l4k=t3o#`0jT0^L^%;RPt<*sMR5E&ZaKjyOxAdUj{2{$!+yt!S}Ul1zLQJQJ*bNa_l_zn5}NYU4*x%uvVpS39dAa%Dn|Pf)ZWz0{(nl#EZl@2$<s-f+jqZA@6~mlH|8>89ZP;Sul0P9$qxNWt;)w3v{pH$a355AVZ@GDa+qtkW-GL2<0bpD=aU5E!S7dCrL=fXV})HzM-U((o+Ba2-ut{S|#rxtlbXAo*Vs#i-$h1Y$4*XzipuUvcfL6uW+IjAfG8Hr(|$yZV13_qi*m3dh<)F#iw}))FUZup#;inN<vp1{{B<{jXVyz<AGB=P)gofK;cQ`p_{M;ftb*k~llG^V15mk;g!s#5GWf!rd8Y%&x@bj9%~9iMvJR=Lgpv&v3eT`a`t(8AoP)i<grZ@_keke8RN^lQRv#04pjt5MrRIV424TtrB%oO09}g>{mMA$-{Tc@tH>=bkDheLPJ~fZ|v<@-N1@hv{giqYA_-7l>lUAPs*F^%o!@FcgK=^Iv)axPz3`f(1f;JbB7P1vhewd2{|^uA!#b35{#nxDQ3hoS)fe}3>*k+q_)&XMNc;dN?kBBxq6&sA_o(VRyKOjcoC%q@;IUpgUX?AAM<Z8=0WNIH~G||$R?byv)W2U*5nLdjvdge<+CeZ<xLgdTc<mT*4sh5|4thy|2d>D9sgTit}ELM0)%m+2K0^+mdKPnHDgCF5&7-<vS{N?1SgKir#7yU+4@Q@RZyhFrwi61sx-|929ni=Ouy1~HfkA(?ouD^o(Bz+x+$vJGBT9{B)EO$Xd%A7*}@je3eZ!;V+8<9Ij#ZZ3XEh`7dT2q4C?$~#$*I!4{eegL~gcYjb9F$2N}IslKi$HUi_Ey9w?E28x%p#iSAJ{$$kf`%YK$qv$?I)wDOb8rsLGy4p`G#o%<ErC&y7nNceuHkp0T0J0Fb=4FL<EET>6a(4+3^ogOwh98QBFKD{bZF>{!aa4_>nZse9X%VVduoUZQ@_i=G|(m*p(o)pZkHHo)y$8e;{S+YahjUEot`Xa0=b{kLk)i*i$GS<of^mwr*k|aL`L=lw@tZ5-^Q%bFJ413(;xA<&RCL}O3P}3wY$q~X}kOOT=R=D^Sob;4Es^y&EoR26BtJ$`e;UcddPRa!}8##1wI{Y)M2J?XsVfUkHdf%y9;CtRzv|IG9Y6)1Bz5^|9S}8{=l1681h&1K!mFJlZlwzB_`=mazAS44cHc_m^$VNWb;hHfSo?-d3a$w;@#tmI`tiMr~yPl+JQGfySRg%U}&<1KUohzb(^M|n<bK(p{MoPHDQ`ZsM*~IVQ#hN@9bidWAwyTt<UnJ))e9=@MXj2tjA~IPt63(F8)bC~n+WQPD66IhwB?WA@sTwr-Thpw@LV%1_`I^lN%zWm-Y9XuZS3lg#j7@{z$lzJ<Azx^uZ@AzWh<+j)H00WBog%{cv@PP;)6Vst2D*lB>();A>pZr8<g-gY5l~m%>dgUGT+XYZVt`<rcTKUTJ+Bg_1^nz*L-u?gaLM%(n=;pHWm8GuEr#lu&7R|N`^E%(k5hxE$w+uqz6m(_8Byh$0s@Bmt&AELGIn7sNL#~~->xKs7WN2K0fs!4#(w##A671*Hy7jn=98JolAC&qCT`rU5=(H1aMKj8st!Z@<+v;`3CP~xCWWQIfmfKWczoO}V;WDt>u>|}_As<Xq?O_|DP|-Pg)JpqiS&bnFEMou3}*Ln<mMkvPc;5Nf+JFQ8!9xyp%z6COrPl3v#AOTl<5quq)7|)I(vsO8!l8`aA4YQv@F22RDX-E@C7QP#ard9?F;o{D$AzKN~hhHM<inF&O+|8oyeMef!|jwWr@AUh7(#D3Fs!~f9So>917B)ZC>O;VBu8!-^XjvnILHOF%A~PGpV8{xJ2@AO+jDm^d@|dhMd3D>zm#Pbi^EmUE&!He_<7*NSvuqfQCX1mnblzf-HlDlqa^bnq<0Fa=`5K#GR!=|AT3a%3bXNdc<u`87gSH%Ot=ek6$>FY5xOxp~Ed4wgxXMCveR=tK~W$v+BeC2+~esx92%&7|z_I)NDyW1Vs7204q`tRJ%oLBJ<ZmkKSF13@h`>){G`JDRFNB0GGFF;;7fD2^ejSna8&!@bOnhkr)11fobwfgO#yx+Kc3Oo5Gz?V(sgby}tC&De$d}i$pSgmu^YJD4blb_aI4u>f+`eiY*Jrgq6w7jm8?Lr|kEbWO;kv91WE@wH#FH^}Lc&@#~Nl%c?OryYwB}iNwL7iJX?z%|$$~xe$u@)%v=Uu>EHQfzo>i7XHwaa|1?tyEq|74CoYc4b9q8B~;Ze0g}xF)il03dRRpVigL0GBJ3K7U?_4a$yb$kTeaI>D-bF%n1NNmO`T87EZl&%lchNMZY~QCI-@^k2mNNuc+gVJNl>nCHNk-wp@-Qy7e|}g`9a8II_W(1%&7NU<61Kcg7tZ`urKm-SxNfvB!?3c3yPwnyCJe^J;5DVithlE@?aCzIjFy1*n`S5P8qXvGHFE<e;9EruSDNs8A&E>fDN)A6nYPnNcg+<2!hCmVmicbSzGike-d$M?o~0uS@<CTc+DHTY6IZVn-4TEyVBhp1kcpgG4_c|+H!XoWdO|L-QW#fog>6QWxO#kr*C}BR~*lIvkQCgPXS9|X!AZl2Bxq=ovk))71+csBfsy-uzScIlQdKIt~Q)s#Iq|VigkSTsR{fMd0cwz-KZ`u<NS1D|5cV^^h>Ml#qj+m>ysC;OoCq&vb)#|g^d}LT3&uNP006w_?B)`UGM{o7KASm1QT_qI?+Ou4h+TOae1nfKvXvrvWYdp=Hc3%-H(nUbyosf>i{F1rX>cLkXI^EPHir7yfHZx;~A3~=1=1f6bsq!IcP1EMmaz0D24MQOJw6Wm2JP>Y|%@feE)7z1)>Fpuslh^LGI49V8#w$75q;v(UO0<K@rNJ0#r~%D12@{{Ojr~Ha=iwzTpnl0}IE7QybK~Oc-?LK1E1UVS%_jNyC74s8(?A_bSVoYbv-eVz-6Mtk_FKB}rw9QZ<SnLbvv+3+CdeR5?4m#30SsKl1&ilb$3yF4Ct$Ba3<pb`Q0OlVR>iGw31vLkaCVnbktH;0l}iz0lA(o%QkA*d`PRImAb-R4gm`#iN)2KCAQr@S&c2KIp~Fx?GKpZ(c}jtcHf!V4}^!N=+%8>%>12@)J9sC8h>p-=DdVN90AN*sR0|3Cj|nT~PcbBfr9y?p{6VQhE2ErY~p4B6#JxeDnXS7z<8GKwEfTx}k*u5HzM>LLdKKNgF2UXJktdEajD7XR${%C5d4VbS$ecm_*Faop<U5Sptu?PPD*2G0dKXSXvw1!2j1#%JF8?D+z`2BVPINL#}|Lm?<S-yY<&qik83hhc=JY787Ldoe>mMj;VRy@ud-{q(HqTMw_799i&YVyu00q9;9Zl)ool-AmR$DZ=d#PWpUKnZ%6?_dt+F6N{4$1h(y|w4NVEm3{3!nXo?x9vR9&$lEx5wB#X8SL|rcb?h%tjEr*=%32lWM2&o;7I929&Qn%eqhrS@X1K5GSsZgn_Ao6;YH0Qt-*MV`B(07~yfOLSvlUlQC1e3cp+m2-c&I*_|+)|8-NPF4_O;?iYh<|R208A(l#e<_cPUC=5nzR<O@gomboHF1XQCY3oH4Pwy?r!p@RZvgZXDseL$3=Af?~Kv4GJFgm!W;m#JvOR{NQ$*7XC?@JTg~<k23n`c4P(%p-*@Q}5GQHCUqFCiM$7*@5@OBGl(M>XtigXAIFhqzGz>pB_wQ8&SKG9?OVpjMP!q-I_Bu=C*-9xk&jTiBk4RxpjK}9e#LJBx?}1BApkk7Mm)yiEYO-#9ueH(Kc+ygXG4!*zGuTu~fAzZ!$|IeS3pQgdKm9IE^Uj~1wUAd8FfMRzxkUbpFo;3$q+CX7Zv`gjRSC};Ja7e#C~?w3p#l~Z23*xpMVtSzrWl0gt_?3=tsjvsAR|7@$T7Hz9=H}lo4cUdrgKk)6&uf|J7RVnHit*+clX?r0w)mUMHZE_qdm6OPqIS{dFlKe94O-!x=_EYYy!xv!$(x{Ll-*?ic=XgKluCbO(dZ!Ttkbni&*-WXRXt4?@R7c$sVef&duDXfnbKw*CJ2ZsE4U&yT}9jRLR`)LJui{bE{hsue;9^I^K$eH<Y2`KFYKYfMY6ZdJ)Li2y_%qT^;Q1VJuM-R}Su`6$(#<tw>Z{ooLZPyZG|ncb`+0k!X7mq_|`bUbHe@k>k3iYDu%R&n88JLB8ac5XN_D=vrSBTiVlBD)gsw4EvBUI9Ev2Rd6#|Py}3<F~;y0sQ(kBe2(ItR7k3fbZV-PRl4NeW{{TYw7~%8=kJ%sPt>2NtA4eVQ1w(tT?C0KMtCH=A;^a5C(y~)D85>@Nyo(tO3cYhjd@`<q~!A`1VRKK8#8AEz#w+#u?c8;f4`T9LrfCThO~OK-LDzg{{%-{#XOj61;)d`-VS128}&Yjd>g<l23WG>PO)dD`~`!jQcM^|pAdnXvx2sI@qT`Jo9-u>=^_zGHf{B-=GRI{Atw1_uqKZ*LrtL0cz)eR7ds|vw|%`A!y%%<zP{&>REHdgW+Vth)4&s?{vRYtmZ;b8<^4$|ArAbcpWt}fc-kM!pOFi0fGsnkC;{Zb${79-2M9bN8h44bjlxI>K+F!<%+Vl^vH5^e^7hy5^WK5f`~U?(*&=;`j%g?WGo?~h_Fh(mfFO&gFmiM-RTvlZwxzllg7uEgf$V01BK?;~6D*F(tqsqDr%5TWw4m^Pv{4SazNn2bpUWZyYXUM*F6A|Fo=hyabq6#>;A8TIvfa|xh>`GW-WsVb@0KKq%bb>QB7MZ{6p<!b$Va{nduTIPsx?z7f+pp?%faF^vd&$sRPGSwz9UAe0!XSj;t7!!kRi@Z`2NBS87TwZkmW=V(+6{elBKBU2BzREHouD^d^%W@xqO{h@=A``PtG0bcDA=saCeYk<FLT9@XWJx5=lqr8~1h3yt=2kmZhd7ONj1?pe>^42<$TV4*0_V2u_f=ba%OyLIx^f31N}a)g(&)z4FZ$@Xi~f^{WnBX-a_M(xr&%#vxTW!3_oDL<E%z8QhJJO|7P(5w<Oe!EbdVQMjk?q`;mFB0QPg0CNC$NSp(Z>XTVAkg23ZwhaX%j64Rn+PuINWP%DNCb`s?N=eBKIZAB+)d3Yg+?kPD0Yp$jZaAZgq(Yj4R1Y>MF=wCHYYOmQ?YM*c5UVE`3iBT(Mv=-yb#%kaT$)09fKHwrU?CWtw$GGRyAuCLaUR%?nPf_r4uj92OWIpUAgrpcdzPxoS*74j2tN4qpm5Ap1pLD;1^zApm$!-feF1PbkYF*?%b&4<&V8Fm@17194q>*>#~x<Jx>ThkoTw_8j`&K;dqFdpuh$HTO{DEyI%)^o>H>2!0T6CKpWBK@aUNvNi=a;C*#Z#;prxh_k$=c7{vv)DwPK{$!hLb_NUTvg9<(G+euO|axa+i}mX?n@_G`TfNcxUcaySfC5DmT6WNM<|PTO<9IaDvaf@4>@0VQA>ZxdrF()5d64iJ*1LE0OVu7pl~y&za%*@6R#cL4{^Nw=iN;sm(}Eq(p=M1YZWytv)Yb?#diq2hZ)Buj=`D2U#GE42>TV>b?z*0t8RXIZ{Lk`<c0!7z7?YCLLAcUz7yXp@4EYgnc|hE8b+rQr%vz_d#V4%L{35cTyC;k`H(>BMOb9AHKVAA@z$6=FED=*0`V2&d(&A+c(1_!0wA(>+6B7yS4!AQML5e4fSmrtlm{PPc_(gPWUU9Uu>p{Xj4Frm-%Icn~a)H<yWyosO`%9q&uRh`(J>#GFH=PoLp9PM}@BrD@Gk!Bku$M)>>PI7r&C`UnN6t3l!tgRr`gSmwz8b}0Qt7s%BbiSiUtSrYCZ;E3M?Eg<xc?xcSBHoN{S?*ZEPh-}~2V)h+@-eB)OtsFx`Fg~mBe1L|qVsZUQys=}~u4|GAq(m_Ph50uNN&h3<90|m&Z9_*tWQ;d!)D(xFIKf^{kE&WTvYffYBrFy!`SIO5`9qlBkuTRp$t>7js|c&$CaP{jgQIO$<mGV%Y{mNornDh{Pkl#%59KZHQ~b#K3Nc%T9eS?CLe3LvIV--2>83Xbi9m{eeH!^O&qIlaNd3BH&IZ8?pQ$<-iowI1ALVhBvWdf7k{t_3<wdt|P;A$I5T!YuSf76!H!sd3CUy?&KVsGy>33`?;{?8JDv_@Pu84@R_pfiF&POmD$#P_aRCOX51OV=r7<{P*n6=7jsG%#p+BLa$jI>0MP(V{p(t-Igy!<ft_+NP`9YV|(yEH-4$I{{PGQws#auMHh5FGSE`gaRfF(i;wF;Bcps7G(ojB*`Vj?+7gdXW~3Rq&s9h$SFL)}@mcEh#+Fw6?iSTV=VLV3+tO{Z=FPuk_1>BOtYpoaV}<6`I)Nt~7{ct+1>p!1`0&{_}3fw#(C28-g01j&d|xNDe`ExM^>*b6(q3Yag{kFFacY5jG2=^<Y>%O`pUvC9y@y6pt#w+h<`?z8j<Sn0}K=0))J7D@`2elsGwumx1$%nArfWQbWIFSih}i8ZB!7-3`Xh3}9c#p}+X3JX4RZTHGv%=Ph`ErKXX?a2@5%nGMya7jPPD*jD!g%*kLlQJ5`|jCy>qD{9;s2q-<6#xvjp<#=ow1k8mZ;s&5TespWOtcKPraQV!d+Pl^U8Kd;eaTv9iMwC13yH$Vc!n^43Z#pp*QZ5fikh%yA|H<tufGAXgAob+;0T|qCh7yOL(co3Xh!{Pz_M7f+se($~>-qMJt?hu|lm)H9K#1va2G^z$(Jos0PHAT6F-#Ka81}<}3Zw-GlR9W9ZH*Eb-~2>RKxht^8n<Eg2|`A)Stjs%2E`2}1DLTJ({C0H;t`mQeJxmXotQaGIoIWBXajKEsu_l0-YY38@GF8I`bn|?DRIrq_y@-rjKqw9Nusx5k-K?7qs?P;A^g(r<zz@BlD-xz!U)^rWSG*-5HP)xv&ZXz)<(5~y9Lm3WD`4}#^b50YQRv1j(RwMV^p1o#SMJNSJYRCeBm>3SmQ75l`<3^YXQ2PG^b3&88(mzg9I_#)TcnDS)_(V%d-jii#Z-WBz$1la)eAkc*q!m_ts3xrK2wCBa`9~<L}B<E1NK3jDGsxMuCvm#vcFt+<rFmHG%6ZuYeHa1&pOj{gSZjzk&EItl6D_A4ttN{j_x0N-z=puPtNsJ=%y<lYVSr*F41g&=_p7V#R%S31h}wh^JlYHVa*X;s{e4MQAWB=GxU*^LZ?`-!{W~gKAErwH#~Pcz}eVtD6z-TRqlf&*C1LuB^56`2}!5coB-h<)<IUHcVb^CLiPoP7LY{L?U6jvrS{j-)kf0K36R0-lSGBiFIQ%r942CbTCYy=Xr&@xk<L7KMvs#LrD2~S94a~L`j-~;<_5AtLwBz$O<V{CpyjO^FX3eJeO%O#i))OU9R2F&hj*raOc6s9Ilyv=Qn~sD{YmMM0N+xNP*-}5wPhz9`UDj{9b3bbG}nZ+CcHj#CzUkNf|WUk>}_`I7yk;+@b3w>Y`zYQz}qE(}CdV1iRpqqP64{d2OU3@lxcDlFBNXwek7t$m+M~@x|fINP!*nF99f*{zbX5er%dsF?DcZ+O)mG&J?7;bfb5nhyv|0>+OM=#+8ACvF&RvjA^h&iBX*8+Rt)$?O)#`p^>Gos7-3(zHwYb#EK}I$7U{pQr(aP1+1N0)3xqSH?mFrK9i1K!}NHYXM+eqHHc_6dpKp5G+eo}YUIjTmoWH6jDhI^J}ut@>c1SSW?Ai{o1n=yRBc>rzBkylc77(@GA971`UKRiN=kr-eVn=s;%qD*2naBcwn`Q+{Nf0i`mpSgu#BKLzz!M*2umEm>5Ju&%{buzSgY`hE)%nYi&uaeb->hu_1ew=Z$iPx=zf#rLe&$k6JbyHR!ud33UV(*H@)H*IzMqQ)|;S};Q7e`wzkkN!P<<k;HDjT!4nbKA_=@#wM6I04+rx9=0Cr(E5f=^G0Oczz)H3YuG+4)w|V=)Ah554k47t3GBzddEki*#s&Kmci()NIpYlb)q@$=aMCgfe`!y*9W}6Bwh5LFBC3T|g3eW_o=Vx@=sc8aX8*DgLoWc@DBY-wV3b*6}|C6B?f2+$zHz&2eEiJXs-9oknb}rTX`jDSsD@D|~ud$#_zB;Y)lIRsR`<3RhkdbPHYRA^gIvRtuF_@0=5Iivf8#ADEBk%x0Ts)-Ve#AAFoHg5!r6<zFytV-fv(ipI&q_Y#8vey=DRrf#Si(!LeBV=9e>UbZvCd8v|NX<NT`{eRc9);PLI_iRcl`~7k-3C@m;x@|akXWD7NB*%{34H0c!Yp&CD=88HarJxq0uvY@*Me(Op`o0%w3Y!xIBlOB-N49S^}+lWCDzAsuHekrw#`>>z(A9qH((G6->nv8@4i=g?#y8fvl~q-KM2wB*>a;lVgkXgBNFo9K$rAo8_XS2L|n$5ze7hF4vzRKxds)#%TNsV|H2+SRz)mw`jz;kSkiA9$~RlL6V9r5EHoI(JHArgLW8*rKiij_xoq_F#X`YZAYtoijww<h+!3MsiQ`O{uULziEe!M1O|Jdz-_q)!S>|XKW5d7rvib1+CNZ$)NU_!07s2%S~VIB9`=1yDMYQG9_u*}KJeNoriS)JrC;XU*XgvRE{sZ*qEfvmu3S9_{&WUF2HPYRz;$WaUV$tC9r5O73<?Hx1Z{aVn3KZrm`>rN_ydPdsZ^R=*6UJLz<B}exEBF029;F3z}<R~Il_XNqW1tEDp)zQW<oV3oZ?0Wo6*%Yis;JT1juFkq|v1gyi4^rk$Uw&3tz-<8kP<FEmgr%tvYWBT$Y~(lSB$*vs;<_unqwG>wbD4<P7<!HV%NIk??=^#Nh5b`2@y3&$mE-cm{fE*V$2?ishgmA%?pra@4k5el(Ympb=nnAd_WTXhsUfTq;}*sv%{0_JGMO5iMkq(*aFXLnz`VPkz427}UMpIIo8HBk)@AeVbsi;?IVd&LZd5fCf{w)O%k`%VbLjLwN+Uh3OA2&)v+havGMODDn5YUHe3TUxPu>u)$f7hgzfYq5F#NLBO$tvHrar+j~QQe2e5N-Fl_&H3Bhc)U&oVh*5$NB5T7M`<4vz;|Wv2g-j$|Dr*fyRg^|RA(@i?dHV%u!ht0alz{FC*of=GHn4WcSjLuxG60dQwc9;1KH~;ga}JJpuWPPiuRguZ$RZd2wDvT4r?>9lF5aX0_cLm1vLjGRvlC=Q+Lz(Yx8CvDm@!+9n@bHC#0gd{xFcleHSMjC*lb266)r+I1}drqxVjzaA4hz;YJ(S9;0^s1(!+Nz)ojs7$V66)pg9fv&QyiO2;WtHL-u$g(G#irq0XwIs0@rkWvR}uL#v)nM%tWPlhx808t^o`fi-w{DkL32iIgExNVQezx|o&j$OKL=PfzCVP>(6kykRH9lULgY{Cp(s^n<Z_jHGAoR45tF3(oE1k%c?d>sTF)hGdL1oT60og!6eCn@>U#Xp><*DPr*x5lX_AR(VHOVtt9b6P$VgDCrwHMdKtmpEk?v2CZ*;x2iVm+msfS>p2)Yftaq-MQ+_%C9Cm~@MDJd+xdEE5vo(#3NrDAJF06XVXVLC7NJW0n&%Q-u4A_DwX7h9Ik6M`k4yxjN^y$7cU5c?@YWo>7QmA2?=Wd9bz*Y$ekdkuIa0fLh(d@6067<MwT@)@Ix?k)S5A$w{0SqPQYpsbHWnsi!2^L)l8Ak>A$0y@b=iYu6}+2e4u1lA@FCbj^hG@XQ#fk;#Nu<md($tfF9V$;9EbMr{Y~Vi*PF<32Mh5g;7}p>148rW;MRTlB|X&O3D;h~yRg8$4^{t&Pz)qtgWFDi%PnC-M9RLbv#?p?AU7yapG1P`&Qzi0T!jSKZm$16OK%==Kq=Gj68Y~9s}S{Z)oS|ck`3fu4721nyZXm~;fFNJVK;IgC|DJUWH~5GoL3(i8VVUDLGb!Os0+=PMT<(CD1_rNQk~i={rcmSa6QZfD>MYO5;)&ol<kt8@ZU#&mBSV%V+Q#mAG2IE7UAra4j@A{G9H|HkQZm;kXb}XkZ{1d1=8lkEYc>`F}VQqHs=i}(&U=R;L(BoCS4$JDklCxC(JiGF+4w-X9a8e#Aoj3c#`rEDS4-U;}*f`Lx~n{rmV8XQj2>wppLL64C-!ahFn_f;aN%MVfBs#lpCVo?X(A_6boK3o6{SH?AM=R7WNSNp_IZy6(oDcGlGZAuBi0WjYr4X*|@~d#rARS%Imcf2x2QIbsAO&>6uaE#P}os^B%yyf}=`yK$Mfc$3|Lyw&xuoGf^ffQPG5Q!n$f!u%_+o{J=uv$+99>TZL17k^=|$K~)42#N$ry?&dv<>3mE%dmmE8nDr23T?t8Jc=c<#atIwhOvh^u5-&=*kRbBHTJ2O$qw=Bt;K~)t=-Spt(UXc-(Urz3a~omI@5lr~RApegXVb<;=q3nmm$xcPTJ;MQgkZhYlUb-gWu+T9q6Q~Nf~D=hN%>VrsGq8XQSChX@m3=Jo#tmQ{%};MFYnhsC9ts&jtH!@8LnBYdIbfdL)^AVkPRo(k|Dpy`1JOo1Ke|AV#VP$VSzg_hNcy)%YXYA5LwcYVcEkyzBAI;q#GBecTUS#CK^6dxua+^iHC(2;>p6gzI$V_M8SOJRPP^?B)8^Y9^iQ5OQKv~A&&PzRy&md#soX;>C=wFP+mArZIR?vEsoyqEouiTqIcio#{))~IUb051+}*|^sZZG8zNrh2TC8EFc1!KUk+mW#HZnQ2?)nUTEGv{qv6C1B=K=tlTgW+Kwl2cf_lc_G5>&01mI!l!yjNBYGqTLtEKnFfkWY-q(wJj(m&QtdVIqj!yed^lEX$ON4YxvH~J{>aB`3Q!4;EF4uhTwoVl>0Z{^1yoq|+LDTGOkKj`t5&%d_7>AvOs4mSTGO0Z6l+=Jiou#U`~*aTmO>*knA-{_F-<K#l5Mj3F(EG6N|B2f*2nX1SX?jU}72Nd2_)3Q$$G}DLOd=rygV-Dtd5uaDt;Z8W?!p_gtFFOp_O-XV$Y&kNk&p@hrI(Lzsu0(s`4|x0>W~6Mj=K%Suq!8Gz7o>!6Z+T&`?9CUTHZb&DqzH~I1f=svN=XR%>}_7%xbDjpxF4P9{<(QqZ@7+!+0T*i=3&kIzS5yzgC+G++SStQs99w_YZ$9Dxc_&H`?p<hy^Uk2HaIKs(?P4JQv@0&P*Aqqg-<8iXqj1<A}LYxtastY^!y-xh!r?23?`L>AFVJC8&s_{AU?KD=}aX2h&S3z=CjwKj>OtnWVZlq*_0aY4ndK_R?r4?6M^Jlcu@PhuZ|~jdIhA$$4aA2wAR_MpU*ohoenI*(A(rzn7W-N)t$ivknPPogvB3dnnL=Vc*nV+6Ppn(<+_d_Lq*83zVs1YX1ZxSZdyNG)z7^nJmS^5bURy!jH9ox<Z^UES<*IXa_@}`Q;>@pT!-x)WZ?fu4G}0Xe4C+9too09uxgf`aXJiAT7k%d90Z^9?hf6JIh;RZX@~Wd*&6;lyY`Il%W^^1o^q-@W&=4~TQswDNfhL*y2)`CZ!b05-slw?Us1Nm)8{l@_4KH78~^l+MsjZrHH=fQ`~h6xALj}`EJhgli0#5ULzxn7Ag%;y-&+>x+Zop8C}tR_R=*PEBCtdj*WMsNNbb-9GUM%pT`q!hDAah9xz<LT1r=Rs%`Mq0HU&vsl)I){O<dh_K~lxE$PgSH6MfF2Zh9Xh)XV&EO|FS-CjlmiJ3F98>Z^+08yP26^g>gS9aDaAF(xsaGH$nh&g@jso%+eXQ-Ip@pE4iA0XR~zcE?j49emss)F4av`6xs0Iq7H_+MJ2ePRe^e4;BBW(V&*i2uGI{<*wu#Mcr!*<VayOb(YT1br~hMe_7y7vPGU1;!j#5q(`C|M>G(74HYaKDy+OOv|2U(9%vBF@`j2Frv!HZJeId`8u&~Zkfg*f9+TW4b%`6C7Zd9-aVBcZo=GMcp>|WcaNTu<YxF}~CX%NoLo+Uu9W8)H>1CxJfxCjpvo}8XrLDi7G~Xna4%>{d9i3owetOx8ybjb+JM?*DLu=<71nhIvc-ga3R+zk|6gpRIN7T5tYr^jwN`wi}(E(rH^yM<KE$~J^bA;8|w)@wW1cL2yayOs;wlqxuB1c_1_ubru6i}>25nlE8G+GydoAG$9(7T{wXaqm(8ZP}Col86(tY-pE;bRI(g8OtCb@1ApuOtJ!4_8MG{E<|)dwvP%lrJd!BcP@1-t=1=k}PG?O3wa>?USU*X&@Oq(1UjPj#8m}Jt|07RFRpZ{jGpxV0`H%Zj~xzW?m)EdR~o#PDPHYPoYtS-I49*zwAC{?ka#2n>tK*z9!NrdE$L*#%X4p-Bi37C>Sky7d65{KsIyhJ~19qv2(m_cmPDp)$3@z6&qoSrn!~>yOQEyA9A3km74-8O3I3+O-Tg1W^CkoDq|_bv-rf|#HU>OH{j#EN%aCcoXQA%@R#Y*!FS?UE|DtJ`DX|B2qgn;)rVXFl;?0vT$~s~rORxC$DK<!4<@6404{!Y=Rd&3N9N`1;f7fAp8U`zY4V$<IF51K)GGUlXyEqxj-H<IO;`8q(lWl*fz0E?lu`-#enCwIj@b2>`aT@U6;NFvEReZD`crd5O=Tq>RPjP~x@jLDU6fdZBPFn29t)s`V=)L9(7-G|An`NUFBFSh2?>y$Hgi{o&=Ww|0AWWA3!r-A%Le46!&WvFE#(lj*{#n=p)(4i^F-2CZ>jx@RckoKrkCnK<QQAJceE&~-3?QjGO!a%kqpZapJ%;l-+3#Yq9`u0=_2sDq|d3~&7J89r^_yirBk3r0sJR0ORab(tiJc;lah%Oh`mQrsbk&~h-4mq2vu&x|JU=?kWB-I46OPEf3V$V@-ip^)w$ChCz4G0>^pQjLp#$}l!az?rJav_Zpn@Agyc%W9~6vM2H_0~Xi<~clOKuwn$bfI5Bt1vAhdBK6Dp0vsLf=YWV7kHY)gXQ5YQkQw#(~qVj>#Ou^0C)fh&Mhsi2ji(s3BwJjcghrE~!yN)+4i1Qo24lG@8@O7QLzVX1;OKoeF3s|lM4uzn=3>r73_1;~OI*aKs6{&3mg?rkGD1VFe?zI}!Sx0ecQ8!Y050nw%bJ4`J&BM1=T=P=B5Ma6c(rDQ8r_RC84>vrD8h_pq23312KzXa~)i(^5D#19C==tm|B>bmQoqK%f+f)7?|nA9|r|4|baH>f(5x2Olm3QJv$R57y0>_F<(_$O~=*%f$3zn0RnVn!jdzD&5o6<f|wV5^-><zaF4OHRF?2p^K<9h||`zvPgf_~*s22+~pvpWg@RoN;y4NN<|wB$e+Xr1oCFf<5_thW;uEQh`>@0j%da=@s{a=0>gr;bDVV?<6?j{C74maVc$i7oA?pN8oylK#bU8K%46I_Ewe17Rgy82%^%}1+bA|(eGdH^mi8dVHGa;NFXja@R~1P>mA2ouvPpA<<V27%ndrV7evFp4xu%4f23l^a7QR{?f702ufTX)+5hg%W-w0zY($pnhZ6<pXPs}t?A337HLt4B1(S}6mCW<MWK6uwZjKjYmdF8dZccN7a*DUREzHPHl9ac*(~1~*aqV12f>+YT%(PQ%YNepWZHk{(PH^N-W@GNOB=u>t$I+t9`1&KV9LeMWUtfgI{qgmFZ3+j+_tpk&E{TQh@EwJetTAZ?_!pk_Rhcu=fAqPk3xxmZH3=j_iZaor7%u#@@nDc4;(!BNDt2oWQWHNZI{|<t94P6F7E&<3VuHWQejSUO<1COpX%lUG6Z7mEc^?BSbYE6lx*{CKd=_X>g+Gmm0Dpha87@{|619H{RzUL?$QkhQ_Rd8{0QQGF!Q`q)=E{Lqi|wx6ES(B1JtCD@GUcC!|5TDi5F}I;5&|IANFki((}A7t@`!16tdt_VDzQ|$jRiQ$f$=FjM7sAFWQoenz*-XAqTU0p%3*K?ffWSq&X4Qr*x)5D<*H{PSzbn$i0cIJ@$htg^K`)5xg#zz#>0W6NH1?gA{p|Xux;MQ4yh*3Ro9Sj+N)>K!BHrJO%_rG=Q*U}G)fTV(QpNZgb2;ql45hwV`F^h7-EfCXdpMBA&^A{x-_%qXDlj_h*s`*y}5=^gKq~|yu6JC+3U_V5<ij?I)WpS2>p$q8kZ{HmW0r}2{IHh3BG>)Q%7Sh!#je&UMC1xTR}hsLLpFc9I_l0<UsCoy9C<1in?3o$9AOj*wo<D6hRS}JDUtc9Cl&{1ezZ|`mp3Aa`}dabeJG`r9==ASVm38xY%Lc8M@>pMJh+s(Ow4<KV**HA_|~6%TQVr3KC#G>82@RKdAH3$2*gmCJwfaA3g*HbOd&12;Tcv)|?h^BggDKbf<w{SeO*7vW#)<`A#3vsM{X?Uo?Xca8FYi%XCRC6&N~J_1b=<xy;VLMSJO)+Y5tLk%po~NGtVaPH<|a4q>D3ech31v$!T82#o|}&Yp1~pZqYDo4s3k*1b(FR2}Hl;YD?TI24;u-ytq9Y{bjj|9bQFxo*8e5BXF9aw1SLNlVUT%Ew&=iX~gYF2Ax;<m+MtgHRjPtYiK>u9c2euln?gl?or>CPq)o`K^>5-VskS`Q+!`eBefX$_<^(K~1dG@<zG*TS=<Po8vP=6m@3VjYyU#WIE9qDKA^6te*PG6Xa!TCbh4S?rh^3fUybiYb9%%ZOU8ZzmgPZw)g@-Y$xkpQ|K!K5K7afU8MkAmI%O@s4%a~h>l;fXR*(V2^reI1qi`B-F8M<za-n{<QRrhLl}E%MD>R@mg9aCE9*kD&cws)bA$xjOj+i3qNBU;>{7d%ZL13v*CuL<`F5JKMW|3$>Mj7{8b@B`y8LK#MScNvDGHurGaECu?@~xAX-KEjG6&dmkpu~~;=T{b+?8`htFdcBQvKb?QZ2ok6;nQ06zE5VCV<)EC(`tHbb8P+1%1(AhAhMeZ!w_W$6q&lZn%<87cz39O8$wd8XaU|&Tn?O*#c00w=;@f_K1nKnI-7gw7P&Spx8IQ0J4cJL!C`Py3+rKJ*teNxAAN?1b)KHp7e6OWR7ZSxQ2nKyk6>eXowE<B~kka@Ncem0eNW&6&d+_m%jY@O$Jwct-eJ|p-Xnh8T7A}g%lnNcSun^HL$4xp*zwVTPoF2?FS%^AH_EZwAO+lAomL!1Q+QnUV<$jDt6wWsht0IC=9|@=08CLbP&f=!<B}vVP!WS;$MEk0h&{T@A~t!+U%5xbX0Z-YmgF?)<vF0{j1P4o$>J-ne_ks!(|KQw_>vp<-uIq1#X3CAd4We=J{nQ+AHW_p`PfhbQH+B4#B;4J86o!YfYA4Z$V$@+-0d8me@goy61%l@;C$}W=L$F2Iqus_-asCB&=JkG{K#fw`Brql&ev&=ehlCsgJAXLcU6yfGq%UinE+Za=`^&)7)~!(^tu8k_dTdl*{%=qZ`Cq^XgVZ$_<08k{lYeMUQ?qqR;>&{Mg6)M_*+5Izsma?3kz*m4{W%Ld99oPSs|D)vLq%C75PqMOs)~U{-A|Csz64fN`u*X1unk)LhC?Y1h$Br^aANsG?|)!%x<ldbb2EL)5~9m@upJv1O<N06&BEyt_x*_Q?1=#c?Vl>53Jfk67Y1WfV*>$kCSO+a<tCuhLOdiH(3ko_kKorRDaY2Q_-nBso4=LC1mLg52<6>pv&~*djZ=Z$zbwaF`-J^oPb^yPNWru1{Z51!o|mL|6a~kovIV_zK!tF>jMG8z~xPHLKDh%AZOZfVg*=!y$sPM{255PGB;}LjR<Fhf_ggj-Z6MDeWd*Iugy5?|r^;zDXujw-QQxbi9*CnQg&60Ok$X-eRcoUH3N#mYr|yqeRX(@OyRSB8w*~{uRyFlxncQX3r!WA4_nsTx*hym*UapicK=;daLQw4!oewmoM@421>jy$|J_w%2L_{9dg@d@tm#c17rl{g&)25SaK1pv%kX!2%dIhL(m#co4y2~*-DPRaE~sUB_v==D5vF1uEMlk3pm`e0VKbI3-N4LCn4scIG_*n2P`t0n0KNm4)b)^zJ>Y@ku(^~LQjGNSvlDPLbXy8JCx$an|Mz$bT3`|2@({{mZAxR&yw9ruSeZN4B*Esj2ScG>&tFJ<Hx=0p$~?M5SV5>Id;MH?eqMHu)tYU8kNH|@qropKqG^|EUYezxPU?FlDi4}A-R3@_nu?m>1yic>qR)Tlvp4zLX|~t8=DK?l&=BF3I6l&hvsh_W2qq3?^8=A03@S<|8qXDw&b3)5%n&u47MTU4J17T>+lb~#X%`#iwP4eb67||lSap3j@R-P|0pt^7VP8{s2Ut5>3<>l5p3K*R906@ob|B!1zA;eqey?YJZj>w6xLdii5<V5lA)^*skaroP=LsGEVjp^|HWyX!f(v@JVVdd1<+n_A-vpb0)k%5lzSS?dw@Z7z_BT443YqKboGGAMnPr!6mT1}@O5p)ui=XDS*AsIT0X5&B>FQEqdS+vnWWuw8ERs6okki)Pa82V7Ff)Px^~`ztz|SBbgIP*OY%w(#9lL+CS_48D;IinnnMu;I40avg8+UAl@-n$kw}_7oVD6s6hi41Sqf#UHRlK8-QI{rGwv-AUO?6&vrGOievVBaa?fap+vf5yBK@JxhnW11iN&T_FYVe-bd5G^8_P*dGBVQy2T&mhVz26+*Kr`LN7;pEA1v3(3qps^PYsrYg$f;41GaSr->uC<;{nh06zgIYl6Q(1f`uKK$0pUY8?k~oBUD?=m_-7;mbY%6=!8G}QMhEDL#Zw2gF7H#6O+(RYsExQ)_np|+sTFrM1JQ!z8s)dUdEadGnt$%T$|uocbA+YEFeTEHa&@D)ELP{wSC(pVfRGHMlPu=qY(Sd&x4!G-zs_4jb3d1^XjKnm_zMI5K13hv~iG{ntnb;MLq-20$pwdIvW_@M!>~sd!goA@`W;qq=qa0hF@9x>vI_)oY2r)(hwC58?b{|uCfuX$r+eiN_-jT$gB@6UcA@&d^E_KavqcWS^MObK~4@r7O9~>*L-&+?9E&6U(3V=P3K2)Xit4%XzHE*JD5jt8yb{eX6n!XKtT#QCqzZU`%Da}3iKb|$@R4HZ4jDPY%s=>jkaQkU?<!{w7W)CG)GNm1>H2O0N9U=vr`I4A~PYIM;*Jf;5r~+RBm}#eDq*bpYvf14U<G{7MLsppGq@$Q6LZ0&^ADNA#Kw*s^lP7RzcY_HGp)I(K;xw+fG}$TnLA*R+GVUdzLbm3)5l{jeuZLNR`&vH?_l?Xo`v_4k~0Bqf{vm#ryUxfh%t>=|Rn}^U3fu`(+#A4F9@z1#jR^f^hF*K!SG$91X%BXQLp<4!`B7b&PD&LEn_i`x^zVzeL_=b8H&>MV@@d8F4+ut)s?mL_oNb&%n*4<$16wbr5oH#)hQ?kp)@{acW&WP~m8Qt3B6+Gney|x;QUT9$i$Wu}WgAkTTomK=z5R&Nd?HX>7E>zJ;ru3VfkWA<-v`7v7=ap?oLc3Fei+y9Hhwt{+*1K@7hhzH^3j(9;Gy^3>NmC6eS5hL2jIO=;vO1gFW5f*)k{h{_u0%dRDbb{&MzsumUAbP2S7ObMF2dLSo!hRb~ru#{Rw5F^iJe8gGv^-nYK+w|8#&(55rIVT3N-wV_t>LIyV`q?2Sal@Ze4VWZSMHoT3lhw3BodDJdosdu!gJFaQYwX1vIMdonKcSIxu10Vw=to?3x)UK|J6qooVo-?{i7u8d+{w~4kj^Tax?dA&FGM{E`}PEmd_{(KV*mAM_Rnanip=%MnOVhMOCMM@Pg@KmN76C<_rgAs%&%HwnWG1&cBzs(SU9gb12GX5)*_F4go1V^Edg%pyafh2H1|(*>>Bj&N{<~WI1aZ5aa||s9ig`Y8D{HEn3X{B)MO1ruwWq`a+wnT2A!O{M;11q<-qVEeF35J?o6V0d0fzYLP%_VJEujguH9*&SFVn@`W4w_>qD^bI~sktSHNhpV>0Bt(Tc(;n&axL<o2c(O0{vF`CZ$=fsh>f|M%w%<<sk}%LXpLk0(KtD&KuYJ7t=G%nC?gZQ6bsHv(Ds2lInx1Az0J1OiAad2ws|(1(yK{WTadn}k)rVZ1Z(lX-~pPGJOX5}I!OCc>~$oFMgtje(0W3tL#Bg9EdPw1G${QQoPxO>2r%sHzUdvuI-P;e2iQi>U%9jK>TBDukpm&VnN}=`S795oqhE2t3aNWGfQecOsh)t+HgBckKg3H`JJB24p198*QA|JQZfU6Wl|{qbFNQ0c(0tIQvB88hhi|zXy7d?;*x3bvB+%25>~nYVL|<atGXbC@MYhWezZ*C}5c#oD2LSV+lw9L~pmVcoJ!x2V#&@$_QyZ9a(c^Qiv`|;+Z47y%;G2_vMo>I7*}satQZT6EhQ-z6bT3IH=9LZ%(?kYuy3kwe*uBu?j&E*P)<?%SK*{_9S^7Y6()!tCX1m83{nQ5P&L;opPYsZP(3Ud}~Lb_3Rp0;+9j0W)Wsen|M6=@X=z?7}EaHe}Xf14o-u_c;*>$cosAR@lb({S1okf+M97KMa4Z;LGYZ#Q^23$H>g%_KyGC#9*K4OyTu#&abRLNzwIbAWWn8Hy=(h<_`^=H!T`Nt?I532g<U9ISVN|;RD|&&gNNbQyGRXx+k|68F)z&4Bn*$)G*W6`3H?gJ@PJ{&3nqN?J3z>DG+fD?HGo!nzY)ZAk_G}+fE+>PJ~r>hTzvtUc@Px2N(;B?OFQooE72_|6l;QT4t9EZTjm!95z~^tQxpUZ=pGVmdA{5V)8?_LmI<a+k=;11;!88D?Y*z>Vqn`bN5Fe!#oT%JQ{tOjgd|`K6ub?c1BPCc<sa$#mmtJwDo(!1kW{f@_FH#BkA>57I2@xAzXy=tUO#Vkx8tCl4gM=l0znRx{PkW)Itzy@qXKF6G};_BqvMyWA{59!!!Yz)$Xn&MT*HgU!kn&wsMs@8-kVCLF%$sy;Sd0;rBy=SV)<U;Psjr=Jv5xWM?p$)GN@82od`2TuR_zlZAypSAS^>&H$9ZOYK5K!7u%`0CZilDH(mXaIA32G$jQ!3gVWF|L;i-+Gbk@=fxo<klR|&?B<OdRSiq48bZ=8Ua}%ocA!`%D83e+9dTU`w5QDkw)-lqx!G(Nn@M7W%jT{p)m{}WcH@~e%JL1xLu4VE-d00-YURNdz6sc7V>7ywQ2UCZ6^*@~P3s{|*I*kc<a`<j_&X&Fm2||Y+@$r3)?TXM?@#)_i+W`Fd0%73ngOj@~`=!0>@C|4D6b0Aoq1HbEPqfYi`EHOQ9EZ^tMV&5l3Cs`5heC(5X<*4bk?t}pt*+?iBoRX~F#}Nk8yTuQ%Yj(p+o@+sO_d~vpxMt;;xdA@+=>2OfRUDc6DQ}>=APjWKKh;dkT$2Hn%w6Z5YTFR;G={nkF-WYX^6;Eq`{s0IOXl>QkDY_2-n@Wo3ASgOA;*nPyqC8la}UBstEp@0XR5TJuAE^k{NGC0~&H&W`D9aCO$k+i^(HLAQ0uK*1!4fJ=wcQm_DL%c<ivmsaBfV4i7cFe0X9{geF&Rv>hoG9ym}3Wxv}N$L*iRr`^mC$3rh-N8}&jMDWFDl`PqC9bO4m_KT)a4wh}wWRlLDG@yP@m~c;&BR$SR=+pW&?yxqU7z=@usj}qGCen$s#kLU~Lh<#(wo;CAH;=m&V^Tv=5_)Ni3mWaj)`pCQ$N|J~+iq2sQ%w@`qu=ganPtFVTD%@FJc;>(|9BFE)O7~RD3(SEIS4K)Y?4sA65)M~Eg-XFi1R-ULl1^Z_bU|Y(-@BTIC-kK2x$0=&gs5G?VNlf-nkWsd*BWU<Brwq^vVAPyF;luaRJHgaq+-2D}=x`xT&ywh=<8nq3&o4(BB<?)%>$zV4dOQFqjLu!UWlhQwO+`|D9iWC#IFnVJ?^`djq<-Q%vYy>H@6XM(4fw>B8~r;t+dXNWbNsPJzU0ai413RVdtKX}KgjztWr<SE-gMS%`|0+m352ts<;r@K|nAwTORbWTbiHi#^)&cpN8`_}-vE&qm(@g6As&gvuP@Yl8>?yrH(cCe7SEu9kvek3|v^J@x2|RyBUIX;zMdc~4zeC3Qo~AvsrI9{wS$Age^UCNU81P6S$u7Hs&Fo$z><3fF>5_pF32@>~H`$#r{rqRhk+L^)6Cx>ph%K%gV;C|CUHtE}KsOJ}f!VPd-BkH`bJIdjtvBN;C-l|67^NfGKwJ1y@=)wh(nrji$LB(1NyOjC9X5K<3g0Xh=u*BM_Jfk6(kHkuIsm#6M3vAdbZ6attu7f8*#pkfN7qG|feA3=xj5$4#@VIVE^PTOxWo#F0{bLHarMrtpvCODL(z!UQzIZt7|ObHR6=pe(rlAMhVwK;XNDqA8!&b+@wj~rXdJ-2<TY(@P_=7`9>du^My!e9Xc0@sg|=3sWt|1*waUj$#mpXdWkRDm2Xuojjp?WB?v_8j-wMv}2ZA68Q1Zr6?iJW~t8u#^UG;0QW0PkndrszT~Sv=zXq*DhZ7sJY-;{U+<R5lovMn=?X#+1MRzDIRz$8=+WRN@3)zDj`mbO*_q?Ok(OmaT1t#p_9&%DnP*;&Z%N>b2xjPTx?W=8+ElWX*rDsr#~ALF3i|{qMm*Iu@REA9QE}<jA#ujlVpn4GOZt_?%!yH`#M6CMfT?5I_`nT$2_laVgA)kQ+@;Z!?sJblCr4HtH@~xStX?2Mi+MPKZ_*Ak;vXahtLm~FnS6GrH>Cr3DX^5g7OjaCUm{0-1+h=UfNQ&$S<_$e=7~<v<f{mXv;a$kvWTCHB-bMWniUE7GTlJVOPzk<Ulu63LR~EBck|$(<%t*6g%XQJ}#vx*Mp|FQ-cg07y6TsB&6F%Z#q;4P)zf)&~A52eLAG%CK#1MkPwp4Oo{+ghTkO~wDB7PywbMC^8E<|3qk*6{$>g8p#v9`>qc+1uhe$)5LWhZgMqfmTh^cYK(kX|bvZ;#lwPna3uUr8nEmR|@49TVD^o|~0j;-I2$g}yoz7r@E*L3}wdc_Vs7QClG6#fhWr^@JrPvNlF`y!A_Hc0zm&K*)jdZd_W_>A3KFJ3L0oN1*P4r?dL1yZO2NF31l10i}oTQ0(<wEopvLu96Gm6mf_4WRAw4)S}i_3#aiviC$Y907<bp)*>L7whuWbOu*a|#AF;M5}g5+Mjxmp(E870L-K!~>H;@_B3&+aMLg))rVlL)WY>A%}OUB$Kcb15pFV2_0xO+Ojf&q-i-1fTD&3LuhNjyRBh01istK1L0m{#a!Aeb1^DyMTI~_3iG>-{vy;N%xj$tZ!nDFIB~%#y3WUZ&Cx!|-ReSDf+Knpo31$rjD)xYS*|O2K!0sUSaS=Hnuy*;>5l6uT%(;~S~FMEp>uoPqh+*^CM1#9s=0EFm1RQ&w>+!Ip;4F9I$RNUdl6%*D!5GNkIp7C_bdN4Oyi7swan;!cVyauV+;T`>faflw%f1_DB=2E)E(`rK`s9$p(M!*cFl%;FCFN@#SGcNJAq+$;$qQDUSsNd=GF5ckF4^Ef)2ti7(5M@V?s_cL>q|8mhF;02x4$?b1lSrg?ujgUe(`y(%Sz54Hn=V0E%R3#b|lrkq`?2GzXMf<^RmF$y@b+0HQY6YT<gnY(?rT`G*hu5BjxIoqWipdUx)KHt+a_GifM2&1WXDGQ}Fw0h6sl03Lz73Egy-vMOtHnHrDyyA@F8!P&(z!;iK(qFOm#;&Mi`HU&5(TFPXGTH=T7X&CXPd!O4>sw@7XQdHt#tAeUmBdVbmkgE&ffEE;}n`g&%{T%g&g89(7%?7aoba}ZKhu!_6b*)q#X7M^R=E}5-M@>`t6p+^But-qIsrpQ16wgC#@1Ax+Ncv!epk2x<cK+3D6ZJCR7&^3}YcL$WZJ8Bcqu!Bet(t};D~c3Oi+pJ-xj`{GtL@>d_8B8T#FDi{0EZwJ_kyGv297n3;IovWlD$HCK4dDSK>^@JG!al_1nmXj=HS`ym0ZY0QG|hSBjfc{5cavl@MslhE@yEx(t=YS^z2jY1s?TgK~=p2;OKgPH<hwRfPM&B7?VLK)($x7dy~GyPEE&IF*ZL7=D`mrzX^4fQ?!@FBLpR$0OuS0<}=w9J}iM;%8mr&LLcBAasni<){dt0&j%nGv}Pew7>HG~4YMNR%eOiz_yW9_eQ>BB?AeGApKlYXv)({9qOr8Mz)3y(F&`sYFH}nyx7D#iYDGl|U_wq(PXD|V?)T>aA{yhGznx#PFujvwL>$!sfJAE_6Jng4p&HTvACg2m8;@*V|FGjBm9oM#pM}6oIE75g+o-SuyW$JbhZ3tc@}bu%ls0S@U#9)m@EChKsL1vgi&8eLO;K<T1yP>R+87triaXI}Djwo}OEtW-Yy|Nu<8NJHP}j)Gpk8fEPKypUW^c*h@Hj@s9t}|OW6+pCQ`06`%plF<C)Qmg{*Wn~>PU|}0ZCrC3uP!71T|vjva4Q^-L83(Lf-=LHjGY##VOiDx?QmFurGehi2U@dZozI&5?d+p626I6<-BzJ*XxWy1zD{YRj#my000F3bhS<;DFNJUpq_^s0~-NHVo7WjG&ENdAs^i44snv%man#HZ;6goSEy4;+fQLa3rwE4m!TVv-}nS#@+_;kc+-F_w*6<$#hnVU#}`4)=E%RWj>l$EZc&IeRCzgV%Ia&6_7ItPxSN4=17S=DNm*f2kYM`v6D9@uvaSJ`);Tuav!Tvba_6IfR%dXjQx*<OGtP~5kx}|ZlLPcr{^FhUpnyX5!2jsm!23%w4H;|cHA-KgAH?bZoSzn~ILj|S`EOE=2I-pwKhu2Vb&LpFS0UyJAj6U}=Bo-KB?b`ErUMJ)zZ&8_XV1p1i)}hfdJW7qD|{x3mqEoQtLl4X#l0#(d1Ft4))Wn~9Rd4m&ezH=tHo0L<5u6m4sGDE$n?UOomZBPS;3uZ-=v0vKKnOilmh3*ae&8=Bo1jRHavS}K#qON^JFX%uDu1KVj}`-e5Sp^JJNblk=I06+)W-GOB_29-7!*NG6T>tVVOlpvQGmZ=`Zn!Pk5@T22tw<TH}m;My#}6U;4=LhqEMW$2Hv<EB$WHJt|)4OiwB~_KmxWhBHbC>osarXx^&tXG{IZn1iua=?Pw`1Y%8@6Oy^mX=6%0WIn%-QwKH_yI^JXqd2qz+Mev;=F}p*WulITtL3o;ECv`%ouHtUcom^&w=lY+xZ6kbWXJ<EjGP7b{nILhmUh5I|2bhd!2y{Nb(`FwTq;ppi2Rz_sN8l)7@CRxF1}4nxR7=A>Wx>*q+Lp7b#mY@zWXF0`q~kQxJvso87di`fM6`sNT{-Wj3~ZT%oyxUN+<D{AQbnxhtB{DOr^MR8^qjuIy%$|RgT+4Cg`$rYUgc;z!(^p2Anej`oA0@IUs9D9RLgv5DY+o?N6zJI`mHuB8)i0qE~*_5A}U-Kut?)=9XWTQl^wriu`h?z5Q8{8UUy(FaZz(2m;{&Qmi;sxhxS=<$xB5&$Hk_fdPWX2=J_o7#BdzmDSx~k${lavaqnQs4A)oC^Z_Dn4l<8K@6({L2Ok?hG?S)4-$g7T$Ak9v?v-B33Ve6(Y3-t;jpSwiK}&1pbL)UAy;b;3Q1DN=XpF22XBmyM+M_}y-bhqySsJILc=q~0~|!FJ$1zRh!pMhC$OML2rcoAoC#VGPPQWu-k6bCbubBn4gTsQJ{F#iCC1HFRk<1~SA3utCCAgpda#ieBmpw6e6q^Og@(AYYDCSGsmaq~34?J+mX2kDBz2&*78Hq4RSk`WhDc+1I6C@pG_*Nr4J1Y?RK-p%hE6^hO?7#A-#8&oU>u1GN?@Y^0-V**x2-R4TZMcI+k-&%SKmLE?6WU-gkL*dA7z$z!Pee3CDG^4zNs&S%g#=nM^MY%+^<t^{@C@h#;__yVU8B>x!+pKG*3?A_AP9>prgDuEeZtk^g(vNj^Dr4%r??y9fK-)g9u~y;j{Lw%<1aWY;i<xgxfP@n$|)7C8@!B&($#BwDKjl26coPfFl0}+aTkGfsBuff7FY-eu{ERvf52i{@NkypMAg7Y4XP%A-xF6FUpeRXIAGA2R!%fvYJu2x%j%f?_j>wPj#6o1mYqJo!K%hNO#hGJonsBmkGl0Ks+E`v+2P|5ugYaf0WZ_s4n98vFpDl&8zKlpZW3h*x!5S<<F%%_SGI4=&Naak20*lRw7d3_+8!iLw}W={-(L<ah6O)w2Oh6SgYAQWwLilO!N$qkbu0b-Es$={Wn);Qr_MCh+=}Q$%&MclMwnTh0Ur9*N-V9<0Ynq^FU%Fhhwp5aLAnJalYOnkOCL}gUt^UthJmRY%d3(1=jLsQ~OD>u;^dEfgG64Lt>lwNVlS02+w+!=U#iy>B`2GeU^G79Qsx%IzX(oUFO=<T@sXN^+O9X7ish-`ANuVN&PSh;z=30<|C<TB)u$qaP$!oIc4$JV}%#LTrLvMa@^;Bb9O!shob<|UI-y>C+b>^?A!Hq)bi$A{E?M7)5%|w5f?}*BMneiL_`Gi*eR32L<tUYRnt}1`{p~eD)p&QIOy}(vJ#=;+|){Y%&<tX<o9~pmQnR3wSTbV>8o#IWEK=BlCzKsNd}97E`uqhgglW0RuL^j7Yr5#35k}duB>XS&91RlmdZCk)W#BF{l!1{An8J1q^-pW4`^CSI6WFU8yy{|F#A2p;X`*%bENz3K@3%VybDi3GNP;y-il@}x9y06#6$rDk<arisH%7$2M97AE-M292^k@Xuj!hYm?9z#ByAo`Lrt1|AQBZ5lGG(3d^VT?Rzl1oc@tBq@LD_%MQn{?(#=GXn<Yt0O2~*z?icdErV5dPM8zug2+!ZPoc}gmUo&fNr$U|hVSe23H+O9i&?f!%Z3_mNNE!_ch)e*L-K#pd?s<dX<9+&*w?pTx9+^Oz^D=#w?be}4_q}&)sk7H4lz!S%db>X}NP-UCS_@`!WjN?bHRasSU#`qHdt=R9?YZ~515cAwQPCjGuUL&+88|U61)M$M{(_z``{lAzx;cOUyS&~j<@09#&?l<UsGyOZFDW2tIc)6l3HKcop-AYAE!A^sRgsg)atr~AzA<n!Fmx3Cwonprk;uL=^RG@pUiM4U{%Xt`A>B;7fualPEsMK$Bk88H#NDKBn(8{7b$4TJwyM&-|Ao!1lk*N_?jP@|)R1|C?x)4eL8$rak>%m^PC*fEORx7iO;_y+1ww9L-U)wmiscNm6J;_|^MgPNMH4Rcgpa3&$}ft5_*ptpRhH<r1)IXgEv?>7eo5W>U(g{AGBeJ!Hm46M?=_6pD`nd22(wL<Db#FLh-HQh#8Jvm*L7u33t_}T7^2jAO^T!mqTS<mU+!M_IN7yjZRQ}8zF8?c0F`(%9^{>OPhi7-84`(7oc}?nHlZSu=N!Ik@55(z?fNyBp|Glef&mb34fWR^wzB6!cln@G4ZZuoftt^OL4tf>OcF#65;QuCBc_q2DnnZ?G{k6mc$i=<#<)=7PGs`B)Rd6iP-!*H21g;rg$B%0cyM8OU^cnQNIsa&lxtb4RaqcuwbGjy7>~Or@n`f-xz>Z_-~}<$&C{?DC*&p{iyRR2P{*2Dlp4(;Fti@cAO~!$URXMv*I0x~qomn94P!k}+m<jDmJNhCAS-A>f~u;VQLr8i#*-Ph<6u`YVvL<mCzW9_QZX>A>7zN~gwA`=2L@6Ho7zB&7y=ly*GL`!shDW(d0-LhvIWJU$|c9v5<B@Zx<ig>p&>O30Ioo=Xm~&&q1d3&EQpayYADV_rVHRbil(60Y%H4xxw;bmYu&ub{f?<i&4j9}r3SA=yPs-XO43T{c9=@b?MqE~oxPodQS5M%T3rgNI(JIhW!M&G?`C;7W9amuh*;SqL7#8xDc70*^TWqhA?&tMeO8?s72e7&Wo0&5BA_zqyPthq-c>l|Bw@8OZ~N<Rk6_<Q2>krcoNMe^RQv_g258_}jhe8+42G)js9^}cI3dOb4nzu|D9^T^>4E|bcoGS5ow7c4?#$0#2OgYv;d2k4_E+&<a8w%<6k??{OePIc3R4zF9L3*`yCV{pOsKZbu%9|^?XP{)M=y{=l_kQ#RLi#e>BGhta`SzU>APzT0`q!-Do7OeRpASmz^HV$8OGay9<x9IARZLT<k4_27Ksv3+kK<~N!5#x<-<rNCQfk?q6QKK3JeT@073u&1OQZaxdLYK!?ZZX3l0dYb~wNcuVqrM^$j=jsQ{jyZ-r6}&C^}=-{R%)2)G|)H77;M|2*Ayvg1TEem+|p5bZA*h$_gIn(kLtQXEzEj`@NyE2Wyb?sC6ikE}B$8U>mVc_H{LY$?$?V{Z6XSUIz)O~-(Po#cE?caPVrm$)m4R=-eY)Eq}Nfv9b6m#L=!wWa^+NPWZ6S|2`@y<FQ`8V(co+3^Pd_&P(g=q}BEv@L^iIwa+J<^qPvJj>WoBp56}_-L))i*1x1ejOZBEZ+h1XkbPI@o<VRw3mGzGsdUc(=SrkoRA4fS*S~IR@;@4wF0uA<wm_AW_19`TUlCQS62BCRB&D^>1YGtn;+5UeKaALoj*#A8h&nW23-f<bzmE+avp4of87V+@H#v3VAZx=ckoY{<R=x<L5xNl{qBi5w2^vk3)M@mM-f*2h_wdiNNsicez1y$G#Ox@d{n9=n?|=7je^>PjnwMMWxL?NI4weflhE8tU62UOENT)GPv=#ew4(sVA;lCCP~}1dnr=7Ren)PiaAvs@fwBnI3CLyY(b!_)adpob^L12wbdficGlxl7Mu<=_QH%Sk*_hLSNDTxg5;LyxGijnod41Y^W+|zGX3LyU+bHOpeYWx?5@x9a`rLEBY6VQ(F7xs@#;5$RUl^9rWgrIy#IU0<hSyI_pgH#`x(F)r@ALi15G#M9Uos=qMtJS9Y#!{E8*feg$$tE+d%s392VfZjfvfx6ATsayhw4lp(kdU$Yitz1!M#C;+CUI%-Nuw~2P5&QNYN4X+fCdKUOlO%uUS6YMlurik8FIBl-6#~+Bu_k{S8pWA9sBgI|jvZHSIhg2g)eyc%8k*CA{N8J$bw6D*X;oZ-}an5MN%YfC$7mEUfT^EQIA=DSXVqi`kY+YujZeEmybU*?2Z&jV>k(4^}S7x2@f_jV9Yp(6ap-aom1>FRxM~>cX<T$_d2E#ab^TO`fY-IeW-%Xx3wiv7=mwQuh-CxC>bv%Ds4c3MP5&QWX}JVNY;M0_S|;Oyv+t3qwIXJ5}FcYHB3u-Igl;5Sqm2=K3j7_G2FN>FoL<sa<&JG5P5JCq>@Ltvnw#St${mMeFG%M?GdR!T=^X$p!VY^!VvnMVSIYUqMxGdg=LZacymXvzlk!hO{&aD1=)Eg*Nw{?)x~JmcPpE$+e`MZ9h@Gxr5dtH;eA>K*F7P^u59kCaz;%g<kWFf#9bH<`>r%9BoTZ1`F>(P!As9Qt^cGd!`67EHN*&;8xc;HM>`RQW{hi-#09JXv&PU2ndLkU8OU!7bOPR$|uXOYSL>F66VKChX9EtjG|g~S`7HM$gQr3;Y57Ks&-#4NrWB6B;Og`+n+qKLTDfwat=`B%s+{QtL*_jn!PG#YLl3#82VI{f!WKj8P@3KOVot%p3+FN79W=AI5W9xm9t#W&bT@8>>jY)fF$-DxO{Fi;Zl^>`159|1&t3ya_&1%`7i{$FvoiJA#u+7!{TC+Juulc3t@VBfdOUKO|%caK0eNcJyh(h`4D>xfc-bp)*hs+E71=JOyj&%HdeyXtKzTSXpaq1Upl=)7Jj>wu=@g$?ym^k%HxwajWOswwHxv+`(lo@gWdkpddD??xjCZpKIG*LLY@l<cFT{oPIghB4ASZx=Yn}$HtXJ}_m$_yABi&E0K|*y5<3dfUm!NE7><xBb7kDhttad2LFx|<p=IR9-Gn*6G35YWA_#zgLerj%acW)eN~OAmmNg^{H4`-qGg8Ob?Z7ew5Uv!%bJPR`2Pbh4P+s<2;@;x>`~PvsU<S`>+7p7k;z~VK2K#{bJCg%M8h_6p8u;R(QZ=mVP8zZ*I=|hNGAl!F3gf&c#{t4B8!^etO)rg5V2PF!pvwj7?yI|b=tlyoJU8+oo=x7FyGN^moctyGF2ef+3T03V-Ow!|;qwX59@I_`^i}?&zlZU(6Mr6C@}Q$8ZzFB>tQp|>?F1ZT=RYg(Ke;BtKJZ%I@jsukT{Wne=4fRt7M{WB7&ys^jymssO3k4LL~FWmvE142NmJoQm=GO%X@YWsmfQqvP!R?OM7mpFuGZcUzIn=6-3K8*rKyA@<w1hPpPovJi(&bWfZR^mH&f#GxY=5-wR4vLyAea{Gv}2wY4jV3hC2UF%q5jp*2oU|;N4av`Y1~z&TVxY&BxZ~Q?&JZc}*iTnX6`r#^;T|XaX`ubeeA49vB}%FSx~P5E%iflbAUI#1rF>BAkkncxotr6pNyKc4(Mtdpf}kV$vrt&MEAWKbzW6sA-e71h{W^ID!Q^YxtRKN+|pU1qM9tBhgwQC@)7ZWnj1__%&p>RcE*FNCH;&nMrnh<(86?D_0wzh%=fC^b|A)t_$?n;oAQNbZqhn=s9U?Gw^~HS@<w*b$g7_Exi=O3}DT%%s0+z97tCC*@zx21Bf(Iv&c9=%Uxxo^8snH9Yy+8jkc3Rt^(U*P2M2qa(ede9&!-5)*h6v;3)=B&4NIKa@44a9QdDUpkSt3fv(>ZS7hIbu>NeDQ6LSqUT-a$btttzQ#NLZLGn+vKJF%Z4fF4(aQ(s@t>&Bx<`UaIEu(DpVYfEolS~}l?8KCw)296DYP<>1!_Pt@OwS{Q93-htPK+w^2uNUv#B?$Og!uTxIIoa?bwKSn)ZfwDY%qEcZJ+hNIaO74KV<P2iqO7C#y?FQ15S#5rjTE<eCgmBvJhnN33v&r!1_t(%)wG2>WnU#$wd$QU_NcPvgk#T2qhcT?eaP*q~#_>hOHG*m_SxN4+&@lz`>dgK-dSvkvTQ<r@i{BiWr>N9-Y~#sV<L7DOU!vSaGLhVPo%9s;iyDEP;P0Y|ImjBHd4s%dz?)$Yta43iG3oAyz&o4C7EJ{&QxT*rbM0v*;jz6j|t&O3HMrwVh#XwC8J|6`%;3OZM!^06uYgZ7m~fC=J$WGqhqYgu23zdI11zl`t}P{rkF~fVG(TSSTjI57^^k&b^NJLZr)4lh$ACB8>TjXp<Zd%0A@O$uOd3_oZNs=;<yjG11Ozt*%oms!D#twd1A$hojLvb_kK`pO}-e$Sui0)Pj1W6>Z*?YlzBK`aqLGyC+K<VAMWin*2B6`xhV%TYm<ZuXs2xmPMd63;&5=!g5~RFxe~?HIbW?n6T`6-5%nkVRT?P`;E>l%q?2XmuYHb?JQ~1ZCEk3K0t3}@sFD9(AP__5p?~yqIwk4)MMj>uWI)+6>>tmy`810;pf-y?j1WH@?#>osy7EjC>OBw^5N9B6;7l}uc}j#dFTc%k(77}N#>2T>RmC<5=oZJBGPgKxmPSH*793jxx}IBl`57(Gf~@97<NCJROl>Jg`>k^XEz5d-|9ad^ol%TL|>TxTLf5Xu9SOS`a<T8CEx*}A-gr^aWJG{$Kc~If?}nOu452?;)LM%_Jzb9lm-{W<XNn!p@Q0ov>-P4Gk2O&QZX6YCDU1DXFkxpQkeV<j=<)kcf-nGFXktUNF`%ZW7O(5$_ijR6bgmDvz@A9Q?Zj^Rh(80ZqoggtrfGS-EwMoKbqfzxS1>YJi(Aycyj)RKRVq5QopwJ@f7Ss3`IpCrmsFQlbH=Y!<5SU-^f;?h3QG6I)-x&y%1HRdJdj~pMW0f)=~$vw4$Oad!iL0t%;4j&RrSL1PMW4QDQPtxRp<)IKhoBj*YfJK;>bXVJE?msz?{&z@w?pI&+#^&6rF`OfHD6?8;&AwqgsZ0l{6)ap-~4Q-mpGEQo>JBM_)%N7ap%AdRF5+zMnLlrL{D0%{kA+B4b+Z*<FcE6`$p-HiOW+@1Pa(Jw&LLGaJl$@?*1#pla>AU=)y1(r!{gY*MO_%xJ^9{JwET^$w{l2VZyjs%thHT(y)@TW5&BYkVEL!g6{Mk2DdL*r;VtY~P`rWzW$DxO56-XV&!Vywm33%tuP2?fZz8r>^C?P@*8+=O+P|Emr$Rm<_Js`8ZB7dff|YvBIV;#X#yqIuzeOXm3t$I#McYk<vcFO76&Vj{u=Rl#Ah81M2Ii2H|GRmvX~^}`YvzyvM%btMeF42nNzQYhuZ+<nHH6%W1w7!h_Kwm}gOtL(iIfB?%Bt!D(kns<y-M{mUcxq*0pwZd;u$U6YggGX8;-NUY>XTA^>!G}hD!s;)2h36mD!3bsLGVM$?9fI?uaKX1g;b#(SETQ1)dr*Kjg(g8Mx8|%wgK2Rli#98oLvB2usoNZKI4j=)vMF9r2&ug?$eu<y&GCGW$+{xQ^#s4Iw1*QiWe@l1%Hxmv#uxhXnc7}9Y3Y<CKVn!tPK@~|o>~Y*R$B@?(l(((RmSfZq7QxQmtH7n*a0;LLh9bkR4x{7Wbj}*%9>?5=fCGvYK+&~&DE-g3TeG4fb?Xa2DQg>$TrH9DkK<j4Wz#Xe163NnbaqjcAmf+p)=Li1aRZUzy>$i3%jNhLfTXDZ>(j$T)44iCUO$^f?Y!Ic<g?|$?wZ(*1J{*>Q@dns+A18(~_#z*<%mRGijfS4_^4d>!cASBu;KJu@#E&LX_S#gaEwlPZ_{?w31ln3hmDvU;dOKH+o{3Dp+ftuMATDg3c6K{5uIrP~FezuUIu&_<4Xd2e`cz1wqAP2?TAIo-s%xEsdIV#YF+f90eE8hqfdsz?&oie@Au}1R&#m<?#YV<tLTQjw>tZW1i*)KhU62&eEO}lCT|H<0vb~;jB(=Y)!lFAIO;MEVoWo>75y$h>QM?&MmQtm)C+JF*X{pZAL_bO&RW$%Sbpj;oxMf0~p))FwOC&^pP|=g+U8;ID=Pde~KA%?Ma;f&gs9$xJ0Kz;EWtt_*quOiXZJ@P$ENo(052Nb3>jG0n9l_ZR$HwpEd`#i|p;GNX6*$nS5yX0yxF{%YV>zrHwC?1nHX#Yq_k%dV^NUtz2p%(igfU(95-Hd}Mx(G(*Lb{fs*CJgRb6O(m@AnvI!lr{Bor@GOB|8O5kE>eiqIJJG~CN>+9tBrZh`*Den|^guUG?jpaTV|SFmN^5t|vf!25p_|$Ty?}B@$j0)EPf=EuP(~d{QwzXFi0J1h?0%hv*|G(~f_ol9Sv9Zv)u`?g8(c;qys=0r1R5$%A-pZ4U~JHgIALw#(^_y$yHW_RWgJ@-d&O=~Gn-NDJU=^izTtrZ8V8+)7&uX!1fCqv$RL~0MH5<Of+0F2+swKy^oQT%lxbYpEin6Po$V^C>C0#qoFkcNvc&<Q^OenSf%A1s`TKBH@2ok<r(g^#nVTvL9-D^jhtqk0!zM!J-r55R&>IBGR`CA8&OY7)%{=S920V++3rzL}jp)!SV!=Z>2{_+?rg&tkIe<qhp*griXQCWOSC7h*pCWR8l$4Ug<044O$)A?>LKG-Kn$JU^6%z-pL|Cpq9&|a}y%nU?Fi3DK?o@F|!cx5|WO|Ygm4~!rB{&uo(a<FTCS{`fW1`kSLzAnCC6=^eMUp}>0~SwUu7ZY|&gM{^-UGY-f>VYZIbIIwWEkanKUu3ud8aY_Xq(RYRMRL5)_O8VeX9Sl-%1Bs_90uYzNs~YREJr&{6h*AqA3MplwoERyHaugIt{D4%w*s~0C5mdMpTLS@j}QpZ192hs!Nj9UWn!sz77g=N8z(o@kmK9Ea~iEx!fe8bR{6IzAj13G1Xw(L^^}|$bjgM7Zf{+33{UdLI8Q9YFr;V0Ls`>tb}Pvr=9#6Ef48S{!nb3mRxgC`b@xpshly0WncvDrSz~Of>>Ht4_urpM)LaE;w+HTmRuj3I5i*RrT9GDU3ii`>qSlJf8z3#W2`ef0N9uY8IBSPI`;%|hO6m>gqUQM7N2mV8hEjkIq7>V2N=303oH;XeG`FOTSm#LvyBs<LCRa4LzHO{dJhMfND2Az)cPTT_?Xo2!H&s@KWkHT`=0}!>%E)2DAm%}M3wk)lCE93HLFXdoR+&E*lBg}VZ(%vR@~K#h%!8r;h~dCkEH~JfosMjQfiYCk=!lI<5i>+FZ{SH6pm+kn>PgLRS^76uwLagFwWdN1<)2RE$T91w4>8%$DrP^5mapBPtWhk{!?R}rqKnd!Rf4>)SXDqXPG|=2)60Z=UoU=SyVHum@xNq*7o$Np<fhnn{tOAA&{Z*qR?G+Aq8G-&r2#|fV)HVef14%JK$Lm+PP~eBu442LmZ#nf8!>q$wcfP+W^o5>{C)v2lSi;NP2*rt26<07IYwcFe3Y(<Wqr)<ztO4>A_r{-C4~JaM|{S08;rtr1WKMwb{_#V3}G80TYd_8IyCJQwir(eIlYlUkGBh>bbv1+P!s|LVPehN@NOOtI|g1+jCfM0y|dTY%rFwMK7%atfua+!F;y{TZ2ptY*ZV`X8}5oRqDk_sB}DnLxrmdaa#a5@%`k;71Gcbc9ND1+P-iA=(gi(9lI##DiQ4r>J!az7cn-UHjQ-MPCsd|y$dpa4CHkaK^nzQsWJBt3cp@XlI5IB)f3~u*{X~K<97#v_{gfFUcnP0<cL6>=qk9Dd={Qn?!`EkMTDDnQK=B!lhN_EOqhk>Lgfk3%k(!1OqbUrIzt9m^QEm8v<8W{#qJmuXuN>1DUv8A3u*Rv0}q5?1?CF<#}R>&6AfaYSw@5UdfX~XwixNZE)N?C7P?{8UVM#WlrdE)I#nhFbu6e=RxQGblmRM)AiUtI7puy!6Py0{u5y2n0mEuQ6l=?)-~>v?jbR;kH>1nYeB`D;B8vN2K;%BHq`O%PZe;>{hKh_1Yn3%2p{VE*X1Ly}^%+Hj%ZSmD&}oll<n7mtVVu`1lSV1w^OTJU42znhNZ|P9MlZ8fFnZD!Z-nvZjBFM%4Dll@SfDL%)^x5A!8EmtVgSQ8+N@q;tx#5}@o@NHE43X>01;uK>HO=hS-|U~g$~g(m8yJI>4}V@)ak<hxT3$}*t)u^a2w9XJVvPOz41WM{+yGODL@qUqS^A%QU|Ioq{bDO@H&J&PY+UbG8IUj)KD&iA*27gX#!<jMJ}3w_oTA#h6hL#>qC%bLid}ubSM7wd`6VqD97-UL7SSJcMFMK!s#|nVO3)veP&tnve?)`T${1(e|ZLVkRm*-faCY~FVz<TA4IL<M9ch~S=nzSvOpV9p03>U5p;YlTWhj20))%R;sY4R#=|?lP9q(s@zfT6cQ}z;Z}6pZ$jnjiUiJI{&^iYTN*2+L7<NjgW)njRwD+GEA^j?p502+~2*&|6;u<)*^fO9J;84aG=Qd12-EWKjMn?!g30!Gn1<|iE9{(@!WN4Xug>5A?iL|n!HR-?w%c+D#DAq-9oq((tU(@Lt#<14N#-SZpj$t2Rv34^Hv<_KjX+X9v38rDNndK7R(cvKmMwbP2#%rDu2w<G8-4LqI`GHV>aD1j#h7SW-YY?7O27tQB*8k*k{nV(lGH&({q0pFATkEXC3|f#frX$CvP5lNBhEJ?AFdfvR5>)!Kwo0|iEh~5f#x-eCne1%_ltw^#g*3P-URlF>31(@$gkI+>TU`CR0!Kpj7ZxA3RWQNXD-h1UO)0oV`m+Jl4-7r&pbGuO&PhU9i>quF>x@9N3l;MjX*UvvqAzytisz)&cpPNcoBRbVRqBVPtu{H0-qrK$+jHU;$xL5WG>TIz<7$4ec44=E7(!S$j>W26B>~FKVXsA*w9ehNCs@cYJ}^!zNqHF7FJ1B_J5XIGn>P*(X`$z|9|Pc|(UV#5fJ()5L9-b{-JSr#MQMy%Vs1f5E&$-)@njHmNnwbrHaH?HAGncAXSfecPQh5UE5Y^Ao@#-Wf)U7w`vA2u2lTV#onXE{OI;wLTqVVS@>HQIYv^NKYu>YiTZpTM!foXLDA<C@iX?9V^5kJe!m<O*C)W50_2X@3%?xt=|44Z(IvcDPjH*WtVzg_+ZvH=amoJobA`FOhI3?;vnNT3iJH9(4kf^d-kg*F1xN`4?NYyiF&2mFlLNC&H;OYrSOlQA?gn|ELT>35@!2Y;=@D+MKpiIJiid1e2%rJ8ELerXG)@X%^3XL<S2zuMX5GDJ@`4oeE;n>Wjm9})!QBQSn5LFN%zBzscj`+}LZII!$yei?(GaNVip$$f)u_y?rmucR<VHXtThL8P0<NKmY%eh|J$N4aqzY@B^Yc2vl1&x*P@>@Sc>q;^u+~0;kO7!@$GRtM`F8RG6QZ@HPL2Y{NJiOD7s385OUjtcpg2ces2uh>dPD1{c@qSNJ)f7_3zC$;lcl2VU3+bk71WxMeLiTF|VnAOm5f+!s3WD^f6tlTLbRp$nrFc;0<>2Gtc+y?-m;3sZ?r4eqWS==F5IeQTJ~ilf8=ir|>-%U*?HcnruAL5MuF)&m?Z!2hl{gm`p9O!QyxK)idkw*rMOY)wbYhs)N%hTkL@4#~|ISU6C}`d;5w@IX#4IR2c+1LGulXO^(I7Zq{FV7LUAVq`hyw_H{XeN%a9Bx0FTZIl^50kRqg$FWdIsD&@;o#6ZxC`%6`2&V7H-=5R?<1usG*H~h>%#@*CyroAZK`4O=qSw_v!Id8ZJXlFjsr!R8)NCYZc@4YnfRKOsTrrqS=<gYwfxmKXCxzxcp#t>Cxqaw2jw>A(rOE9H{VpHJ;$ycWY}khP&3vYy^wTL{fNYEj@RUgvGq6Zi`q{k`8)O^A=yfyJ|S7_0aqB&KZVh@o@lrL5Y@}gZF-kU&3B>rnXHQI&P2of>1|oXl3q%4V$5dz6+$-kDdJm(Cz7`<I~5AT+N6*J&c&2bNau>u6kHI0lZLSwPoLfWfXK}Js3J}23c1G3k89E%pI{|V{veMi547V1Q?VtG8oA%dY1POz9fN*>C|w`C1uRW#9T-;g8vH6HmH4>@w3D_4KUvoAF}T(59$T~O-ci@2w+risG>2Scb{_O4Q}oPPU!0VR&tm_+^Q`~AWe+AhZr9W;Gcim-ahp?kNl?74o1K)*f#tIPf$xU4Rqsk`Z5{OR&EfU7T!m;f1X$K5v-y^x$<!P2G4i^d5j$t+Wn1E-;>b(7R?4qFIsG0jKSKeH*7F3Ys>$k7O$p#)91*pauUgdq{5Bvb_fwM<h<OlRlz5k<#x1hK-n{5=8o9cO>J|T+?wfaJMD-cPoxRVKZz-O9YK8^iTkS>?Dm8$qz~BCGl7#0-QN$Q-Y}DZY@P!(LVA;+c1cO`S~o4ly3>@;{KtXXgFk5WG<;ML^bHta0j?JcGfW=Egw<PzZfHxRbse>qKi{`_{F#6?T0ky(bwa`}`f*t!J2SC%>(hph=dx(_k5q7cff@k8-MLRAGk^&Jmi(y5aVPi+HbGv{HcGlXy*{YbzirRH!pQokr58pCaKqHCwMe4x<$}eOfa@8}X<U0d*2$rQQ)atRAnU;S^4I*eT}yF4TDlb{4K1x#$gEnl&Kq$xL}jn+w)C?PXD}E39Q3e@;1M5ZfDf4!uN&R2^s%!BMn_hW{f$f*qRL@LT{pL))4H=WE^HOx2yy#c0>R4g4l^1<fqiQgfnR}Ga`-3{Q1iSMN6LrO$voLBPpq`H0GP%-gWaVMG{qNIs>9ayd0t8#i@mdu%EOu3;sJR(ebkfdF|{a+x!9a~zQy&7OD;*k2Wt!9pL|zc+JzUf6{`$z_7*~diOT$9HpnS>AA+sS!(bzS*bETtYY9Qa57lWJW2_t`9+hp$i4|Y!Lc>u`93Dvw#Nz5^3T%~iX?;1o(<a}w;cP#e-#yRu$tPMi{e}qIt{G((Z{6>k{d<Cu2gt+Y+19A?WAyTKV*LAr2G{s=0u_8@?f8gv(5z7wQKZnr@F8NG4TGG7<-du-XqYfhu&Q6d34y4`5S&Aj>JeqwqXkYcq2H9b$dsK8N2WQ}1UjQYj#uW8l}~FlW9<?^C0Y!%@=3mgH}t025H$cdkn6;0B`LGKzHXg3Rhqw>yOuw9nHmBZPB|>yp36qb+Nf2uD;8qPNVp~h__rm27zzRMCJ5#Ok{ulj?@c+$r6J9xogQ=2I@k?6Q7Ya$h-~*1bm1p&73-^Hr1N?{pfG}r$+juR@BG;C*M;$YyNLnsA6-iRQHrrFJkpi^7TNU4_gBCKz*UU>c9zG#A%@{+8mM}k%DR9Um<NuMKwy;2jy~|wku!<2d(W(NmRQd1Mb1(iH3Fh<K&lu_Qwm1^g19N1br9aQQkH9qjRk~p+VeFKcH@M$AZW=fw2^&z{eKa2j=mjsKMplLIB~6t4KJ=*x7XW#?VzTt9s%jAmS;S*zi<y(Vq^5|k$DhGES6ADzwrNx(8y_FB}rAxo1XX4#GAo%jkHpU+%tlOQwWMltdS^X4BbQt7?~*Gt#L1{Ap^Nqm2Nyb!&+(^KqTYd5DCIm7MBs4jwJnSJ5M`Xo_>_TlO7QUeg@y3&!YL3EsQH*q(JPx&WnUOU=JSE-e=pJj5}~((Sc+C4hoa@iUzEA2UcJ7kQx1Feskf9+m9o8mJ3jJU@}Idz3AxMh8@Uhue}xdf*<Un{+sukEk7D*L~fS?jKe*m_}y)QTOpE^pUNHxN_0`tLo5iVF@0rfMg3QXdhNhy2_SA#C90DnrAh}Qa1*S{xQ!BZp^1sApaKNEiVK&p-OkMCe<c-n)}zp%jy$KQ??EWbj-6Xc=07;Lig}l97)ZK^Tw2rYY62m&F6c6JM@*y)C<R$`e@|tAHQ3@+PeeAx1p>s1^C%^Cvm~U94gq(n<Q5c=r#l<P9>^<0yr4sj&8}s`8Ga4KOD?cpG}fQe^jedCF}EB9G*&3r+3^}tDjOjkLw}uL??s1$W&_yH)-j1!Lyl2ayLMNUANV1SH+mj}S$lg#_zom93zt|nY!=7KDaDEjS=a1di;0HgnGbV!bp~uxhQ#yfY4_951HjM#nrg4MM~q|{?g02M*&jiWJHx2<u><i!PH>qALCuRMzS_wz?s!Pi^Xe83LsVrdmAbd39@*niUcU<5zD|*A5rC0YQTft(l4({hj?)C0kZ7*0ryZ^&acY_MOvnsYUHUj6AxQTQy(^si^oG0olwDA4*F=;@W$Ol$t&R4$^IhF<%e9zaMW{6*Jq(Wk+yJDkW|6%*3|0Y=$UzLw{={LM*W|XA)k9XN-ePP1b!BM)q)UPU@px!#L7b^Z6CfUo1#(x#T}Oj5O55EWSK<X*IaBUzxL(5GJF)be_jwskp!6py-VT$==gg$EOG-Wo5L8ln=R|)FuZZPU(kOlVKLlBXN;}iGnl_ZkUVf7>kqvrk8ESrnCqdX|GCJ(<wmJjek(0(pe7Ou1oR;AUpBW3rFStK}i?c&&NFHy&U^9%2Rbo6I>ccog-w<igtrpIiN0lTyQSa~oPwPz>u6i?bG%BnM=s1Np(TYQ73J<`l)WNH436q0FM#yvA5-RH&m1cQJxVv~P5Y4V>l)4JYMIk#>lz0=gwlDt)BV^uIUON#%|G2aoW!gGiWf-ZTyzHB&U2X?q=8&kwiQi&7m9FN~+nb(er#1zT1iHNfjI|Acd5<o$hjX#k3Rep8MB4Yto3zZE`%mi>MTO(bT8At<jh`va7XPZ(zl<L9)&xAo2z`c#tw42O{@0_8NTF8Nhr!<w`lzE7oJhrS#-=%I%y{12a;GbS<h^q~J~)rX?`$9gC|=RN3a_Sy&uS%zafO&POa#Yg&r$&Fz7Gwpm=6s$6>nmv*DgbCd*BhZDgWblk_3GEO2vKE?evs;XJQ=~qnmsW`!^$c^9;x*?czf1C>^xH`evkHrgo%)8R}m#76s+3nA8LFJYKo@cn+)_!o!QF&Jn*K5lkFeMz)k-A*SbpKouB3{a8z6M&53a7KIl{^atTzk*tD$Lzjj;JV%}!$%s4FLz7WZA9TjV=J$d)Gk{41stB+ze8?`KQvtS;&T_z2MMB4dd)RrH0RsC2-^+*?ePcQrcjGAk*nDAom2dlBmtj2UFUo?z3n4gI$vBr+DboZ60kS5sAwhW|Vo+zS$eVToYO#kmH7~l?IaI3`s;#lLUg(>$)p1Q~wH3aWq3O&6wvcMjiAoY9KKC}V=X5B;avS08MH*FBeSb3zeQiv1jlO`UAP}#C*ZW>GDC+-a$N(rpDyo~IR{EfrE*Yh24Pk6n%SLYTj}2D6VO<lW&su$KV?@~indg|GFuwh)YwR7(zXHrs4NEw7_X^8nJ^(~9Wvh!EV6qWnt+gn{pZ+Buy0h2w!gyQ>OUC`H0oM)mt=QUvYaHZeV<Oyk7o-V0-Y-T*Lt|r;0D`zD<YPgk9e#NdxVmBU##Y{SKGQ@BM^_MZzi~`+k7JG#cI8+}<~BlZ^L-aGCNZ+F#i%LA^7rW`4(1o3xv&I|u{N1lh7x9jEX+-$|9s2Quf1lzpQo&WE<RqF;EJ811!)8~M{p2Kuzm=9qX%vy9qx!POkz9r`2mt}jxrwr&v@Y(4QOfNaG({<=SH>K(S~5Pw4x1LAr@OrCUm+1PEO{{=0>Zx3ptG(BL7j>6uB66o=H2;y1=bQg)u;Dbz}H8gFRX;Z?+e*j)3J1aH{|@@lrZZoA+Xp1p%(FrmFALA2772hBHc3b191sGCAv~>S&WMY(wUCrkhfY?cpV?%=!}ysDVaWp^NNl<>=akDA2Y$;-P+hN~A>9k$O$rslDy|@zCNiN+7AgxdUZFelv?nhx7_lv1<e^t3{NSd6gfl19r;A$YyHz4JR<@w6A!A(B6k%3=)PFvB)h9KTnU*yY7A%2`wjG95)%*!@ow=95jG30I@dxkbUyj<K(~O=MQ^rp%_9X6jU!O*b{DRelvZwTT=Exo*-`Y&~UyG(N#ZmeTza?10bw){pWj|T2w!b{1&E@EcolgWI9xlzlJqs8M%@ut}-aLC!|VQ^6#kZ!`I#T)^T@zlOpGayWNJ5`$7LWc4g!lOOulSKzVZ|@VZY5B}KDVI}f8$$5|v7EXK>uo<x`VT_M3zuig>D8Zbzr*VF4*1vL6&kP-dytJF3hs(@)hd`q#;S^kI>ZeASo;FM{B0~|u`+A%m0Z%BwIv(SS;z?dUQG5hDkDAXxH^Zr;_>ImMwoA0Sbww0|kEnVO`XW+xsOs=N<8~+#Dtg2ULy^f1UYpkI#NHD2b`))F*QS`k8><O?5+f$x(QM)#U+Z}M2kk<_vSW(Mfyz@yZjG}Ydjz38v$`>p!UAxDF;%Q?DtT$UMSAbzq8nADQz<9Pg2O2L1bVYP#D%^7O#Hk<zht;5Z_TTg}rzD(Om!=LF#uD^`>d*2U@C_{KoL)`;GZ?WVM(VNk4JQ0EM~>B)9l)t;+h`cTowAQop6sAtsA4P{6=ap!9y4>{<+LjRO^kvj+2}qJ{Vdjju<J;UkB*y&vyt;n6H)BK=zMtsJLGmrt>Mns06V;Bm}D*7V6{%LHAdrLeb3j=dgWbmZ7Y2)iCf<aczwFfCe0xx046foWw)AVO*y84ic9&PSVcWTPD)OdV{Tw#k!qyZE%db-QbDpB*(GSV{Wtdurn&eXb!9mk`>C<?bOBHBA4Lix(*r0>yQFvGeWjDh-XbeP4(Lex%q{kDBaoWiFoh8|1g;a-n}fZ*H5huPYMY|#OuLT8VLo&S)B!uzdq$oNi4O{0p=0+fYrJev%fuV27;%5|YJE9N6h5uN{5){{W>3Wr-%gI5!)MOX6h<i=h^U$cq{_frm4Xw!Dod2k;vTjvBS$f*0%SbwE9u~~u)O^On2!*<qCJVyy|;A}<VFPu(Sk>TdZPhep)K$HjX-Mi2&kf?{$n-niW1Pmobf9bxteaGWfY4Y=8wt-_5i~dm8J!Ti90sBLBMMo)F$9-qjnucD$Strb_6S+1Pxmswj4(gNYy%M2z}qx{q})<<HU3t-HB?@ujLZPncg4eYWQdBFc4@Hz!?f^hDnAg9~z2$SJlnzqUM)6aQqf7!*4oU5i$jCgKS2Xeb1(P+LU`GTCa07F;y(~dC&rdGL6}g`&7**Xn`<W{vG49V?K5TIjFygqZc(?yt#NEfo0j2hVI8^r!Mu!&XP9c^FVI|3Y-v$NzpQxI%Jq9QNdF3uzs2>%aWczzEoAPh(ugWQ=iU~2zy4X?5BuN0ia#P0R!dW;_?jdMHJNu@@&(nhNu*Pjfx^%zlP|fYf*O^U>4+cW8iocQJC&YJxCEaZg*5(016^xvq%N9ER4=_l|miy3?{|ZgQt%#sr1t7H&!-3#%l#jSU}*5!94EQh^<~3b8fN0Ylot>GBM@DgL+;Ke4I`C`n6|#iNmy`r~?{$WOXBk{V?2&ZMtq?f&+K}Vt317d3Hs?Wp8i!lR;KAQWBZCs8nwPX4-iUdFjfoqS`q!X)>}XMJR-Z3`jA7!09qAcmht#319!pp+;3zx^x>wFqT*I)zE)_;X{<=6MCrM+(*pgps1|Ljo3y}I7*5#=u%WBPEno;3*RyvU>USBaA5I&HcK`cU;DS=tV?vpTKfRDa|&(OB!&MmS(fPfjiml+-VJYSiBZ!%)`+gA?7w{ORE>DlB}WW5njQj0!^A`FFiX?NkCW2X!r~njr3lCVjrf&+qz$7#<8&^b5Dgmz!L%mPq@c^8N|PE!{2A?rgPsjzSKi=vK3-|1WFYKxWLui_=u25iIob$vT1<sP3}2#ZHtFXptrWpZ#^Yp1QRGUTs$tym;H;>l;M&$?+?R-+%^gYA>B4Y=`K~<{7n%5Qyt=UyYxocxT%@<0Bd#vPHB5G~V0UG~vedI_sFHFf#t4R2F#1GD(dQB0jMk#@I7d8!BWcPGEaW%ZT6M+@KnhpVVXB*q8o<#MdB`eIw^xTXIREIo*nuk9$9^Gv%4_d}(?!5)DsmQ-!)t$ADuB@4$!-S5xvlWK8u^xTOpF#F_!{aWXOlT11je=keMUXGSp3l(8wV(&xG+)3F4R@?2U?n8x02Mx_SY1v8AHw4lb~qP0QE2$^jyMrK)pYSGMt=I>mP1t5lHTK)4Z6y@<gRR`)M`<3JVfw)1fvGI>aWzP-fb*p9v(0%u26NzDAY%o_qTiZTMM*xs`;($w?NJ7<?KwHmi4qT#k$>(ps2an37LH_h<{@UNi10*yF5V1D7+jV+s1mY$2rP+QR)Bm-1>PV$kxydiW=;O6U>?4D9_PpUNZ8vJ|vz@Kx$(kv8nj{jN;|7IabCL4OK?)g*Pkz~TxAq5KC{LMPxO+Ci%8)lCJSB-2WFwpY-73ou>xk6O0m%%IYcxNi(_6f7FL`)Y;{K~P+J%gm%ocHj2LjD>kjn}Y6~w4VM~vQe5m`2TVxAbz|D9~<ZFwgz*iE}kMSch4&&o;vp3V+%S4^P~4ueLg!kI-P0~uU3kLSr$-MzuFN{!y*Hw{DN<!gnD+-f+^TkPY_;V*^_vU0X#9;9pe8b^F|qo;6<6*cnV=AiW`t*@KQ8P2^rHE_ghl~Myp=<^TjMYoQjJ(lpk}QlaG&kw-3RtCqW;jX3wx3yzJ^Hn5}{N(+D&}*p^9yA7i!x%4x1rPqs`g%Lm4*E65B1E5IoX__0$TD+o;resteXR_rjSwj5Fb$%CEQ4qha5x~KBqz8O=xBFt-R*r5(hZ2!l*4PiqgC23Y00vaSAY_sc>#x~k*$Zd)nB7zM=<9yE)XE0DJ!`EaSHm!buq<je%LwJXwKCLjV^07Qx!KIZz^hCng-`kgAVAE(qTR(^SgieAZo_}C|qrVt%a)U#X4e+Ut4TE39?8T2KB>15uC$l_;U5q6vf{^%>@psv=GKnv-s+ymGES9I^&aCt;kF)TpZ5dx3nb#6Ip_UhswVU?e^d=-P{!UTE8apx)*_4Bcl_@({S^W%M;y#tlt>QM(q^nY_Qs7Q&p2~!Q50_-bRNBbp6K(O(i!S%1lcB{fMsDZ%8XuRyK`hk1uy(7NaUjc$Tz~(|>9jr64%XHH$}=$0S_KFq&A?4<Ijq>T>Ir{+1E<M*m}8!x#JF42B@c9=bPT`V>}52oOka*D0%aDiF%xT&gqk<sz%vc}fk;YSwJK3~FR|mTek)Rv$XGNgXamfZ%tScHYFxG_SAGnEJ{^GN_KC0lY<CSzn`bn8SaQ?SN6BICE{_R=Ow~qHkR4Uqh9)%y6!9bjpw@Dz<-EM<!&vQahf?;2TlrBGag`?p9^G>tji<Gqxs<4B?7q)L>iUNKAs6e>BWvxeAtEK3oN6w8FtVX@E2bT-#lW(z?X$Yu>fz#o&20UP42mI363Ml%N^yr3b}%r^_>L;^dC#Zj3)9875JK@X>oG_P=SU!vR9)M5NB34#pLA=B%8^7#w#0B2J{=Vbw!L`;EAJ*|*z@^E)~YoaZj8bA3N3x0G!{HG{?Y*oI5ddks-KvSm>|7$nCVj4plx5UcC1BB^X_oSt$tQIONsmt7($?IEdgbTk2i=hn~b*beAFVCS8pCx*$B68b)LiKp9)L@xw8vY9?$0``Hwq%1<omCr;V+4wV`^^{Bb8oW@y-eq0jh2;m#eFCnVF;=J}nD>Ge`48fs9K)L2yh3Lm(lgTsa8CPoL111<CS4=KO#Z@1B2`ZZslGIoF&NuvPOqt`8ulH3O0U<MYMp|%Ne7-~y?!y))sK(rqmD)eVpftZT`5cX%4e!dLg^nMIvlGnr>b%vE1Q+0cBv)Gw?fOh!_Uf|=U_UOc-y3;OcZk>@9HDm)Nx=PVcxQHlm&!beQBnDR;|C@STzh*E<yp3<uJ2y~3P_V|?ZJhE^!@S6}laf2`*FEY6D3+KnXFUrQzw-o;i`Tri<T`Vi%##5ni3zG#{;zmEJrDFfjTV9|LO^~jxEB*Og3CrGnKWP!n)|YTC=`_jO8bMlN_a88Y&^s4Xu~7dpW%dfe@+&%?ZZ4g9B#Tx(8Q~y(IfTo1?qLFbC)R^8pr|lRG$AX!_}&LY4f3IF#@qbGtGrlO6Ss<9_wp3R&pE`L97jj_@CRZ2rF>DjBpeT^!Pt8u-15^o<b`Seh14kwwZx@yTulBBW>a2OFRjk8vVt77+9{|(WWAF`oZQ0O)17yb{@rQPLGCg0>({93q<nEX~-wq<ekf&!aUny3bo1@mlqTYDl?OF(;pLC39=vpSFAWv+|9}eRVttefrRv85Qard_$6^z1z+KvBh%Fg{hXIIunc4x@+IjDwN-q_I`*9Mt=%O`Rs4qq9CM#u&K?<9#T9uWHMi<#lRMkDX(9v&_UBPmjTSFq!s9p6D6yP<?UgkOkWd?U^#b(!VWkjJ67B{*VKHCVi-e5J|Bda9jlD4G+$nCz&1E;A7xg2`KPV;3Y;M<hfW!^KP1mO|!}n{TTQ1)Jm{^hAUcw%RvvGQDiCBCwKabu2GuDN+%baL%^~e}pUT%@nRuBT9!f>|73F%6Yke-t<E%h$&X(&OqGb5rV0f$+`TdhOGnr<#KeQnVr1(`-vLyEyzbk*cII;CpB${1C+EG1jG?fy0F{jtxhIiV*V{MZ||UPb7?2qS#K3c4X#PFd1tRrQUKf`r+faSzC!RTwQL3YG_jik*ni2uEvwt2{y0E4c2XTbw>;sqtT{K8`@jppk6&Dv}PjJH<(2Zln<lZqWC6KnHj3+DnAZm`eBuTIEscg91OaJ_8y)aId<mUeeWbWNH(V-0X|&2=LXwCS4s01XZ6Ijz~&u-hy?`)54RI4nGy?MM`hb%>|9`nOE!9a`R|qQxZ&P6rfKCWsed3dNV~+%xyDi02oc8Yyt7vVy&?a1KnyqZ8cSf1c9E&ZNe?VxogHd9Vs!JH!TQZd<lUjG1U(v6>Fp#F!dtLEf;Bgth~9(HCOdBvwyo=Oq(dVTQes`qgA;n6(ll~)v5&6CsZQr)JhCA;qH-~qraT`mk`~r9J_3Gncl)q5#@pC;ibN}%?4TbMsccTPmpRnUyZW)Hyfas@-aJ)D13NaKy>F(#*3~zQliX<9q+{Nh!IH>RNJhrnM1H0uCGqg?bRv3w^c7Yev9@Y27d8K4KhH639k)+g#1GBsv`N-@6q26lN1iL4}|7Hk_xBoA^X9CnQM6SR-Z#i*d110$!h~nOLE^rSzo^u4u0EaEAps)@$w;=`>K&tZj@O}PF*i6d7WQf!c}uB(LvzHa*7z?IblY44&)KqV{eu5gU9i3aKl56WrFi45QE}P1yP{#+?v5;Sx96trTs+;2%|^~Kz>>R4Ujh>{{;&_H*-NfipO@Q-1~2^U0jWU(o_pD1|0p(02fxF3?S3(P!y;FO(=bF`yy9)P(eMl<J>TTb}0>I&rmntC!i|(prx+7cG6IssT1{?=xo<fVU$(*y>_crR@b7=x@GZ4=hE2D>Z8eIAZWhO$$!IHo4hBB%GOizNWW7${<tCl&g^YcpF&trZ+AV0icVd}W;5~uA**9t;@YP;bCy(d;M_Q=W6%&uND38g!9g|VMS81$Lg%ZMJl_vaVJ|4bpmV{0u-z`{`C&3-s?#<4W(5E~wD7bNR^mb(R9L8sK4t7Kv{M$n8Zj|Uuxf@j0XycGBiFl2HGY)(T48HSM(jghyht^vgJM5P`zeU-{HR;zUlPqE7P!>GK#^GF36(TCcsukXG2Ps-KTgL>)PNd<07kjR&Y*%JpR}kgo?-vS0*km4TZkoe5ZCUObnmdmpclO)#z<@M>-XzK!2LWJK&9>K*gs!>{|J|jeyM7Xg+1FsG)9WEd4vr*g-QVIQj#ygyeB>Ew#){q4ZjB0sB1?4Z5ERB)EvxpQbvTK{YQ@WjSU@9ZRWp#hOJlVPY&PKbCPfT0z7o_O@ZXo(q}wXH()L~%2)y}9LCFSQIVA!Dsb4KJijhH`r>gM+5xq=Q`fmsqUtU;(X@{Vk!Krz$`gs_U1XsiHJziEVaXX^4O$u<vJ+wCOR=_+a!KVmo%S5q3DOM-B+3PDaa}ytR@K-+Yp=QaqKgT=?1VEB{VUTE)Fx+!%D8xkMu@L5vo+AQ*6WNaB`-Jxy3qo4EOU&7&6t{;cz(Q$E)?R>LH(5L<G;fCMS#>kTSJfa(X;seFfwDJJ^Ca^EWY^2O|)aT`hs(>{5l5bR|<KMF$IFyFWJb=SWXLY$G?T-d1WbOIw^w(CK0lBFd+A;bnRgSt&3Z>c^8L*1X^=Wv7TN;XoUWt^(UpM+uGx!=V53xQA{eQ_*a1CWQ{t?vXpOX#7Vxce4;_a*LJvA-we=|-CwO8X@Lfr@AtOEp&SX9sS^lyye$77R$4Lh_evbNZZVYR<baLC%ZIgGO<B%wt_(LKYxp}|E?^S~z=(g>RYO2BfmR2P>C~)09-JgP>|}XD9jS?E9;O1}FpbU2rFQsix91x!+GVpNK=uet8}=}AZK`PaBel37pU4acQz;sZQ3CPtRB=Z=?nVllkX(e)q$ySzAQzZh+l!8qqLUp{LoSv`X+O+d5#Qcw2qQhS`s~iUC^F5*x*IW(L)^G1{A+EUND<U065Bav^smrWz$*HMs^<;-O(bh%x_`kZXWxILwD8MF#qW*E2IX!p6s${BO=+RU3aASlM?(WJ61ECA0X%NteibzdOA+{xhWQ5lF#~%I?~M0U?f$Lz<L#XRN!)$|{ZS-vOF)b3RD)?}U_XaHnH(3@L95TuSKFl+O|ckaRKiIV4VzYa3bk1ATB2ummjRw6S~-+l*ZXmF+{`VuxJsZYxrYl;L8cIPvvsb^ptU3<S5=`gh5EEMPKa0FZ`<#zx7Vkg$K%Qk?B$<><wjxx#&T{H_dX&j&nnfKLFqz~)dO{*V>64i4DvC;!u557>)BjWEXxzKgW6w-+ZI?ydr3g5_&CXiH3v6#{iFarwUPW4tjS63gtBFjfycZ272zZgH2$k{0hd^E605|B47G0*$YpzACOqweH2FULYf+aLh&PqM&&IAK8nQm&f3J&~WKak6<`>T-xSR?<h-b~FFk%Dh{1xWYIp^|!f}Lw0i}~WDZ-wp=55~8s8K1wqM>LylIqBnBq34uLmg1jnRs12tT!`m5!S(SbH%KVZC6zYdB8ssZX;gke9<?pLIY^3-#0c}8{7ioZ==KQu8MSC|DOJVu<%?ebX@jdS@m@%C=dVEkw&?SLhn2`3PDV0<nQYfYhilneM*CJ28x<<k<g!^hFtViB&HX`C^EbxdMz)sW>N;?lz~)#;N@d7w;~ZzWbL@*-n5`)0A`^T$M8jHElI^4wjI&=^GK5MYsIz%GM9v+=eZwi>xWnrVx!Lt`pV2v8P7v@&;W22zHA7O^rV`#!&56v*q!wdhZR}`(+p&X%&xop-Iliy2F#UJAi7BJ2F1H8ZE|blKh10%)y&dZI1M`1`n)PHudZep`JD*Q63HR*5wP)=yr?q_?&2OM65`Fvj!kZ)mvJ7e$Ak&WHuwdvtW@7$O@-Nn#3C|7&BFeIdEtst>+QweSJ?fMg>k}{M1WIC=%-7-6zFk=dDBF@fv>#~i5l3L1Ih8}v5HWKi!k8N$EUC!fV=&2!I7Nu^zPPgro6CHGENEZhOlyd}f1iC4G)eYZc0{wSOpT(tJSjN`6PM)WMN!H!P76axk02d^4P!i&ttpMMdJ1y~IHesVrQQdYfb4udzC(h(y^e&iPu%JS_lpQZJm4_XY|<-CYmqI?B?1bTcp59<Zi*fQ8VUdiK8quWL#zK=C-2N(3-u@5Hs1c0TSCYU*+x*^#26#d1c#*op8=Es^*}^rH~!J#J2V6Wk9UQNcBs8%m__<emO|Hn8CpYuU__Q9AuCmpyXz)PBZ@trIU|WOxIx0(b^uV9&&}M^qlb?6A08AB=qGmwz35QO3kY<ArPSmx#iC`Im!L%!-_bCPq6uKoM!yS4Go&HvBI`;0We+y-J8rS`t8f{L1~a^a)|95ihHpX^T6UO-<IGAWw<(`d{>d7PD*UZ(Ei_>hJ<&7E9y^Hjf}4sokyb<Fl}cL>{{Si!3IL-)0tAd|Ghp{KpT}$DKizSp$G84O)35-m(~)0H1QVG|8^nbQ#Wl=6rHgZt(fSCjZdmcB3cHAuU^LV$%d)Q6s}-c!qZM@QdG%)1XclRfF@@|{q!iYsKzX$*wQ5>LhkOBf3Xo3>to4D_THQY?g+i&Au36WIGfs@;AUDUz0`eUFcL6&>hLmW?d`~jyfS^#y&pod1M%8(?I<7tZt@4fckBmwqB4Tz#BM||>$;2^eN2sPI9=l{N-4V|h3<*@ae6G@Clpr}Zj6oNF@)Z&BU&5k*k{44kQW=0rH_Xqx0gkRz;wEb#jopGFlGtb#b+$S#srR=&HI1g>2QZPI?%%N%3R0gaHzROfQ$?e()QGHIif{xjRP;V5jT%tlQI5`Hc~2Xfc$$twhs@5Km=kho!d6b)ce1jQTvgD$r@*X&V#g}8s!7$%(7{{bq@QKQp1jl6G&2@yT~zmVz16Pkx?*P!*u#~NGZmISK%fN}!Ky)mmDF*V%1WHs#Q0t0i2TnU50gO0rExPmB7}SQ@p$uL#Wh!=f4i>hYL{;63<a;?$}1~pY8qcbtwfn97oZ-fmVq8l-~)wHWjmH5<|%u^&V8hZ$W|_{L&z=~s@#$`PBTeLG9hP>%#eMv!giNqCBD*4?JK%!psn{-kC3$3;~AFODm^qu`bdoSwC0?1Ixit9t5hh`i&z&`@6y?bIS40x;=5FuQ5$j<Bh^(!sHz%QqaIxuxqsxuP(GbN<s)SlrU%(HkBX*|(9=#UHG^G3j;2G$sr%LxLjaG^zHZ62)~tPG<e*>qI8@%Y3<-@v`}PtQPi%0UfdO{F6%a)R{D4DGJ>MxkDH8UDqB9pRk)o<H7S)&-fuge5SiFyXT;-lhsJe9Gc<tnXxoUFpb-_WV5@RqIAQTPq6_5<1fj}UQIw_L5y0hzIj#2;x`}D|8SMTR#80tFF@b$<z3b3EpcUo~0uS<GMF3Y#p8m5bdd-jP8IfDF)9WKp95=_q6zF-v09YHqI@h$sy>A!U2EOWTWB8*6-8*S5F2D1O%oZ*v>ro#qE1_Ei5fua2;_uRYWOo{AN8Ji<KXi8#U|Lf71cH>ykFjuz?aywn3Q=3qGcuucUbe-fbrSz1I9HJAYR>rACs5WcmBQd>Gq8_^`g(QW}jx*hF2q5Q~qGnchz+`*1S2~SS)1K$^c-ARBj_y4UUB9zVXQIw^IazI4ApOwj-j&c^NOJs%%<S}Z$<Rd$Egr|t9&Q0wRkX&D>t`XS)fX^=QFEJ>j<r)n9d^sf6(sA0Y|}?#2a-5GH99C&s3Jqs@#!u;{G)Kcf~uhRS=P5Jo%+PpJ>;DHDvH+OeWdEnRwzZ7uLC0=4{F|Lf~5EC%mEYO&3C+6BDt8tI0!hpyIn3AOqM~87=R1@<-$Pf@8dvrx^qxp+Oz*FsQXB(?3f*Cl3Js6LeL!b?1EXAU637xB5K`z1J!>XJ$5(sID8C}&yoJDq)aJ9U-UPh$n5k_=|!=*AHULZlO-*Q-E^hi)IC3XA?V)N5%QajBk#tCeq@SM77;OMMiFf|H|_Q5>g!(CxB1y*z>x6m@G4P`bj^BeHMDPLfzC8~CnhE+3sc*TZ5fK6XzC~CjApH|o8?MrP6`xdeLiimEXNntB}-$M&d<bGPOdfjI1bk!yKgx0c1f|zrW&YHT~WwNudHXXwvnrD0WoriqdC)?LI|4G7uHe%HpZq7F{hQW^hG!vS;R$T%>!cnc+a-lHz{;3UDw3o2j7Hoix9g-huDo7I^(ctpH#bbKGQjlY<75ukF<LQ%FX%Ne2giE{16i{_evxZ=t(3LUN6okx`$oB(a#O(t{{-vvonyUsb<PJDP1LX>6D*bVrnc{0^%`AT#zmgn8B!|ILa+bKo65J03aR^N#p^6I3iK^BzGTV!N(Cw&jblXwx~D^tr(cG3?mE>85jZ?KpF%9w{29Iv=8Ydxd6D3(=pFJaWT&JCf3W7$B=i>e5OCaXQcZ(>b`)jxLfZ<ITvBb%t!I0+po9R)P)BJ<1mncJ)X?0LM*xyMq{2!8<os~*E$9$w6NFFFX>?ItObWe!#(bYNM2AhyvG~L%&SE%JJ-{cA)TXPAr*xlV`1qq=m?7!LFpDW-}W}LLbV6)Ntu}>)?8SV(#D$$8(D6$I<6jmcD4uoJeDYccj0$_1OJEKZ#;{FY8V1}NmY>hh>lm`Yvw$Z<&iXM0}Lx62<sCbgW=DfOnLd7hj1evaZY4xfQPGR{Ew=@j#lT4CvI|$Fmvzmcy#fAenJ$qFms_&hK|h#sFO!T94XtNwN5ZiSdlA7cnDYngByoI59t&VZB5{};@R#+*t?LU91??uJHVHPs<+5T0C{FE5n6MN3Vj`sbtND}$Vj3sDd8D<eoxG$BQARv6(J#6q-~kluR9AM-goeJ6E+vlbp#R3K|dvAJFP_%G^qH5%qT4}uh87okp>&Wg9As~C3c%>eW#k3>9Gie2H8eg-^HK)SJ4?#S+jP2S*7-!DBc!6V+41w_xj-#&mEe4l%O!N)7$&%tV-@Oc|R#v6|lmd`kP!g<civ95AH8`rOD_uK3I*-lHDstlZw=9uN4^9`UmW(Rz+p~=%xxIep*7drG?{|+4Cqfu2$Bdls>Yw;74gK|ATL01xaLniwv=ly2C=K0#p61Yv;|UDo&*JNSN&ICu7&NgkemGYo<JRadk_+VuNhJ<O3GKS~x+j&YUXcX!juS8Mf8=S<neu`4}?F{=$GOQcBR@6?l#1GAY5!_~c5&$e=G8O+MO(vOZ6Iw1B3bghwq403lwAJnkAKD*eH>=6B={>`r+{@k&(AOUJ!2tXKq__(IS#?Gs?knH;p!4Q#33EFAjPC8CQRS+W-D1`9Q6Dh_WnGf{U*t6?jFvj?q;6po%oBPM52PmiUaEHH#0xi2AdFkDZ$2KSeNdWhZ0^v6cSMX-P6z$k;uda+yjR2+LwjKjCx_%6?g85SgE!#AdAigGG38>&k}U2k5KTED=$l3_muyTbR(#G~^H$i|{6V&bD$<%mK=N;zn#+14-c|9cH`2|OgHwd_Qpc51HYA6;TIy7}WhPie*z4q`qxhrjaig7HlC)I5{ZQJ{^wMx1-1jjCbOAN3uwFCnwg=Xr#F9}5PXSVHTjR!b${EA60iKi683@bc|mk+vXo0+Y>Wf>`<_0cZvS;(;TS@3%n`E{TVSc;6CgcufgQ1o!xYO&1^AcNnd|X0Vp3z8%t5A)_4|Eq04T_9`I}#zt*EtJjgdHz>eNLGXW#CAc6SIj$%v`F}>7DM2?jJI}`>O#aY)HvU_vfLeKO*n-9F1y3baVXP5#<4{{bQt!ZR)|iVUWJd(H;cfJZug)fVF~fu+(^eb+sW;loyn^}48p1*OB$L4v=(yNI!syMDyKyZR!Mb!+vBear@iy!uY<cFbq5yhp_b&%S#e^^VX}_X$iJ_)aHGcAqgx-|Mov0Ey;_~!Ygvoc@vbE9xpobB>RdQ(&<lCOfvC#rXP|BlU!`$Tv96Y=fJXb}qmbn9xK(!T#cMMbuud|6X5pv{8L`i9>p%&-KSJxI?xxEG|{NRDEu#HyS18?h`S{4?f=u{ct5Kd6u7>}?Ggh7%Mt+w;8iNQyb7r9__KLZlN`;0!#`B+KSA@0s)m4nEwHN0S6ibI5)2|LCMXcDc;3Ay3mrrS@V$=PVTmY~+itBuSth!|&0?baOWCzDsXl!wu81Ukj1?2f`406<McS*%o}+tfiXGCua?Z_Z#qCILr3GhUdPKTRZ!I>L9$FUPIeV@A@-PW@$UfxojMAya9YFRthk19^FB5#Ni$0P8FN%@WgFE+9SkcVeMwDiLh~_fsA?T>DOrb<#P}izWq5`ZI}4hj`qIu1^4TG4>BigD_~Qnu*7dW;0qi4xoa|bx!aEI0xSVs^FaBp{ea-D{KvGZ`K%z7tru~9`RT>ddnR0xPYQwBNWznFDW$B2u-`vMsKzN6_UlHfoK)LmrE|N+)EfXhNRKpQ?oM04sQ&Fmi%~80g|9|$_ZiSdEl=RX(yl&qeuC=ag?ciS|oAvxfnqB4KKU@ZlZyxKepfcef&cFNsF7ZPsj)t_gdbi>)A&-7F3q;?R={2G~<HBmk;EJJ7^(6sII%eEXx!KdY-NMrSvaS!*CeF5%k$qm1NUW)c-vv02^hahI9$B)}Y^wX$|!d-~au*mM>ke-Bynp4vgUL_M^&k>?j%!YyI4KDIj<^Gbf<oe3T@!GH013j$pFxVJYDVN;+eo-@dssRtuK#k!q0JeP+D2UQJ3aUR}7v4jy(^&y0Mf-2mma^b{UpEXW5{C<#;k&qZMl-z=(d%WabdQ(IX|O&f63f&eRzB&qUp@gGTau!cHbRxHs2(nP>aaFDr>;+&JmW;mHGg<}H;)S}EP|2hVVw>MVOk>P@aCa|Pc_UIZt+sZh9j0?8cAWPi=a9z6??>gKN(hL_9UFG8)s{Ua{mVyebeKGI)#(Uj7HDE1QBzLbex)DCPXs=FU3N6AW>KQwh6Cct-VB2p1c6h~k&KtE^BQ#VK>cToeMKyv@{jdmlew8(y(mf<%Rfmnr5S73!DnjF_`059RcZSwlP^E06mA=-yHffim+=%7dRXHq8je^;-NxG>}^n}({8Qw#$<)px?%y2ejJ+NvD&&uXovfk!!K@Jx%qn~(kWY{y$%j9h4As~D3VS_HcG|vK*N%i)bJxOK&)ck%R)3Fx*PI(vcTq{v1cb)0|T)q0G`IAi*L(fPVRS#&>aBn1n+QLNSk|hs-?lPy}+t~%QAq;I9Y*!&s#5?(cnYXylI1M)plo~19jgFk}){$}u-HTnALsT4eldSzz!eK8};o*&~ZuMk|JTK;+u93jX+-rRyF~s^TG6xjyKpxCt-`oQoPkb+@@xRfe1h2?|YZDD^y(RXPIA}UG+(TrXm*IXJJ}#$QPw)J;5F8B``*K&=#pua1FjG%r3K-F$_68LP1@oqmrX@?~l6?)$=h>m2nj+gt*DpeH-Kv^|PqIi%-D+;P_+3*<qKm^+C5Q<;;R%SaIEAfFcV?I=-#B#XTN@0n1v?7QkO=SYT9F5Un<(;AftuAzYNLABEqY{MV_h-?$(jRJDW)az@mrfYTeOQ;$BRT%jI=T2VxwUmiMASub%gsD$RER2xjW=!6<Rzrsj=<*!q0o3R0l>FgKIeb*{dxFa@mIZRR!`?M{n4w0SZ&@S5P=aCabT6X~}~DPiy;hWG94}M&LvRJ$^(w%WMv#{>feGv69<Fd%qqP(XP!K*FHa@^x9WLVI{B5QB(%wdb*o47|C8UibA}AZXhL9s;--55A~I0^QS@2`Xbt~!uK~f<cFw?-6XW>RD|yXi7#vBF7E@Q)yk^V!lXwr6`P`tI7jHLU_*-qo7y?tca^&s#E4s5_SrA%&<$#b0)eaT+|!_G1eVU@gq3I-0Ekg#Vk<nuEnPWax_|aFLkFu@?MYBOJ$!Cm)rpEW0=xLqf9^ynd!eK^433zP>G<<e#%a`P=F*EA7*08uzJ|+iz8W8w<u{*&*j$p_U=C@!X4vaGlCsc#iJ!O;MkVvRE6*r{72&ZK_z$hMCt%i;@!SNbi0gK+C6RAZ*J|o;C7tplR2pcPW`ebx#K4Dgp6*<3=4JY=(H#_*6e}``2J75b5z??)R*OEr5nW^n1|m}s0EW%Uk5w}PrqkO_*-=q04TH@uTNO-{79gG^h9E&yi1T-}F~jYzwhBpUsgfY3=c?-{2)nK7U9Zwg!`Tizy3LX;-El~=!Z|60(O}HF5bQ)Fux(9LaH2pfXiIn_3JjhVPBgiWO2RiX3e>vIJ@HIn7;z#YSoeg>t!nd@_TMkSfs%tVrNY9(l-+Sft_7RDH2yer<x^qfu{Dl^AcqA90t!U~LhuyUeO)XwWWEPTPY>m{E!ir)Pa}@eqC#ccwP68<NxDfwZdkB4GTbl*sycD=#_&MCS#1>%WSCX{trEe>j{mC_fLP>D8;C}}2jVJqpS*=|54BZI(V^`AQPHI)R_i)-+?T2>k<RCEHhW!lU3$wPRc&EQmFe_)^tO{JW+YJmSZ<Q{6$f!xNZ<XhTd<qI8{J?_kwD!F4sYK9_R^lVEVCL2{%S%Jcy1T?=O3+qD9l3@4km*bIkCU#ajSujLJZAsK$lU#WeL^>1TqZ=L#15SlZuAo0r4&3v*5`ltqKxdihe6DsT6I*g)r^ba2?AL*AlEkn)9Z;V!?$5Ku^YrarY3&hcxT*5*aIbKjo*<!-_D@0Ms!xPt`gr4Ik1N)_MF1m-sITK{MMqbJq!O$hpc2g7&NP1%&GP!5b)+;v#-{G!#^93H`WBG_6(aRG=$tFclC~HLJR5f-;-V*zjeTK%9sqD4QynpF<AM*?0pR_KJYJtX#08Y26!s<%V`?`!MkV`2c(iicJ-xe`y&c`I@+fc4=1Y5V#N%J3OB`3zeHVEp_19LG}7++G<|lowJWR^F1bnai2K~!g!Ia)Z=Wm802xLg{j|hp2l=CScQZyV#Rt{YBIsoHOHPKeys7RJN{Vu!w@qeSMo{uySUN|VLQa{8dkG4=WUHBg+@6y11wC+XcS(m3JRV0dq!o(m2|l2&pZonBiL0jbZ+<X>WykdRu8qZPI$PrkXNS8jFMPR6bqLiuF$pN3?vR`12)iA^T76fFb66I&Kp#Ly>PA`#kq8VVdGT6*6amTqxwQw;bHxMQgl{xELEfPG<(}fI}=e=JR4tSK_5D2vlmizx*mfC;8PIfJ!hd~$Ku-59orB9H!}?a<sEufC(f`sb80&~s8`i_64b|-z10xS%AxSwnojzx)F~E@=R!@NuZ?GtW4L9%m7M})TT^-JMvT|)kA0YKB<}(@_ovjV0S>@I7aA+ZtHKm9cEd*Zr0?23Q_a)ya1TGLk*&}weGLYud7z12x~9`JithHNO;@&+g@2G}=hA8=T5m7umZQ^0iV6b!j>`^Oq5+t_$ACd81-^0biXGhsCf;N`ykH?z_<^+wD!&rds?~L6)d~cGvP4()wU->tp?7`&SPS@@7|NDBvBw@A!Gm7uu&JaMWi*s!E{o->m?IBjX*Wno+^KlVxNR{G!4)3;nRq_(gd0Mv0$3by#%uEIjxmH*>6WGPaW*^>gGZh_*!YQiShs8uqZAr)ihP45vz>KtW^Qd<5Z4IRCWdHWav-4^q2zE52-a5)XvC{>7gpcK(XMzttNfYzEb>TsT5I?WgR>Cl?471!0%I^OGB)V<+LC=es-t!B{pUnP0dbCyLKgBU46Ypuqw7>C?ZDM`=O1b3YQY!O8QH~aO_M|f)dhO=Wiu8^!6d&T1==v=A<>Mu@kdR1K6(Yp6?HcYv1OGsWGs2-Irj_EO+a|FcaTQHIaR`7(V~A>SbBkC|2-Z5cyL~lvFr#;43u4E2RrnZ8As@_@-&JNHf+QmoI~*<Kf%p|ZjOvWnTyb@7hDhl2n(1rEaf{@;)dl*=}7T{7?KTt+l{W&h;<nuq*_JF3-MyyUC%V(RX^rIp^UdIl<J~K!xoL*EWTXHFt=64zLv*tX^?}7IESE$<F7sASFWTipiP!DJ7NvOt9ID2#*eBp;^WAVvv|S_ty%$@1P!yHlHo%}2hIa5=_VZBUSgz_E^oOMRJ&}JK_5bshvuYeB3gXLnC>pj72RhxY3VxXZ(2{Ylr=WR2!VEQHOE-J=h98dwt;M0<b8snkl<W`cDnzWO*kRTf@D52svuR!A>ab2D+kL8vd9*F8FMP`Fk-sg2;L$4WSqdafZ_~bjA|IWDnz<}ph{Ehg3AI;xh8H_vS|L@0vn9jNRm1L9kSSB)7ph8ER_jxg&*KLd1-kj46dJ4Lz1m!Tn|-w_ZaY{Dso+&kR#j6CA@kIp)*`YEOP$~RNfSbhnRC?*vmk(Mci!mE7rLvpoT9880C}SLbCK0OJk`SaR#9AHG29zvaziIGT08$9fPT!k}hE79W+1BS2$6LprUa$f&A4B@@1>{zf*_=hIr1?>dtcGP6Y{>=J_OcVw%mZRTta`a;Z#iBdjqn?L4i(BW}OGyP~)>0oI29g$V@RmfHAFS*4aE5&<?9iv$^HuDoIJBz2~C9W#egK<dna0$p=uf@tx?RwAWzX@CvfG0`&0awrQXiJCG9jVo}~uL;B!{S#S{^lMjHGV+vo@6jv2+LX>gHcdwvtTbMX9Pwznw_i>wXvn_|G+7HC+_-e634LWNh1?9<wf7!VXKy4`YXwQ>VOTB}c|JCs(+T6&)b}iRt*NK=)T(QZ)<d2;27o($NWShyNUBwKAa3%u1|9P$9e2ApL#^b&oD24}6bt$Fl(rBi!iE^{^2t<aSblacqnVE}W|i3hsc|y{0ow%w;b3`<i_%{$KbzG-*J5Kv;x>#I`sw_Faq$o#!y&SjRr}B+nr&F+T>S7;_)}>z&)ShsiFKeTz2^ClXvXHmackzh1giTwb-GZ5(m*5!cQQ@J-e@0$fdwY8&pv7jYT!N=VsYU$M)-<*Xmo;Yys6K8o76HyQXkNR>mW%`C+;#-o^o)zt<{^v6K47@Nmvi#=@2Rw-@JXqxu0>iP{AvPauBa7c@2>)d&0srh!8W>yu=r6J)6j^64}Y}R4YZ&Pe*^x{C-2_GJ$j!D)Y^32E!zkIq{!zF)pu<Kd`R5%T?&*mXWJcX-QB0I>iL6@D9N{j^cghKB**0d6(^3P~JwewCehg?Qx`?htL2aafy-nZcbPOBEXTQ5n?~w%jTmIndhUpWR%l-Dkz~D)e*0pV_sCxwR>X(y;kQKEL2IpGP>GScDYH&Dy+Um6JY=jML^x3QT314ZKh$ojPibff(^QycNz$jZd<s(LyvmEQlqE<#Muf90M9-A1vy`pAHmUNZghf>R7Opnhdv+38rWx#0-3ka_)9;M1<yGfPXd*Gzt}-k$(1o&x|qJZcdi)+e09|1H_Tiho7!RQDr)YO!5M}wEp+f>v!+0ozH|P(Dx-%aC3-PWTWeL&C6mt@zdor}I+o<((aR8W77a`kIqnYHRv(xU)m|95zyWL^hY<QPl_};1_LT;#Q2~(}<NHI~xbAZukFESjw2Dj(r$yLuOHvT;R|&OO&Zl*WK!vS?PHA!jgweYua%Wu1*I17BSqSeR5e3JWE*qg`$(RlEQftOECS-9UOSg;Fq-B8g;b!s*&DsvGOg%G67W~Gt)$vk#hDu%N8H1xhw^fvjl~}<Nk|b-vbJ@4ZeN5c5o}b3YFl837$^Bx->x5!X`%v(+>6R^&@4GK%`6o;UTi&J-=m`E&DQtp@S~-L7gJ~=^2xI%8ig1|#8GVR4A+<*7-<-wEpQnK2<qthG1Ae@@_!`*_51^bAS%8Sa7m>~V*6>LfIIT<3*32^*%sRuNWp*}C23<FR0OWbXnB_x^R?COuAoc{|SbAOcI<0p^T3TsQzK6v~rb(H%xRR`RX`3S0xwizcuHO6q*tbrI{E>-d=l5PTcDWSPnQzm;0u>%vAM}<sVoDKrfG?Y;f%0u8cxj_s*o*(9GQEViv(Zhc>IOfN1v6JN4ujan<Z9-ylp`7gOJ<2=nO_JVCJ@3e8&e*3zD?p?odIbhEW{hqi%LewC(+(7Tj^L|RR8m$M`;i9hGI<+{ftsZX!`7&Lh_G~3ZgpW;UUl&<v!&n5gV)a(n7iSPJ1KdG@g?!46#lDhs35^rqE>k&agB{?r=_dru{=%GA`yuRGU<HZ0Z+<LxWT3>FENd(D_;7yvPh_eOq+hvd$GpRs4;uKJeW%1gL^0UgpSg12c79Q$OhMT(JmAy4(?&B!!dzrX&5ia`}Z$w%7VH7rx!$XOh4rBuKgjMR)m((AHt!*3p~G630b)9Cria?00=wo$?xZI5SzPUef#netPdueI0OzmD7!zD@d2KOISQNHxml;5Bt}g#PqaL@j}hM>g)}gq)aU-<IK8t8GVsLG0s{ZRn$vwSZ{!F>az7xa=)O?U3<a==t1~@p;9Il`wjES?cI@X@tbN!Bdfa;C7y(@R&OakSUVrSc0L<~V%v+aOzntf@NuqABCIm2PF0R{W}JSg2F)F;vp?a+*6K6#X9g35ifw;lN0l)*m(+MGA5f6)#<bIga7*0bpxBuo8Y}w?qY}t3F~1e%qwsbEbKeTwBh5kt&Y|4*e=59iQtMJqv%k!I$*6gQX%W7^Z5>MI$2sA4XF)fVYON8TrP%7l6}XT<1(PUs9unyr>Q2{QGxRxFE@!#m?r<Ip_bXBljAdtP39(+986clPMq0XJyn|lr79^mQ+ov-aNGPEhUw1B&|M;;GU+4K_W?+v`1L}=1DN)(6d6mDPFd?fQ22YS{bq52RGu2>>BN&owrXzgrqAxEETNXDqdQb_dJ-4O?BT_4_J3JTQZpu+JuFJQia4@c{{P`SgUd`m&Y;iWnS}XL;N-<BJTQbzdGQ+JI&knmcDs4oxp?^a*)IgEZjawF(013x}je#!Fgsjy!!EhK151#6(9O*Gq%+H6EUS8RvZL`u)70KeU8N0A|kNsT$!jLEMY1vVMUfe(&JOJBh&|>m6hU(gNn3WI(LqWZ-Y~xm7K9BDy*IMA>-nTmSmvNvKk_UPFAcBNDXOV_Sxb;3#y>L7s&irMd1;~G>_u!B5Q+rho?%iW($49Q7ymE>Zn|tQGQSv8tlF?e5R4jh?05ow>fB<;cpt4LOCO-vKzcBb`|8jYS#~)jJREL9GhIWzIi!gAmg7ZQ=uFMMn;Y5sylSBG0O0g!+N?vL8GAW_=E7%dm5s1K0Kl7eoz-9Ol<b)?|+z=|nj0V%pfR00sz4)3ov{asUnQ=Qn0z)POB!zQuwm$*jLHY-EFx|ojp!Y&^H0*@c`x<}!xo)?v8Cn1ehvm+E=PfuBcJF-fqh>SJT<WsJB>HfgJ}SN)>FL;rCN8}a`}1DcnUGrqtwES7N;}*s5Gl&zgkU?wv=ujot)?X>!8ZFu8xD`+wLa$Cwl$KK0dsnXZd^k7!O4R9Q(iPxq4oF)hUx5W3-Q{3Rn}BVD>i06?3>I!ko1QX9ZTNZSYK>7g-OX&k=o6f+_z)#kOoIE=`CF@tLu87x4w`1SIvnalzFo>3jqqT1rU920w#jShEb`xL@G}crBO^yO8CM~Xl;tW66AbDZm=_zU1^Fq$2|oLro$F&hXd5wp3tb{(WCQ{z!x(<k3%>MIZN6RAgS#Gvxa^WxP$i$$$47^obxYb{f!%hA_y%7)!RzQ*Sjk|8wgR4>f0$xIZR6mWV=+~u?s1!miHZDI}rl>%q^%#3k;9mb_mm6s?jC?D^T<^2=pXn#jN%R*&ep<3mlf<?~#Y<4%26-Ci(nR;^A2FO;XSFUK4-ZC3B|E4av#{(C;JQMiU?We!M+3)q*U%@}}l7(CN#n^h>k7Y^M?-juASaCmiu%g~gD9w)3`}Ma~aqmI7rr9LBd~ypukc;tPViVwiupTgGO_Te9FZR#idaN=h0Wp1?#I8hGzKs_OtTuVU~ExsZki(dO?tcqzw5l*F>u5H41U=e}o+InCHppf5L7fCHoN$a&ehDM}BQ>xWuTRYi>)*ZU6P%IwDPz%BF;@Ioh=sM=5R=~-ss3=Ixe=`CsuiQCu6iXygJi9oJaSA6x_O3aY(>xM<gaKkSuni?BPdRzBza`WRz8URo#e{!k2Pr;e7pwZ%NEdngFtt;V*jNB~6w490n)7Rgn*Cy-Yi$GAc^R3JAZg7>H@Gzuxb(cA*aU|kei^W7<o+T@wI6DX+BDHW+JzFx#gYGt^gP_F*r=%~DMTIJLo@B)aLmwxSN~7lAJBFW;|4(8#mz6D?{TIl~Z3o_w4~EAm)vUNjv9>u36nv>V+gDrvbvVOXTU@f85+>iqVRr?-SV}GAa|jk{nvq6xy5Q?szQQt)n|&7o71~VNb9#`i*bQ2{j!2iZI7Lnxz;+xo0f{FJ_aGuY{AW;BHH{!~8@OsTKUrO5s6k(5voa?M2_^ZBp<O#v)N$g0N1cD@l7`#_gX_wgY0T(dr-iBkwEIEYhX(y*6B%;AN5wL^0nYmssfd%L*Xc87UVeY`e77&<y~Z=GMcJfL(-6!}>Nf|vUTkvcmXp^^R+ZW83b#uJ>P(+eg9-rNvbEn7W#pj_XOzcS4ISib`5Vxsuhyk)Ugm^SX1Z~VE;WT>afb4zy*#g2neza@a7i<_#+Z<)HMF`ftoxFmFv+7k%~KPL5Tpv6o8>sAVYW}Y>5o#~i6BC=c9f|@8XYdSmwru6nFfIA_Imz}lq&(o=s-laUyx1a!UOH9J5z6?ON!|WynxTw3fYLnTPkxMO4nH18~4em@y#aW(y`41z1OWfjx2<=*>RXlDvAL<f$X7;ygf$K^fgNKI#6R<&SH0Nx605V;X+LBP)gqnae{#J(FtwK`97_{*p7cGnzM@y7Zl*y@|VK=Du#saMiVaku#VUW_@0*#UI;k4)UnWr4!t?w^&&%NAC3}8dFhoi;hw1#MPFwz(W}A^LLH1Ua(qTPbvU3uD1ZBVf*RKzd6|T%lQU6wNIX<H^WsO>DUSUc-GEnOd9EH)nzL?y@V!4YErphQAQP^@14$@pBkVtHCW%g9IG$Wi61D*Tgl|}DtOsF(2S_u2D$x-%Ci3)2$iqIdK<Nps;sfB?+sPJgAKeVpvtx1)q#!@2iu9wpWZrMSSu4&HiJXjNu9(^MO3C#^`zNE>98AC4p_ODbn|K;jPJS4ns?YB7vLI2JaJktN0b>Ih(+k`a#l8b_bFb*|i4dC0j~w0GI3u=n*lBLz0}n_>0X&Qz%<b{GQ}}2EpHzNf^6taPv9&5r{k$<s|BmeAO|`ma`#H%;`EDB)nkq=~hr;4dc6@|)hmhEg3a-kmt>*YA%U@w0xN87Bx%5+Wc&DlCIVP?dv)zY}`i=`hF}Ou%eN7%;$|a)nbI0Yf@b(Ixs%yibOtQZQnW?8l-Ebfr)5Q|N#6hf3ICGEfm$9Zp4NrKgMD1em1QboXTuSu%&sfcHyx9GLNUDq!^)7uKKb*nBV?2>P6RLfO`$<7jSkrb#=7b!>0#ZRIitP<jkE3Qf5jHOEKZv9nl`%Lu9a=_m$jiTXaz$M4{6(i+RCemJ`+fW>K%mth;VP?F=(%)OS^&fQZyP)7k<Uqlv=bz!9^!-7N%5%Z)l;(rYe9l;q|AjJy-$1Hkfl1uNHhRVh`Ym;1J3pR{wWCw@~Vjanity;`Ps^2`O#U*i4lrYY0CDr1dFa0kzkFYcqk@!rIdcy=`McfoB?4&f3BCXh^eFHa-v)N=#-3s;J~YyqBroMSs4;Cr~@8&of3-(!|6d^!K=dcd61l&C>K>7nTZ>pgq#6^lSw2<t^FeVgU{8_7<huh{jdZdes~`-x_P<2QI=)l32NwNTNCLMvAzGd*&=q_bh4lGu^zCQl<%8o!)tfJjW3A}OI;Kj7Crwm5#GmWVWH;~#JlJWc(J~PXg~`Rv`U~iE7w1lekMp_rhy|FY%LxL1I|VIq8yEnGuxS$(<Ca3qNs?TES-~~ggoRyWS*1!r02zOqySfsJ(TE3dECn5MdxE$OCakN+l<8HsXK9!k%L1@(m!NGiuYzk=)a|myGonX_BWo3N^I?w!ufPHJH%>h%9jlKf!*jTA`hfUbw4t&E?tPYT*Z|@i9WwZD>jxxr2h--OfXF`o5~n)l*CKh$-b0);<*xZ0AzgQZ=-w@E7o2#OZ8FKyMRe6K?ML6?db!Rv2ET@eg5KT4UFE9Al=&b=G@9}srZ6!Si*Yt5wXwhjVYh6B~7Z(GQ`zzpKfI*R&^stN3l4A(n^Zu6X45mz)ocuKQgX?dg3;D#&&v`QEME%<>g){iHy0Ce8)`TDHJPeZ7m62P=&KzD17UV5NW^)RdVfT+)motjE>?BD-xB_l2(N{`1+CGc0Oy9l5Kb`6>`G#2W5*dNsnzV8G7;oEKmRnt1832x%LClFmNSSRdgUjM{OQP-d-A$<U|_n>d;41<kg&viOyEZfu+Wo#@1Rly`QTjTgtu*qI)^U3Db9)K>a>;*`i)JLnZc)?SN9^{>2?=di+qpy|j`!zPdH7g`K0bldob#^M=az*s6cA$tf*U>lh};7Z2Y)S48cS_^oMfwUNH44GhM#2UiYqBs3E?UkFr*HHok<=}vsZiWo+ym^>7qf(M}<)nQKKPaeZZA=4u7_FI)RE&5E(9NUVS4A#~D(11x<Kr{%9)Xa6@+f~B?8Bnmwk`>0%hL!2&3=50A4;yN<uvZgKWaCorrO`B2)K#m=pOw8|b#;TO`T*cHJxI2oI4}N|3c+AcZHkc%8hmF8w{<H7tddjw2QbzBNidLqPeTMLSlmf?oa8cL!)@+?YLhO$t>-+os|yN2Ea|wx>%An&qyTsPH=nv(3{|oJY1KNSE6d5d!);&+$YL(YGyA`csRz}XQ%r>?`OIR-DkqRUynJ|JD&)ab(S;bvAqr|$if~N|vCZT1u(=tb9!w0H*NV@jWtKH-ULZdl1r`2}lwr>XL0va&wT=OH0Zp(@!cEsl?2Q4Od(me$g8jA#b0gbN%&<bWw(J_qKyNS1B<}BBY$jOJ``$_xd+rF?c@qxH>h?9OnNsDCF=mG&8HR=&Ox&n%sQkja>2UNN9nS64mo)G>oKbb6PDo-k+vDL_PnGc}6Hj|6JYqIL=1cU`KW2H);^MQ_^0Jc2^Ru%-U@xr3syu)gB+zu-B(x?*TDi+zJLE8NO)t8r@D~Yt$@ZA%iGKKyCi_qylJb~&dsWLBv;3X{FIWtq+Vm6j;S*A_fyn&>igFngebY|;hd}`Ntl2mAs>mceT?dKiV}$A)JAZvy`4d(TEMJ4U=zVoAU;KG7-tQI?N9fZ3k_d0+h_H#ahMP>Zp;fbBGe`~z+9&$lu=u?Ch@%Bn1|E7C7&Scn^I9xMK~)02Z$Xds2TiigDPN9N__Sn6YUI#oF9V9fa<KlEvoO#|*`%K~ia40`HiP>1L?<gW(BY2Ha1R8ivr@a(PFEQGqYFZ_st)!Ce^82#jnjt~8Uk@-KOHd$MALD$Fvz)GJg!2L65JYG(-9PqZ)c03aOOhwF)OY@!qUV4aPWJIR}{dj00$S46-*{UtPYher>N$Cpa<eZ_hZSfwUH4m3K%#7_>ucW<=UKp`O_#3*q`kQa#K&0(vVQ1_Bd5@a;qU@rqHzf4TG@0_{MEL=nj1EA@4CVz9^4Fp8*o|6*5E~eCIh!din=Hlw2*hWqPrx+xj++G8FPubtSDKrt07$R(?(yDNTd;AI<02q~njV2V6s#NK0st9Ihzm4-<sxI8+8rm|v_Vg&oMg8qiuvHw^OTBCm>Ovotar^aq+E>v8;f=Xoipn(8`SBT@nvF?b{PGHp<A4eJ#8b<iUT(~m+k(j@tvu0XCG@IVvN`xoYc+*tJkQ5%qUAOgQB*A!?U3xbm#nDQH6FxYGm&ZIBmK5_pDG&os=pAJwF!6sM(Gpt6y^-gS2M1BzY(RW9QAksu*exMEz#$>n%&-5Br97su%7;l1*nCj=k&(x5P3u`E<k;?eFQcRdCiO&tPso>l){ihExYv#RFV$@P6^KTC=1}|}POy)daw4HB|^qN3TqFzJR)sb7$rc274Z@f4mv~?9vwzRS5J#$Rc=u|Qr!+36Q1yl+E*ggwQH)lIk$Wt8I`H9cD-rd)zkAT}S_o<cN{@dXv=cosN&N?MJPg{S^%kRl6VwcTX?G1As_i#R<|D<Q{Xo#>gf{JMNCO6ZHMh7r~IFI-~&a$3BdbYn-CQ>A?x&!p<uGqVR9P$xK-FSJDPmjQKXniB8OU495_`zkNGh#Y3vIMX|RR)-5j?E*>yy5XqLJdN?4FvEjc9YM?<BaCxIz-Oke&OzVZ~DNPFZ#1aeDknpJ`8C}BsdSNn4TO?dVxp|r>zzsGZ5vCQAx54u5I(6dG!~Je)nzcDSd#-l6jL%Mh;8;p_xj|pb{zuYsQ8mzBr34zPf)r4+n>=V)r1`-yaEK)0`yV<{hYBY4(*;Eq`N@b2eShV&eQn;Gk7hKVgMu97mS2nZGCc6TBaG2-JiKveNqxOOShAfq2u3U_Wzj)%1N1*yQR&hoUvN+@(%7B7_Qpx1n&3p)be6I~Upw+56%|Z&s-3lrKJ3(ABM#8tC)s)COTijbe*;Zy`UH!T#^-i*~Ylnnv-mVqS}Eq8sh0!a|7WW5I*>^ZE(DzFtQjxx>4&ybHU`+vb?u14Vk_Wy(s~^FgLQ!G})UIThEAhC=U%-M3aU#90%WdT^U+&;-Udd`~fWQO93&=}Ro$Lv4fY_@;rQ?4!z)9tn<?0hL(gw&|0KNX0UpBC5=6CGg#>&$HSUXkJ}8pJ+HCa=}gzCB<g$7PS*LVL2&4qOh9v&a<WA0?^Q`N!0h#3dPjGC(nRyVd)f!Ccj~&YANXa0-*&N79GAncpxIRmv#?hAFkDMEnGi_Lqv2I9aj>Prh^G#S?wg@3_izn{#~f)wA<dX%MUm}VVyBh#NH5*8T=`=w)H_*y^%3e#(A_^7;LIcG7<)LT9tt_p<A%9ZlYSA!1ajK_DocIfeIH`pd=?qi*hCrI_IFub0VGG*&?HN(3RSzZ$6TU0t-!YrU^rFb^bgPd5kqU#Js0CscJgaFVC4dKD&|%A6X0Odped->2gV@RLt<UPs_lrySx7Ch8o63w7|(PB+bO;>RUsG6_Su8XO#RJWUD5!YaBKUf=9rjfO8b(57ama(>`tC#PnTgOO3>7S6FTu;&xQ6_Zh*MX3hj;l*5Gd6-2uiNxUxkxQ%{apve!@C%t(ufCD)qH?;#=plrsKCmjVT1t&r7^27RVBwQkj2%!fd;gxz=x8esqf+}z$=HSwP0*ZxSv-6{-lK<DP)b!-GE}zb2ZZ2!+#!{`l_P(3%i}1mo5K37#$22#T6as_8GrD=)`yTEr*QZczr`YR!(`-RFWE}vN?aQ;NZSF6w#$b5`kFIrNUW<#o?oWPe-WFU)buW)6%dXp^n%8&bBNy}r;`8G2WAXed<Q)mIiaqBsloEzH|3^vrf;C4Eu?Iw(BIRQ_ri$<9eF?f5H({`yDA+?%hE}-+?k9lpUL@<kYYqY1O6Wo<7ZL7^qJI~g8N+VZUh#C!(mf2$whMc)R;S;eb})!qerlk*lO~8mB3kS+u|41&Hfg}O9DoBN19Z_G;Bg#b`6rb#SP?NwN2C}vSz>o#Ok;urOb5_IOF0(s7TaNkDr6-)>F%jjEl$s1cadkyE{wr*aJuS}hQ`4gQyfaq^qG=K`;{h9d~6JbA~@|WCx^I$j+XZWStco39x3HF)Z<bV4{10-(d?H1soGQyQevJmfZqkk02EFQ3?1B08h;Dmmcr+G{=G4vacd(LhGS%bG`;)RYB!ih&K^q1-NCP_Kc9ZMvp9&>k;a;>DLuq2*?9#7dq4kqi=)onq!$SS7d<T4pB8P?P^HH5>&|#8heMM1{Uc>Biv&T16MEphZeuE+gZa@$VDl96CSsAF=`S>g0E)neUSML0$DQMng+s;<en`myFJ$h=sL?Jlw}L|)GM+ILlZNtDHeis0tAjpF2XjduCgIS!sMai=#LfQejA5?Ph(4NuDo3mkla%jR96Fvz>%i~ZtCaX{$Nnz+syd)~&b~?St7_oSiDt0_n#kl3tqNxeYZk{s0-bz*TL|W4r*jy^cSk_=iwJMO*B-!sh)zi502KmF5V}I@LUp)-MBmIA#Suz@u|D)up%3k0{lp)YOy<h0zwdcS*4aJ_gC7>;B4KCh@`{bpmO1dz5Q2NkHa%X4H(e6;9W;CW`_vz!khIdyOFS2Om;oZ8=__vhZN6paRN7Ld<AltogdZ^81V0ZVSx}@H$sHTl19xQ*_@|N>GD<w-IZv2tOD<!OVt0a6yb-%sXn8(WjAZ{gdtR~IwQOK|D<L5VDHrjpi(!h%4@Zv|Yj{tii7wns)?muGdqsHuG`s3Ep)ljoB-#d2?J?Y3QpAl~EwUt9X(B{)tg<GDN?GwA*Sr9a_MsV6pq9>x4s-12C|4}F5VS5$l#ofLQXw&tn|oQhh`y+7wAZE;y&aa@y|rvLYX4nMsL7(3LVb%OwDSH>uvK$@;i^`dr{uswC4LiM&fC}_pMqr=K>v~T&UydHVl<^dTo%qWBS{~I=fg>D!@-_Bu!1jWY~bZhftd{!5!P%MMo6&t5K5?)r6O=EM4ia-0XYVvdYs#uC|h(94-bmVA=Nnn4sDXSBG>^IltDuh;QIbC`xhhWLjWHt5@T&3Y>W1h93bHAr}lN(P-6x}m~^q&m;HzXpW*4N^2{ujGjRe8cLHo?B)Y7Cek<zz`DN7lctk`F8vUE+bkA$}u9fI(q>tv@qbD>6OMii8J~bg0qpf}Rs)ln63RG#;J4GLjMU&#UaO;$@Y%cUJu3yvHUl<OCL4&X1wg8XgUy}>TkoC5uE!Y0sKTv3{gpj~<U^Y*Zr`VFxjKhPy4V%L+q}&KIr;!OGe96pOXdq*z+@G!paD2X%8t8Vq$DY9HnX_WT{xYgcqj$A9He%o}7c}^60eJ7Y)4jO@A4!td)Zd*P4zF<ls^zLs;wZA9!&o1yy$$9dQs#4vFI9AtEUZ_9NilEfPU<o%|HPc2hOq70&|6b+h6jiIDSzEjkKgE#7jT&7E8cAve?Kl`>8LR*?g3|Lcle?y;<CzLcZ@mVaUwzev0;Di=BNC-9+9>Cdi-j>&W5+?Qk4+W=75i~`1g-tiKA)pSD<)2NCc>jYl|$PDG&Bxmy6q_$zV63JyB75Wusz^^$0`<smq1;rwm>=@6l{6wR)xuVpR(DCs;D{bwNA}QyUd^!Z~o@iW~%dO;G-HcBhEYvgQKLL*EQ7Y6NFjBt1pkJ)x}#x-={MG&3JOp-cybK1#0Ys0M!4hD-Z3+PHsqJIeuAhZn=wb`bZG+W2D9vr>bc>FErt8dOU=(iYx<wzO5Icw?d%1A-u>0h@fIYU=RW@AgLljREouO|StgeU}|0Pk;%-E+<t%`vo)uq&CR%;ozf#id9x832&YJ{qYBE><}<u4bSpO#gO(h<psypum*=*psB2ln!aqBTCx;Yk04W9JLaC!Y$l|#=}RgbjRF@#ZG6*Fng2gtCkEYG!;BCON#Lx|&=b(D_uG0RBhs9wK6W~fFi%dptmc6;BI7AAENS3a)V6c7)c0s7U?%aKRYwRc;I5AT!2N_j)d}?(L_Gzw@1AnT?6Nx|8VL_y=W1egwn>>va)cv3pCE`ta&zIxN|R;KnyGo0AiyS%vXEEc7fBuB=`Nk2Td=!?i@=MzSEGiV)=P@ISW7+~D7QXrpfYsOwwRXLSY{Mnmt$cGW$*&_az7Je6HOwz9=v69rFr0#@#o9%55>GEx+S|4Kaf(h84cl{L4|+o6f>~&06^XntG>`^R|u8=GgOAX#t4vW3if-vTD3C4r5HySu&!1vC=Bc|g3~U2+ElyB!Gunrmk!$A!oV-p#K~=p-=OuEpf9rZ>FWhL`U_UM^%HW|JgJ<s%`a2OyeHDQY^9QO?&MhC=H%bbceRaL?Kl7TVc|MhIwyn!ulH%@n1cWi0EbzHu~Ti0%+C>v#47(|HNq7LL*McnV9=;oNF0in*_IL2@*_N+E!uQv8EUhu)~Aw6C}~IW_qAM8<Dm&6Z_yaS5<>L!kPAqOW&|czS|g@vy<A(*mO!BGfP8H>J5w7~NbTxEzKN%r1lf#8B<Q7+GKJ=Kpnn!|={w~bYMCYCVis5Cw|a*59kf(xGzx6c2(0JUZBWW4Ll}tJy9g!aj7|efy~Hqi@=QCZl%E|TR_T!p%S36s>{kPm-<^z!_$IHY;BrSwj6QOylvESrZ5k7zy76Q7oU1*#7=lktI?=GvL7!D*=!7&y(VwwowkE8(PH~n)Vi5U)M!Cl-{D*+-NccJWu(81ZA;2IlHoodNsXtZzF*N{Y#Dc(J(ov0}h`$u!PKu|xL>Gxb#1JN&rLJ#AO(&SsEnW<?0>Q*RAIXzzrVAr=r05G$hGi$orr$Y%f#NelM8Om5);b%8Xpi<N7iVRw&fp!Hw^I`EAW?rv&@1{Y(msdn-l+#W++H5QqXX@#&sq>bq)%1g%r%HH^ye++mR>36w0LQ-D5RWbn?ZaPN#BP-os(H|%$Z0Xru)zfbeR2N=H5-%mRt<MdbwC+0DZV&;bt9Lav|OejeMFzPiBEuEuHHVRGEOeC5%-G%zOgCU<VRcK}iJY_MSAda$12h5Le~AV>s*(<YJ$q0~l^ihzI*rliJYsN2_63z=Ck=<JA7(A|m)g9QI$C6ARUe>a0=k(g(gv_Lw^;X+$!Zj6N+@R>4Pc#LZCBO|7STJHyzB`R@dRn<ji3^MnQcdha6EZDhDlAu#Em-!d%up(8=Ye7PCG!B8-9T_rKMv9)`kba*0XIjo;Lbvkl<SJ|mljbX+(BDKR@i0j2ji~caOtJ{5AJC+i`P#0j^1f2JBCQobZb7VC((NV1JPBdBKbYL``C)culFK7T!fqONTich=~P8`UGxmbhNg_2~^F3_QsH(N4=RcrunhC&7`zIvGilSfuMhxJ0N6FC*1_=;NO5qu(X-lqIWAM>8(L0rDPh1m4U=WB+LmKx(+aDV55w_EC@ozVKyOk-w1vsLXC_f39$UdJnoGKa}um8g;X;`Od<MwG**5YEUuXzV2bS+BO6(oE-k<DjzO6yQq0*|*#2v=roKp4=G^>Z=gCu;A?t5idY6h(-43$C#~EKnW2*j|>Y?=%!SHr`zU0y_?dbQVm@zySn$VQXao2MjD!Mx}`xKsq+4*nMMt!tVQ9Y9jWJ>5)HEVlt&Gl2=v@4%q6_TIpR6TeM09CqU2>tKqU%1bnFI3lWp=r@v46l?)FF~R8N6XQ~;=YIWw2=SSyxC550iQ>%U1KJHvSl6cF<1`74gI90<(NKqsYe8Koh>p<_*8+wz5~#pr@BMzxNGngxG8u|kmCT#T~(91y4AdShAk3eazIKmCDCBXz%ls<SWn)1_n&F0my?-x&@b=YW*Ooc(~Sfd%dqxm?%Oz8=%U@*)*U@kKX5F@O+H<N*fFo9^lI#853w9`6pB-r@@3QZJ;QQSo|^>-3%dBZ=f@J>?D6#21ZlEFSOn^`kl0^pHm&Qjk|>e95g6w2I{8sRU4@@y{Sc^dC@U<!ePNUIUpe<jo)lDBJ5Hw55oNjyl^ObYE*E1+fcW=q~8d00AX<b#G`2J)nRJuL<E6`yUb^-Iz*DTJdK>6;7`c`h2ld=3TM^?IJZDAYui&0n|>q42yB^gd{bv6&wH`#-_RQ%rk-?z><yk*1fTe3t0&td$1H>3qGQY$sO}P(=d+y%Tz*GO3A36pe^YLxdvnK4H;-d;37X0G$yL+Q1DK`D7GZFe=9TAeEVise9N!bEF~tZ#+fR#sc;x8_k9rhkzWg4*2fKcMtz`KJ_~@L%X&0C*dTqHC_q!6xt6V$#I*`u##Wd#U?0+0(!2D;_tzj!I0W))#2WrC^{#<ExEdl_5+h03HEoJ=o7oQt8*q8sUT7>jW5tDkMd+ZI{{d2J+$e=V=qoNpJ+(WQn>(9b=JEo=PgU&fPUKqno!FC1t>=pT+mNAy=@_6Jb51v#Vwpnuk4%UJe{P`dCF03{Cwt)8f8zSrX2sZdIIoNF2|hlDgeb)J30n28g&zwYyun+r@&|MuwqL7Qk##9DoN<fetqXZv1hp8WH5~n@-COQ6BDxW2kF=6_h5Xn0W5(;@Qj0{>1k$qQzh(K`D7tpYGO%Pnc+LJAUA&Qzd3T~=D8wXz?wJDCV`}&VqXq;bAx{ouEZpBInt1s@rfESgf$;Brjd~3eanNQ_4DvrBTx>5;6!&Myi@tB0`0?ZT!0Wx6x>#gB28eFAqxLbjyeh-MAdpT^)4B#?hF2b~X^HeYmRl1QH?-dDr?FeT-vQhzvz$eJ<wgC3kyCm7wHk9z+Y*OQ8E97LhH!`$jXnABo;BsjsfW7MOKKf#Ej4lKz5uGY8Q~Aoj!GEGH<W=nV@uwg)hXm<tR86xWM^2k>Mx=8zto`N&Jh(ddl#_&J3Qqy2U6NV21pA~iKd6$M<S*XQ*bOwG$-5?R{l&@%jz1=oQtIC6oAqWlZh>r+a?+KH0yCypn--7Z}h(dHfS$ge3&CN_DX^tI;5NoGC@w93E-YoT~+34J*3)XX6r&=p|lKI$jt#dV3gCqgt^xed;%xzk=UkrPrdw%FlViKUWts713p<dJ;vMA&P*x?X>v*M^pB3);Ug6Bpv2@~>BfgR$2nabAw`0G!WIlfK=1H#gI0tkZqY6jtxbf*cF)YF(V#|Z-p<MOHpX?!h>=ES4zLHSIdKa5JQXFNwU2i4NRwH6HK)fyHO0~<Z#k3+(4<sc78E)$=EDVia0I$hIXp(-PN=2>aI;~G_`+ZB_5&*6pazGR41$48XlY0wVnswdl<+?qRT~N4i2STL;pb9CQKghJrIaG0+-YxjTZj*1j1A8aLVyF~1HS`}Az*77obhY*n<|J6Zq<A7Ns%d<m>`(7F-cV>Vq-U21_O*q+4yO0%xJ>qhY!=5su@WJo$3Z-n;+(c$Wcf@*jY`VYksJR@X3G}b1vm53&m}UCaPjl4<p|WtA%-+EL76moR&(6MuduO-!=<QRmNK@;~7)cq?m?dGcv3$t{C;17wupy=uD0EXbg=*@vb$FM#F-6lZDQh$Jq2kbw!#X4w?pOazYx%1f#+Q)~cbQ5oM^AzG-CM1cV>|#(mzH%huS`Ke*rH>g$&rJzt)wZk0C}NiVkZ4yGWC^Ydk+x@D8hv6GDn(V3M`l-3wvc=$xj&*Y#X&ESbe$In$I6nfmS)gf%MV>`I=IoZu6^Y+`9Ey8ZR?cO&TUHkHT=nV4gvbE_Xmcc+5q^cn&xl0N)J6<QF_k+$wcmK}vL5I5TFv_?aS>;RUoIO(Ded(aP)Cgb0_jV-(g$yD1?DC&C>XUHabN}u^c5V32x$}k+78Dl^jaI>d+c*#pNJ&P!w;r}Bfttl6)0&il(OHXwL&L$NHEG_HmHgr|JCx7K3vOw<;DJssgi0(k;-d`nVSw>bfdUN;RSPSFBP2+;B208VQE1NT0W;?%GXa8#2L~Jsi35=d!5}!1W@eR%*g2Imv3FcWpPYk~`>5B00yvOu+KNE~1{o|e*e;B<;zwPUQ1X-B#f~%|e7wybnC9l~|L8*8vw3X)+PyKhTD%YztIpkjFw%8|pMB@fUuNGsYp6St{66I0mdF3^mW|u?)L26MV$;cF;+ZHyh5i@cbH~oD)K)i!pv&er_rJAAUiQWt+J9{r<AeLs-@@hQk5IQ+uKOPGd_)QLSw{VS?k)S{$IjB<$M@uRzvca`<aX*EUDR#ot{r?2zKrbt-g$jrhWVYLzpiBd=aD_SdmE#44l-m1<w)j&ka^#Kd++Du!+-mngU{|R<MXFcM)}=uU3+V<KL^<zD~u1F+2e!D&gDWU*)dYC+!kAQ{B4i9-TLY}gfQwt*setVVT9e=?;*#_Q!+VvzsJ2B=5R$Htf9xjLWrART<`7HFFCfIJ3}Oi3EBKCJ36;)DZvN-c{jU`3+G6tGN(>!Qiv%+;+b^9bi#DfM3~5Q*#L3o#?xDIh>O$^Z;FT<#lt#UnUH}odw!r=V>3kLLjnpT8i~t8qb#Qiw21(Ls*%meW>Q8rfTn6>qhkXCq?5$t&+OR$b~`B7vB#G7+u1p0Ok1`>o&Z^5QnG&CXKTtJoy)F3F0*6LrF@LRxX*GoQ5HDJkYAMRq~#cVSOL3^G-4XD*YNFj#0Mb~F_pPv&JK||qiCOHvb1u=D3K{L1{kW^8<%yk4G4E>HK2+FHo+zdPyo}ADo17l0+IljgOE`V4vVB54Auk?OvmO!qaPRyl73u11CTHvN^*e{gm6A^0u3Hcrehrh;ebX+Dw*dzG?h!Fa`E77B1DLA0mj3D@u+}8Fq?`6$98o1z-%xd1n{U-@Ngy+pa2^xSO+&lrvmy^I`I0n;RS#IvY>(iJoo?s@pO!6DwPWqqQL;dfPf6<(vaC`yyC&pSgs2NjqB2J=?@Qt_KEQW<M|HI<s)Us10$Ic4h6?ub_=c9Xe7LI&|u+!BT*sYWLkcRjCepQAB{)FGa&-Uv+-OP4CvAvA)E@242Xu)p%9@0a)q;*U{T?LL{Sk^@!){zAbIUpy39wTVF7)3NGcv3JU&D^9Lq<A<AI@2*?2aU3+E(=#)GqQ@qk7u9T^FjPNu_yoDKKiQ31htXhJ-h&c#OsiADoNV|hT*Y0J=(o=V4euyi+PFe2<KFdm(W)FdT=QZNEXK_RgX6A}f*B)R4wQdF`bS{)kIJ+RyBI0D|PZgOtDH(?6e)DQ|pTvT->z87GQy8YC#jE<bMPTZfqUbwL*PD=oH*}qE3*}~PjC}b(wfGie`=r3_O7;f#?xBwVoGp{e~Rp(maE3bUp`h1!D$!JOUR^6X>M5dDZs@-=jvx{(5KGq2<j2c*<@Ow`qM@*tOI)+7vj8uj!EuazkKPeeqS#@So(Ycx&m<xLm+_&8?wswKNB%4)kDjxUhfW(0abTf30%iG@{z4hV8=-+!#wPNA2WcH5?{3L>N@xkWibS}vY+bPBrYlld~UEfIsI?9#nd>;exxsoIaG;hQvZ}(wa8;H9NaJ#Jf-X-LPzRzD@b9+c<LNz*PS13V~1ym3*jY+Gw&UFdl+$pJ7NHs8z+YkPG)qO2c^pS<&v+no0GgK*|vZe3b>fY2)ArU~bkSa(UBuTPhqTA|^_4(t{S5>cK@V!cn4!y05dSRqdxNIHC71CiFX*#MJjmD(WY$6u9D59Vi3ZX^F(7?S0tVN&^%`h=gsPJIIANo6}ps1Lbcp#x16b)m4DiJb_{99~_oaEjJ%GLTeZkxF2V~o-axYVPjiU3i&y}KFl5lmSW{XuRonc1t}pC133N2lAiMW+7bviA>y?4_ZP?Ha<k&OL<suf2I9rflPpJ~Dq?3yj`5ju%Lz?(jY7z)`pf2Q7?pfNq(;!R_6>9P>K(=V$-!xq3Y6u}E}s=+HsZbSBIL2b<n9h@{uW`1Nfn6qeZ*Wf6w-nJcl6!u@>M^C!}&I_E^8Efqrjw+Xp6)BlSb!nVM|!I>ztm?$D?Miz6bS}4ZlVIEINqse5I8BKj=Y@&3g(@Uqq5`2YPIgv6eeTp$>Y+}|$#9mfWLsh9{{?hG~*s=}(_JVTlUQ=x9sEnM9#I&Xk{ch1zsR+e0>9iuKYF;26<sa-^IMke#i9<cfq~W5eSbo=<)*P9X5q0pXWKUriBd#@`X}X8YD42+8L^&I+CPh6uBOaWns-mo7b@O;8lZ@6p*JDbXlva5>p2jw9q9%*tGh%YuPgPha9Nn#=H7}Lvnj$(6vmsN2<8rE^iP8WuFZ3r37fRVsGC7r?IGPUKOq8`L(G3GxCKW5B(Mz}1ChCaN+*xVJITn3RQ)jAl&CoUBDZ)(AOXo3x^yLDFnyP53IIvZ2Qqw~GzP(V-oS9LL*mO~yEE6$L^U#losfLr`T=bQ(7rJx#&&4Qtp+71ArE~PSQaQv2AMf(_i?M&DeCzn_PCWPCU4mUF<GJ2BOB56Dp@XGp-<I(9*!vUioZ{cVe&7-=L6cXELioLnqt=C^)r8SHvvrg+LmXC_9vH2Ka4@FG;d>A=Tp4*wW)xC@2q^f;(p$dAwlGEv5*A#LTwm-6pZ|j*(02J4az_VWW4PNb`8|%@zGe8Yx#oFAF}811QVMp`coJ!-B-3G`UdM3Rr8l>aNMBcW<9AVAJLn~$b-W$6d7JNc0Qz`lJnB?G;xhmVf(A*dxFBJ{gmi&~fpQUx?A!)7rh&_oI8cD%%oqttM~XTam-Jitn-R=OihZQO(3xDAShp9TFv|pmSI8()v2KE0g1dsF!$ujQCRm6Vg^l27_o3HcsI}Q>E;2?;Do0XhG7!wPX$?XH$^5Re_hvGS8KRmF1{fZqO0s)xJ+9aWb?@#Ha}iE1whT6b4HA+Ai2@M?902hUqzC9E1iTnk1}30N1~+hSKQ{2kud&RW8BIiO+|MUc6a9x!5QJdD0?^KYF&8Ojv1d&XR)Yr4?WKwsFhN(OIzeI@I*YNAjBSHr7i~n_h}Z>&0a2~6O9WR@L4w7Eg%AT=4L+B13(jC62^l72m;eExlM5Ce%&q2S3d~e;QesZ3R!SttRx~pk7h!WajQwTv<K1w+LBf$juS5d?zuSB*zJ9QE=D#1*3JLq%ZMpqFgw661s(Z~e%9Vd%Z;^Li*z@(*yxShz=tRPT`-A`z1xZ3X{;FgN2;oB5p<?fJzskcgmGSMX{3r2bML%uOqc20bD)+HE$*m*UkI6|s86CUG>YRFKsdA&cUFEk-4(@YnOjB39l#t&tqyo~=$Vgn1mUJ$v9Cq%jI_}$@{l<3cTET~mjtRNScsvHn?JYyk>PC6<kTKnb@muVy&yoQ~Y_dTXefO>Mw?5bjvCuAXOf+JX@{J*+Y)pb*On`M-#2izT7^xL8S#qnoQDt*ZktA7Db#bvGKXYBClg(7iM#E4L%*4SkvKZu!+~#QFfx4-!=>~&su1M-gTpYFpMt%4t(e-19OPuSHD|DF@h=-_HCZ<f)#+=xpE97UDObHF4)wq^?g%Q5EyO&2g_jaH2+<0EdK%v4!1Pl@uC?2%PVc0}m3^FbT478(8FSdH|Q=D3piy0D0kYcgPARr!kh?s{tEhgSdKUmwIE7LG5$L+UmrYMpm#~l)uoRmw|>Zs~Q!@jMXl2o-6i_PmDqmamPk;)78DH8s_a|Abj8Y3mr4U5TbRs1$laf<#caw(K=ZaHRdmHGYAf36bBXj>A;9S1w<OQA^0#hh297erTQniIuzSIEuEM(p2b>Zkf#unRX)BNxd?gc==g>&j*$xl1L3)tzLy85oiUOmF}IlvG%#hxXuMvMLV|FE*AK^Q<P#g|jX$6uTgDs!`RnEKOHvqgV9)Iry?&y9nKF$M5gh%uu@Djk@~Fteq9c^jv73uUMc1kSJkEVvK}jQsmohuXQLaqD&0aV%DV{&&8QIoQ@=QsvsX5*818Jv>wHrdS7q>b<>g1O=wDG-=MNdCv3uYf_RIjmrRL9<^pwCpdd0uMWDdB#S&R8yS&lMZvOgvoi&uq9-@)k*&%_*_TI=e(PSdIWyjatOv=P|ewZIrqmc5()5zP_5fkL?@lKN@qA)d8mFZ$TTA5U({hq0}m2$TT5)!sme2oHPYmtmhEuy_`;NfCsHtDws5;4nI=n+T5CX6}R(^U=8a9fqS6|on0`i&ShF$Q63=Hp3qTDk$k$YWV-vF7nSei6(9Wo*R&!@3{==}2?Y<MGi7Rf_30b`IA$O5gZnu$e{|Z9<P*vJ$8?xcIda0RR91lRy9%9w-zE#PMh}nk8A9=?CPYNRvwtMbt<sBuya|#WK(^z`zIr48Q<`1OU&^E`}4!3<0FEk=jCcW9W_S_HUwXLg?#cXO@*GfE@W*KJ9LA>)sV#f|N)=no&kug|bvlr14Al%f~28W8>)Jpfj3hOf_VY{4WdNoVR-2+xfv=)*$^vZ7kh5gSuVV(F&doz6NnYK`n+h+KB=WR25wPw&iDlPpBvEo7Xx8Aml<^PX{H&YKBtx04|6xD=9cBd^>Za5y^&>M2;G@6^(mSM6Q11JwZ^_vG_lJ5T!Y{l56XZJXd75zk08jq+m<96UhdBN(PG;8yZqWLitRxD~6#<Lc@kS`V@-sle<ZQkxt~b4qsTD{qr?T-1>Zh=RPYbVfk`|jMk`XpzdWAK`|?>mq+5Kb!X_Ho?oPC)TACg(HWZHDZ+k!Fu~->=?$-npvAA1RmY2{zozxsAVVcS_OVq`zvPVi8w34ivvDCXS#K(n#aY6~3Dcmlzs|CmTJ2i+vAYz(Fts(QO-eCc8kGMfNh2{{#<`AXn{}!g$Cb~f3*VRkW*&Yz>g$)Ix1!tutg)b%17+ZtGqix#4}kW8h@IZn(pn_y8eKnD5u#8Rg|kMfgFWaIf^A8Rc!<l28Ia>FT%V?5i-GAeqd6l4?%a+{0v*c2q~m%u;6?LocYv;70yhC=c9;umXb#u$ZeCx5ja6YI6Rs-Tib}#;RUqC~N_zr&HIWqS1D{!`U~cNXHrgQ8Z(qjx3Z8v^p;kUek%L7N4yx7_QlEE_Y9N~HKo{xYclfMd%gl2%Gg0CF7I5`O$bjwd^alqaC2i1N-Dbg)o43>{dbMJ3&#?W2_CbO5R2`LrLz41xTzRS`!;3_0!z#oE48VaD0!xywNLu59ejBBSrsp=pZSwo@kDGZe&_fj~{3Bz?QS4HaI+P;Nm&~X<C>)m!TggV4_bQn_(grU9UVvCNf}&Q*6`h_vI{TdQ)0BnOGc^E}-Dgw4|1AMv8&|4~w6rWKFK}(a%Safj{ebRyEeKcY^tKU!$}vNGi}0&lj$%at59>BYd6fcm@J?FGkEcRW2fQ3<NANln%Kp8|qk$Bk!c!UrzO}j)Ub<I@348S2TUE*%Yb@$Pl3d>@Wo5>?^YK`yb-YPYDuGK5DDB!T85(aT&QX9BK}OK=HQ}w{JfCLw{8Pw#QO6LUw)x^iIv<A=-b#`#VT~9epsHWrE~>zoKz9T2*N%n~+=7e$BzPgJHbn|rh9I{Av4K@DYD)=-#)R8{P{}gMH-Pk@j6>H0-XPHj7emXXxsHbYGD?NDvX{0`Lv#9eUtH7=y-8yS>ym=Gg2CIXZ=R9+fSx<r#S0(NQX;@=<*Mc2=>1biPZu6GbV`_&06=RW;!{F@Pet&tprWzO6NnG@NLnI$v1;Z6PBIYa1D!?(0RuvfVkMfsx8viQMCKq8bm^&yn`06iQ5eQXoGl*R++qt5rb4q=Lv{LfggLFoC6;3qF<MGoYcfz6z&%-n$IYC!KPxdUEC^dk&y$zlbIio*VV#gC?bFwrKyPF_0&14_1B-5Gcd|7-SQoJUUxg<e<nzXu-$vd$JW=5(s-EM_dtZ!Pd1tWS*v%48McYB&(XdbG<kcIIe)3csio?oo9Y3!$1$W`CkU&$kYL<;j55ATHbjW8n5^)|SAd0M9eLDF_XL<<^l9n5GKEzpNCK%P#i#&36&vdi{42Sf;q|r8<kDKjElo5d^`5N0I7%!Og7{IG9X^H}j>Mu*D)g^#huUkm_8SIruB9a&;E``|w)*beJ%&AOk6`Y?(lxbbDWqh?CJno(9li)T>=N(tv6V8(9j>|!J4_ztB5njt+_+3_2%aCu$UT<jjw4)FxOAzzKNC3i)mM>6YMb1Qge19o5-pBzpcqC&RH0waZQY#=72TFK9TUb+(0rC{3Zv0}j!`tCvh9b1}TkYwD)0y6pu*#EGzFt-{sa}AljzrL=YessJD25h=STyJkHwtB(vsEc9L%ZSj^4qDT+sf#y3vvo;ikYXq-8`}WEJ0K9w8ze@&{`O{dw~v|-!^#({d0FmiI({ocb6;7xXi9a+7S@5Z4G@}mq7ca?ZD~75?H=YzN!9!&wyLoH1FpKjQ%Ax`vhk2Ar7Ij{hK=8u%t>PNOUE2K_oOQsdn4w=qGgY*bZ{S%3<A0YW{sn>E7(5I4Jnw_(JGHa<D2mC$vYF5t+_b6wPL?IH6n$nF{m|Y8>mEd^3-UNg~)X;84Z3IlYiJ?T@3G_d`5r{0cfzDM)a=2Su~QL&bxIQVHRyW+99=Vi~xXl|qpJ3y2bFB;#*Ns9Wkd(!1u#^%hX&(YV^}X%NwV=#OS@7k}cjM48cconE@Q#z1XkskCi3Qc_Z1?QLl?yXQ2f*LC&kTk7Ac_MtTv#b&iYgD{ak)J^x77g!w<t}wi@02NrMAjj5KYJI4&mG1$f<3?-Av80{aQr$Tv5k{eO@fHfk63QuE-h$Td#j=EmMN^n=dQ!R*OcPvX<vUnP&^3J^$QF?XL8@f{WV{qw8FTXfVMpf{rE$rtc$kP-VAX#Jz)7>(3m0txs1^atG;IAtU%(Fn;DQ&Z{L9X#Ap1vKWH6By8o768t~1YFT#0%zi^+#KzSF*ic8i6ZJvD}|RCO#=!L$dMH_1IhK+hTa-gzC$>ek3DKivH`RD{h|rNgF`C?ty)WwvJXP>{wAM6~g-DoX-mu_t6%YfWj+A=D}bRk@hLKpL?-75xE%3;&bFa_SI6kunB+x8^u_@})*aL?8%K;X28yBMyf0epH2)g<DMvhd|=vT*U3_d&WgpEsrCYnN0Gnlc%=E=8uW@jpb(6+X1FxB6w&LDgC14*o`aPu>6T<pp}9n=cEVJ)T1(gf5A8se}hVXhyO@Gv07caISP$jvMI5|O{KhRZnbPx@_K(rHmrCipx^3L@2SQKmTpHn`aAe^=;*y{jf@a$?tjYJI7TUs*M^i)ECRlsw^*U(tP2V`0yM4XEdKjA=${jG`{@HG16OjD^zvfx?D<z9J~wq^$1ZiV#MU(YhS!mG$aI_Kduh(1J#Byqg`!-#U0Ub7JTL>B^2x57Bm+I12XLeaxmH@^<;Hx}O=H;p&AI)ict(yH6i9G}F@Q-1X~K8;CmpDdjgJRZ6B}caF`-Rvs*0dwOgjL$+nd<=os!G7+-q~(g)(x~?b+kn<wEARO*GmpvCBo)L#7q?!9&_v82eiV7pgaH-jaK?)#1?PwpO`kwxce5ZwD`2fQl$3f&wo6wYTBj(kSNdSB=t5Glbm4uLA1uEw%|Y5?S^uZ9Q(-nJA<i+h`z}ASQ6!7>POIF~Gb8x2+T`c>iSZ=Th(Z*;7!4aAXAPYZOckjPgO%nayCZlr~z|90*L(OHUZDcC`6D*opN?7QW@Pp<7N%XtD>|A*|?49!vUq)OQJZon7d3uI6u>KzzpB--A%@(S(6!>SnZDsqe?sP0UHH?{R~H`^ZONOXWLUNcn@!O=`Oh*WGf1Y$}T&4R+T&*%Zr?%tqcD&r7z1pvJzy8vNt?HIx0w(Wwy;3p&T8>3$tqw;_e{_H@vPnd|%OWIXaa<<XY8_ossTEY5bW^M^Kp_M6{h>N8(K*}jK|__naXu#~7^v&#J+B9P9#?o;V4wpAsni!ElKMfB94Nw_W4vCKt1BlCa64u+Mx8+LnRLEDF6pI^?Ea-)kJvK0UeSfgW7=NcA33$dHqDu=wlEYlQ#DVQ>&h_Gij$$*}R>m%0VMT2Bznin7&Eeth%FwMtjSSDTYH8JpN2Se6&g2okP9yrP@V_T6lzLExMspJx&a3d@FJ_X<wYJPcQ%Mj*sP-N+l&5?SIw6FE&)rk(Jojpa>En#Zn994u^u_%NQzq1lEcv@o~t)X)|&UGkQ>FO(K@dGQnK|*csp?hwWAY(>GlG_mwA98b|(>X^{20@4MP3wJ3c?Y%4p#BF&ujb$)V`+@m)<+3LGEsi%w9<BWD&A+nhNfO7Vg$Y{ynmiG7)$j4!`D^m8s399JU3Sk;qx;n1v3?rC^16SE6<k3N9OdpX4<2s7*^TS7UZTU02}y+opfu6q7lJ5;d=)Bm!2-xsxU797#un96%G@jM$=ty<+nrU9=t;|#+JRgQf4}o!RoLd_EsfSf<feV&GyB5fIReORu&Nc!y4`sQ66)(wwigMw8)qv=6V_$jDYi!bz~kj>877^O7J{Zv_zv>D;(d|f=*E&%AKtB;@8n65M8ru6RN7N$(t^yHoy#U2FFsV%Q3^!81Myd_jsDm(I|mIMI%|?tfnl@WNbDH$;Q`qb}fy#Us~5#oJqM&_A66~>Mjf|$J#(Z_3&_aaQFynqO)pb&%UC_Q0gbO3}*x<Ie!7)1ZSRm2D6tSKSV@T@_25~gg9KBLB1jRq^KD)2)K$Hn{a1+p1b~RDq1QoQTo;i-c9hF0d7k>B55vw7R^%t8K_qA;B7kz7v1WQ2ip&K)1if~y&ehI%)4_4LBumHYNg?PT8d8TEod=0=mJ1$yE9ILj$jF*MiNQ7(~dR;Hf|@PYy=z}p(tBACm5`el?}<Dl5ZtN6_z}z@Y??Wrm$2ud4c<sAB?vhOjw?-Hmuy?ZrG4uShkt{k($VH@%1O$``Nz}@qxRXhw6C8B$cj}qDy=}0ib7pF0sRcxy0%^-I+y{@dBdM(HZdKpQHl6G~LG~!C<IGbf0+ZX3V#=e9MDO#UTaDvu75DWY4ZCy26TiPu26d=<21~^SEW=CT50$?KLeS_>b_u^O(|!HEr%ZUe#F$G;lkQS7P0JP%mmNJ&XLDq{Iy{2;G`@YjFgxFazbF2c}a3-N;ePNzy*(`i7-A2O!nf&4+@uGpzTria!{s_L3d_4<xzODB%C2KIpo>+w(|kVs*-Q2@SmZ%eGW(=zpmbtKULn64S7b>ixw8I1A7AA{MaNwE@y9tYder>@a2pE5FFKo`I!0k+sUaORdb2p7$LD+Ik%&1(xThvXl+;X8$97!x0x>hzWqKYA$<15hp#{biYlnR5*;XN_fAz+)zu!tw|x~N;&j4J{)rEyw-Y@F6<6DSF`*<xcnM#>0URI7;V&Y7&!9sdYonRs)K@gvz~gfWS$>Q*$8(&zjwjC-29ZYk*NAVw#&S^G3!OY@HCpAvq*$(kMmYsE_=^pPHWWs+SbslOwRe$a+eho!g1|DJiDbe_hA|gUr+*IXrvzXpGG@tE%K<EH1sAJOPGIqw0?#IvdKO0$?yR;HH0AGA*_%oHMs(Qv%aJC)49#n4>{qCQ8Y)GYPvkL4$9e9jU_um;Wkz~A1;E&V<dfpbizZAdX|g7Wc)axsT|F0Bg43KHBH`q=d|+7#$@>VkN2S-flA(IcnnqKo9tR=FAcJcpF{&Y(iYilSO#Y?bNm0Tcp*|FB<69NN{UbGoq^Y)z%f2?886fAA2!6k$BAr9ekgC?g3k|e92=f52?RAFHIjA6r2@aLLF*aKBM12JqTlc>wS?A%(Ulc1>d)vmMdGQ^9M9n+Hr7-qq#P4@qdP(ws5FpCB$Up@mB#A(`3p|JS1L;iRfelczot|H*zg7laqju=OGE_tbUv%1<?ISj@KUGojLNBwcmd-vmwzO<g$`Uau*3STwkxu*8B0SIoc4#T;tSS;qJL({eXn(UeKfCwG=h!DC{gp0p7|YShxN1N3kwg#>M>#ZUQJ_U^<FSBBcQ}rb<@Y@`nlG2L)pkbrJG6!{3KkfwO>hnSz;J*$5%gm^|BfX#dX;?AnLSObdOOjUzWE*FH;Dx^9G0K_bwX8cO2Mbt=H;luJ+UDeFvrDSc0<%@7#n_seTF$tz$lmKs80q0;`XFF0IkXE)TmDY)ksjoX5`jDA5N5f^!v!$WCB-FwVm>z@(g<H090LvqHV=cM0fxbZpPI!8LivWlBJdAZU!1YxrXmiF??-^b0Avy1J<_>Tu<_Jm~*0i<x|on34J^O<wLgS*t3$6q*gHyuMC0(X@&XN#DXEnIK&0^wGTF>rIZgi%c?(BuUDKvRPkdUCMB?j0A9zlXQZcMCTwK6O?2(B>DE`0rOcUDI`C2Ws;sLfq9@oTe&3<V9d(9YwGaPj?OK4sUcACF32%mQw!~)aqFOkHh}V1yv!^#PKvp{TuO>oRkb%eUecaja#$Kaq_Xqn&#LS&5Tf1XYyr3xzN)p!)O9lhVqNA#-UV<w3on^ZcYGeIW3?`IKJ55ceUH7R)^xkIfhrCoG;2_ssG=y$`8v#*@o>C+U8bR8CJQg!4^qpst?z9d&e6MW0`S%Nw>DXpY!;HdCj?Y9mow!s1yq0;WlX?DDI@<&X-NH#LNMT!4il5ySiKF1hDAl4Kp&&{qyfAsn`@jyn<vnHiTY&ti-NSa(zC79HkUyK0RV76)aJXLYlSJ9>3IqWvc0TMh7&k+L27su8_M~o@3t)l-oj;6g*g3x>>6<WVXN@#kIzt~>s&5Ppted71%BBZUG1Y<Z#LApnl}P=VW9|>oJ@b0Nti|~-p9b1F^~{i!M}#5{tY^@hwbm7FvGm1$4FI^5xC}GzVnC2t_)tNE0!55=;WPxu>uc0idOHBqQ$i_vl^Oc83;oQ0^#`+Cg3J%NjXxBs+HKpB&>zWywWf~fz2d6OHtVwChnCMDIkWCuk_kPI(QRtA2_;-mmx}Q>g>60gSz$VqK(;RibXm9bW_U*WPyj6-p(b|k5=E)ESwU#$sN}zS2^?v%?qs`a3&?0O`f;vrjdh)aJd_UF)fO`t3+f(ZRpZ>+|BJXSUzFVRN6x&E$N@Q>^t}_oxHLBd}T#9P~CWL|0rPh>`akjC$O`!A$4?o5T{RA>S;Jd5M6UeJrG^L39Ta6)jUf|qa(PZie;&%6LT2XHVQNzT65_VxOG9BvA}VdKG1sDHjEE(XcZ7&lZ6r+G8PFH2XzZoQq<)e?6(%@3JGeX*v%+Z-+Bkh;}aMXlgetrDnVhGTGZAk&c&*%{G~a~$f!}#!S*UfT5JE*_Jk_uLIWajp6{vUMHr<(B+iqo==;FRXJC!!K<E<{Tl^6G<q`BhG6Z?h5VcWXhlXhF)1T=L^sNm~=!$SmdsM87loRbn-vD9hfsxT73z4jZjymBMSn>V<`YbnV0{N9xldewQT_J=gq^g?pd-JBD6?w)G==se6{+B-2HK920GE3#zEk*s79U~s?T7Y;ngnB^nsyGIjvkP*Xj3E_NdjagZvpU)6oijcKdDR(01s=?4w!vgUgOir*@f<x?V!Dil_g<knW{3FM;9e7~w-jC@lI(pexOS(f+Gq2s{kixC*6v3Kp|ZCGPW`B%bV?cUiKDePuvo`FJD}$);9S*rI@y@bV@;~&l!28Mbk5{0J$Rs$(r->x)wBn;n&op1>O4#rO@Jm;%0VhAY~*sSs|5&u<`gCl1{{bXh&rIYSYgbxSRJ-IvP7U2AJHDgE7#w42u?Y(34doYFQmHjk)LN@VDkw06aQcCMCc$3WN<e)4T}c&7nQrx3Ny-*p07>FS{2xu{FRNC&fV9K{aA7?_&ijIN40ho5*1?s?dSsH$XU2-U$OY-_G~kZ!*8j3f6j-v0EHR-3OOQ1Y{XvULDZjzj_$-q)S6n}JK@4<sHX3dR$<xU7?$g<3D$jrs;?CHLA~qZXlN3ku~uTyGU(zF`<^0Ee%3ifPr?VI0*his12nl#Fd}>}Lfwyw>MqP^mc0!(BCLrm`HEf3Ip~0}%;h>Y%p}AHiF0Khj7l1kxXj40&+W9e6UEDJf_HarCg+R+2r#_La<o~y3Z9oIHe$mWLco6zwxKv#$IDNR7u7CY+{6v}?U#7-q|nQ+&7CLu<nMUi^BGHN+wa8sAYqOO;^3LxgOA=@eFf!eGtAEw*pvcGZb+os%9D11%moce^)4qbf#J-_Ys%>M9z41Hr-CoDN9Dx40)TaxOXC7JoW{1T$e_{fQJrhX@-0hw0j-2Gg~6?8t5F;a+wBpYhl@$jcp(E5IhB2)o4;mCXb{nh1J7uCAoS!6zr+EDfyN>cZJwr*tCs?Deb6Hc8waUg!e2zz!4AdA!#Y_EV(o{FG3zkuI8c_lZg!vXTV6q2h%qp+Xry1jH2)8BI@pXS&UP+I{c)p$=K=o-S6hnN08QD^Itj?5fK*rc%||rGpWGfCSzNvF4iN8>eO6Mr;qpp7X;$03$CFn9vY5ia4dNPsxT3tkDe@hm^E1>;5EgU(o)mQznjcBWkRO?mh~s7e^P0K}trG%teA+4PPoygP5R7&hU7citm*HD1&4Gq-r=j`3VG@U1F^^r+&sqW(i2zImKp0a1;LevntXLSYS<xYBNVU+N<cky&DU(B4$Sg`Lu1u5sU306-bjW(z0O(#6wDgq&rJ5yiq|HWMepEQkpiS()Gg+K}!tD&`2aUP<5B+VEwb*%Y2eDtia0XSj5Y^!BxCXN6CTT51So3U5{;J55>^^;SsFD6(^D_;-Vt6!Sa3TH-xGlcRQ~mONqJ6`DWIuw<1AYt=lC*w&h_XZYdEvbhcS2d`5E%id?Eth8;u?E{^bgy0AbV0T|1AgLly~M&Y$bmuZ<m2Q2jm{5f%7?0)da}e6=-G$v+ZmiU-(LXHe5^>GN-0v3{9<~mK$11K%z7Y^LVT3;x*2=@R+C4D1Z!+IMVDy_fq)&!q^m>_nC~JYm1*erwIf*h;*!}dx1hO`n5Xe8z|^6L-oSL!{Iga>p~0qBS2gt)%^YdB7_|CLa^cxTqUfRQV4$ozzmT=nRWD<*qI-Oh&ncquIiFvjoX$RzeQ3-OG_@Q^DV_ir;KOptZ9BiOW<HTvSAAtgh89(V<7BHJK@ShVW%8MX=gRg9$^t{7zC73utqa4c(@bYX0^qT^{<zYCkw<q^|13yLPe7*be&dJJ1Id*o?0>HP4X-c-qK^;Z>}j2N_^Gv8EfkHHGJ1NX36fUPGtY1FWH*(25O}*9g#U{2{8hMys{MD^Q-*ydko*9mk|~_sA_TYCo9$)J-4>&)hKj>M(YI9`uT-`V(h|Al(vvq*r&?OhSbLpDrkCTRiL}mSv)k#?bx80O*|h&bv``3b8<FJ%&p$st3-VgpaK)sKttDh!kXLCeGm0!B_a>R`BH#Y;AM*mMl+H&DWzofs1pRw3RYik%>>$%{CtIt+K?cOWZM#u)L`Eb5>vvtwc7;NtP&AuAi=1dScC`U=Wl1JWV;qPWdO#)bBCQk@_5xBNJyl9NWfwyFtP2P?l3&BM@}=ak68lZj1Gio3qOr*2`YN43HBM&QT5GZnv3BrU79pn&fS||@KnGHNeQ*%+sy(=Ke8~AW9ne<fvig8brq&w2|}{FoMXpa!r<u~iODmLonzH~@ubdm59h+|p~a1>KtQYnh}@EsQ<HBft>SLkPZTiPSzLOG%oCZ?DB({5W*2WVpQsae8!!Ik%r<>>x)FoDZ&w!r6u0%Ntp#3rsQnvVjp){;I-aEwSWxk7ar3Fm{vvN_NAwyoCIIVV(K-+N<>v1?lt@GQWSX>WAfHS4W26Xdxd}35dX=WuT+>CUy;g2&rY+<-g`r4a_G{wb0M8QDVX!7}WcVKlO?o>z(oX<ypdi=$pakU89@AEOZd55MkliJ)W|fma`FG;Su;m!aCx0!LV{idh3oiS8&DVEiQR-$RvGn;M0@EuiS<*C|q&Pu!f>~s#C_raXpG6u55JqS)s2tuW(Gx#K)n1oInSSByL(fWF<Drx356Z%&p~HIzxAO8wk^VA>CI|H5Ws@<vO6Z+`YUyDp3GWrLJU<T!L~I$Fa(sq-szo!yNMK-vS|~ClIl944Ehf~Oq#)}O9Ti^A&}W&*CJ2%di1<d?zCGEUJ8qotA6I8?@>X(XI<=>K0z%%=s>up<K7U7tAhxt1bvQxx>oN;8QC}2<2+o-6R>V^|a~7@?`K~ZCzqo9`&QlYewbfnM94e8tl}caEhzUcCug&@y1sh}$Oec|*%t-V&cv}2Qf<yFq47h=bI{u!;LfNy$#cWi3oSEwaC4Yv(dj{*p4<d#z{QL=?>82dXlen_c&(MPf%>CBHYI@@!s2FV~w>5-H(>+6&Cgh^WpSZ11ahg-h*8d!R8KN&>b<X9$UL7g+{hb9ATQKW)S5=|`2m)As-g8Gu>0y&w(y1a4@621b_J$`6|CN9}O$1)U&;~O(-(FC0>NS+$;~=DFG^jQ>_GAQn2bX{R-XWnMI-oSl=EU4dxMDu1B_Yb4mF*T^S0-)9ItLA?xUX<yrOL@LYD_pqt|*I&>a{~0K<jFG?;%QshY=mYZwE+wEQrz;>kh6xWphN_G%=^$kFE`!-0^k%+W9$*Vau%beUmxESXqbJ5#nstcxq+fX4c_CWoEs#nz^w9tC@BF;*7-*wv1)kw)^gUP3+30Nm-IBwwamdHZz+gRW*4C5te73+98%Y86ubSq@+ts7ar=a{;#-|pZOk4Vw`m@o7OLpw}v^1jY#(|@hEQ$6Bvl+etZu{b*t(gjce*vuB+HR%<7G?RaJ=Te|`Ck)+u8;3}-orlUj+o2yk@oYv%jDW^H{<yy4F3Omt{Y`;{#b7fY8h7lc|G=cjGgr`uR9MB3}@PFz;N<IRcwgm}53cj%5d?v+_}%*O0wqY3mK*Hf2#k2B1Kod!SV?kVi`+<8Bdr~cI=9iyOGBb>K6ZJ<b>yVX2?lxoA6X!o$Sxf!?r1^}ft3qv8jCi2Kzf_6FXvkL-jV6?*{)_^!vR_P=)TaNVoz)@iB`ObtGWdKCfgaZw>r6it&OqWu$tM?5Jmlr31UqtvpwQ!IJrS8QzA;Ef?-q{zU#1n*QN+xQVd#;a%l9L|;dG4OEksUpY&^l`sXCGR8q>dC?utxKsp$z3%0M=mPVW%D3)+HZyvx<SpPJHY86&&9u6(2)AfNUi!_(=omd0&g|uH9C`*&r)@i`9mW)50KoNk3T+l^O*YZhvJM&HWWvB$(H)clB8zSkyP&!LYph90^R`<qY|hqfkXz*X`2XlA%j`L5u&NoB$^AJkBlB!6LnGLmwG1f}N?FpA}OoLKu8ses`x|?$IBU4BiuNY|Ymw23oNDq2S!EjCr=}7Bu6;WU;A090TqHX75@U{@G6q)|}s$+{~O#2weJ!Ot*n~@P~;5jUAs@S0Y3H&uHi!8^SWOB(FLoFU*|iU=>rX%+z6{az8Kf$913`LuZVc*SBk_{+JD;y&+>ajV~F*naE(ol$?Y|Nk4l<V|JmQxmb-G9cPW)^=X;WCgc?G!C#&aZ|3R%WAt5#nUchrMy^_=+;4<gnt}}VRvgPguT*t56Q&+!D$|9Sjg6bF-Jr$bVbB!W`+gFxVrz;Mp8cB2vO>%j4=8V&Pc|RWH;jdJAh>hOUWfrjeZI|Pm%TzXG*p5s_h$LaoPINu5PGS88F+odtN&k52Y59*3_>)>=Lm#I9q7PcO?gX{So7=LW$#Ng^Qx6XLY8GNwtBe;HN;q?gePR3DHPS6Le)cASb-AiEaecTLMbJ^7!&1Qj0!ohLfJ4{qkmvWW15V?D`8L#9)hD#!tykR;+hhVbrvdZX`xmSzc<D;;9;HH54SvTWy;Ka^aCgd?j2%0pK|;Nx6ZaU$KBMK<u(o|<fiVr_fbI#6e$p?w-^IT?3mFOEu^8m(p6bL?mX;5o03F`wMw<;uzBguNt7g-ZN+eDTD&dn;n6*~M?bPyutv85j?GkyKLNIMdMB#2ya6Yfoens<G<Ke4)T7Xuo~k#Qw8PTr0&71kwTn~(@{xf%#nKcWF*Fm{V@RRiHzn}1>ruAiC;`t=Tme-r5;>+eVX!i=fDvQ3KD9=qTI5<W9)rgR4|XNl8qwSyNx`Hot_KB*G-$MM+j%*A0&@Ndddh3Nk=%liTuxMlNUFu+pOc-(H`@rj<E&IR3=mIVMp7fqGos>ugGem9Lw%k(9U?E_oU$b(Y#pfa0ZR7f3^H!r;b4Cn(UPK=NIY@!9?zQQ-6jYEqd{)@@Z1=bpLnVX@yz=3gdOsS*mYS2@j>|szp|U8{AWouAMt1`6SIRAo)HrfUzqEMxuFrY_QIzVI}MdzZ~J@eC^Ju8ufH}X5su0+YB#cl|5kngvA&i0(E_xJ?tLj|Y!vld@6!qF0^RiZj>S#V?2s^I=`~z@8MvY@8$319-^ic*VhfGIs62NMocjj@9Q?vxFLa<~rY>$ol6Q}c0syv^@y##4cwW6a>EnTkV}mQgNjoQkKDS|Rm*ho77h;@SiMR<JMHiTFZauI`D>{ZHE;Ul((hD-M7YK7N!~x6j_V;l1sRS&gaYFg>G1*c-9T;!>rOmLP6%5S{p*Pf!LQOIBRgB(}u?3`CGe~up=;NqdXT`57{Fq7V(W~V6I(Ycx?VM;=2Lu8xNFVHYS_@<bc;R-OUrb~4ZxHQ<*9at&T;<`z?DmAt#MAR@x=v3dK?W~XeW`5fBh6K6?~iX+vu+LE<mvemK^M&<8BAQE<Xk9Av6pi9aP;S6q8GmMbukMq7YhF*eC0%OuBvf++Ksqw&_7az<^w`e`6snUE6!>GbXOo(WQ<|`|LH<&eRd>iEzyf_*4;{tZ?4r0L=i+0&-rlOECVkKi$X{oyyh$ttZvUv0xEwBBS*26g5gY8MY6uEco1-NmAZY|6F^gh82pUz!fm9539?Zun1Jxqt%FRLMMv`%>NF}PH$a>@lrZnng?TKHkPo5}^guq^PuMWtA0M@-f3h_eSslfUGKH4-R@eHVUXlL3k?$_RQ9DJflnVJfSHsPS7Tj?1-iMEfh)ssE0^efj{qKYG`XIS|@HaX?ro~}fGyW8zxb#9HW@+zs2y`GI#ylUz3#N^gu!no)Ip7o89n*tx)k$OO%H-(Lc}0<7v)o+H?BAOog)vQ0gbRlxYnv)v!jm0a<6^MO^-N?YWYR1}$p@h&M+enK+CE(e@=y@CszHcOL7xf;4}Gw&(U_d50P~)=L3|wdV1E@*{^#{Y-q{ihr^WI><k0_J3L`n0_&qW1$$Jh%xU~UoW?BMHbKA=A42fpP0Uk+D2%6Mqd;c%`5%;L`jT04T1tsbgIVEX1{Iz18+Y}pq@Kajpvn++JOkF97lJP?fN)Fqk2QRVUiwX?R^Pb;b5YTVeVffUcs$OA`EwUoH%QVxzbSnW@R_+}D3DK>9H#j=Gsa&G>al9#Jv>TcNMy^u;6jb|B7t9EF_>w0J_Im<{(&0jJPA6pE_`~^7h!CY;;U|g$RGDCoZ3=m;jXD*GcA=|Y3B#Bej$g1ZU`12PMhMtas;&^;4)NLix#AML6U8t-#7_jilJjhnk~bo&(=^yEK8qg3F)%|A*cLfi0@&MGgI4QKmqY5cAZB(aZleK(a;`yNoGE?=tajL1wQ#QY<MZ0!$y*Ro%cKyrF25BIpGKVH0cisVE?hEoolUM-fpO8E$csyNTQ8nCrIKtVkVYDmxXw`%sG)^%NI!81MNd0vN=-EJW00U))O!eomyA#}sq#H7n)`(<+6?8^<J>nka?s<|K(3wjI~E*_Fr`B^9#OSkeR)yJQq`z1@S$7=R85;(=u>o%UIG65kb{m>*Q9IG8QfbSVSbLjNicOjNCU%hAtc;oSEr?nP_^0_8&M-|xbad32xuuVmEeN<0=RH(Xlx6Sl<Es)de5@JL)6Ho;Id<pn(Fv+M0N!67=P}9u5u>Sw)m-ERJR+9Nra=Sk)1v03*(a3MYFqwqrNZnfW?xl7{tzyHAeD?$RO}Fv7Lo<9aUUW_hB<rZCpBrIAL~iQSY|gy)G`|;OL0fqM3?;BShN;Mq+?|$VBxgiVXoEB|B$b=&MKkqj|P3XXr)O^{<U=5BZ1|bz}S30YbeuXRuGbSPC%NMhpHa&x<m`vx6W475!bkXLu75M++_TAa?L2o(*{+HOkDFXv*LVO9y`nD#oArAXhupahT7fiheg_c<tENV;($Ms3VpZczI{Q=A97`m;EtMx*F3IyD10BI*svvK`BhJPzKQ9t?_txXJzi00n8j6+1-+MQ}SY7g}wZbNdVS6lFLM;wBc_hd$!_Db9Ts%R5E@@;ru|(tQ4g2qZYa9UlH2k3nG^`J@a@zW1Q@_!vW2T$@#C1C94ZFM9keS;>S#L!H{oeVeFRtDYnV=X4G-LI4O=`9Pz}n_ZN=UXf;AN+Ch;oEZJ+obrFi7NnE%tgefOb?{Qt~91$^#bDjL3^W~)kqi21*r&u|Pb~@puF_USLvBV7!9dt@UVLt~C!S5KX94mZuYUVv<=8p+o%3V5?72WpqN5c>%b2F`RPQ}oDo*`ruKD&5Gua=kc;p*ym4tK~VUosL3w#X>Q%LeCVw>n^##P_^j`^4VUyt(i?FPql8C0ks+5gJzReK9i>ILR^|rs%5w9s&UKp)#S$ogv?uLQA)J_3@f(bYM7tqjy8XJrpnG0DD4Sv@d8L1hPDW(R7Rp`96VYWMx;4CZkN_AH*)vP<1oFG<&o)<KmXh4K(22xXNvt*G^xLsTgCpFZ9PUId<`CBQ}d`W(3%<Q#Nwc9oJT~O=8w*@d972;g2JH84*tBQkzczl#i<&VC%-QV@0f82C&kv8>rFo!I+2M0HX@OrD=}w%d$Ju7g{-4e&Rtkj+EDG0u*K=_4RUNLpoTYM{DASZit}DJmjoei7EcZ6g1)%uOM`qNz4%tdMlwSwKNX+i<vsjMv8|<dh~}-_D5EUJ@#zbY{FS2y4qN$hXA$(AoGJNF8D@z{HO_FzCgwSp`L^Z<)Ci#h;__y<AC2S14#j6z}xn5v$4PYe=*Q7d9zR7yClFRp)M#*_q^koLO5O9n=0yum441CFV~R++sT=~8^K`MEV?p*-QF!r0l`)i()&gqp=*MW0N85OV2;G}?=uUN7Nqm00``KfruexAFvbKP`8L=1F};QFr(;OOE18Ax2_+TB&nrHPvqn%@L;>+kPN*K{#kRU2+T5y(xw60qOY4{I3Eb%2&t(`X$$5B3z0FWVSPDGrdpOV5y}O*lz(oL4)5M54E)CR%;SjE8)e$}3y`kn<$^2#wuMmI4cr?FDule0LqpF?)*2xk>a<sNJ8frr)-54K^t}$8#>)Y!I_fm6-JzHlx4yW;UIGJXx<J*p!30u-H=|#Yo#Sh5vYef*Is{wni3?Fr@B5ahbyQJ3CYxf=>lu9dN*k~SHIBGkNnR%B}WC_bYGpZIrrgyZ;tk4#~UMN#^^kiv3f2z%;g(RB2eP1bL)6|r?htB{5>WY8Sg`kO=Y;@eGw-dx`ncmQAnO$;NBa1o3YrUlv^uw{hvm*pWYbZ-xIMGn#7AxqIbbP7Xp;i1)#+zw(fFKMSjMItDEURo3SrXTP(f?&@mNZes5QW=ogl1XyKnFL~`wy*n2Kde<UT0-}e3FN_<UlMBPe_fWEiZwTr+5&>l3JpUl@a7P*ZCnkUsI<`nR%P5%yoUYN)m<4D7Y|mfdYRzAE<xCMww@_<axyM2_(j;Rkm)?t*2bHnqEN`m6r0?AUBD#8V?6z1H$<Rd!wD8hDVn*zqRU0nek}*DZq%iQ-|>QMWa1jA4^dwmz@-HXsaMro*#JMLT?EBModJkj5eH8I#METL`FPygcm#*3Vytgt+ZTet^)C8Dzo>4o6LOY1I0g*<X;SX3&z2&IljwCthrd*jTc%qZDmW(b_X$T?ej%{iWMMHxoYKH9smJYAV$Rs17)s7<JuU0Gv34S9Od1X%~wxSq#*EKuC*^<JZMD->3u7D^csPo?=bs#srU>62UN_FrPXkMfCM1;&k85{*)623P$mOW8wXRW0w?}ed-uUqtz00Bz5>gm8}hA?a|z!|2W8vpi%2@s=A)J@YW?eLOh1jPmAM47%+%7iJQ2+yPe8q;Z9a)-M?#1VgpdU?={Int*CAPsiD_SSqtOWmL!*c?fhBnymbj+YUtVvT?f*2=J)?7a?rbhM<$!16@j_SB%ePfthn^I$6EVbBFFP_B;$t$Zv7I4-uvHAVld&)KF|}4zwFcY`I?^yllhcAC6ftzRE0_79(98R2-hM^nvoEhU6oDN0AOywd=z+LD1Fca7uvIR$N~+N;R{;5_Vw3yvtMo-<OdhJZ7~K+t!AZ=4vuVImTyn%;Rl5`X!yV49HjqGQ$AsH^*_#u2idhEz`U425H)&+mAR8{pkdZA~5v%CdMZI-vSJZ=ue*ZME+7Lt+hafo+V967};cXce`~Gltw^x~6sZ7*oHb3HRiB#bv&SA3w601~cL{4xuvR(xiQXap_1S`3lDoH*dqDICu(XTwB|E%Zu^O@W;QCWl8E5g!Bl~`IS*s+-Z9zvTE3zBTxvwyRnw*&V)YsxPxL<0OW#Rxv#t-Gh;u^5IRVAsxrkMtc!5kDg&UobS6OvGV}&B?8pTN})oSi!W;uc4ST^TW@N780L18CJG<c))$L9+Ctu0ebR3_lI+Wim9YxHbsmQjb&2W$n+?O(Nip7-%QcQ&Z)B7xZsLT)*@6J(yO$&cws(n_XlVq-GwK?C)(W?b4D4rIE3E(dEv}&*K9WYe!;(spnT)(UTY^J&{IY@o1jiE1bv(rJv8S<R6YsqjE9eQuvi*P2ks%_Xxii#gvvl)-iO}L>%`kVhj-EeCg-4rmiS0^%i+z4HYX=#clZ_6$&01W%i5++6nL+4;Qtms0|3X6fG6k^VJiTJp~Qy3Vp~<28Q;!U^t{qBGe+ik6j4aAu3Njn=sFXsIB_)_phR(Y;}m=4v?I!C)%KN_XPL<~GU=!HusZEK!-WG2z@66Q2jUfRoK)~!^cIpIK&W|=#`56jKP0hNqO96UEw%k>JtuDR+yxEl%S!+Rc&iq+3yg*X2PNTN|J4}l!nvY;43sin1p%{FVqmTL+eg9bsLkj!eDfegfMtWPDHh^@&}VhV|HD8`+a)|LbMQ5lLl8J2x4#F?M1PtR+LPj8OQIDt6TwiK$RJ2t3DTATniM+Gfmd((N_T9p7^FBrr3>p=Vl>70s8UbHT{KtZdrbKnfDF48j+Pe(X1qGQO`DFEv$e-C73xC$%LJwW^Id=yahilT)NESS3d3v~Ch(Pz5m!ch41?IrL6<(1cmT)QXkkFg0{V-QBhz&oW!y2GB3tMnutWR0@p#fppCWQHf389yC_6BO<jL9x@s>(4^=odo<1A1pDLc(1QcCx+@+5(DZMz;PgXA;;9+r1~d`)kWVHYRK%RsLbrZtlPu9^C(AWRZmcyUwSsXH7AY!%<pXix_}{*T9DcL_!mE*NHLgqg8yLEe;cNCxNAad-zFoN4F#81P$`OJ~B$g?BUMP1(E&KPq+`?~KbvZ=~oo+{lz|{MG*`LPY=Y&}y4fw-F<#p~7C0FGai*Jk>bbEl{3vUaJwq;OM1aZJe8}VhaE}rB}!hulJPWeNzC?92-zLII_9rx|fmx2Hadlk_B;ayQcm>P;Bv4Px19kZ2Xwm|4V{`Em%`9uPzx@WIyE#=+62__<oP@%ns3gq{W*GcS7Nk8O0&w+vy6-4NR|of5q6%z=T2;l_-UK`Gd;3)GAT+5OXBR6hoWRCqV-deI$~=x&c65joI-Y*!6ppJ3xV=BkRcI^miwkUXweU_H0F4L5u9B;fqq6^|hI)W_?wjfVG^R_g|y6ZeZWI(5>B_UF0ojJ<ow#4*j&x3ShBc8AeVDDHPXu3k0DaU$tR@duvltx9lRK(8Kh<LMX5sY{@zD?*rMnhm!7EidZ+8fF}eJFRie}5vXxu4}jX>fiQN6IHojs3F;kN=3y_9R1l@l*|B1sS}IP+2|1bVZSj6~({iC2rr|AAg4|O&ID8-r-yk4-QE-8>&ZAk*{mg;K#=wej?PADY+Lf7YWh+Of5ONwS!GT06C3Z?kYOwKqdkFFWLChd+CUbkmG{QPP8D)Yjt^{>d-uSQJrsi@lagA1L{lS1$B50OMa!*O4G?fNx_f!bR#Z2@>ysoz(!G;T+Rt%7+6MaY#J}6O5eU!vlVTMaRC4y28)Gh<*l4^P>9A)zSRt_;|Ysw=*ld!Nhz)%Y)WH`?}+7}~y08*%w*0eL;!{Kn5Xa+5kfN&qo5zj!gaCMrDMG20`|A~TSH%l(rTwIM30y2|GMm1nq2U^U#B#OwS=(rT28)O2Ha@0o^KvBMT67Flgv(I8KJ<4p}Lk$jlZq$V7a|c=lD6NWo(N~wK4MX{=HJJ5$JYQFqDBGoC5^&hY2==!QFlaw@1LhSz8t5d&u-rR<%VjUcmK03|0-k+s*D_18JbL65DTvwq)zrJ8n>6yn!xP=06{zGdm=-EfxN>!+Vx%^FaQY5m1_I`_y=oRsV5VXs-;$c@z$5ku0~o9=GG>TE=RLs@J6}f2`r5P!_I{pxD5feQUlF?fW{7F@%VSUov~*j1x<UK}?#}8Ocbfq+W+RHrKo{R{0c?oo%p<8XumH#?RCm52=Na+Z4JwB0@@1_js9zZkrK2%|n>0YLvznV8sX<T)>gw=w=Aj4)Y%kL)bWqWpM$}MjkvN%DmWZxhl6glbVZx-=hadzx)_V^f;GVS~!P0kCC1%IGhKnso!)o*qi#A*AtXTbLkcT_iWvxAXMrQ|}e*+pUPou-<uh_#L0E$!yj1@RT47NeNcAM&QGjwg!f|Wh-b{3(Y6(Q82oNU5Ctr1+Dn)e4$YIVdB$r^ev{^S`4Y4zA%kUR)Dp$8v~XW(#*<lWhC9k0P<+Ch57_L%Q5tX#m#Tr5Q^*$wC_%E3z!f4QMXKGS>B4{7<m7gHEuDPv)mvNTDW-EKb&u;#ArIb_${eHqhe3Fa;-q&r3?h4#k}h0v-$(&%+7nuVpzt*pD%=0wt6m(fprH5DQ=`=Kk<IaL0(W2rTxn<NBzKJ7Y;8Dayx&hF3+8hh!i!w<~RrPw2kn&LoSAw!Lf!3t4HZDN}hSG-zWpOdoE9=+;`S%L2v;0(aA-88K|n6|Z#;Kq|EgQo5%f%-!f&hfl~HJc2BiB3^rqc7PeeTn*_V#Z$?*nZV~uq`3W3ybJE`$E|)=5rS@g1qA*&+k#SS7Bxk;O~MBz!K{VMP**K?tAAQa?+Hf5v1$}CG*t`d4=g!1??h*s6=p=J1}2lf3U4;@@~f`qgk50q?l>`JixYvq|PWhRiEK<3@e7w0Pq>Q9rw3-<9p1-8i!L5oQmwPi$10$Xnfb8hBZCMZ=bE&dx9qlQ1Dw&XOF|nOjPrGp39AmGg%I_KsF<3dbXJ$!gro%-5oP?fecr4H?(_1x+st$sB1foVycyNW0PX`4C@l366#dK9+Y}-T^|tQSwdTl*V(f~qITL1?;Ev#LiYYW4BxxS*#)$ETd*X0v8@~gg#XMi?b~(msJY*<<u{|4ixY6&rcULNj;J@>X{*ruxxpq11^w9ri5$f?XP4O{i*uZs2r@Mkx!fW4ZQ-V{b`GmN9iS2WJ-3(c#IGX!cYV*Oa4<sKR;+##Cn#}Zf((vJ6}1k%mWq-snJ7#$RXh|^HJOEy6E|uR2Mtm7bKDz%T7+2KC#ZD*AVf`HBO*X=or?Pnb=I~0dF>UYts~U9*l1`ZKEsIDOZv61+geKLLB7X<x8-~NVjL5%jjS}0OFKdhwCRN<nd>_Bt26@tjV0zF5jMD#h4~*n%+<Zsm`Q7vy<B%UnF3_&rQBny&w_3{&I7egMR#I3>e)m1T?)e<N@SoeLLE)J<G$6>H@zD&f32S8eOeC0*2`{(eDzc&J*gtqtGyTQG;)oSdPpPNP!~AO-C4vf+^;UWXUW!2<uFwhT78nK<tc?XL_X4=OQ$kxqE}G|z9EEBp`b-0DM>E|NX~=pk~-}a59fD1jXR5V<s`Y!Anf8LaUu@}@w39aFreilmPjLKU8i3}uL+6h8FZvI_NvXujC&MhLcD-h#SZI+q;_#XR9AmYQ=SAGK{h;=n{c&5-LhbDaTN9qqu%4M+;>#E=uJRiG4ZBtnsSwM9d<-WJ-4UFADTZ^&v^MfX_Yf5k`zH3Px^9D;kIm}**m%f%1DYpZxSoaCuo}3_eJJJkwF9o+0zKwLmgTm1op}ZM}xNK5Yz`jcoUpy6_)>Jmm9{Nf+i8BPp2OZ%e-@E5K0eiKKoJjkBj`~BX)}9Ou@V<3^6wdxwapP?Xe>1w<3bEREll3RccoY{}@^0)#(AXiGNu}qg+n1t&g5Eie0AJN|8wFhM@o#P*X5unF)%t{W<0!{t%ZdyakWrxURaWz*w9VYo{<W$&zJCZ0}<dp{7nkK6td!UrN_Vzt8MOJCXtQBFslgPxJ`l9G~ees92uH=6Q5?SxVIHjBHv3kq_~)-d&-z&>5(ui=?}=H>nzEyLngcO5j<5xOd5`)Z3UcCr`HtK;{|JnLEYK|Niv6apgqI@b4T=s+vwT&2V!b{Ed3OB0=u&iRdc2B9XlOx4IU1mzkh8QRo%VgGSLEIq!HLryG5DZxbvv2wRT6Xkm`8tZ_TBf+05&pTHqwz<N@hCdn8!lDz+%AW7F(-R~^FpR9tAzB!L-!0sb0eltWfWKvw2@aL+!mfK(?Tbd+!elDGELC20-j2%r2e_+W>=SQU{iuKQ(c*jLu%R<YxbNsssm<20q+^C=1)9niFO@g265bbvII~$GlZFrnljmNIm^&~`VweIaBDL&R0sG4VC!E=r2m#`q?e*Wf#D1#NuSDDageYOcKHy85Nzoq{tf>Q*<)!jew7q&r4zV!DiUip%fx7GPm$Z}y-qi|p)OII2QS`dP+a^xh|DX5}p&GMp_&g6vI>moi66FgU5en8q(hi@KzG}ED~Lr5`yj@q*tBQyKGsxDA~LY>{+#Y(8q4pDRYkkL~4_e6J-Q>YPb9CxxHfE=l{aG|G#_XHE-puS`xJUzjp>lmcMjwPi(Rk*Koti?vKSncv5`U7i>7qKzMbW}Go>9eNd&=HnL_WUC=-64f+cIm63XtFSxPAV@9PLviIa*CYoL?$}b0b2Ex0N4{iEqU5Uk{!H7V-qSWhfB$A?6_JRBj_B3suMbviZmk2UUR;U@BSmRN|F29+DFScdRS43iR~R(4Jl#(j=*YH{(62fisZ4aCKM^SBF|YM0oU_lBo3N|Rl-OASSj>juM7va1VFp+1WUqqd$Pb#MqJ~0MKm=)p=_JqSd_<(iScGH;L43?d{{jLy$(cmiMW3J*B&!bK$LclV6YiX#xjM-j-<=&U~K9{kPAMT;J-H3#1~D{=Ao=8AK$O-a=L%DP*JMikzRR+X7&9QGy1i9rg~vlE^KXQM_tLLmC!LmejWT@>JpAH0o?Ni!M;*)Bn3z3o8Y`4{SVwu$JTLfsaR`rXdq+)VHWlQ;vG2+Oe?8aqhrb(Ex`g}mySY7BpbOfS}(VWezmq85P<6E44`La$AuT$miD?H-8(k%myc%#bxT&igd$5Aj8@e`v`UY|sYOFo(IcIY6+p$yoft_^Z-#_dthhVSSJ7ud1|#8V8)?sru(hsfN0~a2h)mOh!;EBItrl?)B?u$242}WQ7!&3shHH`7f@8#wA5y|ESb9H<HjyNDIAw41!n2B(A^_tb`~(k<*lXxsLwk+wu&5Ga^tC&Fl?^FgGW|f6Sd%4P7UV92xh`ZytK;KDc&H>qa-vj=Xe>fcDpP$h{u5FfqJ~`!$4#8NK<D5V9@OR0GyqTkF2e$h4VnBX3s-r1u42ib1QNr{*;Bc1U4}^=w=frLYTDj{lLIU6WpH)a1b5AQV1*8-2vZt|8ukmRdw!?5<?a==OWlVD;u&f^Wqt)v6TG>D=-D15?lgDE(d3#t1T!Cvm71j#@j(VGgu-eG;?tmo4L{j}MvB@3r{whB76&J%)F1-Vlha$<>raV5@v8Rpeg<9Y9_Gf4)OC(hg2Y9RZ1i!ZVL}lZDco*Pr{n8XU^cIH){X_Dh&TTGm)~9aWr>hT%}`sw+HjW}Mr<NllMI~Sn-M%Bun}sObUhV7ZJF=#ah3w$tUQZ(OoE>EnxfCdOY4}7`HJ5}%!DE<irFnFXLN7Hn_%T-u~6?0h&}s`F3PO%>I(@eIh@e?d$4Ok^N@Z?;1r1F=_%gGX>(*45Du*jD|;Y)dugeAK?G0en8+5A<VAN#VkoMSuw-j7z;*vFpQPoj?bI09^b%YFm&OuhU29klVz#=o^&sns=JJ&PmqGNJ0=5ekk#;&x%GH+Co4f(sss_0#P8zixoCQ-r3g9>#?F2bM3cwGvpaW)Q6jbY=?5ZOn6sD>wsf&2~)BdavR*)%WQ7O`T2Rp@Y&EciwN99_H8+y}aQOZb#XAFz0BMw{^n~-(Jet1cE((VY~t0Eqvdz28@a5)MM2g1RzSyJ!0@CZwj2=mD=KKk>iTWxjmoJcZ3!emghMVOBeo&^m%fPf1`_iwQU_AqVKR@|KP#BM6~G=2yqSRlppEA?~MEg@Y&#3Znw4!Y^ud5jJ77G`feCz_I{`UmVvpG%!1(V&*!B6%!?Ta__SX!Ju4%b%n5B0*@ngP4rQ*h`mf6WmjL3<AKrgj0?T^u~j!-rXOBf<&ZIPu(mr!#qjFR8)k2x(~b|$hIPh##(X8r5tI%no@_g;-i8QA7Fz)o>gE)Wwk?C${tyRZ+IN;P|xC4R3gydCyBp}Q9ktSfYMs-bnGXh9Gozf?R~b2wl@)+U&qcg4>mq+z7&PqcO}XAdoHfhs%ETPAKIn_dpq&(GQ}ZGaDPVQB717EDO1N5u^S7IY7&v08;+kd7lqq>i7GsW9tT`bh%X}kL)b6f!+3Of@>N0U*LdfUSM7m+94LB~mxmQ8eIb9I@{*G#R~wuw2MviTO7$9`huUIXN`>=)jBtF$j0vXjH=}6V_#DA4ud^1cri|?lMoI@@W}K6ol*v>@=*UGvsRX#CU8KE&6FH`{z4$gE%4oey4ejF;+mZkM4U?b=$e&_jl7^>Mz+CZ%J9|?snflfo0PczMaSq;PoNq%54>&CbUDQU5&!u<i@aw7xk39sTS?7B}NQO+&tP1FY%N7DdTfEcC6HqGX2@;GkIboZ>s$A-fLbEoDRK-CPyMr;gdmG&r^vx?Z{R_%!u8glpo%TW=3Z3)`QwEgqW@p{x;^G*1EmWSKQZs?<YVs;l=wLLXe;V@6{7?BMB!I;D4`cP6cOq=TxsQ#Cm)fi470W60C!(oVg31cH86qoR8hO-Z3c`RnGw=YiTTJfiRLptkN<lJHDmo&Pwb|G35y(9cMZvuQRr3!3mg#p^wrUNAd^u=6x0jpPht;4vUV$o)atbqa$Zct0qiHrGT%D!c&8v|%4iE?RA=AN;t#=d6!X^-CapA4~O|Z;dXcI_W?wmzRA01^L=XH{JEGOqQiW5?V4XMzDA9{sBAOBL<8NccnMREDj53OM`U%{CryOBIX0bmHCHmc$7Dgl7C$w2H!&5;cgRD5^&>8(-$uH2+HBsxw}nwdo1n~v040EgmV67uVG+Aa*Ca=<tI5TvB6;8ib=2Uq8}^phjHvZ*@^@jRZq9UQC_9h#P$4_+gv!hZ9_Lkyl%n4iHW)M+VySgGm6|8ge~I{<EaLX=8I6cpYt35GY+Jl>{e?s49MDTKH&Z*G&&yH~H7`zG(c&Hu9aaGzCI$q`7}897zlt3J6?<{x4NcAc?8skNN3G(H?fnI@LN%8-w~BTNdj)Bt;GAM}C99=J~MC7rw!_d{}9G1AFWoMH;JMK|N}0$wD;_zO(1^5@^bQz^CcIfl^DrckWf8aR&+p)l;Qq5vUpA(<UaKiR1jZG$VeLfu@=@L7G}Cx_Z2IA{x+DEXn7%UelrwS8xr%vAD?YvMnOuK@c;0+X-D6>x(gPGzs{fWe=qs}h4GrgUla#8L-ak0$OXb4dy<dQT3kK6MYZNrk9Q3wzMq^?6;o?ML?q@XVfe-_#G9+61g2l+q3)o&MyWFWz*&ksYYSzF9D5Mooy#Qw{_lAo}!l#);}8>UhA9LU!GLa$Qy-30ZZo6A^o4%~LDk)EyV^==7R0G8IMaw6;p}U=lw9>2~rc`^%(f)1zpfDj;jdudu@C8CMpu1+>X`0{1)uvC)!qZ@FFG8u!<f98`yP2&G6RjFDR{7J9S+DTpdsb!lp^NSGyK(+v@yvrK#ohiJ@#ZaNDL9tb@(qfm%i&5VyZWhJ5om>j*b;(uNo$a?9r0J?a(A^4`ATdWuEXZQmiktrm;e$8QW%tuYL(%Y;-8*qsd5lsv^8<@t(o|L`Yq+2LmT`Ljk`^CHS6>yN-hJ3gsZWzM}J(OIWwb}=<!Kiw6;f>k~RtM_V%C<|Mve9eM$19%1yc2Gmv2?7>+RTJsoR$c_j%HFv2JJ2k05W5hCgUCDF3$2~#_%uUvWgFb(YvwbCU4RPOCU+SREmjw-xifvP=5aaM13<x_-3tF_#y4+E6I8b%nxg9K68WO^<U_7+B#`9`9#I|KsNC7d9m~rMM83sV9Kuzu!c1i)J79eePXGdT|yDWSNgvimGd8V%_fEx8f<q}vl4{=0kO)tE*0k}3q>MuMMn*-;LbS_P&jCsAf$w_fef6Gng62vwR~r2VO4;^3c>}yZg>Y9=idXq%8xC1(QkmK;!7Bdb+hIBo03{LjnDy+?7wjV#&DtRld-;cIw2$uVQz1Jwyt%jWS}VdPPI$>dt!hy_HZ-sa^IX9`F<a$%xScKnMR^YTmpL5IyIvie*uZyD90Z<QvufgeoV!2;)65*6|2KLOE^fe5e;4we;VTnbsKyt2dzES<ff?kp|ek+*vpyVtSSp_#d!msoBXsoi{`LJ`Vq?k?rC8hM%@9~xu%Cna=`gI#oWD{T!GfOz+@ciem@X_Lhn)U%}AVaDV)X5D;A_*LkXf6wCPe{HX`e`v}pd2W(oEvTSnMzqQ1>satky&Mu_+G6YsUd1M!VspPA4Uge%}O>OV15%7y&Gj|FHAV7*%A;O>XNVf3gC1}7xl<w41ZD>|?P*#!;YE+ZXu5{W$3JA#f0p0q&>cV^daboAA~yI`;@xFMt<5_za+nrJJyWKOrn@L_>PhXH*Kuy)59ftmD*Vxx*SJ&FRPPRA!ySL&R&o*dRruST;^kwMTHi-(2=d+9L+vVyFZj=cYKyje8(6^g#b6*3{Cn3Yv}m64ca^S`jnYV9~j_AMse^ckEF5E*D2osVJ43x}hAl%G!0fbH4UBtm$a`^}w3o>HNijN{oTVlF&8=;mcGNlJSI76F?(d=sFu4hh!3cmFqVWMY#LsJa)x)V6HIC`O<R1&exo8q`(zL1t&F;Tvz9`NEdTL}~E*`=K1s>=iqdKZA@=ZWY2~%GGxumGgUmDrvq9TrHYUoot!pMNY*_2=l0JnWENu4pFQ8<#}-R<1<ix58`E$SGAtTcR8LEGX`lh@hS+)yHv6~V}?R{PCL!RoGKSs$VIr1Ngoy!19;M2LFOhk6$>1&7`yXc6s=1AkI0#)&&Q_YqNHXV1;!)vq<R~L<-aKCO^6~937N3z#Gjm64}fD7IM(BcC<^fG7IFA^ow_A|J@dJy4CgcJN}2c{LWU=R);u1u(9Ibs$f%cdm49~+R0t4(1OhNLr3Y%pg85JsZm@taV3rg`o<UwB)QQHHsMPiVY`3dgT(b{v1}HisxQ{HW=9-k<r(f1NQq<T!uz@qCAJsN4d1_?pdFn}beRjMPxv-&T*EN1+NOg>&>!9?X`Tc@}F}{Ia!<QS8n{(91CxSd5SK2VCH`zh}+RViWGqjzc+dUszMibhM8M`5%ysI~nAWd(3pcjqMY6K!3DY!-W8>e(8)0SdW#|UtS5a<*qRQsGVjjoC*Ce{Xs5X1hcOk`QcebNfMSp>%yLQ!IqrwYkHfEM9L4#2q<(<naN698#>Dx+sSO;S>$HGjYUUyctRHHQbe+6?r&#0k~2r*vlM-*^EPZKjf+of8jT*tKp*8!)>1Klf8#k+wY9-Y<;Ng4R^rrTQz6XWi$uBKxr5`B=&dYHVsQc*eEEOxCA;3Wgh1i8u`LPr#A&X!dsnSrqFo2j0mc07&Nndh#4cIhE>M=Fj981DyDpL1YMrHEuw#%SQO9)LKU{6@$p6&nxN+TxJ#UL>|;3ltg8ca{?iOo6sTqhkTHM=Fe>5(-C_Rp4pJ`=F(;RgCw+uwZ#n@P(WjpMfAJ*j1Mi1EL6H;17n8CQr<i&+Unp8#;nNF`=I`dGMIE71q{9K09k;_rBL(Jelrgx(4fMn)5{1B3?i(U|EHk;HlG+{Lc7;%eJ2D=B`Wv{vh9PS`dWSnU3f}yz+^N`^Z<fr?3HS6FNGR&b~qJbb6ff%UNbi`A3oF<`cKABhTXiNYI$tHq=!zOiZNDWa=!~PerhzlWHI#tOjIZsZNK^2A4s58bIe2BrU9=sOkbl3A#>P{A1!;;YEL?m*vgf4MIcI)0k@RlR}kvqE90FyrdLDC8NxjZ24g%gns#9b&fQqtyS{~f6Ai|BRIAbFx_-fWDQ33*{xE&iq36s4Fjs74`PAPl*gl9cTBHF~Iz1W<C&S)fp~T*CfSYKoIL1N!qIRe}x}VGHz+#IT(~xw{jo!E2KqqXj*;L@LAs%a98~Wd+kXH)DzYn`pYC5DCjqGrkJK|l?c+UuNNDdfp!i%!NuG-=F>O_Ar1%DyG9?G>ytU!N0N;C}7VE?Z4EUqjQXfC%>F63~th{kPJ7Gqf@Kgd^AiZB3n9u--Xo?AmG9?3g!_<&Y&v0%QG;}O1&OqJS1ezr47WazaWg+OJ*G$i2HTa+X_p=A_|C-tCWp%k>-&{~D1@crSwJbL!Ur&6&fb-ZblES9rSoB1d#@+SYK#p_v`g@V=lY42c|e8EU5V##8XL_Z1aHXw`sBec)#Y{k^&xflbWc>sY}E&!Gy+)-#}K#3@0_Sb=Im;(L4Av*lrpjYi9xC^WW5^h<ifRw5K=X+SUb9=IxSYcHH{A)V4E2bxsc!1bA2i}tko~@>0InIfJL$}0dO2dz>Tto%W*z_zkrRjE1`Jm={b~1nTDfZ`60?1n{BF!FFAObW?Y|~q@?whYI>WrN)(?{hF7`JZzIsYlKIsp81-&V!=8>JtQXlNsMks@^|XAmYZVN8!}FyWO=XQ??q{0=&sil)<fN@l3%k1jc@_I#mhL7vy!n__3d*v0q%Xdpm3E^P5Ynx;+m`?>}yx(p6{z`fNbRll3Do{eTzmdPWUvC~XBVnA+#1~dgH?N6nKjQPIPFXq52N#s}btj%P*9Ws8j&skh%vphrbamU5RDd-hqEwgP?U<{*+@5M@E!3xi?VK%Le!(0~+d~7c2s2a<KR?P2uJ~=W}+l8$GH=4#M#jZZ(_ZQ{$flCB%_fE1@j<}CgMw?fYj5t3>Aut%|%fbP|h`Jh(O0EN0rVN`_I3$Veu6MpLXz1h!5Lc-R=yeR?u4G`_8IGavFPVuuK2YRrIh`qZNKqYaO8YaLsQ+XNp<pkyj4K;0^zbTY=mi;3@7W(@49)){6-g*)%n6tyv}<M}iS<%dO$+2dV~Kt)uBQm6AT(&2J|d{H!P|Sk4(yShww;g>XB{Nc$v&MI6e*aLn%amYQd49FOwy(QThODM366Lh*}flB)W=W;&Nf2;bDdT7!xgW-RSzFR9p%hWbs$-}nxieX6dZDfl^7x?;}Nk*oH02TD035<FCjdTr_gJ&w_#EIby}>x#qB_G`@@((WYmVlvz&wf4&dd~`~(sJpk!M@KN~+#A~T{DkV_?F<i?!$u>LzI9}QqEnhV9pU~;5cUE>=&p;Og=Ax{0oP5zOHIz>UPNkNoUXM>X)e?3jEP2RO4@En?nG3Q0;^d%|oysbL!iHAR;w)@4*D~0>|vrw7j6j%TynD6o0^0VqUnsV&0nt1x`9;dnci>uwNGI{4z^AE#Y>=L-8F@}E@C&C+*KuB_*aK-fMtKegm%s@w&HAaRc&=cJZ5M6+idenc)x-=1Mi$!0Bo&^5F31JNHPwXLn$b0J^C&sDLY9)z?uev0^U?dXn=<3F!J*l54v~8AL@QC*qhw~H=F)W|h10g*ERiGL+ckdIL^QsUn!~gVQTeq&hcTLS3=7ZL9$2str0O4H`CV3SZv*Qx)^yfB=??ewvF;(6N#3d+-G4!OZFZAtu-c^S{UmLK(h&+j$q$}hzhqVrt`YQ8?rVMS7Rig$B{(-}xwRePZQ4J!Tab}HDe1;BqNP000lbs5xC_-nq#{cB+lPvlcCca>r%vyEleCmYsGb4m&=W!Z%D4i78lYnn%SYemXi7!Op1W@CUb`6ck%n@w`CEuvGXMGu4i$u~28`h!Lwjl#olAX!@4YUUU_Ypkcy|&oHl&UQ(2I5WgD}bN+euQ=W(8&n!3p{)c;AnA(AdqFO#{xmpwCPtzn?7YK4042b4>|oEpsKBkD={Wq|JPgvYJ=i{pQDXL6_T3*%Q;xlUCN$2>p}DdCDW4z&|gQwX@~vegO~4_A`dt!gf{m5$|aN59&FFyzy>*z(h+u!J%Bb}fX0FFUZi{Y2!K}z`hT4SMh#ILD}f+iP6ep;!#P?C{eSV|fiEx8Noc%}g2x&HY9+aRB#Y4=APdT|M008Te)@A_i-Ke(N6Go&CBcxMvyGJM>3a4TA1D0?6x7q$72qOTN$*beDjTTkRb|N=41VZ*NaeWQ4aS?nm7z9t8k<ry*I$7kNlR)aI98F4un4=jL`8EJ0ID$qr=>SD_~0Z6H9<$9yZ?T1KHA7CzE~x#VIy<lnJA_m7*`WY8TcRF4*>7+jpNMx$Nc}2-T$XO7zQe9{s-4}Q*n_dBP@oy64;5t0bzj=dBlOu^|~Y=<rhyX2=_@bL*kh`LPxuW5t*jeY=N@LjDc9X@V4`&1B0oHjS|IY`*B=L3<m>kvqBPLq6n|DKSfY{gHI<O3BowgaX^g*l9&b(856@|&9jx0gB#Ita2Sph;eju>Bv5LVI}+wbh(s;!IlymbNDt9WSB3aF(@)J{+I^hAAEDC{zJL|znQ7_Qsoh=3r79U||A^eh`g>LYpS_feS7a3f0n?Yd6borX#A?77^MT|uAw~GbiIFV|Xwi{{YeY^Nm3->FL=LvN1_fS2EPSs^{A_?>R;!F#=A4dkMkQ1MNF_|g8D1Da5CuuFhwBO1gWZQx=4{zaltLX7*qPIDCZ9hgR^+6PK#=#g4dj6%ILZQbuEMi|u!cWO**XmylTztVl#cd74V)p=JJKl^z%#W8kMf)1M1hCN)DKF!JQ?wFnyZOHQ3g&M?A9Al9#(0B>;Q;Qe4?Abl`>g$Li1Pd@YE;kM=o4}!j2xB+;EL3x=LAwqO^BJpW{K4F(j0MsnF3;1uEI=eaz8p_nQJXtTThVAq`fEki$K-ViaP%7^`M;4J&(St;h7B^jyA*5%fUuvP-ElUY+!=X>pu}cH=$Mvg<`f9*_0n#s~KV1B9Gs5{4um$$UVJEK@%PX}UYMzQYw+;a6hn3zm4NNk#~T8Lcwkakvuc<?nFFY1y1}IT^<HdAQAEm#ssndm4e$B>9G%(cIYtKbP4MQUS0-H8yNCfd8ArdIJb`XLbsfid4{D0nCHd&w3hSR3Z+C!(Ij~8@$haho^LcDTov7l&*~4-xRJ5=XRV6PG_b_G~;H$%uaRDEFarC4a6&Wo{Q(XhTrj4wBgzs$#VtWSzSg6U$N{eH-(ay15~%FTSfCnDi{NQ`4zVnjy+vo&Q6JF8>do|FgUb3g&#Av#X9{2hk|qcj5+htO^RQ~+X3Y?Y#ZvS1{`X{6(93C=ROFOtug2xwm;?h7FpWvXp#fY;AMY4QQ9sTb3PT@a^N>yrM2O{F^!=20zGR4l#?d426=U<MvOb&+i(iH2EK`!aRLxdyTa*;o09g2Z+jwRrI(9FsQXZVU=b+QvRJJnlNJp?vB5hTNJMsD`p00KPOATgJ<Knc+FeF17|PCieMV<CVg3D~WJ9^It?OR*BXEMy9YNo}qt5U{g8gSbEb`KYx_bDcbr_f=uD{|hyz4mFCmTZEtn)%E?P+esk1CoqOu<ARYBg-{0>9&IH9TIq7}hYo-U(xYz$#&jaHoL}#QK=k{5DYjpBmoq?e}`9uKfK`$axuVx?%O8w|Y2B&!7T4)S@L5Fl`rBke_MMe}n8B;8N33yZE+aHbc;4b}#L7obRd}q*=#q92nYtsP*z2F3A&_s^&mxl?AY&>c!v{Fi+MESVrOJsKiPG$g^oRc<rc|AL9l8`nL0JRVF`6Yh?W+vWz=;?v0M&W6l}%!89~C2!cKGL8;{LsdFfW1rid+l|7n%fbW1E=LsVzSc3DM)0uS55|k<f?dZJXVKR<dKi9x{;oucW&D=4i&Hao`x`(hdFpFWgGE}?@cxy4!6+CW?rao`$bw33#oINNCnOJq_GAOIyHD!~4d<^CxJ=72Z2zy{&gv+zurbjr<rCj0r4R!*m;q%!M7@sxR1;bQGr7#D_@{Zt+huvGs@*PuJpEm{)_qRu0iKi4uJBPM0QRRs^xVGjkT~&>9CD~3mx;@FAcyxFr#_({wB0dLlrDEclG~a3{GC)M>gkZKWvGXC#Z#e57gZrC$N=J9zgE0d|ag-m)PU(P2$JHxSb*+BgWSXgGQjp^lZ;W>$mZ#P5y;?TZEVzii9*{~!4&?>zLYZ?DdGLnNMD-7gf?U%!c)<t-%uxz87k=2h3iF$ePlfKUJU{9+k>ckn%T=`?WI6FmTrG_(_QsK4$;fS>4yWxJXUxyrAz1!$AxQ9@qbEvL@#`wV08j)bP-4E@Ec-6btA)QtI<=A@T6;XaH8f-2jJ21{yjc2lUd}v^87-!?tVyDvQIB`ezzU~=%h&mG8Rp0v4kP;?LvWW||Ht_{p9$!&#_RPg%}D>)wPM6P;LSw~Fi#K?_Edf>nY{>sJ7_BW&c_<p2&!`}j3763i5-%PA5Wf0qnu%n>izkH-{)pN%z+Tjkc8@h;!zlKRZ!b!DJ!#1@wF0H@QMfA06DA(76dAMG#3_prW_@q@MAvXtUg~w)K?ps7lA6h^i0g3BsHUAF!+e#MK&^+tk(Kwxg^KlZO@7AAm=wHg?P-L_*4~qG~`Z@ZV5Veo6Z-WRa?U?|743P*4exoL`aXu?2?;ZRj7kV;n7|#H4tGFsRevB<<nJPe6}{a4q;tZOuy`SNnHSsl`4AH=>CUPSP*Dv<!=_>8W(qPVjy?}5)DsO-JB^>5~v=bqxesUl`7gZ2sN=!8DeVTByLjPf*j^W>N8wGe-Yv0NKWO`Qk|fNEG!^;>P&qeXByR!v4HH41(<$MVk331{hFA!!=Yy@x1}Kg6q>8x%)qF8A^oAUQQz~++74SS^f-4~heHe_erAn(-T;TDPTmT;602sg3U0Nu7hZ+4eD)kU`7nZ)1|_m@f_y;>Q3Gw?6xU|TXs+5>u28!x2t#5L)J1>oZQ3Hujk0%k)KQTN(xQ<qX)&~;0V97Z(@;|ukV!2(6ww=mUMJHXQHl&)fi4|3H>b0XB$zc9S&NVCVqaUm7y~_@RCSC%RZ@fzo8u{sylj^>MnfrJfKhj!`dG^yigp?Mcc+o{N!m<cp+H{9tUUJ)-U2rnOOfBrxOEGa9)yD}oqsNzjR7-NQUiE0tuJb$Ea&B|>}6tT9plphf~5DydmrdGPaIJ$VsEr0@_>oThuVZ*vj;xGm6lOoggg<mdmH@Al}oZ36Fm}x2H`BGb1b0M5^Iqxc^3s1aAO(Fev`g*%Q$B1e1qvBxA+QDjOdLdkuMwMT(u*3W69tUct=fmNjPFI?E=g=_D6ZWfdaujH@BP9dy>s-_zbl_BrfQ1iKxr6S5`iC%G8MLV~4#vloCo&F2o;Hi7^-J;M)WTS38pV1uj&m(K&|${5~w`VlXl>inbnDZDU|m35lwEGzIF$2C!QWT*V`GB+p4zVx0yC#f(7+qdgnS$CZ`S(z;A07NE6rki!t<Hx}kFB~{4#pWreL-VP_4;cBJe(?sZVyGPZjWP)pQ?!{Nr(BX}x#?HI8=M1P5ELi88<T)Nka>n_L07YO-L<3Y&o_hgI>*Q<{Yto$}q{^lqnbXcdY(9X4naB9@AV@;tn=-Z8A%Y^sX~d7R2V6`4w=4@e3o_Wb2NuD9PzH8z_bfBq*D!lONCh}fq{D(;g>y3XnqivEEsTQhC1?F^<^iU0v!O_utH_L?-(ejYBl8?Cw+QQwx~PB>{oLlW;0fl4dGTM7gi2S9HcDTDmv^WwV#Ll-&?vJb!AqaqB7$#Om3Sic1!jYTx?bR9?zrXQFv|mO<B|yjc5~hl;L(zH{mN_3cy3Oa5HPvOoIO$Lu+PrCLBzK!o%mW_Qha)8;IVsE{oXk!Y#3xH4AA3BENZfnn~nX#iv9i~{)W7XxUZ4fV2NAiR0+v|6P#?!#I%kz*6%)enfq-B!{vmewpe;6nijE{LaZG66{c*`B5bmqT-yq1?&UCms<3ZH#p-X_3RjKZ(x&QDYq@p<=;`qT3w#&TFqP6_lgA1v)0yAQkz@3}9db5*Ttlir6FD-?SNNb%0^T2MjgKR{IkARvLX!x@r&kMr?pn>}jh8ijq%PO7m;+U#e1}{hNLx6y(}z!$X)$`MY$^vJpQ&nQWyFO;6BKdrzR<*m;uTI|fT*ZQ7c6*^WfE${Mokz+f;}SgjItm?8JYA%AjZv#<Dljs5;_ZO1Yr!w&mdO~!XZo<pmMADdoaVsLTLjDUl=7{_L$V=_98fMB;tVJ9JDy1-h9u3v{=faR|d`%?8j;0^9)X^=YXD_>V9S*AZ=lDC+fwg)u`Lb!kzB5&cm?=^|cyUmWkn=D%ZBQr#q@ModK~I$)s~vKGa}gaQK>O*{&9yJL8pY=-hR(0pd+4k_UO#uyk+0<Q?9R^q>VSLn6&HQb=9Adi<la129CH0FK})tTk=i8kpdcxP<t68T5^LT7t?g`{7R$zA;SvvZmhx2OFb%c<bc)f{%nmO8GN&&`_=FAxvR!9?1Ce=OV{#kykW81CVS4lEBWg{rS<d#WTxx&=3)x6ibKO8WGYk4!XxhdOMCmbVqQ7BiYy=EwKj#=g~cG$4KdzOil`K5yYN%tctbGE9=$7ONTo4MX<@T2fH}9WaXBt)eP8{3P?7Xl*_dpkrZBnTkrr{7io)3hVBv!5c^#BXLw~nChtBro=3-FjpyHO_G%H<+vAR3(EP{=2+@@GDt#pf09(g9t3uh4F+Z>6{rBlO3MGeg@GEeE8-5%C=)kc+F5vk1@$_ggOs2&<)k6;(3&Zs+*c%4QB3GUous%GWtR6?4@&Z+@4d-fI?Q?h?W4A!Js<YDXBjLA*(R{wiAm8kpsm(b>y7A*cvp(gI{ula{<t!yeY2ANDQnBk~rod|!@{I}=0ZZ2-!DV_dj0DMVae73sjaC%lk&e@G{HenS<!|fER@Y&hS*EP18*3hoyM|j!OU|L6Gf7bz>c~_WU8%APHuL|}TY*IYxE(;38VneM?Ml@s5TSvFrg=-JES$GwNTKoVhC^tJCMSVKsXXmP&Jn($S(7iiB;_N`z)qd6%uU+%p?|SQ8(mQKRk^xhxP|?xMxUef=K}nQHW2FN<28(s-w}84ydgoqN&wB{_R+gUwwj4#Pq`6kS`+mC35Vwk3k$j!{NdtpUS#q-n&#J%gmPaGrT>ZkT{g?LA?li!ue%3jNF~K<DApc~t~iYnC7oCauAf6wm1cy8_UnQjuzmm_;Q+E#J3tb$-jw~z(dWd+tnv(lV_EX_g^`$np(mA+DQSa_{XiLt2vaQAv+do38;<geh0VWrmY-#yh(=7@0oP+(;;grQC_==YRK<^gZ3B1%v9w*c`XKJdLV>g>9HOu!xrxvtkY6yf#tyW@qauXLOMSDl>4IK_gc3c<Y=XG*%^3%RhCv>^nvuw<YP5kl33kvFze7PB1Y(ST58ngbN<w%KIR#|3A)zp+F}A%0;Vm#YYZ`-s=dqvVDS*dA>-{vU^_XT4*N$8qa|nq*r46Dw>8YY=5UzI4K&5m_lp5&u8!&W>eGC}$e^;o!GmE&DW{Wu>Nmf3D6!^Lvx6!zY=mhOlP@`pM`>fe38J+(`e*Mv9sB0f91O+_3X6R5yBV(tXSdI1NnZ)lnZ&5%oR}r-hqAwB93X~~UkCM3nDm(hnC)mv>3iLZ`y^YL4(?g-qZe<CN8{y73Jq)h**!mKT?<z)%@1S9L7j1N_UyWpgE!lQ4y}7X6x)_s;s`f4*_}-%qr=a*E#ee1SqU6bs#B;#t+GMkls2NY6v}nuT!VezOEp>Gai1sc{BZlV$-R>V*?|MT)Y=$U&Hf7W>Ax9#1h+vnCM5V1zA|M-6Dfqw;wlLmyE#wG=aI#?@UU1(Tn;w{&qAb$rM4^KlhG+U?rKiQFl{iX3yw7>M)67MuHctkf%YNrn8Ii%PO~~B5&+6RnPf9D}V2^9A`=pPN-7wDtyu;DMS~<9qcmD}VdDsP#15qI(0WiW_nWH0-GIUGRzsbd$O}@{Sl4ernA<xfvp>sa-W$IDeRoSTdgY8&=An7Pz06$CuN9SHKx_D(NH8*ArKjv`_Gf)S&PV*T1K85GxX(z+#UO+h?p41WV*OBEvJw$rM3ZniUR349(kpuKJbnCmfaBdPCcoQ*^!O<GxQyA1saw-h3|4T0BP&2E>x)3u{4CONf?>($s3hm;Io4I5W+*K(el6a8yQ;z#R>(@>tsIO6U3SOL8K8Rk>$zgC)(rstfAmH5snI=i!?zdORGVX9ajsQxz6FYC@zCGsy3L-aivEn&v2+M(Xfk{0RAK)ETl=LG!cW0u}PTbU~5Z1e4ZPb|i6#Np~I=~MJon$#@HOD||-g$CF{Am%VC}rVm>v7Y`h`X6MdoQkwp!ASvmmLzH%T1xZO2UxgKDj}nb0-I1_03j-DS_eykK<`bQ1!+Fl924U>V19KBZLM*_nT|M3FS@iUw2$ZFvL0!g{wHDX3_^J{nPS?e^j<=Q;hURCp5k$?cPH3xJZN1O6mp^V<T+RKTfa#5{B;tCJ`*#?w|Z77amTO=_1<BV-Bj(LuzYiCUIDG&zDPDM;436!PE#^$}Jb8(nDHW#I2j{!Nboi*WZK@1Q+@_;Uf=a2bxkMY#J^crDu;9;5OD)&)dhgWa^}TS?LbfdaEIf5D}RgXl@yVOZb&h{gS#lkT|C$%4<_B-p8QaPAhNbKhPjTDsr}bl$9&7laPskRlsU@NtuTcuEi2+X^e#g=4l86JcZbF3rL`_j<zmztoB##;>{@%oEz;kL$1-ubJZFSIg^Hq=GPI|N9EvjvXzDbBSr|LZguB2nF1?GFB#K<-rl~SU*Hx{qZmB;Y!ON*NXufFSFzJ3bW6)^7`~`xeQpRhKw`NO`+d&EHOciS%kOf<FRuJ1^a0r@)9AuphSTpLpE@pvWB~f&N|4hdTCHpp4wGh3QObeqFiwTyv?=*2D6)6;Is~Xm7K&Nm;5>Z{(%groCPHP3;~cwKTk!|MH7nV=$H5`nat`BUW@f7)+uFLeq@oY(6;WvRZMRd!TnmniNQ}^XfJ9ZtUd&FQf!5rSf6~vxZz73c>ion$NAL!rCEVHvgj~nCpw4S0FMjj?bw|ZdKB17kZ2%{vUMng)7cf7=;L%no$AWYwP86mf_&7<vo+O7OgJ$|hrvurIKDyyjbj1`e&}nyCehtx`n`fIC&OaT<K~}E2MD6Z#5g9H0!Tj3WFP8_l@LXEE;g)W2=iRVyC6r7#fiPwk_^iaT-bnb%NJ&-PJT8QP_=_K5%%2-F3LGWug3E#!j+P|FZRR|3-l4c!z>wGJ=_;$Mo52+Q=XF&G*)xIuxZV6yP@?&;6pTj&#@D6e#~zVcb>cw0Jw=|P2sVQ-3puqpUZzz}?6CjRk%+ED=`y}7h+Yu}SlCLChsu0rATMuD1+|0_R<3R|IbK&wn+tU`m19CY;&godfKEH-=$$6oy5-Y4Cv59F5LhAs6}{oGF_~%zL%#;bAxqRAb*WY0(N6B7$|Ur!8?ms!#TU_w5kc#MT?JN9mWACkk%e_|6uxpi97#bO=OyQTnaF&&+aFuMVp#GlLH$jb2wI;$Vah*%TEJM&^5TWTzH8X2LM~AhF5V_FXsUyCg-sx^59OVC4%-+}x08)}MjyZDfz+<iHjz-F^Dg6{{lgzVmG^r+O{a9!tAGxi>S%sF579|P%3hYZlFk*#(O+avPWaZpEf&D~MJy61H+pw}c@^&BL<{?)IPRol!q~7}=nX}|8+W!8q+q)<QdA8BfkV%1vO#|jEC7E31CX3iTK8arKCbo5uWj4}T+vrTxN5pZKJo3`QQ~7_HtO)Y$aDeta|tw4l%j_m9k2m=a6h2mO%n-Q(smG;E>&bMu3`~|<RFr|7@072_TTo>Oode81oDfKQV^fXh58yH$ZehKtj5!bEGk;n?Iv3pQ3U`k-HYh&v+aq`B)Z0hE5mxWzF6$Vst6YBBj=_i>>|j+a6f~0(w3kB)Sm0T!%Fk_<cX><aC;39k%_Agr!aZj$xbVT3WZqf855@m0ZPstH&l0Hcaw6|gU1}<-M%)Yacy<lXXC@Tn!F?Z|L}wX-*?F6EJ*VfpX$WWrpA|BjLDX>>WpCQBOye3#}Fe%;K85!oZ~ry`{E*RsL_;#eJ32fS{MGM2kC_9#`;$z(wb4}9V9YLY|e3?5O$Q?zOazY-KI&dAgvk`@6(@ck*-j3zcV%P*)_2^B_S8Tj^@FQu(`O!rM58sS(Br($8Frx*a+0KG?6n)(^l7xu8*rP!Tn8=rM!V4f~6ID|Jd~b`5r2fKr;5%Kwf$tF`3CVp~*LbC~r7gh43Kvy&_r~!^KC84;KN7xTsgNy^sTJoD@x9bR*wmwcnC>q8GrXz&+!li0Lue71IYvu2f#gY!YKi3E?WWV-jb-2oJCl&}s{&aWh<YOSeF#T*m=#fl0v2fZ}Dp{PUU}N?PNvI(b+*xrQ#L@7_|`o&^wG&jGogzsc%(;#Xc2M2k(lMiGAsDBx)Uo@os;oKHn>)IfrG&Ad1BzJK4ehl#}kv+7-=y(Awes0)l+fp^K~=^qQXM4XoFw&&JMfp;%}vF6IirwHzJi)0%Y?;$v~O3S9!imsLsw9~E0cqtiwuF^)*Dmk2dU|8j)9nTts3JStD*TH$L?kER%igPQZ+m;cNKBl<`b(5FnPh79uQFK-yvKaw4trXK!@ErNJ4F%KQ!@L8Sgr7Jq+d`CZ5#J&PE?N_<dC;1O>58!Wjyvoz0cAE6mm;7;OCk*!m?=u^4E=)wf|HU>QS2}4&aP853Ny<a1I$L6Mb@0i6}g-|NJT#FjY*Mlh;C=H+}FZ*&0ySeo(Zy^QAioPp%wBFb-*)+9gJ*S_Ef}?xkxs-K8($KRk%A&KPr!-sMan1V~2IRo;=^VRl5rAqtRX!3#+@8=#>0R<;Fw~M><ygSOQQ}-Q&dcOYb%_K<ViE4My@v>;|R+_3Vs&ixL21%})_?1BsG2IZLB2IY~aAi?f#y9c#Yqpi~qFWNhJm)pl?Iw%GE}MywsuG;RJ7wz~Mm|EJ7!KLZ<(Mo_B{IXZfT0ueXpNy~oBYlqM(oBT8rj|xiuT_w&TAe`HcZaAc()o9uh%Cb)o`oh!gS3AN(2FZQ#51hW3gX7`BLQy7SASrN}nGbP%{eI-qg6RkoK+Hhg0g92JiPnnO!;!f2Uf0cxSpX-5xyL96BxxB{1H2OMDg-sw?d2qU_z{e>9S@8EBJ!1pNMwrb%>AGX9sxoE6%G)PJ4>sua~!lejm*$FCpOM1$!of=0Um4^Z-?2~;sKr-SZDPfT-_8)9ummy%{_qn@;tW~zF$LLrE;r!;0)g(=ltoa#M4T#_{-90y{9*+xPAz93z_C29slM2^V`1c>or9Lb0Z1qi<mEDjKFTlCC~lOFuh)82X-~NR4NwN?3N6Po^&;5`oX8&)ompR1!+x%wp~Ka@ku_pctFgr_2BVfTW=Cic~nP+rh(@YUN)6?rl>5FkYd9!Z%zHW$;B%MF*=TAsK?N7J))$c#!Z9F$i#GZ&8C<qJ{ULY(V9d;knNNRUY!Zu()NJ0ZuIvL!C!fseJ{u#WpjjaUWtq(jl1egx_Pmlp0aY~Vg>RcP)R-2C?%A_(^4lR&2Hg)mtXnvelitw!9z=a?ynLBAL_bC?9m{w%z9%26eGRy@#7)hGmQy~F-)?l#!3`A;*>oqRU)2Iix>48q_+_LUNCzg(+^IJnu_bPM?8p7QhLfe%;K_ms8$pgW<84^+LScYdTiU8Uf7ge<fQ@{vh}=--QUH<;({KL$77pMIHS0h190)_YR3WyZOtj}4?z6DlQG1P<K%mME4HfjOFAk;f!6n$_$Dy3L*TkXCb;qCo|~pjrV1GMb5o<?t<yN*G{_x>{sUnOt`7p2`AbP)8Cnf1DwN@K{6+G*#ToQ<G6nE*I7X!6_W?1?jhAIU!|;9g&l`lcYngB^Mx;jz^2p?bdBoQeDcu_CoN+FsG7N->pxT_J{#K3U(O%8t4t13;ux|deO09SpTGcARysOOZ{2gsG;b*$i0V?n=->K#JZroSmIQ=<RBz!B(itlupQxOjk`Hk8B@Ig(f)<kqIZ|6BpC(j_cnXVPBBM?V6q(pB-TFdBPU6Zd%Uwmcc9dKfP@^JS`eWl5z&^7OFX{t9#{0xtsqv7x4<8>$wR8a*#VD4~hrYpA}oom$sWLl}mmzR|Zv}Tz)*hh_fH1L1=GLeyf0%rG6I5p~!(Qp7Iq;$k?QG4fh4_~VZcnijnihQrO6N)cu>aiN$T?wYzs+z~7tk7wU&%r#-fpH_qxWm~WmnY=i{i*=kcXXv05zyP#o{peu87+TK81AkWlH<1|-i0CMWcl*Z?cx?**^u=O>D8>2^@e_S)5A2jq??a$JFAHz>_`)J6fMbYcB6Ke+*(c}Y>HdUUQ#UTg*!Ds3Ir~ovlSCnlOXw{-C_)o1eB7XWT`Mv<#7I^fit%40F@p#95L7;GEZX2zv=sSR$8}?MZSlhDtSur9@DVKoVy!TCsrlh|5WBuRaxBK9NJ$&2bA3}_wvt*oF7%Y<2b+Gz<qSB+_)9^w^Dx1q~QD_wKH*gZ%BkVCa84Z*}l8T{i(C@tvH!?oro@;PI9?ju(tPu%A_t28PkRADRmx%ryoa?B7Zkqn4_qslll#K?uI=Y@j@3_m?Ag(b&e+Uo8`>X`KKxgc2sTbdx}>I5%~GkEn4Unh8AJD3aYN435izZ^89HOiO?U|q0cI%o_idSv9wTooPnDqHu{FFo#9TF$N)E0f(>^FlKS>E$y*Are0Q3FbH@^vwi#48V(~>n4T}rFJ4FmGzmcy7$~T=he!4XcEj8rRXf#n9zKbmcS_UB{p%E_9b&Lf^+Tf=x$|lab&TVBwZl#I?={4>H>?w*Jr7qdOjka}3MsY^S8s~D3pl6~83t^H=llF`A<M|*tp7cm=7v-U=%uTe&BOL-@ZTM>)%-e+W9roX>ObR$z%XuAzk?~+?WE~3hq)9sAxbk8_AsdCsdgf$cdct}qQ<U7*fU~rDo!|@_KEed-nM5|vj#qy70aj!wDR6#2D3fiA%v=^^N-{<0h06%?-tc@H>V+5~G4gOek?JCZq_QACB_%b&q>$uU0C38Y$6<%u&Obdm9<(?V*Z8=EOc>>zd?c&MjH<6*5a=xKx=zU5uOI_DU-Z05EHXO9rm5)Uscb!Wk{&W8yk?e^5T+`mk|-i%v4P0IcN#@?;uHpC%Y8T?ogPx<?E2|#*T<HpA-J0td+A9YzHR6+(u&l!q26EfMN>i>89^@O`dsGz^|%is5;;;AOpNSCQdkS*U*EetMFJ|$Vk=~B&CASger0+1fHjfBbbv{BEJ_ZJ3;4%+HzMW`QNmEO8V!~d9Xgc`vR9K`Y(96@8+$*>@U#YsRDSzcG-SiTy0!D)IxCyrdka-?owsls)vP#W+Q*SmAx=1eTio%&j<`Y?C`!M0ecL<@g?(LCXXp}Fi2<bQ&hvbc6K5{2SfipthDfe(^+IxRD3YBYD_9c!-@&7$B%Mn%q72wOCK|Sg%;f+S+{h5%kfbCHL-{&!;bed&_(&;VN~iLM%|Cm8%4RG=zgK*!4z*SY>{dzHl@Favl#HFWNpVX)fDU(ROD*yk`+$=0%kVR*k-ipvFC35+$6=N;OZ8Y?9y@pzHQ*qQ9>_6u*+t+Tw5nX~mfHMpLp&@Z5*ZQ-BS;(|=Fi~Ng4`A|G*`DPrgLOw<;uIN3(vJouDu>(m`D-z@FwH~S}{FVDCM=cX|A_cT&!d_e}lutL2c?j2Bf4<bVyN0N0XT17Lt}7pu>b)9%B_x8(=(KRIp||`}K|?7tTYPH9Jr?R#3qwO@OO>z33%yNe|JxYqW!mFHOz>&KRd8Sgnl!B$6@n$SsnH=XMTs(+;&)ff<Z3uj20WQQK}&Y8_yg+#IP^lfEBsGJ+JKdCCgozfSE(54fU-1O~D(qiktJce<G>)rB5;lJNsA=mUjePDj_Je2{ggHL``sr)eOgh4n-_29SQ5x)60J)TgX8N~GAQWF%GkP4JaN;?Zn?Z`ap=A6g&gDZeka262R|0IHL|D2DWRx{G29`sROs@j!w*N_HnOK1dfob=OXt)QK`Cz_~J7f<sKkbQeQPq^lKIG0(m(0N=PEpmL}fCt}rQKV%j|76qtxKQ072s7v0Y#RgcAAMJ+T8Og3D6*amHZ{9UR>{KEg(;47ZMfWGStNm$b=?&D$tJL(cbCNZp>K4$anCPUuKv#7ObDq#yym&474AAnRHdFKHEXqM;=_~hpPhfBbZ7B>bI_VT(Nh;nY;LG1#7%FCLH_8?IN?(`UL;WxM6kcvB1S<=8VSL!#gSi|2|H~Pihr$3|2L-l}gMkw+>44{ymG6I;W*ut)+Ont9gLXpCQ3uNpsX&OrtXLK~FA}V46S@~gzb*R%t^tYFT1T@`B8f6A?OmmgRIx_IV8EODg-@mTmY~MVNHn^ch(-YxhR#KnxCU>#4kHqB;;(UAf5H_G=zjetV*EfpKa3%~W}OgVV_#s$BW>4h9Y^?HbqCf;#sDt0w3n8gOr0f7*+Lo&xUvow(DVAx2Py4<ujfD{29}Kg(VD?Z2Qk{bCx2K6)y9rwBVHu%Qyk68Fs)H@?)EBp+B|S)wf@B_k%oi%)CcFp>`{|B!0_Hr>DLsYy@eZ%nX)c2kVy5Tr7Kt-zCzunel%+6QVYp-h%}A^Q4z{9jAY`J>~sB5u2kXMMre2*$I>6CZX-;eh%X~ni%`an8WiN-82H(9%?dp8NwG-sRSvlL#mSVV7TOAGr|VGe0xkOAHz+K1s1iNHt0lxgix@pr%2F>TOUP|qV*=B_4Aa4tgPt2nR>II(C5eJj1Q6eYcNN_88R|S@;B-YY@SNn~Z;`oLCZN6{ILa}6ZX1<PeM?!@ga82S{>k@{Vw&`ntx-F7c1`}SmTENno(AYqD{Jjh8syOGm$FhGTi;V!-ieUpZ^l*$3TQjazGaA~Tnd#X_WUo%#t)09LcODLJz#&#w?2mRiSm8qTr*atQVP}J2r(w91Ur|{sC;XufeDzh`2ECAA9bt)KJs2q<{tGu;!k=()i<(IoGUixGq>mkW$u9qn&)oIysC%ucro|Gy4?AFq{6rFo)?8`_Rd%vI+NoJse-lv)@iNY``>ZGAr&S+c-U(atf=qzR@~c&&CKtumvraSIP2m&=s|2uebZ<xXLmB&FW*j(cs`Q&pjBL}^7z#ymo1!yZS>$l^FN^op@OPgEk`rA1QuTY=ncLcJUO)iB@-Eo@f;!=8nMxW))&c#SU<ossZ&ygtR3wN%Q&9Dmm+T_GXh+hyHYAqZ%JA@XNZ}E2YD<3Hd9OX9d{A3rZCgliH^V6M$)4k!ln%vt8pdy3AGD?ad)w;zmS*P!27Jka=Po7U^TST*hf>tYR3&mN35VcS@p^_%|^s84j__xl?e$leeO}!<%S0H8o5Osn{9`vE1)zl5>-4<hqeCCkj~y6==8f?LQ|fJCc%^7sPsX{>RFD?l%N9<O;)BH{!8*HxR}t6lLRKg0rao}nxPOMP0)~t+5lgf;0iCe!jJsuE5tKV-^T0*-af5a7-Nd{9?)Oy(XURUeJx%`QmbHhE(V31dl>2~W^<9HmA$#rTP8vR9t<kM6<&%9E+Fy&(gD!{8C!Wg`U9He_$8Q<O0`-me=TxVQU9eD+v~|(r}wp2P83f^cRy|rfdA)Tb!BqZ<&@w4-NpXxcNnJm$FBd=T3vo#y+WZYlx4*-JT`i|04`$rNR>?tkb(%Nl<mV|%I1;XWmEm*S!ZZeKk&9?3nOfm3I+QAUDy45XepN}8O;{;1P3=e>QIw+-hz-&R9eE;+0E^(Pfj|f*pv0&z1S`8f7_Alx0v(mQ_<c6UTUeO-+_Sj$oppm;JM?Oq3{%YM@?M%rsX6}0b^Stu?HOM)b7w#YXc(zjtmY@jN^fW^8&E{lY>DC89Y3A_(*Z9g}(^H3LIj{G8T0gSe)<{r4Tk#HpLLjJ6?+wTEH$;hkiC?l!HEGHbWyr;tTMK38(`lTo|3rC?P@Juuy>sjGMt#kb%t5V6mbBS4X(ugb5a;_<(|qMrR@e4`#R#Y#;;NAc;4LWkaL<YO(TP?N1#Go>NlI(tSE@Xr(lXWa$uSLtTtgo(QUyl0stZ9+A^hLc+2-tx8mu6IH8JZz5T3{+7*KB^Mwj?jOEtpJ^qyZ5u`)(l6@8blR`;C&m-c>8%zw<$eEbKZDR<<&4dygJbi?BlDqyv-#js){ROxRpWZhXv-?uhNrc8WV+V{_siL0`Sk2qL=G5Qr*u;1Y+w8uuffyKTC08gO>LBS`;=!=IpL>_8fO~2p)}KR8ctKcHLrf=9|O+s3MpOz!b-*Tqv|XMevZo{wBAidBg10)9iAP<-f?DdKHD|5*65(D(`*;}{kLEH+1oEI$4hBM<x9U;%2R6c@B7Dva!E46Gg>(MXg6*a{z|Jc?6#aQnWxNhek#q_44(2EXQtB$1C98ADiNu%vr30Y8I>rK@kIMN<%kgt!rR@cHH9b=3w*$jj6{Q0QIttw?jo<Xn6H=%b|4&j_~+x2ey(X{gdO#1V*BytJ4_>TlaTJDR#;%H?3!*X%(+qVVv;kNYo1e1w(K99WS9nvb5@}y?s2)X_h;R7t9nM+V@$D3+)b|bkn1OuvfI+PNV;`UAn!$+j#2blptxklsL13y%Xh$p2=T-XZsPiJ+V{7XLkHXjd0%HKZrs2=e-VVbLQA{~6TBBEMxS~p6uS1k?kclxc3dTQ49VB#MMt2cF%THZNgM82{y-0;7wYPeNYCE|EIP|{T*j@L`ZOB6(P)napq>h<N2L*HL&<|cw>B<!&+hqh_YOIP`$jH+b-hczlh(U<{W0P%qefkV)G-KD$be<3jiP;Z{t&`^fw^6VUd}KOq&w4c$tu|-B(H05LQi=SO%c$`n^&YbA?-z!y8O)xs=Z~qcV2sM8FQHvn^?&*$z^tK+P81PHEJMfZI(~?C55au;aR{UyIl0lTPi=ikn$8Mi8o&)otC`il~*yDL_&%c4pX)VNVAptKZj)%{0Zvop&4U2bKA5?Bqwn=8Xg{3YD5Rr$gy^}H>(mg^6Z{RENQLfW(;UrPwiT|ZUALB1atv1^6WLLm6ESRQg;*8FNZnkoVvx9tC+ucPeVRuX@}pstRD@Oq)@62_l*p~JXVFra-J3evEadC?1<nA@w|^8Ri4!4N%hC`-~Zg-E9KIA6>w1DA}accps>b3tf>Fl$xoT&t&uWi6d;(eb)pp-t}DNM{d;#LB$va6{sOAY^YTPU?U<x)am=@_yL89RLNVP&|I9L!C*pO6rC7nBuryvq=t%drR>}R-m)BA$ug7EGULEa3pBB}(utTl2%KBGyX}x~?;)f_*r^QfaKR2)SFMVA9hAcVftdc<sbnp;3bFs$aSSJ^)&*nJjt!<qK`(!@i6Qn*Vb(=Gk)7*If<yL*v*=@6?TODgK9#6;9t%To=Y#^tsPbJ%FGhIwjqMU503_X|k2}Wk_owr{4vC5ItNLS0qR!2%uwq#ksxZUU*3PmZtTCGGOoD{(sB3eM?Qj~GLQ&2R*-2^ut!Z|q3(NG{qGZDor9uN<>(rP&SQ({z2#^ygfa2$}~@C@I0;MjmLphNX=&gs-gNlB?Oqi~O*@FH?fcJ3pcxg&uaIhhl$S2O2x;j@1;nL0CX*(5>}AwmQPhPAE&te8DU(#z-n_^JBH#jKL$B#GDU%`^^V8If|5YtDAAleyhLA)ism=TFZ=awdUSYMQ2XECbye)-(!&DS@<3OO_p!9X14kye(W|e&!a)Ppo<o$$2`7?$tb^2c$B|zZ2uA`Cc=*HX37hhk+5LwMrR^auRNy<jki}Ux>+iLHO8ONbNtioOAHr%fdQ(=k02hZ|!p#-zdOB(2J<6-!-W)%!4J!I=vmd`rgMR=tG^zd${f~{ZA<Legfhs_qqQu6rv&_4#Pn6&Zl!utcKK2sH^eXkDvb!nGws=MPr|?KV2eMN6S5ntJRa!Vz12r)43<GQ%~S^ooGOzA(UYZh4R&U>@;)<^{u6qtX+=P`PS|N`XG^7b^24x%PN-T+<dlD3<!29V@eqlo))Y$`HCe46bYj+02~^R2*lBFEEbH0d7Q`xYVd<XRhNrF#7O#VjRo;w%ZY5N!Ppq55KbWw!uX^zC(bz;FHP2?#@xi(dCL4EL~nlN#zNxJM>GV4|EksZ&{k?WoBdvd&C(?Z=Bi)hT?Ir>JMF1+A<sJ{mP;Bu+c4eOJu*rn>ksNk=gAF9R*V%?ct#J$MdIuBqw8Xd)RsN~fLd1GU;RdCzg}6PGA%Hh2i)G`fXX=t|HMX4d<jn&y1(va*R#oP28aM5Ws$-P^pk=#3EEEC6KswO)D>9*2Px<Dbln1u6~(fnPQH(6P&NQE8o_tbCYMFY4BY>_(mE8Ts(y!;{pSphMp}9EyA^b~h||MBSuXg8(t6)_&-i{i_j>&Agh?N`Fj=QAHP}{b%e3p$TkbxX^e2+3U>u~ESqa{pu$8NF-!g?es#3-*MH#hF<m@ZL904LdKgdedEDvZ1T(~P>t|UCB;xg=e-k)x_sZ|<4H8GZa<O>Nf@qpaC`+wwgIqbb=JIr5WhtkOUGjK3Cd`H`tSxul+HAd!8OY(rp6culMjj#={QJGwTH#CEg{Th`=2WShvVFi*tnLLybI%lde#(h)z3RE@&Mhl|+mxwF;7+Z=wXg(2DUOa_J7+vO<0#`l;r^|E^l9B@$7>t}zl97Mqhj%L{2E54ntj2kwGk`V&RpNK`Ac-WFK12ecrZvF*W`aH<oGC-b>EY<Ql`0y{k_(ifaAN&z9LXeRkiEp-=uI)9NvfM+8O-*Aon;2N=EUlvao`Gb1+)3NygCIT$`QZXIKq1RiC)NqNZm9%4z|2}A$M)uVQ9X}UT&cyNBWC18K?tMK+NXvC-suKbG@Gst$I4H0~3kCN7(YNy6J=^4$XUK2)cxm!y6C{G@l?%tM|_f#IN}!#7p5l`{V)30ew=nkl~!_4i!RB6PecLLr-V>mPl;6+ApjfRp^lYK?>7RZL<xc#k<_XwQUl-n2}RK<Ijo8R6k;u#+Zn9#n-KFWN&fsdDEmM<L(_5$`Vv{$C0yJXD#v)>ya^F(k}Tb7Q7e+Bi4HJ;u60sH(2ExDBGK$D78>6%AD4DRTb~BniCVjsA|W<V_i4+H(scBDj1OZUBCsHS}n&i2g0`1I&CwO#fsFAc5WrGEBc!)w)=}VJg5jv6#by*Ra#6eNHVsCdL<s^@0X)$5OC@JmWNVwzNjJ|UB@6TN;5YR6eQq*JMIp+w0oKfV!DDD;=ZpFD4uLeDb`0Iws;i&c~X#QDRQ!{!-gQyI4@6g5{l1(htEF{SEmg;e=u!<0dP(n8R@!-gefr&D*h9ags$Qd><n3e*0V`b*L%$Dh>`7}6o!804%W28rtO-j5b_NsDYdu;@QAyAgmlZakg}@2+AWgCD>4bm0^Yo`syRN+i7-|lbh(d#KXYR37nekl{^4U-Z>%O6n;A3{>F0Y?YxOiMD)g?K8->Nea`fiaeS2lvfW`E>$e&N{h?R6)9*`qA`K~N{74-fkNgop<5hdECyX;glPaHf)bd315!C@5^M7|>P@wQ^!vu%1~sWU^3$c|$C8j-q<vf^^}hhf74s#d!Htt<GnBdVTG`2-uLl3D1Uv^5l@Yb?WF@wbyA@`OB89Gf8AcE8i(i3ZwZJd?q`2f?6zr{El$RvTFef-m8^-3zczV}L|mkmCY+kCdLnBG<D7vd7WYvou6C!lE!$YdmObnm+H1_8B8ELD}C0ULOS(oA<zbe^O_e(a-*xV3F(^lTK0VQvqRiiFQ6Y5O3)8dg)97i5hBRi-yFn)y(L!;LeEndM*qC3`*1EjtxgNr56CN4pTJdu@_NQE4{G+41HD_v+w>`P@;@cy=Zk%IeImW&*cgtLYjzcIjJ-Rn6Cffzx%oO^ANt?Rz#DzQk&s$N~rBI;1lcji)JyX;HIkZoO0ekY$J0|uE*F-R|``w;Bvp0z19ApdTTAWm+#JV{I4LIXsWAdx4kCpshRdZ`O8H;a+&G5Bp`_jw6#vuxrTHw5DN>W(ODs|6guS_?dB2jK4|AiJQBcl8$vQ!H$fnlF}>hX@tCfR$d-`rKXu^0jG6t0XDp8YzlZa%4Vt$-49Hc=J&;yY0og9ou@|T<$4F6~L#QLo2*B<eja7e3K@7z~HbkA%f$}J3al@}1=ipJF+T4FOb8W@Wn}sEyyXvJVaNJ=K`7YENg`1~#Er=G&VDW4}HH!co#>2Wb!Sts)9#tykt&%L!FS8~;`wHrXgCKw;Fjj`blVxDXg%UO0iU2uI$(@)O!#dXezHtx|YhY@>a@qiWwG;@@36R4pQnEC`^bDwHu<hcPm&Gatvo!?FZeu|rB`cpB2qJ>`LT}X`FrC}G;DxHG6Z6JvRYB57>?-hfe(=8|7rc9(>J?r1d>d}JQg*^M!<=8Z8BmNkl+n6SPN0sySgX4!y#49xGX#5&tTORdYV|ujN=+dc3;Duq7xj5NDd&@{d2H3$zOsg<HbUr`7SABIg4Lgx)_q$$+=PwR7B68`@ClG>)-Ero0RC3kBXD>I-W^5BGg-0D$|6(jAi{VKg&FxKL;+YCF#Uf&n%W0nN&N%U4}6mZVx;6DmZx?Vj5mu1wk1J<N_Gx>U9ZIb&<!1*R*#IE+p0YWGAa0$Gofs5T6i}_<g?GYyCZ~$qy_}wnJ5sA=m)VvD6}~LpW#%YL@}bxvy?edkGu0oKdfc8w1^KH+&aL@j=(1<N8DquJzA7S>n^w$cuuIfPYs)BZoV%V^|%Osr}VlxOZmcFxj+)J8s#Iv55qzQ6V%~?C+1#q_9AUayhT%eKybJdy?l6)4G*G9Qs$c7Q-qZtdJEpfo0=72qON5QBPceEEhVo&I^UAgecPB(O?L+I{5>C>K5l=$L(92MTNCS9Aul%pkSJ42?MC=NuS%m>-5J*}Yu%rlLUu#jE0}S$Tu>Xj!m8DvKdHc9uf3s1d<QN%6e3$X^J|M9jm9QM_Bg;kObCX8aSyP|ch6TbuKXFnrd%Gz;RO?rRw9RV`MHD;6woeXIwxycUv5SdM%+tr+Jf@Gt4v}PP<}@LTvzSRt~B-j*feLBVyPn*F8>FqOPF58&+aQ$?IMjKn~J+Qf>;W2z|U<*41PL6DEy41fIuIkg$xJXvH9UflL9wR3k7d{|9coQgOgA>h`7jh@OzNZmSjluA-Ekh_;3oX$PR|ADvo{!QEwsh(i(FB(4**5aq6bK301E~7T$lNOShjBfXZO<NSnl#clu~OpOPPS!f5Tt$lg7xPIW9|2~prDG_FDt%^hY<V%v<7TxT|6nGKK59S3^L8m-FedIr&TaSZ=+7f#8bO0}86?7#!^*Cd67z(=4aRyV#u2t)wHU8Uo+&!$14V`34EPdH-8o}ZA_y2e*6q*^3UDpij30Gt!Z0v=@C!_A-15>ymQgKRh0iY|rCvx+Wh1XXdq_JjKl2_4O}{GvNo3#*_uU$8M=NYqcU$+=v3a!?DQqF(Je5p!;xl5b$gxe^79qPnpBrhG*0NAQ{DCU)lRim=5gu*wSNB!}?yz4*Y3u_0DGFJ&=)l>eIQHt%QeOFXf#!kbHGkM!y9WB~VMik>Wy7t0bj`qPZ1d>ajnMp)S#5P+r{b(gzLudz6nVkks?qw>*T@Y(20b|77sh;_SL_a`(c6mPz0ZmRzK*g2V#^x_=&Q%ux;G)&zs$d6%OQanaG$|*uha>5>9z*EG;FEu6!u(t&?Up_pRJjOVsklik^QZ^hQTqz_O^uD(tJ=q=*<!&YfMZ+hyrJ@{dmLH@97ACIh$|~Q>I`C4*5TTBRZ-;9n&m^G3Qk6~`Z++;=*whke0(q~#E8wtWq7u3#rNGbB7P;OspgwbGf6xgO-k2j4l+a$TQCqTH8WoA)bjcEm`6-_#`$K3q<|4dBABGwCmc?XIvRe=<B}H|O&aP<-&-yAzF3N^!_B`IUqaHdNniciXfZy;ptWt0Xhtcy`ea9Yua)qYlzEvL|zQM5(mr8EDkN~(RmWUl-7bw31;N{d8FKG1T7ffFOL%xbi%QCw``)gQv`7sHeXIt-ZF0@JT>V@|C#}=wEYZAODF2bg0nI*yXVBCE~e-!x&5ApUdDWu+t3)q0$TiSf@@fwp9;^)Fi(pBcUchE62`bA6XBeEYZtJ|o(ncfgh?DsX)`I=)<<%D@4*wjCwsP?Q&-BkiFv}`|=O|gTSkNR-*j8TotIIv|lkX6Au=8*<TVO17kmn3*&*sug9e71`MVjIy6L^m7J=zE$=Ck)gI&pB~dR9PFN-U_Yb6QdX*=WSVXXb3zcBou%YE_&+Gpv)Ky&D?6<CwyaQ=X5f5>A$-5wZ~%U(h=Q+1H$-VRu?ia_t+{_Mj&GEX7mi^JF&Y~fqCyoAwRzt&Ws`?2|lcH{lU{5#t(eRE4*UX?q{R@)=zSJkYuBqXFQHti$tQPEm_IZp^EC<qxFSUftG@nkkkl-1Phw{*M9@=R)vl41{00-hegj;hK_>NxH1)!2NxLQw*u|#crWn05E}ODb%3k@B+G`j3C4DiHx3w~`#apzJ_?l&0qCVI>X;Jzg>3;l{QxhB3}f!J+)@0GPyC^s?&)+n;DvYsM~iCW>f!DdYAwkHeN1T6(N4o0tz753R_VVr1@2s?{_%%cMvq|Rf_G5gsty6(^hQzL<nCk2menT#QjBj}d||^}s$KO}%ATKOE4cTEFVTBb65E)oQ=*xRHw`F%x^e&dtOZx!l6cRSIKpGwv<?W>fjTiU?2)O+0d=?_SN9Dy;c|tC<Vb6g_z{rGGk&z>2%iM6w|{20Y<3WZr{CDuzh6QEA5=7FK-x^Zsd6Zef6NTy9*`nLjflTM7ZP^-H~GEI_Nvj(>ZB&SG`LFO%e;K<55@KdT@-^p;AEmYOsO1Vhhy%)_Q&P;SfbyMQ)}~+L&|krdJtq<1bYq%kGclF@_~nwRYr9>Z{Vi!O{wlOS6V)#KK-qxyyO;lE_N>R7NRyN#K-jO3y?59m6e4Kd{88xH<6f>ID>{!QY!lc(gunI-!$p&=)D=TJIQEv52yV&EX#j9IPlw&9f*Kj?|;*g_zsj~xhR3zPdv=>Z+kniBsQ?KizX(@)056WtsIz6`%<fgUjKj>uG38L0r~-7!RrHKT|}10`b4?z#g$n3AEFZnm&xT&#os}e6si1|_+@GD@MYPNS8&{xuRr6Dq<Zs}K~O8sR+pm?`!q7FI*~Upy+o|4IV(q->l2IkcR)5D*tTlIXb#J-SqQEUQ}j*0LGnn*j1tKLX)1Dz+Rf|%FBIwgj7dJU5f`E77v(nV0pSa3wB}FbL>y?U5knN*`fsw87bYhaWH@me2|GUFCpMkU9aNN+U-;rLMD%4cb~*d1$*Fw=14&6*t-Fxg#1p7AjlbA1D`}{i724_YN<0s4q_c6r>S17dfwg6wjRkr&Ip)AwPskxR$Q3Fr?vo)s5!<(lxl;F--HZ@%D4+8He2kK^jBTprq0+3YN@9Q5at$0T&wn?QkI}O;$gY+7LDIrqTDNFwu-#_AgW=|ZA3t0dHsQHf3iAeZ@B0Ev7mRx-7gW+t$m-kIA4y>u9xyqVvWaHQjTV83T4sbW!-7iZnazVQChHu6bR~{=cuua=2ekE;w7OQH5u`FDQPsMc3x<spuItfXfA?+<7Tuno`WYD{katBtsH=K5KVsPtQVb{YFO<%=3i`jBEyGvO+9wQO9wrLjy!hL|N7$jmOd=cf4xv7T4F)SBh{H22bLkfdWQ#<^mvG?(atk73?#ttnXG&+eUQWGElpOdL)|LsDHKQ;)Syo6(Z4_JKuk`JtwN;TF<;m=vbN$3&q}y{v{fZdKEHEWI+G%Qh>F@xUbc3U$79*zDX<ey>vL@oYGgx3o)S@jwew71}mn!yY%0|q@Xj})pQ!})ea$AFrqnD(I>ntVK{2kMdhy#BSc{igo8pJ_=NgkxQ&7KFoHqe*}v?Ksywl5<12!GOg{qiO;IfvU5`m~$<j5zrc_8Cmt@qRdQNjJfKwB*lma$1F3Q7ylPB5GV=W(;-NY(4HOIbspTdfQkA(M42z8;ndU0RJ75^snQ7@DJ|dLgnT`XJTOJQ#9wG0+bc<`E{NUy5jNDlWZI@ejcYT_g?Rb)jS{z^zu1)bZ}HYBgF1d94E@_VUX`zyU&L?)hr4b##+Qg+m!H{%KDUhFA;u%O_2R<SYO}vj2zGweMuZXKX;(e)VZsSF1m%<Zry&sN@TI+*+@V!{H{>`l*S0Pp;I)ZJJ6h*M8LLXgB0{&gK#;3<F8TOdKCJ3uWPOv_s2e#qBc%p<1F#ai;^Z)R(96>(iBAU?RFnsHk;qT+^u!HZ#@*u9MqsD^huJls1_Si1U&zKYyH$4U0R2x03cBUr(zdBqLwr0*ce3_XTaOC35(CnZP_IFSOBr^a=X8+ybBSuVnDJ1$q3x^N+TT`a*i`!{{Wq(CSgvB=0V-Oo&mY9m;@wb8xx#+kdc9t;q^VRd(Vq8OujFzDEXqH7@L$Drkp4o@y&EY#XQ^2l8fI`N4C1?N6XYN>p_Wcql0#ui%?9W9iqr{lg2sMVRRK&v<f`{21oODu<sm~lNTkHi%QBVHRV;gE@rt_8uq2?h#E%X67AIwQl;b)8HrwL#3AZ-Om8#qX^>uc)?Xa>^G>ChxH%D+KD(RLnlH67f8bu0cO&W|?#nm<>K?LM&hbU;Z0G_9pj|(=!s6=W9vD#i8xCugh`_8*t&RXg9-!>qIHJ$Dq3lBIPxz6GPa>@0XXU3-k=z&Xk3gP(#LGfH5_FVU7Mbc-*da97BS5DZdda0Mv-y7!R>Z^RL?TbAIPd?cRg&ak$KCKGKH(7&VvB=p+&(;YO5A~c&@<c%Fcz36b#dtOKH==s0*6poq?w%PNJ-~;$rr-eLvY6fNI)FR-PD*H%RG>FlTx_Gdn&6xN%A3vRYJH{-=;qNvj8~%J{1ORp~<z;pb`5nu-nah6rD2)K}8&)NVT;(d?wEgJcpfG&)0hu8(KrEk$u5)?~I)V|7X*KU4B?G?CDXlrX76VpJ{A{`1BcNv4Vyh;%1R-g^Wo%Xz9BG5d+N}rfw$^EGNO$J%Si>o{3P~2NNY{XK+X&)^DC;*Gn{rPxq`z9RVP*ajb8;!wp97@7MZb3tT-IMWFys)ITaRGB#hf6vBPG#&m;X=YXa#qa<r#sZZY(Bl@G7k`5geMj{2fx~TNUA(~7yqthx;_lgRq*z(k7SRQz69MA9hbY#0A)xql0eBY?UZeNJY0(wa5FONt>0qIJdR?2x}*;+8ah!fP*04+@igK`bFRY)spQjlX!IHgLJ=fpcJVV*%+zpXdCL!;fLas*&#Y+${Hd61jUYpgS;H;gB4o5(t&3s5o7o=$_AOh*%8Ocf*m|3AuD(ugO!2$@wn{dWr@B{yr|Smz%O<>M^z(VgPLVA<6GzwM4?Zy?Bhdf9GYc&O;AO&`!GeHUF&vQz%FN<{HEJLndMa^MG~r4i&<I5Pbqiq#(&GUxpCkQYk?DLTrD^K6R~(0n^@6_;Eiw}L!Kzg^s`>p~s#Whs-P_qh#tqoFz4KUc@5X^JV=&=fFR`&Gj&FrvgnQ?!!hHLf!5in@?J{)60fMlmMTm|s5I4ZME&FQuyiM#-R_>`g34&E<cRn?0XiYL$DWJ^#zggN`qp8quW5m9LSWr2Z~agI|-bNf_Rl1S2Wbcox3Klfs}z`G~%ZGS^RQupi#LVo(wfF*{4~D}fcf2_ow=!kpC6vx>ACQoFFC!xtS!P)!1ES%0bn)0-D;!6qw)m^LkeQK%i_Sy(p9Fz!gdmeg4hY8JPHu_*)`^#cUhQr+4x<VQr-Lm*)z2Po=pl!%j2rsxMEb%ol1=8iVD=}WYPVerPXfnx0l6Od)Ah*d!}$(I?Ip_g730x7u(2P*N_62q3dKIub=#^r~<IyFf4?ml0&F02XGsMH$WmCRIzPtAuD>?uA)g{C0*^rx)XGFy}}g3w&hV^&=chfdqOTt~Fi_?~C42>d$(-<G4nE2>BQk*@oX^pXMM##Xkdqo4`VJab#5(txrYPt~@=EAq31QgncoczmJ<j@#~uX1)y~k@baEGM`^&ENYGtsZj$<sB}7Os2`&C8Ys$crTk$rgUtjL7lO_ULiK!9i@C((5wd=HzxsHhBzYl_ybCNljyaEOe9g@rD2RLL*(ey3(X^zmDdMJ;9!|lM7P-ijb&@tZ&0Q;MWX0^`m2&a9RAY{2Ut?N=VuewkkccUVy}hc6FMDGf%UZ{jR<Cv2HwA&J0Y)BM&WhrMfX&n!(5mZ=XT%KCC)vWP1oIfYmTy-z>&fr=3CcVIN_XW3@*^d1gBBuo#7+fwogELok#H+&Nf^tK10|p&L1i)&+9z#26HNt3Jx((>>z$5!-ZyZA)W%XpupCm`Fu@)Go*zV5XrJ3O&!D#i`sYjc1Cj_Byg#UjM8V|gN0k-Ku|C#lDn=y>)}z8nRKHDrNKY}zyQmEtt8iRo2MiBN8S`z(_0ug7g?Usi>;%FANXK)bsgCDQcUB0Je0{3s4xH&h9hvh9T?UD1g4DBh2dwR=-ZLAvj4tW|s0UYO7Uq@MFv_cC&;AhRwT2pl7O1~YLBvXQzUEc&!z`qU`~S(6L{_q-d7DHId$wXrOfORw7t?&2rN)eeihtY5l`D{@;V;G!><n!WHt>D$ZT#|2@t!yHZP9t4?S@)3<W4mL$)H&8{uB+D_Fv;oQHq!x`1it04!mgj#X%HQ5+|#{)8PhSTi`Le!_7X>pS?MEg{yso<E+l$yzeFH)QefVcFq-#sBR2^<00m!LVnAS7kChy@S{^?{GXKmZ{9n{wo^Sy5P2|k>3;k+&}m77x??bk9;HUPzyQnY_Q;0WVs#m%wTrk-z7%jX7?Fb7z8QuSg<=ZZ1vj&r!V9lY(%W14Hi~bZN=NP>^=T(g<8Qyqa6cmZ3r<u8iR4}&hPiDJ*hQ84ajqxFGN{0TSJM;6NIB_2TFpD;Khs>>g!a9LBCO6@IO~ttSkg0?5!^-yWXz<KGMI)JUYpaH+csPGX*69+NR2g!id0!;$aGJ`lD~Y%sQSLp+}&%%hf2vuCPrIz`$?`RRt!*dF`#-YULFqWmg;j63*99f0aje9u+9ZtNpD$i9gB{z2LsTj$Mgo;n#+HP_7J2szY@Y(S4bRngP2PD@|C9L9Gk?_ngP7xE8+fCm{u(cFfGmYVgkyk9``T>poX@R_;4&DvXRR)f_qLNiapOt7RKT+?kGxh67UV4P$9pG=8#E@XJ7*E2G%l!$=9lQs+DA9CDa@&QLs|&!Uc%~ImntfLiDc)zdJsY#yGfT_CTY^Bj{kX+rS;HOfbd(JtNwOrUS%VrgIFLJAUpTBAW`bCO_s;&(=Ujt;NHEcPWp3cpg)7cfbyj;kuB0CcG&@5BFHCG{akJkIVnb5$SctvJX_b!YL3L^UgfURxXM0AAIs3gbh$5zTMKEcS3;*qR-Al<~7{8`+5F?ASdrVn_={C^;dBs*Ir+6@0$WFKbqR)kQPu14z)jGrqS;hLs=vc0OkU<5|GJU*b8i_pb59WxJ(4EQ96<$l1oMhS6N@+;{fUa>@w!CDoG5dSiQ=wi`hel=JyB(x~QvRW)qV;KM@{+;~=Jp9J2nPnbxj(nYfoF<b-Yky6{+>m2{Iw2$lW%dnIFB_45uhLkXI1pbPYc3ux*~^+2%^AocnuUBoc&SzoI6(ZqVs@<uE)j{zH={y@$Fow+)SG0;PP1+$UVHtVkflT%PJoGwv)Y!6jHK<ZoXKf%J)T;Km0M}gX^if&Hcey7>~`lhD62TLcD@{)$E9MLxi;R2>*Y<Q~P0bXy|S!n+xxfyWY3xPt>Xv}4Wd^I~Kd+Y%txTA-JY(OR{nPi|@)g#(rdh&qZj4(TJYK5&!3pku5jd6<F=&g1dCBA7oLSi}2Ff;mnTPurfTP>Rh&uoh|Z7wbqj`{i8;X9qwHf3hGW{R`)xC`kL8`sMY1OLvwQN}iituw0gx1J9&4rZE7tP_dJt{TElC+$7h$jEzZrfnOvP0r%7fUlng1OID>S+f3hTOC%gKmEunoUln2=KYXh1E|J!2j7M<k(yn$+Vb?(lE&Pdo2AAbzPe*~xPh*WGm>kL?!YS4N~t;vqY1A?6>LOjB5TTAJU(blk$gh{xTl%Qj=bTZ(OK+p0({h8H!zSkrafFiGR#W{7Zt}DaQX3L^a)hgY3DiR{h+Nf8l6V4RfB7i+SJWluD>G@laci1L{UYpCzu@6#<1N#)tu8RW3Hf+WGz@wlaeH*LT#$<$TLB3UccJ|jr?)y!(TtMr9tCQe_1ye;_#Jo)g(snDb*yp6ob?DnfPwVH5k%y1G`Yk@ePQX(D~LP*Pm-4trQa6X~amsAzGFsnVA#^^v#BhXHWeg@j~6q)0wr;(X}4<;zhg&;G|Ii4a($O&=9W}m~DGgUVyr6GR-*T(E^oH{&1-S^U!4pO{8?)$wQLtXoZ!4w9f!S(AGZBJms`-8CkhTj*fVBHUiPBFufH@Pk0~70zu2NG*Q9nQ3p@ZnhCLnC%AG5mmMa`4$4FyA+ccagV#5XFGa2Wy#1C$6F6)L*v&9?Z<F)R10%RC^;1)R6fyc!ltUjDD{q_^oPXrDlJe?vi{?E1LVKr4@4Rbcprvow5z$`yOzudDWiMNu2!V&ej*@E3Zki)mM>8@rM~7+OAB%|-R{iDVVI7fQd*116hXVIF!wJtk+eAVgIG_xoV-E;JYj(uoa1me)ItaeQ+o9)DfHk}J(C0+fZuw14I)A=CNa4e~jWFLS7a}x2;TN>5)X(Z|XlR)}*u*}C*uQO0nbQ3VQV&n9*fvIjlVTr_0Kr1)!7&dFW-B8FXEJ&e-W)I@QKoWlM<emEF$-kvaFObkq=m>)&8hqi&MM#H85jV0!J_n-W+cb7Bjyg|YEy}>+eWh4F_ci=ex_#f)FBs)BMhe?L`{h&@z$Lrkl+jKXr~PbRi(kOfC>x;Ku?9OF$@Y8=ZNr&1ByM$EQ8MZVQeOKdeF}ach@$M9*vrj$>h%tN?(EvGMzf-dwP~_I`u7{s!Mw2>@HNN19CxzPgFM9)&V)gR5-2K$CCSHc~zpTzlWjI9w~sj+SPNj)t9US?hSDPiFKUNV)C04abmfhmA0?_x}!2H)C{L?s??&7ZCoj5<hXjKISbKW_(tCtZ@QuPehByL=2F^)Vwd`xl6$0wof$mB0{u>Rdj?}M-5?g;oPWJ3xVKXO7Wb%&%fN;$SoWPvTL_~HaO<`@E(pMnKhXPTiuiYO9km#Bb|*E~tZY?a1eGzB%T5EY)F0%<O2i^pyOVuw)?eF&Df_8PDJ1AN;MhC{o<-m|C}(r2RDo7x0y{z!r5OvPzh!v4T$Y3~T{nX>dK2?@12ZcAnKJPmzCFcKEbalo%$D&B7%1Q<2JNXb%p^T@!uF1R63kt;)>OU?reu#_)IWRhl=4K2<=ZA+0xBp~qaK)1mxqEo8gXKEu1t{(ALLsE8u<p$3c6<DKs9pZR&P_!nD&ss{l}BB_8ID$mDl}YR$i+M-jSC=`;X#Yx7k1&Zh+NdBlK0&!hm~uXGt8C<$!An??^>Zf%{iCQ%RvkTZ=);KUv_fJ{<+SPBI6dr5AaS_p){}t8D9k9)+D@YEJpv7V?cp*4~tz^2pcagJ#;>;6r$`Y#gUhF$In;Ju&a~uv&-THGwus2rDP!G?Y`uiT@!LK!N*G@_jxX4^qyHF&cjr7k*D~!bMR9VPYWumWujM`>5>6w1Khmrni1?vD2XQR7{Fg_EVG2<~7k_c*?F6%-bccKnPD&BS^Z2Zoo!dbFKPNTtu)ofx<c>xrMX~G@%;!*rne_6g$!1=@WQi-Sq*5A|~XQy{=j5$M@gHwZFNsAp<n5HW}Bd;*EYuZxeX9p5|zPdX?|-gV>LY;2WDfPl-|~R`fi6pY&=9*>7dhLMnZH<tZzxq4>L&1Ra~>FU&&~7j@F7NZOueiygcm3PyD%aY)t9J>M7rjCw;KPLLV`s;X|3@za4zw1X-{Dk0s<`nJ`WiD=+S#cdM_4ha@qG~zksSy}*HmGf;Ll;uM$oZkOeq3olurES7c_U-0Jirl=a(gyJ`%&h*JKG<x00Z_vfM09C}J7TEHP$f)JM#g#4oSi6zN*pdw6wNuzX}&A>4P6N}XN|Ha3(a9(%(uqc>k1I3XiE~*N@0XiR&KHrD?aGl(vguhe$7!uS6GIr(Y@u_vBW7HjWNI9>xX1ed&$%GOpl7-a@237AfW?LNCjF$#5`sq=H23O69}@&bE!)gbs}38F}E8q(E;VM$ecwlPfPgGPj^eL>3Bg}vxZw9AFJeQ4#vVnesexjxkHNt*nJ=x=y_(>>f1@`t!j7GZ|X*&qz&~q-QBIER#Q93m9&jlo|=GZ1u)Zj7u~S`sS!%s`15Yh+^<nFA-cE)glxBz<xlIH*(!)L8v)?0>*<IuXX%#f@DCYHhKzrCs(rmYXZ^0_1(*?^yf5UW(_ff+pHlv2s~ltx%Uu52mIy~}-ZJopyq?iRldZ`bDKBocaj!ae_pn;bbocFe_w=E!-Myb+{#lOLSM3Da#fccEzyopZ$3+fryXb?M@~+gIb*>{0LU2FZaAJtt(UGK9vnVQ=th;&YJ#p^#YQdBm4M}v{g)CwhiCjD`YujDi;oo)X5;N1Fh9M_p_b}ExGuH_!fWriMJcb&GxB~sXg=s+5H#l5@$>$J?2AvTrs>zi(S-zT8C4=MbGAzBF)mjGN_V~X8232@JDlW~D(eP9_pE)Z5$X@GraOYCH`wN^iK+Cfh5ER@$ZrXi;BZB)NKA@4owB)#!VSq|yoLY8|bTIYIxD;+kh@jj1Oi=G41;iK{9URSpu76z_Rast_tJmTyFUv&5=8TC5!31-r#cNK?+GtZ=BtzE-i<)8*0>5e#uB3!Sz+g-^MM8a0`z)f%LjV-k@Y868#H)x7J(!B<Hl+8ISd~gP)F-u$Fp{c9_j-&UMc^EUKc5_FziaVrxxQnXa58AAbQ3|z1&$<bLP!D-@J%g8_M>BD_hS}EJV0Vj`fA_XAh>4oum4z%rw!>?itZfL>C|i$b<4AuE;n?(qqFINZPAq}v-&!v_E~ZMP&XY1x<(uAdbP)5w0}o>z`$73M~E+QYguF&qn@ndU4KTiFoAHKLX92-9i@19+P9iK*5F~Is{KI$`0RqOZzjLBO|SPU@C9Bm!>5TOjfCDCTCW_((b86e>`12sRnfD$YK1~lP%g{C6wY}1C{=a&yPlHm<MQ;et<H?Xu(KwROn&vuu6GVs2XM*tt6DYfs8l3YyJ~w2yOSg;6P+m?6ny$5iPvDLNGkUv2RC!I1d<{@OFla52i87E6sKI=e<L990Q^9&-e)W}a8&uhP^hTeVj6<yIW+&uL1wd+S}zD-MZlACvOTo`dU0o|JnW~>W%kXz68O0kCI9SxLpa#e)QwI&pw|IsJKQr``C;b87O_lS(O&%TeDe}3l4*Q4!6Iuvh-2)^hjs_xy{YX2p&8wuVTm@h4BQ0BnLf4O7P#g!%3@%`4n^BOzOJAj#7(VN{GO>WUZ~GM0No<f?OBXodqiKrREtt6=!q`yyDNAzQ30tMOPZG)<ShP3m`^rk&5u|3pDFW?#5!1YvTq!ZdebSr?%KE}>G_Ky+gw-zK?L&#tXM>xX>{Lfp=mF0fNlO?m<41d2GmmY^`|>ny$c8*gj*Fj5q6D<N7E-JZ0QsYX4A*t@1We+Wfp7|p6~UP^!z@UcHLa>cQ*qd7b6>yQstSP(S^UdzK>f;Xq1?v@5d_V%DcQ906h)qVblM!SjqfOF7afg4k9u}7HCooRgSup5Uk&}RwOzG>RCU>IYJc^kk+S3M4nMl2FZCJC)ffdFs{P&Sq%7K$ya}X6H(A3(H~1M@oIFsPPB@G@M(B4bQ8ar;Bzb#84Dyv9nhivkwaTtXQ|w3;yjfzt_A%9u~7E)ZM_&q3yU3-ynytswe_qYAHfNBuQ~(tLSsz=p4ORe^;Pv;W&vbUC&8?Y&%#H?bzg*it{8d@Kz2h}XTS#n6^PVv<wq{Sj|GZW;xOMghUIR06_9<**E-5*2jam#KAL1`DXnGh3e5KeZUL!3AgKQo7Y%62zh#M2LE9;8<$n#xY{&!P`0N@XQDT7tlI=>1`cm#0C+l?Um;I0QU>&yd<*f!jFMB&Wj-2W`{Mb?13V6GRD>XOTpK~Nmrw4_ikTVvY>T2-Rv=Iq;#}ej?mguU+*>{m}mKUERo755b0auy^k&osd!qAysG38@B>T?D?-DNYG&z!u-R`Fn~yh-<yL<||eou%riqd?#q(UgtBw|<B*W)gi-j=7-GZ9QpJE0>o`(5vETYr)tXI%vhrk)r}@HTHw|?muT`l6ODnh~9lN)ZcCm3Sg~0uQ$~;g9{IQ2(1Iyi8_w=D(x0aKkVvc;i#iNd>}TQzDUrW*Pv~~s>3VL8<b9?e48@)r;g`T8yeAP6yzY?<U^M7ZPsbc2S2TG+J}Y3u}VAuZxUg)3(juqM^U<L9c)-_LkaNdYx3WZUMw2r!L03SFi-`_gxUV37^)wPX%x<fS0BiiJPLstR}`#X2^F=+7~ljxYhv<LMWDzNaAe(7z`s%&-;sfV`XwFYw^r+cGF-rmu4)2@AMcp7T>H%!5GZ(M+&<O8(M7Bc1z0}WQqz=7U1L5Y2#cpLZQ;y><p60|h+&S5QrOU?P}{f>5;ube>Qxn0z){T_oj($~%Hr>2=h8*KS|5B9Z%m-(=M->I82h@QPCQNptORdFK7IV#%|V=5uu)js=Y!kjQhk|$#%CQh<T%55X1!!{(n~VRhf$tG&)r~<#bvaka~d_NZdiedPLBmO{HD+;pkn|=f9}HXThYv`+da@J)H^mO(pQ{LsO?O_s;s6*vd8R<(HqE&N1DpyK<H?K&$}3Dw>%%ZlP!wO!6)8oo@E_9rs<BiglnK;BsYYyl^G}T6`o62A)v|srLEn*X3wX674~m<;ft1Z^l$rLV>(Vm_CkKUS|YQbz7{~R{<2?r0f5Wvu0>nOe<F-IbIZ4%g&8yx{w3n9bThpXD}er_9=<f$%)#=M0b8FuhaDktR-NGV!p6)ED|7(3LUNXSs<TNBb(YeZMERhZtx7Vxj^a1ts5dp=ZWeBXhgUND<Y58J(#GPgplX-2rl%d+*DU?2^dIK%YqWiaq&T2~o0@9T24_J@(c20&U*;V)^jCJ9;PSrPh)pLi_JxrVlsCXqT(GaA|F-P0S0c_ZSnQ$3!bI?mJIFdv$@YguHBstsXy7IUTU4WUc*ymJ^H49sv)8VeUlNN1Bt~3}!k(@t_WdpZ*kD8%drOl(LDHL!q4T``+k@Py$1*j~vf4tx8>dCA6>cTN!`roNaa+8RCYdaEV~x3m$6fpW<?_9oLU6qGI-i~y&<J+@A1$|Oe%3C@@87q4^9|X+Oinh2-%*X+2}IJ_FgTNn6#?L4KPEHr_Mzbs^+-v&6+juKhd`Qc4`aSj|CkP{kX{CdZ=sIQ`&!~r?WHfXS0$Fqz{XN{C0oRMr-fvcY(05)lF(h%Xe;-w%>@%+<bYO^Xk2$5fBl!LNw)Es*)wuhT>hHMETfnd4Au~kg-_!6yqbb0gO(knNe!`ZSC@DL$DIoIVh<8qfupbmaxuv-l35bFa#MfHi`SQsDrTHoaVGeqO>k)$yg^=*fLj%QAg2}J*NI-mn4E_G+P!xYHhx();>7NuC`yarN*G*>SXzdG+|>11uX3NZTzn9u|GWmEj*~8{MrJOV=(t<%E@$qJ`4!&|rWq}3ty+_rgHhH2<knY-*nH(1`xqqF%vkmw^v?Z{^0__q0Q}Ke7Yde14`{fp;CN%s>YL52uBf@c;lq&t1}i`vVRl!kcgDoU1_txKX#V&V_b75Qfj<e*e>kuD3vVenvjT>q=cq~IiyId+H<f)z52B0;HeP$9$Xw>X4+C1G2sGM;)1^7=O<;V28eos-Gxgu#0X9y&YP$4I?Oe1>LV)xpL*Fih#`M%NKlo5uV5LmY_2q{hML-sY(SQ8^{H5RK3gx?vF;bL8L+^V-wV4;<2Ra#oGPkmxKe4dNV0Wn^CLyE<Uw%wx>r7gS<rBXjAXoyZsVXmD3?J9}eB*kG&fG5j<4ik$IlH4d#S(-K1;ZE<1sz@><3>fzX+53?_ZZ_GDV4QVo+#H+@rSB_lY%NO=-w|Vv&UT*9J@8-2DZkuC-<6=&h~@eKb@8K#T^_1tPm^2js7r1t$?MRwl@5%txXQGKsueRoN=U6K`G*-sQ?(swvv8*_etB?;B7!=sa^8*eyEGUZwFyLHcc;TmG4RrFuSU<78YXD>nVC}GC+PjX57dwg~{)#+DVfc+C7tm#H^>!Xb6suLM-E(IOf!@Mt<4Pa8Jlq73jREHBOKPSi@2nZfJ%Ap#5aRqk)*HcJh^tY&if0z1Z}-SA9aShglzH_rHRFdrV=eOz9-Ox{&SQzttYr@DxC+>NqAdDV%-G0bG>t&AUjc9-!8rakSH-tSE^hrQRre!qH6+IV+#X=UHlYFu^K$xTIM#wS2x3;kPx03Mj<n*s$skGv}{6I{Wo^KR4^LBX0e~3D&&A6dyfku9VZkrj0`!+HcOc19eAhM@Ys^UnAC4zQdIbL$g6Lw3EKJgQGx%G(luOIEx^DSB~GKis>A&NI4Xh-3W(eSQ$lcFgjz;U{y{|ARHIk=QMkPbz%M@S@7mTjSm_9s+f>z+SiGoPr4V`75>9;(M(fTN-1``v8sLCtAcy@*-gjCvw?J0=4}*CDh=kF)=v;S9fYY{y1ttEytonAk7j*!i=16V*kVm#!)1`PFFt5$AyRIeme_@9kk3r89)fCts=GyCMXN!qJEF!EiRzce1+~Y9r8jLRz}RM;pFbB}u2l`r<*jFzeS;Us?M-CnoPAkLeMqE;v&2k~E}8&Kcx!*<5@mC$kFV~x%99L?J8Y5#51XlHvsq%SCj7tzl*!2J0;#X=V(O3HAv)!2Zw{Z<RRR|ua*VtD<9JP)M|3q>N2=d7N5+hv6PV3D#HbRA{bmEn3QRD-Tnt}JgafN6c&CkyY){tGr&AEiQG_YzG(oTgxK7ZeUIn=EU=PjBz`HlrU!UMP+Cz~a-PUV@=;c>DO9t)NSwDi}AG^31EF|6NY4cR(2*#!E@=UOCBxei9J-s})7MKWU!}XC~Ld;WMf7Ho-IC8Q8{)+leXy=tdK9689`Otr-AzCNYA@D(Tu5U+$4u(Wd-09_-tCK)*Khx!{H^=NGGG%vU<MtS#^wt)LxXzILt*+!7JUS|NyPG3O6E|d<+Yfn8Pt-97MIx^`JTL6f3MR3<2eksqWgFy}>2x`T5Cdb3&T3EbqL{JQx8P0PKXYz=z{@07ebIn%Fv}M{tBqRyTTW^5%~QScgkB_S9s+1Dqo_0rI~mq~stXx7!|89gV4Wn1!mu<4xUDi_Y&E)b1c%PpsY8M5MojNYNL2@*L-D0Hde@EA9jh-#x`O5WkWMq{nm$RzoR6=_mZ+zumbq?#8Pk}#TEmnkw`u}Ys|g?cM<^Bb{yF=ijarG{b>={WY{Db=TU8V-E#J&_;4tG+O&%($SBLYGhO-l`mpKyM^@?koVk+AHD)$yY%%<6&>#*`C`nhF`QeVw=UGG`+jJR!y^)GAW<v!s8HA-sI^OQuu2GH)}PS`YX#OV@{m&a2Z^MADZ1AhA<bs&L{rr=>~(o+J7rVtDIC~dnNjArDDok`leywA!FFE|VJ3+vbDR+M?#Gn#3N*IvPcfzI?j8)AE`P(owQ8QRoydp0~9Fs3A->q-Y;X}q~3wyHXjN;AhhOm2VThQU1CKWArPq+XR*$AS{Ix<4!fAOJGO@f>))a8;{0Jz#(h36V|O_dl)a(Te<tChv=yUr@D>?~>-z2?=H}sU!P5OydmsLx255>?aO3U&4fJ&y$xu*d*3<;@hwR#4`+MA0Xos2x%27eiis$GS*shdmsGW5qK5kzMbR35~xEck;FFNL_M(w0i}a7FBb9Pz(G34sMBNqYmb^!1a)9o!ZB4yt8X}KQf(r?BI5Ju`AJb|`(!_!LqH@qNn-TQCvo$QBrm&|DjD#7epnxI{nJ{#izK)CPB`zC%RjtkQo4Cvrpt*bXOJgxg!+!C0-nFNFA5jlG*lgH2C9{=q9>`-QFI;qAyvo>N94=d#)m*-;juZD6Z%vBJTs34XZ5e4G#m=z2LGW^p7iT{)2N5AQY0qOK|L1FvqBZ8K>m_}A~cf{lF{T&CK?2^wrI=?%xQCMR5~Y7-pt5qV}QsJX`t)eluWGk8DESD!dKu{*u*=CO{A5@_IRlfa|OwSTGwJ})^j*r@y#Mo4YF(WVVU?;_7c05Vi?lNTzwql?P^76=<T?iW<tbk;9lj`dvK<BhJch(Vg4WU`$Dk+djQpQnE4RJBUwztp(=_^u_Z!RfN1+e=PJ!Kqw$u(>sc<^m-t#jg}e`ca`{ss8ZoN6h8+CF6-5E2dEITCR1GZf8KQmlAA#zZrzr1>x%iw|x@7A}1W2iE9~dtv_=NW{b_0f;+oEdov>%!lJKz`%JmW4_DSWTLk(<4X7^q~E$qIDX^u)0P^M86998VlQ?8Io!PAa=CdJjc<0+;kbV4YSfJiLv$3v&&+y1WY<$YuELllR7MX}V|wON_zEhz=h1L<1e=igN;ONotGUvugm!@MCu<JfnYsq?=s{jl;yyp8{KTLZYM8hvSk+i}sft7ndG2IQC}(uw?nxS+9c^5W7SfZupSWO9ekxXR8fq;+F+5E<978h|!rZUW5iHdZ1f>@(TBqIj1cj1u01FG#XXql(uy*Cc`9zah*1rq;#0C<|JO}Jeb9+2WwcG{f`y7ZQ#s~X;`6<CeAcBjZoA|XuOVvVY$kXMbu+L^{lI%d6|r(Lf^pQSfk|tmq+x_ePiSN`~;VFLM0f>z=t7C-L~qlk1%}d;rP>E3E<0rBSZ{lQy;Q87bj(Bh=tbxGHxq^u{D*Yro#a8*+vaa+Fwh1pf-NksclQX$si3XL}?R4Y?9<OgZ8^|9gc`9GS0}2AAefFt_<dv?Q3X~rF)%c>0C;fo{maNZt$v1kU8XPAhL{Bp>mq*X<Q5kB2Hy><!J0!OE2=N`zbgzvfvLLDRq07C3qDGTywPoTbIv#6-B=+gjnD&`yo;iq9@-ZIRuE@%@K!SE_ofg0#jh7vu!iCoF@z!bW8~YE3N3AA!fX0hub$#Ut{<+*xVbl-MfhELC18*X27Q@NKsXWLvq<hqBa>?pkqZy`wC1xClSHOVmNAbPcwNkZX`7{6T~k<<e}7K*#9Rr8%dzl$R{lFltN>YN95!ho*AA^2~v=&a3!l3-JH6&bLtA0*^I**%c_Oysi7&K1ZoIvzGMM`f6S7X|Ky0Bav1Y;&06Om)T6zLu9HEscMuz)nyn$XGD%00yXt^m%EqthN)k!y1Pr5(D<-apqUo!RP<#UKq7R`m5<CPAE)EQvQ4i_GJvb~U$|+t_3$4pJsa4hWEBQN3TRSxMvq}^@QoDOpXr)Tl_WEnRoeD=KhBS;0M2GD)MAjtrq3yMni`T(zVM*uC&i4IpjgTrLMBOsba*xiM(DR!g(7i3`Z#b=-he(>=IX}5iIYu*n%7_5H3{{ITN~vHCCdKs-L1hF_r~jLFtO@jPIG9LxG7)O#D??-070^eGEAW!pv-0+5*1=z>W)GB_nu;$928UEw>;#n({`rIh&X3-Lbzv%opT7w<0GjJzM>`V`x0h<sCG>g$?;f4#=@1oL>=zMCTI`miincXcYhb!aNSUd{KM_YA4{5wmUL4~*%FF|zg|j!dH9}yuY#Hp~SRvl01T+#xgdaqt-k9yg*igvMhrjq?<2E$0JeD5x%!PA}OQeOFNd1wXyp4lQiWSgJz}eRa%+SWyo#x0uU@er3pPm4ItdTul?#4MN(<Oz2CN~jW$>=kUo;rDYbe0UX>)~H;>Iex(B&x2Cvf~KkFs^kfwp^@ad=NFH@Rp}jzPo&KJ=D>ytT7s@kxYD6P7lm)^r$$Y;8=0NH;cF#0dA`^(~Nw(Wt=OdD5rbvo6>-gUFu)))WCO?rpA^@Lr9`q5+$jiVB@e%{`#=Oa@DKNtC5i2%_oasYIwJ^&Eq&aP()E_l)wyR72jmXETVxmGTH<hvwUJh-&;Ru5@x;57aljdd<2)Dji!)06#ul8-{ve+pG6jO>ftGFSCnvD)z|e=oQxb^52S%%=G<$k9jl!{8K{CQ|DVI(Lx|U<%pTpA7|**Ns7%~NLOTm5!<}y|9`shiBzTpfbsIBA60<2!EnFU_b9+u=>S%xb^Y|e<Ev8|1RO?j^B5@D676jZvo<i!4zS8pM?|@E>^Lz0LF!}mpn}b2TCKm>*{W1=hYa|4OA8R>TM}+$#$x1Zs*C!Zq(%POT)!F<}lC4;MdL$aNo{G?Vfc&KgyMSM(^+<pL3VD(hF)2OwJRIBUxw|vK#IxlDvE(*eKtMr)*4zHFwACSayju$Q(Xv_BCkG};Sx}rXRbUed*3fFWligiB@2x~zmR?slvmz(3JWp(3+aIqrw58Bs3(el1F}C$m$~m#h5c{R!obZ?-srJOYcZ-wO?0aWOP_dm@zz94oUr)y11v5geU-RKZPOwB**zEPM&xr~2ic&;{7L0z>C}C|L#D7{;h8~Z61f_03H{=OA-u?N{DftF}p2m~vy>UbU*Jj>djw9AlZ8ZiPB~@MjPl*X-V$mtwjLNf<B$+t_9nUJGh|<Q=K1k{!#HQcuCPmf#yCKpg2QG2BpQiFXOPoncNkd&_I2+>~!<DL%4w>^3<(OZiV`Qt@i^)7|Cy04ty{%`Qf==E>UESutQnn>);r8E@)JWVB(4!Y)C~K$yZ-*<FD*hDXE3Dw=aJfvR_h&g9Hq2|OsnqEs=N0z{J%L%!?4UC!s5RBh{03OZOt6{bARj#Kt}O-*(5E}@H*r@XmCkMo%q%}_<AJG52Ze*bf%G|>`o!GeqgP!mixzOsWr#dHRBPJ6(gqe$yX7R<MVnH}GzD9GuBi^1qZnCC^PAD96D%4oIYXtJU}X=JWh!!s$ppJPkd*YBC@X+Qb7VL7YJM-lrl@Iy@e&B@ll<=^*zG$bVckC@;p6)zE$h@ru$EuxR&DjhyV&uut=eogn7N*hrJ4t<jOw$y*P;z});c}ua>8V?+(I7a0*L}P3fLjY#}5Qu>eB|pE*y)_<Xkk6>CMBuP1?XW8R`%Aq`)G$$z3ByXaEasY}Y59wx-t1XIcADKCc63&FJbrFk#&0HZC4P>Zd|!N5ir3f~sFetrBg~4Y@q&r;)jaHVa@6LN$zA4wxeS_M_BRpxOcpJ(-CE76zZiMEIv>N!1P7pdDhI($$gpJE4R@AJV8Zg8*FH<M$$?z6X6G?DAjh&|G?uui7Dk67I6c&Gki$1hcSC290k7?RBr9#VxyMUOQo@1<LjNq(G0r0ClJc0iyBI^NmQcFpFvjCm6e~NOhkN56+Zatk`_JE3s;liJi{c$GGqLyJ%^Qiae|E5^G{SZ`Tl!1f{gRcH8`Lh%l#wOQc6s$qFq7dz4g24nHkTrYSQ<VD$vEKzcXkLF+MDXAlazS-afg+jp5Ozm4eopNNwtj4a_ycl1GEUt2JkFa9wJykk(F14aCkZvUN1HUD3%Ok=L<J#{L^1f)|FFp8sgsvOYzDDYF_MQ1MN!G-nV_OC5^WKhLxej<Y*n}G~T4gOcPy>Ju)H5<>vUIU>J%_8h<p;}s&V-b5u-hZeSZw*)6NHbeED1&HI#JUEO$6_18>x4Lz2n45Mqtz`*2X1;>qRP$z4KmW!nz)RcO`dagK9WCL-WL@LLcE;O0e^_gU|YDPN=L`#=v-5Oh|CdW_BFR776A$4ECKPmw}<c(;>AqKQd|#FxqI)2Xhwq*MV}pgGkM)GJ3$zN?J?F~3E&|TiODUSkc6Ax(1I{Tp6okl(uiH?H9YlK$#`)_p-&W^HaB``_AUwENf^9&R%e(g)J_;5_`)#WrdXR1h`XlkX*QkDzgu5vI1@0PKdz=wjRYuC%ZdIa#@$JGR1_!6Pv_;hB7C$W%`=1s@CF`b>Y_07p|N0l0F^jq&4x39V-JABMJ{6W^<KHbdxN~Ph|+H%_ri+?^YXrq^6)ftT(vBXR>0-rqn}DR%KiD&^$|=7My~|QMNA|^$T3|6su0}@6sGkCOa3vlxP_%m%A@$thloyKru-0-?YlobsUwzvi+IKmUH^nc!aw?ZE)MJQ@bz8G5yiT)CB>#NWlo1mf}xv8X!S{BzYbt9_~+jA=s{L#<*}q};r2T1Ysoim;@7pBit0P;{gaf>6FQ?<65(YP8T4HKiBelR2WbQX-O;A+`LQq<2<{`4k}y@~F>`2b`fo|d{3(I5Tou7SQG6A1Q$r7EJed$cumUlQ8B>02q}-d{gyPd_&g`AqAhvn{nb61J)krEe?y6vk08sq3)L8DRKGCeQ;K0IA)rq9^zAdu<1b=MH$FMKMp1S1&QU2CFxMgF}EQ(H)+Hwx9=SE9a(eepb7gae4h$(eLkaTj2q^x;o*qJbi6-F-VIa^k}bgHTKTB?1ZUTVz3H3bb;O*rC3OXK*f>ZbX%sIZAGv@Jo5u!G>T^BMiI3n}lFPkb=hR#8B_^QYuet(IIVc}7T|wsd6_!XjE3UT`JjnH}c3J+!08se$3-Sy6L{1U7Fk$a=d}JWkT-nKQACrU(W|Oqs&J7B!u-+Ph<`dGQ|;&`JPOxfLN6?pjntaiX`5LnOqgAe$bK<X3M!_D<<2$joJ3G>@FPq^p1$y#fTdzXR!4ru*H}kT52@iwb&s8+T!{nIrL|*QTH)e)(l4vlrnlYE&F)OjMT7LhT!d<aUYNE1ytf2GQ~nzMU<VEWBU4IV2+*llo_?4iTQly-Pe@`iAio78!u*%Ig^oMu-*1$k>$J_zkr%P024B*q72r(HoWTEHD5D4|-z9euGdlYn9)%mQHU{s~JkD|No=*X`90Bx@E|_=md?cl3dn=Q{KhGy(dqNH%UwHOja?!rcJg2Xh&mb@GcG<)Dpb|BdLbEjatuYLU7?1uz|NYAWat|S|Z~bSvCK?2;3w(no7~xyaOmjCMF&io680~MK=pY{th_wGrtSuItX`lKfGq&)9&s-gCnSJJqx6^8iZ>Q{vOy*8_{|Wr&m-!oVJfQ2z%GLN*HEqp(h#zo;BbFq*CEPI8h|wU=kZ4d~v<owCvR+5F%9EVZje?-uLm|O|)s}O8+8Zi;>-erUQbYuVIbI(5#2B%;2psXN;==yyHwnl%{VGPmHO1F2Z^5Zo88SayfFChOv3~4zYi#&sVCnuu#gJU>YW4uQ;;sO$g_KKKPyJR0MZaE@IEjVHM=o=ZQVAb%%4uHfPV@oAS*NySGAAsj79c7VWU-%K=ZL!-Qj5(j5DQU%`Q#eq)wG82G)K7te6FAfgjaTj_<E!ss3}{0IT~{-y77lx|6r0DaGdvhSK!I_&*iDC!Fti)v-8WU00gQqRYOCq#_o1Qv%F+Ea+m0Z=U3Mfn`}T{d$)vsAV2U-fJhiL>UCCvJ&{S*gx$`>APD@K3UhpQJ;ViM(*;pX_r3JLYNneL}ESHCkSu#l+LM3P&>m-QbD`snxpjy7ZEugJ3rq8!yAA`xM2CN5#gP7T*YYF#tz*h^YdkN(>(JgAfeUd{JvIc2(_qlmx&9t!vAIY0-D=RqvOgNm>dtntooVwF7eiG0>0}<w91tFSYh&S)B4;eJp+5t}rMcX-4||sBDPX%D@>exu2X1#!`BrdF#|Hdh~rsPd7X?u{VuV@5O{)p`$wKp*`gA$V;t)cRp}##H+SRm)$KFHwf_Yn5}M%rasA?Em_BOo#G<7&{r+4(>|vEyb4r1gNTYm>M$9q{)hNIc_y9?At)1X1$WU@%NC5wBS^1-5WAYOMzmpo#C(QLx4*P>K#E$Em0kg0M!T18*+pY3(2DrzI3|4^lPrrqEN%E&%?f)NBJ27;ED!^WObMl*Ou6N7Qi9SJ^Tnb{(m?+L<Us2UWtb0DhQVJ?EzSsZMr)_iFnJ@-5sA>1);}zKq5y6MNbIdD&oeY_@c}%M;>xp}j+%^N&wN83rn{q6A+l*{5&U!&v{rPn8omXVHZPlXGrvFo8X7Z#OFoqj24mY(x;U&TZ459d6AlT9SVoRNVg2raelN<4BsUfYL?Vn1lY(+uv5k$Leu#1sVa61rUlE6CrdoC#`>l}U-d!wwhp0N5?M)x&%?A1xO+nZVJ`Uy0Cyk7WR$W?Yu$M+}(f5kZybcd{oUUX09~lrxst3cu74c^&Pz1bPAXY>BUmJ`fah2NBZFYWtY>kH<N%=?%@XH(k%HqexCgsXdL5xrBmEOk#m&*|u5$|X|8)sh?GV_h^bG$KX|7qk)MC*|td`#LX=REK?j~;D-^9kl%YSJp;`D@v$LJRj<)P^I5LPJ&qQ|5H#xsJM#*8Xw1&*0VZsAEwMJ#>(%JLLKE=~H;i=MS4qTXRxCQ@oma><>PO7tVb6or00oO3MO@Kw-jX6jZYIn5Qv0MEtDyB&v^p8Mvk;O3Y;pPCS^Adjaqe`fnMS0hjIzSm!rwz>dZY5DLGRruW=;l7tI~kjP+CGYVj@$<#BJo9mHX;VqHSA<6i1*#OKYjxE!yMbIvPq~lUm%}Q2CPmW>j4T7CiVM81^$hIlISC)4BOL(87IFsT-26*tN-4_541zXx3PMU%m%dS_YWnAtjdGZ?6K-FxL06sq=!nySlPBFLy3MTYJA)gQ@QJE_$gdw~ekYE2=aYqSLk+=iuS1=*wYHJ?qB$_jXc>%I;DuPOzZl)oVP89}$We0|CG#ZD@G=rDZLd>oC<aeM>99-x6yBkqBr;yhY&CAfH<8RZ2&Ki<1LzEVP3FII_{)4C24_2UB7H&KR2&>Zm+y0(BHz;z!+tN#8sVdi3%3}Y-+-t>bT8AU+Pn0${mj!YZv1jZTYf%u5!~|T60`hz~tBXJc_xgYnwS)_Nw4qg;$a#LN<*F8kiS#_RdSS8&2S70aS0FgEIo&2HUP(#{%2PXbF=}w6n~EMZ)m>yN5p#zI{+(z7RPe3TA{d@21v+kA^c%i+*;+=?Gbk69j#9b8r0OM%W!Le=R;HJO{&ynG%FdW%%Adi8uCAb?I#l?mRE)YkWncOL#QUpxv;RK_ouXKqnh_b|taTPY1uy*(dB=-Pa8<q6p(|II-5c1Uw(n2Xfu1Hd1@_st6hNvk<2`!r2k|kIT$#giF7(FS4dcO`(98a2)`(e0H<OPoV$)y=`MwZ=U`cQk)upayy+p#n0pS#!@>tMj*puNvuq0*vlEMKKbVW_l_ls`ApCt*Md+|%YmW#0@YR3s^mq|SQ(z0@?3D$zIean53<S-E~*`*t>hUFoO!?RkS{Z}x*o(57DP+sQhf*&LygbBkw{sW<i;b%Wv;Zsz>K1i&Ihpf*Uh|YRX)Z`n-6K7T%3(UF@ftxh#A<4rG+bI6ILPl9opj$MndMy3fDjt76r}0_{fm_ARbXp_*OL@fWl-A4loiB#EyD^5Zcl7xK@j0NNT<M}oq(bsMCoEy=4^{3&W`_a+KIs8Z^=zZHKa-5wuNjUbt}Qw!{{yA~%&?!O8AmEhkwooSz;;K(=}M&1NS_y+^GK+arSC*HxVhIal|j^pR0%KrfylOx=b=5Ax9LQ3A1ux5^xLOFluAFc4xL*u{4aT=WCs@z+hOE0-bPT!cH&Y{ldRRV+W0^GhxK=0Im%wilsymSDu7uU+}nRvlIB2|x+8a`+s;WRL=h5vZj;C;#z#pJKlAl@6+~H4D_g>@wveBHya|-B0eYd38#FMD)BykqLmUhY)b<m#p-=Qz>=Qqf^GQwbD}GJB=a&4*vr8#cN-0HtDI<+x%3)Am3J0hGt^ue4`EWqD`rfBXEe^(F6r?a5PGT_B1;f+K!-+7Q+y@Q@^I+r!L)k{^(md=wSeQA{DP<hUQggVuJ;bqaVIEGxU^vPzrBrn}I_Zfb564xrWh0bO0cj?5+Fo=Z9gL7?3oqbeQL-F)F}8jo^)R;A(8MUFJHkv4!iulASCZ6?rSf1T2DAX8?&@u+%=hHx0>OU|)I_ROYdTuwAQ8ut84s@miRhw%YmjaM#8pHUk*iP-A;-^<*s-aXC{gN7=61<s6u6)aBu5vz`ES#G3ca7sn-SIdXLGlyr>)L~VxCr7`0g-1F(VmKOu@-bmj37~uHsWdtK<D^yY6=cyWdI$Oy%KCyX~`rk$s{vB+0ayb=snsESqFNst>#m-u9tc73_zNLER7(lNcLY7~zUo9k4^&S8+FeeJ*~C+W(H(`96(tS=)BB@@nm+?O$^!ZLj;&_dWgRw$pD+9Z1mX3_{dJebDS4T~*yT#{AEV8{O%9KX>Kd_fgCwYT?@6V}%{xl|_D@W`q{_`~?49ef%T;Bj<m7mWCr?n#DxEHZs!z8lM6YB@45U+5R#>YF&o*a3S11*sQrHtokegpcuLbKrQHWZ3bjn#uItgL@B1$RmQXI*~2fTU~WK6UR?ZMTr}MLhf&ZY3`YisJ9F!8?l(c<&SmW7+Rzid{da=mMODhJOMOyaUF69jo@7zJ%tC^Z(Yp^D#_5Q|?XpRSw*N(LoZfG0&s4~W>qMeRBmKw<P3HA#md|gAG+hITItUmDy%LP|x7f1u!=_AFQzj!Ds&4G{{grkdg~FgOSJ2{=eG~kbku2w#SO|zTn!VYxnbb@|fMC&Ep@LEsv!cT4((qLy1S+PWT*IB>ca!jtC9GqqA%yGHb^a0{>bF%>_ILt;524has_Xi>Ywc~eZf9iXlnCJv{4Bqo|1hYjLUN&h_1R;4+lowtiiKi%?<$o_tBM*IE1PK?boE@Mb~G6Q@PvY9xm|9f_fyxepP}1z=&;wfw7U)^={Fv2q$oLTzW>q2^TZOQ^iML>M?i*G;8W+AWK3Q*01A?2p@Jt}2143#$`e(QK?HPuStODUq8ONpK!jmEHjhN8uP<6a=*t}-(G|Qe4YXD$pMI=BxY)mjI}t$txq|iEx;f-ce}XMt+kpFXh(S}KBctiw%ZQ!UuXJqxaxQs#R^OoRT!$L6YYM675JFTMQcYKEA1V9XtnaIuSfLxF=<9~N({mJyQ}#ph%e}YL{OSs6t0}`#p3z-{&9TnGoRJ6b+)9C!t57*b*f^lmxPuno;wn|hW@AJ7=HhKGR4s0DP*)wKQKj14qgSH@yZ%Qi1ug>ys4HA?ZSk9O0ib&fp<jKc(KV$Y*)kv>T37#k4T7wXpEE>lqRVt|Hm|C&zwQ?d5|X`}+injMS|8_8Kv*7(d8|k~mH{wYC@_<ee0LFFK6$aZa$8<br?X`ja&N=<s|Ad$*+h7*8H#fLG(r8yLT_8kamD#?y<}uNG>SrEh@jbAmV_v>dM?+^J9=pQ)eA!X?`AD|x!!bR<A&U_)6-Ak>hy{rFldm?T*jj|1KTQhkY+ehDU8RZ!!W9I@mSf>S(r|w;nImP9*ODXh4ShOc0O+Eias+0v;BOLsn1$oSvg{-6INp{&xB+X7USA^w4Q|Stp@MX^a-Ve(M50Q+pq1EpGs2PU=b3E>O=6av;o*XlYla78{C8$$8NHr-P#u_V`aRr8;l~XM_+(qbawX@mu}rHui^Hx`rFsorEVm;@S5A4+885H|1{DP(T~#(98#m9#~N8Ek;3lnk@WaY&yv5g{8q2&N?alA--mG5{VLE`A2Vx3J3Xp|fQp1>#I9W{LVX_agQZ9X`=B6_;1@*^jpBg=iVF)HkS5B+lPv3YE&4pZ?MW^0Cy1Y<er0Vp=}VMJ;wucNNt<_DOMi5Exw5cAS(e`Nw3KcBmf&jZ{Ir|kHf4I1M|l}B#(wu7QKXWxPFv+@@4vQ`ZObuH_uYog!q-a@XE(;rHyanI-k3Js#P$nCQAJ_`n)r!|3H9>%YG^(+%B6A|7m<jjV{&mpBQ-Rhs3O{c2@pjb5C!!WavMeD#%+zz$<k)f=8_sNH6jfG875g72IWM<JWH_-28L2AK_HpHW^XHzf)B_?m4qnxypKGaw?gVi)TWPzqpKs7QD($}G@bb=cII_I#fsDQ?skp>`yH|>{Z{4nf7{8u0h1l5gtZNAwLt;nPyief5{^Uykw_wlNsxJcG-68Eh>s+cFd5H6L<EtLGYlx8fB_hQnHc~8;d;ra4?-9j({K{BrT)it5kiQEk#ah(cN7`It#~zvE~T00ui3CW7tOE4Lm1rv@LrLso@OfZc$|#$a~|BOH0l2>cDI3ML9Z4cuCAH{Fghq$x*th?{hL>`DLSz&rwCHFZd`NH)cD?$S^EigwEX}JC!-9T;RG&#Gr%6L`{%)!d@IwSUUt^Wu|(r$z3yGfXHx`-)OFuTINmqN9&|(SLhOG=_baF0%!H9G5y)c6G9>VV2!iWYHSlr~$>b5-L&J016WdBX#B~3tp*84;?ST`T52}Efvty@Cv^ss7p!qbhK37O)0-P&xyNB%6u+Y4P@%UdvN~i%rFDezoGpfhp=(@4t@u-q5qZ+QBSo&Sspg<gY{5r5+&vMy<Cj;HC;_sg4ox4f(w$FiGS!126zErr4qUDchYhSNOjH#`{UJRi6Ygk;&uLX#)wD57XC%_XOeGiuPPPN;Bw^Yu&L4X9Z4qk5=!${e=0+fF6<BCL28v8g6H|{K8wT18@=pD2yOODkQ55uBohTfPO#Z+NZK#(g#L`Ni+)D@vRCu(2B*7xVY=@MMmThjwGN)ZbGHk1W_EVw7nGpZ02Y0`@XwGs<KfXT_K$cal@qA&qY#yF1J?#VMDfhC_A7kh<33ZVz@xpA_l8So9ccTu@(o;i9V6Mr%QtjPNr$cxpfnh>&8Z65C^XCm#+8FB;d#An2oDgsNNFeK#7ZuPZgDGbYH%Ya%5Gm*{$GGyALCJfK21Pvs8q_NeBIpz3iT40QlFs5*MtQeHL(-|x5$+#o<=y#B6CwZ~GWB;fgPS-|J48vAE1AipEbo&<C_<W_IYd!`PiqCfKyj|<7HUp!?*i#@OD%dn!3Od-;b*}|%2609I)SU><mqj6ix3>ddO5x?fTzuTJ=hMqhvn2a7pE0(#I8Vsl5Sknw7{*y0av~(1KmAlr&Vy6^!hk1!2Li<EXh0vi6f6|bHL0EAR18Pqkd9AplXKi6l@1gHaNgaf++}*LO>h>=*uPVLjwM}md^QL(I557po4?V+knKb*RN*2b%A$z?Jffpv83?$8%Qt>c(8*OZB!COR*~&`W@zQ1hsS>jnf%Xe-8=09Gzd1VTx49(2RG7cD&STg^+@8Ox;YO^=)V!K9+O^_uOsq@^H1@E`0=K#{p63>9bA=10pK!qnlGKdi;{X3MjF-XXz{_BefK&+}gnjei-9$m=413elf@3}5<9MASv8}wZ44S!<L^43))sd!Q3*~lG<i$XT+yZg(hFV1<#FY7yo-xwete4CHzWr%rc|{}Lr7FrR{O5=HNsHK4XQpHrF|=*)lt5h+Rw5Xy#|hH~Ivm@k0>g%$5-%|YKjyyk85z>bXiU=^rOKnS#DtJvs#!YA{}nJ2=>JP@u|YQ}=2W;4Ud+eMcC(_YU`s&dO{c{bU=B~&RVNliL2cf|*uYk_d<ml(*>@u#9UbYAaQ|_of=4WU@WdeS$q4nR%*5Rrq{?B)Y~927ZJWs`FgzmHO-i6~$;So_PC#IqH`dd@SPLQ(R;~dby&$0lm&8*-zrN4`eA<1oz(ywGr*i&%pNZ1%3grSK>bys)7<`?eB*+)IPd%vRHGvZtN*?N>O@R8b;z6|%^T3)i%~(IR=*Q2tAs9Joa+AnT6pIW!75b+sq9;Q|Sjck^7hn_;T1v9b#tv;wlGkYP@%-wau5k!QDJ4$!>mEDGW8MXz#vhQmLwEre$nHZ1IUUb<HQkcOT0xayk1COvPka@nz`~HxtkB<vL4Gvdx>EpA<dzRo1$PGSt=2|D^1PC7sFaX$3T0^F{IF(<Zf$Z0i{x_+mYO_AAKJp=1T}U>Gm=)%X(@QoS;hEfOox;I<-IsMQ`2c>^4p(Zi;ZIKfTKTs1WVzv9`J<HgH}u-GSk{f_qJH2lx%Wx)inxFiBah71{Nj@S}34@)!|Wh#S;*f7`%mOlg^LFhBhF)^l8_sn{0<0=bmpgq^6#Snpv*Yct3>uY!-y~0!L1Rse+ZdiBo*ogeY3u^H$q*N~{;EGmT>*T_orqbQG+!r0*hwYCUD)Jyp}2a$A$_#7N=!V-t3Y8&SJcb3H0i<S^FOn}-=2a9}PvapQ>$xNnb@$sdqHDB1!>dL2I=Z4%ck$xiqVO~NQYS}FI&s+;|;FEwH63hHn&0=MTnZOyiATc|u7C7kFBkXP2146!O|8~htLPiPavjzB63Sbx3#y|<O2gQA^NAjL{c|BYp-Qj&KQt(h9vS<Bdpm4f}y;Jac)l*vj-0ZB?(Q&^30zxzv-e?XYII6!3NKaxO6nq<$55cwsi5K6EcMc!e1p&}5fVu1}og|pqf8+4Z8d6gYzjDZd73kXC&nVARK4`&Z&tNY*g=%LkepGaXyk6?Yp131$XasiS_yEe-0;}CLgZf^20;M5eF@%uxIP7mP#aY*ZjN3xa(D!>Gnkq9KqfYc4}q)a7Gx1ZA5P{TOK?_zHJsgiW4^8q~CXnk9mij>Tk7I~P5oF!dRYHA_wIn;u9q@_N<$;rUB)#YA`#6<VbK!n;rmI6dQE1+Jutc=Tc-f2W8=fBOxg17i>C`dF4DX(I%A68P>Sam%e4;purRTWdy$_orVHSn1c&8t#?^kh<skxXypgj5VL0%@8)znNKFk&qlGQZ3zs+|+Y0>j})rb5E=?Xk1lD<K6q<jS??>NdMjvS;fP3NRpuqNB)nn(x;{8n9}&?gb67v_+#Zho;|2eW4v}i9&#g<RFrwt>v(IRiqsap@SuxU`Sy8}MW!teb(Ht9uNNV(c!$6cyzb`V+etGq1%v2DLVZ^>-*n`y&?y`rE@;^{=vOk@IhMX53{N!Z@r!sG9(zG5i?)LjC8i`wgfSPs4rpxzlN4~F#Pet<QNW|RNpl{mtADaZRMUfDl{fv9<+Y+*7Y55W>`wywnk)p>pR(QzfP&lBM08BK(;CsIq+u>l&j7xJ{wMW(hS=VqawO*@Lb&-`KZ{HsAO=|RA<v`rQ2>~dbHiZJZixu-Ncu2I5>#d2aX7d8ULNgt%oS4k4C6xGVi`NLo?!LySg#BW)Vk~$aj4hzYsHtOv!VZkZ>Tn?Z@HGHTnfMQX41AHrr{aS-o8&RF%})|<{HL|MmiUV)^`-uTxmE1yQYbVQ=y&SwaS0EA(LJD=>0)<0=$UWy){~yn^djObQMY~ER8ZZLRqce27u!2EN})mJvC{<{HAxV89jzU`*wV!!PJmvwAeSbk~a2|E9@-O@HSzYXiT8GB33T(BjChPTNAn*GNzTN$DFJcd`_S&u1_Kl^9h!iG*(U>&#55xMr;e?n8t;~By7gbA!o&00s+#pFuZzW*{3-J8ihX|ER}J!W7M?RG)BRDjr8U6cFd0j4A4JC<<rgy0e-a=y3h?(ExnQ^!nSOD({OHyDok#!54(e!URq-QSEDP)p6#cdtN^Z5xI+Z_g7h(U9H)l#PwMXVR{dql<&5p8tO6#`%lmzK5Ho?H3HJHgm!{FOws6t0aL*iKna^~5>ZfQYtKK_OrjyhEkjjr+>R10<A!Y(bw<7bX>n^&{DD6s83R&7@^|6FGBfc~@iEIPjeA8qH=@qEatVfa4!>-s(z=q3gi&P0#Vi;Cr6CVLPkC!Z$i?Jj=d(bLxF{4jT>z`^{P=@*{X6ndHwL<B43*ottvOIBG^CR^g`y-qzaMdU1YYTRC#mvbYF|9Qf=EtbzxJdxuLJ<nPuLsO+_^wYei${7L2JuVvFHn)+O1nWWWlx(6Gxzl^sB~y9UCN?ze4FjzT?ePK*5&T~3?#Z52J)twGjynnuC-ZidB!{NeLbZ({POj*xWK_qP`z+k+l2(_r!1<YM>qpT@(Ya9#^qwe+R;(jROGJYvI#sv9$(?2z9Sb1RD8sti>8<PB}W19Mi<?7q>B#9Xz+dg_Ag!N5No>7>bb>~K@m}wMpWfa{9AXg8~`fK<mlYA;=iMih7(RZWacsR*u+*_>^ka^kWXImEP7smAXMGPjPh7Wy%W8iNybO*4H!CfZ)Z!2Oez@fW{E2)ICXORhMG51f-H(4S8UJRd6O{)K8j?%#||lcJ4578B?x(15OP=p2ePmEY|R6A#2Ndz*{Tocl#5_7nqkOcpUWYFW?V)={BY>GwD+yfLt}U51$J5Pg#={Z1VOyYLI{F-W~!skeDb_m$G92A>#BuS0ge!xZ2*UyBoPdTLWBMs3YYuV4CPYlEBM3QV7lMEV1cJ$AI*xwV4R85gfWER^tC%hVjU=O;=YXGhPYYeFo9+CXm8#zGp``%|BeG5i*7&ou#Ik|GGJ4IZlxi1UbVN`+)T?!ykrB=kJpN3HQnp|KMOonLa*47cx?ehhF1D?2#+3|$3dyIL9>|k>L}mj52<Q@zAJLISyJdt-vcd1H8^qmSoMv}D2tvFctQ_w-ZknDSy&2oklswr#oUjeq(QuHn9xs=q)#Y0L;0;B@A1w@mP4<~OR&6v=B1X-i6znKF^3oi1)1w?z9mh#I!jHExU`aunTD1GV;X?D_R!yHYit1rEwY>#q|NS6P<cicTV>fT^rWQ+_aD>>#UWHfgjhmvpKy(=Bt2RM&#6%q&o-)5jV`g(V?UjQVoMuudw;4N9y<yDhqlR+OTa45N0-bb_lvo59wysf2l%u0VXu@}73_IwYywshbq6O<IQluSiQLse&h@*EP2}N}K?bDdDX_VlIm6xFLuoqP?GAaY>&))(!%xQl%)#foj9Tl}9;;r%G17K@O9&ufDK;tVNCTkSJW^b~QI5(x4sjt4C~!XOT|i51kpcpzIGUhDd0@asw#&s%K1Wq#M*~FlN6C2Vtmi*5@RKCzfo#3`bevu@+vR*w9H*(Qna<cqEi+=pdvc+}V*c?)W@q`n>*ger`88hcKf##WQJ%3#I854wc&s3hILQgvaDXz{zQPQQYY3{4*P9n|mc}Y6p-YA$_oOlZP<bDVGPsY+D0|{mIhtzKO&Tc0hm&G`5xHVq(Br(}P(T7|#FWnLKC0#wJM?q_9z_nQfAGL<lyJv-=PenDC^bnfXDiwgfFWm#a^W6S4N?XajlMrcz(Ilp1ATdW$8|k(O_b(s%VDFoChQgz19z5RGdEr}7|$I=Y9KtUQNf<u1PEiLw7v#1EHXYX{f=)I^2&%F3D0fFAuj<^7B8BJz^VN?%~>0O!X7wdfnA`GYM{tYn><NT-slG-hRVoM0M0sAw_YRl;bF1>UJ5FM2$~CmSocf;#xWR$5xcfjWgV-K1%b}pBg){p!uNKmg7S?r5dO1>U(~AVqlxHvDkuk*_IiDou@1kNMA6^;f)>%;IAUUcZhl;79m1moI$DMm#jhgl;rM5bS>A|tRSVkUJuXB>@RlqNmH5ulr`9c5jf$ry3;`gO=b6x<G1kDK4(`#oof09(TXLbRMu(JWa9$6*zVy>?E%od+LXX3!OHu<S$z9*LZpt`X(gCU0tpO=1+jrj5zMx@KAMf3WutYntUEz+`1O7~`%1biP1?6ikd9o;x?q`etR|9l`v^j8(&4bn}W#|pj(}+k8dd#@oyCrg>{ohRmK}OX(RD`*HU9-93ZH>Gq8<*0v=qg%fViwKj2p~d_Amxv)k5@SNZ;Ly@x34~CROL>R)b*wJYQ&G~mx2DBt_O=guKOJx(ddM~Cf|5^TTnqh<y0a%8Ft1SwMMW2!Op%ypVGYTgDaxsN}5&dne<#Lq$`iEa6%a4yg>(iN;}Rh7m$;3&0qfS<5tK=z-CA8n`ER{sgVt_Oq*HtN$b{)njJZ$;G@YfIZaRpwmHCvN+j3%L#e3?@#i==gc0~>+6Yi$ua@$uLNckEYvSa*Hc<UF7+-W`sh#-vg)~gIVEyo-tdO!!@MYN%F?bUi?j8_X>wDPy>wseZ&jA^p9#l_b@jG_kW_fN96Cxwu=l4^55BQ0q76A-|hSgKeV+T=P^FXI%RZZz0=0uCA=WfYGj*XqfZ17&QXKTj@N7N#xakkjdG3`@A0Y!@d<)=JYqlAu7Tsk-^0!FSHC7$A70&A<n(4u<c@U0DW47qlbkCR*@I1obMS4-c`a`CxpC?rNLS}m;$IgX%enLqcPR7Fmh<Pc~e>ho=Z3(eITQqS3F05}zWAqyPASdBh~$DpISow>m%z3^KUM_9vin|?1{Y{sPLD19YoV|;ix@(^zIRX>o%yi9rTD8$(AuD(z~tn1CL&;gZ#efJ7^mhVIi4Y9E2T18SPgLO@?!qaI8494PU53@>DuQnLH#HhwzI5JehPvp<U!h==C2^IJ2%|y%0dJ)=|byS0Fq{Zb{LvZqBD5HKv8Ly*sHmi#O0Tl^{F1OW`;6D_hQW6^mA61hV3jdHjw2Eo5#4*n}MPrt}VM&?xfk)KG_IW=CQx#ankaKn|Zy91HPFpcvsnuD5GTTdtOnu8THYg=>s4Bf67ptP&aU@2jqdsLVPM>KXaJU=9=0;1=z3pno<Hg~5k4sRMy8z=ljNa!yK_9lTo`%LqsUp3#Y(7Kwqy{cQl8yRhww5i~^6K6e&w!)raG)k3xRDYibg&YX5J|+(tzh3W^X&skby1S0iv-o?)awU$$8iDE+#(diUoD#W1pjT$bq2sS8oQc1%8jt~G(l)6|AB!S%!u3x?2gh{|CMY1g_>aBZgZQ{*{e}|0RyjZ^@S2@-$7=XX8Q3SvV(3(8K5GQ;Nj%gtR0ov4M6L=2XIv~Kt58m%9?o4R@LDD%3w4iZQVxube;u3{gfF`^Qa!`FI&WB&%{vb!f6=*OOSmf%HSs;{}ss(K$3(2n`G{xW41$Y%HI?a?%M{G7lEe<DhoD>x;L%E6V!00ELwtOj~JM{I@%-@9uT47V|5M)p`*eWRg}mB=7;}{(F8KGhl$`}$qjk5$%dJLsi?Fk4^gvl6#&~I-eI8<A9oK^T4zLejzdJaDInZeOfL$=vR|9%HPPVnNN6#+I}!>I5B|XepB{%wYJlA5_Q>C<StqDoax^T|I*VZQ{ppxV#={}DL+5eV%7JAEh!81t8NjJrc$RY$8ud2=&=6pX>eT8lLy}A#ypRCd?FP<_*hpy4csnVm)O_!s`})*i{JVi7C_o|DfHdJNfac!AW{H&Gx+Fi&3XQ$71{?Um@fE#&w@tSRi;zYGeJX_R<|+P_l=n)kX|)yVtlJC%PrLrvGuR1RHa(t*#HUs?kwC}?CDgzNkkkXg8PJhijrL)%?@FHP$2B0Zj|twhb6oawU_6F*@i@P2p#^n?w7$nfCG8a16j(ZUNTsy2I(Ez|U3W`_n$bX0^o=WE#29zcBqHbaAWr!+6m^ZNu1sU}%gu`NBD9aW+0=~}ZPaldgfq1y*U*eBm53o*Ck^+6B!CM20#HiQAH-R?Y`_S%q=wE!)0XS;VD7Pd!=fD`plhx!9BhIfO@j1M{;yHe^PDe$At(i9`qOSLjhR}mS!f)RTcyEat$G`7b>eu;fqJC%hbVr_)igx&ajabOI?OXz#47nS8f!L2(YILhN2sq{MHO(nJg`PN@G<)u7QoB<ax^lF><kX=p+TZ-Eh&&TfDv3<y`dXO4%Cx}IyLsHh$?>e;zLv7;HYrpFP@n~g4}-wIQ@uijGOVZDiAWo#GNYtsa{u&@2QAB2GpZy{m)9s^S^NDcM(13Q@=t~G^8CiK;M@LexK>2B~z_tkI2C>O~KBnc>Yo1#hY<<2%dW?)-?A4P3j!>RvMkAy+EoJA0#k?D|(%l%MO=in8b&ybW0H{#SW+v$`p9$sJ}1wZ~Tn51m-L4g2yf2ZvqWr9iPOr8L#qUz{<K6fmIY2$<RpH>4#NvSE+XD;?50P$L<m*Ucjz(5fTv4+Z3BNWs;O5g#~qUPC|4|4V1`lNFUnXmwqWS%6o>i8^DY=HZ8Ym6=%SQZS*<!y!P59>|nu0S^sOHZhpGg$v-7Ot}Re0amPRG>g-CGgH69iHKh~gn8b2$8F(%fpHLat33;tBww8-I+uSbj)%c(W(_1He>;!_Zl>ZW(ssFY++eNJm%)FT@ak8J@s}N}p{!Y-LjH3z|*n{rc-Sb%t3M0fp+&1$#oVVxex`cNw(o^wM?q@b96e!rpVP`7$jFbkiCyr3=hYt!C{+|4T(Jx$youS;H!UXOxy-3G8L*z#cj}>oh<!N~GZ#{qPyYWdjkeF)psE6iz_VG6F4}ge<hxVHo#c<<aU?{n<KEw+JKNKMSxs8V#7N{XED)ZbwB5<rIA&W=8hzNs#{t>_;HRdUx;g93Mt`yb$=O3f``TbE-lqLT3bp3vsa8Uk+i3x@j5D|Mz@YoYl8!6*(Gj6PBLXIFKJil-UPT{Xe<eqr!){0KFqG>dz7BY?K%3`w!wcA9c9IqxB2#6f9im5|$qk21Z`qm$I%<aVkWa}fR#$&(%194<QtPK5qVlz~UTEDKe{Ln{WUvH<b6_vvTX%4?^ik*@fsk%RTeO4kb1Dl0}voq!Gz&ZwIZil+nN<YQ8>i^fUMF;Pf-SD_%KAnakAzy524)});T7~CMit7xtgZy*@w{~C=3#$yy!1n=PQ=s^EA4Q9XQac!(qv($JGlwlWwNZ;pEgeZ!v%B+dKaR9Oko|*??KbWJ3K-r-0UT292>A&s46%ZvblZ{l;`o@m*z!bBx&*bh!9@k^MX7VNIn!pqB{rx>X@mhC<lKJxqAPvL@dzG{qaZv8!Of9Z7eT1^Yd>@HD3POgnOd%)qf`J3wZCHo&Zo&i3mMZe*@v!CUuveU<B!SL6~vqcc&K<2BRLVQh(pyf<(&Yf-`v?F$;STF_ox@W8d43&4`5bU3o;Y;wj*p$w++)L=iTHPrH7RE|4md@Tu#)BKSXgUoeS_<=FA`i%(FZ+2AIC^C{R957-JF>Lx?ErL{T^i_hZEB<9bHk??N~aWR9SU=@-zD)i%o=o6qEK5X}WQgzHk72<-nA0{Q_h<o1m<Wp&t+gK%y%DP2&E>ZZidal;NM>kp>xi3y>wAK!Akf_<#)>~p{v&ovK2kRdk9_rM;*4pM4!{;o)W$I%2K1pDnQ&8R6iE@Kw8=;Snc;t6+dOA0%wWHNyn7J>|4e{FFHf-$OlU|XxorKjCgsRdsXcmx%q7rd?RrP0RYuWy9SgmEMVofxo-`epgQj9?M$%`@U*1}^x<{g*eMN3CbZ({&;fu|RC%PKff6`7+=Qk6zQ<AgtB5NtFTkJA58W$uoQKmDYddjd=d4491_KJvkW}v*=2=42+rhLaIb?HcMhM9L6!+49vZge5#{7#kRe%45k}odlW+|Ryf_j-B6{~F)(b2tid|1XuF@(Tnsa3!Gx4qNq=~Z!DbEt+a<jBq*dTxY+0u*kbKn(_>;kvUjz%Zg%&!H@v9BmhDM?cRDNCUg;yA!Cao?QK5OeZtHZ$t4lQqPUWXN4C-LE77nEHayj89k8skJl-IDyjc(jhAUXs2yr+b?Q#FH^%gxRz)2o1tt+|**{HFVU)a)itR@jsXyguUR4)uJ`cE@DPV3z1A0rbUrjheT9{Ec-5IL}<wIfAYt-X3@q6@K#sEV%}0XB`Wac81r17b`rZXe4V2NPX-p!v+fjWc}M_%&<~_>HDYK-D~F6DbwLlBI-%f?D?Oois)NZO8yEq*P%0QObcP>@dfp2F!eq}+xORuTJmO-e9TaW`tbxnLt33x#=}{y3^3wzsnKau8U*rRcrr#Wp(>I$VQ02GU<bXoS!h5!XWb{qRTq^XS_Tax_c|k4dL<(S|Yw*WUw8p=Hx8;Lf==={ra*^S@C|^Od^e4OEv*orClWBjUIdjgYg^|}9+DbotmWY=qV(wbi;JvJ(9q2wz0LX41Og)bvOxe$kb#^TFfNyO~tFHad{(uPibk1HAa?N<H8qtJjse{;~gdH_Ps;ATlohpJpA$O>!I9=$6^v)s>Kl0{hK<Sal$Si44Mt-HlzR_JVBbJbmtb+`-EszZu!SExOrw_uV$}jgM@&ti?fxL3qN(>Bo*wBDN&k!80w)p;ta6*6p#6mMTf*ClibRQ)}mMYt+-5bc?E~<mm12Rj7k})%RJS>s)nU@Mww^Fcahh;zzw0xU_zR!;c`-m0Pl+Q*%`rl6DVkV3DO3!jSSm-y+5$5_>(FXNaGqD~2;g<g0)(|1PdPD9DU$H@nMc%Xy(w`C+B6r2Y(b`O-8bx*9-Od02MfQ3ldyh(pJ8%M(y|^k*rNw!;p~ydDx*3A|(qNh?B^Xpb$E)bl=@{N~x)OaOH!*m<3y&wC$38D(dy)d2hC(B7)nNx8#g{IY{4d{;Btb<bXl9&FV<b+}?>QsJP*84n;Cd(p09)Y2yZ!nW!Y%DmlYEgL^tlhE!<raz3S=J<ltrCCVR<L{oGg9ePa7Rt@PoQcu(z8>fdFV~czZDTl9Z9oAqc}5aZdu#<eYH9S4ZoC|J_MlxkkgU%Ac?Dgr1&AxuuGUcJ`^yR1FuuTt9@B!&%XWb5IQCrFLqM=VXw{-i~Mfsb~MUkZ*-=(`ib*s=QX`5xxiHT!xY{WkFT=*sk`E3uE|RR1g!isB8d@g3f2H{BPpM1R<so0Pgu+B8Z~7g0g`#XpH|L271{O%vcqR9g_)a9MQqsf=Jswab~ca-(kyv{Mj(?6~ugAjX{Jecm44EN_ga{8UJo>wxG5QK@=Z2|DJ=J@DD-cO!Y_0?$dYpwEpJDm<I)-)j2lByi@3;n%M=E!TVlZ+jVr3@|}4wq3CkJrVs7@)2+PBm{eGgi9b+kx6HNf-z`Gle`3zUOPu$G+dvpj-S<D&QVAxCv;oOxg8-J#?-df`9V~n;0t;-z%14j>XjlK~EX)uNCx3}()id_WsVmLJ43f3y;4kzJ1P0Nk6gs;|FP0d+SgRzzn-`Pn#)7RzM~f!A)dhFhPMGmdx;SnGq}S!_e|brWS(d~^&s5w0elu{Le|2PDbsA%OFGa`SV|Ty}YzFSEIG{TYgx%>`)R^P}NBg?76rcag{SJNmOEh)Fo01^`L&ENYlOcU|Pi7=+rFZW)l4c~xc<ypxhT?=P1|JXa=ZROZ)7p@54JDJUJk%qd3T6hLfXCf1-HF$uxha>sH=_nzI86<7Fs?RXjefeRv%{=C1GMwWR?ts3v=GLNq{B;^4_@&Z`wvs-kWpq~-{xr$qWW$=pnJjW!9CB22Ui_k^&t*KWX}IJ8u3-uy6nB4qe0fVT2=U=_*mEdQ*QNy>~j>NEiTrv5e&gB*JV0Wx9xQR-Hs-(X$m*aufExbc9~tH(c8SAl>F8%J*u$VAMka3E6m_2H&tTs7YTtV3~7GFHje&~J$#_nz?&X#0Eto_$QXBBu3#l9S`$m7Z43s0w5`qxN&Yn)%;H~3rY1w=&@bbBinN~pdu$p#O|o8XJ(1>k%RRM?rLRbw5ATPsO_}-7qI6w-&ITJna2FsN9maW;zA^ycF@&zM9JL9bcSV^Y427=~;fA;WV5>fY$Yfn6$1>l@W$N;|OmQEfo;jvco#fM!ouz?9p-QdM&njOI(S~4wP6tEpUhxSp=F^_R4@5Jt(W|VwXE%c7i@LwtHmKN=-9q4z@oGg;0JJt5(&)3FNK`1hCdNmZzLEY?xV&woI`vXGLOx~8H}$XAoA2sDhoGQwf!lhc>l-3@R2vvs&pC%g?ICT0z)bSi2YcT2E2i|7wIY|@G1*srA}{+hmfb3WF5&kl0={-$gx0=kOrb!tjuedLds9X|AtE*2x$C)fVIxf&soK&oOmAKP%}k52lJhvtXt68ngM%euOCJ4c*LxauI-%JwZTKllN6tbyJi`N2NE)==7Sz0wMQIf@g<5>tWL|?+O$xoO_|IcJ0g04Z1$hGo%43j4id5%V9ydKQ@>!@9w6%z4u)CrjC~EsBfHcCWr~Rt8v8)OYw{H*LXsqtXdR7_WOa<XKOsP;wKwR#|%Ly63N3Okwf*%lmMZQ0(rzTM+a9qp!j0-47r@W@rf84T08NZ?t*LW>A?DX!8_tr^TW#<gfMh$kms*n9Pk3q{YJX5y?o6P-vyoGMJ|N66sHn2}T%tpBdyT<7E>lROXAxWb4jS<0THXd@w!54=#(=@Q<fvl-fHk_+=)IpA0X^uiSLqW1{NR*{XsI#$%B@oY$WNP7?wk^S4yxY;@Zcumh=$bv>I_qQ<Lvts<d)T;mGdtDe^XiO=Ae_bTHe(fPuYlecTiDm+_B1s81<vlDB}j)+R{CgpmC;4R%v@Egof>A=uXPF?^ytbE9Rm=~Lb|x5I`#hRGq)0FF)+`G5{)L*N|nGvM9ihu#9*2SMnVG~d#DT!8APmhl<gs;QOd2A6qGnD`5<Wv)Y_(<bZ0Ib(1r>X|1%x?k`eHHe7>){?B2nHjHWrj=fozAHa>??lAv9)!DkwBi{;!x#Bjy1gNJr>DKp@K!adrPZNP6z+33RVuPCa#<hI_e-qg`Ac&aZ1^HRhb`LjKggHZom=D$qu{x7+^f+p-Ti#NgP_&%UjVqs!!pM^wOlci!WlpQby5i?6dQ4~bm7ZEjv(^JbjGU3Re4=^m2bf+I^Rxp*GzoBCwm2$|Xw$v!VN}vIF+t7eu(u}}lz73N}$AVM!RW_oXn?WkFh#~qT#o;8$mFbSeo^HoE0>`QmtmjFN%><Vpul3%~K((flkTgi(E#%?DK4+1CI4b5CDpIf#ivRrG_@*OyR=hfl16b|1Ca5&z_e7#)sSTg`_M&eDz((8PE3$9_9f*;(+aWm=3b`-+<*C!$_H!m1kbqDOih_+@Y?Z?6=rPPoCxiyz9$I~ZC^&qq1eF~C<1c%ewOsFXbyt?B^%Z1oH^oOF{?`%6s7ul6L`fCV&=3m(_{wC`S$!3_oY3*9ZAQ$+=Y>+VcnC^<h|^P-vZa@d7OF-)zy#>!QR>8BLyM>xDM)lUvg}SI3rDf<ZK_sOAXgf(Utr4s?u<vCGcStTQlTd8oI$Qf1Mr51Q>%4Mm&2S~){N|P2IBJTQf*S$h&eSnc{-Zg4|R(g3n{Y(4Lw8>0I1sBXJX6~5=Owo6*|k&Wa{H8KUsf~SX4rZt$&%E*5rJDkPzU*oP@MUR0_#RN+fbQ1LzD0d;A{oS(|#?%TZwW_dDQS2YT_48EfaV*Sio%+l-}6i)Xu2C2YFQG8An^Zjr)HcZw_*Sd#Zd+KwP#>S(3}D8c-F)PP&BDBmBG&&d=NVvJV=fy*0QB|A}yJ|}jqIk3Uf0+A|F_g9m7d3}%!nM)>~&9QP2)+H)i91St;qb~WBCcM0gp=F-1i7(_#nV{0;o57QW`_nMNqbM%@3i)22Oi*A|V%x5{i{w)%;ciW0k<=zLHwIeoil?9utb#Js#!5M%2~N&R(wUdR)*^#$19?M!NlrC;5M3Tpsmo&m)3WmwtFapt8|AUqdYiIH9+bDB*m7vx+sixqWenGN=Am>l()evc%5Qwk8Ya&2tciUB{1kO#M)x!6jywBig5XE$`^9tAD@ejDn{u~5PH95=jfO@uT&^ve0!&3h^sn1Lh?m<$szm+4qcrHC3Ie6*6Q9n+1KX#YhE9q_rQmFF9%o@?a;Tqrl)OZ!46+G;Vu|?i8YsZGt=-fLaNK4`a=8VHF1Rpf8YCgj2PE^p*ZBrdY@denNu$o&0C95Y2r6|Z*)}LsCrPH&>=d27ic-ms8U)_jTblL@A1XZiacpx{nu{vsW0}H1ENF(3l@nNO07Q2AoJ;7EW1V=4syBj&DZ-;|)+uPf)nqAnZqfr=t6K2wd)g?2DgvMebeQ=5ZSD*EwT`1e+;Yab^RxI#mE{<@oOr}-TOO4TyCpnt03+k9m%c4m$QHub$GxrTZIfSWQ~PAmFGFXXhm`zJk`#qkCGs1PIf~Gg-5e1v%EmXmhL-;9k*!T_Y5*L?8G$UCtRfB3c2PO{5d8&^T9JnpkQ2om?F{V+&m7!4kOXV$OxyIjtQR<W=IYRU0wtfbnA})X-jYS&B*dmDJXcEVta`yj8!^-lb2JEv&Ya<ToQ9=NH`yT&5X6i=k1%DS7+tVf+=)xrEMU)UKybm|WrH{r!cy;3x`xcKPDbbQahtbL>8K{mF#g*ijp6gZJ~3bu{<brRVI$sIKNMqZDby(5|7LCHcEwI$3|2Dz71bSV3`29FJZ{&0&}FOxZMCbNi4M$Iu6~e7{XqlHm1d+{+-<<Wx_z8_(o1~qcY`(tbGBeA;?NpgN9z+?yZ41<5;2Vd7GbFYv1XbAF;CHc+cw^GZ81+Dn>5yA_7`+de$)_B;OkCVU8vR&oqx<*jsU%e^gxVmZ48Dya}dYw4!lG)hUv2?CAxj3fzMr(d208nJFXP~JzHyvQqU%x>4*$i`aqUCbmiI_B3Nl7<;Js#z)~FYE;!0Q2N0WUQw!XW+1!^X``#obYkCOgd?F+|x}RkIqlhJzaaEphPz5`UYNy6V$y4!*T|nFO0<z{8?#8?UFY4NXAwf4<_D@E-mCkW=^gV%&9J|=8zmAutXARJuHnxd^&lh{}B6V*Qc+n^(FCQ-7<AC7&ZF41bJhw)#qf!n5*sH(HE#SzklG1kK0lW+pKxj17lVfiNk=8-((22mD&7=)>38G+vMHj(p;@3o7_+uj)QlTmD0lNdAi(D@l%M7paiEU_VymbfB|1oNO8K-SDbpNzr<j-O31aGdgT%w-ZXwyh%^@<;<LCsPb8qNZ}E!=mTK>w8XeixPY(k=hXwhwUfTtiU6*RW&J6TkKO+P*G>uu-F+@<i#CXzYqXc)3U&)1UYN{r`>Yb(M9C^<!bbycPWtWE0$-H{5=r>9O#?m;wC^=u|8-7(l$N#WajHn{gEFSYyczU5(t_<`;}SpurTjadAL+u0;q_d|eFuExIsh?kl}=wrL|vnGeeiKk*P=(V1Fj%OqPlKXE=IkI;6M1{0Hox}l)?Q0BhEx1;8kg9_<nR)~Czh85q}s%%ZKrPvWb8W}G`tE(6{BGggZT^k0iP`db#r8Y$FzJB7=mcg78??-?&vC1Ms*c`OPLE<~<g)qJbC&&5nzE%%jJeSxc`atal?q&_XTyeeL16O!Kzq_Dk>iJ`c9(;6Blo8TLYLf7JZ8Km{gBLHGeE!%}_S4H3x0_U=p{T9(kv7+ivzh%Yv8emc<b@j9l)p27YEl58U#D#^;zu2QG%^U|>Bm_LFCVrxqK^kA9UQ%8QE!J=XkexD7VnIiEx$z6M@rkj34wMIfV8yTSnII45GBi}M{p|aos_J<CFQ)}x%nE4ayMi$wFn<*>Iw#-Mv&QxHd3#QDM`CH<WzPnxjby0&APN~NU0XrDks&s&;_2^N(f4erTrOK;#XOVrLC8)35XkBS47YI<RTI26i?HExLE>X_`Gs{lvQL(OXRa^3Wc<stZ?ZQprHu2poGcXHgE#m7@A_Kn+i50{qf2RzX>qUdrU>#YSmp(HUdVh6n}Y!OzOi|@mDJhL*_Cx<9qU<+C81DL%PBG;msyz99ckrk5tf1+rl|{r`LjO=`&6H!ni?lKTLHSBOUr&A*ESb{h9>Ri0lrv;@?4;)LC71Vap;UnDN@AjU*^^d917xL4pA+NCB#Lj1w;quQVM10098N{G1~f8^rq2twXtRXlK-8HxUYmzU7uu%A`H^uD!TWs;W8y4hJFuKmjHJ*vS`M{wx!faqndQU_y^2jymNT#XhDy`1fZDMl%eIW|*83)rT(Y2K7LcD~9^VN0PJ3SetE_y*&l9eQ?LLLI%b{k-@^m>4VsymWLcXL&}V;d`?DHFVrx@{AbjU!;$0kM%v6K)1tdvHGvqNv|{$d0Hc&ryD3#JItbeuhw36D?Rx4pA(842uv}zBQ8&2(6y0WTv>LmObH?`A5kn1Gro8?bjAPt_B<|ben&ybm^PGphsx&pk-A0>8+z@@9W7;sAK9$-Y8JK1MJlYI%HBn_ykXh*O{6%EyEQDqz&i2lBoTdps*Ail9X+JWWv8s5~coP(-u;N|ZY<m4MRVI1W!PJ-RWqaydWip~zH}%c+nJeV{D>;|ipahIT@fjCLt<E5nR5n0hVkPlvexT+Ba_NI-vh?P>&+aby|1#5%-Zw@NnQ9H;8rQA-cBEw=piHC*s#Fl<2(qY}D&=KDU3gSu87&w5Q@NGBUWbch-A){{3j_>14nMAS6tzY7HZ!9<esy)1K}S_lJAbBW9CkXJsBOCDk@GCXK<uLEMcJw8IEK&MvPnpHpG-fevD4kO)5+`*+N*rMaBv#uJdaeVB!~zO4i1i_!Ga^fXe=r!EGpKq020`ZEc97W6$v7WqDWX478Ml`%A(=|1H}<Ag2Y)8$&w@jKqN`|2q1A0NiH@7G?grp6d~D=B##IPI-H0FPUE^gJ8V}@ToOPO6wF0S0US{z5;@SQ7_Bml{20%a;bdGiB=C&*)MHj8EK~+8r$|^fL?WI@#r{E<`1Oc)zX2BOt1(#0D$PRqT1z=11En#Lh&V)rN?FiCH4B9dl#r0ruDW1K+CV-Y=O&IaPlAQP48N9#X-coHtjvt}DJn8DF7Mj4vfH+dPH|z{SStak5JlyLp|(7x9%`9hSuPMm6c7j(Eo8&PJkFEKyBde|%sFmn3H4()d(OE%I%MW`XK%WmW5&<?=<H>z4bRId!Wwt1nc1@U7$yM?42~T_!M6sHaDhO0H{3++uw7Ag@l}4YDt;Y1mJz6-axT5OcKX-<vF5b+)S2gH{qR8pTyL7H%m`yPhPy0X)X5Y?bSmvT)g3o`()E))_LOBWK6QyIBTI*Z1h^z0Ev-{V5t99-R|%6CiZLb}UgSdWll0kfs!D;GE^b#_xmn6&6Cmn3AWiLuvQ|x5{y!hpajM6!F~p2>?ylIrj^DXYW@O2z9+~MvZk9LmIdi9o%OEVGUjN7&*SDFfD)h9ss4Sk7@}lnX(bHP)vbKf`pH)eLn_FrWa8(5J5c$ABq%^6pn=F}Ehw50E2gd^d4LTD4hS(P2FyXLlEQ^DUcO}!^*0@~-2ih4CiBRe_O5c0TK^Sp*Po<?w%vWRzi|{h#HNi~1X4`wEdu_Br`Y>Cn3nWmvVnvt2WeP+Cg^5QkVE8CpFwvNs2y)LZ1ThekZ}>Bn!R{_%=*^jE)F>uNuR0+ArQ#y4x|U8+_FjkIk!z|vH6;j{Rf*yJ**cc^<@S6b1j4fZB)~|?RKs@Kq6<MSqUSyXJ;-_T;pj;S#t@HPEsi0mG}c=>D-v`hBVhm#42?>p!Eihrl#rDS^8>`8$&d-r1PP;ss3?Rq6v%Lt0}LPl0nN;ekhG8hw>-75po#{(JIBYBx>VJh0W3r_zJr}ZFqh)8<m))=e)6S|sU}Z(0GU4cmT-R~?Ke~6=Ery|0a(cxDcTYIc}u%EydHgaK7b%G1VONt{XPN`aYaqQgIG%=ymgvaia|{oZBs&w;e-$)(vw3$A!i1w_03TrOnTbTUS>z)q#CSvUd1f%=Hwi1*C9X^KIv=)>wU$dcJW+w+&gPS1WjPqM!h{J03EgeROh?GJ@NEn)dneqtoB=yWL^|NQ=hs`iD?t(x6{5IaY|<Y2xV>aW<Wwd#}JNzc=^}a<aiV+8ldtX97p5<g$lYXI&V<+d63FXa-rXEj`M+?p2b^W?g{AbjdcvOW>3B|H}KltiQ%>*3KpQDxi98az3u(0;J*7FXj)PjzTBtcE2rA;4zQ~Bq_>}%;xdegd{$b+5t+b?Gl>5JMQEFrDW9ZC9}I}V+Gn*wCZWp{V(mTGGQ+Cf&;M%AaJd(@D1zBnd#f^}zA0<3oz{f9kYe0S_2_>rpPj!^UOzNQTw705xmE*U*$(<@n-!3U+_afxm5{_X!x^Rc7IvHCN!=Y+&Gv^zgq#j8F4%PElb7xwI&UdbF_Z!Z0ss+r^*nxuIxjMI&9vFh;_!O5Ls9!KfIdgte4~ED`0X@eu#DP6JJ$f3W>nk{Vh{mOTXz5LZ&_^_vV%VoS%p8B$Cm{J&#jX*@5IDdvB81WAn$R)t$@6h%EzyRP%!@!|EsE-DG&bBo{6REyHIb1NMACa!1@}Nm_%S+#4;$@sM5ku9*=BoyMkmXfMQEnT3+?*0N!yXwmpg4y!kRc<V5T^V9Kjkw9R8m%yR6q&QJvSkc(mflY7@PW+(l#A~oS-Ginebf&jEGNXe#wOVfR2ny5hosvEq<bsftsAul(yi1t6+4`v^b%YR1c*NB({k;lU`yGbY6xSl>ANPyw8>{q3HIFjWZzwHUcFA#e^<SgJ)_s)pDZYwbC_Er7hj)auh3PTf|Scxf`z|v;sqYJT{Y72Fcgl{vL@?z$CBxh_^T=Q<l8Uzx{2s!)68Pv#FwXLC4I*JXhhx{HpI2IJACgB&*hJ0NbsZp{*NFSCYW2MR8BZWSU=kY1vhJRkmrhWmQ_@uLHlV|sCF%LQxsRN=mxs{?!LBtxlT$0()k@9?KetPdpGAlwgu<NjcE_QWDyiSzqCxehp)`+QBjR*k2(a~m>&ndJQakLOm7(qLTe8p?Ju6(Opb}kz9z=sjy7S1aslwfoOFAq{aL6afnMY;r~yVBazglYP)ME)N&8qtR?7br-qil}Xk7R)ud2S|4_kEi6ny!?)FVL16WLX^Y_z@;aB97f`Qor-ySmVE=KKo2L@XX^01=dTN4o$OA*g94T&KUM45HQBq1F@c>a_k>TekCm!%Yz$V_g?fRvOxdevp(LM?m=9-%KwPa>1mi1`qpOCab}J7yVk4mWJi5*VkP?*(lh;Q`kE@3+=QJIvuG9=^kh-O|OO!@;8`0ywk0$lgTUCsEO1(Ec#XsXv&g3Csx=(C{*^Hh`<2GY=5N&!t(x;U{omG~xEX@&*+H3pAqwAvuh-7d}VVJsip*}8w>HqWJAk-%yravLTP}chrA)|;!nP7p4n#Y&**cU~km`9&IEPm?dOOB5p5cJG^?<-}pMG!j~Hyrmo084Pv|BildopNUe_6k%%*XU3w!ria)gMg8I6$~{}bZ%-`o$FSm+-N2vqg7g=w({m&$-mYgeSy~A6`comUOU@h5D+Yv^0bz+?n-Du9?bt(LOSvSo$x>DPTB(!^cO3!2S?0+0JXQIggK1!wDTqQ3gR)|?scf2RVoalO1KROS|buEFJEqdq2T3B4j~eL$Bu9H8Fo4+(XoXE$vzJNGUZJ=;ST9%3LPuN05w13C}ttFgrOOUm>*wFvN8rP5V5stLC~xwOMJ8U<ripM99__2-yqbWG*@Kq<P<BF&V>O_E}7fINCClSXWEwl)JACl!ejit7yy%6tmh+V=RPEu3SJ!7H=@+aik6~TTY-MUv4NTb+eKWxuRaU(O?;Ju5ljryySYcy4LS|yC`O*5ZEf8~*bm}r7tR1vilD!M0hs}9%5y6Q&htyW4toXNZ;yor!0cWUhl=Ad5=@^Q&juEtgU7&b96Kxf?R!RQ(Sw|M$x}dk@``vjC%RwU=oG@;-7o!Fg}>c;R?XrR<Vs!<z{;}!?%TDw*7&<~_&s|zAJkji`X8xC>`xMPTq@@re|>(TSC{@%g(Tu*^ir9_%3mS5Z5u^`#p(PTy`skZD+3}8%?}ca+0$#cQEy!Mzp^jXf8nnCfgZn}UYd$c46nzAlGcAJ-bz<JeVM~lR4zHlVL^`2yK4||b~56c=AdFEk4VE;BVaLuZS}x_%?0+f_7s2yHZhHC{~^S^%&+8k2)Gsp3B;Dbe{l@mkuN48*q|Ov^cIXKYg;DoFb~(6{NKn6+KTH!Vp{xE1TsAm%IvrmQ63Qr#X*B5X|5ZgF4JPuiu<^7DUKHO9-_$Mg09dO=@j(FEaMb}i+Ck(Tak-nOqv11z(wnHF!MaJA;or>NeJXEvkT3<$ua|qIz}^#Bh2PP1(8Api_jXMWAhJUaoS>fl}eu_hdV2?AUP>3aCeVi^cE??VxykPgZD6}Br~&d)SK|<-98VKv&>wBe60HfL4DYF65_#K!FOogipD!AhNyfy8c!I`vdaTKdOWnv=jF85RzL&lVi$5L$N+P5zb+q82+fYBU6`lf*opHk#YoP1dy9k;X-eToV+5RD)*vi{y5;ez20tU#U0kv;%*`UW{52j@Khkw5)pQIo#HcaKPT878<@@ENh9M3ka^W|NY`m<P4v0I;o6`u#gwcBIKu`rQf4h(`d~U1CWhwMQv(P3~<Oq85-|b%K{;bl=SOej!cXazJ3HVBfoB7(yY7!|ifU-n;c_zgR<wFqst-WRHm!*{9HByM&-WOMv`LI3o<x*(f^;61nIa$8tZm>0+pz3-#4_eBHd!k@Zxwj)UB7`;xg6cX36IGme<VIzSX|F!^wAXc*gkZ;nyuM+f8_Ym;AR<^5I{jeYYIdgzYloF%@d`%zU@*=CVdS(I`FnEg$f7$rcLYnLVIJIf=z3=R21~s(ZD6~OKpH9FtKq}NSlrNpBG>SLT&sAAe={Bkv3cE7R}ddzm6szAt<vJKQ9@+Bae;9<RZ%YwW90mh2LgJ$CKEgLAYZ_puP9NVQ;vIZp59yEezoUE&Y-D#Bjdw`Oo4<zwOQkDa3q+d_#Ca#hK=>1^`l_;>9sp=P@Af;GmFe%kg^9LQ=jP{Q@~N0uxFA^lpq2X%(#l;nd-^K`#I1h?yVq0k8Usv4#WXi3|E+)H{dIO8FCW&ZzdJJwEi%j1va9-&P$U!ejgGPb;q8alMq?vR;B4#6SX|8rGfvT`eFbP-JDeP+-F{#m&^C!sHhQBkbH0o!~@Zhz^EGpRS*oAId?c;qP*!63^k)O)3|4ta~Abgapy7k;0}bPsg#82^VsZh<R6cxG;(_8M!PiFEhA`J=Z*_5K1npEhUdJK$+GcoImTeNmNmCv+Ran<X|i}k@sgsVC&CC0!xd!g89KezG5ki{@7m{pp{x?d0Uxzv@YVf05hOA65A@*)C}138gxj)Y9q^3fMA*+%A3ubL$x4vM_(lbPm_R!o;auK5#wY9hz9zHm|Ew`Jof<IoNw{w_ZBNm93AE^YT(RW>;;f!gf}n}aU5mT~x;f7xUVcXZJpz=v<$jfRDUQRuRNZwmaf6m{Z1#P7OlgKqi;XtbZs^<OU@l@$N0$i7a;IV7uYgPQa{4ZE@F5#Nv%I_xX|?6@u7+ec7YxuO7wnuoniw-h2bI=wfD-|eZSgx<WA*{=aHOprH!fBiJPVKjhOoKhw><u*aF))5)r4ELS-<jTL-BKM|G$E9EhQ{1aP><-HV1Qi$umIeC?Bs#81jSq!9-@-G2c3O6kKz;Md~`*Y(&QsaN`EZ%(whWMHB+fL)o@#2!Z~MbZLYpo>ANwobbP>;&(_<E(1omaq}2-bI@RGHja$zp1vT@+)7K3IV7<A4T=&)NTG{{D{pKJ*iU?`2u|2|&4Y>Y7sO4h5FVK4T;m>#x+r_^s|^?qwz}_<^_8n@>o)_85&Mo)?e_STCd_&!<)0siz>}P?&x=YhYi7JKtZ$ICaaU|rZo6oAG2EmjT)b_2S?n+FfRo+ly@D^(dG0G&lgd>9Y6)LEZBUU&GNvGO>jCAQ53D?LSb53gUvSGcF967P@vc=wl*~J9HJ|zAD2EHg_(zX>wr!&v)IXqm$0zrjpn+gBsD&A-ukv-+3BQt^T)@Rz1Ve8Q)SWI$^-DO*O_Gt90mh7Yd2_Bvb8ZjXx2yMwX0M|FNiY%{t6aT<>Yy{af;oV$*@oVI*(|mYxw0t|n93`z7DHKJuN3psy418nb_Cd7FEA9w_yeSzdV^Lmj-{GvZgB!Vmur^1+#1f3;H84`@~~44gymnQ!7J=gPq|%VyZsQ^us8$padAl36=L~I;54v0c1yD_ChdivKBcnj#*IqCDS*JFKtr|MeQ<CbGJ-I`Olsp`r?EgDSLZ6_2Uds<tq3IuOwkbT{E_4^1Hu4eVY1ig6tR%nhfyotl(aLUo@xBDRc3`807SPf590mP=ktDqENxVWH6vrMrf0~J%dptQ1wiD?pw@?ZfaaFM_|FTH2)mw+PX64%^4Q(da?AGeavZju<B4c6YC;FH8jh_Rgd4E<a!tx6v~PX%Zf$hWc&ipZiWVen3Te)cgl27$5VE!7z!fS=DFRB5B1zwxY1zo9d8_2w&q>((p_I8DIZVDy-naUK@qwe1(53zPnBw0epJYtgjp8y4yI-1#Q^Z|@Z=$eg$5_7CU)=-;u2*l+oE@9~V<3AbLM(HVU?l-{?$(@h#C%cU*_>wdI#ujzMlVy{t`_DqE$o|>1cJmY&k`~tTIKp1L<iQKuWz}uvcP~IQi=OicU0++IGAln#yKPbcc%{N-xGvTBU!eq>NG$ex<jN}f@s;RFE-r4Wsq3c+pI$<idn0jvsz*ht@eu<4<zfSa`G9O7P6qh3U|JYN4cd|#173mm<hTcuR}A*EWEuQsmG74AuDJpUp|;3K^CwL<FV*})l=_PYOL#`SrT7d7ByZh^Z3<Fp5pT%Pi1y^a&{~1shQKlBhr1rl)#T-^p4)Fydx`yM`C4&J!Aon0|IT_s$<Mu(UO^a2Lp>UAN-9Y(GV0-t%04n{MkPbP-|8IZq0>=kkT<WG{^KnY+ePOA}A5m*BlueigcAx9mgY%7l5tB<OfJy1Oc1gNy+`6lZluX`W!t8XrVK609xDtfRFklo~VuR)1tM6;wU~6P-M(e5FZt(`W71V_5Y0FyD8ed1QlXAS;msswbKFz$exlW^FyRJF#;RPu%((P#WbaSDt`GU6Aa9L+wNi`q`PgsHN`Sj#pn87J87G08W0E5oW|LwnM~WyXh_OS{^3D+_^ghy!$b4wZZZ;uaRzl9akX5mxx7mp{^R^Q8;^;5l3K`st1L8Vptv&%Yl*$|!-Jan!6Ah(kxhbzKXLJLf3$V(SXJ1@K+XX1`(d#xB#4PPw{oqeMRUqQtgQ9I7vnCU(h>;fKe{JRVO?Vh4fqSC8_)xQ?b~R~wv<{x4oK@&1=s?_{olvMQw<k8xa2yemg4#NCcvCWR4}>t_$85vvW|X3E2mT}x{WB8$Oe@GXPri}IP{9t-o%LL)pr!rE6rlB^%XlXTBwWGP#`9D5^;n|*e;ExdaDvO7k?RXG)xznXd6}RKZrCuU>R%BH7iD%hn7PtBq1twwbd#gUQMJO(rBE*L?(SM$H(;_%f8;Z*g*=103Jrgi*4|YA!Kl!6P93kkh?2g-ZP9`Hsx<96+o$X;^u)`Upa5rUQia`s5CW8+@P9soOv8WLyo%j%mv*cBmNxTdhbC%19~DrIrC6Jg~6a>FA|xu8T1!Qj_7ceUOa4){;MSfHQ89umy>>_<0$&7<GWXy9{=7ku>R7)?gwrmMUdRcumYt$km01NlZ80d6rGW+xO=SUeCRJH-6Ft!yYCS<t{@x-V8z<8tIjAEtXLmsV@nvi|DoOPrc)c0;zVu}=?(1IL#p`Mm6rq~{(aVQA^G|fpG!5>>6QOfPPBdKC(zxuhD#nzXclMHHj8!rPtn!dGH6Or>s6+sa~WY|oD<#fN*6jbc!f--IF)+HGSl8glM?vAhCC#nC!ilQSys!5G)kl<l<q9&G{B_cVat^B*2^5vO6_FXk%IV9?_r`58qbhcG+Pi8nNjHErq6~mEhtCwh^i)>&u038P{j_#B?O_#_NVe2F6^1G0*4m!k#v0vF5~%v2K+3zjS)q|Ql7e!@(9|y3{s10xh_%)dbRAVQ()6)>z)Id@XK;RXsDQ@G%~_FwsAqUx08lW_KQnJkYD<FtU;YPew9f#VLNr043x}MTvG!PMqA$4iCw9=7XXPA1jih$uuWvxw0L(MCI6BtD2|u2W1rQtPXT{wwLh`56(O!{eWW^0Ge8hDY{q|=K3SU^hS$|9)31gdz!GHqq36O19XXWll)-I4Fk~l)cSQSYxYHj7Zjl=)bQ$smob^I6UHQ#KLC}v1>(qW_gj|3(I^2E~+SFgYT5&V~U}35)F=v!PRH*Fd^Z-|Sp~V(9v{8{jh+_PvyK-QIcK}UWd?NkE0$r{O98nkuf9t$U5ki3v>nQIfhIbr9Dt+3<J8)E=_5Kt#FfSlq==Cd|$@5T~gGG=CA|Mli-F&AeM0i)2ZLJX;z!3#oyS_(Wt5nl^)$pvg!OT3SF7>O4%>qsbF5%QQpeBH~X1Az^3r$QoVs(Qf<87tHJp=JgC3xIzGF9v+N|I&QZfcIW>tZs!ga`EZY+Tj$NT^U}U%A8$z?3W}te7xW<>3X%w8NA?-tmS<S>tX$bXBM-w9zM7CGxAPV`-ItM@V*?l{ZD{3ki^~t9ZJs7eB7TAOfSe%2V@xMW-CX4W3`8&t(3=@Z1e9qs9VC{HZ+M#tLc>!BkrBFb9SAo}hDRWOH5msjAW%5?C&aSw#=HE-Y=yO|`rmMJ+lqMQPKVIAvAz&C?6SeJvSm5x_JEJw|bC=y1nMWOuobdh&&aVoMoPU^Rfikhd0>hIeTINIp@<z|Kttiwi6l%Ie5^h^mI?MI5i;0=ftwS5C;Ry|fKbnSe^p3s#e_Kcm+!B&!U0t;Ati$#&A?1hk+C^HfF23ieW-$p0l&m1!H66T61CqY$Vdu@9pPpBfP}FBd^n97#$SoVp1adRx@!+LYqVP7B8qDrAl`O;;!&vR5(7^#F|r=@ofE4hlsPNR-c1n*<&Udy|7V2x5+MVUnH?jo6JyA9X22Yg7lvK=8Cts*JJ4v$kwe=!dY3^3J4S13Qzi0lo6reC@^w`np}pz-``wC@G}har&Cd#K<t5wR#`~bp$MG&&%#Y7K3*Xm(ij!NsVh-mm8Bmk<_`|*bCyTMa0tbrny3ySS<sL=O2LauzhxV-g=i<0?7GjCEBRpMBrLC7S@G;RBqYYl4=cISelw1Fq!u0?Rt&$zU9<6RX4;&cgDZ3D_BCO<PWL2!m3Ubd4C6xW`s5m2?$#GT;}t}>U3jyUqJ2F4wq()Jv5n0)zA&thAu3@2!=r7mdb`z;_QW4?Rw;ZH9H!sh90Uf7JDJy-@&(U^OFoiN02Gqoxo}vT+}g*M`YZ(NyDmfa)ea_Hu(KN9oVRjY101rj3c-uP!g0JISn*)+^E=ddnuR?Xp?PXevL%5%|LnDXbLQa+!c;fw`l8SI?~w$Q!NkR@Pp{0lpe7OSyJEiZA4rwt#o-^n8>MtFY4X=QM^+SCSb<RC^G|CyT8hMpG3_t?i8zC%;LboO7w*TTwFr6FoR(Id#=h6av!3^V`*4F)qD4%*M;q~9rS!X9jGCNL(lug_9eu*Ot6l?$*=6>>>Ws3&6>qs3WAX+n4(3A69>eLxw#B`7O08o^mqPkftr4h?Se>tqg-;|?AbKm0333{-s$?S;Zoq_u=`Q}X~Sh#U>EQt-h`+bHP|o@gbkc87r(0vgCAOrf~s`0kVvP^)oZ?_Jv?=)PbwnL@6%F5h)a+0P()0t6A_~#Tr;9RkZEbud4Wl|BjxL|)B&6lmyd_IZmlxtI8X?UXAr&?LP<OW$c_p9M(LX=6!KGUY5`-kup(8>O=2O`aWS^cf&Gt5@?@j+VYY;FuwB|sJMfs_gwx}Pr}i)Wm?9l%%sJTUr~tcoe2Cco1$vHS3Meh1jeSLJ6MhvKjc#b8S0Yx}IK3%sxr!j&R{YYZZXYR+bly10-N5?hP2*B;L$Gece;sT})EM?IYu~|%__A$VriKt`l$tS2${d+Ci`RWib~l0~BNvC%f{~oY;F)eS{JeTVw%GSt*|H!Z6(A^)(JjPwzL{0W9rkk)3EXgxi=l=%=L=+uxeGw4^T92SG=E@x*CCNO*6JHWZQxN#P@kq(d<U8ti@dB5h2Pb`9ta9+mK|I>a;FR8m|{_ALS@p^9rRXVT9Om8rd`os_?|{?g$RKqD&wMQH{XUMAjTziD?0uB!APJs!7a^0q87CA)hpDs7%R=aP#ZYa3KMPYsC})ynm1V1Y6L}3jOt0Ay$a-y5cyF#e}uND(RxitUYh~ZlR)*NC{^3aW$5nef@uYuRU!m2rvKC&-#dg+cyZU^(jVLh@2U=LdbwcSKR{9r?vh)#ENiae_>x5#?k$WX>oU|h<FpYoE1ax7a-4!y_EH|of~f<HrhYwg>eLzyLOxaQOS^VY@+vK|sK7yaTF!TE4$Sp+HldF1Oh2jOS%1Mp(4;_bWwAn>a@$)%2HT^K&}$h$VGO?oD-fH|ftwoAzn-mYDi#mp)<UbB0*j$%N3@<?xFzV(?~fzdk=)*g!~yGN%B8thsy5j~w+5`Bf2P`a1HPmhU_PDz8+?*@uMj=vOX}2Wl-mOQrZ%}J*l7HvbpXQ9(^f^bV@z}^wy2w`)*YU;V#K;D0X|plNI}u)EaYJ?QgRnr)77>3-D^m>Dm~Chz|uSDEbdAjj8@ZzL46<#I$ivskwmT-E@irAHA5XC0cI{en-!a|5d2Wj;Z^kDd0wn}T19674k5>24>_x*)K@|5DgOp-HVw+5E!j*ZFp!EvUIo0XH@`kv=*-qd)@+(ZAcP+ZV9?i9wthGdax)VZ;(DkM;GUOMVThflYD8B2tj0u1V$nZN1*#`JgKrYDFQ2m7zqBY4{7e!ZAlmB8Y=D$gOa=nXkK2x%)5ToG?*f-tV)_KzTzt+9Xl)4gxD>o>Y`Pqx{dFEQJCzp+rj5e-`wOE6ElC0qC-J+Dd?zr3D=sex1WYX@j>=ddC`8>Mbv1OEpXcc;>j7Q}*+czVurHuk1E+Wj^bUTulfolNe;}P{Mo*M3M)wd1iC5`sOus(LV4Kwh^k=)2!4ldk)M2HzEIRsQXOtF5=;S~x^}S*e*H+K4E2>eTB3zrwbY^d>o}}8FdQg$f_|U#VqhQVnvh~lSsL4y^4aC34(nchw${C67)DD}*IHyP;xBjIjr5Y!KQY8>0OEj@-P>(3GsK%zWipb??Ig{TPjc+s4tOP&mK<mwboG5#b=1H>|b5`5*GV#Uq3+dzVL@lo42cEUWs=mp|ngaM4gZp&*v9;ng$|kF0P>Oj2_nQGWUj~>DF*YOY?5z+{85j&5?Q8N#!spn*cvU%Q6v(hEjjZ-rN#;{vgicD)FtSa^f}$t2W4=4EY&V&*de5F8-bFDdj69b39#pPN(f$ka{EFotZapuiqzjO4+T^cd3^=se(1Od%461sYcTVHef*Cg;z=@mvDPm3(PR^G>y~02E?l(brU#LZl+`<KB7m3w)6J|u94}q?Vr6o%fEA!7McrTPSfUG+4TjRNG-w^C8@5(5W;Wxk$c_(Avb?%Q*^#xDUsgrZxRh?x#zss2BO4G}lf!gM{yu!`H1-(3ljE-i>3s1#>+$@0X7g{6_i`K*-A({BuATX-f_+J~Fic!IrKaHiC&C%5;;lN7W_6-IvWBkH~6*<361KF8%RY?}#;tydQAT_S|$9og-2j)1I%G*u=Vy;}VzzSTrGZno2vP^!$q_l#z1WRuW<~lSXkk{N&yBL$hzk+uBT2yZ5r57Gq!VdK7xTSWUr55WW2Je6#J&Os>!@6d79T9^kPzW%0dg6H!`cnc`M`swO5)bGRm{UJ!-7J;0^Yivox_u+IQLTW)u+$q#0L1*n#eGY)T@`WFI1><{MF4sA7Ev=ucW%H<wn3W7IGfwdYoNRut*eDI6<J*Xq*8{hM*1@fn)m*OXU(pL2EpG`F*1UIuG^aaIisCrwwuc-i)<XNaNKp@00)1mvs#qQEG3PXGk|5+mijii%suZx{Mqjk+?`~ETNWs5Lm|^JE6Q;c^goM6OQ2IOe-Sr0beRd@C7o(mb?!ONk!JD-u63xj9vgu*`+mXjPgp6SP!f)DQ|!sCH<<Bt*jMGLC7Z6tTn+jL+_!RluQBP+a#pup3-d4*`SK#bXfixIzvtegxdDOO&mj+WNU&Tn@`<&S$~836Sp#-93{)kJ;|pKJY)t9URV9W$##fgD{aID(fL+G2hzP`3t;m6HpE1lRYCOkEJwOJGERK{&#)6Lp2q8iW`g13A6Y5-~*CwH?hoAE28dJ-czB){Chx!TMU`IF75<4}k2$mrP-BO~$E-L$+-tCWxkC!9b`kX93g8P>S>dOR#3z89yyn$c_kZjoufNKI`7?`fmjNBUQXFkMWW^7S#fIHsb`C>6gOJwBNfL@$fo+D8yPFMNbL&~5ljogXYldI1TlgEVxP~f<ERooRQjE$@lDev6C04BvtUb%hIgY+*6Q$porme~9PZNL&MqUJ=AVsxs^sP@!<b@=Cwc@)rBA4(~of+AFOm9Bxriv*WrK+P;716?$2>g*5w8}~lcGns;O4nv%)Z&=wj)gU8xbXp6~U1%mZ<E7WhNv@6BT7dDe(u5;eO022M7-EI8T<P>Ei^yugLBW<uS6j@AAu#DO#!0ESm2Md?=>&p+uLy<7sUU*(7(>Jtf+Wv^p{lF`prEDmZd<0@kWFV6z0<9LmzY5~4)1>8q#U|c$cQk#GK14<F(lAgt>M|8iyVR<6Yra%fC?Z}E2N>?Q`sKl4&V;t$v`k(!${9-WA(f`+b!)?#?ilT&j=4_3M$VI4KXxmYX+WPMUnwlU+0OHv~g^Gfb5XXolR@t9dfvqr~7I#oplZ`+LelxWUEl^hMFP%Kfujy5aT<&zX&6)HLFORION>%iOs-m)}eacWFWE!zJ16%F~FpzjzAJ!u{ywGuQH%nO#&o;D$gz!uTx-Xsw#|~m<ev+Hh$i<MDjebp$tbfZXKryFtSjL>v_=^X<5&1N_GfGf4w>}2@tOZyodf1@1B{AT*kQ6dceq1Ko>1iNdO0_Pxbg~)n1G1QuAKs<yu>5$Jn?|dnS|JO3t23TZZTO=aaAzU(8iZchrT_G|7C`@gs3IYW0+cHG}XDrT5Rmiz=D{WA*jj-)2`|Sr;f_Vvg;LdHr`?=d^5Vyg!--pe))aU;F@Qc|l9klO}X<SI5%-mkz9#_X6s%s=L8z29Rkonh?9{m~MWPr2gdqir_5=v?r`oi#a`--KedQX0_c|(v7tG=%)c)K1oSaVesR(ZIJc+JYJZY(x99C(bvF^|A7^(tm|@L%&x696ri7~8=!QTxf9k2iCZdh02yvob`O$~<lo{(aC+3Zrr8j~e!)Bh_X13MK~D?j7{oX{<jCcM1d{uTiw_}!d^j*Me1D|#Z*SObGY~alagObmgG7!15&)xV<;>O*-ds`MA%8{+d1!nBuk_H{jaL93qq>JLNM#Mg#sbQ@SRzHxa*8?tUpyq8nbln(G8t0_s;YsJL!AAU>?vral^Uy|miWx?^A>o>;VIBi!4DI`kW$K&WJ+#ZNOWk~{-qv9kH45RIs)<m_W>)YJ)JTv*~hjiEQO`4ER}L8%!4EZ0(nBAjwW&?Dnv#gA1KnxG<73+M`GddKqSF5%gQvXv>rf!Tm@BEMneWEs-@Krng(vQ?QRISmvipA9F~1`n1+=8kT(ByZS73=cS%ijIwU4u^BZBtX)vgXD}g5N82lW)yLrR1YF*K`;yC!2SFdZg_jW@p>AI?a_v`9QJZfc{isfDw)ssy{qtRR+kLQzu1F{_Eu~tx6UJVo{t`x41<vf+E4z$~<)NMhZ)N;0lK$Z5XIvuTogA#JEU<B%{*3n{A3P2(4h~|@_T`QN{lgIxsrRTFH5;df`23V*z2P>0M2o$=mZx2?I!Ua+_&TU&?v&zN8>{Q(|mq>JkKk$WV1O>A3)43RB^|RYHj9s^?LRoGEse%B>MvO?6W#UftByuR&<p2v`LZK?!y7DVkC8D9AMpk8ntF~_4T45O-A~rTwr9NL|C5M$P?s`!p*XkhTSs}dC3wKJjFlSOLmuxaOf?3bW3Z!u-m|B%A53^LfP$8>s-MU*<oVzMF!eOB6sv!-LiHPISEVd}kZge~=d#VtrrBVr>#az}_DSTM2tJW3g7VG#%In}xj^DGM&cwp5JnuUUk4l9-iBWO@JP$Uw!RT0c-baI|r-3cRL<F?9CX;s_N<uVUyGik0NMr<}1@4*`KQ9y`}1wueHA~rgM+m6wg81orMnxWBTG8{vvWBN7BcwczCqhmC3(#9mrQqRr-mWv0|<t_z09Yj@>z0T<bYXKMyIwR!oNF6$T?C{^yx015+L;wNI04XUN1C)FIj8DQzUv~744BuN)_}+{(!jI3XH%E-Ai5(i34G0tFpYT1|GD<p~F0;2&ezSdY#tqMp;f(#$Wu)u!LGN$s(dR!%rF>D&$lmbDcT9AQhae!Bj1_?8A%c_98GRu1_7^2f8RMkV-=rKNrE@-w5K^Z5RK9<wFwXymKfP)9#AG@yeDpbt?=yZsI9Gnp=GXMGe20+bW*S2;5`1hpE*~8nrBF$`Q)eop{C<y}+vAH5p_K1A<^LylLZ6f0e6zW`oznUKFHV2XPm^)SZ~z8P0hkdRPKbsx{k@x+{Y{^gM&?Q9gxu^7-63!MX8L5LaCVdnokAEXg)ugTy#2AKKa@Wg;}5=lA%aV#%0iloxuxUE?inQ<f!Iwb-*J1&gf-dnF2Gx&be^lST*WwAH;J~07t4pbQh6Q5Ms=y&hq|(__dSR`R@HqpRoIJ`4z{AHBpsJgm__2#4jaqjhRRHCF6JYyW66UElx!ZeP={1%%R<woEU+I@g-GQ{4&y)jur12w%Brm&TiC^;)}~TRyn`01+A7zlJyo68d0(j^f^!p&N*0!!a2-r!iL6RgPp56S+I21ySqc5jluqg{VN(g?d+@#3Oxe3-$M?QrUy**C@i{}5l3z!5IGb{NN6B+98o!;+e}5X?A1^?k#8RmsG#ML@`n*Mse)9dOlqsZk_SgTIsnZuqLFq?he@lPZ^W${>rtj<y`@P|mlgf>hvNP1^dvnH?Okso&a&wb}mcIDhQg)otW0TN!c8vW^SyHAF@;}MnP8;$|Z8G)d@22chdi%?N&`XgzjsD+{yZPNal8C$|^E>T+b4p5^nKHZg^oxAnQcy%2jSwA~N6j|e$yTvjD;ux@k=bx86qW_fIpxcRUud=^FtczRmmYCRVcl(UuH=AhV`YP&Pgq$j?yeuI5Fd>GU-`1a1P^X=cUxSas7}M5bG)3Wru2WG)!NGWUyGe&HqhXKBV@A)(TD(%86_}EAalXm_v`JmO`}b{Tt)|GnVe0geU}LoZSsSWyDt##Kh{{SZdo6^3RmmNw5QC&@op*rSeQ)JvPA1~z9@hI4p(wFLygn6)-&D0^2?)q$~>+ZG(hozrlHXp8s5>I0U|JKU66*W1z(Qb&h5-}`__(SGMPT(mHkRt4V?>F{H%4M-aa9e!|K(QM|Fa|$CpN3TVi8#pN@7R3T@;OzR<K18b|}cg6g1Et*Qz*J~?6b#4FxCvJOgR!Z@#F7Nt=ICt8Ps>$+mNE*mZ%B9Q_j)?&M!6N<>=Nzpi&2@o6{7Y9Ya^)%Gm-dbO^3%02)v#}0j!LhJRnSnMVl8NkF1TySWZM3Xf>@w3;cN=LtQr%nVXBHNiS&T5>a>B~#m+tXW6EPqm7#6jbO4@R*nT1)h8KX+o9H0@o^ot-LGt0<qVK%Kwa-525)kH#@0#i=(iBPDsQ7E6K!?*qXOcUbc<Lm-ozn5{=**{EXBob8;)n_JvMYTwgh@YjZP1VumfkXmrKo#WpqcZcd%x0z;VG@DB-9FYySH<nNA~;vv>%y$51cb?K*L7Xj71E(`T`E-sXHOs2=_G>T4ZSZSbbDjW5=KVmYw(;xoynNi#1}fk%p756%uI;+$gLs5J6jCgpkdY}OcbKW*=l0DY~~p{up`E#GNg=7?-?H-1QLusF=%}M?=6IYp>ch<4W%VvVF#w^9vb+NN}<ksH+Vn-qVl~h;T&&|U4aPYM12HyZvlhpLDA(436(+qHVKIuS~0%v=qXItAR$EvN<1SW8%@bOA;oluyWx2J=Xx9uj&%~9e#UOWLV*E^lTVcIX$fdfxG7M8$QPeaY(5}#pAUEis7@)$rYu5+_h~j~_EPMHG1;zbhARXE6cz`h?RCRABa|#DjQyN@dW1gdoBtj&q>)C3-!c9(^eJEd)1T7$MW#Jj#%HJ8@36bSBb-ludyF5QgeGYRpIWH&_-P@U0RR92K#%~VKmZ&X4+w=4c{Cc$f+UmUJp=*>)JTxT2!nN)EJZaK$$*d~kQm?qjL--av;oTTtEQ6(K>##(m5l|a)cCSuSHF7AI2(!TI1f_JHzAXnVQ8(8WrN2^0Y={ncMAaHW!XH+8siYVTBpIxI4Ew$Tw<Zipe~cWn;Y$@i-0^#&v(!;_bQ0y)CC+*W{}(8!8?>jYN3x;O+KbEg-YNqrPY3vRF*l^HW|yEFyU}RhdXgPgc<7#oePDrgeALYr{Dl3{X$KHEx2G{TD^ZQXqtt5Qx&J@%;ez2B+67EP2h3Y>dh<UEH5RK&U9Ccehky!sH9czl0k7@glE*zP}1F!1JI{wwBeqkg?Ft8p`&8q?7SH0{>;`OQ%L@#GB)x{>tCdF!yCQ|NC+39Xkf2VxL3ck_#sU2e0U0Scf450pWu3yDxSWC$4C6U2Ah}P*$~J2-eT$h7~SOp!yE(Rly9A7KE$%b9M^OkSKoBg)ynQY!<WM%2QfN6zo?2+(MTK!hPHfA5&25tYTNdw2HTXQm-2SsOoDEjvsdT==D+#u6x9VwrGQ%F*C}Vlc_b#=W_8y-!V~d*8``F!(Il97wB^QX5Obu*I6szQ4v!%d!8vjLu1L{ecf#1p`+8^Do+~y3cwE>r!&I7OI>I<|?Ts6hF`z-H<&9Qt4Ctk|ge0IHx!_<`Y1nYUeu6=f9S(5&^+UD#p^&RzjKI+|jq+A}{>g)o<P5*#VgQme`9T3+P-m$eCWDklYNc57ZNob;l_7+sr<P_I2-$WqBc**g!Q-iA*gsVU-sxO`wFwUwl_0750ztgKY^*LA?i2bx+Si?^m^{Eb5N_|*JIyK^#OMG#g*0=>U?##%6g{iMN)%c1s3!}GO6lQn-&SW))Xu9nZ8yH!8m@==5S<OmI9$>xMg7D4jm4(YKF)JwtWPIyDIb8XQI(ik)1iLR61K?+9lL3n)cF^{s-k(+W1tOXFCKJgXo4}kUA`%NC5Lo+#x(H&SY3^$Vy*=`ujT4XOPCEG=((cYUZ}!9vq7IYS7MCIh&d3P&L@+h8;XM>w-$dqYi-9k<YIsq16Y7m354($K?ClbFgXrISWL1;cxBT?%(CyQegf^xPd+$z(p<xWOEsFB%l}6n?el74Rf^MC{h(NxaN@wh4QTWgEuxzh*8{VI^Cw<`!|R}lBo=R2v8Io_?xl5zWHLV3BP1$MFe5fL3!Ve$KKlkhtD*O6n)SNS*Q@{L(^^AJ-kzsmn7*$2hxkEwjUyZ$j*bA80w?ZQhgVaF6M4AL!FQ>_xH&@BDz`mJirAG=aJ(3Ly3`F=(wCu`as9ayNs9^f#u?Bc#qia!mwbs4bL=2AGoaZDU2*QbPvloTH7pnFmGG6HFN*;|;Q){O%8PXBhhYv;RHq9}@@iPoPy($DYkrX-Iiyj~gx^teUW`^B^s^UuvfEXPuHn~9tD$vjMBuwbS8N_o-D!Hp8VbZ#Z4K#u6mtQiK~*7uH|ZM7a(D+zj;=d%G;w?FR#Y^_qN~mIwihXh?N;$1cG(u`f3ZhXMp(e4xZxdH4b(ZW*NP>)CF@^@lY7KRUhDOP|4h3D=W!8j_j&Iu!+R{E%`*cveq)F;sln>qJw*f+z`9EXm=Vdb(Kk2i!e$$mEF0e~bU*-k1}P|wk@~r!CqZ49{DN^9(b#o8K;l4L1gZeY<1T!@_db#shkhFPHVcNg9)2`|h~g0LPO=KIE41L}X#zzQ<plX@U%~I}<1!dYK_bp)BZI*9jhSB0fo;04UJlppVetp#uyebzT)yugu!Ds2x4P*9!oG=;4QYIeFA-%)-#jZ*TDiCMQ$l|<iHJ~BK;B*)S5(=7>;)n|RCj8x7Jq21V|b<lXsFvNL$|X`|H<7co5(f?WfrF^z|f@Hmyl;0A$Z!N%*vJDc`0S3dEVTo0UBQ`3-P_jm|QL_KAG&&2u7}A3vI&eCihR*3klR35>X%uLI9FrGfe2dQd%WX9eN#u5#b;0Hf1F-aH>cLkTEo1;|e4wXo^g<7NSQ}1a|;5kyHR4<^v0s1c<MVy&DCSgx6Zd;eIaIe(kI?AuH#BEK|m5kS52k7WW_3eSju~PgdT84aN{UV>Bx}ANwOnQGvdh*(Quh`!SbmcrN7OOcrkUODWeeme`cZ$Y`ID`pf0_c(A>Ke92^Mk35Sq0wfTy7?b3R1A+u%#pV5UXa>Xn8ISMa>sCO}4TQl&OtWM}&m@3Rc)0sPu%$ZGnrNX*vdD!KzLFrum#I^ow0p`=5oCYMs%5nia4o%-DXY-76%2=JIjI^%M~DFi7NBXNVM>H2-<GgDv+*aT&fSkG12f+FyoQfeJtd68?S=3efPT2jmZ9dsnhYr_&;>`sJL_yH-|eaIwF86<;+ncno(F$fk`&JjM5mbqFl)Py+GsdOI;|!8{jKa+lQ;up9(%5yte7KO)RTF?OYfk|gR1XJ71?iB3M09v_gA+bBWmwxA4ojME-OJ_?yw>6=3`AmT70A!qUWI`fXe{XYNKcJ`WNmpT(;?u+7YUtK$jb;2YKJ-bTwDV>(@WaB^XPLwwy#9*O<V+E%aV7W)piE1x(&?8_W#NX7L&k;#kFa#WTRL!GLzb)QtO;NhK{n$8gO~%W&8L51Wtz7yb+x|EQ%Q+;9Zq!wNKk^L=FyS0?4N%xG2A=7Mw?U#Kj9>&Vl%S56UqgWt{$Igniz76;4_XMp=Ez6qns4dN%z8C4OoO2jPz_-f;9Oy^>JJEtl>z?t}+nyb0Q0ks~0CmFjP>l0Y#Ekp)dbduSXep};h>eI=Jx}L|U8?-|CZj@A7In`Ad$tfN^JXuW&m}di$gM=a4+xgyK6GoCc#ju&o8QL3Nnnu`3h6o1hOVe7e{~8pmA@;ZKs&${phopR7;~oz`DvhD{u@I`EFU2>StRi9inpu9;>d)hU0bVezRbNrZjTMu^nB1rU1BLfWIV0f&y@aEgv)=26mzogJM={-LQj4@wq@UB!R8|e;YItwcH+0)i=z0@QA@JPh$sQjG6SC3tLW?B-q;fQX9CreqQ%ymD0J{MYhpR^TxhARm7nC6a+;y~>LP3(E5lkhhL@&Fb{5`2A(ZGT16`JJ~INqTpm-bj8yM8=FrAstucW^B;0Wh8rf3JvL0B_eXSl3OfXUADw;PB(>%1AmT&)FP3Ny;HU6<n@&FX$ath9co7mHtNoa!aJUE+&DU&|Yv5_)2fVR1AU~v6F=#pHE(*WQ@w6{P{x_wuW%QZQmT@2<<N05|R$=KBBgc%?G+9Q(imYeDpsKCS10_T}XhNe@tVnLqm|@fLFf)LGS>$Dw;-KG2EOHuCy(QJx8GEc{E{j53|(n$k}B#l7vOOKE{^y9Ots^gtk}Ew(>?)vU35-VN(U+7e<G%C1BNtlxu<*PJ))yxE`an7`oE#OX))Jvx@hom4e{R#9V}qwZ{ZxV1ejuy$1`POMb4+x?VSA+ovt~{AD8$oaQ;6rJWh;pP+?(HmW=+i@f~i56v}>>wX;?&>i$HZX(0fq03F^Z!sIx=AV__@E2c46K+B`V{<d<&7&g1G~XMjILE6k{8cgou|JiQJE6Z7*oqK<3%Oti`ttBBomiE<Ew<Bou*SvBo^RccoUv9;#X9qpc6s5Sp-Ot(lbd)5xxM))efdL_outnh%0EwFI7p($;OR0^GGUIoCVeFHoDc<r*jVnVwg!o+F+i5nB?J%uXs<wyqVBNkW8DQ5@QM&viSjN0`NPx>m+PK+=co*BFIkgJ1~+HJw=2jhgBQq?(9|1e02OQK^7wi|en6vFKl4Adx_xkLVOwR}A3k(Rfu;m*xy2SMl4j3+XI{4#U1Ba(9B7xDkkY@Ja_5g80M^0XET*8Pq{=xc0=qs};p&K5RGcbM1P_nw1p~nO`FKY^sZB>gXEoJnf32lDAxaz<$3B&M34)@nvH)4l6fDPrFTV$u#MJ#8O8aOv4i%@OP3{BqtXa(78Po5^NF=4wVmgAbt8jQN%qYNyFnd{rQ5$4l@r7kvYQ_nL)m-4G!60nILBO$mnY%`KOqp{VVs1}lZdi;koNub62@7slH61!BDDd9N@}bL?G`)F<cf-Cb%0+vWYe|i!J~f@q@JOqO<oAj`+uA`2KO~0QMqLMf9-{%}N!_xpa9}uS{QO>M{WR^zS|zZ8!XF2%Bx?_7f<3~1NE)q7?LNCuVCk1*7#~Z`QMEJh^IYfqr6LGmx$ke)7lgf!@bR++aa}7Zb@J)5R14tZFi!pGiKifCEUA=YM?m<^M4cv4S8J`E3hCw^Egm$mVC<H-S<dkLeb8Gd!&OL$la&-6rfUemj2QySR3!5jJ;eq*I8WjghVY?%$LK7Kp#9fi@}f73&ba>F;e#)DFoYv`=4`Ir10m|t-1}SNEXaG%g5bt3uV-YTBVlN4Gd`pS|5uY~R*)z*a>gDDg9@&#WJ#sm^0;$F(l;-NHnRqu`76O`dz}T-*V<iBX(C0%AB4Ac)Y*?>&u`yvjXphZ5S^t6F?qBVLIx#q?Uoql_9u46x9w3rCoFo8qwprCm!kB@?BaRs0%$7kq0tz_)X2MEA6o0Sac=Q|f0Oer-4*u4O7=BjysDKsjX{~Rx%vCz03=YjPW_q%FCqyQV$#yf@rs~$&xDqZzIEHH{i#1alhPzdWGeXt9xRYdhZrWdBqBnwf{Tr-!jSw;y)x1XA;^p$`4e{#uJb?2C*CldiTZ=WUl<f>q5aIh9gy-?565$Y_#krV29vafO4jRc4t(6%fk6%_=zY*#NM(b-ExI{rf^F==D?{;R$nkeEG(~{HqSS=g!ib~+8A5H0En(I3TJI_o5z&H(dpB(@t*J7asdtk!5Ww>5-*?mA^wF{l;Cb!mu8L>}QPIO(uB5`HNzY2LAbh0O5R`=oGIPQlSgrpPSDd6^4V_~3S~`Rg_uU->5@VJPrH>o12FUIIC<Quyx>J);CLzD=6wDPePVbf67oT9}!JNb07OVj%eXKh#&XN%c-K0;^(Fie4sR{oA^e)^@@qQ_PwZk_^pdz3ZfhKtvT@@H4k%!D}80M0T&)w{aqF2SeK^zMFuN5{lSbEWA7Z2YS-Th^rRz0EJJrq)V*otwG4B_!WWC=vyu@3wb?jwWjmeb!O3XDZ(9`X1I&C`z$^U9f6-WO3pd|~eU{V~f73=<4p;<M8%Is$;g@{7g4;;BX;x~>?z_JIqefkj$4ge_!Fs`L`n!FzG;SKh9(mgt-f&$fl8nUibI(v_01G_xML&-`$kqh&_-h3lc5`s#I6{#W^1Jtj}4N1xF+HckS4qil|O9jKvS<QWg>2x*-8i!&fFeNgj@sOXcvc@f%0?Q(V2l+c?+-~i5ty{dhf%x0u&j*etJV~34om1!5~N9Y~0W>{gz3ODrSYv7m@dO#j8S7Y#B(JVR9l%Mpis_GEdX^_rENm4mo8FR=x4HYqP)RSH`L!EG%`rn!w^xQeW<aqbn^!O<^GV?l)s#+yJ;iNr3OirFC`ybW2!lFb5p`ANt%WFzqXE;i~(PCdW+G#<*PNtWbHoF<P*L#y-4Wi}iVlLIXN>)3oaGy`MqB|`flLZGB&(eb}i8M0`I#z-<NspCQZ6b8OI0SB5on|Egrgm{2eb9#yka8%k>8U=S(s{huWJ8+qd7vE%HXK#{%DI^_LN5Ic)CdF|SxBDOSUtN$kfa^NFtY;n3Bn>@TZV9nE9-oTJ;=_MZPKN}maehVTY!EB-&-VdDs<S>`vrmUlLaI^iFUIr5*F5NB;^nmTxKQylNAEd*!*Pd6<FW>8$GjvWE$oyzKhKFG%%ArEDc674pU_gXu>)fyy=`iIocH-^-ISaKU3K-5}GvzN-@d);sxc?G!ufPoT2U~w`YPq%E~H67;Z>{tZs!Sq1#x6v!*><Lf4Tp#<s~#^@d9>XP%z0QA%^h)lm0oI|8j-wbR)1Glk-vwMOL$Sn){7paw}J2o;3WO>zy9=YOU>J~0TjY)gCey_~2(&hmfIdNs8scVQyDC{8LE?K|?qLO<!B);}?XWD)$~OFU<+v@}xw;y^#QPD2oGgLx;(`8*$~*e|_+o>Qa$*FS;OL>D*DE-s=2rYXW>5m~taNZ@&($F+a;{lIzzzTPmMkPL;}gcE>^8Zuk#Z7C9nBg#-!AS>G!*RYb!Q2fH@lx3qEzQ<1#bF1kDt-uD9Bg;YLSM8S|woZD(W-1E>%d!Fyb|q*oHs>7Y727YZsRM_*Gk!i)qfe*{1`XN7%|S2fy`U5oA|>*l2Smu$8`UBh^$`G1W^k0o*g(!lIW9P}S^roU^sEU{Ki5%}%w?na*H?+Jc(BQHOq>TW=>p@+owg<#CKpXvmfWAQXqDyATK!mrYBk_!JI+?m=>}he>(ow$%0cCLy&z>`h+aLfd)qpt0Fz*z<NQ+sC<H+OUa`2@fzj?2a*JKXs`At*XHfmWFCiNsE4f@-@b5l12rMX!=E;1bLa%yd5&ut@zv1uw`d=jxb9qGCt<3h|eh-Ih!P9=AZ)JbSQZ8HF6hENVb`&5DXmZgiFhlAVTJkU}+CoJwA1SA-hGeyXdF+^2uPAiv(y({2XLl{FiYSw7{Sfd%!7}y^bc9(Z_`!{75@5lt&fo6%Jf5`gf2085Hjr~%?XXivq$*aI7X<v6V(xa3*ePTKL(=qOyU~ok`@DosUsdOF<|bputcZmm%r3Jz$tuqv7Tz5tjZv5{w=C<fnnS?g9`A7F{ClMlbzR_-bRhfVI4b(hxSRp`DgY0&@XMguPTxALI}G~*h&8|M3i)h7sqBUhtS*W1X-C1(B%~@wy(#;je87i1E##ALz#HS%_9m`eta&Vx$C!iP41tr38z;-$2>th7nvd}E@h+QUzjBSAK_>xC=WY>?h4!iO5QhQ9(!bciLa_r!Tqht<YXw?X8Clb&^Gw<yP)K0%_0qEgs$q*ZN1uKs(`)gjSCJq)^vnIo`}11vAy0Q4ui7J5cI2O%0wok=xf96R=g!I`Qh@P+@<QV0*N#S@S}WmDhRcsMQJ42ar}1?+UZ5kR-5wrY>JVA6>EXULC}3uv7qwidgR5^uOcxDTv+4$RM}f2avqSA+vyj$KYouxO2>>8|KXRMKJ0Ne8NMPEMP+IY@#t3c1D<p;*>BRbXx$q=OAkm-`VlzG0fk6wz^5>(WWA`VF>%3U1tU6%Rqs4#0Y6yDiY>JQ#J%@D@AUS#e5~+<s5)a^v;o!qq%Qf!+f$&bZ<l&)e{Vy|lL$0+OrK3@k*n*kIZ25#nG9i;XvJeo3mmwgN=8hqha>i2uT26AC-F)si6^?Epj*KDA?8q5M@z}im$DN-$B7p2zLiZrx;>{Cehqr16HPY|N_E=hpu|3ojA*@xiN~ZbqSQn`Zr&<5^fICJ!@9kmroD?aK*GtP{rI8W$qbmKQLGw$-#27XB3U}z)$^S>k*Ea+#HWG9G(4EN@KH11BK;R4nYp6!7m4na#*{D_!+<x!mJ1n)wTG^o~Auuo!)KpC;UdaJvcTswpolQq#xS{(3>z%_qAi_M+J_>@g4TU*C0EMw(?qCLpUl*Itw!%D3H$ClW-qH-Sa9KzJtnnmIQvZP_Mt^ao3N_$inu*w0SM<E-@t~O1`qk&i4C(5;q;F}{H`;2Qw6=<_#3*?<9G4GW0)>h3Z<uK*2Z@c#fYJDk;->+c6`|iVN0=F#Ko3Nfwu;k}N4IA}^9vIq-C00>t1$X29|t7g9Eg98@Mx!Eq+cK^Xzv0rA!lfkItz+hD<rs$0bgQ_2??pAz(8MRlzMEUNkvO=tXo@oAKrd8;tUGPc}3Ld=>&2RTYIfLA-YP2fTb<PB^zQVj01UH9+d~~1k3||Ayg~&?t&}@_|JYbti;e6`By(x0IHGU$xG4vyi1GdwZGbSWkP&Wd*EP7fEMKYRU1edenB+`I7#9p83uP2`<H^9L}$2ZU%E0)3<%IfCYH;AeEP2Dj2rXZL#QS0UHRa4{@squSgu$;v-(d!(G1rP)Hc*6ndAi!cXwAvN1!+NVgAFo-_;R)iDs27@Ej15s*Jj(y)RPt96C*md}fMc1A9rVQ4DRjK8b0>-P5CvU5=G0NYVn++>KXe3nE<`xp=x?CZ)j$`UvIdpc5%iQHc#h9ib4@F<Sg+^+MR>P;3&b#pruVUT!ium+$Ku^{R+?aZSk)H{3dkwwwj&i2)eUa*j>xUm{j#DQKrvTFvBZbhD1hroSSyp-HmGC7dY(DurR}&!Pcl1pQ%W#gTbeqU)z&Q%Oh=BHeK!QKVpr0}8jIGioAP`|RTszrcjE!-e0}&%N-LRET&@mvx^Y8*_(-XD}a6KAQ-)qCl?a0Js9x%khO5k9lJ*-@4>Cvgqjkld#tnC{He?LFbY4!;&sFk}07pto<7Uhl?Bo<u+!=V(yvm29v2fPoEYt0->$N{|D6xYhXM5R>!ii5~Z`tso+pyd?lhnuVDc#YW!WHYUllIZ7-m3K<b^9&=o{igKI6j^15ak&(^Qe%8csTPF71LCAt8e+0S)zOFX_r<Io?C0fmd;-Eu`+EF#9K5>EzNV3Xs?%JJoB81#%iszAmMim0hnLA??qtXhsPtn(vm3ld1GY0v8Q1|;Q=I^9r!A9sYg#e<fy97=^y22^IPlS}W@vS?Ro=P-@dhLRcKz9|!M@eS|j_pWalj_@GgFpnj%{~$+p{t*Uqf#8Og*%WKiK#wr_1*Pi}N~_Mto#%e<E9zngB(Nh#`&!Jp8ZO`3g9<SGH2Qp*-B(Z<X$GRR!T!Vt8f66(IEAM%If^aYVm;vshSVYRb}$f@l#B$Zir)`5WYSS02>Rn1k{Ii1a1$Wi$iiD*(UxT2gy3GF7uYYru9@GfFY`=u>^S)VXpr`Tm)THXN7o=wk#S>Sqil5nl_x>Vd+_V^x`!_yQo-~KPm|!qsKI){@feb}&xiSlpC`nm&;N9`JiCUTZY83yBs74URa3-Z9WEKx_uB9l{#GUlqAk-{*3i3ZewB^c`7yLcz`7J%lAJow``EbVv|HXNbk2F|+HEH_`mjRhzvL0K+H5xRVLi25Ln=`1*2<TBcok_8Y`%2MU@YEa{!Mtnz@dE5M(_k(s2pl&{?QAV^#%p)hqVQ{lK%;}hFB?B?q5Kae_TF<ePC(tMYtv@B*9~sccTmW@lM!AUR+JAr}zt-**x~Q8m7dMS&|msL>RY!?ofp@wl9&){yIdK=pUz22rwEkpD50bIOi287Non*J^yM|jIeUsbQXuhH=Nwi6po=ajTP7^s(z4_K+lX=0m6f@II=;wN_Es#A((6RSXcp%w+G=?SpU<o&oLg*sod#{*suNFRG6wE$%nRri`)-vSnI8%zu_lyh!pLjSpdRyk8q?BU|RrT$)J_NZe)pW46NFEgeV3(AjN%5nq!j8ig;vr$zaes@_Qui<~KkoiKOlnox^VGnIwdD3Kgyk9HJt=E4g{dl2bH~Ma4rc?djE-OF(_X+Mbo44x?it){^*v%(s5Jl~bb3HM?XsPlyhe{%`;YBlH-1t=ky1wHyV81BcJ0`Whwj3cn9QiL36DJT31Ig4yP&EAf|NIXhEnP3g^l2h4n5PCTdmTTS~nr8w*PXG};tRq-^Xf!%7x%s+ZocfVEK%UKE<bBwCTfr1|b%%1uF78t(*k!VWWG2qVIM9sM6keT(_q>0L9B#pH#u9c|j`kYtodjviT@EoPHI#`q(?iQ~S>rFRvEqpb6Yk>ncY#b}ru)d+K;G#R~zA8D_nsvmPw#9bMs*{x@NppkpH-QBT+si23KiZQUV)McrsB(Il1haWVFF1)uTsmRI8039f4yolpi957DUgSr0(Mk_kLMC`p+|cOb&l*-9pcPyPWo4opdkw@bi-)YwDsCk=_Q`Jvt*~#Q75HsKD<)?T!VbA(7Jlp<Op>hbm8?8fKp4C)$Z4(e=|k7<VKcP6SZJ+!8e-y<ufQd4YwtDBurmzk+`#)IO&t-Lm_`X!Yy{>CyPGJOZeoo)Ulh<hcP3@YORAtpD`NH^UzDB%)Ti=d@*IadNZJiZ6)37mNiy&;#;<FiG1z^J491f1&rn%|1ZpO$Y`u7qs*6MrLmvg4XX-WV7nD7rnQ^Z7S(YW%){eY`u!q?4PcrY4Q31J+%e}fpjy+15jtH%cSlB!d)`l|OwL4E8_^VOu5`dKCmf--F=6{AvZK+ZSx)>W0&pXKVnS?;_0(lbg1DFHHb8>ie8p(lS%Q*p!LO!un5*J#`=_vcC;*~~<*VWkdHzDm$=orI|Ck#4hWV)_(m-R*IWZ|@wZt0#$3k9HPqRPsAu4cDFiQ2vYZG{%pz=kK$OrE+Qa`d}%M+u_%<U+g2uBxS$pC&EW^@#htFdZ`Ele<uJ2a2}<c`_-T#CEE@dC#;PKO}Prz0z4MG7eVk;=VMfTlzCjK=Nl7poC+0BNbRKAgBDG#X$HGQueUCAyBL^?E~%jvR2?4za!4{i#f8<1{%)mLWmexTjqe#T^sX})qKZ}B_#*#nQ)YZSVS9tteVgjpx>YDk+^7}ii?Okd$Z-QNVOJJEy6zte)^iiS#gjSY2T6fTaiS0amoe>cSWY!&A|?ysA)<Q6~?@JBTe$HvFQCf;wx+BWfS`P=je;+?$UE~n(DVBh*+L^yF!uJ!t?rwZ|A*M%G?=a5@sFP(D|>}oKz`AT8DgTs`R8EvI-g#-*MVnWJ&)fKq&OGnGeBLKuxQ(A6S7Q^xT(jp}#gu^%up3Qd{YS-BZoLa8f%>FDd+RWUlYv0q!^2zj*fUWH|V-@nqV^Mu&GN57*(M?1K=(Ni=)-yoQR$V+`|HNZOy?oX__1RU&wxfvh;z-Hb-(G<;YZxO=^6)mWo1$ZnQ#H~DajWi!%=WHIg-<?P>78f4PcS-Fomd5Sv&dvd@9<)aNQ4>W7k5jpfG%V7(I+W;C{64*hf9Q1{HB!bfIm576Fc;(c^mTW)x)*yK07;<$P=Rct>%l5+m1fC=YpjZK+7F2B9VtJOcFyH_2^ay2n*D+i}*)1ar{a>w3t{mb(C2C;HpQ&uzg!$~zyR}q#9ixX6CGV>GCuEj7`t0$2a2#PcbS(;X>-4j;6rRv-^rFlMm^9n(R@K>iEoYuD#>KC-S&qc;#`w&;&pg<nRlgf<rTiQLP_WpNQBup2-kBW$!*i@~H!K?6Gm<r<Xn09|@kfUzGT|BVxL3^2_w)Yk5Bp(V0sY%#*Y+(k&`(}<O|xjUWyOE!g#$MFHPU^+!2gBu1mVSFxuQH68qeaSZ`5EHS=g_8uC>)n4G@K`V>)OdJv5JNDD-g=g2Vmzl@<?sH(Qm}+@lF)b=^lHlgw?f&Q2-H5Hl1m4DY+EO1>vbzW)zVfBs-;`=(!0?)#H>=dNzbiwaKL@>w9$)GqS)NJhuZvk+fjfm&a9rWfQ}&Y&|y6nLO=^`j`^@Epz+OqXB3VDHu|VM%I}aQEs(&BLvA%o)nOg2xZRs$4`Gd&_X&tB+)PS+y2T%>{tGaw0agjrF@X<$ge||E#f9`>~yglV3CkN6c!kv$A)c6`)UIv2<><zbzfF!eV;tu&wxkfm9T(A(tEk-5pKp+!=wWoaa;e#~sD9$>w9kQ$6yQcI}!xytEXhQiHZYCCDmW@YB86mlg3~JlNs>o+nNa2l8?+dn9PYo5_u@aNpAE|KgPZhPxonx<{mL%ciJk0UWn_Gd|x_fsUlE80i&I_afS*174hI*~ZDTO5T*Oq;W^Ki&|rjJ+g~td|H-TW5>1V<v(#5R-B&%qOU$Nn$~|>FZGP^!jJc?QV+r<73>b)NA>lG<K*GgS0oQNIl(@2Ey3$LSP4dcVO#{jfHi1*xNts~QT4s3E4whE_!5;CXI3Fc(kuYYI5UVQt9Ol^(KhlNfFE^xQT>ejw8N-j_kpS@M4fl+AVoY0Cyj-Ah9dnH;+=_1!$)Ym6n6wmE;uM4;ox^Fve@Y?FkHz0;j~o~SyzuMJud3Dg9q1|xE3~bfO!>9M#Y2Y&b}wJ%!!f(z##SRqCUWp?0CBdaOh~=8r@(W1zZ`EU>yCTx1SP+yh?GzzW9V*Py&UeFP`~=J(Zs<!v>!~3stp!!WgLIe#SVtkxZRcjRhJX3!lfE?t#EmApY{%^8iqNvvG&96r^D`-=NHxY96t|f-qmZV}a8n1$!M{EATsptHG?1oPh9<qVlpwlgMHmOE|Hzbvf!MY;eUB4;8YMJ_&FVI@yv3-~i6sXIeK)+Gji3clMf5fXK7_xDl)Dxj^c1d8T_I-d4W#usFHVcYWH02lhpgxG@R+mHqLw>{ztHXwXkMmxrMiaI8-V87yvkTZ)h@oRR^8G1v{~6HovqDUG-AZ%s{Q%P4umxW$-j^CEIg+e$>;+WoM}v)4b=hQ6PjK|UJvB~51(w*Eq&=4@;ucT?zvr}<m|cq^4a)T9@tYC>67yV`(cHGUMu_&{@eI8qK&om{i3&=RR{rPoY20wub9ZS<V?^ln5BY|1#A8?CZ}6{}dl9F}!h8a~?(GDK08gp)lnd<<Qy&^ZVpL58V+&h_WK0)W?@X=els>Gm}KM3d(U%uuq#>zKZzhAB!*XsB@l4<I+Fu*ZtWh|-&g{v>5>Sl`_xgbB=qd^61(MPdS-h|MIBtBwPt%No4%k3=-;#k7>5e---9pw0ndV{5l-h@A8m?#TPmN{jHPiOmOqELkVMLr{w0cNO3V9i=4_Z@sN%0As^4$>s=9A_!oZ`HVD~=RT->C4>PMviTui72&o^>+<K^sJ>6qC{z*d1`&8-lM?6@=}hZVoUO}cQOghbD$=>QBFId|Es7&>rEks1i2imt&D|OozCV+v49huFr5d>z$Ex=Rf9GB_zf}nIvJ)N4RAeFZWD`Mg1`_?jpdDQ5ES^Mgp0vjA@^99&%Esxn(NdrAI0&Cm-=i%H$qAPJ>(j^W)Hf*^s3_iWJYsgUYjC<c@&p@ScvGh`EXW97-RPTugLHcdZq=AD%&5<G$}ek*bod%%5DWd25iVn#2_ULrr4dddcr~%{$!_B-jy_#yDE%}X4J6MbH%O$fFsdmHNvZ6@Chs^L57%35F=m)g8H4!!Vn|%9mqn#IsI3W-bfV$E)CoyBk|qDTvHJK?#^7(s9<cl!GUep)k@|qGhxaOw`{47+&GWMC_b&JHYx>|z=~RZGu;3tOuxh79K5b(<*P#1XBe+^c0|l`*NSh0-+9RT4h(<_Qo;`lPs`0D)hG_*QixH3>2oE3c_!JT>pWV3e3+O0a${Rs<kfgT>`QDh?<s*DN;}l=m@!;EC1Z&<QjFou84n^9j-XH+saLVnZo!}KVDBBc&@h3qnZ?;^KaUI;@1tKe}sn2o;bNu1OBc<=L&Q#RIpd6h>?d+@*ak6xWr6t@!Fbx1l;0?wgN#g@##QPIhI@PTRwIc7c|E28E&F6Mz(0rumtjflb*KEfQe`g@6q*mPj3aV}<=%HuQw^U-fe9fTm#{DvEl1DB@#>3qfYlmttYYwY~e|S){Dq~C&8dc03RgYeKmI~IV25vfe*@|_rfsgtp5=H{0P{HP`)Y3nOu~h*RU}1|RN?<D!Co?oXu;vt#*9<6ah8WPd$*+2xVz6t$IiM${HO}`w+n0$YGCr>zH12|<v2*v*p&{f@!~5`2NuEd0KvK<s0$N^5+`_5RpIBV;_e#{*0WdQEaQ&HwM{Ok^?D`!g+({T<`^Bpr#XphW;JIRHofJ%`HqDJg{@Yvnn-U#Y{%5>tnYm6itE5!4-jOF)#=`j$p3C__Ld~4xBqmd8^L#{NptFF<=o+8_@8KK7+jgDHzVy(F>C-3jf(n`411-=L)*L#-aHp9S+cf}fCoq#e*&g5WLHl@;S>o;l2q6T?=E88ea8jB9kafhuI*lqG8)!kN{9^`5V~23KieL5^LZ!7K+`}WWLYU5nK*3Kv&g#c)TGxA`h&JxV^?#S=p|l@jPd!Gmh6WM*=A@H7I+h-UA)LCKp~fLppTHmiBYXx?$kD<@Y&1=lGxyi3cilheI`241E@HwpM%4Jnk6*ek<6)ez<s(F|g{9*$3|Z85;opTXqP5s&z0Lh-TW<Czu&dWzhU*}pt)wFkx|vZOTD16_e)t!GC`pcaU0Qo%#ZEFQM$$u9#iE}?55IXF!etAD*zBWlcs|tIGat0nw#vMgYH0Wpy`fEPAy{R6QL#l8VH@k%xEJkmePZ3Do^c>8n6FF+?j5tfR+I=crD&Ex%S1v4;SX0>_mP#gt|h1E$G0UQX1<UsK2jE0;xEcWyztV#RdJ%sXF_5F2T=OOM=LEG+bPnK==~TIaqcs<ppBvr60j&GiWO%33|_!{!326}+lE(%B1%;AgY)u|C4Y>jr~YqkM8;_-=pQ1a-Qn!vVj`>OSUbm=i(KU87D@T`#(mi`_03A(MUChfH>hyTLBjqN{+S~;Z4$J)8e7=Z+!mve-c5Q-v2Jj8;xiX8guuiO!7u`Y$Nf`+Vib#T(3C5T8#O+E;Klu|J-?}5H4rA6UQ+26qA|84G;W^6XJXvLe(C+?ebxAA-}1ki-sPvqbl-OhsVbA@XRC}<7bj9M{M~2Z^?RSt3enU+#<3N4gE~7v@&U81?=1^F>KKCGgCp>qCMNZ}lfA@Pek9uOb0ZOD@Lml3LUnCZ(*dnt2|{DA)?`MA<h;M=?maRov!w*~Bk6tObh57cX}*T|@uzSH0mas$1McFOFnH9Gd<KF?jS0J=(C`W3al96kfSR;0(j-u74t?jy7TZ@9q79TkKdG1d>XLCE0@$?0P=7?H$2ccr-1<Fy)l+30`y~r^9yHR``UwhKIE@C~2bk4s-=u*t{K=dw3KJ~L6N&1zC-}}#yUa#U^0y6&{KJW7*#sqdpdg8@VyHAHHn%8uPb+>CQ@)Db&h;EqA21(A=#UIa*4&v{<wJ5It=NpU?eH4*@aAi2^8Gkb-{K`EqR=wwT@lz7_K^74(8&d83`B7h`uZP^P@f5h4{lHt63!U;=;>+W*_QY$TNx;aggOFc14A8tXltZj07r3Zp1L|R9clv-6;uB{*qdWLkbM$5!PFwc?NDX%4erZUgfnCjT~{Jobq}2K@02s6Vdt1#hw798`B0Tx(V=ER<@TQ*z7>F3>!bI@ID%=1eNczMEUQb>NJQS2_SX$zm9LMw3=E0pF^e+uBWOAyUCwi+M7|MgUB90d_6}t+6OYS*_0g&CirC;4;APTG5UK?|Jc;si0d^CFYb`;nXve_4!6-(%HNpfH&9)0_`YE8D6hWkF1rIIReCWVtkJ;>#T6XdbKcnNE9f#@LubvqrI={);>2gHI!-RmxsD=o3zAz!O5-Ln6>>)p3JQgU@PZpLE4QpvO2vsuu8Xj$OIU&*aZ&MBt$?pA8*&7)CT0pIwm*~c8@(Uq4a#~-jb)iaiM2j_wFC5=bja8F+VwJgAlDO2Xc)}G+b``c;kg1(eI7I5ZI@m{y1<l>0RBu^4&^uS<K@A&b_vJx1XCP?o_t|h|e)J@7A6Z{<m~=A(aDZrz<10rccRuKaJEG@-CMoYdS2Fg6-N~6fgro|J2Ef1w)kU^TW**Hqb+c#=i0kPnpxhBCgl-n76`YX3k=L$pe@I{by_UL*uqe<3anWZw&p|m6jUNu#U#Iek;&4wUhY9-eg&(+)Scl#G|G23b9LYb5vcgXNia^;bD=j6hA@%TES56jKw##s}wW|MRH9nYRBu>=B0>X{P3$9iNN*QNx?LiFDwk{Uq4z!3g!ob#~%F&X37N1BdfkF#zQW8TzuxP{14c5}a4NZnvb0`q!Ajko$kBKLLQo)mLXB;Z;bP{E@{K@A%#$M4cCUQ3R29B9mtUKB=&>N$5_T?j^beHMK8GsqUiZ(V+-#F9J3jy+?xdZGT!5`CcJUR`CmZ+3~*kmm2C_%L51Zk!it>k>q$B^Hx8w0-+|H8)5uL>RxWCSqmpNLHxypl&g>>+<^bP~9)Py6snPa}M|oqe_zXl<}!5XvE#nb>7(_i1qk(VIF1@^=#9+za0(n1)~z6!Nc@As3>|1#&SByb`qqCVr@V3_YgN`+E4bjT@>pMy#+}GnlE}HVWKx$%*Ec_@RPSTPUcq!-T+%wegPRB_|Y%9ALerv|;~WLQNE1L65aLc9AUe*kDv_JZ?D(3o4BBuM4V`C)RkEPt*v_SJjdy)orI}9)`@y`eJT3HLcYe47L%yX_PaDzyRw!%T@<2jNWWjQ}M!ZARF+(q`XjN=~gujCQ`_<{#@KGw*DgXkH7|`2tx5*;$+Hk@5()eUW|R^RgsDJ42DJWg^bG3P3@itLAIC)##NC$vL`7Qd1&BVQ3vE~iw&tUuv|;_cN2u1Quy=%8%;|0=oMNW#zmM<kO@b*y2;^))HXZRxLXvblWvetU=p#h%`JoG4dlVHE}kL4&ltM^npc)Qr3(&@$1Fm`lPWvpNXD$n)dxFWwC^}R8A^uWWCmE0c`v(xGG>w#RQ!O0R~vRCLvO!AS)W~qY<!SMd@yBOfC?+Hk1IFyI|q!FAWj(955%en_QQ}XoV~~<jQK2Sy7_i55h*%Dxpx`ZGiM@G)Zf8weOa3N0A?77-ycB3q(KWdGhi=$NWqWUs7j=OO3*&beo+NUyl<<59s!ta0W!ZebB}hTM?s&D9VqVj(dcbeos(1{b>>+GK)~BX*R9z+_lblX_;gP$+t_r&L-8|Zdy2klncGm@WKx{<XGhm<ulW6*bYfxvPP5$K=0}r&S62c#{Wj<x)!j#1unztt#0w;;xr=X6Fc))+4-*9cut}D=sj{15C{K+P*^GSYj~`b-R1@UP*b7%BWf6+}rbFY{G1Y?$P(3j%DDhfl{}m&62{wHjLO4AtL(ws@m0t2Wan8X^n;Qd`W%opN91taZ<jPy*13~5UyP*wu3+#N=|49UsS(hM>)KMsLCRp-8^>oXChTE>;OU1hv|6qV54GqPeS#k#(q?)Q6L}oRghI`P_DqNJ%qAMg4w?TzRFo>W1$N@JfWYnDm(WGSA6EI=WLR(`)I_{ERZim=C=-{=FYih^t|Jkrc+C$Vb>YuywSN+rnANbe<@X_w-WZIo6xaEE_CPy&Yd^C`lNL}pl#uP&l4Cf1wirga_Kwmo{vZ9TFStHE9jcaH!QvBAA9R-AU8Tis`lGb-**YHO|IEA}>r`Ji2>z#GW<c*snua1;7Q9_~IDLVQlHE1P-J4~G!`g@#;vuFcCp7_&<SqMQoKJ6*gJ)Z?GoPm1rD-X_B*lk18!0_K|cexMhiTW;>ZFlQe%AAN?eI4(9KE)7{(z+=uG$W^fsM4>gUn)Vx8U#ore{rpN)r3M|Ce-msb3}X8ge?mQnu!IPFvQ%B9}C&6l^iWYzO+#5)X!of0U&3`$!w0`0Mj)*=L3bjCorbV`7{?k0~q~{E+6+Kt;aPHLp1qX^6fdpqa76P9|MvU@H&?Bmj_`*(HYBgh1MU=E%u!iwkN&IVuKSO4Crlz<jMbtS1&>*yJC#PM1_>G=ACOmsy<dO`#G1hMf9f^R-g8B)@~BX8O-4t#}X90dlFkqg|kiOIGh442MwF`(_(;0-v&0IIfJzEy}kYY$m7K-4q0XM4NsArREk;XD_$ASaU|RainGYvum^xOFj>MKP9^6e%7h(Kcnxfp9dvS?k>0)B96Y^5cF&2#VU706z%Pbl#zY<+yEK@{@;jXzEzBA~ZORh`OsfgmxlDqY!6q=^JSxryYXm)2fZ{73I|kr;<<wD}NiQt&Ol?6THuSnHV4Zm#ir7loS-wXSnz6#&67NbYbhm_pt9vHEq;lOr_LyHdf@Lrs1AS;#HhxCXfqF{R=}CwZHVdrNKYRA$HUp*CT#3JXQVoH#Jo}WhQAtlG$mA7EUoyKU5-zZvCSYCifTUz&JJr0kTU*I|3_|j6V>uW<@|A7^<ba4AEO=F~1xy^T`?BM`H$oHRRs5|~Hwg@UCT9FO?IN&dzRY}xE+;-;(<sLZ8GAhn;{RgC^iNEMP<LGYCA1JBk<4F<qH2Vr4yl2c<`-;>A*p+p@@V}7wGk$FhWpNNZ%HfYkehLWP=XhjXA*=ITX8sPAWy!C|5E&9zTcuPTDMiYbVWZR<TP662|tAE4jSgs!)o1qwGogn6ORtNz^>$9;7^j`cB+={;*Wre12{*xKqmlJQ!RDt4#T6QL!g^}@F7n>#}^z7xC<-DdBD;+Kz6wfT{}>T-&+xIWF(m*>dZQ992IkR+*AcINv9Jo$tYCwThL0j!%ukX)EF|sZHqLBXp2mf_za94^N-R<2%J?BnfAegP{P<7f@)E_sFg7js@>7Fb8{CG;r6&f>GJ{sk2<b}qlrZ_4LS#p(bqlWWCb^z)G=ZaEwZh5Eyu}<Et(+RJoBB1Ne>#Cf0_^j`7k?2-Q@!_+ZN*?+j`ZPk_Wly4A9e!oy99dpRvaa&mfIjDhz4H*WmXG>09zq;WxdGrKKW-L2LN1rF$oH58;^>L4{SUMY(~eEz5G9WFrfLlt2Sv`r7Xr<5;W5g1Ml-jydS|v3U~Fz`b#A@1nt(>kLRjm_5vzlN+&YsM!8bFze1R3y1_+hVr36yffsGK7oH(y38yy!9$dD!%!$?Uq4~SL&KD`mIKp?<6{3?#_AzhKfz&2EC1$&!(!^(T}6$HvQ^ZH>|L(V*F$I2$QShEARu4N-8g#m>VjFb<UEEjHeIffKg(;pE&0kBEJ#E>_lbXjYUS)^-O9Z?`JER4RLl3Vf#3Z+hfjp798}V32&6m)U)90lz=`eGlZ?_hoBv|nm9ysT2p3CbyhWdUpQ+~qFL_y1!l?i|^LRcD-7y{rFQ2X}jH3U9ptct}rU3Lz=N})$SO^DLfjfW18yqe^y;+9zWIgH0*KKy<QJN4^kKkZG?yqHZOVO1owdyx>=AxxEwsv*ONdL(uz!m0*rb!9^%Kx;BhBwDHdD4*&kEQ1u{ge(LwTdVUcacA>VteONsQ&#IKok=$YAi4X`>L%zq=#n#>4PdhRZJ9xD3Gq>M@M37Tn#got33LI`B^V;1}u=^z+q6ODob3osT!)QDFy5+)UprX=yS@s1lOXsU^ow3DJ`Q5TxLP|YAdSguzR-4obFi;Cx<b#((n8K;|8m<W@yytaiN1RUyVz^SROG4u9Ci)QcU}LQFZ0=-pQ7aH$w2Q2B9!-R_#1Y7UWA!vMu7ld=&GA3VhHB#NvqFW@dWobL&@H_H`3LJE7rp7-JwxmK^6+#_A8}H0Mwic@D$^tBAibUwa@`^c=Oh#^D_X46NQYov(7lWPxLIg?P2wZ_->q0&3HV%B?w_|6D>eRIPU4^Mu!~m|nQPH4{*wz{Nk=7;{%Cs;nr$dK519gvMqLd(AKNVxT6|4p!Ql5tw?zhwSj<Y2&RPn|2QD*3aIXCN%+pWdw;t!#4gGxO*Z9fR^}r^*L%cOQ08+K-<9hHmBe=Ks?%eZs{_E&M5@55U5^9J8>WUB5@kT$%u-o-)px7n#?bf4@!h9Xt@=)Mq5e3p*+`!iL~T`ca-9Yz2UN#@%t+bzQM*_-xHQKIRc05whMGt7f(~^uCEvnheP6!9Xc@0kK0GdCz$^Q2h9q95^B~a5i2PST8QiZnbNj)p(->{I>9QtD~C#Bd7qNJl;Ar{lfVKCTybq$c=eeTM>c<9d_%|yZ=2y^Mxhg5Tia<HZjRvI+|5qXZqemyxKJ15GO%zbnrhOrA>%y5gHYpH{mOhUMk0eOpUKUOy^V%Y22p(jwI9gx)8l~~TPKhx7gOr<g8l?c_<aJS-H+(_Eac)+rH@w-$a1njaH~m1k~budm_@=N%$)qXh-gyq+NDp_2^!xL`(%Yj2L*vxF1iexe(Yi;s?IX<M48++ZeBamzJMQTdBCxGaqOCBdB~m!85N#;S`guP`*>}1XV%KP7AOpwKT|~2D3_|M=f)^WY%B=NguDpzik*3w)*URzln3yP57#y>ILNsQ7L*C;k;^16GgYDbQCu^q0CY=3AcwhpuUo#WD}YY^OQnV4@Vp>j0&GNn?ayP)O0(<s%eo_%F)UhtiABJ5sYCK-I|dZy>-7zQA$BF)5GXF=cJP13oF>Ks0BLq6{)}n17?jq3=Ys*;Kq1n0tdJ9fwgN^3=Vc&C57hKmloA&ReoCMMc!qN_+WJU2I*Gk3APB~;OZc{6|JnQ?*{XpX_t}g%>lx7<;=P#;EL`>3_<mXZp6)leHrHWWd}y5zLg0qK?&C9#+xX%xZ0^;!+TG;(Qpl6KOl3#0su0U9j!V?Z&5WXjuV3L<h^RS@Z~VpB<z!Y~MeUw3V;q*>P?O5r>cU4STN_IAN0*`O=0Iw34-r!N7{w!F=s&7eD2Ceu9*D=+8GwZgzYkF7vYIA~Cs3n3A^F`a^hmurjI1g*IPe?i`#*s^>vF$BB9>(PS<BBHv6l|@7_cloy!-y%k;sQ%L*#*tyBi>|KY`^M?Z5pUl=8;wKdlJ6!L^#Y_3S?2z>B#0tEH#qB~=8%zu+Su0?;zQk==<)VdPZL^9MYfAVf}<|GikU<oTNhD%`+ZN<@A20OmLd_9b}uot&<oQl{6bTQ#uf<^i-DV;_neiN#}j&2YUNRbSJ$=(`$xKI!jZ8_-b21dDFYka`8w03x@<<6_C{YCuqiBMQ^3hRILg<<6ZCM6!+`jMYy14AcwpBzgQBiUh6!j`t=Q2FWKcQ_PCtF!+mY=f}>wR3U;ex!Y?bO=NPvOD>5=i`_L2+)uMHCpf<EZq;kB0P@>p8<|wIwXM&C&;t;88bZ|mkq2G$6VX2SqcAZiqT_Y&<Qvl@QUsb*7{qcxoYPT`MDUKKc6pKI+bGc#Y8*kQ!FKA{<m7l^7p?QR!A?ju>u<j@@AYu3!$d5XWa@t>MREq>0{YmyoRoOqQ9lbipM6JoI#3U&!JEaGPvuH<`9g^y+;jPuK{jEcn0VF8*@kG6mHGr3VlzA<x^`QhDSpzRVf|$CH)D*>bHyP}3&B+rr;>r?C+d2|Ku{~6_1KM$ZvT3*B!2y^-N@c4Yf?dpU*i({fSsF;^-1X-EHoXN+R>XM6n{w#Do^Z)<#x#MLH%!mL*59-icx8o+P4Y`f`DyW*Vq9TUz1po!8W6W$DJ~arlA?Z>uCujTFMp5W=sL%NhO5-K(;F^vqnGu7cSLW&}m=w_uQTtZTGPO1<Q|vPD*@1`7z`^7*ko^k$4alxT!LU1P1-Zbas{5Awsw%C*Y<FFzh@yvxIyfb59|{3&?p#B|iLp3I8P+D}bWA(Q2NLoj4ibCQq>J`{Wq6j76Q9hiTIp87xM({_XeV+$_VtzM%u5rN`=ao}f<uz{c7D;CN2I7o-3_c2nYqao$dv=^1*w0f}PM3}N;^nJxcbgIe{3t?FMu^3%<GARvnb=;yQSF^H@o-*F(3Z7mr{kzsfMHE~KbiHeaaWCb(;kd4FOi#)4<4;4q;+m8|Jg)|9CBPQgLS%zad%=_hlh(q`FUe?8TchMf8+}`A(nSEo4T@3{&^}>o{tc->gQ?GCm5f$*3#!4Z6&Ccf;i~h7nduH`BDhYBu3~Yw~VDJSI#wDlGi!Ho_&h*x);CtF)rq#GSMXU_5*dRPk#7y=2K;i%7g<N#);_G!X=`6}W?|Gw9EkZUXyo3l_e%qajQo__D5V{tgLZ!6P0xLyXFCs=6#?x~?G&t_SOm9D8_ryan-s^kd=%@#JaS(f0XZf@>EJ3~kf|e8J5_P!!?|Ls4CJ~QbB$Yny%afRG4yg8d0XASg0xc~Bj0WiDuD3_2iRKH=1`br@dPxpTPKp>;Iv3Us6E7oC;lTBgMEYIJ=pB|YaZgoTHjV}ZaE#w+Ah|Z#Fnx`&qLE~yVgl6x!G>F{5tsmQXoYncpskD?gwDhNmuqp=kdeHuTaGU{(;XsRhPG~Ym#vuTq5*At=Ui@we)=R9^n!Uv?z9uRK@=9X?|WgJ{+O>bd*(FKB#B}pdwyyb3jtV!e&A+|p}en)VOhXQd1(7pAlrqy?o!WQ%iMY<BqV){bK=4mSK(cR>m0T^1r)3w#q-#T)-+;mr#&iyLN$V*_Js%q#XTiFJO*jp7$WUUaHW5LuG#FE14v)Q{(CeL37(OHYza;g4n6r~sY=9N%JLV=);K{{+S^fQ8}isR&e`H$S(#JM)*NU29QRb?BTH<kQ!BWfKeEY)N8IlvFcdEzOOj~IQK1F!*^~S0|CL7L;$-gX!P%W1$Y4t9tk8{wAn`V|f1_KI(Rj5#N^L0;vf8tTY|ye|K}XbJjQ8gYHv7cmJa~a+(l|d<L{9R_rl$5m6;u(KTJhcr3l<}AOdZyV&|?YQb36~zF&|5eA#?0@hAIy0>Tt<E_c$mEaS_h*-)}HW5C6&ZU~=ERYCx;BvvY;-*t4v)Li_N<Xa=St??wGeJPQ&JbprVeiSRy`pdXzA&j%df1FBl!I1x>XWS}W+l?}OD5^9ToM2`LYXOGf0@eY}Xi6hFj&?Fx9MwrdBp9+k=SRQPgP%as8utuGMS~eTQm;~AQ>#UTsfTx<4m>A=|;lr{fC>?j3qv7wefpl1{z(^OsZ}gU+X_$tocsqLU5zxWcfe#kvH^H*Jdp&K*DQcc?*}+pgLD6BIZ#`P%5g8DBM?VY<4iXE(Wu;C(cG<Gfnk85(*OE5uSLx6?Sr&7QHl(FEW1uZsv#iDx{(bwCWTaJyjLujM$NQO<I(6=780qtilGdgL(UQ%VY??6Z6VsFuH4O!>td`_NL!ONK3JK%=WIh|~=JXXLm1CibkbAaFKt6k!#f~<yDQexF7_qA1!B41TxUGqb*ynf2)TXGDAPqs5bIZt9*hAq3eFB!D)z&>aJ{;>O*T#DM%e@#YTB|*v?qUtFZv}YX0wb*5@KB5CM;D_HxQQ715I19DFHq$|92)H__{k$4W~2&YT)?=gF^#m&nKQk5E8U!URmFCjNS2Oe%EgY}T*z?R0A)TpY7cl8N;2wYvTpM;<ba<7<%m(0UCA?x3Af_|*t_r$$eupVMkPj8^yQLch|*+oHJ!uSXUpyrms4MTY)^Kl&#;!zr9XiD+8sOxi#(s@y5`nzempkM9&5PQtsHHhqIc)*omRTN=Gl^WMf~;K=A#l1zDBx@A}>+VAaAa9mxBfeV$wo_1tpyDmLL4koFP0SqZx>2Ku#Q)&S%0ym+OqnMsHJZOs-}ys3^35{r|IITQBy!y$0ZlFPw-0`rD&)M?zIg<m$4aBp_3Wywemv^J(1ujbxL!p2^3uFC2}-2l<v0!Df7!e0yTdhn$QC0;hER_%p?9O-P!xGyuVg5SwiL-1j1-|09OKLLYnIOg8;dNoWMOffA`sW%W!i$pYXCE)Zg{kz5>;m21~4O6mVCW6+vza?oN)J@#xr1s4}^M^xRGpz02@!ehJwtn;4CVn@iSSjo7W+Eo(JDx-EziPx@()JY^{6bW&W)KGb!8?PR|5b!NP;Mf?Gn_T2GEBt+{mMwZ^`3f_`geFozd$_?2XczimYooB7DDRs{TYyxFGBc#pW`H%m$nB<77l+tfhXY@aHGEl(IL3yf1Ld+6G)z)LJdd$gQOt3;_>&lW4xYZsM06FO=Lt>cTm7nCZh%FOOT`yli6Z1@S3w(F>>wDo)9GQbf@iNl<uWcmd;);8cv=9^B#+3y9Pso2EVD$fm<+vdOp6aQ+_DTB?K2H@u&<u^Khn0zavmMV;?9SlBc|Gy`RHS!aAZ*TC>fNu8~qpo;OV}DN=(tp#s-+EhEelhsr(CdO%$a$6H5~<|Gsb>IMvyE9*&HC+uZ@`U}jJR+BX+3cG{49VUwCL7}vyJ67RV>yu00$-DB1O#c*s)i=qQ;X(obt+!!y9hAMObcR=Trh9qc(f$b}~^}*Zxq=JmPsffcY0hjZHjH!aAy@$-5$$Z&3y6&n{IV+SC1Wg&1AXM&(j_D<|Uy5YhN}x;8dQBVv{UmIi-}usXm`wNmt_%E&vs1YgBoJ1e$Nsq0ke%LGlL|={-x3xf&4*~1V$Z`QQ$hVL5SI1AM{tVj2p<ltaTsrHg4&s685))Z^4UmKsxbJa8x7$^I~9}25Bt&e>aVu2^$iiuH>{68jz&(O-;%Ma=n{QLNlu99aIJy%;E;&mqfbbW5^YJ&rr98%9V0{O|E^pn=yc~;CnGOh?y#R+2deACP<|z=$!v+kPxHU_1RpthluDgfixz2e2FLLUt>7thz)Jy3aDdEZ^%n;sbl{yM*$ZPYNS*?HWk=bm%;oOFCE@MCcxVl8940-*v|E~CWP9yf+%c3bz)a<Jd9gFYS&7Rz3Sg3e%z5yrP5_9(a`?@s@0wJB;}qqbTA3}?c%G$#N2T9A8Yhm#G5eT2l1UaNz>%?zEl<`>Wb03IWRJbp(^zdxpJYGK;C;2UF4hnov13sy$B!o~RlJ7h*$5@pqB#!*T~sQp?!?qRR<v%#57{IQ))PrXNbZler%_8!w2j~&(M}q|qhLu)9G{RG^0o5ozwTHZB3672`n+>fC^~6;PK_mxQzMv#v2?40@jHKdBmW6yy7#Hnxh(R;*bzV_dUzWA>14n=;)g^vdyUrwqVeam#*tv}Kv_`)<HIMxcv_2_592J!SA2K@^lTAanjD*#&*?iwqRg+lA+xPe2D?eNQr0dJ{d=kWEvDLd?*zoLd*Ck(u@QB$*H!c6*t2`VTX5`)4c)fKs;mM_SDUEKUJ%Y+w+)vo7Z<r=EA3XAy=W-dpznJT^67~v*X3jwz=LLlb)A14(B)3IAO){ZxfwpLTT0(ibB83Mg35P9N4N?U?!OEC+#bNIs1P>!==>spPbwfLpHS->co<Scr)-es8&xg^i3~u<8_U~4a~Ro5sTO>zT>2A!6=s5fcRyjYH!-|w?&oECk?m7ow_``a4Y~0d(D_o<zvav>>E%xGv*y{64lr=WqiI0rygA=AP!@sCr3)IQB2Ph7<v%!;J~6e5{R9gpSrUp56g<I45+oZ-lYu5i3Z`3deQ-9oKebFDYiXCpZg!SoPK1`?Gb8zevSXA>Issefti-0A;YQ+wzOGuCv3%k&EC$VNlHI-FEJJe}odq70=;`mWNe)2N&ZRy;2v|;f_X)Bd!RmRYkHWg_S)a*ypH>m|_a<p)!h~w^5qcAGLPF~`kRw>rX3RSNgGMOSp54L6eIe5b?S<sliUb>WqUydGD)1`e{ks-KXq<WVCO}JEB3&?+;a*=cZ{4N$Q?jX%hrg~Ec5VO}{2}1e051d;pavO}FU=S0icBw@|L#<!6<VQ!!MVy8!fn`+9}E&~aF`D|>9r>qT-`DOYH)g*qy!aIuei2!fY=3D8K)4TupzRcMt1;zz2N%*fJtY>*Wt09b;2Pg6mQ{W;Wms`7CUw7@^cEqvO_?E-9P!D9hojT`El59Yx#V>A(bFSkG|qdF67v3wB(z|U8RTomitD3Se$X^B|Sa_>jT`lb`b{KDvv6&L8u7KPhfAJaq%82%fV2S%KZ{$9cs!PZ$NViu^W^}qZQP|JZ9xF%_N<p%;pPq7(Ix+1x_Oci`p<+LCI+8M1$Ud(Xq$#;#$ZED-R)-CnF`0Wp<FH&RxWWrR`W|Dcu{FUIE@mYWj9xPDyXXHl);_Z9;@}&rHtb5nAqJ$wm!s=YxzlrK(h2NGo!rWx_0#0*&g{{(le%{q4xRp^785s&>X}-ufFeWq5O%d8GGvfUC{0N!^v7GGRGvqw!6Ti)chh<Iw4jVz*fY@%ZQq#f$CmOY>ckiSRmtnjKdI9GsN}*ZC(btN3$pJaXkEx|W#G0uj!*<CpNy9T<@}L8bo&UJHEcz0bzpl=);u8TgcGrlh}ini4v@w2K5bUwA8DHeRG#_WSwoib-HS8Tf9+cK<Uu1gKN=ZFiCAr8TvfJgB5zT07i|M*;?)7qunEB2pmiQC0+zP~+{u;p3QXR8pL6=sr~V8EM?^OchtgrrV3L@d@wy)SJ~WzHkI*In#{DlPMAym}E_58^Jl%ovL!`Y7ZQo#4LYyiQ?BP08oDai6!`4Ztda3eyi-GYfw9KXr>w6f5#a@*`FkS*C;Db7{i6jj2)yqA1T@R*ndF7y|6AO)d2lqykA&b7y=#?Qm1FN6B*+f8>QjXuUp{&=nMyfb*I@FRF6W-c0|r;<IKtN-DhpZEN<g6hUU{JyL`cN0B^fqBL-`hRQ|j~-VT&6S-6`@ORg5?6DA@KjK#Jow0)X@KR9jXGXbDZ=AJq3(B)$xsc&o@aZjURWR!yj_-y!v@uI8x?O&L=J;YlrI>7N>q4%&TW2maA(Csve-BrJ#F3HL3YX7G-E6YuY)w?k1`UKCt7@2tqQh^W>Zk}Ys19G8sEriN_v3%J|_2v@>oD6dE0=!M58}m2@1c-OoE!<Dx1|Eoxu}-9oPNK<{Y*F!1QO%Cp-|-OV<lfrF#gs{)M{PHF-Q(NQRqWA2e>i{*VT)XQ;)@(X)7{Kzh#mZLA#|S+*S<<Xaff7BUeaD0T$r=!KjxOfSp^0Z+~tq1mWurcis0TKVh7Yq1Nz`dDL?Rvh}$gBQLBg>@SLgZlEq1T%?$HsKViQ`4fcfIxH)3ftH`@nC77vO*apJvrIo!i@_VyU#>kwBY#vQ$2z>%_0+|994|Z)*I-AZHayy&#Sc^tw0y=C{fdfME6XS8cejGKFQyL|+GjRE06sL`;vEklLBnchfpEIDO&z{Vtmt4|yNiX|s@=TIpUM6w8CzL+B(zE*wBjI>Rf4!=2aiNfuRYiIIO5IYiR<nAgrn_xgJx*$)m6fEbf3K+e{+6Qj?WC4gO2#TmNv-ryL^`eVtG8}zMx|3$kFxqn)##MkNHwQh>yo+<Q7GK1sd1hqk{D}*?!6QaaTLl=G8K;#-!&{m*WzNgce79$#Bf6<75(1iAez!SS+~Y|D=vH#o4H2mrjuCXuzQ&|O-?d}SE8`dfEY3><l)h-NAw-B!+yt#f&~bQ0ufDXJE?<pPuV!D?2r3A7RM>p>v0Jp4oIIS2JVIcfB^xG=IhWPlQ)}tde5nvKJlEadlLTWlj~Y(>RArPO7neGu&Ehn&Z+DVPG4E+^Kd@ee2>S|ria$($>{#KUHdD{&3~Rp+t2H{=KFWF{$z#X5}nR;dVU5bK{A~(9arhAcGh__w=;pW+{@9B_u?>IFevOKU=?H`ipE>rlZ=jaJC=1p!2}n}Ks=iL8*qTW?CJF@*%ku7eRftGMNSmaM5Zdqk__E2$y8J{<#70VP+$thfyi}{b}5kz>_UnKgM^MkQnCP@@m+*c?tvIRzT~+iR!X|WJx-4>f&fR#B@v%|I0`MlA04o7h5{*5=2P)1I6mCW77c=#Pjh@Cl#s>|44r_>8m4cC)-J6=b`x%c61*R%hp5mpWuIfMz8eR#rQ&>+535RX+W#+G`gF>tLp+r+LXj?&0%bPz$A-=xD1E3C)SRd&mvSjB?~}f!zK|y_q=7&guQNaynr4wKw%U4ac|1$H81n!F+-ZYlfc7MIlgH#ynQBH?L>U&d1PdLKjUFD^$F$*n9;WBSffs`;EGjCTbm3-M#?pNs)?>*8`oN0BE$)Sk)KlYlWWb7@l&t7<s-iU7PUP32aaPh5uZKaM@uZIieR_km$(Yz(X%mW6T0FR*iU-n#2NCk+@tij9aYeyuasD0uT0H2A2Yul|`)boNsnYCfM)GDSVIuvhGq*cZ8_yxN5CMl93`T&9%C#O+*z~RKS=*#4eb21R4Vf%eE)$oZYDGh#W&$}N#5&S^`dh=nZiyBTi=}zAV9?j-{3@^J^LitOHb7)k_r5N+IPlA~$I;A^*X{+vp6Hh$?+C+E7t<q)b!A^^oL^P<rc++{EhF#qqXgy3h^3rA`J|>#UZrVD*d2N`ab(CKabGSFQbkg>=)Mr$>BZP6D9K)knzJ9nEX6v-GKH6n4D(&&vuX;zsy!hdeA15<R{EY4fBuy9jV#!D6i$fqnKh%F6`lQ*LM3RVYCo+wSEb+YAg*fkpK>9GT}whp2uop2-DyjP@Cd&!)sin9wsG=1)=|DY#9#m}AiH#qQhKaVLhBA?g)_>@KGjoJG}4z<l<=Ze#1G#gR#oirrIRo~B0JtxZ!%WsroQbzY?Q92tllJ^%Ib5H5l@y6H3MUB4vh<hl~AQ}5ubsinKYVKEtUp5U`OcHk2FHrL(i+pIGFN3L_pZKEKGr*P^!w0u<?XYq+I=hT3O%rTgVtor?qKiNl{ew6sAC-H`OT1*!&fDWFpcbZ_dqedS(#wvDD~baazYFh@TTwQqxxIE$ye8N(hOrlf#l8S>R^Fm<VE;0<35l(C!*o4H|$z5y|O*9kGnC3&UKw+Qr^^hX;*TPaQbcf02j9JE`vEF`W*sBZ*@L0bUY*{5V30vQkUEYqj{%Sj4!1Aj<e(C508bUu;eaAUAV6nas@^M|L?lQDfG4OpI~iDwS_>O_*>a4fIj_%XESPat=)pc_$$U6V2B_PxR%8zWRlw1*jMxVXv`wF^MPU2{b=9bK&M(9anZk8xBX6ixkor9ZjZ1L_a!fzW35>LYzoPCX>VMG)Kh+&d^r~Zmx^#L&5@u1CSfa$l(9Dr<vsk6sj2z=;CaAJ{Lzre>6PjVO$sIBI0^99kDTiKAQGeF31z{dG`a#xUEBSC(cy8|CvNzX6(}YaE!HzG)~Iz^C8JevREv&DeYZ>`ja5}8d`^IcnM=cU@BQ6%yhW}Bpz3#JAE*cG<`A>MzS8r5<zee9m2gli602Uh2N)UDQT|M(66CgL%pAmkMlndvV;vj(*MN=b3Y#qo(Z3;=_DA}Koy!Rm5K)=c`7u8gxxzp;-u&jkLPiqi2g*hC*nq+4+a1LC_MrC^aWWelPcRt_{~{MPl$uZbKSjGoUT<Vdvn!K;^|pYW@RR2rBYikYoQ4vJ-OVFyx0K}2D%>5%v?!kB7z-GjmyR3@vtXS9YvQnGW>h)T{!u4uMg|O=WBy)FsyN|X19s1D(}aQEivF?a6(<Vn@R<(H^JPrX0$E|;xe7r)p+y%nr7=+nvc7ti@tQZ>2W7Ri?5qwCsGM9Nrn3cXc{C6iphh5Vgj{S;VwLi_bDs%hYnO`-qp0%9RdQ#ND@ak+(uoDF$on`29}Q}KgXed_%{SvqQ)#Q8uc&JskI23&4%5(>kz@{#Yt;%ioU_tb;jdH-4QSvgWKZpXc4EA`8X@1SuR3{F6FMZ?-ST^?T+SI8C=|(l>x}6b2q%%gn0I~SlNBa<aKUWB3Ka3w1X4bY+9%SX&rpw=7Kw{d~FknL`{)lY1eh#wrDVBA@S+D+|+z|huX#kiDs2>LyRFeSzxRe3xV(4(8S~H=#HSF$=Cu#cf=SvAJ$GP9IK_lj>}-FQ2JKm^krEQTzy4335hnY3yaRCnOyH)nhpz#ii&pchK}Cg4w%3$cR{K{tVp@c8jZdtd~wacV1)aTab4GSg(yr-#yd^g=Dy8iXKC-y*iD>SBsbG|MT7BPL$`vv8cQL;0fdSQ5+X=UIG`&~Di9^%sChomW~S&rb7RnlHb;56QZWje?D@1?R23BStWB$H^px+@rd{sp8AN?3v!~PYD}O0xy|h;cNt!9@hzE%V4qk6;ND@gxNlNRj?x3q%h!c(8{2{fNY^`M(9<4QMD|KdQtw~VSk5X1VK#+*&_iNDrX1MDdqWR75)nMzO!I6@po8<J+zDU1{@K%pZx9t#`y*uP9w(v;=-nqHo6y5aTA`H9iK>-wrc0(peFoxj^^XJ`<<QzWIr=o%%gf)z4572@OCYXStvqov(DSrBOx{0UDf4uQj`lL~{m0}=<@&{geHZR0H0GoxSh3YCDYFzkKr{vz{{0+p^&cmiei1;0!UL9g`B_Cu}EzinQ)j#|{gjY7kkFP#`WXjh1oK*dX89}Lv(qAc+wX!LXQbNYsQ+~BE+Q^hv6~#)}=o|oCv<``gkDvmiSf~`(xh)z12mt5+voHV{8j=U(;b=G*i)2Y2YJNn*h?0s=g{YBAK$b!x422wV1`-4ez`(#@AV2^%TmVSskgxD6QkN+-k=4MKo_7#TSqQ)!3-C+J1x>Un+l-@aBp#;>LW-OrFe>bOuN|inc$|_>5sc5I2z*732G7ZyB`_#}tYd|djLcq3E8HmXS1Pp)=r_RBx>lT4v_aVpiEOoX-K?@!#zdbZJNzoi3Il9ddwU2JJO86$CZ^#nRaDkXJ^MGG4kuDY=(4IFirEzI+;#iheFV#LUA5Rz)TmZC09aG+Y9jSbk<*3DG^LO$3nv5-VSuMf15LzOZC<=uM7;On<x#PrVx@u^m51c1k2P?NH_ZM9B#9Tq;NNn7&_^3IJQXDSL8N&(G~@p?v|A0Rg5tVcLnHKuYe;AqY}|2PL!a#^UW7}iEr+=g`i*{wND1__-)ub$BM3Hel95(gYi5O?9Bw<V<-@O;!6n8?fqZ*r41Oe;!%s1PUm~5lp})qG4sCckz3~={Al7@6^9<gcS+0sox>*=P@%k1yd8dhr*`VZR$H}E%`K~wpGD@X*(G21f(nYsqFE_Y)j9{tF>Xe;3(Hr77VU5fGctU&Uk|*d~EfJCq(?CwyC`EVNXQ7|xe4-wSl9ZT{(~D+}ROebvlO<!5miKy5Kg0YIPtt{IzO(H1&mZc+Dd_KRL-IQKGt78+36HRtDas7&9!QsO)t!^$Nlxvb<E!2<PuPwDOX}i8I6L}>(5Ngf+DO)F6N@gg4=)9LsSzA;*jFOX27!!hLC=4Gk0N!+ES2mC?eIfg`&cWC<)K9q_~}Wntg0cIx%HR2GGlT47FuiSNDyHfXX3#RKg9u_RlXM31*9_#1&{vMK^IG&U>n(SOO_H!;lapm%qFk7($)n)1w#mCU}Ep8-WZ?@99gWh3{!vD=5vb3QD|b{3awHE5g+)w-$mO5hc#6x)e_H50z}<gcVrgdE{!#vuHZyb=Ha^}zBQK>2|p)M^Js6--1GU?O_r)TRB{Ks5&>GIoS563(NhQetusnH5XiDFX=*XmLze$U-Lr8dUCav9W!R{GV%tuGL!%F2dEi~WopGeu2>!|!0`$rk_21RgB=C<s;fyx(*DAm%O!`224Wo%_L66)5%t!Gv-Gs@^Kj~>|ggAZvz;NeETm{+@ru1n?!@Lqhj|F29QJA1A#KWii7j3R`vyndfj+=*QdI?R`k%Mm4N!tusYeL`BtoBCUN+&RAdrk%;(zmZ$`XN~uKk*c^!Pr2+_6%Z1c=_;)7&)<rpfZN_#q<x~u?wHl!XA+Rz!XV^k+6IuNk}s@r&J|^d{p})?W$NS(<&)%P*?6-9l&Vy<a02bl|GYCjP{c^bD&6V=?P9%dxFxO=M<qvfL;a8<as-wscNbMpjVR}5=0nu7~hF8_0ID~>`RU|xj}PldK`*9u}_^Od0e=#Ep^hL&@n@f8%}-GDF*QBglkMK9e?buxMbI*K&{GZjQklNDtXdKA4x0_nqRKRWJ9-__~l3!b4V6yR5cwHYi|4(+z>4qIkrvA|6Yx-P1_U~d~r!t??fmvbV9E~T*H0HS`nb6nSTG=P2|sp^eBYJw|vc3<<x!jHT9bsNT_pc!&WORcTl75(3mFzmGp==HX=Z9cTWGBy-*|c#9hw{i?LaOJ16fH5d6O=3<q3lt2#rsz?-OGD*_useV&#pij|cBROBFiLRE#7WcD;rOZt#vYGh%*)B3q4upvibL2X%CZp^wPB#qc1@|@dtU7H0!cOq4;zX?_m0~klT<EW{_k#e}!NFL;BLetSw&+<WmakIM;Wc*~(03#gwiAfPxOB+u(!adkSNV)UK0q6oiIONzl4A4VnY*^XuNvgdTWn^gmC)LfGSAd7c=%TgJLesaoXc5<-Ht$B$`KS!BEnIFlX~Y!JIUUFf;H4S5-;DCj54F#R91N6s5XnpAa*h_f{lj{2+^DpK4+Skdv_u}WA^cWsQrLF!IU;$$gyIB)tB1N>__aweH3tK9Z}d;;&5_?icLhpxu{8-!R<U_<>(HtoY=UPB9FU>CVcEPz3BetlrGzE4nMV|=!|Jp?<5f2)0~`O6@l|K;3=kemWTVzEwmH{59pWv#b&)s9it*QPjQ~@Z5!X8PN9><iD97arBS~O)O2wMBDqv;nL{VT{&;y#-j*A2A!ezn=rd(X|pf*C;m9qJ_-fg4>7Nlt$v1<9%_he;SGH0Ni;t3dtx(~E|1|W!rP_-38n~;ZoM!8@02Pk(Sw*c2pIXoPn+z8w~C%zd;>&m)zISoBJykXw#)I$}VU{7BYM{D31T(m4A@UFdg>FETjYbNkx;iQiDb;yGf1^V-7+x&Qt(6(78w!%vIy9nQV{lu3L*l?I%RCX`Ds0aYUd)1Sr$U1Czb?ECI#8fDMql?Vs-~s(!8aQ$mhQiXCVN5asXpDZJFO7N3OtDKl7-GFhRM^f_*!M3Bzt(>Ly8R&>+`hUX9{`%B)><mSZB!8y#|`CWGt+Dstxet(Le)bj7S~V@@e>4wo~G@^4(NbZ3Ci#K#TBboydDmJMePR_s&fe5(;{OI0xWgV%1uxve>3)Q`Jnj~WCOm`fpfqx$?UZ<(O`A#;XrZQo$VsKQRvscHZ9R_0J_DlXa>&<<t}K~t<Q@$;)Lw<SLlEBJgRk9!QE2cwc-St+Ow?KM)>|h=q$o9pibSw3|-`htmF$6HGu+?mas9upt8E8cFqdQp&&>_cwOXM31p~^K#CSW?iX1Q+euIlO_2MG25FP%B^QZ)yISdQ%(KNdQZ89-2uj%cRw(5+G}8JcGr%DVg+;YHlOr+t+P42CmB$WA-Fsastb5g+l{!B@0SH^N|BF!@U^#I@xw%@(jxnP<?9loaVmuL{INk+Ff4&^r`(e>7uLjPc0mcqX`^WVjg+K*c_=LilNk&UK*a(ImAjlOtB~Pjk>!nt6!ObWVp~oyUus1GIvj@(n3*c6Xt`Yx7TY{>_06FF#frGP?pkhxVYv&b#co!E>b2emZF8SNn(n2jQ&zQT@07lAF7>G+43T4MTo)5riV^`y}pB&(xONHy_z}um7kWu}m&kyoJP|1Q|LA+3^URrqyAer{&&CkFimI5nxapys_!FL(P1#<^q0i|POkEq>2yRYJ6;jmyrQmaKBw<il;7XkAtfsY|PR>@CT?gfe8ctS+&AD*lzm<*j>mfGSe`Kym+%coM=@C<n;yAqoWfZ{4#h7zq1?iD}20fRPnSAjbT85xOt_fN>wczGskI?32|*hx<tsI^KjdOtTv>KZ}S<fIAytEsT{rM??!e)B_KsM9v9mG*nKwC3guDG>V}v^@_3#T>oxAP+IQ_Ul#f;+?}xtwSo|*-o{`C?pi`#5}F8Rall0p<nfYB<_0-r<FO(FQX8lg0MZc@7Fne;ko2%Md)M(yyro>G_eMH{xSbbpuGRAy`e3?V?IPn5iTTqeOs=^Nd^>?u81)%E{Y4`{?~lEAZ1}PO>EsZaAug@hI!oYsO>YM8*UXf6I5-h6l{LD*;6(#Q@3e$<S|W5zE^lT&ioT23{Neuo_kI{G-2$AVC_8v_6I6BT<JoyAEx|&i?J8?@Jj2dAT4u7En*L4o!-gxA%ka>=#sY%G%*<<XKrmu0MvCnsRd`5nn)<LGNBTuwMO{t8w#vSvnnh3%)>Nr55dWpLGm#>%?ZrXEqBFX{#gM|S@`qTqHwMXknqM%H-w*C4Ul<VZr9+{rWk5Is>1FGa%?{j>#rcJXg~f0`J<p3dq{9ngcz!w_m&*y=`@>1P1p<ooaK43LE5&F&1~W0LQJ=kb(yKFrgsrSUVAt?oSabD{BwX;uMfP!>4|H-!%T?l8kI_xAJ+-Gugp~I*hDw82k~Tus8Rfq8bJqKshnV)^3i>ta&uJYleuAJ)V>1u*0_3A!23zRhnp-NDK;cJ)=jHZh?tswDd1wBYoSvo`deDg4{A3AL%w`@(=&kxj*;)O&)Ed0pyH>rEVoC)EEfi)PbHx5n8~hSJtSzsD8(i;mI)z-!)<iS>X5taQJ7z9NeaT~h##?3S(G!~E3hh-xtoM|2Q9C-K)uLvxvw^7A-g<SJUGu9nT>c^G0+W^UWj!QCjh*s#xvi*7?~JKkUI><I}*GzYMxh&m_FxB{hjwvlE2Rz8#r^fjn2?mb3&s^a4=bs5_Ut3KfFrOn7NDt=f2QG+l%mP8k#HffXN!Lp~IO{rn2zI){B6BgJO$$tlz3jFaqDKgQym&Ajz)D0#bO-DY?lv5x8t&lff$sJ)(r@)Q62avl-zQkVZ-bGmr3@gd$<<vjQv|-X3GFCUPrzfIpjXMsKFI24e+Vu*-8Ouw-iSmEBl6dgVqw(3nrGC72D*Bny!q%2Z|M0(7oh6EVJpDB(^wP>D?JTlWP}bpAc({({Thkj|~pTuUUxw@rrX9}OR16q=ovz=f~dU1I@|{1_SZ1Yx6Fx1Y1QCn3>#q|Y3^bc7*0r+}NB!h|J8Bk<EKRCRFrAK=bb14_<mW={0LYr;@GijW+B!`eTJ69m)6PV<Fwx*0ck?WlR92*>noWXxllRmrV@5TvRH6y+<RtjCM46QW1ws@cY4VZ<_b%+bfeaCM)xq<^-=jiEj$hc^Q_(4|uE_e6r3*U_vm0C?MYo|!w1aVK6T(Y6MLCs=cusmqXjxCMp*LSCwj^XUOY<gaOt;R%BBv>XK$4Q1qR^++-r1)`V<%GWy^>O5`8CHC{~hjgwU_9GE~80p6cAj71v9+NXdy1W6bg(kG74Z+iy1&#a_ES`C^CnuRa<R7-S2C6Q7=k<ori{hI|iDFLNqmukQ>Kl}qS;86jF(na!H_j{;L2O<!Od=hn9y&6a&BQ~2?CzRu@@K1N*$t!Eqd7-w@8f_Ni#|`EiEp(=0Yj&e>wzF3PIU&gL57l4z+Gavq_xT#Eg80^(Ihzi8b8Z{OUp@e=w{tOGg|O5tgNEV+R2ME%#6U5itm8|w8Y8SE>?H+0?|%is0oqxw{Vz8E?RSb4X+_-=*+ouPFjy7&xkGIHRXw8aeEzQ@^G>t4?^|v@AckX!3y~eputZ(<KMtEV0Z_hKpl;zhfV1>TQyOsnr3vvpsqHQ_+~je&A@16lOpy6MJ{>Q_S5%6LeznT60m_W3H5Qs$3f&86bejb>bCKPssg+&jOZ?(@0tB(sPT*%u(HcfM4&TKTIPo1K7O8P^M~>Tkj#uF0-BI-f9NZ&wWUS2YA3R_9*5*|s3MU}R-7JVYGt2T{%SX-s&!YF9fUNa|3L+4IwN(AU6AT+s_dudTv|x@rJ&TdbQ>^}0<<3bwH!SzzORRF+fbs!&ayl(%u7r=m-eJKsVn$_;3$N8Wt0%Hy9(*>Jm~;HJbwidOU8<mUQ5(~RZy?Q?(?;~P{t%t_+Xn)krgz%b-k3&`K990XMcNUt~(CY;>Ytry5yC$pGhKOkv_XzUvOrY6Nv+}i4LivA6Ea7sZ$kpWQuk!1v_lpq)R&S&?m5Pe-3{CkUGCs&m{$`G71Q-M*d^3UqV8-LBsaCCQM!#ggCaHgG8a0-ymGVSdAe!P~&;tN&NL82q+MUj7U*98zp-NrBny0dU)#AE{C|(sl<^1*Cn+-A(eXf9iS5{gA^@+Ywa(DtaXB4Yo$?QAHu!^pzks?JL^#P(L#M(2nj+I2{o0hslX@xgEAOs1rIvVK5)2oT1_Z)pXQy$JnbdW%Q#3D!$pVVSymje@35O606**lKHt&38+6D?6@m)^**}W&q0p4d*2!|;3|C;OE~hF;G{jg2yECNhRc>3`dG1Rym#(b_XhIGxn(q+M-qC-k7_59lB`pQ2uoxQ=@ordS=#-Wx7Id?#ddAqPMuz*S*jw~Ohg*X3lcYQxV;JZ|TOYiKhA|VF+Re2;hTt=S@+GPLb4mOulo$ge20f7Rh_sE2wB2@P;am?bV9X;h2yo*eFJIU2(VUJ6KAK0vAJ82A+TVbYi9GuZkB|pxI&w6KE@ub4@1E8H@ezBQj?RV(HZ1DV<ab3>Fw4u+kbVFTk7w(e12_CxEe{K*uYDuv{T@Q<*)%P#m5{?JvXg!3m-*oL?kRVN2PE6%Q)54BSRfoU(OGuY>W?u9Eo^?p?JiVY#%oYP7o6#%g;DViw`73utFdruL`PnwnwzT<)yOgMe1dv_y<~RZF{$|r$18h262<RXdsKT>UGh2q0j@3t@a}Fjb24=weu$Uw&e$_qsD5c0L1e0nyPHUuw5IZvnB%h<R9{)rBaW@lY<LJeHv4z+Q>n!^8%tf;U0P_pb+WZ^A#sv^i;}B`MNa{TfOWRb`<i;HXua!!6gepQRZ<pvm9s#=z2q{3zT;PUh855R89g(PP^wi15dAV8EB>v_Txm9SN~O4k!8lAFCY3=`<SZY(Z#IdcL!iz4zM{Ll+gh5kTl(JJtoYo#7GK`COX2xwM26j=9>!+sVL~)x=6xP~#e^QfZp`NQl=7IA@xgzj`%YZ$tRf1H;Sm~~$flO=t!_m13l2>V{1kid)PwesP-u<qVIo2qBx^s#4I2iul~h}&g5nP6n1Vy{6b7+4x+S&4u}oKpldoH%#p6Q}NIACN>z%p@-QL1pEM+@Rcw-GR;qk(-R1r`okYf6tvl#A0Ga7a6>1I|vF5U}L3!n+Lpa52r)*&<7mOjAf;Dep);xKHve;GG<&>n$Ocez#jLoZGvkIy9L>BM1YSn17U!=u+X;}#c{&?V1*I?iW3BjBgpla_yeBWs6tkjRi!rEr81Ge{Zo<=><(zOr-{bP3SK=p-fyHcjMeUT^MZLD`WxaAyeKSqSv?4WA)A)pLJ&+UJI0K(USH%yoD?o*jyZT#>0hd*nX|LuRQJ5l|B7L&jXm6#I#inoEJZq1b26`lDGmgB8`KhKA~+FY^`SH&@aWzbq|G9^DLK$vXi^1dW$qQuP)~Bn6A?z$GcvvRT{K@=rYlYl{XRLP0W;B!XpxB{39wcL}+Z0G;cJu8CKJvt4=19A0b3jdH;MG8o3LXMeJ_aAH~w@+ZwJHU`Bv2jVOZyD9?C*}o8Meewtj<>xfaj!@`y!VWhxK!Ug!aBjy>ddlY9RvxPeNBq+)q}BU8=baWR@dfCnbW<K)k*YMU7Dv<Mgj9j=E|6PVed;pu4bfrewZ+C{6ll(sR1~jckMm;<a|f<YsmBmtl~yi_WG5{s1O3!<bY)gRFR^o(g0Wb5L)4eq)KaBIw9r#(9|_--RQKRg66K82)K;<J6%)@|ETph3TVRdSa?N1RL*O-mLaBY{G}HH=coJO~sH$@`X0qQ1>OXYd*>Q*Z9uZi@^i+fVt@Gf7`+s<_j%}ia^-aZ6mrax-oKb8d;$aH>kk3R_e18wvnUZr2DdUpjcod@jm<&g4P58|D43jmgj1C7@Z>UJv9BaouNh%yPPLWTnsU;UJru03S*u9VJf}r99El!obyq~?Uhd__+DxIn7&Q3Z9-el*LO9~9S%kssRd-unL<b}CoU*7S{z+Bd103F@@edzAD(c}#gkn_@7;H<J<A`!Yd(8?kHyhI!ufpo+@oPOpiQ>ou(Dxhb91&}<f05SH2L{aDK6$2>)`m%URXXp*_D>*CRbQnyMi8<Z3T&FGl>{)ceEEbAAy<$Q429}6vU{xR;r`{8EAxt$xq8Jkmk=cxe48CipY!~#4ny8ykTcZlpmR_Cg19D8$QPpbe^6#6DP_Bjf-Nhnz1QOxJQY>ekGyNGG1p@r@l0O9X5_@bQ-xy7Hh_g&w<Nttyl(nZqq=`xci6<)#enl-Zs5qx^dT+f|+DmBtS=q@1{qhG!ey1{1QSEy%Jz-^(X%<!+dJ`a+Hl&O~Pt?>|R8@!Nw4`q5t*mucL&!E~E_XC3@=-#FqV-Pl$gf-vD)#dyLmh|f^`aM0I`cd%%sLnmlVE}&$!r>hPaq<nj621~`l=BJ5@`A}RUPmZLESd(h|86G(Rqf8<zs#9E>%nU;Kn254^9WrOyCEDe8!lwuK6yFV5u1wQk#`eKg19WY4mOa&^7nRknM$H^r)Fs{&z-PK!@>zx!=43mCap8;JnapD3C2M<tGk)5ChAy%TI#AT!JsTzzFAzgroO->Xnw(Cd4m*wz&qZVvq1<znp5@B0@}#y_SM+LrfSjJxb|-m}n&s6AvXEFH6G3%0P%ojY-PPg~{FjdJKm^wm=V)V26(aLkZhZgMnZ2{tk<PW`AU-2}ao9Rchky01{j3`zEH@WmJ?Swzx?<z106cx&9tfzIRrmp(F2?5+3+uh4?w7vxz2JAndb?u>-*BwN!;t;(%zoRv2(o)?4MR>3A<W`}j6sTP|QBrsdT1&`ACSlYWpd3chYR7z|=rQCm8&QWb7J883g=7sNHueJm&+l21}L8WildeOp9X03i$aFvB;xVw^cxk$j1bbv^?f2J-sQkYY#hzqOdNW+L-!x|1KGFe^tIh_SJ;3JNI`?57s;a}Y~&;jH0dnhiS+kJmNjR8j$rF<sTR7wA919pL5VKJI&K8Tc+m*~V16`w}x@)|Zj#$()#yS74Llm$IDjaqsq-mg_|!S8*bDI_4sF^Wd{~AE&ZK{hrQL8(>e{z8yC#n{5Zi;s;8uCq#0VTScL4v_$1^SjEZQOGajVVH>}^*I6!HL3;8^EBS<f78Q_)eKdDb!9{cTz9@ZAQhCG@dcC4%zNv=XeG{4Iy|S32{T&Mz?U2~XmGX6{Qz(*?@m2<%NL~~jhRp9w{m=;I;&TFB@H&coNI@MzR6=nMACN161nAwg&ci|3Bn5~tW_JuDU(Sq9jxDFYCcQ>m9!n!GPUkGT*#S^G3Sl6eg%ww83RqSnkWo_q`aYc4=%9ltxx?K7nkaL1-**x};5a$tG5w$bcwHq_)9t^aj5~a^XWvW9`b72TfD4!&tpaGzlm84~&X!Y;REe)YGa~AUJ;E=03uTW^pt`F*sU5?DjJOumyzs!_;#i*E_8O8DT5;Aa@sKwDnT@$JggpP9S;k6@)l^8QR5HP~f&Q4A<n|Fg{9>Ko2h)6{X3MP4V?ECtKPj4=Z(6z>vMHcVu#e362Z<ZqDPpV9Ez7?FGxz*&c0L~&p#IMjV14>fIo59VraBhy?>TiAU@81p;fIKB=~y?8rz2EkHBeSe18$>cP+sF9gVMNiad1OQyq77I)T{8*kP`Nh)|2g@euy}G5%dwnIX%#rD-EL>z<#IKhnOVMiy7J3F^_GhZ&2OcVw_<d;K%Tt2#-&U6Db5wph-yeD52aa8Lf^|wONiX3nz|y3z%zA2-u8c)_Na}*`x%ZBmNgNl~HGK4b_GPvv5tS<j|AmAxvX8g5GAaEgCCkz09P#i**o3-j7subie$<#4zQ|q6A}N3xIw-Op7K*t8=~Z@9kL&M}g5XutwhhU7og|q`;l7&6Lw2c$^OQrFx0x=#K!qheTnu#4EE26z;_L;bahB3b3Upw(d){TvT7KeuzPm&2GIwe+(F}h1xzam&UczC)(rv^ioDGOAq<N=EZA8)(6IQA2DcO46!r;AsIKY)}qLgfP~nohSFIRd@8fFxJUUqch^dBM4m8`3re(Xsg>RW`?n_P?W<Tq%vrhEf2tGqX_)CF8fJ8km%{`L?gzFR(4a1gWAa$MfX=@RE0dm<%TXg^L$YhTUGhOXKV3vl0k$2vv`3wclrM62V7N6gJ$}q|2)9Z0XW(OXZIAU@O5^Z<Tkq1-|K>SB><zK{!j{(h$d<3Dg)LcN%fc3~k99=B!Ux5cL;dBmz`yh)g$HzO)K;At7-o1FPp$lf|NJWPn)1y|JXlrB7#LQNxK6q`WoKC^gD}>j2iON?h!|VcRZy{-gsJNgplQQ>*T}`1y}v8Cq@s#r2{IeVJ)*A8+h}u5BKn=<As;vk!P0ic{3@wQXuia`1>sxg7N)vhJ>^YWuzfIgI9lJ?LvHB?XAfQaIep!>6vfA`cStqReMeb7WWYJ^fBUO5o4{^VgCN78Bak0v4~fc+bd0A4C=E5{>@|tf0P>$LlI88E%3MnZ#}W)}B8dV~#CWwto)UP7LY0p+_Nv8IQJ8Umahu;w{-Z>{VJxkUH&q)4Afgz%_%$9V0Yr$L@)-`E20EZyv%zK@glC9lWm3==UOi4!^T6NwYDD1<zEj80)b><7&8WiIW(mjV(Wm$x3!14pW61{HIjW)lAZ41);th|*C}r9<)Fdxh=DsN{bQdua%AqWdgljx>WGX=A$q$vCs(8D57QFGq(2ZKOC*=yPK}LD?+JenA;S#h8QIv|L9@4|bh&CVH@LISTL>+&z4dT@9?JRw6aW^(Gms!)5%P?eobtBfb2iI3cCNhYVk0eJnr1?o2G=I_9r-=&XQi^@(Z@lwMqk2ineQ)8j!wX8KWqZ`PEqDo}XOkR0VdEi|PqFSinIzqbfS9hT#1;)m8FCt80aUMA{h3$zYBj$S2=F3}8aDfm&+_FOk16M@N><OG>waU$vKp<no>h_ffwBfzn7D*A#)AdFp$zaSD22m#{-!LBlADr>*QR`8&Vm-=^dT5|ePXTq7{|`7alrDMDmtGMWR_ciVpt~JiroDeL7dAfw_=%oslL0NPk&%e8GH8cK9JGW_LGd+dpXVu+?k5^F_wn7O6ClH4@?FD7r%OQLz_w_;Hj<;3B4ytihxKQxDNKOalbEqKz3Prf)M@tDz@LZE^&STN@-3}bzBGy=M4*pD7rT&0_xu^Ze)SMNiwLnv?{=Ulkb!NOYg}fD<^BROsxF%{ZfI&tRJwix*7mXrK>_^@$-S>*LIY?3OG^Mwk-&@oRF6YW<g?ul`;LHv`Rl^dn1S6+-7X(7=)Wjes#7KCOLO}S6E?DS2Y_|`fCfc7m1=V+X7of2%i}H{!2h3+u`pp)3PJNwIdA%y-PDEt}~z51;rvg6blqlxYqX{!820%xy3Y9AgP)k955QEzLNR0B$+AqP@Bi^Xu7YbjeLunH=I@4JJMD{52W!V(Sp(TcoW`D;Tc$X@+Kzw39>89KbMI0;M$`%fL*QyBkt)H8yk80Fn=7vONo)NajNDm+~=z>rAO5<qxuoCvfmbdaGZYZcN$Q{D&NF#!Gbd8!({_#`RK<D#|N39@(%*Pd<cHKNm)JiEf%ymD1X3RK9JWP{^~CjfiDo95afK;1DMwgY=9XKJOY0?C`2^$ao#q}v#_<a%9XuS{E}B+bnp5eS@+Q)CBS;)c={oQxH8|jAHJ9b=>@xYFttr)adr$&-U={0o`@&s+gFbD2oe?1wZffxh;JP%Z6ykP8+PlOs+U(QOn@sQJX-1Nqm`zHS0-A$vXtBtA0+>y^(!Z&Rk4Y*<^rP6u}G`9rSa5jz?WMF%E{M{*Xj$v$^>NIIkCOMU7vsKpb&X*A&R9^Xk1cB{P=;?d@)dIZ8%?Y^(UsJz#?R^N2o8}TSMoh%Z7j&#?qpOsl*1Q=Z2`^ViaCqkZD(m7d?@N?Wutac8!i;vUXPuZd~LKrb|OYC|i7z4u1EE<TdREjes|g7DEWr>#q}SN^M;a9nbznLAY%W)139Ds!&EjG{zI{UAht^u1Jg6q@hB}{^Ts*oibMlr=tvlI1$XYJaa3wu^z!vtB5PQ^-}A%E?%%gg(cI9a)kpUZz#+i#!L6kukV~}#a^t4{YK7IiWKfzapJtQ<tp4-de%U=AQm?CU_adAAoz<g8#^E84;L3#@nkY5><s6!ShWzCTOx}=O`xL}iY<V7Q**W@J~&Y~<hiLCx0AX!djb1<ms@5WdxP&M<odh)=yqd`QRl5+ii>WnSqMT}%IC6am&)O$n+ef^m>AsKKJ==iznM>Mw%>T>tpmPL7Q~T}t1c{xKgk!!UKq$cXP?rw7^E|ob9_*;?y9)dGmMgOADcS23cu&V@w^=-db0b|Sv%NVTiWQ_KaqV0P9#!eX#+lFZA|WVbCAtX-3UsE=M%^vF?IDqgZ@4%?ZP47X<GphM-ujdN#w9PonlAR6zvk|18E1x-uUz;M4{TKu^`O~kl^9K!r@+un^J3&2hLCR7KvE#ewq)vQX(mAO5AH;xSAGIuM{>1S*Qy8f2-Z$n+j2^s7y5UZAg>04XB!mL~uZ#a{ckCgkC?NzH_NxdX005DoXn^pt#vC>{Lvw2^cC_uoWf=0ji?q&F-vLU>i3We}$0YI?B_eXIhqoNjcyt!+I(xXro!PDE1oF=1DK;03sSuVX~g<h(_;QiK{JZpX6*Gw?GFxWCz8u@z*f1f@bsg|Hd7=4oCNPnqdG6Cmv3C9|3OFO@fS#Qn8?QJob4H?Wk-%?&k9vhXN-4fja8we5AZzJ%fC!IZcg{UT-Xd$PUMTgEGo-HMc&;jomRm9CmkTPlcsD&A~Z44P5?Sq|-_R$NjhoWjs36ZHZU0PUQNB04_Hf99FIUp4&Z8VEg%`|2o!8i^VcXi)@=hKD5OSL(~f53yI_=)YEsF<v=-wG?Sk<GtWJ&;RB*f0kA-2zR?YQk2SD*gpvV<et_)WSiT5QSZ}V~_U2AlEa#vhUQSzjop~35BBcGx`^wtuXMb98k^ZiJV6x1a)2h4$;iKl`pu5i~LRaA22b(i(^G$9-@RO%N^bohPDBVF(ylE*lySLj;65W66$(#S6SnEVPU#gWs#EbzHdtmrrtq7u(Jb3ZZYyTJ`LJGho7zQ*CyGD&B-HyA|MkX@F9i~eVqOof$8NoVktQaiy2O2--D-j;YrEvSXT107F$Rr4FubKV;k`3~uY4a6mf~TL;!0Y19@)NtY*zYVB_Z=A%_O4<+E@+<fE~12q(7oxhd6Q%2k6bq-(`>s>sFnyV9j0I)6j*=+M+{K~%2thxowjqBAnV#`CF?AW->p||6XeC$=z27>J)e2`9TReb_f~tT!Gk>O*-BGX8MgfKTb~C8Wk#{O`-7?<L^Y^Amz??OtTNW*2BG3K6;CKm=lgKp2l*=-6tlx+qrrAY&a&?Zhs<2_mAEfT7gD5sFniW$=OmOx1c+JZ!+qmI$$FcB;jdOnO#KCyy7*e@%QuY>228Awm@OsZT=x@hjswT2dx`ao8U|pQ@ZJULh1Mip$MOzCR6nvIgni+ouh(13*Q!ak=2_RK#VM^oshiVfu$z0EitXkPYJ8-y`(iO4VQSBeo1WCwaroBkT!*zU1rtrbYfWb5%i2DMB+AR;1l@@AAtqH$wLgwkdhmL*P{ObPTQt5$arREOX=Y~N%1N83EuDmz{*g;XjIx@<kmBWvI#LhN%{-ITrwgk6^ePh=m_#N6`Oqkl$}xdMSgt3bydS(u+#XI9zz2cM6oQuA^exFP#xB$ZawmSvVIxO2uMemHC9->BFF<JV=PWUiI(?QA8ev;4())cLa~-susNgUZ-(zM+@nelWvKIhtzQaARlBz*bBHw6>Cp3vqvRHl4v;da?LQT}HnX_zQ{W6pTDd^EqJg@zEh(Dw|sR)7fFb;<SsiXt)nBV(CY~jdA`CbzBGz1!2oCF0U{<QHQP6V`RH7rM=xF$?O)RWnE>{O!9REDzPI2+JxoS1O{)UVIA?eiwntCu9syfB3i2`FNnldhHeX2{&nBk?&j&+cIvm@+vQQzlKIWu&?Q&5mO>>JI`xq(H(JE;$Dh97UjMY3EPmjgZu)&6timXe3tjXISuv*ZfNyG(2cgfD>@NA2+kZ>sU}xf%5daKZhi1>T2@G#1$9IYRU|KC0UAESyb%P*&CNSv8;LKSycmY<o5h+qO;ze3wn~M3dcN_0ej|9N1~Q(74ZoimGND#RE=@%ALX$rvS{X7S)d<PCDv$+!Car*-#I(i)R0C7ZBUtgCNv|oD*YYkW8ckI1_eCr>Z<6tl5(-x1-93Ga7h)XmwJP=eOsBS253qx()CERKRo%RZzrVFdDU+s^9@b{-{E0b)M!G@2&Wuj)yhv=s&6MBDoJd42u7lV+kqq>ku|WJrl=i}m@SD3k8e$XEO$9E;K@b+NkG(8K1a&ILf5AczqU!2CT2ZZFs{;N6I^$)*GGdn4mt*JwD&Ei!nkR|OP50YK15Q-ADaIC@s4~vAN~u+zJg~#(V5{|jm77-TNCCnd6fa@*1y=Ut60IeR_6{30%SKg06Y^x(99VUjG&PCXlYy3?5U<7dwwW%VHo_z&v3`cWce!7Mq^@`l>l^|&-Tk{KB(I}gj1zZXambU=LQX~O>2p|*LU|Ug2Fl4-wg3D6{&GeOW76MS(`$ifcKpMU_G2c6ACOhImDAZMOA<<{EpnjqHzTy)xUtm%4M;?a~bssSi%bzG>RB=3fc7NV?&~4ihKCeJ|lQu*Sk+dyEmD9jn@7{IJ+Y*SW|NwdU_!5Lp@>W(g|EKcAT=B^{A0k5r@L?6d+0($41!y^b0t!mvLT=7(|>P-M3q-RfFrCV#)0rG7J9Dr^C-&D<&Dx(66X=uqqefp`PhklY{)#h>h=-uCP&sh}b}fWLIY6(VZq)EO_CPlrI~t0dslBhW~EhjSHk5e74U#-9N0P5`a|K)@DEx?DGm+<nPd+zj939(abGF3N7UnSZ^!J0pI{Ymht>~qbxdUibZ{QgZ^0mS8;ZmQ+Zsd_Vk4^pWUjt*%j{P{zhYFA8hHcL8A_y(ZDSVV|b<_M972q@B|$hgvd#voa1<n5qf}?@m099)I8fU@30XJMiyqz9ZIvqIu_2dKALKN)hv1DmU$3YHb@$KgRg9*yPFfe3KyR7YC9e8euVlz0fo6_`LysyNZI`E4gJ^OKAlGFqm4+BoVU|}wi189YX`6|J7tD^EW}n+t<mYj!{$rQfgsEZkJlN1Y6LnNpqYr&L|T%HhX>k`_+1wRVEof@0&&zWI-MjC26d(#7MsyhP33_;IS!Y^-R3I9yn8VuG|7Qp4`OPfY7nT|90S$*dK`wg7MRm(UO-_sY7PsIv2J*x_1)cz%1-4cg3*|$%+s``4b7NCJMvP1T9{c%-@=T}P*k~THvNp0V+%86qWy$wJ8cwy85c&LcIhHTz98%@ogh<3Jl<KD(lAy3%)m@f1xIKY%JsPt%@y9ixc`IP2N<!c(y)<mq;pL6{jgM0rQu2=Er?(<g;_&Z1r^xBt^&Ox&Qw8W0p-_AbE<k^U22oT4#FMPMR#I*Iff)kYL@f=so8Ob;7ECB86fywXZ^*aN%;IL7bHBaBla-9?UzKg=jQ`p%6adwO>on^XsaB|^}SRH30yD^4GQgG8yas>gIuzUa+zmulY3<nn<ayTS)k`xZ$f9)fz+cN0NxwlZPQ}l|Dhz*z5E>lzePZR+tS)OA<G~#p^Q*_y#2DsELWs2GSEvwjnGwfvjgv!WtO18U?0mj0<`J<aP;5khh2$zkrlnRA*!lZSGS^aO+K#iX9jftk0veQ2_W~}G>D_BMV(l_0F8Ed5|-)TW6|o%PQ<v40f&qG{iX+bjD~P*Y-~CrU47%r9*(`f5rcNqc5+|_D<VA)LFOxj&;%#eA^YC^Xc8>`Z36fQvc9(IApl{IQ*WT@@EvN&lHtXMOl{EK(=YTw2#&#vzV;AqIgc~_>%=F1#2;w0lPi{&hLsPhix@#oW!nf8Q54&CMrT_3+yt_KG>>OlL@89g$%hwMt}<iCyGl7?Aj;`jW7fANX#q$tY8q(h;3>PveT6gK{|~c0bk2<?Ptox+W<gRK$z9ep!%(8gN`KBlGevHp0SabNbP{QD+T3JON{`^aw%}X{hP~ej>|Iy$y}kNeICA)GiNKNH*;J3jke-JmN#q7DkcQ0XWLkqYf9w|1-!N~`&sv%6-RfR7yAGm4)g74?5iblQ$()?eInj-`%E{-&v8xjK)OG9V3i`uhzawmcNCyl;MkLBns2P!4#!19)M8%F|Z(AizT)M9xXr2JInvgBT3E9>!Xa%N?jiz`e2$HXSjf(eLh5#w+9cot5%0F1mtzxU?BYY_X7s_ZUX{M?;f?+U>%jwlxX`+NfN!!o%Y64=%^$AP`xC=<tKhQ&-{WQ^<xV|BpZ6yGmQQdZSs3XevFl;;3;XedaQTW}H23uzUlF1*`7mbMsFbM?|f(|;dcsL2v)C?)|r^UAvldVbQSanxCY@Y43>@}2g$gRHOVS7e|<-J02eJ%0H0RE1Asr&AkzS)8VF+117kYIVE#8+tHIs`9=8(QADb{9?R4Fq#_^*Gf5lH$a(Q~4fI95H_%#A_FS<lba@m@`_~WF{*fLm2Y2BJk!|SOSwuFCRL_;+)}PKw9OHTYArk>NCAV6)ofyB^H)F%!IeF4pxfwzY{&D=<_`I+9|(QnS@xC+Y-AEF(`|%{^VT&pqe0ofGi6MZq_u0pHvow#EbO34}ZP&pGP;ztYXqtWHE&BqrF2nPNg@(^9+q(mLMBr_d{?0Cb?4Mss^|!cR(4rPKp`$Ycd`>l;MTt!q{L^ii5kD9M;H*#dvdL?6;u<{y6pL=?gnpsF%T0$QGaB2~ZIsw$s?|p5uFAZ4^TWPtNjC{KDAZi}hc2P)J6TFh=u&md$01`>foCLEPWOU>PK7?ep<65s8$6IJNO~*_k#!aqVLBf_TGf3PD=_AlKOEMkIvx5YQNya?c}h2oq!**+&67^52XV?}i<WR-937d`Ms0u#K;bVT7aKO3%l2I4gE_-mO)BI`RO$pvTgVS(MAp(W38#V5bX6JlTWKiNVo<_Jow_vGX>Tr_)d|Okf-Wjl<>yGxO^ib%|uysCzcAxJzp8rh|$dz-|JQdau~Que!#9gjo7q!JuUUhU*`AE%C!?94s^G2y?jm@SZX7u)V!iQ@nl3h!9DD0j^!p9wzI8E>@efeDfQLE}%I-_jU`|spb0Q?>2WzAu*Z`bdD(?ug)EF6ym4;%{rDEAh^=tP|WjZ+ltR7ZY0-mWqeqQOW=xS;pCJTfTIEUuwWTQz5G23_z?IqZ8($*i~*l_eXsKmxi-A@5)sbT{`nsw4CV^m&|1zZ#x4Ne_<$DgCbL7i`cMw?>PNxaN^tXP6_s>M%pr%bP^E_?#%O6?+vkV1?Y=V+eOm)F9(^c}MNVRPru~A&5<*%^qDZ>HsZ1S>73(;`)$sTj>es<HrK8Dh23ZidDuj&Hy}S@B?;j70ro>;wD>*|T67e6(2)|HYH^#f>JkXk1T9-yGz#`Xlv7lcBczOh%UiohMXkZ>?pBT}6NI{bNBp85|pt)utD5_`m`AbRpz1WlROi#v-O!kSJ0y&K%pbVWcQd~rpOcB}`!j8xXV;XA$^Di$JI)GRC&ob$cf*)oa*^hnVcif})4}F^#D0271juc%9!;y$Tk;N_^h|&r=A=+Lt?QI6;2}N4MLV_1S@5{{z`A0(ElI|ygZYV@xnJPhydC;{0O>lEB(RHl?a7FaUD-M>5u#asAbtY)g)4X}-5^A2zno1A6|HDmwOo``z;eZs!724_r+%G6KHGa$wp`o}pP2OGYv-lk;{=4=>%HCu9Xu?9?1oW{!bQq=NZd1^MafWWrz;>M$l|@{^^z1v+XjL_aFe|({z0R&}%Nbpf&s1sJVy<zOogFue-`GMC&Z(BAMBZ~@Uki#FVDsL<VNl+9xwy}`BB3B}n9R@1_Z%1>b^aE=)sz{vv(^n+Lu40onFPdi<R_I`gH*oKJP&IXvy%0o1hz5xv140h^S6)*tTl{6Wv46w`wocYp~qcxHI^)1Ol`A-;#K^#R74i$kl%!lyo=x1fqrna8pv2w-W9=&iLQQ%k~<sMp}Q`CL3RwONmJV<=zAS}TIPPnud3(;9=XQ}>iBq~AZbV9nvTa(=F5PAxXznv|I3JWuWMM?L@0W6Y9(Jklo92Fm?+{!GI@(*rf;&g1}JNs^;z_oz?<q%l5IjNW_cm}pMFEut(2bKv0gvzHx(If`g63MQy2!Yn-0AVw(Lr=FM?K1cw3^OI&3qDw}BuCC|<^qp|5#dM7{xxQx1SwMgkCu_E}$Q2oG5^fRk3M1b6dNuosBaDWFmv5G$VGPRPDyKM#PI5r2it?i&Kg5F#bkV`jkNplQZ7g%1^X)!Oi!AhDw`Gt-w^o|Xi?0+$@E)2qfE_v!}w{)(e;=fHmdnIMj>zo^4Q3KTrE^DEJoF8#?907A>O(n>Q-1)b|mD}L8o!fk6KjfW&lb1Q)h^|951E2znRTQ=|8#gL!SgJ4t3IdW6d>-uG^yaqTlLyV0e&`Lx15Dr}I#4;Ttnkp5<oihLG#MG=b`sGiP?TLeKSSTNEiP;2rL<ClX)L~<($9F8K?+_LLb!9Jx<rd?*CiZ8;;6`qNXcz=#Gpfg#5^%{hiOkc4sTMr22Kp7b@+T*?6aA*R-2c%<!W}b##E#i?UDy@*l>y?2=r~`$s&(;0d0|`0Z=BkxAPd=N8bsRPWeWuP>IvdwTLBfnxjJrKRraeX3A9Q#=!w}GEJ%U-0Uq4O>-HaEwI&BDz#CbCyI^nZcqLa<J%Q|dXeJK%|Idi*@||k=SHYTKLF!E!e(#NTFuq6L8*3%@xWsIw-(XM~yMe?!G}zWQcGD(48BO0y+4R<^#)|Hs!|>f)DNIR{VRAS5LBZM~8iF#2jgYIC6x6jCu+pKY72fwleX8Zl*3A(lTq1{CevClEG~LmHyct0(VCVSC^^G2X;rCCj+5E<kP<y|<wq@K24{`#FfsDM6XfkS?qMb~ZlZM7Z4e505H*er#I{b}sb-6u~k;k(L1aX|C8o|X${SRH%tRa71wTejDMOLpQt+RBRkMug8j(p1ut1eeSJAvHDV#e8sr_EwRKmzR^=0i%rb6fkRdr_9%%~Lf7l7DZURuW3A8OMZ_nW4iz05?4r22nJ9#4o&^@@w>Kj~8fYxt^ll#nKE;o+#O%O9`i~qN|s|6&8=*umywUM%o;xg&Lv1Pz!X{A>dW7ZrA7r<8)EdNP7a%*e@GGEO}cVWH2#e)e`jAau6tUU|tqN;tloXH^{!G?7|K>ukDx1;q(3$l5)Zb$BmUV^*rpY`N{XLjpY6hK~$n`Cr0ke8w?>X+{$OpGQ_kVkMp?LS=7=EGhI+Awo1Auf6*EsHx#=(_o{{GScl<EU<oBHex*@@kb9_ob7pxok}GCihi``sOPH};i7SiIKu1WvZd$}ktmBIBykX1I6PU37)G!=}`5tYGJ(7DdqofwKixHsbVg>3v==d(|OpwdlQ+;7Z`_M!m+t6<NzB1S7vUQc*7}s+Zzsc82w;Vh4U!@kqQcoovAd)2%2%gPU#Se5~l6F`lZV9x~9htjsJp_m%zOnfjPXwV8+>&vG#r4rw7OX&_HMo*Jt-z{6nLbr^;Sz-S*#jCv#FU*1#NEK0_mo@&OC4+*pE3_xIL;ixa|hgY#c+>qEvtcj&%qg7pp#tL+C-h5PZ_cQsFhXLC$xTV9sDUckJ*N&7*$s=R@M%RE4*m#ys)L#8ep6J8z*&$&BOktQ;C4KM#xI!^!Z&n(YK`(&`p9_oP1JZo{r86oA|Iy<d$jlo^yb4*5_XlRrrpsOzar_Xq~a;`K_&Go`d}5!G)d9HnsDh9YoH~*<jsTq3r|j7oA^x2o5N}h@TrvuC_W(8cYd=B32VQl4S9WV_&akMb70|Y1*ET99XM&b=nZ2@+m-qARwpG2t~-FR)6haw-|I7<-l#)hnCvQ=fX%T54L<!6Dar;wK>a@z>xpskD;`mOIl5|-(fJ!wX*NhW~Ma}RLem<v(d>nlcMJc?qCPL`#@Z>udI}hwDVg!b^}UcZ>O*`l*5>)ERDf4eE-(xh+UgcK^W&gDKm!MW3y{2L}fq?*!Bgm*R0B+gXDXVAzWz;n7|m#7=8R|Ze>kR0-~h_yfvgbltepXX#Wq=@l{ErvQ$$fX#G!#R2cn+B3K5xSO{fRxCy}OrZvwK(q)6i>pGrj=Woj2=A2E6+ydJcvMgkiDq!%|E45HLNIDWY&esg^X1_O~HZt^NqVTYa+qRMgR!>&Eqh=+fbFELq)5&YiCAme2xaM2{nyGD(IGTA_uS|af(#|n3yN$-Nh=OxoZkXAvNC!*3W9lctx14C;&=rR5ZCf42KH6KMACj1_R<9Lu<Y{-mOwXb_@Q}!We@rw`Ul@H)L@4#(es8Vbtq_036d+n<72X2(>`?0EngwEoEv#gy?YBIP88NknHDuWEs}qNZ20^dUL+*;OAcFI~v~}@cSMIgAid}2mL$58CrP-KkEkO3Jtrpag1mwJ3YbW=+E6tPL(zU7-1FwZkRQprLttgG+(mLWo>%sALHJdrvoK=y+42~}gBU)fq^?lvTFpE5@^QIwr#?`A9oryZ^&sdzp`=~$LI^V|?z{C(;<FKnW28O~&giBn937j=-{b)EjvR*NN!Qyh6DsY04Bfe$FvWw%v<hE4%=?l)Qy|Pa{$43)ZxPPvv48|_y<*Nm9P`Jh806EZVTc$T{vTEBHyfRLcLnFAob-Z5x$eGV<k((>Dcq`@lo(6F7DG)J3Y8L>e-GR9AR60b$6|yi*tIp~iT)(c_JDIu*luGHAb5fq>fW6XIgZChpD4eh^-N56~E^)z|;BIOUS}xU!h;IzvYcyX}%7%<l*7Up_RUkfdL{Pxo@R8&bmA|>$0UzEeEs3$f5URQeBJ?7^g_)HNBb`Lt6B%Xz(e-+t(EHAIb`(!x_b&NQ{b)7w0}#&h3_UlU1iR?AbpY<9bGccF#nJE%ujARku*R!8vHRNM4sZN*VI$qiIsTwI?P&3=OxTMB@x0RZIFpfxX$0ZO<ZMm1s*fISkZ%Dkn2UGa9j}@~E1QDcWnXq*OtVJH*hmB5t@@m)q0zext-<h4;C_ytnecCvkx7zWX^B4g_xu}|fz%wss`FM*)eTM!rr_cGl`r{Fu>XhM6BbgeMI2_|+qEn;#d&NYp8ytW-*qI|Ul;0>k$sPsj`rz`vYT4L3uMjdn<ShemR-)L`|82)hi{$0Mry5|w89s%proU`1n<E~i^|PuR(N2kBdKZ99qq^UMZcDu57DKIdXZ-`{%WTEkKM$m0D-?cM0{A<k4_BC@%qzAl4zEBB$N_niC6yz{~Ir4fGiG^*|L2uX3bft3F``@Cfui*FEWGjrDE}4ox$UFHq73H05R3Qa%eFyZi)2S!UY1!*wYuXfZyAX9C6`TN?3l=j1Vje1IvuHdWoVLB~-NH>X%@ob#P?)<%Ai`Vt~c|wl!%#gL4V^iAB=G8}2FVohQ*l;~Fs~%f&%?B7C%5Ovuv38t9{k+ElIf8D0oKz!qaQcN&TjAROdBQ8HF>xr2buZ+a|2TU$rn{S+T0yXi$(Q8XEe*Jk@mgqBMChpK?sPc%B=<z5{s!h7X+(<9LQ-a=|e?=lI%0@oC<lvIB(RlnkMiS2-?s^1iYj5(vA0(}9dQ>qdNBTW@^pS)LTuxX(L3k_K&=nl2<DGe->gop|qQ}>8v(z7lMg69Gcem7@O3JwD|UsZq~FkY6FmiuiGt@N<cn~6q=z#uGEY>^k2m`AL2@+P0@f0z2O=M9R_t#CRW4z1who?HEbAF-XzS9O?JX{8g|lQ3$-0zn7ScJ9Tvxmg2ZNZwLU_#x8=b1txakyjnQkbUhm)&d)r=l{BeBb~UQ=e7~~y!tw72Aw66FbE5Y;T0#8A?g=MD2>)H=JaBS!4rBhdDi!pdtZkP`c2O`-*A!kc|Q?-)xo6@Ny7UJp+dI&zC0KrYWJmyp&_E_^Oh&?kk}c^Ur^)_O;3t64{tExP(pMmR!%GibaYF=jn*5-8PP)1Taa6Ra&*{dO4bokPFhDmG%Q%XC2z?!LH?2pPRyelvkHZtSo;cuCoZXQA&vMR!Z#&Q9R@k*l@g)=M91P%93ZBYtz0tKqYl=LskbVc|3UZf-?J+T4#t)7>!-R}^GWcLBObq3yqYKCEDQA>9tM4H?FmyfQ<`wk{Z}+29%B~G_&4OCO&QJj1$SWi^HA!Nk2SOLv+ILBzr+6*>Di61cL?JJd?rb{rk>r=z(C>Wf=XN0V+sr9lrv)!Ia)?sOAV7T{8AwSP)bqB+u7_(ocXzK_=V$8<dfacj?VEL<i91$WEz}bM9NiNtTy<j5n^{rf2-=9@~<o4X@YyM(}iUTX;>YcZg|ZUHXr0{g!2uVl}|w7;<ed+-bNWN);Q~yF2IbZh0wu8ian<Hg=4E=wJ3;W-8IRoO7Xbla1`nEo(+)IiSz%0atUH49S+#Thydn>d?RcMW~AXv;Xw8?yc<Xi2;3n;DOsKr0k+OmA&r0%myt@){fLO#uftQpE5{JK&Ac<&<e-LA0*HJCjQ^a#NMz3&Rbk*+Yy#+6(LOWj2tblAtB&e@C+E^dqWW36o8{HD6rb`uzD0%+x{CjZ<uqv)*d^sUp0GC7Hl-67lq;=a!SMj*^M;R#V7#LbiEetw%Nvk#$=x1Y*P(6jw#eQ(ul?`4WtiHHCVQQ!ID1oTH3PRLDc7-InSF+VqMtnmW@QM`Gj6bG!qNi!f8A_p?M;71+mJ>hG7@pBa#D1jRRjK{7wX6t(}4{^BWbsn(U_#+G`aOd>j4D3gH%N_iG%-S<KDRNR#lJAn++H2NZ-IN6#U!^l89P%;)lsq6AwGa)U{CJm#H~1!aAeF6sl=8xQydCKSF_jL~5SL{yZYDkNG>_MWQ&^OlUpi4}4RO*`RVKRJg*K*}ryj>n~x4R-$Vicxm$)D?hK~ik(065RR}th3-P{9M@uEB!`FSA?;+G`fVx@^IxV$Y~5I`DLT*!&F8QP;d>5bsjL}+X}Bh&xS!H&HvWS%W~~>C>3%)_`O7Xszb7p6TfL*hHcQy&UO9t(t^yX5h%O{9JSiXbN$-EKc;1-$WRO6S)(*!2*3fyP@J`};aw(l%Kc7A&f=!c^>p5u1!86GC_7W!G3K!A;E*YE=<s2L$mk}}#)1>i^a{o7s2cAdw@#-l9RG?j&(VGQt__Ym0;4YFKoe?y|=o7)VC;-vP@-a*cv@2EmAsX*|CHD;3m8*`DQ~h5xF$>X9>|WidIG<vn97AKZsg^xKIb&&q^eq+V<n?M|GEL%1v_UfjA)u0lgxS$oE&ZTkq8@m)ZXobm^29oHUmk-{$Jj-Rv0i~(+nraBaF_KDj0leimWGCem>DnM;qOfbtXf6Gw>q&I=_e<{#$<R8XpaD=LUXb;cb_6luDFVmR+sv6m?#d0KKjV;tKWbx%apGJ<Z3WX8By~%_@;Q2t{6GeH5Gk(YGlyD`oe*pBoy8sQ99q+Ph4@_tpP*<&jGTr)`5cRP~XrAmo({hoK=}@INkzJzRlqSE7dskm)|$S47ZVqWH0fx^fg(&ETojzN+}DOi6X@sE*-sMJsy*tu0WXfEh-IivRe#1*kY!|!_C?W@<=*#E|Q%OLOaD*c$<f5{bMGo8b1;f%2})gNc$!H9q-@M)!tP`W~2JtLW_RayEtSrSve@Ym{@A6V`>?OjQLpsL*3)8CxWI>O6d{tbi@uk={4v}6mH#wEiKFY@m}H?1gIL05l^5Fn>8qejv|Ai0wgjNgl8-w|Jg#IH#pI9RdAgdRAAMBmTdwGXRlv!p&{ksJBe=aui{mx-r<eLVyom&Z<cyKabFQ3z+T-PzidT})ua0jW-BYKyX~K?b!M*~U%)#6cp6kJn3>(Vq66#pNcz|yQ{$nXJPJ?wS@WW@I=${Ud?^$>M&B7KKkY!?>V$32<d8V}xb3cZgnleTVW7Z01Fc(v)L!4$G64{RDg3_Lj*_n7W(A#-acBMRK<kbv-tR(S(L?PZXlY)2XIhcZp_TIPZE&Ee9!3RU5e}o`O{k&Wm*2;}V)M?B4U1fh&ZKQ&WW51DUB^q{HzX_1<$hpX4zJ$aL`!FzJN>z#0KXViP!?N*JxhAw+w80;nC%H0_cufsF!e#2WnKcd6?m5m%$b~eCqS>)>u&k~3(S^@k<tGE?MAblu0kTcCO5cmDMB1GpCR1iO&C;-n#F)<F)RAaJlw7ts-(=z>)9q9PSQx_k6ak-FjGKb>=i2(W=7OPMJYt(YpNOe_Jb(Wu>Yb$ZCK!PcW(xaz!w3)+X~}iDERTIn?fd~lPAX!DyYYBHt5|iun$q-tHq7nGV)vE{CJYMkoFI3_ROPgBOh2_4n~QSdqZ3`D1rd*MZVj2=D92jmO?^&@DM;VU~Jhn#8h;S(r!UG2-5(qGSX6&_XATg6m*-Ahl)-0Dv;`!<Z_1;J9~MKh<lfNKtj@j3QIjdPr}v+PXY$8q2NXc9<#0?XCPw!-t#iNhI9lJNtjtmzr5|<Xv}aB_YM)0&IRnmO`}>03ElVF{4FzsHy^0|Sr=w-j#p-RoRuxGP~Q006)vf+z?wYV_u(nQ2Dug0EWrT9k`l}?Dn8T~jM~MOw4#=V$nXs)0=0)W%<u<yoZ61?Lj{d=<Z8RTrRr#Fw}BnM&8%XJu-QwcWAoJ)yC77ecFV)lp`{-}`yM;$p$OgnBt(&4=LdRV9^#6GeiM1vC%3yKZxOF%SfC5m>l3JCRec}ISX%}Vw{c)qjD~&EB8;J4drPdEUsO?XB5YuIMM@sw*TJ|q5-LflYizcto@-@yu2V-&zTMM(M`*!CA!DM8nkTU{ONI9i0p=+WF%j3*SVbQbAEu}*Z60UPoq7lDfYW$p@!-AQWv|5N07$tcY9qHIQqzP#N>q+Oz{uWWbZ;R8XM8oRebGy?q2Pfg!dU2*3=}a$E!3EqJ;5v%@vESgf&rj50$Kns1Ao+8^|3Zp+0T=&eXX3-@}Pws|L%WNLFvM60d6WGA$Tp;b2mI?<o`LYNS9LQnX@VLZX=1i85K)2qSo_ju`54DQdB)5vbvLa-v=zr1`|Vw!P!fzXvZBurOwL7UACZGr#-+9u|h7#$cc`T(3s5Zb`c!VS0pioel;#-J2g)yFet6z!B0{(NmC9SNbIr7Y;t1Rc-I=v!gkudf3GfWT1@*|b8dc7lwP=5(wRCOEM5MZp`vZ+qip-iO8H%?bpi?`lrknK?>m!0>cokLC5P_sx+DUZIhzJJ;J~3({7aAmgBv3H`pUB2eG3n(-P5IkYu&m?Fd+I_nL5uTVVOBts@1(GfklBMD}$C_lL0+2_WTFN^$X+kJ7FOiDoc^~5+A|R0k4fW_Zcpc;o=r&(y(XpJTD`lbkt5;yMOW@^!ip2yJT_VQ-kzA=BXlcrXxT;=)E3Wy#Q&{F>mzv=xaJZDHdVojS#FZ^fx8&6lKnX*)T8OPq;G7Dbs04PH(O$C)4i6*|(n*ytY7#)f5HAMufe7goNe)0&PTq0Z&B|tDp?tvFba^_ZZOllPa1}Sm@ZOniCo%qUK;GRL2DA{&Qn2*VU@9H#XK)0<|%9_CNPeQ+8mYF2*^$^R5XJiuI?zi;O#5yldb^SBh)xJ9vqyfRV;yUo@|?xdkm*ZLy%tCXv>y0Xv*5An^^PUh2k~m4U{J+GJLE%uevY+G}`fE=gU=pnWqE+VdS!qX~)A^hSFx!(cUdfzWO#Q9s&89ISb2r`bhSLIE>?c6p#`=fYmPm^E!L{xNJ=XiA$3dNmdUt$iOwve2A8&2)5TJrN|q@~T#t@I**%Ps~3V^osE|Dy1V(+A)0H{eVrWx^Y*)>b3AW1J_3fDb27n#)!#b2av}krv*F4CN7YYG9g#nR5t`O;bl-`ujQZGh3IT}w~@u@{^oewwcYpqg|V>8>`pjaClBzLBhv5`Sv)4M)*m)t$jjv0zn$pSw5~yx?!V+fFfSuZT^g<gITuGP-M^E__9Mjm)ovbqku7%5>UYhWvHuQ6g7+%aihLp6_ok|f#~Y*r^Mz4;5}-=GVG;4tZTyl;{^Nj&krOeV!Zz_<(fQLg{Q~1Bng(e7xr&lZl!2PwH9b+E8sv-hB{ZOI=#=T9E?+3e9lYK(K_JP_anUYdku<~?%76xF<BU5H0gUU9$jJ<THA%t&Fs{u^Hta>8L)GE5-fUOLU?COmz3><UV`L)uUgXsGUU-N|<BJhubpeUPYEd{=6cVJX@M5HK>&I2T7c2XG^^`;)s%yDVd<+sBn!djmtID+tv-6S!lcmM;4vCX&55y{03v$xGVdu4VR4)%I_Lsz`X_7cGs)6}K79noa%I<vPB@g`e<U1};-({@lm?dj%R7vpClV&u42df3!X%((3Sg?eodkeFpHSDuzKdp^;wl&BQiUFV0dO21dqe4!Z>p4pvQN%>oq^0avOa#yOG5xk3EhahEk~S&3^(B@xCo>;yc6D+&IZ{QOpTZ^b6-^bg+<f2_`L-=K_9*XhvxUDK8DT?N4<RYBEz4N7VzfAHY5}x6v~j7SiK+$)Y9hz91eRzlj_rrr#nA5l$exWYt9xH5-+e%QRu4g^MzvZV&6H<m5%Oe3{E(qN?_*&pA%69d0ejh3E>WZeH=FPaPo=X0TE-u>p?9tqm7MS-!sP<c!F(z%obBNS-4B5Zuh*gyYa=Unw10K%10t1uVBfQg(P#?t{Dgd{S5+ssI@sdE*fs%Mf=e$EhHM+VAWYirUctJv1t1z@0PPXE+e2bzkxJNRdo0pJ6hPUffQqyE1~~LSBx099T?d|LkX5){tx8))X;g9EbkCfxR`}ds3!(XngR>0jd=Qm|>ou)XkU^6$G-M59(59rE5rdEsxy)&}^xe-QrjkqN?=NGBC|s!k(~A3zN!-vQ6&n5cJ#nK4UKpSC_nxg)dO`HRLBz%vW|y+uH!~5ORfk-=-vwWOP%|rKAmf)BH#G|jG}$fAT>!{4wH!+*YHZ?&f$6E6>K1bPYR{WT-JbULm(Yw^qbUf<q)nO7%jqHFjT&7#Ol>hdfDijNffJBF?#C$%BH8&gC$O<OD*~2Q4-d(d+MR<IBUO3PnJ*@;kxj(?EQ<nJlD)c*Yr10Y4klTSY))kX;S|2Yn{k%d9)h;XeoW1*^XLX5C2C6}XUS(@!Mq3~=XlFNQ!HW>o<!Cp>6@mH{%wRJHH$i=y7?1$4C*w;`@%UAaX$aXT?A_!I9i7#lGXt)BNJJBuC;cE!?<rg&v1y5JJ;bOK7=xuk!TuT3gghw#lrv2{pJ0yzonZm{?y4A3zi*b*uM#5KSJr0IyWq@XTwYPuz6iBl@b9ml9va~dFp4VrV*-)HXnJ6oVU|c7IhA1;_aDJ2A85bsTn^K-~h?N7~uy4B)6%jhz)!$1fj%TjVp5g@c8u!$Aw~9cP_k2L`5;9h<d|QII|~U2vMNzGCJ3oBTiYhT^vf@Fzn?V?}EMxx-%iT&+ZZe7s-g{_mZ5#m%6VJQ~3}eLKv<lI~AzZGK>}<R|mn)6o=aAghUFY(g79Vf-!jTg>Cb9NIR2n#xyX<D1qP=i*5j~W2ak;cry*Y|K(2xO)%HiI;SAtI3cFB84M<eKNgs%5F)sE14dUQ(t)uO7Ps~6=KjEO$-w-YE;T0^ZZkHm_LF0VMpw~6^nf~c8_}>4)xl}DW!Fp@IWvXs0X31DtFck4l7>P_rL!fh_*;nq0({0StIh<TF+){~mC82K<JOctq!NA4#m>kAJWWVPdzz*0!oSZL%dRdCcABw7<Yr8mN4f;jhL8YJ>9_wnrklii5K|bzD1I)Fp#pOo68V-tYJ0%u4s2<HV}11!Hk2eRO|}YDRWO#iRWKLy_h&LIcq0aL0y+h=#+492qYM|U*@T4%21M8=)vmx$8Zfb8=ubG3PAQOk45^>dbPK)UIjM~<0H=P+h~^@16sg;9di$lU;*d!(AntC{trS+o^pm^*zmMfYV}D4NRMOgDFOw-yDmfR#=1vP1EgEey+a_KU)S=*udJkTntl#;lrm@8oEtQ)DY>`S#(wbd3i9GZKXLU~nH92r+J89R?Y~|_<@poZAbZwu>RoKk$F=_%6C6R1?4>>zS<Eo%KRXD@iyg9BG_rlY<U28J2%>$2)yEF{N_;S{U88-;Cs|WNB(Wm&r777~V1P~LGc|f!>97s4Vcejf#pc{y^03w5euw@jiUF;A2Z&49Cpj1$S^LUK%!s0|#Mv5txu#u-oLOYAFl1vT~rrleAf-?@#SvA^h+X-4{8~lww-D+BO0Z07#%OnUE=;1dWRS-BGef_@+C|nU@_O+H3TUZ}07UkU7_4B5xZXks1R}{qcLz`H2U1$ZjL@|hD@+F*`qcbh1WPnD}F@Tlx@**5s+zbCEz@T)%M|=u~SAr2DhvZKU)Y!Z_OqTpSDZ3ZCuB=ADkY2uNHAAthxA;t*oe3lBH(8Z$)xnjJrmJ3_qJu(pVAzuuZe*=mx$A0CYA6V;Uxh4Qenu(wa9*&o0RS?XW9n7Od*(eMlR|EqVHQ1t23k_H9Ncb4FOiT!EErNJgJ47e``Rz6>L1~KhG3BfifBcgg3GT@=(eO6xu|m|fx9=EGG_gP+F+70jJpzrI~+IXfXkM^l#pUdDAaHp3D8jwG1Vf-zyboth2X(>+U(cwRSEH}4s?PAifkPLNnJI!1U8jH4nz(47LMJ4?d0az<BMEY)<zCUQpwQ(bh`*cQ|j$olFYFT1fB<IO9_p?auwB{<Mh}9UD^SdX1`%sCh<DHkis^crb%Ck(X0VRpWUcYlUFIkk#@yvK_{~+dIkCpo=o5-?q>>o<|;WE+iiG50idI>pg|@W@#2nL(7;&TBO>kyl1)@-gOJ%I$Kt3c9n;{rcs9Mpo>u)ZQH8)8vAI4zV7i7ukc1$*AVues{&dQpAvNtm?2|f9@)vmONd7N|A<?~S{YUXO>rfpL?3Yg$e8ga2r?z$QalRn%^H^U32oex3EXknpJDvw0A}Y<$Q|pss05WI8!X*3hEjoCIqK$KVbs2Y?^1KZvx2m(|Ks*)!AGvQX2<R%C7ruq9EVWvy*FoGvdRY#(^-C`i@`L@=w7?TTY`4qrffeo}P0B*|V}f*=Y3dEE+_muca@RbHnOaot#)%R+MP07(Tr)7t3}_QbCd!n^tMJnU^j8BwKJfr<#Y25H^*nDzGKc>rRoPvSu4#=*if_=Lj#2@5Q)5V!3_R2+?ARaAo-WI#?}bL}w2WQ|;AqnHqy#S%3)*a2(Wbz(N7(9F2~+Ocb#2Mmm$D$LT%kCE;0ljq!Qavi2#^`J)>#FElq<^ek!IQB(wuV|HzPzm&9NV|_60yWpv(&QH@ycGEHDfL#m(tapdb}dZEiMN+sN8_XgKs)2|CZINPfazeft2jv^-3W$y6{QKYFZ410b>Xh{%zqI)HJTf7*Ul7qRn-*nqxjC?h6y`#rR_Q1XZcw+Q#?1Eqe5P+`nP+&`;XdfZ1lV`q;0vnyp$r?a!wg^|?jn-5|h@~@o+vEh05{S`$sl#hsH-@Vm}GH%)N-=tLlUFiOJnzMplKDr)gVo|0yS%`*|RJ>|PZb-S{p>SpcZVPBI(_a^DvqQ3zs~mf9vJYHkb3Bz1R__$bT(Lv*9O&XO^4s5ykaDUe&!2}?@tV101ktD<e7{HbU8!6OqxLeKxEdtm5lY`!;%`b7@wpdr3ix2i!uSP6W#@H>G7RYNu8II(j^M8&nBjQq1-VH2Q~^+(WxotZ@u<fkz%hv$@BH6xuOc1emoPUw(FC_XstF=kP8GGwPox=q{m`-nQh8P|`dfl_tTf=6q47*7((aYNmJ;z~1Fran-~>s9evlE2UE5q8k$eIX&1wKKmcFq?P=z|_8NDJf1Ur)3u*AJE@D@uP9lct2q~+dlVawR(UEVqt$RO(3fa#G%Qb|XZn$;kDx1{{@Uq0$pB-zGZi0j@NWGzCyGQmssjJIMs>Id!xF|+)qjThBs;fJf9>y8oON03bb<mm~W1M_n7pD`b`Xc@lDD$?LmDG)F*y~1~kMWlqIJS^E1>Lt%Kx?OP!Cu#vXpajfP>Fcd1v@YODHINO0Agu<txTlKM`(Ln%0Fg-ljvfT^$|~gm6G|JKmYG`bn{e!k)W<zDneRHda~pwll4tXqgWpRsonzZGSxNE=)fp?yx9dr?1>fsAy<r&99w~iS_+0ZPkVX@r-w5wB4wE_{(|`SH?^$NLGogrgIHq@EU^d8j2MSy28~xpMpCi2&mQvs8bj9erm5iS>Qd?=e1G?g(IG(%^7z(-Q`wcjE+fcZ%l=&i?qq_Vs6Z<cjk(Q@J?LT5x=A&7X&{BKg1q>4--6gQb`+0jQS(#op{gs>qh)O2l(JMb-Y0z*)Kej_9+yowyU(t7<n}uaLQ)_@gtA*uDuT94LAUX%Jhp1{dbpgzy;T{V^W@~*JL^2Z7Y5C}*=Zx@A-xuWLz&4!c5NZ@Mr*?fZc81)M&M_WzJpu(BocQ&mHA6rUJb7D#VQIP{k|(27&2s+5jTREG0Di*@Q8Ku$6LkUVaUDW6TSyhwI)3!?B*Or$j`LC$quIra+R2(soD#?ISMx#wqKqa*iaBsHkuMAXtBi7Jt5Ii4_HuKZyYKw_h?#Tq=rox|W(0JNDY<NqQdk2f0mmiFGis!Nkwejs4k|MO2>UFN#{1!E1JlJ*;i&%w>H;F3ojY0ke2&I|kLH%~IPSwlCi76jFUo3$Nw@&aHe<_aF}&ci|2@fTJUAxV!}xF2P^?bq@8|+GfBvur{>iA(yvz06u+VB2spZQC*1sz|xE?YdROgw!Jb{H`23q>gWR#%KD#o0NbR}2d>M<3H)rMc3c9d6H<XI51qmX!pWP?%ZY96C5w&+*vu9_T!0#Oq0auU~B3)n_<U1K)37Aw-Q!TKAiKuKm1*i$Xt#)?wgPl3BxwroU%%N2AB%!=EPE;u&xuk<u0a0dsmboid+?+N9LV#ACsmJ0d%MB@!*@sB>nl?KwHc5;~e!I#<z(Zq&;U_UCPnA#k4S~lBfaLOo9d{c|xkUtVFse<+b#SKnfj8@pA3I+luII9J`U|;)&biR)qcaa|ckzV=(Vte$$8q(3@WwvW?4im!f`kW#`sF~ubG|k1nh%=YZgpn~Qmiz*3Z7={T#a9O5d&xo(G5JR`)RzcSmZZO#hiKm9of=l6Pkbx8fN)yp91o2mGl!vSrwb9?|3iMQYAaoQbj~qm*#nGYFo;mo%0+DNk|^9<2YXf5a@l)5>dRWIvZgp@F(QaJPc9yo#I`NDfc(!<+wt4gS{g}wVS=baSrB|hUukYNQgL9wT#tf$na9G$lhOu!BY#4u?`m0buv1?mU<;_?6%g0S0Zf#|`>uM%-b=8%YX<RbndZldRG6I+6<Ka8Oyj;*qwf58bZMnZv~~G_bCIY-Ic!lV*67)Xc$s3mZ@-;hEmst&mRM!fS_nhW*R;{_vF-BFs#dDy@SLzunJ1gX^iOc~CsMfR5x-l)%K$VQr(y7w;~sPdyQOT|>&%zwHg8W`FStJOn?_?wgO!=I8Z1DUA9irDEju_hR{);iV`e5P5mxoMbQ!q)>tkeTae4;v90SGXFJivFHb7n$d$(D!1koiv^#EXG3&uDy$c=J^vx{agwEgLJ6Jj6f*7QsxS^ivdpkI02xUaSXq1xPOlx60&x3-_$Ryas#`MX##k*;z-Vd)cQ_pLB)h1&1;Q}r<S7CE2PTAaVa=m=6rEz1IohX7_Tk1h~-I<#+#Qcr2|66^cHLIPclrx;3^_>hv@dK;^Gl9V!~l!~T&Fx(3O02Od5cmQw!jsUE3|M`Q`_o+%%tE~&6|H`KfS6gmx)Ta&Kd(flDu1opOt5HVj?4W!J9qx-VKG~sqS4GK^Q8m7OcgZfl{dHUVzrTGhzoC5k?=TfZg%U=&I%TeOp}-l~%Ee7jDFb8We%42fWe)z^0aAeEFL=-day{oZra;g8J>56Ob)5$e4J6*b(BG@n5!QaORpEQg%&}D@9~-U}o&V!gx9oDI>pqPQ4*9-MwH3<e2VJY#_dVp_&kj)j8oDd&2jPp8rFO^WpDUxweGX^T@ArQ4L0`zM)8n=_<X1VnA#*o#l&T!#`xiXA{1fB^Eh8(J%~ywtelnU@Xa=0Z1)<;$mu%U&Ft@#kYqbxtkPl>&LcJqucbKcOkoe2_#G%w;z0b_UXxkAjNautIE)VVUaTqqjrgN>qA&aTE1E4@LaVe<VX1#41M7eVkapUa-HPoq38%lmkwq%fi(CAt!r8SDR%wdbOf43h?PVW>m*ipg{Ze+G*iYX-IDtW(w0Me*L+EgiXR$vqyER)JMfv`Z*Ah`mrRe*>HW*{<QGF4DagoOmBZ4;-6sio}XXJV2C%Q>eqr?Xg%N(<PG(B>>)&1+Tg3LL7HGEpbU(NEt!>#FKhucpr|jx$tDX*laztFExYu?KPIsN|g;VyS^~)vW*0iSp%VJvyx6VuvwKCWW)C!>cZvk%EFG9fLp+5Evkr4<*8Q9LRB0&NLr8^F%nr_NZdQ*zWvUm>Q|1!Li@JVBw)ODvbbk_|4mSL=w;bbm8Y(zJMdZPy}o#)H(`A9bV8e<9MUZw6tF*46?bHbuwO&Wd4j6KtCSmB}S5cw6qJEfwepmloECZB@if4W(Du=4~9zA^0fhf($f^`h8GO|E=;x&rB{YBTT_De!SV1{cGL~dSX9bQGu}9h6uU4Wqz&I@&H52knr0T-k_`-iUHNK);m~Fqa5sZ69^!Zj_oEsqGKKA(@P>rZ*R<pIg_>9Mvh2&O+lmUyXB2bavsMHO22bbm?mrx5Qh^K@R9Yvm!QiHJh=3#7cI|0y$#3)xBB!Gk$dC+`8^xgg0W7hD!RIv=D^6jV(=)tA+fyrK!gby%&T*+Cm2BgHanl5AN^6!xV-VJn@-@!gYMeiqG8AN?KX&sf0nO&%nk+%<zkaE@-LYfLl;4L614(jDXxO(`&VUzl@!7HNutV`x7@Rcx23<h|yT@pD^e76%SDep<Nf7TSpds?t7%5A+e~}&RYNMAclzj%#PbZT-nIPVP<yP4GZbPn_Kess5pi~Bf2*++EUC&*Ue#W7e*f0)T^^Grt&$ST^Gi4@I))vM82DKVa`mlu$B~kFN7x4Wd{k;m`;WQY7+${4Nh&V)aslnP|;A@_TskK#%g%zDW*PN$Tt;E7(mF~1G&6<+JXaq65Kh4SktpFfw0#vqd!k##8hzlUqWC6jFOUE1~?Li8NH#%YNNU^iFRRXdR1iepYo8)@X=9*dIq?q~?u+=sU0|dT;K$Y5scBwlo5dZcl^UNe5Kv5|qxUFoyqM#CM7@!+LOopK4ocqvi6k)54OXzJIpW#mRdbp|KaXvf`zKI4w%I&Xu7SPv<2ADLoDbeV%5UT<f6hM?$o}pLoiM<RneIkn{DjYL=dkDWPbzc@wQ?AO04sHB|kq_wv4?iJ2Vm-hAMtHm8)Fb|BaKVKj*me!Uqri5c)99&7zk|b_ohR~UDxZ=TR$wI>9x2#5c$>VEzMfnF+BYMjfX3EWe|u&CbYd=>Vg5@x;KId27xBXEa%p(Nc@98teI?-XgIrMS*BJD;T<z_0-UQY342RAxp`gZxUKT5!X}L^_KpUR53iV9b6<QPEk{RAPuxVy6wC>HYtqb#v1f@M?L52Q#<N0c*W%SS3sqUvk(%X*--{HarG?JM}6I11)S^rVwM8yu_Y_V^r<y%n3KvYU087OYq#z>W11G*t6L`*snTzrLysP|GzCWb$@z<~rNFl;`n<0gWal*9csiYea!@KA40>ly~W8fSdA>X=A?zsF?z0?oFtbwY<D=WE`@4*c35_HzCKgt20>Jp*LOS4u^4V%$t?P@4!&N<5-tMLz5j&BeQa^4^ML@*^nSKysgy93_cag01%<LGrkjlvs(|Db8AvI74eCt)hnG8^PDCvsTk<8d31SqP5e<(nRa2Hl_Sxem>qA)vSgO0PzFYicFK`0f@~e*T!1nL~DycZmrDX^fOiCR7%~*>RCunZLC4^?;<X!i+wR;n$6qHP-MA@;9orosMD5(a<%cuzofBbxR1<Ux|*=v)XetIrfVqGmk#Qo+J*Ti(uWw=?^^zNJy2IX)VhS$t{>COC+WLcSXy}9N3T;pw*9isiS9DU82oEIQ%5rjNEg5AbCTiK#N6ur5#XLET?mCj{|01Q`-vT9F=HB@liS^2ku8{<06*L3c+WF{VERm{bZ@aEIh4mj2?&w-Z=h`BBOCZiiwr?cZI%(5cXiew-Knn1SpcXjIf?ydE2X`s6%pYR$9x=Es79rV!osb4{kT3(F#$VPQh8k@wiA0Coq7fxY{yA56yQMxs<AfAcvAwQBN$kW66j#BAr;1#K(`1D5KMp}9Nm($+9`2h!ZX~hl<~W-oHnLaTARPhw3Vld8wT}i#-<R8%&|=BJiQOyt;~eC98#L09RaWbeW#*Sy5MdzsVfiGSq4^KDoEc75294RcZ12?6*F40^so>lRIwP4p><BmB0x4Frb%GQ$x=1gumFACkJf${-~_Jx%!^M+l}cJ5C;s-LL0#_33D`RiomEkMyYs;-j%<bS;1O?sj7&vqs(_%BggJ`0@qv38HdIK9t%h>tlK;PIy9k7jX0X~=Y&H?|>dzHhrElbWgr-iGHOGIwV4a(RH&J0JnNOK|uuDa3d*s`bn6KHVr7<~LQ*MZ{c9mimh?wEh&{fk(lIMhf@*eCWlv4=-dYvi=_QQ2}P|twv#H|<+tBk%x!~i9o)^x(UoS?-;Udya-!<SIue}IZoF6Zvi{je%|Im4ZG#>G8`g>yY(wQk*<DZtZUmZpOV*H<s9iO(b9A()%och~nPb%o7bg>igJ5;^j3t1O$Iy8UeQ0CVYK98{Df`9o+u$-f0c(ui6*>7Kh}Rv<bMo%0y|b2Wy9=bJ3y6VB!0Q_Pb#gCEE1PO7VwAzZWGZZL`^G6=qGp2G#Z<F9=(xW1o1FG04+xFt}YPo9LU!Rq{WpA%w6*OC8y%s7Jhz5{@l7rUsQLnv927<C0{l?>e9;;P8$gbV*K<hsRM-VNV`w7Il!q2rp#CclKn2HGRvGGWBJN{95Wr+FWTdRTCSVF89*ke2}z{~sK&fir(@0(v}v<LG?+Q!8cA(EX432OI1EuwQ4-wt;6q`qGAqaJJXL8N`w!E*wLAp(`oPMByyNp;OSiD+z9%FC^ywVvk4Rr#&-sh4b2tc019+C?OVyD^Ko050%FEKGOfmz_)fqCaa**mKP+Maw;ZW;i+8fSZl&q$;po&UF-i=^m+7F#^my{qX{KEuft|4X?zKkREX#y17r^Ofv>cX>~m(Fgtt&cw&>sL72qwrj~*c}C#VkC%W`##UywgU23?lWsvrJjgZHyMBJbF{FJ(N8^>TfpP<w%00MN3{FKXI_!GaHHd}D}wl)X$99FxbiEHb_1dE#b4q+uHLng9weWVB1@={ERxl?P5#GGty(7wm9cRe_=tYfuH<;}8GkiJBkDWU_}5hk?jm>=<;nCP8QLSp)^dfu|-*HkB<7-k4IY1tzxXt}8s@-y`OH8-ITcCR1(~=az6B%jkjJH6F;cQ42B)EoWR=XJ3f8Q~69KX<+HqmECandlK&cq0!4{7w%8MBzgu}1>LSfT?u&z`!NW<Q-DMZM=CiuR&s7jycl;R=QFa3FZtX3RbfQjz;FTX^F`(HbX1alZZ^aP82Bv^PyyKYvZNl6cs(j9$NZIYN#+A-ZJel1v!(#NB17j^EPE_k$F<3&>6M*H>`^HDcA-7K@>_seS|u(iL9V5B&&uH5x2*uds*#-DqCOu;90;_!re2+ao4y>BD+oxsLn2*}8e!WvgNoVnx!aZvw&Bb|;dA->W;JymDx_h0B2S9@liTV>SFSk-(7Ls!Kt`R{Lwd@-vuo6jS}S~;DH%+ADJ@5`oR%peE<Qr=QiXPN$7;SD-NfSHRylA&2s#~^Z&7V;@hXbC=-VdJz#M2pLaLrdwA?3PTKCF)lXn1Ju&_7~0IgoBgH`)KWQ-SNH*EH}^iK(4H+sfqGLN9ZdKetWz6dD{To!=C?dpsHps*nJSH;j5zet&<l#HONzTQG@2)--((}_ZBNlE_!G3w0~rj`M6j8Vz~E)=bx#SDrEA$1KToJt1ZIP5);3;_?*xb=eZ<^V9PigMUDu=a@w{g}u|Z7zr~gkU`erm_`#oQs^>Jb<|nspG>R`|{%IW@WO`&yQw=zSW?+_kzaaHEgz)u{k60zt)~(!O-a*!)BRx*hf^v@-{hWz9%q;xPXJ9!!zXJR3RistZ2ccfP|-d4^^6}=B4oy_-G+|=HDMiCTk~Kwe%wyyG1FEp3VQ_;j8zFvvtLJXwkTvV@S8@mH`ubvC!2J=ogZqIOcD(1dC;bqB$IBwpkUtk7SU+R#F01MU@e7B?YTvi}^BvEt4rfvv<HGl*Cs|Hk)cKkZW^`N1gzV)?EIJe>~=(=l%QE)XdU2EZ0t;J`O=MF^>7o!T5I}Mo-bG^E7AdTEaEjwc7#`ZqFM;t+;y#NNxmYIv<QPtl;A0Z4*8hV@ST68>cqJ5KS6iNSduUPBz>Yu;7In#+w6v*{vBV!v4Bm?xvKPLh<<m#Qw<?vFLvAoG$1zJ!qm$MArFQ_QJ2aH(7J=jOK_T7no+$f9CVp>^AWETO*ga&r&!h(zw}PWa8s?H7K_M!?)*5nQhZD@lB3fkR(o=0XRTDgg?w$72VoR$w7h5?nU!xp$5++7NL0ZS%v>#Q6vi$<=SE>=C}^d$3-}{7*rRD!y)VX6*Uj9p@DZ;$s|cw5(C=?n_nsH96MoMr(M$Vt8~OHBe}|~+4M6pUL1?oJRA*(>@#@ZG=AI!PJO+H#R{lNdOZ*`*>dG-4lnBBt#~iif{OR6FHGEItp<bqAF>}#CPwDG<I0`3Kh$qRWjo5CK}F5siUNq4XT|Wx4`%r6gc&i>k`beV*rdf|ROm)BNO>gBO@(Fd6%5IF;te`VkDO9{CBMNo`XC&*<}EMrQz&(izFn9)Hs~1_0Cmw&*QVq`xfTV!DbZ?ks$zJ`ES4ybPwyU}2gMW=%3)9ysrT@VyT=lcm`TTonbcZaNcpve9I&o`!Xi{CaMQI0YVAT5zR{)6OXw}Qta(WaIopH5ousrKl$IF+&tj3e-YMAaFIa~?qOQq0*JcPRs;^`_t$hRG8ZC8+MOW72W^ok$Pk>{a>EfzPnin5pNCqeh0-fH04B^IqFF3VChabnkm-{lw(iC#`BdJfWkA(abybw=dmJ8&A|4h0eQB;BS>ihG_q`SU33MJJ&2uO{9Bwl<s{6gUOa<5*Td;kIuF(4q(Ht=v~m-&C5ZHj*5z~Hz9!}*Q_0DoA$gc1P90f2oc>@Da2n8jP$s~*VROSNY}S&AR-TV0!B<F-b3OA7iZ_9LOEx(XB%SsqQ2d*~Cva~NdrJ^H&#A2Aub-acLb=ZTU})%li$fj)}wP@Z1lG8o~Zht0t_?u>#&k7+d3z#S9v=+9EN(2vxtwFc1thkkZ9G{vWMfo;O8o?mkP4=uIU+NW@tWTUv(P_=$K0+znBqDkshQTO#!b%zu90)?}z1D<WhLqHI~Ac6xDfj}G&2(u)L^yUK@S1#sGYWDepH@t^Oq~k%{1=Y-h3w}K`!N+1`7+SQzbp#PnNkVQV7NG0#!!=ibBe*mA+14z(F<!eRiP3`ZjVmO`oQaL`RzGYR)}ok=<;X6Hn|h7LLO6qIoLNA8^ED*|fKT##B8n|T{lfyMhw(YrOm?Q9pEm`!x=^}N?-V0BDhEq0o>l#<P81#RE6+&_Ms(|M!U7}D@FHE`3{Pbku9YIB{$lw+d{J&k`%&4fe-$VLv)(;o^q873sjGV{5*K5X#hrNlAk0#AmdCHS2w;Iy`U}d^tL~;z*#uhznmNn|_EGoA)%kL6CwX8>ByObYZFeHYE%;+Z-mk|WaDb_qkoweHTV;$iU?2@b4)<9Hmc8<Ad$Lm9UydpwzrjopZ!gUCPyL`+SX{mR$_wXW;O)Yxi*$`Uks48z((^^bBLm0xJ^3jPA}|mgIeG*Po-LSpPtZ~=!>_YQDa`bnpR+k@?9F6|-i8&htYCYUZ{!vv^<VW!iXP4inq(=MCDRck1-_fxlY2N(z?I|`xT~cLRP+i7?A}jS3g(tFRu-jM?wH}+Ge&?Hq=+RfrjR*N1E#Nokfh1+9M~6EpN{QYdA4(fKVS0jNorQ&Y@E!0mo-!>FN2Q~;V$X0ffZ5@yc<F+8M)1W9X~y$I78I(L}*b>FD<Xo?=LYwl7TRE0JQRzeGvWNsu<GSWKZ_BX?y|Ch(mJ<cZpxCv7HMp=;Es+L5-bPar4gE=J~@}HZql2xC5oHZx}c#7Zsy?LgDh^Vim4OdQi%tHGr!OE)x}Z(C{xJS27~|lpMb{d(TZE$=`EuW0-;vIcqlze9P#a(K<mF$@klCeTtuE6)I7)gXq#e@+GPETVghaC`Ui{xEg<*$7`fjA5&A?3|3Dk)ND1r`}gkX5^rV#ZKKJ8XG0REXQ0@P^r@zLPn*d~DyEg7ks(a-<?@_32M=cxOmG@40U-{>o9uH7UgasHpz~j0I}w}!O^{=Y9BcAH>x5qPu>Gn=`0s;X^qdup^+IBCoEe32po|f>Qt3hQi4tGLby@sZ`&_iN+_u4!Pucq^`F5?t-9cH!E0<R)p^j{OHUn4wu@NGi^c5q{%YlJFGu5_MDW}EYyfXCYAU_#U-KWViB5l|WCAO-GKmi}c$k72|*cVvk5Y08BEp`O9XPp<O*<P>Flf@#y8qDfdl!Uk_IU0i1f?qV4ivq-qa+Y$e;c$p_#P7rsD%pij<6lTGr@TGH@B4+a3L9ugxQgn~Xy`yvW_(&g=VqH)L>+5E3UFjHi8WYiBeZzR*!ol6T_h+8_jcagpKyaRIB#R{6U0G?ba<!4h%vX$;NKzdF2^%yzX}2?(q^%exMUq93}5c_6nS7Omy5YyaXqw!qzhW&0adICDT^AeA9>wqesVQ;`z8HUO4Bz%s<f>`1?k!)qUL8sxcfc6jJc^&|2j8Hiv$y)2PqM|651>Yxv+r)*$9V3FN-V4W(Brxq2t6!CPKTys25wJ8szuSSRu0Tg5b7ogg_1KvbANn!GX<Q3Cchx^b=6d#Z<p1H?ZhgD?JMVD!195=4`#+w%go;4_JB{x^Ad@I0F+uNBs#c<jhC)gl7?YrnFWNzJ~dLCJ)h-MiZ>6V>*ee5`5B4qNtMcVQdMbwhA{%@2~H*ubj~4)*I}{aey;20|XO2w&%tR#)Z&a-AvC3BCe&hR~8wSwFVM?y#Z6@7{Gge1*qJBeBfq&%=`jWSSP=tP3+~_B#{TlOwlIk-+Q=|k~S^c<>7zrwX`w|tOt|((CxEa&=x>i3>=)RhlZ1}GSODnxQ2Ii2it{%bWc+OEuJQ)14TgxIsh$kmYgmN2CE4@O_fRt81Ob?O$T!Q4LRW^auMYzv|1E=RsY_2g|Hdw(N1}kdL-mhLs`)i!h2IvWbhIp&D{!`#KBH!dfYlT<4}1P174hgU5q|P8!1dZ^Mr#xM8)8Gsn+7r4BE!tP&0Hgy;+|h!VvO4=Ml=phN3q|O_ALvc$cIgT2;}jTJ-E5F5i{nX1?g?Nyc-VGojbP22FWCXKes7Up2}%fYk7h(kAhtT9w}-n`p@%`ik#bX4Kg4hwUvE{-QsS&z|CnZjsc-03DZSzKs4BE`LF%YvHcb8t&B;`Q(6>iz=Am;}|*f>q%0}e~&2M&-i(Zq+wVvO&N1q2MG>kB=QHP((Z~~sd=GGgQ>RS`SB><JgBK*GtB37^=wIH4dZjRU_u0Z58N3K)*!VZsfjV(l!__I5c+crXnHukjl3Xj__!1)d|#pGhYhtkbx}pflzXUM2}w2KH?kolh03!AC+aDBg*f>DQv%S1Ea$dgQDO@cJ(sEa9?tvIVu_RtbVEXM=>Sy3zdDFIw)X8*{S}eP+qfB_hcWVVMT1=LeS7?*_G98~AphIMr`r+eKu|AJWWv3W^RG)p*d1HU;rrCsTQxsD+0Z#}cF)Y`<Ljk^Kp7APj-vnmPpqgi-sol4&we+Cuy3C4xFN6eW3b%bW5~%2_b)kO4a*HjfO~gtSjWO(DYodZs>q6oO?8AGqOlbD7FATKMae*yHHjhzxt!4{kGgCdVWFLrFf#IPw5If`>m$+de3=$cC4>~h)ugA77E;L8PKY6zE4D?4K!W}w;wg<#QDtT@@^NA_B3pwA6JN3(`75<*P|K!HO7uBt;qRG2Sur+1o)-gpU=gz~GD#wQAqf<8Lhnff()?d8F2u$mfi3r)=h~yloSf+t&B7fipycNP2SSV<eUu>G`D*YP$Uvx>)UC3txre5ppm}QjIm4C*X3uLstQ34bv?0UW>fP=_1?2(%(O}9<K1~IoX-ZC*lhT(h2#rG7-x(0yIwxX>;JF(`tm5QAf7?kj=qd0sD^4KCbVne;*e)3uxzyKB?v5wlUs9T-zE@|q4P{g652;)H4$hMJZswGP9x%aqaKLz4wbYWvU=i9xEafXu0rQM9&*g~&=HZr-)@`n(V62>_=?<&^e6qKEi#v32>SK<xi~a)7wezUyIw#Yaglv%h!bG>oMwi*P>L$UVjHC_+LCh1KuxpIB8d8sP`hYun0Wq@|yndA-bb<+l5vL-MAK_+i66Jkf>I3O}uiGADq+1drdmPu<I0)c8>ZfxbZg{ErygM0&%!(_BP7F5%Pt9wXm?ifplz1>VMW$Gz3dBy`)M&dSIzo&6vT%h=fPkX_c&0?O1;IKd-V+V3pLF01-|knjI#dC>f>DQlURdJ$;7v4_|K{ma2_+XilP2a*(4(UHU=0o4AgnT~RG-ID-+4aOVp=V^d_N#VVdvR7D`3bzVdOS)v^dJc9Bb*klHW+f<i;1VpsS&tCGSRi;u%kIEZ{Q{Vu@v9r{yE{<@r|jKA6O5(l;)tn>9kzgn2&)<({tkAW>oA=55zoxysmpIUaQ42YCqmd2wsg-I@3COD9D!YgWGyU}PA2OR5&DFK^=B<kfYxk8zPsCa!-Zcjh-fcC2_b-)pZdnNs*8oAHKWgPJ8{(qe0Q6$C&LMw+AKMC7+nuqFTZK-|Z2<@Sm!gYgHE|33g%*D?1%*seZEeoc-y*X@jMJbRabPlPmo>_yHLC&394DFr3_WJLq-Y}1QkXyFn9{Tdp*km2(D{>JXeCKljMv=mhxMQ5o29X=BWsoRjME)bWV0rt1I-{n-BV>lwnP!Mwgd1XSP|6g(Vp5V5jq3h_>FmWmks$RksB^-*lo%Y0G_%QAc^ueWm&23F+;Jr|@4Mi(Rp}EU)2;@MjOWNu~ZeEO~Xja}Fhg)TA%CL6I+yVvajXm#^-@T_x{VgbO7IVlih1l0pbvWO)A*imVp@Z0rz->N_Fy8-3wKUtfQ!jXCkE|hM4R%|>;G-e)G0}_o=96duo!NP?zH`#vkxV`8SNy<^t`&2%GeMpe`TiXY+@sWc*3U7&dh$(B%`&<gVb})9veYST@!78ONc2|s?qUR}6wwbjgHW(bzb64`RkC6vn}{e~hiHYkbI<B!EbZ40r4V{$`!`n6!d@Uo5xE`ZY!sfPE~NsTz|p(mR4&RjWR|@fzKnKxP!e`*-BIeI%-Ldk5i}i0v{C!AYirFRKIJwRuWO?({1_2Xw38}QYbdort?*eEJNzI0OX}`AVyMoj1VaP4I7(o!+Ld1nlB1J>-Lc{;a`T{0reO(|s#F)UQ~grN1)Jc|-lOnBcE5A32PA$9Qyo-1c5F(vT=!{MrwIgYQnG{8fyVL!!YOI^0YjU3R255jRzY0GW?*T=Ca`xvl&&aYh{hfJ3X(!OOGn8antrns*PwdvZS9|;mOJtjvx<~99#Ii9))SxmdI8>}8t;h>I5hHh5sNtEX{p83%Tt?NpU5sAi39rFf4u~bPKN{X$`|wJ_jZXjFGW;yJIABI7g>`~Y}Eo}3lHLc2{~l{dfyEA(X{8^v4_c&3vYZZhRC|$ox1_6tL+bG(>3?ifudyJ>lV-pwLt0mZ$z(toE!aaQ$Z7tb)eTJjSGQI7$awKXwZxdpkz9g+KHnnYLz)y>Q(5Y&zE`KrPCzQU8+g7Az_GI2VvcckWF}L`iA=uPIlCa5TQMw_2!0^(Is7e)ES8+UrE3TUO0~OMd)7LC{<zQ`|0|UNo1BiASWTHRa)eGrhI1jEZ*5Z3JI5~f?;ge=s_E4uE!_s3N-)lcL=%@jK&|EEXT-RoZDlQZ|Oz^a`jtY)+%x21hU~FPK!?9B*|>Uf;*quqL=VvvozvqIF%za(2Zf!%<dibPxXF-LmJ^zj9%rVS#OIK8agbA_Xm!8TQ|+JCH*SQlX!Y<GBSkhcz?lfMea)ias&&O%>Xi>B~d1$-8yYj%H!6iW8xGNf3+K|M-VoEz!^!5gwLs!&-O&5IHnQxR(7l9>{#G&45T##>J@1*JrHY%+5klW?(Pa!+)aQg+8+C0^$Yz%RoCJV){53J3@<#p`TlP+L#qWezPr17r{tF;5z0T47ytl303Z$n`2rIIFZq6=PIpJM**vunT3ofz)rsSMN-Zw?{1p?P^NCMM%a5}8>k1W{$z(Fp#hiC0KSw*APB&H62KNm_2WGjmuwpE188fQwrnzqFMvBi+wh0m2jg6GaL<-+nC?JLO9a$`sv-8ytOJ2WUgqi~<aT3{UHmne$(E&2|zH%Z;2jzWhcMg#FyZ~zG^V!hX{Li5W!$>QagdrXvM7V$fAPj)e;Cc{>u4RXwYx!Km_kKnyT_z+Wb?9Q8PdYlGgzj|8kMERcq)|%g5cYfk0mAuI#wpw9Q-^WJr?Y=LC*?l~UHl09U7QY5_p%>#5B{Y8Z%RlzzVAuplT^NY@ip}qqx5$U<)qK2OXsmj7QX7oPVi`0YL)-Wde~JZkB77E+Ek1Q64jz{TGZ7dgB=EVzz~$lLlnsfvlvDxZ4o~8qe8&vYEUKP<HSuKe3EC4(3OMn4h)9pa%dE&jLDGE?4drN=4S2yivqg)7?(Z9NjwI_A?f^O!wD(Bi~jVv+1|1A=$Z$GRglSQC1Y-3g|Mwu)nHthc}gA(a6v@i0t}GA1Uy^_#LBTU<X1KP4Bh_#5j-R~fCw@3G))sv9<@a;VTy$R0Co`#<1p8)pQW(*sGgCQlfi@u>c<p?DA%ag%3NXn{kOKvb1hGmg<n+)hc_Q=X!lBPY;d<fB$BZ2c|PoX4=qUrIRAaBTPBGzAIR%?W9W89NcY`y4>FcLmtdOSQ;WB1OtNq&{dcVz4XF(7bsE(@XUMXc@%+_0aIeyH-WSzDmkD15l0FsaBQqcnXt~1Nk=XwT^>z;dPdaV<_xS4sbcpC41cPueaU?|qEL`k^VBhJYp(s$G5M?aL#~(4@(mdySwv!O<Zb-GAF3dYk7&uUgToBNKQWt>~2S}rn7bPNb=!pY;hj;Gzzb7N{lKmp@dUw>nD^i8KOoa<B5+&|(pckY#$W9XdmodizF)am(;0_OjBa1_UJhfw)WJ9}kt?UA*;{s!KJ*r22009C5!UPGA8sdry2~W_s-Ha_adIfZ0$<QDl4sTL}U;lLLDF~<QT}#wWMG4s@X|}3m{<JrT5xVBo8Cs|ZF^KY1tadQQ$Hz0DL!PQkbp5dZg<UW%81-}EwU{FLz;!U0r-$hedn@VNgfsd^o1+l(2XdXD_-8jR2oB>jr|tMV!R>_S4Ib<kX!k$+l<y{lvRA4bJK-Pl$Y$)-2GYO0W-;%+msi}!7cKxGaUtZvAEpopJJO0_trq)F+Nc-Ctln;X#=h!WC7yF~2)<Vg-DCKEt(p)v56D7`Vs@lxUxQonKSe(chAi9W=_m@Wo=gaoK~XthmMura6MIeYhAE(f^i>b5opsW}SFvnW1>$g2?3{Ocb2xq<PuOSMOy6o?Yo-W0aX2{Q#aOqP8!8i<;br~@8}sbsk=A)4TE)|`g;k~C2xm{HjiV3e$|j?_I<-~4P0SlLx~N?n6O)I@gUTAx29!}LERw5Q%TpU3#k)YDh|17Bp^p$-Sh~SE-O3;L<;DK^`HY2)vc@HMKN*9Wpw!%tnSxZyGaD71p&{dW2-)T5wE!CciHWGTP9^$CT{VTZSha9M=u_<x5lx|r6o_C2E<}JLGQILqWK5HWhnHOi|9C!bF*iT^k?=5(^$@G0F<@aZms&3zn`Vi&rP=2gP{+zx8H&36Ea_EIwDDCP-Oo()V6`A0(gpFpThy)i?q~H*y`$IKq0k9EiuMXR_hdVSI#$qo9nU}R^cMFB?r1cu(R_4jy`ZTZyP&E=F)PCz%CbO_>AZ9^#)b@U$8<?ooi4Aa7nS)ajfGrMA?3WVcn}c*TLKZp#J3@Qe9h2dBb?v8Z*6qdWbdtZZDsaoSJV<>oue@RhJ^w>`d|H<3d%k^k4@=I{&P!~5BkD4Blz4yXHgn_X^$U$o6Y3{+ux;67^?<fdgJmQZ%dHuM+YU}aMpTx3W}F+x`Xr`Pq<Eb{)CT8=YEwLVzK_)OWBt~hutE{7z}mHdn}(Ptk3k&0ZyoEGrH*BuDjbq*ybgP*OW8`(l~)HTe?Rla>@%ngwW%+IJxFE9s2uyOGjgrz=(v>%Uw2n9l7RY_R}Y?IN`sE>*mkF`CfY*y6R_6f9~3Sz4&U^B#{gbmOyvGt{D$a<+>!6?*;V%4oP*|{i!XNJ^)_G%+W@`NG)-dK6b*EQtvLS8FinV9rfg<7OU2hj74v1S##9jkcHDNTF!VE{>$d9*Cb;`8B#6$Oy!EHa1@XpgaM(^!e|W`)q$-TzrzBX0vQ$$YO8=Wm2PFVa*J8j!deT5dX0in6G{q5o2a*95X(Po;!|6++;3xps`kBBP-UO;hIih66BX9w)rpFY)kFAo)nHuAs)0RynktN8%on^Dn9DRRn_2`7yBQNRxBE_13sd2{k+b;I@L~9Tc$b@Zf`S7=4yR2M`#vh8YRFm{4Hhq30CgisRf^WF1{z+KRsrUC+0<L#!fx3YC5a`7%}ry!s!=s|;%QF$u~q;IAno!MxML!4eQsSG@?LnFE|o(8b2u(rdD_*HD-_V7@UV7HW^qg{TP)TmYRNI>Dd(gNU4*E$NgDx!dHT%6;h2~wI6t<hD2V}yfmWef)xwnl506a^F$QBG^s{+`rL#dA?PJPCq%D$A6z^&n)sVU;qt-A@|7!dK)r~2*@6Ose*(Ko$-j5j8f;^8{W!?!>gN`Chs-#UCi|8s`OnAC#EFx!Jtt{3CyL9EkAk1<KWTDMDvT-cbP_?icmh_FQPH+s+G_Nl0$D;!ha8g8KJ$OV)K*GZtKoMyKEc;Nbz>meN8;W}i5Clk6D>+2>-w<D8BUVDF`53Bg8k-Gk8x4u#SVGGtYK@piGi53RC}KmivFfHH0U^&F6wAv{X{u#0NUGZ+IDz%F3!+`ESvD}EW=OXT<J0Xz`+ec)uU<YLCZftHiiBzUI1F%MjwY<HT-Z{JfmI@hzV07<5*p|d+Wu-&VKL_qqI?Lk`o;JbsFiOap=vcKw;mis8y7yt4JE}cO;|mJ8cah2QWy<V<eHRgDRs@`X#hyLXL@$8Z|?~2zjGds$0J=N8q_+fek|3&RQvC4m3vc?hc~*quxM)+oECzu!|d!La;{!vFg2lU%!=P0R#<eXotm`UV}mreC~!ujfPwF4l<(R0W5`rYoqC7bZLb!(Re_3(+GUV8o@jZih}x)@S+J<JDp0i0@QkvY>iG7m)l}8K*<gE@uPtM;qB5OmDeA3n&PAv6n+K(-7NA%aL922wKBOg6AF65A+FDsYF)UWO#*Hvq5(9;y*1oJh8Vpx42rd<)JFDHYs%kb^ukJdlBZVO~So^Gv4+G;uwc9Y5)loH`4a8?7-pc!#;8CSEdTXdu5aSN+4{86Ssu*aqX%8Y;A}lx@EI1t6`#X$}A)##UvAIk9d#ewV12)@{@&LADL4!4u@t)$|>Hf9PbYR>mIY#MGbeSc^=}xC^U{r(Z_2XlU?v_Ccy-CutOB+d%BzZhh=A(X8sYV(wg+iI|qxUTJvsH?>b(7w3U3;e#l-92`=O>adg5MQ%i`neDN;QaTrB#@{LaEaG04lS%Sf#uBLDzPEt9*N@om|+!fz(lZrA3F?RD3!F*Rpyx6(pvCpkX!Y7^PMrnt<BUD!q~2Tx*^9WK0?~x7j?%aNrowBw!vi5elVJG;sj=x<UaGeD9&OD8fLHkik)jOeDM;jJi>=)x|y)dFZlH4Vs2AOkprlyDWQ^X~;a(2j;Ov-k>*Rn1!p$#jQG9<!I&4{Y(0)XEapDc2MBBu&5zNAMDs4+sWtLoE#4Rc1@{^E<)(;l=rcJQf51Z{-DH7*KbB%@{LO9qdl3g-{(L5NV%ruQJNB&kH(Mh!PzvvpZyd{=$sd25*zj<nJp*Rn>^T@Y%(Ho-&DSL&DoDq+#P(%mdvJ?d=kc&KU?gHgYRJEqLfP#rDQ_oKb^5Xc7u>2c`iaaKRW&RCNs7>O61YYfyRz4-{XVx-TU^B{59!Bayk6uHRWpfp30w3DFLsQs8qPAtq}kK006U402~||Nd)3xG!~_49O=;qG$IHR%8iA}!iAtLMO6^XFvEy62pEt70$?-%04gtrlj#-#ZUn!{L06S<F&Mod8;-H*=G>VdG*5gl^s3~Vmb01(H;x-O!%ZI=dK>I%Vras~_w=TeNZFw^v9?3IGN~<M6V79)eR}pK6e^vb9TL9IhlN6g_L1#!1+Py9pP-}M>j{bz9%lm-jV)#f3BmXzLRH6m?*ac*_II4&{OhM`7Z{&#;ev9m3c3g4%kOKRv(OmiVq^)<OnIH_<u?$Cpo>^mr#EdlTVWww{&w&$7kZoyb+1$BZ@TZ$MYCvG(ucf<L<?&<m+0}PiZ)qq`ftQUSJu;3nnIB?>XS+`BZmy_JBb18rgc%a>(ZU5%(|k27pE(9W=J@2+(Oi>A<?mera+Dp^jM1POxx+=7|)Juo7r{=G{DTY`plyXfn9urKY#R7zz!2yJ2aP8cD-z{XwD?5vG(HRS>1N?r;??)HIBI*Gz=nzVkqW859wOAv0ourg|S`!pW7y|pWnT(%}@>!d$kv>bfMw_Z;xf-PV2N+{y2lR|BBFfg>!37>dYH}+Za<q=K%T$vIXlt33Ss}JKZ`>6q}r5mkH7mHuSipGUP+qCFRz-NN~ov-)bjKdH#@!qMJq0r?SsX2i@O_?424yt1UFf%?Im%^oLVF){fvr0mJ)Z?E%wu;Symrt9{$gQ@}q@kc_x*CoHSuuX<qMkiT^5*~e_aZlwwCF`Ht}C7)m7;hY_-soxHoew<Yah5W7!3i@>3al~q0*0whj{5<@88+zO(mG+*sit-VrSc%h(8-d`=P4*D~K`8zP&7%f;%wHYf+(cpNrEaZZ<hOgz58a$sFf)eTSzZueTneJaKQMj&>7Zr+*-}o59UO(YDRgo;=Ju)UgK(d(o}lp8%$KYloDOqv4)A3t-;n_^+TP9ug8;XIDCshx1e%@pt#VB3xd1h#QFHGIhM<UE)(whTpVtJ`l$$NV%2@c!Vtue8rDh-;6R)}&R?mCk%7I}$d4vkf?P9^EKHwNggCwPDzw=GQR&L5a^+rp;5a_H1rwofZb9DL<8r!bGmRx$$z(fY1BgRQ(S$9=~?Gx*7VM(Qe(r(&FrTf+krvn`vLk2*C?iA4_X>g*Sao(8y$pTX^mr#L8DRA7k{IQdw(${#Eb1Z89EScA&lVr;r=j=yK1U~)H=1RsHV>qC!9;Rn&AnVXN8cqkJ2_U|DgjxfiNZ%KzMF29fKE{ir?|p?2r9>fM+!*fx&PG!-&^pQ_zUXm3)4@B#)NGC(j6l#^0mGbm``K4)@B3<?&De`0o%O`Eb#s&VVxyCu8k@5YZhm9rhyCNo>t9xt49R(uAo@XmTlEtlEK_HT@<A_|@}KROnGY1pdkJU&N#b51La#Axx@(IZ@ODgTLcX9lKV^6ejS*}`Ef_kpq4((1K+Z!5B|1Z&k?{;}W*jFjx27mq+iQjK*>}g$9U0Vk=i?cDamRIO<Ikgc-CAN?<?@a`B*E^Rf@;jMR9uuIcV_58UbGTDp)6o8r*~5-SB2SDI_?R1dFf&@;6wmPpicorwk7dk<o}OApF2tJ<5TJ3f|ztKihR&VZ<$)tbl&bRbCgg79K~Kq7mj&uJK<s8cke^-BxvXJ((-ufVKvSI&_(pqD5jSC!t4mHysnMfm?f)-Y!U~DgIYvAwwaNNHZk=(xxl-;wmdsj1d)3K>He;>DWr`hnWi;Mg4Mk&FA$g0cBW>>NqF8eg-Vm&^Xb(ta_@9N^F*%LdmvMc_~K7tV};pl60}q(e9<jA(N!A@W1!MlaEa)-_q2^uWusR7Cxh!w+T&1G-N7k~jSdy3u(W8QSRA8Nadt9-b9Rdd4}{$KyQG~2lhH=hod3Py0rEqGh^ADvbgs8i+CAv_Y~JKi=3$l3a*L8_{xvKVioVt+N-8GY${OsrtdjOsg{zqhL+?$@mU~Oz2h7w57KZ*#TkQE!f^JIJyd6E-NYVnqj*gK^8Ka??&K>0kG79)y(O7nZsX6<s%R<z1@mxg-4-l_mz*bB2-54L@eo;?;_~#ka7**r-zb9aIe~D-`n_Q9D+K}Q2hiNZ~&1Abz2ZiSouKe9=Oqb4o+&eOg%w=(F$_^h(`NdOdlJbD2n#vVt@)YWEX&Q{b<;DWF>}+v<cZi`3mNqS=f=>=vIhHOS^7?XSE}%~_l|K>-ZWA$8o7VC10e=>V4aL`ccghcgJ5HXLUC?^;*C`y4P4@su^BbSUU|Rx$`Lt?}J^MCdsOetJ-6=UuN9c)LXCM~_R085q$<zov6=~jOBoQx69<6dxGXl#`g4OZ^axh6o7j!U5aibTXjUyjbfIF&BJwtws_`A^X;k%%)3mCG7;n}SfL|GQ||BEsaERSXZbmlKZu$Y+d#X@2#FeS0YkH()^-t#Azp~}yNz#~EgLwv&?)oq(xkMv!Y+==?Mf$Caiem7aUh=w$yTD*~o1!Ma34SNP(G9!<Aeg~Ns&Al&)9_Yjy2(F<A9d8C~lIu(k%4pR>Z>8bty3j5s_)vF)gFX1LUY=<MnR#kf7~&Vl(pBA0Dj`r|YN+ZV?)b#-Y3bDtq#T&~5v<eoU3uD~c!`0^$yCrKEeeO|8Bk1(5#Hs6&{aX7bVXT^F#o_m1~Dr0U`8+93WPzkFx{0pD-hPW^J&8d*_Iw_ctOK+%Fy@6fQV6?o;Q{DYT_W<rRqs<m3roQz=h_|hTXO60H!=>J8qXY3)l#hJXGZTz&zj{FAFf4Y<>(Hic+yS#yM2OvE&g$VsVkCc64D!aTmI~c4YhC0etC-S#==tDFu?Iz;5J<<{lnt{-Uj#9c6cHNGve8q&vl;hr<<)lcBg^iDI;8Eg(h|to0Q2CUrtXMy@IK%)xxahA$`=1n5D%bpI@Nrj&7fZGe>kZx4WhkVqATY?=kd`t%4BOsyrFy*iK0wOWa4)-j711Nr0hY=VFt2v*p1KWOi+5kHF3yAJ}!FO|nKDr^KoF~w!*3;${NV3e(Lp91sc;K{#Y!{iG>#HEa9ql=i?hp#pGS}!BhzIoDqAXGeV!+0qSYBqN}+@hPPsJb>@hKN+W>#A&do7K-K11laBG&*^HP=FmpJ^0KWf<pVs-_8{H{XweEy8vP1P<Tr$DeTujCYw#rEtuZFOyL!rr!Hv&99u1av%SvKHV!<y5$iZ_RlWrcU`V1BEg(HZY0A4xjV7>YgP%t{a8~$afej$dh0cGb;OChT&6(~=Pk2u*j`qo1$%#>ww@{0?P1n`PksNEJX4D$#hHHfGBZ;C-S8Uy=yF3uA$I&tasvpi(WB@R_Uuc<Kk~R?jm>v{5uy`v1eurFHUchs?qO3gxZ%n<O*b^5jZ@QCKZ8%6s!H-lTmKSK6p8+bCnwzQUJW!E5AbJ%J9Xv*`4G!Zsa=lg*W;VwR&-Wp0!(^mf(4|Wphc`pl=3y+&-W(a}VYGKhGZtW6e*bO`uA`WR;xp#DPSL}8DJSq#y+MFfBMr3$O}0Q)(yVE}XPNW?RgYv?b%POi9Wnba$FQIW5|emEN%bzDKEk2T7I-e%iaG`Z@(S0w)Z;TJiHC?Y!yk)EHsjJ?4qN!l#2Epw?q-al?q=u%30Sudsmi*EWcM1e{?ZA&$mVF61)FQ>a?ii*EPIgarEP4>owh{e`Zy<^s6WJv@{9Nx*p~B}o|Xd#7HXKiR|C-nTXEuehC69y%X{~Za;|!nzlZZGt}_i2q}<72BTU{}1`XcpY4>ZYFi1fPq>if3?*(ZD@9@|rAR1A58xj}>vJ~p_zC}hUMey-};S36-hmRpojmFV`yYET3W=Y&&d%3y0`Df#_xaIHHKkNJ|yCNex#38jWwGCO4Yy6I2bTKC}r9h5mWK-<264CV|3_R}GZa*aw2MH3`8kq}0*hv9Y-%$w$08x|0R}(GQBx$Nk{uK7~W05rP5W(6A7kEf(5~r0xS!%s7Q&MyyJf}EB2P>DV+t1hZMP~~`-8}0Gy;|-KF`QK5@#QXnB(id!=RL<a+gclVZb@8s%sOc`p%jxB+ac)kHSTIhrwe7ykaFlOSOkPHRTXS$(u7x%QQ|h<Bf?#C)y$tfm5m0z2qfM09-x5<c}N-?KVP|`ZTK)!`DIc1Uq{eOj|?E=PjqLI(MR<3D=92`ezWADouO*y(DIUMQ*+PPVs+Xh{8ybA5^hI5|13lzCJw6g%L+WzD*Y}+RX+?1Bjq2H0Y>zMqfnC`j2kjSA;H6niG;QuElr~BN=KhYK~us(n<8~dtmj7<^o1i!15LX>tHD;c&>5C+2RKZ631{j2LMQo`pTtbp4R^mK*E&x}`BzY<QK&6^#_pQpVyEOGN2>d~JL2?AQZJs5FSWuhT4x*CGJ$ELh#-V!Ro18u7zhYZb&ZNi=KCg=a%vatX#n4;8S6N}iG9gIPF=f&4~;1Wqlr7CyMO5B!wh5WkIV^Aqop_&w#Ik)8F({&9+HL~0_z<sM7#~|Ly^j+hCBXnWAqQ*LWPXm&U@SkCmP0CMg9P<Br<vY;}8^`^=N#ziKpMzdL+{%Vgnwh{uBu$1aJ?qrv=d1gI6FDN5hbqmWE;JbMl@A8&JwOWY?w5(3`G$eI!R@Xnc_*f~kyt>g6kK@00N|m^*<-*`}~yN^Na6$x#Jre-HbTcGRW)!_>Cou2AhZ`d-G@k&?-XL+TZYgpQY`!U{BO0Ka5&gY*mVA4G<~PF->J3WI_yurT#eqm%wIsyO_O-W=81YaU-~9U$(qID(VO>N?;%m&tK$sLwZoVNZZbl|0_Ix-&rDWV0@Vr{p~jktogYQJ0q4Vw<^n*Z^i%R1gUFE#5)(331t}hFbUw>3=;rlToKv@ewCT9$3I~;FUK{<rBv!hMyt|#ssD&+Vz+N^_Rb7fJqP|tG4$ed_u<loa>pvpls%t{c0E{KtB6^P`FUv7A$O1+hiKdju&<g8h81vH2%Z#m-$oPEJrYubsTBL%L+toRcNWe*S?*}pJc*qz^&<#II9=tv_r9VB}SZ8xyE%5B?bfZRep9cwewmSPkLCLMmJptw(di%A09W&IA>l|00|E7mEwtvwGexy{w!v+N|-#=Q4xbsGPe((;O<48-K*WKknp6}^3IR*5%GQjD+A5zyQP=G%WrFlRd8ow#R0KR2oL5B(t)Emlv&u2$E+am(BO<U1yx*Q#y6%D{x@_)_TKQv6?eQhk401j6sxApo~x2&?$i}W2RM~1;=ho$$ZI&4X)S|y*LDd0E8U6!Og4WPkesbfS4%)tm@V^8&c{weIL|dBJ+!KKMCa7{H4;4n56sCx@*D@0-EjDq;M!lOCY0u>^J)J~S(@5$>>Q9Dkr5rgI%(rWyeno0Gf`XwF}u`g`*iSca=(Mt6&y6;!Wu1SDWKC3Zj-B}D)=hc#ONVN4o2$2Z%`3C4s;YEhoXz#9RCd<%JPznp!Ht@Y3&Otyq!_h*TK1+4MOtQ7K^B>fKv%r9(`p{!@YQbi18tX7uO@Rkzi_~LDqkWgD*T3n$cGz)E-0v*bmZQqFefc9S_fYa4Ma9pQNjcJ|ihF9wE${_+dpQNC`m1hq=2ak`tG^ksi};z-hD%Z>&@3`eY2lTaA0L(x>m%Hf=*~0yN}uz2jAbE{g^>YewQi(e%o57WnXQzf`^Lx5(yluXHK_tm`Ln8cB0*mz4s_Imi(B534J8Z>a3BsVLcQRh~<EAV<VdJ~bD<vMdZQJJ4)`ivk5a^!-fOUd&j3g5XLTX!`mXjH;R@jxUPn=12-0JKr_oUm)ZPRfy*l@s_}gx_zk{e)z~Oq4VShPzdYVSj4x})gD?J1H^tMOh6PSxd>tX)aP?kL-ayMcUGvyBvhLo%JjaWqWeL18rARwC<N_-xO%xyB_>iaERmxi{$FLv$c`Fr^K-g)g-Mx5JuvYL1_KOcT)dS!zxXk@W`<|Q_^ipqU0co2$OQa#@(}EKKfIeA<E^IVP9BcoiU>v#i!_TQTs_mPc3FZ-O*O1<Y{*75FzGc`OSr|pIP`OiP|{KNFSNOLn~iWIS52eb5y6?1S+J9o<Fuw>98!fM8kTVsA{R7N&d50R3oTPf3GwyV+?o1<8sW_-(&Vpvsyw7njJ$cyHeKL<eZ-nR!sCAK$p~n{^^3Ec{6gXeG7igu%fBVQ6tW9Aq8{xOmXUACL39)Dr(1h@jR;|Dq;eHHK*NwE)HSt;<2I`8gt;D%d0O&_0z%lDSMABz46vR8O)&)1A^~uRrBY{TZ;ZXhN9xDMU~;`G(aQ>fPAn*4XK|hP$w1?<Q0Ebsw4z%u89W88hQ2Rji6f$F%O~a&GIUmRE#)l4sB41x)dYnch(jwpJs=z^=Q7sUTB2iAm3Qn;2h4+_RLWn4MaTKF)nD`=Lc=1fi84A3IF(bbDvVx-3_Xr`!U#CgFiAmC0#E~#^r4zW=>k=0;gcY5V0_`+1bZA%$?lHWEnr@+gyYPTd92T#T_f>oRY`d3DOxfo$O*l>u36guoOn~*Fq<i@$Pzicf(cGM36A`R27@1Ix^8fW0jc8CUX()~s&H5<ts6>c>;5!1rT2@__y(q8AA8xeH8@jN?jFqaEh^gK%mttN;K;^_OxDt+sPpp9j$F}A3N3O5m1tPh<?uItwu~Ir5&3C|75KMdAbHqLX!sdD9>_UiLlCjaqm8LGxAbeS&7&)=W`fEsUwLo@M=)wQEkg3H8JaHU`zY1ucy9T_6bHD}=cL-2v=30YfzDlxDt({`9p6^jRS)xv55wG4+c%m4XS1qpg7{`T0tYZ1Q^3vlb%&<0L+u%luHt4Uhx}gDy4&)fvAcKZ!aB!R2Jln%=YlzfKKdpDHUeSbDLxYe=UXZw<SA}41JIbSE^d&sN$+-G^0+;<3psJ<i;y`rf5=B0!JkhkO_G;c5y14&ga!ZLb3$zEz-S5r1ah<@j(l(El`-#l*@_>fZDn*=9O+i}hI!g7;0i4-c5OJU5gDRK2RM7G_8Q>J#E17x$-9)vR~ExJ(<H)iP|e5UjP#qs7r?YfjhM)1j5eK-1GPr=Ituz?x;E5k_ge>}8rP4Crf%u)3Ma@Fc3l9)Gftn^^g5?DqZZ)h8Hyn21OJU5H0>Z80{~iHaU@3Jl+!Fhf9d{(u~X(!=U<**LwcV{agCy{$g;=7Fo#3=X9pPPU4~4P;lEMiv1@-fzlY>4BB|5*-vs|Z@9vtd(()y&aD1yl(wn}4rK_Z{oS(`!Yhr@bYkwOipb<=DW_T0M;L9ICeXFg(f3SbN4EHXK%`}^Vqy6CMZ?q%wLRES68Qo>?F&_5SSS8iyZ1^-CoLkEiA7~tt>kg^DP!(InXB&T+MIctWJGOxXDD!Fx;pBnd@6;wdfoH>bdR6|pmD;dNk>*)P6eNJgkw^oeVOHV5X(1p9A?gJ#2FHC~z#zZsSy=&88fBxOY)E<5gSV&oXfA|Q6yP(n$w|H~rmMA@I$m^UeVCa=_*P2s2<)!RBD}9uT}C1wOSLH6-zEswr`dK_$17Cjsao<lRjl!|v__Me0yr#_L!LM}phq$A{AW5%p3Ft#xpe57#Pf{C#bsS9(@~^Ug-w)pyTL81UX?LNNiQ?&#A-qcI!SnV+WtF;su{r=<CE!b5igtYRBGf5a@+y3zda)aQQsB{!1o}MkU^Q37D0uUs+iyO_a0(27zHgruTqhm%(8HSgP^(Xb}iZltC=xNb_Pe-nV&HtbX5@f6iWXKE94KiAC^CnBFU;7M{26!C41~T+wj^V?QM})8z&PuzNynEvrq!AXWmpf-#s;)#ebSI(uQ(D2+WbVF-Rv2qmL$l@UTg;!_No(7EIJN4o%nt=<EavHSujYpq#|nP?8*J@M4%;m<4x>I$n$!kyX?A>2l#JYAy25u)PGDXNUDsb#0T-<b2Ajc_l87gO@SDfgna`G6{wN0&y<DSe`is5?BkQ1`yG0{7?}uA}Fw{<so{YCig0f!Ty}dXRc(6-#2rx*#Wk8JBEb17S$4iL#qGr2*UF{5J?fHDEQ8lwZLjg@g9dBIk6lT>hj8hOmD&f)i}^sc(S&<YcnHU6%J%GK)O>$p_fq-mnWloX54?k53hzO-O+#C+`7tvv!F+teI*Y007C~cH=&H6^A&|IoJZaruub|>;lKg+$Z3nZlIu?VU)(-R12%F@`)X$0^}#9{ontlHVvw<L2$ngf-;{Y|AwHCbrj_L*UAlUpt?_y95^wfV(7EQHqL+5iz)R3V={}Bbr6hvw{LVsfzd~Si`@@NEVG5=8J(xKJ>EMI=%IXSWr%sLJKY3P1D@QJW%0V%}A-PJANutduZ2Ss1%bRsGXx!%Xaq1=TV?)jyAHnuH!UXhe8_v4sKG`m?-&l^nIhHfC)zX%Y6ANo^U{VGCWrpuI12181YYaJ0+`OfVq5uvZ&d#rtN`>CTy;jzjEg}yprXUf@cUE6KlguUW=ix=2SWGOLXK=Hes7vf!GmuNfr7?DcNkNc+1*R2NNxT1KEgvjXQ~vqf@Q7QVm~8FGM3Q2P{1#abM24lp+`LT3P?S<Ok6SF`6M2x1cM6Icl_glts96&7z*JSFUfT#v70AvY_1LTKrju5+ilIC879&7n+jjv`D~A}WvES{-&@EBu(DY2loq2o(8%3P3nH}Ib)wmJ)taw8A1rQ2{vUuZTY-`hR`=)BVKlwFDZ6Q}aQ3KL@U(5h^+)EPlE%WxuO;`n!n#&oojQ;9>%bo+|NVg2saY^mbW9|rocPGw#7F!xr7f^OiCurok`_HpS65x9&#eU%S;hF9U#?RQ1yHAy*2ptNUxD7kLj6D`Sx&;#9avKLiZ3}(BBO(=_)S6X|A7_p~&?#xSm}G+XPUDJTrolEo!$xg{Om_7TPI7oZno{EtZb^wpm-mJSrnyn(OJN{Mx^5-K2<xG`wG9=T?oWb&Fyyrjd2J0qHM<4mJTtHE5L(<FFxDHW;LNB^ixgV#)Wkr^T|x}s-fa6Et<-#`)QWcbP)cBA@|+td`O?K!CU?btk;C6u@0p!rG<DX(eR}ta_u3S4B?=(F>M9a`L66tHZ>{<u&G#j<COX!E9g$sjOGV26<!@WjK3=)Y0hI)JPBGF@gONhwo0<!uUYkP4V%Z?viX{n;X4y3Xvn9kgaG#c(Vu|KcSC&h=W%ZGkG9EFGv7&8$R2GbL6k&p!nzd9Sw2SOged|kUg0vd?aH#4<30>!dDa;wp@J}gFYvS>d`WH+7kURxezCVYBKqxGFWHjzZjo{Fo2nXWI2T<4dW)A2b6pJ#q3f@Z=XcKL}dwy}SAT2a53@NSDX&Xav@mdEf7f+yk1?Rv9cRZkBYN)sdq{Q)A$ayaag3AB1KWzQ;PW0B$#=mnk{Ak8&i4SN!f?|On8e8c>Qf`TR6>&@Y6RY=g+OtK#&Cl!}T+~!;BI$7wDLIP@^~%TVD5HFd$*gjn?GY8=NBF6orX?GinlzP7XU}T9UV>Fv0|d&jd2)ds(1Lk`j&!^4KA{l14xQUgDHN0R#l)RBu3NC>eHFw2@&4$LqzYlt6B(ZYaNel~m)9O79n35b&`wX0Y#`9mO1}6cfDRJKwiy^~G&H*!9^eh-iERzWxW}Apt4>qJ{7Aos2J{hB0K6XQNx~>hJ&*0jSROTl88~}oM{E#-+Uxc(wV}MacN=7w1#A%v+$%+#8lDY2^ZEy9m@tFchQPs70>!*cw)B~pMsIDvV3(9ASvS^8$e+kAENru<!>H{KzP{xBy;V)5@d)nGm`Z9$UrfD)+tJl*Pprd>F2p2t(t=~JURk|Ln??(Z7TjSC;AAqsN%6W(jv$_i`yvtpPBV<EmM7=s8%8W=$5XYRqNKK{vR4!5RG3272(m2Lxl0>~3M-GwPSU_JOd?r#nVPs&NjYO9(F1N2_`@4bb4%W9RIM*W<QaFid0_ykhRVn1gIvVn#;iOGUdK_aQrI=R`z-1c{L#b$FrB7L#dV~?kQSJF6l@Sn(dHSw3&ztwXLv4c!`}!*{}?ehJ|mlkU)7p*cT->cxM%@Ae*!{q)z7z3O~zqV5jnVWA(mr*OH(|e+oCB%7ukjCMh%3Q3<geWP-L<xPz|bC)e5%Sp{M-cF@MZXff<O};8H=>!gom&f@g9nLX>rI>~$l8JkNrd32u!#HBh5l1f9AyvfJ^wbgZp#*(k?tTPZp&95mMTw}%MtSR!}Ix&2N4n4ptz_U28AYyd3p#QeS!>-hkf{}prOzxoF#IOuFghi0b|BmSY7$}m8<own-IWlnC?l0XoBG+~Ikdz__A5D8?HDew=)g+<(%bpdqZKY3$zAsekd3f&D^J@Pz9(-CO`&!4>b2;7f5@>I@9e`2TBNj?oP;$6Z`u<-FRPrVK0v|La`f_3HHt~TV1%FzFXzfiwE8Y95#jAC^kU{5Z-E<Brb_tDTJOtC5PwAaw~U<{;^WcHM@-{Z9BOVD&*0<>&;WnKd7Y88f6RY}(P8O|*#XYBxt8nHK8rsnI&ex=swtlUvx^T*lN43+W{gb?hbHeyEY?*%!T#wHgetSc~qqxi-Kv&><L(V>^_5@O1NHoT7^0`~ET<1o;6oC`rE#Qdr)H}vc_)pj%sksex&&jlLghRScQo)USshFd9)|0sAeI{WZBMac1rt4SfpKaWR{^lEC(_!Ez9B<68FcgcFdJY9f)D;!n*fnP`5@6bhkxc@f;hTfJenf%b@FQhsWktxu-C)Xw@pO<Ib04_~%^0n}aR*xJ4OtWXZ8cipD3FmSA{>%$Qcy|qjUU6NIgnaJYSOaQrhGS_j;~EZeIFuzr_5Fz43Wo}!Na((nRm?H0-2~CX^-r#FMKx%aDs6i*Q2Y4xinb6}Pp7st>5WFCC`36l$Wb6JshODV0=#_MHLvSnee5<+#I9ZmKce6W=-Z091Up08S;4HQ8G9NuGw);>E#<~!lTaqnG1gAsQN>w=FU}C4yoTCEmEyIlSZiw1j~G^K03Hys)ZUK>d?eD0x5)23(>x{px|7B$o%Ati|Afu<n7@^=Dt+PJ+0Wl5z1h!If)oMfEt;s`Gx=puYPrAJ%e_7+FC5*?7f(Ku8^~ab*c~S!+V0lOl@dmw8Jt<4k0j7Pw5%cB^U{}|572fT-S-1J)vsV7{avWB&%%wBA5=9hW2i$ijLQ>_(e`kjFBBc?wy}}4BJ6z{$ClfNagaf45<(eWSTX#aryf3zm128uQ|@oaXEOUF)9SGkc+FTZT{-Y1<w$jr35{hSUeR2~Utj(n(qXHL2_(pZ^zmu3T^o<AxUyDAMw?%QW&n<ewFia2rj2f)<=lkQXHT#F@U}NmOp?05cAM+40(!%O=xa=4hw!q$QblCS<23$5UXMt2h>KLp*>L+p;U+wNO+QPU)2Wst>nwf!L}ie{ae^chRPqk;Dn0a6+>Rjm+a&2{mYl8vM9ip4f?VFJZOp$g^_y;}avQGr9lQbrsI~f^0(lzKbq^?h0y!fy&35;AzeHYXVD1DY?wP)LOc&cRgctuR{3*D3l$>3HKmhT+=pjY~AhYzc;n1=d>D2BMV{PSW-vh#g?Z2WPAL2QIetYUgkRAN_sRA%j>3zGE&44?EXUxmqPBSzU*9$G3uU_@CiMr;w%Cca&D<K<Hd>a_1#Qe9&Lgpb52A5F}jO5KcrxlKqMR5Ftc8u8Pwro0J3ns+ftDn`DGn9Xf2=I)a*#|hCJrp4C=qHl&BWvb_=V##Xus}NzH0DPC_Xo;CI>OaA1URa^aR>~854UF#?T14&R1v3n#t?9!xua{$83dUM#-q}`$dWzcgK$qaF>}WCgatZKfP5?<JOo0x@HO7ApWeIh><u9_zRlVI>52aEH-Wn7=nf)rDP*>?>w~p|W4(uqgcF<T%I8w~(54R2?mH_IubbbB49mjX7o!1p;vh}!s&8+6U`5Z?W9M*OH?WC<|JTN@c7U*o)o}m!@&ClfdJfw@f=0koa)ELP9llUxX5LwdlSElsqXT9Di$amDA|!)AM=c3wzW0#CB?>70hg`Rq7b&ce@2p}OegNeZ)l7>SCxT{4^Spp*!rf7h4_89=6mhwP9b&l!fEk?rW0ls}Sck*ltrSwXdk5G(0dY^%qR<IDKLlprm7RB`qaD<nX``;WQHZZ%?=2JZ@~#fAd$dJ1Ye^~Rsv0ZI5`;CuN89iqG@5$}YR-O|u-*Dc;GOc-TZ4(WaRMWVo0oTj*@vDdp{4jud;<l1l*fl5BcESuP$Y3N)208cq_`a_nx%v?N^&0WsaWYpfHalrLCBMG&Fr`wR|=XFmgy%zKVf3+<%tER^0@%S<hkiOQT7Fu<is8ga;6K`S7Vo75!vG#otZR%ArS9_2WsdCnCL~(%;gF|SWvNlEwxTr)tmI?Y(99nn5|A*yV0sfdbdz9V$XuR?dxq(d3$80T7Dh|=|y<64JVq@Zi6StL`pidw6+l_&J6?%+yEj?466JSj#B9n#uLl-R8Yq%tBYuWKX6r)z-WI6NgO=;1`tJQdo&G5FGC&0{%}zQuIURBU2v>QoC$-b7MwoTJ1Y(w8a)s|*@D#~{-FsO(uD=wlu$T6AQPUXM}5>urSIRgltZVQ{xt@CFIMu<t%ol4i*%{^q^NjJXg<u+xz=eKrnC%>6&qNw<)?ry;MYlLqzr2q^Ew@RuQ)*6f64>@7>faKxYOUg*flo*@Luth$Ebn))Cnh*J*Txg35iuBq%n<={0T!Yfq#YG*u&E{axLST?q!E4vO~L$L_9%y=%3?jq!w>#cIhnsVJ;m2_77fe1<<B&R>PS#2v(mUacD$Ks*_KeI!Rj8=-!|z)ROD?6LM15u-7}akss4Zm+bIkSHEomvlVh(N~7Re9xKcQChL8<b{l+Z0V|z*?l9K|3x;U5Dx?fQl3@ul^3RD{9wFWOSx8(;m~sT)<#T71mMtCa%cMXwS$T950#&txiYsv#?%HMPITJg_X`r*{#WT1OFa!UBVmn$)JWjXd=s$*$g0QC>*Tg1{k53B7ze4%zv8-}+n*+EZ<{EKRx>rkJUC&6s3K+a*qV+xllxxkh1TX*mq6WaKX`L#Pu_<*QsZs+0URYO2&J~8zvE+f%cWtaDO{OL-4*X)<MlC4ZT7gPpi|dz<Q(B27(g#XQz~i)nb*6#m{e(rtP3=9%JS^RzS`aZnAe?Reljbf=h8)v4&dxo~SFM`@e`DVRR_vS(O_NEYZcW+drU=vU54A%#WfqB{E%hs(GjpeaL)+))Inzou<ur}--abgOi)GZvL>e{7(#DxZ@B)~cy*jxI3Nbk+t6jzg+ABoZ3}2iL1OWhp%e*(*E9n5IbuKN>s8tPLfQJ^_aomL6Iw>3?TZ_|Ck2em`qDPmgWaq4>o=@_QK_n@05=E-)6SJZWhjPgkihA`?tdUbD2{?f3Ch{d9OdfQhRH1RM#&b+9<PruL?0VlzTpskAD@$c)Dh2Vw%@f73@x<{D5?3zk@aE7?CV(iLTa^9a#Tko|6z5t$9ESBe(8+nD3`CF8-&G4q<6^@YhF@*iZ8HnYX&qP#&%ZgcC#6@0k<zX*yl9qUsFZ%U@qN6X^gh1SHja${2Hv3S5Sx^<Lh{cfq!s}N`ony(l$Eq^9T30yC_}OyE6aafuuvCK3{S|?R-N4un$pzBu2#&Pr*nK1u5nYH=K<05m<Hfl{mdL2FE9F55s`rxRW}aO98ZZnD)rqdyO@YwF0-a%j5f#_$v+RC?=LEsA9|3?0$+Gn6W3y2ArV~DaRzUQvD`dd9_FX&5OTe#!WPEyPw54L&YLu^SPq`^rWJH(F=9OD7YcPOKUWb>$HHi9R#S{XJjUJSpCLv=9(AV{Tq+LAg<7ELJ@3+0#*Fd7n+aF8sT|2*fu4`H_<-Bt+&}+h-7jHcq1Od<Jop-^vbG#5TVKPeSz5<jND&SXwu=M9RiRsofZ*YpSamSsr_eb{Q^r{Bg=pp$=&5L404?lBuu1+p#RG+jON>a_{rUfQxoD`W=>H{0nK6~jsP~~=C4)_2V}}Q2ry!i{jK$(WFGLfw5X$DMP}jIOepC^lS;5}nc|jp?!S&7ut-ZG|rVKlbzR2AJwhe-)k?Bd&>!Fl<nDQ@WDg@@k%GVZQ5V{WZig-9fV*p%=lsx!~K|ru-Oon&GvjP2x&?uh@S-f^V7U2*!ldQZGSo2bpPx{^c=>fqyjiVe{A-y!NWJa`%OSo2Xm<Dr(LKa?~H~jUbH*{k#2W-Q(<sqT=Xe#~qTUd?f{^MhXJolY9n4HDeC;jspmB4~473NGcvdTvYzlQSMOVmicFn+%9?h}`P*d$!XM9B^1{A7Zi;-;=p7GCc9B%v_WRulBGY!y_i2dqYSHdgDy#*Ke!4cRhm5Xs<=P%z&9ZG;*(S3?y&30AN+*Bh*%2pJVtkgS_?wmn1Pe1<SkhnCaV@Sts7RGXQ3x`W2P@HWdi$~+Lb!!_(TJBCfn-ocaNYTK*gsqn|J@sJ3MXLmr(M#r#Og6U-@!-o4sohZcM8WR^6xkE(*BF&j;DA!zT9ow~MrsBxn5;dVJS#P`mR?)Ya1P#*;N|KnDfNP5Hk;BF-Bva)uLhQ6d75UxV^r{>V7B!dGWX>LNQqQO7>wXc@s30-ZfI9RyQd)|<FmWNtQY%xnLKRv0-|~wD=#99YWE>2R)&UU#n#JS2#T>1|lx>W4#La8&XitWIWg-Nq_m)tFpa~ox!<z<QTl)S>+&u5>Y)kc2anOi_2`I)fycid&T|Z4AknjkupuGU|a)41eZFe{j$;uM*(g0in7U<Ii45OIUk#AQ9fD85rYeXxeck5l@9SfJ1kGSHz{TAa#$Yjr%mBIKOat`%roJDDZNL-`9n?=R@w?u{Zju<0)x!yuxg7-{Vp5wI)AL~`)0UzW<H#bk+s@Dx|1&ZuSlN*(Q5Ys=Qc$d0C$_hxZBHweC#)?b!auvgiq{w=j<s+YWV5>rp|4hxcWev?|b1rUy3Q1W_V)Kq>!_Dz+o0(?E9N0y#iI>CFo|U!79$$kP>|kEe(W6>r#0%<+XkF7X3PkpAk2I{uiqBy4<L>PXz#{KX(Qm=>LUZUC5uAik#=APWp?xQg%h6Q|&Q8OlU5L6Wh!2DllU3~r@pE*(SO)r7&NQ3>t*WDb_u)|X`6GBsrSnVTu~XHOsm|Ij=k__zxR5l36(vc2Cqs;a-r5Rjz-|795)S5*Kk#r7&?Rt1ZmVgG9v`Lahep0z$Zr;ZIU#!TxO7{r0Ojv~#tkB2?I^uy;Wt+!|FuC#qf4+S)mmdN(r}@t=;~Rm91d#n`;P;Vb^YY@BGg$Y+1836{rvG{M+0ZuBv=k${5pL!-Hcju#y?;Q!2*oo7P0wkPk^8n4;}OYN@=uG`CpFWS+^_Ls0~4QL|Td8xcv54S9Od{58b$&-Ow3MEGq3C67k+iuTMA%W;2Y|RXyVQc51@=vqd!KXIL{$nElUmWySrHSEH+oq1O4ZDe}9FXWz9$VUm4R2kz|(%VdEOamTNeBP_;*)!G){6+22gRv$_U8n&&j3Fm(hr8cggw*2;XR3AMDSR-i~QsYyZ$OYXWlZ;f~xz7`{Gmr(dQR^O+UL<H$6_0aF9wDZbqB?}?TK6sr!;dNnK(6f9*8)THOllUj#0$^MXb!7YQd;fGp>={6a;1lK69ZlDu9EACT@2vii(HVa*{(aMmA5HiTcZwZHaXrw7(ir_5z$T}Ud^Vf)j}Elc!s=3oZ-{4q#$H6mn}n<ty||2gHZ>ikoW0^7nH3bojjiJZi6KdeE)Zk3OqmE@l<#<&M`Di+?i{@uSPL5E}5IVKWQP3#%UZFS`!)>V>Xii?c0ri8&KFXhP>{70D_eG0+zxsN)?QN{$1(&O&jC{$Z}*uF(2j*13v8c<yg}-Tr6p>HE#FR<dIkJ3JgNg0d_+^$>*-RwD4U1)J?!R_)t^MB7@8lf+qWZCwhKl2p;2yn_&EiL=?dq1R8kIw&y4Q;hPR4sl6vy4OL$Hd#;TpzSVFUyceu%&LPk3-a~c)cw)%GPgz07H1c~9QJI1*Yy^93UlO&>P#@hapo7}c>h<YKpArewn}k<10su9m1cKS*fkH@4rvD)yh|nS5l54pua$W57tT<7%qMG=aBJT|%<<wVqSGG(uz=6wTKpYIV@Z7Fu-`Odg1QbZToN|^%PA_Sw80FJN4%4hVE$!=JNA&5`WJh1g*KY>s>u?d+#B{a};v~}ogS(!<v>+5&fSc{-bOD6xAoov0pg&&x*0Z<DR##oO{xoHsmx&&z^h@^;-?u`r)4mHcXYDvm(4Ums#QYbHr+mCL4i)lmVNFW^Hkfl_mB%N0ylwRX2%u>B@uB5{tqhDaAoQ4ZgY}_5@OlcD2;nA>>RH&6H}PM<?^!0R9|i<6A8_KAr2%%xF<L9my1k+*fwR5yaY^4jnXh~_29!{Kl&cTa$wDAL<7#B=G7VxY-@*YKh2%)rs}mb%yM#Jo$eQg($3{6DHVAl>v-0Kj&BP&0UC)TCyHqfiEa&58QB3CZ!M^`~3mTPQ?<~ZIK9{wHGm36Mz>;7EKj=G~p3E((l_(&?$HOFEv@q+goKSB1=Ye5+M-rv#9lvy$eIu`P<roQ#JQT}R2rMEGV`!_kqbma2M8Thk0F=rT?v05yLBvMHcV(XAF-d<h7pv|(j)}CUe`19vV_jow2~-y2fyz@7MyH-OTaVvfC~6S8R%g)J<C`jOHJH#=<LP6(dNs;YX(wE=c~fsADA2@e^YPvuKEr2bp)ap#h5THT{tG?O_O{+C;>f)JK}SPH7sPB|v!=~bWxw^P*IMx2EaxO_L!`*yY5!0cX-_kSd>>&){9ITS@K73}tK4uK=|T@}OQ&2M$vgZ#J(V0rpcDBqFHr^!(&2%hU7acqEIynu{SYhj9*N&2SZ|=SbWkLEZo$lo##_))WteIULlAG%#cW3=85>tNtUsm(=l#eM5HT-0GZp`fHRxxH!KyOr=4B}K7`{O;zxu25I-K!if3T(Wu9mp%;Y-w)#)_%$%sScJFsKWV*;VyV!OdT5@@Mp%CgfA3#xF#2=^fI_=wy*QfyHDPiS5S*<*}GKzk1pbUg7oHIM?Rjz_=9G2$ox%{dS)BA!S!|<8i)dYJRcI&<EY@a)L0dT6oAi@H~FzKcox>X{4qt2E-9Y>=p0T3bg%Wz%Q$~KgRMPSbWf>)>~Asb;|H?0V$}Sz-Dxe3ClnX3fU~w*APIE7UURTzoiHGL1=#3Xxe>??vm6BU-*bCfNEcz2E<wlmv-bN3dC6Z+i<~f&lH1Z%!-f;`QihUfWi2L+Rc&mp!(2bF=6n`!^wj37OAI<pQ0R11}hyXZF;3HvJ01Z(k0!?IZHvKASf%-;rnM#4WqR%u8G0&xw)O{K^z;Me<(mH?8ttchW2BdP*_zpb2s}b0&5Q#b|AayPi9vYigY9zuQnt57F$)9J)oo-#A>NnS_e@G4^dLABA5KT$W0#ze;@~(MvJYiVbBc3fI!1yY%pi@2JL`ji)`>_83hg7J;@t#FAPssvNk!?HGK7^!%9x#vP_m?OAe-_KEv!18|3Z+Q^;uy6pPSY!^r?Wf}ZkuKjn`U4sR++fvfBTRbYA&Rt{D<cUmk^nY?&T*VCF8s*^bN_`>)zh%IKQfZmPcJLU*S*4AYGFE4f1(vM{kjh_-MFVnG8V}Wseeh!s}G@Azg;DoxqzlaC$?suDLLx6RItMI0>?Ms5gqkYHI4JH^Nx0q|frg`>_n{nZLPAme#2E!Rl8ar|2hcLg`h_wF#1bJ&m-ZWMk=YR?{VC(-$DOovjwFO>bK(w`tgM_5b(j#UAmwTyhEA{XHc-y!<WWmC%h(m6~QW=B_87A5L%MX|~Ol}RxoXPKi-SaXJ2co9lAHUt^bgUqHEF<YFj9+y|v*Up`a(|`N-VbBLTOLY~Z~QrD*E5~$|0uMsWs}IC{%g$IWVm6QI_2h+=%@*{^=AOboDh!o7-mA9=S2Fs$AY-+&y0ONlyRSHRh|`jahn%*hZmu3Wp@ZESXf9A{EaxJNE4}Y0u}}pC>IUxk<+eEW)!U?{e%0JiIWwhtZA=b$T_<pGGH9ZJy!e1_<S^CSnSq_{#0bc&yXqrlD0*|NVolLa)Fp=eY6t*LKLh)<(6~_?|FE+DD{1S5H1|P>soS7g(WzWxFdy#Ya0U~RI@+|N~{;U6*JfJa1s?EK>-E|X-T>ohSw4@{b&oH4$R}$sRGyKDVE|(2lj=`7<11_|GPRsNlJ|P07VldZb8^!X(6C|9_eBTa8mj(aQnQWZyfKof^`(ttqjC~4fjTbJ)1(MNCXW`y$%xMp(>%h7~kX1*)*%ePj1Pqtyp%iq*_^Hl;8(gfOM<m-8_L*bm>cz%Je6oNh%t{B-O2z3#^3tLm>S#`RGa9f~CK7dIQ`NiL8$udlL#K-6mH4rv!LE3rsdfz^QuzmMMO=T6BLTmRT2~Gb(=672)pP8xE>0JkxJ<{fA4aLW=$5;0i%3DgeC<j)}u~q)l})zKB28t0YM(|A)yXHeX6%W~;5l`3%;eQ~~NTySduhpp7M_F~At=*bWuj#*|%eqcr<KYR^3eT~4No<mg!q#8PpYmtSLDDQFp@T797%lzB3d1AhhRm|umkMKgg~ORf9&kI=+es(`|1I~H6V)8<l2Z})sCA?@bIpII>n5<)s^%WUsch@xVztw#?7Xgx>A?SdvfWri%hbLDiEH4QbB*ZwzsGkM38{-&!AxtNm6F;qf0sC?Z|!W&}J$~p)91iaiEcJA@8Tq)>Z4tTdI6==hVU+}#^04uU#CSK2E)8Lt>l%Tt}uf6;KS)3L>Mr*rXhP)v}dmLVd6RajCxVg~d;A06+v!lTWp@c9Jh4L0S*Fv*q#(TU=9%H1GThD#c=zwW}IzZUtN26$ZvH8pj71{}`VVj^JygrT5$|Q;M-p7v$mrkSg`{<GXKJFuK?<b<sed!;Kj`N}(R%s3i;A>Lp%GCGXCIr2kp3+tKlOl6vc*g$d{{-xptv!H#9eKnS(g8WU2#oW%e;mc%JLmOzxOr~2?radds3(2ZlVe6`mgiy2hOfUT-8&MnkfC&@cX@;s{h?#g_+Ro6Q!$cTfl3!GeX>9>D9Vsh{$`&9_Pf&xV7GlI-t>$)2UY=DYsUekkp23^67lO><j~pGl6wTR{)zt&J2rW_k*O;H7rQ&1{37O3kVta!_it>kv(3zfGQwj*6~oYHmoblf;Q+{tJw};W8fmpx`=1#l`K~-6nbNGXt9Bfape|D9^s>*a&dA2$d$eM0E%B=kRGr$(rdKKu+NA!*)Moecf`G7*0r6_F@f7ogF?Y|Ses6#n2*Pq?b4+LEy)^^~sy%++w^0^#zZ8j3A;kAxcIV3wn{jZy?v}I>uf9n05>NRT4JrUGnDfWc<ckGf1EKTbw71mQjtF0Y-epCcN#+tfm55$G-?0XsmJL0TFu#dgXY4R!yQ%!gL?#3xw5KaZ8ck;7w}DZ_iRemxq;NV)=?W0n)vtbYeV-#*9O&_;`xQQrW~sJs_B(6SojOE=EVZoDVnT1Ta5GRmv3~~k&g}D#OLaRul{*L=2lc2#($(lekr@|J93nY#>FUK&BVhUuq$VhB^w<Oz_3y!<PaUGH7hDqUJ@O}XR=I?DCgpl9h7t-!rci=_P=Q#}fDu*(+5{V!@l|jE>NmQuAvL&VY&Ll&{{~iy5n2=UyjE&g*COcAU&9O*!!E>%>TxtJWPl|YGRg4aIutA0;+*G?5f~u|;j-$ZqGxEQykuAFGe0$A)!e~Es8&p{%f5YKX22zkVU{P{t|qcI-GM>Tz8Ub2S)LbU(i@Ugsv}wsV8)2sD`fOlWtMT%pK!Bv-#E90$2AbU)M^*YHbkq2C#A3|RmiBT-Rl9>3~iHkpo|0~rrfYsiSpYGoIO_Az}!9pOdY&~mJ(YYFv0}H`3C%FBQ^5qnN+ykrbA}F-&@AY9lI+syPdUh5!_lz)c8a>95xMrZ2_sEf8}z@rQD{0baJqvFmwBDuXckKg@iHSm%&>k1+i9YfD=_z$;E=umzb!FMb2lgj2@Xr<z=YV`d7hJ%-xI5zN%Fp6nx+Apx`T=cG{`B=6A;k-WCPSRN#75zTv(r;-m3ZhfzxT<%}RU2mA$bDF@r9X@HCdhb@R?^5s>8c}d#jB@8^^zxfQBHj%mj)sH$xH+<3R_6|HVn%JO6YKl33gA!+v8Fzlq%7^PB1Wlt1D(y^4P^%}Ay*zk$M+7B`JMi3q5hvmHI+nlX4812AYPV*XJw*v7%%9E?Huf;Ef@4nsTt2Y|r&POXh)CM%@P72v&4dE0f$!uuFztxyg;pX!CYv0jU(0(<Z~9ov;`^2vWR&wLt3tb1NR+~Z>YG)?RIjJv8c79&owN*OX;8OVbcxn=9M+zOkG%;s8-P8#t=3AICwr`Xtr0ymK1|#|=NNWS&Ms2L^yuP_#Ew}h$Op`*<Asz%%uT(0Kpn+Ba1x)N7sYL`kbT=2N4ju%efh({V{?ZC0Ph1<fmTwL+-_rfB?S|pZmK3?cq0Sh9sKOE&sdM~+Q1hf(jSdY*eAy*toe+K)uII`reW7J^;frfa1AYv61RafR^0~~{LU`3&EEY80kZsX1`O!4k1EXeRg|feW43G#4wXQ`sxYx?)?~&EWb(0lok6{2VX`q1_Xr0>oDsC`6bG#3c6y9$&((HVtaezicZi9@tQ$5tB*V<vVNxgs`{BXl&C&qfZPl%M?^J={Z&9o<FH>$ns>v%1@k82VGsJQ`J>1OFPH%`2kl9n8LOMJ&w|R~_rAvIdVa^3rC*!r<Mh>WxvL7Us;x#1xp=BFu9CusHJk$RrK~$%jm?hp)r$!yQ0HB?zXU%bczUTYZdRa`$1u}C2UhQab6p?@A`QZIKz<7@rp*7-XNXY0Tl?4+r3079I=%74#!+S(L?Qxj@GOqTR9J;{3(F)xN1M{hkk1gED6jhzAXg1PB3z<WUnEaxR-01U+qPPP$8I)vS#W7M4kH6Lgw;^aKS->x<TIwL)xgt`;aSSq>nP!mv1enbztnhC($cHg-|B2p!P^%=V7_ws$!;Z?=7=4UWw31A@(itF*zXMe?ZoUcPC8>UO48V$aTT?bO1`)>X4^e7<ozGKMy}1|{iUt~*3C#4X75+GqK#2{O?*wBt>+ZlLp6_mEH+Mlg=x;kb-}&fj-s34GV3(%vj}Ek?KB0Sv3gwwONi)$xeesUs5fB9%)l(LkI33-&6OvKq7qDy$;{!r%xVpyt>V$e1<{jwMyst+_|CGXF=4(QT8?A-R1x`pxN6l`IPfLsNX};!nqL1y;c1K~orpIoaB>vN*9e>5CV%7@)1PHb4{h%_BcY@Bx-42nP4$%>5KvC1ep)^F|LL0CpqM4RYu}Z`n9UZGGIKY9Ex$jxkIJl7kO^*j``Pfq&YdzKJ&y%Bx_gh177B;h8b!o!bLSh@;sr0luKr;?wzSsmvt9TN?k1C`l-aguc<3g$v26&6?Jc#L*#<Me+Ll2~9L5rJ~8%DpFxZAUs-h|%33tAXYbh{YOY>?=?APTK7NLFByYelU(Q7_3go&flcKuscHCE`eK3gS@7%`shF>;oYah3KZ71zGy1^Wd9BbMz1jFg691M@!T_uBC+`O~`)ZTQ(SErJ%+R3`@`&Od*aeGLJAOvh_O0U%EndC2tV*$zXN6lmdbEH)edC-rf0$IXUoX+NQ;*Fo7tO-iVhf!N;g)vSdEgB#@ihcQ<Ehk<2ou5-h3vf}x~FEEdv{0`3QQSJkIV$<&|ee<^rlk)#=ywla#D%Iv9Hm^S1HxX{8Bi$l{EejQz84qZ|dQrQA89H~L%l>yK$8?Y@iSTsjW7(ql)XX+%^z<CVegfnp&wgBzyj?U=O>^a5|3YmvrspPuXhX;MJwfN2_Q78{5ZZc&^adKM3DO8SEiTzfui!b1Ty|xfV(kX-@LjfuZ0uv>Sr?onteCR)^j##4d){(i=LOGW{zXX~a^<6PLPv(bwSK&6FG`dHo&G|CcH{G7WsCC#jWrz*0hu>GSGXMz|J^nRi1OGGy6@E7)^GE!SDHH^hLBstw$zXtG4~L8l%k5zITsJiW?YekWfQ5<4@(O)UEq^ywE=UdE9iZT$;d&|CFE(Xy;PEvnaj~igVwBMu0@p74tGgH*^xzG=B^~`WzuPC+pasNq{w)t!tHV{n^b?q7B7;pA98so(zZPlwS0$>6C`U!kv*Lfv1giLsSwhY?OubMZb%Ib_<}|2t_Kes$*yXc@=ox`x$4|9;Qp*U-GG-V2l!{i^>Q)Y5>S&ohEYWgjIL~o+Lu{LXTzfjOB6mx)Hejm9#BW>SL?|~GiX^rqOaM=v*!<iWUpLNQ^94Xyi^PiNS&nWt^p})Y+G4c#*Hp^cUlwMgl)sV$sR=c+Qn|<G1*~5bIii|_jECLq<(v8vuJp1+RPHulH)*JAplVpsymwzW2kwj1nJZ`JGjW>TYD^MCF*~ccO)xtjlLG+D=UHgMHDVY0SHudVfPZ5*Q=^RX&oCo%xgf$CPHHcrwwWt?J~uUOAwHxa^s3#oq-vIl6ZCK5Ojy*d7XKp=D$;m<R+)3w&Q3ad8wVF}-3}aZA2Qfn_%}44a)Q=#pkN7}=}?J|s-H9S$^lA|l{3aJ*#!?h;fB($X|J}i#_c)@=$v)jj}pC+LjWwqj;gIq6ckvP=7xf#jG2SMAGf1i-Pp}XTc#~m!M5NvCe?HVbRK@+dxJ)|>vNARiA<`PKl*e{Sr=y-4s6vB1Pkk9h$(p-Ky@q69fjQQ4frIWdMgyxc6^9jlF&P<oQw8XL_l1jHmpgfRKT6wVTwp$8)6Cw*PHCeRq@0-YMTK<X_NGiWo55s`!1IGn*(!xh@C;7gC3Da)77z8A<Q2%A||i@q{|Pz%qmC}u#Hn|l0+JsFCqR&V^VVe<VZgNVBC2cD>~vL=K6kZoLTzGGcpRR1lfLT-KuiPs5@1`HS&~ZT?LuSUl)pHx*LIXYy58f!ccoe>C=>MWUBb4%wBnTyf%Pwh>uB_bHOfk;Hr+);9*zlW5j}{t7|rGlOjtHb-Dz*@@%-suGk}lcVNz#cMI)JbJ3JAiU;oJf<hN9lc<g_)60yOryLv8dAQ6s_#?`SN4@Cwqvy&~d-4c~9bgBb{$L9yID5DH=4f2l3eb!+@rNaD`jvu0D==pjrICRco)tlf8kePxBQwHaE|0LLpsvGp+DAm0bkAiLfOrbdX;?a@<9sk)>H<g{-DTB*V3Te>MvLD90T6Gp_Mi#)4dUpKRM?njCT9O(Br^5}toSGjboaF@FjZB_r9mTUj}j#au~TA#2w);d(!IX8yXDd*Jb+j%5i`Z@&c$$hb7X<u>-OOsD9W`vswegB0%fr=(|Tg06kX7X=zcQLR>ZsBYYG6uh<>#?fRr!R_Ciikrp5LTrXgDfY0QW<Rk&6RD!U!z<mSX;aLKtP5u^ttJgjSs|3DZPV${K{Y?R%9unBxcPT?uaQSDv-v>`}Ng@65|8;BxcHzr&U`%o(01Ph{X`%e&ON?DfpcyGYhn&nEf7NY>aDX_F!OF6ba#+JH_RzXis3DL-CLnK2IqVW9`KYo9hbqJ9-2z9M#ZqE(Y5Aw(_vpBiX`w_N`8HLs~ffUQ|X}MD(ZPXKdS98e*3aH-X0%%k~o0L#t#yhyJP>{so=js78l3BVg<^0E(W>zF15Yy{4(U|=|HW6kb2;2aI4V(fbCf|2wLsnz6q}ih1Ioj6KycOB^q#*OSC`QKVsdU8{+i9Hb{W#D{EU0~L%8dGSv@9(8bRCh_BADWHkb2RtU%Fc}Y}!1ULPxFhtQF^>-<T4z#_vR$ZMY_C-C$l~`S*vWj@o@0wA7`tvC%?nA^&+ILPuG^+Zffl5hxwy23qK14q~(T@{yCphT4S`!=O4DWwbXx(?_#kM81`3&FuXYr{#tdtT6(a;#aGvR;Pa?D8p_LJOn6ZaGB;RaS*CXDabQAE|_fIcz8<o5;=^mAvT3YZ_XX#O7NRqX?)wW_2eG?SiybmTk6{i9nAQ)$n{YUvUf7QGgrlgfFDltN~{ux8$ij~vbTVlL@+sHCt7~2Pi_+0j?ZNyxnd<=svyW&O4NAcEi&8Zf?g|m0G-N*H`hN*M9)1soL5X8ZYP=(%Rn85uTpdUEj(cA1;>Sr+ZkE|@5FtdDiTw?h_-d*q0aWrG%DNg4&pE&zN&*-J8Q8ccO12lNMxhnJ6^n(c-lpE)?5{K)iBjs`-&a1);(Wocq`TyMNB)5<z|E8H$N$rJl%qy!5Lo?lfn*B>JQ_!CWLazbCxeqH2z{}@2TMQCuw#gx!Sj1mb83^r;XAN$)`RQa<(Qd+i&mOa4=~=PkhvfHU~G(a6fI3An2ADR3L?-7iU)J(yuqXi_k>wC;^QMB>t7P4>t|0dPqsNbYtp?+XJz!Yh5l4+d~Gt5<=q(R;<S~_hdazLipD``1n8O0ZGlE?`aMmx3EKWI_;tvHkW53_(!3@n*?y+I4mjfphgq&$d1b$lG@Vi;3knn@0E(EuKN1V%z49*bWasd5?5*2rUPj|o?`BM9=84ql6CX~VkKR7C#4WL)lSHS*PNN2K2cF>c4btyg-h{&(FNV^GR0hI8uvPg1MyE|D;-d`Lvp(PVMj`}eH#Eu^+ZWY(H1n7vV*@15(+T2?dhP8sKB~LdlPBJQbHZp6oVP-vj{e&Jh%xh4}TkzmpJv+-dMpbmshOty%Z%s9|>J-q!XY(u+eOV4p|!xUMoPsECvKx(u96JYRuGHM&NQLixgp;L!^AF+h<5N+yWgbrU1hnM|J-T)Y?{GRZY2LF&y@^1%xTqW8Zc-#lrtU1kcc1v{#}>Ri~rZ>>C*iv|&Acau6c9IN*)2^6^1YyH#o(r~%M6Bt!zQA)7(`gLC7_#J&sRLTZ8Van)B^rm4Ffz;gBV(xvv<I{zu=9gcxFzUm?La{j`7bp~t~(}qRW!j0kj22{PV7DaK#*c2vL`qx1&w@S^!8AyV7FUpEf3ui`PIhJ0FQ-T<=fojH{5H?a$Lq49OlPmd?Cyf&Ic_3aISd~B0FcVoqKEFoTmM6Hv5<kwiiBf36X^9zSDCbzQ2H+Z;;4kDQ`b67w%Ga3xpFdOsPnoF4rsqZo9nH6TuwaQMU|dl9wPSIX6yc}!5keFCR=$X!SA|ZBd`sFKqc%cWa4985EqOEwy2jTmqR?IxcvgfAi?m)wQ{s-qg&V$Y(f_vyP@l=cbYeUp?oaC^c<M`AhIy&4zo2fnL?tI5q(yXmJ{GaN_|g!|d)$wsLOV`vtg#(5axpzOE8*`0ppX)NDSQuz<>)Z`ht-m_;eG-&UCwZji>ye(y{MGco|(1+Zr<#~oOgt%co;i(mFsX)bynW;e*y&ll;;;ngO~&_!P`dNvn-Mmsn4?4s*Jy9Y!ZG2&O)NGehk?_6Pq8ql5U_DOmOgAo`y*#c5S*r+Q}((3X;(VR-lJ17K;Et>1q($>!^x%J7#0;kT2j4xp}+>AM@#dm>>`SzL7W2^$~!;K_1XhJ~tc|jh#gvVAJlJ;^%klJ*Ocv-81Vv^vUZeKei=8rdil%R-i<L7O@V9`QH0o79XgmtbY8~J941kXv+c)*V5Tz`S$HcsKyFL;Tq(M=XP#F1+U*0?$k*O0E)f&b$mnUrlVt4Nd=J~^c|@aJq?+9A$F75{+4rSp<AX%1c2FJC4u|Ck42x47Y>^W!Py=6>sf_XriQIKwxsSvs0I!v^N@;4EswoCd%WBQZ*A}GEhvw1D*8d?*-yKGiYLUeAtAJa80vMNL-y=|b(xp&_I{0k0DyoEOH}iW1gcfh`sL{@rS0fK00s4NQDsKDgH;O2kb90}FFf%EZJq|6WGiG@*P9(nwxwFUQ$FxWkHJW3a4m~N5_~bJvH#$-avzgh^t2zzmTzmG5^A!~da5?lrU9h-e$TW1h<i_zW#=8EZ?OUvr}B%k@x;9Agf~S3D+qgD1YHa{I?H&r4El7+_l@Z*x%Us@oE5)4MVp1?9NK&pP*2K+@@gzcY3PuCq)lApJ#&>ygUsxiW>Of-bp}(vf(=ng6`xQF9v;VX2>$N==zG3S2%j5bW2o*J#8<l48Aya&a1SdZ*1plB8->^nT3vrl2V@DA7y}9*Z3*gNtpP;BLdmUaJmh5atFYmp{j<ZqmTI$&rj2g}pWZk$<4D<yFR%CmbY#Q(q(Os@^%%m*<MY>D&QYV=(!Seh6c`2Jf90j*`eTLi$5re1zmXx}Dy{}DTb0ri8^VD<)KErp$pXmjn>fd%D_FkM;1?8zw;)>!<3Z|e^1oELN-fd}Q!L2>r($*8mL7<?<zK5HH!I=xp^jain}9}d_OZZ@pxeap3F`UT0nEg@9P%+7_4G6bG2RYFexmI;U4N$cG>J`}F32%KO%*pzCa5e?hzZ#56xokG3fE*uur@j2)PPmowiB2Vq0hKpr5b@}dT(tt<Npdv7{B|)3>9p<onKr51npw*Yorb|v$oyidO15%Hz*vH<w!<FQs5glPNAP=hf!cGG^60gJt<8PQ9Zw)*_`P2L7sC92Sz_?t)Klzao%7sL8DorGIQUGAR*o6`M_rUJ~|5Ufck!k2jG;?9kz8lcyuz=H<_e1y3&nZO2yWK*}8G(7(6WT(}I(7+1jQ3*X)QWvoH!h2nMDNYhamTzz9Xcg4IFYp%W5H(dFv-cMcH#3Oq)uL>UJ*L2p;h&MSkcfveQgCf@?Q)r)NB*hCK_PjhU8^XU~Q)Ctu2MAosGbnWy0v*skq2+Cp7ttt1cIBIq|Al_3OKK_^S1F%N{fE%shJQa@cSS6|F0c!uqXjW+Y=Iz1iNzx2L_)@L>$zKA{qv3z#v0bJR*awJ(t_2NtP;hO+&+}9T3)vMkc{W*)NVyP4MH|Oiqej<tXbwnQ=c(!J0}CT754HimC+or3fs5}MQo614*{(pK+o&Behzil}Eq0qPrmBswfluogC%6iAF$^ifb3vY5QM0X@II$mq6-fphQRdD#hdx`rt~&gVUurtm@DF{}A<?NW78PKBPHVG_{nbJ85eA)A5;GDC<%lb<qc(4G&$MJv1}HJ0lhH@NmTACAjl$r6-xK^x7`#jR``b{uMorvdGl&^+s<i1cRq!IvVMHEyyG%1Wtwuw8$;eKHqyE2HiwA|Qfiph)R@|Bj<p45B)DN3_y=R>Fd2f2O#f(`<1tLHr^aDeaA;q&}ok$Hs)5WTZ2Qor8O9nEHLU2=`@e&tO5QGgYY78j_S(2CuNm;VUO~AHvOph|$3w_QGej}!bOkUDXNOLtf9AMxppTFJu%0b=115}5v5>TQ62NECLiWL50<SK8iuO(~<#vnAN0&vhVzy^TZ;5v4zC^$nnDN=H5%XxwF1f*0q0vk#5Xb|qq>RFkgXmC)W3#zQS%8sFDrh;ibHU%Uilj;cltkb&}%Ham{FD?vpZQX7F9LKRNiUAdP`Hi=V)`Q%dLhKj{9*H>>w0w~mP`Wd_x$OXG2p7r%52QWg_H3?b#lr1D4&Vu=`9MKE=Z+j2=PbMlGe<gRd_2~mf|>Zla1whdg&YMb29sOi_q?rr1hXN6Qs=Cguv^T^qnZ-7Tsyc@0Z+p!1BEv05ppn}Q3%FKyHzMn21~?P;Fpux`*|}+LwKP6@RzXAqX#IW1BdvpitkH3D9Wi7_GrPxEa|l&1(bJFPR@~m+_i5AMnh?D%mxr3H`+4BAoEH*=nn#nxRQ7d^NLs+`hnh+;5+wlH3KjH0LdCPnewr-^NdQ&DO3A$UT??7P{;hmnln+32WVrKr$(&Jx4!dtlu9H>zXLk)36E46CWpK*CquqBxf%LrH~V|p4FLXxGUr4}7FS`&gyo?Hbe}Vwq6vUNfb)K1_`|o)Y3AcZYpFQkdO7g)Ab>wJbY!feV-^y)?~?bX<(-^c_gH+Osp2#`CF$D=;xd$-FTmKtRbjP=)_x#amWo%Dn~~;HB-)06p9hEe=S&WF?)C=x_aHs6H$`J5b<@C#id0Ibu0N1nO(e)FiNA5ryXG3;3hFqOmYh<m;}%47?9vKh8#viZzwzhE1Ted61@B>E@8{?u7Cjw-sSVBL?XR%b@ZlhrmTqnNC6}-n)7N}fw^9Me)Y(|RJ(g``&O(nha<~BWNDBm%Ud>Dvqlv{nE7y*MYCR!WO=;g^v3g^KY~_!lAJ`^p)_2!<1K!3pmEp-#HB!oScd&daar+sX@H<z{{EB&!QTq^ve2o4d7Xt-^98A);fR~E*>>>D`YaI~I_!hJ~Cy7XsBii={^BLW2WrNy@SGNuhTj`|?dhMWqXpbkOnT|!9T;NEo$X<jY6cgSwP_#7ZIOc)z<U{HZm>_$M6OL=|IoRQ9VRP`a4AS2W_#EesDqWi!@>HfJ)AZDU_g>qnvqtB6f#b97Q2xe)e-kWjb68#8usg@!sNUE5>%U?P0cU<#^qjic8V-D^(Gf_$2Mh-~h<ilSEaQEaTJ%1~t_RKu4=`LeLXDxEJ0GyuzxRwJieCKkiTXO=IL?&^b9<MLr~hctFl+4vJ+Xv(iKTFg>Z6nIFa*~=;h`f&v)@U~JB?2Ls@BK04Kq!!)RM22{*Pin5-{cLiGaN1fjo*ygH?{1qBx|{!<7%8Jb7?SM8#snA_~B#ot|dR*CQnd%mIQPm>Twz%}_KheZm@5ynpnGbdLyP`bo>?xWydPh5%EGd_DrmcV5^IdnLah>Az}U=0k)^3RZF~w0tF9E@}vxi`Z<T+RBofpip}h3ckN{oREgBemt8Gl!mPlf;}0cF0MR~Q)LgE0GwE~j6iE30e!t;Xxt_<-pw4}ZewU2#U^v=#rPtYF_7qq8=n8`rFFdMo1)NIF3nneWJuiHY-04Lk<fkfrUHugGDPUwuvl0hAJe&sg!E@TeJL23EMa-sWC?_gaEzm%)>z{sU|ca{grFiA%itVgccOO$`8Eplj+r{W0UJUp^Y;33Vfa0M+^dDO9xyfi*uUMRjl?Kb0ujtZ#x4NfS9NJs3n?y^SW`Rq1t$9ic?a@#>~HBgX)hR$D?RZEJ<YuB$g_B$9`;?U+D^IL?R?(q+}S$#Hh^F>u^E1lM;+d9DsRX|0s3F7rzT#JmI5Z6(qIh7N-~r-Why<&6Pl6)mZ_X20!n*?^=gredb5(HB+Hjdl$qjM5P_3p)5|Gi==PaWSRHr<?I(a{#BtUcLk7EYW5$+5$7JjGv-*S#=(lNCl^}@a^e4FHXh)89dYttmteMzOixj|2BBHN$7N85pPG)Ro$~DGC<`vD7lf%aH>cDXa9fkryv`)3$^)QO!a?=~ZZIaWdf%6UBd|VC^QvsP<)$T%I^tNAWg;;_}<$gRcAdVr;E(lt<`7zZ5#1LcDr2S1<tcr}Ygw0iQGzUi>#zlNZ?G6-V&Be9TS1u$9a$++q=(yI$U+9MPGaU_jdREYVfReLdmFuPr5X6eQ;gNCvP@q#ydV1@B(=Ik+{H{!Xw=+6%0o=#TG6f3&cd%dHzXOA$?8C^(9Ww$-|B}Olj5QIOjOlOXc|Z&i#xov7*+3FYrZ^PoXK7TU!m%hLfDZG=BvoRec@?xB`QZ;Txj8tuIrZCfdE7#+aEg@4qYLL_%F@4R&qq<!W04kJ<1)(&j;?nt93liLF#~*s9Dsz~j<Nv_IuI`^IV{^2_NL6Ca8A<)3K?Bkma0jZP0}I^t_PN`S*hM8(PF&ZmSmQa<aUh(40U|*s(usK&s%IHC;v-P1K;SK*Wtm^%KScc%f0Fqt;#Wtsz(O8|H1`B>s1HCG)@Nt4#^i`3NLxaYL7@Kub(&mUh9G1A7u-z?(iwF$UT&y;Dq{McK*w7HChM(oX-9ucBH{7Y5Hj7@C?`Q=TIWimGGlucNMMS{~Y|5?fm5xyEbVE)t8ry|9g0G$1)LlQb;7D6TG9@)k_<>avr_ZH0yE9jGAL|YGnm{Lr^OTzNsW_;56NrCCdw!B)@8SQizdoRVFrxVkg&v=q=Zzx&Gov^qbvYB4I+p-4IT;Sdbf^ila9J<{2J_r<Th!Lm<Yai2_n_t@Q-sL!8qwt!j};KG3K-eft*c($T$?K=kUCfTs@9A_5Ac&|U9${R+)WKl=1HSjCg*0}xtOk3bH$<~N52w)>NKdnE!Ftlm(sX|#n8TtupK@*#*yhEm&2?H)~I%jevYB7P?coS1BYvXW$C{&3)cP!Zb}P9Vbz1)?2zrtMWy`!fdU+NX294%A220!xqj=j3I$Ok=xeUF<&Z!J;vI7)TX8D-1q~o^1tn`lRyU|3=KmQw+VQztm=N1OuqKCO4Dr0QUJP<dDEm5xQ~tSYTGmEC_r^EQNQyXacA};%|VQhQ9i;Bxqph?QNE=!Y>|+g_nQ2ZPohMzVjHPw21(dKT>5~N5zSm9)TJiR|vrWa=`54vJB8hm2Zas9^c})^4oN3Sn-(#k3V)Lf(TO2uXAiL-UM$pzRyzFv5#u!RI=$mvHhXAEB=eM$k&)a`YpgyCpTIVhr(Sqy9+BMG7>0k{&{>e|KY)O9tZQ&ct5)iKkIiFw5)G{v@VwhGcn#db3?47;~CL~E_(9WUX@on1y1FKA5O>sMyGBP8IMG&&pfb0^H@MkKTT8#P0g+Uif%NV%{8E}UqsX`ZbtarPFpDMwnurA?r+s;8M8E^D&v%VxFzcO1|kuVLFcxdQIJW%d_uUqjuUrwd%!)|c|eqeY5-jWc>Rb+Of>mPM{SXavMp26t$l~CrvxzYZS4!~2YR4V^dZ9PhK^iGPi1x?TJT$yYOSCxiktR?9-xR8y*_}Ik|g-}_iFB96@KP5Uv|#r85{)YOxTCa^7ixWP`a(tNJIgC!hzK<*IADH^sd1y;eHya%s#b?%CY>y7u(ooUA)hp!Mp%M#D`M<{5H+jjfM=lqMibs#ZwH4k}gR}t3mwkZIVm`1NOvdr)7briaXg?T9T%xF+VkrNxcg?_u<xW1hiw_hedfIy#OH9WG#D#-$*0BZ<=~2)uj-9i#0+O^2N9Kl3Dwz?eyz`M2cdFp<Y`T6XT<zLWI!fq|@Kz=TVxbyZijeCK4h+{%9DCpkBM^W#@flqv+jkbWHi)wzaGI7OyZ=frTG#q*T%z_+o*O-lP9D0r|K#<HmAOd{}>kl-OdtD}pb<WJ~hok3z%!Poxd{6?V5^E{Gc0VnCvrMm?|!p`9yE_W)VS91RiO5Lh%c+I4_jk;OGdsqfc(8AP4A#@FF16HJs@EP7<x-mIto6>T+jOn?(Y<O%hkz|F)aDghdQSI#}RQ1l0SYUChRY}wL{>lUdVoBXIxIX(@#<Uhh^rdt8;i@o_iKTb<vO;RWhav+7lJsaUIV>3t4nM-qk)TRbtTj@(KgU2?Ak%dzAPg{mM;~pg!emLg-3NG-YSbSEP&_!f5h`AC`5bzkgOm+M&Dd$x$;U_r}eN%60S-b(!#=wMNtv557a}UpIfz4#S*|}v$LQFrjJsD)Mx+Vxg+^z)g@*md>f|&wg=)j7?U2w4h*1!SIi2c+0I!a>$k2HYk!U%{n2pCE*3T56zF(X%SO>SsLro+m-6qYk^b%6eH;#UN|;1`nGDpr#$1JZIX6tD4<9czV^n?+Ihz>y!lDm>i9<#QKylPNRbJeyOQ6C)haCod$6By~dqB!3vgk*L;^sv;!J=>5?~{m6AwJ^m7~*7|L{g~6&M0ZIu}lDuF-un;ubPDo#v>lY0fZ=oZo;O>kJqD9cl(K7OpDbA9D9rW6*E9@9O6Huk+5T%f~N%Y?Ek1p?jS?X~9dR52Hj$0gU6%N)@@$<CsokoRd3p&M$0wD#{8CqXPLpHDAi%md)&ra3laU6u3kHT&qDnvZ)UoDFu!>7ht+laClM7Yx6YrHDQ^Fs~1u-z+%VsK7%h?OyjaDH^xpuebjoq>W^B{m)wc3L#^HQ3!6fO)nyimxCgE0ua^f=Q$fP_!~p9g?D|oBBO5poqcwH^LaJ+-3R}7y}k{-nrKfWu}TF?Nqg>U_!J^oMuz%D8_@!__W09DbNNXZ0WjuG?K(eJK?z>HiU`7A;2sxUe=?3<I)?DiDMm#x+t`RA;gd+Y8NNK=f52$b+Zli7vOSV&gMi2IqCP3*YOhoyVFcnRH~g9irD`YMUkanLK_oK>6)v`6<$YsT?=AJyQXFc7ZML^BvCl7E2Jm4)X$Wi8M-Y>+iTv;e7T&zDpn8L;?!I?Ns#4ej`(DuvX#5(GAVhp&ygYp!1(1on6D@z)G~nI))uWgkF_U&AE(-&{I#0OC^1~2oQr7De5+eJPIVEmyuuv3*0<jMKW4ktJw`R*z;5Pwxz9yHEDM7ZJbDA331E(Gt*4g{Z7<MJW#1rw$($^H1z4=3vMmQ100s=SB1+LmrrtdAY``W24Z2Uc#z)G=V?3=Ztz)v;a8RfQ?{+C2op)ZvdiDUGWGLixSQ@N?H{l{#vlaNtfj%<r4Pdsr=(W}3k>jmlM@?&HGT5wv@3-$9-c)abM{FWx>)g^yg}s7%{|d7rQJl0xJNR2&4zQ}Lk7BJcni(A3FF{)?>C>D7)imKDu1&0oN2vBVHHEi-!*F_w(T{_9AkbR;nS@PojmpVKYy93Hr<XQbLJ6O?C3h&?!v)Q!y=0q5O9ccUQrpDDHBZc8IN=3<8dm*bv=W(5ABCLbf*t+JF##`n)6xAG)$s6vcfd@g*lr~YuFYX+uCI_L`C#BysJL{0GVbYam5ev*gHzh;-QUa(QO|nLs+|yevpC*e5?@h1`Bc(cD3@Try1>HDViEi+0nll+Xk?tv^?LUv#x5GYQH^;^s#y&RSbGm3nQc8TU%*oWm3YC~#m6M(746W=1r`X*v|cS_-1#**3y4@l9P^po|8o@;u@hg@Jbz+x(uuwxzs;EsW8E1*rG`Y}^7}6Z_b5;O9B?y~O0=X*#05uiCiW;g0i8EFX049fRRpB<{pEFW<bUcXEOdbVh{sICn|e)1=>_A<GBxpf#igg#y9*?H{W~%U09zOA`i|Tx1YIEVj`rD*0W!jc45a^u48mo}b)1m{%!U_)wEMRqla$>lS7P`zS1+P<vxE%ziX2Rq9Q0TdSO?}nO$!G^I*}*z!GMU_tMX{15m*FPP<w=S)Hr$r40H>^Lxb6wbw#p8@_WAv|A%s7MW#Xbw}9g4Xs&M32#CLs)BFP`3sd!Td1BMHrL)Q?mKZ@Abv3d4%)wt$nqR8}FpmnKmLj|@Fw2Dfd%8uRoCG1a`U^D~n2%ql!O!*p0+}V;7E&N7*$R6NI8C*t>5^<33T$V5(nr*S;rcl+mOT;InUVSh^qMNuxJ_t^<N5t-OiOY(UtK$T>nnc(AUOZ|U<Z7Q&epA&t!Ef$Enp=~YiGf9NkiuJOa*zsp1{VSkio5v+Jq)cTa{Nsi%4J4RW_MDVM&sC8%uaVTeB=USj}hPR=vR1<_VABZOR4hhHv>~dm1y_%YwCfaL}_$+gl0{VdIt7F!9s!=F1EwO^uglSdBFWEV8K9=4$&@X3+6OA^dvE98G@yzFJw8m6K@(!bdiU{YEAU%&aAsZ&bob1=UQg601?rpeBBg_KpwgRj_9MKpU1kqysA*cU}t~NHETt#m0`W<-t||^mi?--Bm%xKiu^ZrJ1T4;@57!E77Jv?ST}+klR5p|4kd+2>||3Z*@-r(S>0eO<DAGFtd-eegUZW1Qo>{lKz8O0;E<Ijg_`8OLN=A(Y+9}HvoYfA}@x`0d&PnZaQ8KgP!n8eP`A=z`7S;ZABC)dwN-Q@0G&XW=x_5qpTeRR>9}9f8xE5p*U`1_T1JUkfJ-^gZoc`$;<&kQf447kA3)RvO|)6GIKVyfn10a+@_#swHl3VOMvFqt*WRs@qhBw$7d|VP|&BEbxF}`&#+vm?STW>S|F+cSsquB_=1YSHn<OQ3nmc-3B%5vJ=qWVfq862hAUidk(rB0pOrf2wfo|RsFZC5K$6Tg7TAmv2V+0}!0V#tfxxWHSAD*XA+{xN$BUkl0rm3zU%v@gQ0XUgz{bLYom{`i{qv3|26N)CQH2-ZJHQygye_n`<WC0nf^DC=y!L<jy1>H`*}*fx>)mIYTUnF@V{=t;G>KfiDO+%R3V7{auI=3p2nQrsVG?6N+oFY&b`U;lgIoNSJO2B=b9_I@{D7~yE(rvhkX?)8*>_QA(utwS;&pyOS|s-IUWj~}5-tLCyb_CyP}YEp%>CU<UUxp(@+-s*iF$BDA{ix9;g*d2ng+H~ws3EtcIn@b-=!@_(rH!GzEcaCfcpXeD<HN85QpM00bN;Ct|Fj4rX4&F=_N<B!tRG=?m_i%7R=f;p}z=2q@AP!>ZZB`R%8(rf;r@v_$1a5i{`=+>;43D0PoW3qoqg<>j}?+=sJ2^n9;!;bS-^1j@DH&93F%md}*l+LvF*NC@MlH?Q09Dqy(jnnIm}kLQXB=G8EYV2E*Mx4=8mKKY%7lNn<4WA0~%ANg~ws{diVyll6UM`%2gLeRc~fpi&!_S3N%L`{sxW`Y8`}3j=H&!Y&OJUZU%hK2?PZNnw=XO}Y$Af~OzLT%q(?2%wE@&DW*T<tWZ&+WHgS!DUjIyY32=1(!B;?;WxKewbANFY?;1{%lt{3#PJX{5(cul`ONNyYYRcU>qnZbYr145|W?^(<%m$=b;ODD}!LwZ`a&BScBYvuca=r8!QiVZ}~9Enczhzse+`}-1St1mZ>j}TAVLaSoTo8eU>4M(`Om*`%gqij=5H#dJKu9g$oH!D9h&#2WB1b`rZv}xIr2L(u*z4EWk<v%9%dHo$$kV;7%~kI^Op%@emX5dx#160xt6Y$HnqYz^}2dim}48?`8$8h$A~HQ+LGGu;UY+9ic%2{5@GlS!~gPbQDnT!*F8J8E0=jHL8gxr3KX9K+tG#lXB>dlp)s@k%!<!K~z8`I~|TCM6zVzYs$=+6(=dJWG(h7#rmEw5Z0hE$G*-b4nNQR=+(j7d8S#4&NvLu>Cv%#WNRn=Dis*uKd9%mj)<|Y?+t2eCRMB*FZ!F#1@$PUWLGqbV51AwE(`aW26$!f((j7YqRgk}>baQ`1^fpXu?$K1I2uTCEFWqcjV=S?+_7kG;RkRrC=lSvw4*Y!*+8yX_r2)k+mv1ib_DR9WxH=dSelm+^js1l2W~X6nPdBLxVcdm3oCq#1_8@9MEWI0Q&XiXzExc!HCFSUuRV0&@KQ%x#}4$v(OA`mahN>=Xy++#>c>XBvtXqojhUP-C9V1iazj^o@Gv9#u#GJI!<<X8O+MGimO?_kSLj8q+`@F%erA_C=jX<rs#r&hPL4SnfI_Qs5khc^OgAt+=_YsYTH2>6aH<&l(QIK9M9K#k77Ee-%DV_5RiI(VwVDpD@y{%8w4m&oi|pnq`Ab0-0H|j@NH`%g&$mR9Y3a(}Rf8glqU&Yo;8q3=O*sP6>%TeD^VZZoJ&|@F@fL%P?cJ>RRDFu(fqJoCH8(bl(byFm0tUoMd#D&*Y~|<adYf%3MmlUFCsh-5E0dT%x0bkM2frJbdCZ?GBe=0T4(jhtMK%N0(%*|QK@hTxdzLY3XjE-^U6k`^dl-`ED2(}JoLA~eI37*#t$au3hvF9v^xs0=I=FYq23_oH1~e0$^7er1MCZNE)zO(RPRHl^qV2al7y~nc>BWr6qCZSAb_vzttwhEC1fcO|7OTcTuSc$nsR`02oS&l9Kd<MmiyHNx_S65AV}3rj9C(Y7juIpA2p~BeKw>8HOg7K7)$wO&vWQRjIe(~DD5F>j#OFHmhuYjd8AW>V7H&b9Ojd7T>JM#?u2BQjsmW>|y8VU2+{=c8Q9J1u_@*{X{6B6Pi~q%VmG?jMwZ=_gk45U{x!jgQ3^v2T)Pcy#w#-fd42z8PO+y->)jR2D4J*O~8VM8WdfR1HRY^rQ<TQA#o{Qo0%%J7gpKiJWY@<2Dy8i(1MO~~E|68L68IzEytJy|@6rrVl!^_#KV$`dK{}wHiG7L*lXg!ErPCk50=<u(o`>jZoDRGNBF}!1RZaRv_8aDS~X?&!PjL>Enpm`C#t}i`{3_fU8)Jq_jMb$GiN_+^XPm9wUy6r>w{;5#i%PKlFsrBdbA5^ZWLz)`5VvOv0MI~6(w9TV5wVfmHQKU^@grJR8pgO>*)R7PWu`#E@BO;!rkx)YX#Or&%Nlsluk>RY~phrk+dss}72D_AC#r8eoLLS9r2B%s#IW<5Bc<eHv;F13-vRs~;QSW30xd7X;YVL3-9ossCzO}k%n-!nUFy`=QnRz#>NHtq;LH>YbXj-na2lN5Rl4IX%WZc3OKcx2`ZAmZhofGvV_C(pB-W;a#v_a2F=tTqA%_OegJ2i8Fm=M8C3pYp!Aw+OvX+&&;@QBkslUST~?|V!n%lVxXdpbU)l_+&4)|#7?QgwyXy-ZF&%6ug+NW2aG=tNYXJ949bRDgQA`ff@@WNH|@TSTH}>djMx-_=pj{+-8PKo(F4{%#7F%#OWi9E`4ZY6HAOZGFf;bwvQS<i1|Gg+s?UMM`jWn1$N@$f*}%cb)Us;Tam9;B@3pmWz#ce`s50O{8+F6hM|RBZU`;s}Mwluz)V{_7Ks}5N-@vG$OmeeN2?D!p)YU)m5JBg?b)g6|{I>@MK4)-B9S-{#*g<3HqvC@dmh3OYfG7lmILnmqvS|AXXoW{<5sOA)%05Hx<(`P9wSLPgZqfU9u9LAs~0v@T_V9&b30{-Pgr1m5GJKKOUsgacLfeGbFW-+XbTYh%0SmE<J*VN(CGW5<jc&4IUS_5n2n%+E5H6wSvUC8_&tCLP@PDiNm!(8wPtEX(ZVMJt`6;xmSgGutt$t!Ka=|KxU5@vs(?FG0pW@#-743%W33c<)m6N!q)<n5^kMvf(QuSuq2-iuZHWO;`vw}FY>*o6GGWkSA#Ie4=}r6?PZ*C<yOS%C70RRV6Nx*juYMHSNmI~Kz21G+ZWoB+QBx{n(%gES6}92PBfd`X;#^ztcbT|8#tERnK3JxKa3RRL7)bO%l4c$F*KgFKB;R*9tm=XaD!XkyI11ET05W;m){E><1cJ@6>21BeBlvWHp8<p(%d4cb<S%mEU@k3Fg&&c{Z<gq>K-dyD@lRkvES@$##Fy{n~JtUrq)z%12;DrH9aB1N(J{vT_|Z_PXW2`0wMXN5rYuQDTGsgU!U7)O=u<4$Z7e-c$AQRva+|VNHN~K>DMiEvDRt`5fwIAAglT%ud8(7APQGvM4mHA6VbQNoDjzRNwd516}@W7nZSZ!-<iiSwIiy``6*8#zQl_NlXR{1nsccseY&G&zs4C?eUsA}D^th)27;q?;D#<1Cr({Rx>(AzR1uqA<P^?XSxw5}(!e1o2afP=sa0pdO_^YiIsvSU8i=bxU%G#T8ZU^0nVfp`zw9JFM00u0*4TPMf%3WlkpjjrXy5mKLX=$`L#?!ftH`cbOQ@_`=orj)MpE`-W(dQYvQgbV;SYS++7rjMICmNV(`dXbo5*7}$7Pc8wY`06`0s<&a6kFsl6sgkW*_TnR9WyL>h0oFr(~i>U%W2f-?ge7gpyoR$wuu3snL>36x-jK-Z#wKI{B#AREc>b)F+4Q6IQK0;qh`p<s}IgPWApOWZ%P-%~1Gl3nbNhzoWX&B1VDZHSp;W84Z`+QhEAyr?!*yHr76L+Je^E7QdH}?`Me=JY=9x@gzNv`Lq#?Rx!zt^tjGW(DdjHz}<pjaWNK_2@4`HEOqWzt2W`)%7<K7=sLckmmai6T5o);WQw<q>$n2I4W_WLA5lu9y;bPu%n;r0^!$@jt(i=C^{I;rqbjL;7#Zh)8zbQtVf{q6A}07G^FVMN6p-4vs-NHS2w-Cvi^2gNP;CCYYL$axQEdQEMy=vFsowzc*%>4hWTxS3xgM%a3IWy?RfU!P_(>~^gpCrx=G`5!n_FxE-U8*3OQVG`>;F|`8M_0-wp;&yt0c>s@}QI%O36vLyHKZ_pnZ-YVq?UD9bU(i(Dy0RYKk2#<U^)o*4jSoO;@CNki3d~Cir}3izah(D{YTD&ty#^dz6vp-CK=US&0`u#-Ap6NS#4;!jEH;GrdZ1AShFAs-2gMosWM_qgU|+`v%waaH?=4SExsXp`EV*8H_%SJhHgMv=5qNM?8LU4E(>n?jSAK-KVJ-FG_ONDyRL-Uv0ZFNA5t0+;3(q=baW9X|7N9?6P%BDbu(EB#FFJtX?9zcH1d?P_)Y0))`HC&pf87H-2yrt3u*6tPy6H7j<>WS0sNXN+(#My~a{-%lm4HQT3)LAts0);XMy^-vrrx{Vu%?4tP1SX%u$wk~(7DYI^|FEo#s*ppB(c;*G|2YWii$P*GTJyW#ExWP+v@t}FnOtLV@w5*Cn{cO`rn8k~mP8ui1@gP?l9YyS>6q>gM~wv_WcoA7wOuQ`!Y(=UC*V6(3QJ<&z}N(n;XV<klRX<hlp_8QW^4iyH0%`pg^Ye?)Q418AAg_Ic9#Q=)UI4%uzyWElgUIIn+G|Q6pRJ$Id0IA>v>9p_|1>BB4%nb^7c35^{_QR#pC6(`fjat56S;BM9>F53N6-*Y1&Z%QjaSuK?vYXczTVi57D*WM_J2_UO(tqsIyJ@)+lO?|x^XC6{lUN%at#nk;AA*!|2V1D{8Ul;b>x2k0k;JrBuu#6&vSN{RwBh~4BsV?notSbl%Ki(f324AY6c|<=8V)KE`+$>gDgod8zK=v-s(e!I;mQ4UBey|C(7zum0`pK^4W{7NcQEK{6&g9x6TEmamL)}=Qr6`5ah~xiH%7w7u5E!E7TC~8-~Wltq?&RY3ay>9FtS^AvRqEo5e+gcoaeAH66K?u*kQ8k6*0K?(C2of#LtIts1*+K@#Tp6M==}e6`|+8Pxo715qgC@Ggb(apY3#@vix7P5J-tgpz%_l_wk`@$*wqnW;e$JUZK~>*p+bF$Qw<LhFy`}(an8#*Koc0c_6LV<k5pvlLv}-<)z7k@*||_5R1I7Z0cJF4;`x8VS8EvOe0sVvjo8h-jfg)l1?5-Mj`}^fgtBmMLJ>MqcABlgq8u1F43$6(yi#CH6<VcO8OQzdFZvmRZ9eWa7a@sf=E@s$73Q&tV{G`7lQ0A(xP14>swtqoNZo<*`b}cOddP)SwZ*mITr8l1aouJr>DyUb0x|-GDe|d%qFobkQxYl#<u6+$B_=jQXX$obRV8WB!J)6MiQ#!4Y4^MqZ;8v^ptu%McR5W^y!P710smUJPj~9dmRzWyYe*I4Eoc0;L^L0xFR{+UcbAduDVLYN3)og8hZKaQqbauE1D`=ASZR$SHbZ=alNJ&iu{oj?Ia!(02jCH4)=U^X8)tCe8NZm{AW3wZ2O+%8~U;P=|Z5!pd?l<MAMwr_+X{m@QQ*H4~AH)YRu_CCeNpunRw$FBiiKZV^`vnQ*O%V(n7kk?_Sc6uynIq)bQ>&Q&1#A{W~Uz6RF+K>(tC?7@u}+Y@FEx+80Xpy^p>B#=>FG#QY$SxWcq^X)M#IeXGU{295V-fz+vn{eNGQz}$P;nb>LMaj@*xVfdC`LezZT{Im$e`Gw4wNAXC$kfqUF#t!u~s32;`UQs7O?%f4hZE7gYWfLlBrbJyQ@R@Bb$(`vd&yNGI3nz3w0x5p65o66Y5F61^J%o#k!4$ER)im7NPT));1>^m}%PW#}0>bLWB&V`>pK9<MOgf~{_|XsnW675-R}-5CFL{44vgy`1#MKmw`#1n{D3E5Is8RP>H2dk!Uv84%PG&krT1Vsfv=IYGIf3A#W4`V!#{A;o(}?C<3*{gPQ7WGrHm;sir2moa=l-kNgUbe(n712~`j|`MK!Do<pFqF44VafyfDYYn#SIwMxv2~l4GkNY=PGr4|2B2K-xF-6qINHQZicE-b`ghB2S4!#U!3*q#W6>3qDKH3*m6~kI#It45S{_};CXYjm7OuWDH8C;!t0&b!+*406nxsofGjAuwpN31R$v(BZPG*7B^9wnn?TQ<4bD9ub~KeFfb5(*c+z(b8&PIe!dhbmmoQcICZUQWWZi1HAkdbA3c)In0qB*V`&fo3bV(Ku34#*c7W1>`_zq86*c4uKdj#*SJ2EWTeS)4c>2r(uSuuFZ1LkpH?Q^gAL2v{h!}3UZY2&)yf=jf(@=eb!*Qt2S<kc#7oH<u#-j^8VnX%RLq4MGiZ>bh8w`GI6Ec9pKU|^t&SlCGE2y?$DAEf~^1o%1>+T<dKudjYq1EWWjXjZIn^(_%dAZZlpZggmQAz~s(3i|>yCxvQ5Q&QuN4ZZ$x_058`6Ru4nKInp}*zIs2G$XiY8->yi*H$igzU@|wAkZV<_5;KP4-=goVGcHbBQS!0|EQbE{m@R1GR7XVsvyKkYEbcbu?bTyZ_aEnyx^d_$oOmu<PQR>jc^%15N$YZfB+y88y)Gz8S3~n2zGxTW@W3r8vKKzR^Q;qY#;C!ac@6?XA{Ns6LxRfv@@l*OoT*35&{4K2o40A0e}IL0Z{}(2oR`eKob`2Wg~?&fDFY3@&L{CRS6=HBmgp0GDy-i`A|s}(5TFi%|4eA)exmsNJRrRF_Y3&Nh_)QRH_-lv0y7=hE#Nth<<_$qU`{KT?*wg5ls{d%kAmf$^aqEC|wbPSY_g5I-JaeDqX3pin{yQ*6Y0vJ6AQ?238mt(_)FHO~}L>I#f8D3Cqz98B;SqALh(-Fv`;C$a0NsYUy^XmWFOGPYf5T_B}<eI-6b}-@*5?|J{P#8+2{OJowmK)M(Oq2NThm8jP}#g_~ycSb&i>1W%N}gHa$ZSeAM`lgDGVE$aHDYqqe9P8FgG1yRu+Qw*B3W9o5Rv&GxncP;wv_qWfZV{I+X=eRIbH(wea)ipF!kwr|AW=(E}Y1*haM&Up^FquqdV`GCQlW~tLf8*l~t@Q@>=EoSg$l*EThU~jR{%E`ZFu{H(Xx}_G#)EO^T*~ZLP&ZMML0nj;fgdDQBo9y*M$CoTWYu)<o>6mHUk=qzI5;?{<=Fc)Rfy#kF(u4lF*G<xgH!?0Ey?G@_V$W>Ktxwps~n4i8}?#wx5#gYPN8}~=?f%Q6%>_+AB^oaIt6Dp8ms-w<vAj(W;iM{GZh|_vYYwq$Hho-h?GHAFYJX(p*1u(-q@6&jI|sa)!L>wIvo~y#I1P49_-ob@^M)im;G2@)vDsP?xsuu7m#%dqxzMRe1KdqE*}@T!nj<vJ)*ugo0VRz$|KV$T^{k^1|*=AdknISTq1cfXW4FDq~<NcaD8Z^_B?1jXnw_REk$dq#@ymFU*LlF{PH(!qmelxJ9APk=v#|VmE?8b$%)#wQ=46NN0K96;%TtC#&+n(E(gLHLzD%I&NVwfAD@=Ezu9b_x#lFB@1GjkJDrKW36p<G!FK}1WPmv#sESY?V3osad{X32ZftCDw7LAy-^LJjL-&raA9Hi&`jP#QS;hz5a}T~d=U#-(vb9I0G*jd<Ee2xtZB}V4$u=1x)tQw?dwt*f=<!62+iqdu95cvAb@>}V^mi9kY99pZ;ZeaZDlDwKeyr;nN<4`dx@Xw>_PsI3f2}{x+4B#Rrl6Q->>Q}|PFPIjnrDQiSj|L?>*TbM*b0fbDq+&(q!K`TZUmrO-FyFj?v5#Z!|>Jmw`5{mwSmCJ1lfi_brJDQ5kHRa^-dzk23?H*%_T_Z60ki|aA)bN>Y(m_@+4ey??R$T-K#3?3Cb(MwTteMq})KXT`ay>TrquQ_-S#vHCgi!disvHP4%v}#jM56EK{}b>*`%~p)$*#zDhb7h-4K8&)Rq*Yk54T>SN6hjX;)wZAzq^|97tp&fIXD_CXDTGMTMpGMRRP`N-PfF4~}xNirgOA*IC!%Cp6s#gY!FV}pb8obhV`Fv^1sGHR_128%juY-~i1(QVv()4kbjG?YdYDN~QBBiUCDc_B6~K+>FZnjz{a5tcbUeoYk3cIfbtHh5qq4;Waf0S6`?h+uAni8Ln`(zIBLriuW-L*m2y{n+w0F~*Oo(W3sG`L--kz&Rt>-b+|0vCbbV&_J8}lUzg#6bwJQ=iZAA#^ynR4g2%g?=}DC9`fUU=6~`XzjoQr$>)E5`O!VP2mQTo-!ENq<F_q2Y}Xz%M1Il17(c#d$NlavmtX9Uu=UI5*6y9(J@#|ivVDx+(LwkRKFR&KIhNf{O78Z!NfPvDPLeLNbFbU`ear6m4n7ItJBJds=N9|HD4W9<B|pcJ**R{=jNx-9-E&aJZ|%v}(i?J=GP18r8Cp8{@Oh;S|0w;vjLm%W@#sD-gidmM|0t!yH{qcCcM03Kmk;uC*<6L@9!Cc~#%0*d%q!oSy*1XRMkoG<NB+ClElxOo(xQNSv*y$W^>~U9L1H1XC@3N{6PgK0L@Oj#g=wdDungo$BAp{Xpv1!g@=j+xJ|LQi4t+qw{Sdep9Eb~ygPANqU_1c}8SWF;j!LJCGBVV~jq!byTqa6AYf>^DumXv^#*Cv1O=x-4vM7wDt1&2gy>z16*-mAdEGr|H$*gpE`LzN-0K-rK93GPigz;b~5D7(LAPW9UQLPs`Eo~CqO^TI|M%M6!YVxAas)1VJNLhrOD8Yx#da68qPx~!QE=iErKzc%&$jklG?)p(%Z?UyOW2%1$O-xjWTRX}j>5B3~1sv)OZG`QMsdJZ&v{@ucsu$Ymoj9ErfYg6k7rscFsQUWu@U;QIZio+MB!A_+ZEH;?Sf`QH`Ij6-N~hgS<gG{11ig1Coj^545S~rDLVN9Gd3Tg{Q|xAKC0xG9_VY1R+e&64a9$AVNY&b=FA0KatwWRqu@1MDNH130Gqf!Mj6uYq&8{0RgpnpA?5|?benr%4Bjj$PuUZ)#kqS>^o!6ac<O6HnLf8%|(cwFmGc08y>bwj`ifiKbd*F->`?0%r;i8(sN2LMM?IUH5Z{^4yoD@JPO6K_FzR>npQp~pfgN8llOwTK8rp!A3a(b;QhB*s#x*U$=qig2^wj5sfEW_7QWiS&ba!+@*D|Gr~a`L${T|}!lj1i`bLK2Rie54BcKcVbH9d~BvTOCN)R{t>@6US(_7Qy_G4OUvMdinm7i}l(|xXkd4!6Ipk>pl$}8*57TB0TL7mRg3ZPViftYC%t9Fk;uiot2_0nn$C$$Wc^S92QL~?jD0(5jSdd`YZdu)L2Lm#)MU33sMpI!UsyNwGXH~H)^}ZtdG8+!a$L-F2)MH_!_<zRi}LNz?9m{2c=4EbmoAb@FJ@Ulk#>sIv3ROhdv_JO8ZGtKL5T$rSf~iID)1vX9nd7p~76gY2TX0Z>%(Yu#<BxiVu%r-jhM?Le;;R!}EqPl-|mNKAdfdeuA{Mk?sqL|0QlS&we{OH4kEii8?SVVWEQ7r*C(n^+$qJiKYnIu7fwDiJ6Q)C$Qh40~=<I0(fgxpzq%~0jfhuPei&<Il_g@E&aSY?(^Dktl+n^1rlukM}k1}nAk=;18{_LRl2fBOK=K~vr`*|QYZMfD9OTCQ%t|VrN=Oxo&sNww8F;IzHbvme}lT{wN6OEd<hRiMbx`+!MsF;?hy141f0oChq-Iqk-O(CF?)Y1AVH1UL3ld*O&fH0*PSR_<}275s&mm;;S(e;=rHEWo=)`N1S8PNxQp2o`8qR!no1}P2@?wyI68i-F3d&NrkwynnmVTb3O%CzI^KreFZ&z_yiplmFL-R`MG58W0qOz7+ITyTZxEWH=YcKag+1Q3W?Y}P1&R_{<>8a{R*05V1fUX7PMGP2By~7$oBGVMrz_nH4^Al@OXqKQq}mWYQ)oc;I1Mf){sIYz;|FV1CQ&F5j4-Y4GoSO0e)+a8)Y}kt4SmNBrw%a{WBIr>nhvi66f%dvPluF9n6<^CjxJbrXrVW4?Q$;;^01BoI13XhfW@)8*hG_1fe4^T?Ti}%*jlg_sh&Llt<gX5q00aXEYZ1z0E-(6v4IZfG1*oHA@*laUS_fk5)<~mg8%T%m<QK#GKCe+YZ+WI?isG?8PgB$YqNCmdwWl0ni)_EswY#``q2YLFZPX{)DQwIr?6RL>uMsN_clKNk=z^D*x5FdvWi+?E0WbxEFxG`<+7s{2$qxpY~>xwjlLZr>KEOh__P@jb6VEK%;uEsdX6Kl@`SgrMu%APtVRa=Eo=jKSV2Lj9mKHE87WwxALxFJ)@isIY(4X{MgD;wj1s14#H|(oX>F@8ob7T$2RJ4b`gUbA<`<z@Ta#VJv2;YYs(#(Dka#LC8r@H5;l|WCR%yWbW?XvtH3XA;o`u_{pLm=ECePNklOnlj9<~jJ{JKZ;BE^az!Vutv^d|yURMVK8%+pP-7%WsqQdx5YIQ+zbkEb^Nk-?v{+V>Ny7=GM3s0WT(>vtu`b4$621-p4TMn&z{MlU-w+;w}|$rvXp@8NXPbp&^2&rE50GL09(3LLb4!!!@?Q`9u#1=H;YYWj%q$?Ae3h*b2;4vxG`pst{T<;iqX*FLcPayCBwS$rUHDu=M=h0L>FH{`z_%zQI04Kp0TChhnH)Un$TBihaer#M|@$#~2MKDr^pD`d3+o==FS6US5uj-=L1PVMaGAIXfI0=O8$p@*g>fN_=s$aFeYaok5bsoC47GknYnl)afSV`$lAF%1}J83m0u_4?keGbcui8{7>lyYt@#!~dLxf9tq(_MuLy5XXNImY8qRiWa)&pA;>Iu5_css6bl~jftk<AJWxzUdp8AoB(ZS25Ej9^1%{p)NT`lZB-+zwygi=SW|wgdJGaNq~t&_gx%Bv$d>KM^@w8WD4C35q@<RaO~;iLaqJ`anV@!P_xGm~QC_n~01LSKVqM%<PnccZn)jp;nyUJsL%U6^K3NKHY$K*jZkyDCic2-*Xvw;*A>EFz9pF!16pFc!Yj{mcO+<Vd-D?qdn^`~ZB?O%)$yqa|$ti$H(GA2+)LDveC+kktD(?Lu-}N0_YcdChB&0DEv!Oi_SUb%s39>7E30y%SKhW8hX)pZWK;q5o(=eRccv~0I<I`|%OppoQG1!#!ngfKJe!#u}SZ^!|rw6yr4^wiD#hYpauG>No@>_%2;LNzRK|i~!2%;wgH|Z0W!@ZbAfiEvK01ViU#%)<(^h|Uuu%om<<sR6|8uB<l1=~mlq+r>FZV@_~_v_RWLTIrOG4Rsi3eBYm+wBXw`}f+0?4~&(L2mx|P!d&5j$<}~@;-7Zf_a$h$wN0pvFzV&uF^0legbUoG%uLj!Y5&gmLzio4lpr5g)Bl}f7Lw9LZV=j)w&Tw$LClJZJ3DJ7q7+wF9b8Js5AYp2C5WN2*C)7>GTH;+)IwKwKz+XUAMzEyI}!BOh6ehj!g#2j4~B*(OD&Ss6M%i@ky9t7i}2`uVbr(!Z{`tG6oo%65JH!yk0O*r;O>B7{!#~KcqCptF`2eI!_`sG}8>4wbMs|My66wkf->1D0KlGy=pY8zqV4a+>*Aabx~&2zM<)U(l~~0#Uw>^ge)T*40A6A&YTn@=VN~VdM;Dt2Fb-L{Ws3|BP9nf0AeWtOOm_aR({)BtW)I`NLR=MfWTG`#poGqLPDX+UE%vo>rC2y=&8{S!`W4`c`-vFoTGL?b~f#SwOJDF1`%vU!>z`#UjscxxAQEed852;gYxIf;DAgb9YK5x1u&;VY)8I0g(8c>>a5GB)>{SA!6gUBaVS_2s-Wxn3-695p)RLBJVIG=KW90J!gCW!N9~m!Iu{hugsLIwqmU5%uPEdQ-^F(k$d*|`<qNXk;ZmIx4uhwgM4nzW#C%TQS<MWmP=|iDN3u-?_7hLH$KvUc3;)v}vyqL!7RV<2V;sNl@Z)fnG!iET)GPZ+VtpzuK2JtQQZ|)<*a&7~zq$hHxG-3o2X*Mo8L?@<)p7Ojs?LRPfr|Vr*BdSm*CE=mvCXH_l}E89CJo`*ONdmsb{maba6u!C!b5ighJtI#8!oJt1F#xeMl8`Qg*|!`W(_D-_Hl4T;>Z;rJs?*JP9Z|=s3vE-Vm&lYrU@9OY9s-CM5KhM+qM%*m+20C;>g<~C`4D50gH+d2zlT|<Ej-yjpEyrz{r~}f0$7$dqCTz^H#llL}m}_?jH=EJp_$~er`vmp<fOeGt(up%#8ho_!-|tE`JrnT?m%i6|T=XUT9tRreCB5wAOH~!Pv&c6pjSZAzB%t=g{$FEqXYkDeD(z)@`6l!Vs$8RvTr;B&NCQ$QT!M9+nKC@)P?AYKwOR!@tXo=alu`X)@1eT4dQs=`O2)DZ#^uSO88ly9V7^4Z7He3QpsQAS@&#;+;T8$G%LDbm^e#8;?w-am!b*-!HJpfKi@iqEr$BTZV2`e-4E{2Td6VI`MuB&HwImO3Z-{=3yZRIu)r0I#BR|4n5ZY>%Ph3KvqgW8Kk{2$DtsiUVR#9NXIibp_`)Pb|tx#*R8@v8bsy;CI;>g+fpNr8|aWW3SAXYrK=QDujI1p*wgirM32RVib{gkDY%RV{e?-s4tQ`-DUkFrm`TYHhf^-qOB)7oUOn`j@X=+m)o!o$b@|(TjrN82LU~ziZ5~w@$1Wr~!SAD*>H^SLKI<MTjHfnC0hcR_daW9kNk6DWI!;5PU=w4fVgl~YpAk?p&A&IL7FHr^n{tz~X4KrhccRH;MFgu>gp_#~bWz28K6Z`zWryejAoJ^J(?!KKX13+oTj2elw_=XTM@_6Db4ID21*D^s=9BT~d?CG16_I~pv8`GF#yp^@KrPUQkLoLjh)1Iy6PkAbKC^E}5FKE!2Xu;cXrZ7d5#*ys^VD_)w)edcoBO@Zf|q}^ICKa`OIqYCdlqWyN9IWVEQu3|H6||UL-V0NvodJ2^HfX`V|kvXH*c&l$b1T&er6N&a<G2XMo@zydA)V%?3cR^?U$wuU&!ep_vsOSs`Ci{k~3%~MmwII$0K@A?9@lGCLi^b_s|89tA^)-{o@NF24W?NZ{*GYX;O!R>GSU-G;bxPQ@ageb}DX!i(k8s$95ux0`)qUPyrse)&aW`7!L+gP)t-BOQ?L9nnLJJl;NYKd2{VS*O|Hpr$ELszzZt+zLGoC6$&b`lShq2;&hiPxxkbVYN%3f%Lag}40<W)n5zps#5>-F%2Ns#wAusm%G+#CR%^`bNP$3NR+X!<0-|H<F1xnYyF}EMLQ`<!#jqoX7J$q_AiA$(B-+W+3qNbJ623<On^YF7m2+Sl+&-uP3%Z3luvD2Zxk}L?W@Z1^XLzY$kaj7Q{!-rjF|OPFkgPV67<1KKG$fc1wpxA|4bmZNnFRtvtt4?5#$XK|E0?>8`Xv@Q?(N8Wk3>vNx6wjt+c|S@ex`BqUM~)%!=Y0pTTay23wkD^ciW>Ny-HzZRlhIv`|~WF2)iH3M5zffUAKYJGbRB<|K%1&nSa|L+NH1H5lawJDzXqwqo++2aW!&v>L=T9*o(0)N->Vmq{k%00QBr?Fit(w6O~NS0|wG`zFfU$k!U&sI=V~y#Ha4ik?use5?A;(bgwzjQQIc1NDsj>H8c7?%R&2rgG;huSLVpUC_%B~&nH*7Zot`0{N^uj(gw%|11dJ*gN8mz0$<`oJPO&dtR=2DfW>5fG{?mY|57Cq3E8p;))P%NNV|-i(>%ls&o93G;DZ-jg3??Xw(*aHI%_DgoTcY*FK0<t(v1A^$6a_)I*9=Wv420lc3ra8?Ay!)DzXS}hE=w}%wv=1AFY-hfNQ7D+*CIO?f4fSXPJ?lEZ~L>tDijw)hd!9;~e_pDct_CIVXC)(KWre2)|}0;{A8(jIeHmTP6Zi^%i~@ryJdCL<>0!jh`C&J_OEh{Zg|;$pZ#6^);(QVhpYf$@LAVP!#N=nGc4BlGjAIrEls(uANBEW)NC%nA?x7198(}Pzpmu6eM-x1WT)nYTjq3$7acErTd4M+xGp+KX{l!>D7lLQ}NzYn`DP}j&taU2VV7^vLr=_@#c6*#hlE$ShlDZ(#G#VFqvK3!>bA}32j?+dgXy0>LB6EwpWdv`}4G|&05lP+xGgTU=0ZjNRK^8G`wvA2O{~D)7!REkZ7q3<ys^0+$fVOIi`3H<$x!-WO|r(3^uTKanQEIm7sKp0Et*#25m97NVD?v=>f~=W=}3B4jFl1q~<mpO-)~1cuc(h<wV^_!FiE1YER0Eq2I-MHC&Df%OwkQ@y(eLT~i0y)!G>TlyLs?J>L^DJqRikAq;O}7(1qUYxD$uaQ$WnlK6SNh<cDD<|hwdM;-aoI3%(ZCTJBdx=80H&iNM$ma7{IG;SsgQ|&nuqrR)#5JgK7e!3LQS-<fGC3@Fq%<H|FoP*RXDQIF5PU2@81dds^l;0>-xXEF+ugM6|A^bgiP)v#21T7RWH97k|=peQlRn3}yKd)Kb72Mt<J$tboA9cbMWhjFjc!MBeTJ@gBkEI3KMrq);3uFNS6YxO!0iEN4NVz^qJD;vBTBeU-BX7h?B!>o6Rnq=W4kD0fNkzreB)sU^BEM*><-srte#!(269H@;hpko*a$?mI{XeCIeC(tWrElUE7GU#B=OfhZ?;2ZmS6gR+1OJ%9D|vhJ8f=SzQZ&YdJCRvGlOzs8tmwoo0*V;yArV9|y`o(5ia2AfaHXy_JUaC60^6*qZiPQ>^YlS(`X!y_1GPO&RA#u+4W9*U=)LK>cC8ryi%g&svEk&y@BJ1sk_G$Qqvnb*%ez<^=E^{sW(`@S$4J0rU6F|%L`CHRCA+J(99{Kw4^pccG&^%nrzOpKrPe>V+s2R99Ak;z@4o2uTHO9`pmsMoMn13^%U*uemuewOKK!Rxbevm!kC{9`RY*#HjgGys1^&@?CWjykXAj-smg-YkPmI!E`1P!|?`Wp{mq=gO{#utlgiwifi}|JV*ZixeJ*j@1f)<#Za+hz&0{oLf;=nH3;Z!5AiBHi(g_cCEX3-Bt()rq0tl^d^Q}oLt#;e;ejiPh7EHuwLij<|EMGItQ$3FNNjQfDnI7>g|O!U*|e=C3_Y1}@V4~NxFp;iMaEuPN1i@0lMJ1;e?8mRFBFYDa;EcuwUd&}wDqGv{7Ea~$-tQzbB*{{>on#^g*MC?T(uW3l1zGsjsB0(?nF`)CUmwFNnxSJsi`m=U2QZued4R3lPEcZ2lr%ep9$2Rt(RqYMPZ^+qK;xc$3CyZ6121Sb#ClD0wzN8eurcXs^5q=TxL_z-e7rURftbH3g#MnFj&d52tSRE}u!?6L|fdJ}?klVP9!i_JOK@5oeK=wv32<F}GS#4imHvH|J>hWHeO{T$DPNE?<3e!MUVeFvCc(R~nu-whug)zd&G&q+n#bvw#QmjVlIMib15k~Ty8Ark_ICHi^W_+fFG}puw1%5peKAzZTxIW~6DIr}F9hYS`lvpEzg(ZtLJuE=dSC{E9PhL9>R!OrS(JJ?)y>9+8p=HupRg4SML)37SYvbDkP%S6{DAA=m(ngqQgq*AsN;K;kt{>Clg&HT&idShlZ*h?~gqcbn=>~V47`Hw&doj~96Kq*ui|jg?jk9qqAPIeA;&SCSZqT$8>yNr;S_K}FIuo+a*5A(}8D@fU1G?pdEslzy`Wn1)xAK0e8mj(AZ3AfmF)cR+N4k>0ZN*RUnYlcGnFr*`llvkel8q80`jvkHZf705B+f=au7A1|UjzNSi<1?q4uXN%LOglDb{BWQ1IH}yr6T+0x$~ArLG<dV2T7xVf}^F3uVddxrUc!>?9vUJwg5|<IMB$nf!QkxfiR0x^%7Ut@Y}T0fwHd3x?2pdvb6>{nnfGgl%Ge9m3snd0Pp;(+>@9$LtYisRv1bSC!%7>^<<c=ys`Ir4_ZkkoCpIJ?i^=Sjtk-w&f#Y^XvZ141?;g~PQs#s0F0RC7%lI9<R?uTn$0Tg=6&jOUlpr|+dO<th5dHTb}~)v_Rk}EeL+7seA%kR>T>R^=pp@K9ISW~U0k|gz;uZw>_Cv{ISJ;mmn}7Gx92tq$x&J}OZoBDyu24#U}O36cT9}t?I*+D>zih=ozohY0|o^}kdkTYZ8A@aRe>E7TDRvCVVw{%_`gx+d@0;jtegnPLf2}KoUtMI#e6BPV7O)83ZzSs__bFi;xDVlIp}e6XvlZIxT?DBfQTNME+WQyLs4o;P;tGyfC`wJjV-quy@NX!u#^@UBT}{<gQN|6sHm0NJUZ4?tSO6SQgO@#3XRhqY!1>ZJ*T3{2~)AR91st`;fb(oPZ|vx*|n7|a@>(?Y%t*(V?aw|q2~mOn0E6*!I5oYT5T}NAydISjLFPh#6&B#E3f6GAzP&C0}#-7Rz1c~<A_FS1%Gn_qs5A?%GY?-=_`}pFdkV77@xW6Q)Ef?j)GtY*=#T07X@p!4fxvK805U$Qj+jf6N+G@6$+2c1AxZe`h#Q(4uPIX8<0FxECNdSRhEnh?t73@3fDA#Dlh~j*zYeiP_<MM43}z1r@VaAwGp|Dz)?2^5*!|!+Mc;K9HTw89>^!ow&({X%003M2@y-T-L8AoXU`0zES*Qic1MEfTO|1W={F<D2}Nk3?Qri$_3&>huR^#d4S*`lg7fNO_|k=_gLR$gnXImnz<boK^Dgp~jmnDUP17TPy^10)oXGpM<U5vY>5%<J-8Kw(Z+$)AYsTkxFD8zJUsL~1Zum8vWNe;kxbKKn)Dp}yh~}d=Y83P!INkOm;=Rzo&pj4O#*TE4je$8~qT~RZyqCeAQ2<!m6Ubv)u0C2XRxM&E2LS$G&Z6*&<8ZH^tW&UkSY;u{D(_Trh!F(qcAsFK?BFR^*3Q%K^u{`lYY{gS$V?5sKogD}t?NkAi;+$)y|jPyNh(7;DTq_p4=kmxja^R|W<eGipx7(WoqA7xp)NNG)Oq^zo!+DWpvI(1KP^BZtKYV|U7zI}kUoKY3-FITP55EXHZ9xd`W2h^EA8?)geI16o78u1SG7nH$T7sk@PeMG2>zT70kFl>;N{5$LA5eg2=H(vtI@0ey4L37Js^^KRy;uLbpcF`Z!^AoDW}Nql-m`EHQI8(>fgW?yztDzZ{TOOCpE`q2_>;fElxhv1sfYi$Md$O7)ByU#KAV82|O$AgayO6n&DR1OXf|}9wLLbRnvKqtazK0Dg|yxn~YC#$dfv;gyk!Q&Ji_o(lfl;^@np2U?wj4DT&9#NehV>-k?FHVWx}EG|WNl1$AMoRG-QY{;O;#Gu|xSJ;FXB5I9d@GC=*!83gmW`s{|ChAA*;V>TU+Y_Ep_(=rlae%QK!gSuNCjE4!S9@$H+*ZdeeSZJ7zlZt;c^tR(x`PlS>>Z!%SVL#Fw3U4$7uj^;1AS%a!MJODoU)&?@B&?MbG6gwecCdu0%tz!E2@d?!@9lboDh@x+Jpi!QZ;=?l4G%1LrT7&5S=P5wT^f^`=>~WRFqAyL9L5^UN0$m|rtRrLXhXae0&NR+nODg>_~1hHc+A7$I7Ia+;~a!F;V_HK+7}#xg~|T&*J66To^KVK%a*w;!LgdD_~zPP#@wp);rU-(PGO*!L+YP2wOYRlA3<f$ZRVR`3(gG;<LqU<F@#uYn4YnBiDa01<Hg96;jqb`WZbT3n7P&y*mw8Lf_dS$pS-!=_0LnnL?NrEscD?dPIwG|11r&Jqyp*`t-CWLpv=l}G)TZ!RC6>e8vNqu&GS|;MM7TAv9&G`f%a{3ZM>BT*42RoWI?Zl(PiA1dw$e6NhAc59obYwRo3YKHiHOlpEucNWhyqYsD6>LDj_ryu;F{o{9<tS2GZ#?5Tw@C<MXlAOB_?R(2r@Y3`xRHRWU2mt~T28y+a*68flK&ckhU6QEs!Fp1{lG?>1yv8VzP$!ttLu?bXdahLDNFUgDho1wf-ex{b>X4Ap4@=NI}AT|mIE&=-koDbUq1(;r<A%}&^4Kq3`^7-zqKENUnKQl97lR-^d?NqP3b1nRB#s!`y_AOCtrcb|LKe}Yv$KuocSn|goKvCWOYEm42PJbJF}A}dZqL`Oa>`#x(HEuh;U_eHYbrc3mq#2pL%gcS7j#lPg7^p|h4Up7-xCe#oQroD(WISnucdb_SEEIuO54L)<(MGK)it$Yff9?RhF6j0&>W3Le^0(I<h7(ozL7>HVlpAR`KLIY$l0@Zf_w+4?0$Cn+)cf=NZ4xB5KAvp`s<`>cr3P;DVg5K`or9}nfN<6d~(Q4g7pSg>eNd4~Oj%iQ9{1S3)fJJG?!k~g?LnpPLEX>lOshB0VSKy$8gjCQH1&rJ71EXjNlj!13WdpjBN+uuVjgekhUesZb-YdowgNSj~Xw#<CJ3|yDMNlbWv%L!uZX1|V>+FSgS2Qf*X4<>D2=o=$j@+A#U%mK*cPV><LMTGCwj}h9Ev*_8mOT%R;6t6c48F+a&h>i$A?QVVVdwzZAC*+>?O@dcyOC1rVYn)frbYknKJFY>4ojQ%BU%Aqzz`uZwf3T|-=GCZ7>+Nohy0(3+=RlORU&Y0DL~Ydvs81|YqZAS&miHP07JMffZ?FQBOo6s4Roe0gy{Nne3f#@k|O^G-lsXW1*|PQ2~32s1NX-i>@|GLvHT~T(^8Nl%Me`*PO{OJnZ@4dB$H<|5WF%IUZ&K)>D1p@V*;aK5qM-<?dXFwwL?7K=^GyREzf8g3=I3<9zb6Xyip0vyj74`Mu)NuUb-nXInN($1e-4^M|KIv5nG35mb>jWU}l`1C)CveS4rJrOJPY#P+mF{Ph(jfByhhWeg(tpSVJr#T{AF`*?U96R*EeGk|}Kdj=tED5DOgXN90M?m6oS%cO==s80YU`OY<mj3I_R06*lq{(=x?YHG@)qO$UOm0$j&>aG=F^BeMMl-aQ<A{$3bie|`~kuAV<tLYX!Ta%K}Efz-2tt<S(F;gD~jM&cvO#%56xZBQ9|BgVYTFXY!JEf3Od=OoO`!6pBXZ#8LSk!SRMi|>*6*g`tq<irY?C&GUd3-nH{Jo)5p3113$LtHq2rvgm_Q;0S*SotN$x*`ym;x8zdV>uYs?eqCfKM|-Fp$p9#lkN{<1Bc2SZ25KLZ?IEzo;;J}4)9S-D(y<?i(L_gsiGk=LktvSl%8@U%3O(d<^`l3&sRX}d<lLHK&tz<!en&Z0zVP!1FNkE3_nA`F2?Z>V<85@w1HVla>so$$vx0B*Ah<m)X``JtRB{9z@eVegnvjxy9~~V=u-oe5=-F6eJ=LlyYzRXeW$)U)GfXmLyi$6oa}ZmMY|ny_-y~w^dNK>ecQs?vJv3SfOePx#*}i)R30b8JV~W-MIz3M^fX6TB5odCJ0cbe4&YxMVv{aRB|p3>YkR<N^o;$hm7Q7L`P)}I{XwJ^OZImkR07=VZ7M%y;(Q*AL&UJsbCo&y?zj{~HsD6ODunU8Bdjt4v{3xfT+5x9i;-R)Iv~(+1a|fDZ9dhwoOpf7+7%e4Xa*Q@k~-|9hj;dt0GlHkv!JxUnJji#l@k#P`NZ~=;hQR&*tux*2}U#KV^kh7V)7>5u+SSlruqrkKX0_sVDS3iQgE!y6RavijX3|C;>n~2@>4eKKL^qEW>vv4O|}0VbIB<~rSEg6JSn}m8jt>VI0Uv}6!=LB=yh49#5co?U*fB!O^B4bqZw?H$-X*m4ML13Y3*q?3S^W-&WzhV_~z+wp;D-OZWqwC*$(e;At9S@SnOB2UwI}p9)1r_K$>kY8|Te9os-DCPP2K5;Td)o@~Eh9s?R@j29XJ10S+Q6mY|Q}yOVqzau|BM7P<(Dj2)IhPSkt2u*ZpF=qioL@m3FV<~bxuOHB6&^@n(XDwO93SY|rjbLcMNz$im4?IeQvtpK-D0}{w0tueGV^p}CbLs~n1{=4HeeeMw~ENKMqIBS353KSJ+-vjnW%y5Wab$aT%d1v`G!Q_plqBI^y>alnO<Nd~4mI=i)&mXim9T$jfF*9pmjjZU22>>B%mOMHoQg_=p3!2S9XubtX0MEz{_<(C9UU+&?e9JO!moYTbvXJ0lXx5FP2Qfx*|8@{r1mSku+cEP5?S5$_0PsylJ0Qgf>@@Ag`VLtkAA%|wL&%lblID~OZlEZv{50duV?Bs*j>g!aAL7{#n%M<>mx(~sIr=*o!<ZIjD->_}BI#>h7;x_=j9;6&ck>t+amf({NQ9=v%Ap|SO5$Le&hT3Ud%26C89rT$Ji$?O(MgzrRT$osA6Zhgz?ZeNEd|1+S;a{+{E|TBtzd!hFKiOqH%gx6X<)zhZMG#UzEcv9dL&Ac`>jGYv@hVwNoAc#9S2YEGs+B~z(GH`0sdJGQ!%LPdvoc(p#@8qEN_<9xfnLru)D>ka`Xw_Z_Ecvw$4}Fqxa!9w{QBxLq6DeW8mt6*N5Ku#xnAzl@W4+MM;+|7^F~edcS@;Io9CD@OuHFH*vlMQm3`0L33Zo-j+y<0vGnmGq7hLwz7FHWUQdj>H6zvyvwQ^P4b4>mJ?;lU$2OA85muyy&^CW;+Rvrr04H=TR9wLxQ9GpL=XE{&WbIxjUE=xTZm&wm{?GOCCg@@ovfRc<w<){QSzcoCkzjB_QKP9E>*#t)rfNH@<nHms^%$JBPs*rulIYf3|`%QE2>t6!9;$D4epC3C_PdVo~(6A*wj4CEMgoa7KY91BB%_o*JrUooY1J%l+$&#fZrl09R%sbMsY6Qb^XqUFQD^HoCk2fYlpfBQ;=^r8}}XMxDg7I5O(HI!7n(n*smD2H)`_^c|H-hH%K$-ZOfQgUd947qnLrm(sP+R$Wyl)?7bNwQRR~PM#F)yc&CiR;U@3ztF7z(!?ba(fc18iI36k_kt7O#*t?<`T~Atuaqvv3y`P$KD`1@l^aYpI`$ZT`d4+w>MQp>DZm!{XsK9GQmJmD)4E>Unw*T9gvHI{54u^PK(-U3hv+iR#^-XuCiLL@HSu6&o)LN3L>LDvui+-`b8M@`aADIw#ZA(II`=}xbr#ZWR#}U)J(xH8et=h}=c=m2Nh4n;@ROB|8mqWXg)k1L?I9qMT!BaH@4nmW+&)<gddwVz90iR(utl?tOs!?(_5RkqD&cUsU<jt-Rt;=snIE<dZaGY`D8Uxtlj5}LXVaL%A({kj_H_~-l=^TL(JkH_XmX6?GI0Cm`6yd}=##7pxdU>Q+&jZyqhT*;k_N3pSFO3j>7&?;AgIaq6i=Fjn5E#)e%|BP+0a9U^C)#7OoJ02`>z=o;66%HBLkdgjClMx}9Xg;|PqvAV(^Co=#-z^m-6I7XC2Q!=JHZ;gI@nfFH~I+<qMihz=D#7Le5GR8^$}*VX0`hg)X1ch0p7H&sK}`<Xcw&y33X|_8U2yjJsx*himdo)rD-$K&MkCncnc1Q5#GQ<*U$7Rg>ynhK^DtyJxy$`N=E1{+jRY4i7D(e%)lZU3&5s+*K)_<EM7#sWliV`y_|TBst#uq2mD=+N#ryeY*`u>`Mf!&+G{HWZH1N{*UAU77d(}`oZwE7u;VB1BCIGDVw(0s(8ESaOjru%W`OBz3hIIz#P#c*$fAm(@}bVIU-VFVP*{;tAVcz~GE6}pE%jQ-WphXiG5rsk!1x0qL|NiM&$M+Oo8pYZo;vp2mj-y9(j{)TR0;Ygk$h7fHL)tFb8KEw$kNY4d|Uwo4)KH*%BH10M5+X~v)&7$Ijb7$)@|m$w}Bf($E9c-2L3u7E!4aITW7d7iP$<yoiP#_HTI)Jx#3c&oI^n+_G!aV?o_|#QfN`|@m`=ER*34KGRaIdTFQazEIGyB0g#_DRYfQ~(+r!3k)4K_8H-Om57ZnEs#wT*f?OCxFkwX2RW+ay<?X7c9Z@Y)wLSOZU$7-dw$fsl&9nn7(pBe8*AFjec?2cxBFRVMzW3~dn~ftN5pXOf-h|F|Unv%oEVlWynABw@7XX_l*EAg`wABFN&ZXzF2u=+PszWjahNfKPwf}QSE-`7`$e`eMi-QzKr1KRV5xCZiHxk_5h^GiHt{ku=02s!*(99xy01-TR+YZLb`wpR2Um`IPtC(_aWb~q-JDVV~q=cve|NfCRL3v-J8!oWg+?>n2)AwMsM<@{OZf!DSc4C08y#WwjN$ys}AwWgIq85L!c21B+Wg!7WmWQAn!oorw7S9k30#03MS1)UboJB?>1DeL`UX@#!MoK%=n=zT!VEa*v&FUK@>Qi$WBt9#8v)(AgOMk9CdQC{ddSYw<$|W^ymI`KC6#NNr74ovjRXb@&lmF0`v_Hg6c30;VFS+f^KDXr@Idh}K?onZ^BS^6ZVBaicBDNESatNpBH?Y=O6f)RyXK?{4ajr}VQRp9e>9<fv^uD5ua_<H1GaMS2E-hKckoH_hOc|)M2ZRP+)zRS6B%PMc7}`;!{d0Iqp>OxVOq!fO-*7Qa6@IKu06a=wm{u0M4vF4SoXx1V5o6mgd%{}m#E6KOeG0w?AkhA$m~#|SaIJIvOs!oly^YZZ-X9fc8}#-0;y%`A3ZGggqA$pA2ckv`#uQP1AT9-cSOEmVkH*m6_L&T9eK-G53^Tsf7+|d`do9KI$nrM7#6d|8^J}uX<{XyJwx!P-c$7BM;v#}ND|cT}YCjbO@QYbjLqbOCMw#21yJbN)sA7rCo7jA=cB~E=FakO&@D#Z6);TWSRXdjyilcaUbQ{ze%fG4wolE&VF1O)Qn^!V~kiw<&$^rnu;#4pL5!2XoUDG?(`{&Sxofc~~gXg$>MYd!_nDl-^qVTnz&<~~mm2nS9obCIl?$n&r!43Z*NM(C2nBaw6EfrLiv&eFwqIcmFFm;m2o9-V3Fu#!<?>qr@=%Ob0aZ9(4!&%8dl%)9=ctASQ-vYsjeXs@|80$%hPp0K2!OeyeDlMj=k;2v-^a_{F&c`H54yA>w*PANr^T(yJ9F>hRC}+o7*boLI@0sfkV!IIqEbkhk1|uA2EX*FlG8r!wr!R0_jg^^BoKM4HZppAf9ym#F^EM}{Q=;zZQWvdI+8SOD8;JnLNGj@JZH@u(=RhL}?rw2aKw?1_@`ksd4Ao=iewwV1z{*pGVUcI|F6oHe$L<JW?hsn$<S3<wS<D@L-J~hJ0J}~9MZ05+q9Dp$A^NFquWyI{TG|$?&BSiENXUlpynXS}{Ol4!B^AdTIKX1(7N`UsJJshDt@QAG-5Pc418t<K^F_&TYMs#?%(>q_yJI{i1sJAW*m_0*>yj@qaI#sv%)Ntc`ki~J;&yc6CYnpyx{UPhBEL!MQ)J{a#RnDGu?!t~7kC!oEK<d4l{i^DlVEhBB<f^I-pF)*ikYrFC(+%-Jb8rECKGofAky{kb4BOn2Jc#t;6jYMp}ykJIY102e|_TKE*``w-w^Xosyz`J(Ju)$pVY-qHHxF%29$niU3Y{!znJ~ah!cT-34`9tdsB%uH(`ECIQwyF(=PAk>_MzavH%o|Q?=5^!<e0T!~;|8pJ6`9u~8BQR=j=H(~05q=&FRW7p;RM?8kb7%+succ6xYX@3iJ+0Afa!<Z>&{HV04nph4EUA!XM06C9Eeq_>x$kD_1$U4m?kl1lx{e*iW$(@=xx=gFL|q>n$$0b)&A)e`EwK^hOexW$4(PHCz=Rv|SL2b1ZWkpDeF<GD?W8c}cf+*Kaivmoy(Gp!^nAOD`Ifb#?r@=H7ytJ@uLRhiiXlB%>6W*e`6Bg~J0hd(H6>0JXN=-`o?uw+(NtWm17+7I`E*i>$3nK1GHZJtqlzk9PX1=tVG-IfM;y^k>^gm>wqAlFc2NfQu{(k-HA_cQ}V+$r3`2p{U;jcQrjKC>A8x~f?we`t-XUMNHNkKk;j{P1pa2`BC1FrX({A>|@-agWj7g*}YTfds=|vD6#KUD%0g8WP(L2<3?#C&Z2TmRqm|Rk{P$2=L~fIn2CHPKZ%>LSiV>P?}7|(PGltHD{(lxFe+3mB5W-vTbBbJl7+)!d65;5O*k=<WT8Q|AL7wp)dS?Iqu$Xr{K36*`#z>F$^>Pz4M!r<mSBLe1{C8E9c9qA0T<lNCOC)W6FKukU|Y)bq`j)%WBV*@7%W@;v7$q4M-$+*uMd%0T9+GFXI?A<!QZh|L-;Ml%#y3Sr07#kGS<A>O?0TZuc53fBYh*J?<%a`@x3viI%9l?I*LI8iWsBd0j^=>{5%nAn{0`xv}s)Ko$=1mZt4}c&~vq3>?`|3l1#C$h!9@WpAMM{}^L$%rp>YAUY{npAe^Q+Sj%vKO$-|Tyj1rk!f4Wz=w*i14<GthA3BfU-9YF4-roY0e*Qc)HT8cdc_rGV42cEG9!-}X`GNC0Z~#D^B}0*`7jK+!V|cfEK?i~Povhe1_JnvH*W)QCb{mos-(;&*_i({W9pl$OhD5bq5j9$t}!7Mdv=vnXkyldQ=?`5TFMM$!RxZbUX9FEt6zi3tU6NY3+5#$%fK(Tww!RAi^l<K6Dc<(4XL~^hTePbSY`CrIVVx-n1_?vjBVVZ+v1bm&yzt{Fc@#(oJj3zX1E7F*Val=fazRxRt#Ir(76U3UrH33tFE1Dmt`RV4e7F|2UMTAUjY#C1ric0Q$e&#=;BmmbV|V961=l&9MwXBIHK-cnH&U`qOx^D1-m#A8V`13Pt?p>k)tBfwgo*vry2$q3KKeqe_;WxA7qk#+!KZ~nK&-4*DVXQmH3$@;ASC$)=dmYo!Z`tLpb`c6-bIp#~3`1<613eTE-@>^bqfls+p!P|6XugeypdGW9(M?1V_A;6@BXlsft@e)$<wyND^5?#(pr{=%=BXC|{>S8ZFW?Ru^#t`T@}W#CxvLc!TeWaSu{4{ZssJ1Cw*mSb|9Jea(kzI1d2mm1p$|Ym(o2K2x<II)8IdHQ+A(Cyx&VY06m<!^|KhO(G35mk#SC86>j+<o=bGWWM+xv!4bw+cD*Wh>UKRirw$7bsBlv4W02XH5Bb;m;;Phg)iu8Ku$Qx(3j5b($JvsWwJ?wXp38_=0*%?v}Cy<%MsEISeN0FH^PRzJrQ;mfb`%sgbW7graN2kaE{jaAZIT9sSZ|MdN*BsfeIU0iGL$=)(Cro#|t$O3lE*{1*Y|Ci1xaq2FNO`uXZ?G(p7M%1u4J|{V1+H9}YOftO7^}-vnQIl1hd2SB%KAtP=X_DoGgV<0k1iylfp}?hpguT!fjBOaB2IYOZIBTo%(|Zf(B15ira8rNu9Yk}$mCjXj-r6mjwqb^m&G%7C(kS5;{3<S{-DPSdX<TW!>2Yx=ydu>)_r6X>7@Hw3rQs8a(#UVCj;+GCdkx4H$Y77VPWFGr6-Rfg3?6WW1sKYf<Aqy)^@@xh6z@u2V1PH>~#ZS$ju7Fh#8u?7zIsyvspAFag6EVju^xLItVEc&n94@<VXQT=j_WQj8Ub}_;MhS+_fNb2{hkf4x0Ez=5YG?-upMhb3Pki2iaYFHh=B7L_u#J8npEf1?&S~dPLXcJ*^hGJW+^{HqYfOFlhVtzYnSwohpYjQ#J!#0V2hCn$7#~3=j<6TvX&NaTQegOxdAp*m^9RW^ASm7`Ntq3ro>Nn<ZtC%81*83g>^XJ?O<aE)cZ!2vGW$!73t)hVfIGGT?(EUPSJe$&kK~P5|n^Oq<?La6{8|0rsFRixsV+b_6&kro;$IgbGoaKsqoAN|gFDQkS)i_~6a*RnYW-Xn2gPv);H&*%!h>X|b&K}JTZ&E?#Rq)_+MOSgd-^Nco9kj_5*LU9BtU*`;f+bd}?lD^bz@>k<E7xLp&*Z<<qn|zJKF!V*I5&W~m-FL*#MW6)bDC7PJ$DVfUX0u#A0H{}IVXwsoE&IGFw=4M61mpcm=KOt%Pf=J9~<5qun{ARXGSRVh~!n5gyG1GAFxQ<c<Z1@bn}RaCo&r<wEq#Pzd<Scn&>)bhEpFwP*kx-E2mL|pMrG_GFKhHw0X^qXNF<8+k$U=%_Y=DNw;@@5xx&4|8h3f!GqANiK(_pbPUg$w&htP>~YW3oNS^0pj5|iYv2RRzSG(-S_`2eqD%?Msm6=&ZYDUe!YGxRwH>m8$%)W7g;}potOH|bR;i-I)3JLA)UGiw$6;^6)T_|h+@MC;Yae+j9W+drmB_Q7;$uY`A|!=Sbx$uyr#D5<3#>kr2IlBP-P%@bBHFepOLX^4++kzt$fK}?Zu#59kz#BOv=|@{mll75puH{y<^8*h8mB0O+4draoI5Y*YAXUO2#{ASW|5{us}Udm-oOENbLL{jQE0#ah%-K5AF9@((SQdO-h)s-2Fl97A?zaTq9m#)=v8x-9(}=qBOuTEU8c_n!vSyJo1V-yp+Em8qrkQl;_iuVZ;caoWA6X>iTt)WQ&FRJ)PNmeJLl@Z$mcR6V)94V&jcIrttdmX@)!8Ox3DVR7}vM`A7DOj9~FvxcabzHrn9^<@y_62U{)oZ%Wze$=PHSKz6xQuDl0d!$Dl*_AuoI((o1B|&NF#>`++dtS5jD#Q#E$gL%UNv!zmwS(aWv(r<gD~9tcGhzogry?**wPs`jdFqh5>}mU!xs9$Xc@#puB`^6Y}{4$gbyv7oW;4U9Jum7Mb%cT9EIIdnz&Kqhu;;Srzkuc1KmYeSO5Q;PXWL+Tf4&GDU?fTKz4d%s9p$#9zz0Lxu|s4fD;uQ7xN=mc`*;E*^}Rh(IFQWTd%9;M%?aft%7)(}LUl!piNbO7Ny$^|OObJA6%+M#F0|2QL#$`g)mdyGAUdTs#;g1AmDh<#t8zKXJ?_pc4nuucotz`^dvr`!j1dttvXLImFd7Knx&OtYD0h=5Y891)^`M=j>%c&8&@gMgBvRlG(rjDry6+?eGkhk!jyW4DS-2T+M=&MbRlrquR%?>pGd3?wEPm}aeHx@s6Bpmgwd^PYZa%Yye4vPcNcEss&GEWxb{qHtv(GXHj$P1#Ayi!spEY9F`K*elgRclt}_6Q?okfaZB~<B0gN8DM4in=zY*C4-=M@O?g;zl4qp?>zRq6Drx?uhJ@(EG=J!ig@2wiEoiHT^^j7?oI5#Pmcz2@f;H3j%a+BU?5Vyka1c~_ZC>CW>X#|s3pR99Dppdo&<=LI)U~1Mk$R)5^3x2wVV5e1O4mPwPMg4{@H*ebdWVPdNFQ0Fh!jD{IcVq&K{v)qw6S8_U|DV5IwIbup*UoDt5cgJBkO30l}n$Q<ONM;~?)(QE=(gRhU87hu0YfPp(JuRPv-V&6bAJwIQMVGOwst6RQ%aR&viWJZN9!r1UJ2%!uCr1~ydjC=xotn?XIs+{YK@0-*L|8Uz-~)lQZVGaqMRDU-=SGOgPePun#XP)zPrKm5mlQn+9@99M0*8(5Y2z3j6mobI_V(*`-7#hAW7zNE}C;c!tQKq2W_`qhx>6O+_6E|?ffMqVs})^c3N<o@|fi3;4;6&&8V?4k@_R{~Z7ysZ{h`Y(-8R^iiR9KV8YqQe$x(-hFILa*RrxreB&e6Qf;at^bLBHf0-IqdDv?g9MlI6AYA?Lj$4g!%*gJDmURxbCS>k2!+Hi_kHIEEb?HNp&>4zyob*)e8JMPCLPa=|f8Lhq=R>twa|nbPi6!P^jV;2Qi2X)MC@nXp%cjcHj&S`E0XGQIZA@^sua{Jci@<(!qDXPe_EWQBQaVs=EX*0AZ47ECd+)FLR#p|9O%ZXYeLbrMN;vA6<7y79#fj9K>#hhgxri`{c~5dMgNiRrw2Mm+12w5jOL@Dbx;;6&J@rs!BAzqAa5-5d*)-$JhIfPqX)$`W>c3;Kfe0&=7%>e=!0Qa^tP#AOAyBT<{~Aam2F47?F)M_4V>hl<tx8VsR~{3r+oWtt>gNn$Q<0@XZOC=v$llE)Og>`|kF+v>Ki6e6bsrKA9-LnnsXS4Kc?zsne$h&fp|^NMezyK`|aTP9pJK`qQ9RNdgs-uPg?VcFDlUUK8SjGJ8T|U)F9JOD1teOtXS@;A3L=Z_s9)MuQ~IXo~E2L8w}T`9MQ7O6P(XGptZ{Y_<$|6{5&uHSjb5!dFwnfd0Hx|GN;tR^X8138K_;$>pkV937N25cXWb0|PSV7Wh&HrHMPzz-8$DB0}e=f%kOH5lSNwp=ujZL$b~S0E!9;UX~nDF>vFu@e+G*DDE*l-DPLFV*f8ZlPW`r$G0)fmF|wo-9Fb<@Ct4(cPjIX8GvQdWo~(B;%}wC7c)Rh#i5DHHE<9_Zx^Chx$qS8L3N2SRk&f~3h<dCv=xqm9kFBw0v<F<kX59Wwa#l-CFq44u%75kYC4ylM6_}X%>CfmA(1<B%cNcXZH~+nkEh@fBuP{e;H%LoycL}6n*oYU^(ZI+vn0y_AZ|hL98JVIqs`d6pqve1E=Va;N-`xG>5ld2JF2Pzs#yV60!#u+0+xM*9;E+7{vfMPifTkmv=Z?Rp=VBcE5t)v)Ie8IR;G<nGOcnb<g>M0zr1BqOCGVsG`5t5d$2Pl!U$5WCsUuNRb0nj&0@AY_D<1254r1!UMiMLxtcSoXDDSNk|J?~MDiR+7JY@(O$)+>RLwt`6twF1oBUCw9#py`appr8%Gh#><$9cuL|pA@^2{?;w?rD9DZM%oRv{sO+Gk#VtxTm*XXVf#xPZK7mc(}@PA5ad_B1y_h%7FS%b88A5T$EvzWrnljtxz1NOA>8LGzeo<S6~wCnD=Bt!!%QL*Ll5<v3EsHB&Duxg2POj5T<M^kDdSBc2&{^^vNf_#{VK-gRsKd#@TfxRYEl5|i-A4g5=ac*Z8Nrp|QgDN3d#vxH|nn$Bub2sO-_Qf1Y?kz~f%98bP-9U6gZN(AfCW?Zx%Mv_LYys9!prY@JYbximsmqP&!M*C4No%UJY9a7OLuV%Q4HtmB^qfw1I;~7Cp<aiae>N1iCPl8qPgGDqzf!WNAv<n|*_#i5mPxGeR9M(N#;(A3@_+yu(c8Jpk)sO^DSq@6fVh8D1uYB)WzuHYy-HV$^882@&uGOfM2OSIwV89M?z8Eg4Y8m;?>0d&mnrJJF6!BWkhBuk|r5j1fUU^M$3P^xqb25DJk+L$dNXr!R9b<M>qBmM*XM945kL{i2qLOGa4=F=O_Axrr`$a-Eo+$b6tw?+_tKwwoi<_8=l-;{T#?~c6s-MOrG)tXp+7lVF3s+=fSh&{q5a~=Rk9iUlk`S|Gsyvo~vA?aDlIZnpT<(a6@7l4ag)DW*kK-u~w2<AQ%@pENTbaLzq;!)gyz+EzQpJm>Dhta<GYH=ZrM)AwDc2OzknlA{kg%Pd!|7*T{g)u2*UK*Q!IoKwS)BG)##?YDey|PmPJO7RnQ_Y|+I1?HiB|Q{PMPYE)V?XcRjOt7pu@P{S!j`{Q7M;XDe2C)zlZ10kf&QFME|^{sHf%P`(#HLBNH*WGBb{%(@u@Q#d%khx@C{7A4l2{pGcCcf0b|gQX(G`(So}d4NnWNF^M#CM@lvGjrn$Kti4Th$1A9uxl`ALdM^ARR4JKR!tPF)o@Cas9KA2ywom3j;bdl<M6_)qGQ(s<;?`tR+v5I`t~HY^L|-N+jx0?lRV)gZvKd6kZN-!dcHI9h=u%~(a5KZVw6JMT$dn;111qO8arx?0m6x$e_WWneqYZJWR8u0&I<JVl2^qVWO3~&FLY$G}XJ&*rVR%}`S?Z?P_H`o4>8e?-=QD}d_Rvgk7#Y$CO<zZSs}Nlwt7E(tg-+#sW_2N!$Rr^>Cp-*lRlTp%f~%EbRIfEYC&mx$ZjmcR^OtPjG&ED5kRvg1sa$vp`g|v&Fwj*h55q4JRa^VeJjzQvLc}WRgN+igbPYvj<Y#LM8PiZY%8s~_oRfHAa@`NcA%YNv?9oPvdk#OsE=wed7~8#yX7N;0d?rR5x8AvfB0NN>))m5);}JMv#adB%4LMSppv)OFA~?`1iDZ6R<jky|H~9=P^;5MJbACirZ;d-+A`eMu?8-1zB*})j{S5WAN2I4(eO+EZN!8<&P9%R%BO2Q@^P(hjPfd)D3qx%hU8c!vrlB#3#+Qm&%x=9yGrfvtWK2<!$&|ycQoTHRf<uY3bCq=~kBRg|i<(T1ZpxA=-Q(7bkS|3cixKxV#kAG=3|Up`<tr6YiKHoc9+{Mu-7%=jles4&v<z7z6H@0xrMOfwt+pEy%P6K%<$4S=Y|)hLokyig^K>+ymV{%^R9<s=jGqyESjRkQG|K&0XF5(OWHV@5y>xzciQ092=7{-<WhA2N#4}Q5k2+Iq`041$U#FV#$@WNb<bk6pZtRMXGd*jY%?>HfebtrbbArO)I44GgL88~Z8`h842+_4Fp{$##&`{Ok6g5u0%c<X{>99^qR-VIZdPt)jCE}g3`e<NO*ZD*~s5MiDW{4CKdC^??OxVvx6uf~``w*!WnT+xc4Xab-(PN>@GchAh`qIPWxLoFeM9gq|F^EKZnX-^}zI54$ixjD12x+=mPvI)l<`vPedP+W7`Ibzbj7uMhRwdzjqTo12gpHz`Q|p}iwSMvL$={S)9?29{d`f~+k!>8|X7nKW<8-Y;N~SWGjzi>0Yqs4Y{AHrJ+O`+_&Ji-fDaL|L6R@mYUyNV3%<Y>rBekMPMAKPBoODH%Dk6y#b>#{>CUud!K2ubmjmSN1*Ju?Lnwb<wp%=#wkW1Q&7S?ZuJoC9lWHMGR(?V(sG7BUL(YBf5JhDl`nG2_d5qKfO_@yX`XHcR4XF;xkLjgi*5xBz!9_=QgLlP?#6SEI!<Ke_s`|iWzK173uP`FSODu)jaJ#ZvkKmZOn;D7@PTp+k$1Fb}e4NN%v8juDXAfNz*FhRjELj*LiK)?e+z=H@5Pyhr86AlwBV6efezCdB3>G+EWiC$L10O$%daCp!RY=Hs@M6^Os;6MiweA3z*XAK<afEx2D8L|k6iv<|OgfR>bKM855V8LhdiG+m<E}*b*K>#3dfdmQ-Zj9i^$D=+v@SyTRgby4X6-@YmcnAp+B)k;BVFCpWK2R=5*t!7-CJ=x<pwIya7)Tg_1P&BRf&>l>Ab`W+P=Np%T&PfCXdW$QW0|xS5?h75SYQBv;bJOKgo+Raa)AOGYaTYi1qv28bYKAuE;w|ckO2xZunH7506`%GB?SsP5Ew{^1qIf-0HNJLfn2yiC|Eww1%`JxOJNRKSOpUf74Wt&2n|66hl4mYpg=+5Pz4ARB6u)Cf`ttxKo|uQh_H~rJAerrV1NP$Q4127CLo6$ObIM(U{eUohx^d;>)`+g4OpN74QL>P9d?+Y03ik-K?V|daF`%o2@Wt=<`h#R0~%m}1qnXLpaK|BU;+y$Kr4fx3KRxIflt5^&|pF>9QFYk4$?sgYM@UnbkIQth6h-1n7S-=2j@{zVX|~T!`AR+^(AYA#2f{gjbe?A%C8z{Z*Gy4=M`m5v&#6Lq2H+bk4?9^s`+Y-ui38C-0?-vc&g;zGfmT-=rX#dC=+LgG~84&k;SEN&^yzb2K5^;RuTSVVLcd1dXbMmmS-4rT2=Vz!xbO*-P9vROBL~ijN(n8s+oD!j}aAZf4Qnu5zC3p*lGF57?YTbaaKlI(wdQIH%gf^C2@Xr{`FKGzsNVL`@_<N+jVt?h3m{*LpLOEW$IHR(%(PHFIAP3d=<krWGqs&mZQcor)F%CVkKU+AchH99&BsmL?o$gQg0aOs*_KxrxxRvHYCG&>(eO;(TXIv&Q9eux|y0!NnI?D#PC%1{lXSTJ!A%wzo>L>EsM8-0&`>m3>1e6B5`4&$4RA7-2+77hm@a~h>as-cr*%@0)dEOPzq-ZkN^N+002PU>;_j%LVR|DCUXW!r5uCLgLg}7thZVkCmkJ`yF(j%U78=N?X2s~pfpP}^97`nZcY`@$)rnoE?Nf-#(y3aeJS3{bEru#0zMb5p;8<duXQnjpR$`dy&K+N`>%rZxM>3kL>Ql4f(o;burU>*ICRcl&fJY2NLT(Z!2c;i7%~Z+E3@-rP(zd(!D+~!mM-0)*?m7le7ZnWN+`o;7*P|JHU_^=D>00U|CSsMh3^kF3Uf7nNia|Wj&B}g>yxzNX7!HDJ5Zhbc@5b?iNm?Xkb2UWGPOza<=D_TU>n*plA7tPX}o&v&YH<iE@>`PC+uLJl(Cn6`cu57a9B^crW~T#xL+XH4`~uC@nB!^AiRf_gQ22V{D<X>X@+HoTVkr)OAM>zPEut+9j_Y-Sp=t$m?YEKNg*x>qVAQqFK>}VB0_gpj(B13f-<l8dMme`!L0i0_^JheXAJDk%L3!f-{S&k;F&}~M6XzEyRubMJh`}a9ZK=!QU4VLvm?%e3~~oXD>jpQ#kAW4{x_@qJy&SCT+e4rE&4k*7TSNTNEQlvSw->+&2w2hn~`@C<QyuYs-xo?m3sgv0u>pH9EZ!0zKyS(?M70YvgH9D_0M{B3JDkuu#BvCHn#YdUGN}J+-JluH3&+_#3|HVII3ZLNjV{X&5ynt2@TCAhZsmtgUnNnuZd8`PW5LZGJnXHBI~dMa|%$+V(Y&`Q$j!{?+$rZ#aoj>JP@NLNR@eJCv&tH1bkt~L+kK?XchM%CL)VTv~O3v-k|Sf>(h03+4KJee^T($A!g38L~F!a0d(~Rq{StVQabGaBL|u@QlPa_pB6X0#$;=m^p<hH$^<7Ko!CdRTDTK#@(mHqZZydoxoaE5vVZdf)d;tK{S3eEKW>qTQid}K;Kb(Raz5`ExuSO+b$gleV*OSg;GNR(a2}ErzQYeUtXM-wd3*NI;6&R8#EJ{d(w~Gh8*lMD2BL=UTL4mo9AhatdQ;O+D}~Al-yVCvw%>Hb$r1u1A7tvyQu%zZ_~_Gr#B2i)hl2sVRE@>kwa8hFX-tfEHWQtW8HD8MA)_u+ttm|62D7{&(Ae0{5gCQS32^+dTS`HNpuiZpF(JJ1H5cLk<VJIf3r|;`3n}v>);<L(PZ>29jvT-HW=<W6ov|=rR_HyMhcd{(rut4%Eeid;c`)E9@~DiLLUEx%b?lJLyLClI9ChOH)$U|6?0qjDo>hP{#3)nBUloD64>imEVXr=2dwxyOOCO#BeX8%L_(M=Ttv<Ka-2Y};0x{#cascajSK1EFc7^&$ZAG6ZND_1$RvLuNs%A1W?vzQaAc6om$ExJqL_ToHE6f<rl=TeJcH#|?5|iDwGu8&%Z-(}YOtD<qcnmYuXUP&1aWrjd835WW3(&rGH_uzs#Y6Dg>eW}iPWG)snClUL`%TK@=WNXmlQ1+>Jif*fVL6;;+6aN$VP@T5`}siKbqggZSKUBk+Y@L?hP!>31Xs|pmDjzSQhdp%NLf4C;2JJfrzA!~nVpZ~AgSrM8?Qh6k4{hd8d8TQj3F^GY1cXhwm(}239seHf<<UYY1pE`;WBgdF%LFkyPPQ;RUmT9z^qiF?bk#7%iE#ABk|N_c`L_8&Tvh<ep#OgMlUvlSB=65W1IW`D-hp<JK;?AO+G6Z(7_l3CYfrM>4G)BxLZSrgp2u8`RyS@^Axvx#S0ky|5++~Y94`L;=49CXSqEVzTmh;i?954m`BSRy|PG4ySHYT2Ee>&4HEnFS~?=LKe(D~BkL4p+~y2{S|5N+7yHHX;R?CUiLb)5740j5>xN7vx-!TRjV{IhJ$Z5^n=Lihmz+KV-5iarri9szLwc6U<P#aF67{TM3W&wQ?qsNyh>Z%c$*bqfctrB}E<C0a6X3)6Zh?OS$93WEkl=QBY~l%8UVZIVub_*mrVb{?(9FIg?rq!>tr<}R^E#OFyru3V*c%sM+<s6*Q#Pl#bLYgtAC`0Li_Btx1m+{)BnJz|dVkGo`Zb8kUDqJ<K%`JTz*Fn28{|4$@(-}Z@#jJ%I803?E21GU2XGTZ9*U-u$Xeqa3xZa^Z@GiS0H7cUHg<Gk*WdK23nDAXLkT1uQ2b>xf|vN<+@KSW+7h)1qy%gtFeaN4Uw|W+!94?i1bQ<RQB+#&ohpi`XY%^Y7CKGd3xO<ocrfa375_=n6FxS&snrFgf}jmllyRF7Bi{V}wvoD+?X3g&LF&y0>#lt#dOI#V*P%-Y<0*?(yRlClr4o4Kzq{3n95V<L6HVM6QB9b1CFsy&B+eqP)DQCX@$V<{Agl2gY(tMrie(t*p$#{#@H<a}h3wXFq%xUXtiA^vRWk`sQ21CV67H8!+xIv0n<6O{f}s>tPza%oJ%)-dC^^)gu+A?;GXKWD#KjUwfszydL8|y|`YIQ22s%=fvAMJ%*tSvQFcdWB3TQsMN_BY9@6j5lNnoD&Qc5QaqGfs+T5nw`9pyh0P3e6VA)rT&Fe??hQw!D%H~H#TeZ-!R*jI^Wanod6PtK&)^j%oq3^!*Sdf)Yi;A!q=uJN4{M0x)Z7VjaIcfpMl9hwq6WMzzTVtWS~Jm{l`q#dnb@R(X{;uaMl+%(^uCb@<s0^K$Q)i+s6)ymMhm9uylKvc{qU6YF=3w?ph=)k74KK5IXS+YP{AFpkP{IMp_dsrS?u#_v!O1$wt#eN)wDJHmQb~OIAL4QP^a#e3^8S5sFQ<fXHcYZq2oCpEn3wa6K=FUhGlR$xvv9L@ClHvN{zo}w&iy_VbzhIak37fH~I%J0V6~=(fxfcp+rj6GK*omW>BTWxB&&iyWe?z&7pc}Wjo=%9iJq&D4{i$q|t-ycVEMSWh(JJnOCO`~=P1Pzh<9w;gxFzt6v%<9em+<bF6p8wZfJZ`e95xlR_v~apH}QG=V<=+3<<Ft;XLRHyxB(ANke?uby9OZA!up4IExv*dATL=U-fYCecwe)3Q=yWUW`_Z5CbSvb7_&-^v9F$*b;i2<iVt4(UZASysD*j{Wt&3<EQGvOl@jg`G^2(|m{GFJ1~eh!HQYJWe1GoB1tgQ2cuw~<_H3y1bBmWZb^KJ#j7nUYF*oY7QQ+ygBb}l2kE_AI9#)`25yfq2M_8^ctc8qKW4WhOH%nHG!a50szbS)GPdZ0*FkGkxGXCfA#U9E71Z_ah_av&bNl26$0a!slW2@#`(yVlTnlY`u%(4|5U)o?Srz%>*z-09f$A)#t$iP2=B&QM3D#x3ogP`^#*oZ1~BO14w3jZFbVtM+fSRSsb3$<Tu4|w~2AS!LnMi>tu5`*GRLvpvaMetp4IP*l2{4vI7RJoi>UiJ%Du-dYFo=_d$MAX9`;Q(vt+iSx3K)oexSQS%j5~B+w63tS?`nY$g_Xnu-vIpjRX@`doI2hqgeJ8J(n43~NyhBf7RY^m@P7+tO9`<jxY0iIUXNfy#978$QkPRG=sepr;wuWEieqvt}AcedVLNKu2*Kp$(g5tvcqByEs>WbT^5{Jm+`P4(w?#C@MTh{V$D3%}x_zs*~$2#liehh60<I+NTlBaG57bFl#w*PLT@G>|k!34SxSQ4rqPS-ZT2c|_fUSpjz)yF~zvuU9&BcCt>`k`&v@h=^JeA)xoGF|<s?Xz$~#D=Kl5v{Vpp<ZSQ0vu!l-#vYQ+X8)=(WMR5X${y+fUL<Oso+CXKs}Ej%eSS!gCXh4lgpS>G3M_~XfwpZGHrL;!p6Cc9#ooo{Z^;!hHta;W$>B;wKXZj2njP9+DYGh!@R>iRysnlGzkRd*n?p?lJz-M${y@*g?EeRs%ddQ(`4Qm;Hn+$OW7~jNO{snWv6Ze%rHqbnct&G2t+oLLAU_Ww#_4N8J3Uiw+ou!($>s?HqV?@M(%!sG00y~8Ll$}K&ns_mCcWNVS!xv_ITfLmqH#I3**{QV0LsReLA9L`hPxHhMTIz;gbhWEAIq3`SP-CH(@xniF7E{rOWzY-QT3Gn%ep5;CA??HM<?V9xocUv!V>kz;i_sVBUDl+?UDzRtMVFkwcC|kZMvz>cplsiOh)3ZyW27JN`1PjiJkK=0r~$SY<XEs1IL<VGnvlm_%ey9V!aw@`(`%2t294o<w?_*))Dp#n(4-mc#u|IdqWsl8$d^lK(%R3ZO}HEMXv6=ND1>tz+e1gOa|?gs}`)y<!pYeX<<ShAVS)M1hOkwZWvUHmKvq0h)HjGbiHCcT`bdKPH;f;@^y%aEI_GZ5dm8>^Eg)v7Ck4#?!^KkW@}tt~W33lpFn#%uGShaVjz5yp`r4$Aw%FL~(L-LvskPxD!kYfSQda`|XwnY(}s*yEw#-a_yd{3r5CH5BL4*hO3}Ci)tvnCGKp#2QUNUcEDx<%z=G0Ygy!|X7;HLB3XC^nT@!meIAY_gZ|-}X#!!y&O&t?Ij7Xd<t(;}&N6`zKP9y5U%_acZ?YlRsg14Fqc%&aUF=Ni8&RFYD|Bnb3CdnoNv>UL`hO;?phP7?=bm?097Eoiz1ssAzHlbxon<|PZ<v%?0N%J9MY5Iut>ERUI7D}pGXVMzm{r?p$HJL;0%TjUV3@eOf$?JStOOqp(lJd%Y!HI{T9hhLMRnXg#gnA93`iSX;1&8YQV%U020&?f=|xF@4AA7yn)_-p?XqUqx8T*0<neyW+8piQOq0K8q3El`IFd@?)Ij-UeushNR^b+q0EHk8ot>1%3Cn(283_ob{jf37=$0anLp8Y)(N_N&*D+_BK$Rx^cZ`iv$hWGaMrPE!$&?r~{inxkAgKgoIy>=3h$ARp*$-RwX3o;<q(%1w>?ack=>N4Gqyz$HKV}0pTm|f|xy6$`z{W9v=j}%|8gdtZ=4^_8lhuf<SWW_dbq!?F8?+f8wCG9g7rC|M-mt1h!^UzA>w5%Mpw*wH9Q|vo$tV?wg(dyoE!HdHF!L+ko#}Kx=t$W;3Cg43&`y(^p$YNuD!=J9XdAL1M`T3>B1DQp3$!zG(#Ax~kWYrgh7lcXFy>9K<ZZY{559a7<v%LP@HtOiv!J57@ySSm2NPT21U*JD{<l4$tgO)To;uK>Z?Sr#lzS*!n}`*lwVmMVd+w-+9T;i^_8lPHxVaCP$oc915KDsZBP&Tm?(+|Ua2<x?nj(}sB0v2X8X&>RcET23RS1p#4dVXC`am&Frb6Z`Rby%G=&yXZlc@HJkQmvaZdXV>A?+Vi0Z(+4rB9Ko^2XL258k)~OkrM_9kKm+VBid5aR)<ZkL)CrfO=Iqbz<w9h*FO1+mO$7<;X;?Mr?ikqJpeiNXrhqq=fj{TMJ;kai)DKUx&`wpj%&LR#2j&+YI#a|A{c0D+N9MO9R+CD9lJ<#lWxf;|M?C@X3@g_A#=cSTMoQ*5AT0Y$*VxAtJ0wBDNv!r3re)Pd%@31?3@AUu^ueZ&_~8yjj2S;S9Z+XnXc~Z{FOHyvFDU@#?KZ^O3Nm0SA7(3U2L6&W&_W-Drn}IxeTc7QmYy8uyv10DC(EI>42;HnPI_00YEjdw3K_oMpmgOA)FNc(j4Kd+Y$<tSFQ*#{l=3-V0(rt4F>)qcZCqh5ACrYjjT@yyhm7=7IHxilmVjP-rZgs!o2MC?C%a1<E=ENB$SjD=KoX3Os^KLR*Y-Uf$}KeFMKms&H(XZzP+x_?M0Wmn7eSBHVmTKIs~~LN_I43=;3@)@JfSpuKr9V~CfS$os;BO1Xu^Ffvv)$ZY}_YbGImt2kZ*03>?z5iRK+nTqE$?pKIVcBv~YbI^rPkQcA2B3w6%*J=;Uv8+*)Apm+lEZKq4FeL{N`dd}jz*R#IMf4iVyw<nCYWq8*;{8KceR%p%iGkTev0_Fs6t5Q(EDrQ26a%Pke+7HU$)7{`q7O8>#ZLmCVi;SCePKf_;yK_848Gf#oKUb8j^vQHa|ovY2Y|M>S{KItLf<?*{Zq1$6Y6kr93*NDaa*Eb@E3ci8&SK0P@3y7c0g;-E4Xl8rOVqfeIU65q38}9RSi)-%PRH4cF%E;wb6Mxk@~TGyCV)^+;P43pR)wPy>Oon*}>)Fyk7&p5p*+5oS>WW07)JweC9y@$i|0yNz3Zp9*e21aw}nI0gw!VdWxi?D-tPFkm9>ES@sh{Vw6<5+Rofeq6w7F4UXZ;jTnWR-Qxuf9`}VNkUE-^t&f%w-Om*bBb7vE><0@ojGd9u_ZA<B3W~A~4TmS2(B)%|)v1ddS^~0G;|ETSFYsRkJyb2_PiZi0idwh*$NxiWcZ$nFEQ@#tP$~Q9d={Z$<!5x%w3i1E$F@%Ng@u%hi}v2K1<A*>07)ccx{A<Y6q8YRp)k;{<b|E>43*Ez@8X39&0b99ix3oOzm9j%f!c9|1k|h8sNVi@szd|BD_bBC2WB32$+15p93D_!TARjvAiBF6p;USZvi`huEMQMP_i1`rciw6BDlc?2dG5qP5RsC|6nL}d!Q4*hcFliWwdsLB>EhS+t_#wjnXurx`kKhRGu7xW+DPB@53V1uakF4DXbOc!)Wdd!7j&;}p~N1%3%$gRG8ukBeH+-xrI>%xp&tp|z2&5HZNCSbkXJ9uBX~olIUNCs;ULxQw5ZHXmQjFI?5`@5>Sbu(u;{`^00<d*e^^bX;ksDIXmvVO8RY3`s>tzCBMxkxHhzgdD&3=H!fm|V21q*G3Q|bpT<EbcY&&3hrXM+_fqg5L!(W3Yd#-X`g&$)nFNr6-hg*0vFCf<ly0Xc7Ntv#vxb|8u4g(3KmT7&L5M9KX$|F}hMFwD4G4+IFRLed&-sKTtGdMw7<P8=<(GN8jG^(S2b-IIFe3J%5<)!QEzxhoV>8l&?f<@@&OCfZ{B<PMGg_!Dc6*ol!7=+_nONR(iii-jhsEh$js|eA{&OU|H#~ht)%KdLV=7FJA`0|w0KJ1ULC~p`|m{~7qU-tg^fMf!<N9A^7iG-GpE5G`5j-6)2jUo~h19DVRz)jCHA6#Q~5e`4eamOS>K6_r};o7@zK?h{ld7R3}w_nKOM4jO_jz=wF#FR^?z<3I|ilsJq3Q~PKz<Ud(w0r34=U_a{+~qvKYsUG|lwA)7pPej!L}Ps7376DtrNStWsyPck!=1dWxn15Nrbwy}0t}&T8%aT?><5UoiX-{W=s?l|n1xNgzxkyDnWwbEBQpYi`r5@-6i4Iqr%hHTdbgt*^h^vy8k5_BY10=>jk@334s7rSs+mZyNqqnrk^<<>-0w>Is+2(GH38TJm`EgD4VGT-@jz<nQn1chjb!Ypjrymy7rEHf&66V{#yL^q5IX{|fvobOg}wQfcsQ@(y_syd^8-CpjL2WUsZwzS12<B<n@n2@uclgG&v1=2?rTN<X*$7V!BGjSQyAq&2KrhLr*J`+&{r>m{tgfl5LfGyaG?-UVquk6D-^0?Evc^Y5#17m-w8k4G0@<pX$AY4y33h-k_$EyzPuQSo~<3VjQB0A!5WYls@u^LL7Ei!jg(a<0!Oz+6GS;797ub+cqU=_YIj@NF;P)x3m%%wVyRClRfw*VdZMlMU##c78{qPba+0nml#de_TQ=Fbm{57=CkxH3{W4Sg7EE&Kk^$%BBKSiea0<RGN(kvN0~Jo9Zu9+2TEjVsW9~3CulI%=F2LRoBRh19dBmB5JMf;M1!qnY0-MqpV+hXCVt_>*(b|ds@GBC3vw&gaC=^-dAO9A0mNfywQNVx<I!U`$A8&YW^aQJSF{33u3~omMPI5U1xUS{KB54o$)3CAswwM{1zR6udrE^a*o!gn1O##2_oQH)f^CcP7qHN{Yu4P3nT(OM9R!heVSm<y=AG-VP?|jZyj;^7vJWKDDg@BHlF83TH5u*%GE)NpF?!nTfz5C5}2B^JnUkD@ioWXo4_S}}4g|YHDP}~k{%4=_8Xh1}Ejz$?+(adww)P8-XMB!WU*=uvok04`h<YX-(I`l+(i~}N8E2)4aWE$=PKoNxDy#(=_0hEG}=6pS0oP;BcfP2Iz2}d&spf12(cl^WfsGy&&^bYI^T`UUJUe!wI=J6FkO<P=dr6~e61`TxkLX8Z;;dFmfhBb6H3wA(Qb7}uOMM|A(FQB)-1cU<lvv$W*D^Yw~3ga@on$@hgI*?)t93i=RvC7Sy^Vr4m?(VA)JcvOAJ|RpMM%(9YOB18W=an-lLX^fR64lVsal_*Zt#-9!50_9Ajd8R~$M>K4YT*o4?;^JnGw&J!xVGtdc7sBJ_Ps21N=ZHR)nx)A6WP>%(=Lf_KMjTQm)EuA{MrF{wt-QsloI8oy?B+;$(AD-yEy*hvC0cJj1I(p-=e}@@^O13Er{XbYGk*%<PNa?e_9L+_bCKR0I!y9Vq`5pMfLw-Kvk%a0Qy7H)!n?AKLDvC()C#4X|F8&5Ssum)5+q`VvYc8P(hi1Qi7#vpq7mhh(HQ+BV4q{#j4a5aH!*koUQ!6(C|)TNI|NoPz&xf$P%QsG=ULTg)fCsxg+>!qVrZBUlv)qhJYIYwpO*$eBTQV70d7-*B|}%l~MF^5{7iqmrJ^<{X8Nj2tkLaoFdYcLObk#M>I?}v$sTpn7AcDhbUybk9#2+hPI%Y?MA3&((wtFUyGHJ1ieyjqqQsSZ|IuCpLGCqFgn%dEfh?1-6mrwjQZrS@{7hTdWSCfTj;7Ej%>K!6cm-Ro5%kyS;Ore)c(Pqq|T>Q@&DBy8GTrF5Y|fo(MoXCJ7jSX&8i#CpCZJpOS0e3XqJ`eY>&7awCE+cce>Hs6D*#Gb(<l$AZDh)@cC=Z+r5i$G&cp@O54>$7vwYFz$UNd4Ez3aq);5eWaefE-49CJ#<X|S9li=x9_myIY!%k7;CHW}{ucpQ9^H2n9E^<ME^quWp-A}W5Az4!OVj|XJpaAP4G#{Ha`RCfI0dLTknT3-K`Hk$W<&$m60lJ=b5<<`9viT*5P}r6I>+rO$Rk#%(KsO-Q<dwga?E2VQ*p=C{cRg=AP%@5Wq!pm;5C1zbg@g<QoP38ZxoUSW^5LLFMpLRpCMV<)V_f;Ah~7|CX}>=Bz3TrA%>Iq+ws3i9sucTN#c%TiVYASL`|bRf6=3xkoqL2oJJ1X>Msz5Xjhv)4g7TpS$9-_c|Y8;h(UDBMv>M+;U4u5gg8C?oQOoVs6tN#jpB{QJ@~*n6NX}k80KpuoT#>Tlp|-G@wMe>PtJ?+07%Zls4B)j?1yslMn<EhT`WtUco>(aPn0V3N+%#Wt7wv0x3IoLg{dIg<Dy3aTy(E%4Wc#ZZSm42O53FUCqdGZ&TMple$Sy~_vSI}+hkXCd-eGE;OO$iy!x_JKKI3(Gx#gRze0LMkS^5$j-!(~lsbguvMR#R2NaWmR;X!2*-I6~!ACJs(ERkcFDeLCmj^$X!GSUC16zMR&D(}b-$fmJ&C!a>LQbzpQF{N40)%NS&?rk7X8V8y76Fg2rUDAolura23wtQ{$(naFhk~4Z`SN}ThVZuFwRki+W9X+(;jJ>U@x5qQnhfGTMsqg)UKCz&4}x%~wV?x7n)#5h_E~WTu%gz}n(5BK33?OA-EL7vvYip5teEi^k*@@#XRsejJ~W#FatLg|{K^c{ZtV|c-2fJ?@&KZ;=cO*EU-~OHVaw!!6QJv+XR!9qsT!i%AP!?J6B%Y}M*JXzs?x^l(I)RP#a>gi<zeAjK@hFiuFB&9=W&_wGKAr^UlEZ}Z^g1SLQbj((q1V8%%n03u;iMERd*TFSKlEo`RC6Jc~V*u6eAL-B<H{AbnSJXXC+GvH3-H&58uR7=^%=0PM$v~J^Pj{Ld5P8&A|2nyk>BgYt_KEQ|B&#qrNDjf9=r{;FX}-&CBfIeE&V5KL35}4(d1nu|&2^2gFo{gM5+&ai590a#d9nJG!t{7^Lnq&*)_p?me4sSJ-8yCK#!!UD9A2<qgn+neF6w5PMLqbhdb&8Y}n+L7>!KE_K%3;SY?=kod=wJY~tpz$2DdV_3XLJK)Y#Eev2}ibV<+D3IVH>AKYpi&^71NX23Se3t$51ppsD&+TLen~tw!ni3p|aMA4UiJ{4EmQG_g2_t>wDW!xkVubIh4TvBtP$O7?5OhX$Wjn#3!VO$PP#N{OHxmlIJ|E%bug2hUbVlIuV&%<ZIDT;5@jy>VL{Y55&q2Rqn8E12wUfR$Shyh9<zKaL2+14rHVOw;sjk7yb~BpnfiSpfiC_(%%Ce7t({64#CIRL2CgUd#x&JLnJE=@A60O4wz-V0iXSBsGswfZUAE18{M2K?EU-sNY@Q(n0WZpgSo>~s-u|obBkI&#7{NP9r_Xa{XU_}U39puqNhHZdIkBfJf;+_mTT0p|{$Hrsakq+M>y$S>H_-_D-mJ*1##KQ~JS2Ah`XFUKQ2V@pS<!N7v1D4>ex#WA>s-vF{fdBMo78ZSVxqu@~={g}BfJ#yaRMCqgJWnFe<DXec9vj{8Eu=hTma0r=2*zT-9MDP%tXlz;0bdQE^yrzfPJ43HDL7KF|8U}mBdnAMtFSbI@B&t`S3$@#kmJQ>{lV+P|I6AZdt{lE<kv<#HpTDO6`t`boTc&^-ER(P%r`LC+)TKDD|rS006u-&VsYn~MhZe%z~SU%9`kaZfs__-f7+}=+{3?tB*sx!AYu?WQY6zO`3&&KB0(KkT_c$s;Ro@2B&tCZ0ia)o)~$uc4W_0oV2QyqbE(SHdeh?os7juVz<Ye+=E4`uh<F2%#b(a~BOk87{v~69<8vT=DXc^1<b00b5)U=+2$%IQLPLccqF9J&8<VZSA7x7Jf>NzORxsf4Aq0=QwNGa%%PAaKryD#tp138ollPFj_upGrR}VO*0i{$DyLw*V^Ab;qnA-~kox%=ZeA$cUHa4=fNek`NJE1L#Mc91id!P5f#(gm(3(S+XLYn=t+8_RpNH`2-`@*|1BUuN4ZoH<p%2i1~6-)2BWorRn#m}bl?0|dQRcN<WZGZ$p-3Nj3bOId+=IK&A`^Vd24uhdXCBDM0+A;Yl-e@skGMf1HFi$s*%7>oFnFvWP=XiJxYMeJ>?7$01xA`mR5mI99pRBFNZhV6oZMKRZ;EqCNbr2}PIV7`gohEyqI(`D`K+z}!2_$+P5jWYoMT6OUY}s@6&;YI?0w2EA3Kh9o1<jFfvz8DE6pm0b3REoy0>zep^+Vvd+(SK?W6Hgg>@o~ZhIbf?Y<*+`O#XMu$K&j*geR|1wB^XRY^~P|)G|!~PN@JdcH+IHD_s9`IO`OSWV&>+OOMY!h*bJy8=t9nn|Ub9a=tV%^H;%pFv`9@G%@p%WhJ5;wsWBw^P5pK?I;KQG`}8@qt=LnZW-n9;*KY)t)d;A#_A%nr<d##4vV)w={l=Jrr_(pN>g88Vw%6;x8s&HOOBo$k8?onL6fv~D2bxashLSngHK@=@7H(hn1ahhO~>vfnK}wW`ODFUZ<QK9Oth7P+WpuvMiJ88Zomi1I~7<<L|E;;Cvd)F<qfyq0?)PPSGdP{Gdxi{L<eRlm-fEPk<d<aY|MX)Q1~R4QXYq8RK_X*Kgkht>RCpXCR_`#q5Y=CGX%7!w=%4kl7Wxk{klVwJmvGZ0+;|goGb#HM)L<$kM@e0A&|W^8003kYl_M>?^ZXCuYets;pde{(8DVM@WK+%k%5nav!7_vdBbTB@F7Ba(~4BvVGt}Z?Sn|Gd*DHSkeH<r3FojFk?6m<o2$SN^fM}KxNWXokuuBOW%qUuAZLe_$L|~eOwcJViNIRG92_kIcaBCOkAE=(qC4*oZ6eq|AWzCU8Q~=K=<yKTKDmD7VDNTYDpY<BmGbYkT85#9|FGpmq)J!wK_Qm))gJt^MJyRH%1?1#rBg8)xQ7VtEBy~nVLpPBvWpQxuJ*zbRNM5Ie%(beiJc3<nOU^^Zt)H}3~QP)SrdQ_zUB!6$FIOdJYo~)U^xC-0_%5g?XnGCAM5{E+%WA54`eFflEvE(gzQ6+!AHAV+-SS5){ql<OCrS=n1z(14`_XXS=-&fwo5bZfBbiTrFY5{G+2o(7(j7+Ne%mtl}pIl4s3NUmN3p3665WgVim6RQsm8I7Y*{t4Y+$usEqaKKo<{p#n#D4UJ1(2t*N$dd-I5BBap%akeGeU+@4P;;?2?e{IVnK$*^f|V*NC7u#tyWCy+4gS*Wa)8rY`MAgcOgnxN-OcED5|qJPPG2K)RdVPtd+m;MHX$}Yn`n8HNgK<3C6Aa2?T4c8#roIjmO5!?I^hqR7~U>yg%M~f-Ftjq!RHQ~Ci6)G8WQOGPyJI_S0$o5M!2V&k{I~wJ(sbKmUp0AZY8PF$)u<6^hOuh8+nIY?(bh7}m8KJyF*9iFYd5;R5FbeHGJPoX#cECrr%7pdOBu_8()diFps25k+*Yr@n8HqoD%DSVrTs7P_1}k;Ul>kCQ=E_qMz22Dvi$$yha32Zq&Dg5*@qQBhV4?0r5C|I#JKbNDfC-r<Y{sX9QnVCN?56t{jN*su+I6{%03Rh%Uq2<KUU-PJs=*h%a*a1`y;d$yTYe{bes6)7QQG<ppN{e*$vOQF`+u-33Y&dP8XqJu^U=yeD;k_@Yu{0%XMahgmi~^R{6@rUTXxUiQv1TKZs``PVuoIJOYm2=6^Bl(s`4u=SnScgiDJ3zO&}3I(bq>^R2c{C<jkGCZNFss&K_uTCujX0H{o+Ik>tdEmv~4xYpEIc04Uz>%jFxz{|N-(e0cLEE|8JToOu?1TkN$Bd+AZgu-tM!M^&PZIIdwwiCs*Wr&p+;E&Jv&-i&xLQ!Md&F!e4>c@D@#XH+&2?4Y+#8P)wj8k`<CV0w$h2{3JoM7iz$5SM`5^a2Tp7Ko`cL;14L%|PoDxzNA*7Oks)XB4#QNVf$49q~Ep3MllWNA-ao+aCLL2uNWBKdRue1}!fWKw`|=<;VY>%czS+3q_>8Xq?HjClEK=HUh@OBgyx@M0`vK?g=Vt_ebGn|H@CUs7kqWK*DeuMFV}+$fm_PrNR(-5YZ4CgA9##i6K^g7ZTAf{Xp21G2}_2mh@!M^S2j((i^((iWPhNUHUaXUSgcigs?)OU9zhR_YW|Z9;}MCoHlJ>)gWP?&K>0tmZ}R~Lp}1mdTk`6VFF-T1ds-nWHPSj(}T+s>1d6gT88%7FIv2ZtJ?AGluljUP>kT%tLo93?cZSV*(W<>ft&-aWt`dAJ(&ui%}icd5@%4WENO4Gkkpxm^%R0ESk8{xAAZ&55ilm&Vl586e4YU}yWELNUWv*!9x!d@Ja2Kc@~vIZ9AajD>BKZP`d6`pIF-0L>IXgCU@^fX+UFZ#5r%l&1#I;5;JZB!-`8ja8g>L%_BUKSp+XLI=a>jA$>#F@h>Itoz>!hQf`+A_1Y+t+>T5m$a6zC)D;JIM0th+qYSBT~5BJznv=M#*1Ja7*vt8&C*T2zV1+-C_-TatC*7G(6eplApC&$QK)|vCu87xx=VJZva|5gAF$0AatOfstyNJe)x_RUG-SP`JKO!vZ*#W^7Y4lBF+FS&K^(ZYHHA=#7gUA975tE~c|J()GZmqVdPF=`U>czg@&yaKw;up~I}jK*zLjhtDF!_#;=sHWI>MAVQYpx<x-HK<A0jF1Yq!yJvY3qm5hd#B{f%|@AmL4ju=%D_Vw0%Za>0vbm_C~SpsLZ@^ihi|Us{hdMxWsDqArZ7g$@t>*e`Q&>JUzAh+gVdeU_|eCR`bYhu>GJ7EalR;@?AZ@#q*6lJ-fBmp82?$q_x%ee{0S-Se^F+jdwd=h;D9*5om;+)|Bt@t9Xd?v_@Bpi@%?+Gb7#f2f`B+5wtUy$vz;UK7y0*`?-L$~;?w{3NBg7c(VuIVk@tI1H=R>@lr)l2gcL%j(C?df{}<(Sk(BdAk~bQM^Su|nuh4*lLySLZchioMq!1`XSi(a(-EAf(c?TcP=^JIWmbFzS;Tp!ndMsCAtvjb&g(JH8RMZNIgzpTY(+795ge|`U-`$~(jFX{{H)r!+$7hz4WyJk2r-c7@8$)-CvNR1#<F@B>8u?SpcrXnhyAbmx9%44im}on};Q!AI(7roh?DJo~cRVq{nFm8#&v3toV*2iM{;=I$_y7KnE<e)Ga3o^}YO8f^T08C|-y>|f6c6qA{;?taC!=?33jM^>2jzSDegFs&XoO4kdqJ%hvHwMIy2HqsBu9}U{Mg;|%}SYQ)H8#p{O25M=m?+62PcG4&gb~KBl*u9FF2wvK7aG&g$1HLQlNT>P{2ck2@p&W5h^&q${w{oNJ8hJBL|(XZo?=cI4BTnMYX>UyZrDJz5j0Be;%PrcLm^#;_Qx*l=5Fw2_uC-BZL!*X0qGxf#~GZ1Z{nwuwdbV2PjB8HGmI;!QcxBpYzZF@?g1j3=hmrK@<wGPyu<MnJI7q8{TMm&$MfjY1V{cFio2&#Mq;%u4yaKWs0y?cBd;6d8=KMH9hU(W<75l!5dtHGL#7h!xPNq;!KfAir89B56NV5O<Mbhy5euuWI38p8H&|~4p_yY4?PfdF}b*4iVNw2DLgeIj#4X~Ox7=hDI4C5v={AyFZFWK8K_>@VyIVDglAf1!H}V<3^@b=(JUm01{&B~J|G|<Dvhcup14Ms9eS5sC4*rLR9zQW7Yu~S@M0uPdt@%srCs2bwZd?9xv*m|*t)a^wK^2JFkLtzZDmoh1!Ut8e9mIi%$wE#ZFmB4HWb$e5N-$S08y3jKmv^uqKY5g)S}$vK~+RlNcUXLk}pZLYa+Vqy1~Wg<a4c~091gN{h%Sh{>oOGqaRd71vw1|3&p}hsm_7{u*+gsc5tW&Xnf?AJ)9wLbgsP_|B0;1*q~!A-$4!aY;_*iVQSSh1{cBKyjpP8WY~8Q(8Z_~q>2=hz%IZVPvaPffI#(t70}Q?B0gT)RRDeviL3<(oMl;7!?G%j33VkqMX5_U3c?%;WnzMNcOzF7S8);E$b>Pd8nJPJCm4c7bnF2FWP$+$JV-Fb1k_Ayj0zDRz=r`MsvEv*NZA`%D2fb|>|dYp)>5efVK{K$0m3egc3wBEKXzDV4fjT(GNi6Q|8p0ia}Z#ejPcF(=)G@rj?pLl=ZwN6AQX!K?4J*_8kbi&ltkACZ(SKyy*^`|M6++ib5yMa)M~&BpMhe+*=m`foU>S}d@L2EL)D{_s!CyDYC08J8eL<GrOlsr8AjOo{b;)}rT0=k8aDPo4wM$c2CVyF9(9C`y0j>5qmD-B9$CKh9;WZ!hVn(CE)9R^qV^h${DC$;leU7~uSRG3-ka18d84S5tsi=;BogWuLAa5(lsc*!gwH$OQG5HiH7qx#E-hi(@BMJ9hT+nxizTvjZq7~}dYDRXuUg7Xy{njK5XPs-*LG70v9r0jdp;N(5XQwn^`hd(hRX9?tCei9LREL<$*UgZsA8=yE-F>2)D0Id^s^>zC*~p*c9GB|NZ1N?uC=*y^MkxAws6+Edb%VZSET~o!h*F+BWe9E8rH=)o9>>E+L2dosiA5#lB&sI4t|{e-7;>f<wUKrP&|;4sU;2+Sd>*mA*pp6KZ{zaBVTF5BSXn>W;46Z{d`?5(+{;jTX1A4?cxfu>Q!OuAxmfRSgZv#p{isb3ojqF;(~&gqH9M{l}I2{F_|>3%BJ%6>~GSH4O-_x8Tg=k5_G(iZ7Hc=dk+cIGR^`yn8sO}<pOm7nglI;4f8lCAPf{u{1S18m2+D%CQLb9H(g;cm7*xj_Q%FUMJnW#b0YA$ZZ=hQS^IrkCR@$448<rG3R5ZsK@HZbCb8ZuQ8C0Wj-ZfGDVRaL{Ec^c9hIFT6Vr!Yf?t<sptjs(O%j}nS;wU!!LNGN+7?$06}CbJ=7s22Xp*Wyk_c}Y$ODAJvevHkBhaw+rkpa06~L$d@So+QV3UCb7&xbHrfG6h#Tto9g_$!ju1aAi#LMtuYC~06-N5*AsTC*UL_C^cF;{j12MB)8p<jX<fHFq$J3@DuHgjdk5E#O-;Dk^%d<*sN8q`(YX39|&bY4cqH=ON_2H9>tEZ<i)0fIw?^Z~&GP6p`B_A!Ui)9Cvj9Xvb{7TN<y00{)JKmd(p2M1Q4Mg!gRR_o;@{Px|3kD|S)7v}=sfr7bf&=KQf`MN(s6m-|jiGWPsWIGBQ&e_1HE{dF-{;(l@FxCu)?~fQguRCWF2yX{PhYu}vI3JXoB$TX8tqt1ix~IgEB{TRuKDYHbvE3<IVVQ66(knB&g$FL}RK~q*n?YiuW+E#k8yv5(#&_T(6-)y7+O*-0Gg65zT$qma2-KU%#8B<%o?|qIP+~g5L=TK~7#W?*?b(mf$5WA2Diut9ur-)s0|mrF;?a4-;1LN!#JL~z8n>1hd~B}_ho@<RUmtC|=TtS9%~WAl7qYXtY6kC>!TzXJDiKPfF^H!<mU6VK;#6oLh4QfCWQ$3^S1s7(ERBb8U7BWTTvaOrRR5()hUd!gSQY+;26NMY$j4r_NmfN&cAkf<VkG86BX>`ACMKMTy411Iu@=c*Q`FsXV%st_@~3I1I#nrh3uBUtXgW%kd3&~f>^8zDG4_DbV_Eaoh@#|Z();Vn)}TL_I)1)l6q(F2zlbA;B)rhLLC+#ntkE6u_6we^sMMEvIuk$w(?9?qAdraz0(m?fPC^*Y(|x3YhtrLXg-Ya<usB6D7|bZbh$99V0Du9(00RK<+X>d#qJec|PVk-jEGqklWi-6$l++OUl(t%cjZ#iYgT&bk^47ic`r437Fz3xf2-{x)NiYa1PI#P}*>Q<~7KsNQbJPL?iUeh;`7AfBjGZd$k}7xX^oho4KcrVMe1}d~k25iLH1fE_4H4u0j+}9FWJRu&U8E?)!V3O>&9M?Ao$v?`YW3)(H{}(v`&zBH;M-lQShK&J!`4VyhqB)j7tP+d+R)llu!*0@N3JAdfFhSY*W#!BON6+uO}NNJk0+~<%PJk9fS6LldIHF!3B&PT_|~XJUtZhg=xP~%B*pAmU4TZ{I9*(-2j&wzg718d&b&}SEXZj@l$`HQWq?@Ko^0LLZ8gimMwz2cmSdnKZv!90aT}qs4D&=tUSNy_Bu5F`C8GB6p#t?G|5T$hwZYP^;W!W9I_I4{r|ZY#WSS-*(8f;%ZX$_vGv@PUCQLId9u`miyFlFyynsZ$NPP_oK>V~EWDv$7ReM*|g`&B@p#{74csigm!3_nxtLF#-yh>UWVkuG59lR2QuJm_$*HUezBbwi#@>__|g?Ms)eVX=p#rA&$+VA`Lw)t<<TzfLO$n|Q6!KCxt*;Q<Y1tBAD6hz5K((?FBlPWVu^VG5gC!^2bBxqqvmJV7ak%|}P&TwUt?zcQGSa}hpX71MPr-{ALe!HdbcW2xMp^<+l%pT;{_GBbqz2*LFjx!e%g67~=cTyVv7r5yk8BcS{|1baD$;Dh4WPu8xib!9WcV!m8JF;fZp9tB!)LajpdRqwHZE4q}!T2tj3+aB;Ht&2w4a3Xf<&|=8V-zpR@x97eyat6_^fiSCD-1DCghvLOrp-yOzE%-BiTp9Z#K^d|)8h6a%fQ(fKjjWV`tI1TVunbCT<PLTe~9Yq0c<D>alg!x1JI=Ul7ZR%$kjDft^sjQwHh~$sHgkV$j9}EH7ORrZT*8X=C2CMPqrK^hXau1;IImthge#!0pj!rAb#O3e?IM)v<Lpd>BQJWZ!=;VY-{}9Wu3I`ggw${@MP#pHgL|8TG2Z=DTHgtc4RCMJx<8>DEoI*^JdcOd2(~zh`b@V{@$jg9u;9NX4Qe<fNr7P_ek(jn5oTT>S&#15S)w&ILt<4Pl*HKDWW0ejVI>oQ}PvV3VnkvxM{?$TLC)+aa`m1K#9uMEr;id6qeC#GqZz^Xyp9`DCgcRRNKy4Amos`5Ut9b@~Ak*Zh4Y(oyx!JV6_}cKW1dV%pjPG^1#=4Zteg@-MYgzBfcABgBoqP?e(=oNwe)_`s_8*Kp7#^`j@Cp4r5+Fz(HVO3q5qKT)m<Mv0nRtqKS;bm(Cp4gXmkwuK1C;*Ho0+!RAJX_Np}^ds`bDqm_hxNyAV)6b4qd=361C3&A2kXtzxXFDkBH%AW8#92!L0<r;7J-esXO-M_IzhahqWH2KXb+8r)nWB80IkgO8Fw@=VQn;woDLEv}^YqOAjoB1Ngh4o#X_pXrZvYmps0Ooo9GA$ZqSPyh2S3KaBxW^0p2MoWp5wHdsA~xunVwYA7`lY~I#-^RM;=;(Jj!Wt$DCrs;h>oYCI2fAB5OnOQ&=?I<h~pkS*O!|dyoBzpusaVOyo`EBs_JCUAT2|0C8!iy_t2sqR1Ky#5f8jFcbiO0x7<Qfxzh~g7PSH$8ly5#D6d<n67z9u1iIm38o0V$JhV)E#$&64&k+T-gULJjuN&H(nG|JrxcD6<D^z)WOZUz{gl~pG)#P;fS*=JqPmggsCfm`#0G~|AT;~OLoKK6GX5rU8(miI(b>wIqciiek+!*mcI=zZa7y+JIIst=+=p6o=0DI!)D{Zb>rLMM(4dZ6@U1#?aoh{VJw_*z4aQpz0-56^d>u9SR?TliV*+C@m=kI-W<v3$@z5Nc2eq)~Gfz&*oY5bo3T-gh||N7v+C`kC2q02yqm?qJBvg~(KNe_{VtzxFLqoof?-*n&5UGihHVDcDe22F#U|EKD?&!^ON(Pt+aat;q?n~y*TofUgSs_(sJno~-MBbGFP#_~kysAg1F-`$#z2L-J~@cVhbB4jFxR&3LJ4#FPXZdcIuP?)-nMm#6BOO=Nfd6Fr@%9Wvjt1~smhQ1dq_m+{`z8C&otBRVR)Wi+MHckQU=cW@CFv;{||E`5@yHmJZdYc~a><gcPbJ>0Xp@Jd&PNLs{1g@r8uo9r+Ok-ZKRntHrCps?C8+K#>kpXF3Ch79#zeKc=ytCB<eK9=h$H9#w2dG$MgTEd<?2M`;Du;KR-=*=`HijWGHD}z2odbP6{7_E0jom?(w}(yjmWMhFV5tmE8JBVDXp?m_7HOz7`JC$}x<M&@fT!_Sq*HEAEhxmh{daRX1)xQiXoAUFZ%42A^iOz(Oroy$Ch|S8^^qlW2g!;l%OE$|T;9;G&9U<f#qs#}akc@?5IV?FM{=C%;N$xYrZc;P0U#haqlvq!j=(u#&DKh<cBmgniu;IDkp%;l*X05-v1+`YZ&g=P-ynRx2=pnWIJ`4$(Hwb9XIgkRo1$<QjY8PfBSAILBfp3tONw`FguLHiMwE(#a&x(0>bds04h5^wu!vl|pP^XrE>uZZ{;^bSQ*$x-0lP8THm|RtS#Mwc%T++GdVco<aKHf;b*Pu!-K8n>8ZGvPNf497m-5Cl7KumbxL!t!0G6)-{YDr3EQoq{B=}sXAg>s36myEcOvgL=kZ<S(Xv0kJ5?SnXpeat^0-3Ew1KttU)M4PYU~9L)N0U7oMC(UXBd)!fvSQRW90oS1J>b&r^60<=Z65JU^NLjm0wXl6t!ONYq>uB}%``*|+dt9AyvbdNu4(4c)lmu?BuT#2>R64QsW{M}W(UaPswoSj@KO}><sc}VcL6ju_3#vc^5Gg<GN1BMz=7VOrL2Ou`bUFb?7mpUD?`sc3v2DcC`qXNbr%&<p%qq7D#oY*fbT6m=7-uS4#wMMW1=_gGfy2Ez#To^F8IFPklZnQ5C5SF;hQ7Sp4oeaG4Evg%16viIdb6ns!i@>b1TqydD(fWL2Qy~m5OK%w$TeQo$N7}pQK`vw`cyAjaMQO{Y9hsml(l0N0xUKHaF2-b56e%uLhvRK^n8OzpMTMuu0Y!F7PMAT_hMz*of;TYQv<w+j6eSTThT8Jo&?0=wqm;FbPbJU?Kd#Q&}ZJnl?VwoZq&w+c>Ai&+t*xLvUFNTfGtjc$xxEx9)mG6;1CCflDBem);Qg5^B&_kD&#z52$v{LIY3P7OSSCT)6D6Vl{Wqrq;r0xYMl@{59oTKxdBC-lpDe(QAQ-Wg*F*IIwZ_l1^&gX*vE}U6RtN#6sF|iP5)|n_|MlZOFV;ok1C{quwqp+w)tgyvY+R3M22!)&(0rrX%Pp*4&LgR_Ca&t*%r<OKDGjf@}@o0*@GUyx(Fh@@Sv%G8svtptaf0#-fH(Zi7lf^HFz)EcsO<=5Q9^Wj0HSW5ftdAE!kx@ONJW{?iUt&nTMF>$Ih|vSSSLYqZJMDu86(Z}cFFs@pz`&X-|b&VM|ofLb64;iBX)39uS={s#ypyst|PKLH#NQwR}$Dmgi9I<y=oFqOtBNRXS?#>^-;eR#KX^(aOXH6pLtH%&vc(M((F1^c37NN5^PVqXR5ea!+oBOHMMV6_F>FI1-?B@ednr&5v5N8!Yw<a=tJCJjlD5JpU)Id#1ddRsN%e)Qx)!Q+LB#$rL72^%g<MGN~&+d>b#nkhri21a}FEdOB-*wO?bY5{%3Lx*+QM2JP;C|3sL3V?*oEOIA#5pPi-taRKjgn?e;Yy0QGBR}J65s)ZMzkFCHhcN46+i%QHu;v_x=^&Ok8BjRr#(-#7XR=6o&HKzlG=${;a(phfLP%<hMfqOcOf2mN=lcp@|Bn7?+2cuEE*R~H6vJt&1FD~P`Bh1gV@Ilcu4OXpP;7SyF^@xJ)69~(N65*4fF#W?z8U#&-v4yaqiz37;{YR~I5QIii!(Wf`J(h^xeo=6|CuD31O|mpBO#mVQ>6_lshhRTtw=L#cY~HV(H`-&5a9AA&8a)SzTnj!K{=2BuK)#0g-J%agHz+_HycP_LGTxy@2@X?t9#U^XYQ#vn=-<%L<I<^qbvi}wg>`0Nki1tBR^AnZz|fz8H)RfmFSc?g-<4zZ%<%9X)hm#6z`sc7mnhco8eOt8H%W_!jj}u=bJdP#1!391)62`4B<+R2egJB5Hd6K+d=e*HkFni+d0^}$8n5H%8$-tbR=zk6Ckex<RoXV!#V)@s5z3b>a+jW&w{)@htnyDP2grwi~TW1^I|75iVaWhUwm7?{@FNZ1op9M(_Jyh{Z@<5o2v$IjW{cQ7#4C>)IquFg5*F{BJ&(c`Y!y4Z2vIg)^-v16V=i>NeC-Y@+|v0UkidA0d+dYn<lNO7EtB0PpA>Cr5|Dh>2uJ4u{0}L=Jlx}A%C>c`#A!-n0{j+Ay}QD8^f%2mjz9BkbXTv^Z8?}w8J^unlUzb)Nlx>YHcWT!=FVO@Y&=4GR|yq=a}{v+3vDpd@Qzk2qgLV+1?!5^OvJI!_#L4J<?gSWu&J!{-2GS#@?eF7Hh6JIfmbXkYl@8V84f!c5qmD9V0StO@#-EdS$0OYU;;Ks&?h!Qwxpll+8UjwysXx<^zr7)$9*r;VNa26*&ctS14#8K5iSjPBiE<u150jNy~n2(5PIlF(8$Y^*IKNs4Y7VI{P%if|LM5H!jUQ7a~i*n#s`lAjkvO4F<Y~)Pu1$%{zI~nu=g}3kgq8Dl#AK>tLi&xDXbE!F^kQJPj!-`ueU|0=j0fqLM0INj1!(FhMm8m+{;qanz!jZiE68;pmHYWIk&;%chA(<4Oe$MactoaYGB<{x#7nHE7EQ=_Nr}{L%8xdMzHC|2shy=P-WNaovl5GJ;#=5Lqr$M3#O=cnLs3O()Qp*gQqM?0o0R5Kte=B9-|;`^LJ_6du3=cPVD-rLqOv<LV259A~;^ng+KH)1W|>pNLlq=c&|l1BY%2)PFphnP}z*x{z)@Z!9M0r#UU_H|vJNqZ*DhcH-zAst^Q@($zBgwqClx*B=i=aIM7ymNJ*%tz%<>6&@mNpqR6*)ah~L#rgfc`>ZZ}+|ZElW;@&jE@Ul__6`TDP|Hrtq69~;M<lg84=sGQ#S&Z{I3Dd0k}0!VEk`MW8!n}zf$B&|`_4yJFwS5kB+Z8OOGe_{-sWEG>ciQHearE~Vf-K?QI%wpKt_sylb`l~;E$2&i%dCnMk4MW86cgJqE{~$y6@8n@Vz`-gk|_m{mf_Ad&u>S6c(v1#f7dyC_jc0j-r02oPp-;HYBMq^TVn*9qhSbmEdM#1&)5l!8Am$q5*AJGAle!V2Ugk5J$LaUR_2~&m6eu33C=l*%Ly^UZ%Nmo|L%CkS(?!Cg9aZx~!X6k`B=HNOVN6tfY%xB}_03CL+T5?i8nW%p&zeW~=LPs4BQ%FM@ERP8-&@O<7@vK&dLP5B2C*^xXvS#3_Jh4xzv?r6Zo{k^IDDb)K(T)T2xq7f$RNNh{C?D>qBH$pA1KV5Ixcbf&uTB*KlE_sFjgwV47lVvkv45$(aVvnikZPw;GV)!M3~D$}=UvZX$TGDJAT-H`PNS%V`bi?p@=qduu!+1G4~gJOVy7XCFz#>NW7MJRwt&AI{bB8)SGze>G?umg6tyIO1;3>D>yNb3?tW7F2-ScDq8yH|v2^<KI1cx@K;oL`#})WAZ4;qM#L%hCf~`RM_#L6nYoK6zcgXkGa*_oP5(NWHYOv*(@)Wh`e=`l;MKjpaM`vyC=Iqiba{_k;4=8I)@{`T55HzCpQReNg}%r&t&dDyk+e(~<dAM<|H+AM@3ZPlhRfc#<*t+(td|sts3~xLXzvZK8Oqk*+aVI8~Tt$u&Vc+3PB|55iXlx6mF5z}gfXOw+*m=HQ;1MIz1CM<mR6ZBbhqvl<zeojNd9Jn{S0^9ADgc9UUn{K@3h7K#*M=Lx$Gm>?Ybb#K9ZPRM37^a#+e+B{2x;QLlyU5bi6Ks+~N(ENt;D{?f%F#IbyS`5Z}K#rxxXrO>2w$T_wwcv=>knf#>5dx5CmWvsQZC*_!l_7ZLB)(xYm2=!dh#1EJ3Y*X0lk8bIKAa^hb!RR!j^L?wEg3}?E(j+NB2D+k7%9F;Cgsh+T~K3t@T~vA8@1nHKE;RXJ##uC>~-rA^@Eq*pp1rCqwrrjQul7+Q--PDyHuT&b2VffO7l%96bYAmhi+ez#ae#l7trxPCiw3E0gSy72;0Hkof8MvrCmOvA=@v2C{b`Z{Q&O%fZL%6+zp-i(AQq5u-uB8O}3N%WTZUW;$FhQ+v&qeUCzb99W^0ZP1S8O4@N??{x2VBQErIRPX^|IL@&-g5C_VTHrHseuf@z>-`tz=kNXl8h>+~i5N|Dj-cfXjzOuD#xQ=t?j4-nl0KcN-8-BCLS5?j)X8unAbGU+{W4@^ECSz*kH+>ec=<sYF-mz&*hrgpknzjz<yBynhYRZ;_!5uZXXD#F}@j)RjcP9)@SBTmR?TO&()=B9jt98;W8^T#9Em=oQE05G@RBdJ_g$e|{o1a6{Nskqs*hvKu4R+FOF_OZ-Iq43dH`6mlxOGzOU?=q<G3h&(fCPHWun~6r@h@zjlz$TOhh06<@kz&9bW(gqp7f2uC#7%XJ`JlN2py>$E&YRSH?+~X;D4e@P>LP{r}RBw0yU0ZxCr0tb}4?K3s!bDJu%uv5VcB5@qUtJ?!lVKJ4j3=5Mi>qqKYEh5pzcbUkr9BZAV9hs5VPQ^VOzNk#2n=&A3K=4aF()<!q@l&|0EeDVEuT3fiFp4lvAQyGfVC@GJ^lw{n`G=ByM$T=*$h5Q?<MGwnvUt!I0f`+95rsZh~wyp<Ki?S<&*D)gAJksO6O1O`dsx?u>6EKlTfx^7jD>tz_EKpU&W8cWD;7FrCByOBEp5_qo=daC$*!y7D7iFdBy%FYw%zjOO@u5|%u!oXImPk=kP#|fl{_<bZ0?uQxYdRdOR0bXvHP=y`pAx|suq{rd+E~GUtBU2@mF=-Ix_^N6_lvRUt2|}P>;Mk<dpQB&6KGn*_UvvsRy^s1V{+2@94qd5HxCZ9dx%IJ}_r_N|^YYN?&Rxk`iEh5fG)S~)Q4G^6YU%8??Bl-^&!Mvb(vriB{(~;(5YcYHQJ<*QjH>!AAStZ~D`mN5rNp`5?TKZskA!8lvy3*rU*PF7g3>$14IB^jPeUi&;z%Azi=RfhVK7UVbNeSzBZ^z!;o!%U$lYF$X2<>@@=!_20S<y7EUJZ`HC89A)4~j_K+fqMb{J}UK{cBrv~BlkhPOhpX!v^=Fj0u@>5Y9!1#j|C2zRq&{FD{J97~1!C|_ckxL(h9@!u?QT)#OF7l~tbVc36c=m-aW@CjF6J+Q6aEJtK+?jaDIHuqo}JYrk%Ql<=hvO*|hI4f~jGCwHwCfOu{-7Yr_#<q}R3&4`LQ7pL@_KI!^UEbX^IN*FE8&Scut|0#69e#3})~f1Az5;sw!Ky74UR?oqh9Xl28%DLom28?!kvnYjfyE<{6!Q5y51{|_o~poq!2+2qvOeNi!4FMW*<Zd`K>&5i&Khhro%d&4*2%uY4)jTKPn1_28TsDYGM(0*m7FV{0#AzQBm(rqfg=CW#B%LV;Y^J0(tFbx)d&$;uuCwi6jO>v8XxFLz($L#3X2{HzwkUx%g}u<!MYQ)PR%<Uu~m~5{AA)w5)0jh$R*0x6SIc6L<kA_T$YzB9j7cHa^Gd4W?$=sCx0(=k@8F!J1ixekG#*&<rNE8ArH+t>fB4z*U^ob*fzAjoN1$J98h@|K~WL*H7y(=Z_IdvUyq0hAoGPY>@22)v#e9N>4V(ssyorQ7JUUhi{ycwcOXu`+c*3N!KSN?Xlv2frb(P}2fheMI)nty*&XSI=6^!GV5vybU+MAcq-`3aaaNf-1eD5J=H>XhVe|iWgX?S8Z%ow$DSDJ0fw^28V%|9uH5M=VcGVYULPvvX$yS>gZFWzolP1zpnaQXzq;FWFAR-##O&deB07{DE%>=G9Ad~CE5db7Hfx7pdhAcnhYg-8P>MvQ32OT$wGgroNY}#p<4uaL8xLW6pQL5|ZXL{b5@yCrNbtGZeSiV}T(F<NoU-AcKC#F>8iXa)@hPxI61%m?KbY0Bq5Ac+HiW6ujojZUivL4wGl?Yw7om5u|lT86)9_6^(&CYTU;)NI@i)*dX-3)$JIC^lF5@?zWsJe3_9iOy|7${i9xh}OJYSeRcYR8W9z+ag{ewFukF=#(x3w5e;CSaw<joM*}Iw0loR^<<os22>Q_#mGvk9*O82Luh|t{xSUXIIz%jmAFu=y3J9;>U{YJswyyweoPMtO?u{ToS9AA4N9R8TVfnK8D_j7m#)LzV8%{$-YN#OMX1SOvN7H60xdY&P29C9R&fNc%3TPyc07o!vwKn(tj(MTW<As9vHm+d7jaUd%!oWyVhdbdHY%2$GS;PB<B$0W=shT2r)ZrMm=jO)!)27UrHAY`;2K^=^Wh%^xnB7N9XyUXRj}u%uppf$yG~R4xYsrI05|-u-L{gD6yr&g?g(JRdVhE&0(7_>aN0rT`#I?#sA?I;W7@&_*?flwSEQfHLT4cxTWsI3l;yg>ofknn!t!iS;BYS2`X(#YqRr`f)TUcV04E9>1opqq8YCd23mbVW6OZW-KzIo9D;}F*)>laJBWzT6_-Nhz$$yy4V<9sA}&4U%CB`OkSjVu{7J{vlf2IJ1J`fJ7RT1qih13qT?_BhVRZ~^O^&3k2_EV;VtoZ&jt790X(=%bnzvNGd`)5>-Y6oK{4pM8XRP!Zv4>oNO4fK_0*pJunw5e0$dFaxf{w&y%D|hfeP%&(jEA_fLaanG4yCE@G_d3=iWH2UwEvb|UPN4NR#*AZkFqD(KDJP2XD4&SId_Ejo6kM9gS7Bl=`K%Lu;eSc;o{xn{MO7QVefI(=^0G0QqJlp6pxu|>?la$5e<OS4<{gE+ci1>Vau$>5l0=S-jI=HTQuu_U=xx!^!ouqj>N*lT{g};;}-z5o`q@?)p%o&eSBE0f65%l>JR-Z68a4~5gaCHod#48YmH^(4Z=1t(=^b^BEKQ7KqCr<G^`((eb={jtT+%;N3bL-Ti@a0o=}NkJ!ff}<0pNxbz9~i;zQp#4KV37`}7_w4-%rMLrYFZhz8gY&1X&pYPJ-W=f=^LqIU)~8S)O@r@BI~k!|)$0VDrV>vJyx4?my9d_9DKKduuXceJNiDq7<jexG|m`4~J=m1Ib!@xF#X428K}#CVk3iUYzdQkM^r*KV5imm$DvdCJdmUi+__$;g*9CGm7r%&~-~#Qq(q)P*C=nC^e)=5h`{(`e_n1Bu|`%nl5e$v&7Tj#6Yh6QOk^dy!rYYTYwumi+4x0V-2vtNYkvWs6xOl_sh<kxOB__WxjOHFu{a_~@jfa)HRBpC~W10ZXlYvZVk6-TVuYnKS}kJ;V+D^T_Kr98oJQFK*Wdlvi)J7~q3PeIub2;Ti^Sha66NNyZ#aqw`Yb?ECuB=1)GHUzW+(>o95qu~jm>?QSf8vyR8NtVB#-q(1RqX!(~@k7zN+r`5?d1bOCb<0%+<0wO$xLN8{nIpi?=5@Rok#VD6kSmeW;LSp2kvaF9ez6p?u-(TuSF0#W+N4*Uc^$qtinPS~?dc-hbmhKsF^B39&vay1Ctzmp+D`zeIIEt5kCW6N7FJwwK569V(6-8^dYgCm76#2_QXH)}z!gO(o#Gwlf1dD}5_ZiYVQ<eDN{wiMt@r5hYf&WZjwT$BdvG0=H`ay7b*O{x#z2ru+LHRZ7>~p}+x9v}^CPV@hJXCWCFJXEAWqD%%No&gNl?(a7+gO3#h8j~ikEE9fF?yvTi*ol*Z79mR47cpIS{jadLp-sD+6B);Vo#IkQjl_Rwy<P5hI#?oXpQV#%F5%HlaNkN3c=8Vn$DhktF)fx(pDpHG{Z4vNUwLHR}YuuzqE^HKaW8ik@fMp;<P@<tNhF_LXS~iHWPP+Y)q9>0?Yf1U23>nNLz_<UC=X4io!CTTa&zy-BbSn{nE;j`$7RbiOSvwQQ1)Aw>0LI4y%83JHxl5GajI#b52MOEJ9}%-8nFLr#<GGByUl^NU#fVW7qni&`jt(AEtY%)brv+Y6}nUuB|&nTxBlSUvLV;uTw%#OR1$LO;gcI`r>1pSuQIFGGdVD{smMEFPA8_PkV!UGf%DE8pQH~5}7SEy`uEbi4P5LxB>in!h(}!Y!SX(jd*COHXx5pZ&@9=HzB7u_Iyx*{c{!>Cw4N52@;ppT*oEW{wkj@Bwr=T&y5|CxJG%^?oe63?nJHILExbPn8^C?2?gyCB-VPuKyhX2Qm>8B##5AsUpD7Y_pyy4(KT>OqD0Q#W6BrDNTspZ8(;lvi%%;82}z-tlg;*<{)(KIH~_Uj6NnjE<17}ksY~*^jExk$L^}qQ*ldkOhufnA&4a4a#)qg;BNmpCi-(sCT2O~EFK-J`zvE4yVeD^w2sb>CUWaYVV+8N|LXS_NcqfvveHlX<gO#0-px46XlnwtQ0qioaUxx*%)szAtvd2G$1(sYKYSGqzR)#BYwn<{Ypa<cA+m$)&$*j+G@L)#F9}1@P<2=OYc>=HtmH2u8k%_<+hkofz(F>?@EjhOTxDZF?X848+Pze}@cwXdza5_bjhw{BS6I*JEJeD%v@jb>qJY}KM7#|(fXtL}ey@3C2<1xvE6S?Lbs)T!?5Bt+>*1Bf&4+#h3gohMugwkVen&jYF;?+RdeS!YZY&icCRk3Vh7_9c0gADq%KjtkP&ol`20LBTh?QW8v&;&j@zG83i!!Dz|lhr4tg?B>J7K-h@d;A;zX;rn#8#5E!Tuno?5bD#E$pJ`h5P~;K7MvZ2tp;^g=|Zmys-L7EP(*+81>fM`zp~6okcSi-2K;ch7tI4IbVvy7_A+0p1v$tC`4zIbETXF&z29cV0GEWc83btVi9vk~d)6S)==cH;aU%O^fS@cfMGO$904wp^nBH4>!~&Qo-e79~#UOrgGdXt1M*7+WU(CRst?7vSJ1sKjEZ~l@gp9zcN6caj602tQhPW`z&Aw1=)Ai|~q}Dr0J7!)K=!%RppV_(x<O{=)^YnXASd85Z#GRR=6A#!&_@fChL7JcXUZTp4wAXPy8qa^`-wXufR@`0ti&N^nH~;(E3qYbhP+!xIp0jZ=W$$^E6d>8i?8M?Q&R&&Biekp*hCa0a)0|ny6%X$-;~_d2aHw!ZOS!sBP*h!bf)cDB(TL1$z;Vlw&YDoh<v@wh`pj<+^js2bg#?sQ<$_kk$WIzH=R}DA{MLR^mGV5myaR`(!^IPUjclj-iOoPD#I)%V2u+g`|B91z<x=<*XBE8Dbjx5(p8UsX+$L-2J!9Sv`roY9vdb2boEgkG$n|>y2~~c38#Bu%t+LY6QiPZ1j#oGXCQK-7<f-(~<+E3yEk^r7qpHjSvxT5A>Y(W0MFS0f4Uo9)pu9E?t4ZSfBNLE4;0|QlFx@`J`&%yxu64$NuMd3P8p7{tTK(p+TS?gyFW}PvYYDF$oLt;xOi;H9DbOuf`LqERu)Ay(3Ac#b43mt%<)c>yak_r(9bLQl&C<Ps*2gz~fq(6;$rN1b7BWdws<w#%P~lYxqaSzRtkNY|``?4}LEBNgltpgcD^$It%k<=ns{d_FEqN>1U_CH|PQgGi;<hI_)eNHVd`dDCkE3s$<h=gqVa#_n5ZUnX0W1daRJLtA&qAuO32-`qv3kh9k1pr(%mgLd8oSRldSF#o(MgCg*PBbstLDTFLf7<MMo}%XpXO3IU#)LUPtq-(UGiQFnd(AEs?PnSeSjgvtuI(Ow6#rfMQ<C<n_uIayr4)u7(Ex0cc+!Zuij;v{GM1PB;}bq4<%#f`o)QnlsRWKscJubZ`j^c%-JQKWWw)|A!K<95x#Vao6yx2&^3B0rerFJdQ5Bb(sdp-N?$+`iH=8>95uf(8}{KYdes{Dj4RNfby`18W`sDQWYMJ!QvR5ZyT{t(k#5&_hadA#)KyUgeq5Kt5?~3DepU&+NKokIRw?zn(NQIebDdm6cEluD>7v+1g$}aDyqN7N7>(1}-xAj%Vx<)!iW)$Mib2xez1kdT31S{L((>|a@viL+A&#4i)i1=;thytRyu>K6R4u!8Q!Ci1r`z&C&qsv^^3x&E8oOYmt|x(yHnRk_VH3UdX|adQ)s7$)(;meqhx!(dJqu6TdBsZrw6wQSwEQSj*t`EV{pd~&!5QhPFbWMXvc?seqIWrnsMK&O0CegS8njarCH4C1xpc27M1CT%*4UU0P83YGc5ctG<7#YAeA7KcnlSos4$Rgm#U6%8V;)1<bAFk>kfCJMFY7}&hW;ogrRB*}LisAT$&jT?SFDM%T^ajG4D;b}X<n)sTthx|WW?*05-px|<25i^@Uk>F%`0=p$>k1;ir?w1^U37>SQ7Xn7D%q7wGJ3N_QBGnPxSr1Aw&AIr$bgu8Uk}Tfe2(C!`15z_D`5APWE7^M;REMaa<c%5w_gzMVC3JLAHxq%0wQ2dLfTKKU+1PS#0S@nP&U(W|dq-?TD6}Dd^o{0dVwb+Zc+vhnzR!gSNe`EfTS^!<=7;aSI-$mJR9-8LAzRvNPfJYuwNjSxL&Y>QLG};<SIb;xD&|>bJR$VTw@keXJBbks}}rA;C)=3G=Va=h%qQCP*`&>W*SAeJ)K)-fBK4PgxwXwBrjxLhMYlyJ&VAe#>$zp%VL|*k}6WjvyW&Gv{nWoDSJFGt;T;ma~G8j?xjKDV3)z&_LKW*;8O9v#ixX9liqDC(S>r7Y}J@xFe5v@@azV1eb;%@g(odDP1=CsF$f|@R<~>>rfBz17ukXdrhBC{CnIu1f)=DsYY8b;hj_)ExY?b@Xl;VbMAz%%-&A@Yjd$kIuE-DW)_jaPI<RMeE%;wp$FRx+dYInaMp8a6nko<K@*axXf90fsRhrfM<+rVPQ5bXO!HdOn|JQlCB0DL|0%$}h7C`%@01i`>O1_p+3<f{4i@r@0kn0MQQ=N2BVSxld4uW|*;>MNuJ}}{cC5Ua@Qh-1cfge|X=i93<AiAlpuF4-K6^xq+&5cOUH<Yxarch|RYwskf(1+ZC;ILVabBp7JmIk@Ciku-nKZJ23=c{`?0ZDA*2<u&&3dKPuh#MEoE#H_&b9sgbcuegdeXDT>8!$xJ(1xNuA}L@nruNbau9iecP-jGhl71k*Ii0I>gP{g4hPUfJ+i)gzd2B2RZ5&mr9hfbewEohi!2*dGO@B{vxgm$t*=Wq9xX_}AGA1hirV`n5LF;)kOIBmtwIdhh#g|15JN05C}zPZVed?Ukv)H%N6+r{z0*_C)BMn!*Xi=d$B}jgg=7|3C|AYKdNW?(mR><k?+}3QOqjfyZ})~Zi4QMEG0$dv(>*{PKbWR)f<Pw%ZWu3)Vxv@Rvqa!$q|sv{5|)ryJ(4?nWjm$|Vrx;|94N6-puyIYjN^vrXLs|2GaVUWN=Z;M<5wFA0wYNKj$U9Fn1Sb+n*&afc0iR1^ule3QUXefOP2oF@BBO^S`S*sTN(P1oBl(tI5aqIj~B8XE1@c1tvsOqH`j-vi8#^?IV@1@WZ!F_KdU6Zfh8s{YNt(`4H9Sg$7b4}Y0I|n2LWFcs(I?t<_a-<p0(u|N?T+$&dBWjo_^sFnAxnOxE(T=qgPslC@RSniEGuAy5><lBJ?jlv53)Bz%q>O*OTY3f;)Ps^;2&KEpl&0q^P#B-z(hqEAdOgYlM?9F|#Ha+5mc^ZAc2C*KEd)2>`hb!4G0OAMg5RZAg`vZEFKmE0qz4BJ(V%NVUHpOu<9?$y_YtGnpLMPKeW<?d=Sw0Jy|W9w^meZWCrp?!fAbIy{r1Kv;ZdBpEP5MCz4PAq-j)VA{x9&G8Z>6+X8aRHRTcB$N?gmxtfAr|Jh_J?02yvtX5pfK8OLL&aYisr|ecI$~T0f1tH=)vp{Alx6_a_KB|t43JQ9P%>n33=T%sfvm%);(gV)pBs)eFR=YQCLL3l8;2B+UfFi&*3lb5#lJDTNvHt$)n&+vdS<(<7_0UF6U3C_p@^|BJiJ4vgisJsB(aiy<TDW!V~|~(Lc@BIV@$HR2T}r2VeJh=VehXUfdc=}lrmZ=*^D0LV^VUcuowjZot>vVG)iz$G|^BO%iZFk>EXvKYjfLvh%){TT}+yB(pxc6$h@(6Sm7#ma72Fetd~5<MMH@+v9*}nAj2r5$!ey9&?8bYELp+QUFI`9y9jj>zAL%lZ4{k0@npvyyrQP+6%_z!?YX$kM~m0xWu65Wc?#;Y`WJ5d%x1zx=B5kP6S@3#iJ<OO_}yjSB+6}+DD*D=aDCggh)G_c2u5J8OBvf4!&Cw0(y0K~Rh-qo<Ky^O{9WTl%#V_kP1^QFA08;=l-Yd?zBV^qUpc&K%p@@dWeWRM_zwFO1J4E#`zR5AU*T8PA))r!r^mvi=1lKkBIta&Av9*jH|#_}pdpBt<X*)z9m*2NnA~ni`&s_Lql-N{Bu`rmh8-fyY+k9@HD=OZ2BEdF(Ed$POm$vQaH|Hq(~Nb|2Oa1NW61t5!^nVS?psr5>Yim_+>^#BIkGCT$R9H|e&B-rU1EG0C`Rw;>qOKCeQD=F=0XN0SEMp#v%slal(qCT-JF!1!gl*W%JA}-&Ez@$Ow$NuRiwo0@(O&{6}5+p@bQ$y{zCRz_n5Vjl`cFeQBknw%iyW1Qtoe0o;pB(U|!7v&SSZ})Kn@^Deo;-5+DdeLS|K^EIi{SExl;}Yz7XKPb~(;L<JvAP=4(&miZ2Q6$9p_597bsdd&pImmB`do_-YUKL7X@yR)2Z`JqLAJBT!o;`M=X0OD{DcEPQViTF61*=FXPp64yZL=fCX`!$;Wkd8a>X@<w^-pOVO?tW#itx%^$=un|HpiozR(bR244`y-w)`#V|iIK?DHi|ga)3zI#sMajQ@GpXIACrtkoE5Gjhnv_-f)kRhDOHyTv`T5U70wKmBUg&m4>2K8z(c7iE);Hx=TNA3!^R*sQ1*B#lYCZ0cDdx=90wR4e`<p*<fmCRKE%!+#>8T>#$NYHRj~Z$nEWd9|Ke~I_61qyXnHcNPy8Dp=YsmtsMO;HQ2sJJIFALi*W(vC_78~~#c+B=^JFBMSRs!)n5cH3L(~iWs=kc*FvxFWZdpgyPVlR;YDBoir2L71O`oFKt2N>V#$g{QuH%cznfVsa`}TlAv!ZAOOJl?(WQ%D8>);<pz^@2CmnKOo2;0gG78cW%<V|7qiwp)b8?(@;Cw3`Vk1jY`Y}sX!G+y7;4D{2vAxYVbTXj0;a%cmep;QCdROuh}&<;UVJkiTk{Ekz|ICwhzm4gD@Xu|vT@#835o&{_MCdBjsP$uGU2$|+PiK(ZMIuzw*uHC$+Q^)qxis%hz7L5(ml)>t3GZpALJ_u&`2*~$(9&U6p%npQ_T79qh8%0=lEwM45|800ZC-0G;sUM+2cD&a*?yw0?8MaYw05uIc!8Dg*c*g({tb$ASiPPA;-z261G&c>UM-GWmw2pqgYVW{6<!Q8&hm?tIb_Q;2V}2r2d49lutLcOW(xA`NB*6FC{;xF*3_c)0t=0@^z&9Dq6jq4^?0+@wjg$L_PDtNp?N2;#UaI-yw?FxtxaY2_a(~i^Wvtjha#?bKU^%fSz){c}UoFaL=dG+%>|_(M8D&UtfsDy(fJdHG7WGBA`73x!RUK{`X~UOU!cZr#wjura?OGa&=%;1ND>!SPk{E{NEn=J#FAGQzcvkwV(gUzl3FwR{ZLQAOD*?DIi#jsppoxxjvW7#DrO|=QJVK-u9YZLwc~&A;M6Qrl)k<vbM74OV;73WB`hSk67lEDG+Vxh5(A3(X`61S0gqh)4B+Tsmh|Fz*5ZG^Od=r+QJhdiSiyLwnS<hZF9YOWm5mc2LIP{R3D6sD_APf#7f?EjOIE^!BeP}ptTx4Ro3RC$^C6SA8n*nLsh4s-`+>C({xo_a3GSy8I`sk8eB*AucJLHJKd`tYLxnYB8S-eZz^zVD=GU+t(6sU!3lh>!*%VExL#OGdh2g0nJQ?veS7tlWek`=u-93IGzFbkZflnMgXi3y1wXj_a=14M1&JblyBlAuCiueWH*$QbH}g^6Z-8(eXhvTEBzLS5owB2?h1BWaR%m*!lvodDpj9n8lC)5>6jHbL6QX6rdj2l^B*b0MU30R{sqh`mbnIW%Y^GI9t_R#E(U@gC#ilEO3CJp@U#^#0UNK<e<Mr9ffFKWOaOWz2P(z7e~IBv!Zw1urpc-&=#e1cps@g-ul!-Oc*lB*>&pZFNTM9ZhCT!H@n?o{50TxkegX8bFJsM+~8}#fp9+g}o$E{WHN+2}e$o5D!qv7^AEPh1|uRrC^I%0lIzr3F)i`#z))H`vKaIxM%9)L@j-1JDf8Q#`-7z<&!m93))@|gm}jur6*uEt#JJUAVNs}ZjRBg=jIaIgw{5(RW0(Ca>%m^pl~*rIiV(b401Awc9;(O*gbAxD7}bUO&o)IZ$?Q`NcB{ZTL0TutxPT|`xvYK%T19?Jz1{Bpqv&Kgb+(ywiv^s6S9NhoM($?cHb(40vd6YAUUKJEs$RjnLuAYSj}NxMrPm}3GW{^0zwx+^g@~E6~xi5(-uQM;|my2Xw-zYHvu3ntW=yfukzr6Ohds)`pt{W$Q}I^fgF9Y^m4TRuZba+n!i@%=sZAbH$^+?Ss`ChUFv;DP)-!lGF$;uo|MQn2Ey~EY=oFw09`i6k10YP2-oyPU&WbqV~}967lR1&`!$j}Ot*A!M>h9F{CzECozzD&no(nu9(ejzP(x$km%cDt<!uDgbN?C{BnbojoYuQ_>~$bF?~>ox6xH(m2MoIj(ReA_t_D|n7)d=Gezf7c$iHgCU6fntQ~l9NPF0csa2HgeC@tq50UGM^U=*f0vVkKOSST8P7dw&ET21rvi&%Q1$g@u$9nrF;)MPb+d@E}U$wwJkH4W{3%U-!C%EtA9nLwZ~nE6qgD(<UiBk!GWTb5F0Kf$hK1geAtbUy6~Y5ic3$TxRET!AuI6^cj^r)WIA({TXm25G0-i-mM`eqErtVP5hXr^LmD$UrNTi4Fr87Gar^7@;e#g3+VWrIps0yKhRfO6N7-6%pVC6*)zn6iH`RV=zPTT9}omuP<8@l44K2OS)OWCj|)2o_b{F1+AJKTIlAeH6nyAPz3!;0B}NHVWfXr9uft#p^GM1)>2DqU3#V+!AhSxgB$v(+{Aq2Pte9>K;fK`3z%4Da&vu?r$NSV?qR(MQ1SyCbY}bz!@S{E)A{fSb>Jpt;EAloslck{+TQmcCE1LNOXc9QyJVm7SPJQP8h@y{IEXAD$gQgUAHt)Z<Gn1(P;E8U;)82sAXd(W^!yoB5tC#O`~WLI+!Gg$6^<Q&Za(sqPafmb%bOOj>&5&fwSbNwq6*PDs6HktGDjT0n$+uXqoS3P%6dXXF$Qv#000Rvg}W0mh7}m8Ae_XSvQOJZrEYBpAFZeh+y=JRW8V2DfSPQCq<W&P!JlX=k>=!VZ?-{~$0q6y^zU6VSS%M*=zOVv)LsA(n*Rboy+Ns4&iZ?Dao)HIj(Q!@TLmLTF8r8#=L5ODFZUE&W?SToBw_lV3pr=Hx9&69Kee*$lx&|MAj*q4+h$5FQ*lR*qx4wU$L1`fN<U|BG{O`fgma%39#Wpt#O>*@C}4dY(JfH001s4uSbVwS%PUPeN=Ds*T}nwK+kXPfQe;5Z0?wS$$P(zlS@)ibz!tK9`R;hdTWRN|lO^pumRy-;XlAXbF2l#(*Y>POJO#ka9OzTRT6r2O_!wvj7e`~QsP#-?;-&O|!KS*}#un+J0sze%z*}7}+)nB!&hd0WBYx=$0c+NySzLSijjrtjMLe5)@Y+?fGAOKDBcWlq-+?DV68B^vty%?cq1bC{9s`w7ZgROZ!yN%E4W6h8nDzIO63!mm0}qy>*4C0Dn^1y6f@fZulc@@kv_V`36qDIfK^our*Eb}oRd=}b&q4HO4(Pb?a-SJDx{@Y7&aa_E^gU(<Q{0qU)2yDb;xE=n)No-mYwB9dD%YIcic1LG?0Ib<?+0{pm1U7N2&GcSTJ78*s*O6~4>t(XS{jAhAOw)|t>}$|I-+Kyw)Izxub_2nBL*V=KPV-|R~QOWB+5)Gi%UUc5Xw>_;6Xj5f_QZsKKx;}?=Uk6JqN<?8DWZYh1<~B0dmwv!+ym*jM^Zxa@&Uqtt)d9z4)PqCj0&Fy3{FUVkaw$`%}OV7Pvu+>hmVzT*gmiuZqkD7`Q_Pk0VI1sv2!hP&O+U1xv525gmg8GJ2oVn&(g?yV9jc^i!(t3q|D9gTwuobxRdhT{%J`R4bdg*L*xe98{8=0oNp<6bOIOhAYlK(x?)dML;olU);2U!%=gP^9BCXKyGi;<Y*XnjyAo-4jX-v=tcp4nfh-NiLVvnCB0fA3yi<`7FhRrPBD}PP&G;^G8K#iGz1yeX6koh6lkOpG7yKkpw3!d7_Y-mtq&f_N1WB^p*;V0bKFefDvf^@_5u?vh99g+I?l$qy>+J)wBt0e82c^y^o^Q)u3cMq?Y~7yhz(h?1w#QXVhlF%_?#H+F=tEdO70knb4{!Xv2&ktzXwHC{qYm6{nP;C5_`-XORa)ETU|fDqqDI`vj-8Rk5QgOEOf0nlqBXiMoz#y#iFN`+>R}WpS~{Q%WgR3>;YFt8?9qpz{W95Hp6hCW2^sk97XqumzuaofdSw7SHBPhqEc{o$JG|P0!tU`(c+h)3!w2VtTRmvXhTQ2tiekcmE4C?vdg{ihI8xqJ7a=#l3zXu+RLy;Jg`DA#;vi%{Vzc-5&AvFdo%dP<_*)1<_)`>rK&WOt#=2{h^NTR5&V+pUnQuxq+R#W%3vI02)tQZd#rIZ9)`)3ux9pLhkb9Wk_QZEyT3_XdGTMr*eN3OL0xD>-0kpWjrz^0ASZO5WiXjA`lUWW$cG5Ju8(MXHekGW(u&sn@>aF@CqE|WO3|MPAd4CN+0KyhQxO~HHWl*MD|z(r17`Kp5UnxDuK->l!Y%5L$BedgD7_GEpi$80cbctnbV}m^WQhmocH2?E7L*WK*F=_NT#Q$w**A9A(D9q+s;2=m{TL=J8^!E!i;cS&V09B|E)y$0fkEPyC|<nd$lWRudh_)b04v%Z-FhJeYP73)nkHA536pf*(WE0NIS?>Y6Q;8e1+0AMD@6aRUvK4FXK6|9ikPr?cTcFGQ@ywlBoExnx-xSs#OEs_4qE`v;&_s*r`!AZun>gxkWP%IPw{(2zW0G8Mu>`~?TDrS=DmIp$dtME_p;(C)CT!F1iJKJ#d?hiKJP${+)_==rURoDgC-!fiY_LHDWGgXzjx<e!Q6&hgSVYJfdXMa6kZAfUAtntwt#hN9-d^Oiy1Krpp$D+q$ZS50Y(0DYw7wCGH`-~Q(Tr*zuDRL2Wv(m@PruZE-whi)}&m$YtJm~zphJym5}E!;w(ij-cpu{-b?=a!;*HzAWC=u{9EiB(^iWwSz=)6{6D#^P)3zEjf{Cmiy0?FhjD!{_|<OGKs)A(1`?rdtl$l<P^$PGTfLbwb;#)(9RI1c{5)SghJS@TwibWJQ~>_w+?c8by9-~-WsEnN8oLS@1R5rfVWd51H(1q38lRLod%+Pw<D188JBGJ#fmp@J2sW@JA)not#w~;_Nc`+>Ttg<(E<~_LxPEtfeHDC|&2C8s<Cey-;f52d!?3{#-<IS^`ltpLVY8wprjJWRdI7!*p&Zo)=TbFSVGeJ)97VS6ZyBlJz!K*9(8UZ8<qgqn51OL7m2zXXAg3Dkrk0U(3(1uX|FNNW#K41pm<A?4WAP7h$WmBXFW^sNiIZNS`f8iv@?7|?_E0OjZ99{Ct`X!{bM$}LNVP^(NHD%4xBmJ_Ixw(1RVXfQ3_Y}*XR!nJ$~Ze5T~VI&y9@fUE0v@UCb&kDZ0)4JznNn#7?5Upv@Gld64f@13FV;QDqj2+1`~TzJf@Lsq{JvV5f+ZhHo=kA$aEg<sBWVZ49>)8-L$;#Zym-%eu8CLtWYr`T!=2#h4&Oqw3Cg<G>5)q?*TVhe7He(7;&RNEmNB|O=0Nu)Mt?wcqWIbsg_jK7F2wr3BO>O6|)b^qlO_@pzOH4KQ3WNs8d+^^`}4Nn-rCgjNcc_o_S?bc!Pr=LsYfIgfM&d`=UD%%PS20lRPmBsQvy}DHk{KIEL=qhI#C$>lCEN&H~HDu=`ZrdHzcbU737A(0hhbe;@GICkLvqVK7`WG;0^#w?D{GIl*fwp@g`BG;|hN3}zLz4faK1t&2EpMEhrkDw&Gl(`85pgSk^lF60DfCDhiGYm$g^wzs9-Y_IB4oTQPkOaugbMifCmQyzks#r|uKvTT<VoL=2}i*hS9v5+o|-Py9*%ucIGQ`fR(_Es@vZz>XcS(Btky|G^Em7nITO7cAEnUCBGaR1iEad}9L8b>oMU&#yLAm%#1aJ0R@7~{Zn2qE}}0b6TzELmeCv#>AqY&}o-NEtp-5(@lcjGY#TxFJ+o{H!|YpKlNajs}usmX#f|+=YVZ0Xm#CN2Uh2=pg&dm~q1Zoqyl3cM56>`@GsmZ|fNTSWIg5+PWb>p+?k0e1`!^GY3#|9eOu#h{-ISS29!Q4L#U~Px9lf<K{1U9j4=V(boh67%#wTr~|wZ{84bw^0>uG%DSFK5+?i0YqeMaqBsx9J?y{ld0xcPCG}0EWp$+qVVGY99_<*_dm^G8sC+DOP~33tP^WO6vuuG9fq|eGN!4zOX=|qUZZ<4M-SQ*)I%G{NND~Ne@aVg=Qc!7h;gKG8Z@Zo4K0Yzghr!D4AdUJ*Id}DGpRYcwx_!xcmMcpn$fyx16xW5z={Pm!l>69%dQP@w9jth2kEDFHw*Vq^@wE@`su{lfXsTcQTJFSWtr@OWPGyk?eJ}p?@n1%!#|-MCnDmH!j9cP;`{mizImAeJi!h-R`G1TMH_u5)gA2yw&13xsQu4g0(i;wcBUOfrj52KX=PWs$4FEz)_O*)#KB*c6{%Z9Ng?XFM88_}9|B7_WA;Y?do!rsvN6~ZXW#nNoMiyVL76+~+0aj+%e)Mx3wZd=;KnVVyq{J=54|o`4lm*xJS83Ii3!hTGX9OuJvoIE0RY^k=q}@#MHUeAav>r#2+rt4EwNV#5<nUeV@TMASZMGsdcJr8zN&IG6@qz7zD#D=FHm9PVkq+6b^DQTFV;Wv?E2;tUix%(LVT(Hcurc3Bk908*;RnfaC%GSIwPuwylmYDPPK#~$;DHrEZL}hf%qi1a@iqk76ww2X7&ta`ZaFy-@Nvy(A7U6$vciNERh~7=pWfOmy)98-nFW_qY^smcbJ~-Dv3$l}oL^5{yI{F^kepO&PX!is@&MF{C<BB-xv$_#g?kEegccjAVSvNq^>3zzf?)X%U=z2v1*bELBO%9yWy#Ql-u+=IkxGWHy;_E+^H?rL6-ZpN^ot}QVge1V)Lcu3`QqmPc(nY#E;PnyUUtc&xag5|!}?M51t_uTaB*6oR|CaUp7`Z(tGf4&p)6x4ZoKv4%KC~VH_!vva@fDd&3`P7$G3Rur)(2%JwnLH<0D=<*wbf*=o993M^D(XwkG;s)GcoDM!wWANW@2hk;D+L!rxv*k;Sg|Z%pWqp~b8>_e^3$zmu^rn;}%Vq3tzYQ8c9Nc1I|h0u)D12m+)|?~2y;*;_*Qd~SFUQ*;olvan<$pgs;iOqkMmVq~yEh2F`^$ANB&&rfp+4IK+#^TvzZNz{l-6+gNfsijet_nqTM_%p!XIG)p=5k@E+POwxZ6%l0iqpivffgOGPa6{XcJ&we%#|l)3Z$2NIz*X`D;!&bpQ-mweI5tkU!o|g*iIc?6`DvJJ+(B+*ly)KvIm{ua8%oBsD7H(0z4HMmb!FvMuF$5Bk56W6RvTZ&Ln`LjQQ&oPS6xkRIr^`hx%grGCCdWx-i2GHEC-%pdzmN2E!sj5JDV<yhL{ep1Mdz7p~Ks1G+jxKtYvX7^2USSvf)`nh#cSzxeTNzY>AJKOKSOFB}ghMsC({5C8;7DyKIWbh$A>ki-+n9d;+`YPyCjZ7#zZqU?CwR<({#8wKEw~jFKkRe=PVbvnC5H;mG7{?Wnsy&=TyLHQO;#{>K+ed4F)oox-(pW;Fwdu3R&CfF-G<ha_?!!K5cnf(oJN;l+F4z+{3;SFW2`Xz&h;KuBVpoQ>60ygh5)oRG%g1}$zx^)7*Mwot-VGQ$257rd9W;7Wt@H%pL2=rM{dc;)i%3!;od*=e^P#llcj*9Ke|ZL}azw*m^JnDG(7j5P*j9I0&`#2^vyn%ngFR!c_k+d?FC-9`w%fsq1PI7kSUfA$9W<kP~TF@#Y3toY-C6WTR}f}i}1rLLu2DR9s$t+~B&G@*(<xy9q8gtd;cG`rXto6EqsdOzdB-gXDkh^>LLH}Z9IUP{039|_BeWOhtDOZM6g)(R8r#DLzVNxNihuNdqI*)&#&^2p_?pUX@Tb0i~8AM_&>-JJ+~a|Y}K75r<9HoHFf+_Pf*3%_j8#l#Ku3!DkmL_?u(KQ&kF`xBJUn13xO6BnoOo(K3(M<{qqaNDDNL7|EWHsatshD!%hAA4(fGkj2(P%9LIQ;81|Zo_e#@jfI<FWo?crAfz$gwa9y(8f1aEv#D%vkT28N4ORR0`ifZ%(_lBl$C9M3TrtF2IkP2z`nqiyBIL`qTX2yZb7_PwMdW#zq3DFs}{uekSZ0peb>HT|4|dSUK%9`f7+($`%cMwT@&EW|16+Qb~`)SD?cyb<_m0aOW32LA3C@z0KMk++k|a%p{h~U>#Ud=T5~w9_JpZU>p^>7))ig@_zcWNs5m3Gxa?A|@pmRkutLvvdL|(8x%teUa)?oNl-a5{hzxql+zkhr%deIon)~2K2L<3((H=No@=1)$<2g@~@S3j~NfJOZMm<{&)xy3}<D`-N#T6!+q-argLYtC^t}-EUh|>mY5a9-QIGEtYq&$+(7boK~cyb@BYlI$hP2@wL5t`sq>D<A@P>9eA`ep$~UGK@pDtpTzMb7^%3*ZY5ki~e(1ZHh)OI=|&nLahCSLJ!xAu&OZSWXj5qm#r@regB-hiWTo**;&9J#zlis{c~wEbrRWBsF*kq45AP<6k__6PLXV#2wxx;}wJ=1u-SCke_pQRvE?sX?VgJak|H~Ow$_k$jXQ)h%?OUXAJ}Kt`;R~P5iJIRus628i6aS+J#FRhz=$N%elE$=#@p=J27$1pTmGeCDwj1W)=#JMM8;zUW|Zh(8oWVNC6CoT?fl<N)BFH@+!OJ=g!O-f`E)5c|+bLWY^wtwe<{{gHR<f*K$@;t>u8an;^BTSAk*bIVe1E!S;wIS|A_wHJu)`bVh;aru;lI#779Y3CtPVT|4R-*uf$HiKih)kiCyYFDEqp$$c~&?B`Fr;v7jz6x4z$E+Ae8{#D7e<5D7{q64od22Ef?b(XBx2;r5D+@vX=7pwaDIDWo{%dt>{dhl3^+gPQ~!C8YOAlr={Q2|xvbjDH|Q0J#nP5IKtSx(0Qqog1r${ob+sW*!|VHP)cfC!rXlZwhn=uZ1K6ICv*lV#@+W}m_u6(t32VAyWTaA9O<;i)PG#L9>3DJd;Z+KRYnPOqfGX#tG4)E*|JYO^cwoA{J;MG@35S|yuH<XUIIVPgA`CY9->*-gyhuPAPsUK2cnv-P6|aRec3afxwOGw*eu1HLYnWw|d5S4E-~=8HZ_xl={40>bkVMKXOmjcDLM4E}l;v0`}~c{VY;8yci(%L^+YLk4RzFJ<FQ>;PLlc)^S}8OV2q%G^*x0gBc~LU*JO66T&`&$rx>yl>6ckbe0|AfVQFA`)3XflUYjbbu{Joxf=EJk*U^E-%!J#0RAz644dV?l+w`fF9g;HTZ{3*#j39#^FYlDpN1;Q?bf$Xs2oAt@V6EV(i*&Z)hnv8l<9!w|@b00;Q{KDhaSRc0Y8bKPCUj(`6x_a->oEB1XK@;uN@9D;z^ei_h7*GNMU!?Te^$+#y_BoIoh<nyiE#WYit?mYiv5pv{F7{h?Q~33R8hzLphFA8&HOtd{TRRW;wwa1`1IUha_rZ(^!5Z1EO$z=MiMEBy6tac<D4*Q9*%j2!r?8IcIg?n@fg<`)GF6PQTpF+2f)f}TIKE;9;-!za1zit*5KH>-KrhG}l}ES}?cWS8;b%>BraKFG%`>U%EdwJ4Fet6JPB(8c<^re3)#+rc~$KpA0a%^I{d#6c<>G2Lbn*Ps7uM>V@EKvj))STQGHk`d7Z|7i-eTk{`pHRq@6Ilq#l@$L->_%l+5eJe(A?#h%8b1i!K;z%8t&F+N@z~Z>JbDEE^2+Z(?5x&<WUE&>`->0xAp?bXu+};Fi7CnN>mhq7F;b&ApB^`qMye#tnZ#n&+adxs8=#~sRmN{z~<hGf<{%Y-?t`U+aqRGm(-qnJgm|evg`<rWx)vZ4dfIuUKO{siS_(aD5JfpS6fBRfJIun4>iiB|rp==9<{b6rb?b44{kW4HFP)Hv{Ca_=*3%68=GX+y)lW5d{b{0#Qo>-MX{G37^L$YRdO9Is_-kxK)#ma6d5yArN0l7MJV<+nH@g+iO^7v-))`Gr;Ec`8UT{(?^{r23KL=BbvcbCeR?=wM&9th5J^WWD-(2I7v_BO>A^rq`(-p%w9PWr@|ZHhF(KQA)Ce&J9+F7BCBLq{npq^Tw@Z|6fZhR0t?>n6<uXV}GLI|It^HsHlL4#ZjUxO%|n_7TD;ix;Q`J0=q5MfrDR-wjQ^Ih0)cS;2y~^UOUvG%U8jnXq=r8EK!`Mp3IwmELE~KeZhDB(Cr45v?67;QrY?k?WYVDcr83qpli+h2R`WFVyp($t_|EvzgNf^aC-zpe>i7Q}UfV&em>U65adsS?ZdtWTa?<<p~LFw;Z?Qy-S#IJ;j9;&)rhba!}kT5|Id$^1WQ2Bso0@^xJ`AXam=B&?thjeLaQFCz&IJkDqQ8!KXwUY#WTgw#!|m{@mYWj<~J|ake_#9^}ImD)#`Iks+8nGtwL@&7H?ZfZOEGngNX~#+q%A_bYC-Q07OO@=+YL5C&r7mU<E6O{u%X6gVTE8(~|#bWG&BrgaiC@{9!X9@gojn&A1Gj_c{kVm-}j_&9SOo-)D;sQZU5PD;)k6OozcA4+KBOf!eO;7tA7eXH4~G}FQ2L)bX`5<WuzQxm_wYc$Xsk$~Rl)*ut{VfaLy&F+D7Z0JGiAe4H}Vm4j>YC|@Le#)+V8gw);5W>DA=HHr`A{d=3QdHrNc(P{dgB375*3}L$*6bjUD!m72u>Oe1LTs7g14f;5W~>E8o_%`<MbhUbmj`%zo!g!UyJ6Fos45rWg*L&k$|4Yv!{!I-XJji3@P=$#KmuY6_x}2_bnHlE60CaRuR&}$+CsUn?&B?|Sa!t-e;at#pgeXcDMrg{{w!R*=|sym%QUdXW?#lc10WlWro0kmq~@0D%pf<v2=Ek|>QR`tfL2b+`2N0I22|MZJ7g)uuAoTvUGw`H!;Ev`)#ny7rd%%dQ`H(+zP&TdFN2o@9<LB3*tG;6OPL`FITxgKj0J8fPUzquW8iaTU{Mv)k%&n!erymL7iH5%W+#r+PfK<qjLZDj?WJlRB&oo=7U&}?2nj6fj`Xe*4zj8Rop#hkwI3Hqo`Jc1ie*b$*dRhp3qVLj*Z~?>j1fT4lu-u&U$V~AEz}0BgCVFc5))?Zf6@qL!9jD4Xj&wL*Bw$iM6b{cM|V{AmQqS7Q__%2+=JZ`;ERXw!ubLS0TBTJ0bfbDnG;Kil(yD;LLw=^98|w2|Fs4Ln3a?1B|nm!HL16R8-0q>s*<cq9LJShE262-%WAc;puBrcBKxHF6t$$#qx-i@x^3zup)J@>3knrOgOi%+0QCz}_W8m}r~_i|LH;_hMGVU`$8AbnTH_y0AEcWyU>DYwI(Y(ISR(ElgwO}IAWglgmxB6?wC0#goZ=b1k1r-de1R`7--$nsLqesG=J7+m$aN3Vy5)N+bxk3Y)T~3xMU#LJ+i~+iBE6ArCXg97(-xwInA%jx7fYH)Q)uH7f84$};xCRqI-@t6HIRt%;kZ(uX#jX6Q%+^vCKo+^8VJ+^i6|)jrAQu1Dj9lEK$(Zf41z80=uDyW;v9za#X@IFDp#r(k;mf%Gt-du&kBR-pjt5OjLbZEjNrWNYqtkkO^PMLjSSqyoRJNYtE)Amg1mWscmU%j#+{0pjqKS4jcy0}TZfmr{BQl1zk*@h^_1wAu+lkGL&b>N{WD+3!!8g#Fxv6Z%yhuuNTmU19J`5qFp&Awf~t-AwY_>Y?0`{c*X7<lh7lGqbTeI!8Vut78T86wln3KP*ujQb#f*g=FPiSQw`CYPR;h(|I*KpMrac^DM;0ODK*%;c7U=C?QHtC1p>6LJQSRi9W=uuQr#}5Ex?G6~gVL2wVj`+?eu*jtVUDQCzK~gI@GUrbJE^Eg)g-J^?RCDkZM_|}a>82Pz^1?6-z}}%{Ga|?2P!LIcvzc%#$;`G8Jls%;mCKk1R--lCkGQ@)>EzJcBz8t@hZFfbyfq;rmb6xDkanNG2jr<wnhYtj#g>k!!|dxPma>Q(^(p*xGz4~->)GdleO}6Q$|Y4i&-`>d^=;^OwaGQFVi_+F)1By7gWi)qu9CjxzCwlCvjp*-TgW@`R}y=icvf3w$Vws!HUHK8Mdt)jXRl>-wvG3Ia7|`rGY3=i3vaowIJygoJilwiS#QZuLE(+fg?Jv7-e0Q#YsWF)4+H_aNrO*X7Iv)r=~dcYuaOn6Qdp`bY`*R(czlr%$^6MqMu7X%3CXyOHXcwnn%`FN~X{4=V{;fkv`~3t-b{&&GI}J>%?*~&2E2>=^IG#F1`QVlzVzt`YG;hFk~w6{d9r|>4#Px<V;@5^O#+{ZxQH8Kxv>4o`wTi=-9v<&_`o&E2^lhunKD*5fci;Be_f}Ljqo0!~|6`D;TKqB(Qud1yCoK6B7b5q7MQen7tx-QdZA2O(7p74?q9~q_0Ji5w+7PKX$=)7`>N<y0jL8-Y2AZf6y`j!Gjjx>i^I9*Eg5*l|Nrd-^Z&Gm9fsjt|2WXloCHIl%$#U9r(beQsux%w)|w>wqE&@MSOq1vA1b|4jR9Dtd)qUq*@1$00M&`02C4mhGfF2P$-l#3`SIa^dLzT&5?vgF)OZwfCfQe00IR720#D+0001BVk!zz%*Ye_>Q6w61qQR5p3$oYFOyqBAhB)FpIT&PO|gUECs-H$2_BF!u`;NhWVk}?8MHkrOqPd-8ft)VegDEHI`h^8F?uVQ$cX64*I9t+T#VI8mE1gHm&75EF97QAYg{Vc!x1am#!W#SQOFD9dF15E#*>?IjATJ)0=1cWf%}z6Tl9nDHeWl7X*<AKhP`h{f*dx41Q)ghDkO~T8+v;#$EB#Rf!PbZDwAsjBNwy`p(Jcm`^It@UYG?lGwYJ62s->GTQvX1H^~K(R*KFaCtYVX-9>CCGWVUZ@X}-_`4O;D4M7PhhlE#jm*)#Tdk2FCD)W0tV*l9NgBaI-eB<=pF3J##SgsD7Mp8(xH10epN_XLr-@lvojtGFn(4ZbrN(3Jca!saJCYwn3-_572>*(p}hLYCzX1v)<igt-(EkBZblEUhKD4T*h@oo{qGIvquu>8r3gjzo+H3}3bBUW$<D~x95oJK$ixF=5q?`K`O2YeEF2^@!U_zIcfj=I+go>!Z<Bpp`^J-Wg~P{c`(1jO*B7d&iwlS<aZkp0LdIFwT@Rk{j>IZ6prls;eBEyjZXwuDn98(MTd9U6`T!4-?0J8mAkEtGr;Xw&>I?$6sM6STL1S}4iG2PgzlfaX1Q{)4;U4J_+C!qa=jLY2u@H{TWYC>A((O1HZ5>v<WE;XqptwyRIDJ9HBotv=x|)vus(6$I+Lo~}rg?31FPD?<lmpTwWWi6ps(<H>HKy6LEvHfu{R;>O)Tnofe^mY3cghJOSft%ACP0S@$k=kFhu+al6==W3zzI9mzJeBOd7S5bvgt}f;WL^Rb?lQ2%!c}PdK3P5aWHI|ysy!ZXHK%wq+_{w>d{HIh9PheWq9@^?qlnU1s5NHqfveXsPi`&`qJ#Fu6=4Z?IB`1c_TiT`IW7X|&ZK&zF9HB-aI`*Ml=H?kJ@;fH%R4Hb^7x`2%X?2Ohlo~)lpLE~^p@B$vF^#S%!w-XpkXe@*?zR;lyaFn>>^XKs4blce0n9M%zHB4^S5G&UWBp*lS+)*5KZD(Uz(cjLcX-_0l+?)HTHSbbPZOJ`Ij;EwJ7d2XnsfD?C0Y`{kf)q5qsoWw8QYbvP~-X=VpTZ*7TWODB#$};D935@C`X9$of|j0_i#lp(N#<2O%n96=1>Kwst;e)?+Ey8AnV6?NZoycDmSo8L-d0oln&VhVKn2xVGj;@Ti&diON|7>Qonc!jP$=s&oB&f_D&+2;bhx@h5}T~85?MpW=f(Xpm|;+wQ7jBnz4;RJB-qCTP>`9{X;w(w+UR{XhpdlpT}k1&;UTV?4o$k#?Rm>=k-W#w&mu!SvAXjKQD;JKaFt4_02KitpLG2^fKT|h&%XSP~V|`qd;zFkY^p{)=g@-f%GvZ=@|@}U6cKjr0>MX6~|yFf~=ksB)}`ewI>8po-=-$Bs%diwrNVr!$vSxEIyzL&E1yWShgE^?uh)Zxf}(cMk+goH&tuFpK*N^*)VGGs!zJ-vS~5et-9K$@#%NYu)M2=VZ}(6?9#!phHhy^RY8`gz&bQN3~w(@^z};Ai^>X1BTc7fq0U(#;_*pDwH_%zoS7>o?gP;<I{cXgDh`We!Q|6TBM%<N6VV!<Qzn5Ev2y@8Uog6EOkYmznSS3y^3wGbSn}GZ3K<ob+*AQ$3_p8cG;!fwmX;5VAr|dmeZPr=Glym{3_kidWKa3Z5`)wH^5i+Z?@m$*!@1B&3}`KYxDgEBjs%mK`fbqb#l*}7m6Te^Ty4~LudpM|<gREOIQ*734$2;R!2n~G1j;Iy^n#*A{vKMp)hzts_qoECJQus1TLf|m1IbzE!5Tw`bT1g7PEWBO{y~o0r}`)gb)jfgpc5bjl^|-2$4eto&H(HgFf8l8QY=7!qc1j|f+miWIa3c4j`7l=+76Fg8;xO<(eR7uj7(3QPKdcAG&61$k0{#Uh_CU*WM8tZ4GetQst#MMG#q|C8tffx%+k(Q^>EHPLTo)Cp9Mk#4c4k(@a1H%a)A1!JgqbEq0suC*9U@6h$BQ))B=a(I*HbyKnTzoh!3g4MnyItDiruK>J}@|1wj_m+`gLgqtcH6m!WV6QJ;*170ZYa!mV{MgwLy{4eY5auShzY{i8-Mh#J?Bk`WFTVu=@p`yM!Fz2Q2lSn;m}4oTES|M|pN<BR*bj;SqIXZ#iSd1$d@3tdKHJeVJbWW<7%b+9E;2a^SPRdw_)IT2GZjrF>{ret)X4P$_yor!2crtHwrhZ9T*h-smBVxx&sY{@ZF2~FJ_{o(#-<&B1^ul_JV>7HaVs%{;mK^KfBdbEIDjZ!^I$8tE6R}idvZI>jIUv~z4P`P>67mBv*PbCr!ntVzFsW?nDVyNiiDi0<FLh8a<DH6Uw(nsfapkBuoh*Un$Km^+bb!rN`=f^;3ZBknigK@A_>9_TFc~fGhQW3^Dzu=M!(Xn(P0xynSG?OVDs^#O`r4zve2EnQ1pO=sJ&tO21(XbHTfIOdb)1fTMU`NY);Dg1Y(FO8Sh5W`)h+~_`imNa6<K|)Mpa!g!HW!1gO8#09VkBbn-!cggcDv5Zm%6}90z8Aw8>YrVbI1Yc)&UcqJi(1JjE?oh1^9Yt-H2`7c_Ggp3VkNNOFUWv8(jyyB+vTs?0pcECzA)cWc7)dVB|THYm<@D>iQESjU>BZ<}XB)uw8&npy^(_V+cr|aP1I@6z{ZavA)T2q87GvhyyV+8cTZY+&Z2%mfH|ah*&riCH&agM1n_GrTqh4=5pr)^yAHlYQ9_Blco7UVbClvu#uw~cGrvxW|!C2xPfL{7!v2=`J5fbI7p>BWbN$JtKM>sg-@I=j=Xb{zwP|2B0YTO1>6xj1DT!g6NQfpzT%ohAxou`Z4v|Dm!2uH?bJuABDc`9>SH2vP0a|pJ8wFGNQlAm@H*l_I3X$!9bGUTVIZ2lYCeUGJb7abP!LUY)Er&rVY^kPkucEp&S{F!gu#d|3A@{&k+Rb~3k$>xnHC!Ne4v0Xs*A5;Yug8giyOAKT4P8B2nwMO`42+CMoJQDAt;M?VTt0*S;0oT!)@!ssj)Q^2YY`jn3B?SK$Cj?<?NyR!3w{XawcH{fN$eHQ=s0rjN(KM9)vv-vc|w`jSTPt_8RCjsNIeB89-O{dKfvlBrwKzQqmuj@<h=W^Tw3sVVw4B@LMXkfe&x`ayJ@;B3+P+&r~BDi9K*9ds2vqqf}KbsrkdD--4z_R4eGhH6M{T%O~9s1;zN%zgWE-9cPUr<~)%u9kbnd2ptb%YTjxd1H+H?3vVGndRm_c7Y%%n)DUSIJ{fg@3q0TwEgexOzp4BV&S`t;jM>hplo5Vk@8*7urfI3Ibtt0za(h|E5>^@_wTz!l46FP^9sw8+{{mu9*c3`URYONtT)oHgEneTyfH4AZtO%&T3fW<|QKYY3TEZRyS~~#;02i~D(JYn{lf?(ehkUc%EmsHyqbX{V!L(5+@TS=&TThUR8>7yx^66~L$Ey96pvPhf(>QN!vEl?#(^z<0-wcbA*25gn#A~--fjAaK-zdk;UV%`SkFrWdZ6rL>(&#eN_IfYiqf)Tgz&$QA$WwgCOiIAUZi(@I8_Hg5c%JRdOO!!qJe_Kw<+6r-4a$%UL}P@oP;k0Mvdw!}2ol-{g2k;tFsBG1D3qUaTPN>^t)@<lDufY>ro+u=fUcxau(4B&HQ*N#Xw~Xo(A9^1ybpFkysgM43xDC{?N8@B7BeIn_7$S0+^T^gIN8%2J+R+6u~27Xq|{3Wx5-$QK87Hm;eja^x)f=(-GUpOvr=aU$Yk!P6wIW`<klQ+;wX{HS$$80tWP2L4NA`h&?U>h!Ubmb$f9({pxC{}A_NEfB|8*<2j9)rw8ufk7H??CO0duv4gWr%J3^t0QgUa*v^76UH*78b()VgcP77^0Z6+c7u%+w<-E@m?Ks>cwGVel;sE_;zQ`KHjSx?Ys2(CEuQkm83Z?5@MsrXh`$4Q;(-Xe=LNcA)$^aOieRFlO-9rQ53kTK#^tAuF+GN)3|0wUL#^<q}SJXBz>Wk`4E>s+t(jjh)EA_~#e3CfWDmJ}N8Aq4Xdi#;Sc?<5~ZSOu&LI7+0>eYBm--KUd|3h`EO#z04QQW9p-+M;AiEj}N$Ys=_PN*&i(`!r4jp~-bHdFVwGV(bUlyms2VoUt23Hk%Cu2Yu#mzfp)DLo8<g!qofN3Okv<0uV9rn*cz^^$}Zf+j}Zp%{loz$Qadi_+4!9Hq>#MKZCZ;9-(^9Vn7TkJZzZ<#M7`vK`q43shHEgh2-Xun-RUcOn%euap8RjPDQdoP?()oaDLW^A2M7Aa|%%&wg~=gTpKMH*)<_5YyNwc(<0SM#&x$7n+5*Q)rCH<&IF{#m+qf}=Z;n>we_{H#ch9nZ5;4JUaj(FBMz-(kdwle#pFE?Fq6I@59aP^M}#jJ*7z&xPIr5YlAuV;-Ww?~)bnU_fVEX7p_YEflsCM%T(kQF1uF~j4Z}VJGOs;u)-8Dm)&1?qo={hO3#SO#{1N=r`A5srLNH}{R!goGvY%RKLN75H5TE_uTUHXMQEyITB6}zcdG4#jS_Zb1_z{DM&>RJ<HQ7}$Wu*Hc>EIHS%q{`zc5DGy<TG#9GmTy5y=H`g^sQkR=|R&}K)w(3HjxRcJ96})hd9+}ul6q6DaQaz%MlalYL;cDbXp#vl1zAS3RrMwvMM#m$*^Z*gN8G?6r8KV<)A(nh`fm}qq&FO)@kjgOSuemj1V-bv6f6Px3;F)o$J?e=MksyXy$oEc;Q0md~n2e!H6i{kTGjZM4;5$2!F6rZj*?_QHtRj^bj~vjcZY-PLK&p>)~Zjy%rgX%d!jXxU?7{X;$B852_6`qGvm=7J?Z5uLEG0H0O!1XVB`9TnnPTwuxk1!pjD1{v)bw5J^^VBU;T$eAk!&^dHEB`qGrAw+FWJ00@x;deH9V=cnLV`r+fmcR6r0U*uguc%2}PXL*_INTd#S6d0IG8xlG-?^SH5Y~73@LtUAXh#ZrzNS5*wQcvu`Jfcs#2=+e$$264YN?o+{;ZP`rkE#{{st&4>3nqD+E2n}mVH<_V;`U`X7O~k?v8+eq^7jbz7s&;VknOP=$~dS`fLi90`)2WznJmVDp_iM}X`qMJULYW+a7Xw`nq+=XRLJB6{i@-{7~Q3?#ov6`loq?t(sH=DgA)|VcwJq_Gb>P-NRz`8<tEsFQRC9Rewet_$+{L0-LZeaG{MTdVlj3*KK>OSZ^$HD50yjf1XJ`(!h19=j6(^r1m&m!F&f$2{8&UuWqlo!ndpTn<U>h@=lsD#9G6_?whQ3rQn$%#XciRADyzRz2YeSWp$rPuVcj$Sy0|#VIDQf{usicAWSr_<Wh<4L8jay!L^x59>CVU&b>+G17UVPE`s)&Gn!R^d>Lx_>Wb$LA@Cz?ggnO?_gTn?Ja7v<ptf33Cv}M|<cj>Q6JE2POD0oy5nJdU6sTl0jV*f9X8p?<Wq)12AItS>h2?-(;^ml4&FB#f(I-gad??>*!PV&ik^4I?WllF=4GwwzI<`v$B-SF0ONl5vkA?xh%OM-@8Bg`bBrz}LEnb{Z+sJMTYY%vzsw;Li4>1gM}G0Q!|!b98M$c(LcoY%IHyQiW~(!N-0xEY%V^O!jDg3u8NzH-b<U65P&@Kz48Sm%38KNadoEtT0f!nwC3US54NQGvh1Hl@569=*mzn33xsLHI<JS6U-a$ikJ+a9YKHtDLPmK9`A$x0Od=Wr_c~bE@1NVe~Fn<_QR@3aYRO_?Y^j5d-AO%nI{3v8?AQtz?ARqNwI`3>?8gk?@g1n)Rh;Db~OwcAR)u48j}BudyWn$;0YPj(jhmg^LQMMLcXN<~{gZC`!c?A^;2c>*%L&D_>&+D?@5dyZn<Fdj1MdvICW!N)Q3Xze~10FmIW0=6Aikb81gj?w{P4GIop7A@ogNScRPEOuw7Y)j7hS$RV1bi8A!?OTx@XqTvSfNDn(*UXbZn4EO(IN!Trx&bNO=B#9RH=4(sUS2EX^HH+=k3IJQ;g#ZZjfEC@KtXb}Mu6kwq=FyA&WH&TL;p3iF0Ji%94U}Y$_}y^pzGPV@Is(O6hMl}};+WUBq7i@T9XRfhL`Nv;91SNk6FZkDV`;gi8qglxh#;^&_Y(ic$8g);UArLdnSXe~x4F9r*GAg38e;w~x;?!+9n%YEthBf$0YqzBn{Z_?ubLj=!A^+ovT}w;hechfT)7ia{ZcMtR%CMO!dqGkPcEH+4#&)+CUumlh2oyZ&5U7462}aYX{1dvj{JTiJnH9IJX9lNSvQ*%_x&vV%_7UJ#@e8e?0f5R;v(UkS*8dyYBohGk3MVVH<QF5VHOu`v13ondR1(C4x~m@U=n&flDfn)>CXbz^0rJ8Lr1CkTSLAGvkF?VLhV|?es{1dHu{8s#S13NeAQfHckLcmue1f?Mjj>@8ciq@CWgwgpWtHhSIREiK(IY{@s&~xMF3NC<io=#e_LGAr2j*l5T4VNb?Mu11+0X9KA{0oa{+Jaxk!A#;TD8njaaJJg$GuMuVS!UjY9`1;_%6i-MA{AJKwVE7u6)s(==i2*_<vs@RMl&GJ=sEk#{=0KqAj{OZtC{>{xRe4yKJ*6cm4N0^BTttqz>jEizDGelpjHEBx|*cDcPFTvM-Y6={qEalx75%dDCXGyww6a<~^3;Mmzo5KzF`XS_SlLLLsLVsa9tBv=LRXUT<_TSl>c)^fUCU8PhR4X{?sm}zEq+a)C;_KCo-Vu}m^7`;Ot^2Q~=l!0Fbnn-MpJ^B1OB8mgF8tLkTs776wi@K7X;@1Yi_KCFn;L2wUy9Pn$ZOB#vbt_HFsm`Mg<s)P=javL(jaiAiAZ4VhjCLEC4jO~YdH;>fKqDEI{F%IdU0;RDi@}?Dh>OT)$o$(aTeA?x<XBBec71m71`_+BVOjJLNzggx>`6&;VJand@eyH`9YfbI$sO-aKz%#DK{6UU-f_gRF);BAaNsh{Q3dI(zWuiWIpp`1{=&!_CGlkjYI39{ca?P&#29esEKjxIS0uS+5%7gaK~cs#FrFTXgOZieye0}$!PPYwFnK_3@mKwC&>4PEErrOq4r9QsL_}g2vnBiW0#{7h!HvO0@CA6_?vG8>Lk3rVxLHjBaoGsJFd-woZS!Eg1GNzwC)y14CN`~0C)hAy%V7eegx!KG$qM?o-;0Wnzoh7by?nEP#9~;wuYZVWfvtfV6rB5m>#iw+wMt6^Huxgc*^XahPRBk7i{#ufTO}aNYb)hN$4APJmddLsa3ovvN60F7v%6o3Uxlv5uR9F1Xl{3S2pUZnNb{|PaMT!^CG%q|a{Wc~xs}Bq#FZ2ERK(oISIkwkL{ALx(Rv9mOFF}(JO>=4wxkx||AYKY7v_#)lWBy>ct_4exzuJ07UhnvwvgaSgvo~WBReYOKO(4J0sOOTNPJaow;S5)nwwRl=J4+C$2n_wupKzTPYvbRc{Gd#$?{lqLjI$VT}iY;^r^qkh729v<7&Ar4A&}gVO%?|0lrxvJd_Z}GKk`%qF4Y<R)-#)Z}xiMLYq|d$=!MsBf4>kjWBj~x{Pb6DQICE@{MtUCe~@KbXUr<0&MPm!0dpp$xC(5m5Y~t5~R3`8Y-tkyZM$|PUCL;Ua)ZD9vLFR{hHEWP2j~|+lyMO4ReEh>2p`kk`YdADSX)~L$Z|P{86%F!o3OF-cb_ije!jp*9CQVGgQGm#hTB8&CqS|B45=0jRs)AbH32Lfw@qN6e@tJN+~9&Pz{4O2~PCcU@@|`m$lPEx7_SwQ;n~WSh^UTh6-Rdg_SsFa*FP3oeMcMTYa-LoG_}#HzV_~po%RPiie9NRD*kDnIpBulbq~ZSp*Rs=$O(<OpnJLzC?vw_9ph4NR^C?=+UOGCQP^~^#Omtd@~pcj4oBH1kw|9-acA&+8ItW*?BTC$~c0birW!v>A&&@Oc=A-N|g#%vTBtE$fd<b%Uh{31x;e5Wod*~z}TWwpk;<0C6>482I-+iVpX^Vyq$Vxm#)fO(glLs)HiY502m20W2ANkK|r~bP%qv*Sk~B?(L%nOnL*XyCFGZ_V*M?5G=CGYGGohXMLJr@RVxFq9#9aqrK*VGh_BM8A;O4x+Ym+mUO*3GvJk!@j=FmUFgN{zvf*iOdvyx;O&3fRi#u$0{9GVT3drqQw<M4v8*4?vd@CsseHtj&Uuex<Q+qYp?Ar2NU~02j{xS4pWn{VAya@vUWR5@w%7j`OVmUR~nS}>)<P_=^@4tDJ9q<IMuwN9zxN%X}sTq-INO(g#lJ5%4bmoBMjBLmheqH#4{c0vL5FAuK$?iJnH`(%flc1W!e)Zmt=w)~|6~&bC@`pTc^8f{?Dn()V@7*&P@2jVQ)%<DSqmsl}KB&WBD!sUWgD0N~DnIWJ83kzn`9*vc(!2f{)I8eR79npk9k!<omw`cHcbXETn_~r#?+!V1q;HU)R0*Bmmud@@y*be!gm<<!#+WXkoR%~t0~vc?I@KGKwK}rON)co}d{>Hj<!yBgIS$u`PH|j)Jlm26`gTxJOvKR5=55r*6JRuXWtteo%K+&gUgbvlK0O6xq00%Ha@D!s$97PK$Jr_nS-fm1LQ2gO;vxnmMi$R(1Pi&>JAf07-Ve<!U7&WMJf!iA>sl4x_?l6?F51Q3>_z}{|FRNmEfr2Vsz9R>GoDMww4luHulV0Lm^yx6?H9ay%b}KfTEg!7ZWqX?qPauDu+CPFy=@>|bFoQQ+qxU<oI863w<X*aGNYs5YU1X3lUb||kT~2p`JHQUDKUJLNJ+8_MYZ)bGX3xCQ15^}AAXL6Q=5DMtNQp`E^Jgbwtj^=IXNGr4Y>JBq`^YjhNE2z4LK4w;>FzZcqSjlRz_<%@(zgg)KIpwd?<(s{1qBq(N3$1h}*9@zgk!#t4hUFH3xm4Hrn$(!C!oTPgFYem-M~{e>v!XJ1>U7FquLTktvsD0Phvgbn|Q{ApaH5bl)fy{Di;doZzUPOU=;G`%_fgEtOM-;$a&P1);!OcmEQ+|6?f5VhNTNY?#`8k2}qWHwAw@MoUE{xhwG-=7fT_Y%41ha|)<4Qybb=eUas+M7Zpt_KFD}@~BU>1~BKE>2A}J$oO~9oC>INfuh-vx^r(AtwyifkFSQfI<XC#h+`6(cJxBDnH+M$$t9)Qg)br&6b*_*9(*Ll2wJ*&(`z>7f6--4$kmA01m$ibhlJ0Z8Q`R|e0d;?d6SiRcTiKnG9RH^I7&n^;nwJ;Z*Se5C9u5O2F=va{LMpctS>Ak5R@B|ig<b7LW29~(gdnAA5ui)XbV<&lCSM|yUSnGuu<8^llaIJBnxb?7&l0ZhSGw*Pbkca6WXZX{)5|JA#@pLfLgnXyX#L&dQ%N;(h;b6=z3)DMLK?xp+!=dLXw9#IZP4%U9jXF`8e|m-@(3|GUmC>+Y(-&_1%oNV?@L(3R4#%6H?3Fws!s~@_n*;yX$66)u<-i{3xIf^g~Ti!$vs&zFy5xx}8NxRlwzf90|cG+4;OA(whECKp(!C2nrWN1t~)SQ({oUQ?MW4DM)sW0Bj<tW<H7dpw*RdXPc3c)A6AAT2eTuvA(;{g{ja)yQmVFzn(*NAyoieB<h6_eMzF1<?;K1f8n$H-k?hPBh~jZr#()n7QWv;wAJ7PGU*`L-@RUSG*7@)-hDV4#3hEku94|$WNNm45Ec9_yiexq0$&T4*AOP$%61VUUFY*TOTLy=b4}VSCGF0QpU{gcDFqw<&KY!YYvvSpY@3nNyP#g8SE>z89{ccxBl7sc(v4dZ%sfUQXbZK#K%^nG%i0P!fZ>}!4h(|d2%-Ofjb?AtCk4(x)u<e%{;a<gf%JJhyo_6oFxfyLX<;vksRfJbOp8*M`CV9efn6ut-~?G^J5IPmWkolX{cta>QAi?`dY%cW4ut-K#Tr}?SIPR4>zaXktpwc}^P_Obfnk@+F#b6n(}JTC>Yuk{F#PLX0S{hYXEEPt!xUY*6ZJP+zqr;#yMm{CJTm5dblgA9Cd@lxP8~JumhpQeoQP1H)PaCJFy%jp1gByRTU}h#31u@X&Qa=m&@Jazju(&x!Iq4NnS{p64+qC{f6{GAOEwW1*B+pL(UCzOn%SajBz<g>EEOjdn?{N(sRniKxd`D(9iU*@6+O96%+FE9=%L?6K(ApO612@^xinUFW?|k@v#P-r$co4c{911<r$;SwUq@1A*L7FW;GZgSm#7uUN72~eEaG_>0=-W37IcuYTopT$^oH5(x#xo=*hrvhONoc~{{1>zIw$V~mMeoP`w3Qs+Y&GQeDPfK#YuR`g9_){1U2;PO;27#83tc}DIBDK^w?O(p4(2q6gfO%n>zGHmk0|)+&l|g6QCeTiqScN-*fX8nDXzbLfOyEv-udu^T$77s&Yj(Vt^aE+8JMKv(xjz8})ty5zFb_lQI$Jk<~V2A2dF%9sDNMu#gwD;_>plzu3j#Wut=`L6ld^=-wl_JULkB(ZEt?D^3MC;V^h*mH_1AhpEls!>bQyv_{vg#@MUkYHASIzlI@1E<Dw7F08E0Fz++rV>8w2DMYR7wD##3MQ~l)$quWEypgXpRllOp<lYgggObPQ-99%4%K>9{Z4vPYjCvi!-HR~9`!$?`L^lf>EB59I2qHa|xUO9bd$a6xm#GPcw0=2J+pz50PgT6i4^}UhqhCh!wFes_wiJi%*qo$b`-F-fuWuR;J{I;P2Ve6}mIXaCzXV;sn=4+-?=PY+Ry=MEiJe=XVaI|#$#IH2l<ViGBBiVw2-b-aTQ)qd=;I}2fHCAnX}c?8hXs)UMc#(ia^GLgbd@yKP2utpoi;I4>9ax^i(RZO4SB!0vDe;|#0!xM{5-dA)9qzItEbjJ-<B+BXqZfS8ihxI*o%3h6XIRB2|R}af+U#)wVkIX2it*Rm)MgH$qEh+myfcuiIs4Xo@*tjjb{wjZ?G4!8LC%*g=}U25)Z=m{G~6Xa|!1HTg}(LNBB4aHOc_&fj15XmCSm4N&(=4DpyJnT01TQpMdHA_S+~`n9)xOs{`J=C&9P5-v$8^WuE76f)O#a6(C?x#KQO;EfRQj7i&F`@GQklTw<KIGCu!M2)g3!ie1K@o)>_CS?b>Sh*ATHh=@~i2_?W26Vp}Yo$uqIV#Eu8j!0qLlG~=n6YqpY86AW0am<YOY*^GYyM){&yC1u7X`+pf1rAam$X%2)wUe9*)8gE7A?Uknhawk-{~3*`KE*fQoaEekj~$_K<mxKE%2~x2i#~E}t-m6FNz&cM98p?XQ1v~7r8<OKY3E~grmZKyPand%!qU|^mY!wBa}<&nPiC&rqZlb})%3HRk%W-`?Q_|g(e!g<AR$*HwmA0PD=6}z*K+(`H9%ep!Ak_jAc8;%#j^?%ZHcXOdD_CWI%2oS?wk52!~FFm+U3dB$e;$~>{}Z*cK#)fb_=UO3c5AHCWu**+a|PPS9bdLd{PDlqy>gG2;P~XLrLJvUQ;~g&j^oevu-8C_hdtNql#nTJ4o5C$x~`Tel_tJ0zY-PEtfRZ^^&KFfm1Cru!m6mWq}7TpG&pS8?rLMs;19IY>S)~PS6wXs(Z|`_^yr-5jb{^*f;wgT1N`ll5P7*PsNPTE~-L0nTv7wD-TCMR@jIH#(lbPoC^ZUKH&bEuCA1HClr(WJUj@BDhc05vd9PnvaU8;$)dqKMkL`)sV=m6+^k^#-R2ysF}FAdvYDwtveD7Cga){HLJ*$4+Bf^)fNcTTJfd0c?6lRi?LDNyj|6PDQMJqms4~*cORXBO<he~bWp{9h&vo<HFI^I~#5F?7mxyNjRi-z=aE<-h-ZB*GD2u*Ir`$eW@8=*pCWdb>Ow6riPWAqSwkmOemkN=4TC&*iDWGS2G$#duB*7<h=By$;dxp5GMl`uqpMRp%&SmQe`L;S_q<umTLUZCt`=xh$j0$Rn>rx*8ytGFnl+sK7&0Y9m(9aKwu9Dve<j`wCLegnF+(*Wh3k*PQV5FDh8h9ynLJn4p<YmwtLQM+M650E+-hu--OgpAqR#l2+!zm_e9R0ogBdM;Oo4p$x!2n6=Uh~GDQY|$dhR<}i^3qL7b0pMs!E+VMORsA8iYG-y!$+mb0&V#@U}0mIvOLP-nC2RuF*9%~Wr$53*dVjz?n3;IJsinE7>0NNR~o@J>L#PV1kDZ8U>jrEKpOKIZb-3s=mIZaj|B-V9W8;)k@ODu%D8@&q&~LbCX;@?+4uj3YM=$#aqvJWiAl10Nb%LsY1VKKw#tl+;f@gBInd}y)w&MrQJoCptFnNwV$2oI`Mdc<XYq>k9#(gBik%Q4AD{jd!)&QAYZvJHql}1SoP?~}K8WaIyax*5E`+OaQ)5EHN_J9yN%B`MF+EFp8zm3#7YMJqL)TBw%aYCP)M;}gh5@O_7zIwxS)v8b2^h(Rk!1jY-V<1LWE#u8s}nZHfrr$&G1iMck5#G&L(#Acf5;ko*Mccn%n@)}6MsBxPGn<!){=hFt+0+1->U+Qa6Z~)StAPod+YWxScN>XFl_6p{%KG?fmuM+tx=1ji@Hcl8!{#K9NlLqiU+F3u>+fN0asmri>?vk?r&h*&=n91vEy4>cbt&zwJ`}3h+4@~qy_7o5<XID$9)T{PuDV7lY|q)yYywi3GXMwKm%&xQU~|)CPdW3fX@Y|ui7X*9y+3%P~h0ql{HL>&+hM012TY8XJZ+Hp={7Dkq|kJD@2D_#ZQ<-^LA6g1dl#U_o_46-n=*MJ$BNmB(a%2;i+U1xf_tWLM_kyqUQNfh`sz4<=oTd>0tui0BAjNTQAlNH^Q_dY0@xvkXClS<q;V39SMe=V<;J!<WUn$XXMb94iv;u!-I(Q(AIcuJkR(TiiA}(Kxf`|B{=*CBrY`o(aRlOd3_hEv796JKnpL2cs?=RQGmV$Ot9rnQHX1M$Iaz&!saC=<g5Wc1uaUKbam9YsAaLJd;p1u14JYsE4@pyCDay#(nz<QL8mY+y~CK4C7bD}R~PSZ#BGnJRJ8nIq~B7;gMfrHW0}{bFCa_v{*}RKK@}9-5kZqv?RTvqp{Ihcs(L?rQV1!!6WFgzUjUMre7D0Dy@U$YddTH;v<TgTzMNBjz3)1oCfMljgH%!r_Xv~$rMo1JNsp~kVRRvUuM1bDSWhK(O|gN|0`fFc=w$VH+943Qb?xBXqdIWQwh>r*@4MUrUxN|hDY_<?l$2?Za*m-ECDZ-bdlMM0?oB6>bq84o<;w^ErrQQjo&d7irgOVP?4kheAhM7^My%!=OsU}?K^j-x-Cy51{1k@#;L#$&bBSsf5F=eoX<3)bdxt!6$vW0PkJxX?+g`|iBUHRT5P&*b5gsKt#?N~rDTF6*z2x@3g0LLlB~9s|_UBwANT5-h0YzkxXNTstWN8zrcDDzzWW~WSpU^;xYp4SP{!Z7(Zb+NLdaMHnz%6%Upy-(xjCEw4)ADx&nnXfPo>L9Nis&)kG}&pN&`7}!Petv{b;oCk#S5T@&jSUa)9Fz(m<@{-%l90I|6LHIhV9D9FR!y{Ry1*PT+5dcwgT5>a#*Vz_~oZT=^Jr#H)vv+$faTKe0MY}JAdYa;=u^8=fi@>6bkAq_Kn`_UZm(6tEry0tNTn_VNj7fd?Ej^GRhtI`(PG)iY=~1JShScyY49TS0c%}!z&Zz8457qU(gUi)ez?;vzY(4QJT_e?;N|o8Jb15HDZ%TpYO(9nwz{_r$bj(mC09_D@I{S>FiJ~4#8Y%<*)pgr#!qUZraGsN$gasib8MYx{@&WX<!r@8Q)CYPoc71>gPghV&S@|fQpP0X}1v1v|luG-cm~gJ&4K$um(0*rQJ+ynsL$J6J0F#W67zCes!^NbeEpjxZR@flHeh)G{~%31F58&7TZ4rev(J5?L5xb;lN~T++D>0nxZ5T?b3Ff2<}r~nl4x0<_+}=#c)2&Z$(8F?96d5d<cu+v=&{9n9Ul3%L;~ZIE3hBq6v=v=tQWzXZpS5G4-0!r$8rT@|^u37uL^4*OIJ6PXKJVgpx{L&tKx^_b5{OkY0jPrVa7yT&1`v{Bir5Na2Z4<inZ62}%|_y;ODmWoX)5GpPaCXB072u@PT_v>y*2+gCv0DAj^<VMRIe5<R1of&yfej@POq<~dLNW!2Z#9VipiES7%2f+oa=5ms`9^7Zu~b8Qe6Z2Qd()wFjX{1pM>EaQS~++w4dZ}exMWG=3qHhMUdWvKd~%sb=re^h<BM$3B&=_>{TTtxUQ<=u}?bsflAmf@Qpe0s}YUm+L|ZlrO(KTOUW5>L=p`Ej1q0R{OjJ{xkZ6FuLU06kH0E%iXUzt}Kus6<+G;WBqeY1O)r|6Emcw?<9b9S#KsuU|CcT-C^FgVBC%kylTq7<voAXFg{xn`Yl76}dk!S}OdT{!5HFXcc#QUmHL(<-iQrGS#9tOSu6H!Ec!~2VIc)x=1-2jh(@s?W6tMmm0f}Eef|`4`xrx!@E|y(6fsSmJBWHW&(N*ZFKpv%qoFGB|=rSO?N`K7$$W{vyygU2DLy0;Blc*A6Wf>4pjkJ;O<vY<EJ4>=NX@l)o21$scK-~o|(gXR|qr<+wE7E+_38ojDNn3gKzNhmtk$xb-g?y$v94j4gT9hUM-=@ym9c4a8A5^`(jI$dUEZ5)jMZpdl|}O(uXU2g~D;nxfG^eQtxK0R-0hGo^b)RR+av{zfRxzMyoGcBj9W}6AJlGBOzP@%t!8~2!M@o3%zw2r$jVgq3iKA%ookC(9US&)#(Oj=KDHKf6Kapqi`I}$|WD5wgqC~wCPSW(}m-*(SfioN}s7cn{I_1fGl#TKIhFp^{F|XeVvHHp6Q`)#G=9ad>!s7PpvZ0+k_Vf&m+((*nX%!>BSh1WXf$)p1W!q6<~&VuLouFk4ILYUjt=}I0g6F|Ef8l1W!d5iv4&wgkxC>YN1#hVa%)k)55>`hLthq{*QtO4<@lSj%=~1@7A=lA*94ttRyl=LObK=;^vF|1(SOakh(ZGdXcd&8N5`6Hj^fqvA!9e&r+5AwZY&t?-%SY^NJz3MY|N3eBI65ggSGB>{5CSBM%9<H2%<U8x?kZj{Qu|$J>d|RSA$MYR+QMAhi1l(o>A*pqriH=69~`pp6uvX3~izZPNkz3=HK=CRm+aCu`(~IP|(wye4ofk3`#&V9+!JnXC?WM$;qOVni)A+{Eb0<d7{XqtFa7xG$Xj_%)(2Fsy1{s3!d*P3k6U34~I6EQK%+$hIgf`*tLSU|wtX;s@YEXjewNA0?%iwK$nD5C)<VArPT}3?$tU2rtMur*nm16D7#2ugYgG*$dn;O4a)?j{}5nbm<V10tqt~{0v#E6)8={OVwi&f`IVlz7dGW3V}PpFKg#iJEuKgx`xh-%unM~*&%y2Fk}j7QgbraD~AT*Rp#6g=@RHABC5ZL{euG+sRxQU5}7isgT|Li%}r_H1&^Y34ah$0f6S9!+BQe3BmV20XVFS}sql;xAXfMFv?NG+c2>pW^}2f9DPQqtt2K3LoGA=NjMRnCat1{px)=4+bRuWa?D=f|6mV%~$>NxU12AGKjs+Qm;AC-dz*eO)a4lr>&)Q#LrjO)}JVm$49^_#isuf@_oo%~M8#HcR&(F2;bRxEINl}Bw0vY)u{8UMnY-mj3OJSeV;B%d~rWkmp%+Gj9a_e>gt75CZ+CeuMEH@NbJax$oa!q02uXi#|f0b>AJvf`qYX!%pf)s?^BrIzDWfcVz%wPJ5#R&2h5q#zvT{ggPxYC1|gOWkRsFaM%&O5HTdI6Y7Y>6f1Nvc`xe52z$v=T5Pv#iNY!myBUBt>+7Zdx4cAUvgs15@HX0YC+u=l_SwR%P!n4_6DDp`S_C?HTH#3_@F;;B8p0&9a>7>@0bP!$AyLBcLf}4zQ%W*eZ2LtUJDb^^%th7Zf9QK;;X9o0zU-A#{&v5SLX$k%pTW*ifLRD0gjZpX=qiONV9yrH$H7F;EjKY73k*)Ml-HqV$-77102k*m!mQm{9ai4<fP=>dDM1a?O$h(u2*_^Y}Eo(j8D&F}`23IaK+%gQ+ohdssbQqT)excKlZ|km$-ok$bEgU)wJxTi*wA5S_K937(}6#R26Riqmnr+WmdA>>z}vYHlk}#6ITv&%1m!c1J^d6-EE3FToZOIoyDf3z>{@iTSrmC6AMV^?6@#N3Y^c@p}u@`qhRQZGtKIA24A&n28WhXH%zi&UtJHRB;Fw>oJIZuzAejjwZc+$WeR+Fk;@=tn&N9WnM0+z=tJksWs#lX#mJJkyJElbeg;$$y_^DrYTvfz0QGG>R@tQO=tQa{pVJ-_}_t~bL^$HYrZA^k26bwZNeScL~SoUre<7jh_G6pf<|Z2s+1KgVBcx37=LV2$Yv*P&13~#mB~ScqUaw+aSkP1UP&`n-l7D}gmcOvYg11xgRD%#np4I(Y8$RQc_q?rgf?*S56NXaz^}<E8BI2+TSNkG<c$f1vP;DQB<YjK#v^Ky;Qq*@9aP0&4-ph1V?>?LvJHV`K;5JAb;l<w=6R!&vV-D=kF<#AVh9UkArlW0)tBm`l0FrYjLR$Nr#<(YkJgR!?vy>0C311Ng(54;>WanH&vB2)D3Go)ELj}m`qAVMaOs7OkBTDWeq)JJms_HwfrBt)fItp~*?n9Yh*)@WL<5YV=bjbVb_XF5n<5`2*X!~;>bN9Dw!J#nsEld-53>Ag^m>gV*!?{%1geB@3iS;dubV29t^rC;xK_>zfs3+h8k$4&nXnq@V#@>7#w`VScE~#@3ezB>PqLxcdLz0L=u5Djy+!HgVkkc&X=u#z>l`og=5}j*hoEK^f2VS5IN!iXcHg`(Ar~`t@|s5*dJIOM)fytPkXAXJl0tW1l%3U*4K@^6xFwuP|MD+dQ>@KQN5qd&`5Ms7noP=Ial+{uTsl1a5Qn(N$-j>!I8@Qwb_EG0Qbj2pR=y(TOrMy~6Smcx$i|bgRDL>S{c0GLpJ7n{txch-l=SMQBB07XkPz~9r*?b#<(z~C@cyl)m&+L56ua#E68Zr>bJsqqfZIw=%RFG7o7eHB0rAzejy>^c^)^p0iW8Np&<>VJ!K@x^JU(5CPWA5sd*q!f_|w&;(ECojafgh|20Xv=uueh)jF5`{nxZaL^d|$*glG9I(M<O;QYJv(M;s4M)qpbME=~)b!80@k5Qnb5OV3@F7Q{P!+0~X$V?R~ddROr(N-!<P(jf|T-mZjHjuu{q1zDwOOebUQlrkWZuk*Az-Gu`3mH8XAz?R)&CK!&ZaH_D(i?nGb(cTY&dXCWGe$@aJ6-P&0s>pF+EKYWn6fjHU6t{Has*Q_8P%JAUX9Xwe@6^0goAlw7!<}Ltpw-sSZ%;=7xTo=wIJ;YXC|<QjsJgF32oI1|*M9^QQ}oZ3<2#M8wsWZ?U}M87T|L1`n{F<t$kVpy>H%CA9fsOXWfwOHob$Zj9$O`k?Enq`?VK`?T5XnTm}h6W{B?kQYhrN-G%vHOF*4UeU0d+R5)*l&`)>;2c|_ti*x-WOEkw#4<AeHQ`8MhpL2|toB4qNgdOvDdOSR`taeIYIF%$=jk?v9}O&>tpI<l1)jiV5sNN6Hf#ZH-$IdN+K0aQ-J{5~fo!8SQM=K5A6_a(`)cS!>9isy%k0de=a$dc$)0^p`2qu#Eve0zYj^jt?}2^R1XM?)e%VDSK(OXW}jr7zCrFY%3-Oh$d0D8m(%?dh>m)Q=u8pBizRpr`j7+i{Lrx$~2xGTt)+E7lHdu!iMc(FroH>Bi$x5)`}lj!SHam=I1V%Y0r7M=vx?-xPaDR5XOUFDbHJ*LQh(iZM2q-lPJtb2*APJRWC3?XziYl(j{i);;ynyD-0KzXde-0;-l&8$=Lq+Z+G@0069vHr7;F`OL-BuydB6nGbL8cYn?7WoIb74y*a?O41AU>FVPM%44~P$t`7)DWx|h=?LEC2>_r100*Z5q5+ZtG9roJ;Q{iZMgb__Hn85@Rg`mi1A)dkv2Ux-=8el9WX$+%hH+biqz1<&!rDsnp6}wXWzVV2nBAzRchp2!<mkZ=MvV{h=E_ZNRg|$|Si4Ci8D*i{>PE&}L|;SO16hP$*M$*98r92WRHLdJj%Gb97Y>>Z>W}}?mHeKLSM{VQKbd8#q0fJGdCO%2`G!N8_VFaTWr4Ri)&Eh6;35JH3~JwFqB_Fyl+<7T@{pu3WSL1uqkz80kL5zKVXy0>|3~-Hp2JaWCpMcN5Wl<2fYo^xhJCH-V$5JL{1ORLDoEA*x*A48qj9@g?CL(A-h0t&U|!N#G|+!ieoBNr`9v&FVGrX-Ci4F0ve9Rl*IEA>efNUs<ut{xe?_0ID%?m_I8Z%hA?X6PbitZl*16@UNRI|p9;H0WMP;4epc4yQ7w9LHj9uBU|3QJUbVnDI1K}(d!Z401=R;Y-{BkhsUdoiBE*R`Fn?ca;PcAaOE{mcug88V{wb$~7b4k{Qv*G9f8;)OdAu<iftwy84pfHUBfqDpY;rPp|Mwtye-Mu4Zc{%i!W=q*7tLb^I<p>Sjdmg8zPXX`E=W{+Hv}9FI{RrXIMcT40=BTH9UP+f2;k<dHSFMv}V_Mwato?bm`<{E%Xrd<6B@RHsh|Xnc0EmjVrw1kM0H&8ZvT?HZAn$y=QJktYYD1x<S56%rtlp1qOV?q8R&Z+Pt~Q<wogLc&bW&Id3L`iQB7z0mAvY*KI=E{kbmb&7bdSAK={wm2Oo)9Ex8Y#mTek9xk-2h0r&HQC$+^v{b;$ZkWnVNkW%Iryl6Y;HJW3rH><TWpK(R2uXDqqM)-5$e>ey{{)CRNKW(kZ?&YmRe8a8I-;?p_g?f`l))9sSBD-+Q<RWfhsPb*t=nQ#V(xLB6ItPalo<wK?cMcJ=&@39xht^o~1nQ4}89~Ocph+g#r6YWBprfHh?bhZPvZEab5&SVLpxAv0^C3faPm#dGvdUHx3C94od8RS*4J)+wYVuCFw9bbtg*QJ)LQ!;HHAhMF3(Ks5^+B`8ZrYUuXq+3^7Uq{k}k&--U#u;+Qm)fOBqYlYD1MxA|m_{j`lGS6Fc5HPx`}u_I+p+ht_Kc?9OJ3g+hl&ps4J90+=g%wlLxuBrP%<|^Ddz=Q!qt<m(!1d`={&_7_MEV@u9A6FoOJ*1bhM|9H&?xRa?ykF^^-)CVl>gEK}@LOSL$V=ka&ug5DE!qg{apNDP47XiZ?}+EGR-SKv}kGx01PvRjm@<CnwAT?!?yPlO7V{P@P+MMU<~_553mOv)ebQuAU1rIHA2C39EvPE7x^z^PC)jTtWy<eiCws&F=0v<C8N&W<!VOHGwc}p{yu)K0rXaj!^r069LVJuYEmu4BPqXC#7`TQSOuy!re`6=#$)6=$)HwP;HkyLgaH9=YuW1UP;`hU{=dK0)(9FG33q7Y(VG#ch}>mj3_%D=`XTRc;U!))D$fap$;l|p`k+8`n7<;g^U@N_*z@KzuC`cvHQWu*Chkbw`AHGs`4>p3l#|gqT-xpwI1I&h%(%6Xi>QtmKdFVI~~leg>B1j44dk^ZXppgx&(t2ylTfFGo&cerpd&XFeolVfY<(;0GI$;#*smzcqVF7O+wo5z$hVWZ}p=Z!?1P?!!Qj#C&zwVp*ERJhH_mrztJ%vf1~Ia-C070&nd_e)cQKo;6!AAbegY^lr%~CQ6y{4QNQ7!xKKb4h)6vOON$QSjB;N^eP#cV74ymrP8p=9#MGsZg;<4Q5bUuCMoOU7c(7SDgE*AhCn-rX%wj;D={+nML%SfzCO+HUg|eUcicWltM9}k3><dJ~o>!WDJ?>t;tSNdXQcDs?f)6NWiYSkHo|HTqT_zkX>-D5lp)})0wL7G=b!10=pC3Ft`|;1=Ot2yg;(&@4k9A>nESL2X7W#JKqZbryI2j3x4D>+}0KJdr;<~QRKhOhR5VhLGIt}tV_dxDn#j*nGP}~*NG_St{DhxAD4cr?tsEAAVg@wX>x-CUWhSGmkM-$8QEdHdVD%hJx0|56L8XHgaO>Uxuf-`P5)CJt_XciTjSUzR)Jc^RvbI7_V#u41}kQRajbvXiobc9kcE)p5i#)^N31S%c=M>`tcRNd6Nuz3BVPRXjogENeny9}W*s06x~<p>CaFaQu1A`nR9(Rer>53?8&`vC+YhY=K<h?fP9VY4tW#o-XfIA93^1w?>gFc1*{=Ww!3*)#Wn3f7C9TehfT3tGi|Fw7yqrl75}wr}YmzcHLc1d?qb2s?b4cwHqjX>O<?ztp`Iyr!ZX&L~q!lgcZ(qe1d%KY?G{IsLv=rM3n8(H?X_9+EloLi*EE$EO2}wF%l8gM|+&=-q26|MZe1b%$@%^b?un-_1FX5<;Nx@V%)9gcS!f5`UZWf7wUjO&EC$9loivH2k_h#^Agn{%xPkTKY|%VN^BZj}MODe@#5ZTX4hyh$4p)eHx#J+u@2~kDN(qW>)<qHGZI(uFpN6@y|a(xBmO?&2i=NdSD&GPf>VSZ$>d_j6*ou4PvBUZ=BHH*Ah#UsWF*KH|O?PwOLUAhIRzhV^<R4+^{iv410I*y%*nvr;*acgNKDJE2m^dhIb7F)WAj4?VS{a9?eG%Ylke#scvmu51t1n0i2RUgs5<njtXlZMP3P&4`v*3N<Dza&cxCoD0spS2t&r7#h%IqM!n7hhf-X`L}Pj8<I*>Wq;3IIHFp1j*K~nO8-Q}#dm>e;wBi{vW=ED@;CXi%kmpPL#HA8?#VK|fP8>NrhCZZ#(k5PWRP(amCsY=X`2zsn|GHVaFsR=Om(R=Q5Cu9B<*F<|d1!)=BaHzxE?ZBf;^$L-tWEqUB<bXNQRj@T4;z=vZJ}T@(FWN8;udZ7an9B`oxzZcsEG!iJi-3p3guoJxyp{;fV&zE5IiOlq}kny)lFlZ-RwFx@X26N9LLYKaYo{U_MWe+J0!XtnRTOPx%9gp%=GOhUus22UFw<XSPCv;S@#)B!<(YFa0fK+Hzs4#BkqxwsMxf%w0uW&)djVb9AhH-o{odDm}rhJ<LsPtETeA_193TdGFb<D+*gv4i6<2RDo#3Mht7_YPK$ANg}8j+3}z;1*-j5;JP^N>R==%^uD&%YncGRgFSmsM49-J)Q|Vv)zg?jmwfGS*gaYk$@n=w@kzTjw{Qs7w+XBFuYp<i(I`hvg-y=9GSU;wlY}*PynZqMsf48T{nPnF7F#d+4;|AtoSKE|R%@HjGHqJK-81i4m`UDrw@EPU=YnU>!*QdQMg<s^nNQ?xp7#5urGm$4qt3#FfA=ZC2lA_nyjmIx>I3Z0dF!d%y`=jT_H@Xm;&Cwf9u{Wth+?hSdz~VmIVwVK{n|ynZZmz=@R@Y&s?B^4ESVv{E2BMfRTG8FU?V3b_rnSlvxQZ%^iY^MS!z&f{jt=Ko{&5llYXu!(2<N}wHOmDo%7sJ<q>G1x(dPl7SUm`DpzI!B!2c;IoT6#Uvwmh^k_*3C=xnTR7Bod#i%3q4@$DEZ9T70Etx4JNz-A3ZBr5LEW}>BWf4CMLBG!{npQ52nJcw~;CS=o+8=PS)seW>&DXo_uu#@h)%j7vPqyH(ahpI`o_i;59qanG&>Q)3IAc^nf%bf6gW>waEK5_{q**b~AuGR@3OR7S~RNv$7{YkuGFKbOgOprz{eR(T%=Z|I_hJ~kg+JZJ6Ax%(Uiy)f<VjA@j!>V8k?2SUhpAu>mh?v(3F&AiaX~UkoMcROCd!II=Z_FCBob{(AV3<cJX<|DsA3Emspw`W2_UB^M_pHVlF20yr%YnrC=8?6mq(k<R?P9%4Rt)>t_Gz!z|IaP&j8zITT4R^%;ECr?ALCIyy#MO6=1L3Dge+ilS!ngw%A=@un1#+=1@ZZOSEAumb{)v^a=T3ywMj^L;k|!)Ezm>kUG`PHuvT>Ag)kcxaFApReDT5~N^@SgdL2S9Ec<$Y;ln<Sbt(>Jhbd)2wHo^??o)4#n@|LHEl<17Alw7wX##}55F&ZY5k%|%|2l$*5a7SRA&3#Gg?S4>^bHh2gl^1&XzC%WAOsLytmTh)!Pq;?PzhoO<HrnLOP0F`Zim_>VdUeDB_S?hB_UQC$KY}|!n8&1ng&`WAx3LM{u~TRh}u6A;uus0B7r8<K)jy#=@70O?)m8Lle+MHA`X+Je&z8Z4@7Rr6aZnq$3!YujKA=AG91wbQLfLTN9?gk1qf*p#OJpVMCegMuO)I^Hxp}wjtnASThYZ*auLScWEKq+hlfuKVnO2y0Bu1m&NhDmr|wA#A~x&;5~*8QN#;LX%*<12yK4j7YRBZtzBJ>N>tp~abSzypb<VUxf(hXrAW%`sJcAVw?ek5=r#R$E4l0=rRSiV2ZyLHMyI6(Ra~8XW2@z>Sm6<R1v_~8x5QGS)%eFQ`8j7`VDz)d(Dk?3vY8swgjjDG3-6Xd~o(P!qRzod~b{Vm-Op=s5wOPmko|GZs39SZ{heVKA&tsy@WKKFa1@fwLg&c~U(c5e@fe-_{9Y4%HAt(pgl?5TTG)@IkYVDF|^hz${K;t0<7d~98vHx@!>6{lhUZ<4sQ?M3C=Scy9T?f;HsMK&JR?Iy;xXi!(<4l2iry5z;7tv#0kkB%FVl<?}&Il3Sl?=W2_M#8PCns{Kt^wY0=%kPgy#@&4Bz<Yoj8iCx#_wAEEV(o;8LKM2N0LQPX~J^STQt;JoDqV`z;*(?3a;=dL76zXwj|w>={D*A1dbhtj(G=5Y+`2czlf@5$pX{<oEy00e^CkGF#-zweSq#DhhIi^BN{!$@J2*?{j&|l8wdZDJqQB_NIK5bXFZW4hT@W1HG#0VktxofRBZ64c;Xw^0%s98lj4w*6lBmj=rp4Q1Ox7cdvIf%NBJ%^SS9q<!N1Io6R6CzlDdg5IY}5#c7F}36ycIkl|0rwAg)A7^-|t5K-B%o2zj#}v3JHilYyo^(--`P@GxY_w4>UM;>c>oRpGWPkGpUa8t$>~*6`+iJPorx2n8vD<HT;LmJ;EEqFWO&%zR9fV=<Ec@rnDw#hvjjY<sB#ThO*J!0+ts^bAZ%a^e{-(2jQJ)y=m90EV^()KR{gSjQ5*3bH~-M=q0iW9YLLbFf-dhcX^oIki}JhTX|z22ZO<6BQ`qTEr24$bzXgk<UsB->u_yo5WR7j~Z3gcy>ZN84?OAgQz;#J6rz)lqq_G!N75q>gOu8n5x%8SZlF~sBib~uc4AnqBJ`?Tg^`7I;$6czt^y;R8-PJ_Jfd{5gGSQBQibPe_#pXWHLu0#go`%X)^<1p8I3-4ecau(0@?l4$m;tG6RvTVJ~x0#^R)njW@>&Cwa%Ky|RTo`*h9y$Hj`oP-*)y9C#{enG-d1AsQlQ31^QCF^7s9{nVbMKf|Dsc*B>3bOC2P%vHJEDW$ByxN)6~abv$iIdwsrUf4;7Om}^N)8$Rl;73J#sFJ@TK*^k`?=|^dR^35>!BWC&of}|$PuPHjDlIIWFIf9OZ2uuHj_3bwZX%?Boa>`QSqi2>WOYtt<RvuFG6k6iP+XyFD}2+Vj_dM%M-ytmKdkKx_Kns-DHS90!R5HA9KRwhr#Yp6VO8~<EnNW@iM<T0qOS0GsLvO6Qhc_!;0W@d-mP}Jtb%w+<2xwa=sPD{v`YT)Iq<Fsx$|)9`zilJWQ4mmy>JZ1fxK<8{8f1#tJqG%_4V)l=GqRcfA9uC4T(WM7`K}*e<yJ7q##hlbFe>7Lo^6%TC#pxQCAn6mfL}y^hw?{SX|0~jJm#~9jbb+wp$@I#xL5InYkwKy@C4AF;Fl7_6uN%#!zAWU*G`1h*Sea0HTpbiaczr&Q-v8K+q{VoqSs0{WI)T*osOfRPNKmsd5BD)xH>@CN(-kS0IwIq<J&E^J4HAowi6RWtoXykgX0V3&HKB`h)g`P@0d3@!+|+Xip?6XYrVxD%Fevoqxl6c|N=71dw-QAs%SmX(fFsWoF8Nlu9Z~ZzJw#q}x>(>QE_sMp(h?tT<&FFxZ-YU0LLnbyrB<tz0hif-?dKYQrInr6BNYYJ8Erc=0gF<i+nU*GwyQZR8<?LYH38`CFKf#}`F%zmSwWL+@+ZklGP`Qn_$J^H4D{Pa@h@_?+6x8O@Vy&4lGDsN#+o0OI4J8ih|sC_)t4Dml}4vGR9@S)VTSAJ4I(a@j>C)W3#AeAtDim79Kzg5?Fj>mVg?-(^jg!U=?`?}`Uy?Fig#gJ@+yH0Frfp^}l#Xbpm<lupDS87w%dBw2{cvXt3xX4e>Ue<bW*X5+JmN?D2p!;W$eH^JwFs!=xr-(5Ow1U)feWvJ-ot{6cf@=#6isk_|)p#XNnp_>3Q7iE1Zrwvg!r_5U_G+G)r>GVl{xJ{b(+b90EWbwihEP2bU(g>y^hy1gm7nq2*D|8HFF}sIa6K5IJtx^i6=XA>Ks}C)y3mq$|Z_5>pb{PWt$iq79c0YPge#R0<vVJF=aPh?wLyxV?32}XHfS?U``kSijE_VCK*;!BI2kKOf_~Rlojm$fXga834HQ@2n6f+QhyVwclUZJm93>jvXL8yzZ9=j<-3Y=Rt2ocf|Y4=$>v2s`>r9z6LH2fU?i&*FfGL7+33zK#X9S97Vd(sdE(1r%)`3s}`AmwOq%amKWo$(v#Xk=aD6f?unQ<#Y%hsAr43wxJ`;<e;MWZMNqwsBEs|10Aqha%xst%W%rG?uTSmP~N`S`mx6O?XH_|FK5T>yqEgg!E7|&bTGnK+*n_#)Mo*^~7Voe%(Kove#7OvnZ&1JMi_a?p#N*21GPi))XS8=Mk~%DQDe0-|=*GAT2v_#w1ghHWW>H2Fel^Ojq5}7(hMB@$fx^fiAfq3Pt9|&e>{`qWCyg{D)V_|0uG4I^y?N_%(LShY0D$8CGn_0NDB9Q@_WeU0$C4x{;a+F7MMHU9AaNEe>W*GRhs1$1fQmo2|G$9TEP7pnj~2&C<&(a2zbHGZyytKT@Ir3wkc{KGxAqSE)fG=Y8Xy<w1KH7(yo*8%VbgfMtwxigd*fEcqK?ly$eAV~tsRPv`{6tr)VT;%8zc2;1xhxXdo#+4FvOSgu=vBmV&;+>50vvuRXRIlye}iXhA8z^j_`k_D$BN!0pz5NUG&nE3Xxva$e<-`}%JOf%Zj&uWfU{!de`qC%rR+sB&!fm_PGW_61y$0><@)^EM%t1XCtSVRFp^(s(y?6n;~4UTlI`)_})>2BL&JWvwKZia1ML<8ofRz_zm)Wg+bk-qU3wP;;S7QB?FrIgCCVJ09^TBH=e!P{>oGLBt{MIMdPFCMBYcp7y0+Wy;iR!_}3)%`6JJ&1mf7f(pN>2{EQRndsyyF7iqEJ6(T^RwJu3RAMK{?Rf0kw@<4A3DLI>?U4RM}8RVSDVzqT6C=Pqp@@uXRN2)mC2IqM}g<w<qW=y&T+=E<4nxnRudoYg<kSuH^^aZ%uQ$6yLgt6A8Fx$_u8CrqM2rUcMzx!!xe6L|Fy>f#?b8pQL-|?=bCIwU0;IA0hTqrw4+qTuN~m)n+onZ>ZnMhg0zJx`L|>(D`X#bQjm3_Zu5-EX$$r9{STECp|?t{WX^4hcFR7<s`*T_w%+U(SO3xwQ2}RiO;+(oBpn!$Zlan-CLhY62hj<@LRGg}j$^A5p;}ruEpZ6c;dSLGZ-*z19n<6%nhlyoFoB-HMXvun>?4^PQm4&dev@b3c$J;89urkn#nE!BgUk%fD&vfok!Wi4lLfH~W-@0qM%VB7^r0jECVk)AG2h0FuXJclk$)d`^ClT4sE5(n+Kc!Xp|i*%Ov;ridu-0*AZFK*^>YznAAGe5cXlOjKiX7;o|!Bo>jNx5DJ8fAt)M-mN6-Qyn2(SsaM^6ernm-cK-K|W4m?1)`X<MOFrcmA?=hW@Vq~38XOuEMF9A9%4+k}422wMSt;^v7^c#z)^P?{GE}=+NtKV6!uc6fDo-c0u0^2Vbq|$mlx(4_iJoiq)%S#)}-Lj^BE7&NZ+8r;!(g!7c^LNw@H8zNoe&EM^>4b;Dzxt?6^-yg$#Ya3J>{b7RNI(<=V4E~1dDhS9JI8h%lOP{H2@xUI4(sYdjAarW2S?jDS(f??O@Dx8PAiKRR~V}{Ad?jg`!x^?dloG=&)olXl(Ui#XXcd3x{h-)NjFo&5qmu9g)u_lV<1oCEsu|*Tr(LbiQyLTYx^)-8s!%f{D7kBe>_E*yGR9^iZklQ(qz~duQX`}VxN_yoTS|Md(b<?4ep!n%5@(Xb8g%q8LrPlT}EdmFT@1C(IF^^j`Uc_v4S%Qi8d=?w_JlpC1+SdrUvZE6<RQfY(`{Fqqmen7F9$~6Gs*?XkZFGRlO%HID3D%g#3F5sWBxQUEPHK;y8GoV1(o-#}daQ;Z%ZeiXzdK2WyNpzD$2pBY1L%!JhkB+FDMZXe2ruv%2?GPQ<AvF1>4Cy5Id=eeI6YKCX9;qJ<15Tw-tsmPMc98X2s~*B~!ewWrCmV`M&hl)H9hSH(&L6#-({O(gz<qWMAyODpG%4%;<EI7-(GH<BzL8k9ox^^yf1%C@*0o|eoM#O%j2$9KYav7lwbT}*hz8Aw#l$&)dIi0=U}#f>Q*`HTyG*-dj52Kjd-cyTVjtv$Wg5tj6nD4L0R&hzWLi!v_&Y0V;w&I!0gqc{I94c|ZXBY-7PXJxyf?_jds>%>S1MNT|sN6qO?c&}`sPGBtY->OM6Sfq;TmdGkMhnlOW^xZ6(2AU>GUbyHlr4dsLSQI?7Df3V+?;Myq4-!-6D_R(B02z8J(UcMEUW25mtQ;!Vy@<5*9>}SIp7evtBBt5-X)MP;M|qX2U4~UFeQbIokIPl~GWIf#j>ljX>g7ecak!LrEBU;Wk?3+0^erC>>8|57Hi30fG%y`@F8Sl}0CH1-UGwtTz7lM}v=+Dy)^&rPAD~Y0ih0WfdOd8sFNkw=1f7uKvk@r*8liVYik${cj95r$%vegHrUXP2TS26fROq!xJ?OAq5$tj{vilVmMEljh*5pGW8^cFuh6<@uE`8H0IO9TZ9?q+z?Gj#-q|dNXGNe_s4wgl6dCqhKz+6hWQTeML?O*@3-yCbwNhE<MbY;D5l5)(ib;5|pEY9ucL!#Q6JN1G3`xej$ZhAGI4m(>S;#-)BaWX|$l96gj)AqZ2u=xkv%)zai5mud^PT2ShX6|>5pBLW~#B_4TJ7<Rm<2afXq!-HmCS|ddUJ*3zk8ju6G2WokWyv8EP!?lG_+SJ-gOTuVF<}r}eL^SkL;tf6@}CSo6P-tJ%~uP7JkFOHRUm%<fjTwFs<G^Kf?ka5i;QwPMM(&O7%Hg&O7P#l(Vj|8y>1#3D0f)z-&3)oirdUy8ENAx{R;aP6KuVuajU6FyVfv`NP`sKk+P`y6dl4)wnQWu-B1EL^5=<2wh;wbhWS)zyo0oJHpB$OT@=>W0dJcmb*d`KbDvu_*ln+q>gwC_4)d!iP`Y=Z<(eG#t0KxDpm-no9)S-;i1&u*hC`_-tY$#ic*#<%&sFTLOLB52of<v>jNE_^rqR4m8*C6$s1Hz!q+*o7217LZ(J|ybi%#?M)*ioMHe?_F#7+n3Rb-+tr~AwUApJn+{3u(Z#3CpQVzBYl3Sck5(aq*DP7?AH7mq&;wJPh6^G$MeUD&IO+Dw!g1I(XlpA+?EG5V))V@A3@2{52yhf_ZoK^M!v*2}G;o_|L;b}d@ITYMNG`$EHb;?)K+JH<060LsD*Gss2<it4fY*c?m@m#WEw!${tJRehROrE;~<9L8BdRzymJ*t;~|;6oAvGJ~#FBL=pfJ@0kk({Q=q+C67~>wO4`X7l+T<nKOQvw<o&GOj;AnCUvQo$rUr&BMs^)_^BDKuJ=gi!k42S}FIiW2Pl*Wscnmg+7vOik*4eBgwe<uo(Zf+oy*1@0Fhi@!*3s84SKZQ9Y^cDW@Rl(8ItP=s*q&d0;mY&y*K#*f^~>!D$#Y!Ywyw*e!yUk%5_VkUAC#n2|=8KMD=vHvofJmT-pA#>MnD{PBoxBAR1j1xNtQNS29~i*f~Aa5!s}vQQ+hgPj*VJ-z#Fgg{n`37mW+u-WpPb+ik`wqZ^20o>!|0~eVjC|sQ`6w9!ZU>58_0Al22wwfCH+a^Y(9!+p~Bz)|O>1+8qhh5kvsn%dx$Ar-YdP8XoLLuVJsp6sd<!lU0BaIGW9gG-0KZ3N>GY*W}(4c1|agGVnaSzQi>XmAo8+8knxJPA#bwEzV3F73RO^EP)7Gh0tva;~A?7@cB6BS%r>=pzS=1tfUUsn<>&u)ze&l0Uw;svcSvtCW>vFHSUfqgd4Nxz0d2-1J|AcwM!VB|m5w%=g{>uUdcFmbR@nrvDjJtYT778uw(nyO4}o8Hc3m6;<oxBZ`_Awp0*rKg~Tx3Rxhti%ITaPmlmakGFHOoJzTK$Oi-qZ^?pRz2Zb7CLFGe8ySoB3K$15?Pr-Me=xsrS%esuqlm;qc%^;nL{yXFK1W~m$lsBx%%bwwcU$PFkT*U_IVYWNax5Fl`aw=&jY1Pt^wagx=Ia1ot0w3;Lv9fjGXM2gD|E{^I1+T!(?{rf;Bn65Q}VcPs}qKaiaA}wkrNR@NQ!p#SUyK$os*7t;~?3)Ty{z8H=U{@D&8_sL4Uzor5pk8%Kj#A>d<FNCj37eC|~Had4n}2V((I?X1Nj2q0)_P#~woOX1c7#?qQ5{`f_naf~|3zbc6RFx--9d*r0MX)_;*8lcH1nJ&C;Gy)(CUo}xZh*+s#BQuU`C6k-WpecoKUHNSoo)z3QlfK5(N2&gzSd?S&`ZIY<-^nW)H1z!Rfl(}Ncb41NV&S(-*jCIp$XzHFl*V8^4~RmPNgoYKGiU)0k{!kFN;?uOtew?Wk^wPIGH};dE?HR2Rqt_q#cIcj{WC{)AdY*V-pUp_N2x;pl!hPH$Plm-I`>H)^2P6^86Rv__#iLU(CeY;!&$LD83X&QaSlW5YB~Qlgd1QiE%!>RZiK3BQ~22Hwu-&Q3Oub)GqR8%yWKOnM-8z#I<L=2=%$r=uMJ>ycf+{mSe&4s_7WGQX`m$gSIbqzC(>=?{=4wS`hee#BAi)rwYjNjFmRkC*r&=G?4xdGZr&;zk!T%s3Aac{GUFefhkXbAG?h9>^zZ{FrE}Ojs7ylW!1?{?&k166+x_uXDd>sUhAgnfdZD{)Vr3@i=-^<~e^-4fFC)B;-|NS!)HkSqKr~~F`xD%7%H%yhGa((h^+?OPSOLbktR%VbD5sU*SrrtqjNSSVI+By89up*FT~0NI&R`_%ATw<Mw+3-PO!B<^M})OI$mIx%)OvwZ!9MmbGvorgWFgD15Jx+{9&<ms5xd=$EH^bo5`|3?&<sZ2{Y44Cya1^odpP=0;<z3R5lQAMWf&2{*0I`k!~%9CB}h6?=G<g5E?5m!H&{G)*z~P3v{%F*QE}OZp5+*$o*A2YsCR8}upxtjJ2zyFY98h8^*D!iMNlbLkHC(bq|0r6i(5AJ>+6sh`#|+D{ff~_4k+*2?CeOZC_CF^t)mA}W-t!=h$3->s&#2_)kzB1sXzb+(pZGbfO=HdcwxcF70OyVWD@pd3{n@A@sGk6+%?&&&dO*LYa)ySFBDO-iNlYD+9+>`N6uyMwg->eTFz4@u6(Q0OIy3!`uZPJaCC>RIe=4<aTE09-#ufGz}oR789OUjIJ*MysW6ikR<};FbeDFIjgJr)*&dLd<`T$=8#kp+c^n2(uC%P!T;O$0+)RuI`Wr*zfT6&zjZ9uXo>_9OV#XT>*M>(*?e|ej?b9<q<WGiGQD`DTvoRp67=e<FPz);HU@CcYrN3g#8+hKAV6v^BEykO}`l^fO0}4&wzD3Fk(gP)T67jbx!~3QCnzEIgYVrIh)=i!4@RiUEujFsvSjg2v=QV4;pK$JQ_Ke^`o}^5X1#-a<AUVSG#-2+rfR#;qUb9@FGOmF8+Zj7~Y0LA%q~Ua=JWChgjK*ox2W%uuB)cCLM7$o63^<YGa&lWNSYV5WzF_lkGMSahbSYpo9Z#|89BvXW;Mi$!>&Xl(8G%<_iLW~~_^k_pg6pkw)1P3=3!xBUQzbD;b73d1*;Pnc(^*~&Pgc&^-+)0Qy(PymPOoDVCJw%5W3^tm{#$Q_db_T@nV>y~Sv?sRwW-Btf}{xx;T`(d&qi!ehFu|!+b*9MJRXuHu_Tm~-@ij?jX2kjW@xE2p=@jI`W=0#@1tq6te*?&=%|Om#8mBOS@h2_b}_FtV#?2SahubJTFrAE>n6z85K3tSj|^9KHcIQxlMEBkt^EQp^|Q>1G|&Ei_q?RWar=!Q*zG`N6_4fpyG`P!D%m~P%lz(Ug~tJ*9IxA6gs&$}5}cv4U?bL6E!-rciaPU9ajcz;$FhQ@j9Bt~oq$sJ=%_vfMEIlsBybom-A=wu4s4zyy$izF^jw2rt2F>h@>%+P+KAwIszbPO&C*MP<xo>OuPf})kSN8g;@KsBOT&#g`VR+5XQNq@5+Ev^(5PP0hmGP(Y;>TGsI#g@u%E&YTunMvGt<2!1w<j_4*BFfrs0<8fO%L`sT#Gsmfis^Y-s?As6I@M@y$~B26=bG;y^+@SC{+vgjLJnVJ?q0Y~du6n~_^O<j*@z&-tj*YV@eZcgb~CZHlovR2B7j0SyCZ*aYj}ob2bcaNP;S<2hrXo<`JEEV^*=kSDksLIlOrnRjNvlm~Kq4XS|$AZNaof+8aAnx^z_e@PBUB%4VJAWgPhEY3$UF=nAv6SbOt9{H%T>koDK_W=E7L7W8Z)?JajWWmhov}{(c@6dGUE2jYRyJo|#+ZaL8zi4@$b^&#j3R6F8vpfH-O-pM7N3(Fh5%o><1v;H(V5@0wGPSK0;Z{%MAVkZ|m71OM4u4j}^yvhc6IT1eBM|lElT#@;F9De}3sh7~jSoAHKYIhpPCUwn<r+_EE>23r7ZXux<TgC0kF$5Gv?m7D@IOTgp|F-XbWT=V#W*<ujYJNN;U!!KoI%*nurS#XZoz*Jw*dRPTDkIxXt8*|$yZRX_fUxNWBuV(auF)o43sr9Tt>S7R($ET*lxhU(;4Y7#n~kCfhz*!kELU$X+z{+Rg2tUCiA5wCJeB3ha2}0=T~9Vt!TPSeS&EU_lJR%!Grgx#cY4z?&zM9_EPA_Cip)Jd0SxLt(YpPF!nD*p?S#^5_M4b7iMlzW9If_r?=^qTPjF}W0(e7ww+lvH3M{`IEHx%Fu3OKS{^FvmoeMdbLw$!8LMFf;`KLC*!l9j!W3!GZA0@aE#hLvSDW2%_=oHm<!9Hxb}LpJP)J))#m=lP`SK@5J@@poFl?*1NgUEKjh>i)#6wXtk~E%%Vf1MCWIYTz&vZs@O)-+!3vQFYtMHNMNO6PYb#rZNToW3IEiJbgkGD)s<N<x*$Jkg_If?Irwn|#=Fc_Y97{{_7r}2GL+b#o3Tg7&cr6|_-fgoO3>e~Nc3fD?AZnF}M1cYdsoIU0Jl?2VZ$?dGgKiBr^B>V=PXZe3oW~mVqFlhq{gB-0a&>?LD&kNG0oo7728^aypPjL26(MUxA&&7m|TDPu&0pdn0(1842k_Md}=ID|3ZJ9XOdlu~#0Ea5YxNyHqZ%+Sdn>RF{pbdhma^BOl<4Y9z&@f7;7}w=xo`R@~hmx<qdOR|4<2e<Wf#X<uY+Rd@;$aFuQKv*W*QvW@&wcm!a$CCj3?Mu$%*F3Q<2=P^$u6Q4lyL<kA#3*Hya6vD>bga{cDlOE$n)}}3cy?uS?%o`FzUPvVvXo4Hs(^x#PRDV@yv<0#**L+l}sztHIyu>G@G;zRKORErXi8*ueU!JvCjW_@Fzf<`tL+}Bb+fb7P+XQR#9pQHj1kinT$VBOj5Z6&&`CIuX%XMcPpL{aCGLPU@hWr7LHf)S=|r^kh-H4MGw<lBk*gGQ<bex1umH}z2i}@9PE=005(o7E#sc}vN4han1xN>fu3|Sya5$vMT+Ju7e}1yVnb!BYb|4g$K#rNV%FwetXY)+B+^ed^Fcot3`G@2jtI?6nFmCyi833*aoVB7WA`|Y7OEYkq6pZ2-Sk<AQfsJObWrL1-p#o9QLxQWbMwS~DqegW#22P3(~z~Jsu_=&d@dHahT?we+mPgItRKyFKY6Bw>S&^2YsQydNjEe8P|_7&6Jxt%N~Xko3D?AGET<bLbQ7#DEu+~i89vkxZ`7Cx6+-as6d!X%ZOxN+lrY8Z5Djgd;*}>w0$-(wpvXpT`=ag?34X?exln09lxxE7Easph-q_(TsLhEy?x?x%+F(%cUv)2Tn%Ac^f#|oq(;*Vme8g{qF#pVAN)3YlAC@J@=n_wyGk&UJP0&lEhq@~>ud<Wu(Dlj;Cj*TTRp_~I0)}0UjLHMv2L*Q|^l)H81wpDB-AT&0MT^$IVnzdk9#;>h<_Uxray;*?{x~TytJF7ECEYebUeSehE9yLZx{&7cas*c_;Wy@GY`dzfo5br79|a$$pZFEs7i#Ye=HSx>>9^1z)vrO9HOXXzIPVWDA1#Coh|<B(PO%uuA}_UUomm`i_1W@85ZMHh8kUa4R)?(<kc3bq2ToB2CiZC00To6Xs`)KnB5)_Y4*^9PQO5uFDwwT_yKx>K%|EDUR>RP0k$QG;Aw+td=9z1=vt$Z&cB9&emk2|xN>T}=X-$_viQn-Bq-m#jYN%+Q(;`Hqhp;{`dje}&UFwMlje6qL(J`x$|5mU<oFbwN$*sXR&5C!8@D!0YrgSyVA|f#3RZrHDhVPh7rUmfTT`wN@WBRQDg(Y@VBC^F6)9IIf5eeZMkctMzTXhaN<a&(EU6eSEP?Ws>b!dVmDS=|4pVbZwI{RS=lljiM`Jzftng6&5O*5HeB(}j#*GU*+<GwI>HRf9jDH)z9b6Xe%wkjH5UWKyaMdP_A1kBo*xNjbhQ<gMca~5Bb1sN><k<Jq4;4x!|pim$H9G97RBvssEk8=buV_$F+kvifE@z;K~WRZ&xlSXjT91YZ1<O|oavKh7PnAI?l<I=|r5251+SC|BHs1G0njsqy^tIYa$TBXtLnMJ=K^C7^_t>C8iy1IPaKu+elZ!D=5e5PK)CMU!I`yuV#Bk{KB@Y6S!gOB8!cTTR~ZPj|^$%r@6S1GHEVwq^y-fF6*n|U6XFHt1dfL|Pt0HAXu6@dqPf^6Z&z^MUCw}(+YDK#0iTMUxpKsYKl4)6j?I3>*c3w=JYW|aXO9D~Zhrt<0+lnA*dUjaLoIR@u}-^tZ(GN=Kw5yj+V)79XQ_93h6p_03I#BZXsU|2CskL4=>cgGeTd`wtqj1B~ZIYIT^Nzf0`WP4p1a*ZAdJ=9F>)cvNoPrVrC<N*V0acjVtH1M>V%kQA)1x0o)sS1d%DkqCMP8)iZE9!s1ccM;~D&54B03fULjB^<*dU@Z5{I7DgAk}{tkzgCA)e%_uU*cj7piLc}I)%i#X$A=vQ`>0A%zxH7Xd$ZBI%QMJAA!Do>4tHB{4v5&895RIGS{cJ*~5vnV5?Q6Ws1vL7sTosb>q<{PoCGw&`UzR8eQD8Ak@*#f1fYHp|@~{7IsIa)u8S^-dSo=D)jzjy2fy*SAgPecJ}*?6E4VtZaQC%m5tgWjHOLl%>p^o2<zxT4cX!-PB8B?;HX?Ohun-!K=C(K4TKoSw**)n@1+GGSxbuC=6?O@2a-`b39g0RN`Ry?YGH`c<e%ML-<v*KaIUi#-n=1*G?umtJ%~7R^HU#aD%L<`7f7klzM0jvHxCaz0=rU=@qJ7kh8rlg*RzVzp8FjZG!foej2)uydUc&C$B6;WoJfqq@B-{7Y-Ci45pr~n35@0!?IN1Om%}3*7aML0IbHp8v8SDS&~XE%QX&(kFir9n=Xt&CLK{YS;=f7|rj1Cl!-w$C6rd$Rx1gs0yDJ?}oQIAcxjLj-7#Acg1!Ce^gfd!eHk~3#ig8iAw<V<=kfTTCIZ+K#_Z1sBVzfkgb#by4DKZ%#CPa(@HO9&&ENKbd`v`fd7Zn(}p#W(c9Jvs&MTME1PiN76(=nj8lcuOwz~{7Tuz~Aya8el>79Y5S9LjAu%?_Td(m6CoMv~u_Q1=uhmxWq52hA#*ILq$USYshU#~UJkVzNpd-|ZNiQTCyBj9w%u?K%TiHkpyCg)(at@VTPvaiv>GDTL)U>DT}Of>OW4Ri%M%>BR@6Gys%>tepL(B6#6ERids}!@q8|_W<mw@VQ{LxqAr1^Dz<3C<6$|dRXfSZRfC3knR|P88#gWo@0b_jCuHggsVmnV>Y2!0Y+f_*T@8p_};3?(UiOBzZ#@cMV=Y3YtV2V6Kl5o%V|AQ?WI^d>SH)s9T9I(dfR7oX?%nqqa-6K$7jB2*p0A1?GgBC#i}Fs(K-2ClZO|nuQGM%QRPB5pGEzi#JwcFkZq({Ba5{mm?vySWWg2S3_l=hB*R#{p>uV9(MPSQmJ4a4K~i!KH2=vYR`e>77{R2Q6lNZ564tcEP8&{!o3#l#`nCr#AkX7?b0RG^T2N@UKD|C!cbG$O0_U-Ee22=9(Gn8y?a}kw!Urd=1hHKlV&KqGjC*Vd!}ocwlzP-B<nB1GDO5{WG?#u~ZYDuM^VR;%AmEf%APw=qV30uZt}<}YP;Z|^kP_255%#;pwG9zMzvp-=<^Kl$ct1l}bTzH^4KKc57b~8}R%aLmFC<5va9t0!2Tj0X=3Xh~BF9>yKBAT7c_59T=~4*a`@@>t$+J1&iNtj8?ny)rydXcAm?A>!QGtywF86Iii%fylu(y_pMHR3fdxF3M=EnY_S6;Us9Kh+e#uu*arYupDoqpmES>SgE=0zKrMg$|n*|Hu-^LFaXHcoVwsn;rkd*D(l9x$3Q-fn&YDB$hRp<rVi9CMu)be3{mHlBGiJv-+MoQ$$t#Q?E6Ui*@ZUm(uz-`2oEhZNBYUR)YBU}rCPfv^A<!<XR@SN8x@!a1>U1-u2v@SKw4T3}VElZmQCaB@qw>%j%ckCTI8+PZ@zw?c+V7K@No#z=v7N^`MciG%pysc=*IfL#r?(XJCOXVdu_PzdWp99e6#?At)TJY88G^--;QYQTpt{NPg#&$Ea;vH}`}L`SH|ey5x)J@&SCk)kWIOFenCS*-q{P>7X<%11gM?5ThIz~V8XAFwr!g_*|v?C<*gcU~1{4|c&w9GpP};Lb{8oZfs0Qh5$@YHZ0HQl2v9ZVkN^?KI5|2qodUB77MMp#sHU^QIa$DiYEa6g|tQ<!b?h_NPwf#Nj%|1+4$WkJfRjO2XW(NGj2~0SzG_1aVBJGF8_ejP7GxK0Il5N()gzVv&WweB=ZEbA9hYl{7KrCnS@ODYCv`%BDhPv{jeDNJ(pM!ETnisc(=2fNOgQwK|gp@FoXXCiCGh0459UfE{kt?QZW@PMBR&Aw<@%d9d4s!G;#4$cn^Ul2Qd*;IWA!DQXr7-T}KwyrJ$ODtDAoDB2tLCs7X`liOO*EcDmJsJ<k3bI*7>Gpf}fKc3Rk^+MPKH1;%^U>8L*59P-2Gkhl64HHeIi;N7t;0P*VkXG!tb^-@IHL*!8rF;nAu*Z1nNjGC*M{eodUW5L`FjN^>k=V_XzD;T+8UNMH9V+n68#I1554~HL`_eK`c4LmPOd1(hR@hb+Nrq{I`l}4NgWgK=F!bXnsT`p!vn1iI7>C$4|IdrADCo%>jT=V(wBhj4Vc)@MW3^^U#}9sdqJtRl`&S?+<I?lWoH8I3!27w%lu2JR0HQ3*7Jyj`3Qcb3iO*V%h}qW_EN(4ViYrOFwjsxvC0J0PXX9ZUx86vrszx-$x{@Qm9<NchAgWd)>}odJopdGX|HFZqg+-xr3Q~NiDJ2`CC0b3-d@#ygQzMM3>ACgu@bA)!z61?<FkK?IXBxaSG7^^}HTzbj%w&GW$TFtkNW?o)d9UN=180H-qcGq$x&SNwPAKXwnb_fe2G)<Mx#&<>NDR8pW3SM3A@$XFuYX7f%Si(E5XyZCd28)?g&&8m{sl&8|2PGGx$Bp@G;L^l$=K0e7>M_^aeIIX_Bg^mU~BWz6hJ7IiTT$q>@Dhgqn4%|JYuK8``^3E_;3o@1w>qZy&q;6979Vp1RN+eR}dzD;A3vCPF&w$1{W~MV;|9_<W$FaYyb=%C^zrM`G=sx9gPXutS!4WQZTyvia9akmzWjALO+6E%(o1{K`qm~xt5PQh!u*xWT_#_y%YE0M6;RG6j}pEHonD)SK$sBzR4H#&%{|mfG&ul5gpNg1U#84)pj44gAjZ(xx<O&OxYm`xkq3%I#BNi7ISux>AqKp4&}v?05U~CR;;}@Nf2LS49NPF52#Wc_|vz@AWar{4PLYwnl)Xi3WUx`lQ82RaXdS6g*s53?akmUJ`L(`?X$a$Y$c`D7sa*o)Lyc9`zb6uxcq%T?gL~j!=yQ^Os~(BP2EYQbRF8hBYX(NeofcshFdS8XaOeEu}hG(v|cT-8R~1Ho>;#>bVJmwM~g$qwh|T7Dp$L0tPL0N%jasNsovpy4Y;M46HxA(#3wq_xT=4LagL64HC$I1itgH|JIx0qZ<OQM0tR`tG-X1zfpHO6mPl^Gm}XUk;%Nfskao%E?FniY%6bk_k$N_R)<hwO`wc_%+-bi{g}HbuM^GfIE5`%pIxd<yc;ixrno<ajp-)lyzm9qpaE9#}l(A{^6r@-bvP-vvDvHq~ftHjyvLY4LMnn}^Di`r_v@7%~S#{xL%WQ=M4whF^xK-($c1}9d>Mg6!Dq%x=;QN%L=~iD`*%AF8PSouN6b+YPWU%WTe;ZM%9th-_C1Sy(On5)q%UhCNYoQFJjlXAc!tcq-Hgq;7S=Q#xQla9F*u-$7zr2YBlmPS93@_ObA`}#eodAC>(3oOBJk|Rq?%iz`o=3Gn?9Ne;{I=AE#cjZ$jn<HtnO`J=CV;lUEX6V++3Bz+dw5SFHfe;#>IoLK5)tB{;=ZZq?on$8%=#F8p40J?%czE*H<AR=HgUPYbZb_m@l@-;P|C%z#2^PcZPD2MNkk-Io_{z6T?Og1L+UZA2a}x4AaxNHcFF#_DQ8^@w#inCRuHmu^#mAl5Xull^v{v9dr3-g1hH@pP@y(bql1Q&<LLx=F|NwEPO}|KTg`J|pk5ay*+MEr+KjiffnL){!Weul@Hx?st2}a6^3bf#K(Lg>;+yo$2?zUw1rcD!mZxn%*f`0=DLvRD9}v+rokcKXB}@siODQ5U9nK*CopJ^{qO~l2bgLIIt*>dybxXyJq0gCaw-QhwwULus_$YZ@vk}soyKH@WrDM8Zb2-na%`+o9j}9D%H_uwg8dxbL)y{b@D)x9%pDSI}&qwugYm9EXH-rFUdmXub&q{geb<Sy7d+#A1hbqxdwKNPj$XcGbTV!MpNw+ojaw`diaLzJ~T39UkdQJz7_?q0VRKXoRuC1%Uqsxk`3K|My%Rg!ZU52I?fVAqM14N{iEvD;oLz0~}4Q>x5(?UnJvs^VKqoI|wX|IxB%@Blfy#ny`R<DL#AX@lRftEudd&ZM@TR1`hp-WdhTOPf;5mZ-<%aK4T5$TE)TYwx+&zC3j_4$Er|Jlvm19><;haUNBT0hNhaQZJv@lujNT)d1vnoGK*>ncXyp~(f(@E+9Lbg_-UNQ_DnXJ%q@QQ5vV7RUa*#vL9a9#&q9TZqAFJK&Q?@J}sOxJ@_qM#3tm%i3&51#$Sx%=ks9v_UmdpS|f7F~3bJ;rm(aU{{e6;dG<@of3J5i91SPIx#+{J+oabzKD;d_di|2z-mMw*Dp@8GnOT5l-TiIIAwrLM!y%qII?-f2uTsfq)7~Qdro3Dij+MjU4EqWaqiyu^zb3FuJ-)9f?(g_kVIs)B``Im+;Z!^BVk%pFZk#qWn>GVCApwxiS#^9y8S)CQa<8KkH4D6dm`Qhiz^MB#<4Y7=kbjdVhR-rJk6yGuZ=5ojsTtB2yYE!T@$iR0AY!M!T?O+{ey+VsC1Yfm%!0_B=`3_!>^3ORB@uyNep;$k<t)gi4uQz94I*S1cCVi-^|=ug!*b&z}ONWsz4bY=R<Z=3Q-%Uno#!s%B6?gTC{p*osj$@<c$*r2{fo$D+wadn~I~cWv$vycm{eCKpo;@mROH;V$Z9{fQ%89SmSx2=gBRw?}#ftw55^YWpJNF%5J%NQ7GK}JKmnxz%RdCfnV>WXT5_8qZ70Nl-T2ca0|m!R>-nvbNQ+JckM1Dks_#&C^gzk@E8R+(i3VW1l~Vla7{pGIBX9%rdv0kOrSur_pnFOu_-xtm{!UUKQYsZZ3#-g<$)3{qQmHMZ6Q&Fbb~0;#{mneU`X<IGg7H~635j+h?;P4^s`!l(nM9KK(H74_H!tM<NYp0(G2(;Tp<8qjbX2r%?_~721YeA<694-#Ab<CUE;IvsLhMZYx0eC#fF5WU~Ho7UMQ55^5ZEv;k9SZdp*PK{tqqef4(k3i_^(vzK?v5tT2f&43oY~IDE2`7Gx~AnY3se>ABQV!LibPN*tti<H|z5O}>B-HC%|gCrgaR)@C|YkJn8UNh!}}iJ6$$4D=7x$ibhd>&-mKsCv>uGe+~|$<uGCTpmy2j(#A>W|+20+_dX!LXb;+uZt&0{gOn7)@c_9KmZQ&rh&jG-ZaHQ7azOJF5TW4eqVHg%QIt-A3wC=R|N`){gB4)?;-+Bs2NQ}AoSq~uXAaGB%{mmC>vg16!Q3$J6qfuK16RE^M2Hd_4S0gbr2Uekwq~)W{e>M@OIh}?#)OF)6py}I=jswCoc%x#*Bta6C2laI)@@@U|UtuR|+8rjOT`WhAsae3C1Xo+(51>sn0$x%tK+tJFD*8bPXa$OQ?osH?+IqL2@9)tg%6F_hi<`q}0kaP&Q%!^&t>ZMANk)9NemgL|lfIAXiAMcW>l(6*~6pC=JPwWF2KA>n|1CVAYB@Rcep9<rw>^h+t3xta#9G`xA+07efD<lx6Z_XrczvlVN<beu-2Ct$dp|z%!v<1>Y%yHZdp`(<jY`=;cYXHMO$vsX0-2#E61Y#LyuVK~oCQGiPA%?c||xWZg6VdKZ8elMs}ZlGodh%?^fAUG<so|L28WP9}rH`(6|42gL#&I)@T<Heev|!$$|?qUf6`k>0KJFACkU-b~2|TE7#RNb;k<ukyeTzH3`T5Dx0I_-gL0)Xyo5q_IAVWa7x-<{N)XN3$<IB-U|{4}BdP*4n{c30!Fq01Cqp{YwhI$SZPwyjx;$2%U(RuGZPa)isnU1Mt!;Buw4o6L#*#NGm0>YBy4MuA7mvroCEwfA(e{rE$aE+Cc~6QPkmBTqs!NsXe8k_<chyI1U1KU=N+<>Cn_bY+PZAL*mH%fGwk(1{N2m%za~@QBOoh4>{|0Lu4)<j&j28I;iwQm2qj}WrwKCv9)I4a@y<RR|!8?kayL-8$!BODHw#V<5l>frCWotf|DK5C=c()SCljLoCwY^y7h2et`gRh?|}Gq66K`whLJ8n6C6zMKn0j!7FKD}cvGQ#3(@TLm`RcA!a;6+H`>flZ`Q>hoIx3@XjHvfI?HqnESpfde-=?%i+$&!y|E;wRN!%CoKoQGhy}CSZi$oiSU#cv6DG$6bVE0%1u_Mg0|hWhNJ05<52SM3v7>K)5p3lVM?T=Cw+eb8bhFvA2Hch&e|Wjb6%ubeYCTY)c3qdfRD=d~N@iX=?WWUQpreaeDtFQsP%04e!S1QmB1`3qZ=R)+$U3dvu+&ox6g^ie29Exm%#m0+U#VIW%U>JJcgB)(ks0DMjL7L2ygd!Bd^xj#Yw`TZHNeHZbs_$!ShS~3ud*--ql}t?{OhDHqn02tNpCK+$+-nT);^Ephp=HO+bWL=#MP2)%N<PMB|4E7wqxaxI2}hOw6!@*?~=n0T8R}X*h=u%l(c?Nt-V4N?+Le*^EzjqGthjrR(J_jb?hhZS?$ostsQ&uRK^BU_V#xBzlj3{A^92O731E?`Pw1Mw&JeWrYah&xMVWIjzK?nP&n-2K?3+C{ZQW8+!G%{LD*sKq-^0la&%`8D~Ts7TSwVhx2z2#FVH%EQM;Kp2#IlM@q=bPHE8ziD}0M%ixx!BE{@XWXPq|>Jj+9!tQjp`;ZJWxC;f2ZO*QL8g68iDs3Q|JQ*dSJR|5Va1sSAEu6OAevut3gM|lEzd6O~}uOd=Kv3N>6hQa_7qM8t3-YA1*kqu3tM64jO3l-6!XG?5y&iJvuV}$@sh08BhEADnz?JZpj5X|#Eo?<E%b-^^wlvmcVV1N8#>Sux;$fd%QQ8C2iOXJroNE3Z1v}W7hr?P>!qc~z_8HNoNUsH7g9Jkn(Fcr-~v=y_}(;~H;m|>?+fD*uBAuR>oZ>}sdJiw>mEv3dfDkU4wIs}FKhqUw!>sJaUriohHCiVZnn0|_4s$z;WbL@SvA0tsoZPb-a)anX&ldhbMcZk^x8Z`qvnl2O!D+*kaTrkZ*rvED%K1-*cp0hR=PSG{a$>}s9N8l$VpMwiWC$ApNi5;T#Q-*Y;U3q%6elPUrH=}r~{XjDN<>TU}<`}o93og^lH+rnn(8i7H9nQEGnOj^*&6%Mkt{-iUxW;90UU2P-f$IVVT-AyQ{vXR~tJ%r`tD5onz&(CoT1N!XYA$)C^H3Vu^S{sOvId|)FN0;v#_lB-K+|nT2~Mt8NISLZt{t2Z6ck~Ysn2i~jrWLxoF%fdUru;w`A34?7Ul3mM3EFMk27KbMk!B$7y*0xpvlLgmly^__`AzrkY35p$iGQv(TPsM3gm14K&`rH%`s3sFx&{rXB$M%@Z?4W)#hNVI08_q`rp#hpIw#W2GR9<{&z|)T#wHh|En5P5MV<=v~h?(8D|5f5P?(G{j*BDlUNjd%K&fd^FAxc>n=PPI1@|rK=;IL{+}LGI;Sxch*Mv^|6x(|0h9tmto>6pkF%Tq{^)O<xHzg~%$hK4+~8hWg3IT84D#o0+HDnp3xu`R<*?iRcY_FQp3rw1@bD6mFO*(_<R@=AWYW50uZfdOv;QJN1V-IaUB8^>OYyfi>F2+tB$h|Ipw+lTZwqX;O1Ie=no~_dYg5OMOreLjZ;qA&#+U*`H;uAq6+QRbp?EBmm<t0vsc9pHGgs%C-|-voq|hOuZ(9*#BoodLQ)07H83D*w8fDTp@`9044LV#?YjcTqD<Fk-O=t+X?9|*Q7YXgBCck7wv5w7~XX5g@TKh>b_*eV*E-jp$-J2)Jr;w=RuzIjYl}sU)mznq?oXH=3lrDZD(D4|Z4jye70G!|r_(>d{8H#xK2QXqV`6+nR^LDRs$(<&Lut52a3800QCkxX@PO^0zu`0fhvN%SyCU5Z!j7%&+F<{O`dykxm6?(i1%yfc|RpzBq{@ccOBVLo6d<W9_(Oa}^$Vt;W>Eq2aX?k7AMRjmBX`o0>J9@%jLVPwz8XHehUa=?8c9df?b^xsa!eA2^jXb*K1sagDic!ghy52bUZ>)7nk$Mw!`VpTKk)7sPq;wQfx}+!TG0H9u-P$uxU2LO;*Mp00Wh>WURzxu5(D+7a19_kA<scD{ScI2#sNY00VB`d(x{HHZqc?J#P}CsveG|4rCd6;c0548ZFv_GJue!ULi;XR~V7@}^D68ivk4?f}^QpCtc$6S<^6=6af`A9_P~Xj#nvX8tSH-Zkh}RrM*90f%ni4m0ij+Tz-wb=C-+6WKOL$z8rw)(FXKg1obDkki42^^9x9{dx43X28Bo4zE2@r@3IAU{kl*8Nq;gm}DEs}S&1C(5R!<HIBVRGn(5>xH>!jN@8@#0`gK;dcV)wR${&89>@tNpS|=p!k>U1-QLHE9-wJjKb|un#%%pF%FhkZ9^2fZ~y5@XLFRA!ph5B39e=6R!wDeO2Xje!dX0lB_0ZUeIb6Q6?v<5-g&M^02j#LCTid^>PWz;iC~(bA?~Uo@7~|7)j94iL`qzM|IT*LokZN%o%`ejbE<4mf1e8UvM5+Y(q6`+*C$jdAgSO5&dNE`-Th{X0Jp^5yZ;&aiZQs*kvjvb(LQ71!i|SM|Q5N)3A8Uho9zgCG0MzKd>0J9U<t=t)P#!{fogqc4vK90g=2h<8L8)d~Y`K*t{rS|3DCWvfSa+h@x;w?5uTKAd~db6ew+Z${j;;-#bs?X4?Wun0#ZX+simKqXl1{l|RBAJUCelB#==B_7tludoMk4w4XJne=MU`qGeX5-Duo!x#x2i_7%X!8x++7w8C+1_qq5cek)uuOkx#hzd*~8EyYEP*8SRRwA3`_*6<bp;Y51{kpVnHRvTao;JZg$-(1sbJZ;^ht_ge#;PUU%;ANH{ojhEz7xE#N?b*q)w<thJYGDq`%&{PkQSU051{Ne{O7!0KxTAuGmFPGG(M6fPitnv=g(ld`a~5%;g%CPY{a4bp1!@Lhiq~KZnO($((_lzEO%TD5)y4PSVe&vXjTP<sd;mIt%-u#1f%npas&VJ-lCyr4`AD2=*HQTAfTrRua3buu+Auk9pqp$K?m}8CJ~K<4;!~K;dEl6QM+>NL(A~xCEYt2Ux;<RKx80{LF}k{WZO0X7yXi$WwT!_y1UK3QPCX&_j5*y=YcZrUfB=#@aFrKHCLtm|gunn%X6xHVm-he4c!Bf{%_j%QnlX+y*<zGwBZ--@PlwYCZ=M#iQWT9*MT4)*X#~84_Mh_5({ykei<(hsv63l!S(-fU*sQ4$7l^#xGST_9lLu2f(e3S?qcfI)y+Ih*R6s{VgysA?Bs0B1d=Wiz*7{|)afZJ=V9tr{g+jp(kV8foj$ag+Ia3VqOlY20NfX}#GI*?w+-elauwGLA8NJm5!{D(u0;*>Mv`pLcR*h}uMJKF+NKi)$;qAuiBgWtQLg@WAh7eaWgay4kkMXze0T#6tL>}{2FgG-bAxwSWI|dXc_MXjiY}gxS3Wq>0Z%XrPWBS4pG_NTx4S_7o>H|GOjTk*V(pkEg5J-ofHbqjs?2WMWaXi7eaX~TwV_|S<>^NfP;<B&O1b&m>wl?-+<5FtYmV$H1C<P2#3IevQf*+OLLOHz&4;4YDZ~(=Gg6LF`TeO21MW1-Bno;mw2zQUzta8VP2kYlt@pWi5gDjI^n33zK6$tI^TtVXA4v^#WPHsmJsafKgapx<GfA!uN15hyiUq+i4guf2MV6_uMzdvQxtQJ7QG?KKFOqGd_)}!iY7$U6XE;#3cip*7qoE-{6#nX@mrgD<dHIaneAtxO|lwq#&jtex?$ohyQwZeJ998hQ!PEY&dwdqXjx3Eb?)r@cJYOl$j@LlSX(}#x~fkjWAP*h6-G-u_DCnyv|qww1_p>P*@zv*eBnJuIIvB8#9;zE(JJ$kPFa!x~poZD(d7HE7HUf1XK%V_}$0`LrnCq$oM2eMqG13_JWZF=ZkCc^Uj$!;sBO8_-&y9+^r<Mo0h*r=P*lg#zo8Sy<yD^EV>YLL$@pVL4@N3cU7`NC^l8F%nPZu}z|BA4QiCJpxnvjD|nSHX`>^tp!RPP?`d4CJQ{^92L-I4<^Y!e{Le2f?EC`u$USM<2PfO#0{x2$vSZ6Gf!fI_0QV4#}r$ZM%e0ELr=u4W&Tlh^aCNFH=J6aPUV;5FO&wa%Ccg8+B>$idN$Oh#ost$8_~syH&JYO+tc{GMTREPskU+%EgdeXcu__8&y7=U@#o1I4G1Cxs7X`|H8DyCf>v?;e>gkq!OFWX<*?(e0kdK+qDF^KG)-(!Y;c^vtX;>wOndJhO>3(Bm>g|G<^C#`~rm;R%4FTvm=y2I(IKo;b)%tysH&%ohwmJoIF|eCVChTqy4WJI0bBMEGCWWhHD-Ca%KpdBlOEly4=DkxF==x9AK4O;3*DuvSeHlI|;H*T{NgU__Qh=6HJ-d8gPjdkK?ZJI0lp9ELUTgT_^yqkq;Sn9(6?5+X%=)#uDxt8g~jn{AssIn=7}D$9CEE1@HY(9wz^*>|JPMM+O{JibTQMm!a~@Y(05Y2m{L<=9HmY>Eb+9C!++dey}qENwoq4Z-8&Y2>r!ykFfJOAO&#2&|VN$`f1=n*%xjNB@Q7pv6!)r6f;sah)p+S&JAx6LnLWGLf!boMoM>ca}_jG86rOPU%v5*1RI2i2s!f4LXe9`c5a7KS*$rioG}-n)-!Gp1YKWN3e8ve0i+~g^kYS_;<mAgWJ0vSXFOd};9C++*JhN!C=Gvxd0fY?-|5Z}QbPtmlALnaSn)%4=-{3gmmxdd@)=M$-&Y(26FWE*^=gXdiM<YV58{u92&z$GOnPFe+8NePIVcM%I==fvuHj)?R%p?gUQ#-_)yiL#!2{`yDZwkA(2$<_|Cd0PpIMOE2?E`ROetJLT>h5*OsM1{#BN(;&qku`S%TaXjd)k<tm`k5R+Rk_G<pj23$$uTms~K9ptOtX6r^E!cMzZz8J1^t(t-2q!9ofrT?Tq7;WhYCl~PlF<s#09BWFzD48@H2b%2UOF_IcEXp$}`QDY2}VFa?-#X?|#yo;ydm!}7U@sAot&dwXjz0;xeXye@I2EaVibYV!8c#%|8y3$*in75(j;{q92GiEZT{I+(KGb=`)k{7T>;yOvMJ-%b=0(?730yd;}{JJzTg$ve}G7a`uLj~IU<(NnDLqf}=#nt=UO?Ut5!G*3(ZZ9D7Y6|sw+>-m>Uc9q_FnUB5(=bATt%R}<IGyV^1JfmBeVHlZx_7mJ8{gg#%`}|L!{&p!*Dq@YjsbxWz`GJOFv>B`@(e&l@s16}d|IBJHIaG2yG-sty~d2kk?$u0OPCh08A=d@wPSEnWh8<ZJny_A;z@IBNTQxO9}g#DUa0(8Ev-zW{pxZaJl0)tB3~$Y)}S|b`Tdz<%|*l-FO6;-sSd@l1m{h24hGCxHf~t5r+j_v#3lXMRuYZRfBh{^ve|)cIey-?M%oT_4RPdvupIg1;8@zOz4utL)yQZ-F94+X&>+dQsNKYXcju<0YiL4Dyk4Ibz|OZCyQ3gkS;hJWSL+U_HAS&De$BNvin>%&g@oU8%PF-D%O-}T%RM2yGuyUs0K~}{{?`_O5(o(4rJZEDMI!|igq+(DB(LMOWS1k!RMMs7vYMjlp9%v_C5L_fnFuTad9cP32Cs=KZ$zj2aieAny|`1iQ`;W3nXZLciRms%LzWMP5tR6ITeuEC8BnU$<Ukwj&v+q<z!WPQ-fV?DTsl|S<uFQnL=zP%&R}Xfqp0Pkl4xv3&f#7=SeElIyn}^GB>uswn?cgVfABxq@X_ya;{Od>jM)kVPVTC9ciEX%pGRed9p6Pi1<V6m!tK6}0|*rn_O)CKOA^-vNhz@KEK`igstA2Ha$HP!3AY8L3M1n7)nrF~Z>tziSbcJqvXmnhBNkT%ZC_ECfGgl50Hpffm>oLSp*Vf7iuEqmF6lf#T4|FqhsIJAA%XKzI*_4p&2t(a5%PG)g^>#qs^DO!J^xQQ2n!O>;AV8<z-GP@(`ou|`x=_5{5`HMMh4O$V}9nZMf8PGeKI@QUk4T4HSsZlu1FgoL8TQ;@i{*8<rjvXOe~xH=J0GOYWx;QfxO~<)S`~_jU-v*_k54o6vZN<h@@A*7tHfuo&ykf27iG@?XGQ;{EgJrM|%WoK3sjA|Lay2Wv1IZL&pG~=Z4HI&sA-xUn!&{e{6MSwA!kL?{KU3G2kpK1Mqg|ken3tG;Rwm8+<GZ+4GqObI2?T5>a;agNI8k)llZSz)AR@`8_NWkzJj%+zLhs4ny9XU+vgAcZe-2WD2KnN6hogo%D}8ACkYy8ltw(G}sA%jhwZtV-~>+d5yr!?hVe?w6nJH|4#ezC7DeSVyw1zh^<moRe8i{RxI|2mZ;U)S}l`omD=J|gh<~iT8Q?Rt;d<6XyeKkce1vr2lt;)gwWovNP~n}8VEhZD3K0jhx*oOpRdU#ml-~WWxND0qn9)2^pdv<o52P=iVXBn1<we-Xex2vHc3i$a~cUG`iQ;t4Bz)yoBG5oF}`)k9xCw|&cEOfqjfQ~Q-jx+<_vIzf(|N!S=3w~PkEcCCuK)LglSXmZ5J)c0%Oy@0LnG_Pdk*-9@`R!vm>ke$k+t7k$LBI1(thi7!~&K0-PAQ6RT>14R2qnoCq@*#fF=~yY<N02<#E0$fpifQUaG75eB&t9z-s`hHF#3G{+#0`SHZb_uWY#BNP(rbaa9zUM89~{XdF-yJx9wv3YmNu|YxdEooj_P8T!y(l(jCX(IIGUEv9!*;FYs643<fz3Tj>fK~kkX1Gse<~3><6{ol+v<|W@e@S^#PM%Bzb9y>0zRc=9YBf5qzskH6#h2~b(n!Ewhu*IoI^AQI^Sc(iKSn-PNY%di*Hd+0)^a*8lPhB9@s<02XswBgp{mr|9mPO6ze?b>5n|gZiO~TB+SehqBs0r881UiJ=N=J2^><DcqbF`h(20^5E0xSwu+4@KB_*l%`v;FyyO$CQCKB5t)oDSfR^)Vg2b9ggle-zXHOd<bdzejzesvar_5L%>XTWKOWEd;`OW@l@XT-5%NaT7u=}1V}6u$C_4hyce<;M_?C~)!+R!x+E2DsyNE277Y6|$(wX6y@GZtlm1+-4ZT1|h4Y+@v5)&bV_9&=Ra%B=%mi%!hNaEk~IsjoIpb!s3KB@8tj+FEvM6Oz(O!=iu$rXw4vGfktGR!#}tntuEA!kGh&$uQb^NPXmU~>1aSWw70<i;u&WmH&sR6Cgn`i$-Pm^@srM{aMIh>CQ-8lHSXN-m}h+Y2!)$en}|NLGj#TSLxmL5>p`IC0hy+2DBjjVvEZE7S}6(+ng_Y=w{b^}bQ3K!q(!@|3&K!G>uj<g>{yc*V&X<A*bYIQsA4uoRQKncpXnx}=h3u2;tPt+Y||l%h@@6b9VZ6&B!NygP^YyM_N7f-{UWnlwjvHeS3r$`C!s+fSvdZTqft;?R&NXWsjTBq1cqSorb^q}(Ty6S`OzO}HmN*)PoNa^w)h06N2f6^CqbLu6tTT>Y=W-CG1NFfQJIkdeCZU1rRuXxZM2+rmy^1}B$RVMKYzt(DvcoTlvn4aj33X5?<9!V2S~Dyp35gtDsdzn-j(b7>=(~88`!|~iqC=%-a~~GE0P4_hS$R<%&p^gCtd09x_@$~bwM{1#)9XK0qXBQ*S}jR(wH=?niL-6HA0#ezA+nHNXEo^^f)MYVVcbEY6!LTbN_YFqqJkrG5KeV^*9kl85d>Ncs%q^!PbWW-7um9_(9H})ewN$h$LoH^w0ck)FY@^4aAiC5CdcQ{iJG4={l=`n|1vH6^@cUqh-8^58K74SRb;E)%!sk$MBv4hJ+0_STI`3n#|NtV5<-L4rVro*<00-0QEw>84%2T@?A)6>tyEN2>!wUlxY1P%&g5qi#H#D+OmsLa!lialY1{pb3_q?od1Nf!Nnrd$Zy3|5B{`zX0kf0u6J<E@dc{~Z7vDGWv#ix)~kZV6`^NK=LcX?jh>4bjsS~OfW37Cq(p}zAXZf??v4EofEB^#bm-^kD*VV5^SsI?Ib^mueh93%r*SrPwrWLY7KWmsi%OWXe6i+9+{N1cLBy^PV|vDe?Ky}o7l$~gKs7N*Op<C0skHt~94X=-hedc8X+7-pxQFA*L$4YGM!JKr+Foy^C&3N~0rxDA;1;d@NtIGnX##~krVhvvl~Op-c34wc1SAQmA<5E$X9BkyxA>6zxQ?-%J5BO!<tN&Xb?qMmIk3%D12Fe-|NT1K!~<%OHBbKQzcoPLI0lMj4C=i+KaPT1l(lhGj$kswBm@d>eNONpd^Qohb)TKr1u)fOThW9PN@(3)gW)R(Ykm<cwm^Y8F?EevdMM%!;XR>&03aqPhCECdplyX#Lt3@W6b*%{3)u^)d%y;B`u42L>@mJJ7D^gDN7yJOh+T7ww@SkJPAiftb@Cn!TaSfvpyn<f$p-;3l%d^FD&Fg{<s>y8!$(mvvNy^STjsRcDS7<FJbLiuI?Fz%F-0)6N>Q>^rvu%iZc81_Z9N2mDIQW@d_hUS^+MKSZYa=v$G1wq<byM$MKqWGl6Sj(v*&9a93nV3!CCJFl-R=facbf@86tY}khs<qOXe4-F-WxW%$IO05x^51g#rH9B=#05VM@tU>b4fh6_+ii(oXCkCnx=n8l7@#Hb<yt6cFrJ_Ju7lb|;N6MfcLErOfUy00JJAq}|j+R+^M@G(8!lx76nlE%^$>iQIHPblCu6a?D*Npvkfrv<5gOOI#w9Q3V`XCD4pSqq;^Cw>BLh0Z0Id>q!hF<70&`<#!dLe?mm9Ei@qydwKeooga<g7=NzfB$1U*H4Mj(*S!(00k<UC6!Bglt-9GKdlILo&)}#EjsEL^6=;CjzkW5uS+D`ERN1MYL>3M@xj`USMP>r*^1>oXx~P^NZsO`8+HBmj!)$N%EbA$Yb#G?NI{=Pi0m0oqe{k;jJ*|aD0~+$nag7u#*`gZ<G<EiEwB6yfG$Y%!f(;~$=uioICAquJId3l@YUMu&mWHI_!(Gv%f~OvCL0moDt^%HP@l(76MeDJX8#~UYd53Escwq$7Pm&#f5DIUO8Kc)vt71w_)|G0op{9}D-{e}{0PwFb4VCtf5>pPJa3^rDC*Mh?869f%FvKKsG;XbSyYM`m8H4ST<HXh&?Bxw&k3y%<-nT&m=<<2CkYQX9g1g@=eYNZ%CIKz(u{E+2XDFoM*uwVU20)QGmt-0;gbCm>UrIh`|7y`+f7I;IslOYNNLalk40RcNE4?UJ@?|l>M$);kwmn#Qk3tSu-};83e11*jtF7JxR)=d*wQqO#(}-SQ2j=Z7Zg3&wZK6p!$hZb7NGq&NAzX+|>or{kg&4-wYz+d1ZsO#8*`#6&>!;#aCn<j#l#&9M9h6<kaKZ67#o*N>^kExUKK1me*qeVc?Txnq<|>@JQ&Q8M5+rz|o8LlTgLlsy9-)!4jZc?hB=g%T(i|^O=6aANDLz^KS^>lq#})D-r8^-S9Omf*UT+QitZ-}?Av{LnoB8INew)Q1!H}LHFyN7R&wy0!i2)sx^rsQoeaF78T~zup0{M`1GNF7>G0K*<mN;X(9bTjDZ&mXR;Q-_*zCYn{Huo(~L%a*&1V*dT8f71$<$26`AVeJ;p=#r(M@1N(d{hVm5%Y3ba9*OA4O7hQ3EQ>X0(HSPs`}xIfP3blQ=sP}e@kYtg9K;EB~6SXLVI?9gjI}S4Vr%pwMPy70RdJspDzG;b0)x6AEo9bR_o~oxTg{>uv6i^L2GUrc~ev&v89wU$y9ussD;=4|G)ZQC6oY^0G0r#p1@$CLPjM0>~Ld*>KO4j6AW%P;ftCd+ihg6_0{{UbnezgeF;8Ph6cgZ*hpPMDf9iM&XNxtIa~TC#%oRF8y%ZTr>&7{b8-reO;ehAqhP#3d!jdOvGQXqY0kOBEi>;m>l_yUXeD(Hd5pHP&qzF>r<$dfwpOiHol5z3%4j3C5UWs>tr?gQQm2ED2d)mZ0pQon<C!(9zN><MH%2WGIZjxu8={~vT`LvCDFO9BAyFb|j@xQ{yZ!bZH<w*S$7x)Y6~4WtZ~6OM#_7{L=f3{DuotqU-S_Nnn;WOmj)pJ`4hD@@>pGM=g$riP+_B0)fmJKiNzysxl&$ZZk|GtM`e%8iyE}LHMa)zn+_*_V0bk2TIa_uF)FFon%VPx$F_BC}L?k*PxnD^^bt>J912X)!k&ExW*Lj5CUwuaZQh^BCY(&D)at4i)LMb2G=yG8NX-u(Byo=*{4GTP1rL3c%00Ci?$||6DJyB+1v7(T7&ekbqBKX+P9<>>($EU2p@-*0+&A&1=OsA5*<!8&_PuW)5wIRr?vSd^;sxem2X1yK{M;<dOGXWBaNC0G{5txOC28M@;w;dOSM36o2Ue}eg<CNXhXHzLztF78CCriuxMgM-eDt#04<%ECj@_YF{`JYzV`aV^2C%u0<m(*_RZ#lBY9FKTQcjvVBSZxPYDLrIQrXkL$Mf3GAIH*PHf4A$t<O?Hxuj7o1bwS6bgjkbq?6^J%;-QTVECjneu8tCn6pNayWLj5GBPasHKoArdlt^X5cr+A8f-p_veNPn08m=9HEuv^;Quqfvjs6NFU;KxN=R#QbZz&fmy0X7n+3ZD}Hh$|Vh!wV%ODW>BcG9mCP5}l8%IK#%tK4Fc<HsCD#jKwETkkX+@F{_&6eJwS)Z~l+C1L0x!I{uYJ%Zo#5GWLw(I|;4p*X2$@X)gD3|_sacG55XdE<Wk&n`S2xHQpeac;Q&!aC}NB%`^3P?^-krmu@!EjMXLUUsZ>J`xQ-$4$jDCxqCN#c7QLm6lb3wR=&H$gyINa-MF+Z|n5lFtkB%GRZ}24oR_x)wxwcCd^!dF|<XW6e+HCH(7L}S%u+Dh^9vaj?{~5`_;!4hs>iYfrJ*wjZ}b~b|coD8?Ev-Mgychw<LHph9&AVQV>(3doX>N+=2R<aQo83_dK{VYn5;bPc=j3o&~+dbvTiA=F8F(XJq%Ld(P8@>K3_UG5b+@Oyt{L?&cp|p$ZRHjYBkdW}Mp_rHsG|%et_oyclOuND-!MJH}GQbbIABU>nCQ=k!v5Lpi=5(Uut4Rl0fAG8#eps@m!aDn$<cEeOOu+ET+bz$ULtjn1GEL(ypSvW2ykN;}v5N8!a~-*JlTD`{fr_IP;b%fu7$)v6sk`6i4+s~RG&*8@lp%?gcK1A`ikX;CqnMyLWr8xY7hNC=|%AQV#QPxR$z<?5T*sui_t!j7k+X53~IwI1Z`L<MvhONdTd#FHgjG%-C%--Fv<VM#E}trM?4RNxu|HzxJc4d}CSGp}?1-rs<kTpn$*+74)72XKs_WD6)9ll&)zmk3Q0D)r~l;8Sj2`zo8gh0#f1U~YbNnasE6?i{iUnJy-P1-BY=g`Y!ZdeFZTRz-L_g3oE5cO_N8dWId6yL&aBRFVqd#mJddgPwH5^B{!uQDt-}>aeu$f1(*02wfk67*$|&_6fE(B#nIWEjdo8-3>wKWkS+Z&h3LtDR4aLiKGS0;N~(r9%kA1%9>F}j>hZzp}ukHz#6LmSfV<%L)MV?Ys8F{!1^JI%A<{c*w~rz-q3V95ZLGlUF!`0U!GVcRL;DT{E}6tpyj~c4Kug!Fg=;V2kiv#XaB-?Ky~KQVln4StZmN*EVfyf*1a1iubg1@5p!z3*O(VX-^tB(6Z>S#yX!``oTjUG@Z?wd&Eeh!s&h)`uxFIxNV(D<OK>w%aIGcXE`7}97RNTqU#KOC80<2`So8&5W~QRI{ilvk2-+m(ErGHP<TAU%|IfnM{}ApVCOz6?pfzCec()lM;B&}4&4oAM`DK1LyIc|wK}vrr-#<?sfIAacTC6$l(%XnRjBLw+8hg_`{Lgo|Bh9z%Z_-!r>&13{3B>s#3(i-vJM`7tCE@0Rrq0XBG@zDkyqte`1(^*QS2Lb;OBIkKV$U7c=W3>{ZSX4?(e#)8Qjec(y<T`V0bWGw)iKCD`|2X9B++^HfI3eLdpq1CMQdReEv3<l6Sxha9n_&b1plk9OTy^+M~G}ErWo&90VZb|k0#pMq>b3Ak7%KkikAKx%+sZ-ul(F&N`JyKC>lWk0a?#Y00PyT*TTFm3x@5%!?II}Cg=Z|<n+g7Cicufg?0gH?4AE<O$OEUMQr_>OKHLtaPaeWcnUu)f3`o=*9R6sdgc!sIfJ+mU_l99?H18#&rZ9HJ^-!6SV*axnvl!^?q5h<#bK>mhmwenX#9cH%hAs)62Dg;lu765gCuH+^^aSYm-;S)$8)p6YDupxU~0&?r8>PFv%{%Q+f$I21Ba9JDQqbV2V;$A#{vXF9>U113&1mwydg3dklbF!x8+RA(M1lPcglA<zB$r24rukHAC-REnJ+W3j!I5vec~^h=FJ=z6;fyez8i5q(5Vcj#01fJzghG&$l9wnlD)p&KKtmt-B>|{@!QG8AQZ>h`IbMh>DaIQG0E{%g!Q9D0hEIfVo9XDD`U*)O!Rio6i&kvVi}9g$8U%n4c@z`_yky9&R(_nhSoTsRq~RaSn)PJPbBu;1ct?mMz3gC|0GfkFl2`pb0c^t$wJUBYfd8T{SOM>d+z`IDliG78UDvqDUs6cswq$p2YxA&Sz`IlaXkZ0iuKK!;?q%Kf_>d>_x5TMq>k>SH+&@uknGkG{6p7N-1wQ3cfi?Bf~tNsG5(?B(NLewUhM1)2?J3P+tw<cG^A}0(+|2XjY=%sxr2GJO+d5rNEZWlNe)30Rk>XvTr=OObi<BWg1kmrHU)Hnq&<>Czwcm!;UMb)L)^C2yEoZZF@H0hsh1A=+tS~z)7X_gj21lf10x!kEp^bV{(efxWCeNB9bz+HpRWOSVHfAqiQPpf@g=!O#94-zSz>_e2+m<+Npi(n-;@Gl%W+csF<75&T?hq6jBa6MHutya$f`h@zWwytB2@jAl-z<>t`TE&*@T=<k85M-t9;$<6*rhGPPJWpf3<n2gXHN<Y7~`Z)#h-u?!t0b&O>-a^+=sYmT**nh^B<&W<&MUfhg)q{>xqW7HfrGN!U#ND5ECr!8fcRn>=(yv-n6$8ene`JTnZOw`2q31+lF^WUW4TN?59-0H29L`JHSO3ME!sd5w%NP4JM#w=@YFjVlQIrf7t)UYb~Bpj!2Xu&&k8u69XqUn%EVsWkR|Ra876Ot!zTq8hHqbs-a|JtIVlx-CSgv))&tu<3$c(;R8l_pn23*r$H!5*3GTv9=FNi-AjnCc;D5m-1B~hsE{Uo1+@nuo^3xmtRb(BU7OIIUQ@|qd_lWi|VVMnb<z1tE{b+N9W=sFBPMmF)R?P*TW+pm3R*XI3^lS;$ttgIG#p!9Oj9o!ds<{?cUiHaWHY_Ms?qt1=X-bbj}kN2jVtnIFAAemTcAK=4zwM%=m$cA^Z3UdAlOmo%jcC=GepY@T^EP(PO?Pf-kqF{YcHxz{!4|t%Pbf=Bso+X6^2au#=YtX6zF5zsAu3)T1eykL@|9YJ60y$_vD&Qws9vb&9|tF&2ge^{O07GzK~jHOMHBPC{g&s7UOKY8Vs7U)6GK?r+0Oqh2IC{Jo3w5yL5(=XIM9b`;QmU$Muo29MrKqGJB*fH?$0zcjNeGtf_1@kbZ#j>Se<<iEto-|K1>?=pfkG^?wtu1CYx*;1=gMqtjk2=iq(u!PX(Y*dMSYfZEo`ON_GXa$a`6_niL&iv$I0N13!Ak!z`xYcGth=w9u6!VfU6&lb@12J_HppjC{0W?C}pL1Stv`a09EYrpdEgyT%Y5qe#mst&G<)$YJHa2KkQIfD2*jGW%%!mBigEABszob4r^Y92Opq3f*%!xLdKEY~$UQ+Kv=gX%<CgW}J9P5HoBM|E$`>34(7#pN9MG5c-pb)WerfuzmB&h8nsZwhc?<wjhkx4Q@=w^rD7_4oAB_H_><*M@n60W?&uByD8P%g&jtl$V_OY_=tq=rWnCo^wy@RT!3n^IS-HuJ|RR%ORho|bAVcsUPS8T)h@Kz6Y;<uO!h^bc*C)Yd=~^&nGc5MRRvxU)FAe-4i!5!*>lb&mwYODZ4BBk?~4rFoP1nV>^R;uvQge;cNSLmJzkzROk-8K?L;akrg|CP{S%bc+IA4ncHFH!|Yoldi{h!nDM`wea)8&QcHvd8n#gw<k&+fla~MXfLFz^n?GE=qu>xNNT;zOcO8hczVii4BXr%Yw0tb8FAJGP5NuE<xtk}n!ERj8_z8#D>h<&x9IYWvn2M%B;T8PgGi33`+djLOitef%5PiB!j}XkH6xrQ(3wwa0H>0XuY~tc@Jb-suYz%-)dckWmxp5F82jUH!Ya((A!xwC@e>5l;oQkeL(<Ahs-_GN!`;N1mxV#Fw!>7I4bplieT(&TO(<p#%r1@T(@Ph)-D$k?xB{kJtqZUWF{FWakT*=uM{8E$2r-<ecY$un$59^ugr7CbgQ;rs>$(rB!|zIr2oq}TJZ-NayjClA(~^lkK`A41sj=XA1{vwJ4Pc9=+y`Tq;|Y>Zg0kqg;K2wmX}Op-W<@zNbY`ii<%ovrXB+HZQv|a|b++DSWa8E(%vn}9zvB<Y*uzGy3iL_;#Oyvf!#BE3eCjwuwJVj6NgSEmHU%Ol*D1P<g`}C;9BF`h40md=P$QA{AE>n?W1{o*d2JlI_BAPVR5UNHX9p{D#-FBBUQsb@$@@;5D4%Ch2ZYwREK=doRM!94sPIo2vB;Wos||Lbyn49o-6=Ttfj9zJf$+BoinG}>wt}4<*~6y_Tq9G;!?{e)g!%*%h=Ol4)O;~_r$j`}N_fWzU(}8APR)~Y5d_t!keSlG!ZW6Y*YRr|B{Tkf`$N|^v$=daK=~WlRgv`i0aNY^b?9l4pR54;Ez}b@vG^T#d+vm`XGD{oo+DtG@vjk7#3bT#lF95IB%84CoISQq(vjO7w|_P%$T}_q1IzI!p!VFsOC(q+{vmY`x<MtkH_yP}6QN~Qvq1dagK&$+@Ukwzsjm`~*a#655#j`GXq`W?-CN!USP-QNiKv=ZLpP<}z@P{ttkP!#@>koSQ0bp11mHhyPp?_=!Q9A8B07`K6Doc{H)z<#I^_ko*IJyDDwmqfY7&!H6)tZ%%X&j}ZN=wq6brlNMlI;x#nKb-ucU;MoY|eBA3O>$_;-QhtqV_0=QRrmG7bO5!%AIy{CF+o4@^i4c}*BP4ug=P5Rbh17rX`f;iyYW^O9d<VqSS*?Gx9bP+^W~bYJ5UV-UPMagJ<a_AscpbDD;H72ffCZPAVgtY7ABW3o6QzbKH!T$*|911Hs0JVa^y7;+2c{bYB-$EsFHQ4IUzSsM=-)}Za84g2o`Tic_#tWp)P{fagT2@{6SMJ;j>0}LJ;??up#2|!rt`9_EoQ8%#*A3V0L!u6({)np1E%b+uBcK?w<Yq;RCTAm-a6(!ZaCz8w!bS|~9QF!nN<r5J!gYD{q_ghOI?2Hm2QL?o<>aY|y<+OIXmu2~7m!WCHJLPNfdm!xSp0TE2qpf1+*IKwVYv~?1b;#ua8OKC(+-gn*Loj>m;(0FVex|!A#<FWi75gfCrylH5dC>IsJ(7C?c=tqTrM=I>R!rc*8uj#)G7f8(c|1U~fTm1Lf06@(q+4+2*Ap6YW6iBz39f}o+=h_!R=v*{2F<dl|46DR3eJ0X0NStUjL6rYmSGR<mdsDu12z59%wL6YqAd~FNqGw}E8m+vGh~tw@U`5*YZbW}z2(B-oPg#BN0}lf4>M%(8{*ZlV|-zpQpmP!7^HKfH9--+K@GrkanXlbMkGYc;D}*Q;wEnl5VZg%pEj9?8T8?9Glv^haVi>Z4H9aNvnoaKgkUVo2bZ36-oPa&j(e~Z$)&D}L12LV6^3lqiLW`FDFrnk0SJWtScAV9zzHqBRH?={-}%{{W>daKZVwfIlY<l}n3jVVU*$tce0uA46g8gbPtzlSNV4T=3(`V=wMjKmA;GTBm_rQ5AKAW1j*YyFV@(S%6DCJSfETmYt{SvU*dT$D&_7}7nw(ZC&Z;Po7EE}$yYiHwwukN0jfu?~{~L|~B|E2OW5MG9hZ(ECR<H?5IL`zFBPxYO44}%VwBZg>{)tcDo6}V&%#5GhoXm-8zrV!@TYT3#M90?UeDJ6p$tCM$NcmVzclQFA(2;n+g>Im1rre;GjP7Iu^cUr6z#*y*_^hP|OYXW=$1S_2K!frxH-tOp_BXv|40Ds|ihMo_Gv^13DuFSODb)XWBuv_&ZFHz<3ynh=d;H?Vq2U&kMmG|Q#d5|NG(`fxzs5?S1I;PG3?qk2X;a8FLX1|=9eYA#d-)<>v*fgRzLurMY%$jvoYBck%)uI8pxJ@8=amEN8rK#zx3Dc%ef!0UhDY2Kuq99<veYfB0`z^J6=nNv7MVxLuheb@M1Sbes+pUQONly8={ypEEMHw_RhYnl7@+_PP?leo)~<r;^5*YK%4+6OTeZjg6tERQeLh==-0%%xb=knEplO?bsMXp$Jz{ATo`sn{3beCS2h8jcsJ?=1D5gkJuENsk>b#xTRMb@h_brRhiN|1p{gWuX6}hi88NFnl^z*J?#Sxo93&6VXJZ&yDtVlU#a~M$Mc%dFutgW%^p9JiH&@+6UT~Nybg~|8&$VC?pnr|~J;67T)jncqqd{=TJjfFI#MosU|z%F%-pt0*kWnh2Y|15S&?b{Crqv`2cd=DLlF*05JT?<{Mn<ru#E<QWcPQNuV{`h&Fs}F4?n^CN27CZvGB-OnZT0y!*za;cL=&7l7C)>N5dd{p?YAdd@js~0HcwrmrHVSo=7zI6Oh3xrY?u7p<fxjw<b(bqqB1*B^f?{Xe_$nzM3;8hLZzEXhAu|jtEi<8ZXvR`x`MP=p;MKEt;j^jyzqGkp7(JAyP@h20Z|KD<GQyIF3k!|HMNY9k9%4qB85}nREkya4_3X{TidWl+XeNegOlh!G5pc15Pp35bL`)0&wtI4daM3oA`w@@aqV!Me+M15o7p)ajYQ0-3F@>E0;BEMg;&G*;w&lu+c4sl6CYpRe+;yvi#7l839y0;bjuv#D>~d1u)_t_HAm3|0Ca`n!PWu>%3wD`d@Zb`}!0}f>%ev-i^(+i4m6WDGO?0&8WBUJcTcMSU1k}b*&Ma8+zM|>>HonEI(4LmrCY+Egf&zvcA2cu0zO)9ZmS{3Mn?{`<Mrkh!H=C@m1ix}xJ2-cSQ+J%kEZPe}ELfukWGOx^rAUl~<w6$20+ex)fV6h3E1SucLTj!h4?~NM50F|2kH$NwH9R95BTXk{kN*X5i*#~sp<CK9?JskRE!Ttq=adtiXwrPnZXO!R$x9qt>07=>Wm2{ch1oOcBTSR-;3b%5Y-m1)F5!>=pDCrFrl+C!sL~Ke(sOjB(msLdopg~ZW>`s28ut>9(Xu{k9U^i*{3c{z5h@WcLHY*fp?KBS6)JWpsjxD(nrg9?|4^UAA1E0kcvP$SX%L)(fLMish7t<)R!cWupm)57z{%`!jt<ZxlcX>VXb^^!T)Y6(fvf&_7!fHI9u8JZKq|a=AqfA8cX$qBmBIcm=NLqNq<EVma)YAtDiwuT32Q1<zIgI7QVy3FnF!J|EENawwU<s}zoCfSQ0d9!!k{LNm0~F^D*G+CAjeR(`7F>LDJ!Cik~?8<M{x5O7u_=s`huDtm;2;cc#e<Ln_*Ouj^r;MT-`HG;hUY-X>cIL9}Gqd>VUxiHxq~-kHLp?vXJuwg%Wx}EqZPHvA~RKN?139wjNBloItubC?MMQC2SlyphZI_w&)`Szxg_A<;4W=2SG91Ux2t3`;?{B0@=Yyj-%9lo1j8QnT9g5B1TsJ0ym`nyhU?xFwt@vJNd=lbjj0hx1gpQ!v`J&NNv0<B?rR`UqEgx{|aY?7)#LN8GlRqf<WF<p?c*lE8z*1O`xZ0Jt?-xcans>pG;VAxXVs$q>`M8Y;Wx{%}xGP2c)p9{K2sb(y4D<3&T6a%u@{{OGm#^<1rS$$9ea(+e;U<?*xR^Z+NXI5QJ6Yg0SeloI^S+T9=M|z_~l!nQc=;>4IZcA51o))^JM?B%$uuT2L`hh_(uZ<3E&-(1-2-I)fTQ+hgoYwo*`XNliU_*|t(VY8ugl*mPD!=E@^oU}u94iTI0ZL46Em3Zj-@riLAysFPI<-0er<0}ve&w~9J0rg6!tlkKb#lfnICtGTs(c`R$OD3@O@J`GkFgB{7mP}KfjK`$zd8xFn7eQBH_f`+(L<{5N-W)4pfy&FI>k!ct{%sNDxOLOG#2q-oDoZCTb&L)_5((Ajjq50uBopw*=D&8gz_fM*Lx7ULFzaY9GliO_J@*Ir27>yf9SMnD=I3b^M1@cXM`P$4TlJk7ybyPW08K<SypV?cI3TO6wzgb}a=$R=c_p)YIvfv{*S}9=WM^hU=jXnwT=UD>khp(Y{e6eJiBPpn1hg_vk9TlyVmWPvLP3(Q!LPuyVyVebB$c$!9)B<fb1^5Aj{!2?ptJk7Z=)KW1UZt(r(8Hp+rwrvsIrjS%J1>OMYkYH81oUGK4|7G-BsgM>)3;eL3}ea@Y^Lr3F+M+@mFh{aEu4Z<<W2|}MPa9`lTi>W9`Vy>Z4Kk5tqVFZU!NZ}bxkg)4e>EI^M_lC2O9Ybg4ho$z-<*2QvUB~t0kTI%44iQkub<R;7K<_(;x74g41rv&#n4S%aZ%eipYw)jJ+OIkOD(tLI3C<n@F%s$KmUIp|UZ#RWflFaUhpF;v|RYFu8cgBKjV6Gk`XqtZ<SBgmd7_MWq(|8;x$gw{wbkJdMzO&sWLe)bJm8H>Bc6J3k=kc2041<u_Uz6ty+uczHAez<FvL{3N{6dR`}NrtlMEUY@V(sz%;sOs(G<sS{5coem|ZQ{bfZsB6uoqz+(rCHst`c?JQyKUyidr&gDKx?q6X&-dNi6qBY8Xf)i2IfxrhMzo(m{ZVyTO^umX6o43}*r6Y3XgO!+c|*V0w7AC7+ZCXYh6Z1yT`)wQv6qlEph<<NUkZ!7yAgF-WuHCqIV#2Bp02`5f7ae9cy%dHHa=g87lLAPc_s4Vb?flY>!cna9$KHUs2J67sob3v%+hGv=%I%Bq&&vEIeh2~xLuEk)v;1sgeb}JO?&2Pa&y3f;A&W1FOAZqM0))`ekF&c<J6Hjt(v(-fiU}Q;20>;>!&(GZ84Ox>gk?%HzdXFH|*CoD5ndgB(pgU9N!cO^SB6=9L&aDEF}E_mqzJV{!<!#D?S_f>+isYPI+i(D{CSI=qDzOnD29fcR8@x_-vuqwZxP-I4w0V4)Axv4`e99x`<_H`)O0<e>YM-z+t#STmJv(rLqBKy$#2%JF?a%5E6iiCAX&+1|qn<O95e7EfkZGTWw^(7EpCXTwc@BJPyDY>A@$I{$NYvp#zH(U=l}k-JSn7mea=H(HGlk2;isCYs|&j1g*u85bS(7rm`PPKy*Gi!mTasgn9@eK5~H6c8>n1**|Zn8#IewS|-YF{#F<WR9y{uN01oSVG5qu8l$U}uzGw=Sw?NZqr5`NwpCX&i9bx&4gdoExBuzmJ(uq+jHly%=b-$4N))X9RuQF75uG}Z#^<R&4ZzJ!YdiGYbi}<|wANS6jD*G7WPNyrU2dXG^QN-lgnHl94K@j$IuktZkPhiHcP|^Pj6Z(oi#m>w&G6sxZ~4k<`z2uLa)(3UyHdCk?<0O^8QRd=t=u5Sxqm}bt1MzbyGZ^DTyVg!{2L9;7$e1$Y=T3M&XRwU1*^Kn=XCaiQg3JaWs()7zi}38nP&S6f1jyKVH^-#l5PG7_uB#X4KDCvCkc2|br+bw3q`ouf8Q8W&5gzbtjM_C`>}y%QUx9lt#X5TjOs+6Vvc6|&EpU^Q*v|{kW;^ByC)mbyS)`Kjc7|pdAv^cmdgI7P5}-YwfG92sTl$C=&dm5%?&K1yDM}<5r9F=Aix4rYM~eWn;fypBnB>&3DZmuTPiRhnjm!iLpgEd9d^W30mqGwmUBK#0I9o8<5=2LHDrz%-GwhX0*Rv1!L6UNuoQs&p3_(SeD)2jy7C@9$+|uzVa(PAUcr?=F6?5@q}47|0_v0kBvU~mSns&!WQYjA6D7quehveB@QplvKhuv~O9vIZX{Zm9hvFvusuLchSvJp|T7}uJCNT>7%X?4Y=44595B3S5Rcm${CZYk0Y9JDqD-uq}(;rIWG~v0ZGzC1+*@@De9EWbr{u98tQtjK3mQaLH_@%P``=TBZXfsl%^W1AO*!LvTFmz^o-umPPIzr_G7|`hQO`6f{%5MG%sNO(uFb!RPK-;afKF;=pRPb_C(BNxDgMmtWB^q^!Ij^8`DvUv(o9p=TSf`sIZT%$ymc6htFprW00D~<`D)dQ#OIMg0@DFOe)<_>e5H)Q0tVWgh41V&?O-V^<E!p)P5&{Dypp?o0o&b#iX#hIUM@2;?=xmazB+SHlj)c=55BJ<N!g<;U5F!oav<?au+FFFBHR-^G#>hR90S}IYnsng~Tu{i+CL96h!Bkv4LOwDcXBAFTJkds*P!p(K)1cudL_qEy5sRF#Fk&HN1Y?Afxu6(OlaNS(2nL&)1V|8tnrK_FAi{m4AgC~SFj3Hef|xDAgg{daU}z#zlDuk?MI*{^t+|bJG8-aI%4Ax)mVskJMC2qFryGqVJxWpRVQK;a*$NI)3i0p=IVVJtP%@~CF&l!q^_TZDB3rsNHT{<A=H<$7X0{9|)V;3Q|MD0$Pdl6S_gynFJ1$x}4Imj>#W^WSnzUhQFiMn2kCIrxY<M_SJacaEGkzxfuBzg9H{10r@psZaY;>2R+3!us^HtFUbaW&S3kC%eI2{&XYao^MILY$qFg-si6RfcJC2+Ue`y{neC*Zl0FyUHyE?vijt87>-n&z|?y%<Klv|`==`j?2KizS!sa!fP3Dg-?)YhB;$)!E9Gxw4&^Qz5_f<n{dQnYTr)cBYK|758%NWXmk`s=Z4swav@Vs-C+PFUWjx%sXQ;kw*8QuU0GD<;wXiyAL-vA?5$W&DUW2{Lx2#@x@JicmK`Hz);vMkG{sG7i;a-?X}oqySvWWnrd~s1WDo{!EzrT8W;5dz(~laD)QinBFDi7uj3$aWUyb}d>Bl^I2j25BWe={6N<uBrTYm%5R}la`@+@x&*=^^4a~x1ST4V|>Z^D5mFto9_1ztF)giRBJ}xKzulK*ZUour+3~|+BRQAa1oXLpEtGbe{!}Y|3IKs^8U&fH}xmzK3UkH2YfBN!O-KB}H>De6{0gY{}1R4x)00@czvtR%a78Z*nBB3;x1VI=?nI8xUZ~s-gv(=4q4Ac?G8?Twv@KjjvjX<IneScteOqO7sZq7rbWbtkv?M`Q7%#B$EVgn@m(zfa#5jS10Mh_lx6O8~YM352aT5~Z69qm=9B^o{kAt(XVaOCzolq>d4ljn2I;Ssp4)-?Q<q0S~D0YKY2_Xq%tl&=~CKwBB^4~Qp3msy~#fG;F)A9j+L!p64Zdj6t>6)pdE&stThf78N>^8A_KYTxikVg^(_)j}A&1L~QRBWfZuP8AAH)5Q6m9!+j1fSQO;P1b4&yAAO-dNhIzEN*p}K}&s7jMZ?&4S<rD`J&B*Y(q$5`%|4D3!xB$dYVLpZi!<YPH#)BL%LF$yl|D4!oeTHXCYQ(P$MXLsBXJh=Q~zx)05`~D{q4lpWSd67-qnVZCa%r!nOg16B-V??si?bcBjJ8%i^KIdx)0u-@eh=iggbkJ)q0fkstQ4MZ>Y(Lz@Jmm029uFj)Tm4*ga3FVk%W!_Dit!Xt<s+7lQSg05dRVO-iut^-Pnt*GyRrl>o=;XvVIeZJjb{$k%IEiA3|SF*w)YOb_<<tOe%9|a9OA{H(P2C5kb8@s`2qE&+KvR^9t5Myjh#;3K;WPpv%bTDxMpmCoCf;M-k_AT1lzgzWT_gGW<$t<%Adqp#or8Nm(hky@`Cvs)52Z{_le&s%{sJB+I060rpZ$Tt3N5)1z(rDg!Jd*D-Z^<$+j)|MSol>m9NN2dfG!&3GWa*(+)6B{#k@^8wfChibG{^di-4efT;izISF%A1*+0)ye8-XUf4AaWWM$tzWH^7}AtBxtgv(T}tE`N-5h+I)UaCxivqxB}hiNje4Zv|my4CYI8U5i_8GGhtYTCqj|dmz8=+%iokwkC3nKly_LB_QBBDYFM<Qm|B_%`c1Lrda2_B0c|z+v6NtkrjyD)7GLXNaTxf56fxC;;Rf53{le*8K4oYz~o3xIw@`a6gM%V1PUc1S-i2ASQ5Psds8e5ua_yG`i~bmju)~y4hudl;4$<Z(5xW3zF^DR(zhl>WYQJ0j)r8CBEcTc4BvGP_oJ%AEfd{nsrOeVD2ocnN5;a<1__7zg<iE|u->sCdHlwYK*fM(;U%uZjejb-cgOLf=Ma3djmaI5|2AX>58h{4s@*o2TtI}ayam2c^xxH_cY%(nurk0zV>ypIL-FCV%vV#GOqq;5hJi0_Nze@FH?d~EpPKu3Y&3%eOyuWWxAPygR+p48Mgb8ojXBG+Khc3em9fdMXhI+pb)4$hNZ)mNemJ(lTxTQ=Bm|OOH-x}FARqcOkU<F`9P8l^nFooBYdGyN6_^f(eH(JB{(<8HB_@cC0iHn&Aq$u7!eTM8#QRKAtujt-F<T%PVkrb?sg<zc=IaeM)c;*4K+>4^<q~K{ZXWg>=xD-<qbORx0UpsI&Nv~TC-e*mN`Z`b{3bLRZfRU+l1OD;Lja7}fnGve4y{c}CaDpwLXYkim)=N<CWgiC1sc%%LY$Q3*Cz4#(Pt5bb{x`8N71`YP+)*8=r5MI&W%GiZR#Pc+=|!qmi0I!d4-auahv!Fu?EUdcSkwonjGg6ZXIO`W{x*hS_Jf<p(H?q;X~6@6o^q`<OzAqPKez-ImW`|ynGe`6r<b#<_L7o5kJ)ZxUMhhxmd3h3M3Mfw0&%4#=8i2;=lo(@QBhm62bgt#s9&7<^YYMMB`(!%02SR8vPTEduMoM`%3!fRWsyGaQ;QVvgJ0|YP$fZ9JJ)vfC>F?Jo|?_tH9rZCz%P9`)Q^h-GroTvs{MbF=D2Jr04cM`7*Ho=ixZsXKP_YXwHZ2UjqXMZ|utNR-Y?Q09jBsqEyi6jq>%6_JEUh8{u4jH#L*P50);q0mKt2X!c>SJuwF;V95vhmf#2MDIbOSjl&(^zGA~)D>Aop%9Tp`zdfaY>{of&yTqlAQtbHd-|3|jB66eqX-rjrSNH_f?ThbcSyejo3(F4gtqGiPxK1W?zumJK|8L6N-QIIVoGJ9Rsp8GGzlg*!P-?LT8TGnx7Pu^$G{!yDx0O7{w?)Y_=ko<DWe0$oTF1cuD2EccXNdyl)2f}wCU*m@nD~*B^=`5%pPZ~nY_1ns@t9J8JWqB@*CruaTs6!`D@<fz=e`DRVtT0+wc=&jIkSsp?XyYf;pkf>@y=(4&V-S7e0y%?c!TNC=YVrO_+k$UsgCRyv<-u|H<G0*uD!)|!jze4sM6Ji3JJg%c3l6o-49AUg)Z7&ew&YozKWO2U#8H+Uwd(}oG!Ettt-_nJn@v9oLeg3GuQ7>nFOpwCg8T(J{5zE`J`jL@_j*rpt%?7G;GZ@Nl$7NxDytuL8hT74;X#;AQKM#X+AE!r!_h`7fEeSi&2>H=>Pc4y6+$hL_L%e!Ofv9faJvQ6-`;Z#o6X+>;oE$PH;m{4~UAy;kgMyW`@M<wz@t}5|L_x6vi_kb*#9h#PEO^aDew4fH1gtT7{7uONH$97BVzQ95^HknqTauE3>9jIZCh*Alr@+ODYi69FZMbcL^6Q4y@hurE<7jS``^_>%{oQ5JnpuS6L0-kq=T@j&qhuVZ{Ll5_zA8NJhZf5Kz)O4so@Y*h9~NUV&K#IKbjgsCPqwn%y7Iti0kfKXS6iT<M&P68Vh`2um*NlC-qK$~=fwq89dM@+u{z)DiTxV|Ls#Zka{iT=cBlFEStJF9|vJgr~F&3mSr9ZQ}?c8e?&1X7EMqKtqc)rovf&5+O*=8?PFIQS)F^gYlRpdCobfnFLHhnPbqYXWMBvsvIXB1Rg(2A06W*>D2^s8eNKHy3K`{;fK|espd=%y#696I7rP8hkiJ#juW@9)QP?K34F%5ZHk6H?OWmCo*@ai*2U*tf!EeY@_z-B4hvkL7L##pps8nQ`Ty@PRi4@Wbv$7UYuE;bgIy2YmZbrvHh8l0U`BcDCAkfjejkoxLkI+%F0`RYo<D~S62{(;dskM6M0y(jRXE4X`)mqR<fmYx*XgOf3l`!g4A#J=uO0ed5@P4f8Jp*@H!prdgjo5U<5nV*ff+|yN{T>EiLjQQ7Y{P)Ajn&o#4gN7w6l^_$N_^FvUnX*@GuX>dzKmX-ZOC)_S$8%f?PJKCuL>e47%lA%f;K8Ijnu!XEkh_o<6G|i1TAM>oNps^)QZ8971XJibmb)qMEN<Mhb||S2fJn?D5|VmC==9*t6Wp&TcW86p}bIp4cEws%=<BIwmOmw7F)MY*aYqLvtE|(5TLiI#Tm|No3T98sY_XHK)82&7d9WL%@N%uB9!BGyY5lf%ebQD0yp6V%{fe?XQ1GlFH?R)gbKXFUf3ea6VE8`Pm9QSASSw?3}um=yEWJjgT??9GREerjj&wcLxRn@N+3ORHCc_Sv^WT$yOkdtCJ{10GpDCByUi`Z>n~8W55c?s6?$%d%5{G<){349w~Wf8nyBupSEEXdzVzZGNyyU{b);GGcaP3XAd;xxKgGidHB^97a#-#u9anET7JF1(Ks!?<y7-bg7A{7I;CIxCpN&}@cqddM`;nNt`VMCh*UW++C)+Ly%U%Yn7DWq%y26(8<x^pq4#`sUSW6fpILZoVRR`Wt48?T^qdkpV_>GQDVOhRB@axjNUUFZAjPW2<XZR<j%)4<4y~QaiC2lJ(4vPhkZcG-<k4yf%vy{raGxA(IPQyJ`2gCMj6Oy+_;oXyTFYRp(Bu0>!f7KnK)UAt(|V}jSp11KfMT7)KlJ{uOHmI3{>}gZlyLljAQh2=9?{g0b+2-KPW+w4Km4SrR<#=UNH7p}hQ-J|UPVw<4HHJPlBe)3?Hieb-Ufo^JV4>$EcavE_V<d%uclE8?7fnTP|AXOd(8rpXR;@=6CrKzr~Pc0dY)p9qBRI=Ji5cqyQPhX8Ki%e%+uNP%Ujff0!qdihNwIAYI5O`(6I;>o7x5;I7EnE`6hE(QZUjSbN3T0((pp)98_KioY6WU@+~x|blB29S}5JtIz)-{A6)y3Ubn>vVD&jMYNH-07=o1T#zb1$%v026{t=wKkuBrWYIx-@Z+D1ggrVnY+<@?%l>`4$*xypmRVOHJL-{$Tp18u8^eO0AS&-K#i}s-5_{U4`8as{0@@b5>=q96?9C23&HVNc(s5-CD08pYkdGD6<1a%wu0tam6B-~eiOcHnYXz!MXFKx8m4qYF_#8e61AF!z++I8}%WwvJLYm?wm*nHCHf$#$bg>3G2z7-S`NeR5HFGh|Ct?`+Qr&=$cDi_;1@m4rYTv||YiNt~lB<9f49?U2}OU}Fco{hw0*Wvb`pcjU)`YJdWrVzi_e`*b?Ili(&WL3H^*%<-#!{8#=(BwS4<D}2wG;hl%rU+jTDrg9p+Lv=lr^&ZLoc{35*I2h}-y<3F4H54$WP+i38zu((tVW3RFewWw9X{BF&bm&Du_aLIqTkR=SyCQKkh8TQrmQMVOw~x2*y5K-4a`miN5pW_Q>~th(8n1@3UMg5xk|g;R#L?^o*KcSg@Im`!pPtCoXuj$I{8KJmWa;T6Uy+p<qB*(@iM11F<+}UcjV*8X^tATQ8&ym+SG~~O=iwuhfSlcdB4=-m1aOIFiS_3qr9?UuW0iK8E0mDL@fJj2Mz@Ww$tT<w{K~+_cpG9rE(w<Ue*30^!Jl<dp&EZY}#i3>!MOK5i!fu?#M<2-1cR8#}1_$EYKvi;NDrNHQB=VZ7K=`L4d804|5G$rf?h|Utx&YnFy+kaQEdd_)A&r7X(0Wil+9ZJMCcVV9?zxAq{Ldt`c0e$oraWZ=%51I^_$qS14pe`}9t_CbzmJGT3_o!5Z1SzI)7_3A7+1n>-1$#4RwT&<)_-o>Qk4C-;}1tjOj2Wp5&^m(wp_BFqp0y|qOJi!d;IWFUtOM<KaUsKenDkl^aNO%4)=27Dgc;^<y03;_g-SqCq`LT3Syc0MNNg@LS#UH>XhlPep>83zhh8zWMua5m4Yvc0UIkMz4@eHyi+k<<D$SP%q(0m*yDVqY$_26gjHQL_z{kM)FkNI^#F)?S@-*auH~NxIQsr8mM()7e6w@<F#=jHYFZZVeI#d0>3o2zsXn{(jVK3|sw!pxEijO=|z-vnMy~@Rm&Bb&in^|D1&{Y5!=8h^ma(bYU*X=&9gvj2PqR+CiR+`cbV{f_cIw8pqXD6;~NRCw$oD3slV9SOCPt3f+sc+wEEVt<t4)dXVrN%E1RBu9F}a95X=gf9sOfW++6_phR~D^TQMbwItBN)gB8M27PcP88T5=(~7Hi4#1~p1pS-tR9)KXOom{YDbFb1oy+l|9OBqm*`RA31h1goJcA<hjj7}9>N5ES9H%JMjJ9X+z#vvbf>zg{6k20b{P^t#XtHi(5{7XssW9xKc$ZtyBwR|q62pHtM~rIe#G)z2Ic+W0#GBinf3lgnA!ao((8vtHhIc|$k<O(0f_#29Wemw8<c)$vd!k)`M}0cDt78Wo$B6&zGcNppXFOw&U9wPF_XsW~WNQR3o;Xc<^PD1emyGx1@v`s~6~Q<I9$&ZjUNEaHv^NPmq$IjB{)1Kft|@#XMO!-sO*nwKXxl}0Ro_A?q9`&_A_ZSeSVz%%y_&b0Sl_uN98&FSa`Q~WW_NqE2@Gbk;l`KAhM#~w2aDn7V8WpJ5c<KaO;)0vS*m#>0;%AXC7{9v=^$dzjjaAW*8KC7KGeBsZ}nIB{;=pkN}|V{3%dnSh~>=PT(m3YgX2t+>>hXQ^uwBFz}SK02M(s9nsClO%=hMWSp;bNN7&XAS>@VI)^(FlE#f}+Xr<ayy5M)OIilVPB{HSOkjfw|1i@~(YJ2vwe+b%zc@I4l5!)e!=_$0P1iLn~9X+sEQgE(5c`D;W>uD`C0zRquu`XLF4W^CpaVf$sYUA&3(CT|kKQjmzth9+RtxGQfD()?QyiXI{)3V)v+?s-NF5gSej=3GL!z1Bkk`+cjadnhxG2{>3tEpAjEb#@#YG9!YeS*mVUA8i<qrRxsjf>AOV-0TLbtdw{4($1ZXA<Lx#EjWpn-5D!TipjZP?)ITLRW!9iMCAB0|mPU;4zI0ZccDRSe>}J?dI&Lv`r(y>|&xhr$*9VVgh|%8B6E%0fi15;l1&Y@1u!`vc8Ka{6wDmI~l{oiarsqZd0Wq3Ilq-mX$CQvs^o?HKZw~9fE;E9JPTee@Rz~L$DNI!Q{9Mv;4KKQ466<6IN__Ep?ZdCZrImtYqsJ(-hbocVGk0ij{$|VIw4gRKY`Zm0qPF*{kH9*Ech0v+!%6+sbmt`M~#4<jfc}QDUw-`0Eq;X?_2mJX`J@BF?!rf#+xr4RO#26Ouy(`9Uam{UMaY&vhaN95o!3qjQ@?p`!k)jM?plIIbRC7K^y6m&U;TSNE^Joygx-kA~{G0yt}WBEIj5_b0KhhZyVAXu0^B0{lj;TH3?1499?E8@jc?qT{4Po?AjPB5|w%P(Bq0e!>fnrmmDFAas;KDlWu6`xBl7_z34)MW8w-_=?@wcFC5*62sdFY8Y<+b^V7>I5Rx7xqC^Pl-?N<D4ua>0!XymvR#u${Hw~rO=@{r&^mH23657F4fuiwM6T9x&m>{<nkmHkh>k=M?$AjFfk_}k7ciQl^s*lcV3n$EauUd|8)jiVqt~)kwp^N65u&K@<7bbLl-$;n>BXFQBjE-Km}wo^)BYoqtP|dn*$l`cI6Fkl)M807FJ@dBV$1Je#^a-Tj>M;XkI0g2YvcLT0jD-H?d4`bsF@xwkM)VGrGWUl3S_-@#nbqUy;lIM6eBDoG;#hSV60OUpSmp(^0@FYpakBUky)UBY+;Li_9YUDhvI2{`lx@6q)!=9C&N4nrA=h*6JU#2I-HDJ;Z})PTZpUr6aWw?qJ4-3_l~-~+m>l$U<{EECIAPFI^j&T<RXIf3I#hSYUo`++XZp66DhR*;*{sBktm`bwyDjHBNOpG;SmxT=)?L=MZ+)mu9>EnUudEwLck`??45#?9r<cBduq)V042v-P*==KTkS<#YY<|yQI+C_rU=>CUQc-&u|$jxMS7bFH*>}5`g_A3*QwmPW%U>8>}~uSRdJywuNZG+O@zcVk;#&EZDecO=NN1x^KISN;9t83<F-BvMQJVf(^)8VO+F~zD*m6|`#~j+$Be?W;~3gFJprm47GD$Jxt+AftAi51Cax(9?GvlZ866iP>_U#at=x3<t~q>-yxF=8(njkRO-ZLlkDoocIm-Nbf}Nim;%wM4jDmtbgtd-DKaUB}&h8rO%@0{<wOZcEF@$%Q3wQ_d3WWmw&;{yJG^9Ph@Z5g7)qOF2?bU|L=oRL6lKVdl$(5QCJuv?EzzS}{Hwtkp-MD*#+hQI?%BX!N`H){%WtLDoMqNh1N{BzR<MWU{(@C{5$U4f}BG)Csg-{9jtmXPkYr0GnHn&o)GF4{DrW--sN&ZfE@F6KZTG!`Y#;TB+7Nrkw%l(47sECRM<8->EGJl48(R`7Jj2;>CjkeEMk-U}tXc69XO&#plqxT-*g_^@yWfW#>&dh?9@9P5?c#U}QWZ%DyAM;_W;Ap5}*5-=K_nV?GSKW^~f1zpPlOozzuOB-pRV87k%`OCK-Q?UNY37}c1}=h(LGL|iunKoez>a2E3{Ybg;av)EFGZ#GY(s<5KPT%-)dG;XQ`I~>TgyYY6v{|iui{UjV~JmIPRb|{?QOkkfj(RmLXt5eQ2|j{Y0+Mnc;2E`oBS=rmN0MfqDzdzq(wkY!=UwKi+UuD>gsFDYuo64peEKDDb<i+NF&nWmLEML{r+5fRW0`2^LdN9KYWSXG_rwdakprPGasH{P<M+@u28?cLjbk75vom8_=)Q%vUS23%QwSSQ5HgE7~;)DB-FSI5D!wiB{_R1?2}z;@EfIzg<Q!tHI1dT+P-r3+;CXLRu`;knk4f)dlcqBR2fq1BqC#6KrW)dhc|UFNwCc3p+fef<vrsz_x_!=TzLr6_JN3S;HB1uk{!8EO0Lt3FR?^(q*;F{wR3pl1P@AKNiN`s72VBEFy=v`XDLiKw1rEAB5$tNP3mAN8;(Dt#xL&}TWiF<;@4XTSl9WpS!vbrFJ#q5=FvA0Hm-(t_gB*L%vJ=o@NBhr6ygW*@}#uqvrBCND>xw77i)$40n-A!v`kzuS*tnJrpqwp>Xvoz5oO%W42>((W@9Eo$qy<S+$xm-->IrKYlp!Ubg(Oan!yV4*b-#I&z4zKeCH=IpzdG`=j2Q(gQ_kp#Gr-!j4!LCfWFivSS@cHcfXeamSW!G#3Cl2$8ozNGVsv^V&K__@pO|pe0Mog{s0p+_h4nN3|h|m=X#6dmV6+=e4XwSi4nnI{BWKc`cNVBi~1ak*t`fZ%SxX$kkWjGst8PVp#~xIxfwXzSKCsIC`P6%E2B`0;N-fSS^g;OhKc4%rkJx`)H==}#X1$qiA;sT_660Ip0QhWtImWzHQvAHlJ?{Ig6+Bt3&R|fcuxu$BR8*RYwIZSh?O=bqJbcd9=xaQ#Eoivr&z`48cxGppSy|oj5J;)9nE877PF?dMua_XDaF^`G{Sul-!o+|)FYC7My!KS=&X>nJS6fN?F03QfWM2x*hsqjkn;B0qAq>kw;u{GkdUi`<pT$jtPuvxDexjGgq+s3=hq%E#EK%2KX@|KQBwS@iD;#<XxV%L0vl`GVa!o@W-|Ajoi4eh2yYt~+kBAfp%N6}tomE&Y=eh17~^<a%Lm4rv!$-3LKts>o#@ZAJ7HuY_;9~|e}jxnT%j7{fP@+ZlAV!#WTa&OKd&?MpD;K*d=G*>!0H2P^*xli{k3_7K<f5zY|q#WNqZZuw5TKEj`ShJ6@v{XoU%N>IrTsB^%uMch+k%0X4drmjs4|}apMm!O;RLv`LW(`O!%4(S*T4mij$kAo;rhBg6g27eN3e@F^xyoO@>nuK1=9(sz0&DKe)a)F;EE;)%gLn+7{buBZU?jcdJxPu*-4+g~WV4aRJN#>`!MFE1i!GC|l4qL6;rloU{nH5h$suxo5SHTP-L8LkPfo1S3;<L`Z9K(YYxBH&Mz^%@is%iLc@r?}1LaUD?s(TZl^Ju?!V!F<~_M7v1iW2nV_&jsyVv%4gDwFX80QJF7Y{K&Iw>Y}$LrBXU61BHjjyA=ic`mrDsB7)}4%?k^Y}fvaQO+fOGxP-A?F*qbu<>lroXv@`)ez`I>%nHZ9>o6AHy2q1{}FuwU@q*aJlXje=gKHGH3gTxq%I=>i2gU(ip3wl+W0sfoHbeQWMzSmMV@T@ANM%>D;>l>h-mUw8MOFlrTV=Cf7i7)E70|sd9)Rq{q6h8P4TeO5#Zo5sq>nddDXom?n*p^ee;R%(3+lGvvnXmrF+Qm2~EhX&UOAas=tR0?vwJ8w$5hLCimHE&;^scc|y|5>B0lauZ(?LO;|E)0kL-DO6ACrEAxt38oN5Ia@`W>}$)-RS&8C<vSBKWh$JPTQ4H3SojjsK?0$KI2J70~+}c#le#`r?c&u&wK_HW=*2#@iDe)jyD%ZS$=tl%!_&FUl%UA!nrESxpdfjDFfbAwJDCp6?)jVkn*(A8n~k8sng?oy^GdW;VeYN|W69oP_xkeg2FRljck0iWLg-tw?p=b#M;)3hHPD6$&xs<e5JMu_$l=sys$sZBFHP0GBwI#!Jk9W~Gu6{=jie*!e$N<~ZyKTmTTwz*cFnhiTNsKHgcr^+z({8+ett^x?1ZV2JBEWis6{fUEO@lQ6+@=IIq(&F9@ui#WtdVb~V{O~?_DTRmlnjwiY1;wvzD4Y4*&u2jrv*FufSQb_B*AFYZp6BRaoV`mUzd3%Tv*s|bkku{3-OM%R`vIYoFz8(CvR$jiJJvgFI<F_JBYCV;7R3wk$e}l;m>1BJmQyZN8Iic(MX0LGXxhY54hKhpxzos{+o%OGMG$YS+x-g4c?9qGeJL#W_kbgBlRF8-{99kWlX4SS6acb8^hW5#AuzAhesyHZPK?>AN5@aPVArua_<pGOIn7LA{{OJ5$!2`yExi}G7j>tO1ziT9A@mVipt(CuVIO6+<K(K>iD<cfOS-2eioc{f3d~TNnAKexjZQolVmOQk?(>)I>QL61*tNKX)YnZqvs%s1YnD?*@y|)t`(9$U{$;nFd2j&iu7lhkn3zhvk4gw6n|J#j9izX*Z0Tu*zoouWlV4U?VM%2>N9d1iT&nKx!0trax$v@8j`Qt(k3e9O){|%yRK#T{@iA`V>e`K6X)0}cX3aB^RPfm#2_u{!RXw!U%D;jAL9F%5~WMQV~`Ut+i=$eeF?Z<)l64kCXm<t&^MH-u2;-~e@AXYjDD}zb1lIqM5D7s<*3%97Ddd{j3X2vXjk`s{p!_>+fnaAo>@_V2Qo^;~vTNUTX>wpQ-8@pF=u2gXdP;Ma_X;p?Z0(vEj`pXkSKc1~|o(z;P9hI^{#l`)+c6gKTk7iWI1xr)f!rLoGDX1Dg8UD(n@{`VVR^yG&495JbWtRXdP=R*hEp$ElzF5G5q0@I~#6;P6JxoBqqEb?(*RV{jQx7KgwAi97`{hdr)=~30!W5t}0MYuR{}y_Kw<vOM3yzmD6A-~$5m@x%H9W-ROwl6>OQzPq4V6)5$lCIr&4-^n<0y5W30?eACXoPUfo#SP6l?&L`cvyGOPI%XBjhOBk3m$|!HNu5eATUs>`rJoHj_Im$C(AZT)leLfDncA9N}@E+<6Y-TBQ4Z6}Q&YO39M5dgFNqR@tas<opVS1ltxF-p>xnVk7}-XowgX<^dv4?%<OpZ?{}cq035*xyL_#z6B+$scZ2ZKaQC#i$lzC0>A-@WON$^${;Qldh<WkRBNQsxN4pX6lsfS5oqTo2HZDGc#<FLC36ILmd->Mil@H-m*_lDtqUjHY!jLg6W9)M&ifu75j@u#r<3dYTxTPj!6%1Wu=uC}RR;zy%r!11ye9{x6cgCQiK!H!-X>A(ny8DEH}1UrxJyXT3}=ImjHfQcLA_P}E+yQXTNg;lgX@ruX~GBocHJ37dEu(VUWO}nsu}@lZj=3NsNo4IZJkt&%Vi6JH9q8fX_-kK{y*xXiiF)bl;!vx0_+%RShc@LVUxj-k?25x<inR)L+vGma%V-xzw%Bj4NA`?((Xu72=IM<T+g_iAa7Y8n@BwC^XoZ^Bi8`TMd1~8HmMGH!uG~^{UfEznxHHI",548839),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16821},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",13636},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27656},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89242},{"Mix",24138},{"Display",29357},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
index=pick("r91_ramp")spawn()straight(0,X-640+4.6,2000,0)assert(v.ramp,"no ramp on the car")flow.enabled=true flow.protect=flow.time+99 frames(20)local car for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then car=c break end end if car then break end frames(6,1/30)task.wait(.05)end assert(car,"no street car")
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
