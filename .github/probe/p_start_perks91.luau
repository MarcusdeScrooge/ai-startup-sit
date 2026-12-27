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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpyI6_05op_YBGU4OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxC3<N{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR{tckj`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aW+qlWjw9jn9kRQ?d5?02*!XCBOIq|pVvbVHsnCV4m~*V;)jwC54@OOhY|%Zd?@L#!wGd;uPe6Lo)o(_(^~UX;?kiZv2h?T<2vY1s2U*Pq4YxpFDP)}1r8-3N|OaIc$j?Pp)^AYhtdtxgy4k(FD`gdLutyPH0e;vp|nHEhSCKuLZCdBdgf}4x@WB8Yc7VkEepADgulg{1A5EFG3(-UA^4P?5-`BS<6@$BBR6&`?DZjMLIKTx(EszxWBvsAVPqvK7f=<kA)v?&!HColkOMb(g(Bs)&|6hDxGH0dtEi?GSDikFI9xc6mp6Ip(`6;pSCePe!nvve014CcO1&>j?+t8LLe{10by*rAPLddY3|lWl7KW|8?z9+NYta=hXDUMtoinham)`&XlF}P~wpvPS{>n0-Vd3=Byg@I%oycW7`9{9%hG^V4g)~VXg(aFKa@?Lo<4lw<95XnPBl&6yS*i`eWvIf0bSU!5S=S3gDNdA)mC~K@#jtBL#r9v-W>Cn3VXYs<2!y$ogKDVO>~(3*a9|t_rnz>$eFe9c2?~9lm%XMm=UsQz_Tm{hL0_NRuz#`+QhJB$y3FeyZ4^In0(poCD)|lvWl6Pd*_<A{0p96&iPrH#ym#Q&!HyfBdfJm@CLF}Yt()LFtyU}pGUHk4V@qeYl7%duZJKGVSH1SWzN)oCmCjgZ`nyhR&x$2f303gK7Ky7BdRmDxP#3Ay2+?XWMjq;jvKnQGvx7q2cjB_M;&GHt#{iEJlbe$Y5h7#bG7%^2nBjxp*Zsylw}mpfc`$wc2hvGC5}z)_k-<f{kRD2{iyk+#F&jURS&^TLv^eprDh%&5kq}XvJ{7IQWPqGE0D8nuf~qcJM+PWmm1$znfPd2YPUm~^V}`I(KDE(!@J<g^Y#nkfq{Oj{;w7U%iE*>ZklDuu_8#_+v5Uyyoxb8EW3{DLgvdt@{AeHMZRUc(aB<{64v^nz>pl)pCSs1>w~_U0)juqV%OLR72$0U9SaU8T%1DH$DsRP%<fCOAAam>JGEn%H06)H&BNQ$qqH9?v41J7<x|sE>Tok((a`4P!c2g(8r$&78zdAt*dpE*NkPcq8ciOyq&dl>MikC(T1u7^e2QidU*h2?&uo}Z`>d4Biy*O7N$oP?PCNe|-_*6X1G%f-F#>Y}a_(xu?k*jHEET(Go#lexU-Be5_!;!&8?<2`V4n&fDJR_Hd0Tkz8f6x0c8L}J25Qpla3i-K1c?$Hgn8Yj;;RG2pm`+lln3ZxZ1?H6JRoN_@3%}ON_8FY#Q&q4<W}yKeNXFZ$>!8>@PBhQdX(G)Wfppwvf}s>a*(he(DD&W8C_g8Z$4CD>=;C!ypGl75^m$%uTJuT{tk?=;cIZ7JyR8F(2|kM_St%?OGh`7;YF)5J8(&t7G!o6uQxoNUqjJl*J?A?ey`e#(m<7cKwoqt@vbAiCFiT@}LgFG5&cSqQ%#I~3?v*sEI^lERgCqrWLOCxh@#Eu<I0u<X5d`!Q$k0F!RtVt*59SLPfZ&1&bb>ZyrtJm^TSoKy2DpZ2?6OY4_k}*rS6<0S91{>TC~2^P3k)>s#R<|F`^X%DKF!o5)xifBOj8CIr5H*ws4$&S`rw4p<iV)(3;-z<g;PXA<la9DamFv~q<$jIy2p(ebsW%d#!Sq*#tAN|jb}i|fbR=2qZE-9W2CTP!J>mK=yM%Op#Z~AC`=qsotgj$Q89{K2WBNAmw0ZKMTBo3o@c5kiXs3E>7dUuKT;_0Tm*oS>BFHZNGPWDeJuC~@&;JQiiJ0VCiwiYp!k0Z-*Fs8p88CCO8m$GDW5p03~J7e10dvN+e~=Xuo&BFVeDQ@*B7x@(kz?Lx6eE!-&b<Z`QZ0`;@nm(6(<2l&zv6am3$uV;WGp$5iq3lg<uF)Cj5gMb(_#bK%>T9LQ*6eQ1=+SXF?1+_#RW^DBeS}l3GjFkfRZ<mT{}tI%@^QHAp1U<YW~ev#!JW>_H>FlO)p1(deZ}^xw!qQ~)9qW5Wm;z}he>0i-3vs2HGLtUMa0#A?fW_*CcGPMsJ6Y#0KF7*sV&veCwIjmhKO3vmgKM(#(><2oD{fw%}L1hjRGIJ@c$)cGadSj|S6=?U)9aWSFs(3%&3(PXCg`W9v*zbUS{UX!eIcBQtC7}H;`kOM*ePfoO^_rATII0`-5pJYr;xV`wJuS-*mUF&_~7V`WF#w>PWyNjXE17>W;&ewImVzvII_AiSq6F!QR=E_BMXfT&*FPDum7^WKyw!s;UVu~+!^FFPMn!5GQaByK4iy`4&aOQyyEY?7CWvo5GGNoLkP|Dz{b%Y1#CPRHta$$oL%<h}9jW2tv#<*I&FH38^`R;mQd+mGGs_VU2Us+=&)D5K{CU{Z7i|@V<6fOPK)?BI1wQ4jRACB|X_i3Vvx;tm|;hF+EI8JiFp@tbsI7~mo4igSF<S-$4@c<10j$WwraO~zyEfLL(0003X03%@-C>|I~C36XJ);^R*4H5}XqCu$SSV$sc5HkY;00IC21ONyCs|M6@qMDG9=tf~dGwd{NSt-nU_BBQ{uq=G9G>ZI0;$y*E{kGG#$)6h3iwwnqP*&cwh-;bQx~rYhy?t*%eRMo;{kvuW0C18@kzWN({>y?HJjf9vce|jjD_Uoek$%O$F0vh<FZN`)2pSMuc5Hzc6>f}evKuk_kldEBbKtIx4%S^rfrtcK9^|!_2D&PusH^R1{$E_=N5tb~kEsVjx!Vf%K#7x_QWH^xQ440)z}F-|Iv2|AJidF1)(3WQ6iuz6ApxP>kEtpow`5-jGd0l^bho~mjZU6-VH%_HfUKQS%rg|gyBv%za7-@*ULKBzBznfG#9`j_r;<NfT^fQlgX-&An%K5}aq-Or$wP<(Y*{d6wJ+W3U^yV`L4E=j%4)=|JI~Ch&Q?3T7KV%gjz-81tdikzMS)xvK3N|s;2kWz7Ae&R<Pse=Iw4m$t1}G0%+Ob2WJy$m*V|c)x3(D;UTrehpmE|c#dhI}O~x3oygTB}xU6<(bX}oa>x6B<K^Jiz!~xNKHh4g8>~V(m#4ea440IRAJ)b&4kQ<!xy5`qLcurF?xlvt9xJU52lm%7wHK!-oGEBG0(5!c|j-Vl;0)NAyyfp&2VK(Lw6tzJQoAG*d%S1*hI`w@gy2jL5Eo*Y)FjG-JaWlfn<zrX@-A`K78&p$TBDdrmY|w%L$7X;Bc~xqi8hgcNkL*fMlWh&0%i@!Cv_O5_$i4qS-r;};A2muG3)tG{=T%s>dq)<CoYokZRj#!MCq0!O-$C9VagEl=dQ`bbg2D>ZK^fUxY1+*3L~_foA{jM}pAdS$m*gZm&;BGp+!es5OJQIOoCR3pC?QbgSx?9PVK&gEG=psKJcR?(O{Osl$KY%Z6(pFfZoOx;9~q!8K@$pT*aBb*F=<J${abe~ojWeTto1*-c83b&`}F~);2`KkH=aJuU9`#~O_h{`SHcr2kp^U=uJZXyn_xeamuSZz6B5JhNRA$&My0*lM!@o7S&S5E#EAx)GuP0&L@m8V1znRwi;<&p%));chbJ+A1rLV09q%b(g=qK<Vj`bK64d)WLK43G4Wg}a&vkRUhLAkgq^4OR>>SkvTdO9bUD~!&&l#p)LyB}DlDXV}Zd@hcXIXF_B$QH9g#Agm?pc`*jG2*Go5Q=`3%Ylou&DJ1c`{vy!+jwrTUwS16%|cj7D~bWiu`(A$!6C;9+dIHP~)O~=2W?@o&D56+2JO?!n9Wisk|8T{&{rLT!bf^T$eleXn<IDxGTPHjMA4kl<vfd-*_oXD9*=7y^?0ve_5#LvBfg2OTCP#0T`j1_=*?bhlrLeC+KP|D`W3C;|{ygms)8AI!pdQav-qQA<!9cHcP|?w^v5zqV`{`90qD6?(&<WwZ_B^ip<|cnmiF5!E=@v;D1|NGEEhMjty_^1&ft)qWXENvDieCEPxl_)Fj7ao*mC^245d9%2<Z2X!;0`K1XmZog(J&;NEBA7v(xiL>SHmZkKhP?f}p^0hC=~tH86i`F|4by}Hl9@ejtKQT?~UnTA$BdV3+-zVds2g%HlxSk6*b3}-$>QKQ+efN#O&G9xBv&tmlTya~4^33a1cG+jV)|C{(*nVbd1h)j#l*SwUL4~?3km<6seGBUd7$)wIT;777?<R%F+_hfEtqmZGMm~+!$M%fwVRT1(~;k6!L-x0tk^%U@oj&|05gyhmyT`pBY^A$24{-PvuxsMdG8yhCZiCs#wp8?d*$w2Xgm6Yh`EF87^N-l>uVN_R?L&w~VYP^=}<!Vc^w9(ZXG~r$C^(V5zDx_uCRW22)n(<(Ep5>yw@`Z3X9!!;)807}z0`l}x1~b^+9VaSx^+vXi7gQjY<PBX1DtE9O0&xK&2h#i~`8NObT4Yn2jllM)3cJLTLO?ZUHUe%GwL_fQUx+xlBMR3(hGi}qn&_T1^{X9C1>6J|1-Bh@-34plXENMIL#dAq__}C!#)1}5cLzO$ed$Skf&L&O^Lmw<<4#>6OCf{}cA!ah(Mbfl)r`J|_XV}ur<tE3ZYB{Nv1%w`2AvS1jZroeWp-;iXvi}{k_9QP^^J(C_^4$2X(AwVUKhw)a`e!uo{XjN%`(XvDqLfb%vx0TM3MggT-D%3X(+GqM5V}4eZF6M*LE%uk=V$;0rR)Jrgqs8eDu}Ikj)*Ta_ok8u<i$Wa!e{#P1jAqnKV|EdZ%#&bgq=GO;Ea4Vw)dkx=PJLOmLT#I4K9t^cuHWqX3UjLJG)1q~^)U`;PrmPCwS;sXWM}R7Ks=mvaX=C)l>3-OA+0-y2K&1OB^bt)F{u5%^ukp);&CPK5Hxj=CkIRZNln0YNIhL1S3FBCAsJbV$-?Zt>9mHm7A*a~_A(DH#CeE~&HUu_|z91ASv|dP{{m)}0h^#SoSAO>OD!xD8tJWod*6-6LYG-&I&kmChMT<2e>(zC<;>z~;Iy))p2T@fD3!xzy8N!z>Rv7*xNPa1#(1wY@IGD?tYk3V@KotXbMh;*Nr%2C9LsQt?Df(3R`h7viwOvZhHvl;(<o|1b8dK(ds`G?aAiFo;4xzmIZ(`*3<OVroPB0BO&>&*zp0-=cU#06jK{eid0j6NEv<6kzvFsKmdC$WQX6UB#QV2g70dm%!yyvKSgo7WoCv9X4^wyM+LU5n{B#ErK)645625!(EI=iGHwr+}{?rY0_6)7lwf$6f9e(yaCGi(sXh(s&NDRTalF%h-foLX=WH{z9W7LRbLoIA|Nwh2u;%`JP0b+^B<Dz1(-p{UqU&9&5>8jlwp71iM&4G=nT8N_Uo}e839}Hz~6W=hxF}!vSU-ViPoqW?29nG>R2ajTKwR>LgBqzq*qO-jihv0w!oflPwn%Nlxs8~qm6+h7-*LSq_bWK?sAY2-40%U=MAAh(3}h3y~j1d^!HC6bJ<SrT!MewOn?CqwnvaQbp$HKZzS59&spTbQ#>MzSBW<rT`#3Ty9i9gLja9jW;h4d@hYURV<D}r1V%tlq{jd5noQPa#$+n@fE%pMu8q=60CLz_2+y!f9c;-h2v_n)N12r)bRl1@@C~;jA9`U#n=0e=QDwylGdcsjf0fR*&<J48ww|sc=tECmj4cUwHf5#toKZi>=)cj4U<ab!JwM8kkv`aj*0{eu7zTvMN;TI#kFhXsIKIB$v5G)T=sN1+ElU2gn1&8R8ZfF`9T!?4a2UgYAy}t%5zs402%tk4wT~Y7TQ)1uY)iffzr(e!^dJl_R<&uhPAiE^dH57EWYq3qF@T(>0L2mk5yu?%bJ`2=#7_zYm^=viBF68@VJrh<1+Pp!zQC$P@G5l6c^6t6`UQ)HFW+DN!zd-$z21d2wqni71Kep)?#+r9l-v#?tzerC)<zt?9P-_R1^8n*c%=lYu9`khpPWnvtQ+@1N@)gdM@1c8`og&e`*ESL{B#ZN*ltDffU^q~L&PhN3a9mAIPaH;95pAIN)rGyWRKc#J-l>=Q-~kHGF%v&RCTU?ug(R1w9e-fbCettiL&Vfr*u2l79#O1E;8M5M^{Z;6o_rVuG(t~i0fi2RUPeIdaAK=DIA^`r+7&T6P{Ypu{4MhCQY4Ou(lIGX<~enJQVBEm}k+r;^{`L%S}HGO6HCxM}-qsAN9}n?bDFR*+)c~oyqSKH2H4;s2oi|K%I5Zat`a@f^eiW0SwTzw;qM85AYq#U4Yp8=+q}H4-?H3DS`IoD$lityTF(NOoD_rY<!avdc~B80TO?SqrjE%#X_|}Gc2_e^A10EUBlwA5LBEOdl$l<MDGT8DyUNQuey3a78`hJ-ap-WfQDIgxj(M>1qDH<$S|tY_E$uoVcH?4kd5kBSb}rJ!Ti}%!ro)cvbCA{>Q?B~R_9eRzu7nOOQbj{w?);lU$!zH)b;n&*h9RZFN23!1i&`^*2wB^732_<12LgvgQaSbHjS(t7Y9H%UE3VFDJ3Z7iSTjzfhYcx-|s>tIJBT3jADofHp~RD6Lme2ae`;BxUvBNVeS{TaBu$@TJN;!v)vB+q>PG}9FWxJvbwKyY;e{)r)8K}C|Rtp=r$rA3hHrGu}=7_pLQld7XW34#@Y*%@aLipn3@cCD|GsGS-vgIWKo=0vk2`m0Qy7-9DXd6Qp41z`6ewz;5#}OeVJgMVkgzEVWN2N28_k;0!kW(OZq^C>kZ2I!*s{&w(d9-_7>k6Uo96SO87yZJp4|0Z<RV`%lR>i08PON;s$X+&hU76j((Hps6)Q4MgFeA<JSOc@SdFT#@CfRZc!dyJ2hXOS;cP$|4>7xFsQ|zP@Llmtu6{Iw?iTd>}m@dp4ov%L?d`@@bqbK;6U`AZBgLF5rYYNWnlr#yV72-ZkOQqapOttKo7Z^uBniV=3?Pch!NESZyL!%p2$Haer=(@3*$*0=Ka9>AqowQf;??>Gzo!?k%V6(<&w0wTUY_2(wRdWLgf^mC+oi%1D{w8NoH!q(BWFD0$5EZ5OS{z{I_npHXhY|=VavyZIdNc6hZ;0zgg=z2O_3C+9w%epX6*%<VX$ZlX0qL^!uvqo-;1sb`ZuS#UUccmVB64ykfQhySz#)+qkbQnl&Jd4R``wfkW%g3=A=OdU(K&ZxCqVGzX^K9ZNw8`P@ywOVlu>=zIyvWtNmj%+qD3_}69s%Oi9Ar5yX-XhfT&-%@OLK?Y}Bf64M^usTXep+EbSyzPyWdHJ#H7N(1TbK^A7yw1^XxmnKcgy*iNJb75ly67xn)lYp50Uanq*AJx?c4=*wW}wN!HB(00P??T$hgBowk0JnC#vWe3Sz9<G5ie4cM3pe^1`GSCF>@|57d~0r*`ZLjhWllhYsSAwG`4rS2kP1L-?OY*-GO@tdWc17ST7Bh&ve2os~dwHoDN7whK`O)WhEX3^q<OYDHh^{FmzHOcGzXSWo(u<%4R#f+RIuIYWemr%YCvLQxVv&Rv1{Bt{_ciz)(z`cn-@!bm?}8R~z%Gx}npZ?h_WpG|JAf#7Qo3d&4ohct3M9`&m)!3YX%Wj<6E7iR@p+MO;lNAcc<pd0eTuyr^SyRQw{Of6K`hG|3+c`dny6GX{#rhGpT>hKOYKZ$<u7W|)b*-cEn8kk-BKQaEQ?-54q+?}-`3M9FK`q;Qr4sS3)#ZNJ^O4Z+5ebe;Z|Kb6XpG3ZSfS-qBADp_a;aLO;+YYe2_8x@NzN+fGH+IhM8hv!4RU7tzZamwtt?Y_AkSE`FkOeC$g3L?b%!gw8_eIEVbhIu){(GOm}tb$MlAR)xIdJ2J<lC8Zy%i}&0H^W&;r-DUKk_-~R;{9uOzQnoQ11-(D)SJTptr{@1Y4EIvN8(Edl)O{rXR?_W>&5Z6Bb~{iUwi<aV5N;!DVvc=V9J@1!>W@u&1-^5f9J~52cRVN*o4?@W-UqBdR|0haxs^7e8TWZ%(iv>z68*$Xwy;lqFME0Y~+uXzCKpi!Mgt;G$Q%3GJKw4uUxKfkytd-EBX*Li0o)93DBE{2_*@tAC;{t@--<S>+|s&r&Oa6jD7L;E*v)~0%>w8I@qdSVHfHBQjocoSbGH~x_K9cX`oLm_|1@`4nt5|A*PyR3H7)#8@M!`wujQY-N)FU)#+n|?u_{<Uo@7!%HNHS?J26su>gm!gOdQd9>6gj{dHZ({G9ab+qhjJMXuQA5b%#A0<9&GPghccHU$!uX$b{wxo&x+o>MJvxEPVX^%-u)IcdWQwGLeQNdcM!>*wEd&Zw`24O+r_1k=_1)|+VSb)h}X1?fZvX1+(!d!~0aK5^~NenG2}&*Z>vrtk6Vs#jKWKq+)fYo5b}L2<yZeze7v%ZHSi@iwk>lb311-TBkd%|6_3ZnyAmXYjIEyf;0?zN(BAJe+$*p?1v630~{&tpwufLfTesuTHscr{;XmtkJ7<#;M3RX$H)cV%Z<{PqPI9X5^EhM*ZyehjD=u50+#OXW%$_LB9+liG;rU?{*(2Gsi*lCg!@uE;VBzHGxD<;_wtSfNu;<YA>nO)0nrBj-{vqATh)0S}uD(0oFrOFk|7U-K=<Dl$ESP-;m*r!GV1%9O!RciTTo)J2VCEHxfx6ZkRl4b=eNR55+Ge4TuVjx!@dfyiKAp^BpK!d_2@|bJELr{#dVXj3*V_ZMn)`JPCQ=tuiY@Yh9XPB<60@s#n-=i2kB=dDI8vpG`N$rC8q)RXrK?U6O?8(yUQEqwr)EZFom2gZxpF+&_NJ=gMqAlrr7)!`y<JV3|`+G2RgHBSnBa(1^l!vN<Rb7vbowb0B@S_z8Spv78SI#E@rHG~l9>)vgO=`06;QxfNR{yrIm~4(m`&Va_gxsv@=EwsaWOG8$$aBKm=N__|xBrKo8L2(Y~-b_T3aYgCq08^z0R^gmcicq5J8ZYBolKj_Yl{~<0^t4XK9U*mTRF^ZW6Wq=4uaT)$*vSLkT{3cEvnY_=2h-w7GBL4lQO>u(IhY&;-eptetikj1JKe1WGvfbD&GsRV=D)I)1N80?NBiphKe!jCEkh&saB$Zi|<oWDM3eeCPR&FWH2iQoS93^i8i@VRs4i+n?K~UH!ELUQ*y-;^n=Ddjl3`8h53!SpD4R~r!8E@;k!<mP<DiOHa(){Gd)=*`*Rl2D<tD2LSj+GT+(7|0+8ay0lhyq{F#EvI&r+xi6uN3!nmtbA3lL^gdTm~oXF}N=Q2~iVn2YgQ<ck27(3Bxhp4S;SE<gMpaF6ZTminKG}S0#b2mX5ywa5wy`zstT^*km>^B5@>rp6`P+cFzWtT&=mZ9OBo_EZ7eS{?IQ1GR~Riy3)ydw@}FoQUsBK#-31#!m)?F+{WB)KQM>JT?xbL-Zo}DiE0I;%lGg)edxlWK;Z3bcw^{2P|(0s02pl2I1cxb)(z`o&2%6{Pdz+>=U&JKfKvtm0uwD49-+XIZl)$gf@$g4I39Pa4z}6jHnqGluGTKS61;dw=Bp1zyMDr|J(7^cS&C!#2_utd6YR*>Cn7@9f3JvwjZ+gb0#N~GBTbjQtS4hR88d{^BBE?`WrDHTh6%C&S&SS{m?qw`aE+i?SUUpvd9IvNsnIK!mEjz>OeU_w#dkc|KEoj5BosSTC4@{SR|t=8c04CEtQE6WwO*aFT?%Zr;KDGB*A}T2PkPl#o$fhg_DLI7jmB6-kl|J$?B~98TBqcgx=Nh0Sb~sXYERJ~xX=W!1C~UMYpbG$4hO(?RErgr3sI)!-4vB0W~B+7CG|vLhbXvKt^nEnm<{$quMw`WhHReS@fBcg(I(Y?XFe|0r=&UZ*>;~JLqL<{X}X+E5*r+_ifFB2ck#81$*|O%rd2|Spe>&*n}7yxb@b?v?{Qah2z5wJgF_<LMK)A<`-UWD^$xt=I=nzullw*<3;G81Z1oMOSii{mNK~746&&)5yec||u3mkyn6Xfv;tSvkhcGqF$+)1sUwoPN{5BLs`@P!Xh<@W3nj-<L3d_v@o>1dZT8<9zH~S()YD~2GwuBL(J(y+=p76COKd+C=C8OFO0VXNcYw4|)Y9w-%J~@5-G|jfgA7whs(dln#b5c0}mxZ%ux)-HnYh3)WilLE!#%>~HuzBP|Jygx1{DaO+-zi5=n}uySOI$jDrwR|->Mgq<VWX<=VzvvrP<PIQwyIgRUk7^1HwMbHUsSnsIAEMLE&KyygsoWG##UZZwa<!Mx|KnM9{QTWr8BYw6OzDDie8ph23a*m9`Q4^h=v^N`5k<0Sd~rY)gXOi)R)r&$JTjK;23T`Hy-BjtAqOupq!qL0TbOvs(T~8(n56`OmuV7jzf@!FRYdz3Nql_m!JG=cfHgG*BGEYpsC`$-J)dAv2;USF&hClEz=S+{MCP{hvrRGW%h84#Aj&8yi8vS%H-YAq;rsj^SK?P7mGC0TrHN#^II_&1TN|1he3@Qc?mMKw?()zRK8M#8S)9PuY)mws<x(hL2&}3O|Ti-R<(nFN6b=YPbK4VwZwxJFE*V78DCR1-Ho~nh1Oi@2Cz3}gV6!D*v4}(=_`78;WHq~p24%&cKJ4T6Q&RVGwV3Rjn6!b%f>VIdiW!OJsn$}BU0<=+p$t_6{$wHv|5XFpbAfvQ((d+^NPO59w)7?_9969Vkl_|j_$(Hl&&it*!0b87kTo}2A?9ZtPTp20oqaWq^)J{deTl9R)u$_p4EG^@D-#8FBf?Qkc`R8Eq<4PD1(N_xrkp4Jp{}bXUDufeceS63mr-XpPr)%!9YCSNVaM6Kz&_V`%ch~{eTFN_XR=|8H!*9XeS^72=Typ;lN=3W8DJ2dyGVG#^2ppBo}_vBlA0FL=YrRl7lpTIV0%NIUoQDMSSe1*S@xOy>^@mr1h7#yTnzr*AxGnMo?LWE=pg9_ISmZ3Wq&q9rsaDK~L*Q!Xjig;X~`tvdRw0l*(=yJ_8?P85+KCZKtwS6RX9ql88S9Q^!|M=AU7y*|~0e9WCqSuMwLav^D7ySjM2R3!Qm<BXH-vo;D7wf_hN$fW!#z4M@KBhDS#c9>RVF2&ZT7!kSt^?e;R|50wPgIn2UX)=K|CAjYE{$SW`UbF_d|16meV1r~TXWqVMPX4REUT5AjZzF5&ron^mPBXFJ7#|zm#+@hM4x(bB-tja6KY8F&XRa(Ug*90o3xd!xn2-aJ!V0W>aQbiZaw=83hsj3rR=fkE06FUvoP0SXo!|GN2LiC+;1A^j-Az7l$H?$!jwV`S5f@E@>kugF75N79WQNuj}u!h~vM;Md|Q_((J6l;R{_GCMopaldIklYtVWpLBQuSyiXZv2D_=VW<hoJ5G_yHc%Ee~EHW?e`rgzz0+jc0e_Li61*GWlhw4d4Fo4AK`KSoh?gn8KfLY`R7>v!`@0&A%JCv?GcCW(D7G46R|X97eZmv5O+b7{ASDwHQ8_i&#naoh(o*b+<AIZxz4Oo5&Xk!B34VObhUWx80ifJP&3!6HVx7En(s&xHhp_OVk#(;SPP3&2?O*|l5)d~qFq;^yJz6fix@-D79w#IKlEM2`XgpqIeY#8n{ZJ7X}9My?i%WBEtAqn<p0tOHRTAQnKMno8b1YiLNI3>k$bzUJ+r_^LqB1XCW&h;aIJd2u>o6gQ0%Yg38LNLVCi{kEDgQC8>S2XB?*uLTT169j_H1>V{pgZpK^K{Eihyj7r?rCtk}_r-!k9G_!8E%tS7N#OAmW$GmfYy8p4L=u{^Qj;)UU^)1n)=4WDrf(J1R=S3GO=Qn1{Zv(iy?nZ}Kt5Q3OEmW^Tw13bWriP<yg$)~wWM=M!CmBOavj-;O`VBMZn($oG>@tS}M(FUcw2_q-6S8=7Tx$N&#5`;v&x04WcAb=XefL?<^5|Bxe&KFZgSIA6iq(g?o$-E27XfC23-q}4t9+;<9ws6=8yan{J7NR43wp`uGMS-akUP%{{>1g0th&EY>a4GO7H_|NhhKJ!XJNY$^gaiAr^?q@T0!`4u;Y1R~cX|!5CIDKFD9|%+1avQD@Xj(QMbu9$<0@PSna2xGQ3xwqi=jn0JCF{b(7DK6P%n#>8oGqTLVIZXDc>PgKYT{hk|RA8_wpyZMHC^{9rHACb#0HfMMx_oTh^6AH-Io@(<n3KimTB%A(f#pS`ttLvx6SiRS9uo-5#}>m+p`L^HNp7X<thwslqNs4ijIPcJ{~WQUCvnW~=CsgB{=nrCFv`Y4WlFFV(nB)9)kW+n^8K-yNU!TOQ;QN`?$)b1hReyvP^35Vkpmh6nm%^~=c@66)k6{AVEHf_9nSn;7ZL=S}6qN7g0&hR2?uYfk{VfQfFC9FGLC;%U__a)ji>EbIuf>beRU$smc<q$pz=(gdjSf_-C2E&lup2k++5svg&-)?v;H=Dw8X*7)o^1Rjw_8@Bmw@L!}C$syZ1hx!zzi(#XwGVkP{U-Nm`><C%A<al{LOi%DM1c=$?wwAx1n5|7H*H=u~d(6@m`N2c)O5Snk{d3hTK<kB;6g8kFSex?qdKn(I7md;HVtd<1LOFJKI9*LlTxyT%YJ9_V|7e6CwLHHw5g5l&)IGOJ%nBi7%l!t?@pIcpZouK`X16_+J~#S(HXn4#8cCvURlDN8O)7cEZJz#+lTjA8ut4f4%WnVoVZH<xmEE<Atdo3Chx85e;a(fufrTiqE?!+}?a^EGPOFlf9lyc3hW$iF0qUP{A4%YjwmLA(hyyUpVLd(^Cm`XId*QKO&}7IwOjR}h^=;eJY&DBt>F?E)6FRTZoN{GjQ}OTPAavjN?3N;xmR<XW0Aq~d8OA2!0p9`I0hwo>*5nmIRDV_1k$T_n<V8N{>)Fjpt<mSHrPK3X^!P}N6V+y_F?7fQu}QUL#S*FqkaP*{Vyj_U-sFAjs^^w)PSEo%OgkH8$J$dbQc@VE9unx@=9WO19ERgWpGKOEF#Hj|8T<6cMFMMd*rhwO^Umbn`%}|x9zpVSF%>tYBO%CT_Hws7*&CYZo(|Y$f^u3TxtHrB8Gqj{b}_6-=Afa`LDRwE27I5d*-t3Qf!yqQ7tIHf=>=n2c0KiB-TP5te=#sv!*r-kyoBdqBmhnhoLG@LM(Owk0RfRL@IV5IK&no|Z_Kb*HZ=$k*oo@oUe{i~u6dnMGR|Ny8vf0%zpzQ&p5pdq4%!~d^0<bn&SP;McPq=atD4-Zn^hgdtgZ5L5`i7#?X~OpW_8POCMkA;vCpDSgI2GLi?mClA_rzN+NDvl%v!jbZpBsRYS<z}l@fNju*~)&_<)KCMb@1TSU29K6Dv$$U<D~f11h+HNgeFPYQWm%TlSX4+r^gM$1w1QvG>f<YGf3k`83Xrdq4QInPvpon2_e6ad|U3Q_P1URP!K0plz1+hV+M*=(cn2fs)&!Idh`e1*skvIbD`zS&AD)_eJ)UWm%Tn^Km2rbPWYnrIxvB6?RKh9R`qE?@Xo`Hi2@Uad+Gcwa3XcD$5QLldqUm0hN;)%5&>=gmgTJbL3i?)kIC2%?^=ajIIR=L$;+O#7*n8Dk#h$+d=+u{H#<Kj*!qnj-vYGP9LweZ<*d{mWO+|b@X!T?l(xeVhPW;Dx1jkTAdrr=1du#zTa#}@Z%IkN%S-yUc!7DzTts;<U}!hw%&+3Wi$__20t)7PZQ;kq0uLI;fbDyV_rU=S@e(1d3Fd!Bi9FRqgm_X$zK;nhJoxZ#JJm~yhzqq{CebI`A8;`Nl<_dksKmJlh#^yy?(ovNPDdk;_C<On*O^fqhKh}?pH9yeg*%<a3>V?ru;$Ktg_ghkY57JGW?cyrPbMS)OM??`K3H=qNq*#3SVEZMaB26kLkWdGLavVPfmAe0^7HISWI0^ePl_klWSG{7N}QQax|G1oiHYqLGY6E$050zO{A$iWZ*&<oJ+~wF_&XLt%f!1qHOn?xSe=*QLJ_+7URuQuAB9Ueylb_=+Bt(pU>yReeU5LaDOP;<=BNO*Q}JuIJ#=UXAR4&YR8Qo*SGA|s!DO`N-nP`XE~0siwh18jtcbD+R@SBF?X1~e|X%K9Q62z&e}!LFB6&nn5JqvIp#*xkwe^p!>gA=o)Fmmal~dbbZbuyigNZwjFIdpCz30!lm2iz)Q~-w)LTWGwVy4Cmn(6DzdfKiOUg`QM^+{=dL#U%BTDZ!n6HQ5;K+6KMFxl4j7mp~!|{F3%hysdHd$1wa!lAF+-G;Gly{ra%SVGE{9_a|q!IpWs_Hp~xbr!LphQx|6!f$QuNMpqYe=EPMhJ`oDG*qZi7qL$V1g#vNM13<XQ*N>+yQoRcF~jtdyV#TDFp>DNWN{3S$wUVuXn9WGi<vo$Evw8BEDu7b4;_Fa$S-<bDO=c)4Fb>=>>n+b=}3dQ520(6h+7VVV?cQr=z(s88+{4s?K@HFvK~CbJ8m%+b|QanX92AhSf|BRBLmOoea&Wfoh2Zrkl(mZ$9^&?!F-<N6@dbR($`lXVt6qRTKM^h2P?|Cu3jL>{2#YvfHX*7R55<N@ZqJOuLRKyQo}&ux1%2E7wqEHH%7FG%NGWs#uvLBqCF&ZSoTpX&v`xF00Q=>dP)EYt4SEllzA$P{?O_$VY)bDwkf*9P&9RV_q$`>qY9%5YQ*W9tur4<e>AZi3I68QPrBNoo&XHuaLj-)5VF@=!RnPj*gB=E(LI6MT##$#R4a&KtaWc6(dO8Mc*zLWV5a~(=5xg$J}-03|m=`T<F)mIpY}Pyz$OmLNB?K0LV~w&Pf#sKVZb!@$~sG0U-GSl3xtf!!Suxm!6#rb<$=Abl2<=O{8Svw_-^unmwjnqx-pHc{z$cXA=)d8-A*0U!52*-~a>_78pbxW#JuQfB*%G2R;i$sm_$MHB{>rd!byFP0-6S5!heWG;!ePOw3C}3&TI<im}I*2{MS>Qmfmus%W>n`=3R=U;+&;(6a7$+EShJ?nNMJRgknMcd{&;Gs^^Llj~1O-MGg+*{T+^xSl;04dPWW2FzlidrukkG&zn)$gb8S$RM*|umK4oL?|N2=zr;`#jkdvK@A<L0u&j90D_9hKZt+=3AUuu8FNS49uO{_qB+)$vQZX>;cdev6f*VEyR7TjrD0pI$l|Pmnw$JOdAR%rj|?(;CphU4jzof<?jfPir!33TcitkohJ>61nn7Qy(jlFRz)-cC`qN&$s)rMD<A{i7uT=zdHpz*cT;z!bR-|C=k|ZTEleSJCa=Y`pZYVwP5mEHL>zCPt2bN_BAAnt;ucZkx>+v~Ma^j4kGyOf0+w^oM8n-7zzt+hla~N_^nJWS?tQ=-EWC5EH$Hl570*+p&#8k|r6xNU+C;+oS5F{cK3PmEJP_heu<b(^;2o435$S6reFoukR1`z}Z1^{3n3;+NLG5~{!EkC27dK}tB@JKgk(?F{fn^r+Dq@D^ow1CPmKs|Pr8cQm5#GPUPhfRg8?%F>6`+cH%?js|L-aMn3Ant&$pj1GENkjAl5olFj*iWV@yd9NX({;C)>pSVXb4b!K{$wTk_dOK8<g@b*o`s14pxtZ}gR!3ir<8HeO(h&7e)|z9g4jrv;3o#tw>(y(g0GmtgDvIx94+1(3#9pYSEf_l|Hf$m*7DC?l{xt`6O>f#>G0RqG+W7-W&WwQ1X_B*bb+PAssruTo19)1gva#!B(lo`N4*I5I`9A*aZe6R0OE16$}&w#17J0V+plqQNyq&M60~-8oLc%hReD{d;ndedugiN&MF-91v`eGAPTnw-mCqjr@8sV{_<#s%Ia|`r3DWR-Jnt6NYm2AFfev%~^;0j+Q=Ze>wF}*@r%jEr72F}*ZGM5yiY6qcMApy`k{s7JnI?QVq3B>?$arPb+HD#w!cG<tR|rxA;hpTOr~k(=t`!)4JxFh$Q*W19{A*<@&Cl3|?F5&s2h^0CsiEG22<@Ytd4%LN?K2b?6bcRn+@0`u`%g>-98Lwn$ZahXOTtF>eWR$~X7B*OgMfy~T-Mo!k|IiKHEf?9G?$?7gCzvCLk0r~J;6G=Ul)x0nB0b%Qh#s2J>K`&De;;d2CK-`f7#fcjgethe~Mbahmx7q3TP7TsQzlE`}DXn@{~o;b!{{wa`w2l-Hf+R&#hTsT>mi6NSV!OE10bGrXZ+k=4E;m=pa|zD4Ax06DpH0dEQ_tdwFrM`~8Lu&V+5=Bxn?_h+AD@;8N3LOnF?205!Oc$#X??Zl|y(nJ7Vad5dxv@;5!>+zo_vj=%jy)sRs>vi~;mdV+OE1hi)4n>y`<JX+I{Kco03SVX>aPdivwxU!~MTJsddvnp+s!0~|>@2gCuT!|ynXg#C(0Rmo^OVLvNiakZG-jQ`Nz<^n>5$i%Jj`F-z(}3U%`ggS-a$1$`;OE3ZF@E~45;awmJo6~={wd%ce;6h#<s7T0rCr@Tl0D+yo4C~vDZ&C94=3XKWA0D5An7BsFk~F+LijW|3v&!zZCEU0W6E0jrYokVVNj}81a-HVcgfIU9|Pg!>3~PpLZM3`r$x$3i-ykLN=Hv?6;1+Cln7aGg-YaZrIFK>8-|$6T!XV%uSAtm5QI>_V!e`s{L(aZXyB#7pDxf;@_ZA8lx1fcsB@X#lXON}Y8fqeVECdRQ7@4XeAhBKWm9-r=F;LkYn*e_`$#V4GR@0_BsXtDYa@nhhP1GsqF~f_*pkRsF&sP_f;H;Te%MfdJTBq=>GQxi?g|wzy<o{1FLx$S%WmfpNXuy7G9gQn#sI_<v8^0fUE){-MYP<^<RwvXeFDXui4v2;Na1KKcF$Ebo&uK>p3>i1%fYS2PMRASm_f;I6N*|{adb%^;m)=Xd)WG{WLheMp%_1%^RS~y^zd2o6W(~ww~)sY-N&_uP``{P!ikj}PguZOUY@4zxk>E`?-iG4@o-DjZ6BFVU9Yl8z=ZdKFZd9QiE2=#UiFPbVwNi%apQ__c~0GHQDq&82qBk4fI15P!(_u~hrvU~1auay^#2K~PeKk!LGD5_RDB5ndKu&l#I<^JIa%|-8K#9j=nH95V7-C#Ftu>t_#`T+6vB2F!lrrV$p`K)WmSq*QwMt>2ptF6=<TF`uzB<20-&Uy{NbesH86$hfR{X{y{Ndd2L-wz-(4<X`H#H8NniH_nbuh>O;=-}x#O=bEafyfwX=oCF);IJ68xstW8zKtX!NEJe*FYI`RtU}(x220lJki%fjN(?B-vBU0~Mid3}9K3l7}miR6>>b5B~@}5=r9mP|}q|XfE^^WF5+D)<%|)dNqdik*K1juZD2a?=21(kEzO-h)6nZAjat?0&z5Sp@*N2MiowEIu`xqxor5#)h-Ujg)MBJ^v0y2dE_*HBho_3!#W#2$P_8=)W9|a6L$7X0qh*3(XjF=_a=byafl7WPVuK#tblXPiMm*2_Ar0f2~61coCBgpgd-5D3o?K=e)NSM?K4dcuw%AmuH9wQTr;LmhlbdEf`+-EU@$<u9v_MdF0)m0ug8agA9%<X0s`Nbw9w}+OJMSiy7LHK*C8^Kni?Nn?;yzvx`<rxg($O0eFUZ}rkDs!4gNfvqmhw-p<Jz}fy(T+{c=~5UuHz%GzhMWfrE69doDUGoUV+#Fo%ni)!q)^<yOF^h{X-X)EL0La95EV8JRhDj<yYf64y7qbb$aV<Q5x$yV(CG%2rwvbRYr%>-z#gb2_{Jn)p~xde?cfhKYUi3-8zT;*mFxV9s1dNU1rStgtB$0M&`!T1mxMhf0>*4l3cBdZ;94uo5OMJQjZ3@0^bE%*^xVHRow|Kc;8xBY+j9NyN|&+qY-Zf~~6eidI|%xTu1-*r45Yl2U=VI=qekJ1y~*t0<#%zhmW-3&I#(_s4B`YCr;KX#*;fkP<6`#+w*R)kD=Iv*gbaAf_KI1;~%R^1NgMzD4(n&)5X|P;+3UQa=uzsPtBya15Wn!caF?rOnv3%#Ds$eZ24_iWYmgO+unX<AvIUf>-ZInWdDkQvB)lSxF^dCfjH|G_2tIIQ(9Le?askP-}ji({7yLk;QJAWHV1vMrtF-<0oSvIjb6KzO3IVnvWODbLOKIQ^f9H^hFQk;fYo275aLfEV<Z{?ZF<7ee)zwMNB0rwr7qa_V0~j{5=LQSbVw$cu#%Pf-0NP<Jy)9A-$Ou*VT_?>1aHzzVqjgN=xWK86hc1r&a&!a3E?FcOI?8BOZOG&ksgYO=hn+q*AsIo1S1PR`O3)wjzLJC!<~-4EN`3H9F)}w-1iN*}}BWmX`qz=-=#moj`GPd~k-%bwTQqW02O-`MSQf`xf;BO_lEY2XOAxli$`n+=#ec2((!5Df!^-4K6;qE=e2$)HhvToz+|wK~jDw!?DohW>@Z3^0NOx-p3fRx8E+Ela{xEQZ}T__d<h7!wTpkp5V<)Aoifr%Wfl;w4)<JL-F|hz*7JY6YpDDXTJcdX`P%WR>o(_pzt<st-&0uQwh@{^L;g8>cuKyt4wGy;zu7A*2Z=mvTt{{w&tq#fSL+qNmJwx3`bV0D((>&{`NjnkOWcj!M`n8pK3mSeH;@|tRJh4RwL{MVcv3&wTKDPg`tmhkl@FR5T7rD+O!7R7^~7>m1W%4m)W_DRSkO0Yv%8si4cGTP^6$%oS9ahK4XonGiuB^q|nX?e=bBe^xjcTLZ|bkk|Dk_<|xOb4=9XI>?7~M`U>H@Zb-BaX%CpgTmKiSHZZN!dNqB+Q20qO{mK{W@$l8KdK8^6le1L0pLj{!1ow|b47VBwOKgk5E)fq^hExtvkJX6ul=67B1{@}`cY}znRD}{JhS0gR843_8;E@UR_#tBM)byX^;#06nz)Gci+tDFF#u)wk2w0mjnn#QlQD7^jfCaJO=gif348@u3rx<CQ@#Q)Gx6BM5zsp9oKquWQvnnf1q0|a2-|jJhDSQ$UmrY9MNS&pF@^PGgI2ihzP1j4Tw%)2r5Zi7s;~=ji+SPq+0=aNtluc?R8d~)|3QUFPUDKUgO$1qTDk{D5MTbG{CW>KkNIde)B<57|)^{ritJFK6pk?BjK5YWR06zmUG))EnPalV`p6u?!Mb25F(eoXyxu<#&Ltr{>c}oMHE|j3!jQ3&Yz|VoiH8Qzdlb<`rVH$=tYX>*&ux{H`wbPM%ge5^^Zlw-3a6<4qU7<=%6n>lTHz*%^BZ#8X%V_tpxczMQs8u|~nD|`rv+wZM(!_`!mu*gW(P5mkZ_B#hUHewpTZjhS;yo7>bS&%?D-xfEf}~*dg$GqTtWkNdT@Lu7#?kfPeic!{`;gh^(SdzgryIU7)jHt%P?A#91=Bv!1R<8yRUlm`3X0DuhQ$3BtB*7pkp5#zJXO+iO@RW0Z1SvB>Z5|2&+rrV<A2}*7L=A#E`kOk@g~VeN<(u0u5EVU0y&t$TI&Xf!jB(#>8{Pl`9lr5#Rs760W<-wx3`IaT*CIjVrW;c2I+B<g^yp9Rrp;es4e3&?#DhWZ}yb*FPoCibDwP~*T<`aTSO<Ap@A0^KKZOrF|13=LyhMf!BgCMGxfkg5P;B&sE}vhXLVMfs?CQ179c|G!Fes1O+Ai@V>A=>t5d5GLfuks+f`pZ$FJJa8IO3VynIjUtu+PW{A?5~4}ZvGL#Z{Q7E76;3W;H?!L!B#zt8x>uo_#W$st7<BK#KGCBU=Ii!2ZW@c}|sJUO2dtIxi<)WLoVpc@V|PI&079z(6j7vO}<qWkcJNJ~^0mIykTKO#KG2CIiyt-n2@ChB=v;|0&w3NNNxfsrBS=%_={n(HfK>;-Ur)_gtmk@?CX9J3$rl^`p5<6aRY+xWl#U)Rr<1>~R!qORKF@3J9BSV2+-4d&kM6ViQg_8QD5QB!&Uu-aK!3V};uveutB2Z0P)(pw*TJa|{)1t*wp)#tav$Y|)3mZn|tQjUzRA*Z(v5F3u`gj7BM1>(A)XkvlW{*<Z44{2LaC|!eN`f{brIx`00O5BtfyD_hwG<HN2>VUv8!Cw-sr9H0*qqGyZSJpTuKC@ZV<NN3ErfbLn$L`)F>NOTYJBq6971aeC3C0%;9i+!)0s-W>`IA3>H4?;UZgZJMqBy~n+870s!_964^=Mhne<(nvu+enP3W(+aX*es0Ch98;>d0r4vP0I%4_@Gy_z|S}m`5E*W>Z&Mh@eX>+Uk4~os(Sx_cMa5Bt4NS8zP@tys4a%bUPeN8xJJnDNm#coG$*h#e|hR%`CCSzOg_xbT;uHO_<!cO<C}*+yg#vp~^icUtm@Ou@nB^sKO_rGtnHHa-j>Wf<RU>fJ}eZzv0#gz40GSYQm?sWUpX-#raIWU8CeQ@9gSO-)RU5UPr!?ZYRuh-lvlhQ+PX4HpT<C{Ao{-4BU+KO}aOsKjaPZi!S=<IO$!04Eh>7aX&d!Wi&ejAZK=kjpV%?34U>VpapN@1i3+x1XTtVMimO13zT3a(Yb5eoV9O2tT^-BV}6c9bRUoASn@K)B2`l_-xObzqIIHyd-*B^+hw&$@bC=g8&}eFRFCHFJ(PU0fqw*$I>OdUm$op90uy9j8QxLK$Mwj_M1GI~h{n!d3%khQt|>rb=<Dp_#5kfME1IwamK0+mjRn*8{eM6sXIPh!^HeXizERT>8qbsI5Vw;{x}N&Y1y=`66Qo+l!-<J#mI!=QNyHr{vQMu#<$L*B_ox~WsMhFLOL@Z!WuM|Cu$Gms3Ss}I%xNm$RYO1pSe5+TT*qw)8x{ZSw){jausR_@pO=ZQ{iM{oS~#4-BfG#?2(sX9kRY9QQ>&OD2Ngk<*s2aL)6fze;mqKn1jtAbCi@nkhzeOe+g&dGt|Y(dA_9;YLl4GzQeT@y1a^?n7Dxu>lRvUg&^=0(sVBVLrt+Q=cu$F0Fi$RWTZ=v_{kWAe(Qx5a?28`(O=6NNH6gbbkx^*6qFmd0P6Cxu%l13mtMQ0qaQ3fm2kQ_-B)EVeE)Aduep1UPPx7F2mPxP6WA#&m4Q*y106EHI)DOr8giRD6Bb(U|YO?rEm?4U;_-cwRt1x4c;gk#Km$5K@I>|5?%7PqWb5Wgney7(8v)?GE^pun;WCE|_fsj%QwQW00WJ82e6og?X_0dMdK$?}t6mXbdD;&bxk;@Lp%V{L$$YX)0q!i3%ma|O2*e9SDDWDT9P)T;~K<)Vt!EGm9m}6t)ejcx$qUjaKh~$Vr@0G>qI`D%|>2qtPU{n4@<ehMs(+7ZL6(~>(-CJX%vGE#vQ58q-amDSNZ$lz3MFISYTw8T(Uy5%kQgtUokQ0#itXdTN9FRHd`{J6=s=RbJ*{NDi3zG^5`{C2V>7gUr6)6dM!tcsFFC`tmwz<{t1UR>mOzEEwB1U{%HTr9pf{0qCZNz|wZYVev&HA|-L=h%QD3C<I1dBI)SFUe_JxxDkaTvQC8%4!puj<eqE}7aLyejepUSu?t12gCltCD)HssYolA77wS8}y?3UCXtb5?mW+7liJoM2IP61a~^U=0A7eP7~Y_QPP~WA^BUW*_5qL_1~}a>!+KB4jzQ8JR@9h+zTaW%bW5_(BhKutoH;hGIMMtZ)l18#pepq(6qX#pw!NTs|$0AGw$1jaF%W0?6F~)4o?B_Co|?OO{gn)7r;PR6^?h700glj`H=)zRL7W|_tspjiMcN!9irezePy~yQeo>#JmfdS+d5lt(_Vl<9t~Ri=)*AC43L~610+o(=f9c#Zt*c6;PjO?AK+yoje9?5J$hP+=+E-7LfR@A=hCpf8bK(O#t3<<*Vng~1&;5B-n|W^C6~j8%G&?^?$-FwK~HA7xR9Mx={Djka!YYpAUJ`DYWBWk3q-=7#fdcLp&XZ!tcb8V+pX0Kn3owl_vDuKg3NmsV^0~?CihBc>OQivHEuc(%=K>|dlA~!cA#S6D#$+|vCK+3dimC42t#@lh?_>65#_yTI3Uz6H|lNEulsqon9&>&j`s8fj7%e5)?EnD0+Zl0PZ>etWf<%#r(Y3u@o9W3h81DkG&3eTIp6R%7wIOuW9qap5GB*BO)y&rVSCJCIZHC=a*zblAMvOrv6!@FK|}$8ow;nFG{!vcUsPyQD1#__M_NcvMRL&~04ej_dEMvq7H)?>fCHl`d`)~Mkf`db8z%%9qe#GZ5>C*$8I-|IfC=S{RjZ?u93-pi<(eF@;C2L4h;ITCjAeBM(_kfXU)Jw@)?M#F7!V(XtN<CB;r|?Qp7Xv040A5-oxD!u-x>qBqu?H@1ld~%#|*r9iE6?e^qMh_hf2e?GqX315<V&tG`M2oKk)P=Z~!)4-I=kphs7q(Ob;(BZ;U@w0pFJr4wNM1KEhh3IB<!w@)J3${-q^!t{(uTvbmJ(Hz72r22aYqF4A`xWCq!Cil_A#j@f-`w2=_Bn9a$Woll8;&U+37i<GAXl~z!s6`=BEnho>64InZIBl9Q+z1dbbR_Yhm=Ixr*tXWS9%rU0`7Z>8x?C})iboy*!EwY5bHC@BRjdmHQ2C!s}O{Hh5em-~MkXVr!34ra`T5%<Ff=PW2gH-S);bZr^VF2WkVNB(3?A1Ad=C-aZg;*fE1(*heqp=Da1)o?=0PKUxT=U5fSV{zSM*~ZQCE|UV+G1~e*etX%Sr~)vMturhG?`VZju3}^l5I>f>PNVL1zs`VM=REVJ6tdgy*OJ7+Eur>N0jg6$jo0l)y*IgmuCzxDKXF2@QkvfGiB&fcjnTf^sL}N|M5A7HVjNtWL1;!6uz{0d*X<OriWgTLtB@@O~B?Cz1Zmx{^Fsu#VnT9Diti<^m##k)2U;-?Bsk^e;NT@UR=O?3Tj*_Z}dcfFMRyR!L3JnVUbA)`2OjOqw&6+^;_c2xmHdt{v26g&M@#i^|lHWqe(tt8!{v5xaLL>NvnR$2Shia%#OjCso+ObKUmEv*?0MtV}ha?xvZw#c9<d3dif%ZE?^OF|I7a6v2-j?7U3Xm&AQH0Ry4Bu1GKUNvVz2ZClHj%fa7^gsfvM4OdVrJ33CXz^tzjns_y;H0Q*|-*vp@!U>8*DAr#}&$hr|XWz#inRK_9)2530N@+I;0qoIn}A;;3kyYo4ybP8xA?kp4%RXHbKACK`|eG#FL;~cL+S9YxPUu(hnqooiuDA&u2T;svO^f__`(9u=7!l-ufrrOazAVq_~e#!AqQGWM+TkK-m)|=`FAMQ#I<%Bb%HHKr(Fqs_;80r+c7tg4yOW>S4Nw3xSQQ!vE2gFy`m#R~j+*Qs&f<?J7<jn}?I1fLjnjNto)m^|6#ziT>3VAe8m7O$NdT-(o%V~%TT7&3UQX8#XxQ^{a;_1TN4EmJ#S&6|lM~VLJjO3g&^joMTGlaBXT<6KSeU>}p@W%rqL*#Jez&_jmM&F&DiYRhK6~X~eU4>o^OEnUU)GPj|U3G)DZ;jQcFPeUK+3H=nF1)%`23NIiV>7No-T$T0nT0*-(Pm4EZKfxCta6X=Iibst6>maTuQJEtISGg@56P6r2R>4p(P&KqEm#al(#1NL$UFo+mR+*IVH<<%O0WE|5@F_}l-Z91qbw0o>X{CE5@GB4#Y-xN6*Ltui2Kj!dqi(6=v=WpNf?So3I?IK!fiKLYnl(8?jnl(sP*axhw5d3!le-32Zxb3pm^q%DO}@6(aC!W%c7~}u~X}{@?~TwjK(M#@9t~;AZ*gL)YB)TPX|x@Nfh}3XgO%wos`1Xz8nnP-{{;l^-PBK!&y?b^<$MIs{~-rp^F6Ndg#Vmzo4Pm`w*fAFdZi5elZRESqwjoipX7f>l0dqt@sH}WHUyhWd%30<Wp<3Z}dh31A?m-tBQMyhP<?SY#w;gYUs4@_H}?39VqyOtaHVz!P!+}kH6|?fyoR3b6D5_j~knJl=GKLJC16hkMOjc;K6bu63PbQ^h6Q4O)_a*Vw<@wTWDbp7YR)n<gz8YMAsCm9B1T9g}$Md+hQI@a4Qt~d6yvKS*5LAN~<ow5~0~^5`Ul`RU|@Sg<;$JpLqD{@GO>YAL87ST{>^bO>KdxfHzJzW-{6gVo;fhIpDyUFAX~LgjD!SXz1*53MgkJfm&bZIVo?IAH$pA?=gQkdBAcQnq)HajB+B$A=o$fC6NK^oq-vK`SHnVBxV#l)eqO)sur}ln2RNyTiE2QCchF$Ii{S}Yiw60FZ&xKezONbVs*}uGf>lkC5gl}2$A?nXk%7S*`jAO$Y05SmLvvf%mBwX6#>ym`NF=z!bVnd9QQAXil~qR?_X>b$9LVBWD9@Y1G2?3tj_-ezKp7pS5gtI^zEdj$bLdev&J{kksE8UiahLbV~zcfROIZ!{NN?p-XCtK7gbngwiS)4-cvsSWn+}0Dg0hw9w54<y+<`C9RadX>$#%V3~?%?PepWdTJRKN`<)Uf4mBxI4}2qt2(DZNnrQ_dmQF4bpiJ#H5w$a>eAd*keMP1kgq@WewE~;@uVW01rBQks-dAz11b1ykOt{L3D8O)q42jdwi?xzJ*GeD(#5bW{TiGzkJqLUv_W5wx8d5^^e%}7_<CO*7+{aHDX=G{zn+=0K+nIAw-R7lo0@n}QktGRGoNdr+o(-@-&XF$i_HU_Z3wDV$6g`^Kr@d{F!TOhd?e!lyJ|Yuq)qdi_#R`J5C&(4+%9BXeqy#$(9p0xelB!)L2jbI~ICIUbekV8BDn6Bhcyt|7b=K9c)<ibzJQ@VR^=AS)^yJc7w~UkKt<rBvy%A&@)Mi8yOP6lc(J#>YYD0@ZeYBzI50Xq5TY9}@_~iCx^k!wj)tG*51~48bGI$`eJ-w5Yk1derkSN7P%W>4FJIzo19iD8H6ZH`A&a;zPB652?BFm^~3m;|%kb~e>@C~Gz#fLK%w<pOL+*~AP^S*vo0K~UQ47PNA+FbLn-!h<S3U1<F5bgMnDe3J-#fQ5Dq6~tui8w1BmoaIz#mKz-q2w*|@_9Dq*kJbyi;iglM5_;tC5tyHzB&uGUGUWc(n{JfqlK_qq;WV6j$?7`Zb11>(0Qt}voxCE$Q37*L+%qtpKEW#HQ_9mC@XT^=m?Y~M0U<cXh|JBJTx%qC*{kAoE_L*9M>M85YgUQCmg}?DaH8@i<9V+KUNV>$7Ggin#~bcmXt%H<$d#_rc1!M9d7STQT!B;$tPV3YZG)$nOG)V6T{leKuUtJZUJY+?D)#MGg-)MQkZ!GD#PfEblQ79bFejnzG0$S1>$FLwUr_Qm{QD|KNPcR%U?EcjcX_)S(?*k^v9kYs%^w{8SpO)gBoLF56uQ#<w>)kCy=ano(=2UFLtg@I||jHlV5p!bqG)HhQq0+K)m87d0~12Mt>cAkn+=SIrneocGvY~90Aa#a(m|dd!3D!D-CbrEI6sNhy^W--TRcn)0N*OqRXP5Fw4q7m4fgJxxT!NEZFOY*Sz=;B0A1{L+OoD!ctNXusZ~M@W^AC#OujLGm9-1Q6k?Lf(+0mNT5*P&RmNzupeAGMs)f}Z1zYUp%~N<%vykaGAdu=!Om6o0eHMLLfC2>)d;7W9@VGR`E7$C6N<XUpC}Sgx5btPYYm5@UNpEc;(k%y`@%Z`=LQ*c`b|kQv4UEh<(jfj#H_sU)K+WkC1TqqhF?iFpaL078i@R^_W(!!l-c$TdZ#Nal_oV7Gh?rPgcRUfHmf=Er<t53L46rSLI<br`W<a!#w1eZ6NsPL2IJOICQN4Jo(e5ocE}ZDZB33<mHIYWE&)yTVaxB`Hjz<8<RbRv)U6=o>JxfX3;D$yf`LRd;!l_iR%D4N7y&lk4wVH#$|zpOEwvcoz;P_baI{T6UT9Fd%eHE@-BGTQap7eMn75;SP1qs3E{jpmjh0H`979sf8v83n#})dz^1WvngUMtRAhFhHa|nBu_9t$8OT7NIsN_Yn8`kRVCTkrLXJ6<Z0^zo>iG@Br)%ZN1h)?f)Q14I*&2_&i25;WxjSV}pc`o%3t1}#;Wc3kr9jt**Vvbr<4Sox=_3EFj1(ac}*o7q&QYUBBJ!{`n$Z<Hrx20^PwgLp^-l0+7_>0wD?z$M`6ez@$;Qe822%}kp%xXBlkefE9#3Ql>kzYdy<Fx+k6l3?-)ot~PArky+b@I2Ovw&c53@eB<%uk`FBeWK1#tV_JP`OULTr6XCy39K1C}t-4eK=(8u`(1?K|u#y*i(sGvJNXGCyy%@`a9(681?>^V~ukW5|+K58AE(LT>2I)jaSFhsNfzp5K{*E9^8cj+7Bf)OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<OX!g<J2pE+{99v}xks?(x?ez{wEP@~i1cC|#E(19OKm*$qO%w)^NJK>&O^5ZEB$%OP-MKbL9k+8TbD$ckSho1J-LmWJ8*xO!Zu~QP{w%#vSf=n~o3r&y+B#-kdp1sR88$O^WGel&e&JQP@=ul+)$BNCI&%kBZ-SIr*(!E{*s3BTR{<Q(vZebVXDh-Q*pi(BkO2uTuoa2EbYFB6(VJdn0yLIR?r8$|lsSemYKYFRJBgv!@oeVLkdI?Ej%5mJ^UhVS(NkWG%DIO|j<a?AA66L3TUF$Qt>A*Z0#n!ffMS8700gqiU~IsW-z=MuQ>8z;)_Diw>(?*#l9wp;YC`^BjeUsaBU8GUeu6AY8>iT>t{Bm<Z`h;?c^MxfJhfKaJ7MC~Dd%RaQbjg%VUAszs?}vW=I2PG;Vh-XY`$5h^sC>VyXjtiIr3DdeP()d#6}a&ELLGImPm%R45O+jHNz^(bv%|BjJ2(V)t?^jtoN43pfapw)RP`aa>Bj$RmI!5h;GZ70`lZsjv^wS(@<!^nuYR}9Nm1`4aBJ1Q$22aCCkftj31<vyW<wq5(>4Y)G9QVmPhXG;zc(bkGhwzBsNnKJrLWe^=8xWWLBQCR0#4qVF!z%mOp#yZXVm2?goFXzN*9y%MZ+$KGV#=E_oBO-tB&K`2zYr&-0FpW5(5U(<?Wncf!(ca@0&DW<wBJAw83a$}-3z+~TM~{N?yT@+Q;!Ye8En$TK}N<6Vp`trsdizrQ{F(BIv%@bWz(Nk?fjA*!4*#Evb%#d@aqXhIK&`QC@wp*B>RA;*#(r(}qJh|{|a-8<EYf>x8qLxLKQ=0#ByE0VT-3JnbtC3-i`481t&m`<@J<AkNt4O5`e+#z}5qr}JCiOPU{S4sj&%Py;3?oH{9NSH9+Z_X}ib(y!GmvH1=KQj(ArxXSmWU#^mzy%BF))sTGdd>ljI2f_RS`+>gg&O@-!_eqYF7L_GBa#R!5hTZVr~5yliSTRapQ;>3^HY^dSZ49X#nc4{XMjM~7Zm}DbFEVrx_r?95EnYQ_f1YMwUug>%GxsI^&(@7<02uJG(D5I(+m`61r9y|ml!abWurlatX(kM3nNBk3&nv-0rb%eESp9SKhWT%++i{>Fquq*;z&k>7?w;l=*T%iB@57_0f`<9>a)Ml_=zLxQ<9@ef<~XcM<+;u;hDp*97#<`^1{&QfYRG|CCH)36ZDW^r&Er=&qsOShN75jpUIr)z?8P`W-ZfM&M-{tG?qK9w@qVO=I-S(F6Vr8rg2!eVOf`Dn#;Ow<FKnQce|XimbL9}H`5ryGK^^%r*T-*S7Qy|F2k7HFvjwxU92~JamHN^V;RFZjbYo>8kcq1IS%J;>o(oxY|HppP>kuwiQH)|Zx`z{y<Pk_XPvw3Vi{*z_Zbu&m=amDVDF*vVZk(}FUGFl01@%4!aCiA4hlhydoI8U@Ia=8G9Tl@6>Yspz~p64TcAWx-~xuPKk>Xto6gdDlozU%2ryJVLgyZR?zMv!9*ht|3l%oNzyfzFqJ<B<g>U~jE(|05OTik&f+`CFU2lPZQq}$by97yNXvDuw<GK!$fnmu_xNOtf##yXki+Pu?u=?*!yk;!Kh~4#ayUX3}cJv~0iIjNANn+t(NivR_y*rCx@0BJ`;&}Cnax67eQKKa>Ru4y(qeNN2z>W+Z^h)PY9A0zPHVllbZq|JIp;cuc|8->=uASYJ=g&{W9w!;g@^>}E?YnO3bVI$`V6}TBO>*>PKruAh7^a6U%TZNIDyjMt4dROEUqn_M+cZE!9eb5k?5-nLj(<W{|Nn_z4d<-etda9ub>_OlRHX58shD+^CU;$Kazf7@O>dk^qK>~<j-S_xIr%2tl+Eyf1@wjq5ZIyP(hL#xeY6~nC9VD9JoC==mceM{Xq=i;=_g3i%%*<VZEmL+%V9Y>>$BijDhjyq%8muC(|Q*47(osKS@;D<8<XeIOr`JgE=-|D^Ad?b8S^N4cI@))`p9&YN>$&?aZGFLf(KrzoX#|^?R#hjMTbX;5t#lD6s4Q9Ukq!mWt0C<p@HHfgZ(#1l-O{PjuZB*ln83Y2(3OZOR#E~;&7#+I!2|F)_eLSqqzw=G6wup<Bw!#>}2c_MHRco7$w()cq9qU1~pF_57WwFuhn&eu8rUDd)8Wk@SCbxYjd%2dM|#AjdMEaTkCBK!w*)2LINKZG+Q(6{dDZ?J$Cm0Hwu8_e`CM#fbAnNhcisVmR}rFg4FBcvURg&<$PHfrqs3N8eb&y>YQYLfMn){mGjnAjc*NyWmK&6zDzMGs`e{)ccb2WVHZis*XB7N?q*<1{&1>S9dI*osEos@nTw8Dr*+TDG0D25D*t)m6O&%V7Cs%5_YC29n<NN{isGM$qBzy5l-+yN&ok%kRqa^SoYVZQ#EZ`i`zVfz;pj1LzA5a?EK~oi=70Zo|Nb-4Y>oc*H@S=0{o86R-K4dx)9&G)Jauxit@*7Oc}jXAd*WA&g#TgTiEmH5=S!dee5ZdX-j(s^L)A~G`V)@U*@|c!ji<IMEQj;Kp06(ObA%@qq&lsAK^iX?QGW8%bJdWCu8T@?eTC#n<8(8M2*@`}aV}RAl&fJ~U0_+~jGi7y#pmbqF*Ph}Y+`10&Qitfm{?s6%NoOImocXrjNm~DCSaG#nF9{P;Nr3@U*5t54({D9>H!5Ph~-zl;@6C0Nv7gWh9C?rfVwV_4NkL^jg1PDb-ow{@*o-|Jr0qQ>mpSoi!s->PWWY6Rz(*VS2^1^u~7ke)2hgrd%=w0v`k;}%^b!U^P!LgfuculfQWp<K~9|59{Tr9Ijk70aohLdrcMw^S~TnV(C~<Rxw}(qhFyE7Q<CU_lzzJtrudW4svNVH35r+lS+m5$@RWR&5)XsKnilD+kgRD^RbPua<F+X(j3@W!q|Zxs3eQtY>q{sa>)$iUo*iFRglje~-eWomEpeNIqDqK(UddIt3DQ-SOg=@4Uy_40ED=^=n8Qk`9EA%&wC`NTRraWF!?46;N8WyX#C|^1Hp310zbi`LDSfB(>C^ud9UGaA#xyS7MPDy@X~YP9@e(#7Lu1pxaGHkpk|oQSKTS41Iy6cUFhIzq6pp?^hqkZK91HzNJ|UMW!@!`g1_>FKj7$O`YA_*RpfOm+hzF=8yBRo`khKQKU9_fQ1I}_YHthx(Kq$wp)3`JM#0xb<0E9+H#s~{`10i+cY8b<u$c<0zHejM|#u(HEDtw-UMji_TsBb*0xe$R?(F%<=$wG_DH|3EO4Lyk90)=^ifatAkFN`a;PPDyVGtF+6V^cSkYT3%{W>H$dtfE9-Glxs6$}OodL^fQ>7e+{incj;qSy4_16pFQ0ln`&)T}2vvbwq!G2NjIF)~hcnia-V}MAZkB=x&#&n((+{g_H(gN30Oguhy^frf=W({dr$~H5|{3b9Rks_Hs-iZP{9{I$zJ%-U{PYB!}1%$FRjERRL283I1!6fRKndG#m{@!~sL69As6uw;@Ly6Or>(ucCc`)tL1=zi$Mw@OB7u+=Lvznnu|o-&W+JiTw9UCNFX*>eYW+GBG{Vqu%2ljYx=P0kR&y0Xd_amsl_U!>73X*Go>Z<!@E&{z^6fvX1Yy*JD)t0(*>#(z4ZD=jX5pknzz`!XpDCpreByt_<72w+_3g7M$+1#<B~w!!*t&8(a6GVZy`0@!<#z5=_uS>rg=rGiaHz;cg0C5b_S70RkXmpeA78UM*ul!wEc$kg*OX+_1n7j)M+1crqLsA0<9A8XlPI5ApD@U_3*@a-m8Zdq)a8{YIs#)`3;C!;_JPkH#;3Hre^6y3LU!Il@sZO%(yba)hyFShc5wm>Y@;cWveKB#|if`dHnc_(r9o0z-u*-?SJc^&+YJ|AsykFN78HY{m`nkDFc!&mhQ4NY4$>GF$nRkdTd~!cL}>@Aabl_h`oOf0`^u{qPUd;@<JfsZ^1!!wa?s2N>8O2)cm}6qNy`0(C_!6BlIV7Y0z;MFVSS7L3qB1MCv(t-fL5IuRUHt%W48q_|r{uUuu77n#M><WCKSr1?<XN$&ZlIxqE}Tvc0HMrP!U43jgb6a*>o)BycrI)vS;uQqKs0?XKzUz=v7&RLmqu?Q-Ft0@mw$Zpnr6ury6_{|nZ$zu&+HQHO}3NwV~DgSAfm9O%7^}clSbI+_M2xJjaLm}Vbdo#YAM0C$y>Wd^_o9jtpsI*41x!714mz$*2^5x2~pT0e^2N@Z$U9^P?u~b%im(5*Q#;$d?%CUo~=ZAu$Y8AHfC9_SC!x`fzD0L3ANZ?#!51hTIB=#!8WCQ>d6aa%T03<+2CX$GRa>1yodsHM#lF3iyqu3~kQ#7X#Vn!JQ0|Ov15CjMS_Aeq)A2Mgn;2|x@2?+x}9b3?lrug0!#$v#Q<L!WWE7g*$lawDC>#G#I5rBA*bd+oUk1=7Ju*}D7%{cipES6T|`wkZD!$|7;|01PDp8|lsK%=0GpwS3)b&=};_>vUw8e_ASG+%3kR*T$!nc;ANZ503TcT!P=sGqdb$W19W5hR2JhZV4eg1hljfgFCvlf4RasXhG~cOG1Pc66m@T)bonpNS1?4HC|DvMK~p(gQv(0MKZ6GJJ>r*)l`L-*0I26lKasSVxhfj~w3LCGvom@HJ4UK6|Hk!DoeL*hJ#JEtJEm#c4D0D3^dbkwV7XbvwCpJ8R}^#k5)TaRg5VZA>Fm)?R@UGySp&!5~IL9L>fsx{zUDt+yeDuFllit_1y6{%3_@;pV}A1g#daAhrBHN6d`B<D}4QD>?@a!LbClC$bxEbQ!y763V6W2}u*eynJPwErqr8P1f>28&p=8)=&Zfwu#j9DIJ}O$tXahI$z>c69Pq4p?nsGk8}tiFS#;*k`_lol)Lc#ilgY>%K9+>VL?e$x|dhb22D|kYlJ7u+du`{6*wMrDB9=|86N^(|2_`@#+uerxac0E+=Kzc=J0Ll^EiQxg17}4t~`8>j3#cWWI!5p-lr<ra+!Q2BKm7yUC+%2V>r{yg?I<ZkO9yMVSHn%M$=m)L7C-YfKa0j&yT3DEunBi&o_}1?<%(6<8eI^z@E4DgRSmQbH&VQ<{{%~9jlzNvmls<BQuMuv#JgFh7%;~1wmbzLBR90R0yX}3b4!sy{)+{<mf#W$FhY(Ru+`Zs9TqB#H!S#BT08uGzfVwWfKUP_~Hh7qx>#~Lqe=?ngHr^ptOA`lBU1n3)9%u;H%(d6zO8%TCH@^C3v7Qq1S47%~^J#n2>H(v*(0JJ|QuJRF^xJu-AlmdD5BV(azp=uSN<RH^drbCjzS+NHrt%A-0-x<8|J6L7Nu@X#0Qy%sQA8Fa+v+Pbe|v@QBG+hbaRUI2^g^p%37(gwNtlmn-F=`dfxdMD+)vcPnuuY9)zQ3(D#{95Rh{*ct#N`m|ZRgDcBX{Z^-+iIE_8ye}oO>e!oP3>_%+8Nw2o=R0q0>bT4$e{%8ljKFnYG`+R&*TezQgiol>Q04<79_*>>r1DU|Q=E7N`G1TUFeFNZJoLwhW=z2AmX6w%fUtzY^q}KJW@*y=E6)@>G8Oisc&V~Hssk!WqRxIoPbktsm*h1sFnYw<0r4I;pYS@P0L75tbVoMd-N2D#YB`HUTCdJqPw}VVSLRI;uI^hK-E+DB_^=OWtk~lT`!YP-?OInx0F#4`^<gL=79S8{o&@m>4<;%+npB8ZFW$^YCc-lbnb|qdSuiDR1Hc6kyV;12U2K)f|Jf3jF3bS%a{GDq=xiPZngj!h)FN?~P91`CkJayNTj7Y5Dk8_1n-@HDATq>r?)uPVil_5b(uUxewPfc;y-GazR97?Z=|6#Kpmr^2{K>w1ZVuv+^q~#wAk6}Ap43|)=6%m^VLSF0AhtJ%ncJdj7BvU1#c9DHPlQ%_tk>m!UU=x71_91bPl)HmaM1iGrKQ4ZNom>6v!fOeYw6G-<l9WVFT$k&z=PpHGjvsr#4QJO@To}r=V2Wb-NyPEdWh>I!sDr%1|uh#a5&>qSksdSUO;0rd^SEv0LiX`IKxzof}ED*<155r^$F-EoYX^y&NR{ogr)i`c|`WOlPo=iN6{4p9@`dQTl{4R3}J!|Hk|2hA_2al^prpllLa&?f1PmFrtisQ8E<V5H)<CAv}g@iXtT9t%il=IHxpjasY&f+KG6wTIKy8%u=0W;)cB$2H<|Ap#$+4JrHu!_m;?nTOol{4_KH;%IbFLc6rK{J^IMejyWbO=7@qUg9t8D9r|;AC^JWJAt9=AxYaX3U9|${-*EixUeyfczT=PxkPx04k(kxz?x{|A8R;`7E#;sjZB~Aes(%qk96(r~d<kv~jATQd)HkX+E^Sr-AzHoUUzy)q_W;L@UqaSS-Ub_yXWTl{{I>~#f5W^#8_ZAS7cmVFm1Iajzw0{awLA-Ej!{&Gyv=hQG9z4TpyRJu*XrfTnyP(gPh`MgSwjh1b@QkE-1AWHRljFvt-cM-{h+cqz+Wf%e1w1yh1noEH7$V025P?1&Wj=IO$K}6%Y66V6)2q%_7g{9jHV!xJK;bf(i?8D<NnW<8k?0wfar`phm3e&z3oUk~Z*1|C+%vymP7H2)ShOck4kBhVpehbqjRvl*jRKWd1pqi;*p%uzDf}b@Af)(r5L2if$c1Mx4jZ9?yc@-amXJ|Rk^5AmeX@s_Cs8n>LTPfH^&=P-qnShI4~of|HhPB=oFOC8yogxBpwi;7Hxy`XH^cky2V-nzh2ZE4qbLMapgH>i*DO-fv>>mKOBDY*0wA)<kXWRT8?2~TccOiVRxgE6di95t@6{w)s8PrRYl|toPi4Otem$HWnPE9MSk6#!$+WFAjC|@9-lfS}<HQ7p+EM~%<e`<=N0KF4>jN|#Nr&u{!zo&|!fhI@&mWg(RbZ>oy$Gh^wu+w)=B%!|5Y&fu9)7_<)@d)<s+Co`!Ct<W@8*?kMaD(!I>^8DVS?(rjkFy5|9^a#*RNfk3g;W@or2xakg0pKopY5WvD;`7$Bv!RVa@{58qPKE`NAnd^GLT&3Hq+YKOGO@>1V(0A^i1u0#5W%InYI9iFuRmyE44Y-IvFANi)*8TJq1pvrh7QlI-=Bm#`R{I2^Ll#SPzPnoNEq-%T<w%6qreDIsZ?Rvn*N1OIDgth%N*2=ih#zOGg9S}qwUs1TWM1GxnvP4n8aEy;XofQX#8v4@4H!p1}N--trM;4xZTz@M;jq=w+50;iS)D(DQAvjbh5+Xr;T8l+(dZuR6}9f9pgO8`h#%UOX!J$|GMc?~D4K!CB(r~K;cQA8%-Xp%Qkfr=;Ujl?RX5BDh)$_=Q|tHLC5p-eZ4Q6kXe)fxs`Ns<PE4h6WML69mIx_s|!iRd{UoDz24%0VOKWI=1EP0x@ktY#!?PLz?P(cEwf8SQmKP^NPMc&?0b0+Ppr){>%j4s1lyaRHqkA>D#I@@4=$h@!!6gxzIm2Ga0DF60`-nM1dh$DjH&tX|5r&W=<Ak#UO!m(C*6eedewpf5VV8Rl;KOpfDZ?H|O&sP4^`h@U%KXr`0CWiOlC#HYx`Of&T3`xnS7Gt6<DB;V7!4l+WBU*4-Y1loj@tL6R2x%(;!s@wbi-To=hbFm0T^dm^<LF6~v(q5}o@OU95dN@Fw5qE4aCz9NY=jkQn45~@&Pw+;8!5|R6LsXa;MK;8ucKntFjFp@d_XL;ex2Fk;B?0NlZSa2DHk3y2I>X<DXCuQd+pjGYid;IF95PPOrSm(9(;(2?S$t$K+)9YR^irLE7=;Gau8=~){(XeR+wcseVb~==ew$?FLiEYe$s_)loBDnG*KM@CVH;ATtQG3#E+OcE_(J^d2sW1y@!-(!B#&nsHcklkK5V`V!OXI@8TY}Dd(73u!2j&%oWd_BdNtuc{+XAdRNS*##}dKJvsW=F%4vkO4cG$ai6A8}Q?f>b+yzeiQN;3v-Vq?ewW$CTp?g6P^WeL}QaKj_2ug2Qvyq_MOq~bT=9+sbxvw5r>;$o4+a#RemHwh;@L;h~bi$JeWwaPaG5_FkAwGy3OsED!Zu9hW!f1njqk1|g(0)4jx66;V34>4+qJn*CKex&PYTL-k_3Q%RL$pg*msgzw`vZN6p}wfn9&3|9oS=)A>}MAccn%P*{ld%gZhg{|8U%}(fyegcy2L&lPFpIJESs|j4w~p)$#2xVMc9(5m$9W62|s8zaxsa0ss{u#FBiEcj++12D1gaHBwh@&Uc_wr*5FpS&ErVU!>+Ad0hB4c^^HgetuT$t2mMhaG4JC=y-=n0NP)e|lG0)wcXl>6A}nd8z*uZOi222H8Dt}s;-QX%P}7!rNVX?se9*cMO}^US0b@R>7bySJ+RJ072#;C!T6M!GoDeh_S9FvoluS@jt?W9x7ut#i%GWo7<|N%ldEJ>-!OT$Q8q1uL2)^1tzbN`{u4!Z9wV?#|J&0pCeM)Uu4k+zsK|`7zj$+>${?55$*idK|Az*SIt{FpUF$uR<z?HbXLws0AjT@oHhl^znGAvA<nio8+11h#o+n_uu=Q8F$kKQA1raPLyPvLqG2{B4QTh8jKsgs>E07RE6ON0fM3i7qNl<enpZt-7UwXmYLkP^Tux5$7|f0gtNwlx-9M6|3+QV)iY`IsvS6=WdA3|0rR<aNBV^C|Uyz{~sJ*k&?w*LbE{xUXhNrS90cxLQLqUaTl%0Kh=DG9yLc0_K5oxLV@^+6C3R^${*0f5dgG<bdh94!ak|g+7x|I0m+rQERtm?i}m&l>#+b=+2!_ncs0?VF;mo5*^2k({1^oSN{q$2LbYd{(Y0!?}~;Nf0w8)0mc3`xd`YFPT1GyDOw#<#TYUG8;eLaL$_0W(H3I<uyrrpio=U1E`szULC^-;79-#KhBXD&zHR}CxO@U!`4W|niMD6i|4HH*zqx;msC#OcU`ScfI%4H~B+^h<d!4C>AO|>;4*wMrUn_Wlw*jZUddDyh(k)fgJY+pih@sx+E7Y@@6Xk#v<t1?)uio7>EybV=<AwyM>@irxXi!vbK@*}8925^OI4snTV6)$RPPX%mNn@_-%wCX(%!{o624vD7>MRdPRq_Pu6{qFtlC3lo71Ely^=FFW`6sq-KExEVU4Tuw$R`pU=6p~k{&NhM09(~MGnNP^=OUdb11HWP64>$SY^ZYEq2gCP5#pgY<*4eryZzFuUbk``?b&D7#o6&Hq|wLi+zH~$qDR-JOt}`c%=gPx@2NA1^^#9dN5)+PeUT5TA}8THNEEArWA$KDn4C%})-*(g+Y(hrA+`*Q0^n)JoweIVL=@E$K=;84TGO^Q%DwEaR0*3R$&j%Xt%?I^yqpN*w+>3(2G!so#eDVIC6JPT5*Md}sJZoiOwoL>9C~4Yf0tXnta;?gQWiaWN^T(xq)Qa|_K-nWj|uR5u^Q8CN2491^ZxWH(vuDb7weX(#&s_Dd`VQ`GwZm@_;J$roqYPSxL|JlpzBPTB9#wjwNK6r-wixQok6xKXL_U?3drLsEg9VAz#55D#S`7xp^c=YagB9U_tFewQyUnID%B7xl7P!T(y9UR8!~qD#Kr-HU#cCsUV6F6k3JA%o_jQ>wtqbFlm$Mdpcd6moEoI15MmW&f`34`ZqA))ioeY?i4t9P$!?Zm>WZSC<wLiXcXEId!YHXCKRfYWKu_qroa8-uQa82q9T}9Pb9dC^BC34dd#FYsfusON1RA>*j#|m0dW<74r<s%T354QFJnILqd5Os{K*$ZP0Prw)c6lDoH*5%x##o>`2T8|eTY=J_Yq<rkpTsh}RCyfvYG}D0SVwOs(-8e)A6J$qkU`TEpGBw7pnQ}D`QY@pDl-1(62+V4@C3ifBIiz<W$Gt&IxM;~!UK_R^uU9`{qBdc;D9}bA`7DYp*0b2d-50`4>OwdN_r;a{5%%z3aC=zU)<@uEVj6D0|>s9feKsA)i#>2%)XS;{O)2|D)inxnvFAolZ`O?+#RQoj5M}Tarv>bRG_F(+9mSB!E3mL`-Z!O_rzsfJ(yW$D@s?XzXsld@$KzjxVOX8&*l#6vZ^b!Y-f;c3lef9HhB!}!`n*>-?><GeK3!`Ohw+me6Qm;r7K^=X20%}TjOtkl(aE3)dNKOF@<!uPwRtj(|pyqJj&l@nA8v+MS)_PXQ^3c+Txf!e<!*(fbrch-`?ac!k-${kzZ}|O~tY00}FVscO4Cy4A#m3J{6obUW7EUB3ouIvc!gouWbUdgblg7H&LC6ZgiA{8x~?viBphr-fg_@%pgG@h+rx|g>`ia4uEjw;?gl;^D0XF>jW5(s5=hQOca}ZvsnX9(-v{VNI_Pm;y>Y2bmr!%%i!CuH~u||vri*S{!i_QWJ=)*H6Q|X#J9UBiZMrwock=6Z_56bC`o6Eq>!d3mq;aE+bryIt~hH9&OfUcyV+euD7g-l>;_uHb*gZOs_5*kWd^WU$|KB`2M5T4zA^8l`7A7<*HuHz5Z9D^skX3cs<^$6?_pi$6^EvALv?TOx5OKsgdw9vC`yd-iTB_q#kdgX^&3w9@o=W?cWL@aBegGlYwU6y!Z-Q%5%H^05$c*A+3AIY;9IRobad=vpsLXQVA^z6!e=ER!x7qbM{zffJJOQfY3e*tQL5vGOCc6C>dFX+ckZ|z@>`?iN?=^(TCj@^69z=PRfWSob1~-$PJBZqKz|sdGNMarf#L#$cuL8}HkH!=ma*buiy#6oVa1i9%Z0Zhu`QN>Et%oMN9tK~+-YA3de}^&i*;9vY>w5n8YEvZOcQbAWAL^ptqmxE1`D&cD4D$Xku|`o&tODl9WsNl3C>^)CBbPE8QEr*6WO&~$pZpf8A6_(tdBUwXzM7%sh}l?4x8_^r}9<o?Xcv|bUHp~Od~rOwDz#>>eMg887V`D8plmJtn?k<`IX-za&|7f{iexa_NGTlZ-Pu<^O&5Jp?&B%UKl@e#xw1@^FpmzN_2fsW6wsOLT%Y{@R|eXBCH&(n^pz1pR?EzY>fgx>i{c9YM*|QF;{6rX2GmNu67^&WFtSzOH6LK3vqkCZ}e;Lv9p#_4vA_m{-kde4&;$@YCw{prHzOL99o9}Q-#&Ra#i%5T}%ee&V{z>9BlCD8={a!upP0szf{*$;0zYXlq<4}POTgJw^-m>z?5{Z-S<SwnVYM5L|hkCqWXZQr|t-;eO$_zVxtZ|ND=*55YL*lQOoOlOQ1@4n`zG93?)qACjgRcVNKc8$}%Fx%<uqpV{pqHJqv6|b;;DdI{w33(vBEceFlEwQGsk^=M5D*oU{S_rV*ZY#XXr?y_F524vd+_hLp?YJlrm^d_!s2R?Kzm`Ssc!W4-~@_DuVudie|xQYfA2Bb|bVA9ku2|G!+4?=M@5nCe<u>sdr_N&%y4{{+7%<_uusijqz0Je7vJ`~D{hI(}R=`A0My&u>t}`kNp=$>-Y%BrYy8-{{KM^~rbEfrbpPdhcA5y>*1h^oe849q3ES%k@|jZYM8_3R!?1`5gN?I8YLUXQ{6n)nG6h>}6mVRn72zU<z<EO`V$y2KVM2k^KSz=Q?SgcikdO<G{rEvLgc9X`6mGtQ)mn%RS*x1uC22VnV-W`1k|I73WTNP9<!;&rCuCS=+QJ^`@F5;u-1E0>D;AU#clo)M8&#g}nah%@@Gxg`a)QHlypAJ<0WaQdy#u$ntGQd0OQIh!hWbT^$^GEVZHc%oOqqe9b<n%`hjvBu@v^C5tIU6efLi^^Au5pA3Rek11L+Quii1JmW^0`p<|F5I<LON94NSyB#%xK7C*R3B+q@l%C|aOuPMReHsy{#N%d3mZ!1*5EvLamle$I1SZ}LJWlM)OHeEgt;O}_CrL=w*`&Cu*=fIohDI2sGl7<^dwX!hQ6gXUdy?xzHfOy$NhzOht5t)3WECbvYKIqvL*pOnzDUMob36BgP=ka~!VzZZS+L>%EAejukR*oEh(6`jp#cR&3`kR8X!Y&bVK2#c6`?E)nnkDyl^I+l^uY`xXftAXhtu@6d=dWqM}ujGbRvRWKscRAWU}Cp#!Yd#Jz*^4e`q*~aVpkuG_vc>wz3hTjl&YTCI_AkY>Q#SL(WfPuW=r_2K6M(VW8QQa^1_!&#4UZy&$+R%V|iK!<9t<%?+q%l*mLy6eF@wlx>gJjS)CaX%m2OC@?h<O&+2!_3Urp*RwjdXjf&eYsQM~l{h8mGk)-lVRKiq9^FVk@1rfdyXM<}?Omsh%lMuW1KWyC6G0f34P5_r*h9*UKt;KdawCZxn*F-+*Rrd0AT@yatg3x?2x1{H*W68hKNLu$&;+@`q{N7W2`{1X-1oM8SeVaPPS}suWX<K%fZRD&n6AyK;_Gcb$?sfg8rhDocLkKh4rCC7j!rwVCR{l~jWUiY1dc$yicD=5f7Muo0(C0?H5y<EVl6^H1=90q4MnEq|CA<O3eUeE{NV1eoL%y&7WU_zt|62zPWtZ}%|fCm0bJ~cWj<6k&CmV%7aokuU?WPIK=})G!T&3;dKRsb^o)l-u$N?~1d;)3M$~6cdL<&ig5G|>HK&d@jR=m9zg8?R`k}cJ5$QY*)4|S9`NsA<4;FqwqbIAoiUzZPo4v&es;WHkfb&(?%w!*JGc9kfQHx=XQNpCmt@W>Aw?OhH_yvhT0Q&ASjHDS?b|Iz3$2c2TJ6Kv5KxGK$j{AUbU_V#g6hS{5dHk0z&*vg@$;)`Rl+VOm_a5f8O^qCe{EI1jD0uyH%Zp^8qKD`zxtgpK@=4zi#G4GLA3&(1=j4e(Xzqz3_b>^&m0$JUD7HQxGv9Z`zMoABvm!qVfL<IjSFQj?k9+>sB!^PBHElkoJ@?iP?c5lb52=Sff@IQ%lh0Cp(u5Iq5e_WfzwtU<qXUf1!B@3coDF7I*1C&pLlfv7bN2D-E}@y>)=_JIsUvBa%Il_Ms}%Zt&`Y5rvZaa|g%BM@)fpll{3lltj`|u$(WE;KDRp?&>59>^q3UrG6he4PG~i7giA{|+79Q+E94ydXa7z4~q<NT5zK*<`3~48PJmqJ~VJ5Q)A<$r92E-HN*XZM%cefok2PWuy%k2vs!hobVU&oM4xV*uTN=fZ>ZF~jW6d7i4<);Woli|@A7`sjv{gU<R;DQ#X2ZoF9=th^7qzzb*Tw&5!g=TL5Jdrt#j$jL&jcvIsnlJSDb0ryPrVxHgbhCO0h?9N(rRQn7gPdvVLuCXHVtEqcKx@%qPpcMOVkeTvQe<X!v31i0w`C#%Uo(B!yanat!|}Jr7naKa)k*wHF4KiY#kqNeYHWnOMm^yX#3F<S_Yd=H1He31l8hPPu*z$>&H#m9k#oOX)p7M)2r$5vFSpz|iB?D(^psb!Y%FkkXqu=lY%YG(<%K4k0}+#>5nKj2ZMRtgpd}$tqpt<FUPu+N9-0Gq4M}^OSA-Oqf>LYQKn=6G{c!K_VQ29ytW;v?o3#x|?`yd(EZ3Wyfagewd)mMugdWJXjB;p5vL68M+~cHs3o4?+u?$b5E1hITZh-mvdJuOczS<`i;?HQ0B&E5o(D_ohln^8=(|f2s&v73GpXh>(1?s4h*r6LYod7`siV@-uC!rUAK{SW{lgy@s$Ey9aGt^nqTj7*KzC`j$W62Dw{V}7FD9nx4iIZ)V!STy~=7dLP4|TlyqYHrv^h@!weJ<Bm8y@~xh5ZrGs^1{U*9nWjt72x5(SX3x83_avjU3Iho%;DErlW5Zp)OY-uH{o+=#Y7ajA9WA<jLZH`C@Ijc{e!zIbSW<t~w(#@(FIE5mkBxXY4Z&QkSs=r{sq78|0Vx1rledX@rDG=UF-dFiYW0S+Rj(7=e-{3e_0VF{ZiDoG$Pjb4MhQ6Q^U>Ns;>7+4~D)_i3f-ZPMY<MFLnl$gs$RzNCcKG1N!#98SpK|A~@O1z8Q01?z&H&pEuLhng$qFeD(Jm2n6wUD)}df$dBOC1&vhiLhP`;u{W+HzZZ-D}M}8h2yt84VrLUC|K7Wv_|lk3+~q$WApsJ5dPVX{^@(Y0=D%UWFoU2z(Tx5g0x#VR(v%vO#%ubD6&;SUkNMuS-at=<5x}6Z*1h4;~3*$p6SxDrhH~xlI=}(*8pAk46UM2e_C9o<Q7Xe)UOU2-vqm8>N1#p>zl4av!_}FZFJx+1K|sx?yUTvwfN{t-ToUX;N<8(0b~|G)ba>RF0Ax@-#R*q^&c4U1!2~l@lHKqaM!@w>bP^hZ3i(bxqvPe4MUtEjC@Lf12LZ%$^Xn!q%faD&S3S)gI(!`b$95RqBmc!2uBAo`IwmFNc~*IYu?eAooK?I2v>7uaJcHb)N?=p5_5ugCg7D1Ep+0@VrT(A3QAZDF-rve)pYxs-7}ACbYO;&WMN8`O9oLURRj|&FN00!Hv|MYs=J}$H*{bOp1V<34)JQ{)emd|G>C}v5Q;#wUXC%c9=Jw5ulSxjM8yX2pq(&}|Ask2{zaUGUZMk3b>JQ{&>N{p_9N?E_W+p${0snT^Eab>(8f7ztK`_Bmba^Sjw?)kw}gxxgJ?g1>ux9eM{XeMuR<u@j!pYeZn?aZ!Lie%m0fh(oetecH1?eN%m$sC&bUZOo+UvR*2B{!todFTpCQt-4+dta#gbbm{Z#?*U}$5Isyh6;xWl#CoejjUIwk;v7v5a}F=i+}5nST3-j@$)`k>rfG~wp|q2I83Gu)B%Syq=<*zK&c2OCUlb@h_ogQ`&j@Y+H(WWL_ZcTJg+{PAA=VSlI&#Lb@@a0ycg0eBg6C%jO=ky>HjD)pv%K_C=q2Kxr7G!Z4pebsWml~8W`0Ri+kA|sRW6G1V;6t~4aF{|s=$|Pti!FqhVQ;{#jPdwaVMgE8l*gHo>UdrD3rZ^aY?yHeM34<1Z@cjm+Y>4y#ufdRAT)8b05O~0h$CNK4ncWf@dkp<1Yh6Z**Do?P!~EO0>~${&sTii^UMPAN$#KhWpUV$;qBq>Gl<lurNlIS%Dm)n<p_A?`UoQB|4~ONhLYpp6PtF6M^GVt_-TcJMc5SqCm$x`Ij$OJAe2fqraw0Q$wqrbqp5}xF78ZXLX-M6WGm({6J#?0ltS20Snu(AkQeMK_3~-l_r-lKzPzob)A&Vwpyk2;Pr$t&9b#h3{Lsmnsy@m=fxNTf>&GDTuUxWCGDfyrg(6<eWLGS_i;$HNr5Vc51!aZMB9GQlLFc4nR&0*gRFY?Fyv`6e{o(OH4osaisj6rNkfD{O9_MV<6e^4%K?e+t{8$NhrDibF#OiuNdO|AQd`$pNC;3jv;h?bfvy_r8E(IB{Rz16pt%091##E(`Y({0hh2{)K(<?R{ak$39mh(0JmUGZAmtt7#c;2X8rgtGoC)4&&eU$ljSwvIS($@b%d>!s{lbm|mcpqz<faBd=cJd!c0g1eMN?(k&i;9Mjuq}WLM_*?BmwGi3}h+2W=s5kgYLi40$Sb@+&l`Ot|FnJ5Zl^jf2uWSuKFPmt~4vZUx-3IvcEtCr+mFS5Itvv_S!&`z17GTHNb(4icD9Y!K>;sb3;)w%+5~ukY*zQ&wM*j&(-Qh+98#Y*DHeKYR6hW-Ao+6bGZ6#gChk5Z|hLn);DF%U|rP_NUSATNd|GDrWGut#BWPyZP`T$tq1a<6MM*l#rNbo@i+3DX$0j};@X!zIkb^q}VtxewFUuu%lPQzfh1uU^Ee*jv>Ln_e{UJvCr`V$>y!OGN%OFHuib4Ci-9L1uGvVL<w4Sxq{5fShVouObfBqoPeUpc}!klTiW*WkDALanW0Y!;b!H9DQdg#<p@!`>S-=1KsM@FwF%Usopc+neYO<t-dC-EA=z5kbW+Lhw#*1Xz(0lENxI?5<GJd8lrYE0lwbS`E6hcyOfVDnjWYG4Tnpo1;1(UFplEZv%S!M7MVkac<HQ_I#>32$rT;C}mvr1#r8U1TNS7ixU)^rlsyTN(^!>Erh}B=<729*TUS2<w=da@N$lB#`|7yMei7(SerUsIC+bQ1<JmUE!7UkV5v9(ZvmBICO4YyAbH0-qylNJq-3Pzd}B^I8wO|FH&^5Ne^-vK9!m+)nMrkc3r%uu$};0Daa%{qVD-krDQ?5lqDw@{C;VxLeJRl3sJ*IV?~#tLhKjN2CtIP-fquV|dWi4kR5HZFgdyePr81kKxE+G{zfPQ0ZBRQOq7j@Ul;&#iTzDJ19)HR{wLi2x2`*C<fbcpu(ebF}kO|)Wgp!D<Kq21ycPXAU^#kk!dKgXC&0RfmBPln|9jBC}kQ&x0tJAm}*c_?Wx4z|}6nf&;y(0Fm@p?TUD@DK58^QY{XT(tOahJtPbywvNwsL3t(tx!GPu@5d#|srw1FpyNHK2YXSr;jvt^YbWF~@neHO;;Vnp#J?)Ad|gx4_`g{B5KG%EcPhDcq_hBJ>PF1<JSonfEym;qQR#DDt_n07qs&BJl)F$|%U02fTcWsffPLQ0bYJ^4vlFX~Wn<&d%<=PMYCD9-<|=nP;CsQ@mU|78{%%Bgf`v+X!&@REoqyEH=2PE~Sy8Td=iZ1upjCP`im<CC*x&Hx<>I0SrfrW6m75bGNQa-cy*6vICuJmrA95i0|vVkBr6&M5K=2!?;zu#G2oT#|5R39b90NsXCI%1NYn~oGHgPR?+?|!->}Bz9@9rzOQa};nUsq!5t0H@G;+k!!)UVtTKC|VNh6(x}6{ioV`S~5knM&H3WC%S-+!1u?R6Tjid(T3uIhH4w*j`N-%=vLXHjSHq|Z>1KG>G+C10Ss1g)xQ9R4{FT};@pg2QX>KMq=fv7YmF+9oKuN!?UrZnCbfm&>ECC_}7ue%tEHRap!Ziv}M(vak=zrwCF<SH+r*Sv>d4eS|7jZ_!5cbk2$x``EgQ+SUjWGRLW1G$<Bx#k$K<?&GT$H3|{^09aKZ9-Z<9H%l|Y3UHEJ2wpk!a)AU{W95M+f?p=BoZjd*1K?rcqo-vWn<#E{C@siHT#RxY6=nwaOB4^m_+>eG)s*G!XIYJ8bu!!iAbz3Pz2mKNbM3I54S8rg=BiUBhfLAH50&yM{nQ(!D#sc%{ya$I%mm1|F;;QWS}8bd{i_m8+j#-D3{7oR_|6FIED$bIy^APl^$}BGQE>2g+UGci|<_r`HWc$mYo`RUD4hhimk=%<4)xXB&pey-%(^ocyN6RabB`#d$-Dx7aY6p`HiTR%~IBs&Y%!x`6gcu;rw1`DX~RNyR55I1h`!>)!INY;jz`mw#|3agH#0)nQB%Ceoen@u$>+Ms<`WbgF=2{HI#`bZ!6LQSG<-pV95$!7E<rp+-lKL1`T#4Pc2ZUEE9dMA~qJM*cngI_y`DRJI%gB%f^tL_rbO7F-#6o*ofWOi-EvH6w020c^i<n_?b2$eKQ-@wNcE)40$3vgdH^3&e$n!6R5aIXCC9?3l7yX56#e)lbQrm0${l~U^94ismmHMD=yK?PCes?hnHQIyJ(UnYU1LV?wuVfj5c~QjKJyVehcfXv|PaW-ig*R${-CLpsow4=|3&H7KMu)J~LE<2V*2OnqedfAwQe&Y}A86*PgbzL*J5_;tBXyf@oEcQ0*l0AYi07NcL6B<FG^|Bj~IyUX=#lrDrJMMUY!w9PzBuw8llt7fnjC%x<{UwsS%mEGbh2=A&a2+(tmUtE;S<3S^AW#8REFpzs@Zv5DlW&c5phxKdoYS;m^IRJAM7hIMFyjT$NL&>~OhF#VUECEqyR)t*}TocnB_JrDxUB$d#}WHZF@7LcsN@*#_;Ujo!kc%y-TG!8m>tZ5p{DABYWx|X?2z6jcv6dIoHjrR|px@$;!sFN6;S8Ox8-84EhdOlbCTd09uQWAxt--D;6weAAP4g=F08GbAwAVFN~OT8gW-M5D;482!mP!(ol{R2KTQDuE`EN6dD6J|AZ{&Hhqgb;~f6UWP3V1vj1$if$34P7grerkeF+<ib_gEF_Iw;Pq)c1KrB7TS{WC$7Afpeqc}(*K=!_XuW1t0q&OE^jx4v@43t9U4z9iU`dsn@jUL8l8OG7Qt;z{$xj>h@tUXbe*Ib$0Fb))6!M&Xf3T0QWULQWmkLB)szTD7EW(%hh~OxpO|ra6EY`>@UjeZH$mn;O@*5Jz~2zTZ>8R^<U60n0s;*j&e9|RnZoG6bovnA7;t!<q$}?~R2rein^)BxL-62+Pgw|BUUId%1jOsJbv9>a5Ih?^f(7N6oOGT((5K5~xa+3Cf(evF;Xn{sA;1xdMuDx`@mpsQOf744v!A~3rFWbIfl1Z59n`tkUvOAZf3B6i<c(M$Vi?d?d<NiW(|AjtrhNQ%CfAf|reCF^&;D~@s<=7xguCqitkPDD&hXNzSDyQ^fSqY&0h3e;0&=lRiqK+`6<P^?)R(|k?h0nZ9td@evR3?c@N5$1CaEd3BsWsg1QDL3Q#jMyIHjtz3pDk@OW%~(xMvYdL)7FVqRQGQYj)qr6cDF0*VNRYd4!p&*Lgsa>Q%wR_n$?yU&z7a&{GyQUZXA4z#ONaLPxni3qq{q_tfo{6Vd^tD4;~JL2AnitWOuwu5+}H<5+uba+>(^eM_N`9wY1#k~i6h<im(<tmn1w&ycb?kIhCpd{$QQ_yw`ig^&(Ve!=IVUX=Up*f>Is7qX`ZD_gDb?VbsjqoxYUnC+SxnmmKZ{i{v?sE5!lpgj@A9@a0Cqwa$CpDBgJ`a#?i#(6ve696hen*R|Yn4q{$Sf4*}ZOS^#A%MT@I#I^?vIGAryE6f+#c^Um*&4$amk%ZNz7H#<p1E*}KU($`dNfp~upB7L^h!5L3;|-Xx&ew-QHH(t<UqVO>8{2i6dc#qAx1KUn8@$DNV>|}DTOZM0o;cu9O`;n!$mH|_J30;pGk;NMLNq3njw4LNaXONSQX*CNxBxHvl9V2gP#yU#U};~VuU^ty26ik-@!;aR}GW2kQ#Utk2+CKdcQ_5lPFwMx;7GHm!Tl7Ki%!7u6>u37aYp3hYUw`3|lZ=NA$!WtjkE}Gtw(`X~Jjx2)9K3M*OG)BM*p(RC4sQCqIDRYbo19-(XXrLv2cfudbW)ht1_Ih#h^JlAMX$g|xRyOSEut8L9tC%T7r^nhDB&G?Qu4tHA>n58iJ7s`iT1l1)h%i)za=igNb`&Dl7Y5eyd-5q~yx(jvoCjrG}<!JB-(wIKl(++n3$mhx<5e6lHGv5f@AWIC8otFc8qgr!i1CBpck>x98(WX*2fRiT*gsFynzcq~Q$9pp&UnEIQhQ;){;%`cHjqdoIv1;?wOG+uBng29(_{kVSU?~vWtV{gb}CqribI!=$ztFHeW-zXLs^6+_^S20EzgXV3bj#izzryjDl^4@J6hMym2CPo51g7im%B767jjU+xj7^Y%jA`Po7)xxWMSq6#IrLcjt)c2JO=S4tTnKp^67E^?jO`af-lQIJ1U?jae#7fF@faGsU_0E@5-BJ1EF1Qm5#xDC6`TPJO4^ccX#f&B7)Ll8`ql{2w>uhlGhjrH#P^z<F(y_jLWUhP}ReqZ*30<xDC=WN+_PWB0=pBVuB1BdJ#5+VE(l1B?9ncBds}XMo3RJbHbb0(@R?f(ou=w^8+nPPJrl*#x@uy9zi{=`Rz7nH~2XL=0Xk<_l2#=aqa2~+q_flfRhEPcF5Z?9<<xtkuN+E{1Ouhvsllc@$l9?>Gliel|-J9^>@ltqPiVn5`Kar<lRnEO{>tSDP3eDxN>pAjYdx&+>+{|@1E+OZC0Vb&tS&NJm(xDXf*iKM)%=(-MPFzfxvPYDp4l7MuT#IaYpe!9@TP(QG;Pouvf)vCn*-acP){>#=ND6&7wfT1<v1o7@%b?pXhfx_T<2E<y56aP{jK43MIx81J{0KuaIEL{PE-3}ZG5W^Avb)m}@FoXG&Fj<FUw@_IZc=#cNmvTU&T{bB>YIPx?Z#b=%)l&HshY0VCn?!V1FZsAaWPR1Yy>!rDC}fz07eZ(NInrky<$@Ohx~1=a4)UHr}VUZ1h}9YdW|sZn#Nhlu#mpRkg<phFc+~93Xq9Z0v%=FQn=!+5Z61CB1nc%_Y<xYtf#~0Uud~f-<_}KpS`)lC`f9?h#TV)?{^m5%2fX07O6T&<h}Nx+1lK0+P`M|GS;#~>93@^e;vpr_ENQ?<VOgk=H3oW2hN->xhkp)S1z-Zpm+5BRy!m*H8(bc?xx1EPc`?EG@V3K_g}g}Q9sVo1VSYn7qCVc8CvN+_AM6_ZbtO%v9ACUZh!;5;~+)x|Irybc2<AI1=xk^>Ma=x5w}1n)eIb>a&M{lvjCs@e)HP;&)s-zjgra;Rjk~Kl~H~zn0erNOEU2)3>Kv@cykvsEet)N9b(rJKt#%S@0Hoo<KxzRH(0u`iCFB_nq7U!r7<9ya%eb1(Fbvfb*y8-a9neEEDmsk6*e>=erg~HAnG-pB~}K41OTqpFQ9dde*vNQl3^0TGZme$E#L-05LjIwC%Grkg>I--Wr-RH@`<ITLGyjv&heR1j_x&WB~S;tCT{7C2te|1U0O!a?I+BxJuNPll3H<bZiJI?)m#M#YHl-D)JC70{A=;Hy3xu##$?%jpc-+b@*%@c1>t#g*eL#x9N;jGO7~$Y06mU)syU@TFmpKtq9g4wqh0qCWU5S^wE?^s-!W+ZwqY;Yu_cF)(B3AZcBh~zffyN``CI_+4eyAaZINjs401=LdDd}>6+xs0!0dw>UHYvwQPX8`@ao@{Yi>c$o$81Qepv}jwdA9+!1Q=+Et<2=z$Bi#%S(kOwAGhbJKGh?1qe%_1a*9Jv3w^-gh)C@+2*Ty$;EG!tz?4NLZNjB+dutDCzZ=>JP{sY&53AO@9TQBAfBX%wo(%#NU@$FO=u{)x;U8&mpwLlV2AAeq}?NGN^2WVCtc_2Bw<&3qctFM=t_43i3<)Uu;}7o8+CpH4`m8QT*V4T9%jJd!6<Oue~h^ledR$9_lFvf68Ec6^nRbmd=ABfUp1#v^7N=sRAFsYotxyh?`NONI6##}8Cf0SQ<5e=y&%;zsVa|XuX3C9Xp6=0pH43E-#h)QqBJ|PTY_RSNNy*2azNXcaZF~k%YH16%J~Ggm{Iq$OBtmw-TeWZ>2+DhP&SMJEjjGE+PCToLid0}p<4c&#!f3i?}&f@!;}*o83@0A_`tVYeQC>|)cG_<KsX>8p^v263G=6Aft=-qyI^{Wjqjmf6EF$RRy`=0PVE5Zczo2<>OqhP2YGh`#_*?JK)E3=7SNvyG*!9^HK<|Y%p5kMOA}Qmqg>q@gZ_|xs@^;?ubp{|GtLFEwA%rU44QqFgo?UtzEHkUT%_yINnA~d8UG!dE^}D|B^c43gS?>)+fw2NA+kQ_Ws$fVp!CN*2bY)dqc1>RsJzUU9Ddr0@FpFm_VGdje_?3@c-={v7~#+hpw?UYk;_#Li%q-FV5(`Da5hP=CQ5O(!qpdXolmut!tcmUWE>=MfQl<GjRj(^L@=~0(}GQQwzqK;P9-Z=5@zG9Es~5MBCgNJ_uAkdkIdj<P@A*7_##sV%?H^E1?|A%GpNf}r$-;n?S8~PJ-CQIjs@L)0WXlH5Vd+Mxx0Rf&hOM&iSb+jTmRpXp;zo*a<JDacSO=~5bY0ol}nlFR|^^2pl?!7@2#2c#G3yR^j&NG@a`!uySV&Llcb9|ssCeyitXPhJeB%5Orh@*^He|664j6-^0#1E8q`#a!rsoHi*Zp6`!XlZ1f4IabEfM~-%AEaCa^39x?T^dm^Fc_(|%w;x^8-Uhqm`q#gL>8Cs=aUFB?Z3aDcLuG<K(>7Nxkz!KUNF^a7GZaa#iuyUR!c?)sm?Jj|ZVISY>*mNXW?Ug~8kbQNBp9ifciQ(HpaPz36PbWCOsMc5RDy!6<!;IePBBw>XZC1P7KgIFy96ZJ?b^lnD<(oMXLOuLjW$`L$)2cz@3Uhj9%KNNMtNOUTdre4w7cpT(7sckb_D>?I#p>F7Gw}t_P(;AVq<Lsz6`juThl#q=<WJrJE;&roTn|X9Lk83vULeQ6|hJ6MQkOTQ?rH(B8EaC7LrR26JoU4wWMh=9PeEuF(UfE%3J=aylHUMQSc%5#kr4S}J$IZy%_s|KEwzRClxCXqzO}4r~xf+_$|NfpCeMSoGJwWAsM-#{~{g0}+i}XQ}Xb`mQTTb2+z)}l^<Z7GpBi!?-!9m6sWRvD3mfDCH(+|tCs$cDT0PRtPoySGUwe!X%1uHTQw&W!Z&x8x?4ARr;kS6#E7?MO?(NT-Pi7>gwixL6=7%;nrFlKu(#R&|k6F`x>XDu%IFSz_EX35|i!yWn=FgBdm!jwAybqbO#dS77*GYERb05cxHpCmt9^hPH0$5lCpe4WZM>g-QdXW4@?1<{Zat^Aik`l1#npgPi29Gx7+a=^IL0^(33y7Jisi_)gd98KU>ZiwTf1z^g}>SGekqP(|PE*oO2cL+#9IWQN!0)`f61~QCM&){5(?akAXJUd;k_97a_@>Y)HpzgZ;>47Yz>pnP0@Ai2T2s={Hfsp>zm?%f4#U^Wv#k1tgR&=7O_5RamG6Eqc{QEpxKHL}P5?k_Kx6`Cp-Y~W>3#i7sQlhM=@QDl(BT#%JJ4!nFeFRwyn6SPRvgAf6D5;IJ5o0N*iT!ir95LM^mP9jSs0aSc@GXudmtoYG#Ymw5VewjL5y#;TAaNaNCh~Lf3?@d#(1<t@YMxP0WB-_XyrnDm1YT9>KFN_k?$8466Lx~nb}mnEY=aO?L*!lOhK&lLWk4Sb^mKhj_yZb(d}^aMs(YJ8L>mR_t*>~Wnski8sm=06{5(8!a}=Yj*;XXkq9sK5jjHTZQ7t7ifZvsfz`Q>1!f_T#AfNj&>~`I>O=a&kivrek2y{RrqJ;EAA(7E!eit~Yy2so}aj;ekAigo9R1&VDkJbP5l9U*+sUb0MP~TIHOF|m4|5iuBLsPdGRb0giSmi3m*X`G(+3<1u(NKT8NroUe28Rlw51t-ShY~|ck-==D%Um%!BiPdMQ{m9*q?#VuGBMJ6)e&N(n$VdZx{vp6qykd)*m~gA@GMC`ymCur$S3pYdXm{9&Shq(TWHmlF$rfErARN4mI6@M7k%a`KRd3?6R4>iuG7TrvvAStQL?%;8)uCPc2#$h-LHO^kuPervT=isBfH*VXbA)^Lo>sBh3Q*#*&v{nbZP}KM3UH~`M$i0^0jJQwVg3RAwnonF$ey<8YSZs7Dw$aT?U?2YmaY&&d4rJ6xl|(*9iO<wzH&x$^{F+N7<L<c~r%R4MZ!*lG+p=3XUFXlB?(QHXE)g87g_|jQ+c|&xWf)?CYUb8l(;w(92kuz%jb7frtoYuQ0YtK}}lVbQtW&IhYfV#HoQQ{MBmx-yX_aQ%a942%PblXrOKESSuL3;xF=Yv2xkdalNyg3bvvHojKZr_(mKt<K;)VHlp40>U8dMN_|<Ds9c(?UoWhEx=qf@W+`kn-3!gc=*6jfk~SuV`cAXi`-YK*Iq<`QwY!eM%~?TBsObii#)qofFWqx2Og8G3r;?;Yi#<9cUyp@@=5z^gP~<Z8?N<u1=q0KC_ckE)q=o|KUb!mW(5#Q_8DJCRGx=>9prJYFGK(pG61$x;RSx6X8E<_3q=NNc{1C{CJ?~pcc4lymm^fkJICopB-?e1YX64W^1ux;V65CN=2<M%6N#4n8J8>RDXCm^8`k+R*dJisTLjkgrPLeFfFIwk%x7X4uwBE>bhCVw`L6kosB6vfq$mDA6P5V|ax=LX=Loil1tSsEb;pG$iaJ9=#5EEOoSOQ_{mx!NJ%go1^z|$S5Iu~16^lj%xMnkM&_gI>z^o$sCuk$t{jyY0Rh5clog<0Iu-X@r&@%nT-E2gQqe%|^~asqySh|Bo$3E55)X<_G}%p7$LU122EQl__PS^+@8>bK<1k>@!$x=&EG$%~J6H;8k>&eUh$9DXpA^Tcb3Ywx|b(84DA?Gf$w#r;x|y*w$#pjT1y>!6k-A&KiA%F&8fEp=^GP1>F*oLu4L9M4LDZ0s26#v?s6Px;b`rvRow1GaQ_tW(C72;VqTbmgfEz`ClGOv${7YkYxW4sH>6gp%OVV(u1}6|mS$a2^ac!yEprT5Welvc&<b=@b+MdfJh09>u)dHbJT;3!*27Ldzl@9%1M(A1kt^-F0!~affR(@z>>NHa&NQA<=oChx+@1c;bW6WF~yeE|Y13=jqpgO6a67Y*^YsI|}f79=gJS7Av;~n>7vth&n&x+zoeeQ5k-kU4VXvf#5@;WCo$s#fxt;4o4CqW0yhAjNnWr$A?Ff#%neLBf(VHrUl@gQ4$oJ1weHu2JbDm(;PM7GdseC>_b*oBvbMjc4GFLP&}lx;eMD#p)C@bYDj@XF1JHI`(-Px^z^>|=aaoO9kuV!lLlGSaYtO)x)N*X=Q}`|18S|Zl*xh6fDUuTM5H_UqAFTB$2U<)xd!@LqiTd)y0fFg6*bMAJASG3@@mNFQO8y@#EDL!N9tf&2VX^ji6opntTNVjqVMO>X8=hA&!AU>aHi&k;1D4+`#^>~n#Rl&j^R^$)lGxL!6iFM)p(G1CQ99h1+8*IGv|-#5uf?vUmudlZ|$tWvcfo1Oy(=@3!sVzT&idi#j4i8kd+Ji0nVjeJ+Z{iiqkqV$KxT|XqB8rL!1RquCDsA@0HrCk8Q8$XXJzB6HTYOc6h+#5m9pE5$^g=9iCkWCTIvrG>lX~<qzG-Wz6(u2c(_+Rd#^pvyYx<rD&LbI3Uzevc(^6BOd0=qu<{NS0seB)7$tZ%l^8Ite`d5{GnT6sL;8<L@-zQ*Ki1vQwZkFB@3_FS*FmRKJ*e?%-;QTgOWGsY)&}cM)lUw1X+nGt5U{%`mB4041Ii7w-8Bji*W7}Ife0MILHo5lmnry$GO4Q@=s=_SrG>~ES^fJr{XoE9H@s8vDvz|B17A*DfYvAM=`kpDKZW4q6BhP|2VStbIZm?ZDyqz4KSK^pNJwXXi|9&a0##_R60)1yf?BbrO6Bk7B$S%aOB27V%}GH(<<Z*<53+D_`N{g;=zjd`OI44c#)(RfuAh);S;-$=dNk{llCvn6Bq#3+0#`!W1DZ1-<YEl=KZE~_lXkeX^k0MlJNLnP==FXD6HW)_&UxTbcHQ^GDZ{B!Xg@_ZQkN(H)Lqt9yG4+lcM1mgPqhq2rS?YREbWc{h9B;1Do%+=-tCn-p2WEc%=F5{6AS4A#51;RqM`*#B)6<Z2k-D28t4ir<Nq_$Jr)g-?<*O)2_F0lM~REJ{HJoGJSmI!eNG;Ggpphtm2=7nrlEhB$^E~Ov>CU0cg((RPgUPw+5KLq#Yx`JeHKMIKpGZv?bqvqTGl2;Q?)<pZ->N6Nj6u48)x{LpS^!LXJh|@+Y913GKgVcEt(;jzxdjg$Gr+Sbm@Lek?<h#BvTO^>c#^vCmU;og=|Scg{X_;C0OGa|Ail1cPmz6m`4<TN2n#k2k5>FpI(o4Sndp(W;+{4t?{b!)ib#X;s6VZajiJ7Eat6=`1K7Cy2;nOPXkCKdFVbdn6|rps^#hk$ov_%AcD;rv=t}Vv>qM@4HHLveGUM+6N7O1xUukXiW4ma78C_b@yN8{n~FUO~7kD%p59eed~1wmr}}2lOn1$<hXI(G^nM8oIOYq6Dat&-N%i-?iMoeM@pWAkho^tD-L$LN&R+qZ>3PnOj(R_xV*<X*O&z`zD}R-o&KFQVg#WyEJN*FHf<Dpxq`uJ^OwdoywXfL3)4vnIi_{mf*pg~+*y)51fT}zk|%pz)kiTl_{S<81t>|df~*A@LOA({qR?rmMVMk2<O7toqL*^`-<RQzAs|hKg(Wyi=cr8^_g};j7hteC3>;ob@ACcG<yPRML!G39TcF$o+HokEdD=9`CP2Os40HfOlw(j2GYYgZNh~UH?q$7+L=)zR@ZmJ>Zi&JG%yQs;5FfUWFg7BU-wPLYv}z+^%~-gbGJObT1%Ez%fb-=9R{~^&uQ%VegPxe9l?lh1trR?L!$E<Fnh{<mP^5lL>cH4btf;Le+RRcefa&j=b7FOBUfzP^d#W-?k<!K2gj8X_l|lY%ajgzatt}$O2qMiVjj5&;^d?^A!_~yx&`TVCSj2?OTLoUxE*j-(qVE~dB^kQU<T^Y{BhNugq!;uR1s;n+=Tp9DAxJdaeQqZah9ox$(I+d^e3i;7L}w5ZxZ2k1g@<tX5_<~Ppow5S>wu~;`q6nD5H=wBVB}pNZ4SHnDPNhFs;lfqT~Ujoe(NzMEsQva(9==nYhYEKIvBY^soi^)umqauFh;oGD-zAnhvJ+Mul7lyYaH$=DOcS!bxZz|i;mX(QYAY_2*D@;MNkF?lV?JtF46xX^*w~>;H{<fMI9u%5NZ?y478RA6p;2I_r<`CMAljhQs>29z9JQYjm#}Omciu>jKE>{+eF|f{}K79BskqQX#c6k&^CgN4Cy=wWmFuqwnFNs8G5guk;Ss5oa&S8ivaRGl3%QO1FL8SpH%7wRnik?QW+!4S^*;iL<H5mZEe%VJGtbyh+QyDZ3Oyoc}Gj2*sOEF>+tAn0j~k&QkWw7dLHS#p6R?#yf^Cq>+f#A|Ihb*-`Dgs^C;xUX39kLzt5Aej3kj#$|O?dX1A=lNPySjb?{!A!U1RmP6S{CrEX&EuO5mR;sxvlL!^K$A|honcsAOj90ClNxI_&mY}gs5f(`ld33+`!Ee^)XFb|NxV01dr(=$hMG?``6o0SJRFZp4gbSp>8Pi+~q(LYV~LQQHT(T+qp5`TXmW@39t9F9r^1ToY1r5Jg%Rw|s@>y<+XDJ;)RM2$+mne(`+=cebi+e?b)f6B&FX8=6zbk1+xdd2iNkMrjH%Q-;7zU02!b8b2Ob6P?vE3pUeE=!ijnCt51ZlZz?!<=I5-`$J7>s-bJNPO1#zV$q>zg|K3(1VOAL5&UYOi8gWKXdN+y*u-t8Iy0SCYMr{yi<}WU&!C&)uhdRLd1ZNow3Gdj4`*vctb$YAp<iZ<91*UBiogFp>8F1sWX`m$$yu%lbMsErtPir7-nSrNErL=jr#KEs`d5J6xn*pV0_3wqus6{ue9U;TlH4UXJF1l5k6!c;O<2;4v`eg5B$+>JiKl9HWBw$;bN=Y<~sIR5pimkMRJNb*&#KZmaT;860^k3lJ;ey6)48t9!Z}hSunNer<40x>Rf0mkH%g>2e*lf63~V03_xLGn?RnF&U)OB-)=>3*wP9$M_DbDW#!paW{+soOD~5<U$iSP-%fAdtmf%1<7>YKiv?CFkU$C)CqzOH04d;Oqse%Hq+lUZKyIl#c88?e>8qo%_OO_birz+{=;LH=wI7Q?4IMsUVF=7IxcAf5%YDar&wckC+GgSk|MyYoE0MQE&Ju+(b4YE$oX)G(w*6*_T9qtWpQ-bys38aWiH;fh#1CuX@6CV)jfp{U{dz5|Bw{iYB-nxBUpc3{)v}p<kq)li^hnlf$nYK<Gl5}~gN!-Xw{k6R<bvcw$jq}W^A4kJ&Xq$w-})Ji0o_{t^jVwFw47E=V?USxqxe2%g6f*<cdjw#T7S3k%XgWx&PFcWzw_P7VLNh>J<d~-K1*g7v;2D1R?mVkVg?5_7*VxN0lV2#lHQP43eNi8ow9Ult~rR0Ruv4bV0)&p)J|zDZ6(VtXq$;37P6~%rTOiy5EVEPPCcNJ->>FY-)ZaG{*zEp2FO+A-qpU`=wtTq&DmwA!;!dtwjQtF-@DZ@v_4LGNS>jDOdbv~g@<Ge5XoE@YnGf)6zX6h7j+!7w@5sJAP9nBskBQRG+&OAc&T8W@FRgdG@c<Ksc{UTg}E5)eqscrqd5NId?KTVpDN2;NAWz7P^OcV@+)WONd=xb9&&mvbfljiG#?*?AYr6sumCdpMDk`KC@>x*I=tu2CjzCA9+m?SHRPS1XLOgO<=jrs(-q1A$1wb)3lj8{6hSQqMHC2rkV-kd`va2T-dIZ{0TWfJx@{53BV)ioGWp=|zC+u&<0HfoC`>Ut<@Z3fLY=lkS@KyRD%c?gHlkEJb1B!bI;-B5k#*T9?W<km4d#2Z8Z%}l$34YNh#xZ5R&{9HsNvh8aqM3>PKe^Hrz{o<)k5MjzCUZ0-zB#CF|}9EmDbp<^Jea<2s7>N@_)RC?VRORJG=Um!}#NRTwK4)-AD0<DT)D6Tj}ae`}Z^ED}Ilw6K^9&enon%_D<SOZSCf3{kpM7?`E^9)n3mwp_reYNz&QOU9Gt>uns-|!DTl)mn0Q$KA!kBn#{&~Og~}xap_k(ZLQtZ_vOnc{c3IHr}q}pbJ{C5=PWg?mvhs%y4tdCac$J4tBa*c`CY|OdAqq&s7D5qF{b+adi3q|IxmWYL_3?U93~Fe(XgNQ&hIX0`N@f!m#53DE4s^QGQJ+?p1ok+!>hWwhqDE&S7R~Oes!s>_6mI|<0P3RF11Y}HQ2{RcUR%z7^`)M=`#NsZ(~2I{?D-J4nbjn$cBZJ_=${bHd<?$tzwfwfvM!{HE#{I^v+xNYg(*WfOgyHf~9f?R=E#zk9(GBpb!V7Vj^%y9up?ns$|5l%P9Ol+b+qECN)gT{X!&i)l2l!E@68#@>1O<_|t-3!M-hi;x`guIOOpr2<Kg$mdzq*o^_8PQOJ3W@g`-SZ(-rmV&TB@wA%ukMYH^O5`=@kOAfihLcQrLw2$cbZjPfoi%$cE8ybl3vJ{oO@7WIyB!NBSZBuEdxxOxNF*uL}3iC^0zsk2<s{`(iipDCE&ymJ+9Oufl?6%d&Vd=Qc#DohmbUd20j=MVk-&$)1^VM1Yw_4}hW!apcw$nqaKlZqr>O5NJK<MB1U~Rje9bw<u()_R$`#X`8Vm~rw*riFXn8=a1x2RRz(^yPuF_ABD<wTaupYPxnQ=Ik@ea^09mpb4`1C8Veqte8oS$?a&FQyOe*w`OUgDZ`5uEoZAINNffMS66UuW*I5;9EgqaK}Ba;A%B#?VWOEIr+(A!;YlySr0oJN5e=|*l|Dka~+O#kVSHzNZTy21lyu^5i$6BXpPOhre;85*6#9``2*AG+MC$vbFg?0?zK^ZjYg7G0v_zUa>PPD!Ow@2BJ`oqt)T^`r{;U}b=tj1bkVU?h1L-T8A&RYnjUgCog>oTqgSQ^V?A2C`E~Wv)~^$H*wR@!|C>_5vT)>s$<c@hAa-bBjxrcbNK@*mEiL5g;f$bd#$gdl%#(H!L8oqNxAVQTY$`r9(w-%XcfMQWwOherdRDmnxQhAFzA-;8PLH-3#i_z0zei_90B8syK@Z!pS)&!ECRV92!-Nfx;DAOZIv2qYC~&X=1eggODyR^E2{9v>kxdMM87W%@0xLR|PKU+hxB_@~)DGve!nhXRtlG$-)TL(89OWf0?~%<31VHfoy+MHy!MZ$i-5?|>HX2W{8QCvV6}iDXrQD#@i;<HW$xs{xPAA8{g-f#%wb?Jgt$9Ei6bOtQU}EnVD~|uqM`7aU*-bISpRuK$_Y`YutJT_RS82xhDJcBFj<NRt?qv*jvIZajG;=E)XCKTqg{oSeq{;m1jQ-7MJT~6pkCc&o>ybGKx0Ng_IBaFD8tNlig?cXOV=rxavE`7Q=J#sLkwO_+q)<pgL=xyEPT#4^aU3&?@^ZX6tG)7+U72(1ml=nr&SZ4vW;&<LCrOqf3*98dJS5*IPHA>7rOy29&kmVi7@7#_pgJ84yHx~*LX(7rLXD(O`1yF!KJtFOR8D14r?mtMrI|P(iqt~M8@tJL*h6nV)7|bPd;a>Gn#mfC2K8;cp*!W8?^3dlh%Yx{e1mS3-X<j<F2z)8jz}0VXwWcLrPAtbQg)<QE^MG`T<x%0+TPpcsuRpkPB<HYIRg483d67>xfCv8h=BzsA34GOA-O07nPRb8Eq|8Gvdmwef=N)gQzz0Z%Tm0~T^ikAn(DPZl~HaKI}`!ZNYdyt>9E5E9XC)K5ljGMdb0fjv@x-xnw~lx^`&H=3&kmACJ@ASYH!fV$I;{QaRfndqXa`i*>jFERr*|#+~naldCCsK4T91mdM0ia$m?`+56T^dRjee(J>nXr*?!#~&P38_**;IrLh@{X8~(N9+xYx@WhIV^Gh%^A;a!<*l;q20b73jm;T+k}PC!tN6HL(Hg&IG65QB#xj?e%J3<?$r2_)`Us}o8st7m(hj-!)sAGJ}gQhCZp9iQnUx1Tm>zfh$@>_gfnB_<^@G(EM1qqbCazEH(Eoj|5-5*^zkCe9r3I^r^`t?-1&#GyB9%TBSt<~1>l?vE#ha@pyaoDi2NKS9|juAxHv#8Dwn05n5cz-yyy4$5baq-5ENG{bN-DRB{dd3&!sJGIxNn*@_ZKmq2of;&S~%!fL6$Ikd-kKVa2p*HeJDJ_~<!6`p^YD|5;!bNQ~TJo-7I`?MtLG2!4VfO-+eXV`@bdEyX_}klQNn3}Jnu+How1zsHW8z}7qK2iox!CT;c~iQu{M_oST1eY4?E<f?1>8(@-CKOoQybH%O;Sr&x4gHz{p>0pM@j+9XSB%9TBJ8q7w@UnIyeoJElhNt?32%G1a;)grR-9+oLe5I?;eKYoB(xHBo!%d_FGM<5V%{fE!HbVz(A<8Uajx#uI)^$<?d`%kH=PH-u~ZvNgdAi-Fmmf+(z1PEkV+_la{<9Ni}pn#&_y}j=uIR=2ExBNvWjcsf(1Uts+N`6VBy0d6Ro@cKg_C3f(6!jj=iBl<iqAS39?yx%fFAW7Bs-&TG#317mPVv(_6WJO5AY^3IlD+HoCzN(0C!210sTTziMyR{FL&O;PD%97+hK=$UWI6~jfIe}`-JEZ~N*8vOAtm$Rk@lfuP{>`)A_ATb~_5jeq#nMdt%z5jK*l^Z$P>t~AhKmub#IlkFGmL*Bwsh2Aj^YCzsvvma1Y)0yQ&)9PEy`?H(6xnDp0w=JINCrg$dDbrH>?5B$%Z+5uFE9PK-skVmjBD2QP8-`~`lf1Eq)NoW11W@LB_W-S3b81Q#bW(^%wl!*Z?+#&=C(TM**97t>ARkw$%UPmx;Ism38jT$MgC*7=akwKzBUx17|$!^9PF(^Vbt>tx-*6dC=$lpMVGdB=GU=o?(Nd_d=OTc4xLiTIhyvN<0iQb4+{0&JMxfJywur_BX~ok5Zm$MY?R1xfDVp}i2xm!5>!Vvz?=hQmjN_!flNzmut1|uN0u_qi`glCqL;KzbKM+wjE$(&Kp#x4o=B8+bVU0_#^q>+j9I3G4p=4_K6s%ramYMI=BVv*X?Qjuwfzabg^T3?NK&ZHIfEv8_WmYTnJ(!H!BV{HMoDh;>|?H&d%IpKceztA^+ruSlTwd%_ob&)(Ke=Ru4@PVzetl3lxDGW+h&RL^@ZJ_x4KWwRWe(&m@93Cxo?!*)2Vau+{?zSY||dCeB5wwW25yV!wcI%A<DCCda#Rbkw`TfseYQB)_ZZDS9954+}<crvS}7=#MPDOhT@Rbef;+Lxi-ZXNioMRu~?!RN)xHm@ziwfFNL(?lsr?NGOr-j2L;sGq~;?VrH_H2wl_9Q7S(8az;SO-YvkaE#1TDGGJpkuU{(U?p1s8?a*-N_xe2EhGhr{%^EeO)mNr15hz)+A+MtJ2qE7_%Hf>w*qJ}C03t~tS2;kPhL`L}0z?{Yi8R)|~iT0~RV~0{{#^^x`rIb|T=%{fcV~UC^bctN95v=1?+5j&laF;;R2-2|w1h;DXreny(jZtKhB2RgEGAI<%GfWh}PDdn~Bb^H-+8gwg$bF80Kq^8cR7sSnS6__5djw%N^F%OLL}r;RV=+2&yq}c_6GkABSeG?(B+h7CS@4RpL6G~aY5j@o&ka`YW?rK;C3IvBGm$r2{#1HIM_rre3j1_+Sp|o^#iC#Ti{l}XNaBQ(BR>^aD3qCa!d%w6?sJGlnyW-q;j$a#1LL_#R3rfMx&~0XeQ!cABr3A~K=p}Ut=R+^91!&`%3s|5J;JI5mf0gBm<$3U*W<sVm=Ee{YDY8nT8~W5JVs;dT@?tta%ceu7$xLj!wfErkb-utE|QbdSqhkV7b&MD^w1);?e1m7u>x7-Yn_gEzf07DK(r7fin8>jMoB$x%B06XVkkl6_*FPkiy?Q%rfc4|?F2_Zbdl#)p@y+S&tBQh3Q;PkZ4{JOXXoe5Y_Xh{(lCqVmX(!bl^6G`pE%dS4JRk;qUq|kt1nX`lE?k8+gBf@T)UQ<(_ELz7rR(qkT^2Q_nT)7u>s~Ai_;3O_cOWT;Ofj^Sdc`v!2_ACG*`~$zXZwPLHf-W1$I>`oyp#LkY|j_+#~L=f<2-~q?TKmXx&z(jb+NUvnI_+jRP5ZHW2H2tJ_B=UzvP|TWZ@|nPp%7Lz8v=s2fk_ZN(a8<}8PXJ)P@n^w#LF(}{$vL&FFRwc&K1P~NFuxo<O(%x{OQt)6cd0t(%xmYh6H;rLD*$P{)rvYV)cH~KA`0U&??lRy9%8W2cC@{mj-lJ(&SG($_#N6^Eh040)%XpX`#(jcP@0s}KJ0x-Y;08B6ZgR~M7$?cz#6D^4*P29{vls?nR1k|zR2oVhVc0coZA!s*|UgiTt^BpHoSwd)$biOJ(1RxpaojX}W_rZ&ss@VIDlE_0P?b$vhi8f^!_mRWCx<^ThZ87JV$%G_nlnc*%QPF3VmK<gC-q776#h>`{PD+i>G_I{$O_Ec(bUTi{I7m2b0nH*4T9J;!`B}Rs7pBM+lHP%C(#T&xi@JDE>LH$8(pK&w`ckmc(}Hf!QmUas@{w`shhfG*EQ|-}i68KMEd<nV@qYq*AXfrz(8_AmI-!PTT^fjIKx`VJz=)@&p7P&NT5;`2ieSi!ldKCRTkOdDO@X7IHd@rgOh@4s7tK~MmaJtsGVPEU=SXhZ0S>2${?g=z6XBK9@8J6ZBO+b^cRD#kF{D+=A^T3uI;MS`1juVQn%x=x*Tn&&HM4%)xGm%-!eyqBXBgl=3a~9<Udcnd0V9&U1}sLT70N;Pn#yGjq0sP8Uh)t^yVfB1-tv`=w=OLE;GnTpaqD<XBsGi;TIgD`iYk4l5!KP+nyy|-bUzBR>>@?z`JtAfgow1Phe$#J<oILBhChxJez1?_-8%CqejP3P5%J2`E_VY#!J=g&zV!dK|0p0Fqs3%Pe^ZcDWe@lvHyjL_O~Gtd9mi$`y6W(Q6FKAtU<^RiXU15}_+(aq^S+y04P?=YSwu`!1?MejwE3z%v|9ko^GNU%Tmi*=<F9DB(D=yJQu9kh?U2h5oRdss16`e|#k8_VjZ=!ALh-(aX8!!33<pL+k7FKr(j<bkBEb~!eiLYgrZBwh=P8qSuJK^E*yq~I@*%g7rTYU*4wucq<GExCTnJ%ukPH9pxrPe14$jzqqd0YVI2C=iHkzo%;M=xN8v4)-U(B#fLgW18m14t*^q@0{TcZ}t1I*JlDKf$qUiA3H@{02E@=eER20y#<7j;OlKW^<2gx9^IybQO3zeXJ%w_$kDp8nStoyl+JNZY?3>uKS*KOmw5PND?l-v`VVAT;s)Jr2fO#I}VH-?K;Q*PexYo~xFE72b%@PAvL9zHRxbyg1e1SLu_m7anpj29r=a++5Q47&{E*Wek|$wC)j{r-w57$s5<i8hLB38s1>E{}=j^7L)uR%@cNjR1<HJYD)Bv-KCR)+6)x<;bn|lUgmH1A1<W0>mB^m;I$zBrlF!5OduBjJGiGWT_dKu*fsXIvz#eA{|gj>+M(WU;(iXM@&=trqtgfxZ@lh3lGRT~>d}g229{2OakE7lQ3sBM4n&uOK#K7<M@EGWc4ZrBuCoC)7s_3iUzjD)VrEVm3>6%yn$b|U*;*(*^>!S76<fq%$}ExkmBxx_<pq2Pz^<Sp%Pof+WV1}vUx744{=ZRZ<H7iv{)Os_gj3F1t?kX`MMY>35=Ur{T!td(frX<mB|djDlpz<ZuMBytM$3?c33Z{SJ!WCwoFTWmcYD|kO+Ywl6Ud4T^YprY!>?cB%jD;iD%xx-^A*TcVzW~99octRm967C%wh*gYhM09Hy(6xvZaM`ceXyAC&y7Fx>3deuaK<9sIIr)n0(^%P!<-}#DnVX=q6gR1Ty=hEN^_^kl(c*XScN#p;>xNOF?tK4~kxDr$j>r@Ch5Mq7WGiN+9Rjak>9d`iG4=LWA}_%=cg9M}xz;4$khH++YRue59{Ud4vWvui?(B3Yzyo<uuAwS5kNN!}RGv$%yE*Lg!U4Vo`Iulo7%01?mK{I%ujbSJeMP6Vz+6vCU+r5nZuFLbnn|9uPH~-Dh|@BFbo_mE1IJ$YN_Ms##oQ8awr&R`Qv{M&6tjOHxfZn=OQaU*`!QlVDxB<{sS_S^1;Vw@dSRf=V{bYl5WLhzgbq&Y?BZjkjiqmZs^%NX>8!-prU1<*R6Sy_guc7W@EAxV^yRejQbsnIEVMhVOcQwqF_MD;>@&73?0gl3rLiYM;8qs>Dssi+YP3uX}Fyb7;S?(ZjNEmF0WxbP?CuL|#aYTU}#}tB`I4LN=sb3iJm9Any$W`7=>Rl0`aNu0jX&I-j!n2f)qTcJJVLg{9$Ti*398IGgfmBxRc_TJru;2bTe8OrLo)$0%Ha7$MAJODOuu*LKtN3({{mW5)|i1575ZT}1VAx4)jv1D}(N+Y{bb=31PiVH#Y5?=}f}t`YO%y$1r0p_$T;k+V3kk;&WQ>t_!LhOFkZtBDhLn=B05*qO~Vtuqxp%Gf4)XNcz{<A47G3+_e@>>B7G#%et78PjZaACL5KwZ_ohW#t?FoSegf!(O?1<bG4pjK*4$W!s52Q9MXXIk6gGcm-_@`gQSu8bhV|M?)zF5Y9t^zs{TAQ>hrc;Jx>g*gN`b9k=zLlF<0VlfYs5+Xjovtt%A<RW|qL<pQlh?b^1GBCKs}{&Ltp%N~H(e{VRjCYs=yDnI}SuZ{l7?XNx`;+_6=K}2UH4_9O{cbY8WGPw@92WopyDO52NfJwJ}>j38V|CJD7D(1{*!{j^v*4^cnMjM8m;JZN#^}d%14=tr9Vr}I<Y|_Q%7Xwbh{#?+gQ7VSmFXVj+Z@m5v{PcPGH2GHkd+rjL&aJl#Nbmy9;U>U~vOwU47lrvZW(gR~Fr5JM?7{do9k7ln@`%5Q(o&#*W#W$T2)l3h<P0q#zY!=zgT(__oIIe>Y6SM@#j&@A%t+1iHf08GJdKPi%h38yp;jy3eOyVuevBz;h<zxho%1QFc`3nIcC&6A$s<eDKt^H5ozzhtKOb%X<63~wf2tfXpXE;FjS?aC8`FNVR_btHIDnx$Ux>k0?$TQ%9t<@zFnX%Y#~dD&i;om!)9~v5R5SvZ<`)DP6KE4^F~R$cQRQ?z5p*A7*_<CWtyHzneFSG=OY|_4vHJ&;U^PC;eJOH(9}6t^2jYwNi2PM&0=Z}p6uLSXemowq0l!Ihs@c)9bmfbw?2lULBT8?|Tnu9uQP1fyMF@i_1R{^{op@jL09mg}6vuI7#ClSC*Q*6(4%ifzN10lGJW81%1nWp%?o>fhAY0ih*5MtN)i#EhAs1li+WQ@pMQp%~^*HHyryr)|Ejg%KRXp|#jWMkUHiofTTtOZc&>tPe1NahTuK5ZS3$H^u7q`*xL8|xDwXIfvT06mV(<n%dD!^S!m<4%66RJTr|JwXNvueJM&g5xbuYj-P`c|406BuG-yuZ_B2LGvP?4eR~$%7z+7`9b0=0&(B@-Hwf9?1A7k5J5s@B4P2>8EH6PCsW8<Mgr}u5++MJt8iVX9AIik8T65^X|TEv26Twf-rPKQP2O#;>B>PMb9&#|DEp&mFN4h%x`u$rO0j}&G7*3wBqC!r3vub>-!~#olm#N)^lxZvR|s``jlHb(c?kY6cHhDCY)m!`jv(tf7SoQed)?!u7}ww-yx*8fEjh|sUfiUX^r;mvs#w*K+5sST>6tzXJ9njPG=8x{^&DV)1fNy1dWn)T{9`6VU;O02Z<-#VPHc*JB)Gc5TL0l#t`v216a-M4?F}87B<bOi`F+YE4T4IiwDbz+kbloW0`spNy)61UDc5{P&rmtR1Fe~Kdvf2-NvBRX94J@0q8*xG|d+(TB~sSEM-$TNlxgp_e~h=1#7u_`$+F6!)Y}+i9^WXdKuHyKDfWQwM5Caw2(^$Z=An=U|ms!GO-XHj_(>`sjK4ez-G2DdGtpVa-r`=hh0U6f|XyUzTD>|!~5{}tAd{yJ%FOxR?*N)laVCf+We)S1Du#eVt7h<$c{qWG~9?@bU1deoehu~VtiJm9N5Rfd<B8i$Da+r17z)UyICxS3(yvEC+YZX&$0LqtXuRB3>-=Kb}!r8CO!-`U5V#5YBoR&Wzrb|6?Z^Z=LU{ZT6wah!H(}4(I}SQFla9cy+n5HCqXnx?btB^&kG{92WqAR0-6lA3rYm+VdV;POa+pkB<j|~#Nyb^Se#w$23&;<pcQRlh}DrY>TxzY0B7!^dwWaAZQVO>?wsV}5gy>^Et<2BF-vkkltx2c^Kg#oHm_4`=0Hiuf<XTdH%u8he6fKa@RIztU%30SmGlt{Q<{r<KuLhj-E}a++4hi1GFj$26+#|D4UF&)sUvvt@19;lI&A}vfBdYj@F@+$;rA~-fgy4$35f=gN1tQU7J!)N_JOm4Nen(e3B(@y?*T}0MGggH;^EO^wfJ%;7siO1OBbCt1t8zgNpqWR_aivvjjC2hf@P|o+EXXRs}eE%G46Ogt-vQwOM9QJrP$9T&SJ15<Y`e^j6qx7dQ9pLaCo}7<9M~h=(m*G+uJi8X;Bxsj^;;EW18Mj5F>skD&6va2PqtK-`mPq=s~zex|Qbs{zra=Y+GB`iLx@^8SpnZ%sM7Sa0(hr%b-mF8+*c|xJs*aSAM~{`Gfa@nZ5Je^xjvV|JU@(j=bG*)L$k#tXf9UEhCxp;L4l`Xy}HYaHBWZZOd6gi;@D}f_L;;0pjeX=hjOdz*-1hBwDXG%nni%h|Zvx*C%{RTB3!w>yKVy$t9ho;K}iWyuS$NoD0pXBpe@gNS#B6zXC(zQvJP3?WVjJ>kPHcG7sHZ0%9?EI>EU+>mGJf3aM+PE^x(NP3=!@ujFr*AIu}24jnkUjCBy5TepXyUeICdL1!`(+%J~RixwN~JzamPJ84u*DBwN0kOHu|e5}Mp<uZA9qeM^E*s~$B<Eb|Y6;C>1iE~JP8?0k?`H`;fz~%gW*Ep#Ux#_+3LW@+7+J^RU5_LPwg8)`Fty0rZcs<Z!UG=vBx{#66fU@faqjsg;R{U+^*4v?za76?pw<$NHX>~4Dno@~m+3ii6b_=Lr!C}*A3*}&IXyG?KGyxCm?4GB<u}Wt5Cx6F|MD9olI&*sS&Bi=y2AXNb7@m8@6f@XIb8>R(E@lf&EQe_27#5lUM}arGW&6S|<I{#y%|69u3}LqC$?tJav@=6yR~_<=I?Ew(+|MUap(m(($Auj#3PUXXTtNc55;?$Bm$bYv5JXCgD+iiEaWz&V9h>>!tzbATq-9Gln>4sok1b?{-sE4w55rt!ur-<ClEh7#I{Qw`(_O<s2vv6R7=(j8PPDY71TawqmKL?({K4ePx{zh|2RUmQle%48!P%XO2Rr(O^LIU<c4X<>YoWCKf9)OB<yzaH`om13slMP+BL1+8V}j1Mq$`D;6oxrwjVv^NkNuIp%fh;8k*X6}0d2GcD*&=#>8>1ebpcw`k_icg<Q)|Nh%73oYayRofdnWOWSFW#=(+u*+BI@BQG8Sag}l*(oc1ILdemx|fw`{=fnYM#dQ(q=l?rz}xi{FCyas_lQj*;Tfv|g_y`eDdgDS_vx|vc;5d?~aAQ-B#^mE4^;Yu=H(IF!pxSFCZyeJ6}y;9kq&Or`aYv<E%b-`|LGrz;FsG|J8)XgV;neboixY8Q#D>!9%Xe&6JMHv;avQL7b3zhP?0|QEQMH_0k30w|Wp4V#CrvjfZZ!v{#zIYZcR_q-Dl}2SvA~!a+k5=OUUhW>p7PQ6jh8?b5Ce-wmwNK-3>aB++52IOKDg&6(`V&fU(}S6n?%x|-b^4TlutF9n9m%AYOq%N6^n#uwvHH*b43{8%98ZcBOG%3$jW$LkzME^Uj~q(D@w#@B{}enKQ~HT_LPNj=>p1%r`I-h<GPYU|?w9m@FJG&?Ms}bpVQFMaX}iAr4#LA@7aNd)bAz>Iq`t-FmF!(OeKvs?5%%cgT6hqdW*3oMBjI$>jt6pjqC$2NB|XX-#azrcd$(21aBliu9>mCquD=PaL$Je{YAd7lmNxpAkp&t&V@9GyQT|*39!jHck3X;lGrj%WODF;16r@rL8P!T9n%BlkHKH?Qs76A$7`F+`$A62)^UK>;v<gc#_-SNrEkA<mj?q#9<B6~mtsI_iUji)=h&8*R%>WVuw@mmI=Cg3|lfADY1D1o1%=^6v_Tjs|MM+5Y;Wve?@aQ)YItYn-31Do0X7STFynSf{=}Ai;{mgI)!SB1a5d<iDmyEiZ@X-q8q}!=xE-vmvhpKzY;ksevskhWCKEP1rj^>c&fMMJceYOA8sGV#piVHh)7kx}@eiD(QpU9-ktx`}rs{T6Y2;oHu7M`$K(5dnMAN+taU*8h?xV3kppx^+Plf;Qg6?Zf;i3w$)+ln<P#YcunTg4&RqRM@`+Pe&PNlV2O>iQ?OWorv*K9^Z#{J!^1F9MKc<63*t<)4(1pLr;%a?FqPcmT|qt%@FOPg^E9Tri>V+!@In@V@BR;TUjVg+$u7A}Db<0nmrdg$8pvX}N4V-k6VVbK4B*?)Y~jgzx2ki^_APq`#QuQ~QiH^No)CC*!C(*$9;BD1s@h+_-vfY;MrN(NF1%PIuJQo3r>Y5k1g)BF;x%q5X@wd0WpkOgF!!Cd-+6mCrmLL*Pn}T?{%GuX8Q+zU&WlzjvExL^^2SP@AyMhPOm$%$u1CEm*&9G*M4SS!Eu3+t1F0aod0;Bo)4U?%MmDF#npbX(oFleuf$z-nrXLrnA;~Fb4^x>H@2Kdev!tabjCI0rx=z;uR^#J5p`k*re)tBgqmZ(@>t$To7R6{dGCLEn&3|$ElL$#eTG!8T&Rt{#SHzWu(?o+K+tW-N~K$5CA87O&HY_7xH#t@C5VVv0y*e?dCT7b?sp(OnB!3@MD{#*n_DCI9jqg8*80lN<-$8PB4tkGI{Ko!Y%L?FV@W*U%NE{Z;N$q?eqs_BI&OQQ(||FJ-K{QPK7G<$+cP%4k<u?xT%~lUNtuxO_x84OG4qLYvQCaS@dR>DJ5(iKCd&iutAl>2mMlO@bsfh)^x;gSxqa*pQj%ya%vuzGa&`Bd@BG(x8fOftggY(_h>Gy2QtG^7jty*=F-x=tl~mok(R9Qt<{pRG|T%e>uNTT#kRf#MZ4aG+GE6IU#|JA6wptsgWgu3voq8~&3n%qylI(0p;QZCY&b`YOnYrdksiLH#~MnU@twj8g8RKX#eCJS$&*MGb8uNV=TY3QY>`O2UzBIf6%@@&w$|(I<0E5_lCEwR(RWlWhAc<RjlV5g*ZvFGUjC924gO?H{Mwd$LSq%(5ODNZbs(GwG{xEc`cL&7x~BS)=QYjaDe94={2Ij?@Y{oBbshBj9%#$QSn}&8T$%LS=ba4K#W_#6FR5@bWAbBp_e<E3sX|=zDAC+ZkQoU0WgA0l%z3xIsoi81*Ogw`FL?~GC7;(`%Tgq@j{q1Dtrh<f5!aW3#`;8N(kLNTRPU*+cfJ7IT=cSM&jNf>WN8c~VBhs;Rn2&=;j3I8R^;>&x`b0^^Ah>62La`S-osOd?=^sZd%MzecE+jK7q|sBqM8i<TCvYSB?5?%lb3isLRiuaIh41>n0E<X9VkXz5H(YE`Om{J*4#z+u_Qz93^h0zSBM!XFaa=V+;m)yy+IC;LNirYD#{V;WsOC&{}(=~4HzQf;Dspea!kTX2u94msEPnKE3+&g#a>q|g&j`g+QJEm)gL=SX3};7E7l2;Qh9jTw-5`vQZgGLdIACCPLo6>J{nF0@lMcU3bH{)0ni8C$47)?@aV<Ad@oV$=%fI>I!L1JI5$#EAA-UMd-toPP#k=akUXu3D51n$rJd*F_2#`jzj@%rsE3{s(i%e+8Z5D($Y+Y*dLivo$fU21{!d+EHLK^N^s}P`WeteTS^j1?sM}&O6Upq!;LL*OK|03zzCuz%uwXa`uP1s;Pv7XhI*JHy-)5jy+9S}ANXfHe>nXmQvDj)vJDlP)J(e9pNB&T5CdHjQ2;`f!47<5Q-{%C78nLS_H5N!)a5>~)<6*ZWJql&y*c>K_<O7#v>?r;|{I4yQ1Sf`3Y_CDUv`;QWmpT$=EP#y#?vy1IK}Yks&plaXjdK%_wveH<#F-?Y0*@+<nHT$GJz==CfIs(z>H?gIB(y~_&lk5vof)$S;`}?LU5o-3O>Jc6q*;kYHboRbdolbBQ!$=o-+%HJP>t?8lL>hGiNO(J!K7JaQe>O~TyvIwbkJZ}HoO*evSqOCqQvxKccWG5h)+ndeI;cV7-ia^KgJ176pLBPd{FS|*zTT88TgyIB!@QZMmpNfdn_%J(TwQNOkc3v^U+L94q`F}5WspHhQskzcpB8GMnJHNU_eOKTLy^fszFvVuUYhT01uuFhXO^KQ+{`DhJVWnY|F<xt(n49<!1osp(K~}CD&pLww*{DqV*$@uvsY3wF{q$1DzipAB*q?*_5RDfy=0&&Jd0ma9kK1Ym*Gbw(k4!IiQL8qC&P1)K=q%4SpDrj^b&D_eK&K_J$LnEU5+YjI2ouGTMz4S~^mF`T#2YA`9~`=$~J9;8MZh6MV6w2oulzeLGCTZmb2%d=MAwJ`tI<$mC&#09N^DPd%Q&7~>e~OE!DPyGQ+kkKUk^$))Ad+DUkHzn6kmbe~IfJM^H=2TG7C?^rj`{@2Q+9AB~Ka}9E>!`ydqx#W{6LVcPT+)XR;Tl5w56r^Qp^o+%B8b1W1lI4oRR~5SaB8-TQJ1I|wlSakSO4o0(d10~Q^1`)k)3J6`U<FE)j#CiMOL567l$Z#sR;Xw$%tu+<7x%&j{mPEnXc5F(#yO3C`MePfKY<|{%V15KLN0wLWwv}K)`AjbG#yivu%t8_CIP|pX{bC&5Rwu7)8!ALI&s3~9epKbb;yb%*Cjbf>m1mX5dc+*pLMt8VFs5Tl;y78P9|<g_hts0C+zyvJSuPNZxK%?9ZN}(Nx!dDpGx|xbwEW|@r)_r>ew#&@agdrLf8Infst*<rHd5kL|WI7R$z4)$o$IK*L~A{<H^?H<ZvdC@SEnVp|g+ZBG)6W<6i|?)qm_E#jzZ~qJCvA{N2R>hqPoI6`y~>e(C^=QLG@v(-(m6M%eybR_@f@u>8^-DF^SGnQXfUF`ANX5HTzK(uqiSPsMyj&w7euLD`JHey;CR)Bk4|+l7;gXEYkP<QfLE-7OZwtUC4*DMGQTE>N`&jU062$F0Kv9T!b$QBNXe_9PKF#C|#=nzw%*5@tXqOjqQaV0-1rHE^=R>Oqah*$@!vK{fv^;~+h~C(JY2-P3Lt<em{0$L+b@K;dV$nmtY}L+o*<3zm?@Mq*Vf>P+N-TliUvgpR(W<VH3Gr=Y0n@^gm3PzzjANMSI~zf^;aQF@>(>lIU`O}OcXqj{B;<Yits_Fjk>5014Y0cA1_vCR5F1tz|3bU!@3IhJU(g5FD@CZW?oSnN*(;CZojqnObH9I@G@PaxDxwo)hsK6y&FK#7>^|5QaV2NDcvzL^E})Uv&~HUOuumU7U}w8hBuX;Tb!xBAiXbZnl_o%T@>659IAe%z)kfMxxcjz&I03R%U;DZW&BCL%+5G1q^BRRyz$Lh;fmK<XELj!l~Vb|j}4NLM8d@!0puD14=9XeFrkbA7J*-mBKit8g4YC3W3Z=Vu1~W~J+|$w5fpnjfutgCbYMwdBFF=W2#i5p}zmcci6-LBiI*Z?P6!1w%WKb2Zl!x{bRUwd38m4|#DPp)qnFF@OkD5>3J8;u?*hr~gj$aY29t%Ms+#O~F9+%<Adv3&Pf}!G+xPd@f-S8u$WR641kwo)<T;X1qN0l`i$(S|;*<tBR_tU4ZvWqQ}3oC6mV}?B*UjVRW7+!erm&)992=A;}a3RCGpJxmW((uIU!nLKDOQOtu`jR8aD6UuKxqFAlgRnxQhR)TR=v@+gxOs>e%u5a^4~y1c+1($CUzmNal>yz*}dI1|Y4^iB|Z6?<=mwx{&HgC$mMou&89gcyc8)yC8nl|tIF#+SVpXXB8uD|?#VgELNnyCDwNOoNM00fdG+VSGFSE-0$VEg5dvpF>HOmMiJMY8}*4mhT^Dbw~30HO!x@RX3)i?f!e15mwR$0@)+Am;ow33=p|;5Fv}uF$!;-ZBb40oRX-LE`9XO5e+SL;9dYLAFn$I6#(Vk&z$$_=`$uDChlQW#q8iZ$qD``UDX7jE*xF>{W)u>Y3GN&RI+5?UC+DLx`JUU&+(3`Aq|S}Z?`HszbnK>dh52YNE*}a{AAGo<VO;Vn0WvnV;vAh39rGaJasxzrG1XwfjodCb_}kOQP-l>eyf!bDLX<~d#gs&!N+XxA}qAJk_#p1wY246OIi{~y1|)lI9wZHA5Ae@@gg%fNBuGU=@q@zSuT;la%7Ra)W*7Y%k?`ncDh$BRS&0(Q3+pWd(xh-Y}ku=we2yGCz22@W5B9^DLUamp>%-kvWx#qSP#~EG$$IX!^B1&uXfFFAd4k{|IC3boGo6A1fmH{RK4Mx2G4Zl|DlNpI{&@uaeG&&Ifv`tc<WTbJGl)PU>9fyiqC;18-!>Zfbd^}1Szl9GRYp_Zw?F79-`Ks!gm8()o|0{`CSG`2swkoOU@b_4k%@{FE{0s+UR9>m1I9o_eU?ELVdBN;7ZsY?Rs-i&+HY-jhYMv&rKV?GqU7?mkK+)Fq;InCJr=1UK%(DcM@N%GQ4KP?raHXh4m`U7>C{m-JGH^9Ygx1Pvl7>rl)5@`{GoP3nce2fdFH434n+v?eX|;I$aMRn><%(<_+Dm#(jT4!N+sYMjCN$A$RcEL86m>liZc?*bbWq$z*Isj%|T6{EgIGpb3XKh*Zmhd2)ssL*&KKt(F|5@rY%ULa)ZrJMeSh*B<hpb{jZ>5|;Awl=lH>V~y;ZlcT@A9$#VclyVeTcuFOtgIY4N3X4~O19chFHo>aK=>*t)kB1jb_;laRi|ZvJ_W_(-<Ds0e%-IdX*fdp?7~)2GdPzr%G=IA*K7Abv6B5HO8pV0^K8D<Ik&lbP<#ewgjky72{Ln(etESrK94ryy&3smutzkECza`n35Al?1HoX1kOpoF>z!K7h!6xtxsiozyUz?5dZRKfKzZ@^|n6rINhzyUIR}$zYeKnhc8S*W)3}6!MlmC`gXMjU$ivvXOeHmJDF=cXrn=NdRUb<B>rc%jVE*H8#=SU}H(7`>zB{w4?nxKGXy0P%IElwc{!#MT93t3HFPgklhomy^on6o-T!;0z|St+4MTaV(WhEeJ{<{?Q_HIQ*@J`dS@*hSpH=#;}j*~BQaaf)MS6ds&!@%oG@0yWJpjriuaTlY+&0)(85r&ZP&J}HS`KTNm_+SQxWg|Hv?Hgn$>PWc5|_p}WZ{T5RjajUUagvvkNpB@pw>+I+Uly_iLchwpn8$jzu2~+#kZMBUYM)%7t`>3|Sg1PbzYh`jXUx<uka7to0FNv`*H<b3O!?)>c{P_lY34XG3w}lQ*cIPzTv|KN7S7pja0<c#-lcjVitxqTOVg8Lrid}{7`C{<e&2E=lDdCIns~u$V4#|O0&V7I2wySUdIUd{D*r}y!;!w(W_2LC(#+H7UYTqulbfJH+7Hcgn`dXs9PU%UcPJ{`oxWZ2#U?6P68z8}S>Cts-JFLt&B~J<rZy3(-QW~A;#U5fX*DS~_SC?_5Ktq3;iH3!;n$yTttIQZpq^W5Qd`-eru<)?USg!?J4vw&cXyaW<Y>F1r3tCBWfv9k)Gi|rzx(PWBAQH4ZViDchZZy*F0pMgJO7wxvxHfdkv=%%I?zpM;AC1Ku<|pi~q|Mjb8MB#G-uCU(rX$x@_^tyMK%#|zZ3aVnR{nYSulZKPOW?B1+9Kw+HpR#tA2Nd`qni0V#brL(RhLfA)gyKJRx?cu&xgt^yNW{Xetb=2)7)R%X5j|ff+4F_gPv%DL%>_cvp-3@m`ZgaJq8<C&@~}By<)N0L9xfP$)j809W-p1EVX|7L)H*Vm|j=&7Eam8GQj4TyJdGlAv31UoUBak_se#wUsE;YX_hjrBN+e^Xa~KbobT#rKsp4(ppAtk6}G6JSnl<X!t81b@UT~{B0qwO2m2Ud?u)B7N`-{ZAxR8@dgSCo%mkCSDnp=U6B1u5fdqMP@f9&3PhJ&aDiEF?)-H0T`P7)_)Y9~pvs{i1TY6G-dCG%W?3~vw&iFI-F+jJwfOSAB+#)TJc0M-<!wB5{n;r-ipI?fflZe2V1eT|ylRFJ{n)DPbjdUaBW<S$4wgVX#brc;CH1siQ4&V$YqU^{Ga6Ow=2yC_JD?My@Nv7n|AjyqJz$1X~vG4&W!<0}sk=F+5$RE}2qJ{utgC^RjmwJ2KNwvXUkTR+pSdeFznt3%O6k?OAF%wPjxlfq1joKw3cJ@=^LDN?cF<B`OMV3fHA2^NC01Pkkt2ql$P5>kkwL?xO01JBByA?Mw-`(QygkpUz(nOSF@N!aQlh&M6+MCIuz~OA6L0x1<=MnWxI0t*qOR~i#c&LXkL`0_rj^6*(uv4KMO_~}6;2$Utu9n%OOa!ewHkP%FfgZVz#ck*lvt#DEx@|)ZtxEo;*@3svbx?!r$>VpxwyJVvtJ;=Jz_;9~SVZ1$pq0o^Pewjt3_(G7x-CsZ>pOLC=9-t6GyrT8Q)S^5JeI?-z*o<&t*Za8c4fzHs|(~8wQC9VRGKCzhB@C>^AHLE6Js@{-oC!Y-QYj`{>7@84w^Ib6Y4RGd<=Ik^_<{W5u*vY%LLlW@%il6bOSfg&eLyz?t{P&dp5bP6xze{s8{tuv{sLk&X>Aw))RG5Ay1hjrQ5Z~&H|VH*4U(t4dmz0M!~r=NGN)s6f*Qjud%w07F0H%d`!KG;1(62*CCW!)zF@;QM>>R$;E;fn%WV*xNio*oGI514~33B6DSOlll5U>lS~pwiu-h<O#f_f0vL-A(fL&!91z%Sg-(wLnJJ7hwQrn+hkJ%ZHdyG$^_@Ugo8E5n;PiDt#x)x#m<x)(Hf789tFy1L`k+5WE^{Iu;KXCSG=|s<;*#WxI%x<-ujk3k4dLyRYF_*=CL+qhzGy@vjGqZ#wFpy+R4y~?HQG083p8(0$h5F_KnUt9LT=}|0kq-w{3jtX*y`N8deuI>BQe=^qy~Gkn)o!d-L}k{v$jcha34b{ksvyZ|HMi6x;XKUhR>OD{)1Zt`!S@JS?0?*rs$@tPAO#ye(gxyLf@NV#$?PT+?q333=++MnW9ETFMBJW!0V!9>=_k`ueX_Ku;puV57+4~+B3#>EpQUJnP~YXb2fHv_&KXIBRlV)sPb#@SB8S1QdTPmI{d+PE5|kXkLW={hD0BaJCE_1yq}0Z!q<-B?esL*Rh}P7zXba>_O*Ww1iyz-IRZ>;l!Fz~rsc;m(XV}|K1g+|@8gzdUpXQHpI-K@Wwa}@WfQ9|MUZO%oXmPtLJHsR%XL@-E~$!WG$KSmG-&?QPKSY!O`{eu0ujwi>EBz#K4-&;9w{z^85e;cq|l#<W<@`l{)KeW%lz`~R*o-1+eH}RP<fX}PA;cnT=xbfHC2p5V{9S`_w<USWZ#}~`Q*MAry=2VcWPIW<DlwBOQb5ry=|IlcADt#LPeO8Wh3<i32D7o7ZVR1`qm)P6Wv2=BjfT!#}$e`f-xRIosX9?V|p@~EYZEC$4er`L7Mk>k9&OLF$>Q#hlm6p7&F4{*rP~-1MJDLF?0%wP#nu#Cm$qc@G{(EEL@^!xuxD~771rknWCg;l>}@89{P`s2mHx2ZR{DCe2P(_7&h}$JoQu%Z5@yVmU(UhPQPf$l(9yevgnJtx&c&ygrF#igkRk3hgS#n!p~B;8cSv`F2NEUZ0U6_gnDpVN$f@6n?1jZpf3!lnCTO!Q>}YC6Kg8CjuMk>rnCVSt5UjCf_&~oX+xTdeTe%2#0e<+-R_UvgmRv8v>$;F%Xb#`;i;Ssr1GIO$c+To;d^+9ZPL}sJW25c+*ut(U`BwbOAZj}zjFepv(X3<g0Qoaa;vPCg@d2Oib_<8d9Kdk;!UAOYZUowCLtvua6HBLn@>S}=;xrFItVZoylZtlllfZT0@4~bF1}?CcJlBh3WAqMcb$w26l|$n4T|<x<yM9TnpcTT+q#N9957q$5B@nVOby!oeJzms`U2g2To!(4;z~saw;-%iWiM1GJ@bGN^45`vAT6V^f0M!5hR*mS0N%DJ+l*#VvEV6a$MjNs<C$`;+wYEv?vDBlN9T@%|M93<-Mq1TzDj=y&O;a!Y^URHkTgPJgIuUK2M`$KwVW$QXdS4vue5s^cr^qV`RxRuw&!OO{AS!&c?+)zAJeJ#9=21Y(Ua9$J}UcEg=a&a4nz7s_2d<4NO658sv<J037hJk?K9K|H9k99=k#bXgre7b*i*4cz>Gb1XEQU+@*25k`X+i*oDc>Rmv17!pePH}u3Q{6ZG5qA-ZGFcHqR1eV8d^L!ky40$zES0+JKg1)=&P#>;RC0*%Ma5tW|7H{W-cWMK+TsX~k#2TM3v0{#2Pc-U(pCqJ`ldP(OV#tswax-xbDgIyfkE`E3hdH4*z%Mt(to0*Fmp*rX^_4B%wZ%guYsx3;{<=xPq4A7H@SK7^w#4`!|(>zd{!&LFS2B{sWYDNh$MgEavu=n4(UZkHE)o5H}{2WTi`92Qg15Cl{5N75)J+#)MuX3<=V^SV;>Yp!*RaXx4^Xq7Uy4o%#WT21p-B$^@c-Ns?L{~6^IJ=u7$zfy@25%#{G&zF*P6V6#A$}Du2q&f;w8<P*XILX}qyfKq|@#c9rp-%JVvgR3aA}Rd!3_6k-({%p;j~r2dST)a5_tal#%Ir{e5@y11htSjl?-`TYA&l1+E%y(ws^?oME2e`zrQ6(EIi}kw7a1wsF}+-{dPG#NZ7_?jSY54J;ra4oh0()dzA`LqH&?~|0!aH-tpkCpj!I@Aar1^Zv^iP)y72)?eJ3p2sf7ha^?};{NTtkO&|sF^Z$;^-UX8)r-6Sf}c561~2@`XPj=3x1zB|B4yfJ5#n6n>l8jhQ7xk$x9|8@5A0GI;5eT|`|DwS<vxx+PZ4oSFX4ijsPu@$h>re)}1*^=gc<n9;^#c_w$y3E&Vlc^ta_9#^eiMh#VZ!C8}@W)zMOgL>DF>*9L$k#?fY0K(q;7&5L5v-1bEG1$u4XLRVg%_z)`DysJnKV@y2X}az2?{P2FXVW3L-hi0Jk-=|iqb9qQ$1|b`k<(0XEVox%i#ut5k{IPXmu$$3|5sZYt05(!+DHgok~Nh*=00JXZB4eg*IdFIx`$wj5QaiWo>qLejckl+5g6-0aok3lQ}Pu6T9vHMDMDC8XNgbDkcMYmN|5nQX)j_?G3>Upok%b$uel+-zoNlx!E@YSia%@)9YUUDL-~t+cmqXpk;-C-%*{uWd5bbM4}+*$oC5ZL@YWX0on9SY|;w3ILB#Lk<+3qj$lgupwuWiE7RGFb^>|~d$t;q*s1;MU^i~k@$?(|X>*ikxG=SME2_2}wG~iX{dHulOeJ6p-}tYIP|pQHNM}6mNcs;-mw~X>|9Jqia+J-4(`YZ}VU#A6to2!`Stff!GYNC}OL`|<{d*3@$X;sj)(4T_2V@4w^I@Ocp>CgbJHn00SX)moZgAx=jMsmRnPW9vVzvA6-N3T1tF36=;esQA;x!-NbiiUVO$|V^?ho|a<7ekHHa{~#2&ARf{Hu_SzdL~xBJnbB-rs<ww)Ji*E)gp@UDW!#PlpyBA_~y_m+e1KhRT<pa}1WGe)wgm={jH$!3{d&)yNh}bgK^$oICbEM|C(2*<=o~Er!kJ!rV|ayH=T=I&rk+^hnXEt1?4!xyoCw9*gXzzUX6C*B=_=+3~w%u#$Z(uxkOI&;iluP4x+^7Ne<VkEPzG((Wc8lLWpTCYp${1MW;yTvK8~QB(Sowb`s!dfql;jVZKVW3851h--qOfI7En05@F4UB!ChBHfDD(f3diT<4rvAPa6&Iey#)N|VOB*uXo8DoRXl(e<jvR4{plIwPZ>Vp(N<qYyn1!AzPD4?a2qtFJ(@?G^f*k(|UURgkfQ3StMjgo4SlNw|=vxT>M*p@9ZaUx^HO<ya1Ej-|9wxs?9oP)v{GJzkT$L-EADfWjtNU^(fkn)r?oIlc?JL~zBSK#Uaw9_;@Ci^CP0hwz=YZ}&g(A_StA-TH1eOa1+{k%4(>f>-K4&ufj$;P*WRb0zc<sr4D!ONwjZ%3#?BzN&=C>^SVpo|PH4p>B_rQRj?)!m^~Rq#3k<64x&HS~5KiO%p1%sCr~|B-$w7a<YXwfT1*?;;hD+e$_&pQ?5KAoSAwgw4Wll4waW%=Lpgn!O^|vqsoOHjztSvSGq+Ji|;kna1^YI7=~J-tVTB-z8S%gGP;2Yy<}S~Rp+5Pag1YxTZ{Q(FfhmVDi+pI{|^AcA3FBg2&=uSQ~FiFL-lhgJ!!c$^X(y~HbU=%@(j*tMifw~cVtm&*6m6=8tOs<=a}Efm1JrvKnD3v0sFJ!&0u_#t!-R=Z}vY~5{Eilk%iP`?7b4cKAbgLwtRBq{W;$_^Dk1yK_F^?7Wi$(>{aETKPfoO`PELUFMV%5`akV%bhYW$PGzkq^48LO>!RZ1B0AX3_d%ANwz~qy*_I8It;esgRzQNsrJQPRT=Jd^+S3PvSZvVbxanV37)Gla)tsebJIBvk)ip?}j|M!I#hF7q9x&oIiro6Jm(^oQx}e1B+Iys=L4=W<upx@<+a9_zr~ajI!IA4lt3qz7-3E)xuMJa9*4rylfV@y<^dUeN)DT$#8U^{l`Ln?Vrq_Zl$|BVO%o7Er4i7v)>9pG!+l<j+4sU{V$S_0y15m~wO^F}$_;nT>!T6FMN_ql)NWD2D0SdD-md6u#@&OXoDUXL!C>uK)hEi_VKJz8<W6^h4?Syp7NT92s70HTrfSVDd3D2s%UTN!>`%zK63H`RWWh#<7ow@Vrh~^qA;o*3qa7#yuWhiD(aL@2}x5UO2OLveG9^wa8j8aI{@rH_sQldJ+29CrHCfOV5ib<^issBvO9wlfTT!HMp|LN`+8l)Ik)8~-8HNl03cv0eMc1Bg@j5%A<VVl{JsGcpvj;egT%+I?vmlt-(&AWg9ILkIQ(1EZfX;+y($?kaG0Of(TxRdIj9LlgI5#{JK0VtJ`1kWh9rJ&C?0~CM+5V|K-cT2Ig%Q|ZvJQL%_PhoD^zT%YR*ppNMHd<$?SRtQ}!1cix1PT7-&ex2a3=SFX1aMmTQ;RG#GYBbJtbIM$-=)M5WuJ__kaZyJ*Rz2pliA#pA@S4hwYFX%9fnuf!&7V4VrHlCcBqdGTtqQNCPxvt`8!T!&(RC%E#GYMH>VUHW&r^OBo$s4<VGdO_U!Ui(YnY75CProkGC$coLd(gC{M*0PtuF!I{aYu%c@|}e2Qd%j4!qbw<ChzHiQaaW)%#__1!cToiaFD=Pk`c{GRucT|VedNAx8}v!@vLnzJ1-A3yx(%xa<q&W|(r*}uu>QejLRYDNOg+j2)OQVv$ohOkPjj39+T&!D6uw+PZDw0^<~^JxI@uSo*Koc7p`gy>}~%5`{jDjdRe(qOhL&jyhNQg6H#me1ngVex-MB%Vk0gpSY)QABnz5A`l8sl5pwQYt|zN@_5_pT+`EC{lq&TOT(A1YsHIZwDs_Od(>DUXqd`=R=^53+Evl3!L04Qw`dh2kv$t^a%MGic9fmn3I{>8GQ?M;K$g&$QTM592^Og#&ZC}0o3SSgEH0{A`38c-LVYf#EI$vDL*||^jD>&IHV{tK-K>%60uX9M?kF{fdGw-fo}i<q~Th{SEK}37?19tFg{io^GQIUwzJQ-^fFJ{o^D3K%B63)i~d;-v3+A)H~JO{uL-~r@RevO6h%jIK!vwBW%W36S;`v~5O#LxQ;X<rDE0de8G<G9RYVM!XZjZslkej0k_y!a%E}@zV-ik?c0Cg7)3OI9RQ63UHcPfm3|Tpg2#5|g+*UdJiBta<drBXSB#d=2ai*kJ8H^zsItWGvOE{QK{HZyTaps0T!UuV>e@G;UIaV{UIo8!t?I0YaV7j9~dy)HvQo)smZcb7>F`EQ>$hhAPzp6U>J^Pw&;9LP+eMRt273NCV4a2oEdpksf9Pgi4`V?pFUKy?xhIF=4ZH546am9ResI)?kS?tlqVweiH*0dphnjxnRvnMuXGn){x9xm)1qOx06nrDIw$ef8ZKag3B{QG}BxTr$8s4$BC=8e*L;CziT(&jD2;C_&u+8()NQV;ZoX=B<=#iG8Ow<s=hOWuJRSi$=n8O71lWpS1ttwwzw6d>zpIUPabycF?Ie**k~jp(@%1)$8v6ocU+96cMmC=4RKQ=%>L>B-?Wl3($fYMMy*osh4Y+*<<t=U`=BQX-s)`N5rm@vsEPh3Fe#yr>vojq^wW4p1ZZf$N?W$%GYRPMz)KYmXkXFLTyl<SHD$LcF;ozgx@18%LCwNDY1>$N}6taQ04@j<2Mi7eN`3?mSFc@9Qaipbp$T%8?M?eaVOGoG$KXb;mNUeqtOqishHgIh5T<QOlAoUIhgQk={2WKzkQ<m>RRk+65Zd+=hrhZDfRpjU$3~eA~O@oEdxM4mX`%MTdIX44%=ya<7V~qy<2}brFH69129EDOsJD@zAsDF`2FtZ$nm0zICE81W;(M^mvvJZ#<exvVVHEtz;|lWkxI!rpF3XiG2Uuyx`moWV1edL{RSTbY>0{Ns3oHzEWE+Yl!LdaZX&+2s3+&vGM}N#GnpzIeSM?jP>aNBkzt`YP*N!pAqkO_<HrpR8*tc9$Hf$6xjsE$RKf}2WsW|)e60?kHTx~nlkM3t`8iOqsXZkMW+hH^<|U*aCeWacZif0Z1}|R-fp}sxP+K6ghg9No7K|c9vH;WoxCzd0X6;}A#6-s6_Ep|qeglPBoEgqTZ#x?_O3=heh@PxfGFG3T(5BCVs?X7BG8NgPbN?o@ggoqscg74{gxemyvA6R3lVdlKW+@5k!$r;<Od7ee@{O-`hH8|P_deEgoEBakLG;1$CeePde^TcGFk^f@Me|7cnK{fY}n-|+Hk^}__25*{Ie{O^xuzjsBqk$()WnjWZ;x^tO#f9?D2ahVo~{_J;y@Uh`Nj=Nt>1GMKaUtn1&@K<_EYmUKV(Xzl%X!CT8AY!}$YEhe4xSg;a*$7sc>i&|*%z=WwXm9yv+>{dXv-YM>3Azro$x1@4M+3hD@<c|}ri0Vd$e&kFdlxylP4H2ygB+4l~6)#2@}xN*cp=i~492lg6k4&w?f2E2(Gsq{4q!w9qU6aWVTG6ERf?aJ`Uehcl?kSEVjeE?%8O`eNBk=_@LFq4;6dRZqK)BdDe4PFS1Oohm_d<!MI`m9%82h3KOHXlPPsXo`12e$nI5SU3<{0H#kZ&*$GCHlCqKc5disZXIbTKO<F5;<m(lu5r2F(JaHFG#0bCnwoYH=HZ@Q`NE}ma)}wv-`&<KDYYjCBnFU(it{ixpe<hWvS@U1nd*08j!TFR2Mj?Q}SRg<@W-NG}Z=sZUHCH_S;G?ig#|8_fSO~8d4MiiZ;S|1B`(E`e-$5_nb*m+--{O4wEpZMAh=(CpTSv;40k3iP4_jjLEkZ`7U7vzWM6>7tWw;Ie&JPj}tl;2#vT7b(+t81&SSut_uD&BwPplMLdLnoa8q$Z&aQ($g!%6@j96h92y%<v|k~Tl_vsi&YV<O74NA`uknL%!WEis3|Ip+hPWXI%JEx<tRb1IsAlBQ+@tMx!a!v6)S`~`cb#_t6DW}Nj1j^V>Q)w`E9z2O(Vzj;FEc`xURJ_wsQ$d#J|8m>cE0IqYrU2Z=<h~ZfUL75jUiH=E>O&LKGls>$EHdx-gET1*$k}zy-hQ4WmdeMVxas1NL)u&->sS<y@sFlumQin6kN>m{%|HV9;={rbCj5$ArfMn?Zp)+a_L_7no6|3>W`f94>h7u+gM4OrU09J38)s3NRsJOa!1D_nvZ-g2})wPM!9jJ6&l76VAlfYgb~{NXrSFq0$`z0!FBw!Nb3>OI~zDO_W6~-P{cl{{U3p5$m;m=iO`<A%y&~a?^z9i^y1yfceSa~7IPOeAb|YpVJ3K=a!$5?y#GtvE($4hKLwf)MnsUDb*CGuxbk<SLlGRQs>bQt$I28F-b49NlSA5Dk!0jM;xFtDHUq@Kp|Ge9g1`MP8P+Tld4Q}B@xercc@N{et=|-Vv_S*7zd|tUCZPSb-~yOM(8Oq-YH1L{leyGqjWk(1(A0W#`Qtwsk&6vS(6|#`=55fN0#=kH8PgHR?1a9_<hqKzK0FVcOu&jI9ac1GGn$buAYqIi1}eCF2(WIs=F?BU%S}|d>F*|4CXjsn&Kx9KGKymN<#g(*LRRdibn3M99FI1sN&~lL=zQsx(}2Bk?3}4ZT|p&x`+GUQFP`BVM--K2IBF8)Xs8-iXkfZjsjVMaK~5+Zze|vHu&t6r53__^f%1uk)x2*u{zYh{{{)SMt)qaIRj;axrK)Nkox$M_!4CY*USjPEMq@5utwkeF-sr=Abz$Yr6H*1BB7BvHpj*?EV70Tv1Og~GYfrxa1}3=6yB*@)ptnlV-<LB+A52*_4FH`dC<>g|bb8?NA~O=(64ilF0Oqd+=g5JJ#G!UBxwAsbU4?Zy7;1bx7x68-`&!Bk4@iZ^lGdCCFt;us_5~a$JU3Fz@1|D29>ateJ-{%TY(p@lZEJZr2b_wYV^{Lcy3aESBL|3+wyHcnPvO1I;zY3rXx#WSDP0LdCD04J-s!5M@K&{2XjV4qN_2P!R<^G7Qg+szTliCLL8}i^SycR@Z&sBorLdZG`Cnmd1fot$6RlCmSSvmjo?s&oiwgA(aZW-jaWm1~Kgvt*K|t96b7s<=Yoipnc!NfDyAiuWr`0T7J=~1$4brbm=>~#YRHIQ%KP0*IxCzjzu(^H$<wqL$a>J?LfEKGvm&1RIWgT>NTke0^1+%Tb$l+(E$#Ra9u0kuJ3g&=@dqJ;wf(q_yuj%B!a|XK}-3E!wy5vIIHSf~uZ`N-E#Ot>X;b3;}$~uLZxX;%==LMdqz*N+7KYR4ImplsIBu!~e&k~Lz7Snoh^E((@ffHmJW^2@+WR1$s2FM0zDZ-u^06?nMP~tB5L&MAUmlQ<fWO9u4?|NRmbHq2tyPJp+Ij(rCOl5T8pDKZZ^hIKiGU~?{VVwiW>Mn&K;^#k;X$+8uUK>Z%c1Nd88OC?F7C-p@z7yG{pI(<6+oY0QB8tHzG~g<F%hZYj?QUqY!yZgmH|h~G1PC26ZzcUlSOMH<O3**trg1&8<s1S8>>&6bJR|%J+YPyT!4#n~7bgM<>P7m4IUzy!0~k(9$YSwbcmIs0DP!RTk#Mx|)dCtTdN71Fv`;W!*!;kbpPt}Gn<S-)Hwu~ee$7>jV{+$8al9mbbIT34_ZKL52U9^5Ll*6z;kj~=Q%3ozYLz(YuT7Pqvn@ex5d*T{kpm)N;%IsTa-iA@O<tz4D6y3e9wB%J(LoBM_EuP1XJ*?!wxUR0!PR&=soKnC?G88<yL^%;%TnAqmHq4TW^AE|0AA)Kz$uaZ|36;fJ;I>9h`?xw3fw>=R0iqN308Be8rN#Os?D`1gWz`*s!?(Nl85_67-np`enjIa5;2WRez{y+sO4-$bByH-2B<Hg@_7_Mx+7loA?coUB{@ArTa(~X;(F6@^XX*CZ;?V$@5sfsJBoBD)J*EdnQ*dScL$u3Bh!+qF@yc3{SXHCjK`h4bL+i28^;+pQ74cAV&3ge<E+L7r)Q;;uweGqb()lJcvH7i=hyzt<9E|cttd?}wfy59NvY>GX-rHyBo6}vriEB5Gb#C&c(g|Sr`r-BIKoNe6%1SNY+N*>HhDS9&a$Ypqs%3*#UfBpBA%tiT$ZcoiT}-e^d{cGG1=BQW3p$+iVmD(^fHdwoEc{rnuAIIvaIRYDpf>?_Fg#bdl`aTy8Lfj(}r;K-Rnw@I~NpXukwY^YS>iZ)7eWt_GivUtda-upY9X2&!JCB7s6EE<Uy%;W_1G;pwF*>3N`OvciVxYaR4NJhXJNmj7vBq!w7O_xT@)>5xhy!Rfl)~)oKftCjBIVUPO_ol4Ty^5yJ)KMR?vhmL}_MPW}|Ze+{keC$3%+>H-v6441Fv<&<4zz4Fbk74C)YCy}tz)^S|&Jxydk#Gq+#bkaZ$=~!YziKoR8b0oJtYuvso2b7-)Nqjbhv=UbFQscg>oU$4eue`E|t(A%~X5XcRad0%L9h<srklZWa_wCM$fPul@t*P|s)Q(z{%>y2jPAIE6mwQzzi5L`o$-?JZ3-Jmv$+z;AJsAZ3#OtOp_|7zngIGNG9e|L;(mrd8FRCeFHOLziT`wyaPer2T&f^onLuTzE9|f1Cdyq~w-l4_d{fV{>)E+oV{80r}oQSU#0fc%?+SEw#osRgLAb-0riRNgUGJ%%QV@;t6;-?A;v~0#-xOftfVh7hh9~vIC{Fs+bO{QiyxrZ*~#Qp)~YU~&V=65(mlkv9vsf0jf))OqK`@8zWtcL_oo|k?TAwW0r>5bX}oVvS|=lia@)p?ylcd(;(*>{u<5}8%?o$SQcvgATluI{w$lY&eWV%+R9*w@V!+iw%Gv<c3LheOPv7Iz--kg0rzZ2ZWVxjI;NQeK_?o?@?vnL+x#9>UOWNKzM+alh5M2dQH#uO4<E86m7XO}Ny=&V_g{v?d*eb4Mn6haHCX3uEH%{zkYGVNEXqYSiVUrcdMCLe6>Y#f^7-nY+63&I?+=WnPgeO^QFk8^RCbo<tBCJG-j<k2gb_19ni5D$<z4aHO|;SE^94lbn)3`>tQlQvK>2Gl5|@oMe<qC5sG>WgOVWmqIKCqfyLD#O~I^Hc|URCC1&_Ubm`C6i~n{cbb2rOjeh&?GNJrtUfnA@Teae8975zK13ybiZhWLJb+O!p;7^5ZUCNEV;EFCT78M907E-96{C_MiP6u=S;D=>y5w1-TQ{m>))HuaQ4U^b^QYnkf?Az!`r$F2i2U<`H6cR+0YUgqROS6Z+7*cN4VP}5!==T~6Py?4g8i)Oy5+|)w>8wl4FA}RwH5Q9#L=cy8~vejlt!p(ev3x2ie1mNnyjWc(bS+1ub!sctY*wPdk-hZx+_G^rW9o2RyME;wN0+6nD?B=Si8azj!Dt6F2MmgXzvupCHyJt_X3$?0;hqZ^$3nyWn!WXMM>Y~cI6k^SQoo4pYt<dE2H2~NXuUgwhqI11LTREUu%1nWrI+@%#a@bgR4@QCl$=}@BqoaQ7|z;{m!8ws?LbJ>N#02P+#&WokVLpbptnk2mcWIm^PHs^|Co<UivCBKF8ln3AX6nq|Ud=fS^`4SSW21F>ine8La`OIq0Wzbh2M1eGp#c?a9Dgj*7jUYQ{mPJmmNAZs@#!n>e~xtjk;Q=1k4C=u`L<YMw}HhbJ5Vi6i3Y4_E7bdu-&`Yu%U<%_1M#AziYfgd{|I_LfnTrI><h&9E9ic=4i#7(8n4MR#EcrJFyv2W|>+_-($yuM@p<?0b#5C8gkSBDw6NeO~iHyc@UpF!;E+vbhD<yCt$yw(<eO!w1*nwc3bfK`HStI)}b?zDN^Y6KnY;XC5<@c!>wmPXF5$THJ^atvW=iYYcLN8@>|^fCbumK)ot-s;+1)8Pw^#^=q%|Gh5{ewc70-lCq|?y9x(WGRVPt(P9PbGz5@R2Ta9fRVxVlr>u5fG_Sl`h4*ej-{?$Mx#dZ+?^>tWjNwzuski0?S7i?it)FqUzKb3m46QaPU0tSj28U4V)zSE?zX<k9^pH*mg|(3ALd#!e)#fQbAEDR|@q6XxDv;$LtA?JSWrh=EZF`9Z;fw46m~x4@zIztCMbB*$t=vljjsPZEc7;Z3c2wq5pD^gBYq}qfk`9cfc1*iT9V`_DtLNegi$+|du+BV|CN(G@2>Nlgma>|%MIf5zk}moNIt+x9Oh6b##PgxM)LCebat5}-F$>S|Jx6XP8WtuI)do6CznVYCp!++#+W&hRsE_H-B_bh;wWF%gBbA=eRraTW9P1lmsevIL`+TnK2-?*@VA<A#hQ1gg{j!+SBbO<S4ml8qiZ*$^;zDb~n(8QNW2flU4jQFfobj)v#0uiR&h?Uk{dLAnRRJ5*1WEA`NQCCqvT~9Hwt}tNzR#mvSrZjU=BO^Ff%E}vjXJq~E_@qR_9F**$1wna*AScO;bTo0Uw^2eQL%G`+nwd#(5w(Xb(Xj;&Iv(u6wpW*1^4pBE9GBnnglG>H#n6dwoX#dfFerMkoxiW8x>Tevw`l$d|y+c7?Ma6&HGW}uVMHdK|Tk#4LTaE{t)0vjf9UbdZvo8uSmc>@77;`uLDPM2aj{QYp5ka<-)a*6PVM@U}qA16TpF(b3jjH6Td+9l{!6EkOMq3cHDPtcPH+Zuzmv+rlE94Nio&(_rcs@ktrR@Xk6lZp)VB)#bbD@f9^D=VF=bQDno8%=(m@-nuG_ut?n3HkgJdLi11&z@s^SF0nYhq&{h?k11!qL=SC4CkfY^nmDmI;x7TSj(}eLUM!QYzQl6}|VpiaRnX#I%?#c76EK9m*Ws`IQWxTLBL0mlws$f-&EFcIVJWK6u<yBk;(wd-_<l_Es*mH39dA<jBfv?pul1>(&me`1!043^oOSqUp*W<w&#3nTa?e!~r&D4?ZXm8Ty=8w>((nD?79!m#bD_B^w2~zd%C_?c&?(r@k4J^&pVh3?<u}J0l5OHXozD0;L2H?{DSD+(Vvta)Fw7ceagF&KSmJFt(CPZEF)j6<R@yd?dWwFx}=Gh7?URF<Bg$gsn-1LQ_H3E29DX=x+7UTMd1ByG#RH8`CcC}oA7foLnw<yu5)mLP+V4OMS+^Y*440qV~E?&SrSvhu}BT>n})W`gb0}oL}DrPFEz=to7tZb5#t`IAgOG}NARk&EVamnCFIsC1jo{F3yEj8;G7!EoACc4Mxo*c6pC_`?odob{{&@AF&#KUG}&b#!$<cOV^|JCihe0z1?Be4CUf0Pm=HW(-4hKz^fidW@FVSZ4UIk{g=5l|sZtPe0HBsl})7d{_=xqy56sr+Be(8LzV4^1ssi9t);)-PjaJrnQnqt;ozIFN7y>h)lZZ+r)T+Tg6b*GHDpOyh1w?8k0)br<qUP1{jtadyo<@0im|K@N*~aSrlPfoF4$r){VIgiEjlOUE=mN=!XuWS;>-O&_IsQ2=o+)Gz1uW`axD-g!~O6(&SxfJpu5k(XRidl4GOK3*vl8UAq(8ngiux0Skr8pbLE7<0UV&W}zhsjHVVr|`8}x0NF?DOo26x4TQq8Vfi%L8Hl30|AT~!*Mu*cDYp$*(?S^gIF%rsF&`UKb8Wa$Sjc*-?ycYGYja2vU_>~o!0)0;=(JjvW0mN$34h(HW+FddcNatcim*gD`RfyGikD7ysf&C<Lo&-9I1VsJFC>mJ?~{Qf<G6CI|_~Q-0Q`<NV>beJOiA>^|V#b$54iGbQIO#B;&%YcsNmomjo+>Ao*7kxQQ&gNNg7~8ZN6AbXD&j9WA;BW-4S998ul{mZvNRJIk8<8%(g28(<gSU&w4RfVA4)*wK;Dr^0?xtCzc^Ow#y^_5+BBg1BAszjj-s$@Xt>L(am-8-zk{iWh(L5>Ko+Z>mu=>~QxI{a1UGcmZ&{1^jLyC9XuWxQvcV=GV_L7O4pnXecEisH-s<WU*M+b}+M&JAFh|2LR^NboOGRifhF>I;O?fAC@-^KPCM@v*C0F794}H5>;Y{XFVEn-RXfW3|;gsxTp?dBV4EaGtwYIX7hm1dL7;%`bx+}wtY+ouLNF0*)rnijC4U3SxWC|vnhPU)B!f=G;`bYl_ZM3{ZvW^bfp3R_8Ls!K=K{zBVs+j7U;imD^wrI=lA;{Mk3r`1Ckx~F5iA=-JmC~I0gFRWQqyFiZIj1OEGQVpxYU<KN23i3^K+Xp15p|SPLd-{3FZa%R-(50-dOv5cvi3Gd^pY;*=vXxG|)|wO0Qi%q8~oL45ziC=J)2EW40NikM$BNX{X!X2{p5Eh86<dt1sq2+cp;6?hGvx);U`9^-r<gfQL6PS}UQ|8qeloOXKV!?L;S6{-1s_;Si~c{g9OX*GnA7Uqr~2cLY%c7zze{22~ck4X;`fL9=AsO6y(xSkVJ6N<Zjs9xbuh{&@8W3Z97rOtKwzE@t6So&<+BtN}|f1q^euw`yV=wME;109$qm|_ERhvFc3Rtp>1-axH)A-RpNZEBg>UiJjvBiKoqjS2Q62r=yX2&|)^$MArj--{&KN#3VtI>(O!XlJ4V8+iQ37X%S?&1s0Ccf(ZpEP@zO>l8nP-;j%N7m|Vr{ooNN5e0YzbSUD9KTP+0;7X+&hE{_d6&O*&+LB(63F}@?Gq(~GBHLI<R<$AkahLv&8sN_4vMmEiz|tj6w3w7GNQ&KT0Cjv9gAY7mm4=1XVnK;Jp({)0>1BTLxYkGRYx@xXO8m5&2=*cLZpz7YA+Vr9Y8eaBKcuygygwqO*8_c_=ke*UxF-V1y7o*jRFB2;@2*9n#3L}p1j*Lc4_V`WqkXB<q|8?{$P4t<Rg<J*&<W@hr=;!861m?Eb+B5t;9GyvVU$y=aK_Um4oXSZ<oC?ZyMnmehIgoik$n3*xtM4E$!`FFzjU_Dl1EDs;0P)r_d`u@2CTD$SHhbqMA`}~DAWT5G!hm*Y&jdC6b#TorRN>Lo58K@WoME5@+5)&GaLz%W`D6FBQ_A#;S94Ihl(l=WpMc^39AlIbwCHY{OU}Q`|yLgMu?F235#L9i!ps?Oa6glot+#$lHgA2+vp*&-Hap#Byd)J&MlB(0NMFy*2R^pAj@B;PihM4yrhsy=$l@!eM<$!5{ZQnr(>iAIRGNs$|IH<ACa;)dXsy5ECDmjPvvzhg(ub01#|W;HH&J|FwD*|q3qr>5_vD3c<Ny1KiW)^EKY50PB*N5IguI=X5AAswoXF3Xki|&E4|?9)nuq8jSff#ZL=daOt~875qy&<+XLX+ebOym2p1O<txVMm94KVpaPT_vK1uHOnxSKqB+FoJrGRWIK`?EA4*L$CoB0QHzDZ!!^H>CQ(!b-gX}k%+9|_h90KEs5qkcgjJH0}%S<kzn63CPZKr+%RDcQ!#N@NyOOKdTC4v<HMsJH~<lleN8k5$)m{+6xIQE4L6bz0R#5H<6iPXdIprstcFUsUUvdYVJG#|6C>w51G{YkX0A*pfTzXEZLDe$z5}d~?ZjJWbY;faA+9mmrv274mi6N!(6cCrR&Y@t~`we)Bk^Qw;}%v>R3c;0)Pe9*$eWnYw)vfz2Q0CM;p)bW*F`zD}AQFigkSWe}Fzv`>Xy$?ab$DxmXXDY|`hL<W>AX@6&jS+=pd{S*D-f;X<4VDdy}>8hmFg&ClM1l`hj*G+r%4dNOD`1WExb`~vY3gywT7dT&Wk{6(1%u0vM<kTCJMUk3V|2)l%$SS}!1fl(KX3Jw7=~eD8d$n#d-7Pl-dN#6^WRK32P5>w@hEd@5Idg_Rx8z2su7KxjABubL?l$<8TnbiP1$0)-yx$|MYU%hYayEbIPUmd=sUH;oM0_AB3~K!jUTKeJ3}p3q6zcOQKLihcK!%$10Eg=u;%b+C!P|Q{(*T*cQ4|mx%(%i|n=kxLuTOc%LTMO3(r`F!fR{iQgD*iv)_#7vHwS9GH&2x=z5s;Z@``b-bWFRC1h80;Da1^l@-NqMog37z<YHPC?E3cWa~lhHVA0O*$6@+zt1qva!TCJ72Vk5fNquJvezTSO5&F{6r>X;*!GCoj{Hvk;=Y@#Z=c)8*oy3G%^D-8}%&bf&qu%_E3=E<&+){~<r=sL-pi8QiZGHT~P)6cy^kstz{n*_Q(DA)<As8p6Oxo&6;IF#qq`RVNOJ$=%f{FtO#-Mfy2v!`f-{T@99f}aAF6aURYWDB6i08Mq*A|%?W9n(j#UE~)d|JzNuP9Q)TwEUhU^@ow{H3V8C}Re9ZU5(jO2DiuIFX74aMa>2NJqHEVD=$)4`>aX$lxlY!OpTIc{z|*Z1HtljGNcsESGH#6>8=K>CuNqO1Q-Z<NeOr$d3|1ESt_m_@BKBJcD_%9Kt@F87XtxWV6Q3N!EbtCuD%Np-~SB|G*6(jh1zDbTo#c7*5+QF5tqP9sp<&%;I5FHT+1+-6RGIli6Ogc4!05(SdD}VXiaO{mT|mp6;T?#}Woo2C=j&3Wsy3ZzSUOlzs^q?ZD!RHHfH5Y;EhI`kRdlgKtd#ne@w~!8t`3l#%}!lTk8250*|J?XrSORIK1BbRt;DBR&*nhzcEbajJLKzS<=S>IEs@EQi&5jUKK|5qXfj%GsH-A7-utp|uR$IjRe^Gm8`d2;d?8yIi~9&f|DP_D53#hX<mA@LoI=)P(TZLJ4;I;dhN88nbLz&zK);`pNZ1isKC7IlY+{!9Ya_Qb@{yxQ#F9@&Gh5Fgkk2Z4ft*{cQ7EX5K)Sz=7sHa3*g%|8;G5X4tC+L(IzpM*gGoOxo$Yt<MW3NU-hsyqs=_M!AePbOa8g%)a44)<6d+@!0jVHGFch7h*4P{KZ1K67oh08=*OD(d!iqDk2uOD3j2;IXdy9f*9AlC10p!|F-mnDGZsfg@y*j79&MFd$7;&VTuSMMx#5xK<JURMN_$c8k*huYQ@Lq!eCtNH!>o*-+{S5pc08M9A^HpFvEC-RtWd{%Lc$Sc9G`t&wz!wthW*0b&^H9q3YcC4pH?qePh#>m^B&W@OV1_pZ{3EPdVYUF2Y2;3PN-TyN9~wTLixF>aNwZ+JRZ#aqz4^WiZNkm|oYiNOFMqWrNZ~<+$5F_ZA4PL?G}yg?ng5I!UwJurUC`2=%YAK?2asV#8mING3ss(^cx9H22MA20CXExsWbNfJn{OKB>GpIjqL=a5xJYsRnKL{a4?}ujAO~;3djx5KGKdZH;yD@_eFNuC<%)9UA${NjA%~S1v5>HBiJQk<k<&U2VZ(LoVOP{*opiNcXEyXfS7lz+gfkLMVwk38hIpN#_$%NAvjIsAcW7vP|~P$0CRcYCo9Q9*?e*^D|LiDu$g47v9ImmuQwH^yQ?-!&L)~N%MuEpNzhMvR`Xei0A+80Y+0m$S1>=@6sg=4F*ap1B5?t2$Um7DBE68H6E7JXzi7+*Ko}t$g}^ohC(RMa@aFIxRoJcU|>M`Nk5h@moQVD#%COgZDa@NE~{SuDZ?pdy<w(+zz+*^^MK0t!2zf1R-d=gIvz#JRLW9D`J;LpbUP(eYH#1FKUAMGUNsX$2dFwkk4@oOo>f%l&sM(lZ#ms2q7@O+$EFw$t6{Tso5sJVD5??M7zEFL_4F}VXCGEqJF!MqjPsLd&sbd<PpyITrK8d)<VIT9V+DETb17f#+8c!fOti#bjV*Y#eTg35B9q1;2%L*XGT|Fj?Ubfn&6x`dacmP`oVsXJ@sL?JfPDXszw+E%2QKJcT{<of4j2Xd-2PSYiJ5QG#A*U+qGgh_UHYP6-^&G9@j!WMGf*?Axnab+K!dBm?72awMDs5P*PbGzimTh17c!dPhdZ5T;Bb#(4MoHYzyew*Ctu^+XfTMakWk6S3|UoP=3&)r;t_tiKN|M&?JMwZI($jdGa)FtEda^M)x$y(qpux9@<Qs?Vdw;gH77v`$sx3q)qllEyo#C;=^_Uo*OxUnjWO~vCx@xjKuuIDaej~{qaxnosxm*t6nNBvGu=NkU2ux<d&bmC%Rh3n(BW6ZbCbpcl2$GIfY&DKv5Qj#_x;&A#Mj#xjq{_EN(VInx<-EKm#Z*2==xHvEBg|m)&JLHf&}8&v=A*sEzxpBYi-?gPy3~{B@jthKKzSta6Zk~1$kSfu5GfGHLYR1O||?O&@?LYF_8%dL|o=@)#Cw<_<^vwPZGST4B5u8eSBZ}EuMSjw)m3c=feleF0$^u5n#{YlG5YP&npRt?oiAn(}&`P!VHSTK@iNoN8AYK*?|_<6IR*^C~xFVtH|$&*^9AZLPAoZfFRewZpSPCWo(h?*NA4<T@8yuA{`S}=6>#y6OML3tVn9%8kue;q3ETOKg<zVhnjtu3DGf{2+WGQtLDAr*Sm`eHOyYkj|Sbf(S<GnYzH(&+#rgm`#)UH6{REW*7so7-uDBR4>fU0*KZxGPs@9Gnk<HZl2axKq*NlB_@dx=fgSZdnD>QhCNJ1?RE`Ax=W0g~R0v_L8MB<muJuMXjg6*99@yWV$B#u}hCkf|+UxbzLr$+p>Dnxs=k7Dza?U!-zE~oQzFw&@Ml(}Q=^^k@CKKuT0)@rA0~{74MA>Vjo~1$f*2+c-OH4cA437)+@6qFW^%9wAmr~P(0D~?B5PFKe(HXz?Y0FC8fMs4Xut%wk80oPp_s+7{4tYT7u8G2JI_1tznWM8eYin%$y{R0T7m1Vs1~G?agx5rRT|V3`gya|YiKNY3tS{pz^_}4nE7pPK->sG{djzSHZZvhWAsff|K7_l53j6i&-a(W;;}*|Rs;Z9%Ck^i<b%Rcm!5pPglCVC`{Pu#0?BBKvsNb%ZFcdwokCqt<vu!bTqpZtHkEr6#WU8m%Hz187^HK1filD62E%<jM+YDxOa`YC^d)u%uSB0uTBH|Rt3ln^SZD0dUW>2QAh8fjf62y!`U=nTW%`$#47aEbw1P<euLk5dDhJ$2hI1Er*7#_)#4YHChyM&le^=Cy}opx2Oe$$e$t_3Q5WTzwkL{0b`N$u0qTThIEeaflz6A^V-`&ESf1&cO<iKY5xzEJEThf_xoJ|#NXzBvb1oTt`Fg}0VdLx@SSC#d0y2XJU(vjEm$cSzm@B-6*O1DLR^8ZKDzI5b{C^!}<B4d~Iuy-)gcS)DQBCUU77Kh9qKGl>5fS?>`CkTEyj5s)o!B$;yZA)5R$y8f=oe?^s#3x|80rx~`zIp++7U#yYY_=pvcIiy~EWh(T*G^LcU8mc{FW-A*(qCn^HjP=#wUe`K2@i64r;rcbQXFG;v4GYHW-E<CDaVwD~Woxb~-W#)A6Li2a_6H)s@gnqoDf>^G!{d~xm^V{M0DR#VDJFxbk%IDGPvgbPJ4KGY+AVzwTi&>+ATSt4T=U8%gYC(8GsOHdKkHgr`MFaKN-jgxglE^Y%2N3mbQH+KQ1Hi}#oqTaaGu2L?@<;r@t?o2)l0ZxIIgo{n~nMV^N_!eGG7@jI>$9pl8$XH-ZCxU=%fqs^1<gXq4pDnMB=4QF?$_j3;DCx)vSS;y=1;1#y8ZM&E;5|>|h%OYocmN1Mkrsm%FVXv#->rNfh{#ewr`9&@%8cPk=6-CqFLWuW*+pY&*d|yv1&gU&zW2bK_x*M3d$brI%W9p?GWlcl*mP+9X{yB;~>8gBaJSV_KW9I|MVJSPw|)?pr~ztZtjeyZ!eOR$Vz?9bfi$2Ddb+TuXvN9Qy-<z{98$bjWx11Au;)F>QY1Hgy-j7jrkESHXn6wf}shgrJ!Kcmpv~jtqRbm<1mmgCA%HyZunK!O3kTq&%DrDK5CA{-US7HMhIw=PbDWtsWRC=}CRDphN~~pu7RHI0H$z+8cqhUF~l!$AbCyR<_v6RJdOCr7Camm2qNJiYYxnu#6b%7n5s>1zPJ<Yvw!CV)A_$y$26UMlKoIYs&$!MdLgGEB+%DqHii;s)F3p$-4_B_fg99oM)tH6bbl;S)156CD}*r({<wj_$o^@Q1KFeVm*}w?dx0C6>J*TsGL`n?&<C^g*AZQVuaP}CV`5<9<m}53lz_Y<DUp>+^`8Hq0N{AZPcZnmsR7H@Oz)KXgc(B*?EUKmk*pyuK|6=aYI+~9CzruOY39<xkOu4PuffVG29AyN#R#*0NHB(<jCUoKfnUm`ity9S`#%uo__$TRhqD$`GgN<rin_HK|r_Py&BS%UMHQryu84kalvZe8yTaki>>)>;(1IwI$dI%jl2!;nDj8-0*0p?i}-J6a;fw76Z<M}-ndvV3`AFy1CUk@v_T+~+$Cx=_Qv|S+Q{#gF=n*IG236zs8b8E_y@k+)rd6bMnsLgR1sL;ChR))H{y&?fPW)=4Tx^FyiUXul-kQ(Q5s=1mn?iH2JKJjMI4d?5q8LOuLb|v8Vw~NMmMueYgJd-$>s^c7ee`)Mv4qMF!!~zn2+Vx0zOjT=ByQ(Z0PFf@th>7zhtO#a1U!C{Dxu(TYm7-=?0Rz7_ffBj#QuZRtpUQPm7m)Iw%L11xT(_oYV#)l5}OY3Q}=Wa?yK}$b!eV?g!uf^Oz)zJ@-r-4yu=0etZSI8cMl4L`%^2U$4!=X4H3~iS^{49jU(0TQn`=fEM_}a%(!DHJ#hG)V5VY6ciqsmC_sNYxjk)$S=`;DoyxH@octDCC?fyC6<7vs4$dNVjoRVNRUSo$<yM`kXC{gIM~N@j6H}{B#A0pu*`UhaVc0-V<@IO<hyL?=Bn@-Q0>-F3k*6(!D|epYH7Gg0(kZ#p&1r<f8M5&zzgN+e~PM2$i<$9VrJ546qK;3t8{S_GDKO0V*&>7vL4_y7VvJU&ylmW8jj48S_Q8u|8Y^!K-pRvy6$|x9j3xnbG^Ag!LRsiDa?b0-C*|DIrild>S9vN)LId2^kk%_wL%l2qO}<b8AlAgQak;G_Uk&au{%(<s@icZ)!aXemBs2Q7FgPw)ii<&ATnmC)@XnvMMPCv;<%a<yula*s!uH!!rp>9mQ~(sE>Y}^kCA|MK^5l&AZr@B9bV0O_54E5ebISzOu2S8M_s<<GAx{Dc&lGmv{^sxbC4MvBW<x+g}705U6aZHA?%KJ?+R@i!|^@r%W&PYS&FFEZXh+yU{oY}1+zC1s<Z8_`EFsjFF7%^p>I)%e(2b#au>(vxHVcpU<!XgfRh^p@I!Op$oSbjD_vm`GnU<PUEXPWD{+H^1J}vBPY*D`i`6KIPVRfKy7I%~iTsuJjpPl^!{|JgGAn5h=!lTV5E+>0LI(C6BrnRedD`S)rAXlEMzLjwEz8o3mR++dPCOVfLbXga56{?1a)Mn{!U?>z6E2QCeSJ-P`mRrU0kk&X<1Ah1heEC#Ik1#E_aj5#-osrFx*@kqr8{M}v~W_k>eyk6h=GokD2R-0gI^|xdNca`{d~;fbz8*rwl(i4h^!B&ku>PyGsA+!LV+tEYx`EL8xH9y_F199h`1+Is^J})<1q33L)q^rK=~rgYxlt9@vJ+TjJ#Y(!B-?$tifycZKR(LS7MYdv4`18rq*xUS9Y+b9LEwIshepE59~vQ{rFv~K0OSjNL-&SCPfvoMCX!0d&h^z@M&zV3Y<Xfy&Ou!0+D{FpVsEEaV<ZB9yqDLz^ZYX9AYjK0HJoLi-sY-fy6nBgKy2S7BM!$j1-{nO!2i*m+QjZ=*9oG>n^ZbBquWPYEg5q%&k(b8Gr<!`K6dA2f!;(k7N8|+z{)Du7yKPzj(3t<0H}MUc{ek!7|mSNYmCLmMS%Wm4eYRPy^NQh;Np|!?Pk*o@iM=u!4wwWt1=G^k{dhnrVa8qBe<iBigY<q!);=_&2aAioA7x^V_8kG<9t&REqq<Q?p4-A4jfZo!9;-u->k?A2hiA1%Z7CdQn<V<Q4NIcBJO_6xT)ui!N>PbT{BpBjgI^i5AM4NYEVef+_`1Yrsq*#ljVeuqF^7s{aa_;6tT6q{1-Dva2Bj`g?k=Dk}Rfx`MT02ryC~vn*qzIbBm`wD{`EgCS18!F@b%;B2551hqRzKsnROEE428Fjhc{>=xe-wz+gS+H<{08Pn6F(^T<CmY6o1yZeqyZ8p;aEAPHcAY%(qy>0E7yI>P9&=#_!duVe$l*m?IV_J6m=6**MLIPpg73GCAh!m5Cx8Mb*+qiHp97g9z8qkctA+GBswTr{pi;(!*UI!Z##4yuuK7*kIO7~uN%M6`l7`iB1prcywT-ZcnEJ*c0`wYqb5#P9b06$A(^veInxY)YdDiIz#Wx!CxWOhz?G4+KKiMHJDW*!)OuF2(ml8$90{NX#+uhG&d%p8VKGNL1TrI8h|4`BER^E6VnOLO5``&;S+<%u~-!{s2;bQizHixOTIPk9yDVe3mDaI{qPxnx@t4kTp&;7;cR;Kj)lTPnI;6m2nQ20M8o_8ah6z<GnSCEIwLe^boBVVrf95I-wR8sKhJ-SCm`ParS1HpVBG|C0Wmb%aRG%kQjj$MS6TVYoDSq0al%WMOoU7qJOPH9_n;YA@6<CiWt^umKdu{;$R>@!@ifqo0`ndW7&=2wtI|iD2wgSkB5kk7bZ7+uqPzc@@fScUIuDLp+9uNLEN#VE6&1vGMWK0R-9ySqD^;I8xLR!U=6;q+soa!1D{rK?)H|=bZ3-R`|vuyjaJ;BHfq>uQdiW%{xgw7CkxII4YX5V}OLT7(T1RCd1ss<UDx=QkklWMlHgjv`<sRlB0#@DNlxU($f)F7PgU^3pQAyoY8&*mjVM+;#GBu#_DCWlK6cB;thG+Cey{DeeOzPn1=xM6&(dJ;>1~kWxUh6gDvNl=cB5rxYZe|#1;tWElSgVk1To1XWqLO#(64C-rO+5cDyH3f95#26_7H5*9`x;%$*H^Le?04i%Z$y>^v6k-SL=EiYpNh6<68NGF&3qmqQnODa6mAg`aBj%BOsY8P}+Tf|YV9!e8NU$O^EVW701|1DFg}8w@@V;gvo|MvT-~CZJt_GnUz$|4Ew0gW<O_xQWZBm0)97@9jW-d3Uo9l4`LD-=mG(-@OqwRS|NG(8|03`Li?vdCZg44?|;0Xn2*QnXUmnfc%ok1AVaW6eC86!R+-W-nHn~7slvt#Ufiz9wj0$;7ul?0{^;%OF&5j9svM56*2QYK*Ytw;3UAqzV|+G%4{rQyDAr@WiG!F<X?vMc<S!<Zb}-)665PIgWKrV`HfCs<%-n_6kR1-9}jE|7<{dn#SBrrFG<Eko+ABuKjN(Qt$U2Du?;l}_GqalBm#!?RK<~kH_Iy*&>~QKO{A8!S=B!<O4t))bOZMFtG9e|L!=qPi$q16nH6bYAK`X}3_{n47rjT6@|IxL_(yj>xXVHnTH1Q;=uK&!ouI<y#xdzpeia6$+)l{aKFWkA=Q*L;e_4|UevXN+X!M07W6NX6<c7HUPGUavLC1AQpwdeq$}u;zf8tGUlBmDC?5TEC-HxDi2pd4ctgetKtSTq!148sDY5NLWl=|A@e@-wfYmn&AG0d-dB^31u^H;1F`pB;*efD~cB1zYrUbaO~<4w3<FqjTPo6(~kq93*IB+Y=NKQsoJP^d>up8)6G9{eN6Gp^_YxeY<LJVmvsvHaFw034<atl-oT2^}C!%$6py7saDg6mc2cyMUA$k+RB1dQJw*0I*+QhO)vI*#Xf^(|%+UuiwM4zLC_?W`u?X;WZu=Q{m4f!r+6%`rv_aLzpr}tO;9cr^Zn-)`-KDXyvT+am0-Qyju~y)@lrepkS!y4aIaOc0j+qO^-3kR`9w<NWer42u}om*DjnQ@$<WA0M5C~4_9(kLk=9r*;ca23O2X$_=}KoGrB@T3W0Rkb>|y?$8)fpb;jWvI0X+(WOtDL3!s-EC&weyGqI{mJoSbN$u4Ch<IlilkN{<5Il}`-dr6YzE`buno_Hng>qQ5c3lJSbO6pNxvY922!vxVGjbDc%6NB*KZyMq2x&cmo{@W1sh>1r!W(WWLt)Rx1&LzWH3$Oy=2pM3x!KP&Ux|)Um;;dZ(jEcFNK`MC&Xb+%4npV)toQ_cuoZ)lT`>s?J$O4^tjZiO0puFsbI)iaYGPcP<BOolynE9CzjyJp!M-pKh`P_5$33U+tNJ4Y8irU}MKLH3nxC6cqfH`tTCA$EZ7sVV%%6)O*-7aE}8+Pb-uj%fMO=5iL+JKW-LdA!L?`a5=L!1>}FCYaN6j?e$%ZpH>tY`Az2~20L#$#8gq<0~$6m<mdFEa=5P@SW<Q|o#0CyqDZC<#<a2$)?-L(M@6gHq+J)-|uOafEq;i^hc*f1DXZE&Su}d&#$vQiH)4^Q+=^KA(gH(Tx{-u&4ta^Y#8iB0d-TA%tBomp@#(zIe!gnb`g@COA8e@FGkeC8Dyv`i{B^NyGBg3Zy{uGs?eMb21d>=#WREr!qUv-{3n8t`Z{D-~d?rd&^o!v7lHQ?L>$^ER?mNcc>lB54Ix*9a#f`54rm&qN%c}@w@7bc$gL!soo%BvDwGeITrO1=M;yt%3r`h6vBr?WCO^pzGVlOJEJ<}j2i?{k>jh-<jMnrRGx+Z$etPd9(|OqQ-DeSD$5uNk@!_9cy3$4-u!3B(Hg6zTOT}i@iodwbbQOe#;Q`~tg6A)0Weh*A@kCWi0hkW{Od7oRs>Wfu{Y3IiHx<Y#s~a<ge<aa-q6>s1|aBf&^R*@17bz^pQ{+ze!0L3JeR`B22-7z6u<r}FH5MIzl*Xh(G+#t(|ou8H3}%?(pIPA*NjuB3Dnbfz}U17eC=V9CC89TZ+i&wJh?s}_<XGnK!$Z_q_VExmw1YNLkxrL(hK|y2m6#AG&o6r@##W1@9UU@x!H?hVaYtvX70wWhgn^ar9bq<rRAdLHVPU%2)`+7F#JToU`;$~8P@W!_)-{vhHQxqpQe=(<rXqbakA)4onhKO$NGNv>rrs;l3=h?{5tB+O*FIwS1=OOiXqNz7w%U^$t)0i&BEZoOfkYHJ|dS?u$=LGn1LHG`VJl^8oP%|1c`*3aM~`pgtNdqwPoH1kjaLs88CIqFovONiu$imuENG){TGJ{zt1W-wz^g3jSvE?6^;aXXz@UpeLGbhPBJt0CyK*+{7T<x5Yz^-;Jxm9noaNt3&kJLpvYLmLi_`1Qay?vdCLibGZMv|ywcn&BXiW?6e#87w<C83UWdD5AYnX8JDsPY*o{T{NwtsS6jD|Vv$kw-oCbHN`BaQLQoY=lXemWpq6p(An5^{QViGWK_x<$DNEeQHSAK{@Q+<Kuu;#vT6blK;JPo0}!!ECD4y^egQ=DMsB&C%H#r$_)UL2P&6J2^8;$u*Ph9eus<E|D5ogrBC)L5-Y?E5HBt#{IZC%nM0&mvvR(vSCefk*+19CA7;L+mDMrP;(mjVj>Mwiw@iC)1T7eBU)p<L6qB6mm__nah+z7C7;_crh}^e~-3+3iLl?r>m}cfmP3w?De7<G2c_)1PQ&m@C{JX!ADT}PU$_ma`&7vaRWy<AZo7<51#(MQI!aoSV2Zy`yqnJE4czn-NR}ZT|7|sNTY=ts0ySa!!FKy!cwcnYvT*0@6!82vXyURSU&UeDP~<vO^YPk30vg(B=119+KV6XT7SgZ_n_URuPv0+6_ZH2D(qF|+3h0<>;s_j=EoFc^11#7lUh18p6xaE-TypT->tx-i6mzx2PSug8siE@^GgV&`<nt>9D4U|9S**Q9&ruK-Ay2v>Td|YCw3h9N`WFC{@UN!-m;|uPNt#&Ihpbp;_y<+b~CCo$ujpviT55F9PvA=%si4;yCza5Y5UkAK}Uu#KSnL7gwHNCQR<TdBJ-a*RA!lnqZ<iJKbIiUGV~4#?t$=FRS(EX87(*zXqF3N(%IOBz<%OKCxt?WhH8hZl~gQF4>AM;kzElLCX>d)z|zM<>uR5~L=NvP`tZ9JjWP3Tvp_ARJn{zUAtO9$C2o;uqL~+?YrEB;3@+j}$pK33{YogsLX@}7=<ZP_EIc-DjM<xpa99rg2Elt32*>d-ft!2Z2LSv~mJ+hH`Hs$wL@@s1<<eQJaDKXGOr8Q?s3iDMQ3lR~!{bh1$5_e#IJGwU!LOJH801qbQAObjg;E<}u9y!_Hk5&e0k>$lq9K4_*`1MtP1Vdo1dTWJQH~qM2s^{~<L=6zM%;HGl$~!2{VQ;&d8=$281zZ3bRpno?#&O~=}dk<L5cx2<GI1;H}tcD_84m(X6-x0v4A9Fku9IbiX$|X6nL%a_?AvZ=eZJfvd#^bJ@#(M8vlDE=<6F9S(ym?F_w27O2kp)p{Y3mu$2|2!mhsbxXQID)A3kueUxTcwz21PDk%AOs*eIkd5l`0vH`tfjI(UnfRH5}5TV%EFU<ZK$_NP#4yJnY4VPT(WF1RVSm#shH)RC0U){nq8sq??o<oS&W2pyLvByqA0Gxk)_9QHMEF1EGnHhQqNy(t)&(FW*U;uCpnRpTbVEKWMJSP!((_WXpTCBnlT-pWkcKl7F1{y>)%;5t?4+GEEANx86JY?R-^(I_FG0ruM*k#Jlg+GlVVcj#oHR&C37h*!tQqMK7*22e}i*F+j9#A-n3%tV}Qnu(bmRKRkXJ?5iy+sJDWQOuLixHTFEf&MCPzyG&qTz}@>yOL_jAiMBNA1bZK~FUy<ZoUEauNB99*{Kz*2rjXWrucb?zdB!{`Y)ZFCu95AqBdsnlzBpHi6XwE=V(EOi?xcGBWnR@KV;TvudtB|7odl3r6L@V8J?Q1F3>nW3YTDC<fE#a}Y@k7FLM^AS$mKwDjB)UqW5y-r|Ex0lWYbtN%6Dl22J>)XN0tgK43iRW5aRJ}=2r<rPppm=|CMPgvZqu3zbH;8QwJgW-XBRNsrq#vA8@vxY!|=!fnxx|28XwMWlM5+BLhH2xOzcN50#lY@}Z4xF8E!kgFqa1RWYI$Cv~MQ))NtX^$Yx{{KH@T*8a#)ml&SDZsF;W?xr1nmzQ6ZoAyX1$wmA&W{j+g*54FETU#A<^>2F$KXENPh_UlIANCW+Hi~DN!IsRK?)bfGQ5UDE^z{`Y!AfF|l=6D;hvDqg`nmgD_@U$PY$5s_}XgtD`QvbDQ|}r-YL~?5~6>;<1AX5Y=+!(=-Ca7y-ihxo(LVNrm?(Md5HSyK{QSF*}*M6v#xAHr6;(i<dume__^S{c>g$JW!=N+^okUX;2u7%-U579yImvJr4QfK6Z3&9=YjM9O*74&jUJm#K0g@tE*CGj2HZt7xD2)3Y3CSH{WDk2a(B!enw*kpl<pvEI5o1(g%Q!7qpbD*<l6(n(+|2(?5v>Yk5@Ln=Zj`hm#!0#Z@=j#rS%K)xC=N`8P^1+!>k`ra9(HkwVk`#@0Ep5=D-pE4#Jq_(dB+Q>3oKmjDO=Fk_YjfOtYd2cX6STh`{@hAkId5{9Sz;qQ=#4*-6gwfb~MUfQv7*@tN+2*rA7dO{&|oO_r}P}V2VJ;QJ#Rj)D$wME+sYrawfn^~&HuK3BQ)7M&rl6ykQnogC3FcF@|85(SEVGx=|79-(U#w(owYxjr=L+x^zhWYo*efPxavHO04r>0>sCcDiBMlrnWjO*2GIcd0)tPUwYZMKE9!g-=^%Pj#s6^Ra1Kp;HM7a^_IRLVAJQJ3E&pAyCTo51>;Vnffq289xjZ3U{O(;=iNL*)?e!`pIVt&O-5yDaBACodGEy>iNoVkUM(3|lI<bWL-L#jQPc?VOj*+A~8{p_gH(6)d5q`r8$cVZ!6B$B!fp%qyRzM`W~DZA66<l2gE`m54FzfD_sRCmxJM_`AVWivv^LC^VBE>3Jgf19P(Cd(Du1jF8?i1LgFZrIrg)VRu%Lau^O&P;C*HQx*Km*sadmAwsYSnLja+3<5MxZUR;-fbEf;kRWjblE~8IqXgc;96FQQn-Vg&&(VfNLY@;)(E~!RkTlfQc|6W3>WhsZQ)n2}8ky4+JpOD>awx)${;6JVBexN=A`G@lRh%1Sp4^lv=C2<^G?BG-Tmf>ug%rU1soS-q=<<RX58+zSC*YOY$TzztvyVMi9)p3OQCG0ssCLwiDH02gdp%!B$I-85updkbgD9)#wAZ26as_^tE%%hazKqBTze^7z*%JEhb{dy6Sk`c4GBHcs|0RVpV0QT79tzeI82D?w@GDr4{DhelU>;2wUmD3|^E=9AfGnr3_6fDDYLl*B34M8kf=WCT9UBj9JgPSb13-3uuM%ZORnC*)7_~eZY9vV>`@N%D`pz}J@bj)@8`V%;!a1_RfuX+$wl`1@00*<i%=twA)52pUDL-Z@>AqQ6kbXY>3wT{NI3mSC63tPZWB|5SwNVEZcUrX)H%yZiOy3I}2o&y&swUPwr7|?cG@?`BILd<OS*hgBSr4+blj18YF;CDp<@oBhn~wbH>D~`%^}y{6`fB6b^mUti5m%`g9cj4T0sBOe;QZlrHr6@c`#5v<uFgil(*t5U`3<q+*2*@-VgQg;f*NfAZhEFr<M!PSA}~_8*^tv)lY+uY-1)u8I6`@+&QxxHEH^DwGdm2$$z*mNHa`3sHkyFF_yw<ZvE{s66n*C<2FB`|sJ`Wed=G{ioLyAAm*@U^*)M1JlkRMVO0D-Xo&gP{Mm17c{iYd&ZTYppJ@cS(&G1s+IClVYUUyn(1S%|qWXK+&#F{A*!+~)QPB}<}-wGw}HJDLiFXd@#logCtetql(SV0hphKaZrWkJj#!RIw7gaj~UZ!!B8%Zn6cRjZF)tdRT8l{AG?uuV_+J25Ej!fS{&eLc<wNGf+sOrY8l8BovkB>F=x{PD-0A<d3-PGpca(=Uar>yrYHkLM+pTCHxTNM<SR-OCcf6DKYUa<B<SLfK2MR(mD33052#wg2|_s>tLab=ey_Ra{2|)sj=%qysa2TS-#FVN;5W2FN2ramK0!9f-5KZ!6SjGZB7_77>1AHr%>+Me3gzTq)2-(oLGvf)n#k?50Q!QEXJOC)8nFo|cY!?x&R+6B+6*_CjrvR}9zwv-NGlUd2aM?Vsq08|FJ!Bte690sRfrwX2d;S}otE@*WJrAw<XRQU~cpeQ*HQxbNhU(~)FGt;cv|(C>N8=X*~iTfCXErvFzQyeyJ`4S#y(B74q}wkCNV>60=vc_mpdnWuDfKFYEyCP7Nv=@ufAf4D->+{2Y*_64d-1u^q~c|@yn{9!D?4wiD3>Ma&~;#5n+c(0WgMI~L}hU<26=ne9J$c)R;f}R`OqRi=fKxLzO%TN52Q%lA15}IS|<%FGp4+>KtV4)(80@nmwfC8H3G$}y95*2l#M2ex>hV@A?Rn><=)E|=y2J-cM%+yf)!gEgw+IdWN3jrAAvVJq9lqsc@BBR{d)+1kQ{$EivZPS6e0%Zbe0_q7Hgov7^1z>g%IZ3~`(MKoM8wiAP7YY$kv|L5X6Ot59X08jPs%Ej7i_1w!Ml@Fgo)(sjWvWc-2Z@%>Wjvn}*U{v8!VBBD{eUH(F|DI%+5rs&X~dz~*jU}-)zKh9B18f0VS|GQ4<R@@IyO8wd~oX*0h|_;bgQ0px*{-ec?dB;!vJ7n(p=Rd207D{$i%3RrsK5zV04-uOaL4vtY*fhH&N5-zpBugc%19y`Df7DibQ2HP$F38^?fsc`nL%1P5ApDv*vEzDXU<?W_*1DCey8UDD)FwY(oeWtT469GjfeI(TMZWl^J21>*M2N#Ift0ro@OwBO(M^LMljCC_@FCb$LV&vfaAV&*^O7W}7v;CLmVf)RULR*OobJdgGlIXW{lbZ(G+R)?w$bb(GKFot2Z7lhP<zFr10Ck#@pH5<`ueCTX`>A`wdwOQAX$Ou&t%3=<_zQa()VYU%+9B|O*FKqN34c|MFxuv`<nG69psBntDCXd#JAa)lE($N+9Qa-MUmQ%3NC#nI`&;m`qc?7$T^xBx^4$3}*$b8zDs5~Ro!GUy-$2`Rh)zZ0V(CXNvVeCUv9aVIG0L>~~B4<#SEd7KDWU9ql2NF!vhf%LIRpNsUFI$9weT1#1eUI)`fQEoEqOft5f>O|g~+)_&Ux%na4=t$8Zl}M#Dks_M>BJE!+Q*;|a2B?m&>SKcMX?G*++X`8A4pI5Nj3ly`P2_vhs;d#Ddpc2@97vHH+-HV4Pv=^f^eCJhfegBOK1?Kp!F7pP`=6{DRj^Tp<eRkxSzYMm<djJ(W>TreOg>WBMr$=apaPb)1k0d-s`R=<X>yrlK;Yx5SR4Zai8>OKP%luyh3CDbv=0`T;K7G)C#i(7u&}&^$VdB-t=5N@(ozDu@!q^mv^d`hOIfHo;msY_?#)=uTgDQ!5u_K0@pCfPrK3<}J{b=qC5ll9zxJJXaQC`guZETPP@(T;WF)V$-Dd0<j0-i{%Y>}YxUd(xha$$qU^YP)eYLTsGnBVCc0YT1HK(W9wy;FiZe0Uo?qWn$A&N7YA7<<ZYBC%{dtrCnT<G4}uWRF)z1IGXS+kwiw)^XLqsw8f;Tu+bWI`X-gBcl+^D!1<<32J$V6q5#-{ZnT!?)?~DW9mIQf?LQwrh;97JJFmLoqtrt{qz_@-1X5LaOD-!aMsiaa%vnV9vk8sHEgp;r5!QkMLKaLk#A@r@8{;N^}?JRegmF#^>f|Oe4R0bl`)W$Bjh}a~w8fuN5DS-ckG8zI^Mv)8VwJ&dSR9j!>g5vl`fmN`%@*`3b5|SSK<#7#s+rXJ6ZW-^&epEFtE%=0NRju7i=xnNQ`3+g^il-{v*fdV#jJ7-q626DAA}Bc=`JKVxj%FPSHw12MQ=b=n5mXxlDEa?IDgq((=wZ7jsY(mFbHtN-oE_uW>i6<?};{Hx8{j=Mcw3tsZubLC?z&XvS;wc<EBRnC1XGlI}*JHO=>R~2Ptsevj;4P>n}P_^zI|I?O`8Dtdf6y|z&!sgo=x_9<fz$-GVRk!Dr579}}&~6Sow0>h_)3SY$)~!#kTjRp6aeYYCpAScjNQgQ%WEiFFS=3cg*Od*VN{U44$(9fkDl8sueO)9eo72_rEJtNBtYW2HX&(y|8Bgd#S+ETr<_i=jp(*1*c_W;Wm{P@EP#_RU3D9LT&+<*T-%_N=2s)RYw&fbe{q9F0S+E`up@J!f7H3WW)^xY7aFi)FjPNI-lM|7V))<{P*RAejZgf^F1#C~<W7qshL@1a9Kmi5`QfSL3Tkbt0d?IhW?b;PY(B797<9frp=<c({WyG{F*S>G{Ek~pAVcKthafF~$GHWpvqC`qGoMR+Llw?RG*a&uws7ze0rDAe5>3|YUJ^S&?2qC=i5NsLCWiBq$^VecaMwLn>m5ank6)jelS+G)x2+dMSt~6hSexw$R^5|ZUIkYaK#brgsx=gGVjLMjpXfQRkEJ`Z<T~e`DR2Y>Rm8&$Ok}KE6J-sNo$QLV^SCN=-S6*Ptmz=HCw@W2eRMfj7k$k3+5!-H>u|AEhl?k=aXEcpkhmqx(##&U<>mz59AP|Uw3>O&`nS9zl6G;Vx4RULyjD6eJOdP|E7|Zr)pATor{yG#-$uzY%4fko1(ZXc%zSyx|q=-Z=PO^Hf^y=-$Ej3T&fBNp8J9J-$Zr%53bl(|cH~2hRbdYr~y^&cj)yJTem_LTh%zkr~MKYM(H|;pw(d5_Dy8zSs?v2&4u9jpd(;go#dsE1oY8*Pd>%_4>YCXQDySi!lCgVBlvGY8i>$8>Wo!2@8g9EvDVtw3<#Wie&(}`?m{`^hn8FGG;y<dJ+7rV33+k=kbF#cNBz!EuGa$0z?#N^L5e~aY4IQ9Cz{#(Ydbx+V6x9-~(j8n)_m&5)W$EXIA|Eut=@^ZA5H2L@?i~sJtP}?@v(SBEI=!_$`=B?9<&&p-^&$iuy-Wfsv8t9ZU0xisKo1ug6-$Cc`LDt`Y-soVAzv~>r*qY8``1Ae9&Ak8awP$vB{E2DJ1UVqK{eFlHj13GC9!6+<Tz>!EckO<!HO7Yf9HBaN{#S)+@vifJu$QB+b3@*A^f`Plo%b~a5rwpgHJ}4xdJgC@xz-&66tKae@z88KIBYmJu9DH^uiCts*LUH%#;tIpzXzYX_p#xsi;*96hOzm5Yya)`@067r<c;%oeJ;J?$^N$Kv}F~#i6wCjF9}`KQ9iyBrgs!DImQ7Q9UdN2b9kLJ9UM5Ai-d;_0yG>Q9S;<}D%V8J>0Ts|*M-P5<&+nOVMdph>AFl#)N-k)O&83?T^H4!=~n%>3T7#Yjz$QMX~V;`p##Upi0Ocihf4+ot_C^-%gW`#KrSMhd)5%6)Za05?G@7@<f$<I=CQSN&T;!)*x)Anwp>U$W-(H)RjCr95&|upH@`rks%nI@qyz;e^D?=*r##p;*zPnTiK21njM|{R*(xIY5~31>F%*lsY}1jWrVv|LCl(hX*a#0uiTKr1R#K%>9DusWR$`k&r5bQaT~wRcsDZE)VNCNvLRNM0-l|;}2z7BHP>MhxB^MFsqYZ$NBuJuAAlXFOMAJxjLQn|1sFbK&Dk2{Jm$<L)QZXPJ^LE+)wOtISUp~qziO5Ll0;d)~*ZH<U&uyb-{&rE@icOchDaQ)7K5c7uZ_rzRYQwIuP$-6NBaD@(0wq~=ea+v!619l+TU1wWJt_zlx^LM3%^pm~nb!<T<uWMNKIWiG7|Z3tWlWTW+Nh$VBC{q}sG}kzLgB~&!3hzh@PMED-CbKPtS~hT-r#<mN366q8#XHfpaa7|02~;R2m~^DNE}T=QTYLSFQ=bk!`>yh-6b@)Xt7CJO<f+g!#gm;@ON4ocLx>qKIh1aZ)*Ej;(3l(^_GWed@9h;glkMn-jPP}b_%ahL3~Rj?^2kHc4bO2eGWp1W5wBO-+_6XX8R1QAd!08^f!X6(W<mbB)4grPkW1{e*v|KS9abVe8bGmVJ;4YnhWb{e2(KB*XZ3XD|g=J=6amNS@R63+`0g|a=Mtx{y#0Y)j7|AZL0#td3zWQjzV3i9E9_!{JC1+4hc9`H$Z`-2Z-i-L_dne(r<dEE%Q5)JjxYN6TE@<nI7Rxu3)ib{F9z!L)x`fI#9;no@}_mwLAl~Cy0Y?0}@X}R2K~eju;1VSJ9Y)f-5Vbfl`86MI0p(n@VhZ&|=!0vZb(HU_0y5P*DhWL!5Qdd0@T>GOiY1v8O+U`#mYBRaSpbE<MaWk}a583aLKjGdc2(^QqIPS+`_fiCaBg8*u+++ORB%p#j{5fvwdI?~;rJrh{^m#ob34Ye=Z8NmEyep*HS#?RwS@OlD%Y@|lLL92MuLa4WP8yBcrWgJ5h4RN0W4-*FO(r+a9}gjX2M(UVRIk|8x!!-yL!htP#hQ#MO`@K{SHioKEq(9t@!=8kRosa=q|5kIzxAaR@Gdn_=%aj*ndHLZ+ZN=lOn`dI6jEp<yyF=Rg!j|S{bAq7PSQ0j{F)T0$X7M!w#ktE=N%u(K_P7voEX<(iEivlq)kzs?7lfWw-RC<GCGr$q!G>A9G!!r|CFC|H_n^gN@Gjp9ULNvPvgua~#LM?#gZ`W~GISnt8Wj_;l5X`b6XSzE)dZF4MZkp5^WqO3tq1#s-hjcP$oi$09wC~c%7#|)Dwd^2<vV@qBgmwS=V&?pD^h~6CDdI+kzc55McqrDKWYACWSXZoYfffVC<0FsHG8u68SURcGEZC}aOyU?4jJ<NOc>J?Hn}+1!bLq;x7<0(=xEV%VMB=Bo#w60za?@ql(e5LJ=F@G-EK=*%&mHx>FUbNq=o!W664SVaDICHa1V2FJFehz1vLsqAB`w9%?O<)WD$kBnr$@?3{OJeExlc!fMY{<_<CT5^>4@wmey9PihsG6>(<GRqQDniBlFB55n(%6R&L}T*BNSVr?vD1WT-1>SnIB313z{H=*{F|dk-m8|ggmhal~muCTyZe2aGKY$hiMDSQgi|#Y-xpT050=ua<D=;^SL;nH+2xmLq(hMel~uZgcCJcjqh=G4~h?N@5D>L%x9mdlxLo#;Z!%bOAErL;4|#8Q#`oZ!Lo$kVZ`gC$vH<@*vA0?9?};fb2k<$ikyE;0k+p7gMG<`m-SP>4cNB6*p=L`g4@$Sw{RF8ZXnvakgX{PP=|Y~-i+*%a1RuGNGAV1WfzQ$o4VJ0g-@UGOxx6u5>LBbtgJw2c?X-e4~l^e^+EKZ+5kq;dz;5TY%r-u<0Pkn3TrP93lIr4AOtUe*2PCw3`Ru&jI0F)$E?AdFfn2&5rQI5hv-fnqNKArL>!`o50+mCwIFl9EzXO^n;pX{V4?&Sp(hH1X7XV&3GThE{+#Gg>+h4W8FB|pvPRKrNO5$;m<C1lfYBl87?ldx22(oaq^B73_;fF$Dc*&i?0<)kd3wAWi#^_eC3*Va5)BDY$`ye#QP6ZM30+!Lh63!@%@VX`%N{Eam)i!EM7IuM<R~zmAL;^<xQ#<Ykb54?FlOl)BZ0^<-O!i@KbH{0bT@6|<!&)SyULbx8D-f#U>hx0c4+{9SZJ!{dK?z?2PdYoP@7ua&q|;N@)6k_1m~#UOGS9*Bq&!b)fl>$-@eEA%KqA*Y4DG)y|jZ2XXrr!OCKSAvZB-yyAdAH;mj462-f+1L^6k8QZ7fiXntxk3}if{vz?$E`L!o#9NyD{xDp`EQXUA5g+spxNt&%zS3H8@P2KKW<l%gt{sEzDA4E<4{D9KL32;?Ij=WYy24+z&`xa;C+=LJ3O3qv1TDI^#@5*7Nz{8`^fImn4W&Zmp<{s<QJBI%tVN!e78ahztACdg+8oE_#O703*H%>?m2E&7*?`*K0^>k|Vn7SJR!>Ld{gOpKY^JcrjS1y848Ra*#*QsJCSDD%N*yvB%et?Fwdf3Ym&XU(J$Lg)Tl)auUH4!aFNfR6`yPJg1h9-MZJj7yQdS&u0J4cp+t_fYW%MSu)<Be~K18hJXy_2d_0Xa<L3Z@qF{N5e!LK;>dt(JxN8kYMd55Q$l`_%BLmnMEj|6Hj&&mha0lMXMc4mC$zKnVC2r7B(T(~V_0|3O&A-F^J~!V&NIDQyCgdN~Uy6ym!rLM3f=xzw*f&ew}{mRA*Mr#s(#2p54~xJp^7)6*ZE=CmS6ySxbG0FZ?BtMsNA_NbvScEl8Q+JTEzl5#TA#%4zG({+b-FK9E94cUX@OOU&KF%nDfIwd@^Kd2sS3*bKt2I?zG&~3|~nhgtCwA|UZe9uugogNgTR!<l$1;Y)@p=H+i$n3CAADy9HRG&K1@<4WXj3nxiq*7!cy4D^0HLgrN(kqiJYi@aK)zp<UO1$-2SiVpxRCx|?^U_0c#Y|wmc#ccYP@&d4_%ajeTmv7%ZJ(e)c4MbeMe$+#AzkIT@nf^<$rwe773Qa_YSD^P5mSO^oEi3ov1E0^=nbGDuz`n2{sf9V{`vul;8w<MbAi)&SX=ZhMwCc27RO0k)T5vq*>I9y<eN#h;8W319%tz=$O4RVjxiikc9a6GbN7bMNP%W0S3dMN8iR5a8$6zc%8xNF-kuwo>p!EkfY>Z7`4&*#HJ|-cKt`kHaA+P;rAJ^+T9aS^z6)jIhXe!&WL|;%Px&4qQ{lx@Mu7R`fT*yoAx^Bqd4ISu9!`@tQRuV)`bKT1-@%7T7ukh29ph*BwqBkt4Um+5r22AE8J6q`BujIsvLl0EP8Or1u5#QJED3VpYDpIE{Z+NF$ZuTUD6UKU&Udb<#u#GU6Agnxy1Z7I9*DL(rS`8<1UnZwvbvR)1!?M|J8vnh&2t+CI;nVf=~Tw#z3@KKWLPPz@K}I@fAMlx3ADBp{%-*>itSOyh2+TS?d-_PVp#MA*H*?8_1f-#V(%3fkfOv~2di0`DvmyUIq7&}Iz=~y|JwyA0|rnXpd$r^VhiMa?0x^M`g8cciWp8aG3<2Lgh!oVdE;SZ0}b9YDR?DNAzH@Nk8R@dMU!yVVX!>I8~T^*JkHbLcGe2vS~dj{tITSS#&K|Y>N=!-Wy;X$LyMht;ccq<SZe152GJ^=vgm_RS@gRt5IK2|vI1UgeFwA+XSO<Mi^-a{k!zfho@~6!`f!>Uoy>}NELm9t;DvF@ErV54QBJmcAdGMW{GTHpk|3ZYOHTereM2YZ&Lt7!zgELEMHv5NBj$W&%n=D9zXotq&8a677fN=-2+-lMLdwC6tTbYt5jcfnW{zj?-gs#+2;nV(RmJdN!Qsv$%ZeEQE{+b8)Jl`WX}+YjjN{$2k(DHT?h+)_`5X&^xq0fN^>|H+@vLicv}nE*;eTR8!ui2X-@#4|2uu=N9+jE?-(DNcmn?{)VKUa@ilh;nqguY-_NtVYM4@!t&;$T5u#&dCuTAemdEV0I2hbexK~o_^%5e?&{_~tqds4~7ewZLoF{32t|EmPZvwruZP=lhhZln{ppP+>bM0cTVL7D-W+_>FiPKeR2-@HJ-&H`JBi>1AhzTgBZ0i=5v;3DaAp(Wuqgqfi&8Z_7jK2htdk`z@ABV1(>8Ir1%kFu*$A_OcpvyByqs-&ojNoK6i1ugDD)st?~K5i&jO@Blh?1l!554zIAYR;zWQBXr7mMYFjg1%;g92P1?8K0jY1<cOBp=^=h*jFa+r<4+rF!iMqbrQY${gUPJi<17txvSl*prZqE9GMJIksz}ZP-jz84oUn9Y#fr<5fTnbghYPbkc45bYC{sy5Xs)RiDZ<CWJXjSlt@B@iDcd)Ba5LwxfNkh)FqK5llmiP3^?jA@uUi8C0xOdCkx4chWQa&oll+FeKDGymo?nCt2!=}Q~496eep@Z2b|Zhp(;k(Bas*SC%MObLK}?7g$^H*I!W;mz<Qa{GSxTK`CQa^GV}rLL-~dp7W+|5yTm@6w%>DkLf>CSG?XFT$QF#`Mq)%}ZlpquxiN20^RIu(!Y~+YqkTV9sA3sbmY1{|Lp6CQFPyS1$&als<_3#21Ql6K;{-eut?yzt8ym}x+8p?B{O8jF1C>-7idno*>rNRgOG|MB{5djGn|@15^8Arh5e2`g`mt){ld;3XEynT+`+I#WL3^=*(j%$2SU;1dnnU~}P#_C=a3*v;^tiCs&&9gu$b3TA5C7h_`a2cXdj$`(MXdhFP_uDOt~J7mKhWwlemGHB6ysY#xXOEvA93IA^%x3HEqK)6K(FKB33u6+t-H<W2rb45lz{pQdbMi(9KI}Eh^l7ff|~3)7mdfhwph?uH(qhB*Ki9}Bo<ffD2mCl>Hsh}e{78TpnyGk4%rk|n|<z@ch|v%Wz(bT4(O%OJ#j>6>ugcPGWYxkb_SYrphVGh=!#7}A1l)_B+%HufMCN?{>&o5e4P~#l|+?8>}nQD$~G?%%;B~WgeT-1APAIhgI$J$IpaB+;G>J$6x6Cue`9>25FwKoKQegQ;esg2%Ek1>CQ?q;Hob1gc#}YS$T3e7<DRn-1DQe&8e#6r&8}u)+kL}8^N(#+;gYfo=~yoMWZ20=X5V2?z4CPA|IgNdlrI@jY#E?NncjZOOe8DE1LaO0(1%u{gNP)mMCCNrqi}2Fk)^rJbT@UG+vThbMo4PSf$%YXtTDrwTJghWq!RWHfnMC()7+{6$?X};p-I8gomweW$18{c#Dk}nQ=VF*IlZdhmcpUPM7U$y5`>HXi6W_pmApA?lZ!`VpQa@rvH<+u@Oh-!_CyxRZRjj9^P)5E%KL*Sc%fH|*|Ojkw0#Sj)dYD#+w!7kNWZto+uzhD<|=IPGfxj_Y1$`Qk(zEP_Rb5gh0D|Uey+K97FCgzswsTP$H|K-*Sv-I$<dBPv&iETKb5SALEnVpm@6drlXnao7i$kP?88R*9`vo1u)wUSfd<qY%1xx?2>WeLhC%U?Lxc1<F;*yJ?!!vnJ`6V1-b7JxUnxxxYpM&ICS!c)(}(+(RS&Hm3Df|LUV#QiFG7y9yD&^_(G?4RW?b62+XEMP1OK7R2GzyHI4b|Z`QO}~SdZlAdBIPWcyE{2jHlvgAu~mB{k@1$Q4K@6<(v5mVsi+Hwf1U@dLK|ba7)-k!Jv1x+=OT4oAI|5onap1CEj(^VMgFh?>u6H<YyX?WOC%UHaTSEUB*+e0Sb;^DM{*1m`rx=?h}agr#6He#Y+n$oVj#ABYh7qE$To|bh3`!KpSwoU?ZNu`jMx0tH(+8#*`C-^>$wNePNS>%#E(iGxrg<PR-Wr)&4(x+QUcjRkNa-W1!==*Wy%QNBox3(SkjS=bq#l=T{55pKnA-#iv>ELJ0A>qC^fC1T^NG;occ>LxJLiZo?b}R7RXILZI(qxvm)LfU$)=+pJS+K2fcQC*j%lM)jY@s$v%%NXirgB_s9Y6f%U`S+O#lMk>7;X_6zk*|Q$R1dH|Z<p&PM1gZc<E<l6d*7#lp1^&D@VccYOG*%@(s!jA?RL>XP1ZPBT$1y~vd4=tetcb5y$=svg@8k;<0~DvbOayzigkIleEQ4qD=aw3Z$1|)mLL$-R1;p1VLYGX$EiB8$hL*uR4!_$mdLcJC8%5k<@F)>{sPis5k<v!Djtl}O*I@0IV}JqMURtQWSV@`1es`jxUnjqc<Q{zIauE85fZ2^?q8#ag!6K?3LpLl#HUFq!J4lRXp2bwh92a@nRpKc@#w7}BpnO^cNZTVp?bk>~Cqc!)6*xR@larz|=zrK5NN2R^W`LL@szZ;a&1`K2_JJP?6wVK1ihi2{LEPii26RBYnVjY<@kSEVFs9&Y0^<Bncn2`XTS1N<CDQ%&=mO~(H)hBlvxh_GM2*z)V8e(N4i|j?qF0P5Ex~ZGrOYlv)Al2*<T}PLRyV@XQ0$<=Q8KsaTj3re=ZpZQ==c5ih|ua6F_UEf_<n+QMm^L{Xr4cis?U)`^s=v4`L-*<##IB52gxX&gN07}oTf`uQdCqilpG;RtzyE$LihCU4tv;R+44ZwdN_==etMCQ!7pg6Lu8^M++PNMSsk|HeG-O~xRu;mQ8L80iXYc(M72|zAT8l4#}*YMwY$VEFor0=G9Nm5Iut=j=@=B{Pz>Or)QYhh*4dRS2zyXHV7TCc(9e2wn9rYBfUqLlddtSd^7*miExQ921mt)~P9gzTZtBcs^;q-kN+RialvMgnjbb%SFJYr4|5y1SAFPYBb+9&)(AumAqJ+F>$@On{8jJ&Qjc5i#1;t2y5k10!F1+C<_K_g_t&1<bRkmU9Is``~ZeZ~(k65pyCPX?0bumqahmzOTE5YX?Fs6|cvshNqjAo8ZS!sFy#h1E7XMD^^1unzZ<Zgx`LE%oJ!Ldoe)=@7^Y$W73*Nm>ARMuD%uEb7({0l3<sA-Mfyyj(^bjE4&U?To0K2J)J`rAJvMSunm;VO|A9s0-HU2Z|S-VbN!hX%KILG7|q&8fIL;<d`aO)u@28CKyf1rTzOUB*!Q-Wj5T5+U)0LlPfvsgPFQ_aK`WywN)trZbk+2`_9+?>v3DwQFa?>r8#g2{}ajKfdfw%*j}P#;5p!@Fm#~4(wY%qp8?zov$F^9>;qpMQ=jrft(PSJ|R%oypm#nMYF*G?wRi%?jFromQ&^l@%ezGB=ZcvT)eGbOT_D&#3&OJ9EgED>I}$Z{RO4VnJowF4h)39rx2Q@u23gQ=mvyS0`{&1gdp$jg<jRYjdRNswtqPLn-n!58>Q$k((1B|Ica}|t8tH!iv%R%S1>C=^EI;eDkVbj!q6oGsdi_;iwXb&vw^|jvJH5bk#I`ivRU|4+KMUGYCB|uTveWik4SrUpSA$>wYT76D5)T2`0n*^Km+&XHi>EU*4^r$Ob~}b=N5s=55yETt=+j>=*T^#+cNIWWV=;9+^5`4I+{A(xi3ciHUg!JCe%2sn}b@?IPiGKzq^^B3}Bq98XNkoA%cdAwsTD54YXQ<ot6I&5u#}|K&qe#+p(~DFiwb?-)5~9Zh_Y+W9W{=D|&bEHUB_ct-LwmPDY{dyX>7ABW4*kP4+QwgC5C*Y{b!7uZvYuT4$QLFqd`)+EtE1z)0!ll*VA;53Za%2EAO*1Wyy9$6PNKz8H|;B^DTkT?*MiamJqk?5MhO7t(UXl`CM7IIC*_DJl47N_Rv=+zk=qn0Q<xLoJ1<;o9-+LvUsNn!;BDQ{KmJ*18}trvWDOg(O~?^)#;&p<N6<zCqmYs6jxr_5Rc+4HeUrawBlOYa#q1&nk(h*x~9U2AWqnVzCq_eQW{o=eJlX-7S}c0$P=z{^pz6o~{8{6s8C-<X-J>&lxQSP5puVMRqXCCi-p8>m?7K3bpvnrO&^eLx^h-hXL-;$5`-2H!c!qZqRTfWT`7YlBWyJ@elmBOi7(}0&v^zM7eQRoQ68hwdjw%@7%x~n7%{r`<Br3m$E!(XEglP>Tqj(fecW{kqJRls4;OV&w!D2SyY98(U7P82ZNX$N&C-28N9&}^a}LiE||hPQ&IC7dCRT#vD0?XQ_{OxXY$TdxrL3n+QnjMevf$=K!L^l&7h1~2Oe=Wh#$H{!b8g{E4eN!He~X|yjW6$p9I4IS{4iH-U|P=K7KDzM-H^~gy;u8C^kOClCFjUz*1d357FN-L?SxTb5bAkFJU3XdYKaiE8ao5vdm#m*g)0{G{(Xs(P`f$4BTcIiM9qAvJqL!tw5oAbSsi-b;owv7V-6=W2(Me0emFLy5dsApqxF{s-w9f1nzHHL(mPDUyvw)Gvfuxqy4!namlCiz`o1!LKn(d$4T5Z#cjFN&7fSW2|PibeEs1sIJe*Xk8X@{V6%)9m9tl9J~a|_z}?kN%yj3|K|Nf(@u92N1RoqGxfe7sto)qF9pWbsvwk?rGyV^2ed9yuBkKr%a!#K{x8OIGl*YKDkNk7<&n)yy<kfZnZq5=c`DlBx{7%L>;}6h$M74eZgITTzduqoa)a&FcZfC%P7W%Qv4=Xb<g`u=BL*NB8r(?+aIWi8^V4~NwQ3Cz4W$c`i6(Vyh7`Zw6J83P}evi3ECdxw@05J@X^yJD;{Q{WhHnm`}agR=xs6dk!9~!a3jQI<Rkjc7$YdEmUHIH2@tQnfLM%7~~%EuTl8HU%Yd}tJs)!Y(ZGU}$L>~?A{5nvpQDC9RJ5{f=4T~K-0jCqWPftwDDDwz+PU=8p_K+H)AIyJo7AQ((tbu^z#RAW%$0#AUG2ld(YkcA$?8X~1?)6GMj%$<H-3CHi6+qn}H%5Bbmds=FQ=>y61_V;w3djhH~<f}j;oQUqDsH^Fp6(k&fq$5GW&tnhR?n7u0iIj5OCeg3a;BC992*@}#iyy0885+9RFIO?&MjZTrg$e-+h<B7@@587XUa>7}8FjE^9hppCMs|@OF0;_wYNDX2naFy#k=PEa+xh0$@Q;+}7<_11CITqSw5}YjQjP0xc%ljs>Pe6x+Z3;K9y%8Aj^ah^4a^!m=tN^%f<C~?-9b*_e|@&Syzz{p71Rl%+kGG~qpHl1Z(2j`uWH`|kmPhI@twSgB}#<r(v}56Rxnhc;s-$)w$VGfyr+g*VR!XRIdV!xfFlw8s>06w?bHTGHu=#sO?_Rw9FA#;Zm&B5aHSpPL-)u4Qk@ildGk1Ri2rTKa7&=C1jo~fbz`7Ehh`TYT0(g@cF*04@AoRM*6gHJ-M#|r5VopANtx*ND1C*)eHud|eUrx1q_4T-w|m8&{0*Ld1k*E3on|iyjBeyPO6^251xU0`<PQ=MAKkc>T5pj^1S|II6SoySQ#025^$~pYgHKL$d$!NIG@iOsG<UkCm9TJh;kDR=q-=^EM!;XccujZ-4ImryXH?2aJ;Ggp#jC4+2#3r9raBBZev^mWLGFZ3_ZQ_<VOEKYH-gYjOgn~*h<K6Ea26*=en*wMVX8ax;Xw(pJ#_enVf$=mEs5H5=;8yZP7^Ub^RM%T519lIl00SZ18Q2bK`kmu@7&DtCDVQ=2hO!B`R<!yYP~7no=CM;rV&MkDEp6gJ5A-p@GRx>T(@?Pc|?NGBzr1Z-bMDgkapS0F^Ja5Og9>3EkKsvIO?6`QICsbUtpf=%`b}T*x>S;VN)CsZDYz^{kMRiD(PMHu9pha#U<)!P8*6i<>F6LzV-9Jsrn*C+sH?&MXDp>f5lUELT24q-Bf*q7C5hb4F2(8IqsR9$#e_39em7)ob_X|fT%CNGVcTW`ma^@H4lvciqO;rfe~lp;@V6V=5M}K_X;jk0ptHV)yq<Jz?a8Z{DJ&%U2*B7rv-FY?Fz$<D5VUzhp8^U)=GmCpp0*)DC3EQ#=10>YrB(cviW1>q#BZqSyWA3<$zYS#5N$3EtdraR2huJ!Yk1>l9m8R*hoL%#exWE8CjDRO0jKGwar9xVzwaN1KK3$gM@Tg$zZ>t(3K3oU-_XC_J4-aUe8MUiZm_>nMj4o3vh`!oE}0ClZ(7snHJ6OQpIJuGtNDbS#)?9HuX*5DrI*_a7SfN;u<R=qTd=4y77PAaW-Q|`SuBs{NBZg!OkqZULl5_?Ls#!XNd2$=#&%hz(bo8eb^5L7s;64i%{4fi+#vR8>(SZABdQcrI<Wx6+ggX4Dydd7HSaXacdsPRD(Dk1#+nc^IC%(oJ?p&+aK`q43C)j_EXVN4NF5pMjA0Ql1MSOD5>2L?1e0$weWFH-*9ceY44{G%fci~<**A$^8zG{oNP_yB}OZXhLU?@d0VOq3o3ttrIw3C@p<BLQ+!L}4P(tF^_r?~tk#<lchNBufmC}D;~!Vqu8NC|Uvfkan|xJbegtwMui}2M^s$hX4A?i_D?X?+rq(k~?K7Vg9D2EO5xvQQ@jx@;#2ALlEJ`!{rRw2raEmtx=b?ena+_!Yt_cXv1WO^lR{9GXNDnIHOOMFqyU>*QAZRKX3``0joFZgF=rRXwRESFPr_9}5jdFTHj-&b*(~}5UN{`_4X6<(HDdlNQ^4%Gbr5Jo9g^igpDwMb{?E+p$g7hNT@S-i-cwPZ@xNAAd5xFLDG5}GbV;PhQM$_9Fc<=pz3Y4vGdq-EppZ)LwR}vT;Vj46q_r}%+{l~1V%A5Hm*0%D9fF`V1hJDKGy-BdRX@a=#L_H>51qN)-!9JDe(nyH8DKPVrECEbYk~J|weT2$o_jZ`Jj>|pcOxI=>z9i)I1j=+acEUjay=8asjO%bC8VIq~$2EAap7Wu&7wUz22ZT22Pu@NIBZy#K)X}dcG~|!IW>I6(JCKOi{i@F6?T`^$n?S0L@&gp^e0xv$N9yX<HQdZU*+g$zxkSBT81t^L(iSa%lGy6R@^h<$YD{dDht%-ipAI*4idH%)#<}*KY(@Gzh8tfSCMzIVY_x+{tBQKBh3-J6tUA|*0hfSGX&bTVz+HpAG>|(%sAw_EuNG~BL)t<PFF6B=_x2dmCFmMF*qsXW%IBRfNWYk=7j|8lTOW0L*1ZXlrbwYCkXhoG77ZVprX{Rqixyc*2|}qSm~D#5jh)c>Hilc|c&ZY4Wuqai!9>m;g?-%*^@P-_D__ve#qP4_u*@t^t{BWoiu8TMK;bOzY)%B(N#!x9B!al4$IUXYL|ms6_>uz0uiAmeX{zNq*QPaX^J?G>9{<L1@w!fR{WYPN*B&vt3;w4vF1ZmjY&K7FltCO$I`RO$QA+T^8u|ZAU+`)CPEXbZgXFXKVbc5bu<R8zW4L3c%?>-XhO{$$5BJiHg?r&h8s<2*3bqWa+iI0DFJ52Spkn+iB-P<SEkoL81)4U)EE3rqRsO85LghL`Am<S8q|I@A<ky+{bn?&_7?A%JHb!fc*n|DzY-UrR5!B$lS8`~r$Q_iZZN9a@;{f|o%_XQE$MrUZ=<#ktLC8jNBAi12E0Uq-E>|nRu%?Kf=SM0V&F_jJOQO24b`*XE@>t(vCS^UR^;~yZgklepUW(CnuZLrQ0qu1%^KM-{Hvd79&2WM#kC-~#(Om+JGDF-I>W#klY7z5>0JVEq0IyN{3q9f0cRuapPJJKu%!0Z??q}V!^S-2Lmn7_FZD>yeMB&2X;$HP&YXmA4rLCW7{cr)tSy^_elqZrUK%n_5J(i98!1e@zZUMY@9=$@)0OTMemeZjO2;(8(O;{{zvMC_;?-ZIV_0SiYbbtyuo|*=fRmEz=pesk3m0>Zgor_NsqG;)&nEsM)R@5Ntj_l3)=tDqVi+KT+DbTVWV_+5ItiYSWT7gs!EZwF9n?C=ohNsd<eP4xI)SXVQLPKo96S$gq=KkH05rX5dYhV_kWEmt$Q6s98r#R-S?o?%&yaJC@i#f)e&`DMKC`3gR9lL=dr05R-EWPB@caqT_TR4j_qHPt@ws8(uCl<wjuCt3T5{G&N16|W!70Zgn*F(}uTj$JP(tVot;LP%BtKGjkZn*G&tZWytK2gPbrS+2Cx;-w<RCW;zqK5aE0I*z&0Qjm)`x564^Kt&mQVan&Ox4kFwv`bM0To#Ki7CHtTith&H!9l+jr47U(GL|G9^kJOTqL?^N}}a!DQFgyfk=)6if<1s-aP&;9!J#jZ4V6FY*jF|MU)!q`N1P@A#F|i(e!-K6nRE1YK*dpd6H7jhQ-3t?kI#&D}pWlTSwg~!zWPrE<;Ij6(sA$_GLNP(!~jM1#J+ft#X)r^>wfN8Zd)=%$c^K<=~)Z${Pf`9Zp|nIazs-VonO!0i4}6H+K0u>Vklb;(;yOjb#<SB?Fzi+*OQnD+&=U;N!k1ViG5bl_ysOpeVczDIC;h4kAnZn-j#QI$fK&JL`9;NiFTuWis_HtVQo4RsfS*^wfS5rF5crAy$4I8q89Q!whXFk)s~by8;pRUW(wn9+5ReCKu+8g)nYd7BA0(yv}r1Lhi)OW;<Mq?_d?|g$GO_0dwIq4!?E23WxuwizSF&Qnz8%8<bmG*#U<kTpY;=QzjCIAHnGq-tX!pE4R3@I^-2W`bgB6-{N@K5lx+_4Z5EQjUN%-y!S8Cx<OA=VE5sGF3d4^Hl(^VnC*t{e>VNyDeLKP19>(`T`)~S8Cg$^r4BHw!d18bA7HF%rC0$3h(WDb+C|Ec-)ZjlYX$yjMabtd&Q4c!ie+FSDzvO%det11jYC|?Q3^~Z35tyWGwnmbNCAD7wiaAS60JUnf=ztd5piMX{~%-8imRSqnUZU3(El6kRPXFowtKI>d&RaG9)O$beHOs(Xe-YuqwRm@p&t82&hv_5t2x>8M3cRL>`)BSdbG`67j}M?J5%rSeYa|>i2!*IUyJPKLKWQgMpJUbkF!D1_h?Wl27rc}qx|8q>Eoz0-p<Tb8+|k<ofg}S!_Hmkfb3Az&HBuY8G^W5rqK=}sa%l!?5pi8kC&!nIu%XJ7V@EJB>ls}(A-*zPcS9TD*sjReJa%tamDw@>w_u^{dbJi)MJTe*#4;0X`qC11V-p>)DNZ)XU^baAf_XFhsv((W@u&yW_NMY%e02p)u(J5&%;nr2NfY@bC2)^Wi}^#0rWes=5DIP8jH!<HbRA;>?LhpL>k-2{e6c5;0PRzT7lU!x;Aq4xOa(uiG)bn^uVU1v~V7%eal-=@8VkSLrPz`L;@ikWP(_rT!{YJ>W6{*0RzoB#iEG$H^?=Luv-t&q_U(wS&RwyY=@%)!l}>Bh|O9ec6gZ@VvWlQ{=!MB0dI>12c)mjDKEl#==YA<*jmv32(h+;Qr>o8b3$Af?T;z7Ne^Wr^Z*fhG*f(#B9aO{d`j5xF-iEgc{gGE>q~xzD|UQ5oISR;wTfjGtaPX3A)aURu@m%00;q}@atOeF#7h9;opgBvz_b7s18_Y+-Elalfcrdm{|)c~RiZz^gJ#4%Dp6qmw=8_8nMwc9{=8wKq+bVEtSb`@P*~`vh|)t<t*3^fWyIqv!eJYAV`GLoSPvGY?Kh2^(aBDK6s>-o1_Iaa{6@nJ3kpD{ABLL6;$_6A6dc^3K9@l&MW3qt1eNR%&y#TJz$l+@Dn#i~e#5w6h6tCy?*HB+Ju2F61^|rp4u6(dboe|Qcp3<XW3!9@4W#@QMmkiGnmgX$p;4mvP)w1#;BAmSM6d%ZIS{gX2OVsB-cuBpxm0Cm-w$R|-jUL<1g(wwK^brOs}IskcSI(rN|ov9k#j7t;j~i)?~qVw$>8Ih5~6v~=4i(|>y`5ZsC&@aiSr@wDm!C;yAE8y{Ot=+;llFkR%L|6+_|>?2`su9#;;S-(hl0H*ht$WadIO2CvkiIez`hIQrK+DX^29Zm@*^Yu+1Zj{`*_>1lTgtTzCVOpf;(uQGnMvFkloeW)46B=FutSI{e*>1nd|@l-|TyiW|k@5Q_P|x5$5~eN;31R&Bx!(c>in2>~dS&P<Erl^+VZIG%4h&FZI~guI-heXLk;)C4ncCKPXWLqBl(eQ(_osmswJ)Mx<A>chX7fjGdKdhL0gf;>?TexX*aOimI^V;wGm3z83G&aThOxe*#_Ssh6~Z{gn!Lx*l+7EJs1XWOs|YYMFgzJqFAoHzA2(RdKKV|bVhGyg)TPn|T5nL5>w4BBvX_6#y+ij26Tvol{Vt-)1gz3_H`vgc=B1EIR;0lo?sNN{9zC+WyVZ{nv`LvvNN)w*2njDp0p5n-NBOkoLZaEpcdimlVW?#_k-EEer%%m-~}L^?)r(w4*s{?dk9_*zQ@%qv50Ky6eq(9+r66prAXA$iu~WN2LH-cUJn^&ewrqb*G$b{^+pkr?PFTpEM+A*C>fnS2hH-Ns<1_XApS09f0&e|q?EC-2v<AkhOWveS^ibYTG)o5nn!#l}i9Tms1%cz!hEx(DzQaDa29z?I{*-rV&aXW82YWghs{^o=zz&sh<CMg&4m5Jiuvfzj!hy~gV^X5a|L#?v`A)IUs@q2JZL!XJn0UVtDJzBq<PaT!?e54#{bvV<+bnb|dpv}5@}z%#wX32qI4YWBM|Xp$-|6{%IVog3Z#*lH`TBwQw6w-edqgH1`ePFY=ptdI&oC&Hj;%6W(du5))DDra5SQKcOe`r)pX;Ne75(soNT0HGT`P4eO2$EY2FP>Z?bEkI}KoIyYBQliX22JL{y#5uJ*WQ6x3lxaDrEF$zWEFeH)VLme!<6v2Z3)n;Mr2acbmX*=IX^<HX<3?w%Pc5cFIBkeF<Oh&#$(SVlOLj4XcMxwsBA%O%&^H;5=f3{jw=4q+6IOZI1uMJpK^?o8#zWl=G2O9<L>-c+$LDVC>pJ<6L-X(mo_p9Un+Y6n01!h3H2-%`XoH$kE;)=A)M|;q7pIbxi5p#KLod56prgSmn`yGBszHuR*Z^&tPS2t`)#Ttq>=72de>{Y71HcGrWR8}SKZCk{o<^HgV-ci()F?`gTlqpM#X;-1#u8KsuIIZtVR#6k3mVSiq@qCjNv_*4hCMABBep3OAY$oB0~A+b1eVslKCpf~oN0ubJroE6c4qyPk6VFL*yC|<*zfdO1qq})Gw5Ge{+dI4<sRVEq*mVT1i@{L#?g_@QPrCE7cgQ;?UD>1OMfj0Q#GwGdY8PVK^jpEsbg$(nJf;+#(kGGx)zfejt&+ZX2??Ie5AN-ItJ@SGWN+8njuZ)1i2Ooy2YjYO-Cm?$YbByuaFDg@%kr!KRGW=IgH6JXGkwevVYx^i$SnGyizImgI4%=_LBihqdhqAr1^t!Ypu9dL&Arf)r)|D9m;aXdB;j$ydAVPMNTpAj&}{}Sd1H^Q9s6A<2SrtIoVHJE#H1#$+lACgp#>Q*YQK6$>V{0$pQfxml!;<8BX}ZN=^bX{rgQ%cpd|@wpsJ4URrF5hk}SX0|$(DONCyvCDaLd^ULA5IcP8AxB3^oqfIqbvCU6)7_u?wfplfh0^r8=3Ep!3?ijC-dqBdP(?yEAuV}v`A6YYVt9W|9>vS1(x_IhD9>j#v+!E;5g)JdpV5)JSP`){#WvQ|o<NHeIJGA5oXhvpv?btyA8?+CY*9y=kbIj|-UqCGfON3S{+((JL&;KrCM?izUP*s0eK3`&yz?{QJpaIqlY80QS8GSfy*ef9r576xmePUEt@@Uw(f1?p<Q(EpRUNCAxUf>anT-A|K0U#X^Gbm{Rx{NN)=mv~bKXBOYq^2Qllh_kh*m%hqe_G-MxzI?!6N8v{>4)C(_etkCCqX2R536DzfDU}`63C}OANjzybyrvSYUZI;EH?@w*WC))DTHw#?{J^E7of}qM(`uFuLDY9X-VS!lf_2{#^|;S1#Ya%!+78f54hU0BqZUVJr$7>s1V;LY360S>;-Ufx>deqHt}}|37*q8%t#T**e8MOWVhlD^V^a!uKB#KGr384JhDU|5*a2m^iCsJJWpieF;5nTd%m+I+NOyBKZ(e=>n!43r}2KOeVA##Fvo&IIgeJ2OJnM!=b=VryNe%Myphq2m{3T$;wzJ=*f6TYu>O@Le$uG1`zU2?=9J}#;7%O_!80ZqjMNz%%L<1f=uzpO#*5`hHJpu6{;h~M!ssnuh#!~hOF2IOak_jE7x}S{o}k`DVtL}dE&KD>g0WJvLa^R2WQSCxfN~Lux<M(T?iL<IFGVEUqY_1)Jz>!nj}?b*Q6}CU`iC@HHVwMYMbMo#S=T}-AXr8;vfxEb)>iF|W2V{dV<X#&F|{EEOz78v`1fy;XfmSpK!F6<y_`Y$zUA&?F;}uen>BY%AoC%=weR3bspiBGT{qR(GJB)u=v0qFncM$fFftjKUZLlfL6Z&1bJ=K{bMOoaDfmmA9ktJAM+^$1U=qppHCyMA_I5t}Gjjj=++2waSyOu&G3!^{t)zsyvd(uM8lBnd4<DOQ8NwBwA7UYr59lE|Bzjn&b!>SA*WX*|5#VI<+?>Ls5keb-@CUzC;<_G1mh(#rYNS8SsIZmJH3{Ta0<SgapeciQ4JaXl<Twj9Nf;xB?-JZ!Twif*Zrnq;i8<I%nCG|$EG*ceAoFGZCdU(kNLhD7Cd?^`l1eBN2RDRtC7_PpTkHotA?QsrZUQ%uodxrGwC7=-?pF|Kd-ya_M5-8)-ieVpN<5ACF59xkW9H9}$3~nDAlJC1yS>R?_gZQ~4aJc2z*iFl76nQWnihmWpAPHi)=7{OU>6Z=hM4yJuJhj)X1hx@VwCD4T;_Zh!U)}dNfE3k(EH|O(pqn}k3(bScU98VSY2V27GgcIHax)?&M@k^`Gdz}bHu7MIaxx`mD02|5T<>v4+2?%>;Yn|dbRk3gY!MLT%&}{r8Du7v>f3Y+0z;gBo0ZQh<3}|c^N+ODV{j2o3hhoInfNpZq_yg&8nUWr}-+1WnN)Y-kr<Gf?eh}(L|Sj|C$K<7fIiWRY|1xPK<R>xR0{9vPJ#WnWhalC0*yzs0Hn*&Z2hqp~h4@33QK#MfqS55M1D9`-O`ZE!L6ZbFE8cIPs3vB$+hg0{<Nb*Tc;z9W-KtM!V8BIXOC<37zP5Neh_fuCV`JckUO1R!daS{`VIsxdg@xd<FBrl6;;y-oyW-P(G4Kpw4wGv1lhU-4Jz2mUu|KysUr3WEE{W{=7`yS`NA#4h)I=Di!aSOvg{jva-S4g_e4&dlKhPv=~@jPi|gL9JpxCt@g_3MAg22f;*omGxu7!-?jE<vgri5ncD~P^4ZFRYrd?r^J<i0v`k*56L1G=)?@kFO^v!6Ff$EUN`sqAEW!qOcQ^6*J60xmqaMb?fTA7S-}pb~>}h^Wapm(-g_^j51@KR~&FfuzjfqH-FAV#D`){R`O|mgFJVCDeFmr1>q-6u|vWrHo8>$Y>X5Wx7LYp%ZzFeDHK&Zk#+ZbKXu$gq=Z-7o7TojUG|Ca_QL4X|h#S)C{dW9EP`~D6Q5j$qU)9U+e@sm8}t{O_~H`zPEhnNMy9t_k|WeVsDdSRJH-lp3|Ca%PBCgewzS{!U5qp_$`PX%oP^wsGa1JQEf6kni2r&6}il4xbd9>k%eqoUPCSe|9_pNOksep7oDGSXY2Wf;sT-M&@PZWjtn_;#968uyD~eidT(yo&eiN-2wYnWrHJ>?)%)-Kt^sDjW!}zI1>qRoGNP1BGG-@d-bYI(`4`V&=_AfPK8Q^J9k8kY#>k>qT(=>ta4&%zRiJ0%d~v-r6Pe1>yYI$IB+<GQ_Xj|KAi`0#)<Dh4|Vk8!rgbHIi*p%Vyo+Cc{sQe8DZ=D2=(J7Gl^ZEA+<4lYccG<t@<5Q~lK=G4IBHpsSnXXj}gG9KY+PLg>)gsH@W&P0%X*J+_B1WedttHm6|{jT<8rS)vIdN8Fb#hfjRj^3lO^h(A0EO2<eGhsDiEtJT29-<0^|X!JYhzTNqaFE6H%+g6vQ{?(Xho#Z$buwBI9b_37Ce(%sxlKg3iEWvTkiMG3Q>vayGM8?@DQK(N(a4)T~)Wj?0P?7?zTvb7JpviT_PvpY}?Y(s>TP!2?Jc1nOT(FV-Bx9z+Pz(;7WOU)-kiS!|2##VGdXo(9MR(T9(dIzsU|0U4J{Ard^1d?>X_SI7QIs}kCbf(W<Et(lN_x=LII)M|_k>Fi{!-NVZ3?Xi(w7?aIlcJha$A;s7&Wi}&U}gU1+bW??qO-k7<DqK)ai@*Sfc54N1flw`a{!~jB%QC-r{EslyDNWaD;iuITQe3Gt~<-qtj)*{;(~r0N2pIGDj!pUt+yR#m|etC!7O3goZ-hK#a=9_jojeKsv&Ql;9!Lai)2$3mcH9w?t}D3$$_G5qZkiN2m{(^OFsOqAy8HQc(>5m~Wf&L?B!CMGDA{cg9)QV!-B6FEDNw(gW4j1*dn#68Gfjx2!Z2LD2S$LTmR^>o-xyzQ-E-W@7`SZR=S1SIO2n#v;t<RrWMPBbzoaVp@zozxK;wY#J(Nsy-o677zdq0sbS1otEt{Gnwa(Sfp)s(a^P|@dZ3>xp-3;HzJR6Pb#ey4Uw4*7Q<05!~T3M3=IQus-=A1wcC=Zm$UMyl}K8<YWKQKZJ|&6q2g`0k9}5-<E%b8O}Mh{%1L?w&<qXzKnsr&?Jr@MNl0ypbVtzA3b(It1NNQacGYq@_)k~*w(%*q@}S#y?{MqH#?!6fEvnr%dLMQBh;y@<)NQOWh=7T_ICu$X&yqJ(Dx20AmnRdQ?=t7$OfDz|Z%kWR%m}02Va~#I7L(e#?9Lm-mdBf=ZqMLf7d$)4jLbXaWWFxyq|Ihw$jotg<_#G%C|&GR7>i)u@sxxZtmK!uks&MZet=-ZP%;o4?Mywo-HCF5=eD14wsMG;frJia>SLG%ze*1hErW7(GOlsF1e*bNc|gc1r1CV%ok*nx=Ij0~?!p0TP5E=uPuazE`fefhXOMd2G(+7*v&=5lq^~R;JUOAr%5n7oZ7lQUC|oTUAECaLi&@3nA{8%a$}z_cu)p>&y4W`bK7f%nU#M7DCc>9gcxT<OJCfD0y+*Z}0IYdTJA{321ZJG@jSV9mt7NzF>7tt^V~a=opU4xGn=j1PS;ca~O^+SxNH%#i3e<NC1d1nXnwEVK+zO;zDhCc1Ih_xyxMVhtBJc0%?B#s1CI9k80bcFkSFD6R_hN@p_t1PTt2Gc+tCeY4SjT8-%PceoQd)~lMuC|M;t_*GKxK4U`Hv-2yR(ahp%@9vzlh)*AyB=jn;qsE0S&)wGP;{=5m1Y~-2{(fs=sb)37rOgAx<AiWaojU@O^OXfamGl?~Xf-^6QyyR%9w))rvX*gy4?`1y!u%$DRtz*q|F8?>fH}BPLw9$_>9%9H~Z;_NXA4HMGZ3?qV73;K}(8@b43#C(BttA;<KP221gsTu2<H5dqG!Y80DO;q>a8S)yENPU^crK{jyiDu~QFg{4%&lh*lk@QQS>x^f_7T~Bj$`ANbCy$7A=b&#1&07i1wl->{FcfXW`aE`AkcFw^koF^|)7Sf9&v*6SM>X-D}B$@Xs6xl<ot*n>zp(8TC0>W~-tSRP1Q%ZPgE;u@F-Tcrls!*6ybfg5$<Kw*!0{v13|Jn|!mbtRIVgBayr@`Pe@sN=SnuJj<GSAmZ{kjw0Ojt0f3vG=ZJO{0mPOwILf(s%$TwXX|GhR5$(E1i>y~)XvuJ3V9CKaZ?BW@F_S0E9YChV@RFv$N1Mx2z{ty3PsqpYYB(_o=yyZgKcpC#NKK@8H!lzAc{DK+e`w+(g83SD}TQdQ=5@!Pt|mx*xOb^g;iBRYQufh1yQ)o^G#@0VLM5nQbG_+P#&HB@(=JwvJ7pJpaA8^Ce`>yt(JC9$KhQeZl)wU1bD&|<OXROXCLYOzv%Jw(=`pQ&U$I*#?<6e9n=G{m}W%;U3=d$ci|rCpMbB!zpuRFtaH{MxJ7tAnp<pU1HDe&P4ESXIu&Qc7t4l#b12L<n^(<DquOYr1o=G8`Yc*j_Fj!wX1$fSMJWMjwPv12MjTU6SlHxEGds4~%NdOCzAlZG^k#0^OOtDEM&1UGIU~>$&Ft7bA0dd1=A?GB3BAaJHYqL?R(W*)YZx!mRj!xBLpP`(3x!WE04NLfFyhn#8*$HZ*xFQR+grCG}^Unfh?MO(AaV6vVz&5SzP;p+ezKXR+WhOjOi7z)%_k^I}^rDkCDEuMc*yh5$as$JR+;w+N52QBGqfoSd1=rh`6(g$VaCbHQvQU1%m(_IXK72j}b}`z99oKRz{h;uwU#@u~;-ayKDe4ZdvAOWE(Ob|w>MUe@Y~vGf<@!(J<;(PKf6zwtK^i;Rb>L|3F1Sh~U8nB%~N=^L?UUV|E42V~%I>;tmBWYlS%QV!t3oAiat9&^<9iKt!fEAas7+YFAQHp+jK;)uG#NVp>Wlj4nZ3}l!)_YEyA{dZ3y&@ehR-qMg*s=Zv|n<<OD)Z*8^GE7J9sj8IGrh|N4xBen9Ax)CN;BjApR3L~|)>d-NJ<h<aD2p?&&d7FmkV|-ks~Jf0m;h&kp^hZt$5*i6a}KWvjc7E}iiZIcIKYp%c}x4#p!DAc?AilnjD5I#M4K{+i<)gu17Z)#IypVX2cPF0#A%zBG+!@3m3OlGCObz8`3)*lR3`o9G)GH&$<25`tbv1|p{3U@DF$G2X%*m1s>qk#8y1HFh9bgJqNSOcho<N%u$~@^!rh&hBf+ZbcVLZV!Ij7ii)l)*PU9-MX{}Rx%O#n}>g#SnNuMp;<nE*kaJq6fcmy0KRg~Zz4orsy)ManC42>|C`8!^*CClA8eeO_sJeVz9H7a$~mB@Lj8}%sd))s}AisP3BUeB#DQSdavkT9gXfRY0u9Rmnmlx-7A?2uRmGbS@*w2{OJy@*uH(4g`ln30+&vpjhnQ1jyXD1$38by5@H?FP@LFp-cE=4Yalt^Bf!^CA=5+EMfNmQkh!CWJo&={1(8wH27%J$d}`2-#w`m3ep{vtJs4VQp#Zrcbb$053cW3(6S=VLv_rJ=usOsv+mciwD+A8)bd!$tMAHY$3@T)=9a7M;;d3T&O?HHQ*#nNJT=(+~U2>f<O3}E^_J(e56Td3)rPot%<eM^3$U?Eil`G=MJ|k(P%W+yp#IJ!^(FdRK;UxrW5n>L-_q@QyOwgC4>R)H5fT~#@j0dfZi!b$O9l8LLaUQVvO|c7eSt;fv(mS7<)18k4tGGuuABAuQ&mL2$MSVNLg>!JUPCGE5SEeAa$K70U=6rh)R-z{6zw|x@9m9xgbH(?m4bsC>Y#b0ri0N3z#C2-(T!(`29DuA+N`!u;CC1-CJO{oNT4^v4vPKx@EsGoaM-9=;GhVyS)E2c1O%v#S^d*ZnfULt^7F-8XkR1YBp7kH{*x-3=HnKGhVr}+vgX@%VurtXnM1ZTz{m7q3=xQu)~(Fi26FXy-au*sHfUJUjT+X0IZ!=tqmxz(GSr+(_5~5prReces|nnb&1ZD^Pbw#2gsXCToUDJ5%PQ{y_H)0=y6JoH`QU*X)+H95dv&>>QhZ$J8%q9>GvQFnJf=!NM6aOL7+TEZ8e!BrEw?AHahV)wCdAQ`8oTmP+5sgaIkLqK!RQvS<Lb6-nWsR0|Br-W~Ewvr7APErZr!}oO^E_gq#l0eN^&<$x(-5D6cDhg&O&WFXKPwZm&9PN0N4jHMxCm?%gnp3wOWj`97dZy|WO2XsC<TXq(NH*d)hG+#jLg3cLrwXERW~_yH?S9a6Q8ZIBpvFKu(y0;qqTfg=;(lGV%f!oPqwNuoQ(!x+=`=WHmLT;s!F>HQ>ld=wrrS_vk?usf-+BQw$Z{3Uo6?YBrhS3@9Y*Wq9+c#Rn>CY+9DR-90@iAMWds;;~%a{>r(jZIfc&}(Sdm>ghZiA)x#6b511_AwVK{*JjDQco@__4=aNxZFeEC7*re2Xnq22vC=*uTiQR=S9$i$VWyX^9{qu+omX@4g<~;)DyFTCb2mMIw-Xp<y;=+CR*LXD<$cKDZ>b;sJ^{NCIJJU@{z~c;LM;JMh8s$LQ9*h3+ZrF7zAe6`%DpO<Tv)0zgtmuUZYn3HP(B5@&Pt=F5NS5paQeN?L^#FqY+rrI4~>1gn&zh<qNQIacRUJ*8fJpiZBapns<dv<uyVsw{PxQf9wbaA9+l+qpD6N>1eH8FVT+9{sv9W;zuv`@^g}iB+C;?yL^5eK+Uc$V|Ed6S292S_QZ8)(WSWPaw~*5FG+OpZvm^ZA<W-RsgV(tZCO<rM%Z|8Vt~#+IneA7(gdUT4=ptuzw7cAalzEibA3ndoZCs+#${7=_+pJogIIQ_zMd>2QFy5J|Af)eZA0lL-VzlO@(-Qc7Li>cH^bKlO9b&YMqzUhBn@Sjv}%%P!<07XSKQ}fkIf~dmwMQH93^-M->Y)NDF!|y;h!e`o!c%5ZE0KaViNLpm1_U*r3!&it12`K3WlKCDjb$F=j8VoQ+mY7Xn}PScb?rXg$~j|3@2~1;m7H`)S?y=w)Z6Y?9_92-l2(#Vh9jZf8PFewe!aW_nJgWkWVbYW`c2#-$`Ld8DcuaA0hW7-%c^qJVk{6QVD&#C{SGz*;(nqU~Y`$nq66U4oo}<Rz&LBDXJXedr))w<WL+P7uwEuA$XSRompHIGia63<&Beuz}k=ic$#szwAC~PXo%ESA>RU#b9CdqOQ_Y3`ZGI_pMDMs5J`L(k?^r6ns-90nL4)vuALMqPbFpxr9bh)=oq=kG&3{}`lGw!j_i{PdqKndT}+{I{ZXGQX^7YN7h;F|jBf#OGa`qFG%bEmY5Ypl5i=5~D|i{rZU)3M0d2)4Bd?5tucmB`iRBx1BtT?_>w^U=GN7AC?3TSatsH{Tp#hsQ6tRBsK{sRE<8ZMIqJsU417v2mURM}`R<+HOtDcju5}5XlB)SyzPG2iBhF)}dY8+EWZdIY!M9EZ2tSYShUsEWYB7REjtb!_ZonYboibNF6!0)4o0t6cbIn2a^r>}JojyML#kwO4oJGqF-Zw$<)j*SUsE_MW~-|F&|VH~O`SeF{bC(=FaQ0+DKE*MtT#jC})E-8w{r4DxyVUp32g8zvI;K;Jb(4^3hEHa@H_ER^Dq{#Gu^A+t%T;v^+?i}c7ZH7Wak-=_FaaP6^YfBx1o6HNx8!K`4?Sepp7l$j-xisN`!SvKfzD7I7)<#ZKXir%J<;cPh5kr5c0~^YqxJCLFwITvT?QnR)93y}tAe$2o8;2LEUd0!+FSo)!5~R{{j~niXh2N1m#eng|N$YDQ$VG^s8z2O@ZMs#Evc9$Fy^IPwo+m;idn%~xkl9G;?}-kKQm{^ahQh6WxW%rCwgjs7i~lR>#c4$}km;}?KkhlY#TTG280R9gTW|M>M=Gm6TKH2ufdYIeC5$whHJ_7BY?bu`NtXf*+xkk&{l9Ki?&fE`BwK90Ev7qBf^aY_MQGaKmH!N)0+S;4#x3pu6g{dgTT>E_9gp9#N#-0Og@<690=z8&O1{J)KOkv}Isj%MU|b9%M|O=I5HbQZAGrVn4QpS-TM@~FImQCDw0&u%{hC|CJic3Hk}0K>l6+H;^Q?6Rz_i!|>H+xy^8xS8rGBPQ#pU6=4g2ME$gVXPUGrRh%n=KrNvQ`apirGPJ!oTDT-IxU$LiMI*>#uIKQLs1J{Fe5<pFh`#bYd=Vb{iP?v1StpThS2`kVj-Q|Dcp_f+>S4c9eaZO+`P@;Xu&RVcNl5=dw!AS7cl-!fgBzp;Ji?)6{Jcg}>nO&kyCQ-RTW7tQA|Dfafd@7S4@|GnEbs&~5ZTzvUnb^q^mnf>b7Sal>a>c}X@!?`X^1H`E1+#Bz9_ai?;eARtc=8sb8W5nG}&jM|p2Lc2S$S)4_?cNdH;kV|iNNHwb!hAHK&r{AMW89l+vV5l9zFA$hbxF5pV(Mm1$MQ^2yi|)eF4Ly&skrH0zY|?U8X*$<!*&fk%j12``&+l>`P{rIFXj6?T5ir=TAOEaQSP^zmC@h*U31-z>-sIG|D8Y{i+5=#Dm)jpEY~oxopZm8-Mz8Z=~5VpK1fZ|;!S*}jplQ~@L(z*&2@DoG}dKVcs>-$iT=fzbE~bLH}#wKGjc;Wk%&TbZ+$|5f{q2j+E@~78HcJkBW!fiaDwTZ$=a#8o6ffRr?=N_E%Q~``FDG&eQRH*s_nm9qN^f{CQKkHWjc~yFjMnbu8PSs6Yg|b9S{ZP@^l=d@;Cnn+P&VKJqUeMpFcv%iu!HZcwRef=)83ZTX>?Vpm3;g(DAr;aA^&hI`7xGEUxxX{D3hq9t)`7;v9Ce{{<-pv1Vv~oZ+839*K8x;m?@(BNiN(>PxHfr)N!EnwJ4>m=ha?b-ApK=K?*7U-z8)PV(UZs<>DWEDh&LcwU>cTlXPCBJ$^&g(;mdFd)pvGx5M<QEp8&OYd}OO2XoQ^L;(UEDlfQ)Uh}f8wboX*V1{qSUjkTwPMIFD~3+9%Ibg)hl)|Etv*DStE@~WigU6R+lq8~e_`#W`O4ffW<S78q-*AXvg>`3P`8HSGg%ZZO<@Hc6J7P4>+W^f`b49`hiGJkWPya8OlZ*F;=&I#Z3Kv%LxM5~-Ovr*kdU~^SR6P|G&go`TmP|J^Hh0bgCt=cv(qQf<&t{AZ1(ldcjr#-XMYe9q;`53k7HdF6}lIU#aYrdY}e+j{+Zv=ody=8tG{!}?&KHMeYZ6?R6+A5zWs9;c5aHu-Vj?!&jFt<>)&FW)l{Xi<LAcMirls_c7HPoc}yFL3A1?@7?0yBtm@Je-BFVr6$Enu&Gjx8#p~xXsp_k`%bV_Bv;DdYqY0slcQl!IS>Js9_tp8mDTqXzgF2RkWl2k}C3RUn|5wwMyFCp0`=;z#FJpG+0V1SO2qZ+wDdRDv?D)~2{hOz{zkAnXWXE(}8F|q$zX_9p>DfuHB0e+2WaZzcyz1EV;wzqIp-@69je08886D+HrEB?pg6?`igIh=8sy0oH&)4+r%RhLH$cR=LOGAb>4|Pa}<B;YZLLsr#_uIO=R&>nm8MP-13-<$qh%N4%?%CUWbE>_k23Cit`CFgM&fl3z)@0sHry}$H&%dnA88csf=P8r1m|pzy_?o%?GInO}i@MW><Jsaa$j$%%+)R~yadqNwp2zE^PF|m}GS=mFoxGIt=dtau(se%_Z&N4jUB-c;!N!vyl#q}RkB|^5gbKm`)wVDO=X#_}J_X+1@5b(!_cp4xXNzI9;h0bY`fMJEED(s2z#AAc7gUbQjF#aU-<W|cqca$jxfgd)-S;<hatYcn^p+K4*q>EatYQabXvS`AOn?C4cQ;^Tqn+n#bJj((@ld$VHnQ=T2A65ttSatB|6SJRpM7&mIanak@W9TS*i=|Jn(LWQeY!lS?Aqz-0n*xJaVXvdFKh239~49vUR$}j9G(W`k+3@L+8A<sULF};oW**J6$_B2^XSZ-a}=tME{fZh_s!F^x@`Q;bSAkQdu!@UDu7s?zUrn4imQU7i|V#XqmR+QX8D7S#<S6U+PJvt&du7KdcN{Ebj{z`8q-!C6@vvK5BO~X#{=tD3DLHdkch@*Ary`Z;|O7>B`hN%P+-xS(v*_R95CJm=6Nnlg$>bbH+}S~0zC?j#e2O92Omv82pJEv=Bf%|F3kjpA60{Socsq446|y=8AvD@7zsLDw5^yXKp740XQH?+uNW5-p9%D_E>;^HK%Yq&gwb#uGhLWW=A?NYk41M{ZJSHcj*f>a!$#H2T6cy%FfuHwK(NZ#%H+cGe#_QuZkdi9o84klmx#>SuKCVwyWIBHpqcM-T~{l;o2%OX-8Oh@nBA$Wp5DzSi0mrWNyR9vB%)Me92JO&QfWkkG9mz_GL5Qg0f`z_h!|B^P=QqyiIE~kAe2gG#rL7AN~~l;rD7F{GAUJ63B@1-O-iF`O&CQ>4-={qO637!IUpFKD-as0j6gIMA%Fp>S}ho<YE&L7%?L)xO2xr8*mSZ=f}x@iBozQgTU8w-4hmx&9;FY6(nmze2Sf=5Hc}y>h%ith2$B*ds+5S3b&9fdft6ff%z#ovNr+LtRVXD7A^;*#S4WkBVq(I<1SqLWI7ASoh!TjBQi;+aQ7A<qdJ0fdVI+-LiDZO}G60861!Qnt4<V3+5C!%CQgLaJTp)RnGF^r`AZXwL2PUYD98g`9ioxc(Hq(`%oGS*T5)Y9J6$r=!sX`4D6dBhhf``O`$VUW603-o?B1j+!fReGfB4k{d2oDzpR2vSOtRfmFupEGSWJI8NkQz=rE|Ck2vM~~=pgtQ9qm2NlRB`UdF?0d|1OVfr04N#_2ct5fRMJ9A=>f!~ijjzrh9$`$MKY2@3@HFY0x$qTLI3~|0A`l$jyX8j(ve*765Es^Q@U#QT_EAwMLur943%QRGPP!LunhaT_e-~4)9!nSrJ4)Yt&Av^K%hjwo0gdvoB7M_`|sVQ$=Q?&cpPPo@Ij$mjV*IRIkIZFJ>_k1*r@cb7>+f85SbE_)kdnBje=P_LC9X)XSECaCv#LNtrc!uv$g(kAU%23FM!F#0e=L#Vw=PmrgML!>h>g&RdtDO_DBipgob$Bx^Pl7bPd%w8vyE%&9O<FGd$ADn&efaPHnc3O$+v8>_N(&gT}z)+;0oqO<K=yfF=+&?9aF{zw*jchK)0PEKd|rUgR)`+>e9wqAp@+Ld-0Li+c<Q!U7NXEV-@X38QhD$kcsK+ZLZ@Q8uxTM`VF~n&3N+*3I14Ye_=gGWWla$35-B5I<n+;Aa4$=~{s~xXqkY{UBZimLXYo^<n|*Z21;cTShB6%-rK*(}7YW*ZPi5mls8d`?*OcKza)H0V1CZ9th4x>?)*%lKcWv6EMH=6(#yy)NwQ~Iw0{dy)R2<#cs9%>!Xj?$S>#ra4UGKj&hbRPp{Hf7okGsg?$F?806cAp5*;wLLFAC(Vk43tXXLZ47?Nt6$L6|6Ti7#kt@x?gi6ZS4}M7Ri5g;4>2^K#`0DDP?<!X9<2h?Y36HQvLdz)GuPxrvO+^$UA$9`NGi3P}RdKr^jnzK~GNqC~R??k{!0#?AoAusQa>njsxpc#Y5A|-z{Gchf*E-v$SX2mo4d2B6-i4TVpz)JA(Qrg88&{P<^m6jlI>MWNo)8IFOYD=x<F=!E7RggOu46nYdtfvc_6TDLY^v1CWXW6uN*DmrBAp%Q`;w49m>KB79Y{p_Wv$9A$=q^usun*A$DY*o3yQ+=IuG9jG)i&_371#NudfSCr2zwu4#;uH&{~Y*icRjwYdhhsf*9^mVq=EbOe-Hf4PcXtyI{F`k!OxPFz#tx=cl;F7V+j3I5<KekPfH*AloVR!d+c9zq3*3=G=!bID9B^fT5|S;Ja6589n`8^Ug3YFwQ&mBDv5l+EA*FWAw4Kw=Hj&yJHt7*Xe_n(<-!ZyY$0Sjm1#wL|R~0la26X@v(TF=H>G9$0gD1uI7UzcCe&T>Q&&c?Q!;*2FMDNZ0&!O7ujajuxEl#viX!KJE@nx4gZH$fqzkyC1!~Rs>~{=l(o5e#uwNH04We=()MP)YK)*4?f!_|aAPT=Zn>dO!pFf=R!0hf8bBnn0?x+_ku1Rp!hILOkXQU?&oxQP+h8UIP%zy)Hl(b<nCMl@!<r|0G$P<Yp<wtM@U)@q0%Pz1H3VGn<D9Bs$n!cf@%BCeSJTB~cMOw6O{GPUYkN|cAL(bBLl;f}-qu>uz4OCat2qGw&q)Evg??wGiRZ_5dryhX3h$Mw8W?&*CCsKzd!5qdTeleq&D0}G5H|%$s*lm(GsBQo{Mnqa=teK=h8TKMSJ%8*$E*uAJuCR4_|3vKN00lxM;A+OKwiIYFKPexiqcdhc&@wAAwU2r)^4&|MUiZojbxjsA_mB1fgLzvKX|m8VoN1|9XQT#W*M@pxujHMgOY=>j4wT95Dnwxi@GD%M00c4vzFC!S6DBODO}JwJh-l17*xIO%Pv=u0Z>>l9t;cFtj3h#pU?!$|Jr3fclt0J_D0Q4YNAlkwN-!$D-Mh%A;%ck8D!=*D^&Hu8dX^|0DlQ|MFY)el-IQC8v+Il`9gh~Fkhitc%qfghUp?)9c!!_tbLuU<>uW9Af0&T$BI#9B#k19N|4q$<m=evEH_8IUrfL360T*Ze+y++!IAiOGD)un^My?7N&_#k1F`)W08Rcy3f-1Jv4o?6Kp-_W#>DeMVYx0Xi&_(SU<3*G5Z$$ptX4q`#u6}f1{mQvxFORSd0P2MY=b-Gs~bVc-ypraOLs5NGRUeV4dS<+p<`AJf-PmGZULA|kwFSj;}(V>IFXSymYM?-NQ$$PZ~k;<NI)BQQGZs_89L3_hHfX-{T!^)BGg{G5^N@S_8d97L*Upc3<4SqHAge73C57!3Gx_Nn6-~<#LdgOVNbF;Ylct|>jI$==$_iuf>gQuu5U=bR=!480FuZHBV<*(bYQgegrN#yRslw87Jp$WdTBwZ$~x}PRtxEZEDqH)GrO3jlHN7b*cCVpIgoDhF6i&IatqDs47Q+sDhz{&+20H}*P}L$5g+?F=~Naw-$!%A-YnfdlRGJmrjuNhIpwgwDlbetE>9C}ZR#-2o}hTyWpck+P~O7wj0x=Hvz0ReIzkf#wQ{R1Z}9<H{{h!^9eHVJV;1uaGE_Pd;sbUPYqu7k_We*Xip$~fIpRDVO{<fH29uD&evkL+labc<)8=Mf972;kiAVL%rNxro5ykk>{q|01!W&(KhCj}}LK?f+u+$POskA6Yp%a0`A(Rf#13_`ntVUs>c3rP)5i;q*!AE-VRIxUnh+_<tYHM*r%2kD=L)w0dg7g1!>-WZ8G3LBUu@xa!Ys^rY69|&8Vb8-5;%YsmqC`tEP2}y<=o&bmC%#X+|6X6tiAe)MupgHC5d~YV90BZirk|*xqt@l1p1c~%-edhwu$0HzU_C29!R=qu%7j&0xB)^T0E|r&eeza&0Zk@X9+`BMRw%JANPNg4FjRhk6jJ2JSD#6c7@+b+Fl`>9=0a<zjqv-KBPr<-iAYf80-N86^NSTQe)KK4_40Z>b+yb4s-BhctT_KBm%|9(^~3@SN0L8wC)_e#gH0+HUFys>OG@}NT~5XIFAm8YL$^3(V?=pmOdvCncgDW_sPw{}%>f$Bs-hLy&S|C)N@+VV<c6FREGMp0>r|XU6t)ft21N^!@&n#?(Q@1v?GTm({A_@X8Mshg0A4Wt&aRxf+A6bu9>+}eA|eDbZv-Z<Mb!^O2Vxdr#686BSNva$R^P9%`A{;z>YQs{JXJ3O!_hjRW@O6d7OtI|wVkY_7QtqN$<VrOKiez(-i<yfhk}CUCYq^=vx5VWkBFOG5Uv5ksmp9G_b+)AFj3M|#$~8)FnuuK(i1&JwIyGN^xWNSr`K(|DAx<EQI$!5q+a-&U#qNR!A58oGjfpi<5o{dgV+fjbnR-^N5C+w`Z|}5))M}lwB!$y%*8d27c8ipRqdQxJ2ysgI_Jb;ed!DghGsqtZxGErP={>sf?(~N$y%gakC)x*M3dd9wYEaH8pY>mQcw&P`wZ;e$s&K+R<7XGAD4<5@T`e5dhP~@rP|<P(<u--PVDp-0^vvAe#qgWT_79qs)pY#q6`4|rUY$)A0k0wYNNh#`<LM7mVnm|;qbEs0AtUCMBYKyK6?y_iqaTHCcSUM{KE9zQl@HnlrkBqMCgI)pR^}y^pi<!=KC2kN1=JP^T1)P+^h2N2UY^%flNK*`okM>5H(6FNASexu0LjtS${=4eX`#U4isc=+(of#35&;%G+UlpZ@thB2_gp?Oc`RNm9s#mPAwJdIGAyV3Y|Q;c&DFceC1oWh5vdFIY%Nv<@E~P!``q|hXb;U*Z%W$IRRhEN}#BAQZT77l}sAp8u}N^VAH7pDgs6@e9wiJdTpG)#*5mLSgmfH1g8#~>k4@SYY23uQSLZhk|w7gUGCGzp}1j+x_zaUu#{|^F_KQgY0r|%iD!BK+B86gAUs7hwpOfi7?Aj#_P}V9wf`?R16PtZov_MXm_<<(Q}&#?j7#5K2Z)uHg_qittE{En+7uv8bq%`lZQ0vSGX(A^$fE)VauI<1ZjW~dyaoS$pgriHOf{T}+CUXO9tv_|HOWb#<i^1jjL0Hs-a%<XB-$r^(MWC6Z5Y#IGr++r$zSo}4aMo}%cFiPrMckfw-+vD=>o9SK#q>OTH`*|cr-*mwOniVJ^Xb5x*TOn`NN8|a6?YQ^VFJ*ZmC)#9FU%vF7Hm$m9ruLjWE21kia5dKI!FTM3FUY^kQickhR_}mR01@3Q(0wB)Uir8!@hAjtIz8?Y6#tupNXf;_p&AT%Bl)fXX;^ypKH}qLXr1t>&o~D5*<<x`I}@6x+yxFqsJTGU~?U5tPH_CBGVNjRmktV~HbHpn->12u#liszcXikEWGHTnFxg-sH-+o2Ws__kP|est9)74StJYZMebj=!vV1o?yjlRui{1#Hw&L@LCt!$5vWC=-!m_Cj>UB**xRkaB`~fQX67MW2@^OIiK5SIUhh)V^iXB7CaLY;d}GVIIE$H3N4_qBTKFc3GqXOtP~YW4*|4{QqE$ty$}Eev#@WLH0Oj`^X`YheD4CrhlU4z;)f0dAJ+(4O3t0(2iboK<BU~5BDTevjSx=s3s?dgAMXWuRYI9OcvExQd+5D{wUlwKao+0?9wp*s&c@{WdDm5mBe^$xV5$<@Awu54j*>#FFe(la#us>F@w_~ag+3i02@>v`vhd@)NGbN|{JRn#>`8T6=CZsGIW?bPKy$R*Al9bRZ4KL~DcpE@x`993i5_lzjLa%D@Fsjfsl5{MV0PLI?^LbmqlEl?J&GLY&{C!jQ8_`4jO>}UdZ3|>`YSz_bi^H+q7kh0awX0ykvzjUsHGw)VZ%Z*a43x=r46eWG;B&rJcR%wf)6FqS_mJskMja3<p#c=tsBQP0L0(yg9`!ve_kU7>2&FfX7)o@M}+dETAprNYB_>}G#L)Y``Yq#PpktTZa&UmcpivZjbv%JnTcXT){$uyz4u7ZDnLC<y%erOUt~f~RK>^pY%s^o1CU(C%X-Vz{EEuOqOb<@*oe#frN542&x4#GR+%l;#0|He&WH@BL4O87NLM$voCEuK*#1Bm3pb=zZXnG9Y6#6ddBHXJc%Ba=Kf>h`>t0<=dgq&82P}rwhcvZIFHZJ+wzyv+>kvs(X=<n1f`FgqC&7OGXVrtlZf!a@jXC`l-@;l`q>1gr9|(%#_mUiU;d+@inN+^3_8CoK4pv$3Xb_7x_=*qYmHBWt$6}8x7GWj`3ka#XII#HWkx|G`4oivD_;z^h7r*iu?a7elDg=^Frne8cKp5AD!Q=nj1X<~9)!`r&op}-x<H{(q`3KIoNGkraRzxK=hpmsNT^*a>k;?lgnYh2><hnAS;UKHKP-EB`lUm4PNKyCH4Cy#_WT{v@KcEe|?~(6nECJ0IeHla(J>!ez`4)LZzd6<0XO${ityY5;Ll3y-2ncaOh=6ZV0H~1(ZcSe^!16=S`kxQZHl-dw-GiqVd^p@b<2gwkWZVt|T394B?}ajTmTpcxBPLzvOD$sgGxg99oBA*926uViQQw?`JjVR$^(e!wWKh5C2EMz@g_njga8jA+v-;9x{>*4cUnt{fjNpPh%EkSr28(*rax4e?yXq7C4z(PQnW}B~Q6b}+D)yWHY*=p@^?FO9cNz4}<1UUmUFV+#d7>x`uFTtQw00x6+~P=Ki)RB&WnZlS#O5}a?gTB>BMSD52-4FIn6(~-alCNNjrd(@l(_07o}&}gQJ;;}cjP}9Q{oG$Yy|Gr38KZ#8g?a^e6&^G^i!+SoXvgkV6P%0loD3Vf;vZaW|9jN5Qav%pOyr5;JBaO6zRh?P*O6IZlASHIC7KfR58>0jx(MXXR{Xlu7A4GnuzMf@{TggncV2iR7yeTuMK%tL%`^UZ6yyyuV^GeDofa05rptjzi-F_^T9L9@tLu)Cr{Cu31!Sonspe5pOCMZ>Uq`pks)+OBJ1bY?oa#gYyYKhs7wKc-JESjCdCri82PRqsM>Z8^U9-eDqayWnKi?$esnG!!peJ*+8x#eSzU~Z#p-000NZ6EM?r1eVZ5$tw($KP0w7?@ptn%n2)VFaHL;6mI_}pd`5*l9zbVP^V7Q}uZFBP)Rx8Q=;(XE!&Vkxb9-rJW%02#6BLzd5%p*}KjNL*H{>E798Lk?!fZ{8>us_v6g1=Xu67@-Y+G|}lYRvV7h#i|a(X=dXKn6t!1Q?zxE2KvC99gNUu6pDnrG5}zMFnNJQ|qLcIxOn}UwwZ`QdN`Fgl5W|46R*kqM$$rz{*lr?y(uaI**=w#UwwFZt&8X0X^5EHqdz$myfyDxT?xDM;(4kYe%?CkYp`)qorv8_=C4&?31PLWTK_jqGZlRv1WH;)1+R$xL~me6N>F|8PV&%ig3$fr>0v^a7uir8T8n>*qbVYm1EltEDZNJW=nCjXxM|S!Qww|^iK2&%4GxbTJ*D!e96EV`rQC;^+Gj&4cw3zqwpUQ{hJtcs|9nuk7ot7FU9k<BR=u06MWjS+9)XFnXT$U&n5Mz)pVEZm4d$@@<dWh8_BniiOs7;>K*@qS+VJG4@%7KoQ1|dM23Y^T*~1%UCp3PW@BV${sp8|Y=%M9&nyG<ruxVi2lKh2p3p0?Y4CA7Ok{z;)Ez-0`VWUucVc9f1VL%S`FzW@;2gaXdJsJxB2z3eai-8p4mg*#w%vW(@KB0amkOyLDAYL^%H1T@+m+9x9fJy=ND5l$lsQUA!g}kOgm5WH3TxOi527E_T(Q@XMuG_#+yS-a!^W`$H0UR!s9K0wH(rR(;VGa#6XL|{b_Rsub2J88|9+mrUf$bO1L|GYfe^%o`+o9?)akayF|9uD%(55E>9ch0Lh><Tz1he&;%JBf2UAKN`xlWzh_6=3c7^%0&MHtw2pK6QWz&rv;4Q@ZX{b<spj+lKjx86VNTr4aK;%~i%{3J+<OF|+Rpcy2JXEgzEi7oO(bsA;1YIl>r{)ViF5Odom^O7xC2PZX3YV?VcWCi7ns5dXQiBngm}KtB$N52WZ)E9S(_`EdGD8S?6ne&UQ7PlCS|fy4q8k)xd*`N$Y1vW;Zw;xkLVi;!Drbmlkx`b2OW&p<{hWG&<e{~xnI{{|of22Fh(aTU-uc;r$o@&`!?A5I-BOz#0kP!hbAi!eL?h>C*CZBT?$6iUuf->R0L<rd+JhLQvDyL+EW!36dwzc&s8YoxKwFpq_IxM<<b^f-p7*ctfbN!|6tx(~M>RaZcqP4Br_tsclT`~vwxp(_`zYXn&)gF9))5qRe43e+Or_C~E9?gb>K8YB84LBRe5y=QGONz)evgp<#bjEw3=1E!TwXe0Kh=C`-9SyBu@8GlXT2(KF!jyl&{v=Co>T25gQtY8Vv4JNBGk=XH>ORmu%Uvj+`W*o$pC0JK#>r$-%ken(`o<b11)I{G3r5lw)Q1YuPdPkTAP-4G$^(tg19!6nEL=aEfEGS1$qUw90rHTbT;z)uNKr$&fem%@@42*+Y9<Sk8S86zYVYZ#v7Wc^F;X68KZ*Y?y}xBA&6&rr+z3?bxLzN-cJFRV5g;rToC6_sTSJ1{7&i)xx<PRlzUBkHtro0B7x<{Zn5=P>f@yy^|M(jrK3HY9V)}xPTG#hhrm0j!eWT^I1VZG`BNEOE_Wae4It2`JPy(jXz@)Y(_*YmDnW2t5u++RuCJ>N8ly9Tal2H15b8#F4#;pD<RC%H#IMY_sBL9mZHm?v2EI@)vJGPInywqe9a~=~241{YFRq<8g=1(YHO&l52uRvOM49!vyF9X&jx`*&!ZFEYUd7w<e%aL3zz?k-^+F58<!Fru13E*1uvg=l;fu4gOTU{KOk?gm(-`TPaH)V888i8Z1EMa&w#FM%6rNN=Gx5zPGH4gUAPP<Q0Ix=RC{sjc8mSJ50WhVUfg}~Sl^PzkgCgeXnsbe$V*}`=$y7@_48zHEy}g>vOSYR`W5r%qw?i7@uoJuPhC?sN_-=|Lg|oFawqV$*T*zem%Sq4G0_jFYu`@mA!;p#Wst(zWc*Np1@OZhw<sAu!&dbcbnz<E~*|_k>A6zeZ$p6PVg@7=ykYX(KI)#b5OIT=ulY(yf(r&FevxJit|5II_PyPU6y3zkFI~ymWuh4J&Q5@jF6y3VBZRF#T*ZG&btg1n3xM5<L{zW$go6omzVQl<i>L_>Y2Q&6ZRz^*S9Hy<ZT$^lbXkJ^v0R!8(PtXr-HqE&YrlL^k>8?M1BK5Y;G7qgbmn9lQD<y8AG}4YTkA1Vz)HM#7<z%=RK}9C8r!?Nfb*nNUk0shzf`>sSbR+r>@M;uNGTEUXH(G7Z{88n$D&jRvU6~5HA7)8s3LH5jK(=0CPJmprx$OokME#}K;Mz22Aysg^?xF^2<?nlYS0Rst7miE5E1|`qJI*_;2=<CY2p?ru>I4*)Fb)Y93UJN8dKBQfS%51u)4ARFJ-L@-t)Ohya=e0ft5%hkS<66z=fCQfpsluBB{ru4Y>q3BMgLk3KaExjFrO3pYC(b~Y8i-eLtaZvo>-yFl6(|nSgukH4vYJ&`Lz~zS%q<RQ${*E7g#3vJJzMBY|?XGXd`g&EmPr%*(MEpWwMJ`=YwBj4Wq(%9lf=FBfW%|ycOjk0vLZW%`e3s9Mnz_9$Y!hw36OdCX9hq4P@7<@l%XRC@Bx!V!8TYVA8lXs!gsgKWi*y?`7#zsEZZ4-|4tSuJH2J*(@O?ommMGb0PA#@?xQqg!-|rTq7L-0xq9moM4!9Q1$+LD^}ganL$Xl$&`dxFJ+aY3JfHN)gnS;&L8-<D?}c^4?wao1>ku<Fs_E00$~)hDuqA`jF#45OUiv!P%pc}R&{l<aHWH0ALnT+9xJj_RchW6D=Sof2C5h1X^X?b)r%E2DlbAhz_Ga;ZsDiWUt>0Nz$&7TU*MiYlu@qM3z+Xkz9F#0W*mWgx1pkS%vp{4Ws5Rh=V>MPT&$-hsS=1W)8}wqC3b)iQhDa;qp&y$YzbI(O*MIKj2S=?$q-Ljyx<I&!l}V%-0pOoXZGE&;1#bRm!(tkNin0{;h1va)L~;XPwKRIxf5kM2I2aZLx!6Oe!h+bY??pf>z}9|Xpk=?x(_yG6_;V85T`(=O9%c1E@}$|mW}gK+qoY7a-QTIV;cy$3LDtGvVE*f4onv$x#g@L9t6Q|3Ep*h{U^WJe!2j`Z>#+u_ocy-U+fSm4Op1VRLli1rjxK&c9KPn7a17W+B6-ejGQCJY(>}I(jOD#B|>|ih%kWv&(o1|k6jiF<*;5U&#s6p4^QjxP$ApoKVRg?(kzfh{x{r9ZS^`QimDpiSL%%`#z{Z`MXL_WZS8yJ;<>eKYu^eyjG}ODWuiP1FskOeYw*YU1+!9eY@Uqx75=?%c^{3B=tXuXJ?XUBoj(RAa&^BMdrD4%Elwo?a+6-#rK+EB3+kd@?=Y(b&MMuWAGaT$6Wt99VP?a|b-$o+dM)t`aO!7_Jt_{Nt>QURHcoTcZoH9(9!+cP8RmiDUEbRFW=O!*b#RKy(&XeFU7QcYa)VX2`8w@m=w{2!Ka*sVuwm6DlNFf`FhN{t!FG+VOSIdpjac$9J54d75AU!Q9@e!n-_DKF10Zo$LeM1uX5_lM$n#A~zX&3lS?qk15p5y}QnZj(bjow=CYGFJus6HQ$jLr+9ff5tkOt^C=A}8`vz;0kZV6Fu<XYD=VaN}*<x#-G7YqYXdy1^PvX`)MeG2Mr<GYm`B948aj4p-0_;>H@{2c;;r@gj!&PrFB%Or#7x>>-TnY)}fFeu+#2ELDk75=-3fJggtxk}N$bax$}F#NscB%p^pHuBntpV72X(I!>GYK^yPfpcsW+|R$r@ODW;ks+3brjL6Y^i(pP$Bq(oX8?x3ZVjNNumhoGWK*^S0Otg20BHbf03jHE1~$y3EqPl8RNCsC@|wxXJz-gHSHwz*ZT97xyU#dp$D>;$-nA^O8`<dBz2svP8{uSU?+YVXw88XZT!^pS5dLpMHmwBLL4{owbk5Z8)-l1weLg~(F1qMgf?ejo1z`Ft7NlEh<?Ku7^i}5zJ9c}=Ause1>fLI)No@~GE^S;3C%uHaVsYDELyzc=@8@Eeqha)2$@9pZJQk*EmZ(d4^2!r_S;%{^7g57gXW|QNJgo38i)g3|Av{U`m^&7ql^zwbnCFnO4yx1`jpAmJMgGd9QdK$%uhb&3JE1lqo`ii%>1J=|M$`6K(A=0pX-k6RENh(i_J+51C+7MJZO?swU-9j?(b149zJC9hzX&X#g(?)%C;0s1LDgPAOy_ZypTw-N_8}Ck&Ga+5tE*uV4{05Hh<ou&ji@X45+k~xS$wW5BkS%OehX6Y#oc^Ew85YwxC!Ola=a1_p_vM%!!G~ZWFLK8kK13yBHisuHt#BG)Uv#{@!mVjcFZodroTGOqJ?cNap7K6O&YnM#T8-Y-o0$(jlQvlfT)vdg0~KX;s{XC$%v+>amjHy)6g<v=#bUHN=8IMYA%ccaOmBjb_IjcfZ0w&v)-3M58w#D7<~MF!McblOj1N$h(r_$0V2w2V{wS~?<>u^{o_dFKLVZohu%;BL-sBFU(sYtAVr{e=t}NS5dI((WOX9OgCD%2uV{UUbW;8kgFXkvQ_4cb%lFSSZ3{q8Ct~PHB8i@prYm2@<@}V29=RAu0;;X8{QZVE1Ha+o4D4HKo9SEb<>p&vDWrST%+Fsv2M7O2gBxr&o!elLCunIzR#tFtPeInBQEEN@PINuMg!6h3{jLa>`#xv4?}1#PeMPCmWKSYJgmn>S@J8;MQO#x2Y!$-$f9h?#>q7XOsphD=)*N-ynu+Vq8oIyA+TwD{iosb&hi}_6@2Mq<@lM`o3nN7*W^2Wq&w*N{i{^>w$fc3xhdve*!j?Y`agF6+=*FyU9tpFpUAh&=U5qmcUc<<XeDeyz5D2rY4-#a!FL(qc*YIb0aCUc7P01;9<)J?_aYtb9wNeZern_(+DDd!1zAD!L{x%N~cT&)`+fnKzR*er|bAWHPHhXmHl76pv<l1rGiyrL8wR4W&AjbWQ!oZCW`)R{ZZTTO2rURXJZcgYgI>rV|8}qQI^|OJPRf0YDTf#>Kd&uMZ>=wE^*UA#D3xcNhb|#h!A5S?`>y*H2G`Iy~Nbd&EBR5+4F%&BM;fic_>w)wWJu#wgBNW7sSF06XSl{g|&s)Oly+4zWa3I9!6Nc~x5l(qp4e4uBZxM{cY}Q#(HVVYc{g}+R)S`FO$auKkF=(v}1CYF#%aG4vapdQ~4k5O%AU+w&6U1Ww_PIMw4w%?VL4_5~X9*rtj6aV!+EGpPWr+G+Gz0)xqgt(~k4Cn)yPG_01Bq3V!WGwN5rp%WH;E}sBfyY)?lAQ4B|Qp-EPva$i00wM?f0=J#t76P`pBrbI<uy8r=3wpNoDdlnNHTVPc4-*Xvv!$qr%tk-(XKZcwdL9><|gQ2L1W9HvzmB^Z+fWqedT_zQfe!w|-svxdJyq_GLn^vodcjAe@w@A9#@{M76SNu^6EI(m<XboOwg&@ugWM!7tk*m)=28@&}igc@a6Xi@buXKBZKCF?yWCdBd>yW#eC=In@nw5Ozc)XL!^VPJz62U&rSWReJ_4RQo73oJw8{BC5X42Xtm@kNn!A;O2I{nTJTvEpgUEk^z--6$<G`JQIu<a?@_W>+UAKz6%kS+E$9BlT$6nkx2TQkE!8wFkHFeYhAqTn!(Dt|FNtMYyFTLMUrl17qOZKC!hq>Py!)M;@;m8p^ENoSA<%&CXPJuufV4xa5yqewP#pRxX!dz+cJsnLzER(1Ai?0Ne-D%YuGJMgn-NgE{7FqjNIeZZw%bKyc0YybOcPkPKnRnrn=HwgWef6W~H8d)-1Mb3k<fO`ts+;knqxpzb<g$=y%x7ffugbIC1DQEJxmD+g>-Ee*LtMJ+9vf5e=0U(#BdA<pGtNa@MzP@~TB>G|q~Sv%|ms!=G!}_|2}Co#Sx_2sr12oxaJ+)d`E})Th_jSnOk<z!|#_-*<Lwrk&^vo;3;xxPBE1v}uSi3wVQ#^9@psWIlKS2i>xG`u0iEv}B#`hA4X#L_nB1ld}w?8yg}8hgS;pg~e26vDwD7ZV1wra-572@32&yvJZNjueh$V>cge2AdB=?kzIv`;PGWo0O_9hzymG}0jd(*LGG%PuR`W2C!su-6dg0VKkImZ+Y<(gZT-m>ZoR@&`e#83EleubqkFzuVf&aWaZcv8Y}7NCh(8ZA)n8}6{I<F1%K`w2f7J3u9@=vshS-*?)l`OAWN;Oj4VESLi(4&NL~hb_Y)3nP?3j~{SCgl4cX+@@y`Ko6yBwwwSLJRl+C93yurP%FdKGvB?sVT(^v%QyHjTunwohREh>HEG0=a?s3)V+L3<YE!1E1L>+A6|N7z`!uOdT=Td4+I7Vdy7LsOHR@$KE)S(QRuDQ~wZwNT1F*KpZcKYi}axd;|Itr|@l8w4wO;iH4YMq=_GPj<YlfBua-~^A4Mzh|WaXCd=y=G<XthpbV1w03obeVxIa)-LJ8`n7EwCi0DE3QHEUg!>b2c_cN<UBXU*hO(--F;2|Ha$ki^+$TfPQ|BHrM<{CYefH|~C@S}R;l>{kIcxWYT!*oJD8S{;l%I(xeO1wCGmt;f@M__#u7=4LBbt=EQH=hQva#x`FV6wbGNTu0)u>qXJjq_N#Q<Fl*G&Q+N0Qux-(p?}9-@}rUvwR1ynD+Xky$QAhmozGx(#Lt&w$qvkcHGznhLl$LK!@C|$AA^5P9=7#%{OR}URwAQrwNamTc*UUppUL(+}6l_4>%i<3<$ugn^G74_Bsq`djf`Hmnindisx2=eWSD-DzOw|WvXlphd8BH<dCMb4C|keaq`3bIr+)p%NX|AYbZ;xihjIj%$V;}oEO4_C3?a05%>LS0%dLJA>?Y>k?`v|y#XX^KmZTzT?Zi8>M0jM*nvX$hW3YOEZz?)RJNx)&2QJ^^ipWhvELhH=^_U~KifY^rJti(USnzE?Sc6Xhi$l;;4Tbu(FFU~rbu&%&E+<0uB{%#G7T?*%kd}3)A4zemC?Z>9m5N;0HR+~<(<`p<hiyn9mgr(nSqzkR_>|(x)_1y>>b_`;%;uSN>8C0rIAg~F-{4LP7;Tif+71RGomse<^D1mtdoB&cS{a(jTLbAP&KQKKwd2MEFlhECaF!q_40!s1Y1YJQyDddHjC3-_goZ{x`Bp=`a-B{^Cz=?58JlHC~hGYBV0>dKWi=Rm#5N~g$$;naMhF$>eSVK>by6NwutMxByOqn(JU&}(jw#u;M*n9y~u^~Li#nMZa%~9(40Vp@_l<m6%7>@D5^kl@K*@^8w51VkU*sO)&K$AZI+fM*bYSC;u2DH80c5-84B)EGPnQuoa)#ENyCv5A7SrphJc6(2OAZRL|y#F-@1VyZ8FKhQE56nJczOktBxTmYtfmXISA>70Q@e@>dsuGFO0fsvN5}CZ6m!4^R2B62-&;wW%(U=lViZn?jTX!r3&Scgf-#gu%camw_tQ7YgC6fLkk>atYo{oYX|@=GwY!OXt%`W;z<j-X;pby4ZWn02J>R^bLr@GgvS*aLS}X7CPvz|D)4HC;C(VXi>&ot(SioV_fe(BX%Jvv6gol&Kx8Kq(B3qr*8fTzr)rRtHFv27R0_2pR;^0I`b{`ZVTwUu+L=ZH;Je2S3R*UE7&j=N*mkE2MMfRP1DDS&=pfW))0Y(Wc%~u4_3$D0y38Sfx}1PdVByV-ur9{J%9k2j%^8|~%_g+t2K=djp_pOS^G6XvZ`&k506>^H&*NsnlfW<u9}%&wn415KHUy;U%FiPbo;0Y+ZO8y?1PhqRUEvD=kS^5>IB?Df_|nyZ7%ETuKu13LLXqmg4a*pudK*#8zvcZd6E-i1RZ1|ZBNdz-7?`m(a<hSU*Gz7U2PV%{Vl3wox4etKeM+CSAiS~T1oNZ37@=E~^FmP^zJZVO@n8?f0$vP$hy|BQRM_9I)AnA~^_&J81%T{+JK{i^!j_ZXw$HkrMCpc49}s$khXY!hBJ2mpeZyrU)Lw=QLGsm+T71aAr_q1kwa)Pv0Ne4|Ha`+$t{WEkYO}XP#vom0aH2u!I8GnTm1D5S%jEWEGJ|vm9DV?+StJUi0HFY(0DNB|15c%6*U<qacxn!4SIJ{C2?_M3S-jQS_seI*78xn6IzY65+Zt%}P%{vRum=+2643==2-Vw2+6mI~V+$Jb%B$FCFEnDorX#dVwTgwTPM~Jc6k`g1h=obT4G|$wn%om8f!jY=2NQ~YNC=VP&QBnF0PqR)i8?5Qun-|ILWF5o1dOv*r;fmYWH2E%!Noz?f&K8t_8^3MNCtop674(Em(<JvEd8^XyVDRcIl|wOY1zqwdLIt4kqCg!k1L3%(Jg{bm=HGGKCK;XFdhJ%NHiGiX>`UD6BM?DJj8^M<GF!6a3_w#Cp!V-K|6N(;uAXKLsa~c*->)1DXeZ{6(Yo82|*$x(7gnt1Zk@!F6^8DaTWGwmS_YI!NK;COPt<XhO(QFnU#S43y1k5WJHtLWx-7;y6$t#DFI=d(EI#U7mIiZ_nWEYtbHJ;qb1Ps24^Be_?W2Z+c1957VAS5G_fFdzhBZVA|z~<n8gH?3Arz!(;4Rp6TuL1hzTOF5hk+0hekylWb7soPa_tzX1Gc8Q4mhz13S|V9f--9;^GLE7?<1JuO-kjyojxcXdqKX^B`MT=0+ld7(|G9LKf0F+J^|FI55IqJ@nCzAz%j`6$3AQ162f7%{U+efE33}NXB&)$%DgviN5DprRS6sljxYTa3U8HIb{#==;`I-v)ns#@N&k(&s)QdXZ#|3p~*s+VWbiBG?N6k5$XfNl?dCxjzeo8h#$gZG2s~<HZz6#4f8OQaJ7%f#})=*M?wn>4iAq>*d7M)%Mrs}d^scUwuv?9T~roYf@_S1g>NFT^5I7ISlD}w8+YYfVyMOfhJmPa$SbeuladHPxGW@;O^CZ-Qaba%;)2YMsd!3B1Ko_6q~-gZ7Cv_1n@|Wr1Owmj4(*JX6{r)O2Q#FZ7%<$frQ()mcrH-(d#QdZ)+^e*s~e8dL-Y%LIx$}>lGSoO)XB?H43T;^s%sey@Rr1E#ya5pJOb#XCTbdKfLzfiA-QgEbG*wK!H5qJjl#T>tBP(08>c5B;5Pl3GKV>hp^Ti6ui#v)NR5rkG6oR^KgKp`xCHOudBBABn}_@RFbude%HspZ6e-%*H$EC_F$k7ZxctmF?Y|<1^7C5?5a>5CdcE@nMHnM%SYATz(w&z%-69eEOoD#iVt1u>Ks`}Z<FUkp=a`G<8%<W#C2ea4l)6y51G^!ZTa5;*{hPraUb47bTtb*asZ|bqr?q``V~Wg}3vgFzWM$Hc%TE8PmCLQ~tSBtk=Oc|Gct@iL<86<$L?{ROCm$Y1*)<TYSr&_l(FWw^;`3O-5{?}N_F^-Mw;)72mpiL5oj{FUl-Z};{VQRW%(ueF{5BL24fGfaVf`X|5<(_yAle5W1zLOTX(=p#f(<xohN1Eqd=j>ncwPBmm9E(esRGzn#(l;4Y6Xc+e%W8uC8uU~r*!zKw<{po-<ZMnDi$SGtae#$2W`&qTIzQZY&BL|GSNwc?qP^yT*&w~CeNb;LwhWnjJ^dR6euT%au4w0T^Gy+%Lk@3aN*?tfT~=xzLAoUNAHMgzCM+ylx_{tK<s-)igx-966T_rQ~gQ=X*!+Vc2KxvX`JPp?c=F#b;B?P*qky-Aq`m<znxYK1E%oPBHn#mE0o3oPyg4@g#Jh;$i_BEw|HGw#4e3x%vcH-ZYRFPAkG=tmF!?K`@m1>iDCGyP~}J7LRTFFd^au}5&T*|AM6B6?FoQMM0%wTOfpbZ`0_Iy$YAiS9G_prHYwBxmyjr>oIyT}Rb`weA7gZBEDf2#{wNu%G5Ne&vNJ`=9N@e+yChMRNopKL>%}Z|nX;U`{TEWz22SX`>Y)%wTtPsQC<1c>^3mz)ZRB}HNv`?k{)#=1QY8I<NQFV=*x#8~;k-oMBJv<Ho)2Hp^9B-%9AGatU3oBi${ZgOZU!EQNAexV&2sviCSWWtnI0rW)V74!3sP!O>;KK5mn1-3oBMs<bOAgYWm{w6z#<|AfIz8<n=HFfjWB3BWbiHJ$bu1#&ZF>Yql=1?=n#1R8e26ras%OoXlKXzoZ7OG`lM_b$G7#sc~6kQ>kV9y#1`x!A*;>rMSuCC0;#%?(4H?qFA&^bf`5*rVq6oHVpL+kn3ZfWCf2tTMY|>LRQ7jZE_B_fS#XAPJ9LSNVsNiGKA?Rli&HwsqKbOQ4U~|wSh(6yTypzO3*8+JVmKl`-xNJ_F{~PLzyVteA~!U$hrq;dx4nm+Qq$?8^SLxG?$Bch<9|CK1c&tI>tH~1LOR!jeR#2F!*+?E5vW8Sq2;xg#pp5bLydk)($oc$*QcYm<be#+VW7ILfrnV;H)=R66j<I~>{j^>^aN?cMO?LKf;i$Z2U9Jrz-FG^R`V2=_ku;G<0)X$+tvi<lc~0H#eSv)5h|YEsd2R&_Dv_sS;eHXoC@|By7@QEphu8}Jcq7s--?5Co0a8249{ttvq9szY16PT5VPWF&NGtWaahb@8J9uUCzr;A`P(!o+zSh0n*E$UpJRo9by~UZ1*SENP4e@$X&%$AIFH0ptap2g&pTZy>n~&Um%YxJIdc#8Fabv9;5vd304^d3f+zS~IZO$w$VL=W8p-)PaIcaRQ}cB@vL;j|{Btv5ajPbwVtv`>>I0djd@<ir9qvZb8UzI~kWtd=H&iUpE8rbF-h@NAI%SuzfH@kvNfQ7El*T!jhxifxRXDS^Fl9L`_OjEr8E{9#5!)1Q#l%V_;S8H#R|FyvBB-HkWr(4adE%akLtL|ZNDCttvA7<v@zevn#3U^{&YJDyBWE?Rs-?Sx&rD_km|Y%N3Jhw4^o}fMCGpONfc!<lfhkexWQaNPji*5miA&%FZT!N{&s;25U)ZhCgzMs8Ud@x-R8K289fJM<>Nwyt-69fRY7W-Uokw)%f4fkhMsIx;FYBSDIKRjY{g$G8rMRGP2I$7Q>{klI`uqhtP3JB^nya&7$dEf`z-KRVa2<^>w$Pwzzb=Vza4ZGcum@6<t(h~kdJMA&K?CdcKD6UOL;Ng>yN1}L9XssA)gmb{>yajc;9f)Ef}NfL$O{YWCXWCc9%nSHe%A&cHX!cVm^4)-UWyZ6PCi)4^x}k(v<Lx$yVG=Wc!d+21ot!8N+^h8(SsNA$LUEL@qF8LxUi5m#(*XtD_xIs_*f@C_PF}4QnhH~$AJ?itmfsHa1}F{1ooM~{evFb={7Gmka6HJee}+w+*b)CTly~n^c%R`JJIMv6P(J$B8shz|4B({H-4?mX2=o1w{AIa@{TobG4ty@+Fkia>oD)6NcF3oFaR;b##IT_2JRLZB`6Wkj(*26adgvma3Tv7-?A#h>9D606aETkh&9)Ioif(b(+IHoUq_~PGmqGM)ha2t+LcVv+eG|v=!vV}7WY7Kh{ff^X4Vzi`sDJTIHyZ0(Y?`$HTdwE;;v9ZJV|$nk=@alKPw^cj*XO?Y=bCq-0SB*sepwgco;9?Np#I(#QmS?l-FWUnmn~-afKPY-3X|}hA^yqRL6MOK1=Qk9T!;^F|g3=GY~<|!;EZYz`d&h@}n$6Ww?s?B>M5go#4+zN~lo7+!FI8^AFW$<ug;4UBbA0^z-UCw%z8kszWQ^7eT$P<;$41Z#vsbo*~y=_{X@+g9X3&#)`Uw8KoQRTV53!#HsEJceamo*bS1gsu2T!RV1U&gLJ9((YF$Wb_i2|YZ0mLiInRI<Np8}e(HEiiWmP!ENWdjRC5mk(4B<@n7u0JOBQEMlI@Y^@hvT5F+j-X0j9%_<qRYqI**<;9-`{`(XzWY^nxJR|5?l<Srig@+V&5hS2!+O`|(hf&2x!gt`#H@AUYx}L1Cnjjix`0@&g^)D}O6kbH#oUx=h@fKHl(6eE9JWs-{^@J1&dawMlRJC=f;;uuh4RNdEfxg&d#J9R`KX0D)=hv(<{1*l_qi&qh5tXbSEeT#ZZNZZa?XFj@bMB9COz_Re`8T86KMxBn95;lj7ZPi%CX!s{shlub%LH&$+w_)$45XI!|wpUA`f^Q-#QvezYS@Ng8GaJ-PV_=kR!JWke>Y!Hb02gN&nU8gLVBAC9k!fP%~;=aa@h`+6Xj=U~<*5cb7^i-PhMa1J9Z}8W0$l+qLBsGqM<Oh2=DSJ!f46~6+*LiEI@gTVl_^dOHo8(bEM5*@@e<vEQEC2|u#?<MxUF8N$LV|BFuU&u<xoHt)*Q8n|zDkud1l}>I>|2^HGz*Kc40fu&WinO6k3^LCtKd&H_JK7lxRW%bGHL!N2{v?fF1AJd#VI+kVJ`e#pC(NG#=~O?GL6*Bm4^ldTn}k<i7u1gh*ny>9=P4{_5bcdRYcNg=EekTz+{*7SXHYJ@wr5gaUv+B-xeV;_Fy^Tdv(BbP5-EY`7{2va`2U*IE^T280AP)nft4x8^e#c?u_7%wB<&_6Viguj#dG=5bznR&~t@Om!TJ7DFmAq1e{ddc0^!<zi2x<u?XAd3%EG17;Pah{EQ?xu3xQ&=YU%tzg;WQEw8{E{!89e|0NcBtHN+gW1A@%cffR3r!j{rbMskP6@ngJBqI+2K+)een!0<TK1`;)|M6ZFQC|FjKJcTybdJne;#vk<V2_~uf#(#R>O1RF%pfw*2Vm+;ecbu8`nPb!(85F!kguViSKk*?&BS<;L^61fb=m;}Z*46@7u6`^jU{3R2iA7yAF*Z<Fm)I|Ft^D7)Mx8B2aFhiAi?knsOUyTW!mnG2i8r-C2_|qO=aP?Zm0(Po^6`0hYwwR+YY>8@iz88OD#R?Hz}m#H#Oi^=Z%_`x%FE(r}<*=D*L-vlb&^`kV{RkC1^l%lPzJ-(&VJea4Ma~Go_iePyAxPk_3n!l_EX0+`DC8kACW0Tx$3or;P(Lz?2a_y_%=R2pCcR<Vl1SlcgnEkU$tRAE+WkOuzu=A&(m5<S=C@Fp&h_sgWo|$kClfLBc4%bYD~tyLq0(6CAwTZrAODD6C#3c+4aC5c`pkOeo}G+q{<)Wvmd#<l#Wt32|TpA$1@iqnE~G{|^R$Mv5pzh_h+3W&FT-D2Sb(-QuOQxU8n2Z4i5Cs|JIleGjRR(&VJ}d8ln=sW@2TKrBQO6Y5M@ya}?B@}Q<3qn)BAEV&LUrvnS?hl8NO;oMoyZCZy)x_!>jE)`hw&~4WbdO}PYB|mHtuVjZ+VJI8+m>N6PirpGobbb0HeFOZt0{TrQJV)?qhNun9!1In+BKo>G=mogaREtoF^57)O+6U=s%GTAi{U51zs>rhn;MH(c>7**40Ml5zySsNres8WEsIEN{hZQuTA*chb1GEE9k-=P|CS{5^g+0uaoI}~-qN|KWLbmRefWa_e>JagO86F-m0C26aYUe{kL|BIE@PNu95tZTy2!;obm2L<uuz<>xf8ihgsBM)l!W<%P%%0YGJUAI1=UiW2hae3t^t+3z?p(-Omdo>ap=Vk8@{$mBab+^@D0NN!%`5xcW5n}9OdHc!Ato?PT8|Y!weWvVOf+z)(0xWZb(p01WsI{%$ixE$4KDIu{zvK)*oxyvK#-W0$OZcyBM>5ZfH))r`N;lM)ZHFA=bUq_H5Bsbv`1ekj|TgFp|-u1QqbuY2@xs2(E5xnF#%zTOuu$U>+U}COXBRtTJFrIJ(yg5ENnU=e<2ls758@d2FXAv?4%IWfjWFe1P>4s4iL5(EW>1=h`@j+rI(@s;y?o8y<d6hy?_P71YK$Dh{y9m0tfeQsMuOZzyt;gzp~=S|1f2P1Ox>U5R3M|xNE)B<pc!`?_0`9F*X2%TW!43O6Er-BtUr3^*6af-&G)j0m(UMcMh};2_oUqn5^|>E@Vt=hX+SPd<slB10Wy`ZjBfK#E{uU)SnT6Kv?`w0UQkeF%*yrpBcCyGtrO?P{08c5DpAHODh-}RG6F_Qj}!zpg9TMJ-93MAaT~O^edB1Ha<D@E~z6EhT?)Av`#7UM}TOU*n(l=Mwd_f{Q-oEiW=cP@#)Mjhn#zeE+7+NCr1wrV)TBL9Z|!kbWH2hD4*8b&!X&0V{OAIeo0%Aj-}R_bM-`<DeNmhU%vDv!^-AkP7J{TY?U$t1h@c#0#fk+f`bW&2Z{LqkOF7`0us0Yf&<6|hzS_pJ0cJmBLoE4zyvN(00j(?JH`9{mb#Qrar_x&z4QOZS?9zuURu3cJO5t$bxvzNR(t8iKHsC$m$Lf2_~(?B#(1yK$MSFdzjivVe{YN*vAk~oD}K|fJG~g&r~Wn4>v+=nc1ovs#+NVu{V%p&XO;ih|KC5}`cCCvIkB~mX{~f#>GW3o6HjR=eJb5;ly|zt_wkG#rN7HMY5j`vPdxplS8HdT|M6*@{#e>uskHOo&N^qm+v~W0(vDTqk1|#|qu-WSy36{vQh8;Zci!l-(*Ij!eLSbVF1u1XJyvWz#+Q$+tk<nSwbD+Pcve~MTc2NFKBac{^!nh}#}rzZ)@$?&>HS;ryL2n5<4U3R`Le5&7r(4uWxt)V{@2Iv^5@rTE4B3c#FolCEwurVX|vz>SR}S5T@oEa^Q7=P$|do9`QjmV94a$+Hf+0kF&b3yF<oL$K&0JoqydorcudFt=UnV>^ycwbvMz2m3farnH;=1bmoUQ=y1%To`q0Vi=;hu~wF{lq<b95Z!dLGlwTk3iDu%StIJrX8;!yCxdUgM9;lF013uklR*p$+YKOKE{i9b^)rZ#6wTPTy!D&@@Xzh{bb3Ej=S40ec-z{yWxu1F5!^3ajfRl^61I(H`Ld?8bRh^aeBsY7}hwi4nADHkM;%|4X4&cb#vY*TinQdYqLy+$W&9YG$6FdHAOkCJ(AcE-hrj@Ib@$|vQWusJyGZEm)?4aaAW_Zg>021cR{^wcFxIwccjvV@%pyN}ur&L$K)s*ejDmyWqX7>Bunhw4Nfd()vJ=Cbv4)~duYLgyCB2(x3Hrr^sDHm|JyKs9Zsjtw{2lHr4g$4{nZ#W|rMxeBd&9EFy2Nqzw<)XhdGZFy)`Moc4N9!cWOQ68jSBnd|%wU0lJV=grZDGHNtr2OgUftQA8n)A3s%J$4ko3kY0XdIy_^H5^9WtxR)CSI3#jxe2RD?=b9N!-GQCFg1Fk}7eus7@H0lX4+(yyPF78gHXFD7a&kvgs(Jt?(tS%{&+Cm9v@Shc7j{p-}MqcUFd`v)UQoJub3ljpj7QLQNG44J{OU!>QV0iICw#)3ApL33*CqFWZ#-Rc1w6n*Qs5bjrpg$w8Q8RRX2h^DUegzB$pf?D6gm<Uu`$?`4XMJpOrD5LIvHTtyF!^t$ETn506#VwCgS_^?PfYqM79t=&0+h3Y_%L@|aF*Q{SZ$~DmEC)AWBy;kU5p~{l4kZV@R<%mgGrB-rzyTr1Z{dBm$c7@GD`Yu;l+N~go5;k^)LYJlC8e<z9U7NW~^@Yh33-c~aTeQ;@GU&01h>nlt!3P2596dS+1R<!>GzP@!To&a5wF}gk2PJ6==TS)ET$)8u6xIEDav$k+RF;iOYK}we#L#(k47C+%R#}>2qXQ){&$Ka_s>~BGJfMIQDC(lnT?t>d$QSIT^lYNmP&AckH1?#di6}~XKL93~F3DLLOwv%)gh7h&XT48@F86^K>^!SGlEs8d<uN>}j+E(iI#fqOr!RD+gAwKYp|Ek6>yL{oqdzZO8Bv4sr!PKKV<0y*mM<niS>eahAAgfbah7#;p4GX4SitK0gfe+vK7=n*sKZdi5z7Y&ZN7xHZ;bhclE*^X*pRSHQB0CBL=vSxJZB`9lo_qqWeSA@XsliRzH-hmbY1xY!AZgx?R*N8*t0&lp>meCbU-<Fg>SKdEVjJqP^d4MnWkxCbV}G>0;zQcY1%Z^;2IhlB4%YmSLRunm%FcwqrjR%s~S~R@ALV5s-7wi4yvP39d0vqw5g*(;;sT@khs*Cb174xrcC`y9=e(*8_wEzmgTN%VsKOofnY<v8XjbL4b31?ebF6EBGEvyA&C?aDEiCe-g3^eOqk_WZo<Lw*W>7mw%~CSHo75{Jo$8ozZNf)*!=S1MZ)6cHOVhAKELGn$qoX6K%lAF#ayLaqKh}-y>(5knk=9SpjQ3WZ*@;o1yJ|Ypw5)bg<TwHaUw=h6lHl8XL78X+VydksaYY3b?J-bx;$!9(lWiSzMAr<t<Qz?F6o-y^el>+sII8COkH6p3Nty()S(<vn2C}$nPzcUXV}XbOIMJ036p5>O+o`n$}a)+sLM!g;bpq?ba|Phn@Vo#X+oJL8nlE45>lBXOeXGgU7t{^p5>uPF3&`AHRf;53#HVis!lKTKK%)Wrlu57M@tVdDK&0#Ir5+PNqK_a9>d0Jl^##$s7nuH#1gub?jNDl&bjFARohr!Y&o#=_U>)$u}N!{vhCL$*OM?5PmEKdq0x}E!#XuwYu1HH_hu`SO4@eR9&1w5Wap9olrE>U61FBGcGexMl12OOB<5IZR+=+Y@MlX0zRz=WNohE~%1U&4C9S`SQ`}`#GBB#jfk{SwQ8a6l>?@Qc*VudxvoJdA*B0h^)p?nWra8%7*Wa3AT1l<N3hJKObPHQ*H#%$)>*|qf9^0ovX0o<)j!6#Y&Ydqv`SV()(d+#byQNTSklmL^4!g(WEn+glNxLrjv2U!aZJH`Wm|sjblP)YKd>}d%5HJ=ikYcvbDU(4Y=!KI|NJ2`7%=JPFbK8;iMPXa*;z<angp}$}Y8v_QXkL5lO{X~bSVwrsOhWmrP<2YjLfcZT5|?tv#lzQ_MFr9I+?6e`B4cksJ;tufF-A2AK4|2S)lo}~Vz}WzF8mDYR^1Hue1~0Iex`Z3qXI!T9~&AMRJQVEb(AB;Iur<WMfuVJHH>@s9ergBbU}KQ$wPip)sVuo>0sB3GFj3%;lnoxWv6Ku;{2GV!l^OkNrMu~RQPl}rqMwc)}RZgL&5sRf}wdDr;#YneCe~D((TEB*qJ8?lLcZR7z_rcBW4PE<_J3GiU}=2PY2oILVf@N(STwCM1`{$!9xWS3@#CBrXWY2OO-d>9taj5*OV!iMdxeESStMbwO{A7n92qY6%?`7=$6JB@qHWdk2L<Qlv+D4Lj@BK5yu}fy%bAaWo&>T(Lg6eaNU7N$q@ZEOhiP`NP;LYWCx!RH^N5*AiB@sl0l>)Bb^<HOxWni1QGa9Rlq(ENd3Voj`lGzArUbVktbBJK#JFD4YMAQDv&<#mG&pC5&xu@;@OuDr`~F<SD#*GeS0sy7E2nZPf6`hi|dToCAN1?8@*oa(@I)f%Ad5Yd`R8n^mjSyymD5r9y=K>FO)vzq&Lnwy~>K+tH=7)W!r0|rP$Uf?R*&hC#4o%{5~tiZm+HIN@yje*SfqvVU!m4+c^K@jZ((w_j;8Tu0OQx@w$!eQo{He+j*l`2`jAj>W{AzW{(?b6~P39Oi>Ym1Pt7@NzIf@nIJK~lPJ0B+<z-&3k>7&y;;Y9=*&Ist}{k&LX(D}n-S)p-fqK~nL^{8{DetMMU>H#3P#1<#sg87z46kkHaaoG`0;o=QuN?o;`sBcrL#(T-5pR=@BjkD0|pg*y?1(*w@x`9+y5#pZuynoh=1Cqw?3v`>$O)xynHwzsvEViDY$<asY;lAfYFBKzm0dSa&(OBqTwWT3t2Nw#(Y-wTV@0b{}c;uL3&Cbla|_K%o|sB)8yH6T6*55X%4%ab*+pwvvGc!CRZ>tEkn~Pvmzg6e6vtBd9n{oYn@bDS!dN~*rlr3R@pem$j#6dDy<mbh{rVI3HwrfEyIkUcg6=f?N@xMQ;*eRJm;-W=dJYdwD&g1uMTf1w$;uCO0T37V<{mhofggqdn=ZbVtJ{>bym*DGKDgy;u(W=INgy)Mq@*=NE_)o<7N>q>$31@tMcx$)&DRKE)Wo~sRCi7B7)(NPDUn*?uDMt84h4{I%tF!k$SyEL>ZasVtLQ<j5TX(a^S3^W@-A9XkpYwc1zy)K&G~2W?|G6YRb|Us-rFJJs;1S_Cyf~u~|E;kUhBqlQL1%p6mcd&K-wpLW(<wIkF&<la8V&;>mfVf}`72@8ZIfIk}Rls6u5*0|P?ARUBvAWQgOifbsOn#A0&cAcIX5QJ|vCv)x3>l=cYogu<dj3jT?7kw|h^p2-CwRXJM#<)zyKg#a|Bs`5w}X(Y~t%;2FtUhIR(pAFC*o3N|r^4OldsAM#(m8BX12mlH5Pyi?*kxxY;nK%uTDEJ=K1B=y)P-Mi|D9TbSW|U!IU;tnM002M$0AGwW@)Mcfs4|s-Oeo1e!e61s>)$hU6boQPiWUqheWH(5j%<mWu`dSIBnygxL&NzZGk7w1Xd968YmWhCb}1<6gsbk=C<l!gMvdvjS8*@MT9;;#Aj9;yvN1nta&s(Q+K(W0<!fH9<!Y9~p;<;b0Ci%n)CVInljv-y5qJS&^?H;_#~<IpUPsYge%GK#6j-abZRM_DDCo#tFNvmfP0WtT$i$KJtfy)|UXiIeOjplS4HAY_@HCw$tMo%{XrxQ5u6u<Bv4Dci=2U+_@|$|MYGR{>Xb}R_S(}unDp<xU;-)gM^;)4$LGf*lSE6^a3kU{Ng;7?d1?Jb7#zBLn1;2e{9`T5!;iCaX4KA)%b#o2HyPtzWwzXOH-Enm+TeA*zZ5-Sm&-~zzm9GW=chl(4Q)`HZpzze>&24|-Wozm8n$|#WM4eE`Xv3VTCcRJtDQ1CW(+*XKLE#yja!ZCCqPXda)YzKtzGQJcEJVrhjTy1|^H7ECjQ&J$FfF2J;^dD-PV#Fy7|^dyVn*La^En3>d=d@T=ZH_Hjv>C#I<ku!S{)MJ55_gSOE@ada5O{^>jtdAB7iQA<ZA|{31kVikpRlD#A`+f*m^vv+W0ipG>}-iNltfBW~?acEl=em;FRO25OKb|t2QP{5GL%=K^;W2a6e?HrLmNgBQ!nOaE0U9Z(l&4MQAO7aUoWg4@q^Rve*e|Xh?o?KyD{Gpu+lveD%P;S=%@oWzDcB4Ea!;i-QTlNFGP+fOMBFQ(TEu<@syhu#^?#<FTtfF*o>`24^FsH;@Kro|DuPO(|!uqOQbNl~B`PRZQPb1`R~>bNQQ9I_gIVr>CbNu7q4&(S^$tQfx?9e?#pWG1+=Yk|l=5>28CGpMrl{9jXT1U{EUCaw`aPq{=>^5N7Dz@#9AxWp?XlBesv4GGa!MQPK)<@Gu(z;CJmma3hU_ptzF|)LbSQBUg{a8>I}HHh}p-CYhyuW8i9%%g8(0{QrG_)!iouKW;MHQ4PcW7eAmFZ1qKpY13-a{u}K}fleWsK0WP6x)8|d{2(3?2z{(4No@Xi)OT&j;F_Jibf=<h-Fc#@_gMp06Fwd;T7=mFr6drCogZ?pj50AwXr^jrN=?0E{#+adhND$UtV6!@v*(H(pXZ6yg9+8tL>xoSMumfW5(h<>%}(zPZ<$83=Dp=Ca}gJ$`_{AIS0Zy0c4JBizgINCjS*AUjGGDiJ}WnJSrR#(_Rr3HN@?RVw(Q0u*OKaNO)sQG%Dz!m7RKyRvSTTNIAiBULY3nkiBe{DI*l`Ne{^%=2K~wrWUJ4%n)=M(@A-&AIy$DEJaPv4G(eA;rCDES&8g@X`c8RKj`oFR8un7>wICdKQeoIzDEI|Ri1p_dhlG^#RW8ZX5ak2fN2A#*VV?zgNFVk?t1AbDY*x!kgp+f?YxR0OcAqlPsE!TPfnZKU9U-AqaX~)+hB-+B0j%*uGJvT|vv*+FJWztUdSay53H4xI;_&T!V=K@Fcx*w*9WutdZ^x)orfsA1=#Nu}3*Lm${8EhCEqjM$hGNp>a;h_ztE;8R*nI>R587vTd+zWRk*1WQU5q}3C4s;~IhhA&UdwyRCQIY6B|%^Ccd@~fNfE&-hDySFEkh7kkSVo11%TpiU4!Z4r*;7tJFL<W9RF?I1Pkd{F;(zo8&8uoR3;9C?b-f)H7NCOFTdT8kir-%`rBkEl>F<$8Tg}&y#CDXqCSs@^D`lulpt_K`)S!rXXCL5xh71lcJEd5cz+v(Lek(=LW?_&IXNJZNl1Bq;?{(1O!is2oPovukV@;cZ{r>{HL{<lbiZ<(aI4JVXW@LlwlVRn!Szo50w)sy%{*3Ons(<SRNynD>rf*FJ-)8pV0P~UI11Z-4epI?I%!9%wRV(dU8+`NDukAnDz~7F9$!T9<mynj;+4-2i$9GPfu0zBNo_6KC_$FH@Tdov>56tO)7HDIudR$3&*9-0$-m3XF$xH@tP?OPI(-JVEa;RAAcj6O@z;WzMh62D4W0XGh9c=fCW85rOmz4yoX9UXWIz*rdnEba9>zY~-GDYI$>yZ0F#_c_w>vo0VbXDFkQGr8&v_A4EKZkW#;o}HAo7)2LY&G4sDKLKS03mA)Cyx%<Q~N2sJGCu%cqk1;&M#Ky?CI06(2P!1{8(kk-w~u+>++B=))N;wp_7FsD(9Dwzk$PQ+HEvnlC877yce=46qdNi;M^gn_Y;2y)(0_)XGCL6|?Xw?I~4QU<<5KSMH$b{gBEB8b0A|03UEg#9_49j+=Cq93c!651nJkb2%5m(N$txlAB^5&64s%T#c#QkX3W9fXX#fa)xh)uLMiZ$iO8E-r(~hxEBl?=~>#5gJXV83Nlj(WF<-9uxgk<|7vSENScJ6(|^xIc53;(k<#Q^QEt?}7m$v7T5-R`h}i)iw+@PRNrr9#0x*~9vytPsXtF>jMwir+1s<I{7OJfdXHJ#3y(frD<-5kicatgo@>`Rpq(6An8T<kXSD;>)P;*g#5uk9JJ^*Nk8kBhlig^inJQZdA)Uy}ai{dbn$7K<Fal3j_v8|Pmm~EWXhR+D}_!b|^$i~lq&$6M02pvC}r)_?A{HGcgnY<zd>qS8PHZ~5z4A_>Hovwg#tz;_yx>%tHi7IsQtc9aNC@(yMsi$A;o`GtQ+)xz-e*Sg*?EEm-#^e+Lbv))PZUT(0clP9dvOwu4mN{MPb~hM-tE%t#$?rShEQsip_r&#v>VT~vn*l%Tb?<B=QX`xbLwX^xm5@1k0}W~+3Ng2@gzh5qes3k}*m+K@<9AjjWG`4j#hg&132BJgZ$h@h8BEiYwfMSKt0$bcYu+Qvd{U}z=*{=F)VX~>q5rpwFLOry(q)!*4G|W6j?)jyTXJaonEQ(Bk3GjA9lSeqZL<Znc%AP@hAs;)k5^(ynRSQ+_6NN{49qSSug;?IxYDKbBu*I0{&eNJG_s>4G7r4uN%M_7r!rWaaU;U<GwZ1#oRX6K1_`k!cr}N_RC-8DZyaha#U>cbqp89~k38#}X-^qG5yDiB&^`3KmurqU7r<s61RRA(S~c@}TE~;@qeOm(aM%jUs~LZqN;0orIAFT(z|;9$2Y`$Qb16*>`)W!ptB~&gIeV)IffJL^CyzKpZuc1S1tBF$3P@H8m<LBku<o#|wTBX|l$Z%&Q9YH{S8##jW1>r{!EBqgoFatpGm)Fik(@<o(Ggnl6Z6LYUZ>772r#~d39P1bi&J}Sk=20U=R<;67?Ha_Qxo={r-`NSoZ<3rIUn*V@Zj?clyu^LhFKqI3s+NBT1;_`&l}Cn+PRq3`*{m@Dn~>VA&9ju%EBweCA*+g%s%X&x7F>bF3l|u3N(6X1Ryc{cP{11fkJK)WpG1`&`)pYPta$h9_GNEsFj2bg7#3e&@c1CDvoa}l&!5#@GAb^1SuwY+z0#sTSehWleHc0Wc@`K5TG#!;Ku>qT0;#K)7YvY9DWEf<ZaX9`)T_aTo7QXLnq~(-s_N%CmWO(7dKusFLzY=A2%*}N5<0QN3C4OV?HNIu5G&;lJU*x+sgqLY)yRPrz4yRqCTGD3QPNoIT~$(Yri`W$U~kg8Q|~yaJbEFKwG^a-dv-1H{S=%5QEJs@hVe4s}>5$+<JzchLDCozOleCUlXoMI&kr#Xy#>0B5T;<omi0W$X>tk?HDccN|Tug5lHf6+nV|@3Y9GbuWwPA$_jo_OKAQD;90bqx#J?9;8=iwvll~3jcbNfMsUj6jO`ZI$)3>zj`Dm{M6y#`IXT%URhei+W-x1BjeK3%$gWs;>50IVWj!#)Q~`FWU|HiFuPptq)%3iVHEkqnwlAlLpgu=v3Xy6JJDl(($f+2q6}0TE_;_<2seWc2ROS(A&t`)?_NjE=&IPuBrWBq^2A~U*(6ry+H7FJu`BELiq?@}x3uBV1T%D=z^>wD+ddIKKYqZ3;SZqD`)biM33L$^^Nn5%kt+1k5*!pAkv80wMN10r>pFzWIRL2|Z01=nCOe?G!6zZOcZ+?c6Y+>7sXbtS;rJv{GQ<Q$ZSUOLnJf%E2)0Im!T3_hfHeT0_Dc>WuV0vsC>g10)ns)Yn4A{7N$~-fwgx}?p3cOf2o08ocvu2Dq%56sgdEHGPx8VOS+C?o!Zx)I%Y_K6D5twT`09ua3?i-Zd0L&jDe_ch`-z=$QcNM3Jt7gSGG0$}di+oH41$6=9^Ii%#V_Ht2h(|HQAm3)$T}~B8jW}U3pR>qNBAedsH;MbkW-_Eksp?@UE+7wCxzME9TWtbwA}BNw7>>m~ZI98=KLc^UF#}TeH$m7ba@h|-*d<zv@`D~bB;eeSe+cZnp79^W2b6NY+yOhNoM-I<+tUlg&X&PeJk=m4JcxEE1@l^pjN%8d#lSh$G@z8KB>Ygy=Ph7OLu%|gp5j930_T1yhEs(($;_+E9P%xema)Sjj<b*wlg|@gaGE`oVHA`*JvTg#7B{L`hTYVai16*s40##n49S9kZC^n%3_2NRzg_@l4m|;`2aH=PI@v+p5dH2}W;YK7g`ATiZ;KYy#Gyi%P0$KlbOJ3Pt`&#<F4js%^lIh$N5z;HUYv8r5PMGDSw`ph`2ar|c8Hg{CWc=hLIm_Xe3*;a0n)@qKd;~SJg|fXcp6Z^BH9?Py#EU&3Jwqhn_$No-7_;>K<`P9w4nJM=0J=uMj5S^0)N#A>$<L?aI({!tWZ9XYSXw#pfRa6<f2zIM_Lu$g(Wt}De$v*2>p>D7INW=#q?zUrI}^oXVT7C?&q17^j7LI?&t4JTEcupOuet7w`6Zq#{(O+2H3A;iPeq)NBYs|e+EOY;78`1;`^$LzDP+9ITXvifLlQuxB1UsPSM=FdeB!4*EJa+o)r#`OO$4J<$*@=41a<uyylg*NV>6La#Ky0nc?er=y@U~j&upm5JK5PX!{nuq7#ePxJ0*wRT2MHi{-S!3R|Br!bc*;7@Bd7?Z4RCSPX1#n=c)Jc)&GR5<Kdk8rdi>U)(UM83MSDf~i=FalvwX<={rr%dy0cTGR>;d)7e4<mGIU6cnsF!AJ!iA%jzVH5{}(o>2mM238`^?n<Bm#P>S-%7GJ#a27ZLL?$8GPOiSnkL|s6R?|$aX3?zjpi3zhK)N`|42Y!pS`$_Ymj1~gYYAO&h{TqLj9U53y+nV9fvb<Fu8Yg*q1qUc(H<Z7f5RU4241?MzJ?7Oxds4v8nsm>*td{MaeO@E07$Ywh9v%oohy=qv-bhJnZ8nIg=98Ll+|;qBJIfCXu>d&E3;A?j()PS5g!KQD_x5^MuoE`)F`xDylb=MCh5o?JhhD9q=RF@9qcw5X;wN8lzed+Dzhb3ghd?avecWhO7dON+8SfiN$Hu+se|>^3wIQP_`38xN<E%>pxdU4-H=L_J2N6UM{o>3huc+c#SX(FjSc3)0N(MV1fI_aCd+XH0Mmb6vS{JM17vRWk*hLnZ~#*NWs3U&1rt$+yA?2b{}*SfpIXWft3l%?A}_V4_M0cS@n{n0!&=}m5i9?YF6=otJ9$qZEvfy`Z0fm4%bsw3c|@9VBMR-v;)zHUKB@S!f%K;&Mn5pm6ryGU5JsG%7g#VFbEJrDsQ{IZK)grDY0Zm>1-H+rF^cNS@g;3o`c-L=$K(SDJhg;ymQ~fziBw4B3z!<tYcvBs)$yK~pIWA$ae9Sr2K&@ggJ5R;q+n&4P^QSMyBDai%lruJpVmJkDAL+_R&eQpOJV_|P%n_YIwARpKJnh!iba7~&o&@nQkL@KPZkeh8(Pz9MWu>$Xo_}2V;=;ilh6%hf;qh4*r`F`fJ-E2fdi35+j7B8eRX9Yh<$HEJ2#%4t(UQI$EV--#`XdMR=W8C9_c9w@F0u63Soy$E$^K(_)4eDMePe!-?7T34igd+D2RGSwCQ4r2p=2!Tv+I=28xQc1UL*yFhhTN&96fY+8)O1bfa3Cj%rNA0}NM1OVB~3r)QSw>RFkt-e$T4GXyvNm_v^ex3I7AZ-(ld4bA58wMsz~EHu#7F*U~c>>W=AXLDmOQ=1;k!V9EfeKB^v+lY6%muf)_a)bIUB(Rf{`E~`J1d>vBV$XU01Yo1!%Th7-f8gJ<+sxa4*vz<84_vqpy{Y*V$VBGT)N@!j-C|)FSfKIRrly{Bnn>qJn7vv_K5YpyJ+&f>n}oNm@W@wSDF9PD<tuKxCqq}Ky%Hc2TRGc;6Cq)eTGo#?>B$wZ<W`yb-25`sefE&mINyT;Nm%Hf=)7f2d{qlF`Em?8hHMNyZ<YqRWuks0%L$rlp<-O1KrIb!5|5c}fop0EP`%tycHo?|6UBf@zQF`+Mt*FU*cA7nQaPAvEHGxtz5_E|QzagaizoI#Qi*M(7&|b*Zq*QiByEbkH?%G>YHi?H5rt;8C`!WJx^F}%5WpC2Bm#n+#VwA-EXkV{j=}9a<3t2Vit*fvZWjdymk{PLJfinl8?t5uf8!JGi}rh;M}1Lab$)Z1f%AFB7y-aA$b@TJZ|~a<7gMXcc8iWZQ#xgqCkHa!+n7(xXpW$qTS}1j$O*dRc2*h9k`zI+VkZbVVu&%eGZGa8F)^;LBL-skwJ{_Y<F~LU=E9sJ(R<Q&M^q0z)XwF%9JP2wiCCCi5vKYBrM(eN<h|!fo$uP!bX_uhBb+QPHA6$~6b1nTWBMNu(G#qWy7A?Dnk=Nf{N)||-k}w*LUl+JcpdP~hyDia)?82m3$Nb}4x||SG2i|BbFmEbUeFa4I@ild7|p8&fXnoNX=m_A=)PRWRyy&)n9|ht+b*av;Nx^QWFSiKrmK-Rc)be|gt{m1Gv%&$K@UxJp0YPedfCv1Q=K9llDIGNv`a;Yv}>YU08T*CVO=d#M%n~A|4R8$yaEFRk+$@odnL+{F8?;q;({Wcj${rDV^SWpFIP2pE{50zLk3M*lvhDE<8Y8BghEyz#pNp?3Bw%NynF!$nYYjcD-%8&E#^;Biv}BRUJmN-;t{RP!+B@iNHtiQ6Z3?PdnVEW4X{H%y`+MC47d$YXqG_%#lOR!qO@^prR^r9XB5WM*lka0-04)do1O|9rO7<9M*%wZ4G(P9(UcC{^ITg0IL~U^UAcJ|7v-UFnnIywMiU?G=5S0L!-KnG5gx6_-y(XkL(<;S6Mf}74eJkpG~x?n0U|LCx<(ri6d{@w8F57FMS|jE#fQ#o)6=B^t+)qhh|3T0=(g$QGUhS|3}=BN6v6R0x2deSPL@kAa?HVr%;`qm6CZvJ?$lxcf#jLK`htzTyxIqEtd+A04*mO}n-pH8XB@+zes1&i<|@_cfP7h-RM_1M^c%#wDZuZC?_U7#k&lZ<-+BF!jY29TAx`)hQj82L9@(TLT_~Vr!w@~McCRZ^`=$D;k^?*e=O|fboVs#`ct7cK`q~24w76{Vbd7#LYWivnFcdqdBl54&)hqNymU6REOuKZm=O;q9UvUqMpK@hhxwv-6?B@vJ+TgcbQW)Aypw9(iiJU42y<cMcHH5m+B{~Fmq%t-<u?39*ie|ZWY+N2%8T<*y72?}Ii`^Hoe*<~3`kU|6RjJnbeim#Md|?(q7oj~~e`)h@IfDCeh-ai35e?=~woA!N&_HwgOq3v?bH^}b7f=un)e%#FE2KyFM9Bo@2Rgt2YB95B*wD7A*xHsYnz!E+AsWqgQ1lZI(we5M?!On3Nzt-0qLZSYQZ@G_1T{rgSWV8V1?j!Vmx-N?C&7>l9(KuMV|s51rgI@-(Bo+|XXaQUdNq~<R_cR_B-A*E=TySL-C8s(q98#}#`GuoeCL?W0bu_7wjs+z<mkTqDP^BTn%axBHa)jLr8_8@rh1P;k4^J?G&kzMu@WARCuLr|hYY_5_(?mlag0)B-Jn~<L1^bHBJH?$=p#XK7J_iGk}ylhO+o=WuAa5Um4p!K_nLpTpU;bE*HG0L-{0sjLB3)>=qPsuH`x)M+k?2e%{4^-=dOonj}Il7110-7I+x9;(gPmPvjT7P7s1he5`4I6HZs!|OiFF^z4czAbvd1EsZXQjbn#;foMw(L)~;&KU4LL^=_$*C-(olfAC~yycLd4r?Mmh&3J=ryDeL)Iklh~=bpJv$zKv7e$*Z$dd+rr9`AV^x-2#U_E0Bv_s<giu==E5)1pMEUJRR_PLCyQg?t?E&s)IvhDc0PHaqCul5p`wpV_8J>TsoJ9gp98Hfu!wy(l*Su#{=?DS_!o)vg?^8-kbTs3OSW8>O#K8YY40PVd7LJwW(O^Z$ZLznXQ@8?}u_@v{N?qNUtDIcVnQ2X1$FIp8lZcJu#oZ3bT&-Jv*^9@Lq&2d`>AzEf66OKyX&7`R=lf_RzAUF6Ss?T_5Lmg9(gDcp)Nv#JvShF4HS1fwQ{pafBnv6Xk0(urRZULNdLZZ9LJn!Vg8cn_>=pxBpOg``d;`t*2mTVvUH^`y<zPSyhhpLZB3ja?mx;`T4d~&SPH5S}Mvw<Lfz0?ZZL2h+PB*Fyr_Tl)_uZ>P$e6^Wj8jXB771%4m-E3DxB>2|i%Gsv9SI1H*Zp`2x>Xi9fr#US!F^Kyq<h6pOYYNMA}kupdlP1PjJn^hz9~x0V#9sRH8AEVmVG!4@9jX=&a!#m7N|yctks*hK;kWS=h&Hx(GTU1UmgtHw(3wEybCvM}tc-XfLgehNo(BbJ&WB}Ir7_io^YR$BD}zr`I5_)a5TDFDpAFnD;<5$1zzIgwKbzD!yb$iX@_0a~G2Hl=#L)He`LH>uo~_x#msNFT&l`Y*}4rwNNV7!=CV#0k6BTQ+=%$@%Xwy(vVggU=1|Vo;~>0bnJR;}oo_g;|XhZVAOu0f6+$a1(!19MpQ&SDmWriuy#>VyD?R4irafcIE@ArAm9P<izf?k{v1#X?epf#8lM83~Jk?a`a+c>j>lH`ozm_I3zd+dD@b>l%v^)({xU0Qt;wIVcq+yfVo2~JKd^={{3?D2qShgFt>m?qN|n%jw3G#PUNQw8sfEZB<V;V(h``<U4(l_y_(CRAB0a(?^YKJ`H1eDWYfnGe3MC2)FfLWhq0FIQ`8NpSlI=mB{`ToMKF5I7D2|<IgbG>am%f${f;ig%Kr<!8k{5&#l76^&kldGbc$w&CLVq<c5Jcn9nH8DFIO1OP=Ix6MSB$ngu3GdLvl%s-#IGzV}JzyN_a}6ZlU&mt1Oq(2lx8*3~ce(#5|ZQEBV)Q!pCdjM;R@pz=$PkMGcL6n7Lgg^x%s@-YFLtWOKCTGKd+P9!bLF++=xMc$8Z+*R$e9&<Oy$=Lv>hvSsD)24$kBDe8Mg4YtR$T-AXY(sq<Lm%r*(F~<mGreb8Fr0}Uv+rKn|BUN5^k4ew3XT+k(XdH2pWy%O=mo%+>{&J`nHEYe&%v0NhW{>tTRxHDawPTCQG|Os%PuEQn@Mv8eW))KaiU+ZFEHPCzjIgPlO5*4C613_+P&~t|j3vMlx}fa)`8kE!KBH7BfgCRSb5SEqHrQVv=%wy)^0zO=IkiH-d1MmcdV-p~R{G!sp?!qV{g7-tW<5nPezKEGXM_o=v;kU?hYhM6SvEu5GaJ^sIWMM@N8j&a0%>ZrcObVZ58<JaX0gY?EzyC?Q<)`L2(=izs_-`;N=C^=#J34LPz9q)U<zO%D2(wrAyhpPc|4S;^rpln(_6>=PNM|gys+>F;j#a+N&*&$!-DwjO55bf0JZloY)@83l)qT)Fk|7F?QFS8`tl4$IBGV?{z_uNl1Ll^KyUvYF5*Qk$QV>EsOm5_A#3i_fph{5W(31j{bd8w3sSW42ppW|Ao&@*56!uRXYn%csoU#O;?p>P5|RJ&ns)!x*1J_0rmdKvdS-IL2o6@tF-hfa)CMFwc6V_^gqP(cT5QJ0ng)kP<$Apwy+;jb_*+Ss{I!(#28_c+d=s_FGsCVbs2_2h<754Gt@U_BZCI-Xk5$kwN}mUYbvKreLyvJC=Vp%}cvvzKT#<(uN80?6><d2=LHnqoOajrl2-kpMVf?1X`}5)LSBhweI{s$8;#HXcZ3ry0I6P}^w0g{3WN}n}C`1BON{=m#{i-d>7`}%GVjZeO;-b+KJ&Q0AOuf@&)FT`C{d`4tk^%YUUdA*I@(_YIYVXU^FWq+!jw=5&GbFKkP$7XLn&>tbTi~-Z*d1{IgJcJ}#uSoc0KWKrWsX<KA+SRatY68#r!$7l>aBVuO_L)CAv{lKh8lUVCOlIYm?~3k{Hh0lx5BN+nn$j9>szpgNiN05GIvgmyXeQNa6C>SeH^Y22qG;qf|5Ax1y+H=C{o8;<=2B|BTt5ayLm)@apYMbA6sNXenav^4FKZ)3V|Dot+8kigqdzGdKj5ImspL2*7vGDRSyy_a;K&Rh0s}2<8{0gYn|?;TgogDVZ+Yntr_noz_?vWaAvvX_~@DL)JBlSdaL7q!P5i6ub5JHW1<#ueCdfI8A;s7)At6qfZ`y-YiIYMnuI`kQ0Z=jLX(!`<;X<|_*hEy|0f)Is$yRbS{*~4h8x9O^-*5%y8n8Y1$9n<8>hxI=8+PrbWiD!fF6$wEt5cT&(g33^c;}PwX4>}6Ma?(0C{u#Yk;zwT~PMyot@hfFTH&JI%t+B**sR2Mmwxu9#QwDA&7k+SNJ}xtGnj-zd^~g>#B>;V#oq(*2SU7W{CSpt*T{I{`z=VV@(TCGrt`3VyrOKMXKu_mWn1?EM7vKKWgvZk};*Z!=<v@QvomyVv{|veU*wgmv&33;&E^!1g-3R+h?$~R3U-GL1oyZeu?v5Flt@<89bS`3UW0!L1gRC#DxZtp%MP{s~Cu)vF;X`Prvi<8aS3|4Dhpb?e}9~TVCT&M$Y_KSl;3$uHej+c<l+c$k9ib;WnX5H0eP=YB1OrCq?WsXY9JHH6-Jn+Fx#0)lO%9u9M4#D8^rVJqILsf+g)K`z2%~l@!8oY?CQu`H7lDYcA0Vva2X8=-bCe&KKj;dq|H{t-6ov-ffT7g5f-T6b^}D^!Kiqh<iG<l^X+8E>+9M5lgK-Ucs%ca&@EG#}U6mcWsi2h`)2f<`82#uHbD-2xr#IA87byxLqe$f{aH?%icTq@dQDm-y>nWn~yIHcIJu&;I(AbgTbiD6P><R=q;l(6(2My4;cD0u|YU3f~LJZQaAWNAUI^#y-#^x)Bzh}#atdK6wvif-Hq-xSr0H;M9+=%;QPH>erR?4T9Cq#-1wheBOoG*hPVw<qeGu+*DF4E#ELb`uhPs(4N1y)%VdoiPlrwZF)!8GJRq|LybI>glCJ9UAnTf%C4lxMan@WWw>nZ+{7gpFCGnK$T-=Ntiam7`p0H3NOe|D9f#3ync~I2KVy2*HCiOx&LeGh<hPO)NltlvG3fvaxW{=>|3kSV(=oxp?0@8=g^13LrR_VaRn!Am#(%+B*YHcLT7&!BhU!$ig#SHIhbatqPhu*lLIz*rX{C-924KdihHsT6QnQ0w-jL9ynT|CtLjVk9gPLp3UVE@tv^79#rg}NOX(<&7^#GC}HaNfL8%FSL-Oct3M95>4jUZj-Pp>p<i5E`{9%rLCBw8unE$6CZO*LCQ>q0bzc1u<&6IRg04Od(_$G_IK%>_#mn_`k$~npAug5e8E1HkGod{C#(SO<gP$GQewal?XDGbSacWaxTv3L|)mM|Eh->7M=YIDo>Fr!hok%l;4DdZ)1CK$W`*ia=rQx3n!7AV|s@Y%g6fYGmNl3Y0VX#am7QMvBM!89?=wDMtFa67Gq(IGHIbc6%MHn9kByQ3M>zfB?1h3nU$1;e>n4iY;lf@)fZzwk8fcg74Q%esyJdX`8Vyj`|}1Ntbv1A3b0u*X8{S?lXH2oCe}lx_>z)ZXgDS_hS^;Y02Zu$g-Z4<_7tsmkup*ZCzG$9sigmuNnXpA)#|=6feh!CkW3F1@9Me<KHGjGCdZwY0hf6~<cn_iqpHrrE0gDu2q=`^vhuK7R8*pP8kh5>hAFlJv5wd3B@&Fgal_}b0&x^d+!%_Srv<rp&S+lCf_i95VQCOMwqa;W7uejLv|BCwqdl2wce&Z7Kg$yb^evinT4Wg{(t7Hup0F2&y^2?)Ng6n)f3aff6DZBerE48A1%)g<((lIRDA=AK0kOYgM&k_n!!wo0qYPaB<3#XCVq_|3VniYZ|80a(9f=XW_P(7*&G4pbP_9?mnLvzODXMie>=hNKTt!D#HRC1lWX`qNgZ^^*UHW?eeL6_e2<_7hFbNflZLHrS^le^_ya^Lx6Y#Pd_`sfC#3zM<JMNt7;9fMw5IQ9GDjZKkbMs4dNu&4t#^xuqcGKxNC0}ro8fnLNfs$D!bpdK36^hh2s;aoQZj-Nk)0+TpNq+rJ68B-Rk;x#(`>=?v!ZUPG(Rb_l%XaY$1B-^?_y<l!&lYKgnrZ>Z@*l)S4)<0lJQRLbl)fFb2CGt)tq4C#l_>iDELi~a*&IW10hCAk)WX{Sdj~68YjKLNw=L97Y=NUn=O#T8_lmxi{f8mc-(-n=3IcHJpto%n6g&K+e?H3;6VDUYyPb(c%6j8g4#deu=Z+Q3TRpX+7!(eA?TQc>K10o>>;6k9u|z48&~ezzh)c$94m}!hd_?oyN5mF3)e^r^a-%+T3$i#}&`#B-HbRyhNEII&CT<cWnB!ha@!=>v=%+rtc}-zevP@;OA#pIv+gzj!>R`SAnDM24BaWlc?nE+1p@jw>al1^)g#WN7AnN;A<Pbcogz)owSF5yOhzsehz;6eEZ~^dknU<AfHcdsV%zJ?9E2hlQzV7F~|15KfCa8D~Rmb7URj%|>uc37=iJt-pkG6MPwYbDI2rEn;`_KShTkWN_<PF1&>g!_MKi8uE$hDnkZ_5wDv=p^^S|*|J86VQ89U2eqiOdshrBqzl4iGY7X$5wYDko5%G1jk}kf8n1p?5*e@m{WcH*I}p4zv0=%>;MX4DV<xV+H;nCD(a2F5!9Kil9hX?#|~Y^OC}Zf|K_Y7#WP3)?8D2+P1$2^$`%k56w&U2hyJK$Cu`}?O_}pc9y&Tw~07>heJYW-8Cfg>9adY65di=HDJlQxrAG^p$SfLl(ms|2-t_hH8xpx*<JJl{@uS?!}o~<DEH@cY*FQ=#Drn7{43A7K#*F^*nRqSzEtLT6QYK_Doy$1IWSgN@~t82Fce8mn-3C(_)Gqot{f^}H_ujXXoJZf<bi2Z>6%Z5h{E9#Q}rbx8ibd0gn-eD$K<%(&zQZmN*wnikKGJhX9gCiFCDg7{rF^1sF}0b2W7r;Q@*N@a1{3bt_RzJTMJCc-#{1Xt0eG-b~{FVBXYuS0jaJOx;jVg(y{ue$O)l-WhnrDpohVjN;CF!EclATf>~2_^XBdT^kTan93Kd}YJq%SaV23W2WA1qT&6&t%J&uwz*DK_umHP^_%hIn&9bxGR{$VG0ybS`$F+&F<`t4Rjf@A5%*ViOStrSF#=tXdF<O!dG)95K1c%t^e$<XC)~DX$fJlVwm*Qx<k;EQ|qNKPH0M8lVKK^YT4s>8zxRktwL#c4!;|ox)COb#_jpoNEA_1tCz#z1abLW}B8g<QO1sX-{T=MhWqRTML%}55MgnJbvQ2>l#WWX~r3yi{1d%Z|{iH0UrW)&{9n;Cq5H0)L*MhoS(!Cs$Tb2Z~t_}nzGlLqm8Uv@tQrAOaaEc16cni0tK#RrUMk)yuSSFQ2hcF~^U<w@zqV@j`H-s3{7&amwAvH?tyuy8B`zNA3i2t0fTx@HJ~wVktcOWIm}if$qSivfwlBeTy%d>SR9<}1CSjx%b(k1lT<YgaW;y>#fN7AFxYcpcxX9A9-nTcod*(vj{#)TgHC^_!Wk^_|?45*iwus>^p@5YNRX8^^-a6K)5%aqE_axu<w{5tP-!msT6OrihjpLBpkC+s7nI_Nl9jK7yYf9mPf3P>x|dzPL4t3!PUCguEv?pN<I1X-}z8(xboPTI<A?BQq<iaYz8OUPgJ}Z>t0?Z|;oHD8zD`KJ!4<OuTAY7Lc3Sx{n_pAaQ*KEqQYl!~;gCjYRZT=r+MGXtEK6{UY<%#$82Ft99Ry|Kc()e6ZH9&U$kwqQsD5jI}VmX7sbQCK5#;In*>ci6L4A;i1^v1j!=CoM$E9?pXNJCmLOmFW>qA3zvRG4ypC@Zt&MoYXv2h=Y=JKmT-8MRT5Q(6!QV;`gJ}Y=|kvGF0@hL_C5Y=)sUQ5V}X%(bTxS?8B;n%a$;?Il6lXeGaJExPLweFuLu{nNp$XJv6~emT;6UnBudOLD|S@MBDhdqvA)2ul4idOTxF82UXijk#Q$~Xd_-C*Xv-V9Bn)(Serm4Sd)qtN3{k}~qPU_%dYFSNkoryu$@C9+z(ba7&7u%!Ma)%{sk_oWzFRaMRCBs~5$859ZK|pEt%>+{w^WroZm+~-^*CAyKI2G_yf{AU=y{q48^N44LVMz8Tp?N=_5MS!tcGE(Dz~W{(9WwsnXgW_<}?&IDj=tU{E-Y;{Y0&fbMv9W6@}OwtkVQ~Dzz<Tk@fZOTC|HcS*Z((>d|cs_=xPmwQ+TmXbwLPP&Rye6H&S2Fb((iq}*KikTC}ZpBa`V;kZoh<T!oNbsunuM$Ig03a_K_hT;TmxEG?2xS?(GK_E=W;_d-1M0nfPpzs~{GDim0p@=K13CE&LQW=iWu0vyC7OD9epCZ_3Ln-6}WE98)>)v8?Ncocn0%>E0kn|DLy#b*bF+^*OG3pDnbJWvni_Z~N7W>nB&i;t-u^tSGkWwwA{w94KA_Gl{kKXvAox;qw7mF!+1QI)79B|^1LZc!~R1Ts?4!~K<)yyDXjmVEKBBxvq1sVj-9MRLo02EC(#7e|OwH4$b0dQbIKP)U5sPG(?%Sus!ID#vVJE6f5zfFr6)_sjK=FU<3#;##iGubpX?<~uK3KuOEDk^JR^eWF=%XH#TNe0CbKBT5x{@fZBc<Bh@RCKQ8dg(bvBh;Em;qZ9XjfV$+tQw36%L$GIkzr-D@}KwbCzZd$u^r{vcrExt%~>F>C_ZPmAj%ZlU&|+-QOdTTY&4k;A!u1q%5ZRsO<K-RIFiY`6C|{B?SxkqB3zdN6uBnaNPuu;atfSln~%<;S(1<dxVDNTQTBrr48N13Ab|oer83AkiPTVJH0My1)(jEcCTh9`@cKivMYo3kXK5+H32CYir`_HJ0R+s-fP4Zu3LeaxSQi!PJliNQnlKB)@LK*BTd~H@;Wjq1Wy$?Fg$)6CTU>AVjoFKxdK<`Cj-nSNo6|1jI12&hNsRGCxRKv-+IBgHY`bsa9E4AJGwNag!9xJFuQ`WD1xy+p@Ae+TLOg>lXlUuzJse&=3cB!bsG7D??t>OyNl>!*!ptv3E3}K|{X!u}43vSXiPo%i4RrGhh!44aQTW@`D}rDX9p!i<MZYiyAKdoinTv5iJ9-HZSaePPIJ>isL-*Ovhh>i-!lLR)E)Ji0*M>&vPM2{=_Yntu77bF6(-e+exNH|u6NdW+Fb*T8#;c3UHA{pT6QTyyFNyjAqvC)c&DQ&6*0IF_g!)j=(`f`D69o|R4<^}VsNJ1U6VLOx9e&3E68Qw$;lN4i+PI*u-}<`ATFE?Debm^rVzP_;<UOiTby_8v^ccRGM^M0nFI2t^7(q%L5mxJb#+-xPu7Im)=n?()$x0z2ml7yHD{2&gJDOKtN<%t$^)33a5rFcm%BwZx#nVYY$;uz|HK%>0@f0v`IRiVmiH<%N`qIVF68`Iozf}a<f$)In(rnz3t{<&W;jnY7^B78~a{N2Mjdwda<mevbY^I}*Z$2)rG>~ZnZml3@WeuGaXa2DC(I;HP>xxMOxFtISf}__J!i$ECx5Ke-Jd8|0`Prf>lSSJZvl$DHDzc+sUf59FFd&sL9R9u8kY_4SZiFFF*jB<$qT*Sqj2c}(LY-!V6YYX{lU51#NVCgGx|_KSC^K&5>EZT)(7>5I;eV>t?Wj54jvvP|#=jW~H*-g!D+HBFD;swd2%?mU1wbn{^!d@LY;A}=6<vbwKkamBM|=ASB_PUl*PD$r5vn^7J-nD5(Mhf32nN=j*Vb`Dt+~Nk&!Uc?0--4UG*~XoQj^>bZ)P!~1V~{g*_0r5m2oh<mRy)&B;S;uqEVH?x%sT==6-b}#C4Ps58GLb&rq=dJR)0(7mzcfxm1!|={1Utq37*fqM?k1=g)ll>$Zp!cb(T<>S~r&VZd4{)I9V2#`J9NA2u(cER=1~)czMhvw@EsL>f8&c)TY{6CM2%^>P9*Wfi{zcVYdlaq;d^|M=P$capg9|EfaBZVi~X`(ry4U=t_G;sl3~0R=XlXVKm?(|y?zf#vxK&Vuj<+nE-k{8yLPPDmKGEzbk4a1ptsWFc%<#>4bs3Kb!H>!M=@;vhKKvjz-y;}A-$z_|kDFfdmqn*E<M)R)b1T%$h%SaVTCwJm&rx4(=cPd^rBvdSF4j>l>W$6)CIuAsY3gZkbePW41d*%6E;V~;CPX56tXkS*Ln0F#@+!!YqCRQIO-r{T^^IVW)FeINQ2vT$Q&ZI-yGH2gNCv+{SU!GSQiklXyr?d(k&rtB@Gs9au>5^|$wWOR6o`=hhXF;l8x6ZuzoDa$=Bm}=G$Q=YTT{;D<AS14VpTm(L!hRQ%*dWv<1)lEKl_jKOmxD6OB|FkjEaClnWBEEdqbObqZ?`c%T@EKH$u7ylSY&TyaFQRMCRTZ^}rjhF14Wl$<e%@dJ;H-MvBD-Z&LuAF^xD_2tIl_WcMrJU64O*qLmjGZm6@j{qkp(2~51l-=0E_jjL_u_PH1v2PSQW-KM-eto(uUrPq@2UkwSBTqP*?6+!cxdHHo<5LL$|Q30h9+cr96e|5MEhLA~r3$fe5KY?M{el4wl{4XwOR;SPbtS45^(p`qc9B@+YSB>F8_UAD=k_ewd*6F3F?kbuSA~PdeGLNV%kjL0LUQPjTyJViP-Bj<JeB+586Z);n3%GzxK(#<pH=md42Ac`HPt12e?lRLA<IBgH8{N4yrT#r;F83PHNyA%I?RO#?ZK7MhfT9u)Z9H<ehV%`8P5Jq-CHBbSdq2$I}y@2j}syh#oPx<m#*u*gA5R2XB&b<A8`OoT6+90fxDzv?US2YV&+bEBp76NyunzeZP26#MvDUted(8-|}e6|1`*K`P}e!)p-jpXN*?1GuPsbn;6Zj*1=R#TFqP<g0d25Jin57BK1>7X<#|Kp)T{gAt4ci$Ng_ibqwb8V_=u6`V34rKU8#288UW4o6ReIy@T=%L42hnlQmvWAa2~YpnDet*aK&?v-Gq=6l!~y#hYx<-Z|x-CLcB?M>vD<W@eF{;7qYDYeYo7?;%8fo5kOs$`+!*HGeVkssB)^64ql@2_WCXS3#yUp>Sj0CJnhiy#bk+H<(CmTxRl;!81GU_}<b9zL_||Azh6U?(HuQhKVM8`ys3I3H$=3o;zwKU6pgc6{jXhvZ{KgJKtvMHC!^0W)!c1;%1t^@V8j0*^s1=gF+~1Oj|sS&Fr{o_cpa>fkh3fYEfwqO!29i(z_fAz8P9Wj-_`nBc$d+nc&DzxT9l?5WrtTH={2=3r-OK{X66_ZUS%S&ZtZpL`CLF^y!6zF7|;tvUFOi#1k%x`9zH*3`d+P9Qa2#<2U!oTC;N-2D{@?F3;vn4pwB_O=Vu24$IM=K!jN>9rLYiVf;<Ww4^5xG-j24;UvV+Wm?h1rRvE%e9tMSmS4)`iaqy>Hj4`tJnI45PE_dbKn-ahGSNvxMHLJfHgkwj8Uh7qv}7MQgk>uAXNOX=#Q8R-9{+jF!AMs8(oqZ%X{xQ)nk|e(DY>aERLdy@JTsau-{<@)CHtWECaP!GPpz<gO^Bft0o_CqWL|eKuv+><N;rdruL`UV8Bf7g9t;Lj?Af0O^8I(^|r3)WdV_~;X4t5{J_2ZY8*O#fRD#Y{&TsVZLDH2mB~OE!=E<IO6C-<ZrDt^f_Hv$nvQdQYcO4Bi#Z=c^!OJ>5?dVuoV9VoKq~%YDl8YE8xojSykqN}Kw{BJRoq(eaw0(=?pWsF{d}y;48IF*5P1HZIHY@Y5*2nWjTQLtn~j4<FO)Pg?Ca%-B>+Lp@LQ9RT9H>yFS~X)0q89z20@OZFT)WIDO}3SyTdAYldH=E(;8w`HWe!Ba8EO;XY#SHdzQbCAUI=;)z{Avn<)eqXCrlVW&-=q<K0{O)u|{C4!3v1DZHzo96J2<Py48@K6dyEc6N!|;WTC_g-Hc%RTy*DxR%`7jBkp~YW-A|pVjHSsA6R@zX@83!m45f8Zsrs2I$*diXuz&s(<Ev*1u9TbJ3JNA_~EswQ0}u<LKP%PieRDUCX%^%!&8hud79m!dY2ie@}nZ72y7qYAhpg%RM8=9rcHwceXzD#hz1Cwp1y0U4GEoh3rKHDer|Wia|2^;JipBpj6KwNJnIcB6sO6hb1!AmHCORIko!dh$oTpS==G_U^~dc%0Y{j(?wR|ogjUA62$1R2Tk}(BBk<xWi`>!`^fLa<9+rzCQfkx8wRu8O%|M%#yOO-t^Cj5AEQ%v#LfnQ#OQ1pVvR92U7<zBJ*7_Dr_{|_-lR5rL>AW3Im>w1;bW&cFt6HJ-#i<fM#SLe0?}Fr<aVMPBwzu_Ytp^_Q_Z4pNbR=cuyaxvAwG+ijLRlhE^Q)zmEtOkIr9MV2!EqbQ8K|m;0|nG7vg#Ocyp%Ip`-+L<J)W@X~TL<3Cf_)%YN=X7Ye=wMw+0moTF=nThV#5&RSOpOzlbtFsDgO*>HoW$5c+^Vk=bXYug9KL)}|ZREDy9;$2W)8IL&v=7&X$>QshPq1pEVR;Judlx$5ZCS21|$&f01Y$94Z`R|yPh0f8En~MsPhzz;+G9TnCPf(a_;&X3uvVh8ndr6pCq9QKmDSAY6S_5@X`wQSOs8w!2#K|z=*=nt#ED+QN%OPMhf&N~BROSWcy1Z+8ahEYEn*2t_7=mJS@NOmia7T`7@>d25=B^6$J$rsk*sCec!h{%TiqF0?Ndgm3=9$8;mhlAI^L$6bUf|B<4WHO6P)M<JQ;z@SqAo=kmc+m<@}~k8x+Rn8yquLAqBUNlcSb_yGJFYD+Hr`}Oeu@Q#uz(2W~*++XVKXR5J%@tG7yKf&G?p-X2{|+-kd|_j%X#PA(SgWe|w|h5dvd*O1z{8kd*NfFMnnHFY84zC;<tu@aap<pIz1G1dQ!-6@~q@v0b#?Xq7_l5FKE?+jE)~gATp!&*H%KA_Y+p#@S1G*>HYK4qHL{y4)6wvIocBKqQEZ&WyyM-j7*D;1PAXcXe86d-#9w*U_VJ1QOh?7i=KJ-%N_JDI7tIwr2ctO}b@z9pAz`WSc^a2t%O=2!RWzL!VHmq9j|2ed$n0(hyXC%$vGx+NVSdo(O8r{@1FuY#Dg4?q3@=*%h&%-M+3W3b`44$y_m|)2W`j=<&B*cO>*pG}&IHob|Z(U@MHV<F!Za0hYlT<r~D8aSqnI2;L~ZjtdNL^X)KMv)vR}a*(L~_*W855Y(hMl48V0Op8gy%^jg9x1q5;f`y+@U9k`zRWQ$95cv8M6hKDM3mfT=%f{-aF_enpJ!(SqWpCVq?m<S<K<cV#Wb)>r@WX&qM|=We2G2YfKuC99`Qty*qOWaNtpBuN`!obq0wiRxlk+Jz75%DJ!nXV=B#Z~%xXi?%6WS>S`bqoLe+nT3>incp4W&_+BFI}WAJ;*7>5LF$&1mydVbnZMFfFOVw6)JTMb?AQw$06!+KpPy+na%L&^09M1Aho=Fvf*5L>gDZ!W+WE007bX)2P*~0m(oo0+L@&648^PYWN)%!47-o(akGdNwIc`g1S5>ItwcD6NS^DzM1cQt}T8Jv6JqI;YbGry58>JYj=FnKKYP0M9xSc-OZVY#xCAa-g79&Xn|;-%R9fJbiGKrR7u9e#+fAhMbD8OF+qdZ9*U_v%HWbz(@Ssuk;Qc43_LiS{{zL=aj)9?M7j+QCHX@myOUppvIORqoZk`9pE|s$EWEC{{VT6!C$^X^hN~<SUFn0;NflJxV-CqnGDI4`DVkyYu-161^on36zO5n=M5F_i)f-^VC%Q<4QjpZ`d8;dq$kDC?^(C4fZ&*6)HU;>q%xX2xG`V)cvoC=a3tk6S6Rq^IB%48Ht@dFbu6hnDlab%jz$9Wy{*+L68P{AMe?R>e%4TS#ewot{(FT0mv;XDdU6PI<bgkXw99<uqR>rc(OKK=H%(=dDEa+?q&o3$ml6~VSDU$!9dK~5hYOnU{II_4h{zhi8Hd(cQl3r|0;3Nq~flK)lcGR0tZRhZp=71*)YgW4;v<Sv`0E^UpUdCk5SHPC#TLnv-ZII#sz$u%>oVl}YF<fsM9@`?o($ip)a3hc#KNkWYM^rbW4px5qo;KCJ{}o6rHp0~qsGWz8W6h?;qkv!To!IY}(M+Csp|3P|xnaRbWZ8dL5l{&j)O&=vJ&l+Ig|c;Mu^`ovZiJB?@}w+8jM(4-jfeLI=X)ke9ms*3R*)e4o16}DTPry%mY72}Lm*&+Ee+f}Jd%`bZ_#A+x(XeR1UM(V-zFN3fzv~Y2(s&<EeWr*s9mD$nhgKyMcbgXZj;q8M`BiAOgp;hpn_7;o-h(tZix$jSk`64(;B*3<P^kDRq?{oq$SWI|0H*Hw+UJ%4~tE@4NNB85da&eeFs?;2CU9|3UD4fjO(FqVs@p(FEpyjbHi_+Fw!~rGDA;#qswk!bfr}#A4(H+$K36oB${T_0(<m_g<(SuXJ5fJ*T@hIN;JtjPb_0>8Crrhs*0@7oW_Jknic1;u335DXL3DUvn0L+Y+l;0sTFhU%>-COcT_4iSFlFnXu1<n;HocGlq5MIDzB-5CHa^71C--&S661jm(_&4t~Ca%tox_mr&a>s;?zNvu<e_xF%ZB}QeYaEIXS;fx=VMpC-%kV*rV7)BNa}AUIP#)LQL$?M}<b|koaH9hm>S!3ydor8x&od%8K_R=YRF!a$ZrpW`;%#+QI8N#A)@!oS!1rL6BShb(7PjaC8jWN--jlt{FU;D0dkOgm}7nZK7#clO*pAw3B!kVBrMh&Gsc6rvP7JMo3TMuvA7)gVR|$i!E$uAPas>=O%GC?AlPS?tY*(4B{au9v;u71jEZ58opYLynA<ZE)qM24q$Gn+L?3Sahke>nzjft1(|dSbT$LbNvhB4@MZh*&(Lk;drcc=#4tdSp4WmEq|kCl{zu{R+QntzBh~h1A473O-y`qvvKpB%eirh_PN?ZhCv=rwh9wHQE`-y&F7)<R6tI3*7+OD+4#{dI3Dj}HQLbeL!p-OiEh$%SY^DdevUNYN=G&+@km_{WMiX(UG~pW?^BaIsSZZ%a#39IWWM%W?8ghoxjj2~el8V+05|9|dqmFftg0PQJqvp1x0AhZ^!~e%xk;yJ#ypp{<-TV+mx~|WfBQx`wn$_El0WjhEFP{E#QFJDRV2^;kXSe&EW@02NRJ5~_M(8|pHRMcVg1L82y@b6?N)lyjM*Deq)mgB{M53>LI5aOR1=x^d``3(N42}}x&yC+p0>dqgCR*OK1W*YwczDkmGd5;ClTOiAnq*`Xljt&?y4-H@ah(iJw}tH)u4b*aCV=<^bpDyLRNluGBBHCZfF4u&_DFDh^(?|XpvLeED<CxZ-(en~j*~|l`91~nZ3*@DRHhnXIwg3j<?rkhyhwIv-;{wFGDO1_0bj%r{siwOz=f>%5R3p_FIKi>AttXOncXvA=esZA*^HD|tyj{7rXKVGc1=&`0oGEln=PV>25i4!WQYgLCLL&Y(#8z(r}R{}CR%)2(apcPYsG_I?-cbxsWX|9AY@lAWd{2PI{+GaD~*w5W#E6{S%I><dBE}YyIqCxu?&YiWl{kLDS+*3Dw9u-eP7-H#Vn`;-#A}BKXAgBtI~<>Zm$5DTSV%;AxQP+7;IR@Vn1p{sqSr2KjuQfZOI?lx3iCTKTxq2A*W#RYPw}I5(bo8(koWB<<wt?f76{6zk^b#P(-D&PLpNFKR8@czEh9|^D(0d2k|Op7TlU+qn2R<@nEIXOsl*&1N8ph>;ZO?3^@RYYMUWXy4nl{0#Ha8#|7f#g7$-C3cfuNQmRQe7aO60IN5vF07qjFob?Zjh%wP-WXB}1f3@`>DlMi-=|1$WX>kC?$slRIuFypmo%fIjU%?YzhW9<3l12r%tY#?DVQN0c8|_S#v=6B$sVmK)5OTU^BX%Y<jBYCcaGoDA{nvK_bBe^k44Ck{5;<+{kIVl$icu7!5}wZ6>QP0@gUhEDGpuO#uRy9hg<1kOJ)j=46Nt{Py7<g!$4c-cs))X_nf3>3@NEzmWaE=JE^4M=K*NZDM|(3;%6fg-lwjlCZ*ii*rjr8mdMFnl829t3twa6K=Qe1Dy;XA{ssGA5in0qQa8(=+@e-YPmA#CV;K(E?PX*QvDi9xFihI+;A-AnAQ8Gu~<Ltz->m>hpXygmzv1Oe7I&%&lRlZK(a%*h1i(>L60HXEuu<8d`Z#<%zn7K!4y2b%D-}c=RL?Aw8_VAyk1|+U;yzVNNrs8!SX+$xbD4|%)k;5pk4OL?LZaj5W78AXh$_6N8?){YR2=6+|>hW{QMY9WOfP~5OQFyPq;a4m`t7cF2C@t3yT)u;w9wh&#KO{qk2z+0nri>i6j4ji)W<ZI`$vqa=A-2f73?CAk?$0_V8Z0>R`xWeA3oS_9cJEn10<0QwWRMtJrE@Isf*vr5Sjezq&N|1^v|rlL&Cx#?fAilAU0_D=Z0H-3I6(<&WesAI1klK9KVu5Bm|_~P7Udpq+diBW<Y89QR9>QXmzc!T!DlJcDz4t95SNE!PqhuSgll0f0Xz&fBTIr5IC8veFvp0M3%#JD#(i{l3%ldAX(zx9ZWoFpCJjbbCawRgZrYdBzjMYrRK}_K^F?QHn<jq7i_ooPI@N}W>99KGlct9ed{oE^KDHie*cFN`owzA+O46@SE>2B|cp(4Ucg>)-X2TNoWkT3v_G7BDF4+jPS4rVX+C+o^R{htJX(zPYq_%ZGz-FEBcf|3gk!r&M;U6FlW|f)JQsp!-fDtqtHh<~<lZBe24gwEZ0UDDEAH>Yh-VX<^=2|iUHKr!rJu74w8mGAW95A;$$~Qj7a0V@&D&t{;*nN07obnQ_zw{e0S5C?Y9#&MBD!_3?)UZJ)vN>IKanOd4IqBSW^`lVNR`W%<qrx<)1s=Wk)kZlMa4snk^Sm<&TF#*Bi=8651Y(+P*)w`NDn)4v^Wd21p(o|IcWYQjpI*dFW<h>WZDK-9F5~f1(;vrT_JD0v$Z&;GP0Ywa^9IKpZLIA?u@{X*>PlQs)n9-g4e()kQ!|5FA}1|!NSN3;7c>K{T!>rpp2wufoa0vk)B+#ijw1l2aI<x~`lF2G!ZN3Ji0Yxo0r2;9DALtdtiaTHqwrtzV6MTxIP>e2Z^QIMYIa~n>fkm!98U9^HoY1SN1bPnPEf59VBInMy~FO@9L-6_)ZGoZl~sITr-kP3<-VsN4W*aeh=Z3j;g~j^Bo)YN6a=I4ADz*lt|8)tXbm@yqB#Z&lYN&}2temRR~k)Nl;1tYN{=@yqB|!*tKgbUNQrH*P#(@RB$5Cl&aQqi<TzQA$k|pko@gayFn!9t$?2&f_UKi-J3FmBZy=SCj_h|wLg1lFK}4zrT~yHP*9HrGDf?@(?sn^uoT4848hJ>+KToNHFbAS+w+)2_tp5NzRnQLz0RaK-05r}^ozCc99puLj%TI8f{-mH{$CoSPl@m`1JFx@9v~Dw1Iyn5amA-q0pd^)U-{k~`NR64yWBQR!=@QU6EwfUm4p_Q_1O3=h!Cwsa>1}3C`847=9USV!(8tqG3Hud-;YJ4shmKsRMZWu$@yZDkCO}Mph;hP82?_|6a^5LU7+hohIKh?n85p98i3tfNDkhJ!UT(%pd!2f9>+TmBKYFadfdmo}5+GGhpn$lffKL1bj-vz=kQyVPfJ_Pz9VjG_pyHvy!~_#aNZ>Gm1Q9q)P%wc64iXR`F@lN+0bp=p0x3ZRH9qyxSkICAOjJne7=^*qn8<;H6p7@A2s|-&1pVGvhg=3-i1$s4#gd8ig=iy!h(gbv#v%=k*cux7HTCzZ%4N{z(s9WbMAH`oiw8A2g21X-SCZ#L!7eD2EFv7BMuQsF1RoP5-74|$Awk7Mg9|yLfgwhjh=*<ggh&Fi(Q&8{O%xjmARi-OtRpc-Q)1{Dp9wNRjt+Pw1C9y_Dq@Argaaxu8V8GoJ%w@^j(%rMfZ5`Zh)E7S5bmUaP6nUgPMBaLCQ|B7>*W$FhGM9cRsOv9J<192ztb75olm1nFejb$-M%|mTP1awuv5oe8s(jmTCk<kDc?#62l?(k=~IUZ6Y88(B1+)#zN8Ec7mEd3d}iF@R1MHErUGf%j8HOb3+o6xhZr7yPnbHLzE2astd6b!%ZcU1emNM&r(vTv+Vh`iWXB;{b{>xQH1mt7ku*>v=a5DPBLm^7sNNWTf3#m{ODA_akn5S~H_{V}n1pI$F?h7BOqQohSJd0nAG-7j+dE#UEoIk;M)Y=!Q51<fWNpT-`*Y`5SJyE;{OG=aw2bz9bhyb(I?A({OwB3X^qZTKho)k5S}d0MUh=-<WEa>HL0XjFMzUBe5XNMyd^cm%r6%banZRO^6`AA5g~%ybM_8l+qH$nV^wA!@Btvpk>1Pv$>fqS;eDq7Ame=WE5rr>i`oe!G+q|G%Tf(+j9QzpAz8)h=%$y3wg>JD}EEV>&P%BX?81gNWq&$m;#+)K#7pgscj(1_f5g~XGfj7JEV;@!b1jIDV1RD+I$y203^^p<;H!Q+|R38;E7b;*V$Pv<^=WZ%rp!{7P*5%^^0l2QdJUrUNf)<r2H0X>QH(}<8aYpFaj5AKO6QwBrW$ZiN?ue^fklK3*DH$e#T7paoqYvt#bWsE%@|YU3B~CHN?#3_=MZ=}jQ6bXa-?O83BnF(DC;357o{x<P+P=qA@=2s0w#TZJJ(^50yxISiGKFH8DN>YSt}gtGy{J?d`@L<@08?TZAQ%ouWHOOBO~WkgeMEvvPX`hsB!NmOB!)#9kij8kpdmy7GB6`kgC+=s{~O;~o*_zPU5-UNS-(SziU~OiYJ;0XA?-chDo6vhm6aomY!{!>CJ@u!Tixvp2~G=YVhZM)Q>lcVuIQ`-zkC71!sQs(Pxo^Ydm2cal078K5#{%Q!Q~{3UFO;4RzoQy#In6jjuHU!%^K5lRpxvO)@1*;Hsw*w_F8ym=)!B^+To2H*%56TL2ix;Wu+G0f<Wal{7%k1g!@{594DD>FS8rG)|5w9zzA9O{i6%)M`9#&1QZ461Ublh8niXXw0^>tP0Ue4_p4Ci;#P4+S4@tn_{CdFA=zp@);C9}XLZqF?93$t2kps?yh6h+e=b`gNAzP8OUGMUJN@WsUAW8ID#iO?;DLY$>6s2<&usnnsxiYfPn!coYlY$<k2NAw!pFoEZ((Rk%uATF0D(#B7rX$Z>auxDv2XP}d8BX?jEFe@?fwZFd1jM$`GCKbBrcIOgMhvIqcU5~^C=;JtX*jv#;WLTCx$s19efr-2O|Slr};$d6DpJ~M|naQF?phRN>($N(Wjbb=`11Pm8Qz}>vL|Ky=Mz#eu}?#V_NP)xAYi_N7nxvvSB?Hry>YczA%=l6A?s<QMEI*ouVM;BO7j2N5hfY@((m`37%GH$@U+iY3edaCS=ZjfIu$h!{YFicRIIA;j(;C&x&1Gg`9?L8?5j`qtFZ90&QGdX;u9WYEDN4aJWe1rraAfvcdb>$x%$L&h0%(2G)3|$-lv7=Wjgp2!u>({N=vl$3c*E?BX6m=6l+VrD~X`G=i?k2LR;z$n)N{PAU7N$yeJj8?1!B2fwbLJRrKb7z5(x2U?14kF>Pv4z2ioAn4&#W*Eo`1^WhSXB{%bfRDc@;F}Ykbx1HJVx%TZl%Q3&Z<mlt;O!v+2I-CQcZojfR{&GndWEc*MCoJ%a+SlFOJ}iU&FT}L8^=k4heSFOtEUc*uj3$5RBfbT?aj!h#mS2XTm_{84_t{tuJH(iRzRGC>y*Gr<iTqH!L#x0?351bMaTu*{fI81;=-bDb{Sg<!-hs^%FNibT39A#ULVRHeNeLLIY9ReDtJ%FW`U+jtcYW}<p@4E^w@#>x5UM9mY@MqkpESiD~e*20g*7p|I513SGPQCpd>y5>1q(LE*+jZ^!_k)1YE4=Wn{8Tu(;07I`>kIb9R+4&8!14B_`{r(D|0u2F<L*Ksb0n<nd)u^0wC4=4BmGA*Q^7BS4!I#QyNK<!ww2NX9l0p!$Nwch6F8??@D4$%>l)s$O|8OQ7Ndgu>1TPFM^h+p+%WDS+&s0<Q<MM2^VS1Ylo_fb0<_MV$j8YkcSx^Kpt#6fF~}Br>qF7<(CXl=x+RpsK`l^OfJ-RAm}u^x+die4V_?;lvSY?CAQ9-GHk~m9iQ)u=FcHqU83h;1C+M0de*~$mN3l(FSC9jEThVMf+&q3R!nm2F`PA)K*7tzoA_%a%T-X&f~Vb$>>%2d=qbwP8_{sqQRyA6hj~kgs~pOgdZnbhIO_Saf6tO1E9Q%n)r)70*}eG>Q0rlyWOio$TJ-moUXDmNplZxjxlSypnhXG?iYi|xL0M0vmZE}W!~nkUD`-Ef=(`Qm+I!#B)o^NT&*-t63TMW5h2Dm%Z_^W=p(A??$N_!WlEn>(-^o~zRn6e$0VDO6jc&=saqv>JVSLWnj@MuW$m3@9(m6B8aV?@Vl3L%Rs6iENk+9f1)*H-E*km89b<oE<|zVWW+6T3?LTK6uW1$N`i)(WqbE12qubEr%f}Mms>a8Hn=r<QnO4BbQ4>nTQ=C0Ve$45%_B<E~?Ovr|&IhJTo1w>zx55+Hz^983?NPn5#$c<4e(@NAd>cOlcJmIg7xPA{B>0W>8k7I6wd1q^)GRw6$lc(P5QTOD{v?IIMj2r#I*!nvmHX)k7(>rLhNotcl3zVlo~^<f^cPmoHV1sKK76ARy`?iRAO%Px97ul{PMn+6{?1~uzY&E+a%-Tx<YZFQDx5b%A#xb%fG@dKia=|DtZk;CmqA$;Ko<Z@HrSNVD%tn|DDatIUMnZeW_kAjaE&^OSt?`Yvho=<iC;EAaO95hG(=pu%&NS!XGG0v(`9lgFCx`bDT4r!mG~N-o3w-j5@0k4KhW<N*`qF8FkKFWK@OaNgbUM|>9J^Z6m2SU&0b}#LwAzU6<v}<x-}Zle^U`sK8eJF1DczO1|w1^`Jy>*)2>2FS?u6(%rKo{=Zh&ZXUro$XC;z??R-s;8k1<}00rFa+X5OD5_?mubHjS<+N-h|Boz0QowvBc1dDW-q_nLcwRT6}1^PPaE7X-q4uJtAYkI*f%_8ZruCuuoN0+m-)JzltztkD_!TC9*w1mTHX%NH&V2GW|M_Y|A;PG3)Z>HvZcg;$cOu#R(@k20Qu^uUBxnm`qL7OQbr27^LGu7Y>el6)I_@);8Cg8a^6U(x_VvXyH%)+zV6XDD{%_nY33A1C<t=JH#^QG=)e5)W<S*02?iFpA0ZXf_$_A)z<XcQDC(8p<ugFQnZ+HXDt2G`8jsqpLg_bE!8$7Cr_?WTk7ig%qY&kL)>7D3vJO(+rmxc;YOu91izJeB#-PL&(lsSs5Nl`I+uR%wHT@xY>amPw(U9K&<PLgw}9I>Rm!nqFuP(c_l}1MSBF4jiKlZB>uUJPf<8IlWUXT&-9@;I<=|h!>{?{aHKeSm%ho`xdUj!i1243O*lSpo#*+z|ETaBJ$n`pwbzJj|Z*^P>wvBM%2MGiAy$ae(c3s9|mI1wl<?fuGYH%U0WAh`QF%vlKR6H>s+zPMs>$owu$DV6*hdcQ~bswBmzjDgtfesP>SI9Qq5S!R+xFR)M$pS6A85kB76QKl#gABc|mn7X?n&>NaynN%Z$%$==bIa&B97rJrWsP;v}mJ=J4U04Xw1gWOqg@{MNl(IJ^NmbKLX9e@^m%LP=eKphmzQ=2@&7nWq^Dq6%}Xp|Y*=E1DfRf)iYPI)SE)IkY_XGdYNGvi~}RgPEmHAbT?!yQoN35(X>0fqzPb?I8AUS3ry)ROBmE?hsIfTqhHWypr!N@KerLZMT$n?3SVq;$_A(IZ$V>MW9sqG5G{xgo{hmg@5EnL=pKwl~e--m7G3VUEqE%N8HOP9rT+)t&G6L?4p<aw*7_UrrTPG1VI`w9IUloVsqe%D*yM#7r|daYo;uP*m}ukH%~;Ksm5mB5*W*=7#N~(J&5ul?m};TAjFWV#Lbpx5-&ZL$5(dL1`8zYA+bdZ7TR@WO+e{-AMK(-;uEI)TQ{!m4Xi-2%iCwB|LNRq5}bHv5%ieU3EiMDx5G_C(eQFfk&Q?yaW=_vm(=FiM_3DPj=UPeZ@23o2!cYKE%P}vu~TWBNoD4QgFM72of4HmK*X4Y+5GSw8WpE5o|705BEtw*3r_&y%6K(PI~GmqqQoV_x;#K&3J7JT1VUEKI#SVzfdP7?dA!!3rjDZ#u7m`K=$2SOa-!E%9cDmeODn~rg<T>^=y@-;le_zpV-<fz4&*y3p*6}|0^xlQPXLqXzx_+<hzH4SEgVrs8Zr__ZhdNfz19NsTH|Hv(r>PsyI$dO*GSnu85-88liOL?GTejPCgKe!LCx^skaWg<(D=w*vE<l~mWOn?i7ojCatQ-acoZ+Ff}HOpQNk0>sZQ~>ukv(q6%}J9Az;{XEt;zVu+RkH3ZCAd60k=cmGLL6UlYN49@9_`BEy><Fgn`y_C3x|&UqlL^X*`B?&jd?AMsNTL?b1bP*au#IQj;@BMvZ(Eph;DO%2Z2xP1CiKxvTu&2M=`;^ou4T_qmg*Gkp7jxl?hs9YWREwGT{h?+SO_)G>*t$za@bOtN_5$ZG0RU=03rcI6LQ$KbVL_e~(D)S@+TN&@dD3S`e0{wSxWexESx1q7(ZnR``R6MG)Jt*m8{`e9j{}<zYKM@qTh4k~<HCdg~NjKx`!=;VTs#Id<xa1(X53)P|%~;9Acpl4<g#h#R@;t7Z5>?bsJPy8gMKPHh&Eg1+EBq5|wb7uBg9n}s2sz>BjQc_pgFa$ECB0d8RXK5Vy}Yf$zUONN2TrExQmB#sqB{Oz-xU%4hHiF)3nw7G(GrL~89c6yC;v&hAq@{Innvu}?cg4dnqC?G&I#d?F>we-W@3S~EN$O|(pze+-l;~rGRBD{MSoq8cf~=kXzs(73aB*0YM?w;*+3}`aG+2|aU$P9p&m(senLK)Vpiwh8;5TDrqn{L{R>m?CnWZEKS|Ex@(>yP70a7g^(0ORV==1`7d!llte8t9Kr?AsVt@jPkr3v~SzRSEGtmR#=g|fXR?wU-)fZ(;gPf9UMSMBe%B^z#Xb;mXD}jL#?f>B#V7`Kx6EdEu`VkKXq3FCfF4k9NA`x|g_Kxg1Y@hj=O5-jjIXhPsjEQ($^xYS~hVjukIU^zMt0-x6Ea10_M2smFjTr#JZ5#K!18!@@QOCH>Ovv41h{C(nJSX}#UI+nT00&+kb<uoU1q&U|LzYskORTtC|5(~SCwgek1P?)2{k;}DgPnQb4@KuKbe_qlV;PZQql^6~ehl|U))1;G0~!@&{IfEODqBy|c#w$$z{+bn!&CRE)$Lju(~m8cwA;44Hy8z4K#8aTxYSvFN7v#PE5c%{%6H|>m-E^!##9>2+Ji7*;}{(^DbPC$mH!`L8dp!PIAzW=!gOv3BEUPxzn~t;HD;A%kXcEI8o)RPXl0cFl9SHE(-(!`6UA;DgEQjb`F5u>Ff|zWSx~wc=rED$Lba3&i?)b;H2B8_7wPy!Jk}hULsC~a@%|+*$ru$gdc*AVP90X&(dnapv4y1M60o$SkZ0{F^IKK(6tl1FqZf7luwb26*tKPctYe3ZBTBXK`dB2RzHmr&I#986VR=~HqAhU0NJxGL3v=y=B8(4*Fud@?u5%qH>n}C{<<_Lb;<&+553$n2v-M1U^r}DTVSh<XE7ZhTdHKMka5K~^ctR6`^=;%?`pC87JLZ1I)V5y@u71vTO5e+AIQD+gq>NFF9H=CPl9k)l%mN<v`J*nvF!(BvzlA+nD5*wYWz;HTPD!P2=CQ1;!oK#@VbtF;_%dpjN&eK!%Q{2Kp}jkagdzQdgd5WeQlFWdOu^8nkf#|VXv)Kkp)6Uu2Z16pF_g7W+@l$Dv|0~_z5$9wjrZ61rIYSHV@Lt>GXRuNZ{%n)N@ZOl(aJ87DhtVUD^{rdrOum6DC)e6`3EuuvVb+T-u3R)Tr5_xXFd0`NBq=z%vrUu3q_q46g3q9A5S4<fIFhkg8_$V*dr*I&eHz;U>~%^)SaiKaEvuUrO%JJ(t{)X&)p?g_!abMbUoJLr+i%84lmgpqy21Y=r+94w7YVWMDGRuIPMkzdQtSm^sH!MbFJ1?I^M-ViV`10nhltcTN&*)uJ^C{QOvgft~={v#RZ0AKd7o`o=ilPZ>91?q@rl`yY3LQscmhtM0w@0Sh82Etv$f+RCFdWxd27+NmFVCf^80nWz(Ijb>Y}As4(_ho0q-GIl;m97IBLi6S&Gh7Ur>+98XO}y>dM70iWjC2<&k?x+{X@Vs+@tXwst}-J1>|RW@f8d--eJZ49#6m6e6TKX068ht6|D9%NuxH0Oozq%Q+h`Im;={+Lq{?`G2CP?Ro@Akn7NCVX2Irn^6?n9#=R_}c^P!lqEmAr8g!Q4dWM=s;+7XVeZZaTdo{hF&Zt5HgL9)E&BJyh(<`SqJ^YMM+Rf(CLST6o>W9QgB-^RZ*&ASr&)fv8&8<qGVVa7Bh&V%wK{O6bzA~E_ih3RS-;R5|{NJDauI*l*M@n*%EQwE!Y~R71-sv{Bx%SGLU>VN6aAguCq0%06t4M3gwz0gH!@-uC%w^ocQ5^`lEl@4k^YpMM#)_>{KjYkH)7jSr5N1I*6ZUibX0M(*t?y*Y8%PFrMYb6ZLd{MdxWT?*ntYf$nc6v7ltEQIWFhpk(wo#76wakz~;Gsx|A;uqs1iy>JH+&M6NjKlVzuqZc^LcWll%^DL=jDVVTUey@&^ds2WRgWBV1B~=}EblhoHrkT0dhx>vHW&xuhtvI?lfk^bf9}p`B)TXi$czsd5nIoE=ee~zDcME;*gT&Er>5gykdby4vz`qe&33D;QHKfVm647;?+2tD^@bRX{>4Ffxy|*!T>?Kn(XH9es1!sbTO;SxAF;L>Sy7>;nL!dD5p<Fo5x2mD=*%gpM4z_wpU%ivWSGn7DaBEp}M59;AUg{B-(ZUC%6*hEoBc5S%){;2NZcX#>5sxs`nouc{2xF{}Ra8=>np>8oNJZ=r@da3_1@4>Y!t>>avtD~*@3spkvVIhx8dmlLzV0><>sm}~PHT^(B)^25J#-9;%BQf-O@=(uD<9o{&ufJ<LFWZ(E1s^9Iz)<7K~_Y$Tr<wBjL2QixeE<%GQ*?`^KZSOplI9y!C1fUQ^V^FEzBsWw+uVV4YAtbF2r?(n6^tlg<mDP>1S~hA~oe(7vW>KY`b^n$G&G{68z}u1in>=H--;G-rmyM2~tkL72i>q11yA*+s<Q6#Q0*%IHKnTshsAfBU{;8VC&vIOLjcP1zUjcdwxAg)m%@co#qW;whzv*1}jGBJmO@hg0s<@ntG$7TSZu@31RZBKMWOQ$>>}|O_AUev!qJh36!nx7D3Jn6d*Lf;+BPzCJT8&w<5#SdsuM`i{0T<3q%@I5R-16thJrmqedpDP3Yojs$jcav+70R?J8mn#d9L55fCjwFWsF-L1da|onbQwzIff|+$y%bugbD@0kNJmbd-8$D@Q`>u;oc@B^G-G<eUiCQ(cEnv<S)yS*)=(-;J3m7Ql1+DlVb5^N|izDg+r+y8G9`-GAe>8|?fTh`8aG`G_c-%itCe>bqIHGU#dXqrtM+X%fBOrzAjIi^kylo^6bNWpr%@lyMIU@ZT5x#n50V6eMOrqB~wG>2}M9VXUOev{%ng+NXl6$1~GmCQyRq?qYjsl2x3?$6)Fzdas5t-&l9hqfmEnb@kr9yW|y)@or*lEW{4-&9NVhi_1(#1u18HLT4bq!w}JG*W2a*T5ppF*46QR^84l34uP2ri4!ezv5;x)$dv|>C%v@ECBAmo_)D*Z?wOd1CUw74<zO#<WWE<E7%{;NWzx7Tx>3s>3|5tQii5Cd>B{5P0!M@dro0ueWCcBT?S00vFFJ}^tnC^LG2<Cior=b;tHYo`rmD`JNIgLzuAE7+8d}U3e!m_&9TNJqgf%0C725OpM%;3spsB${dO%sSDkn|KMvDO_(b>;va95Hkn$J6>7-hut9s%=my2gGWJT1-2dG-;BB&mI|QM2*QMa&$_m15FQ9*n&hlfFN7!Pw>U7v3>pYiUNVAzjd+U=v(wAS$e4_VNtX_Q;|HIL)!yif4g_G<a^(^?^4wunsf)4{8BZ0#KsyEP#`<!ey>tVEItIbqrL$iBtP5Ao*>MzAKka1#<HPn7+%F+a1r5)s6DcS&8JtgfqTN1yw#b>a{AS>$zXy(Ce+xKV{ut)gjCqmkp98vO^*!|1?>#!(bJEF-$7B4(u>*_0opx28N$9$%l`XiQt_k0Shr3%Que^*$kcBr_EF?S2*X2Yst|HICDz5aHb0o(R}qRtSq2cw@4AyRe+gXXo&2iD9etR-Q^5wAEN=V^wn(J3}Du#Z6ge_VOO>^;zUK^2<cPmZEdMqCdSOK`1g;XaT=I*3&)pIqaqcJZKl)Yj^)a@H(Bk$5^+ktML`QIXNbz(p&`l(iRzVyK;8ZJjD7x=J^VZiO9TurKAkHRLF6qB+^xu6a{Wn)(8ArD&~Fu4Bf-2OiA`a*y=4JL)|ogskaqe%*@>VTskhN3tR#F2sE+QqnRDEIV?wTqXtY<j8Ks-rqy>vw@-T6x-&KKQVlihZ9RTt2^~Z=hp~!b-^?BAtY>2DOa&CP;*eJ~w-yd`zfwl4^9MThumo8G}y}3K|j6-;X%J|#3*tXE|<@9O@%+aF|i*mna_cWtF?kW{4b8(7`U@^r7)v5<m?!SF9J{#{YYgK?JJ<w<}JM3YvhG%;FWoWDR=qh$=3E}5{NRNXD3OE^jH-I*ZFnBW!KY~`R7*VsG@?*aboX&h!;O`kc)>ZDc8HS+@TLW%fE`p!RFv1WewBE8Q?tkci&KC@P1ekpb2~<RUo{;`Y?z-g>VigRKF5<kNNkpOjVYjDHg&Bz-S+1bwo?kAbI{M~%Bxk8J5_~WPMBQ`A%6{x0t0$@}Gmu<`zHHPbUphhPFMlIkT-*$>KFk=BHwg$6_i?`IN&)utQ+s@VNjvjh-~RcEYTb*UnGeF&?18qg_^R@tKZsLPL|~sS+bj@CD!lzz(ei#15~_|aj|<izJ&QZD1#FpE1~@(b7JDpqW%-5d``G!bQzxg<8aO#iHpzd9UBijzfGt`V;_<5)aWpUybe_ji7_k_%8}DvO!jy`{wg5*rf%?e^fHd~^=Hej&Lzw{<9^f4TT888XrXF#Y6(EUu5|V&;W72BkxQB^}l%=`0KGa2*X6Lhr%em<6^gZHtXgs<~U_iWH-QvRuYg}B-N%~e6z0Z3Dco=x_0X7pLP#!|+I9NtQvh#4O(zhN3ubgL{#v2PZu}BEdrrv6_q?MqM&>NNY`DL--Z}AKV1Y@%Y;I6Tx*=OnL<>P}&2SAIcbPDhwY6at*FIX;kc%ocGV1piw5J@OME)vVqvw9zU4Q@Qlf0?~1%j*JIJ@g1Tqy%@zR(&-C5UM41!!{_f+@#frZwyW<x-|?Wa(G`A&JAan3=51Yi)zL>#sa2uL!i*IbJyW?$-)-=XbCWaA^>Qv7x73WN8Eu#07$7f9ywx!0IclhE>|x6<0#Qx#5%&hLc_B~r5P0gPR<&3vd~b2CaP30%z^+b_P_2+t$R5&h2~PY`!vEd5&8#4Xa8djII1Lmz()9xGT!!;D-VE^&hV+2BMg^T6hM}9s>nR@6f{)$emOS-QdX3oJd9A8aU!ahh9eP-2?Em|!^tQYE`cLzS9c!87SeJDX3JO(7UI-5(wYrH(9qV)0Vq%+2nuMo#Pf!jLio<dc7cYE16#D(!*FbSWNE%md-SaYpX2W57E+gDL3O$by2qQUS$i1|rSXT64s#SD!IgWQ>^X}x882g;{~JN~D-&IeG$y+YpO-~hs{;<m3&Fq8Evq+2j<6#TKTF*YO|jaFQQ27mG>HJVI;SSkmT3dP#W0W+qUIdT!dj10C1>#>+7yzM2y4{?WlnH~*M%OV0;~YG0EYl0s$p0RHZ(*|Z6d^CXoAIpk;<pJXQyKiwtnsLYPbBVbxdL2TtqR&e@&OU*QUyvw=r9V4VogWJae%A-U0&Un!51Vi5nv1`c=Z<lyw~;RDwX6;>l_@z*xv)Y~aEo#tNgLO=P3?L4AxODSnVFD^uXYG}LG`vRDHZ3)MP0*2RT|1*>QwY%h_z2tFUy1Hs7R_;ezvv+E&>oC|YZR}@_#t#o3Hba4;P4wIex+kdC-)ntPyNbJE<X)3K%Bo-}J;ly_8o9n~I7E2O4h+rk_Amd=Ms;aP9BC6SiD%WLIA_!WnC_r6G7HvzH(hg7nrP5U)<tHORC1zX{2qfwgMa2vi2mp~h)`!Ii+Qbpjrlhe#2_Z7ULZSi7C`J$EA(cn~0EC!jfqX_ptWZ6CQ-O<ip|RS8g+d#sqm5!|99C)^jun6b;DE_sGOTjQU|5xLz?dp+B2!hPQJQ2fz4<xEo6bG>R@)hb?*7&_FSoCA-P^3K%Kr_0+3`MS<#pT5&f8zQPk+k`_vuUC@BU_QcmMc3RkyPfdN!K+I2q96)=qZbhK?}j_VT+V%#^uLsGe7TGIN;R`+J8Z&+fh5h3~oZcQ$+(-OQ*d46bVm(|-rk>C~_t=f6U2$xr_^?b-a@ALp`r`8*wbU6-GaGZngT=Bt?o)~VTflA450F86ze$<F;;IyWc$=2qC=>8o(L-&2Rq&rTh_bLa1wxz*F(VYYkj*!{bI4Ow+HA%qaBKL|gyA-m`Mg!$k5s`@k+YC3G}F;Dkj*vxOUfg6v<dDhdu;lP)#`PKDsI^J=e3;~7Stn<o}%eK%OGeHm_8WV`aF_ADLjRL0n$rRg?ua<;DB1TyJ2unB<q-DnoRBuNql2C$J^xN*+TEgpd_-HdN3HGt5CBe3q8X{==*$ID$>59eYTl8Y^mr@Qe*X$pOgJzQ{dO{S|C1zNf8nka|OjBxFQ6Csg2we79FkSL+9m;s*ry+1?QGBACN#GTvC5I_2HCHFAw*eFyOsJ{9Ju7XmxTyhz=9!Fane3@Wpp4)U8m(!vbq&ZSmB`{CRHfy!#Dl~{CR_u^bPsR3f4efl|22s?eWS?BB{tM}#{N*xOUuFD$FCy5ug(teL-YAM{6%qqYB%79suAw#N`@<1C384(gYQxAjv2^zzuSu>v-ll@NnIs&Q}HG3S*7oTuSI)>z9{gNK7OHeGAMOx7%u=M<IF?rNuF|K&%?D{JI)KP4rl<RQQS|S`=_v|_|Nd*D|;+P^VMnc40;c^-JEMmW^d>@C(7`aZe~B@o<c#wJS_WAU4xFiO%;LB?hUs*r9gG*E&&e>asr7?$Wuv9^p9&wN{T62Gq(G(xmyaZ3m@3u!8a9m5Chx9eertC%{?|M@)4Cm6c}nU=^4Z=KvO|wv{$qwmN|5gQ@sDpDM=R(3q-t=ml4`na$uo*%93e%?aK&HKf9Rl81|TTe9y1>GF74N2lu;G_U{}t1tJl(X+oxRa_tLl{c(TC9z?(MA_pg(l4C|rV611PT8t73?~*t~YtIKsOz@QSuk-0K&x${%fg2PD2m+0VpI5+)Al&IW5R4b1b46F3Go>-HPe<S!y}(z%;6v#Xmcq!Fa9Wib5VH6l<I>D*s-|UKs>%w*{+7dRq8xcE*kMQ;+<Oj+(u5cBl~TQMm`HeKcjZdmZYUK^iR9ckeIwq}X(xTj<o=_(HSm+30HJ9^OTJWAi&u1miMJqKSU{H3`Ec3%NMHncZz!N-LYDd{fOk?dHh-eCdk=X@FdQr?FpzA{6V9xLE-Xr?l)kbc!CYP{2>-BLMhSv%yGcsf{Ol@Fw(N$Y&sAsw8_~;HA%{PrxwO!inm9#(thUrE&<Mb>8CtoR8KLi~ig=07s=hP;N=f>4p(Os?DP6%b_VNmvPz+@xTRiQCscU8uau;D;1Fp$`$6n=s-0nY)IYSI#w8NQc1|!{Hb7OesSdX<rH4mRQ;#j*YHIz5J<zj$p4>u7H_Nb{W)d5sV&;wneWRjpE*YZ!3fdnf~qQcoQ4mKyO)e%R8Cj`(a8%jtZ@^4IJR*pzes^KRFT}M9qgsRO1nk&sOJM^-LUygD~#^7L%)sJYrNYQKwH5!PVGv+RLcMXn26=Z23Pf7YPC^Vkex#VrqTKF<77bm@&-YL0~BD8fye5kz&^Opqe00MxRLG2V;RA@yX%)LfeWxz}chN&epR9-#&(8{8T99E=xD$Etvq>v`qVrp6NZjG{xxo6`sZM^_1%zj2u4c*ALY?|{LO)lC*Y5p!b0kDBxC%r#u@*}H?8kdgQB*Lz>A}<1I#qH4nv2w=>4f!eOkY;rFHW0;L{0ARm#UcsDu)3gYS#@z$R}F<sE(kXB2$GPNOXGsp@H9|SB1Y9~W6cy7CW1Td_rnS+W6wb)g9S$=U+k3OVHcWi1Y>1o)0l8=;AMG8Ao7p$2Iz#m=JC9AyZL77kS(_12co0iMh+0A`iDtXqE?;rHo$tJ8>cUYW1A>77VIVj2V7yqHIV;=FO!ycig)u!)!JoP2oy^I)?WqiqoCq~^NE;SV3=A<Xr*-c!;dG2o<LNwxknHFQ}Q+!(?CtYKSp(kk)F-+7ArgbDP{wmZM%rT8BmA7W($C0gm|YY313K3i)d$I4Q?s)4Ph^Eq`Uwq&ghJ0F1<~f_|gHg0PwnM!K{1^G8YjY8{j2-H$e9W5)2@-xdxPrPXjWWEmek67m68|(+3#|8%E~68o8<p5V$g9#g%R1s8bSp$qUyHHqb3R&pY3pxLiQH)nVgYpnhpnvnL+>>n|!ZAiXi+(u>OXblbIf0k|0Ap}N32yW>I8k@h*XD1tW5?fIpnGBN(STPOwRc;Ard0an#@TQ7uYv$I9go{$wGM{CjB0qU(S&429%{sh$b3{3WK-59<y48~3}b*h9kvEjU=hHTdAQ$Ak7l<@<1))fXZVXUJ~Ax#!a*%wVWSdefv;1?x8Vhc5~n$N$?cM?IKz)Bb^VyoamVx+<$c+Y*9syjWyaTt@&MO7xHCtUg^X8b2JkguTeQ}Mn$<QK>QxIfm>qljNM^OB0@DmtU_AV?8RiRzB%6~QIcF^x?T?0SgBB8bTr(uw|i95vf%&LW1v(O$;!9>eoc-<EBew2q6$u;cOnf=Q(()GmU@)B1gmfo<C8thkw~NEI#3=HgVnJ}!=O^8nr%xFu67sMk!O?r$!Ee3z^5OhwYCh09LcNa#YRJ_Z~u(uW$Ip<dPJQKOJQ--D0XVj0{h;k-SBX;Y6ILIfLO#B6A$^=ASBQibO>Od<pTDV?XK{tiV_NC{O!qLX7{ic;Ic6p>=S>}~krhZ05{u?qyy8dYS^R4ps)wKUnnCA&=lS8EWO<__t0PP^jhccaZ;GObfufKgg*c1aucFv+xsU{%S(nxD^eZ{M8ir0THEP;)m%I-^&U4n^G`#zh%N)b?JV@JAOAjgLjK5Y1Jqlu%?;#o0o+Rj5FD>zZihrC)loKkGB3ld5NXQtFyT1Q~Su>R|*CrLvCh)CQ>L#2=q#Zm}khR7uAjC~C$sVx@vNz>BnX&E-OLRgjn+j!aRE8GHL(%Pb5PiN`3)Lw8E%LGkpKc<sdkk2ZU=Pg^t;AsRqD5jH|EY*i6Z3YkfqG<WL?fY-q)nh4flg2m=?Shw^{q-mc<<RAR($q5IaOCE_luQjZVehR@H;9Xi!e34-!194G0Zl5_%g-3Mm@rI0k7D3_iP);TGz-^D9SCSzN(~OMPxnYDkG5{W?I&#+08;Ri{AX)2AxL(shV8Eku`lXbn0V7tjXG_ZpEpn8rGEBXc5XZXO*%5N>=V6Q%9n9_V)-7S*3geGu-r1+H0lBAFAvFcnpd|WRP)$dj*cbDrceP8^vPUbH0JB1pOGbm|m=Mg>qI)80YH96Kr1&9RcW}iT3zc?X7W@?xG%Cz2Qea0u-<#I=3L@Sm1aMcei<7hu1SmDS462LbGS;^`!~O2ciy9C{M!7dEa3|oXL@{F+nt5O*C(|yo1SB9M)FLd1z4l!^fO1425BsHdojL-vwCjQgt)RHWRz8$;At0#TudFt4mK$fd8JdofL`lF15MJ6?7=_NRfZU>Q8O04+1kwtOdHkN0o2r16xP@xPj6uaBuA;9SH}vT&KF#^zL3uzS+TghAA&48mV?T60o$M+Ur<*TfH3uA47BF*(CTs{1cny{d(a23%a@mzA!jHt~b3Thyx;Gs;h1WT17d2A`7q8SG;D1_847o^~K2ry}wqEP`9)XWEK>Z;VUu|<@@Wpm_;?%Bb(6nC^7{Yol;X`x`Vc%2Yoc5X$Fv0Ow>@{#SnS8LV9Iw6!hV3B{^RBkz1ix(KB4Gv25Sq;rsJwQZr4n(j52L<-Q>8Lb^evSFQy}pk;X78nm4u%>3Uof5OQ}K$9GK6h;K=*VT+5BNhEDXAkiq#VxmIkbm!2J<pv_L0eSIs42DxBRG1DSMk{FIu!8}OKIIpWCmL#w?$+ACaapgC1&pL~N%H^+QN3(!5*hXedr9JSq$3*?Bcy8irdU1hfsdLmpn9ELyH|D}QOxA}g=bbwwZqyjJx8`#*i_jeCfTDqcV!j6va|WBt-@(q?3zov+f;?uy_o6X_v6=`w_Y}K`&UQfRqhyUG*u5h9pBSL=Pgt<c-fFF(PYC~NvAi0mQ}&sHFCz>xSJ>GmxS$rS%Y&>03)OUBM3(I&9vIik7p>7*3PoFX96UMg^YCy5siA<0SMtFG0ABOFT5Zv@1mA!og#aSgMG0_%SgkNmP*d^xZ@p|Jlc(2+9<>;+6>M<ub+Q&oTyb9_vMX6#k{^r{UM&z@3e>)5sQ)!JsU2|^LLhr1+Q{zfWR(*!Ar+$_`&jyI3h<i!(vM~_!e?Kd(bh!3|D2Oja_=Iz__`GvKM_*$XOIKvS2l$d)kj3BDOV9O`#p92R_4?Gk=e#SF>vIlOfYG)KvV-X(WxT7z8UROkg6OObW!-7JR4Op-4w*PtKCh3XYY(F!%*O?3SOR<<+7Wtzp_2AYe-q??=H0!v3&N7wVh{bva3T)gy|ELA&UJ{3EjrMd$8!_P;kDqk%@2Qq65ta=sVK?9@h^PIaZ_|6k$~<oVzamT_wK9g<U-nss^+mM81SO+V7<)mbyjqhglAeou8LjT7c5aee74U9+8s9MgfIAIYAF<wTya>@K}|=(xxd9N#h1{NDS2YI8BMo)aYcP72PJX{{d?pMUjBn{(bgI(hA5<-6zYlP51!!;UO@_JKS&AKO3B!t5Cs<84pu`UH*1WS<JZ3na&U@?+`CM{{sd7v?mvF&4$IT$fgxEtwKC!Yke(1ZGC>q@uO`6)<PVT$x$GH>C(>r?_KVERMS7Q=tDQyvN|6D_R!vOZ<dD(wyXG!@)-Dc;x2v|ip&uL|4OQub{O}x{UzTGH=ZNz!6CbZnPxJ=T30+s=C<RzGsQ`oQRWN39VG_<g|*DWBxt{JVlm$+|7y-=WS^{DG2o4wqC8@29WR2219w1<QZ-3B&B^=f32E5=(eZmhT-i)xc}qX+#Pws2j&~p-70AZ~xzw!16tWfX<)p>9F+?Di1CGcOSUE;zO{5TF-SL7=%qAz&2txDEq#i>P$4fFNldN(8YH1h@7oe%q0RX>#)v}u1U_(loWJ*aAnW|zFy8yrdw*VyjRGyK>P^PA^;!;e>`jiwunfQSt#4~Y8e76GEJasuc*N$=)Gt<KwoS;m|Scgpq5;iU}svr8R@LPUMvC3%j39UNwV-8&se$}|hotQx((vXLS(I&Gvv|8rv#LknjG>b#%BSTc13erR>I`1R;;k|l8ViAd^b0=}K!gNMROet1lC=%2L#eDFnOZu0nf+QH#vPZ<Yl-L%ft?8G~c)ILMCGF{rofCgl2S8oAc?28V0kI}+o+1wlWwg+d@rI&CJ9c0%%Ds1CPcqEm(5V|eY8CrJIT6`uC{@H65mz_mXuSb-1Smk@s~MOHZ~`OfIBLj*!qo4x_px&`N|kRZ5gC7^3|8{55E<Uwc!YH-x{w|{FocR!RO83vp*a_Rov3Kx+bg3=E^`u@{T+!O{6ULRn21_sbPhko5>v$&t}ZXHHtXX{B0+LmE3A*>fTihUO3FKiNYE6td`5^koH<`5B%K0Hxa?U-RVj;q4XS>En`_kn*a)@iG!lu0*#2BXw8fdDIXbS05Yd-6SRi#5l_=3KJgMVE`xhaPcsl7`ty!IF4Ng6-8HOmhSBOY|KSvo8XGOYeYAvE<<;9$PBpM^Ls6XY5NVuDk()CRzX=OdRetM9l@BqDx(pTS`yf#ZCGv=?4nlPQ6OG=d?<CIXiv&|Wb_p4HTwXRZAEV80+{*b$m@aNVvS)N8bexgdXd1+*v@*iWelvR|ME(?)*CTso*aWF;G*c6L*=4@Jih07t=g~C$&SM-pkZHZi)N-9IM+AA=OPGca2nH#mS;^rxpQEMNUTpstFNQf*<6>$;8h`*xW6D7G~CabF)PdlY`7G*9WQ6#4vi5}s(D_GCUQXA`XMh(|{#*-FX`tt;<Wfm_|%SUQ^>YXT?nWd4*T(?Ls1bJ#7MxA0(>tr=rC&PNqiB0QfxR#a8#dNI(gZ+Mz)BdnlUv1QtqnHW}mHdV2C>n*|sKbV{=`{zVWeGq~BnpNIMP2g<>H)(6bDCfh2T2CP7|$7H6cG^-kw8YINkJjQ7~~IC0*vTnp29rovagMy(dr7U3A<n34ymky0qf*8+%*1g0Eh+vvMxxKT%IW*XV^dY63*Moq1{VG0F0F<gDL}UsNkI8GhUD~&X-*{oC&QVE=qj?t4%FBSWFib&eMR=ne8FGtpn5&b~G_~o1d|HSw>2YqF9rxzgU|Czh=HDuE-ZrM(gahhLOIM*-t+U^w8F&gF6V!;U!4(iRn&R1A7Q>YWvj56L_7t_A0>T<>U+wx`<(F5~*_>s^xp2Bk2~{$GS^)_M~3fxNQP<4tU_TT$`7sO<$sn_vVFo*vp7Gz_be2AeMmLJALcrVdaIg{e$Ml76!xNyyTf58EI%moO@;C0sCvZ^Y}~M5S}hw+~_s43hpgJS=T1Lo+P+nkN+Y{F`%~EkpIaR9^s<B1O-?PdM`xQ6Z2*>W^_Vjt88Ll2kq!xP8fX8fXjOvzXf;*zVFJZBoi?H3puynUCm)y<=J!FC;-4rR;jpTgw{E#nq%hB)z?tpPRb<&sw|7cWbIZ-J?UW=r7XD>{{xd{86+bMael%RL;dV-n|B3tCzs9OHs#}>;LRh>--&HCMvUjurwt*dC;Kc}^@=%_DjEONE9^1vEM0$OPMjXWtvXMvB+O#_5GJi&<iJ$5Dv#L>52rvBg7;jhr><JI6j+ZgZNhEs4V+aC%r-)HK0G{}nR`QPSq4{D=i77yGe2hlo&r?lb{QZ7(ZZ0BIpeM-nOJ{{DHdnZaQXS7R(_+irjF|B=Hk&k22jRkjw;bOdkf?9F1Ikf`EoOhp-jxo^_ebay0txfd}Lp&X7(EItpBN!04&xB^C*dKborf`Chnle0~GK`lKKAx%4s?Tf051&=5?b3GDH8Lt}#vAR!sKmMIV^hDvh^i=C_ejoo%js8Jh>0?;e76Tpv@!$^+^sF!%i9n_ZAuIbM&{^MH_nFfSJNmW%ShHZPT~!$%0CQP{)u?1peK-{RT9D5y<k3sRRC74#Y3?|7Te-|yL|*kB;TbGqzE4i-7LloH@Gbu#0zE;TLTjzNZnOsA&AG^K-W0&rzNX=Tjr*O#=IIq+cQp4?vH^-hZk^>7y|r*`}lhENC8Oo|Z%Y;HYampMoMvT5qWdA(C{zmEPbdSXo2HlCfjTfyUE%=-6zfQiN_H5zBoPhjQ~QjNo0#Wsuy#UTQmBivTm{|4r$o?dB|5mS=byibU0hjx19EABfuANB_)vjZODAM?n%T$5!ASgw<bD&M$G@l~#Aq4nRTMFV2*AlfD_M}!**b)H)u%`!qF&axLp1ZFL)%U>(3-<#>DQ!5E;+tj9M6505DW}u>v)moCYnf&>D#ZmW`L+6)~BKf#To6$(;O)_>k3uY+`7gzRSSC@q6s%qfUywqhP1D%%>J*{ww7^^8T^a0T39mcUHR@e8-Zl-Xs@KGvgZrY$9m$<3Lf%X5oXf299c0sm`fBotq>=G>73C)9+X3)B9jl~z}7SfEJcC-8{4&;`;hwcD;9XO#FG8MiXn`+Z4UOVS)0iAbgFiYQ477cMlURI|?cb(>EbF^}%9Jbdaq5Etnu&fI0BM(Q%Uop?RvgFoCD@>%b?nTRs%@vN~bI@=b)Trl@%?wq6INM6M3^aqLwQ?IzhIk0I7M%E;Zj{s_K^O?zJ0qUQ7bHyugM4B2DY8is&CC8nVN_k0EDj}bE(oghQ66n0F#~7=&cDp2Ho8y=-4DRnSr>=;rZ|=6Ok=x-jlsiZ?zyFzk}hn1fJx|bNBD_F`*ZT%Ue&|3a=}8{rK)xRoh*Z*#Irrbd`zyVK#K(J5W^{K5N_j^JeRNeWw>D;SXs|AT=^cm0Sw>&!(hVHd1}%hwI_imS1NRWr{e~^`Hk}3D5fE8wUIN=hesfh70zT#++ixk$aa#<Cqq-MiE>cp-+mH=Ty!4#YZLE-8>s$@OdlX6Xj<WxGLTWa<obiOm!0sBYqk+&k=XgRJw{WM@{=@%_D-pr{dC&X5t4!lUZkNuThHrz)1B?z@?PX<iV5jecW=NS^X2H}u(m}zAf+mwn2%y$>Ig}68?(ejm(^y_Us|yaI~J~YHsYWE25Poiq@|^O&o~jBx#o$Ci&zbZD>JrW8j1!`*)Q?DkQM`X^7XkcBag@^@LP<evDpnDKJw2y&4h{ngz{x6iyL&sj$Qk4FV&r~fY~@CxXSTp77Q|EZtHkZ3nimPa=fn41?<&M-Zz>ZD$4GFAO{F2{N)gI2m?fNwR3+`p)aWc485?;ww|b;`M4xda_bprYIw31?kidAi56Tt*YFx(bLmk4{^d1L@IOJSu)-6fN|?cJdi9W1QK5jKgraPP%N%#Wi9y_KOP(mc?qa8nOc6i!jJ3g12uE)Z80yB}-UCtqo0XcyApZv3t>n8#2N?5v+e(sl(~JZFIUy~kh(zD9F1_lcy7&o&>%AA}*MRo_bBcjLRu5GLjih@QGiL-G|BvusnV-OLq@;tsC$&&4oNGEwfEJR3XkV<S?RI2hePYJmGT;(%etXT9@-@LO&YO>z{n>*ekWAQ-jIjE^{x)U%<dFop8fs4FuylI?nWO+zcSDllNt5ROYMR{#vVP8anhe>Fr_Gf2>Ha%dAcptnZuU7i{9_rsl=}?8PWqBi=9W-(9;-D#ug({y`Fq&pjrVJ}c*mKd{3B|!?R6{)r)%U49s~Q>1eE+i<~Zl6zz;zC7Fd6T0V^_X>X=^P<p={*Wx>1|Ws&{bblCP+{9(HGJWMTw=0~_yLXlm^M-lHg+O@^kHaWrK=Q|Wx+x<x_{d9N1hF0RIUjT!S-q*)36gl`;1Tv{UrB$H8MW_l?_hYtKK0_^NZ0oZ;Jo+T2HTyM8dgDZX{z<XSB7YZBnzdClg}wf(2Iw4zGIYgP^T2?NK+vc|d~Dh-PC-8W(|DC*P#rGL6-S-_Y!>gJ=o47yGU5+v1q6(H;YPnJk&RhSsNC47jqiicxt;|t!JGrc!U7-_%Bn~Fs%1H3{>Th9Y&<ES`{qO7F=6z}Y5@Q*TERp~e$foXqq2^GZ=!zZ@X~0<xGXTQ+yB2!?sw`&JWSxdsv(m$aN0nah4zF129iOby%8JbB5&v^!89PTjE1!Injv+}F4$z!4?ZZ3T3G{CpGf~MIGAsTh97M=A$f4A8p9LD2PQlMWdvxUfE0q(!JL-6&3B13o#DIx{xG8lE?kbk&Z0O($!qWsNa9<|gxUah4jz)EqJ9GlxNK4s%zYsww=RSvtGpUVTP9(Fw$SMan;M4B!_-GYf&98;;~VLu?q>oxaFs>C4%#6&xEMo9MS#A#w-FQo$mZV}vH<2srYu<NBrp*3pBiHg#TTTZSai_;V|Qt=*;QRgVd8JS0p`$Cf+#Pw8p|}Ydm}^3*+8=sL6&Gt*E(r!_63z4MIu7+hks^d7fv~3GqIFAAmsmV+vPi}NhYu>5{m}{O$r4tydAXm-@(BL>`@^bH8Y7;p*Lg{{f7poK^o_kL8=+Zqx!F{KjHhyVhhknyp@yE$(f%-qDb=efH_4e=@q)|5#DR5W<G`(W{7D0pPv?@*Xq>?r$45@eRrhllrsK_^crA29o_Pl@|ymE&efppTQ@~_mcsQ{>21zh(4z3l>;{8S8+)@}Pjvv}aSn1Fi-eGqH$ce0gw5`!hL3Si!u&DoFMTD*su1x7f)(kcYTL_6%S3ne4?Ld$s+>R)7;w9BYH%B>Dq?+hB?F{PDan+$a0URtA`t-)0T}_(H&z{yh~R%&m{T;{@hEN)jiETsii;g9I-oM)iBltuTcqw!DQ8}XrbZH~9i$NT@pVK|8X8u`g%UF%M12KSQHi*tk$xk2b^I$HCA+6IiA*Tsd!<ezD`G<vX_r|)W_TE`MBNhcxL;^f$h1=PonAF$h#dx*M6WLNWTkS9dUtUUvE+rua(Q$(z5JhWH-0}HF~zV_Q5V@sMaNBfNt_wakcmpY-$SCg%eGc?l0(LNtEk#LA)TKjQXfENVs%*ZlS~Uu&vy>_6y@Gjotfw#n?q&%pO~zpc-XE+x{zplI!HFNq!eOvF=q{hVsl({XSK;lU-Q>F)0%vw?6f4Cw`$fZ@)xz9WD_9~F)2>zz9MJTFAJ{cV~?-&gg8?-4~P-#36Wv_tBxMw1_-%KEKL#$yHa<;M><65x`ueTmj`lqR#C5AtomxJOHE`YFX?ovxNJpn7W7Q?dAWqIg-9+F4*HZ&kgU1r$~w}C`cQeQPRuFJkdasAejKUCXHM2!o^5)jgy<19>TE4O7=L9!bJ;a@#Z2}RC57Cik)|cjY+Kt{oHP$Lz2?fs7oV;iXCj%5UG*2lR*GWd1`ToQEIM2g_c<}HOWKHIDq+p48hVE+vd-vhy}77onRs$oWZG<(tOZW~-i|JMi~ApoJk7Kxs)J};ZG{uo1Sdi=j3K*Z;$pwAm*IQg!K#PejvPesN2$0LM6r?6QX>r+y>QH-uaGH)Uh$wrPeDR1@CrSxbS8#A$>ZJL6=jSMiA}nsdp3#5$WW*wy6q-d*AQpJqHjo|hz5A{km828WKO%7Vp`+id2$I!E=$fH!(q47I7F-`D!R9(GimslONhZKDZ12I)JqDHIeWb`BPkYNT>+PdLqlYHIz&%KNQ6;`SM^y-6~tMs$TrP5jXSE7l2-OuMm!EYi81k_^k*qG<S~gIbB+xWlTd*UM<P#DhJNYDR32VyhQuPYh{;7`V$k-aByu+*8bF^^KeNoYnF43MM#Q(Hing7W`Q_o5gT}sytJ8>R!;L27)yZa6aw?kvV+>8~v&^f7TtT)}4-)PbmswVsc(rOJ0S`_bAnXu}1sz(D3K9-zzyQGjg9H)~9Jrw1!hjjT01ZfCz<@c}0006qWC%bD8zOwDMlq&<O(8jas9jpye36x_45INRLpXNjG&CFXzR584y*ovoN0f-F=;4TIZgMd$GOUNiq0&C0ldRKJS+mJmgzP#$XJ64p5ok%PFAIlLjrjD5>QIed7MMxZ5cQsshA%Rt2#3QwWU|L;C6OI}=Buch0_0NcezC89D~{Z5Y-B($osMclsj=kclx&-XQCW-%%s3PgjjaMwUC3nh0k7FL%}b~rsiewdMW_@}4mDWeDV7+<AKgl<XM(dSIq;*-xO=4Lm?==^(A|2<lNuAlv~m-|dTA(%Shlc%A_Ju5ux2_kQbr6}+M=nFe^XQH;t<X7jF)JNrWhrXp}l%ahzh8bEATB}0;6ULFi0Q@0!kJqsuqz0L<0?yN{S_;h!_qG!owsDK?MYc7ytxB0Vo0j0)`F1GGi=4e4z2fzryKLU<Bq8L4m-Fd;SL;KyZM*-AEiJ>&&UCIEH_1C|LXAHKw7QczOqsf;zPqX`VpQ#fR*byDiMp4ao%+`uHEVKHOcgCz2CEQ|Wd?o&QtiQU3)IrZ7V$LFj8xHixsDKxWW1Rxsko;8w0KYBtXbmNki>XUJbVbEw8IGDp;w$tKfXtE%}hr#X9aGQpKKM~$l8g_?#5jf*nTBp8(>r0(7_M<LyDBAIl9fRbfa?1E-!jXtebvHe_G`XV0D<=tgVV+eH-M1d}iNHQ4$uvsk^l#Q2gl5U(Fde(AV8R+D;vKDCRTlIMre5kf)$5wQjWh6avHjQzWk`iw&txa&ilnCIjX1$#|Wm0aSB)2Jy`l@Bbfz__zy1dd;%OC9gF+@^huJ@%|zmC@8e)RS{rO+3LPa&HE^ZZ(ZB7Aea{%*)&b#v4;pq3^HR~@p|m~WRJJAN*TkEi|B5X`${=S)`Yx&?ABN>|5wIay$%X>u5)(u`n2Sf>3HU$i5H&hJZ7>CP(>g)eP<C^%FcKsyieQ+COr!`G6tH7esSOYqHuxw_UR*q6)<XKqZjOiSQ^$7ZbblR+oj6<GUUEZ&M1<zRyOu0(R=%w>+YT`NojC7<!wWY%W$S42wwU<oC6Y?&&EeNJCrvNf!2u*J-BvR;>|)&~K5$Zj>d_P?W}fNZPwg2*t>6ml=Lw}v)QIyL<KAyp4c)(d%v<GME1(z<c-PA-Zqhml|K&BO-+{D@m5uNblDuipl!0%?K@Fq<$(FX`rZ;6$FGIoriY-XC_jRe?%ZptW~SBG@HK?n;~xWNIt<K>N-Nl*}hNWiEr<?aChq9LYlmXq5ltgRxo_$QQqlt$GjWA&C5aK$$>DDl7$#(%f1F%UBz+wQPI_e&>#7E^K=jnEGlGUT;gl(N0xEFZ0vZ{p)y>*wy?~j4g)mcJ4r7X56x**KhV-IR(qES-r!-apl0hHDK3ovBs5Og|9@z|0PWvzp4rsBg5K6s`<xPNJh`WTi?wJF*xS9zW_u#c?GDYl=^40jX&D-Ke?KO?>y{Ov6xO?!wBIrcyziCd7C<y?J|-%L6g6&7|Mw8x}hdff-E~VET`u@j=Q3~bI;48XJ(R!ON*e^{vJp>!<{8k6M$^hU}{AuSpx|W<D#PCCuU6pjAa1E{sh**X68K?*w~*R_1`%?7x#D^SpYOT#L9m@4GmYs$FaX;9f$Pt`Lfpv8CSsCw2*sPQ!60%qE<z@)tn<m-8(?XIPSWFfwMN*?b#o|TDy~DS^x%rcgmzPTJLec%29J67eJ2@DeIZiVb`ejFPR~=nEhjR>$XwU|FkggKW({{9i%0`lsUmr6q3IPUh5nH+LYm~(YQ#0&qlE&ZwM{N%atmjc!Q<;uzh*m(Y(Z~a08jVLLI&CUITyg%tQ}dhJL4b-E_8hYCz-VKX${C^`--_f4IpT3vZcn0PJDMZ4mrNW<{F>)K92yUzGQ|&2t+=*vJ<9P|TFu|J<Wzd_5V(DS=M^djtEy$vuONHn)DG>-$KIw~z8O8f5(<0pzW;Gvvzq^+Ochoq(mUh|PazzaFQ8z%Q%}uG}PIIHTMh**s?}-6yMupUW(=i$Zdh_T)DJG$G2=zQR7<nYlSK>a0Tjf!MGTaKLQhhy+-`;F|G_LAiz@_jTc$GAcI2w$>c6?sQG_pm`gac?g;%XK3VWIqnlu$DOf{`RT8vzLM@9U~^w`qow*<gbvGk%Mj<YC{lZm6feTuXa!YFct2+n#5E~4CGyDSR!Dk9mXtRpNb<U`I5EgrC^H}G)<9Y_0GwZoU>VCZI?u2da84hj=;zgz=aERXuJOM2zjNsNZT4waV*#(A(2DXW$3vM`AMAMm>IE-E`fD;0C%RC=Ya?E6|C5M7*&Jk^zsxzDvka)4RTpI$!f%=5zfhQ{aZ3u^0big56ozQ1t<$F`45Pv^t{w@G9Qp&l)GX;!)&eMQ;MqNqoklGN{qQ0HMfu$Y@KEcQ-6ukm0s>)fF3_c-f{A1z*kQ|S_mW<y&B$iRmL(pXV=T+JRV6>BFHP2u8r>sThN@F#TIh!-DJmw|F~{(pwO7UwcG)MV#WfuhQklcE&_WrFU=JlNhs7N01nQ<*&KzhjavrquQ~!;t{mxl5m7tQ`<rsl(J(!g&;W)T*^h%h@C5w0kD{;hW*<!Kha8LX+ZE~#0886vWL07FM3Ijch6<V6tvIZnz2T4sr-e_{AfEp+yawZ<o>%gGs0yLA_2Kj~SjmF)u6E3UsDN9+6zTz#0utgWVCHdt<`Wwn4N?<}w;?NzvkC^5ePLQVU%jFwjnj|Q!yGq2{ZhguDGi-S7>R#$mli149l(srVB+eg8L@^}D&c`c+@V21B5%V<U{$B(aKuf1kA0W$4ki4pXnXJei^29{*gNQ8wqK2PaK~uv6H^Ku5)PzJ#r^Tws7P>9zO2?XA0d&UN5ZqOC5WSDZ=XH9|-Q=<O3b%HzQ8i~`O)1TRbt{lkY8-OKTKA?`QulkJ@fuRHG&V1uDDKQ;bs{1~!r`k^3*2oG)3xjsZ*@$80faYgE~3dkAyxe!{xY?soH_j!wJRA=%|?=9beE`>{khb5n-<`qf#z!L<9Ho)I7P<sG}dB3Fh6`t#!~(+9eAhUa)HTc?^tWAEs)ZZrLRtQ6y4f3N>f#|anA~nQLMh@$md(q+z}AM4xi7QdF|zahRN8^)xS0c1C+a&9gTTB<3hZb=JY6%QaLijxl4A!qJ7wsjso`TsM*xO8uncyX*B^+^ch{9t-|y#!C6-Dsj;<JFOcS1X{`fR6;=6o_eUGfM(5sXb)C7nr<v?<DiiiMqGFvV0JDMMRM`t4@V>b6f@(pVN3Bnp%NSCQ2TlF+I&vQdKM*K5kE@+b7Y}{BT4*lGLLMSMHY;A<zSFpt=TTpsO<=NhLb2MHf1dF?E8n}^*?j>>`?MTlM>FCb)2ss{fkBmevAq8I=%%r{^t`p~k1DmN_4tCmC3=@TBo}tmqT*kv9hFahdyxDp7Dp`_=C-wlW^&8K(lyfxIa%_2jxfi<xn3)U2_(SA?B=3_AZKZ6FJ?(~(O0$DwolE>HM7X<Y&$or?7>U(;uXS?T)aiMp_M3vblADq+5^GGL~`}W^y*|?E4h~dW}$eQ>Jf{mOeIX6wOJkqWOseh-FFuYM$a^DlLBm76e>C`N~ePoh^XqaEGiQ!`IQuiV`rtV$gqW#y{zvdK#7&rnQn%E`u8GePIGcRZY=q7#uqr+=ajI-u&;(0lB*7~y8FjhbbHWuT6;3~+o>|mI{LsS#d%G<yd$2XwQtVOg2rLid<b6^$y|)fYI&@{?vr)UYT6D%M`N(bO&!?v^Wxe9{)?ZsRqWaht3UOiBD+lcKy&Ea3SJZtlig?9F0ITs(mtZU8-1pTmIv;6O#2eJbx{zUHDwuJvYX7tCR!{0aUC<b*rXMz8Qg;Gcn2;CSXyhBW5rD9wudYyb#`1YgC(s8pr`4`+152iIDq6=C_5d?tM;r0BsBf+Rx61diT^W0INB>G8s`P)NR3dFwBIr`0BgHjkSm?OnOfUauleyMAc*;!_bz<D_>VZ2z&QIpS5XN$QEM);jJm4=8E1S7typ42Iq97}7bJj`9s;aT!M0AKS@zxqA7hQ58)^>G&x@n%T6#4ff*GXCzHu5#N=t4IvXqA!$naTr_g?{Jd(=RP=`p|yVAGucidfU=T+v~Zx*zAwxNdpn>IMMx*-0CK$DaN8Vx}LSy8w7wNou1j9`QIsuQ3!i-w!V8zzyz((XZO|h>79GwV)fSrI60cK7<%Uz1vaUsvgfNZ8L~Kx(QjnRl)lWl=1lOqc5K>6@KClyzQ<iDE<)yf&Tbf8*#Xw#&AqP&OV#zyoy!WPukv?(ttNJ#e(|NCtr(DqlcQEFaQllo^?969jCrC*kJ!&z4=jnd3=%x$e#CbXb|z5I#mA~0?IP1YDmPq&Df(17KwZ8EGzihwE7Ruqw2g6mPHQzu%-09Lr7Y@0F8D}fRy@i2p1gEBywA@y;fLYztuE7Sbz=k*eG$B>F*~ugzk?lG2<V*^KO(ERLP%m$?}Iqo0Y>5@8higsW>0`bQ9Y%F+6^s^0?{q6-;0*eZ=PBUK7&(!tdCIneff5q6x>SiC+=+^2R@w*WW)%tQ)W%arU#XOV0v7-OwGE1$u`3j6~2OUfh*$xWaRk`{`Rh70$a<T1fTgDAXNdP^isZUv~azguBepqD#PDZj?WCO=!Ee%v%TIK0ZZ%zFxFo{&(=Hfypp79@Rp-Rz>&Dpx|vfn&mrd7AXD*>&Gs|JVw}`AULvG`7`0KKA$0Jm#}hz@-%cuDEhZFQW9o~b~O%Tw*J>uXhFo(TK&CpJS7mOJF*XhbziOzJPdET0y<DATz~4~pAu&7&TPkzJWX$tC}#02>?K@lAE~&x{;z;lSJQIAN532<6bW`w(+^tw-y8z*gOBSpLdSoKwYQ&znE!QlpHw`@snUV0<PZog@dvPxi+;leF)P>4K#p_^s!5QJF4%xD1M$A6MHjivk!{u+DH49wWpQ3PK|j8$^8L=6oF+vyl%$pZeh~^0-X#y9HB$;oY1f20+>c)Yn~~q}Y$gEqYo)kb20~>YK<*}`?h2NY$t8ROm~{>KGIHSx^O|M~=)$+E<(MMyDd=pBX>i$3qIj#u?V97V__*)F?S}FFCNSeN`T<VZ{##MxWCRb78}Z?9ekXX<<Zw1HfVUM+4E(DXd}UaBP5+JNzsg#?GH~O17#^brP!QVB6<G}Z)JXXaQHJ(<rPpwslrG)<oyjFx79CfNiK!Bfb9fV-(+6bqaS&iK{s6~+5zN_k9i9ud!TTc{ZxM`Ezgb!rn0a3=apI)ODm(ytYBAej>1YfeXxQJ;04p*KsDHwT5$gbpcS|w;kY@U`*p~JIsg*BOr1kGZ=My2cn5H^9u^73oR<@YWfZx^!Dk?KwH{?p+_f}dCh0z~|i(U)Fcms+!1vfSTX^h%D-KGB{edyo#cH;t@4UA_)g!Rf^zLj6#6Y{PFo*tmw-Mv%F$k>#G)HP`Q|G)JAN}>ZV12+TI$HX4w%FyZ5h;=$tr*=3B48nzHQ~y;CGi|JDA1<4y)=GwkRh+9;>lMJjT})LZeRS+XfiLRCYFY&aMQAaa1*5Xm%A_vFE_fj|sz?>CD+yLbI1Cp_9g&Vo!eqBr6b#@J)NMeSv<inLfWtrcDup)mUbGVXswYe!CU)Xt5epbF!Pb%zh!8$S3Ou^0QT|1tmh<~tZph_zEe#2&S7pE=Cea&-2nG@noo?5f!(6+H;_V`+jwrNN6yf=3do!Kx%`8b)zZ69xFwrK#yIa<p0;gmCsPo&&k)?dot*h6iQg*u=SA>k{xxxd&6dy#E8Wtgg?o)5f8>uQ{okx@~kt(GQbD`EL<h$nY;A9U<$T~hg$}llN=uxl7($@%4Yz~JL+m|oCu1k9C=eA$bb#)bqpp%>sy>LjiT&xTeE=1Um4A*$~yDW&f#XhjLqvN_<Qw;>JXFc<|OX)l>pEvFJ^rbULm?QK^r)0?V00A0SB7(i=2H4y^`9W^L7EYcfiI3CWZ0XhLU-HI<ElKa>cjQOFY<31{!1uA<jB@(EORT$>r^q1zgM{N4Fu{pLwnCEt#WGF>g;h-#jJg!dDkv5LCz80|d$OP{*oum(Qq&69crQ;7s1QJ4Y6vXQAi&E&7z?VYJ<z8Y5<U!?U|<kbkLBZ|(&<>!L|u+zX&DnrrDY}*3qfsHWT{vn&t_13J~mT3)pEtLfZ-3#BG~E@ti;h_4k(X<$wB1tcs$iXT?G%tzPj+_xo{rP$5kc>5HMg<9{^!K7!XW_F$xGX0eyA?0)0Lp7^!Y5DnJwzpJjCe+RbM-Aee*+`><3K$ir-=5C~Lh%-XA7*F?ZoK@}Ag6m`K;d9a18o8`J9wi&yZ{j61432fTyfWmd)BB2m*t}-qwT9AmCCidduf=(H0<x(eAGBHUo?^BV0FM(0Otv!h%Q5H~OqCl;l$$BmkV-cG;of-ik5y2u22$-au7%aua1Y=>T*W2|ESG|Eh$dpQdEtwMgIZ`+$lnH&0A>|k0obkaJ<9m=!hfz)_b3XaroBiDT@q_}Mzj<;?+21^ASa85@L=(#)5iNDj&?ZGi!O)`Pg^H%3kZRO{AU&w45^4kl5L}xAcc~i@hLH(^17asa7>g+*^myNNg&`&sNRdtnWlyH>$;b6!fCUmLfLI`6V#3$g3#ki0L`;M%)0)yN?ERIk%w|l4L{hG%Vk$Jg3gp)ga!ZG<^4M;A1v*so>rhew6U|MBb4AGRpTB<3u+MJhIj@Q`CW`#e`T5y-nFPX_E6i^9?Al$E5lw?fN3JDH3C7J)O6vabV<r<LeRgMV`uJg7_}rM^Cu8hw*iM(<YyaqxF{P6wq#WUN`3z-y$LH`xcL^&R=Qjm`5aQ#@$&*Uz&CZfz<n85$r|-36cI&DP)#7ZR$Uw~hOnSxdZ_*dFWK*rE`<1j)rNiLT{t>dXP_-cq750`zj9X^fSz~39i76Szj_e*Ib%%!r=OW%6efEp7p-cMSkU@4wXKaq_K7X=L`u}2l%%*e--|GWNeR{;m(xGE_8z;|(K3B>QoWBa*i|l)U=v<?8Je&E1bIyhIMY5uPVn?cJJJ#^^j1j*6mJ`ATZh;CIpO-`E{BrAN?4<E-no-rtE|8(-jIPn?abf=tkT(C*=kXa&==_xWWgDQ~FknH4|Hf>u8*x%+*8XpyV_7}d4>3T?&)@ZTeIE?ayTi)QpmeZ`KikA$+<nql@ENp>KB$197=><`xmldfs9tY2p{u4S)KNFI85tiPZvnI&TWe(z#@S3hO)g<lIlHL|Ohezbu129+E91Clp&D&i`_Z^of-w>KvE==fFXR5G4D-hhc4MXn>Di2MwxqHhKaJchX>efNO@BV=@9dMd#WE`8gsy{vZqe}I4-FD`_?`|82;iHMLWUA4d6G*5RLD@xUfpKdcRQ1@zo`sm`E<H`h%^3-OEc&{OP3zm+a*oslo=ZvHk7TQBV1>T3Y74%Pv&OywX60qsu#pkEoQ&yHuYU{0|JPL2afDaC7myE_t+3jpC2BrXnZW6l^Bb7SPAMs$09p!?UutwvSWnq;i0kB0|R3<Ho>$Jdpp(0VshC(x&^tk{Eu|}DxMk$G<oBSDALA8D536VzpCzalCXEo30Zbo5D+Xl2H0tWLFG&^kSr|jSU&GaLu9EcnxnF8#Ia3X1Gxw{Eo=l5cOMs?MU60_81=Y$bg7Ya57TjPM-lIA=kuL}ksq>jO1V`NLqsB~(**>9yM@gNF2>mlA%!pH{0@uGhDisX^Z5I&-8FmH>>JUt$i}o3jY|g*2pj`M1oZM?BLwDQ8~9&zj!VRPPi6*rA@zzxM4}hkkcjQ%;2?lrf7s3O%Z*u!p?;^?*>Dew6%{a;`q@|s(&>>WOQ$kzthm{Ur#73nf?P>XLv|Ub#0T1cb5kug)g-f1>O+Av=}dhZ%Rlf3K>7gtH1?j0OyiJs7vHr`lItQdMI@%0afLR4&28c?5-w^K+Ej@I5)KX)e5?n~gf}lG!?}rbJ8dizuD^=9sP?_0s$#7fK-Wc4{_A4QRY;xgqPyBW(t4!F!&r<J)lN@TG3Rlfh#Q-cfjR~To;-z`vc$7Qd|e~<b=Q4w0V1r;cO{n%gehy~sFj2L*=969JB_C(Sd@)X(?r!y#{|WeYVW$nidhpy=~h|Y8jGoEq^kMYm1-o_jEJ?l%%jqD7-X*=G>ZMJpN)-ry_6MhYSPyWRk>QBv5UxEOc$627z-$l1<a|6+R3t@|K2?Nabw$$;@ebL69u93^xhP1(gvVm8m=4%RE|jRYs?yw-3?ji%&X~g(Qs(lvETbUx{9M+TC;Ri3u8GrG@T6%3#QuW+5&|nRi;@cu}!e<7ON4QroW%QxA#|ZbL{5FoN4R{U;9U0#<+93zd!lBdp=JoC;ho{O6Sily(R0|a4B`l7!fiDV;PP9{L<hQf9+7V12;27jFd7sIWl)QqpOzPBjq_EjPko_WEfvlkFy=VjI(3MhmlH19kU0t9&;ItE|G8lC-f-)r<_xEbf!@H>)Ae?XM_yCo@}$QVatz_l=PpJ%(&vY){K@4d^kDEr?TUe&z}s_Nuy5+qjdNu>Az-v7+<saCggt_fi#PZ<IXLqQ*P{zsx%rM#gZGc%G6+k(kB`Xh1*gxzr8J6K13-0McN+O;rsIlUj&^+uYyoH-=mVBYnP>Bv7WFa^(muM=SjcmzsHtRO7<A(V~24%bt-9lH_cEEnRzmN>?3{oOn<`e_Kw~A9nFG1Ys$mJ<Hsqf(-`IJZ-xzD0W&rKM@4_l{Hzc+?r%$mvpR^>n}VTZ0WJX>vJb{+LL&iJ%Tgt_`#@4RRn?-#aNk0!wBuXG*jDjH*|TbMQmn;bU~F_YFc(#0D+g19a2d9tc0)CVu~IB$R`JnEEO%3KQmuNt+Zt8Xjs-)trmD7FE#`VvGni^uW)n40mJ)GplBu3`nUxqdJ)UmiF<4cqtW_n8VH6GJQ7@_<MtK^SsTm403p2aAsa1$~Basw^R`Z_ZsS<^kc|y#<u{IesLvwk&P_e94pS4`6L>mQc2B>i5S(PjMDqGpwXGtMui)EQLTi@hODoam6NP0Db!<aJEv$#x@nL<%yLmQD?DhVd5b}pd})ewwIsTOq#z=|SN*bp-137Pdz4HU1>s&49Ju7&_$SFA>GR;`qYgP_sCmacjn`&r{J>e$b)djUJ1(m8h_DLFbG>re9R_+Z!AQ%cW9|FEP0Skqtxa2S|KQ#lYAQS_u2F&d!^P3Td+f8OTl9w(g+dwO*jV<CQ#zdP=32*=II;ERr++a3BpPdE^<NMs{vG@2+;{NH;tdW<XrpU|P3y2#Uh`ST;&GEypu`y>L62xN)KoHKgFfj`F{Y;Z|mTp~6+e#Qp+uo5eCk=DYjNo8&U(|CMnSQ8))!!l7PJXdvqV}tp?_%vW#FqKPy%_cOX1C3KkAVY}*l=$;IJUF5Be}Ix<Kb+AU8X6=E;ScGY@nJqp>JT}%h+Q_(UTgxl$f_2zR2n28u}~#sr;Vku6bpmFG)Um1^D$K#3`WJWefwBMitJvj#R9CduuxfM)rc4HfPlGJgaL_h+ug`nBrr_%;(3cAsU0Mzaj4eVJ9Q^96ow4!zhRV=-CbieK8VF^x4^s~+J8>Uu^IYibAu0JQLF&^Dn3e=a&W7xCkD!-0V%SGLTutIgiXzjQm1NBf!0}AYiX%fR!tMF6sw|CAV}&8M7<`eqUQ?~7Gn`Cm(QN5;t2~3M*+=`(RK|aT5P4MfB2Q>YNsZJZXPBl4G-nJfl$)dqF}mxs&$5}e?iQpiw?rB6{-l%Ae6sTpMUBs>LX=oOs=P-JCBbtH8wG>*v#-yo+(C<T6t(pm&pYy;H;X9wP4Nr9#o9NJ=l-VN9CI8$5mOHrsEy|YVUbJ<>{!W;Fau)EST0*RV`3!?SU|;0u=Fw;uBfzv+v_L6AKHAsb5Y9*|i6!VyKjsD#n@t00000<3Io$9ux^g0(n55W>LJ@2Q&f-Qp$~_q;X<6qT(`$WTZhx0RjR*03sMn5&(}862QcDwu@;+6?8@^CLf`!ndD?ttz~u#3||l9dsmIo%_0@AqFNZT_UR>M(PW2|4h{u6OdCp0ZRpq$5>Zq};;&phlWiClT?MG*qJlgOWqVXh1{&cc>UoBO&3mo&lY;{1<wKLnQ-a5Mk)-w%Q#g$h`ab6M9*E+c&kTqU;7=Y>`)4Rfgi`-kE&Q3djmUMExQR8vUi)O5-c$7th-@gute&cq+L5EgT(P>^He7JMTuJcdfvjl*<e3hbZL_rLFQ?ZW7@@?aId6}vNr?N5oZY2Lp}me5vbL#e9SPrn{A~1jYc*Ji##RPo9^zyrscQi0r?bDG6*hIiFPR(}HeWK**(SYYtk7~3P`Jkvh;-7z_E2&~@yCrv_zo@BlQCujFbCI?ufes?FVB7I4r%RC-0n2`=g+Z3lndz<4<)h)&y3vE*%)N32G=Y(w>jtL20+iQ%ER`0+zMrqmivZwAAlC@Wi&t5&9<j)(u<&~!9tY=-xRAy_qEa8-F_^%9mJ1IrL$BYQXoze3(chu_<s+;EZ2Y+=iAYpRT?!X8!X5NdK`fIU$LFd;c0Yc30c8{TDS(>9HoZ{PRI-y6#0|AyY*Lq!eMlAWj~1F`?2NL<}tM2A*;lyu`sKl)+<A{fl3bW=lqgdzSi#<CEGxlehqs6mZu~Ol1g)dCGmS+SW!7?GM~}i-`;>m>0RL&nf8dXR)F$3XGJvj#Ty^f8qQ&rCalkaFVcqCQHkwr{o1nAM~~F@1pgh`V~XKwgAQ1>1h)!n2Ge43+Qalpf%>>t2^^Ce){G2s(1?J8nm%2sE^_vTHDjUHiGxKsdk3gK>Ouo(A;*q9%n=yJ!gfW_3<2{cuTf=_4g1hzQ_6&#v$|pi_T)m`rLN<J4eN*v4gdrOL|73r1}x#ZO7a%d6zK199>9Ej&9Cd$96DyDyZ0_n+9(`ZNP%>>y0ZEwzA&N+_Fih~X#!+M6}<W6okaIaqz>LMpth(=L70F~|3jXpE?KC1l2+&mUi}COx*l!Iqs7OOI)0N$ovgz^h6d#A;_A~*wf6X91x3gKnGxFux=BKB;7{&*>#k}zL_-t`P@wd$<NBIBCb-`9Fz8G&lZtH-D*oZhWE2{AcvJUDe?lXyYlS&)zK|JuBwYvu{5c+!h;q&#df~r{uKd6hSq!=`wf49?a(u1~oCv>evzX<RaZy56<+f@*5V#kKTMt@{?^Dm3_N=v<+eM0#kcOroRM%T0uVeKtR$Eg5g*dqz03s#k9ss5$o`=dNj8cKB^t~-cZN%BTbcMK`@E`K3t-SYPs3f8H?~@D{ve^N0RG>mEz+hgYhc{~*>)@JejblNynUf!?C&S2G@<(dFvL7E3ECQb)SYdtwz>|%dfEGOtmAH<(+J|7<IzD>K#^d@TP*JC3uwBXq1g~ki#gWEd6xVknLo6BqeN1SYgFldUAZU=47Y&;%!XFTkGIrJGrXB%03x%E(U8Py$Oq(ot8+2yJ@o(x()N}`w+Xa}sq2@;5fu`~01W$uG4lej0(aS{gKEZN*xjZLrx1<ACT9o6?`$(K4Y0JFiqe{GsBx!anhh0J^q|LoR7A6;R{wzd!p3oc<T9XviPMpbx1AZK4R0xV)K}UinD!%EUd_^&jII}6Va!b$=?UZ&Y^A<tXa1Y>}7pgr8hX7@JlTuQ#%GMWySt#4rZk{f2VGj>2Q`|TaI%#<)O>`+w9`l6>(RT$X6!J*uU%&W6#F(_K*Ib^cz|%s1JDVw4D%$%b(x}6U{}V6u3Cq1$nZYawBcb0_q3t-Qzig-QZ|{h?*NR#9xPqZ(uhFOWSXX<iV{H$9SppEuUMhP!TIm)(@l+XCQ(6`$xNV$hUiCw%psP6-#7V}Xe1oO;#@rsXRX{fUoTNyCKAxW72GRlBL}!l$#39bZG>7VF#%qe2zNfC`cFm?bAz#M=2F(~`p03jV?yp&6dNClU+mfU*xe3`8{V7<i@Z}duf^1I~vzzB)aIzODt3Urb&lMy+W#dGJrkedkG$hHO`TcvneLsfK?ArrM_HeG;v6#RSQR`qL8Zat&y4ZwO&F<c`H5So<d%(J~Ujd49Mnywh!}^=WwPz_L799y!$Dh!RG29@!ETQOBDaTlsu2C0{YshNiT3)goyXhMQI=tU$7uEe|xdkvJ?Zho&XE7jz+;u2dz73Ub`kY)J+7LX+Ru4%Q==w3$K-<JWpy;ul3>7_C+q7YEjBWa^!@SgRJ*POoTGnbdH4rAdbsGcx?L^fi^X}@}srI@CFSfsjuI8z<RwxIHp*WRdB|Yr*6<iWMCN@}l>d%CFvh4iC&&*Q1TRF+jqXf`ZARgsGMu|S0?Rbfsr&rF^J#t+xoze})Y)X|S<Qi+nDpZZ=2XJa`u0(RU5DISBwSr(^RA|8M8<XFz(`wpum=!vZ8B-lzZ%a2}G+d9c?pLeqFl|<6uLhqXderamxGw++-XAeK!6T*lsR-%CLpR<^$lDCLXGA8A8Z%-bq4oEaVoe^O0q*8#XFjqiEb&Wo@~aR2@#W`55Lf4XzvrNbqHdT)VX$?Sr?iq+?3gCuG`J`?9$OAEer&x9L>xn>pa4lBL4Gs(2>w+<u8MCi8rUAmaw%}3-2oAvV5Ro9ivXYIy)&Pb-xHT~5%Hu89Smm%IvDQI^5m~7MHkqc@dtz!CS3x92x`Mm5mNVDit5S-9TL^qR&b7I8@IzSp4BHgrc!S&w3oQ8o;!vdEV3=+&7L2KmoybGvD~$T>o!xGK-v?aVwTeblEU(gTW#H4-|$UtHCs6;d5E_dhz>)wYl`W5g|B-_uF7E}eVe78F*uR!O+B~(PRzgv8q}?g-GI84UGXR}B`mcLGHuZJjE!a$EK;>)+{-TyUs5i4kJI&(^k5%lSC|XZDYFS@Wcm<il(aUK(*PnF+^kuBbos(fEm+m?ZrOG^D%-I}r)BN2hXYh;$&a&&?XK;>6Qp;tEJr~(G#;Y@bWlnbU^O7ff<G<Drzy(}*@e$?o#wK5HYu9HC!bi&4Q<`u1@MDDSR{z!wvz}O5lH?em~YTZeTAT8D#dl&bAyMZ@*!qMWPI#3R<cu0t!iH9PB42!_q+pS&#bec2ay-Rw*hQyU(l}lYEtmz7fdNha?{N1&<-=|{ZtH>QFor)3S@WsFelpaqFG{sIUPPB`qwa<3={(Tj4uF3r0g3``yC`Z;DsYKXBD>#fAG&xCcv*cxNuHTtQ&$zSS}`nWLt$8Qkcj$9?!%Zsy*KsqaXRMO(j+z9@s9+cd1_YWU=;&iZ2Ho?)jJE@c6oa|DiAK{zxX~@;@NCr%}ulZHI$21tsdkrm4-JX8F0_6*qICrHr%PG|h0?5zVaj6M-_4zml~^i6Xz2!}*<XX6+9RI(}ufG@IL1SuzGoC8Rb<N(j{8i8XGb!YU;R?TVs{n1zlA3y)R~pD$ai@L)vSQ`5by0zs8J2iAKF#c(zfsRMz0r23UW4RtnVoM)w8M{pB|uNGqCkfT~{$yS>k^?I#*g9bx>=gG1gxwh?0!-#}Uw>L|3gT`>tGrjDzh}knQdtL8kEvRQ-+L(Q%3c}S8*45SYj}x9KSM8N#OO}+(zM}E?&i{uJ570OJ^w`*;Fuk9^HBN0{Wb7v0_N~MUnV8{f-pHD_7zvB;PH~!thF#J!l29jSj3F1W$|Dc}v5#2M{Xe<|;Vf=V@SPCHVgckww})MPj4)?6S)nY+@eEL^8wW)0p#4XG{+MCP0pCco&i+mWvqdZP(23`hGo@F?1i7k%>#X%cR0FD{?eB3%;;LhqujHfm6(FdRJl(%A3a~q>gYIg1srA)`Fu5%+usBAO(zk(69JPGQ%~duwrV47B_jlPIR~F{#Kv<`iwfBt}`08EpL7}!UD^R8HPs~dNl3RzGxaBBcicpk5KV#9##!r+j=N`GWvqDi_jI6@N@@I-*E$q1~amBX~e3*NQl5j0Hk4(K>S5Z;EJ+R;Jsq4mJUm-go{r^Dfc$)$7SO!K9xj}>^_s2CoN~a1fUZRG34n<Z{w&X4mk*t?^^4Fx^J(t7b*uu6ZZ8zL&UaAK+Lr){iZLi{DqY)yz2Z(Td0Xb?4ZS_B-YAF6a*;;KRM+Q8>!xi67eF*e<6V$W{gN+nh@^Ya_LwHGBC+;E;xb{_e;bS{cShRw^^~luhOn?_JAZfx2GVTNkT~<k?XYm3RUKVs@{qlwYEoE5A-fV!CBye0R2l<E7)3CO|5;6gDtcV%yu9|v3L#xcNMtlIO7iG{)nzo&q^UwNoLCZLJY;4__JavST@8M==Wg!+3j;*13ox=XC63e6&HHF%z)FNjODV)8>(udR|t{~4E4RF>gccY<?v8Z<Y#!?>X0`vF_=~f<Ol#t5O!Vf4p853lOCdsAOtFY)2w&-ka(41)IeF|Rd9=A7yUeLR@&DuqZ3$?s)q05XzT&P|ga)By84VQc~UOL<jQQ1V(<z<}TR_SZx=xqwUa@R=!YoyeyRirJCXSzZ1q)-|Mybqd&(MnO}WrB=X2^Hpen7YzzhaG!1@{MYIkbk%SF1pRvcjvPrWj&A!nJuRntzV!q#bwl>{jK&=s@8<)ed5%Y;9+8^wYLq_jE->~5Nr9le6UELvMVt8?&klN%E=E1;LYbnyvMCj+<}TajLg-tJ?D^17T$XYVlS9Yg^s!eO&o~+1JmgazAtpouLBoqv^t>w&L{#KuM8s+)*``dgyhIgy~LR>36>vFi@VNfy+~{X<+{2w$k?(cNxm=ph@<c8-1?o#Cg8uNO8}NQ&8x1Fs0M`g78z}TF8y3R88%BkEFrES_kofIXd0s}>Wp88R^+rrjHT^DwJeFlnp(=28Lfu6gU4E+osFwvF{f-p*x=QcWl^%UT9Ku?B%t*ptZ2=qwp5%fLYFU$xOHOX6S*E-d2|aUO`sXDg~7O5ojsX~6eCQ(Hh-P*6hlK&mbWBAZ`e>kH%W&7^7Nyc)mPW7Tcv|?lYnc5&UpNItgqq_Ew^|M^Ip7@xmpeym#T`q-D~JUb$dSX6JsSKW}L==Agubg`=-vbNKp;-pU@a7Y2!+SMxdL~X*MQJ?X%=v#ijc;)LQSWW+kGr)2?%;=Cl;`5h5&0F+FR6b(f4*%^?&)*bX$IC@NHl3R?f!Wkht({k@z^tot7_ur!?t{S;dv;cN5F@UGG!?dj!s@JbV5DTU-Xb+pzfpMCHlH=hZ3o3y$BN+gG3)qFlVqq$hkjQs^o8Y;xTaYeI`g^1|O)LCbsHH2mZgEK{J3c-ywoqgoMVed8IKe(68X&%k7M#%n6G>+Ll+O02}r<RmVXE6BqPG7Alhi#&Y5_?$qrY`{HxHK`WPrp38N1}33ww~o0^w47_?=(0nD!13edrRR5;3x(Skm+XUNZ9JC>th3loQOo8b)hEY%9wxoaz>Pd)dLs;l4?||tGX__L}v`TG}NV;(t#K|vicN?qOQ2_`eC!kU1B+=xU0FryxnsxC#{98r(-C{QPIB=auU&)f{3vsx2u`ufAs4229pA>?D+ve5nXg-e7Qs0PC=>JSp=+7AP<d{Vg~L#Yvu!i5CPNzyM>FKNlA}8(b?qOxO+8U_uPC{1zwXhl#HGIz#8$S<)dnOgy!bYb1lw92(+)n_U7_HLuKZ`VE|K=nQMthRdh6__HxqSH!FT@?}<)XWvmDmiXBD+W^WCU87qZ@kVqN?ZtJ(R1MP%Nc+LaldNF;<l5|#0^`<B#3EJ-2Q-pJ9D#%ZH5WfF;6G20-m5t;%8M|;AD2aLkG4tV!>MrkXQOn9lMVKU94EEL$={c`7R@Ujqy(q9qER$sks`((EDD8$=)Cy@ft}Bcc2l*3d(S>rL0|K4o(Tbde?!HJ{m6O$ABhEs^zkJ<P5qYc&qPfeA9m{c3`YlvXPaSn(r*&W%yrL1J4EBYYulu^w<lPYso-Y3>a`B>~^?KpUrhSbFzkDqw0>y9LNNb0+zP@xj;h>jt>Z8SRMPo_?9t-<ZC7(<3?;xH>a$5pp35N@ww-RXERyqO&Stn8vWE7pVO&ojqQkviC=B)~JiDUVuVsMssOBR)-KhV1>9n^$rp5DT;^~7us_OP}3-<Keq;2@L@e%14(R>jjEmN3$KiqPAuSS}Gwo2@dBl7&Po3LxSjq`qH~HVY<*!T`fL2sHqNeU?hM!J&EYpG<WG^8g?PB#aEw*lphoFbbas5q@nQ2}&WqFC;wS*g7OA*tjK>;h+;7s4V-0a>UxR=PI4KZO1u+2+rltV9N7m6lcdcQ(tNh>T$HY&y>fw6m4Kb>bgdpkDk?#0f|_;UNz|F^+7VE++@`9;dTzU_R>jFWeVfxc21pzFp4&X(W9VR=_qxHmT<l_c)7xVg*h#<Qf3m#K~y+VISnf~x_qKOW4k*iSuhQT$k;B4ot=CLb6W)IEKn%8LQxy-XQg;_!0|_KF;rmMtYvYa`*6^WE-Jz{rsUe9!V-acvlY!*o(zis6i_;K4%Q6g6i_p$-@?RPMqj=fu?k=2D+&ws1nER^$o7*5(#jDZS;DzLwip}fOc!{ew@cIL-Pc747?!uh#TfTU0PJW3WYI<)UMSrUxHb^RyIz_M+XU?kC9q?10fQm-&?zFmd^RA%UmT|SXMEFzX`YHf=7G$#A*K~&PF%LF3vilh?MY@xKua54SB0sWoC$`4K6dn|As?hh8L{g@88Rl`RN+t6jLRPJD#Y0G&%zgG8tS@Rf9KY#s4CftMjmE)gC*aHAPz&19!l&b+n$=$h0b*(A8-rpCJ)g9JNDD1c=7l(ujj|rBsU|w*BvZfy<qNkUWfezQ$G<1!(Ch(u};L`Eh0!M`Hw32R$H)(75&l=1yUwyX#dd`wXYcQXkTfukAH9UrsJhoNgvp_jU!5JCNMK|FY*bP+A|2H7@Dg|GmDX#H=7rqUN!}@PP*`}XPj|aZb!vf=fZy6^h8yTWXf{@IS%NVso~vMy%<2-Aa4}2U&B7D|9Q5>Hy9N(t9vtZd;_VAyhd6Jt!8+&w4Gn7)qNLw-rWp~QSkIa?KQ*yfE{|P&5DZ2TU>B+%u<*GOAoE-l1jLpa~5Qw^@g=0PG9UjdvnLX+_LYdwj!K-YOBHiqS_gi&8&CoqB7FL4OIMw+cuV5zfE-<*C+wO%_wh2hSn~M%eT1C`@fJgche#s!RI=6ynb1NOwtc$_pFY;n)0(<ldSY30S_F#bFqkh2lQ|8&lpycC*PWQt|hn^3)!BOmXQ@kmYLU{lQENSsIJrEj-)p|RdY#G&1x(7A6Q6IYJ}&*9F)&(1=n=rNauklfGhAZ?o36q8^(d-tg1?})dP7yIzVxVS^8<tNr6^u_4TU^<sS7#QPZm9)}$15bD8)&2br*)<lGT8Z`fzZ8!inkT_}K+t$Kfxg@EuzbXq{1&Lmq<<V-&5cE_1OAOe-?PH?~nAS(XF9>hgzI49W$GDM;S{z}1tKv&_(!UGVfeiFkMe&2JFD5M6?1%0i#eybi=^KG&nWeb>DCv(26;OIu~Y3xdR2c=qH80r@U3okFf1Fnu2dDmP$eop)FoNV$9{jX^~4UwSAVDb+7--lhj<JC%pto3I$+9IOdDD-D;Q3G=0<dNt22dDX<wA8uz(hWa<KQd6)uGhsBfXgWrFOx!A@EPthc&ne){=vW)z9Epk&ed=#8MN~VuXWokjV-5!^F{ZJW0{4G<=!n2;Ef&S11OM_faF|BCVlR`LoDa1$j1U-^?_hM6p*W+WVPlx`DUm96<#_bd=mT<Ifbh;5fvbNih9#rVNKz_nWxRnm`H>)^LP|6f=bZ>hz7fh4O<2meaPzYg<O_OxDiv}N;(s7IJcZtAcow_4d&PREv%P9&`&1B$m1Z*N;iPU8u~J#Dk-o-15U6CwcoYpzL$HQa4ndxZH)5%O2atmqq`{SNf>@~6hv8Ch^5>dQ<JB_{0bk+>cDyF=aOGZ4v@sq`Nf(Ni??`9f&pcQJ1?Z4{hFPsMaq(e79yoOejQl7Y!TGkfzO4iYLAWFpOfrr@yGx}f#M2vzPhwVR$L)M^t<q~&>~G*OK=3G?9TjW@#xlOg*<n9l6=sfx$l0wRWMFfop&I8#m2y}9|AqAx4UfY4aBr2Gt>-H=e;GaSJQ>CckkZ-dhW?omD2?LKlEzGKz8kCW>q(On+eoBf8oUzhWWVc;&$C<!6qKWw2o1gB5&L)WAfms4{=4cr|YvxeKUt!OWe6U!QX>U_axP<#5_!hEb^v3!rQeDf?Y>ZOC17BurMaoXuJlA-1LhZLX{T~T1n?^wN>evfJYUu<EKsr4mpY|5C6o=0xiOLEYYE#ryq*dO~@xnwPche%&Y}E;g`N0g*4`bP?}USI2@W3vVt)G0~Ilh*7TwAPiid?n2Xb9l-KD3vBFJCMLay5Y`5B%3L{QLK+G&!n1_C^)Ej3Wa_Q3aP<e<T$Yfb)%v=(WMn1)(>SSD+S*E-GN=y;OGxhSbmh5%K-FBM%Uod?T_<Ql1R`=8$EkJ(@F}m%V##k@Ts<VJg<c-O@p*Gws%_rwj5tgS?pdLAAGu*Qi4L~9fiw;Sr1sox$cJv(xu&+g!8DF%+g6fOEmg&Xgr5(^a$MBps#Sn(;GqJ%S^TNeL37kf0#B+U*%<;a4t4AB}$F@cCOnxAvHX0CNB&JpJg1u{8?z|kn6$tL^+c02DK1A_zD))e+n8Arp^W+9PEk%1+zm!yo#$Ql-k0TGM6T_wLwke(Qq$rcpe-w%ov4(G0Q#q>Fz;-cDmK|S~nZ)4wh=fQO6U9UF6YVBcJs;lK3?c6mtgW~+Ns@Z<%jq62B`QED;RFQl^n~55@*$FQRo$-Q@}nK595xho51@0v9CB_J-Mavj;=~sjprk!ZSRkOoLjXxnR%kEi&<6hu&S?*>66g*KJ9lfKk)Omxj%27{AFkWMpo0K#0vcqssW|fq!5!Oz+8PjJahp?d=Z60jM3y7@WDO`(j5AC@P%#-~ktWX`C8>)>f!#{Z@@HXk20e(orgT*3B9v=U01)`RmJsGGP1V&V>=;ompH#`bV{zXbVZ*Eq;5#C|zIbt%VBQ2B8-34}NV6_$BZX29=U`UPBK+_nT2D>l#un1;^x0Saxdyi^i4w+pG4CF|=ZTk&oy<Gxn~V-0;V9Lx+0<2$Z9>C8Y`LMAzXG<n2pd7}W3-nMh;Ge88(Q?_+Z0Xe8l(~4m{UWdJfRBrj4F)|lv8g;+gK9tt6!@Q=<anUiwNU1<$X0!vy!akdKjzxK{8l7Y@}36@ukfkzml4pLC70)zW80UISVqisHlLIS5+N5n|>Na2aZ+5yVT4#szccuSh89xH!D@Z0U`&&(YNhzIHYo=EeYPKJD&)P3RT{;WFS|-K)hAgqcX6qMI7h0_G~qar6(FW8Cs3~*tnjueY1H0wLS2?V&oHRH7u84o7(QqD=bYiSt!ph(QPsP@*dApbU=sHD;ZjgYke;ueY-xgWa~v-e;}o-rio^$tdpn=%pmVs&|Nr(r9J+=15W3_`Wk8|U9oD$hgG3~wO7=nh}pS(o<pj19N;26D&Ug1cyo`*^uf8V_*QE9+}}z7&pOJU&XPx={7#Le8MsKPz(%+>gjgoJs%@HnC9cg~APKDGq<Y!R{l*qb!~y4<eN%ka8;z$YTkP8cA`6y&&9V76Mry_e0tu4cTB=G~M>@>p&<11mIKskK{t_)tdb6{sl7PXr9G2S0Si=$Jh_LH4&WJ2d<o`=T=yrx?3?6+$T_XJJ-c?6ogeBly9MV<ioodmj%Hog^g{wtID;qAsaRc1SSavz=)<+w_U!bY6?iFQ=^FFyHC#QGT7Iz(TK-EjDdSRpI{OoCrHI^H@G8)z0WXMU$!K|Pl4gqCrt?EiUFO|ooNoInwg1iVRk!t|vt1;*V+@{yKf)e?k^v6IpSl`ZIlasi3i50N<U*UuxJ>7MPt;Ed#LgFA3?eE%GQh6&O0?j#O);bqUz*Spi0{6#*-G}rn3^@4!r$ksZIB&uywxVGH4WB6*vJ6fcMT12jg7xcAV|>6>jP<P&39dCRjm@rj^N5?<?GRUT-4w-<g=Ip;DFb!F!GR}2dN-%OFB%r+RajQ?(yEKrc$_*<wX~*KA<rl%kRmY3m3pZ_f#}+yh-Zn^cWl?L;2|YzJ!lZT%W8M5BJ%@!FTz-Ga!VC5fAXKmDsiGpCaX0I5A5#)iw>kT6Y$hhK&b|t+F1A)x!Tes!I)9TZT$whnLBN7nCxr5H}3CdGk{sBJ?A2}y`+6wfsUk-fVEH|9;NcK4OpOti_{j(GaWFju|f`#ATS5oD&hb|2NaEb2!L(wL?b2W{Z)4)%uvA$0tbvx(MR@E!DUxyNU}>m^hHE&Rx6eB(?Pv<&>C$;!H7*WQ@Kr6>hHD8Wr(+R_0j$ap^VA47bM2c)-}B%SlHvE`J#@~g>>c?S)9qVG3>7TtI2>tFC~f>eXO!fVK=n2RgcMRl_Ay9Aw&5PTky@X%Hl^kG)9QLDT*9{#&)h7a!pFXq~dAcGE#Xi<I<HGK+skNG&$K8@cTREipaD1y5sPvP<Ah$-HoC|DBNgsXyCo%5qI?a!UQ`%5&oa3J=2LHO0wh-_%?b7dshaOY2BoI<aOb)6-3E+33PnNcv)p=^5ZMWUXDeLkX+CW=li1b^(*KG<;~psYpGiRN=wQaAS+r>c2YcOZyi3V)>WXxj`@|oeQ9n?r=6n#Yx6G15Z87%eXVU<>=+d-8HZz`F%O?)Xxv8=2FWLY5GMhQaw?d9YBvZypFCr2Z{ujO|Nj$9H5}gaxDo_&3QLI*I3Sr`hVXxcO|A2Fl(qcs*SB~^Jqj$u&11MYp3!yr#D%3NNgO+o-7Ppx{v?$Z=az)-ryVdN(7S<!*3Z=BW7tK=9k297&x9@)a4St;GNwWchRb#Q7AUf|TAmzQg=081atkqUPTFqf5jd<afY#~U7*w}f)TIRh8Vx3ZBm}<BSo}bRnK6wlnOkSkj^=DS=~lf^#Cq^3SLXm#tZ$pCNGN>@IX1n2jyG0xwZB-$hPsldAoikKleo0*AM8?lBut$9`sMHQ$6Rj~=S5Zn3TNwmczvY}Pzok`d_JwW+PDp{U<k^N%I<u?P`E-(J%J&;I92iqGeEarz89o#0>AulT99cBrbT$TyxC7BqkZBRMw`PpWgif}(7O}ENQ<-?A{M)+E+nVJGzWZ^*TqzH9-JM19eMOqjvmpDr4xg2W`hpuUMkEhY+ACC_OYnl(q*An-yr~59LJ(%DyRn}siu}l_7Oweg!V_#L$%~;3c<RcrvrVIjvH1Xsfa65&Zj_Q;yy~DZ_=6M@+5IUI9@7Br;=Ulm)!F#eI0wg8zTHPqi+&VS*z=-95@e-Pvhp12$2H=;NcwbfZvGKQg#Wd^Y2)7_D3#N(_k1PvsBrHb(dIk2$AePUHm1Q0cC)Mn3=K&Pf5363x@=E@v0W!G6VIrp2K3rNd0m}VMDPUC?`P7{uBWM!;^b=jUW<TfVIjayyXEb2rQKNUgw1<%@et_npyEZWMt>}io#;TQju7EpNQ(FkoybXZuOOi>yt>O>73an!Zk@_OmWKceu(AO$p0!<*hpg<xfz(ZOdqccW_T7>%~k56o*;j)mXrnDt0aOGemKk(!b)p9N4%;(>&@ab5WFl0VQJg({krY7xM^#vRyd-z9P|PE8Z?te>j4C-idTrUN$MayfKUy$gv14@iZGEqjX1EgTaM1zwm=Y@fKQ9q1IMJamAVNDsVJe;tTksGhz{%EqG~QP72e)vzS$QtS9_$Z0#hUOA^7b9V8`0;k7_pJUjX!B1}Wq914|TtRU4g!!sb$ITubNa@gIL%wJP+jX1+J>Yp;d}SOjH5{(slZ^mUEHn5|1)(n@AEl{ua|p0gD700k!#y)%|NxwtEga-6h)&N{kd&_l7(jkF22O?A(1^oZdluJ&P6#s@oY9;J*x{-T>pYmrKWCNFA$O*DEhHSN-VMj1bEEODC<ezQ3<vH-vQ>y9~&>}H2ca{>ByvaJ;xgb}|5&#f+Eo;SzT;2a3$MSnzJ_hpTDhlOip5}Z{s^O0o&Y)(B0PV&c*qJsHZ0-GS?*gPKlp_a!0WSsdlgR8CK>(Y_bmmw!n?==f`!GL?0aoW)!;;S!ww-L@a;25c=)MjVX9r8k)??)qj(>^_xNvdCBeMwD^n}Ms3Wm!!mzs%&1=J{A`GV(-W%XMnSA-&gTam9+^%cr6FkwztJNX`54q)4=2EECHQz*iXuky^~bgKG{Dz>iXsk{&*ejH>8il7-NU8!e*JKO~TO6E73~4wY%+-@@laZPR_F{llOlB-eLv1rr`mB!EXw%{vUi$LmqJLYTrNetQC3GK~H~RI4It=v2JDb<dP8KTlCB?~<U(REtGfVAhN*4h9Cet^*|Afs#M<d{pR_cMu;p^QZcGoumd6{EB#2(rd8E5;82UWaN^6dZan^PB}wah_MD7;j2VofX8>%{BcI&;T>n443TTSzq71t)i1YHjK=zgEl>&pWh^f8Uf;_<!`wv3;<3izxxbma?ke^|&mFz!?6~d@;WteVFMCC0taS_{A;K}x3!du1NCW&BK*sFAuhj?M1uuXw&GI8nzPTNV6~=BqmXa|rd5iTG?=;WaHP}DV{Bnl_?*@;3ZL~B3uALEiJLc=84ciDI5*waE2*z(c&|q*Tmi_BhD3|?KXmrM%EGKX|s0Loubxo*}wXcFf)m%}WAuD5JMXHRoBvgT3I(3(o#O>Xa9ti>#5B>hs-Y8NdL+f7C*u!s~(fs~FJCxZTmKEm<{kjQQ8N6EDw-X?iX%l@#dN_bJUn$q5nI#}Yvl!VArH3iBcYF|<P6{1L%2uwm{&PJynzL_Zv5rxFdBp^U!MXGJ-{?X=fW-jWFeFN1{j`QbF=!?{ldHbdo_NOeBWNknqmq$x(O>IJ4}Qcd3V5=46hM|yv;e5``G$#K4v>kro0Hv;pg-XYFSo4iHzOB2QNe|#;18nhhR4IoZynwULWF>zG2`n~HHMGG@!@&g@VopVdfL^{@Z|C0YQoOzf=}SPFQo29Dg^Y@kq^$B!`=^U2cGXdMK@#~fqDGE-cI4Yqc0l=Dw@J2<obpkaVv17ht%vE8Y6jdkY#tFg6fSY5IH}YhRT1yU56uJ?0B=|<i1{j^DAOFm6vs^xw6Qv{-ot*JHTcGAVO@*IHpPam#k66$GiXKvleGS`BU;DaJlTX2gAoY{p5Qn-K7d`#G7lkHR_Yam%ooF>c=3o>RFS9f%y^=v-{MSZIPEhb{$Qh`gRIsaCK&fs?Zg!xM=yeCqMCXm5o6iWjhjt(fHLqQsHyDAMD2M^4_xDnb~;Qm4iF1hM3o@ILx-;umI(k?5Ytvn)H#kws7+>7m183ur3G4VT@(>*^Lwi?7gR&#}a3QHRc146YPn!{|l}*6A*oat1mzmFI-Lj4v>I);AG#eRsc2G@*qY@V7@*>+i=tus?77Gw9x1!)PS2;@%VUsU=t-;Ud7d#Rg?0d-rlHor`m(aU5ESmbD3kYe?EzJivlc<8xuK+f~BMd&&jqDu~W*Ow%0N6B*FJ-Ve}DvuID4{PeoCav^vWxM4`38X8`nS=(8;Ij?wEqa4nglyqK>n1AlpIrLe(^wxu!WI&eZQ9S}3AyJS-)J`!BevgU&vkJd@W#GazOwqn%S3{)yn6-Up^17L*NFlFYS|ME-0j^!zjs<^mVrF7ZnXK+Dw1ZWtE{%HbS$KQ<Xy5OXglUW=#g(PuJgg>w{2ttzfFsf!U2Ww{Z$7U#(+brZr`w+Jrj%%?Sy}8=MRg#j3(Z|+96T8mUzuYHeRgZvy@d>aNsY=v7P}etwKJED>GorrE+*0W)H~TH_TFm|P)rPL6oEMf;-sXtk9m;&|@9=wTltmpqVU4+dkZ%c)89uIBr4_VFO>{=E51&Z%vHj3(LSnLHRpHWTUd`f2X!3={T2ZP{{pj5!%vvT8epMlGMj>TEbCZY9PBIsif!d!FdQ;T39LTPA(!49E^Gx&3H7_&9n-!b&KND1dm-?f+L&(1Ax@s>_G4b<7u=UYwc2(%ZD7$)#Vm@R@^tq$(4UD6R1_fk2tX-;U!xK-@-jzy$(*Sr_HNo8du7rdtrPm<Lyk$4WaS)!d4#I&Jj)YVdhk>Q>uJhXo`()O8%LvDkUeNw^7H01l#j13awkws#$MXs&tV|RUZRrwP+zQY4soxScKzknjaB{QlRZ#E8W`lf`N=i#yXHBLDQdjf<YJ&mbY=YDE{3ji=Hb^fLe`1(c|2GX2?d!H<2)RBv$G=hPj-R|hLz|5nDS8fy6@>qMXtZ~_Q)`0VR*xhtIdIZn6XjPa*ni@9=Fng}KSaw*sz7+z&pf15f9%B=20b0mw6ywg=X>Y3(|NqDh7CsbyoI8J3lUA_DU|AF7rH~W>->-L6cb7X8B<L~Pe|&6uFZ~AtlmCZ24LFrs6j@ZmVF%0!-Mh@;(pHLR(Lc@yUj)&cSLl;b$udmvU&)D>!hVLdL^UllQn!RcIs}-lFX~5u%B|)ts6p~OlFs?+jT1O(G{Niex|GH>VO-33fOs24PV45L0xV_30n+FwR8@MLOVOjEH68d%95AoHcWQn=71&3t`8PEgir5U^m*J%l*Ons1nCe+wrW!|{|wvAHavJ&jpA``JTTB{n?iwyqfc)bgo$jXz62@)f+<J9-cZ#Y6NJ{UZ2b`H2byL9XYWk~I99WGG+mUJ)DfwK0ALC6zv-BN<QU&34MnR&_(nkGv2u@67M%6F6?)0~-_APGDB`i=NWnv2mMp8fT4!Y}D)W4{&=!7XSaT46*%JWed$yl4P5z^rg1<EOt8mYbuVIHdNDk2q<WraRL}3Gj+3;ZKR#8U0xE@`U9A`-b6~(DGWD6VFgsD?@U6aRAvC1M!8MVVyBm+9U-htdBdiyUfyk4Cu!a8RuSH8C^O6xSme`B8y!q@zWGT0d%AvfsWD9SOT`)%IB@f-4>*FHdV18aLL*vb_In%bC4LhRPb9%<x0+Pm%e)nwvxHCIM&#;C%X+D4J`O?^PtQ#%GT=fC-F)_m}S>k8a2gh|)Ht@saH+s5|{*DJ&ee&Xk~@(G%ri7lRY0F&7iBiTN3r0i-Z?r+X~5~M6N6F#1J%)<@)7I?k-(x-!sKhvLdRKzs;D!}VbovkX^@d=|P7S(X#$+=+khYIyVenBBUm?88+jegBaq7NW<2PNFLha}x?&LxwT3aTuMw(X!dExt(Lt=S#neK5n67^gB<#|<4D&eF%R2@lF4mInfsEnwp6%^!Xt^YGD0OsZ@M2sKEVe5PKD!4tNpX^Y;WRccT)X}81&#tQ!th`!KCzuYyyV+pt(W)l#aK^8OS!PAyJU3ie6#dvQ8F3dSG=h|u{$RLbJvMBA~;<ZL)Z|6TnM0lrYNOh}8+rZ9VjD=rryerr<Nu~(SzIyl0VgP0uVikD+$)5L`*9jtZHU0MLMGWHeW!HjB6<>9Z$eFeYb)q0basam#>%I-mazb{is+dmaRD_r3y0C$CCx5q<Ff&^;5(OEFEk<%dm(x^JH?W0YT{IF-Fo3A9GnE5%Su<4$sE72y2YcInfhGlIK28MN@M7Z>c0>vf!X<jH!Qg*lGmL4cZ(p}TE-)4-_^a6GE@pRLRFc4HFGUs})=;8cSb`_I@iB?&#m?89u{u33BT0T5w<A%Tl%bf!%h@R$jlJMEMmuR`@0H)9wxiS^`v9TYe<CDoqNYTGUs2%tAbCWP$=}<#6aeyVllqDF;!CG(z@L?LuYmB?3OCHL!)1<adFZ%6qE^j<HmLKy<IJPqqT^&_niOwxDWS#`ZXudogGscPAz#jZ1lQ^l<^#Ka14&v=C@c0(pjw>yt<<&Kw`6`;Kufm4|A)sm*0E$XRzw#lDyt*5D4ZBlGe6kvhifhqkV#nRf`UiQVYgoO9;{Ug1U;+jhR{oOmeE)_Ow!c02Z7UUd}{pNqV~InD*OU&iRt(Wd{u@U1M$vWQyW<?mM2(#p+6ZoRkzzc3$2zkwRE4OIi8tfWbHXB8UCBmHsIrEDh|x!QNJE$`GpH0ZF}Jl1(&2Iy`nRxQ&5nAd~{BH2}1D){7;L1=dP?YicQyh%ly_DbVFfJLOrxjdyr%XNFUg3uK-X&GH@<HXLqsNeH7$p%tBBcg}%s_G9piR<y^IEd+}m+G<e-0ZVr-w39InuAa^_`oL}TPKw*_-p-A*yYYlHY$PtU1@_Dy^Rz1$|DXer&tmOL~yjUBkfk%R`)+jq3u#8`$!UEC)tA@BW9qD>_qe5t1)wWNyIe!x0(HR|d4#Mowr#*aJN=nh(DmjT$k)W0xskjOU#Xz(M{d9)zOvwo^0ew!!LaErh{OM~tFPuxAn4`#W6`br=7#dfiAu}<q_|f+oKlDlG0o8O#PMUs26tDhZ-9G_H6p{pa=@X3RJKxboyl5(aiHP|I40M5~WL9Gn&+ge({u~uQu$Pz$JOTl&$?4?SM~KVgaL@;n$qZl4Uqa4{n;E3*J{8@r6oUM$qVjcJ|J(oy*t`?T*A890t;#kTfwxjWIg|xpK`;VqEy0GDe~qVs31jg$=q495^VjSMb`0}2d|lK1G8B!a<J&<Tp?nGrsM%6LjRR5SC9li|UdVKl*I9vdiD4_0Ao(G0zegm4zRl2G;gJg*N2kNW={$nvMnr5C$P+V1l(>&srWU%~;+&2FR2mA=%beQ2$PxR>I=6wDt&gHnx;8*S7`2DY^oJ5G2=tc?Q4z9Ee*VAImYS}?9!@@|#ztZLE!*d32?biu-oAOTW)VG4&HcwrZ3GVA?SKax@jF14kayz1j9XGqTEs^+_fu&`@>!sEGN)r+6tG|CS;_J}HVNTko#>Wl2?YQPDoRfR2_kNYd=N1z0R_)B=C)iw#<F-Gm60C*?Z^_&6eU#JxTpsgwHV+6!}k?(gNVwLhh4~+$Y{Q4tlElp%E_)g^LAjn*n^6VgHBpreu+{w#1dS4?4YA91nE(=3#PTlnQVHFK7X_w?R?v8ZqmbAghAX}E&M`dQS$GM8jtjq`t;F-SjETaDZoYBAyAMVXYDXZmOj1=M7=TZsp<UPn3{($=Quvzaw<h&h=M{1S|QLDuhv+;43$Kiyt33u0`5rG%k-fn+PPRx$tOjIkKPxmu{@p<w37EngDrBF({$dRW&x3JJckp7>6xxmw`s=$Z=HBTIzYdSgXHd-UjSnI?<vW4-`a=my6eau5yG?%T*FY^Oo~dL@xugCv=QGQwOq(WzgY}q4oeU@mtwI%{fy<o2Lo@8ujsjya(P>O<40k9Qn9q8S=2cQjTX(G5x-`P075=73s4SSp(jZ~#ty!(T**TKA~(NQDEMs`p^arESv-9^A1hK%C~S(P1+A3<1NaBS`<lYVLD)vx{2vHmuwa~jKJdy5s}fqOXSlvIq=!rR1|U<1Jahj;yVr(AuFor?5ZhfZHko_^c_%j4nW}<=|0J6Cz!22z3R4_c(1>dMVEWbZwWKg8vy|F@Y?5U?q_2scF}!0n#uB1l4Oz5>q3>3XPi&pHw@uzxv<^+CX!*YP4TKdhjekL4kWxI!{b$&lNj!Cd;WNE%e80r^E2xE{gBh3!`+G0Ak&F_YM(#G)CSb3Z)@P%N$kvF}%xsU~)pLsgw|K<$X~nKsn>lN$qNQ|C!Xr@*9SXS;_n7-w*=qFLK?}D_qf#TuSR%|pe1ZSev>;_gq4^S27YXj@AM%X;A_p8|i+ZC_MX0Q>UxvKY%u7AtRj(1yBQM^P7yIe5Z{gCV6T}CD8tcW5*KdLls0j2RuL2(3_)2gtkH5AjLW+}AEU|csmik4f>1#=+J6AmTov2TKvC(!vzQhCAod|7KF6z8AOB;gTgoXG@@`<Lx$VZ%;(dHe;<01Y9o&d8^iU&a(c+1dBAcn_SEdK!JTC`MkcjjeBWSJ?-jtV3Jv)w7F4%KkV*B)^jbskdv3VbFtSeRI)wF|;Ej&0g5=_|0*AECXf9zyD*FR3QZV)p>4Cj>x13W!}6{zi}xYWNoQYojRCEyO&B%)LSu1~Suh!yVM-G#n?=LWUc)w<ZY61RF0h_nja46wdC)iPY)R;r$Z4tg4=Y5sBf^c8p#l9Ksux67WMhmhaei+9`6~>ny>iie0!MyXCDG1$LVJs>3DiH<DEZl$oYh>?kcx3(!n`*O86LQrK2zVGR>nbM{Ej20F%I3R^3S%&k%xZdVDhmdgRB>G3jXcn5isr((%TY|1$tj@<@zxUWaBY)>1+=f5yLpv34H&{E|;Z(v%UkUL11zo$;CeKPXhnhx^mIBT`vg87l*?E84~*ukI3r4e-hlExkVDWkXqAT~axOCU#{C8gG~)~fnZ6>oI#F(O3)4AJz1CDPCFhR)RzZB(b$M}^On>CO3q8x@6i<nVByp#*1C1P*FK;@ZVQkAapaK@$08Yv3DJm;1?VVf~YpOhwjz$FWIOJaS>r6&e?Vp`64zMt&Kz_W^9$VQYr!a-8~$b|kZG#rLO}-op}*9)$f&;!UN;1A8{TvvC`$!88MILR2mAJ8yho4aa2?WZ{C>1vnvq13!fw6li-eG%4uKVyKi%?&z?hklrqH_q=I-Ii?cK<eX5V7t^fQ+^co>cxC|F^(aoy<lOQ!kl9!a-zsP<ZY%d{VA;A7bLM0CnB@F&q4)}C3#2n;U6enJ8S%qV+>*WeBJ%T!{Nz#(6Agk~rTpUjA-ozuh>Ye*O$UI~^S`_0Zo_bfw8pSU&E*BpW%anrI=-K{)Hbc7RxnZJ=><JneXO7jHMsH4E{mWmJ?J#>Dj;-y1ju|x)jR$Lx(URlsJLwnBNjp^60FB#8zcj6K4Pr{F+dH3A}K*y17dV!G6TSJN#3Dm*EC+@O4Vus^FOdu4+f)yknQivsIuR<t|?@?M2Y2ji37QdMvTKgx{@BPE}>f<GLRCU^bva(W1{POEBrgsSbBVt2RHNZFzzo32y#U7Vj{xPUPAj{cSl+)LA~f`KU6Cn7Sp?AC2^u^iO{Gg<j?S&0#E^~3+@<aLQ0CP-WbR+aq@7P;)#Pez_DhMMGK^sp9m*R!gG$)GXUeyIWj~4(dZ;@VSmdEkpO0=tB{1);!bFixFMEra;YsG&lYthab0?hs5Vw1$+rAh1i9^2(L}<h^qr7ZPt{4trfVfoO5vQYFOZgawS8t)@#+~fAgSYGsO$QWPe6ok2hq1zhC*6iX$0~mF)6T<d7i_m!8G+amWlp7IsLVkA!k~j@~|LOk8`Rc4t*Q8J`L&0NLq}1poTo69mF*0fy`1dww4TZ0Yr*hyE`41&J-g)3L*%v6eoohOjXxLm&2Ay&(G&5omw){&OS^ONv3>8omPMT9?gQmTgS2|`cM9aJR$+#kW3N^hS`-k^-YFcX-q`AZ@sEL@?iphEy`P*egL4axnTR-uW|c!6_0Bo*iwfNgfv>6B&oNrO8IOdjK9E9ozc?9rRN+Gx}ZHU<&v6L|9*-Phzhbp9F~1M_z@8n>YRC1lbqn(L?^&|k%%9%53(u0otKVut_G3w2tHqSCPbXcR15f)y78o}>nFNFW3;Kljv|Jwh3U5#)Zp`J%+mjCDFk%%?T;>1XY-+7AR=_9aFNNW6M|hXquibl)EoA;0M``St@T=rKG#{jel7!AH`^vfIJ9#G2#ElFnpPS&pL4$X@DOc)ZzT!9bVdPo_5JbH!q?Ucgb<xZGFU_eYgVR0GU@9RnTUa`8W7#24NVlIJ-Tb{Q{{ne$qfRMSQ`UDvxF`(cfOr*pM2lKXRZJi_=kj)0a}n_YBS#t(h{!87sk$`GhZkH_xDDKB3WWV|F+Ey2XS>pF)99^6a4=!kZ(jz`dsY|gEaazF0gdhEuVdwkdV}22vk=8Kq>;%v~H*d07O1;)Y5>XjsFyPj|p_QiP(SqHjT<$4MejWpZxVrBDXQmXn8kuXDQhPHsWmis^UW@oigH?82Rq-PvA6-rdcN;&DT91YgO(?2zD-yK7;w27-kE)fm8Mw8nO$%gDy%GTACPNTc6tQY!8d$iT+JP!AulwzExN1b?xn}$`NL6uv%HhpK3LEDS7F;9@nY<e%2m^Q5qm3btR;9WQIWZ%ZF7)yIQB;0{mb+<#amEpm4%#9kXq6apG0?){&9g_AfXPd@jH^i{Tlf?T0?#ObU>vOfQB!i^`JZ+C7SZDQtBt;w`msgWy9eL1yytF!74_HYUPRT#FtTC>d2nzos$a;_4@mjpx&}Q;2_Kt>p9kT=W-yP?!@?wiM_}y)&63VN%3<_h^q{m8J*<mgVz)Z?vBtnz*2k+RQTl<<z5nAcl+Iy;};v?RS!{_>9VMKGIutZTQFbE_s2{77%^yf#^WGcA1_u!l#vbAE6lObi=i|bfE;gWd2ri1LjA)+r%{hrj~{$1!wg`@ZW9U8NexU4@r`H*r%61r{{uSgZ#{t-ex!@i6Rm^;LzzItUQ2N<>0U_Y&PlS#pU+eG3ZwtcEeNfUt278&Dqfj5?v8u_fkp!-t<R>RFw2)?4@;mqb*hIeD06)d0IA8P<zUYM;Rb=$P^U?<b3->uvBby`D!kH6M|M_YWQHFHML7;Gd9@Ev&-!AM=Kf2N&jqi3Im})vRB>*&=ypg#_@27uP2|NV<P4L-b>axxN%mmQ^ETp&YKi)wGPpQ%`yae1mH?>I#6xcM1Xp{`f5|O$*V$zh@+Z}>6E`MeP~TGW}G}q`tlqvchp#MGw`%bgOy~frO&}@iQ4>>hQtsxP@$MTN)*$b0^aKCp5a3FU!{|P*uBPaVN;fWhj^r$Byyn{pvWlS-xT+B&kjYrTq7DTB7Y0YX$OlY6cP`i_V3Igk2k(sKVn6Qrzdkh-%gS<Hp(%}91DN{-?F|s_-5>v(unR1Jmp{k0K>-9wh_&E3c$HIJ(bf!7sY%W2Iv;KdeI%a`HpF^-Fjg9XQ|@4dOZjoa3&kk#h7IH&_VBL3;8nLeq1-r9DM(0D`K57*2|HRJ<4F^AApq=I7Wn0tM(bk1<XMp2R63Tb{KLPrZqb)zo`cbvowSl5b%dS9oK8;$=$8CT}VSfD{phxD!2f%u@CvlaaTE)2e!nT8SHnF^e-f-X{nz{B%nZog&|FktjhWNzmIk0bdhda$`I<&o(SAM&vhvzx#9wna!T<rXgS32(jn&8yi{-LG4wmlS@Q#h$Iy-0@36Vf5|GcA2Rv&yi>5{L$A<nf+t0W-7H48gx(l85Wy6j6VYF7enz3Uuz%q10II5R=UY@{aNGw8wBP%c<<YxWszFGzc3g}1XvNqy*Zs5gC4`tj4K$m))Y;Q97yj249929BMOeONlnJ)e@2~F`SM=_u-_$l#TTO3J06o91w1&?<KJdX?87@sZ{ur1^dq@49~VmpaVeS0q2PmW0`$Q_1W4f*FIOl`7x^r%#oBLIdSE(&oDB0Q>0FI;i}QvY5+JOww)n0QJqrF1>c-)?r)zje91q+a74Pwa7mn0+5UtBF5$keVs}R|V`Y-TL^YqB20shQV4hv0u4NU?IShv5iK+CGb@pNAeRrJdivkMI)1h6#?+(D0OQx7DN0utR$&_7z(~XYMZ5dN7}3I;k}fM$f>NMwqYrmp(MJ<!8_YjO(NtG5<kelOFqSzCQpcKeQ9j75ke*!3$7$2BGcLx?HO-Z{18p0{)HA%G{6Wm+2T5E(mx7v4;>|<z=w%ldmTZ({zB?eQi=;CBEm2aYCIOGfbPr3P|R6q>Eiw_f$*AfQIW}L{#2~*kMcvaDG67>v~S{Na#>ZeHW@}Bq{MP-+ukw1%hHz`BoJM`tLseWeo(5IdLTrZm_#NZiXuR8FqQH_w~nzhUz*NpMZ=DP$BcFW$51nJruD2*EzEQ`>S#z7Q9w%BM1t{6Z|8bV?W6QI8ni6LIBBF$Lh{Y>b5r=$Ci_aT1kXv>;y|QNLhov|fz-Gy@lbNQ22p}Bl;*pnupXjGx<_fP$YT><tW~e$d_*<JB4`APGE94jB;zq2*9Sk7sc$il>@+NSGH$~*KZ!$(Q1_EF8ma8+TFGJCvk~Rc2C}`;fk<2oFG$81Qn=f?WQ^;DPZqMPn-Ww3Q5;M1)FXI5NCDc$byT+6tGrYFTdVN61o7@mMI46DZ_jf@zGXn=+6fgUDto1E=CS86fVzg-``6wFL1^yTH`)-pT)FZ(#!2G36G7NC^GS7PaAp^d(M#)6*~BD15*K}lglOo=L#I&@R_bNQ>w)6tdXUuK?s|*x>Y>)vGetf~X{jgzHCj+1PfxA+)XK6Ef1tS%J*bN4d0;Cywj;}omB#+xYwx+@3mf3_84d#dEGx3y`^GgthkOO(rx2;nUk!dS)Ntm^&{c=T8$SS<Hmp#HN-1$!{zHxBVA;P+KJ{v3ov6Yhes?|%infY~ZaCqUB$}0B2DS+~b<&}FBdN2nIJCu-Jx_t9>{Y}vMIxk@bk=$<CkWjm1D+f@j#&_q&{Z8OzIVoq7nZJ;)<dR~@?Uy#8qoBg16#b7NYo&xDd)x=1f%@R!d`dl6Vt9H!T*V45s&|IPI|)lpOYz<vay?=8mW!(LGs1{KVZq$*^yu%klh2zJu5xzKPzxx>d9?pc;Bl30W~ltL!`!N|Jw1L8s)!Ibn<_>u*>tlPFKQd`WpfxI{aN;7}bg63o#*&sUq+44Tw&w*F}Z?Ja~S<N@o)t&WeoIn6al96vAX=jbiTbd!VVYSFx)KGU+le0E05V@?<gBr`+fZ^<*ug6VaX37336MfXf(z#Nreea`<pe;Fj+&=;f)3z9AvsU+3Eo=8>I0mO*KmrsY?3NWS<3f*&(AdV@8~%0)QfA$;c5h=`EUMiVL|fFqy9%a+#%V#ftTI)BQZ7g%uhFngXv*D5vh8ISG;Deykbw*t*{5dQw84h#=p)NMZT{kmkx*|JuR--7O3B>@lso>|EjkHTg(Rh+P;(J)yVvBLoqe<fV9Or;?d9KB`!LuFCu3WQv5#`v;7$_veT3|k}G0>hWLA5tPgQ^<u3>=lp}#Da($&b7nM2MnzOK7zK>_3*w57TYSxWsYPOe2MXLg{c7pVj!>$%vI8vrttQ*t^gLrs2YnWm{&Zm4+ZujLs^S7&f5A#aOLCRy<S$6V&gT2d2?vd+tA;@4R}R#hLV86&)L&YW$)r}cdpcN#!g8p&nY}bShIW$l^qu?tPGI9l7FlL9G3V<WFhv{KlPvPlU;(xg%Z~7d2JR%V@h<3Z`)4=?^9GNzq2=!eaEBpDu4f|j0Ld#51KHF<o-AxU5RLX@;bw5O8yem(c==x50;P((pk{ReOfu*KiFtZ7x6D4X!GrZaSBoos)c|MCR&UgqQb`thMwoN*DJn|PHH&PENc-Q+<8dW*AD`dfGTN`M4!cOr)4z+l_3N}`jSb)Ss=+8xs*1Ry@#ea34f*&7_~=I9Hvj0Z$sE3;*{q+5XVUoPlGXBmzhYimDd+Sw*K3|!m1{bXs}`Arre;?;5cNKQ`a6mA0OI83ib;v!Lr|ajCA!L5dg5Ubirc5&4MCo>4k-yw30r6NX@VSC>V4`)GP0R*}o})3<G$-?~HRz^S1^Ndg5QeRm<(GkJ%~ZjWjJM9b-%!aUM*7cAd+Fa!jF$E;zXA@C&N0KQm_FZJJ_*8l1sT;WEH6pzD^03}7`&_<M!LMW0o#OvT~IhEH<DjEXYBNX=%&ce*imF0-$8Dd+(>bjk2;CKlXj+(F?Ea5N~bUy<~h;+GgQNV<JoL|__qC!2mF@5X*IAejjGnREo>d_5hICrH-bpH5(pw!$w^B59KL2)KyLKlf*QRwmff6QD<MfftQFU(Cf~8tikDc~QolXf3fVM-n<S`7?l`MC#U1uJ0ld>>SzYmjGvC^N2rbgLe)kF*gaWxL1pxUFx>6*J4;+P<FdJ-G$bABE*ims%6(qhhr*7ouYJKal)<d`8VbX__rrIt%2G}TCZKR*wK8ABhb8LkB%jDMdZvMfKQ5zr|aPWe~t-Et6(&?NypB*Pzy#3s{{Q2!&~XCHpmW?)PWkfq^oczb<j>)=onzHSpO|Vz=htQ1;|)#5k2r#oH77%Pn1hA%EFgV5y`H7YC`J0_Yh3Y&S5ln)G~k?L{e)Tetsv%Ki+|XvUWGALFZGYsqYn~NX*&XKNpHPI6WxMldO7@z^1lUz$Av<icm%{WK!9oYH0rRA(xXdc)>AK^CDu~=-bWY=NU3gZW9xN!dqeH2to#qplTqM7nNW%jN)Px@q4Z3`ZX=#nJi_c(^fVgTmCFr)G6*uBEJyrm&3g!EMOC|sxL6HQ$uQY4}jQf<Tul#6&ZzND<iHUS8t^xy9sBg2cjo!wL*M2uNSi0GexlZ%3d83PX$E^{U}-F;{Y>R=R#1u%05U`Gr&|mH&HnL5+8<QTSx7FOJ*+qCEAO2__cEEX|FZcPgtVSTxe8}o#DV|-DkSc9`=PZ?YFRhX4WUHtc&!+;p%xvq+^=JW4KaXr}~6I8JVi{x)q75(x580VEwI(be%{mWUm1jwN6SUgzC6r)~}7@!b*}Z4PRjrRJwqa9lh6p>>lEt;9L_^unNmgkZ+hGQeLTfTHxk8HO`s4SL~F;r&(Y=so^Canufc>G>bLyYfEDX@jX~SJmSBXvNrYHz<X|3kBVCWOy){TJf;F7#Zp&J20WnL9w3U6bu8i6tmsmgx+Zzs5IHKisxK=L@Y2C~1tHu`jwbJNA>A{1i0z1Tc)V*fRXio7P>lUV3gkil223WAy=#E7FH!&s8+E~)LKBu*XIzr=s}4(Pyd>@>CZN+Rt;~t6G|ZlbqVgs^Ccd5ydXr>VB<kF`fxgD)>LntRD@VqSz*AwGVz4ZjT7~>|8&}6z>Qr&j0&daRdtw+#Wx^0w0SV+|%qb3FF-6}`uj5kT>G|Xj1X}!*R{1bJ<NX%{<tt-Tri6d}*4iSsuWXpjT0T8UTON3mnZES5CM6FgE}N<4%?e7AvZs7$Pau?ws)C}fq#|Qo*U~~gSyh)Bxyqinhj*qNg&htZLIT(<s}ldoXE|Qp5hHjHxHzNEp#q4zo3(&+5!xxw&lm7$B2Y>fsmu_iye?6k9%v@vyhA3&jwC$*-P?Zw&qM$K+@!Y=D}z=;*_~EK$Kfa2w971JzeHpc#@xqQzdG=plwX6qO<(!j<Zql=BBA8?*L?>J*lG$#KxLXgqLDzFehXW|7s|5L)^fmbP97U%f-cB_j0q{kavM{WfJs2XK!8aiIg?wUiKt8RP-W(a5q7`;2A%_NI~G<asBGeWzPpH(+g6JYrg(DOFR-P`YBWPunwyP1DvhV#5Y2ZkSj%e?i8^v6;IEgDQ@G;>)5Ly-^$xj-gi1vc+bFvx<@y(@^O`wU{&%t9h;)i;j8&8gxo?vvCqr_E(Nmnak};=TV|=#)UNoHMP}Cf2QRiU=idIA)U`LL)Ca=6oC(E3=q05Ogm-EJRVZgAV6~X|cw_b@eOl$jso}X@LN|r_NJW2{ma1h2d0*Z0xR*50hHD0WHOWwj;K?hn4oO*bv4P6#u{^zzC-bEzh2ko^`{*H$6(3441IKl%BK6~F{S@Y8mw+7Eam`LXtgJ8}(gZT$-e;F<W#JLn*dNlj!>facF$~j=wS*SOXvyMLe!as4^BFVZG8J((wjhT(b!RTCbO4VB1VW1=^XoB5!TeUG$CpgO>cjO~F_n5x;6MPLTqvxyP@c82}YPR~ZIv1h(2?)8O*UvTK`lq#r8o$|!d~pf(IV_N#7!bIKVRghJqdOs9>jA2zYTsr^WASi2j~>0*_8{)mP$QOC=)C^q`8i&{QURz-65bT{)c_0RJu>(7NWywDv3*c7`yOlQYq$OAK}o1IW1@zYG}%Ny?%$<fGe<ydB8!&`hSWd{VF;GaOd2*WP#H;8e94`e!4%B8v$2VsUlvA+G>wH81gW-gl(_Su0_p0w?21a&P5)ztx7vrPw8e|k?nua5@FX}OyrLX0IG5541fsi8OwB8bl<Q<(DB3h82+poU3H`HyjW*xIKQkXo78%I%a)gJg^8w)7f!p5~qkGorIx!fp>6y=pAx`HO5ME2Vn+=#DUZH^{dGPh5_+i;{Zck(oUe-s(z1f-S(Jvwx_7j2HzgO4kG+k^1ox#7o8agZZMvf+9GaJM}g(pDgwn>BkPC$4!je_S3vx`++onS_E`!=94v8&n)bFBXP`O09XNy9zvO>=ddT}(v`!<Y*bpxQ!TlJpWhxfQ)~8DN}2#4<6W3eV}-YK{R~giVTk!*`m?xl8VjnSm7%NAOa1%gZIM&b$7d9}?q1cEdH01dw;jcW9_8#RdYO)^<*&JH5r<Df{liK?~h_%h#+ccNK$qsv=NmcxhG@I8`@Fe!rRpVn48hswy$)w8o+<LOSr`lz!LwNW}O*q@#n+vJ*J~&^W2H*|*3H54r?_cQoEb;dT0Y(rrT!<L2fnTM-l`8x<K~F~K{Ymfl4JM%uU$Wj$a#a!3O8_Ou0J2M%u5XU&opp7%CfVrfSq^S8lw7HfySvv&635rI5!r(N{p(>wJ1=T5xZmpH;uN<suQHg~UMLWAfl#}Bk@+62L;i5SnS!|H9q81M&~%+oBdqKorkdN4-NP3$9V&RN!fUXV`C(h_a0yI}>&3M79KR)-=kg_owg*|Xb_x}D73XP@BXqC|F!Px!%(7t;pdToWpSo$7#Zb-**0sm5=;;&-ihU5pbMy9aAG$FFXggc|gcfjYqjn7jljmF(a)Bx{({<2w}=(F(D>qritX#>=szVcmJrd7BV8j63M4s%YnFY|<V<e+zm5su~A`0KHIz0d2u;64x`1US<Sn2AZ;JAi+5D8B5%E4lSy>kvcjXEV?cFY-lZ1`k#PU)`U;T-j}{-7yFNJ)XeAz?YHeDg5pE(j%WrLnm=amuQatR_@d~>6-0(A$NarT$^4In2*a3HElUmqtCWXQ+$kE7b&I==hJmTm^2c?5s%{;S?f*qO?0`t`HwI_TdjKl3<=b`(N+RnsEEoBvDHAwFBd#YCxyAq4p^Z2jVW=0)Wvh`N(^@8r<c(T_1Y4a2rbklNi;S8+E-W5CyU+-|IbfM!`J}m4(Onv@VhOU=0sFJp_+Wn3JFPwF(xjD6L@z}K4SY2GqXSzJXxtCt5XErrhmTU-5A*YW_PpcqXVeEa@CnoUIXN$^AICKK*35=>&WIyIQO1a+OLFna6lpM?estC#lUgY7lr`qT9xt8~N)iAQ>68{_<wOaeds-yBIsemEHw6XCKvgi-ar4Jo+`Z*=Ca&ndJk$1DXFL~taiGIJOAXqOfUXisUb}HmZoTE4@dp?jqA;93I~(ddHDiTqg^w6NMp(uJ1raEa3_)=#p#U<E{^%BL%*ta{VKqtEJG&jZa8lo|r+IzYt^##hDALpnqeA3Sm<yKGU}^Z9w9lQ7uZ7S98qA>uMUu7S9yC05#zEppcc2AH65qra5wjM_kcLp{EG)T|VJ3Qg1Sg$ECS~!@RK4ENUTiMc8PKi`wXQ^Mz_s%9k<i_8Kng`{o2ij-e<LPxc2^Usk^^+asUhp)O7U~x#L>pJT{OF-x`6tVmX78NK^2KFO6xEHD;i!wj2uxc<4hK1XePC4MhwRWo`+#h6QZ=*(Fl>bm0xLwFRUpVMp%+~U0LE%)1$TL88t|zP+DXI4p-vnu<0nuc81aBfL-g|e5aQQ4Ro;;-prgXlxx<w4eA0?cyTzb!X{nY{!_A3qXmTyOQ_nEN^PQQPTNb(g)lKh<}liV2!lWideJp~oyYOi7ZqenRkLF&J<{_ELN`UQrlb4n(BBRPjWKZS5Czev7;FUFo*uKmlZ77A{p=A)u6*-^G=F_Zv*9$F{3oKkuG3wrkp*}G;3f37q-IbtDkx5I(W1nx{D@~kb53FnZ?#PD4pc@oHiK0*G)2wLDWV}z`c1RxLV16f;!$Ki;$|DKaUxn(ZF(;bR@^=z7fLVh8)Yh_pjnjRsI!ZSXUdFz$y$TBduIujrgGuR0AB6)pKJRVpDK2EJ}HXE9w#9Cu?S+*+}J~bcrr_(w<Bx^1P>)(;z!PD(Q8nN4QJ}=uaUW8J!o7kSohVF395W{=yb5$puq$;qfpPkQ~A^8t!vIll`4?CZZ-xNcl&qz5aO})s3c@rZxbSPe#FONeYjhqos7YJ>}*VwIx~ZfWlccW%HCn!%-7`m@Y`j%4hrKJ5O`k8t`m!*bEfm4R}I{ak!@~U$bYTLCf2K-Sv7%gC+Q{m^fZo=B0RO<oF1K!&VYe+jPmK`E5lD8LO~WhD)wDGqBE~l=H@>!WAvC}=wNr05%CoxvX0p53NJSvyJKRVO*d*{hn_9#tvCgmq_fac`fE;X<!1okmwD8wk?k+wkKoP|St4?t0EKIC(%iVg{hcN?_B_Yi6RcpSoQLz1{TqSk&<)!Q;>&+jglO2>W?xK<6dom74_Px<hfqc0DEPa6Z=@)w{^ag366Ppu!S<-g^|MoytMz6!69qc}I$wnBt&FS@3$O&X_t;%%q(LdPW-1kaF2a96>?MP5UpWNH#05EXdC`gXQakSPyKbD#jO?{PbDe>6DmSo$v$3!cS!jqsHX{kwNZt>Ohde_0HDxkU-g@kh+;qakc?4D5{%`DQkr#r&cjZgx8>U+5uN&+u8gjUilPKKjyBTCtzNu7>0`H3+n@gwGpD@Oa&FEX6p!yFl-NmzhqU&E_Az@iqrK#L1s=*9dsaan&SRRqCvEt!5%@CYh<H8Fp!3qOt<-P|+x0|r&RCLyvuyYN2=kVvYJ;s{<i?_$-w++W4Tt#FE)_7MJU7XNlPGjC1?!ce}-wbM@1i6K_>~VTyWrwO13>Y}vb}_$0Jp_Z#aES*8-8&J0f%@Hy?8St}0K7s<!bDwr7UHwnaazgq?-L_6`LCOdk^zt7ql&!M_8&Hfg5T~L!ZEitJ9v)+!=r-Z@;ZM0SC@5{(!s~`g)u$=hV*pS1Cu?vZpX1W#YTyM6uP8pEbqvLye3Z$jj4e2DdceM%&!*l{x*AtfR8vE9F!;h=}y=KghA|Gl+=fQG$#O`rB*~s>R?vk%&kI1au?zoK8)Upu4cQ1pSrg|zTds*Cmv6o9UVO0@p2t)s7EP1!Fy>p;Ub0+S%Y89D=(moGIiL5pGG4*I?grPc_E3bJG`lZqQ67WiKQRwC{bm^LgOIfsns(y8DcQz;_bp1od{YIS?}0;Qa^|pOnKTw6i`63a#YiEx5CMu80Y?PcQ7JmsY;U5TdDw_+QUrv%o#F5DTJ$qCn3$p1Xr&{5O}X$VIDhN=m?ZCvJBhkx_C_x`Qb3b=7j+GhV>l;?)4P(^+kcUi~02V57sYF5zRh>E&Bb(g#hO2jAc{+C4Xb(^-RTV7fQs!y<1kG6bJB4lJ!8RUo!&8C8WDmyDDadf+4)7D-6yS=ch=l@w@|0Z7Qh-ar{D!AiDW@Vz9oC49gzd66o<8(NPoPe_6gbj`na7kY{ZSk_zuTZE*2&Fo7c9${#w`3JR{bi3eR&3Lof!w^P6&X-@ja<IemHX+Br*3f0e7tgVJOzLm2W&RV&@=<u!F`tHXde=;)0W#oY49XccW8BxOFYZ+Z|eNK)8%12xVUo#}%qw$A--y_Hl4}kJ5s3Lri)r274INuIFApswLp>IEcRIqXUGpQ9HAVO;80IpIMkO)HS>Iyo=KYDxVO`3ZxmS=*JdTW`F%h6S%v+E8JAW=H+*C`$O(M(_@w520FlHGksu#?b46EV<{K*)RdVZuG<J%wp64U%GD4+t`cTy(R<(oUWek{4#;M(E1ns^VS2Yn{m35{4!fZk%r2Bmz_2;qds)9hH&r46nY)RJL^LQ^`7R9HoSP^Scj@Mvwk#!4u?7930GThPi`1?oYqRKOkue%tJP>yE1&89ute|Uj)54mV2~M0XSkq_nQjOyffrJ)9yj&?n*7#%g(4@P?Fw0f2Q+qe4GUNHber_X{?lJKIOcc=j)w$i&CzYnFdXDevPAg$UY#Kz;DxnCo25Isfy;}o~?5OHnrF1LpNKHIbr^ri8OJV#9fdzOWxiEE;~_e3VQQUH_gNKnrN195K$lD^eV886S5H3xi{bKbI;4Xk4+n2)JzTHpd+WFjI1SI+{=1=s{+{e2KxA&1bC^zIxKxU;mg}swOm0?cq;qH`e&-I@1U3cNNfeNc&0rq2wu17ksp#g?ZTK;c-m>PkZ;s;8r5nDHSKA_1+U;$wjY@KYvyg~f}_T3@PHGhK59g12h4RLom|?Gi+4N(E?}HRIkH~VM7ynRqt@uMt+9OU`k6I~XYYfZeDR)>VK%njnG>BOvA=^t(BXU=H&5h7-i;4oAcw0UzJoC&mMZPHlMZ8>|LMr5X#nMDI23v=s;XFa{gnF>v>tA`)|1Su*y{d(hU|ZKx#vD1{N}Saj1gs`>7`XK@po_7(^b$0S`))Xul|zSOR_K(Q;)(!$_g{18E{rA^(-XD&`g1StdTMmj@(fLY=VTk;=UcK+D4$3ojk|0_GS*Q*2#*R1~zyoGl@$cp&W>6L)AvN*@aCYu=~xI*YMf3b?;5t-tNzYh5wteusoawen>a;jpMTY6|qeF6|voHgvLavdTx_Wk0$;xk_{f*LuM`oS)2G4zs0=dQZ&&4A}d_V)A%5-O}QQ2T$IasI^M~bYD5SX=8vRhBgbIzRCuo3r&~C0*)?iF0i2E$aiFwvW>k#I3!)g{<3-v=L|S`8Jkq5Z!CfXKNr~WfGLZw?I6iLAP{YFqt+`A{sSALeEL9Gz29o9>2X3zj<Ao=|H~AcgFS!aaPF>SL9vy^p>YON;ov3?DtrD@-d?+>Fipnhxg^>nifU{k1{A?nDmhkoMuhL{U?DZN;3-;jlUH7ueIVcq`X_pS|?n7K~Qn3mVNk7u!M#y*>S@1`7+?KIeTkvTj=BLBf4`|jf*IzbT$`w%Z?qd(;4^gA&UA7a4Ai=?|nIBTS9Fm~%>GP_|1iOMQw*pm1<&d&2LOTn20>D}GjKFZxePK3Kz82|X>pDwcJu^4Np@BHc!oRGxqmGqB2!ACSeO(w!8vHUNm)I1Qk5=beDs5j_d*uG9sX$2v0*QTzeDYnjg7(;e_P9LJ9<>|Kl0f|bSrOVoCz|K;I!)}+H(>dj3*_UN+Nf%6N-~6ltQRJ1*h~x$C$m39l2xzaH3LE=b;!w1mE538+PBEiPXWgYF$f7{QZ*Q$Y(V*WfICl$z!Tv?U=g$j?G4{vcd2v^!rr*xrA*6Ew0T%C=h*~pay-LCn0a!7zIj+~XQu2@$hsNtI0=#1zQ`ozA>F8lf=@ukf>7T7Do8)`sc@j?u_}rp36BR*KtJB!zH)k7%s>W0Uer5lVDiv$r|dEu5tMX;&@h!Xr@Rt^J#MGP3Ytex(q;bL`1iA<X+O&svTPZ{Me^oT{)mC3SLewXu_mC>pjPifw9f+O2tMy51(?*;V6P`tFkd{;1%iV6sSe9bp~JaP;d4MQnn)vzrv6EaSp3x>sduFw1yJ%EA@<ysx7@J>eL-uD7V)~VoIgS@49;o!!y4gXl8%H?iSu))wwhzpsZOZ5=BGKrWA2&@5SDs|mc#0~-*$7sc9>E0j5~Gd!E(J>IPoA=&C9Y=*?PWi^^(i{Z!~j*PX4Laz@*xKCQ7Y=*k(4HQ@!XzVR_+lySAJDZ-HpV&S!dZ8H3DNk|Uy5^Hth#l}NePqVMc#$+qF5)$qAVzEZS=5?6(@^Q}mR>5&(hSD2odR{0@7TALsfC#IDlqxK<O?!u-|@g!D%JXR{(0st3LAQ?EvJ0$<-K>QsDet0?F?fNTgfiB*^pJ$ro>2;>|4nfM0ez(;@5|`2t25L{STMKe}4>i{-wGJDGX^fuFnPP3ICb?BdzB4B>vst5B#yp%uji?#d4HXZ&zj&O+wGND9V6+{z3#}xvbHgue@scG3&d-C7OsEfb!|Bd|WUQ0U%%km#qxY33H38sK`aX_V#N|Oo9X~`m@;0|8k_^ez@W)4NTgb-O;OrX#5+^1(m}2lE^%G-m=7+Zd$@gv7$!R3S8^-NtP#pXMjdc@yasz-*U!duuc-elz?8*z2GRb%QEEYM8q($|}AOsK9XdlEC0m@3?4KFZrbHI~=5nUJ<;otYM-fn$W*WP<m(<T3!sqs8TkcbFLl2SG)Q<8k6&`^Qk64C(C0MY=T&xg*88UqwM9h3H)2l8$3!p^hXDk&<V%*70arhk!8%Cwzl;?P*i+v`1-c$|-jE^Eam)v++jxEQ4m>bA<gv+B90T8}CT<K)@rw&P#-2)PoCcic^%r|Z+I^J71FJyn%4fuN6}M_JRSS8Sp@O2<eqyp4Bk_V#%{d6J4%v*~TIR57pj>`!25*v2^ilnx4LCXX_Ev&I+Kc6d;s82xC(Pb~y>0RfZ)It=}>Uv7;U6|a77f4hTH$d8b`LPcjl;%Oc12$r)6XnvX?;Z);9b73z{ZaQL>*DR}C^JsPL&U|{R%rNWP{!sUiLKdx6#TK=wYc;#D>RnZD>eZ`%5&V&eYTcXY!nzx)Dl6+0?#Ta-p+NHEkP(Cti6FGPSznmnzU!i_3F%hHpkUTpRv(BO_e~$O?UP^J+G|mtq?HOWhdVa?^2t%#+N3<(>W#8wQ(UjF!mOkf(`sNV<%u4W_t>uqso0Y>;GqE;(coMESIq`K7OITq^pSvQcqVK5^oYpF1Ll~^laUFnHkf=*pCr*HZSwgf{sbUd#hP;kF`yXN0Ib4pBch<i<%NY^7+_k_G`SND*<Bf9Tv*xL!aS$@0|a-@03v}|x;FQpVC<|YGbv|vvq~nE0_qO_CC<U~r#!~Pb%NAN5Qu)nk03N&C0lGzG&&M>U}>3i!k@4EkMsHe#E>Yo*~Y|&!=H{jl7Qwvn)k403TS@UBZL>E@3}A@Sp7STSz3LwCI^C5UlJs<=^#k*wa$*)TD%Ow&GWqK)gwoq_{KkTZ*Q-)FIv^F=KN0N4w>5c0S~UYaI4-a_iP(!mqEe-?fCF2xE)>aeKQ$dZ6S=lwX<uHnGPpwW}8)Jty&AKcu6jOE(0qv+LDBJf8^j+tE_cuvID(RpXB{~8`H6_x#3@i6~ER12BT$lZyJTYZT!^cw<YxWN0c*Q>QTyI_BY~xd`<rvGNl~GLXKxfN|V=;@&^Lp=jplKOh!t~O2`=gZ<8n7!^Q@rVUB>t@>*FJHmPko2FbEXbx|$xSv6&Qlviw}Q15Q}-XE`tS&>LulWNKwW*nd|W*f~9eEcRL>j__z0*s2Rq!_xn0swO`02m@95{d)@aYUR(QJnmg%edxH8apI)*iRbP@pl7Mfi|ApuLCMN+SmC#`Eo9Y-MH!MwCisZqQdxq8Jj#fxUF1gHyW=ksdnUTS9eocvM&)D<+IV%m#g^i@2S&YUxaDVRcCY708(pZd`4urD83Rx0hVo^^kx>`x}&C|jlxvgL#I&Gyu*pRgP*Z>d9AETJ-yZ@kW!HoEOVtO5@ZSV^>z+fz8}STuTBVWgEQcisD9GwySfru5jcLS*i<^0!gy#k^YB|L68LXyHyW@JcFInGavK(_h<fKtuz~b}BG=s5*7=ch$<E6jN~9ur)pnOng*y(RY(VXz>tu-4XHd{O(9w{>h_h9P4$aZXm~2snMe!Dg0Cb;`bBn}&$!OX1KT7s7IMHRmzCrL-B`>syXfdTi#)K#$SPf#KtZK91iT}oW+e07MP;2!1C2x4JcSbM13Uc4YOzyLZIta!!({<t^d6Y1TF@=>K=FA*@3L(ULC@CvfF*r*VPBv9&&_<A2+AnSRT~6qh`Rz5ECSN3RX?I}seeq<bL<A9Bv5Wa({~-5s`eZbD)T<rH@Wn-aJk-I2ozRN*vCDSehps-8yj+5RCIjyNG!tnRiRgmeyA}B;@6SHZ<wX;C$ETt`&;o{`RPB_N%xeU$%EizF4;7roI&Viw2IY!3_o`C9Sa&?Kd0!LOv^Z&iU1G-<OR4NJIAZ9HgGBqJGDKU#MaZ03=35kiGS{t|>U^0rxEi93$JSBkhBXocpNIb8hi`iyVpazUG5OX9jh~hU>piG5ZmVu>cM*cp)k1ATCK=(J#?)zr7S}5dTt&RI;Qv$Op<xwsI<{6zJD!KT;+V59)?W~rHEY$^rr%(s{|Q+FH(VC*6horf+~X$U;Zjf`8M&0MF5F5Fqr#Imnk^6#-zYUTboyX5b-}<V9HV7nPkE@YjEc~py!I+`3hfD2oy_Bk38$JTBYB0C{sUso<HIOa=n^<Xfh9}M*|I{!ZpubmV1haN#U#Uw8;bPl;0yF0|J%N4uU9K;UhU0eMY;J$!1?!A%o$KhtGbi1Uj$QvrP^nUDK&J-7N`lLz&$Y-hzBbp?P7`H({pnjV-}zrPjl$Dokyegb}0l<{8f+3u5J^ch0Cv^qUL3ke#`8(6I8beTNE?fsM;Dc8IofXI=RU4s<6B{>bwd~CwTVIsoiy~CdN6lOYqN6wseA9DXd-1h}$??*!1yl5>Wl)p%q2QK<f*cgA>aa3BWj9DII1y7-BK{HVQ)n@l$y!-=2m5d(WLA+|GQ(183ZnuwRu(EuMiL;IbEbMAQh_@==M60r3aW@yt><w!<;>EuzUN#N9Gq>ywn2|BsTPF<WaS4tQW#4bSC~NhS-dz>rHyBw#Jyv0%<FOVz)RogM4B<~YQqLc56CwRE-A-(dg@<``czhiVDJHUtSDmvre9(|?deABdl*p)?So19@6M2n!@yBmFzmAsp}d*AxePJC^b=+&#}<3^GO*0T=d@b}}~#pQ)`<pJXX#iVCHTgcGQQD~^4ufh5-Ng+``>_^2^=6P(%?#yuY#5UrEIxD&1Q@~svCyUai^Cg_qr^g*BTRX5Ry54Dc7k@AG!?s1iKM^Mjtdln=q8iSu##9JLUoNFZUU)133f@APT=}<D0@mY}z_sH!H!~CWh>iZp4E3ar-Od=<BxTd%x3s&D+ZMK_SCUF`4zKdz<0=!tF<Us)<mQ!Pr%!#st16FH=C}T4=B?=fxYk%yLhmX|X2p(oAI1%IOwuIwT*_;eR2;QADr=Y~J(HdC-!&SiTE~J<m&+z+?g`b0b4wH3oeo1eU60>?AfmrmyG2+_pa^CHzOCr+!bd2&4bWuMsLV{f%7pvg8+obj6y&{9`Yy3Zo8yy->@sV#p-&?iuJOtNb%559+HZQC1Z`6=v_#$8zOLf73DsdwH%x~e6cj0p7m%U)M_T$=^`lc3kXi0~qaO6Dv$U5ZgT~)ljEA6t@fSOwV!2VZ`y0{}p^~?*>P$JkNBm|5VD$hu_qCEwO;{YzsEe!=t_27_u+CcOW%x?X0){Vj1Ho95fU37%?hJXmCnKy$N&wr;Y%n@fe`FK>nF%K(p?bFa}xg>^zj1TGb#~Q~hMAU~z3I7T?Y|Fk-iWdyJ9_!iy`~Yo26$ArvW3<`^jzkAMv2KnXqks?$a-esNX=22*MJ~{jWVZuBbtnOFO$W&z+lX^3s29;1C|<{aW<R#PVWIR>OKFleiSFd5(?Fe-I9*-89|<qwWXpolE5|~A#BW7S;P(yn%w~x5BrnCRsTMIMZH9jMS-)_vK{k>bjZWd+!k_{f(h>@2_l#^^us%PF);S<Do(wd=u*_)UfUg57IqryYQ=P;Qw$Xe~;)`rf&FB<sC#bC0A)%JYsgVRl-U~vB5)I^or{chmg!>>*=Xg^gaRWSQL1!<BGeD%$y>?pWNne^VCM`Fu;W&fKLx1GmS5<4i`pjrTq0Rw#z`!j)k3W*ZZ;SQ<l>s{h)#YhUcW52@Aogx40*(kN&7PuHwhc6b(2Bg-di(AxxOQNP>NifP!7LVfkU7?Wcw%w12edI6T+Gxnp^JLPx7zNhrth5%cy=}n{KaH$_zyb$KN%Ry&9#g-TNzo~n4r|dv@anh0{ee|UOJ}s<rP#~F=9O!URS{sE(RW2A2MV)eLoFPhO3V(1{dD2wV<zd&F;bYiyhE$Tg>k`BF3NbN3XrsrBko=s)Y(<z!SD1;oFw+7KwyV$howbI)L(A$YcqGT143~Y(jxb%Pv??j=!dgh<dhGbS}oOEMIw=d%lyMfPVhwV)KJ?(l=lKbI10;^GbWUP6<+877L}p(E&q!?-ICjHUlA89eF0GgasztTpE3EkUInh$}_4MCs(Kh4Q{t57#cM~wRGD=JcN+cry*6RxP3QqPK(%b)j!i(^Srpo3)84nzN#8$#?pop0F0D*m<_b}8xNj@_$cykNGAuguka)5D;7iTMMs2Pg_z7mVtNb%{*~RofhPbZZW6vk$DFR5Bp0hk_$&JVACgtemw=bY9sgg?>V23_n6M@GQt(V*KzRkHHLpsIff<*VIj}py+>quh%W&$Ql9sov!~^fn%vHd`U7v|FVxB9;(8Q5-pdRpcA5n4zG05Brr(NliA>w4K**{{26X!THjflb-XPB+Zq{v@=C8i}(b($u1OX_;ea9tr8g9hBtvDl^H$q_<ih!|l8E?+bv3+9P3ir7cad`xt(I0OiT$sGtf?!Q4cVZP_MYRnItgW2pU`70FxGw-&{{`*x-cUV6xM~Z$AI6Gi^r$dDCh{6Z?Wy&sH2{RXICi0H3V>-g!%KIV@1RYqTWY=kWNV^*WYPkYlH!98R8!?|!pB_eRRxwq{<uD4P!Jmm^=O2^z{z^6Rg(0>ByTo?7KpM1s7o-0C-UH@h`7|<8zy~=(?()mTEc--=;GRP-<YXA2=OE|kkP<0_w71R7cHx_(W#knXTP>w>)#!b<$E7)f^z=-E!$Vb=JNo16Y;V#>Z>|!iy%*@yS?4sG|Hzi{T#pB^K#B=As*+8wn3Hb%@hu9AIod~OLVy`8%8{0~*^qSD!6u~_`*0ReP1TmEZpDXrxxWeuWt+io^l$|MkeMCyh8cg({qcI(e`@W{g9^R?>YvVd5~#p!L~B?RpZjjz(V7^h<(;U~%L6zBy9?vxd>MEU!?!_&E*CmjF3%Qzao(vIs5KQ?jDylTLw}F#mzVHuBMPlw#7?V3@cH7e>+l@Ii`lFU_TE1AE@8E$tgt7D?!$QUIU1Xv-%TZrk$|7Yd_5~L>vo%en$$ldjt4!=)3wsSoDwBM+W)%*mH4R8P}``qs#Qcumugu+OR0%+g#cQ^p(L(=;lje(ZU?Hb^WOT?#nK<ANCi6k?yCoEYgdSSe1}`0LREcLhQ!fgVVhZp9MLY=LY3?{L$lAa61*Fy3pe%)z<rW}iZxXNGt~_%M2x`d&a~j$cSTecdS3-C6~pz8%ZlT^xhd@n=|Wl-kt7wzkR_jAohd*c{ac>;AcZuBQ+02+xpCGn56F$;{g<4qj_qbxCOvt?9v~~RNwU_{##q6YEt{aljVLc`fDLGv+bYD7C1&CcWG+$+8Vx`M(L~e|f0ON$bdEt_nH~fI&R%tYe<uv^Cr%NR3TJp*B|Ut2Vy50Uf<&orr!#-Ui@}0tm>tLazBA}~<-1VA?<qSrA2OKFor24kLqP2%l-9KpD!=-}@SFTgR9?Y&Mi>k^A2VX7y*p546Q9^H08FgSRSX}_hRa?I#yx#^yWev6LjoyvyF(wWw`x!a;1;FY)5G{nf9hy2G9#*k_=Y&-WCmz*f6SrPV=>5g>a>Ip$;mo?GEm1`39;@4WKn5ZY8&iBh3Eq~mGYfD^=9b>${^W9G<6EUIE>^Ude=1@RKHLTu@yRycS7x5oRvS8cDH@us%E|)liJ7*J4g8!bPgDU<Mr`abg06CsI8SRcUAN0)*Y)@{R|+p7fH9IcMIl1<>DIP@Fsxw0N#2b$%5~1e};HgE9C&0CrIJd^LO9PRqzlBxsIZ5(fpxWg3}*V5?rd|9~@8cJ8t<6L(7mJGrr19Y4+8fMc$g{GHr+<x_^g<ir@q{Ax$iip;-eP{K^JyGK~{uQvNA~VeC}6J4kkrke{Ypqd3=Th7D7nI_cye_1pn{f1%aU0#QRLr9BjOc$bjtMQW)yyy(#S=@G)(TOXcQ+E>EtZR)lKGoqrB&P9;o)Jh6)1W~EHE7Eft8VrAt=+siszgFieLNe0L29e>|HzJi99eA6=0#}2RykN<L`X+NtBP-bjBMrptvD7Ph7f)Rr0v+LGa@6v5juC55WL$757;e5wpEPynUrkk!d)}f3cqBMZl$?oO%Zbag5+b#mRS{8#caHH7);H6rGkmJ2GnKp*1oZTQ9C1^$NTWBwIUYTR{;9`9f+!@QkQxl23SkxCc;XFrr6^I~R-9`k+@@*<&^Mlk9*LFGY(wK_OVhdR4a_&^AFt9W<&-5R9;S|Kuw1Z>p`Yu>;CCYpW}-Zi-e<9`fxs)XQh|%A`<vtlWz5ZBZ1q0Xn|!=H3DMn(AuHmgAH*2FjzS|ti%gsTzY}g*&k}eoVl60&S(0tRdu7c`cur;@o+^)2qtl8^VA_#Rrf>xW*WC75awNXO4?kOK{Mf;Ufd@X-!h#)=s9QxKDPB2G>MG>J?|^Cixc~+AfIYKp_{%o|xBJ>A2p5~nie(lX0-kdTR{-MwC&nv96Ja2EChD{Op`A~M(ZOU^TLBK4z*yz9I((#*vo=f1$PVQ|`Ku{>`Io{|@Oz$jV}m*@UuzRzqSMNr8VF;o!qmE}*Vx4ad<+tQyRf^HVXwc(kvP~XxX{PHH5Ho7!+Hzt6euh`y?k*9%dCXr3OxK)8^gH63NV|Va6lXAtQugMH8?0|OdGEFHp-q07{&bp@Bq)pc_NS@{_YNP)NWGQ2xsvHSa7$HaOD(JtQ`l*B*R~NbvF9Fn4=B+N_{UW#RQn;v+ji~&%uu#Dz2Zc+=S<%4onG^It=%^o;DknMNRY;)y?)^`1U|SV+j&5c~G6yZ-%@_22@?U3<(682y_8HyWOc|s!(Q+o1X0^Hi%nA+E*x$jYGNqVZfDcdT$8}snA)g(UW@WpkzV;t_&48GspM;Ko6P<A!r`k;0nO%mf9LczS#_VFJG6GX>EscU<rxlpG>GpKsme?l)k>BYg()5X{~gG%>m37nR){A!))k)FSIgN2~)yFVqV=^{dUrm<tBZXWSwaoRk>p%Y9|sPibbqbu|zT+V7Ms*(a#ySUb+dvQTE{#X>bjKaPN1rX&b0vHwaf~74Se8*v8@bQ6&3s6&Q1~H76^k8VbeZF%b&rApnzOBcXzpTjk76Lk+!t`ujwIWd~DDPJc+7xnvdS%-VDY{@zHz2I(`lu1Hu&NeJ52HJ~utRS(0;^9k^hPicSh>_wn4OHp6j&UFH(U5*{pV{9VD#$_-eW9iX);&qzmKkI_@h=edmfhL!bj}xVAUTCY~a3fj&1(1Jqe7u<Rd4Cyc3@)m4zC7fTf)HIfwaSvu@ME+gn`V5UsGBxjR0s_3(hQ?h?E2hntXx`Z@XmmEHRo$0A0rho1#zx}48Dqfkd9@zxgdks%DNd|YY)ZLLtsWWJe|vvCz4?pP|Q*)Cs-dB3C^S<(~>HlNkZ@0l}{0~WLb*8S`Nap;k6#ztT>Gr=tLv1QOh`}Apfq8d+4B81suvtj1cAPx&s8<!WZ4Bl5Lz7rWwU0s-iBxwiZGv>BKll!vu*~czP<`+Ov+#mta7Yyi5B{95?fnxFSJ{=$#l+5Qx&4GaA6XubrhXs2%6p^1#vYWQ2PcdAUQD&kGK3wHGq`;g-wvPeeh)$IXE7L<k?rO`cFknl&UXoKe7WqbOn4D5~6289N+I!YD%<#i}4~{I;M4P+6d?!1Hnltc+d+Yi8kLR1zRSLD%{noVH}BP7J^Sl8%L7qE?EJi_<eG_^S6@y&#HWYrBL!r&khj65TV^6k-~IWi?`-aYa~IC(;l*tOAa+y7~wD=$2LYR-vgvRJpa}HiR;Tp7WSvE!3}<hG*nAZ?u_1Fc<vgMmadau^{C@-a0i2=YSQlx&P<}rvv6f@)h-748ZtBO$%4%lEu<RtjgYZ1`#5x^Q(yf>vsRaRHI<2176;1T?S3`PdCc2s(b!)o+D_R0d8$3=}dZg;-e~96`)Vr`IJCLW>bKG0rGh8CqT>@^?l!i$;_<0X8?sqr`y`7q27AW97$KM7AWG|FlfRzmrZo3loOJW+c^L6ynt4Ny8y-nGcW-j+9F(SvF{w@%95PE2h3tO?q32wGT^vrZ)2k{o8wMw_NV6Sfv?csG%P2^cjaz{qa|T{!7)6kmCZO1_yL&j4NIDO64!HdGpRmcyS_lEn;H{_$20Eft^oCX1qv(TU-N{tVjIx$^p5F$IE_q`PF6dYIck}?#O5SVYc(jZOdJ^c=DPD}hffyHhC8mOLA4Y9FegC&QWlkj_0GrMsA9Taq1q{2*BS|4%eVb1#w5Z8EK$9cn2eKC0EUlvdkzi9>$8B)G41mRRN=gJA-f>zqjm=Q1hkYu32!`siMLjmDLQI84Up^dsbvyLM0^odsHO6LMv6>8GX7t=h>`CIk1z!aK`k8S?+bhH(_Gf}Qde5C6`T+Dz|dC`9}$Ky0l2FnOm$=Q71z7O!mvVjxOau=aHo@Az)>xIm`gU=?Tp^TX7=837UXC&u+cn8VynOAN^z#e@p$ys9N;owNa|6LZK3r4+{F16a`2sQO51X;!fP4NWclgBl@Vt>J6G&@2%!oAXwSwF0gEwmo~&a(eJxSZ%&w+W7VSP^Xq5q?OH!!LJWGQpBEDitze#}QJnnh|n9(EPMva?{zZx`VxA&1k&F-G~7?$BXg2(pJ=Td<^Ht`|Y2~<Bt$aR}#)}LrYQ16IulxA;F-DBxanlfNE%Zz4qWDHc`J5BqzF^HLgiXXBKwnCNytWjX9&u`tM`-Z>PXl6up1w-0QUdhtPzli>cQ+=xKHeYub{D~-VUv78|V9cfXQ7*8CEPzKelbX_kMAtfhm~i2wPsr3Jr~f!2X763yoY+@Cyo3#~%{ikC1sBHs=0%5-D;x=-&bzK2Khae=8*PpyhA^n!;HJ#rKreO94-m5i-=K1;q8Qe8A655C43`aWbNfT6O{8(y4F&4AD^7aUjBvmRE(^enuA8b`3_~zAqp?G%4^*KFvU)R1zCiewGLUEU;EXhE;#CA0*SiK37caeF#|mBrvI|M`!mRWc^E*FsdIA*t(y`UEkjel|ljpx@@IZ#FW1lBB6NRO9f5laqBUsG<TnfA5++6A?zgH(FiZ`;bc<2_7HfuA5xV-S{U}$aMemx-M5I$B(0<cup@*199iM}l*k1|QVRx;Usb}#N^10glJUN6%)>F&%~u-9?3k{3^KSO=`p+yb#*;?&=(UB7`B8tUVT(w4WJqzm>XKGW<0X)m!yFEPn3)s>d6e`7M7b%}ZKEgH)_C}F(Cf1X3t)sqsy2}9T?Kf@P~s5jkbfRTAeTU3SR_N9pj5%87|!D!<UGq1ID5v%lzA><rV%vH<{J45V=LV9I-!38eru@qh@IuXr@upC;j?!kx5kYYnMMT(8#!rEh+Sb4?1>f9#>Kv<FYD>wcx<rIfPA+<s(f_s8X(Awj^HY^|HP*=QjTC&C8=B;s=;1yIxYSo#=7e}Ha%B30&iRNyOmh6b^n<Zfuy9J?4$3@O{u6L;OFN^NzyBV?R@`!_gj5IsNQqz{A5UAdTplz;c3V~)Zke3i+T>MR(08DVZ?oU~aEH)VPha!8i-NlH<gys<xd{HniGAgQk<HtHN2mqC13Y+%-8P1rjGL4ngR%oiz<GnATgY5H3p_?zq^F;8%<Aw#Z9*_nOjNi3!2imgX^thhi2AmurF#Wsvksms68!*E{WgHthBlncg5Y(_+E(%U1_h=)e$zY$Fl$I2F5eLx`*S(nS;k5z7S^Az#?os_a@v<6tysZX$bA+yWLtz)2sT@$YQRV1bwA5PzR?Y>&W6lC%{(y_pz4twKmQpBVaBnmusMYAqshF*^yvSXnlj*qRs(zs$-8R`v(gz;;jyE2rMY`Rd4FS*5YibI`y^{(B2c0Yc`b<A&C<_Vnw-D<n($+{hy;2StfN$+1ZOQ%?!UF*F0I~9qNnEnBPnfLKL|fwljv&o$p*oc*8fXg3gelYL!Wu2{ma(sN=|O8Cio(^)IvE`=IZWz|+q()Kn$3-2vO96IJR#6oFmTimcSc2t2?|&%7PylMhwEcx;pntu+&-6l_d6b-9O|axRt-%KS)&H(se>JLpf>1+p?`;wureELLVey~D)nOcfo#==)}f7xsHdNUrU@B%fKGjysONW8#k^Id+xw8d59Q1Pw1)jAxO%%>_*}szj)bu{T689VDS34MPl-U(5fDbXS<f!>fRSiUs}C0c%UHT-Ql{D_L9bx~$lSDCG+cx-M37#szm3k>mlmG2ZHELnn(r4Wrl;GLX`?|TvjU5J8TO>_`{h%|)VFd|ao9dR+lR2e5xe3~Q5X)%>ne%O;FDqH^!bcHp+AHfj6vsL)jgPkq~CY2s<etGy$t%sBPfNAlH0m;xN|8p4b`T4lbbW(#MJicocM(I3y+x#gUcoq8~?ck1({2KvfMs^0C<LrF=f!o1z*Ok1|NGJ?fgV5hz$V<joLQY-yyK|FneTP4C5L(A=U+IaK@8qVHgi`L@5dyrVh%X4?}!@iC+tD3Yi7cCC&pRP-AgRFg71l07()_Y7Y&8j|IF31H8OoCjUGebt_}GXM*YZK|s!MX_5dT;SUmeHU(1@K$Rh~d;!a^&@O(Go^QHkA%@h{jShdz$q|nhSSoqh`sf)*9<5-eU_A_%9*H&N&370J?9pOYYuC<w)c2>Drbc#ah999ibtI0#1t6LK6_svsLn%wbxK1#&yJ@s0Llplc6kJR3w0I?ER~b-5IDIj$2QBfHnmr+l{6`6u_nENIexel8S14kIC>0l-d5IK}IE}=M3H?rKt*g$Y>_oom&jNg4ehx5vC>%-8q{3!v@w{k=!BQvMw-g4ppXNA9!2L7`>X1)-1#YN!-2eZ&&zP`tHX}y)CIn3#IwoE59Z}MF4H<H$fJr2}*`8aEmXLOar(#n_l3_n-gCtJ@?Njoj1w@$>4EtSNlciLn@K3(8pvi1?hj;?x)c>cXS-t=V+n`v`_!)qn`LHT1al#lUDHE0?re$dMI#X*}`qfG>@xf*zoIx?Z{B}m@Keb4Ju*-mNCD4Gs#2TbKxw54NGB-9Q9w>&dU_xzy>M!m7#8hA8)c%CcjFKhc<MhVb-CganXm+{WNy3?<4QDwoJQbl4GP5#W5@p%jnh9;Weioz9qojUJfrqQMmq%LxFHt>}?JOC*S3_?gHd!Jv;HarXK_PNW;sFzq>R_V*wt@-Xa51X#^baou1A!Uakdw!$_IDRieP1JxKr*O(jBeE)bMh$nw3Gf&s-MFH$uGto$KR|j|Jx@lS?xol5N(HgABRAl9@!OZjdM-qwR|UPx67!o01x*h|5kyV(7%G|7knLNF)1vFL=V7i(@YQ%w~&!OBn*+32n!@KiBkX;HKLRRQIiI9!Aml#*v!vG-ZLdKn;^Yb%vyZ=%DsQdk2oY1|GM%X%`KLbHap4$)OF|WS%|?$?xr&6i^@GbY}W?$B($2f=@g7`a13rgf94u%gYWDfqx{$9!`ChBscr1}rfAIl#9j88naw3pxBc@|D~t7lpk)jo!v8|iLAA>On}u-;7@WHU%Cr$jL_lXa>BBJW4(RzeR(F1IA<qg%Yik_Mj;YpRiMk)8t%`AtFNHqj163IjBZTY$T7xyElu}A5Ws_U(EmW{J?U{3c9C!qR1U3Z6PT3>#Xcm!0IG)ZjZfh|+M`P_$j7_3y<F$*SiC*tbe{&iZQUf(4s1p_tRcb8MSf{ZpEG#UPKIAmx$<<}Po!Y3sW}OX&lZni``EdNtLWQ+)5@ck6APW!>2niY$93)CzL~t~1Gs0wK8yy=RB)x7Ny@*VQb1onUOJ*7kYc1z#9u^Lk;gOujqb{8DkTef`E*d@;6Y5BKWIWUXAV@<40#w1e(BVQY06_uiz(H-eKxPUO7(f*n6fj?<@?e4sYk)x{lTp|UDF`A^EJq6liHil)0pj3Tswp>OIxYX{kgSi7i=_jxc@^-e;BwIz>R?KeQJ@3oweF!W`f0nXpI-hVUPE<n>-kz@^Urffy#DLOrhj~ze!Kpyb(iy|Kf7WkUaB`YZN~pj_lEhnZJU2%e?EWb&BadD<#%=L{HB_y+!`~#Kiz*Fv$^@&QyVvR%)>lv{f&1S@qIB7|MD&`U7J%|swXnyp?kj~W83CD)@|F8-?L>qE^O$DzI&<P|E!ML$(Y=ym#qKFp4iBqcz1_>>WGZV=xw<-wLOqgK?D>)A_Y-&O>TV$S?VEITlHEu@<9*|_dE~~1YyC{1Qsi^ut|w!_qOP|*R(SUJV2;yU}O$($)GV&F46!X&`Uq*<n+@a2(lE1g#$p4GLlIfYaFIFNGdWQy9qOZEI8wXDp)EqE(<V_(7-{1iUBB-Xo@PVf&)m@ca#ccxBXhI3Jz38RC;SXQGr1QfF=~C!^|53KoH3QBv1e{4*^)}0o!@wT+Q1}V88-a8{h!-Co<6>2@AMuJy3=WDzg$dCLlbL21%60hH4PBVbR7knzDc}76EDt0t}NqNV>AP%S47KhET8|KZZ(a<6wov@sm)E7YM*I0YQ*a7FiirmdEcR@FXmK&xTqXP=%z!f|hDr0<}zowP9(_yB!w9-?CM{y=v-=D2XRgl_-;43X>)4x5Df?Z5_~cY_?<FIvM-0DLO=eJ%!OMdkiNdF<Uyx8OOLKd*dSeN5suPb?Az^mUWs;6EZ7R3nQLg?ImBIw5~@ONs%vqvqe-Wx$mVSL`e}v*<I=c8Sfqt6@Y*UaEm4n6o?u`9`JJIbN}l!of)Qihf~@1sqScM=~!f88dp8Nl@XDNfiMzh_oY1Srq4cc;qq;kcXw?2xEUThRE8I4(^2BM=!%d;AVM68j7*U|zBIwLxD*PnYgdWRqHoj}3B}@zdoIo80(Fr{)Q{;j!D9>C8(%xMoQ%_ODP-3cIYEbv*nN45uC*oAtu$@SFHNZKkd-QbQY58w=<pMs-X{`=j8g25YmsSlkuYoRrN{iE=%vX!PdGbu`7Id<Fi4PD7oYAg64`%P+I+ZlQLxtfMTrHpj8irH5c{Xk>s@Wue0OD@vPZ|~77^EDwr%X?Tq|)cYt(}S3WNs{kzB7DowC=}tMT%ZaW!4Vt;@R5@sL@2cZs!gh7ZSSgmQH_EH<A_$3kT)npcQuP)`MlQnp5==yXwzC&kL9QKcl>WP?shBub(3g=45nB~b*y^ekB+2vVbrkdo29vQ^Y`c!A1o7$M<Yl<(M0+YNh|Wkh{MtIZLs<Uj4iDI4X4KU!&uBuZoU$FF=(-J+K=nwSzXM?a-jx>fdFrGM`zk}%R)K6#qXg(F$ta@jFm&*9DWiF)z<t*gsbHTo_(7p&(`KI7lxnC{BRy?(JQtLg1M|A)xV&f%~&{@7aTeezPLhV;>4xv0dok3t7!BrFr(jdH$FjCDxYpXk1>^0#*{qB?`gL4yiK!qh;41`;9)C4z(q5hxR;1`{GQh(urjfx(mj2n-++i6|5rFqk4l2|RcpIe2KmKmr32A_*kmph1L4)PO>y0)++>B19FYhyjEM4N#^A(Ii?RLYc4}@Bjx74kA2wAT2OO6rivNQv?7HQKW%{NED$=aKJ!+nRYY(c1LDi7G0{n+F%+dGyb*96>fdb{pND#>#|+X`POxtH9|FJ)%!@OrgsiLk!@tCLm~91_1)e|yzX}O*O;3h{REMpv*aXs+c}=6y_m^-DO}vJ0b0$c-&-42-vk+5fUaDbcT0|~zuRKG!v+hWKH?&I6d@0$tKAK2XjY3Tr4cZGT#cOA9f6e2&i~vor&*+py>U`s<ZBHET5flG8LoLF>b2gL0ky)uG-`<=y`IG9s(!uWH{`T#j0b_JXQ`#V9av%EtOb-Qp`kT!Y0inP)fh9=kk{TRq`j2NRZT>81>xauInVn1^@s*zl|l)WfntKBR3;OJcS?`KV+PwMC(~x@Hj_15kICBlcHByKb0S6*3H3VJ1q@vmG87%SIn)M^b$59j*0%>ND%7&u{Oov>$^@r%o#eTCP#|&u3C<y^>1CcJ=DcP<g<u@yTXzdE&f!vc{oG@ezAnXh#*kp6opVp(PBeZ?^=OiGLg$tu=|m^j8ZRHJ)pW6>FM?yWN9%-#s%7mmdm!wJSDtJ#7^jnE)HUkM%_N>|R~|&&?>kGrJ?{N$ilk>DwTUOhz(8H<FfjBfZ_$U6n%LUDu~%z~!%FWyeyC47o%YHbC%xsTL~D5ymj)X;jrH+(&wE>+rRo#EOpK0~V>GR~JWvLVR^83T(8TxsTYE>}Xn!f^k`j|I54(9@B4*ZSHU4WZkY$LA?6@81gBQoj$KxZSES3c!38(`H-sN_#4-}q<mSIc-1rUgWVnQtp^h{j12ZM1SjD*Amya26CrUD=65K%;I&MefigPLweLZm?yGUusqch3Wc)*>shcu8@w*2DMdE@t00^gw}#!J1IXc6pX&FP3`zal<dpJBSyWA~#4NoN87ICV((NP(Yd8$Lnh<rIhXS)b0Wdrk5|J|M<l1F2&anqL{bwEV&#wSkZ<J%~4PkGzu}WVFN@VLczmzbM3@!S7#6fkzw==8@9Q8P4o?oITsR5gj8c?Ab9157S^i0sMZV5`Gt3j%24U9rfPXsFOF2mlu6Vxc_A-fUuv;yGluNiWm4zbZMt&x@n`O}dq;Yy+W(}}F-C|mK#3v?+;cyTpWDRC^Gbc&rMY$WbVUDXqhh_0N!mL!Fr#9+>hUgHril_hYlQ0@UBi|ai;0n79M-9VEiv0BZoVahg5`|7%Gn#j0dYJa50`Gjd-+OaSxqyVCKK+RG*Zsz{OH(YJsb&kzOKjXxlh<aUW(_#ekk#T=`1ngS?1i6k=ogac<PNCHoJ}{l9Q}a_Z=AzMuUT~bka#au6(+koOqs#RBAOyG-y~D^&8!vQkPIrC%xN`^&0b2HQS@DXlmS}fnl5`iSyApU;YN;agX>y)JkWA+k>b1I4QX(XWKa#p_Xqv8y6Fj4c!YB;f%p?fyt}^z4^IrgV{Zn9#wr2%Ud2cPW^B)Jb-<S%-O%I9Sh^Jq56H+;6Tnv#iq!gmznphs#49*M@QbC_dPfDhWB7zL-b^JGH(|@!_?_9O4iKvxDNRqBhhix-fbMVtChIrl$Mxze<ES7Jr<}-)%VbI4zrr$;li}D{*rf5PvWSiopT(u(XiHkc^*dV$ax)Y`KZ43P%U~OV~&CzC3!HQ#53_>SsoD_4pA^c>9X8S2@Bn@^`q-L^IP0@HcG}se^x6uQ)kylUsT*`IY+aYDCt@FSYp++s5ZI1Cw0ri<JmpOL(&g(d&PV`jCId=EE_|zZaKR?`%gkt+>lxAMEZ$Rm|x;@w5xmijak8LWRJ>Tw=p$S_mwr#8w+M9nYx$}PsKdnPF1-DV=hEJXm{cYX4^T_yKeg^Ow$fVb9{->=sh}-`_+Nz*yd)|%>7lRwmL?0+o#T*+O|bH>Fspg$5lhtUEX$=bi#fYwb%NK`+a%QpSLiLjotW{YfCV$Q4vw8M4KJr1Aa@@?ITpdXY_sy^X?*kp&znmtp}D~YcA_)FYc~(s)HE|u`GYDK=JwQvr88;r#4+=_lbe2mIYz(<=Vbv5jcnbun1TL*g!Z3X^1=%j|37xT)%od)yo~F>+M93mv=#}r+N~Q1+r*9EF{Sui-qRfNnnI(>(1H3wa3oQvd5Vg7QU{Vc`KFrrE*$^<`<N!uVVv2@!%lRK;%JW!UB}YWWvL`(7ezE)uZ4bQM#1zb#PQf#mZ?$Nx=#xV;|<GGe)SYf#MZcN^-77$MN(YFnmPncK233%az17o?HH~PVzVx5(pt&Xk9?=DDDEq0tgTU1W|bU$(em4Rj+XK?#3=vrb(kFdGt+jjP6froRvh5I@;$JDMcx}4?)p7C3fPYp+p4I{_W3@l4R7QG>OvhFY;+^!==mL$yHRIPOprfH<<@9D6w+c9<p355pk`qZM_p0o(dxcc=(J^_!p5LyjVH@<F{_qshh8<MzB{pVlq`<ZLiwGG@1)}<Nl<Up2;`iWSoFMw=ZO>w2K<s(A!bb{q`F5v={sM4%?vuz2LIT+`QEJ5>@p!cW>F3tJJ0Hq7&*e!!AZ97FAK=*3ot>@C3NP(l{L&`9QB$flEYQMZR!F8m>z{NmF#13?soD<X|8P2*c`&2BY#+w9Xb+-?GNeR=4f$I;zw1ndby#kvY3|@q9+K+l97KVSq3|L|~fK%apK_4=)=R52yXzO>OFrkur{){-vW*YDQ#eE<6KHC~PcAS4m}$VqC|BAdbgV70kjphRrrd0^o#%!?E#nd^8;&6-*JzTM2YwQ6XtMoDUDjqw#Pg7L8*qw~0@k-1(?mW=^m3L#61U<0I?oB%N0wEMDr}!fUuW*<XNhFc?vyl_(y4i!fHZzTRV*kh8fuL!YkkbL9meMvc4sz`(*|wvT?eUYR1cTbq?c*T%I?8)Ke7suQZf;b^-Y3$r#@qa-6ko#Xj^sf_!cX`{{c``lMmblw*`s+x?I@jw_@w!>I!MKG1=wYmJaMvA<m7)u>XJm)bzy8B3vRYIgU(!j&EM8(CZ4jBdAE162tpbrX&B82kx{)Oqwm(e@dHg!R=6cqw5<fIPWIqITxHFQ@;zSj2aT0~;vZuzD5iMw1MZqQBGe<d?cn)1)j3{Ud-=<CmY?mFk0%1-lcE!=A={S|7nCNrulDoiueTkp4w%dZiWGdm@08SAp2wR(MqX5R*;v%Yn>a4Dr>Wk3k!f{e8;)N4lLIUmkNnV;{&-t|*@?d_kR36ET!Y7Hm*G#BKqW2IVx5aoKO%bSxsKMx_;`T5GZ{-;Z|5Q!$7M$`W;)~6ke^A3luMTRMwytS9x1>%rc8~VVovFjBho+q~U;bB|6-sKlT<Lazl1WyE#l#|Kb%J05b)>r4ww=~CmmR!`$?u!L`Z>V?l5>A$sP?3*YuWrW>&v0Nuh69ug2PkAX&>+JB3@D?N?9*Ii*OhpWY6#$~d800yh44X8WJn2&!hpcyX+F&f<}GX!zKJOl|7Yo!qPm=yt*zU1f(!wsNpzq`J$+6;dDkK->SWCBi08*gp;o6ZY*o1d<Mf!a&3d0|Y5pvV&sj<r+3|2O7ji=fSY(VQ&pE~CrfGgCR9<IL1stJN!Y&Y*WW^8^ycn_Y)<K2)(2U>M=uNNRB~yh;q_V(+2a$+_2M-ubc#s%SV2VT%kifuXf`lkSBoa;69%zjUkwRtSw>nV=4Hk$@8lUp}96H=Br^tI{;$qgvTQ9HOZZ4O1jL;j=k+r40oGSLcv)zvF&r+|-#*f{GQe1SBm$eCrMTLaIrLKGOn%gZ#4$sWl<$Jf9mo8Pulw`&4N|nRNMRL_Wqly$QKbjSdMZ{TO)i1;>=PS`tOJSNt=f0w1Z8VC`Mx!|5k3BAF)VU3gz~H8!tFQa3!fCe$Ddx9G-f?mz%E>3zUygj?u^)Hh<mtLJs6wa&m1>14D*ylj5G2Du02mgNN#qfEI2;fJIm|o6K?+yPj^wi-B_a@km6F66LkbWGfB*sj00Ayo`~mv_-eVIfUp$n?5@Du@6Egw}ocV;Vv;{W;okkt@w7eGuBH=I@4#g?JA{1oN^f<hb!8An{A}eX2xqzfvO?w?=r~<WSU`aFiMok=&Z6XPx+2n&)4~aLKt|pE+37I3@uBu4ta3*od&mn;O8ySL#He!l3G<NhYKtobj#==Ct?XZ#|^5E3dq9L2vZMz_siy40miCH(9N+U>@<v}12&HSAt7lo|O!8RvKu$d|%IA8El^gyWM$E7M%+H)1C_J)}4zFbXhNqnOEZ;p0@J-p#1j2Oi9D-4|Uq$A8e*P;hzVn!5}-NAeSixEa@2Ki%)S*2hb%tnCv{Zbzi;1sT7u2+yL&g4WBiaaeZ(BRJ;xC<-luyT#C$77~2{uAq_?X$Zw&}6PUU6Mr|h)ck6xEbvKjI++NrF)rm{mY2T(gn9vcgK-;MD>QdBaVq~`X2zw?Pf|!N&hH(Ov((l6K1p@-7}l-q8U?cTt2907A9(-0rtO9M#Fp=RtV?KEcQzeOg>gLA6c`2)e#iuWB@_1mB?`EP~4R*r|e=OfB>#}#v*K*P+IuzdOHGC%{u)o6|{`qIpc?xScLz$k>c}VSXzt7XVCL`u)-*g`Ms|gka@?$cQk8Gu!QWPC^Z%aIg)LH#$R+wkgMt0O5A)ZAiqJHfL8}z<6kSyo0nbBnGe(X3QP>(`n})Q<!+-zcG!o9d5#%09X{UWgijYZ#B5oA3?&HmimFLid3<rWE~@l(=?;AlhuT*G88H1n(JWKEF5rTYHteLDBGBaj*e#Ipf|=!B@=Ua<;vb(9;Rm?oMDD+>>pG6mi37FY#2aW2#ip4foIdVDWT>kbQKt=18UzRlt`d@!a^)i8$A4}M1%$T}Q#-DsFjy_sxGb%Lx}6^j;J;B?w@XHj*rkD`;}p2K0kACbc7M~Q<k6L!3LH4Kmx`3bHW5;w0cUY5gG)5Z1fNu*GU6X4&D~9lgG&k|{^RMF<jPv80(C$TZGev5VG~RBF467u*lni;y<Z`Se%P&igxJes>IC3Ut0$o2%LH%`UXnI?Iy-5-l`OB7Vg^ckWWE)R?#eWbb?01}#|_6-W~5=&;n`!AFRF}?6@>Xf5n?i_!-OpaaO8R+#p#X_iZC>2Pw~YU?5PJV-$RoYjt^z%1SzDC&ml`&XgW^VNYPr)&&Mzxy2MK{NwRqL*#D8vBFu*(2V{t-)=2rVIz;Rm(p`d1Nio^hp_Um)$g6;-PUtW08!fI*(`inD9W*sCIGoXWwM#O9v-NYv@rO~>E7h(07^p3imM*Q7dX)3T@y6+@!l1G&*b`fmh#F049fdYPX;x%b=4~75(=oFHVs~VV&hx3mXPtb{*B+(CtSOM=jV%lK%daR0Be)bShN+fHuVMRj7IQEabs+^{HuWm_xlu8j!X(y3s7Ez{roxqlIt(Un*%tv+W~uwf!Med?#?4-H^y?mTr$9#yLHxAT(_0M*Q-$<aJjIM<Mr%M_rS-^nX#*jl;oxh6_Qd_!O|6#^ZWix&oQ_}N#YwdCna;$H322*a1z5NXnHtVIXsmIYY{d*NK57gCXu=Sf1^(3!9t;vM5e3vQmd2a9UF~wh3&p1^j1D*JS^&bq9@SPv?zV)Nodb>3WvDr(oM|}x8+jUz#6V1Kt*%vZAAtJ;)!6J0-03N=T$OSSzy|MlL})1~GaC3eA`m2>?G6;Sj4ebEIRg>M)xBdx+X7@XCd;_xJ`942t;ax6BiiK__m&(Sqm)Mzu{4bdl+4AmB7~-|t@^TZ$epPS<;dTSD%m;P@+Q;X#K0Q*1;1>gF}JNy+VZu%yX7t3pqzO6;A?bBrGvrxpH3(~MKx(D<W9@f#fc#;Xr`=w?mkW410T4-_N|Gh=#GNQ1Q4e%k|e(7AXBrC{XW%r$tw^5%~YKKj=_;+FE#jqtx9P0vh*9(V<EgHyE0w>ZC!(*#xI+T_@;x15VOXwpY9I+O=Rz{QX0yyE=w0e>_Wc<8Nlnu+>wWqrqDmSr2BqVkRm9E3UhW7w9;MYhCHfCyxbGCjtCIMhtk*Rssjv=H3}nxeQ!6JS74-x%ImOUJ<nObZ}Ymf_taVosu}iZF?N_J@kc9;Hmi`;n-o%*3Y1MQ1pI+fgB6#FY6vLq132A9lg-7b5v9OAQcV{Te`w4@t#{-7%w+C0PR=Zg&hlxjERSZVC;SrCk^76PPrV-HJ*?kkZ|CKs{avlA9^c)ATPdk$B?pYs{|T;9K>Ok^m-t&H*n3=b68ka4|F_cCkY`EZxy1{O<$`XmUJ#fFwk{18T#ZRKe?E#ih;*PeE&^OBn@gWb3PlWHW!iG8(7Pvk*-&6ouO-uN(PY9cxJXdZRxYYL2^0@~D%WX#QMl+1An+lsQ#4%!i-Gd#fsVxh1!ff)C{_m5xw*uZ?AWHaQ224EJx{_kjqje@oAxmP=cR2Ot{lfhxK(k~=s1010s*}!zW@>5@?zA5Id}zxh4x4&TcLk9gTuiE(sL-iQAG?Y5=LkpXwsYS71^fegAfh0`=eSMPs<}&2QR1d|5;_vN^c6F;2F01+z)3G0???o7%c{xDjfkOLl}r#V|rjE{bhydFeQjg;0KX+ev2{f0-jBnDd;6!$~J4Wj!bL;4yeUo@~4Dy-v@dqH<g!#AvB@qGw3%YVY7?gozgEu6=+Mj6kdQd51FwL>56Zae@9Y?v7=E`5D9;tn1&+vHyZ|B)3^q1e+`JtwF<bRmUasS3ZTv6t@}T2^-Tqsv0`O}bt?|qLGStHKtpE-VPe*4;So<cbms%n6*vyD;Nl|Sw4RzKa{HU52?vwaG$aANvv&L1q%@uS!uon#XuJCZr*fjs3B#94+;!LAD96VFJe*T+c20L)XGf<5NUh&UB+eCY&z{EQSwxet4RZ@DSWAXqoo+so8c*%imEgeiaNL+ORq5dxmIdop@C(~x&i#K?ut+&=8vE?rFPZM&8|t@DqO3P-tpgaRnj$*@A2SRETD+TuBoT-9tR1Ym>+*v00GwL_z{YMz^@~#<x!c}xUr=ppOY-8BI*-JV)BqOwT!B-S{JN#V7HkW>AdY9I4OMw+9QknzC=>)oGqL8(+Md{g)GB~gl%7^WJuF8`0TpztSzC@!xVMHysvlS_z89_h(NW1yo&|wXw%r49y*xiQ&Od;h^53FGtDn16bm(7&pHzX@(xu;wQ#jJTlx8--3F%_I7cT%XWp12s@KL{EocHkMoXuEXW4|0S?(x{;#$EVV-DM(FG!CU;zpW=u^@B{s?S_ptdA{owYPX~qB$!3)KXusEo4s<Na|k?j`eHhghK`^oDQb@T6af+L2xftLS{w9!Um8pb%&zM&9o`>;i5=!!mn+f#Gs%I>u*p`9QHe;}{@>Y30lJ*bvtm?Jra0G5aaC`uLzVAL91A4M-TYXPD6m}ec9fKdK7Nx`g=KO%(lpkFI!nz?5C>Z>cjMHJ1k&a&VSMKb(E<^boUsvo<H?e&Z%u!zKrQr=8LimI)=OelL}yMH8-a-5USn_uOcmZv|9e#rhgnrK=WkE`$|LkH=gmG<^3OY~CKKtXODcq#Hq=YrjP?@H=iy8YD%l9uFS;*P96EqHO%oKC{Z}jx;kSFKGHs9{$}{YU&(QJM(E~Yt8jRNsIkFFtGUE^4DW)ii8m_4kbTSAwa|x_G@{~1B`*K6rcHFGKSZA6=#N6>OiE!FoF0(ucj7N(h{99!X+MR6!#YU!6Gx|?K5%8TOCQ2i1U&;ge>T(DM@%QxovWYlpF>=Ob06}8c7LPI%`^xy8k)h#rv2Zz0Z{sjz-!nM1mU`yN{Q)^3bE=aj-m!wVyq`$n9qc{}?A4lz(R2ER$q<-0sw9JTk4zMI-xB(i@nxu;)uxms3|Gpk3{KaRaBB4(Ms?_!RFQ#AF*?eQx>Zsjt_NGLA=*%;+*U<Y@tl*JehcE!_+Z3!7;0lpU_&gB<)xz^jX~I7VA_M2h{`0syhcwvj(D*ui`7XlSLCfi$*S0UJHxm^x{1lD`d793Ax$>V$_c{sW5-poE!m2*G0by`)FvCUbRLXz;WfsV5}TK@*+f(*MwF`2IpV~&cBJ>?efHK8(h>gvt8YgCqB<gzXU2&DctZe#K2z~Q14L{^ui8&%Ry$Zp93`tg7o(&J(4;|DEt`jsN3tSZim+o=>yZ1GCWMmBV|m$>r(5!}Qp5>v;kxf03fi&>Tc$y!ysu8}j6{e7z7!F*PHqLWT+<VzE70_)ho&yOKxH3t6Xi$2mP?EUIOOq)HXc1OjzhjyHl(h=WQjOUee5(rG=sB<_jRp%&RDT;w96-w1oWI&hO!2Dgk`93mt4~g`?sWder%1UPkzRIP>a}OA)#e7hc#KL?Un;uDtxbhbuEjlRbP(TuTIN#|JH$sxW>A{Z?kLe<ZoLq{**Li*IZ~`)<l&vF#>N_{8e-vc7uS?L|TN4go82j(w{8OW?_{b>L>62>uiq?lZlvXYkJv!)a<@o$~3rO#C^$5?HHJAoY}{_VAVCXt>Efv1f@psMiSK)KuXn#o@?-fn@gikg_ovHaRA$0%|jL6t2tB;$J>aIC%WlUU5eLBW%Oo%b(NoeBXGKewY^=%1k7+}R5aNx>T2JV{uKCwAj&VGb(gbM?d+rP3p+GQLNmEX6Ta_O%AFq{DD>k^=c^<@C{B8>13IGN)hhZkFa2qf4Zg&RcpFWqG{|ekq=WaYnN54{`?U2Jx?nCOzUx~lxfD^{Q=pIKG(V)4bM|7dXLb`Nt$N1f8C$Yl*&So5Z)b{5dMJxE2+LhAmU<icKv5H@Hy72sP(f8zuERVZv6m?xFnhg3RgD%IrfYaTvW`YU1SbhPC>nUEz;ijcxAppC6j%wPx$|npk!ai0%aja9!Fnf$KVwP8*@@yJpni$kkudw&H9LhCs9O9v?t&t5lRgMURJgy^C9XxtSV+*^HAzKct6uj`MhZcIaL4Yw*lsgiVdD%Zo*q8nI#)e+#`h6cp<SSsEL8UVD}!z>lJAZUiol+k?I{E}PD`gfVW=~c?L6Ug%><9a{F9>oF#NbTZ98m#FeYW%`|MGtzl|UB{ud&lSd%#!3R$$CsCwVPG^h_@o%?YbzO1$Bf}DFxx(-77UV?!#7)p1lbTIEYk^}M8LmawHLsbD|vQ>C4CJ!wr9>_}vP1kr^SFovsg}j(+NqVdSu!SHL-?YVnsV-OCX_gtHGV&v!P6{Pj1{kuA(+8K>1m0e?07L{U=JL2N$KH0CC1k{oEHX~I8MFa4%piknuKFQ;hW}pX)<4@ivOQTKo^|za&R1Y@6E&#R8+}nW;zz4$i$LeaBoH_!QrT5Tf|sTc!0~II9EXuW4swhbZ9Bu$>e0>Z-fIv&laI@L!~pRx&ouEF5;xjnu@*(>*9ekZkOBS4`5Bn2DK8TEry9C|gb<t_T1gFtRkt^|n(+&!9epu?aI7l|fgQ9KEy=LWJE~-Ow`{FMxPD;xOz@o~yI@WU$+2QUky@aIzpxQIFI1&?8`dTckT~0?Iw^IhA^o?zMNk>hZF{`Me&y9Az!B{2(PuD@(xv!tE(z8COIlAGGQBz6Ykgdrd)*ja?&?qr@B?*dB0$~^9UYr6*Vj=51Cb+Su*QPzIN+LTq9!|<5M=k5wIk8P`I!}1LYb8h?+sYYB&dwls%a3Tq2sRWPwq8IXNCqgu2;73`g5Xc@}B`{GX3rf$zl(BM{IA)&{;wgVXbnXKzgjGN~p~0h2PEJzPGw6-|!XAI~C`Y*94)6{`MRD#+GI?541W{z`<$QAj~!d;2;vHVL2f`{#G_euL5Fy6GcNe?l_?$lc{RO2%z<6UzLVM(@eHRFyz-G|7yfZ@ya^}!VXe(6-ne6b;b<Zj(I2ODEQH9nAcFS<YO$MU}7{V^Zmi=tSK7q;*8+WLs)NQz37zNez6fM!#Sl)oAUr+6Zzszt*e_cY;5JvEsB;2S!7(x$pQM&f+w<-RCey$U&hh1sFWlca6~Wbk~JRu1tXfS?*cJ;&sib|8a^rx9S3lb8q0<k5B~7<vN>jFz0Hml!Xj*tmCn2Mo=w!f97ITcB&LvFf4(jP>V_}M;wRTAgQpU*&B{8Hsug^?n7VRksiDP#3~15(185&bylWhL#OxtVV&b8{vtqPFcS9K+Y&rgXee?9~2P&!=;y=MC&ZQu4QA`~Q<Y%V_n(2Usy0Nj$oQ6#U$gF8XX$Y!UyspXx@M>?@26O_Y8rEu}1)XF@85M)H70z-d0YGMQNKrO$@nNTs08y^OA1v4Chke+}ENyO*#`0LAgDl-i(LsuE-kfoi-Aa8*5aQfdoSz0Owdn*lm_(v+lw9^Fz6dV<N^b{p5zWoYB;vw;jMzNZB5}rdUWmBT4uQXinwFn1X3p(k+zHFmn>i*m?F)T9yUxqMh_31+-uS9{oiB-PWy0iY_&Mk*F|iN(y>2tUiT)O&`l5wi0DuIH6X=9WKw5~u%BTfH%Mp7C2K>>}^4J861rVYI-0AU%@FH1d3bmISrDtqMk++<blJHi$`ag=`d`hKV6U``kIwD^vHJIoJh~gx37S&c~PU9(uyKA>B%Y-lgEqQ*-{QYPlhdK;3&Dv)&%4+_OB&`(bY%qMWI$7Q}&wLd?spe9U&QZEQW=1d=oONjZeQ*O`f}0QfOuaxk>n;e(S1k=?K<f&9nyYpayXN>jT;@2H4m_r9Of$3GMmUF;T6#Id4szT_rUC68)pP=2Ep-aU&Pi^Z2G)F|LBH)Fum*IKMb7W?z(zubd7-=_w3fdni10!fFAOWYCbK-<d4;az*?oTxDS4oziPdLFou;Kr`D$Xzhrfwpjso|-2Q2yNBG63DM(jeU=#wm;kvM?He0WE#XxYrD<S-C9A!JCly?8&R8j<V<ay3LQ)qi(bQ=<YL?uy~5RSK&<I*{azQ=b&&+6S_%pzNfza@(vcM_Tn}VSl*=GLfaWFQqgIFgq>*-J=sJ!+zKp`-cmcl3{5yjx1d6#jRE$V(d2ZxPZF(u2!%Ru7#=n1)t?uE5og<fG{x-E4uuejzJ+13_!7305@eJ+=*=bEz)K_V`{atP~;z-!G{-e%hRK4RxNtM^r1YDD=fd5RWzKT^)xjcq)@Pde>J)WO`T^Dq1d=svuK;ZvTYDw6HkpRX?ig=?{$W90NO}M_sUE!wy)iBKr(QKp$5TXaHZ}FetGWvfS@s-A!(rKSyzgV9Hh1CdO;*yp;`k2*`5RcNT?{~0urWOnn0y&;id&44aS79n56;k8tz#mlg9>vfy|s4<DzP4bts81g;PXXGiBwy0~9D$w<ac;^j2%LSq(BwVaVD1ethb40a=EH;s<9`*^sYf3DV?)kj9lw%sSWwWD4t4Hp3x=ROKiL8S;Go_+W*H1EkEEU@!B*3d55@{=9G!xgF>rbHx#rqaP~VZ3%$x;@Cw`?~?m{a;9`v!|&Ljlq@#Cfj443`Vrc!mo*4moGN*ONUoT#Q~qH6$h^SIn_vM?^c=}Id!Tw2x-onr@K8K1?*2fPw~=UI;|nG@<r8--^p!Hni}QyixR3v7@Qr1*sI#|mYFFynsdK%iiP!$ooO6w08J+Pwv?35x!~w%_%Z-Oh4a@&sQ5-;{OO)3Valwtzg&p&bzJM9IRi7NNQ~ZnCAxCPNI49p#x=?R4-)O_gu=c=}Nty<FEx5ZiY)=ZDUzUYew;`G2Lo@|pdp-})Bz9&1*ik7SR4oUE`}te6?Ku98|3Z$m<y;Ke#(S5|$e<68mrtAQ?A>S}^i50l7?#juC>h8*M4Uz*u@M1|pAP-gwJIU(TdV|Z%PO5<L>y)MvpzJokDd@TH2dC+I4eX0h>>6~wd%2fS2D|P{qqmJ%wRR}NA}u=co&w@A@n(gECNa4b%MRfqvLP_tcnPu5x@w4F0kg)<KOHI`Jz4JwufOchKTxgJ+ea3hUnPp?jHz{s79eBqBze9_8B!~Y385@p_Xsx6@_u^X}IZt?7zHuAr|)?S~$U*ZeLT(2zHNpp3fIXpHV)YC-BVCiYI-cw*$wY-jQYItmyWIbjUPR)As@{cTqfVR9NAIiD>*Atp7hy+E)7y2T`uII9--F2Mp7LvjI3kjrgZOmiw&VnuUj|u0siF{sXL&vD(l8pnIZbxneke)C_2E4&WRyF&3&sTr%Q}5cf~`H(>%dYPZ>K`=}Dn31@xgV?*d8r?-9`5qU46dI*<f#$eQ0?FDm$3EHUWmV8o<QwNASmFOH6>TaSV+*uI6z=v*NT50DvExkyd9d*GJV`+|8#{6Y>SRoeqL<G%NYO%Vi2#@6}-N@u<)@`LxEciOg*3P1!KWEt}vtWGpNue!w3!{hx+h)q;J#CUc(8?1_h)?zh<A=I|p{iy=L98hdb%?Sv%8zV1?Fz^^NbVKA%Z_Mcn3K#BXwQX$UBFQPR9!8wFrPFrC*iUzrqz+XLH97&PLC>_VneFGLH8uY^nmH?eBFaAr+Ktz8lOZoQ|_=6(d!;Q`*rv<y8{aR#Qxmx*Q$>L+Qy;AMueEs@l0$0b_RKKluja&y3G(8i<q(QV{wtHDb2B|r#iZbOKgSht_w`R1QqbhDXJq+@<>#<YvlLP^1X_Vb_^Z`gm*+gyO?3R=S#_W%gOXN?+=62fD^pJegy{&Sn3!$z3d~Ulq8mWnE`s|ljMGgwU$D>PZuOMH*&MkF2u1{<sdmlP4&BOu1OohGpLLJUuzw6bke8vLkVDEf(SrRDnI^92eBG@nHm7O4Wt_i=O6To8|@P)54ru*WD9ylYx8j18P&sDm0Ni^h1kM}$6gsLmBa&oM6;j16)z!u_oyLg-b#Y=n%PVy^BIBH@*mQCq=S6!TpbL+GGF&5P*J2O*JCzm{29&yyxJwNMlaqA>0G9Jb;+_kt%oKre81oZ=;5{s50TnlnQg}O%yUubITm!M6=AF6r#f8E(2ps%HE5S|8vT{~I5Q<I`Mudq={}d|w-HAC0}e@6NG$*{p{T2z*sOYP{vR{>S)mQPar%a@dv*XEi3g4245<DX92>Alw0~z9I8rypWK2e)9>N2w%9UaAyxpG||5VJ)8vz;ewQwXD&LkzM0{(Y0QBla~YRwt;eCnPwF*Ci<=d2=K;c&Rn{-rV&q<Jx%a7kP(O7vAJq8O!l58{<Qs<4$!DFPR=!NgqK1FIA!zIgbX8cUf_DM?(5HC=(rtz(Ho=jlPddi#(85etTRS|MGZTnPAG+UO83ZM7Wq9v}+!=9RiNomj+PkwC)CN;rj|P9N}9fq4?j3)5$~W%uq|Na4o24c^pkCEB*o5TMc9swz1QU0yu}egkJWK7ClQpj#*4^+5t|s$WZ%;>5l;_nomCo7JUkg5L(p9K$Hp&nZZ1<4f);ksIBhoprJThB4qhip}0_vS!|2;g=a?=C|BxpAoo&wKuPfbtA2YmZnu1PXhghWE579NXG&j-JwSUTtz}}#Ar9DvuJxI?8yM85M`^fjIYQ$JgQ83hGh0SNbmvE$%?-DE4aaI_|l*r;^IL2Wy0?-Z9CT#@<)Dxow6C}QF8r?9+}!V&Q9#BmGKDHXDvzKOzw}nf7KwX(3nwJ=k_Qx{U#(S@)m9-6N-`s^C-AnG&o}H8eC=^hIAfxkd*N^(YoZ2a4lFKc7xSlDhI81qhja+PRmMq)(6CPo-|d~!YUgvyA8Cv2f`l*MFNEnRva}}MEtSb{}X6YmFLLJLt|&I+zP?!!eQ0taBd|(FuhKJ;%dZW{9Inpg-@e4r#~(ElV9DLmBfF2UVy(L+Is~rsEHeO_wWcS5}0PWD~Ch`_plmQh|S~&y7RH|Fjk5#u?Q-7MhTr9_Q)dr2xozjI2;O}>2duZt-}Z|Oo;)I5RZWy5P~zBX`eLNF8cTb-qupE(W}CkbWaA5tir9dhNx^O+H?7SbysT?e9osruYimi3r_D~>NlM=loO=^t7Tr~(rZOGrha3mBo-s^#X<M%SBHajZJ5zz!x4%K(F4|e&*+O)Km2wU>{uSht3dlo@l3i(oZ)8YlK!yQ-6)8&LZroXi0Yq0T5J?HDvOd;NAV-g)jy@K82LLVccd2L2#Q>FjKZ|K8%=^tm|h1ea}tZqRZ2-tKabD~gTc4v(y~pp#eOuA#D72wej7Zp{n-1m7K{|gEYHLV34aHO1mkIaSgg#5r8#$6_be!tUKFm44sU^Rn%b8%(G#fL3MxuO_*>LxDVwh&+SOm`_nEtLbD5R@WhF+9k&u!G4uD>1Oy_f%eU;Sf3tX(vijBe@GP5oJhXpXYN>X7)TWrY>K|(HZ2@PV1zM&?EzM_%us{hJKk!kM<@Hx2T5`a{-Qy<nRUwrX6T@ojU=6_nDA@Wy<lZOU6O}P68jY*N1gwg9gJ8`$DjQ$|w<r!Z0UVn(*Jmbu)fADh3LXMA$`X`)~U@FtVF;GM0CUp#y7cA@8Kvtqo64a_o#9m8>Bzc%_Sv~VeLH8E-PiSb*{*943CK_0M#k7iWQk^9vywZX!^rUk$o;kxN_2^iVN#{eO2vI@c1SZgyckbjNR4nWUVuJkU_e?r4Dy30xe!`4+dJAq7gn>iA;y#z!q3G#`QK<{`Om2@eqT~Rg(MqESUoWB-fIJ=@Vo+V`+yDG~#ylwbe<=-B6xoCm4Od%Gk(H|9%drFgwS3-+*S)DmW9xM1>v}tA_y1@`<(ESqq~rg`%XMaZy?`)l)PUX@!m^p7r)J{lB_h9lUzTlLiQvTZ_|(7}*{lcT(h!O?_;jIKuu9X|z#v)e$&@R--9`oD?=ID&E%DGWsT+`*t$3!gfCRs<oC`6RFx%W>S`nTGc+3jmwc{p$q`*&BRRy9nWJdiDWtdbz`Os{+VdQ7~LHT8&?U1dDCCtwY;>CYBFM<;Jxxo<ZoY)mblMIEhdf(43HJcmuN>*OWY&s#%?TBUC)w!#(eR7U6B82a^9I{_+y2-AC|B&=m`1A)&`tTk#TkpT7$>BK-22XlDJ!XDj>4qc2ABpx`-s8#+M>$=bo6F-u%}LY4NVcV5B5P7&;m&;dt0DXgdTzbzU+W2wZR|F`?z3-lGUZr%07&p+79>gj3W!EjHdxa_%%+rDr5N^T4{h=0ri?T&gHY38UShq-U~mW8iLG$`)V=hSIjZHQ;9MP1h*Gn^mJvi=o?FTf>U`u7aXNf6s|e<UEW&O_(@b8dQsDc@R<vjHuF?{4D}CojZ<;M9ROFA&9v+Fx;fv1`87Rdzx&4uR=7^9SXl$o=i4mH7uHH2xGCb4d&x*jpgNz%>(XqaxESGwcu%ZBS=BuEDKSAZZcq$hO1y32q+RceDAPRE4E=FCl;cSY4f(gjlnhU-t*6Q{hw}4;7+@-9j<Ofo%3PPfuELsuH)NLwsGpE{P1{I0rV7HPUY__QywEV5dtY#t5j9U5HX2s2X=3upuR@Y~IxR>0f!7<C=r{F^nXyo5;!4t@QA}clIF02P5LK)f?aoE!^>xBlQciq;dop9(pw)hByONvmUuKMcDflOS^D?`<QVBGDRV%`7o5+w`x>((0CV>MjC^@}zk*K6FSUf_)hRRx<3{&71S6F?lVhDnpt;gNk4F!>*%%A5j%<Mmr1HLUM;VE{>6nlDMOB$pP}2vjkIJcW(j_^MB=+@v=n<NlCO8j(?M>K{#P+^krZpr+uasjq4umj2~vSzr-R6W}HZOM!sLV7j9CI4z54{C}6>2FmSGw2w%ugx6BcSRe{66}S@R2MHfyY9APGx3tO4M@~-^?|+0Xq%sLrXo5o}iXM_aQR`=)DjX<pXE@0xZP4rd9l~w+QFY_6X}e-sfUTuE7Txg+Oh$`gm9rpUB8{n%P1!7+cHXH-MA@C$-(_!+V=@7MU9l7+R*g*rvSCD{8`%Iv^FHe+XoI$S5fcI{Pw_7wuU#hrK?%n=*ckq&iml+1&A+t=eevoy^gSGMkfokCy|FqHa}B$ZXEgjTRFEQZhC-nl3Vpal(TEDN3>MP9*~;3ab*prNqt6pJfQt1WOk`9k69ut!&{Luc@a_@}kmAoY9ElJpL0-_~@G1lXFAo;D&YcxjTp!bu#lC#g4s`?aIdvG0-7nO(Tp+5YJYO)2L<gLmrkZH`)5W8sF-5kMdBsgMCzO+TP}9K8wrUdd>(tR34SSnsXA)WR*TTmOA6tPf@ehQRF%jCsx_FzzonUC`>%G0OH0l)iuZzn>G7Xn*vBM~=1K4{wNf~!>^PbL@Z87c2B+rc=4bzkNZ%i`0-P#<5%B@<?DD`GuNlEeR;1<i(7>r$-9omWFV4{hcmeuuQo!5vE@&(p<x{`39GZKN~dA9=oP|CSMMf$urlOynS1i6N=aH%4yYR>>Y=Yg7pUmZoPqJT&_-vxo_8gOSQywv2PN{g);Zm$psRT!AVD&R7%CT13Hz|zUlwtQDC!-Mwd54VH988aSm6#FMAQMZ~X=SBFJ?VQ2UqqhBE!((~@o_glh`>k=U8G~T`wpqA~c)DbzJUpMn3B?LU(PG{Z+4Pv=4h+S2fJwoy3F;ie-|yo=<ryc9*)^Fwq6s^UIF?tYZ*fMFkT&uL*(?gZfk{pHyLtp6<U>ClBDSn8`Imc69Gd&881XFpk$=4Aja|86aA;-)n%`aNQVxP=YX2DfL|uBhJB>07X7FzEhP%#D;uA977|iKAAM+i@6V~j4y|+`qUKqo?&x3&|JW=OXo4g8~u*>J~dp7Jo<jy3`mffulCl>L{iHTxAUv+8%?}(}{J=Qa7z-1gb9q3P$r4o2)eS0zBzscI<MQotp6@}|A_d-Fzj7cRgyP6>6`#^j{H^naS!lDh~O9a70-9VkV5T!dqsd#jr>Ie|kAcbtPCU|<dj<f%xQe?R+Kx^&82(xL47dqyZ(v?%2uYHTn97;T6e1`emh@*;yEPD=q5=!IF5>-k8{0I@*;M-(tx0|5o{wLq>n^bMo0z=-LlNf>S?3c_q0j$jb)B-K=PcIaqTvUJxRffXPz3IPQeQ4uGRpvX~p*pbT*l<vTI)ed&j_y-rNeV6y)01=_(2i;a|9(Sdotb9^7Z7V&xZI<AF;uctNKvYy*oV*!zEHt%9F>-{!<Pusj0r~$-gMBDVaH4Ql+l=?o`UhP_V6?e9O(&qcz^t%U8h+sf|jqane-Q0I`>&0Hk)cfK|~JUh?T{%l0G<!PvEnPJ|F<mbHxXhm{~8Y(b3JzfQ{A6FdLTIEJ&#-z_~c_k57K0@>zv(5H|fM7xF+~v??}{m_x!cBhVKV|74^u-_pHTPrg*@{)_3$hp`A=xh~WETNV3)lMqlBj?8XoU;u;+Em+XUch_e_y#0)<69h~7^6SL>$nHsE(1DKCRbME5{Oz44L&AYa@Z&Jpr=-~?AgSwAX5mS7l<jz%^b9JY{0gu9*vM5FVZ^iwP~En1^+u~R`$O|1wFLx{duOzYImc+;_sY@;FeyR3^+lV=b_W?I2*++Wa1T;ouzefHUJ&tD>f2{_v|c)D?Hf{npq)LeJaxm_0xBZyXhYKld4?tcb2P=&smLqQX-Q*<J(6MD1wvd7fA@(=P|G2U_XKf;Mv>HRN}Q@Wo-{>orj;+qMgnX=-xR3Sbr7!}C7p9vi|fF+N`yjA2_PLD;7RRSwbsnt4v5E6>azl)HExN<MdUsGfu<`<b>a&*EC6$4h~muAe5Vm0Mw3vBZv5Ei6{iJsj!3T7Yy<}oPraMrX#ms{+OvzBIC2pmKRIJGtz<sdh*S;$*~*$KA|=Jxbj}GvyVW{;huYaGYKAdL=J&n41eB6AAQ2E?G^6GDjt9eY^Gca65o_=q2fqH<G#O2g<^Ek){R%g2+!b19D>PCu`d-fxd8Sf|&GU#!=@BWc6yxD}5b^3_#~X0zGpOh!04F!Gih`_L@3n3;x1F?Vz^4N(t_e0t(r5i{L3yMn<f6@3%TK?lX`S<DW_jmT0gMxzTP%@(BMj;gcv3DSwXOn_W2=PA1`p1HM${+i;8p<->H@A}sG<#jSW}EbbL)otSL?3G7OoMWW#kCFq6co9&`Q^7w)r_%(T$DQqdVfc4!6Uj&Aaj3lfM&)@Dhv4_h`?x)lcUkhPYJx4$jKB)wrl%RyF}K>);})@X!SvM#ZVj%+LOPa1%-86|SL0*hQAU#k1CF-1{>3sALb_vU4+^({Pw<>T9p3KI&mIwO!=Vh*&cBd7(3uz%|~jh?nm3gbr^-!W){XxDRF8d%$rkHN6w$>#ZJz`>qZqdzhA}@hgS9=?R5b!d5h@4<%aUpf-GY)4R_@WlXgF2r^$%z+SWxU6I3JQz@j{Rn{g2!A6RIOK8MH$>^$L6DRG_R$BI_%M7E?FgVLiR4TYLSqK6yEH}n;4Ql$6Tc3X-Pbeg9Mmlope<|g5v>ANMv^E$(@$>gjW90QG#8rPSB~*VZRTsH@iV<8XUJ$Nf`WbZcJrt)a+oa>-g%ERTrN&m6EmHEP)<YwLpN*OG0br2b_1MHUy}#ef!x57NY6Gv{tnSy0_J6|OmOKw;u7L0`fVG2A*TT6EBHu<Z3jmg!xf{&$Dt|%2zZC0+*(YS6=2$^nUA&(k-ljWOX1YA2l1*oQE1+v748-KxF_`C(&`=YhGoIPBk&7M6`fOhhicyGIVPD@r6xSigNHZ9Op=b~Ung0hlB}>dS{E7vol8Adh*)KR=GM=W7C3|wgD!`VdD4GFzFkuXT#Q}n=5RF?RZG$jE1TeGXXvQqaYixc{lsx-(d$e~zY92scP_|lMTw^*k!AxnXDpN1ZARtIYR2VrO%qonFyKNC%%+}s9<bd65rSkvfZ357ya&yD8;E7WTlor(Z4r-LcuTRt-Oy#l@g0+AQl#?=coF^%k+hPb!k?=94LfN=<K4KKSkhccfmUohL;=*W4ct|ucyUy4oGxCxD!yd|+Yd+4@FrrC6-Q{3`8CmBwRxWo4bK8*@RbeDm9Py+{3&<SjCQN^^hK!U$C&(hAhw+0rx@0NFa|dJaADiE^2tOT!$y~Y)EBP#k>?i+@bh+ExK)5@6uyGW?6L`j1I*FvCDUSQPGcRD;T&r7C(k=q}gx3}tI-*FLd&PWVF@h5WDBXQgOCcSVFh;vb`GL$Hz}Lsalpg_qzcE^{>Znaq0tJ^Yj;L-NQpFS8P%utJQ0b7tT~TdnH5we@LP3npR@(}@dwO502D%`Xl*u2M1K5VdJY-fdxs!pQN=nr>G&92JWAM-B1!hJj$S^U9PJO9#N+!Ic)MQW{fY8GoHd4zVVkP9u8NWy(q-mt0VsjF6_K&@$Z1>_FWN`1XdXk~=`(bhyNlH{lM|e3)Q-TK=$io3P1f%QxOj&hi{(l7L;q3fYrj+O~_zqg6y+?$?w(6Q=sj8G!9&eK1gU{m%$5usvFm@^Yy97bJeW{NXFtUL}ilMsvnI&}W+r;}L>Tt^trcZ$E1!hc3B}l@-Rn>IxytMo?G=uwkZID<+iqEC1b}+s!6gLx~7WeaWRy-2tX$!pw?quezh%f+KYFYvLi`?-S@q|$uM~W>R6sJRC4U6MnOLF{22xNm(rzL9f`nY4i(knpH$I&E*!;l4$&|6KQCZg`NJqMh_55sFdc4Zq-5~i^>F&1c=uGqx@AxRpfvw_o<@Kn$Xatl}nc0iFAaNv-1OSV{^;DDi}*AJcuP)Uau3+>z%f$O4FxJMAl@~DN5=nc?J>wtZ8<3P1wYyI{t>kCM-LNfsjXV&QTQF9uw<p^4vl>B&&WqL8RWJ97Fu80B-yTouH;WUI?|A!FXi&ID!Pis&Cb2~UO7?VyRhLc4-UeNt<N@opus>UE+9Ee)nG8F29k{<(xFanq7S^R81&w+S!TPQTRxjoi_V_32u_hQvFcCv^w!P<DcGBMk65Z2rEzN8xQ7Yd3fNvPQL85G9}w#!1A<~S;th->2rFTWc{RU4KYp%8W3Nu=B=R@aJPe%R{{C0_KVzgqK9o+2nq(A@(Z@jK80;@;8RR}9~V*1z&zLi?W2_WHVKuPV?REZoP>G1LggxfRz3sODBI(vMU(mXPiGMiRl42;yHD|7NrFKf>)Jfw;BpaWq9f@aCiDerS&@*jDK=)taT3;~mDrqNU}JZ+<5c!u){wa*ZLGkqx$ruoB$V>o&A@v<gICK3BkxcyM4!KjeSZXGrjmaVLby!zsvP8J6I=CMJ4M=-I5eCrXjtpa=w#AL-LDoq1<UJjCdCFZWg@T!=u`*-(rI!u+V#qm<1rxRdO<fRrw}{RYK$#e<lU<B9bA<E(kHJtDDl!2Tn$&Pb?Z`xz&wic*RE0dPeiguOz26HWOn<47$k8+26{$&>&9QHsHzdVsA}PC*Ux->a=Lc?YY-fQ0dydI%jjA7cQBd58biMClL-z}QI(l6EY89+wdo7$6t%X@uYqFQiAepngLFO%>0HcZPcOgk=QR;j*K>!yHcoT&!OH5JxOEI<hWtQanoGe@&CkCA(ENU<<nh8iBQ%=zmqeEIDJgeN-7&E}hU<9B-w;Eo)ZTieloQ>h?JAb{M-n?b-;`@J^I}vxN{4Wc5vXn{o8ot@^Z4EBC_MG8C{`5TytEdeJ;2Rw{`rQkZxY0(^azSjwL<H_z2?h$KK*s<cvv167QJbH5ol{)kx(U{z!YNQN!j3Z-$P=HHD$+W7!hjvV^MN6=sO%<ACgfOy6NBtYv0K5Xj<+#J?Wd{P0&Si?wlFTu<h3}=OT1d>s~2XCjw%YlI2gAqJ~FHnxhrc=N`C?b9U>f=YZmdk2ry#SZjtf{?gZEP`0zpRH*dvHX-!oFMOyDWT*4(q8CZy{y!a1^MEp!7evzdndUGzd~%ejhx8dz~n8xG@@9HGl{~4}G7~4U{UV)IC1m4&T~tTuxc=*B%H_k26>`jS%fZrSB;%cAm;4QHo(_8&<tqa1f+}hTe89f$<rh-~@c;aHw$`ZJ!{pk<4WRQ_rBlP|^W2c4Ybx&>&uc*;v?uKG%sfca*zal!i3`$64)Q2<Ektq5{9R9im^xEI<m^)QtadjKOfs2slY(8x}d62PEG7Fc-q#^Iis6H6n1{VyzfKJx<0`nh64CD>?Ug9c^t?UbtJ(97o330quA^F{%cPFSM(N^EgHo_OQ4=?fA;K3g4GL6Nh0w-(D$0d9W%#CrR^^i8x^cWidz)Uz_$iP>)6aWYH>{@Oo{Uq=&Kx7+a2>1mX|b5%_FPNohKm{5~>RoMACu`L&`6lg{X;{o7awX;Jp*1kjEAoL>`jeX)rPab3VzuGHTWb{!imxP>*R<LZIz`6-{4ZmwiMLjJW8v%W7Ik!sS9zjw{m@ehr_7At`m1TW!r%!RPCEB)xuMTH#U6r~7Vv&DRinhBuC^7nCVSOZYgYqXYaZ5!V=9OCzkaFNn8&+HlFk?9*~OP{|0ri2%<7+n7PVeH4`RmJ2(NBoIF$iOWUhDzczP`q~SG3Rr|hVIR1l_+s1qp7+9LP*DE0*lfs?9I))6{T?q2OkJ2Kibl>>LisUNE8#*tan{UHA3d4R2|T1Mjr#&e&V@Lg9(%2xY4@XeMgpOQo>^%9CNrc`FGj~{#lu?l;qhRIFl48Jw<PV=dmxK*2MR+-5%#VRcQltS0)~KlTFHy!yPO~pM(?Uyyp&GBT*M0fH)n295fwRj!uLN4ir<%)W~b2D-th4ca&JOlA(=*uSJG@iw0kqZ#)X@9sd$o^66*G<pN~$xfNFd7v`qz7355x4NM_=7fLeFE?IAlWz)D2I0&{)8Hq7{Ym~HKv|M_Y!}tF6l_QM|bw&9}P4<n0Hw0GPkUWNd3C#C~Tw74>P*7cqblQ;>)bg3M`8Djsb9*+H3#v^-Yuv-BYKh^>xmDv=#_E`%KQRV2AFyc|5fJ8KsPM^ZyWB)ZwqaxAV()uHuC<4naK&;0@XRNmXjQTVtnA~oWh~BQ`Jmi21F4d~cwvi4$k>Nv1BqtDya9IiI6w^I0Jdx_@7s(R4uHZ6e{z}B6<oXm)WiT&3#`}n19%e(J_hrf9v7-!+&TeUyLW4*`O^iw5U}YL2hjNm8s^>vuLR#G2e!3^wgl5Uz9JKLFa%E&z!o9!M%5DSksq7N|C`_a%B~6PLd7We9svs-UT|VNYH#D)4~O7f)WKz8Q|jDuP!y~RAbh|G)WXCmUrbCoqR!Cpp5ETCxk8}ZRPZR=*Ul@cGs!N1#z1XMqkB$`3J~64!&Ai|EMYZ*wq2xfdoIwO3?(Rib$K9jQtR8&5(~X9$u<w^Qn9ZOoe;J{L^by{4caqR)ha8AUP-gx(=H23wnnIRZ294%v0EGM=@=Nn6BDqC0i`{G2P(wH!@%!H>}||hQ+HXq$WF|E8?Z4e@zgV@<RjLfU!ay!Y+B9|zH_xOpNjLdu{;x#^HlNfC#<>^OHQ<Q`SBJ)*xh%R+(7V~OIU`f#^N0dTLu`$TzAP6@;IeS2>4!trS@mTn?v(5u<~5wFqyRS6t-M4UgOe-n+?53ad`mRV+s&3f>M=c?<L*y<1BuX8;M3(^;)odmJ4hZU{>iq!ZI&y`RO)^iV?ttuB*isrvP4@7;^M}07=V>c03qxJV!VMVZ9uN*bSX|QVFBcU69?WV_=t9(bc9=;)z_b^Yp;Q90$=UGJ%-DBOb0K=rr18AeOdW`rfbU+QamNm$V(t;!~8^D<YUxz@-Ko5qh^)^iHJl*=raC3k7cF9wgh#$Nn)@FD@Dg1XTY(C{inXu?rk&WYf%OFiZ{j(NiHBnR@KcLHNMGMln^iC%P9i$A0agGkh{Qibtv18FJ<N9QZRC7%<p2DuAn{WdjAWD>|YuH)FmH=ybK^;b2Y@!%;eg@BIf3or=6^a;n!gRRQw?n0YS-ycm_7_W}v|Ad`dz43XXw9x8a{OwEOA+Hi_f3N|CFAr#sbbrS%~?n#O+^-GuPZzAtif#$w|-?T>?_O(=nrCN2~61Z?b4NwxvV6&T>`>;s|lj|<@J_s6eQguuL1t6jROvT{syYvKJJI}K~S9qp*O4r$No{H<BUm=E&pvc%ZNPcvekf#yH=s;e8StzjzMWroV>8T+ldCq{LSpw2!k;4IcRzo@BCQp7!WehsMB0R79`;qZl{Jt^4WXNZyn8zZwWk7@8cd6IBrA5gWf`L5(mWSyFm*3q?SUJs~P?YueLQ90AKVO5vXxQK-01q{z@gdKP?mysoz&QB5gze=+e_RkrkZ!%e?KJ`!G-|rGHHc9H03st`jqS?}b8`e!!L2hAE}ONYq$*0YLP1T*`+5Hbm~dby5KO>t1Z=$PdK*}G$QWbG+87YxY87^mM67Y6S92~${MR*7u~$#s%*f`8`LuYN4AWbea2L<f{L3>cH5oxQrCA_kgzXFUMz!AfY@LxUXT+rl_~ihrl-&`u^EK_QNNk8k#Tza{h6yS<fLGlPLz5#O0=L1btpA4o3hCy%m$JENAY|fF3(%Z~eIHbX6og+=ep>cCkLZY0jZkONP&5YYLKUgyjYF57u0-0LUqjWxGaN85I~{BAYAPhv>=G#>QB1Y1(z-D#UCWe5FP=i?{!kxN_Pk-oh$pYnhW*G%{PcsedJLv#PH!kVgcqEj<B^R!)WESijD}>2blR^}6OHro6r0Z~CeTV@Jt+?J6OojJO<Z|L_Qd*{yCkG~0bJ7eImO~6xSuw|>;_-o^lqy*BoLK$XzV$r%mp!B>&0cQwMtg-k?@MU_WS(0rz2FMv=?OJuy|CnlCZ9Y=oV3x`en-{64x<n-D^)lOmJc+`1?!*M|F-Cf$yr=Cg9f`b1i^PH^Zb3>4?eC_d_X6Wu&$1!G_@I0!l6*?2l*i;h(3&^-+zH_z96grMAZ6(k(z`!QaIx0T)}D8~XXpbQ!z6ip|X;4}XF!_z=h-vLc>)FO;MS#jfOj)oG`vul9Hmj{o|1vL+(a>nX_b?j>~-(5NCfxli-fxA?xq#~z~N37uF!kFcmEiz@d;Xay3E;I=k?>z7DCWa++$SlHd-<iV9k{*1wdzO4{NcZDX}ZZ^WA<%>r=PBGB161itCSEzTU)pCAyt03f8h2a&fv#VDEFkHoN9DI}aF@{kB;feo8iIe+{Dx)MQRRymbiyF~9TC|wG{he@-=CIQ)r2Rfl8m@N|sDmcEJc0Y&h1p%QSO0zVS2=8PB=(Rm@?n;XhAYla>i{wou{y<>2TgJ|>ueEGf}jA@E$}uMvzbPzg~<h&mpQKhnI^|X1_K@JH;D!ECdB+7G{d~yiIw@$L{^~Yn}6m)j;9n2k)F5ew{H<{UzBL!Qwl5FKDE538|ntu7o_gCX2zvlC7#X7JZ$esPq`WTU6y`O#$v$*qcgo>WWW9zW?>K_KQ1l2s~}^~_#@b1cBM)`(|CNG?Tt$eTx=89uBBcp6G4neQ>U|dkct^qK#WD?f93)6D<!IA6GZv5_iUuuXL}AIgb;<O5*1457uMC@<TSm`&TkgFO_t%g+8Ui2TsiQS5UNKY@$q+hWj7mVL?^?Pv-=@0#=c&m-j$FDhPPkSEr;mf!}NH~ka)Y40TV>NtTnjhv?%}c2UodSMg!Yylny6BO{^>xVel!1so{dgmB(@Br;Ux!Z4jJXPF0jFY8NOE!P-*KvFLtEN;h!m6HadAOWU-Qa;uJDKUGtv+9~wor9}ENnxDA%&!|o-*I!?h7{@{=Be2qDxMr^M6|#;Fv0EhBHY}}4$NVGv>DfgG5zpC-6;s`W1+K&x)Ye&-m-aDazofy2xQBaur=+oaZd^F;Ja=Z9IOe8uLD6Ot4>MXIkPGVr368}e3g-N$daalw`8WS+fZG#)XBztoKHdZI+NlAsAedm!q#cF3@<MWI%O<Z<adNxoUOT*qyZct6zA?h$c%a`a{=luRy6$goh<=d`Q2H)~u{l8JauE9ynTA_6ARG|V13o~n4JU>miI>xw1SNAFeK|A>>KTK_+ygoe01rctcYyJzm0fYJmfRNye!7EFDtdrP|BpNA@eOy*dNfZ892A)z<yu7J=&QiPnR{dg)n-1~kMmUF%+!v)MLK_U1mY|unoMH+pr^NdUfKe;`<C->*x(O2L6;!834X`@+Gls-5PW;D%P|vqqa~{o&4tJsd%&T%loXdmqVNS~0waTggZRxmpm|r#V;@z}>>l?2O(LZ>bFk(WKCiMyKH-cGTc4X;wi>WBCCO&X<!CFQfuMG9ZYsNIt@b`1(D*rwpt5Pt74la}A@EqQ&I;k){=%%Xn{Pmidgyt15gfk|kgks}g(T?T+q}CO-<M^5KMJIq0^7UV!*z`2evXAV4>#}lN{3dOY1K=gu9o&k&6@PA&8*Ha_`i?ozrD)!b{s?PK&`}>j#8;p{NN~kyKHr^rB2$@G9zh}Aw<nx-bEYh`Em3wD{!|om^2TzSYQ1`sG3E9)YzudnV9eq0oq-e&#prqnrdU~ZXvK`J22c80*ZjGcpKnM1jxbQiT3xnx}M1A3aFZol}0}iS-D|fKChH?I<x@1x2avBsyodxcLtL{wwrgz6*tf{ap^Ph4&>%TY(}({TRTP=szL_zr4LG)=}Jv<)AH$pe$E}?h*xV$&)Gsm9DRiqm!T7Cl7=~xzBlffI$ccQ0&MS)fnP@kh(N#L+X#JP?8oMVg|qaN(`1m+2VxfF;Gv#(1L%h4aK18}c1&NMt>M$NEzc+|3v7ozRd>vN%obaqHIYo)Ju8x0wZ}`=$6l=3c_SvYr%;(@sBdt(D*K9XW1a99e#ikCLl~C5uCH-{TbwI=Sd1`oB(@87hAvCA0bD6<#kVY^w=+_kqv$Y4t?bIm6^rF8uIWJtLf)Z+k%`&~Q@IH8p{=o*%#9m*cKYi|KeuJC*gSaRB<_=HDRFt@f+W<ZMeaEqrp|K~N$Gv;UT@%sYqoZ>T?9xl-Pr*Z>04FwZX}yj(FjdNbWC}N%bCn<%4oas$!4cocj^gzr@+-Nf69y)4rnCB+FePtI{3K7AcrjBi$^QH=Tt{aXmfH#aSHG7In?%>Mgz5c^&DNSD0ky>6qU&_P)7<|?^zm#4$3IG_+^1*0vGkHP()@8Al*sActk^t+fV^)sB9(sLe;9V_dsJb%db^jxF@)y@Yu4YX<#yCKq4h@cuaBzscUagzEGsc#GR;p=u9%f7_~`Bg-h2JPDAM0GLf8~jE-@c?6d$jIxj1A1Wsy1&))c)E^YmL(tIbebl7HuO>~FRS?Oh6<hP)X+R)+o=^I4ie2if>p2=ugUJw*4E3RRoxVPm({~S=lgrLy@tF!fmHU%x=O+pjH%G7ph%aufSef+>WpUXEdO@NF>{gwOfd<9RGn9>ig%{?w!T{y<rs`~0(1VG+l9~O<3{vG9>WDnLj0I6`Gg(U2MI%2fKHZ*`G1B{QW%Le>mlI?C^4iwfS7i#3tvb;Aft0|W(m9df%e*-WjX~1dF8Bpj!yYgPC;5`Kuq%3Ov%+c;vK$c;A=_OE66@p-1m9w5hjRQ<Yme!|m@YL?e_VZtMUqE-|$HZnGCVXxaef~W0y|v9WGsJGHU(D)^mf}U0u@F$3xmBJR&!^b=-Zm@%qGgalTHh8MVN%oFvXx{>5!jzms42@$0Wp%YV!usEoUR!*a*fJJ%J71IVsP>)U;cggI&ac-0Uf6@0w4T^xODI_5tkdp%5?s*gL_2DK)vc^7XT$a91|%{jInfTwlj6-HqL|9?M49SukQXIsQ75(IeVTJYu@pCXj7W3rYVkGxNU01ej?U(d-bEI%YD;Tf4{VhyS5;~I5C~5Ku*7)RDmOHJsy1@9C96?E|3&uZjk<{xuHf`5)Z0yAv;}KjgJl^*5HT|STD~5sNq~1giADNmLHJ#8SD$CMXrPbWT%;NMnlL1Fm8a*5yNJn3gF8IWYS?)HWZa|2)bFh&q&cQ3OXRvqO^`_`Dhe2lxL@wszGv-*xis@(sy?Wd`*eWiDgV?V~AriMzznrl`erOuB7QOcuk}WR&ef}Dul9yvSpz_jrsitF-uqc?5e)UR`aby1Bh){Lc3+&sYoauu4h%|jQ_3iu^?~5rwknOJ^eGgJ@XnUab%~+9Use@@+>}k8;5qDR168tq_Uk4`P?#%euU&If<LH@)(pbOBxn&Wu?Ii$`ZcSEb1U{)cHn5^eHJREhEc<09MxpgFNaIgzagL}8D^2!;RlFlxMNn_yQH)LE>e<KhV<|-n(`bEe|6~qgebwc<3WkA4os$(Gbw@HC!$Od)<8{I4^}g55n%O^tgf?~k_#Z~FE9^|#qs2_!L_%2a3KJ~D|z}1iQV23)?Tp23j?xE1MDz8;EW(ZM4ZEzJAsN`b&isZtIRJc*?-}DArYw-{UzcINB=U7n=g(9ff5Ix2%{faQBc>egN8PmQVTv<b;CjPPR>I8iQFLJQr-+dC@bu71xk^Tb+e;Vujik<CCg6RGn!aR;}SE4NcTmC6Ry}WLpfXRWGfG=`oQGu{eAHvJnvu+lKy3dbb)_<rA3gI+VGM0A+0lZS4~$<6P={`9eZl;<yUYgzlR;LQXmy*)f~VWc}_RsUeLV#l^}fBCF&hr4w(PL7ABF>7W|^erQ9~vm=QRXEs4-3Ja6yUqin@A3&$2nw2Iie2q}8r^|Jj9$`9P(f~681jst)6#jEAxICi!k5?3C4K@@mHr(OopitCU{Lt-1L;TMi0lo;v074ga*JSXgHk<RAMlcQ|RFFn_Z0;IlvMTP9ud1g(aP!NoXFY}dLC*hw=?tnL!%VP%0pm1)^<w6a{+ovrske!qyf4U<XF@AB`xg3mF(xI7QZfr`2g0kDR5U!l$$V>*!?lc?fyR*kJ8P526KeC(==m5VjNGJdJdINL{N5^|>Lu)Px%l7cyg_P2mwCedA&w8oM8NsylxsWS_|CE{pk|l*eYEwKHrnT|lr6CG{kF5eb*9%FLpOl}#bBWWH^obTH7~7gaqDr%l#m#XR%pS1`ZF@6*cD$UA85O!!R$7D}j^cb4D5%1l2G#?Av*&LvR=;HRKLy)D8v}CIf4q6;5+mUGgHAHJswZ<rpw)u7Tg~GCe@m4}IhMRxVyKZ;a^glCNhYD-kPr;0M!Irln$F~D2#*-}$pircR|&Mzt;dI>ybV9sA%2&K>zt@9X4I0P13Z0j$5#bb8r(h`SJPt`W?cH{Lkp|i2wg~AC*Y9b>GhkZ%WnsTvX~e{6p|dhJU2r5_MPCgd7qq7O%!xjI$zgTcNaWIxzCIYR0ZTCoQf-3ipZla3=G*78da;@^P-1y3rWXv1$QT_Zs6J&mnv}5%=#rYRU(vHx#fDJKSLQ`DX_%SZLD%HfXhw%njq=es*gmO!`U^|=|#3AD0$OnFJclv{rabt##-nnf&jlJ2*js?z$}MC;5i(!4Ho3UF{rx?>|F+xVF<+SaGF>p<P(cV5|^Cq*(46SCNTs$6TI*d&`Is`4Tb(N3B<|;91vLQmW+Y1!+JM#ZLF76uBfBE0wjKrIa-P+K+G*eX;7RInEAwjri76}ojG6GOeRJgW!*iL6$)q**d0E2?}w~8P`r(7v#mpSBE2vp30URs<JzB{K4MXKJ^Zg|1{>fWq%s!SCAIRKbgbgF{ZMn6nSX2COOL@`7`TcwUL-<Vp)YfS<0z#PHhr(w9V48@Apu)xl#@AoZi9T9#Z++iZsu9vHnmW7pe+s$)d9jMZ9;#iTi#$JUS|hX&e!IR_6q&<Qw7M0K*9JeIg@D~hbmBvYz4E7(Mr+0i-8{mXiy`5OZT`|IyU<1(~Djze1sbqeI@7jQmXJ?JW1q}!Lajz+x4k$4mNk1pi<>+$^~y#tA=lm!-yklZ)UglS)$_UL_ejx>^bFl>Q~RmJE@uEy+Ymrk!MiGCcy`lxM{X7Z_)gf1fE&+1%Sd%mUvCUToHh9O;5Y10&q1EfZ0KX4>BYAe94|-Iqyzrw0~oJf_Y*a0Lt1+@-!#PFb*2R*i$1~e`w<z7npom7qWGcKg`BaAlTQ0G8+*k-6w9Bmb+P7UAXu*LBz~Axj8LDg}PGr-~y1wF5^a5ZcWHxiHPLV%m#k#j3@w0a?+)=%()O<q<~zlxbGn{XXRW$YRo;MUw<>QR7me)#Za0o2!yDY3E%7Z34j0|nI3fPtuOkXAq%m=TTH0;gWk<97_NlrCt;@c!@@Te-$5|UP=SYwS%AV{HlxVo8!?fdS*-t>ZX+N=N}Y@^AT^OWqO$>l)|}&E53x}Y8xO;VkbvUZt6m&0rK1`R6qX>e)=U2#+Q<QY3Do8_+{~|RKwd)eB_o>ek|BToap!8)sJN&hB#ixa`~EMpN`=(L-ELH^1~4@s&W*HYXiKGm{Qz+L!H*_fS_?uDkk8745UrkzT_XHLg~!_<Jm-HNI)Yqjy!Rpt9b|cGIIN*-jN-=Q^A}FIw&uw4jex6G{X1n4oyYEb4M<9)yC_euf2f5}Cw=@bm;P^OxFkW`rEM0{=9vqrz^w@ymL4QcJm2W-d<7jW)RQ|qkOFzvAuM^fvrRGgeP;Q&0rYjkyR0z765AE1uU~jzltZ+{4B6&sa7pL}uMP@>gaeY5MsT|Fwst^`ergo#Jh$a7^<~xEGgxUlu!VM~IO{|*7u@oi<|bEczDkCgM982aT!O?jx)P6`R)ZQ+5=+R+<jdeGdi1fOg$AJQPdwf~+#<`+5xS9Q$ArJA{H=0sD$a{`s@@4!SDoK4!A>|UvNm#o<!W=GSmnP1#->J@$=aq-!zq)c4M#T}H3ltVicW)MKbgeTyS?cQQ32k@>{*@3mZ50__zBkS-7?a)M8^LV7hf4kSFGqz#S*kBBQZhr!?turmjG+Lxh_r1Y+@X_-*bwoE$6=*r06{>$xCPjT?c+^r^AD*|Da!Ei|F{85tS|iZ;JHlV~yK3Zpw$c2E9uaY=QogV<j|zo@2!|E0~|fkb=hSQZ(|_tg@vjpD2aY;@(LPhmc^8l-^Ex9B7Um`X~F&L1m3OG6|neDFt=uNJLh?_vyyDPBP)&N|^D{>P{Yawgqnhm^ED4mY}Nay89qncD}Wb5;@&K-_vo59G)2c7jC{ns%ZtAHIpp*2!exDt+!;nq(?CqHbp>Jt!7QT;|0ZX0+zq2i+AI2g0Y#h_S&UGUXJ<L0Gd|<^AH%|=a)nlGYHD@U!cHTN&DV>l2N2H2A&H*Ggimm>K-j73k+bZXim$Q9ENFa3&_1?6Nr8_6yj@E2SSWRaX??@4?I>h5${3Klgm^8fD1KUP;NSwEuVx3pyeb0MAgbnY$^4P5B8o|=)PV14kRr|Sqc@VpCxiDLmwrE7+@b<7`M)pFUs8n{2xzOLEnanFffSm5bRda$LEPpZ3JhdbSj4r@lkj1%_0K>^Q^j@xIhN&lA#m!gQWZDEPL+2^{c7v#Y=x?d1BFEM3u1Kb|F$R!5chaiUhN5%W&)4!PsP^Y|hoPsgz`G;2FmsSgUo9n2}_bRs;qRS_8oxf*C$T?{&}$Sz-#rq92x@&rYN7Fyl4(N^2B}r@cKnOH@s6k@V{j{umo4_$rgta?S!+e?hh?f>F3XQ6715SPJ{O$jp}KPs`9*cnKIwyHG%5I~LgT(f?vTPI+mJ#yq2*+y!K>;6kw6X99*^{FKu)*gc@Q=)l>OWeh5SH@e~|%SP+UP86_Ev#{#g(68ZokyvKH?sT5wC|dfn5kqaR@|gsj=5lP}={h2fKu;H9Tvo8Ch#GOK1*~OaGU%)Y7AEjYH;BD%v~|j~G%F|ma*~81J2>dRr%nMJ2+1*=8PSk5FWqT1z6?SMZ?e>9I%^IH%RByvMLX^q5S~HaB3qYST&x`1o=%_96t~OeZA5xR?uMB5o{2?_vu4_zGw&Kb)*hBqpJaU|z8pY3FvRi|Jb~lDtw&`Sfj+U;$`1q!o!KWW85b%#t_E!DB)^-Rhsxuf3sW@HDwOCHa0d&2GLM^dx*L%Ifkr4HnK4%cdYE_FJm}<nCaCc3d=4pF-U;sF!e*0D@NC6!PFeQ?A=@b%Cd?e28+;o;O?iqnC1yN1$#L!BL-j66MA%RWC2X1>p8=61r)ooO6U8ow(2-o0`a~i4b3adRF7c}*Q3-xA^6#skHer0VAwlSLaM8g*Xm0wr9~IBdK(p`#AGBaY-NnkvQ0p%1gx&<T#w`6t!cqL$x(1>q)a}J+eHQ7h?2MLIshwAY8Bi>>+!uSM8t&gNz6}f4uyE_<X0_EP%P^LgJc~ss-!fAShv$y0EafuXu~umcNJvuaKd-v(kO+Q53=z#N&rE2K94L5BB;=yPi+@HhRz=Zx?{q2J_%8?n3m`DYIzd~pK(G^TA^NUCD4L_Dv*K-<Enw_NR_W9Pgvd;Y=TYa}Suh<?G0IpTR)ikxt<TRehR!4rn+Qmjfia~STohOaYG@xIeG;~59Hn)TtE-@VnHoSo$!HA}*zKpaT`q(}7pvJ|y*)!23kyqS5RIrnp-YwSSt_-|Bb|zhAP%aeGoy5rC&hdBErlyjFX=$d)AGsmH2Y;6(hLuE?E-J$PJ*!C%P@ksMJo-;KF&KvaGSxFBPAKx+8TXRQSdi%T7QXlpUn}=3PhgN#>wh>D!T5D+j8MBjIaJp)AGLXlR9vFUSq>gizs?6qqws!9-Lv^;G&=F&X~)QpSlPwxFouGyRnM3RTwvW(t&i7Xcuin)O1NSQcVljj5_r~8)l(TJ}<PP-9zbJz?0~ez<+OEJ60jtCkEkuJsfq02GCPJd*s8fcfOG13xbbxLYoqZWd=?Y4{8_4>Vx7s&L>#E2k&)|m{p-Fygdl?*qD-ReDzRHsD{h^3b25;3RXs*?)V^i&G$BKU>5k-q0Zi%96TomSicw0F6sfYS-SC1OgzKSY7PG}Qj6H~zmxE31<3%W9<lpS1&{$O2+J6YSDFc#Wj;YQA+9EDhU-VZ+HfaYPcT{!6=EQ>F_H=_UEbBwbwAZAuDf3|Dle1?g^j)q9r=e_card0(Kcc<)|V`EKAX*j`3?}=at2SV`A4!c{Y%OpIh0==!!qv$ts+x#yAs%vf(CRU9;0oUKC+6|CJh5#&o~JT^yzL-Jlq?;`Kpagh+gYuE6D3~SO=H3oniI_lfF_$pIYQVgk3ADM=q0_&_SmFv|wk0z8siHsV`t$ZZ(tKE}0kfc#vgV-&jhB)oJ#0=*z1kmVQOEp?#obzYASoP98{+J4S6rZ``A>C39TJm3$X$;SOzFVSd+tIB-jj{(t=qM5%kJN!mcm@8d}lrAkX*ouEuJ5<dX(0G-w}zzsH8DD)iGLkHllAc1_Om5$olI><x#D>V&9h)piA-!R{q=#%+H8G12-V$w`E{v-koDK3lk#50_W(1h(@A;E!pPTIf)lxXavhnsfA2`E;F?qt!p>EZ0!@QtYgCyYlMKqw@nGR}f4H1S`$)A4BQj0iN(tI1Xzn|C6c8?CaLn>XKgMRlk#WCqkEPdD0@*Bl*YdneFCfJYBrNdejP+{yWg$c203ScVVuXYe7$Wa=bwnap#<lGWUmLFEp3$WY`y@MR7#Ly^C;9h?{V#l{lt07ZFqX9*c;d>)9AQ`HE#cp6!A<D?K-Qp7VwfV~(}NAF9_m&}()UvmiWt0ra=n0gQOEbE}Mch{UC)ULH7jn~poiU<{gdR${cj};qvFKS8hcBmDkBCm2524o}v-a-IdG<M2SYPVQ7rLhM+0yVH}KoYl<Aey_SDaHKp#K1?QMdOhDNB=p_*n2rm<l~vu&=y)ycEm%la=enzRMUQpV=5}^sR)8+d7%Ol8owd6LIX-G%O*)IroSh?(T@Uim-Cw&#fuB>T;sb2ork}2f|U+Xy>SQ0NY&aEZih9FbxTDVQ$Khpzb;8?nAw|fMHKTCdQGD6m<>j%_SJc@6txf-=)zzMihc)JJx9lt?5qKNC+IhVI7HHaU`pgDRPMugH-^=Bz|6Bj(V#SOOJCY~pR^L~f<pNdhjXyR%j0F9EQt6l`7TWm*MRaNg_h?FtWHxNE4AFpS{3hxaTU8XtJ>cDdMpM+J9Y%TD^t9k?|vpey0u~gHb9fN;W=66HCb+vYNHf{xTfN~n@p674SYZAE{H~)9)iQUB=LIyx!3FGZFd_E8baZ}5+smMK}lHeg`l%=<4P*<W>2HdP&0A7xhf(7`QHsgzl6N29?Lbhcr47R8hIjnM&-R}sTo5FU@aU1xB9e-;w_f%CH@o%TGK<TlXob{947%)g3`ImhUg_U4b`T+kXyrYsp*D8hgz+;S@2*xE!QlH#@VLp=_JnXD?2%vKGUEY+SZW2&GZb~LoIMGZ(&k+pIr+2t$Yi(CBj&4N~7I`BK^*7LU#s1%1>|Y9ufp#E_*u0cWnUSvJGCd_`;3Hgh~c%!_CdN1?-OacAjgQI4BR72ddYV30G2Tg~Nk1#lzv$VO0GOXZ!-j22`gp!k-*IU!8@fFJeLH(Bp!9Uu(M}G*)Q(cWXERzrH{iIQv-SE=QBKca49;DL+NQwR))axxf=mGeQ0eGQ`GV^r5JeZ_a^fLHVugaE=-<GC#syW@W||-I*j}FD7jOcC;hIcIP+{>wG)aEUBqA>ku@jdrDj)SerY4zY8$Zl5gV6*$>_Gze8hxr-XaXsZ^8Oc?O(xO%H#R(90tLBVidLQt4@Mav!AJd%8X6fUn|u^o{#<Tf!*>3*QQmzU9!;_0w~O|55-B9#rqMaEh?|n^A#A0GZi2vyBlg57c5^$q}eZIb!s0eoavJIu)k>=s!GmVR5RFW+22v&-z3>;gg3Zt2Y{tl!_Z1sE4vA5|ZP-Ir8aJK*#aezqccDVmJ{|@>%&yHdKdpghl&BlazzywKN&OGsg_5A0kY3F6BrsdJuX5f{pX3P3Me-0A*4ZawNWV;@IMA1P4`oonc$)rrZU_-Ab9%P)-6++7dydZ^GKpWg&7FVo<b;8Shk;g#7WhBUfg@@Yn0F$FNXh_@DwqiCJ}>mokcfqlD;!BUPCs9OFcIRbz|6%rgX~QNz}Np@N_n3UL~f$77tG>Wu+<{$g^vFQIlPAyIcO1!h=q$HMr>YB+sz|AJlCRGnQwBJ{XE@I)6vd=1i6STw}Lq{P}CJqz@w!!K(7*+p1qGdWh~0<JJswu0kouH=8`7ZZwUxH&TmCf447E>05@x<*}qEw{0HFK)W_7Q46(u?y92w@#x#=e1a;8jC8_{>-$T5u9H=C(~7`Z%P(G#m#O18cVwf>&86xpHwZ{-x=A1-neGZ{5&4R6AHgK$k2n(w?M%A$^(I!BmA@>0%)*N+d-3NagVENL9oO`35lK=ebQAGKiM@a!@)dL*OijIp=FV*D=;_z5MsquA~2K~2zMtrt-TmF{J~CGyi0{^%B6dRLWg>;V5#JKIXw|zV(FutCv@Gb<PIRv5qBF#{xn!tb*VKm*g`QE-SCs-+1sqSX^D{xh?q(rIQX#$<)odK_oISh%FL$7i#L+iS6!wpyTuSvC$XSZ63Xk0zcPVA8Dy=R8y}XZ4k~kZGtCqNnBo^mO;u283Z(LEI&mRE&nJ|P?C4-1Equo>#h6Zu_r|_5<M=6c7dI0eic;^1d6Jy3@LVP<y-#!?Lt9CXjSb$MI%HLJlptr`w?r?FE!{k~IaP|H{z~S?<la4Pn^R%12LU?$<D}|fV)Xy%j$#wRi}2^^!xWWUju*m`<%)J9v=n-dueXuh*sl*Ssd2DtGXW}7OED}Zga<gP9r>re6L?V}J9%x@;}o)sw|{FcxK^)|^=Sk{hK|kmz``uu9pzT*be<N_JwQvb<j`Ls5*yP_#Y|43(n8$`hCoKArcw`3TzVp+GU2v48z#A^E&E1kw=XVhjtNQsiwW2K**!+xd8uJ@VN@NJ^TR<j^_GjtgVmDrAF=XptF(9>uaXh-&D$OK&d108R#<)hy_@#G0c^syE7~e$3FrODQ43imq~?tXyPuzhBqfu`<3Q&Ei0c^T6$}u^2Wp95Lcm<|QPd`MdAr>Cauu)FQohJvXwd^J5hh0p{Wd6;bJmerm|z7{Zjau;qD_{(sFl5|=1s}LH&lnt+VT}q`2(jC2q}kM%OMz-(ps(uskc+36Ac&oN%$<JPmbP{I0Ilz^WV^JM@zj_q(mkdYC@18B->2-3{!?5j~=w|HwHY@w#D&{3B!Pbet-UE3GSf-7wqmv?`Wyi_Vd88?BRrgw!iGGzv)1OQ(&2LOibiPSgi$Ov)W+x>L?U;*|%Dz4&wn+-dZ^*qsN_|VTrC7DZjPn&;`gyw_=$-!nR?F_?fHN4w5vW5^FYa@eG$Kv+FHPvPI7N!uCGNX9fY?6a$)QV=cis>xCf_`2;eHlv$iiQ+VY<_ZDL(guG^i(9!GD{&bw96lsCWH<Ky@p3m1h&<k}0ty_W&?rBWq2A0s2<7~kFkozS<5GpQNWB@9Z5>~hehJ@tv*d(?g?#R{_Og}@{n7V{ylBfjwVI`<i0}B@&=xC6#atujxIbStJO$I|~cEH<p!>S4V*p*l2USovyv_a--s&7SwO9Tq5xsBpQD4>(qo)m8|9`$jurc+QlAE%t7f0DZ$2wh2agDCbn5;AZRamP4b_s!$3krpAuE$p4h8>-SB(J6eRowZsaRMUxbqq|2dXd%K+4zC5}8efv-mjrQnmXAZ{8mD2t!ov5m!}Qj^OlpjjElT%m+HHbH7xRLcnSFO=+lf^S`EAsr5J2tsVOexSLZjE6p;Z%U{&7MHkq5GC0`$E*(DjRDvVrdc!|cSxUN6_ibob1Q1cW@b%EtjZV7oBHHCV=kSV=4G6_pj+NIKMx!4-115F2bv_4vKUko=@|e{~uxz&8LCm!&b-@-*UpEa2tbDQ}dYS!Yw!s&@h8+FaJcuYQ?xRbR0mzUj~D*Gi=M5c2BX+!5KF@xx})F!eOfOfSn6SxDz5TXlgy0(ld9-5F&St;FRw4&tvWpge=K7sm_(ZBJFTa(Rj6Y~I=wa0;@N$vkQaF0!ZL5MLvHE?228@sCO=5`%3Fs%DMof?7bPZifR<P@q~nJH}pg)Eo*jh0bjo#0zlc<zF0r>KCo+33V8ZH=SWprXwC@O{FOy43h&Q!6>JCGL<N957l}11Rx=4#t13x^5ob#jI+(u%iJt<Xe+M4Nc03{CVvfmM~+(cACfF9QaCNrOIzs%#RROjXUf`VjJ%LZ){+Vw7O~t5URcAx*EqV*k`B%G3N7&=Q6U0_4lklb!1@t1F@T#ZZoe0C(JM+g4170^*R8j(PY=V6)^O%>#L-9<9Awb555=0GsyBbD_Du_p&U<}R!5Y=*hfqeF3<a_FgEPCg>^nP6I;y4^^G<y`sH>-FFUChm{&)h+H#s|>wJSu+1QL`TNzH}c1MmC^keZl1n$ABT6(tj>g<N6xQq42W$~!jS(x~7&EH8WQ5S7@o5k(x|gkEQz*4c=1X>EZMc=jSbM*e!?mN0s&j|#zxcpKmewMjXBc`3~A0|G=Y#x-wreg$B9CdX%VR1ZKat$obiIJrPI@Bn^E5^*+KGPusej*(Qp3iEt+0xRJTnJjN3!nBaZms%er-r7ipUaJFb_&I!e@>>H;_Vl4xwi^se-mIFUa5<EAHKDa7E>bIQMw@B#@cWizcuZ#_)L)aowLo^Skzs=;+ZZ>EQf$ntl0JvWg-rWspp1?Y$NbsNnBYr;bc~-Zc#-@=fSg7uJ#GS$exMi15Wyf=h{?;YKA7z0<~$er7X8Fwv;~X1Xb*Y20QSSa_<D`<)4IBqT{KA~rM%((CQ^&@lFP8yHwG19bt<a7!VUre5ctE@x=Kt2aIt}69-0j76OM!>(N*Bl97%-ye48i4NxEB}*rpvPI>xS0r%>Adg-Kgr!o<CNH@^L*69~!klj7pVfi1S+cR3evD#RWU1d*C6|5nFi=A^Tt5o@UWa{f!z*B;{`X5wKsL+K{Om<|GMMW&#`RPUEgD&z}Z12FjKSh^=esjZyOmjXJ>m{F%>IDBSQH^w5P^owQ=(5ifkcjrL@h1>(s(zhz_FIgHgK-24ZeStQJll>PzE%<SkU;3oqBsdy!J_+uo`9Sh9!nUrSm>WQfC1r^(7DRy<ETl~x7Rc~8#Ic+`+qVkabRy{*n0vGE(I`HHilMC3_sAUAsQ~nbJqfM>HH5+m*o-+^D+XALRjrO&eTN-dfG3cN3lDa_EE_Wl&Z;>{9UZjxua!|SoE^sj9<xlGrKxOq_Av-Kt|gx*047}P7Kp+Y3aIm$g_3uK=tUu~iP>>8c|KNhq>Q>_N`cJ`h+_t21|Z2i?RccU#N#>PN8=hqtq<6zGxm@8((3c{QO_Svm#m3vR%I+gzc~X|+(BphRZ`hg?gkAf$S15v(x}j^S3TsGJVVCV#+EWCxKat^F=ft3sG-x0DS0da{XR||*id%CI@6EB&<SY!u!kFcMtFM(I{JW@$8NA#GnoGDg3{+zf}&kn>Chj!kD8Mq&)FC`i-q}5bIgz0K?S`#W%vXKGC@>sa<5#d#7Gd`Yi46`+aXD4cKy3J2r}VP*7bilUN)0<DQVWp!N2$>LJ84pM<Bu~?aySW<ah#tW|bzPM)Faw_%eOQV9ccS#be@7oaP>O13h3W;=(NybMNWqP$x`8-6pc2i{!K@z9B+?conmrc)#^PgEUhZHghl`Ubk3OGXl!L93eR%Ye*dc3=j|uK!EK}sewB5PY)uD_(emn{H!19`+i7GOKawqUzJj(lv0ZPa;LrhS&<q5s4Fl55CRAS-~knfDwic<svHml@p%>+C@?r^i~!Hdh;aebTv^=>76}MxEei_^i>jikfKsDTi3y4l6~wSQ5X4rMWQaC;@W4S_u1R)lS`-b6gt~EKi9AHt3JZn9s!AoU)>(lrIF5&0tvx6tNg1E#@jM*7F*+U<jN|n(J-+Ym);$Xi&lC}85Uuvq5#u9LwAZh|f*v8X#5Zy#XhAsHjzD;0Mq<^$BnUS6tB?3tcsiCCH&<2VYOGxGfnt;#Pao^SMp}>r$hh*!DkB#f;>xNKHBY7{Pm3iC#vxfcmI;#7f!113Btlg+G!_~njpgC!=)=*_)}T3%7^zSdJGmG-`Cv5F<>7tfggAk5Bq~UO%>oH<Rzu&mzPxP}@+oW&0@+`E|6H=qzT6Rh?R0&VS>6R(d)t&mpFjJiz7Q@uJ9QpGEq8OjPPzGG*UK8isuYDeTD<3eYbnz_If>i1u<3%1^4_#45XjR9+5I|x|5h{GNSk#Gs^kPj7`qRjwQprkSD$8!BXT3$o*~n;4)QNa1g!U54f9PaUvg_uN4Nnf@+V*k$arZW<KyBV^&+pIqMVYfc2ktUcF6i?-!FBV{BcJ}FGBK*vgG)g)%gPg&wabBW)yBNzV7Zjm~Zt{U1kb_xQIe$whRl>opc}1J@?aPf^a+#4~TCzJs2qh6rtjea{3I_MI1kN{TJFU_n9A0kNv%OUjAIVV_)r&fxeoy_b9^)Y$YNkj^EXNKlE40>2I2w9%so^M7tQ6iM5)|Qzm<-#6-^!2?@x{+AVj`*?)6oCgt7Dk0>U{nw&^EISHYkQrN7zaQ&DvGG1azI1eN?ayS-?28Yaf9_Q;V0x59eKiK>*!CK3y!S;FpVqh(QHnpE53yc2s8_0p#JS4V>k8~^Ah48FrdG59MoUUw4*=MOY!l7@Kq65TQ+hwjz-6cVZRzI{LbCE`WlAnZ(medcEAfA+=Yd(^iM$*f&2S*<fky93bJyv+}%jF{BEXRHBH)rSLa5xGO?S&BHcA~Du$i7`)M=fu@#UELTGoAb;8IggcGU5PbMMOkEkDW3ZOqAddS2bOAy>Grlt5Tl|g@ZniEh`Zk&P}bf#|(=EOMb7nZ5dTx(m&Yo^wl>pG7E|m$yrE+B!k63m%)@$LY}ArtB97N3kC~=ghWeJS5~#vX4hCNOXV9NYGaA8{^B2ekaVFh($-=G2sEpugwvyuv(eFU3bWsn96ogSG)KDc9>h?^$Gh+pBqPcS;jL)qa@&q5NK6zk5cxdMf~t!5ad43Fa9J4+BxH0DU(+=)F-1fgNZLG>hMF|_KqM+AB&kb6_-rr(tb~|F@+PKI;k9@kir5;(v^En(Zk8l1DIp^=QVa|EUsHw1K%!!mdW7e1Th4#`nptx@73#zf^W%oUxoe|<HtDx-TQI;x(jee~$OKT?y{d!jo;UbC-lso#J9OUakqM+ZFVkn)ZXJqr-+RZFI(tn*>8CxVxBD}LB<RqswO}S!hI{^po>WuL?fm7+Y_m7k%+;QIuRHKGNfi|h!u*QWxRrqu<66Mk6YekQ3A0}=JEfcR_rJ^Qy;44J<_~?M3XKXH+4+(Jl9t299-naEK@p0C&e&2tr&bj?nJmW;py(R|Hv>aQ(QgYS5f_Q<8#Djv6y#;UB<-)ptP#@9v>Pb8klwPmYd4Z^Dofl=>ZYl#qr0&-TUF`a|H9_h$$1Ad_mB5fYREi6_tWC#Ak=*I$ntP{r=W<orPuqMrmOaZ0wK3A?}WcO#d3z(i82|f`9UCsq6rsz!pBoX<rhUj{VbiRDoga*f=yxLmR9d3zoc&cFX#{lnHgtVo70Ds_Zmj)l``#hgxRLb6l%6A#4<w$;wa^(>$)<ig)rhE3{h&mCPmT&(e81(FL$qdob1}NHgk|k->eiJfJ(d>5Ax2tC$M3^42eW3&i^1(n^2L-a}M9N_u;d<cKw>mP*`0+;Q)xYhWcv{TiJ7=yL`~8Hg69csQDZiB*+KGBthgLL8G%cVj5|xGPLDFLyVS(hY8kVj0+X+L?*9GO$o^jl~%)Sa1>%(XuvFm2N#A1W|NzY<b&Bvxt66`l?9SkE4_(<@wj^ue@5?=Ydu&FUJx_gJPiwRLT>W0=;6QtK@WATsYR*L90Eh@(F}6H#_ENo(|L_Ws5DBN&C@W}1GQ}lQ(@Ua7zDC{CM2k;${7Xg!C*X@aXSrm6(h#j>7+6&Mk)qoHGMQkoX~j>`oKWiU{f7v5mNwz_8Lh9AQcm>Jr68GUACYYRJr8XT4E<ZMt8_DEi|NN0l*aq77Y+6BorGongua(Ne#t$$aDd`N6{1%n~i1jAXityf32H0x!*B$xtUOPwbbC1X!lcXOG#QO-40V}xqYb#ud}yvFp3>cQmacrRp(AAyA0dH?A<KyW(=J^6cH<%B<S-^J>@#{e}4GbDumrOs?VxZqrzL+rL4>*O9WIVefP6(%exAvoFuGP=52r7?Gfx-34x#AnRAUji;BNs+5iqbt5FkHn88r>9W@NW7bnEH;DLw%6y@3WGhJZ70Z$?!u2a^h&Yk($`@n<qE`09c)BY;n3yx}of<mmchRLKMN@2>vh@<%1ad$-Gk_pw;8TM1ht^Kuc`sf96sIo*jm}=Q}KYiF3LvFtBF@1N9L111lPz8y?zAAj~1DL<4gqIn{+khUkFaRJP6w2h$a4;5$5>4HGlmQ9V%aG;6NF^jraS^h{5d;hj5P$$e000C4lj4?tW8{+}czVVPF%g#+eAR!!t8zVX|4VBn^oRekI%f*W38MOWs6!y8_vhfqkuC7$PfdkIRgv@z6~v&bE)VR?J}Ezv!7zGrC_<z~@LAhZqHXrM;i9m3=1w>r1&(%-p_<A)UU!q?N+cSii6&TcT%tMD7j+xpbV{f!{U`JA8@Si{2rbP;maWBcn9%u-pYa!1vzx?rY1TyB32LRoeNRnXFqk?=!HyzxzyjincJzCpn$pAS;253d3>Z!Wvu_~T)4juc?DNQM`m~V!qQd4XBS9(}sbUkZU0JGSMD`zPd=Rm(4j?4h(gt#ID*vSi=N*%xLWF1d5tH~wd3V_fp*X|vx6L)^?Z8n5+w?Ez??>^!^dR8Y*^OVMwhgKUKj}#Rx<a~K&1hqye=&!)P7<P_>Q8$tW7XTN_3Ip2Qm2J#W6^fWhGytTEs|uHkQU<;s3l04+MQfx4g9C4MJzZ8IeV!yabUiuCSl~M12uO$UNB}d=8b^r=Xs!6Nu$kCR3x4;CuJ{?iQp~)Thl{`EtXhZ-AzVZN5%K9Z!n|zEQyST=DkI<n_M-U<}^)G$AF0h$2E>jeiTfv_x5&FN@}3l1n1MXz4+G7R(wgq{HlOn47?w30S9iQ-*p`K#Ddoo49nsfyaWXh?5M5bX(1-LoPR~<hKeYg0RK(I$_&+io)O9buQ18xO?=A@$pL@7AO7LquTkRwtWh9v?R{?Sh`0Qc>TC}kDF^ccJrqxI?}S5bv!}J<VM-bikrpIU>Jdd;!)w<pPHOHyDxZ6hOox3HjZY<|5%$QVicwHP160EwRrd=!fpWVV_#BW1Wh&sjUaxQ=Z1BFHyvFd7KJSKah)_ppUg%Yv7r-zJtZ;aI%j!lcT;f0*v#kzmTMd&|v2LSpJo}L~3M|M6D;AIs<8E6;CtFRlY?+=oZaLq}tI`qSp)9X*Z(=R7wy%-m^r~H*AF``X>#@Y3T^FLW`^f>g%S(rHRY#zLkGwXjN>Amm)t!=qb8I>@^C6VPP`H|%<}+AY+LN@=mTC+LO$gm{^_P_W1dRFYc76ME7vB4rcDVmTQT*gkJ}*xeVm;1^WvP>ki5X0B_z2GVf~wI&e&`yYOo7r@<xy$9X!Q4YTbo>-!E?7mf{mhggayNCn|de9x)D9<uWEO)YWitAswhU?K^rAEyLPW2;Vd2<uizXLubD-J+Bmb*;FkmCmCy)|U?V4khr1B)lLu8So{+p=2m+f+<jZgA>U6H=EmhZ-236koz(n_$26YzkIAW!#0!Q|mivhO(WQSD^=(Qw-IeF<EL6Zn8RIP9q!>~2G)m_B=5TD^Gyk8^fg|C=Q+oiAjlmBSz4}%d#1+>8MPZ}_xJpe)guNbD(Cgu^tnrdR4z6|Tb8s8~J)wRE82}u_1hjt!kwsGciHi^6icDy~XOA*@u_J7=_`BOv`@Q0dp4z(Xf!124r@@FT!D2{#gHF4nbmjZB-XP|a83rX~%fPvGjD`;u<`uL^``&`*syAyjj0NZb*Z9GVMRH6|Nn6`L_*Q|uvt5RRPZI20|zD7ueZ2ERNfcpZqSFf1J3aB16jr4$SYB%}^_t+d`f|)&~6&VtLIY<=KyCyFejJyHlcgsI(DeP9f1SIQ-&p2jnk=MP)Uz6XCZ;0|X05I>{olz8`-$E>Gz)&D>=E~&iobRtMH)$dmL(9n7cK~zBMzFxAM7IH!XqS~33ob6&m}LQTiW5qhWhSb!Ia0cB*a5)`5UneQ$G7Hm8%{1A5P8=tw1|)2_kW9$p$u=6X%7K=k+XZ?82cBmJ(C0KG<eT1B(U#-VQV<FPMX7tbauN82COXE6c&5|j01sHwrmo)n^KN|fyIFnh=L1D`_`=UxH}8f$A+Opcn*0-evhpNQVE`}Gzb$YplCu#?3kOA2+t>|{$M*j$_MC=)_v`1C;w++=@}hWwDIfZv%Ep|hbCZ{P5Z3*|4C;VK7?1X<4-}#c0$l#TD+CDlkg0qCU9Qpb$590BR3FL5Fxzx#loJ@&oY%<VT3W$<<c%E`f{USLx`{{VDfBzxvu8@VC+$X)t#>YDK}2&nr9|R{0oUvbaLfy6vz9;K9C}M7j)RVTDvg**QGIpo;j?<Nvpk*V7TsgYj;u$WQ}az2M@I(6^pX1IrCP)b%Sh<a-+@bm!FNy_P7Gd8=n~ntjuOI!fsx=?Ij8D`nOx`HsXU~o!ke>iR%Ub=oa26xm}a|qi+QGSwUteht<hr027@+I!@t)e>Rl_LenP56X1T|aRd|Mto<|BNND^96tQs9M<VKhpu3M=F#};u&{xfHtDgPZk%ZmsWJ2Zmm7}FRu3RNJk!dui)FPlcU>A|G4r%_0+pz{kK+mPs$*==fgy2K4tCJ@trSu^5AxWi-fhTrGJiJ)NXV<-9DMfTiH4sLNT!xBDxXyE$@ji;wdo|D}6iWp*#x!}K%w@;f$UWFBvi?9Q%>t<mpgaqN1*TC!6FK|;07aqoZUryv(<^Fc07MZ+N=7(oD2fNAMT00t`vYWSPK<c^RMT@eG1Mx5Ka$of<{WHtR4}|)J<^Jny$^wEBb4Q|DV1RX{JtsW*DH-T%kGh2NGbI^+I1y~WO9PE66}CbA(AB11|Wo#PYihrvab&Cj%a-Vz0C-t$06dgp2<>GarZ;Ef3XOydt?V`fn&H1>1P@8JIj|2m|W<B?0SNgc$I@Y06Hp-D!iOHt(myytsl&??N*px^a9<#L2Slerx;q9Nod&GwDbVX?2sXWg9A7~Xao3GLpU;goxizPU&<>_Ou0vAp=hd}qf!!OAagYCl-BpcJC#Ulr)ie($JdQlVNnmK6uAskzrS2I3}4AS$OlqmbHXqtg;+ml){iY!9)pSw0+RxTE>THvZ~3;uq5XKiHckTcpzq0^Va~vxSg(n6%9`_FecX&(tVQBi81eTBz*Zi%4B4MhZUZ116W4{}0Q@-p7wg>1<Q|B0d2O<?i(Q{z39p+J@ezVbPInI@=S`;<*3O>H$`TXsZkMVVwE`xIIovs7y5?{`&FzN}QU8fa!A1JHpb@p`?5+6aUHKdmT%|*4tV8!?RRNgZXACue6T8AT;#ly{;3~ZkM-Q?HlQ!+22<YwW@f@acWvpE?7!niKT(5g%TN=s_4CfQ*%t}3E3-eM*ZLOU}N)QZ7&eliftt|Ud)9^YN2{t~iA6`@sSQ24u1pig7mbxJ)IJc)})oS=d`yJJo=j*$e$V9DkK-l8~HZ33aueV}Zy2PDzDu53?hfBm1Pm!GARjq0@^DLpsa@is+x0B?GB^@ox)|E>z^r%!}1E}(ahziv&Zj%b!2vzaxaM;*$!1Al~rvp<WPnbRm)7usSrn)PoyrjO&+_C6?KxkyQ#yk#&rtX-y4<qn`wGj;rViKKDZQ_2D_<YhpgD^Wgo*HT?8$}CxhmVC$_)rz|MY~KotJs+V7E=nzPe2veU36|(70D<4OcI%7oN8=X{bXbX)DHEb(C<uBP1u`t5?dA3s;N!7yRvP~wzQJB#O;u+djU6dS$m#1Bom%2-SEevdxPxPmR>xCeTYS`2(<Uq2WGTkLr<7ezxAgjPP90^k*LLRmavx|6~LYgrQk=sqW)S6qn1o5wz-~kN2EPrV_Ro;^Wc^+=Pas<d<u7w$rNC4qt6*9+8$IYTyBme6RC>zg*ddH`dl)nVGuLm35l@<(UM(RGH=anqG})z<QzvIDoBeZ1%U-Ie0DGcJ#9;Rb3F`5ijY~sor5yx9aKOW#V~-QjhbG!EH?tJEbD-gAIt94fCc@coesZ5*ATX?|BCt)Hy`lU%m)J~#5Qm}M8T(ll99*vUeh%tp`MV5+;&JH*-+y@(C2<56Ead-BWnd6TxldUYr_~<xzkEVCz-NA?W*__8Wn{oZU>7a#@?G<(S(}J1M3T?bsDeHk109puJVtw#Bf@Us+P(t@n6I!z}F!APcO5~9+GB?FG-u{ub!dhp{)U0*q1fQnagAg0(A(V|1{(aNg)0YRaKNfnAAr$zHkg$;n#&4Oc)fSkx5m`g&+GYH>(;P17Jj`d{}`(aajj`Bfu}rDY}diJOxiMPDf8`{(}SYENX=<qduGmKp!6IS-Qt*OY?lO8NmmLvI~PRz6x8P)`=d<DwuXIR~*9slQh93C#C7bd<99YsZVkN<@KKgyOr@k7tOH5neRPW8HU|Lc)nV5_~g7J35Z?%m?5NT&BXOIwwNXKxy-tv64z5tTWJ<k$TU0LXDJ@v%8q}Q(r3u_pax6lyZmsXdITEt5lku)RGC-`6WMJ-+gJ^t%hH2rdodllRlp`WRWR$`)H0@-|B)eMI^x99bb0^6sniI8b>zKP%^{@KP#ERjeHvh1%oV>;Hm#7si0j!RG4S6j4lq)m8MO1<ZiJ3jS1rJegKQg=V;$_8CJhM>`+vWd`F`P;E%U`B=>_}0-l4Vor6a$u1OTZXJ8-{p@OXj5v^!lY``aFIqtA?eDmIwI2lg!myO3zN$t0mPB3B}rc0UA2ZGW6p$s<b6rdDXfAyM<E3c1nYW=Dalc}@|eTnhp#di3uED?xQ-PJh1BXz}F%ejMNi{1rr(r6sg&346w%j>I!+nmH~CapWkVc|ItTB)d1s2>#B|S;T=!_towT^pw9>f*aQy)JJW^24EmSquhu+lOz##Y^Cs44#t@@wXs0$x_F?|46|(AhSFPMoFFdyJ6hy^m0v;?o{h0jM7<Rg={IG&S1vVSY{K0WuzqRmlEE}Lp3=W!bm-?O*uV{5vHb~U%=IVnCp!oHJqi<j4j)<Lz`{>gu@|1%0ErUy<3p4Kh-@6vc|c&!LASf3$@=tlI4(MGaT_a!E~kk_yA;5i++U6kZC5tVbtOpGTvC>2B~~4aOHM~A=?Gb<hQL;?Oj9WH6UQtp#_ea+iOEr=y8233S=UU>>^wQct%qj?bcrb2r%@F@tLa2@*=I7kZ6V<)Qtg9z_MwM0IJwK{jey-zAS<lzo}(~VZmSMz2ff@jD<NCcFJ4h!Sxp&r%1te4^$_8i|K)xiiwVdUxSo5SS4q>P>v6AcJS$vA3A<jTl;G4=oDz6TqqZB8K;qRNjZXx)nRbOZsLnWkb?p@^)@L>ovLk*j*ZD^A2Q-f7q}Wl33mNz#j97#0x@$kQfPjc-vP?#+;M%W#K~q#s!(O%-`SI+vb4_`TX3jeuav)na03^2Tga|BMw3O?H866b-*lh&yTFES-ve;}IVn4G_QXe)pWNx#0U{vLU;A_QC6E?AU4}O_vZQJ2ln_mzYUeF+g{3%{Pgs7ME4Y@^(q?!Xh8khdT9ReoHymj^9pUz2_^8;9E5L8_Ru}_)vTQ8(o;iULH1X@lp<4OeNYLrKY!!5Py^%4dNXLT}~LlS^$x*F4y2%_xt;aCYvks=IT0>5ddR)0(+4$&gHniRnTEmovVX$F+V6KGfKK-Jk?x6|8z>o2(5+<=Rhp`Hw*_8v)|RZ{CThVw0_b3rwYE`r5Dj!~x%Kz6i}p{3@?7W8jw4e1{->oNb(e1(X0ff${ljbd3U?ypV*y`-7G>j)r59F(E3;(bgF*%lrj=%ctvvaSnJe!|N^VJlVm^fw-9V-HKp7c7^XM3n9XIMvr>i5E`U7oCX5png_~^6|oAPhvyw%76oqhj9(0Gj2eEiWJK*EdjF=K%?a^{gFQl8z-4d0aUybFq~A*q|Gu6!XG0&1Vjvz_UpM9=Zcb;{;@cV>1<2Rz9vq?H}lfIhx-Vg<p1m<#~+b_Jg2ScMo$9;(;%PlwFaGgBxm&-ZFfW*IkqKASgHmN0A~LF^!@`R4U`$`>&e=B5Tq4Raw~e{xid&fi*wlA4ua0%fMHic7?);0BsU*Z5k62h8L4A!y4(H-&~?4{TBcGd_cb93e%z_YouWE+36#@vWCJ^A5I$^-@X_SDdeKo*<>`3nSIM!I05HFpG0AZcWsH}*HHXQHR_=voCJT4)EJ5830qzw9uM=#myefecYxV$2-An7aL_79}w9#PBcX9+3T=>)cJFx#8p)u9yI&QcYYa2z>X3(?PtN@h!<}`x%1Zcu6i)w}(r_6uO+Ft!>=!)WR%kJ<)KQc7lExc*kq`a%;X-P$UaJPoOudQKi`8f+uJ7+?L#45ejK=Ui-Pu)^AnRVS`ZvcAmeM%|{po{?o$(E9%Bu&t?0_|rH%_#m8BbumUA%0^G&#_C~bXLHpE<^r85S0(PlyniZR0*^nNTxs`;OJ31V?wZQQ<8_O1Er{N5rX(V_403iyJ1_V&~k>SEef~S`rF8m{2c6?mX1}Y4GYN#%B4L7@=<p;WbUsvYEWqd8#qMr`9SAkOD+F|FghNvP{B1qxD{MQe7_vIMppENsibX#wi1qK5_ep!V;2TpC4zPaV`BC00wLp*fWc7b=_i?NR})5t0(r?qkeb*jzt8MJvFw(Urg9>rdIB1FN>#GJc-TSUms>q+N_axVCK0F-od&NapEYIH4L=TWhHz(HR0O7bH9Fpu3v6e%7<m-`4*X4m(d7q>&X8`^plYiXZHeM-;v5SA?+Xa4MH01Sku=qLZy%To{f{FAB_|pDKC_kv@%6a9lx!2we?1;%5~_E@lBD>JvOi<04s@zqh}l?VRIXaoiSz=+g1~SIoUW}Zb0;R{@qIr3us6Zg;89GLM?nOrOdCHs=GTnAq51qxp?wsWt$=FqX+><aqyU!*um=^&I4zeop{1z!Elfea<?}O&7A#{hM`EU4l9AD`DbqM_zD$Op^x;7^QWzF9hnXnjn@g?CmOSg3TD)=N&*9lD)G)-*F|MkGM>b@wAqu3a1zold-~DENh&8RU5XRe^gAK{X4Fm432~FhI`$z##2Npd<&+AsbsY>rMibA6cYv79disPl|=A+w{jZOHaVtC_EL3`(!YSUX9>P5|#PY{jay2cvU|G~QpXP)Fs5oIcPb^3Fg47PUvG^z=tQ5CyrCf<X(f*an&R%}%#%QEKoZ0RoC>Gce4`JklgC8MdD^zW7uyL{1YoWQDv4Sg!GCUa5Of{bjgjsMLaq$6eiv_iz|FTC7Xs6L2K#fdomBeSyqya<K1zC177*%5T<+WuBH)~Jh+kp%?6sEvp2c%5d)RO3l3{C<lf`Pks6a>&+E|EuczWuUb(R+cd088PdWOi9|H5@_!~h9W&uD2+DH&kzj;B*a~JbQymrU4U;PGt6!90d>DSGLF6nev)R;#JHgeWmf%P*QeTG_^sYbm=bDjEx@ExIV`6qEP_}UA9X@yy%?WPy&J<I^c&~uo*aXHgvHCvtZ5x~nWen0yQG<h!IqFq7)Akx?2Hx;Pz?X-l)->;u69ErIVT8WDZz14S{YmoWQ{?_PnmxoC!@ZTOLEgj)0ODiKQioOQkh|A6;7Q&u9%K|JFV&)Jg$6V?t#5pkBU&~%c>03YF5?&Js5e{;w9PJY*HE-^cC3Ps=l(u>SfZ>Oo?%YC2Vm8=h7Xi$nOI`jI5o4GmImgB^%`8HvMNqQcFCwwS!Xj6I~^n=N99EE|!|aa*H=93jd6u3W=lWqocQ+;-qRk0<w!3e*uvu#iMEELY{`=ns~z7bH9$HX<wR+(@DX&CV<<>5KuoJ6PE19!a%MJfJoign`C@S=Puq8q@Wj67^gg>JoxOLUg;7YQ2L<Fiibv)u*PYR5pZ76bFA=yNojMCwb}G;Pdwqi8;#3tZVe=t^zt{%HHfY<WVlvQI9j6*T+ODd+*dg_kzZ_=fh>bhR{%}81Tu!_5YQk2^o(Xl9asK9T_G`CtztQOV%rp{=u=EQZvoKCjSHaQw(fs8qk<j!ByTtJ<g`ShyaRS74*m%-<B80gu>Sfzp7MBLvPhrxH8u~@ZPz|+{&#g3>oRa6%z^803baVcQXnkD`CdhMQq!yuwF?2t^2UZp5#>k8ci*jqXQVI0)zh4qX1{}ij{g+6^o>V=J#mQy8~UX{l|*^kRL&F_X5{ulD4t)`Xr+w`ZD~xQf7?<U1^bQjGY0wKSRk*Jwk}dR_I6Mrs*qoNJNycs_}yn6-r=>p4)V(~oFMt94Q9cyNH?h0DBk|J3zGYWud-pz_tjaGgdWYu88DYv8?nKQFD5nxhXnR=J3d3#OKv4_roo0()8iY_ELVTH<aAD?bMJ|&o6|xyO{-IrXI7(r4Y=$?F(X_f=#FkX3CUYV{2ixSQ|vSQ4&Q*%5uTAQz*XxI0I3xW>8K5ugl0@jSZ%T^2-2HU%yjzX;sri|@u1w%!N-O1B)jJC_w^~zQZ4&QpE)KOJGF*=s!r}!v<E}W_fbmi%>23PJDp@MrdKk&iEAJ$@#LpJ3w|vuwT7Panu4p$y-o<$iNvUrR-0`@RqC7nof{=DXa}!F9CK&fEGR+~^_8t4=6^S$K{B>D!ujV`*yb(_4(R>$53bJV<&r90et@w^@2=oWbU$NcG7szD^Q?}kL8v0dG6~&cxoIn1N$FHK<~E|CMq+WUO@8BRodvR%%*?XU)5lM7xDYu3O|8+=Q1O|eRf*HAW!_pirR!$9X0(j2jq6gx#BPLR=XZdo2W1M<<lYVpJv%3k9!2!kc+c~Nt*wa|HndjGK=3Hzx&lMB#N5S*E9TARwul8zx}%et-1vIrRr5!!pYNM!PGg@XjDyAt%3eY$l<$|w6PZ;f_H9xd<CcIgNCvglD|7B_2!}uPJzmm&vg~Ytu%|y8pEOo!HGu9$-iY~|)1$l2s#(}I-~}Sqe+vg#1}J;pgK_KJ;B`gNRfNdLQa~64vTi;gL6_q}J>@b$kMXlb4@&>yOBV2+(i*bGgpC<dkOd|}h+lzj0~#+gRFZ7A0TjvNiT4Z317dJ1lG64T0SDC^DLUpe=mXq%6XbG%P+dyDl|XZ-ifW4_Nf@I}5#wV6_=lgimrrZXliGBrgCO7!vJHKM57d%$fo?dQ{!t^^COyKFsQVCh8_%geu&5wWE*_q~{}~To9^-d~c5|cD+a9#PQIkN)h!&d%<5@e^i4CUFTH1b~#K~#j^Z;?HoJ1~)sX(T?5$VZ?+&VYRPw)wh5*Y3KtC>^GDiQm7z1y6}y=Fq&PKbjWkkTaQp9=oHW}&`1<Nfu)c6%O6(${3ypVZ7o;olFHZ<r$>56@ZS;4dhskR+2B=S|5Q@8mRSCOY8z;16Vdcs>LKmvD-*(B5-EbCN&eBt+Vwt_WbX?~Zas!1p;|WR$=kEjSjv3P0h954kMIX7{Z<+_XUm>f$%rb&>tpK!XRt4b7(!Hh@|H3xB`l=m7l5FQF-zjuNydLO0d*$G>OK!#z9QP73J+xOH+1tw`AWvFqVpV6ef<L0zjQ)^$+9Ik#Q@$U3N8`D;bAT`Md<nu(Z`CM&J?X7=G(=e=LeFfvsZdj0Gx8q6hs4r^FMU$n{@Sb}89mk8b7{;I42{35Q%{!$Bu2*)sc*3Bd3w2q}S?jqG~gcw6DA<)Xeff<dgz<zEO;8y^Ab2!HdsAWBYBgJ|t!OH)Y;VZ2u0LHLAP<I^yxlu4F)s@$F9xR%Ueco9V>NhgAh3YwCAN7b<nOqdcM7B}A^>R7mlEhCyLb?SgpM2+$+J(W`%Arhh_7+0Hi{AWXHiZ6oABC;R#9$@=WEc=^=n_K2&+Ta%3S=2Zj|#V>i=`~Jo#9A99G+R6;5BuM3T!1@>clrhQV-wl;qad4C&P11$wye$|Axreu32TpZ{44p{e6NV2IS%D`FvFQ!q@z~X8uW+g3J9m0StU(Wqgx52-akusG!gz`w&gchUlLV_unjGtcx%^I_<CEtU$Cm2u?(0>(MbBX@QfuNF`<NF=c18ae4}E0u@y~$17{H^2d$lSGxqzMT<kFeYTeHhPsP}=n=34BA$5B1e%T4*I6e{jq-ORRP)ST24exkQOc#u{bZx}plbEwf`{}z5`GSu`!;?LhC&`^6MXyJWJh<#ds99}YDlYTC&Qdn0x+LV6q5A*D%(8^y3fj6%JeE(queM&D3qTuSyzfND5p#pbYYBZH&MC!M{9|H)L=X~k3^)u#jTg}-4u`kaQ(%8dk*8@0EVGA4Fq~SZ(SfNf&;fs6d(6zhg$gP#+hVeW6v1qgji1DA~#zb9Rs2~fYeV+^8lllnz<=la}YK}rOZ}}Q40tM+k-U_e&B?*K+ps+v~lY3`u{3(E<ro&Yz(z9z$L9}6kek=(#f|q+j&ZcdIYqphV?wJVaC<7#8l|nCwUNv*gH}$O!t3&q9xPHN|K6$w?E&}L}!LHj5{if++zwfQ;2nCd`51^7%Fec(*r5cTI0^Keg-Z^k`6vP|5{cyfOgt@BT<wWVJ;)_NRramKhNb{p2q*clZXh*`~*PIXPGE2Taqhab%EGgkBHPcgcv-kyU!LShdaDz<pRgjZxklQ3z4xNbJig<B{Td78Xe=x(q|`mrW%#rL3)hdc^}rdtsKkAFW41D0Up~$Ee0J>Xnv?^jNMoYuv`R*lDiu%wL;VfKb5Z#l+~|A-(4bH8+~P0_5D|F)3t-asqx*+o9G8eO5_bAN)oJtWT+C+MiZ}40e29tl>(2?-Ojw{f597f4I}JexV)}j^dK_s9ZIdF<3D`0iU}8QnB3Y^F3rB~4uOzf7j!ohMo*-StAdnCfNxolQEYid6e1gQxB!*nJd&WhSz;=qXW^YHc?AVT=$_412J*@gU(g}0v}^gWoK6Dqq6^$78tJFBY-@5?%&pV`jRnbt;CO92aN`4h=sol6vvfGcY=9}PJD}p#s4?NxuI+{LQ9q;=sAoGcYo|wKx`C2r;qu0Y&6{yVro38^)!E%^1Z+6y)j_wdXTWBvka*Is$65VCfYuG5eR{Rk5hJN_|AyZ}`$@!EXZTScA`q|t1XotUu6b`!L8N>oj)!bNZ?;J=BPvrbQpdK`y&j+DwaC%n>nyl70`Q~SmM@KwnPzQqoQ04Hh34u#^Wn<9Qwvtl1ZHT}HO2v1lyq-?y26d2H>}#HY6S(@iDYwB$~zeLGHH*&Z}<MT#$vu#gj!V8!xlZjH70#EYkYOM#TSTTY-&*c6L;P`mAgsd9;%pn>r!*M<(1w+x>O2?uZO?|aZWW9fOvRn!ClqCH44foZM&OUC285pQFR}A>jhC)hNaK8uVL5=N?)$@_Dh*uH4~v-O7c;FfSJ-dPV{HIBF?PpvFRhGMbHx}ZTunD)TSjn<6FWAY|vBUQ1c_61nD-Daa+OL2N^&|ju?Z)w=$3_ybRBLXDqP2ApcljTo|dL7Q6+=W_>bN)bZFw9~P;7L!Cj<tvY6&=jQB0()*!bi#cIz^=87|sBkXmI9X{T{6l9JKA?uwk%F>1lY>%Ykw?%aRMs7pX8DkC@r5i<n>}Szbrp#0LUve-e}iak-~S1vXWkxO4I`5NxI{C`x^uYt8A->THQUojx5FWGlp+Q$zkLTw|K`)}69{OBo`Og5y1kai+H5!T_OaQ$bCJ;sSM&5l+VtX0TFsu(kk%=pis{H&^IAKNk5!tT|K8WX;2-mR2>oJ&I>V%`K>Pvq#ej`Sa4GA0r(X>HKBpBN@`~d@Q-fv9INqbVmn(r}y(5ZzzDK6-Odtm+UTa^4S&74E$|NFig?P#>+Q&y@C;;XI^Am_-<{NC{A<U=O4u;x(@QB)lY2=55lwbPF$Hl4}=>L1Sy&#ycn|ze<Zzg(s2IQu0pam&59q7XPW~c#Gb0>ot%3o<L({NVosE15I-l+@ng0OOGgr7{EGiP{2xKCjjnNxyoL!i%+s&TdY3EPz!$=x6w7GC7RceY>=sTCl@r8K0DoR@Rsi#yU+lhGm{G$#n%_ks|5uml7u$Ue7z$c{X{0T!`N5a5b)0*?hZ@=G)W2m8a@q!Aq;W!jCqSy}?H`2r%B?{#07E*`|6Wx-Yop&nStu*-{(SpoGCWX&U#;FTbfMmkozHyr_MslppEFZ$vfic&9(*gCdeNHb;IVw==rSonHK)0tP;B2hsndL>3U?`@=quVDad2EyAFa;&Vneq|c<Wn-d4_}p8l0I$Yj_kCxa)c@T01H6J%LT82==|M4_F-p}M!noO7kKEcnHmZ7t^$|l~o%`5kM8N?v|1m)|d^@aZ?48ZO0?es~g%@n#5SBMQV1{C%)rJf*nMGpFzG#zHf2BUeurcR_Nv!NM#-)G2PlMj9n7g=OjAgU29L~JMU>UCBCnZUwu`#r8pWhSONG>UaUlap;+}OOak?%V2G}(~^EjXHQ9K)Q)F=I07bF9GJJ}#%e?|O}?M>T2jH|3c4eY)x0`erpZlfbd+MirJZ#cZ^tyorRDZyWl$_5H+A^?6{4|CkAmdZ%cyMsOwwAb<(R2!S(t;ATsQ8`BFDbtid0a0~Y~b58Iqo+j&IE$$t*Zq?CTX{~kKP_9B!1ld+dV6CmQn(p%O$`qrym-PFQYdD8RuhZowH?7Wd%g(nwxYdm?#(w3uSbQ(A$5tDgV_~2pcDim1NDQfX_0Rj{G%*ms$@SHZ>XGyZOgt)!Q;Diwihw~T!}_Tb+N6c8+P%hqQz~K?y@&O(p1cJ0U8I$tB71vjx;8Nd8oT=#YUWSTad`E)UJZ8gZVP!1ghv=<SE_+Ku#wOrvpC>M@B1&}8bNt#DYq4F*njKrPbrGpO^v_dxHg@}6@MHmSAmK_qFYfN*@3CiQ!)CtE1w#n<iw2QZU*+W(5R{eH7KW|jOm94p5S^Q`7hfXea|Ws3$Lgo1!gJy45H1qOXFShA-0S>K>&)^aIZ>4SAJ0YEebdV#%|a8&)7oOqJkK*w*cs}D5(#S>EK8HzH7>tbHz~1$)Kqxq*H<Q@AMLiSMCO^mu^>+B5N7$b}<+22aR#;%I9YwO-d{R{pOm$6R9bb6wTZ1Jm^W??jpHVjF&Ha65a9Z!jh%_^^SzKWi%7LuGcvfwEE|QA@Si?DF%MVfnBBemQcN9`NPz0UR;-glcu6iMTBsD$DlUekYb*Y(8!HY#YT|-_BRegnki-6{#b-t6FhsN-|LDBD_g3xG?wceW*_QKPGkKW`7eaA>R-(L9ha^(>{Q9g2?>q%gJfVScZH7U+o=hk$DH-McWv&=9n_fE*A4Wr0_V3lN>7)6rW3{IK1o{57oafX?al-I>1h$@`%@sVHe;f?GDB))JaW+~ic=)%NOT4y+*0#ow(z%O)1cbl*YroH*q-Xk=>m-ICFslbm-r3fwVZSdt|m4z^~H(^>ao)r9sU`J97}B;z^T`+DH^tSiXd4$8NFZ}#V8|{s#V4u(}3`D7Atm549y`~3QQ6y6gzv%>lBWUMw^He2^CEf>FmN-zC0@(qV7zsVdra1JHP04vKGpOTNmCM1LNR-&tqo2u`l^->ps_jwGRqdd{)fn#vvvFa+#F6x|)-wOs0XYo$_U@qSgU#N=}+%ey&PLhvW3RjmjgLk{O9zp|#J~+%KT`1?}D|F{8oEk>$1v?84_Ll9hlSK*{Zr)KdCuoFMh0tip2)D(&-U>BfDN)QGy7L^LljUpVp{aO~t@Xe6p_vaU1TbrkXW&?!(CgtOicc_K^uDRhO0yJxMbV0+jn-jIzEB{fmY;{>JHu>$k+{N$$|75DP(K#EMCIYGXlrf^<~Q4S(vgS12mNZzy@0`!gkutN@<iqRI3W1U|~@y|lT?U&Sihu9UlB+BZ0+e(l%DnLdHMhetZ8xV}PbmwoxEGGn^3J&!jin%KeqlI~iU$Mz*LKZFS7k1zyDjSst7_L;Bo)jizjW?zOS<|4{u-`_#8bp3IgA(Wn7^4K`%Q|2=E+$%4scQ&bFWJ4Q18>ubskFHhy{yQ~t;U(2J<8SiXL@NMP*GqQBI*GX1w$Sdy!x)%o7siMFZD|KtzU-UbhgrC7~KA>iYi-vP4yHX<_fkN?Px-&SY(m`i3(i;vnJf922aq|!fc%>#%H^I><&68zVt?KZJxbZ(Ix`R!jYIg$mX{$`S;6GS8s?3-bfCPA@i83<y;*a6i=d-QlfSJC|ROqJ+Z&EzQ`(xSf*Jv9gYO^jK~~L5qrZcb`c|Ylyl<p9My}6q!W1PrcnS<ZGnxFBDj8y@x;l({t<y3gz3oOc+}TC-9|mLC}MVZ)GW58RtQp91q3Zl&-5y7IJzg86kLLjf-kB4($(Krb|c14rJTKhPg=nj+U2n}QW?{|MfBHx(OMVTWfFzvUv<wpYv>``ZKM>(yrU==X^@gnC<e_i*onQbUUa~zQUG6=jJ5RXU%?ftx1D{4tcVdHnIEV`H~DH>-iIja`m3V-9I-d;jF2J}!G^e{m^*y9Ov?)lPHVvj^@LCls{ZfTM&^Ud8_jD-%z>c|<)8^w>x1=?8agN{dnN;Sqo^MxMb&vJN`h0Aeucol77lNQK@1!~^PdGtHj!ZPUvt(a!eg!Q!P)tmY1cA^pSiUxQTP$btZH5jZ-=f?@p~kWuD0smckaYKc+@pV%zZRH1VzKXhqIZb3F^nGwX4PSK8J^d!~Tf)l|Ir2Pd>}B8BhF%X9r<W6B423>riX*2IldZm<I2i4d0QZ5QHKxK4mx%RCQDXP5L7cte|tWt^f2-oly*rF}00U+$-G`!HR{)$#+oXk~qX+Sn9!fqmCZ1H5nEuR#sz2^*UWdOQ?MpjK!77RXJX1?UXlof`bF}mh;BdWxs~W1|00J4p^32s~V~{&cwWdp%$i-NYmxf$CuDwGy&(xy5LAxnK~A7^0rn(W_n2ZNIDED&={Hrpv5ti3Y)35LjZhO^j#C7O7^9nw>IZ-xCrbbU@)~Zlgr_?$6G2wXm@g@hH+kK_+8t%TRA2b3+{0ZF+<KYIU)hZ_AUKN`i#^5)}0WC4SiTvP{tPOYPlON&Food)Fk=Ci`B%T=j=&1iD{r4;C;d|p^Ky5V|f`)GobAsZoddbF1u;^)}DC6CC+~O>?Xo^WJ(iKn`Z`MlQEQ8*}*;&E<|QQSFm5BqI}OCxkY38S)E`}LigmPRd+u4{7D?lyYjK04KAt2ur5roqM&=hmA2Q+i7{A-W3WugNzkPV`Y^Y!Ow9#`{Tk=x)rbIXdBAWOkX99NiF36qzbxr`nkT0ST9)O-Hfs@jNSSmTP%|Z*QDTxlbb&oGJoCV|FdVd@3HF#s@WsMude=)!1zuXhLw9DTu(Q5lT8$sI3d)%cv?k)d+u<lSbnouFgr|j|DDjp#S(R)c?N2_JFqk&odO&Hq{ckH&X-)rs4OwQUdao0WbMChWE8WHOSQ_v3Q{s6N=DlK4$6!8s{~*{q=my290^!wokucgD%@{!;Lf8Cd<|&Ne;i#gXGumNF8}+7&S7COhPkoS2EOv+Zf5|+VO(F)<A#FUWaD?KfL1H`rx?X~{G~IolRhOexgYEn)t1hSFwr0zZMCZ9j{@$MtO{|AYA5ycEFURrs^n=aT9Q|oBG(&I8fCZZdT;b%@O`&JDjGoP5J-8_N4E`J8^aW_ysqF=WCIx7;y-Zbh7*w`=DL|yh&a48y19ZAyc;DKL(Mu6#tu-K2ho)<j#JfeYp>Zy076<`NAs@_9>crhP3T?<;#|^oG$%Y19-yY83T>Idw3l5tQejpUlWbZJjX@zwwzsk|dVzuUkrby`i9>_9=YJ(;o(;Viv^k6xOEPV4fGz(QKH(^LJG9((hmhf{ZUi_higd0k7sFcTyTd_n%2#HNGZpJuPj)DSQmAF-B#`4t1oE45WY8DQ<Ngb*!LuZ#$8S_@y-_sLK4kYKrM=OeOrc_2KOP1-%h9vh@mh!OYc#V>G<8Bkl(KN*>TwR^aQ&k=K-dY(kNE^}fL^F@2(bk@HJTWkIkVf9D1;a%e#LB@J*06#N4rIN_3GIJzOxr`UgM|p7I|dar1OWN+GjO9-4jX$`_wd&b=QQ=sc&G?U;P=+L90RJ9j`8cw{)}dI`f>&u0H5jalf?o_@ZwEyJQHJou&&fqb0rEbb$Prd--@s#GOtDjfdO+BPJ}DI8t3rjsx=3oPou$dA4jV{+p`9y$y5CfOSW`rpmLORm;b=nyw0E>WRNwGAWE+T1)TZ-SDMmmQp+>+^fi6k!=+z?JimlL{_`1uM+dpH<$3xu-`*-OJK8hh9`7N4=whk&$P#-szzFA?lbXv9Mr`OD#I$2;I#?QGdue`EJ)~QBHv4`NxZ=)|Tv6>S5Zvj^4h1%`eTRKM?=n#nMY^gigi-wUN(@qhISgb*YBl!V%dOSWCzQ2Wf8<uv?I4^1N=GRLn*_WJ<-6AldzIKpj<N<H-5Bhd(DDr^O~OOOUs^^1f(F63^Aq<G6WUAgX8OVg_UtP_4er!5IB*;?)(=bP6p<$Y!wdvZOV4bT@Redzlgc8*7PUzB^3B7J4dSks&U3f<C!eSrcaFfy<B0+&zbG7Ej5iHd8ft}CMMN*UVs6{WILt5b;2BcD&bbcqgi!J{I=828x?b%>g9Jrs4pzor$(k$rO?hGAWPG4;z~y{@PyQSHcN-<rH1p|~_W}k{3S~h(TJ7?v$)#`!Gf<O3vudZrP{A}u4nYkIhz-GUNPkHs#B^N%6+L6?=j#|w>ti69d(HY7uB<c%v2L9ri#^u|+?Str3Var}N0%4XmGC8<*%{HMhExKgt0J0&iim>l870-JYH(%bzpAg*`x>nGgJEGBdIKdA1q++q5>z(SFld=)N#@S`stw!#5$E&uuV*pfWS#(m`(@Q4ew8m1Cm9gun4m=N|B4xQ%n2RTh((a44M-CUj!Po7;4;J{Qwgg=bF~c}3eibi2md%&u`gQmj6E?sD)Y$YWH^m)1(UUO|1b|54L3y+w8v^`QINv_0$DBI++}KjM&N+@W1j!)N4Dy|+6?u&7+P#@Oq}7A(z*1Z$NI_XtQUtxmTI#^)Vpn0fkL(~qaTt1J;n|zYI|QgkG&NLWrJmz>CAx3ZfStQOB?9<5<}9bMqkPglZ9*lol*{+o@?`?Q6eK{=Q&yk^l&8_Fj14RI+CCEhNMNC0CTAp=Gl2+s8zt@#y~+-H8Ux0J7Z$BL6#8WikU}RyIHwhr6MJ<NbE0HYgjai-zE;L@D)bp$YK^k|8O>wzJZp*UP)iDu*!0*Bd$}ZS_Gw3<#bqpSI+)&rn!L`T#?IEud9A8a%XOB$_juW3_Tpx?%Aa#c+`xVYLtWbUO~eT(z?M{y?}i0#0nix!o9#JOttGUk+yO4UrOE>*bCE|J8l%Yve|ig;XY3DY|4gI;uarIf;cnW?Traj^lC(ROUA1P6A{PTFYaOJHKzTRh(Ap8Td><dFS&5BWFs26UKoS$YX?#%g*pQ2V6I4Tx{LHyk~KS~<lY&tKkCVL23RyLKycQ0t95di%uV~iuT?omLBWwn$QcZDE`l6K@m4#qGVm9dy-_(Q>tAE<AKSoaH1tG|T!_PvPZ8268YC}Rp$tf0D$Cci<h~I}ieWAR?t$;Kiq@8C!C+xpu@hPC;b_%wt&?WG!ry(3hx9q-jhfWe=Sx)?ddY^|K6cnIrT|D#hm_sp3_ZUC$|6Uv%|_VIR04OPRgteg^zmFEH2CmJdDWH5C0*49nO=e94<4v35T7Y*T708`PW73A6B~=oG+5_+T6ih3@Kg0&7Nml1F2yaMNvaZBZl+e9lJIFpg7m*2>li@@*QT@|;I@$lF#jY<edeDnd<|}4(BkGdR-FS+5P?Z75pGeOyQZJhuJp6n*ObDU7Yfj%RQ(V{v8GzvP=Ai~Pb0O6m3O3E2US0PJG;AOwTTEfKJ%C~S_x-jf<$n#S{cDQSS630TJeD<vXA^6{VlG4xzzn?gw1A0_FLFvC=Uuf%z*c{sURC`kEdG9WqHT**r*jWXLFuYK7r<U3Li8Y5b``_bJ5k72$K1L#+_(9;x=glcAI<6oNsJ5?z@=u1T5$7#`|@~<IKKrfhvB2L9@y*8?*rckY5-js$d>;&hTwvI)(gn_o8`1y4z{n)(T;@OdmY&)#o4)T#E6xP1}Ik6uC)OcI)2?;NG%1g*=K{yxfqit_mgv31w0y&DYDV0_oSvebseO=+O7E?8;1d6hIRm;qV9@-P>9G;B`C(T*VN^G8c?s0E5@9%>@AUl+AN;QqD3@)4rFEgcs77C(o9k1@M`WCBVW%_kutUwZ?Wl?rM&`UG@7w`Thvl8%Ni?02h9s3;^rkum?7(lGw<y{gSI}P#Hb7_1KJHYB><fo(0hFlc6eWpr2RXmG~aAqTBPCE3oUMFv?*3qH?QcuAHNe1+oW6=j?B1Ro#=xdT74Ec|^l8Ox`0&Ws74GUgjxo|G4rl&g`YbPer|;2%o&8q9y{3@n$3(LRRl^iR(tO;fzUhQrPOIjv*qFhzS+B1?O$d3*L!;0((nV@@yH)doSS6K*pVYu<c&bZ^C2@s7?nd&W0pDwD8eN*u{mqRAF)BXG-@j45G|`iH(UnFITfJ1nf;*0xVC~@A!rC&4H~2(%Xl%<|TZ39!heOvWgnr=~CZ@KP8$E7IEi+IS;YP6BubecsuC#V!KITf1ZvH=!-W9DvYxIok2N69&0gMIKxtn1q6QIztBkNK)l_l-QHn}K`(kq#F3`p>F*bafdBkQmrBdhvHx9uhY>Ck`=x4x7xqjD(MI_bb1H2Agi->4iIRK)W}fu0y=8V(IQ%@g#$3ZEaPyR;nC56cM5*I7>p#oUx2Vzz+st4CdRnjGoMg(@LzdoL4tTUNwSna9C2c&FT0k2)YPtlhJCv8duOjm%ROPTie?Z@S|HXV98r+|8hpuxYL}%@=plN3lB2OEB+ZKt3dXZHkWI9J9gC$RVAZU9!<Zr@AkYar#C8x@BO6@u35(ELc1Ih(sd|m!n;#I5C*<Qh>gCrB$g%r*#npLLbLYthfn{mkw1nIm6m)3ygsn=UuN_%jK>PD+KSVle^PB*p7<vC#)ogc)JR^3jnYyKbgi*{)@W%=dxgtNHBFiywB4)h6xSnTbQn}B1#`hx$e{5nGCS3ud25r#q7FTlvnSWgR#jbC%&`CKV<Iv|7N6Ony8xaxaVdiJo3)<qABSyYE&7X1ZI5&JbF8bW`F_$P&=+o8#-=hPB5(IJ(c{mVmHvL+p68Gtvn$|T>9IMJZ+b<PvHu?^6X-G^H{lDq~PaUZ8NL^%eQfg}*-y@vOmbhKi_@0A}A(p+?&$(4n}BM<tydS%Wh$Qj-uv-5Z5TyT>PfQiShTZY_c0-FsUZ`G_h9(YI;@MQTQ9j~Ei6Q<@u292i6HB0!AmFpWW+GU|5K<p8UHe4`rsgr2bKeedfp6CXLRw<eiqXgySsX&hU`-^mukShzNpC~pJAoqv5b^{%Eq3<2j#4mQT(zeH3ePC}B2qQJK)a~kC6!6I<b(Ov)hhtnH{++s<$Y0clitSow^ybjDQ7S5jQt`&~CPIeD2z;p!{=NTBa^aU+#qSrD4Ts#g6^uxNTYe$o%B~CSMt=j)CRT-;fNl}Ni4r9ZOSSoshUq)~F#}l)&;9mPrTMMz#nU7MdfYxZ{ShW`Xh4g*RD)?}K{|&Ym>f@5ajmYRuQrz$O?Vh$Fu=)=4VzZF3$=dn8lWdEm*M;}TB*xi*Zh5S+^{K!l1eZJxrYf+fu;~`vo)>@pmiEUuBuF9I{vgapAfIz-?rLWZ`Y^o#-A!T63aiY<%awOP~_a`wtYlUo>i_hgVKc}Yp9TfzRWBNmhv%X8{c;?^V!L#waya*iQ4pu_!sh`4QC<SeY9X>paUDabyI-0)=2gitT~|;^V!LGn=jq^il8JsG~rcK0ah#x@>QbH54CI;$eTT22cCw4G_1e=Yf=3Q#36UU&#Nnsgsl4Tzre)|Yp`*8UKh^?yri-g#B+I5nCk|0hC%Y_jB|NI!Opy|h1#allj-<KKO<=<2a~pukDNQfr_#6K(7%;gM#ZPC4E#}QUI@iFf#l;yZV*3#OZqS%lp$l)$*5cf@zl1@b{r`{5+n3A`3C+Fpy(#(CzK-BrBsJ^CST0|HwN*b#7mauXuqa6u%+1t-l9a-I2nNm$7Q?57(T<^a^zcaX;hFTlgnA@aAaR%-~R{E=ZP49<+3#ks_Os)0>8D8UY{WYnmYd2=2&fRA*<5h7v14Yj|catB<Gq|Z~%Vgg(1{JQ2)T`<coTc6=Pp3_zwR`<ObcxeRF>zo*;T7g?-RMcUFI4`<T2V$cc>5$shuVz_DY4T*qPx^&zU7;!v-zQ10)tKBtVFyPRhM_fG@@lufO4-tAC@EWrOG)U8i8$Om2Z$@v72Nm7>$WqXz$b9mc69JQ_Oio~YJUTB@lfCwPn1qh^LTUd<v9xLb%<#EMgOIULUA)*L$*hskABGcH5>!VI-vpz9%PM~y_>9HLS>@CXrffDNPVf6quLE;qFxxG0Q0l(2s<d3gYA$Z09unaQ2kVy)0@AKfS5VB0XYQcOJg2h8T^anAQ;1S6n=ObRTkO?Vn<Pkr0aA1j_coexT={#b%`7ost2p>j{*)D0+tWx1jz~sS$CF))q1tes^O+0MwKi?$8@0nF#uyawd`~g=ompm+lNfMLn1v^ZR;S}|0nxu^Z{3QZvmV_EB;BJZ@0~!hd2tJD=h(oLYTPN?#Ukmjo+&13+mRmx|4cSIe-NYCp(FBL30igkv0aSM5A056!Lm=?@?5<GJ4z-sIvq=BRQs^2mLu)7yjL32%WTh%{cim)ZM6u^HXCzSuH%NHf4gl)%xtV)<^w81%!-L`h{p1dz7aeMO0fA1il$t!IShOtj612$TI~s;jGyx3S=yw5WhBQQ7WId_B?7=2}$1Rpu;W88rW_Sm!DNTtD--Il*>@X3>nUzXzQ$C~olQkAq_*>mtXu>9XqGy&pb`a|YHx+3jt%k-cm9`-M0aPdy07ioZ2pH97!0u;0kJre5y5mTXZ~cj;VF6aBBfppkCNh~ehzk{pYnXjX7w06S^$}X#u;Nb@b`dGTXsB71WnHmXD@d_NE9lts>dmUrEYd7v3fZwpDXdL_@@iLV)wGHZ`2zA3AfFgm>jSH`x_?v(g;FtHv#t+koEXVLZjO-!<T?890(OK9DbbMmo@CGgL7|kNdtBd*s`G4hTzmLi<s0uG8I?vv#O#PhA_9PuiDS@?P)$udcFA12Bc3l95~y_fT&2e-L2_ysgD(E$D<a~*ghc@*FQ#JrMh0Ng4f8Xvr8Hfs#7)*f8oLEUB(c#f>TGpfQtxklY8p+$4`3oa-M?ck6r?^;Zbsm|riw;msS#Pb6yXS5sOWuA8a1H8qa2;Z@}4#{@iZNW4w;=dF(>5Ggsq&o?_^~qxvHRhPk~tl#g0{GRg<cjp@X-=Nk7YqJ$a|CX=W_ax~T5!daGU6b;Zseu!k!jXDTdvfItf{f>nbAE2-l!m6bTNiSfJ05&54z9wvc~OXFsCL<slp<MHOhifgV!|8`y1)h^xC846y(l~-2I)HJ?=T8T1IE<im{EdxEAzy}JY%62SA%v1J+o%=`+k*!=@hmc(~RJkQ>oMw`gWJ1m$nIZdTh3ziKN_?f8+E;YdKwIyv9wBM5$1^OmReETS^pP0tY0Ww3bY4PIR;f^=7qKp?-lek<a}ZAY#CNGQqc-F!MyjidP*pXqMm@SRa{tJQp?o@l%16p9Ob@bY9u-X^p{JczY6iQ698HIgQ}?YYh5#O+ech64ty%lX$U(pIaj3j)84?<U_U$Dqp4i|x0|V@UD<Fyt_yLEWdLRnk^PSR@B4J-BI&<L?DXJ=CQH_ZaC@PDM#rw#|Rqm;Ts!J!1*G>+Yt0os;7aU|NF$Qx1LeU^!0m(ob2n5oolOma`JG(CCC<RckPmk<$^?qK4p{^4RUyqEV0Q-r3rxhphx}>+{vV3c;VY*njXP?NBBgntl;nG|r!Q_nX3r4}*5o9AB-?DF){!2H`GKYIC!iZG5(Kg*>Ap76V89wP~I&6SsAdog07}|ew&%H~|l*mq%u{pwnrX=R|zaEWgH;x4jb9LJwx6>s$wF$L{=kzK?*GcYDN>ACyAv#fNWt>`sYO_{864N^+>am+rNK)wRIMe-x0CJuwYG!2zOtx2hrPC-i?Rh?rXPwgH=-%Vd^*ifyChA<5lhu|5(hrU9T?y@lB*&k~%uY|23|+L);&JTk;TCXJMQa?neim|CeE}mFHMd#mSUW}3VYi%IL9$-RHhm;^Ac^Bsqk~d~Dl#M;pYGzrKMMCNs0w<YWqrHSsZU(pL(a*sqG%o7N2=~@g;Iq1IxzB%^F9+Ky=P|*m<Vsa<INJu#T3Rtz|r09a=~D-406N(T<|X!22y_?2eQ+hgZk2*{a-=dM_Oga>`0T;8m$w8=BQ^E%(Co)>?jmb>+Tz<{`2UuyQ#<FV~~7~^k*eyN+J59zxhOFr+-Q>ip~A_m5!S%X-Vv+EA^)C`OynO_r{Kp-)tOtH$L<uQ=GDhh(R-oXv4W_uTNKB_p-jt&n5$ggl~seiE^ZC)?2HgeKQMmrqMewF+o|F+HP#iQ2azwKQU)CYmMD3S4vIINr9rQ&!;Vx<@mz7WNGZu`I-32$+bow$Ke`e_YEiBE-7}|R0CD2D+*cZmGw;4HgeT1AV%(RG-rBK2tl*@!dfc8#@N&$=Cm@Fz6ggSi@1oac|fcm@7Y%SCWX$W>zY{n;F~aR5n{LK5W6u$XB-xjYPZg3I>(XC4)5@hcCSFWIX|0^F~yJ{Vj|{Vi9`ZDiG;%I#rZ_{unRc)xgp&Z1TuSe2GTUuOc^JotE4WS@{>zUjRi|UJSK??l8uckn7^o`ILa+bKo65J03aR^N#p^6I3iK^BzGTV!N(Db&qN6%#-KcmtQeZ1MiB>w3=Dw`APoWlsmEn>VKZ$1!Szb{7!({m#O1m0sd8gSv9F>P_rtj;=!-CD8e%-@hV<l`n&8229L6!Q$4+Keh>Y%poy>D@qY`nTu+9jDHuhTlnmRx`>v0Ix_>9vOQVI%%w|GMtOt#3$0eiYKqysceQd#K4SOgsgA7S}LPzI3Zi@l93srKN_QjlrWnhW!!v;lKr?3bIoj{8HMo$aBYM;8U~F!`O+;QtW%jpw3J4MRX)QU`M1>3A)Cb<QKPyh(#?fCVK2VSTb=+Wzb*RbHO_5IW)~&UuUta18Z~|D!tC(bhR*i5nylX41DG0bM-k8ij&hrd+6`p<~|wb@UN2M#|Q-)-6nHD|Y1w0s(8{;KmX3Bc0+!s|ky(c(xmJdzaxThv=Z;2k2#i^$z(2AespzdTy>+p|2}sBZ<khoaKZi$9Sfm-*>qb#pNhPMMy}Cv|Hx$>uv(a`;I)_gywR&j><=K&~FLZP9JH41}Z++8KpqX7n++o(vA(`kHFFPj@{;4U#lj@_E<#GAcs-bAMq#tD*A+stQpNOs}~(j6vqpn8NnU&oqmLf7l&*<O0bw{dV6{mtCG50UM}S-*sQRj{>Ib|yrQ=6!4W1eHyJ&}$EvYavOC3SQkHt{y#m9k{-Hh9s;Dd+-Be=4PfN(QG&+tMR~}{B)yfc*>LW!9N|)C1Klmp0kp$+m$UY0Ht1W~oFqPlBR)&76;zW9ngvsvyGj?rD7{-RUW?FL>*RkX)HpmCeK41Z?g%jlJ+^JGly9ZI!VH=(w1VhlufFY&qFAlgOsf6-ff!f$AlM=m*PHrNW48o#y;-h^i>+{4*3ux*|xQ5FH5V2C!;|?HE=^Sore@AY??ksl{heYYT8t#p8#UcpA3xb|`p8zG!<fEN#U`yp@;Rs(15mD^Ou(i-NSm;nwe|Y177IllX8m1DcXV9uh;pk~JVssYM^jP}I0z>$b`w}7p`}L%2aL*a2fY=>He`GXV2m4oDj54^a7rV7jsj=sTarl;v?edJgVZl>2tYeC%x~CE|p}N4@^;R^g=oi>mvW=%;*Akz(dDLD3g;+F3Onmez9Z`r#DJKmz+x-Qezt=e~fqQaVF{CIYnb7sz(IqOQn?1y{DcyL&P0VL>*ef5e8BcRh%}YBS1=^@<oVh31sCp*-QQIN;5^4*3o=52Sy<m)qrL}HvwN%!<(gsxShpZI|EPw13SqtJOHra3{h>cIu0Bt}39k@WbeH+xmB~f{Z`)x`M|CF$GaE~w8bkVVWhtc|L1}msaw?oP*O0;9M#cp}XP$i^hY}Dyz^*Yk`1_hWq2+psuC>Deu=M^O_{}08PJm|)L=l*yclN-9f#(xVH5LBKATd?rG;EAOwjBKKAIMf!<*gJ5WHRj?7c@crp@DzRGtFwuIW-+12q7?^R>e&M`&tkr^hB#1u$z*T^2p40QF#7XkH?Hp@SeLFUww59_-iCdIEl<5w0$gux|8jJwpO8gA^;eWGG2K+|#uvVk(3=vu5LF^qT%P`lF!_!*c2{ZulrVyyN^V;O`L<_sYLtNyl=A4)uyUya#}BUs##IrlW$u75P-aEqBLme)>ue%Tgc!LJQBqs#tHmAi)xiZ<?p}imKlnjccup&B)4FxqmW7ijI*kl|2pN<=#v_yl+91h;R@?m7zThKCiQIy@nV}2eRYsrWe5@qvjJw0K$|iEl6)%{V;u0Zn!j7Q=nntT$AvYbY==Nhgb2iGZC9^f6Y9nzBBE?zj-I}BN$z&>*?P2ssAf)(|-BD}<7N~D1%aoGnmO5BO#{ZxEotX;ARKU^BObc`7&x({$N7!!ZC35Tc%}83=slSdb_jfuZY$`4D#T}hupe#=<;(J*bn0@8HS!jCW1(fIZP6KM1ETSmj{*|YPJKo8$)H)~9qDh0({!C)&5Sv@7>mNX0j6H(XAdC)`JL55?*$fts1E_Mj&Izso{@@#6DmW)T^lF>f3i~wf%^ic_1$6tKM=T42-ZO_VE}+zF#D_JWC56^CLS?SB(VNXig)H%CAX-iMa%l?$_Y%g9A#gO<(5x)6!yAS|8-83@fCT6~<peVGHt?ff+Nsls(Q|m+ILuTzEs?m@Tnr%mMwhLBFJVK}AKP#JKDGk>oW)JKCuD?cdM)eH^}{3`HY&>yb}&_Ts&UEU%NO!f9n_EjR2STzmT3wEJ<rzrQW6)beK-v52>Mg1N<Pz4)L;E20L!vble&c1YS7olehu{z$Nzr%(U)G<ZYxF&hmGLw^h2C<>=KQKW&PZ^sS>;+GbiBUd=!^iiL*=<kzhjiu$yoPCEd2qFWu<bss+pVh-#4AJQH3UuRbLgs4jeB2ah?cXGXr#Zh-PydR~t(7UY8}l!Ph&=b|u&Z*Ew)<+jO!sm&~<rVTu5L4cM=5><J*_=qGr*g_pAE0*X1Xd+-HIOtqRdCtjiGo8$q+rfbYdQoPPf31VW)Emp`&~O2vxh`o{JX%NRwlbq2<AyC^kVSR?MAy#EyAC&mG{MD0clbCCRnIUBOSJ;)UCd*BW4!K64OsI%lDqecZiH1XnyZtSLTj+OdWjwX#AoRj*mfEK95QmA@J8*}2zAv0bzu#_q8LF^Kg<IjWz3qmbT1MqsKcT%Y$b4ui_my0zT!bKKSS%T!csPCrLX-yCGA3#Gh#_}RSrvAqabD3B;9l<dQxkvDDR=ya#G+`XE^(^9#}brXXW!P>9;wQAdd_D(NDxVG7OvNWpZ}&5ZE4k>_Jytnm;khfqMJSo@`|RYJR^V(=ieLPMM2%LaSDYyUuj|488lM?US*pLeGd9RR?U-bZ;br+QLNSk|hs^?((FKx3dapLmE;UY(w=?#5?(co42^nI1M-Klo~19jSik~^O15O-OKKtLxdazqpbaG!r?Df;~|W#cJ*Y5JulXtu32DZzH5EqGsJEdnG*_wKpx0p-`E3>FupCP^}l0Mf>LC_ZW9fCy(JbFI%onl+yi9H%5XmzJ}%^~r+R){29Ab>eYv0SV)W!0n5iex3yjEh_XdSSgLzX((?Uz<&b}u2^XyPhO%ddz>lYz;ZdFafC&?tHZcW5nysjzb(8Xb>62t_a@C-y)q@q@*G&8-|H;z6Ju8o3gfsW#5c!Z0)R?Gq0eTpopq-^z-+D!fHc0J<PT$c`kWX(0J7t@lW3D-u>M(yJB=0yr9M%pkk+-QJDVuA-^F~a>B<c|SW=}vM+h1MQVn%MSfVe{H2Re%|cU^Ix{_G(Lk9JY&6R)IFv(G|AD0ENl!D<~W#lhrF>TIa!lqP4v{vJ*B26hBeHzC|L<GMk%F|M0K$Sjlaoy<d-tXxrwE%Raw@^xD0lumZ2nq5p$%Io-uT7)f0-Dnh(~Y9NIwt*&RehdPxd^QU3Y8Y0@UI{%w1<hQ7Zof8^#T7=I7i95@4SLy?=)$pt>>5--4P}C7~Bn~UscClbzJBK%~G8Y3f;>2YS_%cqYLG4f=P_><V8k$C8u{};;jHZDDF^VO&$TOVNm3K_{U_Zm^V7c3#Olmp9=hjud?Pw#k>s|T}P86UQN_xY>5fhk>e;#H0jzVTGO;N*f%0c%vR2k~4@o-r_<m1HVHOY-|u(oRqdkrI@1?)HZi4S2^p5Kk^jFPe<Y-@p^X|4SNW_XIHPjE7>wS#@qf0OD~vxY0_z?1N3U|-V7>2eYSALKm!x!lUj^jovLF77E7dlC)Rx$z>TowckOeKI5Z$}$W@r{Dn$o0DIvW&)Y2x0SM^Vz@L8s^7E<m?#xMyh&U^QmPO~?_*<z(O=OjBn4AdK}>H|*If|owyMv(N+S)&JMic-OE$aXz+_$Lqz<FOo^>JoiAG4ao2Y<BfmWd{xkeN)cw#uw<T|Pe-^?gb>o)hqlYn9DL_)Og2`)FQ&0QjYzn}(64$71giw{$F#{sz(Z1&Rl<It6t!p3Q9d<%jc3l<<~6b**p$ykSSvCNS9RUkb*l;6f=t@J*PJ4TBNm3h~O1sEpjCJVV?f!@b(!>FhV#Le}?gZpOFDlBL)s{B|b0w+8FZy*4%?4LFmjs6~p>(+hB7QzkGUNwb>GW$mnJ)Bsr>tu0Xs<H$+pTpVgb=7s~ErV2%hAma5(+kntJEoYCK=oj`N#0l7(P1Hd_rGq@ZvJg_hb=`yVJkSieFxY}d)l(hY9Rd8<s|S{F7TCqH26?B4^=pv48nL~N2bTUMmP#FG?M~dMFG<#*c))kG#nI_a#@cmD#Zgs(uj|O=gqe&$ah)#t+>QX=@A#gv|Gak0Z3d+unK9;oA!zY7w!N(5U0i6gFqb8pvy~V?ACtjPNRbrF`Ox=Tk4#u99SAkNMhLJ<wq{@Nf4@LV&}?TC-~6jD$ohqOXmZK*UJZgpiqii{P1m9sMxal@swyPtJrx!SKVOhAgIx-O49^QHl6V9%aDOMk+M*BRWN^roSwt+1~%+90e4xs;H7Ep8=m-vc4hl8u>tu2{ub1WDn=L4GN}47aR}|&tfnET5ECOjA9NNfk2o#3;Mzg;`f=K7j^LdWAJyl3q!r`7I8w!UAz4$&*<t}sa;Ar|Npc>=bTVB<317r_^|F*@f(K!a$s^ub;~IB7S^7gEHX&E`lfrlLq!)5KOy4!EzIe_{8&T?wa&87#Sg6q`yi^qwI`Q|6%8aYManp-=7T!j%t77Qf?$NwajmQ$tCXzL~!`(|-GW9V^QaDi~xa|L+BZ_k^agYjRpu^4sOTb``lO~+?Xri9Pd5Vqme4abQsq(6kT2MuW66I)z-0$?#8Rt-;n$7~M-*fG3MO6pcxGi%`rL$$dl2j!17+eTG1p_2HTa29~mvMLG!*l7(r4aUa)U%zKl<Uk1+fktUx6V^jA0zgbk7!1O;_TLR>$_43*ixPgHGOuXJd-@=mi<<CYAxHk<fS(v-oHOSgz4^lAKcuZ0;>i90E=bPSOu>N6Nu3b8>J_GYx_(Eo{rBRu0f4##lAFaFgT5aCV~?xJ<n)l-J3|dvQ-xRL89tTs}<3@Jxcdzpgx)`2=L2Yc4^55VE!KC2BkRg<;|<|=r)*Wk>lYtg}A~2tW{dcI#;@muTyHS6hx3ETGiM7bNmkN^8>Wjn08`_iR8P9dvpd5l1kI2QdyK~DC1rhE3abiAH?2nkREZrv?}8&i}4a1c=T`LStA>6h-4K&;D9q+lTx=EBU<IMEH%TK;gKXfa_?Z-Pn^KIWk8Hl(vUmk50*^QSqIn<YvVe(Mi4v!q79P+k7}$XhYvt7v2wt<u*&UW^`%D}yYpG)uj;eNBjxR_VPKfdLOio~Dj%5`gUQL*Q17*c+x4i1*4_8V!v+P!<3kE*$fGd0_ATtL)1tHkQQHxkq@Ae+FQ_xB7q2}{6wy)_=+Vt)TquQ<jEWR!)sTrqGxWwE#p(Iz6)0EK-7Lg*tdbT)=Z;^9Xa<*NU*{kREhY(rosRroVR-_@EPFbB$-zl3HgS;+fhoJfkC5o0Wa-dh70}`!teFuzat<}bo$4CCx*0JBeH1kVF}N%Y5Vrr*uv1st#0_he_>khoG$gy`w%b775n~%6gu99m7ve>@yFN<7t9;CZycuut|J4PBvKL|Ae7Iamc-&TJeJxMu*}(=AOAbM8Y+>8;jIKnq0L?7H>WH1OuzIy)&7P`q=*MXuXNEK*v}!O~AK|kVl;I6WSD!ps#!Vm$!Nkrys^Rh=5OonQgEoUk3T;Kzq*i>!knJYSwJB@%+&p$bDYzb*l*q0cMgk?Zl^=(CKTR$qTN2r}<oXE;Ln3nt;_04e4&j881<CdZR6(kiYrq9wSMHJ(WQ8r#GUQZ@VZ>y)0eFY%lPLji0qq&Uyu@Mbs}ObnK$oW2B$owxa!uT<WYB!S1vWIXp(J$xI%KiIrlSi}Pzn>^3_rl>#HHn#G^qZlhNQ5Tao1Yqg=4_?s>F3gLJn*%U%2)bLT@;aSd{)3ue>R)4>9M)u$O^mi}=~>SFCkWNey4FFoT-kqO$ZBmc~*ZaR#FCHS+Yi%(3lOXRr+-a0XL6C0&5!9TYy#hd5EWKt-cAfymX2*=4Jzzta*4%<-Jp)t&9eor(}LP5C6YW17ugTNm6na%q{|cC0aT+Ib+`BksJu`=U5E0j53w3kZa|Ew%X1TcwsK5+OF#iv$5^F2DWoNkUBRQf3b2jnoMO1sdnd1kvV+tv#u3wgonD+d<1H%cd-(Bx*_`WUk1mehoRa=wIE6=a2ugWa`oKo~Bo>Wm94=Zn^+vaMO4P^28(S-maWcP&qy@&}1!m5bHdeZuFHc8M(b^_s@F_B=V6Yt&${}i4nP2Bu(73QYVdD(;KtgwYZ+v)2wbjT95te7!mJ$Aieh}A-i_k*}F;NRXXN#VjSMWhZ>v*a~3SQEEXEqBW)q<gbf+q<&zzu0T=CDT{9n(m{ni{Q{!U>V!I0l!ol+H7p1>iewM3)&R}CkqHh>4l<E9}b@31@!{KHt+xDSJG~2Msx%lCy@TW3l-n1j15-Uzodd>48(d^BM<JJs#2~_uW!gQetrCB5=?PQva{oXzZ0}D)GzdmZ(YG8aUgyF(Fj4%}U(CNh6xT()z8>nT7q%x=n*TGC^r|&XUJmuhgTdy~XBw+e3RakH1)gdny*Svj1x$khcfYmF8auBaFc^#23d%|N%L=b4yyiJU@o=w)QqS?tZM=M3rPe-56{4kWtMFKXKROU9b3x>%kGXjmum8ZNuroy`HE?1$KUxu$rWlMU>AQe+#g&zd(Xo~l-`=sI|<wv%|f^s&>pjFp@Y>y*tJ%lC+iA#*bck{v;5&<45jS&0cUN#?%$UGm#6-JlVQ$Y#Eh>iH{9Py%hpxqmz>a{xMU=dF8l@Z>ivdm3FOkwveVuS=Z76Hlr?5Y>MZbJ>@Wt8y)6l_p--l;&Gbc@0f9(vS+lNv=)EzWjZ0GRi17xei`{b<7`bD$ptrig9w6g2oiW?+jw8qmBA;a_@?EC|lUcoMGk_{F9SORkDx=%V^=)VcmR;NMY`*KkIHY;Fgzt5$O-4c;*HYN5uD&H944^qqO;RT(`bDbb60NL#CdE}4AV$n{CN(y=rbkKUk=vuJFhaC3Lkwi>{MfcC=31<tVpIRw#<sZH@W(64l0jR}nOnA{&)#|5ABc&z10qE}=JI4(k$TbqJ@ze=dRbiS-h2r6tGbUKq80QTNBkQ?JtzQ!`N&%%2Dh&&9xbZrkUyNo$LFIAgNqa%wG<G@|)CM^@B2RD;ZXx3hEW!{`gvfwwCt&W${Q&;Lz&lns93az4Cu*3?MkR)jfUd#SP?iF$W_55T$=9O9SP3{*sR3{p9T84tsrdx(ozVE)6<)1Ja>~)(4u_O4dQrJKhwPptF2h%8a5XSal6yY)fGXD^DcWRATzd1`Te?9_|ixc(CtNnOq@i#IXZa^6(vcM37CnA~qO~WVQaaxn2p_ykWn019itL<!_47zRrA&}>QG0TG(t<HyIL+lBjvGls?bzbj?xU>?Zd{2v!%n~whu_amY$Tm&bxt|8GE4}pjF;1Nj`3n=t&hPzdY;rj$GvDTc1)?9>edsN1#FQfL0An^o1L@mL@KQ#%uowSHtcMBDX9JtW)eUMQt1~w;4uaUm<SNEtDJ2>)OJ><*nI8oYa~Hyo7*n1&-zMhWogqCWEXo@ai%Mq5XVKmjTIpC{RDbiLN9hmqo?=Z9{fts(X!`7&Lb8vK%A-2t@ruwH^*-e{5u2y>(n9X{4tpcyFrJgq46)7uhs36TrqFc!&agEY?r=_Vrv2k{GA@cuR4Y_>Z0Z+<|AJHK>FENd(AikxytoW#eOr{@vQ8C8P5h0WKJeW%1gL^WUgpU49W%9EQ@_*SjlKwJyY7fgl8BT41|$7R3HgQ2+-rS4XTII@Gl}IA7o-FVMYqh2(9vOE(9xU362}dC9G3&)EO32T-SQfkIP*uTUef#neR}^-ULA0UmDBB;D@vC`OPD=3mlGEFx8+JoVw&5iXoR-D>e(Baq`WLC+svx%GIo(dInGxeRntrFS#Owe>X!9(alfF>%X`8E=t1~@p;9CjdkOQ&?Ol^@@tbN!Bdfd5C7z<M7HuiFuy#Cr&3rcKVmB1un_7@&pmA=Ulv!m~ovIw^%sBl(4Vo*lPJY6St-)vL$PC5}73cmWfGT5dE~)WGKA<Aq&1t6#;g+z&L9sJGG)DFlMje!2!hUn*qwto2xx)(JQD@5o=TPp$KNT)GsX-~H<zJqC$>_Ynv&i4yZ5>AE?woM2b4NFnwbsbbQtbEQF<eNYf&r5{4~dkGWoLP>3;G@`m$Y1fJG_mB_Z6t;$+9!Ggjg@l3{ajfBRyTQ-$CDX3lLCB?b84Z<Sd~XQ*thn|M*iOzUMh)W?=SD1L}?NDe>5`d6mDPFd?fQ7Eh3C8LtGJJJl=3(HN5KrX!&4qAf3_P!=~fdQb_dUACqMBT@>kyD%5vZpslcj?1^Ya1gC5`1$;7?wZMWca~SsTr2F&LNQOB-jY*(GE=$<o*i~?RN9DWL)(UIsDUD*8@Vhp0TPY{8v{+E?N}>ef*~;|9zNAoGty&3F;5>-=6R)yw$)0fDkF=>#_hu1efEa~2xFeWN3!DudT|eNun}ydLCeY4AF3;>!)!tn3<K(QWgD~thdiFA{A+=Sdwc5FUxtEKmyG1C2k{c_kVP66!tL^r>XqXOx#TYcEkMpfy#hatpW452rgw^=9Vznl<dsdN7{fE?jgmi&lZ@8Gq<-<a2Y`vc0Rg0%NXq(%nEw<|!@}U1{cGhFK7MS@Q5_C$8QMhxFT%jJ3eF4hxFRp`g%dF*PA=uUsKvTCE4|X{X3|6NSF@vtLm~o5{mdhQ0hi%J&=nr_xglhTy&4QM10oKY_TnXNXstYrGvmzw5)7G`loZXu+x`T=0qH-~#dM1w(BBK)Xxs^}_c8YM=OWy?mS_RkHkO<7O{(Bb*gf>Yh?>pRajDA=G0~T4dZ_qzL(gKP)VTCY?AQBUXF_k0wFY9Uc<pfKKyH-BiH_}}(pKCcwtAMF2ixo=Z8$ZG(E6xv+t%n+29i@cbl?)o2~M`u&+<Z{3a!UaKuu?VTZq>NtfW>YeX-H`FxX@kfh0YQbZmHU1AQ^z6vj$WMP6>s<k*hIvt&4gNiXDbxvuNo-}-pezceR;{LGu#EI=v57C`iR6Oa)+8%o;dQm8yml%_E`Q^E^-K<g>~h9LhV!h@YD?Fv)Gnd~WuN*y+_9Y3Jf_k_k8j~?Bm1iqN@dK|)8$XT)-0hQV~fHl;U@H_a=knFcr%{hRjth2b`LIj~7pn6*g`FeAuWdk$nU41xZJBKM6fozxRJ9Z(Z)$+b0Y$rm1pSd;l2!Y|;+kh~wNHzN8e+7#E27z9stl+8rp|*#O`vM0d_;lo<y2JE&sv$n%l(-zLev=e7y>H@=sbs;_xl8gD0rdL_xY0}pza8ICO|>8^uRN)F3v@bXRq&;8FH@{U$Y+Gk=LtuASb8y}aCV-T(~$GW%w8bfJ%@3Yk9Pv+QpiMbOAIp)bIVxGc!exD%Bt!rTuFI@h9>|~h5_CSj_Nv1%&S2Bf)~=VK?wQ#44TU^iJn-XHMEOW8@caUqf9ek73j=Oh2X&Y9XY{v?u*jH<^G}eQk797$2GpgxfZzbQ{YBD1bfjFK~zmANqVtaI8TE^>-AO|kHl>@;-VKztwhkc)pZBIwk$?S^mTjDvEA^Oil&W?C%x1?ncVz1k_G^j$_ZWS>{D>2EZDR-U5gNNZtG6CBC|KkH7%zu!1wi+^cu`U_!1Qq?R*P!yc=90Cjbm-Ro!J;Y8;4+*J7WMw`a*JD9!-^^i?e!tLKwU`k<{%=`HBe!71G(vZ!38&L>&1#n3-eQmLu=_tx-p<^Piz&a<+GbN&VLb6bFSq=UgR3Yir*DAraEfPz6)H~Vetn-0dX))z;%Q$pn1AlQw-7fYsvOb)>+nr7tCoCbU?%NJN?<Yx0iKtfwdZ_Yxp6}v%e*AeNG7N*Ea1K5&-Rv<Bj;hrPXkN=Fys>XXH?trUy=O^on3^kd{Y*ywY0ih&M1hs32iuz7G@u;g0d(se^FmT<nW(qT^>$I9`z;-_<`=mjC!bFA~a8V&lZk+ReL@Gim>2><dnU`PR{J9&KxLo6z)}riav}pu$ocav|4KKc2x#fg47pqEbcHP@019qn0sFe}`57^o_iZb%B4rkCqt%eTrHTezb(s%39#+P|TX))bAqmP<Gu{cBcvs|86sjPT_7r3NJx5knX*BVOQ6V`o6PSoVlT{ct`Z3s#Q&V6;9(lFaY-Smo5{fQuQvwoDR2ZSB2x0ilQpiBe7czZSfM#z=G2zDTLwqKA<=E4K*DmhbcLqm$`3%mfIrxmi1#ZoGB2};+9wiWluu<^%c<kGRt1-;j`JB}=bwb^l)OS+4JJ%Q;V8F@=grrB$h$aSFhwwz*jZfupI!{LFL9#Kjg4sn8jv(pJ}tNA`1z}UWfDOymA4Yw=c+VYoTezgXM?nV=ry|Rut1$^625MBcuT~bldhzh-#-X&!svj-OmB$M^ZoN!N47e#l`G102RPDLFw898pFoPIc<!7hKBd*Tk)9(kFBt&?*xcSs&eIP>C1_bZN#8{KGEVtK9}bDA@^Kj6MUJS~-xdmt08zym2LX(Q`DY$S<JU^tFkP7<~N{)BH>Yb*p|gAPbDdg{>;#1q-}Nyx_`v7q#Xui``CTG7ciZy((i)U#!BkftC%sEYj~zhvHTzF95K6N{XTG8dYe^h(Y3MH?rB*<4J&+o6SIG@E!DR8DRfpsLGm^0G)#pK!U^69Hob5Yvm?6NP;T<Z!R(@QKiw%a0u0+&Ck)bl9nG=K~K(MuDb`9?9+TxYPJ(1ff)ZVe$^c$gQ<1BmTS~fB&xb@e;MVcKbQWN%?O(78)r?@rT0ZPiuUHbcYbxj@nmc&Q^2zlj09EAKWzs4({|*K0MP@?i^FpjJfXnk2=PM@E9CKXS^nlDdmRO^K;^IQF!|YPt{4opq$xXhs-3WMCouKB-2$1VD2D#C>(H)>X$L6Lj!+!RHBYz@CFpkyPQh&{Lh$XIG)-4fl6vd3h*vwkRLX|!h4=bnrYQu!rh^uD6(n0KXXEiVS!UY55;x{d5^DVItv?@Rv$z{jlwYqIUOV;Il#+bc5+3kcg{tmTzvL-dHue86(CHjKSEurS7LMNth4~e^&dBO)+V2m38^JWRz1WI?~~$LQ>dS21{Q(@-AJ7aNqV35x}l{Sm62!wnvs!*>j#eO8~>9E66948`}HlhA@Z}8$MUPwl%o-rQt8O{R0MZiFCxJjW$|!K?n){BuoGPT&N&0ZhW=dmU=dSi%dJGW_R%R2<H3P%GezCN7iMut$e<B;;AKh-A`HI<eFd)y*XLn5H?>?;J~9<Id=knA1TH0!Ahq_3><>OyLu23x3irbjeE9l(#OUVbdPdomg&?Szmt8cG42V7bzs(G>gQk<!oQU;6%&2@{?hvoF3vOgTHY{(3Y*<|RzeGqMgM}TvQ(*5dXTXnjEJTA?sGt>r-W**2T=*G4f|&x2#IQB<Ko~nW=?mm&B+hJS?wp#aES91^^kivHh8psab&+{a@{^t(!;uiU`s`4mbm(z&oEQC%Y%PJPS9~)Pho}C;sYVVqsUiQ6aVg%*6}i8cGESE^so`%tEGo6Nw?F3--RuzC)>J?;==;E?tB5?1BG&!J!1i<@0&*o+0wMbRg4S$o4l(|(+!@6*#cV2Lz%7}VWGC-ZGF<3N)B%w4jgO7`O{~~^(X7=+TJJ(Ltt1u5RJ^ATD$BNcfAyJ*qm>z@Awhm?+go-azolXX-LQql>|<k}!yCPP?v^y^Ldp=Y;R;=qouul<kd9-q2eFkb%T(Bx;kcd3ihgDU1LcX^`Hbw8U`DMudcK#hP7oP$C;9G~!c!>LtJ_)<Jg5q1^<DVZ9RbpSb$;dA*tjjVM;R^S4J$P&uO+R}Mfh5p-*!H0laejGmOeRQ@`JL)nPZPll?**`02Zj!#j0wHZ|?j7XaHP^+Z7#{p`+G^kryvaAebnPdUfclsrG7e#zbeU<N#OWe9dbuo!&xKk}YN51@XO{<AmuuO`v`syKGS}B%%^~#&!fKasT3OJU!mf!o9S}%wOFutp%H-<H=X~rg=l<TWr<8nB>r-sbv`^<g0ftUsgozN&M6_x3rOF)P@9O+Mg>2Hy4_5HeZOV#2N_uV<2C+VFC=JT}(C!(BdIhkC-q=_~*}XUC1;_uKgvIo7SL{|HQT;CxfND|7pO~6a)+oAhj|b_+F|3fB-1iviu5AXv50%dWMBX-iNI+TG*=zC$e#&_mX)UE9$D%=AQ{3uet)#R25I~_VXlbRooDNOP^q>r!~ch1`WD%4!3(N1XxK_{D+z<{3IFpzo(%DDVW_!I8Jhyu)uBiK&?qV4%Txf;nl4Q0hYwv;B}oODWw46|C?W3jtsTff3(K>&=uw6-C;B^2yU?`c$uC5%+zDmz+R?;mON)=$SMbrJRE)aWh(Z;R9S@>$|1_ts)~F~3bD=O(lpc=p&d*bG_Q@%g=O|M>oFle69pCZkCa)@20>l7+iIBsc3n`gzJ!}Dk3fw9ob-au3@ZP&2y-LfPt3k|wRY@UI)mPN*(46?UGVu>(tB@(9D5!k+4(LG%j)cFRx_o_A7ji8M>-4*JJ`5U-%#m=bkpHzIy#)|tuJZlIh>j5M8}=P3a-b)u^vU^PfSehp-99*fy^xtPT!c|J?o3dR^7|WC(jSh2EpF7PpfhQl478Vb(4UaNNMHHyVjG#j5WUK0zq6P?M2#So+tX@Lz?VEeMrh<=IvE2XUy_@3Or#jaJA_t7{DjQWD}A51{8&6Q1n7O@DGas$g}3%*sCv-e7X(}vBwDcId(JqGV<rF9$3BxbE5a<T)zJE;=JE3B#zOg!6gwU%MoD~ZH5b(XsuOu!De6_60}V8xwZJD`iP?;stgG9Ff(d1yz*L7jDms$gm1AP@rRmZ%_(0PtMF<Gk<`ed(_S_dgXv)9En#7xv9eb`eH3{x>8%Fy?WaywXrRLtpWz(nQD^0Jt)1=|=64H1^QsQ=XMa$lPYu(bjv4|n$$koA5Jc1Qh%m^xT|BNrIuzU*T+<O0k8gjApm63w{c#mnLBrC+|43p!#VHEFRX_k2mlZ6N$ybNQR#Q~-FVF-3q5H99*V?v-4h4KT4ED%nB64j?-2CY#P1v8+1bL{Z%GZ!MQG5KNIr-F3F;iT${H;OQUwlJtJvaxx$B_3J7+;VFqR$KoXcaO<9(?CHOM3bTKb%~>R&08)soVNCF69*VRCOh-A*Sm5BUYMD8R@4%d>+mFm(%e_*#jPPn8-lrAURx=^TY|l!XGM|Cah%Ea)%wrsv0m_Nw*F1W|vpxvRMM34bTVLB3p5Mc;|U3s0!-(T_aNh6)|ul_AzZhZw=!q^kdK?3D1v0GtngZot{9h9e6Sm(*GCsfZSO116Ui7L?8k`Dc2NO9}6Oq9*^=HJ2BX75YB`F<34f!2sAiZgs%=z5y2){12e3G(C(dxqKKRzg3))65@Do?()>VbAPj4`2(R>-P#j1ZCNXS+W|``(g`bn5jtlE0s*y_YbETUwS5lsvwW(maW%{8HG2qO5vE;R-uJUguEoNS#a}3Q9Uxb}+koH=Gn)JPZtgGu=(p;C6;^26B!f9(1uWV^!%zH+MrqQY7Glmgd-WsSh0I+=)dTGvfsF0`lva=H(aJ{#$5#Io}UG94;zxtQM&&@#|{5f^1=sZRJX)nJj--ul@C)yk5I)>$ZME^;r-qEnIGolsI1WazGm5dJH1o1`jeVk=If%M#dtw^LuN_7X=th-w83TntllTzdPB%cz2DRBBmP?xj`7~u!cLg#|%!N?LIft3s}4GlMsF7t-RBMAiv?KTiPuh>mKACEJd59<&~gL{R$%e_GXW4`Fm8u87;p7}7ONs(YYu3~-iJZTP*E}XeqfY3mcH%=wVGPt(Qv!>TyHu_z$v8VEJD=X$rF&Q~3>4(b{F+;Ve7*aD93i#qAviRc8@;n?IvWne<Sbu*dgiZ63e7kp`dZpP%O11NiNzU1HIg2^YPXvS3QGLNmo*5ij%x3SN=uhx|*db60BFIwDzbQec>juPID}rs$Jyz5Ai(`|s6CH}yBy*Sg*!U1C7T(6fIfA|{3-2Vfo3i(j6TNhyrjuX1t)MGft28j@)42`8fEoxS?_P)eSw{Llr!U&f>S-$JW$nC{+C(?Dr)pXxp0@=L9vt?QivfE*dE_p1XWcHWGT)k`;2x;y<(J7TWx@x8`UDp`UFXcWHW~_jBgWoZ%n)ZuWZJ=PuR*hzwc&eS;6=5C(bX@pbWgMmrWl+C5oI3<PkQiiv;@>+HMf1Agdr8n%8jUU7At{2CVZadu0WIO>MljYhR6jzX_XY)bGN9Ruo25i1ro(-)+f)FgbP4Mvo;a3P%9dyKA&U|zQv_eCp!FA)wiYa^9#fmWLSup1>w1f)E?eFjPr0Umuq?bSPv1%S#(@UPnr%UoMp9?yfb(e)A@0srqjNA$0k4ED1~*#KoNUGL}u`<)N<ViE%m0x$c>B9=3xM-HpyI=)oD8ehlFlHExU<e83MdxQd@&m>1`@paDkE>AuZCGPw1SZD$j~^a%T&T#z8l=n7;W)A__h<Nt-5&$JM#;Ok_6J;JWjk<<zR_)L*VMv-#X46%Mi%LiTiQp|a(YPQIAo)jln=U3YiqtJ`WAOVI+Szo01-o2zdPIaf$RmmE^^Yk+l4WVLbFEC?C_iv(wRls|xT5GGvO!inj-(3TpB)2^`GG{o(wTJJN0HO-s>$S8veB}Rz0E0TyV`S|bszM{#GrBC{llK=;DM1N`rv_RR6D^F?)QYubD?)HcE3@cnhz7j$wcfu?3ux`W;W&|bR63oG+{R9*WzisDNO$GmNT`B3wtpz}x%iKEF=#8aVd+mES*B42HJs_0wZH{TaQc_3^j%Rf9y|+CaSuRh$+D;Kb`ljWAFx)yA73|Bip>5w^+>62V3NBsi#=JHZdBva7*4!<~kZMUEPZoW)1;n_9TZmlN24d&M=f~pjSK;<@gyvhoSg{gd3;@WfWP$x-=Y|O6nj-&Lj<v;ib=d@UD4#IMSrP1UP=>aDN%uqhdoL*v;8BEE+e*J7g^LJx<_5rv!i-6`YgaLJj_4j{XWN0jxTw?bPx}}|H9u9*-A@zDAz3eWnbaQewwyG?w;YF4k#%&@0pKAVVfZJN3s?~`rz28;n#^MNF{ZJC0~8+UAx~)*@E+S?k1Av_I_d7IRV_}>V0Vyb%Pug&a}>Jjl7?2n8yg(b&vcrSr2R@PQ9ZT}{USK+EjNa^gN~N?17RjPT0SWCTh`-N6jy0TKvC(J0I6syms4VwGJxL+WB?mZ4G<k{P8xp;-~hwtaQ>MwpySp>I)-Cpfjqr?z=}7RMqm%6<dVU!QbC`p#k1HEt)q>#TT=>%S<>?gDD-~*=N6}Nyh$q(1ZI6$FflED)6h+g?d!sMDkp~|S@TEAUKR-gB`5U2dELfTJ_qWfjTq)B<W0mPKhs}g4gm-O486|8Qjg2UB@2g)AN-J#Ctk?ik5QLhVr~V8IAlCyCMFH#t8Dln2UiDum=5NWJ}SbYby1C39EqF#*B!$QqY)ix9;%MmK<rY!y*O+<o7TbJw^xbc--P|mA*|}^`J5fDNLbatpA*eu2RxC<8Cn@m6ILybh2%Q{_-!Gc$4<pzl)xPURTm}R{jWWM{}3IJ$_XkKnjmzA^o8nh1BsHFGm0aWBx8MOrb0j3!~et(m5=AjtiSJ7NY+Vx7K1Mqq#|Kg>hk)H(v~^!(IA3*f^B;Ap*LL;_8&BR{rl7pqmZ=J&PzO(c$gt0q3J7byluW^=TzEKrR9Xorvv~PZ-$=-<u53@7|ER**8{g@5co`#7$Qo%=Q&TFi%TwRkYe|ORJ<v*S7>=YRgYx#oPDp@(6#Jidh3#qft2g`CB-oH8Hgjwi=Mov)kFhsCTDQUI2TNK-ZZ;vFi9}u5lFNRMC~)&SW?7{T6xY%wAw^Wbg!}|4wVA&A9rK|k1nqnG(au=iVmCY=qRsPp%AooO(ZE~k|}2OPkojyk}fJ69c$By-qPiE-`ZKt*nf!=Xfh;BaNlAPTE71w*s4FjzUo?;r@UmLhTnu)&KGvbO`#da(0?ptb>6FFGn%pxZ-y}4kpu?A=|EE3bFe8Ctl;xCHhg(mAhW?b!Z+K691?7L2nDLQR6yJcNg6qxfY!vQPUnUua*NL5VT9sNNcEop$C@Or2z!8nvR_C7T)#hNf5k|82w;E;W3CN^VG(_j0~DN{73D5E)R>tFGF>e8wI6ZdGpzbro|(k(98ZARPJlBrGRzgw--^9IzZA7TkBE?iM*rpq?|B>DwbFbe(x;s9=n>6e>7Ss`Pfc%Rv~3?>wQyjA!YZx!PRU23XuSBlZ=ELA1q?lk>-Ti_1coDJXz<r?E<ncpYtln91iWo&kKCW@4;0TeAS9R_nEXldD7I3Xe|WIBX>%|ODK5ecYh=P)Trx8W4K$f){*NgF9PDzXCf$zSV-z@@=B%7hUqDr*QMv{kn-BcujRv2v0DNNH>408=Tau(T<?l}5hu1ivYPk+d9PwN9Fuumh-Uf59z<iG7OBHrV7S^j_QcPI7lW5t>KQT;DLuk7;^t-9}mck)N$X{Qm$1{551~^RVN`BkL{HOa^I?@;p_kaP~9o}dzaarl-JI42UobbXw_O772%TvCtM+EA=4t|NRhv981QzeA#IpDD@9{#CV;xsKj9Vi|T2?T1xv84qxy@DNH&BbMD0@#i5p4dvS>=vxCe1T|qRCD32Df5rdyPB<~R?j1Ym<vI<1k0_yE*6i-)JCmN_)$1;IE8?t$&x3X-T5iBtm%#O&}b%6?!nnDlAaKEPiRYzuFT3l+sqk4lxaaxj-snNs(~}S;Ua#IHZGst-g3ZI@FMWI9mG|nI=+~GR%(z_7(oLIS8HjVw1vRBEp3%4-dHHcU?5Lvz$V`)nmYXUyZuo>V}QI}6D+|B+J$4}zc69=%SlzxeyYv@r490a$oS}>0+rQS!h0uwfBXTB4Fn8`!?P4pF=1y-dBJfttU)3d$SSLzrZ1bOmaKt{BS_q&9jm7_n+&OJh$WRx7lDhRHrnZ^%>N&+6N7H8VMfS=Byd(}=n3f7`)xguk!gNYM@XG#m?sBaR{X#jweb`fmb5z-_0>69=6kdeFoXEbDkTIKa910E;97#8#tC%|qLzZ$$5J^5ec4SBjf9V{b2YKL+1yMeIl}RsPY{$ua^rAhrO7&I&D^|8SYVStSy(IZi==+>beGQ1aqKRkMW94o<x#^*>m^-Xd`Nx_6oVf&P#HRCTTIQYEHjF#%dxP8GI#-dxu3~m6C@E`54L4<wLEaj{PSh#hho+f-E!TDpGm0M$cJ#xpu)d(f;m_U06cGr6<lbvD}>7b87j+OV*toC7W=1Oty-DjOT0$+a#sr%lm(J8g5NHEktn>%O{^!-Nr!JQW#CuRM96K!Z_w&X&@Zwz_w@o5{ROGq`W<rC3@Ojq=7)V`-V<qDw))zO7bnk=&Pi-LAJ7(dwO@$eXN2ou@0<_>-rnc7V~#aI034<YV<+1hnLlS1iPfT!)fiVGEPd@az?iaPA#sRa=2%A5;YWDWY|+l0Wg>xBjh}idQ__x!KWe$AhKD9u-lAa$TL{tVAvYi`%?OTMX$_dFMY-xdTVg=larxS;+nHKa5w)ia_{Kcdq-C=qkzm74$`s1$K>u09rEkg^s4Yv08(CZ##OfJZI$WvLXeqFu5m=vFr$M1jhGHP<cM)omGs+E|dIiJc$(wdiL4G|#tb#`}?B=EMkiQz(cXu*!;+wou!R3;a813RxDfmu|w<#vX3c`<*Kv%2eVho>}3Zh|I2RN&kpcCR0#hkIm=9=*4Iz@7Bi9zHIjb<L}_+JjPOyhI*VPgURPq0B6ZG5NSjQ&)q$9Mpq5f=iLOGnj$BGytg4=SGI5`i%SQA3#Umb$(XHJ)Hjmv}M3iUbq)U?fl4Y!|N7k<u<mdCSfv^OJM}3q{Td7sV$gTkCB2Q66pJX`JO&oxwVCZzo8=OY;8UpjZ4)q@NGle7_#;a65P)M#r?P0&7J8nLgElJJ%p6&>yv!TXUtP)8?hYrI2!(?F#XytiF#1b<SkTF)G4)n9het)x&HHX!ovTTXL%e>)~RN1N8NV*UdV%<U;YDH8OS%J(;arwREmeP-Oz<mM~W}F!V_Pgc(>|1tk%n^Lx?=%Bcm)0FjmRj^U6)^oxCp4q$*aB_51YO=?5iAFYOW0Sm&dms9(Ln}{F?aoF$5%vgX<bexTPls@n%*<=1eNn?{CGWztWvKrsT5o?B$9%?<;+Y@6W#=mn2ZY1IJm}eLC`@Ji$ZX>~c3c$qwT$W);hmJ(T^yPX02V23H>niEo+1BqZrR|9v%3<}?nbVQ?JIHRON(^(y5or#yA+8G}ZTrv2uG#K;?O2)xLtVF`6L8+k89c2)&!N@WMn|!?JJEEB^MTQLo?J`&-k<@51@6&QDxBC)IB}Yf!?XrX3nd9bJ3<Fk-lSv-rPu(Z844M&c<SX3OdeC|99A<MPvlj6;w);BS@4O3d7JXfCC+=A2XSNbmSEFM2(TGMTK2}d;KZE^zHX_LI-zw*GfmBarmET_?wkMktd3Xy${Z$hP@+cei`TQV8c7bDLO3Jups|&JV7(e|N@Jb#jg!iPJHVv@XVGq_)RK^!2{~pws1G5?WWk#^L_|QrAePyqA7i&x0evEXGEyu+p_@`^PPdx_-ELlwN)fug?CRaadU-sB7-?w2>7E94mdg95CK@%EvepY9MWotuN;JsOQyy__B8Akj!dyg$lcDEa_6glT$n4crLMTy$p(8Uenrw>?YFGW2a5qCTjrt9YqELgX{{y;&owczHd&mVOUjL2z*gc$KAP+)gdRB3q1wdeC13J0FWj750wvJ+gZOa_07K;nMAgVPM$`<_O#2SKRb1{~M=YTo|*6U@(EAYRW`)LLija2jv2%UZGPnViK<k6PgeP_n=I3J`G=JE%829~%}$>p>L_O+SDlou%^iZ40~(f~p-ktZ-RZ>}fGlYwd(@?dwE^e}@Jm#UC@=EbXkT&L>npGYLP@suA@6OU<xWAb>hFCWdgri(lRwSxXK<4bOxpjAXZo+tn!je7<mLH~h7R(|VS|H{a0J#Pj#KuKN=p^aZmbky1Qp!-@QDTtErLU%!r1_CL;tABe_-~l~UcuoknnCVD_=H^vm(u#i*tdM%0(C3bwGVhcXXdiv*0F_ns2GDoXWn7G#6OvTJte^n<(3-YNHqQw40KROz2g}DYcxNSK?7{K@*9sC{CwI;JSi?BxFH?hIDP^N<g1&?!<Qt4JHe{d)fs6P|P?)H#LxDRfqnMJ|p3BTgbK5sr@vVHl=9HLhHqNWiq{3w^v+slJ2mD%SvOYZM3H1SJxc~uzRMw-BV21Q*r2sv9%=NTh64okM85>~I4|_}_N$nC7-`{~a;S9)r5^M8!vAY5G{yvFlNsJ`b@wBPVZDuhbY{=zpd!aQrkQJBuH=zq+J_blBbFUQsprJU8dVBR)Ztrb&nac%+GgUFOJHl(BbmC94vYsCawxL4_(_+AG%z52xhh+*S=QAOy_ql<#ml#j-JK2+G?-SQQm=$BK!>L^aP4K}vB=jNJcWBkSA^e!?;0@7&kUzwI*ru)`MAmr`bH*(YNnMEID5%AYR&n%$c5ic^0nv@9J@S>r7P4OJhgq%%m)aycCJ>e}|0B!aqDb3ekbx!h;5GNxsPjfb<{herp%8@x+Fc4*kE!7gj2aM#ggiO0v2cGUXrkp0nHB}51cJZUH0m`>#6i17vB>|3khQ%)Y5bodFaEww;+K!}1Fu&%rDBo%7#`hzr`m69d7w;zK`=V~r*e(NtX?^^=33J0ERQBC?r6Pbp2lwSP6u$?%yNtR%D?(q&8_nKKQ`vt!zJ#XGCf!47~v2a8hi5LJ!{4}RS#9EPt-b?T5961`+`?d+ruByDwPnCZzuyZ#+JN4t5eAPSUt%O$nLOc)m_5v|ENL3okJ>QHZOqwcl^m|4y3e!4Db<9SxsBJk1VE<tl%(8G%Xw{tUQ|RmQ^?0Ik!pEsQ~2;lgU}y+a?*%dDatELIaHp@9BR8?9g7g`Y^{d_DY1FIIJ8FGJ>246Tm&GTCvR4dPucmX6uB&f@xW{kc|Vhz$j;j3FTf(^$DD{N3KnCojUj#A#_&k<TQ+uOF3EpK5AOU&JZXEiFHX-6@iW$@DT|1P{icl>c(wt$2qznAwj}@!cGkIfWF0agHVJuZqdv_(Z>QZhT4!kw^xta+vdo(ZQs=yO*G!-_&gZn1b)!_6qSIuKBtpM%GuhhIlbtrDOzkY<xrgf%Jt>4py<q%Xcz1;3&hP9ALoLD*$Z$u01NBOD;;cb1e#J|JVxM7sHOvOvtf$(!e8(911jO528Wjnf`LtFX-FVqMMOK4@IM+=8wuZt{H!?P=Tb#crIa$Ilp>?tX>WI1h!10o4bKolf&=CQ!2{D9L%`NFIOEsqH&qZD+^YBDlOj_zF+nhEW0I;&#Kvy43<emJvhma0n9+pI4<DvARWp(dI@JxvHb2Y>k)x1+u(O&z*Zfcs;gbO|=3L5A7K+;xO;p9A9!9<$RtxhsS*WDBIW3hCjR+OnzHJtqs*JZ*#xtg>Nihw_W@K1hTrui1FWSLa(3u+R(HI(s;$3STjfMsDCJUW0kFn{8>WVZ&95fBm<b*Vi2}XqrtW`rpBg#-KebdOi2?#&_jr+VYm#wj>e{jFY)z>dMdcHhU-70S|l3r}*9ZW$O=jY2tb;~B1V<#IEqBAR>D6KKT@bHP4pUFW(n!yu`j-RVaDD=2tt3%ji$98b#bF!OD=IysHTZG+s+r4ixy7uMw&>7^}Woy$(EQ5hANL52la+efpcDznT?+2ZW?*5(SgAR4wVU%$<vdWjxIeVnQ`_e&osS&=0@9jzo3K>H1+2ucP)F<J-=l<P;?Aq|3bLR~uEGRA-8m)o@w{ajIkdlmcZ#`^N0yT?CrZp)8qq7zVhlYbkYtp<YEBVD`b|{~d7u?cz!2_LO2$fi7#77zC!vN!>0tFfxsuorTM@W!xMVRP#qR^bv17^-kW&#8e4-PmO5(gp^f<bU1&CDtjv2!YCV(++$J~;;|_ffA01#lqSv=xH}3^G_`uw58y#gDoyq2wpMiydjc$J^|IX>Q*Bk1oVLo5%LA-5X=8#S3Av>fHSYBV9-M*>~>zW%j+ZhPork??e7=dHnxw*|=>_jU}`%Hl0i+o{1t<=zsA&ckJ9sZFOS^x@>-P|66<HWpBKp{nv&uKDaOaEnIH?2z8s~y6+LsN0d;XWz_HI-m*V_>@59#d{1uoTi(w~Zl~VSMcsDp+C2x~gD)eyzjt2WmtlTq=&vi8|9NDO?%u{Ior4V7K{=ASAY|V6-`@K<`S9O9=isxu%lQ0hlu>^7Ti4#&>(4=U#|q;^XZHBuvU9o6Np_5sE4Rg#9e>+nZnwU=4k3)X5Vk8(e;8r+_It?j@{~-D-tTemhB;i(2W#kYun^+r7uS2c^-GRz=gtsGVnQ}Q%Z|=1TT1Z3f8Ncm<H9+Tsm!U<niOJ+ka#AYFr6@+G!Z5;T{b|Rx$*Q?9O5E1#G4`_NAa+ZRwiJ~o*$^z*bEW*kbt@cbE|ooMl=$ahelaW6=)Ly0#zfMk<FxxYyeHw$VSHo1V|@|$)DM=|Lt~Au49ia?YFaY%$T-pg**YW#H3{Xy3f{>K{}URfm~+Co=f={gK?kbZlWx3kRiV)*GbDU_^<+Y9cjcgVz1%b?T8OTBw{La$DAD^b4JlV%VcTgicum{WDGD=wKp#7U>gwb(rQ2z32cH*5}*L4Aytmd1Oy}jFb5%{9vl`)IT)-7AefHLhekgz7$p6;d<Gz4K$PSHCkWwu-~<{xoJ_|$2*Lr4kW@0yd1xw^Naf<e*+hsC;R1|@1LIKvg<v)n3y$sR@PXN2J_z7Zso>#EC_n)=RIm<ihE4_asdV7=Yr_iw0c1f119<QO0^;cy(NroIC`5w+gaH8=%%vf-(Rjs!qp@5U3L4j?<I*1<2<;Q&2gdUqpvy<fjt53EBOD5jyX+QPv(ZR+=b*vD0Y{=j!pXG!5E=1+R6ZJyif2Luj%VY!E*Q|IIYKxU9vKh~r$Zq^1>_26Gr^+51Bs#{q~gH=(?Rmut#p}>M#BR7@Q_qII(U4DbU2oe3daLOp|bI8Di_X45RC_C<Kh90R5~&eFr7??2RR$=zoP<z@z8{LGM$T$3KES5h{p1Oq|=t6B|Vjn?_lX}&R|5?RbV_i6RAl`0;OOCj)FpB8zv+Qib-<KL8Pc;L$o?Hs(WC!*Kq{ARo&#=dT+uMw5cH!h`6ZgN_;QC9CiDtV;LPeXPvk|eZ6pFPn?zj?y`TClCy=Yby3JtvH@8v8qr_kaxmQ5uW<n|!e(Ay*sIR9!dG7Tw)Ock_mk0*?yb5%?}$t#^;Ns?T4opFs(h>yRv0y~KH>MCMvj<7Z}ba>MTm@4hAb_h5&1tU8C_X*W>V3)njDx5dlB5X-7mIwfxRS~Rc<OC_v(Pefe3UnbdJm0-ygm8;m7FTdr-Av;j(1*j|}`If^+e~=H_%R$qU;l#uRIZNW)#<Nd-E}mFs*T1M#_%BndQc#3pa|VOtxByA5!=toq(1<b}S^Ute>3NM}MdI%iiXL6Zek5HXEOtGCW|3E|u+saHrfFpt|0{(IGZEl~84h2XR9_qsDwDWS5Z@7(I%)KDQ2K(df3NE;+cvS6ay>W}sL<I-1EuVV1MN{tS^t&4hLq*1tR9my5aVH;^Wsv3>Pq|t057P%;*pcV?DMaa;=y#}m-Ml{33K%v5e34iGCpn{@eV&Z{>a!@pk{i#IAF!FD)DRPo~BPdtv-?(k!rjId7GvHE>nkoWB?e^|w#78h?QS=A7y<}#udOy)co6zI-uX%L3ZChmOPcD1^Ajn=C`q-`^jO*M(sQ=oVCt}Jr9_b_V$F;!do#S|cMCuOTlj^`xxCsX>jB<c(nZLp9-Mt+1I{4>j|L(bZJnFGXbaLp>LDF<4%mW9T-ZBW&>tg)+HWdoXY>To8L;B2>*hk@hKJ57u=~SI_qR^HKq5j*1T$}0t#SLLwVBz3Qlvzv^ku)QVIThpbFpnps(PXm9jHW&_Hc>j$>7`R)3BE$DoJg6KKE;?bHZkiWVlS(xp{i6ef9ZBgY}tl?dqKH&uPHWlR7OrlVp>y&ez$0<RD|N0bXpNqH7}5k@(*?{9BR(W#G#&K(s0pKEWc|_YmQ9Hh&uRGvZt_%5!V{eG~L5x6imc4qMVIZlcFA-5f4sORZ&*4x_La4Nk(g)>oKKGN~=5`Ph*=lQIkdS88JESrz)%yj_y{`nwQFSO%a`k*^nv1aXD4dL}`GS7y6Ti3#Du*nVd>c98HIACd%5B=!StTlZqA6=%rh06Lmys?yNNA9E(1usWVl&X6Tym6k(?5rSq6T`f`CoO;t2i9M~#1sc9j8-(IL^&djJrY`UmUmWi0BdFV&PRKv+|F8a#Y3*EW==VFw+(4Un5(m8rusT|^ikALMZf4>;}SIW1J-|ob7@7*QXbuymoowGzS@g6!@iuP>@Z;!n{;m#@k{p$xV;Sw}?#VCZ|ZW~9f3rDL7qjhHMC})N^tTH_?S_|P|Op(L)AY`~Q@|MgfqyQ06@ROyte2;Bmj2I*=xFET{*bzSe2SuRm@-gI&4!*{4w_Eai9JzhV@LzMy^NM0@->9S%?4<D|(ojjJ!$Q4|;j&9_ZXc1puI$F|qPlj_OG4{-J8bhd-|YbO@yvMCseZ&~01^ZZl2ma)!h#9u0to}<A{N=X4Q@;WmnU(c0L7Ux5|WM-bucdJxAHe5n3ELyNP(d<xiGPAFF;|I2@0=}QKDkq1iJ)x1xJUCGD1zT5HSiH!O`wRufI@hv(a2+jF?o8q|Rg@m}%1*ga(rNU1jghWEL|-H608vJVcdb_u6_~u?_0p-6iHCoLp=fYyul3BnJ`&A__PF;vq;6&`Ah*F{%tqK$Q$`;M{&};E!KpnK?6>h}yWHPoyUL51}9k!Gr~%odIJmQp{q{njowO4V>Fc6)|9fu1Ix)#58mkV<j2e2E{Jgh_(^23k(CIT49$6uA+hjiwO%M2Dlo0F6S1U!9o%;Ovo?+0zxMjEIbGm%m%|@rjnBqb5gZZB009Anc27qo5Nx3FPk6lhVu;)jud(&8UXm+=4<iwgRL|F{h(Gz*ynD`?f)TcmXA=~Yo<}I{0n=Fyz|1IufOKq_Si-z5*FMi1du35658=sB}+gE7s3t|d#C$V9*(Kh7~j6ie-ckt^wS1C`ZAQOav!Uc+&Y5&n4IL3(XorH&Z&2nDmS{@ResCl;6As;G<C&G3HdEUDj*GwjKno*N#~-<VduW8<G$V5Z?r%=b*<n-M#qF)Wjr2(<@T1LXLX~zdB~XV!uTzA)@R88BR1I}i@y6-`CA|Cgji@7I3^mgN%_VQQZ^>RFDAe`En<$TNsQErm@K(f-KerTr$~~lsk*pWk)OFP)5&J4Wusvz2xj777+DN*M{aX8@j%_w)^vlxHdiEdBrXnH0;4|slIZ$THkUZpC0FP&DG(1)u}n;vs*O3ZLs!VpDwz@*LaT8t`3fU^ad$6|bnfjw=ehB`kby#li3k`ZEKodXk;AZwxEN$y3>aufonCD9;-@&ZCKod#k|4!mlR-c{^bj!*b6QNim42|cJy)h-R*u_m+e}d;Nsc=tEIBEcs?|}|jfQ<&HzlcRDHfa8J4PXq<06$8>Qf~Af9D8p{4_>Nq#G8K+p73&qT&?&SL9MC-`sM{+$!_?qyJnbl+m^%jynzucG8zZk(7%$uShS5uFf<kis`P9o0W~&zt7Z9^|@ddZlXpml932CI^5Qk%|>#UN(QSt$#OF=Bnz0}001bduuu=}!NX)#9wJ_BEHUO;O_~d5U0f)3LF81Us%cr8uFyuW=>2o>WxI9}y4#N5-?5pYbiW&Q^_N*YD~##6&^%wUKnEaE!ji-o3CX0$x7%LpP*_Bn7^cOnOFN#6GjTW_N$ONVJ~piNwIgUfiaGVZ-~#HVBcYqnl*+zAWs^?WgzW_J7ELdi5{=9S>aajTWQvMFfpd!`vRHO`qnF+M_4hh!D49J(Be%0d0+H>#k!hmIL~_fHueq6&iS7I_Kd43_<&CG2x2+>4$lK$cCP_qLYN{&J#dfqZsY?4jQ*SHfZV@CTY^(Sh1;o}O8JSu{d)vUn#msEdZxbY9ma)(yj)qMbbF!za8lvI0Ds?MjFYfdkF=}EA!qm*ilj^i|1B8*sve;tH<9Yldm<7t%iUEdoK?2f|=Ay^rqZO(Y({1b=u5*;W@yB2@4YCiYG`RS+5&-}J0Fyuf7#=7T3B>VeG@2z@n&}7Rp$L=<5Jl8TDI`rH6~!{nD8PV70Sv$Zg9HHaCcG1ZRF<8Yp`M}ynK$uifAyLNT=~gPi3Vh}GGA0Q<%C3TzwY07tN@yOk1nn{^F4c2BrEZMdiWMe>&4hkC+Jua(obl{#^zj$yReS7UpDhK3j=Cs@zQ7~lK!#E-mYKbd|UX$wQ+yYTIUbP7;)8gwiK%^{<<HqAPKBcjHYnUPoFIX8-gA=n$=d6a1{`_<+$moo~oK4{v*M!z`32Qtvm8;Bm4epe8n7s4K1EXAGA{vEnaNVkQx%=Gm>2xhBgu!8*2QgP+_3ls}u-!p|5pTVR7YcM6;B6qZoMZSxFg|FGrcQMpYBzURDu`S*bgDBz~<sh7Jn(A}vKt>gb8C&_p~%`127HG*1p`c+nQ-{94f!qD7`{T3bRgRMBG}=}Kyj+o;bmP+m6M7XlOOO{H2~OE{UpX*BlNEt{9CUBe!`OA!oHwI;Qq6w_6MvbiK_B;sY9>v*QCPBn8}x!H8#9}_?;!%s)O`sK*2X#0&d7SzjuQXDge7Er?jpga&@rx#lCi&R}{*N^jrSky&x)+}|fhx~+KdlKUhe_3q?<T#A$)2Uc7u;*tqS47O6`jI)HLrt3Wd#?tVYrgFW&=my!CZN0==CUK2!|jI8>v!E)6+$=Rs<Nvn6}(ji;$3BFPe4Z#O|i!DnUxCSrl!@SjkW;yEv#?x+1F=k=W`KRSR~<uYMsmWc~8FvrnwGemJV=-&-gXXJXe^B0PnZJSI^WB*xpWm@CYes292n079hEK%bBA8D+c#G+XrYLlyXlMS~)l*DX+zqr}`NlJ7NP?p*3It2BZ*xBppT48Wi-~C_W@Tml^gZzYjm$%yWS{RPn+;8AFQVl$z9`RDrx?h8j=d7;M<~ZG^p7N%oOq@KWIgh;1V%>Y7~D=~<#P%^AO?Tu41q18~_*HdX#_2?4foP-R4<Wl3p)))u_hhq3Yx>fY9Za-~jh8zCr)O|-Wx|K)NNOBC?1V5^i@X+#I_rnUSi6%KVk$&q%%u0x^r?;$)|NP!ey(-`Gjt6MRtdv%zwN8i0w<-9S+q7Ee4^;Ib=13;dSiG^C{n>3{qxa3%Ar)J4e^H$=l0<3o0gO0BWZw)g~+Go!~?^7LUe9z_!9qEpo1Nf9lx)7xjnpmiQl@ey*QI75qIJ2F^B!>ADw?klcXw4L<$xMRK4uqq#UNq|&0CW=#{XrFa62|~-LN5+O0eA!M2jWBiRCXN=mn05_wS;7CAAshZ@4m38AJSH1*W;3cQ3NZuSAPp5_h~$Lv=)zxrKNPhY9*@Wfb;vO4o?RjcIZl&l?#B@rid>>iBCnavY?`En<vl@_sB`&<gsd*2Wm19U~HX64FLn9QHqra^S5L3n&iwuq~p@!5}%1lYUC^|3vsr%-Q1!I&`kAZp$6;p^+-?}flDkW7%_xSTx$}bu-6e~k#EnOqJJhaIk6yYh0`Z5J<l<#q=zd_)3i@tZvwf<c62v%+7B+eq20;WEU_+t`~M10XvqJKF}iKBJUqpPry|UeGw;6`x#pd@eq$#{EWfscR!76cp_5l{M9#`nAryy|-FE!EavR)*w?ZOo(JB)*CSCdX5YU;q-3Y{al!z#@VwLdZBc16*I7V7-nD`K9<(Xg@Rxk3%+C9_R4)7hY|B^)0G=SV}SE7ChJjwgm7SVXYq{l#OeQ8q^U{rruI_)kG)Oy|0+RyM;K8Z+TI&rDZmQ>wg+sEr`T8rTP26j#BiY?=-J??SuRG$R5OWO6g;+}ANoO)aix_jtKQI2R@2E*?%v|5IIOZIw0v!@+}Kv{yACq@DgHdBLvB1$>ak?Q-asqsbvsNo}-uc28p5|&N@p$Jey_}RjkitUi6o4U7``yk#P7c&;2t>1l5CmhW5wggk2H1OfFm`VKtG?z#OZMtTp7m4C%QHV@~?r@_}#yMe?!V+&cTu^@dl`6y;opnJ@VNKcew6~il20u#&{ygosGs~!e2JT+f1LwC*UPJHPHD98IKgOly3NsF~YnA3y$81|e-xe;{-d-O#iCqGl*U8r@L+~l!hMVRfM*{P-NzI(V0DR~n{~0r<c-b<kj%0nwq{;{w9h17XJ(YgK6%V9>oG^KCV3X>|eM$x3o)GmX@r9@>=HM`KPFRo2BQn{opq=eoaY8v1GL<7gs6Vzg`DQ_pCW*Xdz<Ggfa|S4FT6_69?<aV8@hj*Oq+o*UITZaQ9*Q0nN~I4^nT0SE5z7+6tW<*hUqF;dBMX01!roHBkuEh)tGB?FN9$_0w?jmGgMKt~zbJ{%0?LeU*U{-B8iTfx1*GkGBPEdfDn?6_**&K*y<JzY{w4rdRUcZlC~T_*8idU(yl%RGc!AX-;R^kYWm18K06CtnlGleCt$cqF9TQqhj^)~^rRw%82_g!m9k)<0c56=Qni#ZZ?~x@$98CiRr)S-rU`{ZWmG8h(f>09zK{kjq2!|~L$mFGvlrfX{4m<iFDUCy3#WRSA1=jvUKq}2@GhD<3pgMD4rm*!7bpa0!fC(6aCont1L9amC#Nd-%XcXF=LC(CpxNcr$7L7gx_|%y%wA(Ol_Np1WQq{4rN`4?<A|!jniwo7z_x9^hR$C*t{BY-&p&}~Qj1D_iqK+*7lv#N;uR)qM5Fy6LbXgKGi#;*RS8GakjzO(bpvub>hSG=~sOXO($lyPDmvey_iqsgww>5`?Cnq&33ITy274}KN9dU4#KjSO3Oa$4q00lA-=Q2Q8-%ng5)$$Z6naP@8o;<bWHh)ZX55jI{-HtP56Typ-Na>eIj$K^A42wxHgQV0Ha!zVMO<gVX_XS1)^>?hKcKA;OELMiCo1>=8#hZ>LZhXqSdaGrnN+AD3;=_u+1jJUS+Mnv2V8M2zLp|cBLr34s)@X!SbpNxQjWbGdylqGsViEB5oR3A+oU5Ra8$eomj>WZ)gKjuMH=kM{FK{JCQY<faa6bPIq;pe8?bt&%yVyC+Zg_rV0GVjBgcsi`+5-oe_EVJe+d=D`?*lV11)q#{lX9R3<^g;aA=^r}zuZ`ky3`D|k2#-mia+EC4Fv*c7-N`Z@Fu*MKT8Mp*!X=wO|cqNGJfb8QB_ft%(sIocYDJ-SAV=*D|%<eomv`?x;48{UoJG<*(8mk#C*BP^pLjVHF$t?7RG+7V1{0&&G~YVw)Mk$xt%Ke%r1V1@9p4)3!oy3L{LbkzxFn~HyXvI|Egbm(>x)k_Z2}+zQs<VLPVCmN*l)wITQVKW2+71B8bV39wYxwcn3(5;5PJw1@E5>{$1)FKl=;H5RQyeea(WYjZr?RI<gszSV}|NngfB!ed!6ti-fj$4|XDck}YrfJm{9q6589tX$bqh$$Lp(HT*7nlV=yDovZ2FCXCOR%zO}VKbj!bOx=!_3-$d3bz^hB{XHJga4+%^*3$W|2<Z>Ex%q83`?_0hPzj|70><t-C!2X$lGy-zV>`)~P|VoJSbP7Jc+F%la&+oM#46BnZMq*vR^^a#d3QQUeCC?_x*v~_o$^{|?wzTic#C5?m-$1pK*P<CG5O4QQMT2?!y#Q*U|34!@~rashlud#UM<A*R@<r+)%O-~&*FOOpCsHADoEy{-pHIEF}z{r?uO6a7|`~C+UFN_rJT@3hfD^*cYf-a6vu{j&_b-{w#p!{HcK}JL<*+dC?f6oO|qfq;p&JLc-0{JP4hftqYXoS7)+!1OxL6fjwWti$H9oTotSY&i3g6-%UCIr=2!ATabLMaF5JkvzRv;pE}UONY#EY$4vHZivNKX2BW<_-ado0wX-Q8}sU^%!Oh*+gRuhG4#D7+125)QZqcwC-N52jwDP28CdVX+aZxB)2c)*^UC&)O)k>q?t;&W~ebvo%-N+T#>eA{{%Q$Fr)Gw}U^>D3TiTr7>D+WI76NCuQyI<2(sO2y-uvZ1N3M2x_bh4#-|{V`KLwD5J6x`y}Q4F}DYO!z!qO~K>|NtBKdo6NI?@s~M0u9<77L55Z4v^BZu10W5Y!A?3dMA4{Wo$)=B{#}F@>s2_He+`aY_zQ=LP{Zl2xAfbqb5GtO8esF@T$VWxWoUJn4!u>$D#4&|yJml}7(fboAC(IT`N0i$iY1S^MqAA+P}(x)l)0V;3nP#`YaQ==O}h2RoDsZ=6|)9u)(Xcrg+XUvis_hfy{J9fDWWcx?X>^a^)tZ>)&`goKH;$1TRGmXm;nOG+I^Y!IV+Da$n_-ayVsP>w#H^pmu&V58?L2>5lj~v2DwAG^?qflQQZxp<ycJ-R6PkdMMEFaPjtAAnCvTx4lR3P$*@pxk{t@rNGaNL({aVN<cG*9i&M`XnGo<BV8}NVKN~gE1_4)bLla)@+;i8TO+`z^B}(5q@w*9rGe9+^T0YOWwrQTivq5T|2XC<t$8@W?J=lJ@Uxya1^!k0c=IzcA2qLa&Q8x|6r=?g(Z$Vd+MHgtP?K|V783s!@Hj+rBJ8iHDu|GQz<q)vr=;_+hQNff)_HD?63Vkas5?ku~hSxv?IK8Dnk{8nF`@wA6A;Rl)Rl~v#SHl(vhNaEiAE`x-v#&p`-_QP>2(cq`o>WI2li<KsYAo^j3IO^rj)}ccHYQfo>COO9#tRXpj-!DWmr4FDrs*7)tad}v=mg(e_cPzp=35@LDh{bE&z=H&B%fVV?20GmJzJ&6<zp^*rN{LxH}M&YwAZwZ;3F@(HO)sbA@oR(`@t{*F&F7E;l_KjZ7=gt&pQ7mDSZP1(WU@z<*4AT&j>l_adb*3K5~@FWaSUKq_ULI>`_UO^QCI-^r?Kg<QR<fy|N?u2NG{Jt?);x54z-cdq1+82%S<y!UQk=vaJ*w_*Lr6>T{tnX=u1n6@M`)&cd@j+yyLFZ-Be1b?gQ!8;u#4%P%giXRlO;WgSiL(kgSL?7sVfwq9S!hgB4+tg>OH+5dRoa0K8N;sGFwo6Ao~#7WII-EZ_O6)q!HY2U9dHxyEFYpK^<DaWrphi7iBueDy%dAdW+&@BHEF2BcHy6a{Vqdi=X#Pqzfp0zApMW8Hi)`MPLM#7_ZHWHT4?`v?E`%*bEa#bhCFlTRW_;|HPeMa+D7L2f+<Ghv1Wv`gbX=OOSwh+xC7d^ka)nx_la9kz$(YLhhK1?FR7Zd;tjnt!l$!I8nMjla<hDar21LEHv&0lapHmwIXGJL?Oh7b@ugw->pCa!?rJnU%wbiQ`=!)Q2TAk7h$nl8VggL1J|!|skyxQ*40hl|AVJW1amnefo_q2=N)8J|vQB1bc}kzq7l&6Rf-N3Hy_F`2#o(|xE%r&9G9K0p<DCd<|_OM_g4HqpRF3Px5NmH}GK-2PuHUPy|$6Z1GtCAF{h&LC@1;258{jF;*54;zBt<AlQ{FO@fN$>xVRjt$S31cDloD$6?LQi0!&p!JNTkpuL1(Qf#b8ba&d=sFfJ>d*E!MdGQ^9M8iyHrB)_svPt4W_N@cs4$R8Je1DGmBs4+`~~peD~TnACc`bHUjtGCY&ZvnIQRVb1tJ0rI-Awsa@GQLycB7?xN@pfE?{it{vQc%0Rk6Ic34BJHHs{3c4;Vs)8>#>^@9DRD4ZF#>}#D}S=#Ghk6<e@iq^cyXMPviVf}3Rql5=y^_XydZ_@y>VlSGQ6;N_ibyLIU^;~PYp={}&(n%!*9ulq<U13SREHS#cqr4x!dRdKx;=b$~5cMuCy344Rm*ridmm>t&oxnl(y%mk`J6`M&*K1WZBcW^beg`FStj$>jd~QOjRHp($>oK2Cpc*1)faOQ%=GkauE|*;jvL*dz&SK|ul(+)|@3{s<WG67D80X*_U{X$8nu6);S)tzby99JTI<|P*;F>(-G9@5J5Hv>175?}{;%2r{`jr$RUF}pDb#moC9`yg1#ZEqG$VmNECNFoLtW}j=3f%_PU4JQ?C|X4@q;KIOnV?#E`eI(_^(DvKMJ8uTk|bqAuvtH|E@8M?Z31MGOFG(3qH~ar2}-gXl6?CDfcdORddY{n(o4_Oz`W34t=y71FlKe#HFfxChjUA&)DS6nFXY&u-i7wkxU1?yTS9p#);kv(B}IQ<E-|T9W!n1{FKN#%IV_C_sjT_(YgLA}4$<y%wm94hL)DsO>T;WbQkS`r_W@kr!mH-fojebjSzMQD4?E6PKV#ccYg%k=LKS-unl-3R<WUspd=2JId^lddF4Iwwl7)XPgw*BPmV6sWa`X;10eEZtThJ^^KMP6H6M`z5znL;jbrpC<G1K8f%1HmE6r}z~5DfZCgpo;Ztlp+W!=j^3tglg=(*V+x%{AVk4HJ02M13>-MeAEz<=HlBo71Dh0KmK-YD{wH%0iW_^gM-vJYTDG!^s@FEJYsGhH~)JU)%lzZ{xD6LY)3T4h^mTx>eTer=wA%lUy!Gps-R97k(KVo$jMzZ#Kp_pEnYAVIhP{9!yb}Nts5B>|@HAF_94Zz`u^C@(m)fi0$v8FvGmf)JQdxA-LvW-tvdX?hIbGE0!55X#btMv62pQidHY3qQ$i_lN*|783;oQ0^#`)Ci*6AX*ptx%9RLW64ye$VQFwbnawFZ>roj7CL@*>DIkV9vGm$RI(QRuA2_>;mnBMU>P)+CgSz$VqK(;RibYxflvB%>V}WOw-q|IDkM_Q&S)3AelPlM$RXKDCtqZMxa3&R*OP;gpX5}DWaJf5!krhS0t3+f|ZRnCa?uPamESqp*D(#_)mh^vI*E?vIPJUQFe^o^{klbu;e-yiWc1B>a6WCeVkUBm-2-6pqLK>bTsIS?hUgzC!ii?qJYn~gW+Yx+FRaxr2iCdX#8w45wt)p}a+`7PKP~a*|A80-N8^+f-6bi`KWTA?Uyj()XLES=mEb8nH{td;sLh{-umS&XIx6?s}_yo4Zq-M2Hm7tJJEn;gFaIq?j|7K1zV$`VWV7}UswzPja_JqoFu>lbn&-c{wA{nJXVFQ$_?E8SpXF!eUJoH%=n|}x{`Uv_T8G^WIh{~v@Lj$z7&>zVM`gAWTbVWF(Jt|g3*ok(dkASfB$H-xkJ<4!GN1bpBta$$b{gK-_f&5CUNmnQDt`Nc#5>-v{y?N8niacWo^!#Q3KUtqknot~gy`@riOOd{1%|?%QE<n5)LOq~BRUCuN?~*x9U`Pe6y-@btg-$m5%^A0X#C3*Jfh%*Ga4>nH!J(yjJjaiH(qqQLd#~&qv-|vPaIXpWTMDZYNqW8&T)Wd#?X!8+{#<+mZ5N|MP}x`lr+?H?E~QNP#MN3CSgfNrB+!EraIWe*oovkJu_jf2%D_qsN@wzx3Oq~-?Kg`mH|>G1X8ySbB_5`XHb5Ne=b)ApHhQ_*)dQkGb1G8@1WsZIf)0=`mM~@ttq$9oED<Qh{b&#1RrI&L1gG5CgsU@Q=u+MH$d9uxw|NBoiGM72CUo!x61W?jhGhW!3(j513L3}~&DREHtqN~V`pQPT=kDvrek`#r_&h7bgIa3}iSp)vc6|XG<Sbmaj{*L3XSNxJ;kQxPKgUB{fc}hrfgBqnHd?R2#_-QWM|b8U>P>C$-B#f=RMU4!tFY{F49f-9^zS}F)mJL}px$+HG&Bj&SPQXe7<BQLeNSCOKWm<%C+~ydV9|o|N|jtQi3lJ6Q1@q}x(fx`SyAwPY6v!7?W3Cy>~$~m?LrN+mDmKHyUd4Cq9F-{PC0(Kod|5Ac)6S4>&~Ug`7i(hgjZP|-E3Du=jADkfH*^l{u9D)$RXG9{G&`pwFw6|QA2*`B`%T_bopJp^Gcum6`muP#u9Dto!DemnB$T-_-FV0(R*QELABaU`MH8Lr9hEG5}CI4q+LO#L1R+M$jwV*IP-W78JxYRM_azA0L%QStT3+tXdLERxIhf2v2H6u&~STHm!YwoWhsxK6+)R(a4Xt!6lcQP_6X<cViO!MloUu#Ri85F@0bD_M5M)mH`*u=da{9Ee!vT$vBG(qr)kO6J%C&*^oWwiL8_E+CL-(9p}6wUM-~I8{UKv)hDIF&`lPOroy_<x&k@&YVl^#-@fR@1|AVX^Y=#oxxg)7R#Hd4j*#FGxONj)g);wCq0&;oqb_Klo2z#71Uw|W+8!U7JEL<|#N**A@ty1^N3OV2L<SY0UXU*auek+g|L<#&vN)$SCg{43Uo6Fy0jbx!`8|k?HR^t+J%q+khg=C@sAfU&mJf;0<RmBFu03_eli5d715ObqB5O^1KH$OinWppbhxl6jLC7_}c01E*K;|c(*e)(T276xgyIAj)Y3n}4QkzvSYazk~Q#ni@?Ig-CSf2%Tg!j?8k-HR`mzP_Payd)0SoT<x?%}g6KkKK31gzrz>&Xm60n7Q}RpKZs*BJWL&{cZ|pXTL?Z2Di&Ko~N5mYc0Y$WMdYu3YKKc>6=@P^skzqZ0HqpqLF}$_A}tTcvPO+m&X%LH#BT&H=u8^!N8Nq^*2KyI}GOK!`s*iaXtsz1fSTB;f2r*><wj9wo?`NgrdB=92KX0%YWO-&(k8i3_zysdSntL=R_Y*4cD&VCHXlh#|4Aoner<|g&iYvo4RIb%115dVJ84ss#%!OTa{w3!RPNI8A_vIFhDJ&nGCwu?fVPgD>jE?GA?{uaP!P25MU7La;EO>3JlY)#oRD3HhZ(zB94bW)yz+Z7W9Mwkv3NI_W?xc8}mYp!y#B@td~+Zp9X+SkwF>j=rysKKMk>ZWFTGDB}I+fDmOkwQU#Zmt5@f13TvlqpxIe}eh^FGV0Bc&7SI<an_;KGHd#BNmuF$8QtxVKO`JU<M4T`P7-h?i<~MkDC%T)}o+0a{UXHVXh<oZ`>r4_gC{<{k7R7c_f>b`QVvL!@Ef3z(<GSD6DG*Bf>hKw>>GpN@u5s{^3sW7*{-ZD1Ht9{wN?$qxJ820?1W0-1DZJ0C{Nncr-$gGY9Ck2jap6xU)*HP{ZPx>%aD&GB#Ci7fDuQCfLTxE+Bk{3kYMKqFj~FT_$jhqzzSGfoXyn`9;4zyxpMdIoc$#x|HcSk=-W+hEJ`vym2Gu}A-+BTC+|qs1zs^e54~FxluvOq?iwV~zNlVqHWW}fxr0EJ)x!jrs+LU~Fg^jr(fsbU{A|R=6pAZt$gtO|~1ff|g5$HO>OinBs4+!UPd|6<-7A#}{hJ|-yoj|7X<{wA^q&|{>#U?Ny?VfHjJnP4uCa~wS1e7H@5Z)GkiVY1?^l}sIOQ)kM1IHYSfh}=qQncp2H}l|O052pPYDa9h1(F`J)<}-e!QKEeNkr|cNxdToYj-#YiMxcsrvnm`_c?Zs4tL;5H`hJnh1=B@H*SG}AafA8RBlC$xS`a=0l=Rqz-VW!^z=4Q<fXENKLw0nyvYQnPTW0S9%MAz54qEA4AQ<`H3TPa>l9lH=<+cCH(DOitsd%l79Oym;@P5Z!Y+GI-qMQbHPV;>(8Z>8YV4QE-*p6$TJy<p(y|?WF6WP_jIib7WXkkVdbqhJ7h`*^+l)e6faerOkiKl!#J`6;3q^;)IQ5a?{~|Q$uwYC-0d@lgIlqPy@SpZ#TjRM=OYwp1CV@4joczqc6Iald<0zlVYq5{P#ak_y+3!2w-jTgqHyg3#%m)!nt*m6pjNv3@3El~2k$*)6T8sMZ(lCNBVuC?)>ut}S_`$0D7&3tRh23v@R$`ckPF8<VzLy5%?;R+WIX#M=Zzm=^Afc}(8HXv+>bz!4Swnq(uY6MZJft*YtJ1{rB#5xu${9wr1{R?OhAEMu0(K%X$E=A3QY#Tvcjcaae<GWJ10{ftZj^BCN$~V@;~f2%K64XM{L|E_Am!5paxz^_H&XobLmf7-r3IJ62@0-@Nk~L}aV3%9476@tJC!rEaHaWo4VHP@Z7z16p3-3#?^=J@ilp`Y{BmYY1ebhm)-O09d5&O1h=gZ`xyMn{^7|MZB+p~OdQ8-_?mZTO9_}u;QRd^!VisuVQ!7jp{4FLUVhCvGPf+(b<#e7zw2ht~MOwhDcXzAla0WqH(Pk1?<E=E(8Nxgv#q;>t+X^+ZnP#?rDbP1Q`i@cO`~}Zd&cfVZmQAt!vwnN3Vh-eUgXLIQcjT4EG`UeY_XXt64RmL3X2R^hM!l!W;Wf-{u#xlaVHJP927G)Rf;5Z<HG^YWM!;)u_s8u868f!!N%L$@$eo1K=W|*L#IRb~4ES}`rH8C}(0~g43iquPoI0b%+g9WPvZ$z5JA?tWu9o-Sqg41aq9dqw9%=7`C{3}h;o4I)r^HPY;<WqV+EB$EKgX}VoWsAo%sRervNMdcb(o7G&a+-uD}z`QH@_=0>rLFujUB?xtn(LVEQYX!EYr5lcjvszE7wiR5<wfz%zVU|nJuZR@rMv!KJ&~Djnv5i!#qzqy2K0gP_OWRCAJ2d@Af3dS?9EA{StX=n3LFu^#2mC^2V@%ff(+`_ZU{Un(ooKP`%0}P{@Z_z0tg?iZlJMFQ3smWlV?REC+E?D^V8#Hd%g680Ockt*7~H+*zK94$W!5vi0F&>73?*aZ3aJwC(zI8>@v$d!7A)%L)kbIZ==hFPC_S?kvZ>HVZJ@m_argN8hn{!pZlDlbJAR+=tsewY{FplPU7lzk0-D6*LQk^FC(@6zOwEn#YY&Wf&9f9=5hK<M!VGu+(OsDCE@?9(i5RAjiFS!GH~ncX-4aAcx9IPExbVk-i;x3#>EmnGiAzfJmEgu)(&KM3Ru1Qp$Fvw4veh;skJ<2>+`V4zl2@dl)AqSTD0X>&2K@gFu=9zFMa5?&DE%@@XK)-J>?L<7W}t6kf&2h87p8(}fmPqb(@<hjJ!VHdtub$p^PJkZ)aJ#aPZKzWDtjj@Oflr=cEDArqE=(tz;1!^L*zZYv>rkkz=wYQx62ZjimCpR|WcjRGF*zcNd@{|YP;%$MG~^7SWJ)HmJTu-y9`2~6JQeEF28P(`jgcInpAqDu=w@Bh!7fF|)gqAt?IBE6>J9~m&Bon6fj6;oP582m5)z0)u8sE<iT?g`hn=3f*89oYR)dT!T`dA4>7ns8#Wxv4;W0Z$yW_ga|WLr@IXoZoxg%$!acT>6PlH-dT4hlvA?@t;^%B17KKXebC9!rHSWuR0{3&7AjOMPRMWsA8i=KQHpfb)X$XXH=Qjw`;lnnC+&$A!9d<uNlOd>|o85oP<Y7KYLYUb}^p0SdASWW{uqSWtq_;<P`G3Uz!hR=IQ`r^iqkLj>L(^uUe;^ZiHF*j|_FKxXmbKsmg4oNIlH7jtemx8#n8_K@09-&@{dG{Ult)+7u@={56$j1<@@YP~JA5Y(k(nO$+Hja3`0&5Ic&xe4FVmXT@r0sEBdy4PBTy_hu*+dRKrM`1*zS^1t2>@M?6J<vPg62n3Nj;HZE#`IabI?bo@>E}Lk^RZ<EG1C+Vg>g6KT5aW@Oo}h51P|S4-RUOL021=+KDPxohrP1_a43&E^O5MN;Ws^}%{6QTJYcd9}2!m>Sc#c8|>C+gBYf2i{S*Wz7g<4Jg-Wb(@gLQ5{)bd=gDf8x||DYT=cZh+5%4zo8I;XWEj=g7=&^SjSE5+-EM+JGHNJFIGVhkd&eMVa(KZx=^{$}~O^RNqTN)jQ~D%GCDmf4*XQIhDo6~Luw@wTwXNB6KF{m5d$8r=psHdD3!1jy3aovPOI2Ao9Vbi~m`v0F!@UV+ZcRJ|#r9TrR<SUX|0T_hWjjSS!^9;Wb!p_#xQLkji2DT1F}kFpg<3Am2p7U*h`$ThVIgO!05MvUS1i8Uf6V6Ij07&Jb3Y*&h{5l!|;3MOqaJt&x@L8JY)otG^_AV-J_sJylt$ypG}HHxYry~H2?oRB}hnZ3k2&Q4`R0}<pWl2>V-8MR<?m<8JN)#q905P9w9l=C42)`408D0%B+&bW1-ar+Y!Eh!>I;%%Mxcov#>$3YM%0n)#RXUBAY;@Kv|1M3G63&@{fkIHt44`3%e&@Lw#o?q2i#3NHv%rjPa1STT&HP;V;o<@}Hg^MTpxiG)oZui#F<+!?*{@RFsZ7Q$TZU7bLt~>;?{b6Qnv(YL6`=z-tKkAR&r#r?)J+u5BD}h9{LlVi-r@5S3bA_~Qt!g^IjZgB>7N!8B!Yx5?)(>Yms0n{P??AAbx*!+H{_eLUK);m{!=HZ9xO(-~M~R6`foKAuwn;2JxB1=8<b{MT#NW5dchd(&ml)sQTA)d5JBBYVb)>}Q7i3^55H>HwftKMd@8R^RL@cFwLizJG-BQ0hAYS%MnqeOmteYD`60ac@wPL8M7`>gb1;kr3kP4URgHgH7idt28GyBxDSIIGTu=B~AoQPKw1OP60ALMwt7MS7i!j+t}n3na~9Ib}e2qu$U<KZ*x<_MjM(sOF6PA^G<jC`v4(%RHV&Q&V!kBelp?ijqu>G=`?7tJFdL>xoOxlom2FYE5%D9^`4E_@|*F$z^K5dKMgkwkIcs?mGe8^PV6H&Ox3XF|F1&uEWU!fMgz)*x479mD$f?Luk(>`u}sQ7d-Vok<(t98epG8blXQ^WnK!hA#_(LQWh!<}4DgZp=;^Dt|H~N3om&=Sw$>1btbNATZ%7bz8D0fKr4q_!(jE+en59vUe+(09w_pk4%@CO7n*9X;esVz@IsnFz?QVd8Fc#4~mf|PCh!AuwnL0K8jNRWNR$2I*JsU3N7)iF7-h@82kGn-(A+DcG+7g1@d>MhNls02<7Cx4<8Zbn+)FtzQxe{6bR?_feHfQZ*=}m3&l2Pd?-qB_Cn!sY47$4R3N~{ydFhjvyHW}r+eeM;1hZr(}Qu<Rb%SQ<m%CRMUiZ?+}zFV|C=v`aZOc(3rjL+n=akKGaOs<V!+GsOmrrsX_n&Vg8-L92h~U3KHUI$D6?JFI7FxTp9)J4IT+FCOHM?9XV2RwE{;2}zX?$L^GYKxYzYXb#dsk4(EkMr4>_55JQ4R~dX7SPh5;=zSOSi6`^sOs7|pf=CQ11aOi|JH=3jI!?kndTEh^0l%I_69C22VRwc?%I6d8W^V_IplEQPH~eJF{N@q-M?4%<r!FR|c@3XIM3mfuwncyZTZ_|%|kUTM%Raw56MG}peACjnO$?;QsTQCk78QabynT;lEH_(05PH#`N*T&EBysQ05zm=RF;np_KZ^n?qgOI>kJNXXnKh;vqmkdeZ|7m6FGG65Xg6!KUbbSfZi>s`GfhA}b6z+hKkMZ1)Z0<fh<T_Hpy;<Nl&FD7;+iouqM-x_=+=hY@PZ$wguX@HwJt34`XV1OX7Ep+k(ut%^4t=63`htz99%<N8_Mgt1zT%*3MDSi%E?Xk6*;$-i~=C#4YTM(+2S;1~yek&e6{W!;i-3AUE325p%Lte2S<Dxzp7nkg|UOc8sCD}?kjWj56ouejf0}G>&e&P^{o_5llnrH&Xkf5`u`w&1c8R2MN<$EGDcL!UvIdZSZfp2W|pvTLBT>I&FEFc(RN(X6-rE0zU;^NY>s!?L#L*3x0nl?A+zvv*p68!n0gO2mwNynr!sJ8&&e9pf~WBPm$h23!>C)~7Jr-3w5wT3fxqQ*kG@m_`rXg@X;!UgpKxYpXxz!v0}>f6Zlo?rn()Cfw!XJ^Jc)v@Kc>?kG~KYa{ceJ0fU1**TTZZ~L?1gENzJwLoa;}X$DvvdnbT`x3%#iFZF#Lmz(M&uC@K;UawI}2&OsyI>iYco^r-Ed4e)sS(~?zY$kGA{Pu*ofAk8R>x|MB4>MVt{_gMD-_%4FNz(wr5@9tH=Ed^I%`j(1@<vuam6s@)05GX7;fFgc5K58c@Al3ShGB7co?xjWWWr10Vtw`(6EKcoGst3k~uhcHkwRN#h|kz|5Cm%J>UQUw;ZJ&7b)vmpavPm^r12em7=#?b#P%UOZT=Ba#+)d1t`poe>z9{V{L48ru~6DGh0z#{P#+DGabszXI`=8AH4)P4^4|%p4rqqe(j{c`=W|Ui_Cy049gYWxP^a!?&tEXYr;v6GX=^8NZ?M_(0D27o?rwBf0AT7uw>pBbO#U^Y}btoaDE|ThNNB@?T3!Ru^VU%(;uikJ;zikZfjQ*e$s)wn^&Es5=~ZQtZGu;)z@DBOI&KYE(BGK`~z#viI6`QH!+cQ+HixQ%(R1;&rKWM8qu4b@G4CmzT1Vp7rsbV&yp6>DQ#jJf=m)5<Wn5&?yOp{Tw_5zhkg+tUlkVnf8>G|0i@o?$V*G=(eXn8ip_#nQ3j|R1DqX8G@sb?!`lTUA~kLS69z-*h4nyl97<TMFu%uRyZ%))d4@m#OL+eC-$D^$%V-w+qB*-*%$MT;jnV=i<zOoNxJbQMOXcI2mp-O%7iMnlYD1CEuG}4$ZM|Az;OPC-VX`)V7!nQ4BdIrp1?d9(2}r6)3uo7`vjtqm0fK#7G)X>5WB=f)t&)9*`rn)7dtiw)S$HEYHQoDcKU)%%@{*_p+A<%u>)5dRbX60BfyHCj>e<zxVD;Y60=T=xA<};KaTk2MK}zY+Hzu`eBI#yTQ`m!E2S(zfR%pTK#eXI#ys=}m{s^KZF7vMncb<r(8|f;6Ctv3G+w(2aBhy&(aVjE=wJmMt@0bXHPR~UA#c@6eDN8gppjdAf)HsEF(*Lyt%Q=*(zuH;X55||DIOc?5gwxKpDZT!+_SOSH0PD*YGa)q0@xOS%nz!#pdab+qh^Bn0vXzbdKBg~Lfz6M*D;Wd1Aey*BnFHjZ`;7l#{TmE#X!UG%|31KDgh1%^%iQnn;p*#;dE`gx2T^iOFgHYxsDPTCTIL^1Q)|*ag_mfdv{qP+_svQ-Zz>Eoe4r{ZL0yeITE0MpCMdYkeN3X_`hv6`RDr5z!Z3-x48=3>@9ph9YZ2sX-9<5D5-dUUhyc-DuTiy6NqPWLiI39w$%mEfL&dL{{=p>w0;Rz;N~`hE|W;s&ci$EZH^gYS>RdU!+EyuUFn7fE)p;`B}T+?Y2Z5ylW;wwj%ep24z=j==QnqGh4}Nq4f<Wm(C@|>RfQC=PIeiRBL}h3P#Zky{>*W7jioDC-(G*X*P2WG**e2<_=>l~MKo(&-q!6**phxpF9N<Sen5tQCxS3t4cK#K_^4wQVOwV1CAFqpyWsecR9O*&Mzi3;5$|!#%)6W-OIY@qQMCv%y`)tJg|-0phMA(HCrbnRQ!OqnB++c~`w!|S9^ijK9>k`e@-Mm+8mWnmj$e8WL0m1<TX-$g5Qk}G5i7s8wp2mCZwop*LR7Sdg2aat4MlFb0+S^EOWg=T#SdlP47h^|VbD;VPGn|TB}31WI0c0MBLlUhl_G{H*<K?Y%ee;{yQyA(Xr(j2cV_WAE9qmCJj5RdLV9~bY9VcTailz@fhd;Kl69=AaLT#Phx7TGI$et8y1DvX<BwL7K4d|`ok<N8<kPvq`bTV*c_tyAN35S<F;2U(=oWQ*%0<-l8f4LEDR41IlsJ#^a8ztqINz8z+6QWQ)LHXqtF8o{9&LpJq&Ig82#+5%+Qmi9DJuA~Ng=my6^F|6*Y8{44dLF1ortZ`_H#<*O2m!Gh^LP5f_Fo)kN2_XmfPkk5W1%_dwy_}&UZCXJV26h%cs6)L)bNnlr&O77;C%Y2T)C0!Pv8%e2rH7P|}}b1(GbTd^9HqKoB0t|F^<InQKwGHioaO_ptm&c{gSAWs?-CjJ=n$?F%>_T9H6{-&`F1c3`YK%-&=wH-i8IGjn9AXgD9B7Y6>5!hn8yizq9T$w1V`-;}C=6Mxj+^)OQ__sAk&fn}i^^6lL#gV(*i!?gJ#l8!X_s3oD={`&gUO`~chF2OA`wG=Q<M03bvP=9Hk590Ze7-9n*(m-z02d<wyB-b%9trvT5bOOQ9D5Z>GInToqSAF)E-J7QE6OME@*g4(1n#)Bw=b8Ap&=vjitux-CCk5>64e`~>Y#@jDl8k8VWr!eL70c~p>kGY3nN?Md0C$6KG`!LHw4eY*OrPz_J3kasc|X(JugHD&<*SDxAcsE)L9sY6F!%RBbyNYYm7}eaZl22(K|ZSR<c|F+y~7xjhgMvSwuEhP5_2GI8nB8>j{HZ}?gjsNhr?AEBoN9l!S<f)%|xDJRzbh~2zTmD7Fjh&n@chzWHVC4D#jjDZ_(Nb>OnXtfErkBD5i@;kRJ%JG!5Xuwv38@K{&kIt4yO*ChUvtAAz$(+He}@Fl~T@D^+Uy6I>Zttpbab#}_%ln(wBBBp;BHM#j_8uO_1Z(R2I}Pwtth;lb=>WNE#$EUg;sSZx0uf=(#~X}0+pPvFnXfqR}6<d+pG0e+cc1Y20wU3K?ZEJF~GZRf#9`i`TEpOKL-7#wCM;<N4M<fhE68MZutVOqnlp%|Gt;pazdiO-k}DqB1_;J%j}Ny3*3J^7#e0}MjN(rhssCPu!-GAV6jdX&TW6brm>rkG;qRM~A@a78C*xvLH7RoYy+FdkR-2WXt`!j0h5+1(c%8XC7ggmV78h)}p|FdKHi$Sp}wrgwI)wG$EOFC*MdP^Sk$ABRN`P4N%~PeP01$44<(EX||?cL+F|d~yqtGEjQ_L(lU$@pjMQy>x)ZK@H)?m6!O~bc;}t5secZ&F<N&Qp>2N2`KAi=koSm66HS@KZ8ZaoCQx17XefN3@yMez<Rz;n4*1KDSGe%O=d9Wc%)Z|W})7>z<@Oq6oPcMDTs(1yQ6=56@ep)zN+hC%R4e;+O+hodic}zow>XNe?nKg@x$4Q_=Qw@FnZZ0<siO1G1>A!G7n1PD5C7`Tv=*vsjd?@#2lXn;mOMi1m_wAwkKxMfx{x<p8x6@>-$`hKL!I$UIl^Kf?!~+`O`<Cb<}QjihS!iM1Zxy))X7!K+tD3<85IeiuMwITRQld%3&2aC%24;JE93q36@Lo<d)Y8n*U&^%)=n~t#r~#0Rj^`@4(kL`AS!_R}ADhK!wBJSbCajd{kLaDm<EN^L?hgF+c|15`~r*P&Qs2Z_|>X<*c^HaD`r>0Okax`1yVSi#UzOb7V%Sq6%R)5EFQkfQVxwJ`ID|rUObHN_zn3Y$VG-$^`n`$UM_^8#C?*PLTz4kmR9#+IYOuOTi-YnLk%yASfLefn;V4gLs)rm-<(3-*FnKG%1^AZc<9$Sb37bXl=WXlY!(k0WQhAzP#RS@v)0L$=g8h3o~sbf8&|@tAIulY<O{{ytg~{=GZD8qtRjme4vl%u)79E7%m*lunKdr3?sjkAwdS`q;Yu1JcMb+ehl<m&ZU3C%HMZ~@<!Oag&&RRHr|ZOMsK9RYq%v-{`gb><A8zw0ZFT!NZm%5sfG%>BwsJ_lHsZC&~AY}<&;(<4TGaozuN5Fl#6`;cB)>{%3trJ$IB-Gj5#(+rEuifmV><{0}Z&zDiRdLrtP}FSfF5wuRX=CC$Ujt!v9|h^0i>5AVFO+1d;uecbITijr9FF!fkelPLLKyD%@$oB{NoskiXO3Ha7sh`u&cPG=mdrvRp_O?&X&%>k_C$)$y1iL52)XN}mJ`BJ>$M2G%VA@_NkLdtle^om>G51RdE5Ca1@pX?mF4ncB0Q-wIk@orZ6ULD$#D%+K}JCj{13ccTBQ*2*3G#zD7qck&|dvGp7uw>b3MJ|n>7eq|^)DWp(b<4q8Rczn@@1@5hVN!>Dwh>8!>{|X_%?yM!>NIxoM=NU?}YbjveU;>^HD7>_=Esh+F6FvZHi3iPCLd1zu<t2c3Y?g<5iJ^jMeP+iJ>u@P&LQ%-oY|q8Ju$ztx%P<Y^QV9~B($V1qS@;GK;ESFMlXV`=^6z5~JT?YigmV@{^3tu$XscN{Fy$bpAqfs3N-1Hd1g8cQ&yR-~|CHVg5;9r07p4)Y>&X-oWZ>#hM@5X+3XW=*JKS!xYU>*YxDr9Ov?TMCFiKHru(_u~NL<WZPsDV+1!Oi{=(l2pM4j?OYT<(r)#|AvCJHk~x>Euv<#z32kZ!5c%i$<4r*B1wezwLuk~Il~wF3<GfI_zO%p<&5!v`USTxnH1<2@V>mx(iI5e^8W!5r}kGzeGs$zYW9h(w<#Sa!4I63xZmC;=eDiDXm(!#dt#j!OoJOp1<Y5xPVs@J3F2R1FlRdl%up)jRtv=FX$^=Dq0Pu;)fim_B#FtPEwUs2Y8Ai83;juUdmy|Ht#S!xCk?R7?U6+Ze<C)&U0Xhi>q^!cPOOqyUzi2XMXYr`SrNs6gPe&+S`gNyekFoFWA=o4uNPH*}Lmes~b68>9j?`CF!g3KUeXru2+dg%e!9<CuW}c|B8{MH`q+tjf2fp*k>$J%$Z~HAKc7QRulRP{hu!(XhTS9l;)+k`IWfK*%eCw$ltPjXrr06oHm{i(fa5KhNEzy2eGbM#fx3aTVyY`Yiw$qB!$NS_TvV8G-7`H|9JePP;*ckzKy5^#t`QqoMS4>~WI@==D}}(<3$LC~;lwd(J!nA>nOg+JufMn$xx#3M~?+lFAa)wM#PH(Mg`0)Z!2XN5^)rpaYa=?H90=uBsyJSkQ1Wr)gM?K4P(Fi=7oK`wZf6$GVKQ57Fqz!SioGgXC#!_&gPRXahizih=P2XNbWzs7HxYoo)tM+cdF8Pkhb{)UzOjZYYP4Fi<~&gH!YVpO;$II3h`S55}K7<4jr_+X<2Z0Vng|gXfvSkCC)H|E=RQxSV#7Td_U*9d0WN7@3Q&XeDI>x=M0*DL!O3)RNEap7awfzqG{^W?0IY*`+A`CvCUe4+E^Zt9uUF#dcrEG+KhWOA2X@lS!fN@k1fF>W{Q|-HK)*By;QPuCi(O>8@ei6F*Po$jlDt%6tx$&+S-h&FCfxah^`Q4rYe1;ZbKlGzX1dI_2O4VdyD#2(zX>fLF*^BVm+6R8pJVX2l)v8rR|kxU@%GJ<%)RJv*EoxNR3rYXy_G_7O~Y62qX?9VI}2h`KrcH*jZ@Z7|WPDQx~F+hi~Cy{K6DD+AfDiVwCSWcgr`KWABpn8jS&B}RaET;xkZs<tZ3?E(B<umM<NeG93~tJZz*yh~1+lr)5t-JoRN8X`Y1y}qDWq!^V6?s5s{Yxb$URc+ku_+&Iovyap=jh~0xc975+MGMtu2asXyFd6_pW4GfDS8sfexkck}3W8G+{dLjH^hlcTO4L%*bJth2Ren#vc>xN+3hL}-@Un^C{2t(PWA98B08QX#B&{B8CS3T=L#w-E%)B7O5#0st9<dh%-Uyo7POX?~ecjunI6RBH#7sgRmDC5N!VA_12=S9pR#SE6ERm?4cEkHdEuWOVe-FU-PI7iZtlkz-60O))HUZ%iGtBvRmpy9kcWnRFDCXh>Tt}-@d88xi4R_iqG<}Y+Z9+l+^*~-man9ML|Hw5Ur;Y?U423Uu2KxrMX|0{FRn87jBLtuOr90(U5&XM`XH+g2p|%yP)x-&+I5BYs$2CQbLsCmk$(CRgR+%cE#gm$Bq4dOcwTMeYl=~U(1)v~84EF<S9UX{J^Vf*z&|9YBevUee+WxWjN-63H)tELK7Kx8$tm}3C#@B6~QhJcw<CtyvS-%+P#A|a_ns}ofu?E_&!m`D6ocawKfnUbb;2;Yd{K>-qUpeM#-P)K*E6HB2n>$Pa#-3E}snz#Gw;kt!+NPqru^jhoIQ%|^Xip_FKo=p~soi<sD)dcj4Vk~Tp2lQaj>Xo?V27+aR1k8hBI?z>7Y;Pig_8P7Bik4k$j03n;?{++F8XxI)=%XyDHd9NlBwk>g*Qt+uAfV%JZqv=Q3uRcgi)cONh7JHmjf)$gYS|$;S^8hcRh`1m~{mtIlv%H;-xsz2Lt$7;lJ>p<s*hjBgb8*UkuoUVe||-)fyJuX2ixF3o;R2LaSnhbwf_O_=&2kKjtk@0=*y`9!pI)v?JZJ;J7#n<%Xx;V^{9GE1mZyAZ#)5rfr&Xf^$1|M94n3o5vsOpQ<OkeEzh;85Bi|AQMj#IjAsOrrGSBUV>pHMW8f^6Xw$*P3-$3bE3!(0)y*mgzTZt01*OLWrU-_D|ZO8gFw6q&a?{4|Fb(N<IX{o2-~Ma`G#fGxiSdliuRv<JNv;!e)|z;N^&M(-VBB~8$?{YkHqe=g7k|K!PqIqa<)}#$F)o_Sy1cr=xwrG<dJ?ZTWqMHrzT~0WM)w$QnFzi#Rb|F0a-GFI&Xh|H(2dx<+9#l#c^DR7Zq&4lfv%P7@3UDG9_yEF}ZxIvsNE;+QyfxgG%A&*u5PoaKE52r=%S{0^OQuS_LYWZ?WBO;9Zw|bz38Ut01~hfPi>cDlN1XwfZ0)@5D`h2YPSbmFIkTrX=?+Q$_W1Q}^cya{@3uZ8~YM*m-`Yo;FsV=o7ATAg1cu6D2U*oaxM_-olX}TOd+&2VIenTscBd3+`oA_?&3;zvoe-)Fba558@o9FX?T9sRn_b(ibg^?UfyO5-XT<Bk>eCWZdB=)y5<p!$T6vpc5?V`Xd3)!uFF@5mGVdRSiIxqy<)nXogIVD_{X#o#b+xjAUEW6awfndN1hQQH!_3Y2mjlnQ8l|_5@P}x;uVc6tz^fY&*w?tAJ6kvdJw0x;@>l(B8-Xxz5pU2VZBS0pEuA`KPhzxOH7<DdN@@J)XkH>Vm3y*3@~fiGGO-GA;se9uQ?P%zUk>lh!9TvE}9hzxtQ-e~dUqgZN<mC+0!}NXeJ}e#I+Tf(*BMe+pSPtZEbttYj%l13?yqpsE~s#5#q%sQFx8q|%wZFzLF8pP|>N<)xUuO%*NYQG1;osyc)e^XI62tT8&X-@NJ$1*q1!-Ce8%2+b2UhYta*mbYAVS2=|m(W2u{5`@VyS_e#eT6UjGAr9$FCWg}!EVzzE>g-t3`SUIPO8;7HG>gqHzoNge#>`hX#+Z)kb|$6PRJ=OEc%;rh645=Rko7KkHS{Ly*y*J8h0!SoBST1$Q=iDhq&mP{PYIYk0jDKPPfW6-w`eRwO?kL9?v0&9Yh)-zrBK;i$CAcIWbI)Nw(<2pBCB+Ad|Q3AkE3T5m4LFnBdZ}r48Rdst;%0d2u2}!Y}14y1y$@h3MAlqJ{gICW`C9Nu|GD2KJ1#|-<AMwOrGFNc;22Y@RX6&cpec=tSOYi^BYUz*bzA1>;+u85seS4XQ0=CI06#a@Bi9kCJKns&LIpilgU`77um6NxedmCjR^X|3sd~t#!g_7k=;D>in`;gv|U2SuXZX*^$+Ql$Iz_)zG6mPtHD$u><Wdg{pYARb6Tl8X2{>c|E(_Jh$o19z91l1s*a@K=zMdX7o<;x+wmAX&Mp0gO^yW!nJ~=4Ho&_h2Lsb8DrR&{k)tK}LF|&E=orZ+7enjhHi2KQv;!Vo{Wt^2tn6^%MYg3{*OPn4CXP~{vSc;K6IsITw5kSnR+=6TSu`u99`$^T`~SThyOIC&W*|Ib%-vSMiX;m%7zt0?NPC`<t+h=v%G8NOc$yX*W+dxsv53bjK`4o3a15G8n1U)XREx|OJOh6GkRX1=(*I$!jU=VRDSMj}p8vfR0T^lFCwOqEUPJd9(rZwMMU@z%uibIRY)B@P=>@99>@Vp;kZ>8yIiV|B9bYHH!#^QX5~W&5vk-bxnID94oRHGWCw4VHcH)#$9cjsfg?ltjz|*nIz5rE2CdbLbUcR2I81g4UkKteTR8FiuXi{e{*e;uzcyGboz>35iT%9(ByVf4M&;cicO5;$DJwWOnxKqXQb4Bk`_mhZt#%E8Nz5<B}-kc&j+XKWk%^l}xy~Yl4rbpwaZYc#mr9lh!;Vo%=8iZ%VPd3!ZfVaR7Ila&0;KwOFh-~%bG}b=)Q|eMYsXe{pL6=euyKz0d&VfphIIknoL9P&=P?Q@Bx98L8IGqZp=2e^pV}Uf{?f<6bA6I^fyc4O}Y6;jF?smh>n+Vn<73U{&SVsXW!pyR+=K`pC=KE!wMSyTCFJhRIpijN#duig;IwoVjLN^gJM3I4)c8kcFvRv^#SV_Yy)U^X*n<7aUUDkQ^frLs1XSDu1?4%%PNM8_W1$OiFAa3NeJu(ashdzdtJs{b=wA6hN>?d?gWD801A`B%l7S%{Rvb7lCDu0(x((=@HYK(7M39g_>V|itrFf6AyTiw}ull4RsdC70e;CoHs)P;&jI~^zGYRd#p-T<v)gWO{(joJ?Wf)yAAVmyv^f*lY9;0IdZ;j{7zuXSH`)zd`^Q&pAMMST5Df7VAU(3G;M6luTnono}+@KV!9#af9Ez3H(iRitV)hW*uN3NCXSbUb4_yd->*c7){>u@%wXN{CxH9<_#p#lf*yQubVUiIquY`Q#TD{h4;Owz_y!B$*&#GN`R1%%2O-LWZ43parh`x7Y#$nKn5q2Gx18L=`(4KT;Je=nDLmI7jOS;ISZnx>-;^-Some#@2ibqc<KCP03UJgLkFNrOwf6Fw1YzJ=WZ<%9>{g`yq$r&zX9WAT-@sAV*_uz{@rWwkbXa0pMN4DZd7K<Uv~R?hisiBEqPpZkCwgKC5C1DZ>BU1Ktp1S&>3xt+?b;jxk_OsiRuaCBlerFu@?t{;;CF+951ukF3Er+!S}HXK^by5s3DaWZ%Z<9(Hy>O)Ymiwi8hvPMFF=LR)3pqX^EgU}u^K8=p2;io)T$k~I507x!;fQ`oH!ZBv51o%nZo;t)2tKcn%GJvZ2tw_^*~jf_V%iAbCqj>DNt!0oO@MXN%O11=@R7m@rS?3eCg96CJds$fTNynD#2_Q3xRB)`hb!-}515I0YG;Yp9H4IG(+B1;uDdJWt|Wic+K!g)YOHa_Fk1T)#2QM7FwjNq1_SqoNECXolDNC%)ZPH0rhRI4I1<f5fi0^ZUt!d}6NB-7bZe47$w!rrB^?&FN@$ou|{Nw5hvQ!yz?!_#VDkod!$y(N}SeQOQ?_r#e$2M;pNv7v<nPK#m}u@UC;>|Of(B51;k9)iHEi(U{iL#7B@1#H1p3&7A5@09Wcj0$?d1a6v~)aI`$ml{T)IYURPcF?pVVa)8_Mz`fX^GcfTg5sL%<0}%UwUB2*FMXnw4<)RbS%ti~lptP<l&5FZOdyMz*uNCI8_npSzPvMMQ+^3^ATj;JSbgW62wQ;eW2WMz_G)>>a!UP~XsU&vvT|;Q$jX>T0(F^!Fl5dQM1brUle;>#a~_UUkj#{dj*nz*^ff#La?V3fa4$f)`3Hby_?^|QR)Zm54i*IN<tFxFHRz6apvtP8!VDc|TMF1{F&jZ-XGxLsYNw5J!~uQCbYaVu-9)pj2?UmDcq@MsQf98&1bUY{XOX9mN~y<To#Y$K$v2JSgcM;HD|F+BaADBFzf^X{uW*c_49uiMYS@>rU}nkgNWP!|P=dUTYQ6iF06=Xqu=!E*Wy1s%-%Wman^eFnHyIlusZ-QuCNc4*1GN^gLm{PvTyLGW3PY$2;ZS~vQBn?g)xqQ4)%hs>T!{{C>JEE6k7I8KCo3g~h$ZKP*GQ<4-ZSwq)9MsXXRrx%Sjrz%YC876oC!n@fUBNRrJ4~1l{Zhq<9#&$wW*);26$iyA#RK}7tHnU&1<Gi(7T^efLS@*r_j~l2$6PXP8H)-pNuIZ1Tg};&RD_ITFzJ+A8w;e6H9J6$wz|$CWUz_fIYP{`aoott}}euCvyt?u)D1od9vJSF=a%fn@M>A$(Uih0uyZf`OoiEO6YtJ33Q+-6t{W}{KkiHSUcP(mXNpH*$yV3^wf&n;EExkZjNC1ET8j}L(LH!v;~cn{7B60tt7PCzB5f`D*47W@jvBNfc+zZ$=Blw_`xuzve$M%nd#~Lk3nK!x>QQB6v5U<6IaRHB!v;Z{}ZlH$#`wjlh>xTJ!o!yUXpH;()|HYW={)k>IaQ)0@fBvaR<_XjB=kB<J8|s9Dw=0Sw%IYM#Sb32OJ+D5`j8{M0HVhP{1$Byly`^DyyC(v%1%b5O&VZQ`W1U9~NKg%bWh0{__U4y0r3889#uZaV{zA#T0DAv`CQZAg#o&LTc(6R~E4aw8?J*_q+kI(UNm-xn15G_t%shRKIozwMZq7ky{N5J+}cW2q;E%X=<%V7$$?$5fPuaOi&DmI%dIZIx7qU2t9qHP>@>9j;}do526Ja9k{aMBd>B~y>wXsT|E5|9#hXNHd*>JtO1S46yC&stuQ%OMh!%zx3)nWK#3AjY#DMG*vCkn6nVEvTPWQHEfMAW#cQV*FqYebe7Gb|gTo0mRJk}y+6Sq@sN{CxMQwG!2kPF+wo@LX(QDVoE1tBx6MCGol>N}!6omwymbku;W>P>V?LG`3nYBuj`5mn;&H^z5@UP*tidTlwOR?pqZ_)-yAjxD_iV=L@HkNo$LjM3neREUzrlD83P1?~@l64BiD{E^$Q%CW7UJ!8FN@*kcgksJk8_4usvGf{6LUxg0)2|J&hBy_}LKCMVvDBO0LJ{Ov`u`dg_8+#)CI%B4Y<E_(GM4~>2F|%I73W9`Ng{Sjd<`uf>72fJA2baRT2k0R4V;ike^K^YnlrhuYQbOy&;`GAc&Cl?j{;uh$G%0T-@sGhB#ec1)$;XCNv+F9;5L!$-jDzrxG?s~Uf(xeA>@ZJr#C-aXS!23P!#x%+NJ%6G{6z|a5M07cTSDyvmdDBG+L}oBUdGE0e#jwHRC3K!A5S7;}4ys0BiqzOvSNrK^j1c)uEdu+@#ou9<PZ$jbVkl3w-K=){LKWQ`G#>)u&VJ<xFrE6<fFBz5&loE?S*H^VlNwh;;!hwXhANZh`Dw({GY&;QXDU?%r*uKzChWbq>|v|E{3WYSc$F62EB*2V&<13nHqa1kwxI1}ShGYQZfnG`~oL1dE|9BkVTw<z}uq0F@mh_A>p%e(mr<yh+(-lxqs|mAH(0o*3$LAy?teBD4m;uNHUk_k-T>epG;z6O!q2q2z;#uIxY-K}W^Q=nN)_MCSXBu+4%eYY>n-vvfB)a`o&k`0N7Q5GeS09_pAT(h3fl(~UShv2f8~K$!!K-LXbMCcUE4sG3cWVgaesaoyFG8YiwNiFKx|(e6_u5;Vu+p`*cHdO(4yAiJd_<NvF57H#~3qN#C%OvowbWR?EQNKDv#EiAH{B>s_ni@{NShT;S72iijC1DfT9<){Var;;>adUi315T53LbElDq6lkX5c!rIbi@+YK^D;=1(t?0Rz~l~J1gNA#g7dH4{|y|O%3Kku?ga3(Et4^d2^fZgp&s{!bd`S)HBQxVjW^D^@MJPk8v6b|C?_;~#SG<@K{hB;h48m>^&Lp%{2t&}nlA%aizc8>whZv%p<*ZGJgQ%&__Rics4A24JgEBk3?jb=*|N#C#82a-98ZK9gRGgD7X;;9Dp{TqL*YE9oyH1Km1`{IBHTxn4~vQcJZY~WXOo(W1rAt@J$NrEU8O#csF~-^$Ix+AQect-;~RQ1CXT}9zaVH=h$8t2+1YerpHZzZz&;8b)#C_~3h;D`IPiF#8YO={BV5ym^O@;Nf%qRLBNISnh>uvrjTq@>)SGkVez$p42os?J0T`Xq18v5F<xtdau;3REONu(rAX_5Th{l@e)%E~#w@WQ<vkx}|M4k~maF$hbRW$F@`05-fd~6TczzNfjYMYLXI5IU#^`yH#JKl+`+fcLX8ox568%B}qKo6j~`~rh9zS*vU%Z<pJbLit3;XWT%@|vl)`obF8Ok#<dMNiPyJ)bRu32ep;_z=+F)r-iNrXfDiibiNP0+EhP=_1^XQ#zAZOQES_#5qF<bea<`m`<5S*TobCYXbzCVSQ94u`Gksw8Cr_!S#huh?wO`g=7GrMVPMx@T|o&vJdkFKy;tV=owFwmeh#N-~9rZpNdEQEQDNa2KX*<LiG$OT^af>UO+*cskmt8!b1^utsT+^oUZ=QXVq7$E#J0>2xDY+YpTprz1GyT?((e2I4oyAmTUzzn-&kAaqTdp^=Y4iVL(+P4ny=Oa0EP>{ar&A#k$KGUK$esq+}d=a*oBEN;NL?r}K*dPCU&Zs)oZ|HXzbvqf=FC@l7y2NMthg6}1H}vjTjK4{8`nq7srifs28g?2uhSK4?JmXRvVTNIi(nY{)QkX|er5R$A5C;sy;!p*hN;{@s4YT9-x|Dq*pKvBqT0i5``0b+B+_R%+?JQ13(;yt|G9hTeC8tU%?OsCj6QnP&;ettIO8GJ*qx2rK6QDd;%pCr0+rZkJl$2?0}q8h(Q8`=F@4?k_?Yo_ZVr84a@@@E}UCrP@VIp~;**ry`u(mL7=Lz>UoF3^iE)lbn@d=^9i`9vdJDpwpvrj8#qU>q3mb8V*lbjC}wT7Yat+Z;ti{7HHKR^ANCUz?H`9YrsOt9KPd6%SQd@lg=QvcV%6<juJKCma_Z`!g^TCc&C8r)l9iS*pI5ggy%)ajt{}L8_WCEw*Y;j5mS#U)bzQmU$7K1o2~CZOcQk|pLqb{Dy<}+dV3AF4<bw!X#mwugT}?lF!?Lg**Fex1FdPtIHs@E4uwbe6SF$7ZZTtIldieZ`}P~ugiSS@3LGXxV9jeo@w*f9O11d+J$FjY0u*Cr9u6N)ysI(ZGXf6Dx#>+fqAU>nJRFxg(Ql#PS;*f*xf@v(=$xMtts!dIk1IXRl}&=r<x?u49Bvj-yv>SZBv#`G`4W`^28`W6dKRVQ))0zA@&W|k&^RuJ%$IUM!n1>^(wN9k6fKGDySAecsEn9~1jKp|CCN@`h=TECA5<)x0<jw!qp<Y8Kio4%&p!85E7qlsH*u21))s0rAHhZ1<X^O$JWI1su(nz49SoDN6e&e4Sxl1XCxOGJWO03j<eA;97_~ev#sKIJpd(fVz^n+z3e5~CBx=mkx{=LOpdUCyUq4UuLi-4gfi**tE$axHGWGv?594-jPBtdiugZgWjnsCf^8^wP2sRGH^Q4xC)>JshIT3K^l=z3z__2kHDBu~JUWJx4-3+Q8v|P_-W}iOA{(MRRd22<a-(v_wu4aL~dn?&J=e0$Xv9o2GQ8^alR?R=@KQmSbfv@h{>KI3(bmWPK#^i2Nq%O4$!UQIa>2Yl)yt3&mHRp$yL1&23bU07R4DI~UBxkjrK6DMp_j;RC%q%#%`2HUa1Ww0=4IW6-vB_dz*KS3bLBI#3H`}BtcQn>B)$GeMJ)$W)o+)PxAbZdtQ|6@os|b)W-*@`O9C#&({EFVfnQXU1$Dj5&jLU59w<|t2xL7>}-9oHo>uri*Vs!JpS!qnH5EwSi#=Aib>EeM8=%N@^OLu6+`>y9><3=@Im>bZeX_iv#)u(*^qQ0JSfq;?kq)6q6>v77pscMoj=jS2>hJm~+1RzYPs{pCwHju+~uxYPDQpoP~xR-;5o*XsegsQ+^#})3E46HlDvGqNYDRIXOili;4HU$?c)ZL~Kf3nH+ElejAyrq%xVl#!FUgb=^AR}r&8-t#q`Cp_W34M(@k~u<6O-&@>UW2M>f&5@B5y-{$6y+4w2~FEagjF`UPw>~#9_e}83D$AeK_Z>((|<uxgG$!amI#eCMN+_=UHV@Ijk_69#LJNF%P}okhO(u$nFJW=tolE$c<`<I`w-eFXGW^S$;#Cf*QurKA!iuG91I$dfKB3J%CXKeH=y}0;eot_?zO!QiQ=!qV)Y4b2ZFXgOavlhG9+%xIXFE8UT)1vV1NQ8-4fc_hyx{NBU+7IDj7g-%&~{{)j9b>0Astk0Okjicbe68+1Lp^RsC1v>?bb#kLcPd3TjP?_NO`{oZR{AX>xD!wiSho*GxP)FHWbgO>y`3)NxNe{F&OWEM_(++}EE+awez1f*8SkkJpyRioem6qr>XP)8~7fwuNC_?Pit9AEyL>7=~n**e#3^O1C)4-lz;hlKa#yrk895KdWR0I<l;>G9-bRh?{`u0fy90095v+*;qp?`Z{_N_zUL<V|{;akMTp|+xNUnPSsa4Nkn`NC3yxT5s;*-1264K<wPO6w&c<y7UDRZ+<*wTe99guITffH)wH>Llh7PVg=iW6rw`k@b>-f*Y2L6Ow3Zjnfy)F4&x$b0t4Np;mv}cnw_$uI0$7Tvcpoq>K~apMCvAP9@7wdPIt2RKfE7kgO61R8A)h&{b+FY}nMX8pXp4**6=3iK91g9$BaVxz5aE<FYgFMg^eRNsk72m%R1icFy1O+VCx4%9(YY}3wbNwgsz2w`FQnfXAw)aR*TAE6Qs7L2zM*-AwR}$eA_6Di8i(XHv_EEnXhW2IyWURpWvna`30K%$hpM&>16)CNCZ{*h3IN<j@PPE%DGyU{ZGjjFG|f{1OzQg_*0Dn;BZyxh^EH57i$g4dEN`uJ1WDIcDLdN!DX6%eBOF-dR9OMl7gt=>G~p)A=IT`&7>}5awh~oLZVFh=&5G_S_S{<!tuH9Co^*u1IT8*!?4KXJ{7+sz;II(d+cznfL|S`xdj<zK2$7WbuqpPS+k7D!2V(Rh9pNKjUSZRp>m;yg2-;W)4EZ`0pxY1o2q)?PffqNvyp~RO<9+lVYiL+2$>ktfjQIfhP>v<8OWXPB$B8WpikTcGheR(4@${TEQfjB`xnF#p^b=4}OJi4ni)a<SJJG9bptx66C2uhIq0=FiV|Mo$Zw6e3n$T%%O3_>+1%f0ksg>YHMLNPF?BWt7&Dj9B#tiJ1-V9-aldx)nmP~j5{o;Hcl2v>$Lt4W^h6RG6*f=n*29z@XKe8VH++!cd8TpUN|0TBnPkJ!SRaX2DuE|ZoB29i+eC|rH6NLl9;zy*2L!0C45<toipVSlX6JdrlGxwg3b_*kVO|97iWs4aDv2@{WXHN$PQ5PF7ipTcjIF~dI21?BeMTm(Y9A$s<pm+wKPB{_><3Qtp8X6=a4J2+RX2qK4Dt8Ar0^`tS94WvHGjU0z)T(wQ{EZNZTH14f-pmjm@|ms(@$;phn!&XDKZmJ8rv?1fE6}s4rBA0y_vcPkA|#|GatmwrtPP8PDNDS_Y6bvIS*lVTB8rIpfUM64!e?iS@aq%HTolYA$_&>Ow=(MZ`~VXv4dWUUc#T-_$d~va1jFcK8F$Qi9fFfesDkvBFo`p~Fn%D)l3)*i6|$qj50%V%xtZvM8Yi$br{hdMe@ZOLNgabA?`<2%14n?a1*%<zC)i;PbJ*u~nxG~nAfqUu^M#U9L&&V8(=LE#Z4(}yo#G$~52L9c^mKVTCUY8B6I)RxoOamP8%rKmbp+XA5J!CHJ%4LuvM5;RuikMapsbGkz2b$PJvMo3H=+nC<-&{7;)o8%gUH6vQ3ggANJkA+vex@FN7>#t1!Gvs3~q)r@)aSkdkSqT#2h$Qo#p~o_SagEZ(Qj)d=(*Rf#MIDQbD{LQ(jZ*I1TN_d!`27i<&%c?!}D{?g<7AInN{vNj#GNz!_PlehSibckFzJtAxX^#MB!W@lKPCFoiu@WxnHbMd^j#;gHd?3FmSc$M>0VoyR^~hf?<%1gA;!4Jo6&vk4xT+Yr(Lu)}L?(r5@fMTZ3;5Ndh`6r?Yypt}MX1*^aHG_c)7907-Y4{$bkulWwIbb?V3C-^B}nYTX|u8qj;P`{ndq)0S7bis^Ib+IfjwsktlR=_-W=D&vDk*z4gwe^zcD%@FJb_u#-87eo00xt)yZWXqQMn@_>JO1)7Zc{0H%JH0?i)b56<t0&Y7&?U?Wo*lGnh6dE=X#7e@1;8wx{k*I<veU2>H!V7)rcz+Q#tG2B9yH%=&rXvJO>xq^zP`P1J2;f{y0(Em>6?B6<c!PH&jly;l44Ap!Whc>jZ|AX0!(J>N<`1cf8SX3ciNEsn2mj^_+Hx14=g~?hjw~L`tRC7meiop^m^JRI25%T1OHsI)P%tcQO#%`M!kS#5SE&{|kGVKQ6VqOf3M)zV!Nt&P>9}`@{Z*@?%@ql>{X41))BIx__gl7KjA>FK~GE5(stu@M$VOFiBj0#Xor0b+BhPguGejjaF*z+=?HS%yF24i5j0ZZ0rI*?4dP0UU^#MFue*F#xj9bf*0X#17C>gF{}JGQT`ui-tg`BddRQ*{ZPnR8E(E|t*5toXiLw$0tO1AB?*MK1>14fwCKM<=0b3(=_p-1+wqzqXfnH(_BqUV)eLFau@?u1cHe7V1Bd(aM5d}UP+DaHY#@~}_ynwz#RjaR@N-6D+W_a8Tg_fOD$Gytn)JSH_BJe&pV%64|A>sp9ZdH|%kYr_jrw3BniYb<9|@pT^7qUflEMNViKEIMPd~st0LQt-ND5xTJhyZPT{8%Z%0QcWUiq+%Bdnim<G*lt1yWb8n9||CXOrzA%o-TQuvr;OUNzoZ%ytFu8>9Kp8+hGA0Ze8O3SK5w-MI|PDtJxbB=8@Hc}S2NA|U-9m>2!>tlRV`?|CU__`Zdmz%=}PSOnN-0d~<a6|yPJ;n=<-_~W7Xma=`v6x8R9*~I<r!>jQ`0%@nCZOm2qA`YtUQcG90<6Ozx38#xFxg)+EtHhWdj#r$|fm~BeJSEK!9*TsBXgDD_?klT4r1=eZ-AizPA5UrP&U<6bfGCdg!`X>aFlli0WU8XokDJUf^_diNeByxdPsGl&n!Q)UhMENx(bpqVIpt7(gu5zpXd=(w0Gg=(yC}%o_f#-~dUHTR#eg3srMl>+lc`YYmFJT>CsI^g)wnV$2stNyfvcs-(%u;ID;~K#sKc<5<BafmI{?c;E`+eZbNoapDt=ug7zm2N21?9uo4N1eJhw2`h^HPBL~F#vTZ3o#o3Z|qnHNHz&dZtSF{93u)-_2KH0$y18C~I2V);5;F2fvo!(e3pd<gE6>;E`k2WSDE(s;aHtr_7TdsOV02b{P_Yvu`2!k)^PrLz|x@CQwi-}!js8lXDYgc0P17O_K8_2calX*6TlU%fwfF#Fuhg*gnu84_C^R{R$xTm{siE@iXXDZW<X23~OiCqND^f{nl_k>=il%XFe77g)?!oVDkxX!$B5^Da;|m!66FlcZ);3<d*HjL1d?lhs<^ERy7?yX`r#o&Nmhq!5q!0H3OY4~N_d(t1S4Zj<>!zA9?C=b!Ac#yXnUg9z!-$}XiDstRv#6n^bhR9hklDYd|^CVBeYi_g|Z*CC9|is_dDFUbpFuo6Yjn)o!43JU@at^AwCx8~vu4hjVC!@S{%r8;L)iUQT6brkrSuuw&72B8Y}DR@k+l*C2KTZqH_NIiBJ&@Ccd9LcGDT&gqF5W)iLPu;2C<4mhMP7BERSgz^wB=(|i+pmeaNE}*PIawOAMxk8=X9cv%2kF|%g!-O8)?(OTq1W6g95!OW1)8<oGXvZ*)$#`HN`yLtRdB1Nz4R)a<hSR@$%hfFG$@*V6XXk8h+fk6v79y&NAuMZc7+aWL0A*zqb|~GAJay5ZiI&0QHzQclNK#(NsFQ#4H)^uvxb_oKul`j0g2uq^d6b&h{9yx3U}$WxmlfcB|+9~WG!B@AN%_1#VGXmq`G4SmXZ@jY#mK$<nwCQSPj*H0rrP~>cd*@0JO^pzB>)pCuu_hI|Y(L=HfYbPzzjStVSMhM%FE^^eh}`DHn8M)(n`dk~+ZSv|gx<u$*ChWsed=?HHdAI3>Lo*84!;Jb9$Kh<Df}kpd<!A8IA^n?3pj^I%3TB4mZw?rrd0E?nwr%wI_i3V^ep&asYGO01<{=3NXd?8a;`n}Yh%FXNb~qYbRb-2N4$aH1DUB8xUic-4-;rjo%s@Qj-Bk`l{Y$_p^@*p2ea1_k1K?iD$w@1&cr;TcMQNCeX1MqZcIo@V)!l&KTh&JM$N#4D7NT;4*c!pvMO!H)@kt_~#g3tOmAr*nP>Eq++f#b;z<5^XuK(#F855)x5&JPXt_4`2r%xEe?3NS?E*#5xTOiW!3tM!Q3lZ&!Azr6n?%FF;%8!i^!Q-zdyss;Q9ozr|%5ytFNvan;(v=Uvg~zQ-x3B<*W*+pDgoA;7&+joo+c7#&d0Ua;o3<8xg2<c#c@0gAvFL<5weJP#0<2ISd@5Y(MYNR?GRGN+z_*?a(3K#%eADky{$MP-WFC4xnY(a0ZVFI`L5Z&?g-7G!WA7A&Iwzzodb&RHhh*F1ZF@CtCA$R`ZDnsbu%v)wcqTgV07OUC-$#sOA?Z9}=It0<13-(?-KBl84YZV}ZTbz1=?dO7EF<B7}>)8fCDgh_WANt9gzmUmX$W2DYe)+n(f$4i^sBEs)jm3Sicg=d3+dS2AYJaIPVFyjMmLnRZUd~+TV;L(!i`ps+J@pzt`5Fok8pFL4wV4t1yR*7%jRPlA~vG}ypz$5pn>fSks*)Yga7|7#FFKV(fH;Dbh2m75O)(v?OLC7PsVTn^FVhL%05}b6*#0(v4gx@oGJNMrZhUJ7nZSw(7v@BvXC9Hh<f2M5JB4V;RxxN)@!salDs<1Cc#gcE?3RaEYGELQ|)N*vA=;@IG3w)!%VXCIXCdmq^(V5?jl4J9}9elQboI;996FD-?D~MGn0q>8sZpo3|oLECSp-BYt?NtXr_mSDU@v>4MndLebaDcj@?~n@wX$$Az`tVUSElzKRP30iuQ)11mjC645oFXpA2b$Q>yaFf;5)~Eco^?;QOrnk0xCx_3u*V|TC@n-xBa@#9#K>83Ow_DILNH<FD#ifv406Chc!a3|6mJ!O1T)&$C><u@1f#SyACp?+UIgcjRJ|6QgBC}Wo9|r37E3ww%D}mT={OfY&*WJ30MN6O?oX}*(r$U~1YQ5Mnsr+t+~2+4c{s|TvUWJjG8rDAa&2XMdZRk~88~}+KG0q9Aq*A<KS52)bCm|VGhKNu&|T9F5N|+{HpsVzCH@9X*jj(23|heEB+@LShScKV{69K707H}s;0Uh5TGPg@feD_8ONg(Rk>Z%AC8#`PKl~<^IEIa1*7}g(;2d-hZ#}ubpd%r1QvOUOo>Z$ggsJZ30~KHXq{y)?a*B3n0Md>?6Wm$0M?YG&C}!D)5#-MJd9id7;t@%FnWuYO*|(!iiR=gtG8!`f5hSL7;6S=3aHJ_6lPRR|7B}sA7gn(rc?CbUconK|Uj(P#7kJPIm#itdT3rU)64LCJC32kT5z)fSxv6!~y32KB;`lB>f!OD|Vusf^<k0S8LwTtjo_PD+X0I1vwLR{5!tD>Yfb`~SuhNKFkpg+Vy(*M%2lI1U@V}4Eqi}P`gI~ebxB<rzk`7z~<TQ?dA5T{Td}KVlS3Q=vF|k~5!RBP3U3TSKoApET3H&%TDL+-UBRJ>P=|BJJjC9L;%N<tAJX(DVea&Arx$>R4pW1{|q#FMRG|H!Z>Hi~M+0RmOl-8BcU?_H7Wy*NX4&OteB5dhuB)DA<mXT-u7LP{++iOJ-UeZAw$D2BQru?nW!s<FKn`KIxy0PZbSZcVfw2mD5HIqE0p^Homqnj%0VKZ+(y>+t)fY^cWQiB;o(5@bh0v#IY*EG-Rl;!hQ4JnklU2({4QOP8<NR=;M>^Z_WG;4xHm!w>zJ=oLfletRUKJ+j6D5DFizARUJ3|H8lYV=u^E?j^d(FUPhK0d<;`8eVOo;PIguLMv$z8}4ZWs93g@{|{mrlUdUpK$2EurQ*F!5=OL=S3!OqiOyfN$B>iP{5z)f5~PUHbfKi^0#}C4C$wMO~u-U(HW;vqNEcu$@O!Hs#1mU)P7yi1Ktk+D4av~v;#>()|Ij!K>D2ccvYTZa3o6(zAzFuFf^nJG$l2_*bmf#i7=_<dbYiLe#23|v9S5~&hqmN6w%0uJK%bfOWgIc4^4>3ldcvCSZxe%AV%7CD=y-GtSFF>!c7!5lG_Qr0{I1D)>xE2JOV<Nyx?!vG+od|NEp$h%({vz-<feB@G$4mUo#Sss<s=L4`Bz*;&&*BK_JHF_xC+eqa-BvP;)?54e1Jl8e_9t5Z(fVv!*d9_$>CDG6f`tXgxlS>K}9L;btQjK^#IZP#J^RN_whjAB4M|^HC{T5|smb?G2c?#TW#P`M)bv-<d_+O0~rtkmM>KQYv*_j@xKlM)-ktDyY%2vwha=)r`)6a=-rQGSsz;6@YS{J~DKuqLJ~_F08Kg)lAZNoHsw9n5u}{2GM^AXa~v^uSel7pp_kQC>HES6y^E_x84?WFzfkHD74~)2adq=O$3AIJ*K`?<GX-y#CO0j+-)1W)&EA`U`u5iO>Zu2wr-3`MytKc2)_5g!6^W~nBq4%yl#f_)A1ZIZf){xBs#{^S6Z~wiQ#7t=}S``Wum={(}=-2L9_cu7P#I}5Sk$gpL-c2Ovs3c4I<dVB2j50lZcv)P|82BhfR#LT?;n?AzW;j2N&FT!lnnN#w&|NI!)+ulkiNRSm|rAX)VVIh&OVc_B3tLxy|!IW!di>RYqhm>k~2u@3WiR{nFpcSlR2Et38clgf`4G0q+2M*jElN;az@0QXY4KWI>cjApnf<cIN14qzui{^lx$z(UWg<C3%`uX~^?4Ug&(&e3^RGc2zcN{xG{0AV@$IFv1U?z|pQ(3=oc4%FK;e*^ha=%M8@Pt<(I*K26~}dFEuX`V<h&hqF3j|GKmMFAqVF*nZT1f=c7jN)&)ThHiEDR?f|118X8qWMs5vd<v6#NluH=_5aAl9BO9Y*b-u8ilO^VDtwPEm*TshF*KL#1aVc0M-m0HKFe{9XZ_hp1no74PQl}S%LmX4IyroALb~nDf&{!-Ak!J?+v)b|3y?buj}bsQcVZV%xo^(-kb-E8$E<ip8p1-LT`-5w!~%E+6gB;b=k7){v=cvdYK6@fS{p&;UIo9zwodRnp_72;EZ~?)Jv$E_5qnw`w5u#kX+6$$l45Np&z>^vA}~D|+F*wS;BqfisggKk*iUYd=-khNQGKVCKuVx+^5aMvlB#-Rf?Om!o_bFo^$4L@uKTT8d_rl{+n4cI5eTu)U*Ve0sGRh{OMhzl>K~1*+!QID(Fu*ONp-g{JPxJ7wll%Oq}b>*>5db8fVAN^fe8f5w*Dt?llzAgWvYml@tA{Z^pM&bnn+wy{V3*=)scSjxG@pIOS#O&sGyOSmUruxd+<Ux%gr}oMBoDcPx#oOe5+GRf=z>kL-g$N0Nke9YJ2;)jZB?{E-T%_wcch33q(Xi0}U^OaOr;KQomm}0TQRQM0ah8#rK$(+kNHD{0F*9NJY<<kFs(lb`mxbsOnhlDk<wQ!nIh!ERC^{j64l}fcF!dUI7Uf*0I)w{?&fUU3hawf^&m?XUH{3a;I9u31`yfqS-p)I#D^BPWIC<AjAlv)h+GZgr>k^(o06Spf_#bAE%UBw<JXmF<XQ}57Ocr#`N;E8r{-)3t2FVN}r3v4aiu0#Dbf1h)#0G$@IHi@r^6L2|YnJ$}>8>55wst$fJ%6A{mUn_!8u_j#djAg+rhjRFrbyIgB%*I9*D<dW!6^y$*qBlJ#H~#EPE2Cu!~jQB$EZ#c_^htgXm{;F^_e#^b1v?K_8YIy1G^&~0t0Eh%vh_R1&(`?y=G0<HxaNhE&gJtvu}V{c|B;6Q8c=s)TA;X9E;nlwMLgClr@(-Lgs148a%j8tb@$qU{5*P^4clTRze?-0NV39m(!oe7xFFu1i<%CjJysS|}O2!2kIZ%>lLkwGVYqtAhyMwM>3A-ZDz7wEJ(Ew6?s=k6JZ8Rs7Z<sd8XF0HHgIgN~(erta1?U%~~>phpJ-6%_ExN}WdI1oyvIDs-Y3#40OS#Ko#WmHlXy%6M%f1bsU>;TZs7zIW;?1HC754V<>#BFKvIghbiEq!S6^xrCr*=A^qzIWXi0{9t3zpUMdFeqJoSUJX{!t7ht@zaXvbe%YGZ%^^3DB{eZiiMn*IbEhvPVCTc>BvP_Z0T}Y7K&IA1XypyYf5EqGw_!-CxKcr2q#xFt{e}mrM-l@Z_6=7EO9ixzC)*)bM$r-ZN2k%ofEEg9q8<lfV$psurUcWgrQpl?T{r}kG@n^plK(!Q6&<3(2ZDF;NprM#)zPG!LDK}D9pkRO=QNp5DH&89uB4;zVnj*zD#63-0hF8Uok9smY@$bOa!k_pD^_wKrJ9FXL*srVBa<DR3X<X3Rhv17&PU<g2HAHxQFu6JjZQ}sN2b2J)_U>c`$0%Y8y?c(3zKU)c)ZYpUV8bo}g1Y>Qz7qP6gb+o{#86AZ0I0TuJ8&<mfLlEhqf!-!2JY6(bf2&W*miTV93xIMG7>Acl9+Ghu8D7ka~Wklx)o1u59>j1*OaIN;Dyn{3eE0}FtkkO3IZDAYZ~t&b}-^SK^330L%&5Z;<@F3<ROGB)vHF$Z;c9Wz~k{=5P$7NzJTM-TWQ9mF3n@1}`{jcNOcOih(C7hSRVLn?@bF2*5Dous+FNKhd`xPts+q%R0(5<@*k2;{cTbvEN^BA<$Y>Nb-tqR0Zkm-<C?_H28^XBAzu!WFQtt<M&_aZ`i``;~Kp5+)JkVMw1rIB7`G1ZvOq-eV>Cd-g=-6u1Qih~UIkhhvz$?Qm}uLXjZ`d&bIXLkK0OjytM5x4WfW^5BI=cxMk9w79l9?Xyu}TrJ;`=6`s?gYR49QWm6ni%WGXv_0cfEyi@qS#@AA_K}by9bky<BXHtRJLh;E!FzF(H<W0~!s-d9UagDp(t~zFe`EhE5^0U7^acqH6P$D02?#sNZC_YP=I+xZS7@uo1o!E0wn$K@)8C02IP98OoRV-FzZUc0CfHou;?gb||E$ST+2c0OX*>jGSenS0rHQL+N7oS9mvH_j$x+@20Kt+KI`CNgfP57dN+29tY9KE-kFd<*n$W}>MwA~MZ9;gC`(80x8vEiS?uUl}MNHIdM(q<(ZJfxNpmift%(Xvf@uUi1QzSiuONyx<f&8YA<zK1skePL3Y{~7an&V<;zZ1{Q66k6B(r6ymxl&rdyQJbEWt~g_Z}i}0jGpNl3_eZmux9ccB)NdDq3;H^vN($&xTiyVzl8bjdF7|ND99aay+*+!wNSu&0pPT_Gs!1L577k#G0s$JMqq!4DU69Y1#;_kLVIhUcd1J_w?aY5*2X^yqePpQz_;hr%Z+z0fU)KZ!KVoBbc<vg8}A`7wMy5f){3r{5wz2-$#^Xphp*Cp(kwZgfM8hTr5n#0WDEMjHqXKIu<j@ac#d-`^4^vSlU}Cz1$A?m<4;_!+>v)yF0vT_F|88QQ`k9DZ5tZXhQquAn}nY%E!zT=5D}k6tXy;xt$C)Kh~esC#U1zUF)7Myh?gRyLq#G5XE0Nh=o$Kh0zxV!o2u9c*qsljXcT77HwKuEHH)lgiYsz8d6J5J*&CB0V-UZc$zorIv6{K<<-BxpJ)@8^cDoh&A)0_^4$T<Zw(O~hBO8-!a(x(^_o{Gjq<&N$M^WD)|6_r5x|%%S4_Uib@uTrx^$V+YmFP75%jL#I3P(E5{MZMep1P-m^vmxyJwVy$<_$*jkmd$n1?KIHeS;DVW6e)Fa|20|Fme{7FE~j)nv1)a5S?n4?4VQ>24rsGbJccm0It~Z&_+u;(zI;;5wyDS#o?#S%zg$o5Q0Ff4=IX$gaQ#S=qby7%mateDw~`%Gmi?2pIs$RCP0+ijm|m5(Q0(s66&%~6#Bx`ZK@sN0S3uE@B>a?jKT5H!9r0kVjwDTY3GMHd;Jn~X~mR_2_R-5?f}I|&_qkcYvIV#c^~U$f*gR0!kJ@~iITL8ssUaJcNKyjYwB{6J={i9+KvZC01*jEL?kZ7cIJN91(yIJfeHc$$epEC*g2BhoJMB+oEsZw71cG}SAfSG#@%7ows^=-4Xm?s53YWSB@YSY_BJ9weR<xi58tmLuTr^H#Tbb1P#pc~R^n-`So~#awC>ZIR9!y=yyZ^wg3b(c|M_ii`+7|wg1Hrh^h?YqGIn4$<eumLXUJYZvm?8jS1J{TYj=A?0wx{E8GZ0&cXeAYgo2c&LT%Spb9|QXE*=o@*LuKsu+=xm(;U@?p-JEz5HDNGE>pCYC8XH8Y_-OI-{j&Qg8?1aFw|qjaDXZDp+-j|XJo=UyJlX@nTd>>@n}UNImmWN1ijAO=C+N2weI?xhn%*&O}{G0Uu1K{IIE<LB*Dn)Ge^BxO;1^~a<QWM5U8x4X_Vqh;c2gvk!GjhdzD{tc|V>Cy7ZytKKIuV<+pa-A@*qSSYo{~0Lqr$_}mjB%AeZna(A226DpQM$AO|urOL~5(PF2ngAo>D+Y4UKV|wL@8B=k2_Lc__O3J}_M_ydk7^)RZhFQPyLjjV;wH|I;qYE3Ri_|M1xwamk=KCvgu^89;=kZwX2}cG`<Nyrh^wU@Xo~<m!eM1o6cQP{Zqn&(DWyRL5e#t^*C5ZLCUB3%vb_!fq%mlYz?)rAhq*Mvx{%UF%-gO!ZoCdnX^gj?z_VvNFGymlWmO-mw#X=cwj=z{|x0r*zj-~)u4#z`U{2m~N-xyiuizeT<{&}-#yPpZ+Vnw=ZK@i!TFpv0pA~jn>uQSetWQMvB4OGLk#NVl*J=&`I+o7)V1=g*fQmGsdLz`NaoOhMk&f8IKCj3rU9iSB6;yX1N-_d<39H$7!iiB^4LGhg~b1LEoB0pocKYUPQsx=i|JL!3Tr^+*EZl-%h>qy6uZ6VPck=8Q&muvFXQWjqYc?bNM=RD-SQh#r9sdUXdU)t<V5<kOZ=V<uH_)Q(O164#p4wyI`n(4&tj-DTD0h-o42J^!0fz~WjEBmN%kB0tFUlth|OhD}(dZ%9<G8zt`gcKgJFFNn^?%``S0q?*#Qjzb~azgQCMLpKTyDQ;VTUGOz)D=37{W+L}IWTSn5qCJl<MM>OyI&PR`;M+~;{tlx+S3wL?V#n)55wEF!sK`(iFbKO?O48Cx=Gx^s~Wbxp?)>Avfj|oZg!Z7ElKkcZYMQgfE}!_j$$D-n`tzUnOiGwgr&H(v?ao#PPh{Wpg`aQI!iIVY7iuOv`35=NkS<pN``6#0#VMt8MtHH6rk5*!wEwz66Q$^*>`;3YNd43SmgWrDUql2?=g*O%(1&cb7ED%{ZC~sRrST&O`-i&bpYA?axGUZ<M~mwv%~Z22l7YPT8%t`f9vMgObX5~QadxJ_l87>V}eTeo$dRJ+^;$V6pNF2*NN%k=_Hrib!&S^s4V1iwJ|YdNvY-`cv?D|6!^QTg&_)MI<5b}vr+7kix;|(g+X%TU)yNXUo4j_ojwIgu(@he$5X#jn844sZjnN_FtiEF)!dH-jY_m4m*+vFNW}iY4oy}mHSTf1#L~jw;{x0-vGF%#)eLviM25Jj5;okykyO}&ByWkp@?CEN!W|n}+G0?pi^VGvU|38I?<6s}_>FuwP(F3q`0rL}XsMo0J)?<o_%5~-Xt{-S35^*0u4525QiCmRQD$*>d~Q1%aw}C_q}NyxU{68p7<I|sZM2<BGTJjj)Hs)Oggo;`*cT?b9?xH#9j^z-@uUTEyBH6%suQF|9_dg3Z^K{faNZ-7?=bv^Wp2R90?_LyjEo0E1L{zwCtuD9<&_T$3fTyoEHgI)(-PJ<ncC#82b`tL>jY=e5D_k5)g-cVc8v172v{{sLV>gW;F)Y*Wa_#hgOahQ7v4v}_r~WZUN0mFNy@`HL@E{`kjm=$DWBAilcM}*0mUg!9;Y4h_m>IJsVQ3IhHGcI2vfG?bv%+CLdNqe1O)Dj`wbI%%u6By0bkVKI2IXEW5ZQ+c^YiJI#~~yK3wx4O$e!qP)UpkS!}^A;2n#ix;O;`vUNQSAYF$Pa(2Ca+v{U%)iB)6#in`^1m6~VjAX@V+f|E!`l6B0LXRNzy?!p^e+|-yc@j;j3#LJK_!QQH=3j@qJVl0zg4i;e8JjaJH?OjMJz!11VHsf3GmDY|jt2biCL9sZh$sQqtQ-xNf)0yH*4e9xA~t`y>cw`CGQ6mPB9*tj6&tc)oNmMUXF3Z_=e>mrT<5L34Qf_Mne}lJQ~)QO#qH_%vWr|H41?08Uf=dKO~Ss;sB_U0zr+S9ey2QNv=S#47pYOxAww!xxUn!eIF!rI_pg@Z|L@SzQj+TBV<`jNI}{Bp0_HLR3Tb2raD7sufwBIaNN~cS34Ej!5T&iW$=08}zp^<Nq1P&QRfk#?0(M7o*2;&@Ck|udZQ8hr51_+UwOOk@Mn7OAyl42G%1g0DLxe-biffq3SyC0OE{`2NL@hXsV-V<=yX>NP2eWEb`=mDfqahBPH%5lwz=$pe2>ls2wS*lK8OqfSi)j~`TDkIBHG=0_kZY~?F-&BQJiLs2KwBM*6-5c{^)%Oq6{l9#&0qcD;;dFBkO58f2|XmK1JPtm-9oJ82I!Np%g5N_X<HbB6?N8(&63w+2#fPX&2${dHWgHGOAz2HMPFtHF4;qPccpfa!ArwAE;Yt^30!L<P!Gw>Fmj91;<+6QUD%-xEHHx+=2cu4ee?@olu|zIlA9ydYTEbXO-|4PG(lN0{MWsGIR#hrkift;X0(=ubf+6qrCjKdM;UX#1wT+I=I!XZln*lRw8plu`528d+Tfl@#{uc5$qTIx-TIXkK$R5wl#EiP-vD1ZEFRTx_;z;<pabf|6y?ui(;!ZZ6+k-~ieilZ4t7awLBIa@E*{8oN6GI5)(1(MQ<vJeNu5^41B5FhCAh|9Oy^>!#Jf_dDrW5K0Pu|o0xE@x(IQq&c0y+HWifzi_vu2jgPP<`LTrG=`O$9Z0VM;o?_CC)ca07^bqL4n40Tn}niKq1|1_F30O}QQYI^8BOpVmK1ym6eKvEc^-rPckC(JCKK`T5%TY2P7$9Z%j<?A_p(Rj2IcwgZoqn;L>oZwoLYO@4*`L+uY#ccY<u!2D8OOSh5{fjAu%1woM2mr4dA255ocVqp3N5b;D7$EAPAQ^J-b3#oz;E}TOS01Le%?)r}_V9WIPslpDVfiZ+JyD1)DkA4O!MZm2dr|Z|W`Dpn3u3hrQ6GW`6qKbsl?;<n4nzY6yzpNpsN`81YCM><rJF&cQGkQcxuz1=&~4Y@GDA%KwQK870ONp`um42BKjib{F@%@b$pJR@RCzqQ?Yb@Yp6^w5u&v|`*iuXD(#pxu+0m3Oq``pe>R<squMhl_(hTtR3`AmJ*$5D=8Gv;Vr_FnCqIK}S??^7<MH4^8(Xb5Dnmc;8=gmFmfjg`9FP4cs9Mq>`I7eoWy37TJ_I^sgs0jTntY}P;wUYrsDvXvkVtM)snLqV2QG=ISNUp=7aU4jBaE@Ul6RTu9*NGCPYTq_O!}T~;|2TCMVg5|!8L?4>G<MK{Aoj-G&z@^m@|jPlMUt;_z|9X&rYyD4R!}n?hjQ0x(fhtZJ*h(#=owlaA^KVD=$})TdNEl-ZtEHom<DE;4z3*Z+{m*Mw$3VN6bvFj;yrl3;GXwT=Mw`LE0TxjL>_*Ntm0<@^<BhKjv;c}sC?>M%Bm&=0ATk|zK0akq^E3++PSl9=4UlkquKT}LQhy(YmL$%$5y`-lJeO7p3?MAgk--N3n$n{+YS4c!Jl#|uWYdAe_A$PES{SFj>h$X-8G;17)~cj_mO|ikeNy;RD&bLl%x{uTt1`nt(^uYV9MhA6FYm<u}=8Ndp((R)H9Yp=><98$Vzdp*qqPYq7W3h2PSBqJ1ujn9`eV<91d%6=k+5Mp1yk?6{6WY3vcK=4l?8l{%}|)wtDQJ$0>(&Cb!^WqDio#_V2B@X(Ki_zqe4bol7Iv#doRC%Q5vyqqUsfiEOca%|YV1B(Xs&uvX*oYnLQj77N?dgMsD=Nf9CiRku}+%iI!rzx?qVeA)0M)CQC*GFIZbL^N{5MhaRlk`J<e;OC&uOBJ$iS~r$uJbf=h-a%#<xH5HhRDxwEX~WSF8wnNiSgqMiDVcWMUC5fEr-K(Azg!43rbkK0Op7&E<ErE*w0;ERyNg(VAzh9D-usf}w6CM3v7x<iAI%P{Z8sRb<w4)cFe}$YHe<p#2us>kCd6dwb6AR(8{V1M$QE^MwjF9+0mZsVwBkWs*7_fXbb5C{r(dlS8hIw*bWa0E(+6QKXDvEof)a>mP#Ic7?smVaWjrTIawNN@gfnTzfs$MRKqnM{PzgM-0$QOAA5GAZh}r;Oncxa9xWbP-KnvtxdQ+_b0GnxAvoOXK>ph^q+M{2cM*CX4j-*z>?pzECIrlKsSIp)jODlVGrMFCk1UyK}fG-{jFP<Rr0n-7|0UhlDOLF`YL`kJut(CtHxvHrDQj6{NWUkZu+AHUYhoie6H3-1}^RKEhx$1JtZ~yLM|Moi!)BI!C|7oo*Kd)Y)&=tzEVi+A7JzW47v3#V;Ck9AC1QW{U;Sgo>$nLVK{_(6cG^!qW+p>ibwn~Kp{r|4(em=C6OOcG`N=3oJ&5k<M<ej%4q!g8!uyuBGd+U>vjw$wJ{dX^Ri~HYpB>O9Ketj$2SKy_Va@5lAK)`zB{WAja-0{p%c#6HFCoX-{a+0Qiu_ck%1CDiScj&66ago3V28Soc`LMxx0oeb^!N7zJ9Une?q`0->FT$`whZwSqMcsuKD14<9!e+{*7-BicTUnt6>_T<uXH!Nw2t;NvGB6~*0JE5YI#9xO(OC==64VU~6`Z)Z7+eJzNQ{gYDjINggbPrZV1bGcDA;6lCo=G0h8w{KGQbUvc#l{(G|I0QEC1F0)Un_>CDkn5rxS-3N|Q*I4uLk*h7rmOLA6j&N^IRCa#~1ASXQSMiOOQ4YL)6uBdg8dvU!VS!$*lbh_BjbS_y6&htY@h4fSF=?brDe<B8|=R*ReRzJIo#Lu9Zr#%9C8v3b*x0l~r9fN&|RMx~pYaXn_V<&<p0)7m^T-Rpw;<!rHhdUiY_rvh|R=WJj68Lz?9&RVN|`%P_>cl(rQQaRzHj2dSeyP-7GaT-ojzcsIZ=KliD?+Phq0fI`!^rPzR1%8gpBDCI3CIiD_`W>Df#olpZa6a2LwbtmMtkY~4`~A0H``OzsEyqh~MCD7rSISdr^6$IHg>pGE!ZTVp`e-+97QRZWG3>USFPW#za(*h!*bJWX8)v4|2?LP;fg%a1v2#j?N12o;lF>x_x=9iu8icpIQ)>!QB^L029$AS7t)eKGz}!V%YcXFj7wkef?C{UWCH-8}$_P8^v&8n}&3Bka<Ru{8NvX8JSlKn*R+w|6;-w^KGS@t#m~7cUF3B(r7U!HoOWfmfWAD$p=~nfOvd5TWmAIE&?I71rC}p>$Z;^ECpg!J<HXWnrt)#eQ#;B;|JIi~(hyd|K4Q}H4aoYE{wnGOT2YFv-DsJ4sK7SE}szOb?3KP5+Cq|!oC=|N(z3wWrZgxB+cLd4T=0!(<qp=Ve$w?aSS^hu|q!;SykVwzp1uZ(ubR5R5nff#uyvb;f1)yFEsz;>}h(pPPK({n5chBzma(53|gu6yAfOWk~K9knl@Y+MfUq+3(1gT>XtdIfAQW;x$0)2J<5W;+cxm|`{&M@$!JJWK>DY+yhuWN8ZPk9l|5YWq;S*SoE?M0Nj{LKrhy=A+1UVCpDbD0yLP{}gMWp-}bw{O8UY9MKCmQVO4g{(H=S<oW8Z0MP{RDO6N<rzW}Z@x%6EqTi-uVONZ1QjYBrtA)oW-Il74$CU|6V%s3Gsbe}wrP<_PU3JfIy$Zt2@j}|W9@ElRwZiW**%X~(pt;S7|^ty+O>4$0Lm^1Xv4?Iv)8CrN<I!r-A`1%9Oj^N>K0qBV*cK}4Eda;9e(SwdNe?iLa8*|H8KeE*cBejc{&8df(MJSBZ3FS^FDr5c~X}r)gRA)|8sw@luH$KSm7Zn`h}pd#zL^D|Jlh;ndF_3GUXH?n6Pys78<TAzkL0BcOxU0!-oC>s>}28LP+hHq;7G{x30T%$IU`9oksu6vXeLBb%v=>!KAP>UPP!!_qJBa{nMA%QYo*;W8YpK?L?mz)wj??t+mSfqD$-b+ZR7P={hZjGW)rCt$*p``Zr|BIp>rNTEK&gz?q9R7RNfdXni)vL2qsAG}tHe5uYISNvYeMp`7N%`!BcZqt0%dHQnl1bMbgOo^B=lZe%gEP6PAfbRpSJo9SYL^2B6IW$3xQO)xTZ@4WTWk5!7CM7ml;wkkq`vL(w3#_dMmP$)w2)oLXI;iL#o5YYl6m!gd0oq{3~?k2c#5x&83j&=e$T8SuL@ql>1l~%*qpYoz=FgEY;VdH?zhGY2V!^S3r0UoM{b55uJ2?|P$`Gk86g%^=?vU4Bl%p3{a$jO{|y_z|n{>^0S%)DjO2yMiO5gQoRx(cvj_83VopWoxB>LV9(N|tjZUbi>XIFN-z%15p_+qq8WcK?8UMj)R*JqO8o1YW6Wn%1!lbZ=PG=m&-b(mE|!c2IWM5CrnJaE1AqTOdEN>O~~y=_I;W>xdqZ$|V0zjHBjzt>oHhjNKguMwHenWhlx=xOtK@pFVvdChG;^V{0L`|JZWQ!Fw+Y>*$@gt5v?W&t+Vr01H7cqON||q{1){mLTi&cJS(ZACsUDbs_KJy2tcCq0qYth@;%+{>M;=hJ-i_1I;_1&N;CPQa_=t#%n)*{vTvUEKe7WeY*a1g<Kph_bjefPfm-yHUmuOn!rvqf!AfCA%%uehA|Y%SL?CU&?VHjmQ=EKIacRey9>yJL~7OPPcbj2SeA41*-9}W*rkjqWlW=Jo)@e%`HCe46bYj+02~^R2*lBFEEbH0d7Q`x77^<F!DbN&s|G_it~i`RRT7r7WlofHvRRrlVvXsEI&~`Y!&s{GB9w)^M;{d-(En8-Kex@mayB@49h=^-0?aOcJ>e=tJss^g*M)52l-LPr@XUeH*!_Z?L>4`$W6hJ>kgOQgYT>Ot9M_kx1B@=+)T%9gKwxC$(tdds;qiK<*^;%u+#hgzl><5FAnX%coWK&EF?5f*mqFhq`xzhtWR*oOEAU7P(j#b_Wlyj<Do|HssT?Go)7*6nI+hfpU_1GIvq71F$><2ahc<&ON;Yu*-<1|nNMiN7v+Olzun5x18{aLV%S7ZJcFJ<W8%odnzI#^p^SKA%|B+1k<icdlb*aIz+FYg$K;UvG!MI<MOhfP>eatHG=G0YQmGhP<#8HVdW+}#~g#gaJ!lnp-==lMxB+c@GLEu6G19LgyF%>JrKIZ-Dwi;Tc0YnpE$>+Y%fr*FW=C}VxMwi2$HQQnTHP%pS*?mS%2ZuL_ewiZ(N+re!L$zdhm`qgh#@7hj2D_Wd1$aX<2-&Yyc?5uV`x}-Zjhe|r37K=I8e!ZwrLRn7vt+a&${&!pGLEsO!h`yAUgc#|=&7m8tZ9Aa!`iw`E<(~cfPlfs86`Q*Sbli7aw5TtEYE6|CpuGTGthN`R|7dpV!=aNAk<p}+;1o7BiflVv^YH+owq_6gjs5Vg6K}HrHzA`V+L82*cQDhwlqog6ad0(U9hmSgKHkFE*S?-wQ(@}3Cyce5TY9KtK1{3r=RGBJc!gy!|Pzn%NKFi#vO*{tL)|KI&!AJIFpJx5LLu%j(*ZFnLF3}3DLZ#<61D$8hnK@B&(ZGXyVZ94@A&eI60JnXsG!Fv9x0Syg>Y#UqZYT-m^~}pd7F#RSPwAu<pS11T~TAeLnPbwr?rRrmOwJ+EIlL*<YkE{nR$wAX>c3eP7$ml#CfU6*T^ws1)@hc4>@>XqSB5>PC8tgU_2yN;2l&QS~oDr8|z|;5vJem)IW}!>x9SR<Yp5FgUT+yBF{KWqE^D-9Q=I1O>N+YEfpj&Zw$*ht-?{2}V{s9s=vS!N2iBy;Hz|&F_LWz$Aq^mOBu>?bc}%BUwzOdbAS-woJsloqw|;g8!%C5stt_zz=#-)M8QvNqJjnE%BItKR7B4f(5+ad{9N_ODZDhI>ywZEOQe9Ab}pa<L-bfyQh#KCKbdJ?t40c;>kXgVtfQ*sYl_yBn63<BA0C)Y6yai^YS`(Kzt5d{rmutIt{|}2h$c90NcrtLHC<Rm=d3$;+@D#=n#)!bI1a;Ihzz=y^on4G4cncFyv?HV1+xp-mZy+kc+`26*X-DPjdG|NVQB0A*<@sZaitcQj;oK=*>94n&T5W5n%N}$K>(wttHmZ;;I$tpKFZujMXHwnL$rTKYxvCtr%uSh3>l9q5?cv{%(17->ys>Xfd}g^2(DtVv>%_19}7}IV%g_1igPi(#J%{h>~~d1MF0sCr-~1wMhJ0O<2VZB44ric$--F**d+k#>}WjWJfWzMjYKnx#Cj#8?s>m1uosc)|K6~Bl?~W@HQL1$*gxz+GGk+94s5Ic)F9a@`Ox@9Gf|IAHmb7dILXYyxU;tgJ9s_DG0}kRvR${!N+sm?gCh+Cm?|r<T8O?Af>`#vFuqC+2h&Ov)rN@VNozuCp{)LNuT%r$QdIrq3rJizmEb7#(RLhKPj`!=-d99ut;@{NvEjwsa!F;L|Z;NfH!n{z35EgL}@iKK|_Mqe$MEwac88KJ(md|45c@9$Hqsr(hGoBhf_4>*j=fr^-eL>hCa_4v*-R;2vNqkUbMQY9DOy2cjXC@AWg(&ISDibx2*r+|NYSWeGFf>RYa2;R2y)(Kh*X!z=`$yMPo6ja#Iy}PI2BqtdY5=)?w_Xn}w;zaJe6ry_M)ty|$Lyknhej{^uZ?C~91^YhM#~)y((K^5vqQyG-f1q&$gw+L}A+%tIOl5ewg^@vIWq5;_HqcJr}#AGGsGJR;z_Eg_Svn`jX0Fg@|8WlUFLlr13xbamjrjG1kQWGoK$zlZa%4c@msOvo(d9*9@#0okszu^0F)$H=M9g-}Pj3c!{d!79d1L9E4rY^a>mfqxXUo`yq?bFfig&0P6xwzl&Bn}z+LyPZ@N=-nX^`7W=F!pd2@3Pic(uy`P#nnd`w<YCP<i2LbI11gnatl&$NOK@|SeZ`c7gAhy-nC6B;`(<E7L)nmSMUfn(<W9VbVI3d;zTp{CYv69bvT1<2S_)XuS&-nxDVbNn^bM#hut4$4t70jM+4679Zf!v>rIPOt6e3o9A#T+UGs1~v@WR!ciFw1Vs-R>gb`^L#KlsCu3*J3n^@=upz74orDLdhsLFX5K3=ty^g>7AECvZn!tkzv0-ag^=8DhOhmYV2AwfY?vr4|s3g@0kTiTb(Dq4NpWJhkfJzG_3$8X@#ci+d1Q!Rk*;>%DCqZo)=u*OxG=_ykBkYnMk<0Dl&CJscj3cTZ8mOjc}XW#K6~h%hLJ!i;}2@&l|aOs{{B>h{5lr2c{710N-U3@Lex<)PhB<IUoMZAnn0I-dhy*DJ9<ctgpD)t7N|TeZZ2ObWl{d?=ioR^Cmq`0VrS?g++190LL{Cc<7LdR?p#6k449XSh@-QLJe5ETs<A<Lo@r18bQnE#iZgw+<f7Bk)+t5%(Bum-Vt}-vze@o)v2DSHmZoo3RT<Jub%YUcK(eQhpd#I*^2{M(GH!!?4hl1$DgOiEJ-9t4J3TYtdXEa2)OgFIQe<!-Kt&4Af?K5MkwqMuIo-P0fn1sB0O)7K%{Dmcc8K!ndTf-!|4%)15&C|IP=e&*-1;&~i@G_QZOg$j?n7B+A@UyMh1DtI`y!W5x-{TKDH3kloPi70fbNE~pJ%q19^Ar&QoC*Wb`1o&yja3Xv_HIkd%#Mq?8rdmLaNCImx4a1Yq!y63JKRsM`%Q<g{L@S+JwE0II0{9Hl^3TT!wo#nW!(><dpBW|Y14M_RlRVFbCE>EL>?yGWVSK4}ijGMcu*yxCbo&ST>C5%@AXZKZAV@qSmprS7BAeMqT;OEX^20vX03P0m1AfCs-LWV=d*!*xslLA*fL%~PB|9hC2!Abo;i1=hX_yd>FMhZ#vIdD5@{NY^PkR1$JRT=#bqTWL0jWy=rphwiD;?qrk6RKT}yqy0;mu^3&0QJM<kv54f@AT1nJ|#cugwe7itGau(oGQ_UB}9Rr*tiNwG<TRWiET4Q@}1d)V^%micN`rq>$EDW>llRB<+1z^TsZ}TDAh&=vttj)Lz5Kt0v~~zSkw3dB@h8nyN<31Kifu<j>$zbKH-QWdwxPz?HXUTlWLJcsZ=x4OW>R!7Vsc@54V0kOHffLwzJ(?adas+TX1wq5L9>g+7E6zBy?1!<rk>9T3DsK`GSq{LZ5z$P0r=YlaX2o74>S*iI{Wilzam_&Xp)=6xD_0H{~OIfCTSZzOjR6R|Hs0f%R4}r#pnF<HZL$j195knWd%iqx{!Yw|S|1U*d^{nQt!KJ<^H4lY!rpsd=(Q9$`!1yihZe@@)t)8e=7MKn9v-)Lrf(z2@Rv#)+`{Mt!k=!N1Wj*@5m{BG&DH-I&n8P(1je*;M_5W9MW}(zA2#Pcc#Y(J*zlAV2nbN%1hPDyIk;$qBQA0Z$PVzkZq|#NIa0d^zys3>jloLUxPFO4)FLa;1=D@@3zKWMq3lmAjb~6b+x)mWt$Pvs{Q0SlGC#dRFP)>ByHl`UrJweG9IUoRVNeOVvFozU85hV^b^D3FN-|uIj^%hf3&{lma<Zo9udv4E32q`N1Yoc!Q2mP(mBIrnZE<G%6B@QzU>WW>!Au{D+`!tcjQyeY7<0EsM#bZ?_;8l@!%;N4w@0Ui4LvxG4Ll*;8TLj(X^9XjUXg1AfEbuu8!l97fO0^&NZA$`zW+`&LnX_!P$`h*T2eg;e0~T?%}FU7-A`hL=-cyr9vSUod?E3_+<xEz9f{?XO`4Kh-4o&-UKoG&?83zZcrajxAIP$4T&CT!iiG226tM5xo0|{wVT=5#ljZQb_g{7YGAxFKF|aF>Fjyh@T55N&lMX+Cj(6=oc-ikH~&9$8JMlXL<)UvESEFhihX-l@;cJU{h`KqS}TpbxX;4p=DdVY)TrmvDAmC2aIZbVXtVqx~vN9m__=v!m4t5NlEa*uwfQV`1dXf%QhlA5M69U$L?t^oiH&gRC8ioQMF)<3M#aYPmE%OoWJGB(vbX+Nhko?IRmOkgEHeXG;^zYpYV+(ozutIq5n48*Zzy4OGR`O?h50BIlEB3+!3-+*@1|?o8dF0@5JsqI_5nch5SuoI17r9g!r)9^@k#K7$fi@@A3-5yB}irTa)B`3j&LqPkJ1+7KubnTl$}+gB8`uN9zlzf-D8SAgMtJ85V{7*Wm{Kty&xJ1{;m_D~m3z3>^i4aV1nt9$Y}hZv~3k|6bsK5j5=8>i}N?NRl<$CYUZo-Y8%|_cysGWfUr>0{EA<s6R^Z7q&(0^ozVeF5JA+a!2t$-tmWax~GrjfED5i94%54XJ2=>pot_G?9ri3Mmr62G~Au<UZwxi6nJyl`Ntb#899Q93$sFfhq?!N&l|<`mb;FrSXSKx$Qs|Y(1n4ysut8&iF#&||Kr{tzC`n;CAN94&WUC&*hHZG(Z>Djvld+VmLxn|0ui2tsCDqD4$O(qutz3D0;t0RxteaM3C9%%$0IF3ipN7LkMN@<%z_g9-TsZ;^4U!kp8jB8@BNY#_@JRVt7$U@O_i%S&SO4|dy5niH6ro@ojTa@-{ki;+p9)Dlard{(%@==FXQENUlqF>G+Ye&fYX-h@T78z9gesE+Mk!>Gl_nqoLb9I4k_1h=}(YpVedI4JnGu}ss|2EmL1jUyn&lWH>JAETxr>m`t)zL^3q%0xY)VK+lbmQ5FgX8FF?Zd)TJye@IjG$-o#>3;tUxkky4opNEs*+c~hjjqxWXG+(Sl)B~F_FYF(cCAkOcp*>c$AdiFQ{;+;Ag%O43eewK?_UbeRe*JHaeyVzkT^7IV-6T&&@w4Wnd=yA{6!qLveW&l3mQh3ch*0o}Jq)(Kao=|C(XFNLb<1)D!s`xX=Pm#)bNxF>o4qlEOeFdj%`TAk}ktA=vvIMnaZ1p<|nNLK9s}p$w(@2D>`iFD0=RUFce|Kc_L2YNvkLGavnueh2AVuHw8)T12W|YV*kftKXXx&U7@IsN!PvGZ6BXPNae(|?i4->MWKx;lkPU?Zu8j(c7t$&lPZvk>rfrj(bNZRocKW5X}-9d#c`ob2!N<_bqV;50!P0rg#Fp!v})xArpO?-e#$M}m4vyzsYS)v^!uf*}tMmin`x*i6i*IApa+c>9JlVC2K^@<#JgIrM*bDtRL$=SYC%#~)3+5HF+Px+i8@S&8%Wmr?~A1W<fRnqpaEH}Y{`Tln``It95o9x<|A0z_YrFDyr2Agm8JD6=A*x(0^mM1*-N@3oB?tTB@bUC|+azQ2Sgv`Eu{gD)w;bD-IrL}0r+-MPqsC`C2Gc2gIpV>U1WU`JSNcZ7*hv(!<eL!1ZNvmrG+CVBnLcgt>xM0{#A-x_g>+e|2!LHi#13x!|gz|p$gS-7|^E;M5Lb~B3K0--+tDx80DK>nCVEbg@%UfT;n>WS{e1{#1m`Nl+Zx!l6*r?z|wB_*hfn53p0$DE+F(_O(q1*z=nEU*=<hjd^u9s7<6J8X)g|uaY{hCppoh(~;rZ&b_=qpt_No`XEj`AEk$6i0p8|mI$QN5xKGHXo9evz8mUOFTICe`35sl|t3#a&lMp{$AD?hHnl5o6H~Am7S?yQYeJnxYXiWg2(k@6?RcO9`z(&(S62VWdlmHGhdoM#MqCh}_MHGzf7VZIY)e4l4qJZw%Bn1zHw>F@GKrJcWmYz5aWX-00y}S%BJIeukcWQTvPv?Rej!xTKq4K3ekUR&u1mq^OqPLK!u#Pcw$PY_?o?l^oHFVg+q1gXkhEz70ku6@dQ|N&44uKfnj~TA_0Dpfj;E)G(TJPyxyc`TRP+2wn1cDM+@Bn0g+kH22>3Bx)Wm2737%JUTckpAuqlD83Wr<zdWWuHEUwoN5+jw`45>qU~jPO=W$`wU-Di!KRnpHr>2$Yeo(zi*6?lpPxHWXzJWmLKiPaZO3jkU?sBH@@yoe7=BkMLrP<WTH+MV(;ak9&Us_oLO=?7utB&S!132ux4x@>-s_rc<Nm$xrHIBUZ=9t(^P;Rtm64s5Uz!Y}#KW+2m(A@rv~z3S;aiUc69=_WlYf%TEZW5yDT1TG-vB}NW|x+s$pDm>z?s;^4^bT*bX1I{j1%ytY{L38*0wAOK2|`S@Z9cWE5A+ztr(DOKr#Y1#otKhhMb?w*FRoosfjY0qIpm^UeADnuNVUovyB1HbC9vXwc+I+-n}Qs7#81`t*H1SQ0z@g8>UPYZt`ZvqGA%;4#~yut7BSS@}s5em+_#Kx6v^>4MiwiqMf41bEEy7>%F>)D_Vsf0E4r6JJ|P*%btr8%SEZ=l$!FYTq|a|RvPvn>WCUfViWc12T7&mHZ+W0Y33oi?U>wVp3@+^@F?0i@Zz0{0=YRmFg?2)_L?ujGJnIp4DUu4MckKh0@Ph(wVdOR*lW;*4_UkJ+=_~;lzU)6^d%gYRay_T{#qRYhCD~v8$Y5CZ$ra{R-Pat7oS8}!_Uf3r6M^m;2eQG{)U%@e<bKAu`DvxudqXCutxw+G4zr<TW0hBBD#o&&51;uQdQpnQL7|L#EygEN&LbiBE%L4+qg~m?Uc9z`=D*O7ci+XPyXT%<^96lCj<_Gu!xzQ){&ad^O7%wvxo4G2cUpBkh`fdH<o!I?ItC0_xDs7e~?Z@3{wdKkA0hd*k=K7&3!7&*+QRdp+ST8T~N0%?@>QzvVw{@k|I@Wb@)u48+Zac!=A18DmJu+R3rO>=iRwG3((J|2fN&`V%*asvZjB1-k*VPhWPXurL%&F8^&gVZH0_U8#L>?0ucj69j0z45|@*J)jft7OP+~<=m+y9XD@I_BGzx7W7kVGwomu0NeuxY`ElWIy2K4d@9)t1Vhdb7*hHb=Pt^bZGBP$_wiLo$@Wyn5V&{OGFry@E;locK6dU@3n(7W66+$8fyHv0AwL>(SD5BFUQSgc?r`Yn;q-7rX**Kc-`BY`Q;Nq3*()_-W!(LyA2?BZ;)L*_xKmj>Q98}6_W7#S&zmyXY)&Q+%2ZM4AqE)CX>QRv6pKvNl_2&dT>tTjOTEDF}yaS`%rE&ydXl!7;hFOuD&1<YPr}vE~ZkxzDqYDr+&t9j&pQ)o^VSE+j0RKD6U}?l3y9k@r4*quok(HZh->@7Y4&dWN^U*zVd9dtcfZyN_u(uxMK3&;v-*||0)ust3Dt%WhsM{%dT3Moa3~=Zcg>v8qB-99UAathwQ10pv44HF&ddQ0<Vig?)#Ci6`3FzL=H>FFik()stWG^!A9dx0N`LdMB5c=E(ywT7c?Vqb+(==6-Yj6sft>LQS78p@tqA^>^@)}n;c12zI9{;o4I3qMB)P`Tm;SD^#e3jCb0iz`PQ1(6+r2g`662qQHZ?eigGCjY`i>t>MOU==wNyt}EPZEC@>4IF7E+-7{PJ+?AYdk}2<1xdaMsY-67Mbg(yVwu!T`?$$huEE^_?3VP-h`9|8DTE!=v75p45?jM(cz04BgiHJH?2P%fa%Q(wqTPLLrj~Nz$nxX@hl~qWmx7&ze~ETh%Jk;gW)L#wE6)8?W<~S`0^`~iy;uOxdRk>H%i#aXj1e8Ar%GLfcmE1x9Kaigfn<^*+8&%gj1bmD~Ht}n&i$b=Fm%0)`67Vg$pXp){<dM4WINOd*j*zzdAJtdZC`L+7;FW*Qh*=?uutB-=}7W6X_|AqC!v*eCty-)-q9)G6HHY=uB3951&ihyIe=K=lGsyPY?V%1JNx<<11oJ{E@EvkK~fM<HlAdsiU9?*{5?`q|&vr98cAj#w#+jgwl0@wS0W8RFT{6iDteH!k6`>Rx*cQCM@bN8L3eNOUQFNYp5Th_8JIrb)}49HG|RQ6$gUO3qo-|>WewW<FT@2c~gBnktKOGSl)#syN)@5YgNt79Vm!<=-EgZlX+Uw=M-`4l^*_<lNN!<luDB}oaU}@cVtEF6O@|xT=0F4=CAS9Lb0AvM@ZC^kG;LBf*a*y8xC5>lvb~G+c!OdstbM|Th6lLgrd#V8_@Xpjc3FR(<j-&sz&n|yq0fQHS5Xm{|VAO0)KZUuk#}XaD!4JcElqFcb^>(osn<@YDu8w=(iG3lAtm<3hk4&zKEu5q#m`IoApl1J?R^`L2hfQB3KToVHmQ90nZO7tg_ExnP<>j694n1`vFM=3|<>l1fpQ_^rMOj)>yA=G=)YbJL_NJq^sX1H>9VS<Xzmu##}fqw*y83rHnyr$mQuih{Cuk7j^>Z09@m_&{W6!r#t@yNwPjfa|h0JppLBhfUbhXv_NXwx&z*JRPLD#T1MA(0hEI)Gh6mbY#8O$vS)t?BhZFgL<`hi-&@3rW4`8P@y9Hx3H<-bnJ+7urP-V84x4qc1^J{Yi@<3<&QfD1Ld6H|<jNID+wfQ82up{y2OIbn_%?p{r+Cks+P2ml1$RR%8gr)_0*Rnlr~VW@mv*l4rlRIj4*YwuDF<G({K_B-Dv6WT;OTG!uq_yq?hs}l<j>xq`@+?}#&OnX@ZR^5bm|!ZUOP9AN8~pK+VK$lQz74n&I?SVRQS;;GX75z|CsmOaNEfqC5Swn)O0V)9_U<2gR-$RMGuFgTw~apb^Ar3*<u|VrM-*1O}-p(Hy9BEwQcQ&6HPIN{enfanj(bPO48e3`8JGioni;>AoVRLPV0}p%WxPW`wL!G1qtO|poh6>Fzlk6`f;x($CiA-fxqdxn53NaAg$&d@}Fw%dP4hNLlLI47LNQQwl3)z%?R!!Br;&qX%bAs8(z(6tnF^D`!<@cC8Wk0M8%=3GGw}^VdO9WVw8gx{@e-m?n5QJB$H0By6q&_A1e+Zx){*C6)O+tb<6d+_(FG;jR5~HRaECjmn2%ox28qu-h&bJu~EIjZO!ICM0+TyHn4=?tS_XF`an$3002vaa*9o2y=DLe^Obymex?=L1x#zRy*6PQRgZj_f>0M+NqG2x5!uA$8_7MV5M|G^>Lp|G8F!2ly##z0PgKZnzBy!aMldh|w}G<^Ve+*qmTD#MSqU)*OMa|Wa^Zr6Kn^nIjUaj}!sq_atT6&^nLW@b@(4an?KXY~D-(<{K+lNwh3Pf%mgyWrhO!C#hsmabut^|*)U!1ZRcrAe;9WvuAD&}MZXK9IWL;NgpBZmT(8E6#+syEG?P>WxQ6jy5U-ki14sa4gMz=GAzm<z%`~jc*gUAEa*l)ME=e;OUg6L!Mkf{xK&i;_UAZF*iVKeLtuI^t>WZLT(-1}01<VRhbWYPi(!6EEN%rrV3V<3yfZNOZoRst!RBlZFi6$I_p7srX9F-iwgpyZP2z$!Nnd>lYsf?cK@R$Ynt6f0ZVbuoM3(EJ|ZKo@m2%rr4M<R?l)a4g3ZF-q2dG}GENFBA2$1f9?=Ko>BJvyyJ&vZAtIe=B9oseXQ8W+{R54RnFNa0E?#pdKoQ9Hid=q#GFqr|V1aKAKp<THZ5<=6Pbn(;vw>pkc0#3J&zpFJLy6nr8jgU~-ByhSQI#kL{rf2#9>^{U=zs>hAk5<LGKzb$Zmv+wU~nU*FWU_h9LnQr^{w|0DY4U|hgt8JkU&JHYD=I}6>PBy0oDdm&gT8m+mk%2%>;W{)ReL~-=ckPYzd56{)^MD~bcn4S&rvsjrO4Rv87X<>{HL}T1)^FH>SU*a>H5lGXH>u94-aBF40^;TE%Lz(Sgo#dh=g`;~;5x&lo+8CJ`oU=H!Qg07QvDtDQ#K70N7-g&uVrxQm{?PM*H;S3&hjqdQ+Er)R=}LP~AA@;sjcMD4w&_`bEHLk90o(tY#+<Cn+{T9$te$@4m9uXW3-cWk>;odP-T2!uUS!PXR{Pb1wbV1`O=PJVhp*VN0^C4H<BZxhM?0{ZT2m^{wl^WQsDhyA+{mgj7mt@3n<8%r0QZJW*&}oK-sltyPJnv?*v%VK8PgtCkgRIyfI`JF2E06ejB$cLcG?Z4e0b2-jYc=ou@>9}*WR#Q(79w?M}jURsdu8I5_M0I9HNaayMKZ*r<KNBF(=7haG*vdX|#pfMBN3?nBctLvIhqFW4jLv{mepx#-08$ZD7P<R1Q~@cqJ;;NOUa*XYI4`9gu6^rQ<qwbtOMHAYnrFt*g5~H$Ylx^>L>;Bg00tKvpu7C=Tc+8v@Vd`axo$x|ydlD>z5pdEiSEu@HbwqW}h!!H=LJTrp5>`KCP8b=joJIOLH9@}>L%L<i=f%Myr4>AI6gtn6qCYk>5|0D+)dyO4Q`)52b4rJ5Wa<JBn)L^s29E0kW~{VEI8mL=RowcJM?lmcre#7~~!$|GDdOgOtJ6AeNtgTV`4-yc5}we|DlEyc9JLH1xbYu3F<&N~N;;J4IEO?gtpaB@+s=UA+~ao+g+JGYg~t6Ub%A>kK-GEI8(u3Hc-eant`dg(KBM@lSvS;Hj+{tR}PR580Lb7Y;Kk)j<P-o8IBCa$om%gK#(oc!8*N3b0V*y9WrNb+oF66yd0Wt@&Z@D44vBL;$t03qoh_;!8?J@)`>j@rYW6QkW^DMC@lqI-Q1%EKhacfMzf{xlEs3o0b_@ak<GUK!l6sh2{G>TRD-=`IrzJeykGHWGo8MIYZ6LA2fnr-fdnE+d^{GG-9295BKllW1?5Mjy2?V`wc_k=TdTUdRoLRz3+nI$zrSB!F-oru1~Q2yV7x+#M*Xr!rW#REeOUu27=koY3UyAs1}N98N)rnzAPm)}6GLU;y@Gr%egf#bB5L2ZkHkr@~ek1_ib`BD}=`1wP6wgU;nJ_9S(()6WUNYa5szjhc~Z^5+dof58S}PMy2co@H=4^(<biTYBc~?yIwfd_jhUR5osFfSlngoR-<gJpE;<Dv_$cPoTpRDPUghT60g_mwW;DK5>EabsQvc@;eZ5lJ1?Av#&k7qcR+7hNTs()azqzTtQ;+xO!@wh3H@S8sHdf-O%fv2=`m&QreWXOZ`sCJ*9`88BAfJ{qA;~gE2SVAQo>9f4wQV_flbtd$5bkz@jZ!_C1*vgfR&4;<g$ufWpT=(1B-)_&d2CwHTGUlUmlSa8+Og%Z!-I4g;^$97KI3VtQA*t-dzzU)zo;i&W((B<Kp^*c<~DCU6{-vrH--O)D~ioe(wIj0Nd$IlNtdPC`-F`OX>riFw<=jBX4~VdsZ$#aN0D_W<BxOYH?z1snxNd#W&IlCC>pyJIDZewVF|m~R_Xvga42&t7CoU82PjY!mN*Jd~=L2Ck^fL%}^ooLJ#lrdWm#^DPpM00Za+eY0?&ja<3ax2b1L!xOlR<LO%a45?=2>Ao>5zk<P==B3d4NBQeE4`{<bz$&o~eHXPb!oBQS68o|=a+<<BQW2DJ|GsA`X=u^jVwv(!6!@i2uVBBE%)z(xVjkqZtet3;ZQP$uVP=??Q~rX5e3Ov1w`Qm0;_EWdOiwoWh-yY+<P=6sfn!TK=DmJK*Wq_2?j{M!$_YOW<>WZ=D^dYm;J!4z&!Xdj%y}_J<FA^A-``DmQdB{h7{uR>QUCEi5PLE^@K&y=rQcWVHt0NsnIe__Y|`0Kb8igKvMYjFyQClpVR+RDSJw~|umKm=s!tggk)TbWFh?YRA@4dSR15xgY1@d@PV_l_0<*3Act9b?%>1&~Yc~D(J_L2`w+z@|frizZjO$hLMn`hC2@I~2963O}=RK}L;Nv1lW0TKPqCAQf-H%sKdOtP$t*o?Amp+cXjFr_ZGS!k`jLmTo<{`vI&FWJmNKdoC4u0K*Q9Vf<a<voAHy!{+k)aPSqz?g=siV&L>EIIWSQR2gNVf`l+iGT_H1MS2wyA+bq7E)P>YQ?xHh@6N`GN=J=tB)oufI@N_EFf<CABO2cKeYcw_a7XK@f&{t-mG-Hp?#ncbI}wU7CR&iB*17F;lq7IGr?S0;SL(4i|%>Ilnp0$H;vHXhO|dQTD__bC4JFSy+2r0>o+Bk_1U9jA)dVPj>Q(4?4X>F*1x_Evo1}%P<{&x4b=qr-*Bex#eCzXoK1=d0N2qs3<Fk&#n|CI)DqQT5E9G$h<+DTddslgK~*f>eZrfvOpr{ssR%<Lpc_i_m}5s88!M8ZmBgvI!O1{{LACx2}?V}o`y_JNG31Ah__x!h`SHO0X@lf!F)4GrgfI?#BIhfXw#woy1V)-sr^(8a-Fv6%G@SkS^*q*-bFX;f89fA!vwusZ|+xB^r9|q03oki%Hq?$X08h2&qjdm*7Zcdm!`etYWzb*lTqVewrU?Qp0m8`csXVpEAMML<Ma=v-lvkk+3E+`LpqngR7->=oVOM{A+KlQp~*(F+o2ct*|=Bx-94xl3*CKhJTrZ0W_Rx)2>+KOc2tL|?&3HM)8T=**5i`H->&;0jyx-s%{14IgP`2YHk_En?WiQE6)lR2%;_$kdcU8$y#X?%dc%3@cG<w#MIslEOVI7Eclb9$x&+KLNMXnc+&v68&&G9f6~I9QJeHxxMqGgw*}^oS>Kh!cz$9`AMT5?$6xFoKoGM?<tCH{Wc1f1rl+{|M;P&9(u?AImGb%1^kWqgsyw98g0cfwicW~oUyZ8kzGQi8T79texUpFm(fjff3AU@K_NW^kn%rHPtW&B#UNBWq07F-H9CnV7A%}r2ykvhZ}x*Z&yq3aJ_84*}snXA|ICohXm#csw#55Yt@(;{n5#@c98UL-@;2n(2EHUgt+Bd)82M8IH3HbqB$P<t$*$zuQ#*09rPy2LAA4?UQQXi=p1lvI^VR@5i8j!@3GMi+Vv5Jlh|hCiPiX}{I+ZM!~T8hA2nsdN=V#|45Uxk5+|Fz^j6NAjbiW*21^nLj`(PKux3TO!zI^6&h3gzpV$EQOH{s&#7Szq)0!*e|zqzN3@rU~I9KDU<p-uhv^>{>V`sN4rKFS9`V0Vzhrpdf>q5q>mWiaI|c*Or{>J;+;REQ=mXNOreS%gpN`qJT0}FoYo++QQ=P20DN-6*I_2!8l|IuMDS&kG2{1)Bc+7i99pFu$JO#ylI%#QjH>8WUA5vNsUer;!ITd^eXOeL{4GzV?c>Pwu|sD};n-PWOD1=9&we|Hy8}4p`sG?R<tQo=LHloe3mYU!lodMDyBd62NfNKwP?1#XTMoYSYH1`zf0kx=)(R|qj)+gWy8lK%-~;@C7~f}AY~rXgf~BjdTQwVkZ#Xo6$wB64>%=bz%8CG!BC<V60ebPxQpxP6k7f34y%P9iDN6X+darP>rPYmsc%;_>w;#G^K>1<v>n-9)T}xj0ccytc70LAGoM4f)A4D-W%SXBc@Z8dNmC&s2&!|M3SVBex$e2F0zZSU0Gs<CL$PP=}GBa4v3F5TYTZ_+BFb>qWAC7L(>h>%|Pdp+oV5(iI6!1hB`P~(?8LI$Pjb)mb+;SGbbI&JJvgZH({Ld`&hs64<GTAr&N4@DOeRpMC66yKNV%l6<0wD#nhp$*f#x#A?3)b|^c7PrKFUkV4B?fdUy8F`{%-#iL9`xc0oDaLkfJd_@9=249_UP&3@Aps+>@o{!RnPZMN_c+2o_4)i@7Fg2EPx{$O{wacoPmW^!M?w(Bw>`8yZ2-Dd*xk*8vs3x_ps?d*-vYJ2bXw~QU_6IMiw?1hAKc^N(j~uTq_b71Dvj(^BkcH2}o<xBw{!zDDmX0#1m|X5+<$?`B^M{kTtJAFo`JOk>nRkhj=YI-9cK#KzKB~8M=x081OkzmyG2krVhAJ|Hz>&uCq*THNm0EQP+Zcfm$g0`nD!PqlLweNnAjB_u6{qjgR01yO-(&dLdaT0f*L0xBV5sT+RZ>B&Ws9jPJu|#&utWeYO~S1fXz3uQT97fr^OKnexXS;MW30EA>$C8;0d>dKH&_%-1?fg9l>4K0aDyXeq5_?sUxe25tehKWM1`R2L0s%fDsB>2}*GZUuiW$!y2~;27*0A@FE{LXz!@nEDd#87J%B>zDnH^kALP@^#1tJ|&wwI*y#`x_;~^-U@rWho71o{ZDuNxTgnNQOFsOPIWOD)wGdvdB+IxMN908Fxq#PaF&V$lI>Ip{Ddn_m&ix+4<WowulRDX9rbSpJ>@c(%-4=<WMf-ltJ0+VIU<Iv-_BBZ)KMU?gJ_M7!MA>hF=rAzp^>>j*ljIoRI8U4O3<q!Xlp^(8z*Q*%#ouxKQ{IQS>Aun%Jk&@>=FHX)~J8G8WcckdtT3~Z3ZPC_!C+OFemD`{HwGsmOi7alZB&>67yBraQdQKcV2_G4YLlf(uq(yE#=!}#XoiYr`pg&KT(j6bdv|NlvT1$>pb|*8mBodBo3{_1K1`Jwz%Nzh<+5Mi>-rqt8F#`K7H-}d)bRc%SEPRyBZ#3CNbdvBR7V!2Um@X{NeQo`jUq;P=ktsl`Gq#b}$AYfo6?OUaJTd83B&6n+*6@TH`A+c%XVopZwMeJynJaa?wRi+Tq(frj~2HDFXtftc=?yI=H%stswyWCrfIaa-eG*1PQ|6=_^~*GhsPFG8SUakx@!Ebg9)gPK1ukpn-Z-MHO)5vnJ;cgRZjpJK4EBk)hTL-wZS+`}A`T92AzcE+`@%mjYJEP?1j@|F(1xr!UwX*7oh-c15YaKwIPUM-A!DaGqE%NuNlqjB?y4525F7Hb`+l+R>FpW2!DzV4|SMg1UcG=orxP9HX7Pp!!xw=G83_=oBi4n-l9Rq9@jNre;;T>5<rDcE{)sWX2#(<whZNI>F~%N1|KaMBT}PB6IwSw;+FO9o<grj<1B%P%#oWgt3tsC-@4_EvyjO<p0dpZm(v`r+r-hH)QceO9=aK+pl3AB_exo%w5fp8B1S6AXtCduY3UjHF?+aE#x~9&YU?K+|R-cnrZ(MF;}{m-k=pgfA}H36vNEH@{|EvpS*@0n>eeo;6!1`%ngfm0H`E6<2}{cNe;)b(iyFMxS6eLGP~5}H#4j^4d3n>Zlk<cGWO)*0k?U`;%z}y%(SMa9ZJ_E{i@U!=8)ECaEAOipaVC7YK0BXgp#7a6>1L9JACM`l0Cr%eYcBECt2)^AdM(*lBM`$U&Wtv*=MgroMN!}LydK$;5!|Xby1n^&qXy+!avZ!Ap{FlyLBkYwUP4>F2ZFe1T()F3piOuT#Uk(t{?XO9st-tL=byBlRmN1n~tIOy!~5++^WYiHP5m{L%@5dMXVKWCBws8wrufRypblEEO%p#xrN7F`Tphndp9NLc)N8zIy0alcKr`6wQ2qEE=k+JZ`lnF*}zQBHHP1*kleXS(%CRLlZq7qU|>HcO5*MF?h(}=O1e=X(xivRnr;tcK2!gg3aXH828V9}m(TlJqK(>1UuLhgEEg+}rOK6Z5ow(klu@&V<=IJEcU99?&Rv^(CctPJtt9E~?!15fmrawL<FnZFFtE7PHIUgxG3gA}9FT=);>dY5A58|09VCzfqTsIHcms!=3deB|5?hg@u*GdLNhFeC61#F+f6Iv1pO7kUoLq4xXwW8kX&JmhUXzg9y?-FD72xlQUd76thW=W=Gzlp%JbN=4JrudL7&;S<^bz~Z01s~JU)QS))s`_I1L?oq0BI-mZ@<V&`V)O;%N_fC=?iY1va_10t(N(;I&-s>b;zH6mFSVLoMJT_iS@r_Z<OA-A}Jr&4?P0?bZbJv;@ZPtx0Q}GPq6yt^3|1E_cQ#hl4Gy}X@}kYYI|pmTr56#;fu|mPjMeb&L!|CMEVcs)LD2-fo6tzD0+mNC%(9ein(b?7U@~$RKfN&G>U9w%6%AcYINzOZJaL6>Aek%7pM{Tcso<`1`kwzBB-Q`!&IE>%%lRuHyNbuLRFX^ALIugN()+w=$XCzFi`|#$T0egzvsgAJFcL8w-HK;vS{?)ZYVcn$bX=>Kv3pZ*7M&7s|?mIWyIub3HN0&&}?0!l|Zn4m;<OD0Cm^$^8WGdTCZ$er|8VxrEi>R@h@k0G^bcW*z`7x(W0Q`1#;V{sJq9<GtC}jyhlo9Rpk-oS}Oj~3vg1fO3S<d1q}GO%LT`<hTMUzG407M64D9%VD{~|sC{t@hX5nQ3h|Ubcu^~0DW|Q4p0&06AqV88vz2TdIu+E5m}n|MEZJ6;uRly_I~hC<Xju!Md@T><5Bzpu#A9=HzE=6V1Oc<@mbGvpR=uL=Ig(-I$HT`R=~9^4uBx9jnQ`MYNvN3hbQnZ%I8lft-NdoD?P`4MFdA+I*{ZV6f3U`B9RX`V3d4uYPyn=-On5X96BS&(vXadN*dUKhzxQfP=yfn_*6jXQ__xOtER`vpq&ExM?kHRBeHxzPXnP&UWM+!9CvyfD@V#UgDXjr&6)=u=g(xeUQDp3mGW0pR!69wMd3^RuiH<F-l64m_Ylh3`$2|NtjNy_bF*zJoy<n!y?2c-`{_CH%V0Of<ADm!|SD@nS2hEjoI@#2*5Qk>Z`F^18aqWi4xa}*&s>*jbvf*epNQQM<)OK?eh>#|T%m;T7;LFPKJ5)V=<%^VCU)haFU>R1Ts0~JO{25#&loJT!LjPQ3@302UUknRgKB(;=qhA#wWSV`Q5cJ9RBKw1P80wm7#!4w`w;L<9k6Tqx93MND`gk^w4#~WY(n+OZgVXv1txmvwx~1#eVLoGS1b%>7U;2}?j2Kd^`P+aKl9uLvrhCNiZ_`42VH!VK1`<P1-KwfwDp_DPh!IDXnPLP0rg1@mv0>#%n~4S6tjFgR4a~KLgLC;++GX3|6Y_TxIXP$F7t;)BDdGq*6QGL|$P!4}U%5otn(E-IyO#1K1LF>xWXZ#3>e*}-Fjf;kAORIJ@O44z>$sS@qjx7xIof-}r+t*b!G}ECnEyCEljcEMjq*s%cg>J7+vfz<h7d943B`W1fnx<G6ksZbs3nAfRTSQ7qereMYw6P|j^zlz6m*gxSPWdJbm^@ETsd=!xmitjMfE`wJo~Gc^BcJJMi70^$TM?*#&wB<(CK3r8iR#X8@(Ey%BaJ*5?r1?`;Rd6!j;g=D{g^_{x>`hAxr>y%Hu|zteaz8hRI(MyX4*(J^192DwD6A;psr@*CGQ6M7Qv!s?af%2ydTWbkkZ^-0tUMc{Ao{FNqv>XGhaLl9XPE1tQTi?9A1>`38?~wQu_*49Un1SzY_Pozp`cqf#WonJ&%?Q?{}u;(JiPpcWh~IhHS7&=O+k7}T@clPplOdh%Oqi1#O)vme%Hi7j6-z&NDk3!jyv_WhQVclhS1XFMSXB&sU{Xl_F)rL3I{Z9nfq28iM8L@r2SlEj)UjilTrRv4QG-8qi|(%AVy5p^R55GCZT1Aw9UA~e+GM!Jr*mm{^oa<WJdnrug(q?t^|*B(;Tv_`>PH(ZP<*e0!AN)uHzeNl@DAMz*dje6po%b<m;L_T%ix<O*XBQve)zLqj?Mh`HQ@u<BxD!zWiIXQ^)iPj?=iH3P~YP(=twB9Nvi=W+7(4UK~LK1z)vPGO9%e1bxe0L@<x<u-~GzxK_$bgh2HR)E$EWidJcX2`3ls4js6Hp8BsVfvf?)(81`>A)k!N;uNAw20>fVrj+X$L9u-l<?SmSe|QTJ5~g_QfQe^_}<nH9Dbdp8FYXnnJu+kYI3Q`X0vR9z~JRxHh$Js@$Fp$p#tItk9{_0q((YZUDtqji$)V%MX(qpSWQp9_~Ng8MmWeiPvR88C|^poB{9z63@XPyvEY1(KkJ?W`mW;()Rt=;^{GkVZ^2PMG0O|uaWN(_0fsvXE0eL`z!*-Iru{#dnO?$_HNe0#AVF=mrb}y407VRFd_s&3~9$9W2P$760G>G`Hp0)wPZlk{p~XFPRM;N#)Y>eh>#_THt#TeV!Q}SHf8?5@?pwxB=<n4$76<%hO-29;Gl%#GqS56aMh#)MSecS=QGSoQEB^S-#!NiBsWZ2bZ;(k(2b-hyFgVks^@+fKH}~Zn#zlKZ1cT1?>Cnp7u2NL=5=E(Qv=LkP4b0Kj;Df)e{B&I>Uh(qAnRmdD<8cl`9^%vE%QU*qh3nnHD{X|Lg8YefGSJMrH$Rpyb_%C4~kL*C`bqVhevsuulw!MN6$(jvq1MMSv<%JRht6YO9l!BO-e^bQ@d?x5YpPBF)ui$qFGbvoJ4t3Bdd)8B1xoyHjYzrvDRyRF(wFKfm>k{?;tkqRTjI)GhNITCKD=Mi=|l4$=<~`hX8Tat})hV;$K2c>`;m!ODAjfalE&yePOk?<8qo45if#6l~?b<nc^7&Qc8vSf6VU-#RlvFRL^1NLllo>F%5^Rs8Ge02wef9o)(>}^e2$UBZGId+_dlDYYP?nKK{w&OoeE{sOlPG@OxJjC7E_~w{cT7u)=4k^6h^#)Q@*j-WPN6Ik9*N*O3U2QrkW-UQloe?{Dlj3_G`l)$VB@G%a+1Ga3lS-L7)@W`83sdl#`($%@Gubl5cau><peIv5;JA3f~EW)4m&b6fHrMtT}9_d!6N?o{ZK8}kZt4Z6C#3mnH~`0bnbHg4&$Xaib|!N`a^9`-~79i@_U0&PiZo&K}?0Lk!ScPRLxe}SZ%T?viD#1NjsRdqs2N2w3Tl0b_FmmL?M9#J^<XX3C#`PNCV6E7gU6d7(9lhR8iKUQa}hh*ZHg)x3SQ=N#@nLA#P1_(Xmt#9(4dn!7ImQS}7q;wjCs&Y@;cP}PW62iVt8+B4TjH~7mui-qHKdT4pS=#-B6}e#`X2&#Ip^y@11~-iW$4Y3tj+LRg%8+T)V?y<?tIxblhND#9z=5sN@&p$~q|trzaen?Lmoh>n5X-=aAxGV|s;`qU{M5to(_abT3w|R+1!hwpw0IRKWoL+m*8(zbB!aOum8Gu30`l2L4NRJ!dQYJ?zU8ScNWRG?4f;f96GL2*<P;6<cjLMr5mjVN&5gwbwLo4Ow3jVwXeA4J?a$IMOPI8dDoSqPs!WhL^wlh~j836aLhWf(3<nyHXLaQm^H^I?k+AzoaB^gU3>~R=^8qG!3j{=SwFBFfPwFp4|15+{;8Xe`P7*>-z9BIL_}tAEhrrf)9RdMUV5Yi3G`F574B2!{i31z0=-m**Ub92&n{QuZ{59AdDYN~%h->P|bP#I5XDJL(Rmwwh*;v9hSpuSCF{FJhOgtx{Y06@{ySgVbdAe)NHZ&8&FG7T<)MMDEDK#7ErqoD6EOM_xqn1bH<XSc$o;?Xdkc)67t2Kq5x>kDX>X#Xqp*NOQ3)K@xQ$9J=D%yX^asvMdB^m$05jx#4!rPjWc0;H`dlPjh!wvBuKu<OMhQ!Jw=P`G^Hoer`V$+dXk`}EpMqgG;Toy&sQwyQ^MBPRIgo;V<AX;A>_&`TJlo#^gut+&oyj(4`uH~dtRm&OW@0|AS(4NmKQQ}DLnX1r|>Z#uABYrzIj!KNv8XbsI-fNUpOX@7W*Lp5qLd1n7(mOla_rEoQs)+D=071(=I%q=AXMSM!zNEkTv~q5dG|%V!>^|ih&B!SusPr;c?ZPOgf;XTP`$Gm5<vgA8Z``pa(!1ecLfMH`e44KejiFcMIW=y;N2bq8+Mij+f2JBgFzbXWJ}8(RQem(IR!aEi6COA}x(n*EsTzL%CfFG$*U%vCR6yJ|)xwg{s|LLLIMIV4(!AJDB1m?z+eZ}zYqVCwbSbMcQyNkujyfLFc%i(!`*{?a2ZXn1Z**%6!fM$v)-&cpyiW-TRv6(wi0F|r+c2}CC_5ka;wPDIXm<GlKImx{&c!N`7G~n`M|$!$4q`1<KsNzrUmq|+8@g^YM@Ch)P}qNZ0{F2;_P7Zj=P*szNe&uqBDj{pXBa(k^Ymy~GS;rQ|KO}6Boq->T^}WlBamabK4NS+wUWsoYEa=VBTxA@LCy70N4K)ZXsCuW@mV=NFu&oW0)&cV#TDNS;$}$ry3R~9^6krUE|Mai?zL=6144$>zwV<3-)T*qEs}<iM|b2ltAfIfgR}fKVTJv|WSiGVLbjVvB7!MQ-Oe_T<LE#UMWs>VGmuq$lZUg22G+=E6KKrxnGJny{h~>j@j746-{|rYJW@BBzV1-q)1rZ!yG(uNIplN_SKM|{!ZuZdCQET*a(FF}1%?@OucdOVegfrp3$E~g&VR=uUYBb2=oVr;?|EP{aTW=!ER+mazOi`FTM575Rfd*q%sffVW<IrWd3?_OIf;oQqVvzAhwQ{SjoFc`S6PU}ec)OUaf^8hi8T63)SJJjR51?j<s{JL>%%q&OD3D#9I*CXhA!9X5D<Q><)j@E{){9m>9k*;W*A6odzw^d^GCUC#rEluYRq~HL+io!mmcf_ex24M1RECeBv8ce0o@ZgU<h>gWPlCN_7lXA+pvHzm;|l2{bgyZOYnHN6z-#Cv#volOj22vIN_+kCX%e7)$~ETyK&xMiM9Z}u5c)eY%23S-@ukXUiHvccY`f5dwanc>!p-$;+G+oOWHZ%5kpeR6Z7s8Cn)syP9eEs8)DHB*mS-=jKK?XC1Jnj!-t$<iN3Ja>tCPK66gb^h~6z2^{6qz>pX}t!l+C=9$5%VU4m}NQ*^xJo1s(6w*D{;Ce@qc=m4(GWWgLutfLH{47N_Hdj6LZfs~0wr*JbW&rXtL<_vT^tBjIL8%z5jX^#+_F6f(-Sr_jnPnRsX#N~dH%J-~cCMlK_Kl5;U$CI4vOGO+qhgD!>e&xo|R%ovol-AlqT*msGo*4xZy!*NYHUAadR<DWI?@}~?;lY57UWB2fVK=-Trd*=<SBx(jgPZ%AXOX@V%-L=?ua!-u>YSWc*1z=xWP!88&!8aIL^CTXU>!5rW{!b;aJ9R&m^(n9?zpqXT|+8eVk<D4{IIPDrY;>x4*mvu>1^s#fP;^o>S|fEfOF2%%fr3Grd`o)U^%t>LBa0O6tVU!*xDOUb<iBesbbIHjDD(M(QwH*CPxJ;dzdU!kxQH@*wul=qu)eX0W_K;ySZ2MPYO0gO&i>rKv<vT|2e^KUo;8pemn^u-#2MNr*nd}{OY}Gt2f@oj?a44W~;%>^?WQPKwxDkpxxaTZ9uTr=}DIpW|6rU@-R$D6tGdi4?#YDAm~)TX)x^kSRO6so&#rZ9_FpeR>8?of3PRDGJ@;eH5x(#Uckn7deRANYF$3d+7IRbH#lpKrtX8d$8E%Z@rY7C6_j@5oC{Z|`l;b6QHgG_<w?I90YkKz0*+NwgGuawO$Ts4OZ6YBZLrYOK{{Y%@L9|#hH92n-2e^RA;wu<9m&5FN;vc(lR7h6!?j(0FEaW)_!FUb0=Ay!x(8YMAR<`qF5BE(H)142hjmhDY$G^c_lj6tfj{%g3Hw@LsKQT5^hgG%Q$-07wU6FxM4E*~RC{#-R`QDE_xV6@rUdYc&9}P}t0tb<>8yQ>i=MxWUSm|$vkxz^Dkk%`hKN)^O8aZ4O$3JsOG>!JJf=!l$YM}ONd@lk(<W$|l5qrfPcRFmw__eokI5nip)i)U%Pqcrm%H-YfxiEV_-Vq(63%o>AB6U`1&e{=9}~boPUSHW;-B>M-@8=v|HaHSCaeBar$QzmEj0m~IEtOh0j-Y$KP6sJ=3*XPSRZcx+M+84RlMdWG8nQM=#bRle^uMfMj=qMX*}#T5DL*O!p?S7t7Z8wVh_jr51szjDEf`GPJDwBh!#bxYZUWXQz*Rdh(laKa4L3M-ja0SrnMz1**T*@^=++#%edR*39e2f`KRT5X<<Ob%N-q%hq(;4rAw-GG+d6(HTB2H93f|4b3bwskRZ+yFu!|y2tOeL&Xg#{_0W{N_j-tBG&l#j-iIuu$s0N*EJN}J3-1*V9tuKM(86y?i2R242m|NIKFO1*)EZvHLbR162&W<XTH$H7QAM+Zl2EyXA<$&?*i50EiPu9b49EJ9)gFP^1L2;6;Q3_M_1%^-fvfpvYU0#L?5kP==npY&kaTrLC0Rmrj*KhX8Y~hyCTPpw04S3cg&8iIMY8ZfiR001Kohw204Pr6B1T{DmHWCk$U}?h{StC7bWxyd-d89KPs7Mn%h2cuxLh>)ujHeg2~b@g!H{6|mq574gg=Db(nYKav8<qBO24z@pGJ#YSj~jIr2o8#yx3;S;xXB}`-77TVhXs3#|Y7-Pe>;G|H9|eVLe`7-?SWGtSetqY%2fkbjT$bx`~6ppEUOC0QMmNoJo%!<eWAhOUgBF-)W*wzR4zhUEfsn@5A1Yq#T}5?ZuK9UN(`z%%${|+P*nR6A<YBjhD|4g~4cGKA@C@nKF-wLu=E=ltj!=(<sY%5yTV4!!Wls^vsDT69NcUAZ8g`%8!7Pdjp%$d^*jUy;CE^)(6lR`WU`SvZaQcA}rAWmB02H>pi7hnpF#qEeu<oNVeX$P4=JY$EJJ??=tL(8+;(k->L@#a4fP#(UDSH{?NJ>wp0l%k8sbTY9;|UrJ^25XQs%?n(K@`6DGC7?4mwfXVtC-sJx}V3xv03Ib7|0Viob{vS_W?!m6Y+zw$3O#e`PFixD=~E<2gXA3F~fF8suYakf=_#5*sN+_+WqmC{UP+NXW4=^}1KlidrFF`mspcDF|(dJGd7Zl+_@*zsYry#@2OWBTLFnw~jEw$Y$qP|B2T32ckg`KM}k1e=%RV?198qb;|BYvKAu1?VJtX;Va&82YfOCCK&q)^XpNg@UY^tbzc^wM)7msL{tzfjdc%zAN2tFHOG3WQVAr$G348NH*OVKYDB$TJy_UW|n&qNux%`kvCFhNk`PaVkftO$bXp&HSQo<hVbofsbtRkwauY2s4=yFcF~9&LhilJ)3I;pr||s%R9#-r1UEwbI7WP}<O2FoD<2a&fWe4a`XgPve21<CplQ%HcGaX1x*b<3j@PnHDm4dng<9&jx}r8HIN4%D{zQk+xI@Whk!|IDF1dH{RGvv%CER31LT_3RGJwUGa7K&iz;rL8mwwZCsDD)KtcC;^{s0?z2cy_@mZIH**BJfuUs~X1jo7JV%f^HNPb7OHN3p4GFei1hA@aA@p<kZDKyOI62lo>*FrNnG*?Jj4CF$irYGnafgP`si|FjW;=Wr551;kPG!3A-52ds1oxR!XLQGiq9FQCK<2f_g&3CEJy2;tiJ-Hc_gCV>#4;%*fDaGt=A-a?~ICs*<pX<K~l7BL+VT>2UoK!#?0hh+wBCEdoj1mGWMJtA|8gZN`iji?b$%kQ?EOq9#u#xyw8yJzzKQ+d8prG;Tqk_*%DG6ISt3vH4(&-B8tMCU}h^R^y)W)7<$w?2gIfvr32KDI%79^RC{iP$|bqDob*i=7CLJzoxJ8yzkjcO>=kC!{|PWcM3lDFngqRlIn1)&+6m;<QCCoEJv-pyNl#mH01zm!o#eZw2U0CzQk2w9;a4<x){^WGAYXiIS!&?M^)(51tY6%?T{1H?$`qIw!DLu^Q#a^t;T=^@O%+E%fTyF7nQrAy4!a53^En-uC;{rud&^J3mQ>E?arw3_scFhPHIo^nb!<t!h`pKC6kR?+Sxv0<6I$4^q^+!g`A=K{vr}GB-9Yr~4<07w-!9H7&mpelajdcNkMONQW3aCIlf8rg^W{Tz7@~dPE6;3vz4Al4()zfPddFNK0A-o|=B5PQL^5)iKa?Fv^XraQB4mjai%mZGG&Q-L5gXIcbIz{U~gRSd@X2t#v=e9gOjmq1jZ`EW!vSOHXIGXo`Fqhy29^U(vB|>7hO3@W@N8f_pvyZp5p$O_yCR7k3J9@tCi!il#2v9W7gjbe!TMxzJZFt`k3|{k#fQyMu^|MCve^sQ!oeJ$Z(n4k0!ZZUuMH^vhbw<%vnJf|y;Mv0k(xoy2^@X0-oWIv|UR$d%p#Ft6R0ZrODZ6=*{AXrm^5GbWi8y;)-ZTFuJwGDOz(M_3>>7nu@DKbdmNq4|i?7T}9Tm!g6G7RW{GCCWS>S`34ip1Pc2=!_4p(s)8jo+}d2mAXGJd`tn@3V?a5Se^%HZ1Dj?m`uyFJ$*G9L(H3vJbZUet3m?W($4<rs%WXGV>M89EbYiP>tT*`{~9801ebg(9VEtBsdOnUQrg?Wpe!5`l4KbP{)ENd0WEBlw@PlT4X{KQjavm}v|`&DOZ}|nB%+KVM*kuX?}4@Kbp*F8$5FyqXem*3HQO6Mj+%|>ESjRQGkhF^H=Gn11FgDL(tuu?-lFamMSUF}?l@h?_AN44kW}x6g)0Kj(x3=<yI`z>_IIEdMdixcE8Fb+|JV+XIFj;V3*(nX0Ltjc#Z3yzP(>J@>Xr7#E0@bVGIHNhe>TpxDn#akFYWkZeE&)0c0~6`5EdpHn{(dqH+K(jf%6IG6*XxU#rbRPRiTf2FKX)%L!n1j<MQlu)m(qwPix+|+)wb4deo6BhaNh}AR+S1`MfE-<@1MKrmZ<8pebI>JoX14%L%7H+)m!eKBi>_MWC?YGYSS-cg)im93p&H<`UJ%zYJVG6D8&{1ScNo$h`n=2*tMyjDSly6Rb0vAz)8q28cqf)zf>%J4uR#9!O*`sTl>Z*JkP&%gy%4F7&oZ=#XS{Ic$JrGY6H4eI#fnKGL!OR<jx_q^HBM_7=hJRoD<Wj%VA6?<)(m{V2Q-ROF=GAqPDC-|h>AhaxTQv?xsxjcwPg(i@li`4M`Jhf_8CB&^TVm2fUj3a3c?0)vVDT<9mxNmM3^%3%o84bBzKR(vPJR4nd+Iu(QvbLDCebqviJZZ3c<oEB-NbvJ0kq)>%HHraszHX24CGtI%}^bk{PJ~<t)69?Bh+U`aa(JAC5iSuP>+mW~F!e=c=m?7!~aAFKekk91l^(z;sx`h-^!NaPv&$hoN-wldf@V4~Q*rCexm0H?AG54x8o7Um@GK$jAO=E!^SL_+f#a<LdBQX)zqJTVC&gvo_!M!%%L>=J*KW%6jCvqO#V!5NmVIn?Htwxw^!U0fBz!V71ZC*ts#Y~cxg7VmoU3?AR>89cbP4yR<O2piuv40Q^ff{^kwFpLJPQhXv7t)9CUAC56L<Z@?&QU5~m{i>fd)Yj`sg?P1n17cjS+q08O!;%Np{q0Ks2&qODlMaKSJ_D)f!KdM-|Y3zL9hJQrZOVKb$Fc(BEn05MBeQp5?ocUcIe6#X7>hm*vkH?a-gS+O@TqSEd`M4OUaU+i$Q#hF*0))&V}BYyCpxk6MEU-%o<|W>SnUBMPwRGF5lN95X=b9qPnQ|td~eQJV2O&QyvT2405s%2$r18AEa<(f}W^Jx_-e;c)uipa_4{Li@X?10_-?|Zkfc}FYW%9nqV#XX42f(NX`<0kzKkE>scP2I0`E4vvUPg>nR{*0pmrk4)}2rLYZjn<2w+F6n^%n6+T53=z|2AFv$9xf!M6~L`|-9JRxRfWARcKLb!p`9@2T35E{ilu8<-NMzxq`Rga|;T*cMT=QLgmA#kg>nNF+Rzm(90ozi=GzyHNhaWlrS%a1;PAU+2Ilq*#<u~bNY<%A_#{h_)&kttCifG2I>Nj+P%_8*c_Tb|)i#J8mf<p%*%EE)b;nlYua6zSTIC2V&_+^j^FhLnK8S&M{9SNcx$j+=WeQW-&glq!LwKM-#F_#E2vd7DNg^zqWXPQO(efU5K(>(IFs!#|QoN_KDou^mP}<!#bMwi_-5HOX2%tL^{Ve^?I(mZR;Jl;87Ex&oM`z`ez@k~B)g)E#+Ox^+$(A&P(?a+^d%u{|n;_|C7-svzo$T3HfywHN`kqlOcV3=!Jc(7zbnr-TX#%&-Capm-ZJFpbm!00~1J3=Guv6SbjF^jGW?Ka}%HP46pyO}^)r{K>ORDN{-*MSdwGjbX}RP+kfLrva@2r2*aQd!H(`I2emjkiu{{iNR183{Nu;C&F-YA2=AygOL{uWgDqW^RWA1Vdg}qlyM+S&Ee+u5XZuWc{mA!;V8e9Qq|??q$i3z99PYjjZi`bq?yoZd(nY(FhZU!ynu^E$#Uey*!qRk!`NO!6Qh{!2s1qhE56=dNm4hK%7c*@&;p3MtGA^x-;<jQ1phry6RA?I>1dIIL>y0MJiHDhqKgKuLAnJHR}oc2u0lP896v*1$EIGQM5#BK+a;4x;DR!c99`(<zfJck^uF_EM0Nhz+->S<t8<~4r<E4IJB&}vNJbP>aB`ESKl+NR_>|D<c>mh2`yIjVw^9L9d3e)q`>bGOpQsE;GHqs^wkRgcCK-_G1Mh>keP~t%`(a~HHw48b#>N&#xFS{u?9ldA+)ZDfiyx!*zhid3Ph(uxwjHg!T6<~x*BnaQ>;Ck8Pye~?^czzL60|yl5Oq->G`mMvRrifC|MTKTclzGXUHSKY6f=ohxVHCLVaIo6k)Nj-p#?ra!GBjD|H%Ky`5&L9;YgTfF_Ev0%=Cst1sb0M5hV+=kJ<h*xD4&#Lb!XdS#wWV^;rTyF?0`rTF~j*49K#KC-SU`QcSI@jAz-ihhIv;+<=(8xcI%eXt?<gqo79^jtmZW=GNQXZ-T;|%h=1cp(lF#?*zq*s+3!o`lP(N$df}n$)bFjg#;s`cON#4(-DW;Ws?qV|BKu>z2DTHsgM!ZiA0e``jHiy%<I)GpWhN`x&{z+5HJvWB^c{(v1RFpO_{K!Ohz_T-Pr5<EA2W8g+X7gpv5WsCipKSS<W-D5D;lJd$VUVsSqrBD^yUbVpddGT^hb>gh0g<lxw(C{B9B+vV?UkHH2`Ty3St$ME$mE${tT3@FA4iQ*~WGcdfn6*6obUoDv}%f}iEr^B)E^RY)%MuReQhZ(EUxP_a-f?_H%*X;o3<Vr4UpgRY*7)Q%=20G?3LEVs*T^nU94^)qz44juOTmUh>nB>l#tjT9w^&G$drc%E2-l>SME`UuGI3ViAulZ?r84S<4VS*YMimw}LWobp6fWDo(JUlxg^gD3{3A`oF%kIf?y>g$UZ5c+ZlNOa}H0RhRqye|#3Rw$o-tU$QfzlJ*zK>xXd_1n5R<V}BqEnVAy`*VmvQ=ucH>E6qToz|~(Z2xjDd3sjgpzd6U8nSB&spk+vR2ouES8N|C``oPWtD0D$8>Hy#hP%^q6pK^#L-NbLx6}OU3Tdk;!%?2mU4zZB&cU3K2k+cUft9OJIYrnwpwqa67T@A3Rmf&zL;2?7Z7x(TZgNmp9i&mE+T5d8qXfJDM=Av_0|uxoTybsjn{ol5dkmppeW%eir6AcdARk&+|9lOCtdE~FL~WwWbZ<7Vs<FTB7Yq`Ty_?%^4-#4*=TSgd9*lXcNIRARFj^=ulaYLP5nn!evAJ?vUQVa8WfyX9!}zNOjIG&3c&-_Wa{e?y{m4RZTg!39`Eb2tWIHq%B4{?3B_WEep38M}ZNGX!sQ=xpB`?>TZfx9;TXuT-DO{ai5d;PevYE?x)Mj8?<qpyeCn|;UxO5msbuJz&J30%~i8Nd~5ym4ioxD(9UBS-BO<mDvhG4dzFEaI6%PT8K>~z9v?B$t|Y{Ft(JCD|r(7n~t^a&;S;3teOdPCoSZKwQHlHvx7kWf?~f`6qA!0wp@lv&&0Cd@c?lMU_GzEBw}<9*#=6k$F30u-aOyRW!(>uz}sx0lu5zQ!(fBhiJ|+~(BA7=ikyk(P*loOa-l8Vx<x$U=z}c5jcQ$8UO;{FUXmdQDg23Ss{~guCunfxh~fSu5J<Q6&UaBs3#-?OGA)^MD^LMJm__1(5{5D2iwl4;)ZjSlECxQ6`>bS+{G^=kaY%YJopN{3P`&Yr9EbqD&HBVK`0NyxUs(qsz;cg%!%O^p>ZkZ1cASS6k<&-2}HO)2lqn%ZM@dyZ?wHm6UbbDo1<&wWVxZj)}VOHf$EYUXnPwF@C<;xIp#BwCN_cUnq(y5);tGPgG2(m(N#2^QloTmD9M0L^K_fiwhd5q47i&(FRO_DB^%9sIQRQC?Yp*YlKdgHiI^o)NrX0X$Z(L$;vP&CmQBiighqBlv)V_$pkigTZt5WKt8G@M8W5M<k`FxQa_?LeLNgp9ifaeBMzkL%ulg1ulp%hoUV7ba}?O`kX7loD!2dJ4wE6MgtZNAwLt;nPyief5{^Uykw_wlNsxJcG-ArvNRK3xFd5E5L<Er#GYlx8zySf6nHc~8Q5rYz$8@9wZK?mbE<#k|VL(pj=8mFWxRtmDLFQ7L!me|tUmb^Vu(8s6g<CxhsOfQv8Kd?Z0H;zj{@>UJ2RembeM?+jm@L3(`eW%9N!I$e<I$#WVw;{KNN!zCaZ;!;sW)Wp5bXH&gcOdAGBCytT!7Ay9<4Q>2W{e3R)hL<*2!a8jhpzoM@gNH9UwH<{ef^iZjj~H4dvzA?~Lv@PP3T_N46x8#dc*#bb<&X)U7)3vgahnNAN?#bD<{|D1L~!{Ubzcs3JB5CpI5cxHD(RjW*FF_%w;;)5P&yA(?RySK<~AskdPvdJFOKwTO^V0|LE_D$cX0$Hmdb1IptOBU^SgjGox`yR<-&IP`dRV5Oero&`Gwx=+QUJkL9alWJ|B1G}<DKUaOJa2rKSAJNjj9+MbTU1hx(xazN=xR@6U@MCG=>S#|tE;{-i8|$5Fw*hadIP;DG3uIlr-m-*|vU>#>{os=;5}7pY<22H^i-6Te;X{z6XjwfTt3MuwK+g}ovD=HO`lJ9suIv&W%PgrY$aPNCzKE^w&!N+$xURRZ2X>Vrl>BWd3yxTDL7s0^AxP1r7YS-57J>ki^Hq@&C}~Gw-kgka7q#89W?}+MJ}@r!3IQ-e58iXrWKBQd8+z}da?d;u^aLdSKmc@+H!_eHr&BdqWUJb|-eJx}%AIrM>e`tf#Fn~5oIZO<@S7d=wPhzX3uWN}RTAbR9R)Nfw5LrN(^Z)?Ncu@5)rnO~#5uL#80}$9BJ)@=kYlF<R?w3fMDWq?Ak|LtW_!c_RXv>WjiO+Nt$GIjNVtgoE%aOZN<-KD3|JHa?HYKq)@N-7Mv1WJM?!3{X;c_=u&eW4BYG3!>i((w2=<pnA(^+gLynZfj)S@Qgk{g?mYt?Z_Gdq1Y_T|xk-a%InLINLvO4TURyt4msf3(QrTU=(Pm~S>fYs5kK5{8oD4=puJH@C}kHX0wpTZ{RIEptNs0iS^e@wYsdgV=!ES6Dzrwo{7x@h!B5N2>-Tx~ahq=z8`ms+U8MMacF69HI7N5e7@a0gdy+@7G5q-IEf3&3?WdZqEw208)nhZsTk72IN(F)vOy0_(R^l3-BXUr6UM)FEEXUp@AXn9YbtH6`D*qJ}9}*97wRFmpkMx-x<1mK}42%f2z;vhPRTGR5=%e`DAXgG+~(A0S<$5<m$1=EJ+$g3uWnrl%Fhdcw!?Iz?t%VPhFIbEk=F0OQrdO~V%2?Iz{LKsUJ!asCap%0@^j^DRAN(b`#G%m8@%)0pzg<K3lLl-K#suk(|hm{-l9WEdul&9Eav{VA*_7>~y}(*-&l+vX9&2t6fUateCP{q-|4q><5>k~d1lqcUPb5G&Ozou$$X7%BAsCAZk1n{?(>v=Cmz<7Rs;QdM9}qVlEF;s!8>r|YT{38El0Z(wX-R5ZSXL5=KNbt4`9bVzVCa;4lO_C6>PB=8A~dL(D!)(z6jVPdxa!$`KxWFQzGk@+Si$hhZY;|3=@FwGn3X+Wz5KMO0DfsbC0(1J_gDW*$b>;OLHKUrWSA@Ng5|Gv-R?{}qg0r7QSBUKE#PF@n^AGpsL(Q-9`3T!1O>Y$B4dRXzGI*IwiS~JbSS+(fF&#(}59yKwOV8;|ohLQ^X(-P4$LlrFKc@7sC3KUujvteT=w<bwzG<bM^^-9+`RIJGor~7pet>rOy0#L6H$UG4Klm)WGkU>n}GhR-Y<gr@NC)guNB<2%dMX9kMWb7;Sw`q_cU1{AZ=qM8AgY?0kfpDu;kdXXu$~RO*u$)4ZT3~)y)1q60+;v4Vx#nd}-l`9|uyBGJ`{RtHz3;RX%;=(GWK*WY%ck^R44uJATA6(R&(mU~Q2PMTuRg-1a1{@DLg_&(rVyEFZKQi!tjbF^Il1Z@g{Pz_^tJ;FuLUg>(7)>ZsHx)Vh>8r}vS^bIkH<nA5LEg!YZXkE!;N!KH=0m0$wN~|SL(eVz<n({!h3<+r_fZvO4`IJK5Ro2t?7BIZ89a+3)5M|F_SJ5`VVRf)>*Q4k@>Wq@>`#((VH@BvR$JMb^WjjJHd_U-Kk9_mB?}!YYPR485M9S7jU`plnnT{$GYSX=t3xR0VB7L9~*6wYnCKV_)aEalpk8DZ(|kBeiJV>VRQv`axwz5=Q<V5mTmK>JRN14=nGIP=}ShVs>?O}o0aEi6Z?)pDh^n6y&kx?l|zc6ty3UnN{ji81*uY!M-z>h60Wn>n2k)qLeb!>Vnr0mN{JXrs<Eap8Sj4oLzVx4@N;oQWMn>)KusFRo(mKCL3SaOU<-=8!uCQZ5NgFj8iHzPTX|REEaS5(JIR;>8`c%jgMcP753--m9>P}lzwgmQtL46s!jK-p`ici|rX}P7WRP}il-tMg<lM~M++o1EDKwM!hZdb4!U3X?mJg3-EfH0K2`(ccNR$C78{kQqN}g^PrM1C_af;u?!1z-o>5%6GShUgdjWV4nnO80H^ba{py7Jf5dfaoVMes;VeSnjbfo-eHy%vdy?wwT$wTWy5h<a8)y|7*xm+idMz)a46o7)I);oDF^XcSVMiv50Aps=yxdOB@4?%=E{rlyq_7<y{pGb5T;rNHXRq!c5W-pUE77+@6BG<`KQYq%m0IZmWnya&0l=iu2Bn33n6KxNRps*ujR_rV+`TKJIIy(O}XhwqRi^Ba!fA7Q0WNY62)^3MqnGA;QB!~HaSP@Tqj?SMSw#x1ER^RL(F)^`=DEqdWW7p?N`^CpW{TVCp@?_^&uK49@KD<gQJ&BM1?Gj$3EQH=x@uV}u>$y>ov5FbiV>w3^HXS8!KeM1@VI_SX{@iZR0f>aiH1|>>dNt6g<E_@x(+6X2i;6jP%(NLm*M|G3tJY-V;WQ!;sBEu?g`X}3JMfo5Mo^RNng!VOA52`<9y%_)nKgfybm~y8zqEAZ0U7#MReF^PO>iHb8Jy#`2&PjxD^EY~yG<|>qu;D|VLo1>HFe~STfx6uik>Qc_VUj1P>cHc0Zuh-B+V7kzr1BZYg+j(Mc4j@n>g=&zsTe4F*?Zt%uWQwcFNtSEuLoDCHmKc_EKRr)e&fxg4MPm^886<xPA(A^6YUlf#)_UfSBKVHit1)*I3v3TiJ()VosPB2f4Cu&UHZ)Z!FmGBh(_2o+L@bF?9X&HN;fRcnH!<}R&PUv;_Wza2DqM@G-ZCX#jzQEhQhKtKBqwk&oesMH@Z?c%E=XWDANF@Kua|COI^_uhw*PcG1R^Zorf6HLR4Z@)(VajC`;ETL5hEZWlxl9w2miL5PKuGg)vU!N@5ap<K~dFVlF8HX<1EPy}j(yoB@sI9}kMkxJqHvTkIN>6~0FCa(T(@$ASi^t)lX2>4bp3+OT8j_N^9LDJR0VX{;$YH$)W%HqVDGQPWE^%>Qag2H9sG3j~$|r>Yo>f^1LPoH~wEL;5FX_j+spWy&#-?bECP6Zqw+efbtM!@vpteC<oqXt}s>QL1py1Y(&vb$semwEKVGJK#(wr~V<8k8A2z_qoD$28^!a^QePky3r-=O12cT+GLfnL^vb9)HjK22fX>N$qte$P-Cn|In#5l*qg#em&LZJ5~;*7tcWIV0=6E1S(1w}E<SsZOWtBepVZbr)waA0^;OK&kspPHQtvjzb0KAU;<V-)>pS#EI9Xi9Ptewu_UMY6lSg7&dtc0tQp*>U0KkPJ6n0M!nA?C|pJEoD^g0^im+D`j0w|XDg51d--W_J%=vz>!&|I37CFS@Q+rzI8PI0Zv-TN6xay543O(kb+_!wPlv&{M#AHc8mlw$bh_i1s4gPDl0;WTU)5`><zC`XTV28!nwFism6i4DJ_qk^f(J;`Mg@C3QO!bNRIE*_}3*hUvUFY`-`f`gPUx-(1{-IU+p`})K5bfGI2>O$3Xiz<U6a#<SjmOJx@?y+*Ppq`VXchidNjzXGE5bf}q$4q|{TMe=3utz>UdBwYEc|m|sbr&<(V^;Of^k!QbAHg@E_0YZjE#)z(V7!|juB0Fp*XbK--b@LzD1uzEJ#*(x#u)f068j!or10$wQ9tz{<ON8`aSa^IzUH$v58M%F{Kw5QbDUEwlEr9-p<8|~zet#I83pOXp=Z+Gw_16P-I*8IWw{qFkbM&b@hS@;DC(J^j=J*6^JX36W)`n&9#(}sLVUKt9CDFFP#Fpj`gABt?rSq-OR3NC2Xlw%b~l0rYTiDC6^p^xCVmsf48f^rcUp;cK;XoFX~PY1w#Z=~%jki<sbgebd(eLv2Rt6SeU8O8qLs?fO@+FZPHeJjU$Z%!mYsM>0HB|&7p-b6ub0Ox@HB){u_5t_0tgI^^l2zOx^Z3xh0+RbF{{*3d6ON|)&BCXNNcl1sW*NPw-|MB;^uwo8$V+qdV1gqHNbn<)E%a<)Y!pzGbLwp|3C?XIJ#jhKXsC>P#T7ESV6RhI<Hv{Tb0KEc?8XuS}-R|BGQ8nHw-#5SFu@^0O8^+D?#MaiZ*T<S`x-IAm*Aw52r2I0tQ+%IdPCSM?XRRj4W-Hg<H5u%Mb2*P%DH($R-G}hu&i08eB=*v<jJ1R}@b-I&Y2cVzbA7CO*ZMEZ+A1R7pH`68;EnlPAA`m6XRWw@L0Ab7gp0ww(^}d+ozsDX}W}^U_EJtm4%j<fd@^a|RQ+se_!`cl$RH!zqJ|Ps<D7bGPISx4p-ub-3Fd^4QnW-C>cRjQ_cVzjqm-)}KArd9BAt)%9H=fRLqXQsyHAKyUM?xcs3Ug?AjqMH~?4e9pUomO3H@1TJ$FONsKpfQfADi=BLqs>qB6i2jcf@YF}|KQZx>MAE}-z4Ylby>hnad|e!(saCU{v79<)#ESPsxrg2S<BiSE^nKCIQ6?p8JllWDsM{$$V?mgh{DgS3$tdF_C$QiEeWZPbH5iv5s4}lNU&t<<RboPx>_zTDV}7CXz7=I~AD2<~{Hby_)oPnGP>L@m#cCo_k8uG<c>_U)1k{Kro!Na<%_~;u=>RT@98mw@0o*8|mi5kCG7?c@lG>tIv;_b|P8Q{YJ*bwX3@93Xe~R#f0tpWE^7fzWdghua&D)m4Mr};qEiDF)ERS|>ym~O6ONwkDe5~QXp4fyE#-+5P1~ObSK2rKUk1XVm5&a3z704l90t75xHW95;dp6BkHUPjLFvEczK*7{N#ZL1{Nm0Gg4Mq%=p`+wE>v-LI%i)J-$pUyP=nNugLI`5rHwE~|AQVRI+Lo1dtU^WvI`@w#1Lq3u?NJ5g`(+@!XAys<Rh3l}(eV^eJ}mA2dKF_G#z~1Hzxf3wqPuZ~#r(AVxYRm?M+tSb3~P#CMcTvhVU1a`5$y^K+QNHZh~ywGSu85?$FNVWTe2DzPfyqbKq}8Or$gh$fk7nPqj5VWLXNlOLT8N*0ny;S9=Lt!m)~0I$!$a*k5QL}227B<xN*&ual51gQLk0QQc||>{H1+C#HKjjyAolG_F}uj9j_n!nRv=enxhNE*IS}wVIuv{R{yU8^oq0zaF6was#nUa8>06Skr4FQxZG<?<fi=}O$DTkDl=4snSNc9x#CTYOivD%(zfUsT4rMwYjXr3p+JzDN7u(I<omb9odDZYA2afQCrRr1qGvVYMfFQW|4!F~WihVX43BU0!e5hTJiR@rpg!d)F`eu?<BeJ);DBIfU!hNFZu{T_QF1BGD)vlzE)}wse^*!`>~Y?r1Ae3(ua-;7NqO@Z|95dK<Sk&OBbQAw(yP?ShHR$KtO^Ia^+nA`4l4M(WH?R-)GgZ|U_>C2YW=m;)Q|Xi92{~9{4i|=E-_I{`&5BUO6Hnza$XszLN$!9I<mA+e0)I~Ci}2{xKmchtTXts*oery2`zUIK-T&n=KTdgF-PNo3{MZLr?Jc)yKA#NI*198k?-@TDZT*wq^M~CgHpq4sFv}AxUOHI`{$}AxdU{fZLD)Q<>JJ~UUD|Lui3M;gM=b#5v3toY{;1MDdm8oEkOCHwAU!rBh*U=Q;LAi^`pdD9Gt*PRVcIwpZI)h4jn_(?&PD8YXA;}0{AuQyQN%wt~!OpQ%kF*aUlm0R9c1{zZ0m)4U;eg+KPI<?dn3k)Jf`j8WjL~KwroLM=(~gPvJ4BsNQF8FiJ1{7R3?P{M@GBD;S$G={ZVX$=MVi9*#VOT7A_Gq%l8J-aiUCw#&;eR9WkWuq$*xrC{H^LZ0P2Nkc<4>={;(-N~R`8LV(RO##EP2<_pnQrYnkM!z_!fftUvDtL+hGh6iFswko3epNG(GFxYaCS_gKAP#A9xoZfXJUPm!i!1we{LXH55rCj#;n3x<nh@-VE;LGd!|0=Gx<cU}a)*XuE*3iG8K-E&(mpI8(=1?!`nY}8&tnP#YZyX~UCS&(ti)NX#uK$VD^PNC36Ys^S&I#Zi5wbAFF?SpC~+JKkm;xsSc}tV+6SC>3jw{+Qgm;-n(=r!-0yKoR^=AJxDKP|+(OWY?Wu#JG19F_M=e|3kUi;u3zuZ0c$t-Di;BIvV~gkD&^lbNNyu)bNC};)1f^CI&2u`~r<-~9fdpN&r0FU_tvdDk0bb>}05!J^#jviXCVs_#nsXTf;9ZPe&5v>;Y%NU?63Q=NU<NZHcLKYkwAp{<+JB)Y+PB-3=5qGdD7k<^*SB&ZhuU|j*`-;2ycg}DTT&*d$RzkVi8X6SX?6q9`tAW-l?=>BO0BXG589*}`oBULoyarn(LSAL2~a;};Hf^U!};$Pu~{=gl(KMI2EY=suVk713H0AY@&=HkMPL)cJ?@w-(VKEM1%!3m0P!L)G|`&D#-ct=OYj6e+$oEgAmtGO<}Qym8HWcxG<>7ZK_hfj7^8~PcEJ4bzcHG?MD{QdJS=%4k2cvbQ#}=x_T(XI7OnzhJLEeoRN~|AVak$@=-zRNL^l<L=Zfj*KrG{H2fZemejW`i=66Rz1>(&=a^T715KIk_eQuBVoto$b+DnSiLQS&BHs2qQnHzjK6n5ym?^-$4?0^y?rNRTamJ4OMgQQVUX8;-kOi`U${bgv9DTEi2AiG`V%nTa|h8b_CAC;Q#{c{JQ8bp69Py`()gdGqjybjP@de~GVWn7m;XLO-4G?rj9A2?Xi+wZvPHn0eBG}EVo(H$Jce@QW~#KvP=fz`UrAmFs=pM}BRv}Nh>f=Ik;1q2DKd;mfXd_c8&@SFjV+-ih*gMCx-d_Tqkfn87V?mP2kKT*kJSQn4;Z68|jE9B~XJWOJpB7*`W=MJWn)>lW2Syk(9iCQy$Xo|9N1&tWvD4Im%JRig<e}<xtQPq{{7=5|fP*#L?L2kCT@I~7?mN(%{Ez1=&<7y;g)YhfpCXoQbvTlKX`6&GK?yXi1D!_<YGJ=j0Y0Dct@Av4jVbKy1(6Cn*h-`vxCPA(!|5umvWXKo54U|Qhj%i;@<4Y}<ELsi;t<p$XdA$v*Ix%C+0Uv42A&Rl(*>s~>ajb;A4)z)Ru}b!g#(Ev2=v=J%gJTrbPU^1z`%kf84XEN{R$@4K%KJEj9}7GTe)A(*qNF;c!1e1`xW0U2H`*PjB@Z>$_NpSPjcmk+R>8p$!i^6!bP5SJUk#A=BepPZ)@M~r$O;xWUj7q%r5c5&B6$p~N3`|-l5o%eLelR+^h~5fJ<<3`Lu?NHFE#idQ!TBeT7?{O2gkI4oubm}BZL<%<Io{^{#2|P^#hs`bl9vkU`_M_SSvb6U^cE;bXt`iExR!#zC!7iIhGbXs0u4nprWIEU)?wI*|gn=uQV4A%89?p8G>|t5@JiCYLfwLbSt7(Q4C#%Mq;NOR?l5!-l^-I8}uBp%S<o^8%#;ahG1?}Y;DStq?{DCY0o(c@ihd9L4M=<(Eq;lQ)J`!3~4tLGdfzd+{!A>01n%zcJ6ukYnRZW1RG^v)<V7b{9PyTlzduS*jVC@f7sR8l`sbde~n&BC(JO3<;W%QT!?%^F|aQ3RAFE(8*`+&zQ8@>w;CW`Q24MD0=`ndOK?)}ZCADnSh<*aYpMigKRs3<wmCFOK?gC8T43N^y=za;XBxCxh=aIo<Z(C$*4IS|Z(ii1;yK*UJWeQ(v5~{@RN@&a%?D8&0o@57<Xd=p@=Ky$SQ0y!#y_PKIKy-y9qA15j~*T??y;4B#pU00{@8TmlT08n73fhvn%CJ!+q^{p;tCJ3Z(>x#jbDMG<j4AuEELR8fK=u-Ag(M>x45XrbN@)-SWQ9}Bl#j027&Y=0E*O#ry#-~*Nj~WRP>+!it79Oi>Bzc{OQ*9TWNwp`3Vyp3~4nY_LgANC!{u#jI(CkS<i$lf{b{6;SHR^f04*N@t9bvHPMPu9H$nPMs$T@bA;4wYOfq`Cm|3Jd14jQf##$-4t4s@AGVv@ixJ3%u}+P#957l3(T^+&R;0iG)eIG(#)B)9AF>g+HP{JjMfETtG>0LZV&u<^r0!3iJ}ddlK;3v2?aX^S;EsWm+o687#-~WH`s+1H(INO{6CRgOpH4F*1T>p!4Q~8{mcVl-ah>Pwpx)m=*D6@VW0jvX-hIF(6e#EtNYSHV)DAY?6y2!)%wWs<bJXHe%ko&&OzynPmm{rEWdF!!yG=TP@`kTb@IwkZLf*m(Lt8<VZac(#aZKhewmmUQm%v)vfV%;ETgo|FceWV}iQDxk4b6bgJ8zu6<V#;}Jc2*rC<p_DLv!SnMG&fg?Ib&Sl=A4kn>yDJQ7W*7T9Y#Z=V@}#g^Xz$`9rr;F*VQD^)cn^7=mZP5mmg&n4IXjh{M$~<DCGZ@6nl&WMl2z_o$a%4XFsoYG76v4KmAk+X-!aw~ew-&TeWCrH7RF|4md@Tqo-Fe?&1U%?0>C=1hnI_OrYj158nPR8TsdEMsu`h7kXCA~;$J_cCJR<7z?fcOg3uB#xkz=@)yK)yCHyn`h!~j^=_Rf$LID1hWt+9{m6pvik-#O&zw(K{%0TN*7T^by#ia*lG|cQ$(ijjwzwAAK!Ys!a*$T$T?vA$u;jo&=51r_rM-c2PtiHeplRm$IS#G1nI3tXH+dWi!mFu=;SncvI%!CQwlptvUPzy3%LxbzrJxOXpFUcz}5<r+0#y{{(>)PJc0t~1#XM?(rDxR>)XI)VjM|}PAtqteX;!iM(`Zk<{6!E4K8~lf5{u)BdBNQ<T@cn%po>wr$qS(ylmtRqt`Tcc&uW#$&~^41AMNf<oRI0eb&G7M)d!wJb|C#o*><iSp<#PIE<NmAyr3kmLxGVoX8m749w+|e2P;3f^BbM8B7>tGm0UVRycje^in12xUkUr*5I#JG{a8{CWc98!622{q(5xH;2?(>+of>tNmJltY*;5YA^F-1=m&tSUj)mwg_b*z;j0a@jX)v|NR(aOi<CAzFRd;(e2(}y>%+kY4oz?FU55@sC-K2y7u>ErdaIlm8Z#<F-IC?McznlEZzO&1(OowU(h~+TGP7wIm<z&O+|=Gq7&@wAxgMDX@;}Hf2wpI;)uLI=UNLh?3mutyrbYQtheTC|tou$gBF2y-Kl#_UX1~S+@OD?M9d9Z2Bp3K{T>V^rJBc|NzD|*JMF<ws=<XD`JS3t&C@iG088O60FNa){I;{sCi4x%dl%DMOtAok#4XlG*U=|Fxb%yUpJ^LyEX0qo=xN(OIkLzOgR|+=+WYW&X3!j7S0jZIF&C>)%W;fdjEArWjrf&|w;5VxgsPd26<b*<5;l0@aX7o*aDk$`&_V8c9c|lvk^9f+HY4G<mvEqk-*ZE)<uK%kbxyx`iC@Z0b^pRb-*$U!_8GC=poVnH}!pJj?S+(Cj%h^j50=!mk@P4^^OFTU;0c1Bflg}e)rtEQJ9XnP%z*`&Hs_VG3KTw2xK4*4|TqC^JM^xcS>L_+o!a|LZ()~3;w~C-k$RFxioG!FOdT$YkKY8;rP<kZtK1&+pkzXvaZ}hHM5KAXy*FnZ@3rK?z456$n=8?-QCgHOG%Y#075~N=SUb$7d1%n<NG&G?z4jx)t2!35ox=1jLRm!}(3C<YZ*GHY2DmxbM4ZIXQs>$>ipH)WrGc)W6mSFUm7cEq`CfKwSU_e#0e4&iKj0dy(kPOh3FBbuKE)e75--~3d2eTb4@tP(O<^r5i!`faWvCaJ9%l_T;65-Ol5#kG8u{p;gU$BnRU5V=^cQeD$+NMz+Mb-X(??|Cj_Ie|$w@a8iR037KI5Vfx=6Lu}qyS^484je<V45kV7)U-BujrCF9Nsg!5^W<lHF!M>4=0}oJ}+Z?k_DWGP9t#DVFw?@moAq4FV~SQ0Y!yqW}MEpCr;AuF(b%OP-u7HdME(^_sxq}_4O_MEp1X09GD)|xsR#Cm>6+*WZx0~MV&thdnfgr41M8m8&odwgSt$xx0^SC0BUM@dxH3ql#$LM3Bzx6PXbZqoJYZbN9&9Kxs$pQM#E44pRe<ThMtJHrCNe^HmSF%0vEr$eh4Lpv%(GMKp4!Uc5093P*9V-70<9!$^N#`-wGe2Wt)0cd99u!z6a#E%#tx>PF48XuJ(@$V|ZS46BD$kYygdd&S$OsZ{WsWE~Zfi?)hFKh@!cQvVnVOjGrJDdfETVST$cBlL=}Z(7~@xq`f{#X3(17VatO2m@w}Z#Qal@L4+!Iy{q|^@R7Tm{@t+If-)I`C??weJqm7&KLn9G)gMi}PT%28I;kIn9u$aH=hzhUPLVTf<}pwP?|X4=*U?1Eapu#6;>#18c)|N`xAHPzQek~2{(!07GS{kqy9h=9lR2<3ajq9`OKv!INdR3;MVKhk2PB&%0$4r2*CfVgurRa;EI>jlpFR4bUFD}Tm_>M;{3W7Q&)6fU&NLabOxB)(ztA5LfJB^9sO%)YSYq`yu9Ez2UQDXn3$_}xGn(vHADm%7A;>%F;<yp8lb5sq<s~JCSsoKTQ+<Db=)m><)v<ZjZH#nT5}hWI-H97`z`3)^fNnVu{-kG7W0EHv?d!l&eEu)@bm)pU(NqynNQOHM2@4NSj`Y<$nXxd2-o4*QnwKDR*=b>b;)F*GG9JRujaR>?wP9gYS0?*-s6je4$_%_4k9%Xf6R$^eQ?8M3Mhm!b>K*9dU2Vb|{d7}jidlOGXy=oypigdS;g1*Tjh8Gw7R+bNA5x)1rp&{>+0!6I_1%16_k!7td!F$Ru5@%&LrjRsi~mbB;%gRm*?c`mfvjn@sqjN4vM&3lyz2?sa}=AjU65m=3c@VcUpiTC+ZzMj?k=!t{WZ>_zS*bmGW$lO7hz8;E$l8SRhYyd(z>D)X6#uq)q3%#34!npY2wE=R{W4(d??izo33p@lTse*5qEX2U_Di=iASS11_LOxt>X&m_*EQ?mtU!*CPU4kck^_LwD|w~#t3`bbG^Qv?sDwMJvI8JubMdb??*tJ{QA(3cHM2xSQ|m}z9Cv9jPpvq$_3xO!Mm}bxCuXBRh}XAg8SHT!;Akkte$}VWF<w81zecRRJnBd9z23Q$xQva1)!y2SOcwvvRdQ3RmL3h8iHjr9U#2}!f&vcaYP0`%ywY&j9K-l-3XQ*>i%xqq+-){`+>*8t0;;B5VX-sqnG_GQGx6l8XuMRjkHVP@^&Nj)Jfq8>68iI(7#?kzT*eog@S|&ZtIP%>k#EpUCLxV<y;bVhmZ{dImv4u#CiW$^3osHihOd%WZ&?)yyVwdbgPuRgyWwG_}X+4TKlFk)dkHWQZSV7O%?Tkh}3xJF6Yu?jWlh9YD>c;y><O{GYv3H&gwLy#qOsM8Y~Gd+4QHqz-rXx#GAjg;ipI)V+-Z*3=dEtX~=e4P%{@6rB%=rYVqA<UJO<>3G_C_s~zJpNTf_D$Qu|a9}_K7QJrIH-Snu)XCbAa*CIcI9Tm;st8E8Cq!UIx(O2DwrB!^`zHRVEGj+e~`O1JZ)d;s?q(UVPak(>APRO_(xenhI{D|<Y4E~XxnuMLe=~~tYToyVy=QX8X<d!uJ_!W(~#%pC`rx$0uw@T6~IA=;WDzMvCZS1$X3L5a?nYj(HN$&6CEvUWy*Pl7GhyCJVR?01yHKyOsw|LSENwu|aj0--q^^ik0zTT>t#=tfPf=!LG>Oi%lIC9*db`<&<Dw3f?qAg8wot;H&fw+Jq8$jRmq6v2H5|0*lgSw+f*X;S$S+92)nmYmBv&F@m*r^_$S7uBE;Vi%F*{e`{1N^?g!oFs;r;+O~a(4eLNjgAT>9^$pjV^jXa}`?cWSCil)>r7@OIHTym_c(E>cu5>QTbno+)5m(fq80_Xfz>msstVamoBv-2GjUvBoy$NL1lNyAZE3oY!7*jQf{cEro>@M3}RcL*EZ{<`*Yd2HWaAPpXs(Q5dqKP^KIN^cMcxhX!-#@AvPhj@iByw0PP4+e5Nk980Qv83_uKfd1wTevH>p?{L!9l0e(})Mi+KxMX}}OxAney3rDTsX}&PbOA%}2&-PFb0{w%S-#NYMzvS);*09Gc-Z&@Y`*2oig?Vdx7ZPDjPKdowb-)BfOj{C)rXbqBi0Bv&Pc7@Vgd<Zvz@!+YJGnr!0#tgVh7JKK${{JWMWX=wfhNG)g9d^j1_P6SZJ0(nmYj-L*%0k)20@WUi0JPW0Vi{=OdlkUbUV%=I96>MpC@!|8eBfSmiI0L)tU-I(kg)gArF81oQwP;Q8C9;k%FO6^7DG*lTPnh@zr4**lNEuLZz4AyAqA1mVDl~_r7rhHrfU~k%bHYK#a8A4(Xv-z<tF(PkraMpEH?)1cYKx6m0Bbs}x>Gk6~UKAQS-i&`Od*LEvLCs7$~x{;-#AOM0hUcV+omUqNoWDJ%kUULAofQi|3ks;h`L46z_|u1sE?)i;4P3LT!>=EYpRUMNL}hoEGKI6ZYKTYAZ8p=#6vOn_bjrA~}Bw5WO!okRyO%kG4;a1{IArfNk6a-|Ww2eu6I&I*h>^P;FN6>8JY8RT>{2XCl2wHjv^K+M@?LE}E>ATF;y)kcMlm{X&Zr=zj`P`9YGkTPq~&_X21fU3cLuE)G0VFWDBq0<~qrYWxa$@;s+q7w=m2$*TLCg<>jgeV{8D5OQ2QXEE70+GuVK#pM8WAH%F+SKD-j#|6F*8%4`(8rX_*l;eZxeGPB&3M|xxWhXY!lv6SZPC_pizMtcrf{i%lRQs~?H~fCUOy$k66Wux2Hf<Da_lkrqD(=}%y?BrxV*qsG9IPtb7Du$0Szt|h=hu|wL+QK*9XqXTw&tdoG%A$U7`cY(P+~Ks>!Eu;U!fJQHF$__#mgt1eY$y3|>FnpA8cbuW{+FkpKE5f&%MjL*Yh?#MDCJN*fF3swXoA2HM^g_mL131vS(ZD-}XJoZ3pVn3wU^0tel(dP9CmP6K-o6%VOcm&Zh>W!EcKdpjsLlDO7-nzBqDl((SRa%i}>mv{R$lGga(A?;+O@oR(>z44K2n91_2CgKEWC+bE=_cNh7?kvLu!8i5&^1G>5u=gyRakoET(uCX_u^`RxQ(H8pF%=2*AGd!HmfIk2iTWL}H0aI>0#ebUrOqS=Hcp*}Mk!Vt!r9`yW?>xcP(ON<T#2X*N)v)&f%x$nsDrny-P8(T+-62nxdnhOxHac6NJ7d7B%_nq`G8MsmWJa=qsH5SaB}DfUv(zgHYiXh2N2fm0-e1=Qb~)N2fo@_n#+qG$~^mVY;#qbiE8E3v%*0vXoixJ6Ig5jsNwRSOVTAzootG(H-d;O!b5G+DQLjWWT|^#(gS;|TJR-_+6aRx0-ykNkofLw?hE_1uA@NPa>lvyv&fj3<<PjCZy<<Uo|F!|Ej&*EE90t{el1tX1j5<J?RC>zkzXoP`&7{{gJztElKc;n6b-K`@|%;n*xi-g9g!~HM%TiIR{nw|TT5+fcpSwLf$W>KA`Pc~QK|h9{RN~e5?}@7LNQA_zxKRm0{09g{hK<|n@pEH5GT)H9ZFB&<+CgX8*9p00tkGL*aU^-N?9_eUNB*e7-)wr8dRdQW>7tT!!i+^Y!XNaaz-CS7`IR?7hNpw#3XbU&}TLvxZvutK|l&&$@e*3LuOGYqm%i#&s(SlstF5>|9VI=eEy+NENq-9?#wrA#6RnYW{fQlwTm~u+3g&z_zBE|mApU1yNith%v_?5+jT8;8S6k>?P}*s1v8eb8)Q;{c!G1K8L8HH8|b%gALrim5}*6sppC(tFPMrrlm_?O`aah1ePNkIOk;pWU}|WruPI2TQ?%E%jWwMtCevcGjrExQ2Hnd~8$ytL-IUOU(hO1gf_du^wAYXxi|CfxV5nyY8Jc+V@@b4upGPgx^%WC*c8SbYyQl7Ltq2I&t|>~0HXEoTLcr?>vefr0mutA-qzx%IoNWU8amYKtQ1&%|*sq&fc9&=KSfcWKB{5m+A^7t#f#|69B<CN7SYVl;@}vjVveT$`H8z?&7q{32^qxN;eSYCu%zOB2*Ay5Kw9_*F<fL2a97k8*6X?jXjm`Rve`$Kw0Pb{tn<)BBu?H8aWt+f_Mlp@~K>5A~r2cQ4D}m#+HG+<Aa|p;@{W7<JMP`!pwi5^NW}pB<qM?`&dou{Oj(mqA66S0pZL&*Hf(bmj2&{=;$Li7^8_N(2&3O;Z9r#>iQxRNdc#Tg$L{sCf3q+rfQSjxsY@?<7rVaCc4&5XObCtys<<vNvMm(!i{74OI7Q+y57Wj?fKHC)fr?jWLsJxdB@n4pFq?6|wf&w0g9gCjmEzVcFbQy$?ngo+CN~c7zRt&=CV(O6o#24saZ(OdUELE%@3;X4)=$9Cqcy})0_7g{s&1uFA>SsWrw9K#o;CC(N%dFYJ@o3E+%Qo(6L~|Ql;J5+}qA-k$1H!r%K$s%yV)(bXia|49?3LQAjdaQ!EGGQKhs=t8YQ0+qYvugN`G7oA+ff=!OqS}Vg62aR`pUZ<om&=EsFUdti7_(PeqU3xHHDT!Cjg0L#0<q;jd3kP9ijEw<hMd~$wL-)aNccw#i=brIR%!Fz-wZOC4{g#XySv!chU=Cd<{;H6Xkua0GxO(u}HLm+Ktlb8hp9pw!R0hoPu6=LC@6lmk>Sp=z?7%B#+cC;p?@{BtY$4yfWGRsj2KsFTdO_rxF!KZN*2<T(gd5wrYvF?l+T1YUC+@XXeyI0f4wp+gikrI{WBv5XDoEvlPBQ>}*6Ik4Z8(dd-5~F0RnPSm!O?88h2^8K{p*+rJb7=wfPVX}hu3fpcP4mXD3#R9HJfS$|2&eZh0{br$7rNXXP8IMCE%4?-0?vlZV+y&6-Jb#cs@>{K#)*fN{BY1xocBd%0Qs&k<WJhPP$lom_-Ij%&?vKDq*FP$F{A7rqIru&3NBH|QJQv-3e1k~_(_xvckoRyYrZq)>Zw47Ms=pjI_2sfb#lihZ3I@}nVS*e>!H6*R^%B#BxF<*O3MH~{>T|_qW?yVH>@(e-hqy6$%6AVMbG9=?;@}}B*x>|>{!Fs}*L!LNThyF&X$c)-TIr*gb1J~4NoA$tU<K$kLDjOp@{JEk^vs(R`G}B<%O=`uzLK&$oUUkKmBcz&fv`LLTDC+XUl@%sYgP#}DdfCTjHz->TtVaR5cAyh4Ad!*|0Av8-gv?Q>=9%yx8!=#|Q29ssH-r$9A;R5qODSb?>%B+T{Xc+!CD8CA0YL#J0m^v%EEBbH?`-~HLXRbmI^`L~KDIpg_h$=6GYpJon4A*Thc0Ue^+1*@hWf`#lC#QKCp%&G_7u$a!5vcz85j&jh6@#^4`PE_9&+#uDKob6IU7~I(1aW2KcjvejvS{q(rz}J7Tx8l3e;$&RkI%k8l{xlO{sFxMc6iRs4g<nuBToT5~=<G%tb~N^&~fdqTB3^R%3VKoUuK2#85+)DX%|9;~KXhiTn1r$>fO8^PGphsx)=vZlg^kZiqh5F>RPlpGs{F8JcbWJlYI%HBn_)uvzHu{6%EyY(z5?XM1Nmt~FKoxt0(+O#89Xj8(;>#-p&fg%$7O=A_pjQ*Dx09ZY@6Ubd&c)g~p1byMG5zqvxrzmjvQ4$EU4Tp+bNi!8Zxh+yI+@oIjc$qVGt2hU{b&3T{QUGo2BrXjs=l%PYVT1Q;tx|QFKwCn?xiBv(A3xXU$7FAQF%uFbcM>UqwlEFWfTiNS%$WYd8#WA};(6Hn1<61{iTXb(TGs@#vS9cq9R28-JZzdCmoz6+rHr?cr^DNXr?4syJ*{SKchR@t`l928`n|@AXr+d;)C$mFnuktnH!I?PcX-JhzibQa5aBw6J7aR)4#G<0YqGBBjAc5V;Lf-{dkwCI6%Y<cNQBe_578M>06iYw}6lYN=Ori(?p`_&_fW$>ax!4fUl)_L_1Z9JgG)O?u;Y2KO8rSXFVY_l7lK`TiXf9d`;D{s=$$@CKVdTenrVS?}qalH3#HSwfGGXB|V7X-i(?JsPNGkRZ!dxF;k9hZso$TR~1-mqh<!i0whzyp-KtkdW6{>|n3)L(XGFU=FQoAaHDQN@wc$}*^+B^vs1~dF(o~9|iwz4ua-lwR@*tooF*UId+Eu&Lhm^Ri*Kq_QWSz)L#kEsT=OusM}h#?C|go_r^;b|V{N#$LQLwe>Mx3h%$v70^T+#Ve=^SZM)UC%M&XMS|{GS-IY<s@0uxMR)Cmc7R?320z&?2!fES|s5DiSVBABx;B4imHpR@{3jR>)5fBKn<01>CLs%zy6Okr^TnvJTL2q4;tY5q^Zi3FlJ-8%hE-iY(Ye)(!NvOakD2~KiOkXS@z;nm#9+0bSOxGi}KOZI%O0g*<X64G>M@YqvGL7JbE9c&yG{o3e1#oyV}alQYM=KQP+$?@mUxoHb798|Iet7Q$2o-A#R*=cg6N~{LXzcBg;nh$V?aVWO*~6H+PD-5f)LezvPYU+e}pzdfHoD7SBm}QTO=hX)SkITf>FVs;t1xEwu``DuRKKglHluRV?f#OXk&~IvA#b;{kvM9f^NOwn;oxJTMy!<6z@m$#l0hZfC)Pc1B1dlzJ1T?>*)qj5xjL(o!YnE3$=2c$xB=V5VNP?fufdHd-Nlm@U->5(99#;zgIjWeS8tg^5QkVE8CpFwvMN5#*j-2x_1v-|%NDgWX-k(3?}ys8LjsUVT9ROT|T8buHbZ?7a@ZBiD3!YDy3`t5U=Hvvn--%k9}CBm%SkB)~|?RKs=}qYFVzqUU}CJ;-_T;poW-V~B=b&0>8u25Sk98mL6pTRI~WbR;8T01ym~N~FPXJRB5|l}z&k#DNJ>3DE=zqlKU>gftKeag+lLAOHb@(2S6@kN`8zZ|B>XyYEc<I{LhV`GPXlp{JxQ(^22TslR9Y9Xv?Tc<_?M*P0Nfk+h?HH57Z}up)i_e2*YGI|PAf`hB~yuZ>Qe2klBD?B&E)O6P|e<)%c2$p|5ikvs-S3d3m>F?whGxz*DH_7XQ*aM<8kc@=wsHxuU&T_+5`_@uM7viB8>+C_8Kk?$;)6WD}R8}+!H0QBzuQ<d);_Qa20RvY3Hvf6K3%6U<MPJL=T<)=-4S)}&Oh%}i^BNVaC+gc2HIm0rB^73<HlVhP!AJy!O*Ek{tv=VfI>bza~=RrzllH!ZMxtRlY>WjCaA}F9)Z~QT=?mc<UY~ZDD=MOij=`28_=3YFf_I5eF3YNNWt!W7W8wZn5#SnwFKSiKo?M<%%HpPH2=zf;X$v857mrNo4(I?P`EK_?)lM*m0wzcopN*F-bWN+<rtR<CId;F!Xy>Yp>vnYlsTYKSUZgVHszB}EWx)ABNIrZp&D?V$!QO+o|L(E@ar)gH-?b18?Dm5z*huoByWtWg-MaB`O90GPT$5h>&Qq8u9#=o3|EkKCr&LS_}5wzd(q+%!q1qkFL?qzxW{i<Fh+BHkF9q}LbY)7aTg#k2<c0rN)_5Rx_5qD0thhFXm(120#hk#84Jf7^zZhu9!<;V>7NOUw>T%Io$5CmE$fxM#^vw$rnRx^2zvReW3R*a7?6QN+3PyCNnw?&ypQ+uE9t?#SeiVb~LpTPcSXo5swzlio}xv|5-O&*Wddb{HH{R+kA8CtIK>x{fZBDS|*+&uHkcSy+Cdvldno@g7kubW!z^4TW^m^>FnFVMX)W{FSwlOQ!2vl#_mh~NP<eUNGpf{Tj3GQriLo~s*XgFcSsj*yp&X+`_puOAadkW1I<*RMg(fxN*3OWh<f*?gWJ8A#CMvcUgMc^k>X_uqC7#4kj8zAh{v%6lJP8MYPhx7+LTfISIOXoY8!x2i-F>%&sT=FrXMO|i9mkPv^fImHumJ(6ea9<J+de+>c}nuPRs<P4IWR!#eflk3C=2S>h&9UN$c+b0nMw3PgWLt3Al6=_$TWV|x@d!*1`=6O5?+!ml$+gxA32cLBNZt@K87DR*JA_aE3n`}zIOuEgD+*gue(c<O#5I;@tT9_4!Y7k1<K_j}Rka%4w0+hiZn~X2jtBeTX59nyuyyp~76~S2OHjJ4ah&x1vy1LmaH^Dp+dNzlV#|!63P3j=wXcXd7p2wwK$`@J%N_X+@X_9REctQTZG&Isjm#dQ`Rz=k2L<`O}X$qt(lE+i(zbt&m7+?tN8zC3s1fbfJJ}xKezYfJ9J!`%}QXs=1>l1Z&@A<9Ww<30@A4LI7lcR0*{5kFA!I+!QU^n59*xx}F5H?m+#ZYO$t5Y88S)RyyB}9j_2@zL&ZNzwS$kA0sQM;n2j@XF4SdT{22c(M2g~&z~(z=zd%lRs&3L`bc5-d`w?fOciD~c$^;>X7N#ao35M@YS=F+~g8xZC8<VLB+X!fi&+r16`vDu_0>AF0!-pw1D?SQ*V7_}Xj!<Hz;a0#IvkyI~l$;R1Yo0#nH6;6P{@fKY#u03TWJJLrre8jXVm($u{E(PL+d#$X;TWLV^{8<8?T9z@VHTE8E|L@q*J1uic4yaO!kr0)>6(OBlrB=LJug}2e6O;OXY{{{h<=c);$k%H8eB0ATtr+n2UBO|Lcp|<kPxg>wh75W0F#Vfi;rg^U07HXiIOL=T8Wql<y-3rYAgnl4-ZzlYoJ10E@on{LwMI{bT1A?Qsq}w=q^YrT_mI~r&yxo)5Pqzvar%HSX2zDVFDeq=(L!p53CJiAHzr&7i`wTlZC(*Hmh0i_+05IhQI^hWEWeN@}L<KcVLk(sjvV`#wiH;u+EHXw07cd8FX+coiW<q@J6PP#ARuk9J_TS)zg3=IR?jmVPDp7<1vs|(s4^RQ8!OoPB0Qim40HK||lo)W4TC5kAcFvU~1Qk39*Ejyuyo#navt|JOZm~+*ZMTbjBVoOw_f7n^gON81(mT0Fdkwe_|0zbCqHM9fsM-%cZO@zm=8rsn0kLL&Zvl3jhnr6+UcS9j?Vrm+fOHUF7Q@5x7<nF}oF5X#>dIrD8w1Q(`}X;QYIZmhW%B#eo@_<@#6<V$KAuLn8Ldix64r0G+^QM%0;-Zz0$L~OFZ$LqVKx4=xptltz#QsVZ2gC+4*Q2Af<OF^zrLhEx|g0RMSR}@=%oU&%HJnBlQt8<isk%QdW*)}ld(}k&F|6&`suF&geD07uOC~epJA^1dn1#d9+iq}3@=+lcdfq?Z?*kCy}n^2tz16H;XYoW_r+j4R&wB)R87z)6^Nl~BaqoaboBs4u>srA;S@*>Z1WrY{zGgJIM2y%2zV_H$%!pN`cO>VkxwfVY!H1=^i~^B)?Z9+3LvgI`M*mF+Bn#y#PoVpgfhJ%l-YSJA`}sdBY_4=(ykjxU9MtNh~skQdybZbJw)2!f?lCf?GzG?S%wsZ79l0?)*_dFOPT?KK^Lw2VAeHcL+au%lMc9BW)qtA!ZHIGg^*?zdto-G3gSxZEJE8p$M#%E=d{J<Rk}Wl9quM(0rsTq?(SZJ=|?2Oa$G%==l8Hg$!1>TsPyoM?DkKGa+wc;NHO;bocc2FBzTECRKC-o6(jGU6Hz&^Y&@^H?T!<D_jtWYH7_TrSOE=_i+7iskO5wt`^i5bGBkTRl9&g?<rL?^ldd`EDHbVLq#5Q%yOI{YOsKF72<36I2S4%GT{Ke?9><GQ`D-tHe&kdWs5u}wiP1civ0`h~xbByo4?`-5$Wm|C`FJ^XI#iY}?}ZVl6JYw5^$97c{OJN;$lPiwmoagRh(g0qkuA}m|DJoz_y0P*EHMz0dq=0Ql7O>xv6;WUtR}G%dngyRm)oTH06yfvyS2B(e%bXJUjIepvcI?z&xif0zoEkD&YzNw%bDd{4T7y<u&b`ic^IX9*omU|lnXIJL_&B-kg%?-*bH&v{WnTq%!%~zs=WY)Nk}`U)cYG&q``L80pwz~&_x1NtR{g~7&$B`i&qrsgE-?D2(wO$$gd~oKsI&fb4SS1=%V7jBd=%FH{{eyK?XL{5eOo6zM3EIu;Ydz2)SnP$CbfLyfoth)Hbi#A{gTDRC(=O-YV??8#qLkodvesnP&PV7$cA}dC--{YXD=91NqX``8X2~I^Era^z{Dq?Noby1Pm&=H#0uc$P|bORGT$^$VcK=ibvWSZQ58LaX$*wPK&x@fZ8yh&8)<N0joP;F7=s4vjwb^3HMCt=n`a5%ZyM_km-uNct-<WCc}Nw^BoRm>47@HR^bZ&`yP0?%aC=8|7N$*OA~2~rwAkJlYeQV<M&B|BE;Ae!~~J0-708$%0v|#TblMSst*hl(ak3Xp36+dk>zqOj<Omtme2-xK|B;a5*2+xP!^H^Go^&{(@;H~mHlRbGs*dk<ebG^mAg;|@uh*#6_v6$eOApL)BWRlN<*HW2WVFUyX6Iq>D(=a#pkHz)bX5mGGRU5EzKBAII_eon7dBsK1~*nXkJpJ=uQ~1Vz`{FJ#)3!s)FA>_j~yqmNTmYjKJS2CVXw@`LzrW?SXzc0t$>@9MM`<kl{4rHVAugl|%*&<gdcqhsR9Qms4NIjdBXRuYgZ|w_b-V%l+3(s55K}eOd0B*;P^WXOB?yp(|z~K{c+IUrVlvDYe)V_?1@_@z(bD;}M`QG4~^BmvbD_Yv`_<iyLYQNVBi8M@TbDw7_VS+YR^z6?4()EY}jjN?#o${1u34<W6NU4n7#-`Y$ho;Yn?I(bX8%&7~EZ<SZS17mLwQlolL!;yv7ADi*(1v1cEY4@VH%aeI8V0jB_oAviRbXyuXp6gKKiTQy;@&3bHaHVAzFZ0akJp{Il)14I6eTT@Q3g#g1-105KPgfHn(Pf28^Ip!0fZk}l6z+@Un+y3O#0`7JInGeg~Oo>8Rj+gDb4<RhwC?1XM<yE*Fs|f!|tN6Q8l*7R225tm}Zmu3|1=5j@+0z%?Gi|8}f^2f^u7IM5A5tu(;c6HgBm0xtDry=wp7J;f{DpB7bCd_*ooge;qOr608MK{hcvb&gNo3_XZRKWwVZ^?I<PQAx&xTp1OZi*JAyCCb>~pvh%&3hQ&})j4HsX`5D!ho+ZHC)<i4ZZ?UIO{^8*nn-yvynhJJ0_n>xz99n_2>Fr&Y!zlCmiXO+As#`4|$9{8gy@@k!}&O%4FOUHn@m6D50gThV8JAj%;DF+Sex9&X!c2lo%@-ucP>d}zemWooZk^>zOqcH}A9*%R6bhLF|GO?GF7QhgcDvPqKi8Q|cEmr~A^KIikGRlNc~1CVgEO%k-k*(z7xARctuDVWRpRj{G=DVqfyLNS}V2a`?3C15C->?I$6OiIlUWM{nX#Rx27jOc)rQ*O{I#=TS%%q>#TbNRC5T?zd7V|LFVN^d6w2rF9q;1!%jZQ`vD+a);CXMqjGAmW2v*JR_D!)ZKq3=hq|3AGpg@qcC4P&X<Dr&xkXkqT?MQ$e;kWQ4!~6Vt}APE#p9uFk6zAJ`%~T#-u<n4%-xIV`PX>V*M)!epU<DB>kO;iHz^q-=+%o+tZdR%UG&$3!=(6~OWrq3HcYLfWVfWJcOvPG6EE5N5H7Yk|mlLB9`IPjkx>{Lka02&bOzoBZFwlGw@8(vYq4atgei6q;xx+=LEfHC&e(gsV^SWtfy5v~T+8Guq6aaT_gsMGKC^6hh7p49)x{AqKVM06Z#6QUtUfBDI6Hn`uR!_OO!soKqV2LlL>1gGIhgTyOP-@c~CE8A$tMlHw;)KFOdgiQ>8ryUsL|sKkJlZ_2S}<-fcnyjmLE-B(YV<PLj2?*M!zFEN`E&)tAJ<=52qV7{i{<2lW<wQ0g)Mqhz$lne9p7NL8T1geh}JxeDe8XM{bqElba*YjUm{)a&iX^8s*J4We{5DYdX;v5nnw^N7I?+9tDktXfnJ55ao!6DLu@VV?&z8UUoXOKqqCg-{<3cqTft(LZZYxAY*1F7ZPg?wBl3t5O^1>IlvqCBYyu|us6Xo9}S>&#4|g=w!x@9|V?s1_~7%V$s|Mg?qee=ItvI^(_i8|$`cg2ca&MU5BBJf1bv<oNW-Q%4=1wAl)9Y9?+`iqvp!CI*Ly-ce<h?<lU}QA8QV4_RLDjH8WLZ;Uxyv@mn-U}|yC3V-A1H3T`TH2`OCfA-4@)LJ=!TWcYrru2*r?U=rZ%~3&j3d#*Nn>%Ae!J;xU;&=r3g>E~Y{Di8DKG>$8lw8l}<Pg(Z38N>06gsmWfW$2T@TN~P6ZHsBS~N*0NQx&0rA!(H?Mj8J+Cr;4{XfGzZpzI|n!;sHmQE6cMB2;2+4G~x{1)jAj4*~W=2a76W1CXH3<<u;2L{G%o2uAg{%&(`b+MT1sEd8?ByGvt5<bB+FY%6PCMU}@nnHQIKRgZ|K7)~Sc&N2HkdA!;$)M{;TvZkWm3I+>f2p5!$76y|5*E^M)d&q5DUKe6wT<8Bk*8)Zb6^QiXp<oHYcF2gM|jSitO_d`m>VFz85VI13Ca-XTCe_FG<i7)!rI*M3htCVT>{0BkJja3SQjWk0X_ld29ykx_%^!MmQro!fOuF{k|6<NQ}yu?)gg)<h8}&WT0DcF3ri=IV!T|eYDp}ltm|&5J(P;2Z0UE2v9x1=K1wYq4ZS+GH_1fw!a>dSYD=+K9*Uh>I@E7!91s)S#2itHjiu2fH&tTQ;+G*Djr1bBrH%Ug*N}z>A7jmyX0@&wMa!WSCtgeaEEm9s$Bwkd8@*9|6{t@LZeRf9%-8oXb`WyN$%j!xu?-w#=mV~bgn=v%itS2g+=h{3onjQa7EtC*+?1l$RL;Y-7tRBWCe7UvcLZ~;Gmm3v$c=1;qM&QD#Gm6^?>z`;Ku-iHXC4X&F&K2LMPgI7gZ@g%BRbvE%MY8xA8Lu9rZx*YZM*(=90k1Uy6lx^;Ga6~)?d1^`@t-P2$GdDtfsU#J)Kl_v=FB#MR&5*u8#GT4?ST?6C-e+>^<Th7ldN~te84>#u@d3)#~GHWeG#~KfGJqbgHdVl#AP>v2h-INT#1X>XKkgzRw;mG+BS*bE&vGUiq5JL3SUH1*-aza>+jvn&GV4bFmJ%Q{*~Zc3cU@7M$rfE~9^pA)^~s??Q(JQ<v!*r_vM>+O+pjQh6WPmxjdW1WX!Nvs8JICU4e6w4KGO1AG`B{tQQNG|llWtsN{oSdhTvJ!D563=Qc=^E|{v7z$r*bZj7LVPPbJsd~ae?amKqE51->!VJx@|4u+*qt66faA<`bNxRtk8O$#%D%hg!STP!wxRj`rM+m>mMzvyl`r<{<w{2&&f-OC#HXblXKbs>=Cd$@HgCzL2je9k{opg4xFFGm$&C<+cOX^hdtMIxB#Hd3xP-~tlni>W-+6=}{)sdP@0Pr6|@B`Nh%TGkchBwnu>MT*=cf6}Mj#=&T6evlp_6l}p8sf62k5opQx#qrMv*CA;nzfi=SY53WbY<-TI~Zdp`W14}mBZ~$N!N-1LvDiSVYIJCI{jhbE%GKqmqWh687`CymEQmq1mWnkPT^-o$c=dC!|iFVVg1!Ji#wYKAg0;|eMY+hwF;rr15TqCiUeVUyoxA<C?+>;AO{Y-1H`o(6RCF=7;;t27lpC?mFInu5(@BH2SzS2GQ<(SI%yle^QyAOdMXFA1%w5?p3~uc9w<382oh0{$wXA2+<m?XLkbhNH39`Wq6j$-_G7Sh+%(*ZepVl_I36$;!<Avbpi=^u5Pv<a3DR2|Tjt<GHA(`}c7vhOXKmu%foP^OHSRW^KK_ZM$+G>MvLkM}nB2dFC^~>_TwHq`1*o&HTrvZ|gq#yrm@xV1@B*ZiHQzrDyw%axgxhzzKdMTX=wo&g@m1x-v@(AIlD+=QcT8#e1iaT(!nvd@O<Z*nu(!9WT=OzTCv)xwNinEzKL4PL`vya{7JxeZsfxRe6(|XUshZwl4v_ZVL+8+gXI*bvRk<}J1|b&HMGtr<EZdU(Y8lpv`U!HWvVg@5#rnCcBY}vQS~3x65YZsC4OeV?<~f(hKyzSf{HqUTmolV^)!-OIo@bmH-dP49aiWZ2m?iT@Y9%j}k7ebdG<TdAah5HV#)XVrGc<mA89adM0dR9H*nt5I4!!n8Sux~&lmTH@8%7j&({zP@dlh9B*#|Kqe-Wpu4$JgZ>?%WZAz%fG9a$ZG>O`5jzX<YhB>P=(ioe-FPpC#UwXcD87K&U^p+FpOx;%l%tzcG87N9XmFP{2x9}$+2Zj4iH>9JYZy9uN~5R-kM{W~A0eD@lCRPes75gjf8?om^z5@HM0*|LJrKiD#wpGm6P2AInRbe6~VDjTPOuNzT@qVhJOq*(tByw_BjMusYDnQb7bC$OmZUbPE77`($;MvKHr%8O|&bWDznq->{SKQ~_jVx!A9ol4pMY8fb>e{iygwb*G6*ZT<zpyi_#TcCb3f!Dg>Ti3LB+=9(qQbT!^(kx)WWF4pD(*>lFmQxQ^wTjKNjO)Li`BH~s<`9_?t4N~YJV}7`KeTvAKv?B}neR7ZPd9}50;0BdL^Ma=1Ai)2`)|NTu&@V=pdAwDscf$jD_)q@t}h3ywWF~j^icg`Q3~<!4$gkNKgqB>f~j<uidNfTMIF<!l9A1t^p?Vt>rFLaHvy#CUORLgPW!honulA0{^$vmi|IMLQQ__FB_HpLQliONYdF(3!+CTgTLilJuQ0D}(bmg!!ZO>ZT6lmX0FhZKJ&qHyihtKPt+{Bn(o#_}(N+Urd%Llvc&8X9VD>koU<SN)U&eY@A2ox}DYk7fi<E(tY#j&4V@#!Uf-wJ{P0JAi3Q@x8yIa5Xy?e<x#`c9BbkUxUzadqHo@<Nk#>z@&L!IVi(X(gR#-yz-G_CtF!AMS$q6L7HCgO#+`AB#cD2TrGS3TPTC3=u;_Q>g}98ljRZknU?9dat~ME%zAml$){{i*-7A!Q?A*Hsd4uc*m1STqZS&CwSD-_3?G6LL??RrFi%&{05#*-t2r*f>#3Dk9heQYj)@&{a7U5kT%lgsKSF2vPrJT2^b`?jsN=0G%vuV5HHd<RQwvxf*gDs6*o!yju&6BA&tJ$Ar7__RWz9`RPJihcQ}MbyRb+IZAlB7+YJU{qvGMLTG&;D?u1+m(sR#hRJUNlyS;a{|jYI(T+6Rtb963f?e$$B8Go~0^&TV(GhR5kiEd@ilL2qH?-j^5j{Da-n14|MYwJ&j>I>$j}&S;Z(QzfK>FrQ<4|uVSU1}LNH--q9F`un@6?F+vLY-~<9{?tT`wnSk4zh<b>D{4jWEf`g*tBmB=JJxrn?w^UJB?X_U%xDU(m4%5S(Xp%e|d%eAF?vegH%UHr$iMPy;FZ$Vi`e0g!jo;})lb**3m+=&iZ5`i9mG@Nfz0kaP*(Rm_a9CM)FL*W|AU0Yb86v)6v;RDn3Aw8_#?A$q!Ty;Yb>GGW%VeKZVT(2!fPDX=WjxN+LHw&BQu^%jP)2=YV;)ZQf2fM;q!kL!Acpmt}ak1y0Vr%Gd@<BqyL3Rkm-&RSnkl!;ND<k{r{c?gm9D(7Hmn_{#+3CV0Tz;hCSOcb@UZ6z7H36Ei#p0i4Xn8x&<nzMR`HVQH9I-2@}#Nb`kfekMgoBKyq%E4WB>6UfPIUHX^DC7UaIC@=%lQXUzF(-wSm<MxHuwyUfyDXTh!6fR}B&QCrsW=q|_=zjGZ@2XcL}fqAqBtl$Ea$@+Ka+l)uc+HQQ%S0L+B0|vPYU{hEjF(+GkdGUn0SmJ94w=q@eCQkI{TB<g;@82^JnWfD%KBkYqHgCg2eztj#_K4-X^H>_g9hZ$mj1v4g+gzaA{$es(J3STSMru2vhCqCXu9C+kCu|>xfX|<ZM9Zd8$(jl-t?%P0g~W_-HSe8U=(wzdtXk9mYgfZ0&1mOglWQ#765%ZG4W}k%FetDapFNNaZfBq^p^5H`D-eRZyTUfPrx=v2d5F1zHUWgJOab=&blpBS~K|^m24fycq(91Pn5JR^W2Nd-yS74i3nJmmaaygo@5L9YW?{zj9Vt#1{pzNd_1gY}((Uy}8-mFpvj_Qbkr*2*1LX&|%WWfZ2pa;1Zt)eACxeB7ZpNx0#bo<$4Gs1Dco3#E{GZRiji_xPDqf{*T)URR^BYJqg)RPg$`jEiwk-e9{dNb#);d@JGyFcuF>)upLedF&B$>v2-kPT!O$CpML^cDS|!zobNu+E;nmmqcyX`=0(zVCs_ZmFsdC(awg(rQoW7*!(;ERx+YUfpp~&fP*7bXbwPB22j>A<_5rpD*+czVYG3|XgJtnt`7Te}S?xJW@OBkwM$?rpCTR!_iD&3*RKGsMVExqubY{EEV+pM_3S+4a6CE~Uhm#g)@8sYr^(7_}*GSJmA*xTHC0s+^lxJ_vo;1pv8aR>E_|UvjqhPKHvh~lSsL4>}4aUE~(w-xy${C5S)b5+cR;Q34x1yzHrP@joWhHbYTQsq9Q2!CKjK+Pmib(5dc~R{TjiZ@6r6fOlX#R$TWGF+A)=0DXa#m~lG6BZ)3+>}@MlA~G2b{IU$-dP&oPzI+7W)kQpB3&k%C^-pBgI|~_a6kCZwi?2H#Q>`>!=k`861Yr_caM4;d9@?h^riB6muXdja&EGi_DiWe8b8R7}+T#v!KrpGFKv4Mng==e6QyRGoqNUBM%C-Lp0ZjXrF;R-#_@nt>=kQ^7Ge?pZKe!0Vr)2TX4BEgQ{Tj@KXP@Wa9<}=y8ibmY9{p$>}$!cleJV{U#LeOSKT68(_jLGqGxj!i)&_Wu>cPvDDH;XTHIN>xI(nkkti#vkRAPpdR}!T$x#5_>J(9ccR~S-Sx+Yc)`=;)XCX*ozAw+?=nnt<?Usqt+rWQUXAjw=Pyqqq9dU4##8wrZx$%?ik4Z$r!}35N^ZUzB%CTnex%)|BHjw-6Jd#FbL%Q<IIz0Tjh4a7N_;@z0M2jWKo(<6RT7Plj6;|TkjCzTD?o)euQ?iE<$XOKF*lVMa0D*g@CGj%vs_O@JQbiV!HuVbxg4aBkvF&0N(|)i=Rv!$7Fovnk_nH&X9t>h+<G?8QpNh{gLi-|JqvpDVQpl09f-jbC<M=)9)W-odMSabMrSxwiPw|_=0HDa4VKD5=jWv@jD5r5M0f#lR_Hbog93%(XnjkmZWU?gI1@UcJt@9A&u}rLcW%lp+W@VJ*cyB0GZ0=4+SRNv6<JyU5)a!}1O1sF&0BxNGiFy44uRQIu{46Y*lh*yIn$0avm5D@A8mrcIIe2n00i39O;R+=EQ<{n8GyiOOR<)#%)O0B{MYU-#hqk}EjyL9v5~2$73D7!^m-OoN`O=@e@rwwblC^s6FQg1I$s;k5lHz1JxZxHmQaD!{eEroPcauzIW;ukru4}?G8pIUxPr@*P&RGGT*EvHxYu(1R%0^1<s4vp3g=<L^W|~DV8-#hzURC{lLG>GQinXLDV4h7`NQKwm0#<svsCQN8DvAU;|o_bfrL`+s#FWVn6E1ZI<qS7fXxH42t>pOtjKq0pV3V(YFuEYvqJ`G7bopjZo$XoL&%<r6x@-q3C$_ekx5AE;TUdn72fh?avk8@5^wT(b0Ut^m>tw98pI}oZs|c`M@AY>L;EA+1Kbgvbxw*KL3o-5&|-r61)&q|Y#?}@;|y<%!kQp*7?>O|@7UVviE^Zy88Q@b!QDQ0p6fox5@-2#qt7i)=15_R6X;)i{CenOkUI!_eCe}+$%`;BC`f-^CvFf5V^-HGlXt!dz)bN!PY%E6OZAt-lu&<|B^Dcj0<=VcsFtdy7_BO^tv$6*9rB@L9(D9phEiImApI0w=W8GrMFMjSV>1iIaW0NFMf$@v#z77hOB&!DQW5X+O+mNyImk#iQ0t|+3nj}fJ?NEUk^!T(7IZYMN*eK(5`n7HT&%R>9-W>`kE}sBXnW3d%@ngDONU>^7_I%b!njdSI>8W*DnhWQ3X-I|!Vr;!AjepH6w4|l6tsNad&`7?oalA~o*o(S$Q$J6;oVLyokPopOfNTAW<FgOgO;Av`kt*;<Td!Kc;D;`I1{O1g{io`P5T(`fOSBgq?7TL6!ak*#m|?9-cqkJ&i9LZ&hvm=Q_0#V#874YW>o3b^+SS$CCBKoacq8oY>{$jt2OXGBd!IfdulPqI&UM|62+>nD^$^j&=5aAz)?4dB75C0?iyG0Dq?vY4m!SBGjJu4s6q`gnCgM=<TCFi%jTwz^q_879iaECOnOz5I+s5sXBVwD2v|>;62`8^#1r5dejW-$BFSvD$s-!7<2pHb4T?p3%JgJghC!Es{oK)CyoZ>K<F(xX&?S#I5yo~)elExi7|D{LdrfFQ<Zkp!9sjN*Z*g7Hycc<Spi^yf9Md@flVe)RNzY}O;b{K((l%`u1B%fdwHP!l8LvA0NbW|hkEKOtFe5|x_?cc&B|(5eb;$9zE`(OF1>QRch5I_#%Wv1=&JY`4u}1Yhi$ajw#MZPN3MF}#GNibxi7WEUi(h910rf`eCSWxwWyUfZ(Z1#wnBP`We>i}M@s@A;36ZP#oPLhoKr3go^1ejrhItj~mn|@#@1%J#_(9sNXgxcM7dxdiXed4UQn=%Gu!5EQxV#rLU~6qM@=Dc8P`c9GUF!riT`DPnjI=5{f~>ZW=Hj(Dy=h!CGazrjKncMs182UV1p&qgB1a85a)BU${C$PXLul+Dj-41P9SQs84ZCd~h?-k$V*BNi$R>*qV6<BKvqgk=SiE<L&&V#1eyqTaJ@ih+D*z!y#hoBH8M-=Y)La3kIJ7h%lXC#9zyL)IOi5H(gYaF0jANvI%gHvjQLdE{fk?$YKj+%AZX{%jz2sl&tE7Oyp|C)z0Hgq+0CKg-nQd*970&nfcYjwmm2J@#r1V1s)JfC{oL6UY9`e4IivXfutz1S9qSGY|#D>!USGQM%j61}C@A`R+$;y0!ZbR}3c+Hg-ln=2~r5;}d5>sM-|1H*qhaNvccHeo5w*6S+3Ey|Hcz7_tu<R!wDjXCtCL}nD5Vo0P4TR7!=;WJio&%06IM6_zjt0UQ&I&Xva2?}K196;=2UkvJTe+p#PR;_ZiVl^NxPy+qXuGIwnV`e@M!wScuxpVRId&#bVF-qlX8ctX43&7Ud-TWfb$xPX#qWIYO64J4g8SJZu_SyOd7qU1k&nLNAEji?wopBTgtbVi<UIAii0Y0iaIv`pVfZNjSAKm`in<OK$z2xS(%;`-)&m8KP{>`M@5ipXuI9!6`R)F9mfg;0nZOHN9P+dF>HnG@Y?JE5nj=B3IY1vizyS7xl3JOQnV;PgbX?|gba#h#+TE0PwfVaua5!4dJosix{k@K+WsT$c@VwGT=CW^DL30M4Q=77rrWxFPHw|NaLv#MWI+qchWf1n1`iNof4z8l~wTv-_W%j^4({ccQv0v14j4qDj=;-@KGZEnI`pwsiUq?^@p)mAEvp?D2ppWkQ(ZNy6Bm6^9b|dL|9YBgpO-TyG_CMvISKH)w-Zo^#wvAU`+?Vj?msO|62x}Rxb{koCqdQ(TQsd2pWf-PW+iV!nYK=DRbV!DePyiy?sy4{k5{%yQK&>1xc4z%yo;kYSBX>4ga+Hll7o~@JS#u5oOLr$rnLIOrv{z9RH6`jrademN-B$E^v0M}nHWp&^R&CYRw5?XRYC|am!7mKG4%Hq2qLc&#ONCkP$5QUnq#4;twVTs+a}|%Os03SQO;7-HFaR7hJRT6r1oB`wOTtj?J9ME%laC+>5{1lx!Z>J%qZtyS8HykxfdS))fXy}qECXW%e?Ogwi=b7!{|-WEf@GdJ{?ocoQjRF(pC7AXj-Ctx6YBwu?{HBbn23}CU>-uR^V~<0SC$>GxF2@z<*MX^4W-czA*SFUgkg23#&a5Coolf9IfCr0qG2i4CIxdNtM+c_7$UcX#hByAtKPX4MNB7^EXGNCwLH=c@hRe1KD)B=3!e!Vj127V2t;qwcyG)W@=-Z1Js98VczARdF~mD6XC>UR<77LPy$V3qFy#tqCr!czwSeMB^E4rrEXx(MX@k47Fo(0+>I^!VhYv3v@xO0!h@vJ2it6;1v$N}!lBFB|7XM|$a9}vXBv64wIzGrn2f65%sJC#`N~q8NdD)?z2I0(*eB^#s6~rZKwv!vIGkCV>CW8MJLN_Alil+s~l`*Y*ZPF*%{jz~1kBl4{u)8&!9gLl_MpOg;!$a9s0SypO^ToWQbRD+uN)>-<fTxp(qGC~g;HmyZB1)hX_6H}cuJn)5p(;v%MFt%4gRRV*Owbosm{YW_8L;1smC^T<Pxm-Qb=QPB#V6&~8Qgs$SSHp7KD~B>aXBW(&cK%r2_X#{W|eOzIk*Q6<WdMIz+EYEERNX!X>qB|D^b4#;B0^x!JHmu%1Zv^dNCR9H!;9gfTtZdKS5H1PmQG=hcIO}ja**-hcrN}L3Ggk6S%HuCPCD!5>PR-BTrBn0}@DXE@KB7HK%w<9;Vbf`>=?qXRwedEkIX3Bn`T>1^?K-xM(B~>MM9|m8>OB3n&R|HW*@>(}clx&F!`m_hclQ8XxF*dx|7;$GwzT2umc_!Ek8m1n~zTKq?k|jVg8;I6$2;QwC2|mrA&eU&cO!dbc60i$|hYm=1WL;AxLb=I2<gOOm0;3U_1k-{m1o?T7SvnptEO8U*IhlV11eIG-XzXm>Y5%|Hk_VKzY(K4vK7W??c5cAEHP?w_cy+*?C`-f@;+w1Z0-4fC({IO$j!HRXgYlMp=umX7EXvdH{J+Y2C}HOb}$bN{-Hcm@zKj%zQ}br6gw>7zq>W>j5^77^ADAVna~Bx755r8U=VXD%r|6``xbxFMqlMf2Ez3lf9^_I(dM|NiYVAGBy&MN&%+Hhg`&p>44MtP(0JmP<s~oKhQ?(w8fX*G;|{2T~dHmD9jon{_!si5`@q83e5g2OYpaT%p^CR@PQXPS?tBOCB@xg<bJ6ePoIFl!uu8(t=rW;=^V_V)qA7`gPcqM!<H8W=Ql1V<L?7OzlRa=vx97!9}qKDnIiGdM}bdFJjy9!mUVys%tRxUJx@K7t^!!+dV|<V8r|%;dI`)?}=mLp2N+5$C;g}$V)+TbbEIWvSljVO3Ovfb&TdwDd!*ocvd=dWH+}xS~b`(><xQzG}5#t(^4!SRD*mTA{av2u|u%4z~C3_%pnBDA}TcHn#Y}t&!4QgzyJA-=Sr0@vGIPSTWEx_jnLe15}##q4?RfWl=mj~(ZB`mW_p&d9s_9KDNU+(mLKynKV95p!JEQAgWKQxltx6O7x~9l71`_TkcVTKbpf`Tfv;nNeGguZbD9{`Z<hWN8<NAD{q_=xD3<Sy@C%h#o0|Bveu4<o9HcV_6OnxOi|&{R+cR4vq#xPHlOV|2?WfsAE|8Cg+p8${hYoldFol7pmRh(VcmQ1370br&5RbLB7zC8lVkV6TrRC^4f8AoZs&KLXv%x3Tr+sxL-G=~e+B)z94PY{k#~8Pzha>b<2eLo5((_Q}x=LY!jD=Gs=z4%tzm_)*3|LNP6DUmQEKj_qR~PusoOWHB3CX~A9x|j8_iU3@iYPY~+hf!-=QOt{Jl~4nZ&QBrZkqH4TYW@1j8G^UlC0mEo#Z28YZlqOk?rsc_HeDWY56WT;U4D_lSga=a94z+9Qu%WX|O&9G#;TiigHSeBl<Jp%)pI>g@iUEA4Q3WJc|U+@Kz{lrcei}S~%2!thOln1z{wx<}p-9Cg?UGSp`@TO~6eV;AG#RoldnVp&epO_y*0T0R0)7YS&dZsP02jer|GR*x0!hq(id_M?N086(d&HQ@IsR;a~G~cztxK7>6oK*$2%%%o3$wG&bd}PJi8ya$+CUWnfs2E3;ggA8B*~FX22#g?zIYUq60;z3&3dL;{bt^>N_4Vnpx?FA_Z`$SH#!!BP3qAn*xdwU(e%v<KkcfX!$p`n}bL*>>p6`U+@=2_o&g;8~8F9|?>Qm<>BAYA27!8Vb$XbpyX0=$Ub(|GS;Fo+Aw&CR{8=5h57lg$Z}7L1Dt#B6FMZpy6`;@ME7gtmROHrjRMtke12iyopx6%`zeo?)|aC4GbM5pdv>lYQj){5Qs|A)(2}{s3pRs^_Sucd-|2Im!yGM=`O}foY9LXgqX!%1#!!Z+6mE?NbN$meFP+$xsvkyM)LgL6)FD`Hq7nI)NW4a(W>sV$-?}=laD@94gD}Vnd3MLHCMw|4sdt&+sZro+bbpM?<}nJ@D96^v-VJvDk>U-K~&YqY%iN0^}IzKtO5VZRTNMg0tJYh8r1epEbtK5K6-zMr+(g2?nk(aG=hNm%y4ti46yJ6K$h2GK2cn6&EyV&ehl;jfy7#O69530In4mcQY5k>@5kK*<$$crNm>K_B&x0)ez4Rj!xh@99?QsRKP8g5=EFjT8*cKmsvPJ-&mh<X3q;!-ENT#FwKO7UUQ*>`k!}^ApOrvq!A;}E5W!fq;pc|8nCFJdgj5a%pAiK)6p(7-uns7AdfPM8jZP;C%&DAwsm0g|{Sq!`I+EZRLdCwJ^@5v`rOv+XGPZ6u9k~;j0i@Hu%+r(GOI|~OaM64Nd<Wn!bQ~KxONla7mH<aG0&!BnkaL1eIT%3VtdNftEw^s^zY}1NjUk>Ycxc0|GVD7FaNYSdk9@}A>DK5raQ{mC@Lt=G@G&R*j1ROIuwpRJ5R9h`%huY{fCO^oVWghF6A$7$%WYz|Mi!TT{?*jdlmzbh#NiCQnzjWdvXgxDd|adVwbN@GJE}DY9%!|upD9~=9p7{HH0T!kp@Mj(;E)WIg#ZEQco%F^PVV&_pxaVfoBuzBdL}kOkCiy~DjBPXi$iYX9STlZfP;v6T@b}mgf&tyS&gv$*)4hE!FI~v!jMU473Ox6)mkl06)xs%8nr+O%yC^~nXABs#qEh=ED(kRHGn}T<t0^?wy9~joI?KkbIfdmD>lx*a%&)+SmS*?lRe@qnfnF3Xz!KBK?d{;hTHOm2$lgd+r0pS?8}7FRk3u?Tqz$oN$6a9hcmnLb&@x@*3pZ110lCs_}+l_nbKhTT2hAr5C#D<G5HnnIUK>a*-__i(L2xs2k8*zi)Cu#7&dPpMb2FeBVay8;Q|OoEqOLBV;m3Sg}8(&6F356R^{M>olf~3$0PftWH~wOpJd);H|)ktC)J7{sLHF&q;cqL_hQ!fgt+Vv@>CC2)dG}Kfxxfa80m~OmPACpT|d664Eq_8H8^`|K$yKONxHUkFA;&Aq29Zk?U_`NshD?QQePuNeV{M~2=@m9FlkLU%?uUG52<HlHfo9#P))Uu24GY{wLRIYpgI61_kaxVH{IhidNjWI@JexqfkkiGclA?6t)G-tSc2CR-8tqcQ&uEyzz+SifZ?_ckBx`Q_U2_tYi`Sb6R>eHpB;_c<N5cy5yHf{JbkKP?53sx%&%_AN$o>NxaB_Dx^-ep2y`S5xeKqOEW30I9R@J}C`%TRQh`m0DR)3>X$GXy|BEaBY69gB?gdv#kw(!wbh<d!Nj*FQ$$itJ*-@*U^J2t1LAu)z%IR@16rG=q?j_$oPE2On_y}0SPP^(j(39|52(FR!1eLr0hOOc4$j-2S9uao4r$NrBn^2Y}SlFZ0E93+X9j;-M-@9*omjFo?X%w%#<PJrUYPlT5UE81r*TS$>Q2e1qluRU6f(omZ5J#Js1KcTO+&>p1f&Q}BWx~KoTca7})rGU%&eJ_W@7m{QYDcljv)V?61#20A%H0{U`Vj`7Aoc+9X!o-=?XFo^)!`ZwWsD^sjf5sr*7tb5Vj$VW86Tu#d4vk+Yv9TX?-{rSLQ)&oNMQ!?TO)TAc*rswrPmz0C1lsiN76b4j{G}6$Q&;?>y}CxH%E~=QrNtNPHsCoD!x$AN(#+nF*D-#IFV=93J4j{hb6p62y%VegHdbW4BRjS-SOKC6TV<=!|j2K&_nk(4C=Xc_dDEu>dQG!@>O4lTAxofa#UJ&sPAUP>4yqzDe$FArx4*sB2^IACaYK!8Zn_gPny%(ixal$5^P5-jlz&bJ8l;uRx8ylL#%0W(y5cBM1p@F&b@8k@xakFyz~PIJ`iBne|#MjKM@!$N2xv5B&~uq5sWnXWNPyqI-?y5_YVUB5BM|5#N|PCvGK-Yp+dvYc8i^;!UhEI^zG=xAQgJ8LbLfFxz&p>!mgQdM&#rlu;wZCe^L4vrtGKD1}-Ab^s4_T&zaUqQf4p>Yn*0KnC?j|CKX;VnL{~+3^{e!%pG+Tm~`H~0?ir8#>M4Vhc9w?MioWQ!(0<Lk}sup18u~I;<RkSeb60?;D)W$fP#sJ(&6+s7r7C>AbdNpN!CH9+&t;sb(@2SC>1s5M1oMG{bbvVVZlC;>BoYwCvsJ%6SoDq{qm-sSitm{(k?<Qm>Cau_0I5!^Pxu2Q`fv;c@f|r1<P}yIKR;?^17BvY!-Um8~$ZpcS;ndaQ64GAheRSZ%J!8r|(;G+trN=;8o-s<YM|o47JQ|i@^h$1<q&m*?>JIj+%sFnq+}3vQUpYZnIq47&qhZmag^{Egz6axk}NKT^V1ow2WnVL?QxCG<o%01w{91#Hlu{-TFajQ6pqjl;!jr<b%5LLptJg@W`urI52S*+<%RC-3ZN=s`#@&ZYVHhCT4(hJj7ueHqCsPr)ziyp&*VG<mgpWmH&r=)6bd;vD|T)m(T_T1DQt`g=d8B3zdO2^Av82v8@BbJmU_5+R3y#)_w8YgVOpg*v+UyRKXjj<0Pqz?;LI#$bA6gAILi?@^m!$y1fHSS11oy?yMz~z=g2tpfiuYsixhn9&>$}lxWzscO`$?Pg#l&P(8ZvrxBtDaMt4jJ^-<%n!j}q;9sOeY?{>bkS8(67Y_z}LO954;kg_j4HynEciNKCV-ujqh}IFc?z-AIDq7~UR68+ApVQMMqufnjP}2m0pFo1cbjSp^Ez%~U%Q8peQ%<YQ$4$UO;IfLytOg5E31c1~;z;cxyo_0d+MOhxn}CuC-o=%iUUY&;>ZlgTCKg#VAUy&`UjaR61<H;^$2gQ|k%?NfoC8&C5wugNnE`H0Sd77Z)(H1FpK{{sF0^A708u?uqf@?=On{2OfDB#0S-j-5jXhog&Ar#swUB0*2I!W!Z^<N;)>3vnFIOcD3h+TAYn{x!!wW5fFxrnrxzp#GW#RHU7_p%WXdttmJ})%Jxd_FAId!{^Il2wpN_^4475lo_vf#{xgv=olJj^<g8&NY<*!iCvmy2PRg5)9$#YJJ=8S?EPm4Dfc%q-=B>KZMLI$;pPe#4B%xGCXO38WJv;Qn)*)x*c1;P8|J|LDSDopkO#S&hrx)$NH~DOY6FE1K@eNBx#Bpg!iV9j?8)kmzAKrz4DEZ9MY*xW)s{SI%>TAZ)o$jQUh7cd>OVr?K-pFaaQo{1*&p=VuX4Nm%MHq^5?b%j2M`4&D#!lYTSFS(*j@NUU3O){`E>#Z?&>J1Bo*UwyzyFN=GF7~me``34b@oDyEX;oNf-{g*;DGj#X?=(h9U4r0g(_l&^#FyhOH8>csrk^a_`-g4b0j*n7_kQxELn!mrN>{hX=l$=!`?3`Vy!r0ttUZbsvzQ7e)l7f?x&*=Y7iiUA^n>-Ja4~h5c8yD29CAC^KPhBietN2gn{!~BX1)RjFMRit?f<4|=o_+Y-$Z`<KGsQ$J6D5}A_+eP=jp1Rq<0Fq=PPXF<TnD4eIq(Lml-&|nf~$raHl<K!h4%Z<gg&R|va?065X0fHEwv=>>oUvlD_p_)VQ*~L<yvkzt`1{&r7rJ7=c23gb?8FsaTUP_>f;iumPdLZH@-y7Kc+n*QFOV8aI#V2jXM9T4io~-w$C$Mf_&MRtX4e8jv~G`#RuJq8#&_MR+*k6-TI~gzxH=^Cpf3W9}FmGNo@9)aDTX@XN8(R?m*gEz5E6u?QvA0e$-Yt?r^L#uy<-Y=E@Oa1H*F#aCNaizPZ=~3U{Ky;+)PCE+Ix%BM<xp!mAFZ7Y?(~1m_lr(Whx+I4MOeL}BgGJh3O5&OG3Szs$$9dZryf+7bU|>Kz5LBgNBpsg9O*j)hr2>#-)|gS=)0xzezB@dekOSX|Q*6nT9ve$*1~0uxi)tSsOZ1OZ53_x@gLW?XU#8CdGOmmHJ0n!j+I(s43^sQCNMmVc7DBl%K^>;&xyahu-?C>*Mr5fieLi;k3%2siidOilr&d6Wz7`mXC)lcPLjN4f4<okN;p>Kbu}INF&*He$du&D^$}o@k&K98Z7#BrUMbURF}5r4R@7Ppxf@<5g&8?gV>xSB|Aw9>sFclwcT3lOTd7xHaFj@F6j<M>aTNj7Rc>#b$VTqNs|my>ve3=D6MaquD9y7R_114R}HFBn$UOKAKceLY!yXAk+vIzdN6cj*vmVd~)-mZ(~`MD5-B0{dlkZ^cKJiYgjSL;Y$@xLO)GDzn5aP`;%gyWgspkcDy1$mIM2N+oc$3*f<vPlo6`{bHeKas5x-9%j2jM)O|}JW(|J_1=Lv12L?ZHc2N@NW|@LfP+S{lt1YE3NKa|)=-6C5cI~iSYERTgrE*WxBH&*iueRdMZoRJAHqm@Z<5dT_R9wd!qtvvqzy&7c;U2GSbHKFjYB?qW;29~dX;Z+P+bY-;8`ERDk~|Hhi0Vy{FsR^*r6D+nxxmd9NOc8la;j8XU>zDj@=cA6$dLVY&@4$>H>lJ7C}SwKPBJiptATjQUp)p?p^P|?#hSRmgxkcw?6-sZX~Zot77(PFP2^%s(|-i5nw@VF*qcH;*s&N8gUk+$h_8D<GJU9tJxccrgr-X81uuq5GTOGJ2;qu-G9bvwAeY{@viq~a<N8noHtjQ2Qm<!f7vdMw1YqG3amaV8_=Lj0!3Cbfw%AZ|0trv;{@Rw$%G>xA7Phk9w{X~`12E)AUZLAjBvHsVi^Cl15I3W!%Xg%3CL^jA=o@cnkaV)XSC<`ZfH6+>GV~?OHX8{0$?^=PvEF5<XLH0@!b36XH%8=m8)}W=6^5}}10Kvb>nyph8ov}!=Xy+&RqUwIu#?CQIrPAx3XNnaH<<W?^Zh~sStyIqpVkq}TRx<+Ag|g>wH^cQNvnRQ-}`6snb#0iU}GJw94jb5w?^AuXa^;mW%Xa&?%jaUJ$Sgf4|sYJ1RZMG)tAzlf$(4OaZmvmn`1~fiFydAx97D7$WQQ<4bGo1E&1?VBLfw#;4LVksCoeKjyC&pDLk4}=~GJ0bY`o``w<>sFJm;o-$*Q;X0K|kcYE<QfSA6~&z(=2-QEWDvoORWrC>;10W}(wTjI4?@_&u3&2X$SO)N~H`d#h@AApN>#2r@qz-OS?(MduNZz#;11~|@5!UqXWp1m<^XArO7+O3<N^F>uuEahI2OeJN?eYsp#7)@>0h`pcoF()p6$86O@xW--Fq?t_cvjt!0L0AI>iG~mwe#AbN|0LRj{|rq`C*rtvTnbo0BAr0*U<olZ2wFPIw+N1I5zsKQvyF0iq2?XL8X&q$CTHn|pFW=d%<qIiyZ+R!Fe5!24`74klEB8_$)npqP{g)-H<2ZN>gQ(x^4a$W2L<(j7xOF;`53`Omv1TtGUoDQk8H><CU@$onIRg+qkOU-aty%~U2)T+75`??(3ETP@i0c0R5c;4hhQ=jr)r=%;@b7zKzu8o;;|bQ?0@Ah6MymxGO~Bn>t;3a4O(LF+u`4=f04GzLKd0Id}vP}{7*GAPwW!O?J)j9odE;a`Uq6SsJBaRjS2}Gz_#->FwPP+iG?oM_LuDL6y?zrjUf1btqY<JRY}>=6nd8}A<+ZbX34T60`cERs=uIJan%cR`)9Ow!3LZ>KXRNb{sPi5fC(^$TAo@wKq_u3VnhPMy%<_oNDUFXUUEKfx`1D2)0w5F_VK0^;>kcxG%E4I&n5hX;DG>&;u@?OEjuwDz${PDr+xA=TmH;5_hs6JMn+Dg{r?p{Ih|$20~&N_ws2Uj<_Z4NzhbOG0G4z5JwOV&V>e^)g!8sBfzNQm8+J&gW(u>9%FNBZ20gwC8~VRc{EnM<AT%ip==*2CWpv>opYuQ}wvl9mqNm|b;lyu56Iaa0$qGpTATGn;pFb;VhKlIy?ITH3VFZPwQ4+GqEW@G^^Ad7U<7{MmAHd@KT7m@>@0%3P0l#sys{sk69=<rnZPBnI?-j-oQGsKCzZ8zv>>NI0F+Ck<&lDL(B@$fE%0BYT3`Q-&ctsnXegRrL({7#gaHkKEbd66_?8>edSHj;#j6biB+56AD7>KTAd_|K<&x`yE&jOfg5l%PZJml_@a`%@?{idE)2t#-<D(|C1D?tdq2xrNk(@#HuIPP#wZ)aln5F^D6=zAK_6Ae_7RrWx@3u#jr1o>G8onXv$9NhN54PAu6jXb*NDxKcfJpy<RK<x8^$O2wOIxPel6{XI7<{sxintOEaf0QDpq{%ILIc6Aj9)COBa7I=OFRss0(C=!ucleXUJuSKG5!fZbvGCRf$>Dtivo*#lh&UP*TVZtw#NBH1feC2Z3hRI1zKk3OpND&1gT)#{KwP^ncU1{9mBY^^*jvh4vNAJWJW#|5o%`*(&lF^XIy4`W5_TePDiv4D`8wD}81ucWRCBsAN#axFpID|dA|vb)ptN+xYRX4n%pqmWzo8vhS;j6@-kh3jr$|}%TtdbJo|Cu?kF5}kaF>TIa{<})qhP(QcumVKYN}L4P`gGDY+s1+L3yC%XPrUf35N*rlBe{qur*s$a}4Q=Y<@2tQQDaevIjX0bLjFXOI>q_DUqL1x7G@>0%pxS+gQe?f}9`!%F{u7c59}_r#AIA{`BM?wX~|`{LY;SLN)z;6h8X-V^JpBA}Ca(g7)LTei7l(xSq&eed&;AlQNjSQlKhUdn6tU?ces+nD*A%mtR}vF0=NUM>ck{5TGM!`0e`z3O3Bc8yy_O@^Jh&R77j}B&%KGLFH9ZSk)rj=*GehJ<F+7$3%~1b<c!Pn2rc6r-Tf%+ZouetgG)Q%e2SA`Qjpk=D&MjmX7aa^xzuabJc)*vP-zW?)bM9UZK5PB5KE_2J94l6c3+NL(M0VAra)AOMpnH;No-#B@RJk1ks50i)5fi+$u-DGYGY#zuCkZ|JfHVS{#DxLfnY5^G!=ey%9R|Y=I*0i|j+G6UqVu4l}4Tm|PLzFfNIWAE%XazGSK?Ceu@7a$#u;O7d>OYB;a#AsrbN7+D4IlfGp_4bwLjO-AoEiiBqe^1*(uCfMG)*9}K<irV=Oo1O|F6dgT)>sXQIXF!ZE$}wa)Vm{uNbzrLBNjjnx*kG;6k~VNoQ_*U=OiGM4CMS4Mb{(ywER!i^P9aQAX$^ly=YZk(+tX4f?vAEKpYL61y;2Y@F}-9Phq*a1O_rh-U*O75k`rAzzSq||xc-mz*)r9wuV^MZmVkuZgk=K4*n_@ybV8@7<>y53s<;oxfhHEW?m`k3xnv3@>ODwfAq%u++$*p`p`*XWPiVn+k5&)2`Q-X|J^qs~#_DNR3hF{|fc*+^-vwS+3x}bW=|vZ-7qFDj@*z%&W3M>nLTDI$EBK=%9;Q;Ya2N92FPO%j`F^I;$4a+Cd`+=YBs$VDkX~%0=VE}<z$l}7loz-QC3)&&vNqvo|G+<ta<EZ9SEfve;#=|q*q3mKWEYe3k&-muxcmYJTnZ`I%cRJ_w(Kr*x#F5)dp|Dq4ATjp{Q<i7<KQ<(F8lnMpJ6>%rT=+`wx5f-y+@m;Y4~{~q!ljOJe%}g!AJcP1b)Q>=}EVr<lWiOmdk71qR`-IOmj%EFw+UT{}3F_G~p4Ah5*li)#9)PpOGH=yffz+O-+qYF5EDvfZ2BT|EJS_UI2glDqQjF%<bvFjnYZvs=CrE9D81XR7T`%iXREyxVuH94#)LOT^?pQsIw&UtrNjMy|mtr_RJ?UqjB0(IyC>xnzkmCvp5IfkO*y%*n`&_k<v#a-LJsL-l(6Nq=;5%XtRL?iBn~rreCwzbCniII5tj;<MrF^WFErrd7?3Bq?;UcU8f$y9!HE^T!}_rb(QR@yD%j_j6uLUi6*lZk{*inkIOT=EQ410t8>DLRv%G>L_+gO9BZ$JTHyI{^*}_>Zsmf5*c*2aZfmS?iJxlO+t<$5$_yw}=K?l_8%*C&N@GhMU^x+^FGyP;Sc#KoIB8{owWOfj?WQgcuUv<tRmX}wuSTA+;dq9!+X^bl{t(ZOoD~x0IQ#xdY-cKUUu9@pjL)<F7V_o(aW6M8MZ%@xf;(Cv@};YwB^f*TXo2fADM0zzYfQP4mY;%v>@1#Z0BAlBG`{Tn^yn<5M6VtsdS9#-h%%tm28~)X4Ya4P-qnxPJ+iEHhcQOyC1_Vt?HyDHnM98a>W$LSdAl}`f;FB_7}Rcx7746yqPm@$zgOko!mChZ&PgtjY5D8IE#cH=?;+<i_S|kixW|lttlRf<i*`Elzwkp%m`XJ<x%qoWaJ<^aDqrX|#>J-_({<qhZ_OYqUT)*PrtmBs>;_b<QltcZn0>yoQ6Cb`H#cDFrj|IY7`TfQf}x6;_8v-vCX4dq==`etIja_DIGUC&*{a-CEXFU|j1}#9TU{(g-AtSSJtS;>Y?$^sV<rN7*G>PSJDrk(B%M{v?T@P(vU9*%N2sefW1$O45G2(U>wp1GK|Qp{EUSzqxb7q2I}hwH6kB3|@XQTE)JuFm?-7;C*qG^7gj1rO2O#nvc67b{tL=AvLyYqg)aM)LmeZFu8Ed><Vq=oTKtz6}6}1PRMFb;w!Zu2>C4^72;bA*Q3+cA5T-4~GIo4sy3wLVnCqIGeDt$Dtq<=Eod-!Slv<E`u<d-RRGA>%v<P0v#mz)w$4FI|bEWra{?c!fJh)BXaUvR;Uy=b2j^U74S+xoG)XPD$g53r#X$9|aTWQb==QAf5%ZE+W-Y$4l-ugm|Y#W)t?a^&DR31`h7^r`EpV=!31`O-TJD{w4Q-V<!LH^TF59ery2j-uJ(NNnmcd1fZz2GvIfjcs|d+#z>=n!;ojTTkJ&&HW_GXn@xw(zXaEJL=GzTDdh&R%-N0$v_dpvqf{u3cAxJv@^(5YFyD8B0mJ>AgmorL#$y)3lMBeceM@nA5md#Qo68&7_BD|9RamUinW+5h!86xwg9~&P-nOrpS$Vi<J72RAyyiaV*Fzd%*cPL2Hu+-buMV0u=WU`G+jUle~t|Jy?;pLOdaD*plg4=@Z%`#9d1m#!Z`UXjJF(k^X1NxqVeI5(6fPc0Yz=zlhZeVMA@0@hJa0)6T1!8rA#Xk<@u#(I;P-wZwlhr%}Ow>u@QBM>#E9f>^{A*AUO7*TW`Brm36k*UsT%cJmKs}+i)pqapCE<61LLpPVd5os3<Rj;xG}VP@==Y1N1ywSGUFi1MVcN?0fYanqjMM&*n#c-d7D3)FY7+K`eN3?-CBWeIw74LRkOS`9**$*^o@WMe8{5ERqmTdHv=ag_VMgWpK-5EDwezJ=x?|i;z_Y*@VGDyfJ{ZpYZ>V9!@m4@G?Cf`_#Yh*t>E=GCl*ozMnE&?n6nhS85D3g^r+_fr~hef;$2MeFFlO6zB}NpaC}$u&Cw#;Jo@|*(yc|G?>6O6hD)o0-p(xj6;(_U5p7yx4im}8{Erlk|b;UOJnYKbmT<A(iF3>@AU_a#*Zgpm(a>`kaKS&?)P=kXU3o<)pxNcGf6h>f^8X^+j<5)XzNppFOYzNs7+46gD|j+eHUD05rEb6DBsvBzGpcmLwj4r)9=?pEK3k3IY<5%5#bI^=Rg3krg>`XOBwJ{VxPIi$Bptd;&x%7S<%RbJ(9ZDGZiKkaT&=LoEm55)&vN_C4v`5b?)_Y_SQvxk0iN_$owy2n8^Tcc%HyvL#znUR1M0O4=tB56&V?K{t>6JRz?MMFz2dXh_%5~elS98<Q%o@glfMw+^1y%Z`*o`Zz~YE&Y;#XK)gp*#vQ~K-2k?cqFcaUNx}C~VbYV7b*v%IPH4^qk}X_rz>cuhZ6}vqikr`9*;yf7@GmlG1Ea3Y{37<tUp_xykV-JtqmQd47&$g%Tk`SauE#@u+kB%xq^WVs{2tGN>A?%HU4>=Km4{9Cqbh>%C(xc}T=8R;EGlHUaz(7NIh!K!QfV$BKtU)*6AEAA%Vtl^03@9Y%jTayi~(YAjuSoAf)OlPQ1bWEXh82UdL%xts5IVS<xA8OM^p(+%=43+n2TEBiaT(0N-xi)H{*STnBs0Al+s7MK~evT2~630K5`_F9C9Dlw$`|vH!|u<4OLYkt;F!mgdl%`?(8=De?18O!sK4l1LI~@?aJG;`+Is?_U6<`Om9`dRWh(i(GL)20`c-jFXbT@H&>+5e|u8JPFsNU_;?Gm7u%JT<~wyp_{3Yyj=%#f%gXZV`~%G@77!foQaKspGA4AOvon_XrT>2CmI#ud(n15z0wwf>TeJ7md`YPcd}RJ9X`$V=2!1u~I)TmC?8?_}3$@Ck2>?&&0}Gfzx>gDBZ+i}*bL!hpXo*&y;ub-MO-`k?Yp;k(z##GBTxBeJ3XER9BKSWw{tWjvUfD*i!bw=%v5G_^-MNdXVw4!My|@&sc!!|EvkvhMS8&>L+SlzeJ^}+E)>M!rICsaXs=iL)#lv4QpU-ZQ{8~Lgq4meN_5IcD`%|&sPdn_If{q-D$|!3){tSucha}B921R+oh!vk1yNNEQfr4v4YX>yk0+!5lFhCkI{w*|0hENC{t(&#l3C8Evrqoc=+lm3eLB_&@Q+{rY`^Z%b*eK`pF=^28xx2Pvi`=+G^!)UKO)#<C?6(4Mn8A9vRQ|%0w|ngiN_SIG$<;~uGLML(VUckPZ9F^RkH|LjO&6dxWN8jMbol_$)Hhm?IAZ5v%%6if99Z=)j5mdjZ~xNc<RL!HqQetE8TzfolMtdJx&r}<#j4KLUUG%k1M{x~R%V$H3%oFC{+z?TCYgEIqyn2xfqL>EFU=%AT?@T)-xWL*EA?h)3>d}bB)04}jjou-Q63<15prRL!VO6vwu|2*O^1jka}bNFiHZ{TY=6f*d@Fft2UtuQ32JY<VdEZJk1*KdKK*k5gA=rf`H3$G0-}3G*APoY&xLS0BQg6bzv4c_u<Cw$B}ie;C;iVo)@J3(-+7lmFIy@{84(;%COI_hJms;7qN!ZC<3CfE<-$9AWD%nzJPc|98iHIGKd=-L<!Av;bId9}Ps0UreR$OU4XRp1t4b|30u)%&b#tN@Z}7>|LhtZ$PPr*5DQU#E!32c_`VaaqYCpySJOPIRJOP-_-pACRS@ve5@+Nz|^Zr)u+usb|w1^E1XM_ZZ?0UzNHGAJ*h@1O(p6jTwLk5TOP`#6VS^rvgy2<(5>wNl*T{Cao)MLDv-V9a}Br+Ol0EweSN8@7zh3e*BGi0pWpY8c$>%TjHt3LkXXUDv+?aZm{o1f_!P4?3JTWwx%&Qo8E(-SZMknyS_Tbj%~W`hn+2uz2F5G5ax-2KI8%{cFHF}JT-m9e{hWIncB*B#H#6Ek!FotLkDZ}B#o-HZ!n*d&lK!RdHxI=;M_h`8tL|BdMHu9&#1yNath@sIVZXS1dIs{OCs`HCyK)0dU8ugsp_l0k#1MWy;|nq@E9i)DH<9SK3ol`)06C=^JJ7hVs1X-0ue6^Uw=jwh27qcN8PS_KUkl>wrHsZa&93fAR14hg)QodUGU5P3iI+}VF3KH_frVi@BnWd(?{fq;mLqg5cNlMw)GwT23CMrb%4$%XU*MeQSofW>^ZM6|-7LSWJa2E~$@7m5;DpaQX2hUmIhE|*;@SzqYWUgm}v7&tgxiJ5t!l0~C7_7)q%qT+0s*PA4HkXD6S#+aCv<)qT#h7Tb;I2?~ni4mHS21XjFVvyGH+T1GS85-fViP8{ZkwS~1(7K6&6&}aa#!QUrVz#8EwUs0j4gjh(QD})O4hq+(MF1F~P?IFk+V*P?9#$8_Ow`SON(;mnLt4x|iYktYh7eqs;Mv$njg9^APzsdDENRjkrWd=gF)3=fCUaN&kV2slYqsG|C{ij#eIz_-QJ);4_?S?ZHf4pQa$>ndOqxt<0uUn##fOIg&}TJ5fCP9v6L>;A0bEQ3@H9`QIY8lwD6>u$0A7yjV?`yDp|--R3+6*;q9zAG1OPQqbsr*;wgfU8@2$w$zq)_8%Ey0;JuW%}3}g&QN%2JR0hJ=B1RqeU)P0$~IJ5vF1xaTh0s?^tXCrbh;NZKuI2{f~F<pnFBZ)vF_RbfQ3lLPCplEjdA|dX&aBx9_T{E)abg1q+2J3;zM@h4MOhJQ-zjCh*hc#s+7)_H6lLrVcq!CC)m#OWo4B2bvEv9el`k(V1qJDp)a&|MLt}|xL&(0RF@zaqt<31*@W+rE=ALHC^?p5JopUH^-{<}=`nf9IH<7Tq#J5J51pWFKu6&b@z=Ehae$J}g&zNT-^eP>?&-aUNaIfc}sjo4^#I2z-qvG;`Yp0N~?T--}O#NWS9%8I=2<Ydd5&h3kw&x^a7ys6Io+3J5>RL|eJcQSl!RmH?i@mYV(n2cq6Z>I{+^6XB|NA~zkk&hwgekwBaIQ}Mb=HoK9xy<-<OZxYFne#9c10b!0M8sr`cyQwR=wO;A8m37HOa}<$zzJzt)&dc&0D*v{csdmYBSM6jIwl89=P|j_Es2{4W8pMP17cAj7#)m@vnph1PE;q>Ee0wJro!=5O+u;)O>K=vJPU$G@#VR~xM+njlHp{ot&_}_gW0AtBs?-OS}Q5>ENrckESJi=TeQsrn-iG4Ceh)QhE+=|ml_GxsbFiK6Q7l$DJ+u3=kqaoWsGd~M(kW|5a2$nFnW1cVU-nMMl%8eH5F~W@_^AWP*gNmC{l$|StxB}`anVw!U<_16m~R3T*xY~HYP$K61qm*&40C^)@YUJOueQlvqB;v8O>;#rfHfyL~Kk`i&mnuL>-bybRuI@H!&$>Zf1B%hK7c701<sY95cCT8M0O5BN=avYla(hqr_&lGAcr9l`Oam5LRo`xhxTF_|WVO{~A(8M7$c@d;*E~ddBxL^S(eKV`J)A9ZJ>;OGya%ey{)qNy+EqZif<5ggm=j6KrR5J3Roc5dErvyDva+5R+esAu$P$s;IPg*{LED0007jAOX`*02msN2&e*iEY7kV#`Nw3ghEOc$`57KC>_y4K!coNh5-cz2n1k6KmY=>kx-BGW#zmYGHG%{Q)%KGJVrlY^jEkW3oyRO=22fUZk4Ki8zPM(ei>#nh+W3i0t5KmSdF^1$m78H3N%8mF!Xy}*vpv&xdBOd84|4)8tqEO$5g6NecwY`H9+abh(le-Z``RJ&Lik>qb?U=PW=MzLb*n{WXZA9Du9xcP_t)8zF>8&er7EMoH2cK6fWV+EX(9t%48r-pK*uJn^!A*F(pH5x&xYi?9tz-C`<MIz)2TLHtHxf=~j`03(_>w<DO^3yN(5+qgCMyvKXxV%rhWUO#M`|4av`~XDp@r-SCxsLcCbf1F#zEjPZBw&R}B9hnJ9(<$He|g7+-d2Ko{VKO+0OmB@a_UmUBxWjq5J5yaJZbBydM73+lgJY*^Pi5RvCc{8S~6~FhhP7Qoyw|9IsMO9?EM&jXZXbY-Jld}o~+Kzt-*;;V)%F*{DNDy&>k{7z2d9rnOiY9=iGNZcj+pII=xd@PTwxroUdWiT=9KdO4AQ}d)+j0vFVh-*RI}9<v7#T8gPOGTj70LbU&NQ~*vc2PAPaVDhWL?<OVk&hqof<rS?F|OXArK<m_Qs%%p;_sTe-YD;4&dO9G%y@uKY3GRcPg;?3btCk|N5&h%E0j?*^0FIGaygJBxkh8#Z)9`Iv=R@_<JOBm~?#?r<G#er#0SbRWzWYo?5=jaK^Ta1*z`KiAi{Bx&Frn@eb`ppiTeDR0$D6rvK0DOF?zzwEKia8SRVusF;voHW6-sAfCQ7n|sqmJ%zM1Z!i;4CJw!HU}ZO{>#;Kl5o_t;gx^-Hz1{sY-VFD7YS_6R9uxy@KxV_;p3=B~*u1fLRodP0d==}{p6ryD4_i<b*rMrhUO*7GNn^)uN#=&H2LKS!M>RWW<1&SZ8#FW#Hm_=L3J1xDnx22HU;tLl+qTZN=;5^-{H0~K;p^zRqWHZ~wfwAeed3tJ7)Oy3h&-K7*(7Z!?s04uqj;9S9mC26MJMK6h*eRCj`Klt_M9-Kh1yuGvJdgg)M(8T@2XB7?aWF(I0pw^vr;it4l?)ck0#hDe~MMMPGgCKLS@1;fkQVY(l>Vz+{&%Tx%1u2yjEb>^#w@)lHphr884fmbubi$w}F64<q6ul#%8tT020l<!OaNNwx(J2CG^>m!8uWth`HGJbcX4x)&B<%0M;@h^Drf$REk^}-432-9Uk{^-^Abd`M%Lc?$vEOOE&Dv+{G{k1zhT$QPP*Z8AdX?Lz@<pZGkf&!W6@4j=iiF80Ofa-^_qG7v>e`aDIaOO1XyR^m-+b<mXGrKrnci#ZB_(bm}phqmM%LHIrb4T{V=T07JfCWQYzn>N)9vlbk+Bo2>)w#XExUs;|!GGauE^fImzBZmZkO18Oj}Ib&`4*hE=~G||OexF~R~5L{Bi#Il@&!SSO@BQ7d#FGxinPO)>f3EuWPBC&n{A7r*{%kp3B)e@YrfNeQi9W4jOIhN9jTX{>-U#C8IkB=<UYu^8{;Fg5P-p<`m*k`HkO%ZKJANp*?d`0q!{p#);8B_qEmkMBvePWxwDN+~q+ORe@zKaY20Wb}cK8%t2*rJ}PF7LkJiALnZx;7L?0Ez$>0JGZ{-rGCal9<boH1Lf8h8P}x008yk(6}eCLT`W;ba_gLB7*SP>a;K9bM_GtK&1R4&S$e~!1hfky`B}@bWHSeMY@N<_GH9P<H~X=zyF#yNI1gkrYO`uMb>+(#uMdBL<&i5A1qChZCUyW>3>Kff(uOn=}#P2G_?cK2}A%<-6;{g_&RG%xJMO0hj*hgbR$9pKv^_p1JV^inZ<Ag?1*3O1^Z{a=y}?P&C1op^HNl#c~0J^x*A`h2=VcLaB^c9ciPegD%hvih>q>DyY`pVeTkU0R--^p6ard;VOK(p)6>|0jV;H>LIgY7Z5m4A?3DNp&|+vH6<0W*ARd{4S{PQL2%7<)L}&&Y=EMs|4Jco8e^&<9<ki|<;b2^N^xD~1Lb~sXSQa-<15F)gEpEC@-?P(;PZ}c;b`dc<V-%DfDf}bqMaA9B0!kR`_G2!iVq8eTkt`0^=F;vlDzUM_;b<=a>M!`@c%fc>e96AG$EoE6p)L?GGx^E&1mO&#5%vB&(qLwP>mwoiy742}2CqaRCK?%|XCuHC9&&%;o>UoA6K!7Zk6akTD@oE=nMx{yO33>>hwLZ`EfgD{Yq>EVF{8HaW%^W%Q(X`O!ax`=DaU+bun7ykD8cUNBXdd_cVCVJcHA=rC?CN+`5K4Ch5s2a(9dfm;@_%i@uC73a5O|`owxGctoqg-AY>8OSm4R?fICgn;F*Cbn%M)aR`($*8e@@8ri<R<_FxQJoPi*Z$g3w)=7=uTlj-lGxY6aI%y-M9>@zIKIPb|;zq?@C+la=KzhB&1a)l9MgU}gcT|F%@k&e-WAc5sF7PV^XnP30HzYLel-L&>s1rg}kR2>2IeQa0rLnhv2vdlA8J+$nPIHxfQ->!#Vu_+V#Ck4{p;SBymbAIt!f_SuI9DodK?1p0qE7ffI3L+&fki`U>o#rRl0MAWLfvJB6X8uXjh{bT2;&+N60>VvW5JOJNH=cn`)W(Zf7=JA_{$|>}6-`%kRSlkTfE=v^3-7HnWE&u$zH(xSY!F}aP!n=7phT_|+s+rt#w`nKwlin>fHU;B-Js@PmuqPh?{$_s9*|Y%5<*6=TGG2R*w*-$ygN;-lxa1(f$mVgm-VI<x4K%0mg0GUCySwgcN>uCDh%;JqxhboFlz6E5e!QYU6_p=l+1Mu)>qI{u75))0EOUhUZBQ&L_Va-Z<<T?@c&X@^o#{St;d48(X166T(OyctqwL1`o6=0IIB6v4&2y8KV#z3WEm*@)zpjxFPA5rH5SLRA6IHtMjs{Lx1|<2qzGuIp}VFUBB;iD#lE3{g^8{=1quPyZHV^x*DxU?kzSxR$sLPF1BXpdfaX*aB*2Kw(#fH-5#Chy>h}fZKLN6iHmg#QBuIf{g5~Hd;1Uc&R+9z7f#3?36--6mE2XvfKq}`vp0%V)lvMZUT4pLWo-o0^BAEc(<6q#Qo9-q%4u~(sk4`Hisgw<8b1#`fhj?5FT!*gTJ9FcPFl{P*V+D6hoOY{Bax-C_I1t>`(85%V8#&gq`yVNv#G(&U^85X{ROOPvxkS44V|boj+b!AYUdShJ<Jf#4k4)DU4ao=NLnq;q1Kj?^Z~n0X#u^fW<XF7Aeh?%N0QZQdu~sa}G6MHTCPDZJlr@j`Z0=K+S{pgpvKzs$=z57`%X|)<fOSIq6?m+yiAuhIfI8kRgYANHD4QhKeMmWQ&}fphM8g#lrA2sU)0fhZL+*k1&vj3sXCfBCzLjPnGB8XcTLXusmP;&XBdtyi)%K|g?teWN2;HHL$7^S(Qb}-UpR6jceUXwV`lF={<!Ysc1aybr#d~FlJ;J$p`yDTXn)}bo8;--^(PWe9XDo?HSIg)lOpm&6KSuLvPw`dgga1ESkq=jI7uYQvzzbrtnfh@^Prv$M?{%_+7}UrGu~$gloxERzqVhlWkY;@07h@&;-aDDZ0Qt;(h`(HaN;>JzMG2dyKn}j<7$oiDOOKdy7o(4~Ja-GhdOzMgRb(OU5d$wcy*)t6k1SfrEk>{Idb4*n2FwUqD~x;^K!51#sJI%>`%)!e(`1J-S$WR6)GLCjYOlwqJg*mT@v$1AJl?X<TL3Lr?_fV*yM2dYF&HH-5C48af~EtVZ}ItxK&9ur%qx^d=bcLx8|@#ZS^7hg?|k<|!#Z=#>K8N^2?z%*VVC797ahmUyi*y9`Ec#t;s%`L;~fQunsgL^QB$4uuXRv-qNH_k@KY&ZLDVtL8OTyi&2TLF^8DeF7=4;Uxx!b2tcZ^G(bx6zu$cV;=y!wXtx*O>bU_dn4zGs!9@q!WUMBabT?@xxvJ7&qal)QL7wk58gsqz|R*VnaDTMFN9Ce7By{oy2G%~}!sn{iXxLw+GB&%WIy(qaum#t|M;wCRDY-=BAi`x}Kji&4x<jwGdsycGniso_cxPv-KY-gkH$A0jmG4m{37KV%r2j4%xXIhx<esWSmz7GC4cct__pz8Hd{d4iEp?24aN?<F_F=UNL=6vna^*Pfx@=_0g=fHc#6~CaTeSgJIb@g?v?h7*LkSHBc@L((hI>8?WQArS>909%l5^`gE546Uf>g48PEgl)8IqVjI95LwkHPEYZw<<}=l9CkOxpxFGFbr5SVL5vX)bGJ;+mpB)L-=|tH9Bn~Xa^b)lj#lNj0*ujeDVwK4dKX<Ih$tpKwvJ7zQ2o}1t@x;2hV-%^#%)_4Wi~aYYVBye<GP{w?xsp=-5*+GWNBFl{A$*#tBuSeDgwRGizL#9|;~3vGZ`!U%SgLO&YYagMhc1I>RcaHxB-W|I?U3bjpvg$wgK)d56R`JjKM=pCF8H3!?y>5b1qg@o-OnL$rO_W%1YrbSmyoqp=4?$R556w9suxYf->clCzIa!}nw$n-XF2s?{s~K{=N*?fZ!VXy8{TYi3~=k--WDz|xQ=i?DW&K+B%r8usq|lodTgX{sYpEBUgI5g?h)8Md<|D?>5C1>p*02%ssjjI@Cu-J~mKQXRrc|5xxy9?a&C{y^#bib8Y8f9l5p$$Is00+V$?7@`hOjc=%SUT$+d@$C)_OtPg9f~=Pc%pAAS%gGEj^@1)#;xhoCyqJ1N%);VQLTpw<LI;__Hm2<Ns^_UsRf5Q9uf2O0YAvlam)h%HjuHX@?h+Dvwik7@0s&y&aE?V0<e(ot<ch2nh&Jh6V?FDmkufpz5u==-9RR66%!wzFvWAvgy<Rw2diVWeOu~$1O7!~-*Z?m-Zz&Lc*)E@qveoa}sgiRuPPfv(FCv1ygMdS~7OY<=9owDP)shjiZQG~lSP^7P*$LsmdKdg;xKGkw?c@z>pvY9krbz;$@&(3C<RRrY8*|RY&qNj}`lH}B@S@27I!4n5zZPAFMS?jIk-j{lRU+EmE*4o1nC%EP)V~9%B@j(+<>yZ*CraC;dcemCjNO4Aarx2Bq|Apb&Y76)OQ<Bgfc^JOW<3MLw4qBxN}B~z2Z%2>z5t7JwTI}IJw}+&1-yX-106z~GAD6^#3*=gpXEvtkk(4cHN&$Z(KN?$JM2O!%4MN?U_zqfYO}>O_r^u>pZe*#A^%@Yu^u=GO^=wt+dNJ}`dT)tSp#b5V&vx!=p-5w{+!GLrVpl$Wb&8NyIgp7QFpJ-IwZ8P)*bMDkX0*$$pRo1Ib;-HkFcMTy(S{ifTedxd11{)INTVQw}NB-q=5j3F2>nET^3T*#ZOwPs#=M4dUMB2a)Z+q9@F~MgjbQ$;aoYho;*$Mw5BGRgUv6wBmp;lJ`+S{mcdD?A<ie<q~S-8SS|A(aa|=*9SlN)JZH-~wbY5CN?#oBm-_8A#MjB7P5RAlrd_=^nARXVb6vbnwSr}}Te<IZZY%oQaxi*uKsR0b@RCTzB7Mh7JZRF_2)IpL&$}U@ztw5KB%ns7^XRPl@R^hX*_s~ulRKSvQ#Q+P+p|ZJD0m$;{>uC_W3j*V(uE^Hb7bL0yvE^~6k3vYa2wDH(dQ+L+-w;FBd+|#m-s+-9&VE@6}EUWOMiL+G$6wwL#9GYOUhqdgeMu0$R=9NvP>$zjp<bgt6L5v{!{P;S#4)B_P(X!eUY9Sg2Wf*oY+Oq{WUP*JuHnQIhrXm$7#ZP>Sy|=yGOg~m-;2*jdZDOgoNf(18+?3y?6tDTIz(5kn`$|<Q4+3f<jQmh=~nK(8WP{4~37ZofRH%8`9Y`*0xcLy5NPFGoUg|MES<J8v2-_#;TR=${e1kDN<Cf<CF|w;gOM{uR|j+1@d*bxu(=c(6kJFgyqq;A4jLFOAP?WI|H_>m$k>mDZeNN6*ukNc?tQ^B4%FxD!%U!2A6ZpmUu20i8PGoV&<O<X^6RPjIX)Inevf^3R3jj!1OWwq;!frbRT3~ibK*V0;G;CY5*i8y&8+*zb`+q9s#d6n46F^pbLu=0IvZ_i`ces!$qtz)D_7}C5jtzzxm@Y(4_3I+yEo~xY(@IDOmwYC^xBtsEA2j5WkDuVe^><Oi4)~Si1uM4i-3nxl;OUYs%Mmm;9<CTfGHc&Thz}Hv}qE*Y_#(#O>zq0~o;0HL4{r>dye7UhuDD7@Rhvv{=uK>oMztp0#Z?xo$18j9u8THx(b%1{Dby+Bi^tcFD_}wkRK_16VB4=$crxFc>E_5hJ3)tsHHq%j$>J!7I9!?ff6Ss_>T=3E_q$m2{orRsjV^2os2+n{vI77zDH`7H2J3Ij@j&Z}qNfp+=2${nDxz44|3`Y!)P-j~;?Z6dy|(KHJc%9w@*+y~}O5WIxr;i3rO?CZZM4exHvDFGCR+Po~A*JA5Qswd5bZs-YAT8m_sIiiaS5nRJ(B6;>#yg;V+z)Q}NsFpnK2Yg7~%yELj@?9o^YkqRV}Yn5H+QD=d`0~Kw=g6+8Bu3FOiMt}Z}u<@kj{Q(NVvw<A&0$BV;EK;h|FNiYsH0L^Lc08G}A!+#R2AVdz;tF(ncU{8_RgnlC4<|Hd1orF!ZWm(MyQ3hnEc4~`Wh$)Z064fqJ6yRtUSOg{0{)~9*&o+UMZfCHVZcW?{E>A@gSM@sb=Zrj&=Q4p+GcPrJ1ryK(0|j!j|ch`y^(rV8GbAH8u^Y7uNH{Q@ol)8+TP@s@(VpKIFE_v+hFiq+)CrfO}){4sr=>x^2kHsU%58!qB;PjQy)DZulA`UsB{C$<S`S<h~46dQ+aM%L6F)iBYN6&=SVwDmPkxKXX)7$D{Rq_4%5%rdpOzjDlvkIez^^L%D9%B|FQ_jtJ=wxJ^9B#ff5_C+(U>T(A||uL`&p*^5XgwvmIwr4Hw}(#^X1GwB`Lg!1zp1FL28!st1lPEOZs!bmqQQAizEqWz?&v!>e&3=Bf<W+Uh2D=Z&*G*dZ&?W-C~$(MZwOK6pSp8@&>kN1x#&&N1z~p)|?E`v|=PuPn?dl40xLiEbxY0`UNyux9yljSN~aK7Y;^sqB``xDLzB%BsgUJ@Wkp>yMz<^QIKIp)0X&1d~&+F0s5(r0`6gF&uu>zg!nRKsCHmbUj8^+5Sf+sgNDm4S%E2?$}b>$83d!M$(AgR%CG`3a^NRbebwgOUlKaif}o}Ep>zE?5QZ?isC>T((B#d7?sDS&HeOZy5nkON9DN(C5s1$&@7NiJD4W@nYO3-O8oLrtms><B301mKad?rO}Latnh!W<#1{v9SUo32fb;qYWU&Tf%=-b6x1~WDBsdX9Z4Zn)aC=l=bm=-oz{){lUI}edxdNWO{RITk1;Lv55^J@$1h9*0h1P9SA>SDneak32B_#wEMjDyY67xSfAXgWq;`*GpNDM*U7dUS2WF8Rgfcap8AaS8EM*@s9Hk1pt#;EBE@|i8naq6b7j&86t!x1i1Ys?xCk7)28=pOVJp{h{N7G@a{8<s`Sqdp$euUgObIhaAKIxnIH#q`y%S|@Is)6p5l42Q$=q08}NVxR^uPB{qKxVSS4Z`aT@fL@VTd*&SshYR#BrA+#q$}T!%34J3>XzmjR<T4dTyU=ss<(m_zq<K-h=5ImMDUc!y!i12aozoc?|5pe(+Z&Xy+Jv;~DA=H{hos-1XsHmytD8lL)5F`$MlGaNoxq?*{7hh?*xD%HnGr%VdM<4lQQu{q_%O(;!QDKtR6P%@3!&QF?rzWg;(zv=kv|Nbpu7612H1cMZ@m-^Pp)x9uK_ArRwh91?tvatHZ2Ib^<P^Cjlq{BHc967JB!3i!D6DX+_dkcOlS=P1yObYb69=)io`Q+QD}`DkADzr3V%mt7{{?(v-*#v#-_9#oY><gZHosG#7I~OlAzk0)|@K1H{nh6d7JO#^XG8O@6D)}>@5dXpQF2pK{c}uHj+zXKg7_8*3ZU996bH5`Eq#7zhnzA4K_uYP7vwT$n(?vPALs$@<-0;K{ryKG8>!nUx#K*$4UI?`646oP|S}_py+$bNH&;CW8WW)8lhjri_2KzAF}a9dyfTa5DpBqa0FZSUlW@T9~9flRnyfqx_?KkO=p<dP$;>_v!a#3I)&l%&!T~51fgPQe~`J^>-A@4vzCyc72OF&q87mtzf*WgXH?i{?VFENP=N`j3y}GnKKEpLQj)~$HnQagSwHt^Geewz@;pemosaQ)4)Q9LzwA(W{n$U|z^zMxaXcMe3a9RMMI4gL7<A5aCpa~dt%33M+;0q2EaVs@H!(ZMcF*u{FrKh_TBz0|5dIcl56UOX0r>R%p+$+6=wO$q;84f-ZbYSZ4GgsC+q*(wor~ELsDOI6)H^XqEeJ}+Dta#P`o}aLV!uXZyy^;L7KTbJ5&$}znlp1tuzxAz(ApIsLXDt3xuUHS4d7IXPXb51$rZQgcs?}T{9=!xE#nmx!Bc7;y^1bYEuAi`@e%eB6G-w8YxPhDB-tZavQYpc?wF0ngM;NkO7&0%RBSEFr3d4((7n`7@EEO~k{N-%#|yXw8s5{d)OT`@@W6#K59K1;LFW7X&ztE2VFX%c&v~YSB@Oh8z3Wn5tvVk?p8KI#aezJO1G_3~U*D~Z;PM*HQvqw7qR*EJ_zH@cHBg8>^G_g%8I+&^8QhLZvdd+QT~8Q)I4qgv;|2n)WTcL7@n?aJ`G+N<zy3HOXJ%a;Y$Dr@{CrD3nh7nb5K!CJ3#ggEzO~=0$>K~m+HtY~aF{j^FH5cOq*sG%WBO@e(`<FQ$|upqtw-;5iHC10skr*JMU%{9)S_^~(GQQb&%->z&KofS(UCY?V2<ZK-M}au2O2=^s;LFN4nIuwy@O?kKOd85r!5Ou*6^O){3<ME+h+)wfG;T+i^~|N_X~E->5RMq5J%^6X}29E7Fn!Vk)Ax(qb?gr?yIM!H6{eAjV-C<+-qFRtoc%qBeA^3)H9Ps6^Albgqb9tP&v%b{G%nH`v#@jk1C5pk^kIS;a+7H8ZU4S{uqBkeK2Vc1FlKUB&C>_m;4U-U2?)@ytvY*O2x6*%yzcFHEZ=Fr<+}PwQwhz?jVH6+Zxd-3_DQN*FQ*UC4@!^mndZ(aZXZDrgUHLr~kSy&OmNsDDZITgp<2Bg_UCOX$5{o@1L0^a90|wz<&^SPaUX$Q@yP!)N<`OpcT;Y_F&Hn^E?f|29pPzDtDA%R@i>bRE$=`)|XGgmBbHh3DjGzzagj0Asbr3EP&v3kC@j88Vk4qG-v{_KxBzB=DKG+!V?BNAyJ=`=IkXiSvoSf$#>}6yaoxwts9_}1xY;sx-#9&R7rqV#8t@407OL*SH|;jCkJPCiAoPG!J0%mFM;ZO-JZ3x45PCHYiaG-&9_?JiZTKkZFXENi4fhm{y-ZL2KN}sn%Eeu@pTj!`WQYJ#e<W`cl<bl62Gud;#t0XCuW;_$;4-i<-AU%O*7^EWU=t~nc}G02YqT^EX4`Ae}+PCP!%Fm;;CD$JM&*=UEFWiy&SfnALHA4R1`T0uzI8Tmz43V5{Vz$@@jVuThuIk4uV;qXD8a5;ZJ$1S1Vubww_nzd;}{cVHVI?eLR|nkj|@5^67@CufENsEkNLPk7KRSf#-ZHbm$Mbry)68vjPWdyH;JZ2D7Xt2i?&5CuoeqHJRD%P)~CMT6tm1RC&Ejf?U=RU7Q3<Tv`Q)V*&}Y#9PZJ19xa8v&crrMXR8<giPl-<c7Y1KWnUffL8raWt33r*m2c#Sv2kXtmmdq$IkRGp*8R=v?}i3&?@2V!2yTdS%H3B7fcdE?v)JT#DLIv!;sTz@e@Xe-2>BLvSOk2d)*LUcljE3;x2QqsZ%?{EXwnEH)!DzVYF+UVa29fPTSo;e&63W?u@4NW$wJ_l0Q;wj^6U@KPD(p$)V5Yt^IkZ50IcXAQtqtkw#|u37#U?wv<x6MXrF#A>UA0QvzI*jcdJFXHE-5L_;4X&#m;D&=<=+uo*4ai7m?ltA$a<K^=!sA&(0q$)14vV@0os$gvAiwhH0p2<B#CuwCf(8?zay0~3ux%>bm>w+!FCG;d(&X-k#trHf%h;+F=wbC3`!9+o_b)_^&^Cs2-sPNOt5XfXw#QGh3w%y6L%V<B0YN*1M&l3hCi1WwZUr*Vv-<YB?RhDgU-{ZgJNb;ib}bf|kqc>e%JFRH9k<vO{&NYsGv-&S)d0yYeQ=J-_WkRyW59ZTT2PxQB&BDE|7`DsiJ{zu&V%i$qAIk{_O?s4%l=oluYXKbgKoA*q)aX`Y|QkMQ=MaBjFF0M-xq?Ufzz?1xuf|79TXat1iqTwVTw74Yvwv<D$ypbxJYTEZdzNA>-8i^y$ycWZ*X@euq|3Zj9T3hwOp)Z+zWM!&@oFyf^`#u~cBSyf;A1e-Y1*q@iaU>!)P^B%lXXf1U{WTj4s%YaMG%&qd;dFYC0=17^{7@tZU7S*2gu7m@@Mc8=Pn6q}CW>-+^~M3oms8REu!wJ#nU{yq_a&omUhF=fBYLXd-Xo9Yhu&`binEWi5|Q@2)k+y=#+W2r1AFWFuQ-#Fu1L!-Uz#e<hKDRunu#SkZ3VF$`zHJ-Q}fJ+*b-2a7WM=BgdwC>%i7Ri{L-?EKencJ7YJ*nn(ZQ*+Sl}w!h<7ocLxu+f1^Zz)Feii;m0zPYaeSWy*qdKk&9vo0*{je_OSRGf(##HxQ``v1@%1fY~P0xK`a_`i(^U5qB^Hd4b%Xp?{2EbO1=<svy{E**G6+TbD2oc@gbM9Wm8um9aWvR!V!mFaoyRIJzUUyk-_DrvUaRcptk}X>_A}$zFQ{&YIMq3=TMKNsC2tR91H-wa<JHM+YkD+A6_{~zRIcdp9n*md!fk$Zl*w8{lU5x#ygH$xyD(T{6{(llR}X^25nHb!^pzJR|F(iPEMfW9oRByscgK#{FUw9Uh2&qqf-);$5s7ftiW%8_U#-T51wLnEl+(Z{nRW!5Td=khSGmbnq7FSD$~4{bBZr+!>{$T9EIR*`I%SuJQyagem@bXJV`cC(7z=^R?AY~XLeu}%(0TwbZGWxq`rjH@aDbv(+AOI!W-*xuSD1U=g);7?uT^=^xu(P8*`B<EqPU%nnmBv2LGW*OO>Oi{kjj>d0!Z78D6B7tBTXm;3!U-A{2I!2Y($@t!kK}MncxXDYTZgZOC<}>f?fn!#(mEdLeefx>(i?j|RxG>(4_5%jf^IN(yqvjKkIXeRtAijTrOSYjFEr2>auvC+RRovHHjN?W>LFMHNollBqzZ+A7krH_<WH71HaQ3F*&fdawFrHO{Y5Xj9qOXD!k8Y@aItIln&o%3CQ3OVT=P75Iv@){$;4Gi8FIBCE_tdVgjl`$~l@uS1J~lq3M8lM}JuW>zt8Vkt$@y~1N#*|Dj{$+Bj8VOHop`g_+|hI@kj&=qKW8z--VWqM2xvH06SY8wZbOO9BlB$`~?;UGQc;nV(s?eZ)YW{g>C+W6AK5i%~hiimkQ+#;0ZR1T)Jy&f+sv0%yBNoDB?x{Cv-+{;p9zG;&+_~Nscc%L4x5HQ>c(`dlB#KwIQS};gl^_d-rRM0A^D=0U?oUUz`Exb77vW+ulmEcmoZrvT>;807&_UDTpU|ufuf{yMg(SJ-cjH914byr`IPOU3gU@F(2#E%w^rKW&Os_GrQMfLTs&B?{7uR4j}<XV2_IuOHju;ST&VO$$v4Uo6^5aN8Ut>V7^FW;FU{}O{Qw5u?%(!2%jaAuAsK_$mdemHU?fRY>PMa?koqnA;`F~^cAgy{IOpN@FLPAUuaj8r-?>Bvl{o6+nqg*Fb$1&tV;81nmfvJ(s)80hv7IE_CuRsexY&y1mM$I^IBv=VHupQ{=BAxcYe?o2&dvpH}I00t>27WGLK$&P>50AU@->_(@r%L!M8vYL*L^|qf@w0afdS_tD;fB)oS^I-hb3-)x}WSN)zA04Ku27w8p4nmpM%M8iXS<P6W-XQdOz!Ss>3@S{S&!*`Bsz1$T7+gVG2<DrMNvE0zv<NEZD;Gv_dLWOz4(n!qMTDy%Z+wA(@a=LlnvWhK`r%l762h#@iT|mCt5q@NkY&h|02PH!1|$yPtuyqQwvb8t7DxL`xMmdP@+{9bVrlnWq+Bk~wk*WkYHvOIa!n6^P#KzmeduG{n2b6(`<v;`v2XyFK|k?a9w;Ay<18Tv!6&R|Q82_JSTa^C25f^i1QfhU%IdA(yNIS5GD;F+x@@*y=*g8iUy16ncEe+GB<qFRP|X?Jl8@egNtan&x1RN<IeTp6dM@-n*Zhb--m<J!YNGvZHPKX7+h|zGYEW7f3xnoeAxJrJaB{t?LT|77R{Pn}5m=+kmeI$@L&_#{ThoN2xnU>|STT|X9$^_4($-x_A)ZlGcf`rwfPV~~SM@vyL7b4L{vosjxC;QU%VK9RHKcJq{fS>c0L;)Gk=BP=P7RO<Pv|UhoCi=51gyu33PkBE2!;f^Rj=>s5&|7&2;YqE8^s5JuEJ&_Evt^BA@k(?Ge#mZ(qh_Ju&Pq%Jq2|S92Q%PFCOHip1LFIM}tU&Z4!G|A}sln_zoe8thlSlJ?Kc6W|-@3K?h0?qaB;uTP0G0Va?B|dY%<Qq*qcOz&h3WV%HLQbt%aT(Kjj_w{8^jhdbQJnq!kAs4jx0kB}VJ<yxcVm*}f-LUG0DMei(h&cM}OYsNqNuVjDPt!?f5BlncUJ7)@~{c6T>>b;TQSruo!Rfv;p6^>;w8q_>lNkMVO9sXdlA1u^au!@P3X$@rT-v^ICHja8miwFhTMkqx+oNQU_NwA>EpMH`~y)h*tiJBUwBgO=D4YsLIM9#*QzKL6g)e*v1arDh<AYE~RTQ8e1jHOQ=$}dBTbgU)FAVmEp<10Ig33^~;7$(aYJPvLA*=pm1O`o)9C}kgx)yoqh&53k<j53ghFBO$=C3oD*EP&=;jHeDd1N=(^ir_dYKk$l(+bqvftB4!$oT=-Q#Yub34D)C!VZTKU_Qc<~IbzhS$h%f0n5kRX2Ey#6mAy0ad$Uo-$ef969!+QndjfC*m;xT`+N5+goiF5eHtVsMjLHOb7^gx9gyLt$<9hu#ZYZZTN@i!^^2I1l8Z$$~y_-l9I=nw;KuMoHnN2Ubr0bGi_Sxi_B+I-^>Ud8meRid1_ghBN@sR#{RsZ5bAt|eh^7@s!rDCmS^-4{5+q8O|)J7{SNmc(|QT6>TMd{l~Ev=M{Rg{ui>7j^pTIE-7-BwGbQ&x|%`bpL3l-fu&r(5fix)4z)+^VT{-X)S4XN2y(6b^9|%1<;EuM^)hEJXL>Vz+m@P#VN=Lng1^n;b+_Iw$MaSZ~FJk76^|DBW}tYaMn^^QOs3rtnG>I2jN_W`#UF+VzN@BXZd9SW&P5K~W&GX>BKUu<j`vXO;bNpU2`j#d<w1LBs*+)5O5t5CAYBkkNb{8f5Zjb5HL%RnsS)lXXwRAANFND@{Gy$yjN=j|w(51I;;={n6<wD}A2MN1N~Qc-r*P8a<Zof7`Xc!rc7ld9?k!o@>5;N9#{kC@#^_nvR}t!6ZnglcvK}`l_9EUd`>8z+LX`WXOwg7%&(Vb`r1(vJfTXt?r4X!@3=obwR-d7t26An*AGafWGYM^()yH0>6EBRvX1m6xl?kD#;QJ-7wKqR5a~$_<B%a3dMoQb&+-{5es%9<$^&%M<FR$fX?_XLMit^j2>U|ToNlKUE&_6M;JkXBju8aPd*%lmfsH!*jGb=lu7fccoiETZf1)HLCvQ(J`qYt;|PXMz-2AdH$!WfRw26yw?PTs57a|cXqmFlu~y%0gV|DXKFfzyr8w>Xmo0rd<<lXa${3+Ym`Z^(8~S5IXAhJ<)Cp=%RFq4(lzmNoAx~UL1A#2BEg;LLT_lUGwq9EvPr4ZM00Z1<!)1W>BzBX><WZTbr7I$f#Vo-Bhh(FNNA@voc%PT)Id$O0APb9%3MXB-S(dSM--q>BGJ!s@B5{j*K_m6lIvy5Sv6GS&olaGhM%xkjb<j8~>5A9Gptd~eqd}kEAaN`cyDM=*kxGjP7gX^;y6_-E#yp-A$33nnSTD}M<6nyhUGbnVJZN8WS|(MRUDZh5?4(SjKegs|M@r*4q!uFJkdw)@02h^OJ*2SdTidg?NmcruS(qC#S*l<rFhAAGhQiGRZa|22wE6V+W`q3_FCLdm^LW9auhIEc-p%K=Mht0y$foXnU3_uir)h7anI*4X41_(=FGJoDhNUj1M;GhLzS20qs_spvyzpB_-seXN%9RmIIe+p=O`p6<)0D6~^lIA3kU`?cU?8N5q-@cBA-dCxu~ATxy%05LKZaR~b&6#QF_sMTUF5TB3csp7As&3vkF|oZ()XnJ^QWwDWWm;>bV8latQqC3=<KHyDnTPv`)Sp=D*b*3aaE)LlnXiRS`tD+SPE<EPFpgBM>vM5mW=7Jjg#N8j`H0h1_N*b*`;%o(qn}ZT6ZWboKa5psh+Z;k-n^=gcq$Me)tZts$!2XorD1r*)gYjld(cK^=<!QqjWuG^+sj&Imw78%ZF;g*n1-b17Rgpsa(WoAZ@12rq#=(K@P|fdiA4>Q1;OCZn6!g{0|Wjwyg_OASjfo@*`|KArvWBf1p;@xBV6}#?onRT3J#QRXv3%Q0PrH$}%>8#T}W5bjX`?bDW-e2_0CR*0BlV=LD71w3T{G`>Cc9LZa*3u%t&9$l-7%f|;fOD;Wl~y9QQ+1|U#Gb~s>1EF<j7Fjua2v3I<~gGQ^T4jk*h$iw2DRCn^2P6yYK#Ib?^F9|<>93ezmsioevTKs4%Vq8EFW&E#_!V29lHYWv;tGOK-&CS|Ib~idvW8Qd7jB(*Am2YuPm~bNv^iliEbb<kL4owhwCm{zD&DTLs^xcTQ`o*OMs2Ct&ud#PAi6`a>G(T5^;qF`<S9U|34o4M?6w(+SO{PUeKRRo^_u6nmok&L}lf&)kjfxALp|23+To>1egarx*AU9;O@PFLX%<=;YRSgJqbu>PotD~Vm8ou)|uB&qqaXp)k(3n7<O?xgE<cava`vF;Q<B;5mGga?@CefD}yYxOBW33{Mlk)p~NOF=cmrHF*dsm?TBuKu7#^D-X%2*JXN|z`zUG4yh$5rW0pNu3;AB~ietOvS85ZptDa4}Ef2ZDg%_o-P*n=3W+YiQR{@8{#={Lh0dVS|tKfAPuO&qsr2!slu_Nyar$h2~17;>k#!3QZwl_YROaDZ0etc^oLBKN0PTxDn`+0RR9>Pk=ssL6^#;$~Y2!bJo%m;^6UIcdxYKbgfF+o2z~jPtS@nD>Er8mD++?3r!g53Fe06#SV}#(Di_(=1MdZ5$tegU@#t!hdq&sqRSc?{yq0DoP4_1hjroe#lbij);d?S<3v}L_v6Nv7;rH<p{`s`rGnO*V3?cMjMgPVT&DB78gt%%(`-F!^KsX7(U&eaJ?_ZR;_K$v5vhcjq{4jzGz}63#pFRjF@f5va2FoM`;-;>LkB7~?{3=b4gvzuND@ak+(uoDF$wiP2^n4ni`8))>W6<r;3aCz5|dH?GM!qBz~OM%y}J$(j9#3y7N_VMY+Y+SZqyy2F}SS_j}~=0G#_VKn&l#N=u+-l`#ym!*XC%Rl>x@RSs8$EIxdGfoDk2x7c09jnY@nMl?WC@Gv(++IGh%$KpF>M$hlw+D_`S8B2iOVF73Lm+m{T+EF?Z%mz$a|?@-gYAknN6Ziq4DrVES}V<GSzH#G4$Il3ccY%;b$(H${{jt^@m6^`}NV28_asZjb>>-1$=5nO#mISGk0t_zFKwwYY-UK<Vzi;9YN?*@+E;0~C;E_XqyL##--%$tn9CVX+tzhH#>VY#mBx<VADCgYtZjdLI8vAeW)XzV7=E|QyVyt2V~uc2GP-HoM?-~d8J1ql%(CLGWeC>4m3aMV1XXERgupSdyULz|<#T&WlZP4;{&stSsE)~3}nddl~S(=K=Q45B`i+0)VTD}O0x#k5xkNt-F^hzE%V4qj_$ND@gxNlNRj?x3q%h!c(8{2{fNY^`M$kJcKsl{z!D)+8wEM=2{FAV@^?`?Y8QE$%vpXnym1GuS$0aHOQ@COJK{FVe3fywxMqZ99Z!?+*EjEqoGzcW&-CMK?XTD8nu*fFjXu$OH+-GK^vVy!(-y!$<m5RPckah7s)nT5!Px6Hs*4DD6ANPrpt#@pSo*HJ(bJG^)1J49rmez)R2Og_#FnyRf`aU8Tc}3!mzg+`F95ftlLzuqhEDeuq!54l%is53;J3XJx7CAO0W0D;wj-SD!vIWovy-s{X@_pj1WauawGK*_1~qA!F?+zuFjWWJ;@wVkK<!4FE10heX6jP!RL6%m}1cs3f?#EgAp_0O$a-FaQ`Dk_Y7BXgC;(WJw-seng_klZsD8)IcR3OA!&pLXJ2C2_gjmfM75XAONhUA*I|w@MqD2IitX@Is}@ipx9>|4YE95G6<YGL&~}^A(M9;l;iOjo$4E(=~#T_cyXw^p@jgTMzfBZ={GVZDD9!$hQDefHh9}WQ|p?jt!SqTJtXHV%5^Pat*|iq9PBVqNgo8TVa?myP%Qk9CNo40Z*rn?h&mjq`*cuF6+vOe-YI5Nzq@NaaAy`QOXwnIN30{b;ecUHd#Z^9V285}whtsZF6%g<8H53HQ^L|zVl^Mkt0E!_FSd<v54|i|Iaql}Z^7HZv2(}l&!MESK`iY(5Dyv>fhwcIupdNB2#1RM&riG6;wfkvzBTlsKU|1}@37X6^BQ{jjsg`fqT2GqM(B0)LxjjcKjUrdVLXCh8k3B8X$>|jnB_2y0J?nm<OA+@oSx6OVq@?RiaGof`CB2-)UEp~7*f$@vD2FGPyn&ro16!V&zXEuswBTf3;3>YF(=PUG~*4*Gdo@`eJkJf;$KE9VT)$aQXyUcmU@Z7)t?BKZB|d&xl`EKzA4lAmc%F2dp<&f^43xd>6is_dPe!Vla+;zQ1la-m?+8lj2v_{lS*|?(=-cGkhHwBm;D*$m$)QdX!M;G-TwTc9z;Pm>e3ajV}xO(hL<Q3mRiApfggr+F{8S2*`mqe`E!cZyVLXUwz3>APSCRhhKEKAF`}i*+9qNV3HCSgs4rbsC$9OD!P)THC`9N<!S8cGYt52K9U)YFsMC-2j<LK{(Flh>>D8|qk|DSHs4HhI(r;n3oH`Q3Oyi?${NZOGz_Zp@3mgpTG(*7y*L7gRlBaG)Gj7T1!Z|zw$iit;(p+g3YfxcpfEifxT~(0-=-(p?q%Ok%1Pf(O5tJ!3VOjZCDZ=Oj%j_4{Ho;=e@JO|!b5Q_M*Ol9vgSYE%i%nP1LQ$f|UeZ!cJw-5|lc+q}Z$I~ZzTsxi5)hT#L9axM7AY&{Z_eodU?1yjSPcX!qD$IEOe=`xKfB(eKS@^<1L|U5AU{cGr@2#BL0H~%uHMEa(rm1M(ZXGqILUkQ_u*+c{UfAzMmvLR6^0aJ`apJv*MMq4CD{UOMf?CXp?&5*0CGY?us(lkxN~)&0&Nph4YDJtUU{S2HpcH?)Tb(71%r3P+FTt|E#>u<kykgp#6l!g7TvC|w%4`RY_HHP7)EYOhf&b>ErSsSv=3WiB3TuW=>rObyFugiGhinnv%|_I5%WES%51bR);D~OUHEPt_JH>XCQd4hh2<kPAdO9&QV0q1q1qS881%H9R!Px;x|-jL2qV`&)j{&CR9<{y#+|&&fg<%wPk_JLH%j~UDW(kpo_{zK<L!V^)ieg&UQ2dJh%iVno*H9F;?SEIm>fxR3+A@>ID~Uzp9)FxU~-9T@1%dDqllbmUiwI<Am~c4-I%IB{%BrtiNH&NYL($Ac`!ay_(YLTRxD69zif|*g>EbH$dRsnlq_acZMrVj+<3#dp<Oh2Y?he&y&7ebwjeIp;+m@7Kxk&*gnp*D#`}=9A~;IR7ymi9$dN6jM<F+Hxt*7E)j{iR>P?McsCB-A%}7>mAjjW_F;6%ujlynhR)F9ViT*XJqekeFyM_uD2eSg7OWsMK^nX$qHn>E5JHr}*6;L@=JT``0p2Am@jg<hV$TNLH)P;;>c59%$`T)Qb*s^k`=(+l9<3>>-wJv1mH0v5w8Zjp13AOEluo(asi&435lc^%fWsY=;qX8*L$^^8LoRO=5rn;q`oZAJ)0e&S&^U2HsM(FA%CQ)21O`dRqd$WhWL`Oyr06hR*$W7-k!iRjZVF}9bR6{As$WQJ6RQGsp6iV%*iyucTldpV`VO-aRzMFo}M+&J{>vA;Fh{-hP1Z`FTt;^8;Hp&w|)EXLcP*>*7Suc^tIn>1W59`HoW75(;6oTvvi9BkEz^%=sknQ4gyyU?Eh!f~k?{d5BYm*SFIT+5p3BH7z4;z*402I(g43eL$ViV=<;9!evf_usi$Y#D_Zr%c3!5tK;gyn|0#}BE)?6kh(Rlg|%oAQ#qRR`t_5cYs%qt!3AY2-cK<1PGmQ8~(rzSob60Bn;H7tP`$7U)=H$>oXyNnnpi#ag{8U}XD5k;*OT15N#oi-UdP^1w==Ts(+s8zJ6B+5AQCI;aKKr8SO7w7kmqWX~z#3!<EY2^d(q54>^)AWFwRwH0ETP*Q$IX>IifI5Q@;0EbRFJanAg+*UKE)Qr9>&bxLA4Qe{P)em-Rqkf#AoTd?&YT#I3v@{~{ZqZBV>4Zi#v-pYQq}ld$_<)iY{i$l(96m_Q&%YK;X$7X62Vc+fppOv9e3(8fFfP5AM&R4~;47ubXRsl1=u1}!K9s+27s2Pj7X6Ag5JVPM(WNzbOfnW|q;a1N&Hfl@v6XgMR%Ik)7}mqy_phA4YQKN+`Rp9rPF;{sfTn5RS}KKYR9%YWz4Ed(Xr_hUZ+r@&zM>PaYX+kDi3&qcd-r0;#6hbB=6C(#jH;D42!}_i_JjSZb2#p4sTiP%Sar}!aVL|%bVIm&*!dP@>$23bA&?Kr>_0Nm0Cem@=5Sljc4x0)(C-FqT3l{W++t@kgBO5u|Fi2htc!y@G3>-u`M)ztstHg*SSW8H=meVdS(n;IIR6UhEc!8^Zr;EMU2}%q<qNbou>+r$kY|21W_3O4oE^xa0K&5CIC`uE68J_Sr;0E4i&PNXlT!~3Wc-Wfyh*|&mm{NHrD=JXC&qRam#p;&qRRSKQ_61$r28bMfI|$0-N5doBX{_Ub^puB$IfNlu(}lKdsQcuYBD|<t5?~7AEP!1SK@^Kxmpb!<DNV0;q$e}c=AXw$qbMla=GArHqk9d3jm=3?t`WMx3by#WN|M2gn|?#&T0-e!m0;|84@{lCDnUesMTC{&Dey{3&=q3y`MhqLC|yoNl=ox$Nxl@pmrFaQS<*j!P&W2@rcM4@d`k^=i+Hf3^|%hzV>yq&~EEz&fRH)k@5}(+7gCB>^Kd|H((GLs<G`SUvSUq!u8Yc?a&ouw07z9t2`T(>};YFFFvc6z>xw-f_szZXK)ZZVdYM+GfUdwhYTOV+yz&F)p^^)ZTIxt*VR}!NS2V)GDDWzH-gvNfR>fOmlGa)@h_Hpf#Wxxz){cTV6vjXe&|<dYKzk3uOynSu$AhhX8=fcrFmrlsMmNGl-OywSNie|7`w4M1wLfR$R+OGKY>%@)ib&2WMkI>5IwD@mOy&Z``kFGYb;fxGb8vfy294?UfxJ2wjc87t!-9T+V9%Z+Av>8;N|xq?0Ik#59xYd`EzpZJy(Jk?;H)aj!~UwEmaw#457c%^0eYsVcA85jH*YcxPvI1CN(g>RD=QLhsxAGCg=Ku=XzhNtCLyy#s@vMAZzgYM?zNuOZ#%|jUoA6?GW|MaG_1@<8n0`0#Ho45o1<3EH04yUww~3TI0#I{dM2KnMb%y|F|Dti?KyF9aYq{ST$cx*nFa7PYS@I-KL4uW19JMuK);VJ{t3*rxwYcd(LT4VeBtq?f(M01}dnhbRjPuro8#mWAEPZN^?{}+Ww62<Q~fK?xb)$y96oWetaFQ&}6{ouQWyg)b)5$4`&&k*ifjAq!LH9N_gEj3anPM+CcJ|hh^a2gUB(1^znAu3Cwa`?ux_w_W@3_@avXG;bav_c!!-UgkP*0AX8s%t--0M5NbX;!G05D+kOD%uK+70e*7EzqX0E_NpRu>F?2fbeL3vOX?BmAFlPfeBMxJ$*(M^o+3Mpmr;8QpGMTHU=pqwdt0Foac2G$9=b*8U54^G~6K{G4kr3|`m7-r3taCBGGFGi4AvXd&9IMGulgpACKnH`Uob<l(F?~O9<5cI9956CPcn|e9z8XWQ{gZyxZss59GSn68MXOV%n3`@{?=h{?LgaDGw^YneHgh9GUf@^hnOM!o$fbEY+l1W0_*rUJ4$v?|17r3_N$6*p!Rl8J_gb*2SqlwK0{r2iAAMOJiY_}9<|kK@N-#QdP%M4v<xKBNwkoZ4lYsugj=LsMFQQz|-P&2m4i6R&=gCHDV+2?Xgag+Lq1?p@BJZ*B%nXbXxJJRp1BCJD1fPuBQ5GXk1UgfG=RFke_jwZ(&fINHXXw_PB&-trKr7OK-4M$kUPUz4F5}_cBQ#*`MR<pX=JGsgvIYrgrNESNB>b^qMTlO=*y25gvg#IG!ME0dtA#8`hHbKd6y9@cW%7LlE~n*WFvLQOp%5MXVInwfM#LhdK_wDnl>1CVk>C0>0hSGOk1?Bx*p)m0o=te$n=x9;Q(_Co<vG$?GG*(^ZY&+W5=TC8$7fU|Qa98)g)9d$sxsUMoeNN<7+;4xa;IoeDJL-1eX&A1fjRGgH|1`gbt}a9Q6wC0Q$Y0(Iu0-@V@DfsVfJ=?2?LNK7#YTcE77f0nzLEFkkvg>7S^mP>Clza=C(;;(i%o1z}_rWJ2*8SpcX4B3jWhWPV~P$VF(<GkW9as<qL=e!G1CE`9kTQr2Sqys^3V3Lw_5I^O%BIQWXvWnfHJY^wk~pc-4JE;^+`G!8k08kmA1iuecvB?$eia&z8I~V?$&zY##=ipw#C)k(6ihXf783{3--A(?Y|(^Op&o;(@^j@MA5`We8%#z-*ETB2`R2J$Q&Jo90;P1VP}JqZkoG8E2?^RF6i%cqfYVYl9{|Pa8jp@xS}w#npprBq9lm|M=is_zz^u<SB$=Z-CB16X0k=s&!@&$X{W9&pgk-NhUS&$E~eFu1nuBy<vEW`%O}!n1i=bN$ejj49b{n@(fxGuUMvCkt2%~Y?w>}k&f&hw*#3?)1W|BtCmgl8LC-e!YI_=oCBl#IA+J9ceKyM@vKqwpwnpnK#)<p+P*g3VN*4Bml))pt#VXL5NjI2c22+Y%yPika*_|dR!C^Z^Cp1U6yg1_x;TT((P>lhnPC784I10P%8)V;`sxd{5U&3g4!?O!YmWHjHFO#}Gk4BO>-Y1FIF7ugfcPw4uiu>^PB!F0<{tlk-Gd#hP~U(~_=#uy8+ro*?|=)`tnqRPy!x$GlPdMojQ-uJYtQm!WTVrgiJqHKvGSnEC31mTeYbds6G*5978nz`6qj}!M6N*%fvLrA8@^C=gxAf8?l$xN&~HR0-p&TBV);1=)DdNXImoyV*d{jh@dANMHYbTe$LiZWGW=`7X<<!`2-&*TDEV^8MMRSor}&au(i4NQ;f<+?xvSZph|}nQ?1hrfm^#K6Ox2hw`^R&x6eRpo&a^GvhK5Oj`i7vEeXnre*QeWlX#3b%9|eYaW;3`;C8_GveSQrNETUd{0V3ApLKV;RsvU^`PY@A>QEt-f$2TAd^@=)wz6ck}u1FNV;`$WXcG#`M$Rf@!p+owtD$mS_$5E(%^1Mh#d1dV|5qT`qd6%o9fSJX`cVGlWXI1p$k$(Vmiizw@(SBynhi$!cNxdGxnK16hj;}tX9%T}9Nf9bT0z#|Bf298Bl7KPT+kS1roRyUj2ipmdC~f%-!WWGdZC=7T79MjFf2V=~0P4wz6lAeY$<|;^b&xWTP2Jkb5LBH?1RD^#r1lb0Rd2JQJ7Z;#s3r8)&V`VEC%BeY8qg*-Y;gc|3qvz!{mni))Q1NlK}nHNYCbm=dE!494HG`_@CRxT=ev$Gp*io{-Z?F&y$x_FK(slw2|J$U&Jnv`c2flK!)pu(5MRDwmn>N!2nFZ@qX0b=s;G>+EQpZdN|e^&d<#-fjHPt{L&_4$eM6b2x-|3C#%~3UwV_3S9s+JVPF}@ui*Gs7QUVSWelrs9hGGl`Yl6ooH~y+Ok6mhNxMvm1MV}6bOJm3qHaPW%@f&T40%v(>NYIgwh*A1$ko~6(uc|sQ*o>c|#Q1Q{(1V>HNZa@cS`7EM0eesZW0<gIfEy#Se7%*AmOT#g(c%vCxaPQPPvnS9knA(eG)|}Kh}FRK)D9xQE5`=d%6qMXEOwmjBeA8)t&6CXSzeTz(g7S%*3&gdPq~3Q4HhunT}*)ajlVP<Wx{AGq0cF@3-hI4or2uE*X<6^hPKI}#(rI^fH=5-v+QiE|3(m9So<M5Yp7%yuXzPs0H>z}M(I1;5&+>D!BTw^odQlZxsH0OL2ID;2(~etnc1jeQnfD}bHe$^8vnKiQ|*;&G2r}%&sPxQ-96k)&J+^;5I@2@3(th1`Xy)tk;s_t4k2Nrn$}loPRVAleC56#ab|mF!yxR~!r#Syr50gkEG^6Kf~=KV$W{^k2ul7fey<uZJ**`J6wEeny{M-y^seV`<RJcEC0*RBTmk|2aLEkVj$f-7R@xJ!`^>y#pjIJ(=-294u|_s?63}cYmFX6S&6xUw)a;{?TjA*au@ytDK=$)1R_NN?){-}g=^KBu;<<S(_N8x^#pfeg83TuUke#WA8KN16`#e;$2|a|mF^u0+%4Sl=C;yQyIEixCXi@05kI+8|n_5D(x{=4_N|HevV1e&lJScf2v_GXiOhF=pWK)RTfKZXP(sApQL+x;mtJq5j!@w!nTe3JD{&a;MpL|OWJwB|Wlw;L@y%U?z&fV7Qw3Nq$ta@(~I4)F@bYT?4D5jfp7TLXMySc4BeMG9S!5bjv2AYx<6aa4vI)tx%(zk`qyxFlX4rEIwnB%5a+a_td3tjDi=!a=e^qHhHP7yo9^4xDWE_(rZ4q;IVPVoGv^L*AD0l%!CG?(r-@^)yM@(f8v3P%VMgOnj({v|cxD^F(umkeE%PGUl^twhe`^+q@gLh+dcmqYlS_0ofF_=Jb25f7E8MR#xrFt%}KuIS_OU`7GNRjKN;7$1r-WN7UqEsACza@{ML0)@yiY6@fw#W}{zAI*)rr;t>4Xtg@}GE7<BT$4{7<zbEG(d`IJiVA>S-(2E}DzhR*QV3-mFG-`8&BwNu0@Tx#EgRwDB$DY6qKQWO5<_Q9O31DT0KA^MnG!WP%YwH|N^9+sC<md}rK&jP_J_U}-uP9WKY2y*$<pm+6<jx9S4GmC{TK44uc@HW^_+&04}}g+nDu6cCx{Cj&h7ZG57~fiWwDAdi+@H#TD{M9-o;QCUI2XR2IT=FQk4<a;^^x;AtK--1#*+nr@nc9Av*57whT2HMa{Wn4iR;1ULQ+j4$d7H^%!D+)5<-O>?DK2K$Ci`1(_8$A}%IVpcU|Kh)TktT7+~&qj*Xx4`Mc@Ha)lx#KvQ8YAXiV$2?eN7ZO31U9+&XtS*=)s7d=&C}rZ&gsJp@H;H%!s!E5(+~_yLc^g`Jb{wF-#|Xq@`iMck?r1&XRt1k4nm3VSm!_f?<|gV3&-^w~&9H($a5zy_xW7m5Oi}n<%7`XkoI+?vWP};ECY16MhP92E(T#$ICKchEqkK^xt9oY|r&5Xa-Q*(MDdpS50(7ihxHAVWlsXH5EcY{U>$J#|c9o95Y6K@83Eq_G&yZRaCS|*`HNN{pAbFwpF+F$h${>GhVu7Y^{@!p&+sNa_1!%vXEbtsIFwsT2*(23BBw!+O8{0Z4d;M(YYSPpX$yB{Jw*@_USo@f2SVfW0>&yoH02N<6H55vWIJut{usVjg$&^Mn2R8wh;&K=|G#3lU-fOYwdz>Y5Hn2xX>B-JpSO^oD;VQ<2hQw^vFoSQk(}6wtQyV1aQw~tNYfIZs#cDZ5<ft~N`jX=}?NlzX;u6Mk=jaj(W1&gTIGFzN%>_K*qr#ur%=yf%LEarrcGR;>1P1;<C@D)&U8K3B0ox}l9`vFfoTxYlIK6k)Dy@BJ{iE%)0{!wTnhvo3rKo06%vP3Vgf0u84ZV31tV1&B-4hAdNmW(%Us_T><*h6!>#}8g$DKRmDf0RDL{YGN80%L!11$SF^-xDO{u<K3k<PqI7G}jq#N;8t>;#-f9b6ERE#uD4u|5KDD+U^Ule!o9N+P#S5}W3VOLU&?V!4(+Hl3=as<`na`Ge5`Xr^$3K|VU>tZQ1A{#Z&(1E9^o(+e>Jh7i4*Aka0|Bgpo8W@O&XY5r>+#XqL2B<?p8vJrP2+-@%1Wwg!eM9LtHrXogVapmWOAzgyUe?biI48>9H`PA0|*CxgffOcFAxMG0tW=EWA+pCe7T)&o&2ue(dFg==R95Kns5fg`hA1@2xV&yLqlbT6dqlU?m|9T7yfo$mzleEJ}AE$&NDAR!td4H$HQu8sg(<nx~OD;7T?*O|Y^}QsxV*6z0Ft(sc9KCOcApIgvMgDmxr=hDqMk^XPV1<Y|?EZ-=xnTOU-_ZeJ{Vi3&qh~<W9c~PMT*<8RsTp4{9~)SRV9H2f>807!^w5Z+29tgeBnrN<JQ%EFSxH#JS*ZlKwv5;RsxOE!(fv8}uagf|Hkw=PHYr=AAM22%cbM24Suw60B$2$w#`>Ot;KO;1XsFmB_}N;_xigV>D&5H!QJ<9~qQcl%S(QTG1PfCOq&tYkxe%=3oMw(4SK{@Wa(eTC#&}n?p#=I5eh+YYnUDA0Y6d==q6{(Be!kRCAoOJxd-_OIf*aVR@1<;x{E~alOtUyq$UPhr(l>J<1ATB-x{tfv(srSerVXT_ZLb8N6wST^gYg3e*As%=<(8*VHaes7HLTlY&?6%?zVM7A?{y{@u6s>HrF%Z%heaJE!9J+Fh~QS;y?s|7)ToSN<6fVtdEf9PcfLesb#HpikywtSLjWlAfJvb`%M@z(M6xxc6A4Ai1y<>Ij-k>BPeDDM?vsv!jyqhZZG|_!_k&pl2Y|X$)_D{zn`9c<#q3Vq<jdL7S?1-`SESd*jQMHw1r!{uHX8t7NAC<|W?{iaP2tN*1j112N!t+<5*>7)40lLzJR{27)%TrDa2$t#fTurN0HHHMZMThB6pV+5_N?^MB0^DF9p?hmBU29PdGhYjl#_63lA7_A&rFCq-i+~OZ+qxr3CON$Cv{>7iX%>`nyH?=Twu#n-CjeGLMym5OB~cj{$pcCMj+3JGu!x5W3?;NDWzJlZQwuVBe^~dh)-YV_sY}`siHDB^H|S=$2SyB?wgjbhHMJh2IV6s{ez@HSBi{kbj$VUfZ=<-G;5zP4RHS92@;<^^rW@7dQ&xv=zF4_g;-bpYxzS&v2?6Z!0Qo8vq~r{&``Zm6DY6wkU>Mmd^y-8B_8THBQ@_BcA5#Dq=wM;e?MfyUIhIJo19uVX1+(SCt$PQ>#IkSsD4Iv@R>)<>6>ZV-6Az&95_w<PJXf%!iiK167(e;Jxb_qlnkh&RM0F(i-i`~rUl3~D8z2YG2Xfcd(>nB=!g-B$(2#(xQ1$l1;EHbszB&T<%>*%GC&$<v0EK0)?Q{3n>#v4NxUD?s&ub>Vd5#}W>FGjVhe!2T1*3SN2hZQ{rA9H3pW7_Vqi_Y|9AQB7nZ^`U7KodhSE4L*xT|F4UW!?>|zStY7rU%C*b0VFX$UWe5qkBqu6oDs>P-LX8a+xBpY<=h5T_XUJIjr5MUZ!Cxvv6ch`$1wFtfD3z=TnN=P3Vr9NT+eJx^H148nD+ghg*p&SyDJvB;4C%D9!mEi=+{g<#6qUlLtpcItoXe(N>6VGo=vJhCY+%(V1t^TR5Mi64Al?`G>JswkASa3QpbAkrpqBvqS@&da1dsxZnX}KINGd7ZK+wGDcr10q?W(xT2$o)R{$w)$zvrFgJ4BGKS&p{d{*&o4w)A9CLs-;jm|0knBJ-ue0gW*r=EJ|!qdr5Zm%tvfN0-GbYaD7fH3N(H-wz%RiH#k4wlXL?1v0+<#X5cWxVLTK26Tb7Q#9vy*X5wkATCUDr;lXuk&nfTAk}~jPElL?BQihGOMOOzEJRwY-4*`>>uy{>tRzCl`f;&~z)0O}wfgx9Qb!O6r+9cj1Di1A!Py|c7zksg%n&jr|qFV?bNVg!W>**=k(jwX?n1@q(=^o0K$)kIS($BfbZL9Blgm?!h23;}A@^J*Hv*@?~zu6vfV-^q@1{nkS3A;rhH|5)&R>5c}VXnZHD1DKCZz+P_ehTMW8alQyH1Bi_8Y8gRIZ{wy+Y8%1YSJrUjEutU{3SI{F(n^m$<2SsJ9emY9DpFikjLe53ke;BXr5)^#ag-nNt#YW;}FjDE!IoXT1fS|sFn$Y>&p)cP??-M2DqlL;x41knm0=<K9fGi_gHF1%`r<><4&lC{zoa>br$b@Y(^>X>!D6&F^u|6;i314$tm@)I1&ftp)*qnB2ROu>{rF??)AW%KE7)VxII}b;0M|4)zf7*(@@W86-7}hT$M;?Ek=~~(ao_4We`Qt#D<Df8`%EnbIYxPpSetxuH=OwYbrNWXA8K#x~GwWn0zETvLTaC(wMD_#$HWSD3?;~Lwn<!Um7o$O>X^#vm9Okjh5}g#&OP%VWmxS@`R0jd_BeB@?`QmQUup^%@SKj;Ai+{hy|Z|)!j3xpnKK)LL?9tX=vH(({(nN3pAF9vl3v|r(QRg9SaKf{}Zx{dL2_W!2U!Cq%m19mM}}+15+uS*jzY;ca&_NR0Njg6aNLY5H1VBi0l(9`^UI>ZVitt$5hdK$sp6#WQ$>4b}Pa%%LrU9OKHWzk4yFCJb?N*b4pXtQ}>aZrdFP$>)y)+ytd9fz7?@F+%9u8_z`R}h*<HfnfG=o=>ZQ~eMtU3NlHJ^IU(G^lN$G{aPkBb))NTU|MFt{QS0)e`&7!x6jh&vM5HQPflAiBc@YTz)^`Is4A#nE+yGVqWFYy~{;%|YK(ca)=&y^Fzu7MpUo8Fs@}aBIfK*yXSQED*aQtXT@2hlG>R@fD)(Y!*Ib{~dHu9O3A4+TKr7Smc_<CCl2OR^tQ+r>XRbhg0hqDOh7j=-cQJqe$>e5TSXw3G&R)GN%gT9{<(8PAkcbKW@h<NQt{R7j|%mk-1`OpQ$Dm@fy6)~jN_p#s^i}|d@Ox4m8m_G}+1yf&rBk7VnlzV93$48r5>O?_)l9}+4(d+$8qt*`4#FI$GXnTSQ?@V|GuspdH`*=e9inTruVm-LN&>P<_*Mf+9ddtQ}I)0c-dEuqj2--N6!WOLZ)tu6!>W5MN1X|h894|0VKRr4PD5CRkXt-cO+2&(p1K9ZJXY|AenV`ZC0=`%X{<KM1V(gSF_i#|?fV+GkSa&o>d|@v?yK_SQ$*T8bUgOxnVQ{boE94*z(a;e|+JKye5?bZzN~ic?zax^p>lwA+M@5yOCmX}*FBO8ad|yR;F=3*Ynzq0{*d(@BqnEp$qT{_MzMgMiYHvqSQPHaxPIVUFIvCtaD|{Pfs0&v=QLTsq4huY5zo(DZ;f-A~(MkxauL6GR{6{NSCZrXyiL@e$XS-sNR*g#A+-pD}ZW$Q2PdZ*J4se4Bg!yvv_6nCf|JZ>e^2CLLl)9yHor=ki15!#0^`^BU>5`vwA|VBqw2D14x%i+OI{#hX52#^9iyEF18?0drQNw_vu(Y73UDdkiNfqY)6I{qOIx=Lfg*CX>m_My94LhKm@ub##P+cV8v>VF4^W<9$@t4<M<8D*xSv|Bx_Aia}wwZ$FtQl1WB@_x{JRx!EDRF#7+R-KrjcWc02>|cwbA^zPGHBWfD7J;>R_K4)2}`Y9Ty^B7)`eZX#0VAESgSWG9H_j}0e46w13Tg~_+)3Bd`0YzoT)`qxGVU?1>~Kp;u`C-2CggCj>3ce<`8S}7q2pQ-q0T|LbwX%{GBj*Hy3#|7Szf-iw#bILofRQfjK?rta?!5gm}oMVKi>z8jAKp(f6|UmpgU^zH`V@ck;v8jrF_ETL=ja-B@=Kgfy1VWjiI6!}4yQqXj`QEXH}TO-Fx3AM0$t_0A-R_(BzlBjZzHR26?RE)ZTAs4%BKy=yVZWiIUq3T1snak*s}71?e!b#4@X&xYgYLYVYq_t&#F?75b;(QW?Z_?>f0q^Z)b{b68Z^2N=;BOi4m2oldH1BC=2tM>=``!=(So%y0^r6C+iC<-Ra>9Nx(ZZu6%kU*aiJNOI1*P9U86-$jpO;v!cg@Xah_fi~`T5BLUKgWnk1lxm3K1@n2r1Vn(u7Tq+Ev7ChOeJKYK+pfDmWNLnqDWj(+t9Z)OxkW_H5C&;jrx?M%BSpP{d}j*rGE1@$t0>M_RoNWX4}}QxLFgBtY*P>PPBvU1)`cIGnvpJZgT$=LWcX!lS<F@yotMI<5h*j!4b2qq_!w|YgF?iy<h^w72;8{9;PK4Raq&zwmdA!(R$nhg3yrNT#t?Q%EZc`<?k;h`|LXG-`lB{c?q0&7U6wzy;V0+Fg8lXg4W5{XFYVWviYc+TZSBp$@m9is-ypL^M2*Y-7VUSOy7IG0SMYUoKb_0DaUn#^&ubZj{f1W=g^)OmG(4N=j?uQ6{Se0#10hq;|7)SdZ@o8-pV@J?c4$|HzaVcT6;*hdk|#n@HzfHteFyvRge}DHidj>i(G{u6~wnHlADaDe~`+>IAduSL^(6H8(G6QPZ=ZFU}V0b4;+p)@cRfQN9F<!*)dr31So{n*B<-169Oiu*AVYhTaul5cTdsKURn8EZ4I;Mw_=z6?&Bg^lj5{$79zHh&T-I!W%PzC(CdSZ25lE2HzD}sDf9Wxw`Gy;;0L^ee48DQ+fJK~bTiJ)a!{<;qMgswN?S2w4aL~_Fc>YKw2}`PJ{sCTjmSvBbLlt%%`w-kpqbktR@q33%)66x2_imLZKX~Rk{hCfC00P@$9#MUk8>Vw|89#Y4Qet8M%ZhfKX7-0d_dZKv6|oj<unkxxO4r)?k}30#ln3_#)Jea<};q=X$5OW<1utET{Um=%*-PHO-Yw+_lF7+p`~pd1ww(=kRYHCRVpv(s<G4BjR~??J8h=U;PJa9s_jBve2G$zCfoBXm)}t+PU78ehZ?MxXYW>;OO;{i9>4YR#;D9F5_Udl5IZmpN_5G|Kb;j8RBlSEjE3k*?{vP-^PUR)%I;>WxNIbAXI@?Qy?Gp%Yre5_N9h8Rw3M@F1@)YSB8>no?|kSkxlmbIQ#bsT@o4X-PJ|a9i@tn?BZPtp2=TV1M4#(^l+7_AkGq#z&!oZtJR9CaOg(8$O5CyfV2I)$8$yS|A8;IS5cl=!*7X<b+`4$D6)bgox;S>z-lk&z{7sENDeS#O%y*cknK7p)MRg9}+MVmM_Um9`*YDc?SlO$#kMA+`vKRpzjb4w5OR4t6yGm`t>(+lX8ej{FZy~z9!}rL92531u6SX7gA?Y7&*@&jBO!p~v?)aP3|J}3$rT(U%TEJd~g~CZ>HINT*5~+Lz#Qk_ZiA{^HtHcp-s?s<JK$9fs)lA<qqGFIi?ErS-3mvw($VMxHkf$IhC&~y2!~g#hD466@Gdw$-)z-h?hZ*;RwpkS=Lnm^~jvB74c}MmFq0M))2UgiND3ahC{hEd*S!5Q+1Dak?Q9kr~7`}3tZL2S1lRy(aF2(uUvmY@uy4R7ASP!RJC^MDbU_0jbBE&2laVg*XqMkfNfQv~GV3t1({3Ap_>rDf57>A3G`9VDqYHcp1@2qDydysQxG!ew?zCd|Kxn|;Ua-li`;-1!4_`^U6taHMTQs42W`+3aH;Ww1tM1fJ@V_VH68k$imxu9=5=I359hMyKZwvZ&}0L=mLn&ft{LEgxzY+BV)V&95%M1Q6;r@Gp|w4veImm`R3>nU|J3(_|Wy6`BEg*#?wDW@)Pe@x`_TUM9M(6^9!tCfXdpW5EIbU(?OZJyOO436|(+;$?HpmSj-iO1lWmn5)<Q*|WFpj9Xi0BIkC_LAx&uKfo+HpL26uS*8{HCm$M5ivaLyZ-6ep4Ni|*Jy*1<#|>fg{9J8qw@Cy>~a8&r(J<i0V<&sn_bB7nh7okYkH}-T{0;z@znrLz(p!LlFVlzztn{&c6vp9!pJMZNl+aOcSX}1K9k`flb{Obt4m{c^1(d`B@Y3*be$bA<r9(yu+<b>F_N<-#KGhH<R9!t!lyf65k!}hn#$!!@hEis^gYTp!QQwqhYRwxuIyRsl2YAeFh_~5=8Xp58x$N1PRJUW2I8wpKlnql;XfXgkMM^;!a-K>Og=i~TnvSH6?bc-eQd8XIJ5PMvg;Ep5ZCIq1BU?j&AkB6#Cf!EhGY;F8WLL?Tr~@+>BpZx3T+OC-}nUFv1wVJ|Fj>NMrHvfUDdMvuC@<odpByMQYhfTG|#!7gBa6VI_LF$K^8%QDDD4-xJyOaxTeiW$abDhp&<syPj6s73>6d#_M04<NuDxSzy$tNZsOCp!d2AIA+d6{*dO_?$4UO?h1=>b#+)vf9{pfRwDiyg{#+z)o)`0O7SN7eldpL@|I5yZPzI}I5r?L$>V5J}$Yxr?0F0fdtY(dE<XLH>@O)*5hQReFj63ZL2<&8hX+{jXK}ZXlht<`<aZY&2Ner3cIOtR5n8y;Y=|S&BwSy!8!aHiF0H_?qu14HQxAZkc73s<bT1a*`8xP&l31;yZmZV&>wHlb|cWn3v2cF+Rs_>cL%nSc$AO!{_P8&NTNU%RTY<Pc2f%cU%eTHUk6)AKnC%}4MQ4a6}Kxdhz%^MBkyr4Ao-7ETIjNR0;ZcgQ3p<4eh#(egq=4Q0Tmq&#iGmOfmPYt3kcor15Xvr`@MF{m6V&)TcaEVP$62DGxEq3UEyvNtzE~rs$$FRUg4BjU&J$ES1&g|HoWxdtZ|5Y<AoVRR3<g!K5_#J$*N!{Hn^eRm7j5plrcwZ*eJ6jiKLYCjcA6d%gcTeiS{^K(kF&S-yg5<o>2K1El2fa4H>9Wr?<WpsAMNb@kI6Q_gxs?TBMqs>7M`0txCIbX@Qd7bukv%-HtHcg<G0@y6F;4J9C!*60f#^|Z8Z@%mcnVdH@yYRnB%W^pA?70&mDWktdp&@qCh9?;HuV^&FxO+Ecx%-Xy@pU1=6X$8<j!*UrDEys-c{^W?x~W-Fq?U5SlY0%9NPbv$Unne^hg@!HA7J?MYGv6PL3_KNG95ni9~9n=;d4(X=!E`>7@l>$L4~Jd+`8fVQRs&%xDHWJr%31d3dhR^)cyCnCbp)<vswHZ>6CX_mLj4wfDms*-Aswjx;j_yBMaCSrzQq!akT?DbBcxvVu~s7h$S;y-TVMn+~=&y+yjjraXp3yVP>V-%_(`3gVM;h$KL8)5!W7kCOEH4lhVlH7wu5^tNAb(C!asdQ;9b-kW}z=0zqsXy*4)&k!!h{Tq~s!60b7AsZx}UC*`CzB2BW!)%NU-XVb&)%v|gt-}<L_94*7`0iR0!-|Cx|MHR71pJnW1KbwB^n|2=ClKkvpz(F)A`=`_ijh$-1<eRuz06+4FUxiWMIHNlehpBnub5+fqXMfXCPqfqTZO2ydUYc;_-pcw$DcVS0YFi-peOKkxu*dtRW0(y@<nL$z>^xF{ws)9ca%nq)3`QV+=g#B%3~^oWBr5D5h>L-M)q(}^^LH$n>GRmX7Dc3{{@+E9wOA>SBLB?@}upu_-}7iXXg6akPiWrJ;Y=KO@%wdDojQnn|ZW>ch6ES7eb)h8vRs;aF;yJK(CX5`*DAuWlq>E8VxJruo+|2UMiPCr|2%WtDDZWGv_9H0cpwJauKD9dJ|qRdhBb)I^I<}!YC*wX^oG!<s}4|+o@^nA?GRmBKPfQRx}{~f1z`tOlaumXN&|%X&84o(Sp&6qU8QG3XLAQh5Fl1P=TPp6SZ@bzbJ~}qlJXC9;T*$Cs6cV&3BgSUv%VD*NI>$zf)I_M233SBuShHE>IpBy2%j@);HKKCbeN+v3|;Bvc=ZD%DN6B%H16qY_ox{ZT$q^%4aVd?=PCq;Krst{+a7mExGjvy?!UP7Km1Emqbvv%gu;}6;7h8jp+ACc8XQf0;M4I13@GhsoC0SO<>#l<%VF|klhsB1jqWy*I&e|WeA?K+@by`t^R}6xmC8>7Q(kOaKRrf<xHxKBX}}~$(>#eUQL8Ol(eDSUTpw%T&=(wfSZfd{R1A7+)rz*3F#ZC*;Xmg+0|`ohe|8oL+iFvVfaJP^};_&ni*9C;OhB<%GPKS0mw)z1RdJpg>Za9_)lqu{}$iUPqt>lv5u~IkUpDP*=tzOAs2ncLtYsXmiG!n^R<jml?fgB^7h?3{bq|1#B8q3D8Z_GiQmD6>rB5Kme}%k?JmOH8wiGF6?V!1B*z(Nr}c%HIAZ=jh?iaND7?w^FlX#l&`e}I3}EDEeU8s@HiQL~u6*bOi*v@tfHagtuJ)e6>d*ADDq4tFlu#-}%qG|Z*~S#_|5CcD=yMYK6=Qy_c*I_KZcE)9>ZB}g{xDGiYc+HMH7pBtYE}e>pWY2x#*2#kI)A;fpL?2{ScSn=07(cTy}dm*4wY}bc!u_7j0zjK`=Ka&lZd#+RS&qT96*^jql)SA_ZkmP!tk!S!#FKc`d7TT4{KzK#aODwFxAk3z&JtK0~$M6tCzuJC?ucfNva}3m1=CapW~bJ+E_-Cr{)G${36Z?;Q9wUm=mK(q(wu4<{LA9{H)@K!E)xrUIaPQQnck_5o5}Oh}qb8+08|M;`Sf%n!mw33L#YfDzBk&BN9nAA<!7O^7te0EE8lJ*hhhj^<PyT?*=LMR?Jhaa7f>MY`47D@DR{%b^79U&_!!?1g(WK9S49+p-0A#S@^OYZqahN*y(x^PhQ361UBgq15L>Ekn%P#HhNOA4H$>v40##BhkV(Lx)|d&>Q(|Q9!Y9$(vXU6ZMUdNY^z<YQdzYZ0h>M=f52ftzvd5<m-v462Fsf?!W^_dykm4aY%g!sl%+pq<VO;KU}_h{7F={uigoO4w)rift7Fc>y}g1v1bGSlr^{`<NKB<u7{?SJuk#d-+W!e~Lye`{1-EuMnC6jZTLHm|cav+#Ggis(66D3oOyu<>fT_a#uz-xh{rMBT_91p<+PIYqoVCuoKuzc0<!ty&N<`Qi{R4c6P}UW?Qd*Bwf>?md@f9kbf}4jTqEZg~>PLI)N^rvvB$c#7%pvJls0>RI>1b*E?DHev(^)eSXmbZM>hw?^GNZ&C%&H=J3DsIka!R^jtxQpl6+igI)xhhB_ltzvTA#}DLmd#eaJB`j`)k2q?`Hx=(|Tsa!E?4WlG`83fWM`*ZcJFCGtk0bTGv?rhGqKnv7(C!fT|FrR^;CG!67$hHyP1-NQflGC^P_Rxw&T9CaP+6_fM_zV;7K4Opk{jo$TLDQL#fRCn!VzF^Db#nM@J>17XU@Bc8^Z6nT^v4;|rE{$ZK;qxx?%e(aw<aSrZX`@z307wFt2!j80;gpE(cGLyv;4`|Q|dTVVjtL<%q<_RS&Vd;VwU^epRg!s!t-;!>SKsPc(U=o$Yi*o4x3{8}|mk4{U0&OCCssi9kB(RSio;u58&~V<ojomfRS}LjQ->>#eM(5HqSdb~@4wG#y0Z?m}%$mmL4<S(8J2>y|@GJSPivJ$@<ZbWqaYbRV(M0@2z&niV<VGDR%{VtVXYjU8+h!5hw6FH%X+%mjhG-RzV_jz#w&e^}k<XO0Z86t!%Fg<U#qV082uGQg&BW|WSpEv-2IzHf0w|U@bGdL0S0rWnH;n1$C4UZLsya*jx9XuzwNvPZ%uuAAT;vI2`WB`YtU*eCyA+RW6*rP|Pzh{P{@Aftv*}cp3DO!ygwLl8hV2Z9<cG$kbu~6BUQEVDp5j#^v{W<<qmbVOL(YreSV2EHwaR2HqAnM~oPq8?rIMVD>zTVQfGIl$k@wLN0O-9AqFd&EN5D#bkpVeq2<jL=QE<t}W}1%6QvPJXfP&{$*!#->yVvzl_#u>gbZ8}mKa`QWgm@b9Ofq@NF$-+6mRl%m=ld+`v%pR@CCOG|SF^nN__x2|+^ynaXQLi_?E|F@_es3j&MAj+{pPq{Nw#;Ttc#!_C)<`-3OigG#LGYsWPdN?VCYvo9+C8b!Kn<OT;l)*;`V_rHG_w&1@NRLd%?YUA=InH;V7V~TeKCgzjJyYgr5x{9*@7GX7}v^gb?xg)j`vWIA}Iw8*xL$ooO}r5|CI{m|4xG#-}BMrhrLK>$F7Uj!Sj*g^a~_+;U*gzi)_$)?XaqAr%T<v*lM3t1j(<c>ow?S?TO%m;%qWg)4r~A+BxHL?%OGgSnMX|F+a<!xhxiK3Fy%>Kxf$=t;1tagO}0?REWzR^FN8%}{klxf7=$B!p+ZJh33gh-Q@9v`<;fc;W$88vXO9sRqPBZx+f2ZfRozysQE#LEx|{Kjd2p>N`rs|Ki$<VRP1TSsr`YFlcMrDH;YF*^D}KrgXYw+9EqLVe0)5c$t3JdHK_)+6h!sT;u;;NEuf}fP!!~-AaT~egOq>F52a?U!=PDDXy@sP%x)<yCDnR+YX`y-^p!3ex3%gI$F_Txj8Uyg1`3LD>1c7m-xi&7cWSKn;gmA#@qHE6?K#Q4B(}Oz+DhGbi9%(s+%<Idq_SE*V+e@dHIHFxr|^<gCHoubIzXA*eQC?=i4&+_L$0SrS@u28PS1Q=SbPsHkQ^VzHytrH}LfKTl0kOPW$j(a4AGdlG$<Q&5uDo@D2GJ#HPsAg9<vc7_f_>&jjcDA-i?-4692$5;m2??MN_?AU9p2f?6rjEYop(1$@JozcBPqE^`CNG^o9IuWi5Yghyk--hqt#%$p1Wr)W_*%Xvm)p)!9uSH~Op%?@fbt}bv7<K*#741yyL5hG}Hg7XI~Yu1XESM3WTe34aR8IdlX*mJy&Cw5s^s5<e1?F4da7qfOFp1u|w5glmvXotv$=eC=d?h9CUw>Z^dNe;a^Baqp}TyfB*FffGe1F)$>IEYfyMf`&7l;5Ji_IN}?%k31=E>`U0;zX$px<oi_6}NgR?hEnwMJ?!9H`HdaS}qXMLM@=vA>gG%-R|QR4{W0hu;VGOf@E%pjuO%qmcitWRg3Ab<v>xYi1{(XqU7A=d60d{*`zaY9=Bi3;q#zdNU8`Uh#O03s`=Sl{YQXuw&4Dc?Ny>J{1&;(6%4s3+{827GQ<evJU+45S%RhhGf`0~ZvJ$ycF|NIBNV$9u+^gLSjXT@kToSOdD9&QA*ZQ*>$W_ae=C-}v~RzLWv8(Yi7R_Rpo2(0`gALV$KAo%xjDnq$C<EI;_y_5X&fR-IZ_HSPEs4vB^qGar-EiYZci@oO#H*ApB{yn?2yw}55seqUYV=xGILSg7|gkJztiibF&w!3uWQ7x)IX&Uh~ydy1f^$+RSE_$sXvV)Rs~vVP#IRY9(SVr)YxXnlY{DnT0DGM+}yBDh?P9F@T+9c{Z&=vdXG#Kt?Cd<^i=Z}F=YmUxaKhD<x4JtK?l~xr-<bd$7T-pcQju&9lYpP`Wj-lX>bM==<usrNK|9EREF!5Xgy_p{?+d--=1Rf7};=$QS}F7<%B^&g)dRh>%`Ss18<Xmfk}Nz^RUo#Dkq?=L6Tpce!j0wG`y4xy2&MrlW<Ctr=x1|6-$(fjGGX>ln(N<H|Q(UN+P=@z8xbx^#xm=yS26T6Utu>;MlpiP3;VVLF7C-8~m*m)_vf6@%e=h?Er}xaklw5H?DJ~Q9*@J<SfG?A{5UU!u4wG?r#Y`bMwh^pyE10rww&LJ_VZ!0&-l95X(R6o!6z+#X!Pf25V@a6R9U4FpN%-@Rl#VLGe<chO?xJLGhpI7)sl@q}?M<a12&oE0tc_Y+tiSwHz;x8Qo`Q(hWzZ0y~h_2O{*ovS#y<_Ohj8%TSDaGl1Q_IgEL>G#L-i_ixFA%zE-;v^)3tr!nl<&90FtDgzy0+Y*4i_Ep9QavHyfaK&xF1bZ}N-r`4dD<*nU`YbJktRX$FBwF1=@Bfi*sY?FNLNrr?)@PIm#pst5!7|ZBAxc(-n*&y70rk8vU3M0)i}1vrzghe?r({x`FR%?(mgSmj)q|I<TC3#`r=twV@nrBY`#p_1kfEQC!UG80wqq99OtRw9O*kRBXz4XH=Q=8a{w<OpSLgzjOl_B<-z>;_CBhq!vLvaq8<-r6n4k0Vda!Rr;xYe@DUuO<d;5U{*kst=p4Bnn(cW@>Aqjf5Yl%XhOS>Dj^eoB)lOx0ZV`B390<HIiXQ>B)d;j%r-TEuK0-|kHc+2hyIHlxk;?xzkTxzK8f{r(4ihT`JlQCzuPNE(HNP4Y>VXy-i5gd}Gt*XB6x!0m+>{=5Gy|$z*jbpC0hS|Hes-OlEkn`<Yd))6*nkPDyu2udGycSNP+P^a1L}~Ont>ZIO5B?gfS+Bx#R)rzlJieW+V*+NU|JThMC~!{~vlr5lxO%nGnW(@%A<Q|PiS=i@^Zd91Ogwzo=+iJ-Xe1el7$)j4u~EZTAsS8)>%GojgAkXgLQODA;9FL4c5$eg+*;LsT0uwED_>{N5m~|tH<jzTj<JhP`D&pY6s~(5z-YDF{(93ZtlFLl42;w5&<Njc9V1&la^N#t<mL)3-k!Y<s{vJ<3uGja+5`a8>mhD51RWwrg-n>rs+Y15*RL}6PKNFRr_!<HrdED)z__&440?b?)Cr94d*JCiO2qL^n2_24DVKzch{F!w8=5bw<U@un%iz3@5y3rj=2pOZ;nDI3m9@FsfgRkbE{TD_5JFwRRC<w{gqbOeEINrG1sP_T(sjmP9Q%$~_V=Fh@yvO1{pehC%nZ&`4JbF=jac-xbpXXAb-7vB#nB*#*Ej5Jkoi>|y!XB74sRs6aQg1#s(-FI&9itma_of$@d0c5lF1^7X*hCZa<Qh{ETe}H$hQD2nCo-hwcnaTHJgIO#V%W3?6MxpWRNlBt$WVYpXi+grNEGoaNk7lBKf!d$ZU_Tw3Lbb8>o$2#}Nm-!hRQ3wdd~zQ*i%&t&|`m)W1OQ3Ck(g6Ng#;7E<Vu#(AunPk>zP%MF|Dud83m$OqI*hx+s_*)6W%h5VjHQ4-}4%T?yH;OfC}>sy0oBUQPcG{i4t-_}u%fcId=qR{CyD+;jdkkra7jP~RGqF*^Vi0HbDYR)qm*ELh7$JSz0aD#u7;sXZoBR$6CczqEhN%G}02^FZbG!*ZGKbIE*Ise0CDkA%EWh=1ARQr5TknWRk`v;7YGPY!^&VX?{8*mR21TohhXlMa2e~I+UiVFrw?CBG(fa}x69dUcCB`m9Hj0hHm;mb^|GI7z&Q7Nwf>L+2O6*wmTGSv*`JHP_hwlx_)gOv$*hQ-w5DAX(Kizm%v7#pDp%f+E`BGa_gfRGi%is_>#{i#+BWH18%5idr5beeGxAR^>HOfq(Hxv{`S;dEa?V_Uh@J;@Si$NsNcQIs<h4<>iHgq8~XhpLR&Pc%B+<=!Der1#`^(*x3Mw1u!$?@kf`A#xP3q(^@os(zJoNgsfz*_$ZF?xjWw2KoX_r$QwTW|=CM`s5v`!Nx+#EHq?=pqoF(ryj735`rppW9|{k1r~xq4i6r8&d>`E12$i40YAW8RvlX2+7(*qzD0wHmKfm`7ONg$MrWKyIcvaegVz5DUt&LWD4vk4G${?Wf-rGz{0e^5bvpm*FyT^_PS8#wmo*mXIfyo;0msei8W8t+y9(il);(}>0auK?ibF<rh0_9y3Sp1`PYOr6^n&%?MtbM?*O9Vllt_UrvXBa?D0K}{v_QgNw0_u3FNO(L=*4JZeP8W;5hT%XdX@QxN7!Hd6VcWUE`=gV{Cpu4&K6kAgGa=7Upj6>L>cdeS?&og+plhYJ4y~wXi}sjc!ODy5|2r-5@(a;(JhhJ(+()kI0!VcFWfwmW5d3IR+^}O6FS27CppEIJV<sEXbI^%0h^_e8H%GZ%~K$5xK!Z6ckg>3%2uyB{D7WKB?Ji&9pHIqfe2K#FxFgt9jqBb&O>PapV_}ZRb5G#Hm-cuPX)16`N0QrJwA=&m1TUeEL44X_&U6`CLq!bZ{eQHVWb&R0Uc?^zaejDG-<}~xr6ebhe}^QcFjhaU4Q4<0REr6&We1!0|777Gl_wrdX~cm*0Vqto%^&NQ)?(EB7{w<A~fQ9I82`NOPK_KFpNqj&o)t_#0lTS|7Qn*PZnY9D7(MK|7PDLqrCjCDJN~QAm-bBj~zYxTTt(m@}htz72GqpT-dk}4XZ`c4NsI>@uAp;2fiVx1_kJKySDYo+qBrl+L5|FkT*)ko0&K}_Nl!u4y=OZ*@8$nu1VIa6p2d?M}=PRX@IQGN%CJ%?1PwT#wzwOs=?flL4@ss8EGO@5Re57pNELi)^~_hN|tBgxXm+FbR!_fWwU*BzZFqy-0)2CG!bHVKHFKiQ>a;yJ_}y~n|sP^<hkeh);o9>3kLK9w2MtT!j|OA3Zr_q$SHT$gDzHP)biXc#iz~0Z@~+O?jVO|IZZSR>XNRGC%BEZP3r^%<;rGQay&r!yy2rF81Lvq!kXUk@(-k3a<>Q9b!ZzbNU|@Q*NyaU9n%I#bFfZap1rBEngKkLkn7mj%sywJ_GcXfvzH)x0vRkkVVS_DUpITHE2mecZOBWJ0m&$;2p64G)c~aRyCC`MvS7muNU-gtGUhikO>TV9da$HesHJ#l;>+KE+z}V6RkiP=*<cGD4LA7fXrFtbg;2{**-u~5ux2|<J+UVKi<$)>tW>$n;F8vZ>vJ6TBc%N|QWMzi&rsy~n7{unB8txjht@-X;M@9`Z51Y=!qLy@{&kpJ+a>IT1-RCM4>q6a^78~&?9-Zu$b{|bbr%}N>DLn@`8`CNX(uPCzfl1-|1zy*+r(-+(eYJi{+tC4-*cDCVa*7t!lf+5eZjhEMjw?iYuj1O^6T->U-l9Deaex)gCrfcSn{45<O~hqiIYqsGA_CBpnlW`)Bix=d}8XO<$xlcV4DF<i}OUaomBAzK>B)qzI#f9`X(!n2c_YNXC&j>o0xzbE+YJ0H8|7F**ZKlBV;{19^~CV_+L97G>`7%)$<HWfmUfoZ;IfUYa2+z-8TC=BWQ`$CZ26mfJG-ugVzRVbE@>t8!z<m@0qeI=^Z7f`oBJ7Ku1Fmy=+39Pf#eMmH-%E55MdQOpK*J(zo=^$+OkttYdOKY6ES^ML_inInj?-Ekz;FMExIY`9a`!<%w0`zWkb4##luj&AkGVwwqFqa4zc~7z&RFm4=0cn1L^!?{7*bS+(-v8#<{O>6?>b(`2|0avcGV8YdUc?LLJ?x#EXo5?m^e=}@c<z0%R(ui`^gwj*E9y*Egh^44}ecme(>ffza379aY^)W{&u`aHui2Pq62QM!$_AB*CCfcho@nGds~)PVxKx!C)JOGov(zg3w4ab$ug<H(T@t22P5V4gVQmC=#O#$LO%^c}K%5u}tCNqv;eMB>NtlaAhFJ*bmfSLl=WEi?^sl2;5oaSN@*EN1O&&dAGmF14Kn)}4|Jc9O?%{c|LmjUN$clwCXq*zt>go9{i*)yf4-W}_;c*+suQpf6;STR9lNm?&zhZfaRW#(c8|LtPWCSAwPxrRovYb;K?_=^5%JDnz@Hg_q0Qe=qSK1gNqcBVnL!n~kcy!y<!R0Uucfgy)?iYV<-7nX_oQ%wo_CO0d#^j%~to&ex~7&`6Br`+#onuj1A7@9;)rkyi4jGfO>>bzg;WW3Mg@zifrag3-MOvlSH9o$=4sYG$v&F5q2I@H7l0%*+OE(PL|SBr4b-eB%?W5ev_~S@T!2IvxKvxD@&UBS8(7-|s+v@dUJI^3EP*fiS#yn0zc_Vo=~T3?L;zbHBd-Ie{d^Ed2gt$1m4#n*yChcV|8JK<jo9?<>Esgjekq9GJJEGfn4nxF~s1TR(KZht=VGhLgm2E@$BJGR3&A*d!5Tphdc(Gr2r4US+C3gd<6y0`ih)Ek4SZYpyq!rPF!p&iQFJz%S7H8OKI3(SUlv1a`|6<h~*s_ah-57>Gx-5dJ#&ez|Me<!p%BJQ&hz1GkiXx5t*bmj!>|e4|;wQF}3!W+Uv5E%G0e5+3eVP1vuC$70}xSb+*=o-|iNE#diEZ1$=SCuyeghXeHca5gY7jEnEZtP!2N0uTb-+TjMiiFu%D*cVcN8y1?&-5cO$_@4prio<vj3Tu1?PdSv*iS&bN5PW508??U*>~j@x)p4Uz3Eq}C89IsF`2DjaXXbfZh6mQS&wTIc-jJ*w_#q&uBHz%R`3IIrNg*vhcp$$Sy|!FaG!+@6wEGYaO=y5Vt+rHU<bcsA1>LTNA(*Gem!#_K1;9hZpS>wZ#LLS)PW=?IVp`8{HDOeAk$_>srl%Kzjak>o7HGS<_o{~1>>L4H9%hy@U*6_78mnXTdxy@XbK^U4GaE=Dp(egI-*N2pn-2yEmNPV*$DJ(?N@YuDDDSO1372$GXcivs!{8~=Ah$9Q+bKXv{{`P36>sB<QbFLoR@7=FvK0f$x!OaUFZ=<X5x0Yap@OnH`q9pBsUmFc-X6zq1FPr)Hv12CZ1O+TF5L5|-S6<UbLj_g#m94KC~~&{hA8ss{6r7@QCyMGZ=wtP<Z_qfE#lP-%XYzfQUaB%s_)wwYfE0`HeRfX4O}5D!bsF>?~YYUMHRFq*$xb^t;8699S!hALY0)D#%7z<bEv$|b%MxAwu`jy2nJk~W=u3w!z6Z|{_|d7z&wpQCgQv*tLSIqGm6TR;BiacY<JLU@Nk}^J$OG@_DVKf8I()bGyhdYQaTopQpOR;k*H9NqFBfP*PRB}7d=m#>^{)saYcNw)lRIg?S`3I0?Z<-e-(sZm;pd!zyb_;Ncehtc&yC<?8owfKg>z(9JH|65B8sME8Vd#z>OR3g6C#E52MEvd6kYUDpu+QayF&VXOYBaqI7A>)OxNg_R0@U`k*I7W)w2s&5p&>ps)~PAo~p!KfiB-)5BWb3N4h^6R&H7g2?3{J328E0;d4GeQ5*wY8z7srpBc{OU)Ak3`(Rs_(|@^80ElGk3G?uP3{#NuTR5SL8ooy5wA;|glS(BoSPqx(u*}qI$^DYHOXHyRJSdCglk_}n7>PHo`7C`QpUvO{q|&#0W;CD<VfYaEJfHd=ic(h9XO(j{~Xg@a6@FwezGifU!p^@dzw;kt(zSo3W$EzrOp#3SZ17*YK7HFU?t$_%3ynHGFJ@Db^k2Jesz3)%Pk~BXDRY7@yX32@YH>ioZ%9gsczx^w|A!}F3J_9v^(uu`=>$B$Zr+thQ&NsHBSHWkm{Q!1RME4*Y#NG0_0kT^QNF-Ut<&}#i%)N#K-Dhe~5yqs53lRpL-^M(iOu_d!2@IdSOkeIIZlxQTz$Vy9EeY4MCvuh#2Zen7vRf@M8o7@Ki3?cgo=NtG-|RZU(?VwWf&;3mp;FoD6{EZ9bTUutQMmf1<`hy;>)^u`#?#pk}Vl*1`fc#Rn7BF)qS844dGr7)J_TAi2X-_z5qBq`07cr@%#H!*3Axh0}VsQ&6iuB(`!eiS*kBxbn%06yHGd<+9JLjAg7QjLd4$>;x^=p2l}bf_$e8*njt--QFRE9U*a)ZnT?d$gKt+4(*l_)xg|`gDFn!y1gVzs9=L&ZgthMUh1K%x~6UUKlUXH&ETnUSPftxG>?8k7GSwjGahxSCp0ElSk(#zJQ1GS6RJoC!%E&Zs^JJa?-;6fKj6t!P32c$dhNcP0m%o@F3nIHW3BkG6V+pO*n*u86C9{~o3PsksvFEqSUITC*NUcg5pt%y+sHI^-<iDa8t#2xd0JRyU?-fjo(EXV%`rR$^d1vCs}2J<^2(j<-%9jq7S(=ByDdo|mS$vUmv+Ad&5Qp4@81ul`Uv6ug0U&S$d28!VGpFCdG<?zar9mV?=N3)_r1xZcxQw368;`PPXdUlH_RbkiWR@);XjU_G0sK`=f5ED+ve1CbzESWN>d$L-&`M(2`11^y{0FT-*Ne3v4m8zX?!p3!R5=#LyFg-CJ4+zI&RysEG13vf)$_uZRBisA%F?}@pCefUQJRsq``HWL7}~9cc?m@o;Tao7%XHO!54l*;EjZ<;EN2V;0sr0o_w+QR##`ZuqLt-O(7BN39pYoX8p)C_+oW0S6oS)*Sb!^iH{dzLz7_mVsW_^Wjp^P;9FXdZ=pEJM<9=KIgoWbGVFY8M{e>cU=NpkzGPF0Q688-Y7ydW7wv8-Ub5HsSVDFh6jR2!jyYM6qiTXJJ!uM)dN5kSPOb2$f?Y~rqr)&OtzjQ}_LJL)S6hQ(p$O|qjfG>CbdsKw32(CGxgcgmjYZ0S(T(6eJ*LNVBWdz(X|)OEtS_;!@oVN=X1C9n6KAT3jwl?UzCv<cmJ4pYg4}G2ekJ7)WwwCwM#g+7%rPNF*7R7fR@^QTrs;upCm61&JyH2r(bC94Bask|rN#C`b}_VghuK9zY~3y<<-0(L&oV$L)TqYq!<p2`EK-}Sa2GP<kv<mwqlCkLPJu5U)+G|5@NW~Q`PlBP03Y}xL+G6|vy!D&iI9x|bkUv+o{F$|!Pi3|!|S!J#M;Qpj`k^1`+(?cA2{~xW;EJ@`~)F~)vHapSBD(Ctu`OPmXFc{4MX#oFGwG|-CVFTYyn7PXh7>+4%e}pSr7>u*dB}h5C%|oa-iaDJ^+rq4~f|&IIe@{A7mA6NvqeE(KKo^YkFnCS0jApuVv6!#j#$7bUvWU(Dj;D1<RmG7#fa-F-TI*IEf+35n$#pT<YG>Ra5C7^JkPX1a28sfV|?AF=aH=QGiDOuUy<j01v;;`g`}*Dw`estGTjqu-T;m_sy&TXEh<$&UL{TSk%nI97yn`hEI*c0!?=3a~A{hP%Wo16fJDBJrL=cQ*}c=UFYS6scy1}`;}<jyvGzmWYVT!2=DY*Z6hm7Y10cBp3H{=x8Ni>o%^2(qm`b0x&UnaWJLhZ>R|vfr6=d0^GG#c^yiBSVq^<(H_L)RmdIW~#5G;8dIy6nM=qzafN>gM`OP<rZ4a$&4j;p2*7-I9ktMZKiM!)--3G5fi{>aYXp8DI3Llqcm{dvGqf*mI(VMLpI@*AO_JcaB@#boJBFSHXaaV-d4;-h$5_#`{SB#0Q-)gOq;4sdX&od=r<QaANupiI>W<W^8>vA|VHns3Cd=7qpp1<DaD+1~?$--oZ^GhYd*o085<iQP#Y+=L8c36JDl}hOu8JWk!wu$I7n57ZF(dN3$MNTm3xxw=*aPz1vfMK-~PHN`3Du96Gpc5^$fz5m82C;!d3Wre2tU`*VKRhUUzvIHMr#LsR;zv<TAEL7LluY&n9)(cQvy7-W=Ezr;k}me8wfFn&!*_AMPV7ur@3VuCKx<^g19-_*&{;RxsI9gFi1g^I+SUTqYe5XgC&EE+2#Q08I#HJb!x!}nP?ZdReqjOryQG~NF-sd5rb-rtokVxS*Rj(CL}g+I9sV+sLDNXJb(>R@kDL(R+6-Q%!x{?=Rp1DY-`LU>p>$yUgo7J6ySaJbxbY#hrc3pc9k&^NtNjR`LG-eC5E&qy{Y%EI;`iWGWZB(Q2K-Ec!+>N-y=iPNs4~CGN#))W*89abfq=-ErIaR<Xa4|~V)e7#<Z%$n9{!KMt9W~40b(<H(;j505c>Dck7WZ~gx%LznB2@p`cXAOREuJOxbbcMj%iiC9xMwZC=fpx$54si4SgQSj}01SP!3jVyRqhY2^&d??<U6r-7F}w9@UwP^7}K!73L9LPCy}HCJ!eBILn61>ok!N!2oACNu6<EC>Y@7FmxsyDXSFd4ax6kO#X$QJtu9W3rf{5zP!1}5=AEVvfjS`RlH!U7&NilRh7cBm<FvE0PHYxf$JZV<&`vA>{Ve3koo6=M%-z+M7TzSRola>gYpz?q25E&6ZJd))-;As(Q@;XfDcpAr^>Sv`;o`G@R07QU?wNf+0OI8%s5<~!R%e}kD=`|feHigFGkHxvRIOh{g6G+U|bdUu!?Y4#hdfhVlO<kE^AE{+pO);amNiq8((5=nBWGXBzr*b=6#AUY$4Dfrw2ksrUyhS!-2z@<?eOy1bSy<3!pKmC$^0F+O_*oua<nFgF*H2Foq8{FXT+5$_Sfc31R&dvGQ32u#qV#Vfxbg890-E&#K+ZwkJmm$C2L<)~%+ii+9AQzs!PQ!5*G?l>ETy=;{CcK*0qPL$5V~*n(ctVr9;aML$xiLIXi;zmg!X9@@mKYeFjq^%aA=CSTr64xLFl<q8zxkpZ2YmlxyE;2!)c0Uo78J|a`FSqY}@9O6BRP-Am;O0#tEq-<R1dSNxjLwc)DD{vB2-RU#c!Aux}xgx1LR~?)JX*%`(6dmNMn_<toP$6p-+g(?7QiJPn{qk$^@-qtC!}-dUO#tZ59OPFeL$ZennKW?IoLICJG|-ZA0O77Xf<%HAV!@Cs8JrOz*w21ZQU3_$GsKHD$Vcnp6kL8?q1(c}$Tgh%V7RNvl>haMp$3zVex^#mI?}k=3tToBO1T6xk)cN2NFGH!@_LIP1IrB@8G;ArZL?p$=MdtxItUAfD6&Ncl6t<}avpC6DIsdGSvaPL?S#f-FHgBlyf$*WNrkEb0Mn=#ni#ilDGJA8^;QpHC}lT(j8$4Y$FcYp+-c9;&VCPfHOuR&O$z7Go+dqFjGzp##{8?MCTdC{nzbwR4mw#L5j4<umU5z-xUf{<`>NywOSefFasV9>0Fjx7$sNaYNmq7!9}%S^kf2e49R%1Wc@`%~=$KT;h1%2#_OxV%iFFTe@SN*2fyOnAL_Y*63sOi={L`s;hBV;??@ypOo-go-?eqVX84?W~{2#@HtV0zC!SZ^#04@f-of<R;ALj)rpT~L$o+fd*Fu(?F?0DYK5K*^78rte90|<4N5++cxZ#l->k8s89RdC#`_H!X{Ve9W|2SQbZ63Bf+fFQo+yr>LYnOUplwGIdv(l;BNp)c+dWf|tLrq!M3XS-K?4Xp4Df-DQs>ldUmF(ut<a@V%Hmm~9Jm`O#-UH>r1srcj?tZT-k%z!w7WTs3B3e}t*)A(v|1}+bX4?NVcNwDY5u;lQ3l8~)^P&e%YzxclScPtfvDz%7YW#C~ih1mS@;OsK&^t~j+PJ23u03s<(+mzrtu><?KRqqR?y@<F8D}i*^uEZ`{mRT0s$`yS_5Tuw-7F6t;0h!LQ0q<4FrCi6+C21VQOS2-U=Lo^*X%@MW7GZ!^VQN-5MB8IP(Sg+<Q0UHk1&ZDxGUZ+1iw&o(OMpYKuEgd!h2$q3e{f%QmS)5B1)1&@+M@@ByeblFL5Um@Dgu~q!%x`H>LPMp@mc7rv@x<%w?vNCfSajUFudaaL{RGEg$e^$kNfXh^3;8}GB{AVPrYI)>hu;{T|i2`EGVJqogc%~c$;PKzAj?)KK~Js^xdsmam+0{%A0l-2vGO?v4B=^$VVB0CU?p-1`E-|l8Q?Y$t`IM9*od7Kr?{wGo60XzP8Cu7>#4OObXzt%Y%C}0{0M6MlW_K?bTgej{J6!2&wp~^?bz;fY(6wI6*Wss@*Sn-#yM{A-28@r=r0^Jg(cf=NuL$M!YX~PBA|ivNXP+%-Z=Qri{VkbyvCJOJn|b1fvn&8bOXopQ;7bS>hMqD4z8=L@_2&IH7+9*{kfx_$AHFiq)v6qncJ})hv(Nr76S)pW$iQ!lI!S{AVsfcQ_3=%Fy`06KQ+puSiKenSd)EuziB0O+UylzE9g6WR!d{h-P(x7%S7*7N|lk;Tg3tkmL)2+{eV3GVq2>6O3Lsw`&^TKqmmQ&rIIB3#hi_*?_5;Oj1clmFH>@cDH2w`R7>bRVdkp6vTCJ8Ds^a9y7yA_RL#pJL<m*1@V~pzZf4C&cex6uj-Du;z!t<09ZN&og)b5<iD72YoRiH*(y><(F7o1{^<(ekc(D{zC0|+DSSwt@pZdm2`AP9I-rEqQt9(nBy?K9p90WkRwGC#83^A~|LU?YXdyr<tZzpf0)Mhvb(9aK4XHBI)cYneJLv3roF>DHD%|HriaN;y{$?`zMXqza-%M6?-b%%Fg?YJpMr^71Dok(KK;lD6f4KyA=?QML>G^%p`;6LB63FxozuE>?oO&j4@eZNVuo)P$jduW6E%m)oI9=G0US(418ydl4SV&7okw%)QG;o2qUlboFJJ^N-M<nG2&tEny*63uuDCizr{(sB<oy<t@>QF(Bn1AyTPfuv+9B>1}T#)Wky2twwTuPfxuNyTbi9uv$3YdPW2VgO1=&4ieP!2bNVe%`Zhv<g8SPrck5Nv3H<MMKoNnYm8L3~G4MVPw4)zQ#lVaQ`z-v@z=#M5^9NI>L_W<}q3Fp;qhs&iBrb(lk@PoOS_Y)v-^@3e++4=pEt8f3)?M6>?C**aN=-xuNd2u}m(e2k-ov@3uU@gkfIZp{Q=PCTw7NzE4Vg%gh-Z8{e)z>FaM>&0l2Oh!GECc|GtLHNqNkPIrL2`9y?oeboQ-t;OPIkeN%`6PQS-zM}s^FCrB9DH;RJtH$3UBe45+xR-Hp%Q@Oq$e3Q`~S$H=#7r)%m|(kSt5<@htEWz3os;5{~xG}iFlp+WPAG@%?P*6P{w2Ght-&vRf)f-j2Xt^GB!($EeE9Vf^POVBrkozF=1cv-|9lKx}ble3%mL2%$kEIqi)3R+;f9gi`}OxDH|~IhV0-jkOi7L&-~>*Fp8Pq($|{b0(}%1YF3~Nx&k+;s8FvSerS8IUu8v3c*u?p#WOG(gn3sZ9d%KoUjeylVh(VK1(3{1N1Qc!8v(`|JBl@1Nruh4_ell1XBHVS)tcH2DALj}+>N+pBWLYgaks;){I+D#U^6dE&uNZ2IR5!y^k%=unlG{eGg|hH7~?07H)O>0`51>c1dd(L|22qL*!2q&P6C4USEw$v`6_GK?7YEAO+ksK7DpjrKwPE@-U}2NIQ=pZ7nUk~1pR5YuJD4v%Nx?&K62cBS~*6T{x-aQuFo3Mt&f*k$i^HdJHJbIiUhtZwW>6U+IA9WYM%)+ji6YP1sZKIfCI%*2H};*g(3>!i{{mrh{%?telrhg-sGJsi=v->D@z68q^80Ujbbx}p~OxXBHeF9el2P%T|9KoY0R=rjAIUnP@|QLlZhx%c&`V0SFFV|0*KV(wN?$y4Q4T9hyk8lpe;$SEjjf3rcpcj+m%2xQc^*_s6v}wd_^y5Zgo;|W58UDGO?ML%f{1;2Zl2Kgf8xCS$D8gSR%X;P=zHRu95>xl*Rk4dIpgvu)D(r^Q^PxtB6#v51tltw-x%}WPkYae3Eo&%}cZ;`Y4-7RM;FsB`h`q^dW{aF1wPQ{bns!6p4aZVbodygUxr()8N>4xoB1E#d2`Yx~I&gO=7+$IKC2pSoG)-JK>80dc$eh0lB$H2s?{XwrY^(2X&j1tF0GHpZG~51g3$?>}U-Zw9B_VI2e{4rkX1-R`9WCze=pBdb|%1Tu2oeL5F~Q2BD9E0{Dw)GQT#cFMGDztZWBhiGMKw5N8Vp5*dsPT|xPxSq|D>|8^6!kMw+Hrjd-lDY>nTUcdLjTftpzu0@n(Y2RD(j(aOeA+%g7R?LN~++|_uUbg!j_gg`n{XK$unAa*fPiU9rZ(EKa1^EJI7eomnx4|oJ4yan;>l&;d%+_DDhX5w8jxHcsI+AcB5h#;ss-k1YSWy*5S<Q$SOLMge*=FgDB&AF#r7}@;dcUng0Lh{Oc>r$!jQ|fy-=`@}t+p<N{wtp{Ty43%QJ*$^??I0ryDsHBuSOZAvxD*_bht0d_@qbbJryO1jH>bNyGwTY?XTO?|NZTA`3>dMe|M!ADwHrvl__%=#sX_xEf_gJm_~-m1+4?{l{xrt2}lBx-{8Sgi1nP~m;)FSV2uUO`#s$+#dVzs4-O{YztG>S)DqTyu~p%F%*?S<CLkPc6`lX%Q@8ALrR%;8jt=?0{GeMk`@V<#`x(N?Uqg3={UCgCvefR_{Bvb=xzFK@`u*NdKIjXXb$Z;^hWsjLH)QT+j#8CleE(SG{_{S%95mzwFC{9N%~y+#f;5_2YzW+f6|vwCmVD{4F1I}iYqb}-kS~OTI=wS$cbB`ln0U)M<pEofJWvh9wliXo&Jh(@ADRW^t_$Fr&h-Y1?4{l=ph5-3p`dP?^|op7<jzgRjW-k2PNp_(C;2GZvSA`ZqiZOX)+g37hbzwh-F`eVJyXnJM+rZ!WUl5)NyNguAAtY~03&Uwl{qc0iVl(z%SMsFK-w^|1T2-n$jEgtLQyJNRLleh1*dHkCW)!7?BrKs(glfgj%7}Fp#s1dt|_6-X+Sb9mBBM`r`5_lnIK0uegCX$s!_d~KD#*1P7$T)tXr+RLI=k_#J!`Ed$!2sM#fdMev2o{n4tCOE(ePp&N!NdwXD;tE}Ka~K_MN3KoAfZAe{>(!hjseaa0a9AO0DpMxbeZY_vD4a6l53MkhOmkRXk?#vz|B0O-CC*9yieZd(HAc!iPfKrou0c}bW{zh7^ky}5kSNm3PM{`3p7zl-tWZ<2ja+J!m;YmEzw65N0SrHY$b!7)2wp%NE-9hg>n;)1%N@7JBAz9!qCd1Z*e0#49A(LC_V&J2SyNT*P0#>36BXo;$TbmQBs$s;lb?ay|%WSatp*Df`|aKDWMcf$Y-!#J+R0j)-gN?|)ey}dAmH8tJ7fXdapa&4L2wqnEJGhMmwIW@u)gC{BT&R<lSNG_unmDbR%0XWJxBDkBjU1r)i?hUWO<rJp<HS9n|K|}~m01M$@(0PqEic>7jnGdf~v(&1XaGik^=Ln#JE!(&sj&{MCQjlf)7=+bnzQ(J!8V49Al@Af<kKGfLfZ2Vwqa$c7sb4C6ckDEo{xzjAkoY(!KbC8-GkC;yI6F;wb|_9N3{C;9L07=D-DC0{^?C(j7AkRJ^3;<K(9mm*NzJDB&!GdjHhP(*veiJ;rc=MC9>g2v+zJ=UZOA(F=hmnil<DATb?jEs^}ICbA2O7TjoM+WHS<FFTx--Yo6fl0+M@Q|pnk$nI&5LzB;<XG8NJir-)j_B7#fV#&oX;}i$g>+YOo{*zQ^-nTU*70uqxxZCjV=dN-h*u<9=M$tcf&?Zi?aEW3wE1$-aY4gQE1N&dPD~xss_S6BH~-d+RExA5x&a>4ZO$;#Jxf=K76*+xukelDmQ`(7YcG;nb>ttrJdC;c6GCs?_$dOFemM^YKTS*kxoOTczMr)~)gtrIKucy1_NEp@J#r+=RYS->oDrIoviwTRhd)`%OcS^EJ8BOf=4^RDX3^K%Y+n&!oYSdQ+E$hbpEJ4kBsGo^W+*vFeyfi&S8uDv;TmN6@vBNXz26W(l@+!^0zNJcLh8@)MFogp<GC$nT0%CE}kh8C=LI+rq#y3fwK7#+|x!Jsj4u^K=)c@{x04WdzaiP6W?kyh$yo_Y)n^zBv&E98i7gx99`_9?WGp<{za4g}8X=9<Sdnm*NFE&jIwPs03Ue{eqMI8jH%uV~;uKO#rPy;Lz?8ii7#k`(EOi`pike$iuUds%H{jp>;a0CWIpfHcbnL*1ZX@)%QH(q9Ua%sLjutO|S3$FZGO_@_srjefu$C98xfUMzR{oGF2{V@jr?*so2q<FZPXF7K`K<@QJ*Wfnk=X8J7MvAQo~$!le^=##e}ldVPdvV)$pP8cZ^g!RE6lZX$n@6S;q<F|`r^4^n$VLc=J#@rcj5j>!br_n2od(5%+CPAGh0zKkx+gJ0Rhc;~Vw?14#JXJ{a|p>UJI#?2xO+K=F5h{r1W;=|NvhN%0!_10>Ww;FZ>q5GobC~27`jNODe$>Xf#Vr5yUASGtR8J-+l1%jVX00y7VV6D_NON2*7>pdS!UDlvlE=9%sgz&Cmvn)RVgdU(3LP}N!;3=ECjWu{TS{lMxYw>_n<Q_Gr;_60$&cYZ!WX<lrD`!Dn;Wrf&HglmtA&X=L%FC5hx8@7wqT`YGL1Qp*{h8Tyaj_NB4B?$E*4L^oCgPzx3yvS84{^}n5dGmw_ObZ3x}L19J*L-0qTDQeSOD$wuyvkw`%cw~nhs=f{&SzH*BI4FU%aZ3Btz?o=L+fwaQG-)P(q<0G03)uNgTd2V_MD0J?j&YElEy*dG?;X*lCUc=}a7Tve=PF$`7WhLRuz$pg8oAJrJe!43SL?lu_in{DvZBt}dJN15np8iPV;rs=UXFRk9cJJ`U`wQE6Rc)y4gNT;EVE4r`YL`5?mH;Xjn7o=XJVK_D4wcu@HleY+*zo{5wRhKdvf7VL>hgRyW0E+QU~lh_c>!_rah6jdPN8Lmvq-;I$>Ytu5WO`tLf<O$>kU%Z;jD1=IM9GyB(f1$etCE+dFlx6})zHH2fniN-;xZ8~7<b$Y|4=bk$?X8u-=k51%VA5PM50)%_0)j*hEe02~I8B+ED;`caiCj75RS26G(AUCf^pAm)AL2)?2qhXS=_@&*+lmIDToF#*c2?=+MDfQt2%mS@BZQfv<NIUrBU(uXbf=`(Q4Yrk9LlhnmKO9h6dson{tDhjRX&;(YGXXvEX=ESD$0~zQE(wdI$53;g78Xoju>yXg_&eNk<^2A6|tEj|43q9XY)I~@My?#kFK}33UnZ@g-biCra?)b6Fdd)!Gusw-3ZX2s?h7FLWeQEDA_4fF@otCeI+FZ9Cr%QVb_`j(^kHg`AiK%LJiqLLZx_fya(&U3UbXEZq_-X{TPUy>(lFw?>VD|*C(@d-V?qYym%x&&yR<G*QDfb$$jb-Hf$AMa(+qV9^qCD*%<03u^A41rAP0<Q!;#yq4jk2T@!F4YDGwQw@<SIa)G#r$K2=Y2_&dCvBM_}+;yxNXWAS;1g|?OD=b4?v%Y{}@5{)bdf7aO3vkC@`!qy-4}ac*Zj<3`pnxBH4A-QaWA2`D$gX2Y1bysc1o1_108d(jQE3cuv_ubi7o>$YFn)`(K&KO1{J%20C2|2a;S(x&`Rt4G)=Y-lB}g<7I|P@RC)Ont(jOkSJ3b7C1)><)U?5woF~Hr&0-&LA2F)#j9`|r8%71>U!x$uY|D*X3Wo<Le%$W%?V2_W!6rrNe_F6d;u4H+jV_184CFj$Ql!aK4(R!{V;hFyn%JLuBVWY}y&vbC2c`eMg8`1V+fP-U^QT2e*=271#>%TGZExuC8;;Ycf3(QYxf=So>geANfXa=w3l!+hx^nYv4iM*B5;;P%xM5b6EWizd5e631~*YXhRFeh*jy|mo=B#eIHtq3ApWw&|(cq_yoBf~2R(g@f~y}A_*M2AQ_E=%Gch$pS#of3~U?6~X!(Y~=>r#?fdy@m?_pKSABO}iS!ssoNA93sMMNTp(Q%$LIcfew{$&o(-UXjFq<n1_P<V0VciZ5{uvUxWys4B3)Pzz!SzEl^Rh2EU;${_y=g3HBqIyzJqyC5VuV9ml&hb^H8}PEbGzEHxRpscaSF4Jy@o2C+@ZoplNEJ>r75@#BxdBjI+r+!BtqjHczTT|lOTYhmNjvhMnK%ooMIB4>)kS}eU_FA;ZSk>Q>S8oluFa90SJ<YtiV>2@LPN|=dY3xnVYf<U!!Eg~pmC0AJDRbxkTcO$D@Wx)NY8i@#MlM6(7zO~0wNK4W`1uGZOt;GdQ)rx(uKnjk;t4~RK%x9HLLIOx@+{AL4)tV;}88o+Iy<yS9)h0*MD_fh`qnv}e3-05qv;ecJ%BrLUc$U^BmZW>%s{|#3QUkpoCVC(tD{yH|sdXZlzJw(*2wrqN1w|n>3tKW0mEI>sZUgOXLlj%hN7HYe)l@W8NW2L}CMxP7_XeA;v~mPQVrplEWb)T=^h|vyYx0UZEBW@6%m=-c9>TMr7gI-Ed{o^%WmX%HrFi+Zi3QlD4hWJEbjV>2wDNy0ok9>r-@adM|DX?SQ}wi_H9^4iiEHLfe)+m!d2k^7SiMpVRr^9oak3yg#O$H&pOWWpv|l!pDTe~<OyYnbMb0&Fy8y!4!1Dk=s{-J|Cx&HS^FL2%dqGu?cPna$YP3E^CsNjWJRNsq!Z%mANd^!yj>>^Lp=bp}W>5r#^d69KY6yVi-g|ds2sljR5EO(R1|+hyHDZr_x3?Q~|5SwPxzIHcRQfWoJTDO7667><7vQ3#!W{mf<`vcD$*4!|f8ZYUt)_S{Cm)w<SZu9xbLQE9tpx`Bq0^Ow*Ja+{i-hx~Pd&j3>%GZ=Pfq|~<rBxwjwLe0sYOW6?r6a}u-s2K4^<jf&1>ifg3&^(wZ5B-Ake01F}3N)>@CXp#au;;RoTcV`K^56p@=t@F9xSgk{vKXZv~Z#ke(M3MZkYU6Pn!eissBMn62`xZ@FP_xUo#%3Y-yeQy2bxi&?1?%P1i~vmCG{k!-HpP@8&QAeV28FNdmDYvQ_#bo}t3qoOElYFek>_rHx(9|s4RIX-)Hu=78N(c6V=^_nw!mT+-(OKkxl+ua6H@%cRjS#E?!J;IJNd~lt3n^Mn#Vn{9)kyE;!ij~F}Qt(T3lMT0pEjXxQ>T<v-yR`?3u=V2Q0hTh~<j)sS?N@ChmTw2o^@vW>!zI3j$a={oUfilnH8ux@Zh(HsWzv+D=q4Z=-V7XlrphIcFpZ80H*SK9OkNIQ4TUxw+U+@Evu#pLu##gRl28)60i6B@@gL@-qJr)w^HAWizi41uGhsA|QYhZ#tb`^kL}a0?W4M?A9CStg*kJNoOqD5dq|Ca%qBg;mOywOGO0pA{L~0w;=2wQDV<A@6X<Y)CqK?$Z2)N9SseT3+)5oIm3`di4`wZD9h##kcQ%}aj{K7E7T@Pd|+m)Q)!>a^*D~pTQpkmhY6B9Rr#lc|lhb&62iJ=$oxQ5f%VfCAYuu2&Z&^~iWtpLh3T`?B;!Ss!2n-Oy=88PUHEoV<gMcgPv%5(ADROsYhAt5>2ra?S0)+vcA`L(&xr`myQGI$9-gi<r<D-G4LUM0m=qb}9Ra7wzAYoTm8rK4+3RT!tTM~}+mXx#(;rkFy69|rOx^+qD&{m?)kGpQLdlcTkT^uD%`2G(_inh5m_ZhB7xW4cfU6Le|P8F~xVtQj>A32q02Z&S(zN-KxJSFvrbI7#e&AVNoopsbnTwYg~(l`t`#R;_`+Mq{%G&<X8%wt$dQ6X3VaadE9ons*Nk$Owv8flm0KskxcI7ql(Wu|$X7%U4Zm&lD2>_Gy67M}iCrUQwrA7PWkkBa<%EC~8sk>brO{gI~P~g;G}!LNr7`HUhpocp^6VYHhe%T4oRV3RWRq!pLw4#C!nKjxZn)(>CyS|7}FKz)D{Ck%*j1C)nP1ekFFxV;2AbDgbb@?}WXh{0}pDYj?H#wtH#z4Jb#@!+k4DJ7}Bc=<Y~A55b-hnw4dsnrM>TFHR9m1Oa>R(BCQU(L+tXthbZv|2$FgsVaXUU7v^GJCvncwhc~rdo+$4qax8?98N{>hm1h_vy?IPB^B$e0rdZ&m)#9X@F`_rtLSRynOy%bmRf7=S2k?YS=@W5Sx>HjrRN6GBz>xg^LncK;|X{Hg|(~$o^8fMKoGznf&(IfKpYPUvm}c2=mXC#5y0?>c07oS=F>cg;+I2<`mu}*15XPajUX*5$;Yj-0D+Gmj^*laEH_6#+szsqbE#XBYFhAKxIzl%+_dt<`U7#$T2yW<M_!V+X|9=BC<_>$%mTWbzgCI>_{h&E=4|SyCpkoVc%5?%wlf#{d2`oR&q~*eAu^Je<)_I9t?K9RM4>+ac#&FTR9AhnIAAu!U!?2Kzv-sK)kK8tFD4F%FT?GKU(M?Kmr!LX)`O0iNvZWSEAfd%DrB6pxT9XbAhYDocn%OZ5TGYYe}gSWquXqhnDBy;0{}bV%j(u#oiWZ5B(Dm&z%^REa!#yx9zF);eZ6=&ObBeIolhg&RvBp;9H<9@&wbp$vZGwLLRqsOmR&{U_iiSLBp0BgseUON7Av}2@*;v_;K9PNA}!@kq<pHp^n7vNk=)|XOn$P1g4Dc@+=(ZPClpA&4@xAKk=`sn2y^)1Ms>~_p)(o$XNQ$>R-mZLFS!K_{jb<1MOCDNU_x)qesxr-f}YOp$vK=9V83|<U~1_?uy}~%Wbc=(fq6?AD~q%iV9b1886(662Vx0LOGu^Y<7r?aBw2D~4(yBTr|R}JAv?&3KW=&VB{f5ECeG`>%MRU(mr+?6vr9UKu%+}2-VHxXOaAGv0}UP@?izgs5gOSXQ41e>&zIPY4-wiNaIKJCb49;ig$C*E$S3>u8m92%KDaqKI_%dvMCT$0bnz=lP@ByQyfJmcJ%1%58yWsf?(oys0SpAnMeTR2Q0RWRScVHpCqOy0%;Ls^$oiK%l=zpL(L!X;Cdc2;-g7QUa(hk=3{z?#XE(cnSB~C+whntt@*%QYpXt+lluC#{Ai6Yxe4|x+N&Lum$_C<|qQ>v0^x9MLV^C|Gfz#8mo_)r5!M$q>i8q;ne(po?ghndq8I-pnUDZ_1)5fxL%4ub3<QCIY=FACk&_->G367N|AjFe+lMQac+dgHaV*V?BCjv}C6LeLPqgg&m+IfwhwqMl<|9zN^9=C!aT~sU*GUGljlo9h*D(xsvQDciZj>X4wpNpjy**2l@DTF^IpR9GEJ1Dbw<)TVO)sd}@&EU+xE<%JOeGiD+a$q3PNVKh0%qcN|{|`MO%1;Ii_i3_<=m>U`Q)tz=Q6NMZauiM&wk=kvm*yG~Qg#I5w$71hwwJNdlbfS;4QA10C?WVoLoi(J(iZqdKU|cXm{II%WQ~%u!6JSJ<_e5mAT0icOkm2}dwkz7lu+0}yTDa6i$+5ilJfS`Qkk1=Vi67Ow?n{@%Ou=j35==kDI@bwc{in?WZc_%t8>Dw%HTAS!Eq2JLKNZsA|uAHIyZcW$z4Xw3jV5^uSi?KN}`i>P&s_*(Np}uRE|#@e|7iJCY>&-8xQb(Sx8ybpnl{*!~AtLZ1k6QUnz~tL{+7Y11gANmxwyl6;bLe`GS{wJ#FaR$V14=2t6o>$Zes`ah!||sL4i-C-PX@KsLX#b%P%#E<U;11x3Bs*41Rc@5Txd*Jpy;Hq8TSU@5IF)eR18NJCJLoQAT1vQ<pDF}Z<Kit5rs5THUk^l9AIY1^HxJm@~ar$Oq5qJ}eA;?Gg(&_bGgRMapkLXVWzI>QGrrO@QTwL<960y-unaR-F)fs^djQa*~6FuKM2CL!|my-lza`hj|bO>i8{jLgi=M2qdYMT2pHH&-`<IYC5M((aXhMvbq5R9~MKRLKY06ukhUSRkLFSILj$*H37`w8>l3O`<=zinwkP5@-*8>S)vMy+Hhr|49o^$9kOPJem(a3)+Hfi~Mo_>hX0lWBS^P2iFkp{9$~No}M%n;7X^-Z9;M0fljm~za<OHLfC3Ty{S@(51igcJk<l&-_$0MRW2fXg|_R0ud+V|t`JDeE*dfqfFaSRZ76N@*6`kdi45KbrH-w!Q8!pNO_5u)x*sa<nhcj`;D_<WC_06W&Aj30hp5zDFI8HrG=th86#U0n=5tp5LmWb9=PiVSxQUW*U>M}sA+3^xsa2u&szxMs^Z<CZbh9uw+%U#-e=&ROl!8{6AN_1FC0`p$Fo4_;uB%OkL8{95FSWGf2Rg-fE$FGi*dL@NrlLiEvfp3vEeW0UQb0i$Ie$O+7EW$Ktk%M%)fx`l6gla@*^5v<!^ccGhI-hPv)?1l-Omv7s?zW_FwGYExov{WGerBNQFXs!*O{o%r8%pncz*1vE)U|=uo)(~Og&rDSo8LrEuNtdUJ&kF32TrGp47DVH|4u2$yS>^wl+PS!G=YuHYBDLDa5Ym<A)ixIgL>lFf{;b2SZX-^&44#J|p{C8xwn$UTH=6AT9yTo#p87S1ez&M9)c7-)nJyT6rP>1KsXWT!sME%i9LYkF5ip>gS5ch;7_F{9#o5+|!^yd0+f~Qu~Xz736=u;uB+}7YHI|I?uQlGOfBqFx?S|Ib`;Zy-1T1CmSc{&90wQKaOxZaO5^n;0XHf|6Z&r;{m<Q`s{aO$oI|jZ6@S(LkxiJ{RuhQKL0#E)-d021iSCfjrFl`FU6Ka;40$Sx2d$CM`13c%SD}3YSHtwn#6}S)<=U}QRx(QU5KSyXlEu^bwqWv=4aInNHk==@^h<7bOl0xD15YdL*#{}Y(_LhY~xL0vHOpXr!=0TDqwE&@h{DY%!VWOUouU<tyIJK%MqUR?B|#(t}_!~F`|R~X9o1X#fB_0@q+OA61>w19U={wM`JD;#KsmVw%o^^vAPi<Ig=+Mg*(zvWi4Z13o%RSqy*{CSA)%<2L8--Zk4}X9GZfLHdIUI86pQ@_H6cHrC{oz4asg>gYVu&P~N8>4YCGxpsC<Gq2z=)5q;UhP!yj2o$1-Fa~5_8wEHSzZIc6SbEIje@JCWijR$g6c{Utxb;($srd}oG?u>tbsd6**_&&3(Rtly*|8C@W(1$|C{;DKYfeFr;0psaF3!XHFYtkl?GhYJ=$P1f!Vom~JF1?hrvbmN^VddOScUb!mv3<+8*gzMj0&|=l@E177pGPgxIaz4(utD_~YPx+IU1p<RHyjQ(k~$IuQBQ(}UDJ+5NIl8vdaSV*kTl!y`g(^j0!*NHn+<^a$eX<xl=pdD4@lqpxUr3qYDtPL0lCg*0vQKW|A+gu#6vjGyW=yISX_tdnAtHoH95i<=F(uJP|e>INx^z85L@o1hWPE(5nA6b%@vv$!~%uDXELBI3#zr^J=@?r((Rq$OCO7IQ32Z(%rEHYoup6)Z<gHsH!?nDXt|&gX#&dxLe<U(+r9k;x%#Mi^?6eJPWjX=rZIA`_yO4#cAm&t0UcZkBhM(e#YuS>R`<)RUq%`h8ehZ^9rZPqRX0Kv-%g5S$v#s&%vq-Vnml@_{oBls&74V-zP)5@)(EC1&-?KOXSJFQ3X^rWW4o0~sf^8$d)N~n(?ehY7PmIporwm@J1LV{S@B}Q$T(<OuC;l684@EWud=Ip9Ep@LA^l^rGe0@8XC<R~E4{MVl)|ytj5nYS&Q7jMQ%6f&5E4a%%N%tjwz%cS7Rp~7aetfc+uK;E#!m<SQUK7mj=62Zg8CqfbzYuZhhy}~*_8<V5UTy*6sc1@2`7a}5hxj#i4CE%O*@Ja4I>c9YpC`@hS&3J8oQzzumE?WWK??;?4ss5gG@@KszPeKKpgr9xYFLXmtA3w;D``Ifn@?p^a+)JHs#Ph!Oe$;jM3!<=~Mz#y|7x8d?@0U>`BiU%(y!QgHZgMJ7Z`-V4+$KMT?t4HkaiM$bl}`y45$iO*|{2SxG&v;mWvI(Av{-s}9r~BePFV%brUvr4V?XnL}F&CEsaPlbNhSKybPY9ndo3cJnEeagitG(_C<GykLU8vWAR3*lh)akEYGXL@(l-Q_=uBmd=Aw%}JpnS^lu!`x_&4vzepR6Xb!E@1KdmJ#f9}YmRxJr|tw*$I#U{kZpiGi><;IKkX_HMX%qxiwA&8AN=GQgoa$DdlKN(sVYXIhKSU)h&G$M_3TEbxqj^~J<u!LbYs`8AOK=0k=tz!Lvc_1QYgSFy~7($;@4aw%!YVFk<rd6O2P@PH%i^yIa`t!-=-^%HmU|Twr(Bb+HPY-+-v%B#E9mgC#WLt4W)o;#e`+?gzG|bN%{T~184>!Xf=@YqcjC;jI6{U={peEJ#jOkA`faZ4Z*N<Oqn51)dP)O3knVuJPMCz_xpd9KypNw>Z;<UV^ebCx=+nohd}fu?K4OnX^cNmTuFltn1hK&32~$60Q74#10JI&K@A5)K1De|G~WGJ4lfiAI!Yd(={Fbhe5#i(#NMMSKO+S(t7mHMkqIHiSMhPE7ks?E@ebR7s}Wci@h~->l{!kj^ldNq31#DnIH1k_*O1`wbT}t(KC!BP3zS$&QUtTxIUovr{Xz+SRINp}@Dmr%%^@?d_f5=?)*OP4y+=Y_I04mS+;s!*-1)AqZKpe%F5OoLimH9Dfr4I+3`*B_BYMGOpOSYNP1audB(F=l7owYfBi|Xw(JUFzFP%!c#nF_s5~En^dGyie$-M5a36$tAvtimmF+>gqVfBhXB)o6>hWKPBH)=(Q+&$QPbGyu7BwcRO!9|iUaG*6_IJpW%)81^9ny|9{blH+gRFypdlL%;)3-CQKJ~IT1cZv_bgiD5CUh!Rdn2zA-kzTuZ%s>3m1l>BLF~OS4F;XpF??3V_I*7ph{T9KrN_;+X3p~UbqKla%nH*T$C$T`%OX1lp&3HOf<;XO;F{~rAmCgQ1-*2$-MkB@OKt5XLEqbA$;U)2wK&Q8Lo>*4ktYV(Tb8C~4c*u_T8nRYSz9gmt9I$NWkO3`TnM|yyY7<^wv~7+_MM#*dT|hn3-T-pWNKz0UMXh{<6A_Y_MxI;QEy=T!Y-dUl4n%vXFkfvf4+H~zH3VuEQ87IbYlzwaMF8&Z3Rc`rfGXM^`(X78{Z>`i;t$q}rgK~`gyq28_nD#90vg}l-Mv%tOOgoXpGgb=03ZMm4FmWB5(Cy}`b)l_sMFoaY&K6VgcVmUbXDSbpVA7;K0n2T=Un15((<Eh{<;FiVlWttbTQ|h$<NVFr_)VUwZVM@v2j`MEUcFbTgHrPyJ@bQx{=~Dlx;%9He(}UFmb{+l?gZ@eMgnb<m`O)!;#nT7NO=qNt8hLnhh(2Xmo(gy|0{TvN3tz+MNU>d|m)G^!aS)YyRhugJGnUE5Z;D5Fl&-0T2j4aBw{cMc1-J&$WE6;d?(Ll@1e<kveoS&L<t6P(pV)<;V9(qm<Gi?D+r!g!8G4Q?}2i4&#hZXa96g%6|~L_!0KII31+!Wk2d3{7L`cl#q6O-;>HGseJe1Yw9mX>F*rMNuN)b&Qp;peASMfkYTA&{weEWSCu>-&bDh)FD6K+6^+xPt`!<~Am9N*Oe7CcB%{k-7^SpD_|y(c0iUZu6wOD8lRWq&&l;gC=i(ce3(w`yC{UWoplS9{pHFi$mw+_^-F=M9{^BJ3<-#H9{AI%lDZh*U^tsvIvGnK~$Ando$!aBIZee|}tyIliSeSW69uROrL|_9DIDiXyxD<$$V`a#%X80Mpe*z+K954Vxh?%Epnt0-<E&2#gBK!%kgJc+oxo-U|g-u6wjI^8$CR9*6rYJ<YMzvPv3hNxdwPl`bd7>=*s!lk(`Cvo4S281myZs;00sEfk!_N26id2B}->14|kqGm7ypA`9ZfAsa-#zz0v+Owq)AXKNyj5dTg+uATYsF|tX}H&6RQH@8%cAD_s~^C<O3!&)R0mlmd=*IgRG^Q<fIy&S3Uf!o{zIs@dkJ{bY2&}gUnQVJME4*V!~hdVQdGc##Xbo3oh%uO0)+@;K|cP7`BvsR*R!2`aCbwh?POuzY0>}!3gm)-4wO0woH#%loxCQHh(k*p=sUb~&;LCMiI?mLdDpw6{!Ni6++iwQaF7^rmjk`v#6fnE=)a6P6^LmmPy}yy9voR53goF9%OV@vt!rf$KpPhrtIJV2>H`Q65D+Fv;HV*{ppXz0Lf>{Xw%q6xkcA~fdwev!Neq7d)2*i<oUV5(Q8yJOWLKows+RfF-W*2gnp0<3p&rB_%2Tnr!51AL&wT!PiXzeV!~Pa#xv*T+kA>IbN#p}}fXO^POn=y0N#7=%(Kp&0g_u8FB_{saj0=Lh_{?cL{!VZ^;duiGy9L_)&pze538CzjYQ{?Vhdi<wd$ob|Ew5S3yYJ-{_wj`b07$qH;@}U{2ZSAI#jw_j{U>GA>ta@KH$G!ub*&Q5IXML1D~9ede7{yr2ph*^p*1l(QnZi3E%|?<9|k{`ZS!>01Xm9x1ky}Y&X#4%$*{y;61?FF=pcR7!)j-pwD48zWUDF=N26lrywjVb@%wnfKHFycHUm2|Mc9d>!4dDpy2ac;kys2b^FP>_XD5%e&J)opo{lZ7>I6qPdpd0#bvRQtn(FG*M)@`|XVmDTc4bIN9wZMcV@Mm2rcP8MSGAU>HoS><fj|+Jp?N|bA+D%&gLAr-KW@v5{qggfg^hB?C3ipha+#pi+>e=hRLe6P6`i30<9Ybl<>$2k8vqFsQEeSc^pU!13Tv@y;e61i+9M*GLKQI(!3<o807YPW<(tq<6NZPET?PMmK5j8LKl_p3VIb=t)<$!{x?C)^S~NDz5^XE9&p{mvV__!h^0TB@MbXArb#y;5(Sy~3d`K6>`)*OU;=7;KJN1rUYllK7^d{OX=-iX-5b9V#?`=H)xYJkMBe;{va3<5ysr5ppX6%Bh4#g}CcPPuk1g7)S%@`Xnyc^RcU3I#gqFPYqqc9dS1%;H;qT)eB1Z)dL5E9>p@bNW6hmCN4_rA5!Rg=B9+O?ILqg_!;h;@#__!*T6^yq)}Zzv}F?3~A*^d<kfCCdkW;hPbB?xC|N47Rk#kG{>uVu9`N(kF}+gDst5d5^abi0nrPBj0e=YWazYmv6d*^c_#QPI>->k4oo$mHAPz{@Y90mqLf#BFUEv^~-xKpCtkgP(ods(M9)m-Q6C-Hm^v$W~3*OMhSe`(mg7XQ(o{PgdV>|$u+O((BJP{IvQgHLL!u2?y}))$TcOipFVlT3I9o4H-8S!_uAvoRX=n3bJy<c#aFu)foL>10^J3>VmLCC>xx*u8Po_kB-Ls6r?y=B0C*uYM;qZHwZv8G*a=%oy}PVx>OMC+>d8$lR;?u&i{8|-=7_<e3a4ANobfLFm(5wPNyd!wqgwcw%Jo9wFd#kX;z6Tz(HbtQ16wivMg=woG!+kOqkuA%Ze_J{i&?e8+6sqyZGuq~N(@MwsJCJd%RfxwQ(Ls$FC&Ah_PtgRWuNkfciw&y6qe;x35t!?KlpXcTv*JSfjxbiD12ee7Q7agX<9b52^w}a6EnB_N>uAY;Tt)NKMfy-&xd!pc_k(^Amnh`G_miaG*v&=(lk`OYys4bAXO<^w;pJCRayp^<7HEC{R(?!Uz8-KAT~FR{VGPq*omh(>Bm|DEO<1_U*LY>`rNWO<hAfLSt`c@=4e>9^0ccXS1_P6!C~#3tm2qju2if~)RJS$Q_e{lx(HEglQzNy^YoaBqcJg0aDHr0QIZ3a1Fb@}YK5x<7#y1#;tS?L=x1{WOJ{>L+Q$=%NLv)4DBjI5sv&hxM%6-wW%@Vc7pQJb!F_ku&dII_Q}BMou-4;w#47Vnm>hHzK~f`a%2Y&G!9s#t^K{KrM9#WeRjdqVX^MqCnB^3xLYs4B<5;MnYGE-f=^0m*;2@A`UR~OcM+q$8BuK=1aEP?P0S}MB1f&(P>_d?PKNYWTChjdj6d<8m$sxM`hWHp8vGPI9$53s<*lbwaU`Q0Fq6saNs5N4l%!H{7poomj#;Ti+1o(K~m{?whDpM_sK~mio!3(UXT@dYRt+IidS~b!wyZCgw(0*I^RZGW%L{u3yIbfPT4g^@3BMIv%7Pi!4V3f$Aulonz0S#mcZGW|)u$c1)Q9gWF{bGCz)XKMyP_-D8TMq+78y7yt4JE}cO;|mJ7z_gg29Rq`uBFs9kEa13!KY{U`u2wK{yXRKcs!CNf<djLYR6I=Ott^+R=GDNc{rmh3yZd9!D%7bI?T>2BIl}whN%f<V^;k3kfNeP?bM{*9^0e2MS(Sq!UevcQNCx}j{#FLb?O~zx4l~ERs||DYL`LYc%tR4A}XU=X2GJ?szA{~!!ycqYUA6hHd9smW`pfrzP60Xio$fFrKq>QITxMMZyZ#nYJg%@1g*-!_>Y!MeW;dMYinisys%j18aKjdNetA5TKls4WG-CAAh=YF?yPpps;b#wy}IkHj?{(JVC}OuzKe?s)o#0B)<(^EHV~hUczHh)JgU^T21*4n-r(+#_B*PIfi|1=AVMXgLc^g#!=b&u!}u2x%H|%MyM%vl^+A%rW;;?Iz;-ZbuwpdtDej%_Uwcdk#+{O5lpaNwSyG(tbm|61IjCMcKDOv?8KlsgBrUtNkrYXi#}i>XYDbkS!~stxlL<e1&r&~IrFdI6=?&MlcS=EN{aSN=A_*h-T|u{(&91AIgQ!v(h1n^SD!mV&vWkmQ8aD6l2VL9wjq>fKc5<PE0i=%FDJ{CohT_v9xR%wksUWcogbb@u$0)T5kp$G0M(K_0=31-7M<a32+-CDY<G?|n9dLQbKqiwq$wUI=>k0-)@V#f!qUZwQ0F4F(B8l*BE@}qFR{Ip>q02@&Xc@jRb-6^%vg{S60rOBFn5PnXgWiB)6|O86x9V(_qm@7RFX^j}$xs`+K|#Z!qJ|uOuw#F0C!ce3ay0ncHKi`P2%)=A-pBqqne7nzgAq4fzX|!sHyWXjwq(A3pa1mZ<eHH;=?P>$8b7`VXVdt8_EQ+4b6yikY}i+1wv=2?@?dkaNl3(fQ~BOCXFob|ckn4YGMirVNf=-LY_TN{zJrj9POeCl5eb$5bjJ4B4Z=y}xd`d}==9^0%-HTGkVh{E8auXpkFOz||Gxbpe@!ZhTn;aJJ-Hgbr}F312@J21sARagtq}kK00Og602~|}N#x;RG!~_49O=;qG$P2-366yd!-beEMMV(HFvAEm2pA9n0>Nki0Mj&e48^fkMWh1wLG#Y{LZ>p<bU3S-n*F$O5^nm-p|^ptCWgk^_+Dp<Q=T1KQ*Jx7`;yusIi0)>?9;Pr(vZ{X*(2f0J}ea0Hy_y!xBdE5@CiEQUQeJn;dv&Y2(hJ%knoJNsH)>-X>~Z2s$hS|RnEV@s?w$Sgi92Zd#a#&6u$ge^PCNgLEZ+HjK|W~xxU{6UIbm_vO2LzcDEIl?d5MZd7RM6=}<RK>ikXk4qY^hmWBF|uSm48mUD?LYpQ6Q^``GeO!Qzq-K8m11*1NxBr|fD(EgKXfZg;IWxFTciE5}TDs*vr3Z2=714mnkniV7tI}i>?;&L8K<=eEKDUR{)$iZgzm&ZPlIf4!|PNBlZN95<Het5+}Nh?wavz56ni&6_P%2$L!spM?kcA-;A(mWW)IPf&gtwJa??m_x=VY{(^5<J7$uItZj2e+T!y0Fb82MN166%+4Jv5DD_C9u<`wqpM{W7K~|n5r_kfF^ZT!sw?kD<M7rJ%!jpg`Whf;#XsCogVlmcI-0CbTAA(OsyvJ`NEQNi9Zq?1om%rBu#mQrlMWyqUh7#XQn8#;L52T4$wl28sp=G6;=Afl_l0eI8h(~eU$cqosDscGd1f_+s`e^KhOTm^V>NptAhkRh`%zrbc*+JKMQN63A$K~Vor&Rl6cUV9qYhv2a!L{8iZhem%mg$ozl3}YGrHNCn|rQPreN!;wDvZqFaUeMNX`Q(8jHZaA2Q$h{HgrLV)HO2QAElg^$x{u@qQ;tx59Rz2Ap!&MSy<!0znsmS{W`u;MLvaKDQG5P)+jC)6C+b=>ee@ed<@>a>G!M@COj_}9#rR1eM$bGQWf@*=O!fEbo;@q$gDxPf|#G@%4r97yvza{62ro6?+VP6P?1h<5zOm8;Jlf&<DGR<q(PKC=WLtm2{-2*>WL0}bo?Y2wO}vxS_45^}q8FeD!kCZs`rP_;q%-LS`-a_qeE2QZZBtVSZkrrRu?*n~zTZ@5k_9yc(V1l$+nw6UzC)ZpNWbs$$#yP&k&u9|e;x|iudc*T%`&PR8g=t>$K?Pr{~zBgH**2^V)U{VS+{FXo5q^LBjwQ>ZgJAVoq%(3<hqz4&;ITL|LJGA+bamE-oC_8BB*_zZ^m5zqP!DxbquO6G$z%SDGMQahDO!|+hGwBjv;d7N32}n4`sQ}wZ0b8_=V2Up~(C24pIbv$%qX(M_{?_|pj^EzzE4JUh8i;0^)whmh5^mYu<UnE&2tZZ9362Y%7~N(6*wpLa-zDRJz9NXeC*D>>28hBFwB@GT8=(B(`()+=WBFbJ8h|7zuMj+MOp+egA_q?$!%nD8P<%-lUXpzTi&6{K&uk!Y^c2(Z5Q?C4?(JbBf)s<tsmvuS3f6k9VSM)3adb;W8ix3IB0$PpHEk;MXgUB*40pM_Ktryv`xc^*IraKHN&%P|>Xa9a)+aOpYRl<mO68z#ww1>{A(B_Sm<*g|CJF3mfyg3D+z&i{qOVC!l5u=6HEj^4E>QsoLh7BWH4vQ#BQqx~6ahc77t|%htZpZ;m}l5~U?7P}`8>Wn9x`aj(S-XV7BqsY8ef=w&nGUcQ46-hinv1Jz#M>pHjix`Qqg3FaVN#R%WHzwo{FGlZ=mh#b~c5xu_n{BW+{1^m-(%7xpimU;5eG+ZKih#(|ZP8eIo9i2Q*LM5_=D1iV-jVG&R;Yn^l6A3c??{CC6JevgmFqjgvYN&)I>tar!ve$qZ$*cT#X1$_i4PvZ7HYatg0jEtH!wN_n79Ml@%)c=$lbfxlbYr63t?#GbRz8!<pSG>F@ksut&ZH%hyMj?d;z-pM>t`B-kLAx*djfI`t1+C)jofm>N~9hX&BUkq`zeqlDeiQba8r2ByR<+$8{-)ZW05K7Q1kImcsqa8_F(A?Qvwv;h56w}^OP9vj`&((s+PGB_$&$@hw`X`dBD7ir2MFwp3MBm@@-R>9F<%fTmL5)#0KL2+DR`;2R&e`P3_SS~fpKzE~lGseJ`*fgq1li>gUh8!1{Kw5Bq{s{wS7-3>UP@Rzl_ui~G=*E<V&-UJTFj<F%R6x_Q2I{+*JzCxY6!`kWl!+Q=DwM-#*nuy?jsQT^ieT1QSX!>rV{rbA5X2mKrA6jz4uV=JGe6(lh}ph=juAG4%wU!fPB!HhzzzbDwq$XKGbJ=M~<2Vg#);f>vDuDa_bCO*MJQ`8!CYtxv9|M-O>{IfXSo(C&kaO{4`K4e<JNkEOgN;OA4);^4U1^r~>p6`0N>&!=kwh*%wX>POZs97Dh~Ok-&yEXMRdiCf4^j7eE*N%MR9xhT1HoHv{%2{QT(2Vgsjtf-4;ST)jPZ4Fv>3SeIVa$@Qq;QTaX5H$I6j2J=mm#YHSUb7hMH;Vc+z&yBFh=k*zRg!H9Y=hZ6u%;vchZ<yiI0?2G-SWB+6nm6QDE##0!&FjK!8PG?l8yrZ%+x7CGD9C)OSs~B;;sWj6@@YbH#6v@?Ka#@=eh+s%Q|!w@pAWDcuG?kD6~%i4D)(k(IlCy>M9*LjYZ%d8{z6yv_M|HiAPK7j4KWQ-Sq3x8)2%=SZ<{GU_E~|fMkG!f=40D;tYHHU&jmwYB?d%-@mZcnw6_r-wkttTJ*$-C;}xTYbB*kdu5&ZxOAEN&GDl#et>mG?=LhCZit;EkLrgZ`1dWomSoCoYHQ`voG(53jOH<P*%cCeEy1NRc{cjGubVU}W0!T`MWRJk~as`>OkTgcomYN)8CuYcT7+iNd#X6tE70=0VKHwbcg3*3ZKuiMGY6bNsY^*~DZz(9u!N|gfB{G)~>Ct+0`C0C!ly!V>0Gog}3?KtRkqYc$ngx;I^q3Ux*AmV9b{?O#d=pivql*}W^Tugsf`B6kR%vu`px)ghKZ9Z{A2f_#s)J=zsK^(^kjwn<@zc(3l;!JPIN;0S&j1SvlP`xP7iBWreZ;I8ORm9}d{LR!*i%*vgo;%g#*<*$W^)(k7Tx0&iEBA!W2Azst_r(nRmhCeRry_Dk-p~#wc8!*5y;#j{1j0BCZs~#ADGqJ*9;pc#KYl|s{OuW&`d(!{`CFOB(GpS)lC_o+G;sE+v`BvIKi_UvL5i((=BL#A&G|Qg7gfNrlc;ZYl=l1@B}XeXU8WC3<FXjbpA61Tf~HDa&}L;iudGdZJ$g^PK>U+DYfD@NnMSc{a7Q_Qfs6oTq8tONfc#TV$BBc^0r_-{Karkm2ie4V<01DA;^r$+rZMt{&0x9sjLWGI^?=Cq8#EYWNkt44(jQ|vS6#wCs<l_K|vx4e&m5zULYHO257L<Tu#Bx1C{cC=(}*}^cW#+aF5^UDqB%MvpF<A--mD;CWmrCCtczg-i&O}hp|-l=76&gqgz0lu|(tY_3!3jAH^&buif2siXJ{oIf0(43j(Biai}erwM14W%}@J1&!i8ldLqpV+Zb{03Az6|o~1mH9*I{Js89K{91i`lz+=f)Fg+M>R=CEl9*?;M9wNL>|5#MHS(pBD=fY=(oDm?9H{-95H$xOi`nq)pP_CN@cdv2!OUK}gY>v_-*j!h4_x#%;+C@`^3u;^Lv?UR?$4PRA;u&F-)rfb%ww$KvupBs~5bN7}HTx{0juW>ltUWVZZr%;eT=lNLpv9{=YqC=z<x&oxc=A?Yo_Md4-LL5MAO$IuI;y;*7o-uq!(p3%Xha2VNMabs1E}5m79ph+5yu09GYF6eA43ZD14Qq3-&5Sok}%u$^6hryp?%!qmX9z0th>}wi;OUB2hhH>RwhlJ<#z-!ipaq{=Q*0G6a2Cgz$Y&Z{1ljFJSE}`2@++rVAr9r6B*EzqY_x4P?NPpO*DJc*Yu|QQ$Y8cfH?1v{IwCfc*tHdPAlWNbnb#oQuF~lXGn+$E0;Li&p-4<HH$9XrgaUuTJA;Ss1*G8@vi$^YvsP;J;zqItr~bvMO?DXA?YY%5^)#X;p{4&?kX~_iYHg0a_BZ#$K*Fv)t6Gs;48_5%5C&V&RugG!JqsY4F~E7Bpvr2aNwAHOBx%uC$XY!`Y=*qZSnK3BM4`YOeW(`ZL`>7PV@+s2tu3{*w~<;P{npAz>$i%x##w=3f*I<SK%2lv7_SqY)B%K3M&4~fH)Pi{&Yn>9H!SI^#YSBBKnpiok`!u)fpX;;E{-l2DaXoCQ<Q9r%yxSl<-2EKX*yK=Vuo5g(Hg_O}nqvU|Y9TF_v%#I8%5DyL84)Cz+O?^rh<}ci$@4s;8p>Q&8s=YIA(XPEB!Qr^F$hD=K>@f_bLBLmnR1sj#f}g^ld~z%+4-uz+URXH;Dd1QyW-jfz6#`*w>rwTnLNJm0BX>$u>=faD-BTz8KT4VA>RiCd$)XY2+;1~AHx!l_TAS3DcG_6_)FyqO*hL3N!E?;RA9-w*DmNCi=sJ1)2p`e(OLNXA`<D(3sz4dbjLcz{<XGI{)Q2uWu>mcHA>+;3wwsRa_TaXL|diX0Mp*aEP}LT2oYE7`<h9gw(=#PIbwdCvwL5Xv{Pqoj+#o37S(5k_Rlw@8n{RQ59Uk^qHoAMpsz%)q0RS6FaBZOS&8zS!Hv5BZXD)K#N_#YRcXq_z}&uaVcWl<C1C6_+SO*%eS>);fg3y@azx^qXKmQ3fneX1RK$PDGY%m{OwQlmr-+Q+$DrjQlZ&8Ek_}K6gPMZD+D-I<W|jeO%SyyD|1*&%jWWb$naxA8_Afi_1XmWF?141V(>g7T|1I%#IHbK)WkS4&nX+E(~<Hxa>LuE_{#lZ>H5`RL56wOcNvz4X_-d<c*#B#Q7Bi|4P9$2d0j}ddwBx6+xnE0MdjNq&)#HA!ByV^{mI7ggGXBk%tAqseM17FDic;3yH64nucJH7d&f?d-h_8|1jRG{3-8{Bv?&V2R7nmLou%^@>Rg_-iGb1d3_sDZ2If2)x(Y25wxxvBF=#R&bma2I0E!l#dbrXU%;C}KCH~-CS3y?!BFcp$LSd7C><4if-QW7d7@(tVlSor#Ee!+Ch<XOD7vj+KSipIy2EF?R)O%em*wRj_8{V=1X>cBXM9`B1~1sw5Tw@Ki;A4YSRlNtH;4z2;!p-*(;TzH;-S$s<_k))#?0Z^Ecf477oFeKA9>t?-aH{up%kmeD0@~V%OF!%9A$7SSt$MsZ;{vHT&A_o?yl`b1+Y}=F_>)dO+j+9a$PORC}6hC^Kd?p_SWfbRPxYjsFOLT)?_5=3p_{@M&&tNF1w-HU*@&He5fylr{~xHkhFAu;P^QpJt9VQ{2J575Aj^g4s4=02*yn*j`k76C))iEY84!vl9x4#&QcJd-_#~|OH~lPU=w3akPM8Jh2NkrJ8pCojvR`9w>gS8fVd?EA3>XY3EbKjWIQ=ztV;u@J{yFyF9;Tw&H|1gU>W$zbRF*b01=jk6ckrSvymWf7UgsQxp#cwvT0U{NbCt95^#E~?}8TG7i=j!myxr%+&ey9-Q$^{ytq<?1r0xVl^_5nN3_iFdzNUv-0k?teFM(?ZK!XZywxYeD!c`Og%!VWw>D}Uj4Plam*^e08uYPfU|-V`7lQs?o+IEx)b@Mz7QaPoF88TZ2{5dm#L!5ZbKBPmQ1~E2^1mouNh3mK&p~NsJGyz&@<2A?i=xzAm@Laaz3c$_2`;u#zyt9U!S=%4_$S^g=~vTNE|FRFbQ@n3`OT3eaE!j)xc}_{Yp#&LD9T&Ox8O!nRrukQ+d&78E2r4kd4xCLj#EL?uAP?sLzuZ}V&o!l`l-w3_KH%5j8LsmpGl}1HGt`TV@3Ca=<KfH<);v|3+n3SoO(Q@<gi4Jg3y1Jl#!ikz~|?5^NJwlAN9bx7Yqg|;D0fV>UQyCFz5`AjqzKPiM_U(wE+c4=*b(g=aH8UK^WbWe>+Ju1lD61MI6!G+fn;WuNq|u1}&9febXX~a>%6DbSwQ_2;=O}<(gJU9kS5o#cekFja;=D<<3N8Qf5j=pByWj>U2m3i|km6C`@0_@GVBhX<TTT1gb=?4KdVgfFo&yH;%}|kMXHeJB8x!<~fTyf&aqlba;fv9=RtgtOe()=x#bQi5q%3EDu`#t?nsgx8piJ+7y_Se8M2njb%UGFlyLHJ+zUcst^SXL+DpsbC0+~QEdl-k_gPxyN)POh{eCkUB;#vl_FM(A&j6n0M(Y<IzwqV#5O*XIvazL=~da26+*~ifxOR-H@vA1Ji>zI8gc6?1&7J7P{@8Ldx<5sj*BgyC^FU1Srv}#zJ#srB-mf8H*!5bP2o9TAyGLO`oGre%XlONXLtPyJb+S@ejyf};ipu8F^dST5~WPRBO<`5P`Ik#<{8A$BjbsWfDWNaQbnym4NjyFRlKGPR7(qw1bL6~h36*N<A5r5J7Tv$^NSLIW0uTwpFR7H#H*v?;jQ;*$()iCdhxmjYyWeaO>x6AQyO!Y$Pp$cIN>BX<P8n7Khku)-wXp(#m9M34mn))tX5lP@}eD6Y;Nkn7qi(Jj7KHLl*r=hKnd(ly3{Y)SPd6TDRY;Q@n&SyN-jm+**m*%MF&!`0FqjgvZy=zZ@dsNa!dzHx*^u#--g8FVK=$pXPP|F*e?tL*G+PVuGU=Ex4AaHuCy`0YPUP(s}W*@vGKGeG4FzvpD`cP1$fc(yC0^C<gGpgtM%NyR^bNIWP4EQ91rODHp;F!m|uSw^_K6xtsOX=RbJD_@7viI0O}k8m^!Yz*oGi#A$W8-pf;W4_lwruo_~q)yo)*D9IZ02@3TKZ3?bIAG#gM85Q9^ZnHX3a$&e{eK@%Xr#%pzPgPeVOw}U2+m#JOEi9;8JXsh`_I?53Id}gVh9L%%;y~ipn00W;hV4DL*Q_w83<C$>ry`iG4ddJ^Xel%@_0d{ey)7y7PYO{nZw7l3g;ZR3p2p-+w@2S}D1V3l~*$(A~C0svbQw_u6Xv`ownt|WZ=LMSpCh47mL_RM9`U8%61g}3&)fdxBrUJX4YcMLO{!?7v+rOVd2d=Oly&y+w?x5dNmFWl<z$L_vdr{5*LqE8;IR>Or$y2FTN<&PhsrQZVUWbW)=4R)iKfk6&ARJti0UVd}4V5tl5cAJRHd43@^^c)`??wa%_1;Gh!ec~I*Yt@D@PF{`+iuD8CF>ylUc00#eJe|-X<%Z%l2_KZ21T#kHmV>an8?g>ChWu)fW~~|uIYcEf4JuNCXKB%nW3!x^657k6M4l{9t|A9cJDD~`)VwcYIJJ&G+mq#%M)MZ0Fw(8p|emGtHo!Vyv!n$Rqoc!4S-;HHR<Byp%Gxh5T5<BF*xs)fA&ai7*UaC0!I{x!SPC@g}h-_lIFA^k%Vwa0vC(mK2I_<RXr>C0aPNh(XTnAe4@eICjvAV5-SRj!%;iQ*L~`0t%yBjI@2E}VzG8B#c@O`RfaD7DOGo+laHlZ6!LEq1Uq-O-L2ytRhd;wb4-dgo?cp`X{G=cmdTPQE(6e`6nK7`P9{(Jq6u6&cTIwL2HM4OU6<%6qEy8ul(sQ-ixRJ@n9HP>S?k1Vk%G>^JUpF`{_APDpm+adN-g38PIyd>CW9PT061??WI@yutpeznl{{py>_wGu5Tq)6wEgT-+yJAX?5J6|y_1<27dRA}&)lvpZ?M`ij*8CUC`9IGW<r;gJfEuVe*s6%VLMOxCZx!zYSNofHRsp^-`Q5Om1}RyX9;s?;P?g;0cA=Oum|&Y>3oA(!wK-yyeDl~WRAj}#6372V;FrNp~aY+q{#Sucwb_o<8f#b4?(2vDbxi2l_ljQ>#igro(3|2G0d#)8>M;F&ZvI2=g0NMPt+jlKjX}OF)T*QM|Iqr1ex%Zw>uFLJC5w#P#y$vrpY9-1rWoz0AKUWMv!PNUWIH#w}yux7-CRh>j<^z0YdJ7Iy?KrY0r?7=YKWK!59qi@OO+7>iS#D1IJE(#|sF-=i!v1m7*XzQr3;tCEGI&HR8mgQ3&i;78H63gRy0W&g;oy+g)Q!f=)Sz(Li;lB8FN<2`-q7>Yi~w025vfk#tA*<0f_W51gMK?fOa($QKVC1lfebg4S1*Dsdipcfc0uON9dm<VTJ(>T0e#v43&<S$f#~(der=>#pNgG`gtO=*!4x;RIXe9)DBjkxl$q+M8B_kJNEfL0j|w-VL<bccpV}KSl4{K|?A*Yow_{bXk+6xAUv8!Tk;e;~gJPj)ke_*!N)PF-Qjw?=Sl{89RnG+W6!n9T6Q}eMSdGnS*4NUY&$xr|{n^q$#h>4WV)D(^uF_;KM$i`5S`Gc!Zetvu$wUn!B<KC5&TLf68)dW(rzcHr*^NG69nc`IQ;E+YI7`HRNK*d3gJlDu@D2a`*|qQsz1I3in#^TDAcC#F^@k(4e#W+y^po4nB`^>hv?Qlsw}!%2{2KeNAaaBG!ztyW13Z0{k<rU|wqOlViEJWE%6aXN9L2`fOl3KKAvA6Y*PoyQ45I7vghdHij+l*gPJ)jL-87JWlOa)O<<cQpRbClNuAYB28^0Bvc^Vk~GI&)w2e*%A`#0)W;gOi0$4*FIq)0q<;Nwe~4GyLWk&?juUa33O1H;A~ib{!l|z2#mC|y+!wGE4hrx_uh`a%U(K7^@BW1AB=tzHaHA(=?R{|r?pV`))we7>*iA&1h16U>!!jyDAA~&z5GCCvP|1?q^~YQi1iwxI`7DZUL|hBmIfbB+=l6r59!a40QX2Dt`=4i15RAcNM*u!8p&BC;GT?03c{O%4@W|jK!sT}y2)8Y?|Bi?%E^TX8etg^<e;`cKaFLP8>|Mqc&7lUTdBB_L2;sW(WL(L~`_U?mFWiz+KRUq;4Q%5?$RIf~$kw?lDUVnW<IQiV<aB>N2cChUZRnvj0LpzYkh5f77ffie{KJ?Ypn^psxpbtcxwA_KLPZI*`1bDGzot?Pa;cSu<pXBwkx6(CI?0z>jAe2m_KO_62m1}^>_yX!_U-(;2OZSbfD2Io$wgO@_6vHv?mcVO$7{YXnRU^z0Cq%{w_B=q_CkN#j`n@!J_nd2z;leD4K-NR5#Q8K2=&_(x)$pP;dUrVc=StC3z%&ozLEE7@f1ropE{FW+BK_>)RghaWsDYW^PI9^nWG33YSgUd5TR9Mm+BjyOB1Bj(1&-c7bWVtdMua@5{-XcfnF1jKiI!|^PJ?V$owuiEQC~{(IdkIA2rKDmsLoKb1s0o51Tm>?;t_c;VP<MvWP;oMbPt$l?Cn4IX9&AM5p}%Mc!+@qO382!VoS5cDLXGnY2*Fc|+=n&*IB_StD|NiT)7WKjG2)VQqrYLF-32uT>IBv%we()RJzI9V9)M+H2Jzt_2aDpVK5Us%(Cy+~Xo(B^U`<lZe?_WY;Sqy$+l5#Z3V#=WLIZ1%J@*I!)`Ap$U~WY?_tTV7vsA!2%&rT+j2t=mC$+8_(tKKJhZ%*!Aw-Zk|vK+ZR*N#O1jPE+f9C2$&(Smo!xp7OHgm40`8AHMoLvu+25LP(Ys#^?Cw<p!Vg9cL0=#`rGj8!KSI%)sx_}HBZ#rXvIASU*q63Y34^H>s6tTGDYL{sB^!MLT?@uf34*ad`yc&DLXQi82GntPj?O-)!|!7hMBcxO2EBe#HnpJ@RF$?iH4ya9Bn8bPpMeUVA)cN)Mx~C114F?P|3QvR*n35c5T8od%6#AH{>fD@9wQ?9^Y4IkH%C|L;5W0EjScijq)@Gyp}@DJw#eC?bVajD{0e+v1kE0tO8C<#-9vOx5)+Zl)5isFyJ)7sA~9RB;PQa@*zA`J5eRIO{yfCI8FsAWJKD_f*rB6@uRT9R@q()939KSIzdy@N0mz(8!<NEMu|VX(YBlNdyRVfLZ4W1PdV?rfOiPS_=M059L`S5vt{a-1SoO7MorG5h=D)CRR9j2bjhq84H*)NQ;*6IVg=fbMlXfw&Cf#~PTMeYf#_yN%*AKQrUAjVX5DV;%RVkzklyD(n$Uq6bYYWmj4DQ+s$7V1>~GT)kLb2`3Q<RPq1mVi;U&YMP7R8jYznGDHCMHQt+w`*@psIQxlv%oqa<7^54rH&T_ITQoQj-g-8WvRPLQ5g5Hs1SR;Q+FbW5RAFGhBoo=ZR43TKPbxoxAO!G(itU4MCa;f*EsopQ7u<c|q(%4Kifgd+<8%bR$<@5DVHfcamsdi_^_fP#aaZFFcPR6^#>lc|IT2(M_XGF%>o6SPzo(E}_D(WdWOA_tLJHJQQ*p<>wUWnfJ}m;aM@zApXI+E2)4W~xW7V;mik6?o?4Js*L4+>wWJMz0e)NuA`!$PmjVZ-SjmTjn`&D3|2|MkK8(zwK%pXEY7{CwW5sik~q;LTB7n_hWi;ntkE@q|1-SAVQbTv!}gs+k=r#$`Nm*USN;AE?)wa`V#uLX*Ti_fB{t)>sM7x<7cFAS1s1Q9W?@EL^U;EF8h@YPG?C(fxRToUhu+{*B2oe=V~LkYkwaDW;9#BKw7N8OdZ9G8H};uLku(82WE(g3exL+43FBcCmI=B+hMF9Dxop0HXfkoa^ALcRfx2uYL+TED7O%NbMZFOv+>+VIsUJp45HJ7pD8RHFPEl_OBXQ+Vj;;#+2c?46eY3t>A98NgI#nf>s!&g>fU@EF}bWS>cdU3889@qWXbejUH(GQ8IhFO?w%PgL8V=u6$WtW(32OSR}}V$3ozv~3ky*X;#V)u#qWes7|eHfA&86Xnm|bB&doBQCaxTa+RJ_xKMv<!GE~x!uvy_;E=6+gYZ>O;Ywe~tTNrrb3UgG4fm@}8l>zXNUmrIY;_4r2%c7r_Gzw+QLBSkFaG^3210ev*=WcnO?$=FjgCcfKg!m&ON5G`4m`<<`(@q@BAkA>ELEElQmf=i(6*g%#i7skQe1%CgArEr$0ZnVDM5+N&xQn%_lYRzaVFB>KqNPUS5v?F;KzNIU=Navkv=caKU)p(sLEAuBBE|npaa944_O^c3Gl84ERVAJnGHua-`XGx~o}f<p8T(4>V{zfg+<e_6BR7z}H{^@G?j-oUTjQ0KFhH8Yd3QdN6aJC7M#VkseBD1UZ^v8T+t7D-1%dQ;0R{UkI%M<Us%d9H70KaOPxwdc!}EMWbgWyAjikA#_tQ99ZXJe0249m9FuL%?QSCe>_&8aL&E8nKza>7CsR^_;;+=RlLqfW4k0+_xRM%bTwF4KTRxF+X0DP_v8(fT)APa9EpFVcxc+|uduR=JW{2Ffq@FUiqF%+7vb@PF96P|qbT<<>`>_ja|^a7W+d7pLX8xp6l$u>fUmpz3Q(Lf$2ARO}2#P}g%rBYT84+#Z#;lp9x*z`G<H6gOP-|HtLLNSNav<y(ScaV4E(W2sA1o_=Q$=T166BFQyqACOgVXGp;Ohp>mx*=M%;Y#H|0uTVJ1>_Wn)0qA~YV#BLIpQ$LyT@;(&%c4$C-A*zW=1JpyyqfJzO?Z7w(HUTOay_z*!yCv81eheJ%Gd6OKM1`(#+r5s+is)un_ovMMe7%&kOyAp|B%6q2;HlVWLvQ?N**0?htu{FMA6OXePcFS{=TA)xjou&2#l`gypWJ*`W5eV3-p18ysF@8VH2RwCsVAc{9hf!ZEVQji1nu{}$ACT<6ZgM7ZhFPv&xF@oye-i_s(7Jg2jVg6AJKOOpQU=bWhc85kY*XtjyLywQKPL0CvPxathSPQ4EgL6gAbw!aZjI249NV;xTz1RMeG=mwlYjHqBbR=Nj}vIjm0XXKtUXE-il0a67>%K{=uKnSm0<GmvE-m1^uII!^BhzyWGVh(>|s7r#*P9zRN0yP7Ku;Qe~_h3n|X|q;Fy;Qu~)S20RGhO2K^;;2jS$N5e9dN#!uPs{j{S70tVs9OPEE&%SHqGHaVC<SvAgos!?iYWYmH1dDx9xZJ2zUe)C~aZfE)*l?{bu6CFH36<U<M?jM7UM7#302;C*e|ik3x960oebL$EA7Eh7}SHiY&ub@Q|XKZ!sexXpl6|_cjIQ9liOkN_3SXW|wF*thd0J!8d;M()!QvaQMthKkIf80JSF(_r%*XJ7M8AU<MAd_5wPzgC3kV>T)*<{8j9uMQdK(**<lThRBwzxaC|`w8B<`vL^V{7#@UHb1&h|*+3JvSpO8fQ|cgXF!44HW(0AA^G-0t(DNj)6n_ctM*$z@@GvCi^Xm<Y;4Wr5^q-v+Z$kxVDY-^zj!8W=D~$*sQ>jpgKT^(_9hZ1ZLHvX*{ZwefOspO}v7l6X6?mD7Lc7i}zMzhr?a?5|avA>BDD&$h=h;WMDYb;C%WL9+vgZNzx@ZY-xdH`dEpT6p>M5(>CR;cQ3W~=xTdLOUwkmD!a8!)QGQp90KwBbjkASF_CIy4(AiRN664D&B!84{JcXL`Ae*~)HMg#_K(nvc7mHY`wsq_%yi3vd!R2$3cNHpS2x$a0{v`0dc4xar1q^z_}ng*cLP95#P8z=&Uln{w7K~`nJqC!&(P9JZd6&DPRDG)#z!RjMEp$VDVg#|21C>%J93E$nL@9Cs;{%`uizf<vgjfK7!^K|&uW0$%_%+~ZO;=X1zALezgbu^tReFn#x0j${5GlmQJH4++$%^I+IomRkC{80BFoq>N`X4V^C%)A$0%^lUeSA69$YT!WXgyUt;ys%CZ%DM|_fMcZnbWNVdzqvPE;c3%dL*php*-I4j&@O8cPfVV%=IBpV#~UViIzxGw0|UVBhL_W*+mzPTaOMeu)fuEd8dt~a<n>f1;TF|aKB#J1a$SEy4%IdHde1icV}^8byFa`7Nf%LBAzYW)DAbn6Lalgky-(CWgAY@{Kykm_{@G%|5U5s#l+nfUlpsU=Ink3N#8F)YiAxDpj^MhycUI}WrK^3J5QrvA9^GV6RqIr7A`Zi?U3Nfca_2Y=b`~ml1{(oG;NMVer^UqE>6Wbib1+gGcE52=(8TdMq<}<MXn#GXDxq$3f*UH=ByLK3wFIo|840|A!Q2#D@8hC!%`8iB-_I|)0Ib@mQ^gvaaQBfuH4tbE>w4r|;ZT1pd2~9SHda$pQ(KFJv)H!v78H_Hppw+$n#hk+n#dCAX_S^|aaw^otHHSd!Xn#KdvEkSOn#^~2C)Pn;9CDI@~#j=uxUL1&foDh+)c^(u;BqKkDW=T$?PJDO{wxp5T=8N+Je~1Y{k$v+7<BZWG}$G?bOag5ht5#nuvOr93&x&U20_Jk1J$($eDKV0)g6Ih1`t|!JXUHE-SCwD=C}dMxPBt1pwx<503U~I)G@Y>oX7Au7(-l@r~_hHm%M&B+f?*<FuvcKon>lqA@E0)$8TW$EyR%lN2V2s9g4ma#1dXa(TE*y&Ngl9#kd?HE`Vy@?{N^r>0O4<an;eM<aq<3Ii^?-g71P2OQ1Cp<?V!K^NfW;~yLEHum6T5<HhR7Zz#fGk~bG+m%J_#o>rs8|Rv-6vMb4=;Y?{%A-dK=c>h|aq(Xa<Bc}#teu5rTL-*^7~c`vlQL_=5Fe~eFsh>%s*%lPd>?m$y^qtiMnlHGjW_7ih)qf<A^E4$NlU;0{tVS$$~f;^55#X)%8=a0%EDh4WT=ZEh9{J?Ri|`>CTVKqQF;d9>8uhJX<T{dc^PP<rUB@#J~zkC7d{QVh`_*$x`~4{+tWiHmHrM{Tuj88%dCK7RvQ@O=${A6_Ju0TzduMOwJ*H$!4a~rPy^Rgg~1ymEI03#hxx9mk6dq3u+_2nC-d@5^`?j`mNQYkNe&&_H!&WR3xyVzFH{Pr6Ju{{)=-RqjWG)V(9okHvo)s{ToVWJLoLwZJ@3###*BeMm<fkAs~pL^;Lk@JeZcMb+&@3E?wl~Oqt^v~Ja~*$`L-M?9?8S0A+2L(ND+=a+r@p*RiRmmfX8u7^i>$~6VN&8C}W_um}usN<5a9|DHT>(PDv(u*oF9H9E?b*{`sG{;UG~}k^f7Mk}*$(hVSE*O2%vDv2zB>P8mMgDTT!WCqyk~L6uExpss5d{-`4W5W(KO@`9qg!}XQ}t#`K|PyKO>{v;;`ts5W_k?CoBuZOhw0+C<J9J0-aw!F4zSm-)IE3`91gR5MMBu?-Z73{WZkc{t&XB+wrAq?ILve<MCEJ7K!Osu?@m=98vPqf|rsR6+{jo*r_klyt5WJbKWE4!>XOa>B$LMC3%8-De%H^gQzC$?e3a+6T@B$fX9TeytpUgKklJa?ZAOwz>Hr{eP(m%xIR3Nxh{S%qr|zb4}DC3dA=m~g)E&WX$K*d+XzqU3{e{$zrka#J@b3l4Yv7ol)e7i;vfvI?rI2dr*KHnu8a<C}kK?Y|s0h-UCdC>Y)@G(v5{S3{M%WGh%(*KpQQ{EiCylUBPpKb+w(pP?qyq3iWE+|jn~j&5c=-9cb)f19;_nMWzz;iCF@hr@=5ckp+(+JjZ`q=YzZ;z+ca_72FldpK-3<}wuIuqnOkjxI4c>uAMAZe0aHKsPfM+BVmvO(y!|SUlNVqF$*=RuV3N9rtYpOT)DLk|f$C;2MN^<go1uK~*^n5IgQrMRqhdwJL{mikjzZvbDu*>-op|J6}ZPS)5jAfDZjl3S$M-O<bRm)XJh-S%|Dyw|qhZ^aN=KG|nkO>p+Td&_Zk8Vh*XIE~Sj~?dFy7&L?w!WjYMhv#wB!pa~dc;?06D_hbPRE}lkqHZ6OqFKNW}1Qg#TZiI`~u%9LnCVWFr@Lqs<IY6hJwmTe%WJRTZvy6@b3tX}S&QZ)N>Dz__2nKs3ETWarn>+I`jLoNM5qCJ&ev1JqRJG?E#o+T=okIjQPJ}e!B(6cwn+5j%?Qn&*_Zg$hua_(^A#x^C2k}~ZhV`l!zy~!?m(1U7Vd#eSDki&0fri*Xh>@5+yYSt}v4StqvF|xs#|nRYnS((<Qo@~PX^_vWgjFG{Khs*cZ1|y&d*fm=^i*F>V(7BjhWqDpa89%J9N2+~iI>-}WhiSO9beN7(!sp{(WAP5#0#2Kw63Ew3OM&~UrwyYTFPJ}rrq0*&LS^<q4yZ}LXRLCSUU-G#=8o7L;D~cmwOT^IFpV?4l(*>_)7_?lU2<g#81Xi1ey8aCeyGCT2-6(?sHW<M?wZI&B-r`Zl|hPsm=<ooZDnQ<E7ISh8L1tRmL#N-YWE@3Ag#%Y&e+g0N?>zV5sJb+`6VQJU&XOABucuA>S+>a$@btQ|h+Aa-Y9@j2nc++L8341>9T>@YjaCM)zP(VYJ3vpN6}hVye7JIb71k(>xBK+VvBd7rJL<$F`P>^aIC}Z;ZHG>ts0q<JbMslxFpsWB!q4)D>Vvx8&w8Jt>G<s_7sF>d5KJ#6L^KdU~f|UulTk2mvZ&;}VNEyRNc*dgumnc0**CpQy}roQQXjUT?rrV3=XV;CjUN+pP)jgzck^Kf}>#6SP(W@3NP?Cb_y(<&O`u$nP>`_FWMb#)wfnFkn}RnihB^cV*>NVKJ_{)?U&@+EMqjzEC7+*nI1nu<A&Z3icYz^6ROig5PtH8U?0(HuRNwEyVaSH>CQi4_85Ri7cQaweHdBg+Qy8c=OTd2yI3b)uFj#v3IdB{HUG)L}kB@EHHp)QWMk?v+$bSa9FK?_Ry|u)(NJD-2mAngYY)|DqTbDLI@9Eb3v}&c3nKJd`tm*8g;m{pW{7*0c%LcigpqwH=ACq*2?IwWXKxCHBY!n1x^!E`5ro9-NFtPmK<z=tWS3=C|f5mNq8l9<1K+O_}^tf@hqc`*Whz-j(K!SXKu7#U7VSTB*~oGq~&_>CnXMPl{E4svr+!Hs~i6&Kw)MKIgPgq$W!_S2nB<*D)<Zfccw3zHi#1-;K(Y)G?}{wd|2qq(WmQnv82IkT=1!BMZU!q7=)q&+zouPpSvp2!gKjsHvx0-p>7G56q$1fHuu1tCi0=s+tp_s!*E1StGI8FvFky}&rj+RpFT{gH5|Mes$u%kxi(t!hTUawD5$P^LY~`p519fG#*l+Cb%kANB(5o<bP6`n2=<`8PegSF{&Wv;0A+|);se+|B{*MSEm<@j0`^C@g4~m{g;N@={~_yUq(haG>yTIEcI@;devxWL-SBh-x)3zSsjsSzu1qt50~c)^92;!!+^%B3Gb_A;53oo%r3j?nKV2PzaoV*5JaLU|AseGlH)X{VO1}Onps!a%pk{N|Isqr?78u;_0lI-y$P8}wKBor|E`jc!It0r7&s*<3EL$yg-Dan$DZx(kaMLfdN5y9m!Ki&)%$)TqH9-_oJ~sfS^%&#hsd1>Jw}tGaU~hjk6J#E@+~dMl-#&mM$bS%y6>Lk0OanrS0moh+?gOunx<p8_0<E3}j;@J6A~>*RqV;QnK>UD1{IV#(1UW{%;&!)J)FkllJ0FqsT`BXG=f;%s<VQJULtzjCF*dG7wl32gY~@-w;81vubjzLCIQvVe8-}dWessu`vq6G@M>y&)uRX~hOx5*$<fKdIW68=MFUvt>KBw#Z_q(7``g&(Ee&{oqTb#7$c5pZ<R&ay9GwI1(qN<1j@?<<r(xZjh@5%}5rhg9jwmT$Is@DZemlrhh7FUjmP{~6vPK9U@c{GN$b~~CVs3wa2i3mU`e!{&r(GFs5)cLLqIgXhr7<01f;8BxEYlJ6O2r))Aww6p~F@IE^B4u>yd$aZG_Jg7Z!EIRvolW0V@m7OLXf^&`<1Md7O_g?HMK*8tI_v^XZf!ok+QT18&@A-jHLb|cHR*q$2fDp2zaox=_dm#KsOXBA?K*4P<f`naAMv#o3!CLQ2~&s^8F<=1)Ftg{CL!NP*s(tsR)su@L+C2M+(z2aqirb}7uWKKzekx$o-@qzKj!!Kpg}5nAe>95$_&NFYo;F}KfTA{zXW>>be1j@3Ck@2v!d}9bkzI|O~DYvZMvGxbV<h6%7*#J;K6wlZ3Se}g>9y)|6&FGjAJl1vu^I$K#z@YFv73?0$zvp+~5y3OP|*gw|e**^(CN~`Y2l<n>_sLnDTsAZ5)j3mrDK@{Tvnf0IA_ZA{q29wlZ{Oi6vk+GwfpE&_-f}JDe|T+95CRc<m}{(BQxz6jXi7y-$86pG_rYbSzK!RWt>a7MF>G0=sR3&_p_O2$RVkzd$+^4n#Ck<}C*PXl3<k3Ft&v_%UFsuSk(<azIc#$)&O>D&KU9@^ArUl&{3rbd14cPYeoT6x7!cKy=G<5??RX1N<Q?f7+kz4U1AqDhIxh#TCF4U!4JnT?+qp#32%yvG&<;hvA+#0z6yPH1~+&0}6rOcmTD#BkLjPi^XC>;LL+f32Ln;P?^3(IfA?{|Ij?Nr7o;vntr8AMv7cZp{H#Mt;}Ed&!!nh`yju`g5~o#JJn9iWpwCJgHo8xe4BppM;#_v6*cBw_elb44;Xe}yXlX0uqqUEBpR<aBQj@RRi}EurP{^PQaM@&H3%<JVqGVf<h#gCpA3H>2be~~R@QUS49$SZz+!ArXY&T_fa4a~;Aa^r4dXn?8*(o}Pgb*T8Pv6W^`^v1LgKPamYGWqrlg+T>=Ga2j)GUnX$uug(OkpH06l`9a(+LhjgZDeD@oC-?1U;%c_&sbRyinIEKnJ(cuwEb7Vk}x@ca0-`16P@wNPQjjpKXF5ss{_$^I{|>aL|9&mx*XHCSG@W2gRraXkB6Dh*~f4gA0fy}myY4;{VVISoeu%LP~AJ7wDw2@Xf_)u$ViU_x#&uMjlNa}jRF^Vhbv2*?eFlxEV{L6IMjn6VLu^a~KdTRW&}+-wvDRMVW-R!&MORKRS2c%|KK4UwEJmwBYeDGjyn*{`j}zyJEJ#qzKk>y9G6awE1fNLI*8uIw*AJ>9%=E2eTL4+relWga#VJ?e3PJDAg7x#%@V(xvQw)v30PM^xlKwUT+io(=Cgl%Trr=A1oeI@zA1-nw>9B47HinBtSO4Xt%ZHK+7ZgKX>11{`A{9A#Bhbf{LTwuuXZA)^^+>Y)HXS7~`xe#KK=I1#=4ww0$4Qh;b7<)b$uKoPu1H5pjwaG<<JwMTwipFAj9^A`_c2O%~IMop%5|B^eq@a_)dIPq9LUgMx@#Bji^5kXV;4VgnKlO@$D8iu6pXTk+yV)fCc01!g326<4cOW5`B5~Gy5z}2~MII4GHAQc{bBmtZhn$<RjLa1g>HYl+ykX7tj%W+9iL<I#%D5RBiHO#Ih<l#pvbUHAnw@w{gk*DZHM>?=aWCq20PWs%n04gXk(g!G7khlb4gWVPas(GX@Lx8X9!@%ti4Sgecw-qQ=R5xWH3T@oO5cd8*mBJAZAa@;P(<xOcah;^uea_RY5`S{5S%Ji|Lz-%3ilYR#dI1t`CGX}5q@txSO;)BKU|LeqSe8_`t=!iW>Q{mE59Fhf*cFWb(rE@rOC;z%_UuhaFzGg|{0|V|l`Jq>7y$?0KUi7(?9QTlkyvtFh;CKPpsonla&I_XIa8*4qdOcf0ShVm$;Yb-Vo@D>8J#^6g|R!;Nm()WV3s6FU|$)NTWfBW!gy9&x!nvl?W*N8nAv>!Xj3tk_&mU*@7T`SZX2`mzDB8qK*~gY43CmbACV)q8VKgaWhB44z9wiHwzT@faVYaOkppK1NTgqdIOt{q)v0Xs@A#~V)m8!3({}W{IIf*rxwo6qP*Qg0#>AIu3M53^)RyJ#QwXH6*9Hl1=d?ga%jtp!b;@9^OQ_|<+%*l&m)8_;`c8hIlS!Md2D%tHw=z_kcu?uJpX4;exRrGp_z64dIqWFnVOc^DtQ?`-CNipqkw4(efFG=w<D`+F2~)#qPpP0^ZC_*i!$4H+V{~f#GH^MB=vLm#;1F(N2san12>y!TtUnq&P?hK-Q5J7OtJWxEGPcXR%rT-$xq;pHM&&RK9S5j8z8Q)p5gWi*q0*ngqGuCWj@Q$SRt_p2?|tyD@NqTOejg3`GtGU(?EUmKx}E;fcyV6T-<<A{0eo9Zu1ujd>4YG>=_$RUjw~`xhKGzF{a?U-*_H?BpL&njA`+0H2#mW}Iqqu!;BT7qdO2Lr3R`#foGt1}u)-NTBgEl(JfR)JZ$S6XCM={{ohhX};+*DoEaLQ+5HD4XeouL&Q=~pw@(j{2q||xSD@DxRu><_Q%^{lp)tu8PFw>e0Kt5*=7_r3ZdJH)<_gnNDLB(F-|FUZ+FXUwE55UFo>mrMeT@)k?9Jl`)+YxO!^P&v;$f;ro@RZQ?;a)hjm^aC@Ostb$oU8peLn7amizHJz!t9bP0uuB<5;?tsYgWg-ad?Clownxgs>8!$^0I_472KQDcQCr{Ua}Do25VSd4PumF{txE8^GMq}UlW38IMNn)X2iF-fZSEZ?|W&=!pmeu;=+Xfe3z;Cs%<mg*{_E)Z8)kg#+;cd|00|VKy`rrh%i}+@CHFZdbrx{E4HKbXRdeQ5DCUy60d{<wnBNN0<X$mBrwkJ<>nbX4A^dp|11HEfGF*mim^tidH8K$v^XNVk}pY|j#5H71e)&EudeLFN2Urr;)S2%3B(B1$jzQ-ZI081XrLv_y1p2}+w^V*8lGgGz1&&*{B<cS5>EvT%8@|5l1R=fdMdKxB8pukM~<m(m^A`R`+;DJ%|0SqE}`!J9jIybDC@12u-+4KLgxT3Ar4QuiLRlsU}TRa2y`lUHMMz!Y(bmuBRkp^++F=fcQ&MoTgH+m&-kyv%3*|Tig9hF4(eKD9(`b#!8Ppit*9QqQQ}5b@&bm}Jrjq&YAl4g^s#m0HGnLuS5)qNbh=h%yL~#RHB`+FDFl@&y7A`g6xIW{U@(MuKI3ZITS6QNE~+=fJ`vU#!4%y{(my%km*ixOxF&@zUsdXh8}|t}`|uq>TX-7)vFok=BG-m!mVc}Yq!S9Nx+1k6aPmN#BnQe#Fk(s#dzEN^yMfvpR4L8v6D}nG9RS<2^58M7P@C`1KSEL?4xRCY%gq@I^6PszR_@!mBDw7%UtGjh%V#z|#g@aS?l32~B4A%FO;^foT@XDE0tyXmtCQ8#uxKG+2Kh1=k)*h8r3P<^z&I_mAV47#)?yK*ly{?z)9(3>TE+bCm`c<MqG$4I+k%1+u?L)dHEH;Rs;h5zDuUah;7kRsnacONUm`x5dDSsWDIa|(6j9K<J!eY8S~Qj*BTkr}L}|XfESQ&MH+dfe59DvYSkoqw3R3;3&gkeb+Pb|%%Zw8j=&{aW_*$*RA7R5C;+ccsEC|EdD1#e45{IeBk|Zw=FumbH-+$LMHz468+}Zx)Z}~&-c|?#~GdN5UGt&9fu7?c0HmsfODSR%wtidsCHw|x+ggQK9y&X59KsE5){s!hRp?YOS5NyjPXYgyAujy|dYuUNKWfny_&+Mw=_X^Eac+l=s_#5XEDy~_#$YUpMOBNM+g3UncmJZZfr{Uu?F=YdI$?gSp2|L3c<xp!x1^vO68^p574w!OD2Am#U(h=K#z6*Q642OP;3KI>v|4*u;I5sEon)9OA1XQ+fJK;zdC$BF*A9!r;c;N0eWEFc#iWBB#h_9ra0@QWbL@RH+kT`rlhxX~-8D1OoBLoAZae?{dtb`RT<Kkp#0q``0@Jx4*+dQyCi(?Wf`iwnv0fV3UpV=Na(-R;OJbZ-#ZTh1M*u09yDdpQO(*X<SC>UcQR;f{D%$!Ree=lG2by=8fEbkuS0uf&XZ8OCoYdM=9k=19g9j2`vHhVR0;;?iBm4V+lm>p)}O7(x3kGxq}(`{OHUGJUL5d097<qXfh8QN(E3PTW+D%lJfoll>eSy$7WW)3iWYJ`vuBTa0chfY&=S#E;qP8BZZXt%W>eWdJ<rBa~=nSW?k#Tr-L78}q0e@T?;RGV4ixzwovM=lVyGxe=GKA#5W{c20XOp0Rxncyt#>^O?JH94%H^^M-}i5K`9(JCZV;^X{+eVBxTW3e2id}zaas81I-mheKU3P@VIz@+gA^$G)v)tV0?+(;b-on0^+d8HPaLxha{B9kQRhel!B0Vg7sBwX`5QWOoU)|9g$Xb4%rFREhdAkeuYQsKZBGMh!Cf&B#7->9VUG#li5JaGRL*?>@+38@$|bP~gkI({+wkV&*rrd$piAkE)_STwA@2_9)toplUAj=PO$HZcYf<nIqLYTnJ~nM=L(f)`4U0gVd!^BV_#5J`Zk4Hg0l#scf^dIO%{Zf0M1LAq*hJ3*cE(TU#U$yM2<Sn)^KClTh#&S9xgH8Ceixh<4A?kHM<X^>9!bQlt+n{$jLnQWZm*v1TeKq!W*E3B{DP)u#T11(Me;*qgYDa6EltqqxaYw@j1g@kt0q?`D(Way!q=Vd2qsa0%u^ww*N+HFbVaC$WGSDajCz2QZGQ0v|gD(`qF?lj)*kh$p)j7Y;4H9QWbArcoF2wNbUa`|+sM4-{}SXJ=>4%*Cp>s4)l8=25hJz#c@{qX?RleD9l9H8=nHKb*sO186;CM;aS$Dlh#8>yo-V?m6FO%QE<Cqd<?LbAcz2fTe;aO;EtX33uoVp8e~f(`bcLF=Gvq26*uw2%`Q`7B18S%i3DX~&bbi+KuLrh^yA(fXLd3aqwBsZ}28F;nA#4n9eMF%s5Zmg7z7JXEqMD5~8)5DRgJo}bJ2OTTm;{J7Da4nl#_rU3UeUAxDswD6|J?94153<lPe)7a5ru}lL4ppiwA2xIzPuhZ+L#V8%}R;fOjg4u3xAQ0#qLK$biJ3kOij!I1rX)$U&5PC^(tf)%xMCzGvm=8e&ayk1H=$WdJd#tHM?&`kbE2$x+g><?q{y@f6bpt8M|Cvcz3K3XjPRXUMxnd@r?Nbq_4cr0e<1r;?Xz~ZIqete@V~RpmT401j2}0j82;s7!%`k(-kwFs{6H%1Non#L<&o1OS6XT(P&@>09Gt4v;$GB&~HcOdGasT>|AUTT&-}IzIGT>w<lZ-O1aEqEk>G5hyiuKa@MSbwq7NS@>ShF&%V4`DgA`(3P<@3p$@aO9@C#q;2nNzu7=hC!_KyyI9OJL^-QOS1!w>jr7mSk$RFI|0G?HMIl$M-2i!SH&7eGa*+NwE0wuW32(&r?w0C_*xS!~>Z^K|vXGoX?UBhAev!WaP0t7wn$PrY5dk7lI1lF@Y>q;m@Jv@7T(X*YI5<1rH6am$Lh%Q_jQf>qu#Mt2!V?nM6atkGa3di6Mhd!oXXWvA^b5OkxRIFdXJyCxI0@T$NovVQi)|*mTWxLA3ZwL(?0otfEXg+UJ-&{ufN3YHG}a?7pGvg;1#zbZ6>KV>M@wo*kzv(O^U?=ooe?RJ-4!jPRsQc0s9BRL54gh5)7xmXX5{t#O7U92Xd3;|a*HrvnzjTcW8EYkN$TRu4|h&0I(`xm&`F`P7Zg&yDAG<K)^efW}owtjNG}q^3}RacxB<M*F;`<PQ52!D#RDS5g!;q2_%m_h`Jr^~;naDmusru$#R+hc7XdXEvqE0R#4Dh5`nv4meF*_jT2_zlaNiI5WXzK-2zY5_K1|`+=JVvpdD)0J_DVg@%zMb}|3N3o#1#H+EAsnJE7ZGct)sBCO%2k|SoDxuW26L&O&1LkYs#wMj{;#+x{~-bL7fMSYLsUo@fOh(of%+{*3jGNrG_;9{Nbz`ge&g3X27LgFbWJUxF4vXQd{m5iurjhPpS$xBxJGUmxH=;;Zkj(!cD;)*qH*GWM8EZ{aw^rAcjtjIsA%i83ifL=B86_PT49DH859Z~9vH2*|1ZP^O82Cp^e-jQqm@M}ODa2j17L}a&QQpNnEPuG-nai-y*YVAO<us(*QC65DBxAG8C$ot-dPlBnpLRoFc2h1gjSfI)|Hh)E2L_lg|n{-MX+_~dT5gE22MgZaBNlIMx1-yfm8CaDz!T%5{BW<?VX_=QbFwaKpOtCuX`B>4+jr{`x^n*Au`SrJd`JvXFS6>0EbZ?DC46FIF<Qg=lX6~P;_yLSY3(;7fBQB2DRLu7?%bz@7q6n2B_FGG9RfLRsS{2-sZ)?^t(3kw6p;+nNh)QSg_e3rXFpscL(|bn_nr|M;E0^-G3mCij@q{@$cd0|d)R9^RcBQtoSkP+RI<vVHS#VOPd)Sp{!$sDLJt4dUa)xxb5biV=WeKAVa6i`<ilUpub$povX0-hE*q9y<XMUSM0<1XIi@M!Bmrb=NPe5D%b};n^TkzazrqzF!#&unQMx=>9EaHZ(6ck#y?5v^~890Vp(JN7GS?V})Mi|WT2x}75bzJ9sM3hPIxoiQ5r{J6nOUHJc59Xy>IAYLU4mrMO;LT#R=p_>X#G7jmni_vIj(wF14fB(UnKq2G4|~jtKX5>I_uXPs)v9n2OIht9s06_=CFUUQN9037?u$EGE-iuqh~*LqSlsS({M%zi1$y_l4+nr(uI*7hIj;-E#m2Ddi6On{k|v@9nSr*;?|O$T0Dbv-QXc_wwOH#3lE@wDSRJ7us{pwfnKkftZ2*AmHp<-QWbW+}x+M{+1?6~HSIYmuUl-zq!L4K|yU(zRdPNT5DT;{VUH`rzNPdHV{i4$zMQCbFcyIP!ilYS!iVXr#P-aS5mH7B>z-OH0%5*J86~8H<^tU#0Y^}qQhQzJ{Zch-RQD{R-h9s2X{}eyo|H5@hpg0JXTGP<BjRB8v<X>j<xls8yZy7&^EDQoo%J9uirbOGQCwRvsl4%rB8P)|XsQ`iop~6hJaGR*$7Kf6n+0X>Ibls=<bT-+nFoBRxue+`>(|klDO#2{0gBTkU1^6c4D`Xe1*3f2W3(Irp?cGsS1nNn_oN?6_8Qzmi6?OI%xS+dqpp~4cHmWICqUmUTu&~o@L|VOI8pA<vqhD{v4VbaDd0rKYJe_AfowuzqC7&6;le;YdHBqU-ybtByOCEJp{xzm0E|ray7FtXE=Q$r;;sQit)Le%^X;mrEC@+2#n??CIo~&zBB*bcl_30>My!rb5jQt{%FI{U6H%lBbH@slY5y+gj;-Z>3rJ;ElmO=2iMk&K+Dy^1-G*p~G-{`mrgmnYZ<JC%ycx;tQFf7V(@)&o5!wf{zU9+uMmrs=X_w`9B*;d$K&bLLzqa2XEnd!s1Du#rAxX+8WN+H|;3TMk)2W$d@$(cLRvSWR6tI+m;?i$GzC&g1lLe5fA<4tdo`41QLTFC>bDmJ{i?r|b|?9rJgW9nc#(Ml}C=rDXyjp=UTxvBR!F1*~z&>A2U_x;sSo8m>Ztt$_3wl9-Y*?w?(hbi)^E^FCY8=0Qqs1=X&p@NV70%$`8=Fg)NQ?jc)lP0yV2$i+*vqEotu}Ud!2G>~ZHuS&Yr1HuS9kdvn){>aCcK=d;=3Z+ehYCDraPg!GmP&e0rO=;*bQ`JVzWv6b^Lg#sDEMGj)u*mS{1|(Fd$YsAWDa`biA1zff8#XzX?tga?m)W&=`vP2YeXx5y+&PbCUU1vb+17DR@Q_%X~4=u3NNM`114@~kQH7_duhZvWboB7Gam3%J=nVV-Qy(PzwY6U|J4fE(Ns8#MtUtp5Ta97L(Q-ed$!1b6f)c-7=o~2X$7(xO%B~OE=QHrHll+MM-C17M51cc(*I1W_lMYc3PzInM5swePuuwv^Yrr?^<V7PsTL4-@4CBmAqc2!LcCwo=IZnbma(Q~rrF3-{C~QxZFf;K7pg`>2Z2ibQx8fT6xtzqZhz$ATxQ<}!R5XvDa|w}n@UZp@1_AHj0}Q0iZcwXXretI+F1%yhwErOruA70LBR(HgO&#XW8_y%y#P0HV4~)=Dfk{!gr7gDu1a)*^dZ=YSRvFb)(+kX#9$U9oR;jPU(bd!4K*V$EE_o+VJ;+6F7a&?k_~r(j-*LAU&m3q{{?7m3szN={a6g=JZ*tsV(YPQ98PETKTyCkG{@Q-=ux55(YyObCI#B?RiE62NUjN2M_BoCP{?kT?gy#?w7qkYz-P#2EdJ|kcrwxYLXnVKD)>16m9~HCZrQM$c@5_xcD4?A3M<cM0IOfb5_&m%;a;5qL&ngyNV9NLyH@?H-Uvhu-?1fyiE;dkkjsrz^Y8|fAk2$0%%^3j5jc*e*J7t2LN-X9v8ObTz}1kbr<fd+63dh9#IAYZNE-OkA8D|ZETM5<Q^=Ml^g`E<liZXo6y<55S{al+R!k1&8p#AK<Q9E^Z93I!%-7E!f<UJ%(PN8qBV^d=TRmE^L@S;ksNLGJ_$Wn+)%pmb$$aZBBB-kp7e~HDXpWH@p)9!6iBX?C8UgyoZWb@J*97z;!iI*lUc4!NM`FSa-?iw!Nd(xR$$>gC4iNXV=_EM&(k8=Xsjmm4Znsd9lYG)5YC0c_y}QU#j^%yEkE603*Ehm|9ag)VUZ9mQh63QRgkLj^2E=mXF#8W}N&5VsKtC?$en?^~dN7Dor;2B$)xzUEUt-QULX<kju(Zl`$f-K3xBQ#{18>^<1@cBr@>kkzYr|O<wW-tRJwU6>(KC94?*(Tk(N{l)W6;FHk6%eQpam1WJeOyBNG5h^y1{pHHFXN|!5k|Pvn{qo09PqA2-%~midPB&v34j6a3XR_UIS}<dPSI^+Ueh@aL?5TAny(gAeGNe78Vg@krl96cP;YsJ9N)!lezD8bslQvb@CqDGKpypHX1HaBIZP_1Ll11O_xO@)KgYJe)o<z(6`zgfx~m@>`}gb_aoSB0;7-|+2UP?PB_06+0r;A(UOH?Z?ukYVcm2X8{5Mm^2xqW3SBROOf9@=GMoS9916=VQ-lIwj<1rezVEf@Gr|jpr;_08u6{o&!<C(2YYr``7ZIvC%Q-V7s1l6QJ(fKfb)=u&J4g$f!Z@|wC-LkjJ6H-0am<jAZ$PAao#zsHJ78<iskn6i0vJ3TV#D~=yb=}GswjSW4r!Bix)7oQTzCbUsolXo#iYfav!xe!ya8aPK_;>lX4mOcsU^EoEija~aO7-Y<7jXl#SResD5x%fuoby?%q^zw#|g{h1*il;*%3d_n`wtF5^29@DPP{b=d!Z%rbl+M97|&1McEia-gP{LUjl20J#T_8rX8JyJ6leBI_3Lj`<49rhjEUI-yVDD!tw@f{tVQUV?%j$mZLqgq(9Ln5Q4M0Dod+nc1trMjO8+esn3Fq6iF4IC<PB3$2kOV=zi%Cyf%cw8)9Rq?ij=uTGW}ugIsWlD<jCh(W4uM*bQ1;e+>g<3Cb7)3Ls6%<yfy9L(8Egx@zol+M884^q(Dwaak)`J&dODP6bbHQ#5l-`BX2j`XTCMxtpXXgN}_lL+kPRJ%;H}cia-c+lVq4Y2c6VZ8`p9m+;4x>-N8)8E`e?22f9x(lrd>0L1DWR=fBC<f)!GN9Sc*zINaj6sfl$Q48Y%^)|_$R9H$aq8U@P#R8LOb>Gk)h-r~ORU;=)i~G=}U7lNkq+ZmqYFE{53K$gBsj~|}#JbM?urc+JHP0{}97ArR?bo{gO!hQMPMt0hH9?Ikq;O48NurPh$hlMGI(P(2HI1INoT$`3sF*VYGUZo)o8B-ry3h3N+v=Bs6&4eISB#k`q;xxf3j+?=#RyYJ9cW{1yTa9@JHFmvaa0zQjC!TOw{J|LSG|Oqq3u9TNZNi<F`%M)?m)8{_;-yxUc(`je$-k&(?@Z>!C-<$vqE9!z7;`=ZqxIDP5nM{6!U=K{gMaZK%YAV>vrQinTl^Rd11KHt-h3sl?BT>UFR4-Eb)6fC*`)aOY_&#5m9C%3Oxb?(<atHokEiliebSzP2Hh$8cO4G3^8J^2{j5lb|?#Bcx*zmUG&cTSOf-_ETx@)vu>*whIO+EL_i*SY=b-Nna(&8ZuE)o*J5Vcefs~fBvu_1A?c1$ZY?=#iygGcr#9#qn2}2`RRI8cElZvX2lQAaFQWvM`}k~Dw9w{l+v+ng7zBSER{o%0qR6A+4Dz^Ih6?PLg|%+p20IM+D)jT>s|uU!3L-s{ET}2D5NSlQ;|!Qa;dN*<L|aF=>F-mGk%bPz1HNa5YdgWj_mEZsvh)3~V5MvNju@y4(GCZ@&A_HAQm}#Vb&M^z3W2jNDZ;%VPcErhshXJB53m)<1db@v&Nv4@TYgs^9>lMoI@WWCKIkDiR8I~zu)h~;8pi%CLh=EF4$74o4&~;6RXS0drnqu;KiI*)n5B!wf4qit=;uRG|2NJFzC8@ACH<_op#nom?jRV1hA<TRY;iSw5vUT8cN1NvQI*!Sp}lNmr{YonpVQ(&PS(H~4-G4BjfHXmDJ1GA458lh!27H>J<4Ln3S<lskP-TUFyxTp*s;ES4MV|V)ocYBA(|x<o~9$Xsn>Xk4=D)Ah7~u46oxEG%!H(tEOI7bTRNsk8SaHX2M7Ne(@7>TVJD=y8e9%A@RiToE(7eK&fy=5f}RN|XjKGB4Q?e3e@$}Hba>bDHpFHS5mPyM>KKjz?lsUJyHy9&M4SvDZnjkzfbb4ds@t%QBzY_dcQEzF$WSzOO`!`{N~vJS5XV`;{2!Y_Ez;9FLb;<;x)&<(1_RGD3|9T!-~b%gu`tDe;-CD+&ki63qyMGU;oLVWI@DY#;}B50Gv~SO&^Cml&Y~0KkmL4-e(Sby`!SB;3Fpc{A(wO44oPxGrwKD{8#BH-)&PT<_@o^9zr=-d1t}7f8}L1EQ9goMCxQ~}R?Iot!P2R+3|ng)ToDAGhSvv$R-*`QVLrnV92~n<K$;Bkj<J9MC$rb{W{`&PK>g(_VWCG8=tl=e*MIdImwHf_Q!A{|f{9tu>+}Vb$ETc}BLmWG-w+G~ao?D2AV4luGsfxuO1!)t1lO^WcpCJISd{vK4k*Dd_wZZ>F8%<?7!{)OF}KbGl^AGK`|!Qqj`I-45zLyy$=^q;#w>A%SX(l_^M_TH$WR}1MB>RuR2i~_yihv~Sxe6i^mjM=^R^oc{E24TiAvV<!jO;U;mf+8nVjMh6oCNN{qFjWt<Sm7P8AGCalpytFy4c}J`>BxSVqU}da&Ll0n+l)KUVIsxFUz)Gy>w6TZ!ef2#_zpFdA85jEMGHAz7B1FUqZ#{n97ehJc?p&iu1aYMi^aK_2%YJw{E@7$kMmWJN_VCDYZP$Ur9TsM^F|qsMS_z2FKuPNhJcQnKR~RAMQOfI@HsC;MhblyPQaWcQr0`Uv>_9GiHAr&DNZqjv!ND{MJ@#OKn|Tr&QxrJI!L3qGsctAJyAHkRHVyBis$p~sFK4gh*D1_9-+W*kM(#KO&Jv?Ht9t&v%xw6Cd{yW2v*`Dfn`X^EQYx@+7$Z{vH)@CH-}CUxB%v^JICe8$IpV6WgmdreZ<Cc)4>KF!AkaX~;HA?YhBOvT695!@ao17L!26tw#o5|K%c=<f~0XQbJa4K*^Kf*c&4h%$}YYaNwdyAm1AJ8#-#Ya=-!+%n8x46#iE_yS+Ys|Loy9)X6q0%D_Eh%2lQk%QaC%rIohOCOg2<Di<VbQNaEe={vf)Kf#}`!lC5sLsv`juUN%niS9aeYQ9_wK{&I-9>(_dLQ(!|28i)#k?EQ)9Gd#FYu-GBS8HM7!K+JPlzG2jQSbXV#N$yJfI-#U_-mHHU?mKzCo`d@0k-(VEnujr8bHYF=rF@<y~4Rf6=0)*Xo5%V+r>xmO>BJN6^_}!CF+pL-|MZ*Ca988ZY)mlaIX{W*RT4<-c})0>ywJUYE0zsDH@=_;V%%R*7+|i%4q^`#m1=<YADA(^bYr6nLF>YRy`&M>-lXLkMtSYA8%Ls%TuYT5eRa|L9Zh{wl=u(=MCu7IUmIv!pikd<2wlz91*|3P?jz2i3mYhY0f&tdkZ3^imvm@&sig7QayKG!;=$E<BzDUnMwB<wI7ZJe$8$nXC~WJ@23{Za$DxVui2PoLF6^HEW~HzTm^q<dYe|vpXG5IJER(lf|XQgd>(=rU;`H5C02o9Z%0qQK)4u%_BZCAZjL?7<<z|=>Bn20iE_TL?~`pEX<FO#oSXu`m=++6wFMPu)J)d6vRY7#!;{}pmDk}u9z`dRuSeq{*0}s=pEU7n-6-&M4jG%2qDS1a$UY|_-p=!)k0Daotl1x-)=@tUvxwQF~LJdB>?Y<acP0&y%$TwQ9BncCj0n%s`7U7?lPRT4UC6Q4fk2z;of#~Tm1YU_DQJPjyT-yNY3h<@D6?rAefr7aegGCj!m2fGvpTLeSp?eKd)#(5g$%zFoI(x!AqMml^!JtO-TX^R?ZRyB|O4<O-ZHRti+`xOG!<-nc`YSqK|7+%;7Y2`<GFpjtQUb=YiDX1nZn3gJ(INYfGYMvh}Q4bwUQ%leVi$5a4q96I^qo1IYRe&iWuYf!L0Wgq9@{pjSHs(Dh6vGZu8p1mh?3ig3uuXJa|UAVUWOk9I;dOtsvwB}J{g>096=2~Uxn^9@Ws{uC)oK?DsTt|hSWHWtXLVhhU37oo&M92G@hOtk33Bbo_@qs3s0wm02a6>aAeTae`_7?N6yqxgzi9Jt7uh0EzHNr(+{Vry6#<15~hLO6==R4&N2SwXJ=O8o*!Se`Zjgw?p=QG41z;p#Oi6Quu5NkJ#$Sg{Pdt!yO=05i&E3fBR+Gr{uyca%ff1V&ES&Io9fYXze+)~S$FgO4$b0%FLpNPH7z13AMo#V^wTrCp5*&+>=>ITk!7>5|{f>#TO<DKN-n*TWIsso#TRyceAi*HH!=mpC62sQ#8tKMFTLtStaGD=Sanb$u8(aUq5hbMSWNkO;fcyiFRshIpkUeAy1~O=&y|v6w!P$>>5<s-}-@l8RzZdtiBHr9d!=7PaNJM6#4jv}*)^sAGo9^)P&O-eMbh*S{2D_(m?i4iAo2Cizo$?W_OUDhGE|JrdWUE?ik!uWGP3Og|V1wtO*ovw#PwAC3fg{d(i?S?mA(v9-{2hY16V%ma%S)P)Dn<b52>*5Vjo?&A+&rwITf9T<Ivce;N6C8azHLw<Ayr)xC)r-L6sF0EVu6_tiP`s0)FpE@sqSSBIs31G;CgRUqVyp(K=&T|DdSOEr^sOK`ER_uUp(CRpXZx|2+oYL2qWXZrKsjJ#a3aJsC%9u6D&Ey@5dW$~*S)V8vZNTmlNSJWooe)lBEX*RK^1U~Md4z)<sO2&x5r{EqqJUJ4YqVf}5m$7=RV_-Fe>V71-wegy;=7k%QrRtmS{-%~0d}L%UGI0<3(ZPDV)QpG#*?T6kXlvOLk^(kH>U@-`<;ki1p<tK-w>~9w1*E|M1phqAqXm%QvarQ&rM_9=iE&ZzuP`ed~ATRJ}IL9a1emdGS~*6KxP63&^u_Uqt|5mGX`khr*nB7m`7K7g%R}6$%AuwG<Nl+IB}~F7F|PSAd6&H7#EW)+r{eiama&D(wJkWFY}({3Ct1_Y^`=p1SgRLc!j30FQJ?w6!ubqAX;;?AV!jyFa9*532=dguSas1VD$}2z=omdZAM=uT5dHK#(%nX+KMA&&!fz8ZbLFYlS7$|ZW1ecNH<CoAWi@GfVGdy9-xgXUvB?B&c$&hHSyH20y7PsVeFc35u}1&=V-9e61<rVpJiglzLCy}WYb?`D~M9ohcEKX-fV)TTky0_DzYMu48Km-fmTQtq*2KB^Z0iD!*kP-4(8wSdu9`U*3&L(F5M8j+gz$(V!U?vL+lL@1F;agn#8!h>LYdv9DNc${Ez{Rrw~nKJcz`US*iW-I0;Q{n?@39xwih>%4lAiYjCiBk#k$jhVb@pdZBb_#PWolztu)%glTl9jEmWAOGNAyghW8*+if|cAd`Ukgpl((C+_n0F!!<tfT#`qMT$P~`Z<rD(Bw;v+9E(DlqsJB{f=hNN-%K$><dkARG`x3LnOxyokU4b;&dUhp*)p-tzb49H$FlSAdUDQgbFLA@*5#?HCf>nF2Oai1ao;oJX+|?HqW2st=aZaI{VQ`{{n!N11o6PSrYq2U7A_q?lks*{aQrjcv8ZE+SO)VT+g2IlK>&uho=7djhd+&Wrn1p-U4C^b7&Bu-Bl??gJcPA(n?eV_QV>eBY~#so9L))B3-I6o|?y#dKWo&!mWo0)JBExuYxJPkYlO|Ee;PylE}YryY+&qi@$t}HAkKB#rOIWuKUV&zVblQkYWfbU)x0!<M*yY1cK(&++W$x1D&S3E>UF@3Nl0fI1(dWSG$7Cs6MhM^eEVL%-h~uYj1f=I$>A`3k)~nw4}M1!az{3Q}=5E4~F(nL^=HYg#XAXSTMUQ!d(e+w&a73T7dYUs15oh)^5Qph#J{qh=Rt9dY}uT%@s`d0I6mg4H4fE0P;Q>{6Vg$xO)Y?@7GM3N1Z9vufi#bO;jfqJ&xMmtbslvZFPK1fU`uQ$n-yfn~6PC0(AbXoO`zv^mTD++~9}UBEyfeBBFnQ;UklB8S8e*Pj25<ALrf|b8=;WoP>ekq<{_%Knfo`8v$CzX1bsYm)t<zS_UBCqBmj;T-zKY1EuMownK5odsKShcKrPn9K=sxC9XQ6i%9w)hE7E3oHuqk>X@qxn0Ln9Pf{YprYhC4*aOQpwgPaa-Yjy?y_Bl}ONM$g=9Y<s7=CDU3jD!;;SzGWaRs&UpO_BHRTan3p&C#+&S7L&yfd0n^wWCnN?-$z9DoUhMF?jQFnTfe%Dgdd8l`hh<Y-2+!pg`M0WffBhW<fP)(Ab~7m}wvR&Z<rqU1y<UdJOlCe)Ribyg0A*p3bs9#M<Su`TQ-UWS4`8*LfMJsfEwJI_bbYC{4?e!;|%uELU;BE(_z&S|4gaAvEXei2w{{kG0BU`=`er7S5aK<-bl&^72Mq$W<)iw2*zq$A!5cSdI4BDBY2GKwG|k|m{P^r`|X>{v!7KyE)GN+DU1^t$CAUEcq))ZzT|Ym9~sWH-7f>OxON>(jz7Y-yt{Sjtxe#3e{)=w3}3vPl9*G(pavwN;n*V+c1-gxwrU0I%LBZ54tHB^b7CBbQ~&&HBLCIEqN;2OV&@zE=&!;C$*IR-`4udF8ITFH`gS00pnsRRvnuvS{WU*tR(U18h|kpUq@es`jv%S*Q*WwK`EVq(N0T_j_WZh{2fOoEfWRV9K@<9E*zTfUMIuq3R>;3bm-rLj+88vsMKv=F26yv|Q^cFb2VCDdv5gh(AP|{<+^g1f<F#z}ciP>#Tp{f*X*PW8H+hD9D2$6v+d&%Ok++eOsj69K!FfDD^&O!H5t})Ay3Mrwah-XQ(PFMxBU^*q4f;$lfoZIVPM6&Be+UK16$631UcN)0u?}$qs8IcO2J+r6;%IXUc{Qy)8=HL#}sl?3%x>Ll0UobpxDet7R!iyuMJ`3wP6LDIJ#2k)#B`82zr27ZVYRHITh=ie|El{gb4QQyozDi|%Wbs;>0RMbvM;6<9h}y9m@>Va~tpS>OF1v%UPDGBx2qH|4zC$wfklh1(W9dIQe{Bsbey(#wal7bvN+4JUuemOp+4Sk+O$EeBcw11egPNYOu2uN!&x6e<J_x~p={BXi?1{?}ElV{&MCDO7WJvXzcCcQ~aL_5fX^0CGCq8nS{nK_CWf1>WgEpD7+d61KPKrPXJX<E@cLO=)H_(EI`Kx9tFKsuzJjY$ECF+|o<MUcr6&6=oCB&)A`j)7uya2&t<NM6BhS8GP(7K_@EdyD);)GUg%fa;%ASsq&nPl(+xNP<)GM$2mekpq2PD2}QVGiCIVM-p+v2OC{hz$e!AgH!9q_1<fC&Vv8S21!Nym^Tb><PwX%w;RQb(R(*L|d7Mw544mTv3H{MCc?){eLC;ep@bJlZz-V4<x0CW)g#^uxSIDeO7>E)o?#n#odb(TV)0_2aD(zkOcltxrlZUfvVJ_t?xPzC(b{9-Ob-E?xLc^~PES6^x?SDxCL}pzMPUmyI-o1&rh(>QzW8NY(tAPim-XEsLww|Ib5F<HdEjZiwF^PFafAn&J1p<$$S4$c9bx*W{{nii{oMiX2y^5mPAJsIk;Y-eY(H-lzIWc0aGX<nt;Y(cfrsB*V<*u6pZbsjdij;|qp7G+O6*VWI3t5gql1g(Gfh@DXyy=eojL!*6{9q^cm`N9~*Qrc;0S<#$O*~#)dMIOeL73OS$nvIO>w>ZE$gM-r1%uwvo(&lwuT#iC`hUnE+?QOd8F^qfyhBLMe;aZ^*_}2ehF^N|B5Jow$bhfNkz~n2xitZLU=C(mIGLmqc_kkVke<CNj7Iu{MPP+W!-=GZ#~5IMrXV~bn4O#(CR=3eyF~au#1>X$#$<mB0vR2h>L%~u0){BYKk(odszjG3DsNl*y^Lbj5lUCx6w4pM`OmBQ^*R9ELF{R1joAXTlrRaaTZEF6AmmnmuqFfZ;MZyF*d9QdS-R6g3S^U7Wv_uwgVr=x0#5^h&5X<X2(24kHay0nF~oHyQooE|Q^gp!iA3?Ezc-DkNiGGdYX|RKRlfiP$0GCWKylGIW@%#UR|A~|taSeEEWm!!khh-CAP=w;C73QUVAD~XFn3W-<<*K2>8roWrqN2kN-`~diL$UX6PZC4+@1{@X!|fQq~;03k8H{XfycL`u*tzpxn&J%d$M!0%j7Ku=yanlYM41uc~fZCCe0!iEUXHfmM228_WFAERSDJiQ&9r<(;Q8KK7CeJX60leg7E1U6#qu*3CskWm%~(JNd;X^afnrsXV5Etk9-cC^s3A=ztS3(Fr)`71$15u)FT)tn8jX?uVv(_zy7<Ha_*|&;~(zs5oJtO4NGg~unUMy;o5{0^7`9B5C2UY-39>uQg01L0nvqF5>0vVbTF~&w0?ordx9$KBb56N5*5T+FB+=1IG4)S6Q@ieCfzy$HUzpD3IgbGk2}T0Yb@H~70n$lw^I7K7r<c80hHDIdUfyXh4e6LKp=*><qZG^pYOcHdyrFH31jx9t~~(Jo$tH)&j16@;ZRa$JT8w_^p$RhlCA`E<aU}awBPoo&~G)0wru|Z%`NG)sGa;a^VQR5jD0BJqw2M!$Y`H0Tqy7G6>O~zjR05ySCMp`;AR_&9pcWWgo4DjPH^^QB5!*CvLYK0E-RRsl_Zjty2Z6`;|8xOmui9}85Rrh!ij_3E&jk=(evlPtfaj@gpHx6kEml2Pt67OUQL$238z)*Ck@BOHV!+v*vI`Fj9`pvGqX|7i~rogSj2c;a&YTU23CQFpSoVnhJ0OKz!7WQGr{q@&xWlmf&^o5RdHewxp*^MaAgX3O;N7x8VLvoBv;}YVL;nN3v*^rc+`el{FNvDTYcw%c`xY!UvXa&2>c<tU&pg=ht8xELy_gPQA}DSWbj^yznKy)0(HC+i;R%PfQt<NyO%gOSlIM0#0?31a6=*)sf6K{jQpAgHY!`V`F-uumm0rIYmOw-s-}IX7IFdihy7PTtgR7;Qu_q-SX8b?Ko6!JJRZ`^iD(7wN7|T!s^uh@wK<``RE9`9Nd?pex#Y8PA}Dk-<WSgYfF#z+7K!Eb3HAZ*()veBu}$0)E(&oSJ-RT{!5s8iem4$xTr#{q2oZc~!I?zbhC^Xg1d#R>7F1FKp^a$=diX-dmv9+Q*#8E@ZJ!4;brRo*CQ0cql6(x4!#YVK?fQNot9QxzK9YSU+xC5$1r<=K4b!V081{YFhzi1#huU=mY#mychANlnI!m9b(wd|&%j70qrX|5sh&5LzfinaUH(T@R(roz@=QeHqk8X3BROYUg!fU~$zq<Dh+kaopD#!(SZFhgRtDN<s+%xVQqp?bs$<Q5oUl}nD*ov~j=`Nus@Wn<s;QNtqr1;8+wdywlH$&DS2jgogHY&p9Va9Df%rMlv2qh~a=|}g5iO~A?#f6GP?-Z6Pska|yY;k&#UxEML0Lhtat*FPS;%E^=!V`U$?vU8mceuXKgYX*^AZU59MZE=BQ-SuR&&UT)|DN2t!dXY$T^SFtsS6MB8DBu^$^VB}o{8{m?3*xFc+|UD9~JT9j>=SzfEsq3K1v5*kidK^A)`85bVnTp9RDz!;5*~&qi07o@iJ)v6)*}!4#*@9wUIJ3REx+b;wXqRP|421SqV*+Ec%*)7(OMMq#0e~cuL{l(_WM`E;q7oc?sa>B{O<8@pj$?mRd7(BRM^~mkYDCv%X3N$$&TKd2K9r*6BEga2tyiYaR6d=6trjh?E3Ijv@f%LN)GipIrea@m&H*DYcsOsp>vASz-nM1EwrP(lCw&4h-j8Z==y>KAbzc${q3nUknNmxRQ1k%xpGhE7ZOh<$Rmc3&D;6{<&)PE&il=8AeY_B1Gaw6P>wfKUOz43SzT1j?u)R$A(DQ#AtphRa#8b%t%#W0{+@VARJzNaqHNVKOD`Yx-g#EQ@3^=W3J@b$Zp11J*3phFH_QLn;_?XrMD_(L<+W%S|8?2h?-=cjBI)O*n5R!<jR#s$Kn#WygWbmrs=|hy(q)Eu>pudRW62!tRQqV$CK{6E}x}+i$deSv3DRXp@K-cldw<{{jUZtLZ}QH_Fk*$4;sz{b)yCIthxAUu3k_mF&MCUrLm6_PV#gM9GO;*{7pbm<U>$ihE2CJCu_<9{$7NdBPDK4J>`kC_=&fGZfx(6dQT1Q*F4&b^%}de;fO}c*bvBS3D376!wa<KjC!NSrWU6lcVo)ll8rKG^S0XLiCR7-;UW*qOYO-Si!vkk*;Vdv-z`mFjHx!Kxs|8LbkmGNdh()li^_ow^bv(InvC;L`@`}41gFY(j(@zf(Qx|3)UCt4Z+p-MT2kPd<SFmj+<!Xng{6w0`GW66*BAQe%R~4uBX|@urbhLLV>Fo125$u}_9s(~HnZ3o|2%l)y5O21E#drBr2hGP?z(`e|MZgnr#R;4t4ruDMrM>4p+^7-;Q$f_jn8CBrmdbog`Guwme2V^`%f7~DG;B4Gk*xSv6NBN2Y_u0!fIsoh6;Y`_GlY5Knt6!$wRlZILuMma36Ok9RlAJ8HxYLEo1S&n6C2FXTHw3DXg&w-6@yLScst(^O_<MS=m<F34k4vk@oa`-?I8o`dMK`7(gR#BAsMwtXL%p$%dQ-uir0XXr39gg#FV^R)B3FXISzb1iq-_O7ZR1@*raoGVv<N=wn1^iPGRNv#R*^s-e9^%M>oV3KXRhB9$ZmGbXG0E0}yMf*MNPT1^c9vZI?W0AmfO^F(QUtd1s3Gn!#uU<|S^?dk^~gv#VgAp51d-zl0se%lkn`G(l^p?d#ZsP3?c4(+1#!Tbj$Uev9YTD)THz`Wwd)-MhDD2+Jh2w@Z(Ltkv7Jy@Wc=9Fj3hfn&LQ;iZ4?}m|}6a2)}Tfa@tDr;oWt=^^~M72LGMo5EEC0IEtHs(TtVzQGHUN?$3Ko@xIRH5RL|0=Rho|-XtvI)6>-m*&Aa43z<I`h6qW@(!hpUoI^@MqcgZdUnfw%bAefMRI+US&V^0ShI^zSqdOr73<$&mV2cUfw%9>c{Ab)<HcUrt@io!bylkBeAO_u3kWD<^nOHz)Tcw&=Nuz?Z(nbu?@l_PCJ2Oaa-;8n2;>zch>xLoJvz(>TDVFZ&F;<6^{2ZS$>qAQC`sTHniwG(JkIdcm0SLN__R5=qr(F-(ZOmL7k}=auFWYDuNPs9{zzSKq168M7U&X?7eZFq1urGY!9jL3IEhpAh6~8dSNt&OYal`!H~hs*Y=0u{}Gq>oIefEZ#=>0mup=v_Wu3RZJo7TDn#`U*}#Yt%d1@F5D}UMI?vnVo_>#aV<?G;>@xkB=uH*Qt_-bud2RyDW+Jd^@rlEey^40@=-Rxw0^}L=Rbk~D;3WFNEvux&isrbS<c)%8eYkg-W=(&|-E!SD7$tGK*>yZwuf{E#mFSs(M6EHcDij*9m9ze(E?R^s7UTcKAw9>XoFG(#)ZQ8{44p?A)23N^#88k3us=wYE%1A8wq08Na~Pn8DkQTNq<1$$@n@AjX-yZ0ixr6&EI48z2@~|FnIOq?O6I{`T+IqTbx?AXJ)W4|T6Ct=zQ+W33PV{=JBgK(YKjqG3s9VJE5nI6Aef3J`8B*+UIrD<$9TM%@4Z6^<=(p*6dpgo5Cm(NamL+P5rtl|m^}r~bJuod(rped<0{q3t_HBI)t1yND3R90VVAn}^=Rbmvx&M~Rd1Aq6<hp|V-*6OW(D!_k)j(?dRVw@Khh@JBUz7=nsC685O;__IOUmprD<5(0h(#KzZe>C#14;E<88(lwAeB@JgdRjE|Nv&yb!`;+KvTtW;;+x1^r&#lhFGmL3KQKwf#XD{MY<b(T+H^rjRyDlP;qsAtEfkIKil^84lE`)eF}kB#<@o59vIGkjw8q6gv%`c65y_mtX9T62d2oO}u&*qwb~$-NKheRbyl1rNLWSrCX9;2U!$RTrWd}C6hnNpnc|4GbT%#-Mz2qR7?H<7F_(!Jf5i)QALk8dD8JE9_*Q<r%o$Nmz2`yjw<)d%(yw5oX!<Ib=)HmoLdKu0%P%V>NF3GrJPO`vFk-niJp~RQf@De7=ljV2+P&9>abdkVbQ2Fn04`5{5BN4`+L>o0C9Gns)uvS4$+2a@8^sK;}R6guA3q9Fop~5J@1EHS@#$}mUfCNbiIl}7pn!d!OR&YWm_{tWWFi0l<*0eF*5O<piGN%?|_6Fjc49O?%3#6!ji9pS^vX-77mL0g=ZwFhn_LPSXbec1qVf?g->lSbIfS|=;ENeqRSMBb(2bR*Iw8f=u~!WKTzm_BV<sOk9$oW@*A;Xa`=k5YK009j9Wuqq=DkZ_j^+IT}{~y!k@iB9N+u-u4@J{iW{$iMkkih5Ohz-(+^W>y8&;*X+@_kcW2u>ds(WV<we1l0{xr0(u0}zj})YY=~|^nZvs@O2VLM#b%v$FA6O;~o10;&xFcG%33pbqjA5bd_|9v3P&3k6;$tPL*g{>$F#tE1!hvl{DHS5FA~i!tbg!%5pOi|L!M>00x*(Y9k?O-7bq@HPgfAP`H_#9<8~B+=h3h~Dsn%TmFhxgL#{i7;B6N^oM-pSJG#BgMMh~{vDm<i`4y>6OCZV7WnoI0@B9h4xc;;7C*74(?rvf8Fgb$n3;t@Ngz5$dfP@YU0t?Ml7U%lkFDj;NT&DERkqSTakpsY+fOM2d;U%3fV&Ji@Ftzp<vb9996FeR#O>=3wo$idB8I}#vBMhc~@S9xS5(NDH$vTV1~aa4F7Zm`*D8R^+QKE29nc;R6bXp)E6sbwcTIc{g*t3>VvGvuaX=D65#{A<{I6(6u|fL9NvF85!A>O>gI`Pz~3Qq-s<OGlgf!Hw*==Lg5YQ?sWObaUPJH0jtyNw%$W#Gm;KW;c4~4&<3z%yfO;?;<0`_0J)VOt%&@33rrkk@s8mE@^DHq+*7oR;ja2bIN;cF@<{Ly6)kZEU(d+FuVSWt3w+^GCd^^!b;?8L;<(1Bb^w@L3>iEg3}1^-l6bKaLJcL=}l&^q=~Ia;YpdP!<UBM)9$yT4aWgJUn+WUG^<mSrqh!O&PpvC?lFR1G^TKs1CZQKhFYaS0f~`Ts)eC}I*zW9JHkDP{QF(T=Ws)d$o6Ta4(Hh|l<R%%iInEdrVkaHod>uZU6i+!pb0)!LWF_Rxjxq4A^ikUVHn69gUh&w(M~LY&wjN=iD8edr>qX*B22am?)*0tV5$dpC9MbA$rzoHBAg(Xg_j?&cJ*QI3cz#fvJ2ZT{CNtdd_k{)5#pgdJlmX})E^(($n~hn@QaGlV9Al4vCd;l`~6WtgIBqJxhN|4XBXU?nk#u*0+cbY{BO6wwb8LjM-|Z_Ptor}LxrayuqeGw?4T}5Ok5QUwfh|_7Ad0*!%xg`)6;fhk_)cvKbAUx2HcjwvT9<BP>J3TI{Bsy_~!q86!g`~Cu$GBgW8Rp3seMM_$(rfhw2(I1%JPTi)^b<k^`OK#fY(bGAEU?l-tMUj8{1_ayE9&1#Sqyh6d>VPv{`kl;3~8mP>?@r7Fofc``>$o>>7tFU3d{4)Ws;sa>xWaqq`F7bQiR4~aspfRG<7M-=|WR}NUDAeVjm7l1`*s$;mZLP$QWPX~(S|L=uBI*SCFR(;;Xr&en1iWfAy5gzcO)|Jz)#EnfZ(NctVMV%d)&`Wqt+c(eyjlfVIy@o=0;Cey+L3vRAK{XvhIN6njzIE`zpt>!WPfLJ0a@9Ud5dK+8$6yj-sPia~E=E!@V<2vWtw_Cw(HNej4ABq5qZ(*dg3wmf(KRK|fRaipqCDKP!X5bmd%(Q|71O>dP|I^@5X+LzvWtG|3+^Zv<CU+D{lGS#6Y|l;8_wX){83P5ehy9gJH6VRbOGVzOSlr%d%5dSF+!8^705H93R3hr^l_x)sDRv?6skne;S1omia7$+^1*DL$EcP?B9wLWt0J8}Fg|@I=iqs4F`pKUPQ8;@bysdYvj(#nJa9=Y6s|~i-ZpnvbXG0tmZMqlr-oi@U2bVH?bWEF)wQMG+$tdb$Hi-=pvcpoqMepw0th%QyThW-e(iq{l}`mBf0$T~o%X6H`K~{<l9m;ytCYlK3sHZvn*CVm^MXdf41<A$RZVU>km{JJ#z5Y9ri<EY^>KXg$w{8NxU_&O*Rz-8qguMz8KtK?&a^f$q5ho*@`=={^I&S`1jb}k8yn~Af%^rLeedPrzp=2JJ25{f1a2_JTne@{s@_U68-vDMvOwynVSl18Nnqn%_Dt*ydmJpibx4-jFJU#GH$E+zz<wcf>rp%kE@WA_YO+HS4Jrt&vR6D!kb8GQRwK2C1>S@TmMKva3Viij%Y@MSiuL0F#Uf!nAAS_S49r+?5QyVSRS%kCxCo1|WVQ`*1t*v$yn=pzx#dNbP5?oAF@31)U9%cIM23JAE^#bG%Cv-jL(Igcg-hNq4%lQSj(-cqLVX;%h6+TpPHNPBZsC5q$pJWtPbV|!Bdv>Yd>V*>`<+0b(ebwKopwrR@HwIRz@Ks;hbYk`xK&pCDRMt_`)U5wpu`0U@Ykbn6JyM!;vm4EO$<SixD6P~RzZgjLFonncE4T*;fBUzmtmF4jDI@1j_(P!Qr}1yJ{LgDD7&A+sQW+hM_(L8_TrrbZ=%N&8E(0%ww<VtIS`(~eek>-ZDrS(-IQ{8V^Q~h?BySA7bQP!V?Y)ZYWKxKIQB9O^B(CNhLnoftWBWbPC4h^eLL*67=UQb&s^!dsz5`ta>UkH!?l=dHONrqh^)U*V-Pr5K!w=~WW@B!^Tk+(ig2wKCm%u4!4@;tbKHk#TG*`DTs_(Etn&{Gb{7Io`SiKPde#nj;sNtGLhN&|_(3=Vp#Jt)d1>NVr-VC0fmIh~SHr1zmQvU%cYHcmPrNS<<r$OJqeJB-g10Hv8n-owx`e)M^31}4>$<=M?g)9MM+ce>nvk;u6h7-RCsbekR6E79E9q6N!0HfDku7NyN@5-7`4O=dNDAwEBqxQ_(@|3OkB#NwxC+LC{1f)RFFtI+RCM=nM42Ir^NB+F59cN>c!uqkBI&0jzvc%B1&0$I9bpdEzY)0Vzi-sd<bG%;M;T*SSyeFOB%P>u&e()$msn=j8eTTt<#5K8cQ$brE&03@0sIdF>WzFEKLCwJZQSYKNy8R`0K^~+%o7r$s)+Ay*3iZUps^<YV96R832}Dhlyejpn9{A>v}tGL_fCZ57KH!*m;P4?nE`?UlK~K@UqBNU?PVi{G=R*+1_A-i^;HQXkR$*$R5nP`H0e-D6~L&>kIg=p5!Dc-)klQ`H8GRYRY@zU`&6nK;ZU#@nI9FMB%+@ngJ?UzV3$I<T!<zLh2{2iZDoKDW|Xc7L98-yG96B4LY1ymRz=-)Z0q&jhn=gMYy&F`i)pb$)8=F14j(F<&4lG>hl{D1pAd6qHW+1LG-Nr(HnnuSRSQG6m#2mdRr{VISDj6-kMH1n+5c`q?+v=PVjg_#En+n3yn~5!CI+J{MB%2{JQiT24Z#y7;9!)943?!H&*b4)ZHu}->6$I<qEm&avT-#t6@j5WrWiD5$JFDtW{bDC?^^WT?{A++$J$z&&v9X>ZoV))s$+1dB8yCrW=-yfY1*haM&Up=FqupyBcp>QlW~tLxkGE+fxY=L1}=Jd&bT4_Zje9P?n6wl9}3zxkB#wQ+&PyryA{+;lw=VZ)^XqmNfikM)P)gqVK!McP515@wTJcfQ2j(hLxWn5y-!n(SYDASVGnD;!9Cieibw)W@(HoMy<#5#(bd(e#?s)1y&Bvt?a(Py?<akE#0tYi<>3codyPK9*^S0(|8jYa2&)&4%FIlK$E56L{`zq-QXV2@kJSr%Aya4!430N8CFo+UMn<)^DUD8tMI3P}-Y^Gywz_m&*2QHz)>pNvc&)oBQ^3VzowBHYWh5OQ7mG_r2CghFmu-irugzwqSF3W!bV`>)K)3-3DCHi5EF+glUd&mxTNkN$gD_kjny5Vx8W5Uav0F>g+Nv?P_{<l$pgq52EAkt*(a0K+ojIu%^sU9GO7gnz<V0=Tsm-psBgv7Mcp7Yuu^Za4%ZYHt5M_a)bIs1r$EPLkZ#J7}t~tr(`=>_sPG@3o!sK64@SQL*8DLHbsv^n*ta@0DPm0{hjEoG9HkTdx+Ze)b=-%=5V{Xn|KeGQZ%lM#s?!kBG+>5YTwy2b5f?TG>K+L|)DvTxBW<#Vpv+`)K?^_=|o~Uu#DJYy{_V}nSf8&S#?xITVgD3(agd7-H1qKW2t{>~Vh7wQWh3*-)zI|`Z@n7qYbM`#Mq$w!o89N7Ry%QD_x#k&RCsuPI#&vR1NGt}4xGG`N<fIZndu{}vTHSm9e(sJbeADpN`nP0aT$O=9#q`*QKve<pOc6hh@AXb1#|B-D|IH;x=Mu0zQgCPKs`{YrfAS<;bMHQ)NZqR{?Fq^&!L^I-kfhu^v{fvwSd3x%$newRbZfHaBlPqeZ=32}ZHrlpn^~r6-`CZ<>Oy6fKYf*SG7rfr4W6~}K-ThbOjXC49U6Ho0o#;FIsflo7o54_HtmBN1Z6T?$z(FE0`rj7!CllrBa>V}v_eXX5R_+&Ig2G5&_;#^<vHWm0$`K}8)Vd484DJD$jHcu9HZN~`KEib*=Q(@CQ_yxQ%AC|9P&nFWPqeO=QKamQ6iSloE*O<ie^82_(&T(u#yK1tki%57aoXUZiI<6Clu18Sc;~K0Kg&fVg7z>d7BvHN7ZOif6jbcmL}kw5p3@zER<O15EW>k&HYI#q6LaB@S}U~z1U!EAQafJKY#sR^Kb4UKkjG#C*SdFm;Ic4{^yq;-J^TZ-~0Cc(j_;3+mgd}4T3}D7aff8<7;-@@BVW6#r_CezkF`(-uc~QKbI}r$LJj$g#X}^+>e`M+3lp{ZjYNJL4W2X=^{J#y1n1G?0)aylMudhC}DeUu^)`GIeby_a~zqS<A%%_K6lbR2W9-$o@_0>Ax9}A`?|EDrGpQjSGw?z(%;M2%r_s8?&Ct}B)9jEQaXGW9F+eqVf*&-L0&GKtI*uz=%B~A44avG<vX*t#@fW_#P9IPfA_k@3yz<(DB#|#Ih8>@o+3n$P)MwaiHPQc=7I#G7$jDOX{T<m4CF~7og*Dk;_(1^r?VU%4^8AlAJB0B18xN;A_L=KCJPZ5Pr$;3`^0sl(&?g$3w3d0d><v3iBiv+l*|UKJRq+z<ETOtS{}75%3|qi42oVao#=M9Q&}d<x=@am$E<XC`LzN-0K-rK93GPigz;b~5D7(LAPW9I8eH2E(8=4*Y6fbBds$?1q6Dip>#OpAI_)n^E_q;HgY|?oBQN(a*f)`Fy~mgat(5&VG;vWK*m0B_ebwcK0yuOR+90_vsHWUYIW(8dS}&~7JK4HM0J{H8T{ujeUUl8v;cX+o?${r0r1#u;8*9x^utX!N6D>K208G23eOrN|341R|I)Q4AApDqih4$LXa_%YJrr3qG6?1tZ+vg*yw$;q6?Y!XBkw&%6xg-eATBlGF#A0qMm0qa0XVbO-7=ws_HdQxN2qTz`*8jv%`@IOSiSXS+UyCw+L@NBoI<Ii@kq^+i1+pDeR)=pbeHa&u2zdbxR@U_G_t)7QM#t}(1w~Z`8ubIA+i%K0zMUg`a43LKl!@c(eX;E?OEKH`9}V@K)1FtbnX>Bq<@8EbjO8rX>2kP`kJ`?qZT-CNnTD^W%3vl=<dy2(uF(F|$;qe7bT_T!Fh*Dxg(Q4%=8-CBe1ftMh1{8;Z*?GLTg78GCT^hF3Iy{*Hdtx3>gD@SF6L_w;WEQFDvRVTF8efaaIC59j`UPRE)@*=I^(A})t#P3z`(8pS5|UWJ2#E$h@+^mHe{Mq+&xCSLT}XQ^mq4xsa=$yj0*Ea3sQ0T!v{)ZYd=tVZ`4+cS)U^Ui2-fOv{+H}m23D!R89EFBU5TGACxMs(V+rt;)<>++)CZ$_}o&*A38<amFko9c>eniwaPCJ;|OY7&KHy?gp#?4rhRJwzY)^#!A{P(D?U8xyeGrjh3bAWi{}l&D7}>reK@cs{RvXm#=JYE|3jQ-e*10a)CR-?3w3l>LP6zPpS0bP)(1&WC4eGiT@h<W6H79D&cS}C4ratU3gDtu0pGuH0#S#Yo)L*c;Rp}6TjF_P+~xJ)Six^+>m-=|j|83OF|m$zM(qgYs$^x6w%`;TXQwurQcrMTVUmSYQ;dFfOXp!aJOsWOX@ZTWJ>DL~e*?JmwN4m<`4Vn~DyVni#Ee8mE*|ud1q_o}hq-6mk-q0FDSP%5KtzSvL0CHbP1|(-u7h1%<|^14YI6ZtVF)HK=r!ib?vM1}1V_-xxQqD|$vQKEno1}v2@?w!FgkuKnaoArrkwynnmSg0g+8MFdftXzmVGV=yipZiFF0-HrG)bJ0O`QQf_gj7HwgWq=Yb{Sg%fXE1Flb-6NL$_^6<%XD@1E50$2$sN6d6Wk}4dwO`T`i*Oe}X7orr7rSrEtQa?mbEi^KFoQ4Mze}M<Y$p>piCMy&RCRnZRqtAJAzkFLa>g@>Ig1%FSTZfp6vFzL$O@r3~0+}=5!$V3UOxj|>M;EI))X>|oc3B<=d00mPoW-~S%yF#VW6&g^KmjOH;o~6yHh5Hvz@Lo$t?`2jq9X!1(9*eHfah0>!9a&o18vKRkao~cULIKsiBa;tB7gWG&D9D$nUaDzwG6Zv_Y7_ISqTJM+SqncbbD`Vng%EZFq5g$|Ir80&v;|^)(~`+Q|PU+^&t_@J{i>hNJbpk_+@jGvdXBhHO~?$7MUih^3~Cr5lhM(+j(wqqc1=Zp^I*Sc-p)k04=M1W_QhYJ*W1pyuMgiYZ9AqR%nC$wmpFRte_yx4lC?1k)SQu52PNWr5tWtSkFD#BB$XVO9Ru?!g-3nvSv^i=Dpm4LmHC`a*NO`@I^={t&48?SUQ8Ws{YZikP1~hjG(p7a4YHn)jW5;8P;BY4Z);K&Tt#_6OS{2>Cf7BQb{g4!?KYfU-t-hq*xJ57y_)2{zRafY5<dydAZ3I4+|AZDr<hwho6}8aoEN`()e>u`+i~}!;f1J>Vc!y`jzB(ZizRsU{?;usHy$h?Y2wsyKW&n4daC6J&aDefZ)#TnJG<=rhy_@frHj>nC2mVike<|!E~!YO&t+FNxEPMk&1HJ!Ht&*w0=~u7@1A#+IN;;PQ|B#iw^`&<q-C~ka^bYmi+mH8ED3(VTJ>Eq#a*`I(8FcRNL9{6sN1K9gq37q#JU0h0Hb|0SfVS!jLM#**=@esh!=#BbfnI02f0z^w88qux=3mflj0<+I{4cn#lfi){j|%*qdp_3=NwsmH@_Ctf2Asy(qtRw#3MBgS#PRcmBIz_@ArAa2?;wKGg3U;<yjO0`m=8(L$m5o1%r$m2R9E6le?LF{LT^ce=W+OPQcKAwc`g;LdMPKGXyo*ll94t>OsMmi4W<Xv%L@j{zculpBZ%VK;RE;W8Gv9#JeUC6hsnO={U&>$p-Qj*aAECa4|l{{B-U%4yaJPytq7tcUxm3$u$`^L{l#Pn8gKXs?OY2TI|QZN!wxZIfD1b*Y9NEm^lUq}%be1N_O0LNOO|4X;V5iHI+wdo5yaGwb8MgrE~8DQm_wI0YUlx}CUbI!p5HWcd?Y#l1h|yS^iGP3FLm1TltUHnc|qYp2;&PIkp{gexeG2|A-PErkCoNWOVB8ii9EYda!(d>PI~2{OSs2AcxCCV*1Y56~9?^Gzk;^z_#Gp-SFZyrDJ#x-B$9el=(s%o$%BG-u0-AmU`qCJi+@+<_Ss`0|zpfDzkKx-Dyr%tTiLHR=}l+ykx*Jdbl$uzg8`6coGQEdoGOeqCEag%%qk23|T@p~(~>-5#d9N3U&&Y?>1iWaEzyC8MgzI;JHs?<2P(xQ4mjJoF}tW%_n=)rO1WCBVi`dqKG^R1!?klEg>+0OJT$s3J`DS2vDX=nB4CjT<-Ke2%|RhKbC5@v1HGfG~!&bf%BhKuIB;5Ntp(oqW*Pt>h#-i*rfXbvqoh3l|u~5|jbr&}5+OC=(-QomFCu>XW({GYL8N(sl#kb%aVTm}63zeSq;P!A&8~s|BkR(U^XTT}&AsLkd&8;!Dn`^CVJ3Fb$z;JAD*rWGZb0d5X7(QWwC{q((FQD=G!cEoqBd4`sIM8=Ce<jbkWQR8qu8$TPyhu*+lM;7KvE9}||g=W;=AkY23Pf8z``QgZMCAXXBvB-#6I<+q*1I#=#Mx`jND2yEq2j2^@01{A8`75>4r{-o{a=Qg?-oLwc?7c=z2Ia&u~C(|BSH%o$U2*FnL-D)oOYploUMxLegHp=VvQ2yK>1jr;Z5yZEoHRe=}?c}plD6%T7optHdf>j{hOzYryg@T2r3OYW2q3(DR>JI9|6O;k>bC!=NJolh<)LiMIPcB57P&E{N6cU2}6@?t}`}i^<*)mJ0d_h(_UD}i4FnGF?$kWS)n8@j!)r#RP>d{a1$grs(f8yy5Sv);-0h;<_G-49i0`Y|Z#_?MZKaS6mhTx>IdgZJn>Zjs@<H?vv%D55`8^KKMS7#ud7d{j9pcb7uV>j*hJFfn(>RdobP?4A=zv1$D9U>naBluLh^eDDw(okA^2@wj{Zlg&HE@*^Nc<3i!C^%1f#f54iU@Nxe#!`AE*`s&DtN~qRF%Ettj%@MC1Adk56h|l=WpcJE)=A@R+5w|fK~jM~iIh-u+jgULGTnh^TzOFh1$1H=uuu^KBM(@#UA1DsQG9z1jJWCRZ%)Os0yJHA-l{K;$m~VMJ%V?-hXAlJ=XR7d?C+2<GoTa8%-COupAlW;@>Mb1h2W`P@%jwmh1O|r`Z+CoYYmqgj57|Va7>L3(aI1#hlVF*(Zm@|DfBS2Zv#~lhEV^u+B7pJG1XPaW3rgruxJ3?PxvFSZMhqm{v|h_P!@NmDLtRzlVu~NyQ~7HgbycT0XWU%8gvRg=wcr#G=(FAtWZeAV*)K5(=t8er6bh`JhGL>Em*;3zd$1chIyKW(n**X8@g5fITZRFOa&w8MEor@KgrK&+Xy<ChbANFR754{Kxqj&^jrU{`zE&o*(v>GfcC~5hl0p>^{I3s9aBbyZm!PTm1HQdpQ<5gkeLtI7`V@3OO1GLphMaybX7o=u2M+7lFP1h&+$tVJr)-#DhXPk;Bp%F7bf94;lV|vLDFNeD=R}BPf4nmAPnH_dYE&<FPF(yzrFg`^>6bX*caYA<z<nzc~n~*yO8KazK>_BOF&=wtb3?1p4u>PT&}DHwrX7_mOvTl_zkgwjg6gx3AkhajBv@c{+^UtU&&G1lupWsWyjH8iDr`}5xiP4Qs!OSMHzGYm^JE`9ij_>%&((O7nRpo+m>f<f%iXzj5*#PHSvbbDWrN9lP*r0Kl9Y{h5ABmBL76hwrU61!+@rOwLl6!ey|)O9*um=Xx;<(JiZ-4;sDnk&?(fRi~^iQCeJ(?Q`;4~z3+8c?)NqdUjEVGP&F7WX_2$+S*V#Gd06$cAPy$hn7E`5@rOFk%Am~-QZYr`=y{gjyfMZg^96J|m`zZ?!TYF<N)3wT^;V>_-|oWNMVc}^AjgN?pvV2xw<G+kXRMhR{dh8uN8CNJb05XpNz_w;hb~aA5S|Opk1vQDi1j31lDGb+Nni@5&%cw<^OclN4L5|ju(%O!e(gRU+ldqk*y~tA1$bau2h34mJQ!F(O;Kqqr}AOZ6hbFaMjs``o2v$0ZK@ue0yoPHZ>VVdQtnV!C>X>}RyERz(_5-!15-lCp-O=*8vw2{=%rA{Tr2Pp$?+~LPYGPm&K{7jiL*HXuQ6vw3dD$6Riegf=p9>k-nF&r0@1k&O~IKL!_XYs05Sl9h`x@IF(+>?{;bIo@jU_<Qdz89&Vglc_3#8(P!;CDN@>2Nm7<}TmG!Th;iHBp?NT)TC3y2}T(_G;ifkkS;;K*4kl-L}9r+I$B&DonE(i=YkaS!a02`cEE|({2m{{byHzoTXi5M~6oQ2l3GtB+`Ok>D<Juj3FlTPKloM^BYRGWy-?Tmsnk;2Hr{=WE!L1gKK=zbc+ohH<<>IQ1hm;`|S%PkPa&ijDypuU1oEGmRc^qgoKGd)o#rI7>IPc|$04rASo#W>=U_LL9<on==$@$yVhxS67|ct_)X>Gz&hN9hV^=q|1P4shQhU?(<9bfCo0Jq>w|7h4HM+60zq&*)o%Bkcn|S`r7lGFOL%1Q{JDms4T90cV)@ou@fS8zLJFsNRGRJ@ipBxFtR;Q^=0GEOEUd5BYPTIW9q1M>Q8Y1eD*go+!g0?PA+v%tIo0etqPJ5O_ft6#UY_i+^0?tigokth&#=oJG2_Amoq3cWDCkNeoaC`v?5m^*w71)odnEb-}3VrLqM-k4-`UXc;J>zIF`FuevF?r5VGslNp=Hf|RhK`RuudsUpc|oCA71;Osx1vztdAU6U>s>1%dGCID}p5!Uha1tl<LYvHH;IHCJ<XUOSld^JPgXZZYfDK)FCJYW{5CbC>ejC+*{T;KSI3T7Wy^TBW|OG$*=``bPQ+@ZtSJVuKY!~WO`5;uqqT4Lx+LGmsq_(Qs=mU?!2bUD0Mrhj<3t;4Up01tDpQhjh_D&Bu;v(zz~>5v@j;8mehmSmL}Z<+yB46b<>*A~@I+ASV9X|rpacva~op>5kvuWZnRKAL^mHo38L_@1_n_j`KWwoQ2i@j(JZ$72sv3~$>Uk4V0%UE72fbhFe2prMg?o|*$Sj#4~laUhWa8axDa;cQ@exCYI@l}0)q>O^c!25soJNTc%PbO6hOF^elFMvpw8eRCVmr-ocydQ2?-ccSit;G9SlYER0<#P9!%G+d4ZizJ)5_}iHg9nuHk)NKsKlyE-sJs%QcJp(FKAq;P07<<#a_4EXOaQ&tRlK4GdM0k)Sb|#Olqn7+>03@=ECfFAj9rdUa=lshO%M}g<8dnU%RMVW<P~XYe5Jklhe!2wa%xV0BMCe_gjMsayItQt7QqYz~IEkNW5IAPtl76F9;b{)LeNRS!8sYDKfnrKrCupHzsma;9po17{R5jA{d%S*eS5SG6^gGFR+&mK~%FqTm@CK1E&FDSN5le^6jnda|_s9YXCcuL75xScMk+OV}c1~Vdm`oqTO5O;DNDd9C%B20T984hbk&23^NqEt-O@0~G%Cli~{FDh4CIZ+x4p*(-?!+o4ihoK9`QS-YO5emSEX3-U&PS`;-!;bTuC~qs3EnY<SN8V!HP{vbrRWb1cO$cYCP^HGSl5YL1Qb!&;}JwLdPTYH74gD);YwX=e01*L1=|Eu-3nvcX6b```an9}2Qqk=sK{`Y7(NT$(1fk)I<;c|7a5z*!iG}_zlmGOC>GpqkNPXZEH7;3IakJJ+BIZ>9wPw*bzvrYAS#Lnl<cP3c68O&HIO=H&`ixaoq{w6m0JJWZW}*ZD~zRizx%G&Yiawxf!f{F82P|vEIauTQ>umN?C_sb(Q)qMd(6N9brmW8G&=UecKEfn8yxy9d_5G0TOOavdN4{q@Aa(iQ`wHcA^kS}wMP07LI~FP=4YLc`A1KC()Du+fM9ZJU8*4qa7qR_fi1Q}T#aHAKiVEDR4i&WTR#*j&NpMRcDHnyq7#n*Ufup{6kXu5(0JBSI9TdgEs$t-tQyN;tOJzBarz-A&@Vp!TMeY-e*0*F9#;2tYBkUS@pRs;$6YhK^HO2eKt><%k~OW*QW%qVUJl&mI5P@UN}unDRpS@P{yR;r`J9$G^Sww;L=5TEe`ca00_cf62K2tYQ(w`5+cSefKg=LgYNjPA@}{STjlKr(?ZhAhZDT(l73sn9mYjV>T?Q|}#aQKPP=Yvd0$Abh3zGtv?o^6q!msciQP3aXV#BAE6>md_NcWDv7daR*R#yTPI5voOFrXCVavQ%<qVWY&h&+)W2-ye*g8AM)SKD{XhL4?7RlL`~$+Yy96C>nAValK?j9uz6ViwdGEU1~gu)#1g4d*f)av66(iXC4%4mJ8b!g$Y_K%|}3GiSTOjL+PV=1xpen6HC`kH;_#*Ma=6AJQf5aaksbHe(_*S+YpehXqJ_b(xOHlNZon{Xy%|{2ITsCYrxYc%O7uJ>$akh&tSKZG3wGv<1aAN_03!+6W^Wp%N8IiKcCa>&x`MP~;3+F;d#*(KPbrVRpzP9pP{^#;rruUd%*bf?d})%dQi$85`jRWTD;oTyEjU2wIn7J)-WJs^EsC?m}j>HTzj46ElI`ShqB7i=!@7PXo~0t=caYhpIoRy&x?hMk~nRNLdniTk+{WGnX(h=K;C$bYCPyvQf^6e&zqb?L4@b#Ele?>ra>BkEwsR<79=ZK`=1Ih$p+%?y~N8AWqABDPrI3JTGKd$!i@IkTeP^I9kf^b?lAAl%Ofh?r>q#7I38q2lgQxm|aC75N0t|FLCM`wM{!6Xx3HHcZ=aUTML4tS>!}E<@Bh5a!;TR;OBgmdkXVr$WsNi6+_A4#Hd&@;~FNTao_vAgI1UcC&GZm&yh3g#szV5=kPPTy5kIP0sGjNldxnl07i^CMoV!&@<mgIc(Vh$d4dW?SjE=EZI-->VZZ%mJDFFzP3M_kU(m7+U)CzIdJlM3q(=TQmiEGlt}k6MGF_ta9S9P3PKJ5x<)!A>?Kx;daxbkIR(?F1m*qtkNGxCI9TTH-`^k_r`Awst=d{d@f<eIu@?{!&o6VDARbXV+<L!AwSSLdUKi?=*OA2>IS2~1U=vswGIyPkbV!lo*82a*Cfpnut{OT*4_{(Z>IC^Y6^yE9gt*<USI0husl8C$BP!zQ!Mx2&cqXMS-vE{ZBS>etCtkMF{h?J#cl(b<KDyl-8M|Wx}zRP0SSsXK&K;yKHl!Nq2=Tx+P3My8@0ms8{_!I2xNh3}pH*LE`jvhI>Axt=93@B(U?Kv42({5fU6S7#C{tzbFWGZ-*$(aL-_-&)M<yD+C<Q1s^00NpYtDfLb9Fb94>n|^XXi>zr@&%rE`e!n2xJN!0#$j%HAK9wjM-a>aCELsAMZubD18%!725s-Xlq8&lLJ<^c72zv$L5*rtfaPO%#|VL5jtxj7Dy!jo|0<eBbPKSM!WKtv{M1DRBv`8#(p<GH5e!#rNUEH^>Dq~0#@;BY0tpTePRTxB8;&_WjUV_Eu`T)+b;><5fP{!e+b*tqRM|5Nq^zAswIoM^=u0FR$>}yD$N@!Qq3v#Oqw3-Lm8C+s2LpgAe1eneG5Dp6s)Kdy>6xr{BZ2*>TNf_!-9}}F=S|ZSe|?IU7f#6gRKPn1ed&;uMcsA^cyDby-)l_H?Os$INx!D%9dGzuIN8`F({Z0XtGFbXXBbVix6~-;>vOv8Q^b4WfrEc+N|_z$HX8$zXCmexHhu5GPNM*@>?RP+w4i;oCRQ)vO%4E@Uk*m$6${|r9a*Q~^kJ1X9;>{);t;zKtXnq0I-!Hdm04>~-)V&jj%)ELP#_Z<Ol>9{JId=wk_98xY`S*;=#w-<JV}gG*acWhzZx5!0J9(q86c%srk#2Z{X&+TWT^9W>Yd)>|DcUel{+m!E34n8e7l(CF(46_d<#$<37YsL9X2Z)%=Z<@TUFZSAqY(&-zKS_+^%ksBGfU&TzFBNs5tyN2?4&vo8aY%P=abDtpKp&dIO`O{<((cPkV?Y^Q=8U>|+63jc*uV^iocA-YNGLh&8t5xazaP7DVC6g+CQ&wMlA@V+jRdlR}()s0$t&jL!48<vNT+kciW5K%+b>?gR_QxGKY>u$Ro6`W_+!+N;8OEm`)KP$~*UNaYEi?2spgvINRkgw7Eu<)kOPTIx^jBEUW_iBl5Ki<1@;F}(MnPh+NIpJ~W~*h}bQt5g@29lT%JP-eVY-F=09#2|2<@B~0znlp&tbN8&n&Wuw4U}m-*FKq__1EPf`%KXwgUJ7-mIyi?@Qav)1s@D7%d$7>3Iu`YOGxRwB*7?|UgzBpW;AB72d<(A{qOWVUs~}p(u_6Et)I08z77~D!6fyugVm{czROYkf6$uA^>hjilv?>mt&J}>NHn&I&#tjcIcU^oG{w!;^QeBQo%@hhegfWyX-wb1o{i93uG{g4XL1;sKl>jXZyvj@D3EXfwdOXI%;V7aqm~jq*O*qWqvhp7e5rJgy`ICTNr{}kd$Yo)!O0ZkaRB*Glm$9~%eOUfd7gAU$=8(Einp)+r!oh{va{=>Buz_=fz&P7kZwxS28Ya)!yD}N3-hMIK%5d1cCjo9R8s=Z?3FsR=lVG;++t1xx?z-kFX`;&NX{s70xidV5KZ})Ud{O~*3f3K&5l~@e_zV)TJt`dyiwJ&l^!B_Jbde^H=h#XYR8adixejk7n00kv0D+)a0(2Sojh-Jh8xtLYXNPYdQI!RBe;Xh|+tHh7OPR(^45|-gj7mV72w?c0qrU{4y@7N(4FRcj_4s^d^%BQZE%akrT81QHRaMfJX;+H2eDhFAk4CDa_T7x-TBO_T#vOQ>)SV5PR!4(b*KqVRr{i>Uk0E4n*poP`e*w_wk8a~~14DJ1!1;wfL>Ex-4|GPNTMBe_%=AsyL);0QjIu~YP~)ukk3|eMK+9t~fOTm8LsASqFoBBey=oNr@yFjjqdVuGEuUZ&8X!7Y#7)iLbd=`Ce~IB=aSlD#mdI+RAwrN3E5FYUi&oIV$9*~3wdoRlQF6zEYeEV-`(godPWsD7+Ao_aDHAe?2h?7qnVbcf0=(VU6qX&4<_4>|?4pGbt5&{+QIB3wb_ytQg0a^KC4oZsZ;T=cqYgx^#L;IQ79j#Mgh1$9z^#Wz%n^3S-8*ONo&*1s$&j2WX!8qM2Zf?zIzcb);e|z-aU~AhjA*lNy`S6_Or$<`ai=t-V0{O%Hn5_iV`tDzv!UDCa~5Xlpj6C~+beKTLP9ENi2}xL_W@E=!X&!6Q<>?mq>|AGd1Is}mKSxLr1yd`#86|LHQ1E%^v)ASMG>HskZtcWgv$n|<T_)a#ib03xS94c7lBR%wnO)3;}S1E;a$p};1Y_6*1`!LV@s=Q!g9_-BTH0g?t?GV+_@GHLI`@%YZ$s#`A0<+dwW>5L^o3E<QT5Zqkqxy-GV#IN;$0E3Lp%IAc?7g7tQ^E7MaCxoQZw%f41Z%RPd}4!L<c|*q@!3nzMe<8h^P#!g*i};YtAvy9SRyb)+<K^SThCD=+ver6EfK`8P<P=D-%PcI_kx5yWn{A5*;7@O_SjkZ|6qg0w7HbTN1gr7KGodqa{;-p#=H%0zgTQvaq?f5*lIMukP5QKGe@A=Xrfc!Z^Ic>K3~(^N1t?0+2qrJUqOwJ<YPK_ZM!$yRtNrciU9KerJuUsSf)C0q`+QO#_2+Y8vtIA@+vR|H%nb%!K{EhSNT2~2#&vO1h#;fDAX3@>F3v50)lz&vE{4GCK*wkSxZu>CvwVn;$OWTYRFGg((!9?{*AWCLTIzk@N&qu?nh;xAP=$giB1HMXh&l;|}z5Oh`GI@XJ$Exr|zEgRVP0Py{LVVwQ_#iDcd{y+)wwAsj+tr2;oUJACp2R4a?d;>cYwJaO+MM*S+%H)j%=Uv{BUl(b2kPeuWaApoJ(LcVyq>V+k(f6&N$HT`E>3FNtR=_;5{hL_OcWU9uCvPPzDPRq8;p97&Xd0M6w3%_`mw?d~TVRjBtXz`iU|zS+=P~`{LA3}kG;2h<KZFe!D)V8>uM;PQo!WWwOdxlFt71~=Ev2V)6%<4j4FL@yP>j+2RE;QgCEAh4kaj#+0j={T;57ir?(YhdfpH7GN39P`u^uo284C6q$3Ghj83@w?X62YWp3N-Rfr?y9IKO9(1`x1%v_1n4rHm##ArbBNIwPV_4NOWbfm;N+Sb*=+uN&<%0qfAVct8v}MvoBAw}b!m?U>-R{dK2=&{_0t>ua+{fMZkHVFq4c$}LXxIQfiAD&-ZaI4kO>`LGgqQ|TI!T4->v|0)nmx=1Vep;lSj27aSA_OJHs%)-v!KGCTUktPG$-)&Hd;9hU8oRo?4eK3xb!%ELp=48C%QViLE8|kW0oAi#b$_UUx@kg^Qw_-p>dTr={V8KS%)ylW|l;LvX#U*Q3V3?vk%EU?F@RJ@M*;@u|&S=bn;{Il{*kN5xL^R|R8&ZaUsA!_$qS0_Ln&FRmd4!h9n|Q-QZxop7CtCl!QA=aM>winZu`*9cRR}fj{BO!8lN#tx*<k-U2-I6t1xH}2`sb)iju<MvfIH=>^`6yublu?)@CBpOPEtU-%Zd`;tY`cZO)YJrr2LNNvQ;Mg`m}El;yg)fNV5VUqa<o(-|oRHPX`t%g}RD;0Uet~c!v>bu=$4Hex)0fXF}t__Ta>%+4j<B6OGe4i4==8n->|1VP_+c5*4R9{h2cwnUEIXAZoFMeGIod$qz4wp|ESAl#tZe1_|Uuy@v~XoG3=F@|YZG^(bc^LXxz^bWdD=hy_%k9KXRb)AF8ccL_I)GIY{TB9PxIa3eJULKbOIytSdfj0_&q-08JR9;fMZk3eW`qLRm1?uE-yRG{)6u(vbAA$pb3Q{SJR<yQuiH-?XTdK|IG;th=V8)sQ26Vn`j&>nMKAhN~GEP*AmVkag5gs@ri<<v;swec71HiM#NizGokBOdSr*G)X|)Iz~6ySP2ZP^8&H%E8dA7;6t=hvM$-;ABySD{Z4g<_X&P(nt#6n~ZZnt`XR2*^BiPvO<0b)iH+fD|rjexs~5AQ9wCrrkcn46XP6(kwL%2zuh&n3;Irzfv9uzcQA%AEy`{v)bd8s)XXp--*b;&6Ls$<F)-#5A_|a%roqawisVYz!8Enu_Xf6d7r`=oj*C1&P;=3VnTu5zzMdahQnbLCHLxuOgbfN#6X2vReM!JZ?QQ`77i>uGH%dx#R@kpYTT0{=pXvnaG!kWR{Z?lh+6w4@Qe|gzC!weJapr7>z`^J=D7XvC1S%-{?s)p|;=tmZ<;?=>Tnx8s*c~db&V3T@Y~~XaTOda6$?<T_?VHZ<GaqcsF>qDj^`Yl{V|jVgDhQciQIbd&3@H>GykFl=j&*P&`Mp5Xn>Zf>sng!lpqUrGx0R$t!3yi(8Q8NATiHAoGFGP0Y5j3D-euK|HhIJB%ZXCquUAC542-VUUJ<ztajY<S((`xxtsL$$+(4c%qKEw}XT=uUMh^?;EhGdbOl+vYvSBmOPS(xJ>!iJ?D0$JP6AFhpd*SIlm#SdSYD778`JyjKRn!!$5v2k0*ZV8jA+K(}6;->zV1hry2K6N!C_N$)o@{nW*c3d>EM**|5r)lWBB%^d?`N^WoY1J%l+$&#fZr1690ck7MsYOWb$!o<FJSRaoCk2XYlpgoQ;_d78}|X_xG@S-5O(5E!96&#(61OaH)Qh;c|H-hH%Oi7ZOfQgUd95&QOxwa(sP=-pi}o7?7bQxQRR~PNW+0Jb*GHO;TG@j>#gJcL$pz^fbDjauox;NkwFxD*t<3`x}UTO6Y#95%|D&-P{4f+s0*&Bmy0ln@`~opMgE3`ZZ5*_iogq9mXJIQ4E>Unwm<2YvHI{54u^PK(-U2uv+iPf^gVf|iLL@H*)A5Q)OwSs>LDvOi@vd<8M<Y^A6XE0tx7_C`=}xbvpKs!#}U)J(xI&uTQ!#JG4^g_3e$<gR3tVS7Khf8)kd*3aHHCcgHrW74nmW+2i}HY_ii`t0bgO}tl?ncYNF(0ARw&=oP${P<ik!6ea~-TILtqP;f!(n8Uxtk%y+g{VTa`p({$v{71DKD=^TL(JkH_5mWtqCF#@+<6yd~Lj7PLL_4ko7JP*2U49UF^?1{cXUrHtXaC9V}2etMDayzTfAUC3!nt!B11*C#!o@m8nO%B~t)}3!*CCm%Ej}#W#pF~YQJIsLUa%~e6r>E3y7?V3!agP)<3az0-p9E|7>R>}b+2|rTh{_2>$$vxS@|B8t*GCw{nrQbW;E_oO1H5ToQ6Q(N(=PfS63WtOGg3aY`#tWk4q0*2O4GvRJGao*<Q5z-MtE}qT|d*O6wV732U$?M^)#`$3NgZ#Y}5M(C8k85p$AsVSO6CFyTToTvtSXyEo%~t=;ewxs#2V*IN{HF5|O*vU<*94$UV_HrLXM}G!?q+xH%tkUhq-!a*{hi%#NG93u47oh-uQRL1!B!F<{v^H#4V`DX0o=aM!Q9jf*OViif(pO1+2DKw-s~0<+4awqXiVXsK68E}FwF;Pn4!0+$bP5><%-z3$d|Y>G2VdFt46UmECjikG;{QYHAGMEXr<)Wn`3)3N!XP)j=x$8kjjIK&fLD4Ul0EU6Oc&gw6S=B#RnTesEz-Ue<E9+x6<82H0<v{3J=Z=K=VgktL`b;d|!)Yy*>6%CgL<s2%Nh>sqIa<}@LOQBJr#~U5(utTVSiX}5q(Nb=%qvRBO2f+NysOq8c%rk6dNp?!k%vgBhjG$(6(0w6i6XaqL!O|32x2gf{D4(mIRz%gz)%M(v|A8$T*-DFHF4G3E2v?oASU)VB<sX!^izFY3``)t;Za5BuM8L6_coRCO`-EaK!D7{?#Y|oHxd7O9a!G?Yp{xdobuK-ZS#WAzP+gKCAT-tGUi+A%b%{yiMFvH-Tb!jZBAc(Eiom5_yprJhMm$7tuV1{AaL+K_LNg2F1F+x$Z98};?>mB8{1S;ntm4nLkx>@~U2THMnjYc>-1iTz3Ci;teYn7Cb80T@PG5i)J)%G~yOqq0*}1{H_5grjCE;2T69H-gi(2}F%{f5;l|_XoSssFR2zv{45I#dR5^$o>E>zYKF^iZ+1~iS={VF#yO+R?1o3SykgZ85qo7Fc+)Tib$0DM;TXuXk$m*QM=^qP^9^#s`fl?!XwEfsgN=<o?ZD->qut8vl_Chy;tv_3>DyQ^o47rsqqpBr+{n7Prx_o#rZBeYn9x^ET|5vvo0@`h9T8(8OA6as9yo45*<P*)^GlJt+d^joCk^PW*gx%LA0FdQ2AOHWzG5cgb1KpCj=2i%5S)zKhnl1|NLB<(2D_&GeQ(6^IkCQZ(tZ@8GI3P08+a2_QuOlyl>i$w1z#%5I7h_UV0N?|Q_VsymIJ_TO`5NQAM(m9GKxYjxTqSmgK-o|Jj?}-Yu5BmCiacAx`l}arW(HEq*16d;iV~VIh5a)$H%mIR6L}U0v{7eY8zN3E_h8gE-0I-&oy%u9+WI>x>a-k%L`8C;GyADfd-2ws*Jj*p{aT>v$l{>8{+L{Uic*d;jl8_O*5$Dk6Zdt?)sz@U9CO4m}EmnsFjDV9Bcxtcwb&j*{s)tJol_=g_x(#&3@>^9R=TaVz%T2hv&8rqdOX1RGH3k4+JQd7j#Wc2E*Yu9{{yCUor_0*$;5jQ_5hfWCCcU4KD15Cav_mz6Wt;>ONBbJ8J1r-5e#3VNQt_UfB6uNJO9fTsEV3M^=r4Q%?wn-uulolf%s33mJ6AxVyC^PxR?_X`a#k`BC29Ue9*|D-w?J@WAFP1~#(EOclWCPna8^SJi54@^PGQy@eC5hE=Wh}tN2aZ-*H3l!mE+Plj_Sx5l;g1$wuZrg_vE^b*hWNQ%ln3?fegnO3zLVwOvX#a=nGg^V`U}~=hJYQTQV%r2Tszpd7Fsp6sSA8(?u(iwhGt7Mj}8ll8Qc9n{xpEJy5NjyIZyjPAtnp-t{JwVR}s8ua6Z5Sb6$1Eb{E$B^{A|?1uKt9a?2Vj#6UY(%iw<O`5_Bu-o=uv>sywtyk^}(NA@IBRl-p(w13mB6hn4glvcB?YocWXD*>GsTkfM0TvgxKqc_l2|lMFrH7~K)@WOw&qkUwUsU|Q);PL@jr;8*cZ>&6fMM5#m1h(XU-D%`G@C`Yxp&;Azqywx)Q(PRqM@Xf%Si1m@{6Q?MMf@De9(m5%g~W`foBlTB2}zbiIcT62}CDKn@*PGjZEjKnCZ%w5<Ogekw-XrGVwG5B3}PKBl=rzaI6&x{@%D7>nrA*157#j>tOnJu^>)qhM0Gz+K$kOZfUUjL|y!pqUh;1px}qr)kmoFf!U9RI1%`lFzCH}Zz{3oCd`Bh=RWQ>KJ(oiJczYR7C>Whptkxb7@rf5*fYicGt8768zt0w#oJPRI)P4)epx7cc|176eyk_RJk2^-r-vv0PIF!qAZC;#ms|I2XYiB{9^|b%DYJbi!8ut#dcF+(C~7s(B}m37SL$EB2(YQShAKoqcjk04ee}Z|0Bg$P%TQ+w(s+%FTP!8yEWz4i6jC!~Fgd;n`DGGxp4+6j5%q@6UFESo3-hjW(@Kl-@$Z=mI8UIFvx(<ob?XCOmE=GmDN4Ixw(<FIg!Bk__=Cch-ZdaXjvu)RduHXt8l`Bf{qXUKP1Wrzb0)suhBJz<zBkLJ0DIKjZGnK-`xsL~c$Yqkbqz)KGy!o$-6DE+Pcv}Doq{in@SzUgsFroDXcpVAtBPgvht#<0hB9>bn96p_@9id+aMCUg19}n?QZ6zV_ZaV8*u&TyNHFY`l6vEOjGd^aA@R?EP@dXxLfnW@xdmHLr8{t~0B=y4!_4bsff$7+B!n^%rO)&nEhep9^Jf}_J3@M0Y1}v_+eWs=b3JkkXhj4BafhNw4w4QvDj4q){KBuxaUcES3x4a7P3poh!<*^vHNPo&Zte~LJ7h4rLcXl>0g{i5G$6D&uiS?mQYb@K_haRIT5U|Rooj1MobrU&>_&2j{TpyPYGIA?GLk`4!qq$X|6T)6Rmvxt^}zBrFkK%Co#@0$cdr}r$FE@8<BpfNAJULG(GWFV1Z9>`g8<T%H+8CoUFz)%5{d+x=L_G1$im@oDcjyh_ZpbZz>y8L;6P^ttb2bedjoC%k2Chhux()mu9JeL30<1kzPv4YE24?vit|{BOv{xBe5hz0P|DC^Sh>Rco=^Y%uy{ZS?8|e>a2@8!D>yF0`V<<e(ejvg<FmvBL@AI64I<?>g<(JdPk_;68TcR}eY5d35UOvy^)~>w;3~pZ)i=w`M%d4$scWt!0ZvPZ`X67r#)MSt+Er4aNn002jTZH5DFu)P?aLB7De_dUehntG>PTT<FqUL21Mk_oasq5F9tF5foZOT=q!Pjyy6=HwmC;KlpTyNM4=1%5<G4dti%)huPextAV5EVgBDJlVaUXcCt(8m>rgKqSF>EnY=Nj~UDO0GfI(MoqmIVbg++|%4sLtkoiy*KIB&1rVHgA_uFRIE2mVmt_cxTl(s)Y)1MBTYEIS4F8W$T0rc5xy!9_+@RsG7ARMn$4)3rfIDH4HA4DQpf;!~$GD$Rz!^Bn)RVaa`Q2TNWHE@iR+6&O!vWni!5cwY?RGaP(g*kPerQF?b%wwQA2Kj7?nWq1+!;6HUAPdoi@USVtwp*sYWk{PI@T_O08bDm@KVk7^7iNo)-v`@!s6riR8*>RW|0w}`>mUc@!@1JL&q&s>S%ZN4W)9wcLWO!2=7CgGrL2_l{Qm=D$NJOE%T>*{jWB)@ZirfOky_vW5zz<vBM9v=wOl(Qm+89_!`L>|^I8`jG)NM<3(wJ9yheD^<QGmUJv<CP2I3%Xs3cC$O!Y2le0I^ZvED72fw2N*F3U((fpgm9c;TsjA(p+V@&L?jKO7q?Q4jTlg3NpVBIBcvO%F1t(K3>$LEMc5|*=@Hiu0t`q^cQ)hUJgw1z=v;bJ-C1?1Zo23K6*hS#`i<eN5%L6&Gip2*PCDHSOzY7Q?RQBHfYn=H?QpoHt7xbNNlYpIs9$-09B{*|0tk4%2~K%B)d}gZJY&m3CB)U$lQ7W0O}=m-+d9<TAr|1A2vZ@S{wFrnR?if<AZEkd%I0??VV3n1i(dvML44C1dwO>i`Q#%i|NZJz0A&lMs^HqmYy2FXrlTTT&8W%N9C=-12hMgUkU<S@2yUZMrv{w7_WBmJ$0`RdbqiE17+6GKjvj-mRI7__vIFCO`Yatu37g;Jg;T4sPv57V-A23%=0_1BvJQZz1}^NiJd<gET8R@|?30;rWY|Di^k0P^mTYyy`sEt-62<+tFaiOF+Eu1V>i3$EppZT-(+X^~m|zA*3T|DHyl=c}SRKD2eYZBmw}oUa4@<SQTKtoO6Jc?NVp}Zvsc0I2bKSgRe|u$FLsqM6azXRMHi>?YKpC&d7#h99JE{}~G`_5Q0TVz&M8jq~0z^ny;4lTP$UULzH|B4vm?A~i`~C%E<lGA2bk|LBD_sa>XV6jzTPS{|^o4+@?eq%<fxQvUP9d<f5~V<GkbVZeS&iP0VQ9WTKd_!3I}>(t%N6ov$^%@zpkSn|<GcmwF-X1mk2?1i^i1RaSlL{_GG2=_do=N|Nd>xBp@P#MUBw-L8$bDU&?ZOR*m-iZ2C@VMn^>v3=V<){6aL{YUW?&9lmAkme)bIeG&@(|*dXT~%#Q;STW3AZX;Rsp<2BHGG4hHeex$7D94A_Ea-b2xcE{CA<RW8ZLO50}vrKY-Y<O?LMvN?;8KKN$AuqWkjF`Om;YHda(hiEDn@>bMF|+YP``<wQ4MsVjiMly6ocIf>ql!1uIE@+nH(1Xga|s5fO=@l|GmOI37F46wTtX*GyuF*I@O>!xmpfD)6og)VOm$776L{8iF3%bv4|}EN+!p#7rTTqa<3F(Web+Y8+6xVV%1l5mHC_aCGr@rkMyb54?T{!Kod~T{7=LxZx-cs9Nwp<zjr~iYT8)8uA2uh9Uxm8OWi`sa_w`H3LDF<t2|n>DJ|a>fLJ|pe_VfaEa8vZX2<k&=V2(c2)7G^nqHpW6M1Rl3Jujw?d<skGmcLCLImXsNjRELzY4I0S+RsuD-mkl;af$+<w-<HDx$~l~J|eJy09nOi7Uq;_HR8kH8#usV&Rn552kqU&IO718rYbHq8eBl(y$^L`5Ud;=x-Y^mN~(%7lQmcM=m;G60{*PurF=#(4lL%qUS+NU{kcDx2DYUn-kyAQ3p{Z*#{Q2><d?;n>Kd&RA?$$JIal|^B``Azlh<_pOsE0hnj6CCzZw5~i&g2y=zZJg0p>IIQK9C$+k}!rI?FB-pA13+vns>63|3V=S9wI^s}P*4hQ^8A06K&px#DYsy-D`$JeH@j9}?p|CWR#*#jz_r^w7&QT=^&yz1;eLier=eKq!j%G2J#zUyxd-YHtff>P4zyiR3Hk!FthKq#T?h&o1enH1CaD1%-8Q;JuMZ<(A*LBUXo<pzGtWGqGO_kNAXt4F#HCn<becrI-&jq<)ds9N(D<7}~Uu_luM#8Ezv2U^&YV)#HHpHHPp2oj@)f91@38j5Cu>n&5KCv-BG^E>VCM8-k&e^6+4u4gh?Ixj+SZZn~=EJM_%@k23;MdB)MP$F^rs5-lJ>FxROBvG0Q6S5dk2{;?r8tV@|1G}zt$l>4CFUf8}xh_E}F1){BkY1UI49#D#PB0?1IsKuOb@^r+~AfQ~dip%f};~?ZXH)b8>xVDFB?Dm)G04g!fnPqRxl-fS;eFwXlfyBLmX%^a9R}EtXR2JTD-qT-jS@8Z43qVSxcxZ0NMzLWDE>n>3%E0&hOQAVs)ht~gFt3}f!y3+#sd{(hmrOy<lmLlMCC!Zk@z6Sf)xvMg?4vCiG(CXtF4<fWI<C9(Sk@m<$&!8*YO!Q5`6?N4&AtkFV;lpGp=VCt#1?)YGtltnDnv+$#$*Zv6S<kpuut9N!}4p|_6DPN5ys<yWtsIblvm0Ktmhk|^h`;oZGNw9?iUX9wp+J|LI3_I1|*?D*09lwahHK9;?xIaXM#Gr2nSoQqrlg{htNRu08zwTRnoQC?dI<&4i?^nNe3rU;sD1{o*_lSrKhVfBV8X}FyNkCv%{0+NuLN@8hY1;@a_v=QTI4jB~Y#4pT+Rfe#lABvoM(<eg_!%sN$n&I!bQ_eT=!UF3bgx>c><Ftdgr;EFY#l&T>*tCIe|&w=te}+*nmi4ypd>k71;6!2%pt%jIs+mG8am^G-N@xG&Qt<aoSd`Vf3cDaVAvMMZ#8pl9j3AyXs<Qr9>zF({dRu?V8&dK#1a;4cytxL?<Bc;`Yz846totP=2cTvVyQgF;!|Cy{Y~#oR=Px!Fxqrd@@;f{Vc)qPBjoU>F)5W+;kuTaI(s+n-&j@v~!et~$1d?HCd22SDs__1kgHrv5yh1dB&P#}J1s@H&v{Xw<?A+Mz`i_~$s~gXgA~l;qFO9Tun(J)qF}GYP{`MOGZ>PFx^~eM6(^-Qn%PnK@+HW|u)p`W)!bvZmS|j`z~R?|x561G`3@;TcnR0$?aYB+*z2F!o36Jmdd)k~huZO`=b6g@ztocgQb9>~0QX2LW@ex59nl%&B@SNOo2E1+z=!^BW19dA_O84v}?>lR>Hw8sAYCqpFC3U&zPT^6gHu_qh7qQzC4~PPNd8z>t42kR!SA?(&bnp+#KqahZ9_vc($VkTk7(c_yyzk#w=R7Nu*Ve!4;}Ij-K&7b)<Ng-jH!P5mwpottxsNQ9tjxp~1iOf|V}e%Z!;iy_3k*`yA!K$5}ve(3Fxs=>A%HwGj8%>9$AhG_yZBa1A)&j*u<%3c$$gR=BcVymp(B1=r->X>K++rTGac-Ej(ot_3s{50C^_ki$PgBhTGG^*x;BQ`vu4D53m@KU14N;UA*0MA#T+ClsiNj`TM*sZ{E#|K2JrQ~wmZx9`nG7$Ev;DO;Y<`$483QETvX+CG*ej`HXDBF9w&hbhkjZifk5h1tE0tbo;Su#tGP%-G^+IWe1a46<6Ts&oGxpMy(K9jmbiO1WR#+B}t<Zh4DRqzUKFFTd_g&BY{&}A+`Xi{&b{uVQ?rLv=m$~AryH0=tJRk_fL`Al_(u`1j!TLti$A~Y9%!HyVU2bu~rN|05g%Ua88Tcz~EAFwW(CpE3hNFoZl1?GJ4?7ERVxMk9Mew$<X`p1Tt5CkHsBEV6<#c+y*MZhceZ*t5WD&b=FSbzjnoB?V|y(lOEvn0y_AZ|hL98JVIqs`d6pqve1E=Va;N-`xG>5ld2JF2Pzs#yV20!RW!0yp`z>?8Cb{U`DVS#?rWBVwYJh;IlzbIMyG9@?S?x`MJYZH$s>l_Q_6<@)6<lUnkKEvB)hEZl>gDG^4HYCW0yJgwq7_G%Wh-LZFy271U{PxMl;T*}p)Q9VN`6Oj~&8zhqFK(gp7>ZS$ZLaOGUObS}{`%V6+QV%NKk!C)0p^Po3SgywjNyOEjCeJ)mbxWktnbNBhVHFbcr+wz-*UD51byf}?f(yuNW=VWk;&d`JY)^9|gvjFJxSZL<3Q@Y&=G#x^;MmaAh9p;j6f}=XMvl^-eIl~H(#oc$KJ<+}TaF`D+^^(vpb;|G;2F|`;p2^XX4ut7s)pi|9BFyit@-c0YUJQfa>YnY!Xr2EFXiDGo5Y$r)2XK@nU>5Fp7Cfpt3@HyFl$PcRr^Mg8O^D+@|Ek*2vk!dSdTX2qWv(EG-~Bll_4^9xvZ^Y!Z*1b3TQCek8<g>&+_h&icWcDO#5KeXjG%lct(&CIbKDrx{Tz(lVDZ+U=a;aU^X)&?ZSr{K8VWY)4b_6hjkB`xL#2e{@5j{9pbb>H6%e(mV*+r*g-nhE8lz8uXYnv_u^(!#>-ocYc=ZRK?j2Z7_ft!FNRC1T1LKe`j-%?Cfdp(MZ8wC;Z3G~=|)nrS6&mG0uo@@oD3g)q^t}q(lUj7$Cw?J=#7@y8J|$%V|%B$s3cm<L(0&ReT<Iuevwd(CrbW%D-xf~syJEt;wGjdW%n+Tv31Fi>ZdUY%~I!@_C$v4!WEeq7Ou5DL^_koW1cKFNjP&9k`S|Gsyvo~vA?aDlIZnpJmTTIcI;^(OC9p#cuE5;WOryYg}BsK<}V^C-6RUHJe`|V@#3k<!ZOkf!Z$)`@5pS*HH9=Jd`%G~Y-i_i`dL^1B}nM?vWqOU5VJV#uZ*|gO8j6O=AHUbO*7+`O|<J&EEBEjp`9|-A*p>+e5+K;>_LZdy|d6FQKM2W$x_mtZ+{QZp&?JVOo;w@OHohD#rMgMFh(X~aAjs3MW>w_e~a_3D0RyoSwD`nAwH2LSN|&C^rb{jLn2ym_oCrx;WZ|aM(#+dX1+1sZjH6KY3_Ihl{0thx=_!BAA~9;GfUXrDbth8I+mmNrQ7z&94MU3jFX7AZA506j7Z#?Oln))U(&T^l7;BY<iwGs>7<H9;Zin(2)V78Qo)Y<zXe^YOcZWr_?8wn%?X(@q-9{`R3<K8ovQLOHp!m<jCr&n4wY(3q*><`kvAb@_fjd^oI!{)QvA$}5GM>z%Q#Ej6x+T|L^)kG%k_LF@!B4m=?x=88lmaysBaabD`a(y*P_s=oX@N-#1fe#r00Z(L9MFyby{$>GK}iAW@7x%?iRUHG=ItVO+z!~2{{rIm&%2wpwD+Q3IkoG@-X}oQMI)X&7-`;BSfr{KG-M`OV?0jMt-)IkTDIVqwI()$vKG^CfEI793lu&$R2H!xaaUA?6O3Xh_Rg%i!)6>6C;jW@7zHV9wJoh3gOD}2%NBDtth>Q94Spu=8PE;9O#uqGQTWxW>(KrKUGUH=SM{K*0?h!@{okat_)K}l5B|E&rnZ$M0%>#*X8w-R6S1VMDq7EqOnagFG?c!)WqnxFw~~eWtzNZ8XA*me5shl?AALp)2nDk#uOEqOgZc-)ytD7IFvX$S6R36m`G2wsLAB$rYxD#J#Nhi`BD_J7;#@yOk17LkX5B#zETmDNSc!8kx6OU9fPVonR_xq%aAoPA$2}fic2NaYP%t^jA9y9uE#LL7EQ_Cc~q)2Pe=1<NjUaQ<u#Yb_!+T>b<BfCquh^mrsIS{HiM?sOXpXYs9o1*j+n1lMk1<CJR?>1s58ZepN^jVb*d?!Y>yO2)@St3xUnn3nf0t~Hany^_f=P#&j|{H<D3`~28mwtZdgBFBShD#gtBg`LPJ%DQ`9*1E~kE*ro%cdS$Pht=^>4Bl!$lA>Z5^CUFQ?|pw>(onjum|<VADkGhsg)QSb&%?L(wiWHQP(G^|dQM~{Ur&%}&4=}Qlf<8qk?5;4Q=#UK*tWy(U@`O;-0E>fh5A*AVMJ%y`Gn^#1?>M8kT<y$g!GA?~2T9t(BiGt%85jKi$POWq5*ZRe~Cx26Jc_dR*@hJ&PMYeH-o6&>hkJGgZDVfS#Iu4O1t=V>q@Ry0=YTI7yJ4eU_rx*)1O~A5peKCIBGPiHijMR!E5lv?ianco4s)!^~)RimjnAAn?`b<%MHX`@5U87Z0Xl7Czg<c##KrU%7T3Ejs^33NJk;z!OObe+k$SjZ~MB8SH^C%mrfWm2E1YU?Rekn@g8C2;1S&(bsP=HWc1n#hbN4tsWki-hb#OwpwcsQ}uzWeaF57FQu6fP8n%He}U4;%>>5P$;?IN*Q+7YHucKr0bq0}~Fv2Bg6T2q*v{Oi(b)5CIJ=5b%Hy@F0Q%6aYcOgu?_27;LbrFHo3hI{xB8qL-C00J;JV93C_STc7{}5v>puIM9IvpS1SISpx?;pvHVkhAhJ2VgUv*VGM)APeKI?K9f%*EL?B_g@p?O0D%i6P-t*t1V26=_0fR`l@B6(;NYlW!Ux1dNRS}mr2q~SC}{A3azVn@4L~q~0PF#U4miL-!U!aApimMda9{ud91e#H1km6@g$hISXfYehq^*$HD&)li0{{#cQ-LB>geZ^;6wp}nun8_uu)v`M3uth`p#y~sP>_LDps)c53K=LVP|$(EKte1iu-*j-?FI_u!UaOX@_{Zeyu(=vbI8Ifm~g0ow}nAy2r4)n#GwHN3KEAZK$sB0g9#EWY%l@BD3Cyeg#_LKOxOSe6hMetkiawnIqYCcU||EBLRdcBhn`;#2RLZJ0u5+D0~zeF!vqBgF#riNkidh(1o296fWb1Sm=YP#00S&Y@IeL@z<>f1SU>?<84OjRFc=Da0+xUV6KdhG572Os4nj}^ePW@54l*!2z=FfnWvM$jkCF<LrTZDShA*oxSsNtgD9CJ#jLNSXXK!wil;;&?O|#1QouS{T`j1VwxvKeUjj!3R)7<ez&v>fj-!o0qo#-;UrYI9<hcw(&GLgllZ_qo_ng;b7F;)@&V_`iQN_vrxKbB`0bXryT>BAKt_ubSZMN1X&gpA@%psJa9)sGPsZGX9{R1wRG%-Cu9$QYBDi*Z&)S<;%3Xg5lkGbM3;b^i5K9KXmns{6yzgxhs>g@x<PTthb`Z)NIJBGTVK$uCuvlYAA!HDoMOw3eebHBzj^s}{sCA<Khpjhu)iwN2^`16_6UsrA%i{L+SGIB$JAMIl;|1lQTAyhb-u^C_u|<&hYk%D!LN!l;ML2$IUEq;3ssw}AqKQ~?YWhY2EaVWQ_rrBK}iMBxV&pO^^E17mPF3YOxCh+$9)XAF=40AK(BK;7&HFdT!`$h)Ozth^eHlL|*6^{WkRlI90wJD0u9VA=~VToNImo5~WvY|_D>n=ymd%ip?+zHsQf96#QR<&|4<LJ%j2Hytr)DwF{^g#evjkq=6GGGL=rMHnkZs1(MA5Dpc6$LpMq&Wwd%Nf!|-De+TSFl6GKD~NfK389!Ash^OqH7i|M*gd)+-dLb1qLJY{bEpNDcFA5RwHPMFe+9k{CGQV4D7zZBAvmi5hbLB;tr^^KD|_oW5-3vr9LmUWN<)~(5J2c_GfmI(ecRBhunl<_)zNX;WP*C_n#0s5mr0jVH+D!L%Gg0aeN}rCUX>-BE{C{G+%+JK3o{82dKg1IprXU_j->)%{O7qBbhU-Np(54&mKdbuPE7<vUH=|nSp;WE44`S?Ng+OSBEXcluVoQMAOe;v$9=S?q|B?ly>U}#Q1_m6d^N$(O9y-=Hv$IaPp|+;Z~_s4us7;$S89|_pAc>xwes5Jj(-EdV2y)G#*~23YObW(C+*~cf6Eqrzerk2*E1edi~i1ymHUrX!9rmVR>izR++5ZM|FmHQIhRVPis+a|*B$_hKxIRbV{$Su5#_5@x;fLiY#}m_`YoM0h3$(5*!=2Xjs1NK1UxV;ZV}=e7J`p40SYw>q+)PcQWMo`_#5v=bww?Y+W;g2CG!-7Ya%SuP7N;+%%fyW??$WGm#T-b!1}H*>=Td?Y!)U}Q?JdyABbub<d=D4lL@02Y`$Q=(3bk}UindojUL97quX1rKIk&oR%IPt5dD9No+O^>(39s_;&NlH0GIUb;8B`KLpp5!k&~Pmd)V4&_%<|LW3m-Z@Rku-Whx*Zy~ReqT1Wsl*@g&XHyY%PB(n`-B7O6NYJ|I+e+FOo+ivlgbmAE@aXyrBai4cgT9GG=*t!h4y>Pb`;N96c>K;lEp1tP*%0@%Xzu7Y1?Ii31Vl@Ru=?})|#>4o$tC2(ZQvg>-j<lB?)j^Y{6$!}6OJD6DJa3Z2$r2VLe2MqYsVM(?{CKJ|A~e{u#=(-Xw5-L^wFq~{)GZE2HYHD%3_dx!ETeu?eH3PJgC*V&ZEWn$aT$f&1W0|@Ev4{EC{#~wOi^!qZCCg|+}NC=FHbw>f>->ALGeP$n1sEBBbVoWGus}CU@a+_6}q0x%Q9Y&sGf3ELyf*}9`ZYi_zL5tP+Txj;X4HLE?p@Qh)xtOK9MdV_0+=yVJUDKVxX9EDT}nUL(6Tza;bl;9iIrDq|XrnJ(b{7<sqmISD)Kz?tc|Nf#CjJbuah49_=-&Vuh_sm!rcO(o-OZ@rD+-+Iuo}Hcb*Mf*>HmLse4^!ZdK^7G`WFWhowN`@jYW#Mrm3jJ5ggH|MHiQtYB^9ETb9S@Hx#bWPhP2S8ii1GI<A&GYkg@j$b-hLBdi5`XI-CN=wSc)@Y}oD-G9k_^!jkGolSSQ@3#vP&K1%`A#>#&L8H)Ty_Kt0<v?#vJrbQ|4um#Uvr0307X?-c<7?bc(F#$;j81sk-))LX=NrblOSHQoGOavtKuQ<{pt?^w9wQ#H0Z0F4$JG#qNMwz9^~^M9C=|1{_p9N1s7pqoC2wVvhy#p!9)H4X${sz<<9V3T!6cZI+njxCvD?iP10nL~!WEW^~o)0AXz0rw0ZxP`DkPN^O#Sxln=(hB?Vp-!dgwqZfBOgg#tYYnR_1z-V4^yPtRggSO97)mn4w2(oF1_njp#k%cdnw`i+8zg<m(S-UigbaAWw8K%_C2dq)Qf?o7q1fCD*CgWxuH^yxs9;i7z$#g+Km^fS^w>kQXJX^8!5-9v3Q=y;?{?K?!p?c3XRkHDabA252$4k!9AbLxj-MEJyluW(?Li|yaK7;~E9!Numx;3#;o-wKad>Pl0JnO>CbYhb<j0i0hc5_^A+8q)E4$n+HzUAT9e)Y<Dk=4|E;;qc=8*y*r?$Mf=)-ZvCDbHK#KEmF(0LSfTMf7!Z>N|I?bnu7SmA=UM0p#j@d`>K~)S~y-3gN{DJGkqbX(vPqn+-fQE!~v8|If(*Ib3@#4!~g~DzhRj_Hsa8FkZW8IzDzL?-CHA^sAS<3kCptL4d!b6NLJvTitM30UpYrfC0r{HW0j2wCx5vf7F&ZO&FAbZLTrdl=FfYISkGn_&Ly<p^Bo?+UitMOg)p=XEyn1^1cgXZOemE|Eu_TOiw7=ai>-(=q`bMS*_9Ng~iKa@UPO;#Sm>Bzz<Syh+22;yXftT?_5V+LU2zx$+hzMSLcerfqpTk2C|qzjP;=q^w5<gql?Xs1ZOq_>RKxbcpqFiDIUZcJ(wPhSyC>;Xddct(+a(L(kx`k8qOx$uEqF0-l)n*aDqaQ9g(osFg1PuHQN<QMIi`EL4raJ?d`Fs=#ut<-Z<<07Blm2!b?n@%p52?aSl>dOz^9ED~I$U1mn!5^~1J}H-tglxLf@7=(>5r#Uqi{Km`KxaOhIHjS(%=cW6y^rF0tqSwE$hp$O?7Inb;l=ne~5E8MiJTj>#d9(!L61jY?b#PKH+f|KvUY&YB--vHb09#W;b`}v9QTp@})!`8fqV9sTq|2iR*N+Gc^qs1^A7}tRay+QBzg24>6+JReC%H<mL=JfR%;t;Fa5Xd6VQrcFA&I(0~hs3YNti3f|J+jcxToxbLln=*#D+WuZ(f;?oKIBg>=Xodb(1N&MY0Bn}_gwPRdrUDAJhRaFzYY2`v6QPOV(Xuqc=fm35YF?{N#O(qfRE)R5SKfn5{wzu9b<egbs*XK_wELeIaACx9{R6{kCUjxg8I-v{ueC+G3Q>0elu-oL=e_3sGM-R*MdyubpDIQRdl*>B=qE6v~4l4xyVn|nrtQQYjc55oUl+s21*6QD%iHxn^E%tRmLs3XOtAC^+%k$Us5dUDg`PMTA`4rnt6|t{aVHU;omC}!<I1zuRr4>H{l9+89|=x{LS4!`<L)PbXBT0I)DUZfqb(OOUnD2jhhM;U78&@tT&;Z*v2v{Ik9tgYSzLE5WsxU&3j?6o}=Z@S=r<rD%2%}^sAJrW1yKvm$ZSBT~pvv#B1i>P)+^0LpYF3hvQ+Lm)rBQ)6bpD-qhu=YGzb)WyD;m$3|gJH~Dl%AAMZS-f6W06(Tv}nH^#0valAVi;cC^PTkM7VnjS-H@-(OuyoQn+`{b!L?DA02P}389w2ZBl)NWVl}++Q#Yn{p@!486)skj~^V3Xd^<b8*m+^rH<29v93i_DUJGm6rAs++(3Xq%zwN^QV-y;OOf5b*z8!*tgRap3Eaw^_}KgHX8Rb7$%YLn61_jXa~L^r|+ACYPoZ(7*MwdsNHBLA5uilmP*CcDN(8xmDdR>5j<Z_A15FcC#P>>cB<7Ajj4#)Nt;wPA&xVv`h7M<P2VMXa)N7t|j>r=LAA(U*2O@c{=9Z@P)R2GlobwZla8q;r)tD(o<%SnFZp!ZwZibMCCM55{GbO9<K6Ff$c4P}0`6OYZ0P1&nOSa}t;Y)cYDX{un4O+%Jx!N<^->{SM#|d3>LGNZO5kvAbn04-;Yva*RKwB6iHRj_%pehA=KYlq-2EaZpYIk!t(zCW<A4Q$UJ97ltKqEE&V|-cfNJ$qbd|xv_mLkY+Y5ebM*{8+KneKb>^2Otk<ta4*vgAN76~Zeo0abmgPrNE~oHYbS7BCQv$a{o9t=%0Mb@kWFhqMF==bt_TI63(42>ptuNB`nzG1G*25NzX~S){=7Cr(6DK{z8!GNZM2cnBIG7LW!FQqrZ0n7w5iQW8MuvLG(^aKLmTFu>sZ<`i|r&3AZ$H`<t)^9SL1xJe_`(yi%zD+iLfT~)PYmVU|-6<U?Yf?KB@w`2_P0F(PXf=$@YS5w4rbTM1nStOf)PX+0R(eL`hq%0d1T)3rXC4Qz9n3pfb2;27oleC@SM>^TL9y_U-Y$;o5*aG%QmgqhyQeN;-5z%ZJ~8yh1P@Bfr-UoCwAf#Do8|9T><AX%k6g!%COI2mp5Qu4>M`6OY?*R%`TfZ|{P~%fjLjrVL9uToFWKrb^4K%mn$=(TemR5DuhZ)ucH_=oqzWnW2#1Hk2V3?q#Hl@L&r2<^nFT$_N|8Q(uQy-z$z){$!?Wem1}L*}Vw}lAqesbi8b=+&@L}@||!g!Y#p8oXUGP^YOd7B8PASBS50EGZ3=#t0Mir2)8Z$l5^mxSSADR%_2<xn2u-TAaf+5!1mj<wXUo-D!aK)rd=8J6QS3qRTS}m9H_KFZ{{Uj2^NR7j6QwzF=b_4&cd?sspKr=A*U=o5iV_(8x16Dra*SYOjMUQdpL+{A$OqoKKs!<b%=nw6HGdxW@DfFR!IZF(ZZXt4zZiO=A`orMr_x^fRM{sC}^tw=2!nUcXH9|<A39}4v~O*dtZc47RjoaWe$Vt7QPfE5VwcP!#l_zHFz-xfiU_OZThNel+>~aP`5T@nOMcy37scaFf!+xY(VM4;Z}E0+eB(K?R2La@lWB2AQ5rSHDOgU^)6L}rE#`UI&bapLo6!>r#EKpj{~|BoJo<N$BRO4m;i;I_gxO-DCM7g@LLNGQ94UElKum4)wZN#p>;kR)TU_PX0op1H!JI_GkZWfcvcY`_!eOprR?sh4Q-^T!nB?Ra%79W+7L$0qvgUNC@rshQNSMquXHEM_VpaIaNzabLndgyNuXPshxWimBww^f^d({&Ni{gxqP*Z7H&#bixSJAypfp2gbYM6!R$o@T1YBu9O$!v=_Q?Z@ngGF=>R;pVn6pmcr3q&pV`CNM@~NXn>}}q}JY!;fVB@5WsL+hhPI*%U1pU0-n5{}zvor_Wh5t7D_{71VTPp{7MBQCt=VF?xfR$@*@njFMNDJU6`%#Ua+~SYHnl9pGHG0vPPLP=%4dI5gph`U2qsm*i(v$n6)V}bwE?K~+YQ!ci*D$O{hz0ugS!&Y1Mu-fG0I?*n_ijBAB^-nNn!abcfe#{*zbBV?6wKdgb2G$4ynv=Rz0z$%q)ioBZH$XBrpQ4%pPcYAFSX>8cd#MZ4mKrw(~F%Ou3_5vKG7I}S}}aiW!HRFR5!RXQqiZDtuT`#ms9_{9Y;}Cki4n0@Ze{HHzeXc>`pac1t~8oeRFMTROC(!H3;_(Ot8=0Cuc+tc7INX;QK(Hq|fmAr!~0_BN)XH%CM53DhLf%;VdS>3$H4L#(HCM+p#{BRu*KTsgbIob$4|46xkA9utP}f;LtTI@txfNU$THob<}iHq&D^EL?1QhYTpoOUPy-6>}7snJ8@`-q4VP)f%wM8ptJ+K>N;2{44bY9C3WS_Bv+$1zJ7sfR)wr(2l!I7``JzlU>tDfX<}A~&ecO*|7fY8U85UnJcj=Zf_jXCgnpL;Xl77~o5G5CQd=JRQJU<N>=f){lL77!fS)~o3)HY(06tW(#q$Ijg}8MSimm+i&6*Un6HI+!2%TF>azlJ){el#ybJaxf**D}%bEEgcMaqZ=w%*J~ViDBZ{o@%r-?2F}-Fxc#MVul%I8s`G6TGaP&;NVimjZaIB>2C<eDVk|!1(Rq(HF@FgXoLOM39%=4EByO#Q<joW>P)|(BAZ3H21T6XzZEMSwB;#FQU9g4%@+NZjcm8Ys!@*jeVp7#G**u6dnNa@!m|LtQ(-xPx)Ta!k1jR8eCCjYAMq~Iuu#Y^;;M>j#WveCnei|>G{hg$zI3^OOI(u(%`L-P)T`$#68`fG#_Tt8}-eGcomquFKEk~+lkab#u|crU*H|Wq}H39f_-4rL@yU5DDSCL@nE!V)L&&6XoW@M`1xf1UR7lbsj_&B425$nif}0rK$PZz2E$0hE>#ruR<#x6Dur|tz3eit$X;NzY|gBB|EX;qo+DIZFy?So(M^o@q{YOO28<4hfr!dq0W9R?G$DMkdKwkd51UIdJj`NW1Vg3Q;p7Vs|9YG%2(ndUvP920RMS5PfcC@jRcn9IVpKi<>EXzUgS1GPH*+<)tpX^%(9>C}jIMA*4JnLW)v@Ofd~mnY<-4&CkTfJscXvLwhTwe6m3k3!>V{;c?>wEn^H}wx5r-u1xCX?VDnZS@@a>B%kfTBD<J%et8Z(cbAT59ZY3j;ue;}SuZa}^2WmWti%et*{tS~5c439v)RbSB+iJB=$<xQF-%ZP!o3MyM|Yx_*m1iAGF|9n*jjKaw8@dBSB5J3~$Ihxb7pjDvm$5Q(hlte(H1`7+u#)tLCikAHWin1iQ#gomYd5ez7(kH5xT2ZTR5~sMR`lFa0V!o48;G>)-sa}u7SUKo^$vcjDZeNXJj*<==9!Aq&`JsH%_>akeqLDpoQHr<9BKa^3{rkV#s{|E{9&glLm;sGWUbtsxtNUD1yLdrH({-<Wy@o(V>B$8JMmw&(t-dNrcFG?vPc+D~>Kh0Q@ywg(#rhGX=>b(WO(ACnBDxnB3eAEbG9FIHQhI8ko2HjYaY$Odz7z+Q&Ru0Z5rGSlUz-&#%ne1ibAug<O)o~4E*>rKx}XJ`tp&gJwKC>iaz=MykF+jVvVJ7T!h%UwQ)Fb75Vm84(fi{JSlHto=t<lt#_`Mbw}E{w#q^UJ`XS@lTLU&E`5qdyyn2PK!5fmMk`WMJ;ZmiXqP{5UAp$hfU{znT9winXi!M$GK(WZAg;i-9t_!V<cE_paAg=&Zg>gGD;)09GMj+8g&^e;ivd2qHm0OO|AT4ejv0Y;#+72_d`cYKc?i=hl{6jRe@9I|x8#bbKl6Y=<$StWyDnd}Wn%xe$JJ0nLYG2F6t!*HQg;o{{(FMs=2Xh_L$N(NIQ<peKMgO`-Y^S_7Lk#3s-q6_0UOZNlYdZQOrK?wwFWNAvzH|`C|6oXXN!`=8x1&z0Y(&>!0Lb}$6TA;pOhz(|6Cdbr=|HVYadFiG6(+#MC=eZC_BA<u@gLEq4En$#U>#*qGf(mHiTqN5xM`y)eQE^lZ22!9Ktgm&RBnMrm)1~W;a4E$IC@6bQba;<SWYSmxXHL9U}!8Qaz?JKbWCl?hXPd|K)(AH>Ot<G$1wQVsf8@6;2UP|*a{?!vbHn^jCYW$@NI^uAiZ#dGPmFhyXP)GGDaYTyIkbEep9)oJM<{?M0xCuXfq!;ev_I-z;A@3W;ZSjxRb+VZkKk&bVxNk01%pOBi6|6{s6G{6ePkF9de)jSv(W9qP=uj?UYuijd~JJ--K*MboB9lO2=xfM;Udl1Bw)<vBgA^ZX-VRoc=3uV3W<KuSI(8^8s{@20%mR{u1dMt^rjdQ7RB%S^@#>VB5LJ?@_ZRfpwnBm}*a6*gu_G<akpr4~~Ek%87|U+#tMmQk4@e?EPB;=Df^$b5G&URpwAJ^phs1(#sKD+(^O9X37J+nqz&B!!#19&m00qpHv!(MP*2xf&<DQ&?jS@;#lv7KDgKVnMz1cuGVMag26TxfHha{>`=wpSguho-O{B$w8i(apg{`K%DuM*!8Iu<S~l~Sya=-`tZil)eO*{j7LXY3vm;D`bhpqOJ*uLKBc-kh;%GuOnD%P%KqJ#?N7uP$qNrdaH#Daw8=!#hfNtVEoy+jQtoOYW2<fBZDQOo>j1&HpH(9|<gnH+=2+a}68B_ZdOxJM9z;R+N_``>CAa*iJzrz-z9897d`F_?n+Bu1H?l2Ic_mmwDQ}2f$e|3wgTQK!M@ZP%0yOXN;i8Yq&jV7~rF#Jnut;9n85kW2tQL1Ty71<Y&mlErEmQcbYWI!I16!OA5{-k$m!r5J{-4YXnmBqhHMf-t_i}n+|wAcJ-Sl8b>#yV&^$X#416eF6>^I<&g4e&7wX;hVIlMHI1YWY=<f)*Dp&BbAzip>HnCcC;mjA8B1TrnYzKAW$UVDFW8K?fm-duBljBiBrJ4ie<<k#4ZIJ5|G0s67S05QYZD!GtdC`4pLjvGh1BoTfkg+Xi58K(I87Mt-njl~-EVjeTW?<%t{FYjN%WOUCMrtj)sq2ilI2{<j|6YC|g^HG?4cfGP^YkOG28-*izygcM(|QiP&NY_qyJ=mw)0gck^~2NV8bD1iH?Yt#aJuwN_+ZLj@l=;p%;z`$8t0Mar7HGqZ@R7`Ej-~h4T^wMTpHY;BsESuHuBCAp-!35~|Ym2i$3EgeSJEyMvdcJWP61HkQxH=G^1zwWr+e<}0we!cpb#wP=m<KUXgHN<qMdIz-ztY4&=~KCx<g=6-DH48Yk$F}z2v)u>*&Z2<iTWL_$Q1gvJo@7XE1Op>iFu4!04#gcp?4!Gl4=-^=7mx{gw=&3A(dfjdfzTdwT`BS=9iZ`?6)(lt~`rPg+hs}^1`opf^KBRtc+d!zxA;<2sRA#i`Bf<oVsY>7S%0?Va(MCR&~jdU_1Ggm<+O{@TLO1i0w&bt;&D*+sz~k(jgf7LswUyc|&*t<Ra3aSYoWbviWl=6`dbw52nQ&8*He6GJ)d+OQS}uyb*{H7iLDdz>n}(=|*5sX9YPJ`F-w&cXDPyDwnMm`5?{G2W)A=5H@}<g`vR_<k>`5RvzE6S#s%s8;oD8mt?-&7rJ-L@DfkNxb~Iq>g7WP=@G6&n(6tg88!Kw4w24E(z>FD|1XbdxZJH%ri+-c)U@`cRImS4AsR;1qS5O{C?%xhRF|Bll`=?r#am#tE0Aw!+5De{4>}lYXmkFRBe*WFGZe<=<g)7*&2V~$O8AQ#|GyvG5(=@D4rNWX-xX!DWIO0B`h8YDB+d1Is(s70>FOYl5?yPhg4BCc#lfRp8cRK+LW7rNGR<gUoIE=i5yNTGp}@&<qtR8cs0{0RF1SDxroq6oui8e{kQ_}!z^zPuwHXBYz!_LCYq^8NYmerMBexm&z@eK+X=k|gdA`GW0GJRwm5yVDH8TCKn(R*p0|=%;BZA9;V&2=H2`1#4{;WKIU3;_|I99`cZ&F2p0|YrcjRUs;^+IIF#oPiVki?8=pjtvU*R_&W#DK>JEG&f39j#>D83l)hRf0552#r(=byewmoDNXjk?8-n3eUzkuCtn7EM39czEiqz?HYVaL$rg1q=HAICKKLY;>%}TvTXG0V4Rs;D~cBr+9IYps8NWor++*0D9P(Vx+#~qW42-gq!Gz&6d_#HuqB$F<QCFMj#iO*qPyy9pQM2w^os9}UoG#4m5CT2k8vRqEp(nl{X>ECIzP9NsD4-I6G2t|?Kln)?Uy0}g6w+s*s2lL6@+pK`F4J`0qw~RbFvj4pfRdzNUiYD`Mi;#9%$Z`Y9_+qQne=98(8U)$aPS3LIx*L;|<JI5O3P!(Mc@o^|c0J8Z^RwX@gSa$o{q1-UHy~ci*Y!^t;2~OtUSkFFKPvo}KKtyh8<jz!9P(%28Ti+VRPd9vP&o>Hx{n$=6C9sI4pjVd&y_096voKC&RC3hv+okSI9*7Vs1uovP!7A6#&NR#t*7h@K8_L+Nl)8+`Y8AOgkQkGiPkpXPjcstX!_eGN_zmGzAEW~{lZ(;*{k0F6=|8l_~)-CX~D-hH+7aHA=BTSdN;PI{<D^~K<jofwiYnx`g%SU97ljSE(^gSZFb*cr>v&Q+SfE}i}82)&~yq-U+^y7UB%>WRaWU>^`Jk<kNieRP$t53FaPn9I-)XTbRY_V9m|396~~KjSul0cd#uq4oPxYyOg*TbEn~e=}!k-K1l%&d^ljQEd=P@-Gu_u(gnX5Mp0x3462>c+4HoZdgLC44fzsO-OfTKK7!5ak#JP8u`DqX-97@q=2;J*r0juE&=+|zRxUqX(JiF1U%vI5K8`G#SD=_+O4n=GOEb&ze8U82IFT-OY$^$B4ZBU&{OFkjx;AiJQALjo-9J>?>0tY<N#h{a7Js>z*c#Z5x`czDAMrY<064v0u_~1XDpB%R_>=fhW1}Zo(aYQj!HDil<*iYI?Ja`BnEv^_fgeP{f{YGM2XataDYXvin8Zs-1-EqZU#W!_DdRKQI6#HqBU+E4}vsRC(ITSQ!@@9A$FAZ)TJU-{C=&-po<f5#1TCC=$nWI#|%sNX$Ktp9t8pzL9uw?0u^C@=Fv*E!(eJ0W}={2Uc<6K_Cer7Lmq#!w@s&WOzZKFH1aXKPcu*0X{1wSqO?dadrFZI=+9T5i2)IW0cx}qAcR^`JJ7yMs7QuOh#;eM?9G@0ugO=A{4tTV+YM1!lCHe}HT+JlFdXRU4=74i_%!P|{!v}JZ>P$~0Bat|t^C3EeJgFv-iB_vIO_OdLfkCeIuHb60F#Qsrvm)=)n_3rqoGrremZ{gpZlvvY3HyLZKD;80~p$1|7%-}EsFBR{sH1XL4-j5c_q(v4gVbQN5*>rZzdB+k3Dd&k!@zj;wQ&?o6x|c0gFkPSs?GS9HBrR_jEi1^m|KjK18T~ygb+Agt+i@8|m-@>pd8NO8*9Erj%gHC6%~9{gP2UIJ5x(DIlUK>P(B*9WY>9qvhY%%pdJD0Mr{lv#_Ly%LU|MO4lE<qg0X#y*Z5pxh401p0LhJUZnC3-wuk9S#~h}aWy0cjCw2C@NNYbEPMu!(ocggaH`FygN~%YflI~DA6pjba8{-Hh!<#NXTBnPV?2w^m)_2t--b2+?vVfnyMCbc*o3`?q%X!gaB?xWbng(blaKPCwVAN~u4Gs&5B$ZZ$IkuniiCt?0f58FwM_Fo%Oouz4`~w*IiG(GO9-#2DC|LysL10-!r8*#X_6_h{;p)wD-Qa~BB-V>NJ2lJt6PiJ8wNmrXNlKkX4I9x{h(twh}Lw|qdhjE=Gsomp8N-L`uF*f4JD*ZQ}(+V3q_U#a!#TBl1ArST1#9AjU&7kztHKbeTaZUbnuyM7G9KD3KvSRfEmH4l@Bgj)D8Rm>+GO#P&(Z);oJ%rm(QAq(7ngn+FxBqWENS)LRtJxe$V?%;AXCG5{C<W2<T<6xVy0-icMN<p<XJsXtv1aH{ZK~&yUv=j4(!--4bZ_&#Hf!l)4J4DcijFz%b|oV1nZ{xmC?b0xDQH+bvuJ^SyrGk*@&ma98<Z|F(-0in=2sW6}u(X_?2Y_%)2TjX5ks2NGZWjh3=7`CGnG{cAE>-g@+)8%QOLD9)LPNKUPuc`dQGH$pS;`KQ~gF!Tr=T>GDC>#J^jff*}XMIYcU=TTjM5a4&(tXmf$-*<_h4LHz&xug=sw2KyQGMN+&;CmX}8^WO>L4~g%`CkQflqXU~x&Oew024S!s$}%9S|l?xfNkql&hM0mmNVsOy%YN299kCd?15~xh69-T?=;6_p|w)9yoznhkz?6*><jobOaPM70A_pwyktwbBBjLEDdfpy-^tP*F*pd__Q|9Kl8Cu`C@bWwJ2AcBeCBnOO*k|$TBGHAL{Dz#!Y(0crpB~b3ZKHit{F!&I}WmD6lKI6H!3GZyLtW7yJZjTb#C|yQu>#5Omdh4kKUE0f563i-_+llb<zwrz1ifrm)coOQWHs1<nkIBL3$QF1$=z+-~BYj$b}kYmP;Pv=!%c0Kp(heYW|q$D+Ox*XUje#h;X~O9w;&?vz1h_+H;*iRL92~&Uy<HWxb2wo-i{kpw>hkn89J%SX_>TD(4tq{w+lzp4blaIBd!@t4iIOBM8;ANKTnB#A0K`14Yo%X#e^CuL+JbKbrTu4LP~zw{C@2Yjn7Z?$c@b7a1k(afnYMd*Ze8>#cnkmB-#K?KCCW9mBy9@(2<r+Ksl;dH}p?UTv<y$MD%t<+LJj`Vx#y5vy#0YCjBuC)OW8q}2#`&=e%DG$H{>VvI;=wz-xnBpSgP6_&-e7FHw}<y_hQe4f;^(^%_G#JDsSFPG(5E!y0Q+GxK=UCHw|&VkXrE6O#Y@DI}CG54iD<ppUxDgGt*;c^saJ1uo8KaWa5d#zA|aKnE<{Y0#qt~q*;LH>0G{)d9tj5x6$A;;2RF&f-MsC@1JgHsqT%%qHAM3B{9n4Bti_od%=QMO{I=W#HL0?#hoqPI4grp4AadV}9V0=$kLnAnl{TMicQzm~xI9a_6igI}Wfc#A8tJxdCx3Yb{M_9K*DS}+)GSCJ3Xs@TRAa9K=>`9c_wTflYK7fdp{JAQkOJ^u$KoL_dFG6fOeFbf7?9AB!1ZLoqbvRy;|&czJIu|Q%>XjAOhp)vIWiDw$ppnNrXj(NlwNZn@Q9i>t`zIp#S*5j$EL$_ghEYSA9j^CRPZp~awY#WI)Y5mV-BlpSBZWgdk5;;}KE7yqv820Rf^_LKBQ89B4!(@2Y(;aJb6^Gw{$!5WpaBMR&DTchBF@l3G(+Esq7R{D9Y89X$F}jXx5LlcQlSvU|`B8_o@`+%l10E-fDZRAJk?S<!Iyh}g`Kh$I5=uACL{Nlpm}U+d+&qBDQ`ppy^pm#G$36+rt7@qH+f1CMbid3Xr>ue(0HzB<$&5Zr%72>~^N=eRcdxjjY3r5-R^RLZgHI-b^>UKKTI%Zxlo?cu$ChH!Q4$%6j?i_tqt;S2{%y={YCi~~djkKJ@DY8JgMq~yb6UC2clb6UsBTu@PvU5WiW~wpY{+%`zEJ{JHvPDnU<~SN=q?MG`(JIv6W8Va(mMfGV5AiJlvJ|t5bq>|cl4^}BHV6}Tp#ZI0xJE-1bWQL>H>CfRImrI^8@eG&aybVatsZ1P{FK%EsMSGccrbb!-2m2K_WH#UB~hp5if0-0sYGC3#B^NEf|VDdigd%IM`MgI=iZbE3hENRre;y=4D?4MfikXA4Rju-m#PO1ktwrlGQs4=E~Km_1oNp+d&wTarI2XLQY#NY~0dVytP|y!g;?@;0gbz`X+HpMY2rpTKvS}$~l93jDkXPh4&9tX@RAZK%Emf8r=)AA{~m(n``mr#fzDOh~ETLk3!0GL?$9eWdXso!+nTBT_=R6>CsutTO`Pmb6X^ohuyBY2*{1pAOUd-F@+k+m)KkaS|pM?D^^YRTD=&fXi7&KOyPeQt*Tw3KnHeIANI9f%)VkzfoOZA3J#?2-Y5j5$E<Pp@s|9)x^1)%R^N#abo_RLUsKygf!rICM4wB<K<U6Txv_SC6khhPtmFz=Eq4PXY`4)fP#cY`vXY=w)F2Ncw6DfKLJCx3A&}`pBEF^50Ji-PDx2_|ZUS2VxCEf|4)-0gVsEx9zQ*TE41zNu^8>Urb|vKe0grh&QPY-_rVUs%80eE_N4ddLb*Xo!M^#y0wHM_+0+{_MXarAs08;*$@m+K}TJ%#SP(FJ`i}G+yIi8)?sp}UCBRJuz8d^jByE#7l#17e!bD*_~VK&SsQxUY8$SX_Y4r;Y#+AkN9I?%9YLXho_-BJ6)t=bF$#>6VK_MBIr-^LBh3Zs&jziiI=r#;-09ye9Io$G-jsMptE&~77s7E6d#iCdQau?)A?!>UEQF&_+IhaA@y8#rEXx2jsZQ!+zCcW{S!4c8G>-Dc?=6Vq=z_tq-nA~jTRY}6utS%P7;fw)5JjhO<j(9)yTM57IWFn_OB9Ay1~Z#xnm!Y`moTJb*Hm5t$QU;rzi^C7c7A9FZ`+D4E!Wo5mYxFW+lb!WQdGEdNuWk=kf9hh*OuVSh$tSWU}UPpNTgJc-nQIx`V&pf}J0HEDDWq<!AD(CJb?2v3i)}`5HsV!T&RUjOfS($Ow-4R$hewC;!Q)3m==O!IALn(X=guDX!&5$HG@QlW7RE?Zji^J1+I;f`Dctq5YBcR`KPzjR}@Mds@+hLAI+65tz-Mv%t<z}Ny!Jxo15M|&Y76M`dH39_GYQWPt3Nm3Uj1xMg8##P)E${CXLMUV8h%$vSYL5R*WzQ$ybNHg1@*kw`l*W%fM$|v*7fqK>KZ^53`DD+2NF$XJ%Jx<}62<t>629+WIN?u7VgHLV1Ks2Er~n7V0q)%LW&D5iMeoqzpT~Cb{d=TyXT`RHfH)tveAnNzog?%Y`S+af5-LRT>3{p9{n7O3&$Y|Q`@N`}&M7@g8p$X^3ZYNv_szTii*mY1%K0M68;!&H-izK-Xu!cC#-FsiX~#&?2NNP3;US&wHj|UQgAeEQjj~$H+NzRp4dY=wmaDMVol~yD5#4+$YK26?hfW{d$r85w3Ve5mIx<d%KHi+odmW!yPL>h(znl{O+ieWpEy~g~EREZq&uQdOE#tv3fb2rdn|O%XC}X1S1cU!SGeG;^fU(bi`QGuw1ZN%$Z9T*N9*XI^)A_@8cisQ{Kf3%#Kf{rX8K|w+wQ23Rk9?1?<x)Jf<NL>k@Slv{tts>qPal-;<@*61K%fvV)o%s0TEzYr!RZboXObL6hVWx|&o?V&qEXKbp7Nh_sG%c#Dj%E>MmeA3=Z@q*bG+b)zWDsjmlqa@_DF&10YU)}5F|V>K|rA304sac`XC8igN__@y1EUceBhu!tQFP%I_&bpQ}q73dH;EYF5MM?Gm5i2MpDXuO(l%<0gVt&D4NM`!v~@>tzFXuZGE7yV4*^V3DQms;KN`r_yWS`JTQPfSZ*D|19MZ*gaRy7Kq@rz1TJ918x8N7c1<$PnlKEeX)}cwdsNjmZ3Vha5!TA?bVVX>wQI7br(N8v=ZzzHgG*3`GQnVYg1KCrDKbeBTdV0InM|%pYyVJJ{H>ZSM-wVTvAVDUs~Gg52cj+}7Z*%%Azd(qr$)q4YNeCO`eiU>!<&)zqFwN%UM@NV)$3Xe^{R^SOsgyyGE|izhae!Dg#^Js1AEH{1O!B-QFX-=*9fyi?~<!zFl>RU>*DHyfiM|fjD%^A%tgAi3*53+7_KfCcI*XPm&Tx0hawlI3rD1_EGo8uY#f5mS!|kl(;A=+Paw{Q;>rNR?O+`ssu3JSpix3p@uQngn0inZ5f#!sSF_|x678CZ?z(Pp@j3Zi>nH#f;AK1L2e7}gmFDONRZ&4s!@)wauu!VAU;ym0*p(d|DgqiGd1Vi0$Qzw&Z^nNjt1>p|Sj%@%Lp@uahjo}*HI2bV@He;Ms>!hL9-xa+D@YY7B!OLkHJ-*X00Du@0V|+^fkb?~w5tH@AQD*%4>-%RtcGP(7!vAAc8XG$aukF)6w1T|@9svfDz4%pypaiGP&H!X08j7(i|E+H1Be6z26&KQiV3Kh*ccQbIDiiWL{v9?*O0OS*vLXrWSC_C`i!@hN(~63fddZ^c4@Tpx?%mX!!m2QHxiX0b^ZCDy9k|w0Lx^IZ?;G8eWP=XKH)!S6ea<oQ2b~Ae3;d^yvm^@x-xj{%CPG78S5mPeIuTuY7L)(V#3*KnV_7rSgL$16{SPfqmrshVPR@I6<HcxV~VBCpLZEX*!lfvyD_ErQa&0s_COAl7QzOs`(Pe*gpIniC~c#TM&}+`zVsfZ@7{*;MWQYZf9Rt28jSpbHa?TKg50l0XZqfo)DC&0sFbZAdaEQ7>K8${k++mOsv3mPJKa%x`?xhMH>NHvVcYNhaH@vk(yEIkvUG0FP91ufN^Y-O%1phhm}d~ir^wfKQwg!Nxwv~i7#tAB#Xt3;;>U){^IWTyY_LLAcjU>d9^|NEtu8JqRjJes7cTU(CT=I@A{BOt&>}?G3U;owxpVV_yeqbF*1CGSBp+9$0^P!bwM!#u{Vp2T#W<Vpo{!p*S8l1HYBZ9n$zTqCoc`T1ZmQ)(t+G%!kddh+4ii|ERYM`EbsIm6TB##nX~QE!$#7;fyUqQ4T`kiOwLe>MWGU_93bN`|Ve27FXYp991vR0nWFHGJAGP9wf|sIeM^TkXAX71!G_J~~^7ia+(u@sS=Rq0xpnDQ@ypwGysb6~!3DYvp0y&t*S(@bnbpM(JEqo30I4B?t6ixgRafg+2TQVk0IbAnhVK9}VD9rZ9#zRFa<dt(G@VRa_RdreWeOo45&9n@~C>9D+Dg;3d)~Y74-Yiiu#4e7Yh)^k*LA?BpcX=I^ogx#{hdzQ|muH~1++<A=oQhe;r4qrfdezz%R}B=F0tM!U=u>EtszH(nZy3k}WWur<4Qp@8DWf<6eCiMXSw0Ci7f@h<bLwWACO1{Ak*HLdIRoRW6Lvzp3?HU8RE5<Ij4zj3aUxE{BMBCBWg~Ea;P)K*CAa}7V-&w5bcbm(SC;&MAsh=%2xY^!Q17lmUDa)-992Q*WmJ5_+1_Z7?dHSsePt3JI8;a<4^(h6KyS8>IgFl0-~ZU);fb)&96$m{Ab<q|Xe>K8u=+F_=$^M)FE8P@?>2lC?M=Nn7x)eo%w2<y7$3{m{Sl&|yJk)VWcnuCQP^<K20nFB<mB{+4dH{aW-xqz#OQh5Ig>zmJ19DQXsN^bpxh*(WNm6~&|cR)C5|ka!RPV0t<Q<=PRR<(JcE~Bnb|E=xU^Fl_p)sUiH(|xtdwkUyv7>8fs<4)2;ghehC9wkCAx57I@TjlZz2;zwWE8E(HKIB=?D`&Fw$XUbS}4NKSm!<MOLX)F!jOKV2TYC5DSS%=M95LBn%Pfe$Z>&T4M0Ay)qo0rU`z1wC$c%bJ<K4W_2Muo2zE<UK#9<N~IE^G#Z0=+G8n4yDCnF22v;wD^9kU^n2BUUCz>Y7}up~&Ni;9l>w^%QYFK4Wq7PQe?x=0=|ALSui7N5qAoknLsl^o^P!Qur#cf8&O}}6Sm;=bWUndeZaA@R85;T1v{S88<QB#x7twT-Ec5nk``B%SPh#u=qsOx5tr11Z(WLj+m#sm6Fm?QV#V9hFWquJy4oP^Saf6;krdXpp;_Vlnsi@SKc{&q70@FYMARv&50|I$G9!^3S&cl7Qfrpb#O@&GXrJy_oG!zXf!-yjW7yy6)!2kmQey3zd@RY1=|0&s8fZe@LsXXFrw(!=~c~7+=M`R9=hdAB;xFpyhDEdm3Piu7<`7F}Uz&!#16omw6f_ok|tvo(eRyM6Z-t~z_ze1#|nm30Is53P&3q10j#Iq4;T?0AeFtQ>mDC?v<#KP7dkmpzeBb`W5s&MsMxEJLWiP*GSZ@G4<R4HeFi4?GrvSww!_YH65xI&>}rq2*RksG;Eivfx}d#;6D`<Dp!z82vk6F2V_l50*nK$S>Y6RQg3OcQ3v_y4U?s=l$c!qG)Bx=1qdXLSvYE`PeXL^d#=RJgp89~TBp0kMOp5m9j8y~qHuK6}EtYq!-f1{=jjn|#XrlDs8+4DD@%iwrZCkh&n~2nZLwZ|+3-<AVldL%>$ehSVmLc8%9O2kV@h;yL{vPm^i-2O&0oI&qUqq@OX@Ju_9BVIN@ew9W-Q-M|Zn(!aK7Bpk#~*MSUj9xAj0;$0}N3mh6HGDl__)PrL{<6Ygw^?+9sD^BPVpYHROb!d<NPMNKOR%Ss{J;~ofoavCK*so6ooL6-Ir@Q@Tnj1I3HqGTt1{bAX?TCYPo;$sY&9NY;#L=24`B0ZDpS7tnld8`bOK?*3{7uFawj{W4SrVxuSMCftzt=fSfhCj|(QBr&W}oS>7ocpnmwtC#E*%=7ZNjWpZnK{Zxz*|Jg2!>@WJ1tfkgA+W<NF0P{XxdlNBJYbe|MsoXM-$I08}683zJ=0;&(^V%pD^_8kCxQMW=!gp}S$)i8M6c#(g1O8MWzyNT?;TiF*01oM4RN5z^nQKFw?T<)WY|Y`enFts=ZI_&ROQwe+>ZqZ9PUm{Cf`VVf1V|5yeNi1;Z-K&0<(e&sY0HMB|>PwWrDYCUjUo`(CtEIA)dxi2*siAVOMsgxTK2V3ED;|K$~w}E_|BbbU}0oB$&C}aLo=>59o;9)o`Sq{Fguz8H7cMT9<KL9az-qPd<j)_X(znD(od+04H+F=`<-@B-!Wlh++J||9wT{Z&eEXFn5!Hp@ALpERrap<{0wrA47qvC8PbB{PTS2yy8VDR@giSz*pL@_%Yum^Pe>b^%*AjwQ27E{aXj)O4Cyue{r9-B)X&_NLmIo}#(0zS1~!=|z|=!2U^nAMuOLlE~mmQn1hY);&G?&fD1jWjbm!H-7XUx4}CcSDx$tOY_2X#&xr#3_$P<MWoXa;{UAs}4dehV)}ZHp>ixS5Y4D8qdcapsHDSXmann6=$f;2)AorI}kM62Ae*6?CvPzEv;9N?#U>c^M@UT4Gf`y+BMe8t7`Rn)vTKcCVY9wDLaV%bnJ=^GWQNfsU3LE8EUUWA+qmpV?&n`*p~$uiid*0&enVvg1!;l<Oe3VsgR3`i%Jml8;8S$$oOgF<-d0cRi@fEcKi}N&TubZDx&v_3)oAaF*(Un;P>`^w5sXhkQ0Oy7qB*qd$$=X<hXFg)hX=?`7PTi3>U!2u7}d10Sfj&hj7IMLK7c&tp9+KR~s?TAVU-Yy4%>LkU`%R2+i2^tyWz4nbdJf-2`R0h6dB|WH1LqQ`v%!9UB&+Vd~?!2P^t=bAuPtT@-fbzON0VUXYTH%$Y4^Xs?`=a_rf(sPU?S=O&U9f3)2uOX-%2OD1)i;nzZ5h)~5&EJWpXTd2g0TRDQ$px8LBZh#Igvpl1*&EPvmfiJ=2-QMe_>&|dd*`0R$7Sms<Y_O$6=O4lgL!fGMy2Pw<B%P<nxE+)2XkdU(CS<Pj0z1~HMNBj4>)z-dIp#WYG>&cV2@#{4_#aO{MJCL;r<T%z!9#Qoe?GvT@$w}$sjO00w~dc+v#MRERjEA}YGhb3t2Z2jRLpMP+HpGC5}{3}FfdyViTwF{6}S?DF#~JAL%QF%CpjQB&$}DH!hY`d;^@C7_-~XFK4vIn07IORXg#_9J66&|bY`oV>Fj9fL((_h_v$YBfkrTSj5CAILC*hE_1x!kr@QFGlMFeBhqKK`po4CSy&<*t-ZIUv$WswZ8kolNQ0S=UB-Y?=&5eVeT8p6hxI8XoDy9_!n1OC-&%0t*)$rsob%#b6o^O|(hwk`~iEW+8sKZr^n!Sc|UW7`_$k4t^ntoN|%+Hu+A!5^=0@{g1CkZgg^h5csg(myD+%3I<j)&JbpMkSRRt5pbT>cK1-vD8}hglN|;Blr=EmEpYr;roSDAAkTNDsmW>bdaJ<t@;oXmfdI!v=kk3hKvu8AonX;fM_`KZdhgs|M5@o+`h4$YYx;3uJ0G`xGk#`ub#7R(Kl+30dA|R_?_0Rtx~t8JfawitN<->!vzrs6_JN*iCqY+V}vE;-^Tb+^kwqi1*C!<`fD*EG*H6$=YjoT=8i<_Y9pxUGHvkhGXliRpt)Nip!QkCbPM`*;kum?8OtuAOGWQXv`4$j9?owz3SlRYZOcea)SXA^f+VPySg2L<H4G(39lBYUyu~zh?Br?1C`h10y42`yq@n?S5o^ReZC0vDWo{OgSN06!ANIXI1w^M;p~k<5LrG!HP9o!h#^agH#S0k-(Vw3h-A6BWMt~PcDN2DRd`rLlF6STCAcP3N#hw=>TAOQF!@2dF<IiRuVK$`$^FaSAf$Rc{1I^C0Bb=Q|J~iCEAtxFo`*>zlf-9u<9Ue0qaC<Gqig{zvjP3)Lj0^<y}LMkuCs2h7?_VaMV+PNU3|zl^g?LE?01R$-Z{|ZCx|J|R-ys#Lfq5=7qwu^O5mdz8|_4wLR2I9yqQWdYO@5B5nw%2GRyL7;R76tfJ^goPzM56C|q077>cBy<JC<xBn;ah(Z?LgWcY4rk|U*K6H26VzSY23jqFfyKtat8kjttmNk-vCH|9(5plpr-G#Vf=UsmPA1-N9i@=<6my~B($EPDEfpkHjc7;mp+Ibe3JwP$pau%kg<lvkler=C<iqXy*PTME(-wd2E$H#^3JYv^NwIx=xPI_WMr*mh&SyYL>bgeI+;BNKxL^9uC5lf@_>`H}MB0PgFM+~X#ZKw<H+1G_}ANzh6uqB>YLFX(i#M@)W-;3T)6iCR`~h*a|LM)Ny8f};#s-X-5$M|X`HEmk~CK&*qB%+CM5`^Uy6SteXKFxh@XF`O_S*Gpy?rjFbeKa&qX!A{|68QyFkbEXna;BU=^@B_kSH3&x9n5gD$+d8-9IhBaUM~xmD#%kHB@DLzx3XpDn(aY3^daoR40f7MZhV^^Cr(8XTEMiZkUNs9MJY`$rH63N=vaE{byF)T{@>av0-Z}xVDHkU?bnNvuQM<KU3vNRe+5Cxfhhv*`Qh!b>jL+3sl>{Xg*@w%65~ti=6CQ4=^R0RvW$>O#*ITybw^Df}PqHYCJYua2Z}{Mj07<O5`}$awDZ;k8QVngUJ@E;$wSdDtVi5Lz6S2rEenQJ+1c-vxW+oemnoqe6DhbU;Z5@u}RgIFvS%8<BE+LLlBR+lH7QMjS_!@XmJ6S!W=nAegOKn+3bIPx-CR=_4l5zZ&|9<pz`yJgkh7g^9O4I?h;5tNJQb~zX47-RQAmo9sV>bMd4(O<s5PtCO<W3g+A}^3Gy(LH>Fs}_*qtFB4-A?LJjAnO4lC|$t4f#hi9jzA_pN=6Rc9@R|6!>w?GBtxl1UA8%iNh~OoyLLG+1gK~;?Ivl9M_fa9e<kCmEZ%6SVD8?dcpQ~8^`_9Ntw2eM-+X<f>^LNRG5mk>@Q7*9#}O~r=IZ*^~+lRb>BO<*+Du2lEuRkAhXE<i|8m<qT~v&3tL*`Ds~ZX9pG4f+%L3)>fmeP4>=<}<EreCI83*E_f8HW*TuH;n4Lz=IXTn8EpakTIOxV7qIHX8@${Pa!A3NM;ZJsaDz-vs)D~Cty}F@T+Re`Q)u#R;{nM(ACox|D?1%Kq%`We$ep>qdRze8|2~u~<Jkp`qvLeJh$&fY}C3V4(QfUH`I{)})_ThH_7e>#v{jZG!tcc>wObsm7<QnFR(wpTz6f}=#kZ4L67dpj+Y^G0?Hl(B!-7>c#&8*!GTH-`{#8+H6%NsP8+VS-;*0c!9n*?~KDR9(HGTI&d7^mN~ar!yHU;lgyeaTcECZJxAx8-a~Il~ejK$(7FSzg;B(HJ7FcCTLVOl{(-WFTi)?k!eCC+`#inO1z;0xL;-`7xyU^c*~K6d!Je8;ZzOM0pjKA)h+m#BGkI=ulPEY^Y}dE^9naYiP2NvzgxvT#sn~X^Gv=!Pa^lV_evNbRMH4ZR?|eU_B=%>p7p+qU8hi=!_MB{qlYmgnrIX*A&=fI1jX#hF#1Hm`Ew!c+$x9ZNl}>Cc6Z%kLxzI5JAdsU3{RqZuZucwc?3^l}iZ@%DpB?j+_!%;7BKTp-E&T2C!QziG<InuB?-j2!ayP?5oXY6YP#qr$gV^w<36vDqnm;jhLK10V4>=;Vz5?R3Dqyr-<(SQF8C+Owv*D;SaHGT|+lUpW1T>8vGFWdPME>$AG7u?`#>y*kE?U8KbII9>}SF776X+>Ho_Jwc^eP?Ju6)Wi9kk*5)Bx^YMdcd}hy2KrvQapK*Gm6WLZn&)h73P}KDM9_X+GyJC7Iyu)3`Hgkbv4}~mPu<#~EYTlZ99wcg2p6=Y#Pgbf{$-^fWj@x5(deCcKin#3!G_tE%e#XK*kU>`7DR3lF(4hWEG>mqrpq0EDPrE01x~f5Aqq#<MDy`~m7%;NA>>BE9g#-&?0ftn#wBcOH#W0kUq5VP74y<Uv=o&f?26CEr+D2=xfZ;9L<9hPOe002n5$xeYz99_m8};!tG_2_Bm12a@HKP=jc<M@g@QK0})iC_DrxJ;y7R_`cHkbiNS9C_ES<6{&NOTzwAZREE9v~1mr0eaw6TSLDTR8}`BzS}$E$@KXVzG^=6QneU!DAhFzxXdj@Cgo)T`@&ugC^jYfaS$>0+Wf&>$Drjcb@bE%AqV$l^?XGtQ!sB0W6!$Vy3lJ^<W8JeRt*fv|Gk&aO*IA3uFh0c$IM8YCTtQC_GUAF`$`AG(T_)>1OlBVuF5})3W}yZdN_2QA=Yrj)kGhL@MY=Ez!31YTmxq@g{<6B_1%8g@uV7%LAxzDxs*woT*c%HzY64=kMKD;KIjQLt35f@Nu}1wLH>0T&zOfGcke^5WQ|Qpz=(K@Yx<qaK**(Xz!3rR%*4Jr3j|Dls*ecM?!i#pV;P5!$?pw8<v<EiMMT=yoRd}XQTU;!@t8^Tt*^Ol4)!iDN;^i+W!SDBNZ+(eIJcPsC#grM<d0lUM{r0r_tfhdAJBW@SEx}pIyn&sWg&NBuR=3eFCAV8L}Tm{ho5hwYS@LQdZ2rRS9x1bMsV!n@kq|{U!&dA!S9cwOxsi;dz=V%DaI0`i6RSc{!!$z{MqOwm3>Hgh=!<mW(q~;!{KS(RH|pR|wK?-D1f*NE0J*5z(@eSrnCcf?=MB9Ot{2N7ymD)DOX}u1lb*K$g7-vW+?gOy54$h8cpTs=S({2Vc>4Q@rzM0=zhe1ILVxXr@PkCnk${zBW-uGI>lmv1=!-SP!h+Ea4^xz;A$&?$78<=%X=VIKa%=z}fFFGhsGjk6U9A+d;F(DW5Y$@N9O?N>@i^rf-RBOMThOh;necA>)r&?L8%ngKPamyu)3LuDJ#0d%yv$@oSK<h7|%rPxYi0y+Ldd1~Y@a%DZ=X4!H}vihvu;6|J90lMqJZd5aD+Li4-Q$q4OuhgcEw+Dx8%zBapSEJ1-!?{BA<1qfZ2!CbCE<Q(yIU|myb-RS-9F-2y=S6abti98ht-<u=iz3(0{%6A;(8wIPRYp65#WAfXXaW3@vna%({u(_dnqM#k87#a_%tRP$FELc}Zs4*dU{OiX$TP1(ckTGiBMz#8?Eeo1Bl`M*sq0rsFtTEVdRan2|nyj7dO)KXPyj8|lXzLDOZ5R%w>DxI!z&&k7BHh48Bz(L?QCk|buFRO7C~vH^`J2|`Dbo7wCR;gf*raAdiyXA`grSa*ARHQWZ^L|E$Yyx#5ny53Jj;;p`&KSNii)Oy@@~dp--feV&(Th9r1*2R2F7Dcj-{h*pny)Mp&O#Qa73BJ_r9JHx-HS}9kjzXFs72)Yw|fsu&|l3EAH^wj81^Ue*1fpH!WNnXH95bFmE%CC|0|MjUo#TgfkB!HG5->jxUm|^5)=pP_I3BjsD<i?Ef&I;z;$%oX(;2x|PcP;N5P}$V05<#a}s6Za15hF{t<IR9)w~8Ul^dd;kkKz@<5dZbijnt-v)jD6k(NeD{xCW51t#uFUSviGX!wSC44OpkL@$Lw(xty8D9(4@HvQEa!V$14)I&3)HT&-SVd=<<Zt`3G>xXA4TeNW*r#RWRus#&XIYj3DH`}<pTq9Lo`Rpzz|{gEj2d;mLalS(-m6~X7*0zUdAIMOq5&1yF)`kv;ex7h?adFYY=-KnGE$XPg4M{70+*MXO9ojPJA}=jsQ|4utf(_A^+q%tC83GB!ERnY#v%+(~Ax{iw-G+bx1RFRNSfA&d5!31h$P8O<&@B!~rp#FccV}h_|9Ag7>YHA`WV;lP>PH%Q~r8j(Ar--DqHDGa*?b5Rx=&8%ZY>E56uC4Tccxq~pX=;(>G0PC=0@uvmNRq_1En<@E&8*DQym>n+0(%9!F`vwc#@5`mBAdV%AU4oJ~Sql!Ff&%q}Zmx)DvR7emyQczg>;fUUlsc|cEL;X-%cnoy+9m50)F<-c7AL^zd`~U|C?uvL~Y^EUUkaY2WnwTjno5*>PASDptBuS}?BDMojj|i~%>{8-~PJn1SR7ErPQd>njD#IMSMjaW7T;$_yR}P@HM5S~pv!-8YcMBX`oXL!&-emX0jw^}f>>;RGDY{%>S!^JPXbooCWns3SJwE$&)%sIMehczeE*!TPx~i+(VL~7|3S7t#l1TM29vJ2N#pl%1s;s078>GNGRtL_1WxiSH5)gMIKLK3uULg*u;(z8VSW6QhyVSKm^U{Am^XDAsI-se_R*ydcbMQGQFs}FoMj&7eGcHAdIl2Pby<x&TJEtPg^W#Ymc!9JEs-TP<O04<WL8SHod<GG<K_(J}k$%C+NrQhLzHsKN-NoPNDe`)s>O=fp3auTwNJUWy%$<1FXF1;+Urp!blTJr=rB<b7egD#7$<m?<K&z<J*=w(l8%$gT&Z4f>G8yv^?a@P&hk~P>vA7wHW|-AwQW6L&Wze$H%-mY`gf*_u+p=0vHB06%=(>#X=bd;1chvePqtkD3f=!CRPos1g<I?4P{gY^g;?{FJ`0>n5x7VTrTt<k<TavGlgWw4Zve2{eERuCrm;n&T34B){pP4$S=1PUO!#;`7Evqcj>HPyHiugTwU|&*YP2K|Gd|R@KXhq15BjG+uN-UGMC-+^1H%kUvY|cZ<cg(I0`;UEX{h8V-$<<j8Yy&gyh!~suCd8x7?VW~vY|C9lmSG831?36OO2(J04y8sUnM9)7<<@}lBBay?IPNyODAz(u(H*7B+meI?oR7!`E11+3{BOMbPcGA1Egd;mK*K+*YWu=lSIV8ibc$ocsBCd7`&(1w2&+CgCP^em&i>8?>_4@qD)3+MKq8CIM?5I_Mbl;W_Y{vGAWkb;gS}5{=vkNbvhS_~b&?#a5*~+~e0YAC&atl&T#9ETR}mqJ01bY?$A46}<aTa2tKz#9YjtKcf-Xx06Uvohj^dHv105T%RmrTvLI=X{JZsZ7b>GXe{%);P^A1OB(_{`mnS7JlLVdw_i5hxhA@nZMAR(Wo<fTi;DLRPayG+*XYd+!nHF+=6zX>A@mXgzvS1{DOLfutTpgDIw_ipOz5D~MmWm;>_v~f2M_})eER|FhQi<QV5mpm$^hXVpgAHW$-;40y=>lDHD!R&SNPLx!O{%CWugu%``Gfvs<F#HF>(AB1BYiI1kB${ytUW5W2g9L8uj_5|`e@?t$t0wbTzVqtcHVuI}E5Yp!ip*N>bAGyEJN|V8^tJPDl+=VNdUzax`HBsh7Dp37EnY(J5+omlj*6bihBh<W5}p`bP1L2R$w&dDFDp?fA{uaB8^d32N{Um#1U@q$y6Y2h0O*-O)%6{2mLJJzTj=%lmq^cpE|vtbKgMt??IbfDe6K?<Q0EP7Y5?<R65mJq_r~%%EMaKuzGkb@4i3}X`Gd03ZK`sMAer94T^|EIgEHQ9-DagncuHA{b6_W(J3uHhHnJg>2vxQnQCA5QO#xya^|;&nPD2mkAu%kAtBuj!7Jij7LO5R;G~XzRx>uvYpR}PE_*C&nm--=U)KYVJ$Bv>Pi`bAK)cd=;Z$HLMOR92?u+qap?XX^*zUA@Otv^cCi)8bBkbo<grD*I17sl$Y02Rw;chumGUmtx<xcaW*r;hAB7+6EK@{pjc3EUL?7^`|6MHbu{_iq+HhVF?Mka@Si?-b)yrAKeeHXdLuVGnRr`CBh%%3Ps_f{0GsU=?g8jhTmGqFym6a4VP>yn4GB80`HY&!~kp;8)gNYiF9G`(NFI-JB+pa)@z1rUV=aF&P#}nY9?|Z{D9XqYDOp#x<^V4(bW?KJU`e`uxw++7~W#C=;&aD$<rC&ms?;fDQ<VVB;5b*;3&`y+w&CIb($8Kh4j7C*i@?i&?ee|MZG*7#U^!!Tp?CkA?Rd+U5}9Qg;Rk_4I7_u=8H@fP&~%!go*!`m*FqC-YL<hz;J<y5oaH(ng2-8J84uT57<^E`dR4)f-!!%M<k3HSvWz$OK_PE;Vz&uDx;&oIv12Tz<<zt`#oOB1i;{NypD8fzA^MHkrc~S*l4NU~L7vdhb%r>RHwT9m7}?Jk)K(`U<)n4*)6CdSaL}Z>fFxniM{~(Euv>BX}6eSm`x<Pr2fstP#uv)N<xEs~ee@!&fN_D~X<z!6TV>X2d2sPiS3*mE<N4rMcbtV#${hI_w3>{#ycNia5uPU3H+BXHT;3*g~C)PUe_l?g-B}XYthDY2nA2yTq}@l9i;GBXN(yt<96<Zs0x8GZtVa{OTuqj~SMsp`h?>41jbGC*Z`ki#PyD%k0IGOC9*U(GZ{QPS*X<5W*-V^9fHTWP;`{_s=_sFQ8LAOSYj^3L_><J>01O-?Y=}RsA{=uMJ=k1TSb21ys<!hU|dN<CbFfYM^yS@*%pmM&yOesvoXB)VD>gI1sax#3VnqzSBg3P>DmI<9epVPf)VONlqT(<D+vL`qOKcV?B%>DxybOVV+5d8L%ND&YYUvY^l4?jWdp-5d#}Sge|n!Nrs+F+mO`)BR{Oz=e`GCu+KvOdbEH)E)^hmDN(EwTH}^~pF2$98+?rZ$<U>7MV%fqg}L47pp)C=1Hz=JgNDe9Hg)xvAxvp`rq5v>_AiuqVQOhgPU%w2v4jT1+TD-Tr98x&?tkXSa;`tqmdj@c5=r393hb82zMUt|Q)G4~!gXYOky;GOx-esw{LCW+8m3CBJKw{8i@!&TSyXX4m0<Dg|AE7zcc=Y*6kE}blgPQBC{Nme_0~Sw;sAs9{0kAClmlKpq^ABB@+TUO=nj_ech|G#)r+*GaEC{zsp*R78wO&B9Q3?YWxiFTIa0gqr+;+xhbx?4V#wHhfNcW_l*}>hZY%<_j@*Y<BAPGKP5C#p{>!aL^qAw*3jZ2{J#)J86wE(~5S~JV7c;{haxnW6Bele0l*=hB^5IS4GICN`mc<<3^hl-eFRdd5+32Rju?AB3h8vq!@v1q!1{g5Z3k2M53hm3?ScSee8edJ7GYdbC0!cqJrZEj{nUc-JaiwHM(R$dm66GN$e>tWzx`3ZBATE&}bfHaV#kXj$L;4_8a{t>R%@;>};RQADpHZupY&;-pyCiLX4ji)I=E`ty&`9D^W@aIMZpZqT`$N15Yfy}b01lzmEoZzeZ3I4PP3b*yAxC-}E700>V+ya4{t_Y0t~6{>?*6F{Wm%V<mep2ELosiNB-UuVV0lQd)FfI8N=~00mMj;cUc$DT$?ip2+x#+d2kLnt7}~69?782Rst8@$apaX|Jf^PceHVJ_;ZFXS_R#EUF^EH0AJ0~T?1RY4yZ=T07@22tc2~&osdq|HrRUR7!#zUUs#Mp-o@r7PmXX{V<b~Ux`s3->RABBa1sup}dmk)ktBuE{ai(-a{Ug{6FCCr!7!sW_A?2|M9T9ftoZy`{n5TfeN&6xLr-F?g<l#a;q4!L#d*rF-wTP4+9>l%2d5pNRvaFZj$k$@05IxPLLQBe~qKq)ar#7=)Rt|K;AkPg8sCHj2Q39W44RvLnTB|i^<-JN|UTPXdsaYpJI=r<8@GFLeC#%>Ze5M-Fb*9=#9-BHGJ5p+TPu=Yqx&nL3Ss+gAFeN6(FRPh|OK|(E{Ax(fP?BpIJL0ZJd8FN;X1|_U_wAs1wE#?HeKv#wHw5)-IANo?xVqH$$J)lHlqX-a^Y{MPyz|i|a!a8kXZJgW-Z5UJvEiGd{=0>!6*UPx!p_O2|0BPOem@)`vV&8u`B)4rmcFSE`Q;oNDYhhc3`mL@p`zoqBRtK8%FzZyQNtCi5+UD*R~597!<gS~o2PyUPe8<Y%y{=39t>W`X3N-UMSY=nk)wFJYu~<>A(+9y{z@=wjdIFHzajyQW!$!70IJnTttYZ)+J)^!u60T&+J8Q4m$#!yVz;0Ne!y*&IV@z-Xa0C-M${j2;Q93(;uCQK-3>_mHUE*(!xaa&^v3lCue_Fi+rRLNBXb|V;etT~B|$t-dmx<LFUhQZZx)FyHA@}?jA!{ClMm-#sI<mM32KaNYDh2OKifD=GV4UGIfp9YUwFd)W45%eXaGc_gK?rEg+F3@0G(zBc&<nFcy?dl^JhuUAE1g_o7fGjMP}TCzP87-&xUOWp%TM50k++H@)LT&N5@y}4P@9wn0K=K#8mK3aN0t#=(}f4!vw9WP<aD20nZs|hyzA^LfIXF)I2TlM&5#}_OO-F-ITbDbxrh>RMkcF2Q&C)`@Is&jP!V5+%Vu@m%Th6P?7^xK(v?n{PdOsE9|d}#brtN+tK@Bs2KDl9EBjr;hy=ZkCfX1DvQn_d59DIpJ52X$WjCjaSB)gzt!|21wzcgVDS*9%Kr@TgL{)>hh(JhP4LPLtZbc*xU|!vbk2%%jFMyoPJzTA$DlZBR&R(36G!a}**0CD7V>MoleA;!MTM?NIrHJNdqA%+cbq5R2E*dpy>$M}97N1vAI~3m!9;d`#ybl|H&VThlW06&v42ew%&a(x+9ysg-M#t6*S-J}@Iih}+c0NiOxz7*qNHeM)3Ou6zd3u6A}MMen;Xf<{!i0qg{XLBK8^>@Ai?p%0Ilq1F9BI)`UyH>{Rl~9!b6=|emZNyIF|#>LhBoTd%bf{u;CI=dX?oa5~CRDj$92PKJWYZxmC*BAM*|viXAQ<1Y~6U(x+_2fdJEnN8C3JK)h6(q%Bv@VVqTl4$z&2H4!r(Bk^WkLmwW0-spcbx0YVESmb^%#9*n@6EaZcZ5xzLKCw(I1uY)DD8IkL;r1};u#rKfi7uZV6fHQyxf@k(4g?c|gHVMciT4hA@M~nEZU+jrdXi&^kB^l=`LR8`cEhywIO(5dD!Aae86-LI_3pZVtZB=d-?kpfo_MRC25=^PiQwcFmtmH=RbtV%Tou>`Xu{#LRaLk}q$rqV?kyX=GKkal3-9RK#c!7G6|_D+3=I6$?n)-$(gz@uG@@#oF#uVwN|@JiXU<Aq61M+co)2Ijwf8J?YoS8bJi1p;kEjCU#%jr1-3IFcAlMX)6tn1al2d&ldgW90IuQxIYof&K4?9zQX9E!o1-HOr5l>|X;<<994wV4M6`ZfP><cJaE>BHRa@yFvSEC1Wbrm&%81vs;;?jODW<0uB=Q0q~5?=JL%KQrdM)f4!itLgDTL`r-bfje6PYeQ#@Zb7^4MAJm6j$^{=)BwYtjSA?!~@fF$#^$fIkfdI)AaVlDt}UBxeHXnWlp_ML4M3R^P)6$>Gy^$L-ia|GA9!jfC3=P)1&aEgZYH6tbk6Ur(%Srf~d)~hA*#kqKNe(fiXJfh2`j?mD!jLhv=m-anDEt4f@{tNCF+=UZq7-Xpr*Sblh3!G>>$qUOtf70L3<iBJl0HBo_Z8M0(RD^irQfFFZ;q%SK22x}1yr8Zss(^-3270;&?2)$?Mucf)90&e)e2h`=wc2!v_?86z$w?cJ2k;gTROv5{89B$MSb)v)I1z5G)m-lQrx3g#u&5KEO@S~s<VoqD=0kMMj{SRlWL0<F;nBkKwhXkjr+;M6wJ2S3gAcxNgVq-LsEeDbMp;iG5NBs*Tb^Z_l64Y_G11q6HdanpkCRD$>;F$<&S*q~WlF;w&}zJ*E+tg^mNy{|z}HBqv#ubz_bHH%2eCDz(oz`-%W<iL*Z8FrR#_(V0`Gwc#Zf7*fB-BK*#5cxATlxWT`OJp^a_xfe`D90d7nJ$@LV@hbPI+zUE`gG_uE1Mc)*Tk?OY%j7%)x`B>B8<#^z28yf$vs{K%LOk>kESZ+hd6BRpbRiM?RLIS-jBV7cwB+xPg?7Me#br_cIgu?-#27A4|_UfElKBN4`<4N%qLvky`k(0v&G3CjPd9Lqf?G+11rLoyS?Z#=QzlAVYQja;ZI%2qvL0)rZbCEIw{lNPTs6y7pPs*a#IVvyC49LB5j*KqVB!&23C-mZ);0F*6T2505K-a4b_rB-62Eu?@?AHync?GnIfd*ver~e+eDmp0k{1{8BzT?K^mqwKLL-Gnk13{A0Q-nj3Z%kmH8Y!5!yt(22@Q^Ory`GeaTtP=in)e8y4#Lf{K-$Y3?qXg@oT+ZcnK6z7qR{om?&n94yRvZwSRhNi)AYHMix-BBV(=qES;B$%0h~+n)BQ&0d!18qmN;l>N;7raJskhs<|0ji-zz7)?!StP{`IeKFEybB+3tie;ZS!L$zDNP9q*wZ4|}>05us9Ya8DrOS7;c{0pNwW6~7TZMOLLvrUn_-g-l(qEekilhV8Wr%YTiS0CZ9K`s4k8?ff&Ai>y^npV=m!R0Eh76h@nTjUERG%oAtXgy;mErW2am_TpCCz!~{zlTG-v3Vn_BEt=IDA7%AttcHFJc?+$>m@L|42YvUl|ouS{bp!{gpSU{gJH|Str=1jBm$ElG$QGv%4?#{3$y_^*~Rih5-KL*79dYgv)(<ZmQNFA5>-kaZn|WSdpQy<&UNhaflOy>c|ovi!!-)A<0yg4P<TL4aB}QlC_BjRY%q<fBmW!uNHDl3?Q!Uv8PMvYk^4*h)(DiGa`&EpQa8%-_;tcks*ReCf>ExSUC`Ej{4nY>9LqU^*bCW57@|U-J8tmH&$6hvs4<>d{R~!??+^#pbm*oEUR9FNUDA9wDB__{aDZ<)X}=VkC0b^hzD`eI~f#m$y4kQYlawN`9Ki?!-kOr35<yOJ0B;zCzmNbXoT~F;?PfDAD^;rF$%FPcPLi_og`$uqL1F#njW$N-MKKCH0SOOdlEl4MlsK3eDgh69Y2s}Z~{Ol1a6o~oP48H7qcMXCz?TGA`<<OkR*~jJ7lY+3#Y9`2^<yTpw@xZ4~yf53(sNmgbzD1LXJ{FN$OXR5(HQ<`8#@a^q94n=Vo>UKy-j06@25{09Nrz0;eqfv|sx<C0ZXekGE#@BgZ+KTyYvWqa4q*-3w<bU&Z>F{@1QVg^C=~VfiXr?Bl+Pesxx<-$1F8D{H5%%m%5r{pT`o9=CmB?k53X9)yWv%O(mje6HH2I7(Y&R?Nt3{N7k05tvz_!=>dhmus$u?kGyhe~D{!o4VRj3?n=*KCy<;)Y!5cTgavNUco{Br1eul1{u13M(n7*vEM1&_ABU1!CZusGcmU&nbiP#qitUb!Srm#_X)a;8%huIJ74R9rFuv;*k@~JR4eu1h9dJ!sZ_PUD5fAo`pH}@_nC|w*G}lug6*xwQwq55CJ!XkskRBTM|TqHin=wEp>WuEr!W~h(Ib^ist_41DKTyNTFUWHB%(&Q9TcSC93p5EAcKd~wI|~TU?JuRW%D4FiNHye!b8Ph8L8R47drA>2Y;!xl=ZI+6O^g})A)(A*$fbIabHvHaSRS<)q&*0$KZX{xE~*mG(Y+MJO&-(j{giPrd?V)B-TkAM%AA&x=AQ0_^M0DirQhjlo(Z;|0jr_;-NBP-)MM;1rMPhN=Rbef3(mdD)Jy}IE9Y&kYkKSa1W$7q5|I=o?+Lo7lBg#pH~v0QWP08%D1HEP%W_^fH(_Jd1aJ9Q8J^UDVDqP!@*(2S61ta{t!<@AKII=YtlWUg}`~0^RUt_w%CZ2<XJBh$mK>kZem*=x21;TM3ePF2UR0dagV$c)?FGhJWC6?V74m@K|~ZEHhFGO9=xJ1)hlW&Y3;0Wo3FapMc6zGE?$1rXW}oU_nEDXi{_?_vnM(mW{IGls4&N}Z)(YHl#28Q{1AGGYY}?^pvXXAe>aTnJZ8EDSkol{uCF+Qe;?y`srbv`rkN2XE1R|L(>@F+Bowm?7Cdfl%Cd5p#+XTB3d#`nyYL<RD+-^5AofWj{yzJ!szZY8vrmtONzJw1c|*{(x?O0@OlMfUfN(<)Q<8g0>8O+)j<K`dFz9Fb`8OASG)Nw__#bxsEVHjt?aRuf;u?g&#zNDZqDbVtp6sj|@Vsc&brEzh6qbU0Lx!aSlDT3{JJmg#fk7yZQx#-HV#zv|ZTzqW`>VwGGF*(^!$FFu3;I&ZiOj*YO|D2~%;thqHzaGo=es#64khjOft$(eF`K^U=!&Kh$OaXT*A@8vuA6%g7vbZnjeQN-E74=tB&%0=Pzs`8sieU}s!Fl5JxCNO{@Z+L7I0MI@@@;NK(5%fh9v(W1@azM*)sAxFKJ1t{ks`oOais~Dkds+FirWb!&qiJY*7rDmnV$h3hgz^6<==HS8n=Au)F<ZGwjZCq2&)2`K>^tIf~Xli~@+?J=6uSIwr2+j6$24Q+k@W8xuir2kqCedOSM*$Hy6-t$XL1B{;^Fxul9ABQk~x6$Dzl>SLsCD_Ag#6>oi5B%9!gecDE+QaEk(kcn#bVi=Snpzj@jB#K($0=sY%dM2Ez*cw+Q^ney>tWH8FL*?iPSp5(a5^qeCn&d(OQxRJV{chMe{RYaW4}`4G;>a$S9GD{m!ymbA(1Z*<tHv)F@WY^3Otw1tK4}h?_#CfaWyUWaj$&VsbsJ4j0qXPl4arrZ78<R1x&WTPOb;$&0rYzOvW&$c(U&-*9#Ih)sV3IRV-6A3&ggLU0>9RmF*^^onwU%0(dh|(ZEpn8msl`=A|TNNZuZKGIQwYZ^TsvzV$x%5#q&OuGU!1Rh#+Z<XNibn8bKHQ(;MItpXbt~83n<%lEK0P+LG`os(!u6AS`1Rn&IeN3RbiWHcKYECrPjCyIPKZdO(ttvp<|0<NSgG^BK}%0LzrhQx7d9h>B@?@`~TF9vKInguiknfg4S{U!OmY!s%JS2w*~39{}e>{P~e-b|(S#6uLuHZstnOdpUJ%J*^PEQD#xMftn1KJvLKQp5u$dtviT(uc6^aXZ!5HsL9m#`j%0IMP7-Gh54inuV-uz@BsM;GP2|Ktiyy&aQaZ1a`#cw&}N0X9P2)Y8o>mNW#2iCDa<Bi8bGUQSbF5(7)1lP*Q@^y3{jp&aeqh|;AUrV#Wv<6vY6)wJhn?ts7G4*JpB(iKGXjdLx8~>0_fG+f(FbcqnUM`RKWgg(|$O)-|2+(VhjJo0OwmZKB4$0uZepu*3kGTy;#GF5lAjy4hWW$L;{oxcHpCxpmyFSN(Hpc5>cfLB`hdo^16wWr<+8*k~{wb{89zyn?`&1>{<+!_N#4(Uvxv1iit35@&XR7+utOXu#QIr=i_BL5+q*#zN&rzd@2ES5T$LUGet@OmWig0s0=sxC9#=s2$+=qaIHrOXhm)4EjF(;j}^NW@TyvfRi7wEhZKAQDN}#X@$@*bGaJ9&3KN<!8#Ld==on#MM~j3xoS$F0+Y<s?WsPN)(-SSZ`E^YH3?u8<14|_+!c~H5Q?rL2(pCkFJu-wbLqu@9ff}cAK4u>pP7d`<EP7#xZ>A)2A1*W?O}(%_N{AbYFcNeaydeqQ1eI>M6h{)6j{2pDZ`8ItUv?WkFf9wBbdR2UFDesCHiiWn@j@s2WV<xyB<c2?sIIm6%DH^jALj!4Qa}=>_l83~{MbRLEy_GWxH_*;<bk$%<daI&rsbz^N+}6yAMBkW28@i9wz6PshTI0%dMT?yPh_aeMNEVwo;s3h$a-nZHQOzKgxkR!USwMt*iaMFK00kh!gK)X`(>yCw^!i-V2#+T^mC&@(NbpmGqVcFkBX}q7nf>0gQe$|L{0Bc4+TyRPyPy&e2qb450^0)wq!>P0!U){9%ON0vliYy^d-<}s%zU+WyRjS?<U30W@@W_#NLr;#+3N$AEjvoO!hU`;L-<LY#Cxmy)9NWSfpoz5#*l<_DKkxHd%P!N=7zibs&5yZu<pWlnKu4lTS!rHE1!m908A$euh0$8z)-mJDY7Bd1&K5F|XuWqjkvkG9ZLU_9*QDvq_k%3EUBO>UUol4a<2hu^P0tDW_`DSSg1ls{qHd!3?)HN!1`Hn`qDIMjTVcD27t8sMR<zj;|VNHVS#4I#lcb=c?PuMSYAx6OFm~lBp+VErzRUVNnVt>1B(=I1L~>n3(fyQPS?aU{Jt?qZ5)tj;KWcg2-<4<%1Orvp13k-w1jC5GG)?0Js;TJg+;PaGkOn@=;&F(qdE-@8$}Uy0A~;w4s{^Lo#Lsd+XCLE-%dJHw1E2Bunq6^`#?*826TnDo5J`QM)M$Nzd@}HPlh>ZUp7@5G~sjF#TAGTvi}FkK#tS+1Aj_ah#Oa$O941Nc2^Fteaa27N=rRM!%oFnb-mE#qfSbL}~h!fXSjGYy`O()gkFADsKf}Xv}x%3-2mp5J=CpR8xZ_EuEipVAscZEpqeTc#2I-I@>=nXgB+)a@j_6aOFhC)T6(NHmn-|)wtY6>6AWI;-BP{KM4R*fio1P8}A6fVqYGNWi2clIJBX?qTzdGN0{1x1eGgi>F+|G<@YGWFKh3ftaYT6vX)7%Xk^uBX!k99#zj#Y*8t24fj+_DN8M9Vpn5iW?|5rj3KNWim5>oM3JLn>?>Er(gW)1;?t)ka+RBs^kz<^SdU~)UA*dT@k)S9G>5lihK<UoDxMxlY7z>e;b_R(Kdmk*yG9@u2wO2vD*&?Zxip;IqO0$CGH9ukmNNN;0Stc-$&dlIRL-2;odZ8f9CVb!c8?__dEYOr7qu!o+W8#jsCWrP=a|{sCMHeW7{Uv}nDX%cpKdlXk0@~<eGb~H3WwkCn(})12@6O<c@>C9Dgz<-HV^ZL8!pa3qEOXpkKjvwZ@iTX_UJSVWzy>-Cet}`xaBJ#(=&m|Yv@&3hgXLIZRr9v@{kg|%#_v)sU3RDGGd-3<+D_XKb@vC61qgDhs{f;Tv@^ViMR}^NrP^%Z8V$tqIg}nhqbh!q>`_!;<%WA={IbH4BL&VUhU$?&ark1b#j8Xyf8!R=v4E&TL=%#Z2`%PG=$At3b^E9yq@+Hb&|8dwZ)F7L0!*#$gok0#h!BLnSo`NA7*VORwu5>r?^3#fn)R6COcFpNwn9=(QP%NK^pi+)c(ym7LD$=+>JE_ZT~bRd7gQa6sczI&01yJ-1%N09rQU|td-9~~xIsVlI^tRdB19hinEQYRa=$Nk5X^&H<clQX`ko6pXUewj>)AgA$aaWquMi;jRXy9LGB0CuNvBMDtl!7-ETf7)CpQ|Q6dr_I9~25wzQe>5beI(oA@<TOuq?pFRFhZ%yCT0U-5jM$-Jx$}OQYX^^2*W#KpFzh{cB_iAcwP_B2~>6GOan*vB6tu52X_rf_tn{S;%n5TH!9k2c&m+*0a$Iz+gC7q=YrVG*rMC5EM?pMx*G{{$QL^`pkl=x|&mq^b`#MIS(Mpx*oF~`6$l0)IhU-=?aa-+vEIVd+ZI@`UB}bD?ahvRq`0PuS6roFumV_haegEVj!(v1%9E}dutvUl~6Fby)(xh0Uiyes5zMR_c;{K4%-V47PHpYmLl6wf?|SaUYe8f3XwE}xC|mDb1x`1zV@#RN>ZcTo#~$g=g%CVapR?8W?VETO?{kSdxz-j`wZ;3aj>Q-kFa89tZ}K~qCIQoS&IzU9Nmgb3f%5_Z6a>~bas`!ku?bJQpSGg+#tG*df*Q?h|*emgWDkZkn*k6#e+1WrdQj#UyQFnerrqyB9}i%HpN#;0#QWEa4M@ypfQL}E0Nfsp5j5wxnCca;>tVxA7;;iQ1(m}fO3`F(1?c;)W*Ypt2~9;D6n!{$_p)(IUHX6AdD{a{nUEmlrFJ3RlNICXa`orphcB(<35+M5VCYbW<v*JLj~IiXsoh4`XnwRmJ7quJk|)q!2lVzPn*s2D3aYX=~??Jm70Y@9qHkoe`MW)KvgG>Pz==&bnZ1Dj}Qlyq-VfYQz&uHUw61d#78psM8*f`1us1}Z9O<@+6!|B{rr&L8#QAZA(fL2B4USspCo!&a%rai%Y@=<h4>q<mcR$&FKz(VI?pMFvH+?^DMf~Yaqxx!!`e*2PmBVGRDun0xB%3hs7r@sI1AY^c-RtgcEm#+I_&0zU4>mv=aK9MCb$@Xu;z7~jpcUlPAU41(*R=Z$NbYjiuv4hZ7j9_7$qS#WMvD6Vzh`c*TmuH#AwQ#EwwB08_Lf`SQEmIW6FDv8CCq_C#d!p1K6eYm<cR(3-;=D{VWWfE%{~-{gOUTIfppYb>dLcn5P&y0rHfF)@gIsXF2@SbrH$B;f%E}pH8vCjwuE*#}#ZwoP~UG|H+9cx<YuV)jSG};V!KD1wjy1l|u?wTeL6GvaClpekl_Gqs@*7)5M^hj`I2jS6unPeNZM~?hzW^SjXQ@GjWpq`eSKdhBfj)DT1-O#ugWO335W{_fp;)A}%&>*hn;QSi~&lZzdbKJ9rkJA~Q$gB~Sk<0dh&pf`|4JCyY^n$?*1A?P)x;a^?{?)N>sgZCjN{u=RxhP2<YTPNB!njtmWTp~1Mf!@C9QH?zo`&|%gP0b%H+dO@jw5p`W3(R68Gq;J$tt;A({Pw`KFCg_TyKS@ItJN((su<=tNHq0dz^Vd6J_3#5`_0th;Fi2E@D<R?xHKu2swzO)25dF|N#pf{1*4#TvhY4hfhv&QP=v&K_5Lwq~mM}8LQsn#_JJ)c&n}@0=0hvA<HY_W};1G+6lNfMylW8s!Gd_hu;*=O)eB;QKUlMxp^$Gx1%^fB2LI`AGSM!-BS0NMnbl%aTBX~JbGIJTGOTPkEbm!YW|Es09a-DN)p>{`1SiHX{R?x{`Tnv(jvt?bKITPaZRf)sq!*gGqB-zv8eSBmHLO`S|r|Glc-ZJ0&5ECOOVreyEoxizwKL{vgt_gTquM}#4_&NkW{a3z{h994IutaXJtmei6w_?yh2;rhT$h!(C1L+68bFYNlc5m>ZQzt+{*bl3hg4n8E5wGR8PMwt}S)j*^00yXYEqba6l~6#D0=e{c{fIgcCE*mECE9OW7X88MWsyAr40V?n)Vj5QmiWpu+xxGJEWs4zIc#;7k&8$v%dqz{dVQUwU1SjDI2g)p<nU>$^^}qsa6A8%+?Fn*3blsQyqGVI^S*1oJ{a~3Ice|_+eM>_P(8Nr23K@d1qZtBOPPAeObw2;*7`j47muM_fgW3n1u+%Ox;b|%)TZvMujSUo8(5890EU7Mlb1JAo3z_jH9p5DWz=44MEd$R3AG(VT(~({MPy1E*c)MEH>QaY7%fOV@9u5GD)uP^;Ujs!I~}w-KN8Pw$qH*TW7vp>6V)(mpbS5g<VdQk20USZpjf8EL&S0c{t1N~)rOu@HCJ&CZz>!`?d@+Fso=m8=K0XY3=riF$!rIjaCM7vV=Y1L@AhVtkpkbz6%_xmk?)AVgMZMjC%<d)5An!SR9G*-D~YTiy#V#qHpR=U@Lg@Cj&ob;OzPi*#;>N!|E_)1+O2ZI_zH{ph$`v8!1`2~xOijWz;d3&4#+Fxs&I70{G`sP(~okiBz0p!83|ssgZDj0ImTnSZWhn7kkCkcwrT90gMJ`*@iQ@)m}}x8C9)AEd%?+HI4ZjdOjaY?d9-)B0q#CH6GL^=TEC}z7!Mwk=4G)G&xo*4bg_m!zUXi#8$oNfdC7hi+z|2M1`1%r4gItzZIo#WTc=k(i(Jn$7pA8AtEkOS@r|1MWpEZS9~NdBhJJyF#<G4~k}08?urljR{c+xODjx~`TY)|E1&NLg4u6L9)e`&s?Ac<A?r4`+7z&@{IU%4{l*dY(-NY*uy004Mv5l@%kR0RVrC?nu|M!eLF}&p71>y7z3huA`udj%yFvDQDy?A36;J1vBQFDTqicmr);c4iMv>414wGBB%!mNup(23s93`N_DSX3jVgN<{ia{lE6dnFWVN(K_C@=M#2XtuX~iBDoqSiS>-F%Sh6FH<^V%3}X{M_ISaNuXEPy@k7#=2%b_Ca`Q-Jp!ZEETwDND*LLIus;<Ey{t*nqyAVg?aNQ|RV8_z^h8H)1*Cs#<8b^ZqsCDcvajTwb`bN9PkZdGUkq_TI)oQ|!@#YzI+R;u<8Ihn=Uh*;e54#7DJd6zu~W0hA?{Xc&3#rK{m(ZD1g8T@GRs)UEWx25dUUaq=BQ|Z>l|cnjoDQm0Ga*`ai^e0f1lUD=xrUwAB#z-Ub{EsC)99#d+#tnBMu!U*HL!^hd^fOyp@?c@AAPmpoAZ99XWr=>sTGX2Ia~ofGGm3<~|^f;1Zt$%jFiYQ`>rOlHtqWThrp+-Nl6@TChL*i1VUEmn1$_(bWSggw6aah-k{F(Gwl(tn#tkLUDuMLmlWkCx!*|1O`I0;;P*|rUilCy8>Z>_m&6L*C9Eru#p(Nfn7t=N`a!$u0?v<{p{*2_c6tuJ^^dKk2GpOV&Sg7`F!=|)@@SGQ>?&|Aftdtp%^J#PPJ2?r`!h=)N86O>!83>$0VIr*9JeKgRfceuA1RHPE-9#U8^fT%9>EEaxZo?=sW*k9{*(%Jyu`W!jwnMVfZQDw^W|+oI{LuxAF;{h}UC;*zv4^H0WSV4j%kJkUGwbtv%w1Hxe!k#}Hzx3(k_=*}x<)wy#xetdr_NK&@6EOqkaYogr}*{3|kn9MZK$?L-P8Zx+pvUUnX0@gn$wT^zU;*jSnV_B(HQ)R4bY0D|NHq!_oXz3;>2QS!Jp7o}ClEocPGCL<()nuS~ps>(5PAx*`Uc@ao2r!^pwLmm!*M;k?8RSta{D{n?&+-55}u^Tq|n0`0o6nEKfzak9k<>q4Qks2U-^}pq$Z??m$x1t)rBeZyw9AQw$zl`~g-KUEI2|tw_car?0tGiZN^BVBJBeiIP51t$m)TWs7$eiM>70*G?PC*-J#BgFm;Fgm^f|F`Sd%0mm?J`WFsB#gr{Hc~_iQ5tYgD$w7VpDykp3|NNjO8=-^8EVS3I)r>gXp9>@>F19k_SVbMA<>8lzR-WRNV6+N7&s+4a5ySUUxG!R0oUyz?--wDyUtm@)F=KETaWYDEUv0a8<fg>P2FBI=d!J?103jz+WVRF6KJ4QtMhW3>P>5$D?KUbs;fEv$D$_#YKgr8?ug~uXBk-vx`FodNmL;z?3$;Th(~)SUB03e&Zz<Gp&6jxvw5fEywL^oQKZR*mR3kf68|8EF*-xK9%6{gULQch(6IsFZ8>erZutslG)lQZ{#*@KsY|?jHHEd75=s-iY!*Ne`7*_46SCpxn~k20;`OLZx*5AgsiLSitmuJ4j)s|6d@eif)Jo9y(_}D&t4n4XFS7$4y2P{wT#spD|K*WVZsRFi7~+j3-m->J`T50e3p?*Xi%X0n#-h!Poh9v;`sq*q&<xe-*;Yl1or^B<5&m&?iitPa)MBmNJL)Q&u!H}2>j^dhwIw5ta0SQ9x+fI*7Es~6IW>yJdd(+O~9@^<JdUa3KtiLE>0Oc>!*RSafiE&fz%-~d^P!<hAkO+Qc{%wOQQ#1>q?oIqR^&a9i+@kRvV85Sj^1vOW;j#SA|S&S;VhQxcFgFk!4!)UT0dSOdUMKpPDDGSTtG?yANGBg}4B)tlb@qHik!cG>$TxtTjR|=8XrXWvgR{5FFr*y9}f%Y_*jxmefkVBuF~JQ25-RNpc}YcG(h-83%EgCJ&Mq`1E(rpZF~+F*x)k!9qgD%spf2ifJ;W7$r@rH(2mhW=$4YB9Y0}*HL_b_$k=6e71w6_^&Tjc}L)oGX-nK(Q0N8UAboP084U7kB}6A1oMVC2`Yr5hZpaG1Cz}zRXJm3q1m%80wIZYayI6dczf2qIbj+D7WBsv(7OcMY@tLH$Ozv@TsT(Jf+r2m+bls6p~on;;FZh2XG9sLIH=u16bnO9U2||@Y!;9}^#mx8W5$&LW*i?Ba3r>MB!j%SYi`oxOVl%hTMLiSbq68T4M4IrVjK`E;;j}?DR~Rp#(Y8XV~~;IHn(f!f*-;xuC8@c`FH3ltz>(9HJplmydmJ^fVI4`w7*Ol!{s1eRX=sZ-pU8n$<hObXZ<?qFU8|~@XN^<V&ycgrZ!LZBOTfv6Kh;p??TotiHuhac!b^!bE3TRTqSXtw8il5NF#$X303wi!rt(K=YRnF+Q7}OkA3d782`dhHpXJYLH)wU1SZf>sI;G&u4exPMKXq83(AL!Qz*}acBUiLJkq(HLcSnUMP!XQFi#}Yf$RtD8j2V`SR~*Ag%G#|1%%r`zs(635~Y`JP-D_S$40`iru<-Io2sVTb%oi5EReHbqlAonq#}#0lMUsTHa}}MmIZ|~$xOyCuziOO7<*XnGJ{*Q-K!uc2)x`G8R)A@#P)cMN<Mtoj$Z#!BeY%`B^ZC&t@-;-342`=z|a3IpiOooJ83OHFR1bhWw=TpqoN-qxD*1t<o4T!?Q@~7QP=ALnAu-*Hm&x&sZPm*YF^e`yLR;%m`12Li?o*QQg6oZtV|d}sO|LJBJp?g8JzMFqYjkWt~l%&dTQVC4`!F|J|LPq@y9#`X0D<=q`uKfjP2vaNh13iwHZmifU1mo3J$5tz7fnhkS2&Lte%8IQSc-;Wf5Iv(&NC}25Qj74ek&rDT_%3C!aS?hGg*MK3dlZ&*hrPTR$T-!KKqVhlwE#p%)a)0uI04GmTY7l|zb||6A(87aS{#@iHOI+Gv%!0)=b(wxC|-2TiAKQ$5b+PAtAca-vMt$=4rBuc&qZd_|zh`OD(|OXJTb)WIgRfC&V~1{|5*f;rAywq>t&l$QLc5RQ~?Q-VHP&B)o@81qUy3n!1$jjlzS*7!Ip38Ek*FvFhZ9tfFWQKE3-M_PcR!0o0H_)k4jxTK5dASf8l&GlWcEGpZ?#G(8-JQ9_F^V{a&QDDR*6f@|>NK%773E)Z!z&q?Ql$(-ebc>dj9KbI5S<Xxh2pBk$Z^+j{kYw+;jb6rV735&%+I%F{a>{eO!>=-U6&RhIGr~h6VB79Q3lLAhCO6rT&It3|lpjSl`UnA7fqBEbYhC07J01DY;R<rd2Kq=i$_Z^*(jN^1`}uBHJmg6a1z@P+2gIX=|124sNI+zi;!xCyK_l3-oh54;A$DaWS2pGIb5+j}kDu@0A{J^89(<hgHpc67kY<nsX1ggJDqugOosp&illy6ud|&#+EN2v86kbJ`xhdG7l+Jc19>zfr5V1}Fq|P<Mc&EK|M3qN$0%kYD900I-OG$qi7$%)E6pajxeyReKSlQ@03QCJZT4lOu4kf5=RRDUHo`(q;*=z~CCO!pQQ3N$btMld(nUooDn%FMVFlBmabrW;=D+-&Y*Mw)|Y&{+!jvxqIxMH|z=9Tm3K<kArTdqfgQ;`;gxt32-zN#2l0m0yiB30>5O*`<d20sgo*!(<>%uP(*4W((?<AqI;^@auJr95#aE}Mz5U*3o}8K$mK$882sfYQUe0*`bP33K1r%LMR9uA|vBq}2QqVyg8foy0Al02o5R9n{3Ab51mQhPu?20T*D=`9TYWyy+Xb`>^K?g3{`{I{aZ3dtki6I0)BXWg1-nR8TS;&@+_0onz)o4A^!H5XJyUgGbR1?q3W%dFjeOZ3AqDT`zReO3BgX5nIS7FH*g}2rFJ~aEg7_@{eJu_3CWZjA(wD2qW@l?hu}VCvcs+CY_*%8FjO}r5V~9C|Kfze8@^R4c);{PtD?qj^|l0d-8p}ss_h1xPmqUgL)|7O+WDrJKw_2_n`5h4S&5YP6`^unv@^U$OgVMXCwmHeHlaFyyJnP=;u7?oe@J(5RyRFCHKJ~VG?4O#5^T#4{9D7Elu`1i!Y{*<$PQ?b{{FHFMmwLeNX0jD<$mjDvn#<x)`3<RF%7CJD5KL*dZ)rUxSuzc=g6c48vJG_WA!ilP_oPKi^0KD+B~;*;2%%OQt~6V*cl?;(T>Y=Vx<PUh9B>oJLA_ZYA~3T|f6>gi3+m7*Qj$0ike#COE1soz5dX0&})uRPXgnmq17F_v!3OtzM6T8#Vz0M9-iyt{pNs{8$xHOUGe_Ei3&0c$xpR%<dNh(UQGR8RlOSxowW2zqtJ~Z-h>W$hESRyPvWXpME)GdvgiEgQd*_Aec{K*(%>WJ?Iz!4!gGg-#*vtGXXwY5jIXOlvqLGxxIy`MgP$*$21EN6cX#J31phXLg&)Ng@P#<5&<xvUEr#vVY}jwJvUm%;H=r-VnBf<+;cLwxY-LOT3O&NKv$<1>~?hs&5Tg@JiY_odZD)>3$#VOTb1#zl%D(ISVJ}c%ToE|`^+Dr0tDw*|NA-=<j`){qfJc3a+7F_bc3?)t~zmKPfg{|&x_#lFPsU;<2_So=s-nPX^PUzn{~>JG2K_-x=CZ;47Zrn-GD;eE_gAIV=607;U4gRK0OSWF@jn!c0|IIQ~tg7-B8#!S1n*aZ!BoJo;e4HF2~Ao#@#M;BeIi#C{im^_3_!hr<PlsM0uD!nzduaU4M2jdmZx~i`%98(N((05Q7631$!Sf=|w~#wsRhVz7Wp~+Hz_-CGWZUY}f5eV!ThE=&qU5mQ+7j&(pwm8|!j;cL@`&r*L7lbGPi-4hlC!B60$y+?VS!Ku!-T{dS-n+CW+kc8g$ab!S@V)5{3qL6=oUa4#VT+XgPMZFpCymiM=pO|I)D&IgCvyL_0U<sOi}Oav>28R=`KxlM6lfS*iTXh126v1TU7`xUdQg4v?B`N#|Ag@Lkh|9v=H6X32c3Y-z;M%EUuMH9C!X`RG~JR_OB=XLt1CJ6JU<9K?q$WN~tJkFfAr~I*k@&2KU$dWV8L}S+ZhZEX1)6C&6HdD=Z+UmC{%|5WCxHnEI$%)X_)Z4GE8F%ys?nZC&Yt@H%8=ef$X7Ru|HvS+z2qiiXGn>l4+Q5wnKV?^m5ISZU0%PCh@NdmT5MgmF5?`BBZDup&z@j!hmeFA`)=Y#)fZh_crT%ouZfu!N0lVa!+3SK9X5T~vQqm`h#{)c*&KX0<ZV<FiRLTqRqBUt+Wf2{b!xjSSuji@^@Q7?%Py}L(`~HfuaO_BA63lu5u0dEFwL-aX?&CkFSa#J2w;Oo2p*&VADNW0({61Wb>0QjWXPWTGYF~z<0R|g<r$iDdq(&0d*&nyP2=G{%_b8q>1#wQx`To9L26PzcJM1YWv!KXIU6*=U!;Bn3YUZ#ro?kBYsn!}I-`)-8mw}f9hgTF5Y*b+k7%`ZHd<@bl#)4?j5js90GCa9*hNz<JXx=o8Ujc;jn6mul;SfjWrzNrxM#=ow<x;f{npEHw3)CL<mIRk|M_SiO2U*p^PCM$N+>Z+g&!Aj}Vyz_{Z4lM#isj+6qo>f$UJA}!*a50mco9I*vZ@ULU;3cJOibLF&s`8DMbUz)swT#1)pDAzM{CJ@!%VnnM$9jO5z3g1M<lYlH!Zbf5FJcRfG-|mYNiSX0S*BG0dGaRms3hK=d~7#L?(rp11quU-_C%*f+C`F<VUl+Bo>c!qeoF<SrJyL>$(wqLsivTVX?SW$;;10ri-l8kWUIe!jFB#UB+UO>WbZ@pinI^G^!d7kHcVXNn6|rWuETdBVPtrytqwkq)Z81W2A@I2f0@Ut<vIDr%!-N3q(o|!pEatkXPyTGeLDmn|Ix%RyB>EM{bD_SK!J@K6T#u<5TKvGJ4Dh!BT!~?(?Neg-svR+^&STizWdc*CY3VV#Tp?CJ>FBiTl_-U9ajR$I>RF>BDuYKXN&aI>%A2G=9{31I3a~N0x$Z1JI+Xl66Loc2UN>c|0yqEGhA<B7Fg}&X5CX9bdNxy4tH0g$&j;4Jk~8jLte)s}>Qb<3xAMp!ri9i^)(a7;Zvp9y&s3p7z$=11(0Ciclj%d$A^DLu~tU#i%f6U>_d1n3=U_Q<I^6vykE4K>1ffTwn6BeV?DAW9{XXaG%gt`ZB|2gmwRy?BVnaL{6-FI50IFF&JWHz*^5{W|;+cpImUob;CGVj)okuD*J`ImtVseix|8Y@5YP<@$%aPt7%k6(?r-orrYMlLJk;=hh6$@7<*>xg_ufIU!Y!dI>Zev!lr?+X?!iu-^U>oIHyznVj8NQ2#@H@rln)Qz764SgoHr}PboqYvXlM@9o5in;eyg2FA)8uHRK~p5?`xN?8UP2^=q+L@1!xGGchV*FJInjIr>lKa~<lefZ?I_ema}hrJS=`TbhoIsZS6z7L|4^5o$U1-gY@xEIHCn55KL=fHit8m$Fj1IDHH@MEH#np~9<n-uJ-K4K8U{t79rt4Qz0W9DDpRBxuuG9FM{<F@bezL&Lvx=Dj$5uN`-#6xO1`@pplpos=YQ@cr&<URshkb*)lLEIZndu?5epUTQh6(%P*QZ0Of^GBE9K<{L=8lU=+1*9KB>(h`95aY526IFT~SiS#I>&+~Mwfgv(jj5IIOBBd~2!o+YwaOe;>YVgA6lUJJhF)pJ=GpijYWVPtw1o=CqT;IpCs`)h^C0(qQiqrOnn~c4oluTLP{B1dBQid-TD=#4N*7vnqr<RI|y37B%z5x?=iYxwiukBR2t#2Yf4t`9f#vM-(>wj1u>`b5P`?^)WcM$kVKz%r+zKsT|kjcOrPiJejE1sO7^hs|W5EBaYkyL1%9|0>8!~|C^EEc%>B&0G*0n|xFL_)wNlp*v1>MYVXr~ORS^x;AJ00dA#$}W;i$YrH7_Y1y^Rg7V(ocBV{%Lyo6K1dmW;6aMy?ElmFSaL7fcs^Yr<=m`Nb-A*GZa>?{$0T-ARm8iM4|Jf{d2(PheP){bwRk>N5nsNXx!9}!jT+wum5Zp9S{IK10)rp`6cP%CWWu3PD3dY_hGc#8Ac>V2B*~0|R!j^5jgi0*0}KERfCNDR0001zsoBjv?y3pTM3xYcQ`+<HL{`=pyB2&1)=ZzA0*EG7*5#87cf^85HzQt2`|wbq2>7b+Pi$5*?*&-3Ck4w!L?d4pD8|j@Fr2t>^N5y0%0N&B5WcT*Jr6t_F{W+Y72=4`x-j}9H)}RtYN9i_5xU|i#k>|cs{|w979h2$wKE3=0}w6j?M#B?uujPPupv+(VaY!2TX;DxrCyD1XXaHpTmy_;>&vi|%;(w%m2=L8R+xoZ*OLSw<>$09`n%TjJw&vsbp9xGwbAPru~lQV@5sVS$xg>3VC(gMg;xR-UPVc{FE)DzrMI%o@*#=*WA6tsF7@+`GvBVuK#PuX8kmWsFt+C1giw^C#>~Ed5#A6H;EAD0Z9plUe>h04Os_^(v+}>26I^-M)1wZO7T{*Q=9~*v5=Y}dlH<q1>U}CUuR4L-A|y}lA}zL#go}pS3n-TY1%eTLIRh$;VCD>>y9AusPXzBzUAPAs5_t`j!`yoX%uGkk>j_d+n=gqRS4-}=!esRfCr27FJedm~biB!s<-?Fn<dPZ6sg@{Q1#35@gf0q&FYDGKz<*DOsghAGx;_dG2l|SP#YV@?Ro@oMfD+skPZu%fZF8*A+d$$f$%B>`g1kMHPeuRW?n2L-bvDLR3dKT|krkY8^YkbdEO|=zx$^bAjE7I5tw$(VpG+OPdGA)A#Fe64P`QEv5vZQ7u%GOcInb3ooU%_MpT=*JTod(VKSXs?zLvH})*wX2^_VnGf?}Ary*t$X2&bch3c-a7fcc2$KP<{4{e0dd!&PSasmU+~QzE3gqs&;$59nxOpeE6qtP>W1Y880E(kke1KBK-RZGkep*WnZWQS#5IAYQh#=p<>Y16As-%Ymak*xI(sm)CS>7jnX9Uo&c1zAt7zj1Fm+GNx5zhig}ZPUQI-f%w~};WBr}VB+uKv6Cq=`z7S34oItue^05q2K4y~PP7q-W{a_Np+Bq_JcI?hX88G5<dYmw-LcR4iJBam77AcEAN;a_{9g~cNfqk{<IG}w;P)An{j(UlD!oJZ@1`n8_MY`OqCADzJh7B^3LlBMzv`QF^+`*_Nc<9svN`j?hdF1Qfpo>igWnK^`^Xlw;om2Z3K|HJgPZ3HE9F}&+z7vi@?aubEs<170%uNK)Bwf$@b~*&ho4Pprj3`WyH7%Tm0j-gevsobf^8AwB_13Y(1G{zX8T-fG-Q(Lmr(%Y|2^}Jv_Z~N645-7ZR4U9pa;)Dpv{^&CPD!X`WoFT0zASHHUhW9FRkCMP4&e+#B*Dlxbd`B1Y=?ISmF&m3I&~B6de@78N_*Bk4B#@wz*QP=C@DF#m)J#5dm?1GbF+#U}T2N3y?(d4yOz5JJ==_(AyaVGy$T1qzHZSBF1o@JCoVn?Vta?({^036Fw1y@0_rxdBtgaLU!iREWs;H5_$O;J59fH*vO--Mi#nFmfeuM8yTBKm{xO$0#Klp9fP5&0)c3szB+CgwS6@j-E$4J7=rCUb)oSrcg`@(Rt;l?B+JRd1t&0_DT~@cw&FlEG(F_+AZ<<{mPkVf=cSQbr%0jR5Qum@C!(4N=^J;QD~09*`7kQ{ndB6Qowsn^r<-VvA4UPw8n0U>IEunK0MNdcUSHgoQ;AIT$3$}Jdb=*x+M5cYic4bifH6kS-WP*@0lF+o4~<P0?Y#T`o`W-?U_1u#_iyq{IpVlx)BIBA*|2!05(VU3C~V?rIWukq`?({*v{1hdJ_kTzCbN=Kk27B#)#58G#+iHzJptZS<&8(Q_ZbXuM&;+qgTG!-{)WGYEcZJLe=rVLQ^<3XH0PGLT*82z)i_vVE+NG({nRs3tXF%GgZ;dV0;(>Qd=yxNgMi17(AeQ&B+4&=LB@q;{Tz)2C^z)QCaNImX)+sCIE*l^9je*ck!$0zjWQa3hn$ho#?uK=fP^MAtqLK!7(5IuY<T)o!M4lZmoznQ#Z%+q*HLfa!QL!2t%Qfyob$)l3;7oaO3+{x`{WlVgXbdCe|XwDdk=*M(0P3jT!gqmq@orIlA}rJ9SUR&oq_mD74EfcK(wO3%V<-qcoYb;*yeU*&W{5=0(5J_9n`)*4#o;2LZrNKBCM<zgEp|AS86RKD=Uo}xu7+!SxiO;EbJ$a3*H_c@Ac8&RFU?tL}p1Kiykw?SmTEKdL2_YS111!hvm@3W($3jmpr%}h9sjREw8bcuMSRvTv2t@mYfKcU>d2Uyt-|4K|gbZpxuLO<%o88)W=Rw8kk$?CAZs&(Q3mnQrV{N^>(<w8?&DwQ}=)PqjYZ?HLTm9($WRTjIJ91YopYO&=(G8)+-2xskTd4DyYjtA9(B-*B9bj_D8UZ234QZKyD5bIh$0}1r_t8K-Rl(_TGgrkdWy7a;nVO0+F)MGZ4Y}L7hHfn|}<X0-Mx^xMLiQNkDD=Wzp=<v@wF8oL`vb!i$tH1dhNXM`kL8K(%}_w{#+dZV;T({(1Sd*BJ~50Syax4ahAuHyz)SYW-*#6wX*I8fq{r-PbRR0ynl#thf@XAIA<$M{2-YsktD*3gz!Xdm|Ae{I^S>+U*K24(S4~Rs9T3ZY+2lG)9igumMbXn+vY{+~n8+7Qxr+|9;7J=Y@fLgvOotzVJ*aY;+RvlAh|vv-UxZotO;bl66m<1(@eZ^oJ@-tLraA+H`iodR~Z7VEdR&q0{|h#}EW@;YuJ9<KAiE1><tgiS%vhuqt6<Z!Gx@x)s24EV)B4!D8tmO8E81iUjXn6?qRd=5jX%(2q=e)Lf_P6G`*$XV8c?unl6fW!H?qXJ>2U>IO8?FjSp2>~nUwaU7M(d+XAtaeHffEZpjpcI53Oe`fn-8ma1;JK~Nw24wcAPZape?{#m^Le-K^cHMimrad!an{SV7MQ$l$m4!&=8XFSybKZ3Rk*Wh~Vro=}aKZp!G=hyCVJKmSthojmc>|I$t|VHHr#Xtr6n4vFW6nU=OV<=3TZ2(}40eZcBPESF7WRl|Gc9iM`4EOns>7~gW~T>+V<v2EbYyS`2$te5@*iGcgp_30LJ%YGS`uZQvltp}Us%Y817K?**Lc51FfmKdR%_|?{n^v@gYX`f(pkc60UwK7Q^2cl!IFs@IS4XHXw<-4W@G?9>=o2cbGw_%r-ZJu>H%(W!C)BHNxk}5^5oGi<_)ptVacr?7cM+|!xe85bA2a-f?1HW&Qw2Z#IC#(a#GB_qrFu-sj*<qKeMI=rK{1vHJp%f(MVk)3QhQuxL64t9s3$<%(?w8U638~P(fZXHLuh>2Kon!7T&^;eOf6AE(2Ixwjmk}Z)DV4SNC^`*1u7YbNc+wD%$oojv3up=MmSi_lpduA5wc;>&CH+<@QF#BB?aJYFRy-6pQ(ZJOVWytb|17vMJhlibd8}-1DB+TP&lYSTa)HSP@cxakIl^QlzE0@Wv_vbW;LOr7_K3`>|M1OcqoeA97_~E?0;Spebsr2IE0>)27*SSS*mr@=o<uu~R3L#kBi+(ALR;Y38=HSaCwBX)Ls@Z^lOf`(ZX{n#aDZK)DM5yirbXuU;r?igKtTJ`$4DU&Mq7(Dh!FQ+cu2fCMfUkmqm6%uImOF17G|3IASO+_>$G1S;QeJPoWsOJ2ivj6xw7I5B0gP>^|1v1Pq01QFf`f~s7DAZ3IQyxmWkx|4TWR#SsVEW(H-+Tq3-L|38~Y)l$s3iySvTch=eboGHb-iLrHZ;NCz$zM1@!6);b@EH|^ebrY3T-CrTIoUgl9vI797P=<U(Da4CZL&`V5krt+cwp~@E=9uHZdnfEtW<;nKbiaH)wrqayH(?wI7)1CR_zlZqe;m9k<v4}XnEOJg2`E6S(Gj_D8~7;2tlovWXI(n!FT&S<Mn*mA}t!SR$h(Kn%|eUy99Jm9`0-yI`X6Rz}5nHaIfa^`5xvpUMjB*TWSl}P1^|wQUTi~LssP2^~jG<RC~cIeg%DoS`EylGV#fOv+S>a#dxTWQ#XP4Hl=t(?$wOADngH5P3j=(fYJb(rPW}q@}>#DPDeqDk6dHti;#qQI)lA7_1)pJbG=qIwx;rnNZ(UaC_@;lDKz#W<bXTO<e~82Ni2%^2v`t^aFRNU$tE**Un3pZ>UM`q1RcB^ILso9i)<;iDEY*$MGSZJG1Ja6Yn%x}5Tt{RRB!(f;~y~ds<juGjNK*(Y?d8F@AGWCNg)atVsPf9r#gNs)RF!b0LCP>2?{z)RI%m9?0Mp9PR~cCU74tB+C?1?yN)ySXLRelg)Md#+hYJqVoNa)iV#~yZ6WfT;+(SllG{g~M)YNw{!RJEwf9{(6-@?VH9LF3#jKGze6|h-l#Y|wYX8~iLt1LHYamnvfY(?~`BVyx>uF~;3p}3Fg+5*p6R5{G?4JTx8m-Q1pVVKA(*Atf80812TIKmY4qaxDlkAzr<a!=proJFw&fU>sD!w4m_=)(sBlp&xpvYI=8=aW&^M-N&^d%snN`JSOv3YR@vkwP~2MZy9VWkM<q!mEdt!Y@+pzX(=a4bFtPO)ribO!3KNBq)KQp!ummLwJuHZ|D<NMf=oK2N^otR!Mby?+`L@KEsa+*E}H32cP;*@Hl!xp=xJv1>PFR`=mzuO%q40D(1p3;`IPo44&V{9UHJW^9V|eZpqx;nhSj-^XY-@hDVBKj=e`*tyYI?QgbIt_(acM>f)NS(ZzwXqmr~l=J=-(BV#*DrS(A!yd&3ePLB8@GDxEgH|9AIXk|LN&^F0W4D_w<!;h3!qB9DVKTkk^qOvTu8xlK5w^m?%+vYsGK7#Bcf=-x5wW@<W7BqfA?QtG{*a%>P1cEX0EV0D3FSl;ZUvm`Lxw4>hh0zIJu+9VnOz=#X{8})rqw7Vs%a?Bvo%!<b}`Fe2Pzi_=ZU^g#OhSJ2BJNxiHBZ7{|zkqV{vZ~>7(8jrp8Katsyt445EWyX*N$!;j{7pi%5beXv<ynv*%g&@Ij83IB)=8XkEpmPFTgW95mTMsOvb;O_)m!LYSH;RSaHPr#XxvzcMEgJtnD0T;<oL9=t)<vaEJ>!GH8ALX<*hm1xP{KPcQEO)dIV9Wcp7BnfVAfT?1_HVQF|OU`aAv{_EYI*!IA&LeOl*cZqL+ZQ#IkwTw9c;+6rV{zwZQpP~6m&>P+fP~h5BVfMpFyYGx$^0Qymk9^`q2b+{y6b|)N5b2bJ9ZIkPjOQWc2NYwb+U~2QoyE2Glu8dnXrGSUefJsm`<&es1~!iV_!IG0$caKm+aPgTu^-ekcnVDl!ev>rVum9z|pj*4khD~!BGR>D89LQy@-OG^&ch!$4hF+)0AYFa}|e{X>v8SU4Yf44sE=l?NE$X75-}S@SS!-;3y2iy5IN@#YIEL{YelUcmAu8^{97UUwSZo8-s!<!p%XpI0IwUh2^eVP}h7(-%4;}Gw+_MTP&)?lOHZsh%!@I0=Y6D95xY-Q+@~XhOUgIO{NX3OFvf$fGQzE@pVne$e@8FVGTab{y+PuVJ<4TQifIQI6#Lcr1MbFu~S)lNoXJUeAX3xKXMs6ktZ9Mzm5Y_+E;d;87lfKs32Pi!dr`7LfGX?R<MUa35xMrFq2+A#UcVXQ)xilimR~1h_SfHZaDA|Ogo3hEQhX0GKBYrVtjAqyh@8PqKe_-`yy+@QQ17dj)}tSd>;XbkH@&y1>Xw4X{CV08t<O>v$2jUr4nc(DSEBqMbRf47T6OurW6Ci%Ii-Nrgt3@^h?0=N^<1+DqMLggQ^&4m6O%+B$xv6Cg2FjmLSOL42qjS81>}}$bdllpo$T}9aB6sf`YuC>tUiL=Joufm4?t;4650hfm>q$5<d8sW<u$AiZ$@q4iq26@aMhkz_xTCMYGPGBjrhR!RDv5aur*^yoaU>C8C%rg?<4qI%X*x<m;wEWJpbTE?*?Jo)5#>?oe!}xJ1zV_mM3C=5OZE`AIDAzS`T!eem2MilLx%h~>eAR>dX^)9vPLbxO`BGDI9`f>k~Ik~K4)cxS`B^I;p@3o;YSp8c;_cDu*YsrI#vB)xHSe4<iSC5QSFWwE!~X9Lc?WCDQ#*zE?#HOs9PxhPFv9=+WU;$2gOp9(GpAay^Ofzo%xp8z-JKP<~JM*x^*-N^wbi}Tu7+WSj+=kX5-)d*G1(J(19wWD}SwablEgWDU7pbRU1uWD~BAa2_qwbQ0x^AA(`HsB)XHUev_!Nc!D+MC(wYK?HhDlLv*jcBd33FR3;pr%LQ>;y5FR*rhehpDUAl`#Q<Uv6bgi_Dz5aJ1Hj<nk5J%b23pq-#wrEZYNf!(kXdah)OBjSSIb;oQ$8kMkUhC(%fPy4eK%a-KeVvuJf}tab}oeXl=GEE1q)mJtHY&4xndQP*1ewIne@m>UJ7cGS9AgZie|E~$YCJVL)mQgdA<>si2J*K3j(cJwvBYbc2@Q^7k{?5=*;^bWRHN52tRguvvP51UIGt{v;Dm9`9S^25YZqhDYm7*tt16I=vRrff(Q1UUzvy;5pPMC<24KBlv%ZwpzPMEVd9gcqT*l=?PwffWPJC&VIZj?25B>lh!r?|$&t5%c!C0Kl4CR&2J_xE+&n<9#xs8*GJ+j$T$KQElS6xuzz2=GKKvKZ$}}hBvbP{Z2az2;`YIN!M<vBzI232|gs&8AbYz(3>T&)q!)lMFtAyC-gPqh+q28-ZnLai}G_@G>vgT6r8EQ%u>^xCa^OwhcjV;jdn&5^bR<8jJM5C$fMa*`nXIfHLLD^QMrip7JzJnS_HJitrA#90~CrG+a{phnn;Q0eF7b<h?M~V`QFg)*SH{Hy5aW(4T{Cao<9GHh*5w5jY#_->QWb^@j=Oc_+<b9ej?L8$mFx6T~FS5e7O~o`bYB+sy|VO+z~=o<9hsFjjY6dkSghNq>T=khsMlurv46QAd#3VKW<*Lu8%^cVDLr|;)=*0vJ&o=#4LmfIZhL)U4C3#1xbU~u+Dgh678HTdtTD8FiVLQef*gv$I$)DeaE{AR^Og)&_`p8cZiy73`jf!3GT*lG(-BUZ-(0d1er!oe}3mixw$++O=M`vV`WkW9}JK>GpH7<h$N#~1W@pJCCV%vfTrK$Dzehq*Ia2TIAIb7{05L)0l5EVI3dpirSLAUdkoMkkw`4aY<a)l<o-oF;A3zgr~;m`<FWDd2;j<xHY;;L)Eg)-oM)V}$sVll`8i?}H$6kI#HPITSRE#_93EnnkSchQtf2MlhN!6QODZlzmunUfD+bgs`?n!2@Gvk?LB2n@pU_LNeCZlsgA|9l>iG1`5zq(WLQZGQSpxLEwvuVlM@rcfQ=OXv_lf<M5pv7j4);6ZS7h7wR}AZ3H0cf<f|lR~@_j2I8a2UYfWCeu(ZAR_w>t6%FJ-izIFs9Oi@6*vQ6B;R)*BnMB-u^MtH41XqtpVVKY*X<e(oq@n>IBGa^z-FUb@3z(Q#bZ0ur`REZJZ_ucHq9j|0_9jy1dJi80)E146xBbG~ZB9RB+KCFd9q)B^`_skt3j8N}G3VUN`#ocw6tbpx%ypPKPB$e{3^xR%>-<648xip$Y!AX^K>h7uC64ElW}E*5~@t%G)Tinrc3{K9dZ+<j5Zfl!yYfuU7hF>XptF%>32K9~!Hu{Nz$ex>{rOXr#k%nryJEY)#ciCXE0b-cR8P&t3KyA8nQ%-oG@f`z;B$halAFIF-&xmxV|UQk+TFh%5x=E!nROBU7k{ACy!3P=frA9X?#?w8Rvijp*M1m9iUEl`>_Lywq8(tJ;B>fJ*xay~8o=qLs-=N0A+l?%g2zXHE16@mvnX&4fdP@`)PmNjb^WII^s7R^2k)gmv6)sMjoRA5IaJZQ&^oz$J?T#BLDb~PXA1WY|9Vg)Y?s=y;c@svnHhxv~Ta}u^_$jQD-7D1t(jw!9I>0z3~x2SMtTg6_N6c@~h4ngZ`qzOeO3iw09HwS~j=x|tNfu5iX+eiDSFBqIjk|*P%j9d7r$BvGcf-4Vh!WhGjR%vr3Z>uyw4oqw_(n=NGrzKX{wIh@T#uk;rPNvM4SguVkNGmKQ*48B)cA}fzOw~wA7exTpePa%XjS;MgN2aVG3(E6{dWX$Jvc`rPt@5k671YCCnr#^)*58_;`P<n?dg;k_%!+h;AycdjV6CN2)b14nhLc@EmWCK3)7_LV`Rf9-h_^EA4K3;}6Ik4|OaF!kwe6KbxNjnxRm{(@-Scy?I4K~vXWd{zisD$~2=lE-fjESqT>Qd6doAs?Bz4!eazSg&ZTWxGkJQM*Y^x^>pprQP6o3%7N{Yo)`_3$;=g9f2SIGaSq@2MMn2Rk?{Nu*GUDwTMYnSjeZ7IHMn9Z5P!5LYTDdct05_YGV10dMe_#~n0pyy@_^d^~V5_|=|UAmXyc~mr1#!Do5-k1aQtg1l3@Xv71Al|p0)W!Kze1j$NVEI&sLG1MM(hi<D6|{cd&2<#m{__j?Dnu61G-$iQvjsw4ayo*ZVl4C3!tS&Zzn)`-x9<))M5S+j!&C{?-<PTlC)q{OAS^sv8_SqrqMZ0>UIClEFZA`&$y(Q{vbqJC4^)0_UU~f#Lyp$9;mk|heO@L>LnKFq)GhI_+41YO@dSw`Pn0Hxq|14#!b^dOvQJM%UFdQmrd(YX|2+|!;c+$#L>4bAkC0OGgt*8-iLvLIsl`HW3Jw~l`We#P5@u=_&O#c`T-SQ6#@AHDuF?tIo2?6AB9@hSZK=>JM->uOV)DIo3=K+uKa~G{C{yygtX<*NTQO>p(h|rndAp#F>Z-e04{J{4y4rf-M=n;&YL97y9dl>D!3_y>h0W-=xE|bmMZk--3?vQ~Cwp}b21@>K=v<Nni=w6;gv|W=Rn(JU#fQIv;arnf!1^A4=cNP5#@1ieTTV7&^oE=B68W)ESJ<)p((p$jLL8f0i)ZpZ+sZUrKHDp?`6p$Ql#dQ#^uJ%@FKTX8En@ZB_gAY;WK$_U)#sq`>9F?DClrA13yF#0{iUwgfGr2)Z|8$YU`&)XB2vpG2f(;ubvFiP6ll59mA-$J06)aHge3&jO1v}Fet#F$c9P=+Lm?XDp#T&J)ZLE+Xa5)qB3XjJG8$C79dV~wu$ux?9xtWRQf}=?hgp!IrQ6yldpecYxz+aFR<6h^l<+7MQQN=-fgJV8)N@S4nwi^l9cBE>V@_|Ytg1LQq~^JAx>nm)o8v@7WS!WJCIXtItv$bx^+1PQ=HysX2Er?g1;qzN1_nMz0fN?Cz3rNj`ge6%C!}aZJbm(RwnW0`$BgHs>3ogIR?n7|8+V{9`kFWRtuji)l9+R};rDM{nq^$xsRpgDA?fB>ZLBXuP9T<>f{K9myoKQVsG$kDXD&@q$dL%t^CVB(&$`Q*O`||%-!$=w5hOaewHWu0CWUGie;;2M<0@#w*#6w;Uy0Bu#Q-^W^}G8yEvrq%Z_=u*=85!3rx$qqC`0+AoEJ&nI8iZ${(IVz2lA=R3wj4(IVF~-KktR`Hj8jGE)pY|X7N&&giNiLYp}KcQ85-}9qlHXg{e_MaC54_3!oD<bqZU={QJLJS*cVO!MFkt7Y8KNol>LdrAE8!SGxLe>_p&PK`NX*RAkD8Qn`X90E$2|GCjan&}wKWq2gK{0QYi68aYJ|iib+G!{h?qon4q1nhqBm0uu~$sB|O+fJMT+0MU06av6xfFYp(fUFeO!ls`^=k2&q_1j)h&)`#UuK5CNU1dcoLRZ}x+xW#*yqj~Yfu-8M*zP3iq^pCFsb>V%+X<fLrta=S~?p6W;BP8d1v$N#KS53U%9!e7CMEwc7=&8S8Q|{c*9Yj)tafjOsA9}~qE5E(k0Le2BUoRqAKDgYtK#cJ)0*qO(ERc!xw7t`I00#zqL*>B0Lc$Qb`L74rDf(={6R2{^H|h_GOPP>{O^iz1L=q-j4f+fFTrsJzXqyQt6|uOBj~ARj*#^-d+a1mcJycdSqOvIN(i*L#nNm+M0o8%vFIZB8Da1s>UvjG%aIb$vcczOJ?j0D~Wh4w^$HR|(RC@f|mBi$Hy%ylXW7OG?J8cl4i^4?h&88u)&u9<r>1r<mbH2=-sM!SUZfK`&!w$-L9=T4$2Av`Jk)@cj0OG~zM_^0KH0sP*LdB^mg&yvg^GjL-GUshe7Q&3R@#crXG2WkaveH<asEx}2JioYQkSEqG?HZJRJ4q!KCtRC)MfR(ypL<Ai;i?Ewq3mFv(<jhRTEz&}Zvz0YeH?PI&6Hdk33awG->6yLXcx%#$ohP(x0eG{%Pg-WiL&jwOVG%!uei%oEBr^%uHh{HJWPSO6Ws$H3s{by9msgY%qpx8Hg!_ik%(!{60h8!GCNCpPKF13S3*;O3Dz5K176?x(p>YClT09w1n1krYRKE0UU<<g48Gn{jD7#;v9ZRU=bfM>a<F5gI`m?fCKhnsJUd$(LLr$H$~l3k=Y}m1<zK0K(9bMq6ABLh$2%cdWj<}hrW?9sWMXTDna)QY^=<-Dmeai_Z4oZXlrm&rR7<b9{BG5-A}@%<BbK~J+6BYQu7jCal=qhrY)685a?s}y!_o^fP6cwBWALhs0LaG;rmpS7D=;8qw657_>{a(_#u1MH-4G_1a@FxHEXZb7-)F*!&HidTBpo2NM%J;+id~arLso@&6Rs7jKWxy9ztdF*nCIaga&G9BLuPg#5djPsx=!ORDgv4JYjZ&=-*7bU^5)G5a`03dVXZHivV80=s3yqQ>g7bnhSq1Ds&bS+*t}RrKOoW9tlRL*LO8V8oNNT!rvQ1Jzp2phv5b#W_zIn*T7a0nB`AJ3!{No!`J!-R#j`cm?%bprc8s=@v{US%G=F|fQV!kHVYnEv&Ec_8FD&T;m@MyFo4q33D##`jW*btMo95M=SIJr3g*O}VzsXf)zzSucR%4B1$h*SEzR9QLxDau`&r7?Vwbu(;y@UGmRkNTW-(*1YC_e(+FXp38LUw&xh%yv=lUfO4bY2cQ*eJtRV^1a}D;{`kpQD{k_Tr)=7YIQ-o&l}j040b8sNT<Y*^1{oHvqS%n7+Ww1<wUGH6O?I@o@yiLIz+JIyn^7+3M*jtp^vBu+q@xnqvw03a0zp&!ZIG4B-+s(7Ji41krK7y#xp(^Nzn;Ma1}5On@N}JMv42Ng#(c)?7j2v=l|+YI0h`__A3FwH2|uyclzOG5~XCiJr(uC@nq4%Mb}AFaa+upRUYzz7K#3<z65?BG$M?w@o#k-3caTB@DtRn5o{=WKk3B(*G_&KOW(d_(ML{4pQI+FLTmd(*YGK#kq$s=zH7_*%t=rj0#nK$lrMT%%1fiJ3@n2s$aCqUB%E54d%3szmg<b(yfhf#Hcc;>KhG~_z;29&S&+G#!rARK4g}KwO8X>dh&{wC{$g%g1LfF@h^^O)59D-2_g1d)@5g+@#n~X?_AB@V(GM3PRXZUTSmcZGQO0qEm5wC2l9kMwJIdq=&f@_?Yd<RVz=M+?fob9x$a5$^2n+YtOf?zw=*3(1SF35)?IN1-P%q}nRzYO7dm2B*7WWBQYHbUSqyIoZaqN|N$;19t9aj^36J7tnM;UYOVaM99`?ZJrEE{-=}=34wd@!GI8|;-I4R!sR;NK=6D<wclu&H4U>h&prB3M6vobwZt;|MlT%DC}P!6Z6d-NUo&c=ulIAVUnx5STHN9xn$ZA(Z`HG61>qCz?$7d!ln9_l|<*hmN?^mG$A6$0NMa6g=8L#YT)kd*uKaR|B}62u?r>Jh5XU2W46G6r875#XCrES>YXw1UKULR3^6Z7mqc)=CJ;p`-aFoZ!%eNS=MzUhRVln=OFr!G5*J)3%^(n~)Nz5^!iu)h<4s$`~~-u*!(wbI;2e*v+EP%$px`X;IYL)&MClLx|aLjb54IK<wZ5rmN6ES^D}Ga;xh4lY{IyF|@x>s<)P4%7`!8N|gh)R8;N>$wI=Xz{2*(oD>WK!RO7Hu!@9r^R=s55pz5DK0KxL%hpDS*jknmGM^ko#fdoDFX7{h6gWEfD}4#@(x^u$Nw4plJMtsy7a@RMX}{y-0ImTeNFw04&(4=?UV~cGq@%|*z*5ptMp*gej`ci*Gz#Gx0{yGMg#u7RJ0|d`G89X~DFVd^{XO4DVO=4RDLXih2js)Oj>R70yVN=izth3YtD7y&k*FgR&&4XQLRR~DTp5ZbADt!$XtC$}3mcorWhm>!G(_;+nIS(^LkxOggUp`04DqG+ev%Mj;QRqxYJ~r&l8tT`G#Y|{ZLDF#t^hRTB}MvBIXrAV#3aCSlmMIKFIM2QaQ!Apn{2h4Ojh`2&-@#zRuc`$K?R`=&SM3!L|8(nnukSfNisGjJF@sLLsKK=<T^~>?PQRz%IU(2F(+tFvCb!+g=M5uu$sJ!Zk~sH;q^xcvn48OyEyZQ2oWbQ30Xz-k)R969*f;~Aw4Wk&3y?2uoLhlNpiL7e-`-Lfbn`iw}sWwy3Rd!CG)dWXCqf=n0Ar%5_k&77A=+QV#E?gYy$)RY}=}{G~Vf5o!yud9+=JzTrYMpRtZm-C=G}47uDF^4NTW!UP5L~-p3hwA{q6`QhKp(L3KROU)68K!lOOwII@22t>Vj&<c5!hk*rHVQ-kFQ5ZhFpom!19>ISXdkPWfS=<Z)ZJOyls4s5nMTs8VF-WpN3zk}^V2SfzKE{4%WZwpyNwg-5QsMRV(S+EW(;p0&&?*FiIbS=SJ(o!+JKwn;+@Lm@NdZA`7CAil&A&go!_*e{n)!b3yfopUF299u7);*LodVim4K*o}98=DG-<&{Yi;UlL}AlksH#0f{z-p&egaFU1Vh&rR8=i=7h+b79R65I0$Pskz3T>}y#)S`$PwLK3t@%USe=cX=CHwx??N5~T<dhsaS2>y;zCpFyRuPpX0tHGFGCD?Y3bYv9!j~X&L14}zU5GM|y@I<6Wo5*YA@HEU|B$lEvoYAmlg3BJTZYddv2JYxC>$}j7r8r_CGQ&`axf5F*Mew(R1Y>P53gvO1b+}AR*p1|&CN<!%U`6?muI?BYH4YY)3!wh6A%YK5s`pK{%C^K%!gLdz=ybTHJB-pZ*~VeL3iAR)9P~JLMcW@n`YClhNJzLmmU(UZ0<skEzcSDxR3X4Dq7ymQUe+2)dLrYhulJLug^+<e$oo}yftbYPZ9d%PC3L9PGcKo(A}(9~a?brbdsoXeIid6qdC4YRRe%Jr-i2#Sx_Ol@BcjOnd~k(ne5&mv78{rmMo*)JK3|V_I|M?4<PJtXsxw+P8Udqs+2s~=H5k!NQO&tjNd<xw{uq{`Wa@^!ae;wi#Od0yL6F5zzSPb*oqO=)9Uzn5WH5JdEsAj!B6ku<#Ob~ek{Z|}z~icO`s>`#Paz>cA1xv%7ews|B+?(4mQ|^9-vJgEP$%reei)bJ+);K-M1@y|8>rI~K~Dz98_GA9LMX$nmt4?S9LtL?MN$gW{ya?91o+ydt6heS*`XsqOG`(!cRo;;tZ1_H3FlH7LmiCkhv<57LwYR?#8luc+?pFJL}Qp?tO`Lot#d}DC6d_5#|jZvMBMbI^iKYS927F}uGj7yIi@ETj}p`fk7sk8?(m?2epvEYB<HyK?*edYuCJVo>)WO|-^9tDXhj);Tez;D#aiZoUrw6J=!l!kOcNKcE^WBOw98qA{h6zhdq*IOzZQ5(D8Aa|H*&l#lOlPnrhZza?Si(#5LfQ-uKbH-lnc9qgIUlbwg8KGw3zzsI=#@pWFG1cZzsw#eZZ_=WI_a>;pQc5FoP1MG+m|z3!88=v<lhQ04Gm^;*HBRW#YL`WXY`J{I4)VjKXxJb3(No`dO>XU-92D^Uz(~w9$4X@u@Nt?eWSaB`fa9$S4$KzL~g`0=?a(pHpkY!hKN~Dl#t6ZY7>+>1gC$O057|i^>gP5w&2I7*{t9!bM+PI>vH&SWcDntBVasxb*yU6D*x930}HVDYIrd4wJ4CF{2##mmIN7=UTSN1B<QW?(huYL?wx&E-Cp%a4G@QES~jko~cPFe)u#$D=IQ$X9o8YKv={{yy*5~HU}Y?NU)c~A#^MgO&Rt_FG6j5;_oHLsn;Ah1zLy6^W+CP=|vm2O%gnMbFkrNN-z19|J%*)ETr@+^`50n`{;L?N^xlL$Hi+3!wu}n*M<(qq^$eMQ&s&n(KNDV2?I!<xqPb9Bks}CejKQ_FOR~J^$HH66%phK=|NJ(2SHI9y;i!I%X#9<Dn2`LV49d_N%{o~8Vln_YRFp3C)dM(>p3ckEWVot)8140Spx1^jxgCi;6^*Xfw9-EDXu2%<Dm+cQS|7U`HUwGQdOsomf<PTR~7`g#PH9`GZH(MWgutwf$vUydcU^5LU0*er17c#9?sbkPmomk<4#fsF>)}z5@b*(LY|p$JRxYeRF5<zeZzG56=}<b*xc>VO6o$sd9`5V8XvK%Iuuw#h0(^jCP)t`Ml0A>sGdwWdcTox`<%I8nv|t#B0%t>RO=7_R|av0Ror2|9KfO}2i7sn)Q;XPy#_0Sv@#JL&^`OQE20~%Vg|+aN3+;>uyz5kcx<!t%$~-xb#3}W&rBIC@wCK~LF+ZNtrN3Ms04sYrd!eG?zCeupVa4Or5?@<pnwSCag|1RApF2SR0U&!ie6A}xI?n&8RZ$PQ7foQF<@+-X@<pv7HSse;Fof>L9HH)aD256zNN-ro^4!o<#Eu?<TxgK{8yH|L&87v#z`KGoT&Ki@76B$IPHIdH^mA>Hk9+(4|n`Zo8y>`6yV5GPg5+2md|=Uje@~em6*DJ(0}K%e=u4_zzY^lIL%MvZC?T$NAAWR7>seVzIE9p8PVLK>+#h$7;S0D<7nh8(G9M`w?8a&J4ggafnsN6h*&`72!!r*)tzR=W$BU)fs`&vIa35S-C%A2d3aPG@b*3ZQ9HGLo$$wm>B&~3MN{@U4DP8wT{F;|ZRP}?N6M<j{oFP=s4;8|DC^lg7gEYZz$EIU9@W-A#!x^%LbOUm2rhpAs^&DMn2J*<_2Z=wj`b?2W%+Hwm^%H}nSb{UD_hzAkK+^%u4n52*>kAx25x6}NLd#i+C0Y?+&BirWq_mw-W~)>biFq}WZ*A3)<i=y;3k=+zFVKqTT%YtGYB;Amw1=C!ocrtyA<gDR~s!togsnjQUZ#R&ILdkLFl*bgdK0jP9o={gv;kL1pbLDXPw6&G+_<wQpO|W&CcW~JQqI`u!@kA?1?4)=~R3M#OJs^R!8A67CE0EdgsK~e6q`9Yul10XqqJx_rcC^rX*SiF~x>EGqTE9Wb-%`8ha1!i@idATZ0VjtM>KPq<><PDR?D5P|^!aA!2v1afD^p4@n`H*ZyAo5p#s*?r8Vjqy$-uzY;XUKpZ0kqO!?AzcvJ75<;jtcLE?$9=!S*ARm(1fjiEsdY^V2Afjd*9YRFNV#ddw;j&tg(iC7;Jz78z5YF72n|Q1cs1y9Oc96JpdJd*5Bb||XNF44C+2aGlr@$y`PHnw%um~?_&NU*<Suavi{eiWAjG2+*c8R0Tlz8jdDOF0?6jqb)XqjU`_LTldFll$&=CXf;Ugx|sS4l6GeWYM<RjbEkf+Vx^S1f+43(_6qia#y2rcTb8!VqF4ZPqMjGzG?cQ776HIU{CIZu6`Gv1FF4!5mzNaYJz$h>RX5JCOr6{uu+P(3Kh8{(?Jw#J%!V+$#Gx5B>D10Q>W-;y!IzafaR<u2s_7-M%G`8Z^qX$zRoyDzjupR2E;l`;<1HHSskShL_7M<0T2EE<v#>h<6kYy0PwEsKA0xmmtXXe6zpW$++oNHedHrHk)w@>n_EI(B0IW;ly`py!(oRfc#(j_&fvhl~E>hjm|#6Yh6u%08k=%GO87g@X9;Jxvl_AO>7&)<+7?-y+)(+Z!HQ~M7p5-Ct+AmvjQUetT!#5cMu-k<blb7pTu~mftKwn>=f@i>?~@+VvuH%y0M{rlY{W0%dH!hk69*WI*%pKKtWt0E5&e$nPZUY7hAC#$41B3Uz6o!tEOVc4o-j|M0rs3FTD4dhUZv56n3~V0atEnigEL@_PQlkxO7N5P?|>U6yr{yqW08X`<ylZCrWn`SP^>7iB&V!kEyNR=_eu^g`VB4BCASrkcez<o;Q@)6#{~~O6B{!O;gj&6(fzg+r#ql(h(1%vzuOtEUrr*MefvYd~K9WwsybCv2d200eIFqTm~d&DDKAzPB8oig<k|Rs^<1&iSRL4y_(Bs>ut27SCRNn@Dl79k(3T7sgTLmPz>KHQu4R~SjXxQcl3JS6koW2>{pwXQ4k}7|6vx!!AxXwI-4gY_}nRRKpls0O&`DA2b;(Y`e?%TLo&rz0HXko%~F0TT;}Dn4}e+Lms*Q%Q3jxW6G^U7qjibOCv(~{*iFfT_IM9;R0q@QYC7%D@SmHawa^cwl4EN+yZM%%Kh7)%wn=AT6VJW$+MnanDZpyI5*nS`s!|qT0ekimYy7c{LN-~_*2EP<RVH5*iW18h1v|uac_mVC<#iG?`_3s>txero8Dv2SYtD^xsEu&l^GdtC!F}xDfhU&*4!<U*WOUl34igD@?u`k~|1Pxvu-qrl`bN~m!~O9~JE$Oo?M1MNjIqt7WtW26wYuluE1akJF#{MVr2(xBABjXftI#~wOcOsLKFO-9L)|JP89#lHL`3((9<4L!r6~m{Epl;^g(B~b)s-31mv4{Ake{wH4OtwS`q4ZAaOuj;yow@gzOjTpm0N<r?usyEtiaR4+$FBMky?0h!~sHd=$-+VyMus)O(Y*BoI4>nx?N-^+a}I6x>9oe2N~z@y<XmkWPcBRfdcn8)r+0R%caVMFhG#=MwGKc$fEq6hGrH064nUa-^3uUxTOHj4oL!hWBNM!cOH5TGpa6uK8@{cuAzSJ8yR^{Q)AO#XR|CfV6=t{3Tjr(bSgIn^$m<<-_61wU^8Q<qWPDhF2G2w)>u#rJC(evC3gH$(X5tOvGIz9TeD31_w%9whm*{7kaGN$nLFKUxLyWZCGoAnsKc8A6~uL#6yq$>qa;0cS52@gRg}_TWfv)v=@Z@gw$0mwV<;J-Qm4b5Uu}Y-JYMR*04Y@cM6cdZ1Oe6u5>~$Asj8=+rvV9H@c&@FTpdkKae@23SVDxJZFb%iaC^(qF%MWw^S0;IfDjs6$B;Z){f6j=g@{VkXa}WJFk5@Om6NWu*U){yQp)ZW{K;04^^_NHoE;;e0e!10Xp_)%9#TO&Q<NJjT5uSe;08cT3+rA+wh0X95yz2LHH?fzh|}Uenaytj^aHE!M)(>F3h~Y+yV^HXz@KK0-Zimm2^E23$wvXATb&Tfqs5A0L853l>C{|1r4~u#hz#kEu%UQ-WiEjlu;E0E215xVM-`S}ku%M*^ZP;2`~e-@ul9qQVqnCzCOIxL$H^|XI%a9y>6UB^vT;r1i)FQ=tl;SQmo_{#LLVM>xKl*~v<B?FJNHF^gl0$s&W_B7;-A(COVkyL@Bkd@7)F3%YWU~M0Zs>6cwXv=#DQa_tLt(6N}bF8e%cmOJ%Dpj%211`?0g0R7k>YZx>fRG-K60?0vAY8tH(5I+wBbJquS1fNvt7(MsRkuqRh2ed_dlqX`F7*|4rej4}`c4E?sb|g~$+4Hc?+bU!*!lyskYbLaMwm??+*`RI52t+zwExhT=dr(mT>hyQ<TCM^^H(krd*<#7xBA-H9oAPM?}z7j=Bh?|D)d%qGYET>o%#Uld_`Hz9;r@qDE;ATHcRBD-EMU~YOds$v!Bw*$ze=Ps9)U;#YhACidx7Dq!}D%urL)Z%Q`7O{!Br>M6@86s4+4;~vW{Rn~f)TodNdiTz;UHRb^I6p~h=#7zMu^xh@wI}!XTaa;pE<7HTINQBsT;jfj2;n4N<}<Z$^n_vJkm5g4WhLDGlOk)|`Yy#&jM{SP1(0hymj&Lq<$w^>Vw=Wv0^3mQPT?&wCHvFN6X+QqYi!AZbpupDJ3m>xe`<ut4Q%)V8kRg8L=bP=8~^|S0IZBQ)>K&e%*E5NbC#f)56|v*f6eS=w<x?0tNHCp(hK$J>f;E?WAcoaM9L&nW)n)%5xmP206+x*4yXa40geF?37j1sAPh4KyvW<YzPDE}%54n<3gOhht}ne8ZhMFj^V0jl^$m&|9G3`dtL<Gf_UzH6RPW1fRPr5Wq6{|l==Y#Pe!Y2Zr#4lTvB9u*Bavv7g>F_iwBAIN9ojsvMf`PL7*V8AF$SX<Rn>4Z>tVq-WIE_`&qp^t9bCDjXmixG)zD|o2%8pc0=<SqnU;G3-?G58JmvGF62V0T7#P$}kBRCC*D_KQo7jXRg+aqiFc}4uxgQHgv0<-kMsq&8&o((6&30n7=>ai!cNwrcY++b-RR<yFa_K3N9;Jd*-cxtGNMtf@Hx|3P+!HfLQ{ytFj3x7aPTG?aWgMS~Wl|Yu9l=EJ^T9TnnC^AfoC<&Ug6QQo#jx{=rnahYAywf(H7N^87tf`O-V|HswkJh;HmLF_g((-Mb>;@0SlYs%IiY0iMxQ!AC=eF+=z?+}oW(*}#!=;bXiJy5oXff?X-ZMpC7YMkAZYHKTxfb-7DZv?GND@6UfUYZC0QDdhNA;)xSpE}p=m&FGnotqm2DIV)Pyb=$Hb;;gxL-M@9=fJ{=G}mC2bR{>6x3y5gIt=hjP=W0A|TAr3fxrjZ!~CICYVFbgMgZ8TqUD5+mGuFZ{|?cJyq6>#O<mYrD*Dszwtvp)Yj+@kLZ_O9Mbuv_A2R&jXmI<dKE4H-5d6eM5Pw+NceE65lv=bhN%dx*lDJ4O+d)zrEUcGE{b~2hd4jAt;RCD2NCaY)9On_~`JzmEe_&-Oq7<rSVs`2bU1b5vSo`V0v_Ih7q|@KBrRJY$WGatM(ylRw~QU<dn_(C6T~u!}L(<z+hK!!3Bzi0jAcHi)`E_he#c}u8!J3R_iT!@I~p9WM9LEtY9zQzxECwewuDBX>(yBDyNFZ&sy0;*n~4c1ZG+0Wp!|FVjnaODAMLSH$C>^*fpR57%Q~R(#?m3pb4U>`f-VNIncIk+qONO?YwP$+ukNec6{%Bn-dHLI)>lJRc^0XN(rK5^}R@gaP|Bnx*Z`V+Je&gl}K@4^0+D`)5ZfNR?#=k2Dzr*5(8tBl4nS|@ro;ZB*_OU$%A6PUpt(VzZ7ZI5xZp!o+*s+saVY{Q-`kqr1Q(yzYcx5)nzpKUh$ePaj5uE;ZMRL;^(i}4;9XXU+nhg80Ga^(iO+o`0nqTbSCBfxs<Q7uA+HVT>PK2(@~!`SgyYJ<RX5Moh8wvmrR5?2>CS3jfzba5|hFsghHZQA&NZ`<Eu`S@=gII3yKg7P?oLStwgS7m8+ze<CIyvmDxVz=n*0R)VXz6M41(CLhLGAy8i~{)pJ1xC-^&)uqs5jah>~m%gF)g<9m>7j?lkMy1PROIZ6nT{vMLo1j_csih}0@1fuf@wd@-ako3p?>jC%k@5edD=+<Fe86%|Ko!U^A{#Wpot8GyAmmWeQe}s~sOYAFw>lDapyGMABb8$oO?cD}+=A66hG3S&4W2Y0JVZVGBC%U61X!!?qP{9lS^!?`C0tOcmW>_G*di-bU&(xqhKiC(Rq2;t_>KUq$`?ZCNgaA=cPO{pE(>aLtTlZ(txEU4*zkfTO%&nEJNB1m~`nzr+5fr`zgB8B=#}G55Xk{1%x`aV-83M5X+z5~fuxT6_Hi~DWHo8ejJ39}?*W0w5DbKRZKg+UA!%NxFxhs?ggTYWPEHgJcCgR*sIE4QlUq628bp*MxM;e@n43LiZH6bNUF-8&1H%Cnk2L(m}K_DQ-6xIg+JqhD-Ma|02Csy4XwKr)Hmod|qI`(B%mO-+aMJ`bStp-1DRSoh_@}Ht4(JqStb*AZI(HPqWfi^L<-CanV6SJZd6GkHFnGbXfB4x8zl6`TzuU^&^Jrl_#i6gxS^fE=1d3iWW9*wXG2g_ogRO*u?)Tnw#ls28{u;<GU9-jS}lf#){MHa*Xw0Nuwt7EyWDPf_!`yRcZNW;NMSYV(JiU5c|F0Sk9JkSGO5VhOHy6yEk_dt%TjulXcYOh|#d!G-eFi0phv~S3uA~5$03w_JFE<p%}(#e%a6U)Pv=NPH#x#rOTz)cN}jR*cFYM_LA5^6Nm#oO&{78RK~PRfKog0Yz&vMz#f1oup63qg9i9f3ePLMa%SM257m^0Pw%l}^t`I~rK3Zq&N4U}vaOvMTZL{b2SVA$Jy`HmDSum*ofugD?OP79tNw<I#9H9uKn^5&HoIAx9Du90-`j&B5|8FvZ~z2035}0tG~XU@*`S09#bqQdTh&7(yEO>O<@E+qW=_+u31=OqXqW!VU&UdR;r1G|i-#A97DPUdn3+ASzeV<in~`qd^Fbn)t7OHa(-1Q#P&w&^GRXJZ^J(r}L*J?bCCLwH53$hJ9ag&}Ivfe@c*~iTF2q(zi0n{~||^mO>zT@jbW@!p@W#$tRmWAJ3y~O&DK8M^?nMB!1ohZgBn<nnWlw>w%LqW>od$k5Ap{e@%qMTUf>ch&hK6O%%_=?GTG$9h^ytZdUb{x(3kcE@M5PiO4@dxBhqM8M*Q-zD|cwYf<u8Z$>?E#-Sr+fEbluZ&-Zq>yo8s)YNpPS-ZUewOMHR3Oh30V;AdiZW51P5_xwVJ+*IQkv`N!+QY($E2pHLgLi2J)WDAI?ez-+fJV9vAtjr|ZEo%V1NcV^fO9En1k+emk3RBbH(IhWEg5&5ibSBXGqiMg#GjDr!cbcSVownQU9a;%(G&ACv9EjtehQdFrPu+}G*|w>Yl%RmZDR56J%};%$qgAZw#12E;LqwbpnJ>5L|`?r@-KEUoH!OehVF+zc`jbF4h7&p4OABIxdH&*|GHVaKv2I8me0#LAPRJU$}zG4#Vmpl>y!Y{Sn@lSipZzzt@7}ns?y0zQS(f!51VeL+ZMrQ0voaes4v<|MY~UWI?IxaNKrF@SVMd$7Ni{!KFFS%+Fgy17Cfey((Id=>!whgUE47>c*9_E2?zFSp^U`CEKiK9J1!~}nPt>wIqvTTu*E~=5b8;YTk5%TDhMuOVfUS-!J9(2aHlm(Y!wEfM;u7oQnBfAX$6CvsSB(sGR-17k`StCF>_m8>)AOG*+AdG1`=yRBn1id7|byxA5SV^RGefS5}gJrofbvy3XAfAcZHe2x}8qUc=mWHtz3{5U44sbnd@SJUk(ZX`J9J#Q`vv<f4DL^De)uli*nh`@n_JY(JXGy`~R1w*B=0xJMz)&e&&}g-@9<st{>C8Y@@<InVdtw!rQ})GfPIq!wj1b;|4awt`?S4&0-Y-+b%Q<7_47K;sh78@EI-uYq-iYG-`WYhhO9hkr<Jq7#8Ff8xWH5tV6}kmrVa^B&D~r8-_1&7@?XDVceUP$VW|&d8;lqlhGSKW`C;=duR4g07ZVZrCt*BUh?hD+}s`)R>fdW*-wYwu#Vzc15poJXVG1K+f|7KF=dry_L^|%6`dAbhg&KxD;?G`-0ma<83;PS5Y9)mYu;Qh%I=92P!|uU>hmBzSv?d%p=<$P5cer46=|9>U=J}cNs#YSS~ganxHZM{MI?}m`y~-89Z@jH)}-3`z*Y)GP8W9+Gtt7$f4UYNI`YZBo}!^$476ouCI;1#8zf>YRx>%gDJ?@hoJniC%M5aIp#NE{cdK!B^>G#JqahcU(XHrS$P?f3cNRWJP{9?7l1C^*Nku0yaL$^`$I?-lVb%BUJ!!IUSo&I=5M}c6>ouhd-GRzEmRN|Oov|SHBuNw0Zvn^_qnJiLL|7F}fxVHa@EwF2-OG-*!ZHwTqHfssTcne5ZQIiZ`>nqQ9%s$51n7B$N;k1x%ZK)Vmvj{ISxI1wXP?z&Lu(aNw=9tO#n5K$H0cmHvMpEdA`r<u_CD?5`~T_MJM&5*!>_R$9R&6K`^0#d9NtItS=Q2SnwSw7Y8H0=T7MMV^JZbUtDvNx?;<peCcCydUMRo$!pQ|kUbyH#y`I$&d#C*`FQm-G=7kI!6~rW2*(CGAIxwMn;cuK=F9iEefT3ug#*3RB%64DM0{I&I|L-HTHSQ!t!CIastsp!C<Y|tDcM_0cbrZzvzyEK7hzx*V7fKN0R4e*Rg6NyN1QEKK1wpbR7exq{x>y4f-UU$Vc9STGdDV{@Mxv}`5x7IOs{$i$f@MOyIb}jzG>$>R-3Z`{_WIm6WkPJzhSILMm=L)qCd8U52O_3T-GR8B_(3GRh+yTTluqiB`b3;&GyTewnjwe?$P^4={>O||t|)$q@#H$<22rjLs4wqWq_<fJ3S#BIB#0L%k*Ou_T(^+cpkoc9j<y1grRgG!UCS&Qjv68%3}T$)x}k?bJfH2~!84zW7b51p59p&?m~bYKcFa6b#@%%S7e{AkH5c0Ol^41J!Lcm6Dsv9DhQVRs9m=Vw>@tHDF!VE|qIDheBs0_^i0Tp|Sc5fm7P_v0wo5E-cpxG+LxY*C_N*Uq45zsW2gz)0M_r19-yosq(B#oBx9v1MsR61g_q&O)MV=Yh;jM-djds0p`$>`%KD1fs0iMVq!2+!YN)HL+SYBt+335*Mo5Fv+xI!+p9QkdwnLvmE(2gJVo=}v7OmT@2uRJ%4C~<5FGJ3U;<=c1&L5vUA>ij<)YIM#^j@PMA_$gqBql5l~z-1gv57yLhr7Py1cUo>A405hPJxq<P#E9sze@JKnd-64;4Ru6^4=30jMtjk~@mh!+O2q(gNp!L+BdMXLIQauw)Nw%+MEiH3{Ve$pmpql~@{znuPYNt^(olxfSsaHTWnep-dQ`6P$el8Adu>S;7<ijde*)AUhstONOVB!FtzSg-u-gKCf6kz}%)Y2Z<}p?}{yq?Qki)vq!4YMpMhi#mdi}Ev=#7J5%O0>c2S}#O)5o635h>!5NRj~7+bF;2&u%uje0buvYk}E_ZhmoiF9lg~J?KPuA`b(ShJSF!PG9*Fnt_rf>)?0Hjs_~Tw~}ztCD|6nlY+knE{ZZlMrj-s58y7jXX7dF%`57bF=AG;?zDFv$t1b8#PlnCL(Lje?Cl71;}2x@cU4|Ao8#`W>6v@1zZJZB=WVm9572>>cyMADrKNcPpeVCMD>EO@=U9wzKUKngfyLeIbGF^mfg5S(7{KrN?M#ORNpe5v6gW@24eI7%0{}*^*3eOYC$Vl7y=Yn?Nk$@)c;oA5>&IZ_66sq-ebwB(AP(mNUm;B1ktV7%<C?=E{&0n<-AO)cA<kTf?rpEtT3NN|s%774I5H$dR7Q3ceL7pa7${Q=+QE!*>C%Y|ssvSsgqYfX5Fy|09Zf?eH;ICIbXLqxTw1PPs6M>z<Wy8f6tW+#+>C<Vw{Bz_VgJ;Qh*RGji8Lm$8K=#RlX%XC%{P>hxIyoO5;#1=yZ}LqUk%&LMPZqlG&Zibx0mGgp^nKG0>igZ?mysG%!ZoxV}NF!q+LPOxQo-soMkw8WQaRd-sorBB<&gMN@gFvN=Pek<}@nqeW#Rhg&BhDB*Y8%>)B}-()58Rw=sqC1Dwrnk}SXR;zQ+y6#=>?=zFhf@3QI!1Sl*ej6=Br%JYPc2+`4sobv^5|Hbwn=;S{?c4-qK9p#=rI<8X?4I*oEEFv%AK}%)=8bD@+3Q*yTg*s-H_hy<<TmE4!&tSi32c=9Ing1zAN>%xsw473v{$;AFXTazRe`D<Jwu%FUzd$`Cu#-}@g<DFHH1&A)+SwBXA&rk};YLq=a!u>ghu;V9T96Cfsq;?xpCxm*YjXjb1rKEJR3==*^VJ1xHe5H?-c=ax@bd@n5!8_Kc(f67^JPi`-vjwTHarKVf*nMIRgXRDr-k+10d2YS*!45XPGixfT*atCw_}Hjo7Hw>gvPLJ+cGoP<e4*28#pZq2GD&0?9dpxng0t^05I^>fP73e(uN`nNXafEydM&Dib5yv7I^gxJC1Ep$b`Q7G-Ij+9;iC_0g_9jGxiFkZkDh&0~THkW1-U#DW#N|&I__tkFpTNUaCxM-}<Ea;W3^@n~R=Dq5?V|D^;ah66pL0td|Y5i@pnaYb*qptUCqK%%wEL7D%bQ_4GEfjUKvH6{cY+VUCy;Jfw<KN&p5w%&$9KUfHJ_?%fLPBxZ0%mq0Dfgs~I}{927Kq5&@+22DKu-RauzN?lz%Wc2^i>zu#E5%%^X$>|rSvTEq{UT#Q3L{@nhE|@n|4AUf%--pj&t(*@$$<`cLuAD0FfFzzi9@bI#M28~euB{Rn|1Op*XPC8hg#M!iD=I^~sJ#EzFpUqpWum@?Z012&;dg74-S^$iJ1j!^J*w}58Ok>0@l2WcWdvBv5hFrO<Be?%f{ZDph(CfXIGJ-<h{~~)*<NPX7;-;4>{w=VX%CewiX~u2VGawy=L@dcHUj^8EI$T?JYcP>Y2+>#fwx^zP06Xd)d3;&cEf?005TKh;gnN?Q8*^STY+e_A2;by@bhpxfcIN|`rGW{1yQhMq?x1<tRNZkuZoH=5#6p(yNqq_n6akCGLTe_DVT1eQ|3WFwD2ypRZ^c912h_c2<TA5I)Lnc#6J1?`;MgI4tU{WB1;VOwuC3dkDLiXi`?mSs*;P_?W4}K&d3k6QjImnMSR)-+F3m10a8k?<HJy_NqC9kVwgLNzGfUU%!0GD>sbOEMJf1YE2ldMaeo+Tb;CPxic+K~L&~DGeop@vam-&eZSK)x6KV_{ItKGSNreL9h6Xss7kV<U%F*DvQqH@bO*7K5U_Cx7D}|v)C?>WYocB=6-YO4uv&=!hq81!%;}X;USGAWM@WQK23v(-ItVjb~GO?LZidZk1@Z=Kt$Fd2p>w7O^>48X`Oq6899{N3v2^k@+w`IP9Z2xG;UPrdiyP&k~0K4ZsxsCx1qG-UrQ;3<KM^?$Fta77#2guO^vFS{MiB4T2E}F96DN92z(JZ1d;It?Qv-gZEI!^*qK$#nRwAK8I0^6|?39mB$=gOMm$bheKin4<qB%~WhQn9fWz|NSDV>yey<mJ2TDrz!xdB1z;YAt8A7;}QARu4xWTVjBux8k3ZN%#wd`fp=4E4&Qsafq~~VWG7DpWzNz%(x`+SVvO2N-T6mUOnE~l{$-|3DL%g$GUx}oOzzpk`+G_`Lhv?f})Q<I%8r>gN9L18zBL!_&G*`2(Z0?dm-+G0X^@8!*b0KAoq_K;T|k{uT7(s$^ms_SMb~n4l8OUGYjS)5~$WMT_i9IF#Fppqm@-SzddG;CY$S3KcnbW1b>>&Dk_im>_3*!pTSb@&((BP8A~b4v-#G0vq~WX+9PHcRIg4ZWb}JDCVq}|5BhK8S<>CS$9SL;%5GcRynHw2W!+e3EV_rQGm*YYlc?pM5d%DmM=g4b&A}&;DE3MDk-^*cO2iT?iAB_otuJKMJ$RZ5e66C|b~v7zC5HQ3?RXHq9xtww!_)1Q{ToIj#&22L`LdW8?vbBm>=dTox;ms|G9u5SLw%^pnVF57syb4|SU=^|TWoQG`lYdC$ar!+?O>Cc$3F^Jr;sxc5uM`^w~I6Wy{$HSsBl$X0G&aOVN-58OO9e+0)3<fvEOKO!a>b6!`(p*9TqNd112mUhgXJfC&W~h0b17ZS*rRfGzXll>7gB^ioW&*U;9;X6;MYtkqQzJnUc8<_NYQO`Imz14%BT1o16ksKP&lARTBDWYK7t4)^E2ZfUGL<cGh;xZi4Dx!V$$gHrHfNJT0pOJ8=`CAu{<LAWDW#paE2M*K!<Fl?Y{F>n0qBKya@sNB`D;+Sn@1ZbGvWvlx+}5Mjvm?*^$Lp(Az*|I0u3%+I{CAl64w^;~hZ7j}?InxdLTtr@9OjeeRVo?s?aMq}6d9lt(wOfh+FdOPOWnE6VFXDKN6*_dfBLm7J*olskbe^K!kc}z<_sWPwUJSN2KVy&Nt2qTIwZE)w2@%>mxMUej_CbHg0^AoZX?vQla!xMrQ$b<QKf}YA|Z*0nIFdbwaxJKXs3M}9F3J3#g41bS>=xDpFhvbZgrsvIp4)Nh2DQ5U;2K?-DpoD%SBc0FZLhoLNM77PC<#`RIWKSea`hS6eSg>Hy0zLYs`5ioQS9s+W8w=gCrhYTXD4_%!FTvXfC3>cJ)VnD*$Ok`g-hAmd!r&j2)}}h8wi}oto~PR@=nW<yiek8xlo@lD?C6`xcAaIALwyp0C6=q|>cV=b;f{l|^f*~ocZQ}Vz*bHx7p5zWF&mJ94+i~<5d(YH6q|YOf7*<$Wbl$nONm_kIjN~T_vDBr9`&v`5%3Y52k@5n5>T$$jFX6Q3ka;eHd-3Q3kZHd-0q(viZcJC0$qzUDq(3d?IqGdX>zyEN;po^XZby7V#Ez@c)T*q$HiD0HyEVdXPYpivoaTAf(+;o;KeXKqWM&ChNIGE<!zR09;jpt%gfY&G$}$09+A!1_NG{uGDcA&^fV#KBE|%!&<pzdgw?Y5gL=r*ypS3ViAL2;=ucv3=LtrnVsk8IJfbHme0mItt_ZWnsGlYMO_{(mLsa(K@6uM{^h6`m;g}@Br*cFbFLCKj`_k{;&lO;ISoC>+rvWXUfaubbJG@!+L9Fq{;(izT2a0<-1Uq_<rN;(qM<OUzVpEY&hSDSP&lSxVc(Amh*$8^OhTzQT3UDKd;h{kRM_(_GwxTSJFT@+pOu^&*o5tQwG+zv4^|<+jSIU8V$~jeG%z$h>;6<{S;*olA!3n!*rhseyUA-#K<xI7k+&ThcPYDq*F|TTV!M9cBwIMxQWKlT5m}v6nU(MmWjea7v1nRbIhx<*F?F^h4>7}TH$Ly#%y_v_ADYObGhwe$mbO(=A(Fp15gzZpK^^|NjOWqgMq{<6-|E1(<Y5@a*XEwn+en?garp|-Jl);J?$_!*L!B%-LWR%x{T`DgMl6CMrEj<Bp;6P94pt7uJeuW5^V@@E~%AGFLN|in~q>;wuN=O-c8OOxijfHxAk?uKMQ`<`7!uuq;<UM^Wa6;<qc-2WsF50q?fyO0&JRi*5RAAElJhniB&9JNmZq7Pj(C`BUS-fKIGJ$Rl+xpAx934p~WcX}Eij79;I3mRnLK7>N6B;X)(pyt<s)_q!UrFk>TBP@N*e=t0IZNz*1sS5v<$qWBP$=o}amAqmU&^IU>J_xQdYXsZFI}8i*re){(kKXN6&(l5qP8MudMGfLJa1Iyr$_tbf9<cAoOH5G;7O*eQw_>F=J%f9`)G|9`}shvht0h{Q1@RAq5z5Bi?74ZD-mHLq+^_XMOS)8wdAz+TO4f81>9`K0L_SWwV6(Mx1D9~*P-XdqX}XfoFVb-(3?1pRvlA@a<#cyjCV&5YKObp^@R9(Q0WZJ>j@~&V@`b>(WAgUc!x4!&_$_3Cy_$8*#|K{85EN0M=ZgskwCKZY#3E1zFR?650buEk~{f7qWDE-d1H!_`GD?})Sx90guc;7N=;oe@e5aX05^AnShvL_vsV&YFq2M%wGd-xy(JK9mZbeYJanW%-g4w4_J4}5VJuuC5}9r&=Qw8j<R#mv06fclDjeRyv~z}I0>JI|^>xhJCi$hRO5)t-)^GB%?@4v_lDrJ_D<hOTbD(WWj=QcRatcrclYI8T2L|GOLp0}r))Y1%;N4hcq2}kvdt)SWs*?7GW`WRez)w>RU#N8&#KiJfYLN^WIkCZji+<D^8B3Pa-SXGRZ$6vT$3GXR10E@2Da<K8^MGbQ&;>vJ)+go&x)SkDJar)0i%oR1cugnSjl_i}Mh)AL^(S|e6uK^4s*5@#%1l7>N8IP^nz<PDDTE0~T@eIkkkH|D21ih|2G~-*RfF*FsAyexmSl^!YskI{FrMVLfn?6sY!9Hk@cRtHr~^e2S$%vy)1MD(GPf`f)>oB7vmQNnE!@DE6sTK}(hv&og*SLCM538N@zp4e?p~gEA$%I^)|z(DM?Z5PMZ6I{&x5$yhATME3XZ(<`#f@8M;g!jfxnq1S>M`im<K3HYIG5;t(n$sA9na3WsS|Tdz8^fGET8`Y<naViqG5QzkT~}-2OcU4j~3PuqHFe_t%=I*Phxqg7!QN&<q`&u#jpt3-(McL<lp-decs|ghs~Z1`WiHVCDUUC<o1BkpSY-F6Bp|A^Zkl<VsYWVN19;THrr^&rQwdE?JZWAWM>E?V?o<hYLS`jq(|a9O}5}1^J|RrHnCrmn?x3h^%ZPzFCJUq1bjaQ+#&(c=_y`Ou`Cp=?lf8SxGPm^dMj{@-oM#h7Ca!qfw7C97-m9Tn_wNt$u754ogZonBp)oG!NfUf6Z5j_&)&{X#DbtrP!cFhcF9c9nO#V>+l)9MxD&=8NHm7dOEI4dq(!MCg(<dDkUCJ8KDiBQgLjYi02Fu%D{yHrs}Lr$1HmU;XzTsW{d5OpaSD2?C>siqGhMs>fl+ruuAZuHH8bT$?aGa#9y$VjWg4)p+*E9zCFmH3=oVM9?0!?z<IgazoASNEJ7z+Y$#;OIU?y_3y@~s%gVi^Gqp6JBaPepOuiBMfOv9KN`|*x^D5R90$6Z7NrVwC2piM{&uAzsn}x?9A%azta~5iJ601DzS^5F9#Ec}qOnF7}9>daH0ujko!$q{VX35P%vDUZzjS#0c+~RZf3nyxen@{)$JmQS=3N#Vs+ARuQBqbgJd}mw(X}8%bRljyt^M%0;pF!Y3vRlSuOzptuM79h`?AC=jIiEWbi87*?ni(OC)~D)l^><+1MztC{P^%yx217PwhOtPUtZrqLA~mpG)V!lc4|zKRz6P%r4KoUXw^3mvJUQ?QRqZ;%ff_sH2SoWjEuP?rpgFq&p`>35bsjjD*2waKFLn%So}>IBLhO>^me?vjC+$s}883VS%{v)!;T50}B3U@81o|f}rGB~1Kdv~O++kLv6jpQzY-e~@LD5V)A5#Yeg%<^(tjFuG$zuUc9z;k(`==d@V#%|k-41IDuU){lB7K9f-C{u_2J3A?E+THDYRIHP3)NNGk^4poII)t{`EDf{1Jfkqc75f71>IbACah1Xu(QZ_=Ezfoxc8Y=uIuI~75XQSz0F64u$<5lme3~u<zAXo@>T^4@~Vbjl(9aXpt>hxB-9#*C+b}-Kin(a07z@OSF>t#sO~hymc2fo&0I|LXay@HO9^PxJ?nndmYeJH`T>S+)Kl+80EX8a#$Jw92?{bVac{Z?hGcfNUPYutzoGkIE50Hh-rT{3GXvo^H^nI<kdyol)TqJ!{{rS_y2{2btq(4lN(4!j{NdSa-<O}Jk+Z*^b70CH2bqIPI&>La)yL7CAVkmB9bZ+7UX0pEZnpRsbS@{X%>+>$%o>YN+@~_kPV4vq|9X|*2K9v$%}e8ch8xbJyy53n$b(yt_&h@@j2SnSQuLi8wDP}J|00(4TmLC$ax&E8gM=*0sYWU!V5l5qq>bR#;PQt_p9lSjT)P6fLQrG}F;EiNXWC^dSEfrfWf>I<U&mKq?nm`u<-5u2riNak6i9@hNyxjOCgE2V07&Etj(%2yi-RE|wp<(?MufE0sCLz|IE$pj3<H$8$e9c`+)$4JERH>DeXC#W7x4!gT(<FN!9MD_%`*@FT^ny_$Y^!v##p0VQ7?KuGT=uMz{cuTy5lB0a$C^jmKFX3NF?SRsJcbJg7pI@<$Zf0+d?(T4r9l4`~=Dj2ZKH@NStnL-3+ceM&WvtiYkJXh@dx6dFmRaP%vgdSziH~ghvqF)dgAoqaX|JI{K>HGTp?QU{T<$BkgQrRtAVRMmEH6C*|EXj8ogW=P9?CZ<Tv#r*~WLxyKYD-Jx?1;GAmQAUru)&sfft?Z^Pf&IA_8;{dEcm?Q|Ro+?@ETe?TxBWw~m6A(djNp2JrH_A>f4uef(TH0$Dh+B)_Ot1m{KcSJVp%AJ^W+NY`%Vy8T>Ww2O!Xtm}H>oM@7Yjc`TZUyU<bF=G-5{$gpyc!@hC}y7Dw)NozYOM0?%$W_w(H9+#+$?bs*dJWg{Ij~Ldpv2ff6Q(=v#HZ`=vxo*`iMU8vlE1R^8<A6)^`d!++jb`PItgHT>_IaPpn~@$Es<rc9lKT#yIA9C^L5XWNTb<)$UbtTw3hR=|UH#(=!f^IS10W%^n^(gnyz^SkLoMUusko$MBLiVczQOC)KW+&OFN*y8*xC~G*GbY(I(3TT0j=je5$H(6kMSTy+lL<iOaf#<5E*WDERt%cBM>-}-lB2(n;FGN^hNdm1Q=gAwnnxiZOO|LyCdtoYWf}oM|kRukS*Bpd_3V$qItz2FIAyuIs!f$UTg<Tj~J?uwqoh3{-YJwMdheGs&pY@huR~BTv%QuAGh9s#M3Gn4N5hASz|N2oDnkr3@Z>@zfM_=6fXzU{E2LL*{?qTv`9CjNPu^<?^n8ykc<>7j9YqxT(@wx7cCYaY6NO1#)4B}NAO?l_t7<19BcLA8Pu`IHhXW@P~Oj0Av_G=$l>_9(?mpuKuLgGgnS$>yd`CYV(=f0;L<6HL#UvZkGkim69mRQRy+$2PmVDoU}SQ8nKw*`+Kv5fgj7%3H2W_=hZ983RoaTv9-olw>s7~5mL3&Iif9CCuqHepQi8U6deCByM_VQ}Y~rPl<@WmCCdR~)z@S*=$Ez58kF$Bm%tKZHVOBd;c<;mMg0xc<S1jnGPL6h;eB=KxKxpUw|lNjf#)?Y-OtL;))f`Q&;$;Z_y_^JvqnxGZ_SnFCs4X+Ytq!k-%R&r+BM2{nfehlF_7%6;4ftM28&Bvl)>umY1y&t22-=bi4(`MA;Q;iyGkt-90t`B*JM6&2wE8b&f~s_)+<?dP<5-3i6xsbo-3!ogH5YB)S-e<tsQNadr;J5yn@|8sjCt6Kw52VdWyh)6o7X`<UpDFq^C&ZH{H1zUa@4Wk&V(b!@^4NO1h^H`+o4+5SgK+m{DoRZY7^OM}bf|-tMSuB_H2(!>XrMLHuWRn_OH-Mx?oCrMaVz^3ss-LylUH?u+OKW3CvvAdjy3+c>olZlCY+3|NZPlfuR!4TAqb<xo%nqo$KRa&Hz--LnqrNczMm>B<NCC`CnkLPEDjrhfn~dX6{Q)J@hj3yr$y0^9lj7iugeXvXiibYq;GIgniD6?1B_YLv1ZyfhCab@qnVf)tM8?MO@~#e@K{U;<e(aD~aD5I>fJI&PwG!*Jm@;nySf~(tD5U&YcHvb34Y6ztW!nsQB3)k<w|XsvH((4pBaKfbd=eet4}dXL=@{>{(WGzBA~!70zEqG2G}xlx1{>mXsL1aIA$X}qf@$6Ulxt<U!h0xYwu{{+bRS83N&VPV@*n9F7pU`AtS>5zzzb25yd+tP2<rYinH#SK+^*=8+c3xt1*u3Gj%3BQG0O(f07WTYHqQYDZF6@+L$&;p%=UGeK+fWj)?w3I{jCV>+&{0du-fw-XkOb#97XU&+pV(yGmlZ8?3!h_V&s5AR3KIC&Dv6Xe?pk&UX+DVZ54M!K{}?}6B~|rNHrs$#zP)PkakaP!$9XzZq&vU1M&KhZPE(}|NR{48f<<9H?~HSECR75>=s*U%lsH1ARc}JjAWI2_?>HOwdGm>=6lzPEfwNCy>GT{vS4YXn8;YdYF{4+T81TN`5&y|dN`*kD?O0@i8jI6)7ht6(5@Tc&NlJSEWH|s4<+&}uP@0YHDCfJVTHo*Lji=SxoyyS&+2JpIH&8W@jd(rQhic19TC8*Sg_IR)|F%ssnG<+a2bEnh-Zf`J>Ix1vsd(<QhVb1P(6-S+>E6+zyGw&gw5ynxS&cpZ?Ek5h|(IgGNoJLy3Ajupkl*AA?ukO&pqFG{`pOCbWT+omqm>kqwpi$DG^8=Rk!wbA7ce@OHDo#5k?EM?7Lbx?>#M9Qz>Pe(t=TiiF;8nzz3uUY>~C?a$shReEbLsFk?g({&qMS^+ZLi(N4?8UutP^{K`p$IibE-5}s7aXz{r~$xunN$y}kUeZeRTiQHcE_UHLw_&?8HrYPxdRMmQ3&ly+0l#8deiUN;d$F4qQ()O8PlCS<tZU)nQO{qb?%U(jjyfY64Ymuf|IBv;jHHT0@>TFh2-k9<?0$yBB)!f?Camnbwj*EWfNIdC)*~Xt~Y3k>dGDyC_tY!L+Wl1LhH!d-^Gnx~#IHGAUHqKIA3mqHe5@T~YX3gzl&1VVlReEgG1QY?2D0*tZh|uyVZ6jh0UuCN~$UAgC>>iibLRDERilL2vpPv1LS|b8Q1y?!_-3*f-FWZcMZnoT~j>fk!`NABThSWQ%dgGY6!o`?tfbRDJYb42v^<$9kSCVOQGEJbiHj?KnNn>VvN^&q!qVLR1xk_Y7xCZ%+)v;m1hG2QXWwf7N&qMp+p&Ex!F9ct@@Mmt+*4%st0j8u5(R7TH?k%P0e5iB{3pUDGkI<bWcrzvp36;iQxu(X*iUr;Ijd8dO%ARm=NB{eo4KDRArewuU!}yeDjeg5WdL%K8Q7n7mzwf;$DM9e@M-=4bw?sYXWSnZ)R1miG&|R6sE8wjis$P<C0w@cSfCB%f7_h4uQMiHk!AD0z9S#h-B&4d5aBvy7h|u~kW;EEKN94oOJekl!<L7<Gub&bnC~<%t(rqK?E1Y+3#S70MlQdsPF5rsZe|siJXg$>%B*YH!G4qN1Ntm(wO2Rwu9DJgX)(Z{#0+tqm=a-CJ!|vhWBTJA~QTm8>igry|cvE|K#^rFnpDkp9=qF<DuvGeN#cZAENO;qX;0!roqDp%X+rmh|HoqlYhT8-^PP&w_x#DlrqC%QD1kJ;v`GbnxPYh)`N^b|(ok)*2c*buw+)NRwZcH-bJ>I9PS~`t1KXnNNa2LLSjQ8zMeJ`5cctbpS2y4S-uVAg3rB<MxMzx*@DP}d|zZF;!r>439y*21cBlNCFo_Qoqn8(;zM8M4O^GQCE|071kw9dXd*o(&=O@BV1AkA*dgKV*4diT;lD<L2jQgOi8uFlgOasiRa%M?$M5|X>WPKbbnCWtSftlH^7J#rYJWPa~aUsMSy6OX$ZXeJXEiGA5{-6}(DUJ(Yb8~<HM3I0TLZ3|sstM&2CD#KLVYP^?*A}s3@<)+2slvjXjXK^OkoulX<{a6A?D>Les6biJ#aT$D^q|z={bB;|+`apXk`bYF4e!a2-Epk0!(y0IBXb1*dx*#@IcC=+Dv<w5Cu|7WRusMF90yZFrjzCLh;s6YN-K{^eRl9D_wDn7u4>59XtLD_|SJ#jYbYPy|p^;im+0@r86G9Be58K>(P~JARQu}7{@R5M^&Qaud3w5tN6|I=)E1xSPJR}ySx0-8cWS%F@MGeU{>K7-~0F;I##31H0$Qr!oIF)uu=rD?LQM<SE7DsY)ypKwngT25K8VP*=Lhl3`Tg4OxGvq(8xxBgtB|`J$`?I4Pj?Q_Almy64HZ_zsq8xc*yBaLTJ_I0p+T;#_2y2uUuvQH3W1k8*hqFcdh!Yly(P0c>PSn135|s3sY>O)kUZZCfhnoLR?YAj1uPeiNJYb+u+?rgI=AKrA&OOS!z|_u#fC3_?LX|Pc8x)YT>t+xbP1N5~J2&w}2nb)EaVP*MF7IrS|9xLAh$+8I^RCCK?E;JW<t(g0W9m4LQ%E#4%}@_BwPNg;8D-5!OTOwWryZsIQS$9~ZgkDZ9~;BUsE8PlzWXm(<w#o8jVjVQj>}o;#C(dnLqC)!$Lr+COM<MrFYej0>geXIPZ$5t+Z%@#ey62XfbKr-EH%j$dZscx#&966!0^uO?9avtda~e7KVMMgMm;1Hq)psrfkeTG3GohAwobpSm`hI!Ru-JwZpMbGc)NN4;y1@339R0?k_MooQ;N#Ke*JF>61Fl4xP>J_fRr}s4#a2V4??@1p8mh0>rOFmZV*HROY2P!A~g6j>a3cIWeE}jq!gpwH0s)8hllI~y8v(4KBlt64T9SFj>UM_eG?0865d(Bu+ev4Jy6SBXuvop68~qo0JAY08CP6{{GDU8o8v*d$e8x!^9aX<2%WN#uKpm{^AA0ExBycrkqJ|-m%PpfW-q_chEbkaRLRQ95y|)P@&7rBYDs`C=pJCtx8n)U(2<I&LrP(BL2_9DVT@HMqxp9GC_<`YmoD!$r!*V_!%??S6gN~^#e$xg{3tJ4K50c*PGQ7|Wn%#Lv9i4-EwT5$;Y{j*0<l0U2LStME}-q~!pz?zP;}Gi7{KJDA$gPe+=m)?!F~>X%G!d<2hku0WJ^eQgV&`>4b3}AA`DBwJO#<Pp%&mlbFWQ;v3pCbahM<ln-M=T7N?HScYK>s?GYQJPZ5W8onfmjXoQA^kTwb=xZ=vO%oTnQn=+Dh6jg(ua$dq!5r7-%bsbWM0~bM7-qWXId9k0`P}iE_o443K;A>TsToAh4?Mu+}sS0L@1qe6(u+~^*<n2>XYb?SH+dBzT#fW~4Px*j^QzM!*n=nKHA~9|Q$pjoN-+Efnl(XnR0;xiZygeW^XoVaT-!A-1Q9U*E(ua5H<La%BAi$tx+h<s4d_<9>WPdEj+F@(hsjz?W2nKh>$|3jAIKf<#rx&TWvb5<@^+Gl$j^>{P!ZOYTa^!W-Vk2mnYi~u2ae#7$FA+5|-&ilBb6LM=v{pdQh4rUFVxI#C0fjbJbdpGn08^V3jSn_)$h09t8;*vX(Ft+&Z7l(y;p4J5IF%^cXK2hl`S6Z+7)4)#^LQ=3BcR794+8r3Xdk!Tf)l<3F(D=}(A-fBI%@Fe`+U8WdYmVuyc`ZKR7+U&M*Y4sCqY1e)&6D>kXI{^?({!hkVNt8GJsJ{Z;wQv6SJ5f_OnE_4be)!Rg)^E*9O{nKhw{-$?f@uw<%vdD_+!BPaI`fG8UR}-50i-C*Vouj{kD;$Xb?2-pXofAkg*{yNB;_#G38oNk2eWVmgKH&qNN~ofBKv8=-r5=8Z3a`?ev8%yHDP$JxY+3fQ0qL8Jj<Vt>$2xm#Bb@N`+@3%cxHlEg{SHo=FC=646zq7|7&DksBVWxZeX(n`6F=Z^gmxmAQ^;NmELKXPMy^i%@FKxik~f(=)QtWuSA&`N-8yxC?Ne$LxES>RiJ0I?ak_9X<r5a{5)^MN-GsTT^afHb6Mr$p`oX0;}Uue2c!#RI^Cb7G+d*a(i(oRTA49IG&MMpaR8?3Q5HLj=eVX%fRceg_E|LY`6<iw&!POo2Q~6JW!VE%5<}!bS1{J2y&3yN(RbZ09LZnk#ue(&Ehmw}C8fx_Supd|LHrgiloX;l>=E2N8K34dw|6hftByW;+}7h(hk75m!x>dh+sLtdmf=5UY;LjC5zwQ~#NR#Ur7SX=`o>GwuGFHT3z7UX^1H5P^|6QiG`OE*IfAC4C5zb-U-(PRRojK4qG34aE}yPMUifB_SFjeDMvTf`?!8-g#^wB&17P^yH*vVmk!wFO<yB!(GAUv;X%St-q^EvbS9kaH4f54Ua$w@|gT~s*VazZSRzvez`WY1;$DR3q=+ZK$Z{4&-LYlDm}#zpO8!nrpUVZHk(q)$V^>|A{j1;1p}+?rVc<308-B(G}BB*;0@ezCacL`4?GsQlRL~+-CZ@OoPb}`tV9m2d4y;efekJEkrj-$H>KK+z++nlQq;U6HU~_VIC^~|8fKI!M6@@^Cs7D)n%lA_vQX2+C~b%-sL$9yGb*RSY<Yy#rG-$ZXy8mT!TLq62#bx0$?y}mU=YoYi;T4Jf@dm$A*~Q~?KwU#Yhu~8l#&ad36C+~p*3Si2N~_TRe1dgOQ=d`MWO^x`q<P;g8r-7O{kzaZz$lqiS=%=_tmj^9>?-vnP+6BEN@$}I2qRl6(kuF0vd>(2PTuFf^vky&yw`DVhFLx|CbgWXhDy4aojNQrw!{H!G2d$8&hbO@je(bPBdSD-y?xgj7!h`a>_WO0Dk)_ha?A?0bu3gmjKL`DKreLo;b*AMBo)yT;kST`dvv6wGEkO=EH)5Hp_+~xb-GV)ko13-Z~z!H_B;vrED$rx|H8Km}vG&UjD<8HZzVwM--%MswprVqL#s$Dt(ZYtE@&Cy%MnXbMWA$AAOk`Srd4P4QCo`&d7KxyVPVrN}1ut6(i1=GM$L2#PKGWpAR?$3pdRIZ3qG@Qe0outv^x6{Up2}6LZmFIVAjA2gBZ>=|XhccNzaEj?YO5^w5g?5@p8PvxOfgCFKzq&Hm+r{s`VLX?1tk^ro@nvoMhFYXkNm1MG2#vcN{-r71#Dsx$NNgs{h%>y2cZ%6LREg6V(FE#t!}WC@74ne~2jz~C5`W(ed!o4FE2{s8W|xiWEmj2T>kAXhw6Iwhwj<GBDB%sRGlH(oge26qG{WTdv1)_{fm#8*~`8BSt#VBtFzPQ!fP0}-`MYR!!#sROT2gp*W-sEM8O94B_0<fgb9I5H$iPOJ*|<?&^|tp6sq8UjQ}6oF_&bKJVgQ~}$4fE+@tp9vf%E^EpTIpsaV&}i_z9~k@D9j4pti#n7ZOM(*>{a9Li?<YZ6kTC!hQa)9sy5dj2CtR9jfHk~sH8jz5rz#)@BZk3@d*AVp`zzFSVYVm9nfiUuyYXRnn}<wF8&?$9Uc|lR<n5zacu)DW__&YCSVptvu$f+;QKY()P3by>eIxl0sJ-kiXAP%W!utYD)Ml4pa^+hsXEW5LLOqB5UgL(KTPFyI#@I?|0xMY!p0PGs;MIn!jq&mp@-=%FWKKZ*ZvwYyTEkQS4)j<$?xJiR10cE+BhfS;U3ueIjE%<ct05|r%MFayxbjbO62_E6DHNS&oCDj1kGJQjIg<6<8;Ufr88oH*4RaTU9_9WrE*0Cw?+k-tZe7`5qu0@B=0HJ!8A?ha^u<lZn*V~M*JCpn<Wa^T<|)`_Q84f*98gh=ABk8}Dvza9R67w>XsKMF$8e@BuhgjvpIf#o(9&R~q{^)c<Ro;Vk@W27Ji%leyhqt515KRswVfRi`{6|TZlUO+1S2S4XV}|_VDWee&n&SKCS}3<K`Gmj>_!V^plX0VL%6;tTeeyBm`t@6bCv)XJ7GqG$^2|hEW2ciQ7SBFLrA8eKuH2YXF_9fhvNC+o4DV#S;$MO1vooLF&MX1C9E@l4sA3^yEgvs4}u0>Ic5zlBjl7fe6okBG;febJg44RLFNe|rWW^Q&QOmJytA#3sr6Q=m+V0`gmxoo*SU#=1@5*s_l>6>$7xcYuO$XK-it<~fi4k|1A{8z6l4*k(+pDSQCUoKGI#GqRJlve>!y=+nd_3R6uA<}chNHk$VpU&ATv6L$q|$6!Vx6#HAbS_p$1Gen&GJtcrn`1xR$I)luDZCVE<kh&V+TTu&fyjX|v#(<_2S`WZ~mRQ&u7J>XL`ZSO$Vg7K>pLQcgHQ4;FN_9b1yN0m4R`iPP_3k8?o0q@gat1}ovHiI=1vk(IO&`|sohjF=WudfQ$-^|ZbbqU%B>bPRn`y4{XI%%_c%Y~h3Tx)x8!Y3?%jbWMxt{LkeWo~~m?WE<V9_|iO%LdslJNF8_18>`rZp86K)sv{rj<<@Aq>Dgulh{APb)jbpDrArN{<@(-3IF8;D?Q3Zm9FVmX>h5@C4|}&Y4o+7R0K!3J8n&>B<U3DU81Xr|eOAF;wXUsu$)ihPu4+FN9?d@x1Fa9H7r^eSRvtujmn|mEr2)x^H4SWsl5>TQ%1c~TUW_&>b!c}dKcy++WxccKR;!nsr9-rci-8tLA$t@{`L>8c0O3nlVzxASccV#LjLRp1R1@inKenzpoUF^^`}H{?-A=QcC<pRjd9L~VYd=1X*WhGYl31h!gn0aAWHOhe+3WfreFujN%J3dNXH&tNw2_!58STu1a#6XyHEkc;N@RCXS-eMHixLQ#({^|wk3vdQs(PD}>5Yt4PHtwi9hJqAHZ#MEeo{hf(R{Q{Sw!O=RB74I;&8Phv7XZnO_E9!8(zUts-{y&IEu`+aPjSZEY*i}3Byk#0%iQ-^v+mD0;NPQcVU1Gh*)(huH?w%BSvV7Fa|8~iQ8Kivw29_!*co5agXNi5~t#a$bhux9|?jTh^-|eGaG@ag>p--2OSC1qP5`h3`iqe-z>R;nkCY~aI!b`;5PXYz4iF(2=7VRCRmCr-)UN{$x)AQs}NHHpX@Z33%oWa&`Ci@dc&nPjJPH#n*dtmGYSL7!Y2t9ilO@P`CI}c>5SZ0>j_B-U{h3yPIk%SDHJIOB}-Rl+!2g|`4dx&5l}N9&IlbxBLibA4X6Uadz=r7&{BvxoO(hbC@Ysb;A+t#^@2jq3v_RsY)POYcw9+@o8H{j$(GeUJmJOA3qsT(Zds;3(s_Pf#Q?|{XT%!h1%{t|fq6%~;=55A2~LCi@=~qJ%{!XHlfLityav76%N2RObDs6aR9W5j4XXr0{lWeiHd!Hyp3UXR-Jfgsl|{->Az8}k9>IeZ;7CqID|!9?vB5RT8$y12Xm4+w*JP45B%8?|X^%`v9HMD0_^iateVm-2c9w}HZxJob7}pnxJW3tJ7JWQ3NQI5$O*EKFXO=kP24POZQB1#61x$##c?#@a?CWPRGmhW86scj*EO1Exgf*tFmYz4jJ~l8)s*cZj7)2<<Ty^<AfJbebu)O9}VjMXnB%-m2YWKE639%nf$%NNFbK><3{P2IMWd8Hk30nD1u5TZiHnPG`jG<`yniSv@p0r?YL3pc0#gLvo+6|7*_ooEiyBoz>@@;Yp5TeFH)ZbUeb!^6FUG;cKuaR^v>_xN*lh`Qn0g4>d^7M?E@r|m7rEA6|Pnh}RHr(a^NZhey2(qcu_I;a-zResm^Y67tqQeL9g>b>}PQMR;lyR6V4Fn)~(=iUZnCD$~t@l>)`@$w%-itj>?V$}>6&fJAA&vdAiwLx^!ZZ=VSE3^X`QqM4Qrp8vX?}fCl*cdM*<xw<(0k*U^&?iSuf68hF#@!SjEmthGGY*br_&y|T_Y7Td9tv}*=<Qq;z4$s4;p%Ue3YEi=_#;*ZM8*TJP;zlc#hIDY&HM-FlIfH7Bsk$I`nbjxfGtg;%b`H(HU`DLN&Z_L!=uXoWoAc8jI-(CX<dSrEWcevQYp~ANWKOG+!G+-$@B2Vgy!#>OxxexRGD6q_QU!VMxXm)=`kM{${Xsv{t->QhWH8b9+B`2ZIt|#bbuOKOq`+A@t-)Ss*V0B5L3!8HP3Mhl#3y-?wRSNfRDc@R?`O{?KAEb0mO>)81*eE-MS8nj;C1lYUSSGdjE$Xi5Tm?gN7WoIF&Hta?U-?}D!^2|-y@@^bvx>}0r4SD*R*e_oi#C}r>y-)p`DL9u`b)tEz_4H$^{@O6S*ocd;lqPIo;bcJWEKT<LxjgJJzP=4v{d%x);>spZzy+LKMc73~*j5>v}rn!%b0y(n2`9@CZXh>3@yK&qDm|}<EwRSwL#5@{a0flji`4I(Qk*b*=FV-a-&auQx|8+L;?i$MX0d8q75GL;93p#gWK=7uS*Yn>L@-ege1E7vvxIY_#AEl(>!}JRT@l@2vFD^VR^0c1PQ1Sgx3yyq&x!6O;e9SWy69s3P;t&U9M;Mo((?H3KGjreQVAv-jfQP(wA0RRp8b=Y)A0O1hQLMTo^|gqGwa3aZu*ymF{8Y1_Wst#l-#K&Osz|fW#&Bu;Fy>ZBS)pdDZ}c7?6I+zdbxuTdumZJkT&@zVC+{@)bqeLA`3w^+578Y==0Js)P=!`$f_G!(^Mx2)^r%T8BZ-3^{Lb%8MsL<38yv$M>%gdbV3fvmtXwuTaz8Jk#Si-qKzmY^m@>iAm2sB9)!|xcwZvLZMzZ`HIT1{37tjrTP77=br~wLKkdp%c;T~wYxnn`t>LL`^BaVFV=x!DCLg;3tCGAQvwfRxtN(IWg@lf_Il^FeF_EK@1C+INe2epfr(uNK}VyP4&9zdx?%|&+ZMn#rNV7`8qN=o>&w#9Z#HJI95shke@JeecRbiM*+Ni0xpFhPv(?80T(U>Ff;WAMHTu4KM=6|SXxmurlRo#{dhF?n12Sd%0QqbAM}`>T&GMJ1Rk&2KKm<=g_f^&@ZN$Cywl+fE%7NJ*1yt5HngQ+FaQY{bgpb2^SpxV1S{&n1TdT9Fbc*gh*@Q+y;#we||ppc8IV&g;w_)j)ICTJa!M75pF7v)XAR={xpbwu}u%`P<vY|Ly{!SmkG?E9Ooo=hY%gK*g<*P3>*4BK8T_AcF~aP;l$vp*9dO^r^g9cx*iFg2-Vrd|9Nf<fxrJ+>$3l+B!<VeNr1%A)s{>M6YJv@QU$vmjZop`s3_*H1RE7Ew!L<9vr1hhLvny3cIH=F)Ov`0*u!c<@daaKh&&K1Ae_Hh>k_j%<Yw>E(zohDaes7z3*0Gq^!Xuf?WmF&zlsXc!i+K$3iKn3_+|X#N&b#K%EBh3)s-KA;N-O-o=Ox)w#shb4K#@9m5Cc3HKeT)N!{Hu}tYwDBvJpbc(4yy9=gvro1*`!2{!0P?rgMVJ;OWii+hXU*4=&uz~193~074J(XR(9R(OO3k@5(a$SrQ;JBBz)KoM8qOE|fo-NUGVuq3D0<;U0hO|`g=HklkO9Y?Hx0H}&SSbsA)}cP?Uo`6*7T=`6F--($oAm$x#c@;Uu8JvP<~WMMc}Ak5+NdjTM5`<3O}YXy?-1QGh}4XIG+infHZx2CxnSx8<ukB&QkG6v&)JL)Ba_!DCof<^&WC*xq~d6I^51~@utT)6GF(L2%hR*#dm(*(vx;|M79^8eKCW*{5#xwmaM5PIS^X*vZ@zIwL5!;>jK!5z&TK&9n%~EWs~E%a1y?>CxGqq@RWpd-7i3wSF<VJw)r?uh-s6|kI%0ZOdy<EjhZ3DV(EA>jd4ZC6StMIFYHz@Rg0~q%aB_Nu6thkDqQS|(r|8`n8)++RTt^gqD$$nxvWID){~0v1V3r>u>ZQzaA|tjVboCSnTCledMSdi9Suy5<zdI-d>5Y6wzC!5$G9fNlfkGJ%RFR9$IvR=_gB!sjcAnIVr}kP<90SHmLBJKN|K&gWv#TwB7F|E%f2ZW4_^_+-zoeMTJT~e@D~Gt3aW<F=@i<jo2dlK}8%u_l4p31)zk3A4euM`DZL%~^?Vh;$CFwn-b22l5An?_w9~LDUAPg{W?jH^EI2Zcw|3k%_ivuIZtl5SQXXd^VTzckjkcZ`_-6H|K@TaYAhSlP~`9<*kgjCLehihZLlX?kaIZ4@&$=4lwP8@+||L+MR^t<Qn`Xwk|%CEhSpa0^A7#X>ftY#ldVnVYu&1Ppv(P?_anpS-1Bt3L?D}y#NfN4Q;Q(IP`n0~Kd6cV5{yFk*?G7&L2SLi&oJANl~Njk*z?JBB9X~RKlN@i9n1)zidrcmQ<P8W<+(*TESoNYeQ%V4E&(1bRD%MQ$yP9ES-lP2;>5r%~u8{(2zrSM6R@UHs!4j_Et;G1N}yGg9h0r+5znoJ?!mzfw&xU`6U^e%p(qvIJW9lUH9I%DwG=BX4NHk5q#2Oo$%@Znfo`&M4#lAXqfunD>B2{4hBC-bRCP%^nGv5K^iviwJhBx5lQj7&H{!C}rtdykxu6?(h|%=GMzRac}^{$pdik)R5v`hh_C=q*w<AfRcT`~A%kG2^axqB?k*^m!Df9o_E_p*|ZlagC?gt*S^UbQH)Y_5xZ#_+S$Ujl8?$MHC=q5u)1F_4PRR0k?HZi+U3*Y6YJY@0}({r*ss{bxBXgF|!(ngtuoNOn588>nVh8os?_X&L9}FYJ6k8fjq<aa&U)#S%jBmU`a(YHgW>Q+{IC=0U9}$DQW=uzJ=5w6YRI;h8HJLw`)=>R~y!uyT$I^4c|9xnJeNbk2JyYNvt*09s<diJUpZFAm9ymFx_TLw?~)2L<O+5z-t`7YfuwZ6aY7|Ma-YX?}1Iy@2Weqr9U=EQ-`P1FlHwf%U&<1y}rTk+vjp>2B*`;6DQq>{RkTc9D-gQxAhJG07@nE6D_*hfetPXF-x_qf;l`vNvZamVK}^>SU9L9pzs=W(^`n7X0x21)eIR;C`Bp2#k%B}+DYpMe)A-A*oPnbzaf`m=$g6*eDTOK&LzFZAX4*tVaxLM6ORSHu}2oo%a_r>lGPPWC$!p8U~)pZT!^TAcf1zn(B-ne{vmBXd^C(|t}v|FlRJwaBM=>(YGA)|RClI(2*y3kT<OTxC=Rvd8!4&Uw)}_2ty8lG|A!cer>g}YiOKi856FPw^-7c!2CZ!WEp;;fEvaIUD(dBWkVKbSBwkh8hdEwm{^;2*VZAct1Da9We}gV>R((wFUkp~U>%oV7h`Sr1|3%zm^G+h((Z%BK4md+u@*S*46#YwLhd9#|nWc}WG-%i<cVv!z@9qJ2(hDSYvYMgpVm8r?cJg@y{1N5gB5N@aKt_e$3#_i?z3{}re$8C`V~tw*C$ln6qjABdAb+{AuW%c0S5phW3Wv4b@8Z_@t#H{eiB+8Q0#%7@D=u2R?su=zOsFyAgtq`7C)q0qbM~xTWdd6Om_6ifeoZTbY4sMkCQMfV&OadyFJtvs_fUepa5}MNuQ@DxqXI&ri#aUajs?kxde;*pupn!uSnpjA-3(k>iH<W5U6et-_;$J|G+{h$vi!a%<mHgmo4j0G2nAq6kPWsF;v)VZ218<MDiI7ouA%P^D-e3qSW?#K18@hF-KB;kH7+f{HTa$@IqOZCkAzFR4l&;YJQa6U5n;zLhm-RL-{e5yF1T3n8Ej%DKJ66FgQes<f<t|S?w)REM(v)_?ZNlGX+2Gf@9O5$J023-O(ZIxlls8Hsfj9ZYB_mz%#kZwks*~Ee2~<OtGvi5@geb{PX~xeS=Kf(w)|Jd3%qV<45C1`iD|o_EuNVHNzCvt9n*ezbCQsib!37k8vHY-E8y?i6OxCXKi~*0YNk=6k!;On74mejb)`l;gysO1i7uecHkeviw>MQsXOt242AyG3(HadAk@HWHsp$<;itN#t6g|6{FMRdjhbp!U1EW4b4uJB&|Dt5(Do(%?Cus~$n*Tl^V`y!p#zujR-6YlDR$e_Y29FsKz%<i^Wy+qnYN}>{op1%nP(E4+`8TeCH~!QYLhrXRgwZ8Kcvj2v7;@`7AeOd*;y-T%bwiUF!qxY^V@zXs?_d<i?(J8!L<!`>rZg8drf=d~^E!-p638W3ef&qL0qKYQI_qsn0@;n$rbwcfy%DB9jwgsZU691YSb$xcO<2raEcR8JK;7igtPNV<xQd;Lrr_-vrEEJi1sN@?fJ<c;P)@HZ6)?~#Py%;CK_L-xfx#1_DvsCCGRnRSVaE|$ncR_n@Ndp-3lgoglV$P^Gx7#j1wwc`S1_d@5|Bu_A?v4WYL@tC>i^1OFg@c!8x&0cmw|>Dgn`4ru-XZ}-{YAzTLDl|xk=i|yqKV)^)mPwhA1mrYoBvVMdqwS4i*ZdVrEDK)f{K&=14;0ki>=%?u}Y`j6&8lO+Mn#T;cpU2X05O5RdhGVVP;i7B=n2y7Fz^_siOoyrBl=RPsShU@opF?A9Cr?Oyp35rq@dD*ZMRDLg@d-V_2m&9+u_Hh7hDT_`f#9-nK!!qX`0)NS?1g38ZA>e{dSL0W)A01n;I6CM*RRu+|XpiY<np#plB&9MA(qua`fy>$&s<U-K*cs*wb;Nhmc9x%Y2lHdj{6E5K>Cv=c6mCwmvM91v|$@)Sm?rl4G5pH^7GHgqQJ;;Vj^ejLxhw<DZn_Uvy{Z6~86AYA6>fQwdT^bh~BKa)jj)S18IiCJ0O++8RpG^9w2nbiGxhINKYn*bFSPqGqYYDJ~QdC*<1{+E-ZiuNe2rE+_>$T{QLy%U8yKyC*pBoie!Rs<J0*T6)hVSC)vy4?9T(w3*zcTUm1yAV6V1?63F8sQ@fI}%SCM*g^9^D4z#YZEy&ced91cEmaS~x+vfl^7Fp=O}0Ajb2E>f7}Rh&<PMPjQx=$7Y$TNL;R6MuyvL=p;VV6*R&6{^SIjm<O99sInt&L284SsMz^rJ};mZYvz<$&PPsHGl_SsjZyKhr*@JX8-+27;{3H%zhF0nO<eT5B~xzUC%9*2^*CddBJdOfb+VkVK%R7`PBR*uKlrjJT?htEYz#Pfh^KGYs~iK7`4*e;54$V^SENUdua0^h7wc%*LgNxvH6VA&dj6QVNki4!$K#^z`WyfKN*;#$Rq<U=b%zHWw~E9^+H0rclrSttw{a5Z*EwalOzGkztP{h;m44uRl1sH>Y2JXygc01ukc6<5IbfN_F!Ue@JpH`+;Eo8bh8Bkyns~OUBgJ@D4d<X6JVSst*g#|m7$H{p!#37kf4O#=VGfb5{TF|{=YR-8)<V|#5DAjXBg@=PS{Biduxku2A$GM}hUKnrfkM+2Y5*gt82va3vEu#MM4R+m;CD~B6i{u;rfV}wpp|A6qiuYkuHVIG2w7dGdss`kX{>~heSEOUYt5jYZW#ugobQVqsACyCih4Cg>%d+Iv48mIhp5%4;37RShzAYpPdO+J6~6C2(be#PSyrg%OfCtWlxgKp)))%ug_huDP3~vU;{Sgm>Cb$+*$I~EL#8aQBuQI)=j0S|!C^NkvS(AL>{(9ki6Y+vch;>aQdpFA584iedC^*I(mXDhM^f5ZbyCH!JYo<)r3?#@I?;jQ`+P&OQ(FdfDeW4(D3wxEzG-phLklaJ;QYgr{2D?<$!9qY7zj$2W4agv$#8`**cWSIZM2X~13E7f1oc03m~=ZI$-R?z_2|vHF%7VJrokeSo>-;OR63qpcxktx>*G3MtQli6rhKjX5NB4Do)8wWOyWO@36Jl%=-QG`69EmW9l_n+jrYRylA8vWYFL7{{t@$a`*Bq%)LpZ`-B{}1JGkh!DegrGU`?`K`-$e{uosUTkZ6yY#5Ar!#!9gIfSq;ya+wkh>uZ}Bu6qj$!ua;%X!ygq33L!p7hzfR+%e$g00cQf19Laytk1xKN$*ICm`}^wS%do*lgs3O)Yq8t9OY#qFr3l?Hq{87uuR79s*J>S;j=Ir0z7DLwIsgz@^QZ+poPkLfzqOf-LE1pp2vz3ClYuDPx*Rdm!F@hYc7dc_tI!RXhNc7`w-rka}d_7WfX%YyZY;kByPALACih0@Q1iX3|l|2%H!u()rj4pZZ!K95EdvOGmec4!}k&?Y&A*^XbRw#JthdB7PXZP2<5qH|Dx{}BZ}8&MUnFjsP2d^D=V|U!7sQ2Dp*m>s=wx{8$?~Csp6{Zxh1XIhOLPq>AIc}-kEJ%Q~+_J$Ny_<pail9cxfle-N;C>mjh0D2$JRaR%DkFsTk?f**QqjtU2&NvyB5L{WD%Hy*p6#66O_&s`{eS|G90kg+AS>X{&88+e}wNtfcxEfsu7XVL?ia)iy(ipANcJ8#}Cx@@J?8G-_fOja`k9^DEs9yXTG4;n9SPN;{bF7=^stR5lNr6>zxG3KswT^Q=)hi(K(w7sEg^fpGj!*7)e(IP|ZEU0}9i87F*Ii#x4MtnZ*$VZnC+Pa*w)j&QrL0}9eb1k;wQVM${9ASrh)Tg!wEvU&tQlpHfTudr<axA%ysy_(F|`P<@$lS`kRJwJ3r&XUEIq0?6s9YBHk$Pq&48wa3c$56bO-I9M7HA`9s08`o|)3IPNAS9P@l=_@BPTia)Ob~s%BWC38hboxyOyHlz2Vv0#^rjh+9oVe8#B^Ezp}9gcoxjI5bYv(Ea`Vr;Tr$28Ud?1D<K&?HyC%*j&=r?~5mbsPE54b}{1;(}4X0)^Z>}CJrKDekDOgv$O)Y|OzA-)P9MAWAL!?*|iumpd_^&+WWuOKi&)~z+sGXo~l8T;SeJCE4k@2f9^MBo{s?41B&fPKl^GuPo#B)`n|CReI$q!szDXO+=^CsM?B@Lv=%EaI9Zt9kzhK$=XW`l3cLN<1${|@2Tf@sms4sl$XV@+kAi?M{Cjo+g|-r3bL>#YbS!EwO%M$?Xhb0_PfLee;wk;I(S+`V$E_|VU*>_^m{O#^@cfSR+`b|46-mRHJqna<#xQafum{`a&mcavqMGRA)Q4)Fo6NcD^!oi&A*rNy&4AJl>`t4p@b74-63hlLo~@A^0q)R$Pj#EGhHjKcfh1VWZ~p{W2MrUpV!no2|mMVGyF)QxMfmaE(zqcvZ`%gE#mnlZ`Kg3ZXooqhx=u!84=pBoj2w^yRScL$AR8vWjG_rYuSSUWHqOB`>VUpFc-3g_Q)Fxut2cFN-Q!_ENPP>=*gau!K7;Zx4#+)G(k5UJdhsntOxX~5Xr{Rh>NKRScX*kjYnA9qBn`ZxC6vTNS(Q@%2%h9-rrxkw%ZH^r)|%Z7?el^kIP<;QR{Fm64WHUfEr1mo1nN=jhzjgvucu?NkXUjy1yZ~id!X@0jj`BBdaWHbt?AyH1ih?kybYX3t~Zqry|CpPa9=`9$se@nkhJL*!wJh-JMgYgAZyemv#ahnzzYK$n}URS|?d2Dr;0@LcVoOxz7jIUBG4%ISk9$eC#sVJ8hVJ$wL7G&o20BSX{*NuC78S>>!FvLifuR}Bc9dg+7lEb_%-5*<-Eu?CA+~8B~A!{+6Lx?L1=W81SKD2g%ilKk%?ZAtHHFrhewG?98B8g!n1=<%OwL~h*j12JM(&ru#2laPGl%^-{M%0Otj$SI!FW4Tr4<+S+_xrbw)Zj}Z1rrJMkt$#%&{bS_@~+EfV0pS3SnB^9isHAnL@#od<NDfXm}j6cDmxi#b0zriqHn~p4@l(JJLyPP*nqY22_O~q)$PX+FY0V_2&;BYz#h0Cb}OXEj`fYG$yWB2Om6OTLqM{GV1p2;l-;}_AN|~34$uWwu1@z}w9Jrm`7f|klEyIi#?9iiMr`H4hF<zlTD;%&^v@v5(~Z_3WHFt{`v(rVhDTrcn~}O&@?L4x>@p4ThRA3@60mE5y~i`o(4(q~)+Xgc8_P{np75wfmE@#1t<9mTBWm2eg|RyM^pV{+=^-MzhR)Cd^w}!RlE8y1W)!%lYdG<?4#|S^OrWLMifFQU)^E=pH6kVAXxJm#sF$co9UHTQ|5P7MK8uOlV1Xh8ahZzQ;M2Q5aH>pK89hYP%F#g(GvB@*mZFlv1@AZnxCRMeG66K<n@}fhaP?u!ZrKGm1f2&p@ILVyjLX6tW*lvW;<Css%BQlLHxUI7mPsYr-i`>=2AUsNf@U-6DQ5zu#*5D<xGSB;5;<eq^md8u?Xd|yVv(WR0qW2AhSgWKFe0hkWa^^jXuX{Js%S#F2<QJ-I!$5`-a+!_pp^2vIpLis@!|kUrqjHA97>Lkgd^Z`y_uoVqRW9Ho5=O7D&RdVd`TiB5Qn{<-f<i`Zg-xQ{)+owc3LNLGodheo~l5-qhnlm3tfyK!>Zw^K1fFNWZ^Tx1_{Yn9giL_?JhJ)$-6>OO9{`vru0i~t}{-in&3P^L{wv>?0byI)>FXq<3K+~bbx=D`?ER#SQzbs*%XtRJSq1G*j59cQUS!oFMfYh-&6Hv`S3w4WeLMkk!*Cvk?>(hFc|AY)=c#tXcY|~r$DtJ+YJT|tynEHl}giUmN5?Z=GgS!bswN!I5ud5nO?pNS-*Z}>KpMt_&<Tx*n^z4EVQQb*il<%GfIw0Tqn7IH)@V}GRVnKcsIBhMH+Jgnd%qMRv&lNq2PK4gpRMbdRTEu@VIN;{@JQmB)H-{TRO}HOvmxHh#?MOaZ}jqZ-AQU!i3zaYJJ~W3vs(pd`=zxie5z{yW+T4iK;{PF~{tNl`I<1p=Vn%%aCJ8vUHIGQ_vP`ARpb??hl6B^^H?@IoQC17^67Ij}lfB6NF8v##ln@PyL}f{_$>vyok%QzDHk(e17dAF#xPP-B&w%1ziyAtszrS+6Zh%F08kd=1vhPnmBd9hHEK>Ao#<YN^U~}iW+b)EnX*ZBfrIPx;gF`+tbq|1g(6Ftxq@l1wRE_M>TqL-~R6x&-SiR!<B#XU;AIf=Dkr+B(J01*ZK)mP(+1WtO_^I&EP_y;86QL&;rmW!oTjbyIlaKT5Lm#T0#M?8-^MvgYfFFYQ+{ZsClLPsHI0e#8$jF7YGCnqG_6EgpuD?F~HHPUMJO1jB*OSfcFP#AWq*5NEtl_*Ty0^M$h>iMOU*s2Yjnb?AU2VQmlL4k;Ar$;GEyw#lrJJ;0<MHF-*pL_3fM_@-aMXO-6E~EYbT-7Hh-fCr%J-lj|&foyORg(JDQXt;!$h9xYaCTYlgnuuS#IiSZRCwymd?7R5q=Z#&T{{hU0AA_1bg1Urs9)HnN{_Vy6Lv<a5UDxjkgDvv`Gx04|xl83~xhF%iCKn+ErjfTFO8;5X1!R-vNbtbX3NC8t<o-ViDfDp0Rk}B<mgDiX!`N+2_rv`F_#GGW$ewQyWCbPR~yHr#r8?;R04izx*V3jnb=7mx~!AMiRLGGnKAAu!b{ha%z%Avam5x_C`bAgJ?#Gp04l$ddekWLYBDxAMF5n<Lfo}4UrfPIhv(5sgaM@AeA&%?J}i2Q`0T3d)i9(F1BPdGmUFFU?o#ff89j#3zY9xe7Z-)xVUY-&3%K3Ls+lRb%JD{F8*N|XOOB?=sap<BNi7cAJwMry~&l|+^hom^=Ut1dA?k35=7l2z1=4fk~Q5M?#)S$eiN3-Z{Q1G+a;^4^D|_z&<nZxaN6{J9qILEyak^|H_kE^Tzz0Ck;L8$BkRirQ>;t?_|OBsz4@UWwn`=3LtgWLx=1f~6s;@Tpcbs354zTaZ`px~rZiA^t8eaol>d<EB;fm)_wL241(p^l!=jACrN3%cRlkr%f>>iS@cVZ-CMWK5udbZ8l@r_lv*%gE=jSPB;+|s7vltZ$_!>br@oVIcv98U%T+WW5!@!$#JA>43^#vqDdjqVC>s41-$1h&&YVIEWzd8EDgBq=aYb0_Sl+)<!2~bqnj%4!6cw2otY&7GK2}@7GFwLYyVo(U$xcjkd(eOAdxWaOCA~-e6hV~a`Mr|gg}yDVI4I%e2+r(S&I!1B>4OqDpqT}09GsQqN>5}?zq3cz9!7_7tV?y?7l>j7MF3YOORHyNg+IesOU935DGE;)ND-vg^I-qQ`)3Z4C|K1v5qZ&8f%gQHy4y$+)2YRLchW5i8Sq^SA_MLQ!(ED$pkPa2EkQK;Z6xA*d<693{QRw%?Ixc!+V6?%Qiu}?1Rk4r%1WxJQ>r2?3egt^R)u7RUB7?>x}L|#^5leZ+<-=?3%){q!9?|9v{Tx)cP%-e;p$<L0~pT;=Kc@xuXI)W|f=<y8DimuDMX@hYREb_+&!ypfk8zW{KjArFXbGEwmNPH$+!3qxgQ5cZS}#ehr7Nn-gHIM#aibt;>_5@<4bsY=#Ogsvd7LJgKA22t+i?gTnH}f(?c-0~M3j4h;l{YgELCE5^s+p;I0HNd9@wU<W-zCzCKS3X}HSa74u$xf!DLNI9tj6aR>EY2SImtxlCT3G4v@hVq;*0C{sJz*Zln<|J0@=}!2^R4lNU%IpnVbJNJ6s6t{(DP@wW_%=}sukZi=_rFS#0FeNb02nM(2#KVh9d3|N9V6Xlg2Bxud{OgbU$>Dn@2mG$>D=B$eUcS?s0<B)sj-o|h*IYJOPwVjIC8f1PmI@^$TvDRlTKSB&F1738k?pR^F|5r3hkjSR(^~v%{h0tW#+wNox|cEt)$K(kI{DMu@aByX=bUVomHDvr&7M1GTKOO#7Y!pX9foesT0D-0~`TZ#}jK-eOCqjZjf3aa-6WdD{8e4u9d3cq=15GO_&IJ+q4?rYOj4q%_UdCZP^xOg==r=TmJr*ar$)5x351h?1khg_dT1_rnY62qoR-nM*~X3^X`L*Teu*`%p9u>7Fe}Hog|%8PU(H$Y^5Yr|17U`cjxZDh?ok58g~gO;PYJ0mK*_f$YH|jSg585A|j*F3CaCT3#yapUJO5N<l=kpbtWZvozdS^FoG5%kubEJLF1%Q%7-?(WLQBOQ>>Hj;<%jy&y@-5C@4rsAf>Ph*xhb~Sy-%E^3Lg<QU?Sd``KeQWA*ryHCUYnceD9d2M*Jzq;L7zHuzJvm3D0iGOH{hm5^$T)v;Nx$3v1wj7m(P1Tqo;A!*PCfL{Zw?f6JEg4}iYx~`lZr|hOao66>_dbL|lmX`U8{{3=g`Y7g03jf;sUcOKMr&W62r)uV;_fO}N+D-i}N6vWT5pU`4Th<<{?Vu{9hwRBzv^lkCz8%H}vq=4~cHNhJ17M`zah!3nF6f~tVW>+tc3d9>anZ&`C?s@woLn6xp%TN82o{T(tYlhOPa`M-vp^6O7L-V3!gw?iM}ja-lYTy3V+DBnUS-G^|477h5zN_J$|s1fY~QSG^%tl0v7U0Z!qRyu|2`rn{TAUez`$k=db+bCTTFd?=TTI3^<*&1jfMl{B#=r$GT;`QcnD}1<T@lc%evGdcr_gZh3wf?(zhk>ka`^oElbYeRhHCFx}iT^zaM+EdQZoH6P=QR4ebw<j`}t^JU47B6XwM9HHXvuP1;|T9hsa@y<5$3jABIqLPQaGS~;$gMO9!qFCvH>OSne~rJGr99m^Vq#z{{0cF`)36k}#}_N`!@nfqc4jjWHB6xS#vi()jPFq{*j=@G{xZ0FkUT4T~7Sk&+#p~d<ml{cr|&o$?iRe6n(4r$?*l1KZnY5IgAF3uHbUBmDQ>O;Yum3F)55h+8e)Or}#W-IY5ysfOSh^z=-7JETPcK@{JyfwXB<j&sghsxu9-;R)*|NWmT<g{v#qU2e8ZpBJe0vlO*VT+YJ&f<_FOgZcrSvAq^#n<w!AA_3HO9KvNd_TgMF|e-`=TTH&WT;^(=_jZN_`Vbnb@$Pxnhh|5PsBC4<yRPrg$UUeimyo8x!@0t7md3ar&!LFCK|WLxqGA!o=8TmQ0#D&W+YJR0(o6}Kq77sG-kmJ=D1Ib_oy{O6#$<Bfs}!SePWqVc$+`@El2xQ-wIc)NE8$H!n2xj^`5Bpd8GmHJZvmMbaFkOEODZVc_n=b*Zvku0&;G>dB>pw_c^#xqL=P?pOve7oqO2*O`G5v(%RFuQv-Vqpa@beNW(FyJY)!n@-nHZUx`+qa(lC{vZ7m3ssxhf=Esf6+;(ovA-kyQq6q-p-n$?C29@cN_Dbj~!dnu2PJ!K(R0iuAQpk_)(s)wgS^ytOoJpk>zZ(t*O-Pd`ze7<6r{(wS>!g97)eA&m1%|RFV0%MC<clZEaRTRVM0ZXTQY__QpMOe$;}=h)TEL9omDxiu%f7qvj1vtTFZwg|H<vlqP+4LH)Un;YhP1yCGvZ`cBvDi{;QzxmVn+CeqSHZiTTgVY5BLA&70OT<;==I5eVu|90(&>Z+&+fsfeIh&=fIy&58oQqnM;esTraV<KU=)mhFn^ATvK`N1Lh;<xO{JvUJyMdH`__<lVx|;-QQlAM(w1MUlp6fT>@0+OU_~6F2_G{rN5QnCen~vOS&bun9DAXZNy)wb`mk3Wd>g~Ejs5+?YEV^j!%5TBxXkfDI0iZcE{z<l8pbE)<H}ZG%bPF0EK_I?;==t$UIpU-XQ3g`5b(?q+U5G?Ge6z9zMXd`mQvL=ePs55i=CY8V9EIrupul@2IOZ-=x1u`=YBC^L`1m>hVo*?q+xTs<&(A%>~VymlIQ?mTj<{f7cE&8!xVA6Ld>9AXCAfJ1FpK=0e-x-vy(ohqy`&oorpB@M@0V7VFimkb55DqPYZ0eD+{FPk(wloOg=OU~(iSy^4dk4WJv;p{xi0Gg+6U(ep2fG$K<B5VZo_&ocfY`q`w7ty3QvK&cx|_l3+8Nmrk}Irx+!L}O4pf&j9<ewzS<rPZi~dwmED+k=B;q%t)f|1ZdC=F6b=%%7Te0dm-@@E}dlS38Q>%AJam)fMouPjz_8`D}5vKkH7vR)*6Ow#Z3;Ar}iuINA+FN7hcWb<6-H7oRhwZc>CKFu31%bOnL6ZjD7^9f9!^(s)O!a+Uaf#c1;&PaImKB^G+rv%DCWIbN%qj;t8Hw(^rz#yj<T;mr=$TCMeh%m6qLpekXXTR6Bso*gzo5Ro9?*<1oFAbBgvG(mD>V0`;XHb<|*;(3pKryJ%-zj#2aU;U`!qn$C##41s8I*TX%@HKDd2&mYEh~c}j`9R0iF;h%XllRafoP+F<dt=-6?Z!2W?%S=DF~o0|B{ZQpaL$+gflZG6svDDhry{I(Dg&TggAhw6<>j}SMi+~>d*EXMOo;U^Y(6fdt!VJvMa3iU@~V2(VrTxzp`_MJD#?mBnt38AcN1tVRy1AFu(KzjXdsZ!ynv116;2jKUe?S*)?@yWfE0O0iC2NCF*@NdPI(eZ?H!r|mD~19Rm_W}SB|?floYLRmdc)<7!%BXw_W$EDVaLHE8p;yRDf@{k<b9$wByFlo!mBOJ1MGa<HYzm9g9$Xo_lr8&J+fs7T>n^_oSS*J$^svY6+EC{K*}BiERQX&Lign+@(JR$scpOG`J$jrqYc&X6Sy6v}_9K1d{GZ3Vz?w?E!<V2Zp$Ht9OfLTf+R!Os1xsXxo+r#$Uva?=ZFC5gZtQV7Amjx6SuuA(PqjMAH!ao%>7&*d<rANl)X>oot!}&I+>(Apwa2$Ri-b#{bBrcYTB9S`{-x&}T3<-MZ`x#FH32rA7MZ@+PZSn7;S-+RCc>%N^WaPN)$Qv;Y&gP7gj}TvquS*_-<`Moy)>How{-sL#yPfvd}ZvRd?TrQ^a9E9Wgd5dKJwL|**wLd15$akHcb>5nKTCI6GGdy8A47jt>0>QxYv=HN9}kog~$(9-!x`ya5k!e%iJ=dEXf@j}Da|5B?zJ0+7A!U@KpL{FcDfD+PHibqBlFg!!?EoBU`#?^y;)5}O${hEX_Q2B&OSR*swuGS&AudVa!RL0G}D#{&@GuYo3Q4P<?bwLW$o)Mbj(iS32S?{Y@*wjidOO6cG_p6~3>{F$56vd%(sWrJe+mj?5Wj!J6EBvaDWWImx`w;~X5jBP8Wuqpek$=z!JcDgB;YTkyqWW6HOlUr(Yt`1OaOdLUmx>k5IN74rGvbl&PQ(HN93KrQC9s!Z98aaC4l`(}0CLgBc-`6MI7OVfv^(}@L7|=^I)@C)644ej9JoLNbc1v>bG3Gvv2+sxn?6<`ud5<kD1N@1(eZE<7z@x$>M^IpPxgzbR~5!VK=QPC<NsL3)GXa1QCssH?B3-9Gj@j9U*pIF#oNIqU3(tsHGNc#@&dKfsU!KFH6d_FxP@U2yV^7*1w)d<KxC9dlMvVFKLYqUsarVV0a?1p{cV6_B#q>SZ|0IbXUJ3YyfTFFR|7umZT8r`>FKtT$SQwDV-A7fm*(na1{#eOe-a8eS<)bK%q$f0*SJz5Z>}IoW_2CY->xBQwsfu{5V8dr0#vbA41$8^tbwe5UnW|W)Ap_N=-Ogx(TI?AXCCJ2%in3(2>fIfZjFZ!r9lz?$K|9;jRw?E1M#~AXkH2H0Ggxi&q+)i9ikQkP}9aJ%Evh8G}n1PLaK&@a*ZbnCN_W~QIaSQn@5eF42S#@h4PMzUx%xw^RS(XfD#Vc5<}OKK0z6P4(Zy1`jB^nAcq?8oa@4%1_-Mh`&&B$5E!6hiV0u<tQN6wN}Jt>4+t)S#HH4V;V<etBPaq1=yn={cA#Pc99QTP$|dRoPF#7lyGrMB(vJ(Dv)d4U`|+-o;~dWyPPVzp+UsJJz*AT3aQ>H5l*x{nL0T$k_RHCOW$Xz>hU{Vs{>M;}(T_pXB<u#7Ql3oJPkhB4;6>)>zG8R`UvNwi)wwMUUQ%)1j|Be|D$|?fHIs#aq~=)F@%KVn>}YIh{JWhh=5UJaiOd#Tv{x!_0CJH^<RC=X_D@EDHYtCMNSl_>TMO+j_E|~>QV7)}!DgcT5Y!4*hxURw6-D}A0=|MC9SN+<%p~!3_e$S(W1!19vVIlA&4?4701bbET8?8)q6sfLVtY<_if06e4CFPYq&Bi7_QxdeP4R<ljcEHt%7sHtF^IaSo|Kg@Dy7OtSXZEs_rm}@O-29`W<0?Yf`~B+7J>%E(GMx9#Pl@waIlH5F#AEs5(medFn}88PDh8NeM^#JHav_aCKfBJL4vgyQ|%k1O`QQXrkyKIGN~Y4JEnnN#LMkY^ULE}H|1nqP-Uni4aq^?ISL=G-3*7q0DF=eC~rPt^+6!~tY98Y9X5Za`=BgpSBl6mq1MjR@QRXawY)dYK>7)a81YLz3r-@`kxu&uHfhR<G`74?^y>7vMJogzX+Tsh7h_~r)JpG+_35B9$8u26OLnjG;fQZ=W$SGpXr5i#oMCnItNp;gJZ9vom!FhI%({~^{YbZor;c-|)=uU2bSdlGen1;?^<KB{Lq@>toCYY)lT|GiVBttF1GS-K?Em?CMcX54`?3lhRjx0d=irFF&eXKQD=OVBdEeoN;`1y@@y3cGi&UzfmG$*BD*RJB5ZPC54TIe)uimNqatf|lAg;Vs0P8J+>TC^+9foH|w&0(_=*W~Ba4vH%p+2AlqSz7*wK0Z@@-U*pB(rB^Uyw#QC*esw6J%;s$X4mT!ZW7P>-e=l4G({={h{kqvblUZQU2D^m8SH#0#oiGbm(cxPga2cEk<*(Sn`d#COexJFrtJ?k&q<J$gELBL<8azjVa(BfweE3WE-~5=nQNx+dtbf$U2fCf#t|AAky5ydJ@XD=)>jk*oaMT?~f_w(@11Rvq0>91>s7>aIjv0&0i%3w-G-R&WaNpfI5H5xL<v@upkOoB%+#J4eFGpIK~m~Wo0@WIJVjeN`d})LLC0o_Vk)%AIcGXNhCb!)<VS_^aKsxSf^Obd##07!nDUl{S)HEz*co4VUDj-fo?)6Vdv(;t|_Ah0WQcg1k6+NPRVc9Z5Y4j3>fX!&GDzg%+nW5Rs@-b{Mt*UuDyP|7R(1GNQJy6g^mMH$WSRlUjGDd0sC;*<)wKsyD`ekR$2R`?|5#QW170J!HV7yl$}yXrWgnqwAPWPfnyb3;a*!+<4Nonm9U|(RLCy_2Er6#UVFev^&EeqGzttE)_UKtb^@a+6p|dnKJ(bbL$+zq)@H+g&48`_+g!|F6}!EnEmIZ~c63o&LJ@g`?2orA=&S@FraWtjYA<Ru)IYZF=!9~;p=Ga3;afJQOlI^ydC>YqaKw=3j%_tcweN`p@BTKQENm19{1f?T3@T)Me&GF<fQRoz(F!Qp{3dnSh?|mHJ59_oz_L=&RH~iw75P07d35P7R4}ovVvB1@cp7VI0yuS4=UxWKL@T;gD+^sPlePVMF7^GC-V|fnwWA_`l|!e#Ggf)hH2*!4tOI!HM69K~57SmmieQa;3YL<GvdhSsi9v$=7^XkT7GuaQII))sGy!7GEkOyc-JFaL;oPWte=`hPXHkEhRdEHJH{Sv5U(q>8emyPIe7Fmlds@8f^m4f0gRn!h2^>jzi!&?7&7PTMdI<cr-NA1~ZuY<RV{i{ZbMhjrh)EeUWY&gwm5XA0VMi%syEhCHyV07X@ZO;IK)SeZ11%#Gkj&ucu$OdmYzBy40F!5%Ovw!VaJSjuMsQT?jkd4^635wG5j^!W0`kEP<(&Tz1xo)Om_*J}S4|)=82SoBE1ThKo`<a@BajV!g#K9YGYufI7GA1X<D1|7?2d*i-}$$P9KU&73Y1OD!HZSp!|{B2({vPhpNFaG5ol-G^5g|+p*e0+txHI7Y-ijdYR4bh3zB2^y`x}F8!r>CCa2+xStC~sS{iIvKuKDaFqK=URZ?VCl(GgBp5m@3WlY<{+UaJ)7QO!sOMsG{z_PK}aDc;Y++Qm^2uj$=gb^cZ!?_HpjZ^S&hv5GorQe#<Rlv-QHMuzxiE2y#WKdgt$8d;_;c`9<Q#(>I>;0q?T5WbGQ-i%D@#qW1p-iU)Qp=oL$vpG}W!L~c8V>jzrw2>wHJ}c9yQW$}`B!WR_wV)s8?g^_u<44JItpFq2a61WF_bCP%X1`5TfA+wsA&rxLmA(G@!`{OoykU59*V`XV+@)v0m011@}fhqDPX80@s4WKi(+IGd!IX&iOBY9N4#cnv^cz$)y8ab?hFpP$xAUKJ!EjU17Xi9_thHbAF6C&8?3spi;@~1u|%+6ptj9Ycf1N{_IZ}I?YC`e9^trB>i~%6q06skZb~jC;*`?)ZUC}_y3AT-0)|vp0S=+;8J2bd2USkw?`i<68KbtMAMexTD})MqwkIpY3jiy61NevbY5pN-YcG1lw^3^l=HL`)%c&sPv_qm&0X<NRpCanIO=qt2HQr27*K^&XZ0Hlw2fN`Pp^&Q}yrMEJBt)d2fc*+Wh!~^*D!ub0a4EfFF7+FNnIh5)^{{hojdYJJ;18rYYwPUFU9MG_2-Zg+Byq6&GFk!m(sHYmhF;^l5*ukN4ieRCdUp+Wsba)VU9TMj`&$3AdZnblJ$o>k-=4(>(P7vJ)5X`d;Ht6-S*GFgvokI9TN5LXpO>ck(2BDe#e@Qb*UKfTPS-*Yr0e!e+MdIonp)>%yL)!e<!YrC$#uPGkQ*FUwn3<kSdNmspa*@=o}=gU^OqCC@_|Tqp&~Lz-Juo}?6Nn$e&NeJALjEm0!%&O!2qadCNYp^(qbK7SDOHgdG;DyHkHp!yJ!lahw=yNW9WGdy}BYrR^zyEq6xUbQ>>2%<0vzY;wI$60v~Tap!vL_Xj>kAiQ$kbD~wcR7S!I`lqNF~3BuOxz?>kgS~KL(;*nfb#?!jCF(ZUTTaGC$?&g&^VW%f}8@r<%ICIoLSUJ%oS*TDGjXp^3%Ic)z<vP~In*eEg3c^EXIVB|NKH5~s@3k`@h;;KFT}|Ro_TDh~GzsIt@d!fWy5@QCCJZlCm8QQz6iVk~`cHaWp$&`*)W(3r>|64lr0L&beA28?q6W3CTbN4W7^aL5njV3=G$gE+XkDEL<s2GDX}Stno2=nBzH(YQIBpC_cbvvrG#7%HS)*lSUwm5Xk)LGXLYArp#)u^WX^LCPn@=i;)({EJ#w9ibLWdBCW^`QD&>U`zG<sl;j}lNQl;qrkQ`L@Xw~Q#ZT!I>jJ0}v+q^W-2JT%=?7ty%Vw^VtV=>QKDW@o#PFs-_?OE68hf%+J_JmUU;)|S+o!h^D-N)r@G&r>UvrU#LC(q+Av2_-#gZR<OR&HAi)h{)skjglclsD!8l`_Y((0!TNmP$8l8z~H#mR0~-ak2(_9K*_+uU9IAiAYh7+-YRq#lu(MZjQ<ARlo{c1W{Puk)+3X2(-T1hFOyun0Wbhp&3P3fQZRu!SiJ=e;l)p}|0jOSY&={Bn{_!yWBQ1_ZHj0J%G#?P&9b_HDX;iU!ZS${61^-YFr-{64(r!m3RAzKpwQs=<UgQ6rHS?5(iesECU7joyxEeqK;={#QN_0M&tCGu<`)<5+YNxmBkRX~vfK07PmNn|lzO`GmmDm*=S|@oziT*fAbA4jMhkw1z_V;7Kq4Q57v^Na@uMY5=t;GLZTnFVgm;RM8+K_`nER<fD&=38+dd=DIC3Cm{fFNSkg(P!DQhLUiTodjVz@ehxRvgdU-?z-;5mm~ikUq@A4X}zd$QLODSvS^e0iQlvpTeCIftG4r>^tzltg9;s<v7FF&;=rnRq|u1BQB^$y@h(h4Uu{7HBz-zx7i=y0=v5z7Cg4c%Ehxmgqz;23zy&r%awtCafRs@@1>7WPKuAYV9(0CWWg5QvNCbV0;DX6brJ2FC1c4q;55%qnQadF`}-=gL~R}L>IO01%y@G@LD4X!m4&bSmn5!L)BRXPDexF<V<&lv8kbwU^7!4cokl2xOXe$>2ypjn3xAd+Y18i50t_5V{(9PP=nC+xb~v01vjpTWX@%_t>Q<!jo2?X9YT@0R;~-|PLL8JhzJg-?`*a~bP<%vH_wS?WCa0tTj214m_uS5P{)NTTvBhcol$Hutbc43VNG>B)(IBn-!PI-jSE-Hjw(%xns={YRs}JL?b&65yl;*O8p@{P8FU4-In-==H#nKd#W6O}JWQHMv*qx361CWu+hH_k6Lm<_>*eN${Dlnq|DMceyiIKTC!J-t*QWfxWV#5;4`}uB2>4<#S}7P`GI)P*^iR2#^yYi{{0=&;y7*XjbU9L)m8HdT+FM9rX7=KGvq0pdCoH8rY0Zs9@FOL9DPZC*vkgClIuY>YSuQz?uMT*8i^}+p#J)lWeMq0eP_$x09!`h+*n1*`MbcX4<|o5LX3nXo1q8Mk)2K54fIY%mJsOol4WsQ@mD?(h29T%w`p7BDanyTx@<J>b@-46;tTWaSldP3cf?aT&{>_3ZF|M9qbMT%yd-<_hsh$Mi!cjoQzO&P!=v3B8R7jgg{6Maz!c?ZM>l%SspC3W!nta!W;O;+4p8FNR8TA1{><<~hZSf7o{_jv+OFAsdqvy6+#5>@6oAK-qcss*+spMa*`Z{FEmEDT?#$Beq$tXxcRbc_}=pRNTjZB~Pb)KOTIpZp$o<;o6Sr~D8LgbxXcd#Jp9=kw*TCq<!iUvq?u*>C0A^Urc?!LG4iFmpep>xhxfs0dnJ@7oF;(s$g_o3U_ac$){TE`W&9LC{z^aHSY`Wt*Dyb`ot=TW9`7h_%}zUyX2x;jlQ`5LLgSsI-RC8vr?rSxQL&6T7Mc6KGhjKX;a1$KW-DY^Aomp;01fZDeAo!S&QT^G=3kc&wN8mLFKkN5*pk6ulU_*cM|7y_|F9%)Z=&W7-Yw%D{N&(cd2pzsV$yh@vQM1_%sP-;MvhNs^b7H9YL>a=p7J^6FAEd8Et%1ZCo!6|q(DNk-b%ZM{UF?o5VcmwFx;iuoEj3nN7pB|`~$Z(U~pOv)IXh-T$wed;6{5^}OSp_GzN5t}2DSr1#a%}SyGnw2R=pb5kvaT1uG$JC}ejia;$-;jzW1JRFG=YIIdjn7{LR0n=f1utJlrr3OPq;Kx;P#XETRiCc0ud!MfCd8adkC1=g*XhR%iS%grGiVv8Bk8koW40;aQNf@z%8AUXv9|5<OtADPZ)9Tb53s~aMAc|g%`2J6eV~oWnLU0OzsE%D?(HhHkbNoQ-+tsDJIh4vJp%Ezdfn4KFWHRW7iw9)|U$j@X;u@z88HF+_fc`u&lO#NjR<cHekzfx`xuQ={%1kibIOclxTm+()`H)j|BR}5qEdzNHlY|@jLorTN(j86!gx!I0LI|F&F}FUy7;h^Ac&FPtLxzrM^((Qi+eeJoNxWZ`b#aC+db5Oqe!|vYSU01|C%tN8WMxhIO1`B(?_WDkZFp*Ayy|9eA^@P}Xe~1x@1C=^6>3Fk2)ueYNNEn}r4Gxc?uN(@rT4YyVb6nbD)uwWIO*@~5H7cGEo_kTxCh^OmFaRbKLBfiPL0Ejz9)n@j<rpUP$t>U~Bx*dTazm{^^2I;5xEy>zKEe)ydu>NrbQ!G8z-<txwOw~?XW4u_2BN?|45N6eljZ9^+pxj`)F{sT>dvWSUtBR3SdAotp`YxHZzI2BV`Bwaa5O8$`+tm+=0)5;G@y_$KLN#;w_<1FrFI`S1>^z4?}a`1CW_SQkz5eL>c*vOks5&%&3T425=6yf6j`xaa^H+m0PMdEgE`-YxL6-RieoDQaKR44irbHvgw9fznv$@x9A-1r`uo^0Unr&ho;1Zq0*<Mp|>6zF?A1vtml;w$h>T>+4XbA`dZ8(7%ieW)AS0R~ZvAPPt+ro8~rjEEkSxOFimjCFe0%klxyRns93M~@pXu`;FuI9_|SjPYTDecWvd$I=K@Lw?LC5WZvy92%9bZe7d5@&e?)r`N%ejW%-X()Z|T!S%@k^Q|Pjf<N$ad5JxKZK(zjP#}LG*@V4d1>&A%LqtHCC@J>wbJ*;`H}LrVpMK;f9aPFqLorAmidpchJPRRpY@W|*73Pl4ic$C}?=gUzgD275+b1Ba)@;X^2pTM^&q!RoNI3qdzj4HA@;;{0Jn#Us1Eo1R4&7M&CxCOM+Rq~`p$K{5mkIs*q9;ZmmTagCjM!q=z(}N<>dg4O^{ESVg!l(CpwZ=<e5Bcw-TWVzdILXh8an=f!dppv&bAI2@(QV7ip3QTJgWNDn41!F9-Ky07=w6j=5ZzKG$sJ5S;X1q!!u-W07y}7$b}{WHhr%$FmICs0E5kw8huj0BNulze6+g$TT_Sr0~h${|7&O0?|<^nO-V^<5k>MG5&{Dypp?h}oB)jgO%1>Y+Mt+72|67mO_U|_Kqum9P=|vK3h_YA!^Vl8mZ4CgtwnH}qYhYPcpNkt&}dxbs0(+%g2G3ea0DL6LQ&ClY+yjnD4v{vCQOr%B2l}RAw!0f*l^rIn~IdM;9&v7<HAF7v5**$A{`!+f{jIr1W?h06w$U|L4^AzK`>$PAfljw1TkBJ2!WOuz|cS_1$oI)l#GvS&SCC?**NNQY3kaChQwxb5Q|fc15uD9P3&Q+;^5c{4wUN9XgcospdgYA*-_N3zr2?b+0vz{>9<rjFIRpuv*k#m?sbX%FOO04w6j@%-!&66W6{)Q;P_}1_b3H%6o%qlj2NLH31Y#b0op+E%(=bK_?hgxs(Jc}-`#B2GsWLZ_t4SZ31`1oDbH6$50J?yO$CDj2_6m$ur-c}f*wVAb(o$TlL$`O`x3ZY?LDGel1>10Ct<=h1)aLggqvU}6;69vm6lldzkX%nsX|G%OWo4Ut{O#;%Uahrdv&&QWv*;z=G4e9J$XGpd*)4%Ry$M1{u1|c>}1RA^4hzkC2jNav#RGV#R@W4-15$r%cRr&=S!=V?Q-ROmfeS&o00PW;pS(seg5euulV97zPtbCVO&VqD3E?er59`M*6p>}V!OM}*_zVoRzY2i0Scm#K-tKsNDzPvK9weo#xy+-I(V6bpn<`DdGlE;%JN_&fQzX`7(^rzu1dO}QIyfH`@+@x&*>hq49l`yST4V|>PzqJE7v3I>$^MVsz*p^eOylbU+;f+zhtVu7~)EcQQ0H2b0#Auuj)#+4%ZVi;t4OSe;Gr@=WdPMeIx9p|LMzDb(bc(roUz|y%t6djd!dR8Vqj$2#Nr+U;q#n7K<bjp){BTK^R1t9|#C<|5>85)p2YL6buk5ubIT~RJia>gG32^f8cb4m0-kf&PJqUt!|IB``E@9Wm$!g*+@2LZPlR=HyuHZE#7Yvjn`O+KrhfW+~o^8nqjRa8ao|AxFTxuy8Vi1bo-_$`CM~Q1a8}A8h!<3F~|`CKt!C20{{uivnc~WbPv4*;^}aig%gk@6vW2ZF#c(W6gCqc*7G+T?8fr1NUe2O{W}(|$iyF#t-jwQiG8Q)apZ)-dx)Mnp#UW^W1~XB0!ZAc(^Zmd0@RE@1ex`IyK_TqghYD?`z=Re9cI*~PBcBiA8}(u$xFRxb35A*Le&0L70yEL!JuCIB0^VBV#H~N5-Ug=B~4!Jl$JvE!5`5fwlZ80l+IPRU8wV&Ds5BG=V2<h!N`goZx|R5sA8K|(+*K%fZ>cMhg~DP&(sT7;pk=Y(C|H?rTTB**lfkRM+pz;0(9g@z1ZUKZ1)iBL$tve$2C6kzu&F1%AQ$PTEPHkJy)_YY=?GZ##zwyx0*1Hwvux|BE{BujGw8F&Tj;uaJtVo6y|RXZ<7#9YsKoxfCx2L#J<XndjUp4Lmm+e6@o`F!$`w!a5d4CLD#L6iax|bk2>>ds=$21rhs~kAi><Y&w@gMZLocdqxSE1o8dHHQ#w7%?B?CV%w)mt!dDQ$2b+mpxmR>W1_q&We<*q<D_Bz8Ady=T>1@G&W0o|U#5Nw`eCAzUTG3|Wxwli^8jRR6h%rnET)0^Puhlf(?UYD(z!i+VUoy?ucI0l+Zz3E;dYh)q2dC`P?c+ubNkYSPO=BYu+|U}B_d`nSpz~lOwgP>kv(zMqrnKa4E5SKu!p<7Rg{;0#d_kHU3ge|g-SnfIFf<7`TM;8Tc;FP@DaMjcyasZpzeEJ*N9fTiNV3N?!EULk&16vF&K;zFAUwT@+p9TT5fUu>+SZ~8Oyn0~AC^O+Y^e<u3~i+u8n}^TgK3hQbXD5r6gTl~32ZBor+7oJvy^)s_RVzkL|z3S*gqEOI5idK7z6l_04t$KiDui=RO6ldEm@e95R)32396D%Iw{3s!l9t+c1fr{Zg6gl&Nr)LL0KA3E;AMkc5ArYFMww@hN2F=%TqCabJ`3%xtF+_Zv4xsy)TXzJ&E9iZA`I<{I?+y@^+tPsfM;e-~zI=`q`L;qBF22T?<rfh1CEP9m{!K7>W<4WxkriMasbZSqc1fO6F!9x{0--_QTx2LrgQ~VB$n)h>`yhYV}?TQ4|n4u$pF>lp!_{-5LA&)lCSbpvQ^*iS&^!r-oxL%v%l8D4T%VbrX*MRGil@pbYE<g0UWs$vBI+zDDB?8$pja?8uN)%MV;GC^189;PFhv5Lmcu7Yd6>Cf+Av)vD*@iM$0$LM;8|%()U)I7q!wdG&kk1gJIURj33SkDE^M9zL2d$59kS-taV{L%cX4#S^*=phy9jSIQ<(8GdPa<le~euDEIp`m~pXEn{l|lBFj_RG~+!#Z_-6EfZh-H)H4M{Y#uI`Sp?`eCjiaLOjmdreW^gro}KoHvOX~u5-h=Ic?rNtlSK*Z?aw*8ofhF6Kb38$>s(Mm_x^8$TfH85}7;7lxB_vR2BrZK_f^EgW*CWRP?f897H7Kkv<_7d320L$vOHo04S+)i<zU~oICu`q~o@}Tn}x%+Mz(gP3-oOmDS8e=!wG@c*t?Bi<9UUAOrpc|Gx)xh7t{qkcsS(-PmY94c<HHRjIF}2(Nl{-i7in`jt`c!d43eIOU+#hK)@4uhKI*)QK4!9W==-r@P-}+RiQJT+@_meT+!V!kTnse$KUs_y-T;@M@&iK?o`K@bp?CBsl3&-naO>#p#o!vLk|n%Wd?azk3fjLAQY~<=6I@_a<7JKpXHzqy^cB`S!&8DL{(Kw?ywa{Oo&bj!ieWuP{-zBD2w_^rsT(x2OHbP*si)y159VupR3xdES0PR&8`V8oSWn6|WEx8+6=RcAd`7!`#E0_W-9Ot}Bh&Z}_an|6fk-a1J;dhaI}WRGQB9y+Mx)f%1j*?ntoP@d8TWrJI#Fm<l=2x6#QX*YiCrWyiXjTED@+Du*z+_kuR&)9Mq+CT|ZdB(aeig20(DqH^>$v077PQs7U4Z#d~LHLQesac7tpEuORn#^GY<Bt5<>e?`QKaAp@LZy$reN7%PeGCQB~bS4bO@wq%6$14{lpIazk;b$La1G-XIplxXM-a;r{<+BzSd8Q<@p`zF63N+Lhow@#j249y=HoA1a&3hW+e`PI~Kll_J7w^-=R&}90n*OPd@Qu^#<lJ%r-?)2+>O!CinY6W4`~4ZDmn$!8*53uXJWabWr|D0o5r0yn;jJBM4Kg>Q-LdrJ2bpju_VdO1p4MP;uH9>MMvTI?M!&-M@yirBMO2R{;cX5guM%)~uN^d8viRA&pgmCZ&}nWkZZNcwj3ll|$jqh~NU5$INUB;jK@RZ@%^s^#lm<T`2AtRZS`ZE{p5j4K$Cb0a#)Nzf5(kxJ+2)6p>B^`nRE`&HoRTdmVt)-pyd!=@YktB-r3uS7dWjtmFRh16r8)(^Si#YR<0`ZJ9i)SlX2m(HAWTQ#U6Yq68$k3zF^0027Wj*+{m~wJcJvC&vbO>{cS*e)Hjv5wc$?{sIMa|GZN@GMk(4OWNE@Kg<xmo>Yq{rbA;sIm=7O)NDaklN+&ZcPlX2rsM2<ywyQOpU!S=Fp$`j^I%VnY2rq=F95Q`YYwKI{QLI)mNY;hFM?UM*Oa<+NZpoN-un;M*r*^=ikr_LlmHNqT&?LDVxcB4AFG#y8ndwp~?DLEp;ajR6ZCd(vlaVA6|opD=adNlAC3&E*1rZ^miTYH?YQzcyNcv#>w+-<39*aP2+1s69W!nH2J;i|QceI$THFbP0l<Y_T+uM(PMhL$4V{)A<KF_$}@X#oq{;5pfXz-=)#!1UvIe;yJtkG)9S5YF!dNj3yi0Mf5BbmCm*ka57+Tcz&G>yT_i!@pDK_$QxD>ze!&)b%<&g=bkIZfawh+4KcNheZi=0-VQnxbtSiPsq?J134D0FnNe^q!{H1WG)fdlJnw1W)}o`g+uJZqSSOYk`K9I@Is2NLrMzs07TC+K2|>y2OzIq##)fezj{)Dik@L5ylYu{vl+4+81`8;%=Xh~<$Z9TeVBC_)2$w+cNQU({Jo-qXE>_)mB`4b=zJA{`S>0DxzHS5(e@q54gKsTZc1UhGnyu@L<@Cebdio_b3bj)ne9dnr{eH}P9rqZS)-0bWGohuw4p|<0lHe5cOqrf$7N)5WUgx=PU1|HsZ9|5b5tka5=_|ji5l_M3`tUvV;~xYo%~BOCk?en>X3il8qVzx7YzM5*1~cb<8a>Mi<2YsGTOB5=I*Y5J$?NvWrpG?GbXD?gCVJU*#7FIhA3cD5+jKYDmYBl?rvCZfk>1nG-|JRz6XDlKaWw$4TVQd9pt7pjMC{C)vnxiFsL7Gkkkx}kn!w+Ci+&&G$OODpyC4DY01r4Mly}>$`4X(_-{EKJbMsc!d0gPp#76m@K*_ca#kuWLal3?Cl;D22Ns(sCcbw9vjg7sMFlf_3Cu>hbXKTvU!7OjG5u#2-dY%4SjdJ^iEh@W<ZTS>{cFnQyYk9I6DksWVjf71>pr;_KEiRF`+_piPUZep+9kK>AtWpt;t{>JG6J)#$P(^@Lt94rlHC=s@1&i_Moo@xLBrLeiS^z%r${;N$PLif`~j$VO5+Yb5!)yhb^JfPOw|;nt&qeG0JJ6&KMYc7H|P;88dB~mm+4ruvuuW+^cSjDNPQ$8qBO7=@ak3MBh?s$R90#hE=#*YChKiHXpT+jaky~nZ!3S-;_;+Oe*w2w5D=JIP|I#fAWw#OOYFpLbN{2vBh#Ay*FfErK|MlOFnPD?<S{||fRbD*VAj0_VvtwK*u_xgj;xYgU^_abmts?uA*=$1sIlH;V@nFYo7dL;?gDdoRXc&>g&Jlv2gIMY$Cln`;G+fP78-{@hyw`AVbSZ>J<YD3J4Wqkj}#Oj6|yl$OPfIzwOI-TCp^-LzqIOE`9<5E&h{`gJ_E2IOu@>DzZABx)B~v7#clXJkFh7x2^f9~@|i5CQOY7qu+{y;Xm_lg#!`I>#do`T(`bx1Cj`QTKOM^GBQ?Om&|TKc>O3Lc2Cg3mTsaB%JwKF$J4%_q<>*VBu7D6-UNpW{g7>y+ffMc4J-OvmpZnSbbfiC@z`7;);X|P&XUA@ZP$HQ%FOiE4M})R?rodBB<x|nc4ySF!3KLul3MeBbVS+!Mv$R(-0@H%wUHw8MF~mAt)x+q8F<E^v4u<8#FRo0j!Dx=J7<*ZD^-ER^0QfMtFg7$f56^4qbC~39xriyk#z6%Qc~kS`9M&|)H^9>$Wb-w!+X?Y_4T&J)9RaB`6iCCwpqtf5DLszLB4Gm`YzdcFKVocslp2L^z=|v>kb359<HVHZ9VX^8oD+Nb1*@7_O~Db(2KDp~&xKdx%n$_-)YDu&y{(n;agBP7(CNbSUR7u0Peo@;F)%xcj=N<g=PcD_6}eXnY=L;|Yip`(?UVn=$Met_HEN?`m{GK;6)#%Mcms}2(bc?hRooS3K#N{W`NmQBVX3HS!-ibU6hHi4)@TPVADZMd<Ab+z5W4pu?nFy>Adv^uoFc@BnsZ}4#oEXdGti3%C1)bKjx^qpl?XUvW!c1jrAjFD^tRw$NKk96!uQ1~`Ue>dTMj;`8uqtbdF;OGiULi#TT$ZfLl^wjhS;wgfW8#xmTq@Sf~iBw-K;zsSQ@SpWaXImHDhmDfw67mDP*tE$)G=dWq(a>qDy2Lrws&a^7DB2h&U#+V4@Cr5}G$%;8me7z_48>s#eD74?9`Fi`C2CF02R9FUt{-AyR+Kg$jIOxIJPZ*B9=PWTR*Y;a-qR)pc73J`N@Rytds@yxth10>J`pe=N)fBh-oU$3V_v4}UXmohuIpj9(iw4j!pfST@g9*}1HnkL+Es9&NSP$mzy476hS7q3MNZp)Xrc3tD-mQL_!bA3kB;DwILIwO2Db?7u5bif(CK^hW5Ib`a60d~m$$qbUkSw_J&Xf`i|dj@~H~e?K)Frs@7cT<rAZGPQp)8j~A#ZkH~yJI6@pe$K+wv}d%*LRChrx-g4l^gwesMy&CD?I4v_{n&a}f`!1w8^<kG6*~?<5kBzyB~`ZE_yUL-2;Hl{+pSpRTcxjadO_lMk^>Y(T<eAaJ7!mu|HLP&?N^ARfuV#3^U$;iYLY+)!+7Le7!<*oWa@+~l@+=Ey8s{I6E-);K~&%lXT-&5nQB6??p#&{MG!y6%KcsI-I4|E^%+#=8%r8*S6h=`z;TL3&1iWB?;U~^BxrRlOrbS8#gX4`xF+kJB*ZX|EmVd@ino=?BEw~~*8uqM{)<uB6H}PN#c69sO^n_?{^O*n8+;2BD+!rtcGw_P6-`VESx~qHr(8lZr|eLW$S`#1Z%UsIWOeMu*D+!t_lzw6-$BY4WQi{HGa|u=KH19LiziC6)#zHJ9?gn9p<EWmggV9<f$@KGuoBEFv-T$Sj%JCjtbMR*Ti%R5snFI6ohEc)M{PSWL*N-EmQZ+%4v>QHBW72$rXPk|^VW9)ghTGHCfBwzVfWo0Z6br2Y`F1dvf(Gt=U{aBIhYQbA5%Zo+GJO><A`eB6_83;_7Ys^ARUkmx)IW!N5DT%?}s`+>8*wdrxJ?}2<`fqsbIIwr?;Fh_C&kd{czk#lHE(1ot|dXlrVN6{=mUB7YFC;hxzWDE(<xge*_Laky)VKWQA?=DOT@uug9i)N&|lPns?N@7DcA?r&LyIAqcUStMg<pBj;{kn2R9n7qP`tm?44Ilw#LrR-p%eLIr#6lcyqmXez@(<KmMQf9A5d(nA(9KH5e6OP&6q3^Tq5xo4&nlTDkLZAtAZK`Gwihnkq+;xAk5$8{+vE!SQeBIb5596=IZ3R&ZHELTS97bC#XZ8f!a&B|V2oCemq?kAQE++{1%`gDux+&CfpGKz6y24|`*yujWqh%Ld6XuFs}+gq?a_0|1@1BDjjE_Cxacxo%OFf_7T0No}+!OhWbnAj6HCvVPfg0^WGOfOC}^VCQ@O3b5gkFnxuACFQcBl+z_<Rc~dQp<M13O{*JzwkUv#{W{p$JLZpL}8$>*K!r&#H`8AL`-6e={7J##8LZJMV9HR;1HJLE8QHI5s*6D!p=f8X~N<vZ>qW^(S#eJ%E#im8!-hQ=N)+9nP6p59=3oakY4kUUZq#mAn_`p=k+ZPZ5;DjbwGJIaz2_qDxVp{ZAt`+4*vZ>|6Si-o9EIUCC9(GCj4m7p{)*2VL}n8AukB!svkl*e%$Y>fSrb;Vta1Qx6$r@y`SA)364pE%OcBN3pB*se|3KK>l4}8%GRh}vA|hFN5o~HIDV@3MUSvPji$p_7{K1>u%$id3(^=cWDQ$pu;Mw9%@bDmK-A6}fU!>n^-p*~fFDbl36Mt#d~xx)vp)zY!K>h0&;(j}g0JZt%PZOPcw%@{MGYhFzYcm4n6r+DK6dX(lR`Qp1H~~8RSOBbOSWtB)W2Fes7Wo$6tr$)PlEXhrU72?g-Dlm9GR5Ryk<G9H=<_|ge#q7kY*Cj(DlWRDZTuM0-#d24TA)L>n0?OXQFl4Dl&%%CxVz%ZTQ*at&+?C0DCdFWh6|H<fctWQu%+#Wa^|_5;p_32xo@~m^w}==8PHshuEt7m$CV1UX#@6%mZYBP1@-6l~Cfvk5)(uLrAH|I>*|Iizpy2)p)Ac+VIrJy4`E}RcaS($=o<MPB&}$$ER-CNFMPX;`sybi^x>uZyP;}@w!BU_K?#QIDHgc%cGBld&n?lN@-JByBQEkEFGIsD~VRAqQT@^AO$IiJ8C``z`dXizx&M0H!y}?hY7?2#wz>?T5@qGy&7QW#DaMj5OqNe;53C6d~xmiYJQ6d6#}T$b@dW$Jdp?m7U&~?Q`hjny=!CB%P*Q}iA=FcH+!exu8w>$Dtl_|0zS;K78?|^(nh<YtucVuY$Qd0p(%n4ZLg=$W|oK%agp9+iVdhZ-Pbql;hNg4ZdsT@rQAjurz$S^<P~F~yorz;hfLPQ*G9Ig`W%N!GT)f{u<*5eAhmU7Wt7&;e>xw9t_>0eT*dz-c`Im%lQE-kb{s>SPG5lPoZ^k*%l9Vj*|kLC*LvNQk@-Z~*`XtT2)ioFfmrTJdb1q9(%yWDjM`>%(^Jwx@ygFSHaBF*d4egQv!+XU2*z2^hiSEr^yOjKG|ui$ar5IXw_4k~N`x@cHB{L#y{e-WKkWj_@u5U-B_tL>-TYomU+->1WlD^>pvnDj4l|az5IxjJd#L<0;j4tWmDPNDxa|d=Ny?}pNj_MvD{-EvA)}C^V5P)A=kXR#pZi#~!bcr%Z4srl<DXCofUaftOUoz|C7D|(r{XF+f77K#-C_Jr7ypnfK3ezNU7Dzn8J*JSdHbTEu6sm9(BpJorG?)}z36L^h@d<&q>tj~tD<--5f&5P)lJ==?a_W7poE(DUS+h2H3!;)_3?E`4D5$^472aH$h<kX0PGiUrY*QQ{)g`)j=ns*-~IfBcjG@BwQsc_!BeWBnw@r12*$ff)x~AzyN%>rRVITrd4aGB=ZL_J$gmlp#vz2)7#>Wjlor?42LFEuS@9~|fUKnoKI;uWiEbQ}F*GiUoS<V8zkqtm2U1DddQ}O1SQPrh7$H%GD0pdYzasIZ1+Aj|&Bc}=Yx1BgM$e=IK<&(+1+n^?AkFp)rsY?#>HSa<t1v{X;lcoCB)~sE5h4lPx@1%B>T~z$kMbQ#qT5SkgN3-;6T}H&_?beL%1$woaCwJDY8@w38_VG*=BIddwlSh_ldG}z98ob^nu!RbF){!%sBK5pY-!j|yRz{cVJrr|0&Hqpg3?KIz1`Ey;gW4laHkQ1jD99;7#FBAXxI6Lj9F2&h=Rnt-NB?nnax4vmLCoDs%_%?SJqPX6{O__PD9C-nh#2LLRKlbPUo@2lE_HA{?cuy_T>c~X^SQ2^%1M&tDRt!2aTR>Fx^1=D$)AnT<x1wjHPUNeMSUd-sotpfq2DFS_ha0=FdheTc_oaTBytuG!XWfhRyD;X5pDF*tPKNZ|`U+9>hyXMLn0|T?!0wAbek}E!v0Q1^679c;;lS;ZR$iK$dG%Hp9ndw3!)huhC{>c0!OJRWi7&RDu_$b2kqPgK6mCDL$GpE5NbIXUQMWvKUGSk_h45K@!f%7%PJ+9V~oK3;7vemZ(6!bxp8_K^?cw;|#3Byn`8wfX38uQ+{NyGYZ70+lRr_9&q@sHd+4Qr)}<QMQ;o?2llT_i{li1Ac3`Zx<8T{L27(3JS6m?3iavr9_-&df-<KoeKx?W`RJ>n_v%8af*g`(;PA1wr3F#JOiZlIRg1`-(Y{kYQrHbo&FontXL}ywIfHa}Y96OkN(S2vpew!qE_JJn$$V<OA5JCh$Lj(KT?U)L94+zi3K`osuS#pPZt>>(He%60=tdsAY1x_RHollxap}69Frd%fZt%=C3ML&bP|p{sW|2ZPdk-km*WR#*)uE1OGP`g@zWhY2O+ul-Lb?1UGN;<h^jN{)!icdwYWp?v_F8BycC*p{3LT*5)!%<41xnVyKbSB3f(-&o>$>8%0~ng3I!H};Zt7Q2{H!c`sD|h=p8$c03hyxbD4WTdduF2j{L;7<-tBM1q=KqM*|KG2Ryu3tj_Bf!w0sbr?QETBsr1HeSUw8zG$oAu5_jKv?{6E(geIzV979k^M6xrqKN%?*@pq=o{D%xq50y7yFIxcs&%TF7w+k&HVWV!Z3NJE(A-HU*m6r8I-MJ<LxdM5E!wK%wH>ds+e}BO*1I5aW3(uOqQ)7Rzh#RMQ$xkAy)*f-5v4kLl!-CP|^EkO_>-jObBq%?0He)KKBsccRYG61OIcEvIM)g5!e6%Y769Z;3kzpTDkG9xeTBzI>X19}%2|pMJP>|y5;;VKBsD5l_t<m}XLs^%u3Db5|57{DIk6=et<&Ca=*K5Hq5P}5bCm5LnBg$Kgi>+-K+(ecjG*i$hFCXF!-fTLj_EJZaSsz)+Bcc^Vu?=YQyWEyb(uKEUABo=PD~+V*ul<RZcNTPDfI`g^T%#AlROn4rH{Q3vj9lN^P%b5498KqByYJ>Y0@ubklAkX9(~pfZ=O6#0WYpH=J^>z%SAHEO;wxjfbwoReJBY7feAY~;?-2BASHrKvZ8~rz#27;|8#cBEo$Z(Sdi9MB|4pSj%wrDUgDW-zs6r~t<r`&|Rxp6)TH^6MXE>bDlc^pBCBD>g#{r`;kYDRU=_cSiaM2Q8x$QReuIo&lqg_1UV5X;ZbM%y@w2&D;V^#o1ZKiRwu#_;T7&l;C(mFi%U{hdgj~J-PDC|Q=X1m79>V+|>3t+(sH5v-yCSry83dOfXJ|>5US#?H@ihu#1^*b)}S!a6UsBqn~Nbv8+`4-}V)l3@JL;m|0m%Sqg>tp>nt2C-I^<}+sU|Z;4ZClulZEa6VRR73rwr!50e5M-My)dgh!Jfs;Gr&#AG5=}*RDGN@#=kfD+0p*A;kTuW6pMp~KY`?bYIA~ZN^98o_z3fdcl;S&k!F_26$=y?Taj9NHz2_}1GnFpQ(foXdUxkkGfUWsbyXg#N}E%aBOpo)ks>7KuWg)?6Yj7$!rLc&v?DlNel7sOH&=wxevc{ErOn@A-nCCMK{nu)xD@Vh^TF`ebF5Cfhk~nv!)YMFa`x#iEzt8WTgx2838eG|=t0OuBDXp<M9}1_Wm|kgCa<Zl#gQw$InlL{G+A2Gy5UEw$CyinPT$ydgofH4`2?n0s8h5t#b}d2#-3RN*(cvl?b<-E<IiTU>(h{=B27AeB^_PKqdvXC#C3YvD({qo=s%|=JwJ&T?(I+ID4|e++5WFN4{8_rwZCWNxlk8(=8rw%ucZ_HQ&IFE=ZDHMQD;M|W7Dkqb|P-=n#s^Uj15ArS<@8<VJt{t6-k1O(<Ow&0k%8<t8^h(ipY<xJ}`K|d=PmjqR^=ghgg68R2FMjJceVXY#a`{eF(I5D9uU@L%A15p`TMC|0lnGtHMY7hfLcrE5xD?{r7**!;(t1$!q60GQH+^?&07X0};wAUjkQVqGDw_!KFA^LH@Mt5c7j@IA@{0Uq?iM$LN2vmD1A8Knc%+;;xfvDZ;;@xkaK{_H>6kZ1mhMO;&Y4W`6nO{P;gE<e)(M<uSi;bq#oah@Oy2Ecb_XT$&jvr$hlyGg!(AVSaB0H-^i~hlPrE7VCl5CdmZMfUjGFzZYE%FtxP|yz{emjgEO_f~QD#$>o1qzXW2XGqN%mla*Ab41p3?46tzL8fxdP`5-{d$tNcO$seayegyMagD1bIG{8?!j3KS!c=9?oAv(4Da0V<@2LhB{NJjG4a0Z25dr_l#LeY<RYuq9O<(F=yY$kGXGp>E!e*0q@MR&oh1d{OfVWSiy8a~hm_NXk^nT`PQ)Tfm(zdRW}fNE5roA@SOkNz(f$YAI&-5CL*42vEnps%PjY0+yw-s;qWi9RicC<VWK883HKN}4c5C<X#l{Ta5FM~0vjIjx27WK0j3;;q;fy{L_3Fl18n{Ddh|>u^J*h8f`&d8hN?=aaEWoy>$Pev?V$!OS3=(F27~CqW&nnadI;aow;S-0a8B)OD~Y!&SeM>n6JrT0FgDoQ38F1yn9UcWFRfg~J=+I>&aF4r<NuelLW(-f0hH$wnL{y#w3ps9oy$X+;p*N*IM73Khiw1Bzq79)#q<BTw$YKPT_PTn+DKrHz@&KPbOcD6DX3@f<rhpe<`gEN}vNk#aJ+I}OSpT$X$DKh>;OsL`wnp6VEBi&hcX4<`o7H^zCAEkrzX3V4>wL<Pn3e*rGFd2#E)HXCHKFo_A2FmcY~J&Fh(BN|61Q}nrBBMX2}4qAYE)W8`B2E&<KEylDb2gno?=opQuTBDv6QOuT5g~}UczWfABNSuVTv4ITEL<ZZiMe$8lxVKyvNbU@-yE3Nf9r(MAv%2I{RvnfEu1KufRit_I^2boa8&aZmk|{2iBE)2P#`{GpCKvyIR9uyXapM-t@gWL=%1EDWe;bBP#+-}<0|F#AUlIr9)DUX(BXaeMHL)~BdoFpoBQX@<EAw%m!rcUUZ#_0)*t0%f&rytAzcv>|U15iza=?@F$KywZLzf_&Q|%{U$!}af@Dm5Dl$F^C",548880),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16821},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",13636},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27709},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89242},{"Mix",24138},{"Display",29357},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
